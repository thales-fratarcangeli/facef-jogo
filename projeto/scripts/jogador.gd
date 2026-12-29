class_name Jogador extends CharacterBody3D
## Primeira pessoa: movimento, mira, tiro, recarga e lanterna. Teclado/mouse e controle.
const QUADRIL := Vector3(.115, -.150, -.31)
const ARMAS := {
	"pistola": {"pente": 8, "reserva": 64, "cad": .17, "dano": 1.0, "rec": 1.55, "som": "tiro", "som_rec": "recarga", "mira": Vector3(0, -.0775, -.25), "boca": Vector3(0, .074, -.21), "coice": 1.0, "fov": 54.0},
	"doze": {"pente": 8, "reserva": 56, "cad": .72, "dano": .85, "rec": 1.7, "som": "tiro_doze", "som_rec": "recarga", "mira": Vector3(0, -.137, -.20), "boca": Vector3(0, .085, -.80), "coice": 2.3, "fov": 58.0},
	"metralhadora": {"pente": 200, "reserva": 400, "cad": .06, "dano": .22, "rec": 3.4, "som": "tiro_metra", "som_rec": "metra_recarga", "mira": Vector3(.05, -.235, -.24), "boca": Metralhadora.BOCA, "coice": .5, "fov": 58.0}}
const MAOS_METRA := {"mao_direita": Vector3(0, .005, .02), "mao_fuzil_esquerda": Vector3(-.063, -.014, -.265)}
const POS_METRA := Vector3(.165, -.265, -.27)
var nivel; var hud
var camera: Camera3D; var cabeca: Node3D; var lanterna: SpotLight3D
var agachado := false; var balas := 8; var reserva := 64; var A: Dictionary; var id := "talao"; var vida := 100.0; var morto := false; var recarga_esp := 0.0; var usos_cena := 0; var kits := 1; var montado: Bicho; var _comer := -1.0; var _prato: Node3D; var _garrafa: Node3D; var _livro: Node3D; var _capas := []; var _inv_vel := 0.0; var _investe := -1.0; var _cad_b := 0.0
var _doze := false; var _esp := -1.0; var _soltou := false; var _joia: Node3D; var _luz_j: OmniLight3D; var _brilho: MeshInstance3D; var _sem_dano := 9.0; var _dor := 0.0; var _tremor := 0.0; var _soco := 0.0; var _cam_morte := 0.0; var _mao_d: Node3D; var _bomba: Node3D; var _mao0 := Vector3.ZERO; var _ajuste := Vector3.ZERO
var _pitch := 0.0; var _alt := 1.66; var _ads := 0.0; var _bob := 0.0; var _passo := 0; var _folego := 1.0; var _cansado := false
var _corre := false; var _corr_t := 0.0; var _recuo := Vector2.ZERO; var _coice := 0.0; var _cad := 0.0; var _rec := -1.0; var _balanco := Vector2.ZERO; var _parede := 0.0
var _arma: Node3D; var _slide: Node3D; var _slide0: Vector3; var _mag: Node3D; var _gatilho: Node3D; var _mao_e: Node3D; var _clarao: MeshInstance3D; var _luz: OmniLight3D
var tem_metra := false; var granadas := 2; var _lanca := false; var _gr: Node3D; var pesada := false; var _metra: Metralhadora; var _leve: Node3D; var _troca := -1.0; var _outra := [200, 400]; var _tiros := 0
var tem_katana := false; var espada := false; var _kat: Node3D; var _corte := -1.0; var _golpe := 0; var _feriu := false; var _rastro: MeshInstance3D; var _para := "leve"
var _col: CapsuleShape3D; var _raio: RayCast3D; var _tl := 0.0

var tp: Terceira
func _acao(a: String) -> void:
	## O gesto aparece no meu corpo em terceira pessoa e no boneco que os amigos veem.
	tp.agir(a); if Rede.ativo: Rede.r_acao.rpc(a)
var maos := 0; var _punhos: Punhos; var voando := false; var _invest := 0.0; var _vento: AudioStreamPlayer # 1 = mãos nuas, 2 = composto V
func so_maos(n: int) -> void:
	## Sem armas: elas ficaram no ônibus.
	maos = n; _troca = -1.0; _rec = -1.0; _esp = -1.0; _lanca = false; _gr.visible = false; _corte = -1.0; espada = false; if pesada: _empunhar(false)
	_metra.girar(false, 9); _arma.visible = false; _kat.visible = false; _joia.visible = false; if _livro: _livro.visible = false
	if _garrafa: _garrafa.visible = false
	if not _punhos: _punhos = Punhos.new(); _punhos.j = self; camera.add_child(_punhos); _punhos.montar(_luva)
	_punhos.super_ = n == 2; _punhos.visible = true; voando = false
	if n == 2 and not _vento: _vento = AudioStreamPlayer.new(); _vento.stream = Jogo.laco("voo"); _vento.volume_db = -60; add_child(_vento); _vento.play()
func _processo_maos(dt: float) -> void:
	_cad -= dt; _recuo = _recuo.lerp(Vector2.ZERO, 1 - exp(-dt * 7)); _balanco = _balanco.lerp(Vector2.ZERO, 1 - exp(-dt * 9)); _ads = 0; _coice = 0
	if Input.is_action_pressed("atirar") and _comer < 0: _punhos.socar()
	if Input.is_action_just_pressed("agachar") and not voando: _agachar()
	if Input.is_action_just_pressed("curar"): comer()
	if Input.is_action_just_pressed("lanterna"): lanterna.visible = not lanterna.visible; Jogo.tocar("lanterna", -8)
	if Input.is_action_just_pressed("especial"): hud.legenda("Agora o especial é o composto V!" if maos == 2 else "Sem as suas coisas não dá: ficou tudo no ônibus.", 2.0)
	hud.dica("")
	if Input.is_action_just_pressed("pular") or (Jogo.controle and Input.is_action_just_pressed("interagir")): _saltar()
	_interagir_maos(); hud.montaria("SUPERFORÇA" if maos == 2 else "MÃOS VAZIAS"); _animar(dt); hud.mira(1.0); _punhos.baixa = move_toward(_punhos.baixa, 1.0 if _comer >= 0 else 0.0, dt * 6); _punhos.animar(dt, Input.is_action_pressed("mirar"), _balanco, _bob, clampf(velocity.length() / 2.5, 0, 1.4) if not voando else .2)
func _interagir_maos() -> void:
	_raio.force_raycast_update(); var alvo = _raio.get_collider()
	if alvo is Interagivel: hud.dica("%s  %s" % [Jogo.tecla("interagir"), alvo.texto]); if Input.is_action_just_pressed("interagir"): alvo.acao.call(self)
func _saltar() -> void:
	if maos == 2 and not voando: voando = true; agachado = false; _col.height = 1.8; $Forma.position.y = .9; velocity = Vector3(velocity.x, 8.0, velocity.z); Jogo.tocar("soco_forte", -8, 1.5); nivel._fogo(global_position, .5, 10, 1.0, Color(.3, .28, .25, .5), false); tremer(.4)
	elif maos < 2: pular()
func _voar(dt: float) -> void:
	## Vai para onde a pessoa estiver olhando, inclusive para cima e para baixo. Nenhum botão sobe ou desce; encostar no chão pousa.
	var i := Input.get_vector("esq", "dir", "frente", "tras"); var b := camera.global_basis
	if Input.is_action_just_pressed("correr") and i.y < -.3: _corre = true
	if not Jogo.controle: _corre = Input.is_action_pressed("correr")
	if i.y > -.3: _corre = false
	_invest -= dt; var alvo := (b.x * i.x + b.z * i.y) * (17.0 if _corre else 9.5)
	if _invest <= 0: velocity = velocity.lerp(alvo, 1 - exp(-dt * 4.5))
	move_and_slide(); _corr_t = move_toward(_corr_t, 1.0 if _corre else 0.0, dt * 4); _alt = lerpf(_alt, 1.66, 1 - exp(-dt * 9)); cabeca.position = Vector3(0, _alt + sin(Time.get_ticks_msec() * .002) * .03, 0)
	if is_on_floor() and velocity.y <= .1: voando = false; Jogo.tocar("passo2", 0, .7); tremer(.25)
func acertar_soco() -> void:
	## Raios em leque na frente do punho; cada alvo apanha uma vez.
	var b := camera.global_basis; var o := camera.global_position; var alc := 5.5 if maos == 2 else 2.1; var ja := []; var esp := get_world_3d().direct_space_state; var parede := {}
	for v: float in [0.0, -.30, -.62]: for h: float in [0.0, -.2, .2, -.42, .42]:
		var d := (-b.z + b.x * h + b.y * v).normalized(); var r := esp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * alc, 3 | 16)); if not r or r.collider in ja: continue
		if r.collider.has_method("levar_tiro"): ja.append(r.collider); r.collider.levar_tiro(r.position, d, 1.75 if maos == 2 else .55); Jogo.tocar3d("soco_forte" if maos == 2 else "soco", r.position, 6, randf_range(.9, 1.12), 60); nivel._faiscas(r.position, 16 if maos == 2 else 6, Color(.4, .8, 1) if maos == 2 else Color(1, .5, .2), 6.0)
		elif h == 0 and v == 0: parede = r
	if not ja.is_empty(): tremer(.75 if maos == 2 else .4); _soco = .6 if maos == 2 else .3; Jogo.vibrar(.9, 1, .16)
	elif parede and o.distance_to(parede.position) < 1.7:
		Jogo.tocar3d("soco", parede.position, 0, 1.2); tremer(.3)
		if maos == 2: nivel.impacto(parede.position, parede.normal, parede.collider)
	elif maos == 2 and is_instance_valid(nivel.facef) and nivel.facef.na_linha(o, -b.z, 22.0): voando = true; velocity = -b.z * 30; _invest = .30; Jogo.tocar("voo", -2, 2.0) # superforça: se lança para cima dele
func _ready() -> void:
	collision_layer = 8; collision_mask = 1 | 2 | 16 | 32
	id = Jogo.personagem; var arma: String = Elenco.L[id].arma; A = ARMAS[arma]; _doze = arma == "doze"; balas = A.pente; reserva = A.reserva
	var c := CollisionShape3D.new(); _col = CapsuleShape3D.new(); _col.radius = .28; _col.height = 1.8; c.shape = _col; c.position.y = .9; c.name = "Forma"; add_child(c)
	cabeca = Node3D.new(); cabeca.position.y = _alt; add_child(cabeca)
	camera = Camera3D.new(); camera.fov = 72; camera.near = .03; camera.far = 60; cabeca.add_child(camera); camera.make_current()
	_raio = RayCast3D.new(); _raio.target_position = Vector3(0, 0, -2.1); _raio.collision_mask = 5; camera.add_child(_raio)
	lanterna = SpotLight3D.new(); lanterna.light_projector = load("res://assets/gerados/facho.png"); lanterna.spot_range = 24; lanterna.spot_angle = 38; lanterna.spot_attenuation = .8; lanterna.light_energy = 9.0
	lanterna.light_color = Color(1, .94, .83); lanterna.shadow_enabled = true; lanterna.shadow_bias = .04; lanterna.light_volumetric_fog_energy = .7; lanterna.position = Vector3(-.16, -.10, .05); lanterna.light_cull_mask = 1; camera.add_child(lanterna)
	# Luz própria da arma, para ela não sumir no escuro nem fazer sombra gigante.
	var la := OmniLight3D.new(); la.light_cull_mask = 2; la.omni_range = 1.4; la.light_energy = .32; la.light_color = Color(.95, .93, .88); la.position = Vector3(-.25, .28, .1); la.light_volumetric_fog_energy = 0; camera.add_child(la)
	_arma = Node3D.new(); camera.add_child(_arma); _arma.position = QUADRIL
	var eixo := Node3D.new(); eixo.rotation.y = PI / 2; _arma.add_child(eixo); _leve = eixo
	if _doze: eixo.position = Vector3(0, .04, -.345)
	var m: Node3D = Doze.modelo() if _doze else load("res://assets/modelos/service_pistol/service_pistol.gltf").instantiate(); eixo.add_child(m)
	if _doze: m.position = Vector3(-.30, .004, 0); _bomba = Doze.bomba(m); _mao0 = Vector3(.10, .004, 0)
	for n in m.find_children("*", "Node3D", true, false):
		var s := String(n.name)
		if s.ends_with("_b") and not _doze or s.ends_with("empty") or s.contains("bullet"): n.visible = false
		if s.ends_with("slide_a"): _slide = n
		elif s.ends_with("magazine_loaded"): _mag = n; n.position = Vector3.ZERO
		elif s.ends_with("trigger_a"): _gatilho = n
	if _slide: _slide0 = _slide.position
	var luva := Elenco.luva(id); _luva = luva
	for x in (["mao_fuzil_direita", "mao_fuzil_esquerda"] if _doze else ["mao_direita", "mao_esquerda"]):
		var i := MeshInstance3D.new(); i.mesh = load("res://assets/gerados/%s.res" % x); i.material_override = luva; eixo.add_child(i)
		if x.ends_with("esquerda"): _mao_e = i
		else: _mao_d = i
	if id == "china": # segura a pistola com uma mão e a garrafa amarela com a outra
		_mao_e.queue_free(); _mao_e = Node3D.new(); eixo.add_child(_mao_e); _garrafa = _mao_com(Comida.garrafa(Color(.88, .60, .02)), luva)
	var rango := Comida.modelo(id); rango.position.y = {"positanga": 0.0, "liro": .062, "talao": .092, "china": .062}.get(id, .070); _prato = _mao_com(rango, luva); _prato.visible = false
	if Elenco.L[id].especial == "livro": _montar_livro(luva)
	_gr = _mao_com(Granada.modelo(), luva); _gr.visible = false
	_joia = Node3D.new(); camera.add_child(_joia); _joia.visible = false
	var jm := MeshInstance3D.new(); jm.mesh = load("res://assets/gerados/mao_joia.res"); jm.material_override = luva; jm.rotation.y = PI / 2; jm.layers = 2; jm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _joia.add_child(jm)
	_luz_j = OmniLight3D.new(); _luz_j.light_color = Color(.35, .65, 1); _luz_j.omni_range = 9; _luz_j.light_cull_mask = 1; _luz_j.light_energy = 0; _luz_j.position = Vector3(0, .06, -.12); _joia.add_child(_luz_j)
	_brilho = MeshInstance3D.new(); var eb := SphereMesh.new(); eb.radius = .022; eb.height = .044; var mb := StandardMaterial3D.new(); mb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mb.albedo_color = Color(2.2, 4.2, 8); mb.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; eb.material = mb; _brilho.mesh = eb; _brilho.position = Vector3(0, .105, -.03); _joia.add_child(_brilho)
	_metra = Metralhadora.new(); _arma.add_child(_metra); _metra.ligar_som(-9); _metra.visible = false
	for x in MAOS_METRA:
		var mm := MeshInstance3D.new(); mm.name = x; mm.mesh = load("res://assets/gerados/%s.res" % x); mm.material_override = luva; mm.rotation.y = PI / 2; mm.position = MAOS_METRA[x]; _metra.add_child(mm)
	for g in eixo.find_children("*", "GeometryInstance3D", true, false) + _metra.find_children("*", "GeometryInstance3D", true, false): g.layers = 2; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_montar_katana(luva)
	_clarao = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * (.75 if _doze else .46); _clarao.mesh = q
	var mc := StandardMaterial3D.new(); mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mc.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mc.albedo_texture = load("res://assets/gerados/clarao.png"); mc.emission_enabled = true; mc.emission = Color(1, .6, .25); mc.emission_texture = mc.albedo_texture; mc.emission_energy_multiplier = 3
	_clarao.material_override = mc; _clarao.position = A.boca; _clarao.visible = false; _clarao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _arma.add_child(_clarao)
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, .68, .36); _luz.omni_range = 11; _luz.light_energy = 0; _luz.position = Vector3(0, .1, -.4); camera.add_child(_luz)
	lanterna.shadow_caster_mask = 0xFFFFF & ~4; _clarao.layers = 2; _rastro.layers = 2; _brilho.layers = 2
	tp = Terceira.new(); tp.j = self; tp.top_level = true; add_child(tp)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_olhar(e.relative * .0021 * Jogo.op.sens_mouse * lerpf(1, .6, _ads))

func _olhar(v: Vector2) -> void:
	rotation.y -= v.x; _pitch = clampf(_pitch - v.y * (-1.0 if Jogo.op.inverter_y else 1.0), -1.5, 1.5)
	_balanco = (_balanco + v * .35).limit_length(.09)

func _process(dt: float) -> void:
	_estado(dt)
	if morto: return
	if montado: _montado(dt); return
	var o := Input.get_vector("olhar_esq", "olhar_dir", "olhar_cima", "olhar_baixo")
	if o != Vector2.ZERO: _olhar(o * o.length() * Vector2(3.4, 2.4) * Jogo.op.sens_controle * lerpf(1, .45, _ads) * dt)
	if maos: _processo_maos(dt); return
	_cad -= dt; _coice = move_toward(_coice, 0, dt * 9); _recuo = _recuo.lerp(Vector2.ZERO, 1 - exp(-dt * 7)); _balanco = _balanco.lerp(Vector2.ZERO, 1 - exp(-dt * 9))
	var mirando := Input.is_action_pressed("mirar") and _rec < 0 and not espada and not _corre and _esp < 0 and _comer < 0
	_ads = move_toward(_ads, 1.0 if mirando else 0.0, dt * 5.5)
	var gira := pesada and _troca < 0 and _rec < 0 and _esp < 0 and _comer < 0 and (Input.is_action_pressed("atirar") or Input.is_action_pressed("mirar"))
	_metra.girar(gira, dt)
	if espada:
		if Input.is_action_pressed("atirar"): _golpear()
	elif not pesada:
		if Input.is_action_just_pressed("atirar"): atirar()
	elif Input.is_action_pressed("atirar"):
		for i in 3: if _cad <= 0: atirar() # em FPS baixo saem mais tiros por quadro
	elif Input.is_action_just_released("atirar") and _metra.calor > .12 and _rec < 0: Jogo.tocar("metra_fim", 0); nivel.fumaca(camera.to_global(Vector3(.1, -.16, -1.1)), 1.6)
	if Input.is_action_just_pressed("trocar"): trocar()
	if Input.is_action_just_pressed("granada"): lancar()
	if Input.is_action_just_pressed("recarregar"): recarregar()
	if Input.is_action_just_pressed("agachar"): _agachar()
	if Input.is_action_just_pressed("curar"): comer()
	if Input.is_action_just_pressed("especial"): especial()
	if Input.is_action_just_pressed("lanterna"): lanterna.visible = not lanterna.visible; Jogo.tocar("lanterna", -8)
	_raio.force_raycast_update(); var alvo = _raio.get_collider()
	var it: Interagivel = alvo if alvo is Interagivel else null
	hud.dica("%s  %s" % [Jogo.tecla("interagir"), it.texto] if it else "")
	if it and Input.is_action_just_pressed("interagir"): it.acao.call(self)
	elif Input.is_action_just_pressed("pular") or (Jogo.controle and Input.is_action_just_pressed("interagir")): pular() # no controle, o botão de interagir pula quando não há nada na frente
	# recarga
	if _rec >= 0:
		_rec += dt
		if _rec >= A.rec: _rec = -1.0; var n := mini(A.pente - balas, reserva); balas += n; reserva -= n
	hud.municao(-1 if espada else balas, reserva, "%s Granada ×%d" % [Jogo.tecla("granada"), granadas] + ("     %s %s" % [Jogo.tecla("trocar"), {"leve": "Escopeta 12" if _doze else "Pistola", "katana": "Katana", "metra": "Metralhadora"}[_proxima()]] if tem_metra or tem_katana else ""))
	_animar(dt)

var moto: Moto; var empurrao := Vector3.ZERO; var _vira := 0.0
func _pilotar(dt: float) -> void:
	## Frente sempre acelera; os lados seguem para onde a pessoa está olhando.
	var i := Input.get_vector("esq", "dir", "frente", "tras"); var s := 1.0 if cos(rotation.y) > 0 else -1.0; _corre = false; _corr_t = move_toward(_corr_t, 0.0, dt * 5); empurrao = empurrao.lerp(Vector3.ZERO, 1 - exp(-dt * 3))
	var h := Vector3(velocity.x, 0, velocity.z).lerp(Vector3(i.x * s * 7.5, 0, i.y * 6.5) + empurrao, 1 - exp(-dt * 5)); velocity = Vector3(h.x, 0, h.z); move_and_slide(); global_position.y = Onibus.B.y + .02
	_alt = lerpf(_alt, 1.52, 1 - exp(-dt * 9)); cabeca.position = Vector3(0, _alt, .12)
	if _vira != 0: var p := move_toward(0, _vira, dt * 14); rotation.y += p; _vira -= p
func _physics_process(dt: float) -> void:
	if morto: return
	if moto: _pilotar(dt); return
	if montado: _cavalgar(dt); return
	if _vento: _vento.volume_db = lerpf(_vento.volume_db, -8.0 + minf(velocity.length() * .5, 9) if voando else -60.0, 1 - exp(-dt * 4)); _vento.pitch_scale = .8 + velocity.length() * .03
	var i := Input.get_vector("esq", "dir", "frente", "tras")
	if maos == 2 and not voando and _pitch > .16 and i.y < -.3: _saltar() # olhou para cima e andou: decola
	if voando: _voar(dt); return
	if Input.is_action_just_pressed("correr") and i.y < -.3: _corre = true
	if not Jogo.controle: _corre = Input.is_action_pressed("correr")
	if pesada and Input.is_action_pressed("atirar"): _corre = false
	if i.y > -.3 or _cansado or Input.is_action_pressed("mirar") or _rec >= 0: _corre = false
	if _corre and agachado: _agachar()
	if agachado: _corre = false
	_folego = clampf(_folego + dt * (-.10 if _corre else .25), 0, 1); _cansado = _folego < .02 or (_cansado and _folego < .3)
	var vel := 6.8 if _corre else (1.4 if agachado else lerpf(3.0, 1.7, _ads)) # o Facef vai de 4,3 a 6,3: correndo dá para abrir distância até o fôlego acabar
	if pesada: vel *= .62 if Input.is_action_pressed("atirar") else (.95 if _corre else .82) # é pesada
	var d := basis * Vector3(i.x, 0, i.y)
	var h := Vector3(velocity.x, 0, velocity.z).lerp(d * vel, 1 - exp(-dt * 11))
	velocity = Vector3(h.x, velocity.y - 14 * dt if not is_on_floor() else -.1, h.z)
	if _pulo: _pulo = false; velocity.y = 5.0; _folego = maxf(0, _folego - .06); Jogo.tocar("arremesso", -16, .8)
	move_and_slide()
	if _no_ar and is_on_floor(): Jogo.tocar("passo%d" % randi_range(1, 4), -3, .8); _balanco.y += .03
	_no_ar = not is_on_floor()
	var v := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	if not _no_ar: _bob += v * dt * (1.75 if _corre else 2.15)
	var p := int(_bob / PI)
	if p != _passo: _passo = p; if v > .4: Jogo.tocar("passo%d" % randi_range(1, 4), -21 if agachado else (-6 if _corre else -13), randf_range(.92, 1.1))
	_alt = lerpf(_alt, 1.02 if agachado else 1.66, 1 - exp(-dt * 9))
	_corr_t = move_toward(_corr_t, 1.0 if _corre and v > 2.8 else 0.0, dt * 5)
	var amp := clampf(v / 2.5, 0, 1.5) * lerpf(1, .3, _ads)
	cabeca.position = Vector3(cos(_bob) * .018 * amp, _alt - absf(sin(_bob)) * .030 * amp, 0)

var _luva: ShaderMaterial; var _pulo := false; var _no_ar := false
func pular() -> void:
	if moto or montado or morto or not is_on_floor() or _pulo: return
	if agachado: _agachar(); return # primeiro levanta
	_pulo = true
func _agachar() -> void:
	if moto: _vira = wrapf((0.0 if cos(rotation.y) < 0 else PI) - rotation.y, -PI, PI); return
	if agachado:
		var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * .9, global_position + Vector3.UP * 1.85, 1)
		if get_world_3d().direct_space_state.intersect_ray(q): return
	agachado = not agachado; _col.height = 1.15 if agachado else 1.8; $Forma.position.y = _col.height / 2

const GOLPES := [[Vector3(.10, -.10, -.42), Vector3(.25, -.25, -1.05), Vector3(-.16, -.30, -.46), Vector3(-1.75, .25, 1.15)], [Vector3(-.16, -.22, -.44), Vector3(-1.10, .35, 1.45), Vector3(.20, -.20, -.46), Vector3(-1.45, -.35, -1.35)], [Vector3(.02, .02, -.40), Vector3(.75, 0, -.10), Vector3(0, -.34, -.50), Vector3(-2.05, 0, .10)]]
const KAT_POS := Vector3(.13, -.27, -.40); const KAT_ROT := Vector3(-.62, .10, .22); const KAT_CAD := .46; const KAT_DANO := 2.6
func _montar_katana(luva: Material) -> void:
	_kat = Node3D.new(); camera.add_child(_kat); _kat.add_child(Espada.modelo())
	for l in [[.055, -1.0], [-.060, 1.0]]: var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mao_garrafa.res"); m.material_override = luva; m.rotation.y = PI / 2; var e := Node3D.new(); e.position.y = l[0]; e.add_child(m); _kat.add_child(e); _maos_k.append([e, l[1]])
	for g in _kat.find_children("*", "GeometryInstance3D", true, false): g.layers = 2; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rastro = MeshInstance3D.new(); _rastro.mesh = ImmediateMesh.new(); var mr := StandardMaterial3D.new(); mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mr.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mr.vertex_color_use_as_albedo = true; mr.cull_mode = BaseMaterial3D.CULL_DISABLED; mr.disable_fog = true; _rastro.material_override = mr; _rastro.layers = 2; _rastro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; camera.add_child(_rastro); _kat.visible = false
var _maos_k := []
func _bracos_katana() -> void:
	## A mão acompanha o cabo, mas o antebraço sempre vem do cotovelo, embaixo da tela.
	var s := _kat.basis.y.normalized()
	for h in _maos_k:
		var l: float = h[1]; var f := Vector3(-.336 * l, -.379, .862).normalized(); var pulso: Vector3 = _kat.transform * (h[0] as Node3D).position; var v := (Vector3(-.30 * l, -.62, .02) - pulso).normalized()
		var e2 := (Vector3.UP - f * f.y).normalized(); var g2 := s - v * s.dot(v); if g2.length() < .05: g2 = Vector3.FORWARD - v * v.dot(Vector3.FORWARD)
		g2 = g2.normalized(); var b := Basis(v, g2, v.cross(g2)) * Basis(f, e2, f.cross(e2)).transposed(); h[0].basis = _kat.basis.inverse() * b * Basis.from_scale(Vector3(l, 1, 1) * .94)
func pegar_katana() -> void:
	tem_katana = true; Jogo.tocar("katana_saca", 2); hud.legenda("KATANA!   %s troca de arma   Segure %s para cortar de perto" % [Jogo.tecla("trocar"), Jogo.tecla("atirar")], 6)
	if not espada and _troca < 0 and _rec < 0 and _esp < 0 and _comer < 0: _para = "katana"; _troca = 0.0
func _proxima() -> String:
	## Ordem da troca: arma do personagem, katana, metralhadora.
	if pesada: return "leve"
	if espada: return "metra" if tem_metra else "leve"
	return "katana" if tem_katana else "metra"
func _sacar(q: String) -> void:
	espada = q == "katana"; _empunhar(q == "metra"); _leve.visible = q == "leve"; _kat.visible = espada; _corte = -1.0; _ads = 0
	if _garrafa: _garrafa.visible = q == "leve"
	if espada: Jogo.tocar("katana_saca", -2)
	_acao({"leve": "arma_leve", "metra": "arma_pesada", "katana": "arma_katana"}[q])
func _golpear() -> void:
	if maos: return
	if _troca >= 0 or _cad > 0 or _esp >= 0 or _comer >= 0 or morto: return
	_cad = KAT_CAD; _corte = 0.0; _feriu = false; _golpe = (_golpe + 1) % 3; Jogo.tocar("corte", 0, [1.0, 1.12, .86][_golpe]); nivel.barulho(global_position, 7) # quase não faz barulho
func _pose_corte(u: float) -> Transform3D:
	var g: Array = GOLPES[_golpe]; var k := smoothstep(0, 1, clampf(u, 0, 1)); return Transform3D(Basis.from_euler((g[1] as Vector3).lerp(g[3], k)), (g[0] as Vector3).lerp(g[2], k) + Vector3(0, 0, -.10) * sin(k * PI))
func _ferir_corte() -> void:
	## Leque de raios na frente: cada alvo apanha uma vez por golpe.
	var b := camera.global_basis; var o := camera.global_position; var alc := 4.2 if moto else 2.7; var ja := []; var parede := {}; var fim := o; var esp := get_world_3d().direct_space_state
	for v: float in [0.0, -.28]: for h: float in [0.0, -.16, .16, -.34, .34, -.55, .55]:
		var d := (-b.z + b.x * h + b.y * v).normalized(); var r := esp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * alc, 3 | 16))
		if not r or r.collider in ja: continue
		if r.collider is Bujao: continue # cortar bujão seria suicídio
		if r.collider.has_method("levar_tiro"): ja.append(r.collider); fim = r.position; r.collider.levar_tiro(r.position, d, KAT_DANO); Jogo.tocar3d("carne", r.position, 6, .7)
		elif h == 0 and v == 0: parede = r
	if Rede.ativo: Rede.r_tiro.rpc(o, fim, "corte", false, Vector3.UP)
	if not ja.is_empty(): _tremor = maxf(_tremor, .55); _soco = .35; Jogo.vibrar(.8, .9, .16); _recuo += Vector2(randf_range(-.02, .02), -.02)
	elif parede and o.distance_to(parede.position) < 1.9: nivel._faiscas(parede.position, 14, Color(1, .75, .4), 4.0); Jogo.tocar3d("ferrolho", parede.position, 0, 1.9); _tremor = maxf(_tremor, .3); Jogo.vibrar(.4, .6, .1)
func _animar_katana(dt: float, amp: float, baixa: float) -> void:
	var im: ImmediateMesh = _rastro.mesh; im.clear_surfaces()
	if not espada and not _kat.visible: return
	var t := Time.get_ticks_msec() * .001; var base := Transform3D(Basis.from_euler(KAT_ROT + Vector3(-_balanco.y * .7 + _parede * .5, -_balanco.x * .7, -_balanco.x * .6) + Vector3(.35, .2, .35) * _corr_t), KAT_POS + Vector3(sin(_bob) * .011, -absf(cos(_bob)) * .013, 0) * amp + Vector3(sin(t * .9) * .002, sin(t * 1.6) * .003, 0) + Vector3(-_balanco.x * .25, _balanco.y * .25, 0) + Vector3(.02, -.04, .04) * _corr_t)
	if _corte >= 0:
		_corte += dt; var u := (_corte - .05) / .17
		if u >= .45 and not _feriu: _feriu = true; _ferir_corte()
		var p := _pose_corte(u); var entra := smoothstep(0, .05, _corte); var sai := smoothstep(.26, KAT_CAD, _corte); base = base.interpolate_with(p, entra * (1 - sai))
		if u > 0 and u < 1.7:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 18
			for i in n + 1: var w := i / float(n); var q := _pose_corte(lerpf(maxf(0, u - .75), minf(u, 1.0), w)); var al := w * w * (1 - smoothstep(1.0, 1.7, u)) * .55; im.surface_set_color(Color(.55, .75, 1.2, al * .15)); im.surface_add_vertex(q * Vector3(0, .45, 0)); im.surface_set_color(Color(1.1, 1.3, 1.7, al)); im.surface_add_vertex(q * Vector3(0, .165 + Espada.COMPR, .03))
			im.surface_end()
		if _corte > KAT_CAD: _corte = -1.0
	base.origin += Vector3(.04, -.50, .08) * baixa; _kat.transform = base; _bracos_katana()
func recarregar() -> void:
	if maos: return
	if espada: return
	if _troca >= 0 or _rec >= 0 or balas == A.pente or reserva == 0 or _esp >= 0 or _comer >= 0: return
	_rec = 0.0; if _doze and not pesada: _sons_recarga()
	else: Jogo.tocar(A.som_rec, -2)

func trocar() -> void:
	if maos: return
	if _troca >= 0 or _rec >= 0 or _esp >= 0 or _comer >= 0 or morto or montado: return
	if not tem_metra and not tem_katana: hud.legenda("Só esta arma por enquanto. Tem uma katana e uma metralhadora escondidas na faculdade.", 2.5); return
	_para = _proxima(); _troca = 0.0; Jogo.tocar("ferrolho", -5, .8)
func pegar_metralhadora() -> void:
	tem_metra = true; _outra = [ARMAS.metralhadora.pente, ARMAS.metralhadora.reserva]; hud.legenda("METRALHADORA!   %s troca de arma   Segure %s para atirar" % [Jogo.tecla("trocar"), Jogo.tecla("atirar")], 5)
	if _troca < 0 and _rec < 0 and _esp < 0 and _comer < 0 and not morto and not montado: _para = "metra"; _troca = 0.0; Jogo.tocar("ferrolho", -5, .8)
func lancar() -> void:
	if maos: return
	if _troca >= 0 or _rec >= 0 or _esp >= 0 or _comer >= 0 or morto or montado: return
	if granadas <= 0: hud.legenda("Você está sem granadas. Procure pela faculdade.", 2.0); return
	_esp = 0.0; _lanca = true; _soltou = false; Jogo.tocar("seco", -3, 1.5); _acao("granada")
func _animar_granada() -> void:
	## Puxa o pino, leva o braço para trás e arremessa.
	_gr.visible = _esp < .52; var sobe := smoothstep(0, .16, _esp); var tras := smoothstep(.16, .36, _esp) * (1 - smoothstep(.38, .48, _esp)); var frente := smoothstep(.38, .50, _esp)
	_gr.position = Vector3(-.16, -.42 + .27 * sobe, -.38) + Vector3(-.03, .08, .16) * tras + Vector3(.08, .12, -.28) * frente; _gr.rotation = Vector3(.7 * tras - .9 * frente, .2, -.15)
	if _esp > .44 and not _soltou:
		_soltou = true; granadas -= 1; Jogo.tocar("arremesso", 0, 1.15); var b := camera.global_basis; var v := -b.z * 11.0 + Vector3.UP * 2.4 + velocity * .5
		nivel.lancar_granada(camera.global_position - b.z * .35, v); _recuo += Vector2(.02, -.03)
	if _esp > .75: _esp = -1.0; _lanca = false; _gr.visible = false
func _empunhar(p: bool) -> void:
	if p == pesada: return
	pesada = p; var g := [balas, reserva]; balas = _outra[0]; reserva = _outra[1]; _outra = g; A = ARMAS["metralhadora" if p else Elenco.L[id].arma]; _ads = 0; _cad = .1; _coice = 0
	_leve.visible = not p; _metra.visible = p; _clarao.position = A.boca; if _garrafa: _garrafa.visible = not p
	_acao("arma_pesada" if p else "arma_leve")
func _rajada() -> void:
	## Um tiro da metralhadora: mais leve que o das outras armas, porque saem 16 por segundo.
	_cad = maxf(_cad, -.05) + A.cad; balas -= 1; _tiros += 1; _metra.disparou(); _coice = .8; _tremor = maxf(_tremor, .62); _soco = maxf(_soco, .62)
	Jogo.tocar(A.som, 3, randf_range(.93, 1.05)); _recuo += Vector2(randf_range(-.011, .011), randf_range(.002, .012)); _pitch = minf(_pitch + .0011, 1.5)
	if _tiros % 3 == 0: Jogo.vibrar(1.0, 1.0, .25); Jogo.tocar("tiro", -1, randf_range(.94, 1.03)) # o mesmo estrondo da pistola por baixo da rajada
	if _tiros % 4 == 0: nivel.barulho(global_position, 34)
	if _tiros % 5 == 0: Jogo.tocar("capsula", -17, randf_range(.9, 1.2))
	_clarao.visible = true; _clarao.rotation.z = randf() * TAU; _clarao.scale = Vector3.ONE * randf_range(1.9, 2.8); _luz.light_energy = randf_range(20, 30); _luz.omni_range = 18
	var n := _tiros; get_tree().create_timer(.035).timeout.connect(func(): if n == _tiros: _clarao.visible = false; _luz.light_energy = 0)
	var esp := lerpf(.034, .013, _ads); var b := camera.global_basis; var o := camera.global_position
	var dir := (-b.z + b.x * randfn(0, esp) + b.y * randfn(0, esp)).normalized(); var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + dir * 60, 3 | 16))
	var boca := tp.ponta() if tp.ligada else _arma.to_global(A.boca); if _tiros % 3 == 0: nivel.fumaca(boca, 1.0)
	if _tiros % 2 == 0: nivel._faiscas(boca, 12, Color(1, .6, .2), 5.0)
	var fim: Vector3 = r.position if r else o + dir * 60; nivel.tracante(boca, fim)
	if Rede.ativo and _tiros % 2 == 0: Rede.r_tiro.rpc(o, fim, A.som, bool(r and not r.collider.has_method("levar_tiro")), r.normal if r else Vector3.UP)
	if r:
		if r.collider.has_method("levar_tiro"): r.collider.levar_tiro(r.position, dir, A.dano)
		elif _tiros % 2 == 0: nivel.impacto(r.position, r.normal, r.collider)
		else: nivel.decalque("buraco", r.position, r.normal, .13, true, r.collider as Node3D)
	nivel.capsula(_arma.to_global(Vector3(.07, .03, -.08)), b * Vector3(randf_range(1.4, 2.4), randf_range(.6, 1.6), .3))

func encher_municao() -> bool:
	var g: int = ARMAS["metralhadora" if not pesada else Elenco.L[id].arma].reserva; var outra_falta: bool = _outra[1] < g and (tem_metra or pesada)
	if reserva >= A.reserva and not outra_falta: return false
	reserva = A.reserva; _outra[1] = maxi(_outra[1], g); if balas == 0: recarregar()
	return true
func _sons_recarga() -> void:
	for k in 4:
		await get_tree().create_timer(.23).timeout
		if _rec < 0 or not is_inside_tree(): return
		Jogo.tocar("ferrolho", -7, randf_range(1.5, 1.8))
	await get_tree().create_timer(.42).timeout
	if _rec >= 0 and is_inside_tree(): Jogo.tocar("bombeia", 0)
func atirar() -> void:
	if maos: return
	if _troca >= 0 or _cad > 0 or _rec >= 0 or _corr_t > .5 or _esp >= 0 or _comer >= 0 or morto: return
	if balas <= 0:
		_cad = .25; Jogo.tocar("seco", -6)
		if reserva == 0: hud.legenda("SEM MUNIÇÃO!   Procure uma caixa de munição" + ("   %s troca de arma" % Jogo.tecla("trocar") if tem_metra or tem_katana else ""), 2.5)
		recarregar(); return
	if pesada:
		if _metra.giro > .92: _rajada()
		return
	balas -= 1; _cad = A.cad; _coice = A.coice * 1.7; _tremor = maxf(_tremor, 1.15 if _doze else .85); _soco = 1.0
	if _doze: get_tree().create_timer(Doze.BOMBA0).timeout.connect(func(): if is_inside_tree() and not morto: Jogo.tocar("bombeia", 0, randf_range(.96, 1.05)))
	nivel.barulho(global_position, 30)
	Jogo.tocar(A.som, 7, randf_range(.94, 1.03)); Jogo.vibrar(1.0, 1.0, .45)
	get_tree().create_timer(.75 if _doze else .45).timeout.connect(func(): if is_inside_tree(): Jogo.tocar("capsula", -16, randf_range(.9, 1.1)))
	_recuo += Vector2(randf_range(-.035, .035), .125) * A.coice; _pitch += .013 * A.coice
	_clarao.visible = true; _clarao.rotation.z = randf() * TAU; _clarao.scale = Vector3.ONE * randf_range(1.9, 2.6); _luz.light_energy = 34; _luz.omni_range = 18
	get_tree().create_timer(.09).timeout.connect(func(): _clarao.visible = false; _luz.light_energy = 0)
	var esp := lerpf(.022, .0025, _ads); var b := camera.global_basis
	var dir := (-b.z + b.x * randfn(0, esp) + b.y * randfn(0, esp)).normalized(); var o := camera.global_position
	var r: Dictionary = Doze.atirar(self, dir, b, o) if _doze else get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + dir * 60, 3 | 16))
	var bo := o - b.z * .75 + b.x * .1 * (1 - _ads) - b.y * .07; if tp.ligada: bo = tp.ponta()
	nivel.fumaca(bo, 1.1); nivel._faiscas(bo - b.z * .2, 12, Color(1, .6, .2), 5.0)
	if Rede.ativo: Rede.r_tiro.rpc(o, r.position if r else o + dir * 60, A.som, bool(r and not r.collider.has_method("levar_tiro")), r.normal if r else Vector3.UP)
	if _doze: # o cartucho só sai quando ele bombeia
		await get_tree().create_timer(Doze.BOMBA0 + .08).timeout
		if is_inside_tree() and not morto: var c := camera.global_basis; nivel.capsula(camera.global_position + c * Vector3(.16, -.10, -.42), c * Vector3(randf_range(1.4, 2.2), randf_range(.8, 1.4), .3), true)
		return
	if r:
		if r.collider.has_method("levar_tiro"): r.collider.levar_tiro(r.position, dir, A.dano)
		else: nivel.impacto(r.position, r.normal, r.collider)
	nivel.capsula(o + b * Vector3(.16, -.08, -.35), b * Vector3(randf_range(1.2, 2), randf_range(1.2, 1.9), .3))

func _animar(dt: float) -> void:
	var tr := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * _tremor * _tremor * .05
	camera.rotation = Vector3(_pitch + _recuo.y, _recuo.x, _balanco.x * .12) + tr + nivel.balanco; _soco = move_toward(_soco, 0, dt * 4.5); camera.fov = lerpf(72 + _corr_t * 5, A.fov, smoothstep(0, 1, _ads)) + _soco * _soco * 9
	var q := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * .75, 17)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	_parede = lerpf(_parede, 1 - clampf((camera.global_position.distance_to(r.position) - .25) / .5, 0, 1) if r else 0.0, 1 - exp(-dt * 12))
	var a := smoothstep(0, 1, _ads); var amp := lerpf(1, .12, a) * clampf(velocity.length() / 2.5, 0, 1.6); var t := Time.get_ticks_msec() * .001
	var pos := (POS_METRA if pesada else QUADRIL).lerp(A.mira, a) + Vector3(sin(_bob) * .009, -absf(cos(_bob)) * .010, 0) * amp + Vector3(sin(t * .9) * .0015, sin(t * 1.6) * .0022, 0) * (1 - a * .75)
	pos += Vector3(-_balanco.x * .22, _balanco.y * .22, 0) * (1 - a * .7) + Vector3(0, .004, .035) * _coice
	var rot := Vector3(_coice * .10 - _balanco.y * .5 * (1 - a), -_balanco.x * .6 * (1 - a), -_balanco.x * .5 + .02 * (1 - a))
	rot += Vector3(-.35, .55, .15) * _corr_t; pos += Vector3(-.05, -.05, .05) * _corr_t
	rot.x += _parede * .75; pos += Vector3(0, -.03, .10) * _parede
	var e := 0.0; var tira := 0.0; var vis := true
	if _rec >= 0:
		e = smoothstep(0, .25, _rec) * (1 - smoothstep(A.rec - .3, A.rec, _rec)); rot += Vector3(.35, .25, -.45) * e; pos += Vector3(-.03, .02, .03) * e
		tira = smoothstep(.1, .42, _rec) * (1 - smoothstep(.5, .78, _rec)); vis = _rec < .40 or _rec > .5
	_mao_e.position = Vector3(-.05, -.20, -.03) * tira + Vector3(-.01, -.03, 0) * e
	if _troca >= 0:
		_troca += dt; var s := sin(clampf(_troca / .8, 0, 1) * PI); pos += Vector3(.04, -.42, .10) * s; rot.x -= .7 * s
		if _troca > .4 and _troca - dt <= .4: _sacar(_para)
		if _troca > .8: _troca = -1.0
	if pesada: pos += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * (.0035 if _cad > 0 and _coice > 0 else .0006 * _metra.giro); rot.x *= .55
	elif _doze:
		# Bombeia depois do tiro e no fim da recarga; a mão esquerda leva o guarda-mão e, na recarga, põe os cartuchos por baixo.
		var f := Doze.curso(A.cad - _cad) if _cad > 0 else 0.0
		if _rec >= 0: f = Doze.curso(_rec - (A.rec - .60)); e = smoothstep(0, .2, _rec) * (1 - smoothstep(A.rec - .75, A.rec - .55, _rec)); var c := absf(sin(_rec * 9.0)) * e; _mao_e.position = _mao0 + Vector3(-.22, -.03, 0) * e + Vector3(.02, -.09, 0) * c
		else: _mao_e.position = _mao0
		_mao_e.position.x -= .088 * f; _bomba.position.x = -.088 * f; rot += Vector3(.05, .02, -.05) * f
	else:
		_mag.position = Vector3(-.045, -.20, 0) * tira; _mag.visible = vis
		_slide.position = _slide0 - Vector3(.030, 0, 0) * (1.0 if balas == 0 and _rec < 0 else clampf(_coice * 1.6 - .4, 0, 1))
		if _rec > 1.1 and _rec < 1.3: _slide.position.x -= .028 * sin((_rec - 1.1) / .2 * PI)
		_gatilho.rotation.z = -.3 if Input.is_action_pressed("atirar") else 0.0
	if _esp >= 0: _animar_especial(dt); pos += Vector3(.10, -.16, .08) * smoothstep(0, .2, _esp)
	_arma.position = pos; _arma.rotation = rot
	if _comer >= 0: _animar_comida(dt); _arma.position += Vector3(.05, -.28, .05) * smoothstep(0, .25, _comer) * (1 - smoothstep(1.55, 1.8, _comer))
	if _garrafa: _garrafa.position = Vector3(-.235, -.235, -.43) + Vector3(sin(_bob + .6) * .008, -absf(cos(_bob)) * .010, 0) * amp + Vector3(-_balanco.x, _balanco.y, 0) * .2 + Vector3(0, -.40, 0) * maxf(maxf(e, a * .75), 1.0 if _esp >= 0 or _comer >= 0 else 0.0); _garrafa.rotation.z = .12 + _balanco.x * .5
	_animar_katana(dt, amp, maxf(maxf(sin(clampf(_troca / .8, 0, 1) * PI) if _troca >= 0 else 0.0, smoothstep(0, .2, _esp) if _esp >= 0 else 0.0), smoothstep(0, .25, _comer) * (1 - smoothstep(1.55, 1.8, _comer)) if _comer >= 0 else 0.0))
	hud.mira(1 - maxf(0.0 if tp.ligada else a, maxf(_corr_t, e)))

# ---------- vida ----------
func _estado(dt: float) -> void:
	_sem_dano += dt; _dor = move_toward(_dor, 0, dt * 1.3); _tremor = move_toward(_tremor, 0, dt * 1.5); recarga_esp = maxf(0, recarga_esp - dt)
	hud.pos.set_shader_parameter("dor", _dor); hud.pos.set_shader_parameter("vida", clampf(vida / 100.0, 0, 1)); hud.pos.set_shader_parameter("medo", nivel.medo)
	hud.especial(id, recarga_esp, Satelite.USOS - usos_cena, nivel.tem_reator()); if maos: hud._esp.text = "%s   Composto V" % Elenco.L[id].nome if maos == 2 else Elenco.L[id].nome
	hud.saude(vida, Elenco.L[id].comida, kits)
	if morto: _cam_morte = minf(1, _cam_morte + dt * 1.6); cabeca.position.y = lerpf(_alt, .25, _cam_morte * _cam_morte); camera.rotation.z = _cam_morte * 1.1

func ferir(d: float, _de: Vector3) -> void:
	if morto: return
	if montado: d *= .5
	if maos and _punhos.guarda > .6: d *= .3; Jogo.tocar("soco", -2, .8)
	vida -= d; _sem_dano = 0; _dor = 1; _tremor = maxf(_tremor, .8); _recuo += Vector2(randf_range(-.12, .12), -.08); Jogo.tocar("dor", 0); Jogo.tocar("carne", -3); Jogo.vibrar(1, 1, .35)
	if vida <= 0:
		vida = 0; morto = true; if montado: desmontar()
		_comer = -1; _prato.visible = false; _arma.visible = false; _kat.visible = false; voando = false; if _punhos: _punhos.visible = false
		_rastro.mesh.clear_surfaces(); if _livro: _livro.visible = false
		_joia.visible = false; _gr.visible = false; _lanca = false; _esp = -1; hud.morreu(true); Jogo.tocar("susto", -2)
		await get_tree().create_timer(3.2).timeout
		if is_inside_tree(): nivel.renascer()

func renascer(p: Vector3) -> void:
	morto = false; vida = 100; kits = 1; granadas = maxi(granadas, 2); _cam_morte = 0; _dor = 0; global_position = p; velocity = Vector3.ZERO; _arma.visible = true; _troca = -1; _sacar("leve"); balas = A.pente; reserva = A.reserva; _outra = [ARMAS.metralhadora.pente, ARMAS.metralhadora.reserva]; recarga_esp = 0; _rec = -1; hud.morreu(false); if maos: so_maos(maos)

func tremer(v: float) -> void:
	_tremor = maxf(_tremor, v); if v > .3: Jogo.vibrar(v, v, .3 + v * .3)

# ---------- especiais ----------
func blindar() -> void:
	tp.blindar()
	_luva.set_shader_parameter("metal", 1.0); _luva.set_shader_parameter("camo", 0.0); _luva.set_shader_parameter("cor_luva", Color(.42, .012, .012)); _luva.set_shader_parameter("cor_manga", Color(.80, .50, .14))
func gastou(tipo: String) -> void:
	if tipo in ["katana", "reator"]: return
	recarga_esp = Satelite.RECARGA; usos_cena += 1
func especial() -> void:
	if maos: return
	if _troca >= 0 or _esp >= 0 or _rec >= 0 or _comer >= 0 or morto: return
	if nivel.tem_reator() and is_instance_valid(nivel.facef) and nivel.facef.estado != nivel.facef.E.MORTO: nivel.chamar_cena("reator"); return # primeiro o reator, depois a habilidade
	var e: String = Elenco.L[id].especial
	if e == "": hud.legenda("%s: %s." % [Elenco.L[id].nome, Elenco.L[id].texto.to_lower()], 2.5); return
	if recarga_esp > 0: Jogo.tocar("seco", -10); return
	if e in Satelite.CENAS:
		if usos_cena >= Satelite.USOS: hud.legenda("Você já usou esse especial 2 vezes neste jogo.", 2.5); Jogo.tocar("seco", -10); return
		nivel.chamar_cena(e); return
	_acao(e)
	_esp = 0.0; _soltou = false; Jogo.tocar({"joia": "carga", "livro": "livro", "mercado": "sino"}.get(e, "coleta"), -1)

func _animar_especial(dt: float) -> void:
	_esp += dt
	if _lanca: _animar_granada(); return
	if Elenco.L[id].especial == "livro":
		var s := smoothstep(0, .35, _esp) * (1 - smoothstep(1.7, 2.0, _esp)); var ab := smoothstep(.35, .85, _esp) * (1 - smoothstep(1.55, 1.8, _esp))
		_livro.visible = true; _livro.position = Vector3(-.03, -.52 + .33 * s, -.46) + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * .003 * ab; _livro.rotation.x = .75
		_capas[0].rotation.z = lerpf(PI * .49, .16, ab); _capas[1].rotation.z = lerpf(-PI * .49, -.16, ab); _livro.get_node("Luz").light_energy = ab * .7
		if _esp > 1.05 and not _soltou: _soltou = true; recarga_esp = 25; tremer(.5); nivel.invocar_bode()
		if _esp > 2.0: _esp = -1.0; _livro.visible = false
		return
	if Elenco.L[id].especial == "mercado":
		if _esp > .55 and not _soltou: _soltou = true; recarga_esp = 45; tremer(.6); nivel.invocar_mercado()
		if _esp > .9: _esp = -1.0
		return
	# Joia do Positanga: ergue o polegar, carrega e solta o raio.
	_joia.visible = true; var sobe := smoothstep(0, .22, _esp) * (1 - smoothstep(1.55, 1.85, _esp)); var c := clampf(_esp / .75, 0, 1); var raio := _esp > .75 and _esp < 1.45
	var tr := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * (.004 * c if _esp < .75 else (.010 if raio else 0.0))
	_joia.position = Vector3(-.10, -.42 + .34 * sobe, -.40 - (.07 if raio else 0.0)) + tr; _joia.rotation = Vector3(.05, -.12, 0)
	_luz_j.light_energy = c * 3 if _esp < .75 else (16.0 if raio else 0.0); _brilho.visible = _esp < 1.5; _brilho.scale = Vector3.ONE * (.15 + c * .9 + (randf() * .8 if raio else 0.0))
	if raio: _tremor = maxf(_tremor, .45)
	if _esp > .75 and not _soltou:
		_soltou = true; recarga_esp = 9; Jogo.tocar("raio", 3); tremer(.8); nivel.raio_joia(tp.corpo.mao if tp.ligada else _joia, camera)
	if _esp > 1.85: _esp = -1.0; _joia.visible = false; _luz_j.light_energy = 0

# ---------- comida (kit médico de cada um) ----------
func _mao_com(coisa: Node3D, luva: Material) -> Node3D:
	var n := Node3D.new(); camera.add_child(n); var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mao_garrafa.res"); m.material_override = luva; m.rotation.y = PI / 2; n.add_child(m); n.add_child(coisa)
	for g in n.find_children("*", "GeometryInstance3D", true, false): g.layers = 2; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
func comer() -> void:
	if _troca >= 0 or _comer >= 0 or _rec >= 0 or _esp >= 0 or montado or morto: return
	if kits <= 0: hud.legenda("Você está sem %s. Procure pela faculdade." % Elenco.L[id].comida.to_lower(), 2.5); return
	if vida >= 100: hud.legenda("Sua vida já está cheia.", 2.0); return
	_comer = 0.0; _soltou = false; _acao("comer")
func _animar_comida(dt: float) -> void:
	var antes := _comer; _comer += dt; _prato.visible = true; var s := smoothstep(0, .35, _comer) * (1 - smoothstep(1.45, 1.8, _comer)); var boca := smoothstep(.35, .6, _comer) * (1 - smoothstep(1.35, 1.55, _comer)); var mord := absf(sin(_comer * 9)) * boca
	_prato.position = Vector3(-.16, -.50, -.40).lerp(Vector3(-.03, -.17, -.33), s) + Vector3(.02, .045 + mord * .015, .10) * boca; _prato.rotation = Vector3(.55 * boca, .2, -.1 * s)
	for x in [.6, .95, 1.25]: if antes < x and _comer >= x: Jogo.tocar("gole" if id == "positanga" else "mordida", -2, randf_range(.9, 1.1))
	if _comer > 1.4 and not _soltou: _soltou = true; kits -= 1; vida = minf(100, vida + 45); hud.legenda("%s: +45 de vida" % Elenco.L[id].comida, 1.8)
	if _comer > 1.8: _comer = -1.0; _prato.visible = false

func _montar_livro(luva: Material) -> void:
	_livro = Node3D.new(); camera.add_child(_livro); _livro.visible = false; var couro := StandardMaterial3D.new(); couro.albedo_color = Color(.10, .03, .02); couro.roughness = .6; var pag := StandardMaterial3D.new(); pag.albedo_texture = load("res://assets/gerados/pagina.png"); pag.emission_enabled = true; pag.emission_texture = load("res://assets/gerados/pagina_luz.png"); pag.emission = Color(.3, .7, 1); pag.emission_energy_multiplier = .9; pag.albedo_color = Color(.45, .42, .36)
	for l in [1, -1]:
		var c := Node3D.new(); _livro.add_child(c); _capas.append(c)
		for q in [[Vector3(.165, .008, .235), Vector3(.083, 0, 0), couro], [Vector3(.152, .020, .220), Vector3(.077, .013, 0), null]]: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[0]; i.mesh = b; i.position = Vector3(q[1].x * l, q[1].y, 0); i.material_override = q[2] if q[2] else Comida.mat(Color(.62, .54, .38), .95); c.add_child(i)
		var f := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(.150, .218); f.mesh = p; f.position = Vector3(.077 * l, .0236, 0); f.material_override = pag; c.add_child(f)
	var m := MeshInstance3D.new(); m.mesh = load("res://assets/gerados/mao_fuzil_esquerda.res"); m.material_override = luva; m.rotation.y = PI / 2; m.position = Vector3(-.01, -.055, .05); _livro.add_child(m)
	for g in _livro.find_children("*", "GeometryInstance3D", true, false): g.layers = 2; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var z := OmniLight3D.new(); z.name = "Luz"; z.light_color = Color(.35, .7, 1); z.omni_range = 5; z.light_energy = 0; z.position = Vector3(0, .25, 0); _livro.add_child(z)

# ---------- montaria do CEO ----------
func montar_em(b: Bicho) -> void:
	if montado or morto or _esp >= 0: return
	montado = b; b.montar(); global_position = b.global_position; rotation.y = b.rotation.y + PI; _arma.visible = false; _metra.girar(false, 9); _troca = -1; _rec = -1; _comer = -1; _prato.visible = false; _ads = 0; if agachado: _agachar()
	add_collision_exception_with(b); hud.mira(0); hud.dica(""); hud.legenda("%s ataca   %s desmonta" % [Jogo.tecla("atirar"), Jogo.tecla("interagir")], 4); _cad_b = .3
func desmontar() -> void:
	if not montado: return
	var b := montado; montado = null; _investe = -1; if is_instance_valid(b): b.desmontar(); remove_collision_exception_with(b)
	if not morto: _arma.visible = true
func _montado(dt: float) -> void:
	if not is_instance_valid(montado): montado = null; _arma.visible = not morto; return
	var o := Input.get_vector("olhar_esq", "olhar_dir", "olhar_cima", "olhar_baixo"); if o != Vector2.ZERO: _olhar(o * o.length() * Vector2(3.0, 2.2) * Jogo.op.sens_controle * dt)
	_cad_b -= dt; _recuo = _recuo.lerp(Vector2.ZERO, 1 - exp(-dt * 7)); _balanco = _balanco.lerp(Vector2.ZERO, 1 - exp(-dt * 9)); var tr := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * _tremor * _tremor * .05
	camera.rotation = Vector3(_pitch + _recuo.y, _recuo.x, _balanco.x * .15) + tr; camera.fov = lerpf(camera.fov, 74 + _inv_vel * 1.6, 1 - exp(-dt * 6)); hud.mira(0); hud.montaria("%s  %ds" % [montado.tipo.to_upper(), ceili(montado.resta())]); hud.dica("")
	if Input.is_action_just_pressed("lanterna"): lanterna.visible = not lanterna.visible; Jogo.tocar("lanterna", -8)
	if Input.is_action_just_pressed("atirar") and _cad_b <= 0: atacar_montado()
	elif Input.is_action_just_pressed("interagir") and _cad_b <= 0: desmontar()
func atacar_montado() -> void:
	var touro: bool = montado.tipo == "touro"; _cad_b = 2.2 if touro else 1.15; _investe = 0.0; montado.atacar(); _acao("investida")
	Jogo.vibrar(.8, .8, .3)
func _cavalgar(dt: float) -> void:
	if not is_instance_valid(montado): return
	var i := Input.get_vector("esq", "dir", "frente", "tras"); var touro: bool = montado.tipo == "touro"; var d := basis * Vector3(i.x * .7, 0, i.y); var vel := 6.2 if touro else 4.9
	if _investe >= 0:
		_investe += dt
		if touro:
			d = -basis.z; vel = 10.5; nivel.atropelar(global_position - basis.z * 1.2, 1.45, 150, montado, -basis.z)
			if _investe > .85: _investe = -1
		elif _investe > .28: _investe = -1; nivel.atropelar(global_position - basis.z * 1.5, 1.9, 135, montado, -basis.z); tremer(.45)
	var h := Vector3(velocity.x, 0, velocity.z).lerp(d * vel, 1 - exp(-dt * (6 if _investe >= 0 else 4))); velocity = Vector3(h.x, velocity.y - 14 * dt if not is_on_floor() else -.1, h.z); move_and_slide(); _inv_vel = Vector2(get_real_velocity().x, get_real_velocity().z).length()
	_bob += _inv_vel * dt * 1.5; cabeca.position = cabeca.position.lerp(Vector3(sin(_bob) * .02, 1.98 - absf(sin(_bob)) * .06, 0), 1 - exp(-dt * 9)); _alt = 1.66
	montado.seguir(global_position, rotation.y + PI, _inv_vel); nivel.abrir_porta_perto(self, true)
