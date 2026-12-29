class_name Facefinho extends Criatura
## O filhote do Facef. Pequeno: rápido, morde e pula. Com o composto V fica enorme.
var k := .60; var grande := false; var demo := false; var _prox := 2.5; var _ant := ""; var _de := Vector3.ZERO; var _ate := Vector3.ZERO; var _alto := 3.0; var _combo := 0.0; var _foge := 0.0; var _caiu := false; var _empurra := Vector3.ZERO; var _bol := 6.0
const PISO := .30 # na mão ninguém consegue derrubá-lo: a vida para aqui
func _ready() -> void:
	k = 3.9 if grande else .60; super(); collision_mask = 1 | 32; crescer(k); pedacos.escala = maxf(.7, k * .8); rotation.y = 0
	var i: int = _o["cabeca"]; _esq.set_bone_pose_scale(i, Vector3.ONE * (1.15 if grande else 1.55)); _voz.unit_size = 30 if grande else 9; _voz.max_distance = 200 if grande else 60; _voz.position.y = 1.6 * k; _luz.omni_range = 18 if grande else 4.0; _laser.grossura = 3.0 if grande else 1.0
func crescer(x: float) -> void:
	k = x; _corpo.scale = Vector3.ONE * 1.1 * k; var c := _forma.shape as CapsuleShape3D; c.radius = .36 * k + .04; c.height = 1.95 * k + .10; _forma.position.y = c.height * .5
func falar(n: String, db := 0.0, t := 1.0) -> void:
	Rede.falar(n, db, t); _voz.stream = Jogo.som(n); _voz.volume_db = db; _voz.pitch_scale = t * randf_range(.93, 1.07) * (.55 if grande else 1.75); _voz.play()
func _fora_de_vista() -> bool: return false
func centro() -> Vector3: return global_position + Vector3.UP * 1.1 * k
func dist_de(p: Vector3) -> float: return maxf(0, Geometry3D.get_closest_point_to_segment(p, global_position + Vector3.UP * .3 * k, global_position + Vector3.UP * 1.8 * k).distance_to(p) - .36 * k)
func perto(p: Vector3) -> bool: return dist_de(p) < 1.3
func na_linha(o: Vector3, d: Vector3, alc: float) -> bool: var q := Geometry3D.get_closest_points_between_segments(o, o + d * alc, global_position + Vector3.UP * .3 * k, global_position + Vector3.UP * 1.8 * k); return q[0].distance_to(q[1]) < .5 * k + .15
func levar_tiro(ponto: Vector3, direcao: Vector3, mult := 1.0) -> void:
	if estado == E.MORTO: return
	var cabeca: bool = ponto.distance_to(olhos()) < .34 * k; nivel.sangrar(ponto, direcao); nivel.hud.acertou(cabeca); ser_ferido(ponto, direcao, mult); _por_tiro = true; dano(randf_range(28, 34) * mult * (1.5 if cabeca else 1.0))
func dano(d: float) -> void:
	if estado == E.MORTO: return
	if fantoche: Rede.r_dano_facef.rpc_id(1, d, _impacto, false); _por_tiro = false; return
	d *= .75 if Rede.ativo else 1.0
	if not grande: d = minf(d, vida - VIDA * PISO) # o limite vem depois do desconto, senão nunca chega nele
	if d <= 0: return
	_puro = true; super(d); _puro = false
	if not grande and estado != E.MORTO: # apanhou bastante: voa para trás e respira
		_combo += d
		if _combo > 130: _combo = 0; var v: Vector3 = global_position - jogador.global_position; v.y = 0; _empurra = v.normalized() * 9; _prox = maxf(_prox, .7); falar("ferida1", 4, 1.0); if estado == E.ATACAR: _mudar(E.CACAR)
func _caiu_na_rede() -> void: nivel.onibus.venceu()
func _physics_process(dt: float) -> void:
	if fantoche or demo:
		if demo: _tempo += dt; _animar(dt, vel_anim)
		else: super(dt)
		if estado == E.FERIDO and _tempo > 1.15 and not _caiu: _caiu = true; _baque()
		if estado != E.FERIDO: _caiu = false
		return
	_tempo += dt; _prox -= dt; _apanhou -= dt; _bol -= dt; _combo = move_toward(_combo, 0, dt * 14)
	if estado != E.LASER: _laser.apagar()
	if estado == E.MORTO:
		if global_position.y > .05: _vy += 14 * dt; global_position.y = maxf(.05, global_position.y - _vy * dt)
		_animar(dt, 0); return
	if not is_instance_valid(jogador): jogador = nivel.jogador
	_trocar_alvo(dt); var d: Vector3 = jogador.global_position - global_position; var plano := Vector2(d.x, d.z).length(); var alc := 1.15 if not grande else 3.4; var vel := 0.0; var livre: bool = not jogador.morto and not nivel.em_cena
	match estado:
		E.CACAR:
			vel = (5.0 if vida > VIDA * .6 else 5.6) if not grande else 6.2
			if plano < alc: vel = 0
			if _prox <= 0 and livre: _escolher(plano, d.y)
		E.ATACAR:
			var quando := .40 if not grande else .55; vel = 3.2 if plano > alc and _tempo < quando else 0.0
			if _tempo > quando and not _bateu:
				_bateu = true
				for q in nivel.alvos():
					if q.morto or dist_de(q.global_position + Vector3.UP * .9) > (.85 if not grande else 2.6): continue
					var fr: Vector3 = q.global_position - global_position; fr.y = 0; if fr.length() > .6 * k and global_basis.z.dot(fr.normalized()) < .15: continue
					q.ferir(9.0 if not grande else 22.0, global_position)
			if _tempo > quando + .5: _descansar()
		E.JOGAR:
			if _tempo > .42 and not _jogou: _jogou = true; _arremessar(1 if not grande else 3)
			if _tempo > 1.0: _descansar()
		E.FERIDO: # pulo: mira onde a pessoa está e cai em cima
			if _tempo < .45: _de = global_position
			else:
				var u := clampf((_tempo - .45) / .70, 0, 1); global_position = _de.lerp(_ate, u) + Vector3.UP * sin(u * PI) * _alto
				if grande: for q in nivel.alvos(): if not q.morto and not _ja.has(q) and dist_de(q.global_position + Vector3.UP) < .8: _ja.append(q); q.ferir(20.0, global_position)
				if u >= 1 and not _caiu:
					_caiu = true; _baque()
					for q in nivel.alvos(): if not q.morto and not _ja.has(q) and q.global_position.y < 1.6 and Vector2(q.global_position.x - _ate.x, q.global_position.z - _ate.z).length() < (1.5 if not grande else 4.6): _ja.append(q); q.ferir(13.0 if not grande else 26.0, global_position)
			velocity = Vector3.ZERO; _girar(d, dt); _animar(dt, 0); if _tempo > 1.55: _descansar()
			return
		E.LASER:
			_feixe(dt); if _tempo > CARGA + FEIXE or jogador.morto: _descansar()
		_: _mudar(E.CACAR)
	_girar(d, dt); _empurra = _empurra.lerp(Vector3.ZERO, 1 - exp(-dt * 5)); var dir := Vector3(d.x, 0, d.z).normalized()
	if _apanhou > 0 and plano > 3: dir = dir.rotated(Vector3.UP, sin(Time.get_ticks_msec() * .005 + _semente) * .5)
	if is_on_wall() and vel > 0: _foge = .5 # contorna bomba e coluna
	_foge -= dt; if _foge > 0: dir = dir.rotated(Vector3.UP, 1.1 if sin(_semente) > 0 else -1.1)
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(dir * vel, dt * 22) if _empurra.length() < 1.5 else _empurra
	velocity = Vector3(h.x, velocity.y - 14 * dt if not is_on_floor() else -.1, h.z); move_and_slide(); _gemer -= dt
	if _gemer < 0 and not _voz.playing: _gemer = randf_range(2.5, 5); falar("gemido%d" % randi_range(1, 3), 0)
	_animar(dt, Vector2(get_real_velocity().x, get_real_velocity().z).length() / maxf(1, k * .55))
var _ja := []
func _girar(d: Vector3, dt: float) -> void: if absf(d.x) + absf(d.z) > .2: rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 8))
func _escolher(plano: float, alto: float) -> void:
	var o := []
	if not grande:
		if plano < 1.9: o = ["morde", "morde", "pula"]
		elif plano > 3.2: o = ["pula"]; if _bol <= 0: o.append("boleto")
	else: o = ["morde"] if plano < 5.5 and alto < 8 else ["pula", "laser", "boleto"]; if plano < 5.5 and _ant == "morde": o = ["pula", "laser"]
	o = o.filter(func(x): return x != _ant or x == "morde"); if o.is_empty(): return
	atacar(o.pick_random())
func atacar(q: String) -> void:
	_ant = q
	match q:
		"morde": _mudar(E.ATACAR); falar("ataque", 3)
		"pula":
			_mudar(E.FERIDO); _ja = []; _caiu = false; _de = global_position; var p: Vector3 = nivel.onibus.posto.dentro(jogador.global_position); _ate = Vector3(p.x, .05, p.z); _alto = (2.6 if not grande else maxf(5.0, jogador.global_position.y * 1.15)); falar("grito", 4, .8)
			nivel.onibus.posto.marcar(_ate, 1.5 if not grande else 4.6, 1.15)
		"boleto": _mudar(E.JOGAR); _jogou = false; _bol = randf_range(16, 22); falar("ferida1", 4, .6)
		"laser": _preparar_laser()
func _baque() -> void:
	Jogo.tocar3d("explosao" if grande else "soco", global_position, 8 if grande else 4, .6 if grande else .8, 90); nivel._fogo(global_position, .5 if not grande else 1.8, 14, 1.4, Color(.3, .28, .25, .6), false); var dj: float = global_position.distance_to(nivel.jogador.global_position); nivel.jogador.tremer(clampf(1.3 - dj / (6.0 if not grande else 22.0), 0, 1.2))
func _descansar() -> void: _mudar(E.CACAR); _prox = randf_range(.7, 1.5) if not grande else randf_range(1.0, 2.0) * (1.0 if vida > VIDA * .5 else .7)
