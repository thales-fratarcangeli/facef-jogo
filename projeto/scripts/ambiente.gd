extends Node3D
## Faculdade assombrada de dois andares: hall com escadaria, dois corredores, doze salas e o Facef solto. Ainda sem missão.
const L := 2.4; const F := .24; const ALT := 3.0
# Ala térrea (0-12), hall de pé-direito duplo com escadaria e mezanino (13-20) e ala do segundo andar (21-33).
# O segundo andar fica ao lado, não em cima: assim cada ponto da planta tem uma só altura.
const MAPA := [
	"##################################",
	"#...#...#...#........#...#...#...#",
	"#...#...#...#........#...#...#...#",
	"#...#...#...#........#...#...#...#",
	"##D###D###D##........##D###D###D##",
	"#................................#",
	"##D###D###D##........##D###D###D##",
	"#...#...#...#........#...#...#...#",
	"#...#...#...#........#...#...#...#",
	"#...#...#...#........#...#...#...#",
	"#D############D#D#################",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"#................................#",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"#...........#........#...........#",
	"##D#######D#####D#######D######D##",
	"#................................#",
	"###D#####D####D####D###D#######D##",
	"#...........#........#...#.......#",
	"#...........#........#...#.......#",
	"#...........#........#...........#",
	"#...........#........#...#.......#",
	"#........................#.......#",
	"#...........#........#...#.......#",
	"#...........#........#...#.......#",
	"#...........#........#...#.......#",
	"#...........#........#...#.......#",
	"#######################D##########",
	"#######################.##########",
	"#######################.##########",
	"#######################.##########",
	"#######################.##########",
	"#................................#",
	"##D#######D######D#####D######D###",
	"#.......#...#........#...#.......#",
	"#.......#...#........#...#.......#",
	"#.......#...#........#...#.......#",
	"#.......#...#........#...#.......#",
	"#.......#...#........#...#.......#",
	"#.......#...#........#...#.......#",
	"##################################"]
# Laboratório (fileiras 33 a 45), 4 m abaixo do térreo e ao sul dele: 23 escada, 24 corredor, 25 testes, 26 celas, 27 câmara, 28 necrotério, 29 servidores.
const FUNDO := 4.0; const LAB := 32; const DESCE := 34; const CORR := 37
# Ala sul (fileiras 11 a 32), toda no térreo. Zonas: 15 refeitório, 16 pátio a céu aberto, 17 teatro, 18 corredor sul, 19 ginásio, 20 garagem, 21 caldeira, 22 biblioteca central.
const TOPO := {15: 4.2, 16: 7.5, 17: 6.0, 18: 3.0, 19: 7.5, 20: 3.0, 21: 4.2, 22: 5.4, 24: 3.0 - FUNDO, 25: 3.0 - FUNDO, 26: 3.0 - FUNDO, 27: 6.0 - FUNDO, 28: 3.0 - FUNDO, 29: 3.0 - FUNDO}
# Passagens entre as zonas: [de, para, porta ou -1 se for vão aberto]
const PASSA := [[12, 13, -1], [13, 14, -1], [6, 15, 12], [13, 16, 13], [13, 16, 14], [15, 18, 15], [15, 18, 16], [16, 18, 17], [17, 18, 18], [17, 18, 19], [18, 19, 20], [18, 19, 21], [18, 20, 22], [18, 20, 23], [18, 21, 24], [18, 22, 25], [15, 16, -1], [16, 17, -1], [19, 20, -1], [20, 21, -1], [21, 22, -1], [21, 23, 26], [23, 24, -1], [24, 25, 27], [24, 26, 28], [24, 27, 29], [24, 28, 30], [24, 29, 31]]
const H := 3.24; const ESC0 := 17; const MEZ := 19; const ALA2 := 21; const GRADIL := 32 # GRADIL: camada que só barra corpos, não balas
var jogador: Jogador; var hud; var _mats := {}; var _px := []; var _pz := []; var _marcas := []; var _capsulas := []; var _piscam := []; var medo := 0.0; var facef; var bujoes := []; var minis := []; var bichos := []; var fantoches := []; var pronto := false; var _acordou := false; var _explorar := true; var _avisos := {}; var portas := []; var _grade: AStarGrid2D; var _prox_som := 9.0; var _salas := {}; var _vis := {}; var _tsala := 0.0; var _perigo: AudioStreamPlayer

func _ready() -> void:
	_explorar = not Jogo.teste or "--explorar" in OS.get_cmdline_user_args()
	if Jogo.teste and not Rede.ativo: Rede._args()
	seed(4242) # mesmos móveis nos mesmos lugares para todos os jogadores
	_px = _eixo(34); _pz = _eixo(46)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.55, .65, .75); e.ambient_light_energy = .10
	e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.15; e.glow_enabled = true; e.glow_intensity = .5; e.glow_bloom = .04
	Jogo.ambiente(e, true); amb = e; we.environment = e; add_child(we); espelho = Espelho.new(); espelho.nivel = self; add_child(espelho)
	_construir(); var antes := get_child_count(); _mobiliar(); _praticas(); _separar_salas(antes); randomize()
	hud = load("res://scripts/hud.gd").new(); add_child(hud)
	jogador = Jogador.new(); jogador.nivel = self; jogador.hud = hud; jogador.position = Vector3(_cx(1), .05, _cz(5)); jogador.rotation.y = -PI / 2; add_child(jogador)
	var a := AudioStreamPlayer.new(); a.stream = Jogo.laco("ambiente"); a.volume_db = -6; add_child(a); a.play()
	for x in [["musica", -13], ["vento", -15]]: var au := AudioStreamPlayer.new(); au.stream = Jogo.laco(x[0]); au.volume_db = x[1]; add_child(au); au.play()
	_perigo = AudioStreamPlayer.new(); _perigo.stream = Jogo.laco("perseguicao"); _perigo.volume_db = -60; add_child(_perigo); _perigo.play()
	hud.legenda("%s especial   %s granada   %s lanterna   %s correr   %s pular   %s câmera" % [Jogo.tecla("especial"), Jogo.tecla("granada"), Jogo.tecla("lanterna"), Jogo.tecla("correr"), Jogo.tecla("pular"), Jogo.tecla("visao")], 9)
	await get_tree().physics_frame; await get_tree().physics_frame
	_fazer_grade()
	if _explorar: pistas = Pistas.new(); pistas.nivel = self; add_child(pistas)
	else: nascer_facef()
	if not Rede.cliente(): por_reator(_sortear_reator())
	pronto = true; Relator.carregando = false; Rede.entrou(self)
	if Rede.host: hud.legenda("Sala aberta! Esperando seu amigo entrar...", 9)
	if Jogo.teste and not "--passeio" in OS.get_cmdline_user_args(): set_meta("roteiro", load("res://ferramentas/roteiro%s.gd" % ("_grafico" if "--grafico" in OS.get_cmdline_user_args() else "_especiais" if "--especiais" in OS.get_cmdline_user_args() else "_terceira" if "--visao3" in OS.get_cmdline_user_args() else "_sentado" if "--sentado" in OS.get_cmdline_user_args() else "_heli" if "--heli" in OS.get_cmdline_user_args() else "_final" if "--final" in OS.get_cmdline_user_args() else "_posto" if "--posto" in OS.get_cmdline_user_args() else "_katana" if "--katana" in OS.get_cmdline_user_args() else "_protesto" if "--protesto" in OS.get_cmdline_user_args() else "_mapa" if "--mapa" in OS.get_cmdline_user_args() else "_reator" if "--reator" in OS.get_cmdline_user_args() else "_corrida" if "--corrida" in OS.get_cmdline_user_args() else "_motos" if "--motos" in OS.get_cmdline_user_args() else "_onibus" if "--onibus" in OS.get_cmdline_user_args() else "_explorar" if _explorar else ("_rede" if Rede.ativo else ""))).new()); get_meta("roteiro").rodar(self)

func _eixo(n: int) -> Array:
	var r := [0.0]; var finas: Array = [0, 4, 6, 10, 20, 22, 32, 38, 45] if n != 34 else [0, 4, 8, 12, 21, 25, 29, 33]
	for i in n: r.append(r[-1] + (F if i in finas else L))
	return r
func _rampa(z: float) -> float: return -FUNDO * clampf((z - _pz[DESCE]) / (_pz[CORR] - _pz[DESCE]), 0, 1) if _pz.size() > CORR else 0.0 # escada do laboratório
func _piso(i: int, k: int, x: float, z := 0.0) -> float: # altura do chão da célula (i, k) no ponto (x, z); o z só importa na escada do laboratório
	if k > LAB: return -FUNDO if k >= CORR else _rampa(z)
	if k > 10: return 0.0
	if i >= MEZ: return H
	return H * (x - _px[ESC0]) / (_px[MEZ] - _px[ESC0]) if i >= ESC0 and k in [4, 5, 6] else 0.0
func _zona(i: int, k: int) -> int: # zona da célula na ala sul; vãos e portas contam como corredor, de teto baixo
	if k < 11: return -1
	if k >= LAB: return 23 if k < CORR else (24 if k <= CORR + 1 else (25 if i < 8 else (26 if i < 12 else (27 if i < 21 else (28 if i < 25 else 29)))))
	if k in [20, 21, 22] or i in [12, 21] or (i == 25 and k > 22): return 18
	if k < 20: return 15 if i < 12 else (16 if i < 21 else 17)
	return 19 if i < 12 else (20 if i < 21 else (21 if i < 25 else 22))
func _topo(i: int, k: int) -> float:
	if k >= LAB and k < CORR: return [3.0, 3.0, 3.0, 1.9, .5][k - LAB]
	return TOPO[_zona(i, k)] if k > 10 else (ALT if k == 10 else (H + ALT if i > 12 else ALT))
func altura(p: Vector3) -> float:
	if onibus: return onibus.altura(p)
	if p.z > _pz[10]: return _rampa(p.z) if p.z > _pz[LAB] else 0.0
	if p.x >= _px[MEZ]: return H
	return H * (p.x - _px[ESC0]) / (_px[MEZ] - _px[ESC0]) if p.x > _px[ESC0] and p.z > _pz[4] and p.z < _pz[7] else 0.0
func no_hall(p: Vector3) -> bool: # lugares de teto alto, onde ele não anda pelo teto
	if p.z > _pz[10]: return _sala_de(p) not in [18, 20, 24, 25, 26, 28, 29]
	return p.x > _px[12] and p.x < _px[ALA2 + 1]
func no_chao(p: Vector3, y := .05) -> Vector3: return Vector3(p.x, altura(p) + y, p.z)
func reto(a: Vector3, b: Vector3) -> bool: # dá para andar em linha reta de um ao outro
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP * .5, b + Vector3.UP * .5, 17 | GRADIL)).is_empty()
func _cx(i: int) -> float: return (_px[i] + _px[i + 1]) / 2
func _cz(i: int) -> float: return (_pz[i] + _pz[i + 1]) / 2
func _c(x: int, z: int) -> String: return MAPA[z][x] if z >= 0 and z < mini(MAPA.size(), _pz.size() - 1) and x >= 0 and x < MAPA[z].length() else "#"

var espelho: Espelho
func mat(tex: String, tom := Color.WHITE, suj := .6, umi := 0.0, barra := 0.0) -> ShaderMaterial:
	var k := "%s%s%s%s" % [tex, tom, suj, umi]
	if not _mats.has(k):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/superficie.gdshader")
		for x in [["t_cor", "diff"], ["t_nor", "nor"], ["t_arm", "arm"]]: m.set_shader_parameter(x[0], load("res://assets/texturas/%s_%s.jpg" % [tex, x[1]]))
		m.set_shader_parameter("ruido", load("res://assets/gerados/ruido.png")); m.set_shader_parameter("tom", tom); m.set_shader_parameter("sujeira", suj); m.set_shader_parameter("umidade", umi); m.set_shader_parameter("barra", barra); _mats[k] = m
		if espelho and umi > 0: espelho.aplicar(m)
	return _mats[k]

func _quad(s: SurfaceTool, o: Vector3, u: Vector3, v: Vector3, esc: float) -> void:
	# Retângulo visto de frente: o = canto inferior esquerdo, u = direita, v = cima.
	var n := u.cross(v).normalized(); var ud := u.normalized(); var vd := v.normalized()
	for p in [o, o + v, o + u + v, o, o + u + v, o + u]:
		s.set_normal(n); s.set_tangent(Plane(ud, 1.0)); s.set_uv(Vector2(p.dot(ud), -p.dot(vd)) / esc); s.add_vertex(p)

func _construir() -> void:
	var s := {}
	for k in ["reboco", "azulejo", "piso_c", "piso_s", "piso_h", "piso_e", "piso_m", "rampa", "teto", "lab_a", "lab_r", "lab_p", "lab_t"]: s[k] = SurfaceTool.new(); s[k].begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in _pz.size() - 1: for x in 34:
		if _c(x, z) == "#": continue
		var x0: float = _px[x]; var x1: float = _px[x + 1]; var z0: float = _pz[z]; var z1: float = _pz[z + 1]; var dx := x1 - x0; var dz := z1 - z0
		if z > LAB: _celula_lab(s, x, z, x0, x1, z0, z1); if _c(x, z) != "D": continue
		var ya := _piso(x, z, x0); var yb := _piso(x, z, x1); var tp := _topo(x, z); var hall := x > 12 and x < ALA2 and z < 11; var zn := _zona(x, z); var esc: bool = ya != yb
		var sp: Dictionary = s if z <= LAB else {"azulejo": s.lab_a, "reboco": s.lab_r}
		if z <= LAB: _quad(s["rampa" if esc else ("piso_h" if hall or zn in [15, 22] else ("piso_e" if zn in [16, 20, 21] else ("piso_m" if zn in [17, 19] else ("piso_c" if z in [4, 5, 6, 10] or zn == 18 else "piso_s"))))], Vector3(x0, ya, z1), Vector3(dx, yb - ya, 0), Vector3(0, 0, -dz), 2.0)
		if zn != 16 and z <= LAB: _quad(s.teto, Vector3(x0, tp, z0), Vector3(dx, 0, 0), Vector3(0, 0, dz), 2.4)
		for w in [[x, z - 1, Vector3(x0, ya, z0), Vector3(dx, 0, 0)], [x, z + 1, Vector3(x1, ya, z1), Vector3(-dx, 0, 0)], [x - 1, z, Vector3(x0, ya, z1), Vector3(0, 0, -dz)], [x + 1, z, Vector3(x1, ya, z0), Vector3(0, 0, dz)]]:
			if z > LAB: break
			var o: Vector3 = w[2]; var u: Vector3 = w[3]
			if _c(w[0], w[1]) == "#": _parede(s, o, u, tp - ya); continue
			if esc: continue
			var ha := _piso(w[0], w[1], o.x, o.z) - ya; var hb := _piso(w[0], w[1], o.x + u.x, o.z + u.z) - ya # vizinho mais alto: lateral da escada e frente do mezanino
			if ha > .01 or hb > .01: _face(s.reboco, o, u, ha, hb)
			var tv := _topo(w[0], w[1]); if tv < tp - .01: _quad(s.reboco, Vector3(o.x, tv, o.z), u, Vector3(0, tp - tv, 0), 2.0)
		if _c(x, z) == "D":
			var m := (x0 + x1) / 2; var a := m - .55; var b := m + .55; var y := ya
			for f in [[z1, 1.0], [z0, -1.0]]: # faces voltadas para o corredor e para a sala
				for r in [[x0, a], [b, x1]]:
					if f[1] > 0: _parede(sp, Vector3(r[0], y, f[0]), Vector3(r[1] - r[0], 0, 0))
					else: _parede(sp, Vector3(r[1], y, f[0]), Vector3(r[0] - r[1], 0, 0))
				_quad(sp.reboco, Vector3(a if f[1] > 0 else b, y + 2.12, f[0]), Vector3(1.1 * f[1], 0, 0), Vector3(0, ALT - 2.12, 0), 2.0)
			_parede(sp, Vector3(a, y, z1), Vector3(0, 0, -dz)); _parede(sp, Vector3(b, y, z0), Vector3(0, 0, dz))
			_quad(sp.reboco, Vector3(a, y + 2.12, z0), Vector3(1.1, 0, 0), Vector3(0, 0, dz), 2.0)
			var ferro := mat("rusty_metal_02", Color(.6, .6, .6), .4)
			for q in [[Vector3(.05, 2.14, F + .05), Vector3(a, y + 1.07, _cz(z))], [Vector3(.05, 2.14, F + .05), Vector3(b, y + 1.07, _cz(z))], [Vector3(1.15, .05, F + .05), Vector3(m, y + 2.12, _cz(z))]]: _caixa(q[0], q[1], ferro)
			var p := Porta.new(); p.position = Vector3(m - .54, y + .01, _cz(z)); add_child(p); portas.append(p); p.montar(mat("rusty_painted_metal", Color(.62, .72, .66), .5), ferro)
	var mats := {"lab_a": mat("rusty_painted_metal", Color(.58, .66, .64), .45, 0.0, 1.0), "lab_r": mat("concrete_wall_006", Color(.66, .70, .70), .6), "lab_p": mat("floor_tiles_06", Color(.62, .68, .68), .5, .55), "lab_t": mat("cracked_concrete_wall", Color(.50, .54, .55), .8), "reboco": mat("worn_plaster_wall", Color(.92, .88, .76), .75), "azulejo": mat("rusty_painted_metal", Color(.34, .50, .56), .55, 0.0, 1.0), "piso_c": mat("worn_tile_floor", Color(.75, .75, .72), .6, .75), "piso_h": mat("dirty_tiles", Color(.70, .66, .60), .55, .55), "rampa": null, "piso_e": mat("damaged_concrete_floor", Color(.62, .63, .64), .6, .7), "piso_m": mat("rough_pine_door", Color(.62, .44, .28), .5, .3), "piso_s": mat("old_linoleum_flooring_01", Color(.8, .78, .72), .75, .45), "teto": mat("cracked_concrete_wall", Color(.62, .63, .6), .8)}
	for k in s:
		var ms: ArrayMesh = s[k].commit(); if ms.get_surface_count() == 0: continue
		var mi := MeshInstance3D.new(); mi.mesh = ms; mi.material_override = mats[k]; mi.name = k; add_child(mi); mi.create_trimesh_collision(); if k == "rampa": mi.mesh = null
	# Laje maciça sob o térreo: a malha do piso só barra por cima e um objeto pesado podia atravessar
	var lj := StaticBody3D.new(); var lc := CollisionShape3D.new(); var lb := BoxShape3D.new(); var lz: float = _pz[mini(LAB + 1, _pz.size() - 1)]; lb.size = Vector3(_px[-1], 1.0, lz); lc.shape = lb; lj.add_child(lc); lj.position = Vector3(_px[-1] / 2, -.504, lz / 2); add_child(lj)
	if _pz.size() > CORR: var l2 := StaticBody3D.new(); var c2 := CollisionShape3D.new(); var b2 := BoxShape3D.new(); b2.size = Vector3(_px[-1], 1.0, _pz[-1] - _pz[CORR]); c2.shape = b2; l2.add_child(c2); l2.position = Vector3(_px[-1] / 2, -FUNDO - .504, (_pz[-1] + _pz[CORR]) / 2); add_child(l2)
	# Rodapé e canos aparentes no corredor
	var cano := mat("rusty_metal_02", Color(.7, .68, .64), .5)
	for i in 3:
		var c := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = [.055, .035, .035][i]; cy.bottom_radius = cy.top_radius; cy.height = _px[12] - _px[1]; cy.radial_segments = 14; c.mesh = cy; c.material_override = cano; c.rotation.z = PI / 2; c.position = Vector3((_px[1] + _px[12]) / 2, 2.84 - i * .02, _pz[5] + .13 + i * .13); add_child(c)

func _celula_lab(s: Dictionary, x: int, z: int, x0: float, x1: float, z0: float, z1: float) -> void:
	## Chão, teto e paredes do laboratório. Só a escada tem o chão inclinado, e no sentido z.
	var dx := x1 - x0; var dz := z1 - z0; var ya := _piso(x, z, x0, z0); var yb := _piso(x, z, x0, z1); var tp := _topo(x, z); var p := {"azulejo": s.lab_a, "reboco": s.lab_r}
	_quad(s.rampa if ya != yb else s.lab_p, Vector3(x0, yb, z1), Vector3(dx, 0, 0), Vector3(0, ya - yb, -dz), 2.0); _quad(s.lab_t, Vector3(x0, tp, z0), Vector3(dx, 0, 0), Vector3(0, 0, dz), 2.4)
	for w in [[x, z - 1, Vector3(x0, ya, z0), Vector3(dx, 0, 0)], [x, z + 1, Vector3(x1, yb, z1), Vector3(-dx, 0, 0)], [x - 1, z, Vector3(x0, minf(ya, yb), z1), Vector3(0, 0, -dz)], [x + 1, z, Vector3(x1, minf(ya, yb), z0), Vector3(0, 0, dz)]]:
		var o: Vector3 = w[2]; var u: Vector3 = w[3]
		if _c(w[0], w[1]) == "#": _parede(p, o, u, tp - o.y); continue
		var tv := _topo(w[0], w[1]); if tv < tp - .01: _quad(s.lab_r, Vector3(o.x, tv, o.z), u, Vector3(0, tp - tv, 0), 2.0)

func _parede(s: Dictionary, o: Vector3, u: Vector3, h := ALT) -> void:
	_quad(s.azulejo, o, u, Vector3(0, 1.45, 0), 1.6); _quad(s.reboco, o + Vector3(0, 1.45, 0), u, Vector3(0, h - 1.45, 0), 2.0)
func _face(s: SurfaceTool, o: Vector3, u: Vector3, ha: float, hb: float) -> void:
	# Parede de topo inclinado: ha no começo, hb no fim.
	var n := u.cross(Vector3.UP).normalized(); var ud := u.normalized(); var c := o + u + Vector3.UP * hb
	for p in [o, o + Vector3.UP * ha, c, o, c, o + u]: s.set_normal(n); s.set_tangent(Plane(ud, 1.0)); s.set_uv(Vector2(p.dot(ud), -p.y) / 2.0); s.add_vertex(p)

func _caixa(t: Vector3, p: Vector3, m: Material) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = Malhas.caixa(t); i.position = p; i.material_override = m; add_child(i); return i

func por(n: String, p: Vector3, giro := 0.0, so := "", solido := true, tombo := Vector3.ZERO) -> Node3D:
	var r := Node3D.new(); r.position = p; r.rotation = tombo + Vector3(0, deg_to_rad(giro), 0); add_child(r)
	var m: Node3D = load("res://assets/modelos/%s/%s.gltf" % [n, n]).instantiate(); r.add_child(m); var cx := AABB(); var pri := true
	for g in m.find_children("*", "MeshInstance3D", true, false):
		if so != "" and not String(g.name).begins_with(so): g.visible = false; continue
		var q: AABB = r.global_transform.affine_inverse() * g.global_transform * g.get_aabb(); cx = q if pri else cx.merge(q); pri = false
		g.visibility_range_end = 26
	if so != "": m.position = -Vector3(cx.get_center().x, 0, cx.get_center().z); cx.position += m.position
	if solido:
		var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var f := BoxShape3D.new(); f.size = cx.size; c.shape = f; c.position = cx.get_center(); b.add_child(c); r.add_child(b)
	return r

func luz(p: Vector3, cor: Color, en: float, pisca := 0.0) -> void:
	var g := por("mounted_fluorescent_lights", p, 0, "mounted_fluorescent_lights_a", false)
	var tubo := _caixa(Vector3(.84, .012, .022), p + Vector3(0, -.045, 0), null); var m := StandardMaterial3D.new(); m.emission_enabled = true; m.emission = cor; m.emission_energy_multiplier = 5; tubo.material_override = m; tubo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in g.find_children("*", "GeometryInstance3D", true, false): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := SpotLight3D.new(); l.position = p + Vector3(0, -.06, 0); l.rotation.x = -PI / 2; l.spot_angle = 74; l.spot_range = 6.5; l.spot_attenuation = .9; l.spot_angle_attenuation = .7; l.light_color = cor; l.light_energy = en * 2.6; l.shadow_enabled = true; l.shadow_bias = .05; l.light_volumetric_fog_energy = 1.6
	l.distance_fade_enabled = true; l.distance_fade_begin = 18; l.distance_fade_length = 6; l.distance_fade_shadow = 14; add_child(l)
	if pisca > 0: _piscam.append({"l": l, "m": m, "e": en * 2.6, "p": pisca, "t": 0.0, "on": true})
	var z := AudioStreamPlayer3D.new(); z.stream = Jogo.laco("zumbido"); z.position = p; z.volume_db = -26; z.max_distance = 7; z.unit_size = 1.5; add_child(z); z.play()

func _process(dt: float) -> void:
	_clima(dt)
	for k in _piscam:
		k.t -= dt
		if k.t < 0: k.on = not k.on if randf() < k.p else true; k.t = randf_range(.03, .12) if not k.on or randf() < .5 else randf_range(.4, 3.5)
		var v: float = 1.0 if k.on else .06
		k.l.light_energy = k.e * v; k.m.emission_energy_multiplier = 5 * v

func _mobiliar() -> void:
	var frio := Color(.80, .94, 1.0); var quente := Color(1, .86, .66)
	var s := func(cx: int, cz: int, dx: float, dz: float, y := 0.0) -> Vector3: return Vector3(_cx(cx) + dx, y + (H if cx >= MEZ else 0.0), _cz(cz) + dz)
	# Corredor com armários
	luz(Vector3(_cx(3), 2.98, _cz(5)), frio, 2.6, .75); luz(Vector3(_cx(9), 2.98, _cz(5)), Color(.82, 1, .86), 2.2, .25)
	armarios(s.call(3, 5, .55, -.97), 5, 0); armarios(s.call(7, 5, .55, -.97), 5, 0); armarios(s.call(5, 5, -.55, .97), 5, 180)
	por("metal_trash_can", s.call(9, 5, -.2, .85), 0, "metal_trash_can_rust"); por("WetFloorSign_01", s.call(7, 5, .2, .3), 35, "", false, Vector3(-1.45, 0, .1)).position.y = .13; por("korean_fire_extinguisher_01", s.call(11, 5, 1.0, .85), -90); por("wall_clock", s.call(6, 5, 0, -1.19, 2.45), 0, "", false)
	placa("SALA 101", s.call(2, 5, 0, -1.17, 2.32), 0); placa("SALA 102", s.call(6, 5, -.95, -1.17, 1.75), 0); placa("LABORATÓRIO", s.call(10, 5, 0, -1.17, 2.32), 0); placa("BIBLIOTECA", s.call(2, 5, 0, 1.17, 2.32), 180); placa("DEPÓSITO", s.call(6, 5, 0, 1.17, 2.32), 180); placa("AUDITÓRIO", s.call(10, 5, 0, 1.17, 2.32), 180)
	for i in 5: papel(s.call(2 + i * 2, 5, randf_range(-.8, .8), randf_range(-.6, .6)))
	# 101 e 102: salas de aula, lousa na parede do fundo
	for sala in [2, 6]:
		lousa(s.call(sala, 2, 0, -3.57, 1.45), "ELE JÁ ESTÁ\nAQUI DENTRO" if sala == 2 else "NÃO DIGA\nO NOME DELE")
		for i in 3: for k in 3:
			var caos: bool = sala == 6 and (i + k) % 3 == 1; var p: Vector3 = s.call(sala, 2, -2.0 + i * 2.0 + randf_range(-.1, .1), -1.5 + k * 1.45 + randf_range(-.1, .1))
			if caos: por("SchoolChair_01", p + Vector3(.3, .22, .2), randf() * 360, "", true, Vector3(-1.5, 0, 0)); continue
			por("SchoolDesk_01", p, 180 + randf_range(-8, 8)); por("SchoolChair_01", p + Vector3(0, 0, .62), 180 + randf_range(-25, 25))
			if randf() < .5: papel(p + Vector3(.7, 0, .1))
		luz(s.call(sala, 2, 0, -.6, 2.98), frio, 1.9 if sala == 2 else 1.4, .5 if sala == 2 else .9)
	por("metal_office_desk", s.call(2, 2, 2.3, -2.75), 180); por("book_encyclopedia_set_01", s.call(2, 2, 2.4, -2.8, .80), 10, "", false)
	# Laboratório
	for i in 2: por("metal_office_desk", s.call(10, 2, -1.7 + i * 3.3, -.9), 0); por("metal_stool_01", s.call(10, 2, -1.9 + i * 3.3, .1), 0)
	por("chemistry_set", s.call(10, 2, -1.7, -.9, .79), 0, "", false); por("vintage_microscope", s.call(10, 2, 1.5, -.9, .79), 20, "", false); por("medical_box", s.call(10, 2, 2.1, -.8, .79), -20, "", false)
	for i in 3: por("worn_metal_rack", s.call(10, 2, -2.4 + i * 1.1, -3.27), 0); por("cardboard_box_01", s.call(10, 2, -2.4 + i * 1.1, -3.25, .47), i * 40, "", false)
	por("drawer_cabinet", s.call(10, 2, 3.3, -2.4), -90); luz(s.call(10, 2, 0, -.6, 2.98), Color(.75, 1, .80), 2.2)
	# Biblioteca
	for i in 3: por("wooden_bookshelf_worn", s.call(2, 8, -3.2, -1.4 + i * 1.6), 90)
	for i in 2: por("wooden_bookshelf_worn", s.call(2, 8, .4, .4 + i * 1.6), 90)
	por("book_encyclopedia_set_01", s.call(2, 8, -1.5, .7), 40, "", false); por("marble_bust_01", s.call(2, 8, 3.1, 3.0), -140); por("painted_wooden_chair_01", s.call(2, 8, 2.2, .9), 60); por("television_02", s.call(2, 8, 3.1, -1.6), -90); luz(s.call(2, 8, -1.2, .8, 2.98), quente, 1.7, .7)
	for i in 4: papel(s.call(2, 8, randf_range(-2, 2.5), randf_range(-2, 2.5)))
	# Depósito com bujões da cantina
	for i in 3: por("worn_metal_rack", s.call(6, 8, -2.6 + i * 1.05, 3.25), 180); por("cardboard_box_01", s.call(6, 8, -2.6 + i * 1.05, 3.2, [.47, .92, .47][i]), i * 30, "", false)
	por("old_military_crate", s.call(6, 8, 2.9, -.4), -90, "old_military_crate_a"); por("trashbag", s.call(6, 8, -3.0, -1.2), 0); por("cardboard_box_01", s.call(6, 8, 2.8, 2.9), 10); luz(s.call(6, 8, 0, .6, 2.98), quente, 1.9, .45)
	for i in 2: por_bujao(s.call(6, 8, 1.6 + i * .5, 3.1, .3))
	# Auditório
	por("projector_screen", s.call(10, 8, 0, 3.0), 180); por("portable_generator", s.call(10, 8, 2.9, 2.8), 200); por("power_box_01", s.call(10, 8, -2.6, 3.55, 1.5), 180, "", false)
	for k in 3: for i in 4: por("SchoolChair_01", s.call(10, 8, -1.8 + i * 1.2, -1.3 + k * 1.2), randf_range(-12, 12) if (i * k) % 4 != 3 else 120.0)
	luz(s.call(10, 8, 0, .8, 2.98), Color(1, .42, .30), 1.7, .3)
	_hall(s); _segundo_andar(s)
	for q in [s.call(23, 2, 2.6, 2.7), s.call(27, 8, -2.8, 2.6), s.call(31, 2, -2.7, 2.4), s.call(14, 9, .2, .4), s.call(20, 1, .3, -.3), s.call(2, 2, 1.7, -2.7, .80), s.call(6, 2, 3.1, 3.0), s.call(10, 2, 1.05, -.75, .80), s.call(2, 8, -.6, 3.0), s.call(6, 8, -1.2, -2.6), s.call(10, 8, -3.0, 2.6), s.call(9, 5, .9, .75), Vector3(_cx(10), .80, _cz(12)), Vector3(_cx(19), 0, _cz(18)), Vector3(_cx(23), 0, _cz(14)), Vector3(_cx(16), 0, _cz(21) + .8), Vector3(_cx(5), 0, _cz(27)), Vector3(_cx(13), 0, _cz(28)), Vector3(_cx(24), 0, _cz(24)), Vector3(_cx(30), 0, _cz(29))]: por_comida(q)
	_espalhar_armas(); _espalhar_municao()
	Ala.mobiliar(self); if _pz.size() > CORR: Subsolo.mobiliar(self)
	for d in [["sangue2", s.call(8, 5, -.6, .3), Vector3.UP, 1.9], ["sangue3", s.call(9, 5, .3, -1.2, 1.5), Vector3.BACK, 1.5], ["sangue1", s.call(6, 2, 1.0, .0), Vector3.UP, 1.6], ["sangue3", s.call(10, 8, 3.6, 0, 1.6), Vector3.LEFT, 1.7]]: decalque(d[0], d[1], d[2], d[3], false)

func _praticas() -> void:
	## Luzes que aparecem na própria cena: placas de saída acesas sobre as portas e luminárias de emergência.
	var caixa := StandardMaterial3D.new(); caixa.albedo_color = Color(.05, .05, .05); caixa.roughness = .6
	for i in portas.size():
		if i % 3 != 0: continue
		var p: Porta = portas[i]; var c := p.position + p.basis * Vector3(.54, 2.36, 0); var verde: bool = i % 2 == 0; var cor := Color(.12, 1, .42) if verde else Color(1, .16, .08); var m := StandardMaterial3D.new(); m.albedo_color = Color(.02, .02, .02); m.emission_enabled = true; m.emission = cor; m.emission_energy_multiplier = 1.5
		for l in [1.0, -1.0]:
			var o: Vector3 = c + p.basis * Vector3(0, 0, .16 * l); var n := Node3D.new(); n.position = o; n.rotation.y = p.rotation.y + (0.0 if l > 0 else PI); add_child(n)
			for q in [[Vector3(.40, .17, .05), Vector3.ZERO, caixa], [Vector3(.36, .13, .012), Vector3(0, 0, .024), m]]: var b := MeshInstance3D.new(); b.mesh = Malhas.caixa(q[0]); b.position = q[1]; b.material_override = q[2]; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(b)
			var t := Label3D.new(); t.text = "SAÍDA" if verde else "PERIGO"; t.font_size = 64; t.pixel_size = .0014; t.modulate = Color(.01, .01, .01); t.outline_size = 0; t.position.z = .033; n.add_child(t)
			var lz := OmniLight3D.new(); lz.light_color = cor; lz.light_energy = .55; lz.omni_range = 3.4; lz.omni_attenuation = 1.3; lz.position = Vector3(0, -.12, .25); lz.distance_fade_enabled = true; lz.distance_fade_begin = 14; lz.distance_fade_length = 5; lz.light_volumetric_fog_energy = 1.8; n.add_child(lz)
func _hall(s: Callable) -> void:
	var x0: float = _px[ESC0]; var x1: float = _px[MEZ]; var zm := _cz(5); var larg: float = _pz[7] - _pz[4]; var marm := mat("worn_tile_floor", Color(.86, .82, .74), .45, .2); var ferro := mat("rusty_metal_02", Color(.42, .40, .38), .5); var madeira := mat("rough_pine_door", Color(.42, .26, .16), .4)
	# Escadaria: 18 degraus; quem segura os pés é a rampa invisível.
	var r := Node3D.new(); add_child(r); var cx := func(t: Vector3, q: Vector3, m: Material, giro := 0.0): var i := _caixa(t, q, m); remove_child(i); i.rotation.z = giro; r.add_child(i)
	for k in 18: var pa := (x1 - x0) / 18; cx.call(Vector3(pa + .03, .20, larg - .02), Vector3(x0 + pa * (k + .5) - .015, H / 18 * (k + .5) - .10, zm), marm)
	var tap := mat("fabric_leather_02", Color(.36, .03, .03), .3)
	for k in 18: var pa := (x1 - x0) / 18; cx.call(Vector3(pa + .005, .012, 1.3), Vector3(x0 + pa * (k + .5), H / 18 * (k + .5) + .004, zm), tap); cx.call(Vector3(.012, H / 18, 1.3), Vector3(x0 + pa * k - .036, H / 18 * k - .0, zm), tap)
	# Corrimões da escada e parapeito do mezanino
	var inc := atan2(H, x1 - x0); var comp := Vector2(x1 - x0, H).length()
	for z in [_pz[4] + .06, _pz[7] - .06]:
		cx.call(Vector3(comp, .07, .09), Vector3((x0 + x1) / 2, H / 2 + 1.0, z), madeira, inc); cx.call(Vector3(comp, .03, .03), Vector3((x0 + x1) / 2, H / 2 + .16, z), ferro, inc)
		for k in 19: var x := lerpf(x0 + .06, x1 - .06, k / 18.0); cx.call(Vector3(.022, .95, .022), Vector3(x, H * (x - x0) / (x1 - x0) + .5, z), ferro)
		cx.call(Vector3(.20, 1.22, .20), Vector3(x0 - .02, .61, z), marm); cx.call(Vector3(.26, .07, .26), Vector3(x0 - .02, 1.24, z), marm); _barreira(Vector3(x1 - x0, H + 1.4, .10), Vector3((x0 + x1) / 2, (H + 1.4) / 2, z))
	for t in [[_pz[1], _pz[4]], [_pz[7], _pz[10]]]:
		var c: float = t[1] - t[0]; var m: float = (t[0] + t[1]) / 2; cx.call(Vector3(.09, .07, c), Vector3(x1 + .05, H + 1.03, m), madeira); cx.call(Vector3(.03, .03, c), Vector3(x1 + .05, H + .14, m), ferro); cx.call(Vector3(.16, .14, c), Vector3(x1 - .02, H - .05, m), marm)
		var n := int(c / .17)
		for k in n: cx.call(Vector3(.022, .90, .022), Vector3(x1 + .05, H + .57, t[0] + c * (k + .5) / n), ferro)
		_barreira(Vector3(.12, 1.5, c), Vector3(x1 + .05, H + .75, m))
	# Colunas até o teto e arremate no alto das paredes
	var pedra := mat("concrete_wall_006", Color(.80, .77, .70), .6)
	for q in [[14, 3], [14, 7], [16, 3], [16, 7]]:
		var p := Vector3(_cx(q[0]), 0, _cz(q[1])); cx.call(Vector3(.74, .34, .74), p + Vector3.UP * .17, marm); cx.call(Vector3(.70, .22, .70), p + Vector3.UP * (H + ALT - .11), marm)
		var i := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = .25; cy.bottom_radius = .29; cy.height = H + ALT - .5; cy.radial_segments = 32; i.mesh = cy; i.material_override = pedra; i.position = p + Vector3.UP * (H + ALT) / 2; r.add_child(i)
		var b := StaticBody3D.new(); var cs := CollisionShape3D.new(); var f := CylinderShape3D.new(); f.radius = .33; f.height = H + ALT; cs.shape = f; b.add_child(cs); b.position = p + Vector3.UP * (H + ALT) / 2; add_child(b)
	var cxs: float = _px[13]; var cxe: float = _px[ALA2]
	for z in [_pz[1] + .06, _pz[10] - .06]: _caixa(Vector3(cxe - cxs, .20, .12), Vector3((cxs + cxe) / 2, H + ALT - .10, z), marm)
	_fundir(r); r.position = Vector3(_cx(15), 0, _cz(5)); for i in r.get_children(): i.position -= r.position
	# Luzes penduradas, letreiro e móveis
	for l in [[s.call(15, 2, 0, 0, 4.4), Color(1, .84, .62), 3.4, .35], [s.call(15, 8, 0, 0, 4.4), Color(1, .84, .62), 3.4, .8], [s.call(14, 5, .4, 0, 4.4), Color(.80, .92, 1), 3.0, .2], [Vector3(_cx(18), H + 2.85, _cz(5)), Color(1, .45, .32), 2.6, .5], [s.call(20, 2, -.4, 0, 2.9), Color(.82, .94, 1), 2.0, .5], [s.call(20, 8, -.4, 0, 2.9), Color(.82, .94, 1), 2.0, .3]]:
		luz(l[0], l[1], l[2], l[3]); var alto: float = H + ALT - l[0].y
		if alto > .3: for d in [-.35, .35]: _caixa(Vector3(.012, alto, .012), l[0] + Vector3(d, alto / 2, 0), ferro)
	for q in [[Vector3(_cx(15), 4.1, _cz(2)), Color(1, .78, .52), 2.6], [Vector3(_cx(15), 4.1, _cz(8)), Color(1, .78, .52), 2.6], [Vector3(_cx(18), 5.3, _cz(5)), Color(1, .50, .34), 2.0]]: # claridade geral do salão
		var o := OmniLight3D.new(); o.light_color = q[1]; o.light_energy = q[2]; o.omni_range = 11; o.omni_attenuation = 1.1; o.light_volumetric_fog_energy = .35; o.position = q[0]; add_child(o)
	placa("2º ANDAR", s.call(20, 5, 1.17, -1.9, 2.3), -90); placa("SALAS 201 A 206", s.call(20, 5, 1.17, 1.9, 2.3), -90); placa("TÉRREO", Vector3(_px[13] + .02, 2.3, _cz(5) - 1.9), 90)
	_texto("NINGUÉM SE FORMA", Vector3(_px[MEZ] - .03, 2.1, _cz(2) - .1), -90, 120, Color(.45, .03, .02), .0036); _texto("NINGUÉM VAI EMBORA", Vector3(_px[MEZ] - .03, 2.1, _cz(8) + .1), -90, 120, Color(.45, .03, .02), .0033)
	for z in [-1.0, 1.0]: por("marble_bust_01", s.call(16, 5, .55, z * 2.35, .0), -90); por("wooden_bookshelf_worn", Vector3(_cx(18) + .4, 0, _cz(5) + z * 8.3), 0 if z < 0 else 180)
	por("metal_office_desk", s.call(13, 2, 1.1, 1.0), 90); por("television_02", s.call(13, 2, 1.1, 1.5, .79), 60, "", false); por("painted_wooden_chair_01", s.call(13, 2, .2, 1.0), 80); por("trashbag", s.call(13, 9, -.4, .5), 0); por("cardboard_box_01", s.call(18, 8, .3, .6), 25); por("old_military_crate", s.call(13, 8, .1, -.2), 90, "old_military_crate_a"); por("metal_trash_can", s.call(13, 4, -.6, -.6), 0, "metal_trash_can_rust")
	for i in 3: por("painted_wooden_chair_01", s.call(14 + i, 1, 0, -.5), randf_range(-15, 15) if i != 1 else 140.0)
	por("marble_bust_01", s.call(20, 1, .7, -.6), -120); por("painted_wooden_cabinet", s.call(20, 9, .6, .6), -90); armarios(s.call(20, 3, .95, .2), 4, -90); armarios(s.call(20, 7, .95, -.2), 4, -90)
	for i in 9: papel(s.call(randi_range(13, 16), randi_range(1, 9), randf_range(-1, 1), randf_range(-1, 1)))
	for d in [["sangue2", s.call(15, 5, 0, .2), Vector3.UP, 2.4], ["sangue1", s.call(14, 8, .4, .3), Vector3.UP, 1.8], ["sangue3", Vector3(_px[MEZ], 1.5, _cz(3)), Vector3.LEFT, 2.0], ["sangue2", s.call(19, 5, .5, 0), Vector3.UP, 1.9]]: decalque(d[0], d[1], d[2], d[3], false)
func _barreira(t: Vector3, p: Vector3) -> void:
	var b := StaticBody3D.new(); b.collision_layer = GRADIL; b.collision_mask = 0; var c := CollisionShape3D.new(); var f := BoxShape3D.new(); f.size = t; c.shape = f; b.add_child(c); b.position = p; add_child(b)
func _segundo_andar(s: Callable) -> void:
	var frio := Color(.80, .94, 1.0); var quente := Color(1, .86, .66)
	luz(s.call(24, 5, 0, 0, 2.98), Color(1, .80, .62), 2.3, .6); luz(s.call(30, 5, 0, 0, 2.98), frio, 2.2, .85)
	armarios(s.call(25, 5, 0, -.97), 5, 0); armarios(s.call(29, 5, 0, .97), 5, 180); por("metal_trash_can", s.call(26, 5, .2, .85), 0, "metal_trash_can_rust"); por("wall_clock", s.call(28, 5, 0, -1.19, 2.45), 0, "", false)
	placa("SALA 201", s.call(23, 5, 0, -1.17, 2.32), 0); placa("REITORIA", s.call(27, 5, 0, -1.17, 2.32), 0); placa("ENFERMARIA", s.call(31, 5, 0, -1.17, 2.32), 0); placa("CANTINA", s.call(23, 5, 0, 1.17, 2.32), 180); placa("ARQUIVO MORTO", s.call(27, 5, 0, 1.17, 2.32), 180); placa("SALA 206", s.call(31, 5, 0, 1.17, 2.32), 180)
	for i in 5: papel(s.call(23 + i * 2, 5, randf_range(-.8, .8), randf_range(-.6, .6)))
	# 201: sala de aula com as carteiras viradas para o fundo
	lousa(s.call(23, 2, 0, -3.57, 1.45), "PROVA FINAL\nHOJE")
	for i in 3: for k in 3: var p: Vector3 = s.call(23, 2, -2.0 + i * 2.0, -1.4 + k * 1.4); por("SchoolDesk_01", p, 180 + randf_range(-6, 6)); por("SchoolChair_01", p + Vector3(0, 0, .62), 180 + randf_range(-20, 20))
	luz(s.call(23, 2, 0, -.4, 2.98), frio, 1.8, .4)
	# Reitoria
	por("metal_office_desk", s.call(27, 2, 0, -1.6), 0); por("painted_wooden_chair_01", s.call(27, 2, 0, -2.4), 0); por("marble_bust_01", s.call(27, 2, -3.0, -3.0), 40); por("marble_bust_01", s.call(27, 2, 3.0, -3.0), -40); por("book_encyclopedia_set_01", s.call(27, 2, .5, -1.6, .80), 15, "", false); por("wooden_bookshelf_worn", s.call(27, 2, 3.25, .2), -90); por("wooden_bookshelf_worn", s.call(27, 2, -3.25, .2), 90); por("painted_wooden_cabinet", s.call(27, 2, -2.2, 3.1), 180); luz(s.call(27, 2, 0, -.6, 2.98), quente, 1.8, .25)
	_texto("DEVEDOR", s.call(27, 2, 0, -3.57, 1.7), 0, 150, Color(.45, .03, .02), .0040)
	# Enfermaria
	for i in 3: por("old_bed_frame", s.call(31, 2, -2.3 + i * 2.2, -2.2), 0)
	por("medical_box", s.call(31, 2, 3.0, .4), 30); por("vintage_crutches_01", s.call(31, 2, 3.2, 1.6), 0, "", false); por("worn_metal_rack", s.call(31, 2, 2.4, 3.2), 180); luz(s.call(31, 2, 0, -.4, 2.98), Color(.78, 1, .86), 2.0, .75)
	# Cantina, com bujões
	for i in 2: for k in 2: var p: Vector3 = s.call(23, 8, -1.6 + i * 2.8, -.4 + k * 2.0); por("metal_office_desk", p, 0); por("metal_stool_01", p + Vector3(-.4, 0, .7), 0); por("metal_stool_01", p + Vector3(.5, 0, -.7), 40)
	por("television_02", s.call(23, 8, 3.1, 3.1), -140); luz(s.call(23, 8, 0, .4, 2.98), quente, 1.9, .5); for i in 2: por_bujao(s.call(23, 8, -3.0 + i * .5, 3.1, .3))
	# Arquivo morto
	for i in 5: por("drawer_cabinet", s.call(27, 8, -2.8 + i * 1.3, 3.2), 180)
	for i in 2: por("worn_metal_rack", s.call(27, 8, -1.6 + i * 2.6, .6), 0); por("cardboard_box_01", s.call(27, 8, -1.6 + i * 2.6, .6, .47), i * 50, "", false)
	por("cardboard_box_01", s.call(27, 8, 2.9, -1.8), 20); luz(s.call(27, 8, 0, .2, 2.98), Color(1, .7, .45), 1.6, .9); for i in 6: papel(s.call(27, 8, randf_range(-2.5, 2.5), randf_range(-2.5, 2.4)))
	# 206: cadeiras em roda
	for i in 8: var a := i * TAU / 8; por("SchoolChair_01", s.call(31, 8, cos(a) * 1.7, .5 + sin(a) * 1.7), 90 - rad_to_deg(a) if i != 5 else 20.0)
	luz(s.call(31, 8, 0, .5, 2.98), Color(1, .30, .20), 2.0, .3); por("standing_chalkboard_01", s.call(31, 8, 2.9, 2.9), -140)
	for d in [["sangue2", s.call(31, 8, 0, .5), Vector3.UP, 2.6], ["sangue1", s.call(31, 2, 0, -1.0), Vector3.UP, 1.8], ["sangue3", s.call(26, 5, .3, -1.2, 1.5), Vector3.BACK, 1.6], ["sangue2", s.call(28, 5, 0, .2), Vector3.UP, 1.9]]: decalque(d[0], d[1], d[2], d[3], false)

func armarios(p: Vector3, n: int, giro: float) -> void:
	var r := Node3D.new(); r.position = p; r.rotation.y = deg_to_rad(giro); add_child(r); var azul := mat("rusty_painted_metal", Color(.42, .56, .72), .35); var escuro := StandardMaterial3D.new(); escuro.albedo_color = Color(.015, .015, .017)
	var cx := func(pai: Node3D, t: Vector3, q: Vector3, m: Material): var i := _caixa(t, q, m); remove_child(i); pai.add_child(i)
	for i in n:
		var x := (i - (n - 1) * .5) * .40
		cx.call(r, Vector3(.395, 1.86, .02), Vector3(x, .95, -.20), azul); cx.call(r, Vector3(.018, 1.86, .40), Vector3(x - .19, .95, 0), azul); cx.call(r, Vector3(.018, 1.86, .40), Vector3(x + .19, .95, 0), azul)
		cx.call(r, Vector3(.395, .02, .40), Vector3(x, 1.87, 0), azul); cx.call(r, Vector3(.395, .09, .40), Vector3(x, .045, 0), azul); cx.call(r, Vector3(.36, .012, .38), Vector3(x, 1.5, 0), azul)
		var pt := Node3D.new(); pt.position = Vector3(x - .18, .95, .205); r.add_child(pt); if randf() < .3: pt.rotation.y = -randf_range(.3, 1.9)
		cx.call(pt, Vector3(.365, 1.74, .016), Vector3(.182, .01, 0), azul); cx.call(pt, Vector3(.018, .13, .022), Vector3(.325, .02, .014), escuro)
		for k in 5: cx.call(pt, Vector3(.17, .010, .004), Vector3(.182, .60 + k * .032, .0085), escuro)
	_fundir(r)
	var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var f := BoxShape3D.new(); f.size = Vector3(n * .40, 1.9, .42); c.shape = f; c.position.y = .95; b.add_child(c); r.add_child(b)

func _fundir(r: Node3D) -> void:
	# Junta dezenas de caixas em uma malha por material: muito menos chamadas de desenho.
	var st := {}
	for i in r.find_children("*", "MeshInstance3D", true, false):
		var m: Material = i.material_override
		if not st.has(m): st[m] = SurfaceTool.new(); st[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		var x: Transform3D = i.transform if i.get_parent() == r else i.get_parent().transform * i.transform
		st[m].append_from(i.mesh, 0, x)
	for c in r.get_children(): c.free()
	for m in st: var i := MeshInstance3D.new(); i.mesh = st[m].commit(); i.material_override = m; r.add_child(i)

func _texto(t: String, p: Vector3, giro: float, tam: int, cor: Color, px := .0022) -> void:
	var l := Label3D.new(); l.text = t; l.font_size = tam; l.pixel_size = px; l.modulate = cor; l.outline_size = 0; l.shaded = true; l.position = p; l.rotation.y = deg_to_rad(giro); l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS; add_child(l)

func placa(t: String, p: Vector3, giro: float) -> void:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(.035, .06, .10); m.roughness = .5; var c := _caixa(Vector3(.78, .19, .015), p, m); c.rotation.y = deg_to_rad(giro); _texto(t, p + Vector3(0, 0, .012).rotated(Vector3.UP, deg_to_rad(giro)), giro, 48, Color(.8, .8, .74))

func lousa(p: Vector3, t: String) -> void:
	var m := mat("worn_plaster_wall", Color(.05, .13, .09), .2); _caixa(Vector3(3.6, 1.25, .03), p, m); var w := mat("rough_pine_door", Color(.5, .4, .3), .4)
	for q in [[Vector3(3.72, .06, .05), Vector3(0, .65, 0)], [Vector3(3.72, .06, .09), Vector3(0, -.65, .02)], [Vector3(.06, 1.3, .05), Vector3(-1.83, 0, 0)], [Vector3(.06, 1.3, .05), Vector3(1.83, 0, 0)]]: _caixa(q[0], p + q[1], w)
	_texto(t, p + Vector3(-.2, 0, .02), 0, 110, Color(.78, .78, .74, .9), .0030)

func papel(p: Vector3) -> void:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(.55, .52, .44); m.roughness = 1; var c := _caixa(Vector3(.21, .001, .297), p + Vector3(0, .004 + randf() * .003, 0), m); c.rotation.y = randf() * TAU

func decalque(t: String, p: Vector3, n: Vector3, tam: float, limitar := true, pai: Node3D = null) -> void:
	var d := Decal.new(); d.texture_albedo = load("res://assets/gerados/%s.png" % t); d.size = Vector3(tam, .16, tam); d.cull_mask = 1; d.normal_fade = .4; d.distance_fade_enabled = true; d.distance_fade_begin = 18
	(pai if pai else self).add_child(d); var y := n.normalized(); var x := (Vector3.UP.cross(y) if absf(y.y) < .9 else Vector3.RIGHT).normalized()
	# Na parede, o "para baixo" da textura (+Z do decalque) aponta para o chão.
	d.global_transform = Transform3D(Basis(x, y, x.cross(y)), p)
	if absf(y.y) >= .9 or t == "buraco": d.rotate_object_local(Vector3.UP, randf() * TAU)
	if limitar:
		_marcas.append(d)
		if _marcas.size() > 60:
			var v = _marcas.pop_front()
			if is_instance_valid(v): v.queue_free()

func impacto(p: Vector3, n: Vector3, c: Node) -> void:
	decalque("buraco", p, n, .13, true, c as Node3D); fumaca(p + n * .06, .9); Jogo.tocar3d("seco", p, -4, randf_range(.5, .8))

var onibus: Onibus; var amb: Environment; var balanco := Vector3.ZERO; var em_cena := false # fase 2
var _mt: StandardMaterial3D; var _ultimo_sangue := 0
func tracante(a: Vector3, b: Vector3) -> void:
	## Risco de luz da bala da metralhadora.
	var d := b - a; if d.length() < 1.5: return
	if not _mt: _mt = StandardMaterial3D.new(); _mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _mt.albedo_color = Color(3.2, 1.5, .4)
	var i := MeshInstance3D.new(); var m := BoxMesh.new(); var c := minf(d.length() * .5, 3.0); m.size = Vector3(.008, .008, c); m.material = _mt; i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i)
	var n := d.normalized(); i.look_at_from_position(a + n * c * .5, b, Vector3.UP if absf(n.y) < .95 else Vector3.RIGHT)
	var t := i.create_tween(); t.tween_property(i, "global_position", b - n * c * .5, d.length() / 160.0); t.tween_callback(i.queue_free)

func fumaca(p: Vector3, tam: float) -> void:
	var f := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * .28 * tam; var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/gerados/fumaca.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; m.roughness = 1; q.material = m; f.mesh = q
	f.amount = 7; f.lifetime = 1.3; f.one_shot = true; f.explosiveness = .95; f.direction = Vector3.UP; f.spread = 60; f.gravity = Vector3(0, .12, 0); f.initial_velocity_min = .08; f.initial_velocity_max = .4; f.damping_min = .5; f.damping_max = .9; f.scale_amount_min = .6; f.scale_amount_max = 1.6; f.angle_max = 360
	var g := Gradient.new(); g.set_color(0, Color(.6, .58, .54, .28)); g.set_color(1, Color(.6, .58, .54, 0)); f.color_ramp = g
	add_child(f); f.global_position = p; f.emitting = true; f.finished.connect(f.queue_free)

func capsula(p: Vector3, v: Vector3, cartucho := false) -> void:
	var r := RigidBody3D.new(); r.collision_layer = 0; r.collision_mask = 1; r.mass = .02; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = .006; s.height = .02; c.shape = s; r.add_child(c)
	var i := MeshInstance3D.new(); var m := CylinderMesh.new(); m.top_radius = .005; m.bottom_radius = .005; m.height = .019; m.radial_segments = 10; var k := StandardMaterial3D.new(); k.albedo_color = Color(.72, .52, .22); k.metallic = 1; k.roughness = .3; m.material = k; i.mesh = m; if cartucho: m.top_radius = .0105; m.bottom_radius = .0105; m.height = .066; k.albedo_color = Color(.55, .03, .02); k.metallic = 0.0; k.roughness = .45
	r.add_child(i)
	add_child(r); r.global_position = p; r.linear_velocity = v; r.angular_velocity = Vector3(randf(), randf(), randf()) * 30; _capsulas.append(r)
	if _capsulas.size() > 25: _capsulas.pop_front().queue_free()

# ---------- Facef ----------
const SALAS := [[2, 2], [2, 8], [6, 2], [6, 8], [10, 2], [10, 8], [23, 2], [23, 8], [27, 2], [27, 8], [31, 2], [31, 8], [3, 17], [9, 13], [15, 17], [19, 13], [26, 18], [5, 25], [9, 30], [15, 25], [19, 30], [23, 29], [28, 25], [31, 30]] # do térreo e do segundo andar
const SALAS_LAB := [[4, 41], [10, 42], [16, 40], [23, 41], [28, 42]]
var tanque: Tanque; var pistas: Pistas # o que falta descobrir antes de ele aparecer
func _longe() -> Vector3:
	# Nasce na sala mais distante de todos os jogadores.
	var m := -1.0; var r := Vector3(_cx(10), .05, _cz(8) - 2.6)
	for q in SALAS + SALAS_LAB:
		var c: int = q[0]; var z: int = q[1]; var k := _livre_perto(Vector3(_cx(c), 0, _cz(z))); if k.x < 0: continue
		var p := no_chao(Vector3(k.x * .3, 0, k.y * .3)); var d := 1e9
		for j in alvos(): d = minf(d, p.distance_to(j.global_position))
		if d > m: m = d; r = p
	return r
func _despertar() -> void:
	Jogo.tocar("susto", -4); Jogo.tocar("rugido", -8, .6); jogador.tremer(.6); hud.legenda("Vocês não estão mais sozinhos..." if Rede.ativo else "Você não está mais sozinho...", 6)
func nascer_facef(onde := Vector3.INF) -> void:
	if onibus: onibus.nascer(); return
	if pistas and pistas.cena: pistas.nasce_depois = true; return # o amigo ainda está vendo a cápsula se abrir
	if pistas: pistas.soltou()
	if not _acordou: _acordou = true; if _explorar: _despertar()
	if is_instance_valid(facef): facef.queue_free()
	if Rede.ativo and Rede.host: Rede.r_novo_facef.rpc()
	facef = load("res://scripts/criatura.gd").new(); facef.fantoche = Rede.cliente(); facef.nivel = self; facef.jogador = jogador; facef.position = onde if onde.is_finite() else _longe() if _explorar else Vector3(_cx(10), .05, _cz(8) - 2.6); add_child(facef)

func _fazer_grade() -> void:
	# Malha de 30 cm: marca como bloqueado o que tem parede ou móvel.
	_grade = AStarGrid2D.new(); _grade.region = Rect2i(0, 0, int(_px[-1] / .3) + 1, int(_pz[-1] / .3) + 1); _grade.cell_size = Vector2(.3, .3); _grade.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _grade.update()
	var f := CylinderShape3D.new(); f.radius = .30; f.height = 1.3; var q := PhysicsShapeQueryParameters3D.new(); q.shape = f; q.collision_mask = 1 | GRADIL; var e := get_world_3d().direct_space_state
	for x in _grade.region.size.x: for z in _grade.region.size.y:
		var y := altura(Vector3(x * .3, 0, z * .3)); q.transform = Transform3D(Basis(), Vector3(x * .3, y + (.85 if y == 0 or y == H or y == -FUNDO else 1.2), z * .3)); var c := _celula(x * .3, z * .3)
		_grade.set_point_solid(Vector2i(x, z), c == "#" or not e.intersect_shape(q, 1).is_empty())
	# Bolsões fechados entre móveis não contam: quem nascesse ali ficaria preso.
	var ini := _livre_perto(Vector3(_cx(1), 0, _cz(5))); var vis := {ini: true}; var fila := [ini]
	while not fila.is_empty():
		var k: Vector2i = fila.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var w: Vector2i = k + d
			if not vis.has(w) and _grade.is_in_boundsv(w) and not _grade.is_point_solid(w): vis[w] = true; fila.append(w)
	for x in _grade.region.size.x: for z in _grade.region.size.y: if not vis.has(Vector2i(x, z)): _grade.set_point_solid(Vector2i(x, z), true)

func _celula(x: float, z: float) -> String:
	return _c(_px.bsearch(x, false) - 1, _pz.bsearch(z, false) - 1)

func _livre_perto(p: Vector3) -> Vector2i:
	var c := Vector2i(roundi(p.x / .3), roundi(p.z / .3)); var m := Vector2i(-1, -1); var d := 1e9
	for x in range(-9, 10): for z in range(-9, 10):
		var k := c + Vector2i(x, z)
		if _grade.is_in_boundsv(k) and not _grade.is_point_solid(k) and Vector2(x, z).length() < d: d = Vector2(x, z).length(); m = k
	return m

func caminho(a: Vector3, b: Vector3) -> PackedVector3Array:
	if onibus: return onibus.caminho(a, b)
	var r := PackedVector3Array(); var i := _livre_perto(a); var j := _livre_perto(b)
	if i.x < 0 or j.x < 0: return r
	for p in _grade.get_point_path(i, j, true): r.append(no_chao(Vector3(p.x, 0, p.y), 0))
	return r

func ponto_aleatorio(_p: Vector3, _d: float) -> Vector3:
	# Metade das vezes ronda perto de algum jogador: com o mapa maior, sumiria de vista.
	if randf() < .5:
		var a: Vector3 = alvos().pick_random().global_position; var k := _livre_perto(a + Vector3(randf_range(-9, 9), 0, randf_range(-6, 6))); if k.x >= 0: return no_chao(Vector3(k.x * .3, 0, k.y * .3), 0)
	for i in 40:
		var k := Vector2i(randi() % _grade.region.size.x, randi() % _grade.region.size.y)
		if not _grade.is_point_solid(k): return no_chao(Vector3(k.x * .3, 0, k.y * .3), 0)
	return _p

func livre(a: Vector3, b: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 17)).is_empty()
func abrir_porta_perto(c: Node3D, com_raiva: bool) -> void:
	for p in portas:
		if not p.aberta and p.to_global(Vector3(.54, 0, 0)).distance_to(c.global_position) < 1.5: p.mover(true, c.global_position, com_raiva)
func _exit_tree() -> void:
	if Rede.nivel == self: Rede.nivel = null; Rede.sair()
func alvos() -> Array: return [jogador] + Rede.remotos.values().filter(func(r): return is_instance_valid(r))
func mais_perto(p: Vector3):
	var a = jogador; var m := 1e9
	for j in alvos(): var d: float = p.distance_to(j.global_position) + (1000.0 if j.morto else 0.0); if d < m: m = d; a = j
	return a
func por_bicho_fantoche(t: String, p: Vector3, giro: float) -> Bicho:
	var b := Bicho.new(); b.tipo = t; b.nivel = self; b.jogador = jogador; b.fantoche = true; b.position = p; b.alvo_rede = p; b.rotation.y = giro; b.giro_rede = giro; add_child(b); fantoches.append(b); _faiscas(p + Vector3.UP * .5, 40, Bicho.VIS[t][3], 5.0); return b
func barulho(p: Vector3, alc: float) -> void:
	if Rede.cliente(): Rede.r_barulho.rpc_id(1, p, alc)
	elif is_instance_valid(facef): facef.ouvir(p, alc)
func avistado(_c) -> void: Jogo.tocar("susto", -3)
func criatura_morreu(_c) -> void:
	if onibus: onibus.venceu(); return
	limpar_minis(); hud.legenda("O Facef caiu! Corram para a saída!", 5)
	await get_tree().create_timer(4.5).timeout
	if is_inside_tree() and not onibus and not em_cena and is_instance_valid(facef) and facef.estado == facef.E.MORTO: ir_onibus()
var ruina: Ruina; var destruida := false
func destruir() -> void:
	## O raio do satélite derruba o lugar inteiro; a luta continua nos escombros.
	if destruida: return
	destruida = true
	if onibus: onibus.destruir(); return
	ruina = Ruina.new(); ruina.nivel = self; add_child(ruina)
func chamar_cena(tipo: String) -> bool:
	## Especiais do Talão (satélite) e do Liro (helicóptero). O host decide, e a cutscene passa para todos ao mesmo tempo.
	if em_cena: return false
	if not is_instance_valid(facef) or facef.estado == facef.E.MORTO: hud.legenda("O Facef ainda não apareceu.", 2.5); return false
	if Rede.cliente(): Rede.r_pedir_cena.rpc_id(1, tipo)
	else: disparar_cena(tipo, 1)
	return true
var reator_item: Interagivel; var reator_pos := Vector3.INF; var reator_id := ""; var reator_usado := false; var reator_dono := 0 # um só na partida inteira: o host sorteia o lugar e decide quem pegou
func meu_id() -> int: return multiplayer.get_unique_id() if Rede.ativo else 1
func id_de(p: int) -> String: var r = Rede.remotos.get(p); return r.id if p != meu_id() and is_instance_valid(r) else Jogo.personagem
func _sortear_reator() -> Vector3:
	var salas := SALAS.duplicate(); salas.shuffle(); var r := RandomNumberGenerator.new(); r.randomize()
	for s in salas: for i in 12:
		var k := _livre_perto(Vector3(_cx(s[0]) + r.randf_range(-2.6, 2.6), 0, _cz(s[1]) + r.randf_range(-2.4, 2.4))); if k.x < 0: continue
		var p := no_chao(Vector3(k.x * .3, 0, k.y * .3), 0); if caminho(Vector3(_cx(1), 0, _cz(5)), p).size() > 1 and _pontos_metra().all(func(q): return q.distance_to(p) > 1.3): return p
	return no_chao(Vector3(_cx(6), 0, _cz(5)), 0)
func por_reator(p: Vector3) -> void:
	if is_instance_valid(reator_item) or reator_dono != 0 or onibus: return
	reator_pos = p; var v := Reator.maleta(); v.rotation.y = atan2(_cx(1) - p.x, _cz(5) - p.z); reator_item = _item("Pegar: Reator Stark", p, Vector3(.6, .55, .6), v, Color(.45, .8, 1), func(_j): chamar_reator(); return false)
	for l in reator_item.find_children("*", "OmniLight3D", true, false): l.light_energy = 3.4; l.omni_range = 6.5
	var z := AudioStreamPlayer3D.new(); z.stream = Jogo.laco("zumbido"); z.pitch_scale = 1.7; z.volume_db = -4; z.unit_size = 4; z.max_distance = 20; reator_item.add_child(z); z.play() # dá para achar de ouvido
	_salas.get_or_add(_sala_de(p), []).append(reator_item)
func _tirar_reator() -> void:
	if not is_instance_valid(reator_item): return
	for l in _salas.values(): l.erase(reator_item)
	reator_item.queue_free(); reator_item = null; Jogo.tocar("coleta", 0)
func chamar_reator() -> void: # pegou a maleta
	if Rede.cliente(): Rede.r_pegar_reator.rpc_id(1)
	else: dar_reator(1)
func dar_reator(p: int) -> void:
	## Só o host decide: o primeiro que pega fica com ele.
	if reator_dono != 0 or reator_usado: return
	estado_reator(reator_pos, p, false)
	if Rede.ativo: Rede.r_reator.rpc(reator_pos, p, false)
func estado_reator(p: Vector3, dono: int, usado: bool) -> void:
	reator_pos = p; reator_dono = dono
	if usado: _tirar_reator(); vestir(dono); return
	if dono == 0: por_reator(p); return
	_tirar_reator()
	if dono == meu_id(): hud.legenda("REATOR STARK guardado com você! Quando o Facef aparecer, %s veste a armadura e dispara." % Jogo.tecla("especial"), 6)
	else: hud.legenda("%s pegou o Reator Stark." % Elenco.L[id_de(dono)].nome, 4)
func tem_reator() -> bool: return reator_dono == meu_id() and not reator_usado
func devolver_reator(p: int) -> void:
	## Quem estava com ele saiu da partida: volta para o mapa ou, na estrada, fica com o host.
	if Rede.cliente() or reator_dono != p or reator_usado: return
	var novo := 1 if onibus else 0; estado_reator(reator_pos, novo, false)
	if Rede.ativo: Rede.r_reator.rpc(reator_pos, novo, false)
func vestir(p: int) -> void:
	## A armadura fica no corpo até o fim da partida.
	reator_dono = p; reator_usado = true; reator_id = id_de(p)
	if p == meu_id(): jogador.blindar()
	elif is_instance_valid(Rede.remotos.get(p)): Rede.remotos[p]._b.armadura()
func chamar_satelite() -> bool: return chamar_cena("satelite")
func disparar_cena(tipo: String, quem: int) -> void:
	if em_cena or (tipo == "reator" and (reator_usado or reator_dono != quem)): return
	if Rede.ativo and Rede.host: Rede.r_cena.rpc(tipo, quem)
	if not Rede.ativo or quem == multiplayer.get_unique_id(): jogador.gastou(tipo) # só conta quando a cena começa mesmo
	if tipo == "katana" and not onibus: return
	var s: Satelite = {"helicoptero": Helicoptero, "katana": Katana, "reator": Reator, "protesto": Protesto, "joia": Lua, "livro": Submundo, "colapso": Colapso}.get(tipo, Satelite).new(); s.nivel = self; if tipo in ["katana", "reator"]: s.quem = quem
	if tipo == "reator": reator_usado = true
	add_child(s)
func ir_onibus(pular := false) -> void:
	if onibus: return
	if Rede.ativo and Rede.host: Rede.r_onibus.rpc(pular)
	jogador.recarga_esp = 0 # fase nova; os usos das cutscenes não voltam
	onibus = Onibus.new(); onibus.nivel = self; onibus.pular = pular; add_child(onibus)
func atropelar(p: Vector3, raio: float, d: float, quem: Bicho, dir: Vector3) -> void:
	# Cada alvo só apanha uma vez por ataque.
	if is_instance_valid(facef) and not quem.ja.has(facef) and facef.estado != facef.E.MORTO and Vector2(facef.centro().x - p.x, facef.centro().z - p.z).length() < raio:
		quem.ja.append(facef); facef._impacto = facef.global_basis.inverse() * dir * 1.4; facef._cair(); facef.dano(d); facef.velocity = dir * 7; jogador.tremer(.7); hud.acertou(false); Jogo.tocar3d("carne", p, 6, .7); _faiscas(p + Vector3.UP, 16, Bicho.VIS[quem.tipo][3], 6.0)
	for k in minis.duplicate(): if is_instance_valid(k) and k.global_position.distance_to(p) < raio + .3: k.dano(d); hud.acertou(false)
func _espaco(dist: float, lado: float) -> Vector3:
	var o: Vector3 = jogador.global_position; var p: Vector3 = o - jogador.basis.z * dist + jogador.basis.x * lado; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP, Vector3(p.x, o.y + 1, p.z), 17 | GRADIL))
	if h: p = h.position.lerp(o, .4)
	var c := _livre_perto(p); return no_chao(Vector3(c.x * .3, 0, c.y * .3), .04) if c.x >= 0 else o
func _invocar(t: String, p: Vector3, dur: float) -> Bicho:
	var b := Bicho.new(); b.tipo = t; b.nivel = self; b.jogador = jogador; b.duracao = dur; b.position = p; b.rotation.y = jogador.rotation.y + PI; add_child(b); bichos.append(b)
	var l := OmniLight3D.new(); l.light_color = Bicho.VIS[t][3]; l.light_energy = 9; l.omni_range = 7; add_child(l); l.global_position = p + Vector3.UP; var tw := create_tween(); tw.tween_property(l, "light_energy", 0.0, 1.4); tw.tween_callback(l.queue_free); _faiscas(p + Vector3.UP * .5, 40, Bicho.VIS[t][3], 5.0); _fogo(p, .5, 14, 1.5, Color(.16, .16, .17, .6), false); return b
func invocar_bode() -> void:
	if onibus: onibus.bicho_ataca("bode", 330.0, 0); return
	_invocar("bode", _espaco(2.2, 0), 10.0); hud.legenda("O Anti-FACEF atendeu ao chamado!", 3)
func invocar_mercado() -> void:
	if onibus: onibus.bicho_ataca("touro", 380.0, -1.2); onibus.bicho_ataca("urso", 380.0, 1.2); hud.legenda("Mercado em alta e em baixa!", 3); return
	for b in bichos.duplicate(): if is_instance_valid(b): b.sumir()
	_invocar("touro", _espaco(2.0, 0), 30.0); _invocar("urso", _espaco(-2.2, 0) if jogador.global_position.distance_to(_espaco(-2.2, 0)) > 1.2 else _espaco(4.2, 0), 30.0); hud.legenda("Mercado em alta e em baixa! %s para montar" % Jogo.tecla("interagir"), 4)
func por_comida(p: Vector3) -> void:
	var id: String = Jogo.personagem; var nome: String = Elenco.L[id].comida; var eu := []; var i := Interagivel.novo("Pegar: " + nome, Vector3(.34, .34, .34), func(j):
		if j.kits >= 3: hud.legenda("Você só consegue carregar 3.", 2); return
		j.kits += 1; Jogo.tocar("coleta", 0); eu[0].visible = false; eu[0].collision_layer = 0
		await get_tree().create_timer(45).timeout
		if is_instance_valid(eu[0]): eu[0].visible = true; eu[0].collision_layer = 4)
	eu.append(i)
	i.get_child(0).position.y = .12; var r := Node3D.new(); i.add_child(r); r.add_child(Comida.modelo(id)); r.position.y = Comida.BASE.get(id, 0.0); var l := OmniLight3D.new(); l.light_color = Color(1, .85, .55); l.light_energy = .55; l.omni_range = 1.1; l.position.y = .4; i.add_child(l); var pai := Node3D.new(); pai.position = p; i.position = Vector3.ZERO; pai.add_child(i); add_child(pai)
func limpar_minis() -> void: for k in minis.duplicate(): if is_instance_valid(k): k.dano(999)
func avisar_laser() -> void: _aviso("laser", "LASER! Corra para o lado ou se esconda!")
func subiu() -> void: _aviso("subiu", "O Facef está no teto. Olhe para cima!")
func _aviso(k: String, t: String) -> void: if not _avisos.has(k): _avisos[k] = true; hud.legenda(t, 3.5)
func jogar_boleto(p: Vector3, alvo: Vector3, uid := 0) -> void:
	var b := Boleto.new(); b.nivel = self; b.fantoche = Rede.cliente()
	if Rede.ativo: b.uid = uid if uid else Rede.novo_uid(); Rede.boletos[b.uid] = b; if Rede.host: Rede.r_boleto.rpc(b.uid, p, alvo)
	add_child(b); b.global_position = p; b.lancar(alvo); Jogo.tocar3d("arremesso", p, 4, 1.3); Jogo.tocar3d("papel", p, 8, randf_range(.9, 1.1), 40); _aviso("boleto", "Boletos vencidos! Atire antes que virem demônios.")
func nascer_mini(p: Vector3) -> void:
	if onibus: onibus.nascer_mini(p); return
	if minis.size() >= 4: return
	var c := _livre_perto(p); if c.x < 0: return
	por_mini(no_chao(Vector3(c.x * .3, 0, c.y * .3), .04), Rede.novo_uid())
func por_mini(p: Vector3, uid: int) -> Mini:
	var k := Mini.new(); k.nivel = self; k.jogador = jogador; k.uid = uid; k.fantoche = Rede.cliente(); k.alvo_rede = p; k.position = p; add_child(k); minis.append(k); return k
func renascer() -> void:
	if onibus: jogador.renascer(onibus.lugar()); return
	for b in bichos.duplicate(): if is_instance_valid(b): b.sumir()
	jogador.renascer(Vector3(_cx(1), .05, _cz(5)))
	if not Rede.ativo and is_instance_valid(facef) and facef.estado != facef.E.MORTO: limpar_minis(); facef.afastar(_longe()) # continua com a vida que tinha

func _sala_de(p: Vector3) -> int:
	if _pz.size() > CORR and p.z > _pz[LAB] + F * .5:
		if p.z < _pz[CORR]: return 23
		if p.z < _pz[CORR + 1] + F * .5: return 24
		return 25 if p.x < _px[8] + F * .5 else (26 if p.x < _px[12] + F * .5 else (27 if p.x < _px[21] + F * .5 else (28 if p.x < _px[25] + F * .5 else 29)))
	if _pz.size() > 12 and p.z > _pz[10] + F * .5:
		var a: int = 0 if p.x < _px[12] + F * .5 else (1 if p.x < _px[21] + F * .5 else 2)
		if p.z < _pz[20] + F * .5: return 15 + a
		if p.z < _pz[22] + F * .5: return 18
		return 19 + a + int(p.x > _px[25] + F * .5)
	# 0-5: salas de cima (3-5 no segundo andar), 6-11: salas de baixo, 12: corredor térreo, 13: hall, 14: corredor do segundo andar
	if p.x > _px[12] + F * .5 and p.x < _px[ALA2] + F * .5: return 13
	var dois: bool = p.x > _px[ALA2]
	if p.z >= _pz[4] and p.z <= _pz[7]: return 14 if dois else 12
	var b := ALA2 if dois else 0
	return (0 if p.z < _pz[4] else 6) + (3 if dois else 0) + (0 if p.x < _px[b + 4] + F * .5 else (1 if p.x < _px[b + 8] + F * .5 else 2))
func _separar_salas(de: int) -> void:
	for i in range(de, get_child_count()):
		var n := get_child(i)
		if n is Node3D and not n is Bujao: _salas.get_or_add(_sala_de(n.position), []).append(n)
	for v in _salas.values(): for n in v: for g in n.find_children("*", "GeometryInstance3D", true, false) + ([n] if n is GeometryInstance3D else []):
		var t: Vector3 = g.get_aabb().size
		if maxf(t.x, maxf(t.y, t.z)) < .25: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visibility_range_end = 9
var _pss := []
func _passagens() -> Array:
	if _pss.is_empty(): _pss = PASSA.duplicate(); for k in 12: _pss.append([k, 14 if k % 6 > 2 else 12, k])
	return _pss
func _portais() -> void:
	if destruida: return # sem paredes inteiras, tudo fica à vista
	# Só desenha as salas que dá para ver: a atual e as que têm porta aberta.
	var vista: Camera3D = get_viewport().get_camera_3d() if em_cena else jogador.camera; var eu := _sala_de((vista if vista else jogador.camera).global_position);
	var alc := {eu: 0}; var fila := [eu] # até três passagens abertas de distância
	while not fila.is_empty():
		var a: int = fila.pop_front(); if alc[a] >= 3: continue
		for q in _passagens():
			var b: int = q[1] if q[0] == a else (q[0] if q[1] == a else -1)
			if b >= 0 and not alc.has(b) and (q[2] < 0 or portas[q[2]].corpo.rotation.y != 0): alc[b] = alc[a] + 1; fila.append(b)
	for k in _salas:
		var v: bool = alc.has(k)
		for n in _salas[k]: if is_instance_valid(n) and n.visible != v: n.visible = v
		_vis[k] = v
	for n in bujoes + minis + bichos + fantoches + [facef]: if is_instance_valid(n) and not n.has_meta("lugar"): n.visible = _vis.get(_sala_de(n.global_position), true)

func _clima(dt: float) -> void:
	if onibus: onibus.clima(dt); return
	_tsala -= dt
	if _tsala < 0: _tsala = .05; _portais()
	if not is_instance_valid(facef): return
	var d: float = facef.global_position.distance_to(jogador.global_position); var caca: bool = facef.estado in [facef.E.CACAR, facef.E.ATACAR, facef.E.FERIDO, facef.E.JOGAR, facef.E.LASER]
	medo = lerpf(medo, clampf(1.0 - d / 12.0, 0, 1) if facef.estado != facef.E.MORTO else 0.0, 1 - exp(-dt * 3)); hud.chefe(facef.vida / facef.VIDA, caca and not em_cena)
	_perigo.volume_db = lerpf(_perigo.volume_db, -5.0 if caca else -60.0, 1 - exp(-dt * (3.0 if caca else .8)))
	_prox_som -= dt
	if _prox_som < 0: _prox_som = randf_range(9, 20); var a := randf() * TAU; Jogo.tocar3d(["distante1", "distante2", "distante3", "porta", "gemido2"].pick_random(), jogador.global_position + Vector3(cos(a) * 9, 1, sin(a) * 9), 0, randf_range(.6, .9), 40)

# ---------- especiais ----------
func por_bujao(p: Vector3, uid := 0) -> Bujao:
	var b := Bujao.new(); b.uid = uid if uid else (Rede.novo_uid() if pronto else bujoes.size() + 1); b.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC; b.freeze = Rede.cliente(); b.nivel = self; b.position = p; add_child(b); bujoes.append(b)
	return b
func lancar_granada(p: Vector3, v: Vector3, copia := false) -> void:
	if Rede.ativo and not copia: Rede.r_granada.rpc(p, v)
	var g := Granada.new(); g.nivel = self; g.copia = copia; g.position = p; add_child(g); g.linear_velocity = v; g.angular_velocity = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
var metra_item: Interagivel; var katana_item: Interagivel
func _pontos_metra() -> Array: # quase sempre no segundo andar
	return [[23, 8, 1.2, 2.9], [27, 2, 2.0, 2.8], [31, 2, -2.9, 1.2], [27, 8, -.3, -2.0], [31, 8, -2.8, 2.6], [20, 9, -.7, -.6], [6, 8, 1.2, -2.0], [1, 19, 0, -.4], [18, 11, .5, .6], [32, 19, 0, -.5], [11, 31, -.4, -.3], [20, 31, 0, -.6], [27, 31, 0, .2]].map(func(q): return no_chao(Vector3(_cx(q[0]) + q[2], 0, _cz(q[1]) + q[3]), 0))
func _item(t: String, p: Vector3, forma: Vector3, visual: Node3D, cor: Color, f: Callable) -> Interagivel:
	## Item de chão: some quando a ação devolve verdadeiro. Sai também da lista da sala, que o acenderia de novo. Cada jogador vê e pega os seus.
	var eu := []; var i := Interagivel.novo(t, forma, func(j): if f.call(j): eu[0].visible = false; eu[0].collision_layer = 0; Jogo.tocar("coleta", 0); for l in _salas.values(): l.erase(eu[0])); eu.append(i)
	i.get_child(0).position.y = forma.y * .5; i.add_child(visual); var l := OmniLight3D.new(); l.light_color = cor; l.light_energy = .8; l.omni_range = 1.6; l.position.y = .55; i.add_child(l); i.position = p; add_child(i); return i
func _espalhar_armas() -> void:
	var m := Metralhadora.new(); m.position = Vector3(0, .20, -.35); var no := Node3D.new(); no.add_child(m); no.rotation.y = randf() * TAU
	var pts := _pontos_metra(); pts.shuffle(); var ke := Espada.modelo(); ke.rotation = Vector3(0, 0, PI / 2 - .10); ke.position = Vector3(.35, .10, 0); var kn := Node3D.new(); kn.add_child(ke); kn.rotation.y = randf() * TAU
	katana_item = _item("Pegar: Katana", pts[1], Vector3(1.0, .5, 1.0), kn, Color(.65, .80, 1), func(j): j.pegar_katana(); return true); var kl: OmniLight3D = katana_item.get_child(katana_item.get_child_count() - 1); kl.light_energy = 1.8; kl.omni_range = 3.2
	metra_item = _item("Pegar: Metralhadora", pts[0], Vector3(.9, .5, .9), no, Color(1, .7, .3), func(j): j.pegar_metralhadora(); return true)
	for p in [Vector3(_cx(2) - 3.0, 0, _cz(2) + 2.9), Vector3(_cx(10) + 3.0, 0, _cz(2) + 2.8), Vector3(_cx(6) - .3, 0, _cz(8) + 1.4), Vector3(_cx(10) - 3.1, 0, _cz(8) - 2.6), no_chao(Vector3(_cx(18), 0, _cz(9)), 0), no_chao(Vector3(_cx(27) - 2.6, 0, _cz(2) + 1.8), 0), no_chao(Vector3(_cx(31) - 2.8, 0, _cz(8) - 2.4), 0), Vector3(_cx(11), 0, _cz(12)), Vector3(_cx(13), 0, _cz(19)), Vector3(_cx(30), 0, _cz(14)), Vector3(_cx(6), 0, _cz(21) + .8), Vector3(_cx(28), 0, _cz(21) - .8), Vector3(_cx(2), 0, _cz(30)), Vector3(_cx(17), 0, _cz(24)), Vector3(_cx(22), 0, _cz(31)), Vector3(_cx(32), 0, _cz(24))]:
		var g := Node3D.new()
		for k in 2: var x := Granada.modelo(); x.position = Vector3(-.05 + k * .10, .032, k * .03); x.rotation = Vector3(PI / 2, k * 1.3, 0); g.add_child(x)
		_item("Pegar: 2 granadas", p, Vector3(.4, .3, .4), g, Color(.7, 1, .6), func(j):
			if j.granadas >= 6: hud.legenda("Você só consegue carregar 6.", 2); return false
			j.granadas = mini(6, j.granadas + 2); return true)

const MUNICAO_VOLTA := 60.0 # segundos até a mesma caixa servir de novo
func _espalhar_municao() -> void:
	## Caixas fixas: enchem as duas armas e voltam a servir depois de um tempo. Cada jogador tem a sua contagem.
	for q in [[1, 5, -.7, -.8], [6, 2, -2.9, 2.9], [10, 8, 2.9, -2.9], [14, 5, 0, 3.4], [19, 8, .3, 2.6], [25, 5, .9, .85], [31, 2, .6, 3.0], [27, 8, 2.8, 2.4], [5, 19, 0, .6], [13, 15, -.2, 0], [23, 19, -.6, .4], [15, 21, 0, -.8], [30, 21, 0, .8], [11, 28, .4, 0], [17, 28, .4, .8], [24, 28, .4, .6], [32, 28, .5, .4], [31, 37, 0, .6], [12, 37, 0, .7], [20, 41, .3, 0]].filter(func(q): return q[1] < _pz.size() - 1):
		var v := Node3D.new(); var c: Node3D = load("res://assets/modelos/ammo_box/ammo_box.gltf").instantiate(); c.scale = Vector3.ONE * 1.9; v.add_child(c); v.rotation.y = randf() * TAU; var volta := [0]
		var i := _item("Pegar munição", no_chao(Vector3(_cx(q[0]) + q[2], 0, _cz(q[1]) + q[3]), 0), Vector3(.6, .5, .6), v, Color(1, .85, .35), func(j):
			var falta: float = (volta[0] - Time.get_ticks_msec()) / 1000.0
			if falta > 0: hud.legenda("Caixa vazia. Mais munição em %d s." % ceili(falta), 1.5); return false
			if not j.encher_municao(): hud.legenda("Sua munição já está cheia.", 1.5); return false
			volta[0] = Time.get_ticks_msec() + int(MUNICAO_VOLTA * 1000); Jogo.tocar("coleta", 0); hud.legenda("Munição cheia.", 2); return false)
		i.add_to_group("municao"); var l: OmniLight3D = i.get_child(i.get_child_count() - 1); l.omni_range = 2.6; l.light_energy = 1.4

func explosao(p: Vector3, raio: float, forca: float, azul := false, copia := false, fere := true) -> void:
	if Rede.ativo and not copia: Rede.r_explosao.rpc(p, raio, azul)
	Jogo.tocar3d("explosao", p, 12, randf_range(.88, 1.05), 90); barulho(p, 50)
	var l := OmniLight3D.new(); l.light_color = Color(.4, .7, 1) if azul else Color(1, .55, .2); l.omni_range = raio * 2.4; l.light_energy = 30; l.shadow_enabled = Jogo.op.qualidade > 0; add_child(l); l.global_position = p + Vector3.UP * .5
	var t := create_tween(); t.tween_property(l, "light_energy", 0.0, .75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO); t.tween_callback(l.queue_free)
	Ruina.bola(self, p, raio * .42, 1.2, Vector3(.16, .55, 3.2) if azul else Vector3.ONE); Ruina.poeira(self, p, 6, raio * .5); _faiscas(p, 40, Color(.5, .8, 1) if azul else Color(1, .55, .2))
	decalque("buraco", no_chao(p, .02), Vector3.UP, raio * .6)
	var dj: float = p.distance_to(jogador.global_position + Vector3.UP); jogador.tremer(clampf(1.5 - dj / 11.0, 0, 1.3))
	if fere and dj < raio * .6 and not azul and livre(p + Vector3.UP * .3, jogador.camera.global_position): jogador.ferir(75.0 * (1.0 - dj / (raio * .6)) + 8, p)
	if copia: return # quem causou a explosão já fere o Facef e o resto
	if is_instance_valid(facef):
		var df: float = facef.dist_de(p)
		if df < raio and livre(p + Vector3.UP * .3, facef.centro()): facef._impacto = facef.global_basis.inverse() * (facef.global_position - p).normalized(); facef.dano(forca * (1.0 - .6 * df / raio))
	for k in minis.duplicate(): if is_instance_valid(k) and k.global_position.distance_to(p) < raio: k.dano(forca)
	for b in bujoes.duplicate(): if is_instance_valid(b) and b.global_position.distance_to(p) < raio * .7 and b.global_position.distance_to(p) > .05: b.explodir(randf_range(.12, .3))
	for d in portas: if not d.aberta and d.global_position.distance_to(p) < raio * .6: d.mover(true, p, true)

func _fogo(p: Vector3, tam: float, n: int, vida: float, cor: Color, soma: bool) -> void:
	var f := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * tam; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/gerados/fumaca.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true
	if soma: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m; f.mesh = q; f.amount = n; f.lifetime = vida; f.one_shot = true; f.explosiveness = .96; f.direction = Vector3.UP; f.spread = 180; f.gravity = Vector3(0, .9, 0); f.initial_velocity_min = tam * 1.2; f.initial_velocity_max = tam * 5; f.damping_min = tam * 3; f.damping_max = tam * 6; f.scale_amount_min = .7; f.scale_amount_max = 1.7; f.angle_max = 360; f.angular_velocity_max = 40
	var g := Gradient.new(); g.set_color(0, cor); g.set_color(1, Color(cor.r * .25, cor.g * .08, cor.b * .05, 0) if soma else Color(cor, 0)); f.color_ramp = g; add_child(f); f.global_position = p + Vector3.UP * .25; f.emitting = true; f.finished.connect(f.queue_free)

func _faiscas(p: Vector3, n: int, cor: Color, v := 9.0) -> void:
	var f := CPUParticles3D.new(); var b := BoxMesh.new(); b.size = Vector3(.012, .012, .05); var m := StandardMaterial3D.new(); m.albedo_color = cor * 4; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.material = m; f.mesh = b; f.amount = n; f.lifetime = 1.1; f.one_shot = true; f.explosiveness = 1; f.direction = Vector3.UP; f.spread = 110; f.initial_velocity_min = v * .3; f.initial_velocity_max = v; f.scale_amount_min = .4; f.scale_amount_max = 1.2; add_child(f); f.global_position = p; f.emitting = true; f.finished.connect(f.queue_free)

func sangrar(p: Vector3, dir: Vector3) -> void:
	if Time.get_ticks_msec() - _ultimo_sangue < 110: return # rajada: não enche a tela de partículas
	_ultimo_sangue = Time.get_ticks_msec()
	_fogo(p - Vector3.UP * .25, .16, 6, .5, Color(.22, .02, .012, .9), false); _faiscas(p, 7, Color(1, .3, .05), 3.0)
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + dir * 3 + Vector3.DOWN * .8, 1))
	if r: decalque("sangue%d" % randi_range(1, 2), r.position, r.normal, randf_range(.4, .9))

func raio_joia(mao: Node3D, cam: Node3D, dono = jogador, copia := false) -> void:
	if Rede.ativo and not copia: Rede.r_acao.rpc("raio")
	## Raio do Positanga: acompanha a câmera por 0,7 s, ferindo e explodindo tudo na frente.
	var r := Node3D.new(); add_child(r); var cil := []
	for k in [[.075, Color(6, 9, 14, 1)], [.17, Color(.5, 1.6, 5, .55)], [.32, Color(.12, .45, 1.6, .28)]]:
		var i := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = k[0] * 1.5; c.bottom_radius = .012; c.height = 1; c.cap_top = false; c.cap_bottom = false; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = k[1]; m.cull_mode = BaseMaterial3D.CULL_DISABLED; c.material = m; i.mesh = c; i.rotation.x = -PI / 2; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.add_child(i); cil.append(i)
	var luzf := OmniLight3D.new(); luzf.light_color = Color(.4, .7, 1); luzf.omni_range = 8; luzf.light_energy = 14; add_child(luzf)
	var t := 0.0; var prox := 0.0; var fim := Vector3.ZERO
	while t < .7 and is_inside_tree() and is_instance_valid(dono) and not dono.morto:
		var dt := get_process_delta_time(); t += dt; prox -= dt
		var o := cam.global_position; var d := -cam.global_basis.z; var q := PhysicsRayQueryParameters3D.create(o, o + d * 40, 17); var h := get_world_3d().direct_space_state.intersect_ray(q); fim = h.position if h else o + d * 40
		var ini := mao.to_global(Vector3(0, .09, -.06)); var L := ini.distance_to(fim); r.global_position = ini
		if L > .1: r.look_at(fim, Vector3.UP if absf(d.y) < .98 else Vector3.RIGHT)
		for i in cil: i.position.z = -L / 2; var g := randf_range(.85, 1.2) * (1 - pow(t / .7, 6)); i.scale = Vector3(g, L, g)
		luzf.global_position = fim - d * .5
		if prox <= 0:
			prox = .1; _faiscas(fim, 10, Color(.5, .8, 1))
			if copia: await get_tree().process_frame; continue
			if h and h.collider is Interagivel and h.collider.get_parent() is Porta: h.collider.get_parent().mover(true, o, true)
			if is_instance_valid(facef):
				if facef.na_linha(o, d, L): facef._impacto = facef.global_basis.inverse() * d; facef.dano(62.0)
			for k in minis.duplicate(): if is_instance_valid(k): var v: Vector3 = k.global_position + Vector3.UP * .4 - o; var ao := v.dot(d); if ao > 0 and ao < L + .5 and (v - d * ao).length() < .8: k.dano(80)
			for b in bujoes.duplicate(): if is_instance_valid(b): var v: Vector3 = b.global_position - o; var ao := v.dot(d); if ao > 0 and ao < L + .5 and (v - d * ao).length() < .7: b.explodir()
		await get_tree().process_frame
	r.queue_free(); luzf.queue_free()
	if is_inside_tree() and not copia and not jogador.morto: explosao(fim + (cam.global_position - fim).normalized() * .4, 4.5, 260, true)
