class_name Fachada
## Frente da faculdade vista de fora.
static func montar(n, EX: Vector3) -> Dictionary:
	var _folhas := []; var _raio: DirectionalLight3D
	var r := func(t: Vector3, p: Vector3, m: Material) -> MeshInstance3D: return n._caixa(t, EX + p, m)
	var parede: Material = n.mat("concrete_wall_006", Color(.62, .60, .56), .9); var chao: Material = n.mat("damaged_concrete_floor", Color(.55, .56, .58), .5, .8); var frio := StandardMaterial3D.new(); frio.albedo_color = Color(.012, .016, .022); frio.roughness = .12; frio.metallic = .3
	for i in 9: for k in 9: _placa_uv(n, EX + Vector3((i - 4) * 6.0, 0, (k - 1) * 6.0), chao)
	# Fachada de dois andares, feita em faixas para deixar vãos de janela reais
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs := []; for i in 13: xs.append(-15.6 + i * 2.6)
	for i in 12:
		var x0: float = xs[i]; var porta := i in [5, 6]
		for y in [[0.0, 1.0], [2.9, 4.6], [6.5, 8.2]]:
			if porta and y[0] < 1: continue
			n._quad(st, EX + Vector3(x0, y[0], 0), Vector3(2.6, 0, 0), Vector3(0, y[1] - y[0], 0), 2.6)
		for y in [[1.0, 2.9], [4.6, 6.5]]:
			if porta and y[0] < 2: continue
			n._quad(st, EX + Vector3(x0, y[0], 0), Vector3(.55, 0, 0), Vector3(0, 1.9, 0), 2.6); n._quad(st, EX + Vector3(x0 + 2.05, y[0], 0), Vector3(.55, 0, 0), Vector3(0, 1.9, 0), 2.6)
			r.call(Vector3(1.5, 1.9, .02), Vector3(x0 + 1.3, y[0] + .95, -.22), frio); r.call(Vector3(1.6, .08, .35), Vector3(x0 + 1.3, y[0] - .02, .02), parede)
			for q in [-.36, .36]: r.call(Vector3(.045, 1.9, .06), Vector3(x0 + 1.3 + q, y[0] + .95, -.18), parede)
			r.call(Vector3(1.5, .045, .06), Vector3(x0 + 1.3, y[0] + 1.15, -.18), parede)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = parede; n.add_child(mi)
	r.call(Vector3(32, .5, 1.1), Vector3(0, 8.4, .1), parede); r.call(Vector3(7.0, .35, 3.2), Vector3(0, 3.35, 1.5), parede)
	for x in [-3.1, -1.75, 1.75, 3.1]: var c := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = .19; cy.bottom_radius = .22; cy.height = 3.2; c.mesh = cy; c.material_override = parede; c.position = EX + Vector3(x, 1.6, 2.7); n.add_child(c)
	for i in 3: r.call(Vector3(7.4, .14, 3.4 - i * .4), Vector3(0, .07 + i * .13, 1.6 - i * .2), parede)
	for q in [[Vector3(1.3, 2.9, .3), Vector3(-1.95, 1.45, -.1)], [Vector3(1.3, 2.9, .3), Vector3(1.95, 1.45, -.1)], [Vector3(2.7, .5, .3), Vector3(0, 2.72, -.1)], [Vector3(6.4, .9, .12), Vector3(0, 4.1, .54)]]: r.call(q[0], q[1], parede)
	var breu := StandardMaterial3D.new(); breu.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; breu.albedo_color = Color.BLACK; breu.disable_fog = true; r.call(Vector3(3, 3, .05), Vector3(0, 1.5, -.95), breu)
	for s in [-1, 1]:
		var p := Porta.new(); p.position = EX + Vector3(-1.1 * s, .40, -.05); p.rotation.y = 0 if s > 0 else PI; n.add_child(p); p.montar(n.mat("rusty_painted_metal", Color(.45, .28, .22), .6), n.mat("rusty_metal_02")); _folhas.append(p)
	n._texto("FACULDADE", EX + Vector3(0, 3.88, 3.02), 0, 200, Color(.50, .47, .40), .0036)
	var jan := OmniLight3D.new(); jan.light_color = Color(1, .16, .05); jan.light_energy = 3; jan.omni_range = 5; jan.position = EX + Vector3(6.5, 5.6, .5); n.add_child(jan); var vm := StandardMaterial3D.new(); vm.emission_enabled = true; vm.emission = Color(1, .13, .03); vm.emission_energy_multiplier = 1.6; r.call(Vector3(1.48, 1.88, .02), Vector3(6.5, 5.55, -.20), vm); n._piscam.append({"l": jan, "m": vm, "e": 3.0, "p": .5, "t": 0.0, "on": true})
	for v in [["street_lamp_01", Vector3(-5.5, 0, 9), 90], ["dead_tree_trunk", Vector3(7.5, 0, 6), 40], ["covered_car", Vector3(-9.5, 0, 6), 70], ["trashbag", Vector3(4.2, 0, 3.9), 20], ["metal_trash_can", Vector3(4.9, 0, 3.6), 0]]: n.por(v[0], EX + v[1], v[2], "metal_trash_can_rust" if v[0] == "metal_trash_can" else "", false)
	var pl := SpotLight3D.new(); pl.position = EX + Vector3(-5.0, 5.4, 9); pl.rotation.x = -PI / 2; pl.spot_angle = 52; pl.spot_range = 9; pl.light_energy = 9; pl.light_color = Color(1, .72, .40); pl.shadow_enabled = true; n.add_child(pl); n._piscam.append({"l": pl, "m": StandardMaterial3D.new(), "e": 9.0, "p": .3, "t": 0.0, "on": true})
	var lua := DirectionalLight3D.new(); lua.rotation = Vector3(-.75, -.7, 0); lua.light_color = Color(.50, .64, 1); lua.light_energy = .34; lua.shadow_enabled = true; lua.name = "Lua"; n.add_child(lua)
	_raio = DirectionalLight3D.new(); _raio.rotation = Vector3(-.6, .8, 0); _raio.light_color = Color(.8, .88, 1); _raio.light_energy = 0; _raio.shadow_enabled = true; n.add_child(_raio)
	return {"folhas": _folhas, "raio": _raio}
static func _placa_uv(n, p: Vector3, m: Material) -> void:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); n._quad(s, p + Vector3(-3, 0, 3), Vector3(6, 0, 0), Vector3(0, 0, -6), 3.0); var i := MeshInstance3D.new(); i.mesh = s.commit(); i.material_override = m; n.add_child(i)
