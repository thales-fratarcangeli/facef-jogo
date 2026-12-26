extends RefCounted
# Corrida e pulo na faculdade: --teste --corrida
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var j = n.jogador; var f = n.facef
	var esp := func(s: float): await st.create_timer(s).timeout
	await esp.call(1.0); f.set_physics_process(false); f.global_position = Vector3(n._cx(10), .05, n._cz(8)); j.global_position = Vector3(n._cx(2), .05, n._cz(5)); j.rotation.y = -PI / 2; await esp.call(.4)
	var y0: float = j.global_position.y; var alto := 0.0; await st.process_frame; Input.action_press("pular"); await st.process_frame; Input.action_release("pular")
	for i in 60: await st.physics_frame; alto = maxf(alto, j.global_position.y - y0)
	ok(alto > .6 and alto < 1.2, "pula %.2f m" % alto); ok(absf(j.global_position.y - y0) < .05 and j.is_on_floor(), "cai no chão")
	j._agachar(); await esp.call(.3); j.pular(); await esp.call(.3); ok(not j.agachado and j.global_position.y - y0 < .1, "agachado: o pulo levanta primeiro")
	for vida in [1.0, .3]:
		f.vida = f.VIDA * vida; f.irado = vida < .5; j.vida = 1e6; j._folego = 1.0; j._cansado = false; j.velocity = Vector3.ZERO; j.global_position = Vector3(n._cx(3), .05, n._cz(5)); j.rotation.y = -PI / 2; f.global_position = Vector3(n._cx(2), .05, n._cz(5)); f._mudar(f.E.CACAR); f._viu = 4.0; f._prox_golpe = 9.0; f.set_physics_process(true)
		var d0: float = f.global_position.distance_to(j.global_position); var x0: float = j.global_position.x; Input.action_press("frente"); await st.process_frame; Input.action_press("correr"); await esp.call(1.9)
		var d1: float = f.global_position.distance_to(j.global_position); var v: float = (j.global_position.x - x0) / 1.9; Input.action_release("correr"); Input.action_release("frente"); f.set_physics_process(false)
		ok(v > 5.5, "corre a %.1f m/s em média" % v); ok(d1 > d0 + .8, "abre distância com ele a %d%% de vida (%.1f para %.1f m)" % [vida * 100, d0, d1]); await esp.call(.5)
	j._corre = false; j.pegar_metralhadora(); await esp.call(1.2); f.global_position = j.global_position + Vector3(5, 0, 0); f.vida = f.VIDA; f.irado = false; var v0: float = f.vida; var t0 := Time.get_ticks_msec(); Input.action_press("atirar")
	for i in 400:
		var d: Vector3 = f.centro() - j.camera.global_position; j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length()); await st.physics_frame
		if Time.get_ticks_msec() - t0 > 4000: break
	Input.action_release("atirar")
	ok(f.vida < v0 - 100, "metralhadora fere (%d em 4 s)" % (v0 - f.vida)); ok(f.pedacos.furos.size() >= 3, "abre buracos no corpo (%d)" % f.pedacos.furos.size()); print("tiros ", j._tiros, " FPS ", Engine.get_frames_per_second(), " nós ", st.get_node_count()); print("FALHAS: ", falhas); st.quit(falhas)
