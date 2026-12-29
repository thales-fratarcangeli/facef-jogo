extends "res://scripts/ambiente.gd"
# Palco leve para fotografar uma cutscene sem montar a faculdade: --teste --cena=colapso|joia|livro --saida=/pasta [--de=s] [--passo=s]
func altura(_p: Vector3) -> float: return 0.0
func _process(_dt: float) -> void: pass
func _physics_process(_dt: float) -> void: pass
func _ready() -> void:
	var ar := {"cena": "colapso", "saida": "", "passo": ".5", "de": "0"}; for a in OS.get_cmdline_user_args(): if "=" in a: ar[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	seed(7); _px = _eixo(34); _pz = _eixo(46); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.55, .65, .75); e.ambient_light_energy = .10
	e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.15; e.glow_enabled = true; e.glow_intensity = .5; e.glow_bloom = .04; amb = e; we.environment = e; add_child(we); Jogo.personagem = {"colapso": "ceo", "joia": "positanga", "livro": "china"}[ar.cena]
	var ch := StaticBody3D.new(); var fo := CollisionShape3D.new(); var cx := BoxShape3D.new(); cx.size = Vector3(60, 1, 60); fo.shape = cx; fo.position.y = -.5; ch.add_child(fo); add_child(ch)
	hud = load("res://scripts/hud.gd").new(); add_child(hud); jogador = Jogador.new(); jogador.nivel = self; jogador.hud = hud; jogador.position = Vector3(3, .05, 0); add_child(jogador)
	var f := Criatura.new(); f.nivel = self; f.jogador = jogador; f.position = Vector3(0, .05, 0); add_child(f); facef = f; f.set_physics_process(false); destruida = true
	await get_tree().physics_frame; await get_tree().physics_frame
	disparar_cena(ar.cena, 1); var t := 0.0; var prox := float(ar.de); var k := 0
	while em_cena:
		await get_tree().process_frame; t += get_process_delta_time()
		if t >= prox: prox += float(ar.passo); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%03d_%05.1f.png" % [ar.saida, k, t]); k += 1
	print("FIM em %.1f s" % t); get_tree().quit()
