class_name Posto extends Node3D
## Fase 4: posto de gasolina. Conversa e pistas, o ônibus explode, luta na mão e, no fim, o composto V.
enum F {CHEGADA, PISTAS, EXPLOSAO, SOCO, COMPOSTO, PODER, VENCIDO, MAE, TITA, QUEDA, FIM}
const P := Vector3(60, 0, -900); const VAGA := Vector3(13.2, 0, 8.0) # onde o ônibus para
const LUGARES := {"talao": [Vector3(-3.4, 0, -5.9), .3], "liro": [Vector3(7.4, 0, -1.5), .5], "apu": [Vector3(-7.4, 0, -8.6), 1.2], "china": [Vector3(1.6, 0, -10.0), .2], "ceo": [Vector3(5.4, 0, -6.4), -.9], "positanga": [Vector3(-6.6, 0, -1.7), .4], "wilson": [Vector3(3.6, 0, 2.6), -.5]}
const BRIGA := ["b_talao", "b_ceo", "b_china", "b_apu", "b_liro", "b_positanga"]
static var dura_tita := 42.0; static var dura := 180.0 # segundos de luta na mão
var nivel; var bus; var pular := false; var entra := F.CHEGADA; var ditas := []; var fase := F.CHEGADA; var gente := {}; var _marcas := {}; var _voz: Label; var _placar: Label; var _tv := 0.0; var _tf := 0.0; var _fila := []; var _falando := ""; var _tl := 0.0; var _chegou := false; var _proximo := 16.0; var _t := 0.0; var _trava: Node3D; var _luzes := []; var _acabou := false; var _espera := 0.0; var _carcaca := false; var _voo := {}; var _cobertura := []; var loja: Node3D

func _ready() -> void:
	position = P; _ambientar(); _montar(); _onibus(); _placar = bus._rotulo(22, -250); _placar.set_anchors_preset(Control.PRESET_CENTER_TOP); _placar.offset_left = -300; _placar.offset_right = 300; _placar.offset_top = 26; _placar.offset_bottom = 58; _placar.modulate = Color(1, .82, .45)
	_voz = bus._rotulo(22, -178); _voz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _voz.offset_left = -430; _voz.offset_right = 430; _voz.offset_bottom = -112; _voz.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	for id in LUGARES: _por_gente(id)
	bus._preto.modulate.a = 0.0
	if pular and entra >= F.QUEDA: _cena(F.QUEDA)
	elif pular: _entrar(entra)
	else: _cena(F.CHEGADA)

# ---------- o que o resto do jogo pergunta ----------
func altura(_p: Vector3) -> float: return 0.0
func lugar() -> Vector3:
	if fase >= F.MAE: return Espaco.C + Vector3(4.0 if Rede.cliente() else -4.0, 0, 30)
	var x := 1.4 if Rede.cliente() else -1.0; return P + (Vector3(x, .05, 4.6) if fase <= F.PISTAS else Vector3(x * 3, .05, 14))
func dentro(p: Vector3) -> Vector3: return Vector3(clampf(p.x, P.x - 19, P.x + 19), p.y, clampf(p.z, P.z + 1.6, P.z + 25))
func nascer_mini(p: Vector3) -> void: if nivel.minis.size() < 3 and fase in [F.SOCO, F.PODER]: var q := dentro(p); nivel.por_mini(Vector3(q.x, .05, q.z), Rede.novo_uid())
func clima(dt: float) -> void:
	var f = nivel.facef; var vivo: bool = is_instance_valid(f) and f.estado != f.E.MORTO and fase in [F.SOCO, F.PODER]
	nivel.medo = lerpf(nivel.medo, .25 if vivo else 0.0, 1 - exp(-dt * 2)); nivel.hud.chefe((f.vida / f.VIDA if fase != F.SOCO else lerpf(.02, 1.0, clampf((f.vida / f.VIDA - Facefinho.PISO) / (1 - Facefinho.PISO), 0, 1))) if vivo else 0.0, vivo and not nivel.em_cena); nivel._perigo.volume_db = lerpf(nivel._perigo.volume_db, -5.0 if vivo else -60.0, 1 - exp(-dt * (3.0 if vivo else .8)))

# ---------- andamento ----------
func avancar(f: int) -> void:
	## Só o host decide a hora de cada cena.
	if Rede.cliente(): return
	if Rede.ativo and Rede.host: Rede.r_posto_fase.rpc(f)
	mudar_fase(f)
func mudar_fase(f: int) -> void:
	while nivel.em_cena and is_inside_tree(): await get_tree().process_frame # quem ainda está na cena anterior termina primeiro
	if is_inside_tree() and f > fase: _cena(f)
func _cena(f: int) -> void:
	fase = f as F; _chegou = false; _calar(); nivel.limpar_minis(); _placar.text = ""; var j = nivel.jogador
	if j.morto: j.renascer(lugar())
	var c: PostoCena = FinalCena.new() if f >= F.MAE else PostoCena.new(); c.nivel = nivel; c.posto = self; c.qual = f; c.top_level = true; add_child(c)
func parte_de_quem_entra() -> int: return F.PISTAS if fase <= F.PISTAS else (F.SOCO if fase <= F.SOCO else F.PODER if fase <= F.VENCIDO else F.TITA if fase <= F.TITA else F.QUEDA)
func acabou_cena() -> void:
	if fase == F.QUEDA: fase = F.FIM; bus.formados()
	else: _entrar(fase + 1)
func _entrar(f: int) -> void:
	## Começo de cada parte jogável; também é por aqui que entra quem chegou no meio.
	fase = f as F; var j = nivel.jogador; j.global_position = lugar(); j.velocity = Vector3.ZERO; j.rotation.y = 0.0; j._pitch = 0; j.camera.far = 140; j.vida = maxf(j.vida, 100) if f != F.PISTAS else j.vida; j.so_maos(2 if f >= F.PODER else 1)
	for id in gente: _acomodar(id)
	if f == F.TITA: for id in gente: gente[id].global_position = Espaco.C + Vector3(0, 0, -20)
	match f:
		F.PISTAS: _tf = 0; _pistas_texto(); nivel.hud.legenda("Suas armas ficaram no ônibus. Chegue perto de cada um para conversar.", 6)
		F.SOCO: explodido(); _tl = 0; nivel.hud._nome_f.text = "F A C E F I N H O"; nivel.hud.legenda("%s SOCA   %s DEFENDE   Aguente firme!" % [Jogo.tecla("atirar"), Jogo.tecla("mirar")], 7)
		F.PODER: explodido(); derrubar(false); nivel.hud._nome_f.text = "F A C E F I N H O   G I G A N T E"; nivel.hud.legenda("Olhe para onde quer ir e ande: você VOA para lá   %s SUPERSOCO" % Jogo.tecla("atirar"), 9)
		F.TITA: _entrar_tita()
	if f in [F.SOCO, F.PODER] and (not Rede.cliente() or _chegou): nascer()
# ---------- o final: o Facef do tamanho do planeta ----------
var espaco: Espaco; var passo := 0; var _seg := {}; var _pede := 0; var _carga := 0.0; var _quantos := 0; var _tp := 0.0; var _ditas_t := []
func ir_espaco() -> void: if not is_instance_valid(espaco): espaco = Espaco.criar(self); espaco.ceu(nivel, true)
func sair_espaco() -> void: if is_instance_valid(espaco): espaco.ceu(nivel, false); espaco.queue_free(); espaco = null
func _entrar_tita() -> void:
	ir_espaco(); _tl = 0; _ditas_t = []; explodido(); derrubar(false); var j = nivel.jogador; j.camera.far = 2200; j.voando = true; j.rotation.y = 0; j._pitch = .05
	if is_instance_valid(nivel.facef): nivel.facef.queue_free()
	var t := Tita.new(); t.nivel = nivel; t.jogador = j; t.fantoche = Rede.cliente(); t.joga = true; t.top_level = true; t.position = Espaco.C + Tita.PES; nivel.facef = t; nivel.add_child(t); nivel.hud._nome_f.text = "F A C E F   P L A N E T Á R I O"; nivel.hud.legenda("Voe até o rosto dele e bata com tudo!   Fuja do raio dos olhos", 7)
func _tita(dt: float) -> void:
	_tl += dt; var j = nivel.jogador; nivel.hud.chefe(1.0, not nivel.em_cena)
	if not j.morto: j.voando = true
	var q: Vector3 = j.global_position - Espaco.C; q = Vector3(clampf(q.x, -48, 48), clampf(q.y, -22, 34), clampf(q.z, -80, 62)); j.global_position = Espaco.C + q
	for x in [["x05", .28], ["x06", .62]]: if x[0] not in _ditas_t and _tl > dura_tita * x[1]: _ditas_t.append(x[0]); _dizer(x[0])
	if not Rede.cliente() and _tl > dura_tita: avancar(F.QUEDA)
func segurou(quem: int, n: int, sim: bool) -> void: _seg[quem] = n if sim else 0
func carga_rede(n: int, c: float, q: int) -> void: if n == _pede: _carga = c; _quantos = q
func pedir(n: int, segundos: float, dt: float, eu: bool) -> bool:
	## Um momento que é de todos: enche mais rápido quanto mais gente segurar o botão. O host confere; ninguém fica preso.
	if _pede != n: _pede = n; _carga = 0.0; _tp = 0.0; _quantos = 0; _eu = false; _env = 0.0
	if passo >= n: return true
	_tp += dt; _env -= dt
	if Rede.cliente():
		if eu != _eu or _env <= 0: _eu = eu; _env = .3; Rede.r_final_seg.rpc_id(1, n, eu)
		return _tp > 45.0 # o host sumiu: segue sozinho
	segurou(1, n, eu); var total := 1; _quantos = 1 if eu else 0
	for p in Rede.remotos: total += 1; _quantos += 1 if _seg.get(p, 0) == n else 0
	_carga = clampf(_carga + dt / segundos * (float(_quantos) / total if _quantos > 0 else (-.4 if _tp < 16 else .5)), 0, 1)
	if Rede.ativo and _env <= 0: _env = .08; Rede.r_final_carga.rpc(n, _carga, _quantos)
	if _carga < 1: return false
	passo = n; if Rede.ativo: Rede.r_final_ok.rpc(n)
	return true
var _eu := false; var _env := 0.0; var _caindo := 0.0
func nascer() -> void:
	if fase not in [F.SOCO, F.PODER]: _chegou = true; return # ainda na cutscene: nasce quando ela acabar
	if is_instance_valid(nivel.facef): nivel.facef.queue_free()
	if Rede.ativo and Rede.host: Rede.r_novo_facef.rpc()
	var g := Facefinho.new(); g.grande = fase == F.PODER; g.fantoche = Rede.cliente(); g.nivel = nivel; g.jogador = nivel.jogador; g.position = P + Vector3(2, .05, 4 if fase == F.SOCO else 6); g.estado = g.E.CACAR; nivel.facef = g; nivel.add_child(g); g.falar("rugido", 6)
func venceu() -> void:
	if _acabou: return
	_acabou = true; fase = F.VENCIDO; nivel.limpar_minis(); Jogo.tocar("mega", 5, .8); nivel.jogador.tremer(1.4); if is_instance_valid(nivel.facef): Ruina.bola(self, nivel.facef.global_position + Vector3.UP * 3, 6.0, 1.6)
	await get_tree().create_timer(3.0, false).timeout
	for id in ["w01", "w02", "w03"]: _dizer(id); await get_tree().create_timer(Falas.dura(id) + .5, false).timeout
	avancar(F.MAE)

# ---------- conversa ----------
func _usados() -> Array: return [Jogo.personagem] + Rede.remotos.values().filter(func(r): return is_instance_valid(r)).map(func(r): return r.id)
func _corpo_de(id: String) -> Node3D:
	if id == Jogo.personagem: return nivel.jogador
	for r in Rede.remotos.values(): if is_instance_valid(r) and r.id == id: return r
	return gente.get(id)
func _dizer(id: String) -> void:
	_voz.text = Falas.texto(id); _tv = Falas.dura(id) + .35; _falando = Falas.quem(id); var c := _corpo_de(_falando)
	if c and c != nivel.jogador and c.visible and c.global_position.distance_to(nivel.jogador.global_position) < 14 and fase == F.PISTAS: Falas.tocar3d(id, c)
	else: Falas.tocar(id, self)
func _calar() -> void:
	_fila.clear(); _voz.text = ""; _falando = ""; _tv = 0
	for n in find_children("*", "AudioStreamPlayer", true, false): n.queue_free()
func pista(id: String) -> void:
	if id in ditas or not LUGARES.has(id): return
	ditas.append(id); for k in 3: var x := "c_%s_%d" % [id, k + 1]; if Falas.dados().has(x): _fila.append(x)
	_pistas_texto(); Jogo.tocar("coleta", -4); if _marcas.has(id): _marcas[id].visible = false
func _pistas_texto() -> void: _placar.text = "PISTAS  %d / %d" % [ditas.size(), LUGARES.size()] if fase == F.PISTAS else ""
func _contar(id: String) -> void:
	if Rede.ativo and Rede.host: Rede.r_posto_pista.rpc(id)
	pista(id)
func _procurar_pistas() -> void:
	if _tv > 0 or not _fila.is_empty(): return
	if ditas.size() >= LUGARES.size():
		if _espera > 1.2: avancar(F.EXPLOSAO)
		return
	var us := _usados()
	for id in LUGARES:
		if id in ditas: continue
		if id in us:
			if _tf > 5: _contar(id); return # quem está jogando conta sozinho o que sabe
			continue
		var c: Node3D = gente.get(id)
		for a in nivel.alvos(): if c and not a.morto and a.global_position.distance_to(c.global_position) < 2.3: _contar(id); return
func _physics_process(dt: float) -> void:
	_t += dt
	if nivel.em_cena: return
	_tf += dt
	if _tv > 0: _tv -= dt; if _tv <= 0: _voz.text = ""; _falando = ""
	if _tv <= 0 and not _fila.is_empty(): _dizer(_fila.pop_front())
	_espera = _espera + dt if _tv <= 0 and _fila.is_empty() else 0.0
	match fase:
		F.TITA: _tita(dt)
		F.PISTAS: if not Rede.cliente(): _procurar_pistas()
		F.SOCO:
			_tl += dt; _proximo -= dt
			if _proximo <= 0 and _tv <= 0: _proximo = randf_range(13, 20); _dizer(BRIGA.pick_random())
			var f = nivel.facef; _caindo = _caindo + dt if is_instance_valid(f) and f.vida <= f.VIDA * (Facefinho.PISO + .002) else 0.0 # apanhou tudo o que dava na mão: é a deixa do Wilson
			if not Rede.cliente() and (_tl > dura or _caindo > 2.0): avancar(F.COMPOSTO)
	if not nivel.em_cena: _gente(dt) # a cena pode ter começado agora mesmo

# ---------- os outros personagens ----------
func _por_gente(id: String) -> void:
	var b: Boneco = Wilson.criar() if id == "wilson" else Elenco.corpo(id); add_child(b); gente[id] = b; if id == nivel.reator_id: b.armadura()
	var l := Label3D.new(); l.text = "!"; l.font_size = 110; l.pixel_size = .003; l.modulate = Color(1, .8, .25); l.outline_size = 22; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.position.y = 2.12; b.add_child(l); l.visible = false; _marcas[id] = l
func _acomodar(id: String) -> void:
	var b: Boneco = gente[id]; var i: int = LUGARES.keys().find(id); b.scale = Vector3.ONE
	if fase == F.PISTAS: b.position = LUGARES[id][0]; b.rotation = Vector3(0, LUGARES[id][1], 0)
	else: b.position = Vector3(-21.4, 0, 6.0 + i * 1.7) if fase == F.SOCO or id == "wilson" else Vector3(-15 + i * 5, 6, 20); b.rotation = Vector3(0, PI / 2, 0)
	_voo[id] = {"f": randf() * TAU, "t": randf_range(4, 12), "a": -1.0}
func _gente(dt: float) -> void:
	var us := _usados(); var j = nivel.jogador
	for id in gente:
		var b: Boneco = gente[id]; b.visible = id not in us and not (id == "wilson" and fase == F.TITA); _marcas[id].visible = b.visible and fase == F.PISTAS and id not in ditas
		if not b.visible: continue
		if fase >= F.PODER and id != "wilson": _npc_voa(id, b, dt); continue
		b.parado(_t); var alvo: Node3D = j; var d: Vector3 = alvo.global_position - b.global_position
		if fase == F.PISTAS and d.length() < 4.0: b.rotation.y = lerp_angle(b.rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 4))
		if _falando == id: gesto(b, _t)
		elif fase == F.SOCO and id != "wilson": var s := sin(_t * 7 + b.semente); b.r("braco_d", -2.5 + s * .3, 0, -.2); b.r("antebraco_d", -.5 + s * .3) # torcida
static func gesto(b: Boneco, t: float) -> void: b.r("cabeca", sin(t * 7.3) * .06, sin(t * 2.1) * .12, sin(t * 3.3) * .04); b.r("braco_e", -.45 + sin(t * 3.1) * .18, 0, .12); b.r("antebraco_e", -1.15 + sin(t * 4.3) * .30, -.2)
func _npc_voa(id: String, b: Boneco, dt: float) -> void:
	## Os amigos sem jogador também voam em volta do gigante e dão uns mergulhos.
	var v: Dictionary = _voo[id]; var f = nivel.facef; var c: Vector3 = (Espaco.C + Vector3(0, -6, -42) if fase == F.TITA else f.global_position if is_instance_valid(f) else P + Vector3(0, 0, 12)); v.f += dt * .55; v.t -= dt; var i: int = LUGARES.keys().find(id)
	var p := c + Vector3(cos(v.f + i) * (8.5 + i * .5), 5.5 + sin(v.f * 1.7 + i) * 1.8, sin(v.f + i) * (8.5 + i * .5))
	if v.t < 0: v.a = 0.0; v.t = randf_range(7, 14)
	if v.a >= 0:
		v.a += dt; var u := sin(clampf(v.a / 1.1, 0, 1) * PI); p = p.lerp(c + Vector3.UP * 5, u * .8)
		if v.a > .55 and v.a - dt <= .55 and fase in [F.PODER, F.TITA]: Jogo.tocar3d("soco_forte", p, -6, 1.2, 50); nivel._faiscas(p, 20, Color(.4, .8, 1), 6.0)
		if v.a > 1.1: v.a = -1.0
	var de := b.global_position; b.global_position = de.lerp(p, 1 - exp(-dt * 4)); var d := b.global_position - de; pose_voo(b, _t, 1.0); if d.length() > .005: b.rotation.y = lerp_angle(b.rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 6))
static func pose_voo(b: Boneco, t: float, a: float) -> void:
	## Deitado no ar, um punho na frente.
	b.rotation.x = 1.05 * a; b.r("cabeca", -.75 * a); b.r("coluna", -.08 * a); b.r("peito", -.05); b.r("braco_d", -2.9 * a, 0, -.10); b.r("antebraco_d", -.10); b.r("braco_e", .25 * a, 0, .18); b.r("antebraco_e", -.35); b.r("coxa_e", .05 + sin(t * 3) * .05); b.r("coxa_d", -.25 * a + sin(t * 3 + 1) * .05); b.r("canela_e", .15); b.r("canela_d", .55 * a); b.r("pe_e", .6 * a); b.r("pe_d", .6 * a)
func marcar(p: Vector3, r: float, s: float) -> void:
	if Rede.ativo and Rede.host: Rede.r_posto_marca.rpc(p, r, s)
	mostrar_marca(p, r, s)
func mostrar_marca(p: Vector3, r: float, s: float) -> void:
	var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = .02; i.mesh = c; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, .12, .04, .08); i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); i.global_position = Vector3(p.x, .03, p.z)
	var t := i.create_tween(); t.tween_property(m, "albedo_color:a", .5, s); t.tween_callback(i.queue_free)

# ---------- cenário ----------
func _ambientar() -> void:
	var a: Environment = nivel.amb; a.background_color = Color(.022, .030, .055); a.ambient_light_color = Color(.50, .60, .85); a.ambient_light_energy = .55; a.fog_light_color = Color(.030, .038, .062); a.fog_density = .008; a.volumetric_fog_density = .008; a.volumetric_fog_length = 40; Ceu.por(a, "estrada", Color(.55, .75, 1.25) * .30, .35); nivel.balanco = Vector3.ZERO
func _b(t: Vector3, p: Vector3, m: Material, solido := false, giro := Vector3.ZERO, pai: Node3D = null) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.rotation = giro; i.material_override = m; (pai if pai else self).add_child(i)
	if solido: _parede(t, p, 1, giro)
	return i
func _parede(t: Vector3, p: Vector3, camada := 1, giro := Vector3.ZERO) -> StaticBody3D:
	var c := StaticBody3D.new(); c.collision_layer = camada; c.collision_mask = 0; var f := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = t; f.shape = x; c.add_child(f); c.position = p; c.rotation = giro; add_child(c); return c
func _cil(r: float, h: float, p: Vector3, m: Material, pai: Node3D = null, giro := Vector3.ZERO) -> MeshInstance3D: var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.radial_segments = 20; i.mesh = c; i.position = p; i.rotation = giro; i.material_override = m; (pai if pai else self).add_child(i); return i
func _luz(p: Vector3, cor: Color, e: float, r: float, pai: Node3D = null) -> OmniLight3D: var l := OmniLight3D.new(); l.position = p; l.light_color = cor; l.light_energy = e; l.omni_range = r; (pai if pai else self).add_child(l); return l
func _txt(t: String, p: Vector3, tam: int, cor: Color, giro := 0.0, px := .004, pai: Node3D = null) -> Label3D: var l := Label3D.new(); l.text = t; l.font_size = tam; l.pixel_size = px; l.modulate = cor; l.position = p; l.rotation.y = giro; l.outline_size = 0; (pai if pai else self).add_child(l); return l
func _modelo(n: String, p: Vector3, giro := 0.0, esc := 1.0, pai: Node3D = null) -> Node3D: var x: Node3D = load("res://assets/modelos/%s/%s.gltf" % [n, n]).instantiate(); x.position = p; x.rotation.y = giro; x.scale = Vector3.ONE * esc; (pai if pai else self).add_child(x); return x
func _glb(n: String, p: Vector3, giro := 0.0, esc := 1.0, pai: Node3D = null, meio := Vector3.ZERO) -> Node3D:
	var x: Node3D = load("res://assets/modelos/%s/%s.glb" % [n, n]).instantiate(); var c := Node3D.new(); c.add_child(x); x.position = -meio; c.position = p; c.rotation.y = giro; c.scale = Vector3.ONE * esc; (pai if pai else self).add_child(c); return c
func _montar() -> void:
	seed(77); var c: Callable = bus._cor; var ac: Callable = bus._acesa; var branco: Material = c.call(Color(.72, .73, .72), .6); var verm: Material = c.call(Color(.55, .03, .025), .4); var ferro: Material = nivel.mat("rusty_metal_02", Color(.40, .40, .42), .6); var preto: Material = c.call(Color(.02, .02, .022), .6)
	# Chão: pátio, estrada e mato
	_parede(Vector3(120, .4, 120), Vector3(0, -.2, 10)); Espelho.molhado(_b(Vector3(46, .04, 17), Vector3(0, -.02, 8.5), nivel.mat("asphalt_02", Color(.62, .63, .66), .5, .85))); Espelho.molhado(_b(Vector3(18, .02, 9.4), Vector3(0, .0, 9), nivel.mat("concrete_floor_worn_001", Color(.60, .61, .62), .8, .7))); Espelho.molhado(_b(Vector3(160, .04, 12), Vector3(0, -.03, 23), nivel.mat("asphalt_04", Color(.42, .43, .46), .5, .85))); for z in [17.2, 28.8]: _b(Vector3(160, .16, .22), Vector3(0, .03, z), nivel.mat("concrete_wall_006", Color(.55, .55, .55), .8))
	var mato: Material = nivel.mat("damaged_concrete_floor", Color(.13, .125, .09), .9); Espelho.molhado(_b(Vector3(160, .02, 60), Vector3(0, -.05, 59), mato)); Espelho.molhado(_b(Vector3(160, .02, 60), Vector3(0, -.05, -30), mato)); for s in [-1, 1]: Espelho.molhado(_b(Vector3(57, .02, 17), Vector3(51.5 * s, -.05, 8.5), mato))
	for k in 13: _b(Vector3(3.0, .012, .16), Vector3(-42 + k * 7, .0, 23), c.call(Color(.55, .50, .30), .8))
	var arv := []; for k in 3: arv.append(bus._arvore(k))
	var casca: Material = c.call(Color(.05, .045, .038), .95)
	for k in 22: var a := MeshInstance3D.new(); a.mesh = arv[k % 3]; a.material_override = casca; a.rotation.y = randf() * TAU; a.scale = Vector3.ONE * randf_range(.9, 1.7); add_child(a); a.position = Vector3(randf_range(-38, 38), 0, randf_range(32, 46)) if k % 2 else Vector3(randf_range(22, 38) * (1 if k % 4 == 0 else -1), 0, randf_range(-14, 13))
	for q in [Vector3(-7.5, .0, 4.6), Vector3(12, -.0, 22)]: _modelo("water_manhole_cover", q, randf())
	for k in 5: _b(Vector3(.12, .008, 4.6), Vector3(-20 + k * 2.8, .004, 3.4), c.call(Color(.62, .60, .55), .85)) # vagas pintadas
	for k in 4: _modelo("concrete_road_barrier", Vector3(-20.5 + k * 1.7, 0, 16.4), PI)
	# Cobertura e bombas
	var ini := get_child_count(); var chapa: Material = nivel.mat("blue_metal_plate", Color(.92, .94, .96), .35); var tt := MeshInstance3D.new(); tt.mesh = Malhas.caixa(Vector3(17.2, .62, 8.6), .22); tt.position = Vector3(0, 5.36, 9); tt.material_override = branco; add_child(tt); _parede(Vector3(17, .55, 8.4), Vector3(0, 5.3, 9))
	_b(Vector3(16.6, .05, 8.0), Vector3(0, 5.03, 9), chapa); for x in 8: _b(Vector3(.05, .05, 8.0), Vector3(-7.7 + x * 2.2, 5.0, 9), branco)
	for q in [[Vector3(17.24, .20, .04), Vector3(0, 5.36, 13.30)], [Vector3(17.24, .20, .04), Vector3(0, 5.36, 4.70)], [Vector3(.04, .20, 8.64), Vector3(8.62, 5.36, 9)], [Vector3(.04, .20, 8.64), Vector3(-8.62, 5.36, 9)]]: _b(q[0], q[1], verm); _b(Vector3(q[0].x, .035, q[0].z) + Vector3(.02, 0, .02), q[1] - Vector3(0, .15, 0), ac.call(Color(1, .12, .06), 2.6))
	for x in [-6.4, 6.4]:
		_cil(.19, 5.0, Vector3(x, 2.5, 9), branco); _parede(Vector3(.38, 5, .38), Vector3(x, 2.5, 9)); _cil(.21, 1.0, Vector3(x, .55, 9), verm); _cil(.30, .05, Vector3(x, .04, 9), ferro); _cil(.32, .16, Vector3(x, 4.95, 9), branco); _cil(.035, 4.9, Vector3(x + .24, 2.45, 9.05), ferro) # coluna redonda, base parafusada e calha
		for k in 6: _cil(.018, .05, Vector3(x + cos(k * TAU / 6) * .255, .085, 9 + sin(k * TAU / 6) * .255), ferro)
		_modelo("korean_fire_extinguisher_01", Vector3(x - .1, .75, 9.24), 0.0)
	for x in [-3.2, 3.2]: _bomba(Vector3(x, 0, 9), branco, verm, preto)
	for x in [-5.0, 0.0, 5.0]: for z in [7.0, 11.0]: _b(Vector3(1.12, .05, .72), Vector3(x, 5.0, z), ferro); _b(Vector3(1.0, .04, .6), Vector3(x, 4.98, z), ac.call(Color(.90, .96, 1), 4.5))
	for x in [-4.4, 4.4]: var l := SpotLight3D.new(); l.position = Vector3(x, 5.0, 9); l.rotation.x = -PI / 2; l.spot_range = 9.5; l.spot_angle = 66; l.light_energy = 10; l.light_color = Color(.86, .94, 1); l.shadow_enabled = Jogo.op.qualidade > 1; add_child(l); _luzes.append([l, 10.0])
	_txt("POSTO  W", Vector3(0, 5.36, 13.34), 120, Color(1, .95, .85), 0.0, .0036); _cobertura = get_children().slice(ini)
	_parede(Vector3(.35, 7.5, .35), Vector3(-17, 3.75, 15)); for s in [-1, 1]: _cil(.09, 6.6, Vector3(-17 + .9 * s, 3.3, 15), ferro)
	_b(Vector3(3.4, 2.6, .34), Vector3(-17, 7.6, 15), ferro); _b(Vector3(3.2, 2.4, .37), Vector3(-17, 7.6, 15), verm); _b(Vector3(3.0, 1.1, .39), Vector3(-17, 8.0, 15), ac.call(Color(1, .82, .55), 1.4)); for s in [0.0, PI]: _txt("W", Vector3(-17, 8.0, 15.21 if s == 0 else 14.79), 190, Color(.45, .02, .02), s, .005); _txt("GASOLINA  6,66", Vector3(-17, 6.95, 15.21 if s == 0 else 14.79), 60, Color(1, .9, .7), s, .0055)
	# Loja
	loja = Node3D.new(); add_child(loja); var par: Material = nivel.mat("worn_plaster_wall", Color(.74, .73, .68), .55); var tijolo: Material = nivel.mat("painted_brick", Color(.70, .69, .66), .6); var teto: Material = c.call(Color(.62, .62, .60), .9)
	Espelho.molhado(_b(Vector3(19.4, .04, 12.4), Vector3(0, .0, -6), nivel.mat("floor_tiles_06", Color(.78, .78, .76), .45, .6), false, Vector3.ZERO, loja)); _b(Vector3(19.6, .3, 12.8), Vector3(0, 3.65, -6), teto, true)
	_b(Vector3(19.4, 3.5, .25), Vector3(0, 1.75, -12.1), par, true); for s in [-1, 1]: _b(Vector3(.25, 3.5, 12.2), Vector3(9.6 * s, 1.75, -6), par, true); _b(Vector3(1.0, 3.5, .25), Vector3(9.2 * s, 1.75, 0), tijolo, true); _b(Vector3(7.2, .75, .25), Vector3(5.1 * s, .375, 0), tijolo, true); _b(Vector3(7.3, .06, .36), Vector3(5.1 * s, .77, .02), nivel.mat("concrete_wall_006", Color(.6, .6, .6), .6)); for y in [.83, 2.94]: _b(Vector3(7.1, .07, .11), Vector3(5.1 * s, y, 0), preto)
	for s in [-1, 1]: _b(Vector3(.12, 3.5, .20), Vector3(1.5 * s, 1.75, 0), preto, true); _b(Vector3(.08, 2.2, .12), Vector3(5.1 * s, 1.85, 0), preto)
	_b(Vector3(19.6, .75, .3), Vector3(0, 3.35, .05), verm, true); _txt("CONVENIÊNCIA  24 H", Vector3(0, 3.36, .22), 90, Color(1, .93, .80), 0.0, .0045)
	var vidro: StandardMaterial3D = c.call(Color(.45, .60, .65, .13), .05); vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vidro.cull_mode = BaseMaterial3D.CULL_DISABLED; for s in [-1, 1]: var v := _b(Vector3(7.1, 2.2, .03), Vector3(5.1 * s, 1.87, 0), vidro); v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v.add_to_group("vidro_posto"); _parede(Vector3(7.1, 2.3, .06), Vector3(5.1 * s, 1.87, 0), 32)
	for x in 13: _b(Vector3(.03, .02, 12.0), Vector3(-9.0 + x * 1.5, 3.485, -6), branco, false, Vector3.ZERO, loja)
	for z in 9: _b(Vector3(19.0, .02, .03), Vector3(0, 3.485, -11.4 + z * 1.35), branco, false, Vector3.ZERO, loja) # forro de placas
	for x in [-5.5, 0.0, 5.5]: for z in [-3.2, -8.6]: _b(Vector3(1.75, .04, .36), Vector3(x, 3.475, z), branco, false, Vector3.ZERO, loja); _b(Vector3(1.6, .05, .22), Vector3(x, 3.47, z), ac.call(Color(.90, 1, .94), 3.2), false, Vector3.ZERO, loja)
	for q in [[-5.2, -3.4], [5.2, -3.4], [-5.2, -8.8], [5.2, -8.8]]: _luzes.append([_luz(Vector3(q[0], 3.0, q[1]), Color(.86, .98, .92), 1.5, 8.5, loja), 1.5])
	for z in [-4.4, -7.6]: _gondola(Vector3(-2.2, 0, z), preto, branco)
	_geladeiras(preto, ac); _balcao(c, ac, preto, verm)
	_prateleira(Vector3(-9.18, .0, -4.2), PI / 2); _prateleira(Vector3(-9.18, 0, -5.75), PI / 2); _parede(Vector3(.7, 2, 3.2), Vector3(-9.1, 1, -5)); _modelo("metal_trash_can", Vector3(2.6, 0, .75)); _modelo("WetFloorSign_01", Vector3(2.0, .02, -2.4), .5, 1.0, loja); _modelo("cardboard_box_01", Vector3(-8.7, .02, -11.3), .3, 1.0, loja)
	for q in [[Vector3(5.2, 0, -11.45), 0.0, loja], [Vector3(-8.6, 0, .65), 0.0, null]]: _glb("maquina_lanche", q[0], q[1], .01, q[2]); _parede(Vector3(1.0, 2.0, 1.0), q[0] + Vector3(0, 1, 0)); _luzes.append([_luz(q[0] + Vector3(0, 1.4, 1.1), Color(.80, .92, 1), .8, 3.0), .8])
	for q in [["exterior_aircon_unit", Vector3(9.95, 1.0, -3), PI / 2], ["korean_public_payphone_01", Vector3(9.2, 1.15, .24), 0.0], ["trashbag", Vector3(3.3, 0, .8), .4], ["trashbag", Vector3(3.75, 0, .62), 2.1], ["plastic_crate_01", Vector3(-7.4, 0, .5), .1], ["plastic_crate_01", Vector3(-7.38, .27, .5), .25], ["plastic_crate_02", Vector3(-6.9, 0, .55), -.2], ["metal_jerrycan", Vector3(-4.6, 0, .42), .6], ["plastic_jerrycan", Vector3(-4.2, 0, .45), 2.0], ["compost_bags", Vector3(7.0, .07, .75), 0.0], ["fire_hydrant", Vector3(-12.0, 0, 15.6), .3], ["plastic_broom", Vector3(8.35, .02, .35), .2]]: _modelo(q[0], q[1], q[2])
	for k in 4: var pn := _modelo("old_tyre", Vector3(-10.0, .09 + k * .16, 2.4), randf() * TAU); pn.rotation.x = PI / 2
	_parede(Vector3(.65, .7, .65), Vector3(-10.0, .35, 2.4))
	for q in [["television_02", Vector3(8.6, 2.2, -11.2), -.6]]: _b(Vector3(.9, .06, .7), q[1] - Vector3(0, .04, 0), preto, false, Vector3.ZERO, loja); _modelo(q[0], q[1], q[2], 1.0, loja)
	_modelo("CoffeeCart_01", Vector3(-8.75, 0, -9.6), PI / 2, 1.0, loja); _parede(Vector3(1.1, 1.7, 2.2), Vector3(-8.75, .85, -9.6)); for z in [-8.3, -11.0]: _modelo("bar_chair_round_01", Vector3(-7.7, 0, z), randf(), 1.0, loja)
	_txt("CAFÉ", Vector3(-9.44, 2.3, -10.2), 80, Color(.9, .7, .4), PI / 2, .004, loja)
	for q in [["PROCURA-SE\nseis alunos", Vector3(-9.44, 2.1, -7.4), PI / 2], ["FACEF\nmatrículas abertas", Vector3(9.44, 2.1, -3.0), -PI / 2], ["NÃO FUME\nperto das bombas", Vector3(-6.4, 2.2, 9.23), 0.0]]: var pg := Vector3(sin(q[2]), 0, cos(q[2])) * .012; _b(Vector3(.9, .62, .01), q[1] - pg, c.call(Color(.75, .70, .55), .9), false, Vector3(0, q[2], 0)); _txt(q[0], q[1], 44, Color(.25, .03, .02), q[2], .0026)
	var car := _modelo("covered_car", Vector3(-14.5, 0, 5.4), .5); _parede(Vector3(2.0, 1.4, 4.6), Vector3(-14.5, .7, 5.4), 1, Vector3(0, .5, 0)); car.name = "Carro"
	for q in [[Vector3(-10.6, 0, 1.0), 0.0], [Vector3(10.4, 0, .9), .4]]: _modelo("propane_tank", q[0], q[1])
	for x in [-23.0, 24.0]: var p := _modelo("street_lamp_01", Vector3(x, 0, 17.4), 0.0, 1.5); p.rotation.y = PI / 2 if x < 0 else -PI / 2; var l := SpotLight3D.new(); l.position = Vector3(x, 5.6, 19); l.rotation.x = -PI / 2; l.spot_range = 10; l.spot_angle = 62; l.light_energy = 12; l.light_color = Color(1, .70, .38); add_child(l)
	var lua := DirectionalLight3D.new(); lua.rotation = Vector3(-.85, .5, 0); lua.light_color = Color(.50, .64, 1); lua.light_energy = .9; lua.shadow_enabled = Jogo.op.qualidade > 0; add_child(lua)
	# Ninguém sai do posto, nem voando
	for s in [-1, 1]: _parede(Vector3(.5, 40, 60), Vector3(22.5 * s, 18, 6), 32)
	_parede(Vector3(60, 40, .5), Vector3(0, 18, 28), 32); _parede(Vector3(60, 40, .5), Vector3(0, 23.9, -12.5), 32); _parede(Vector3(60, .5, 60), Vector3(0, 24, 6), 32); for s in [-1, 1]: _parede(Vector3(13, 6, .3), Vector3(16.2 * s, 3, .2), 32)
	for q in [Vector3(-1.0, 0, -11.0), Vector3(8.4, 0, -4.0), Vector3(-10, 0, 13), Vector3(9, 0, 15), Vector3(0, 0, 17)]: nivel.por_comida(P + q)
	randomize()
func _bomba(p: Vector3, _branco: Material, _verm: Material, _preto: Material) -> void:
	## Ilha de concreto com duas bombas de verdade (modelo de sixpence, CC-BY) e pinos de proteção.
	var il := MeshInstance3D.new(); il.mesh = Malhas.caixa(Vector3(1.6, .18, 3.8), .08); il.position = p + Vector3(0, .07, 0); il.material_override = nivel.mat("concrete_wall_006", Color(.62, .62, .60), .8); add_child(il); _parede(Vector3(1.6, .14, 3.8), p + Vector3(0, .07, 0))
	var am: Material = nivel.mat("rusty_painted_metal", Color(1.0, .78, .12), .5)
	for s in [-1, 1]:
		_glb("bomba_posto", p + Vector3(0, .15, .82 * s), 0.0 if s > 0 else PI, 1.0, null, Vector3(0, -1.1, 0)); _parede(Vector3(.70, 2.1, 1.3), p + Vector3(0, 1.1, .82 * s))
		for l in [-1, 1]: _cil(.055, .95, p + Vector3(.62 * l, .5, 1.75 * s), am); var tp := MeshInstance3D.new(); var es := SphereMesh.new(); es.radius = .055; es.height = .11; tp.mesh = es; tp.position = p + Vector3(.62 * l, .975, 1.75 * s); tp.material_override = am; add_child(tp)
func _prateleira(p: Vector3, giro: float) -> void: _glb("prateleira_loja", p, giro, .0262, loja, Vector3(0, 4, -6.9))
func _gondola(p: Vector3, _preto: Material, _branco: Material) -> void:
	for k in 3: for s in [0.0, PI]: _prateleira(p + Vector3(-1.52 + k * 1.52, .02, 0), s)
	for s in [-1, 1]: _b(Vector3(.04, 1.75, .74), p + Vector3(2.32 * s, .88, 0), bus._cor(Color(.16, .16, .17), .5, .4), false, Vector3.ZERO, loja)
	_b(Vector3(4.6, .10, .74), p + Vector3(0, .05, 0), bus._cor(Color(.10, .10, .11), .5, .4), false, Vector3.ZERO, loja); _parede(Vector3(4.7, 1.8, .85), p + Vector3(0, .9, 0))
func _produtos(p: Vector3, alturas: Array, larg: float, prof: Array, alt: float, garrafa := false) -> void:
	## Pacotes e garrafas num só desenho, para não pesar.
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; var malha: ArrayMesh = Malhas.torno([[.001, -.5, .35], [.036, -.5, .35], [.040, -.46, .4], [.040, -.22, .4], [.0405, -.21, 1.0], [.0405, .06, 1.0], [.040, .07, .4], [.038, .16, .35], [.022, .30, .3], [.015, .38, .3], [.015, .44, .35], [.018, .445, .9], [.018, .5, .9], [.001, .5, .9]], 12) if garrafa else Malhas.caixa(Vector3.ONE, .06)
	var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.roughness = .12 if garrafa else .5; m.mesh = malha; var passo := .115 if garrafa else .19; var n := int(larg / passo); m.instance_count = n * alturas.size() * prof.size(); var i := 0
	var cores := [Color(.65, .05, .04), Color(.85, .55, .04), Color(.05, .22, .55), Color(.06, .38, .12), Color(.70, .68, .62), Color(.45, .10, .42), Color(.80, .28, .03)]
	for y in alturas: for z in prof:
		var cor: Color = cores.pick_random()
		for k in n:
			if k % 5 == 0: cor = cores.pick_random()
			var h := alt * randf_range(.62, .98); var falta := randf() < .10; var esc := Vector3(1, h, 1) if garrafa else Vector3(.16, h, .13); m.set_instance_transform(i, Transform3D(Basis().rotated(Vector3.UP, randf_range(-.12, .12)).scaled(esc if not falta else Vector3.ONE * .001), p + Vector3(-larg / 2 + (k + .5) * passo, y + h / 2, z))); m.set_instance_color(i, cor * randf_range(.75, 1.1)); i += 1
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = mt; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; loja.add_child(mi)
func _geladeiras(preto: Material, ac: Callable) -> void:
	for k in 5:
		var x := -4.9 + k * 1.75; _b(Vector3(1.7, 2.3, .10), Vector3(x, 1.15, -11.9), ac.call(Color(.55, .80, 1), .55), false, Vector3.ZERO, loja); for s in [-1, 1]: _b(Vector3(.07, 2.35, .75), Vector3(x + .85 * s, 1.17, -11.55), preto, false, Vector3.ZERO, loja)
		for y in [.10, .65, 1.20, 1.75, 2.33]: _b(Vector3(1.68, .03, .70), Vector3(x, y, -11.55), preto, false, Vector3.ZERO, loja)
	for k in 10: var vx := -5.75 + k * .875 + .44; for y in [.06, 2.30]: _b(Vector3(.84, .06, .04), Vector3(vx, y, -11.16), preto, false, Vector3.ZERO, loja)
	for k in 11: _b(Vector3(.045, 2.3, .045), Vector3(-5.78 + k * .875, 1.18, -11.16), preto, false, Vector3.ZERO, loja)
	for k in 10: _cil(.012, .7, Vector3(-5.78 + k * .875 + (.09 if k % 2 else .79), 1.2, -11.11), bus._cor(Color(.6, .6, .62), .25, .9), loja)
	var vg: StandardMaterial3D = bus._cor(Color(.6, .8, .9, .10), .04); vg.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _b(Vector3(8.7, 2.2, .01), Vector3(-1.4, 1.18, -11.17), vg, false, Vector3.ZERO, loja).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_produtos(Vector3(-1.4, 0, -11.5), [.12, .67, 1.22, 1.77], 8.5, [.16, -.02], .40, true); _parede(Vector3(8.8, 2.4, .85), Vector3(-1.4, 1.2, -11.6)); _luzes.append([_luz(Vector3(-1.4, 1.7, -10.6), Color(.55, .80, 1), 1.1, 4.5, loja), 1.1])
func _balcao(c: Callable, ac: Callable, preto: Material, verm: Material) -> void:
	_b(Vector3(.75, 1.02, 4.2), Vector3(6.9, .51, -7.4), nivel.mat("rough_pine_door", Color(.45, .30, .18), .5), true); _b(Vector3(.85, .05, 4.3), Vector3(6.9, 1.04, -7.4), preto, false, Vector3.ZERO, loja); _glb("caixa_registradora", Vector3(6.95, 1.065, -6.6), PI / 2, .028, loja); _modelo("vintage_microwave", Vector3(6.95, 1.065, -9.0), -PI / 2, .55, loja)
	for q in [["long_life_food", Vector3(6.75, 1.065, -7.5), 1.4], ["bananas", Vector3(6.85, 1.10, -8.2), .5], ["croissant", Vector3(6.8, 1.07, -5.7), .3], ["croissant", Vector3(6.95, 1.07, -5.55), 1.2], ["spray_paint_bottles", Vector3(7.0, 1.065, -7.9), .9]]: _modelo(q[0], q[1], q[2], 1.0, loja)
	for k in 5: _modelo("wine_bottles_01", Vector3(9.12, 2.13, -9.1 + k * .78), PI / 2, 1.0, loja)
	_b(Vector3(.35, 2.1, 4.2), Vector3(9.25, 1.05, -7.4), preto, true); var g := Node3D.new(); loja.add_child(g); for k in 3: for i in 16: _b(Vector3(.05, .15, .10), Vector3(9.03, .95 + k * .38, -9.2 + i * .24), verm if (i + k) % 3 else c.call(Color(.75, .74, .70), .6), false, Vector3.ZERO, g)

# ---------- o ônibus ----------
func _onibus() -> void:
	bus._montar_onibus(); var b: Node3D = bus._bus; b.reparent(self); b.position = VAGA; for x in bus._inteiro: x.visible = false
	for x in bus._rasgado: x.visible = not (x is Light3D)
	_parede(Vector3(3.2, 3.4, 11.6), VAGA + Vector3(0, 1.7, 0)) # ninguém entra mais nele
func derrubar(com_festa := true) -> void:
	## O gigante não cabe embaixo da cobertura: ela e as bombas vão pelos ares.
	if _cobertura.is_empty(): return
	for x in _cobertura: x.queue_free()
	_luzes = _luzes.filter(func(x): return not x[0].is_queued_for_deletion()); _cobertura.clear()
	for x in [-3.2, 3.2]: Ruina.chama(self, Vector3(x, .2, 9), 2.0); _b(Vector3(1.6, .14, 3.4), Vector3(x, .07, 9), bus._cor(Color(.05, .045, .04), .9), true)
	var l := _luz(Vector3(0, 9, 13), Color(.55, .70, 1), 4.0, 24); l.omni_attenuation = .6
	if com_festa: Ruina.destrocos(self, P + Vector3(0, 5, 9), 46, Vector3(8, .6, 4), 7.0, bus._cor(Color(.70, .70, .68), .7), 0.0); Ruina.bola(self, P + Vector3(-3.2, 1, 9), 4.5, 1.5); Ruina.bola(self, P + Vector3(3.2, 1, 9), 4.5, 1.7); Jogo.tocar("mega", 8, .9)
func explodido() -> void:
	## Carcaça queimada, vidros no chão e a porta da loja travada.
	if _carcaca: return
	_carcaca = true; var b: Node3D = bus._bus; var carvao := StandardMaterial3D.new(); carvao.albedo_color = Color(.022, .019, .018); carvao.albedo_texture = load("res://assets/texturas/rusty_metal_02_diff.jpg"); carvao.roughness = .95; carvao.uv1_triplanar = true
	for m in b.find_children("*", "MeshInstance3D", true, false): m.material_override = carvao; if m.position.y > 2.8: m.rotation += Vector3(randf_range(-.2, .2), 0, randf_range(-.25, .25)); m.position.y -= randf_range(0, .5)
	for l in b.find_children("*", "Light3D", true, false) + b.find_children("*", "Label3D", true, false): l.queue_free()
	b.rotation.z = .06; for q in [Vector3(0, 1.0, -3.5), Vector3(.4, 1.2, 0), Vector3(-.4, 1.0, 3.4)]: Ruina.chama(self, VAGA + q, 2.3, q.z > -1)
	for v in get_tree().get_nodes_in_group("vidro_posto"): v.visible = false
	for x in _luzes: x[0].light_energy = x[1] * .45
	_b(Vector3(3.0, 2.95, .10), Vector3(0, 1.48, .12), nivel.mat("rusty_painted_metal", Color(.42, .43, .45), .8), true, Vector3(0, 0, .03)); for k in 12: _b(Vector3(2.96, .02, .03), Vector3(0, .25 + k * .24, .19), bus._cor(Color(.08, .08, .08), .7), false, Vector3(0, 0, .03))
	for k in 16: var d := _modelo("metal_trash_can", Vector3.ZERO) if k == 0 else _b(Vector3(randf_range(.2, .9), .03, randf_range(.2, .7)), Vector3.ZERO, carvao, false, Vector3(0, randf() * TAU, randf_range(-.1, .1))); d.position = VAGA + Vector3(randf_range(-9, 4), .03, randf_range(-5, 8))
	_parede(Vector3(19.4, 3.4, .1), Vector3(0, 1.7, .10), 32)
