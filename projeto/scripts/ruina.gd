class_name Ruina extends Node3D
## A faculdade depois do raio do satélite: sem teto, paredes quebradas, entulho e fogo. As paredes que sobram ainda barram o corpo, mas dá para ver e atirar por cima.
var nivel; var _fogos := []; var _t := 0.0
static var _sb: Shader
static func _fogo_real() -> Shader:
	## Quadros de uma simulação de fluido de verdade (ferramentas/explosao/simula.py), 8 x 8, com luz e fumaça separadas.
	if _sb: return _sb
	_sb = Shader.new(); _sb.code = """shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D quadros : filter_linear, repeat_disable; uniform sampler2D fundo : hint_depth_texture, filter_nearest; uniform float idade=0.0; uniform float giro=0.0; uniform float lado=1.0; uniform float fogo=1.0; uniform float luz=0.16; uniform float macio=1.0; uniform vec3 tinta=vec3(1.0);
varying vec3 vp;
vec4 q(vec2 u, float k){ k=clamp(floor(k),0.0,63.0); u=clamp(u,0.004,0.996); return texture(quadros,(vec2(mod(k,8.0),floor(k/8.0))+u)/8.0); }
void vertex(){ vec3 e=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.0); float c=cos(giro),s=sin(giro); vec2 p=VERTEX.xy; p=vec2(c*p.x-s*p.y,s*p.x+c*p.y); MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*e.x,INV_VIEW_MATRIX[1]*e.y,INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); VERTEX=vec3(p,0.0); vp=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 u=UV; if(lado<0.0) u.x=1.0-u.x; float k=idade*63.0; vec4 t=mix(q(u,k),q(u,k+1.0),fract(k)); vec3 c=t.rgb*t.rgb*8.0; float cinza=min(c.r,min(c.g,c.b));
	vec3 quente=(c-cinza); ALBEDO=quente*fogo*tinta*1.5+vec3(cinza)*luz*vec3(1.0,.93,.86);
	float d=texture(fundo,SCREEN_UV).r; vec4 w=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,d,1.0); float perto=clamp((vp.z-w.z/w.w)/macio,0.0,1.0);
	ALPHA=clamp(t.a*1.15,0.0,1.0)*perto*smoothstep(1.0,.72,idade)*smoothstep(.15,1.2,-vp.z);
}"""
	return _sb
static func _chapa(pai: Node3D, p: Vector3, r: float, dur: float, sobe: float, fogo := 1.0, luz := .16, giro := 0.0, tinta := Vector3.ONE, de := 0.0) -> void:
	var i := MeshInstance3D.new(); var e := QuadMesh.new(); e.size = Vector2(2, 2); i.mesh = e; var m := ShaderMaterial.new(); m.shader = _fogo_real(); m.set_shader_parameter("quadros", load("res://assets/gerados/explosao_%d.png" % randi_range(1, 2)))
	for x in [["giro", giro], ["lado", 1.0 if randf() < .5 else -1.0], ["fogo", fogo], ["luz", luz], ["macio", r * .35], ["idade", de], ["tinta", tinta]]: m.set_shader_parameter(x[0], x[1])
	i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); pai.add_child(i); i.global_position = p; i.scale = Vector3.ONE * r * .7
	var t := i.create_tween().set_parallel(); t.tween_property(i, "scale", Vector3.ONE * r * 1.25, dur).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); t.tween_method(func(x: float): m.set_shader_parameter("idade", x), de, 1.0, dur); t.tween_property(i, "global_position:y", p.y + sobe, dur); t.chain().tween_callback(i.queue_free)
static func bola(pai: Node3D, p: Vector3, r: float, dur := 1.4, tinta := Vector3.ONE) -> void:
	## Explosão: fogo que rola e vira fumaça preta. As grandes levam várias camadas.
	_chapa(pai, p + Vector3.UP * r * .35, r * 1.35, dur * 1.7, r * .45, 1.0, .16, randf_range(-.2, .2), tinta)
	if r > 1.5:
		for k in 1 if Jogo.op.qualidade == 0 else 3: _chapa(pai, p + Vector3(randf_range(-.55, .55), randf_range(-.1, .5), randf_range(-.55, .55)) * r, r * randf_range(.7, .95), dur * randf_range(1.4, 2.0), r * .6, .9, .14, randf_range(-.8, .8), tinta)
static func poeira(pai: Node3D, p: Vector3, n: int, raio: float) -> void:
	## Nuvem de pó rente ao chão, que corre para fora.
	for k in n if Jogo.op.qualidade > 0 else n / 2:
		var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var i := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2, 2); i.mesh = q; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/gerados/fumaca.png"); m.albedo_color = Color(.36, .32, .28, 0); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.proximity_fade_enabled = true; m.proximity_fade_distance = 1.5; m.roughness = 1; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(i); i.global_position = p + d * randf() * raio * .4; var s := randf_range(2.5, 5.0); var t := i.create_tween().set_parallel(); t.tween_property(i, "global_position", p + d * raio * randf_range(.7, 1.4) + Vector3.UP * randf_range(.5, 3.5), 3.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO); t.tween_property(i, "scale", Vector3.ONE * s, 3.8).from(Vector3.ONE * s * .3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART); t.tween_property(m, "albedo_color:a", .55, .35).set_delay(randf() * .2); t.tween_property(m, "albedo_color:a", 0.0, 2.4).set_delay(1.5); t.chain().tween_callback(i.queue_free)
static func onda(pai: Node3D, p: Vector3, r: float) -> void:
	var i := MeshInstance3D.new(); var e := TorusMesh.new(); e.inner_radius = .86; e.outer_radius = 1.0; e.rings = 64; i.mesh = e; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = Color(1.0, .8, .6, .10); i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pai.add_child(i); i.global_position = p
	var t := i.create_tween().set_parallel(); t.tween_property(i, "scale", Vector3(r, r * .25, r), .9).from(Vector3.ONE * .3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(m, "albedo_color:a", 0.0, .9); t.chain().tween_callback(i.queue_free)
static func destrocos(pai: Node3D, p: Vector3, n: int, area: Vector3, forca: float, m: Material, chao := 0.0) -> void:
	for k in n:
		var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(randf_range(.25, 1.3), randf_range(.12, .3), randf_range(.25, 1.1)); i.mesh = b; i.material_override = m; pai.add_child(i); var o := p + Vector3(randf_range(-1, 1), randf_range(0, 1), randf_range(-1, 1)) * area; i.global_position = o
		var v := (o - p) * randf_range(.3, .7) + Vector3(randf_range(-.4, .4), randf_range(.7, 1.5), randf_range(-.4, .4)) * forca; var g := Vector3(randf_range(-7, 7), randf_range(-7, 7), randf_range(-7, 7))
		var t := i.create_tween(); t.tween_method(func(s: float): i.global_position = o + v * s + Vector3.DOWN * 5.5 * s * s; i.rotation = g * s; if i.global_position.y < chao - .5: i.visible = false, 0.0, 4.0, 4.0); t.tween_callback(i.queue_free)
static func chama(pai: Node3D, p: Vector3, tam := 1.0, com_luz := true) -> OmniLight3D:
	var f := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2(.75, 1.0) * tam; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/gerados/fumaca.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; q.material = m; f.mesh = q
	f.amount = 16; f.lifetime = .95; f.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; f.emission_sphere_radius = .35 * tam; f.direction = Vector3.UP; f.spread = 14; f.gravity = Vector3(0, 1.6 * tam, 0); f.initial_velocity_min = .5 * tam; f.initial_velocity_max = 1.3 * tam; f.scale_amount_min = .6; f.scale_amount_max = 1.2; f.angle_max = 360
	var c := Curve.new(); c.add_point(Vector2(0, .5)); c.add_point(Vector2(.25, 1)); c.add_point(Vector2(1, .1)); f.scale_amount_curve = c; var g := Gradient.new(); g.set_color(0, Color(2.6, 1.5, .5, .9)); g.set_color(1, Color(.5, .04, .0, 0)); g.add_point(.45, Color(1.9, .55, .10, .8)); f.color_ramp = g; f.preprocess = 1.0; f.visibility_range_end = 60; pai.add_child(f); f.position = p + Vector3.UP * .25 * tam
	if not com_luz: return null
	var l := OmniLight3D.new(); l.light_color = Color(1, .48, .16); l.light_energy = 3.2 * tam; l.omni_range = 7.5 * tam; l.distance_fade_enabled = true; l.distance_fade_begin = 26; l.distance_fade_length = 8; pai.add_child(l); l.position = p + Vector3.UP * 1.0 * tam; l.set_meta("e", l.light_energy); return l

func corte(p: Vector3) -> float:
	## Altura que sobrou da parede. Igual em todas as máquinas e nunca abaixo de 1 m, para ninguém pular.
	var h := 1.55 + .45 * sin(p.x * .83 + 1.3) * sin(p.z * .71 + .7) + .30 * sin(p.x * 2.9 + p.z * 2.3) + .16 * sin(p.x * 9.7 + p.z * 8.1)
	return clampf(h, 1.0, 2.5) * (1.9 if p.z < nivel._pz[11] and p.x > nivel._px[12] and p.x < nivel._px[nivel.MEZ] else 1.0)
func _ready() -> void:
	var n = nivel; var cai := []
	for c in n.get_children(): # o que estava no teto ou pendurado em parede que caiu
		if not (c is Node3D) or c == self or (c is Porta) or (c is Criatura) or (c is Mini) or (c is Remoto) or (c is Bujao) or (c is Satelite) or c == n.jogador: continue
		if (c is StaticBody3D) and c.get_child_count() == 1: continue # colisão pura (colunas, corrimão)
		if c.position.z > n._pz[32] + .2: continue # o laboratório é um porão: aguenta
		var b: float = n.altura(c.position); var h: float = c.position.y - b
		if h > 2.2 or (h > 1.0 and h + .2 > corte(c.position)): cai.append(c)
	for k in ["reboco", "azulejo", "teto"]: cai.append(n.get_node(k))
	for c in cai:
		if c is CollisionObject3D: c.collision_layer = 0
		for q in c.find_children("*", "CollisionObject3D", true, false): q.collision_layer = 0
		n.remove_child(c); c.queue_free()
	n._piscam.clear()
	for p in n.portas: p.aberta = true; p.visible = false; p.corpo.collision_layer = 0
	for k in n._salas: for x in n._salas[k]: if is_instance_valid(x) and not x.is_queued_for_deletion(): x.visible = true
	n._vis.clear(); for x in n.bujoes + n.minis + n.bichos + n.fantoches + [n.facef]: if is_instance_valid(x): x.visible = true
	for f in [n.facef]: if is_instance_valid(f) and f.modo != f.M.CHAO: f._cair()
	_paredes(); _entulho(); _ceu()
	for l in [[3, 5, 0, -.7], [8, 5, .4, .6], [2, 2, -1.5, 1.0], [6, 2, 2.4, 2.6], [10, 2, 2.6, 1.5], [2, 8, 1.6, 2.2], [10, 8, -2.8, -2.0], [14, 2, .5, .2], [16, 9, 0, 0], [20, 5, .2, -2.8], [24, 5, .4, .6], [30, 5, 0, -.6], [23, 2, -2.9, 2.6], [27, 8, 2.4, 1.5], [31, 2, 0, 1.6], [6, 14, 0, 0], [14, 18, 0, .5], [19, 12, .4, 0], [27, 17, 0, 0], [4, 26, 0, 0], [9, 29, .5, 0], [16, 28, 0, 0], [23, 24, .3, 0], [29, 27, 0, 0], [16, 21, 0, .5]]:
		var o := chama(self, n.no_chao(Vector3(n._cx(l[0]) + l[2], 0, n._cz(l[1]) + l[3]), 0), randf_range(.75, 1.25)); _fogos.append(o)
	var a := AudioStreamPlayer.new(); a.stream = Jogo.laco("fogo"); a.volume_db = -14; add_child(a); a.play()
func _paredes() -> void:
	var n = nivel; var s := {}; for k in ["reboco", "azulejo"]: s[k] = SurfaceTool.new(); s[k].begin(Mesh.PRIMITIVE_TRIANGLES)
	var bloco := func(x0: float, x1: float, z0: float, z1: float, y: float) -> void:
		var h := corte(Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2)); var m := minf(h, 1.45)
		for w in [[Vector3(x0, y, z1), Vector3(x1 - x0, 0, 0)], [Vector3(x1, y, z0), Vector3(x0 - x1, 0, 0)], [Vector3(x1, y, z1), Vector3(0, 0, z0 - z1)], [Vector3(x0, y, z0), Vector3(0, 0, z1 - z0)]]:
			n._quad(s.azulejo, w[0], w[1], Vector3(0, m, 0), 1.6); if h > 1.46: n._quad(s.reboco, w[0] + Vector3(0, 1.45, 0), w[1], Vector3(0, h - 1.45, 0), 2.0)
		n._quad(s.reboco, Vector3(x0, y + h, z1), Vector3(x1 - x0, 0, 0), Vector3(0, 0, z0 - z1), 2.0)
	for z in mini(n._pz.size() - 1, 33): for x in 34:
		var t: String = n._c(x, z); if t != "#" and t != "D": continue
		var x0: float = n._px[x]; var x1: float = n._px[x + 1]; var z0: float = n._pz[z]; var z1: float = n._pz[z + 1]; var y: float = n.H if x >= n.MEZ and z < 11 else 0.0; var m := (x0 + x1) / 2
		var partes := [[x0, x1]] if t == "#" else [[x0, m - .55], [m + .55, x1]]
		for q in partes:
			var nx := maxi(1, roundi((q[1] - q[0]) / .34)); var nz := maxi(1, roundi((z1 - z0) / .34))
			for i in nx: for k in nz: bloco.call(lerpf(q[0], q[1], i / float(nx)), lerpf(q[0], q[1], (i + 1) / float(nx)), lerpf(z0, z1, k / float(nz)), lerpf(z0, z1, (k + 1) / float(nz)), y)
	# Laterais da escada e frente do mezanino continuam de pé
	for z in range(1, 10): for x in range(n.ESC0 - 1, n.MEZ):
		if n._c(x, z) == "#" or n._piso(x, z, n._px[x]) != n._piso(x, z, n._px[x + 1]): continue
		var x0: float = n._px[x]; var x1: float = n._px[x + 1]; var z0: float = n._pz[z]; var z1: float = n._pz[z + 1]
		for w in [[x, z - 1, Vector3(x0, 0, z0), Vector3(x1 - x0, 0, 0)], [x, z + 1, Vector3(x1, 0, z1), Vector3(x0 - x1, 0, 0)], [x + 1, z, Vector3(x1, 0, z0), Vector3(0, 0, z1 - z0)]]:
			if n._c(w[0], w[1]) == "#": continue
			var ha: float = n._piso(w[0], w[1], w[2].x); var hb: float = n._piso(w[0], w[1], w[2].x + w[3].x); if ha > .01 or hb > .01: n._face(s.reboco, w[2], w[3], ha, hb)
	for k in s: var i := MeshInstance3D.new(); i.mesh = s[k].commit(); i.material_override = n.mat("worn_plaster_wall", Color(.50, .46, .40), .95) if k == "reboco" else n.mat("rusty_painted_metal", Color(.20, .27, .29), .9); add_child(i); i.create_trimesh_collision()
func _entulho() -> void:
	var n = nivel; var b := BoxMesh.new(); b.size = Vector3.ONE; var pontos := []
	for k in 3200:
		var p := Vector3(randf_range(n._px[1], n._px[33]), 0, randf_range(n._pz[1], n._pz[32])); if n._celula(p.x, p.z) in ["#", "D"]: continue
		pontos.append(Transform3D(Basis.from_euler(Vector3(randf_range(-.5, .5), randf() * TAU, randf_range(-.5, .5))) * Basis.from_scale(Vector3(randf_range(.05, .34), randf_range(.03, .13), randf_range(.05, .28)) * (1.0 if k % 5 else 1.5)), n.no_chao(p, .02)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = b; mm.instance_count = pontos.size(); for i in pontos.size(): mm.set_instance_transform(i, pontos[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = n.mat("cracked_concrete_wall", Color(.40, .38, .35), .9); add_child(mi)
	# Terreno em volta e base do segundo andar, que agora aparecem
	var lx: float = n._px[-1]; var lz: float = n._pz[-1]; var ma: float = n._px[n.MEZ]; var ch := StandardMaterial3D.new(); ch.albedo_texture = load("res://assets/texturas/damaged_concrete_floor_diff.jpg"); ch.albedo_color = Color(.22, .19, .16); ch.roughness = .95; ch.uv1_triplanar = true; ch.uv1_scale = Vector3.ONE * .154
	# O terreno tem um buraco na escada do laboratório, que ficou de pé dentro de uma casinha de concreto
	var hx0: float = n._px[23]; var hx1: float = n._px[24]; var hz0: float = n._pz[33]; var hz1: float = n._pz[37]; var bx0 := lx / 2 - 130; var bx1 := lx / 2 + 130; var bz0 := lz / 2 - 130; var bz1 := lz / 2 + 130
	for q in [[bx0, bx1, bz0, hz0], [bx0, bx1, hz1, bz1], [bx0, hx0, hz0, hz1], [hx1, bx1, hz0, hz1]]: var pl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(q[1] - q[0], q[3] - q[2]); pl.mesh = pm; pl.material_override = ch; pl.position = Vector3((q[0] + q[1]) / 2, -.06, (q[2] + q[3]) / 2); add_child(pl)
	var con: Material = n.mat("concrete_wall_006", Color(.42, .40, .37), .9); var hz := (hz0 + hz1) / 2
	for q in [[Vector3(.22, 3.2, hz1 - hz0), Vector3(hx0 - .13, 1.6, hz)], [Vector3(.22, 3.2, hz1 - hz0), Vector3(hx1 + .13, 1.6, hz)], [Vector3(hx1 - hx0 + .5, 3.2, .22), Vector3((hx0 + hx1) / 2, 1.6, hz1 + .13)], [Vector3(hx1 - hx0 + .5, .2, hz1 - hz0 + .4), Vector3((hx0 + hx1) / 2, 3.14, hz)]]: var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(q[0]); i.position = q[1]; i.material_override = con; add_child(i)
	var base := MeshInstance3D.new(); var bb := BoxMesh.new(); bb.size = Vector3(lx - ma - .1, n.H - .06, n._pz[11]); base.mesh = bb; base.material_override = n.mat("concrete_wall_006", Color(.35, .33, .30), .9); base.position = Vector3((lx + ma) / 2 + .05, (n.H - .06) / 2, n._pz[11] / 2); add_child(base)
	for k in 9: var a := k * TAU / 9 + .3; chama(self, Vector3(lx / 2 + cos(a) * (lx / 2 + 9), 0, lz / 2 + sin(a) * (lz / 2 + 9)), randf_range(1.8, 3.0), false)
func _ceu() -> void:
	var a: Environment = nivel.amb; Ceu.por(a, "fogo", Color(.36, .15, .09)); a.background_color = Color(.085, .045, .032); a.ambient_light_color = Color(.95, .66, .50); a.ambient_light_energy = .62; a.fog_light_color = Color(.075, .040, .028); a.fog_density = .016
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.75, .7, 0); l.light_color = Color(1, .66, .44); l.light_energy = 1.1; l.shadow_enabled = Jogo.op.qualidade > 0; l.directional_shadow_max_distance = 35; add_child(l); nivel.jogador.camera.far = 120
func _process(dt: float) -> void:
	_t += dt; for i in _fogos.size(): var l: OmniLight3D = _fogos[i]; l.light_energy = l.get_meta("e") * (.8 + .22 * sin(_t * 9.3 + i * 2.1) + .16 * sin(_t * 23.0 + i))
var _fenda: MeshInstance3D
func fender(p: Vector3) -> void:
	## O chão racha de ponta a ponta do mapa, com lava no fundo.
	if _fenda: return
	var n = nivel; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var x: float = n._px[1]; var ant := []; var k := 0
	while x < n._px[33]:
		var z: float = (clampf(p.z, n._pz[1] + 1.5, n._pz[10] - 1.5) if p.z < n._pz[10] else clampf(p.z, n._pz[11] + 1.5, n._pz[32] - 1.5)) + sin(x * .55) * .55 + randf_range(-.28, .28); var l := randf_range(.16, .50); var y: float = n.altura(Vector3(x, 0, z)) + .035; var at := [Vector3(x, y, z - l), Vector3(x, y, z + l)]
		if not ant.is_empty(): for q in [[ant[0], 0], [at[0], 0], [at[1], 1], [ant[0], 0], [at[1], 1], [ant[1], 1]]: st.set_normal(Vector3.UP); st.set_uv(Vector2(q[0].x, q[1])); st.add_vertex(q[0])
		ant = at; x += .38; k += 1
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, cull_disabled; void fragment(){ float b=abs(UV.y-.5)*2.0; float o=.5+.25*sin(UV.x*5.0+TIME*1.4)+.25*sin(UV.x*13.0-TIME*2.1+UV.y*6.0); vec3 lava=mix(vec3(1.3,.16,.01),vec3(4.5,1.9,.35),o*(1.0-b)); ALBEDO=mix(lava,vec3(.02,.012,.01),smoothstep(.62,.80,b)); }"
	_fenda = MeshInstance3D.new(); _fenda.mesh = st.commit(); _fenda.material_override = m; _fenda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_fenda)
	for i in 7: var l := OmniLight3D.new(); l.light_color = Color(1, .35, .08); l.light_energy = 2.4; l.omni_range = 5.5; l.distance_fade_enabled = true; l.distance_fade_begin = 22; l.distance_fade_length = 8; add_child(l); var q: Vector3 = n.no_chao(Vector3(lerpf(n._px[1], n._px[33], (i + .5) / 7), 0, p.z), .5); l.position = q; l.set_meta("e", 2.4); _fogos.append(l)
