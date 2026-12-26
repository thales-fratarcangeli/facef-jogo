shader_type canvas_item;
// Câmera: granulação, aberração cromática, vinheta e dor.
uniform sampler2D tela : hint_screen_texture, filter_linear, repeat_disable;
uniform float dor = 0.0; uniform float medo = 0.0; uniform float vida = 1.0;
float hash(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void fragment(){
	vec2 c=SCREEN_UV-0.5; float d=dot(c,c);
	vec2 o=c*d*(0.010+medo*0.030+dor*0.04);
	vec3 k=vec3(texture(tela,SCREEN_UV-o).r,texture(tela,SCREEN_UV).g,texture(tela,SCREEN_UV+o).b);
	float g=dot(k,vec3(0.3,0.59,0.11));
	k=mix(k,vec3(g),0.10+(1.0-vida)*0.55);
	k=mix(k*vec3(0.93,1.0,1.04),k*vec3(1.05,1.0,0.93),smoothstep(0.0,0.6,g));
	k+=(hash(SCREEN_UV*vec2(1280.0,720.0)+fract(TIME)*91.0)-0.5)*(0.035+medo*0.03);
	k*=1.0-smoothstep(0.12,0.62,d*(1.0+medo*0.5))*0.75;
	k=mix(k,vec3(0.22,0.0,0.0)*(0.4+g),clamp(dor*smoothstep(0.02,0.42,d)*1.6+(1.0-vida)*smoothstep(0.16,0.5,d)*0.6,0.0,0.92));
	COLOR=vec4(k,1.0);
}
