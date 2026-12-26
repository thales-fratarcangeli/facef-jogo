extends SceneTree
func _initialize():
	var a := OS.get_cmdline_user_args(); root.size=Vector2i(1500,900)
	var env := Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.16,.17,.19); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color.WHITE; env.ambient_light_energy=.5; env.tonemap_mode=Environment.TONE_MAPPER_ACES; env.tonemap_exposure=1.4
	var we := WorldEnvironment.new(); we.environment=env; root.add_child(we); var sol := DirectionalLight3D.new(); sol.rotation_degrees=Vector3(-35,-30,0); sol.light_energy=1.6; sol.shadow_enabled=true; root.add_child(sol)
	var i := 0
	for id in Elenco.L: var c := Elenco.corpo(id); c.position.x=-2.6+i*.92; c.rotation.y=.3; root.add_child(c); i+=1
	var f := MeshInstance3D.new(); f.mesh=load("res://assets/gerados/criatura.res"); var s := ShaderMaterial.new(); s.shader=load("res://shaders/criatura.gdshader")
	for p in [["pele","texturas/worn_plaster_wall_diff.jpg"],["couro","texturas/fabric_leather_02_diff.jpg"],["ruido","gerados/ruido.png"]]: s.set_shader_parameter(p[0],load("res://assets/"+p[1]))
	f.material_override=s; f.position.x=3.1; f.rotation.y=-.3; f.scale=Vector3.ONE*1.12; root.add_child(f)
	var luva := Elenco.luva("liro"); var fz := Node3D.new(); fz.position=Vector3(-1.6,2.55,0); fz.scale=Vector3.ONE*1.6; root.add_child(fz); fz.add_child(Doze.modelo())
	for x in ["mao_fuzil_direita","mao_fuzil_esquerda"]: var m := MeshInstance3D.new(); m.mesh=load("res://assets/gerados/%s.res"%x); m.material_override=luva; fz.add_child(m)
	var jo := MeshInstance3D.new(); jo.mesh=load("res://assets/gerados/mao_joia.res"); jo.material_override=Elenco.luva("positanga"); jo.position=Vector3(1.2,2.5,0); jo.scale=Vector3.ONE*2.6; root.add_child(jo)
	var c := Camera3D.new(); root.add_child(c); c.projection=Camera3D.PROJECTION_ORTHOGONAL; c.size=3.6; c.position=Vector3(0,1.4,8)
	for k in 20: await process_frame
	root.get_texture().get_image().save_png(a[0]); c.position=Vector3(3.1,1.93,8); c.size=.75
	for k in 5: await process_frame
	root.get_texture().get_image().save_png(a[1]); quit()
