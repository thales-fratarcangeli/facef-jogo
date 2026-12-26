class_name Tita extends Facefinho
## O Facef original, do tamanho do planeta. Nada do que os amigos façam tira vida dele.
const K := 95.0; const PES := Vector3(0, -172, -92) # pés em relação ao meio da arena: o rosto fica de frente para ela
var pose := "abraca"; var _raio := -1.0; var _alvo := Vector3.ZERO; var _prox_raio := 4.0; var _bateu_em := []; var golpes := 0; var joga := false; var _luzes := []; var tomba := 0.0
func _ready() -> void:
	grande = true; demo = true; super(); vida = VIDA; estado = E.CACAR; crescer(K); collision_mask = 0; var s := BoxShape3D.new(); s.size = Vector3(72, 125, 46); _forma.shape = s; _forma.position = Vector3(0, 157, 4); _luz.omni_range = 70; _bafo.stop(); _laser.grossura = 55.0
	for x: float in [-1.0, 1.0]: var l := OmniLight3D.new(); l.light_color = Color(1, .45, .2); l.omni_range = 90; l.light_energy = 5; l.position = Vector3(26 * x, 165, 62); add_child(l); _luzes.append(l)
func crescer(x: float) -> void: k = x; _corpo.scale = Vector3.ONE * 1.1 * k
func no_rosto(p: Vector3) -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * _esq.get_bone_global_rest(_o["cabeca"]).affine_inverse() * p ## Ponto do corpo em repouso levado para onde a cabeça está agora.
func cabeca() -> Vector3: return _forma.global_position
func boca() -> Vector3: return _esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"]) * Vector3(.02, -.04, .13)
func centro() -> Vector3: return cabeca()
func perto(p: Vector3) -> bool: return p.distance_to(cabeca()) < 80
func na_linha(o: Vector3, d: Vector3, alc: float) -> bool: return Geometry3D.segment_intersects_sphere(o, o + d * alc, cabeca(), .30 * K).size() > 0
func dano(_d: float) -> void: pass
func ser_ferido(_p, _d, _m := 1.0) -> void: pass
func levar_tiro(ponto: Vector3, _dir: Vector3, _mult := 1.0) -> void:
	golpes += 1; nivel.hud.acertou(false); var l := Label3D.new(); l.text = "0"; l.font_size = 150; l.pixel_size = .012; l.outline_size = 30; l.modulate = Color(1, .85, .3); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.top_level = true; add_child(l); l.global_position = ponto + Vector3(randf_range(-.8, .8), 1.0, .6)
	var t := l.create_tween().set_parallel(); t.tween_property(l, "global_position", l.global_position + Vector3.UP * 2.2, .9); t.tween_property(l, "modulate:a", 0.0, .9); t.chain().tween_callback(l.queue_free)
func atirar(p: Vector3) -> void: _alvo = p; _raio = 0.0; _bateu_em = []; Jogo.tocar("carga", 4, .55) ## Os olhos carregam e disparam num ponto: dá tempo de sair da frente.
func _physics_process(dt: float) -> void:
	super(dt); _peso = 1.0; var t := _tempo
	_corpo.rotation.x = -tomba * 1.2
	match pose:
		"abraca": # agarrado no planeta
			for l in [["_e", 1.0], ["_d", -1.0]]: _r("braco" + l[0], -1.0 + sin(t * .7) * .04, 0, .55 * l[1]); _r("antebraco" + l[0], -.85, -.55 * l[1], 0)
			_r("coluna", .10 + sin(t * .6) * .02); _r("cabeca", .06 + sin(t * .5) * .04, sin(t * .33) * .14)
		"engasga": # mãos na garganta, com o China lá dentro
			for l in [["_e", 1.0], ["_d", -1.0]]: _r("braco" + l[0], -.9, 0, .35 * l[1]); _r("antebraco" + l[0], -2.05 + sin(t * 9) * .06, -.45 * l[1], 0)
			_r("cabeca", -.40 + sin(t * 11) * .05, sin(t * 7) * .10); _r("coluna", -.10)
		"ruge":
			for l in [["_e", 1.0], ["_d", -1.0]]: _r("braco" + l[0], -.35, 0, 1.15 * l[1]); _r("antebraco" + l[0], -1.1 + sin(t * 13) * .04, 0, 0)
			_r("cabeca", -.25 + sin(t * 17) * .03); _r("coluna", -.12)
		"apanha":
			for l in [["_e", 1.0], ["_d", -1.0]]: _r("braco" + l[0], -1.35, 0, .5 * l[1]); _r("antebraco" + l[0], -.3)
			_r("coluna", .62); _r("peito", .30); _r("cabeca", .35); _r("coxa_e", -.7); _r("coxa_d", -.5)
	for l in _luzes: l.visible = joga
	var giro := (_esq.global_transform * _esq.get_bone_global_pose(_o["cabeca"])).basis.orthonormalized(); _forma.global_transform = Transform3D(giro, no_rosto(Vector3(0, 1.5, .055))) # a colisão acompanha a cabeça
	if _raio >= 0:
		_raio += dt; _mat.set_shader_parameter("furia", 2.5 + sin(_raio * 40) * .8)
		if _raio > 1.0:
			if _raio - dt <= 1.0: Jogo.tocar("raio", 7, .5); nivel.jogador.tremer(.6)
			var ol := _pontos_olhos(); var m: Vector3 = (ol[0] + ol[1]) / 2; var fim := m + (_alvo - m).normalized() * 260; _laser.tracar(ol, fim, dt)
			if joga and not Rede.cliente():
				for q in nivel.alvos():
					var c: Vector3 = q.global_position + Vector3.UP
					if not q.morto and q not in _bateu_em and Geometry3D.get_closest_point_to_segment(c, m, fim).distance_to(c) < 3.6: _bateu_em.append(q); q.ferir(24.0, m)
			if _raio > 2.1: _raio = -1.0; _laser.apagar()
	elif joga and not Rede.cliente() and not nivel.em_cena:
		_prox_raio -= dt
		if _prox_raio <= 0:
			var v: Array = nivel.alvos().filter(func(q): return not q.morto)
			if not v.is_empty():
				_prox_raio = randf_range(3.0, 4.6); var p: Vector3 = v.pick_random().global_position + Vector3.UP
				if Rede.ativo: Rede.r_tita_raio.rpc(p)
				atirar(p)
