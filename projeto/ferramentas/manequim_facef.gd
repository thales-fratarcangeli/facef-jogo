extends Node3D
# Facef sem inteligência, só para a cutscene.
var e: Skeleton3D; var o := {}; var m: ShaderMaterial; var raiva := 0.0; var corre := false; var _t := 0.0; var _f := 0.0
static func novo() -> Node3D:
	var n = load("res://ferramentas/manequim_facef.gd").new(); n.e = Boneco.montar(JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/criatura_ossos.json")), n.o); n.add_child(n.e); n.scale = Vector3.ONE * 1.1
	var i := MeshInstance3D.new(); i.mesh = load("res://assets/gerados/criatura.res"); n.m = ShaderMaterial.new(); n.m.shader = load("res://shaders/criatura.gdshader"); i.material_override = n.m
	for t in [["pele", "texturas/worn_plaster_wall_diff.jpg"], ["couro", "texturas/fabric_leather_02_diff.jpg"], ["ruido", "gerados/ruido.png"]]: n.m.set_shader_parameter(t[0], load("res://assets/" + t[1]))
	n.e.add_child(i); i.skin = n.e.create_skin_from_rest_transforms(); i.skeleton = NodePath("..")
	var l := OmniLight3D.new(); l.light_color = Color(1, .28, .06); l.omni_range = 4.5; l.light_energy = 1.6; l.position = Vector3(0, 1.75, .45); n.add_child(l); return n
func r(n: String, x: float, y := 0.0, z := 0.0) -> void: e.set_bone_pose_rotation(o[n], Quaternion.from_euler(Vector3(x, y, z)))
func _process(dt: float) -> void:
	_t += dt; m.set_shader_parameter("furia", raiva); var s := 0.0; var c := 0.0
	if corre: position += basis.z.normalized() * 7 * dt; _f += dt * 13; s = sin(_f); c = cos(_f)
	r("coluna", .22 + sin(_t * 2) * .02, 0, .05); r("peito", .18, -s * .2); r("cabeca", -.28, sin(_t * 1.1) * .08, .14 + (sin(_t * 40) * .1 if fmod(_t, 1.7) < .15 else 0.0))
	r("coxa_e", -s * .8 - .1); r("coxa_d", s * .8 - .1); r("canela_e", .15 + maxf(0, c) * 1.3); r("canela_d", .15 + maxf(0, -c) * 1.3); r("braco_e", -.15 - raiva * .9, 0, .25 + raiva * .3); r("braco_d", -.15 - raiva * .7, 0, -.25 - raiva * .3); r("antebraco_e", -.5 - raiva * .4); r("antebraco_d", -.5 - raiva * .4)
