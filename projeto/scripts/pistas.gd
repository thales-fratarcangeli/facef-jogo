class_name Pistas extends Node3D
## Antes do Facef: achar quatro pistas pela faculdade, descer ao laboratório e mexer na cápsula. Na internet o host decide e avisa os outros.
const L := {"d1": [6, 2, "sala 102"], "d2": [27, 8, "segundo andar"], "d3": [31, 30, "biblioteca central"], "d4": [3, 17, "refeitório"]}
const PORTA := 26; const PORTA_CAMARA := 29
var nivel; var achadas := []; var cena; var nasce_depois := false; var solto := false; var _itens := {}; var _obj: Label; var _entrou := false; var _t := 0.0
func _ready() -> void:
	var p: Porta = nivel.portas[PORTA]; p.trancada = true; p.aviso = "Trancada. Faltam pistas de como entrar."
	nivel.tanque.permitir(func(_j): mexer())
	for k in L:
		var c: Vector2i = nivel._livre_perto(Vector3(nivel._cx(L[k][0]), 0, nivel._cz(L[k][1]))); var o: Vector3 = nivel.no_chao(Vector3(c.x * .3, 0, c.y * .3), 0); var v := Node3D.new()
		var cx: Node3D = load("res://assets/modelos/cardboard_box_01/cardboard_box_01.gltf").instantiate(); v.add_child(cx); var ab := AABB(); for g in cx.find_children("*", "MeshInstance3D", true, false): ab = ab.merge(g.get_aabb())
		var pr: Node3D = load("res://assets/modelos/clipboard/clipboard.gltf").instantiate(); pr.scale = Vector3.ONE * 1.35; pr.position.y = ab.end.y + .01; pr.rotation.y = .4; v.add_child(pr)
		var i: Interagivel = nivel._item("Ler a pista", o, Vector3(.7, .7, .7), v, Color(1, .92, .70), func(_j): pegar(k); return false); var l: OmniLight3D = i.get_child(i.get_child_count() - 1); l.light_energy = .55; l.omni_range = 3.5; l.position.y = 1.3
		nivel._salas.get_or_add(nivel._sala_de(o), []).append(i); _itens[k] = i
	_obj = nivel.hud._rot(Control.PRESET_CENTER_TOP, 20, Vector2(0, 14)); _escrever()
func _escrever() -> void:
	if solto: return
	var no_lab: bool = nivel._sala_de(nivel.jogador.global_position) >= 24
	if achadas.size() < L.size(): _obj.text = "Descubram o que aconteceu aqui   %d / %d\n%s" % [achadas.size(), L.size(), "Procurem: " + ", ".join(L.keys().filter(func(k): return k not in achadas).map(func(k): return L[k][2]))]
	else: _obj.text = "Encontrem a câmara 13" if no_lab else "Desçam ao laboratório\nA escada fica atrás da sala da caldeira"
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or solto: return
	_t = .3; _escrever()
	if not _entrou and not nivel.em_cena and nivel._sala_de(nivel.jogador.global_position) == 24: _entrou = true; _falar("e_" + Jogo.personagem)
func _falar(id: String) -> void: nivel.hud.legenda(Falas.texto(id), Falas.dura(id) + .8); Falas.tocar(id, self, 5)
func pegar(k: String) -> void:
	if k in achadas: return
	if Rede.cliente(): Rede.r_pedir_pista.rpc_id(1, k)
	else: achou(k, 1)
func achou(k: String, quem: int) -> void: # só o host chama
	if not L.has(k) or k in achadas or solto: return
	if Rede.ativo: Rede.r_pista.rpc(k, nivel.id_de(quem))
	mostrar(k, nivel.id_de(quem))
func mostrar(k: String, id: String) -> void:
	if not L.has(k) or k in achadas: return
	_marcar(k); Jogo.tocar("papel", 4); _falar("%s_%s" % [k, id])
	if achadas.size() == L.size(): Jogo.tocar("trancada", 0, .7)
func _marcar(k: String) -> void:
	achadas.append(k); var i = _itens.get(k); if is_instance_valid(i): for l in nivel._salas.values(): l.erase(i)
	if is_instance_valid(i): i.queue_free()
	if achadas.size() == L.size(): nivel.portas[PORTA].trancada = false
	_escrever()
func estado(a: Array) -> void: for k in a: if L.has(k) and k not in achadas: _marcar(k) # quem chegou depois
func mexer() -> void:
	if solto or cena or nivel.em_cena: return
	if Rede.cliente(): Rede.r_pedir_capsula.rpc_id(1); return
	if Rede.ativo and Rede.remotos.is_empty(): nivel.hud.legenda("Espere seu amigo entrar na sala antes de mexer nisso.", 3); return
	if achadas.size() < L.size(): return
	if Rede.ativo: Rede.r_libertar.rpc()
	libertar()
func libertar() -> void:
	if solto or cena: return
	cena = Libertacao.new(); cena.nivel = nivel; nivel.add_child(cena)
func fim_cena() -> void:
	## Todos acordam perto da porta da câmara, com ele do outro lado.
	cena = null; var j = nivel.jogador; var o: Vector3 = nivel.tanque.global_position; var k: int = Elenco.L.keys().find(Jogo.personagem); nivel.portas[PORTA_CAMARA].mover(true, o, false, true)
	j.global_position = o + Vector3(-1.5 + k * .6, .05, -6.6 - .5 * (k % 2)); j.velocity = Vector3.ZERO; j.rotation.y = PI; j._pitch = 0.0
	if not Rede.cliente():
		nivel.nascer_facef(o + Vector3(0, .05, -2.0)); await get_tree().create_timer(1.6).timeout
		if is_instance_valid(nivel.facef): nivel.facef.ouvir(nivel.mais_perto(o).global_position, 60)
	elif nasce_depois: nivel.nascer_facef()
func soltou() -> void:
	if solto: return
	solto = true; nivel.portas[PORTA].trancada = false; nivel.tanque.quebrar(true); nivel.tanque.alerta = false; _obj.queue_free()
	for k in _itens: if k not in achadas: _marcar_mudo(k)
func _marcar_mudo(k: String) -> void:
	var i = _itens.get(k); if not is_instance_valid(i): return
	for l in nivel._salas.values(): l.erase(i)
	i.queue_free()
