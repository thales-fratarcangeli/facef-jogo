class_name Malhas
## Peças com cantos arredondados e peças de torno, no lugar de caixas e canos retos.
static var _guarda := {}
static func caixa(t: Vector3, raio := -1.0) -> ArrayMesh:
	var m := minf(t.x, minf(t.y, t.z)); var r := raio if raio > 0 else clampf(m * .22, .001, .035); r = minf(r, m * .499)
	var ch := [t, snappedf(r, .0001)]; if _guarda.has(ch): return _guarda[ch]
	var h := t / 2; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var passos := [0.0, .29, 1.0] if r < .06 else [0.0, .10, .35, .65, 1.0]
	for eixo in 3: for s in [-1.0, 1.0]:
		var a := (eixo + 1) % 3; var b := (eixo + 2) % 3; var cs := []
		for k in [a, b]: var c := []; for q in passos: c.append(-h[k] + r * q)
		for k in [a, b]:
			var c := []; for q in passos: c.append(-h[k] + r * q)
			for q in range(passos.size() - 1, -1, -1): c.append(h[k] - r * passos[q])
			cs.append(c)
		var ps := []; var ns := []
		for u in cs[0]:
			var lp := []; var ln := []
			for v in cs[1]: var p := Vector3.ZERO; p[eixo] = h[eixo] * s; p[a] = u; p[b] = v; var d := p.clamp(-(h - Vector3.ONE * r), h - Vector3.ONE * r); var n := (p - d).normalized(); ln.append(n); lp.append(d + n * r)
			ps.append(lp); ns.append(ln)
		for i in ps.size() - 1: for j in ps[0].size() - 1:
			var q := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]; if s > 0: q.reverse()
			for w in q: st.set_normal(ns[w[0]][w[1]]); st.set_uv(Vector2((cs[0][w[0]] + h[a]) / t[a], (cs[1][w[1]] + h[b]) / t[b])); st.add_vertex(ps[w[0]][w[1]])
	st.index(); st.generate_tangents(); var malha := st.commit(); _guarda[ch] = malha; return malha
static func torno(perfil: Array, lados := 14) -> ArrayMesh:
	## Gira um perfil [raio, altura, tom] em volta de Y (garrafas, latas).
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in perfil.size() - 1:
		var a: Array = perfil[i]; var b: Array = perfil[i + 1]; var inc := Vector2(b[1] - a[1], a[0] - b[0]).normalized()
		for k in lados:
			var g0 := TAU * k / lados; var g1 := TAU * (k + 1) / lados
			for w in [[a, g0], [b, g1], [b, g0], [a, g0], [a, g1], [b, g1]]: var tom: float = a[2]; st.set_color(Color(tom, tom, tom)); st.set_normal(Vector3(cos(w[1]) * inc.x, inc.y, sin(w[1]) * inc.x).normalized()); st.add_vertex(Vector3(cos(w[1]) * w[0][0], w[0][1], sin(w[1]) * w[0][0]))
	st.index(); return st.commit()
