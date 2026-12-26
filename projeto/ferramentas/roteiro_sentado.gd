extends RefCounted
# Fotos de lado dos seis nas motos e da escopeta: --teste --sentado --saida=pasta
var k := 0; var saida := ""; var n
func foto(x: String) -> void:
	k += 1; if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [saida, k, x])
func rodar(m) -> void:
	n = m; var st: SceneTree = n.get_tree(); var esp := func(s: float): await st.create_timer(s).timeout; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var j = n.jogador; j.vida = 1e6; if is_instance_valid(n.facef): n.facef.set_physics_process(false); n.facef.visible = false
	j.global_position = Vector3(n._cx(1), .05, n._cz(5)); j.rotation.y = -PI / 2; j._pitch = -.02; await esp.call(1.0); await foto("arma"); j._cad = 0; j.atirar(); await st.process_frame; await st.process_frame; await foto("tiro"); await esp.call(.33); await foto("bombeia"); await esp.call(.6); Input.action_press("mirar"); await esp.call(.5); await foto("mira"); Input.action_release("mirar"); await esp.call(.3); j.recarregar(); await esp.call(.65); await foto("recarga"); await esp.call(1.4)
	print("a"); n.ir_onibus(true); print("b"); await esp.call(1.5); print("c"); n.onibus.ir_motos(true); print("d"); await esp.call(2.5); print("e"); n.onibus.motos._prox = 999; if is_instance_valid(n.facef): n.facef._prox = 999
	var cam := Camera3D.new(); cam.fov = 42; n.add_child(cam); var l := OmniLight3D.new(); l.light_energy = 3; l.omni_range = 8; n.add_child(l); var i := 0
	for id in Elenco.L:
		print(id); var r := Remoto.new(); r.id = id; r.nivel = n; n.add_child(r); var mo := Moto.nova(id, false); n.add_child(mo); mo.global_position = j.global_position + Vector3(2.2, 0, 0); r.moto = mo; r.global_position = mo.global_position; r.rotation.y = 0.0; r.set_physics_process(false); r._primeiro = false
		for v in [[0.0, Vector3(2.6, 1.3, -.6), "lado"], [PI, Vector3(-2.2, 1.6, 1.6), "tras"]]:
			r.rotation.y = v[0]; r._giro = v[0]; r._alvo = mo.global_position; for q in 3: r._physics_process(.03); mo.global_position = j.global_position + Vector3(2.2, 0, 0); r.global_position = mo.global_position; r._physics_process(.001); cam.look_at_from_position(mo.global_position + v[1], mo.global_position + Vector3(0, .95, 0)); l.global_position = mo.global_position + v[1] + Vector3.UP; cam.make_current(); await st.process_frame
			await foto(id + "_" + v[2])
		r.queue_free(); mo.queue_free(); i += 1
	st.quit()
