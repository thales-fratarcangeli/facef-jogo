class_name Espada
## Katana de verdade: lâmina curva com vinco e fio claro, guarda dourada e cabo trançado. O cabo fica na origem e a ponta para +Y; o fio olha para -Z.
const COMPR := .74
static var _malha: ArrayMesh
static func _lamina() -> ArrayMesh:
	if _malha: return _malha
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); s.set_smooth_group(-1); var n := 26; var secs := []
	for i in n + 1:
		var t := i / float(n); var y := .165 + COMPR * t; var curva := .050 * t * t; var larg := lerpf(.031, .023, t); var esp := lerpf(.0036, .0024, t)
		if t > .93: var k := (t - .93) / .07; larg *= 1.0 - k * .93; curva += .006 * k; esp *= 1.0 - k * .8
		var z := curva # dorso para trás (+Z), fio para a frente (-Z)
		secs.append([Vector3(0, y, z), Vector3(esp, y, z - larg * .38), Vector3(esp * .62, y, z - larg * .74), Vector3(0, y + (.010 if t > .93 else 0.0), z - larg), Vector3(-esp * .62, y, z - larg * .74), Vector3(-esp, y, z - larg * .38)])
	for i in n: for k in 6:
		var a: Vector3 = secs[i][k]; var b: Vector3 = secs[i][(k + 1) % 6]; var c: Vector3 = secs[i + 1][(k + 1) % 6]; var d: Vector3 = secs[i + 1][k]; var fio: bool = k in [2, 3]
		for p in [a, c, b, a, d, c]: s.set_color(Color(1, 1, 1) if fio else Color(.55, .57, .62)); s.add_vertex(p)
	s.generate_normals(); _malha = s.commit(); return _malha
static func modelo() -> Node3D:
	var r := Node3D.new(); var pc := func(m: Mesh, p: Vector3, mat: Material, rot := Vector3.ZERO, esc := Vector3.ONE): var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mat; i.position = p; i.rotation = rot; i.scale = esc; r.add_child(i)
	var m := func(c: Color, rug: float, met: float) -> StandardMaterial3D: var x := StandardMaterial3D.new(); x.albedo_color = c; x.roughness = rug; x.metallic = met; return x
	var aco: StandardMaterial3D = m.call(Color(.95, .97, 1), .16, .85); aco.vertex_color_use_as_albedo = true; aco.emission_enabled = true; aco.emission = Color(.30, .38, .52); aco.emission_energy_multiplier = .22; aco.cull_mode = BaseMaterial3D.CULL_DISABLED
	var preto: Material = m.call(Color(.02, .018, .02), .7, 0.0); var fita: Material = m.call(Color(.34, .012, .014), .75, 0.0); var ouro: Material = m.call(Color(.80, .56, .20), .28, 1.0)
	pc.call(_lamina(), Vector3.ZERO, aco); var cil := func(a: float, h: float) -> CylinderMesh: var c := CylinderMesh.new(); c.top_radius = a; c.bottom_radius = a; c.height = h; c.radial_segments = 24; return c
	pc.call(cil.call(.0145, .27), Vector3(0, .012, 0), preto, Vector3.ZERO, Vector3(.82, 1, 1.12)); pc.call(cil.call(.0165, .014), Vector3(0, -.125, 0), ouro, Vector3.ZERO, Vector3(.85, 1, 1.15)); pc.call(cil.call(.0165, .012), Vector3(0, .142, 0), ouro, Vector3.ZERO, Vector3(.85, 1, 1.15))
	pc.call(cil.call(.038, .006), Vector3(0, .152, 0), ouro); pc.call(cil.call(.033, .0075), Vector3(0, .152, 0), preto); pc.call(cil.call(.0135, .022), Vector3(0, .166, -.010), ouro, Vector3.ZERO, Vector3(.45, 1, 1.25))
	var tr := TorusMesh.new(); tr.inner_radius = .0128; tr.outer_radius = .0172; tr.rings = 20; tr.ring_segments = 6
	for k in 9: for l in [-.42, .42]: pc.call(tr, Vector3(0, -.105 + k * .028, 0), fita, Vector3(l, 0, 0), Vector3(.86, .9, 1.10))
	return r
