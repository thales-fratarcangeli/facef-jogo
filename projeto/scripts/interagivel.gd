class_name Interagivel extends StaticBody3D
## Qualquer coisa que o jogador possa usar olhando para ela.
var texto := ""
var acao: Callable
static func novo(t: String, tam: Vector3, f: Callable, solido := false) -> Interagivel:
	var i := Interagivel.new(); i.texto = t; i.acao = f
	i.collision_layer = 5 if solido else 4; i.collision_mask = 0
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = tam; c.shape = b; i.add_child(c)
	return i
