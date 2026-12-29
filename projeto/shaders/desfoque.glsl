#[compute]
#version 450
// Desfoque de movimento: borra cada ponto na direção em que ele andou desde o quadro anterior.
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(set = 0, binding = 0) uniform sampler2D cor;
layout(set = 0, binding = 1) uniform sampler2D vel;
layout(rgba16f, set = 0, binding = 2) uniform restrict writeonly image2D saida;
layout(push_constant, std430) uniform P { mat4 volta; vec2 tam; float forca; float passo; float copia; float n; vec2 nada; } p;
vec3 limpa(vec3 c){ bool bom = c.r > -1.0 && c.g > -1.0 && c.b > -1.0 && c.r < 60000.0 && c.g < 60000.0 && c.b < 60000.0; return bom ? clamp(c, vec3(0.0), vec3(24.0)) : vec3(0.0); }
void main(){
	ivec2 i = ivec2(gl_GlobalInvocationID.xy); if (i.x >= int(p.tam.x) || i.y >= int(p.tam.y)) return;
	vec4 c = texelFetch(cor, i, 0); c.rgb = limpa(c.rgb); if (p.copia > 0.5) { imageStore(saida, i, c); return; }
	vec2 uv = (vec2(i) + 0.5) / p.tam; vec2 v = texelFetch(vel, i, 0).xy;
	if (v.x <= -0.99) { vec4 q = p.volta * vec4(uv * 2.0 - 1.0, 0.5, 1.0); v = q.w > 0.0001 ? (q.xy / q.w * 0.5 + 0.5) - uv : vec2(0.0); } // o céu não tem vetor: só gira com a câmera
	v *= p.forca; float l = length(v); if (l > 0.5) v = vec2(0.0); else if (l > 0.035) v *= 0.035 / l; // corte de câmera não borra
	if (length(v * p.tam) < 0.75) { imageStore(saida, i, c); return; }
	float g = fract(52.9829189 * fract(dot(vec2(i), vec2(0.06711056, 0.00583715)))) - 0.5; vec3 s = c.rgb; float k = 1.0; int n = int(p.n);
	for (int j = 0; j < n; j++) { vec2 u = uv + v * ((float(j) + 0.5 + g * 0.9) / float(n) - 0.5); if (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) continue; s += limpa(textureLod(cor, u, 0.0).rgb); k += 1.0; }
	imageStore(saida, i, vec4(s / k, c.a));
}
