extends RefCounted
# Reator, armadura e vida do Facef que não reinicia: --teste --reator [--saida=/pasta]
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rede(n) -> void:
	## Dois jogos: o convidado pega o reator, os dois assistem e os dois concordam no resultado.
	var st: SceneTree = n.get_tree(); var j = n.jogador; var q := "[host] " if Rede.host else "[convidado] "
	var ate := func(f: Callable, s: float) -> bool:
		var fim := Time.get_ticks_msec() + s * 1000
		while Time.get_ticks_msec() < fim and not f.call(): await st.process_frame
		return f.call()
	ok(await ate.call(func(): return Rede.remotos.size() == 1, 40.0), q + "os dois entraram"); if Rede.remotos.is_empty(): print("FALHAS: 1"); st.quit(1); return
	var r = Rede.remotos.values()[0]; var f = n.facef; if Rede.host: f.set_physics_process(false); f.global_position = Vector3(n._cx(6), .05, n._cz(5)); f.vida = f.VIDA
	ok(await ate.call(func(): return is_instance_valid(n.reator_item) and n.reator_pos != Vector3.INF, 8.0), q + "vê o reator"); print("lugar ", n.reator_pos.snapped(Vector3.ONE * .01)); await st.create_timer(2.0).timeout
	if not Rede.host: n.reator_item.acao.call(j); n.reator_item.acao.call(j)
	ok(await ate.call(func(): return n.reator_dono != 0 and not is_instance_valid(n.reator_item), 6.0), q + "o item some para todos"); ok(n.tem_reator() == (not Rede.host), q + "guardado só com o convidado"); await st.create_timer(1.0).timeout
	if Rede.host: j.recarga_esp = 9.0; j.especial(); ok(not n.em_cena, q + "quem não tem o reator não dispara")
	else: await st.create_timer(1.0).timeout; j.especial()
	ok(await ate.call(func(): return n.em_cena, 6.0), q + "a cutscene passa"); var dono: int = Rede.remotos.keys()[0] if Rede.host else n.meu_id(); ok(n.reator_dono == dono and not is_instance_valid(n.reator_item), q + "o dono é o convidado e o item sumiu para todos")
	ok(await ate.call(func(): return not n.em_cena, 30.0), q + "volta ao jogo"); ok(await ate.call(func(): return absf(n.facef.vida - n.facef.VIDA * .25) < 3, 4.0), q + "Facef com 25%% da vida (%d)" % n.facef.vida)
	if Rede.host: ok(r._b._arm != null and r.visible, q + "vê o amigo de armadura"); n.chamar_reator()
	else: ok(j._luva.get_shader_parameter("metal") == 1.0 and r._b._arm == null, q + "só ele veste a armadura")
	await st.create_timer(1.0).timeout; ok(not n.em_cena, q + "ninguém usa de novo")
	if Rede.host: n.ir_onibus(true)
	ok(await ate.call(func(): return n.onibus != null, 6.0), q + "vai para o ônibus"); await st.create_timer(1.5).timeout
	if Rede.host: ok(is_instance_valid(r) and r._b._arm != null, q + "armadura continua no ônibus"); n.disparar_cena("katana", dono); await st.create_timer(1.0).timeout; ok(n.em_cena, q + "katana de armadura começa"); await ate.call(func(): return not n.em_cena, 30.0)
	else: ok(await ate.call(func(): return n.em_cena, 6.0), q + "vê a katana"); await ate.call(func(): return not n.em_cena, 30.0)
	# Quem saiu com o reator guardado: na estrada ele passa para o host
	if Rede.host: n.reator_usado = false; Rede.r_reator.rpc(n.reator_pos, dono, false); ok(await ate.call(func(): return Rede.remotos.is_empty(), 12.0), q + "o convidado sai"); await st.create_timer(.3).timeout; ok(n.tem_reator(), q + "o reator passa para o host")
	else: await st.create_timer(1.5).timeout
	print("FALHAS: ", falhas); st.quit(falhas)
func estrada(n, foto: Callable, esp: Callable) -> void:
	## Reator guardado e usado no gigante (ônibus) e no monstro (motos).
	var j = n.jogador; n.dar_reator(1); n.ir_onibus(true); await esp.call(1.0); ok(n.tem_reator(), "reator vai junto para a estrada")
	for fase in ["onibus", "motos"]:
		if fase == "motos": n.reator_usado = false; n.onibus.ir_motos(true)
		for i in 60: if not is_instance_valid(n.facef) or n.em_cena or (fase == "motos" and not n.onibus.motos.pronto): await esp.call(.1)
		await esp.call(2.5); var f = n.facef; j.vida = 1e6; f.vida = f.VIDA; j._esp = -1; j._rec = -1; j._troca = -1; j.especial(); await esp.call(.2); ok(n.em_cena, fase + ": usa o reator"); var t0 := Time.get_ticks_msec(); var k := 0
		while n.em_cena and Time.get_ticks_msec() - t0 < 30000:
			await esp.call(.35); if Time.get_ticks_msec() - t0 > 7500: await foto.call("%s_%02d" % [fase, k]); k += 1
		ok(not n.em_cena and j.camera.current, fase + ": volta para o jogo"); ok(absf(f.vida - f.VIDA * .25) < 80, "%s: raio tira 75%% (%d de %d)" % [fase, f.vida, f.VIDA]); f.vida = f.VIDA; await esp.call(1.5); ok(is_instance_valid(f) and f.estado != f.E.MORTO, fase + ": a luta continua")
	print("FALHAS: ", falhas); n.get_tree().quit(falhas)
func rodar(n) -> void:
	if Rede.ativo: await rede(n); return
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/reator_%s.png" % [saida, x])
	var id: String = Jogo.personagem; await esp.call(1.0); f.set_physics_process(false)
	if "--estrada" in OS.get_cmdline_user_args(): await estrada(n, foto, esp); return
	# Sorteio do lugar
	var lug := {}; var ruins := 0
	for i in 40:
		var p: Vector3 = n._sortear_reator(); lug[n._sala_de(p)] = true; var ca = n.caminho(j.global_position, p); if ca.size() < 2 or Vector2(ca[-1].x - p.x, ca[-1].z - p.z).length() > .4: ruins += 1
	ok(ruins == 0 and lug.size() > 6, "lugares sorteados dão para alcançar (%d salas)" % lug.size())
	var itens: Array = n.find_children("*", "Interagivel", true, false).filter(func(x): return x.texto == "Pegar: Reator Stark"); ok(itens.size() == 1, "um reator só no mapa")
	# Olhando para ele de verdade, com a tecla de usar
	var pr: Vector3 = n.reator_pos; var de: Vector3 = n.caminho(Vector3(n._cx(1), 0, n._cz(5)), pr)[-4]; j.global_position = Vector3(de.x, n.altura(de) + .05, de.z); await esp.call(.3)
	var d: Vector3 = pr + Vector3(0, .25, 0) - j.camera.global_position; j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length()); await esp.call(.3); await foto.call("00_item"); ok(j._raio.get_collider() == n.reator_item, "dá para mirar no reator (%.1f m)" % d.length())
	# Morrer não cura o Facef
	f.vida = f.VIDA * .6; f.irado = true; j.ferir(999, f.global_position); ok(j.morto, "jogador morre"); await esp.call(3.6); ok(not j.morto and n.facef == f and absf(f.vida - f.VIDA * .6) < 1 and f.irado, "renasce e o Facef continua com %d%% de vida" % roundi(100 * f.vida / f.VIDA)); ok(f.global_position.distance_to(j.global_position) > 8 and f.is_physics_processing() == false, "Facef foi para longe (%.0f m)" % f.global_position.distance_to(j.global_position))
	ok(is_instance_valid(n.reator_item), "reator continua no lugar")
	# Cutscene
	j.global_position = Vector3(de.x, n.altura(de) + .05, de.z); f.global_position = Vector3(n._cx(6), .05, n._cz(5)); f.rotation.y = 0; d = pr + Vector3(0, .25, 0) - (j.global_position + Vector3.UP * 1.66); j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length()); await esp.call(.4); var v0: float = f.vida; f.estado = f.E.MORTO
	await st.process_frame; Input.action_press("interagir"); await st.process_frame; await st.process_frame; Input.action_release("interagir"); await esp.call(.3); ok(not n.em_cena and n.tem_reator() and not is_instance_valid(n.reator_item), "pega sem o Facef e fica guardado"); await foto.call("00_guardado")
	n.facef = null; ok("Reator" in j.hud._esp.text, "a tela mostra o reator: " + j.hud._esp.text); j.recarga_esp = 5.0; j.especial(); ok(not n.em_cena and n.tem_reator(), "sem Facef o reator não gasta"); n.facef = f; f.estado = f.E.PARADO; f.set_physics_process(false)
	j.ferir(999, f.global_position); await esp.call(3.6); ok(n.tem_reator(), "morrer não perde o reator"); f.global_position = Vector3(n._cx(6), .05, n._cz(5)); j.especial(); await esp.call(.3); ok(n.em_cena and not n.tem_reator(), "a tecla do especial usa o reator primeiro"); var t0 := Time.get_ticks_msec(); var k := 1
	while n.em_cena and Time.get_ticks_msec() - t0 < 40000: await foto.call("%02d" % k); k += 1; await esp.call(.45)
	ok(not n.em_cena and j.camera.current and j.is_processing(), "volta para o jogo em %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0)); ok(absf(f.vida - v0 * .25) < 2, "raio tira 75%% da vida (%d para %d)" % [v0, f.vida]); ok(j.usos_cena == 0, "não gasta o especial do personagem")
	ok(j._luva.get_shader_parameter("metal") == 1.0, "mãos com a armadura"); await esp.call(.4); await foto.call("90_maos"); n.chamar_reator(); n.disparar_cena("reator", 1); await esp.call(.2); ok(not n.em_cena, "não dá para usar de novo"); ok(not "Reator" in j.hud._esp.text, "a tecla volta para a habilidade: " + j.hud._esp.text)
	if id in ["liro", "talao"]: j.recarga_esp = 0; ok(j.usos_cena == 0, "ainda tem os 2 usos da habilidade")
	n.metra_item.acao.call(j); await esp.call(.3); ok(not n.metra_item.visible, "item pego não reaparece")
	# A armadura acompanha as outras cenas; morrer de novo mantém tudo
	v0 = f.vida; j.ferir(999, f.global_position); await esp.call(3.6); ok(absf(f.vida - v0) < 1 and n.reator_item == null, "segunda morte também não cura o Facef")
	print("FALHAS: ", falhas); st.quit(falhas)
