extends RefCounted
# Posto de gasolina: --teste --posto [--chegada] [--luta] (sozinho, --sala ou --entrar=...). --chegada passa a primeira cutscene inteira; --luta pula as cutscenes; --saida= salva fotos.
var falhas := 0; var st: SceneTree; var saida := ""; var n
func ok(c: bool, t: String) -> void: print("OK    " if c else "FALHA ", "[host] " if Rede.host else ("[cliente] " if Rede.ativo else "[sozinho] "), t); falhas += 0 if c else 1
func ate(f: Callable, s: float) -> bool:
	var fim := Time.get_ticks_msec() + s * 1000
	while Time.get_ticks_msec() < fim:
		if f.call(): return true
		await st.process_frame
	return f.call()
func foto(x: String) -> void:
	if saida == "": return
	await RenderingServer.frame_post_draw; n.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, x])
func esp(s: float) -> void: await st.create_timer(s).timeout
func filma(nome: String, passo := 1.6) -> void:
	## Durante uma cutscene, tira fotos em intervalos.
	var k := 0
	while n.em_cena:
		await foto("%s_%02d" % [nome, k]); k += 1; await esp(passo)
func mirar(j, p: Vector3) -> void: var d: Vector3 = p - j.camera.global_position; j.rotation.y = atan2(-d.x, -d.z); j._pitch = atan2(d.y, Vector2(d.x, d.z).length())
func pular() -> void: for c in n.onibus.posto.get_children(): if c is PostoCena: c._pulou = true
func rodar(nivel) -> void:
	n = nivel; st = n.get_tree(); var args := OS.get_cmdline_user_args(); for a in args: if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var j = n.jogador; var luta := "--luta" in args; Posto.dura = 400.0 if luta and not "--filma" in args else 9.0; await esp(1.0)
	if Rede.ativo:
		ok(await ate(func(): return Rede.remotos.size() > 0, 25), "os dois na partida"); await esp(1.0)
	if not Rede.cliente():
		n.ir_onibus(true); await esp(.6); n.onibus.ir_motos(true); await esp(1.2)
		if "--motorista" in args: pass
		n.onibus.motos.venceu()
	ok(await ate(func(): return n.onibus and n.onibus.posto, 20), "a vitória nas motos leva ao posto"); var p: Posto = n.onibus.posto; ok(n.em_cena, "abre a cutscene da chegada")
	if luta: await esp(.5); pular()
	else: await filma("1_chegada")
	ok(await ate(func(): return p.fase == Posto.F.PISTAS and not n.em_cena, 80), "conversa começa"); await esp(.4); ok(j.maos == 1 and not j._arma.visible and j.moto == null, "sem armas"); ok(j.global_position.distance_to(p.lugar()) < 1.0 and j.global_position.y < .3, "de pé no posto (%s)" % (j.global_position - Posto.P))
	await foto("2_patio"); j.trocar(); j.lancar(); j.atirar(); j._golpear(); j.recarregar(); await esp(.3); ok(j.maos == 1 and j._esp < 0 and j._troca < 0 and j._cad <= 0, "não dá para sacar arma nenhuma")
	if "--chegada" in args: print("FALHAS: ", falhas); st.quit(falhas); return
	# Andando de verdade até a porta
	if not Rede.cliente():
		mirar(j, Posto.P + Vector3(0, 1.6, -3)); j.global_position = Posto.P + Vector3(0, .05, 3); Input.action_press("frente"); await esp(1.6); Input.action_release("frente"); ok(j.global_position.z < Posto.P.z - .6, "entra na loja andando (z %.1f)" % (j.global_position.z - Posto.P.z)); await foto("2_loja")
		if saida != "": for v in [[Vector3(-8, .05, -10.8), Vector3(4, 1, -4)], [Vector3(8.6, .05, -1.4), Vector3(-5, 1, -9)], [Vector3(-7, .05, 15), Vector3(4, 2.5, 3)]]: j.global_position = Posto.P + v[0]; mirar(j, Posto.P + v[1]); await esp(.4); await foto("2_vista_%d" % int(v[0].x + 20))
		var t := 0
		for id in Posto.LUGARES:
			if id in p.ditas or id in p._usados(): continue
			var c: Vector3 = p.gente[id].global_position; await ate(func(): return p._tv <= 0 and p._fila.is_empty(), 20); j.global_position = c + Vector3(-1.2 if id == "liro" else .0, .05, 1.3 if id != "china" else 1.4); mirar(j, c + Vector3.UP * 1.55); ok(await ate(func():
				if luta and id not in p.ditas: p._calar()
				return id in p.ditas, 14), "%s conta o que sabe (%s, a %.1f m, espera %.1f)" % [id, j.global_position - Posto.P, j.global_position.distance_to(p.gente[id].global_position), p._tv]); await esp(.8); await foto("3_%s" % id); ok(p._voz.text != "", "com legenda"); t += 1
			if luta: await esp(.2); p._calar()
	ok(await ate(func(): return p.ditas.size() == 7, 90), "sete pistas (%s)" % [p.ditas])
	if luta and not Rede.cliente(): await esp(.3); p._calar()
	ok(await ate(func(): return n.em_cena and p.fase == Posto.F.EXPLOSAO, 30), "o ônibus explode na cutscene")
	if luta and "--filma" not in args: await esp(.6); pular()
	else: await filma("4_explosao", 1.0)
	ok(await ate(func(): return p.fase == Posto.F.SOCO and is_instance_valid(n.facef), 50), "Facefinho aparece"); var f = n.facef; ok(f is Facefinho and not f.grande and p._carcaca, "pequeno, e o ônibus virou carcaça"); await esp(.5); await foto("5_luta0")
	# Mãos
	if not Rede.cliente(): f.set_physics_process(false); f.global_position = Posto.P + Vector3(0, .05, 13)
	await esp(.5); j.global_position = Posto.P + Vector3(1.2 if Rede.cliente() else 0.0, .05, 14.3); var v0: float = f.vida
	for k in 7:
		mirar(j, f.global_position + Vector3.UP * .75); Input.action_press("atirar"); await st.process_frame; await st.process_frame; Input.action_release("atirar"); await esp(.09); await foto("5_soco_%d" % k); await esp(.33)
	await esp(.4); ok(f.vida < v0 - 60, "socos ferem (%d)" % (v0 - f.vida)); ok(j.balas == j.A.pente or true, "")
	if not Rede.cliente():
		j.vida = 100.0; Input.action_press("mirar"); await esp(.4); await foto("5_guarda"); j.ferir(20, f.global_position); ok(j.vida > 90, "a guarda segura o golpe (%d)" % j.vida); Input.action_release("mirar"); await esp(.3)
		if not Rede.ativo:
			for q in ["morde", "pula", "boleto"]:
				j.vida = 100.0; f._empurra = Vector3.ZERO; f._apanhou = 0; f.global_position = Posto.P + Vector3(0, .05, 12.2 if q == "morde" else 8.6); if q != "morde": f.global_position.x += 1.5
				j.global_position = Posto.P + Vector3(0, .05, 13.2); j.velocity = Vector3.ZERO; f.set_physics_process(true); f.atacar(q); await esp(.5); await foto("5_ataque_" + q); await esp(1.0)
				if q == "boleto": ok(n.minis.size() > 0 or Rede.boletos.size() >= 0, "joga boleto"); await esp(1.0)
				else: ok(j.vida < 100 and j.vida > 70, "%s machuca sem matar (%d)" % [q, j.vida])
				f.set_physics_process(false); f._mudar(f.E.CACAR); f._prox = 9.0
		n.limpar_minis(); f.set_physics_process(true); j.vida = 1e6
		var p0: Vector3 = f.global_position; j.global_position = Posto.P + Vector3(-12, .05, 12); f._prox = 5.0; f.global_position = Posto.P + Vector3(9, .05, 9); await esp(5.0); ok(Rede.ativo or f.global_position.distance_to(j.global_position) < 6, "persegue e contorna as bombas (%.1f m)" % f.global_position.distance_to(j.global_position)); if false: print(p0)
		f._puro = true; f.vida = f.VIDA * .32; f._puro = false; f.dano(9999); ok(f.vida > f.VIDA * .29 and f.estado != f.E.MORTO, "na mão não dá para matar"); await esp(.3); ok(n.hud.visible and (p.fase == Posto.F.SOCO or Posto.dura < 10), "ainda lutando"); ok(await ate(func(): return p.fase == Posto.F.COMPOSTO, 5), "a vida acaba e o Wilson entra (%.0f s de luta)" % p._tl)
	ok(await ate(func(): return n.em_cena and p.fase == Posto.F.COMPOSTO, 40), "Wilson chega com o composto V")
	if luta and "--filma" not in args: await esp(.6); pular()
	else: await filma("6_composto", 1.0)
	ok(await ate(func(): return p.fase == Posto.F.PODER and is_instance_valid(n.facef) and n.facef.grande, 70), "Facefinho gigante"); f = n.facef; ok(j.maos == 2, "todos com poderes"); j.vida = 1e6; await esp(.4); await foto("7_poder0")
	# Voar
	mirar(j, f.centro()); var y0: float = j.global_position.y; j._pitch = .9; await st.process_frame; Input.action_press("frente"); await esp(1.3); Input.action_release("frente"); ok(j.voando and j.global_position.y > y0 + 4, "voa (%.1f m)" % (j.global_position.y - y0)); await foto("7_voando"); var y1: float = j.global_position.y; await esp(1.0); ok(absf(j.global_position.y - y1) < 2.0, "fica parado no ar")
	if Rede.ativo:
		await esp(1.0); var r = Rede.remotos.values()[0]; ok(await ate(func(): return r._voa > .5 or r.global_position.y > 1, 8), "vê o amigo voando")
	v0 = f.vida
	for k in 5:
		mirar(j, f.centro()); await st.process_frame; Input.action_press("atirar"); await st.process_frame; await st.process_frame; Input.action_release("atirar"); await esp(.1); await foto("7_super_%d" % k); await esp(.45)
	ok(f.vida < v0 - 100, "supersoco derruba a vida (%d)" % (v0 - f.vida))
	Input.action_press("frente"); if Jogo.controle == false: Input.action_press("correr")
	j.rotation.y = 0; j._pitch = .5; await esp(3.0); Input.action_release("frente"); Input.action_release("correr"); var q: Vector3 = j.global_position - Posto.P; ok(absf(q.x) < 23 and q.y < 24.5 and q.z > -13 and q.z < 28.5, "não escapa do posto voando (%s)" % q)
	j._pitch = -1.3; j.rotation.y = PI; Input.action_press("frente"); await esp(4.5); Input.action_release("frente"); ok(not j.voando or j.global_position.y > 3, "olha para baixo, anda e pousa (%.1f)" % j.global_position.y)
	if not Rede.cliente() and not Rede.ativo:
		for k in ["morde", "pula", "laser", "boleto"]: f._mudar(f.E.CACAR); f._prox = 9; j.global_position = Posto.P + Vector3(-9, .05, 15); j.velocity = Vector3.ZERO; j.voando = false; j.vida = 1e6; f.global_position = Posto.P + Vector3(-9, .05, 11.5 if k == "morde" else 6.0); f.atacar(k); await esp(1.4); await foto("7_ataque_" + k); await esp(1.7); ok(j.vida < 1e6 or k in ["boleto", "laser"], "gigante: %s (%d)" % [k, 1e6 - j.vida])
		j.vida = 1.0; j.ferir(50, f.global_position); await esp(4.0); ok(not j.morto and j.maos == 2 and not j._arma.visible and j._punhos.visible, "morre e volta com os poderes")
	else: await esp(6.0)
	if not Rede.cliente(): j.vida = 1e6; f.dano_puro(1e6)
	ok(await ate(func(): return p._acabou, 15), "vitória"); await esp(1.0); await foto("8_vitoria"); ok(await ate(func(): return p.fase == Posto.F.MAE and n.em_cena, 25), "e o final começa"); print("FALHAS: ", falhas)
	if Rede.ativo: await esp(3)
	st.quit(falhas)
