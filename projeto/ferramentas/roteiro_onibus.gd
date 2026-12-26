extends RefCounted
# Fase do ônibus: --teste --onibus [--curto] (sozinho, --sala ou --entrar=...). --curto pula a cutscene.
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
	st = n.get_tree(); var j = n.jogador; var id: String = Jogo.personagem; var B: Vector3 = Onibus.B; var esp := func(s: float): await st.create_timer(s).timeout
	var curto := "--curto" in OS.get_cmdline_user_args(); var saida := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var foto := func(x: String): if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/bus_%s.png" % [saida, x])
	if Rede.ativo: ok(await ate(func(): return Rede.remotos.size() == 1, 30), "os dois na sala")
	if curto and not Rede.cliente(): n.ir_onibus(true)
	elif not Rede.cliente(): n.facef.set_physics_process(true); n.facef.dano(9999); ok(await ate(func(): return n.onibus != null, 7), "matar o Facef leva ao ônibus")
	if not await ate(func(): return n.onibus != null, 40): ok(false, "ônibus começou"); st.quit(1); return
	if not curto:
		for k in 26: await foto.call("cena%02d" % k); await esp.call(.85); if not n.em_cena: break
		ok(await ate(func(): return not n.em_cena, 15), "cutscene termina")
	ok(await ate(func(): return is_instance_valid(n.facef) and n.facef is Gigante, 12), "gigante aparece"); var f = n.facef; j.vida = 100.0
	await esp.call(2.5); await foto.call("fase0"); ok(absf(j.global_position.y - Onibus.PISO) < .1, "jogador de pé no ônibus (y %.2f)" % j.global_position.y); ok(f.global_position.distance_to(B) < 24, "gigante atrás do ônibus (%.1f m)" % f.global_position.distance_to(B))
	var mira := func(p: Vector3): var d: Vector3 = p - j.camera.global_position; j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length())
	if Rede.cliente():
		var v: float = f.vida; for i in 3: mira.call(f.centro()); await st.process_frame; j._cad = 0; j.balas = 8; j.atirar(); await esp.call(.25)
		ok(await ate(func(): return f.vida < v, 3), "tiro do cliente fere o gigante (%d)" % (v - f.vida)); await foto.call("cliente")
		ok(await ate(func(): return n.minis.size() > 0, 12), "minis aparecem no cliente"); j.vida = 1e6; n.onibus.pedir_teto(true); ok(await ate(func(): return j.global_position.y > 3.2, 3), "cliente sobe no teto"); v = f.vida; ok(await ate(func(): return n.em_cena, 20), "katana passa no cliente"); ok(await ate(func(): return not n.em_cena, 16), "cliente volta da katana"); ok(await ate(func(): return f.vida < v * .8, 2), "katana do cliente fere (%d)" % (v - f.vida)); ok(j.global_position.y < 1.3, "cliente dentro do ônibus"); ok(await ate(func(): return f.estado == f.E.LASER and f._laser.visible, 40), "laser do gigante aparece no cliente"); await foto.call("laser")
		ok(await ate(func(): return n.onibus.acabou, 40), "cliente vê a vitória"); await esp.call(9.0); ok(n.onibus.motos != null and n.em_cena, "começa a cutscene do China"); print("FALHAS cliente: ", falhas); st.quit(falhas); return
	if Rede.ativo:
		j.vida = 1e6; var v: float = f.vida; ok(await ate(func(): return f.vida < v, 12), "tiro do cliente chega ao host"); ok(await ate(func(): return n.onibus.dono > 1, 25), "host vê o cliente no teto"); n.onibus.pedir_teto(true); ok(n.onibus.dono > 1, "só cabe um no teto"); ok(await ate(func(): return n.em_cena, 20), "katana passa no host"); ok(await ate(func(): return not n.em_cena, 16), "host volta da katana"); await esp.call(8.0); f._vem = -1; f._preparar_laser(); await esp.call(4.0); f.dano(99999); ok(n.onibus.acabou, "vitória"); await esp.call(7.5); print("FALHAS host: ", falhas); await esp.call(3.0); st.quit(falhas); return
	f._prox = 99.0; f._rua = 99.0; f.jogador = j; var v: float = f.vida
	for i in 3: mira.call(f.centro()); await st.process_frame; j._cad = 0; j.atirar(); await esp.call(.3)
	ok(f.vida < v, "tiro fere o gigante (%d)" % (v - f.vida)); await foto.call("tiro"); v = f.vida; mira.call(f.centro()); j.lancar(); ok(await ate(func(): return f.vida < v - 20, 6), "granada fere o gigante (%d)" % (v - f.vida))
	if Elenco.L[id].especial != "": v = f.vida; mira.call(f.centro()); await esp.call(.6); mira.call(f.centro()); j.especial(); ok(await ate(func(): return f.vida < v - 100, 18), "especial fere o gigante (%d)" % (v - f.vida)); await foto.call("especial"); await ate(func(): return not n.em_cena, 9); await esp.call(1.5)
	j.vida = 100.0; j.agachado = false; f._mudar(f.E.ATACAR); f._patada = false; await esp.call(.8); ok(j.vida < 100, "patada fere quem está atrás (%d)" % j.vida); await foto.call("patada"); j.vida = 100.0; j._agachar(); await esp.call(1.0); f._mudar(f.E.ATACAR); f._patada = false; await esp.call(.8); ok(j.vida == 100.0, "agachado escapa da patada"); j._agachar(); await esp.call(.6); f._mudar(f.E.CACAR); f._prox = 99.0
	n.onibus.nascer_mini(B + Vector3(2, 0, 20)); await esp.call(1.3); await foto.call("mini"); var k = n.minis[0] if n.minis.size() > 0 else null; ok(k != null, "mini corre na estrada"); ok(await ate(func(): return is_instance_valid(k) and k.rua < 0, 6), "mini pula para dentro"); ok(await ate(func(): return j.vida < 100, 8), "mini fere o jogador (%d)" % j.vida); await foto.call("mini2"); n.limpar_minis()
	j.vida = 100.0; f._vem = -1; f._z = 15.0; f._preparar_laser(); await esp.call(1.7); await foto.call("laser"); ok(f._laser.visible, "laser do gigante"); await esp.call(1.6); ok(j.vida < 100 and j.vida > 20, "laser fere sem matar (%d)" % j.vida); f._prox = 99.0; f._rua = 99.0
	if id in ["talao", "liro"]: ok(j.usos_cena >= 1, "uso continua contado no ônibus")
	n.limpar_minis(); f._mudar(f.E.JOGAR); f._jogou = false; await esp.call(.8); ok(not Rede.boletos.is_empty() or n.get_children().any(func(c): return c is Boleto), "gigante joga boletos"); ok(await ate(func(): return n.minis.size() > 0, 5), "boleto vira mini"); n.limpar_minis()
	j.reserva = 0; j.granadas = 0; for c in n.get_children(): if c is Interagivel and c.texto == "Pegar munição": c.acao.call(j)
	ok(j.reserva > 0 and j.granadas == 4, "munição do ônibus"); var tm := j.tem_metra as bool; for c in n.get_children(): if c is Interagivel and c.texto.contains("Metralhadora"): c.acao.call(j)
	ok(tm or j.tem_metra, "metralhadora no ônibus"); j.vida = 1.0; j.ferir(50, B); await esp.call(4.0); ok(not j.morto and absf(j.global_position.z - B.z) < 6, "morre e volta dentro do ônibus")
	j.vida = 1e6; f._prox = 99.0; f._rua = 99.0; var usar := func(t: String): for c in n.get_children(): if c is Interagivel and c.texto.contains(t): c.acao.call(j)
	usar.call("Subir"); await esp.call(.6); ok(j.global_position.y > 3.2 and n.onibus.dono == 1, "sobe no teto (y %.2f)" % j.global_position.y); await foto.call("teto"); j.velocity = Vector3(9, 0, 9); await esp.call(.6); ok(absf(j.global_position.x - B.x) < .8 and j.global_position.y > 3.2, "não cai do teto"); usar.call("Descer"); await esp.call(.5); ok(j.global_position.y < 1.2 and n.onibus.dono == 0, "desce do teto")
	usar.call("Subir"); await esp.call(.3); f._mudar(f.E.ATACAR); f._patada = false; v = j.vida; await esp.call(.8); ok(j.vida < v, "patada alcança o teto"); f._mudar(f.E.CACAR); f._prox = 99.0; n.onibus._tt = 5.0; j.vida = 1.0; j.ferir(50, B); await esp.call(4.0); ok(n.onibus.dono == 0 and j.global_position.y < 1.2, "morrer no teto libera a vaga"); j.vida = 1e6
	usar.call("Subir"); var t0 := Time.get_ticks_msec(); v = f.vida; ok(await ate(func(): return n.em_cena, 18), "katana começa"); var dt0 := (Time.get_ticks_msec() - t0) / 1000.0; ok(absf(dt0 - 15) < 1.0, "depois de %.1f s no teto" % dt0); for q in 30: await foto.call("kat%02d" % q); await esp.call(.3); if not n.em_cena: break
	ok(await ate(func(): return not n.em_cena, 14), "katana termina"); ok(f.vida < v * .75 and f.vida > 0, "katana fere sem matar (%d)" % (v - f.vida)); await esp.call(.5); ok(j.global_position.y < 1.2 and j.is_processing() and n.onibus.dono == 0, "volta para dentro do ônibus"); usar.call("Subir"); await esp.call(.2); ok(n.onibus.dono == 0, "teto fecha por um tempo")
	f._prox = 0.0; f._rua = 0.0; j.vida = 1e6; var es := {}; for i in 160: await esp.call(.1); es[f.estado] = true
	ok(es.size() >= 3, "gigante varia os ataques (%s)" % str(es.keys())); f.dano(99999); ok(f.estado == f.E.MORTO and n.onibus.acabou, "vitória"); await esp.call(1.0); await foto.call("morte"); await esp.call(8.0); await foto.call("fim"); ok(n.onibus.motos != null and n.em_cena, "começa a cutscene do China"); print("FALHAS ", falhas); st.quit(falhas)
