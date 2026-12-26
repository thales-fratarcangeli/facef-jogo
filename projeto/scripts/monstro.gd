class_name Monstro extends Criatura
## China possuído pelo Facef: brutamontes de 4 braços que corre atrás das motos.
const K := 1.45
class SemPedacos extends Pedacos:
	## A gosma se fecha sozinha: em vez de buracos, espirra e treme.
	func iniciar(b, _m: Mesh) -> void: bicho = b
	func tiro(ponto: Vector3, _d: Vector3, _r: float, _n: int) -> void: bicho.golpe = 1.0; bicho.nivel._faiscas(ponto, 8, Color(.05, .12, .9), 4.0)
	func ao_acaso(n: int) -> void: bicho.golpe = 1.0; for k in mini(n, 4): bicho.nivel._faiscas(bicho.centro() + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0), 16, Color(.05, .12, .9), 6.0)
	func conferir(_f: float) -> void: pass
var demo := false; var golpe := 0.0; var _z := 16.0; var _x := 0.0; var _prox := 4.0; var _ant := -1; var _de := Vector3.ZERO; var _ate := Vector3.ZERO; var _bracos := 1.0
func _ready() -> void:
	collision_layer = 2; collision_mask = 0; var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .50 * K; k.height = 2.25 * K; c.shape = k; c.position.y = 1.13 * K; add_child(c); _forma = c
	_corpo = Node3D.new(); add_child(_corpo); _corpo.scale = Vector3.ONE * K
	_esq = Boneco.montar(JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/monstro_ossos.json")), _o); _corpo.add_child(_esq)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/monstro.res"); _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/monstro.gdshader"); m.material_override = _mat; _mat.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); _mat.set_shader_parameter("couro", load("res://assets/texturas/fabric_leather_02_diff.jpg"))
	_esq.add_child(m); m.skin = _esq.create_skin_from_rest_transforms(); m.skeleton = NodePath("..")
	pedacos = SemPedacos.new(); add_child(pedacos); pedacos.iniciar(self, m.mesh)
	_luz = OmniLight3D.new(); _luz.light_color = Color(.45, .62, 1); _luz.omni_range = 9; _luz.light_energy = 2.2; _luz.position = Vector3(0, 3.0, 2.4); add_child(_luz)
	_laser = Laser.new(); _laser.nivel = nivel; _laser.top_level = true; add_child(_laser); _laser.grossura = 1.8
	_voz = AudioStreamPlayer3D.new(); _voz.unit_size = 20; _voz.max_distance = 120; _voz.position.y = 2.6; add_child(_voz); _fase = randf() * TAU
func _fora_de_vista() -> bool: return false
func olhos() -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * Vector3(0, .12, .12)
func _pontos_olhos() -> Array: var t: Transform3D = _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]); return [t * Vector3(.09, .13, .16), t * Vector3(-.09, .13, .16)]
func centro() -> Vector3: return global_position + Vector3.UP * 1.35 * K
func dist_de(p: Vector3) -> float: return maxf(0, Geometry3D.get_closest_point_to_segment(p, global_position + Vector3.UP * .4, global_position + Vector3.UP * 2.1 * K).distance_to(p) - .5 * K)
func perto(p: Vector3) -> bool: return dist_de(p) < 1.4
func na_linha(o: Vector3, d: Vector3, alc: float) -> bool: var q := Geometry3D.get_closest_points_between_segments(o, o + d * alc, global_position + Vector3.UP * .4, global_position + Vector3.UP * 2.1 * K); return q[0].distance_to(q[1]) < .6 * K
func levar_tiro(ponto: Vector3, direcao: Vector3, mult := 1.0) -> void:
	if estado == E.MORTO: return
	var cabeca: bool = ponto.distance_to(olhos()) < .48
	nivel.sangrar(ponto, direcao); Jogo.tocar3d("carne", ponto, 4, .8, 60); nivel.hud.acertou(cabeca); ser_ferido(ponto, direcao, mult); _por_tiro = true; dano(randf_range(28, 34) * mult * (2.0 if cabeca else 1.0))
func dano(d: float) -> void: super(d if fantoche or _puro else d * (.7 if Rede.ativo else .85))
func _caiu_na_rede() -> void: nivel.onibus.venceu()
func _physics_process(dt: float) -> void:
	golpe = move_toward(golpe, 0, dt * 3); _mat.set_shader_parameter("golpe", golpe)
	if fantoche or demo:
		if demo: _tempo += dt; _animar(dt, vel_anim)
		else: super(dt)
		return
	_tempo += dt; _apanhou -= dt; _prox -= dt; var b: Vector3 = Onibus.B; if estado != E.LASER: _laser.apagar()
	if not is_instance_valid(jogador): jogador = nivel.jogador
	_trocar_alvo(dt); var a: Vector3 = jogador.global_position - b; var az := 10.5 + sin(_semente + _fase * .1) * 1.5; var ax := a.x * .7; var rap := 1.6; var y := 0.0
	match estado:
		E.MORTO: _z += 14 * dt * smoothstep(0, 1.2, _tempo); global_position = b + Vector3(_x, 0, _z); _animar(dt, 0); return
		E.ATACAR: # investida: alcança quem está atrás; quem acelera para a frente escapa
			if _tempo < .95: az = clampf(a.z + 1.7, -3.5, 12); ax = a.x; rap = 3.6
			else: az = _z
			if _tempo > .95 and not _bateu:
				_bateu = true; nivel.onibus.motos.lancar("patada", global_position + Vector3(0, 0, -1.4))
			if _tempo > 1.6: _descansar()
		E.JOGAR:
			if _tempo > .75 and not _jogou: _jogou = true; nivel.onibus.motos.lancar("carro", Vector3(clampf(jogador.global_position.x + randf_range(-.8, .8), b.x - 5, b.x + 5), 0, jogador.global_position.z))
			if _tempo > 1.35: _descansar()
		E.FERIDO: # salto: mira onde a pessoa está e cai em cima
			if _tempo < .45: _de = Vector3(_x, 0, _z)
			elif _tempo < 1.55: var u := (_tempo - .45) / 1.1; _x = lerpf(_de.x, _ate.x, u); _z = lerpf(_de.z, _ate.z, u); y = sin(u * PI) * 6.5
			ax = _x; az = _z
			if _tempo > 2.3: _descansar()
		E.LASER:
			_feixe(dt); if _tempo > CARGA + FEIXE or jogador.morto: _descansar()
		E.CACAR:
			if _prox <= 0 and not jogador.morto and not nivel.em_cena:
				var pesos := [.36, .34, .30, .5 if vida < VIDA * FASE_LASER else 0.0]; if _ant >= 0: pesos[_ant] = 0.0
				var r: float = randf() * (pesos[0] + pesos[1] + pesos[2] + pesos[3]); _ant = 0 if r < pesos[0] else (1 if r < pesos[0] + pesos[1] else (2 if r < pesos[0] + pesos[1] + pesos[2] else 3)); atacar(_ant)
		_: _mudar(E.CACAR)
	_z = lerpf(_z, az, 1 - exp(-dt * rap)); _x = lerpf(_x, clampf(ax, -5, 5), 1 - exp(-dt * rap)); global_position = b + Vector3(_x, y, _z)
	var d: Vector3 = jogador.global_position - global_position; rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z) if d.z < -.5 else PI, 1 - exp(-dt * 6)); _animar(dt, 3.0)
func atacar(q: int) -> void:
	_ant = q
	match q:
		0: _mudar(E.ATACAR); falar("rugido", 8, .7); nivel.onibus.motos.avisar("ELE VAI TE PEGAR! ACELERA!")
		1: _mudar(E.JOGAR); _jogou = false; falar("ferida1", 8, .5)
		2: _mudar(E.FERIDO); _ate = Vector3(clampf(jogador.global_position.x - Onibus.B.x, -4.5, 4.5), 0, jogador.global_position.z - Onibus.B.z); nivel.onibus.motos.lancar("salto", Onibus.B + _ate); falar("grito", 8, .5)
		3: _preparar_laser()
func _descansar() -> void: _mudar(E.CACAR); _prox = randf_range(1.7, 3.2) * (1.0 if vida > VIDA * .5 else .7) * (.8 if irado else 1.0)
func _animar(dt: float, v: float) -> void:
	vel_anim = v; _peso = 1 - exp(-dt * 13); var t := Time.get_ticks_msec() * .001 + _semente
	_furia = move_toward(_furia, 1.0, dt * 2); _mat.set_shader_parameter("furia", _furia)
	if _bracos < 1 or demo: for o in ["braco2_e", "braco2_d"]: _esq.set_bone_pose_scale(_o[o], Vector3.ONE * maxf(.02, _bracos))
	if estado == E.MORTO:
		var q := smoothstep(0, 1.1, _tempo); _corpo.rotation.x = q * PI * .48; _corpo.position.y = .25 * q; _mat.set_shader_parameter("vivo", 1 - q)
		for s in [["_e", 1.0], ["_d", -1.0]]: _r("braco" + s[0], -1.6 * q, 0, .5 * s[1]); _r("braco2" + s[0], -.9 * q, 0, .4 * s[1]); _r("coxa" + s[0], .2 * q); _r("canela" + s[0], .5 * q)
		return
	var cor := clampf(v / 2.5, 0, 1); _fase += dt * lerpf(1.6, 11.5, cor); var s := sin(_fase); var c := cos(_fase); var pas := int(_fase / PI)
	if pas != _passo: _passo = pas; if v > 1: Jogo.tocar3d("explosao", global_position, -13, 1.1, 60); if not nivel.em_cena: nivel.jogador.tremer(.12)
	_corpo.position.y = absf(c) * .22 * cor; var resp := sin(t * 2.1) * .03
	_r("quadril", .30 * cor, s * .10 * cor, c * .06 * cor); _r("coluna", .10 + .26 * cor + resp, -s * .12 * cor); _r("peito", .06 + .16 * cor + resp, -s * .12 * cor); _r("pescoco", -.10 - .22 * cor); _r("cabeca", -.06 - .34 * cor, sin(t * .9) * .16, sin(t * 1.7) * .08)
	_r("coxa_e", -s * 1.05 * cor - .25 * cor, 0, .06); _r("coxa_d", s * 1.05 * cor - .25 * cor, 0, -.06); _r("canela_e", .10 + maxf(0, c) * 1.5 * cor); _r("canela_d", .10 + maxf(0, -c) * 1.5 * cor); _r("pe_e", s * .35 * cor); _r("pe_d", -s * .35 * cor)
	var arma := 0.0; var bate := 0.0; var salta := 0.0
	if estado == E.ATACAR: arma = smoothstep(.15, .6, _tempo) * (1 - smoothstep(.82, .95, _tempo)); bate = smoothstep(.82, .95, _tempo) * (1 - smoothstep(1.2, 1.6, _tempo))
	elif estado == E.JOGAR: arma = smoothstep(0, .45, _tempo) * (1 - smoothstep(.62, .76, _tempo)); bate = smoothstep(.62, .76, _tempo) * (1 - smoothstep(.95, 1.3, _tempo))
	elif estado == E.FERIDO: salta = smoothstep(.3, .6, _tempo) * (1 - smoothstep(1.45, 1.6, _tempo)); bate = smoothstep(1.45, 1.55, _tempo) * (1 - smoothstep(1.9, 2.3, _tempo)); arma = salta
	for l in [["_e", 1.0, s], ["_d", -1.0, -s]]:
		_r("braco" + l[0], lerpf(l[2] * 1.05 * cor - .35 * cor, -2.6, arma) - 1.15 * bate, 0, l[1] * (.10 * (1 - cor) + .25 * arma - .55 * bate)); _r("antebraco" + l[0], -.35 - .75 * cor - .5 * arma + .4 * bate); _r("mao" + l[0], -.25 + sin(t * 5 + l[1]) * .15)
		_r("braco2" + l[0], lerpf(-l[2] * .55 * cor - .55, -1.7, arma) - 1.0 * bate, 0, l[1] * (.15 + .4 * arma - .45 * bate)); _r("antebraco2" + l[0], -.65 - .4 * sin(t * 3.1 + l[1] * 2) * .4 + .3 * bate); _r("mao2" + l[0], -.35 + sin(t * 6.3 + l[1]) * .25)
	if salta > 0: _r("coxa_e", -1.1 * salta); _r("coxa_d", -.5 * salta); _r("canela_e", 1.3 * salta); _r("canela_d", 1.1 * salta)
