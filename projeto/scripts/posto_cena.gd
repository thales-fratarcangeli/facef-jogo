class_name PostoCena extends Satelite
## As três cutscenes do posto: a chegada, a explosão do ônibus e o composto V. As falas são as gravadas.
const COR_V := Color(.25, .75, 1)
var posto: Posto; var qual := 0; var O := Posto.P; var _g := {}; var _anda := {}; var _modo_g := {}; var _quem := ""; var _pl: AudioStreamPlayer; var _bebe := {}; var _sobe := {}; var _frascos := {}; var _bicho: Facefinho; var _passos := 0.0; var _bus: Node3D; var _ja := false; var _onde_f := Vector3.ZERO
func _orbita() -> void: pass
func _palco() -> void:
	nivel.hud.chefe(0, false); nivel.jogador._dor = 0.0; nivel.hud.pos.set_shader_parameter("dor", 0.0); nivel.hud.pos.set_shader_parameter("vida", 1.0); nivel.hud.pos.set_shader_parameter("medo", 0.0); _g = posto.gente; _bus = posto.bus._bus; _cam.fov = 48; var ench := OmniLight3D.new(); ench.light_color = Color(1, .90, .78); ench.light_energy = .55; ench.omni_range = 3.2; ench.position = Vector3(.5, .45, .1); ench.light_specular = .2; _cam.add_child(ench); _fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _fala.offset_left = 30; _fala.offset_right = -30; _fala.offset_top = -68; _fala.offset_bottom = 0; _fala.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _fala.add_theme_font_size_override("font_size", 19)
	for id in _g: _g[id].visible = false; _anda[id] = 0.0; _g[id].scale = Vector3.ONE; posto._marcas[id].visible = false
	for r in Rede.remotos.values(): if is_instance_valid(r): r.visible = false
func _por(id: String, p: Vector3, para: Vector3, vel := 0.0) -> void: var b: Boneco = _g[id]; b.visible = true; b.global_position = O + p; var d := para - p; b.rotation = Vector3(0, atan2(d.x, d.z), 0); _anda[id] = vel
func _poses(dt: float) -> void:
	if _pulou and is_instance_valid(_pl): _pl.queue_free(); _pl = null
	for id in _g:
		var b: Boneco = _g[id]; if not is_instance_valid(b) or not b.visible: continue
		if _sobe.has(id): Posto.pose_voo(b, _t, .22 + .2 * sin(_t * 1.3 + b.semente)); b.global_position.y = lerpf(b.global_position.y, O.y + _sobe[id] + sin(_t * 1.6 + b.semente) * .15, 1 - exp(-dt * 1.6)); continue
		if _anda[id] > 0: b.position += b.basis.z * _anda[id] * dt; b.andar(dt, minf(_anda[id], 2.9))
		else: b.parado(_t)
		if _quem == id: Posto.gesto(b, _t)
		if _bebe.has(id): var u: float = _bebe[id]; b.r("braco_d", -1.15 * u, .30 * u, -.05); b.r("antebraco_d", -1.95 * u, .5 * u); b.r("cabeca", -.45 * u)
	if is_instance_valid(_bicho) and _bicho.demo and _bicho.vel_anim > 0: _bicho.global_position += _bicho.global_basis.z * _bicho.vel_anim * dt
func _diz(id: String, pausa := .25) -> void:
	if _pulou: return
	_quem = Falas.quem(id); _fala.text = Falas.texto(id); _pl = Falas.tocar(id, self); await _esp(Falas.dura(id) + pausa); _fala.text = ""; _quem = ""
func _foca(id: String, para: Vector3, lado := .5, perto := 1.25, s := 6.0) -> void:
	## Rosto de quem fala, visto do meio da roda.
	var h: Vector3 = _g[id].global_position - O + Vector3(0, 1.62, 0); var d := (Vector3(para.x, h.y, para.z) - h).normalized().rotated(Vector3.UP, lado); _plano(O, h + d * perto + Vector3(0, -.03, 0), h + Vector3(0, -.04, 0), h + d * (perto - .14) + Vector3(0, .0, 0), h + Vector3(0, -.03, 0), s)
func _cena() -> void:
	var antes := []; for n in nivel.get_children(): if n is Criatura: antes.append(n)
	match qual:
		Posto.F.CHEGADA: await _chegada()
		Posto.F.EXPLOSAO: await _explosao()
		Posto.F.COMPOSTO: await _composto()
	if qual == Posto.F.COMPOSTO: for n in antes: if is_instance_valid(n): n.queue_free()
	_fim()

# ---------- 1. A chegada ----------
func _chegada() -> void:
	_branco.color = Color.BLACK; _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .9)
	var fo := []; for s in [-1, 1]: var l := SpotLight3D.new(); l.position = Vector3(1.05 * s, 1.15, -5.9); l.spot_range = 26; l.spot_angle = 28; l.light_energy = 10; l.light_color = Color(1, .92, .78); _bus.add_child(l); fo.append(l)
	_bus.position = Posto.VAGA + Vector3(0, 0, 20); var tw := create_tween(); tw.tween_property(_bus, "position", Posto.VAGA, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_plano(O, Vector3(-8.5, 1.5, 19.5), Vector3(3, 2.6, 6), Vector3(-6.5, 1.7, 17.0), Vector3(5.5, 2.0, 6), 4.4); _som("motor", 0, .9); await _esp(2.9); _som("lata", 0, .5); _som("arremesso", 2, .4); await _esp(1.2)
	# As armas ficam no ônibus
	var ar := Node3D.new(); add_child(ar); ar.global_position = O + Posto.VAGA + Vector3(-.3, .9, -2.2); var luz := OmniLight3D.new(); luz.position = Vector3(.2, 1.5, .4); luz.light_color = Color(1, .82, .6); luz.light_energy = 2.2; luz.omni_range = 4; ar.add_child(luz); var armas := []
	for k in 6:
		var n := Node3D.new(); ar.add_child(n); var m: Node3D
		if k == 1: m = Doze.modelo()
		elif k == 3: m = Metralhadora.new()
		elif k == 4: m = Espada.modelo()
		else: m = load("res://assets/modelos/service_pistol/service_pistol.gltf").instantiate()
		n.add_child(m); m.rotation = Vector3(PI / 2, 0, 0) if k != 3 else Vector3.ZERO; n.position = Vector3([-.25, .05, .28, -.02, .30, .02][k], .05 + (.12 if k == 3 else 0.0), [-.35, .15, -.30, .45, .25, -.55][k]); n.rotation.y = [.4, 1.7, -.6, 1.2, .3, 2.4][k]; n.visible = false; armas.append(n)
	_plano(O + Posto.VAGA, Vector3(.45, 2.35, -.9), Vector3(-.25, .95, -2.2), Vector3(.35, 2.15, -1.1), Vector3(-.25, .95, -2.1), 4.4); tw.kill(); _bus.position = Posto.VAGA
	_por("wilson", Vector3(4.55, 0, 9.9), Vector3(8, 0, 9.5)); _diz_armas(armas); await _diz("p01")
	for l in fo: l.queue_free()
	# A roda de conversa, entre as bombas e o ônibus
	var c := Vector3(7.7, 0, 9.4); var ids := ["talao", "liro", "apu", "china", "ceo", "positanga"]; ar.visible = false
	for k in 6: var a := -.95 + k * .62; _por(ids[k], c + Vector3(sin(a + PI / 2 - .6) * 1.9, 0, -cos(a + PI / 2 - .6) * 1.9 + .4), c)
	_por("wilson", Vector3(4.9, 0, 9.6), c); _plano(O, Vector3(6.2, 1.9, 14.6), c + Vector3(-.2, 1.2, -.3), Vector3(7.4, 1.75, 14.2), c + Vector3(0, 1.2, -.2), 3.2); await _diz("p02")
	_foca("wilson", c, .35); await _diz("p03")
	for x in [["p04", -.45], ["p05", .4], ["p06", -.4], ["p07", .25], ["p08", -.4], ["p09", .45], ["p10", -.35], ["p11", .4], ["p12", -.3]]: _foca(Falas.quem(x[0]), c, x[1], 1.35 if x[0] in ["p05", "p09"] else 1.2); await _diz(x[0])
	# Entram na loja; o ônibus fica sozinho lá fora
	var k := 0
	for id in ids: _por(id, Vector3(2.6 + (k % 2) * 1.0, 0, 5.4 + k * .85), Vector3(0, 0, -1), 1.7); k += 1
	_plano(O, Vector3(-3.6, 1.5, 4.4), Vector3(2.4, 1.3, 5.5), Vector3(-2.6, 1.7, 5.2), Vector3(3.6, 1.4, 6.0), 2.8); _som("porta", -2); await _esp(2.4)
	for id in ids: _g[id].visible = false
	_plano(O, Vector3(6.4, 1.6, 15.5), Posto.VAGA + Vector3(0, 1.8, 0), Vector3(7.6, 1.5, 14.0), Posto.VAGA + Vector3(0, 1.7, -1), 2.6); _som("gemido2", -2, .5); await _esp(2.2)
func _diz_armas(l: Array) -> void: for n in l: n.visible = true; _som("ferrolho", -1, randf_range(.7, 1.0)); await _esp(.8)

# ---------- 2. O ônibus explode ----------
func _explosao() -> void:
	var s := Posto.VAGA; _por("positanga", Vector3(3.4, 0, -2.2), Vector3(12, 0, 3)); _por("talao", Vector3(2.0, 0, -3.6), Vector3(3.4, 0, -2.2)); _por("wilson", Vector3(3.6, 0, 2.6), s)
	var j := OmniLight3D.new(); j.light_color = Color(1, .10, .05); j.omni_range = 3; j.light_energy = 0; add_child(j); j.global_position = O + Vector3(3.75, 1.25, -1.9); create_tween().tween_property(j, "light_energy", 3.5, 1.2); _som("carga", -4, .6)
	_foca("positanga", Vector3(5.0, 0, 0), -.3, 1.4); await _diz("e01", .4)
	_plano(O, Vector3(4.4, 1.7, -3.2), s + Vector3(0, 1.6, 0), Vector3(4.7, 1.65, -2.2), s + Vector3(0, 1.7, 0), 1.8); _som("coracao", 6); await _esp(.8); _som("coracao", 8); await _esp(.9)
	# Boom
	_plano(O, Vector3(-3.5, 1.3, 17.5), s + Vector3(-1, 2.6, 0), Vector3(-5.2, 1.6, 18.6), s + Vector3(-1.5, 3.4, 0), 3.6); await _esp(.35); _treme = 2.4; _branco.color = Color(1, .85, .6); _branco.modulate.a = .9; create_tween().tween_property(_branco, "modulate:a", 0.0, .5); _som("mega", 11); _som("explosao", 9, .6); _som("lata", 6, .4)
	var o := O + s; posto.explodido(); var cl := OmniLight3D.new(); cl.light_color = Color(1, .55, .22); cl.omni_range = 38; cl.light_energy = 30; add_child(cl); cl.global_position = o + Vector3(0, 5, 0); create_tween().tween_property(cl, "light_energy", 5.0, 3.0)
	for q in [Vector3(0, 2, -3), Vector3(0, 2.4, 0), Vector3(0, 2, 3)]: Ruina.bola(self, o + q, 5.2, 1.7)
	Ruina.onda(self, o + Vector3.UP * .5, 16); Ruina.destrocos(self, o + Vector3.UP, 40, Vector3(2, 2, 5), 8.0, nivel.mat("rusty_painted_metal", Color(.8, .5, .12), .7), O.y); nivel._faiscas(o + Vector3.UP * 2, 90, Color(1, .6, .2), 14.0)
	_armas_voam(o); create_tween().tween_property(_bus, "position:y", 0.0, .7).from(2.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	for k in 5: await _esp(.28); Ruina.bola(self, o + Vector3(randf_range(-1.5, 1.5), randf_range(1, 3), randf_range(-5, 5)), randf_range(2, 3.4), 1.3); _treme = maxf(_treme, 1.0); if k % 2 == 1: _som("explosao", 2, .7)
	await _esp(.9)
	for id in _g: _g[id].visible = false
	_por("wilson", Vector3(6.0, 0, 6.2), s); _por("talao", Vector3(3.6, 0, 7.6), s, 0.0); _foca("wilson", s, .35, 1.4); await _diz("e02"); _foca("talao", s, -.35, 1.3); await _diz("e03")
	# Sai do fogo, pequenininho
	_bicho = Facefinho.new(); _bicho.demo = true; _bicho.fantoche = true; _bicho.nivel = nivel; _bicho.jogador = nivel.jogador; _bicho.position = O + s + Vector3(-1.6, 0, .4); add_child(_bicho); _bicho.collision_layer = 0; _bicho.rotation.y = -PI / 2; _bicho.estado = _bicho.E.CACAR; _bicho.vel_anim = 1.05
	_plano(O, s + Vector3(-6.2, .45, 1.2), s + Vector3(-1.4, 1.0, .4), s + Vector3(-5.9, .55, 1.0), s + Vector3(-2.6, .62, .4), 3.4); _som("gemido3", 4, 1.7); await _esp(3.0)
	_bicho.vel_anim = 0.0; var h: Vector3 = _bicho.olhos() - O; _plano(O, h + Vector3(-1.15, .02, .28), h, h + Vector3(-.85, .0, .16), h, 2.4); await _diz("e04", .5)
	var c := s + Vector3(-7.4, 0, .4); for x in [["ceo", -.2, .0], ["liro", -.9, 1.3], ["apu", -.6, -1.2], ["china", -1.6, .6], ["positanga", -1.7, -.6], ["talao", -.9, 2.4]]: _por(x[0], c + Vector3(x[1], 0, x[2]), s + Vector3(-3, 0, .4))
	_foca("ceo", s + Vector3(-3, 0, .4), .3, 1.3); await _diz("e05")
	_bicho._mudar(_bicho.E.ATACAR); _som("grito", 4, 1.7); _plano(O, h + Vector3(-1.3, .1, .6), h + Vector3(0, -.05, 0), h + Vector3(-1.0, .05, .5), h, 1.0); await _esp(.9)
	_foca("liro", s + Vector3(-3, 0, .4), -.3, 1.3); await _diz("e06")
func _armas_voam(o: Vector3) -> void:
	for k in 9:
		var n: Node3D; if k % 3 == 0: n = Metralhadora.new()
		elif k % 3 == 1: n = Espada.modelo()
		else: n = Doze.modelo()
		add_child(n); n.scale = Vector3.ONE * 1.5; var v := Vector3(randf_range(-7, 1), randf_range(7, 11), randf_range(-1, 6)); var g := Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6)); var de := o + Vector3(0, 1.5, randf_range(-3, 3)); Ruina.chama(n, Vector3.ZERO, .5, false)
		var t := n.create_tween(); t.tween_method(func(u: float): n.global_position = de + v * u + Vector3.DOWN * 5.0 * u * u; n.rotation = g * u; if n.global_position.y < O.y - .4: n.visible = false, 0.0, 3.0, 3.0); t.tween_callback(n.queue_free)

# ---------- 3. O composto V ----------
func _frasco(pai: Node3D, p: Vector3) -> Node3D:
	var n := Node3D.new(); pai.add_child(n); n.position = p; var vid := _m(Color(.6, .8, .9, .25), .05); vid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _cil(n, .013, .013, .075, Vector3.ZERO, vid); _cil(n, .010, .010, .055, Vector3(0, -.006, 0), _luzm(COR_V, 3.5)); _cil(n, .0135, .0135, .014, Vector3(0, .043, 0), _m(Color(.75, .76, .78), .3, .9)); return n
func _composto() -> void:
	var f = nivel.facef; if is_instance_valid(f): f.visible = false
	var c := Vector3(0, 0, 13.6); var ids := ["talao", "liro", "apu", "china", "ceo", "positanga"]; var az := OmniLight3D.new(); az.light_color = COR_V; az.omni_range = 7; az.light_energy = 0; add_child(az); az.global_position = O + c + Vector3(0, 2.6, .6)
	for k in 6: var a := (k - 2.5) * .42; _por(ids[k], c + Vector3(sin(a) * 3.0, 0, -cos(a) * 3.0 + 1.6), c + Vector3(0, 0, 3.2))
	_por("wilson", c + Vector3(3.4, 0, 6.0), c, 1.5); _branco.color = Color.BLACK; _branco.modulate.a = .8; create_tween().tween_property(_branco, "modulate:a", 0.0, .5); _plano(O, c + Vector3(-2.6, 1.1, 2.4), c + Vector3(2.0, 1.5, 4.4), c + Vector3(-2.0, 1.4, 2.0), c + Vector3(1.4, 1.5, 3.8), 3.0); await _diz("v01")
	_por("wilson", c + Vector3(0, 0, 3.0), c); _foca("wilson", c, .25, 1.35, 3.0); await _esp(.2)
	# O maço de cigarro com os frascos
	var mao := BoneAttachment3D.new(); mao.bone_name = "mao_e"; _g.wilson.esq.add_child(mao); var maco := Node3D.new(); maco.position = Vector3(.01, -.12, .06); mao.add_child(maco); _bloco(maco, Vector3(.085, .055, .055), Vector3.ZERO, _m(Color(.60, .05, .04), .6)); _bloco(maco, Vector3(.086, .018, .056), Vector3(0, .012, 0), _m(Color(.85, .83, .78), .6)); for k in 5: _frasco(maco, Vector3(-.032 + k * .016, .045, 0)).scale = Vector3.ONE * .8
	var lm := OmniLight3D.new(); lm.light_color = COR_V; lm.light_energy = 1.6; lm.omni_range = 1.6; lm.position = Vector3(0, .12, .06); maco.add_child(lm)
	_mostra = true; await get_tree().process_frame; await get_tree().process_frame; var pm := maco.global_position - O; _cam.fov = 27; _plano(O, pm + Vector3(-.28, .26, -.62), pm + Vector3(0, .05, 0), pm + Vector3(-.15, .20, -.46), pm + Vector3(0, .04, 0), 6.0); _som("carga", -8, 1.5); await _diz("v02"); _cam.fov = 48
	_foca("talao", c + Vector3(0, 0, 3.0), .3); await _diz("v03"); _foca("wilson", c, -.3, 1.25); await _diz("v04", .4)
	# Todos bebem
	for id in ids: var a := BoneAttachment3D.new(); a.bone_name = "mao_d"; _g[id].esq.add_child(a); _frasco(a, Vector3(.0, -.11, .05)).scale = Vector3.ONE * 1.5; _frascos[id] = a; _bebe[id] = 0.0
	_mostra = false; maco.visible = false; _por("wilson", c + Vector3(3.6, 0, 1.6), c); _plano(O, c + Vector3(0, 1.45, 4.6), c + Vector3(0, 1.35, -1), c + Vector3(0, 1.5, 3.7), c + Vector3(0, 1.4, -1), 2.6); create_tween().tween_method(func(x: float): for id in _bebe: _bebe[id] = x, 0.0, 1.0, .9); await _esp(1.0); _som("gole", 5, .9); _som("poder", 4); create_tween().tween_property(az, "light_energy", 9.0, 1.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await _esp(1.0)
	for id in _frascos: _frascos[id].queue_free()
	await _esp(1.0); _bebe.clear(); _treme = 1.6; _branco.color = COR_V; _branco.modulate.a = .85; create_tween().tween_property(_branco, "modulate:a", 0.0, .7); _som("soco_forte", 10, .7); _som("mega", 2, 1.3)
	for id in ids: nivel._faiscas(_g[id].global_position + Vector3.UP, 26, COR_V, 7.0); _sobe[id] = .9 + randf() * 1.3
	Ruina.onda(self, O + c + Vector3(0, .5, -1), 9); _plano(O, c + Vector3(2.8, .5, 4.2), c + Vector3(0, 1.9, -1), c + Vector3(3.2, .6, 3.6), c + Vector3(0, 2.6, -1), 3.4); await _esp(1.5)
	_perto_voo("apu"); await _diz("v05"); _perto_voo("china"); await _diz("v06")
	# O Facefinho também quer
	_bicho = Facefinho.new(); _bicho.demo = true; _bicho.fantoche = true; _bicho.nivel = nivel; _bicho.jogador = nivel.jogador; var pb := Vector3(-8, 0, 9.0); _bicho.position = O + pb; add_child(_bicho); _bicho.collision_layer = 0; _bicho.rotation.y = .5; _bicho.estado = _bicho.E.CACAR; _bicho.vel_anim = 0.0; await get_tree().process_frame
	var mb := BoneAttachment3D.new(); mb.bone_name = "mao_d"; _bicho._esq.add_child(mb); _frasco(mb, Vector3(0, -.1, .04)).scale = Vector3.ONE * 2.6; var dz := Vector3(sin(.5), 0, cos(.5)); _plano(O, pb + dz * 2.3 + Vector3(.5, .9, 0), pb + Vector3(0, .8, 0), pb + dz * 1.7 + Vector3(.4, .85, 0), pb + Vector3(0, .9, 0), 1.9); _som("gemido1", 4, 1.8); await _diz("f01", .3)
	_som("gole", 6, 1.3); _som("poder", 8, .8); await _esp(.5); mb.queue_free(); _cam.fov = 60; _plano(O, pb + dz * 7 + Vector3(3, .8, 0), pb + Vector3(0, 1.0, 0), pb + dz * 13 + Vector3(5, .9, 0), pb + Vector3(0, 4.6, 0), 2.8); _treme = .8
	create_tween().tween_method(func(x: float): if is_instance_valid(_bicho): _bicho._corpo.scale = Vector3.ONE * 1.1 * x, .60, 3.9, 2.0).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); _som("carne", 8, .4); posto.derrubar(); _treme = 1.6; Ruina.onda(self, O + pb + Vector3.UP * .4, 9); _som("rugido", 8, .55); await _esp(2.2); _bicho.grande = true; await _diz("f02", .3)
	_cam.fov = 48; _perto_voo("liro"); await _diz("v07"); _plano(O, c + Vector3(-1.5, 1.0, 5.5), pb + Vector3(3, 4.0, 2), c + Vector3(-.5, 1.6, 5.0), pb + Vector3(2, 4.6, 2), 1.4); _som("voo", 4, 1.5); await _esp(1.1)
	maco.queue_free(); mao.queue_free()
var _mostra := false
func _perto_voo(id: String) -> void: var h: Vector3 = _g[id].global_position - O + Vector3(0, 1.5, .35); _plano(O, h + Vector3(.75, -.15, 1.5), h, h + Vector3(.5, .05, 1.3), h + Vector3(0, .12, 0), 3.0)
func _process(dt: float) -> void:
	super(dt)
	if _mostra and _g.has("wilson"): var w: Boneco = _g.wilson; w.r("braco_e", -.75, 0, .05); w.r("antebraco_e", -.95, -.25)
func _fim() -> void:
	if _ja: return
	_ja = true; _bus.position = Vector3(Posto.VAGA.x, 0, Posto.VAGA.z)
	for r in Rede.remotos.values(): if is_instance_valid(r): r.visible = true
	if is_instance_valid(_pl): _pl.queue_free()
	super(); posto.acabou_cena()
