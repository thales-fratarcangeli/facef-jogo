extends SceneTree
# --headless --path . --script ferramentas/montar_gente.gd -- <pasta saida> <ids>
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var pasta := a[0]
	for id in a.slice(1):
		var inf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pasta + "/" + id + ".json")); var f := FileAccess.open(pasta + "/" + id + ".bin", FileAccess.READ); var im := ImporterMesh.new(); var tot := 0
		for s in inf.sup:
			var nv := int(s.nv); var nt := int(s.nt); var ar := []; ar.resize(Mesh.ARRAY_MAX)
			ar[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array(); ar[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array(); ar[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array()
			var bo := f.get_buffer(nv * 16).to_int32_array(); var pw := f.get_buffer(nv * 16).to_float32_array(); var ix := f.get_buffer(nt * 12).to_int32_array(); ar[Mesh.ARRAY_INDEX] = ix; tot += nt
			var st := SurfaceTool.new(); st.create_from_arrays(ar); st.generate_tangents(); var q := st.commit_to_arrays(); q[Mesh.ARRAY_BONES] = bo; q[Mesh.ARRAY_WEIGHTS] = pw
			var c0 := PackedFloat32Array(); for v in q[Mesh.ARRAY_VERTEX]: c0.append_array([v.x, v.y, v.z])
			q[Mesh.ARRAY_CUSTOM0] = c0; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, null, s.nome, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		im.generate_lods(60, 25, []); var m := im.get_mesh(); var e := ResourceSaver.save(m, "res://assets/gente/" + id + ".res", ResourceSaver.FLAG_COMPRESS); print(id, " ", tot, " tri ", m.get_surface_count(), " sup ", e)
	quit()
