extends Node
## Autoload: junta erros, travamentos e quedas e manda para o servidor do criador do jogo.
## Tudo que usa a rede roda numa linha separada, então funciona até com o jogo congelado.
const PASTA := "user://relatos"; const LIMITE := 20000; const LIMITE_CARGA := 60000; const MAX_SESSAO := 15
class Ouvinte extends Logger:
	var dono
	func _log_message(m: String, _e: bool) -> void: dono.anotar(m.strip_edges())
	func _log_error(fn: String, arq: String, linha: int, cod: String, motivo: String, _ed: bool, tipo: int, pilha: Array[ScriptBacktrace]) -> void: dono.erro(fn, arq, linha, cod, motivo, tipo, pilha)
var carregando := false
var _ligado := false; var _mx := Mutex.new(); var _linhas: PackedStringArray = []; var _vistos := {}; var _novos := []; var _mandados := 0; var _fio: Thread; var _fim := false; var _batida := 0; var _estado := {}; var _te := 0.0; var _marca := ""; var _base := ""; var _ouvinte: Ouvinte; var _ini := 0; var _quem := ""; var _rever := 0.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ((Jogo.teste or OS.has_feature("editor")) and not "--relatar" in OS.get_cmdline_user_args()) or not FileAccess.file_exists("res://servidor.json"): return
	_ligado = true; _ini = Time.get_ticks_msec(); _batida = _ini; DirAccess.make_dir_recursive_absolute(PASTA); _quem = _identidade()
	var caiu := _sessao_anterior(); _marca = "user://rodando_%d.json" % OS.get_process_id(); _anotar_estado()
	_ouvinte = Ouvinte.new(); _ouvinte.dono = self; OS.add_logger(_ouvinte); _fio = Thread.new(); _fio.start(_vigia)
	if caiu: # se o jogo cai logo ao abrir, dá tempo de avisar antes
		var ate := Time.get_ticks_msec() + 5000
		while Time.get_ticks_msec() < ate and _pendentes().size() > 0: OS.delay_msec(50)
		_batida = Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--provocar=") and Jogo.teste: _provocar(a.get_slice("=", 1))
func _exit_tree() -> void:
	if not _ligado: return
	_fim = true; OS.remove_logger(_ouvinte); _guardar_erros(); if _fio: _fio.wait_to_finish()
	DirAccess.remove_absolute(_marca)
func _process(dt: float) -> void:
	if not _ligado: return
	_batida = Time.get_ticks_msec(); _te -= dt
	if _rever > 0:
		_rever -= dt
		if _rever <= 0: _sessao_anterior()
	if _te <= 0: _te = 4.0; _anotar_estado(); _guardar_erros()
func _identidade() -> String:
	# Número sorteado, só para saber que dois relatos vieram do mesmo computador.
	var f := "user://quem.txt"; if not FileAccess.file_exists(f): var w := FileAccess.open(f, FileAccess.WRITE); w.store_string("%08x" % randi()); w.close()
	return FileAccess.get_file_as_string(f).left(8)
func _anotar_estado() -> void:
	var c := get_tree().current_scene; var e := {"v": Rede_versao(), "cena": c.scene_file_path.get_file().get_basename() if c else "abrindo", "personagem": Jogo.personagem, "qualidade": Jogo.NOMES_Q[Jogo.op.qualidade], "rede": "sozinho", "fps": Engine.get_frames_per_second(), "mem_mb": OS.get_static_memory_usage() / 1048576, "textura_mb": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576), "malha_mb": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576), "integrada": RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, "video_mb": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576), "ligado_s": (Time.get_ticks_msec() - _ini) / 1000,
		"so": OS.get_name() + " " + OS.get_version(), "video": RenderingServer.get_video_adapter_name(), "motor_video": RenderingServer.get_video_adapter_api_version(), "cpu": OS.get_processor_name(), "ram_mb": int(OS.get_memory_info().get("physical", 0) / 1048576), "quem": _quem, "pid": OS.get_process_id(), "hora": Time.get_datetime_string_from_system()}
	var r = get_node_or_null("/root/Rede"); if r and r.ativo: e.rede = "host" if r.host else "cliente"
	_mx.lock(); _estado = e; var l := "\n".join(_linhas); _mx.unlock()
	var f := FileAccess.open(_marca, FileAccess.WRITE); if f: f.store_string(JSON.stringify({"estado": e, "registro": l})); f.close()
func Rede_versao() -> String:
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://versao.json")); return str(j.v) if j is Dictionary else "0"
func _limpo(t: String) -> String:
	# Tira o nome de usuário do computador dos caminhos.
	for v in ["USERPROFILE", "HOME"]: var c := OS.get_environment(v); if c.length() > 3: t = t.replace(c, "~").replace(c.replace("\\", "/"), "~")
	for v in ["USERNAME", "USER"]: var n := OS.get_environment(v); if n.length() > 2: t = t.replace(n, "(usuario)")
	return t
func anotar(m: String) -> void:
	if m == "": return
	_mx.lock(); _linhas.append(m.left(400)); if _linhas.size() > 80: _linhas = _linhas.slice(20)
	_mx.unlock()
func erro(fn: String, arq: String, linha: int, cod: String, motivo: String, tipo: int, pilha: Array) -> void:
	var t := "%s (%s:%d em %s)" % [motivo if motivo != "" else cod, arq, linha, fn]; anotar(("AVISO " if tipo == 1 else "ERRO ") + t)
	if tipo == 1: return
	for x in ["http_client", "stream_peer", "mbedtls", "websocket", "net_socket", "/ip."]: if x in arq: return # internet caindo não é erro do jogo
	var p := ""; for b in pilha: if b and not b.is_empty(): p += b.format() + "\n"
	_mx.lock(); var k := "%s:%d:%s" % [arq, linha, cod]
	if _vistos.has(k): _vistos[k] += 1
	else: _vistos[k] = 1; _novos.append({"texto": t.left(1500), "pilha": p.left(4000)})
	_mx.unlock()
func _guardar_erros() -> void:
	_mx.lock(); var n := _novos; _novos = []; var l := "\n".join(_linhas); var e := _estado; _mx.unlock()
	if n.size() > 0: _guardar("erro", {"erros": n.slice(0, 10), "quantos": n.size(), "registro": l}, e)
func _guardar(tipo: String, d: Dictionary, estado: Dictionary) -> void:
	if _mandados >= MAX_SESSAO or not Jogo.op.relatar: return
	_mandados += 1; d.tipo = tipo; d.estado = estado; var t := _limpo(JSON.stringify(d)).left(60000)
	if JSON.parse_string(t) == null: d.registro = ""; t = _limpo(JSON.stringify(d)) # cortado no meio
	var nome := "%s/%d_%d.json" % [PASTA, int(Time.get_unix_time_from_system() * 1000), randi() % 1000]
	var f := FileAccess.open(nome + ".tmp", FileAccess.WRITE); if f: f.store_string(t); f.close(); DirAccess.rename_absolute(nome + ".tmp", nome)
func _sessao_anterior() -> bool:
	var achou := false
	for f in DirAccess.get_files_at("user://"):
		if not f.begins_with("rodando_"): continue
		var j = JSON.parse_string(FileAccess.get_file_as_string("user://" + f)); var pid := int(f.get_basename().get_slice("_", 1))
		if pid == OS.get_process_id() and _marca != "": continue
		# Jogo aberto regrava a marca a cada 4 s. Se ela é recente, pode ser outra janela aberta: olha de novo daqui a pouco.
		if Time.get_unix_time_from_system() - FileAccess.get_modified_time("user://" + f) < 12: _rever = 14.0; continue
		DirAccess.remove_absolute("user://" + f); if not j is Dictionary: continue
		# O registro do motor traz a pilha da queda; o mais novo sem contar o atual é o da sessão que caiu.
		var logs: Array = Array(DirAccess.get_files_at("user://logs")).filter(func(x): return x.ends_with(".log") and x != "godot.log"); logs.sort_custom(func(a, b): return FileAccess.get_modified_time("user://logs/" + a) > FileAccess.get_modified_time("user://logs/" + b))
		var motor := FileAccess.get_file_as_string("user://logs/" + logs[0]).right(9000) if logs.size() > 0 else ""
		_guardar("caiu", {"registro": j.get("registro", ""), "motor": motor}, j.get("estado", {})); achou = true
	return achou
# ---------- linha separada ----------
func _pendentes() -> Array: return Array(DirAccess.get_files_at(PASTA)).filter(func(x): return x.ends_with(".json"))
func _vigia() -> void:
	var parado := 0; var avisou := false; var prox := 0; var tq := Time.get_ticks_msec()
	while not _fim:
		OS.delay_msec(250); var agora := Time.get_ticks_msec(); var passo := mini(agora - tq, 1000); tq = agora # passo limitado: notebook dormindo não conta
		if agora - _batida > 1500: parado += passo
		else: parado = 0; avisou = false
		if parado > (LIMITE_CARGA if carregando else LIMITE) and not avisou:
			avisou = true; prox = 0; _mx.lock(); var l := "\n".join(_linhas); var e := _estado.duplicate(); _mx.unlock(); _guardar("travou", {"registro": l, "carregando": carregando, "parado_s": parado / 1000}, e)
		if agora < prox: continue
		var p := _pendentes(); if p.is_empty(): continue
		if not Jogo.op.relatar: for x in p: DirAccess.remove_absolute(PASTA.path_join(x))
		elif _mandar(p): prox = 0
		else: _base = ""; prox = Time.get_ticks_msec() + 45000
func _mandar(p: Array) -> bool:
	if _base == "": _base = _achar()
	if _base == "": return false
	p.sort()
	while p.size() > 30: DirAccess.remove_absolute(PASTA.path_join(p.pop_front()))
	for x in p:
		if _fim: return true
		var c: int = _pedir(_base + "/erro", HTTPClient.METHOD_POST, FileAccess.get_file_as_string(PASTA.path_join(x)))[0]
		if c == 200 or c == 400 or c == 413: DirAccess.remove_absolute(PASTA.path_join(x))
		else: return false
	return true
func _achar() -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--base="): return a.trim_prefix("--base=")
	return Endereco.escolher(_pedir("https://ntfy.sh/%s/json?poll=1&since=12h" % Endereco._cfg().topico, HTTPClient.METHOD_GET, "")[1])
func _pedir(url: String, met: int, corpo: String) -> Array:
	var tls := url.begins_with("https://"); var r := url.get_slice("://", 1); var host := r.get_slice("/", 0); var cam := r.substr(host.length()); var porta := 443 if tls else 80
	if ":" in host: porta = int(host.get_slice(":", 1)); host = host.get_slice(":", 0)
	var h := HTTPClient.new(); var ate := Time.get_ticks_msec() + 12000; var nada := [0, ""]
	if h.connect_to_host(host, porta, TLSOptions.client() if tls else null) != OK: return nada
	while h.get_status() in [HTTPClient.STATUS_RESOLVING, HTTPClient.STATUS_CONNECTING]:
		h.poll(); OS.delay_msec(20); if _fim or Time.get_ticks_msec() > ate: return nada
	if h.get_status() != HTTPClient.STATUS_CONNECTED or h.request(met, cam, ["Content-Type: application/json", "User-Agent: jogo/1"], corpo) != OK: return nada
	while h.get_status() == HTTPClient.STATUS_REQUESTING:
		h.poll(); OS.delay_msec(20); if _fim or Time.get_ticks_msec() > ate: return nada
	var cod := h.get_response_code(); var b := PackedByteArray()
	while h.get_status() == HTTPClient.STATUS_BODY and b.size() < 262144:
		h.poll(); var c := h.read_response_body_chunk(); if c.is_empty(): OS.delay_msec(10)
		else: b.append_array(c)
		if _fim or Time.get_ticks_msec() > ate: break
	return [cod, b.get_string_from_utf8()]
func _provocar(q: String) -> void: # só em teste
	await get_tree().create_timer(3.0).timeout
	match q:
		"erro": var nada = null; get_tree().create_timer(9.0).timeout.connect(get_tree().quit); nada.isto_nao_existe()
		"travar": OS.delay_msec(27000); get_tree().quit()
		"cair": OS.crash("queda provocada no teste")
