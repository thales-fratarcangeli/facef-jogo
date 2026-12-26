extends SceneTree
# Fotografa modelos: godot --path . -s ferramentas/ver.gd -- saida.png caminho...
func _initialize():
	var a := OS.get_cmdline_user_args()
	var raiz := Node3D.new(); root.add_child(raiz)
	var env := Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.35,.37,.4); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color.WHITE; env.ambient_light_energy=.5
	var we := WorldEnvironment.new(); we.environment=env; raiz.add_child(we)
	var sol := DirectionalLight3D.new(); sol.rotation_degrees=Vector3(-40,35,0); raiz.add_child(sol)
	var m: Node3D = load(a[1]).instantiate(); raiz.add_child(m)
	for n in m.find_children("*","Node3D",true,false): print(n.name," ",n.position)
	var c := Camera3D.new(); raiz.add_child(c); c.projection=Camera3D.PROJECTION_ORTHOGONAL; c.size=.42; c.near=.01
	c.position=Vector3(.03,.09,1); 
	for i in 20: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
