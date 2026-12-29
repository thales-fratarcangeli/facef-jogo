class_name Satelite extends Node3D
## Especial do Talão: notebook, satélite em órbita e um raio que tira metade da vida do Facef. Todos assistem.
const PALCO := Vector3(-300, 0, -300); const ORBITA := Vector3(-300, 2000, -300); const RECARGA := 90.0; const CENAS := ["satelite", "helicoptero", "protesto", "joia", "livro", "colapso"]; const USOS := 2 # vezes no jogo inteiro, mesmo morrendo e renascendo
const TERRA := """shader_type spatial; render_mode unshaded, cull_disabled;
varying vec3 n; varying vec3 mundo; uniform vec3 eixo=vec3(1,0,0); uniform vec3 topo=vec3(0,1,0); uniform float lado=1.0; uniform float racha=0.0;
float h(vec3 p){ p=fract(p*.3183+.1); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float v(vec3 x){ vec3 i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fb(vec3 p){ float a=.5,s=0.0; for(int i=0;i<6;i++){ s+=a*v(p); p=p*2.03+7.1; a*=.5; } return s; }
void vertex(){ n=normalize(VERTEX); mundo=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float t=fb(n*4.0); float terra=smoothstep(.49,.52,t); vec3 c=mix(vec3(.008,.035,.11),mix(vec3(.035,.085,.025),vec3(.20,.15,.075),smoothstep(.52,.68,fb(n*9.0+3.0))),terra);
	float nu=smoothstep(.56,.80,fb(n*vec3(7.0,11.0,7.0)+vec3(TIME*.01,0,0))); c=mix(c,vec3(.75),nu*.85);
	float s=clamp(dot(n,normalize(vec3(.5,.75,.55))),0.0,1.0); c*=.02+.85*s;
	float r=pow(1.0-clamp(dot(n,normalize(CAMERA_POSITION_WORLD-mundo)),0.0,1.0),3.0); ALBEDO=c+vec3(.16,.42,1.0)*r*(.15+s)*.55;
	// A rachadura corre a partir de onde o raio bateu; depois cada metade fica com o seu lado
	float d=dot(n,eixo)+(fb(n*6.0+11.0)-.5)*.16+(fb(n*24.0)-.5)*.05; if(d*lado<0.0) discard;
	float corre=smoothstep(racha*3.4,racha*3.4-.25,acos(clamp(dot(n,topo),-1.0,1.0)))*step(.001,racha); float ad=abs(d);
	vec3 lava=mix(vec3(1.6,.22,.02),vec3(6.0,3.2,.9),smoothstep(.03,.0,ad)); ALBEDO=mix(ALBEDO,lava,smoothstep(.045,.012,ad)*corre); ALBEDO+=vec3(1.0,.25,.04)*smoothstep(.22,.0,ad)*corre*.5;
	if(!FRONT_FACING) ALBEDO=vec3(1.5,.30,.04)*(.35+fb(n*14.0));
}"""
const NUCLEO := """shader_type spatial; render_mode unshaded, cull_disabled;
float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5); }
float v(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ float a=.5,s=0.0; for(int i=0;i<5;i++){ s+=a*v(p); p=p*2.1+3.7; a*=.5; } return s; }
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); if(r>.985) discard; float q=fb(p*7.0+TIME*.05); float k=r+(q-.5)*.16;
	vec3 c=mix(vec3(5.5,4.0,1.8),vec3(3.2,1.1,.12),smoothstep(.12,.38,k)); c=mix(c,vec3(1.1,.16,.02)*(.4+1.3*q),smoothstep(.36,.62,k)); c=mix(c,vec3(.16,.05,.03)*(.4+q),smoothstep(.78,.92,k)); ALBEDO=c+vec3(2.0,.5,.05)*pow(1.0-abs(q-.5)*2.0,14.0)*smoothstep(.95,.5,r); }"""
var nivel; var _cam: Camera3D; var _ui: CanvasLayer; var _branco: ColorRect; var _fala: Label; var _de := Transform3D(); var _ate := Transform3D(); var _tc := 0.0; var _dc := 1.0; var _t := 0.0; var _treme := 0.0; var _pulou := false; var _parados := []; var _talao: Boneco; var _tecla := 0.0; var _sat: Node3D; var _antes := {}; var _terra: Node3D; var _metades := []; var _dem: Demolicao
func _ready() -> void:
	nivel.em_cena = true; nivel.hud.cena(true); var j = nivel.jogador; j.velocity = Vector3.ZERO; j.set_process(false); j.set_physics_process(false); j._metra.girar(false, 9)
	for c in nivel.get_children(): if c is Criatura or c is Mini or c is Boleto or c is Bicho: _parados.append([c, c.is_physics_processing()]); c.set_physics_process(false)
	if is_instance_valid(nivel.facef): nivel.facef._laser.apagar()
	_ui = CanvasLayer.new(); _ui.layer = 0; add_child(_ui); _branco = ColorRect.new(); _branco.color = Color.WHITE; _branco.set_anchors_preset(Control.PRESET_FULL_RECT); _branco.mouse_filter = Control.MOUSE_FILTER_IGNORE; _branco.modulate.a = 0; _ui.add_child(_branco)
	for y in [0, 1]: var c := ColorRect.new(); c.color = Color.BLACK; _ui.add_child(c); c.set_anchors_preset(Control.PRESET_TOP_WIDE if y == 0 else Control.PRESET_BOTTOM_WIDE); c.offset_top = 0 if y == 0 else -70; c.offset_bottom = 70 if y == 0 else 0
	_fala = Label.new(); _ui.add_child(_fala); _fala.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _fala.offset_top = -56; _fala.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _fala.add_theme_font_size_override("font_size", 23)
	_cam = Camera3D.new(); _cam.far = 4000; _cam.near = .03; _cam.fov = 48; add_child(_cam); _cam.make_current(); _palco(); _orbita()
	if _derruba(): _dem = Demolicao.criar(nivel, self)
	_cena()
func _derruba() -> bool: return not nivel.onibus and not nivel.destruida and (get_script() as Script).get_global_name() in [&"Satelite", &"Helicoptero"] ## Só as cenas que põem a faculdade abaixo.
func _fora(chega: Callable) -> void:
	## A faculdade inteira, vista de fora, no instante em que o ataque chega. Só na primeira vez.
	if not _dem or _pulou: return
	var o := Demolicao.EX; _limpar_ceu(Color(.045, .062, .115), 2.6); _dem.visible = true; _cam.fov = 50; _branco.modulate.a = 0
	_plano(o, Vector3(-11, 1.7, 25), Vector3(1, 4.6, 0), Vector3(-9.5, 1.7, 23), Vector3(1, 4.8, 0), 1.9); _som("vento", 0); await _esp(1.0); await chega.call(o)
	_treme = 2.4; _branco.color = Color(1, .88, .68); _branco.modulate.a = .85; create_tween().tween_property(_branco, "modulate:a", 0.0, .35); _som("mega", 12); _som("explosao", 9, .6); _dem.explodir(self); _plano(o, Vector3(-9.5, 1.7, 23), Vector3(1, 4.8, 0), Vector3(-13, 2.6, 31), Vector3(0, 6.5, 0), 3.2); await _esp(3.1)
	_dem.visible = false; _devolver_ceu(); _branco.color = Color.WHITE
func _m(c: Color, r := .5, me := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r; m.metallic = me; return m
func _luzm(c: Color, e: float) -> StandardMaterial3D: var m := _m(Color.BLACK); m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e; return m
func _bloco(pai: Node3D, t: Vector3, p: Vector3, m: Material, giro := Vector3.ZERO) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.rotation = giro; i.material_override = m; pai.add_child(i); return i
func _cil(pai: Node3D, r0: float, r1: float, h: float, p: Vector3, m: Material, giro := Vector3.ZERO) -> MeshInstance3D: var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = r0; c.top_radius = r1; c.height = h; c.radial_segments = 28; i.mesh = c; i.position = p; i.rotation = giro; i.material_override = m; pai.add_child(i); return i
func _palco() -> void:
	var n := Node3D.new(); n.position = PALCO; add_child(n); var par: Material = nivel.mat("rough_plaster_broken", Color(.42, .44, .48), .9); _bloco(n, Vector3(9, .1, 9), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.4, .4, .42), .7)); _bloco(n, Vector3(9, 4, .1), Vector3(0, 2, -2.2), par); _bloco(n, Vector3(9, 4, .1), Vector3(0, 2, 3.6), par)
	_talao = Elenco.corpo("talao"); n.add_child(_talao); var pc := Node3D.new(); pc.position = Vector3(0, 1.10, .40); n.add_child(pc); var casca := _m(Color(.10, .10, .11), .35, .6)
	_bloco(pc, Vector3(.36, .018, .25), Vector3.ZERO, casca); _bloco(pc, Vector3(.31, .004, .12), Vector3(0, .011, -.02), _m(Color(.02, .02, .022), .7)); var tampa := Node3D.new(); tampa.position = Vector3(0, .01, .125); tampa.rotation.x = .32; pc.add_child(tampa)
	_bloco(tampa, Vector3(.36, .24, .012), Vector3(0, .12, .006), casca); _bloco(tampa, Vector3(.335, .21, .002), Vector3(0, .122, -.002), _luzm(Color(.02, .16, .07), 1.4))
	for x in [["ALVO TRAVADO", .060, 34, Color(1, .25, .15)], ["FACEF", .005, 74, Color(.5, 1, .6)], ["[ENTER]  DISPARAR", -.058, 30, Color(.7, 1, .8)]]: var l := Label3D.new(); l.text = x[0]; l.font_size = x[2]; l.pixel_size = .00085; l.modulate = x[3]; l.position = Vector3(0, .122 + x[1], -.006); l.rotation.y = PI; l.shaded = false; tampa.add_child(l)
	var g := OmniLight3D.new(); g.position = Vector3(0, 1.32, .38); g.light_color = Color(.35, 1, .55); g.light_energy = .45; g.omni_range = 2.0; n.add_child(g); var s := SpotLight3D.new(); s.position = Vector3(1.8, 3.2, 2.4); n.add_child(s); s.look_at(PALCO + Vector3(0, 1.2, 0)); s.light_energy = 14; s.spot_range = 9; s.spot_angle = 32; s.light_color = Color(.72, .82, 1); s.shadow_enabled = Jogo.op.qualidade > 0
func _orbita() -> void:
	var o := Node3D.new(); o.position = ORBITA; add_child(o); _terra = Node3D.new(); _terra.position = Vector3(-60, -700, -330); o.add_child(_terra)
	var bg := Basis.from_euler(Vector3(.4, 1.1, 0)); var e := SphereMesh.new(); e.radius = 600; e.height = 1200; e.radial_segments = 160; e.rings = 80; var sh := Shader.new(); sh.code = TERRA; var sl := Shader.new(); sl.code = NUCLEO
	for l in [1.0, -1.0]: # duas metades encostadas; por dentro, crosta, manto e núcleo
		var me := Node3D.new(); _terra.add_child(me); var te := MeshInstance3D.new(); te.mesh = e; te.basis = bg; var sm := ShaderMaterial.new(); sm.shader = sh; sm.set_shader_parameter("lado", l); sm.set_shader_parameter("eixo", bg.inverse() * Vector3.RIGHT); sm.set_shader_parameter("topo", bg.inverse() * Vector3(20, 510, 180).normalized()); te.material_override = sm; me.add_child(te)
		var dq := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1200, 1200); dq.mesh = qm; dq.rotation.y = PI / 2; var lm := ShaderMaterial.new(); lm.shader = sl; dq.material_override = lm; dq.visible = false; me.add_child(dq); _metades.append([me, sm, dq, l])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := BoxMesh.new(); q.size = Vector3.ONE; q.material = _luzm(Color(.9, .95, 1), 2.2); mm.mesh = q; mm.instance_count = 700
	for i in 700: var d := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized(); mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * randf_range(3.0, 9.0)), d * 3000))
	var es := MultiMeshInstance3D.new(); es.multimesh = mm; o.add_child(es)
	_sat = Node3D.new(); o.add_child(_sat); var ouro := _m(Color(.80, .52, .16), .28, 1); var prata := _m(Color(.75, .76, .78), .3, .9); var painel := _m(Color(.02, .05, .20), .18, .6); painel.emission_enabled = true; painel.emission = Color(.01, .03, .12)
	_bloco(_sat, Vector3(1.6, 2.2, 1.6), Vector3.ZERO, ouro); _bloco(_sat, Vector3(1.7, .18, 1.7), Vector3(0, 1.1, 0), prata); _bloco(_sat, Vector3(1.7, .18, 1.7), Vector3(0, -1.1, 0), prata)
	for s in [-1, 1]:
		_cil(_sat, .06, .06, 1.4, Vector3(1.4 * s, 0, 0), prata, Vector3(0, 0, PI / 2))
		for k in 3: var c := Vector3((2.9 + k * 1.95) * s, 0, 0); _bloco(_sat, Vector3(1.85, 2.3, .05), c, painel); for a in 5: _bloco(_sat, Vector3(.018, 2.3, .06), c + Vector3(-.74 + a * .37, 0, 0), prata)
		for k in 3: for a in 4: _bloco(_sat, Vector3(1.85, .018, .06), Vector3((2.9 + k * 1.95) * s, -.7 + a * .46, 0), prata)
	_cil(_sat, .12, .95, .45, Vector3(0, 1.55, 0), prata); _cil(_sat, .03, .03, .9, Vector3(0, 1.8, 0), prata); _cil(_sat, .22, .5, 1.1, Vector3(0, -1.7, 0), prata); _cil(_sat, .20, .20, .1, Vector3(0, -2.25, 0), _luzm(Color(.3, .7, 1), 6)).name = "Boca"
	_sat.rotation = Vector3(.25, .5, .18); var sol := DirectionalLight3D.new(); sol.name = "Sol"; sol.rotation = Vector3(-.45, .55, 0); sol.light_energy = 3.0; sol.visible = false; o.add_child(sol)
func _feixe(raio: float, cor: Color) -> Node3D:
	var n := Node3D.new(); add_child(n)
	for x in [[.55, Color(6, 8, 10), 1.2], [1.7, Color(cor.r, cor.g, cor.b), 2.2]]:
		var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, blend_add, cull_back, fog_disabled, shadows_disabled; uniform vec3 cor; uniform float d; void fragment(){ float f=clamp(dot(NORMAL,VIEW),0.0,1.0); ALBEDO=cor; ALPHA=pow(f,d)*.9; }"
		m.set_shader_parameter("cor", Vector3(x[1].r, x[1].g, x[1].b)); m.set_shader_parameter("d", x[2]); var i := _cil(n, raio * x[0], raio * x[0], 1.0, Vector3.ZERO, m); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; (i.mesh as CylinderMesh).cap_top = false; (i.mesh as CylinderMesh).cap_bottom = false
	return n
func _ligar(n: Node3D, a: Vector3, b: Vector3, g := 1.0) -> void:
	var y := (b - a).normalized(); var x := (Vector3.UP.cross(y) if absf(y.y) < .95 else Vector3.RIGHT.cross(y)).normalized(); n.global_transform = Transform3D(Basis(x * g, y * a.distance_to(b), x.cross(y) * g), (a + b) / 2)
func _plano(o: Vector3, p0: Vector3, a0: Vector3, p1: Vector3, a1: Vector3, s: float) -> void: _de = Transform3D(Basis(), o + p0).looking_at(o + a0); _ate = Transform3D(Basis(), o + p1).looking_at(o + a1); _tc = 0; _dc = s; _process(0)
func _esp(s: float) -> void:
	var t := 0.0
	while t < s and not _pulou:
		await get_tree().process_frame
		if not get_tree().paused: t += get_process_delta_time()
func _som(n: String, db := 0.0, tom := 1.0) -> void: if not _pulou: Jogo.tocar(n, db, tom)
func _process(dt: float) -> void:
	if not Rede.ativo and _t > .5 and Input.is_action_just_pressed("interagir"): _pulou = true # a própria tecla que pegou o item não pula a cena
	_t += dt; _tc += dt; _treme = move_toward(_treme, 0, dt * 1.1); _cam.global_transform = _de.interpolate_with(_ate, smoothstep(0, 1, clampf(_tc / _dc, 0, 1))); _cam.rotate_object_local(Vector3.RIGHT, sin(_t * 41) * .03 * _treme + sin(_t * 1.3) * .003); _cam.rotate_object_local(Vector3.UP, sin(_t * 33) * .03 * _treme)
	_poses(dt)
func _limpar_ceu(fundo: Color, claro: float) -> void:
	var a: Environment = nivel.amb; _antes = {"fog_enabled": a.fog_enabled, "volumetric_fog_enabled": a.volumetric_fog_enabled, "background_color": a.background_color, "ambient_light_energy": a.ambient_light_energy, "ambient_light_color": a.ambient_light_color, "background_mode": a.background_mode, "reflected_light_source": a.reflected_light_source, "sky": a.sky, "fog_sky_affect": a.fog_sky_affect}
	a.fog_enabled = false; a.volumetric_fog_enabled = false; a.background_color = fundo; a.ambient_light_energy = claro; Ceu.tirar(a)
func _devolver_ceu() -> void:
	for k in _antes: nivel.amb.set(k, _antes[k])
	_antes = {}
func _poses(dt: float) -> void:
	_sat.rotate_y(dt * .05); _talao.parado(_t); _talao.r("cabeca", .30); _tecla = move_toward(_tecla, 0, dt * 4)
	for l in [["_e", 1.0], ["_d", -1.0]]: _talao.r("braco" + l[0], -.38, 0, .10 * l[1]); _talao.r("antebraco" + l[0], -1.18 + (.22 * _tecla if l[1] < 0 else 0.0), -.35 * l[1])
func _cena() -> void:
	# 1. O notebook
	_plano(PALCO, Vector3(-.36, 1.92, -.16), Vector3(0, 1.17, .55), Vector3(-.24, 1.72, -.02), Vector3(0, 1.19, .55), 1.9); _som("carga", -6, 1.4); await _esp(1.5)
	_plano(PALCO, Vector3(-.75, 1.30, 1.55), Vector3(0, 1.42, 0), Vector3(-.55, 1.35, 1.25), Vector3(0, 1.45, 0), 1.8); _fala.text = Falas.texto("s01"); Falas.tocar("s01", self, 7); await _esp(1.0); _tecla = 1.0; _som("seco", 4, 1.7); await _esp(.8); _fala.text = ""
	# 2. O satélite
	_limpar_ceu(Color.BLACK, .12); var sol: DirectionalLight3D = _sat.get_parent().get_node("Sol"); sol.visible = true
	_plano(ORBITA, Vector3(11, 5.5, 13), Vector3(0, -1.5, 0), Vector3(7, 3.5, 15), Vector3(-1, -3.5, 0), 3.6); _som("gemido2", -4, .35); await _esp(.9); _som("carga", 4, .7); var bola := OmniLight3D.new(); bola.light_color = Color(.4, .75, 1); bola.omni_range = 14; bola.light_energy = 0; _sat.add_child(bola); bola.position.y = -3; create_tween().tween_property(bola, "light_energy", 14.0, .9); await _esp(1.0)
	var fx := _feixe(.45, Color(.25, .65, 2.2)); var boca: Vector3 = _sat.get_node("Boca").global_position; var alvo := ORBITA + Vector3(-40, -190, -150); _treme = .6; _som("raio", 8, .6); _som("explosao", 0, .5); var u := 0.0
	while u < 1.0 and not _pulou: await get_tree().process_frame; u += get_process_delta_time() / .35; _ligar(fx, boca, boca.lerp(alvo, minf(u, 1)), 1.0)
	await _esp(1.1)
	# 2b. A Terra racha e parte ao meio
	var cen := ORBITA + _terra.position; _cam.fov = 50; _plano(cen, Vector3(60, 420, 1500), Vector3(0, 40, 0), Vector3(-40, 300, 1950), Vector3(0, 0, 0), 4.2); _ligar(fx, cen + Vector3(150, 1500, 600), cen + Vector3(20, 555, 195), 16.0); _som("carga", 2, .4); _treme = .5
	create_tween().tween_method(func(x: float): for m in _metades: m[1].set_shader_parameter("racha", x), 0.0, 1.0, 1.2); await _esp(1.25)
	_treme = 2.0; _som("mega", 12, .7); _som("morte", -2, .4); fx.visible = false; _branco.modulate.a = .9; create_tween().tween_property(_branco, "modulate:a", 0.0, .6); for m in _metades: m[2].visible = true
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_method(func(x: float):
		for m in _metades: m[0].position = Vector3(210.0 * x * m[3], -25 * x, 0); m[0].rotation = Vector3(0, .62 * x * m[3], -.10 * x * m[3]), 0.0, 1.0, 2.8)
	Ruina.bola(self, cen + Vector3(0, 430, 330), 230, 2.4); Ruina.onda(self, cen, 1300); var pd := _m(Color(.10, .05, .03), .9); pd.emission_enabled = true; pd.emission = Color(1, .22, .03); pd.emission_energy_multiplier = .8
	for k in 70: var bl := _bloco(self, Vector3(randf_range(8, 46), randf_range(8, 34), randf_range(8, 40)), Vector3.ZERO, pd, Vector3(randf(), randf(), randf()) * TAU); var an := randf() * TAU; var o0 := cen + Vector3(randf_range(-40, 40), cos(an) * randf_range(100, 560), absf(sin(an)) * randf_range(100, 560)); bl.global_position = o0; var tw := bl.create_tween().set_parallel(); tw.tween_property(bl, "global_position", o0 + (o0 - cen) * randf_range(.3, .9) + Vector3(randf_range(-260, 260), 0, 0), 3.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(bl, "rotation", Vector3(randf(), randf(), randf()) * 9, 3.4)
	await _esp(2.9)
	fx.queue_free(); _terra.visible = false; sol.visible = false; _devolver_ceu()
	# 3. O impacto
	var f = nivel.facef
	if is_instance_valid(f): await _impacto(f)
	else: nivel.destruir()
	_fim()
func _lado_livre(f, c: Vector3, gig: bool) -> Vector3:
	var dir := Vector3(0, 0, -1); var dist := 16.0
	if not gig: # acha o lado com mais espaço para a câmera
		dist = 0.0; var melhor := -9.0
		for k in 16:
			var d := Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)); var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + d * 6.5, 17 | 32)); var l: float = c.distance_to(h.position) - .35 if h else 6.2
			var nota: float = l + d.dot(f.global_basis.z) * 1.6 # de preferência de frente
			if nota > melhor: melhor = nota; dist = l; dir = d
	return dir * dist + (Vector3(5, 3.0, 0) if gig else Vector3(0, .35, 0))
func _impacto(f) -> void:
	var gig: bool = f is Gigante; var c: Vector3 = f.centro(); var chao := Vector3(c.x, f.global_position.y, c.z); var p := _lado_livre(f, c, gig); var dir := (p * Vector3(1, 0, 1)).normalized(); _plano(c, p, Vector3(0, .1, 0), p * .93, Vector3.ZERO, 2.4); _cam.fov = 60
	var g := 3.2 if gig else 1.0; var luz := OmniLight3D.new(); luz.light_color = Color(.55, .8, 1); luz.omni_range = 12 * g; luz.light_energy = 0; add_child(luz); luz.global_position = c + dir * 1.2; await _esp(.35)
	var fx := _feixe(.55 * g, Color(.25, .65, 2.2)); _ligar(fx, chao, chao + Vector3.UP * 80); luz.light_energy = 24; _treme = 1.3; _som("raio", 10, .5); var u := 0.0
	while u < .55 and not _pulou: await get_tree().process_frame; u += get_process_delta_time(); _ligar(fx, chao, chao + Vector3.UP * 80, 1 + sin(u * 80) * .2)
	luz.visible = false; fx.visible = false
	await _fora(func(o: Vector3):
		var fy := _feixe(1.5, Color(.25, .65, 2.2)); var h := 0.0; _som("raio", 10, .5); _treme = 1.0
		while h < .8 and not _pulou: await get_tree().process_frame; h += get_process_delta_time(); _ligar(fy, o + Vector3(0, 7 if h > .15 else 60.0 - h * 350, -6), o + Vector3(0, 150, -6), 1 + sin(h * 80) * .2)
		fy.queue_free())
	# Mega explosão: o lugar inteiro vai pelos ares. Só o host tira a vida, uma vez.
	_treme = 2.5; _branco.modulate.a = 1.0; create_tween().tween_property(_branco, "modulate:a", 0.0, .7); _som("mega", 12); _som("explosao", 8, .7); fx.queue_free(); luz.queue_free(); nivel.destruir(); if nivel.ruina: nivel.ruina.fender(chao)
	if is_instance_valid(f):
		if not f.fantoche: f.dano_puro(f.vida * .5) # metade do que resta: o raio sozinho nunca mata
		f.irado = true
		f.pedacos.ao_acaso(10)
		if f.estado == f.E.MORTO: f.set_physics_process(true)
	# Visto de fora
	_cam.fov = 58; var area := Vector3(9, 2, 7) if not gig else Vector3(8, 3, 14); var pedra: Material = nivel.mat("cracked_concrete_wall", Color(.45, .42, .38), .9)
	if gig: _plano(chao, Vector3(17, 12, -13), Vector3(0, 4, 2), Vector3(20, 16, -17), Vector3(0, 5, 2), 2.8)
	else: _plano(chao, Vector3(6, 13, 21), Vector3(0, 2, 0), Vector3(9, 19, 27), Vector3(0, 3, 0), 2.8)
	var cl := OmniLight3D.new(); cl.light_color = Color(1, .55, .22); cl.omni_range = 45; cl.light_energy = 34; add_child(cl); cl.global_position = chao + Vector3.UP * 7; create_tween().tween_property(cl, "light_energy", 9.0, 2.4)
	Ruina.bola(self, chao + Vector3.UP * 2, 11.0, 2.2); Ruina.onda(self, chao + Vector3.UP * .6, 26.0); Ruina.destrocos(self, chao, 60, area, 9.0, pedra, chao.y)
	for k in 7:
		await _esp(.14); Ruina.bola(self, chao + Vector3(randf_range(-1, 1) * area.x * 1.3, randf_range(.5, 3), randf_range(-1, 1) * area.z), randf_range(3.0, 6.0), randf_range(1.1, 1.9)); _treme = maxf(_treme, 1.2); if k % 3 == 1: _som("explosao", 2, randf_range(.55, .8))
	await _esp(1.6)
	# De volta ao Facef, no meio dos escombros
	if is_instance_valid(f):
		c = f.centro(); _plano(c, p * .95, Vector3(0, .1, 0), p * .8, Vector3(0, .25, 0), 1.6); _treme = .3
		if f.estado != f.E.MORTO: f.falar("rugido", 8, .6 if gig else .85); _fala.text = "O FACEF SOBREVIVEU... E FICOU FURIOSO"
		await _esp(1.6)
func _fim() -> void:
	for x in _parados: if is_instance_valid(x[0]): x[0].set_physics_process(x[1] or (x[0] is Criatura and x[0].estado == x[0].E.MORTO))
	var j = nivel.jogador; nivel.em_cena = false; j.camera.make_current(); j.set_process(true); j.set_physics_process(true); nivel.hud.cena(false); nivel.hud.morreu(j.morto); j.tremer(.6)
	if not nivel.onibus: nivel._portais() # a câmera saiu do palco: mostra a sala na hora, sem piscar
	queue_free()
func _voz(id: String, minimo := 0.0, texto := "") -> void:
	## Legenda e voz gravada, pelo tempo da fala.
	if _pulou: return
	_fala.text = texto if texto else Falas.texto(id); Falas.tocar(id, self, 7); await _esp(maxf(minimo, Falas.dura(id) + .15)); _fala.text = ""
