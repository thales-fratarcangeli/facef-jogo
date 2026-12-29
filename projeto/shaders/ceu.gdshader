shader_type sky;
// Céu fotografado em HDR (panorama), com tom e giro próprios de cada fase.
uniform sampler2D foto : filter_linear, repeat_enable; uniform vec3 tom = vec3(1.0); uniform float giro = 0.0; uniform float teto = 6.0; uniform float chao = 0.25; uniform float corta = 0.0; // corta: tira o horizonte da foto (prédios, mar)
void sky(){ vec3 d=EYEDIR; vec2 u=vec2(atan(d.x,-d.z)*0.15915494+0.5+giro, acos(clamp(corta>0.0?mix(corta,1.0,abs(d.y)):d.y,-1.0,1.0))*0.31830989); vec3 c=textureLod(foto,u,0.0).rgb; COLOR=min(c,vec3(teto))*tom*mix(chao,1.0,smoothstep(-0.06,0.01,d.y)); }
