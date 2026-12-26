extends SceneTree
# Converte os .bin gerados em recursos nativos do Godot.
func _ler(c: String, ossos: bool) -> ArrayMesh:
	var f := FileAccess.open(c, FileAccess.READ); var nv := f.get_32(); var nf := f.get_32()
	var fv := func(n: int) -> PackedFloat32Array: return f.get_buffer(n * 4).to_float32_array()
	var v: PackedFloat32Array = fv.call(nv*3); var n: PackedFloat32Array = fv.call(nv*3); var g: PackedFloat32Array = fv.call(nv)
	var bo := PackedInt32Array(); var we := PackedFloat32Array()
	if ossos: bo = f.get_buffer(nv*16).to_int32_array(); we = fv.call(nv*4)
	var fc := f.get_buffer(nf*12).to_int32_array()
	var pv := PackedVector3Array(); var pn := PackedVector3Array(); var cor := PackedColorArray(); var c0 := PackedFloat32Array()
	pv.resize(nv); pn.resize(nv); cor.resize(nv); c0.resize(nv*3)
	for i in nv:
		pv[i]=Vector3(v[i*3],v[i*3+1],v[i*3+2]); pn[i]=Vector3(n[i*3],n[i*3+1],n[i*3+2]).normalized(); cor[i]=Color((g[i]-10)/8.0,0,0) if g[i]>9 else Color(1 if g[i]>.4 and g[i]<1.5 else 0, 1 if g[i]>1.5 else 0, 0)
		c0[i*3]=v[i*3]; c0[i*3+1]=v[i*3+1]; c0[i*3+2]=v[i*3+2]
	for i in nf: # Godot usa faces no sentido horário
		var t := fc[i*3+1]; fc[i*3+1]=fc[i*3+2]; fc[i*3+2]=t
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pv; a[Mesh.ARRAY_NORMAL]=pn; a[Mesh.ARRAY_COLOR]=cor; a[Mesh.ARRAY_CUSTOM0]=c0; a[Mesh.ARRAY_INDEX]=fc
	if ossos: a[Mesh.ARRAY_BONES]=bo; a[Mesh.ARRAY_WEIGHTS]=we
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return _lod(m)
func _lod(m: ArrayMesh) -> ArrayMesh:
	var i := ImporterMesh.new()
	for k in m.get_surface_count(): i.add_surface(Mesh.PRIMITIVE_TRIANGLES,m.surface_get_arrays(k),[],{},null,m.surface_get_name(k),Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	i.generate_lods(60,25,[]); return i.get_mesh()
func _initialize():
	var b := "res://assets/gerados/"
	if "--monstro" in OS.get_cmdline_user_args(): print("monstro ",ResourceSaver.save(_ler(b+"monstro.bin",true),b+"monstro.res")); quit(); return
	if "--armadura" in OS.get_cmdline_user_args(): print("armadura ",ResourceSaver.save(_pessoa(b+"armadura.bin"),b+"armadura.res")); quit(); return
	if "--punho" in OS.get_cmdline_user_args(): print("punho ",ResourceSaver.save(_ler(b+"mao_punho.bin",false),b+"mao_punho.res")); quit(); return
	if "--wilson" in OS.get_cmdline_user_args(): print("wilson ",ResourceSaver.save(_pessoa(b+"wilson.bin"),b+"wilson.res")); quit(); return
	if "--povo" in OS.get_cmdline_user_args():
		for p in ["povo1","povo2","povo3","apu"]: print(p," ",ResourceSaver.save(_pessoa(b+p+".bin"),b+p+".res"))
		quit(); return
	for x in ["mao_direita","mao_esquerda","mao_fuzil_direita","mao_fuzil_esquerda","mao_joia","mao_garrafa","criatura","mini","touro","urso","bode"]: print(x," ",ResourceSaver.save(_ler(b+x+".bin",x in ["criatura","mini","touro","urso","bode"]),b+x+".res"))
	for p in ["talao","liro","apu","china","ceo","positanga"]: print(p," ",ResourceSaver.save(_pessoa(b+p+".bin"),b+p+".res"))
	quit()
func _pessoa(c: String) -> ArrayMesh:
	# Uma superfície por peça de roupa; o nome da superfície é o número da peça.
	var f := FileAccess.open(c, FileAccess.READ); var np := f.get_32(); var m := ArrayMesh.new()
	for k in np:
		var id := f.get_32(); var nv := f.get_32(); var nf := f.get_32(); var v := f.get_buffer(nv*12).to_float32_array(); var n := f.get_buffer(nv*12).to_float32_array(); var bo := f.get_buffer(nv*16).to_int32_array(); var we := f.get_buffer(nv*16).to_float32_array(); var fc := f.get_buffer(nf*12).to_int32_array()
		var pv := PackedVector3Array(); var pn := PackedVector3Array(); pv.resize(nv); pn.resize(nv)
		for i in nv: pv[i]=Vector3(v[i*3],v[i*3+1],v[i*3+2]); pn[i]=Vector3(n[i*3],n[i*3+1],n[i*3+2])
		for i in nf: var t := fc[i*3+1]; fc[i*3+1]=fc[i*3+2]; fc[i*3+2]=t
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX]=pv; a[Mesh.ARRAY_NORMAL]=pn; a[Mesh.ARRAY_INDEX]=fc; a[Mesh.ARRAY_BONES]=bo; a[Mesh.ARRAY_WEIGHTS]=we; a[Mesh.ARRAY_CUSTOM0]=v
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.surface_set_name(m.get_surface_count()-1,str(id))
	return _lod(m)
