shader_type spatial;
// Pelagem dos bichos invocados, com veias de energia e materialização por ruído.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 cor : source_color = vec3(0.05); uniform vec3 cor2 : source_color = vec3(0.02); uniform vec3 osso : source_color = vec3(0.3,0.25,0.18); uniform vec3 brilho : source_color = vec3(0.1,1.0,0.3);
uniform vec3 olho = vec3(0.08,1.14,1.12); uniform float aparece = 1.0; uniform float forca = 1.0;
varying vec3 r; varying vec3 rn;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; }
vec3 tri(vec3 p, vec3 w){ return texture(ruido,p.zy).rgb*w.x+texture(ruido,p.xz).rgb*w.y+texture(ruido,p.xy).rgb*w.z; }
void fragment(){
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z;
	float n=tri(r*0.9,w).r, p=tri(r*vec3(9.0,2.0,3.2),w).r, n2=tri(r*2.6+0.3,w).r, du=step(0.5,COLOR.r), na=step(0.5,COLOR.g);
	float some=tri(r*1.7+0.7,w).r; float corte=mix(0.95,0.0,smoothstep(0.0,1.0,aparece)); if(some<corte) discard;
	vec3 c=mix(cor2,cor,smoothstep(0.35,0.68,n))*(0.35+p*1.35);
	ALBEDO=mix(mix(c,osso*(0.6+n2*0.7),du),vec3(0.012),na);
	ROUGHNESS=mix(mix(0.72+p*0.2,0.35,du),0.22,na);
	float veia=(1.0-smoothstep(0.0,0.016,abs(n2-0.5)))*smoothstep(0.46,0.60,n)*(1.0-du);
	float ol=1.0-smoothstep(0.012,0.022,distance(vec3(abs(r.x),r.yz),olho)*0.62);
	float borda=(1.0-smoothstep(0.0,0.05,some-corte))*step(0.001,corte);
	EMISSION=brilho*(veia*(1.1+0.6*sin(TIME*4.0+r.z*5.0))*forca+ol*9.0+borda*7.0);
	float h=p*0.006+n2*0.003; vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d=dot(dx,r1);
	NORMAL=normalize(abs(d)*NORMAL-sign(d)*(dFdx(h)*r1+dFdy(h)*r2)*0.7*(1.0-du));
}
