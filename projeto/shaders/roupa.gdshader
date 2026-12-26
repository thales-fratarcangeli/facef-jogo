shader_type spatial;
uniform sampler2D couro : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 cor : source_color = vec3(0.2); uniform float rug = 0.9; uniform float metal = 0.0; uniform float camo = 0.0; uniform float pele = 0.0; uniform float rosto = 0.0; uniform float estrela = 0.0; uniform float some = -1.0; // o corpo some por baixo da armadura
varying vec3 r; varying vec3 rn;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; }
float ponta(vec2 p){ const float an=0.6283185; float a=mod(atan(p.x,p.y)+an,2.0*an)-an; vec2 q=length(p)*vec2(cos(a),abs(sin(a))); vec2 u=vec2(1.0,0.0); vec2 e=0.382*vec2(cos(an),sin(an))-u; vec2 w=q-u; return (e.x*w.y-e.y*w.x)/length(e); }
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,p.xy).rgb*w.z; }
void fragment(){
	if(distance(r,vec3(0.0,1.345,0.10))<some) discard;
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z;
	float n=tri(ruido,r*2.1,w).r, n2=tri(ruido,r*6.0+0.3,w).r, l=dot(tri(couro,r*4.0,w),vec3(0.33));
	vec3 c=cor;
	if(camo>0.5){ float a=tri(ruido,r*1.5+0.1,w).r, b=tri(ruido,r*2.0+0.55,w).r; c=vec3(0.135,0.145,0.080); c=mix(c,vec3(0.062,0.082,0.045),step(0.52,a)); c=mix(c,vec3(0.105,0.072,0.043),step(0.56,b)); c=mix(c,vec3(0.018,0.020,0.016),step(0.61,a*0.5+b*0.5)); }
	float trama=sin(r.y*1700.0)*sin((r.x+r.z)*1700.0);
	ALBEDO=c*(0.72+n*0.45+trama*0.07*(1.0-pele))*mix(1.0,0.5+l*1.6,pele)*mix(0.6,1.0,smoothstep(0.0,0.35,r.y));
	if(estrela>0.5){ float e=max(step(0.0,ponta(vec2(r.x,r.y-1.315)/0.088))*step(0.05,r.z),step(0.0,ponta(vec2(r.x,r.y-1.30)/0.125))*step(r.z,-0.05)); ALBEDO=mix(ALBEDO,vec3(0.85,0.55,0.03)*(0.8+n*0.4),e); }
	if(rosto>0.5 && r.z>0.03 && r.y>1.57){ // rosto pintado: olhos, sobrancelhas, lábios e rubor
		float ax=abs(r.x); float alt=rosto>1.5?0.0062:0.0078;
		vec2 q=vec2((ax-0.034)/0.0175,(r.y-1.684-(ax-0.034)*0.12)/alt); float d=length(q); float olho=1.0-smoothstep(0.90,1.04,d);
		vec3 oc=cor*0.30; // o globo ocular é um objeto à parte ALBEDO=mix(ALBEDO,cor*0.35,(1.0-smoothstep(1.04,1.42,d))*0.7); ALBEDO=mix(ALBEDO,oc,olho);
		float sb=1.0-smoothstep(0.7,1.1,length(vec2((ax-0.036)/0.022,(r.y-1.7065+(ax-0.036)*(ax-0.036)*7.0)/0.0042))); ALBEDO=mix(ALBEDO,vec3(0.018,0.013,0.010),sb*0.85);
		float lb=1.0-smoothstep(0.75,1.1,length(vec2(r.x/0.024,(r.y-1.6065)/0.0105))); ALBEDO=mix(ALBEDO,cor*vec3(0.80,0.46,0.44),lb*0.8); ALBEDO=mix(ALBEDO,cor*0.25,lb*(1.0-smoothstep(0.0005,0.0016,abs(r.y-1.6068))));
	}
	ROUGHNESS=clamp(rug+(n2-0.5)*0.25,0.05,1.0); METALLIC=metal;
	float h=n2*0.0022+l*0.0016*pele+trama*0.00012*(1.0-pele);
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d=dot(dx,r1);
	NORMAL=normalize(abs(d)*NORMAL-sign(d)*(dFdx(h)*r1+dFdy(h)*r2));
}
