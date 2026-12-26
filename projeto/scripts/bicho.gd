class_name Bicho extends CharacterBody3D
const VIS := {"touro": [Color(.050,.030,.020), Color(.012,.009,.008), Color(.36,.30,.20), Color(.08,1,.28), Vector3(.098,1.155,1.13), .8], "urso": [Color(.105,.055,.026), Color(.030,.016,.010), Color(.05,.045,.04), Color(1,.08,.05), Vector3(.072,1.085,1.135), .8], "bode": [Color(.34,.33,.30), Color(.15,.145,.14), Color(.13,.11,.10), Color(.25,.65,1), Vector3(.070,1.315,.755), 1.5]}
static func material(t: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/bicho.gdshader"); m.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); var v: Array = VIS[t]
	for i in 6: m.set_shader_parameter(["cor", "cor2", "osso", "brilho", "olho", "forca"][i], v[i])
	return m
## Bichos invocados: o bode Anti-FACEF (luta sozinho) e o touro e o urso (montáveis).
var tipo := "touro"; var nivel; var jogador; var duracao := 30.0; var ja := []; var com_dono := false; var fantoche := false; var alvo_rede := Vector3.ZERO; var giro_rede := 0.0
var _t := 0.0; var _f := 0.0; var _fim := -1.0; var _esq: Skeleton3D; var _o := {}; var _mat: ShaderMaterial; var _corpo: Node3D; var _usar: Interagivel; var _atq := -1.0; var _cad := .6; var _rota := PackedVector3Array(); var _ir := 0; var _rec := 0.0; var _v := 0.0; var _passo := 0
const VOZ := {"touro": "mugido", "urso": "urso_voz", "bode": "bode_voz"}
func _ready() -> void:
	collision_layer = 0; collision_mask = 1 | 32; var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .28; k.height = 1.1; c.shape = k; c.position.y = .56; add_child(c)
	_corpo = Node3D.new(); add_child(_corpo); _esq = Boneco.montar(JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/%s_ossos.json" % tipo)), _o); _corpo.add_child(_esq)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/%s.res" % tipo); _mat = material(tipo); m.material_override = _mat; _mat.set_shader_parameter("aparece", 0.0); _esq.add_child(m); m.skin = _esq.create_skin_from_rest_transforms(); m.skeleton = NodePath("..")
	var l := OmniLight3D.new(); l.light_color = VIS[tipo][3]; l.omni_range = 3.2; l.light_energy = .9; l.position = Vector3(0, 1.3, .9); _corpo.add_child(l)
	if tipo != "bode" and not fantoche: _usar = Interagivel.novo("Montar no " + tipo, Vector3(.75, 1.4, 2.0), func(j): j.montar_em(self)); _usar.get_child(0).position.y = .75; add_child(_usar)
	Jogo.tocar3d(VOZ[tipo], global_position, 7)
func resta() -> float: return maxf(0, duracao - _t)
func montar() -> void: com_dono = true; _usar.collision_layer = 0; Jogo.tocar3d(VOZ[tipo], global_position, 5, 1.1)
func desmontar() -> void: com_dono = false; _usar.collision_layer = 4; _v = 0
func atacar() -> void: ja.clear(); _atq = 0; Jogo.tocar3d(VOZ[tipo], global_position, 8, randf_range(1.05, 1.2))
func seguir(p: Vector3, giro: float, v: float) -> void:
	rotation.y = lerp_angle(rotation.y, giro, .25); global_position = p - Vector3(sin(rotation.y), 0, cos(rotation.y)) * .12; _v = v
func sumir() -> void:
	if _fim >= 0: return
	_fim = 0; nivel.bichos.erase(self); nivel.fantoches.erase(self); if _usar: _usar.collision_layer = 0
	if com_dono: jogador.desmontar()
	Jogo.tocar3d(VOZ[tipo], global_position, 2, .75)
func _physics_process(dt: float) -> void:
	_t += dt; _cad -= dt
	if _fim >= 0:
		_fim += dt; _mat.set_shader_parameter("aparece", clampf(1 - _fim / .9, 0, 1)); if _fim > .9: queue_free()
	else:
		_mat.set_shader_parameter("aparece", clampf(_t / .8, 0, 1))
		if fantoche: var kk := 1 - exp(-dt * 13); global_position = global_position.lerp(alvo_rede, kk); rotation.y = lerp_angle(rotation.y, giro_rede, kk)
		elif _t > duracao: sumir()
		elif tipo == "bode": _lutar(dt)
	if _atq >= 0: _atq += dt; if _atq > (.9 if tipo == "touro" else .6): _atq = -1
	_animar(dt)
func _lutar(dt: float) -> void:
	## Persegue o Facef, dá cabeçadas e o derruba do teto.
	var f = nivel.facef; _v = 0
	if not is_instance_valid(f) or f.estado == f.E.MORTO or _t < .7: return
	var d: Vector3 = f.global_position - global_position; d.y = 0; var alvo := d; var vel := 6.0
	if d.length() > 2.2 or not nivel.reto(global_position, f.global_position):
		_rec -= dt
		if _rec <= 0: _rec = .35; _rota = nivel.caminho(global_position, f.global_position); _ir = 1
		while _ir < _rota.size() and Vector2(_rota[_ir].x - global_position.x, _rota[_ir].z - global_position.z).length() < .35: _ir += 1
		if _ir < _rota.size(): alvo = _rota[_ir] - global_position; alvo.y = 0
	if d.length() < 1.15: vel = 0
	if d.length() < 1.6 and _cad <= 0:
		_cad = .95; atacar(); f._cair(); f._impacto = f.global_basis.inverse() * d.normalized(); f.dano(48.0); Jogo.tocar3d("carne", f.centro(), 5, .8); nivel._faiscas(f.centro(), 14, VIS.bode[3], 5.0)
	var n := alvo.normalized(); if n.length() > .1: rotation.y = lerp_angle(rotation.y, atan2(n.x, n.z), 1 - exp(-dt * 10))
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(n * vel, dt * 22); velocity = Vector3(h.x, velocity.y - 12 * dt if not is_on_floor() else -.1, h.z); move_and_slide(); _v = Vector2(get_real_velocity().x, get_real_velocity().z).length(); nivel.abrir_porta_perto(self, true)
func _r(n: String, x: float, y := 0.0, z := 0.0) -> void: _esq.set_bone_pose_rotation(_o[n], _esq.get_bone_pose_rotation(_o[n]).slerp(Quaternion.from_euler(Vector3(x, y, z)), .35))
func _animar(dt: float) -> void:
	_f += dt * (_v * (1.9 if tipo == "urso" else 2.1)); var a := clampf(_v / 3.0, 0, 1); var gal := clampf((_v - 3) / 3, 0, 1); var t := _t; var s := sin(_f); var c := cos(_f)
	var p := int(_f / PI); if p != _passo: _passo = p; if _v > .6: Jogo.tocar3d("passo%d" % randi_range(1, 4), global_position, 3 if tipo != "bode" else -3, .6 if tipo != "bode" else 1.3, 22)
	_corpo.position.y = absf(s) * .05 * gal; _corpo.rotation.x = s * .06 * gal
	var g := 0.0; if _atq >= 0: g = sin(clampf(_atq / (.9 if tipo == "touro" else .6), 0, 1) * PI)
	# Passo cruzado no andar; no galope, os pares dianteiro e traseiro se juntam.
	for l in [["_e", 0.0], ["_d", PI]]:
		var fd := sin(_f + l[1] * (1 - gal * .75)); var ft := sin(_f + PI * .5 + PI * gal * .5 + l[1] * (1 - gal * .75)); var cd := cos(_f + l[1] * (1 - gal * .75)); var ct := cos(_f + PI * .5 + PI * gal * .5 + l[1] * (1 - gal * .75))
		_r("f" + l[0], -fd * .62 * a); _r("ff" + l[0], maxf(0, cd) * .95 * a); _r("t" + l[0], -ft * .60 * a); _r("tt" + l[0], maxf(0, ct) * .85 * a)
	if tipo == "urso" and g > 0: _r("f_d", -1.9 * g, 0, .3 * g); _r("ff_d", -.5 * g); _r("dorso", -.35 * g, .25 * g)
	else: _r("dorso", s * .04 * gal)
	var baixa := g * (.75 if tipo != "urso" else -.2); _r("pescoco", sin(t * 1.4) * .03 + baixa * .6 + a * .08, sin(t * .7) * .10 * (1 - a)); _r("cabeca", sin(t * 1.1) * .04 + baixa * .5, sin(t * .53) * .16 * (1 - a), sin(t * 2.7) * .02); _r("rabo", .1 + a * .3, sin(t * 2.4) * .4)
