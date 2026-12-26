class_name Wilson extends Boneco
## Motorista do ônibus: barriga, bigode, boné e um cigarro que nunca apaga.
var _brasa: StandardMaterial3D; var _fumo: CPUParticles3D; var _tr := randf() * 6.0; var cigarro: Node3D
static func criar() -> Wilson:
	var b := Wilson.new(); Gente.corpo(b, "wilson"); b._acender(); return b
func _acender() -> void:
	var a := BoneAttachment3D.new(); a.bone_name = "cabeca"; esq.add_child(a); cigarro = Node3D.new(); var bc: Array = Gente.dados("wilson").boca; cigarro.position = Vector3(bc[0], bc[1], bc[2] - .004); cigarro.rotation = Vector3(PI / 2 + .18, 0, -.25); a.add_child(cigarro)
	for x in [[.0042, .052, .044, Color(.86, .85, .82)], [.0043, .020, .012, Color(.72, .42, .16)]]:
		var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = x[0]; c.bottom_radius = x[0]; c.height = x[1]; c.radial_segments = 10; i.mesh = c; i.position.y = x[2]; var m := StandardMaterial3D.new(); m.albedo_color = x[3]; m.roughness = .9; i.material_override = m; cigarro.add_child(i)
	var p := MeshInstance3D.new(); var cp := CylinderMesh.new(); cp.top_radius = .0036; cp.bottom_radius = .0044; cp.height = .006; p.mesh = cp; p.position.y = .073; _brasa = StandardMaterial3D.new(); _brasa.albedo_color = Color(.1, .02, .01); _brasa.emission_enabled = true; _brasa.emission = Color(1, .25, .04); p.material_override = _brasa; cigarro.add_child(p)
	_fumo = CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * .10; var mf := StandardMaterial3D.new(); mf.albedo_texture = load("res://assets/gerados/fumaca.png"); mf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mf.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; mf.vertex_color_use_as_albedo = true; q.material = mf; _fumo.mesh = q
	_fumo.amount = 14; _fumo.lifetime = 2.6; _fumo.local_coords = false; _fumo.direction = Vector3.UP; _fumo.spread = 10; _fumo.gravity = Vector3(.03, .10, 0); _fumo.initial_velocity_min = .08; _fumo.initial_velocity_max = .16; _fumo.scale_amount_min = .35; _fumo.scale_amount_max = 1.5
	var g := Gradient.new(); g.set_color(0, Color(.8, .8, .82, .26)); g.set_color(1, Color(.7, .7, .72, 0)); _fumo.color_ramp = g; _fumo.position.y = .078; _fumo.visibility_range_end = 14; cigarro.add_child(_fumo)
func parado(t: float) -> void:
	## De tempos em tempos leva a mão ao cigarro e puxa.
	super(t); var u := fmod(t + _tr, 7.5); var s := smoothstep(0, .7, u) * (1 - smoothstep(2.1, 2.9, u)); r("braco_d", -.62 * s, .30 * s, -.03); r("antebraco_d", -.22 - 2.05 * s, .55 * s, 0); r("cabeca", -.02 + .06 * s, sin(t * .37) * .2 * (1 - s))
	r("braco_e", .12, 0, .10); r("antebraco_e", -.5); if _brasa: _brasa.emission_energy_multiplier = 1.2 + 5.0 * s
