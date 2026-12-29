class_name CenaFacef extends Satelite
## Base dos especiais que levam o Facef de verdade para um palco aberto e depois o devolvem ao lugar.
const ARENA := Vector3(-600, 0, -600)
var _chao: Node3D; var _onde := Transform3D(); var _f; var g := 1.0; var _mexe := .8; var _gira := Vector3.ZERO; var _visto := true
func _orbita() -> void: pass
func _montar_arena(raio := 90.0, luz := Color(.60, .72, 1)) -> void:
	var ez := raio / 90.0
	## Praça aberta à noite, com postes. Serve de palco para qualquer fase.
	_chao = Node3D.new(); _chao.position = ARENA; add_child(_chao); var piso := _bloco(_chao, Vector3(raio * 2, .2, raio * 2), Vector3(0, -.1, 0), nivel.mat("damaged_concrete_floor", Color(.36, .36, .39), .85, .6)); Espelho.molhado(piso); var par: Material = nivel.mat("concrete_wall_006", Color(.40, .38, .36), .9)
	for k in 14: var a := k * TAU / 14; var h := (7.0 + (k * 5 % 4) * 3.0) * ez; _bloco(_chao, Vector3(26 * ez, h, 10), Vector3(sin(a) * (raio * .72), h / 2, cos(a) * (raio * .72)), par, Vector3(0, a, 0)); for j in 4: _bloco(_chao, Vector3(2.0, 1.5, .3), Vector3(sin(a) * (raio * .72 - 5.1), h * .55, cos(a) * (raio * .72 - 5.1)) + Vector3(cos(a), 0, -sin(a)) * (j * 5.0 - 7.5), _luzm(Color(1, .72, .38), .9 if (k + j) % 3 else .05), Vector3(0, a, 0))
	var s := DirectionalLight3D.new(); s.rotation = Vector3(-.85, .7, 0); s.light_color = luz; s.light_energy = 1.7; s.shadow_enabled = Jogo.op.qualidade > 0; s.directional_shadow_max_distance = 60; _chao.add_child(s); _ceu_aberto()
func _ceu_aberto() -> void: _limpar_ceu(Color(.018, .024, .050), .85); Ceu.por(nivel.amb, "noite", Color(1.1, 1.35, 2.0) * .55); nivel.amb.fog_sky_affect = 0.0
func _trazer() -> bool:
	_f = nivel.facef; if not is_instance_valid(_f) or _f.estado == _f.E.MORTO: return false
	if not _f is Gigante and not _f is Monstro and _f.modo != _f.M.CHAO: _f._modo(_f.M.CHAO)
	_f._laser.apagar(); _f._mudar(_f.E.CACAR); _onde = _f.global_transform
	if absf(_onde.basis.y.y) < .9 or _onde.origin.y > 20: _onde = Transform3D(Basis(Vector3.UP, _f.rotation.y), nivel.no_chao(_onde.origin, .05) if not nivel.onibus else Vector3(_onde.origin.x, .05, _onde.origin.z))
	_f.set_meta("lugar", _onde); g = maxf(1.0, (_f.centro().y - _f.global_position.y) / 1.1); _botar(Vector3.ZERO, 0.0); return true
func _botar(p: Vector3, giro := 0.0) -> void: if is_instance_valid(_f): _f.global_transform = Transform3D(Basis(Vector3.UP, giro), ARENA + p)
func _leva(p: Vector3, s: float, jeito: int) -> void:
	## Move o Facef pelo palco; para sozinho se a cena for pulada.
	if not is_instance_valid(_f): return
	var de: Vector3 = _f.global_position; create_tween().tween_method(func(u: float): if is_instance_valid(_f) and _f.has_meta("lugar"): _f.global_position = de.lerp(p, u), 0.0, 1.0, s).set_ease(jeito).set_trans(Tween.TRANS_QUAD)
func _devolver(vezes: float) -> void:
	## Volta ao lugar com a parte da vida que resta; sozinho o especial nunca mata.
	if not is_instance_valid(_f): return
	_gira = Vector3.ZERO; _f.global_transform = _onde; _f.remove_meta("lugar"); _f.velocity = Vector3.ZERO; _f._impacto = Vector3.ZERO; _f.visible = true; _f._mudar(_f.E.CACAR); _f.pedacos.ao_acaso(8)
	if not _f.fantoche: _f.dano_puro(_f.vida * vezes)
	if nivel.onibus and "_prox" in _f: _f._prox = 3.0
func _poses(dt: float) -> void:
	if is_instance_valid(_f) and _f.has_meta("lugar"): _f.visible = _visto; _f._tempo += dt; _f._animar(dt, _mexe); _f.rotation += _gira * dt
func _apanha(d: Vector3, forca := 1.0) -> void:
	if not is_instance_valid(_f): return
	_f._impacto = _f.global_basis.inverse() * d.normalized() * forca; nivel.sangrar(_f.centro(), d.normalized()); _f.pedacos.ao_acaso(3); _treme = maxf(_treme, .8 * forca); _som("carne", 9, .6); _som("soco_forte", 8, .6)
func _volta_ao_jogo(vezes: float, texto: String) -> void:
	## O golpe acaba onde a luta estava, com a câmera achando um lado livre.
	_devolver(vezes); _devolver_ceu(); if _chao: _chao.visible = false
	if not is_instance_valid(_f): return
	var c: Vector3 = _f.centro(); var p := _lado_livre(_f, c, g > 2.0); _cam.fov = 60; _plano(c, p, Vector3(0, .1, 0), p * .85, Vector3(0, .2, 0), 1.7); _fala.text = texto; _treme = .6; if _f.estado != _f.E.MORTO: _f.falar("rugido", 8, .75 if g < 2 else .5)
	var t := 0.0
	while t < 1.7 and not _pulou:
		await get_tree().process_frame
		if not get_tree().paused and is_instance_valid(_f): var dt := get_process_delta_time(); t += dt; _f._tempo += dt; _f._animar(dt, 0.0)
	_fala.text = ""
