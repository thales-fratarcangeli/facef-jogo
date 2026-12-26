shader_type spatial;
// A gosma antes de virar corpo: rasteja no chão e sobe por cima do China (altura "sobe", em metros do modelo).
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float sobe = 99.0; uniform float grossa = 0.02; uniform float onda = 0.25;
varying vec3 p; varying float q;
void vertex(){ p=VERTEX; vec3 s=p*2.1+vec3(0.0,-TIME*0.6,TIME*0.35); float a=textureLod(ruido,s.xy*0.35,0.0).r+textureLod(ruido,s.zy*0.35+0.3,0.0).r; q=a*0.5; VERTEX+=NORMAL*(grossa+(q-0.5)*onda); }
void fragment(){ float n=texture(ruido,p.xy*1.7+vec2(0.0,-TIME*0.15)).r+texture(ruido,p.zy*1.7).r; if(p.y>sobe+(n-1.0)*0.55) discard;
	float ve=1.0-smoothstep(0.0,0.03,abs(n*0.5-0.5)); ALBEDO=mix(vec3(0.006,0.006,0.010),vec3(0.02,0.06,0.40),ve*0.7); EMISSION=vec3(0.03,0.16,1.0)*ve*0.8; ROUGHNESS=0.10; SPECULAR=0.7; CLEARCOAT=1.0; CLEARCOAT_ROUGHNESS=0.06; RIM=0.5; }
