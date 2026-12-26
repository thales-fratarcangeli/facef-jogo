class_name Laser extends Node3D
## Raio que sai dos olhos do Facef: dois feixes que se juntam no alvo.
var grossura := 1.0; var nivel; var _f := []; var _luz: OmniLight3D; var _t := 0.0; var _marca := 0.0
func _ready() -> void:
	for x in [[.011, Color(9, 6.5, 5)], [.034, Color(3.2, .18, .06)]]:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = x[1]; m.albedo_color.a = 1.0 if x[0] < .02 else .55
		for k in 2: var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = x[0]; c.bottom_radius = x[0]; c.height = 1; c.radial_segments = 10; c.rings = 1; c.cap_top = false; c.cap_bottom = false; i.mesh = c; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); _f.append([i, k])
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .16, .05); _luz.omni_range = 6; add_child(_luz); visible = false
func tracar(olhos: Array, fim: Vector3, dt: float) -> void:
	visible = true; _t += dt; _marca -= dt; var g := (1.0 + sin(_t * 70) * .22) * grossura
	for x in _f:
		var a: Vector3 = olhos[x[1]]; var d := fim - a; var y := d.normalized(); var l := (Vector3.UP.cross(y) if absf(y.y) < .95 else Vector3.RIGHT).normalized()
		x[0].global_transform = Transform3D(Basis(l * g, y * maxf(.01, d.length()), l.cross(y) * g), (a + fim) / 2)
	_luz.global_position = fim + (olhos[0] - fim).normalized() * .25; _luz.light_energy = 9 * minf(g, 2)
	if _marca <= 0: _marca = .09; nivel._faiscas(fim, 6, Color(1, .35, .1), 4.5); nivel.fumaca(fim, .7)
func apagar() -> void: visible = false
