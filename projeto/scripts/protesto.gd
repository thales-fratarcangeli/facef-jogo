class_name Protesto extends Satelite
## Especial do Apu: uma multidão de camisa vermelha com estrela marcha e parte para cima do Facef. Todos assistem.
const FORCA := .40 # parte da vida que resta; sozinho nunca mata
const FRASES := ["FORA FACEF!", "CHEGA DE\nBOLETO!", "MENSALIDADE\nZERO!", "GREVE JÁ!", "O POVO\nCOBRA!", "NINGUÉM\nDEVE NADA!"]
const BANDEIRA := """shader_type spatial; render_mode cull_disabled;
float seg(vec2 p){ const float an=0.6283185; float a=mod(atan(p.x,p.y)+an,2.0*an)-an; vec2 q=length(p)*vec2(cos(a),abs(sin(a))); vec2 u=vec2(1.0,0.0); vec2 v=0.382*vec2(cos(an),sin(an)); vec2 e=v-u; vec2 w=q-u; return (e.x*w.y-e.y*w.x)/length(e); }
void vertex(){ float k=UV.x; VERTEX.z+=sin(k*7.0-TIME*7.0+UV.y*1.5)*0.13*k; VERTEX.y-=k*k*0.10; NORMAL=normalize(vec3(-cos(k*7.0-TIME*7.0+UV.y*1.5)*0.55*k,0.0,1.0)); }
void fragment(){ vec2 p=(UV-vec2(0.36,0.5))*vec2(1.5,-1.0)/0.27; ALBEDO=mix(vec3(0.42,0.008,0.010),vec3(0.85,0.55,0.03),step(0.0,seg(p))); ROUGHNESS=0.9; EMISSION=ALBEDO*0.05; }"""
var _apu: Boneco; var _povo := []; var _sala: Node3D; var _marcha: Node3D; var _modo := "comicio"; var _anda := 0.0; var _bate := false; var _fachos := []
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
	var leve: bool = Jogo.op.qualidade == 0; _sala = Node3D.new(); _sala.position = PALCO; add_child(_sala); _bloco(_sala, Vector3(44, .1, 60), Vector3(0, -.05, 0), nivel.mat("damaged_concrete_floor", Color(.40, .40, .42), .7, .6)); var par: Material = nivel.mat("concrete_wall_006", Color(.42, .40, .38), .9)
	for l in [-1, 1]: _bloco(_sala, Vector3(.4, 9, 60), Vector3(9.5 * l, 4.5, 0), par)
	_bloco(_sala, Vector3(20, 9, .4), Vector3(0, 4.5, -16), par)
	_marcha = Node3D.new(); _sala.add_child(_marcha)
	for k in 14 if leve else 24:
		var b := pessoa(k); _marcha.add_child(b); var col := k % 6; var fila := k / 6; b.position = Vector3((col - 2.5) * 1.25 + randf_range(-.22, .22) + (.55 if fila % 2 else 0.0), 0, -1.6 - fila * 1.45 + randf_range(-.25, .25)); b.fase = randf() * TAU; _segura(b, k); _povo.append({"b": b, "k": k, "f": randf() * TAU, "de": Vector3.ZERO, "ate": Vector3.ZERO, "t": 0.0, "corre": false, "sobe": 0.0})
	_apu = Elenco.corpo("apu"); _sala.add_child(_apu); _apu.position = Vector3(0, .42, .2); _bloco(_sala, Vector3(.95, .42, .75), Vector3(0, .21, .2), nivel.mat("rough_pine_door", Color(.45, .33, .2), .6))
	if nivel.reator_usado and nivel.reator_id == "apu": _apu.armadura()
	var a := BoneAttachment3D.new(); a.bone_name = "antebraco_d"; _apu.esq.add_child(a); var meg := Node3D.new(); meg.position = Vector3(0, -.33, .07); a.add_child(meg); _cil(meg, .032, .115, .30, Vector3(0, -.10, .10), _m(Color(.75, .74, .70), .5), Vector3(-1.1, 0, 0)); _cil(meg, .117, .120, .03, Vector3(0, -.17, .235), _m(Color(.55, .02, .02), .5), Vector3(-1.1, 0, 0))
	for q in [[Vector3(3.2, 4.2, 4.5), 9.0, Color(1, .80, .60)], [Vector3(-3.8, 4.8, 2.0), 6.0, Color(.55, .68, 1)]]: var s := SpotLight3D.new(); s.position = q[0]; _sala.add_child(s); s.look_at(PALCO + Vector3(0, 1.1, -2)); s.light_energy = q[1]; s.spot_range = 18; s.spot_angle = 44; s.light_color = q[2]; s.shadow_enabled = Jogo.op.qualidade > 0
	for q in [[-4.6, -5.0], [4.4, -3.0], [0.4, -10.0]]: # sinalizadores vermelhos na multidão
		var o := OmniLight3D.new(); o.light_color = Color(1, .10, .05); o.omni_range = 9; o.light_energy = 5; o.position = Vector3(q[0], 1.4, q[1]); _sala.add_child(o); _fachos.append(o); Ruina.chama(_sala, Vector3(q[0], .1, q[1]), .55, false)
func _orbita() -> void: pass
func _poses(dt: float) -> void:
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
	_cam.fov = 50; _plano(PALCO, Vector3(1.0, 1.25, 3.3), Vector3(0, 1.65, 0), Vector3(-.5, 1.45, 2.7), Vector3(0, 1.75, 0), 3.9); _som("protesto", -9); await _esp(.35); await _voz("a01")
	# 2. A marcha
	_modo = "marcha"; _anda = 1.55; _apu.position = Vector3(0, 0, -.35); _apu.get_parent().remove_child(_apu); _marcha.add_child(_apu); for x in _sala.get_children(): if x is MeshInstance3D and (x.mesh as BoxMesh) and (x.mesh as BoxMesh).size.y == .42: x.visible = false
	_cam.fov = 56; _plano(PALCO, Vector3(-2.6, .55, 3.0), Vector3(0, 1.35, -2.0), Vector3(-1.7, .75, 5.6), Vector3(0, 1.45, 0), 2.5); _som("protesto", 5); _fala.text = "FORA, FACEF!   FORA, FACEF!"; await _esp(1.5)
	_cam.fov = 60; _plano(PALCO, Vector3(3.4, 4.6, 4.8), Vector3(0, .8, -1.5), Vector3(2.2, 5.6, 6.0), Vector3(0, .8, 0), 2.0); await _esp(1.4); _fala.text = ""
	var f = nivel.facef
	if is_instance_valid(f): await _atacar(f)
	_fim()
func _atacar(f) -> void:
	f._laser.apagar(); var gig: bool = f is Gigante or f is Monstro
	if not f.fantoche and not gig and f.modo != f.M.CHAO: f._modo(f.M.CHAO); f.global_position = nivel.no_chao(f.global_position, .05); f.rotation = Vector3(0, f.rotation.y, 0)
	if gig and f.estado != f.E.MORTO: f._mudar(f.E.CACAR)
	var c: Vector3 = f.centro(); var chao: float = f.global_position.y; var pe := Vector3(c.x, chao, c.z); var esp := get_world_3d().direct_space_state
	# Lados livres: por onde a multidão chega e de onde a câmera olha
	var lados := []; for k in 16: var d := Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)); var h := esp.intersect_ray(PhysicsRayQueryParameters3D.create(pe + Vector3.UP * .9, pe + Vector3.UP * .9 + d * 8.0, 17 | 32)); lados.append([pe.distance_to(Vector3(h.position.x, chao, h.position.z)) - .4 if h else 7.6, d])
	lados.sort_custom(func(a, b): return a[0] > b[0]); var frente: Array = lados[0]; var outro: Array = frente
	for l in lados: if l[1].dot(frente[1]) < -.2 and l[0] > 2.5: outro = l; break
	if f is Gigante: frente = [13.5, Vector3(0, 0, -1)]; outro = [9.0, Vector3(.6, 0, -.8)]
	elif gig: frente = [7.5, Vector3(0, 0, -1)]; outro = [7.5, Vector3(.7, 0, -.7)]
	var raio := 2.1 if f is Gigante else (1.5 if gig else 1.05); _modo = "ataque"; _anda = 0; _apu.visible = false; _sala.visible = false; var usados := 0
	for i in _povo.size():
		var x: Dictionary = _povo[i]; var b: Boneco = x.b; _marcha.remove_child(b); add_child(b); var achou := false
		for tent in 16: # um lugar em volta dele que não fique dentro de parede ou móvel
			var a := (i * 2.399 + tent * .9); var r := raio + (.0 if i % 3 == 0 else (.62 if i % 3 == 1 else 1.25)); var q := pe + Vector3(cos(a), 0, sin(a)) * r; if not gig and not esp.intersect_ray(PhysicsRayQueryParameters3D.create(pe + Vector3.UP * .8, q + Vector3.UP * .8 + (q - pe).normalized() * .3, 17)).is_empty(): continue
			var tapa: bool = (q - pe).normalized().dot(frente[1]) > .72; if tapa: continue # não tampa a câmera
			x.ate = q; achou = true; break
		if not achou: b.visible = false; continue
		var l: Array = frente if i % 2 else outro; x.de = pe + l[1] * minf(l[0], 7.0) * (randf_range(.40, .55) if l == frente else randf_range(.75, 1.0)) + l[1].cross(Vector3.UP) * randf_range(-.6, .6); x.olha = pe; x.t = -randf_range(0, .45); x.corre = true; x.sobe = randf_range(0, 1); b.global_position = x.de; usados += 1
	if Jogo.teste: print("OK    " if usados >= 6 else "FALHA ", "manifestantes em volta dele: ", usados)
	var luz := OmniLight3D.new(); luz.light_color = Color(1, .70, .50); luz.omni_range = 14 if gig else 7.5; luz.light_energy = 3.2 if gig else 2.0; luz.shadow_enabled = Jogo.op.qualidade > 1; add_child(luz); luz.global_position = pe + frente[1] * raio * 1.6 + Vector3.UP * (6.0 if f is Gigante else (3.6 if gig else 2.5))
	var o := pe + Vector3.UP * (4.6 if f is Gigante else (1.7 if gig else 1.1)); var dist: float = minf(frente[0], 5.6 if not gig else (13.5 if f is Gigante else 7.0)); var lat: Vector3 = frente[1].cross(Vector3.UP); var alt := 2.2 if f is Gigante else (1.7 if gig else 1.35)
	_cam.fov = 62; _plano(o, frente[1] * dist + Vector3.UP * alt + lat * .25, Vector3.ZERO, frente[1] * dist * .84 + Vector3.UP * alt * .9 - lat * .25, Vector3.ZERO, 2.2); _bate = true; _som("protesto", 6, 1.08); _som("passo1", 6, .8); f.falar("rugido", 7, .8 if not gig else .5); await _anima(f, 2.1)
	_cam.fov = 52; _plano(o, frente[1] * dist * .60 + lat * minf(.5, dist * .15) + Vector3.UP * alt * .55, Vector3(0, .15, 0), frente[1] * dist * .5 - lat * minf(.4, dist * .12) + Vector3.UP * alt * .5, Vector3(0, .15, 0), 1.6); f.falar("grito", 9, .7 if not gig else .5); await _anima(f, 1.5)
	_treme = 1.3; _som("carne", 10, .5); _branco.color = Color(.75, .02, .01); _branco.modulate.a = .4; create_tween().tween_property(_branco, "modulate:a", 0.0, .4); f.pedacos.ao_acaso(8)
	if not f.fantoche: f.dano_puro(f.vida * FORCA)
	# Ele se sacode e o povo corre
	_bate = false; if f.estado != f.E.MORTO: f.falar("rugido", 10, .75 if not gig else .45)
	for x in _povo: if x.b.visible: var l: Array = outro; x.de = x.b.global_position; x.ate = pe + l[1] * minf(l[0], 7.6) * (.55 if l == frente else 1.0) + l[1].cross(Vector3.UP) * randf_range(-.6, .6); x.t = -randf_range(0, .2); x.corre = true; x.sobe = .3
	_fala.text = "O POVO ARRANCOU 40% DA VIDA DELE"; _cam.fov = 60; _plano(o, frente[1] * dist * .9 + Vector3.UP * alt * 1.1, Vector3.ZERO, frente[1] * dist * .96 + Vector3.UP * alt * 1.2, Vector3.ZERO, 1.5); await _anima(f, 1.5)
func _anima(f, s: float) -> void:
	## O Facef se debate enquanto apanha.
	var t := 0.0
	while t < s and not _pulou:
		await get_tree().process_frame
		if get_tree().paused: continue
		if not is_instance_valid(f): return
		var dt := get_process_delta_time(); t += dt; f._tempo += dt; f._animar(dt, .8 if f is Criatura else 0.0)
func _fim() -> void:
	var f = nivel.facef; if nivel.onibus and is_instance_valid(f) and "_prox" in f: f._prox = 3.0
	super()
