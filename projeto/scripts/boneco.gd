class_name Boneco extends Node3D
## Corpo inteiro de um personagem, com esqueleto e poses por código.
static var _ossos: Array
var esq: Skeleton3D; var o := {}; var fase := randf() * TAU; var semente := randf() * 50.0
static func novo(id: String) -> Boneco:
	var b := Boneco.new()
	Gente.corpo(b, id)
	return b
static func montar(l: Array, o: Dictionary) -> Skeleton3D:
	var e := Skeleton3D.new()
	for i in l.size():
		o[l[i][0]] = e.add_bone(l[i][0]); var p := int(l[i][1]); var a := Vector3(l[i][2][0], l[i][2][1], l[i][2][2])
		if p >= 0: e.set_bone_parent(i, p); a -= Vector3(l[p][2][0], l[p][2][1], l[p][2][2])
		e.set_bone_rest(i, Transform3D(Basis(), a)); e.set_bone_pose_position(i, a)
	return e
func r(n: String, x: float, y := 0.0, z := 0.0) -> void: esq.set_bone_pose_rotation(o[n], Quaternion.from_euler(Vector3(x, y, z)))
func alcancar(a: String, m: String, p: String, alvo: Vector3, polo: Vector3) -> void:
	## Junta de dois ossos (braço ou perna): leva a ponta `p` até `alvo`, com a dobra apontando para `polo` (os dois no mundo).
	var inv := esq.global_transform.affine_inverse(); var t := inv * alvo; var pai := esq.get_bone_global_pose(esq.get_bone_parent(o[a])); var qp := pai.basis.get_rotation_quaternion()
	var d1 := esq.get_bone_pose_position(o[m]); var d2 := esq.get_bone_pose_position(o[p]); var s := pai * esq.get_bone_pose_position(o[a]); var l1 := d1.length(); var l2 := d2.length()
	var v := t - s; var L := clampf(v.length(), absf(l1 - l2) + .02, l1 + l2 - .004); v = v.normalized(); var c := clampf((l1 * l1 + L * L - l2 * l2) / (2 * l1 * L), -1, 1)
	var f := inv.basis * polo; f = (f - v * f.dot(v)).normalized(); var meio := s + v * l1 * c + f * l1 * sqrt(1 - c * c)
	var q1 := Quaternion(d1.normalized(), (qp.inverse() * (meio - s)).normalized()); esq.set_bone_pose_rotation(o[a], q1)
	esq.set_bone_pose_rotation(o[m], Quaternion(d2.normalized(), ((qp * q1).inverse() * (s + v * L - meio)).normalized()))
## Rosto vivo: pisca, desvia o olhar e abre a boca enquanto fala (falar(segundos)).
var quem := ""; var _fala := 0.0; var _tp := randf_range(1, 4); var _pisca := 1.0; var _to := 1.0; var _olhar := Vector2.ZERO; var _alvo := Vector2.ZERO
func falar(s: float) -> void: _fala = s
func _process(dt: float) -> void:
	if not o.has("olho_e") or not is_visible_in_tree(): return
	_tp -= dt; _to -= dt; _pisca += dt / .17; _fala = maxf(0, _fala - dt)
	if Falas.falando.get(quem, 0) > Time.get_ticks_msec(): _fala = maxf(_fala, .12)
	if _tp < 0: _tp = randf_range(1.8, 5.5); _pisca = 0.0
	if _to < 0: _to = randf_range(.6, 2.6); _alvo = Vector2(randf_range(-.30, .30), randf_range(-.12, .12)) if randf() < .55 else Vector2.ZERO
	_olhar = _olhar.lerp(_alvo, 1 - exp(-dt * 22)); var pp := sin(clampf(_pisca, 0, 1) * PI) * .62 - _olhar.y * .5; var tm := Time.get_ticks_msec() * .001 + semente
	for l in ["_e", "_d"]: r("olho" + l, -_olhar.y, _olhar.x); r("palpebra" + l, pp)
	r("mandibula", (.05 + .13 * absf(sin(tm * 11.0) * sin(tm * 6.3 + 1.0))) * minf(1, _fala * 6))
func parado(t: float) -> void:
	t += semente; var s := sin(t * 1.5) * .018; esq.position.y = 0
	r("coluna", .03 + s); r("peito", s); r("cabeca", -.02 - s, sin(t * .37) * .22, sin(t * .29) * .04)
	for l in [["_e", 1.0], ["_d", -1.0]]: r("braco" + l[0], s, 0, .03 * l[1]); r("antebraco" + l[0], -.22 + s, 0, 0); r("coxa" + l[0], -.03, 0, .035 * l[1]); r("canela" + l[0], .05); r("pe" + l[0], -.02, .12 * l[1], 0)
func andar(dt: float, vel: float, olhar := 0.0) -> void:
	fase += dt * vel * 4.1; var s := sin(fase); var c := cos(fase); var a := clampf(vel / 1.3, 0, 1.7)
	esq.position.y = -.018 * a + absf(c) * .022 * a
	r("quadril", .02, s * .08 * a, c * .03 * a); r("coluna", .05 * a, -s * .06 * a, -c * .02); r("peito", .02, -s * .08 * a); r("cabeca", -.04, olhar + s * .03, sin(semente + fase * .13) * .05)
	r("coxa_e", -s * .46 * a - .06); r("coxa_d", s * .46 * a - .06); r("canela_e", .08 + maxf(0, c) * .85 * a); r("canela_d", .08 + maxf(0, -c) * .85 * a); r("pe_e", s * .20 * a); r("pe_d", -s * .20 * a)
	r("braco_e", s * .38 * a, 0, .05); r("braco_d", -s * .38 * a, 0, -.05); r("antebraco_e", -.28 - maxf(0, -s) * .3 * a); r("antebraco_d", -.28 - maxf(0, s) * .3 * a)
const PLACAS := {0: [Color(.42, .012, .012), .26, .85, 0.0], 1: [Color(.80, .50, .14), .24, .95, 0.0], 2: [Color(.035, .037, .042), .42, .8, 0.0], 3: [Color.BLACK, .2, 0.0, 2.6]}
var _arm: MeshInstance3D
func armadura(ja := true) -> void:
	## Armadura do reator, no mesmo esqueleto. Com ja = false ela começa invisível e cresce com montar_placas().
	if _arm: return
	_arm = MeshInstance3D.new(); _arm.mesh = load("res://assets/gerados/armadura.res"); esq.add_child(_arm); _arm.skin = Gente.pele_padrao(); _arm.skeleton = NodePath("..")
	for i in _arm.mesh.get_surface_count():
		var c: Array = PLACAS[int(_arm.mesh.surface_get_name(i))]; var s := ShaderMaterial.new(); s.shader = load("res://shaders/armadura.gdshader"); s.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png"))
		s.set_shader_parameter("cor", c[0]); s.set_shader_parameter("rug", c[1]); s.set_shader_parameter("metal", c[2]); s.set_shader_parameter("luz", c[3]); _arm.set_surface_override_material(i, s)
	montar_placas(3.0 if ja else 0.0)
func montar_placas(d: float) -> void:
	for i in _arm.mesh.get_surface_count(): _arm.get_surface_override_material(i).set_shader_parameter("monta", d)
	for m in esq.get_children():
		if m is MeshInstance3D and m != _arm:
			for i in m.mesh.get_surface_count(): var s: Material = m.get_surface_override_material(i); if s: s.set_shader_parameter("some", d - .12)
		elif m is BoneAttachment3D and m.get_child_count() > 0 and m.get_child(0) is Olhos: m.visible = d < .42
func carregar_reator(c: float) -> void:
	for i in _arm.mesh.get_surface_count(): _arm.get_surface_override_material(i).set_shader_parameter("carga", c)
