class_name Gigante extends Criatura
## Facef gigante da fase 2: corre atrás do ônibus, solta laser, joga boletos e dá patadas na traseira.
const K := 5.0
var demo := false; var _fator := .8; var _prox := 5.0; var _vem := -1.0; var _z := 30.0; var _p := 0; var _patada := false; var _rua := 3.0; var _ant := -1
func _ready() -> void:
	super(); collision_mask = 0; _corpo.scale = Vector3.ONE * 1.1 * K; var c := _forma.shape as CapsuleShape3D; c.radius = .34 * K; c.height = 2.0 * K; _forma.position.y = 1.0 * K
	_luz.omni_range = 20; _voz.unit_size = 30; _voz.max_distance = 200; _voz.position.y = 8; _laser.grossura = 3.5; pedacos.escala = K * .8; rotation.y = PI
	if Rede.ativo: _fator = .5
func _fora_de_vista() -> bool: return false
func olhos() -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * Vector3(0, .1, .1)
func centro() -> Vector3: return global_position + Vector3.UP * 1.1 * K
func _eixo() -> Array: return [global_position + Vector3.UP * .3 * K, global_position + Vector3.UP * 1.8 * K]
func dist_de(p: Vector3) -> float: var e := _eixo(); return maxf(0, Geometry3D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p) - .34 * K)
func perto(p: Vector3) -> bool: return dist_de(p) < 1.5
func na_linha(o: Vector3, d: Vector3, alc: float) -> bool: var e := _eixo(); var q := Geometry3D.get_closest_points_between_segments(o, o + d * alc, e[0], e[1]); return q[0].distance_to(q[1]) < .42 * K
func levar_tiro(ponto: Vector3, direcao: Vector3, mult := 1.0) -> void:
	if estado == E.MORTO: return
	var cabeca: bool = ponto.distance_to(olhos()) < .42 * K
	nivel.sangrar(ponto, direcao); Jogo.tocar3d("carne", ponto, 5, .7, 60); nivel.hud.acertou(cabeca); ser_ferido(ponto, direcao, mult); _por_tiro = true; dano(randf_range(28, 34) * mult * (1.8 if cabeca else 1.0))
func dano(d: float) -> void: super(d if fantoche or _puro else d * _fator)
func _caiu_na_rede() -> void: nivel.onibus.venceu()
func _physics_process(dt: float) -> void:
	if fantoche or demo:
		if estado == E.ATACAR and _tempo > .42 and not _patada: _patada = true; _tranco()
		elif estado != E.ATACAR: _patada = false
		if demo: _tempo += dt; _animar(dt, vel_anim)
		else: super(dt)
		_pisada(); return
	_tempo += dt; _prox_laser -= dt; _apanhou -= dt; _prox -= dt; _rua -= dt
	if estado != E.LASER: _laser.apagar()
	if not is_instance_valid(jogador): jogador = nivel.jogador
	_trocar_alvo(dt); var la = nivel.onibus.pessoa(nivel.onibus.dono); if la and not la.morto: jogador = la # quem sobe no teto vira o alvo
	var b: Vector3 = Onibus.B; var v := 2.7; var alvo_z := 15.0 + sin(Time.get_ticks_msec() * .0007) * 1.6
	match estado:
		E.MORTO: _z += 10 * dt * smoothstep(0, 1.0, _tempo); global_position = b + Vector3(global_position.x - b.x, 0, _z); _animar(dt, 0); return
		E.CACAR:
			if _vem >= 0:
				_vem += dt; alvo_z = 8.6
				if _vem > 1.5: _vem = -1; _patada = false; _mudar(E.ATACAR); falar("grito", 8, .5)
			elif _prox <= 0 and not jogador.morto:
				var pesos := [.55 if vida < VIDA * .35 else .35, .37, .28]; if _ant >= 0: pesos[_ant] = 0.0 # nunca repete o último ataque
				var r: float = randf() * (pesos[0] + pesos[1] + pesos[2]); _ant = 0 if r < pesos[0] else (1 if r < pesos[0] + pesos[1] else 2)
				if _ant == 0: _preparar_laser()
				elif _ant == 1: _mudar(E.JOGAR); _jogou = false; falar("ferida1", 8, .4)
				else: _vem = 0; falar("rugido", 10, .5); nivel.onibus.avisar()
			if _rua <= 0: _rua = randf_range(5.0, 8.0) if vida > VIDA * .5 else randf_range(3.5, 5.5); nivel.onibus.nascer_mini(b + Vector3(randf_range(-3.5, 3.5), 0, 24)); if Rede.ativo: nivel.onibus.nascer_mini(b + Vector3(randf_range(-3.5, 3.5), 0, 27))
		E.JOGAR:
			if _tempo > .42 and not _jogou: _jogou = true; _arremessar(2 if vida > VIDA * .5 else 3)
			if _tempo > 1.2: _fim_ataque()
		E.ATACAR:
			alvo_z = 8.6
			if _tempo > .42 and not _patada:
				_patada = true; _tranco()
				for j in nivel.alvos(): if not j.morto and not j.agachado and (j.global_position.z > b.z - .6 or j == la): j.ferir(28.0, global_position)
			if _tempo > 1.1: _fim_ataque()
		E.LASER:
			alvo_z = 14.0; _feixe(dt)
			if _tempo > CARGA + FEIXE or jogador.morto: _fim_ataque()
		_: _mudar(E.CACAR)
	_z = lerpf(_z, alvo_z, 1 - exp(-dt * 1.9)); global_position = b + Vector3(sin(Time.get_ticks_msec() * .0005) * 2.2, 0, _z)
	var d: Vector3 = jogador.global_position - global_position; rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 4)); _animar(dt, v); _pisada()
func _fim_ataque() -> void: _mudar(E.CACAR); _prox = randf_range(2.2, 4.0) * (1.0 if vida > VIDA * .5 else .7) * (.75 if irado else 1.0)
func _pisada() -> void:
	if _passo == _p: return
	_p = _passo
	if vel_anim > .5: Jogo.tocar3d("explosao", global_position, -7, .55, 90); if not nivel.em_cena: nivel.jogador.tremer(.22)
var _olho_ruim: BoneAttachment3D
func olho_furado() -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * Vector3(.112, .063, .235)
func furar_olho() -> void:
	## O olho esfaqueado fica destruído e sangrando até o fim da luta.
	if _olho_ruim: return
	_olho_ruim = BoneAttachment3D.new(); _olho_ruim.bone_name = "cabeca"; _esq.add_child(_olho_ruim);
	var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .050; s.height = .100; i.mesh = s; var m := StandardMaterial3D.new(); m.albedo_color = Color(.10, .002, .002); m.roughness = .12; i.material_override = m; _olho_ruim.add_child(i); i.position = Vector3(.112, .063, .232); i.scale = Vector3(1.05, 1.3, .62)
	var p := CPUParticles3D.new(); var q := SphereMesh.new(); q.radius = .018; q.height = .09; q.radial_segments = 6; q.rings = 3; q.material = m; p.mesh = q; p.amount = 60; p.particle_flag_align_y = true; p.lifetime = 1.4; p.local_coords = false; p.direction = Vector3(0, 0, 1); p.spread = 25; p.initial_velocity_max = 1.4; p.gravity = Vector3(0, -9, 0); p.scale_amount_min = .5; p.scale_amount_max = 1.5; _olho_ruim.add_child(p); p.position = Vector3(.112, .063, .25)
func _tranco() -> void:
	Jogo.tocar3d("explosao", Onibus.B + Vector3(0, 2, 5.5), 8, .7, 60); nivel.jogador.tremer(1.2); nivel._faiscas(Onibus.B + Vector3(randf_range(-1, 1), 2.4, 5.4), 40, Color(1, .6, .2), 7.0); nivel.onibus.tranco = 1.0
