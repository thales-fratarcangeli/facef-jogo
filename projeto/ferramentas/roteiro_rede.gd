extends RefCounted
# Teste em rede: um processo com --sala e outro com --entrar=ws://127.0.0.1:27455
var falhas := 0; var st: SceneTree
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", "[host] " if Rede.host else "[cliente] ", t); falhas += 0 if c else 1
func ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + s * 1000
	while Time.get_ticks_msec() < fim:
		if f.call(): return true
		await st.process_frame
	return f.call()
func rodar(n) -> void:
	st = n.get_tree()
	if Rede.host: await _host(n)
	else: await _cliente(n)
	print("FALHAS ", "host" if Rede.host else "cliente", ": ", falhas); st.quit(falhas)
func _esp(s: float): await st.create_timer(s).timeout
func _host(n) -> void:
	var j = n.jogador; var f = n.facef; f.set_physics_process(false); var y := .05
	j.global_position = Vector3(n._cx(1), y, n._cz(5) + .5); j.rotation.y = -PI / 2
	f.global_position = Vector3(n._cx(6), y, n._cz(5)); f.rotation.y = -PI / 2
	ok(await ate(func(): return Rede.remotos.size() == 1, 30), "cliente entrou")
	if Rede.remotos.is_empty(): return
	var r = Rede.remotos.values()[0]; print("  personagem do cliente: ", r.id)
	if r.id == "apu": ok(await ate(func(): return n.em_cena, 40), "protesto do cliente passa no host")
	if r.id in ["china", "positanga"]: ok(await ate(func(): return n.em_cena, 40), "especial do cliente passa no host")
	if r.id == "ceo": ok(await ate(func(): return n.fantoches.any(func(b): return b is Bicho), 25), "host vê os bichos invocados")
	ok(await ate(func(): return n.portas[0].aberta, 60), "porta aberta pelo cliente abre no host"); ok(f.vida < f.VIDA, "Facef do host ferido (%d)" % f.vida); ok(f.pedacos.furos.size() > 0, "host vê os buracos (%d)" % f.pedacos.furos.size())
	await _esp(1.0); f.vida = f.VIDA; f.global_position = r.global_position + Vector3(3, 0, 0); j.global_position = Vector3(n._cx(1), y, n._cz(5)); f._mudar(f.E.CACAR); f._viu = 4; f.set_physics_process(true)
	ok(await ate(func(): return r.vida < 100, 8), "Facef escolhe e fere o cliente"); ok(f.jogador == r, "alvo é o cliente"); f.set_physics_process(false); f.global_position = Vector3(n._cx(9), y, n._cz(5))
	await _esp(1.5); n.nascer_mini(Vector3(n._cx(6), y, n._cz(5))); n.nascer_mini(Vector3(n._cx(6), y, n._cz(5) + .7)); ok(n.minis.size() == 2, "dois minis")
	ok(await ate(func(): return n.minis.size() == 1, 8), "cliente mata um mini"); n.limpar_minis(); await _esp(1.0)
	n.jogar_boleto(Vector3(n._cx(6), 2, n._cz(5)), Vector3(n._cx(4), 0, n._cz(5))); ok(await ate(func(): return Rede.boletos.is_empty(), 3), "cliente destrói o boleto"); await _esp(1.5); ok(n.minis.is_empty(), "sem mini depois do boleto destruído")
	j.global_position = Vector3(n._cx(1), y, n._cz(5)); f.vida = f.VIDA * .09; f.pedacos.conferir(.09); f.global_position = Vector3(n._cx(8), y, n._cz(5)); f._mudar(f.E.CACAR); f._viu = 4.0; f._prox_laser = 0.0; f._prox_boleto = 99.0; f._tz = 0.0; f.set_physics_process(true)
	ok(await ate(func(): return f.estado == f.E.LASER, 6), "Facef prepara o laser"); await _esp(3.2); f.vida = f.VIDA
	f.set_physics_process(true); f.dano_puro(5000); ok(f.estado == f.E.MORTO, "Facef morre"); await _esp(3.0); n.nascer_facef(); await _esp(2.5)
func _cliente(n) -> void:
	var j = n.jogador; var saida := ""; var id: String = Jogo.personagem
	for a in OS.get_cmdline_user_args(): if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var foto := func(x: String): if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/rede_%s_%s.png" % [saida, id, x])
	ok(await ate(func(): return Rede.remotos.size() == 1, 20), "vê o host")
	if Rede.remotos.is_empty(): return
	var r = Rede.remotos.values()[0]; var f = n.facef; ok(f.fantoche, "Facef é comandado pelo host")
	ok(await ate(func(): return f.global_position.distance_to(Vector3(n._cx(6), .05, n._cz(5))) < .3, 5), "Facef na posição do host")
	ok(await ate(func(): return r.global_position.distance_to(Vector3(n._cx(1), .05, n._cz(5) + .5)) < .3, 5), "corpo do host na posição certa")
	j.global_position = Vector3(n._cx(4), .05, n._cz(5)); j.rotation.y = PI / 2; j._pitch = -.05; await _esp(.8); await foto.call("amigo")
	j.global_position = Vector3(n._cx(2), .05, n._cz(5)); j.rotation.y = -PI / 2; j._pitch = -.05; await _esp(.5); var v: float = f.vida
	for i in 3: j._ads = 1.0; j._cad = 0; j.atirar(); await _esp(.3)
	ok(await ate(func(): return f.vida < v, 2), "tiro do cliente fere o Facef (%d)" % (v - f.vida)); v = f.vida
	j.tem_metra = true; j.trocar(); await _esp(1.0); j._pitch = -.05; Input.action_press("atirar"); await _esp(1.6); Input.action_release("atirar"); ok(j.pesada and await ate(func(): return f.vida < v - 30, 2), "metralhadora do cliente fere o Facef (%d)" % (v - f.vida)); j.trocar(); await _esp(1.0); v = f.vida
	j.tem_katana = true; j._sacar("katana"); j.global_position = f.global_position + Vector3(-1.5, 0, 0); j._pitch = -.1; await _esp(.6); v = f.vida; j._golpear(); ok(j.espada and await ate(func(): return f.vida < v - 30, 3), "katana do cliente fere o Facef (%d)" % (v - f.vida)); await _esp(.6); j._sacar("leve"); v = f.vida; j.global_position = Vector3(n._cx(2), .05, n._cz(5)); await _esp(.3)
	j.global_position.x = n._cx(3); j._pitch = .02; await _esp(.3); j.lancar(); ok(await ate(func(): return f.vida < v - 60, 5), "granada do cliente fere o Facef (%d)" % (v - f.vida)); ok(f.pedacos.furos.size() > 0, "buracos no corpo (%d)" % f.pedacos.furos.size()); await _esp(.5); v = f.vida; j.global_position.x = n._cx(2)
	if Elenco.L[id].especial != "":
		if id == "positanga": j.global_position.x = n._cx(4)
		j.especial(); await _esp(1.2); await foto.call("especial")
	if id == "talao": ok(n.em_cena, "satélite passa no cliente"); ok(await ate(func(): return f.vida < v - 900, 18), "satélite do cliente fere o Facef (%d)" % (v - f.vida)); ok(await ate(func(): return not n.em_cena, 6), "cliente volta ao jogo")
	if id == "liro": ok(n.em_cena, "helicóptero passa no cliente"); ok(await ate(func(): return f.vida < v - 500, 16), "helicóptero do cliente fere o Facef (%d)" % (v - f.vida)); ok(await ate(func(): return not n.em_cena, 9), "cliente volta ao jogo")
	if id == "apu": ok(n.em_cena, "protesto passa no cliente"); ok(await ate(func(): return f.vida < v * .65, 25), "protesto do cliente tira 40%% (%d para %d)" % [v, f.vida]); ok(await ate(func(): return not n.em_cena, 8), "cliente volta ao jogo")
	if id in ["positanga", "china"]: ok(n.em_cena, "especial passa no cliente"); ok(await ate(func(): return f.vida < v * .62, 34), "especial do cliente fere o Facef (%d para %d)" % [v, f.vida]); ok(await ate(func(): return not n.em_cena, 12), "cliente volta ao jogo"); ok(f.visible and not f.has_meta("lugar"), "Facef de volta ao lugar no cliente")
	if id == "ceo":
		var t = n.bichos[0]; t.global_position = j.global_position; t.rotation.y = j.rotation.y + PI; await st.physics_frame; j.montar_em(t); j._cad_b = 0; await _esp(.3); j.global_position.x = n._cx(5) - .5; j.atacar_montado(); ok(await ate(func(): return f.vida < v - 100, 3), "touro do cliente fere o Facef (%d)" % (v - f.vida)); j.desmontar()
	j.global_position = Vector3(n._cx(3), .05, n._cz(5)); j.rotation.y = -PI / 2; j.vida = 100; n.portas[0].mover(true, j.global_position)
	ok(await ate(func(): return j.vida < 100, 12), "cliente leva dano do Facef (%d)" % j.vida); await foto.call("ataque"); await _esp(.5); j.vida = 1e5
	ok(await ate(func(): return n.minis.size() == 2, 8), "minis aparecem no cliente"); await _esp(.4); if n.minis.size() > 0: n.minis[0].dano(100)
	ok(await ate(func(): return n.minis.is_empty(), 6), "minis somem no cliente")
	ok(await ate(func(): return not Rede.boletos.is_empty(), 8), "boleto aparece no cliente"); for b in Rede.boletos.values(): if is_instance_valid(b): b.levar_tiro(b.global_position, Vector3.UP)
	f = n.facef; ok(await ate(func(): return f._laser.visible, 16), "laser aparece no cliente"); await foto.call("laser")
	f = n.facef; ok(await ate(func(): return f.estado == f.E.MORTO, 8), "vê o Facef morrer"); ok(await ate(func(): return is_instance_valid(n.facef) and n.facef.estado != n.facef.E.MORTO, 8), "vê o Facef renascer")
	ok(await ate(func(): return not Rede.ativo and Rede.aviso != "", 12), "avisa quando o host sai: " + Rede.aviso)
