class_name Infeccao extends Satelite
## O gigante cai, o ônibus para, e o que sobrou do Facef entra no China. Todos assistem; depois começa a fuga de moto.
var motos; var _g := {}; var _anda := {}; var _china: Boneco; var _gos: ShaderMaterial; var _mon: Monstro; var _bolha := []; var _ag := 0.0; var _incha := 0.0; var _dor := 0.0; var _foge := 0.0; var _pil := []
const PE := Vector3(0, 0, 13) # onde o China está, atrás do ônibus
func _orbita() -> void: pass
func _palco() -> void:
	nivel.hud.chefe(0, false); motos.bus.vel = 0.0; var B: Vector3 = Onibus.B
	for id in Elenco.L: var b := Elenco.corpo(id); add_child(b); b.visible = false; _g[id] = b; _anda[id] = 0.0; if id == nivel.reator_id and id != "china": b.armadura()
	_china = _g.china; _gos = ShaderMaterial.new(); _gos.shader = load("res://shaders/gosma.gdshader"); _gos.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); _gos.set_shader_parameter("sobe", -1.0); _gos.set_shader_parameter("grossa", .022); _gos.set_shader_parameter("onda", .07)
	for m in _china.find_children("*", "MeshInstance3D", true, false): m.material_overlay = _gos
	var l := SpotLight3D.new(); add_child(l); l.look_at_from_position(B + Vector3(-7, 7, 6), B + PE + Vector3.UP); l.spot_range = 30; l.spot_angle = 38; l.light_energy = 14; l.light_color = Color(.65, .78, 1); l.shadow_enabled = Jogo.op.qualidade > 0
	var c := SpotLight3D.new(); add_child(c); c.look_at_from_position(B + Vector3(5, 3, 18), B + PE + Vector3.UP * 1.5); c.spot_range = 20; c.spot_angle = 45; c.light_energy = 7; c.light_color = Color(1, .62, .32)
	for r in Rede.remotos.values(): if is_instance_valid(r): r.visible = false
func _por(id: String, p: Vector3, para: Vector3, vel := 0.0) -> void: var b: Boneco = _g[id]; b.visible = true; b.global_position = Onibus.B + p; var d := para - p; b.rotation = Vector3(0, atan2(d.x, d.z), 0); _anda[id] = vel
func _poses(dt: float) -> void:
	for id in _g:
		var b: Boneco = _g[id]; if not is_instance_valid(b) or not b.visible: continue
		if _anda[id] > 0: b.position += b.basis.z * _anda[id] * dt; b.andar(dt, minf(_anda[id], 2.7))
		else: b.parado(_t)
	if _china.visible and _dor > 0: # se contorce
		var s := sin(_t * 23) * .12 * _dor; _china.r("coluna", .45 * _dor + s, 0, s); _china.r("peito", -.25 * _dor * sin(_t * 9)); _china.r("cabeca", -.7 * _dor + s, s * 2)
		for l in [["_e", 1.0], ["_d", -1.0]]: _china.r("braco" + l[0], -1.0 * _dor + s * l[1], 0, (.9 + .3 * sin(_t * 11)) * l[1] * _dor); _china.r("antebraco" + l[0], -1.5 * _dor + s); _china.r("coxa" + l[0], -.35 * _dor); _china.r("canela" + l[0], .7 * _dor)
		_china.scale = Vector3(1 + .45 * _incha + absf(s) * _incha, 1 + .22 * _incha, 1 + .45 * _incha)
	if is_instance_valid(_mon) and _foge > 0: _mon.global_position.z -= _foge * dt
	for m in _pil: if is_instance_valid(m[0]): m[0].global_position.z -= m[2] * dt; m[0].rodar(dt, m[2]); m[0].sentar(m[1])
func _massa(p: Vector3, r: float) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .5; s.height = 1.0; s.radial_segments = 48; s.rings = 26; i.mesh = s; var m: ShaderMaterial = _gos.duplicate(); m.set_shader_parameter("sobe", 99.0); m.set_shader_parameter("onda", .55); i.material_override = m; add_child(i); i.global_position = Onibus.B + p; i.scale = Vector3(r, r * .45, r); return i
func _fala_de(id: String, s: float) -> void: await _voz(id, s, "???:  " + Falas.dados()[id][2] if id == "i05" else "")
func _cena() -> void:
	var B: Vector3 = Onibus.B; var f = nivel.facef; _branco.color = Color.BLACK; _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .6)
	# 1. O ônibus freia
	_cam.fov = 52; _plano(B, Vector3(4.6, .9, -10), Vector3(-.4, 1.6, 0), Vector3(3.9, 1.1, -8.2), Vector3(0, 1.7, 0), 2.6); _som("arremesso", 6, .45); _som("lata", 2, .5); motos.bus.tranco = 1.2; _treme = .5; await _esp(1.5); await _fala_de("i01", 1.8)
	# 2. O corpo derrete
	if is_instance_valid(f): f.set_physics_process(false); f.global_position = B + Vector3(0, .3, 30); create_tween().tween_property(f._corpo, "scale", Vector3(5, .4, 5), 1.7)
	for k in 7: var a := k * TAU / 7; var m := _massa(Vector3(cos(a) * 1.6, .1, 27 + sin(a) * 1.4), 1.0); _bolha.append(m); create_tween().tween_property(m, "scale", Vector3(3.2, .9, 3.2), 1.5)
	_plano(B, Vector3(2.8, 1.7, 19), Vector3(0, .8, 28), Vector3(2.0, 1.1, 20.5), Vector3(0, .5, 27), 2.4); _som("gosma", 6, .8); await _esp(1.9); if is_instance_valid(f): f.visible = false
	# 3. O China vai conferir; a gosma vem pelo chão
	_por("china", PE, Vector3(0, 0, 30)); _por("talao", Vector3(-1.6, 0, 8.6), PE); _por("ceo", Vector3(1.4, 0, 8.2), PE); _por("apu", Vector3(.2, 0, 7.6), PE); _por("liro", Vector3(-2.7, 0, 7.7), PE); _por("positanga", Vector3(2.6, 0, 7.4), PE)
	for k in _bolha.size(): var m: MeshInstance3D = _bolha[k]; m.global_position = B + Vector3(randf_range(-.9, .9), .05, 21 + k * .7); var tw := create_tween().set_parallel(); tw.tween_property(m, "global_position", B + PE + Vector3(randf_range(-.28, .28), .06, .12 + k * .10), 1.9 + k * .16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE); tw.tween_property(m, "scale", Vector3(.75, .30, 1.1), 1.8)
	_plano(B, Vector3(1.5, .55, 9.6), Vector3(0, 1.0, 16), Vector3(1.2, .45, 10.6), Vector3(0, .55, 14), 3.8); _som("gosma", 8, 1.0); await _fala_de("i02", 1.7); await _fala_de("i03", 1.6)
	# 4. Sobe pelo corpo inteiro
	_plano(B, Vector3(-1.9, 1.0, 15.4), PE + Vector3(0, .8, 0), Vector3(-1.0, 1.55, 14.9), PE + Vector3(0, 1.45, 0), 2.9); _som("gosma", 10, .8); create_tween().tween_property(self, "_dor", 1.0, .8); create_tween().tween_method(func(x: float): _gos.set_shader_parameter("sobe", x), -.2, 2.3, 2.5); await _esp(.7); _som("grito", 6, 1.15); await _fala_de("i04", 1.9)
	# 5. Incha
	_plano(B, Vector3(1.6, .5, 16.2), PE + Vector3(0, 1.1, 0), Vector3(2.0, .4, 16.9), PE + Vector3(0, 1.5, 0), 2.0); _gos.set_shader_parameter("onda", .20); create_tween().tween_property(self, "_incha", 1.0, 1.6).set_trans(Tween.TRANS_ELASTIC); _som("gemido2", 8, .5); _som("carne", 8, .5); for k in 6: await _esp(.25); _treme = .5; nivel._faiscas(B + PE + Vector3.UP * 1.3, 20, Color(.05, .12, .9), 5.0)
	# 6. Explode no monstro; os braços de baixo rasgam para fora
	for id in _g: _g[id].visible = false
	for m in _bolha: m.queue_free()
	_mon = Monstro.new(); _mon.demo = true; _mon.fantoche = true; _mon.nivel = nivel; _mon.jogador = nivel.jogador; _mon.position = B + PE; add_child(_mon); _mon.collision_layer = 0; _mon.rotation.y = PI; _mon.estado = _mon.E.CACAR; _mon._bracos = .02; _mon._corpo.scale = Vector3.ONE * .85; _mon.vel_anim = 0
	_branco.color = Color(.02, .05, .35); _branco.modulate.a = .8; create_tween().tween_property(_branco, "modulate:a", 0.0, .4); _treme = 1.4; _som("explosao", 6, .6); _som("carne", 10, .4); _cam.fov = 55; _plano(B, Vector3(-1.4, .8, 8.6), PE + Vector3(0, 1.9, 0), Vector3(-1.0, .6, 7.8), PE + Vector3(0, 2.2, 0), 3.0)
	create_tween().tween_property(_mon._corpo, "scale", Vector3.ONE * Monstro.K, .8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await _esp(1.1); create_tween().tween_property(_mon, "_bracos", 1.0, .55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _treme = 1.0; _som("carne", 12, .45); _som("gosma", 8, .6); nivel._faiscas(B + PE + Vector3.UP * 2, 50, Color(.05, .12, .9), 8.0); await _esp(1.2)
	# 7. O rosto
	var r: Vector3 = _mon.olhos() if is_instance_valid(_mon) else B + PE; _cam.fov = 42; _plano(r, Vector3(-.7, -.1, -2.6), Vector3(0, -.12, 0), Vector3(-.35, -.05, -1.7), Vector3(0, -.08, 0), 4.6); _som("rugido", 10, .5); _treme = .7; await _esp(.4); await _fala_de("i05", 2.3)
	# 8. Corre!
	for id in ["talao", "liro", "apu", "ceo", "positanga"]: _g[id].visible = false
	var n := 0
	for id in ["talao", "liro", "apu", "ceo", "positanga"]: var x: float = [-2.4, 2.2, -.6, .9, -3.6][n]; var m := Moto.nova(id, n < 2); add_child(m); m.global_position = B + Vector3(x, 0, [-3.0, -5.5, -7.5, -1.0, -8.5][n] - 8); _g[id].visible = true; _anda[id] = 0.0; _pil.append([m, _g[id], 0.0]); n += 1
	_cam.fov = 58; _plano(B, Vector3(-1.2, .9, -24), Vector3(0, 1.2, -8), Vector3(.8, 1.1, -30), Vector3(0, 1.8, -10), 3.6); _som("moto_acelera", 6, .9); await _fala_de("i06", .9); if is_instance_valid(_mon): _mon.global_position = B + Vector3(3.4, 0, 8); _mon.vel_anim = 3.0
	for m in _pil: create_tween().tween_method(func(v: float): m[2] = v, 0.0, 13.0, 1.6)
	_foge = 10.0; _som("moto_acelera", 9, 1.15); _som("rugido", 8, .6); await _esp(2.5); _fim()
func _process(dt: float) -> void:
	super(dt)
	if _pulou and not _ja: _fim()
var _ja := false
func _fim() -> void:
	if _ja: return
	_ja = true; for r in Rede.remotos.values(): if is_instance_valid(r): r.visible = true
	super(); motos.comecar()
