class_name Doze
## Escopeta calibre 12 de bombeamento (Remington M31). Cano para +X e origem no gatilho, como as outras armas.
const BAGOS := 9; const ESPALHA := .042; const BOMBA0 := .27 # BOMBA0: segundos entre o tiro e o bombeamento
static func modelo() -> Node3D:
	var m: Node3D = load("res://assets/modelos/doze/doze.gltf").instantiate()
	for g in m.find_children("*", "MeshInstance3D", true, false): g.set_meta("doze", true)
	return m
static func bomba(m: Node3D) -> Node3D: return m.find_child("Bomba*", true, false)
static func curso(u: float) -> float: return smoothstep(BOMBA0, BOMBA0 + .11, u) * (1 - smoothstep(BOMBA0 + .17, BOMBA0 + .30, u)) # 0 na frente, 1 puxada
static func atirar(j, dir: Vector3, b: Basis, o: Vector3) -> Dictionary:
	## Nove bagos em cone. O dano de cada alvo é somado e aplicado uma vez; as paredes levam um furo por bago.
	var esp: PhysicsDirectSpaceState3D = j.get_world_3d().direct_space_state; var alvos := {}; var parede := {}; var prim := {}; var ab := lerpf(ESPALHA, ESPALHA * .6, j._ads)
	for k in BAGOS:
		var a := k * TAU / 8 + randf() * .5; var q := (ab * randf_range(.55, 1.0)) if k > 0 else 0.0; var d := (dir + b.x * cos(a) * q + b.y * sin(a) * q).normalized()
		var r := esp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 60, 3 | 16)); if not r: continue
		if r.collider.has_method("levar_tiro"):
			var t: Array = alvos.get_or_add(r.collider, [0, r.position, d]); t[0] += 1
			if t[0] > 1 and j.nivel.facef == r.collider and t[0] % 2 == 0: r.collider.ser_ferido(r.position, d, .8)
		elif k == 0: parede = r
		else: j.nivel.decalque("buraco", r.position, r.normal, .10, true, r.collider as Node3D)
		if k == 0 or prim.is_empty(): prim = r
	for c in alvos: if is_instance_valid(c): var t: Array = alvos[c]; c.levar_tiro(t[1], t[2], j.A.dano * t[0]); prim = {"position": t[1], "normal": -t[2], "collider": c}
	if parede: j.nivel.impacto(parede.position, parede.normal, parede.collider)
	return prim
