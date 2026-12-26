class_name Porta extends Node3D
## Porta com dobradiça. As criaturas também abrem.
var corpo: Interagivel
var aberta := false
var trancada := false; var aviso := "Trancada. O portão só abre com energia."
var _tw: Tween
func montar(mat: Material, ferro: Material) -> void:
	corpo = Interagivel.novo("Abrir", Vector3(1.08, 2.1, .06), usar, true); corpo.collision_layer = 4 | 16; add_child(corpo)
	corpo.get_child(0).position = Vector3(.54, 1.05, 0)
	_caixa(Vector3(1.08, 1.25, .05), Vector3(.54, .625, 0), mat); _caixa(Vector3(1.08, .25, .05), Vector3(.54, 1.975, 0), mat)
	_caixa(Vector3(.34, .6, .05), Vector3(.17, 1.55, 0), mat); _caixa(Vector3(.34, .6, .05), Vector3(.91, 1.55, 0), mat)
	var vidro := StandardMaterial3D.new(); vidro.albedo_color = Color(.25, .3, .28, .35); vidro.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vidro.roughness = .15
	_caixa(Vector3(.40, .6, .008), Vector3(.54, 1.55, 0), vidro)
	for z in [-.055, .055]:
		_caixa(Vector3(.05, .17, .012), Vector3(1.0, 1.03, z * .55), ferro); _caixa(Vector3(.13, .02, .02), Vector3(.95, 1.05, z), ferro)
	_caixa(Vector3(.9, .22, .056), Vector3(.54, .14, 0), ferro)
func _caixa(t: Vector3, p: Vector3, m: Material) -> void:
	var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.material_override = m; corpo.add_child(i)
func usar(j) -> void:
	if trancada:
		Jogo.tocar3d("trancada", global_position + Vector3.UP, 2); j.hud.legenda(aviso); return
	mover(not aberta, j.global_position)
func mover(abrir: bool, de: Vector3, rapido := false, da_rede := false) -> void:
	if abrir == aberta or trancada: return
	if Rede.ativo and not da_rede and is_instance_valid(Rede.nivel): Rede.r_porta.rpc(Rede.nivel.portas.find(self), abrir, de, rapido)
	aberta = abrir; corpo.texto = "Fechar" if abrir else "Abrir"
	var lado := signf(to_local(de).z); if lado == 0: lado = 1
	Jogo.tocar3d("porta", global_position + Vector3.UP, 0 if rapido else -4, 1.35 if rapido else randf_range(.9, 1.05), 22)
	if _tw: _tw.kill()
	_tw = create_tween().set_trans(Tween.TRANS_SINE).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tw.tween_property(corpo, "rotation:y", 1.75 * lado if abrir else 0.0, .45 if rapido else 1.1)
