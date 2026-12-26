class_name Katana extends Satelite
## Quem aguenta 15 s no teto do ônibus saca uma katana, pula no gigante e esfaqueia o olho dele. Todos assistem.
const FORCA := .30 # parte da vida que resta; sozinho nunca mata
const AGARRA := Vector3(.20, -1.42, -.82); const TETO := Vector3(0, 3.31, -2.45)
var quem := 1; var _b: Boneco; var _kat: Node3D; var _bainha: Node3D; var _modo := "saque"; var _s := 0.0; var _g := 0.0; var _u := 0.0; var _de_p := Vector3.ZERO; var _ate_p := Vector3.ZERO; var _arco := 2.6; var _solto := 0.0; var _luzk: OmniLight3D; var _nome := ""; var _ang := 0.0
func _palco() -> void:
	var id: String = Jogo.personagem; if quem != nivel.onibus.eu() and Rede.remotos.has(quem) and is_instance_valid(Rede.remotos[quem]): id = Rede.remotos[quem].id
	_nome = Elenco.L[id].nome; nivel.onibus.mudar_teto(0, 60.0)
	_b = Elenco.corpo(id); add_child(_b); if nivel.reator_usado and nivel.reator_dono == quem: _b.armadura()
	_b.global_position = Onibus.B + TETO
	var m := BoneAttachment3D.new(); m.bone_name = "antebraco_d"; _b.esq.add_child(m); _kat = Node3D.new(); _kat.position = Vector3(0, -.29, .04); m.add_child(_kat); _kat.visible = false
	var aco := _m(Color(.88, .90, .94), .10, 1.0); aco.emission_enabled = true; aco.emission = Color(.45, .55, .75); aco.emission_energy_multiplier = .35; var preto := _m(Color(.03, .02, .02), .6); var ouro := _m(Color(.75, .52, .18), .3, 1.0)
	_cil(_kat, .016, .016, .27, Vector3(0, .02, 0), preto); for k in 5: _bloco(_kat, Vector3(.036, .012, .036), Vector3(0, -.08 + k * .05, 0), _m(Color(.35, .02, .02), .7), Vector3(0, .78, 0)); _cil(_kat, .045, .045, .010, Vector3(0, -.125, 0), ouro)
	for k in 10: _bloco(_kat, Vector3(.006, .096, .034 - k * .0012), Vector3(0, -.175 - k * .09, .0009 * k * k), aco, Vector3(-.020 * k, 0, 0)) # lâmina levemente curva
	var p := BoneAttachment3D.new(); p.bone_name = "peito"; _b.esq.add_child(p); _bainha = Node3D.new(); _bainha.position = Vector3(0, .05, -.19); _bainha.rotation.z = -.65; p.add_child(_bainha); _bloco(_bainha, Vector3(.030, 1.0, .045), Vector3.ZERO, _m(Color(.10, .01, .01), .25, .3)); _cil(_bainha, .022, .022, .05, Vector3(0, .5, 0), ouro)
	_luzk = OmniLight3D.new(); _luzk.light_color = Color(.75, .85, 1); _luzk.light_energy = 8.0; _luzk.omni_range = 10; add_child(_luzk)
	if Rede.remotos.has(quem) and is_instance_valid(Rede.remotos[quem]): Rede.remotos[quem].visible = false
func _orbita() -> void: pass
func _olho() -> Vector3: var f = nivel.facef; return f.olho_furado() if is_instance_valid(f) else Onibus.B + Vector3(0, 9, 10)
func _poses(dt: float) -> void:
	var f = nivel.facef
	if is_instance_valid(f) and f.estado != f.E.MORTO: f._tempo += dt; f._animar(dt, .0 if _modo == "olho" else 2.2); f._luz.light_energy = 1.6; f._mat.set_shader_parameter("furia", .08)
	_g = move_toward(_g, 0, dt * 3.2); _b.parado(_t); var s := smoothstep(0, 1, _s); var e := _olho()
	match _modo:
		"saque": # mão no cabo, nas costas; depois a lâmina desce para o lado
			var ergue := smoothstep(0, .45, _s); var desce := smoothstep(.5, 1, _s); _kat.visible = _s > .5
			_b.r("braco_d", -2.85 * ergue + 2.2 * desce, 0, -.25 * ergue - .35 * desce); _b.r("antebraco_d", -.22 - 1.5 * ergue + 1.3 * desce); _b.r("coluna", .05, .25 * ergue - .5 * desce); _b.r("cabeca", -.18); _b.r("coxa_e", -.35 * desce, 0, .12); _b.r("canela_e", .45 * desce); _b.r("coxa_d", .28 * desce, 0, -.12); _b.r("canela_d", .15 * desce)
		"salto", "volta":
			var p := _de_p.lerp(_ate_p, _u); p.y += sin(_u * PI) * _arco; _b.global_position = p
			if _modo == "salto":
				_b.r("coluna", -.35 + .3 * _u); _b.r("braco_d", -2.75, .1, .12); _b.r("antebraco_d", -.55); _b.r("braco_e", -2.65, -.2, -.25); _b.r("antebraco_e", -.75); _b.r("coxa_e", -1.15); _b.r("canela_e", 1.5); _b.r("coxa_d", .45); _b.r("canela_d", .9); _b.r("cabeca", -.25)
			else:
				_b.rotation.x = -TAU * smoothstep(.05, .85, _u); var enc := sin(_u * PI); _b.r("coxa_e", -1.5 * enc - .3); _b.r("coxa_d", -1.5 * enc); _b.r("canela_e", 1.7 * enc + .3); _b.r("canela_d", 1.7 * enc); _b.r("braco_e", -.6 * enc, 0, .5); _b.r("braco_d", -.5 * enc, 0, -.6); _b.r("coluna", .35 * enc)
		"olho": # agarrado no rosto: a esquerda segura, a direita crava
			_b.global_position = e + AGARRA + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * .035 * _g; var c := smoothstep(0, 1, _solto)
			_b.r("coluna", .10 + .22 * c, .30 - .45 * c); _b.r("braco_d", lerpf(-3.35, -1.55, c), .1, .05); _b.r("antebraco_d", lerpf(-1.05, -.08, c)); _b.r("braco_e", -2.05, 0, .55); _b.r("antebraco_e", -.55); _b.r("cabeca", -.18); _b.r("coxa_e", -1.25, 0, .35); _b.r("canela_e", 1.35); _b.r("coxa_d", -.75, 0, -.25); _b.r("canela_d", 1.25); _kat.rotation.y = _ang
	_kat.rotation.x = -.45 if _modo in ["saque", "salto", "volta"] else 0.0; _luzk.global_position = _b.global_position + Vector3(1.6, 2.4, -1.6)
func _pular(de: Vector3, ate: Vector3, s: float, arco: float) -> void: _de_p = de; _ate_p = ate; _arco = arco; _u = 0; create_tween().tween_property(self, "_u", 1.0, s)
func _sangue(n: int, forca := 1.0) -> void:
	var e := _olho(); for k in n: nivel.sangrar(e, Vector3(randf_range(-.6, .6), randf_range(-.5, .3), 1).normalized())
	var f := CPUParticles3D.new(); var q := SphereMesh.new(); q.radius = .016; q.height = .075; q.radial_segments = 6; q.rings = 3; q.material = _m(Color(.32, .004, .004), .12); f.mesh = q; f.one_shot = true; f.explosiveness = .85; f.particle_flag_align_y = true; f.amount = int(320 * forca); f.lifetime = 1.5; f.direction = Vector3(0, .35, -1); f.spread = 38; f.initial_velocity_min = 2.5; f.initial_velocity_max = 8.5 * forca; f.gravity = Vector3(0, -9, 0); f.scale_amount_min = .4; f.scale_amount_max = 1.7; add_child(f); f.global_position = e; f.emitting = true
func _cravar(forca: float) -> void:
	create_tween().tween_property(self, "_solto", 1.0, .10).set_ease(Tween.EASE_IN); await _esp(.10); _g = 1.0; _treme = .9 * forca; _sangue(3, forca); _som("carne", 9, .55); _som("ferrolho", 2, 2.1); _branco.color = Color(.75, .02, .01); _branco.modulate.a = .42 * forca; create_tween().tween_property(_branco, "modulate:a", 0.0, .28)
func _cena() -> void:
	var f = nivel.facef; var b: Vector3 = Onibus.B; var teto := b + TETO
	if not is_instance_valid(f): _fim(); return
	f._laser.apagar(); f._mudar(f.E.CACAR); f.rotation.y = PI; var z0: float = f.global_position.z; create_tween().tween_property(f, "global_position", Vector3(b.x, 0, b.z + 9.5), 1.9).set_trans(Tween.TRANS_SINE)
	# 1. Saca a katana no teto
	_cam.fov = 46; _plano(teto, Vector3(1.0, .55, 2.5), Vector3(0, 1.15, 0), Vector3(.55, .75, 1.95), Vector3(0, 1.30, 0), 2.3); _som("vento", -4, 1.2); create_tween().tween_property(self, "_s", 1.0, 1.25).set_delay(.35); await _esp(.75); _som("ferrolho", 6, 2.3); _som("raio", -14, 2.6); await _voz("k_" + nivel.id_de(quem), 1.45)
	# 2. Corre e pula
	_modo = "salto"; var e := _olho(); _pular(teto + Vector3(0, 0, .4), e + AGARRA, 1.05, 1.7); _som("arremesso", 6, .7); _som("grito", 2, .55); _cam.fov = 58; _plano(b, Vector3(5.4, 4.0, -1.5), Vector3(0, 5.2, 3.0), Vector3(5.2, 7.4, 2.0), e - b + Vector3(0, -1.0, -.8), 1.05); await _esp(1.05)
	# 3. Crava no olho, várias vezes
	_modo = "olho"; _solto = 0; _cam.fov = 50; _plano(_olho(), Vector3(-3.0, -.2, -2.4), Vector3(0, -.35, -.5), Vector3(-2.4, .0, -1.9), Vector3(0, -.2, -.4), 2.6); await _cravar(.8); f.falar("grito", 10, .5); await _esp(.38)
	for k in 2: create_tween().tween_property(self, "_solto", 0.0, .20); await _esp(.24); await _cravar(.8 + .1 * k); await _esp(.20)
	_plano(_olho(), Vector3(2.3, -.5, -2.2), Vector3(0, -.15, -.35), Vector3(1.7, -.3, -1.6), Vector3(0, -.05, -.25), 1.5); create_tween().tween_property(self, "_solto", 0.0, .34); await _esp(.42); await _cravar(1.2); f.falar("morte", 12, .5); create_tween().tween_property(self, "_ang", PI * .9, .55).set_delay(.25); await _esp(.40); _sangue(5, 1.5); _som("carne", 10, .4); _g = 1.0
	if not f.fantoche: f.dano_puro(f.vida * FORCA)
	f.furar_olho(); await _esp(.75)
	# 4. Mortal para trás e pousa no ônibus
	var de := _b.global_position; _modo = "volta"; _pular(de, teto, 1.15, 1.8); create_tween().tween_property(f, "global_position:z", maxf(z0, b.z + 16.0), 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); f.falar("rugido", 10, .5); _som("arremesso", 4, .9); _cam.fov = 56; _plano(b, Vector3(4.6, 5.6, -8.0), Vector3(0, 6.2, 5), Vector3(3.4, 4.6, -7.2), Vector3(0, 5.0, 4), 1.5); await _esp(1.15)
	_b.rotation.x = 0; _modo = "saque"; _s = 1.0; _treme = .5; _som("explosao", -8, 1.3); await _esp(.95); _fim()
func _fim() -> void:
	if Rede.remotos.has(quem) and is_instance_valid(Rede.remotos[quem]): Rede.remotos[quem].visible = true
	var f = nivel.facef; if is_instance_valid(f): f._z = f.global_position.z - Onibus.B.z; f._prox = 3.0
	super()
