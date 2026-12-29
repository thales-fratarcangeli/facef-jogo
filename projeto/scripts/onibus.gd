class_name Onibus extends Node3D
## Fase 2: a turma foge de ônibus com o Facef gigante atrás. O ônibus fica parado e a estrada é que anda.
const B := Vector3(60, 0, -600); const EX := Vector3(60, 0, -300); const PISO := .9; const VEL := 15.0
const VAGA := Vector3(7.5, 0, 15.5)
var nivel; var pular := false; var tranco := 0.0; var acabou := false
var _bus: Node3D; var _corpo: StaticBody3D; var _inteiro := []; var _rasgado := []; var _rodas := []; var _passa := []; var _chao := []; var _v := 0.0; var _t := 0.0; var _luzes := []; var _comecou := false; var _municao := 0.0
var _cam: Camera3D; var _ui: CanvasLayer; var _preto: ColorRect; var _nome: Label; var _fala: Label; var _titulo: Label; var _turma := {}; var _anda := {}; var _pulou := false; var _de := Transform3D(); var _ate := Transform3D(); var _tc := 0.0; var _dc := 1.0; var _mao := 1.0; var _motor: AudioStreamPlayer; var _giro_m := 0.0

var dono := 0; var _tt := 0.0; var _fecha := 0.0; var _conta: Label # teto: quem está lá e há quanto tempo
const AGUENTAR := 15.0
func eu() -> int: return multiplayer.get_unique_id() if Rede.ativo else 1
func pessoa(p: int):
	if p == 0: return null
	if p == eu(): return nivel.jogador
	var x = Rede.remotos.get(p); return x if is_instance_valid(x) else null
func pedir_teto(subir: bool) -> void:
	if subir and dono != 0: nivel.hud.legenda("Só cabe uma pessoa lá em cima.", 2); return
	if subir and _fecha > 0: nivel.hud.legenda("O teto está amassado. Dá para subir em %d s." % ceili(_fecha), 2); return
	if Rede.cliente(): Rede.r_pedir_teto.rpc_id(1, subir)
	else: teto_host(1, subir)
func teto_host(p: int, subir: bool) -> void:
	if acabou or not _comecou or (subir and (dono != 0 or _fecha > 0)) or (not subir and dono != p): return
	_passar_teto(p if subir else 0)
func _passar_teto(p: int) -> void:
	if Rede.ativo and Rede.host: Rede.r_teto.rpc(p)
	mudar_teto(p)
func mudar_teto(p: int, fecha := 0.0) -> void:
	var antes := dono; dono = p; _tt = 0; if fecha > 0: _fecha = fecha
	var j = nivel.jogador
	if p == eu(): j.global_position = B + Vector3(0, 3.36, -2.45); j.velocity = Vector3.ZERO; j.rotation.y = PI; Jogo.tocar("lata", 0, .7); nivel.hud.legenda("Aguente %d segundos aqui em cima! A escada para descer está atrás de você." % int(AGUENTAR), 4)
	elif antes == eu() and antes != 0 and j.global_position.y > 2.5: j.global_position = lugar(); j.velocity = Vector3.ZERO
func _teto(dt: float) -> void:
	_fecha -= dt; var f = nivel.facef; var luta: bool = is_instance_valid(f) and f.estado != f.E.MORTO and not acabou
	if dono != 0 and not nivel.em_cena and luta: _tt += dt
	_conta.text = "NO TETO   %d" % ceili(maxf(0, AGUENTAR - _tt)) if dono != 0 and dono == eu() and luta and not nivel.em_cena else ""
	if Rede.cliente() or dono == 0 or nivel.em_cena: return
	var q = pessoa(dono)
	if q == null or q.morto: _passar_teto(0)
	elif luta and _tt >= AGUENTAR: nivel.disparar_cena("katana", dono)
func _montar_teto(ferro: Material, g: StaticBody3D) -> void:
	## Escada no corredor e cercadinho para uma pessoa só no teto da frente.
	for s in [-1, 1]: _bloco(Vector3(.035, 3.2, .035), Vector3(.52 + .17 * s, PISO + 1.6, -1.42), ferro)
	for k in 9: _bloco(Vector3(.34, .03, .03), Vector3(.52, PISO + .3 + k * .32, -1.42), ferro)
	for q in [[-.78, -3.25], [.78, -3.25], [-.78, -1.68], [.78, -1.68]]: _bloco(Vector3(.045, .95, .045), Vector3(q[0], 3.78, q[1]), ferro)
	for y in [3.78, 4.24]: for s in [-1, 1]: _bloco(Vector3(.04, .04, 1.6), Vector3(.78 * s, y, -2.465), ferro)
	_bloco(Vector3(1.6, .04, .04), Vector3(0, 3.62, -1.68), ferro); for s in [-1, 1]: _bloco(Vector3(.035, 1.1, .035), Vector3(.17 * s, 3.85, -3.30), ferro); _solido(Vector3(.08, 2.4, 1.7), Vector3(.80 * s, 4.55, -2.46), g)
	for k in 3: _bloco(Vector3(.34, .03, .03), Vector3(0, 3.5 + k * .32, -3.30), ferro)
	for z in [-3.28, -1.64]: _solido(Vector3(1.7, 2.4, .08), Vector3(0, 4.55, z), g)
func _ready() -> void:
	var queimou: bool = nivel.destruida; nivel.destruida = false; nivel.em_cena = not pular; _largar_faculdade(); _tela(); _montar_onibus(); _montar_estrada()
	_motor = AudioStreamPlayer.new(); _motor.stream = Jogo.laco("motor"); _motor.volume_db = -60; add_child(_motor); _motor.play()
	var a: Environment = nivel.amb; a.background_color = Color(.050, .068, .115); a.ambient_light_color = Color(.45, .58, .85); a.ambient_light_energy = .75; a.fog_light_color = Color(.045, .060, .100); a.fog_density = .011; a.volumetric_fog_density = .010; a.volumetric_fog_length = 40; Ceu.por(a, "noite", Color(1.0, 1.3, 2.1) * .42)
	if pular: _comecar()
	else: _cena(queimou)

func destruir() -> void:
	if posto: return
	## Raio do satélite na estrada: os prédios desabam, os postes tombam e o caminho pega fogo.
	for x in _passa:
		var no: Node3D = x[0]
		if no.has_meta("predio"):
			no.scale.y = randf_range(.22, .45); no.rotation = Vector3(randf_range(-.12, .12), randf_range(-.3, .3), randf_range(-.16, .16)); Ruina.chama(no, Vector3(0, 6, 0), 4.0, false)
		elif no.has_meta("poste"): no.rotation.z = randf_range(.5, 1.25) * (1 if randf() < .5 else -1); for l in no.find_children("*", "SpotLight3D", true, false): l.visible = false
	for k in 12: var f := Node3D.new(); add_child(f); Ruina.chama(f, Vector3.ZERO, randf_range(1.2, 2.2), k % 2 == 0); _anexar(f, Vector3(randf_range(7.5, 13) * (1 if k % 2 else -1), 0, -95 + k * 12.5), 150)
	var a: Environment = nivel.amb; Ceu.por(a, "fogo", Color(.30, .11, .06), .2); a.background_color = Color(.115, .055, .035); a.fog_light_color = Color(.10, .050, .032); a.ambient_light_color = Color(1, .68, .50); a.ambient_light_energy = .65
func _largar_faculdade() -> void:
	## A faculdade não volta mais: solta tudo para o jogo ficar leve na estrada.
	_limpar_nivel(); var j = nivel.jogador
	if j.morto: j.renascer(lugar())
	j.global_position = lugar(); j.velocity = Vector3.ZERO
	if not pular: j.set_process(false); j.set_physics_process(false); nivel.hud.cena(true)
func _limpar_nivel() -> void:
	var j = nivel.jogador
	if j.montado: j.desmontar()
	for b in nivel.bichos.duplicate(): if is_instance_valid(b): b.sumir()
	for l in [nivel.portas, nivel.bujoes, nivel.minis, nivel.bichos, nivel._piscam, nivel._marcas, nivel._capsulas]: l.clear()
	nivel.fantoches = nivel.fantoches.filter(func(x): return is_instance_valid(x) and x is Remoto); Rede.boletos.clear(); nivel.facef = null; nivel.metra_item = null
	for c in nivel.get_children(): if c != self and c != j and c != nivel.hud and not (c is Remoto or c is AudioStreamPlayer or c is WorldEnvironment or c is Espelho): c.queue_free()

# ---------- o que o resto do jogo pergunta sobre o lugar ----------
func altura(p: Vector3) -> float: return 0.0 if posto or motos and motos.pronto else PISO if absf(p.x - B.x) < 1.6 and absf(p.z - B.z) < 5.75 else 0.0
func lugar() -> Vector3: return posto.lugar() if posto else motos.lugar() if motos and motos.pronto else B + Vector3(0, PISO + .05, .6 if not Rede.cliente() else 2.4)
func caminho(a: Vector3, b: Vector3) -> PackedVector3Array: return PackedVector3Array([a, b]) if posto else PackedVector3Array([a, Vector3(B.x, PISO, a.z), Vector3(B.x, PISO, b.z), b])
func nascer_mini(p: Vector3) -> void:
	if posto: posto.nascer_mini(p); return
	if nivel.minis.size() >= 6 or acabou: return
	var dentro := altura(p) > 0
	var k: Mini = nivel.por_mini(Vector3(B.x + clampf(p.x - B.x, -.35, .35), PISO + .05, clampf(p.z, B.z - 4.0, B.z + 5.0)) if dentro else Vector3(p.x, 0, p.z), Rede.novo_uid())
	if not dentro: k.rua = 0.0
func nascer() -> void:
	if posto: posto.nascer(); return
	if motos: motos.nascer(); return
	if is_instance_valid(nivel.facef): nivel.facef.queue_free()
	if Rede.ativo and Rede.host: Rede.r_novo_facef.rpc()
	var g := Gigante.new(); g.fantoche = Rede.cliente(); g.nivel = nivel; g.jogador = nivel.jogador; g.position = B + Vector3(0, 0, 30); g.estado = g.E.CACAR; nivel.facef = g; nivel.add_child(g)
func avisar() -> void: nivel.hud.legenda("Ele vai bater na traseira! Agache ou corra para a frente!", 2.5)
func bicho_ataca(tipo: String, d: float, lado: float) -> void:
	## Aqui os bichos não lutam no chão: saem correndo pela estrada e batem no gigante.
	var b := Bicho.new(); b.tipo = tipo; b.nivel = nivel; b.jogador = nivel.jogador; b.fantoche = true; b.position = B + Vector3(lado, 0, 6.6); b.alvo_rede = b.position; nivel.add_child(b); nivel.bichos.append(b); var t := 0.0
	while t < 1.5:
		await get_tree().process_frame
		if not is_instance_valid(b) or not is_instance_valid(nivel.facef): break
		if get_tree().paused: continue
		t += get_process_delta_time(); var u := t / 1.5; var g: Vector3 = nivel.facef.global_position; b._v = 6; b.alvo_rede = (B + Vector3(lado, 0, 6.6)).lerp(g + Vector3(lado, 1.6, -1.5), u * u) + Vector3.UP * sin(clampf((u - .6) / .4, 0, 1) * PI) * 1.8
	if is_instance_valid(b):
		if is_instance_valid(nivel.facef): nivel._faiscas(b.global_position, 40, Bicho.VIS[tipo][3], 8.0); Jogo.tocar3d("carne", b.global_position, 10, .5, 80); nivel.facef.dano(d); nivel.hud.acertou(false)
		b.sumir()

# ---------- ônibus ----------
func _bloco(t: Vector3, p: Vector3, m: Material, solido := false, giro := Vector3.ZERO, pai: Node3D = null) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.rotation = giro; i.material_override = m; (pai if pai else _bus).add_child(i)
	if solido: _solido(t, p, _corpo)
	return i
func _solido(t: Vector3, p: Vector3, c: CollisionObject3D) -> void:
	var f := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = t; f.shape = x; f.position = p; c.add_child(f)
func _cor(c: Color, r := .8, me := 0.0) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = r; m.metallic = me; return m
func _acesa(c: Color, e: float) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color.BLACK; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e; return m
func _montar_onibus() -> void:
	_bus = Node3D.new(); add_child(_bus); _bus.position = EX + VAGA; _corpo = StaticBody3D.new(); _corpo.collision_layer = 1; _bus.add_child(_corpo)
	var lata: Material = nivel.mat("rusty_painted_metal", Color(.95, .58, .10), .7); var ferro: Material = nivel.mat("rusty_metal_02", Color(.45, .43, .42), .7); var piso: Material = nivel.mat("rusty_metal_02", Color(.22, .22, .24), .8); var preto := _cor(Color(.015, .015, .017), .6); var banco := _cor(Color(.10, .13, .20), .75)
	var couro: Texture2D = load("res://assets/texturas/fabric_leather_02_diff.jpg"); banco.albedo_texture = couro; banco.albedo_color = Color(.30, .42, .75)
	_bloco(Vector3(3.0, .2, 11.3), Vector3(0, PISO - .1, 0), piso, true)
	_bloco(Vector3(2.7, .35, 10.8), Vector3(0, .60, 0), preto)
	for s in [-1, 1]:
		_bloco(Vector3(.08, 1.35, 11.3), Vector3(1.50 * s, 1.10, 0), lata, true); _bloco(Vector3(.10, .07, 11.3), Vector3(1.51 * s, 1.36, 0), preto); _bloco(Vector3(.12, .05, 11.3), Vector3(1.48 * s, 1.80, 0), ferro)
		for k in 8: var z := -5.6 + k * 1.6; var atras := z > -1.7; var alto := 1.4; var h: float = [1.4, .55, .9, .35, .7][k - 3] if atras else alto; _bloco(Vector3(.07, h, .09), Vector3(1.49 * s, 1.80 + h / 2, z), lata, not atras, Vector3(randf_range(-.12, .12), 0, -.12 * s * randf()) if atras else Vector3.ZERO)
		_bloco(Vector3(.09, .42, 4.0), Vector3(1.49 * s, 3.02, -3.6), lata, true)
		var tz := _bloco(Vector3(.09, .42, 7.2), Vector3(1.49 * s, 3.02, 2.0), lata); _inteiro.append(tz)
		for z in [-3.5, 3.6]:
			var r := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .50; c.bottom_radius = .50; c.height = .30; r.mesh = c; r.rotation.z = PI / 2; r.position = Vector3(1.36 * s, .50, z); r.material_override = preto; _bus.add_child(r); _rodas.append(r)
	# Teto: a parte de trás é arrancada quando a perseguição começa
	_bloco(Vector3(3.1, .10, 4.1), Vector3(0, 3.26, -3.6), lata, true); _inteiro.append(_bloco(Vector3(3.1, .10, 7.2), Vector3(0, 3.26, 2.05), lata)); _inteiro.append(_bloco(Vector3(3.0, 2.3, .08), Vector3(0, 2.1, 5.62), lata))
	for k in 9: _rasgado.append(_bloco(Vector3(randf_range(.22, .42), .04, randf_range(.35, .95)), Vector3(-1.4 + k * .35, 3.30 + randf() * .12, -1.45 + randf() * .2), lata, false, Vector3(randf_range(-.9, -.1), randf_range(-.3, .3), randf_range(-.3, .3))))
	for k in 6: _rasgado.append(_bloco(Vector3(randf_range(.3, .55), randf_range(.15, .4), .05), Vector3(-1.3 + k * .52, PISO + .10, 5.62), lata, false, Vector3(randf_range(.1, .7), 0, randf_range(-.3, .3))))
	for r in _rasgado: r.visible = false
	# Frente: para-brisa, painel e motorista
	_bloco(Vector3(3.0, .95, .10), Vector3(0, 1.30, -5.62), lata, true); _bloco(Vector3(3.0, .45, .10), Vector3(0, 3.02, -5.62), lata, true); _bloco(Vector3(2.8, .30, .45), Vector3(0, 1.75, -5.35), preto, true)
	var vidro := _cor(Color(.35, .45, .5, .12), .05); vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _bloco(Vector3(2.9, 1.0, .02), Vector3(0, 2.30, -5.62), vidro)
	var volante := MeshInstance3D.new(); var tv := TorusMesh.new(); tv.inner_radius = .20; tv.outer_radius = .235; volante.mesh = tv; volante.material_override = preto; volante.position = Vector3(-.80, 1.92, -5.0); volante.rotation.x = .9; _bus.add_child(volante)
	_bloco(Vector3(.60, .12, .5), Vector3(-.80, PISO + .48, -4.35), banco, true); _bloco(Vector3(.60, .80, .10), Vector3(-.80, PISO + .95, -4.05), banco, true)
	for k in 6: for s in [-1, 1]:
		var z := -3.2 + k * 1.0; _bloco(Vector3(.90, .13, .48), Vector3(.98 * s, PISO + .43, z), banco, true); _bloco(Vector3(.90, .72, .10), Vector3(.98 * s, PISO + .80, z + .28), banco, true); _bloco(Vector3(.05, .42, .40), Vector3(.62 * s, PISO + .2, z), ferro)
	for s in [-1, 1]: _bloco(Vector3(.035, .035, 3.9), Vector3(.50 * s, 2.95, -3.6), ferro)
	for s in [-1, 1]:
		_bloco(Vector3(.30, .20, .04), Vector3(1.05 * s, 1.15, -5.69), _acesa(Color(1, .92, .75), 7)); _bloco(Vector3(.22, .16, .04), Vector3(1.2 * s, 1.15, 5.69), _acesa(Color(1, .04, .02), 3))
		var f := SpotLight3D.new(); f.position = Vector3(1.05 * s, 1.15, -5.8); f.spot_range = 32; f.spot_angle = 28; f.light_energy = 12; f.light_color = Color(1, .92, .78); _bus.add_child(f)
	for z in [-4.2, -2.2]: _bloco(Vector3(.7, .04, .16), Vector3(0, 3.19, z), _acesa(Color(1, .85, .6), 2.5)); var l := OmniLight3D.new(); l.position = Vector3(0, 2.9, z); l.omni_range = 5; l.light_energy = 1.1; l.light_color = Color(1, .80, .55); _bus.add_child(l); _luzes.append(l)
	var pl := Label3D.new(); pl.text = "FACULDADE"; pl.font_size = 90; pl.pixel_size = .0035; pl.modulate = Color(1, .7, .2); pl.position = Vector3(0, 3.02, -5.69); pl.rotation.y = PI; _bus.add_child(pl)
	var ho := SpotLight3D.new(); ho.position = Vector3(0, 3.45, -1.9); ho.rotation = Vector3(.10, PI, 0); ho.spot_range = 48; ho.spot_angle = 34; ho.spot_attenuation = .5; ho.light_energy = 13; ho.light_color = Color(1, .93, .80); ho.shadow_enabled = Jogo.op.qualidade > 0; ho.visible = false; _bus.add_child(ho); _rasgado.append(ho) # holofote do teto, virado para trás
	# Barreira só para os corpos: ninguém cai, mas as balas passam
	var g := StaticBody3D.new(); g.collision_layer = 32; g.collision_mask = 0; _bus.add_child(g)
	for s in [-1, 1]: _solido(Vector3(.1, 3, 11.4), Vector3(1.50 * s, 3.2, 0), g); _solido(Vector3(3.2, 4, .1), Vector3(0, 2.8, 5.66 * s), g)
	_montar_teto(ferro, g)

# ---------- estrada ----------
func _montar_estrada() -> void:
	var c := StaticBody3D.new(); c.collision_layer = 1; add_child(c); _solido(Vector3(60, .4, 200), B + Vector3(0, -.2, 0), c)
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); nivel._quad(g, Vector3(-6, 0, 110), Vector3(12, 0, 0), Vector3(0, 0, -250), 3.0); var pista := MeshInstance3D.new(); pista.mesh = g.commit(); var ma: ShaderMaterial = nivel.mat("asphalt_02", Color(.52, .54, .60), .5, .80); ma.set_shader_parameter("esc", 3.0); pista.material_override = ma; pista.position = B; add_child(pista); _chao.append(ma) # asfalto molhado: reflete o que está em volta
	for x in [[70.0, 41.0, Color(.26, .25, .21), -.03], [70.0, -41.0, Color(.26, .25, .21), -.03]]:
		var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/texturas/damaged_concrete_floor_diff.jpg"); m.normal_enabled = true; m.normal_texture = load("res://assets/texturas/damaged_concrete_floor_nor.jpg"); m.albedo_color = x[2]; m.roughness = .65; m.uv1_scale = Vector3(x[0] / 4.0, 50, 1)
		var i := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(x[0], 200); i.mesh = p; i.material_override = m; i.position = B + Vector3(x[1], x[3], 0); add_child(i); _chao.append(m)
	var tinta := _cor(Color(.55, .50, .30), .8); for k in 15: _anexar(_bloco(Vector3(.16, .012, 3.0), Vector3(0, .006, 0), tinta, false, Vector3.ZERO, self), Vector3(0, .006, -80 + k * 10), 150)
	var arv := []; for k in 3: arv.append(_arvore(k))
	var casca := _cor(Color(.055, .045, .038), .95)
	for k in 26:
		var a := MeshInstance3D.new(); a.mesh = arv[k % 3]; a.material_override = casca; a.rotation.y = randf() * TAU; a.scale = Vector3.ONE * randf_range(.8, 1.5); add_child(a); _anexar(a, Vector3(randf_range(8.5, 20) * (1 if k % 2 else -1), 0, -95 + k * 5.8), 150)
	for k in 7:
		var no := Node3D.new(); add_child(no); no.set_meta("poste", 1); var s := 1 if k % 2 else -1; var p: Node3D = load("res://assets/modelos/street_lamp_01/street_lamp_01.gltf").instantiate(); p.scale = Vector3.ONE * 1.5; p.rotation.y = PI / 2; no.add_child(p)
		if k % 3 != 2: var l := SpotLight3D.new(); l.position = Vector3(-.6 * s, 5.6, 0); l.rotation.x = -PI / 2; l.spot_range = 10; l.spot_angle = 58; l.light_energy = 12; l.light_color = Color(1, .70, .38); no.add_child(l)
		_anexar(no, Vector3(6.6 * s, 0, -95 + k * 21.4), 150)
	cidade = Cidade.new(nivel) # na estrada, prédios soltos no escuro; na fase da moto, a avenida inteira
	for k in 6: var s := 1 if k % 2 else -1; var no := cidade.predio(20 + k, 11.0 + k % 3 * 2.0, 2 + k % 4); no.rotation.y = -PI / 2 * s; add_child(no); _anexar(no, Vector3(24.0 * s, 0, -95 + k * 25.0), 150)
	var lua := DirectionalLight3D.new(); lua.rotation = Vector3(-.8, 2.6, 0); lua.light_color = Color(.50, .64, 1); lua.light_energy = 1.5; lua.shadow_enabled = Jogo.op.qualidade > 0; add_child(lua)
var cidade: Cidade; var _andou := 0.0
func _anexar(n: Node3D, p: Vector3, l: float, ate := 55.0) -> void: n.position = B + p; _passa.append([n, l, ate])
func _arvore(k: int) -> ArrayMesh:
	var st := SurfaceTool.new(); var ru := RandomNumberGenerator.new(); ru.seed = 40 + k
	var galho := func(a: Vector3, b: Vector3, r0: float, r1: float): var c := CylinderMesh.new(); c.bottom_radius = r0; c.top_radius = r1; c.height = a.distance_to(b); c.radial_segments = 6; c.rings = 1; var y := (b - a).normalized(); var x := y.cross(Vector3(.3, .1, .9)).normalized(); st.append_from(c, 0, Transform3D(Basis(x, y, x.cross(y)), (a + b) / 2))
	var topo := Vector3(ru.randf_range(-.4, .4), 3.2, ru.randf_range(-.4, .4)); galho.call(Vector3(0, -.1, 0), topo, .20, .12)
	for i in 7:
		var o := topo * ru.randf_range(.55, 1.0); var g := ru.randf() * TAU; var f := o + Vector3(cos(g) * ru.randf_range(.8, 1.7), ru.randf_range(.8, 2.2), sin(g) * ru.randf_range(.8, 1.7)); galho.call(o, f, .08, .03)
		for q in 2: galho.call(f, f + Vector3(ru.randf_range(-.8, .8), ru.randf_range(.3, 1.1), ru.randf_range(-.8, .8)), .03, .008)
	return st.commit()
func _physics_process(dt: float) -> void:
	if posto: return
	_t += dt; tranco = move_toward(tranco, 0, dt * 1.4)
	if not _comecou: return
	_v = move_toward(_v, vel, dt * (7 if vel > 0 else 11))
	for x in _passa: x[0].position.z += _v * dt; if x[0].position.z > B.z + x[2]: x[0].position.z -= x[1]
	_andou += _v * dt
	for m in _chao:
		if m is ShaderMaterial: m.set_shader_parameter("rola", _andou)
		else: m.uv1_offset.y = fmod(m.uv1_offset.y - _v * dt / 4.0, 1.0)
	for r in _rodas: r.rotate_x(-_v * dt / .5)
	# O que cai do ônibus fica para trás, junto com a estrada
	for c in nivel.get_children():
		if c is RigidBody3D and not c.freeze and (c.global_position.z > B.z + 5.8 or (motos and motos.pronto)): c.linear_velocity.z = lerpf(c.linear_velocity.z, _v, 1 - exp(-dt * (9.0 if c.global_position.y < .6 else .6))); if c.global_position.z > B.z + 60: c.global_position.y = -50
	for d in nivel._marcas: if is_instance_valid(d) and d.global_position.y < .3: d.global_position.z += _v * dt
	nivel.balanco = Vector3(sin(_t * 7.3) * .0025 + sin(_t * 17) * .0015, 0, sin(_t * 1.1) * .010 + sin(_t * 9.1) * .002) * _v / VEL + Vector3(sin(_t * 38) * .03, 0, sin(_t * 31) * .05) * tranco * tranco
	if motos and motos.pronto: var q: float = motos.minha.rotation.z * .45 * cos(nivel.jogador.rotation.y); nivel.balanco = Vector3(sin(_t * 47) * .0016 + sin(_t * 13) * .002, 0, q)
	for l in _luzes: l.light_energy = 1.1 if sin(_t * 3.1) + sin(_t * 13.7) > -1.3 else .15
	_municao -= dt; _teto(dt)
func clima(dt: float) -> void:
	if posto: posto.clima(dt); return
	nivel.medo = lerpf(nivel.medo, .25 if _comecou else 0.0, 1 - exp(-dt * 2)); var f = nivel.facef; var vivo: bool = _comecou and is_instance_valid(f) and f.estado != f.E.MORTO
	if _comecou: nivel.hud.chefe(f.vida / f.VIDA if vivo else 0.0, vivo and not nivel.em_cena)
	nivel._perigo.volume_db = lerpf(nivel._perigo.volume_db, -4.0 if vivo else -60.0, 1 - exp(-dt * (3.0 if vivo else .8))); _motor.volume_db = lerpf(_motor.volume_db, (-6.0 if _v > 1 else -26.0) if _comecou else -20.0, 1 - exp(-dt * 2)); _motor.pitch_scale = .75 + .35 * _v / VEL
	if motos and motos.pronto: # de moto o ronco é o som principal: sobe de giro quando acelera
		var ac := clampf(-nivel.jogador.velocity.z / 6.0, -1, 1); _giro_m = lerpf(_giro_m, ac, 1 - exp(-dt * 3.5)); _motor.volume_db = lerpf(_motor.volume_db, 1.0 + 3.0 * maxf(0, _giro_m), 1 - exp(-dt * 6)); _motor.pitch_scale = .98 + .30 * _giro_m + .03 * sin(_t * 2.3); nivel._perigo.volume_db = minf(nivel._perigo.volume_db, -11.0)

func _comecar() -> void:
	_comecou = true; nivel.em_cena = false; _bus.position = B; for x in _inteiro: x.visible = false
	for x in _rasgado: x.visible = true
	var j = nivel.jogador; j.global_position = lugar(); j.rotation.y = PI; j._pitch = .12; j.velocity = Vector3.ZERO; j.camera.far = 120; j.camera.make_current(); j.set_process(true); j.set_physics_process(true)
	if not pular: nivel.hud.cena(false)
	_itens(); _motorista(); nivel.hud.legenda("Atirem no gigante e nos menores! Tem munição na frente do ônibus.", 6)
	create_tween().tween_property(_preto, "modulate:a", 0.0, .8)
	if not Rede.cliente(): nascer()
func _itens() -> void:
	var sobe := Interagivel.novo("Subir no teto (só cabe um)", Vector3(.5, 2.0, .25), func(_j): pedir_teto(true)); sobe.position = B + Vector3(.52, PISO + 1.3, -1.42); nivel.add_child(sobe)
	var desce := Interagivel.novo("Descer para o ônibus", Vector3(.6, 1.3, .2), func(_j): pedir_teto(false)); desce.position = B + Vector3(0, 3.95, -3.30); nivel.add_child(desce)
	var cx := Node3D.new(); var m: Node3D = load("res://assets/modelos/ammo_box/ammo_box.gltf").instantiate(); cx.add_child(m)
	nivel._item("Pegar munição", B + Vector3(.95, PISO, -4.6), Vector3(.7, .6, .7), cx, Color(.7, 1, .6), func(j):
		if _municao > 0: nivel.hud.legenda("Mais munição em %d s." % ceili(_municao), 1.5); return false
		_municao = 15.0; j.reserva = j.A.reserva; j._outra[1] = j.ARMAS["metralhadora" if not j.pesada else Elenco.L[j.id].arma].reserva; j.granadas = maxi(j.granadas, 4); Jogo.tocar("coleta", 0); nivel.hud.legenda("Munição cheia e 4 granadas.", 2); return false)
	if not nivel.jogador.tem_metra:
		var w := Metralhadora.new(); w.position = Vector3(0, .20, -.35); var no := Node3D.new(); no.add_child(w); nivel._item("Pegar: Metralhadora", B + Vector3(-.95, PISO, 3.9), Vector3(.8, .6, .9), no, Color(1, .7, .3), func(j): j.pegar_metralhadora(); return true)
	nivel.por_comida(B + Vector3(.95, PISO, 3.6)); nivel.por_comida(B + Vector3(.95, PISO, 4.4))
func _motorista() -> void:
	var b := Wilson.criar(); _bus.add_child(b); b.position = Vector3(-.80, PISO - .42, -4.40); b.rotation.y = PI; b.parado(0)
	for s in ["_e", "_d"]: b.r("coxa" + s, -1.5); b.r("canela" + s, 1.3); b.r("braco" + s, -1.0); b.r("antebraco" + s, -.55)

var motos: Motos; var vel := VEL
func venceu() -> void:
	if posto: posto.venceu(); return
	if motos: motos.venceu(); return
	if acabou: return
	acabou = true; nivel.limpar_minis(); Jogo.tocar("mega", 4, .9); nivel.jogador.tremer(1); nivel.hud.legenda("O gigante caiu!", 3)
	if dono != 0: mudar_teto(0)
	if Rede.cliente(): return # o host avisa a hora da próxima fase
	await get_tree().create_timer(3.0, false).timeout
	while nivel.em_cena: await get_tree().process_frame
	ir_motos()
func ir_motos(pular_cena := false) -> void:
	if motos or posto: return
	acabou = true
	if dono != 0: mudar_teto(0)
	if Rede.ativo and Rede.host: Rede.r_motos.rpc(pular_cena)
	nivel.limpar_minis(); motos = Motos.new(); motos.nivel = nivel; motos.bus = self; motos.pular = pular_cena; add_child(motos)
func sair_do_onibus() -> void:
	_limpar_nivel(); _rodas.clear(); _luzes.clear(); _bus.queue_free(); _conta.text = ""; nivel.jogador.recarga_esp = 0; _motor.stream = Jogo.laco("moto"); _motor.volume_db = 0; _motor.play(); Jogo.tocar("moto_acelera", 5)
var posto: Posto
func ir_posto(pular_cena := false, parte := Posto.F.PISTAS, ditas := []) -> void:
	## Fase 4: some a estrada, fica só o posto de gasolina.
	if posto: return
	if Rede.ativo and Rede.host: Rede.r_posto.rpc(pular_cena, parte, ditas)
	acabou = true
	if not pular_cena: create_tween().tween_property(_preto, "modulate:a", 1.0, .8); await get_tree().create_timer(.9, false).timeout
	_preto.modulate.a = 1.0; nivel.jogador.moto = null; nivel.jogador.empurrao = Vector3.ZERO; nivel.jogador.collision_mask = 1 | 2 | 16 | 32
	for r in Rede.remotos.values(): if is_instance_valid(r): r.moto = null
	motos = null; _limpar_nivel(); for l in [_passa, _chao, _rodas, _luzes, _inteiro, _rasgado]: l.clear()
	for c in get_children(): if c != _ui and c != _motor: c.queue_free()
	_motor.stop(); _conta.text = ""; vel = 0.0; _v = 0.0; tranco = 0.0; posto = Posto.new(); posto.nivel = nivel; posto.bus = self; posto.pular = pular_cena; posto.entra = parte as Posto.F; posto.ditas = ditas.duplicate(); add_child(posto)
func formados() -> void:
	## O fim de verdade: título, e o celular que toca depois dos créditos.
	_preto.modulate.a = 1.0; nivel.em_cena = true; nivel.jogador.set_process(false); nivel.jogador.set_physics_process(false); nivel.hud.cena(true); _titulo.text = "FORMADOS\nDÍVIDA QUITADA"; create_tween().tween_property(_titulo, "modulate:a", 1.0, 1.2); Jogo.tocar("sino", 2, .8)
	await get_tree().create_timer(6.5, false).timeout
	create_tween().tween_property(_titulo, "modulate:a", 0.0, 1.0); await get_tree().create_timer(2.6, false).timeout
	for k in 2: Jogo.tocar("zumbido", 2, 2.2); Jogo.vibrar(.6, 0, .3); await get_tree().create_timer(.6, false).timeout
	_titulo.add_theme_font_size_override("font_size", 30); _titulo.text = "1 nova mensagem\n\n\"Parabéns! Sua matrícula em OUTRA UNIDADE foi confirmada.\""; create_tween().tween_property(_titulo, "modulate:a", 1.0, .5); await get_tree().create_timer(3.8, false).timeout
	Jogo.tocar("mini_riso2", 4, .5); await get_tree().create_timer(2.4, false).timeout; nivel.em_cena = false
	if not Jogo.teste: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Jogo.ir("selecao")
func fim() -> void:
	create_tween().tween_property(_preto, "modulate:a", 1.0, 1.5); await get_tree().create_timer(1.8, false).timeout
	nivel.jogador.set_process(false); nivel.jogador.set_physics_process(false); nivel.hud.cena(true); _titulo.text = "VOCÊS ESCAPARAM\n...por enquanto" if Rede.ativo else "VOCÊ ESCAPOU\n...por enquanto"; create_tween().tween_property(_titulo, "modulate:a", 1.0, 1.0); Jogo.tocar("gemido2", 0, .6)
	await get_tree().create_timer(6.0, false).timeout
	if not Jogo.teste: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Jogo.ir("selecao")

# ---------- cutscene da fuga ----------
func _tela() -> void:
	_ui = CanvasLayer.new(); _ui.layer = 0; add_child(_ui)
	_preto = ColorRect.new(); _preto.color = Color.BLACK; _preto.set_anchors_preset(Control.PRESET_FULL_RECT); _preto.mouse_filter = Control.MOUSE_FILTER_IGNORE; _ui.add_child(_preto)
	_conta = _rotulo(30, -210); _conta.modulate = Color(1, .55, .2); _nome = _rotulo(17, -86); _nome.modulate = Color(.95, .70, .35); _fala = _rotulo(24, -62); _titulo = _rotulo(58, 0); _titulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _titulo.modulate = Color(.85, .82, .75, 0)
func _rotulo(tam: int, y: float) -> Label:
	var l := Label.new(); _ui.add_child(l); l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); l.offset_left = -560; l.offset_right = 560; l.offset_top = y; l.offset_bottom = y + tam * 1.4; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_shadow_color", Color.BLACK); return l
func _esp(s: float) -> void:
	var t := 0.0
	while t < s and not _pulou:
		await get_tree().process_frame
		if not get_tree().paused: t += get_process_delta_time()
func _dizer(id: String, s: float) -> void:
	if _pulou: return
	var p := Falas.texto(id).split(":  ", true, 1); _nome.text = p[0]; _fala.text = p[1]; Falas.tocar(id, self, 7); await _esp(maxf(s, Falas.dura(id) + .1)); _nome.text = ""; _fala.text = ""
func _som(n: String, db := 0.0, tom := 1.0) -> void: if not _pulou: Jogo.tocar(n, db, tom)
func _plano(p0: Vector3, a0: Vector3, p1: Vector3, a1: Vector3, s: float) -> void:
	_de = Transform3D(Basis(), EX + p0).looking_at(EX + a0); _ate = Transform3D(Basis(), EX + p1).looking_at(EX + a1); _tc = 0; _dc = s
func _correr(p: Vector3, para: Vector3, vel: float) -> void:
	var k := 0; var d := (para - p).normalized(); var g := atan2(d.x, d.z); var l := d.cross(Vector3.UP)
	for id in _turma: var b: Boneco = _turma[id]; b.visible = true; b.position = EX + p - d * (k * 1.05) + l * (.55 if k % 2 else -.55); b.rotation.y = g; _anda[id] = vel; k += 1
func _process(dt: float) -> void:
	if not nivel.em_cena or not _cam: return
	if not Rede.ativo and Input.is_action_just_pressed("interagir"): _pulou = true
	_tc += dt; var u := clampf(_tc / _dc, 0, 1); _cam.global_transform = _de.interpolate_with(_ate, smoothstep(0, 1, u)); var a := .005 * _mao; _cam.rotate_object_local(Vector3.RIGHT, (sin(_t * 1.7) + sin(_t * 19) * tranco * 2) * a); _cam.rotate_object_local(Vector3.UP, (sin(_t * 1.1) + sin(_t * 23) * tranco * 2) * a)
	for id in _turma: var b: Boneco = _turma[id]; if b.visible: b.position += b.basis.z * _anda[id] * dt; b.andar(dt, minf(_anda[id], 2.7))
func _cena(queimou := false) -> void:
	var antes: int = nivel.get_child_count(); var fa := Fachada.montar(nivel, EX); var palco: Array = nivel.get_children().slice(antes)
	var parede: Material = nivel.mat("concrete_wall_006", Color(.62, .60, .56), .9); var lajes := []
	for i in 7: for k in 4: lajes.append(_bloco(Vector3(2.0, .28, 2.1), EX + Vector3(-6 + i * 2.0, 8.35, -1.4 - k * 2.1), parede, false, Vector3.ZERO, self))
	var lz := func(p: Vector3, alvo: Vector3, e: float, cor: Color, ab: float) -> SpotLight3D: var l := SpotLight3D.new(); add_child(l); l.look_at_from_position(EX + p, EX + alvo); l.spot_range = 60; l.spot_angle = ab; l.spot_attenuation = .4; l.light_energy = e; l.light_color = cor; lajes.append(l); return l
	lz.call(Vector3(-14, 9, 26), Vector3(0, 3, 0), 9.0, Color(.62, .74, 1), 40.0); lz.call(Vector3(-3, 6, 24), VAGA + Vector3(0, 1, 0), 9.0, Color(1, .78, .50), 26.0); var fogo: SpotLight3D = lz.call(Vector3(-6, 7, 13), Vector3(0, 12, -3), 0.0, Color(1, .50, .20), 42.0)
	if queimou: for q in [[-13, 5.4, .4, 1.6], [-7.8, 1.9, .4, 1.5], [6.5, 5.4, .4, 1.6], [11.7, 1.9, .4, 1.7], [-4, 8.6, -1, 2.4], [9, 8.6, -1, 2.6]]: var no := Node3D.new(); add_child(no); no.position = EX; Ruina.chama(no, Vector3(q[0], q[1] - .4, q[2]), q[3]); lajes.append(no)
	_cam = Camera3D.new(); _cam.far = 160; _cam.fov = 52; add_child(_cam); _cam.make_current()
	for id in Elenco.L: var b := Elenco.corpo(id); add_child(b); b.visible = false; _turma[id] = b; if id == nivel.reator_id: b.armadura()
	var dica := _rotulo(14, -30); dica.modulate.a = .5; dica.text = "" if Rede.ativo else "%s pular" % Jogo.tecla("interagir")
	# 1. Saem correndo da faculdade
	for p in fa.folhas: p.mover(true, p.to_global(Vector3(.5, 1, 2 if p == fa.folhas[0] else -2)), true, true)
	_correr(Vector3(0, .15, .8), Vector3(0, .15, 12), 4.4); _plano(Vector3(-2.2, 1.0, 13.5), Vector3(0, 1.5, 2), Vector3(-1.6, 1.3, 11.5), Vector3(.4, 1.3, 5), 3.6); create_tween().tween_property(_preto, "modulate:a", 0.0, .5)
	_som("porta", 2); await _esp(.4); await _dizer("o01", 2.4); await _esp(.4)
	# 2. O ônibus
	_correr(Vector3(1.2, 0, 7.5), VAGA + Vector3(-2.2, 0, -3.2), 3.6); _plano(Vector3(1.5, 1.5, 21), VAGA + Vector3(0, 1.4, -1), Vector3(2.6, 1.7, 19.5), VAGA + Vector3(-.6, 1.5, -2), 3.4)
	await _dizer("o02", 1.9); tranco = 1; _som("explosao", -6, .45); await _dizer("o03", 1.4)
	# 3. O Facef cresce e estoura o teto
	var g := Gigante.new(); g.demo = true; g.fantoche = true; g.nivel = nivel; g.jogador = nivel.jogador; g.position = EX + Vector3(0, -4, -3.4); add_child(g); g.collision_layer = 0; g.rotation.y = 0; g.estado = g.E.LASER; g._corpo.scale = Vector3.ONE * 1.6
	for id in _turma: _turma[id].visible = false
	_plano(Vector3(-5, 1.3, 27), Vector3(0, 5.5, 0), Vector3(-4, 1.1, 25), Vector3(0, 9.0, 0), 5.2); tranco = 1; _som("explosao", -3, .4); await _esp(.9); tranco = 1; _som("gemido2", 6, .4)
	var tw := create_tween().set_parallel(); tw.tween_property(g._corpo, "scale", Vector3.ONE * 8.0, 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(g, "position:y", EX.y, 1.5); await _esp(.45)
	tranco = 1.6; _som("mega", 6); Ruina.bola(self, EX + Vector3(0, 8, -4), 7.0, 1.6); Ruina.bola(self, EX + Vector3(-4, 7.5, -3), 4.5, 1.3); Ruina.bola(self, EX + Vector3(4.5, 7.5, -3), 4.5, 1.4); _som("rugido", 6, .45)
	create_tween().tween_property(fogo, "light_energy", 26.0, .25)
	for l in lajes: if l is MeshInstance3D: _estourar(l, parede)
	for k in 5: nivel._fogo(EX + Vector3(-6 + k * 3, 8, -3), 2.6, 16, 3.5, Color(.32, .30, .27, .7), false)
	nivel._fogo(EX + Vector3(0, 7, -4), 2.0, 22, 1.2, Color(5, 1.9, .45), true); await _esp(.8); tranco = 1; _som("explosao", 2, .6); await _esp(1.0); await _dizer("o04", 1.7)
	# 4. O rosto
	if is_instance_valid(g): g.estado = g.E.CACAR; g._mat.set_shader_parameter("furia", 2.5)
	_plano(Vector3(4.0, 11.0, 13), Vector3(0, 12.2, -3), Vector3(1.8, 12.0, 8.5), Vector3(0, 13.0, -3), 2.3); _som("rugido", 8, .4); tranco = 1; await _esp(2.2)
	# 5. O ônibus arranca com ele atrás
	var o := EX + VAGA; _bus.position = o + Vector3(0, 0, 1); _bus.rotation.y = PI; g.vel_anim = 2.7; g._corpo.scale = Vector3.ONE * 5.5; fogo.look_at_from_position(EX + Vector3(14, 5, 36), EX + Vector3(4, 5, 8))
	_plano(VAGA + Vector3(3.8, 1.3, 24), VAGA + Vector3(-1, 3.2, 0), VAGA + Vector3(4.2, 1.6, 27), VAGA + Vector3(-1.5, 4.0, 8), 3.4); var t2 := create_tween().set_parallel(); t2.tween_property(_bus, "position:z", o.z + 34, 3.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t2.tween_property(g, "position", EX + Vector3(6.5, 0, 22), 3.4)
	for k in 4: nivel._fogo(EX + Vector3(-4 + k * 2.6, 2, 1), 2.2, 14, 3.0, Color(.32, .30, .27, .7), false)
	await _dizer("o05", 2.4); await _esp(.5); _preto.modulate.a = 1; await _esp(.5)
	tw.kill(); t2.kill(); _bus.rotation.y = 0; g.queue_free(); nivel._piscam.clear(); dica.queue_free()
	for x in palco + lajes + _turma.values(): if is_instance_valid(x): x.queue_free()
	_turma.clear(); _cam.queue_free(); _cam = null; _nome.text = ""; _fala.text = ""; _preto.modulate.a = 1; _comecar()
func _estourar(l: MeshInstance3D, m: Material) -> void:
	l.visible = false
	for k in 2:
		var i := _bloco(Vector3(randf_range(.6, 1.6), .28, randf_range(.6, 1.6)), l.position, m, false, Vector3(randf(), randf(), randf()), self); var v := Vector3(randf_range(-5, 5), randf_range(7, 15), randf_range(1, 10)); var p := i.position; var gi := Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4)); var r0 := i.rotation
		var t := i.create_tween(); t.tween_method(func(s: float): i.position = p + v * s + Vector3.DOWN * 7.0 * s * s; i.rotation = r0 + gi * s; if i.position.y < .15: i.position.y = .15, 0.0, 3.5, 3.5); t.tween_interval(6); t.tween_callback(i.queue_free)
