class_name Elenco
## Dados dos seis personagens. Para mudar roupa, arma ou especial, edite só aqui.
const L := {
	"talao": {"comida": "Abóbora", "nome": "TALÃO", "arma": "pistola", "especial": "satelite", "texto": "Chama um satélite que parte a Terra ao meio (2 vezes por jogo)", "roupa": "Jaqueta de couro, jeans e boné",
		"cores": {0: [Color(.66,.47,.38), .58], 1: [Color(.10,.13,.20), .9], 2: [Color(.10,.075,.06), .42, 0, 1], 3: [Color(.12,.08,.05), .6, 0, 1], 4: [Color(.06,.055,.05), .5, 0, 1], 5: [Color(.45,.42,.38), .35, .9], 6: [Color(.30,.05,.05), .9], 9: [Color(.022,.016,.012), .55], 7: [Color(.02,.02,.02), .08]}},
	"liro": {"comida": "Ovo frito", "nome": "LIRO", "arma": "doze", "especial": "helicoptero", "texto": "Escopeta calibre 12 e um helicóptero com bazucas que explode tudo (2 vezes por jogo)", "roupa": "Farda camuflada, colete e capacete",
		"cores": {0: [Color(.40,.255,.18), .62], 1: ["camo", .92], 2: ["camo", .92], 3: [Color(.10,.08,.055), .7, 0, 1], 4: [Color(.07,.07,.055), .7, 0, 1], 5: [Color(.13,.135,.085), .9], 6: [Color(.12,.13,.08), .8], 9: [Color(.022,.016,.012), .55], 7: [Color(.03,.02,.01), .06]}},
	"apu": {"comida": "Pote de arroz", "nome": "APU", "arma": "pistola", "especial": "protesto", "texto": "Chama o povo: um protesto inteiro parte para cima do Facef (2 vezes por jogo)", "roupa": "Blusa vermelha com estrela, boné e shorts",
		"cores": {0: [Color(.40,.255,.18), .62], 1: [Color(.045,.07,.15), .9], 2: [Color(.52,.012,.014), .85], 3: [Color(.05,.045,.04), .6, 0, 1], 4: [Color(.42,.34,.20), .8, 0, 1], 5: [Color(.05,.04,.035), .5, 0, 1], 6: [Color(.045,.07,.15), .9], 9: [Color(.022,.016,.012), .55], 7: [Color(.02,.02,.02), .08], 8: [Color(.62,.70,.30), .4]}},
	"china": {"comida": "Salgado", "nome": "CHINA", "arma": "pistola", "especial": "livro", "texto": "Abre um portal: o Facef cai no submundo e apanha do bode maligno (2 vezes por jogo)", "roupa": "Moletom, short amarelo e garrafa amarela",
		"cores": {0: [Color(.66,.47,.38), .58], 1: [Color(.80,.56,.02), .85], 2: [Color(.16,.16,.175), .95], 3: [Color(.40,.40,.38), .7], 4: [Color(.045,.045,.045), .7, 0, 1], 5: [Color(.05,.04,.035), .5, 0, 1], 6: [Color(.16,.16,.175), .95], 9: [Color(.010,.009,.010), .38], 10: [Color(.85,.60,.02), .12], 7: [Color(.02,.02,.02), .08], 8: [Color(.6,.6,.58), .9]}},
	"ceo": {"comida": "Maçã", "nome": "CEO", "arma": "pistola", "especial": "colapso", "texto": "Black Monday: derruba o valor do Facef até zero e esmaga ele numa singularidade (2 vezes por jogo)", "roupa": "Terno, camisa branca e gravata",
		"cores": {0: [Color(.66,.47,.38), .58], 1: [Color(.035,.038,.05), .8], 2: [Color(.035,.038,.05), .8], 3: [Color(.02,.015,.012), .2, 0, 1], 4: [Color(.025,.025,.025), .4, 0, 1], 5: [Color(.30,.02,.03), .5], 9: [Color(.022,.016,.012), .55], 7: [Color(.02,.02,.02), .05], 8: [Color(.66,.67,.68), .85]}},
	"positanga": {"comida": "Garrafa de líquido branco", "nome": "POSITANGA", "arma": "pistola", "especial": "joia", "texto": "Usa a manopla das joias para jogar a Lua no Facef (2 vezes por jogo)", "roupa": "Uniforme de vôlei, joelheiras e faixa na cabeça",
		"cores": {0: [Color(.66,.47,.38), .58], 1: [Color(.055,.06,.075), .9], 2: [Color(.62,.40,.035), .85], 3: [Color(.45,.45,.44), .6], 4: [Color(.05,.05,.06), .7, 0, 1], 5: [Color(.03,.20,.50), .85], 9: [Color(.022,.016,.012), .55], 7: [Color(.02,.03,.05), .06]}}}
static func corpo(id: String) -> Boneco:
	return Boneco.novo(id)
static func materiais(id: String, m: MeshInstance3D) -> void:
	var nada := ShaderMaterial.new(); nada.shader = Shader.new(); nada.shader.code = "shader_type spatial; void fragment(){ discard; }"
	for i in m.mesh.get_surface_count():
		if m.mesh.surface_get_name(i) == "7": m.set_surface_override_material(i, nada); continue # sem óculos escuros: dá para ver os olhos
		var c: Array = L[id].cores.get(int(m.mesh.surface_get_name(i)), [Color(.1, .1, .1), .9]); var s := ShaderMaterial.new(); s.shader = load("res://shaders/roupa.gdshader")
		if c[0] is String: s.set_shader_parameter("camo", 1.0)
		else: s.set_shader_parameter("cor", c[0])
		if m.mesh.surface_get_name(i) == "0": s.set_shader_parameter("rosto", 2.0 if id == "china" else 1.0)
		if id == "apu" and m.mesh.surface_get_name(i) == "2": s.set_shader_parameter("estrela", 1.0)
		s.set_shader_parameter("rug", c[1]); s.set_shader_parameter("metal", c[2] if c.size() > 2 else 0.0); s.set_shader_parameter("pele", c[3] if c.size() > 3 else 0.0)
		s.set_shader_parameter("couro", load("res://assets/texturas/fabric_leather_02_diff.jpg")); s.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); m.set_surface_override_material(i, s)
static func luva(id: String) -> ShaderMaterial:
	var s := ShaderMaterial.new(); s.shader = load("res://shaders/luva.gdshader"); s.set_shader_parameter("couro", load("res://assets/texturas/fabric_leather_02_diff.jpg")); s.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png"))
	var c: Dictionary = L[id].cores; s.set_shader_parameter("cor_luva", (c[4][0] as Color) * 1.0)
	var mg = c[4][0] if id == "positanga" else c[2][0]
	if mg is String: s.set_shader_parameter("camo", 1.0)
	else: s.set_shader_parameter("cor_manga", mg)
	return s
