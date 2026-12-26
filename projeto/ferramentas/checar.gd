extends Node
# Compila todos os scripts e falha se algum tiver erro.
func _ready() -> void:
	var ruins := 0
	for d in ["res://scripts/", "res://ferramentas/"]:
		for a in DirAccess.get_files_at(d):
			if a.ends_with(".gd"): var s = load(d + a); if s == null or not s.can_instantiate(): ruins += 1; print("RUIM ", a)
	print("SCRIPTS RUINS: ", ruins); get_tree().quit(ruins)
