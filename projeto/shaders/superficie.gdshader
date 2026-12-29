shader_type spatial;
// Superfícies do hospital: textura fotográfica + sujeira, mofo e umidade em espaço de mundo.
uniform sampler2D t_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 tom : source_color = vec3(1.0);
uniform float sujeira = 0.6;
uniform float umidade = 0.0;
uniform float barra = 0.0; // escurece perto do chão
uniform sampler2D espelho : filter_linear, repeat_disable; // reflexo planar das poças
uniform float espelha = 0.0; uniform float plano = 0.0; uniform float relevo = 1.0; uniform float preso = 0.0; // 1 = as manchas andam com o objeto
uniform float rola = 0.0; uniform float esc = 2.0; // chão que corre: metros já andados e tamanho do ladrilho
varying vec3 mundo; varying vec3 suja; varying vec3 nl;
varying vec3 nm;
void vertex(){ mundo=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; nm=mat3(MODEL_MATRIX)*NORMAL; suja=preso>0.5?VERTEX:mundo; nl=preso>0.5?NORMAL:nm; }
void fragment(){
	vec2 q = abs(nl.y)>0.5 ? suja.xz-vec2(0.0,rola) : vec2(suja.x+suja.z, suja.y); vec2 UV0=UV-vec2(0.0,rola/esc);
	float a=texture(ruido,q*0.11).r, b=texture(ruido,q*0.37+0.3).r;
	float s=smoothstep(0.42,0.72,a*0.65+b*0.35)*sujeira;
	s=clamp(s+barra*(1.0-smoothstep(0.0,0.55,suja.y+(b-0.5)*0.5))*0.7,0.0,1.0);
	// Relevo: a oclusão da foto serve de altura; o olhar desloca a textura nas partes fundas (mapa de relevo)
	vec3 vt=vec3(dot(VIEW,TANGENT),dot(VIEW,BINORMAL),dot(VIEW,NORMAL)); float perto=1.0-smoothstep(4.0,9.0,-VERTEX.z);
	vec2 uv=UV0; if(perto>0.01){ float fundo=1.0-texture(t_arm,UV0).r; uv-=vec2(vt.x,-vt.y)/max(vt.z,0.35)*fundo*0.030*relevo*perto; }
	vec3 arm=texture(t_arm,uv).rgb;
	ALBEDO=texture(t_cor,uv).rgb*tom*mix(vec3(1.0),vec3(0.24,0.20,0.14),s);
	float p=smoothstep(0.54,0.62,texture(ruido,q*0.07+0.6).r)*umidade;
	float fino=texture(ruido,q*2.9+0.17).r, medio=texture(ruido,q*0.9+0.71).r; // ruído procedural: grão, manchas e desgaste
	ALBEDO*=0.86+0.28*fino*mix(1.0,medio*1.6,0.5);
	ROUGHNESS=mix(clamp(arm.g+s*0.1+(medio-0.5)*0.34+(fino-0.5)*0.14,0.12,1.0),0.05,p);
	ALBEDO*=mix(1.0,0.55,p);
	METALLIC=arm.b; AO=arm.r; AO_LIGHT_AFFECT=0.35;
	NORMAL_MAP=mix(texture(t_nor,uv).rgb,vec3(0.5,0.5,1.0),p*0.85);
	if(perto>0.01){ // bump: o mesmo ruído levanta e afunda a superfície
		float h=(fino*0.0022+medio*0.0050)*(1.0-p*0.9)*perto*relevo; vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX); vec3 r1=cross(dy,NORMAL), r2=cross(NORMAL,dx); float d=dot(dx,r1);
		vec3 bn=abs(d)*NORMAL-sign(d)*(dFdx(h)*r1+dFdy(h)*r2)*0.8; if(dot(bn,bn)>1e-20) NORMAL=normalize(bn);
	}
	if(espelha>0.5 && nm.y>0.9 && abs(mundo.y-plano)<0.09 && p>0.01){
		vec2 e=vec2(SCREEN_UV.x,1.0-SCREEN_UV.y)+(vec2(b,a)-0.5)*0.012; float fr=0.10+0.90*pow(1.0-clamp(vt.z,0.0,1.0),4.0); EMISSION+=min(texture(espelho,e).rgb,vec3(6.0))*fr*p*0.9; SPECULAR=0.5*(1.0-p*0.6);
	}
}
