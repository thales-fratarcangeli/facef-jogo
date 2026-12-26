shader_type spatial;
// Gente de verdade: textura, relevo, pele com espalhamento e trama fina do tecido.
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D relevo : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float rug = 0.88; uniform float tem_relevo = 0.0; uniform float alfa = 0.0; uniform float couro = 0.0; uniform float pele = 0.0; uniform float olho = 0.0; uniform float estrela = 0.0; uniform vec2 centro_estrela = vec2(0.0, 1.30); uniform float volei = 0.0; uniform sampler2D numero : source_color, filter_linear_mipmap; uniform float some = -1.0; uniform float sujo = 1.0;
varying vec3 r; varying vec3 rn;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; }
float ponta(vec2 p){ const float an=0.6283185; float a=mod(atan(p.x,p.y)+an,2.0*an)-an; vec2 q=length(p)*vec2(cos(a),abs(sin(a))); vec2 u=vec2(1.0,0.0); vec2 e=0.382*vec2(cos(an),sin(an))-u; vec2 w=q-u; return (e.x*w.y-e.y*w.x)/length(e); }
float tri(vec3 p, vec3 w){ return texture(ruido,p.zy).r*w.x+texture(ruido,p.xz).r*w.y+texture(ruido,p.xy).r*w.z; }
void fragment(){
	if(distance(r,vec3(0.0,1.345,0.10))<some) discard;
	vec4 t=texture(tex,UV);
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z; float n=tri(r*2.1,w), n2=tri(r*9.0+0.3,w), n3=tri(r*42.0,w);
	vec3 c=t.rgb; float pano=(1.0-pele)*(1.0-olho)*(1.0-alfa);
	if(estrela>0.5){ float e=max(step(0.0,ponta((r.xy-centro_estrela)/0.085))*step(0.05,r.z),step(0.0,ponta((r.xy-centro_estrela)/0.12))*step(r.z,-0.05)); c=mix(c,vec3(0.85,0.55,0.03)*(0.8+n*0.4),e); }
	if(volei>0.5){ // uniforme de vôlei: gola, mangas e laterais verdes, número na frente e nas costas
		float verde=0.0; if(r.y>1.02){ verde=max(smoothstep(0.012,0.008,abs(abs(r.x)-0.292-(1.30-r.y)*0.12)),step(0.150,abs(r.x))*step(r.y,1.27)*step(abs(r.z-0.0),0.028)); verde=max(verde,step(length(vec2(r.x,(r.y-1.515)*1.0)),0.088)); vec2 q=r.z>0.0?vec2(r.x,-(r.y-1.30))/0.23:vec2(-r.x,-(r.y-1.27))/0.36; if(abs(q.x)<0.5&&abs(q.y)<0.5&&abs(r.x)<0.17) c=mix(c,vec3(0.010,0.10,0.045),texture(numero,q+0.5).r); }
		else { verde=step(0.148,abs(r.x))*step(abs(r.z-0.01),0.022); vec3 bc=vec3(0.80,0.80,0.78); c=mix(c,bc,verde); verde=0.0; }
		c=mix(c,vec3(0.010,0.20,0.075),verde);
	}
	c*=mix(1.0,0.80+n*0.40,sujo*pano); c*=mix(1.0,0.70+0.30*smoothstep(0.0,0.30,r.y),sujo*pano); c=mix(c,c*(0.90+n2*0.2),pele);
	c*=mix(0.52,0.58,max(pele,olho)); // tecido e pele no tom certo para lanterna de perto
	ALBEDO=c; ROUGHNESS=clamp(rug+(n2-0.5)*0.22*(1.0-olho)-couro*n3*0.10,0.04,1.0); SPECULAR=mix(0.35,0.5,max(max(pele,olho),couro));
	if(pele>0.5){ SSS_STRENGTH=0.22; }
	if(tem_relevo>0.5){ NORMAL_MAP=texture(relevo,UV).rgb; NORMAL_MAP_DEPTH=1.15; }
	if(!FRONT_FACING) ALBEDO*=0.45;
	RIM=pano*0.12; RIM_TINT=0.6;
}
