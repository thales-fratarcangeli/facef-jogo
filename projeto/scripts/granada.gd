class_name Granada extends RigidBody3D
## Granada de mão: quica e explode 2,4 s depois de lançada. Só a de quem lançou causa a explosão; a dos outros é cópia visual.
const PAVIO := 2.4
var nivel; var copia := false; var _t := 0.0; var _som := 0
static func modelo() -> Node3D:
	var n := Node3D.new(); var ferro := Metralhadora._metal(Color(.30, .36, .20), .55, "rusty_metal_02", .35); var claro := Metralhadora._metal(Color(.7, .7, .72), .35)
	n.add_child(Comida.torno([[0, -.043], [.014, -.042], [.0235, -.034], [.0245, -.0265], [.0275, -.0255], [.0290, -.0135], [.0265, -.0125], [.0268, -.0105], [.0300, -.0095], [.0300, .0045], [.0270, .0055], [.0268, .0075], [.0285, .0085], [.0265, .0205], [.0235, .0215], [.0200, .029], [.0125, .035], [0, .036]], ferro, 8, .10))
	n.add_child(Comida.torno([[.0100, .032], [.0105, .046], [.0085, .050], [.0085, .056], [0, .057]], claro))
	for x in [[Vector3(.011, .003, .020), Vector3(.004, .057, 0), 0.0], [Vector3(.0025, .060, .011), Vector3(.0315, .026, 0), .20]]: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = x[0]; i.mesh = b; i.position = x[1]; i.rotation.z = x[2]; i.material_override = claro; n.add_child(i)
	var h := MeshInstance3D.new(); var c := BoxMesh.new(); c.size = Vector3(.022, .0025, .011); h.mesh = c; h.position = Vector3(.0165, .0555, 0); h.rotation.z = -.12; h.material_override = claro; n.add_child(h)
	var a := MeshInstance3D.new(); a.name = "Argola"; var t := TorusMesh.new(); t.inner_radius = .0095; t.outer_radius = .0115; t.rings = 24; t.ring_segments = 8; a.mesh = t; a.position = Vector3(-.019, .047, 0); a.rotation.x = PI / 2; a.material_override = claro; n.add_child(a); return n
func _ready() -> void:
	collision_layer = 0; collision_mask = 1 | 2 | 16; mass = .5; continuous_cd = true; contact_monitor = true; max_contacts_reported = 2; angular_damp = 1.2; linear_damp = .15
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = .036; c.shape = s; add_child(c); var f := PhysicsMaterial.new(); f.bounce = .38; f.friction = .7; physics_material_override = f
	var m := modelo(); m.get_node("Argola").queue_free(); add_child(m)
	body_entered.connect(func(b): if b is Gigante or b is Monstro: _t = PAVIO)
	body_entered.connect(func(_b): if Time.get_ticks_msec() - _som > 120 and linear_velocity.length() > .6: _som = Time.get_ticks_msec(); Jogo.tocar3d("lata", global_position, -4, randf_range(1.7, 2.0)))
func _physics_process(dt: float) -> void:
	_t += dt
	if nivel.onibus and is_instance_valid(nivel.facef) and (nivel.facef.dist_de(global_position) < .8 or global_position.z > nivel.facef.global_position.z): _t = PAVIO # não passa reto pelo gigante
	if _t < PAVIO: return
	set_physics_process(false); var p := global_position + Vector3.UP * .1; queue_free()
	if not copia: nivel.explosao(p, 5.0, 340.0)
