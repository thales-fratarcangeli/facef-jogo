extends RefCounted
# Fase das motos: --teste --motos [--curto] (sozinho, --sala ou --entrar=...). --curto pula a cutscene.
var falhas := 0; var st: SceneTree
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", "[host] " if Rede.host else ("[cliente] " if Rede.ativo else "[sozinho] "), t); falhas += 0 if c else 1
func ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + s * 1000
	while Time.get_ticks_msec() < fim:
		if f.call(): return true
		await st.process_frame
	return f.call()
func rodar(n) -> void:
	n.reator_id = "liro" # como se o Liro tivesse pego o reator
	st = n.get_tree(); var j = n.jogador; var id: String = Jogo.personagem; var B: Vector3 = Onibus.B; var curto := "--curto" in OS.get_cmdline_user_args()
	var esp := func(s: float): await st.create_timer(s).timeout
	var lento := "--lento" in OS.get_cmdline_user_args() # convidado termina a cutscene depois do host
	if Rede.ativo and not "--sozinho" in OS.get_cmdline_user_args(): ok(await ate(func(): return Rede.remotos.size() == 1, 30), "os dois na sala")
	if not Rede.cliente(): n.ir_onibus(true); await esp.call(2.0); j.vida = 1e6
	if not Rede.cliente():
		if curto: n.onibus.ir_motos(true)
		else: n.facef.dano_puro(99999); ok(n.onibus.acabou, "gigante cai")
	var corre := func(): if not n.onibus or not n.onibus.motos: j._corre = true; j._corr_t = 1.0 # a cutscene pega a pessoa no meio da corrida
	st.process_frame.connect(corre)
	ok(await ate(func(): return n.onibus and n.onibus.motos, 60), "a próxima fase começa"); var m: Motos = n.onibus.motos
	if lento: Engine.time_scale = .8
	if not curto: await esp.call(1.0); ok(n.em_cena, "cutscene da infecção"); ok(await ate(func(): return m.get_children().any(func(c): return c is Infeccao and is_instance_valid(c._mon)), 45), "China vira o monstro"); ok(await ate(func(): return not n.em_cena, 40), "cutscene termina")
	Engine.time_scale = 1.0
	ok(await ate(func(): return m.pronto and is_instance_valid(n.facef) and n.facef is Monstro, 20), "monstro atrás das motos"); var f = n.facef; j.vida = 1e6; await esp.call(2.0)
	ok(j.moto != null and j.is_physics_processing() and j.camera.current, "na moto com o controle de volta"); ok(absf(j.global_position.y - B.y) < .1 and n.onibus._v > 20, "estrada correndo (%.0f m/s)" % n.onibus._v); ok(f.global_position.z > j.global_position.z + 3, "ele vem atrás (%.1f m)" % (f.global_position.z - j.global_position.z)); ok(f._o.has("mao2_d"), "quatro braços")
	st.process_frame.disconnect(corre); ok(await ate(func(): return j._troca < 0 and j._rec < 0, 5), "arma pronta na mão"); var bl: int = j.balas; Input.action_press("atirar"); await esp.call(1.5); Input.action_release("atirar"); ok(j.balas < bl, "o botão de atirar funciona na moto (%d → %d)" % [bl, j.balas]); await esp.call(.3)
	var mira := func(p: Vector3): var d: Vector3 = p - j.camera.global_position; j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length())
	if Rede.cliente():
		st.physics_frame.connect(func(): if is_instance_valid(m) and not m.acabou and is_instance_valid(j) and j.moto: j.global_position = m.lugar(); j.velocity = Vector3.ZERO; j.empurrao = Vector3.ZERO) # fica no lugar dele: empurrado, atrapalharia as contas do host
		ok(await ate(func(): return m._obs.size() > 0, 90), "obstáculos chegam no cliente"); var v: float = f.vida; for i in 4: mira.call(f.centro()); await st.process_frame; await st.process_frame; j._cad = 0; j.balas = 8; j.atirar(); await esp.call(.25)
		ok(is_instance_valid(Rede.remotos[1].moto), "moto do amigo aparece"); f.dano(100); ok(await ate(func(): return f.vida < v, 4), "dano do cliente chega (%d)" % (v - f.vida)); var es := {}; for i in 900: await esp.call(.1); es[f.estado] = true; if es.size() >= 3 or m.acabou: break
		ok(es.size() >= 2, "ataques aparecem no cliente (%s)" % str(es.keys())); ok(await ate(func(): return m.acabou, 60), "cliente vê a vitória"); ok(await ate(func(): return n.onibus.posto != null, 14), "vai para o posto"); await esp.call(1.0); print("FALHAS cliente: ", falhas); st.quit(falhas); return
	f._prox = 99.0; m._prox = 99.0; for u in m._obs.keys(): m._tirar(u)
	j.rotation.y = 0; j._agachar(); await esp.call(.5); ok(cos(j.rotation.y) < -.9, "botão olha para trás"); j._agachar(); await esp.call(.5); ok(cos(j.rotation.y) > .9, "e volta para a frente")
	Input.action_press("dir"); await esp.call(.6); Input.action_release("dir"); var x1: float = j.global_position.x - B.x; ok(x1 > .5, "desvia para a direita (%.1f)" % x1); Input.action_press("dir"); await esp.call(2.0); Input.action_release("dir"); ok(j.global_position.x - B.x < 5.6, "não sai da estrada")
	if not j.pesada: ok(j._troca >= 0 or j.tem_metra, "tem metralhadora"); await esp.call(1.0)
	if j.pesada: j._sacar("leve")
	j._cad = 0; j.balas = j.A.pente; var v: float = f.vida; for i in 4: mira.call(f.centro()); await st.process_frame; await st.process_frame; j._cad = 0; j.atirar(); await esp.call(.3)
	ok(f.vida < v, "tiro fere o monstro (%d)" % (v - f.vida)); v = f.vida; mira.call(f.centro()); j._esp = -1; j.lancar(); ok(await ate(func(): return f.vida < v - 20, 6), "granada fere o monstro (%d)" % (v - f.vida)); await esp.call(1.0)
	if Elenco.L[id].especial != "": v = f.vida; mira.call(f.centro()); j.especial(); ok(await ate(func(): return f.vida < v - 100, 50), "especial fere o monstro (%d)" % (v - f.vida)); await ate(func(): return not n.em_cena, 15); await esp.call(.5); ok(j.moto and j.is_physics_processing(), "continua na moto depois do especial"); f._prox = 99.0; await ate(func(): return f.estado == f.E.CACAR, 5); f._prox = 99.0; m._prox = 99.0
	j.global_position = m.lugar(); j.velocity = Vector3.ZERO; j.empurrao = Vector3.ZERO; j.vida = 100.0; m.por("bloco", -1.8, 9001); ok(await ate(func(): return j.vida < 100, 7), "bater no obstáculo fere (%d)" % j.vida); await esp.call(1.0)
	j.vida = 40.0; m.por("caixa", j.global_position.x - B.x, 9002); ok(await ate(func(): return j.vida > 60, 7), "caixa cura"); j.vida = 1e6; j.global_position.x = B.x + 4.6; await esp.call(1.5); f.jogador = j; v = f.vida; m.por("gas", 3.2 if Rede.ativo else f.global_position.x - B.x, 9003); await ate(func(): return m._obs.has(9003) and absf(m._obs[9003][0].position.z - f.global_position.z) < 3, 8); if m._obs.has(9003): m._obs[9003][0].get_child(0).levar_tiro(Vector3.ZERO, Vector3.ZERO)
	if f.vida >= v - 30: print("NOTA  botijão ainda na estrada=%s monstro=%s amigos=%s" % [m._obs.has(9003), f.global_position - B, Rede.remotos.values().map(func(r): return r.global_position - B)])
	ok(f.vida < v - 30, "botijão fere o monstro (%d)" % (v - f.vida))
	for q in 4:
		var pior := 100.0
		for vez in 2: # online ele pode preferir o amigo, se estiver mais perto: aí repete com o alvo preso
			var outro := false; j.vida = 100.0; j.empurrao = Vector3.ZERO; j.velocity = Vector3.ZERO; j.global_position = m.lugar(); f._z = 9.0; f.jogador = j
			if vez == 1: f._tz = 9.0
			f.atacar(q); await esp.call(.2); pior = 100.0
			for i in 38: await esp.call(.1); pior = minf(pior, j.vida); outro = outro or f.jogador != j
			if pior < 100 or not outro: break
			print("NOTA  ataque %d foi no amigo" % q); f._prox = 99.0; f._tz = 0.0
		ok(pior < 100 and pior > 0, "ataque %d fere parado sem matar (%d)" % [q, pior]); f._prox = 99.0; f._tz = 0.0
	j.vida = 100.0; j.global_position = m.lugar(); f._z = 9.0; f.atacar(0); Input.action_press("frente"); await esp.call(2.0); Input.action_release("frente"); ok(j.vida == 100, "acelerar escapa da investida (%d)" % j.vida)
	j.vida = 1.0; j.ferir(50, B); await esp.call(4.0); ok(not j.morto and j.moto and absf(j.global_position.x - B.x) < 6 and j.global_position.y < .2, "morre e volta na moto")
	j.vida = 1e6; f._prox = 0.0; m._prox = 0.0; var es := {}; var tp := {}; for i in 170: await esp.call(.1); es[f.estado] = true; for o in m._obs.values(): tp[o[1]] = true
	ok(es.size() >= 3, "varia os ataques (%s)" % str(es.keys())); ok(tp.size() >= 3, "varia os obstáculos (%s)" % str(tp.keys())); f.dano_puro(99999); ok(f.estado == f.E.MORTO and m.acabou, "vitória"); ok(await ate(func(): return n.onibus.posto != null, 14), "vai para o posto"); await esp.call(1.0); print("FALHAS: ", falhas)
	if Rede.ativo: await esp.call(3)
	st.quit(falhas)
