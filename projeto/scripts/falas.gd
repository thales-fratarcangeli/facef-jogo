class_name Falas
## Falas gravadas dos personagens: texto, quem fala e o áudio em assets/vozes.
const NOMES := {"wilson": "WILSON", "facefinho": "FACEFINHO", "facefao": "FACEFINHO", "facef": "FACEF", "elias": "ELIAS"}
static var _d := {}
static func dados() -> Dictionary:
	if _d.is_empty(): _d = JSON.parse_string(FileAccess.get_file_as_string("res://assets/vozes/falas.json"))
	return _d
static func quem(id: String) -> String: return dados()[id][0]
static func nome(q: String) -> String: return NOMES[q] if NOMES.has(q) else Elenco.L[q].nome
static func texto(id: String) -> String: var x: Array = dados()[id]; return "%s:  %s" % [nome(x[0]), x[2] if x.size() > 2 else x[1]]
static var falando := {} # quem está com a voz no ar, e até quando (o corpo mexe a boca)
static func som(id: String) -> AudioStream:
	var a: AudioStream = load("res://assets/vozes/%s.ogg" % id); falando[dados()[id][0]] = Time.get_ticks_msec() + int(a.get_length() * 1000); return a
static func dura(id: String) -> float: return (load("res://assets/vozes/%s.ogg" % id) as AudioStream).get_length()
static func tocar(id: String, pai: Node, db := 5.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.stream = som(id); p.volume_db = db; pai.add_child(p); p.finished.connect(p.queue_free); p.play(); return p
static func tocar3d(id: String, em: Node3D, db := 9.0) -> void:
	var p := AudioStreamPlayer3D.new(); p.stream = som(id); p.volume_db = db; p.unit_size = 7; p.max_distance = 60; p.position.y = 1.6; em.add_child(p); p.finished.connect(p.queue_free); p.play()
