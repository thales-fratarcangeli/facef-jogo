extends Node3D
# Folha de conferência: Facef, bichos invocados e personagens.
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var env := Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.13,.14,.16); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color.WHITE; env.ambient_light_energy=.45; env.tonemap_mode=Environment.TONE_MAPPER_ACES; env.tonemap_exposure=1.5; env.glow_enabled=true
	var we := WorldEnvironment.new(); we.environment=env; add_child(we); var sol := DirectionalLight3D.new(); sol.rotation_degrees=Vector3(-35,-30,0); sol.light_energy=1.7; sol.shadow_enabled=true; add_child(sol)
	var f = load("res://ferramentas/manequim_facef.gd").novo(); f.raiva=.5; f.position=Vector3(-2.9,0,0); f.rotation.y=.25; add_child(f)
	var i := 0
	for n in ["touro","urso","bode"]:
		var m := MeshInstance3D.new(); m.mesh=load("res://assets/gerados/%s.res"%n); m.material_override=Bicho.material(n); m.position=Vector3(-1.2+i*1.9,0,0); m.rotation.y=.85; add_child(m); i+=1
	var c := Camera3D.new(); add_child(c); c.projection=Camera3D.PROJECTION_ORTHOGONAL; c.size=4.3; c.position=Vector3(-.2,1.1,8); c.make_current()
	for k in 25: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]+"/bichos.png"); c.position=Vector3(-2.9,1.45,8); c.size=1.65
	for k in 5: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]+"/facef.png"); i=0
	for id in Elenco.L: var p := Elenco.corpo(id); p.position=Vector3(-2.4+i*.95,-9,0); add_child(p); p.parado(0.0); p.rotation.y=.12; i+=1
	c.position=Vector3(0,-8.1,8); c.size=3.0
	for k in 5: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]+"/elenco.png"); c.position=Vector3(.45,-7.35,8); c.size=.75
	for k in 5: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]+"/rosto.png"); get_tree().quit()
