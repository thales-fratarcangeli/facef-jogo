class_name Criatura extends CharacterBody3D
## FACEF, o demônio: vaga, escuta, persegue e ataca. Animação de ossos feita por código.
enum E {PARADO, VAGAR, INVESTIGAR, CACAR, ATACAR, FERIDO, MORTO, JOGAR, LASER}
enum M {CHAO, PAREDE, TETO, CAINDO}
const FASE_TETO := .50   # abaixo disto escala paredes e teto
const FASE_BOLETO := .25 # abaixo disto joga boletos
static var _pele: Skin
var nivel; var jogador
var fantoche := false; var alvo_rede := Vector3.INF; var giro_rede := Quaternion.IDENTITY; var vel_anim := 0.0; var _pede_cair := false; var _tz := 0.0 # rede
var estado := E.PARADO
const FASE_LASER := .10  # abaixo disto fica furioso: solta laser pelos olhos e aguenta mais tiro
const VIDA := 4200.0
const GOLPE := 21.0     # dano de cada golpe: 5 para matar
const RESPIRO := 1.25    # pausa entre um golpe e outro
var _prox_golpe := 0.0
var vida := VIDA
var irado := false # sobreviveu ao satélite: aguenta muito mais, corre e bate mais
var corredor := true; var modo := M.CHAO; var _parede := {}; var _t_modo := 0.0; var _p0 := Vector3.ZERO; var _prox_subida := 1.0; var _prox_boleto := 1.0; var _vy := 0.0; var _jogou := false; var _forma: CollisionShape3D; var _acum := 0.0; var _furia := 0.0; var _luz: OmniLight3D
var _tempo := 0.0; var _fase := 0.0; var _viu := 0.0; var _bateu := false
var _rota := PackedVector3Array(); var _ir := 0; var _recalc := 0.0; var _ultimo := Vector3.ZERO
var _esq: Skeleton3D; var _o := {}; var _mat: ShaderMaterial; var _corpo: Node3D
var _voz: AudioStreamPlayer3D; var _bafo: AudioStreamPlayer3D; var _gemer := 2.0; var _peso := 0.0; var _passo := 0; var _impacto := Vector3.ZERO; var _tique := 0.0; var _semente := randf() * 100.0
var _laser: Laser; var _mira_l := Vector3.ZERO; var _prox_laser := 0.0; var _tl := 0.0; var _apanhou := 0.0; var _by := 0.0; var _lado_morte := 1.0; var pedacos: Pedacos; var _por_tiro := false

func _ready() -> void:
	collision_layer = 2; collision_mask = 1 | 8 | 32; floor_snap_length = .35
	var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .27; k.height = 1.82; c.shape = k; c.position.y = .92; add_child(c); _forma = c
	_corpo = Node3D.new(); add_child(_corpo)
	_esq = Boneco.montar(JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/criatura_ossos.json")), _o); _corpo.add_child(_esq)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/criatura.res"); _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/criatura.gdshader"); m.material_override = _mat
	for t in [["pele", "texturas/worn_plaster_wall_diff.jpg"], ["couro", "texturas/fabric_leather_02_diff.jpg"], ["ruido", "gerados/ruido.png"]]: _mat.set_shader_parameter(t[0], load("res://assets/" + t[1]))
	_esq.add_child(m); m.skin = _esq.create_skin_from_rest_transforms(); m.skeleton = NodePath("..")
	pedacos = Pedacos.new(); add_child(pedacos); pedacos.iniciar(self, m.mesh)
	var ba := BoneAttachment3D.new(); _esq.add_child(ba); ba.bone_name = "cabeca"
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .28, .06); _luz.omni_range = 4.5; _luz.light_energy = .7; _luz.position = Vector3(0, .12, .30); ba.add_child(_luz)
	_corpo.scale = Vector3.ONE * 1.1; _laser = Laser.new(); _laser.nivel = nivel; _laser.top_level = true; add_child(_laser)
	_voz = AudioStreamPlayer3D.new(); _voz.unit_size = 11; _voz.max_distance = 60; _voz.position.y = 1.6; add_child(_voz)
	_bafo = AudioStreamPlayer3D.new(); _bafo.stream = Jogo.laco("respira"); _bafo.volume_db = 2; _bafo.unit_size = 5; _bafo.max_distance = 22; _bafo.pitch_scale = randf_range(.9, 1.05); _bafo.position.y = 1.6; add_child(_bafo); _bafo.play()
	_fase = randf() * TAU; rotation.y = randf() * TAU; _gemer = randf_range(1, 9)

func falar(n: String, db := 0.0, t := 1.0) -> void:
	Rede.falar(n, db, t); _voz.stream = Jogo.som(n); _voz.volume_db = db; _voz.pitch_scale = t * randf_range(.93, 1.07); _voz.play()

func ouvir(onde: Vector3, alcance: float) -> void:
	if estado in [E.MORTO, E.CACAR, E.ATACAR, E.FERIDO, E.JOGAR, E.LASER]: return
	if global_position.distance_to(onde) < alcance: _ultimo = onde; _mudar(E.INVESTIGAR)

func afastar(p: Vector3) -> void:
	## O jogador morreu: larga a caçada longe dele, com a mesma vida e os mesmos ferimentos.
	if modo != M.CHAO: _modo(M.CHAO)
	rotation = Vector3(0, rotation.y, 0); velocity = Vector3.ZERO; _vy = 0; global_position = p; _ultimo = p; _viu = 0; _laser.apagar(); _mudar(E.PARADO)
func _mudar(e: E) -> void:
	estado = e; _tempo = 0.0; _rota = PackedVector3Array(); _recalc = 0.0; _bateu = false

func _ve() -> bool:
	var d: Vector3 = jogador.global_position - global_position; var dist := d.length()
	var alc := 15.0 if jogador.lanterna.visible else 7.0
	if jogador.agachado: alc *= .6
	if dist > alc: return false
	if dist > 2.2 and estado != E.CACAR and global_basis.z.dot(d.normalized()) < .25: return false
	return nivel.livre(olhos(), jogador.camera.global_position)

func receber(p: Vector3, q: Quaternion, e: int, m: int, v: float, va: float) -> void:
	## Estado vindo do host.
	if alvo_rede == Vector3.INF: global_position = p; global_basis = Basis(q)
	alvo_rede = p; giro_rede = q; vel_anim = va; if vida - v > 150: pedacos.ao_acaso(4)
	vida = v; pedacos.conferir(vida / VIDA); _mat.set_shader_parameter("ferida", clampf(1.0 - vida / VIDA, 0, 1))
	if m != modo:
		var caiu := modo == M.CAINDO and m == M.CHAO; _modo(m as M)
		if m == M.PAREDE: nivel.subiu()
		if caiu: Jogo.tocar3d("explosao", p, -8, 1.7, 30); jogador.tremer(clampf(1.1 - p.distance_to(jogador.global_position) / 8, 0, .8)); nivel._fogo(p, .5, 10, .9, Color(.3, .28, .25, .5), false)
	if e != estado:
		if e == E.CACAR and estado in [E.PARADO, E.VAGAR, E.INVESTIGAR]: nivel.avistado(self)
		estado = e as E; _tempo = 0
		if e == E.MORTO: collision_layer = 0; _caiu_na_rede()
func _caiu_na_rede() -> void: nivel.hud.legenda("O Facef caiu! Corram para a saída!", 5)
func _trocar_alvo(dt: float) -> void:
	_tz -= dt
	if _tz > 0 or not Rede.ativo: return
	_tz = .4; var m := 1e9; var a = jogador
	for j in nivel.alvos():
		var d: float = global_position.distance_to(j.global_position) * (.7 if j == jogador else 1.0) + (1000.0 if j.morto else 0.0)
		if d < m: m = d; a = j
	jogador = a
func _physics_process(dt: float) -> void:
	_tempo += dt
	if fantoche:
		if alvo_rede != Vector3.INF: var k := 1 - exp(-dt * 13); global_position = alvo_rede if global_position.distance_to(alvo_rede) > 3 else global_position.lerp(alvo_rede, k); global_basis = Basis(global_basis.get_rotation_quaternion().slerp(giro_rede, k))
		_animar(dt, vel_anim)
		if estado == E.LASER: _feixe(dt)
		else: _laser.apagar()
		return
	if estado != E.LASER: _laser.apagar()
	if not is_instance_valid(jogador): jogador = nivel.jogador
	_trocar_alvo(dt)
	if estado == E.MORTO:
		var yc: float = nivel.altura(global_position) + .05
		if global_position.y > yc: _vy += 12 * dt; global_position.y = maxf(yc, global_position.y - _vy * dt)
		_animar(dt, 0); return
	if jogador.morto: _mudar(E.PARADO) if estado in [E.CACAR, E.ATACAR, E.FERIDO, E.JOGAR, E.LASER] else null
	var alvo := Vector3.ZERO; var vel := 0.0; var ve: bool = not jogador.morto and _ve()
	var dist: float = global_position.distance_to(jogador.global_position)
	if ve and estado not in [E.CACAR, E.ATACAR, E.FERIDO, E.JOGAR, E.LASER]:
		_viu += dt * (3.0 if dist < 4 else 1.4)
		if _viu > .55: _mudar(E.CACAR); falar("rugido", 5); nivel.avistado(self)
	elif estado != E.CACAR: _viu = maxf(0, _viu - dt * .5)
	_prox_golpe -= dt; _prox_subida -= dt; _prox_boleto -= dt; _prox_laser -= dt; _apanhou -= dt
	if _escalar(dt, ve): return
	match estado:
		E.PARADO:
			if _tempo > 3.5: _ultimo = nivel.ponto_aleatorio(global_position, 14.0); _mudar(E.VAGAR)
		E.VAGAR, E.INVESTIGAR:
			vel = .75 if estado == E.VAGAR else 1.7
			alvo = _seguir(_ultimo, dt)
			if _tempo > 1.0 and (global_position.distance_to(_ultimo) < 1.0 or _tempo > 25): _mudar(E.PARADO)
		E.CACAR:
			vel = lerpf(4.3, 5.6, 1.0 - vida / VIDA) * (1.12 if irado else 1.0)
			if ve: _viu = 4.0; _ultimo = jogador.global_position
			else:
				_viu -= dt
				if _viu > 2.5: _ultimo = jogador.global_position
				elif _viu <= 0: _mudar(E.INVESTIGAR)
			alvo = (jogador.global_position - global_position) if ve and dist < 5 and nivel.reto(global_position, jogador.global_position) else _seguir(_ultimo, dt)
			if dist < 1.2: vel = 0
			if vida < VIDA * FASE_LASER and _prox_laser <= 0 and ve and dist > 1.6: _preparar_laser()
			elif dist < 1.75 and ve and _prox_golpe <= 0: _mudar(E.ATACAR); falar("ataque", 2)
			elif vida < VIDA * FASE_BOLETO and _prox_boleto <= 0 and ve and dist > 2.4: _mudar(E.JOGAR); _jogou = false; falar("ferida1", 4, .6)
		E.ATACAR:
			alvo = jogador.global_position - global_position; vel = 2.6 if dist > 1.25 else 0.0
			if _tempo > .42 and not _bateu:
				_bateu = true
				if dist < 2.25 and not jogador.morto: jogador.ferir(GOLPE, global_position)
			if _tempo > 1.05: _mudar(E.CACAR); _viu = 4.0; _prox_golpe = RESPIRO * (.9 if irado else 1.0)
		E.JOGAR:
			alvo = _seguir(jogador.global_position, dt); vel = 2.2 if dist > 1.5 else 0.0 # joga andando
			if _tempo > .42 and not _jogou: _jogou = true; _prox_boleto = randf_range(6, 8); _arremessar(2)
			if _tempo > 1.0: _mudar(E.CACAR); _viu = 4.0
		E.LASER:
			alvo = jogador.global_position - global_position; vel = 1.3 if dist > 3.0 and nivel.reto(global_position, jogador.global_position) else 0.0
			_feixe(dt)
			if _tempo > CARGA + FEIXE or jogador.morto: _prox_laser = randf_range(3.5, 5.0); _mudar(E.CACAR); _viu = 4.0
		E.FERIDO:
			if _tempo > .45: _mudar(E.CACAR); _viu = 4.0
	alvo.y = 0
	var dirv := alvo.normalized()
	# Levando tiro ele não para: avança em zigue-zague.
	if _apanhou > 0 and estado == E.CACAR and dist > 3.0: dirv = dirv.rotated(Vector3.UP, sin(Time.get_ticks_msec() * .006 + _semente) * .6)
	if dirv.length() > .1: rotation.y = lerp_angle(rotation.y, atan2(dirv.x, dirv.z), 1 - exp(-dt * (7.0 if vel > 1.5 else 3.0)))
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(dirv * vel, dt * 9)
	velocity = Vector3(h.x, velocity.y - 12 * dt if not is_on_floor() else -.1, h.z)
	move_and_slide()
	nivel.abrir_porta_perto(self, estado == E.CACAR)
	_gemer -= dt
	if _gemer < 0 and not _voz.playing: _gemer = randf_range(1.8, 4) if estado == E.CACAR else randf_range(4, 9); falar("gemido%d" % randi_range(1, 3), 5)
	_animar(dt, Vector2(get_real_velocity().x, get_real_velocity().z).length())

func dist_de(p: Vector3) -> float: return p.distance_to(centro())
func perto(p: Vector3) -> bool: return global_position.distance_to(p) < 2.3
func na_linha(o: Vector3, d: Vector3, alc: float) -> bool: var v := centro() - o; var ao := v.dot(d); return ao > 0 and ao < alc + .6 and (v - d * ao).length() < .95
func _fora_de_vista() -> bool: return not has_meta("lugar") and global_position.distance_squared_to(nivel.jogador.global_position) > 900
func olhos() -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * Vector3(0, .1, .1)
func centro() -> Vector3: return to_global(Vector3(0, .5 if modo in [M.PAREDE, M.TETO] else 1.1, 0))

const CARGA := .9; const FEIXE := 1.9
func _pontos_olhos() -> Array:
	var t: Transform3D = _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]); return [t * Vector3(.112, .063, .12), t * Vector3(-.052, .063, .12)]
func _preparar_laser() -> void:
	_mudar(E.LASER); _tl = 0; falar("carga", 9, .7); nivel.avisar_laser()
	var lado: Vector3 = jogador.global_basis.x * (1.4 if randf() < .5 else -1.4); _mira_l = jogador.global_position + Vector3.UP * 1.1 + lado
func _feixe(dt: float) -> void:
	## Carrega e dispara. A mira persegue o jogador mais devagar do que ele corre: dá para fugir ou se esconder.
	_mat.set_shader_parameter("furia", 2.5 + sin(_tempo * 40) * .8)
	if not fantoche: _mira_l = _mira_l.move_toward(jogador.global_position + Vector3.UP * 1.1, dt * (1.0 if _tempo < CARGA else 3.1))
	if _tempo < CARGA: _laser.apagar(); _tl = 0; return
	var ol := _pontos_olhos(); var o: Vector3 = (ol[0] + ol[1]) / 2; var d := (_mira_l - o).normalized()
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 45, 17)); var fim: Vector3 = h.position if h else o + d * 45
	if _tl == 0: Jogo.tocar3d("raio", o, 9, .75, 70); if h: nivel.decalque("buraco", fim, h.normal, .5)
	_laser.tracar(ol, fim, dt); var antes := int(_tl / .2); _tl += dt
	if fantoche or int(_tl / .2) == antes: return
	if Rede.ativo: Rede.r_laser.rpc(_mira_l)
	if h: nivel.decalque("buraco", fim, h.normal, .22)
	for j in nivel.alvos():
		if j.morto: continue
		var b: Vector3 = j.global_position; var q := Geometry3D.get_closest_points_between_segments(o, fim, b + Vector3.UP * .3, b + Vector3.UP * (1.1 if j.agachado else 1.7))
		if q[0].distance_to(q[1]) < .36: j.ferir(7.0, o)
func _arremessar(n: int) -> void:
	var mao: Vector3 = _esq.global_transform * _esq.get_bone_global_pose(_o["mao_e"]).origin
	for i in n: nivel.jogar_boleto(mao, jogador.global_position + Vector3(randf_range(-1.1, 1.1), .3, randf_range(-1.1, 1.1)))

# ---------- parede e teto ----------
func _modo(m: M) -> void:
	modo = m; _t_modo = 0; _p0 = global_position; _rota = PackedVector3Array(); velocity = Vector3.ZERO
	var baixo := m in [M.PAREDE, M.TETO]; var k: CapsuleShape3D = _forma.shape; k.radius = .36 if baixo else .27; k.height = 1.05 if baixo else 1.82; _forma.position.y = .55 if baixo else .92

func _virar(cima: Vector3, frente: Vector3, dt: float, rapidez := 11.0) -> void:
	var z := frente - cima * frente.dot(cima)
	if z.length() < .05: z = global_basis.z - cima * global_basis.z.dot(cima)
	if z.length() < .05: z = cima.cross(Vector3.RIGHT)
	z = z.normalized(); global_basis = global_basis.orthonormalized().slerp(Basis(cima.cross(z), cima, z), 1 - exp(-dt * rapidez)).orthonormalized()

func _achar_parede() -> Dictionary:
	# Precisa haver parede livre embaixo e em cima: assim não sobe atravessando armário.
	var e := get_world_3d().direct_space_state; var melhor := {}; var md := 9.0
	for i in 8:
		var d := Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)); var a := {}; var ok := true
		for y in [2.7, 1.5, .5]:
			var o := Vector3(global_position.x, _by + y, global_position.z); var h := e.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 2.4, 17))
			if h.is_empty() or absf(h.normal.y) > .2: ok = false; break
			if a.is_empty(): a = h
			elif absf(o.distance_to(h.position) - Vector3(global_position.x, _by + 2.7, global_position.z).distance_to(a.position)) > .12: ok = false; break
		if ok and d.dot(-a.normal) > .9:
			var dd := Vector2(a.position.x - global_position.x, a.position.z - global_position.z).length()
			if dd < md: md = dd; melhor = a
	return melhor

func _cair() -> void:
	if fantoche: _pede_cair = true; return
	if modo in [M.CHAO, M.CAINDO]: return
	var alto := modo == M.TETO or global_position.y > _by + 1.1
	_modo(M.CAINDO); _vy = 0
	if alto: global_position.y = _by + 1.0
	var c: Vector2i = nivel._livre_perto(global_position); if c.x >= 0: global_position.x = c.x * .3; global_position.z = c.y * .3

func _escalar(dt: float, ve: bool) -> bool:
	## Devolve true enquanto o Facef estiver fora do chão.
	_t_modo += dt; var pj: Vector3 = jogador.global_position; var plano := Vector2(pj.x - global_position.x, pj.z - global_position.z).length(); var v := 0.0
	if modo == M.CHAO:
		if estado != E.CACAR or nivel.destruida or vida > VIDA * FASE_TETO or _prox_subida > 0 or vida < VIDA * FASE_LASER or plano < 3.0 or nivel.no_hall(global_position): return false
		_by = nivel.altura(global_position)
		_prox_subida = .4; _parede = _achar_parede()
		if _parede.is_empty(): return false
		_modo(M.PAREDE); falar("grito", 4, .7); nivel.subiu()
	if modo != M.CAINDO:
		if estado != E.CACAR or jogador.morto or vida < VIDA * FASE_LASER: _cair() # furioso, desce para soltar o laser
		elif ve: _viu = 4.0; _ultimo = pj
		else:
			_viu -= dt
			if _viu <= 0: _cair()
	match modo:
		M.PAREDE:
			var n: Vector3 = _parede.normal; var base: Vector3 = _parede.position + n * .03; v = 3.0
			if _t_modo < .3: global_position = _p0.lerp(Vector3(base.x, _by + .7, base.z), smoothstep(0, .3, _t_modo)); _virar(n, Vector3.UP, dt, 14)
			elif global_position.y < _by + 2.5: global_position = Vector3(base.x, global_position.y + 3.0 * dt, base.z); _virar(n, Vector3.UP, dt, 14); _t_modo = .31
			elif _t_modo < .62: global_position = Vector3(base.x, _by + 2.5, base.z).lerp(Vector3(base.x, _by + 2.97, base.z) + n * .55, smoothstep(.31, .6, _t_modo)); _virar(Vector3.DOWN, n, dt, 12)
			else: _modo(M.TETO)
		M.TETO:
			v = 4.4; var d := _seguir(_ultimo, dt); d.y = 0
			var prox: Vector3 = global_position + d.normalized() * .5
			if nivel._celula(prox.x, prox.z) in ["D", "#"] or nivel.no_hall(prox) or _t_modo > 11: _cair() # porta: precisa descer para passar
			elif plano < 1.5 and ve: _cair(); falar("rugido", 5, 1.15)
			elif d.length() > .1:
				global_position += d.normalized() * minf(v * dt, d.length()); global_position.y = _by + 2.97; _virar(Vector3.DOWN, d.normalized(), dt, 9)
				if vida < VIDA * FASE_BOLETO and _prox_boleto <= 0 and ve: _prox_boleto = randf_range(6, 8); _arremessar(1)
		M.CAINDO:
			_virar(Vector3.UP, Vector3(pj.x - global_position.x, 0, pj.z - global_position.z), dt, 22); _vy += 15 * dt; global_position.y -= _vy * dt
			var yc: float = nivel.altura(global_position) + .05
			if global_position.y <= yc:
				global_position.y = yc; rotation = Vector3(0, rotation.y, 0); _modo(M.CHAO); _prox_subida = randf_range(4, 7)
				Jogo.tocar3d("explosao", global_position, -8, 1.7, 30); jogador.tremer(clampf(1.1 - plano / 8, 0, .8)); nivel._fogo(global_position, .5, 10, .9, Color(.3, .28, .25, .5), false)
				if plano < 2.3 and estado == E.CACAR: _mudar(E.ATACAR)
	_animar(dt, v); return true

func _seguir(destino: Vector3, dt: float) -> Vector3:
	_recalc -= dt
	if _rota.is_empty() or _recalc <= 0: _rota = nivel.caminho(global_position, destino); _ir = 1 if _rota.size() > 1 else 0; _recalc = randf_range(.5, .8)
	while _ir < _rota.size() and Vector2(_rota[_ir].x - global_position.x, _rota[_ir].z - global_position.z).length() < .45: _ir += 1
	if _ir >= _rota.size(): return destino - global_position
	return _rota[_ir] - global_position

func levar_tiro(ponto: Vector3, direcao: Vector3, mult := 1.0) -> void:
	if estado == E.MORTO: return
	var cabeca: bool = ponto.distance_to(olhos()) < .30
	_impacto = global_basis.inverse() * direcao * (.55 if cabeca else .35) * minf(mult, 2.0)
	nivel.sangrar(ponto, direcao); Jogo.tocar3d("carne", ponto, 3); nivel.hud.acertou(cabeca); ser_ferido(ponto, direcao, mult); _por_tiro = true
	dano(randf_range(28, 34) * mult * (2.2 if cabeca else 1.0))

func ser_ferido(ponto: Vector3, direcao: Vector3, mult: float) -> void:
	## Metralhadora tira lascas; pistola, nacos; fuzil, um rombo.
	pedacos.tiro(ponto, direcao, clampf(.070 + mult * .024, .05, .15) if mult < 2 else clampf(.055 + mult * .024, .05, .15), 3 if mult < .5 else (4 if mult < 2 else 8))
var _puro := false
func dano_puro(d: float) -> void: _puro = true; dano(d); _puro = false # sem os descontos de resistência
func dano(d: float) -> void:
	if estado == E.MORTO: return
	if fantoche: Rede.r_dano_facef.rpc_id(1, d, _impacto, _pede_cair); _pede_cair = false; _por_tiro = false; return
	if d > 90 and not _por_tiro: pedacos.ao_acaso(5)
	_por_tiro = false; _apanhou = 1.2
	if not _puro: d *= (.15 if irado else .35) if vida < VIDA * FASE_LASER else (.25 if irado else 1.0)
	if Rede.ativo and not self is Gigante and not _puro: d *= .75 # em dupla ele aguenta mais
	vida -= d; pedacos.conferir(vida / VIDA); _acum += d; _mat.set_shader_parameter("ferida", clampf(1.0 - vida / VIDA, 0, 1))
	if vida <= 0:
		if modo != M.CHAO: _cair(); modo = M.CHAO; _vy = 0; rotation = Vector3(0, rotation.y, 0)
		if _bafo: _bafo.stop()
		_mudar(E.MORTO); pedacos.ao_acaso(6); collision_layer = 0; collision_mask = 1; falar("morte", 6, .7); velocity = Vector3.ZERO; _lado_morte = -1.0 if _impacto.z < 0 else 1.0
		get_tree().create_timer(1.3).timeout.connect(func(): if is_inside_tree(): Jogo.tocar3d("explosao", global_position, -14, 1.5))
		nivel.criatura_morreu(self)
	elif _acum > 260: _acum = 0; falar("ferida%d" % randi_range(1, 2), 5, .75)
	elif estado in [E.PARADO, E.VAGAR, E.INVESTIGAR]: _mudar(E.CACAR); _viu = 4; falar("rugido", 5); nivel.avistado(self)

func _r(o: String, x: float, y := 0.0, z := 0.0) -> void:
	var i: int = _o[o]
	_esq.set_bone_pose_rotation(i, _esq.get_bone_pose_rotation(i).slerp(Quaternion.from_euler(Vector3(x, y, z)), _peso))

func _animar(dt: float, v: float) -> void:
	vel_anim = v
	# Longe do jogador ou fora de vista a pose não precisa atualizar.
	if _fora_de_vista(): return
	_peso = 1 - exp(-dt * 14); _impacto = _impacto.lerp(Vector3.ZERO, 1 - exp(-dt * 6))
	var t := Time.get_ticks_msec() * .001 + _semente
	if estado == E.MORTO:
		var q := clampf(_tempo / 1.15, 0, 1); var kj := smoothstep(0, .45, q); var cai := pow(clampf((q - .3) / .7, 0, 1), 2)
		_corpo.position.y = lerpf(0, -.42, kj * (1 - cai)) + cai * .13
		_corpo.rotation.x = cai * PI * .5 * _lado_morte
		var dob := kj * (1 - cai * .8)
		_r("coxa_e", -dob * .5 - cai * .15); _r("coxa_d", -dob * .4 - cai * .4, 0, -cai * .15); _r("canela_e", dob * 1.5 + cai * .3); _r("canela_d", dob * 1.4 + cai * .8)
		_r("braco_e", -cai * .9, 0, .5 * kj); _r("braco_d", -cai * .3, 0, -.9 * kj); _r("antebraco_e", -.8 * kj); _r("antebraco_d", -.5 * kj)
		_r("coluna", .25 * kj * (1 - cai)); _r("cabeca", -.3 * cai, .5 * cai, .2 * kj)
		var fim := clampf((_tempo - 1) / 3.0, 0, 1); _mat.set_shader_parameter("vivo", 1.0 - fim); _luz.light_energy = 1.5 * (1 - fim)
		if _tempo > 4.2: set_physics_process(false)
		return
	_furia = move_toward(_furia, 1.0 if estado in [E.CACAR, E.ATACAR, E.FERIDO, E.JOGAR, E.LASER] else 0.0, dt * 2); _mat.set_shader_parameter("furia", _furia); _luz.light_energy = .7 + _furia * 1.6 + sin(t * 9) * .2 * _furia
	_fase += dt * (v * (2.5 if v > 2 else 3.4)); var s := sin(_fase); var c := cos(_fase)
	var pas := int(_fase / PI)
	if pas != _passo: _passo = pas; if v > .3: Jogo.tocar3d("passo%d" % randi_range(1, 4), global_position, 0 if v < 2 else 7, .5, 28); if v > 2 and global_position.distance_to(jogador.global_position) < 6: jogador.tremer(.18)
	var a := clampf(v / 1.0, 0, 1); var cor := clampf((v - 1.5) / 2, 0, 1); var amp := lerpf(.32, .68, cor) * a
	_tique -= dt; var tq := 0.0
	if _tique < 0: _tique = randf_range(.8, 4.5)
	if _tique < .14: tq = sin(_tique * 95) * .3
	var resp := sin(t * 1.9) * .025
	_corpo.position.y = -.03 * a - absf(c) * .03 * a; _corpo.position.x = s * .025 * a
	if modo in [M.PAREDE, M.TETO]:
		# Rastejando feito aranha: tronco paralelo à superfície, membros abertos.
		var f := Time.get_ticks_msec() * .001 * v * 2.6; var p := sin(f); var q := cos(f)
		_corpo.position = _corpo.position.lerp(Vector3(0, -.42, -.35), 1 - exp(-dt * 12))
		_r("quadril", 1.30, p * .16, p * .06); _r("coluna", .10, 0, -p * .12); _r("peito", .02, 0, -p * .10); _r("pescoco", -.45, 0, 0); _r("cabeca", -.75, tq, sin(t * 1.3) * .5 + tq)
		_r("coxa_e", -1.75 - p * .45, 0, .95); _r("coxa_d", -1.75 + p * .45, 0, -.95); _r("canela_e", 1.45 + p * .35, 0, -.35); _r("canela_d", 1.45 - p * .35, 0, .35); _r("pe_e", -.3); _r("pe_d", -.3)
		_r("braco_e", -1.75 + p * .55, 0, .85 + q * .1); _r("braco_d", -1.75 - p * .55, 0, -.85 + q * .1); _r("antebraco_e", -.55 - p * .3, 0, -.75); _r("antebraco_d", -.55 + p * .3, 0, .75); _r("mao_e", -.7); _r("mao_d", -.7)
		return
	_corpo.position.z = lerpf(_corpo.position.z, 0, 1 - exp(-dt * 14))
	_r("quadril", .06 + cor * .12, s * .10 * a, c * .04 * a)
	_r("coluna", .16 + cor * .14 + resp - _impacto.z * .5, -s * .08 * a, .05 + _impacto.x * -.4)
	_r("peito", .15 + resp - _impacto.z * .5, -s * .14 * a, -.05)
	_r("pescoco", .08 - cor * .2, tq * .5, .08); _r("cabeca", -.20 - cor * .15 - _impacto.z * .9, tq + sin(t * .7) * .14 * (1 - cor), .16 + tq)
	# A perna direita manca.
	_r("coxa_e", -s * amp - .08 - cor * .12, 0, .02); _r("coxa_d", s * amp * .75 - .05 - cor * .12, 0, -.05)
	_r("canela_e", .12 + maxf(0, c) * amp * 1.7); _r("canela_d", .10 + maxf(0, -c) * amp * 1.3); _r("pe_e", -.05 + s * amp * .3); _r("pe_d", .1, -.25)
	if estado in [E.ATACAR, E.JOGAR]:
		var u := _tempo; var arma := smoothstep(0, .3, u) * (1 - smoothstep(.34, .5, u)); var golpe := smoothstep(.34, .47, u) * (1 - smoothstep(.65, 1.0, u))
		_r("braco_e", -2.3 * arma - 1.2 * golpe, 0, .5 * arma - .5 * golpe); _r("antebraco_e", -1.1 * arma - .3 * golpe)
		_r("braco_d", -2.0 * arma - 1.35 * golpe, 0, -.6 * arma + .5 * golpe); _r("antebraco_d", -1.3 * arma - .25 * golpe); _r("peito", .15 - .3 * arma + .45 * golpe)
	elif estado == E.LASER:
		var ab := smoothstep(0, .6, _tempo); var tm := sin(t * 45) * .05
		_r("braco_e", .35 * ab + tm, 0, 1.0 * ab); _r("braco_d", .35 * ab - tm, 0, -1.0 * ab); _r("antebraco_e", -.8 * ab); _r("antebraco_d", -.8 * ab); _r("peito", -.22 * ab); _r("cabeca", -.05 + tm)
	else:
		var al := cor if estado == E.CACAR else 0.0
		_r("braco_e", -.12 + s * .28 * a - al * 1.05, 0, .06 + _impacto.length() * .5); _r("braco_d", -.10 - s * .28 * a - al * .75, 0, -.06 - _impacto.length() * .5)
		_r("antebraco_e", -.35 - al * .45); _r("antebraco_d", -.55 - al * .3); _r("mao_e", .25 - al * .5, 0, tq); _r("mao_d", .3, 0, -tq)
