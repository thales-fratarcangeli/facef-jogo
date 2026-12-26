extends Control
## Abre antes do jogo: procura atualização, baixa só os pedaços que mudaram e inicia o jogo.
var _txt: Label; var _bar: ProgressBar; var _dir := ""; var _plat := "windows" if OS.get_name() == "Windows" else "linux"; var _teste := "--teste" in OS.get_cmdline_user_args()
func _ready() -> void:
	var f := ColorRect.new(); f.color = Color(.02, .02, .025); f.set_anchors_preset(PRESET_FULL_RECT); add_child(f)
	var t := Label.new(); t.text = "FACEF"; t.position = Vector2(48, 50); t.add_theme_font_size_override("font_size", 72); t.modulate = Color(.75, .10, .06); add_child(t)
	_txt = Label.new(); _txt.position = Vector2(52, 172); _txt.add_theme_font_size_override("font_size", 19); add_child(_txt)
	_bar = ProgressBar.new(); _bar.position = Vector2(52, 218); _bar.size = Vector2(656, 14); _bar.show_percentage = false; _bar.visible = false; add_child(_bar)
	_dir = OS.get_executable_path().get_base_dir().path_join("jogo")
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): _dir = a.trim_prefix("--dir=")
	await _atualizar(); _iniciar()
func _diz(t: String) -> void: _txt.text = t; print("LANCADOR ", t)
func _local() -> Dictionary:
	var j = JSON.parse_string(FileAccess.get_file_as_string(_dir.path_join("blocos.json"))) if FileAccess.file_exists(_dir.path_join("blocos.json")) else null
	return j if j is Dictionary else {}
func _atualizar() -> void:
	_diz("Procurando atualização..."); var base: String = await Endereco.achar(self); var aqui := _local(); var va := int(aqui.get("v", 0))
	if base == "": _diz("Servidor desligado. Abrindo a versão %d." % va); await _pausa(.8); return
	var ver: Dictionary = await Endereco.assinado(self, base + "/versao")
	if int(ver.get("v", 0)) <= va: _diz("Versão %d, a mais nova." % va); await _pausa(.4); return
	var m: Dictionary = await Endereco.assinado(self, base + "/manifesto/" + _plat, 30)
	if int(m.get("v", 0)) <= va or not m.get("arquivos") is Dictionary: _diz("Não consegui ler a atualização. Abrindo a versão %d." % va); await _pausa(1.2); return
	DirAccess.make_dir_recursive_absolute(_dir); var novos := []
	for nome in m.arquivos:
		if nome != nome.get_file() or not nome.begins_with("FacefJogo"): return
		if aqui.get("arquivos", {}).get(nome, {}).get("sha", "") == m.arquivos[nome].sha and FileAccess.file_exists(_dir.path_join(nome)): continue
		var ok: bool = await _montar(base, int(m.v), nome, m.arquivos[nome], aqui.get("arquivos", {}).get(nome, {}))
		if not ok: ok = await _montar(base, int(m.v), nome, m.arquivos[nome], {}) # cópia local estragada: baixa tudo
		if not ok: _diz("A atualização falhou. Tento de novo na próxima vez."); await _pausa(1.8); return
		novos.append(nome)
	for nome in novos:
		var d := _dir.path_join(nome)
		for i in 20: # o jogo pode ainda estar fechando, ou o antivírus olhando
			if not FileAccess.file_exists(d) or DirAccess.remove_absolute(d) == OK: break
			await get_tree().create_timer(.5).timeout
		if FileAccess.file_exists(d): _diz("Feche o jogo aberto e abra de novo para atualizar."); await _pausa(2.5); return
		if DirAccess.rename_absolute(d + ".novo", d) != OK: _diz("Não consegui trocar os arquivos."); await _pausa(2.5); return
		if _plat == "linux" and nome.get_extension() == "x86_64": OS.execute("chmod", ["+x", d])
	var f := FileAccess.open(_dir.path_join("blocos.json"), FileAccess.WRITE); f.store_string(JSON.stringify(m)); f.close(); _diz("Atualizado para a versão %d!" % int(m.v)); await _pausa(.6)
func _montar(base: String, v: int, nome: String, novo: Dictionary, velho: Dictionary) -> bool:
	var tenho := {}; var o := 0; var src: FileAccess = null
	if velho.has("blocos"): src = FileAccess.open(_dir.path_join(nome), FileAccess.READ)
	if src: for b in velho.blocos: tenho[b[0]] = [o, int(b[1])]; o += int(b[1])
	var falta := 0; for b in novo.blocos: if not tenho.has(b[0]): falta += int(b[1])
	_diz("Baixando a versão %d: %.1f MB" % [v, falta / 1048576.0]); _bar.visible = true; _bar.value = 0; var feito := 0
	var dst := FileAccess.open(_dir.path_join(nome + ".novo"), FileAccess.WRITE); if not dst: return false
	var h := HashingContext.new(); h.start(HashingContext.HASH_SHA256); var i := 0; o = 0; var n: int = novo.blocos.size(); var tq := Time.get_ticks_msec()
	while i < n:
		var dados: PackedByteArray; var b = novo.blocos[i]
		if tenho.has(b[0]): src.seek(tenho[b[0]][0]); dados = src.get_buffer(tenho[b[0]][1]); i += 1
		else: # junta pedaços vizinhos num pedido só
			var tam := 0
			while i < n and not tenho.has(novo.blocos[i][0]) and (tam == 0 or tam + int(novo.blocos[i][1]) <= 4194304): tam += int(novo.blocos[i][1]); i += 1
			for tentativa in 4:
				dados = await Endereco.baixar(self, "%s/bloco/%d/%s/%s/%d/%d" % [base, v, _plat, nome, o, tam], 90)
				if dados.size() == tam: break
				await _pausa(1.0 + tentativa)
			if dados.size() != tam:
				if src: src.close()
				return false
			feito += tam; _bar.value = 100.0 * feito / maxf(1, falta); _txt.text = "Baixando a versão %d: %.0f de %.0f MB" % [v, feito / 1048576.0, falta / 1048576.0]
		dst.store_buffer(dados); h.update(dados); o += dados.size()
		if Time.get_ticks_msec() - tq > 30: await get_tree().process_frame; tq = Time.get_ticks_msec()
	dst.close()
	if src: src.close(); src = null # no Windows, arquivo aberto não pode ser trocado
	return h.finish().hex_encode() == novo.sha
func _pausa(s: float): await get_tree().create_timer(.05 if _teste else s).timeout
func _iniciar() -> void:
	var e := _dir.path_join("FacefJogo.exe" if _plat == "windows" else "FacefJogo.x86_64")
	if not FileAccess.file_exists(e): _diz("O jogo não foi encontrado. Instale de novo."); await _pausa(5); get_tree().quit(1); return
	if not _teste: OS.create_process(e, [])
	get_tree().quit()
