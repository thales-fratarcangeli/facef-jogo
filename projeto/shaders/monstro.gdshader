shader_type spatial;
// Gosma viva: preta, molhada, com veias azuis da capa do Facef.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform sampler2D couro : source_color, filter_linear_mipmap, repeat_enable;
uniform float ferida = 0.0; uniform float furia = 0.0; uniform float vivo = 1.0; uniform float golpe = 0.0;
varying vec3 r; varying vec3 rn; varying flat float peca;
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,p.xy).rgb*w.z; }
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; peca=floor(COLOR.r*8.0+0.5);
	if(peca<0.5) VERTEX+=NORMAL*(sin(r.y*38.0-TIME*5.0+sin(r.x*21.0)*2.0)*0.0035+golpe*0.022*sin(r.y*60.0+TIME*50.0)); }
void fragment(){
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z; vec3 fl=r+vec3(0.0,-TIME*0.02,0.0);
	float n1=tri(ruido,fl*1.4,w).r, n2=tri(ruido,fl*4.5+0.4,w).r, fio=tri(ruido,r*vec3(10.0,2.2,10.0),w).r; vec3 c; float rg=0.2, h=0.0; vec3 e=vec3(0.0); float pulso=0.6+0.4*sin(TIME*4.0+r.y*6.0);
	if(peca<0.5){ c=mix(vec3(0.006,0.006,0.010),vec3(0.018,0.020,0.034),fio); rg=mix(0.10,0.34,n2); h=fio*0.006+n2*0.004;
		float ve=(1.0-smoothstep(0.0,0.020,abs(n1-0.5)))*smoothstep(0.42,0.60,n2); c=mix(c,vec3(0.02,0.06,0.42),ve); e=vec3(0.03,0.16,1.0)*ve*pulso*(0.5+furia*1.1);
		float ra=(1.0-smoothstep(0.0,0.014+ferida*0.03,abs(n2-0.5)))*smoothstep(0.62-ferida*0.22,0.70,n1); e+=vec3(1.0,0.10,0.02)*ra*pulso*ferida*2.2;
		RIM=0.55; RIM_TINT=0.2; CLEARCOAT=1.0; CLEARCOAT_ROUGHNESS=0.08; }
	else if(peca<2.5){ c=mix(vec3(0.62,0.55,0.40),vec3(0.16,0.09,0.05),smoothstep(0.35,0.72,n2)); if(r.y>2.17) c=mix(vec3(0.035,0.030,0.034),vec3(0.20,0.16,0.12),smoothstep(0.4,0.7,n2)); rg=0.22; }
	else if(peca<3.5){ c=vec3(0.80,0.54,0.02)*(0.35+0.8*tri(couro,r*6.0,w).r); c=mix(c,vec3(0.012,0.012,0.018),smoothstep(0.50,0.60,n1)); c=mix(c,vec3(0.14,0.008,0.006),smoothstep(0.60,0.70,n2)*0.8); rg=0.85; h=fio*0.004; }
	else if(peca<4.5){ c=vec3(0.80,0.83,0.88); e=vec3(0.75,0.85,1.0)*(0.25+furia*0.35); rg=0.12; }
	else { float d=smoothstep(0.20,0.34,r.z); c=mix(vec3(0.02,0.001,0.003),vec3(0.50,0.018,0.035),d)*(0.6+fio*0.8); rg=0.08; h=fio*0.004; CLEARCOAT=1.0; }
	ALBEDO=c; ROUGHNESS=rg; SPECULAR=0.7; EMISSION=e*vivo;
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d2=dot(dx,r1); NORMAL=normalize(abs(d2)*NORMAL-sign(d2)*(dFdx(h)*r1+dFdy(h)*r2)*0.55);
}
