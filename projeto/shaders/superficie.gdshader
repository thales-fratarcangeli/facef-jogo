shader_type spatial;
// Superfícies do hospital: textura fotográfica + sujeira, mofo e umidade em espaço de mundo.
uniform sampler2D t_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 tom : source_color = vec3(1.0);
uniform float sujeira = 0.6;
uniform float umidade = 0.0;
uniform float barra = 0.0; // escurece perto do chão
varying vec3 mundo;
varying vec3 nm;
void vertex(){ mundo=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; nm=mat3(MODEL_MATRIX)*NORMAL; }
void fragment(){
	vec2 q = abs(nm.y)>0.5 ? mundo.xz : vec2(mundo.x+mundo.z, mundo.y);
	float a=texture(ruido,q*0.11).r, b=texture(ruido,q*0.37+0.3).r;
	float s=smoothstep(0.42,0.72,a*0.65+b*0.35)*sujeira;
	s=clamp(s+barra*(1.0-smoothstep(0.0,0.55,mundo.y+(b-0.5)*0.5))*0.7,0.0,1.0);
	vec3 arm=texture(t_arm,UV).rgb;
	ALBEDO=texture(t_cor,UV).rgb*tom*mix(vec3(1.0),vec3(0.24,0.20,0.14),s);
	float p=smoothstep(0.54,0.62,texture(ruido,q*0.07+0.6).r)*umidade;
	ROUGHNESS=mix(clamp(arm.g+s*0.1,0.0,1.0),0.07,p);
	ALBEDO*=mix(1.0,0.55,p);
	METALLIC=arm.b; AO=arm.r; AO_LIGHT_AFFECT=0.35;
	NORMAL_MAP=mix(texture(t_nor,UV).rgb,vec3(0.5,0.5,1.0),p*0.85);
}
