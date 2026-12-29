extends "res://scripts/ambiente.gd"
## Cutscene de teste, separada do jogo. Gravar: ferramentas/gravar_cutscene.sh
const EX := Vector3(0, 0, -200) # o exterior fica longe do corredor
var _foi := false; var _pula: Label; var cam: Camera3D; var turma := {}; var _anda := {}; var _leg: Label; var _nome: Label; var _preto: ColorRect; var _titulo: Label; var _de := Transform3D(); var _ate := Transform3D(); var _tc := 0.0; var _dc := 1.0; var _f0 := 40.0; var _f1 := 40.0; var _rel := 0.0; var _raio: DirectionalLight3D; var _demo; var _env: Environment; var _folhas := []; var _mao := 0.0; var _joia := 0.0

func _ready() -> void:
	seed(4242); _px = _eixo(34); _pz = _eixo(33)
	_env = Environment.new(); _env.background_mode = Environment.BG_COLOR; _env.background_color = Color(.006, .009, .016); _env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; _env.ambient_light_color = Color(.45, .58, .85); _env.ambient_light_energy = .16; _env.tonemap_mode = Environment.TONE_MAPPER_ACES; _env.tonemap_exposure = 1.3; _env.glow_enabled = true; _env.glow_intensity = .6; Jogo.ambiente(_env, true)
	Ceu.por(_env, "noite", Color(1.1, 1.35, 2.0) * .30); _env.fog_light_color = Color(.022, .030, .045); _env.fog_density = .016; _env.volumetric_fog_density = .018; _env.volumetric_fog_length = 40
	var we := WorldEnvironment.new(); we.environment = _env; add_child(we)
	_construir(); _mobiliar(); _exterior()
	cam = Camera3D.new(); cam.far = 120; add_child(cam); cam.make_current(); hud = null
	var ids := Elenco.L.keys()
	for k in ids.size():
		var b := Elenco.corpo(ids[k]); add_child(b); turma[ids[k]] = b; _anda[ids[k]] = 0.0
		if ids[k] in ["talao", "china", "liro"]:
			var l := SpotLight3D.new(); l.name = "Luz"; l.position = Vector3(-.26, 1.12, .32); l.rotation = Vector3(-.06, PI, 0); l.spot_range = 20; l.spot_angle = 24; l.light_energy = 7; l.light_color = Color(1, .95, .85); l.shadow_enabled = true; l.light_projector = load("res://assets/gerados/facho.png"); b.add_child(l)
	var ui := CanvasLayer.new(); add_child(ui); var f := ColorRect.new(); f.set_anchors_preset(Control.PRESET_FULL_RECT); var pm := ShaderMaterial.new(); pm.shader = load("res://shaders/pos.gdshader"); f.material = pm; ui.add_child(f)
	for y in [0, 1]: var c := ColorRect.new(); c.color = Color.BLACK; ui.add_child(c); c.set_anchors_preset(Control.PRESET_TOP_WIDE if y == 0 else Control.PRESET_BOTTOM_WIDE); c.offset_top = 0 if y == 0 else -84; c.offset_bottom = 84 if y == 0 else 0
	_nome = _rotulo(ui, 17, -72); _nome.modulate = Color(.95, .70, .35); _leg = _rotulo(ui, 23, -48)
	_preto = ColorRect.new(); _preto.color = Color.BLACK; _preto.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(_preto)
	_titulo = _rotulo(ui, 150, 0); _titulo.set_anchors_preset(Control.PRESET_FULL_RECT); _titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _titulo.text = "FACEF"; _titulo.modulate = Color(.75, .06, .03, 0)
	_pula = _rotulo(ui, 16, -26); _pula.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); _pula.offset_left = -420; _pula.offset_right = -24; _pula.offset_top = -36; _pula.offset_bottom = -12; _pula.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _pula.modulate = Color(1, 1, 1, .75); _pula.text = "%s pular" % Jogo.tecla("interagir")
	Relator.carregando = false; _som("vento", 0); _som("musica", -4)
	if Jogo.teste: Rede._args() # como no jogo: a sala já existe antes da abertura
	if Jogo.teste and not "--gravar" in OS.get_cmdline_user_args(): load("res://ferramentas/roteiro_abertura.gd").new().rodar(self)
	_dirigir()

func _rotulo(ui: Node, tam: int, y: float) -> Label:
	var l := Label.new(); ui.add_child(l); l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); l.offset_left = -560; l.offset_right = 560; l.offset_top = y; l.offset_bottom = y + tam * 1.4; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_shadow_color", Color.BLACK); return l
func _som(n: String, db: float) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new(); a.stream = Jogo.laco(n); a.volume_db = db; add_child(a); a.play(); return a

func _exterior() -> void: var x := Fachada.montar(self, EX); _folhas = x.folhas; _raio = x.raio

func _olha(p: Vector3, a: Vector3) -> Transform3D: return Transform3D(Basis(), p).looking_at(a, Vector3.UP)
func plano(p0: Vector3, a0: Vector3, p1: Vector3, a1: Vector3, s: float, f0 := 40.0, f1 := 40.0) -> void: _de = _olha(p0, a0); _ate = _olha(p1, a1); _tc = 0; _dc = s; _f0 = f0; _f1 = f1
func fala(q: String, t: String, s: float) -> void:
	if Falas.dados().has(q): var x: Array = Falas.dados()[q]; t = x[2] if x.size() > 2 else x[1]; s = maxf(s, Falas.dura(q) + .15); Falas.tocar(q, self, 7); q = Falas.nome(x[0])
	_nome.text = q; _leg.text = t; await get_tree().create_timer(s).timeout; _nome.text = ""; _leg.text = ""
func esp(s: float) -> Signal: return get_tree().create_timer(s).timeout
func por_turma(o: Vector3, giro: float, vel: float) -> void:
	var l := [["talao", 0, 0], ["liro", .95, -.35], ["positanga", -.95, -.45], ["apu", .45, -1.35], ["china", -.5, -1.45], ["ceo", 1.35, -1.55]]
	for x in l: var b: Boneco = turma[x[0]]; b.position = o + Vector3(x[1], 0, x[2]).rotated(Vector3.UP, giro); b.rotation.y = giro; _anda[x[0]] = vel
func relampago() -> void:
	Jogo.tocar("explosao", -10, .55)
	for e in [3.2, .4, 4.5, 0.0]: _raio.light_energy = e; _env.background_energy_multiplier = 1.0 + e * 2.2; _env.background_color = Color(.006, .009, .016).lerp(Color(.12, .15, .22), e / 4.5); await esp(.07)

func _dirigir() -> void:
	# 1. A faculdade
	por_turma(EX + Vector3(0, 0, 21), PI, 0)
	plano(EX + Vector3(-7, 1.0, 19), EX + Vector3(0, 4.2, 0), EX + Vector3(-4.5, 1.5, 16), EX + Vector3(0, 4.0, 0), 7, 48, 44); create_tween().tween_property(_preto, "modulate:a", 0.0, 2.5)
	await esp(2.6); relampago(); await fala("", "Faculdade abandonada. 23h47.", 3.2); await esp(.9)
	# 2. A turma de costas
	por_turma(EX + Vector3(0, 0, 14.5), PI, 1.25)
	plano(EX + Vector3(.4, 1.5, 19.5), EX + Vector3(0, 2.6, 0), EX + Vector3(.2, 1.35, 13.4), EX + Vector3(0, 2.3, 0), 7, 42, 42)
	await esp(.5); await fala("n01", "", 3.0); await fala("n02", "", 2.4); await esp(.6)
	# 3. De frente, andando
	por_turma(EX + Vector3(0, 0, 11), PI, .9)
	plano(EX + Vector3(-1.9, 1.25, 6.0), EX + Vector3(.2, 1.35, 11), EX + Vector3(-1.5, 1.35, 3.5), EX + Vector3(.2, 1.3, 7.2), 6.6, 40, 36)
	await esp(.3); await fala("n03", "", 2.7); _joia = 1; await fala("n04", "", 2.6); _joia = 0; await esp(.6)
	# 4. A porta abre sozinha
	por_turma(EX + Vector3(0, 0, 8.2), PI, 0); turma.liro.position = EX + Vector3(1.25, .40, 2.3); turma.liro.rotation.y = PI + .35
	plano(EX + Vector3(1.0, 1.55, 6.6), EX + Vector3(0, 1.6, 0), EX + Vector3(.7, 1.55, 5.9), EX + Vector3(0, 1.6, 0), 5.6, 40, 32)
	await esp(1.1)
	for p in _folhas: p.mover(true, p.to_global(Vector3(.5, 1, 2 if p == _folhas[0] else -2)))
	await esp(1.3); await fala("n05", "", 2.6); await esp(.5)
	# 5. Corredor
	Ceu.tirar(_env); $Lua.visible = false; _env.background_color = Color.BLACK; _env.fog_density = .03; _env.ambient_light_energy = .07; _mao = 1
	var c := Vector3(_cx(1) - .5, 0, _cz(5)); _fila(c, .7)
	plano(c + Vector3(7.0, 1.25, .1), c + Vector3(1, 1.35, 0), c + Vector3(10.0, 1.35, 0), c + Vector3(4, 1.35, 0), 5, 46, 42)
	Jogo.tocar("distante1", 2); await esp(1.4); await fala("n06", "", 2.9); await esp(.3)
	# 6. A lousa
	var s := Vector3(_cx(6), 0, _cz(2)); plano(s + Vector3(.6, 1.6, .6), s + Vector3(0, 1.5, -3.5), s + Vector3(-.1, 1.5, -1.5), s + Vector3(-.2, 1.45, -3.5), 4.2, 46, 40)
	var lz := SpotLight3D.new(); lz.position = s + Vector3(.7, 1.5, 2); add_child(lz); lz.look_at(s + Vector3(-.1, 1.45, -3.5)); lz.spot_angle = 26; lz.spot_range = 12; lz.light_energy = 9; lz.light_projector = load("res://assets/gerados/facho.png"); lz.shadow_enabled = true
	await esp(1.3); await fala("n07", "", 2.9); 
	# 7. Ele aparece
	_fila(c + Vector3(1.0, 0, 0), 0); Jogo.tocar("susto", -5); lz.queue_free()
	for k in ["apu", "china", "ceo", "positanga"]: turma[k].visible = false
	turma.talao.position = c + Vector3(4.6, 0, -.72); turma.liro.position = c + Vector3(4.9, 0, .74)
	_demo = load("res://ferramentas/manequim_facef.gd").novo(); add_child(_demo); _demo.rotation.y = -PI / 2; _demo.position = Vector3(_cx(11), 0, _cz(5)); _demo.visible = false
	for b in turma.values(): if b.has_node("Luz"): b.get_node("Luz").light_energy = 1.0
	plano(c + Vector3(2.4, 1.55, .15), Vector3(_cx(11), 1.5, _cz(5)), c + Vector3(2.9, 1.5, .1), Vector3(_cx(11), 1.5, _cz(5)), 7.5, 38, 26)
	await esp(1.6); Jogo.tocar("gemido2", 6, .6); _demo.visible = true; await esp(1.7)
	for x in [8, 5]: _apaga(true); Jogo.tocar("seco", 0, .5); await esp(.45); _demo.position.x = _cx(x); _demo.raiva = 1.0 if x == 5 else .4; _apaga(false); Jogo.tocar("passo2", 8, .45); await esp(1.0)
	_demo.corre = true; Jogo.tocar("rugido", 5); Jogo.tocar("grito", 0); await esp(.75)
	_preto.modulate.a = 1; Jogo.tocar("tiro", 4); await esp(1.4)
	create_tween().tween_property(_titulo, "modulate:a", 1.0, .1); Jogo.tocar("explosao", 0, .7); await esp(3.4); create_tween().tween_property(_titulo, "modulate:a", 0.0, 1.0); await esp(1.4); _entrar()
func _entrar() -> void:
	## Acabou ou alguém pulou: começa a partida.
	if _foi: return
	_foi = true; _preto.modulate.a = 1; _nome.text = ""; _leg.text = ""; _pula.text = "CARREGANDO..."
	if "--gravar" in OS.get_cmdline_user_args(): get_tree().quit(); return
	await get_tree().process_frame; await get_tree().process_frame; Jogo.ir("ambiente")
func _fila(c: Vector3, vel: float) -> void:
	por_turma(c, PI / 2, vel)
	for x in [["talao", 0, .3], ["liro", -.7, -.4], ["china", -1.5, .35], ["apu", -2.1, -.4], ["positanga", -2.8, .3], ["ceo", -3.3, -.35]]: turma[x[0]].position = c + Vector3(x[1] + 3.3, 0, x[2])
func _apaga(s: bool) -> void:
	for l in find_children("*", "SpotLight3D", true, false): l.visible = not s
	for l in _piscam: l.l.visible = not s
	if _demo: _demo.visible = not s

func _process(dt: float) -> void:
	if not _foi and _rel > .4 and (Input.is_action_just_pressed("interagir") or Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_cancel")): _entrar()
	_rel += dt; _tc += dt; var u := smoothstep(0, 1, clampf(_tc / _dc, 0, 1)); cam.transform = _de.interpolate_with(_ate, lerpf(clampf(_tc / _dc, 0, 1), u, .5)); cam.fov = lerpf(_f0, _f1, u)
	var a := .004 + _mao * .006; cam.rotate_object_local(Vector3.RIGHT, (sin(_rel * 1.3) + sin(_rel * 2.9) * .4) * a); cam.rotate_object_local(Vector3.UP, (sin(_rel * .9 + 1) + sin(_rel * 2.3) * .4) * a)
	for k in _piscam:
		k.t -= dt
		if k.t < 0: k.on = not k.on if randf() < k.p else true; k.t = randf_range(.03, .12) if not k.on or randf() < .5 else randf_range(.4, 3)
		var v: float = 1.0 if k.on else .06; k.l.light_energy = k.e * v; k.m.emission_energy_multiplier = 2 * v
	for id in turma:
		var b: Boneco = turma[id]; var v: float = _anda[id]
		if v > 0: b.position += b.basis.z * v * dt; b.andar(dt, v, sin(_rel * .8 + b.semente) * .3)
		else: b.parado(_rel)
		if id == "positanga" and _joia > 0: b.r("braco_d", -1.25, .1, -.15); b.r("antebraco_d", -.5)
