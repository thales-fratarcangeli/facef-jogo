class_name Moto extends Node3D
## Moto de estrada montada por código. A frente é -Z; as rodas tocam o chão em y = 0.
const CORES := {"talao": Color(.75, .75, .78), "liro": Color(.10, .16, .07), "apu": Color(.75, .28, .02), "china": Color(.80, .55, .02), "ceo": Color(.02, .02, .025), "positanga": Color(.02, .10, .55)}
var _rodas := []; var gira := 0.0; var _guidao: Node3D
static func nova(id: String, farol := true) -> Moto: var m := Moto.new(); m._montar(CORES.get(id, Color(.5, .02, .02)), farol); return m
func _m(c: Color, r := .4, me := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r; m.metallic = me; return m
func _bloco(t: Vector3, p: Vector3, m: Material, giro := Vector3.ZERO, pai: Node3D = null) -> void: var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.rotation = giro; i.material_override = m; (pai if pai else self).add_child(i)
func _bola(r: Vector3, p: Vector3, m: Material, giro := Vector3.ZERO, pai: Node3D = null) -> void: var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 28; s.rings = 14; i.mesh = s; i.scale = r; i.position = p; i.rotation = giro; i.material_override = m; (pai if pai else self).add_child(i)
func _tubo(a: Vector3, b: Vector3, r: float, m: Material, pai: Node3D = null) -> void:
	var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 14; i.mesh = c; i.material_override = m; var y := (b - a).normalized(); var x := y.cross(Vector3(.31, .12, .94)).normalized(); i.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) / 2); (pai if pai else self).add_child(i)
func _roda(z: float, larg: float, pneu: Material, metal: Material, pai: Node3D) -> void:
	var n := Node3D.new(); n.position = Vector3(0, .33, z); pai.add_child(n); var i := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = .20; t.outer_radius = .335; t.rings = 36; t.ring_segments = 12; i.mesh = t; i.rotation.z = PI / 2; i.scale.y = larg; i.material_override = pneu; n.add_child(i)
	var a := MeshInstance3D.new(); var u := TorusMesh.new(); u.inner_radius = .195; u.outer_radius = .225; a.mesh = u; a.rotation.z = PI / 2; a.material_override = metal; n.add_child(a)
	for k in 6: var g := k * PI / 6; var d := Vector3(0, cos(g), sin(g)) * .21; _tubo(-d, d, .007, metal, n)
	for s in [-1, 1]: var q := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .13; c.bottom_radius = .13; c.height = .006; q.mesh = c; q.rotation.z = PI / 2; q.position.x = .075 * s; q.material_override = metal; n.add_child(q)
	_rodas.append(n)
func _montar(cor: Color, farol: bool) -> void:
	var pint := _m(cor, .18, .35); pint.clearcoat_enabled = true; var cromo := _m(Color(.75, .76, .78), .16, 1.0); var ferro := _m(Color(.07, .07, .075), .45, .8); var pneu := _m(Color(.018, .018, .018), .9); var couro := _m(Color(.03, .022, .018), .55)
	var luz := _m(Color.BLACK); luz.emission_enabled = true; luz.emission = Color(1, .93, .78); luz.emission_energy_multiplier = 6.0; var verm := luz.duplicate(); verm.emission = Color(1, .03, .02); verm.emission_energy_multiplier = 3.0
	_roda(.70, 1.5, pneu, cromo, self); _bola(Vector3(.10, .13, .30), Vector3(0, .66, .72), pint, Vector3(-.15, 0, 0)); _bloco(Vector3(.10, .05, .03), Vector3(0, .66, 1.02), verm)
	for s in [-1, 1]: _tubo(Vector3(.09 * s, .33, .70), Vector3(.09 * s, .42, .15), .020, ferro); _tubo(Vector3(.10 * s, .36, .66), Vector3(.11 * s, .72, .50), .024, cromo); _tubo(Vector3(.08 * s, .30, -.22), Vector3(.05 * s, .82, -.46), .020, ferro); _tubo(Vector3(.08 * s, .30, -.22), Vector3(.08 * s, .30, .22), .020, ferro); _tubo(Vector3(.05 * s, .82, -.46), Vector3(.07 * s, .70, .55), .020, ferro); _tubo(Vector3(.12 * s, .34, .08), Vector3(.24 * s, .34, .08), .014, cromo)
	# motor em V, com aletas
	_bloco(Vector3(.22, .22, .34), Vector3(0, .40, 0), ferro); for g in [-.42, .42]: for k in 6: _bloco(Vector3(.19, .014, .17), Vector3(0, .53 + k * .030, -.02) + Vector3(0, 0, g * (.16 + k * .045)), cromo, Vector3(g, 0, 0))
	_tubo(Vector3(.10, .46, -.12), Vector3(.17, .27, .10), .028, cromo); _tubo(Vector3(.17, .27, .10), Vector3(.18, .30, .92), .038, cromo); _tubo(Vector3(.10, .48, .12), Vector3(.17, .36, .28), .028, cromo); _tubo(Vector3(.17, .36, .28), Vector3(.18, .39, .88), .034, cromo)
	_bola(Vector3(.15, .13, .29), Vector3(0, .90, -.18), pint, Vector3(.10, 0, 0)); _bola(Vector3(.035, .015, .035), Vector3(0, 1.03, -.20), cromo); _bola(Vector3(.16, .065, .28), Vector3(0, .80, .30), couro, Vector3(-.06, 0, 0)); _bola(Vector3(.12, .05, .16), Vector3(0, .87, .62), couro, Vector3(-.12, 0, 0))
	_guidao = Node3D.new(); add_child(_guidao); _roda(-.88, 1.1, pneu, cromo, _guidao); _bola(Vector3(.075, .07, .26), Vector3(0, .665, -.86), pint)
	for s in [-1, 1]: _tubo(Vector3(.085 * s, .33, -.88), Vector3(.085 * s, 1.02, -.56), .022, cromo, _guidao); _tubo(Vector3(.06 * s, 1.02, -.56), Vector3(.20 * s, 1.13, -.50), .014, cromo, _guidao); _tubo(Vector3(.20 * s, 1.13, -.50), Vector3(.40 * s, 1.09, -.32), .014, cromo, _guidao); _tubo(Vector3(.31 * s, 1.105, -.40), Vector3(.41 * s, 1.088, -.31), .020, couro, _guidao); _tubo(Vector3(.24 * s, 1.13, -.46), Vector3(.30 * s, 1.27, -.50), .006, cromo, _guidao); _bola(Vector3(.055, .035, .010), Vector3(.31 * s, 1.29, -.50), cromo, Vector3.ZERO, _guidao)
	_bola(Vector3(.10, .10, .09), Vector3(0, .95, -.72), cromo, Vector3.ZERO, _guidao); _bola(Vector3(.085, .085, .03), Vector3(0, .95, -.795), luz, Vector3.ZERO, _guidao)
	var pn := _m(Color(.02, .02, .02), .2); pn.emission_enabled = true; pn.emission = Color(.9, .35, .08); pn.emission_energy_multiplier = .22; for s in [-1, 1]: _bola(Vector3(.032, .032, .008), Vector3(.055 * s, 1.10, -.58), pn, Vector3(-.7, 0, 0), _guidao)
	if farol: var f := SpotLight3D.new(); f.position = Vector3(0, .98, -.85); f.rotation.x = -.06; f.spot_range = 42; f.spot_angle = 26; f.spot_attenuation = .6; f.light_energy = 13; f.light_color = Color(1, .94, .80); f.shadow_enabled = false; add_child(f)
const BANCO := Vector3(0, .945, .24) # onde fica o quadril de quem está sentado
func sentar(b: Boneco, olha := 0.0, mao_e := true, mao_d := true) -> void:
	## Quadril no banco, pés nas pedaleiras e mãos no guidão, seja qual for a altura da pessoa. olha: quanto o tronco vira.
	b.esq.position = Vector3.ZERO; b.global_basis = global_basis.orthonormalized() * Basis(Vector3.UP, PI); b.global_position = to_global(BANCO) - b.global_basis * b.esq.get_bone_rest(b.o["quadril"]).origin
	var inc := .46 * (1.0 - minf(1, absf(olha) / 1.2)); b.r("quadril", .10); b.r("coluna", inc * .6, olha * .5); b.r("peito", inc * .5, olha * .5); b.r("cabeca", -inc * .9 - .08)
	for l: Array in [["_e", -1.0], ["_d", 1.0]]:
		var s: float = l[1]; b.alcancar("coxa" + l[0], "canela" + l[0], "pe" + l[0], to_global(Vector3(.20 * s, .43, .06)), global_basis * Vector3(.45 * s, .5, -1)); var g := b.esq.get_bone_global_pose(b.o["canela" + l[0]]).basis.get_rotation_quaternion(); b.esq.set_bone_pose_rotation(b.o["pe" + l[0]], g.inverse())
		if mao_e if s < 0 else mao_d: b.alcancar("braco" + l[0], "antebraco" + l[0], "mao" + l[0], _guidao.to_global(Vector3(.355 * s, 1.135, -.28)), global_basis * Vector3(.8 * s, -.7, .3))
func rodar(dt: float, vel: float, curva := 0.0) -> void:
	for r in _rodas: r.rotate_x(-vel * dt / .33)
	_guidao.rotation.y = lerpf(_guidao.rotation.y, -curva * .16, 1 - exp(-dt * 8))
