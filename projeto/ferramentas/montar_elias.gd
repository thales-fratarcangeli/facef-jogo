extends SceneTree
# --headless --path . --script ferramentas/montar_elias.gd -- <pasta saida>
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var inf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0] + "/elias.json")); var f := FileAccess.open(a[0] + "/elias.bin", FileAccess.READ); var nv := int(inf.nv); var nt := int(inf.nt); var ar := []; ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); ar[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); ar[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array(); ar[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array()
	ar[Mesh.ARRAY_BONES] = f.get_buffer(nv * 16).to_int32_array(); ar[Mesh.ARRAY_WEIGHTS] = f.get_buffer(nv * 16).to_float32_array(); ar[Mesh.ARRAY_INDEX] = f.get_buffer(nt * 12).to_int32_array()
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, "elias"); im.generate_lods(60, 25, []); print("elias ", nt, " ", ResourceSaver.save(im.get_mesh(), "res://assets/gente/elias.res", ResourceSaver.FLAG_COMPRESS))
	var j := FileAccess.open("res://assets/gente/elias.json", FileAccess.WRITE); j.store_string(JSON.stringify({"ossos": inf.ossos, "face": inf.face, "cinto": inf.cinto})); j.close(); quit()
