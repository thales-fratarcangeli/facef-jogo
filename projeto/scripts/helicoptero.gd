class_name Helicoptero extends Satelite
## Especial do Liro: chama no rádio, o helicóptero chega voando e os caras na porta descarregam as bazucas. Todos assistem.
const FORCA := .35 # parte da vida que resta ao Facef; sozinho nunca mata
var _heli: Node3D; var _liro: Boneco; var _tropa := []; var _helices := []; var _radio := 0.0; var _coice := 0.0; var _ronco: AudioStreamPlayer; var _base := Transform3D(); var _nuvens := []; var _lua: Node3D
func _palco() -> void:
	var n := Node3D.new(); n.position = PALCO; add_child(n); var par: Material = nivel.mat("rough_plaster_broken", Color(.42, .42, .40), .9); _bloco(n, Vector3(9, .1, 9), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.4, .4, .42), .7)); _bloco(n, Vector3(9, 4, .1), Vector3(0, 2, -2.2), par)
	_liro = Elenco.corpo("liro"); n.add_child(_liro)
	var s := SpotLight3D.new(); s.position = Vector3(1.6, 3.0, 2.6); n.add_child(s); s.look_at(PALCO + Vector3(0, 1.3, 0)); s.light_energy = 20; s.spot_range = 9; s.spot_angle = 32; s.light_color = Color(1, .86, .68); s.shadow_enabled = Jogo.op.qualidade > 0
	var c := OmniLight3D.new(); c.position = Vector3(-1.6, 2.2, -1.2); c.light_color = Color(.4, .6, 1); c.light_energy = 2.5; c.omni_range = 4; n.add_child(c)
	var m := BoneAttachment3D.new(); m.bone_name = "antebraco_d"; _liro.esq.add_child(m); var rd := Node3D.new(); rd.position = Vector3(0, -.31, .05); m.add_child(rd); var pr := _m(Color(.045, .05, .04), .6); _bloco(rd, Vector3(.062, .17, .038), Vector3.ZERO, pr); _cil(rd, .006, .004, .20, Vector3(.02, -.18, 0), pr); _bloco(rd, Vector3(.012, .012, .006), Vector3(-.016, .06, .021), _luzm(Color(1, .1, .05), 5))
func _aeronave(esc: Material, ferro: Material) -> void:
	## Black Hawk de verdade (modelo de manilov.ap, CC-BY). Frente em -Z, piso da cabine em y = 0, rotor em x = z = 0.
	var n: Node3D = load("res://assets/modelos/uh60/uh60.glb").instantiate(); _heli.add_child(n); var b := Basis(Vector3.UP, -1.2286) * 1.5; n.transform = Transform3D(b, -(b * Vector3(-1.56, .77, -.69))); var inv := _heli.global_transform.affine_inverse()
	var eixo := Node3D.new(); _heli.add_child(eixo); var cauda := Node3D.new(); cauda.rotation.z = PI / 2; _heli.add_child(cauda); cauda.position = n.transform * Vector3(7.75, 3.66, 2.57); var gc := Node3D.new(); cauda.add_child(gc)
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var via := str(n.get_path_to(m)); var mt := m.mesh.surface_get_material(0) as BaseMaterial3D
		if "fuzelag" in via or "kabina" in via or "Ellipse" in via:
			var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/lataria.gdshader"); sm.set_shader_parameter("lugar", inv * m.global_transform); sm.set_shader_parameter("sujo", load("res://assets/texturas/rusty_painted_metal_diff.jpg"))
			if mt: sm.set_shader_parameter("cor", mt.albedo_color); sm.set_shader_parameter("tem_tinta", mt.albedo_texture != null); if mt.albedo_texture: sm.set_shader_parameter("tinta", load("res://assets/modelos/uh60/pintura.jpg") if "uh60_0" in mt.albedo_texture.resource_path else mt.albedo_texture)
			if mt and mt.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: # vidros: só perdem os da porta
				var vd := ShaderMaterial.new(); vd.shader = load("res://shaders/vidro_heli.gdshader"); vd.set_shader_parameter("lugar", inv * m.global_transform); m.material_override = vd
			else:
				m.material_override = sm; var fo: MeshInstance3D = m.duplicate(); m.get_parent().add_child(fo); var sf: ShaderMaterial = sm.duplicate(); sf.set_shader_parameter("folha", true); fo.material_override = sf; fo.global_position += _heli.global_basis * Vector3(.10, 0, 2.52) # a folha corrida para trás
		elif "Cylinder08" in via or "Cylinder57" in via or "Cylinder58" in via or "Cylinder59" in via or "Cylinder11" in via or "Cylinder04" in via: m.reparent(eixo); m.material_override = esc if not ("Cylinder11" in via or "Cylinder04" in via) else ferro
		elif "rul_vint" in via: m.reparent(gc); m.material_override = esc
	_helices.append([eixo, 31.0]); _helices.append([gc, 55.0])
	var bo := StandardMaterial3D.new(); bo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bo.albedo_color = Color(.10, .11, .12, .22); bo.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cil(_heli, 12.4, 12.4, .01, Vector3(0, 4.4, 0), bo).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _cil(cauda, 2.0, 2.0, .01, Vector3.ZERO, bo).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _orbita() -> void: # o céu e o helicóptero
	_heli = Node3D.new(); add_child(_heli); _heli.global_position = ORBITA; var lata := _m(Color(.085, .105, .060), .55, .35); var esc := _m(Color(.025, .028, .026), .6, .3); var vidro := _m(Color(.02, .035, .045), .06, .8); var ferro := _m(Color(.16, .16, .15), .4, .8)
	_aeronave(esc, ferro)
	# Piso, anteparas, bancos e caixas da cabine
	var piso: Material = nivel.mat("blue_metal_plate", Color(.16, .17, .16), .7); _bloco(_heli, Vector3(3.0, .06, 3.7), Vector3(0, .03, .15), piso); for z in [-1.65, 2.0]: _bloco(_heli, Vector3(2.8, 1.95, .05), Vector3(0, 1.0, z), nivel.mat("fabric_leather_02", Color(.13, .15, .11), .9))
	for z in [-.75, .25, 1.25]: _bloco(_heli, Vector3(.45, .05, .80), Vector3(-1.05, .48, z), nivel.mat("fabric_leather_02", Color(.20, .19, .13), .9)); _bloco(_heli, Vector3(.04, .62, .80), Vector3(-1.28, .86, z), nivel.mat("fabric_leather_02", Color(.20, .19, .13), .9)); for s in [-.36, .36]: _cil(_heli, .014, .014, .46, Vector3(-.86, .25, z + s), ferro)
	for z in [-1.05, 1.36]: _cil(_heli, .018, .018, 1.9, Vector3(1.36, 1.0, z), ferro)
	var cx: Node3D = load("res://assets/modelos/ammo_box/ammo_box.gltf").instantiate(); cx.position = Vector3(-.35, .06, 1.35); cx.rotation.y = .4; _heli.add_child(cx)
	for q in [[Vector3(1.9, -.13, -2.83), Color(.1, 1, .3)], [Vector3(-1.9, -.13, -2.83), Color(1, .1, .05)], [Vector3(0, 3.36, 2.2), Color(1, .95, .9)]]: _bloco(_heli, Vector3.ONE * .09, q[0], _luzm(q[1], 9))
	var li := OmniLight3D.new(); li.position = Vector3(.2, 1.75, .2); li.light_color = Color(1, .30, .20); li.light_energy = 5.0; li.omni_range = 3.2; li.shadow_enabled = true; _heli.add_child(li); var lf := OmniLight3D.new(); lf.position = Vector3(5, 3, -2.5); lf.light_color = Color(.70, .80, 1); lf.light_energy = 8; lf.omni_range = 13; _heli.add_child(lf)
	var fa := SpotLight3D.new(); fa.name = "Farol"; fa.position = Vector3(.6, -.3, -1.6); fa.rotation = Vector3(-.9, -PI / 2, 0); fa.light_color = Color(.92, .96, 1); fa.light_energy = 30; fa.spot_range = 45; fa.spot_angle = 16; _heli.add_child(fa)
	# Os caras: ajoelhado na frente e em pé atrás, cada um com sua bazuca
	for k in 2:
		var b: Boneco = Elenco.corpo("liro"); _heli.add_child(b); b.position = Vector3(.92, .05 if k else -.38, -.52 + k * 1.30); b.rotation.y = PI / 2; var bz := Node3D.new(); _heli.add_child(bz); bz.position = b.position + Vector3(.28, 1.50, .20); bz.rotation.z = -.16; var tubo := _m(Color(.10, .12, .065), .5, .4)
		_cil(bz, .062, .062, 1.35, Vector3.ZERO, tubo, Vector3(0, 0, -PI / 2)); _cil(bz, .062, .10, .16, Vector3(-.74, 0, 0), tubo, Vector3(0, 0, PI / 2)); _cil(bz, .085, .02, .24, Vector3(.80, 0, 0), _m(Color(.16, .19, .08), .5), Vector3(0, 0, -PI / 2)).name = "Ogiva"; _bloco(bz, Vector3(.05, .16, .04), Vector3(.12, -.13, 0), esc); _bloco(bz, Vector3(.05, .14, .04), Vector3(.42, -.12, 0), esc); _bloco(bz, Vector3(.12, .08, .03), Vector3(.10, .10, -.05), esc)
		_tropa.append({"b": b, "bz": bz, "x": bz.position.x})
	_lua = MeshInstance3D.new(); var e := SphereMesh.new(); e.radius = 60; e.height = 120; _lua.mesh = e; _lua.material_override = _luzm(Color(.62, .68, .80), .15); (_lua.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; (_lua.material_override as StandardMaterial3D).albedo_color = Color(.55, .60, .70); add_child(_lua); _lua.global_position = ORBITA + Vector3(-60, 95, -620)
	var nm := StandardMaterial3D.new(); nm.albedo_texture = load("res://assets/gerados/fumaca.png"); nm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; nm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; nm.albedo_color = Color(.20, .25, .36, .55); nm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	for k in 26: var i := MeshInstance3D.new(); var qd := QuadMesh.new(); qd.size = Vector2(1, .5) * randf_range(60, 150); i.mesh = qd; i.material_override = nm; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); i.global_position = ORBITA + Vector3(randf_range(-260, 260), randf_range(-75, -28), randf_range(-330, -60)); _nuvens.append(i)
	_luar = DirectionalLight3D.new(); _luar.rotation = Vector3(-.45, .35, 0); _luar.light_color = Color(.62, .74, 1); _luar.light_energy = 2.6; _luar.visible = false; add_child(_luar)
	_ronco = AudioStreamPlayer.new(); _ronco.stream = Jogo.laco("helicoptero"); _ronco.volume_db = -60; add_child(_ronco)
func _poses(dt: float) -> void:
	for h in _helices: h[0].rotate_y(dt * h[1])
	_radio = move_toward(_radio, 1.0, dt * 2.6); var s := smoothstep(0, 1, _radio); _liro.parado(_t); _liro.r("cabeca", .06, -.16 * s, .06 * s); _liro.r("braco_d", -.62 * s, 0, -.16 * s); _liro.r("antebraco_d", -.22 - 2.05 * s, .55 * s, 0)
	_coice = move_toward(_coice, 0, dt * 3.5); _heli.global_transform = _base; _heli.translate_object_local(Vector3(sin(_t * 1.1) * .10, sin(_t * 1.7) * .14, 0)); _heli.rotate_object_local(Vector3.FORWARD, sin(_t * 1.3) * .025)
	for k in 2:
		var b: Boneco = _tropa[k].b; b.parado(_t); b.r("coluna", .10 - .10 * _coice); b.r("cabeca", .14, 0, 0); b.r("braco_d", -1.25, 0, -.28); b.r("antebraco_d", -1.25, .2, 0); b.r("braco_e", -1.35, 0, -.42); b.r("antebraco_e", -.62, -.5, 0); _tropa[k].bz.position.x = _tropa[k].x - .16 * _coice
		if k == 0: b.r("coxa_d", .12); b.r("canela_d", 1.50); b.r("coxa_e", -1.45); b.r("canela_e", 1.50); b.r("pe_d", .6)
	for n in _nuvens: n.position.x -= dt * 26
func _boca(k: int) -> Vector3: return _tropa[k].bz.global_transform * Vector3(.95, 0, 0)
func _foguete(k: int, ate: Vector3, r: float, dur := .55) -> void:
	## Sai do tubo com clarão e rastro; ao chegar, explode.
	if _pulou: return
	var de := _boca(k); _coice = 1.0; _treme = maxf(_treme, .5); _som("foguete", 5, randf_range(.9, 1.1)); var og: Node3D = _tropa[k].bz.get_node("Ogiva"); og.visible = false; get_tree().create_timer(.4).timeout.connect(func(): if is_instance_valid(og): og.visible = true)
	Ruina.bola(self, de, .55, .35); Ruina.bola(self, _tropa[k].bz.global_transform * Vector3(-1.0, 0, 0), .7, .45)
	var n := Node3D.new(); add_child(n); n.global_position = de; n.look_at(ate, Vector3.UP if absf((ate - de).normalized().y) < .97 else Vector3.RIGHT); _cil(n, .07, .07, .55, Vector3.ZERO, _m(Color(.14, .16, .08), .5), Vector3(-PI / 2, 0, 0)); _bloco(n, Vector3(.13, .13, .30), Vector3(0, 0, .42), _luzm(Color(1, .62, .22), 14)); var l := OmniLight3D.new(); l.light_color = Color(1, .6, .25); l.light_energy = 7; l.omni_range = 9; n.add_child(l); l.position.z = .6
	var f := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2(.9, .9); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/gerados/fumaca.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; q.material = m; f.mesh = q; f.local_coords = false; f.amount = 70; f.lifetime = 1.3; f.spread = 180; f.gravity = Vector3(0, .3, 0); f.initial_velocity_max = .5; f.scale_amount_min = .5; f.scale_amount_max = 1.3; f.angle_max = 360; var g := Gradient.new(); g.set_color(0, Color(1.6, .85, .4, .8)); g.set_color(1, Color(.2, .2, .2, 0)); g.add_point(.12, Color(.55, .52, .50, .55)); f.color_ramp = g; n.add_child(f)
	var t := n.create_tween(); t.tween_property(n, "global_position", ate, dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(func():
		for c in n.get_children(): if c != f: c.visible = false
		f.emitting = false
		if r > 0: Ruina.bola(self, ate, r, randf_range(1.0, 1.5)); Ruina.onda(self, ate, r * 2.2); Ruina.destrocos(self, ate, 9, Vector3(1.5, .6, 1.5), 7.0, nivel.mat("cracked_concrete_wall", Color(.45, .42, .38), .9), nivel.altura(ate)); _treme = maxf(_treme, 1.5); _som("explosao", 6, randf_range(.6, .9)))
	t.tween_interval(1.4); t.tween_callback(n.queue_free)
func _por(p: Vector3, frente: Vector3, incl := 0.0) -> Transform3D: return Transform3D(Basis.looking_at(frente, Vector3.UP).rotated(frente.normalized(), incl), p)
var _tv: Tween; var _luar: DirectionalLight3D
func _voar(de: Transform3D, ate: Transform3D, s: float) -> void:
	if _tv: _tv.kill()
	_base = de; _tv = create_tween(); _tv.tween_method(func(u: float): _base = de.interpolate_with(ate, u), 0.0, 1.0, s)
func _cena() -> void:
	_base = _por(ORBITA, Vector3.RIGHT)
	# 1. No rádio
	_plano(PALCO, Vector3(.75, 1.50, 1.75), Vector3(0, 1.45, 0), Vector3(.45, 1.55, 1.25), Vector3(0, 1.52, 0), 4.2); _som("lanterna", 4, .8); await _esp(.4); await _voz("h01"); _som("lanterna", 4, .7)
	# 2. O helicóptero chega voando
	_limpar_ceu(Color(.018, .028, .058), .9); _luar.visible = true; _ronco.play(); create_tween().tween_property(_ronco, "volume_db", 2.0, 1.2)
	_voar(_por(ORBITA + Vector3(-42, 5, -24), Vector3(1, -.05, .28), .05), _por(ORBITA + Vector3(5, -.8, -7.5), Vector3(1, -.08, .22), .10), 2.7); _cam.fov = 40; _plano(ORBITA, Vector3(0, -3.5, 9), Vector3(-26, 3, -20), Vector3(2, -2.0, 7), Vector3(3.5, .6, -8), 2.7); await _esp(2.6)
	# 3. Os caras na porta
	_tv.kill(); _base = _por(ORBITA, Vector3(0, -.06, -1)); _cam.fov = 46; _plano(ORBITA, Vector3(4.6, 1.5, -2.7), Vector3(.4, 1.0, .1), Vector3(3.9, 1.35, -2.0), Vector3(.4, 1.05, .1), 2.2); _fala.text = "SOLDADO:  " + Falas.dados()["h02"][2]; Falas.tocar("h02", self, 7); await _esp(1.75)
	_foguete(0, ORBITA + Vector3(60, -22, -14), 0, .6); await _esp(.28); _foguete(1, ORBITA + Vector3(60, -22, 10), 0, .6); await _esp(.55); _fala.text = ""; _devolver_ceu(); _luar.visible = false; _lua.visible = false; for n in _nuvens: n.visible = false
	await _fora(func(o: Vector3):
		_base = _por(o + Vector3(-15, 13, 9), Vector3(1, -.05, -.9), .1); _voar(_base, _por(o + Vector3(-11, 13, 6), Vector3(1, -.05, -.9), .1), 5.0)
		for q in [Vector3(-4, 5, 0), Vector3(5, 3, 0)]: _foguete(0, o + q, 3.5, .5); await _esp(.18)
		await _esp(.32))
	# 4. Explode tudo
	var f = nivel.facef; var gig: bool = f is Gigante; var tem := is_instance_valid(f); var chao: Vector3 = nivel.no_chao(nivel.jogador.global_position, 0); if tem: chao = Vector3(f.global_position.x, f.global_position.y, f.global_position.z)
	_treme = 2.2; _branco.modulate.a = 1.0; create_tween().tween_property(_branco, "modulate:a", 0.0, .5); _som("mega", 10); nivel.destruir()
	if tem and not f.fantoche: f.dano_puro(f.vida * FORCA)
	if tem: f.pedacos.ao_acaso(7)
	if not Rede.cliente(): nivel.limpar_minis()
	var lado := Vector3(-1, 0, 0) if gig else Vector3(0, 0, -1); var alto := 15.0 if gig else 11.0; var hp := chao + lado * (15.0 if gig else 13.0) + Vector3.UP * alto; var fr := Vector3(0, 0, 1) if gig else Vector3(-1, 0, 0)
	fr = Vector3.UP.cross(-lado) # frente do helicóptero: a porta (+X local) fica virada para o alvo
	_voar(_por(hp - fr * 5, fr, .22), _por(hp + fr * 3, fr, .22), 4.2); _cam.fov = 58
	if gig: _plano(chao, Vector3(15, 9, -15), Vector3(-5, 8, 0), Vector3(18, 12, -17), Vector3(-4, 8, 0), 4.0)
	else: _plano(chao, Vector3(9, 7, 15), Vector3(0, 5, -4), Vector3(12, 10, 19), Vector3(0, 4.5, -4), 4.0)
	var cl := OmniLight3D.new(); cl.light_color = Color(1, .55, .22); cl.omni_range = 45; cl.light_energy = 26; add_child(cl); cl.global_position = chao + Vector3.UP * 7; create_tween().tween_property(cl, "light_energy", 9.0, 3.6)
	Ruina.bola(self, chao + Vector3.UP * 1.5, 6.5, 1.7); Ruina.onda(self, chao + Vector3.UP * .5, 18.0); Ruina.destrocos(self, chao, 40, Vector3(6, 2, 5), 8.0, nivel.mat("cracked_concrete_wall", Color(.45, .42, .38), .9), chao.y); await _esp(.35)
	for k in 9: # metade no Facef, metade em volta
		var a := chao + Vector3.UP * (randf_range(2, 7) if gig else 1.0) if k % 2 == 0 else chao + Vector3(randf_range(-1, 1) * 9, .4, randf_range(-.6, 1) * 7); if gig and k % 2: a = chao + Vector3(randf_range(-5, 5), .3, randf_range(-3, 12))
		_foguete(k % 2, a, randf_range(2.8, 4.6), .5); await _esp(.30)
	await _esp(1.1); create_tween().tween_property(_ronco, "volume_db", -30.0, 1.6)
	# 5. O que sobrou dele
	if tem and is_instance_valid(f):
		var c: Vector3 = f.centro(); var p := _lado_livre(f, c, gig); _cam.fov = 60; _plano(c, p * .95, Vector3(0, .1, 0), p * .8, Vector3(0, .25, 0), 1.5); _treme = .3
		if f.estado != f.E.MORTO: f.falar("rugido", 8, .6 if gig else .85)
		await _esp(1.4)
	_fim()
