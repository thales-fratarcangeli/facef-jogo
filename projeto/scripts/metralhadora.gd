class_name Metralhadora extends Node3D
## Metralhadora giratória de seis canos. Aponta para -Z; a origem fica no punho traseiro.
const BOCA := Vector3(0, .055, -.93)
var giro := 0.0; var calor := 0.0
var _canos: Node3D; var _fita := []; var _brasa: StandardMaterial3D; var _motor: AudioStreamPlayer3D; var _passo := 0.0
static func _metal(cor: Color, rug: float, tex := "rusty_metal_02", met := .9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = cor; m.albedo_texture = load("res://assets/texturas/%s_diff.jpg" % tex); m.metallic = met; m.roughness = rug
	m.normal_enabled = true; m.normal_texture = load("res://assets/texturas/%s_nor.jpg" % tex); m.normal_scale = .35; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * 3.0; return m
func _p(pai: Node3D, malha: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = malha; i.material_override = mat; i.position = pos; i.rotation = rot; pai.add_child(i); return i
func _cil(pai: Node3D, r: float, comp: float, pos: Vector3, mat: Material, rot := Vector3(PI / 2, 0, 0), r2 := -1.0) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.top_radius = r if r2 < 0 else r2; c.bottom_radius = r; c.height = comp; c.radial_segments = 28; c.rings = 1; return _p(pai, c, pos, mat, rot)
func _cx(pai: Node3D, t: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	return _p(pai, Malhas.caixa(t), pos, mat, rot)
func _init() -> void:
	var aco := _metal(Color(.42, .43, .46), .34); var preto := _metal(Color(.16, .16, .17), .5); var claro := _metal(Color(.85, .85, .88), .24); var verde := _metal(Color(.40, .48, .27), .58, "rusty_metal_02", .25); var borracha := StandardMaterial3D.new(); borracha.albedo_color = Color(.025, .025, .028); borracha.roughness = .85
	var latao := StandardMaterial3D.new(); latao.albedo_color = Color(.80, .56, .22); latao.metallic = 1; latao.roughness = .28; var cobre := StandardMaterial3D.new(); cobre.albedo_color = Color(.62, .28, .15); cobre.metallic = 1; cobre.roughness = .35
	var amarelo := StandardMaterial3D.new(); amarelo.albedo_color = Color(.75, .52, .04); amarelo.roughness = .6
	_brasa = _metal(Color(.42, .43, .46), .34); _brasa.emission_enabled = true; _brasa.emission = Color(1, .20, .03); _brasa.emission_energy_multiplier = 0
	var e := Vector3(0, .055, 0)
	# Feixe de canos
	_canos = Node3D.new(); _canos.position = e; add_child(_canos)
	for k in 6:
		var a := k * TAU / 6; var q := Vector3(cos(a), sin(a), 0) * .036
		_cil(_canos, .0115, .30, q + Vector3(0, 0, -.46), aco); _cil(_canos, .0112, .28, q + Vector3(0, 0, -.75), _brasa); _cil(_canos, .0145, .035, q + Vector3(0, 0, -.895), _brasa); _cil(_canos, .0078, .003, q + Vector3(0, 0, -.9135), borracha)
	_cil(_canos, .012, .56, Vector3(0, 0, -.58), preto)
	for z in [-.40, -.60, -.80]:
		_cil(_canos, .053, .016, Vector3(0, 0, z), preto); _cil(_canos, .0555, .006, Vector3(0, 0, z), claro)
		for k in 6: var a := (k + .5) * TAU / 6; _cil(_canos, .0045, .019, Vector3(cos(a), sin(a), 0) * .043 + Vector3(0, 0, z), claro)
	# Corpo, motor e refrigeração
	_cil(self, .064, .17, e + Vector3(0, 0, -.245), preto); _cil(self, .070, .022, e + Vector3(0, 0, -.325), aco); _cil(self, .070, .022, e + Vector3(0, 0, -.165), aco)
	for k in 12: var a := k * TAU / 12; _cx(self, Vector3(.006, .012, .118), e + Vector3(cos(a), sin(a), 0) * .066 + Vector3(0, 0, -.245), aco, Vector3(0, 0, a - PI / 2))
	_cx(self, Vector3(.098, .108, .20), e + Vector3(0, 0, -.055), verde); _cx(self, Vector3(.104, .012, .206), e + Vector3(0, .048, -.055), preto); _cx(self, Vector3(.104, .012, .206), e + Vector3(0, -.050, -.055), preto)
	for x in [-.0505, .0505]: for y in [-.034, .034]: for z in [-.13, -.055, .02]: _cil(self, .0052, .005, e + Vector3(x, y, z), claro, Vector3(0, 0, PI / 2))
	_cil(self, .023, .13, e + Vector3(.030, .062, -.085), preto); _cil(self, .0255, .010, e + Vector3(.030, .062, -.148), aco); _cil(self, .0255, .010, e + Vector3(.030, .062, -.022), aco)
	for z in [-.12, -.105, -.09, -.075, -.06]: _cil(self, .025, .004, e + Vector3(.030, .062, z), aco)
	# Alça de cima, punho com gatilho e apoio da frente
	for z in [-.29, -.20]: _cx(self, Vector3(.012, .068, .012), e + Vector3(-.028, .094, z), preto)
	_cil(self, .0135, .13, e + Vector3(-.028, .130, -.245), borracha)
	_cx(self, Vector3(.030, .105, .042), Vector3(0, -.038, .058), borracha, Vector3(.24, 0, 0)); _cx(self, Vector3(.040, .034, .085), Vector3(0, .018, .055), preto)
	_cil(self, .014, .13, Vector3(-.075, -.030, -.285), borracha); _cx(self, Vector3(.014, .052, .014), Vector3(-.066, -.006, -.335), preto, Vector3(0, 0, -.5)); _cx(self, Vector3(.014, .052, .014), Vector3(-.066, -.006, -.235), preto, Vector3(0, 0, -.5))
	# Caixa de munição com faixas e fita de balas
	_cx(self, Vector3(.115, .150, .190), Vector3(-.125, -.115, -.060), verde); _cx(self, Vector3(.121, .014, .196), Vector3(-.125, -.038, -.060), preto); _cx(self, Vector3(.121, .010, .196), Vector3(-.125, -.188, -.060), preto)
	for k in 4: _cx(self, Vector3(.0012, .020, .034), Vector3(-.1830, -.160, -.125 + k * .044), amarelo, Vector3(.6, 0, 0)); _cx(self, Vector3(.020, .034, .0012), Vector3(-.165 + k * .027, -.160, .0356), amarelo, Vector3(0, 0, .6))
	for k in 11:
		var n := Node3D.new(); add_child(n); _fita.append(n); _cil(n, .0068, .052, Vector3(0, 0, .010), latao); _cil(n, .0058, .022, Vector3(0, 0, -.027), cobre, Vector3(-PI / 2, 0, 0), .0012); _cx(n, Vector3(.016, .004, .012), Vector3(0, .006, .012), preto)
	_por_fita(0)
func _por_fita(f: float) -> void:
	# Arco da caixa até a entrada do corpo.
	var a := Vector3(-.125, -.045, -.08); var b := Vector3(-.150, .150, -.08); var c := Vector3(-.045, .070, -.08)
	for k in _fita.size(): var u := (k + f) / _fita.size(); _fita[k].position = a.lerp(b, u).lerp(b.lerp(c, u), u); var t := (b - a).lerp(c - b, u); _fita[k].rotation.z = atan2(t.y, t.x)
func ligar_som(db: float) -> void:
	_motor = AudioStreamPlayer3D.new(); _motor.stream = Jogo.laco("metra_motor"); _motor.volume_db = db; _motor.unit_size = 4; _motor.max_distance = 35; _motor.panning_strength = .2; add_child(_motor)
func girar(liga: bool, dt: float) -> void:
	giro = move_toward(giro, 1.0 if liga else 0.0, dt * (2.6 if liga else .75)); calor = move_toward(calor, 0, dt * .16)
	if giro > 0: _canos.rotation.z = fmod(_canos.rotation.z + giro * giro * dt * 31.0, TAU)
	_brasa.emission_energy_multiplier = calor * calor * 5.0
	if _motor:
		if giro > .02 and is_visible_in_tree():
			if not _motor.playing: _motor.play()
			_motor.pitch_scale = .35 + giro * .75
		elif _motor.playing: _motor.stop()
func disparou() -> void: calor = minf(1, calor + .016); _passo = fmod(_passo + .5, 1.0); _por_fita(_passo)
