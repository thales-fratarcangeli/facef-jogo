shader_type spatial;
// Armadura do reator: metal pintado que se espalha pelo corpo a partir do peito.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 cor : source_color = vec3(0.4,0.01,0.01); uniform float rug = 0.28; uniform float metal = 0.85; uniform float luz = 0.0; uniform float monta = 9.0; uniform float carga = 1.0;
varying vec3 r; varying vec3 rn;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; }
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,p.xy).rgb*w.z; }
float h3(vec3 p){ return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5); }
void fragment(){
	// Avança em plaquinhas de 2 cm, com a borda acesa
	float d=distance(r,vec3(0.0,1.345,0.10))+h3(floor(r*48.0))*0.09; if(d>monta) discard;
	float borda=1.0-smoothstep(0.0,0.10,monta-d);
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z; float n=tri(ruido,r*2.3,w).r, n2=tri(ruido,r*9.0+0.3,w).r;
	float risco=smoothstep(0.70,0.76,tri(ruido,r*vec3(9.0,34.0,9.0)+0.7,w).r); // arranhões até o metal
	ALBEDO=mix(cor*(0.78+n*0.40),vec3(0.42,0.41,0.40),risco*0.16*step(0.05,metal)*(1.0-step(0.01,luz)));
	ROUGHNESS=clamp(rug+(n2-0.5)*0.16+risco*0.12,0.06,1.0); METALLIC=metal; SPECULAR=0.6; if(luz<0.01){ CLEARCOAT=0.6; CLEARCOAT_ROUGHNESS=0.10; }
	EMISSION=vec3(0.45,0.80,1.0)*luz*carga+vec3(0.35,0.75,1.0)*borda*2.2*step(monta,2.4);
	if(luz<0.01) EMISSION+=ALBEDO*0.035; // nunca some por completo no escuro
}
