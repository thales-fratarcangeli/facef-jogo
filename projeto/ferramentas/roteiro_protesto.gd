extends RefCounted
# Protesto do Apu: --teste --protesto [--estrada] [--saida=/pasta]
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/protesto_%s.png" % [saida, x])
	await esp.call(1.0)
	var uma := func(nome: String, passo: float) -> void:
		f = n.facef; j.vida = 1e6; f.vida = f.VIDA * .8; var v0: float = f.vida; j.recarga_esp = 0; j._esp = -1; j._rec = -1; j._troca = -1; var u: int = j.usos_cena; j.especial(); await esp.call(.2); ok(n.em_cena, nome + ": o protesto começa"); var t0 := Time.get_ticks_msec(); var k := 0; var mn := 999.0
		while n.em_cena and Time.get_ticks_msec() - t0 < 30000: await foto.call("%s_%02d" % [nome, k]); k += 1; await esp.call(passo)
		ok(not n.em_cena and j.camera.current and j.is_processing(), "%s: volta ao jogo em %.1f s" % [nome, (Time.get_ticks_msec() - t0) / 1000.0]); ok(absf(f.vida - v0 * .6) < 80, "%s: tira 40%% (%d para %d)" % [nome, v0, f.vida]); ok(j.usos_cena == u + 1 and j.recarga_esp > 80, nome + ": conta o uso e recarrega")
		await esp.call(.5); ok(is_instance_valid(f) and f.estado != f.E.MORTO, nome + ": a luta continua"); ok(n.find_children("*", "MultiMeshInstance3D", true, false).filter(func(x): return x.multimesh and x.multimesh.use_custom_data).is_empty() and n.find_children("*", "Boneco", true, false).size() < 8, nome + ": a multidão foi embora")
	if "--estrada" in OS.get_cmdline_user_args():
		n.ir_onibus(true); await esp.call(1.0)
		for fase in ["onibus", "motos"]:
			if fase == "motos": n.onibus.ir_motos(true)
			for i in 80: if not is_instance_valid(n.facef) or n.em_cena or (fase == "motos" and not n.onibus.motos.pronto): await esp.call(.1)
			await esp.call(2.5); await uma.call(fase, .5)
	else:
		f.set_physics_process(false)
		for q in [["patio", 14, 15]] if "--uma" in OS.get_cmdline_user_args() else [["corredor", 6, 5], ["patio", 14, 15]]: f.global_position = Vector3(n._cx(q[1]), .05, n._cz(q[2])); j.global_position = Vector3(n._cx(q[1] - 1), .05, n._cz(q[2])); await esp.call(.3); await uma.call(q[0], .5)
		j.recarga_esp = 0; j.especial(); await esp.call(.3); ok(not n.em_cena, "só 2 vezes por jogo")
		# lugar apertado: só a parte do ataque, em salas pequenas e no segundo andar
		for q in [[2, 2], [27, 8], [24, 25]]: f.global_position = n.no_chao(Vector3(n._cx(q[0]), 0, n._cz(q[1])), .05); await esp.call(.2); n.disparar_cena("protesto", 1); await esp.call(15.0); await foto.call("sala_%d_%d" % q); for i in 80: if n.em_cena: await esp.call(.1)
		ok(not n.em_cena, "salas apertadas terminam")
	print("FALHAS: ", falhas); st.quit(falhas)
