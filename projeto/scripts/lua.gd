class_name Lua extends CenaFacef
## Especial do Positanga: a manopla das seis joias arranca a Lua da órbita e joga em cima do Facef.
const FORCA := .50; const JOIAS := [Color(.20, .45, 1), Color(1, .75, .12), Color(1, .10, .08), Color(.62, .18, 1), Color(.15, 1, .35), Color(1, .42, .06)]
const CRATERAS := """shader_type spatial; uniform float calor=0.0; uniform vec3 cor=vec3(.6,.25,1.0); uniform float aura=0.0; varying vec3 n;
float h(vec3 p){ p=fract(p*.3183+.1); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float v(vec3 x){ vec3 i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f); return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fb(vec3 p){ float a=.5,s=0.0; for(int i=0;i<5;i++){ s+=a*v(p); p=p*2.03+7.1; a*=.5; } return s; }
float cratera(vec3 p){ vec3 i=floor(p), f=fract(p); float r=0.0; for(int x=-1;x<=1;x++) for(int y=-1;y<=1;y++) for(int z=-1;z<=1;z++){ vec3 o=vec3(float(x),float(y),float(z)); vec3 c=o+vec3(h(i+o),h(i+o+31.0),h(i+o+57.0))*.8+.1; float d=length(f-c)/(.18+.30*h(i+o+11.0)); r+=smoothstep(1.0,.86,d)*-.55+smoothstep(.22,.0,abs(d-1.0))*.55; } return r; }
float alt(vec3 q){ return cratera(q*2.3)*.6+cratera(q*5.5+3.0)*.3+cratera(q*12.0+9.0)*.13+fb(q*7.0)*.35; }
void vertex(){ n=normalize(VERTEX); }
void fragment(){ float mar=smoothstep(.44,.60,fb(n*2.2+4.0)); float a=alt(n); vec3 t1=normalize(cross(n,vec3(.31,.9,.2))), t2=cross(n,t1); float e=.006; vec3 k=normalize(n-(t1*(alt(n+t1*e)-a)+t2*(alt(n+t2*e)-a))/e*.055); NORMAL=normalize((VIEW_MATRIX*vec4(normalize(MODEL_NORMAL_MATRIX*k),0.0)).xyz);
	ALBEDO=mix(vec3(.30,.295,.28),vec3(.10,.10,.105),mar)*(.78+.45*a); ROUGHNESS=.98; SPECULAR=.1; float r=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.0); float f=fb(n*5.0+17.0); float racha=smoothstep(.035,.0,abs(f-.5))*calor; EMISSION=vec3(3.2,.75,.08)*racha*1.6+vec3(1.2,.25,.03)*calor*r*1.5+cor*aura*(r*1.1+.02); }"""
var _pos: Boneco; var _man: Node3D; var _gemas := []; var _lua: MeshInstance3D; var _ml: ShaderMaterial; var _esp_: Espaco; var _ergue := 0.0; var _luzg: OmniLight3D; var _pedras := []
static func bola_lua(r: float) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 128; s.rings = 64; i.mesh = s; var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = CRATERAS; i.material_override = m; i.scale = Vector3.ONE * r; return i
func _manopla(pai: Node3D) -> Node3D:
	## Punho de ouro com as seis joias acesas sobre os nós dos dedos.
	var n := Node3D.new(); pai.add_child(n); var ouro := ShaderMaterial.new(); ouro.shader = load("res://shaders/luva.gdshader"); ouro.set_shader_parameter("couro", load("res://assets/texturas/fabric_leather_02_diff.jpg")); ouro.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); ouro.set_shader_parameter("metal", 1.0); ouro.set_shader_parameter("cor_luva", Color(.78, .47, .10)); ouro.set_shader_parameter("cor_manga", Color(.62, .35, .07))
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mao_punho.res"); m.material_override = ouro; m.rotation.y = PI / 2; n.add_child(m); var o2 := _m(Color(.80, .50, .12), .24, 1.0)
	_cil(n, .050, .060, .030, Vector3(0, .012, .085), o2, Vector3(PI / 2 - .15, 0, 0)); _cil(n, .062, .052, .022, Vector3(0, .020, .125), o2, Vector3(PI / 2 - .15, 0, 0)); return n
func _palco() -> void:
	var n := Node3D.new(); n.position = PALCO; add_child(n); _bloco(n, Vector3(12, .1, 12), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.4, .4, .42), .7)); _bloco(n, Vector3(12, 6, .1), Vector3(0, 3, -3.4), nivel.mat("rough_plaster_broken", Color(.34, .35, .40), .9)); _pos = Elenco.corpo("positanga"); n.add_child(_pos); if nivel.reator_usado and nivel.reator_id == "positanga": _pos.armadura()
	var a := BoneAttachment3D.new(); a.bone_name = "antebraco_e"; _pos.esq.add_child(a); _man = _manopla(a); var im: int = _pos.o.mao_e; _man.position = _pos.esq.get_bone_rest(im).origin * 1.30; _pos.esq.set_bone_pose_scale(im, Vector3.ONE * .02); _man.rotation = Vector3(-PI / 2, 0, 0); _man.scale = Vector3.ONE * 1.25 # a manopla veste a mão inteira
	for k in 6:
		var i := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .0095 if k < 5 else .014; s.height = s.radius * 1.6; i.mesh = s; var m := _luzm(JOIAS[k], .25); m.albedo_color = JOIAS[k] * .4; m.roughness = .05; i.material_override = m; i.position = Vector3(-.030 + k * .0185, .040 - absf(k - 1.8) * .003, -.052) if k < 4 else (Vector3(.052, .012, -.030) if k == 4 else Vector3(0, .050, -.006)); _man.add_child(i); _gemas.append(m)
	_luzg = OmniLight3D.new(); _luzg.omni_range = 4; _luzg.light_energy = 0; _luzg.position = Vector3(0, .22, -.10); _man.add_child(_luzg)
	for q in [[Vector3(2.0, 3.0, 2.6), 12.0, Color(1, .86, .70)], [Vector3(-2.6, 2.4, -1.2), 9.0, Color(.45, .40, 1)]]: var s := SpotLight3D.new(); s.position = q[0]; n.add_child(s); s.look_at(PALCO + Vector3(0, 1.4, 0)); s.light_energy = q[1]; s.light_color = q[2]; s.spot_range = 9; s.spot_angle = 34; s.shadow_enabled = Jogo.op.qualidade > 0
func _poses(dt: float) -> void:
	super(dt); if _pos.is_visible_in_tree(): _pos.parado(_t); var u := _ergue; _pos.r("braco_e", lerpf(0, -2.05, u), lerpf(0, -.25, u), lerpf(.05, .10, u)); _pos.r("antebraco_e", lerpf(-.25, -1.05, u)); _pos.r("cabeca", -.14 * u, .22 * u); _pos.r("coluna", -.06 * u)
	for p in _pedras: if is_instance_valid(p[0]): p[0].position += p[1] * dt; p[0].rotation += p[2] * dt
func _cena() -> void:
	# 1. A manopla
	_cam.fov = 44; _plano(PALCO, Vector3(1.1, 1.35, 2.7), Vector3(.05, 1.35, 0), Vector3(.7, 1.45, 2.0), Vector3(.05, 1.50, 0), 2.6); _som("carga", -4, .6); create_tween().tween_property(self, "_ergue", 1.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK); await _esp(.5); await _voz("y01")
	await get_tree().process_frame; var o := _man.global_position; _cam.fov = 34; _plano(o, Vector3(.24, .22, .62), Vector3(0, .05, 0), Vector3(-.12, .20, .50), Vector3(0, .06, 0), 2.4)
	for k in 6: if not _pulou: _gemas[k].emission_energy_multiplier = 3.0; _luzg.light_color = JOIAS[k]; _luzg.light_energy = .5; _som("coleta", 2, .7 + k * .14); Jogo.vibrar(.2, .4, .1); await _esp(.27)
	_luzg.light_color = Color(.75, .5, 1); create_tween().tween_property(_luzg, "light_energy", 1.6, .5); _som("poder", 6, .7); _treme = .5; await _esp(.55)
	# 2. A Lua sai da órbita
	_branco.color = Color(.75, .55, 1); _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .6); _esp_ = Espaco.criar(self); _esp_.ceu(nivel, true); var E := Espaco.C; _esp_.por_terra(Vector3(-190, -60, -420), 150); _lua = bola_lua(34); add_child(_lua); _ml = _lua.material_override; _lua.global_position = E + Vector3(40, 10, -120)
	_cam.fov = 48; _plano(E, Vector3(-10, 6, 40), Vector3(14, 4, -120), Vector3(4, 2, 30), Vector3(4, 4, -120), 3.4); _som("vento", 0, .5); create_tween().tween_method(func(x: float): _ml.set_shader_parameter("aura", x), 0.0, 1.6, .9); await _esp(.8); _som("mega", 4, .5); _treme = 1.0; create_tween().tween_method(func(x: float): _ml.set_shader_parameter("calor", x), 0.0, .8, 1.6)
	var pd := _m(Color(.30, .29, .28), .95); for k in 40: var d := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized(); var b := _bloco(self, Vector3.ONE * randf_range(.4, 2.2), Vector3.ZERO, pd, d * 3); b.global_position = _lua.global_position + d * 34; _pedras.append([b, d * randf_range(3, 9) + Vector3(-6, 0, 0), d * 2])
	create_tween().tween_property(_lua, "rotation", Vector3(.4, 1.2, .2), 2.4); create_tween().tween_property(_lua, "global_position", E + Vector3(-150, -44, -330), 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC); await _esp(.6); await _voz("y02"); await _esp(.5)
	for p in _pedras: p[0].queue_free()
	_pedras.clear(); _esp_.ceu(nivel, false); _esp_.queue_free()
	# 3. O céu cai na cabeça dele
	_montar_arena(190); var tem := _trazer(); var ek := minf(g, 1.8); _lua.scale = Vector3.ONE * 36 * ek; _lua.global_position = ARENA + Vector3(-22, 210, -190) * ek; _ml.set_shader_parameter("aura", .5); _ml.set_shader_parameter("calor", 1.0); var brasa := OmniLight3D.new(); brasa.light_color = Color(1, .50, .20); brasa.omni_range = 140; brasa.light_energy = 0; add_child(brasa); brasa.global_position = ARENA + Vector3(0, 40, -25)
	_mexe = 0.0; if tem: _botar(Vector3.ZERO, PI); _som("rugido", 2, .7)
	_cam.fov = 62; _plano(ARENA, Vector3(1.5, .5, 4.2) * g, Vector3(0, 2.4, 0) * g, Vector3(1.2, .35, 4.6) * g, Vector3(-3, 16, -20) * g, 2.6); create_tween().tween_property(_lua, "global_position", ARENA + Vector3(-5, 78, -58) * ek, 3.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); create_tween().tween_property(brasa, "light_energy", 7.0, 3.6); _som("mega", 0, .35); _som("fogo", 4, .5); create_tween().tween_property(self, "_treme", .9, 2.4); await _esp(2.5)
	_cam.fov = 40; _plano(ARENA, Vector3(-1.6, .9, -3.4) * g, Vector3(0, 1.5, 0) * g, Vector3(-1.2, .8, -2.6) * g, Vector3(0, 1.6, 0) * g, 1.2); if tem: _f.falar("grito", 6, .6)
	_treme = .7; await _esp(1.1)
	_cam.fov = 55; _lua.global_position = ARENA + Vector3(0, 130 * ek, 0); _plano(ARENA, Vector3(62, 7, 70), Vector3(0, 46, 0), Vector3(64, 7, 72), Vector3(0, 26, 0), .8); create_tween().tween_property(_lua, "global_position", ARENA + Vector3(0, 30 * ek, 0), .55).set_ease(Tween.EASE_IN); await _esp(.55)
	_branco.color = Color(1, .90, .75); _branco.modulate.a = 1.0; create_tween().tween_property(_branco, "modulate:a", 0.0, 1.1); _treme = 2.6; _som("mega", 14, .45); _som("explosao", 10, .4); Jogo.vibrar(1, 1, 1.0); _visto = false; var pedra: Material = nivel.mat("cracked_concrete_wall", Color(.42, .40, .38), .9)
	for k in 6: Ruina.bola(self, ARENA + Vector3(randf_range(-20, 20), randf_range(2, 14), randf_range(-20, 20)), randf_range(14, 26), randf_range(1.4, 2.4))
	Ruina.onda(self, ARENA + Vector3.UP, 85); Ruina.destrocos(self, ARENA, 80, Vector3(22, 4, 22), 22.0, pedra, 0.0); create_tween().tween_property(_lua, "global_position", ARENA + Vector3(0, 14 * ek, 0), 1.6); _plano(ARENA, Vector3(64, 7, 72), Vector3(0, 22, 0), Vector3(72, 13, 82), Vector3(0, 20, 0), 2.2); await _esp(1.9)
	_branco.color = Color(1, .95, .9); _branco.modulate.a = 1; create_tween().tween_property(_branco, "modulate:a", 0.0, .7); _lua.queue_free(); brasa.queue_free()
	# 4. De volta, com a escola no chão
	_devolver_ceu() # antes de derrubar: o céu das ruínas é o que fica
	if not nivel.onibus: _visto = true; nivel.destruir()
	_visto = true; await _volta_ao_jogo(FORCA, "A LUA ARRANCOU METADE DA VIDA DELE"); await _final()
func _final() -> void:
	_ergue = .55; _luzg.light_energy = .3; for m in _gemas: m.emission_energy_multiplier = 1.2
	_cam.fov = 42; _plano(PALCO, Vector3(.5, 1.6, 1.9), Vector3(0, 1.58, 0), Vector3(.35, 1.62, 1.6), Vector3(0, 1.6, 0), 2.6); await _voz("y03"); _fim()
