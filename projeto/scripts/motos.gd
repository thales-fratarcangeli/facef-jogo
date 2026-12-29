class_name Motos extends Node3D
## Fase 3: fuga de moto com o China possuído atrás. A estrada anda; quem pilota se mexe dentro de uma faixa.
const VEL := 27.0; const LADO := 5.0; const FRENTE := -13.0; const FUNDO := 7.0
const TIPOS := {"carro": [Vector2(1.15, 2.3), 26.0], "bloco": [Vector2(1.55, .55), 22.0], "fogo": [Vector2(1.0, 1.0), 14.0], "gas": [Vector2(.45, .45), 24.0], "caixa": [Vector2(1.0, 1.0), 0.0]}
class Gas extends StaticBody3D:
	var dona; var uid := 0
	func levar_tiro(_p: Vector3, _d: Vector3, _m := 1.0) -> void: dona.estourar(uid)
var nivel; var bus; var pular := false; var pronto := false; var acabou := false; var minha: Moto
var _t := 0.0; var _obs := {}; var _prox := 3.0; var _uid := 0; var _ult := ""; var _avisou := 0.0; var _alheias := {}; var _nasceu := false; var _chegou := false
func _ready() -> void:
	if pular: comecar(); return
	var s := Infeccao.new(); s.nivel = nivel; s.motos = self; add_child(s)
func lugar() -> Vector3: return Onibus.B + Vector3(1.8 if Rede.cliente() else -1.8, .05, -4)
func comecar() -> void:
	## Chamado pela cutscene quando ela termina (ou é pulada).
	bus.sair_do_onibus(); bus.cidade.rua(bus); bus.vel = VEL; bus._v = VEL; var j = nivel.jogador; j.collision_mask = 1 | 32
	var g := StaticBody3D.new(); g.collision_layer = 32; g.collision_mask = 0; add_child(g); var B: Vector3 = Onibus.B
	for s in [-1, 1]: bus._solido(Vector3(.4, 5, 40), B + Vector3((LADO + .5) * s, 2.5, 0), g)
	bus._solido(Vector3(14, 5, .4), B + Vector3(0, 2.5, FRENTE - .5), g); bus._solido(Vector3(14, 5, .4), B + Vector3(0, 2.5, FUNDO + .5), g)
	minha = Moto.nova(Jogo.personagem); add_child(minha); if j.morto: j.renascer(lugar())
	if j.agachado: j.agachado = false; j._col.height = 1.8; j.get_node("Forma").position.y = .9
	j.moto = minha; j.vida = 100; j.kits = maxi(j.kits, 2); j.granadas = maxi(j.granadas, 4); j.reserva = maxi(j.reserva, j.A.reserva); j._outra[1] = maxi(j._outra[1], j.ARMAS["metralhadora" if not j.pesada else Elenco.L[j.id].arma].reserva)
	if not j.tem_metra: j.pegar_metralhadora()
	j.global_position = lugar(); j.velocity = Vector3.ZERO; j.rotation.y = 0; j._pitch = 0; j.camera.far = 120
	var tr := SpotLight3D.new(); tr.position = Vector3(0, 1.9, .6); tr.rotation = Vector3(-.03, PI, 0); tr.spot_range = 34; tr.spot_angle = 42; tr.spot_attenuation = .5; tr.light_energy = 9; tr.light_color = Color(1, .80, .62); minha.add_child(tr) # luz traseira: mostra quem vem atrás
	nivel.amb.ambient_light_energy = maxf(nivel.amb.ambient_light_energy, 1.25)
	pronto = true; nivel.hud._nome_f.text = "C H I N A   P O S S U Í D O"
	nivel.hud.legenda("Frente ACELERA   lados DESVIAM   %s olha para trás e ATIRA nele!" % Jogo.tecla("agachar"), 7)
	if Jogo.personagem == "china": get_tree().create_timer(7.5).timeout.connect(func(): if is_inside_tree(): nivel.hud.legenda("Sua metade boa escapou. Acabe com a outra!", 4))
	if not Rede.cliente() or _chegou: nascer()
func nascer() -> void:
	if _nasceu: return
	if not pronto: _chegou = true; return # ainda na cutscene: o fim dela limpa o cenário, então o monstro espera
	_nasceu = true
	if is_instance_valid(nivel.facef): nivel.facef.queue_free()
	if Rede.ativo and Rede.host: Rede.r_novo_facef.rpc()
	var m := Monstro.new(); m.fantoche = Rede.cliente(); m.nivel = nivel; m.jogador = nivel.jogador; m.position = Onibus.B + Vector3(0, 0, 16); m.estado = m.E.CACAR; m.rotation.y = PI; nivel.facef = m; nivel.add_child(m); m.falar("rugido", 10, .55)
func avisar(t: String, s := 1.8) -> void: nivel.hud.legenda(t, s)

# ---------- estrada ----------
func _sortear() -> void:
	var f := ["carro", "carro", "bloco", "bloco", "fogo", "gas", "gas", "caixa"].filter(func(x): return x != _ult); _ult = f.pick_random(); _uid += 1; por(_ult, randf_range(-4.2, 4.2), _uid)
	if _ult in ["bloco", "carro"] and randf() < .45: _uid += 1; var x: float = _obs[_uid - 1][0].position.x - Onibus.B.x; por("bloco", x - 4.2 if x > 0 else x + 4.2, _uid) # dois juntos: sobra uma passagem
func por(tipo: String, x: float, uid: int) -> void:
	if Rede.ativo and Rede.host: Rede.r_moto_obs.rpc(tipo, x, uid)
	var n := Node3D.new()
	match tipo:
		"carro": var c: Node3D = load("res://assets/modelos/covered_car/covered_car.gltf").instantiate(); c.position.y = .3; n.add_child(c); n.rotation.y = randf_range(-.3, .3)
		"bloco":
			var m: Material = nivel.mat("concrete_wall_006", Color(.72, .70, .66), .9); bus._bloco(Vector3(2.8, .35, .62), Vector3(0, .175, 0), m, false, Vector3.ZERO, n); bus._bloco(Vector3(2.8, .62, .30), Vector3(0, .62, 0), m, false, Vector3.ZERO, n)
			for k in 3: bus._bloco(Vector3(.36, .20, .02), Vector3(-.95 + k * .95, .70, .16), bus._acesa(Color(1, .30, .02), 2.2), false, Vector3.ZERO, n)
		"fogo": Ruina.chama(n, Vector3.ZERO, 1.7)
		"gas":
			var g := Gas.new(); g.dona = self; g.uid = uid; g.collision_layer = 1; g.collision_mask = 0; n.add_child(g); bus._solido(Vector3(.8, 1.4, .8), Vector3(0, .7, 0), g); var b: Node3D = load("res://assets/modelos/propane_tank/propane_tank.gltf").instantiate(); b.scale = Vector3.ONE * 1.5; n.add_child(b); _luz(n, Color(1, .25, .05), 1.2)
		"caixa": var k: Node3D = load("res://assets/modelos/old_military_crate/old_military_crate.gltf").instantiate(); k.scale = Vector3.ONE * 1.3; k.position.y = .15; n.add_child(k); _luz(n, Color(.4, 1, .45), 2.0); bus._bloco(Vector3(.05, 5, .05), Vector3(0, 3, 0), bus._acesa(Color(.25, 1, .35), 1.6), false, Vector3.ZERO, n)
	add_child(n); n.position = Onibus.B + Vector3(x, 0, -100); _obs[uid] = [n, tipo, false]
func _luz(n: Node3D, c: Color, e: float) -> void: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = 5; l.position.y = 1.4; n.add_child(l)
func estourar(uid: int, copia := false) -> void:
	## Botijão na estrada: quem atira decide a hora. Perto do monstro, dói muito.
	if not _obs.has(uid): return
	var p: Vector3 = _obs[uid][0].global_position + Vector3.UP * .6; _tirar(uid); if Rede.ativo and not copia: Rede.r_moto_gas.rpc(uid)
	nivel.explosao(p, 4.0, 0, false, true, false); Ruina.bola(self, p, 3.2, .9); var f = nivel.facef
	if not copia and is_instance_valid(f) and f.estado != f.E.MORTO and f.dist_de(p) < 4.5: f.dano(260); nivel.hud.acertou(false)
	_ferir_perto(p, 2.8, 22)
func _tirar(uid: int) -> void: var n = _obs[uid][0]; _obs.erase(uid); if is_instance_valid(n): n.queue_free()
func _ferir_perto(p: Vector3, r: float, d: float) -> void:
	var j = nivel.jogador; var v: Vector3 = j.global_position - p; v.y = 0
	if pronto and not j.morto and not nivel.em_cena and not acabou and v.length() < r: j.ferir(d, p); j.empurrao += (v.normalized() if v.length() > .1 else Vector3.BACK) * 7
func _physics_process(dt: float) -> void:
	_t += dt; _avisou -= dt
	if not pronto: return
	var j = nivel.jogador; var B: Vector3 = Onibus.B; var f = nivel.facef; var vivo: bool = is_instance_valid(f) and f.estado != f.E.MORTO
	for uid in _obs.keys():
		if not _obs.has(uid): continue
		var o: Array = _obs[uid]; var n: Node3D = o[0]; n.position.z += bus._v * dt; var t: Array = TIPOS[o[1]]; var d: Vector3 = j.global_position - n.global_position
		if not o[2] and not j.morto and not nivel.em_cena and not acabou and absf(d.x) < t[0].x + .28 and absf(d.z) < t[0].y + .8:
			o[2] = true
			if o[1] == "caixa": j.vida = minf(100, j.vida + 40); j.reserva = j.A.reserva; j._outra[1] = j.ARMAS["metralhadora" if not j.pesada else Elenco.L[j.id].arma].reserva; j.granadas = maxi(j.granadas, 4); Jogo.tocar("coleta", 2); avisar("Vida, munição e granadas!"); _tirar(uid); continue
			if o[1] == "gas": estourar(uid); continue
			j.ferir(t[1], n.global_position); j.empurrao += Vector3(signf(d.x) * 5, 0, 9); Jogo.tocar("lata", 6, .6); nivel._faiscas(j.global_position + Vector3(0, .6, -1), 40, Color(1, .6, .2), 8.0)
		elif not o[2] and o[1] != "caixa" and _avisou <= 0 and d.z > 8 and d.z < 34 and absf(d.x) < t[0].x + .5 and cos(j.rotation.y) < .3: _avisou = 1.6; avisar("OBSTÁCULO NA FRENTE! DESVIA!", 1.2)
		if vivo and o[1] in ["carro", "bloco"] and not n.has_meta("voou") and n.global_position.z > f.global_position.z - 1.6 and absf(n.global_position.x - f.global_position.x) < 2.4: # ele arremessa o que estiver no caminho
			n.set_meta("voou", true); Jogo.tocar3d("explosao", n.global_position, 0, 1.1, 60); nivel._faiscas(n.global_position + Vector3.UP, 30, Color(1, .6, .2), 8.0); var tw := n.create_tween().set_parallel(); tw.tween_property(n, "position:x", n.position.x + (12.0 if n.position.x > f.global_position.x else -12.0), .8); tw.tween_property(n, "position:y", 3.0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(n, "rotation", Vector3(3, 2, 5), .8)
		if n.position.z > B.z + 45: _tirar(uid)
	if not Rede.cliente() and vivo and not nivel.em_cena and not acabou:
		_prox -= dt
		if _prox <= 0: _prox = randf_range(1.5, 2.4) if f.vida > f.VIDA * .5 else randf_range(1.1, 1.8); _sortear()
	# motos: a minha segue o corpo, as dos outros também
	_vestir(minha, j, dt)
	for r in Rede.remotos.values():
		if not is_instance_valid(r): continue
		if not is_instance_valid(_alheias.get(r)): var m := Moto.nova(r.id, false); add_child(m); _alheias[r] = m; r.moto = m; var ro := AudioStreamPlayer3D.new(); ro.stream = Jogo.laco("moto"); ro.unit_size = 6; ro.max_distance = 45; ro.volume_db = 2; ro.pitch_scale = randf_range(.88, 1.12); m.add_child(ro); ro.play()
		_vestir(_alheias[r], r, dt)
	for r in _alheias.keys(): if not is_instance_valid(r): _alheias[r].queue_free(); _alheias.erase(r)
var _px := {}
func _vestir(m: Moto, j, dt: float) -> void:
	var p: Vector3 = j.global_position; var vx: float = (p.x - _px.get(m, p.x)) / maxf(dt, .001); _px[m] = p.x; m.global_position = Vector3(p.x, 0, p.z); m.rotation.z = lerpf(m.rotation.z, clampf(-vx * .055, -.45, .45), 1 - exp(-dt * 7)); m.rotation.y = lerpf(m.rotation.y, clampf(-vx * .02, -.16, .16), 1 - exp(-dt * 7)); m.rodar(dt, bus._v, clampf(vx / 7, -1, 1)); m.visible = m != minha or not nivel.em_cena

# ---------- ataques do monstro ----------
func lancar(tipo: String, p: Vector3) -> void:
	## O host escolhe; em cada computador, cada um só confere se foi atingido.
	if Rede.ativo and Rede.host: Rede.r_moto_ataque.rpc(tipo, p)
	match tipo:
		"patada": nivel._faiscas(p + Vector3.UP * .4, 50, Color(1, .6, .2), 9.0); nivel._fogo(p, 1.2, 14, 1.2, Color(.3, .28, .25, .6), false); Jogo.tocar3d("explosao", p, 6, .8, 80); nivel.jogador.tremer(.8); _ferir_perto(p, 2.5, 26)
		"carro":
			_marcar(p, 2.7, 1.25); var c: Node3D = load("res://assets/modelos/covered_car/covered_car.gltf").instantiate(); add_child(c); var o: Vector3 = nivel.facef.global_position + Vector3.UP * 4 if is_instance_valid(nivel.facef) else p + Vector3(0, 4, 14); Jogo.tocar3d("arremesso", o, 10, .5, 80)
			var tw := c.create_tween(); tw.tween_method(func(u: float): c.position = o.lerp(p, u) + Vector3.UP * sin(u * PI) * 5.0; c.rotation = Vector3(u * 7, u * 3, u * 2), 0.0, 1.0, 1.25)
			tw.tween_callback(func(): nivel.explosao(p, 4.0, 0, false, true, false); Ruina.bola(self, p + Vector3.UP, 3.4, 1.0); _ferir_perto(p, 2.7, 28)); tw.tween_property(c, "position", Vector3(p.x, .4, p.z + 45), 1.7); tw.tween_callback(c.queue_free)
		"salto":
			_marcar(p, 3.2, 1.55); await get_tree().create_timer(1.55, false).timeout
			if not is_inside_tree() or acabou: return
			nivel.explosao(p, 3.0, 0, false, true, false); nivel._fogo(p, 2.2, 20, 2.0, Color(.3, .28, .25, .7), false); nivel.jogador.tremer(1.2); _ferir_perto(p, 3.2, 34)
func _marcar(p: Vector3, r: float, s: float) -> void:
	var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = .02; i.mesh = c; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, .05, .02, .15); i.material_override = m; add_child(i); i.global_position = Vector3(p.x, .03, p.z)
	var t := i.create_tween(); t.tween_property(m, "albedo_color:a", .6, s); t.tween_callback(i.queue_free); var v: Vector3 = nivel.jogador.global_position - p; v.y = 0; if v.length() < r + .8: avisar("SAI DO VERMELHO!", 1.2)
func venceu() -> void:
	if acabou: return
	acabou = true; Jogo.tocar("mega", 5, .8); nivel.jogador.tremer(1.4); avisar("O China caiu... e o Facef foi junto!", 5); bus.vel = 14.0
	if is_instance_valid(nivel.facef): Ruina.bola(self, nivel.facef.global_position + Vector3.UP * 2, 5.0, 1.4)
	for uid in _obs.keys(): if _obs[uid][0].position.z < Onibus.B.z - 12: _tirar(uid)
	await get_tree().create_timer(5.5, false).timeout
	if not is_inside_tree() or Rede.cliente(): return # o host chama a fase do posto
	while nivel.em_cena: await get_tree().process_frame
	bus.ir_posto()
