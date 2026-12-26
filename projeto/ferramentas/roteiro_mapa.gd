extends RefCounted
# Mapa inteiro: alcance, passagens, desenho das zonas, ruína e desempenho. --teste --mapa [--saida=/pasta]
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; f.set_physics_process(false); var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/mapa_%s.png" % [saida, x])
	var vis := func(x: float, z: float, y: float, g: float, p: float): j.global_position = Vector3(x, y, z); j.velocity = Vector3.ZERO; j.rotation.y = deg_to_rad(g); j._pitch = p
	await esp.call(1.0); print("carregou em ", Time.get_ticks_msec(), " ms; nós ", st.get_node_count(), "; portas ", n.portas.size())
	var livres := 0; var velhas := 0; for x in n._grade.region.size.x: for z in n._grade.region.size.y: if not n._grade.is_point_solid(Vector2i(x, z)): livres += 1; velhas += int(z * .3 < n._pz[10])
	ok(livres >= velhas * 2.8, "área para andar: %.0f m² (antes %.0f), %.1f vezes" % [livres * .09, velhas * .09, float(livres) / velhas])
	var ini := Vector3(n._cx(1), .05, n._cz(5)); var ruins := []
	for q in n.SALAS + n.SALAS_LAB: var c: Vector3 = Vector3(n._cx(q[0]), 0, n._cz(q[1])); var k: Vector2i = n._livre_perto(c); var ca = n.caminho(ini, c); if ca.size() < 4 or Vector2(k.x * .3 - c.x, k.y * .3 - c.z).length() > 2.5: ruins.append([q, ca.size(), k, c])
	ok(ruins.is_empty(), "todas as salas, inclusive as 5 do laboratório, têm caminho %s" % [ruins])
	for q in n._pontos_metra(): var ca = n.caminho(ini, q); if ca.size() < 2 or Vector2(ca[-1].x - q.x, ca[-1].z - q.z).length() > 1.6: ruins.append(q)
	for i in n.find_children("*", "Interagivel", true, false).filter(func(x): return x.texto.begins_with("Pegar")): var q: Vector3 = i.global_position; var ca = n.caminho(ini, q); if ca.size() < 1 or Vector2(ca[-1].x - q.x, ca[-1].z - q.z).length() > 1.7: ruins.append([i.texto, q.snapped(Vector3.ONE * .1), n._sala_de(q)])
	ok(ruins.is_empty(), "todos os itens dão para pegar %s" % [ruins])
	var gr := []; for c in n.find_children("*", "CollisionShape3D", true, false): if c.shape is BoxShape3D and c.get_parent().get_parent() != n and maxf(c.shape.size.x, c.shape.size.z) > 5: gr.append([c.shape.size, c.global_position])
	ok(gr.is_empty(), "nenhum móvel com caixa gigante %s" % [gr])
	# Munição: a caixa enche, espera e o aviso aparece quando acaba tudo
	var cxs: Array = st.get_nodes_in_group("municao"); ok(cxs.size() == 20, "caixas de munição (%d)" % cxs.size()); var c0 = cxs[0]; j.balas = 0; j.reserva = 0; j._cad = 0; j._troca = -1; j._corr_t = 0; j.atirar(); ok("SEM MUNIÇÃO" in j.hud._leg.text, "avisa que acabou")
	c0.acao.call(j); ok(j.reserva == j.A.reserva and j._rec >= 0, "0 / 0: a caixa enche e já recarrega"); await esp.call(2.6); ok(j.balas == j.A.pente, "arma pronta (%d / %d)" % [j.balas, j.reserva]); j.reserva = 3; c0.acao.call(j); ok(j.reserva == 3, "mesma caixa espera"); cxs[1].acao.call(j); ok(j.reserva == j.A.reserva and c0.visible, "outra caixa serve"); cxs[2].acao.call(j); j.reserva = 1; cxs[2].acao.call(j); ok(j.reserva == j.A.reserva, "cheio não gasta a caixa")
	var pt := []; for c in cxs: for k in c.get_parent().get_children(): if k is StaticBody3D and k != c and k.get_child_count() == 1 and k.get_child(0) is CollisionShape3D and k.get_child(0).shape is BoxShape3D and AABB(k.global_position - k.get_child(0).shape.size / 2, k.get_child(0).shape.size).has_point(c.global_position + Vector3.UP * .2): pt.append(c.global_position)
	ok(pt.is_empty(), "nenhuma caixa dentro de móvel %s" % [pt])
	# Cada porta liga as zonas que a tabela diz
	var pr := []; for q in n._passagens(): if q[2] >= 0: var p: Vector3 = n.portas[q[2]].to_global(Vector3(.54, 0, 0)); var a: int = n._sala_de(p + Vector3(0, 0, -1)); var b: int = n._sala_de(p + Vector3(0, 0, 1)); if not (a in [q[0], q[1]] and b in [q[0], q[1]] and a != b): pr.append([q, a, b])
	ok(pr.is_empty() and n.portas.size() == 32, "passagens batem com as portas %s" % [pr])
	# Anda de verdade, atravessando as portas
	for q in [[14, 9, 14, 12, "hall → pátio"], [16, 18, 16, 21, "pátio → corredor sul"], [3, 21, 3, 24, "corredor → ginásio"], [31, 21, 31, 23, "corredor → biblioteca"], [1, 9, 1, 11, "biblioteca antiga → refeitório"]]:
		for p in n.portas: if absf(p.to_global(Vector3(.54, 0, 0)).x - n._cx(q[0])) < 1.5 and p.position.z > n._cz(q[1]) and p.position.z < n._cz(q[3]): p.mover(true, Vector3(n._cx(q[0]), 0, n._cz(q[1])))
		vis.call(n._cx(q[0]), n._cz(q[1]) + .3, .05, 180, 0); await esp.call(.7); Input.action_press("frente"); await esp.call(2.6); Input.action_release("frente"); ok(j.global_position.z > n._pz[q[3] - (1 if q[3] - q[1] > 2 or q[3] == 23 else 0)] + .1 and absf(j.global_position.y) < .1, "%s (z %.1f, precisa %.1f)" % [q[4], j.global_position.z, n._pz[q[3]]])
	# Escada do laboratório: desce andando e sobe de volta
	n.portas[26].mover(true, Vector3(n._cx(23), 0, n._cz(31))); vis.call(n._cx(23), n._cz(33), .05, 180, 0); await esp.call(.7); Input.action_press("frente"); await esp.call(3.6); Input.action_release("frente"); ok(absf(j.global_position.y + n.FUNDO) < .15, "desce a escada do laboratório (y %.2f)" % j.global_position.y)
	j.rotation.y = 0; Input.action_press("frente"); await esp.call(5.5); Input.action_release("frente"); ok(absf(j.global_position.y) < .15, "e sobe de volta (y %.2f)" % j.global_position.y)
	# Desenho: o que está à vista aparece
	vis.call(n._cx(16), n._cz(18), .05, 0, 0); await esp.call(.3); ok(n._vis.get(16, false) and n._vis.get(15, false) and n._vis.get(17, false), "do pátio se vê refeitório e teatro")
	vis.call(n._cx(2), n._cz(2), .05, 0, 0); for p in n.portas: p.mover(false, p.global_position); 
	await esp.call(1.2); var des := 0; for k in n._vis: des += int(n._vis[k])
	ok(des <= 2, "numa sala fechada só ela é desenhada (%d)" % des)
	if saida != "" or "--fps" in OS.get_cmdline_user_args():
		for p in n.portas: p.mover(true, p.global_position + Vector3(0, 0, .5), true)
		for v in [["refeitorio", 1, 19, -45, -.12], ["refeitorio2", 11, 18, 35, -.1], ["patio", 13, 18.6, -35, .05], ["patio2", 18, 19, 20, .28], ["teatro", 27, 19, 0, .0], ["teatro2", 23, 13, 200, -.1], ["corredor", 1, 21, -90, -.02], ["ginasio", 1, 30, -55, .02], ["ginasio2", 11, 24, 120, -.05], ["garagem", 13, 27, -60, -.05], ["garagem2", 20, 27, 100, -.05], ["caldeira", 22, 23, 205, -.05], ["caldeira2", 24, 31, 40, .0], ["biblioteca", 26, 23, 200, -.03], ["biblioteca2", 32, 27, 80, .0], ["biblioteca3", 28, 31, 20, .05], ["porta_lab", 23, 29, 180, .0], ["escada", 23, 33, 180, -.45], ["escada2", 23, 37, 0, .4], ["lab_corredor", 32, 37, 88, -.02], ["testes", 7, 39, 130, -.12], ["celas", 10, 39, 180, -.05], ["camara", 17, 39, 180, .08], ["camara2", 13, 39, 215, .02], ["capsula", 17, 41, 180, .12], ["necroterio", 24, 39, 160, -.12], ["servidores", 27, 39, 205, -.05]]:
			if "--lab" in OS.get_cmdline_user_args() and v[2] < 33 and v[0] != "porta_lab": continue
			vis.call(n._cx(int(v[1])), n._cz(int(v[2])) + (v[2] - int(v[2])) * 2, n.altura(Vector3(n._cx(int(v[1])), 0, n._cz(int(v[2])))) + .05, v[3], v[4]); await esp.call(.9); var q0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_msec(); await esp.call(.6); print("FPS %s %.0f, desenhos %d" % [v[0], (Engine.get_frames_drawn() - q0) * 1000.0 / (Time.get_ticks_msec() - t0), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); await foto.call(v[0])
	# Caçada: ele atravessa a escola atrás do jogador
	vis.call(n._cx(6), n._cz(21), .05, 0, 0); f.global_position = Vector3(n._cx(15), .05, n._cz(8)); f.set_physics_process(true); f._ultimo = j.global_position; f._mudar(f.E.CACAR); f._viu = 60.0; j.vida = 1e6; var d0: float = f.global_position.distance_to(j.global_position); var mn := d0
	for i in 110: await esp.call(.1); mn = minf(mn, f.global_position.distance_to(j.global_position)); if mn < 2: break
	ok(mn < 2.5, "Facef vai do hall ao corredor sul atrás de você (%.0f m → %.1f m)" % [d0, mn]); f.set_physics_process(false)
	var t1 := Time.get_ticks_msec(); n.destruir(); print("ruína em ", Time.get_ticks_msec() - t1, " ms"); await esp.call(1.0); f.global_position = Vector3(n._cx(16), .05, n._cz(27)); n.ruina.fender(f.global_position); vis.call(n._cx(16), n._cz(24), .05, 180, .0); await esp.call(.8); ok(j.is_on_floor() and absf(j.global_position.y) < .1, "chão firme na ruína"); await foto.call("ruina"); vis.call(n._cx(13), n._cz(19), .05, 0, .0); await esp.call(.4); await foto.call("ruina2"); vis.call(n._cx(23), n._cz(29), .05, 180, .0); await esp.call(.4); await foto.call("ruina_escada"); vis.call(n._cx(17), n._cz(39), .05 - n.FUNDO, 180, .05); await esp.call(.6); await foto.call("ruina_camara"); ok(j.is_on_floor() and absf(j.global_position.y + n.FUNDO) < .15, "o laboratório aguenta a explosão")
	print("FALHAS: ", falhas); st.quit(falhas)
