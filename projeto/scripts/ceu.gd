class_name Ceu
## Céus HDRI das partes abertas. Dentro da faculdade não há céu: só o preto e as luzes de cena.
static var _pronto := {}
static func material(nome: String, tom: Color, giro := 0.0) -> Sky:
	var k := "%s%s%s" % [nome, tom, giro]
	if not _pronto.has(k):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/ceu.gdshader"); m.set_shader_parameter("foto", load("res://assets/ceus/%s.hdr" % nome)); m.set_shader_parameter("tom", Vector3(tom.r, tom.g, tom.b)); m.set_shader_parameter("giro", giro); m.set_shader_parameter("corta", .24 if nome == "fogo" else 0.0)
		var s := Sky.new(); s.sky_material = m; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_QUALITY; _pronto[k] = s
	return _pronto[k]
static func por(e: Environment, nome: String, tom: Color, giro := 0.0) -> void:
	e.sky = material(nome, tom, giro); e.background_mode = Environment.BG_SKY; e.background_energy_multiplier = 1.0; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; e.fog_sky_affect = .30; e.volumetric_fog_sky_affect = .25
static func tirar(e: Environment) -> void: e.background_mode = Environment.BG_COLOR; e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
