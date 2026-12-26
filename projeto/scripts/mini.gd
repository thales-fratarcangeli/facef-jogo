class_name Mini extends CharacterBody3D
## Minidemônio nascido de um boleto: rápido, fraco e de vida curta.
const DURACAO := 12.0
var rua := -1.0; var _salto0 := Vector3.ZERO; var _salto1 := Vector3.ZERO; var nivel; var jogador; var vida := 45.0; var uid := 0; var fantoche := false; var alvo_rede := Vector3.ZERO; var giro_rede := 0.0; var _tz := 0.0
var _t := 0.0; var _f := randf() * TAU; var _rota := PackedVector3Array(); var _ir := 0; var _rec := 0.0; var _bate := 0.0; var _fim := -1.0; var _esq: Skeleton3D; var _o := {}; var _mat: ShaderMaterial; var _corpo: Node3D; var _luz: OmniLight3D; var _riso := randf_range(.5, 2)
func _ready() -> void:
	collision_layer = 2; collision_mask = 1 | 32; var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .2; k.height = .86; c.shape = k; c.position.y = .44; add_child(c)
	_corpo = Node3D.new(); add_child(_corpo); _esq = Boneco.montar(JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/criatura_ossos.json")), _o); _corpo.add_child(_esq)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mini.res"); _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/criatura.gdshader"); m.material_override = _mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for t in [["pele", "texturas/worn_plaster_wall_diff.jpg"], ["couro", "texturas/fabric_leather_02_diff.jpg"], ["ruido", "gerados/ruido.png"]]: _mat.set_shader_parameter(t[0], load("res://assets/" + t[1]))
	_mat.set_shader_parameter("furia", 1.0); _esq.add_child(m); m.skin = _esq.create_skin_from_rest_transforms(); m.skeleton = NodePath("..")
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .3, .06); _luz.omni_range = 2.2; _luz.light_energy = 1.1; _luz.position.y = .7; add_child(_luz); _corpo.scale = Vector3.ONE * .05
func levar_tiro(p: Vector3, d: Vector3, mult := 1.0) -> void:
	if _fim >= 0: return
	nivel.sangrar(p, d); nivel.hud.acertou(false); Jogo.tocar3d("carne", p, 1, 1.4); velocity += d * 3; dano(30.0 * mult)
func dano(d: float) -> void:
	if _fim >= 0: return
	if fantoche: Rede.r_dano_mini.rpc_id(1, uid, d); return
	vida -= d; _mat.set_shader_parameter("ferida", .7)
	if vida <= 0: _morrer()
func _morrer() -> void:
	_fim = 0; collision_layer = 0; nivel.minis.erase(self); Jogo.tocar3d("mini_morre", global_position, 9, randf_range(.9, 1.15), 40)
	nivel._fogo(global_position, .4, 14, .7, Color(4.5, 1.4, .3), true); nivel._faiscas(global_position + Vector3.UP * .4, 14, Color(1, .5, .15), 4.0)
func _physics_process(dt: float) -> void:
	_t += dt; _bate -= dt; _riso -= dt
	if _fim >= 0:
		_fim += dt; _corpo.scale = Vector3.ONE * .44 * maxf(.02, 1 - _fim / .45); _luz.light_energy = 3 * maxf(0, 1 - _fim / .45)
		if _fim > .45: queue_free()
		return
	if _t > DURACAO and not fantoche: _morrer(); return
	_corpo.scale = Vector3.ONE * .44 * smoothstep(0, .35, _t)
	if _riso < 0: _riso = randf_range(1.4, 3.2); Jogo.tocar3d("mini_riso%d" % randi_range(1, 3), global_position, 7, randf_range(.9, 1.2), 34)
	if fantoche:
		var va := global_position.distance_to(alvo_rede) * 12; var kk := 1 - exp(-dt * 12); global_position = global_position.lerp(alvo_rede, kk); rotation.y = lerp_angle(rotation.y, giro_rede, kk); _animar(dt, minf(va, 3.7)); return
	if rua >= 0: _na_rua(dt); return
	_tz -= dt
	if _tz <= 0 or not is_instance_valid(jogador): _tz = .5; jogador = nivel.mais_perto(global_position)
	var p: Vector3 = jogador.global_position - global_position; p.y = 0; var dist := p.length(); var alvo := p; var vel := 3.7 if _t > .4 else 0.0
	if dist > 2.5 or not nivel.reto(global_position, jogador.global_position):
		_rec -= dt
		if _rec <= 0: _rec = randf_range(.35, .6); _rota = nivel.caminho(global_position, jogador.global_position); _ir = 1
		while _ir < _rota.size() and Vector2(_rota[_ir].x - global_position.x, _rota[_ir].z - global_position.z).length() < .3: _ir += 1
		if _ir < _rota.size(): alvo = _rota[_ir] - global_position; alvo.y = 0
	if dist < .85: vel = 0
	if jogador.morto: vel = 0
	elif dist < 1.05 and absf(jogador.global_position.y - global_position.y) < 1.2 and _bate <= 0: _bate = 1.1; Jogo.tocar3d("mini_ataque", global_position, 7, randf_range(.95, 1.2)); jogador.ferir(7.0, global_position)
	# Não se amontoam uns nos outros.
	for k in nivel.minis: if k != self and is_instance_valid(k): var s: Vector3 = global_position - k.global_position; s.y = 0; if s.length() < .55 and s.length() > .01: alvo += s.normalized() * alvo.length() * .7
	var d := alvo.normalized(); if d.length() > .1: rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 11))
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(d * vel, dt * 16); velocity = Vector3(h.x, velocity.y - 12 * dt if not is_on_floor() else -.1, h.z); move_and_slide(); nivel.abrir_porta_perto(self, true)
	_animar(dt, Vector2(velocity.x, velocity.z).length())
func _na_rua(dt: float) -> void:
	## Corre atrás do ônibus e pula para dentro pela traseira.
	rotation.y = PI; _animar(dt, 3.7); var b: Vector3 = Onibus.B
	if rua == 0:
		global_position.z -= 5.0 * dt; global_position.x = move_toward(global_position.x, b.x + clampf(global_position.x - b.x, -1.0, 1.0), dt * 1.5)
		if global_position.z < b.z + 7.6: rua = .001; _salto0 = global_position; _salto1 = b + Vector3(randf_range(-.4, .4), Onibus.PISO + .05, 4.4); Jogo.tocar3d("mini_ataque", global_position, 9, 1.0, 40)
	else:
		rua += dt; var u := minf(rua / .65, 1); global_position = _salto0.lerp(_salto1, u) + Vector3.UP * sin(u * PI) * 1.5
		if u >= 1: rua = -1; _t = .5; velocity = Vector3.ZERO
func _r(n: String, x: float, y := 0.0, z := 0.0) -> void: _esq.set_bone_pose_rotation(_o[n], Quaternion.from_euler(Vector3(x, y, z)))
func _animar(dt: float, v: float) -> void:
	_f += dt * (3 + v * 4.6); var a := clampf(v / 3, 0, 1); var s := sin(_f); var c := cos(_f); var g := clampf(_bate - .7, 0, .4) * 3
	_corpo.position.y = absf(c) * .07 * a; _r("quadril", .15, s * .12 * a); _r("coluna", .35 * a + .1, -s * .1); _r("peito", .15 + g * .4); _r("cabeca", -.45, sin(_t * 5) * .12, sin(_t * 3.3) * .22)
	_r("coxa_e", -s * .95 * a - .2); _r("coxa_d", s * .95 * a - .2); _r("canela_e", .3 + maxf(0, c) * 1.3 * a); _r("canela_d", .3 + maxf(0, -c) * 1.3 * a)
	_r("braco_e", -1.5 * a - .4 - g, 0, .45 + s * .2); _r("braco_d", -1.5 * a - .4 - g, 0, -.45 + s * .2); _r("antebraco_e", -.7); _r("antebraco_d", -.7)
