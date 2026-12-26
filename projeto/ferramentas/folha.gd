extends SceneTree
# Folha de contato: cada modelo visto de frente (+Z) e em 3/4.
func _initialize():
	var a := OS.get_cmdline_user_args(); var lista := a.slice(1); root.size=Vector2i(1500,1000)
	var env := Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.4,.42,.45); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color.WHITE; env.ambient_light_energy=.7
	var we := WorldEnvironment.new(); we.environment=env; root.add_child(we)
	var sol := DirectionalLight3D.new(); sol.rotation_degrees=Vector3(-40,30,0); root.add_child(sol)
	var col := 6
	for i in lista.size():
		var m: Node3D = load("res://assets/modelos/%s/%s.gltf"%[lista[i],lista[i]]).instantiate(); root.add_child(m)
		var cx := AABB(); var pri := true
		for n in m.find_children("*","MeshInstance3D",true,false):
			var q: AABB = n.global_transform*n.get_aabb(); cx = q if pri else cx.merge(q); pri=false
		var e: float = 1.7/maxf(cx.size.x,maxf(cx.size.y,cx.size.z)); m.scale=Vector3.ONE*e; m.rotation.y=-.45
		m.position=Vector3((i%col)*2.0,-(i/col)*2.1,0)-Basis(Vector3.UP,-.45)*cx.get_center()*e
		var l := Label3D.new(); l.text="%s %.2v"%[lista[i],cx.size]; l.font_size=26; l.position=Vector3((i%col)*2.0,-(i/col)*2.1-.98,1.2); root.add_child(l)
	var c := Camera3D.new(); root.add_child(c); c.projection=Camera3D.PROJECTION_ORTHOGONAL; c.size=8.4; c.position=Vector3(5,-3.15,10)
	for i in 20: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
