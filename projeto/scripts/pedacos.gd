class_name Pedacos extends Node
## Estrago no corpo do Facef: buracos na malha, pedaços que voam e partes que caem.
const MAX_FUROS := 32; const MAX_SOLTOS := 36
const PARTES := [[.75, 1], [.50, 2], [.25, 3]] # [vida, parte]: 1 chifre, 2 antebraço, 3 outro chifre
const CENTRO := {1: Vector3(-.14, 1.98, 0), 2: Vector3(.45, .90, .02), 3: Vector3(.20, 1.98, 0)}
const OSSO := {1: "cabeca", 2: "antebraco_e", 3: "cabeca"}
static var _pts := PackedVector3Array(); static var _osso := PackedInt32Array(); static var _peca := PackedInt32Array(); static var _malhas := []; static var _mats := []
var escala := 1.0; var bicho; var furos: Array[Vector4] = []; var caidas := 0; var _soltos := []
static func _preparar(m: Mesh) -> void:
	if _pts.size() > 0: return
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var b: PackedInt32Array = a[Mesh.ARRAY_BONES]; var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var c: PackedColorArray = a[Mesh.ARRAY_COLOR]; var por := b.size() / v.size(); var passo := maxi(1, v.size() / 1800)
	for i in range(0, v.size(), passo):
		var k := 0; for q in por: if w[i * por + q] > w[i * por + k]: k = q
		_pts.append(v[i]); _osso.append(b[i * por + k]); _peca.append(int(c[i].r * 8 + .5))
	var ru := FastNoiseLite.new(); ru.frequency = 1.1
	for s in 4: # nacos irregulares
		var e := SphereMesh.new(); e.radius = 1; e.height = 2; e.radial_segments = 12; e.rings = 7; var ar := e.get_mesh_arrays(); var p: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
		for i in p.size(): var d := p[i]; ru.seed = s; p[i] = d * (1.0 + ru.get_noise_3dv(d * 1.3) * 1.1) * Vector3(1, .62, .8)
		ar[Mesh.ARRAY_VERTEX] = p; var st := SurfaceTool.new(); st.create_from_arrays(ar); st.generate_normals(); _malhas.append(st.commit())
	for x in [[Color(.02, .05, .30), .85], [Color(.30, .012, .012), .22], [Color(.48, .41, .28), .9], [Color(.42, .37, .30), .55]]: # pelúcia, carne, página, osso
		var mt := StandardMaterial3D.new(); mt.albedo_color = x[0] * 1.6; mt.albedo_color.a = 1; mt.albedo_texture = load("res://assets/texturas/fabric_leather_02_diff.jpg"); mt.uv1_triplanar = true; mt.uv1_scale = Vector3.ONE * .5; mt.roughness = x[1]; _mats.append(mt)
func iniciar(b, m: Mesh) -> void: bicho = b; _preparar(m)
func _pose(i: int) -> Transform3D:
	var e: Skeleton3D = bicho._esq; return e.global_transform * e.get_bone_global_pose(i) * e.get_bone_global_rest(i).affine_inverse()
func _sumiu(p: Vector3) -> bool:
	for k in [1, 2, 3]: if caidas & (1 << k) and _na_parte(p, k): return true
	return false
static func _na_parte(p: Vector3, k: int) -> bool: # igual ao shader
	if k == 2: return p.x > .33 and p.y < 1.08
	return p.y > 1.93 and (p.x < .03 if k == 1 else p.x >= .03)
func tiro(ponto: Vector3, dir: Vector3, raio: float, nacos: int) -> void:
	## Acha onde a bala pega no corpo (a colisão é só uma cápsula) e abre o buraco ali.
	var inv := []; var o := ponto - dir * .7
	for i in bicho._esq.get_bone_count(): var x := _pose(i).affine_inverse(); inv.append([x * o, (x.basis * dir).normalized()])
	var melhor := -1; var mt := 1e9; var perto := -1; var md := 1e9
	for i in _pts.size():
		var r: Array = inv[_osso[i]]; var d: Vector3 = _pts[i] - r[0]; var t := d.dot(r[1]); var q: float = d.length_squared() - t * t
		if q < .0025 and t < mt and t > 0 and not _sumiu(_pts[i]): mt = t; melhor = i
		if q < md and not _sumiu(_pts[i]): md = q; perto = i
	if melhor < 0: melhor = perto
	if melhor >= 0: _abrir(melhor, raio, nacos, -dir)
func ao_acaso(n: int) -> void:
	for i in n: var k := randi() % _pts.size(); if not _sumiu(_pts[k]): _abrir(k, randf_range(.07, .12), 2, Vector3(randf_range(-1, 1), .4, randf_range(-1, 1)).normalized())
func _abrir(i: int, raio: float, nacos: int, para: Vector3) -> void:
	var p := _pts[i]; var junto := -1
	for k in furos.size(): if Vector3(furos[k].x, furos[k].y, furos[k].z).distance_to(p) < furos[k].w * .55: junto = k; break
	if junto >= 0: furos[junto].w = minf(furos[junto].w + raio * .16, .17) # tiro no mesmo lugar aumenta o buraco
	elif furos.size() < MAX_FUROS: furos.append(Vector4(p.x, p.y, p.z, raio))
	else:
		var m := 0; for k in furos.size(): if furos[k].w < furos[m].w: m = k
		furos[m] = Vector4(p.x, p.y, p.z, raio)
	_enviar(); var w := _pose(_osso[i]) * p; var cor: int = {0: 0, 3: 2, 5: 3, 2: 3}.get(_peca[i], 0)
	for k in nacos: _soltar(w + para * .05, cor if k % 2 == 0 else 1, para)
func _enviar() -> void:
	var v := PackedVector4Array(furos); v.resize(MAX_FUROS); bicho._mat.set_shader_parameter("furos", v); bicho._mat.set_shader_parameter("n_furos", furos.size()); bicho._mat.set_shader_parameter("caidas", caidas)
func _corpo(p: Vector3, forma: Shape3D, massa: float, dura: float) -> RigidBody3D:
	var r := RigidBody3D.new(); r.collision_layer = 0; r.collision_mask = 1; r.mass = massa; r.angular_damp = 1.5; var c := CollisionShape3D.new(); c.shape = forma; r.add_child(c); bicho.nivel.add_child(r); r.global_position = p
	var t := r.create_tween(); t.tween_interval(dura); t.tween_callback(r.queue_free); return r
func _soltar(p: Vector3, cor: int, para: Vector3) -> void:
	_soltos = _soltos.filter(func(x): return is_instance_valid(x)); if _soltos.size() >= MAX_SOLTOS: _soltos.pop_front().queue_free()
	var t := randf_range(.014, .034) * escala; var s := SphereShape3D.new(); s.radius = t * .7; var r := _corpo(p, s, .08, randf_range(6, 10)); _soltos.append(r)
	var m := MeshInstance3D.new(); m.mesh = _malhas.pick_random(); m.material_override = _mats[cor]; m.scale = Vector3(t, t * (.3 if cor == 2 else 1.0), t); r.add_child(m)
	r.linear_velocity = para * randf_range(1.0, 3.2) + Vector3(randf_range(-1.3, 1.3), randf_range(.8, 2.8), randf_range(-1.3, 1.3)); r.angular_velocity = Vector3(randf(), randf(), randf()) * 18
func conferir(fracao: float) -> void:
	## Partes grandes caem conforme a vida, então todos os jogadores veem o mesmo corpo.
	for x in PARTES: if fracao < x[0] and not caidas & (1 << x[1]): _cair(x[1])
func _cair(k: int) -> void:
	caidas |= 1 << k; _enviar(); var i: int = bicho._o[OSSO[k]]; var x := _pose(i); var c: Vector3 = CENTRO[k]; var p := x * c
	var f: Shape3D
	if k == 2: f = CapsuleShape3D.new(); f.radius = .045; f.height = .42
	else: f = SphereShape3D.new(); f.radius = .055
	var r := _corpo(p, f, .8, 40.0); r.global_basis = x.basis.orthonormalized()
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/criatura.res"); var mt: ShaderMaterial = bicho._mat.duplicate(); mt.set_shader_parameter("caidas", 0); mt.set_shader_parameter("so", k); mt.set_shader_parameter("vivo", 0.0); m.material_override = mt; m.position = -c * 1.1 * escala; m.scale = Vector3.ONE * 1.1 * escala; r.add_child(m)
	r.linear_velocity = Vector3(randf_range(-1.5, 1.5), 2.6, randf_range(-1.5, 1.5)); r.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	bicho.nivel.sangrar(p, Vector3.DOWN); Jogo.tocar3d("carne", p, 8, .6); for q in 6: _soltar(p, 1, Vector3.UP * .5)
