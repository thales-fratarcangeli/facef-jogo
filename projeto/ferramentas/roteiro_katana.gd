extends RefCounted
# Katana e troca de armas: --teste --katana [--saida=/pasta]
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; f.set_physics_process(false); var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/katana_%s.png" % [saida, x])
	await esp.call(1.0); var p: Vector3 = n.katana_item.global_position; ok(p.distance_to(n.metra_item.global_position) > 1.5, "katana no mapa, longe da metralhadora")
	var ca = n.caminho(Vector3(n._cx(1), 0, n._cz(5)), p); ok(ca.size() > 1, "dá para chegar nela"); var de: Vector3 = ca[-1] if ca.size() < 5 else ca[-5]; j.global_position = Vector3(de.x, n.altura(de) + .05, de.z); var d: Vector3 = p + Vector3.UP * .15 - (j.global_position + Vector3.UP * 1.66); j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length()); await esp.call(.5); await foto.call("00_item")
	j.global_position = Vector3(n._cx(2), .05, n._cz(5)); j.rotation.y = -PI / 2; j._pitch = 0; j.trocar(); ok(j._troca < 0, "sem nada não troca")
	n.katana_item.acao.call(j); await esp.call(1.0); ok(j.espada and j._kat.visible and not j._leve.visible and j.hud._mun.text == "KATANA" and not n.katana_item.visible, "pega e já empunha"); await foto.call("01_mao")
	# Corta o Facef, sem gastar bala
	f.global_position = Vector3(n._cx(2) + 1.7, .05, n._cz(5)); f.rotation.y = -PI / 2; await esp.call(.2); var b0: int = j.balas; var r0: int = j.reserva; var v0: float = f.vida
	Input.action_press("atirar"); for k in 12: await esp.call(.03 if saida != "" else .12); await foto.call("02_golpe_%02d" % k)
	Input.action_release("atirar"); await esp.call(.6); ok(f.vida < v0 - 150, "golpes seguidos ferem (%d)" % (v0 - f.vida)); ok(j.balas == b0 and j.reserva == r0, "não gasta bala"); ok(f.pedacos.furos.size() > 0, "arranca pedaço")
	f.global_position.x = n._cx(2) + 5.0; await esp.call(.2); v0 = f.vida; j._golpear(); await esp.call(.6); ok(f.vida == v0, "de longe não acerta")
	f.global_position = Vector3(n._cx(2) + 1.6, .05, n._cz(5)); j.global_position = Vector3(n._cx(2), .05, n._cz(5)); n.nascer_mini(Vector3(n._cx(2) + 1.3, .05, n._cz(5) + .5)); await esp.call(.2); var m = n.minis[0]; m.set_physics_process(false); m.global_position = Vector3(n._cx(2) + 1.3, .05, n._cz(5) + .3); f.global_position.x += 30; j._pitch = -.5; for k in 2: j._cad = 0; j._golpear(); await esp.call(.55)
	ok(not is_instance_valid(m) or m._fim >= 0, "mata o mini"); f.global_position = Vector3(n._cx(9), .05, n._cz(5)); j._pitch = 0
	var nb: int = n.bujoes.size(); var bj = n.bujoes[0]; j.global_position = n.no_chao(bj.global_position + Vector3(-.2, 0, -1.2), .05); j.rotation.y = PI; j._pitch = -.7; await esp.call(.2); j._golpear(); await esp.call(.6); ok(n.bujoes.size() == nb and not j.morto, "não explode bujão na própria cara"); j.global_position = Vector3(n._cx(2), .05, n._cz(5)); j.rotation.y = -PI / 2; j._pitch = 0
	# Ordem da seta para cima
	var ordem := []; j.pegar_metralhadora(); await esp.call(1.0); ordem.append("metra" if j.pesada else "?")
	for k in 4: await st.process_frame; Input.action_press("trocar"); await st.process_frame; await st.process_frame; Input.action_release("trocar"); await esp.call(1.0); ordem.append("katana" if j.espada else ("metra" if j.pesada else "leve")); ok([j._leve.visible, j._kat.visible, j._metra.visible].count(true) == 1, "só uma arma na mão: " + ordem[-1])
	ok(ordem == ["metra", "leve", "katana", "metra", "leve"], "a seta alterna %s" % [ordem]); ok(j.balas == b0 and j.reserva == r0, "munição da pistola continua certa (%d / %d)" % [j.balas, j.reserva]); j._outra[1] = 0; j.reserva = 0; ok(j.encher_municao() and j._outra[1] == 400 and j.reserva == j.A.reserva, "caixa enche as duas armas")
	j._sacar("katana"); await esp.call(.3); j.lancar(); await esp.call(1.0); ok(j.granadas == 1 and j.espada, "granada com a katana na mão"); j.vida = 100; j.ferir(999, f.global_position); await esp.call(3.6); ok(not j.morto and j.tem_katana and not j.espada and j._leve.visible, "morre, renasce com a pistola e não perde a katana"); j.trocar(); await esp.call(1.0); ok(j.espada, "empunha de novo")
	print("FALHAS: ", falhas); st.quit(falhas)
