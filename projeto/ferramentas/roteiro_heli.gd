extends RefCounted
# Especial do Liro: --teste --heli --saida=pasta. Roda a cutscene inteira e fotografa.
func rodar(n) -> void:
	var st: SceneTree = n.get_tree(); var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	await st.create_timer(1.0).timeout; n._soltar_facef() if n.has_method("_soltar_facef") else null
	await st.create_timer(1.5).timeout; n.disparar_cena("helicoptero", 1); await st.create_timer(.3).timeout; var k := 0; var ok: bool = n.em_cena
	while n.em_cena:
		if saida: await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/h_%02d.png" % [saida, k]); k += 1
		await st.create_timer(.55).timeout
	print("OK    " if ok else "FALHA ", "cutscene do helicóptero rodou"); print("FALHAS: ", 0 if ok else 1); st.quit(0 if ok else 1)
