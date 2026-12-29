class_name Protesto extends CenaFacef
## Especial do Apu: 500 pessoas de camisa vermelha com estrela, com o Lula na frente, partem para cima do Facef. Todos assistem.
const FORCA := .40 # parte da vida que resta; sozinho nunca mata
const GENTE := 500; const ALVO := Vector3(0, 0, 30)
const MASSA := """shader_type spatial; render_mode cull_disabled; varying float vivo;
vec3 gira(vec3 v, float a){ float c=cos(a), s=sin(a); return vec3(v.x,v.y*c-v.z*s,v.y*s+v.z*c); }
void vertex(){ float f=INSTANCE_CUSTOM.x; float modo=INSTANCE_CUSTOM.y; vivo=INSTANCE_CUSTOM.z; float anda=modo<.5?0.0:(modo<1.5?.45:(modo<2.5?.95:0.0)); float bate=step(2.5,modo); float ph=TIME*(modo<1.5?7.0:12.0)+f; float comp=sin(TIME*10.5+f*.25);
	float p=fract(TIME*2.1+f); float er=smoothstep(0.0,.55,p)*(1.0-smoothstep(.62,.78,p)); float ld=sign(UV.x); float pw=abs(UV.x); float sp=sin(ph)*ld;
	if(pw>.01){ vec3 j=vec3(VERTEX.x,.50,.0); vec3 q=VERTEX; q=mix(q,j+gira(q-j,max(0.0,cos(ph)*ld)*1.1*anda),UV.y); vec3 h=vec3(VERTEX.x,.92,.0); q=h+gira(q-h,-sp*.75*anda-bate*.2*ld); VERTEX=mix(VERTEX,q,pw); }
	float la=sign(UV2.x); float aw=abs(UV2.x); if(aw>.01){ float dir=la<0.0?1.0:0.0; float br=dir>.5?mix(-2.72+comp*.16,mix(-1.15,-2.95,er),bate):mix(mod(f*7.0,2.0)<1.0?-.35:-2.5+comp*.3,mix(-1.9,-1.0,er),bate); float an=dir>.5?mix(-.30-comp*.10,mix(-.2,-.75,er),bate):-.6; vec3 j=vec3(VERTEX.x,1.124,.015); vec3 q=mix(VERTEX,j+gira(VERTEX-j,an),UV2.y); vec3 h=vec3(VERTEX.x,1.36,.02); q=h+gira(q-h,br); VERTEX=mix(VERTEX,q,aw); NORMAL=normalize(mix(NORMAL,gira(NORMAL,br),aw)); }
	float cu=mix(anda*.18,mix(.42,-.12,er),bate); if(VERTEX.y>.95) VERTEX=vec3(0,.95,0)+gira(VERTEX-vec3(0,.95,0),cu); VERTEX.y+=anda*abs(cos(ph))*.07+(modo<.5?max(0.0,comp)*.07:0.0); }
void fragment(){ ALBEDO=COLOR.rgb*vivo; ROUGHNESS=.85; SPECULAR=.25; }"""
const FRASES := ["FORA FACEF!", "CHEGA DE\nBOLETO!", "MENSALIDADE\nZERO!", "GREVE JÁ!", "O POVO\nCOBRA!", "NINGUÉM\nDEVE NADA!"]
const BANDEIRA := """shader_type spatial; render_mode cull_disabled;
float seg(vec2 p){ const float an=0.6283185; float a=mod(atan(p.x,p.y)+an,2.0*an)-an; vec2 q=length(p)*vec2(cos(a),abs(sin(a))); vec2 u=vec2(1.0,0.0); vec2 v=0.382*vec2(cos(an),sin(an)); vec2 e=v-u; vec2 w=q-u; return (e.x*w.y-e.y*w.x)/length(e); }
void vertex(){ float k=UV.x; VERTEX.z+=sin(k*7.0-TIME*7.0+UV.y*1.5)*0.13*k; VERTEX.y-=k*k*0.10; NORMAL=normalize(vec3(-cos(k*7.0-TIME*7.0+UV.y*1.5)*0.55*k,0.0,1.0)); }
void fragment(){ vec2 p=(UV-vec2(0.36,0.5))*vec2(1.5,-1.0)/0.27; ALBEDO=mix(vec3(0.42,0.008,0.010),vec3(0.85,0.55,0.03),step(0.0,seg(p))); ROUGHNESS=0.9; EMISSION=ALBEDO*0.05; }"""
var _apu: Boneco; var _povo := []; var _sala: Node3D; var _marcha: Node3D; var _lula: Boneco; var _massa := []; var _mm := []; var _modo := "comicio"; var _anda := 0.0; var _bate := false; var _fachos := []
static func pessoa(k: int) -> Boneco:
	var b := Boneco.new(); Gente.corpo(b, "povo%d" % (k % 4 + 1)); b.scale = Vector3.ONE * (.95 + (k * 7 % 5) * .025); return b
func _segura(b: Boneco, k: int) -> void:
	## Cartaz, bandeira ou só o punho erguido.
	if k % 5 == 4: return
	var a := BoneAttachment3D.new(); a.bone_name = "antebraco_d"; b.esq.add_child(a); var pau := nivel.mat("rough_pine_door", Color(.55, .42, .28), .4) as Material
	if k % 5 == 2: # bandeira
		_cil(a, .014, .014, 2.0, Vector3(0, -.95, .04), pau); var i := MeshInstance3D.new(); var q := PlaneMesh.new(); q.orientation = PlaneMesh.FACE_Z; q.size = Vector2(1.15, .76); q.subdivide_width = 14; q.subdivide_depth = 3; i.mesh = q; var m := ShaderMaterial.new(); m.shader = _sh(); i.material_override = m; i.rotation.x = PI; i.position = Vector3(.58, -1.52, .04); a.add_child(i); return
	_cil(a, .013, .013, 1.1, Vector3(0, -.72, .04), pau); var c := Node3D.new(); a.add_child(c); c.position = Vector3(0, -1.38, .04); c.rotation.x = PI; _bloco(c, Vector3(.78, .52, .012), Vector3.ZERO, _m(Color(.80, .77, .68) if k % 2 else Color(.62, .02, .02), .95))
	for l in [0.0, PI]: var t := Label3D.new(); t.text = FRASES[k % FRASES.size()]; t.font_size = 72; t.pixel_size = .00165; t.outline_size = 0; t.modulate = Color(.55, .01, .01) if k % 2 else Color(.95, .85, .55); t.shaded = true; t.rotation.y = l; t.position.z = .009 if l == 0.0 else -.009; t.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; c.add_child(t)
static var _shb: Shader
static func _sh() -> Shader:
	if not _shb: _shb = Shader.new(); _shb.code = BANDEIRA
	return _shb
func _palco() -> void:
	var leve: bool = Jogo.op.qualidade == 0; _montar_arena(); _sala = Node3D.new(); _sala.position = ARENA; add_child(_sala); _marcha = Node3D.new(); _sala.add_child(_marcha); var frente := 12 if leve else 24
	for k in frente:
		var b := pessoa(k); _marcha.add_child(b); var col := k % 6; var fila := k / 6; b.position = Vector3((col - 2.5) * 1.25 + randf_range(-.22, .22) + (.55 if fila % 2 else 0.0), 0, -1.6 - fila * 1.45 + randf_range(-.25, .25)); b.fase = randf() * TAU; _segura(b, k); _povo.append({"b": b, "k": k, "f": randf() * TAU, "de": Vector3.ZERO, "ate": Vector3.ZERO, "t": 0.0, "corre": false, "sobe": 0.0})
	# O resto da multidão: malhas leves, todas desenhadas de quatro vezes
	var sh := Shader.new(); sh.code = MASSA; var mt := ShaderMaterial.new(); mt.shader = sh; var n := GENTE - frente; var lug := []; var fz := 0
	while lug.size() < n: # fileiras largas atrás e dos lados de quem está na frente
		for c in 21: if lug.size() < n and (absi(c - 10) > 3 or fz > frente / 6): lug.append(Vector3((c - 10) * 1.12 + randf_range(-.3, .3), 0, -1.2 - fz * 1.25 + randf_range(-.3, .3)))
		fz += 1
	for v in 4:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = load("res://assets/gente/multidao%d.res" % (v + 1)); mm.instance_count = (n + 3 - v) / 4; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mt; i.custom_aabb = AABB(Vector3(-80, -2, -80), Vector3(160, 20, 160)); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if Jogo.op.qualidade > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _sala.add_child(i); _mm.append(mm)
	for k in n: _massa.append({"p": lug[k], "g": randf_range(-.15, .15), "f": randf() * TAU, "e": randf_range(.94, 1.06), "c": randf_range(.75, 1.2), "de": Vector3.ZERO, "ate": Vector3.ZERO, "t": 0.0, "corre": false}); _modo_de(k, 0)
	_desenha(0)
	_apu = Elenco.corpo("apu"); _sala.add_child(_apu); _apu.position = Vector3(-.5, .42, .2); _bloco(_sala, Vector3(2.0, .42, .75), Vector3(0, .21, .2), nivel.mat("rough_pine_door", Color(.45, .33, .2), .6)).name = "Caixote"
	_lula = Boneco.new(); Gente.corpo(_lula, "lula"); _sala.add_child(_lula); _lula.position = Vector3(.5, .42, .2)
	if nivel.reator_usado and nivel.reator_id == "apu": _apu.armadura()
	var a := BoneAttachment3D.new(); a.bone_name = "antebraco_d"; _apu.esq.add_child(a); var meg := Node3D.new(); meg.position = Vector3(0, -.33, .07); a.add_child(meg); _cil(meg, .032, .115, .30, Vector3(0, -.10, .10), _m(Color(.75, .74, .70), .5), Vector3(-1.1, 0, 0)); _cil(meg, .117, .120, .03, Vector3(0, -.17, .235), _m(Color(.55, .02, .02), .5), Vector3(-1.1, 0, 0))
	for q in [[Vector3(3.2, 4.2, 4.5), 9.0, Color(1, .80, .60)], [Vector3(-3.8, 4.8, 2.0), 6.0, Color(.55, .68, 1)]]: var s := SpotLight3D.new(); s.position = q[0]; _sala.add_child(s); s.look_at(ARENA + Vector3(0, 1.1, -2)); s.light_energy = q[1]; s.spot_range = 18; s.spot_angle = 44; s.light_color = q[2]; s.shadow_enabled = Jogo.op.qualidade > 0
	for q in [[-9.0, -5.0], [9.0, -8.0], [-5.0, -17.0], [6.0, -22.0]]: # sinalizadores vermelhos na multidão
		var o := OmniLight3D.new(); o.light_color = Color(1, .12, .06); o.omni_range = 13; o.light_energy = 5; o.position = Vector3(q[0], 2.6, q[1]); _marcha.add_child(o); _fachos.append(o)
func _modo_de(k: int, m: int) -> void: var x: Dictionary = _massa[k]; _mm[k % 4].set_instance_custom_data(k / 4, Color(x.f, m, x.c, 0))
func _desenha(dt: float) -> void:
	for k in _massa.size():
		var x: Dictionary = _massa[k]
		if x.corre:
			var d: Vector3 = x.ate - x.de; x.t = minf(1.0, x.t + dt / x.dura); if x.t >= 0: x.p = (x.de as Vector3).lerp(x.ate, x.t)
			x.g = atan2(d.x, d.z)
			if x.t >= 1.0: x.corre = false; if _bate or _modo == "ataque": var o: Vector3 = ALVO - x.p; x.g = atan2(o.x, o.z); _modo_de(k, 3)
		elif _modo == "marcha": x.p.z += _anda * dt
		_mm[k % 4].set_instance_transform(k / 4, Transform3D(Basis(Vector3.UP, x.g).scaled(Vector3.ONE * x.e), x.p))
func _poses(dt: float) -> void:
	super(dt); _desenha(dt)
	if _lula.visible: # acena, aponta e marcha junto
		if _modo == "marcha": _lula.andar(dt, 1.5)
		else: _lula.parado(_t)
		_lula.r("braco_e", -2.6 + sin(_t * 7) * .12, 0, .25 + sin(_t * 7) * .22); _lula.r("antebraco_e", -.35); _lula.r("cabeca", -.05, sin(_t * 1.3) * .25)
		if _modo != "marcha": _lula.r("braco_d", -1.25 + sin(_t * 5) * .22, 0, -.05); _lula.r("antebraco_d", -.75 - sin(_t * 5) * .25)
	_apu.parado(_t); _apu.r("braco_d", -1.55, .1, .25); _apu.r("antebraco_d", -1.60, -.35); _apu.r("braco_e", -2.55 + sin(_t * 9) * .28, 0, .25); _apu.r("antebraco_e", -.55 - sin(_t * 9) * .3); _apu.r("cabeca", -.08, sin(_t * 1.6) * .22); _apu.r("coluna", .06 + sin(_t * 4.5) * .03)
	for i in _fachos.size(): _fachos[i].light_energy = 4.2 + sin(_t * 17 + i * 2) + sin(_t * 41 + i) * .7
	if _anda > 0: _marcha.position.z += _anda * dt
	for x in _povo:
		var b: Boneco = x.b; if not b.visible: continue
		var g: float = sin(_t * 10.5 + x.f * .25) # todos quase no mesmo compasso
		if x.corre:
			var d: Vector3 = x.ate - x.de; x.t = minf(1.0, x.t + dt / maxf(.25, d.length() / 6.5)); b.global_position = (x.de as Vector3).lerp(x.ate, x.t); b.position.y += sin(x.t * PI) * x.sobe * .4
			if x.t < 1.0: b.rotation.y = atan2(d.x, d.z); b.andar(dt, 3.0)
			else: x.corre = false
		elif _modo == "marcha": b.andar(dt, 1.5)
		else:
			b.parado(_t)
			if _modo == "comicio": b.esq.position.y = maxf(0, g) * .07
		if _bate and not x.corre: # desce o cartaz, um depois do outro
			var alvo: Vector3 = x.olha - b.global_position; b.rotation.y = lerp_angle(b.rotation.y, atan2(alvo.x, alvo.z), 1 - exp(-dt * 12)); var p := fmod(_t * 2.1 + x.f, 1.0); var ergue := smoothstep(0, .55, p) * (1 - smoothstep(.62, .78, p))
			b.r("braco_d", lerpf(-1.15, -2.95, ergue), 0, .06); b.r("antebraco_d", lerpf(-.20, -.75, ergue)); b.r("braco_e", lerpf(-1.9, -1.0, ergue), 0, .3); b.r("antebraco_e", -.7); b.r("coluna", lerpf(.42, -.12, ergue)); b.r("coxa_e", -.45); b.r("canela_e", .35); b.r("coxa_d", .28)
			if p < .72 and p + dt * 2.1 >= .72: _pancada(b)
		else: b.r("braco_d", -2.72 + g * .16, 0, .10); b.r("antebraco_d", -.30 - g * .10); if x.k % 5 == 4 or not x.corre: b.r("braco_e", -.35 if x.k % 2 else -2.5 + g * .3, 0, .12); b.r("antebraco_e", -.6)
func _pancada(b: Boneco) -> void:
	var f = nivel.facef; if not is_instance_valid(f): return
	var p: Vector3 = b.global_position + b.global_basis.z * 1.0 + Vector3.UP * randf_range(.8, 1.6); nivel.sangrar(p, b.global_basis.z); if randf() < .5: Jogo.tocar3d("carne", p, 2, randf_range(.7, 1.1), 60)
	if randf() < .35: f.pedacos.ao_acaso(1)
	f._impacto = f.global_basis.inverse() * b.global_basis.z * .35; _treme = maxf(_treme, .35)
func _cena() -> void:
	# 1. O comício
	_cam.fov = 50; _plano(ARENA, Vector3(1.2, 1.35, 3.5), Vector3(0, 1.70, 0), Vector3(-.5, 1.55, 2.9), Vector3(0, 1.80, 0), 5.6); _som("protesto", -9); await _esp(.3); await _voz("y21"); await _voz("a01")
	# 2. A marcha dos 500
	_modo = "marcha"; _anda = 1.9; for k in _massa.size(): _modo_de(k, 1)
	(_sala.get_node("Caixote") as Node3D).visible = false; for b in [_apu, _lula]: b.position = Vector3(b.position.x * 1.6, 0, -.35); _sala.remove_child(b); _marcha.add_child(b)
	_cam.fov = 58; _plano(ARENA, Vector3(-3.0, .7, 4.0), Vector3(0, 1.4, -2.0), Vector3(-2.0, .9, 7.6), Vector3(0, 1.5, 0), 2.4); _som("protesto", 6); _fala.text = "FORA, FACEF!   FORA, FACEF!"; await _esp(1.7)
	_plano(ARENA, Vector3(13, 7.5, 13), Vector3(0, 0, -4), Vector3(8, 13, 18), Vector3(0, 0, -7), 2.4); await _esp(2.2); _fala.text = ""
	if _trazer(): await _atacar(); await _volta_ao_jogo(FORCA, "O POVO ARRANCOU 40% DA VIDA DELE")
	_fim()
func _corre(k: int, ate: Vector3, vel: float) -> void: var x: Dictionary = _massa[k]; x.de = x.p; x.ate = ate; x.dura = maxf(.3, x.de.distance_to(ate) / vel); x.t = -randf_range(0, .25) / x.dura; x.corre = true; _modo_de(k, 2)
func _atacar() -> void:
	_botar(ALVO, PI); _mexe = 0.0; _modo = "ataque"; _anda = 0; _apu.visible = false; _f.falar("rugido", 7, .8 if g < 2 else .5); var pe := ARENA + ALVO; var r0 := 2.6 if _f is Gigante else (1.7 if g > 1.4 else 1.15); var tot := 0
	# Cada um corre para o seu lugar na roda; quem está na frente fecha primeiro
	for x in _povo + [{"b": _lula, "k": 4, "f": 0.0, "t": 0.0, "sobe": 0.0, "lula": true}]:
		var b: Boneco = x.b; b.get_parent().remove_child(b); add_child(b); var a: float = tot * TAU / (_povo.size() + 1) + .3; if x.has("lula"): a = -PI * .5 - .75; _povo.append(x)
		if absf(angle_difference(a, -2.05)) < .5: a += PI
		b.position = pe + Vector3(randf_range(-4, 4), 0, -11 - randf() * 3); x.de = b.position; x.ate = pe + Vector3(cos(a), 0, sin(a)) * (r0 + (tot % 3) * .45); x.olha = pe; x.t = -randf_range(0, .1); x.corre = true; tot += 1
	var fila := []; for k in _massa.size(): fila.append(k); _massa[k].p = ALVO + Vector3(_massa[k].p.x, 0, -13 - (k / 21) * 1.0)
	var i := -1
	for k in fila.size(): # abre um corredor para a câmera ver o Facef apanhando
		var a := 0.0; var r := 0.0
		while true: i += 1; a = i * 2.39996; r = sqrt(pow(r0 + 1.4, 2) + i * .21); if absf(angle_difference(a, -2.05)) > .42 or r > 8.0 * maxf(1, g * .85): break
		_corre(fila[k], ALVO + Vector3(cos(a), 0, sin(a)) * r, randf_range(8.5, 11.0)); tot += 1
	if Jogo.teste: print("OK    " if tot >= GENTE else "FALHA ", "pessoas em volta dele: ", tot)
	for q in [Vector3(4, 7, -5), Vector3(-6, 6, 4)]: var luz := OmniLight3D.new(); luz.light_color = Color(1, .66, .45); luz.omni_range = 26; luz.light_energy = 7; luz.shadow_enabled = false; add_child(luz); luz.global_position = pe + q * maxf(1, g * .7)
	_bate = true; _cam.fov = 60; _plano(pe, Vector3(9, 3.2, 3) * maxf(1, g * .8), Vector3(0, 1, -4), Vector3(8, 5.0, 6) * maxf(1, g * .8), Vector3(0, 1, 0), 1.9); _som("protesto", 6, 1.08); _som("passo1", 6, .8); _som("mega", -6, .6); create_tween().tween_property(self, "_treme", .5, 1.0); await _esp(1.8)
	_cam.fov = 46; var alto := Vector3(0, 1.25 * g, 0); _plano(pe, Vector3(-2.0, 2.3, -4.2) * maxf(1, g * .85), alto, Vector3(-1.6, 1.9, -3.2) * maxf(1, g * .85), alto, 2.2); _f.falar("grito", 9, .7 if g < 2 else .5); await _esp(2.0)
	_cam.fov = 62; _plano(pe, Vector3(5, 9, -9) * maxf(1, g * .6), Vector3(0, .5, 0), Vector3(9, 15, -13) * maxf(1, g * .6), Vector3(0, 0, 0), 2.4); _som("protesto", 6, .95); _fala.text = "500 CONTRA 1"; await _esp(2.1); _fala.text = ""
	_treme = 1.4; _som("carne", 10, .5); _som("mega", 4, .8); _branco.color = Color(.75, .02, .01); _branco.modulate.a = .6; create_tween().tween_property(_branco, "modulate:a", 0.0, .5); await _esp(.3); _bate = false; _sala.visible = false; for x in _povo: x.b.visible = false
