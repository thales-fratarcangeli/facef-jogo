class_name Boleto extends Area3D
## Boleto vencido: voa rodopiando, pega fogo ao cair e vira um minidemônio. Dá para destruir no tiro.
var nivel; var uid := 0; var fantoche := false; var _v := Vector3.ZERO; var _t := 0.0; var _caiu := false; var _m: MeshInstance3D; var _luz: OmniLight3D; var _giro := Vector3(randf_range(5, 9), randf_range(3, 7), randf_range(-3, 3))
func _ready() -> void:
	collision_layer = 2; collision_mask = 0; var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = .26; c.shape = s; add_child(c)
	_m = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.52, .235); q.subdivide_width = 6; _m.mesh = q; _m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/gerados/boleto.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = .9; m.emission_enabled = true; m.emission_texture = m.albedo_texture; m.emission = Color(.0, .0, .0); m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; m.emission = Color(1, .55, .3); m.emission_energy_multiplier = .35; _m.material_override = m; add_child(_m)
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .4, .1); _luz.omni_range = 2.5; _luz.light_energy = .8; add_child(_luz)
func lancar(alvo: Vector3) -> void:
	var d := alvo - global_position; var t := clampf(Vector2(d.x, d.z).length() / 6.5, .5, 1.3); _v = Vector3(d.x / t, d.y / t + 4.0 * t, d.z / t)
func _physics_process(dt: float) -> void:
	_t += dt
	if _caiu:
		_luz.light_energy = 1 + _t * 3 + randf() * 1.5; (_m.material_override as StandardMaterial3D).emission_energy_multiplier = .12 + _t * 4; _m.scale = Vector3.ONE * maxf(.05, 1 - maxf(0, _t - .55) * 2)
		if _t > .95: var p := global_position; nivel._fogo(p, .45, 14, .6, Color(5, 1.7, .4), true); Jogo.tocar3d("mini_nasce", p, 9, randf_range(.92, 1.1), 40); Rede.boletos.erase(uid); queue_free(); if not fantoche: nivel.nascer_mini(p)
		return
	_v.y -= 8.0 * dt; var a := global_position; var b := a + _v * dt; _m.rotation += _giro * dt
	var j = nivel.mais_perto(b)
	if not fantoche and not j.morto and b.distance_to(j.global_position + Vector3.UP * 1.1) < .55: j.ferir(7.0, a); _cair(j.global_position - _v.normalized() * .6)
	else:
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 17))
		if h and h.normal.y > .5: _cair(h.position)
		elif h: _v = _v.bounce(h.normal) * .3; global_position = h.position + h.normal * .05
		else: global_position = b
	if global_position.y < nivel.altura(global_position) + .03 or _t > 4: _cair(global_position)
func _cair(p: Vector3) -> void:
	if _caiu: return
	_caiu = true; _t = 0; global_position = nivel.no_chao(p, .03); _m.rotation = Vector3(-PI / 2, randf() * TAU, 0); nivel._faiscas(global_position, 10, Color(1, .5, .15), 3.0)
func levar_tiro(_p: Vector3, _d: Vector3, _x := 1.0) -> void:
	nivel.hud.acertou(false); estourar()
	if Rede.ativo: Rede.boletos.erase(uid); if Rede.host: Rede.r_boleto_fim.rpc(uid)
	if Rede.cliente(): Rede.r_boleto_fim.rpc_id(1, uid)
func estourar() -> void:
	var p := global_position
	nivel._fogo(p, .3, 10, .5, Color(5, 1.7, .4), true); nivel._faiscas(p, 14, Color(1, .6, .2), 4.0); queue_free()
