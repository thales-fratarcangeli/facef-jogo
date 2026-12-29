extends SceneTree
# Multidão leve: cada pessoa vira uma malha só, com a cor nos vértices e o peso de pernas e braços em UV/UV2. --headless --path . --script ferramentas/montar_multidao.gd
const ALVO := 1300
func _init() -> void:
	for n in 4:
		var id := "povo%d" % (n + 1); var m: Mesh = load("res://assets/gente/%s.res" % id); var inf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gente/%s.json" % id))
		var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var U := PackedVector2Array(); var W := PackedVector2Array(); var I := PackedInt32Array()
		for s in m.get_surface_count():
			var nome: String = m.surface_get_name(s); if nome in ["olho", "sobrancelha", "cilio", "dente"]: continue
			var a := m.surface_get_arrays(s); var im: Image = (load("res://assets/gente/" + inf.mats[nome].cor) as Texture2D).get_image(); if im.is_compressed(): im.decompress()
			var ba := V.size(); var v: PackedVector3Array = a[0]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var bo: PackedInt32Array = a[Mesh.ARRAY_BONES]; var pw: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; V.append_array(v); N.append_array(a[1])
			for i in v.size():
				var q := uv[i]; var c := im.get_pixel(clampi(int(fposmod(q.x, 1.0) * im.get_width()), 0, im.get_width() - 1), clampi(int(fposmod(q.y, 1.0) * im.get_height()), 0, im.get_height() - 1)).srgb_to_linear()
				if nome == "camisa" and v[i].z > .02 and Vector2(v[i].x, v[i].y - 1.30).length() < .075: c = Color(.75, .48, .03)
				C.append(Color(c.r * .55, c.g * .55, c.b * .55)); var p := [0.0, 0.0, 0.0, 0.0, 0.0]
				for k in 4: var o := bo[i * 4 + k]; var w := pw[i * 4 + k]; if o >= 11 and o <= 16: p[0] += w; p[1] += w if o not in [11, 14] else 0.0
				for k in 4: var o := bo[i * 4 + k]; var w := pw[i * 4 + k]; if o >= 5 and o <= 10: p[2] += w; p[3] += w if o not in [5, 8] else 0.0
				var l := 1.0 if v[i].x >= 0 else -1.0; U.append(Vector2(p[0] * l, p[1])); W.append(Vector2(p[2] * l, p[3]))
			for i in a[Mesh.ARRAY_INDEX]: I.append(i + ba)
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[0] = V; ar[1] = N; ar[Mesh.ARRAY_COLOR] = C; ar[Mesh.ARRAY_TEX_UV] = U; ar[Mesh.ARRAY_TEX_UV2] = W; ar[Mesh.ARRAY_INDEX] = I
		var im2 := ImporterMesh.new(); im2.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar); im2.generate_lods(80, 60, []); var J := I
		for k in im2.get_surface_lod_count(0): var x := im2.get_surface_lod_indices(0, k); if x.size() / 3 >= ALVO * .55: J = x
		# só os vértices que sobraram
		var mapa := {}; var F := []; F.resize(Mesh.ARRAY_MAX); F[0] = PackedVector3Array(); F[1] = PackedVector3Array(); F[Mesh.ARRAY_COLOR] = PackedColorArray(); F[Mesh.ARRAY_TEX_UV] = PackedVector2Array(); F[Mesh.ARRAY_TEX_UV2] = PackedVector2Array(); F[Mesh.ARRAY_INDEX] = PackedInt32Array(); var vv := PackedVector3Array(); var nn := PackedVector3Array(); var cc := PackedColorArray(); var uu := PackedVector2Array(); var ww := PackedVector2Array(); var ii := PackedInt32Array()
		for i in J:
			if not mapa.has(i): mapa[i] = vv.size(); vv.append(V[i]); nn.append(N[i]); cc.append(C[i]); uu.append(U[i]); ww.append(W[i])
			ii.append(mapa[i])
		# cartaz ou bandeira na mão direita (o lado -x)
		var co := Vector3(inf.ossos[9][2][0], inf.ossos[9][2][1], inf.ossos[9][2][2]); var caixa := func(p: Vector3, t: Vector3, c: Color):
			var b := BoxMesh.new(); b.size = t; var q := b.surface_get_arrays(0); var z := vv.size(); for i in q[0].size(): vv.append(q[0][i] + p); nn.append(q[1][i]); cc.append(c); uu.append(Vector2.ZERO); ww.append(Vector2(-1, 1))
			for i in q[Mesh.ARRAY_INDEX]: ii.append(i + z)
		if n != 3: caixa.call(co + Vector3(0, -.75, .05), Vector3(.03, 1.2 if n != 1 else 1.7, .03), Color(.18, .11, .05))
		if n in [0, 2]: caixa.call(co + Vector3(0, -1.42, .05), Vector3(.72, .48, .02), Color(.62, .60, .52) if n == 0 else Color(.42, .010, .012)); caixa.call(co + Vector3(0, -1.42, .05), Vector3(.52, .06, .03), Color(.42, .01, .01) if n == 0 else Color(.8, .6, .1))
		if n == 1: caixa.call(co + Vector3(.52, -1.38, .05), Vector3(1.0, .62, .012), Color(.42, .008, .010)); caixa.call(co + Vector3(.45, -1.38, .05), Vector3(.2, .2, .02), Color(.75, .5, .03))
		F[0] = vv; F[1] = nn; F[Mesh.ARRAY_COLOR] = cc; F[Mesh.ARRAY_TEX_UV] = uu; F[Mesh.ARRAY_TEX_UV2] = ww; F[Mesh.ARRAY_INDEX] = ii
		var fim := ArrayMesh.new(); fim.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, F); print(id, " ", ii.size() / 3, " tri ", ResourceSaver.save(fim, "res://assets/gente/multidao%d.res" % (n + 1), ResourceSaver.FLAG_COMPRESS))
	quit()
