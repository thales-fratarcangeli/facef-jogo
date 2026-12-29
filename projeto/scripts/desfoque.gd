class_name Desfoque extends CompositorEffect
## Desfoque de movimento por pixel, com os vetores de movimento do motor.
var amostras := 8; var forca := .55; var _rd: RenderingDevice; var _sh: RID; var _pipe: RID; var _am: RID; var _antes := Projection.IDENTITY; var _tem := false; var rodou := 0
func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT; needs_motion_vectors = true; RenderingServer.call_on_render_thread(_montar)
func _montar() -> void:
	_rd = RenderingServer.get_rendering_device(); if not _rd: return
	_sh = _rd.shader_create_from_spirv((load("res://shaders/desfoque.glsl") as RDShaderFile).get_spirv()); _pipe = _rd.compute_pipeline_create(_sh); var s := RDSamplerState.new(); s.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR; s.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR; _am = _rd.sampler_create(s)
func _notification(o: int) -> void:
	if o == NOTIFICATION_PREDELETE and _rd: for r in [_sh, _am]: if r.is_valid(): _rd.free_rid(r)
func _un(tipo: int, b: int, ids: Array) -> RDUniform:
	var u := RDUniform.new(); u.uniform_type = tipo as RenderingDevice.UniformType; u.binding = b
	for i in ids: u.add_id(i)
	return u
func _render_callback(_tipo: int, dados: RenderData) -> void:
	if not _rd or not _pipe.is_valid(): return
	var b := dados.get_render_scene_buffers() as RenderSceneBuffersRD; var c := dados.get_render_scene_data(); if not b or not c: return
	var t := b.get_internal_size(); if t.x < 8 or t.y < 8: return
	var pv: Projection = c.get_cam_projection() * Projection(Transform3D(c.get_cam_transform().basis.orthonormalized().inverse(), Vector3.ZERO)); var volta := _antes * pv.inverse() if _tem else Projection.IDENTITY; _antes = pv; _tem = true
	if not b.has_texture("facef", "borrao"): b.create_texture("facef", "borrao", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT, RenderingDevice.TEXTURE_SAMPLES_1, t, 1, 1, true, false)
	var cor := b.get_color_layer(0); var vel := b.get_velocity_layer(0); var tmp := b.get_texture("facef", "borrao"); if not vel.is_valid(): return
	for k in 2:
		var de := cor if k == 0 else tmp; var para := tmp if k == 0 else cor
		var us := UniformSetCacheRD.get_cache(_sh, 0, [_un(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 0, [_am, de]), _un(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, 1, [_am, vel]), _un(RenderingDevice.UNIFORM_TYPE_IMAGE, 2, [para])])
		var pc := PackedFloat32Array(); for i in 4: pc.append_array([volta[i].x, volta[i].y, volta[i].z, volta[i].w])
		pc.append_array([t.x, t.y, forca, 0.0, float(k), float(amostras), 0.0, 0.0]); var by := pc.to_byte_array()
		var l := _rd.compute_list_begin(); _rd.compute_list_bind_compute_pipeline(l, _pipe); _rd.compute_list_bind_uniform_set(l, us, 0); _rd.compute_list_set_push_constant(l, by, by.size()); _rd.compute_list_dispatch(l, (t.x + 7) / 8, (t.y + 7) / 8, 1); _rd.compute_list_end()
	rodou += 1
