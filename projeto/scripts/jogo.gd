extends Node
## Autoload: controles, opções, áudio e troca de cenas.
signal dispositivo_mudou
const CFG := "user://opcoes.cfg"
const NOMES_Q := ["Baixo", "Médio", "Alto", "Ultra"]
var controle := false
var op := {"sens_mouse": 1.0, "sens_controle": 1.0, "volume": 0.6, "qualidade": 1, "tela_cheia": true, "inverter_y": false, "vibracao": true, "desfoque": true, "brilho": 1.0, "saida": "Default", "mudo": false, "relatar": true, "terceira": false, "leve": false}
var teste := false
var personagem := "talao"
var _sons := {}; var _av: Label
signal mudo_mudou

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	teste = "--teste" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--personagem="): personagem = a.get_slice("=", 1)
	var c := ConfigFile.new()
	if not teste and c.load(CFG) == OK:
		for k in op: op[k] = c.get_value("opcoes", k, op[k])
	if not teste and not op.leve: # uma vez só: vídeo integrado começa no Baixo; depois vale o que a pessoa escolher
		op.leve = true
		if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU: op.qualidade = 0
		salvar()
	for a in OS.get_cmdline_user_args():
		if a == "--terceira": op.terceira = true
		if a.begins_with("--qualidade="): op.qualidade = clampi(int(a.get_slice("=", 1)), 0, 3)
	var li := AudioEffectHardLimiter.new(); li.pre_gain_db = 2.0; li.ceiling_db = -.5; AudioServer.add_bus_effect(0, li)
	var cl := CanvasLayer.new(); cl.layer = 90; add_child(cl); _av = Label.new(); _av.set_anchors_preset(Control.PRESET_TOP_RIGHT); _av.offset_left = -330; _av.offset_right = -16; _av.offset_top = 10; _av.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _av.modulate = Color(1, .75, .6, .75); cl.add_child(_av)
	_teclas(); get_tree().node_added.connect(_entrou)
	aplicar(); escolher_saida(); Input.joy_connection_changed.connect(func(_d, _c): get_tree().create_timer(1.5).timeout.connect(escolher_saida))

func _de_controle(n: String) -> bool:
	for x in ["dualshock", "dualsense", "wireless controller", "wireless_controller", "sony"]: if x in n.to_lower(): return true
	return false
func escolher_saida() -> void:
	## O controle de PlayStation tem saída de fone e o sistema às vezes manda o som para lá.
	var l := AudioServer.get_output_device_list(); var s: String = op.saida
	if s not in l: s = "Default"
	if s == "Default" and OS.get_name() == "Linux":
		var o := []; OS.execute("wpctl", ["inspect", "@DEFAULT_AUDIO_SINK@"], o)
		if o.size() > 0 and _de_controle(o[0]):
			for n in l: if n != "Default" and not _de_controle(n) and not "monitor" in n.to_lower() and not "hdmi" in n.to_lower(): s = n; break
	if AudioServer.output_device != s: AudioServer.output_device = s

func _teclas() -> void:
	var t := {
		"frente": [KEY_W, KEY_UP, "e1-"], "tras": [KEY_S, KEY_DOWN, "e1+"], "esq": [KEY_A, KEY_LEFT, "e0-"], "dir": [KEY_D, KEY_RIGHT, "e0+"],
		"olhar_cima": ["e3-"], "olhar_baixo": ["e3+"], "olhar_esq": ["e2-"], "olhar_dir": ["e2+"],
		"atirar": ["m1", "e5+"], "mirar": ["m2", "e4+"], "correr": [KEY_SHIFT, "b7"], "agachar": [KEY_CTRL, KEY_C, "b1"],
		"interagir": [KEY_E, "b0"], "pular": [KEY_SPACE, "b8"], "recarregar": [KEY_R, "b2"], "curar": [KEY_H, "b3"], "especial": [KEY_Q, "b9"], "lanterna": [KEY_F, "b10", "b12"], "pausar": [KEY_ESCAPE, "b6"], "mudo": [KEY_M, "b4"], "trocar": [KEY_X, "m4", "m5", "b11"], "granada": [KEY_G, "b14"], "visao": [KEY_V, "b13"]}
	for nome in t:
		InputMap.add_action(nome, 0.18 if nome.begins_with("olhar") or nome in ["frente", "tras", "esq", "dir"] else 0.4)
		for x in t[nome]:
			if teste and x is String and x[0] in ["b", "e"]: continue # teste não reage ao controle de quem está jogando
			var e: InputEvent
			if x is int: e = InputEventKey.new(); e.physical_keycode = x
			elif x[0] == "m": e = InputEventMouseButton.new(); e.button_index = int(x.substr(1))
			elif x[0] == "b": e = InputEventJoypadButton.new(); e.button_index = int(x.substr(1))
			else: e = InputEventJoypadMotion.new(); e.axis = int(x[1]); e.axis_value = 1.0 if x[2] == "+" else -1.0
			e.device = -1
			InputMap.action_add_event(nome, e)

func mudar_mudo(s: bool) -> void: op.mudo = s; aplicar(); salvar(); mudo_mudou.emit()
func _input(e: InputEvent) -> void:
	if e.is_action_pressed("mudo") and not e.is_echo(): mudar_mudo(not op.mudo)
	if teste and e.is_action_pressed("atirar"): print("  evento de tiro: ", e.as_text(), " dispositivo=", e.device)
	var n := controle
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > .4): n = true
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 3): n = false
	if n != controle: controle = n; dispositivo_mudou.emit()

func playstation() -> bool:
	for i in Input.get_connected_joypads():
		var n := Input.get_joy_name(i).to_lower()
		for x in ["sony", "ps3", "ps4", "ps5", "playstation", "dualshock", "dualsense"]: if x in n: return true
	return false
func tecla(a: String) -> String:
	if controle and playstation(): return {"interagir": "(X)", "recarregar": "(Quadrado)", "curar": "(Triângulo)", "especial": "(L1)", "lanterna": "(R1)", "correr": "(L3)", "pular": "(X)", "agachar": "(Círculo)", "mirar": "(L2)", "atirar": "(R2)", "pausar": "(Options)", "mudo": "(Share)", "granada": "(Seta ►)", "trocar": "(Seta ▲)", "visao": "(Seta ◄)"}.get(a, "")
	if controle: return {"interagir": "(A)", "recarregar": "(X)", "curar": "(Y)", "especial": "(LB)", "lanterna": "(RB)", "correr": "(L3)", "pular": "(A)", "agachar": "(B)", "mirar": "(LT)", "atirar": "(RT)", "pausar": "(Start)", "mudo": "(Back)", "granada": "(Seta ►)", "trocar": "(Seta ▲)", "visao": "(Seta ◄)"}.get(a, "")
	return {"interagir": "[E]", "recarregar": "[R]", "curar": "[H]", "especial": "[Q]", "lanterna": "[F]", "correr": "[Shift]", "pular": "[Espaço]", "agachar": "[Ctrl]", "mirar": "[Botão direito]", "atirar": "[Botão esquerdo]", "pausar": "[Esc]", "mudo": "[M]", "granada": "[G]", "trocar": "[X]", "visao": "[V]"}.get(a, "")

func aplicar() -> void:
	var integrada := RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(op.volume, .0001)))
	AudioServer.set_bus_mute(0, op.mudo); _av.text = "SOM DESLIGADO  %s" % tecla("mudo") if op.mudo else ""
	if not teste: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if op.tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED)
	var v := get_viewport(); var q: int = op.qualidade
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q < 2 or (q == 2 and integrada) else Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = [.6, .77, .85 if integrada else 1.0, 1.0][q]
	v.positional_shadow_atlas_size = [1024, 2048, 4096, 8192][q]
	v.use_taa = q == 3
	RenderingServer.positional_soft_shadow_filter_set_quality([1, 3, 4, 5][q]); RenderingServer.directional_soft_shadow_filter_set_quality([1, 3, 4, 5][q])
	RenderingServer.environment_set_volumetric_fog_volume_size([40, 56, 64, 96][q], [40, 48, 64, 96][q])
	_borrar(v)
	for l in get_tree().root.find_children("*", "Light3D", true, false): _suave(l)
	if v.world_3d and v.world_3d.environment: ambiente(v.world_3d.environment)

var desfoque: Desfoque
func _borrar(v: Viewport) -> void:
	## O desfoque vale para qualquer câmera do jogo, inclusive as das cutscenes.
	if not RenderingServer.get_rendering_device() or not v.world_3d: return
	var liga: bool = op.desfoque
	if liga and not desfoque: desfoque = Desfoque.new()
	if desfoque: desfoque.enabled = liga; desfoque.amostras = [5, 8, 10, 14][op.qualidade]
	for w in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		if liga and not w.compositor: var c := Compositor.new(); c.compositor_effects = [desfoque]; w.compositor = c
		elif not liga: w.compositor = null
func _entrou(n: Node) -> void:
	if n is Light3D: _suave.call_deferred(n)
	elif n is WorldEnvironment: (func(): if is_instance_valid(n) and n.is_inside_tree(): _borrar(get_viewport())).call_deferred()
func _suave(l) -> void:
	## Borda macia nas sombras; mais larga nas qualidades altas, que têm mais amostras.
	if not is_instance_valid(l) or not l is Light3D or not l.shadow_enabled: return
	var alta: bool = op.qualidade >= 2; l.shadow_blur = 2.4 if alta else 1.7
	# light_size e light_angular_distance ficam em 0: com eles o brilho especular estoura no vídeo Intel e aparecem pontos coloridos
func ambiente(e: Environment, inicio := false) -> void:
	var q: int = op.qualidade
	e.ssao_enabled = true; RenderingServer.environment_set_ssao_quality([0, 1, 2, 3][q], q < 3, .5, 2, 50, 300); e.ssao_radius = .7; e.ssao_intensity = 2.2
	e.volumetric_fog_enabled = true; e.adjustment_brightness = op.brilho
	e.ssr_enabled = q >= 3 or (q == 2 and not (is_instance_valid(Rede.nivel) and Rede.nivel.onibus)); e.ssil_enabled = q >= 3; e.sdfgi_enabled = q >= 3
	if not inicio: return # mexer no som ou nas opções não pode trazer de volta a névoa da faculdade
	e.volumetric_fog_density = .022; e.volumetric_fog_albedo = Color(.75, .8, .85); e.volumetric_fog_length = 26.0
	e.volumetric_fog_ambient_inject = 0.0
	e.fog_enabled = true; e.fog_light_color = Color(.012, .014, .016); e.fog_density = .035
	e.adjustment_enabled = true; e.adjustment_contrast = 1.06; e.adjustment_saturation = .88

func salvar() -> void:
	if teste: return
	var c := ConfigFile.new()
	for k in op: c.set_value("opcoes", k, op[k])
	c.save(CFG)

func som(n: String) -> AudioStream:
	if not _sons.has(n): _sons[n] = load("res://assets/sons/%s.wav" % n)
	return _sons[n]

func laco(n: String) -> AudioStream:
	var s: AudioStreamWAV = som(n).duplicate()
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
	return s

func tocar(n: String, db := 0.0, tom := 1.0) -> void:
	var p := AudioStreamPlayer.new(); p.stream = som(n); p.volume_db = db; p.pitch_scale = tom
	add_child(p); p.finished.connect(p.queue_free); p.play()

func tocar3d(n: String, onde: Vector3, db := 0.0, tom := 1.0, alcance := 30.0) -> void:
	var cena := get_tree().current_scene
	if not cena: return
	var p := AudioStreamPlayer3D.new(); p.stream = som(n); p.volume_db = db; p.pitch_scale = tom; p.max_distance = alcance; p.unit_size = 5.0
	p.attenuation_filter_cutoff_hz = 4500.0
	cena.add_child(p); p.global_position = onde; p.finished.connect(p.queue_free); p.play()

func vibrar(fraco: float, forte: float, s: float) -> void:
	if op.vibracao and controle and not teste: # os testes não mexem no controle de quem está jogando
		for d in Input.get_connected_joypads(): Input.start_joy_vibration(d, fraco, forte, s)
func parar_vibracao() -> void:
	if not teste: for d in Input.get_connected_joypads(): Input.stop_joy_vibration(d)
func _exit_tree() -> void: parar_vibracao()

func ir(cena: String) -> void:
	Relator.carregando = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://cenas/%s.tscn" % cena)
