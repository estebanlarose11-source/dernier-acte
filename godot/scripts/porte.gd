class_name Porte extends Node3D
## Une vraie porte d'intérieur : elle s'ouvre quand quelqu'un s'approche (joueur, ami, habitant), puis se referme derrière lui.
## Posée par `Porte.poser(piece, milieu du seuil, sens, …)`. Elle ne bloque jamais le passage ; fermée, elle cache la vue (couche 64).
const OUVERT := 1.62         # radians
const PORTEE := 1.75         # distance où l'on pousse la porte
const RAIDE := 34.0          # ressort
const FREIN := 9.5
var a := 0.0                 # angle
var va := 0.0
var but := 0.0
var signe := 1.0
var larg := 0.95
var _t := 0.0
var _garde := 0.0            # reste ouverte encore un instant
var gond := Node3D.new()
var vue := StaticBody3D.new()
static var _mes := {}
static var _mat := {}

static func _bois(c: Color, t: String) -> StandardMaterial3D:   # la matière tourne avec la porte
	var k := t + c.to_html(); if not _mat.has(k): var m: StandardMaterial3D = Piece.mat(t, c, 0.7, 0.42 if t == "" else 0.55).duplicate(); m.uv1_world_triplanar = false; _mat[k] = m
	return _mat[k]
static func _metal() -> StandardMaterial3D: return _bois(Color(0.72, 0.70, 0.66), "")
## le battant : cadre, panneaux creusés, moulures, poignée et serrure des deux côtés
static func _battant(w: float, h: float, c: Color, t: String, lisse: bool) -> Mesh:
	var k := "%.2f %.2f %s %s %s" % [w, h, c.to_html(), t, lisse]; if _mes.has(k): return _mes[k]
	var S := SurfaceTool.new(); S.begin(Mesh.PRIMITIVE_TRIANGLES); var F := SurfaceTool.new(); F.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := func(s: SurfaceTool, x: float, y: float, z: float, l: float, q: float, e: float): s.append_from(Piece.bloc(Vector3(l, q, e)), 0, Transform3D(Basis.IDENTITY, Vector3(x, y, z)))
	if lisse: p.call(S, w / 2, h / 2, 0.0, w, h, 0.042)
	else:
		var m := 0.11; var mi := h * 0.44
		p.call(S, m / 2, h / 2, 0.0, m, h, 0.044); p.call(S, w - m / 2, h / 2, 0.0, m, h, 0.044)
		for y in [[0.10, 0.20], [mi, 0.15], [h - 0.07, 0.14]]: p.call(S, w / 2, y[0], 0.0, w - m * 2, y[1], 0.044)
		p.call(S, w / 2, h / 2, 0.0, w - m * 2, h - 0.1, 0.012)
		for z in [[0.20, mi - 0.075], [mi + 0.075, h - 0.14]]:   # les deux panneaux et leur moulure
			var c0: float = (z[0] + z[1]) / 2; var hh: float = z[1] - z[0]; p.call(S, w / 2, c0, 0.0, w - m * 2 - 0.10, hh - 0.10, 0.026)
			for s in [-1.0, 1.0]: p.call(S, w / 2 + s * (w / 2 - m - 0.008), c0, 0.0, 0.016, hh, 0.036); p.call(S, w / 2, c0 + s * (hh / 2 - 0.008), 0.0, w - m * 2, 0.016, 0.036)
	for s in [-1.0, 1.0]:
		p.call(F, w - 0.065, 1.02, s * 0.025, 0.042, 0.20, 0.008); F.append_from(Piece.rond(0.009, 0.009, 0.05), 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(w - 0.065, 1.05, s * 0.05)))
		F.append_from(Piece.rond(0.010, 0.010, 0.125), 0, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(w - 0.12, 1.05, s * 0.072))); p.call(F, w - 0.065, 0.965, s * 0.031, 0.008, 0.018, 0.004)
	for y in [0.22, h * 0.5, h - 0.22]: F.append_from(Piece.rond(0.009, 0.009, 0.09), 0, Transform3D(Basis.IDENTITY, Vector3(0.0, y, 0.026)))
	var r := S.commit(); F.commit(r); r.surface_set_material(0, _bois(c, t)); r.surface_set_material(1, _metal()); _mes[k] = r; return r
## p : milieu du seuil ; r : la porte s'ouvre vers +z tourné de r ; droite : de quel côté sont les gonds
static func poser(P: Node3D, p: Vector3, r: float, w := 0.95, h := 2.1, c := Color(0.72, 0.6, 0.5), t := "bois", droite := false, lisse := false) -> Porte:
	var d := Porte.new(); d.larg = w - 0.03; d.signe = 1.0 if droite else -1.0; d.transform = Transform3D(Basis(Vector3.UP, r), p); P.add_child(d)
	d.gond.position = Vector3((0.5 if droite else -0.5) * d.larg, 0.008, 0); d.add_child(d.gond); var m := MeshInstance3D.new(); m.mesh = _battant(d.larg, h - 0.02, c, t, lisse); if droite: m.rotation.y = PI
	d.gond.add_child(m); d.vue.collision_layer = 64; d.vue.collision_mask = 0; var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(d.larg, h, 0.05); s.shape = x; s.position = Vector3(-d.signe * d.larg / 2, h / 2, 0); d.vue.add_child(s); d.gond.add_child(d.vue)
	return d
func _ready() -> void: add_to_group("portes"); _t = randf() * 0.12; set_physics_process(false)
func pousser(duree := 1.1) -> void: _garde = maxf(_garde, duree)
func _process(dt: float) -> void:
	_t -= dt; _garde -= dt
	if _t <= 0.0:
		_t = 0.12; var c := get_viewport().get_camera_3d(); if c == null or c.global_position.distance_squared_to(global_position) > 900.0: _t = 0.5; return
		for n in get_tree().get_nodes_in_group("marcheurs"):
			if not is_instance_valid(n) or not n.is_visible_in_tree() and not n is CharacterBody3D: continue
			var q := to_local(n.global_position); if absf(q.y) < 1.6 and absf(q.z) < PORTEE and absf(q.x) < larg * 0.5 + 0.45 and q.length() < PORTEE: pousser(); break
	var b := OUVERT if _garde > 0.0 else 0.0
	if b != but: but = b; if b > 0.0 or a > 0.4: get_tree().call_group("sons", "jouer", "battant" if b > 0.0 else "ferme", global_position + Vector3.UP)
	if a == but and va == 0.0: return
	var pas := minf(dt, 0.033); var k := RAIDE if but > 0.0 else RAIDE * 0.32; va += ((but - a) * k - va * (FREIN if but > 0.0 else FREIN * 0.62)) * pas; a += va * pas
	if a < 0.0: a = 0.0; va = maxf(0.0, -va * 0.08)
	if absf(a - but) < 0.002 and absf(va) < 0.01: a = but; va = 0.0
	gond.rotation.y = a * signe
