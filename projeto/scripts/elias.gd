class_name Elias extends Boneco
## Os cinco juntos: uma coxinha bombada, calma demais e forte demais.
var _mt: ShaderMaterial; var _capa: ShaderMaterial; var soco := -1.0 # -1 braços soltos; 0 armado; 1 esticado
var _tm := 0.0
static func criar(k := 1.0) -> Elias:
	var b := Elias.new(); b.quem = "elias"; var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gente/elias.json")); b.esq = Boneco.montar(d.ossos, b.o); b.add_child(b.esq); b.scale = Vector3.ONE * k
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gente/elias.res"); b.esq.add_child(m); m.skin = b.esq.create_skin_from_rest_transforms(); m.skeleton = NodePath(".."); b._mt = ShaderMaterial.new(); b._mt.shader = load("res://shaders/elias.gdshader"); b._mt.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); b._mt.set_shader_parameter("esc", k); m.material_override = b._mt
	b._rosto(d.face); b._vestir(float(d.cinto)); return b
func brilho(x: float) -> void: _mt.set_shader_parameter("brilho", x)
func _preso(osso: String) -> Node3D: var a := BoneAttachment3D.new(); a.bone_name = osso; esq.add_child(a); var n := Node3D.new(); n.position = -esq.get_bone_global_rest(o[osso]).origin; a.add_child(n); return n
func _mat(c: Color, rug := .5, me := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rug; m.metallic = me; return m
func _ovo(pai: Node3D, p: Vector3, t: Vector3, m: Material, giro := Vector3.ZERO) -> void: var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 32; s.rings = 16; i.mesh = s; i.scale = t; var n := Node3D.new(); n.position = p; n.rotation = giro; pai.add_child(n); n.add_child(i); i.material_override = m
func _rosto(f: Dictionary) -> void:
	## A cara mais sem graça do universo: dois olhos, duas sobrancelhas finas e um risco de boca.
	var n := _preso("cabeca"); var br := _mat(Color(.86, .86, .83), .18); var pr := _mat(Color(.008, .008, .008), .1); var es := _mat(Color(.06, .022, .008), .7); var z17 := float(f["1.75"][1]); var z16 := float(f["1.60"][0]); var inc := -atan2(float(f["1.65"][0]) - float(f["1.85"][0]), .20)
	for l: float in [-1.0, 1.0]:
		var g := Vector3(inc, .28 * l, 0); var fr := Basis.from_euler(g) * Vector3(0, 0, 1); var p := Vector3(.080 * l, 1.745, z17 - .004); _ovo(n, p, Vector3(.050, .036, .020), br, g); _ovo(n, p + fr * .0165 + Vector3(-.004 * l, 0, 0), Vector3(.0095, .0095, .006), pr, g); _ovo(n, p + Basis.from_euler(g) * Vector3(0, .060, .012), Vector3(.050, .0060, .012), es, g)
	_ovo(n, Vector3(0, 1.615, z16 + .004), Vector3(.055, .0052, .012), es, Vector3(inc, 0, 0))
func _vestir(z: float) -> void:
	var q := _preso("quadril"); var ouro := _mat(Color(.85, .55, .14), .25, 1.0); _ovo(q, Vector3(0, .972, z), Vector3(.105, .050, .022), ouro); var l := Label3D.new(); l.text = "FIRMA"; l.font_size = 96; l.pixel_size = .00060; l.modulate = Color(.10, .03, .01); l.outline_size = 0; l.shaded = true; l.position = Vector3(0, .972, z + .0235); q.add_child(l)
	var p := _preso("peito"); for s: float in [-1.0, 1.0]: _ovo(p, Vector3(.235 * s, 1.60, .135), Vector3(.045, .045, .022), ouro, Vector3(-.4, .3 * s, 0))
	var c := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1, 1); pm.subdivide_width = 40; pm.subdivide_depth = 60; pm.orientation = PlaneMesh.FACE_Z; c.mesh = pm; c.custom_aabb = AABB(Vector3(-3, -2, -4), Vector3(6, 5, 6)); _capa = ShaderMaterial.new(); _capa.shader = Shader.new(); _capa.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png"))
	_capa.shader.code = """shader_type spatial; render_mode cull_disabled; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; varying vec2 u;
vec3 pano(vec2 q,float t){ float d=q.y; float an=(q.x-.5)*mix(3.5,2.1,smoothstep(0.0,.5,d)); float ra=mix(.26,.44,smoothstep(0.0,.35,d))+d*.10; float on=(sin(t*2.3-d*6.0+q.x*3.0)*.12+sin(t*3.7-d*9.0+q.x*7.0)*.05)*d; float pr=sin(q.x*44.0+d*2.0)*.016*smoothstep(.02,.3,d); ra+=pr; return vec3(sin(an)*(ra+.05*d)*1.05,1.63-d*1.32+d*d*.22,-cos(an)*ra-d*d*.42-on); }
void vertex(){ u=vec2(UV.x,UV.y); float t=TIME; vec3 p=pano(u,t); vec3 a=pano(u+vec2(.01,0),t)-p; vec3 b=pano(u+vec2(0,.01),t)-p; VERTEX=p; NORMAL=normalize(cross(b,a)); }
float ponta(vec2 p){ const float an=0.6283185; float a=mod(atan(p.x,p.y)+an,2.0*an)-an; vec2 q=length(p)*vec2(cos(a),abs(sin(a))); vec2 k=vec2(1.0,0.0); vec2 e=0.382*vec2(cos(an),sin(an))-k; vec2 w=q-k; return (e.x*w.y-e.y*w.x)/length(e); }
void fragment(){ vec3 c=vec3(.74,.73,.69)*(.85+.25*texture(ruido,u*3.0).r); float e=step(0.0,ponta(vec2((u.x-.5)*1.5,.44-u.y)/.17)); c=mix(c,vec3(.50,.012,.014),e); ALBEDO=c; ROUGHNESS=.75; if(!FRONT_FACING) NORMAL=-NORMAL; BACKLIGHT=vec3(.12); }"""
	c.material_override = _capa; p.add_child(c)
func _process(dt: float) -> void:
	_tm += dt; parado(_tm * .8); r("cabeca", 0, sin(_tm * .3) * .05); r("coluna", .01)
	for l in [["_e", 1.0], ["_d", -1.0]]: r("braco" + l[0], .02, 0, .16 * l[1]); r("antebraco" + l[0], -.30, 0, 0); r("coxa" + l[0], 0, 0, .09 * l[1])
	if soco >= 0: # punho direito: recolhe e estica
		var u := soco; r("coluna", .04 + .10 * u, lerpf(-.32, .38, u)); r("peito", 0, lerpf(-.22, .25, u)); r("cabeca", 0, lerpf(.42, -.5, u)); r("braco_d", lerpf(.75, -1.52, u), lerpf(0.0, .20, u), lerpf(-.25, 0.0, u)); r("antebraco_d", lerpf(-1.75, -.04, u)); r("braco_e", lerpf(-.7, .35, u), 0, .2); r("antebraco_e", lerpf(-1.2, -1.5, u)); r("coxa_e", -.35 * u); r("canela_e", .35 * u); r("coxa_d", .28 * u)
