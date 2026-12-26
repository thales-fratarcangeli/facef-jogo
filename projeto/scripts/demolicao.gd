class_name Demolicao extends Node3D
## A faculdade inteira vista de fora, que explode e desaba em centenas de pedaços. Só para cutscene.
const EX := Vector3(0, 0, -1500); const L := 31.2; const A := 8.4; const F := 15.0
var nivel; var _predio := []; var _mms := []; var _t := -1.0; var _raio: DirectionalLight3D; var _glow: OmniLight3D
const CACO := """shader_type spatial; uniform sampler2D cor : source_color, filter_linear_mipmap, repeat_enable; uniform vec3 tom : source_color; varying vec3 r; varying vec3 rn;
void vertex(){ r=INSTANCE_CUSTOM.xyz+VERTEX; rn=NORMAL; }
void fragment(){ vec3 w=pow(abs(rn),vec3(6.0)); w/=w.x+w.y+w.z; vec3 c=texture(cor,r.zy*.38).rgb*w.x+texture(cor,r.xz*.38).rgb*w.y+texture(cor,r.xy*.38).rgb*w.z; ALBEDO=c*tom; ROUGHNESS=.95; }"""
static func criar(n, pai: Node3D) -> Demolicao: var d := Demolicao.new(); d.nivel = n; pai.add_child(d); return d
func _ready() -> void:
	var ini: int = nivel.get_child_count(); var pis: int = nivel._piscam.size(); var fx: Dictionary = Fachada.montar(nivel, EX); _raio = fx.raio
	while nivel._piscam.size() > pis: nivel._piscam.pop_back()
	var novos := nivel.get_children().slice(ini) as Array; var k := 0
	for c in novos:
		if not (c is Node3D): continue
		var p: Vector3 = c.position - EX; nivel.remove_child(c); add_child(c)
		if k >= 81 and not (c is DirectionalLight3D) and absf(p.x) < 17 and p.z > -2 and p.z < 3.3: _predio.append(c)
		elif c is MeshInstance3D and c.position == Vector3.ZERO and k >= 81: _predio.append(c) # a parede inteira da frente
		k += 1
	for c in get_children(): if c is DirectionalLight3D and c != _raio: c.light_energy = 1.5; c.rotation = Vector3(-.62, .55, 0)
	# corpo do prédio (lados, fundo, teto e laje) já nasce em pedaços encaixados
	_grade(Vector3(.3, 1.2, 1.25), 7, 12, func(i: int, j: int) -> Array: return [Vector3(-L / 2, .6 + i * 1.2, -.75 - j * 1.25), Vector3(L / 2, .6 + i * 1.2, -.75 - j * 1.25)], true)
	_grade(Vector3(1.3, .3, 1.25), 24, 12, func(i: int, j: int) -> Array: return [Vector3(-L / 2 + .65 + i * 1.3, A, -.75 - j * 1.25)], true)
	_grade(Vector3(1.3, .28, 2.5), 24, 6, func(i: int, j: int) -> Array: return [Vector3(-L / 2 + .65 + i * 1.3, 4.0, -1.6 - j * 2.5)], false)
	_grade(Vector3(1.3, 1.2, .32), 24, 7, func(i: int, j: int) -> Array: return [Vector3(-L / 2 + .65 + i * 1.3, .6 + j * 1.2, -.05), Vector3(-L / 2 + .65 + i * 1.3, .6 + j * 1.2, -F)], false)
	_glow = OmniLight3D.new(); _glow.position = EX + Vector3(0, 6, 5); _glow.omni_range = 60; _glow.light_energy = 0; _glow.light_color = Color(1, .52, .20); add_child(_glow); visible = false
func _grade(tam: Vector3, ni: int, nj: int, onde: Callable, ja: bool) -> void:
	var l := []; for i in ni: for j in nj: l.append_array(onde.call(i, j))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = _caco(tam); mm.instance_count = l.size(); var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = CACO; m.set_shader_parameter("cor", load("res://assets/texturas/concrete_wall_006_diff.jpg")); m.set_shader_parameter("tom", Color(.62, .60, .56))
	var ca := []
	for k in l.size():
		var p: Vector3 = l[k]; mm.set_instance_transform(k, Transform3D(Basis(), EX + p)); mm.set_instance_custom_data(k, Color(p.x, p.y, p.z)); var d: Vector3 = p - Vector3(0, 2.6, -5.5); var u := d.normalized(); var f := randf_range(.55, 1.35)
		ca.append([p, d.length() / 30.0 + randf() * .12, Vector3(u.x * 8.5, 4.0 + u.y * 9.5 + randf() * 4, u.z * 11.0 + (4.0 if p.z > -1 else 0.0)) * f, Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6)) * f, tam.y * .45 + randf() * .25])
	var i3 := MultiMeshInstance3D.new(); i3.multimesh = mm; i3.material_override = m; i3.custom_aabb = AABB(EX - Vector3(80, 5, 80), Vector3(160, 80, 160)); i3.visible = ja; add_child(i3); _mms.append([i3, mm, ca])
func _caco(t: Vector3) -> ArrayMesh:
	## Bloco com os cantos quebrados, para não parecer caixinha.
	var b := BoxMesh.new(); b.size = t; b.subdivide_width = 2; b.subdivide_height = 2; b.subdivide_depth = 1; var a := b.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for k in v.size():
		var q := (v[k] / t * 2.0).abs(); var n := sin(v[k].x * 41 + v[k].y * 67 + v[k].z * 29)
		if q.x + q.y + q.z > 2.6: v[k] *= .955 + .03 * n
	a[Mesh.ARRAY_VERTEX] = v; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func explodir(cena) -> void:
	for c in _predio: c.visible = false
	for x in _mms: x[0].visible = true
	_t = 0.0; create_tween().tween_property(_glow, "light_energy", 7.0, 2.6).from(38.0)
	for q in [[Vector3(0, 3, -3), 11.0, 2.6], [Vector3(-9, 3, -2), 7.0, 2.3], [Vector3(9, 3.5, -2), 7.5, 2.4], [Vector3(0, 9, -7), 10.0, 2.8]]: Ruina.bola(self, EX + q[0], q[1], q[2])
	Ruina.poeira(self, EX + Vector3(0, .5, 3), 26, 15.0); nivel._faiscas(EX + Vector3(0, 4, 2), 120, Color(1, .6, .2), 20.0); nivel._faiscas(EX + Vector3(0, 4, 1), 160, Color(.35, .45, .55), 15.0)
	for k in 6:
		await get_tree().create_timer(randf_range(.12, .26), false).timeout
		if not is_instance_valid(cena): return
		Ruina.bola(self, EX + Vector3(randf_range(-13, 13), randf_range(1, 8), randf_range(-10, 1)), randf_range(4, 7), randf_range(1.6, 2.4)); cena._treme = maxf(cena._treme, 1.3)
		if k % 2 == 0: cena._som("explosao", 3, randf_range(.55, .8))
func _process(dt: float) -> void:
	if _t < 0 or not visible: return
	_t += dt
	for x in _mms:
		var mm: MultiMesh = x[1]; var ca: Array = x[2]
		for k in ca.size():
			var c: Array = ca[k]; var s: float = _t - c[1]
			if s <= 0: continue
			var v: Vector3 = c[2]; var p0: Vector3 = c[0]; var tq := (v.y + sqrt(maxf(0, v.y * v.y + 19.6 * maxf(0, p0.y - c[4])))) / 9.8; var u := minf(s, tq); var p := p0 + v * u; p.y = maxf(c[4], p0.y + v.y * u - 4.9 * u * u)
			if s > tq: p += Vector3(v.x, 0, v.z) * .10 * (1.0 - exp(-(s - tq) * 4))
			mm.set_instance_transform(k, Transform3D(Basis.from_euler(c[3] * u), EX + p))
