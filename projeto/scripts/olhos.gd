class_name Olhos extends Node3D
## Par de olhos com íris, brilho e pálpebras. Fica preso ao osso da cabeça; pisca e muda o olhar sozinho.
const IRIS := {"talao": Color(.20, .10, .035), "liro": Color(.10, .045, .015), "apu": Color(.12, .055, .02), "china": Color(.07, .035, .015), "ceo": Color(.10, .22, .34), "positanga": Color(.13, .22, .08)}
const VISTA := """shader_type spatial;
uniform vec3 iris : source_color; varying vec3 p;
void vertex(){ p=normalize(VERTEX); }
float rnd(float x){ return fract(sin(x*127.1)*43758.5); }
void fragment(){
	float d=length(p.xy)+step(p.z,0.0)*2.0; float a=atan(p.y,p.x)*14.0; float f=mix(rnd(floor(a)),rnd(floor(a)+1.0),smoothstep(0.0,1.0,fract(a)));
	vec3 c=mix(vec3(0.66,0.62,0.58),vec3(0.55,0.26,0.22),smoothstep(0.62,1.0,d)*0.7);
	float i=1.0-smoothstep(0.44,0.48,d); vec3 ic=iris*(0.7+f*1.1)*(1.0-0.65*smoothstep(0.36,0.47,d))+iris*0.7*(1.0-smoothstep(0.18,0.32,d));
	c=mix(c,ic,i); c=mix(c,vec3(0.004),1.0-smoothstep(0.17,0.20,d));
	c+=vec3(0.85)*(1.0-smoothstep(0.07,0.11,length(p.xy-vec2(-0.17,0.20))))*step(0.0,p.z);
	ALBEDO=c; ROUGHNESS=0.06; SPECULAR=0.7;
}"""
var _globos := []; var _cima := []; var _t := randf_range(1, 4); var _pisca := 1.0; var _olhar := Vector2.ZERO; var _alvo := Vector2.ZERO; var _to := 1.0
static func por(b: Boneco, id: String) -> void:
	var a := BoneAttachment3D.new(); b.esq.add_child(a); a.bone_name = "cabeca"; var o := Olhos.new(); a.add_child(o); o.montar(id)
func montar(id: String) -> void:
	var sh := Shader.new(); sh.code = VISTA; var mo := ShaderMaterial.new(); mo.shader = sh; mo.set_shader_parameter("iris", IRIS.get(id, IRIS.talao))
	var cor: Color = Elenco.L[id].cores[0][0]; var mp := StandardMaterial3D.new(); mp.albedo_color = Color(cor.r * .74, cor.g * .66, cor.b * .64); mp.roughness = .6
	for s in [-1.0, 1.0]:
		var e := Node3D.new(); e.position = Vector3(.0345 * s, .0845, .0830); e.scale = Vector3(1.22, 1, 1); e.rotation.y = .14 * s; add_child(e)
		var g := _esfera(.0142, false, mo); e.add_child(g); _globos.append(g)
		var c := _esfera(.0154, true, mp); e.add_child(c); _cima.append(c)
		var b := _esfera(.0152, true, mp); b.rotation = Vector3(PI + .52, 0, 0); e.add_child(b)
	_por_palpebra(0)
func _esfera(r: float, meia: bool, m: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var e := SphereMesh.new(); e.radius = r; e.height = r if meia else r * 2; e.is_hemisphere = meia; e.radial_segments = 28; e.rings = 14; i.mesh = e; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.visibility_range_end = 14; return i
func _por_palpebra(f: float) -> void: for c in _cima: c.rotation.x = lerpf(-.42 - _olhar.y * .4, .50, f)
func _process(dt: float) -> void:
	_t -= dt; _to -= dt; _pisca += dt / .16
	if _t < 0: _t = randf_range(1.8, 5.5); _pisca = 0.0
	if _to < 0: _to = randf_range(.6, 2.6); _alvo = Vector2(randf_range(-.28, .28), randf_range(-.12, .12)) if randf() < .6 else Vector2.ZERO
	_olhar = _olhar.lerp(_alvo, 1 - exp(-dt * 22)); for g in _globos: g.rotation = Vector3(-_olhar.y, _olhar.x, 0)
	_por_palpebra(sin(clampf(_pisca, 0, 1) * PI))
