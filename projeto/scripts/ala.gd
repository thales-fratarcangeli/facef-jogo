class_name Ala
## Móveis e luzes da ala sul: refeitório, pátio, teatro, corredor, ginásio, garagem, caldeira e biblioteca central.
static func _bloco(n, r: Node3D, t: Vector3, p: Vector3, m: Material, giro := 0.0) -> void: var i: MeshInstance3D = n._caixa(t, p, m); n.remove_child(i); i.rotation.y = giro; r.add_child(i)
static func _solido(n, t: Vector3, p: Vector3) -> void: var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var f := BoxShape3D.new(); f.size = t; c.shape = f; b.add_child(c); b.position = p; n.add_child(b)
static func _cil(n, raio: float, alt: float, p: Vector3, m: Material, solido := true, giro := Vector3.ZERO, topo := -1.0) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = raio; c.top_radius = raio if topo < 0 else topo; c.height = alt; c.radial_segments = 28; i.mesh = c; i.material_override = m; i.position = p; i.rotation = giro; n.add_child(i)
	if solido: var b := StaticBody3D.new(); var s := CollisionShape3D.new(); var f := CylinderShape3D.new(); f.radius = raio; f.height = alt; s.shape = f; b.add_child(s); i.add_child(b)
	return i
static func _grupo(n, p: Vector3) -> Node3D: var r := Node3D.new(); n.add_child(r); r.position = p; return r
# No Baixo não há luz rebatida: compensa com mais claridade.
static func _clarao(n, p: Vector3, cor: Color, e: float, alc: float) -> void:
	var o := OmniLight3D.new(); o.light_color = cor; o.light_energy = e * (2.4 if Jogo.op.qualidade == 0 else 1.0); o.omni_range = alc * (1.15 if Jogo.op.qualidade == 0 else 1.0); o.omni_attenuation = 1.1; o.light_volumetric_fog_energy = .08; o.distance_fade_enabled = true; o.distance_fade_begin = 30; o.distance_fade_length = 8; o.position = p; n.add_child(o)
static func mobiliar(n) -> void:
	var p := func(cx: int, cz: int, dx := 0.0, dz := 0.0, y := 0.0) -> Vector3: return Vector3(n._cx(cx) + dx, y, n._cz(cz) + dz)
	_refeitorio(n, p); _patio(n, p); _teatro(n, p); _corredor(n, p); _ginasio(n, p); _garagem(n, p); _caldeira(n, p); _biblioteca(n, p)
	n.placa("REFEITÓRIO", Vector3(n._cx(1), 2.32, n._pz[10] - .01), 180); for x in [14, 16]: n.placa("PÁTIO", Vector3(n._cx(x), 2.32, n._pz[10] - .01), 180)
	for d in [["sangue2", p.call(5, 16), Vector3.UP, 2.4], ["sangue1", p.call(15, 14, .5), Vector3.UP, 2.0], ["sangue2", p.call(26, 13, 0, .9), Vector3.UP, 2.2], ["sangue2", p.call(9, 21), Vector3.UP, 1.9], ["sangue1", p.call(27, 21), Vector3.UP, 1.8], ["sangue2", p.call(6, 27), Vector3.UP, 3.0], ["sangue1", p.call(18, 27), Vector3.UP, 2.2], ["sangue2", p.call(23, 27), Vector3.UP, 2.0], ["sangue1", p.call(29, 26), Vector3.UP, 2.0]]: n.decalque(d[0], d[1], d[2], d[3], false)
static func _refeitorio(n, p: Callable) -> void:
	var tampo: Material = n.mat("rough_pine_door", Color(.66, .58, .46), .5); var ferro: Material = n.mat("rusty_metal_02", Color(.5, .5, .5), .5); var inox: Material = n.mat("rusty_painted_metal", Color(.60, .64, .66), .5)
	for i in 3: for k in 2:
		var c: Vector3 = p.call(2 + i * 4, 15, -.2 if i == 0 else 0.0, -3.0 + k * 5.2); var r := _grupo(n, c)
		_bloco(n, r, Vector3(4.2, .06, .90), Vector3(0, .76, 0), tampo); for z in [-.80, .80]: _bloco(n, r, Vector3(4.0, .05, .32), Vector3(0, .45, z), tampo)
		for x in [-1.7, 1.7]: _bloco(n, r, Vector3(.07, .74, .07), Vector3(x, .37, 0), ferro); _bloco(n, r, Vector3(.07, .05, 1.8), Vector3(x, .40, 0), ferro); for z in [-.80, .80]: _bloco(n, r, Vector3(.06, .43, .06), Vector3(x, .215, z), ferro)
		n._fundir(r); _solido(n, Vector3(4.2, .80, .90), c + Vector3(0, .40, 0)); for z in [-.80, .80]: _solido(n, Vector3(4.0, .47, .32), c + Vector3(0, .235, z))
		for q in 3: if randf() < .7: _cil(n, .13, .02, c + Vector3(-1.5 + q * 1.4, .80, randf_range(-.2, .2)), inox, false)
	# Balcão da cozinha, ao norte
	var b: Vector3 = p.call(8, 12); var r := _grupo(n, b); _bloco(n, r, Vector3(9.0, .06, .85), Vector3(0, .77, 0), inox); _bloco(n, r, Vector3(8.9, .74, .70), Vector3(0, .37, 0), ferro)
	for x in [-3.4, -1.7, 0.0, 1.7]: _bloco(n, r, Vector3(1.2, .10, .55), Vector3(x, .84, 0), ferro)
	for x in [-4.3, 4.3]: _bloco(n, r, Vector3(.06, .75, .06), Vector3(x, 1.15, -.3), inox)
	_bloco(n, r, Vector3(8.8, .04, .45), Vector3(0, 1.52, -.2), inox); n._fundir(r); _solido(n, Vector3(9.0, .82, .85), b + Vector3(0, .41, 0))
	for i in 3: var e: Vector3 = p.call(5 + i * 2, 11, 0, -.85); n.por("steel_frame_shelves_01", e, 0, "", false).scale = Vector3.ONE * .1; _solido(n, Vector3(1.1, 2.1, .5), e + Vector3.UP * 1.05) # o modelo vem dez vezes maior
	for i in 2: n.por_bujao(p.call(11, 11, -.4 + i * .5, -.6, .3))
	n.por("metal_trash_can", p.call(1, 13, -.6), 0, "metal_trash_can_rust"); n.por("trashbag", p.call(1, 14, -.5, -.6), 30); n.por("television_02", p.call(11, 19, .5, .5), -140); n.por("wall_clock", Vector3(n._px[1] + .02, 2.7, n._cz(15)), 90, "", false); n.por("street_rat", p.call(7, 15, .3), 40, "", false)
	n._texto("HOJE: VOCÊ", Vector3(n._cx(8), 2.6, n._pz[11] + .02), 0, 200, Color(.45, .03, .02), .0042)
	for l in [[3, 13, .5], [9, 13, .8], [3, 18, .9], [9, 18, .35]]: n.luz(p.call(l[0], l[1], 0, 0, 4.0), Color(.80, .94, 1), 2.8, l[2])
	for x in [3, 9]: _clarao(n, p.call(x, 15, 0, 0, 3.0), Color(.84, .94, 1), 2.8, 10)
	for i in 8: n.papel(p.call(randi_range(1, 11), randi_range(13, 19), randf_range(-.8, .8), randf_range(-.8, .8)))
static func _patio(n, p: Callable) -> void:
	var pedra: Material = n.mat("concrete_wall_006", Color(.62, .60, .56), .8); var terra: Material = n.mat("cracked_concrete_wall", Color(.16, .15, .08), .95); var ferro: Material = n.mat("rusty_metal_02", Color(.35, .34, .33), .5)
	# Chafariz seco no meio, com água preta
	var c: Vector3 = p.call(16, 15, 1.2); _cil(n, 2.0, .50, c + Vector3(0, .25, 0), pedra); _cil(n, .42, 1.5, c + Vector3(0, .75, 0), pedra, false); _cil(n, .30, .16, c + Vector3(0, 1.55, 0), pedra, false, Vector3.ZERO, .95); n.por("marble_bust_01", c + Vector3(0, 1.62, 0), 20, "", false)
	var agua := StandardMaterial3D.new(); agua.albedo_color = Color(.04, .004, .004); agua.roughness = .04; agua.metallic = .3; _cil(n, 1.72, .02, c + Vector3(0, .505, 0), agua, false); n._barreira(Vector3(3.2, 2.4, 3.2), c + Vector3(0, 1.7, 0))
	# Canteiros com árvores mortas
	for q in [[14, 12], [19, 12], [14, 18], [19, 18]]:
		var o: Vector3 = p.call(q[0], q[1]); var r := _grupo(n, o); for z in [-.95, .95]: _bloco(n, r, Vector3(2.1, .30, .2), Vector3(0, .15, z), pedra); _bloco(n, r, Vector3(.2, .30, 2.1), Vector3(z, .15, 0), pedra)
		_bloco(n, r, Vector3(1.8, .22, 1.8), Vector3(0, .11, 0), terra); n._fundir(r); _solido(n, Vector3(2.1, .30, 2.1), o + Vector3(0, .15, 0)); _arvore(n, o + Vector3(0, .2, 0), n.mat("rough_pine_door", Color(.15, .12, .10), .9))
	for q in [[13, 14, 90], [20, 14, -90], [13, 17, 90], [20, 17, -90]]:
		var o: Vector3 = p.call(q[0], q[1], -.75 if q[0] == 13 else .75); var r := _grupo(n, o); r.rotation.y = deg_to_rad(q[2]); for k in 3: _bloco(n, r, Vector3(1.7, .04, .12), Vector3(0, .44, -.14 + k * .14), pedra)
		for x in [-.7, .7]: _bloco(n, r, Vector3(.10, .42, .42), Vector3(x, .21, 0), ferro)
		n._fundir(r); _solido(n, Vector3(.5, .46, 1.7), o + Vector3(0, .23, 0))
	for q in [[13, 11, 45], [20, 11, -45], [13, 19, 135], [20, 19, -135]]:
		var o: Vector3 = p.call(q[0], q[1], .5 if q[0] == 13 else -.5, .6 if q[1] == 11 else -.6); n.por("street_lamp_01", o, q[2]); var l := SpotLight3D.new(); l.position = o + Vector3(0, 3.65, 0); l.rotation.x = -PI / 2; l.spot_range = 9; l.spot_angle = 56; l.light_color = Color(1, .74, .42); l.light_energy = 14; l.shadow_enabled = Jogo.op.qualidade > 1; l.distance_fade_enabled = true; l.distance_fade_begin = 30; n.add_child(l)
		if q[0] == 20: n._piscam.append({"l": l, "m": StandardMaterial3D.new(), "e": 14.0, "p": .4, "t": 0.0, "on": true})
	# Janelas do prédio em volta, uma ou outra acesa
	var vidro := StandardMaterial3D.new(); vidro.albedo_color = Color(.012, .016, .022); vidro.roughness = .12; vidro.metallic = .3; var aceso := StandardMaterial3D.new(); aceso.emission_enabled = true; aceso.emission = Color(1, .22, .06); aceso.emission_energy_multiplier = 1.6; var jan := _grupo(n, p.call(16, 15, 0, 0, 5.2))
	for k in 7:
		for z in [n._pz[11] + .03, n._pz[20] - .03]: _bloco(n, jan, Vector3(1.4, 1.7, .05), Vector3(n._cx(13 + k) + 1.2, 5.2, z) - jan.position, aceso if k == 4 and z < n._cz(15) else vidro)
		for x in [n._px[13] + .03, n._px[21] - .03]: _bloco(n, jan, Vector3(.05, 1.7, 1.4), Vector3(x, 5.2, n._cz(12 + k)) - jan.position, aceso if k == 1 and x > n._cx(16) else vidro)
	n._fundir(jan); n._texto("O FACEF COBRA ATÉ A ALMA", Vector3(n._cx(17), 3.7, n._pz[11] + .02), 0, 220, Color(.45, .03, .02), .0046)
	# Céu: lua cheia, estrelas e o luar
	var lua := MeshInstance3D.new(); var e := SphereMesh.new(); e.radius = 2.6; e.height = 5.2; lua.mesh = e; var ml := StandardMaterial3D.new(); ml.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ml.disable_fog = true; ml.albedo_color = Color(1.5, 1.45, 1.25); lua.material_override = ml; lua.position = p.call(18, 13, 0, 0, 44); lua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(lua)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var bx := BoxMesh.new(); bx.size = Vector3.ONE; mm.mesh = bx; mm.instance_count = 160; for i in 160: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * randf_range(.05, .15)), Vector3(randf_range(-42, 42), randf_range(42, 50), randf_range(-42, 42))))
	var es := MultiMeshInstance3D.new(); es.multimesh = mm; var me := ml.duplicate(); me.albedo_color = Color(1.1, 1.2, 1.5); es.material_override = me; es.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; es.position = p.call(16, 15); n.add_child(es)
	var s := SpotLight3D.new(); s.position = p.call(18, 13, 0, 0, 24); n.add_child(s); s.look_at(p.call(16, 15, 1.2)); s.spot_range = 34; s.spot_angle = 32; s.spot_attenuation = .3; s.light_color = Color(.50, .64, 1); s.light_energy = 14; s.shadow_enabled = Jogo.op.qualidade > 0; s.light_volumetric_fog_energy = .12
	for q in [[14, 13], [19, 13], [14, 17], [19, 17]]: _clarao(n, p.call(q[0], q[1], 0, 0, 3.6), Color(.62, .72, 1) if q[0] == 14 else Color(1, .78, .55), 2.6, 9)
	for i in 6: n.papel(p.call(randi_range(13, 20), randi_range(11, 19), randf_range(-.8, .8), randf_range(-.8, .8)))
static func _arvore(n, o: Vector3, m: Material) -> void:
	var r := _grupo(n, o); var g := RandomNumberGenerator.new(); g.seed = int(o.x * 100 + o.z * 7)
	var ramo := func(eu: Callable, a: Vector3, d: Vector3, L: float, raio: float, k: int) -> void:
		var b := a + d * L; var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = raio; c.top_radius = raio * .62; c.height = L * 1.04; c.radial_segments = 8; c.rings = 1; i.mesh = c; i.material_override = m; var y := d; var x := (Vector3.FORWARD.cross(y) if absf(y.z) < .9 else Vector3.RIGHT.cross(y)).normalized(); i.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) / 2); r.add_child(i)
		if k < 4: for q in 3 if k < 2 else 2: eu.call(eu, b, (d + Vector3(g.randf_range(-1, 1), g.randf_range(-.1, .5), g.randf_range(-1, 1)) * .85).normalized(), L * g.randf_range(.55, .78), raio * .60, k + 1)
	ramo.call(ramo, Vector3.ZERO, Vector3(g.randf_range(-.1, .1), 1, g.randf_range(-.1, .1)).normalized(), 1.5, .16, 0); n._fundir(r); _solido(n, Vector3(.34, 1.8, .34), o + Vector3(0, .9, 0))
static func _teatro(n, p: Callable) -> void:
	var tabua: Material = n.mat("rough_pine_door", Color(.40, .26, .16), .4); var pano: Material = n.mat("fabric_leather_02", Color(.42, .02, .02), .4); var ferro: Material = n.mat("rusty_metal_02", Color(.35, .34, .33), .5); var x0: float = n._px[22]; var x1: float = n._px[33]; var m := (x0 + x1) / 2; var z0: float = n._pz[11]
	var r := _grupo(n, Vector3(m, 0, z0 + 2.0)); _bloco(n, r, Vector3(x1 - x0, .90, 4.0), Vector3(0, .45, 0), tabua); _bloco(n, r, Vector3(x1 - x0, .9, .5), Vector3(0, 5.2, 1.9), pano)
	for k in 22: for l in [-1, 1]: if k < 8: _bloco(n, r, Vector3(.42, 4.6, .16 + .10 * (k % 2)), Vector3(l * ((x1 - x0) / 2 - .3 - k * .40), 3.1, 1.7), pano)
	for k in 32: _bloco(n, r, Vector3(.84, 4.8, .10 + .08 * (k % 2)), Vector3(-(x1 - x0) / 2 + .42 + k * .84, 3.2, -1.85), pano) if k * .84 < x1 - x0 - .5 else null
	n._fundir(r); _solido(n, Vector3(x1 - x0, .90, 4.0), Vector3(m, .45, z0 + 2.0)); n._barreira(Vector3(x1 - x0, 3.0, .2), Vector3(m, 2.2, z0 + 3.95)) # ninguém se esconde no palco
	n.por("painted_wooden_chair_01", Vector3(m, .90, z0 + 2.0), 0, "", false); n.por("old_military_crate", Vector3(m - 4, .90, z0 + 1.6), 20, "old_military_crate_a", false); n.por("marble_bust_01", Vector3(m + 4.2, .90, z0 + 1.4), -20, "", false); n._texto("O SHOW NÃO PODE PARAR", Vector3(m, 3.6, z0 + .42), 0, 230, Color(.75, .60, .25), .0050)
	var h := SpotLight3D.new(); h.position = Vector3(m, 5.8, z0 + 5.5); n.add_child(h); h.look_at(Vector3(m, .9, z0 + 1.8)); h.spot_range = 10; h.spot_angle = 22; h.light_energy = 16; h.light_color = Color(1, .90, .74); h.shadow_enabled = true; h.distance_fade_enabled = true; h.distance_fade_begin = 28
	# Plateia em dois blocos, corredor no meio e dos lados
	for k in 5: for l in [-1, 1]:
		var o := Vector3(m + l * 5.0, 0, z0 + 7.6 + k * 1.75); var f := _grupo(n, o)
		for i in 10:
			var x := -3.15 + i * .70; var caiu: bool = randf() < .12; _bloco(n, f, Vector3(.54, .10, .46), Vector3(x, .44, 0), pano); if not caiu: _bloco(n, f, Vector3(.54, .62, .09), Vector3(x, .80, .25), pano)
			_bloco(n, f, Vector3(.05, .58, .44), Vector3(x - .33, .34, .02), ferro)
		n._fundir(f); _solido(n, Vector3(7.1, 1.05, .56), o + Vector3(0, .52, .06))
	for l in [[24, 14, .5], [30, 14, .3], [24, 18, .85], [30, 18, .6]]: n.luz(p.call(l[0], l[1], 0, 0, 5.7), Color(1, .72, .50), 3.6, l[2])
	for l in [-1, 1]: _clarao(n, Vector3(m + l * 6.5, 3.4, n._cz(16)), Color(1, .66, .48), 3.0, 11)
	_clarao(n, Vector3(m, 3.2, z0 + 5.0), Color(1, .80, .60), 2.6, 9)
static func _corredor(n, p: Callable) -> void:
	for l in [[3, .7, Color(.8, .94, 1)], [9, .3, Color(.82, 1, .86)], [15, .85, Color(.8, .94, 1)], [21, .5, Color(1, .5, .35)], [27, .4, Color(.8, .94, 1)], [31, .9, Color(.82, 1, .86)]]: n.luz(p.call(l[0], 21, 0, 0, 2.98), l[2], 2.4, l[1])
	n.armarios(p.call(6, 21, 0, -.97), 6, 0); n.armarios(p.call(12, 21, 0, .97), 6, 180); n.armarios(p.call(20, 21, .6, -.97), 5, 0); n.armarios(p.call(27, 21, 0, .97), 6, 180)
	for q in [["REFEITÓRIO", 2, 20], ["REFEITÓRIO", 10, 20], ["PÁTIO", 16, 20], ["TEATRO", 24, 20], ["TEATRO", 31, 20], ["GINÁSIO", 3, 22], ["GINÁSIO", 9, 22], ["GARAGEM", 14, 22], ["GARAGEM", 19, 22], ["CALDEIRA", 23, 22], ["BIBLIOTECA CENTRAL", 31, 22]]: n.placa(q[0], Vector3(n._cx(q[1]), 2.32, n._pz[21] + .01 if q[2] == 20 else n._pz[22] - .01), 0 if q[2] == 20 else 180)
	n.por("korean_fire_extinguisher_01", p.call(1, 21, -1.0, .5), 90); n.por("metal_trash_can", p.call(17, 21, .8, .85), 0, "metal_trash_can_rust"); n.por("cardboard_box_01", p.call(23, 21, -1.0, -.7), 20)
	for i in 8: n.papel(p.call(2 + i * 4, 21, randf_range(-1, 1), randf_range(-.8, .8)))
static func _ginasio(n, p: Callable) -> void:
	var c: Vector3 = p.call(6, 27); var branco: Material = n.mat("worn_plaster_wall", Color(.80, .80, .76), .7); var ferro: Material = n.mat("rusty_metal_02", Color(.5, .5, .5), .5); var tabua: Material = n.mat("rough_pine_door", Color(.46, .34, .24), .6); var laranja: Material = n.mat("rusty_painted_metal", Color(.70, .22, .05), .4)
	var r := _grupo(n, c); var lx := 9.5; var lz := 5.4 # linhas da quadra
	for z in [-lz, lz]: _bloco(n, r, Vector3(lx * 2, .006, .07), Vector3(0, .004, z), branco)
	for x in [-lx, 0.0, lx]: _bloco(n, r, Vector3(.07, .006, lz * 2), Vector3(x, .004, 0), branco)
	for k in 28: var a := k * TAU / 28; _bloco(n, r, Vector3(.07, .006, .42), Vector3(cos(a) * 1.8, .005, sin(a) * 1.8), branco, -a)
	n._fundir(r)
	for l in [-1.0, 1.0]: # tabelas
		var o := c + Vector3(l * (lx + 1.0), 0, 0); var t := _grupo(n, o); _bloco(n, t, Vector3(.18, 3.4, .18), Vector3(0, 1.7, 0), ferro); _bloco(n, t, Vector3(1.1, .10, .10), Vector3(-l * .5, 3.2, 0), ferro); _bloco(n, t, Vector3(.05, 1.05, 1.7), Vector3(-l * 1.05, 3.35, 0), branco); n._fundir(t); _solido(n, Vector3(.22, 3.4, .22), o + Vector3(0, 1.7, 0))
		var a := MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = .21; to.outer_radius = .24; a.mesh = to; a.material_override = laranja; a.position = o + Vector3(-l * 1.32, 3.05, 0); n.add_child(a)
	# Arquibancada ao sul
	var az: float = n._pz[32] - 1.3; var b := _grupo(n, Vector3(c.x, 0, az)); for k in 4: _bloco(n, b, Vector3(18, .40, .60), Vector3(0, .20 + k * .40, -.90 + k * .60), tabua); if k > 0: _bloco(n, b, Vector3(18, .40 * k, .60), Vector3(0, .20 * k, -.90 + k * .60), ferro)
	n._fundir(b); _solido(n, Vector3(18, 1.4, 2.4), Vector3(c.x, .7, az)); n._barreira(Vector3(18, 3.0, 2.4), Vector3(c.x, 2.2, az))
	for i in 4: var e := SphereMesh.new(); e.radius = .12; e.height = .24; var g := MeshInstance3D.new(); g.mesh = e; g.material_override = laranja; g.position = c + Vector3(randf_range(-7, 7), .12, randf_range(-5, 4)); n.add_child(g)
	n._texto("CASA 0  X  13 FACEF", Vector3(c.x, 5.0, n._pz[23] + .02), 0, 260, Color(.75, .10, .06), .0054); n.por("vintage_crutches_01", p.call(1, 24, -.5), 0, "", false); n.por("old_bed_frame", p.call(1, 30, .2, .2), 90); n.por("medical_box", p.call(2, 31, .6, -.2), 20)
	for l in [[3, 25, .35], [9, 25, .7], [3, 29, .8], [9, 29, .45]]: n.luz(p.call(l[0], l[1], 0, 0, 6.4), Color(.84, .95, 1), 5.0, l[2])
	for q in [[-6, -3.5], [6, -3.5], [-6, 4], [6, 4]]: _clarao(n, c + Vector3(q[0], 3.6, q[1]), Color(.80, .90, 1), 3.0, 10)
static func _garagem(n, p: Callable) -> void:
	var pedra: Material = n.mat("concrete_wall_006", Color(.60, .60, .58), .8); var amarelo: Material = n.mat("rusty_painted_metal", Color(.75, .55, .06), .6); var tinta: Material = n.mat("worn_plaster_wall", Color(.70, .68, .55), .8)
	for x in [15, 18]: for z in [25, 29]: var o: Vector3 = p.call(x, z); n._caixa(Vector3(.55, 3.0, .55), o + Vector3(0, 1.5, 0), pedra); n._caixa(Vector3(.57, .5, .57), o + Vector3(0, .8, 0), amarelo); _solido(n, Vector3(.57, 3.0, .57), o + Vector3(0, 1.5, 0))
	var r := _grupo(n, p.call(16, 27)); for k in 5: for z in [24, 30]: _bloco(n, r, Vector3(.10, .006, 4.2), p.call(13, z, .6 + k * 3.7) - r.position + Vector3(0, .004, 0), tinta)
	n._fundir(r)
	for q in [[13, 24, 1.6, 3], [16, 24, 1.8, -4], [13, 30, 1.6, 178], [19, 30, -.6, 186]]: n.por("covered_car", p.call(q[0], q[1], q[2]), q[3])
	n.por("portable_generator", p.call(20, 24, .3, -.6), -90); n.por("ammo_box", p.call(20, 25, .5), 30); n.por("utility_box_01", p.call(17, 31, 0, .9, 1.2), 180, "", false); n.por("trashbag", p.call(17, 31, -.6, .5), 0); for i in 2: n.por_bujao(p.call(20, 28, .3, -.4 + i * .6, .3))
	n._texto("SAÍDA", Vector3(n._cx(17), 2.3, n._pz[32] - .02), 180, 200, Color(.10, .60, .20), .0040); n._texto("NÃO EXISTE", Vector3(n._cx(17), 1.7, n._pz[32] - .02), 180, 160, Color(.45, .03, .02), .0036)
	for l in [[14, 25, .8, Color(1, .82, .55)], [19, 25, .3, Color(.85, .95, 1)], [14, 29, .4, Color(.85, .95, 1)], [19, 29, .9, Color(1, .82, .55)]]: n.luz(p.call(l[0], l[1], .5, 0, 2.95), l[3], 3.4, l[2])
	for q in [[14, 27, Color(1, .82, .60)], [19, 27, Color(.80, .90, 1)]]: _clarao(n, p.call(q[0], q[1], .5, 0, 2.2), q[2], 2.0, 9)
static func _caldeira(n, p: Callable) -> void:
	var ferro: Material = n.mat("rusty_metal_02", Color(.62, .50, .42), .6); var cano: Material = n.mat("rusty_metal_02", Color(.75, .45, .30), .5); var brasa := StandardMaterial3D.new(); brasa.emission_enabled = true; brasa.emission = Color(1, .30, .05); brasa.emission_energy_multiplier = 5
	for z in [25, 29]:
		var o: Vector3 = p.call(23, z, 1.7, .3); _cil(n, .95, 2.6, o + Vector3(0, 1.3, 0), ferro); _cil(n, .95, .5, o + Vector3(0, 2.85, 0), ferro, false, Vector3.ZERO, .25); _cil(n, .20, 1.3, o + Vector3(0, 3.6, 0), cano, false)
		for y in [.5, 1.4, 2.3]: _cil(n, .99, .07, o + Vector3(0, y, 0), cano, false)
		n._caixa(Vector3(.10, .42, .52), o + Vector3(-.93, .85, 0), brasa); for k in 4: n._caixa(Vector3(.06, .44, .035), o + Vector3(-.99, .85, -.19 + k * .125), ferro)
		_clarao(n, o + Vector3(-1.6, 1.0, 0), Color(1, .42, .12), 3.2, 6.5)
	for i in 4: _cil(n, .06 + .02 * (i % 2), n._pz[32] - n._pz[23], Vector3(n._px[22] + .16 + i * .20, 3.7 - .1 * (i % 3), n._cz(27)), cano, false, Vector3(PI / 2, 0, 0))
	n.por("worn_metal_rack", p.call(22, 24, -.7, .2), 90); n.por("power_box_01", Vector3(n._px[22] + .08, 1.5, n._cz(29)), 90, "", false); n.por("propane_tank", p.call(22, 30, -.4, .4), 0); n.por("old_military_crate", p.call(24, 31, .1, .3), 180, "old_military_crate_a"); n.por_bujao(p.call(22, 31, .3, .5, .3))
	n.luz(p.call(23, 27, -.6, 0, 4.0), Color(1, .62, .38), 2.4, .6); n._texto("ELE GOSTA DE CALOR", Vector3(n._cx(23), 3.2, n._pz[32] - .02), 180, 150, Color(.45, .03, .02), .0040)
static func _biblioteca(n, p: Callable) -> void:
	var tampo: Material = n.mat("rough_pine_door", Color(.40, .26, .16), .4)
	# Corredores de estantes, com passagens desencontradas
	for i in 4: for k in 5:
		if (i + k * 2) % 5 == 3: continue
		var o: Vector3 = p.call(27, 24, .2 + i * 3.4, .4 + k * 2.9); n.por("wooden_bookshelf_worn", o + Vector3(-.24, 0, 0), -90); n.por("wooden_bookshelf_worn", o + Vector3(.24, 0, 0), 90)
	for q in [[27, 31, .4, -.4], [30, 31, .3, -.4]]: var o: Vector3 = p.call(q[0], q[1], q[2], q[3]); n.por("metal_office_desk", o, 0); n.por("painted_wooden_chair_01", o + Vector3(0, 0, -.8), 180); n.por("book_encyclopedia_set_01", o + Vector3(.3, .80, 0), 25, "", false); _clarao(n, o + Vector3(0, 1.5, 0), Color(.55, 1, .60), 1.0, 3.6)
	n.por("book_encyclopedia_set_01", p.call(28, 27, 1.6), 70, "", false); n.por("television_02", p.call(32, 31, .4, .4), -140); n._texto("SILÊNCIO", Vector3(n._cx(29), 3.7, n._pz[23] + .02), 0, 260, Color(.62, .56, .40), .0048); n._texto("ELE ESCUTA", Vector3(n._cx(29), 2.9, n._pz[23] + .02), 0, 160, Color(.45, .03, .02), .0044)
	for l in [[27, 25, .3], [31, 25, .75], [27, 29, .85], [31, 29, .4]]: n.luz(p.call(l[0], l[1], .3, 0, 5.1), Color(1, .84, .60), 3.4, l[2])
	_clarao(n, p.call(29, 27, 0, 0, 4.2), Color(1, .74, .50), 1.3, 10); for i in 8: n.papel(p.call(randi_range(26, 32), randi_range(23, 31), randf_range(-.8, .8), randf_range(-.8, .8)))
