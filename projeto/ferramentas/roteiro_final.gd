extends "res://ferramentas/roteiro_posto.gd"
# O final: --teste --posto --final [--filma] [--entra=queda] (sozinho, --sala ou --entrar=...)
func rodar(nivel) -> void:
	n = nivel; st = n.get_tree(); var args := OS.get_cmdline_user_args(); for a in args: if a.begins_with("--saida="): saida = a.get_slice("=", 1)
	var j = n.jogador; var filmar := "--filma" in args; Posto.dura_tita = 24.0; await esp(1.0)
	if Rede.ativo: ok(await ate(func(): return Rede.remotos.size() > 0, 25), "os dois na partida"); await esp(1.0)
	if not Rede.cliente(): n.ir_onibus(true); await esp(.6); n.onibus.ir_motos(true); await esp(1.0); n.onibus.ir_posto(true, Posto.F.PODER); await esp(1.0)
	ok(await ate(func(): return n.onibus and n.onibus.posto and n.onibus.posto.fase == Posto.F.PODER and not n.em_cena, 25), "no posto"); var p = n.onibus.posto; await esp(.5)
	if not Rede.cliente(): n.facef.dano_puro(1e6)
	ok(await ate(func(): return p.fase == Posto.F.MAE and n.em_cena, 25), "o Facef original aparece"); p._acabou = true
	if "--queda" in args and not Rede.ativo: pular(); await ate(func(): return p.fase == Posto.F.TITA, 20); Posto.dura_tita = .1
	elif filmar: await filma("1_mae", .9)
	elif not Rede.ativo: await esp(.8); pular()
	ok(await ate(func(): return p.fase == Posto.F.TITA and n.facef is Tita and not n.em_cena, 45), "luta no espaço")
	if "--queda" not in args:
		var f: Tita = n.facef; j.vida = 1e6; await esp(.5); await foto("2_tita0"); ok(j.voando and j.maos == 2 and j.camera.far > 2000, "voando no espaço")
		var z: float = j.global_position.z; mirar(j, f.cabeca()); Input.action_press("frente"); if not Jogo.controle: Input.action_press("correr")
		await ate(func(): return j.global_position.z - Espaco.C.z < -20 and j.velocity.length() < 3, 7); Input.action_release("frente"); Input.action_release("correr"); ok(j.global_position.z < z - 20, "chega no rosto (%.0f m)" % (z - j.global_position.z)); await foto("2_tita1")
		for k in 3: mirar(j, f.cabeca()); await st.process_frame; Input.action_press("atirar"); await esp(.05); Input.action_release("atirar"); await esp(.2); await foto("2_soco%d" % k); await esp(.35)
		ok(f.golpes > 0, "os socos acertam (%d)" % f.golpes); ok(f.vida == f.VIDA and f.estado != f.E.MORTO, "e não tiram vida nenhuma")
		if not Rede.cliente():
			var v: float = j.vida; f._prox_raio = 99.0; f.atirar(j.global_position + Vector3.UP); if Rede.ativo: Rede.r_tita_raio.rpc(j.global_position + Vector3.UP)
			await esp(1.3); await foto("2_raio"); ok(j.vida < v, "o raio machuca quem fica parado")
		j.global_position += Vector3(900, 0, 0); await esp(.2); ok(absf(j.global_position.x - Espaco.C.x) < 50, "não foge da arena"); Posto.dura_tita = .1
	ok(await ate(func(): return p.fase == Posto.F.QUEDA and n.em_cena, 25), "tudo dá errado")
	var fz = null; for c in p.get_children(): if c is FinalCena: fz = c
	for passo in [1, 2]:
		if filmar:
			var k := 0
			while not (fz._pede.visible and p._pede == passo): await foto("3_%d_%02d" % [passo, k]); k += 1; await esp(.9)
		else:
			await esp(.5); if not Rede.ativo: pular()
		ok(await ate(func(): return is_instance_valid(fz) and fz._pede.visible and p._pede == passo, 60), "pede para todos apertarem (%d)" % passo); await esp(.6)
		if Rede.cliente(): await esp(3.5 if passo == 1 else .8) # o host mede antes que sozinho não basta
		elif Rede.ativo and passo == 1: Input.action_press("atirar"); await esp(1.0); ok(p.passo < 1 and p._quantos == 1, "sozinho não basta: espera o amigo")
		Input.action_press("atirar"); if not Rede.ativo: await esp(.5); await foto("3_%d_aperta" % passo)
		ok(await ate(func(): return p.passo >= passo, 25), "todos juntos (%d)" % passo); await ate(func(): return not fz._pede.visible, 3); Input.action_release("atirar")
	if filmar:
		var k := 0
		while p.fase != Posto.F.FIM and k < 90: await foto("4_%02d" % k); k += 1; await esp(.45)
	else: await esp(1.0); if not Rede.ativo: pular()
	ok(await ate(func(): return p.fase == Posto.F.FIM, 70), "formatura"); ok(await ate(func(): return n.onibus._titulo.modulate.a > .9 and "FORMADOS" in n.onibus._titulo.text, 10), "tela final"); await foto("5_formados"); ok(await ate(func(): return "OUTRA UNIDADE" in n.onibus._titulo.text and n.onibus._titulo.modulate.a > .9, 14), "mensagem depois dos créditos"); await foto("5_mensagem")
	ok(not is_instance_valid(p.espaco) and n.amb.fog_enabled, "o céu volta ao normal"); print("FALHAS: ", falhas); if Rede.ativo: await esp(3)
	st.quit(falhas)
