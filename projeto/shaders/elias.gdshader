shader_type spatial;
// Coxinha empanada: farinha dourada em relevo, luva, bota, cinto e sunga. UV/UV2 guardam a posição de descanso.
uniform sampler2D ruido : filter_linear_mipmap_anisotropic, repeat_enable; uniform float esc = 1.0; uniform float brilho = 0.0;
varying vec3 r; varying vec3 rn;
void vertex(){ r=vec3(UV,UV2.x); rn=NORMAL; }
float tri(vec3 p, vec3 w){ return texture(ruido,p.zy).r*w.x+texture(ruido,p.xz).r*w.y+texture(ruido,p.xy).r*w.z; }
void fragment(){
	vec3 w=pow(abs(normalize(rn)),vec3(4.0)); w/=w.x+w.y+w.z; const mat3 M=mat3(vec3(.36,.48,-.80),vec3(-.80,.60,0.0),vec3(.48,.64,.60)); vec3 q=M*r; float a=mix(tri(r*.9,w),tri(q*1.3+.4,w),.5), b=mix(tri(r*2.3+.3,w),tri(q*3.1+.6,w),.5), g=mix(tri(r*6.1+.7,w),tri(q*8.7+.2,w),.5);
	float braco=step(.5,UV2.y); float luva=braco*step(r.y,1.04); float bota=(1.0-braco)*step(r.y,.33); float cinto=(1.0-braco)*step(.945,r.y)*step(r.y,1.0); float sunga=(1.0-braco)*step(.70,r.y)*step(r.y,.945); float pano=clamp(luva+bota+cinto+sunga,0.0,1.0);
	vec3 massa=mix(vec3(.36,.135,.022),vec3(.62,.29,.055),smoothstep(.32,.66,a*.55+b*.45)); massa=mix(massa,vec3(.74,.42,.11),smoothstep(.52,.74,g)*.45); massa*=mix(.72,1.0,smoothstep(.28,.50,g)); massa=mix(massa,vec3(.17,.055,.012),smoothstep(.62,.82,b)*.35);
	vec3 c=mix(massa,vec3(.42,.012,.014),luva+bota); c=mix(c,vec3(.02,.02,.022),cinto); c=mix(c,vec3(.75,.74,.70),sunga*.0); c=mix(c,vec3(.035,.05,.16),sunga); c*=mix(1.0,.85+.3*b,pano);
	float h=mix(g*.006+b*.005,b*.0012,pano)*esc; vec3 px=dFdx(VERTEX), py=dFdy(VERTEX), n=normalize(NORMAL); vec3 r1=cross(py,n), r2=cross(n,px); float d=dot(px,r1); vec3 gr=sign(d)*(dFdx(h)*r1+dFdy(h)*r2); NORMAL=normalize(abs(d)*n-gr);
	ALBEDO=c; ROUGHNESS=mix(.62-.22*g,.42,pano); SPECULAR=.5; EMISSION=vec3(1.0,.62,.18)*brilho*(.35+pow(1.0-clamp(dot(n,VIEW),0.0,1.0),2.0)*2.2);
}
