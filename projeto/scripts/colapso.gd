class_name Colapso extends CenaFacef
## Especial do CEO, "Black Monday": o gráfico que vale a existência do Facef despenca, leva o planeta junto e vira uma singularidade.
const FORCA := .50; const MUNDO := Vector3(-2400, 0, -2400); const VERM := Color(1, .06, .03)
const VELA := """shader_type spatial; render_mode unshaded, fog_disabled, shadows_disabled; uniform float brilho=1.0; varying vec3 p; varying vec3 t;
void vertex(){ p=VERTEX; t=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)); }
void fragment(){ vec3 a=(.5-abs(p))*t; float e=min(max(a.x,a.y),min(max(a.y,a.z),max(a.x,a.z))); float b=smoothstep(.10,.0,e/min(t.x,min(t.y,t.z))); float v=.5+.5*sin(p.y*t.y/t.x*5.0+TIME*7.0);
	ALBEDO=(vec3(.42,.008,.006)*(.55+.35*v)+vec3(2.6,.20,.10)*b)*brilho; }"""
const RUIDO := """
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float v(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ float a=.5,s=0.0; for(int i=0;i<5;i++){ s+=a*v(p); p=mat2(vec2(1.6,1.2),vec2(-1.2,1.6))*p+7.1; a*=.5; } return s; }
"""
const TERRENO := """shader_type spatial; uniform float esmaga=0.0; uniform float frente=0.0; uniform float racha=0.0; varying vec2 q; varying float alto; varying float amassou;""" + RUIDO + """
float serra(vec2 p){ float a=.55,s=0.0; for(int i=0;i<6;i++){ float n=1.0-abs(2.0*v(p)-1.0); s+=a*n*n; p=mat2(vec2(1.6,1.2),vec2(-1.2,1.6))*p+3.7; a*=.47; } return s; }
float fenda(vec2 p){ p+=(vec2(fb(p*2.0),fb(p*2.0+9.0))-.5)*.9; vec2 i=floor(p),f=fract(p); float d1=9.0,d2=9.0; for(int x=-1;x<=1;x++) for(int y=-1;y<=1;y++){ vec2 o=vec2(float(x),float(y)); vec2 c=o+vec2(h(i+o),h(i+o+31.7))-f; float d=length(c); if(d<d1){ d2=d1; d1=d; } else if(d<d2) d2=d; } return d2-d1; }
float peso(vec2 p){ return esmaga*smoothstep(frente,frente-50.0,length(p)); }
float altura(vec2 p){ float m=smoothstep(-30.0,50.0,p.x+(fb(p*.012)-.5)*90.0); float t=mix(-15.0,4.0+serra(p*.0135+4.0)*64.0,m); float k=peso(p); return mix(t,t*.10+fb(p*.06)*3.0,k); }
void vertex(){ q=VERTEX.xz; float e=1.2; float a=altura(q); alto=a; amassou=peso(q); NORMAL=normalize(vec3(a-altura(q+vec2(e,0)),e,a-altura(q+vec2(0,e)))); VERTEX.y=a-smoothstep(.10,.0,fenda(q*.02))*7.0*racha; }
void fragment(){ vec3 n=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); float g=fb(q*.5); vec3 c=mix(vec3(.055,.075,.030),vec3(.17,.145,.12),smoothstep(.90,.68,n.y+g*.12)); c=mix(c,vec3(.72,.76,.82),smoothstep(28.0,36.0,alto+g*9.0)*smoothstep(.45,.7,n.y)); c=mix(vec3(.22,.18,.12),c,smoothstep(-1.0,3.5,alto+g*2.0));
	c=mix(c,vec3(.075,.058,.050)*(.5+g),amassou*.85); ALBEDO=c*(.65+.6*fb(q*2.3)); ROUGHNESS=.95; SPECULAR=.15; float d=fenda(q*.02); EMISSION=(vec3(4.5,1.1,.10)*smoothstep(.035,.0,d)+vec3(1.0,.12,.01)*smoothstep(.15,.0,d)*.6)*racha*(.6+.8*g); }"""
const RACHAS := """float cr=abs(fb(n*3.3+5.0)-.5)*2.0; float cf=abs(fb(n*8.0+21.0)-.5)*2.0; ALBEDO=mix(ALBEDO,vec3(.075,.030,.022)*(.4+t),queda*.80*(1.0-terra*.4)); ALBEDO+=(vec3(5.0,1.1,.12)*smoothstep(.055*queda,.0,cr)+vec3(1.6,.20,.03)*smoothstep(.16*queda,.0,cr)*.6+vec3(2.6,.5,.05)*smoothstep(.05*queda,.0,cf)*.7)*step(.01,queda);
	if(!FRONT_FACING)"""
const BRASA := """shader_type spatial; render_mode unshaded, fog_disabled; uniform float calor=1.0; varying vec3 n;
float h(vec3 p){ p=fract(p*.3183+.1); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float v(vec3 x){ vec3 i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fb(vec3 p){ float a=.5,s=0.0; for(int i=0;i<5;i++){ s+=a*v(p); p=p*2.03+7.1; a*=.5; } return s; }
void vertex(){ n=normalize(VERTEX); }
void fragment(){ float f=fb(n*3.5+vec3(0,TIME*.5,0)); float r=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0); vec3 c=mix(vec3(.10,.012,.02),vec3(3.0,.42,.05),smoothstep(.34,.60,f)); c=mix(c,vec3(5.0,3.2,1.6),smoothstep(.55,.75,f)*calor); ALBEDO=c*(.5+calor)+vec3(2.4,.35,.06)*r*r; }"""
const VAZIO := """shader_type spatial; render_mode unshaded, fog_disabled, blend_premul_alpha, depth_draw_never, cull_disabled; uniform float forca=1.0;
float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5); }
float v(vec2 x){ vec2 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1].xyz),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); }
void fragment(){ vec2 p=UV*2.0-1.0; float r=length(p); vec2 g=normalize(p+1e-5); float gira=TIME*5.0+1.4/(r+.08); vec2 w=mat2(vec2(cos(gira),sin(gira)),vec2(-sin(gira),cos(gira)))*g; float n=v(w*3.0+r*9.0)*.6+v(w*8.0-r*17.0)*.4;
	float disco=smoothstep(.20,.27,r)*pow(max(1.0-r,0.0),2.2); float aro=smoothstep(.035,.0,abs(r-.225)); float buraco=smoothstep(.235,.205,r); vec3 c=(vec3(3.4,.16,.06)*disco*(.25+1.9*n)+vec3(6.0,1.6,.9)*aro)*forca; ALBEDO=c*(1.0-buraco); ALPHA=clamp(max(buraco,disco*1.2),0.0,1.0)*min(forca,1.0); }"""
var _ceo: Boneco; var _rel: Node3D; var _olha := 0.0; var _dedo := 0.0; var _pt := []; var _tela: Node3D; var _holo := []; var _mv: ShaderMaterial; var _esp_: Espaco; var _aperto := 0.0; var _c0 := Vector3.ZERO; var _suga := []; var _ponteiro: Node3D; var _valor: Label3D; var _v := 100.0
func _shader(c: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = c; return m
func _palco() -> void:
	_mv = _shader(VELA); var n := Node3D.new(); n.position = PALCO; add_child(n); _bloco(n, Vector3(12, .1, 12), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.4, .4, .42), .7)); _bloco(n, Vector3(12, 6, .1), Vector3(0, 3, -3.4), nivel.mat("rough_plaster_broken", Color(.30, .30, .34), .9)); _ceo = Elenco.corpo("ceo"); n.add_child(_ceo); if nivel.reator_usado and nivel.reator_id == "ceo": _ceo.armadura()
	# relógio de ouro no pulso esquerdo
	_rel = Node3D.new(); n.add_child(_rel); _rel.top_level = true; var ouro := _m(Color(.83, .56, .16), .22, 1.0); var pulseira := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = .036; t.outer_radius = .046; pulseira.mesh = t; pulseira.material_override = ouro; pulseira.scale = Vector3(1, 2.4, 1); pulseira.rotation.x = PI / 2; _rel.add_child(pulseira)
	_cil(_rel, .027, .027, .012, Vector3(0, .044, 0), ouro); _cil(_rel, .0225, .0225, .002, Vector3(0, .0510, 0), _m(Color(.012, .012, .016), .18, .2)); var claro := _luzm(Color(1, .92, .75), .9)
	for k in 12: var a := k * TAU / 12; _bloco(_rel, Vector3(.0012, .0008, .0042), Vector3(sin(a) * .0190, .0524, cos(a) * .0190), claro, Vector3(0, a, 0))
	_ponteiro = Node3D.new(); _ponteiro.position.y = .0530; _rel.add_child(_ponteiro); _bloco(_ponteiro, Vector3(.0009, .0006, .017), Vector3(0, .0004, -.0070), _luzm(VERM, 2.4)); _bloco(_rel, Vector3(.0016, .0006, .0105), Vector3(.0030, .0528, -.0040), claro, Vector3(0, -.6, 0)); _bloco(_rel, Vector3(.0013, .0006, .0150), Vector3(-.0045, .0528, -.0050), claro, Vector3(0, .7, 0))
	# o gráfico de luz que ele puxa para baixo com o dedo
	_tela = Node3D.new(); _tela.position = Vector3(-.10, 1.26, .56); _tela.visible = false; n.add_child(_tela); _holo = _grafico(_tela, 12, .045, .34, .030, .0045); var lh := OmniLight3D.new(); lh.light_color = VERM; lh.omni_range = 2.2; lh.light_energy = .9; _tela.add_child(lh)
	for q in [[Vector3(2.0, 3.0, 2.6), 12.0, Color(1, .84, .70)], [Vector3(-2.6, 2.4, -1.2), 11.0, Color(1, .20, .14)]]: var s := SpotLight3D.new(); s.position = q[0]; n.add_child(s); s.look_at(PALCO + Vector3(0, 1.4, 0)); s.light_energy = q[1]; s.light_color = q[2]; s.spot_range = 9; s.spot_angle = 34; s.shadow_enabled = Jogo.op.qualidade > 0
func _grafico(pai: Node3D, n: int, dx: float, esc: float, larg: float, pavio: float) -> Array:
	## Velas vermelhas em sequência de queda, de `esc` até zero. Cada uma nasce de cima para baixo.
	var l := []; var r := RandomNumberGenerator.new(); r.seed = 1987; var v := 1.0
	for i in n:
		var alvo := lerpf(1.0, .03, pow((i + 1.0) / n, 1.25)); var fecha := minf(v - .012, alvo + r.randf_range(-.05, .04)); if i == n - 1: fecha = .0
		fecha = maxf(fecha, 0.0); var abre := minf(maxf(v + r.randf_range(0, .04), fecha + r.randf_range(.11, .24)), 1.12); var no := Node3D.new(); no.position = Vector3((i - (n - 1) * .5) * dx, abre * esc, 0); pai.add_child(no); var h := maxf(abre - fecha, .02) * esc; var c := MeshInstance3D.new(); var cx := BoxMesh.new(); c.mesh = cx; c.scale = Vector3(larg, h, larg); c.position.y = -h / 2; c.material_override = _mv; no.add_child(c)
		var p := MeshInstance3D.new(); p.mesh = cx; p.scale = Vector3(pavio, h * 1.0 + esc * .10, pavio); p.position.y = -h / 2; p.material_override = _mv; no.add_child(p); no.scale.y = .001; no.visible = false; l.append(no); v = fecha
	for no in l: for g in no.get_children(): g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l
func _mostra(l: Array, u: float) -> void:
	for i in l.size(): if is_instance_valid(l[i]): l[i].scale.y = clampf(u * l.size() - i, .001, 1.0); l[i].visible = l[i].scale.y > .01
func _brotar(l: Array, de: float, ate: float, s: float) -> void: create_tween().tween_method(func(u: float): _mostra(l, u), de, ate, s)
func _letreiro(pai: Node3D, p: Vector3, tam: float, texto: String) -> Label3D:
	var l := Label3D.new(); l.text = texto; l.font_size = 96; l.pixel_size = tam / 96.0; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.modulate = Color(1, .30, .22); l.outline_size = 18; l.outline_modulate = Color(.10, 0, 0); l.no_depth_test = true; l.render_priority = 5; l.outline_render_priority = 4; pai.add_child(l); l.position = p; return l
func _cotar(de: float, ate: float, s: float) -> void: create_tween().tween_method(func(x: float): _v = x; if is_instance_valid(_valor): _valor.text = ("F$ %.2f" % x).replace(".", ","), de, ate, s)
func _poses(dt: float) -> void:
	super(dt)
	if is_instance_valid(_f) and _f.has_meta("lugar") and _c0 != Vector3.ZERO: _f._corpo.scale = _c0 * Vector3(1 + .55 * _aperto, 1 - .88 * _aperto, 1 + .55 * _aperto)
	if _ceo.is_visible_in_tree():
		_ceo.parado(_t); var o := _ceo.global_position
		if _olha > .01:
			_ceo.r("cabeca", .34 * _olha, .10 * _olha); var repouso := o + Vector3(.26, .95, .10); _ceo.alcancar("braco_e", "antebraco_e", "mao_e", repouso.lerp(o + Vector3(-.02, 1.26, .33), _olha), Vector3(1, -.9, .1))
		if _dedo > .01: _ceo.r("cabeca", lerpf(-.05, .16, _dedo - 1.0) if _dedo > 1 else 0.0, -.08); _ceo.alcancar("braco_d", "antebraco_d", "mao_d", (o + Vector3(-.26, .95, .10)).lerp(o + Vector3(-.14, 1.56, .44), minf(_dedo, 1)) + Vector3(0, -.42 * maxf(0, _dedo - 1.0), 0), Vector3(-1, -.8, 0))
		var e := _ceo.esq; var a: Vector3 = e.global_transform * e.get_bone_global_pose(_ceo.o.antebraco_e).origin; var m: Vector3 = e.global_transform * e.get_bone_global_pose(_ceo.o.mao_e).origin; var eixo := (m - a).normalized(); var cabe: Vector3 = e.global_transform * e.get_bone_global_pose(_ceo.o.cabeca).origin + Vector3(0, .08, .12)
		var cima := cabe - m; cima = (cima - eixo * cima.dot(eixo)).normalized(); _rel.global_transform = Transform3D(Basis(cima.cross(eixo), cima, eixo), m - eixo * .022); _ponteiro.rotation.y = -floorf(_t * 4.0) * TAU / 60
	for p in _suga:
		if is_instance_valid(p[0]): var d: Vector3 = p[1] - p[0].global_position; p[2] += dt * 26.0; p[0].global_position += (d.normalized() * p[2] + d.normalized().cross(Vector3.UP) * p[2] * .7) * dt; p[0].rotation += Vector3(3, 5, 2) * dt; if d.length() < 1.2 * g: p[0].queue_free()
func _devolver(vezes: float) -> void: _soltar(); super(vezes)
func _soltar() -> void: if is_instance_valid(_f) and _c0 != Vector3.ZERO: _f._corpo.scale = _c0; _c0 = Vector3.ZERO
func _clarao(c: Color, a: float, s: float) -> void: _branco.color = c; _branco.modulate.a = a; create_tween().tween_property(_branco, "modulate:a", 0.0, s)
func _cena() -> void:
	# 1. O relógio
	_cam.fov = 42; _plano(PALCO, Vector3(-1.0, 1.45, 2.5), Vector3(0, 1.38, 0), Vector3(-.6, 1.5, 1.8), Vector3(0, 1.42, 0), 2.2); _som("coracao", 2, .7); create_tween().tween_property(self, "_olha", 1.0, .7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); await _esp(1.2)
	var w := _rel.global_position; _cam.fov = 30; _plano(w, Vector3(.05, .30, .24), Vector3(0, .02, 0), Vector3(-.03, .24, .16), Vector3(0, .02, 0), 1.6); for k in 4: _som("seco", 6, 1.8); await _esp(.27)
	_cam.fov = 34; _plano(PALCO, Vector3(.55, 1.52, 1.5), Vector3(0, 1.56, 0), Vector3(.30, 1.56, 1.15), Vector3(0, 1.58, 0), 3.4); create_tween().tween_property(self, "_olha", 0.0, .6); await _voz("y31")
	# 2. O sino toca, o céu escurece e o gráfico nasce no horizonte
	_montar_arena(190, Color(1, .45, .38)); if not _trazer(): _devolver_ceu(); _fim(); return
	_c0 = _f._corpo.scale; Ceu.por(nivel.amb, "noite", Color(1.0, .16, .12) * .20); nivel.amb.ambient_light_color = Color(1, .45, .40); _mexe = .3; var fundo := Node3D.new(); add_child(fundo); fundo.global_position = ARENA + Vector3(0, 12, -185); var gr := _grafico(fundo, 22, 21.0, 270.0, 16.0, 2.2); var lr := OmniLight3D.new(); lr.light_color = VERM; lr.omni_range = 150; lr.light_energy = 0; add_child(lr); lr.global_position = ARENA + Vector3(-20, 50, -70)
	_botar(Vector3.ZERO, PI); _som("sino", 8, .6); _som("vento", 4, .5); create_tween().tween_property(nivel.amb, "ambient_light_energy", .35, 1.6); create_tween().tween_property(lr, "light_energy", 6.0, 2.0); _brotar(gr, 0.0, .86, 2.6); _cam.fov = 74; _plano(ARENA, Vector3(2.2, .6, 5.2) * g, Vector3(0, 2.6, 0) * g, Vector3(1.6, .5, 6.2) * g, Vector3(-1, 5.2, 0) * g, 2.8); create_tween().tween_property(self, "_treme", .6, 2.2); await _esp(1.3); _som("sino", 8, .6); _som("mega", 0, .35); await _esp(1.4)
	_cam.fov = 40; _plano(ARENA, Vector3(-1.4, 1.0, -3.6) * g, Vector3(0, 1.5, 0) * g, Vector3(-1.0, .9, -2.8) * g, Vector3(0, 1.6, 0) * g, 1.1); _f.falar("rugido", 6, .7); await _esp(1.0)
	# 3. O planeta sob o peso da queda
	_devolver_ceu(); _chao.visible = false; fundo.visible = false; lr.visible = false; _visto = false; _limpar_ceu(Color(.050, .009, .008), .42); nivel.amb.ambient_light_color = Color(1, .62, .55); var mu := Node3D.new(); add_child(mu); mu.global_position = MUNDO
	var ter := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(760, 760); var sd: int = [120, 200, 300, 360][clampi(Jogo.op.qualidade, 0, 3)]; pl.subdivide_width = sd; pl.subdivide_depth = sd; ter.mesh = pl; var mt := _shader(TERRENO); ter.material_override = mt; ter.custom_aabb = AABB(Vector3(-380, -40, -380), Vector3(760, 140, 760)); mu.add_child(ter)
	var mar := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1600, 1600); mar.mesh = pm; var ma := _m(Color(.045, .13, .19), .22); ma.normal_enabled = true; ma.emission_enabled = true; ma.emission = Color(.03, .13, .20); ma.emission_energy_multiplier = .55; var rn := FastNoiseLite.new(); rn.frequency = .02; var tn := NoiseTexture2D.new(); tn.seamless = true; tn.as_normal_map = true; tn.bump_strength = 5.0; tn.noise = rn; ma.normal_texture = tn; ma.uv1_scale = Vector3(80, 80, 1); mar.material_override = ma; mar.position.y = -.5; mu.add_child(mar)
	var sol := DirectionalLight3D.new(); sol.rotation = Vector3(-.42, -.9, 0); sol.light_color = Color(1, .50, .36); sol.light_energy = 1.9; sol.shadow_enabled = Jogo.op.qualidade > 0; sol.directional_shadow_max_distance = 420; mu.add_child(sol)
	var vl := Node3D.new(); mu.add_child(vl); vl.position = Vector3(26, 100, -40); var corpo := MeshInstance3D.new(); corpo.mesh = BoxMesh.new(); corpo.scale = Vector3(30, 420, 30); corpo.position.y = 210; corpo.material_override = _mv; corpo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vl.add_child(corpo); var pav := MeshInstance3D.new(); pav.mesh = corpo.mesh; pav.scale = Vector3(3.5, 60, 3.5); pav.position.y = -30; pav.material_override = _mv; pav.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vl.add_child(pav)
	var lv := OmniLight3D.new(); lv.light_color = VERM; lv.omni_range = 190; lv.light_energy = 6; lv.position.y = 6; vl.add_child(lv); ter.position = Vector3(0, 0, 0); _cam.fov = 54; _plano(MUNDO, Vector3(-96, 52, 120), Vector3(24, 34, -40), Vector3(-80, 40, 100), Vector3(26, 22, -40), 4.0); _som("vento", 4, .4)
	var pd := _m(Color(.16, .12, .10), .95)
	for k in 3:
		var y: float = [66.0, 36.0, 4.0][k]; _som("raio", 2, .35); create_tween().tween_property(vl, "position:y", y, .55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); await _esp(.55)
		# cada degrau do gráfico é uma pancada mais forte
		var e0: float = [0.0, .34, .68][k]; var e1: float = [.34, .68, 1.0][k]; mt.set_shader_parameter("frente", 340.0); create_tween().tween_method(func(x: float): mt.set_shader_parameter("esmaga", x), e0, e1, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO); create_tween().tween_method(func(x: float): mt.set_shader_parameter("racha", x), e0 * .9, [.25, .6, 1.0][k], .7); create_tween().tween_property(mar, "position:y", [-3.5, -8.0, -17.0][k], .9)
		_treme = [1.2, 1.8, 2.8][k]; _som("mega", 8 + k * 3, .55 - k * .08); _som("explosao", 4 + k * 2, .45); Jogo.vibrar(.6 + k * .2, 1, .5); Ruina.onda(self, MUNDO + Vector3(26, 6, -40), 90.0 + k * 60); _clarao(Color(1, .30, .18), .35 + k * .2, .5)
		for j in 5 + k * 4: var an := randf() * TAU; Ruina.bola(self, MUNDO + Vector3(26 + cos(an) * randf_range(14, 60 + k * 20), 5, -40 + sin(an) * randf_range(14, 60 + k * 20)), randf_range(8, 13) + k * 4, randf_range(1.0, 1.8))
		Ruina.destrocos(self, MUNDO + Vector3(26, 0, -40), 16 + k * 14, Vector3(40, 6, 40), 26.0 + k * 10, pd, 0.0)
		if k == 1: _cam.fov = 62; _plano(MUNDO, Vector3(142, 74, 74), Vector3(24, 14, -40), Vector3(126, 52, 60), Vector3(26, 10, -40), 2.2)
		await _esp([.95, .9, 1.5][k])
	# 4. Do espaço: o gráfico inteiro é o preço dele
	_devolver_ceu(); mu.queue_free(); _clarao(Color(1, .5, .4), .8, .6); _esp_ = Espaco.criar(self); _esp_.ceu(nivel, true); var E := Espaco.C; _esp_.por_terra(Vector3(-40, -70, -190), 78); var tm := ShaderMaterial.new(); tm.shader = Shader.new(); tm.shader.code = Satelite.TERRA.replace("if(d*lado<0.0) discard;", "").replace("uniform float racha=0.0;", "uniform float racha=0.0; uniform float queda=0.0;").replace("if(!FRONT_FACING)", RACHAS); _esp_.terra.material_override = tm; tm.set_shader_parameter("queda", .45); create_tween().tween_method(func(x: float): tm.set_shader_parameter("queda", x), .45, 1.0, 3.0)
	var ge := Node3D.new(); add_child(ge); ge.global_position = E + Vector3(28, -34, -150); ge.rotation.y = -.30; var gv := _grafico(ge, 30, 9.0, 112.0, 6.0, .8); _mostra(gv, .45); _brotar(gv, .45, .86, 3.2)
	_cam.fov = 40; _plano(E, Vector3(-46, -18, -92), Vector3(-30, -30, -190), Vector3(16, 14, 96), Vector3(8, 4, -150), 3.0); _som("mega", 4, .3); _som("vento", 2, .4); _treme = .8; await _esp(1.7)
	_letreiro(ge, Vector3(26, 112, 0), 9.0, "VALOR DA EXISTÊNCIA DO FACEF"); _valor = _letreiro(ge, Vector3(44, 90, 0), 20.0, "F$ 100,00"); _som("sino", 6, .8); _cotar(100, 14.27, 2.0); await _esp(2.5)
	# 5. O dedo
	_esp_.ceu(nivel, false); _esp_.queue_free(); ge.queue_free(); _tela.visible = true; _mostra(_holo, .72); create_tween().tween_property(self, "_dedo", 1.0, .5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); _cam.fov = 40; _plano(PALCO, Vector3(.95, 1.62, 1.55), Vector3(-.06, 1.42, .30), Vector3(.75, 1.58, 1.35), Vector3(-.06, 1.40, .30), 2.6); _som("carga", 0, .6); await _esp(.5); await _voz("y32")
	create_tween().tween_property(self, "_dedo", 2.0, .45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); _brotar(_holo, .72, 1.0, .5); _som("corte", 6, .5); await _esp(.65)
	# 6. Zero
	_chao.visible = true; _ceu_aberto(); Ceu.por(nivel.amb, "noite", Color(1.0, .14, .10) * .18); nivel.amb.ambient_light_color = Color(1, .40, .35); fundo.visible = true; lr.visible = true; lr.light_energy = 8; _mostra(gr, .86); _brotar(gr, .86, 1.0, .5); _visto = true; _mexe = 0.0; _botar(Vector3.ZERO, .2)
	var c1 := MeshInstance3D.new(); c1.mesh = BoxMesh.new(); c1.scale = Vector3(2.3 * g, 90 * g, 2.3 * g); c1.material_override = _mv; c1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(c1); var topo := 2.35 * g; c1.global_position = ARENA + Vector3(0, 45 * g + 26 * g, 0); _valor = _letreiro(self, Vector3.ZERO, .36 * g, "F$ 14,27"); _valor.global_position = ARENA + Vector3(-2.15, 1.7, 0) * g; _cotar(14.27, 0.0, 1.5)
	_cam.fov = 58; _plano(ARENA, Vector3(1.0, 1.1, 5.0) * g, Vector3(.7, 1.9, 0) * g, Vector3(.8, .7, 3.9) * g, Vector3(.6, 1.1, 0) * g, 1.5); _f.falar("grito", 9, .6); create_tween().tween_property(c1, "global_position:y", ARENA.y + 45 * g + topo, .5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); await _esp(.5)
	_treme = 1.6; _som("mega", 8, .7); _som("carne", 8, .5); nivel._faiscas(ARENA + Vector3(0, topo, 0), 50, Color(1, .2, .06), 9.0); create_tween().tween_property(self, "_aperto", 1.0, .95).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); create_tween().tween_property(c1, "global_position:y", ARENA.y + 45 * g + topo * .14, .95).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); _som("porta", 8, .35); await _esp(.95)
	# A esfera incandescente
	_visto = false; _aperto = 0.0; c1.queue_free(); _valor.queue_free(); var co := ARENA + Vector3(0, 2.7, 0) * g; var bola := MeshInstance3D.new(); var se := SphereMesh.new(); se.radius = 1; se.height = 2; bola.mesh = se; var mb := _shader(BRASA); bola.material_override = mb; add_child(bola); bola.global_position = ARENA + Vector3(0, .9, 0) * g; bola.scale = Vector3.ONE * 1.5 * g; create_tween().tween_property(bola, "global_position", co, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); var lb := OmniLight3D.new(); lb.light_color = Color(1, .35, .12); lb.omni_range = 22 * g; lb.light_energy = 10; add_child(lb); lb.global_position = co
	_clarao(Color(1, .6, .4), .9, .4); _treme = 1.8; _som("explosao", 10, .5); Ruina.onda(self, ARENA + Vector3.UP * .4, 18 * g); _plano(ARENA, Vector3(-3.4, 1.5, 5.4) * g, Vector3(0, 1.3, 0) * g, Vector3(-2.6, 1.3, 5.0) * g, Vector3(0, 2.4, 0) * g, 1.4); create_tween().tween_property(bola, "scale", Vector3.ONE * .85 * g, 1.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); create_tween().tween_method(func(x: float): mb.set_shader_parameter("calor", x), .3, 1.6, 1.2); _som("carga", 6, .5); await _esp(1.2)
	# A singularidade vermelha
	var bu := MeshInstance3D.new(); var qd := QuadMesh.new(); qd.size = Vector2.ONE; bu.mesh = qd; var mz := _shader(VAZIO); bu.material_override = mz; bu.custom_aabb = AABB(Vector3.ONE * -1, Vector3.ONE * 2); add_child(bu); bu.global_position = co; bu.scale = Vector3.ONE * .1; create_tween().tween_property(bola, "scale", Vector3.ONE * .02, .30).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK); create_tween().tween_property(bu, "scale", Vector3.ONE * 5.6 * g, .7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); lb.light_color = VERM; _som("raio_peito", 6, .4); _som("mega", 6, .3); _treme = 1.4
	var cinza := _m(Color(.20, .18, .17), .95); for k in 46: var an := randf() * TAU; var b := _bloco(self, Vector3(randf_range(.1, .5), randf_range(.1, .4), randf_range(.1, .5)) * g, Vector3.ZERO, cinza, Vector3(randf(), randf(), randf()) * TAU); b.global_position = ARENA + Vector3(cos(an) * randf_range(5, 15), randf_range(.1, 4), sin(an) * randf_range(5, 15)) * g; _suga.append([b, co, randf_range(1, 5) * g])
	_plano(ARENA, Vector3(-3.0, 1.4, 6.0) * g, Vector3(0, 2.4, 0) * g, Vector3(-1.2, 1.3, 7.6) * g, Vector3(0, 2.5, 0) * g, 1.8); await _esp(1.5)
	create_tween().tween_property(bu, "scale", Vector3.ONE * .01, .28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); await _esp(.28); _clarao(Color(1, .16, .10), 1.0, 1.0); _treme = 2.6; _som("mega", 14, .45); _som("explosao", 8, .35); Jogo.vibrar(1, 1, 1.0); lb.light_energy = 26; create_tween().tween_property(lb, "light_energy", 0.0, .9); Ruina.onda(self, ARENA + Vector3.UP * .6, 34 * g); await _esp(.75)
	for p in _suga: if is_instance_valid(p[0]): p[0].queue_free()
	_suga.clear(); bu.queue_free(); bola.queue_free(); lb.queue_free(); fundo.queue_free(); lr.queue_free(); _tela.visible = false; _dedo = 0.0; _visto = true
	# 7. O que sobrou dele volta para a luta
	await _volta_ao_jogo(FORCA, "O FACEF PERDEU METADE DO VALOR"); _cam.fov = 40; _plano(PALCO, Vector3(.6, 1.55, 1.7), Vector3(0, 1.52, 0), Vector3(.42, 1.58, 1.45), Vector3(0, 1.55, 0), 2.2); await _voz("y33"); _fim()
