extends Node
## Abertura: roda inteira (ou --pular) e confere que a partida começa. Fotos em --saida.
var _t := 0.0; var _n := 0; var _saida := ""; var _pulou := false; var _u := 0.0
func rodar(c: Node) -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): _saida = a.get_slice("=", 1)
	c.get_tree().root.add_child.call_deferred(self)
func _process(dt: float) -> void:
	_t += dt; var c := get_tree().current_scene; var pular: bool = "--pular" in OS.get_cmdline_user_args()
	if pular and _t > (3 if not Rede.host else 9) and not _pulou: _pulou = true; await get_tree().process_frame; Input.action_press("interagir"); await get_tree().process_frame; await get_tree().process_frame; Input.action_release("interagir")
	if _saida != "" and DisplayServer.get_name() != "headless" and _t > _u: _u = _t + 1.6; _foto()
	if c and c.scene_file_path.ends_with("ambiente.tscn") and "--rede" in OS.get_cmdline_user_args():
		if not c.pronto: return
		set_process(false); var lim := 25.0
		while lim > 0 and is_instance_valid(c) and (Rede.remotos.is_empty() or not c.reator_pos.is_finite()): await get_tree().create_timer(.5).timeout; lim -= .5
		if not is_instance_valid(c): print("FALHA a partida fechou antes da hora"); print("FALHAS 1"); get_tree().quit(); return
		var ok: bool = Rede.remotos.size() == 1 and c.reator_pos.is_finite() and c.reator_pos != Vector3.ZERO
		print("OK    " if ok else "FALHA ", "abertura online: %s vê %d amigo(s), reator em %s" % ["host" if Rede.host else "amigo", Rede.remotos.size(), c.reator_pos]); print("FALHAS ", 0 if ok else 1); await get_tree().create_timer(8 if Rede.host else 1).timeout; get_tree().quit()
	elif c and c.scene_file_path.ends_with("ambiente.tscn"): print("OK abertura %s levou à partida em %.1f s" % ["pulada" if pular else "inteira", _t]); print("FALHAS 0"); _foto(); set_process(false); await get_tree().create_timer(2).timeout; get_tree().quit()
	elif _t > 110 or (pular and _t > 25): print("FALHA abertura não terminou"); print("FALHAS 1"); get_tree().quit()
func _foto() -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(_saida + "/ab_%02d.png" % _n); _n += 1
