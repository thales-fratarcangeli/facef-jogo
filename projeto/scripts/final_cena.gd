class_name FinalCena extends PostoCena
## O fim da história: o Facef do tamanho do planeta, o sacrifício do China, o grito, o Elias e a formatura.
const TURMA := ["talao", "liro", "apu", "china", "ceo", "positanga"]; const CINCO := ["talao", "liro", "apu", "ceo", "positanga"]
var _tita: Tita; var _elias: Elias; var _mole := {}; var _grande: Label; var _pede: Label; var _barra: ColorRect; var _fundo_b: ColorRect; var _luz_g := {}; var _chuva: ShaderMaterial; var _abalo := 0.0;
func _palco() -> void:
	super(); _cam.far = 3600; _cam.near = .05
	_grande = Label.new(); _ui.add_child(_grande); _grande.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _grande.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _grande.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _grande.add_theme_font_size_override("font_size", 118); _grande.add_theme_color_override("font_outline_color", Color(.45, .02, .01)); _grande.add_theme_constant_override("outline_size", 26); _grande.modulate = Color(1, .9, .55, 0)
	_pede = Label.new(); _ui.add_child(_pede); _pede.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _pede.offset_top = -190; _pede.offset_bottom = -120; _pede.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _pede.add_theme_font_size_override("font_size", 34); _pede.add_theme_color_override("font_outline_color", Color.BLACK); _pede.add_theme_constant_override("outline_size", 10); _pede.visible = false
	for k in 2:
		var c := ColorRect.new(); _ui.add_child(c); c.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); c.offset_left = -220; c.offset_right = 220; c.offset_top = -112; c.offset_bottom = -98; c.color = Color(0, 0, 0, .6) if k == 0 else Color(1, .72, .2); c.visible = false
		if k == 0: _fundo_b = c
		else: _barra = c
func _cena() -> void:
	if is_instance_valid(nivel.facef): nivel.facef.visible = false
	if qual == Posto.F.MAE: await _mae()
	else: await _queda()
	for l in _luz_g.values(): if is_instance_valid(l): l.queue_free()
	for id in _g: _g[id].scale = Vector3.ONE; _g[id].rotation = Vector3.ZERO
	if qual == Posto.F.QUEDA: posto.sair_espaco(); _cam.fov = 48
	if is_instance_valid(nivel.facef) and (qual == Posto.F.QUEDA or not nivel.facef is Tita): nivel.facef.queue_free(); nivel.facef = null
	_fim()
func _novo_tita(p: Vector3, k := Tita.K) -> Tita:
	var t := Tita.new(); t.nivel = nivel; t.jogador = nivel.jogador; t.fantoche = true; add_child(t); t.global_position = p; t.collision_layer = 0; t.crescer(k); t._bafo.stop(); t.rotation.y = 0; return t
func _clarao(cor: Color, a := 1.0, s := .7) -> void: _branco.color = cor; _branco.modulate.a = a; create_tween().tween_property(_branco, "modulate:a", 0.0, s)
func _poses(dt: float) -> void:
	super(dt)
	for id in _mole: # corpo solto, sem força, rodando devagar no espaço
		var b: Boneco = _g[id]; if not b.visible: continue
		var v: Array = _mole[id]; v[1] += dt; b.rotation = Vector3(-.9 + sin(v[1] * .6 + v[0]) * .3, v[0] + v[1] * .22, .5 * sin(v[0])); b.r("cabeca", -.25, .2); b.r("coluna", .25); for l in [["_e", 1.0], ["_d", -1.0]]: b.r("braco" + l[0], -.5 + sin(v[1] + v[0]) * .1, 0, .8 * l[1]); b.r("antebraco" + l[0], -.5); b.r("coxa" + l[0], -.45 * (1.4 if l[1] > 0 else .6)); b.r("canela" + l[0], .7)
	for id in _luz_g: if is_instance_valid(_luz_g[id]): _luz_g[id].global_position = _g[id].global_position + Vector3(0, 1.1, 0)
	if _abalo > 0: _treme = maxf(_treme, _abalo)
func _todos(n: int, texto: String, s: float, cada: Callable) -> void:
	## Pára a história até todo mundo apertar junto.
	_pulou = false; _fala.text = ""; for x in [_pede, _fundo_b, _barra]: x.visible = true
	var u := 0.0
	while is_inside_tree():
		await get_tree().process_frame
		if get_tree().paused: continue
		var ok: bool = posto.pedir(n, s, get_process_delta_time(), Input.is_action_pressed("atirar")); u = 1.0 if ok else posto._carga; var total: int = Rede.remotos.size() + 1
		_pede.text = texto % Jogo.tecla("atirar") + ("\n%d / %d" % [posto._quantos, total] if total > 1 else ""); _pede.pivot_offset = _pede.size / 2; _pede.scale = Vector2.ONE * (1 + sin(_t * 9) * .025 + u * .15); _barra.offset_right = -220 + 440 * u
		if cada.is_valid(): cada.call(u)
		if Input.is_action_pressed("atirar"): Jogo.vibrar(.2 + u * .5, u, .1)
		if ok: break
	_pulou = false; for x in [_pede, _fundo_b, _barra]: x.visible = false
func _escreve(t: String, s: float) -> void:
	if _pulou: return
	_grande.text = t; _grande.pivot_offset = _grande.size / 2; _grande.scale = Vector2.ONE * 2.2; _grande.modulate.a = 1.0; var w := create_tween(); w.tween_property(_grande, "scale", Vector2.ONE, .16).set_ease(Tween.EASE_IN); w.tween_property(_grande, "scale", Vector2.ONE * 1.12, s); w.tween_property(_grande, "modulate:a", 0.0, .3)
func _coro(ids: Array) -> void: for id in ids: if not _pulou: Falas.tocar("g_" + id, self, 6)
func _boletos(boca: Vector3, raio: float, tam: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(1.6, .75) * tam; mm.mesh = q; mm.instance_count = 1400
	for i in 1400: var a := randf() * TAU; mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(randf(), randf(), randf()) * TAU), Vector3(cos(a), randf_range(-.5, .15), sin(a)) * raio * randf_range(.6, 1.3))); mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.custom_aabb = AABB(Vector3.ONE * -raio * 2, Vector3.ONE * raio * 4); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _chuva = ShaderMaterial.new(); _chuva.shader = Shader.new(); _chuva.set_shader_parameter("tex", load("res://assets/gerados/boleto.png"))
	_chuva.shader.code = """shader_type spatial; render_mode cull_disabled; uniform sampler2D tex : source_color, filter_linear_mipmap;
void vertex(){ float f=TIME*3.0*(.5+INSTANCE_CUSTOM.z)+INSTANCE_CUSTOM.x*6.0; VERTEX=mat3(vec3(cos(f),sin(f),0),vec3(-sin(f),cos(f),0),vec3(0,0,1))*VERTEX; }
void fragment(){ vec4 t=texture(tex,UV); ALBEDO=t.rgb*.8; EMISSION=t.rgb*.12; ROUGHNESS=.9; }"""
	i.material_override = _chuva; add_child(i); i.global_position = boca; return i
func _sugar(i: MultiMeshInstance3D, s: float) -> void: create_tween().tween_property(i, "scale", Vector3.ONE * .05, s).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); create_tween().tween_property(i, "rotation:y", 3.0, s)

# ---------- 1. Ele cresce ----------
func _mae() -> void:
	var c := Vector3(0, 0, 13.6); _branco.color = Color.BLACK; _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .7)
	for k in 6: _por(TURMA[k], c + Vector3((k - 2.5) * 1.05, 0, absf(k - 2.5) * .35), c + Vector3((k - 2.5) * 1.05, 0, -20))
	_por("wilson", c + Vector3(-1.6, 0, 2.2), c + Vector3(-1.6, 0, -20)); _limpar_ceu(Color(.05, .022, .030), .9); _abalo = .10
	_foca("wilson", c + Vector3(0, 0, -6), .35, 1.4, 3.0); _som("explosao", -8, .35); await _esp(.7); await _diz("x01", .1)
	# O horizonte se levanta
	var pe := O + Vector3(0, -26, -230); _tita = _novo_tita(pe, 22.0); _tita.pose = "ruge"; var lt := DirectionalLight3D.new(); lt.light_color = Color(1, .42, .20); lt.light_energy = 1.7; lt.rotation = Vector3(.35, .35, 0); add_child(lt)
	_cam.fov = 62; _abalo = .35; _plano(O, c + Vector3(1.4, 1.0, 6.2), c + Vector3(0, 2.0, -4), c + Vector3(.6, .7, 5.4), c + Vector3(0, 34, -110), 4.6); _som("rugido", 9, .35); _som("mega", 0, .4); var bl := _boletos(pe + Vector3(0, 90, 40), 170, 3.4); _sugar(bl, 7.5)
	create_tween().tween_method(func(x: float): if is_instance_valid(_tita): _tita.crescer(x), 22.0, 88.0, 6.5).set_trans(Tween.TRANS_QUAD); await _esp(2.4); await _diz("x02", .4)
	_plano(O, c + Vector3(-3.2, .5, 4.4), c + Vector3(0, 26, -90), c + Vector3(-3.6, .4, 5.0), c + Vector3(0, 52, -90), 2.6); _som("rugido", 9, .28); _abalo = .6; await _esp(2.0); bl.queue_free()
	# Visto do espaço, agarrado no planeta
	_abalo = 0; _clarao(Color.BLACK, 1.0, .8); lt.queue_free(); _devolver_ceu(); posto.ir_espaco(); O = Espaco.C; _tita.crescer(Tita.K); _tita.global_position = O + Tita.PES; _tita.pose = "abraca"; _tita._luz.omni_range = 70; _cam.fov = 48
	_plano(O, Vector3(20, -60, 60), Vector3(0, -80, -30), Vector3(150, 40, 330), Vector3(0, -75, -50), 5.5); _som("vento", -6, .4); _som("gemido2", 6, .35); await _esp(3.0); await _diz("x03", .5)
	# A turma chega voando
	for k in 6: _por(TURMA[k], Vector3((k - 2.5) * 1.7, -1.0 + (k % 2) * .8, 26 + absf(k - 2.5) * 1.1), Vector3((k - 2.5) * 1.7, 0, -60)); _sobe[TURMA[k]] = (k % 2) * .8
	_por("wilson", Vector3(0, -900, 0), Vector3.ZERO); _g.wilson.visible = false; var az := OmniLight3D.new(); az.light_color = Color(.6, .8, 1); az.omni_range = 14; az.light_energy = 2.5; add_child(az); az.global_position = O + Vector3(0, 4, 32)
	_cam.fov = 58; _plano(O, Vector3(-3.5, 1.2, 35), Vector3(0, 2, -60), Vector3(2.5, 2.0, 33), Vector3(0, 3, -60), 3.6); _som("voo", 4, 1.2); await _esp(.8); await _diz("x04", .7)
	_sobe.clear(); _tita.queue_free(); az.queue_free()

# ---------- 2. Tudo dá errado, o grito e o soco ----------
func _solta(id: String, p: Vector3, para: Vector3, s: float) -> void: var b: Boneco = _g[id]; b.visible = true; b.global_position = O + p; _mole[id] = [randf() * TAU, 0.0]; create_tween().tween_property(b, "global_position", O + para, s).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
func _queda() -> void:
	posto.ir_espaco(); O = Espaco.C; if is_instance_valid(nivel.facef) and nivel.facef is Tita: nivel.facef.joga = false; nivel.facef.queue_free(); nivel.facef = null
	_tita = _novo_tita(O + Tita.PES); _tita.pose = "ruge"; _g.wilson.visible = false; var az := OmniLight3D.new(); az.light_color = Color(.75, .85, 1); az.omni_range = 22; az.light_energy = 2.2; add_child(az); az.global_position = O + Vector3(0, 5, 32)
	for k in 6: _por(TURMA[k], Vector3((k - 2.5) * 2.6, (k % 2) * 1.6, 14 + absf(k - 2.5)), Vector3((k - 2.5) * 2.6, 0, -60)); _sobe[TURMA[k]] = (k % 2) * 1.6
	_cam.fov = 56; _plano(O, Vector3(-9, 2.5, 30), Vector3(0, 1, -40), Vector3(-6, 1.5, 34), Vector3(0, 2, -40), 3.0); _som("rugido", 9, .35); _tita.atirar(O + Vector3(0, 1, 14)); await _esp(1.15)
	_clarao(Color(1, .5, .25), 1.0, .6); _treme = 2.0; _som("mega", 10, .7); _sobe.clear(); Ruina.bola(self, O + Vector3(0, 1, 14), 9, 1.4); for k in 6: var id: String = TURMA[k]; _solta(id, Vector3((k - 2.5) * 1.6, .5, 15), Vector3((k - 2.5) * 2.7, -1.6 + (k % 3) * 1.1, 25 + (k * 7 % 5) * .8), 3.0)
	await _esp(2.4); _tita.pose = "abraca"; _som("gemido2", 0, .5); await _rosto_solto("ceo", "x07"); await _rosto_solto("china", "x08", true)
	# O China vai sozinho para dentro da boca
	await _rosto_solto("talao", "x09", true); _mole.erase("china"); _tita.pose = "ruge"; var chi: Boneco = _g.china; chi.global_position = O + Vector3(1.5, 0, 22); chi.rotation = Vector3(0, PI, 0); _sobe["china"] = 0.0
	var rastro := OmniLight3D.new(); rastro.light_color = Color(1, .85, .3); rastro.omni_range = 9; rastro.light_energy = 5; chi.add_child(rastro); rastro.position = Vector3(0, 1, -.8); _cam.fov = 50; _plano(O, Vector3(3.2, 1.6, 26), Vector3(1, .5, 0), Vector3(2.4, 1.2, 24), Vector3(0, -4, -60), 2.8); _som("voo", 6, .9); await _esp(.6); _sobe.erase("china"); var alvo := _tita.boca(); _voa_china = true
	create_tween().tween_property(chi, "global_position", alvo, 2.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await _esp(2.1); _voa_china = false; chi.visible = false; rastro.queue_free(); _som("mordida", 8, .4); _tita.pose = "engasga"; _treme = .8
	_plano(O, Vector3(30, 8, 12), Vector3(0, -8, -80), Vector3(26, 6, 6), Vector3(0, -8, -80), 3.6); await _esp(.9); await _diz("x10", .9)
	# Silêncio. Depois, o grito.
	var ro := CINCO; for k in 5: _mole.erase(ro[k]); var a := (k - 2) * .62; _por(ro[k], Vector3(sin(a) * 3.0, 0, 26 - cos(a) * 3.0 + 1.0), Vector3(0, 0, 30)); _sobe[ro[k]] = 0.0
	for id in ro: var l := OmniLight3D.new(); l.light_color = Color(1, .72, .28); l.omni_range = 5; l.light_energy = 0.0; add_child(l); _luz_g[id] = l
	_em_pe = true; _cam.fov = 46; _foca_e("talao", 1.3, 3.0); await _diz("x11", .4)
	_plano(O, Vector3(-1.6, .8, 28.6), Vector3(0, 1.05, 24.5), Vector3(1.4, 1.2, 28.2), Vector3(0, 1.05, 24.5), 14.0); _som("coracao", 6, .8)
	var pul := [0.0]; await _todos(1, "SEGUREM  %s  PARA GRITAR", 2.6, func(u: float):
		for id in _luz_g: _luz_g[id].light_energy = u * 9 * (.8 + .2 * sin(_t * 30 + _g[id].semente)); _g[id].r("cabeca", -.25 * u)
		_abalo = u * .5; _cam.fov = 46 + u * 10; if u > pul[0] + .12: pul[0] = u; _som("carga", -6 + u * 10, .7 + u * .7))
	_abalo = 0; _coro(ro); _escreve("SOMOS FIRMA!", 1.5); _treme = 1.6; _som("mega", 4, 1.3); _som("poder", 8); Ruina.onda(self, O + Vector3(0, 1, 25), 30); _plano(O, Vector3(0, .5, 29.6), Vector3(0, 1.3, 24.5), Vector3(0, .4, 28.6), Vector3(0, 1.4, 24.5), 1.9); await _esp(1.9)
	# A fusão
	for k in 5: _g[ro[k]].set_meta("a", k * TAU / 5)
	var meio := O + Vector3(0, 1.5, 25); var sol := MeshInstance3D.new(); var es := SphereMesh.new(); es.radius = 1; es.height = 2; sol.mesh = es; sol.material_override = _luzm(Color(1, .80, .38), 7); add_child(sol); sol.global_position = meio; sol.scale = Vector3.ONE * .05; _sobe.clear(); _em_pe = false
	_plano(O, Vector3(3, 2.6, 31), Vector3(0, 1.3, 25), Vector3(-3, 1.8, 33.5), Vector3(0, 1.4, 25), 2.6); _som("carga", 8, .6); create_tween().tween_property(sol, "scale", Vector3.ONE * 2.6, 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	create_tween().tween_method(func(u: float):
		for id in CINCO: var a: float = _g[id].get_meta("a") + u * u * 26; var r := 3.4 * (1 - u); _g[id].global_position = meio + Vector3(cos(a) * r, -.9 + sin(a * .5) * .6 * u, sin(a) * r); _g[id].rotation = Vector3(.9 * u, -a, 0); _g[id].scale = Vector3.ONE * maxf(.05, 1 - u * u * .95), 0.0, 1.0, 2.4); await _esp(2.4)
	for id in CINCO: _g[id].visible = false; _g[id].scale = Vector3.ONE
	for l in _luz_g.values(): l.queue_free()
	_luz_g.clear(); az.queue_free(); _clarao(Color(1, .95, .8), 1.0, 1.6); _som("mega", 12, .55); _som("explosao", 6, .4); _treme = 1.5; sol.queue_free()
	# O Elias: do tamanho de uma pessoa, na frente de um monstro do tamanho do planeta
	var e0 := Vector3(0, 0, 25); _tita.pose = "ruge"; _elias = Elias.criar(1.0); add_child(_elias); _elias.global_position = O + e0; _elias.rotation.y = PI; _elias.brilho(2.5); create_tween().tween_method(_elias.brilho, 2.5, 0.0, 2.6)
	var le := OmniLight3D.new(); le.light_color = Color(1, .90, .78); le.omni_range = 16; le.light_energy = 3.0; _elias.add_child(le); le.position = Vector3(-.3, 2.6, 3.4)
	_cam.fov = 44; _plano(O, e0 + Vector3(-1.5, .15, -2.4), e0 + Vector3(0, .7, 0), e0 + Vector3(-1.0, .7, -4.0), e0 + Vector3(0, 1.22, 0), 4.2); await _esp(3.2); if _pulou: _elias.brilho(0.0)
	_cam.fov = 50; _plano(O, Vector3(16, 4, -8), Vector3(0, -4, -80), Vector3(12, 3, -12), Vector3(0, -4, -80), 2.2); await _diz("x12", .3)
	_cam.fov = 30; _plano(O, e0 + Vector3(-.5, 1.70, -2.6), e0 + Vector3(0, 1.66, 0), e0 + Vector3(-.2, 1.70, -2.1), e0 + Vector3(0, 1.68, 0), 2.8); await _esp(.5); await _diz("x13", .5)
	_cam.fov = 60; _plano(O, e0 + Vector3(1.6, 1.5, 4.6), Vector3(0, 0, -80), e0 + Vector3(.9, 1.2, 6.2), Vector3(0, 0, -80), 5.4); _som("rugido", 9, .4); _abalo = .3; await _diz("x14", .3); _abalo = 0
	_cam.fov = 24; _plano(O, e0 + Vector3(.1, 1.70, -2.5), e0 + Vector3(0, 1.69, 0), e0 + Vector3(.05, 1.70, -2.3), e0 + Vector3(0, 1.69, 0), 3.0); await _esp(1.0); await _diz("x15", .7)
	# Um soco
	_cam.fov = 52; _plano(O, e0 + Vector3(-2.2, 1.3, 2.6), Vector3(4, 1, -40), e0 + Vector3(-1.9, 1.4, 2.2), Vector3(4, 1, -40), 12.0); create_tween().tween_property(_elias, "soco", 0.0, .5).from(0.0); pul[0] = 0.0
	await _todos(2, "TODOS JUNTOS:  %s  UM SOCO", .9, func(u: float): _elias.brilho(u * .5); if u > pul[0] + .2: pul[0] = u; _som("carga", 0, .5 + u * .5))
	_tita.pose = "ruge"; var bate := _tita.no_rosto(Vector3(-.02, 1.70, .30)) - O + Vector3(0, -1.4, 1.6); _cam.fov = 58; _plano(O, bate + Vector3(4.6, 2.4, 9.0), bate + Vector3(0, 1.4, 1), bate + Vector3(3.6, 2.0, 5.2), bate + Vector3(0, 1.3, .2), .8); _som("voo", 8, .6); create_tween().tween_property(_elias, "global_position", O + bate, .42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART); await _esp(.34); create_tween().tween_property(_elias, "soco", 1.0, .10); await _esp(.75) # um instante de silêncio com o punho encostado
	_elias.soco = 1.0; _elias.global_position = O + bate; _elias.brilho(0.0); _tita.pose = "apanha"; _clarao(Color.WHITE, 1.0, .5); _cam.fov = 52; var im := O + bate + Vector3(0, 1.4, -1); _plano(O, Vector3(235, 25, -20), Vector3(0, -50, -80), Vector3(245, 25, -14), Vector3(0, -50, -90), 2.4); _treme = 2.6; _som("mega", 14, .5); _som("soco_forte", 14, .35); _som("explosao", 10, .4); Jogo.vibrar(1, 1, 1.2)
	for k in 3: Ruina.onda(self, im, 160 + k * 130)
	_faixa(im); await _esp(.9)
	create_tween().tween_property(_tita, "global_position", O + Vector3(-60, 60, -1000), 2.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); create_tween().tween_property(_tita, "tomba", 2.6, 2.6); _som("morte", 6, .4); await _esp(.5)
	_cam.fov = 50; _plano(O, bate + Vector3(-1.6, 1.6, 4.4), bate + Vector3(-14, 6, -90), bate + Vector3(-1.9, 1.7, 5.0), bate + Vector3(-60, 60, -600), 2.4); await _esp(2.1)
	var fim_t := _tita.cabeca(); _tita.visible = false; _clarao(Color(1, .93, .75), 1.0, 1.2); _treme = 2.0; _som("mega", 12, .45); for k in 6: Ruina.bola(self, fim_t + Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * 60, randf_range(110, 200), randf_range(1.8, 3.2))
	for k in 3: Ruina.onda(self, fim_t, 260 + 220 * k)
	await _esp(.8); _carimbo(); await _esp(2.5)
	# Sobrou o Elias. E o China.
	_elias.soco = -1.0; _elias.global_position = O + e0; _cam.fov = 30; _plano(O, e0 + Vector3(-.6, 1.7, -2.7), e0 + Vector3(0, 1.66, 0), e0 + Vector3(-.4, 1.7, -2.4), e0 + Vector3(0, 1.66, 0), 3.0); await _esp(.5); await _diz("x16", .4)
	var cp := e0 + Vector3(1.35, .25, -.5); _g.china.visible = true; _g.china.global_position = O + cp + Vector3(1, 3, -12); _g.china.rotation = Vector3(0, PI + .25, 0); _sobe["china"] = cp.y; _em_pe = true; create_tween().tween_property(_g.china, "global_position:x", O.x + cp.x, .9); create_tween().tween_property(_g.china, "global_position:z", O.z + cp.z, .9).set_ease(Tween.EASE_OUT)
	_cam.fov = 46; _plano(O, e0 + Vector3(.2, 1.5, -4.6), e0 + Vector3(.6, 1.35, 0), e0 + Vector3(.5, 1.5, -3.8), e0 + Vector3(.7, 1.4, 0), 3.6); _som("poder", 0, 1.3); await _esp(1.0); await _diz("x17", .8)
	await _formatura()
var _em_pe := false; var _voa_china := false
func _process(dt: float) -> void:
	super(dt)
	if _em_pe: # flutuando em pé, de punho fechado
		for id in _sobe: var b: Boneco = _g[id]; b.rotation.x = 0; b.parado(_t); for l in [["_e", 1.0], ["_d", -1.0]]: b.r("braco" + l[0], -.25, 0, .22 * l[1]); b.r("antebraco" + l[0], -1.2, -.2 * l[1]); b.r("coxa" + l[0], -.12 if l[1] > 0 else .10); b.r("canela" + l[0], .35)
	if _festa: for id in TURMA: for l in [["_e", 1.0], ["_d", -1.0]]: _g[id].r("braco" + l[0], -2.75 + sin(_t * 8 + _g[id].semente) * .15, 0, .25 * l[1]); _g[id].r("antebraco" + l[0], -.25)
	if _voa_china: Posto.pose_voo(_g.china, _t, 1.0)
	if _luz_g.size() > 0 and posto._pede == 1: for id in _luz_g: _g[id].r("mandibula", .30 * posto._carga)
func _foca_e(id: String, perto: float, s: float) -> void: var b: Boneco = _g[id]; var h := b.global_position - O + Vector3(0, 1.58, 0); var d := b.global_basis.z; _plano(O, h + d * perto + Vector3(.35, -.05, 0), h, h + d * (perto - .25) + Vector3(.2, 0, 0), h, s)
func _rosto_solto(id: String, fala: String, firme := false) -> void:
	## Um amigo de cada vez, boiando perto da câmera.
	if _pulou: return
	var b: Boneco = _g[id]; if firme: _mole.erase(id); _sobe[id] = b.global_position.y - O.y; _em_pe = true; b.rotation = Vector3.ZERO; await get_tree().process_frame
	var p := b.global_position - O; var h := p + (b.global_basis * Vector3(0, 1.55, 0)); var d := (b.global_basis.z + Vector3(0, .1, .3)).normalized(); _cam.fov = 46; _plano(O, h + d * 1.9, h, h + d * 1.5, h, 3.0); await _diz(fala, .35)
	if firme: _sobe.erase(id); _em_pe = false
func _faixa(p: Vector3) -> void:
	## Riscos de impacto, como num quadrinho.
	var m := _luzm(Color(1, .93, .75), 5)
	for k in 40: var a := randf() * TAU; var d := Vector3(cos(a) * .4, sin(a), randf_range(-.6, .6)).normalized(); var n := _bloco(self, Vector3(.5, .5, 1), p, m); n.global_transform = Transform3D(Basis(), p + d * 30).looking_at(p + d * 90, Vector3.UP if absf(d.y) < .9 else Vector3.RIGHT); n.scale = Vector3(1, 1, randf_range(30, 90)); var t := n.create_tween().set_parallel(); t.tween_property(n, "global_position", p + d * randf_range(180, 360), .5).set_ease(Tween.EASE_OUT); t.tween_property(n, "scale", Vector3(.05, .05, 40), .5); t.chain().tween_callback(n.queue_free)
func _carimbo() -> void:
	if _pulou: return
	var p := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0, 0, 0, 0); s.border_color = Color(.86, .04, .03); s.set_border_width_all(14); s.set_corner_radius_all(16); s.content_margin_left = 40; s.content_margin_right = 40; s.content_margin_top = 4; s.content_margin_bottom = 4; p.add_theme_stylebox_override("panel", s); var l := Label.new(); l.text = "QUITADO"; l.add_theme_font_size_override("font_size", 150); l.add_theme_color_override("font_color", Color(.86, .04, .03)); p.add_child(l); _ui.add_child(p)
	p.reset_size(); p.pivot_offset = p.size / 2; p.position = get_viewport().get_visible_rect().size / 2 - p.size / 2; p.rotation = -.20; p.scale = Vector2.ONE * 4; p.modulate.a = 0; var t := create_tween(); t.tween_property(p, "modulate:a", 1.0, .10); t.parallel().tween_property(p, "scale", Vector2.ONE, .16).set_ease(Tween.EASE_IN); t.tween_callback(func(): _treme = 1.2; _som("soco_forte", 12, .6)); t.tween_interval(1.9); t.tween_property(p, "modulate:a", 0.0, .4); t.tween_callback(p.queue_free)

# ---------- 3. A formatura ----------
func _formatura() -> void:
	_clarao(Color(1, .96, .88), 1.0, 1.8); _som("sino", 4, 1.0); posto.sair_espaco(); if is_instance_valid(_elias): _elias.queue_free()
	if is_instance_valid(_tita): _tita.queue_free()
	O = Posto.P; _sobe.clear(); _mole.clear(); _em_pe = false; _limpar_ceu(Color(.62, .33, .20), .8); nivel.amb.ambient_light_color = Color(1, .80, .66); var sol := DirectionalLight3D.new(); sol.light_color = Color(1, .72, .42); sol.light_energy = 1.3; sol.rotation = Vector3(-.28, 2.6, 0); sol.shadow_enabled = Jogo.op.qualidade > 0; add_child(sol); var enc := DirectionalLight3D.new(); enc.light_color = Color(1, .84, .70); enc.light_energy = .7; enc.rotation = Vector3(-.35, .35, 0); add_child(enc)
	var c := Vector3(0, 0, 15.5); var ch := {}
	for k in 6: var id: String = TURMA[k]; _g[id].scale = Vector3.ONE; _por(id, c + Vector3((k - 2.5) * .80, 0, absf(k - 2.5) * .12), c + Vector3((k - 2.5) * .55, 0, 9)); ch[id] = _capelo(_g[id])
	_por("wilson", c + Vector3(3.4, 0, 1.2), c + Vector3(0, 0, 3)); _cam.fov = 44; _plano(O, c + Vector3(-3.4, 1.0, 5.6), c + Vector3(.2, 1.35, 0), c + Vector3(1.0, 1.4, 5.0), c + Vector3(0, 1.3, 0), 7.0); await _esp(1.4); await _diz("x18", .5); await _diz("x19", .4)
	_foca("wilson", c + Vector3(0, 0, 3), .25, 1.35, 3.0); await _diz("x20", .4)
	_plano(O, c + Vector3(0, .9, 5.2), c + Vector3(0, 1.6, 0), c + Vector3(0, .7, 6.0), c + Vector3(0, 2.3, 0), 3.6); await _esp(.5); _festa = true; _coro(TURMA); _escreve("SOMOS FIRMA!", 1.8); _som("mega", -8, 1.6)
	for id in ch: var n: Node3D = ch[id]; n.reparent(self); var p := n.global_position; var t := n.create_tween(); t.tween_property(n, "global_position", p + Vector3(randf_range(-.5, .5), randf_range(2.2, 3.4), randf_range(0, .8)), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); n.create_tween().tween_property(n, "rotation", Vector3(randf_range(3, 7), randf_range(-4, 4), randf_range(-3, 3)), 2.2); t.tween_property(n, "global_position", p + Vector3(randf_range(-1, 1), -1.7, 1.4), .9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await _esp(2.4); _branco.color = Color.BLACK; create_tween().tween_property(_branco, "modulate:a", 1.0, .9); await _esp(1.0); _devolver_ceu()
var _festa := false
func _capelo(b: Boneco) -> Node3D:
	var a := BoneAttachment3D.new(); a.bone_name = "cabeca"; b.esq.add_child(a); var n := Node3D.new(); var topo: float = {"liro": .235, "talao": .215, "apu": .205}.get(b.quem, .185); n.position = Vector3(0, topo, .01); n.rotation = Vector3(-.10, 0, .05); a.add_child(n); var p := _m(Color(.012, .012, .016), .75); _cil(n, .098, .092, .07, Vector3(0, -.035, 0), p); _bloco(n, Vector3(.27, .010, .27), Vector3(0, .005, 0), p, Vector3(0, PI / 4, 0)); var o := _m(Color(.85, .58, .12), .4); _bloco(n, Vector3(.005, .005, .15), Vector3(.05, .013, .05), o, Vector3(0, PI / 4, 0)); _cil(n, .010, .004, .10, Vector3(.105, -.045, .105), o); return n
