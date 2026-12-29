extends RefCounted
# Lua do Positanga, submundo do China e colapso do CEO: --teste --especiais --personagem=positanga|china|ceo [--estrada] [--saida=/pasta]
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var resta: float = .5 if j.id in ["positanga", "ceo"] else .55
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/esp_%s.png" % [saida, x])
	var uma := func(nome: String, pula: bool) -> void:
		f = n.facef; j.vida = 1e6; f.vida = f.VIDA * .8; var v0: float = f.vida; var p0: Vector3 = f.global_position; j.recarga_esp = 0; j._esp = -1; j._rec = -1; j._troca = -1; var u: int = j.usos_cena; j.especial(); await esp.call(.3); ok(n.em_cena, nome + ": a cena começa"); var t0 := Time.get_ticks_msec(); var k := 0
		if pula: await esp.call(9.0); for c in n.get_children(): if c is Satelite: c._pulou = true
		while n.em_cena and Time.get_ticks_msec() - t0 < (900000 if saida != "" else 60000): await foto.call("%s_%02d" % [nome, k]); k += 1; await esp.call(.5)
		ok(not n.em_cena and j.camera.current and j.is_processing(), "%s: volta ao jogo em %.1f s" % [nome, (Time.get_ticks_msec() - t0) / 1000.0]); ok(is_instance_valid(f) and absf(f.vida - v0 * resta) < 80, "%s: tira a parte certa (%d para %d)" % [nome, v0, f.vida]); ok(j.usos_cena == u + 1, nome + ": conta o uso")
		ok(f.global_position.distance_to(p0) < 6 and f.visible and not f.has_meta("lugar") and absf(f.global_basis.y.y) > .9, "%s: o Facef volta em pé ao lugar (%.1f m)" % [nome, f.global_position.distance_to(p0)]); await esp.call(.6); ok(is_instance_valid(f) and f.estado != f.E.MORTO and f.global_position.length() < 900 and f.global_position.y > -3, nome + ": a luta continua"); await foto.call(nome + "_fim")
	await esp.call(1.0)
	if "--estrada" in OS.get_cmdline_user_args():
		n.ir_onibus(true); await esp.call(1.0)
		for fase in ["onibus", "motos"]:
			if fase == "motos": n.onibus.ir_motos(true)
			for i in 80: if not is_instance_valid(n.facef) or n.em_cena or (fase == "motos" and not n.onibus.motos.pronto): await esp.call(.1)
			await esp.call(2.5); await uma.call(fase, false)
	else:
		f.set_physics_process(false); f.global_position = Vector3(n._cx(6), .05, n._cz(5)); j.global_position = Vector3(n._cx(5), .05, n._cz(5)); await esp.call(.3); await uma.call("corredor", false)
		if "--uma" in OS.get_cmdline_user_args(): print("FALHAS: ", falhas); st.quit(falhas); return
		ok(n.destruida == (j.id == "positanga"), "só a Lua derruba a faculdade"); f.set_physics_process(false); await uma.call("pulada", true)
		j.recarga_esp = 0; j.especial(); await esp.call(.3); ok(not n.em_cena, "só 2 vezes por jogo")
	print("FALHAS: ", falhas); st.quit(falhas)
