shader_type spatial;
uniform sampler2D couro : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 cor_luva : source_color = vec3(0.24,0.225,0.21); uniform vec3 cor_manga : source_color = vec3(0.27,0.29,0.265); uniform float camo = 0.0; uniform float metal = 0.0;
varying vec3 r; varying vec3 rn;
void vertex(){ r=CUSTOM0.xyz; rn=NORMAL; }
vec3 tri(sampler2D t, vec3 p, vec3 w){ return texture(t,p.zy).rgb*w.x+texture(t,p.xz).rgb*w.y+texture(t,p.xy).rgb*w.z; }
void fragment(){
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z;
	float l=dot(tri(couro,r*7.0,w),vec3(0.33)), n=tri(ruido,r*5.0,w).r, m=step(0.5,COLOR.r);
	float trama=sin(r.x*2600.0)*sin((r.y+r.z)*2600.0);
	vec3 mg=cor_manga; if(camo>0.5){ float a=tri(ruido,r*2.0+0.1,w).r, b=tri(ruido,r*2.7+0.55,w).r; mg=vec3(0.135,0.145,0.080); mg=mix(mg,vec3(0.062,0.082,0.045),step(0.52,a)); mg=mix(mg,vec3(0.105,0.072,0.043),step(0.56,b)); }
	ALBEDO=mix(cor_luva*(0.55+l*1.3)*(0.7+n*0.6),mg*(0.7+n*0.7+trama*0.10),m);
	ROUGHNESS=mix(0.48+n*0.25,0.95,m);
	if(metal>0.5){ ALBEDO=mix(cor_luva,cor_manga,m)*(0.75+n*0.45); ROUGHNESS=0.24+n*0.14; METALLIC=0.85; EMISSION=ALBEDO*0.03; }
	float h=mix(l*0.0010,trama*0.0001+n*0.0012,m)*(1.0-metal);
	vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d=dot(dx,r1);
	NORMAL=normalize(abs(d)*NORMAL-sign(d)*(dFdx(h)*r1+dFdy(h)*r2));
}
