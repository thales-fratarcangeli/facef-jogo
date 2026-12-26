class_name Punhos extends Node3D
## As mãos nuas em primeira pessoa: socos alternados, guarda e, com o composto V, superforça.
const CAD := .36; const CAD_V := .44
var j; var lado := 0; var _golpe := -1.0; var _feriu := false; var guarda := 0.0; var super_ := false; var _maos := []; var _luz: OmniLight3D; var _t := 0.0; var baixa := 0.0
func montar(luva: Material) -> void:
	for l: float in [-1.0, 1.0]:
		var e := Node3D.new(); add_child(e); var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mao_punho.res"); m.material_override = luva; m.rotation.y = PI / 2; m.layers = 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.add_child(m); _maos.append([e, l])
	_luz = OmniLight3D.new(); _luz.light_color = Color(.35, .75, 1); _luz.omni_range = 5; _luz.light_energy = 0; _luz.position = Vector3(0, -.1, -.6); add_child(_luz)
func socar() -> bool:
	if _golpe >= 0: return false
	_golpe = 0.0; _feriu = false; lado = 1 - lado; Jogo.tocar("arremesso", -7 if not super_ else -1, randf_range(1.5, 1.8) if not super_ else .9); j._acao("soco")
	return true
func _por(e: Node3D, l: float, pulso: Vector3, vira: float, cot: Vector3) -> void:
	## O antebraço vem sempre do cotovelo; `vira` gira o punho de polegar para cima até de palma para baixo.
	var f := Vector3(-.084 * l, -.144, .986).normalized(); var v := (cot - pulso).normalized(); var s := (Vector3.UP * (1 - vira) + Vector3(l, .15, 0) * vira).normalized(); var e2 := (Vector3.UP - f * f.y).normalized(); var g := (s - v * s.dot(v)).normalized()
	var b := Basis(v, g, v.cross(g)) * Basis(f, e2, f.cross(e2)).transposed(); e.transform = Transform3D(b * Basis.from_scale(Vector3(l, 1, 1) * 1.02), pulso)
func animar(dt: float, defende: bool, bal: Vector2, bob: float, amp: float) -> void:
	_t += dt; guarda = move_toward(guarda, 1.0 if defende and _golpe < 0 else 0.0, dt * 7); var u := 0.0; var cad := CAD_V if super_ else CAD
	if _golpe >= 0:
		_golpe += dt; u = smoothstep(0, .09, _golpe) * (1 - smoothstep(.14, cad - .03, _golpe))
		if _golpe >= .08 and not _feriu: _feriu = true; j.acertar_soco()
		if _golpe >= cad: _golpe = -1.0
	_luz.light_energy = move_toward(_luz.light_energy, (1.6 + sin(_t * 9) * .4 + u * 1.5) if super_ else 0.0, dt * 20)
	for q in _maos:
		var l: float = q[1]; var meu: bool = (l < 0) == (lado == 0); var a := u if meu else 0.0; var g := guarda
		var p := Vector3(-.165 * l, -.195, -.40 if l < 0 else -.45).lerp(Vector3(-.085 * l, -.085, -.33), g).lerp(Vector3(-.02 * l, -.075, -.74), a)
		if meu and _golpe >= 0 and _golpe < .05: p.z += .05
		if not meu: p.z += .05 * u; p.y -= .02 * u
		p += Vector3(sin(bob + l) * .009, -absf(cos(bob)) * .012, 0) * amp + Vector3(sin(_t * 1.3 + l) * .003, sin(_t * 1.9 + l * 2) * .005, 0) + Vector3(-bal.x * .22, bal.y * .22, 0) + Vector3(0, -.42, .06) * baixa
		if super_: p += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * .0012
		_por(q[0], l, p, lerpf(.25, 1.0, a), Vector3(-.30 * l, -.62, .05).lerp(Vector3(-.17 * l, -.34, -.10), a))
