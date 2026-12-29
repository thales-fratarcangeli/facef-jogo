extends CanvasLayer
## Interface: mira, munição, dicas, legenda e menu de pausa com opções.
var _dica: Label; var _mun: Label; var _leg: Label; var _mira: Control; var _fps: Label; var _painel: Control; var _primeiro: Control; var _tw: Tween; var pos: ShaderMaterial; var _esp: Label; var _x: Label; var _morte: ColorRect; var _barra_f: ProgressBar; var _nome_f: Label; var _tx := 0.0; var _vida: ProgressBar; var _vn: Label; var _kit: Label; var _tr: Label
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f := ColorRect.new(); f.set_anchors_preset(Control.PRESET_FULL_RECT); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; pos = ShaderMaterial.new(); pos.shader = load("res://shaders/pos.gdshader"); f.material = pos; add_child(f)
	_mira = Control.new(); _mira.set_anchors_preset(Control.PRESET_CENTER); add_child(_mira)
	for r in [Rect2(-1, -1, 2, 2), Rect2(-13, -.5, 7, 1), Rect2(6, -.5, 7, 1), Rect2(-.5, -13, 1, 7), Rect2(-.5, 6, 1, 7)]:
		var c := ColorRect.new(); c.position = r.position; c.size = r.size; c.color = Color(1, 1, 1, .6); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; _mira.add_child(c)
	_dica = _rot(Control.PRESET_CENTER_BOTTOM, 20, Vector2(0, -190)); _leg = _rot(Control.PRESET_CENTER_BOTTOM, 20, Vector2(0, -90)); _mun = _rot(Control.PRESET_BOTTOM_RIGHT, 30, Vector2(-300, -70)); _fps = _rot(Control.PRESET_TOP_LEFT, 13, Vector2(300, 12)); _fps.modulate.a = .5
	_mun.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tr = _rot(Control.PRESET_BOTTOM_RIGHT, 17, Vector2(-300, -34)); _tr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _tr.modulate.a = .7
	_esp = _rot(Control.PRESET_BOTTOM_LEFT, 20, Vector2(310, -66)); _esp.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_vida = ProgressBar.new(); _vida.show_percentage = false; add_child(_vida); _vida.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); _vida.offset_left = 30; _vida.offset_right = 290; _vida.offset_top = -92; _vida.offset_bottom = -78
	for z in [["background", Color(0, 0, 0, .65)], ["fill", Color(.75, .12, .08)]]: var e := StyleBoxFlat.new(); e.bg_color = z[1]; e.set_corner_radius_all(3); _vida.add_theme_stylebox_override(z[0], e)
	_vn = _rot(Control.PRESET_BOTTOM_LEFT, 17, Vector2(580, -98)); _vn.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; _kit = _rot(Control.PRESET_BOTTOM_LEFT, 18, Vector2(310, -126)); _kit.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_x = _rot(Control.PRESET_CENTER, 30, Vector2(0, -22)); _x.text = "×"; _x.modulate.a = 0
	_nome_f = _rot(Control.PRESET_CENTER_TOP, 22, Vector2(0, 24)); _nome_f.text = "F A C E F"; _nome_f.visible = false
	_barra_f = ProgressBar.new(); _barra_f.show_percentage = false; add_child(_barra_f); _barra_f.set_anchors_preset(Control.PRESET_CENTER_TOP); _barra_f.offset_left = -240; _barra_f.offset_right = 240; _barra_f.offset_top = 60; _barra_f.offset_bottom = 66; _barra_f.visible = false
	for z in [["background", Color(0, 0, 0, .6)], ["fill", Color(.62, .06, .03)]]: var e := StyleBoxFlat.new(); e.bg_color = z[1]; _barra_f.add_theme_stylebox_override(z[0], e)
	_morte = ColorRect.new(); _morte.set_anchors_preset(Control.PRESET_FULL_RECT); _morte.color = Color(.05, 0, 0, .78); _morte.visible = false; _morte.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_morte)
	var lm := Label.new(); lm.text = "O FACEF TE PEGOU"; lm.add_theme_font_size_override("font_size", 46); lm.set_anchors_preset(Control.PRESET_FULL_RECT); lm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; lm.modulate = Color(.85, .12, .08); _morte.add_child(lm)
	_menu()
func especial(id: String, t: float, resta := 2, reator := false) -> void:
	var d: Dictionary = Elenco.L[id]
	if reator: _esp.text = "%s   Reator Stark %s" % [d.nome, Jogo.tecla("especial")]; _esp.modulate.a = 1.0; return
	var n: String = {"protesto": "Protesto ×%d" % resta, "joia": "Lua ×%d" % resta, "satelite": "Satélite ×%d" % resta, "helicoptero": "Helicóptero ×%d" % resta, "livro": "Submundo ×%d" % resta, "colapso": "Black Monday ×%d" % resta}.get(d.especial, "")
	_esp.text = d.nome if n == "" else "%s   %s %s" % [d.nome, n, ("" if d.especial in Satelite.CENAS and resta <= 0 else Jogo.tecla("especial")) if t <= 0 else "%ds" % ceili(t)]; _esp.modulate.a = 1.0 if t <= 0 and (not d.especial in Satelite.CENAS or resta > 0) else .55
func saude(v: float, comida: String, n: int) -> void:
	_vida.value = lerpf(_vida.value, v, .2); _vn.text = "%d" % ceili(v); (_vida.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = Color(.75, .10, .06) if v < 35 else Color(.55, .62, .22).lerp(Color(.80, .42, .10), 1 - (v - 35) / 65)
	_kit.text = "%s ×%d  %s" % [comida, n, Jogo.tecla("curar")]; _kit.modulate.a = 1.0 if n > 0 else .4
var _ocultos := []
func cena(s: bool) -> void:
	## Durante a cutscene só o menu de pausa continua disponível.
	if s: _ocultos = get_children().filter(func(c): return c is CanvasItem and c.visible and c != _painel and c.material != pos)
	for c in _ocultos: c.visible = not s
func acertou(cabeca: bool) -> void: _tx = .22; _x.modulate = Color(1, .2, .1) if cabeca else Color.WHITE
func morreu(s: bool) -> void: _morte.visible = s
func chefe(v: float, s: bool) -> void: _barra_f.visible = s; _nome_f.visible = s; _barra_f.value = v * 100
func _rot(p: int, tam: int, d: Vector2) -> Label:
	var l := Label.new(); add_child(l); l.set_anchors_preset(p); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .9)); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.offset_left = d.x - 280; l.offset_right = d.x + 280; l.offset_top = d.y; l.offset_bottom = d.y + 40; return l
func dica(t: String) -> void: _dica.text = t
func municao(a: int, b: int, outra := "") -> void: _mun.text = "KATANA" if a < 0 else "%d / %d" % [a, b]; _tr.text = outra
func montaria(t: String) -> void: _mun.text = t; _tr.text = ""
func mira(a: float) -> void: _mira.modulate.a = a
func legenda(t: String, s := 4.0) -> void:
	_leg.text = t; _leg.modulate.a = 1
	if _tw: _tw.kill()
	_tw = create_tween(); _tw.tween_interval(s); _tw.tween_property(_leg, "modulate:a", 0.0, .8)
func _process(_d: float) -> void:
	_tx = maxf(0, _tx - _d); _x.modulate.a = _tx / .22
	_fps.text = "%d FPS" % Engine.get_frames_per_second()
	if Input.is_action_just_pressed("pausar"): pausar(not _painel.visible)
func _notification(q: int) -> void:
	if q == NOTIFICATION_APPLICATION_FOCUS_OUT and _painel and not Jogo.teste: pausar(true)
func pausar(s: bool) -> void:
	if s == _painel.visible: return
	if s: Jogo.parar_vibracao()
	get_tree().paused = s and not Rede.ativo; _painel.visible = s # em rede o jogo não para: só o seu corpo fica quieto
	if Rede.ativo and is_instance_valid(Rede.nivel) and not Rede.nivel.em_cena: var j = Rede.nivel.jogador; j.velocity = Vector3.ZERO; j.set_process(not s); j.set_physics_process(not s)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if s else Input.MOUSE_MODE_CAPTURED
	if s: _primeiro.grab_focus()
	else: Jogo.salvar()
func _menu() -> void:
	_painel = ColorRect.new(); _painel.color = Color(.01, .012, .014, .88); _painel.set_anchors_preset(Control.PRESET_FULL_RECT); _painel.visible = false; add_child(_painel)
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); _painel.add_child(cc)
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 520; v.add_theme_constant_override("separation", 10); cc.add_child(v)
	var t := Label.new(); t.text = "PAUSA"; t.add_theme_font_size_override("font_size", 34); v.add_child(t)
	_primeiro = _botao(v, "Continuar", func(): pausar(false))
	var q := OptionButton.new(); for n in Jogo.NOMES_Q: q.add_item(n)
	q.selected = Jogo.op.qualidade; q.item_selected.connect(func(i): Jogo.op.qualidade = i; Jogo.aplicar()); _linha(v, "Qualidade gráfica", q)
	var sd := OptionButton.new(); var ls := AudioServer.get_output_device_list(); sd.clip_text = true
	for n in ls: sd.add_item("Automática" if n == "Default" else n)
	sd.selected = maxi(0, ls.find(Jogo.op.saida)); sd.item_selected.connect(func(i): Jogo.op.saida = ls[i]; Jogo.escolher_saida(); Jogo.tocar("tiro", 0)); _linha(v, "Saída de som", sd)
	_barra(v, "Brilho", "brilho", .6, 1.8); _barra(v, "Volume", "volume", 0, 1); _barra(v, "Sensibilidade do mouse", "sens_mouse", .2, 3); _barra(v, "Sensibilidade do controle", "sens_controle", .2, 3)
	var mu := CheckButton.new(); mu.button_pressed = Jogo.op.mudo; mu.toggled.connect(func(x): if x != Jogo.op.mudo: Jogo.mudar_mudo(x)); Jogo.mudo_mudou.connect(func(): if is_instance_valid(mu): mu.set_pressed_no_signal(Jogo.op.mudo)); _linha(v, "Mudo", mu)
	_chave(v, "Enviar erros ao criador", "relatar"); _chave(v, "Terceira pessoa", "terceira"); _chave(v, "Desfoque de movimento", "desfoque"); _chave(v, "Inverter eixo Y", "inverter_y"); _chave(v, "Vibração", "vibracao"); _chave(v, "Tela cheia", "tela_cheia")
	_botao(v, "Trocar personagem", func(): Jogo.salvar(); Jogo.ir("selecao"))
	_botao(v, "Sair do jogo", func(): Jogo.salvar(); get_tree().quit())
func _botao(v: Control, t: String, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size.y = 40; b.pressed.connect(f); v.add_child(b); return b
func _linha(v: Control, t: String, c: Control) -> void:
	var h := HBoxContainer.new(); var l := Label.new(); l.text = t; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l); c.custom_minimum_size.x = 220; h.add_child(c); v.add_child(h)
func _barra(v: Control, t: String, k: String, a: float, b: float) -> void:
	var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = .05; s.value = Jogo.op[k]; s.value_changed.connect(func(x): Jogo.op[k] = x; Jogo.aplicar()); _linha(v, t, s)
func _chave(v: Control, t: String, k: String) -> void:
	var s := CheckButton.new(); s.button_pressed = Jogo.op[k]; s.toggled.connect(func(x): Jogo.op[k] = x; Jogo.aplicar()); _linha(v, t, s)
	s.visibility_changed.connect(func(): s.set_pressed_no_signal(Jogo.op[k])) # pode ter mudado pelo atalho
