extends RefCounted
# Teste: godot --path . res://cenas/ambiente.tscn -- --teste --personagem=apu --saida=/pasta
var falhas := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", t); falhas += 0 if c else 1
func rodar(n) -> void:
	var saida := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var st: SceneTree = n.get_tree(); var j = n.jogador; var id: String = Jogo.personagem
	var esp := func(s: float): await st.create_timer(s).timeout
	var foto := func(x: String): if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [saida, id, x])
	var ve := func(cx, cz, dx, dz, g, p): j.global_position = Vector3(n._cx(cx) + dx, .05, n._cz(cz) + dz); j.velocity = Vector3.ZERO; j.rotation.y = deg_to_rad(g); j._pitch = p
	var f = n.facef; f.set_physics_process(false)
	var por_f := func(cx, cz, dx, dz): f.global_position = Vector3(n._cx(cx) + dx, .05, n._cz(cz) + dz); f.look_at(Vector3(j.global_position.x, .05, j.global_position.z), Vector3.UP, true)
	await esp.call(.8); ok(j.is_on_floor(), id + " no chão"); ok(j.A == j.ARMAS["doze" if id == "liro" else "pistola"], "arma certa")
	# Metralhadora: troca, gira antes de atirar, rajada fere, recarrega e volta
	ve.call(2, 5, 0, .1, -90, -.03); por_f.call(5, 5, 0, .1); await esp.call(.3); j.trocar(); await esp.call(.2); ok(not j.pesada and j._troca < 0, "sem a metralhadora não troca")
	for q in n._pontos_metra(): var ca = n.caminho(j.global_position, q); ok(ca.size() > 0 and Vector2(ca[-1].x - q.x, ca[-1].z - q.z).length() < 1.6, "dá para chegar no item (%.1f m)" % Vector2(ca[-1].x - q.x, ca[-1].z - q.z).length())
	n.metra_item.acao.call(j); ok(j.tem_metra and not n.metra_item.visible, "acha a metralhadora"); await esp.call(1.0); ok(j.pesada and j._metra.visible and j.balas == 200, "empunha a metralhadora"); await foto.call("metra")
	var vm: float = f.vida; j._cad = 0; j.atirar(); ok(j.balas == 200, "não atira antes de girar os canos"); Input.action_press("atirar"); await esp.call(1.1); await foto.call("metra_tiro"); await esp.call(.25); await foto.call("metra_tiro2"); await esp.call(.65); var gastas: int = 200 - j.balas; var qm := Engine.get_frames_drawn(); await esp.call(1.0); print("  FPS atirando: ", Engine.get_frames_drawn() - qm); Input.action_release("atirar"); await foto.call("metra_brasa")
	ok(gastas > 16 and gastas < 34, "cadência da rajada (%d tiros)" % gastas); ok(f.vida < vm - 60, "rajada fere o Facef (%d)" % (vm - f.vida)); f.vida = f.VIDA; j._pitch = 0
	j.recarregar(); await esp.call(1.2); await foto.call("metra_recarga"); await esp.call(2.5); ok(j.balas == 200 and j.reserva < 400, "recarrega (%d / %d)" % [j.balas, j.reserva]); j.trocar(); await esp.call(1.0); ok(not j.pesada and j.balas == j.A.pente and j._leve.visible, "volta para a arma leve")
	# Pedaços: buraco onde bate, nacos voando, partes caindo conforme a vida
	ve.call(3, 5, 0, .1, -90, -.03); por_f.call(4, 5, .1, .1); await esp.call(.6); await foto.call("ped0"); var nf0: int = f.pedacos.furos.size(); ok(nf0 > 0, "rajada deixou buracos (%d)" % nf0)
	for i in 5: j._pitch = -.12 + i * .06; await st.process_frame; await st.process_frame; j.balas = 8; j._cad = 0; j._rec = -1.0; j._ads = 1.0; j.atirar(); await esp.call(.12); if i == 2: await foto.call("ped1")
	await esp.call(.5); ok(f.pedacos._soltos.size() > 4, "pedaços soltos (%d)" % f.pedacos._soltos.size()); j._pitch = -.05; await esp.call(.2); await foto.call("ped2")
	f.vida = f.VIDA * .3; f.pedacos.conferir(.3); ok(f.pedacos.caidas == 6, "perde chifre e braço"); await esp.call(.35); await foto.call("ped3"); await esp.call(1.0); j._pitch = -.35; await esp.call(.1); await foto.call("ped4"); f.vida = f.VIDA; j._pitch = 0; j.balas = j.A.pente; j._rec = -1.0
	# Granada
	ve.call(2, 5, 0, .1, -90, .02); por_f.call(5, 5, 0, .1); await esp.call(.2); var vg: float = f.vida; j.lancar(); await esp.call(.28); await foto.call("gran1"); await esp.call(.6); ok(j.granadas == 1, "gasta uma granada"); ok(is_equal_approx(f.vida, vg), "granada tem pavio"); await esp.call(2.1); await foto.call("gran2"); await esp.call(.5); ok(f.vida < vg - 60, "granada fere o Facef (%d)" % (vg - f.vida)); ok(j.vida == 100.0, "de longe não fere quem jogou"); f.vida = f.VIDA
	# Comida: cada um come o seu, recupera vida, e dá para recolher mais pela faculdade
	ve.call(1, 5, 0, .1, -90, -.05); j.vida = 40.0; j.kits = 1; await esp.call(.3); j.comer(); await esp.call(.4); await foto.call("comida"); await esp.call(1.7)
	ok(is_equal_approx(j.vida, 85.0) and j.kits == 0, "come %s e recupera vida (%d)" % [Elenco.L[id].comida, j.vida]); j.comer(); ok(j._comer < 0, "sem comida não come")
	await esp.call(3.0); ok(is_equal_approx(j.vida, 85.0), "vida não volta sozinha")
	var itens: Array = n.find_children("*", "Interagivel", true, false).filter(func(x): return x.texto.begins_with("Pegar: " + Elenco.L[id].comida)); ok(itens.size() == 20, "comidas espalhadas (%d)" % itens.size())
	if itens.size() > 0: itens[0].acao.call(j); ok(j.kits == 1 and not itens[0].visible, "recolhe comida")
	ok(is_equal_approx(j.hud._vida.value, j.vida) or absf(j.hud._vida.value - j.vida) < 2, "barra de vida acompanha (%d)" % j.hud._vida.value); j.vida = 100.0
	if id == "ceo":
		ve.call(3, 5, 0, .1, -90, -.12); por_f.call(8, 5, 0, .1); await esp.call(.3); j.especial(); await esp.call(1.7); await foto.call("mercado"); var tp: Array = n.bichos.map(func(x): return x.tipo); ok("touro" in tp and "urso" in tp, "invoca touro e urso %s" % [tp])
		for t in ["touro", "urso"]:
			var b = null
			for x in n.bichos: if x.tipo == t: b = x
			if b == null: ok(false, t + " existe"); continue
			ve.call(3, 5, 0, .1, -90, -.12); por_f.call(9, 5, 0, .1); b.global_position = j.global_position; b.rotation.y = j.rotation.y + PI; await st.physics_frame; j.montar_em(b); ok(j.montado == b, "monta no " + t); var p0: Vector3 = j.global_position
			Input.action_press("frente"); await esp.call(1.1); await foto.call(t); Input.action_release("frente"); var m: float = j.global_position.distance_to(p0); ok(m > 3.0, "%s anda (%.1f m em 1,1 s)" % [t, m]); await esp.call(.5)
			f.global_position = j.global_position - j.basis.z * (4.0 if t == "touro" else 1.8); f.velocity = Vector3.ZERO; j.rotation.y = deg_to_rad(-90); var v0: float = f.vida; j._cad_b = 0; j.atacar_montado(); await esp.call(.35); await foto.call(t + "_ataque"); await esp.call(.8); ok(f.vida < v0 - 90 and f.vida > v0 - 200, "%s fere o Facef uma vez (%d)" % [t, v0 - f.vida])
			j.desmontar(); await esp.call(.3); ok(j.montado == null and j.is_on_floor() and j._arma.visible, "desmonta do " + t)
		for b in n.bichos: b._t = b.duracao
		await esp.call(1.4); ok(n.bichos.is_empty() and n.find_children("*", "Bicho", true, false).is_empty(), "touro e urso somem no fim do tempo")
	if id == "china":
		ve.call(2, 5, 0, .1, -90, -.05); por_f.call(6, 5, 0, .1); await esp.call(.3); await foto.call("garrafa"); var v0: float = f.vida; j.especial(); await esp.call(1.0); await foto.call("livro"); await esp.call(.35); ok(n.bichos.size() == 1 and n.bichos[0].tipo == "bode", "livro invoca o Anti-FACEF")
		var t0 := Time.get_ticks_msec(); await esp.call(.5); await foto.call("bode")
		for i in 60: await esp.call(.1); if f.vida < v0: break
		await foto.call("bode_ataque"); ok(f.vida < v0, "Anti-FACEF ataca o Facef")
		while not n.bichos.is_empty() and Time.get_ticks_msec() - t0 < 15000: await esp.call(.1)
		var s := (Time.get_ticks_msec() - t0) / 1000.0 + .3; ok(absf(s - 10.0) < 1.0, "Anti-FACEF some em %.1f s, dano total %d" % [s, v0 - f.vida]); await esp.call(1.0)
		f.vida = f.VIDA; f.velocity = Vector3.ZERO; f._impacto = Vector3.ZERO
	if id == "liro":
		ve.call(2, 5, 0, .1, -90, 0); por_f.call(6, 5, 0, .1); f.vida = f.VIDA; j.especial(); ok(n.em_cena and j.usos_cena == 1, "helicóptero começa a cutscene")
		for k in 220: if n.em_cena: await esp.call(.1)
		ok(not n.em_cena and j.is_processing() and j.camera.current, "volta para o jogo"); ok(absf(f.vida - f.VIDA * .65) < 2, "helicóptero tira 35%% da vida (%d de %d)" % [f.vida, f.VIDA]); ok(j.recarga_esp > 60 and n.destruida, "helicóptero em recarga e lugar destruído"); ok(n.minis.is_empty(), "minis morrem"); j.usos_cena = 2; j.renascer(j.global_position); j.recarga_esp = 0; j.especial(); ok(j.usos_cena == 2 and not n.em_cena, "renascer não devolve o helicóptero"); j.usos_cena = 1; f.vida = f.VIDA
	if id == "talao":
		ve.call(2, 5, 0, .1, -90, 0); por_f.call(6, 5, 0, .1); f.vida = f.VIDA; j.especial(); ok(n.em_cena, "satélite começa a cutscene")
		for k in 40: await foto.call("sat%02d" % k); await esp.call(.4); if not n.em_cena: break
		for k in 120: if n.em_cena: await esp.call(.1)
		ok(not n.em_cena and j.is_processing() and j.camera.current, "volta para o jogo"); ok(absf(f.vida - f.VIDA * .5) < 2, "satélite tira metade da vida (%d de %d)" % [f.vida, f.VIDA]); ok(j.recarga_esp > 60, "satélite em recarga"); ok(j.usos_cena == 1, "gastou 1 de 2 satélites"); j.usos_cena = 2; j.recarga_esp = 0; j.especial(); ok(not n.em_cena, "terceiro satélite não sai"); j.renascer(j.global_position); j.especial(); ok(j.usos_cena == 2 and not n.em_cena, "renascer não devolve o satélite"); j.usos_cena = 1; j.recarga_esp = 80; ok(n.facef.irado, "Facef fica furioso depois do raio"); ok(n.destruida and is_instance_valid(n.ruina), "faculdade destruída"); ok(n.livre(Vector3(n._cx(2), 2.7, n._cz(5)), Vector3(n._cx(2), 2.7, n._cz(2))), "dá para ver por cima das paredes"); ok(not n.livre(Vector3(n._cx(4), .6, n._cz(5)), Vector3(n._cx(4), .6, n._cz(2))), "parede quebrada ainda barra o corpo"); f.vida = f.VIDA; f._mat.set_shader_parameter("ferida", 0.0)
		await foto.call("corredor")
		for v in [["sala101", 2, 2, 2.9, 3.0, 35, -.12], ["sala102", 6, 2, -2.6, 3.0, -30, -.12], ["lab", 10, 2, 1.2, 3.0, 15, -.12], ["biblioteca", 2, 8, 2.4, -2.9, 135, -.1], ["deposito", 6, 8, .6, -2.8, 185, -.1], ["auditorio", 10, 8, -2.6, -2.9, 210, -.12], ["armarios", 9, 5, 0, .2, 75, -.05]]: ve.call(v[1], v[2], v[3], v[4], v[5], v[6]); await esp.call(.45); await foto.call(v[0])
		var aberto := 0; for x in n._grade.region.size.x: for z in n._grade.region.size.y: aberto += 0 if n._grade.is_point_solid(Vector2i(x, z)) else 1
		var sem := 0; for c in [2, 6, 10]: for z in [2, 8]: if n.caminho(Vector3(n._cx(5), 0, n._cz(5)), Vector3(n._cx(c), 0, n._cz(z))).size() < 5: sem += 1
		ok(aberto > 900 and sem == 0, "Facef alcança todas as salas (%d células)" % aberto)
		# caça de verdade: solto numa sala, com a porta fechada
		ve.call(2, 5, 0, 0, -90, 0); f.global_position = Vector3(n._cx(6), .05, n._cz(2) + 2.6); f.set_physics_process(true); n.barulho(j.global_position, 60); var d0: float = f.global_position.distance_to(j.global_position); var mn := d0
		for i in 60: await esp.call(.15); mn = minf(mn, f.global_position.distance_to(j.global_position)); if i == 22: await foto.call("cacada"); if j.vida < 100: break
		ok(mn < 2.2, "Facef abre a porta e chega no jogador (%.1f m → %.1f m)" % [d0, mn]); ok(j.vida < 100, "Facef ataca"); await foto.call("ataque")
		j.vida = 100.0; j.morto = false; var tm := Time.get_ticks_msec(); f.vida = f.VIDA
		while not j.morto and Time.get_ticks_msec() - tm < 28000: await esp.call(.1)
		ok(j.morto and Time.get_ticks_msec() - tm > 9000, "mata alguém parado em %.0f s" % ((Time.get_ticks_msec() - tm) / 1000.0)); await esp.call(4.0); f = n.facef
		j.vida = 5; j.ferir(20, f.global_position); ok(j.morto, "jogador morre"); await esp.call(4.0); ok(not j.morto and j.vida == 100, "renasce"); f = n.facef
		f.dano_puro(5000); ok(f.estado == f.E.MORTO, "Facef morre")
	if "--fps" in OS.get_cmdline_user_args():
		for qual in [0, 1, 2]:
			Jogo.op.qualidade = qual; Jogo.aplicar(); var l := ""
			for v in [["corredor", 1, 5, 0, 0, -90], ["sala101", 2, 2, 2.9, 3, 35], ["biblioteca", 2, 8, 2.4, -2.9, 135], ["auditorio", 10, 8, -2.6, -2.9, 210]]:
				ve.call(v[1], v[2], v[3], v[4], v[5], -.1); await esp.call(.9); var q0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_msec(); await esp.call(1.6)
				l += "%s %.0f  " % [v[0], (Engine.get_frames_drawn() - q0) * 1000.0 / (Time.get_ticks_msec() - t0)]
			print("FPS ", Jogo.NOMES_Q[qual], ": ", l, " desenhos=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		st.quit(); return
	if id == "apu":
		ok(n.bujoes.size() == 9 and n.bujoes.all(func(b): return not b._foi and b.global_position.y > -.1), "bujões do cenário inteiros e no chão"); var bj = n.bujoes[0]; bj.explodir(); await esp.call(.3); ok(not is_instance_valid(bj) or bj._foi, "bujão do cenário ainda explode")
	if id == "positanga":
		# Laser e movimento sob tiro
		j.vida = 100.0; ve.call(2, 5, 0, .1, -90, 0); por_f.call(6, 5, 0, .1); f._mudar(f.E.CACAR); f._viu = 4.0; f._prox_laser = 0.0; f.vida = f.VIDA * .5; f.set_physics_process(true); await esp.call(.4); var pf: Vector3 = f.global_position
		for i in 5: f.levar_tiro(f.centro(), Vector3.LEFT, 1.0); await esp.call(.12)
		ok(f.global_position.distance_to(pf) > .8, "anda enquanto apanha (%.1f m em 0,6 s)" % f.global_position.distance_to(pf)); ok(f.estado != f.E.LASER, "com 40% de vida não solta laser")
		n.limpar_minis(); j.vida = 100.0; ve.call(1, 5, 0, .1, -90, 0); f.modo = f.M.CHAO; f._modo(f.M.CHAO); por_f.call(9, 5, 0, .1); f._prox_laser = 0.0; f._prox_boleto = 9.0; f.velocity = Vector3.ZERO; f._mudar(f.E.CACAR); f._viu = 4.0; f.vida = f.VIDA * .09; var ls := false
		for i in 40: await esp.call(.05); if f.estado == f.E.LASER: ls = true; break
		ok(ls, "abaixo de 10% prepara o laser"); await esp.call(.5); await foto.call("laser0"); ok(j.vida == 100.0, "a carga não fere"); await esp.call(.8); ok(f._laser.visible, "feixe aparece"); await foto.call("laser1"); await esp.call(.5); await foto.call("laser2"); await esp.call(1.0); ok(j.vida < 100 and j.vida > 25, "laser fere sem matar de uma vez (%d)" % j.vida)
		f.set_physics_process(false); f._laser.apagar(); f._mudar(f.E.CACAR); f.vida = f.VIDA; j.vida = 100.0
		ve.call(2, 5, 0, .1, -90, -.02); por_f.call(5, 5, .6, .1); await esp.call(.2); var v0: float = f.vida; j.especial(); await esp.call(.62); await foto.call("carga"); await esp.call(.4); await foto.call("raio"); await esp.call(1.1); await foto.call("fim"); ok(f.vida < v0 - 200, "raio do joia fere o Facef (%d)" % (v0 - f.vida)); ok(j.recarga_esp > 5, "especial em recarga")
	if id == "liro":
		ve.call(2, 5, 0, .1, -90, -.03); por_f.call(5, 5, 0, .1); await esp.call(.3); await foto.call("doze"); Input.action_press("mirar"); await esp.call(.4); await foto.call("mira"); var v0: float = f.vida; j.atirar(); await st.process_frame; await st.process_frame; await foto.call("tiro"); await esp.call(.12); await foto.call("tiro2"); ok(f.vida < v0 - 90, "escopeta fere (%d)" % (v0 - f.vida)); await esp.call(.55); await foto.call("bombeia"); ok(j.balas == 7, "tubo de 8"); Input.action_release("mirar")
	if id == "china":
		# Fase do teto: só abaixo de 50%
		j.vida = 1e6; ve.call(1, 5, 0, .1, -90, .12); f.global_position = Vector3(n._cx(9), .05, n._cz(5)); f._mudar(f.E.CACAR); f._viu = 4.0; f._prox_subida = 0.0; f.set_physics_process(true); f.vida = f.VIDA * .6
		var subiu := false; for i in 8: await esp.call(.1); subiu = subiu or f.modo != f.M.CHAO
		ok(not subiu, "com 60% de vida não escala"); ok(n.minis.is_empty(), "com 60% não joga boleto")
		f.global_position = Vector3(n._cx(9), .05, n._cz(5)); f._mudar(f.E.CACAR); f._viu = 4.0; f.vida = f.VIDA * .45; f._prox_subida = 0.0; var parede := false; var teto := false; var caiu := false; var dano0: float = j.vida
		for i in 90:
			await esp.call(.05)
			if f.modo == f.M.PAREDE and not parede: parede = true; await esp.call(.35); await foto.call("parede")
			if f.modo == f.M.TETO and not teto: teto = true; await esp.call(.45); await foto.call("teto")
			if teto and f.modo == f.M.CHAO: caiu = true; await foto.call("queda"); break
		ok(parede, "sobe na parede"); ok(teto, "anda no teto"); ok(caiu and f.global_position.y < .2 and absf(f.rotation.x) < .1, "cai de pé perto do jogador (%.1f m)" % f.global_position.distance_to(j.global_position)); ok(n.minis.is_empty(), "com 45% ainda não joga boleto")
		await esp.call(1.0); ok(j.vida < dano0, "ataca ao cair")
		# Boletos: só abaixo de 25%
		f._prox_subida = 99.0; f._mudar(f.E.CACAR); f._viu = 4.0; f.global_position = Vector3(n._cx(5), .05, n._cz(5)); f.vida = f.VIDA * .2; f._prox_boleto = 0.0; var bol := 0; var mini := 0
		for i in 60:
			await esp.call(.05); var q = n.get_children().filter(func(c): return c is Boleto).size()
			if q > 0 and bol == 0: bol = q; await esp.call(.22); await foto.call("boleto")
			mini = maxi(mini, n.minis.size()); if mini > 1: break
		f.set_physics_process(false); f.global_position = Vector3(n._cx(9), .05, n._cz(5)); await esp.call(.25); await foto.call("minis"); ok(bol > 0, "joga boletos (%d)" % bol); ok(mini > 0, "boletos viram minidemônios (%d)" % mini)
		var k = n.minis[0] if n.minis.size() > 0 else null
		if k: k.levar_tiro(k.global_position + Vector3.UP * .5, Vector3.RIGHT); k.levar_tiro(k.global_position + Vector3.UP * .5, Vector3.RIGHT); ok(not n.minis.has(k), "minidemônio morre com 2 tiros")
		await esp.call(12.5); ok(n.minis.is_empty(), "vida curta: somem sozinhos em 12 s")
		n.jogar_boleto(j.global_position + Vector3(3, 2, 0), j.global_position + Vector3(2, 0, 0)); await st.process_frame; for c in n.get_children(): if c is Boleto: c.levar_tiro(c.global_position, Vector3.UP)
		await esp.call(1.6); ok(n.minis.is_empty(), "atirar no boleto evita o minidemônio"); f.vida = 10.0; f.dano(50); ok(f.estado == f.E.MORTO, "Facef morre")
	print("FALHAS ", id, ": ", falhas); st.quit(falhas)
