class_name Libertacao extends Satelite
## Na câmara 13, o China se apoia no painel e abre a cápsula sem querer. Todos assistem.
var _g := {}; var _anda := {}; var _o := Vector3.ZERO; var _apoia := 0.0; var _f: Node3D; var _ja := false; var _fala_quem := ""
func _orbita() -> void: pass
func _palco() -> void:
	_o = nivel.tanque.global_position
	for id in Elenco.L: var b := Elenco.corpo(id); add_child(b); b.visible = false; _g[id] = b; _anda[id] = 0.0; if id == nivel.reator_id: b.armadura()
	for l in [[Vector3(-5, 4.2, -7), Vector3(0, 1, -3), 9.0, Color(.72, .86, 1)], [Vector3(5.5, 3.4, -1), Vector3(0, 1.2, -3), 7.0, Color(1, .74, .50)]]: var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(_o + l[0], _o + l[1]); s.spot_range = 16; s.spot_angle = 42; s.light_energy = l[2]; s.light_color = l[3]; s.shadow_enabled = Jogo.op.qualidade > 0
	for r in Rede.remotos.values() + [nivel.jogador]: if is_instance_valid(r): r.visible = false
	nivel.portas[Pistas.PORTA_CAMARA].mover(true, _o, false, true)
func _por(id: String, p: Vector3, para: Vector3, vel := 0.0) -> void: var b: Boneco = _g[id]; b.visible = true; b.global_position = _o + p; var d := para - p; b.rotation = Vector3(0, atan2(d.x, d.z), 0); _anda[id] = vel
func _poses(dt: float) -> void:
	for id in _g:
		var b: Boneco = _g[id]; if not is_instance_valid(b) or not b.visible: continue
		if _anda[id] > 0: b.position += b.basis.z * _anda[id] * dt; b.andar(dt, minf(_anda[id], 4.5))
		else: b.parado(_t)
	var c: Boneco = _g.get("china"); if c and c.visible and _apoia > 0: c.r("coluna", -.10 * _apoia, 0, .08 * _apoia); c.alcancar("braco_e", "antebraco_e", "mao_e", (c.global_position + Vector3(-.35, .95, 0)).lerp(nivel.tanque.painel(), _apoia), Vector3(-1, 0, -.4))
func _process(dt: float) -> void:
	super(dt)
	if _pulou and not _ja: _fim()
func _cena() -> void:
	var t: Tanque = nivel.tanque; _branco.color = Color.BLACK; _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .7)
	# 1. Entram na câmara
	var pos := {"talao": Vector3(-1.1, 0, -3.0), "ceo": Vector3(-.1, 0, -2.7), "china": Vector3(1.5, 0, -2.45), "liro": Vector3(-2.4, 0, -3.8), "apu": Vector3(.7, 0, -4.4), "positanga": Vector3(-1.0, 0, -4.6)}
	for id in pos: _por(id, pos[id] + Vector3(0, 0, -2.6), pos[id], 1.05)
	_cam.fov = 58; _plano(_o, Vector3(-4.4, 2.3, -7.6), Vector3(.2, 1.7, -.4), Vector3(-3.5, 1.9, -6.6), Vector3(.1, 1.7, -.4), 3.6); _som("porta", 0, .7); await _esp(2.4); for id in pos: _anda[id] = 0.0
	await _voz("l1")
	# 2. O CEO lê a etiqueta
	_cam.fov = 44; _plano(_o, Vector3(1.9, 1.75, -4.6), Vector3(-.1, 1.55, -2.7), Vector3(1.6, 1.7, -4.4), Vector3(-.1, 1.58, -2.7), 4.5); _g.ceo.rotation.y = PI * .85; await _voz("l2")
	# 3. O China se apoia no botão
	_g.china.look_at_from_position(_o + Vector3(1.42, 0, -2.14), _o + Vector3(1.2, 0, -5), Vector3.UP, true); _cam.fov = 46; _plano(_o, Vector3(.55, 1.75, -4.5), Vector3(1.25, 1.25, -2.0), Vector3(.60, 1.55, -3.6), Vector3(1.22, 1.12, -1.95), 3.6)
	create_tween().tween_property(self, "_apoia", 1.0, .9).set_delay(1.0).set_trans(Tween.TRANS_SINE); await _voz("l3", 2.4); _som("seco", 8, 1.6); await _esp(.25); _som("carga", 4, .5); t.alerta = not _pulou; if not _pulou: create_tween().tween_method(t.agitar, 0.0, 1.0, 1.5); _treme = .4; await _esp(.7)
	# 4. Todo mundo olha para ele
	for id in ["talao", "ceo", "liro", "apu", "positanga"]: var d: Vector3 = _g.china.global_position - _g[id].global_position; _g[id].rotation.y = atan2(d.x, d.z)
	_cam.fov = 42; _plano(_o, Vector3(-2.2, 1.62, -1.9), Vector3(-2.4, 1.6, -3.8), Vector3(-2.25, 1.62, -2.2), Vector3(-2.4, 1.6, -3.8), 2.4); await _voz("l4")
	_plano(_o, Vector3(.9, 1.6, -4.0), Vector3(1.42, 1.42, -2.1), Vector3(1.0, 1.6, -3.7), Vector3(1.42, 1.45, -2.1), 4.0); _g.china.rotation.y = PI * 1.15; create_tween().tween_property(self, "_apoia", 0.0, .5); await _voz("l5")
	# 5. O olho
	_cam.fov = 40; _plano(_o, Vector3(.35, 1.95, -3.0), Vector3(0, 2.0, 0), Vector3(.12, 2.0, -2.0), Vector3(0, 2.02, 0), 4.2); for id in ["ceo", "talao", "china"]: _g[id].visible = false
	_som("gemido2", 2, .5); await _esp(.8); if not _pulou: create_tween().tween_method(t.olhar, 0.0, 1.0, 1.1)
	await _voz("l6", 2.0); _som("coracao", 6); await _esp(.5)
	# 6. O vidro cede
	if _pulou: return
	t.quebrar(); _som("mega", 4, 1.3); _som("explosao", 4, 1.2); _som("gosma", 9, .8); _treme = 1.8; _branco.color = Color(.7, 1, .92); _branco.modulate.a = .7; create_tween().tween_property(_branco, "modulate:a", 0.0, .35)
	nivel._faiscas(_o + Vector3(0, 1.8, -.9), 70, Color(.45, 1, .85), 8.0); _cacos()
	_f = load("res://ferramentas/manequim_facef.gd").novo(); add_child(_f); _f.global_position = _o + Vector3(0, .42, 0); _f.rotation.y = PI; _f.raiva = .3
	for id in pos: _por(id, pos[id] + Vector3(0, 0, -.9), Vector3(pos[id].x * .6, 0, -12))
	for id in pos: _g[id].rotation.y = atan2(-pos[id].x, -pos[id].z)
	_cam.fov = 56; _plano(_o, Vector3(-3.5, .8, -2.7), Vector3(0, 1.7, -.3), Vector3(-3.0, .95, -3.0), Vector3(0, 1.7, -.8), 2.4); await _esp(1.2); create_tween().tween_property(_f, "position", _f.position + Vector3(0, -.42, -1.7), .7); await _esp(.8); _som("passo1", 8, .6); _treme = .5
	# 7. O rosto dele
	_cam.fov = 40; _plano(_o, Vector3(.7, 1.55, -4.0), Vector3(0, 1.85, -1.7), Vector3(.35, 1.7, -3.1), Vector3(0, 1.92, -1.7), 2.6); create_tween().tween_property(_f, "raiva", 1.0, .5); _som("rugido", 10, .75); _treme = 1.3; for id in pos: _g[id].visible = false
	await _esp(1.9)
	# 8. Corre!
	for id in pos: _por(id, Vector3(pos[id].x * .9, 0, pos[id].z * .4 - 1.9), Vector3(pos[id].x * .15, 0, -13), 3.2 + absf(pos[id].x) * .2)
	_cam.fov = 60; _plano(_o, Vector3(3.4, 1.0, -7.4), Vector3(.2, 1.3, -3.2), Vector3(3.0, 1.1, -7.7), Vector3(0, 1.4, -4.2), 2.6); _f.position.z += 1.4; get_tree().create_timer(1.3).timeout.connect(func(): if is_instance_valid(_f): _f.corre = true); await _voz("l7", 1.6)
	if not _pulou: create_tween().tween_property(_branco, "modulate:a", 1.0, .25); _branco.color = Color.BLACK; await _esp(.3)
	if not _ja: _fim()
func _cacos() -> void:
	var m := Tanque.vidro(); m.albedo_color = Color(.7, 1, .95, .45); m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in 70:
		var i := MeshInstance3D.new(); var p := PrismMesh.new(); p.size = Vector3(randf_range(.03, .16), randf_range(.05, .22), .006); p.left_to_right = randf(); i.mesh = p; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i)
		var a := randf_range(-PI, 0.0); var d := Vector3(cos(a), 0, sin(a)); var de := _o + d + Vector3.UP * randf_range(.6, 3.2); var v := d * randf_range(1.5, 5.0) + Vector3.UP * randf_range(-.5, 2.0); var g := Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9)); i.global_position = de; var y := _o.y + .012
		i.create_tween().tween_method(func(s: float): if i.position.y > y or s < .05: i.global_position = de + v * s + Vector3.DOWN * 4.9 * s * s; i.rotation = g * s; if i.global_position.y <= y: i.global_position.y = y; i.rotation = Vector3(PI / 2, g.y, 0), 0.0, 1.8, 1.8)
func _fim() -> void:
	if _ja: return
	_ja = true; nivel.tanque.quebrar(); nivel.tanque.alerta = false
	for r in Rede.remotos.values() + [nivel.jogador]: if is_instance_valid(r): r.visible = true
	super(); nivel.pistas.fim_cena()
