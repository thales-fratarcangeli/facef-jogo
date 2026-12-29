class_name Cidade
## Prédios de cidade montados peça por peça: janelas recuadas com cômodos atrás do vidro, sacadas, lojas, toldos e telhado.
const LOJAS := [["FARMÁCIA", Color(.10, .75, .25)], ["PADARIA", Color(1, .55, .12)], ["BAR DO WILSON", Color(1, .12, .06)], ["LAN HOUSE", Color(.20, .45, 1)], ["PASTELARIA", Color(1, .80, .10)], ["XEROX 10 CENTAVOS", Color(.75, .85, 1)], ["AÇAÍ", Color(.55, .12, .90)], ["LOTÉRICA", Color(.15, .55, 1)], ["PAGUE SEU BOLETO", Color(1, .20, .10)], ["ACADEMIA", Color(1, .35, .05)], ["ÓTICA", Color(.4, .9, 1)], ["PENSÃO", Color(1, .65, .30)]]
const PEDRAS := [["worn_plaster_wall", Color(.56, .50, .40)], ["painted_brick", Color(.55, .36, .28)], ["concrete_wall_006", Color(.52, .52, .50)], ["worn_plaster_wall", Color(.40, .48, .50)], ["rough_plaster_broken", Color(.58, .42, .34)], ["painted_brick", Color(.42, .42, .42)], ["cracked_concrete_wall", Color(.55, .53, .46)], ["worn_plaster_wall", Color(.54, .34, .28)]]
var nivel; var _v := {}; var _ru := RandomNumberGenerator.new(); var _mats := {}; var _T := Transform3D()
static func fixo(nivel_, tex: String, tom: Color, suj := .7, umi := 0.0) -> ShaderMaterial:
	var m: ShaderMaterial = nivel_.mat(tex, tom, suj, umi).duplicate(); m.set_shader_parameter("preso", 1.0); return m
func _init(n) -> void:
	nivel = n; var c := func(cor: Color, r: float, me := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = cor; m.roughness = r; m.metallic = me; return m
	for i in PEDRAS.size(): _mats["pedra%d" % i] = fixo(n, PEDRAS[i][0], PEDRAS[i][1], .75)
	_mats.moldura = fixo(n, "concrete_wall_006", Color(.66, .64, .60), .6); _mats.ferro = c.call(Color(.028, .028, .032), .45, .6); _mats.aluminio = c.call(Color(.40, .41, .42), .35, .8); _mats.chapa = fixo(n, "rusty_painted_metal", Color(.42, .46, .50), .6); _mats.caixa = c.call(Color(.10, .22, .42), .55); _mats.branco = c.call(Color(.55, .55, .52), .6); _mats.toldo = c.call(Color(.32, .035, .03), .9); _mats.toldo2 = c.call(Color(.03, .13, .09), .9)
	var v := ShaderMaterial.new(); v.shader = load("res://shaders/janela.gdshader"); v.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); _mats.vidro = v
func _pega(m: String) -> Array:
	if not _v.has(m): _v[m] = [PackedVector3Array(), PackedVector3Array(), PackedFloat32Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
	return _v[m]
func q(m: String, o: Vector3, u: Vector3, v: Vector3, cor := Color.WHITE, vidro := false) -> void:
	## Retângulo de frente: o = canto de baixo à esquerda, u = direita, v = cima.
	var a := _pega(m); o = _T * o; u = _T.basis * u; v = _T.basis * v; var n := u.cross(v).normalized(); var t := u.normalized(); var vd := v.normalized(); var b: int = a[0].size()
	for p in [[0, 0], [0, 1], [1, 1], [1, 0]]: var w: Vector3 = o + u * p[0] + v * p[1]; a[0].append(w); a[1].append(n); a[2].append_array([t.x, t.y, t.z, 1.0]); a[3].append(Vector2(p[0], 1 - p[1]) if vidro else Vector2(w.dot(t), -w.dot(vd)) / 2.2); a[4].append(cor)
	for i in [0, 1, 2, 0, 2, 3]: a[5].append(b + i)
func cx(m: String, c: Vector3, t: Vector3) -> void:
	## Caixa pelo centro da base de trás não: pelo centro. Sem a face de trás, que nunca aparece.
	var h := t / 2; var e := c - h; var d := c + h
	q(m, Vector3(e.x, e.y, d.z), Vector3(t.x, 0, 0), Vector3(0, t.y, 0)); q(m, Vector3(d.x, e.y, d.z), Vector3(0, 0, -t.z), Vector3(0, t.y, 0)); q(m, Vector3(e.x, e.y, e.z), Vector3(0, 0, t.z), Vector3(0, t.y, 0)); q(m, Vector3(e.x, d.y, d.z), Vector3(t.x, 0, 0), Vector3(0, 0, -t.z)); q(m, Vector3(e.x, e.y, e.z), Vector3(t.x, 0, 0), Vector3(0, 0, t.z))
func _janela(m: String, x: float, y: float, w: float, h: float, simples := false) -> void:
	## Vão recuado na parede, com vidro, caixilho e peitoril. A parede em volta é feita em _face.
	var f := .20; var ac := _ru.randf() < .46; q("vidro", Vector3(x, y, -f), Vector3(w, 0, 0), Vector3(0, h, 0), Color(_ru.randf(), _ru.randf_range(.45, 1.0) if ac else 0.0, w / 8, h / 8), true)
	q(m, Vector3(x, y, -f), Vector3(0, 0, f), Vector3(0, h, 0)) if false else q(m, Vector3(x, y, 0), Vector3(0, 0, -f), Vector3(0, h, 0)); q(m, Vector3(x + w, y, -f), Vector3(0, 0, f), Vector3(0, h, 0)); q(m, Vector3(x, y + h, -f), Vector3(w, 0, 0), Vector3(0, 0, f)); q("moldura", Vector3(x, y, 0), Vector3(w, 0, 0), Vector3(0, 0, -f))
	if simples: return
	cx("moldura", Vector3(x + w / 2, y - .05, .05), Vector3(w + .24, .09, .16)); for k in [0.0, .5, 1.0]: cx("aluminio", Vector3(x + w * k, y + h / 2, -f + .02), Vector3(.05, h, .05))
	for k in [0.0, .62, 1.0]: cx("aluminio", Vector3(x + w / 2, y + h * k, -f + .02), Vector3(w, .05, .05))
func _face(m: String, larg: float, alt0: float, andares: int, pe: float, vaos: int, estilo: int, frente: bool) -> void:
	var passo := larg / vaos; var wj: float = [1.25, 1.7, .95, 2.1][estilo]; wj = minf(wj, passo - .5); var hj: float = [1.45, 1.3, 1.75, 1.5][estilo]
	for a in andares:
		var y := alt0 + a * pe; var pj := y + (pe - hj) * .55
		q(m, Vector3(0, y, 0), Vector3(larg, 0, 0), Vector3(0, pj - y, 0)); q(m, Vector3(0, pj + hj, 0), Vector3(larg, 0, 0), Vector3(0, y + pe - pj - hj, 0)); var x := 0.0
		for v in vaos:
			var xj := passo * v + (passo - wj) / 2; q(m, Vector3(x, pj, 0), Vector3(xj - x, 0, 0), Vector3(0, hj, 0)); x = xj + wj; _janela(m, xj, pj, wj, hj, not frente)
			if not frente: continue
			if estilo in [0, 3] and v % 2 == (0 if estilo == 0 else 1): # sacada com gradil
				var c := xj + wj / 2; cx("moldura", Vector3(c, y + .06, .50), Vector3(wj + .9, .14, 1.0)); cx("ferro", Vector3(c, y + 1.08, .97), Vector3(wj + .9, .05, .05)); for l in [-1, 1]: cx("ferro", Vector3(c + l * (wj + .86) / 2, y + 1.08, .5), Vector3(.05, .05, .95))
				for k in int((wj + .9) / .20) + 1: cx("ferro", Vector3(c - (wj + .86) / 2 + k * .20, y + .60, .97), Vector3(.022, .95, .022))
			elif _ru.randf() < .28: cx("branco", Vector3(xj + wj + .1 - .5, pj - .38, .20), Vector3(.78, .50, .34)); cx("ferro", Vector3(xj + wj - .4, pj - .38, .372), Vector3(.40, .40, .01)) # ar-condicionado
		q(m, Vector3(x, pj, 0), Vector3(larg - x, 0, 0), Vector3(0, hj, 0))
		if frente and estilo != 2: cx("moldura", Vector3(larg / 2, y, .04), Vector3(larg, .16, .10))
	if frente and estilo == 2: for v in vaos + 1: cx("moldura", Vector3(clampf(passo * v, .15, larg - .15), alt0 + andares * pe / 2, .07), Vector3(.30, andares * pe, .16))
func predio(sem: int, larg: float, andares: int, fundo := 10.0) -> Node3D:
	## A fachada fica em z = 0 e olha para +z; x vai de -larg/2 a larg/2.
	_ru.seed = 900 + sem; _v = {}; var m := "pedra%d" % (sem % PEDRAS.size()); var estilo := sem % 4; var pe := 3.1; var t0 := 4.0; var no := Node3D.new(); var alt := t0 + andares * pe; var vaos := maxi(2, int(larg / [2.9, 3.3, 2.0, 3.6][estilo])); var base := Transform3D(Basis(), Vector3(-larg / 2, 0, 0)); _T = base
	# Térreo: lojas, portas de enrolar e a entrada do prédio
	var n := maxi(2, int(larg / 4.6)); var w := larg / n; q(m, Vector3(0, 3.15, 0), Vector3(larg, 0, 0), Vector3(0, t0 - 3.15, 0)); cx("moldura", Vector3(larg / 2, t0 - .06, .16), Vector3(larg, .20, .36))
	for k in n + 1: var xp := clampf(k * w, .2, larg - .2); cx(m, Vector3(xp, 1.6, -.02), Vector3(.44, 3.2, .30))
	for k in n:
		var x := k * w + .2; var l := w - .4; var tipo := (sem + k) % 3; q("ferro", Vector3(x, 0, -.35), Vector3(l, 0, 0), Vector3(0, 3.2, 0))
		if tipo == 0: # porta de enrolar, com as lâminas
			for j in 21: cx("chapa", Vector3(x + l / 2, .08 + j * .145, -.20), Vector3(l, .10, .05))
		elif tipo == 1: # vitrine acesa
			q("vidro", Vector3(x, .45, -.22), Vector3(l, 0, 0), Vector3(0, 2.6, 0), Color(_ru.randf(), 1.0, l / 8, 2.6 / 8), true); cx(m, Vector3(x + l / 2, .22, -.15), Vector3(l, .45, .2)); for j in 4: cx("aluminio", Vector3(x + l * j / 3.0, 1.75, -.20), Vector3(.06, 2.6, .06))
			cx("aluminio", Vector3(x + l / 2, 2.45, -.20), Vector3(l, .06, .06)); for j in 6: var tp := j / 6.0; cx("toldo" if sem % 2 else "toldo2", Vector3(x + l / 2, 3.12 - tp * .55, .08 + tp * 1.15), Vector3(l, .035, .24))
		else: # entrada do prédio
			for j in 2: cx("moldura", Vector3(x + l / 2, .08 + j * .14, .22 - j * .20), Vector3(l, .15, .4))
			q("vidro", Vector3(x + l * .2, .3, -.24), Vector3(l * .6, 0, 0), Vector3(0, 2.4, 0), Color(_ru.randf(), .7, l * .6 / 8, 2.4 / 8), true); for j in 9: cx("ferro", Vector3(x + l * (.2 + j * .075), 1.5, -.18), Vector3(.03, 2.4, .03))
			q(m, Vector3(x, .0, -.21), Vector3(l * .2, 0, 0), Vector3(0, 3.2, 0)); q(m, Vector3(x + l * .8, 0, -.21), Vector3(l * .2, 0, 0), Vector3(0, 3.2, 0))
		if tipo < 2: # letreiro
			var lj: Array = LOJAS[(sem * 5 + k * 3) % LOJAS.size()]; var ap: bool = _ru.randf() < .18; cx("ferro", Vector3(x + l / 2, 3.52, .10), Vector3(l * .94, .62, .16)); var t := Label3D.new(); t.text = lj[0]; t.font_size = 96; t.pixel_size = minf(.0048, l * .86 / (String(lj[0]).length() * 58.0)); t.modulate = (lj[1] as Color) * (.18 if ap else 1.7); t.outline_size = 0; t.shaded = false; t.position = _T * Vector3(x + l / 2, 3.52, .20); t.visibility_range_end = 70; no.add_child(t)
			if not ap and k == 0 and Jogo.op.qualidade > 0: var lz := OmniLight3D.new(); lz.light_color = lj[1]; lz.light_energy = 1.6; lz.omni_range = 6.5; lz.position = _T * Vector3(x + l / 2, 3.0, 1.6); lz.distance_fade_enabled = true; lz.distance_fade_begin = 38; lz.distance_fade_length = 14; no.add_child(lz)
	_face(m, larg, t0, andares, pe, vaos, estilo, true)
	# Lados e fundo
	for l in [[Transform3D(Basis(Vector3.UP, PI / 2), Vector3(larg / 2, 0, 0)), 0], [Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-larg / 2, 0, -fundo)), 1]]:
		_T = l[0]; q(m, Vector3.ZERO, Vector3(fundo, 0, 0), Vector3(0, t0, 0)); _face(m, fundo, t0, andares, pe, 3, estilo, false)
	_T = base; q(m, Vector3(larg, 0, -fundo), Vector3(-larg, 0, 0), Vector3(0, alt, 0)); q("moldura", Vector3(0, alt, 0), Vector3(larg, 0, 0), Vector3(0, 0, -fundo))
	# Platibanda e telhado
	cx("moldura", Vector3(larg / 2, alt + .06, .12), Vector3(larg + .3, .26, .60)); cx("moldura", Vector3(larg / 2, alt - .28, .06), Vector3(larg + .1, .16, .34)); cx(m, Vector3(larg / 2, alt + .55, -.14), Vector3(larg, .95, .24)); for l in [.12, larg - .12]: cx(m, Vector3(l, alt + .55, -fundo / 2), Vector3(.24, .95, fundo))
	var cxa := larg * _ru.randf_range(.25, .7); cx(m, Vector3(cxa, alt + 1.3, -fundo * .6), Vector3(3.0, 2.6, 2.8)); cx("caixa", Vector3(cxa, alt + 3.2, -fundo * .6), Vector3(1.7, 1.2, 1.7)); cx("caixa", Vector3(cxa, alt + 3.86, -fundo * .6), Vector3(1.3, .14, 1.3))
	for k in 3: var ax := _ru.randf_range(1, larg - 1); var ah := _ru.randf_range(1.6, 3.4); cx("ferro", Vector3(ax, alt + ah / 2 + .8, -1.2), Vector3(.035, ah, .035)); for j in 5: cx("ferro", Vector3(ax, alt + ah + .7 - j * .17, -1.2), Vector3(.9 - j * .12, .018, .018))
	cx("ferro", Vector3(larg - .35, alt / 2 + 1.6, .06), Vector3(.09, alt - 3.2, .09)) # cano de descida
	var malha := ArrayMesh.new()
	for k in _v: var d: Array = _v[k]; var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = d[0]; ar[Mesh.ARRAY_NORMAL] = d[1]; ar[Mesh.ARRAY_TANGENT] = d[2]; ar[Mesh.ARRAY_TEX_UV] = d[3]; ar[Mesh.ARRAY_COLOR] = d[4]; ar[Mesh.ARRAY_INDEX] = d[5]; malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); malha.surface_set_material(malha.get_surface_count() - 1, _mats[k])
	var i := MeshInstance3D.new(); i.mesh = malha; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if Jogo.op.qualidade > 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.name = "Predio"; no.add_child(i); no.set_meta("predio", 1); no.set_meta("alto", alt); return no
func rua(bus: Node3D) -> void:
	## Troca o mato da estrada por uma avenida: a cidade inteira passa pelos dois lados, sem emenda.
	const L := 240.0; const ATE := 105.0; var B: Vector3 = Onibus.B; var poe := func(n: Node3D, p: Vector3):
		bus.add_child(n); bus._anexar(n, p, L, ATE)
		if not n.has_meta("predio"): for g in n.find_children("*", "MeshInstance3D", true, false): g.layers = Espelho.CAMADA; g.visibility_range_end = 75.0; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # miudeza não vai para o reflexo nem para a sombra
	for x in bus._passa: if not (x[0] is MeshInstance3D and (x[0] as MeshInstance3D).position.x == B.x): x[0].queue_free()
	bus._passa = bus._passa.filter(func(x): return not x[0].is_queued_for_deletion())
	for s in [-1, 1]:
		var z := -ATE - 28.0; var k := 0; var ru := RandomNumberGenerator.new(); ru.seed = 31 + s
		while z < ATE - 6.0:
			if absf(z + 40.0) < 7.0: z = -27.0; continue # o cruzamento
			var w: float = [12.0, 9.5, 15.0, 11.0, 13.5][(k + (2 if s > 0 else 0)) % 5]; if z < -47.0 and z + w > -46.0: w = maxf(7.0, -46.0 - z)
			if z + w > L - ATE - 28.0 + .1 and z + w > ATE: w = maxf(7.0, ATE - z)
			var p := predio(k * 2 + (1 if s > 0 else 0), w, ru.randi_range(3, 8)); p.rotation.y = -PI / 2 * s; poe.call(p, Vector3(9.6 * s, 0, z + w / 2)); z += w; k += 1
	for s in [-1, 1]: var p := predio(40 + s, 16.0, 9); p.rotation.y = -PI / 2 * s; poe.call(p, Vector3(46.0 * s, 0, -40)) # fecha a vista da rua que cruza
	for l in bus.find_children("*", "DirectionalLight3D", true, false): l.directional_shadow_max_distance = 45.0; l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	nivel.amb.ssr_enabled = Jogo.op.qualidade > 2 # aqui o reflexo planar já faz esse papel
	# Calçadas com meio-fio; andam junto com o asfalto
	for s in [-1, 1]:
		var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); var x0 := 6.0 if s > 0 else -9.7; nivel._quad(g, Vector3(x0, .16, ATE), Vector3(3.7, 0, 0), Vector3(0, 0, -L), 1.6); var e := Vector3(6, 0, -L + ATE) if s > 0 else Vector3(-6, 0, ATE); nivel._quad(g, e, Vector3(0, 0, L if s > 0 else -L), Vector3(0, .16, 0), 1.6)
		var i := MeshInstance3D.new(); i.mesh = g.commit(); var m: ShaderMaterial = nivel.mat("floor_tiles_06", Color(.50, .50, .50), .8, .3).duplicate(); m.set_shader_parameter("esc", 1.6); i.material_override = m; i.position = B; bus.add_child(i); bus._chao.append(m)
	# Cruzamento: rua atravessada, faixa de pedestre e semáforos
	var cr := Node3D.new(); var asf: Material = fixo(nivel, "asphalt_04", Color(.40, .41, .44), .5); var tinta := StandardMaterial3D.new(); tinta.albedo_color = Color(.55, .55, .52); tinta.roughness = .8
	for s in [-1, 1]: bus._bloco(Vector3(40, .04, 13), Vector3(26 * s, .16, 0), asf, false, Vector3.ZERO, cr)
	for z in [-5.2, 5.2]: for j in 9: bus._bloco(Vector3(.62, .012, 2.6), Vector3(-5.0 + j * 1.25, .008, z), tinta, false, Vector3.ZERO, cr)
	for s in [-1, 1]:
		bus._bloco(Vector3(.14, 5.6, .14), Vector3(6.6 * s, 2.8, 7.4 * s), _mats.ferro, false, Vector3.ZERO, cr); bus._bloco(Vector3(3.6, .10, .10), Vector3(4.9 * s, 5.5, 7.4 * s), _mats.ferro, false, Vector3.ZERO, cr); bus._bloco(Vector3(.36, 1.05, .28), Vector3(3.2 * s, 5.0, 7.4 * s), _mats.ferro, false, Vector3.ZERO, cr)
		for f in [-1, 1]: for j in 3: var o := MeshInstance3D.new(); var es := SphereMesh.new(); es.radius = .11; es.height = .22; o.mesh = es; o.material_override = bus._acesa([Color(1, .05, .02), Color(1, .55, .05), Color(.1, 1, .3)][j], 5.0 if j == 0 else .06); o.position = Vector3(3.2 * s, 5.33 - j * .33, 7.4 * s + .13 * f); cr.add_child(o)
	var car := func(p: Vector3, g: float): var c: Node3D = load("res://assets/modelos/covered_car/covered_car.gltf").instantiate(); c.position = p; c.rotation.y = g; cr.add_child(c)
	car.call(Vector3(14, .2, 3), PI / 2); car.call(Vector3(21, .2, -3.4), -PI / 2); car.call(Vector3(-16, .2, -3), PI / 2 + .2); poe.call(cr, Vector3(0, 0, -40))
	# Postes de luz, rede elétrica com transformador e miudezas de calçada
	for k in 10:
		var s := 1 if k % 2 else -1; var no := Node3D.new(); no.set_meta("poste", 1); var p: Node3D = load("res://assets/modelos/street_lamp_01/street_lamp_01.gltf").instantiate(); p.scale = Vector3.ONE * 1.5; p.rotation.y = PI / 2; no.add_child(p)
		if k % 3 != 2: var l := SpotLight3D.new(); l.position = Vector3(-.6 * s, 5.6, 0); l.rotation.x = -PI / 2; l.spot_range = 11; l.spot_angle = 62; l.light_energy = 13; l.light_color = Color(1, .70, .38); l.light_volumetric_fog_energy = 2.0; l.distance_fade_enabled = true; l.distance_fade_begin = 60; l.distance_fade_length = 20; no.add_child(l)
		poe.call(no, Vector3(6.7 * s, .16, -130 + k * 24))
	var fio := SurfaceTool.new(); fio.begin(Mesh.PRIMITIVE_TRIANGLES); var cb := BoxMesh.new(); cb.size = Vector3(.028, .028, 1.0) # fios com barriga entre um poste e outro
	for f in [[-.8, 7.7], [-.4, 7.7], [.5, 7.7], [.05, 6.6], [.12, 6.3], [.0, 6.05]]:
		for j in 8: var a := Vector3(f[0], f[1] - 4 * .55 * (j / 8.0) * (1 - j / 8.0), j * 3.0); var b := Vector3(f[0], f[1] - 4 * .55 * ((j + 1) / 8.0) * (1 - (j + 1) / 8.0), (j + 1) * 3.0); fio.append_from(cb, 0, Transform3D(Basis.looking_at(b - a).scaled_local(Vector3(1, 1, a.distance_to(b))), (a + b) / 2))
	var mf := fio.commit(); var conc := fixo(nivel, "concrete_wall_006", Color(.50, .49, .46), .6)
	for k in 10:
		var no := Node3D.new(); no.set_meta("poste", 1); var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = .19; c.top_radius = .11; c.height = 8.2; c.radial_segments = 10; i.mesh = c; i.position.y = 4.1; i.material_override = conc; no.add_child(i); bus._bloco(Vector3(2.0, .12, .12), Vector3(-.1, 7.6, 0), conc, false, Vector3.ZERO, no)
		var w := MeshInstance3D.new(); w.mesh = mf; w.material_override = _mats.ferro; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; no.add_child(w); if k % 3 == 1: bus._cil(.30, .95, Vector3(.42, 5.7, 0), _mats.aluminio, no) if bus.has_method("_cil") else bus._bloco(Vector3(.55, .95, .55), Vector3(.45, 5.7, 0), _mats.aluminio, false, Vector3.ZERO, no)
		poe.call(no, Vector3(7.3, .16, -134 + k * 24))
	var ru2 := RandomNumberGenerator.new(); ru2.seed = 5; var it := ["trashbag", "fire_hydrant", "metal_trash_can", "utility_box_01", "korean_public_payphone_01", "trashbag", "cardboard_box_01", "plastic_crate_01"]
	for k in 26: var no := Node3D.new(); var s := 1 if k % 2 else -1; var o: Node3D = load("res://assets/modelos/%s/%s.gltf" % [it[k % it.size()], it[k % it.size()]]).instantiate(); o.rotation.y = -PI / 2 * s; no.add_child(o); poe.call(no, Vector3((8.7 if k % 4 < 2 else 6.9) * s, .16, -133 + k * 9.2 + ru2.randf_range(-1.5, 1.5)))
