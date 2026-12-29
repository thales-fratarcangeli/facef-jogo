shader_type spatial;
// Vidro de prédio com um cômodo de verdade atrás: paredes, teto, luminária, móveis e cortina, só na conta do olhar.
// COLOR: r = sorteio, g = acesa, b = largura/8, a = altura/8 (metros)
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
float h1(float n){ return fract(sin(n*127.1)*43758.5453); }
void fragment(){
	vec2 t=vec2(COLOR.b,COLOR.a)*8.0; float id=floor(COLOR.r*255.0+0.5); vec3 d=-vec3(dot(VIEW,TANGENT),-dot(VIEW,BINORMAL),dot(VIEW,NORMAL)); d.y=-dot(VIEW,normalize(cross(NORMAL,TANGENT))); d=normalize(d);
	vec3 o=vec3(UV.x*t.x,(1.0-UV.y)*t.y,0.0); vec3 lo=vec3(-0.7,-0.75,-3.4), hi=vec3(t.x+0.7,t.y+0.55,0.0); vec3 s=1.0/(d+vec3(1e-5)); vec3 a=max((lo-o)*s,(hi-o)*s); float k=min(min(a.x,a.y),a.z); vec3 p=o+d*k;
	float r1=h1(id+1.0), r2=h1(id+2.0), r3=h1(id+3.0), r4=h1(id+4.0); vec3 par=mix(vec3(0.62,0.52,0.38),vec3(0.42,0.52,0.56),r1)*mix(0.7,1.1,r2); vec3 c=par;
	if(a.y<=a.x && a.y<=a.z){ c=d.y>0.0?vec3(0.72):vec3(0.20,0.12,0.07); if(d.y>0.0 && length(p.xz-vec2(t.x*0.5,-1.6))<0.26) c=vec3(4.5); }
	else if(a.z<=a.x){ float mx=mix(0.0,t.x,r3); if(p.y<0.55 && abs(p.x-mx)<0.75) c=vec3(0.09,0.06,0.05)+r4*vec3(0.12,0.02,0.02); if(abs(p.x-t.x*r4)<0.32 && abs(p.y-1.35)<0.24) c=vec3(0.55,0.40,0.22)*(0.4+texture(ruido,p.xy*1.7).r); if(r2>0.72 && abs(p.x-t.x*(1.0-r3))<0.42 && p.y<1.35) c=vec3(0.05,0.035,0.03); }
	else { if(p.z<-1.2 && p.z>-2.1 && p.y<1.4 && r1>0.4) c=vec3(0.13,0.075,0.04); }
	float queda=1.0/(1.0+dot(p-vec3(t.x*0.5,t.y+0.3,-1.6),p-vec3(t.x*0.5,t.y+0.3,-1.6))*0.20); vec3 luz=mix(vec3(1.0,0.66,0.34),vec3(0.62,0.82,1.0),step(0.74,r3)); if(r4>0.93) luz=vec3(0.35,0.45,1.0)*(0.7+0.3*sin(TIME*9.0+id)*sin(TIME*3.7));
	vec3 dentro=c*luz*queda*COLOR.g*1.9+c*0.006;
	float pano=texture(ruido,vec2(o.x*2.3+id,0.3)).r; float abre=mix(0.05,0.5,r2)*t.x; if(r1>0.35 && (o.x<abre*0.6 || o.x>t.x-abre)) dentro=mix(vec3(0.55,0.42,0.30),vec3(0.42,0.10,0.08),r3)*(0.45+pano*0.8)*(COLOR.g*0.45*luz+0.008);
	float suj=texture(ruido,UV*0.8+r1).r; ALBEDO=vec3(0.012,0.015,0.018); ROUGHNESS=0.05+suj*0.16; METALLIC=0.0; SPECULAR=0.75; float fr=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),4.0); EMISSION=dentro*(1.0-fr*0.8)*(0.75+0.25*(1.0-suj));
}
