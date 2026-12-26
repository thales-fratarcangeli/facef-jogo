class_name Bujao extends RigidBody3D
## Bujão de gás: o que o Apu joga explode ao bater; os do cenário, só com tiro ou outra explosão.
var nivel; var uid := 0; var alvo_rede := Vector3.INF; var giro_rede := Quaternion.IDENTITY; var _foi := false; var _bateu := 0.0; var arremessado := false
func _ready() -> void:
	collision_layer = 1; collision_mask = 1 | 2 | 16; mass = 14; continuous_cd = true; contact_monitor = true; max_contacts_reported = 2; angular_damp = .8
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = .165; s.height = .53; c.shape = s; c.name = "Forma"; add_child(c)
	var m: Node3D = load("res://assets/modelos/propane_tank/propane_tank.gltf").instantiate(); m.position.y = -.27; add_child(m)
	body_entered.connect(func(_b): if arremessado and not Rede.cliente(): explodir.call_deferred())
	body_entered.connect(func(_b): if Time.get_ticks_msec() - _bateu > 250 and linear_velocity.length() > .8: _bateu = Time.get_ticks_msec(); Jogo.tocar3d("lata", global_position, 4, randf_range(.55, .75)))
func _physics_process(dt: float) -> void:
	if Rede.cliente() and alvo_rede != Vector3.INF: var k := 1 - exp(-dt * 14); global_position = global_position.lerp(alvo_rede, k); quaternion = quaternion.slerp(giro_rede, k)
func levar_tiro(_p: Vector3, _d: Vector3, _m := 1.0) -> void: explodir()
func explodir(atraso := 0.0) -> void:
	if _foi: return
	if Rede.cliente(): Rede.r_explodir_bujao.rpc_id(1, uid, atraso); return
	_foi = true
	if atraso > 0: await get_tree().create_timer(atraso).timeout
	if is_inside_tree(): var p := global_position; nivel.bujoes.erase(self); collision_layer = 0; $Forma.disabled = true; queue_free(); if Rede.ativo: Rede.r_bujao_fim.rpc(uid)
	if _foi and is_queued_for_deletion(): var p := global_position; nivel.explosao(p, 6.0, 420.0); if Jogo.teste: print("  bujão explodiu em ", p, " Facef em ", nivel.facef.centro() if is_instance_valid(nivel.facef) else null)
