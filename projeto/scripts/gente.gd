class_name Gente
## Corpos realistas (MakeHuman, CC0) no esqueleto do jogo. Gerados por ferramentas/humanos/fabrica.py.
static var _inf := {}; static var _mats := {}; static var _padrao: Skin
static func dados(id: String) -> Dictionary:
	if not _inf.has(id): _inf[id] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gente/%s.json" % id))
	return _inf[id]
static func corpo(b: Boneco, id: String) -> MeshInstance3D:
	b.quem = id; b.esq = Boneco.montar(dados(id).ossos, b.o); b.add_child(b.esq)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gente/%s.res" % id); b.esq.add_child(m); m.skin = b.esq.create_skin_from_rest_transforms(); m.skeleton = NodePath("..")
	for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, material(id, m.mesh.surface_get_name(i)))
	return m
static func material(id: String, n: String) -> ShaderMaterial:
	var d: Dictionary = dados(id).mats[n]; var ch := id + n
	if not _mats.has(ch):
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/gente_fio.gdshader" if d.alfa else "res://shaders/gente.gdshader"); s.set_shader_parameter("tex", load("res://assets/gente/" + d.cor)); s.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png"))
		for k in ["rug", "alfa", "couro", "pele", "olho", "estrela", "volei"]: s.set_shader_parameter(k, float(d.get(k, 0)))
		if d.get("volei", 0): s.set_shader_parameter("numero", load("res://assets/gente/numero_volei.png"))
		if d.has("normal"): s.set_shader_parameter("relevo", load("res://assets/gente/" + d.normal)); s.set_shader_parameter("tem_relevo", 1.0)
		_mats[ch] = s
	return _mats[ch].duplicate() # cada corpo tem o seu, para a armadura poder cobrir um só
static func pele_padrao() -> Skin:
	## Posição de descanso do esqueleto antigo: é nela que a armadura do reator foi esculpida.
	if not _padrao:
		_padrao = Skin.new(); var l: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gerados/pessoa_ossos.json"))
		for i in l.size(): _padrao.add_bind(i, Transform3D(Basis(), -Vector3(l[i][2][0], l[i][2][1], l[i][2][2])))
	return _padrao
