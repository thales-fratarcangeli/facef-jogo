extends RefCounted
# Gráficos: --teste --grafico [--saida=/pasta] [--mede]. Confere os recursos e mede o tempo de cada quadro ligando e desligando.
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef; var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if saida != "": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/g_%s.png" % [saida, x])
	f.set_physics_process(false); f.global_position = Vector3(n._cx(30), .05, n._cz(3)); await esp.call(1.0); var tem := RenderingServer.get_rendering_device() != null
	ok(n.amb.ssao_enabled and n.amb.volumetric_fog_enabled, "oclusão e luz volumétrica ligadas"); ok(n.amb.background_mode == Environment.BG_COLOR, "sem céu dentro da faculdade"); ok(n._mats.values().any(func(m): return m.get_shader_parameter("espelho") != null), "pisos ligados ao reflexo planar"); ok(not tem or n.find_children("*", "WorldEnvironment", true, false)[0].compositor != null, "desfoque ligado")
	var ve := func(x: int, z: int, g: float, p := -.12): j.global_position = n.no_chao(Vector3(n._cx(x), 0, n._cz(z)), .05); j.rotation.y = deg_to_rad(g); j._pitch = p; j.velocity = Vector3.ZERO
	if "--mede" in OS.get_cmdline_user_args():
		for l in [[15, 5, 0.0, "hall"], [2, 5, -90.0, "corredor"]]:
			for c in ["tudo", "sem_espelho", "sem_desfoque", "sem_nevoa", "sem_ssao"]:
				ve.call(l[0], l[1], l[2]); n.espelho.ligado = c != "sem_espelho"; Jogo.desfoque.enabled = c != "sem_desfoque"; n.amb.volumetric_fog_enabled = c != "sem_nevoa"; n.amb.ssao_enabled = c != "sem_ssao"; await esp.call(.4); var t0 := Time.get_ticks_usec(); var k := 0
				while Time.get_ticks_usec() - t0 < 1600000: j.rotation.y += .012; await st.process_frame; k += 1
				print("%s %s: %.1f ms" % [l[3], c, 1600.0 / k])
		st.quit(); return
	if "--medecidade" in OS.get_cmdline_user_args():
		n.ir_onibus(true); await esp.call(.6); n.onibus.ir_motos(true); await esp.call(1.0); n.onibus.motos.set_physics_process(false); if is_instance_valid(n.facef): n.facef.set_physics_process(false)
		j.set_physics_process(false); j.set_process(false); var pre: Array = n.onibus._passa.filter(func(x): return x[0].has_meta("predio"))
		for c in ["tudo", "tudo2", "sem_espelho", "sem_desfoque", "sem_nevoa", "sem_ssao", "sem_ssr", "sem_sombra", "sem_predios", "sem_novos"]:
			var z: bool = c == "sem_novos"; n.espelho.ligado = not (z or c == "sem_espelho"); Jogo.desfoque.enabled = not (z or c == "sem_desfoque"); n.amb.volumetric_fog_enabled = c != "sem_nevoa"; n.amb.ssao_enabled = c != "sem_ssao"; n.amb.ssr_enabled = c != "sem_ssr" and Jogo.op.qualidade > 1
			for l in n.onibus.find_children("*", "DirectionalLight3D", true, false): l.shadow_enabled = c != "sem_sombra" and Jogo.op.qualidade > 0
			for x in pre: x[0].visible = c != "sem_predios"
			await esp.call(.5); var t0 := Time.get_ticks_usec(); var k := 0
			while Time.get_ticks_usec() - t0 < 1500000: await st.process_frame; k += 1
			print("cidade %s: %.1f ms  (%d desenhos)" % [c, 1500.0 / k, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		st.quit(); return
	if "--faisca" in OS.get_cmdline_user_args(): # pontos soltos muito mais claros que a vizinhança, no submundo parado
		var c := Submundo.new(); c.nivel = n; n.add_child(c); await esp.call(.3); c.set_process(false); c._montar_submundo(); c._limpar_ceu(Color(.06, .009, .004), .9); Ceu.por(n.amb, "fogo", Color(.62, .085, .035), .5); n.amb.fog_sky_affect = 0.0; var cm := Camera3D.new(); n.add_child(cm); cm.far = 400; cm.global_position = c.FUNDO + Vector3(-4, 1.8, 9); cm.look_at(c.FUNDO + Vector3(0, 2.4, -4))
		for cfg in ["tudo", "sem_ssr", "sem_relevo", "sem_nada"]:
			var z: bool = cfg == "sem_nada"; var tira := func(x: String) -> bool: return z or cfg == x
			Jogo.desfoque.enabled = not tira.call("sem_desfoque"); n.amb.ssr_enabled = not tira.call("sem_ssr"); n.amb.ssao_enabled = not tira.call("sem_ssao"); n.amb.glow_enabled = not tira.call("sem_brilho")
			for l in c.find_children("*", "DirectionalLight3D", true, false): l.light_angular_distance = 0.0
			for m in n._mats.values(): m.set_shader_parameter("relevo", 0.0 if tira.call("sem_relevo") else 1.0)
			for g in c.find_children("*", "CPUParticles3D", true, false): g.visible = not tira.call("sem_chama")
			var tot := 0
			for k in 4:
				cm.global_position.x += .4 if k % 2 else -.3; cm.make_current(); await esp.call(.3); cm.make_current(); await RenderingServer.frame_post_draw; var im: Image = n.get_viewport().get_texture().get_image()
				for y in range(0, im.get_height(), 2): for x in range(0, im.get_width(), 2): var q := im.get_pixel(x, y); if (q.g > .30 and q.g > q.r * 1.05) or (q.b > .35 and q.b > q.r * .95): tot += 1
			print("faíscas %s: %d" % [cfg, tot]); await foto.call(cfg)
		st.quit(); return
	if "--brilho" in OS.get_cmdline_user_args(): # acha pontos estourados, desligando um recurso por vez
		var suave := func(v: float): for l in st.root.find_children("*", "Light3D", true, false): if not l is DirectionalLight3D: l.light_size = v
		for c in ["tudo", "sem_desfoque", "sem_ssr", "sem_luzgrande", "sem_relevo", "sem_espelho", "sem_nevoa", "sem_nada"]:
			var nada: bool = c == "sem_nada"; Jogo.desfoque.enabled = not (nada or c == "sem_desfoque"); n.amb.ssr_enabled = not (nada or c == "sem_ssr"); suave.call(0.0 if nada or c == "sem_luzgrande" else .09); n.espelho.ligado = not (nada or c == "sem_espelho"); n.amb.volumetric_fog_enabled = not (nada or c == "sem_nevoa")
			for m in n._mats.values(): m.set_shader_parameter("relevo", 0.0 if nada or c == "sem_relevo" else 1.0)
			var tot := 0
			for g in 4:
				ve.call([2, 14, 14, 8][g], 5, -90.0 + g * 35); await esp.call(.35); await RenderingServer.frame_post_draw; var im: Image = n.get_viewport().get_texture().get_image()
				for y in range(0, im.get_height() * 7 / 10, 2): for x in range(0, im.get_width(), 2): var k := im.get_pixel(x, y); if k.r > .55 and k.b > .55 and k.g < minf(k.r, k.b) * .75: tot += 1
			print("pontos rosa %s: %d" % [c, tot]); await foto.call(c)
		st.quit(); return
	var tt := Time.get_ticks_msec(); var hora := func(x: String): print("%s %.1f s, %d fps" % [x, (Time.get_ticks_msec() - tt) / 1000.0, Engine.get_frames_per_second()])
	for q in [] if "--estrada" in OS.get_cmdline_user_args() else [["corredor", 2, 5, -90.0], ["hall", 14, 5, -90.0], ["hall2", 16, 8, 30.0], ["patio", 14, 15, 200.0], ["sala", 8, 8, 0.0]]: ve.call(q[1], q[2], q[3]); await esp.call(.9); await foto.call(q[0])
	ve.call(14, 5, -90.0); await esp.call(.4)
	for k in 6: j.rotation.y += .10; await st.process_frame
	j.rotation.y += .10; await foto.call("giro"); ok(not tem or Jogo.desfoque.rodou > 30, "desfoque rodando (%d quadros)" % Jogo.desfoque.rodou if tem else "sem placa de vídeo neste teste")
	hora.call("faculdade"); n.ir_onibus(true); hora.call("montou"); await esp.call(3.0); hora.call("onibus"); await foto.call("onibus"); ok(n.amb.background_mode == Environment.BG_SKY, "céu HDRI na estrada"); j.vida = 1e6
	hora.call("antes da cidade"); n.onibus.ir_motos(true); hora.call("cidade montada"); await esp.call(2.0); n.onibus.motos.set_physics_process(false); j.set_physics_process(false); j.set_process(false)
	for q in [[0.0, .04], [.75, .12], [-.75, .12], [1.45, .22], [PI, .02], [.3, .5]]: j.rotation.y = q[0]; j.cabeca.rotation.x = q[1]; j.camera.rotation = Vector3.ZERO; await esp.call(.8); await foto.call("motos%d" % int(q[0] * 100 + q[1] * 10)); hora.call("motos")
	j.rotation.y = 0.0; j.cabeca.rotation.x = -.1; n.set_process(false); await esp.call(.4)
	if saida != "": await RenderingServer.frame_post_draw; var im: Image = n.espelho.textura().get_image(); print("reflexo ", im.get_format(), " meio ", im.get_pixel(im.get_width() / 2, im.get_height() / 2), " baixo ", im.get_pixel(im.get_width() / 3, im.get_height() * 3 / 4), " alto ", im.get_pixel(im.get_width() / 3, im.get_height() / 5)); im.convert(Image.FORMAT_RGB8); im.save_png(saida + "/g_reflexo.png")
	await foto.call("p_tudo"); n.espelho.ligado = false; await esp.call(.3); await foto.call("p_semespelho"); n.amb.ssr_enabled = false; await esp.call(.3); await foto.call("p_semssr"); n.amb.reflected_light_source = 1; await esp.call(.3); await foto.call("p_semceu"); n.espelho.ligado = true; n.set_process(true)
	var pr: Array = n.onibus._passa.filter(func(x): return is_instance_valid(x[0]) and x[0].has_meta("predio")); ok(pr.size() >= 24, "prédios na avenida: %d" % pr.size()); await esp.call(4.0); ok(pr.all(func(x): return x[0].position.z <= n.onibus.B.z + 110), "a cidade dá a volta sem fim")
	print("FALHAS: ", falhas); st.quit(falhas)
