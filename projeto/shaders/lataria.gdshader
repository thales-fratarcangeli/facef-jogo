shader_type spatial;
render_mode cull_disabled;
// Lataria do helicóptero: abre o vão da porta (ou desenha só a folha dela) e suja a pintura.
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
	vec3 t = tem_tinta ? texture(tinta, UV).rgb : vec3(1.0);
	float s = texture(sujo, p.zy * 0.23).r * 0.6 + texture(sujo, p.xz * 0.31).r * 0.4;
	vec3 b = t * cor.rgb;
	b = mix(vec3(dot(b, vec3(0.33))), b, 0.62) * vec3(0.62, 0.66, 0.50) * mix(0.55, 1.15, s); // verde-oliva fosco
	if (!FRONT_FACING) { b = vec3(0.075, 0.085, 0.070) * mix(0.6, 1.2, s); NORMAL = -NORMAL; }
	ALBEDO = b; ROUGHNESS = mix(0.72, 0.42, s); METALLIC = 0.25; SPECULAR = 0.5;
}
