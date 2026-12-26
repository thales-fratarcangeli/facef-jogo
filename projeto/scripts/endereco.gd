class_name Endereco
## Acha o servidor do host e só aceita o que vier com a assinatura dele.
static func _cfg() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://servidor.json"))
static func confere(texto: String, assinatura: String) -> bool:
	var k := CryptoKey.new()
	if k.load_from_string(_cfg().chave, true) != OK: return false
	return Crypto.new().verify(HashingContext.HASH_SHA256, texto.sha256_buffer(), Marshalls.base64_to_raw(assinatura), k)
static func baixar(no: Node, url: String, limite := 8.0) -> PackedByteArray:
	var h := HTTPRequest.new(); h.timeout = limite; h.use_threads = true; no.add_child(h)
	if h.request(url) != OK: h.queue_free(); return PackedByteArray()
	var r: Array = await h.request_completed; h.queue_free()
	return r[3] if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] in [200, 206] else PackedByteArray()
## Resposta no formato {"d": texto, "s": assinatura}; devolve o conteúdo de d, ou {}.
static func assinado(no: Node, url: String, limite := 8.0) -> Dictionary:
	var j = JSON.parse_string((await baixar(no, url, limite)).get_string_from_utf8())
	if not j is Dictionary or not j.get("d") is String or not j.get("s") is String or not confere(j.d, j.s): return {}
	var d = JSON.parse_string(j.d); return d if d is Dictionary else {}
static func achar(no: Node) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--base="): return a.trim_prefix("--base=")
	return escolher((await baixar(no, "https://ntfy.sh/%s/json?poll=1&since=12h" % _cfg().topico)).get_string_from_utf8())
static func escolher(t: String) -> String:
	var melhor := ""; var quando := 0.0
	for l in t.split("\n", false):
		var m = JSON.parse_string(l); if not m is Dictionary or not m.get("message") is String: continue
		var j = JSON.parse_string(m.message); if not j is Dictionary or not j.get("d") is String or not j.get("s") is String or not confere(j.d, j.s): continue
		var d = JSON.parse_string(j.d); if d is Dictionary and float(d.get("t", 0)) > quando and str(d.get("u", "")).begins_with("https://"): quando = d.t; melhor = d.u
	return melhor
