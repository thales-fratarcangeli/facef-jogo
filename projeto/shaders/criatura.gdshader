shader_type spatial;
render_mode cull_disabled;
// Facef, o livro possuído: pelúcia azul imunda, páginas manchadas, olhos injetados.
uniform sampler2D pele : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D couro : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float ferida = 0.0; uniform float furia = 0.0; uniform float vivo = 1.0;
uniform vec4 furos[32]; uniform int n_furos = 0; uniform int caidas = 0; uniform int so = 0; // estrago dos tiros e partes que caíram
varying float furo; varying vec3 r; varying vec3 rn; varying flat float peca;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; peca=floor(COLOR.r*8.0+0.5);
	furo=0.0; float fundo=0.0;
	for(int i=0;i<n_furos;i++){ float q=1.0-distance(r,furos[i].xyz)/furos[i].w; if(q>furo){ furo=q; fundo=furos[i].w; } }
	VERTEX-=NORMAL*smoothstep(0.12,0.75,furo)*min(fundo*0.62,(peca>4.5&&peca<5.5)?0.016:0.075);
}
bool na_parte(int k, float n){ if(k==2) return r.x>0.33&&r.y<1.08+n; return r.y>1.93+n&&((k==1)?r.x<0.03:r.x>=0.03); }
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,p.xy).rgb*w.z; }
void fragment(){
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z;
	float n1=tri(ruido,r*1.3,w).r, n2=tri(ruido,r*4.0+0.4,w).r, fio=tri(ruido,r*vec3(11.0,3.0,11.0),w).r, l=dot(tri(couro,r*5.0,w),vec3(0.33));
	float sang=smoothstep(0.53,0.62,n1*0.6+n2*0.4+0.16*(1.0-smoothstep(0.0,0.35,abs(r.y-1.18)))*step(0.0,r.z)+ferida*0.10);
	float bor=0.0;
	if(so>0||caidas>0){ float nn=(n2-0.5)*0.10;
		for(int k=1;k<=3;k++){ bool d=na_parte(k,nn);
			if(so==k&&!d) discard;
			if(so==0&&(caidas&(1<<k))!=0){ if(d) discard; if(na_parte(k,nn-((k==2)?-0.05:0.035))) bor=1.0; } } }
	vec3 c; float rg=0.9, h=n2*0.003; vec3 e=vec3(0.0); float pulso=0.65+0.35*sin(TIME*(2.5+furia*5.0)+r.y*7.0);
	if(peca<0.5){ c=mix(vec3(0.006,0.014,0.085),vec3(0.018,0.055,0.40),fio*1.25)*(0.45+n1*1.0); c=mix(c,vec3(0.012,0.010,0.012),smoothstep(0.50,0.64,n1)*0.75); c=mix(c,vec3(0.085,0.006,0.008),sang*0.9); rg=mix(0.92,0.35,sang); h=fio*0.007;
		float ra=(1.0-smoothstep(0.0,0.012+furia*0.012+ferida*0.03,abs(n2-0.5)))*smoothstep(0.50-ferida*0.10,0.62,n1+ferida*0.05); e=vec3(1.0,0.13,0.03)*ra*pulso*(0.8+furia*2.6); }
	else if(peca<1.5){ c=vec3(0.014,0.013,0.016)*(0.6+l*2.0); rg=0.50; h=l*0.003; }
	else if(peca<2.5){ c=mix(vec3(0.42,0.34,0.20),vec3(0.10,0.055,0.03),smoothstep(0.35,0.7,n2)); c=mix(c,vec3(0.16,0.01,0.008),sang*0.5); if(r.y>1.88) c=mix(vec3(0.035,0.030,0.034),vec3(0.20,0.16,0.12),smoothstep(0.4,0.7,n2)); rg=0.32; }
	else if(peca<3.5){ float lin=step(0.55,fract(r.z*62.0+0.2)); c=vec3(0.50,0.43,0.29)*(0.45+n1*0.8)*(0.65+0.35*lin); c=mix(c,vec3(0.11,0.055,0.02),smoothstep(0.50,0.68,n2)); c=mix(c,vec3(0.13,0.006,0.006),sang); rg=0.95; }
	else if(peca<4.5){ float s=sign(r.x-0.03); vec2 q=vec2(r.x-0.030-s*0.082,r.y-1.683); float d=length(q); float an=atan(q.y,q.x);
		c=vec3(0.34,0.31,0.24); float ve=smoothstep(0.60,0.95,sin(an*17.0+n2*14.0+s)*0.5+0.5)*smoothstep(0.030,0.085,d); c=mix(c,vec3(0.38,0.02,0.015),ve*0.85+smoothstep(0.065,0.10,d)*0.45);
		float iris=1.0-smoothstep(0.030,0.034,d), fenda=1.0-smoothstep(0.75,1.0,length(q/vec2(0.0085,0.027)));
		c=mix(c,vec3(0.02),iris); e=vec3(1.0,0.16,0.02)*iris*(1.0-fenda)*(1.3+furia*3.0)*(0.5+0.5*smoothstep(0.004,0.030,d)); c=mix(c,vec3(0.0),fenda); rg=0.10; h=0.0; }
	else if(peca<5.5){ c=vec3(0.46,0.43,0.37)*(0.5+n1*0.7+fio*0.25); c=mix(c,vec3(0.10,0.08,0.06),smoothstep(0.50,0.66,n2)*0.7); float u=1.0-smoothstep(0.60,0.80,r.y); c=mix(c,vec3(0.15,0.007,0.007),max(sang,u*0.75*step(0.3,abs(r.x)))); rg=0.72; h=fio*0.002; }
	else if(peca<6.5){ float li=smoothstep(0.10,0.17,r.z); c=mix(vec3(0.025,0.002,0.003),vec3(0.42,0.018,0.022)*(0.6+l),li); rg=0.18; h=l*0.004; e=vec3(1.0,0.10,0.02)*(1.0-li)*(0.10+furia*0.35)*pulso; }
	else { c=vec3(0.010,0.009,0.012)*(0.5+fio); rg=0.85; h=fio*0.006; }
	// carne viva dentro dos buracos e nos cotos
	float dil=furo+(n2-0.5)*0.55+(fio-0.5)*0.25; float carne=max(smoothstep(0.24,0.34,dil),bor)*step(0.02,furo+bor); float beira=smoothstep(0.06,0.20,dil)*step(0.02,furo);
	c=mix(c,vec3(0.030,0.004,0.005),beira*0.85); vec3 viva=mix(vec3(0.20,0.006,0.007),vec3(0.46,0.045,0.030),smoothstep(0.35,0.7,fio))*(0.55+l*1.6); viva=mix(viva,vec3(0.50,0.36,0.22),smoothstep(0.60,0.72,n1*0.5+fio*0.5)*0.55); viva*=1.0-0.55*smoothstep(0.5,0.95,furo);
	c=mix(c,viva,carne); rg=mix(rg,0.16,carne); e*=1.0-carne; h=mix(h,fio*0.012+l*0.008,carne)-smoothstep(0.12,0.75,furo)*0.045;
	if(!FRONT_FACING){ c=vec3(0.10,0.004,0.005)*(0.5+fio); rg=0.25; e=vec3(0.0); NORMAL=-NORMAL; }
	ALBEDO=c; ROUGHNESS=rg; SPECULAR=0.5; EMISSION=e*vivo;
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d2=dot(dx,r1);
	NORMAL=normalize(abs(d2)*NORMAL-sign(d2)*(dFdx(h)*r1+dFdy(h)*r2)*0.55);
}
