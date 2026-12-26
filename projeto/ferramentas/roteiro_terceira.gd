extends RefCounted
# Terceira pessoa: --teste --visao3 [--saida=pasta]
var falhas := 0; var st: SceneTree; var n; var j; var saida := ""; var k := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func esp(s: float): await st.create_timer(s).timeout
func foto(x: String) -> void:
	k += 1; if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [saida, k, x])
func desvio() -> float:
	## Distância, em pixels de uma tela de 1280x720, entre o centro e o ponto onde o tiro bate.
	var o: Vector3 = j.camera.global_position; var d: Vector3 = -j.camera.global_basis.z; var r: Dictionary = j.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 40, 3 | 16)); var p: Vector3 = r.position if r else o + d * 40
	var v: Vector3 = j.tp.cam.global_basis.inverse() * (p - j.tp.cam.global_position); return Vector2(v.x, v.y).length() / maxf(.01, -v.z) / tan(deg_to_rad(j.tp.cam.fov / 2)) * 360
func livre() -> bool: return not j.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(j.global_position + Vector3.UP * 1.5, j.tp.cam.global_position, 1))
func apertar(a: String) -> void: var e := InputEventAction.new(); e.action = a; e.pressed = true; Input.parse_input_event(e); await st.process_frame; await st.process_frame; e = InputEventAction.new(); e.action = a; Input.parse_input_event(e); await st.process_frame
func rodar(m) -> void:
	n = m; j = n.jogador; st = n.get_tree(); for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var f = n.facef; f.set_physics_process(false); j.vida = 1e6; await esp(1.0); ok(j.camera.current and not j.tp.corpo.visible, "começa em primeira pessoa, sem o corpo")
	await apertar("visao"); await esp(.5); ok(j.tp.cam.current and j.tp.corpo.visible, "V liga a terceira pessoa")
	j.global_position = Vector3(n._cx(2), .05, n._cz(5)); j.rotation.y = -PI / 2; j._pitch = -.03; f.global_position = Vector3(n._cx(4), .05, n._cz(5)); await esp(1.0); await foto("parado"); var bo = j.tp.corpo._b; ok(bo.esq.get_bone_pose_rotation(bo.o["braco_d"]).get_euler().x < -1.0, "o corpo aponta a arma"); ok(desvio() < 6, "a mira bate onde o tiro vai (%.1f px)" % desvio())
	var v0: float = f.vida; j._ads = 1.0; for i in 4: j._cad = 0; j._recuo = Vector2.ZERO; j._pitch = 0.0; await st.process_frame; j.atirar(); await st.process_frame; if i == 1: await foto("tiro")
	ok(f.vida < v0, "acerta o Facef (%d)" % (v0 - f.vida)); Input.action_press("mirar"); await esp(.8); await foto("mirando"); ok(desvio() < 8, "mirando também (%.1f px)" % desvio()); Input.action_release("mirar")
	await st.process_frame; Input.action_press("frente"); await esp(.5); await foto("andando"); Input.action_release("frente")
	var pior := 0; for g in 16: j.rotation.y = g * TAU / 16; j._pitch = [-.9, 0.0, .8][g % 3]; await esp(.12); if not livre(): pior += 1
	ok(pior == 0, "a câmera não atravessa parede (%d de 16)" % pior); j.rotation.y = -PI / 2; j._pitch = -.05
	j.pegar_metralhadora(); await esp(1.0); if not j.pesada: j.trocar(); await esp(1.0)
	Input.action_press("atirar"); await esp(1.0); await foto("metralhadora"); ok(j.tp.corpo._metra.visible and not j.tp.corpo._leve.visible, "o corpo segura a metralhadora"); Input.action_release("atirar"); await esp(.3)
	j.pegar_katana(); await esp(1.0); if not j.espada: j.trocar(); await esp(1.0); if not j.espada: j.trocar(); await esp(1.0)
	ok(j.tp.corpo._kat.visible, "o corpo segura a katana"); j._cad = 0; j._golpear(); await esp(.13); await foto("katana"); await esp(.6); j._sacar("leve"); j.lancar(); await esp(.3); await foto("granada"); await esp(1.2)
	j._agachar(); await esp(.5); await foto("agachado"); j._agachar(); await esp(.3)
	await apertar("visao"); await esp(.2); ok(j.camera.current and not j.tp.corpo.visible, "V volta para a primeira pessoa"); await apertar("visao")
	n.dar_reator(n.meu_id()); j.blindar(); await esp(.3); await foto("armadura")
	n.ir_onibus(true); await esp(2.0); ok(j.tp.cam.current, "ônibus em terceira pessoa"); await foto("onibus"); n.onibus.ir_motos(true); await esp(2.5); ok(j.tp.cam.current and j.tp.corpo.moto == j.moto and j.moto != null, "moto em terceira pessoa"); await foto("moto")
	await apertar("agachar"); await esp(.6); j._cad = 0; j.atirar(); await foto("moto_tras"); n.onibus.ir_posto(true); await esp(2.0); ok(j.tp.cam.current and j.maos == 1 and not j.tp.corpo._arma.visible, "posto em terceira pessoa, sem arma"); await foto("posto")
	j._punhos.socar(); await esp(.12); await foto("soco"); j.so_maos(2); j._saltar(); await esp(.8); await foto("voo"); ok(j.voando, "voa em terceira pessoa"); for g in 4: j.rotation.y = g * TAU / 4; await esp(.35); await foto("giro%d" % g)
	print("FALHAS ", falhas); st.quit()
