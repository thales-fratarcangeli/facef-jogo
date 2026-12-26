class_name Remoto extends CharacterBody3D
## Corpo do outro jogador, visto de fora. Para o Facef, vale como um jogador qualquer.
var eu := false # o corpo de quem joga, para a terceira pessoa
var peer := 0; var id := "talao"; var nivel; var morto := false; var agachado := false; var vida := 100.0; var lanterna: SpotLight3D; var camera: Node3D; var mao: Node3D
var _b: Boneco; var _arma: Node3D; var _luz: OmniLight3D; var _alvo := Vector3.ZERO; var _giro := 0.0; var _pitch := 0.0; var _p := 0.0; var _v := 0.0; var _primeiro := true; var _t := 0.0; var _montado := false; var _queda := 0.0; var _ag := 0.0; var _acao := ""; var _ta := 0.0; var _bichos := {}; var _nome: Label3D; var _leve: Node3D; var _metra: Metralhadora; var _atirando := 0.0; var _kat: Node3D; var _corte := 9.0
func _ready() -> void:
	collision_layer = 8; collision_mask = 0; var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = .3; k.height = 1.8; c.shape = k; c.position.y = .9; add_child(c)
	_alvo = position; _b = Elenco.corpo(id); _b.rotation.y = PI; add_child(_b)
	camera = Node3D.new(); camera.position.y = 1.62; add_child(camera)
	lanterna = SpotLight3D.new(); lanterna.light_projector = load("res://assets/gerados/facho.png"); lanterna.spot_range = 20; lanterna.spot_angle = 34; lanterna.light_energy = 5; lanterna.light_color = Color(1, .94, .83); lanterna.position = Vector3(-.16, -.1, -.35); lanterna.light_volumetric_fog_energy = .6; lanterna.shadow_enabled = Jogo.op.qualidade > 1; camera.add_child(lanterna)
	var fz: bool = Elenco.L[id].arma == "doze"; _arma = Node3D.new(); add_child(_arma); var e := Node3D.new(); e.rotation.y = PI / 2; _arma.add_child(e)
	var m: Node3D = Doze.modelo() if fz else load("res://assets/modelos/service_pistol/service_pistol.gltf").instantiate(); e.add_child(m); if fz: _bomba = Doze.bomba(m)
	for n in m.find_children("*", "Node3D", true, false): var s := String(n.name); if s.ends_with("_b") and not fz or s.ends_with("empty") or s.contains("bullet"): n.visible = false
	_kat = Espada.modelo(); _kat.position = Vector3(-.06, -.12, .08); _kat.rotation = Vector3(-.7, 0, .15); _kat.visible = false; _arma.add_child(_kat)
	_leve = e; _metra = Metralhadora.new(); _arma.add_child(_metra); _metra.position = Vector3(0, -.10, .12); _metra.visible = false
	if not eu: _metra.ligar_som(-2)
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .68, .36); _luz.omni_range = 9; _luz.light_energy = 0; _luz.position = Vector3(0, .1, -.5); _arma.add_child(_luz); mao = Node3D.new(); mao.position = Vector3(0, 1.35, -.6); add_child(mao)
	_nome = Label3D.new(); _nome.text = Elenco.L[id].nome; _nome.font_size = 40; _nome.pixel_size = .0032; _nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _nome.modulate = Color(.8, .95, .8, .85); _nome.position.y = 2.05; add_child(_nome)
	if eu: collision_layer = 0; c.disabled = true; _nome.queue_free(); _nome = null; lanterna.visible = false
	else: nivel.fantoches.append(self)
func receber(p: Vector3, giro: float, pitch: float, v: float, f: int, vd: float, bi: Array) -> void:
	_alvo = p; _giro = giro; _pitch = clampf(pitch, -1.5, 1.5); _v = v; agachado = f & 1; lanterna.visible = f & 2; morto = f & 4; _montado = f & 8; vida = vd
	if _primeiro: _primeiro = false; global_position = p; rotation.y = giro
	var tem := {}
	for x in bi:
		if not Bicho.VIS.has(x[0]): continue
		tem[x[0]] = true; var b = _bichos.get(x[0])
		if not is_instance_valid(b): b = nivel.por_bicho_fantoche(x[0], x[1], x[2]); _bichos[x[0]] = b
		b.alvo_rede = x[1]; b.giro_rede = x[2]; b._v = x[3]
	for k in _bichos.keys(): if not tem.has(k): var b = _bichos[k]; _bichos.erase(k); if is_instance_valid(b): b.sumir()
func sumir() -> void:
	for b in _bichos.values(): if is_instance_valid(b): b.sumir()
	nivel.fantoches.erase(self); queue_free()
var moto: Moto
func _na_moto(gesto: bool) -> void:
	## Pernas para a frente na moto; o tronco vira para onde a pessoa mira.
	## A mão esquerda fica no guidão enquanto a pessoa olha para a frente; para atirar atrás, solta.
	var q := wrapf(rotation.y - moto.rotation.y, -PI, PI); var t := clampf(q, -1.7, 1.7); var vira := absf(q) > .7 or _atirando > 0 or _tiro < .5
	moto.sentar(_b, t, not vira, false); _b.r("cabeca", -.12, clampf(q - t, -.7, .7))
	_arma.visible = not gesto; _arma.global_basis = global_basis * Basis(Vector3.RIGHT, _p); var peito := moto.to_global(Moto.BANCO + (Vector3(0, .50, -.10) if vira else Vector3(.06, .20, -.12))); _arma.global_position = peito + (moto.global_basis * Basis(Vector3.UP, q) * Basis(Vector3.RIGHT, _p)) * Vector3(.10, 0, -.42)
	var fora := moto.global_basis * Basis(Vector3.UP, t) * Vector3(.6, -1, .2); _b.alcancar("braco_d", "antebraco_d", "mao_d", _arma.global_position + _arma.global_basis * Vector3(.02, -.03, .10), fora)
	if vira: _b.alcancar("braco_e", "antebraco_e", "mao_e", _arma.global_position + _arma.global_basis * Vector3(-.02, -.05, -.12 if _leve.visible and not _bomba else -.28), Vector3(-fora.x, fora.y, fora.z))
func ferir(d: float, de: Vector3) -> void: Rede.r_ferir.rpc_id(peer, d, de)
func tremer(_x: float) -> void: pass
func _acertou_facef(o: Vector3, fim: Vector3, mult: float) -> void:
	var f = nivel.facef; if is_instance_valid(f) and f.perto(fim) and o.distance_to(fim) > .05: f.ser_ferido(fim, (fim - o).normalized(), mult)
func _pesar(s: bool) -> void:
	_leve.visible = not s; _metra.visible = s; _kat.visible = false
	if Jogo.teste: print("OK    " if _metra.visible == s else "FALHA ", "amigo aparece com a metralhadora" if s else "amigo volta para a arma leve")
var _bomba: Node3D; var _tiro := 9.0; var _soco := 9.0; var _lado := 1.0; var _voa := 0.0
func _no_posto() -> bool: return nivel.onibus and nivel.onibus.posto
func agir(a: String) -> void:
	if a == "soco": _soco = 0.0; _lado = -_lado; Jogo.tocar3d("arremesso", global_position + Vector3.UP, 0, 1.6); if Jogo.teste: print("OK    amigo dá um soco")
	if a == "soco": return
	if a in ["arma_pesada", "arma_leve"]: _pesar(a == "arma_pesada"); return
	if a == "arma_katana":
		_leve.visible = false; _metra.visible = false; _kat.visible = true; if Jogo.teste: print("OK    amigo aparece com a katana")
		return
	_acao = a; _ta = 0
	match a:
		"raio": nivel.raio_joia(mao, camera, self, true)
		"joia": Jogo.tocar3d("carga", global_position + Vector3.UP, 4)
		"livro": Jogo.tocar3d("livro", global_position + Vector3.UP, 4)
		"mercado": Jogo.tocar3d("sino", global_position + Vector3.UP, 4)
		"comer": Jogo.tocar3d("mordida", global_position + Vector3.UP * 1.5, 0)
		"investida": for b in _bichos.values(): if is_instance_valid(b) and b.global_position.distance_to(global_position) < 1.5: b.atacar()
func atirou(o: Vector3, fim: Vector3, som: String, parede: bool, n: Vector3) -> void:
	if som == "tiro_metra":
		if not _metra.visible: _pesar(true)
		_atirando = .3; _metra.disparou(); Jogo.tocar3d(som, o, 9, randf_range(.94, 1.05), 90); _luz.light_energy = 18; get_tree().create_timer(.04).timeout.connect(func(): if is_instance_valid(_luz): _luz.light_energy = 0)
		nivel.tracante(_metra.to_global(Metralhadora.BOCA), fim); if parede: nivel.decalque("buraco", fim, n, .13)
		else: _acertou_facef(o, fim, .22)
		return
	if som == "corte": _corte = 0.0; Jogo.tocar3d("corte", o, 4, randf_range(.9, 1.1), 30); _acertou_facef(o, fim, 2.6); return
	if som not in ["tiro", "tiro_doze"]: return
	if _metra.visible or _kat.visible: _pesar(false)
	_tiro = 0.0; if som == "tiro_doze": get_tree().create_timer(Doze.BOMBA0).timeout.connect(func(): if is_inside_tree(): Jogo.tocar3d("bombeia", global_position + Vector3.UP * 1.4, 4))
	Jogo.tocar3d(som, o, 14, randf_range(.96, 1.04), 90); _luz.light_energy = 24; get_tree().create_timer(.06).timeout.connect(func(): if is_instance_valid(_luz): _luz.light_energy = 0)
	nivel.fumaca(_arma.to_global(Vector3(0, .08, -.4)), .6); if parede: nivel.impacto(fim, n, null)
	else: _acertou_facef(o, fim, 4.0 if som == "tiro_doze" else 1.0)
func _physics_process(dt: float) -> void:
	_atirando -= dt; _metra.girar(_metra.visible and _atirando > 0, dt); _t += dt; _ta += dt; _corte += dt; _tiro += dt; if _bomba: _bomba.position.x = -.088 * Doze.curso(_tiro)
	var a := 1.0 if eu else 1 - exp(-dt * 14)
	global_position = _alvo if global_position.distance_to(_alvo) > 3 else global_position.lerp(_alvo, a); rotation.y = lerp_angle(rotation.y, _giro, a); _p = lerpf(_p, _pitch, a)
	_ag = lerpf(_ag, 1.0 if agachado else 0.0, a); _queda = move_toward(_queda, 1.0 if morto else 0.0, dt * 1.8); camera.position.y = 1.62 - _ag * .6 + (.5 if _montado else 0.0); camera.rotation.x = _p; if _nome: _nome.visible = not morto
	if _v > .3 and not _montado and not morto: _b.andar(dt, minf(_v, 4.7) * .75)
	else: _b.parado(_t)
	_b.position.x = 0; _b.position.z = 0; _b.rotation.z = 0; _b.rotation.x = -_queda * _queda * PI * .47; _b.position.y = _queda * .12 + (.52 if _montado else 0.0) - _ag * .36
	if _ag > .05 or _montado: var g := 1.0 if _montado else _ag; _b.r("coxa_e", -1.35 * g, 0, .35 if _montado else .05); _b.r("coxa_d", -1.35 * g, 0, -.35 if _montado else -.05); _b.r("canela_e", 1.5 * g); _b.r("canela_d", 1.5 * g)
	# Braços: arma apontada, ou o gesto da ação.
	var gesto := _acao in ["joia", "raio", "livro", "bujao", "comer", "granada"] and _ta < 1.6; _arma.visible = not morto and not _montado and not gesto
	_arma.position = Vector3(.06, 1.40 - _ag * .36, -.50).rotated(Vector3.RIGHT, 0) + Vector3(0, sin(_p) * .45, (1 - cos(_p)) * .4); _arma.rotation.x = _p; mao.position.y = 1.4 - _ag * .36
	if moto and not morto: _na_moto(gesto); return
	if _no_posto() and not morto:
		_arma.visible = false; _b.rotation.y = PI; _soco += dt; var po = nivel.onibus.posto; _voa = move_toward(_voa, 1.0 if po.fase >= po.F.PODER and global_position.y > .7 else 0.0, dt * 4)
		if _voa > 0: Posto.pose_voo(_b, _t, _voa * (.45 + .55 * clampf(_v / 8.0, 0, 1))); _b.position.y = .25 * _voa
		if gesto: _b.r("braco_d", -1.5 - _p, .15); _b.r("antebraco_d", -1.6)
		else:
			var u := smoothstep(0, .09, _soco) * (1 - smoothstep(.14, .36, _soco))
			for l in [["_e", 1.0], ["_d", -1.0]]: var a2: float = u if l[1] == _lado else 0.0; if _voa < .5 or a2 > 0: _b.r("braco" + l[0], lerpf(-.75, -1.55 - _p, a2), 0, -.10 * l[1]); _b.r("antebraco" + l[0], lerpf(-2.0, -.10, a2), -.25 * l[1] * (1 - a2))
		return
	if not moto: _b.rotation.y = PI
	if morto: _b.r("braco_e", -.5, 0, .9); _b.r("braco_d", -.3, 0, -1.1)
	elif gesto:
		_b.r("braco_d", -1.5 - _p, .15); _b.r("antebraco_d", -.25 if _acao != "comer" else -1.6)
		if _acao in ["livro", "bujao", "granada"]: _b.r("braco_e", -1.2, -.2); _b.r("antebraco_e", -.6)
	elif not _montado: _b.r("braco_d", -1.32 - _p, .22); _b.r("antebraco_d", -.22, .10); var pu := Doze.curso(_tiro) * .35 if _bomba and _leve.visible else 0.0; _b.r("braco_e", -1.28 - _p + pu * .5, -.42); _b.r("antebraco_e", -.35 - pu, -.35)
	else: _b.r("braco_e", -.8, 0, .1); _b.r("braco_d", -.8, 0, -.1)
	if _corte < .42 and _kat.visible and not morto: var u := smoothstep(0, .2, _corte); var x := lerpf(-2.6, -.7, u); _b.r("braco_d", x, .1); _b.r("braco_e", x, -.4); _b.r("coluna", .15 * u, lerpf(.35, -.35, u)); _arma.rotation.x = _p + lerpf(1.1, -.9, u)
