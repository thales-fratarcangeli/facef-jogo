class_name Terceira extends Node3D
## Visão em terceira pessoa. O corpo é o mesmo que os amigos veem; a câmera fica atrás do ombro direito.
## Tiros, socos e interações continuam saindo do olho (j.camera): aqui a câmera só aponta para onde esse olhar bate.
const LONGE := 40.0
var j: Jogador; var cam: Camera3D; var corpo: Remoto; var ligada := false
var _dist := 2.0; var _lado := .5; var _foco := 8.0; var _clarao: MeshInstance3D
func _ready() -> void:
	corpo = Remoto.new(); corpo.eu = true; corpo.id = j.id; corpo.nivel = j.nivel; corpo.position = j.global_position; add_child(corpo)
	cam = Camera3D.new(); cam.near = .05; cam.far = j.camera.far; cam.cull_mask = 0xFFFFF & ~2; add_child(cam) # a camada 2 são os braços da primeira pessoa
	_clarao = j._clarao.duplicate(); _clarao.layers = 1; corpo._arma.add_child(_clarao); _camadas()
	# Luz só do corpo (camada 3), senão ele vira uma silhueta preta no escuro.
	var l := OmniLight3D.new(); l.light_cull_mask = 4; l.omni_range = 6; l.omni_attenuation = .6; l.light_energy = .55; l.light_color = Color(.86, .90, 1); l.light_specular = .3; l.light_volumetric_fog_energy = 0; l.position = Vector3(-.7, .7, .1); cam.add_child(l)
	if j.nivel.reator_usado and j.nivel.reator_dono == j.nivel.meu_id(): blindar()
func _camadas() -> void:
	## Camada 3: a lanterna, que sai de dentro da cabeça, não ilumina o próprio corpo nem faz sombra dele.
	for g in corpo._b.find_children("*", "GeometryInstance3D", true, false) + corpo._arma.find_children("*", "GeometryInstance3D", true, false): if g != _clarao: g.layers = 4
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("visao") and not e.is_echo() and not j.nivel.em_cena: Jogo.op.terceira = not Jogo.op.terceira; Jogo.salvar()
func blindar() -> void: if corpo: corpo._b.armadura(); _camadas()
func agir(a: String) -> void:
	if a == "soco": corpo._soco = 0.0; corpo._lado = -corpo._lado
	elif not a.begins_with("arma_") and a != "investida": corpo._acao = a; corpo._ta = 0.0
func ponta() -> Vector3: return _clarao.global_position
func _physics_process(_dt: float) -> void:
	if not ligada: return
	corpo.moto = j.moto; corpo._metra.visible = j.pesada; corpo._kat.visible = j.espada; corpo._leve.visible = not j.pesada and not j.espada
	if j.pesada and j._metra.giro > .3: corpo._atirando = .2
	if j._corte >= 0 and j._corte < .05: corpo._corte = j._corte
	if j._doze and j._cad > 0: corpo._tiro = j.A.cad - j._cad
	corpo.receber(j.global_position, j.rotation.y, j._pitch, Vector2(j.velocity.x, j.velocity.z).length(), (1 if j.agachado else 0) | (4 if j.morto else 0) | (8 if j.montado else 0), j.vida, [])
func _process(dt: float) -> void:
	ligada = Jogo.op.terceira
	if ligada and j.camera.current: cam.make_current()
	elif not ligada and cam.current: j.camera.make_current()
	if not cam.current: corpo.visible = false; return # primeira pessoa ou cutscene
	_clarao.visible = j._clarao.visible; _clarao.position = Vector3(0, .05, -.72) if j.A.som == "tiro_doze" else j.A.boca; _clarao.scale = j._clarao.scale; _clarao.rotation = j._clarao.rotation
	var esp := get_world_3d().direct_space_state; var b := j.camera.global_basis; var a := smoothstep(0, 1, j._ads)
	var olho := j.global_position + Vector3.UP * ((1.98 if j.montado else j._alt) + .08); if j.morto: olho = j.global_position + Vector3.UP * 1.2; b = Basis.from_euler(Vector3(-.45, j.rotation.y, 0))
	# Ombro e distância encolhem quando há parede atrás.
	var quer_l := lerpf(.52, .44, a); var quer_d := 4.2 if j.montado or j.voando else (3.4 if j.moto else lerpf(2.3, 1.25, a)); var lado := _livre(esp, olho, b.x, quer_l)
	_lado = lado if lado < _lado else lerpf(_lado, lado, 1 - exp(-dt * 8)); var ombro := olho + b.x * _lado; var d := _livre(esp, ombro, b.z, quer_d)
	_dist = d if d < _dist else lerpf(_dist, d, 1 - exp(-dt * 6)); cam.global_position = ombro + b.z * _dist
	var o := j.camera.global_position; var r := esp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o - b.z * LONGE, 3 | 16))
	_foco = lerpf(_foco, clampf(o.distance_to(r.position), 1.2, LONGE) if r else LONGE, 1 - exp(-dt * 16)); var alvo := o - b.z * _foco
	if j.morto: alvo = j.global_position + Vector3.UP * .4
	if absf((alvo - cam.global_position).normalized().y) < .995: cam.look_at(alvo)
	else: cam.global_basis = b
	cam.fov = lerpf(j.camera.fov, maxf(j.camera.fov, 56), a); cam.far = j.camera.far; corpo.visible = _dist > .55
func _livre(esp: PhysicsDirectSpaceState3D, de: Vector3, dir: Vector3, quer: float) -> float:
	var r := esp.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + dir * (quer + .22), 1)); return maxf(0.0, de.distance_to(r.position) - .22) if r else quer
