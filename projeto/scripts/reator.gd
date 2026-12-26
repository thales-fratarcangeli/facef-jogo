class_name Reator extends Satelite
## Reator do peito: um só na partida inteira. Quem pega veste a armadura e dispara o raio. Todos assistem.
const FORCA := .75 # parte da vida que resta ao Facef; sozinho nunca mata
const PEITO := Vector3(0, 1.345, .16)
var quem := 1; var _b: Boneco; var _peca: Node3D; var _modo := "olha"; var _s := 0.0; var _monta := -1.0; var _carga := 1.0; var _nome := ""; var _luzp: OmniLight3D; var _sala: Node3D; var _tiro := 0.0; var _r: Node3D; var _base := Vector3.ZERO
static func modelo() -> Node3D:
	## Anel de metal com bobinas de cobre e o núcleo aceso. Virado para +Z.
	var n := Node3D.new(); var f := func(ri: float, re: float, z: float, m: Material) -> void: var i := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = ri; t.outer_radius = re; t.rings = 40; t.ring_segments = 12; i.mesh = t; i.rotation.x = PI / 2; i.position.z = z; i.material_override = m; n.add_child(i)
	var aco := StandardMaterial3D.new(); aco.albedo_color = Color(.62, .63, .66); aco.metallic = 1; aco.roughness = .25; var cobre := StandardMaterial3D.new(); cobre.albedo_color = Color(.72, .34, .14); cobre.metallic = 1; cobre.roughness = .35
	var luz := StandardMaterial3D.new(); luz.albedo_color = Color.BLACK; luz.emission_enabled = true; luz.emission = Color(.45, .80, 1); luz.emission_energy_multiplier = 3.2
	f.call(.043, .058, 0.0, aco); f.call(.026, .034, .004, luz); f.call(.0165, .0205, .008, aco)
	for q in [[.054, .012, -.007, aco], [.012, .010, .006, luz], [.046, .004, -.001, cobre]]: var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = q[0]; c.bottom_radius = q[0]; c.height = q[1]; i.mesh = c; i.rotation.x = PI / 2; i.position.z = q[2]; i.material_override = q[3]; n.add_child(i)
	for k in 10: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.013, .018, .016); i.mesh = b; i.position = Vector3(cos(k * TAU / 10), sin(k * TAU / 10), 0) * .0385 + Vector3(0, 0, .004); i.rotation.z = k * TAU / 10 + PI / 2; i.material_override = cobre; n.add_child(i)
	return n
static func maleta() -> Node3D:
	## Como ele aparece no cenário: numa maleta aberta, aceso e inclinado para quem passa.
	var n := Node3D.new(); var p := StandardMaterial3D.new(); p.albedo_color = Color(.05, .055, .06); p.metallic = .6; p.roughness = .4; var e := StandardMaterial3D.new(); e.albedo_color = Color(.02, .02, .022); e.roughness = 1
	for q in [[Vector3(.46, .10, .32), Vector3(0, .05, 0), 0.0, p], [Vector3(.42, .02, .28), Vector3(0, .101, 0), 0.0, e], [Vector3(.46, .32, .05), Vector3(0, .25, -.20), -.28, p], [Vector3(.42, .28, .01), Vector3(0, .25, -.170), -.28, e]]: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; i.mesh = b; i.position = q[1]; i.rotation.x = q[2]; i.material_override = q[3]; n.add_child(i)
	var r := modelo(); r.scale = Vector3.ONE * 2.1; r.position = Vector3(0, .20, -.02); r.rotation.x = -.45; n.add_child(r); return n
func _palco() -> void:
	var id: String = nivel.id_de(quem); _nome = Elenco.L[id].nome; _r = Rede.remotos.get(quem) if quem != nivel.meu_id() else null
	_sala = Node3D.new(); _sala.position = PALCO; add_child(_sala); var par: Material = nivel.mat("rough_plaster_broken", Color(.40, .41, .44), .9); _bloco(_sala, Vector3(9, .1, 9), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.4, .4, .42), .7)); _bloco(_sala, Vector3(9, 4, .1), Vector3(0, 2, -2.4), par)
	_b = Elenco.corpo(id); _sala.add_child(_b); _peca = modelo(); _sala.add_child(_peca)
	for q in [[Vector3(2.0, 3.0, 2.4), 6.5, Color(1, .88, .74)], [Vector3(-2.4, 2.6, 1.2), 3.5, Color(.55, .72, 1)], [Vector3(-1.2, 3.0, -2.0), 9.0, Color(.6, .8, 1)]]: var s := SpotLight3D.new(); s.position = q[0]; _sala.add_child(s); s.look_at(PALCO + Vector3(0, 1.1, 0)); s.light_energy = q[1]; s.spot_range = 9; s.spot_angle = 36; s.light_color = q[2]; s.shadow_enabled = Jogo.op.qualidade > 0
	_luzp = OmniLight3D.new(); _luzp.light_color = Color(.5, .82, 1); _luzp.omni_range = 3.5; _luzp.light_energy = .6; add_child(_luzp)
func _orbita() -> void: pass
func _no_peito() -> Vector3: return _b.esq.global_transform * _b.esq.get_bone_global_pose(_b.o["peito"]) * Vector3(0, .045, .21 if nivel.id_de(quem) == "liro" and _monta < 0 else .17)
func _poses(dt: float) -> void:
	_b.parado(_t); var s := smoothstep(0, 1, _s)
	if _monta >= 0: _monta += dt * .62; _b.montar_placas(_monta if _monta < 2.2 else 3.0)
	if _b._arm: _b.carregar_reator(_carga)
	match _modo:
		"olha": # segura o reator na frente do rosto e depois encaixa no peito
			_b.r("braco_d", lerpf(-.95, -.70, s), -.10, .02); _b.r("antebraco_d", lerpf(-1.10, -1.75, s), .30 + .25 * s); _b.r("cabeca", lerpf(.24, .40, s), -.10)
			var a: Vector3 = _b.esq.global_transform * (_b.esq.get_bone_global_pose(_b.o["mao_d"]) * Vector3(.012, -.125, .055))
			_peca.global_position = a.lerp(_no_peito(), smoothstep(.55, 1, _s)); _peca.rotation = Vector3(lerpf(-.35, 0, s), sin(_t * 1.4) * .2 * (1 - s), 0)
		"veste": # abre os braços enquanto as placas correm pelo corpo
			_peca.global_position = _no_peito(); _peca.rotation = Vector3.ZERO; _peca.visible = _monta < .12
			for l in [["_e", 1.0], ["_d", -1.0]]: _b.r("braco" + l[0], -.22 * s, 0, .62 * s * l[1]); _b.r("antebraco" + l[0], -.42 * s, 0, .10 * l[1]); _b.r("coxa" + l[0], -.04, 0, .11 * s * l[1])
			_b.r("peito", -.10 * s); _b.r("cabeca", -.16 * s + .06 * sin(_t * 2))
		"voa": # pairando na estrada, palmas para baixo
			_b.global_position = _base + Vector3(sin(_t * 1.7) * .12, sin(_t * 2.6) * .10, 0)
			for l in [["_e", 1.0], ["_d", -1.0]]: _b.r("braco" + l[0], .25, 0, .55 * l[1]); _b.r("antebraco" + l[0], -.35); _b.r("coxa" + l[0], .16 + (.22 if l[1] > 0 else 0.0), 0, .06 * l[1]); _b.r("canela" + l[0], .40); _b.r("pe" + l[0], .55)
			_b.r("coluna", .16 - .10 * _tiro); _b.r("peito", .02 + randf_range(-.012, .012) * _tiro); _b.r("cabeca", -.16)
		"mira": # peito aberto, joelhos firmes
			for l in [["_e", 1.0], ["_d", -1.0]]: _b.r("braco" + l[0], .48 * s, 0, .50 * s * l[1]); _b.r("antebraco" + l[0], -.95 * s, 0, .2 * l[1]); _b.r("coxa" + l[0], -.30 * s, 0, .20 * s * l[1]); _b.r("canela" + l[0], .42 * s)
			_b.esq.position.y = -.05 * s; _b.r("coluna", .10 - .10 * _tiro); _b.r("peito", -.05 - .06 * _tiro + randf_range(-.01, .01) * _tiro); _b.r("cabeca", -.02)
	_luzp.global_position = (_no_peito() if _modo != "olha" else _peca.global_position) + _b.global_basis.z * .22; _luzp.light_energy = .25 + _carga * .28
func _cena() -> void:
	# 1. O reator na mão
	_plano(PALCO, Vector3(.50, 1.58, 1.25), Vector3(-.06, 1.45, .10), Vector3(.30, 1.56, 1.02), Vector3(-.06, 1.47, .10), 3.0); _cam.fov = 44; _som("carga", -8, 1.6); await _esp(.5); await _voz("r_" + nivel.id_de(quem), 1.5)
	# 2. Encaixa no peito
	_plano(PALCO, Vector3(-.40, 1.40, .95), PEITO, Vector3(-.22, 1.38, .72), PEITO, 1.2); create_tween().tween_property(self, "_s", 1.0, .75).set_ease(Tween.EASE_IN); await _esp(.75); _som("ferrolho", 6, .7); _som("carne", -6, .5); _treme = .5; _carga = 2.6; create_tween().tween_property(self, "_carga", 1.0, .8); _branco.modulate.a = .35; create_tween().tween_property(_branco, "modulate:a", 0.0, .4); await _esp(.5)
	# 3. A armadura se espalha
	_modo = "veste"; _s = 0; create_tween().tween_property(self, "_s", 1.0, .9); _b.armadura(false); _monta = .06; _som("armadura", 5)
	_plano(PALCO, Vector3(.55, 1.45, 1.15), Vector3(0, 1.32, 0), Vector3(1.05, 1.15, 2.05), Vector3(0, 1.05, 0), 1.9); await _esp(1.6)
	_plano(PALCO, Vector3(-1.15, .35, 1.75), Vector3(0, .75, 0), Vector3(-.85, .95, 1.95), Vector3(0, 1.10, 0), 1.3); await _esp(1.15)
	_monta = maxf(_monta, 1.9); _plano(PALCO, Vector3(.16, 1.66, .80), Vector3(0, 1.67, 0), Vector3(.08, 1.67, .60), Vector3(0, 1.675, 0), 1.3); _carga = .1; await _esp(.55); _carga = 2.2; create_tween().tween_property(self, "_carga", 1.0, .5); _som("ferrolho", 2, 1.5); await _esp(.75)
	# 4. Firma o pé e carrega
	_monta = 3.0; _modo = "mira"; _s = 0; create_tween().tween_property(self, "_s", 1.0, .6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _plano(PALCO, Vector3(.9, .55, 2.5), Vector3(0, 1.1, 0), Vector3(.45, .85, 1.9), Vector3(0, 1.22, 0), 1.35); _som("carga", 5, .8); create_tween().tween_property(self, "_carga", 3.6, 1.2); await _esp(1.3)
	# 5. O raio
	var f = nivel.facef
	if is_instance_valid(f): await _raio(f)
	_fim()
func _raio(f) -> void:
	## No lugar de verdade: ele de um lado, o Facef do outro.
	if nivel.onibus: await _raio_voando(f); return
	f._laser.apagar(); var c: Vector3 = f.centro(); var p := _lado_livre(f, c, false) * Vector3(1, 0, 1); var dir := p.normalized(); var livre := p.length(); var lado := dir.cross(Vector3.UP); var chao: float = nivel.altura(c + dir * livre * .5); var vao := []
	for q in [1.0, -1.0]: var o := c + dir * livre * .9 + Vector3.UP * .3; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + lado * q * 1.3, 17)); vao.append(o.distance_to(h.position) if h else 1.3)
	if vao[1] > vao[0]: lado = -lado
	var af := clampf(maxf(vao[0], vao[1]) - .30, .15, .95) # a câmera vai para o lado mais aberto, para ele não tapar o raio
	var pe := c + dir * maxf(livre * .55, 1.1) - lado * .12; pe.y = chao + .02
	_sala.remove_child(_b); add_child(_b); _b.global_position = pe; _b.rotation.y = atan2(-dir.x, -dir.z); _sala.visible = false; if is_instance_valid(_r): _r.visible = false
	f.global_rotation = Vector3(0, atan2(dir.x, dir.z), 0) if f.modo == f.M.CHAO else f.global_rotation; _poses(0)
	var cont := OmniLight3D.new(); cont.light_color = Color(1, .82, .62); cont.omni_range = 4.5; cont.light_energy = 1.6; add_child(cont); cont.global_position = pe + dir * 1.3 + lado * .7 + Vector3.UP * 2.1
	_cam.fov = 62; _plano(c, dir * livre + lado * af + Vector3(0, .80, 0), dir * livre * .2 + Vector3(0, .05, 0), dir * livre * .94 + lado * af + Vector3(0, .72, 0), dir * livre * .2, 1.7); await _esp(.30)
	var fx := _feixe(.085, Color(.35, .85, 2.0)); var lz := OmniLight3D.new(); lz.light_color = Color(.55, .85, 1); lz.omni_range = 11; lz.light_energy = 8; add_child(lz); _tiro = 1.0; _som("raio_peito", 11); _treme = 1.2; _branco.modulate.a = .7; create_tween().tween_property(_branco, "modulate:a", 0.0, .3); var u := 0.0; var prox := 0.0; var cortou := false
	while u < 2.0 and not _pulou:
		await get_tree().process_frame
		if get_tree().paused: continue
		if not is_instance_valid(f): break
		var dt := get_process_delta_time(); u += dt; prox -= dt; _carga = 3.0 + sin(u * 60); var a := _no_peito(); var b: Vector3 = f.centro(); _ligar(fx, a, a.lerp(b, minf(u / .10, 1)), 1 + sin(u * 75) * .22); lz.global_position = b + dir * .5; lz.light_energy = 6 + sin(u * 50) * 2; _treme = maxf(_treme, .7)
		f._tempo += dt; f._impacto = f.global_basis.inverse() * -dir * .45; f._animar(dt, 0)
		if prox <= 0: prox = .07; nivel._faiscas(b + dir * .2, 14, Color(.5, .85, 1), 7.0); f.pedacos.ao_acaso(1)
		if u > .95 and not cortou: # corta para perto do Facef
			cortou = true; _cam.fov = 50; _plano(c, dir * minf(1.9, livre * .5) - lado * .55 + Vector3(0, .25, 0), Vector3(0, .15, 0), dir * minf(1.6, livre * .45) - lado * .50 + Vector3(0, .20, 0), Vector3(0, .1, 0), 1.2); f.falar("grito", 9, .7)
	_tiro = 0; _carga = 1.0; fx.queue_free(); _treme = 2.0; _som("explosao", 9, .7); _branco.modulate.a = 1.0; create_tween().tween_property(_branco, "modulate:a", 0.0, .7); lz.light_energy = 14; create_tween().tween_property(lz, "light_energy", 2.2, 1.2)
	if is_instance_valid(f):
		c = f.centro(); Ruina.bola(self, c, 1.1, 1.1); nivel._fogo(c, .8, 24, 1.6, Color(.14, .14, .15, .7), false)
		if not f.fantoche: f.dano_puro(f.vida * FORCA)
		f.pedacos.ao_acaso(10); _cam.fov = 60; _plano(c, dir * minf(2.6, livre * .8) + Vector3(0, .25, 0), Vector3.ZERO, dir * minf(2.1, livre * .7) + Vector3(0, .20, 0), Vector3.ZERO, 1.6); await _esp(.7)
		if is_instance_valid(f) and f.estado != f.E.MORTO: f.falar("rugido", 7, .85); _fala.text = "O RAIO ARRANCOU 75% DA VIDA DELE"
		await _esp(1.3)
func _raio_voando(f) -> void:
	## No ônibus e nas motos: ele decola, encara o Facef de frente e dispara.
	f._laser.apagar(); if f.estado != f.E.MORTO: f._mudar(f.E.CACAR)
	var gig: bool = f is Gigante; var c: Vector3 = f.centro(); _base = Vector3(Onibus.B.x + .5, 5.0 if gig else 2.3, Onibus.B.z + (3.5 if gig else -1.0)); var d := (c - _base) * Vector3(1, 0, 1); var dist := d.length(); d = d.normalized(); var lado := d.cross(Vector3.UP)
	_sala.remove_child(_b); add_child(_b); _b.rotation.y = atan2(d.x, d.z); _sala.visible = false; if is_instance_valid(_r): _r.visible = false
	_modo = "voa"; _poses(0); var luz := OmniLight3D.new(); luz.light_color = Color(1, .85, .68); luz.omni_range = 7; luz.light_energy = 3.0; add_child(luz); luz.global_position = _base - d * 1.6 + lado * 1.4 + Vector3.UP * 2.6
	for l in ["pe_e", "pe_d"]: var m := BoneAttachment3D.new(); m.bone_name = l; _b.esq.add_child(m); var j := _feixe(.035, Color(.4, .8, 1.6)); remove_child(j); m.add_child(j); j.position = Vector3(0, -.28, .02); j.scale = Vector3(1, .42, 1)
	var g := 2.6 if gig else 1.5; _cam.fov = 60; _plano(_base, -d * 3.4 + lado * 1.5 + Vector3(0, 1.9, 0), d * dist * .4 + Vector3(0, 1.2, 0), -d * 2.7 + lado * 1.7 + Vector3(0, 1.7, 0), d * dist * .4 + Vector3(0, 1.3, 0), 2.0); _som("arremesso", 4, .6); _som("foguete", -4, 1.2); await _esp(.75)
	var fx := _feixe(.10 * g, Color(.35, .85, 2.0)); var lz := OmniLight3D.new(); lz.light_color = Color(.55, .85, 1); lz.omni_range = 11 * g; add_child(lz); _tiro = 1.0; _som("raio_peito", 11); _treme = 1.2; _branco.modulate.a = .6; create_tween().tween_property(_branco, "modulate:a", 0.0, .3); var u := 0.0; var prox := 0.0; var cortou := false
	while u < 2.2 and not _pulou:
		await get_tree().process_frame
		if get_tree().paused: continue
		if not is_instance_valid(f): break
		var dt := get_process_delta_time(); u += dt; prox -= dt; _carga = 3.0 + sin(u * 60); var a := _no_peito(); var b: Vector3 = f.centro(); _ligar(fx, a, a.lerp(b, minf(u / .12, 1)), 1 + sin(u * 75) * .22); lz.global_position = b - d * 1.4 * g; lz.light_energy = 7 + sin(u * 50) * 2; _treme = maxf(_treme, .7); f._tempo += dt; f._animar(dt, 1.0)
		if prox <= 0: prox = .07; nivel._faiscas(b - d * .3 * g, 16, Color(.5, .85, 1), 9.0); f.pedacos.ao_acaso(1)
		if u > 1.1 and not cortou: cortou = true; _cam.fov = 54; _plano(c, -d * 3.4 * g + lado * 1.6 * g + Vector3(0, .5 * g, 0), Vector3.ZERO, -d * 2.9 * g + lado * 1.5 * g + Vector3(0, .4 * g, 0), Vector3(0, .1, 0), 1.3); f.falar("grito", 11, .5)
	_tiro = 0; _carga = 1.0; fx.queue_free(); _treme = 2.0; _som("explosao", 9, .6); _branco.modulate.a = 1.0; create_tween().tween_property(_branco, "modulate:a", 0.0, .7); create_tween().tween_property(lz, "light_energy", 2.0, 1.2)
	if is_instance_valid(f):
		Ruina.bola(self, f.centro(), 1.3 * g, 1.3); if not f.fantoche: f.dano_puro(f.vida * FORCA)
		f.pedacos.ao_acaso(10); await _esp(.7); if is_instance_valid(f) and f.estado != f.E.MORTO: f.falar("rugido", 10, .55); _fala.text = "O RAIO ARRANCOU 75% DA VIDA DELE"
		await _esp(1.3)
func _fim() -> void:
	if is_instance_valid(_r): _r.visible = true
	var f = nivel.facef; if nivel.onibus and is_instance_valid(f) and "_prox" in f: f._prox = 3.0 # um respiro antes do próximo ataque
	nivel.vestir(quem); super()
