class_name Comida
## Kit médico de cada personagem, modelado por torneamento. Origem = ponto onde a mão segura.
const BASE := {"china": .045, "apu": .035, "positanga": .115, "liro": .012, "ceo": .035, "talao": .05}
const CASCA := """shader_type spatial;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
void fragment() {
	float fio = texture(ruido, vec2(UV.x * 5.0, UV.y * .25)).r; float man = texture(ruido, UV * vec2(1.0, .7) + .3).r;
	float topo = smoothstep(.70, .98, UV.y + (fio - .5) * .35) + smoothstep(.22, .02, UV.y + (fio - .5) * .2) * .7;
	vec3 c = mix(vec3(.42, .012, .010), vec3(.58, .05, .018), fio); c = mix(c, vec3(.62, .40, .06), clamp(topo + smoothstep(.45, 1.0, man) * .22, 0.0, .85));
	float pinta = smoothstep(.72, .95, texture(ruido, UV * vec2(9.0, 5.0)).r); ALBEDO = mix(c, vec3(.70, .48, .22), pinta * .5);
	ROUGHNESS = .20 + man * .12; SPECULAR = .6; CLEARCOAT = .5; CLEARCOAT_ROUGHNESS = .15;
}"""
static func mat(c: Color, rug := .7, metal := 0.0, trans := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rug; m.metallic = metal
	if trans: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
## perfil: pares [raio, altura] de baixo para cima. gomos: ondulação ao redor. rugas: irregularidade.
static func torno(perfil: Array, m: Material, gomos := 0, fundo := 0.0, rugas := 0.0) -> MeshInstance3D:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 40; var pts := []
	var ruido := FastNoiseLite.new(); ruido.frequency = 14.0; ruido.seed = perfil.size()
	for p in perfil:
		var l := []
		for i in N + 1:
			var a := TAU * i / N; var r: float = p[0]
			if gomos > 0: r *= 1.0 - fundo * pow(absf(cos(a * gomos * .5)), 6.0)
			var q := Vector3(cos(a) * r, p[1], sin(a) * r)
			if rugas > 0: q += Vector3(q.x, 0, q.z).normalized() * ruido.get_noise_3dv((q if i < N else Vector3(r, p[1], 0)) * 6) * rugas
			l.append(q)
		pts.append(l)
	for k in pts.size() - 1: for i in N: for v in [[k, i], [k + 1, i + 1], [k + 1, i], [k, i], [k, i + 1], [k + 1, i + 1]]: s.set_uv(Vector2(float(v[1]) / N, float(v[0]) / pts.size())); s.add_vertex(pts[v[0]][v[1]])
	s.index(); s.generate_normals(); var i := MeshInstance3D.new(); i.mesh = s.commit(); i.material_override = m; return i
static func _bola(p: Vector3, r: Vector3, m: Material, g := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var e := SphereMesh.new(); e.radius = 1; e.height = 2; e.radial_segments = 20; e.rings = 10; i.mesh = e; i.scale = r; i.position = p; i.rotation = g; i.material_override = m; return i
static func garrafa(cor: Color, liquido := Color(0, 0, 0, 0)) -> Node3D:
	var n := Node3D.new()
	if liquido.a > 0: n.add_child(torno([[0, -.112], [.030, -.112], [.030, .045], [.0125, .100], [.0115, .126], [0, .127]], mat(liquido, .25)))
	n.add_child(torno([[0, -.115], [.030, -.115], [.034, -.108], [.034, .045], [.029, .068], [.014, .100], [.013, .135], [.016, .136], [.016, .148], [0, .149]], mat(cor, .10, 0.0, cor.a < 1)))
	n.add_child(torno([[.0170, .130], [.0170, .152], [0, .153]], mat(Color(.75, .74, .70) if liquido.a > 0 else Color(.10, .09, .08), .4))); return n
static func modelo(id: String) -> Node3D:
	var n := Node3D.new(); var volta := randi(); seed(id.hash())
	match id:
		"china": # coxinha dourada no guardanapo
			var m := mat(Color(.62, .30, .075), .82); n.add_child(torno([[0, -.045], [.026, -.043], [.041, -.028], [.045, -.006], [.040, .018], [.027, .042], [.013, .064], [.004, .080], [0, .083]], m, 0, 0.0, .005))
			for i in 90: var a := randf() * TAU; var y := randf_range(-.035, .055); var r := lerpf(.044, .012, clampf((y + .005) / .07, 0, 1)); n.add_child(_bola(Vector3(cos(a) * r, y, sin(a) * r), Vector3.ONE * randf_range(.0012, .0028), mat(Color(.72, .40, .12), .9)))
			n.add_child(torno([[.040, -.050], [.050, -.030], [.056, -.002]], mat(Color(.78, .77, .73), .95), 9, .12)); (n.get_child(-1) as MeshInstance3D).material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
		"apu": # pote de arroz
			n.add_child(torno([[0, -.035], [.034, -.035], [.036, -.028], [.056, .000], [.066, .034], [.062, .034], [.050, .002], [0, -.010]], mat(Color(.14, .26, .50), .18))); n.add_child(torno([[.061, .024], [.052, .040], [.030, .053], [0, .057]], mat(Color(.74, .72, .66), .7), 0, 0.0, .004))
			var g := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var e := CapsuleMesh.new(); e.radius = .0014; e.height = .0085; e.radial_segments = 6; e.rings = 2; e.material = mat(Color(.86, .84, .78), .45); mm.mesh = e; mm.instance_count = 420
			for i in 420: var a := randf() * TAU; var u := sqrt(randf()); mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(randf() * 3, randf() * 3, randf() * 3)), Vector3(cos(a) * u * .058, .026 + .032 * sqrt(1 - u * u * .92) + randf() * .002, sin(a) * u * .058)))
			g.multimesh = mm; n.add_child(g)
		"positanga": n.add_child(garrafa(Color(.75, .85, .88, .38), Color(.90, .89, .85)))
		"liro": # ovo frito no prato
			n.add_child(torno([[0, -.012], [.050, -.012], [.088, .004], [.086, .007], [.050, -.007], [0, -.007]], mat(Color(.55, .55, .53), .2))); var cl := torno([[.066, -.004], [.064, .001], [.050, .003], [.030, .004], [0, .005]], mat(Color(.86, .84, .78), .28), 7, .16, .004); n.add_child(cl)
			n.add_child(torno([[.0665, -.005], [.067, -.002], [.063, .0012]], mat(Color(.36, .17, .05), .6), 7, .16, .004)); n.add_child(_bola(Vector3(.006, .006, -.004), Vector3(.023, .015, .023), mat(Color(.90, .42, .015), .12)))
			for i in 24: n.add_child(_bola(Vector3(randf_range(-.04, .04), .0065, randf_range(-.04, .04)), Vector3.ONE * .0009, mat(Color(.03, .025, .02), .9)))
		"ceo": # maçã vermelha, com cabinho e folha
			var sh := Shader.new(); sh.code = CASCA; var pele := ShaderMaterial.new(); pele.shader = sh; pele.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png"))
			n.add_child(torno([[0, -.026], [.006, -.029], [.014, -.0345], [.022, -.0350], [.031, -.029], [.0385, -.017], [.0425, -.002], [.0435, .010], [.0415, .022], [.036, .032], [.028, .0375], [.019, .0385], [.011, .0350], [.005, .0285], [0, .025]], pele, 5, .035, .0012))
			var cabo := torno([[.0016, .024], [.0014, .036], [.0015, .048], [.0024, .053], [0, .054]], mat(Color(.16, .09, .04), .85)); cabo.rotation = Vector3(.10, 0, -.16); n.add_child(cabo)
			n.add_child(_bola(Vector3(.024, .050, .004), Vector3(.018, .0011, .0085), mat(Color(.10, .24, .035), .45), Vector3(.25, .2, .32))); n.add_child(_bola(Vector3(0, -.0275, 0), Vector3(.0045, .003, .0045), mat(Color(.10, .07, .03), .95)))
		_: # abóbora
			n.add_child(torno([[0, -.040], [.022, -.046], [.048, -.038], [.066, -.016], [.070, .006], [.062, .028], [.042, .044], [.018, .046], [0, .038]], mat(Color(.72, .25, .025), .42), 11, .16)); var h := torno([[.013, .036], [.009, .050], [.008, .064], [.011, .072], [0, .074]], mat(Color(.17, .19, .07), .85), 5, .25); h.rotation.z = .16; n.add_child(h)
	seed(volta); return n
