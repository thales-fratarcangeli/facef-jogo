extends Node
## Autoload: partida em rede. Quem cria a sala comanda o Facef, minis, boletos e bujões;
## cada jogador comanda o próprio corpo e os bichos que invoca.
signal falhou(motivo: String)
signal conectou
static var PORTA := _porta() # --porta= só nos testes
static func _porta() -> int:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--porta=") and "--teste" in OS.get_cmdline_user_args(): return int(a.get_slice("=", 1))
	return 27455
var ativo := false; var host := false; var nivel; var remotos := {}; var versao := "0"; var aviso := ""; var nova := 0; var _tv := 45.0; var _vendo := false
var boletos := {}; var _uid := 1000; var _t := 0.0; var _tm := 0.0; var _bujao_visto := {}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://versao.json")); if j is Dictionary: versao = str(j.v)
	_trocar_lancador()
	var m: SceneMultiplayer = multiplayer; m.auth_timeout = 40.0; m.auth_callback = _autenticar
	m.peer_authenticating.connect(func(p): m.send_auth(p, versao.to_utf8_buffer()))
	m.peer_authentication_failed.connect(func(_p): if not host: _cair_fora("O host não respondeu."))
	m.peer_disconnected.connect(_saiu); m.connected_to_server.connect(func(): conectou.emit())
	m.connection_failed.connect(func(): _cair_fora("Não consegui conectar. A sala está aberta?")); m.server_disconnected.connect(func(): _cair_fora("O host fechou a sala."))
func _process(dt: float) -> void:
	_tv -= dt
	if _tv <= 0: _tv = 45.0; checar_versao()
func _lancador() -> String: return OS.get_executable_path().get_base_dir().get_base_dir().path_join("Facef.exe" if OS.get_name() == "Windows" else "Facef.x86_64")
func checar_versao() -> void:
	## Só vale para o jogo instalado, que tem o atualizador na pasta de cima.
	if _vendo or Jogo.teste or not versao.is_valid_int() or not FileAccess.file_exists(_lancador()): return
	_vendo = true
	if nova <= int(versao):
		var base: String = await Endereco.achar(self)
		if base != "": nova = maxi(nova, int((await Endereco.assinado(self, base + "/versao")).get("v", 0)))
		if nova > int(versao) and is_instance_valid(nivel): nivel.hud.legenda("Saiu a versão %d! Volte ao menu para atualizar." % nova, 8)
	_vendo = false
	if nova > int(versao) and not is_instance_valid(nivel) and not ativo and _pode_tentar(): Jogo.salvar(); OS.create_process(_lancador(), []); get_tree().quit()
func _pode_tentar() -> bool:
	# Uma tentativa por versão a cada 10 minutos: se a troca falhar, o jogo abre em vez de ficar reiniciando.
	var f := "user://tentativa.txt"; var a := FileAccess.get_file_as_string(f).split(" ") if FileAccess.file_exists(f) else PackedStringArray(); var agora := int(Time.get_unix_time_from_system())
	if a.size() == 2 and int(a[0]) == nova and agora - int(a[1]) < 600: return false
	var w := FileAccess.open(f, FileAccess.WRITE); if w: w.store_string("%d %d" % [nova, agora])
	return true
func _trocar_lancador() -> void:
	## O jogo traz o atualizador mais novo e o instala no lugar do antigo.
	var novo := FileAccess.get_file_as_bytes("res://lancador.pkg"); var d := _lancador().get_basename() + ".pck"
	if novo.size() < 1000 or not versao.is_valid_int() or not FileAccess.file_exists(d) or FileAccess.get_sha256(d) == FileAccess.get_sha256("res://lancador.pkg"): return
	for i in 10:
		await get_tree().create_timer(2.0).timeout # espera o atualizador fechar
		var f := FileAccess.open(d + ".novo", FileAccess.WRITE); if not f: return
		f.store_buffer(novo); f.close()
		if DirAccess.remove_absolute(d) == OK and DirAccess.rename_absolute(d + ".novo", d) == OK: print("atualizador trocado"); return
func _args() -> void: # para testes: --sala abre, --entrar=ws://... entra
	for a in OS.get_cmdline_user_args():
		if a == "--sala": criar_sala()
		elif a.begins_with("--entrar="): entrar(a.trim_prefix("--entrar="))
func cliente() -> bool: return ativo and not host
func novo_uid() -> int: _uid += 1; return _uid
func _autenticar(p: int, dados: PackedByteArray) -> void:
	# Versões diferentes não se entendem: melhor avisar do que quebrar no meio.
	var v := dados.get_string_from_utf8().left(32)
	if v == versao: (multiplayer as SceneMultiplayer).complete_auth(p)
	elif not host: _cair_fora.call_deferred("Versões diferentes (sala: %s, sua: %s). Feche e abra o jogo para atualizar." % [v, versao])
func _par() -> WebSocketMultiplayerPeer:
	var w := WebSocketMultiplayerPeer.new(); w.inbound_buffer_size = 1 << 20; w.outbound_buffer_size = 1 << 20; w.max_queued_packets = 8192; w.handshake_timeout = 40; return w
func criar_sala() -> bool:
	sair(); var w := _par()
	if w.create_server(PORTA, "127.0.0.1") != OK: aviso = "Não consegui abrir a sala. Já tem outro jogo aberto como host?"; return false
	multiplayer.multiplayer_peer = w; ativo = true; host = true; return true
func entrar(url: String) -> void:
	sair(); var w := _par()
	if w.create_client(url) != OK: _cair_fora("Endereço da sala inválido."); return
	multiplayer.multiplayer_peer = w; ativo = true; host = false
func sair() -> void:
	if multiplayer.multiplayer_peer and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); ativo = false; host = false; remotos.clear(); boletos.clear(); _bujao_visto.clear()
func _cair_fora(motivo: String) -> void:
	if not ativo: return
	aviso = motivo; var dentro := is_instance_valid(nivel); sair(); falhou.emit(motivo)
	if dentro: nivel = null; Jogo.ir("selecao")
func _saiu(p: int) -> void:
	if remotos.has(p):
		var r = remotos[p]; remotos.erase(p)
		if is_instance_valid(r): r.sumir()
		if is_instance_valid(nivel): nivel.devolver_reator(p); nivel.hud.legenda("%s saiu da partida." % Elenco.L[r.id].nome, 4)
func entrou(n) -> void:
	nivel = n
	if not ativo: return
	if not host and multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED: await conectou
	if ativo and is_instance_valid(nivel): r_cheguei.rpc(Jogo.personagem)
func _mundo() -> bool: return ativo and is_instance_valid(nivel) and nivel.pronto
func _quem() -> int: return multiplayer.get_remote_sender_id()

# ---------- chegada ----------
func _por(p: int, id: String) -> void:
	if not Elenco.L.has(id): return
	if remotos.has(p) and is_instance_valid(remotos[p]): remotos[p].queue_free()
	var r := Remoto.new(); r.peer = p; r.id = id; r.nivel = nivel; r.position = Vector3(nivel._cx(1), .05, nivel._cz(5)); nivel.add_child(r); remotos[p] = r; if nivel.reator_usado and nivel.reator_dono == p: r._b.armadura()
@rpc("any_peer", "reliable") func r_cheguei(id: String) -> void:
	if not _mundo(): return
	var p := _quem(); _por(p, id); nivel.hud.legenda("%s entrou na faculdade." % Elenco.L.get(id, {"nome": "?"}).nome, 4); r_sou.rpc_id(p, Jogo.personagem)
	if host: _contar(p)
func _contar(p: int) -> void:
	## Estado da partida para quem acabou de chegar.
	r_reator.rpc_id(p, nivel.reator_pos, nivel.reator_dono, nivel.reator_usado)
	var ab := []; for d in nivel.portas: ab.append(d.aberta)
	var bs := []; for b in nivel.bujoes: if is_instance_valid(b): bs.append([b.uid, b.global_position, b.quaternion])
	if nivel.onibus:
		r_onibus.rpc_id(p, true); r_teto.rpc_id(p, nivel.onibus.dono)
		if nivel.onibus.motos or nivel.onibus.posto: r_motos.rpc_id(p, true)
		if nivel.onibus.posto: var po = nivel.onibus.posto; r_posto.rpc_id(p, true, po.parte_de_quem_entra(), po.ditas); r_final_ok.rpc_id(p, po.passo)
	else:
		if nivel.pistas: r_pistas.rpc_id(p, nivel.pistas.achadas)
		r_mundo.rpc_id(p, ab, bs)
		if nivel.destruida: r_ruina.rpc_id(p)
	if is_instance_valid(nivel.facef) and not (nivel.onibus and nivel.onibus.motos and not nivel.onibus.motos.pronto): r_novo_facef.rpc_id(p) # na cutscene do China o monstro ainda vai nascer
@rpc("any_peer", "reliable") func r_sou(id: String) -> void:
	if not _mundo(): return
	_por(_quem(), id)
	if host: _contar(_quem()) # ele pulou a abertura e chegou antes do host
@rpc("authority", "reliable") func r_reator(p: Vector3, dono: int, usado: bool) -> void: if _mundo(): nivel.estado_reator(p, dono, usado)
@rpc("any_peer", "reliable") func r_pegar_reator() -> void: if _mundo() and host and remotos.has(_quem()): nivel.dar_reator(_quem())
@rpc("authority", "reliable") func r_mundo(ab: Array, bs: Array) -> void:
	if not _mundo(): return
	for i in mini(ab.size(), nivel.portas.size()): if ab[i]: nivel.portas[i].mover(true, nivel.portas[i].global_position + Vector3(0, 0, .5), true, true)
	var tem := {}; for b in bs: tem[b[0]] = b
	for b in nivel.bujoes.duplicate(): if not tem.has(b.uid): nivel.bujoes.erase(b); b.queue_free()
	for k in tem: _bujao(k, tem[k][1], tem[k][2], true)

# ---------- estado contínuo ----------
func _physics_process(dt: float) -> void:
	if not _mundo(): return
	_t -= dt; _tm -= dt
	if _t <= 0 and multiplayer.get_peers().size() > 0:
		_t = .045; var j = nivel.jogador; var f := (1 if j.agachado else 0) | (2 if j.lanterna.visible else 0) | (4 if j.morto else 0) | (8 if j.montado else 0) | (16 if j._ads > .5 else 0); var bi := []
		for b in nivel.bichos: if is_instance_valid(b): bi.append([b.tipo, b.global_position, b.rotation.y, b._v])
		var v := Vector2(j.velocity.x, j.velocity.z).length(); r_jogador.rpc(j.global_position, j.rotation.y, j._pitch, v, f, j.vida, bi)
	if host and _tm <= 0 and multiplayer.get_peers().size() > 0:
		_tm = .05; var ms := []; for k in nivel.minis: if is_instance_valid(k): ms.append([k.uid, k.global_position, k.rotation.y])
		var bs := []
		for b in nivel.bujoes: if is_instance_valid(b) and _bujao_visto.get(b.uid, Vector3.INF).distance_to(b.global_position) > .004: _bujao_visto[b.uid] = b.global_position; bs.append([b.uid, b.global_position, b.quaternion])
		var f = nivel.facef; if is_instance_valid(f): var onde: Transform3D = f.get_meta("lugar", f.global_transform); r_facef.rpc(onde.origin, onde.basis.get_rotation_quaternion(), f.estado, f.modo, f.vida, f.vel_anim, ms, bs)
@rpc("any_peer", "unreliable_ordered") func r_jogador(p: Vector3, giro: float, pitch: float, v: float, f: int, vida: float, bi: Array) -> void:
	if _mundo() and remotos.has(_quem()): remotos[_quem()].receber(p, giro, pitch, v, f, vida, bi)
@rpc("authority", "unreliable_ordered") func r_facef(p: Vector3, q: Quaternion, e: int, m: int, vida: float, v: float, ms: Array, bs: Array) -> void:
	if not _mundo(): return
	if is_instance_valid(nivel.facef): nivel.facef.receber(p, q, e, m, vida, v)
	var tem := {}
	for x in ms:
		tem[x[0]] = true; var k = null
		for y in nivel.minis: if is_instance_valid(y) and y.uid == x[0]: k = y
		if not k: k = nivel.por_mini(x[1], x[0])
		k.alvo_rede = x[1]; k.giro_rede = x[2]
	for y in nivel.minis.duplicate(): if is_instance_valid(y) and not tem.has(y.uid): y._morrer()
	for b in bs: _bujao(b[0], b[1], b[2], false)
func _bujao(uid: int, p: Vector3, q: Quaternion, ja: bool) -> void:
	for b in nivel.bujoes:
		if is_instance_valid(b) and b.uid == uid:
			b.alvo_rede = p; b.giro_rede = q
			if ja: b.global_position = p; b.quaternion = q
			return
	var n = nivel.por_bujao(p, uid); n.alvo_rede = p; n.giro_rede = q

# ---------- acontecimentos ----------
func falar(n: String, db: float, t: float) -> void: if ativo and host: r_falar.rpc(n, db, t)
@rpc("authority", "reliable") func r_falar(n: String, db: float, t: float) -> void: if _mundo() and is_instance_valid(nivel.facef): nivel.facef.falar(n, db, t)
@rpc("authority", "unreliable_ordered") func r_laser(p: Vector3) -> void: if _mundo() and is_instance_valid(nivel.facef): nivel.facef._mira_l = p
@rpc("any_peer", "reliable") func r_pedir_cena(tipo: String) -> void: if _mundo() and host and (tipo in Satelite.CENAS or tipo == "reator") and is_instance_valid(nivel.facef) and nivel.facef.estado != nivel.facef.E.MORTO: nivel.disparar_cena(tipo, _quem())
@rpc("any_peer", "reliable") func r_pedir_teto(subir: bool) -> void: if _mundo() and host and nivel.onibus: nivel.onibus.teto_host(_quem(), subir)
@rpc("authority", "reliable") func r_teto(p: int) -> void: if _mundo() and nivel.onibus: nivel.onibus.mudar_teto(p)
@rpc("authority", "reliable") func r_cena(tipo: String, quem: int) -> void: if _mundo(): nivel.disparar_cena(tipo, quem)
func _nas_pistas() -> bool: return _mundo() and nivel.pistas != null and not nivel.onibus
@rpc("authority", "reliable") func r_pistas(a: Array) -> void: if _nas_pistas(): nivel.pistas.estado(a)
@rpc("authority", "reliable") func r_pista(k: String, id: String) -> void: if _nas_pistas() and Elenco.L.has(id): nivel.pistas.mostrar(k, id)
@rpc("any_peer", "reliable") func r_pedir_pista(k: String) -> void: if _nas_pistas() and host and remotos.has(_quem()): nivel.pistas.achou(k, _quem())
@rpc("any_peer", "reliable") func r_pedir_capsula() -> void: if _nas_pistas() and host and remotos.has(_quem()): nivel.pistas.mexer()
@rpc("authority", "reliable") func r_libertar() -> void: if _nas_pistas(): nivel.pistas.libertar()
@rpc("authority", "reliable") func r_ruina() -> void: if _mundo(): nivel.destruir()
@rpc("authority", "reliable") func r_onibus(pular: bool) -> void: if _mundo(): nivel.ir_onibus(pular)
@rpc("authority", "reliable") func r_motos(pular: bool) -> void: if _mundo() and nivel.onibus: nivel.onibus.ir_motos(pular)
@rpc("authority", "reliable") func r_posto(pular: bool, parte: int, ditas: Array) -> void: if _mundo() and nivel.onibus: nivel.onibus.ir_posto(pular, parte, ditas)
@rpc("authority", "reliable") func r_posto_fase(f: int) -> void: if _no_posto(): nivel.onibus.posto.mudar_fase(f)
@rpc("authority", "reliable") func r_posto_pista(id: String) -> void: if _no_posto(): nivel.onibus.posto.pista(id)
@rpc("authority", "reliable") func r_posto_marca(p: Vector3, r: float, s: float) -> void: if _no_posto(): nivel.onibus.posto.mostrar_marca(p, clampf(r, .2, 9), s)
@rpc("authority", "reliable") func r_tita_raio(p: Vector3) -> void: if _no_posto() and is_instance_valid(nivel.facef) and nivel.facef is Tita: nivel.facef.atirar(p)
@rpc("any_peer", "reliable") func r_final_seg(n: int, sim: bool) -> void: if _no_posto() and host: nivel.onibus.posto.segurou(_quem(), n, sim)
@rpc("authority", "unreliable_ordered") func r_final_carga(n: int, c: float, q: int) -> void: if _no_posto(): nivel.onibus.posto.carga_rede(n, c, q)
@rpc("authority", "reliable") func r_final_ok(n: int) -> void: if _no_posto(): nivel.onibus.posto.passo = maxi(nivel.onibus.posto.passo, n)
func _no_posto() -> bool: return _mundo() and nivel.onibus and nivel.onibus.posto
@rpc("authority", "reliable") func r_moto_obs(tipo: String, x: float, uid: int) -> void: if _na_moto() and Motos.TIPOS.has(tipo): nivel.onibus.motos.por(tipo, x, uid)
@rpc("authority", "reliable") func r_moto_ataque(tipo: String, p: Vector3) -> void: if _na_moto(): nivel.onibus.motos.lancar(tipo, p)
@rpc("any_peer", "reliable") func r_moto_gas(uid: int) -> void: if _na_moto(): nivel.onibus.motos.estourar(uid, true)
func _na_moto() -> bool: return _mundo() and nivel.onibus and nivel.onibus.motos and nivel.onibus.motos.pronto
@rpc("authority", "reliable") func r_novo_facef() -> void: if _mundo(): nivel.nascer_facef()
@rpc("any_peer", "reliable") func r_dano_facef(d: float, imp: Vector3, cai: bool) -> void:
	if not _mundo() or not host or not is_instance_valid(nivel.facef): return
	var f = nivel.facef; f._impacto = imp.limit_length(2); if cai: f._cair()
	f.dano(clampf(d, 0, 500))
@rpc("any_peer", "reliable") func r_dano_mini(uid: int, d: float) -> void: if _mundo() and host: for k in nivel.minis.duplicate(): if is_instance_valid(k) and k.uid == uid: k.dano(d)
@rpc("any_peer", "reliable") func r_ferir(d: float, de: Vector3) -> void: if _mundo() and _quem() == 1: nivel.jogador.ferir(d, de)
@rpc("any_peer", "reliable") func r_barulho(p: Vector3, a: float) -> void: if _mundo() and host: nivel.barulho(p, a)
@rpc("any_peer", "reliable") func r_porta(i: int, abrir: bool, de: Vector3, rapido: bool) -> void: if _mundo() and i >= 0 and i < nivel.portas.size(): nivel.portas[i].mover(abrir, de, rapido, true)
@rpc("any_peer", "reliable") func r_granada(p: Vector3, v: Vector3) -> void: if _mundo() and remotos.has(_quem()): nivel.lancar_granada(p, v.limit_length(20), true)
@rpc("any_peer", "reliable") func r_explodir_bujao(uid: int, atraso: float) -> void: if _mundo() and host: for b in nivel.bujoes.duplicate(): if is_instance_valid(b) and b.uid == uid: b.explodir(atraso)
@rpc("authority", "reliable") func r_bujao_fim(uid: int) -> void: if _mundo(): for b in nivel.bujoes.duplicate(): if is_instance_valid(b) and b.uid == uid: nivel.bujoes.erase(b); b.queue_free()
@rpc("any_peer", "reliable") func r_explosao(p: Vector3, raio: float, azul: bool) -> void: if _mundo(): nivel.explosao(p, clampf(raio, 0, 8), 0, azul, true)
@rpc("authority", "reliable") func r_boleto(uid: int, p: Vector3, alvo: Vector3) -> void: if _mundo(): nivel.jogar_boleto(p, alvo, uid)
@rpc("any_peer", "reliable") func r_boleto_fim(uid: int) -> void:
	if not _mundo(): return
	var b = boletos.get(uid); boletos.erase(uid); if is_instance_valid(b): b.estourar()
	if host: r_boleto_fim.rpc(uid)
@rpc("any_peer", "reliable") func r_tiro(o: Vector3, fim: Vector3, som: String, parede: bool, n: Vector3) -> void:
	if _mundo() and remotos.has(_quem()): remotos[_quem()].atirou(o, fim, som, parede, n)
@rpc("any_peer", "reliable") func r_acao(a: String) -> void: if _mundo() and remotos.has(_quem()): remotos[_quem()].agir(a)
