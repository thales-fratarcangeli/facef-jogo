class_name Tanque extends Node3D
## Cápsula da câmara 13. O líquido é turvo de propósito: ninguém vê o que está lá dentro até ser tarde.
const RAIO := 1.0; const ALTO := 2.9; const BASE := .45
var aberto := false; var uso: Interagivel; var _vidro: MeshInstance3D; var _agua: MeshInstance3D; var _luz: OmniLight3D; var _olhos := []; var _caco: Node3D; var _alarme: OmniLight3D; var _t := 0.0; var alerta := false; var _som: AudioStreamPlayer3D
static func liquido(cor := Vector3(.03, .24, .17)) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = """shader_type spatial; render_mode cull_back;
uniform sampler2D ruido; uniform vec3 cor; uniform float agita=0.0; varying vec3 p;
void vertex(){ p=VERTEX; }
void fragment(){
	float a=atan(p.x,p.z); vec2 u=vec2(a*.32,p.y*.26); float n=texture(ruido,u+vec2(TIME*.010,-TIME*.018)).r; n=n*.6+texture(ruido,u*2.3+vec2(-TIME*.016,-TIME*(.03+agita*.25))).r*.4;
	vec2 g=vec2(a*7.0,p.y*5.5-TIME*(1.1+agita*3.0)); vec2 c=floor(g); vec2 f=fract(g)-.5; float s=fract(sin(dot(c,vec2(12.9,78.2)))*43758.5); float b=smoothstep(.16,.10,length(f-vec2(s-.5,fract(s*7.0)-.5)*.6))*step(.80-agita*.3,s);
	float r=pow(clamp(dot(NORMAL,VIEW),0.0,1.0),1.4); ALBEDO=cor*.25; ROUGHNESS=.12; EMISSION=cor*(.05+n*n*1.1)*(.20+r*.7)+cor*b*.9; }"""
	m.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); m.set_shader_parameter("cor", cor); return m
static func vidro() -> StandardMaterial3D:
	var v := StandardMaterial3D.new(); v.albedo_color = Color(.55, .85, .80, .13); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.roughness = .04; v.metallic = .2; v.metallic_specular = .9; v.rim_enabled = true; v.rim = 1.0; v.rim_tint = .2; return v
func _cil(r0: float, r1: float, h: float, y: float, m: Material, tampas := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = r0; c.top_radius = r1; c.height = h; c.radial_segments = 48; c.cap_top = tampas; c.cap_bottom = tampas; i.mesh = c; i.position.y = y + h / 2; i.material_override = m; add_child(i); return i
func montar(n) -> void:
	var aco: Material = n.mat("blue_metal_plate", Color(.42, .46, .48), .5); var escuro: Material = n.mat("rusty_metal_02", Color(.34, .34, .35), .5); var topo := BASE + ALTO
	_cil(1.42, 1.30, .22, 0, escuro); _cil(1.20, 1.12, BASE - .22, .22, aco); _cil(1.12, 1.20, .30, topo, aco); _cil(1.0, .45, .42, topo + .30, escuro); _cil(.24, .24, 6.0 - topo - .72, topo + .72, escuro)
	for y in [BASE + .02, topo - .10]: _cil(1.06, 1.06, .08, y, escuro)
	for k in 4: var a := k * TAU / 4 + PI / 4; var h := _cil(.055, .055, ALTO, BASE, escuro); h.position.x = cos(a) * 1.07; h.position.z = sin(a) * 1.07
	for k in 5: # mangueiras até o teto
		var a := PI * .25 + k * PI * .125 + PI * .0; var c := _cil(.05, .05, 6.0 - topo - .2, topo + .2, escuro); c.position.x = cos(a) * .80; c.position.z = sin(a) * .80
	_agua = _cil(.93, .93, ALTO - .04, BASE + .02, liquido()); _agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vidro = _cil(RAIO, RAIO, ALTO, BASE, vidro(), false); _vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_luz = OmniLight3D.new(); _luz.light_color = Color(.35, 1, .82); _luz.light_energy = 1.9 * (1.7 if Jogo.op.qualidade == 0 else 1.0); _luz.omni_range = 7.5; _luz.position = Vector3(0, 1.9, -1.5); add_child(_luz)
	_alarme = OmniLight3D.new(); _alarme.light_color = Color(1, .08, .04); _alarme.light_energy = 0; _alarme.omni_range = 13; _alarme.position = Vector3(0, 3.6, -2.4); add_child(_alarme)
	for x in [-.13, .13]:
		var o := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .042; s.height = .06; o.mesh = s; var m := StandardMaterial3D.new(); m.emission_enabled = true; m.albedo_color = Color.BLACK; m.emission = Color(1, .33, .05); m.emission_energy_multiplier = 0; o.material_override = m; o.position = Vector3(x, 2.02, -sqrt(.945 * .945 - x * x)); o.visible = false; add_child(o); _olhos.append(o)
	# Painel, com o botão que ninguém devia apertar
	var pn := Node3D.new(); pn.position = Vector3(1.05, 0, -1.75); pn.rotation.y = .25; add_child(pn)
	for q in [[Vector3(.62, .92, .34), Vector3(0, .46, 0), Vector3.ZERO, aco], [Vector3(.66, .05, .44), Vector3(0, .97, -.02), Vector3(-.32, 0, 0), escuro]]: var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(q[0]); i.position = q[1]; i.rotation = q[2]; i.material_override = q[3]; pn.add_child(i)
	for q in [[Color(1, .06, .03), Vector3(.18, 1.0, -.08), .05], [Color(.1, .9, .3), Vector3(-.02, 1.0, -.08), .022], [Color(1, .7, .1), Vector3(-.12, 1.0, -.08), .022]]:
		var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = q[2]; s.height = q[2] * 1.1; i.mesh = s; i.position = q[1]; var m := StandardMaterial3D.new(); m.albedo_color = q[0]; m.emission_enabled = true; m.emission = q[0]; m.emission_energy_multiplier = 1.6; i.material_override = m; pn.add_child(i)
	for q in [["ABRIR", Vector3(.18, 1.055, -.02), 30, Color(1, .85, .8), PI], ["AMOSTRA 13\nCONFIDENCIAL", Vector3(0, .62, -.175), 40, Color(.95, .75, .15), PI]]: _rotulo(pn, q[0], q[1], q[2], q[3], q[4])
	_rotulo(self, "13", Vector3(0, topo + .15, -1.19), 150, Color(.95, .75, .15), PI)
	var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var f := CylinderShape3D.new(); f.radius = 1.36; f.height = 4.2; c.shape = f; c.position.y = 2.1; b.add_child(c); var c2 := CollisionShape3D.new(); var f2 := BoxShape3D.new(); f2.size = Vector3(.66, 1.0, .44); c2.shape = f2; c2.position = Vector3(1.05, .5, -1.75); c2.rotation.y = .25; b.add_child(c2); add_child(b)
	_som = AudioStreamPlayer3D.new(); _som.stream = Jogo.laco("respira"); _som.pitch_scale = .5; _som.volume_db = -5; _som.unit_size = 3; _som.max_distance = 14; _som.position.y = 1.8; add_child(_som); _som.play()
func _rotulo(pai: Node3D, t: String, p: Vector3, tam: int, cor: Color, giro: float) -> void:
	var l := Label3D.new(); l.text = t; l.font_size = tam; l.pixel_size = .0016; l.modulate = cor; l.outline_size = 0; l.shaded = true; l.position = p; l.rotation.y = giro; l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; pai.add_child(l)
func painel() -> Vector3: return to_global(Vector3(1.20, 1.06, -1.87)) # onde se apoia a mão
func permitir(f: Callable) -> void:
	uso = Interagivel.novo("Examinar a cápsula", Vector3(3.3, 2.6, 4.2), f); uso.get_child(0).position = Vector3(0, 1.3, -.35); add_child(uso)
func olhar(e: float) -> void: for o in _olhos: o.visible = e > .01; o.material_override.emission_energy_multiplier = e * 12
func agitar(a: float) -> void: _agua.material_override.set_shader_parameter("agita", a)
func quebrar(ja := false) -> void:
	## O vidro cede: ficam os cacos presos na base e a poça no chão.
	if aberto: return
	aberto = true; alerta = not ja; _vidro.visible = false; _agua.visible = false; olhar(0); _som.stop(); _luz.light_energy *= .45
	if uso: uso.collision_layer = 0
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new(); g.seed = 13
	for k in 26:
		var a := k * TAU / 26; var b := (k + 1) * TAU / 26; var h := g.randf_range(.10, .75) * (.5 if sin((a + b) / 2) < -.3 else 1.0); var p := Vector3(cos(a), 0, sin(a)); var q := Vector3(cos(b), 0, sin(b))
		for v: Vector3 in [p, q, p.lerp(q, g.randf()) + Vector3.UP * h]: st.set_normal(Vector3(v.x, 0, v.z).normalized()); st.add_vertex(v)
	_caco = Node3D.new(); add_child(_caco); var i := MeshInstance3D.new(); i.mesh = st.commit(); var mv := vidro(); mv.cull_mode = BaseMaterial3D.CULL_DISABLED; mv.albedo_color.a = .32; i.material_override = mv; i.position.y = BASE + .1; _caco.add_child(i)
	var po := MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 3.1; d.bottom_radius = 3.1; d.height = .006; d.radial_segments = 40; po.mesh = d; var mp := StandardMaterial3D.new(); mp.albedo_color = Color(.02, .10, .08, .72); mp.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mp.roughness = .03; mp.metallic_specular = .8; po.material_override = mp; po.position = Vector3(0, .008, -1.1); _caco.add_child(po)
	if not ja: po.scale = Vector3(.3, 1, .3); create_tween().tween_property(po, "scale", Vector3.ONE, 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
func _process(dt: float) -> void: _t += dt; _alarme.light_energy = (4.5 + 4.5 * sin(_t * 6.0)) if alerta else 0.0
