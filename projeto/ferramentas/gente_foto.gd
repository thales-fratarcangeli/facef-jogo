extends Node3D
# --saida=pasta : fotos de corpo e rosto da turma toda
func _ready() -> void:
	var saida := "/tmp"; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.16, .17, .19); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.6, .65, .75); e.ambient_light_energy = .22; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.ssao_enabled = true; we.environment = e; add_child(we)
	for q in [[Vector3(-35, 35, 0), Color(1, .94, .86), .75], [Vector3(-20, -140, 0), Color(.55, .7, 1), 0.5]]: var l := DirectionalLight3D.new(); l.rotation_degrees = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.shadow_enabled = true; add_child(l)
	var ch := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(30, 30); ch.mesh = pl; var mc := StandardMaterial3D.new(); mc.albedo_color = Color(.25, .25, .26); ch.material_override = mc; add_child(ch); var c := Camera3D.new(); add_child(c); c.make_current(); var b := []; var ids := Elenco.L.keys() + ["wilson"]; var i := 0
	for id in ids: var x: Boneco = Wilson.criar() if id == "wilson" else Elenco.corpo(id); add_child(x); x.position.x = (i - 3) * .95; b.append(x); i += 1; x.semente = 0; x.parado(0.0)
	var t := 0
	for v in [[0.0, "frente"], [PI, "costas"], [.6, "andar"]]:
		for x in b: x.rotation.y = v[0]; if v[1] == "andar": x.fase = 1.0; x.andar(0.01, 1.6)
		c.fov = 32; c.look_at_from_position(Vector3(0, 1.15, 6.4), Vector3(0, .92, 0)); for k in 8: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(saida + "/a%d_%s.png" % [t, v[1]]); t += 1
	for x in b: x.rotation.y = 0; x.parado(0.0)
	i = 0
	for x in b:
		x.rotation.y = .35; var p: Vector3 = x.position + Vector3(0, 1.66 if ids[i] != "apu" else 1.60, 0); c.fov = 22; c.look_at_from_position(p + Vector3(0, .02, 1.35), p); for k in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(saida + "/r%d_%s.png" % [i, ids[i]]); i += 1
	for k in b.size():
		var x: Boneco = b[k]; x.rotation.y = 0; x.parado(0.0); await get_tree().process_frame; var p: Vector3 = x.esq.global_transform * x.esq.get_bone_global_pose(x.o["mao_e"]).origin + Vector3(0, -.08, 0)
		for v in [[Vector3(.75, .05, .35), "fora"], [Vector3(.05, .05, .8), "frente"]]:
			c.fov = 24; c.look_at_from_position(p + v[0], p); for q in 5: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(saida + "/m%d_%s.png" % [k, v[1]])
	get_tree().quit()
