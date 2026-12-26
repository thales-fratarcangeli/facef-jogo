extends Node3D
## Tela de escolha dos seis personagens. Setas/analógico escolhem, Enter/(A) confirma.
var _ids := Elenco.L.keys(); var _i := 0; var _c := []; var _luz := []; var _cam: Camera3D; var _nome: Label; var _txt: Label; var _aj: Label; var _espera := 0.0; var _indo := false; var _t := 0.0; var _preto: ColorRect; var _painel: Control; var _st: Label; var _bts := []; var _tn := 0.0
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _i = maxi(0, _ids.find(Jogo.personagem))
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.4, .5, .7); e.ambient_light_energy = .45; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.3; e.glow_enabled = true; Jogo.ambiente(e, true); we.environment = e; add_child(we)
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/superficie.gdshader")
	for x in [["t_cor", "diff"], ["t_nor", "nor"], ["t_arm", "arm"]]: m.set_shader_parameter(x[0], load("res://assets/texturas/worn_tile_floor_%s.jpg" % x[1]))
	m.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); m.set_shader_parameter("umidade", .9)
	var ch := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(16, 16); ch.mesh = pl; m.set_shader_parameter("tom", Color(.6, .62, .65)); ch.material_override = m; add_child(ch)
	for k in _ids.size():
		var b := Elenco.corpo(_ids[k]); b.position = Vector3((k - 2.5) * 1.05, 0, -absf(k - 2.5) * .16); b.rotation.y = -(k - 2.5) * .08; add_child(b); _c.append(b)
		var l := SpotLight3D.new(); l.position = b.position + Vector3(.5, 2.5, 2.9); add_child(l); l.look_at(b.position + Vector3.UP * 1.05); l.spot_angle = 21; l.spot_range = 6; l.light_energy = 0; l.light_color = Color(1, .93, .82); l.shadow_enabled = Jogo.op.qualidade > 0; _luz.append(l)
	var r := OmniLight3D.new(); r.position = Vector3(0, 1.4, -2.6); r.light_color = Color(1, .18, .06); r.light_energy = 1.3; r.omni_range = 7; add_child(r)
	_cam = Camera3D.new(); _cam.position = Vector3(0, .98, 4.6); _cam.fov = 42; add_child(_cam)
	var ui := CanvasLayer.new(); add_child(ui); var ti := _rot(ui, 26, Control.PRESET_CENTER_TOP, 26); ti.text = "QUEM VAI ENTRAR NA FACULDADE?"; ti.modulate = Color(.85, .82, .76)
	_nome = _rot(ui, 52, Control.PRESET_CENTER_BOTTOM, -178); _txt = _rot(ui, 20, Control.PRESET_CENTER_BOTTOM, -108); _aj = _rot(ui, 16, Control.PRESET_CENTER_BOTTOM, -40); _aj.modulate.a = .6
	_preto = ColorRect.new(); _preto.color = Color.BLACK; _preto.set_anchors_preset(Control.PRESET_FULL_RECT); _preto.modulate.a = 0; _preto.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(_preto)
	for x in [["musica", -6], ["vento", -10]]: var a := AudioStreamPlayer.new(); a.stream = Jogo.laco(x[0]); a.volume_db = x[1]; add_child(a); a.play()
	Relator.carregando = false; _mudar(0); _menu(ui); Rede.falhou.connect(_deu_ruim); Rede.conectou.connect(_ir)
	if Rede.aviso != "": _abrir(true); _st.text = Rede.aviso; Rede.aviso = ""
	Rede.checar_versao()
	if Jogo.teste and "--direto" in OS.get_cmdline_user_args(): get_tree().create_timer(1.0).timeout.connect(_ir)
func _rot(ui: Node, tam: int, p: int, y: float) -> Label:
	var l := Label.new(); ui.add_child(l); l.set_anchors_preset(p); l.offset_left = -500; l.offset_right = 500; l.offset_top = y; l.offset_bottom = y + tam * 1.4; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_shadow_color", Color.BLACK); return l
func _mudar(d: int) -> void:
	_i = posmod(_i + d, _ids.size()); var p: Dictionary = Elenco.L[_ids[_i]]; _nome.text = p.nome; _txt.text = "%s   •   Arma: %s   •   Cura: %s\n%s" % [p.roupa, "escopeta calibre 12 e granadas" if p.arma == "doze" else "pistola e granadas", p.comida.to_lower(), p.texto]
	if d: Jogo.tocar("lanterna", -4)
func _process(dt: float) -> void:
	_t += dt; _espera -= dt; _aj.text = "◄ ►  escolher      (A)  entrar" if Jogo.controle else "◄ ►  escolher      [Enter]  entrar      [Esc]  sair"
	for k in _c.size():
		_c[k].parado(_t); _luz[k].light_energy = lerpf(_luz[k].light_energy, 17.0 if k == _i else 3.2, 1 - exp(-dt * 7)); _c[k].position.z = lerpf(_c[k].position.z, .55 if k == _i else -absf(k - 2.5) * .16, 1 - exp(-dt * 6))
	_cam.position.x = lerpf(_cam.position.x, _c[_i].position.x * .22, 1 - exp(-dt * 3))
	if _indo: return
	var x := Input.get_axis("esq", "dir")
	if absf(x) < .3: _espera = 0
	elif _espera <= 0: _espera = .28; _mudar(int(signf(x)))
func _unhandled_input(e: InputEvent) -> void:
	if _indo: return
	if e.is_action_pressed("ui_accept") or e.is_action_pressed("interagir"): _entrar()
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE: get_tree().quit()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var m := -1; var d := 90.0
		for k in _c.size(): var q := absf(_cam.unproject_position(_c[k].position + Vector3.UP).x - e.position.x); if q < d: d = q; m = k
		if m == _i: _entrar()
		elif m >= 0: _mudar(m - _i)
func _entrar() -> void: _abrir(true)
func _menu(ui: Node) -> void:
	_painel = ColorRect.new(); _painel.color = Color(.01, .012, .014, .86); _painel.set_anchors_preset(Control.PRESET_FULL_RECT); _painel.visible = false; ui.add_child(_painel)
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); _painel.add_child(cc); var v := VBoxContainer.new(); v.custom_minimum_size.x = 480; v.add_theme_constant_override("separation", 12); cc.add_child(v)
	for x in [["Jogar sozinho", _ir], ["Criar sala", _criar], ["Entrar na sala do amigo", _juntar], ["Voltar", func(): Rede.sair(); _abrir(false)]]:
		var b := Button.new(); b.text = x[0]; b.custom_minimum_size.y = 52; b.add_theme_font_size_override("font_size", 22); b.pressed.connect(x[1]); v.add_child(b); _bts.append(b)
	_st = Label.new(); _st.custom_minimum_size = Vector2(480, 70); _st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(_st)
	var bm := Button.new(); bm.focus_mode = Control.FOCUS_NONE; bm.position = Vector2(18, 16); bm.custom_minimum_size = Vector2(190, 40); bm.pressed.connect(func(): Jogo.mudar_mudo(not Jogo.op.mudo)); ui.add_child(bm)
	var bc := Button.new(); bc.focus_mode = Control.FOCUS_NONE; bc.position = Vector2(18, 62); bc.custom_minimum_size = Vector2(190, 34); bc.text = "CRÉDITOS"; ui.add_child(bc)
	var qc := PanelContainer.new(); qc.visible = false; qc.set_anchors_preset(Control.PRESET_FULL_RECT); qc.offset_left = 220; qc.offset_right = -220; qc.offset_top = 60; qc.offset_bottom = -60; ui.add_child(qc); var rc := ScrollContainer.new(); qc.add_child(rc); var tc := Label.new(); tc.text = FileAccess.get_file_as_string("res://assets/creditos.txt"); tc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tc.add_theme_font_size_override("font_size", 16); rc.add_child(tc); bc.pressed.connect(func(): qc.visible = not qc.visible)
	var tx := func(): if is_instance_valid(bm): bm.text = "Som: %s  %s" % ["desligado" if Jogo.op.mudo else "ligado", Jogo.tecla("mudo")]
	tx.call(); Jogo.mudo_mudou.connect(tx)
	var av := _rot(ui, 13, Control.PRESET_BOTTOM_LEFT, -32); av.offset_left = 16; av.offset_right = 700; av.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; av.text = "Se der erro, o jogo avisa o criador. Dá para desligar no menu de pausa."; av.modulate.a = .4
	var ve := _rot(ui, 14, Control.PRESET_BOTTOM_RIGHT, -34); ve.offset_left = -300; ve.offset_right = -16; ve.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; ve.text = "versão " + Rede.versao; ve.modulate.a = .5
func _abrir(s: bool) -> void:
	_painel.visible = s; _indo = s; _st.text = ""; _travar(false)
	if s: _bts[0].grab_focus.call_deferred()
func _travar(s: bool) -> void: for i in 3: _bts[i].disabled = s
func _criar() -> void:
	if not Rede.criar_sala(): _st.text = Rede.aviso; Rede.aviso = ""; return
	_ir()
func _juntar() -> void:
	_travar(true); _bts[3].grab_focus(); _st.text = "Procurando a sala..."; var base: String = await Endereco.achar(self)
	if not _painel.visible: return
	if base == "": _deu_ruim("O servidor do host está desligado."); return
	_st.text = "Entrando..."; Rede.entrar(base.replace("https://", "wss://").replace("http://", "ws://") + "/jogo")
func _deu_ruim(t: String) -> void: Rede.aviso = ""; _travar(false); _st.text = t; _bts[2].grab_focus()
func _ir() -> void:
	if _tn > 0: return
	_tn = 1; _travar(true); _painel.visible = false; _indo = true; Jogo.personagem = _ids[_i]; Jogo.tocar("tiro", 2); var t := create_tween(); t.tween_property(_preto, "modulate:a", 1.0, .9); t.tween_callback(func(): Jogo.ir("ambiente" if Jogo.teste and not "--abertura" in OS.get_cmdline_user_args() else "cutscene"))
