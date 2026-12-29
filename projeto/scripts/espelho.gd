class_name Espelho extends Node
## Reflexo planar dos pisos molhados: uma câmera espelhada por baixo do chão desenha a cena, e o material do piso mistura a imagem nas poças.
const CAMADA := 1 << 19 # pisos em forma de caixa ficam nesta camada, para não tampar a câmera espelhada
var nivel; var _vp: SubViewport; var _cam: Camera3D; var _env: Environment; var plano := 0.0; var _on := false; var ligado := true; var _par := 0
static func molhado(p: Node3D) -> void: p.set("layers", CAMADA)
func _ready() -> void:
	_vp = SubViewport.new(); _vp.use_hdr_2d = true; _vp.size = Vector2i(320, 180); _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _vp.positional_shadow_atlas_size = 0; _vp.mesh_lod_threshold = 6.0; _vp.gui_disable_input = true; add_child(_vp); _vp.world_3d = get_viewport().world_3d
	_cam = Camera3D.new(); _vp.add_child(_cam); _cam.cull_mask = 1; _env = Environment.new(); _env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; _cam.environment = _env; process_priority = 100
func textura() -> Texture2D: return _vp.get_texture()
func aplicar(m: ShaderMaterial) -> void: m.set_shader_parameter("espelho", textura()); m.set_shader_parameter("espelha", 1.0 if _on else 0.0); m.set_shader_parameter("plano", plano)
func _process(_dt: float) -> void:
	var c := get_viewport().get_camera_3d(); var q: int = Jogo.op.qualidade; var y := c.global_position.y if c else 999.0
	var pl := 0.0; if nivel and not nivel.onibus and absf(y) < 20: pl = -nivel.FUNDO if y < -.6 else (nivel.H if y > nivel.H + .4 else 0.0)
	var vai := ligado and q >= 1 and c != null and y - pl > .05 and y - pl < 16 and absf(y) < 20
	if vai != _on or pl != plano: _on = vai; plano = pl; _vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if vai else SubViewport.UPDATE_DISABLED; for m in nivel._mats.values(): aplicar(m)
	if not vai: return
	_par += 1
	if q < 3: _vp.render_target_update_mode = SubViewport.UPDATE_ONCE if _par % 2 == 0 else SubViewport.UPDATE_DISABLED # quadro sim, quadro não
	if q < 3 and _par % 2 != 0: return
	var t := Vector2i(Vector2(get_viewport().size) * ([.25, .25, .30, .5][q] as float)); if t != _vp.size and t.x > 16: _vp.size = t
	var a: Environment = nivel.amb; _env.background_mode = a.background_mode; _env.background_color = a.background_color; _env.sky = a.sky; _env.ambient_light_source = a.ambient_light_source; _env.ambient_light_color = a.ambient_light_color; _env.ambient_light_energy = a.ambient_light_energy; _env.fog_enabled = a.fog_enabled; _env.fog_light_color = a.fog_light_color; _env.fog_density = a.fog_density
	var b := c.global_basis.orthonormalized(); var r := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	_cam.global_transform = Transform3D(Basis(r.call(b.x), -(r.call(b.y) as Vector3), r.call(b.z)), Vector3(c.global_position.x, 2 * pl - y, c.global_position.z)); _cam.fov = c.fov; _cam.near = maxf(.05, (y - pl) * .5); _cam.far = minf(c.far, 90 if q > 2 else 62)
