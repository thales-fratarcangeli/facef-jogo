class_name Subsolo
## Laboratório embaixo da faculdade: escada atrás da caldeira, corredor, testes, celas, câmara 13, necrotério e servidores.
static func mobiliar(n) -> void:
	var p := func(cx: int, cz: int, dx := 0.0, dz := 0.0, y := 0.0) -> Vector3: return Vector3(n._cx(cx) + dx, y - n.FUNDO, n._cz(cz) + dz)
	_escada(n); _corredor(n, p); _testes(n, p); _celas(n, p); _camara(n, p); _necroterio(n, p); _servidores(n, p)
	for d in [["sangue2", p.call(20, 37), Vector3.UP, 2.2], ["sangue1", p.call(10, 42), Vector3.UP, 1.8], ["sangue2", p.call(23, 41, .9), Vector3.UP, 2.0], ["sangue3", Vector3(n._cx(12), 1.4 - n.FUNDO, n._pz[37] + .02), Vector3.BACK, 1.6], ["sangue1", p.call(4, 42, .4), Vector3.UP, 1.7]]: n.decalque(d[0], d[1], d[2], d[3], false)
static func _escada(n) -> void:
	var pedra: Material = n.mat("concrete_wall_006", Color(.52, .53, .53), .8); var ferro: Material = n.mat("rusty_metal_02", Color(.55, .52, .48), .5); var fita := StandardMaterial3D.new(); fita.albedo_color = Color(.70, .52, .06); fita.roughness = .8
	var z0: float = n._pz[34]; var z1: float = n._pz[37]; var x: float = n._cx(23); var r := Ala._grupo(n, Vector3(x, 0, (z0 + z1) / 2)); var m := 22; var pa := (z1 - z0) / m; var de: float = n.FUNDO / m
	for k in m: Ala._bloco(n, r, Vector3(2.40, .30, pa + .02), Vector3(0, -de * (k + .5) - .15 + de * .25, z0 + pa * (k + .5) - r.position.z), pedra); Ala._bloco(n, r, Vector3(2.36, .006, .05), Vector3(0, -de * (k + .5) + de * .25 + .003, z0 + pa * (k + 1) - .03 - r.position.z), fita)
	n._fundir(r); var inc := atan2(n.FUNDO, z1 - z0); var comp := Vector2(z1 - z0, n.FUNDO).length()
	for s in [-1, 1]: var c: MeshInstance3D = Ala._cil(n, .028, comp, Vector3(x + 1.10 * s, -n.FUNDO / 2 + .95, (z0 + z1) / 2), ferro, false, Vector3(PI / 2 + inc, 0, 0)); c.name = "corrimao%d" % s
	n._texto("ACESSO RESTRITO", Vector3(x, 2.40, n._pz[32] - .02), 180, 120, Color(.85, .62, .08), .0026); n._texto("NÍVEL −1\nLABORATÓRIO", Vector3(n._px[24] - .02, 1.65, n._cz(33)), -90, 110, Color(.85, .62, .08), .0026)
	n.luz(Vector3(x, 2.98, n._cz(33)), Color(1, .55, .42), 1.9, .55); Ala._clarao(n, Vector3(x, .6, n._cz(35)), Color(1, .22, .12), 1.7, 6.0)
static func _corredor(n, p: Callable) -> void:
	var cano: Material = n.mat("rusty_metal_02", Color(.62, .60, .56), .5); var lx: float = n._px[33] - n._px[1]; var mx: float = (n._px[1] + n._px[33]) / 2
	for i in 4: Ala._cil(n, [.09, .05, .05, .035][i], lx, Vector3(mx, -1.16 - .02 * i, n._pz[37] + .16 + i * .17), cano, false, Vector3(0, 0, PI / 2))
	var faixa := StandardMaterial3D.new(); faixa.albedo_color = Color(.55, .42, .06); faixa.roughness = .7; n._caixa(Vector3(lx, .004, .10), Vector3(mx, .004 - n.FUNDO, n._pz[38] - .28), faixa)
	for q in [["TESTES", 2], ["CELAS", 10], ["CÂMARA 13", 17], ["NECROTÉRIO", 23], ["SERVIDORES", 30]]: n.placa(q[0], Vector3(n._cx(q[1]), 2.32 - n.FUNDO, n._pz[38] - .02), 180)
	for l in [[3, .6], [9, .25], [17, .15], [24, .7], [30, .4]]: n.luz(p.call(l[0], 37, 0, 0, 2.98), Color(.74, .95, 1), 2.4, l[1])
	n.por("security_camera_01", p.call(23, 37, .9, .9, 2.55), 200, "", false); n.por("korean_fire_extinguisher_01", p.call(21, 37, 0, .92), 180); n.por("cardboard_box_01", p.call(6, 37, .3, .75), 25); n.por("plastic_crate_01", p.call(14, 37, 0, .75), 8); n.por("metal_trash_can", p.call(27, 37, 0, .85), 0, "metal_trash_can_rust")
	n._texto("NÃO DEIXEM ELE SAIR", p.call(14, 37, .9, -1.17, 1.75), 0, 190, Color(.50, .03, .02), .0040)
	for i in 6: n.papel(p.call(3 + i * 5, 37, randf_range(-.8, .8), randf_range(-.6, .7)))
static func _testes(n, p: Callable) -> void:
	for i in 3: for k in 2:
		var o: Vector3 = p.call(2 + i * 2, 40 + k * 3, .2, .2); n.por("metal_office_desk", o, 0 if k else 180); n.por("metal_stool_01", o + Vector3(.2, 0, .95 if k else -.95), 0)
		n.por(["chemistry_set", "vintage_microscope", "medical_box"][(i + k) % 3], o + Vector3(-.3, .79, 0), i * 25, "", false)
		if (i + k) % 2: n.por("vintage_microscope", o + Vector3(.5, .79, .05), 40, "", false)
	for i in 4: n.por("worn_metal_rack", p.call(3, 44, i * 1.1, .92), 180); n.por("medical_box" if i % 2 else "chemistry_set", p.call(3, 44, i * 1.1, .90, .47), i * 30, "", false)
	n.por("old_bed_frame", p.call(7, 41, .3, 0), 0); n.por("standing_chalkboard_01", p.call(1, 42, .1, 0), 90); n._texto("ALUNO + DÍVIDA = FACEF", Vector3(n._px[1] + .02, 1.7 - n.FUNDO, n._cz(41)), 90, 150, Color(.62, .66, .62), .0030)
	for l in [[3, 40, .5], [6, 40, .2], [4, 43, .8]]: n.luz(p.call(l[0], l[1], 0, 0, 2.98), Color(.80, 1, .92), 2.3, l[2])
	for i in 5: n.papel(p.call(randi_range(1, 7), randi_range(39, 44), randf_range(-.8, .8), randf_range(-.8, .8)))
static func _celas(n, p: Callable) -> void:
	## Corredor no meio e três celas de cada lado, com os portões arrancados.
	var ferro: Material = n.mat("rusty_metal_02", Color(.46, .42, .38), .5)
	for l in [0, 1]:
		var x: float = n._px[10] if l == 0 else n._px[11]
		for c in 3:
			var a: float = n._pz[39 + c * 2]; var b: float = n._pz[41 + c * 2]; var va := a + 1.75; var vb := a + 3.05
			for t in [[a, va], [vb, b]]:
				var r := Ala._grupo(n, Vector3(x, -n.FUNDO, (t[0] + t[1]) / 2)); var d: float = t[1] - t[0]
				for y in [.08, 1.5, 2.9]: Ala._bloco(n, r, Vector3(.05, .05, d), Vector3(0, y, 0), ferro)
				for k in int(d / .15) + 1: Ala._bloco(n, r, Vector3(.026, 2.96, .026), Vector3(0, 1.48, -d / 2 + k * d / int(d / .15)), ferro)
				n._fundir(r); Ala._solido(n, Vector3(.07, 2.96, d), Vector3(x, 1.48 - n.FUNDO, (t[0] + t[1]) / 2))
			if c > 0: n._caixa(Vector3(2.3, 2.98, .14), Vector3(n._cx(9 if l == 0 else 11), 1.49 - n.FUNDO, a), n.mat("concrete_wall_006", Color(.5, .52, .52), .8)); Ala._solido(n, Vector3(2.3, 2.98, .14), Vector3(n._cx(9 if l == 0 else 11), 1.49 - n.FUNDO, a))
			n.por("old_bed_frame", Vector3(n._cx(9 if l == 0 else 11) + (-.55 if l == 0 else .55), -n.FUNDO, a + 1.15), 0)
	n._texto("EU ERA ALUNO", Vector3(n._px[9] + .02, 1.6 - n.FUNDO, n._cz(41)), 90, 150, Color(.45, .04, .03), .0034); n._texto("ELE PAGA BOLETO\nCOM GENTE", Vector3(n._px[12] - .02, 1.6 - n.FUNDO, n._cz(43)), -90, 130, Color(.45, .04, .03), .0034); n._texto("13", Vector3(n._cx(10), 1.7 - n.FUNDO, n._pz[45] - .02), 180, 420, Color(.45, .04, .03), .0044)
	for l in [[39, .7], [42, .35], [44, .85]]: n.luz(p.call(10, l[0], 0, 0, 2.98), Color(1, .70, .50), 2.0, l[1])
static func _camara(n, p: Callable) -> void:
	var aco: Material = n.mat("blue_metal_plate", Color(.42, .46, .48), .5); var escuro: Material = n.mat("rusty_metal_02", Color(.34, .34, .35), .5); var o: Vector3 = p.call(17, 42)
	var t := Tanque.new(); t.position = o; n.add_child(t); t.montar(n); n.tanque = t
	var am := StandardMaterial3D.new(); am.albedo_color = Color(.62, .46, .05); am.roughness = .7; var anel := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 2.55; tm.outer_radius = 2.70; tm.rings = 64; anel.mesh = tm; anel.scale.y = .03; anel.position = o + Vector3.UP * .004; anel.material_override = am; n.add_child(anel)
	# Cápsulas menores, das amostras que não deram certo
	for i in 4:
		var c: Vector3 = p.call([14, 14, 19, 19][i], [40, 43, 40, 43][i], [-.9, -.9, 1.7, 1.7][i], 0); Ala._cil(n, .62, .45, c + Vector3(0, .225, 0), aco); Ala._cil(n, .62, .40, c + Vector3(0, 2.55, 0), aco, false); Ala._cil(n, .14, 3.3, c + Vector3(0, 4.35, 0), escuro, false)
		var g: MeshInstance3D = Ala._cil(n, .52, 1.9, c + Vector3(0, 1.4, 0), Tanque.vidro()); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i != 2: var h := [.9, 1.3, 0, .35][i] as float; Ala._cil(n, .48, h, c + Vector3(0, .46 + h / 2, 0), Tanque.liquido(Vector3(.16, .20, .04)), false)
		n._texto("%02d" % (9 + i), c + Vector3(0, 2.55, -.64), 180, 90, Color(.95, .75, .15), .0024); Ala._clarao(n, c + Vector3(0, 1.3, -.9), Color(.75, .9, .35), .7, 3.0)
	# Bancadas de controle junto à parede do fundo
	for i in 3: var d: Vector3 = p.call(15 + i * 2, 44, -.1, .5); n.por("metal_office_desk", d, 180); n.por("television_02", d + Vector3(-.3, .79, .1), 180 + i * 8, "", false); n.por("metal_stool_01", d + Vector3(.2, 0, -.9), 0)
	for i in 3: n.por("power_box_01", Vector3(n._px[13] + .08, 1.5 - n.FUNDO, n._cz(41) + i * .9), 90, "", false)
	n._texto("PROJETO  F.A.C.E.F.", Vector3(n._cx(17), 4.2 - n.FUNDO, n._pz[45] - .02), 180, 300, Color(.80, .82, .80), .0050); n._texto("AMOSTRA VIVA. NÃO ABRIR.", Vector3(n._cx(17), 3.2 - n.FUNDO, n._pz[45] - .02), 180, 170, Color(.70, .08, .04), .0042)
	for l in [[14, 40, .3], [19, 40, .55]]:
		n.luz(p.call(l[0], l[1], 0, 0, 4.4), Color(.72, .95, 1), 2.6, l[2]); for d in [-.35, .35]: n._caixa(Vector3(.012, 1.6, .012), p.call(l[0], l[1], d, 0, 5.2), escuro)
	Ala._clarao(n, o + Vector3(0, 4.0, -3.5), Color(.50, .85, .90), 1.0, 11)
	n.por("drawer_cabinet", p.call(13, 44, -.6, .6), 160); n.por("plastic_crate_02", p.call(20, 39, .4, -.5), 12); n.por("propane_tank", p.call(20, 44, .6, .7), 0)
	for i in 6: n.papel(p.call(randi_range(14, 19), randi_range(39, 41), randf_range(-.8, .8), randf_range(-.8, .8)))
static func _necroterio(n, p: Callable) -> void:
	var inox := StandardMaterial3D.new(); inox.albedo_color = Color(.52, .55, .56); inox.metallic = .85; inox.roughness = .38; var pano: Material = n.mat("worn_plaster_wall", Color(.74, .76, .74), .35); var esc: Material = n.mat("rusty_metal_02", Color(.36, .36, .37), .4)
	var r := Ala._grupo(n, Vector3(n._cx(23), -n.FUNDO, n._pz[45] - .30)) # gavetas; uma ficou aberta
	Ala._bloco(n, r, Vector3(6.4, 2.5, .50), Vector3(0, 1.25, 0), esc)
	for i in 7: for k in 3:
		var q := Vector3(-2.73 + i * .91, .42 + k * .80, -.26); if i == 4 and k == 1: q.z -= .95; Ala._bloco(n, r, Vector3(.70, .06, 1.0), q + Vector3(0, -.22, .50), inox)
		Ala._bloco(n, r, Vector3(.84, .72, .04), q, inox); Ala._bloco(n, r, Vector3(.24, .03, .04), q + Vector3(0, .10, -.04), esc)
	n._fundir(r); Ala._solido(n, Vector3(6.4, 2.5, .56), Vector3(n._cx(23), 1.25 - n.FUNDO, n._pz[45] - .30)); Ala._solido(n, Vector3(.84, .72, 1.0), Vector3(n._cx(23) + .91, 1.22 - n.FUNDO, n._pz[45] - 1.05))
	for i in 2:
		var o: Vector3 = p.call(22 + i * 2, 41, 0, .3); var m := Ala._grupo(n, o); Ala._bloco(n, m, Vector3(.80, .05, 2.05), Vector3(0, .86, 0), inox); for x in [-.32, .32]: for z in [-.9, .9]: Ala._bloco(n, m, Vector3(.05, .84, .05), Vector3(x, .42, z), inox)
		n._fundir(m); Ala._solido(n, Vector3(.80, .95, 2.05), o + Vector3.UP * .47)
		for q in [[Vector3(0, .98, -.72), Vector3(.13, .13, .15)], [Vector3(0, .98, -.22), Vector3(.27, .15, .42)], [Vector3(0, .95, .42), Vector3(.20, .11, .55)], [Vector3(0, .99, .86), Vector3(.15, .15, .10)]]: # alguém embaixo do lençol
			var e := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; e.mesh = s; e.scale = q[1]; e.position = o + q[0]; e.material_override = pano; n.add_child(e)
		n._caixa(Vector3(.84, .015, 1.95), o + Vector3(0, .895, 0), pano)
		n.luz(o + Vector3(0, 2.98, 0), Color(.76, .92, 1), 2.4, .3 + i * .4)
	n.por("medical_box", p.call(23, 39, 0, -.8), 20); n.por("worn_metal_rack", p.call(24, 39, .5, -.88), 0)
static func _servidores(n, p: Callable) -> void:
	var preto := StandardMaterial3D.new(); preto.albedo_color = Color(.035, .037, .042); preto.metallic = .6; preto.roughness = .42; var leds := []
	for c in [Color(.1, 1, .35), Color(.15, .5, 1), Color(1, .25, .05)]: var m := StandardMaterial3D.new(); m.albedo_color = Color.BLACK; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 2.2; leds.append(m)
	for i in 3:
		var o: Vector3 = p.call(27 + i * 2, 42, (i - 1) * .6, -.4); var r := Ala._grupo(n, o); var g := RandomNumberGenerator.new(); g.seed = 40 + i
		for k in 6:
			Ala._bloco(n, r, Vector3(.62, 2.1, .76), Vector3(0, 1.05, -1.95 + k * .78), preto)
			for q in 11: for s in [-1, 1]: Ala._bloco(n, r, Vector3(.012, .018, g.randf_range(.03, .14)), Vector3(.312 * s, .25 + q * .165, -2.18 + k * .78 + g.randf_range(0, .45)), leds[[0, 0, 0, 1, 1, 2][g.randi_range(0, 5)]])
		n._fundir(r); Ala._solido(n, Vector3(.62, 2.1, 4.7), o + Vector3.UP * 1.05)
	n.por("metal_office_desk", p.call(26, 40, .2, .4), 90); n.por("television_02", p.call(26, 40, .2, .4, .79), 70, "", false); for i in 3: n.por("drawer_cabinet", p.call(32, 40, .75, i * 1.0), -90)
	n._texto("5.013 MATRÍCULAS\n0 FORMADOS", Vector3(n._cx(30), 1.75 - n.FUNDO, n._pz[45] - .02), 180, 170, Color(.70, .75, .72), .0034)
	for l in [[28, 40, .45], [31, 43, .7]]: n.luz(p.call(l[0], l[1], 0, 0, 2.98), Color(.60, .80, 1), 2.2, l[2])
	Ala._clarao(n, p.call(29, 43, 0, 0, 1.6), Color(.25, .55, 1), .9, 7)
