extends RefCounted
# Exploração, pistas, cápsula e libertação: --teste --explorar [--saida=pasta] (sozinho, --sala ou --entrar=...)
var falhas := 0; var saida := ""; var st: SceneTree; var n; var k := 0
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", "[host] " if Rede.host else ("[cliente] " if Rede.ativo else "[sozinho] "), t); falhas += 0 if c else 1
func esp(s: float): await st.create_timer(s).timeout
func ate(f: Callable, s: float) -> bool:
	var t := 0.0
	while t < s:
		if f.call(): return true
		await esp(.1); t += .1
	return f.call()
func foto(x: String) -> void:
	k += 1; if saida != "" and DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [saida, k, x])
func rodar(m) -> void:
	n = m; st = n.get_tree(); for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var j = n.jogador; j.vida = 1e6; var p: Pistas = n.pistas; var porta: Porta = n.portas[Pistas.PORTA]
	await esp(1.0); ok(not is_instance_valid(n.facef) and p and not p.solto, "começa sem o Facef"); ok(p._itens.size() == 4 or Rede.cliente(), "quatro pistas no mapa")
	if Rede.cliente():
		ok(await ate(func(): return "d1" in p.achadas, 60), "recebe a pista que o host já tinha achado"); ok(porta.trancada, "porta ainda trancada")
		p._itens.d2.acao.call(j); ok(await ate(func(): return "d2" in p.achadas, 5), "pega uma pista pelo host")
		ok(await ate(func(): return p.achadas.size() == 4 and not porta.trancada, 30), "porta destranca para o amigo também"); await esp(1.0); n.tanque.uso.acao.call(j) # é ele quem mexe
	else:
		porta.mover(true, j.global_position); ok(not porta.aberta, "a porta da caldeira começa trancada"); n.tanque.uso.acao.call(j); await esp(.2); ok(not p.cena, "sem pistas a cápsula não abre")
		for q in p._itens: var i: Vector3 = p._itens[q].global_position; ok(n.caminho(j.global_position, i).size() > 1, "dá para chegar na pista %s" % q); j.global_position = i + Vector3(0, .05, 1.0); j.rotation.y = 0; j._pitch = -.95; if saida: await esp(.6); await foto("pista_" + q)
		p._itens.d1.acao.call(j); await esp(.3); ok(p.achadas == ["d1"] and "pista" not in j.hud._leg.text, "achou a primeira")
		if Rede.ativo: ok(await ate(func(): return Rede.remotos.size() == 1, 60), "amigo entrou"); ok(await ate(func(): return "d2" in p.achadas, 10), "o amigo achou a segunda")
		else: p._itens.d2.acao.call(j)
		for q in ["d3", "d4"]: await esp(.3); p._itens[q].acao.call(j)
		await esp(.2); ok(not porta.trancada, "com as quatro a porta destranca"); porta.mover(true, j.global_position); ok(porta.aberta, "e abre")
		j.global_position = n.no_chao(Vector3(n._cx(23), 0, n._cz(37))); j.rotation.y = PI; await esp(1.0); ok(p._entrou and "câmara 13" in p._obj.text, "chegou ao laboratório: fala e objetivo novo")
		n.portas[Pistas.PORTA_CAMARA].mover(true, j.global_position); j.global_position = n.no_chao(Vector3(n._cx(17), 0, n._cz(39))); j._pitch = .05; await esp(1.0); await foto("camara"); ok(not is_instance_valid(n.facef), "ele ainda não apareceu"); j.global_position = n.tanque.global_position + Vector3(.2, .05, -2.9); await esp(.6); await foto("capsula"); ok(j._raio.get_collider() == n.tanque.uso, "a cápsula dá para examinar")
		if not Rede.ativo: n.tanque.uso.acao.call(j)
	ok(await ate(func(): return n.em_cena, 40), "a cutscene começa"); ok(not is_instance_valid(n.facef), "sem Facef durante a cena")
	if saida: while n.em_cena: await foto("cena"); await esp(.75)
	ok(await ate(func(): return not n.em_cena, 90), "a cutscene acaba"); await esp(.5 if not Rede.cliente() else 2.0); await foto("depois")
	ok(is_instance_valid(n.facef) and n.tanque.aberto and p.solto, "Facef solto e cápsula quebrada"); ok(n._sala_de(j.global_position) == 27 and absf(j.global_position.y + n.FUNDO) < .3, "todos na câmara (%s)" % j.global_position)
	if is_instance_valid(n.facef): ok(n.facef.global_position.distance_to(n.tanque.global_position) < 6 or Rede.cliente(), "ele nasce ao lado da cápsula"); ok(not Rede.cliente() or n.facef.alvo_rede != Vector3.INF, "o amigo vê o Facef")
	var v0: float = j.vida; await esp(6.0); if not Rede.ativo: ok(n.facef.estado != n.facef.E.PARADO or j.vida < v0, "ele vem atrás")
	await foto("caca"); print("FALHAS ", falhas); await esp(3.0 if Rede.host else 0.0); st.quit(falhas)
