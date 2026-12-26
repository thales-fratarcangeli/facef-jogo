shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Vidros do helicóptero: abre o vão da porta (ou desenha só a folha dela) e suja a pintura.
uniform sampler2D tinta : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sujo : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 cor : source_color = vec4(1.0);
uniform mat4 lugar;
uniform bool folha = false;
uniform bool tem_tinta = true;
varying vec3 p;
void vertex() { p = (lugar * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 c = abs(p.yz - vec2(1.02, 0.155)) - vec2(0.89, 1.22) + 0.10;
	bool vao = p.x > 0.7 && length(max(c, 0.0)) + min(max(c.x, c.y), 0.0) < 0.10;
	if (vao != folha) discard;
	ALBEDO = vec3(0.02, 0.035, 0.04); ROUGHNESS = 0.05; METALLIC = 0.3; ALPHA = 0.55;
}
