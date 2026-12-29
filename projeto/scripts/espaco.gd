class_name Espaco extends Node3D
## O palco do final: a Terra, as estrelas e as luzes, longe de tudo.
const C := Vector3(60, 2000, -900) # meio da arena
var terra: MeshInstance3D; var _tm: ShaderMaterial; var _antes := {}
static func criar(pai: Node) -> Espaco: var e := Espaco.new(); e.top_level = true; pai.add_child(e); e.global_position = C; return e
func _ready() -> void:
	terra = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 160; s.rings = 80; terra.mesh = s; _tm = ShaderMaterial.new(); _tm.shader = Shader.new(); _tm.shader.code = Satelite.TERRA.replace("if(d*lado<0.0) discard;", ""); terra.material_override = _tm; terra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(terra); por_terra(Vector3(0, -112, -2), 84)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := BoxMesh.new(); q.size = Vector3.ONE; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.6, 1.7, 1.9); m.disable_fog = true; q.material = m; mm.mesh = q; mm.instance_count = 1100
	for i in 1100: var d := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized(); mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * randf_range(.8, 3.2)), d * 1500))
	var es := MultiMeshInstance3D.new(); es.multimesh = mm; es.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(es)
	for x in [[Vector3(-.55, .65, 0), Color(1, .93, .82), 2.3], [Vector3(.25, -2.3, 0), Color(.25, .45, 1), .8]]: var l := DirectionalLight3D.new(); l.rotation = x[0]; l.light_color = x[1]; l.light_energy = x[2]; add_child(l)
func por_terra(p: Vector3, r: float) -> void: terra.position = p; terra.scale = Vector3.ONE * r
func _process(dt: float) -> void: terra.rotate_y(dt * .012)
func ceu(nivel, sim: bool) -> void:
	## Sem névoa e com o fundo preto, enquanto durar o espaço.
	var a: Environment = nivel.amb
	if sim and _antes.is_empty():
		for k in ["fog_enabled", "volumetric_fog_enabled", "background_color", "ambient_light_energy", "ambient_light_color", "background_mode", "reflected_light_source"]: _antes[k] = a.get(k)
		a.fog_enabled = false; a.volumetric_fog_enabled = false; a.background_color = Color.BLACK; Ceu.tirar(a); a.ambient_light_energy = .38; a.ambient_light_color = Color(.55, .65, .95)
	elif not sim:
		for k in _antes: a.set(k, _antes[k])
		_antes.clear()
