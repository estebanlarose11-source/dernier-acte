class_name Golf extends Node3D
## Le golf de Montrevel, au nord de la ville : neuf trous, trois étangs, le clubhouse et son parking, vus de dehors.
## Le terrain et la carte des sols sortent de tools/art/golf.py. L'intérieur du clubhouse est dans clubhouse.gd, ce qu'on y fait (jouer, voler) dans green.gd.
const NOM := "Golf de Montrevel"
const ROUGH := 0
const ALLEE := 1
const GREEN := 2
const SABLE := 3
const GOUDRON := 4
const DEPART := 5
const EAU := 6
const TROU := 0.11             # un peu plus large qu'en vrai (5,4 cm de rayon) : on joue au clavier
## les voitures des membres : [modèle, place]. Une voiture volée est remplacée au bout de trois jours.
const VOITURES := ["911", "aventador", "classeg", "720s", "gtr", "mustang", "a110", "evoque", "r34", "e30"]
static var D := {}
static var S := PackedByteArray()
static var _w := 0
static var _h := 0
static var fen: StandardMaterial3D
var d: Dehors
var v: Ville
var drapeaux: Array = []

static func charger() -> void:
	if D: return
	D = JSON.parse_string(FileAccess.get_file_as_string("res://data/golf.json")); S = FileAccess.get_file_as_bytes("res://data/golf_sols.bin"); _w = int(D.w); _h = int(S.size() / _w)
static func dans(x: float, z: float) -> bool: charger(); return x > D.x and z > D.z and x < D.x + D.lx and z < D.z + D.lz
## sur quoi on marche ou on roule, au mètre près
static func sorte(x: float, z: float) -> int:
	if not dans(x, z): return ROUGH
	return S[clampi(int(z - D.z), 0, _h - 1) * _w + clampi(int(x - D.x), 0, _w - 1)]
static func eau(x: float, z: float) -> bool: return x > -648.0 and x < 608.0 and z < -632.0 and z > -1088.0 and sorte(x, z) == EAU
static func niveau(x: float, z: float) -> float:   # la surface de l'étang le plus proche
	var r := 0.0; var m := 1e9
	for l in D.lacs: var e := Vector2(x - l.c[0], z - l.c[1]).length(); if e < m: m = e; r = l.y
	return r
static func n_trous() -> int: charger(); return D.trous.size()
static func trou(i: int) -> Vector3: var g: Array = D.trous[i].g; return Vector3(g[0], Dehors.terrain(g[0], g[1]), g[1])
static func depart(i: int) -> Vector3: var g: Array = D.trous[i].l[0]; return Vector3(g[0], Dehors.terrain(g[0], g[1]), g[1])
static func par(i: int) -> int: return int(D.trous[i].par)
static func pente(x: float, z: float) -> Vector2: return Vector2(Dehors.terrain(x + 1.0, z) - Dehors.terrain(x - 1.0, z), Dehors.terrain(x, z + 1.0) - Dehors.terrain(x, z - 1.0)) / 2.0
static func centre() -> Vector3: charger(); return Vector3(D.club[0], D.club[1], D.club[2])
static func porte() -> Vector3: return centre() + Vector3(0, 0.05, -15.2)
static func nuit(x: float) -> void: if fen: fen.emission_energy_multiplier = 0.02 + 1.3 * smoothstep(0.25, 0.8, x)

func _init(x: Dehors) -> void: d = x; v = x.v; name = "Golf"; charger()
func _ready() -> void:
	fen = StandardMaterial3D.new(); fen.albedo_color = Color(0.10, 0.12, 0.15); fen.roughness = 0.1; fen.emission_enabled = true; fen.emission = Color(1.0, 0.82, 0.56); nuit(0.0)
	_etangs(); _trous(); _clubhouse(); _parking(); _entree()
	v.services.append(_fiche()); v.lieux["golf"] = v.services[-1]
static func _fiche() -> Dictionary: return {"id": 900301, "m": "golf", "p": centre() + Vector3(0, 0, -11), "r": PI, "t": Vector3(64, 9, 22), "genre": "golf", "nom": "GOLF DE MONTREVEL", "porte": porte(), "dir": Vector3(0, 0, -1), "lieu": "golf", "riche": 2}
static func _m(c: Color, r := 0.6, m := 0.0) -> StandardMaterial3D: return Piece.mat("", c, 1, r, m)

# ───── le parcours
func _etangs() -> void:
	var me := ShaderMaterial.new(); me.shader = load("res://shaders/ville_eau.gdshader")
	for l in D.lacs:
		var e := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(l.r[0] * 2 + 26, l.r[1] * 2 + 26); e.mesh = p; e.material_override = me; e.position = Vector3(l.c[0], l.y, l.c[1]); e.rotation.y = -l.a; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.visibility_range_end = 1400.0; add_child(e)
func _trous() -> void:
	var bl := _m(Color(0.93, 0.93, 0.92), 0.4); var bo := Piece.mat("bois", Color(0.46, 0.32, 0.22), 0.8, 0.7); var ro := _m(Color(0.78, 0.07, 0.07), 0.7); ro.cull_mode = BaseMaterial3D.CULL_DISABLED; var no := _m(Color(0.01, 0.01, 0.01), 1.0); var ve := _m(Color(0.04, 0.16, 0.09), 0.5)
	for i in n_trous():
		var h: Dictionary = D.trous[i]; var t := trou(i); var n := Node3D.new(); add_child(n); n.position = t; drapeaux.append(n)   # le drapeau
		var L := Places.Lot.new(); L.cyl(Vector3(0, 1.1, 0), 0.012, 2.2, bl); L.cyl(Vector3(0, 0.55, 0), 0.0125, 0.3, ro); L.plaque([Vector3(0.01, 2.18, 0), Vector3(0.62, 2.0, 0.05), Vector3(0.01, 1.76, 0)], ro); Places.pose(v, L.mesh(), Vector3.ZERO, 0, 420.0).reparent(n, false)
		var c := Places.Lot.new(); c.cyl(Vector3(0, 0.006, 0), TROU, 0.012, no, Basis.IDENTITY, -1, 24); c.cyl(Vector3(0, 0.004, 0), TROU + 0.012, 0.010, bl, Basis.IDENTITY, -1, 24); var nn := Dehors.terrain(t.x, t.z); Places.pose(v, c.mesh(), Vector3(t.x, nn + 0.004, t.z), 0, 60.0, false).basis = _couche(t.x, t.z)
		var q := depart(i); var B := Basis(Vector3.UP, h.dep); var k := Places.Lot.new()   # le départ : les boules, le panneau, le banc
		for s in [-1.0, 1.0]: k.cyl(Vector3(s * 2.6, 0.08, 0.4), 0.08, 0.16, ro if s < 0 else bl)
		k.b(Vector3(5.0, 0.75, -1.0), Vector3(0.10, 1.5, 0.10), bo); k.b(Vector3(5.0, 1.45, -1.0), Vector3(1.25, 0.80, 0.06), ve); k.b(Vector3(5.0, 1.45, -1.0), Vector3(1.33, 0.88, 0.04), bo)
		for y in [0.45, 0.62]: k.b(Vector3(-5.2, y, -1.5 - (y - 0.45) * 1.2), Vector3(1.7, 0.05, 0.36) if y < 0.5 else Vector3(1.7, 0.30, 0.05), bo)
		for s in [-0.7, 0.7]: k.b(Vector3(-5.2 + s, 0.22, -1.5), Vector3(0.07, 0.44, 0.34), bo)
		Places.pose(v, k.mesh(), q, h.dep, 260.0); v.mur(q + B * Vector3(5.0, 1, -1.0), Vector3(1.3, 2, 0.2), h.dep); v.mur(q + B * Vector3(-5.2, 0.4, -1.5), Vector3(1.7, 0.8, 0.5), h.dep)
		for z in [[Vector3(5.0, 1.62, -1.04), "TROU %d" % (i + 1), 0.24], [Vector3(5.0, 1.29, -1.04), "%d m   Par %d" % [int(h.m), par(i)], 0.17]]:
			var l := Label3D.new(); l.text = z[1]; l.font = Hud.T1; l.font_size = 64; l.pixel_size = z[2] / 64.0; l.modulate = Color(0.95, 0.90, 0.72); l.outline_size = 0; l.position = q + B * z[0]; l.rotation.y = h.dep + PI; l.double_sided = false; l.shaded = true; l.visibility_range_end = 60.0; add_child(l)
static func _couche(x: float, z: float) -> Basis: var p := pente(x, z); var n := Vector3(-p.x, 1, -p.y).normalized(); var a := n.cross(Vector3.FORWARD).normalized(); return Basis(a, n, a.cross(n))

# ───── le clubhouse : pierre claire, ardoise, longue façade, porche à colonnes, terrasse sur le parcours. Repère local : la façade vers +z, retournée d'un demi-tour.
func _w3(p: Vector3) -> Vector3: return centre() + Vector3(-p.x, p.y, -p.z)
func _mu(c: Vector3, t: Vector3) -> void: v.mur(_w3(c), t)
func _toit(L: Places.Lot, c: Vector3, w: float, p: float, h: float, m: Material, pignon := false) -> void:   # un toit à quatre pans (ou à deux, le pignon vers +z)
	var x := w / 2; var z := p / 2; var a := c + Vector3(-x, 0, z); var b := c + Vector3(x, 0, z); var e := c + Vector3(x, 0, -z); var f := c + Vector3(-x, 0, -z)
	if pignon: var u := c + Vector3(0, h, z); var w2 := c + Vector3(0, h, -z); L.plaque([a, u, w2, f], m); L.plaque([b, e, w2, u], m); return
	var g := (w - p) / 2 if w > p else 0.0; var u := c + Vector3(-g, h, 0); var w2 := c + Vector3(g, h, 0)
	L.plaque([a, b, w2, u], m); L.plaque([e, f, u, w2], m); L.plaque([b, e, w2], m); L.plaque([f, a, u], m)
func _baie(L: Places.Lot, p: Vector3, f: float, w: float, h: float, lit: bool, volets: Material, bl: Material) -> void:   # une fenêtre à petits carreaux, p : au sol, au ras du mur
	var B := Basis(Vector3.UP, f); L.b(p + B * Vector3(0, h / 2, 0.02), Vector3(w + 0.24, h + 0.24, 0.10), bl, B); L.b(p + B * Vector3(0, h / 2, 0.06), Vector3(w, h, 0.06), fen if lit else Services._verre(), B); L.b(p + B * Vector3(0, h / 2, 0.10), Vector3(0.07, h, 0.05), bl, B)
	for i in 3: L.b(p + B * Vector3(0, h * (i + 1) / 4.0, 0.10), Vector3(w, 0.04, 0.04), bl, B)
	L.b(p + B * Vector3(0, h + 0.22, 0.06), Vector3(w + 0.5, 0.18, 0.22), bl, B)
	if volets: for s in [-1.0, 1.0]: L.b(p + B * Vector3(s * (w / 2 + 0.42), h / 2, 0.05), Vector3(0.55, h, 0.07), volets, B); for i in 7: L.b(p + B * Vector3(s * (w / 2 + 0.42), h * (i + 0.7) / 7.4, 0.095), Vector3(0.44, h / 11.0, 0.03), volets, B)
func _clubhouse() -> void:
	var L := Places.Lot.new(); var mu := Piece.mat("pierre", Color(0.95, 0.91, 0.82), 0.30, 0.9); var ar := Piece.mat("tomettes", Color(0.23, 0.26, 0.31), 1.1, 0.6); ar.cull_mode = BaseMaterial3D.CULL_DISABLED; var bl := _m(Color(0.88, 0.87, 0.83), 0.5); var vo := _m(Color(0.05, 0.15, 0.10), 0.5); var so := Piece.mat("granit", Color(0.52, 0.51, 0.50), 0.4, 0.8); var da := Piece.mat("pierre", Color(0.72, 0.69, 0.63), 0.22, 0.8); var cu := _m(Color(0.62, 0.42, 0.22), 0.35, 0.8)
	var ht := 4.4
	for q in [[0.0, 0.0, 64.0, 22.0], [-26.0, 0.0, 13.0, 25.0], [26.0, 0.0, 13.0, 25.0]]:   # le corps, puis les deux ailes
		L.b(Vector3(q[0], ht / 2, q[1]), Vector3(q[2], ht, q[3]), mu); L.b(Vector3(q[0], 0.3, q[1]), Vector3(q[2] + 0.16, 0.9, q[3] + 0.16), so); L.b(Vector3(q[0], ht + 0.06, q[1]), Vector3(q[2] + 1.3, 0.22, q[3] + 1.3), bl); L.b(Vector3(q[0], ht - 0.16, q[1]), Vector3(q[2] + 0.5, 0.24, q[3] + 0.5), bl); _mu(Vector3(q[0], 4, q[1]), Vector3(q[2], 8, q[3]))
	_toit(L, Vector3(0, ht + 0.16, 0), 65.6, 23.6, 6.2, ar)
	for s in [-1.0, 1.0]: _toit(L, Vector3(s * 26, ht + 0.16, 0), 14.6, 26.6, 7.4, ar)
	# le porche : fronton, colonnes, marches
	L.b(Vector3(0, 2.6, 11.7), Vector3(13, 5.2, 1.6), mu); L.b(Vector3(0, 5.3, 14.4), Vector3(14.2, 0.36, 7.6), bl); _toit(L, Vector3(0, 5.46, 14.0), 15.0, 9.4, 3.1, ar, true)
	L.plaque([Vector3(-6.9, 5.46, 18.2), Vector3(6.9, 5.46, 18.2), Vector3(0, 8.32, 18.2)], bl); L.cyl(Vector3(0, 6.55, 18.24), 0.62, 0.08, vo, Basis(Vector3.RIGHT, PI / 2), -1, 28); L.cyl(Vector3(0, 6.55, 18.27), 0.70, 0.05, cu, Basis(Vector3.RIGHT, PI / 2), -1, 28)
	for x in [-6.2, -3.0, 3.0, 6.2]: L.cyl(Vector3(x, 2.6, 17.6), 0.27, 5.2, bl, Basis.IDENTITY, 0.23, 20); L.b(Vector3(x, 0.15, 17.6), Vector3(0.8, 0.3, 0.8), bl); L.b(Vector3(x, 5.0, 17.6), Vector3(0.72, 0.2, 0.72), bl); _mu(Vector3(x, 2, 17.6), Vector3(0.7, 4, 0.7))
	L.b(Vector3(0, 0.03, 15.2), Vector3(14.6, 0.10, 6.4), da); _mu(Vector3(0, 3, 11.7), Vector3(13, 6, 1.6))
	L.b(Vector3(0, 1.45, 12.52), Vector3(2.7, 2.9, 0.12), bl); for s in [-1.0, 1.0]: L.b(Vector3(s * 0.62, 1.3, 12.60), Vector3(1.16, 2.55, 0.08), Piece.mat("bois", Color(0.34, 0.20, 0.13), 0.7, 0.35)); L.b(Vector3(s * 0.62, 1.75, 12.65), Vector3(0.7, 1.2, 0.03), fen); L.b(Vector3(s * 0.12, 1.15, 12.68), Vector3(0.03, 0.4, 0.05), cu)
	for s in [-1.0, 1.0]: _baie(L, Vector3(s * 4.0, 0.55, 12.5), 0, 1.5, 2.5, true, null, bl); L.b(Vector3(s * 2.1, 2.2, 12.62), Vector3(0.16, 0.42, 0.16), Piece.lum(Color(1.0, 0.82, 0.55), 2.2))
	# les fenêtres, tout le tour ; les suites sont dans l'aile gauche (vue de dedans)
	for i in 5: for s in [-1.0, 1.0]: _baie(L, Vector3(s * (8.6 + i * 2.75), 0.75, 11.0), 0, 1.25, 2.4, (i * 7 + int(s) + 1) % 5 != 0, vo, bl)
	for s in [-1.0, 1.0]: for i in 3: _baie(L, Vector3(s * 26 + (i - 1) * 3.6, 0.75, 12.5), 0, 1.5, 2.5, i == 1, vo, bl); _baie(L, Vector3(s * 26 + (i - 1) * 3.6, 0.75, -12.5), PI, 1.5, 2.5, i == 0, vo, bl); _baie(L, Vector3(s * 32.5, 0.75, (i - 1) * 6.4), s * PI / 2, 1.4, 2.4, i != 1, vo, bl)
	for i in 13: _baie(L, Vector3(-18.0 + i * 3.0, 0.12, -11.0), PI, 2.1, 3.1, i in [3, 4, 5, 6, 7, 8, 9], null, bl)
	for s in [-1.0, 1.0]:   # lucarnes et cheminées
		for i in 3: var x: float = s * (9.6 + i * 4.6); for f in [0.0, PI]: var B := Basis(Vector3.UP, f); var c := B * Vector3(0, 0, 8.6) + Vector3(x, 0, 0); L.b(c + Vector3(0, 6.1, 0) - B * Vector3(0, 0, 0.8), Vector3(1.7, 1.9, 2.4), mu, B); _baie(L, c + B * Vector3(0, 5.45, 0.42), f, 1.0, 1.25, i == 1, null, bl); L.b(c + Vector3(0, 7.22, 0) - B * Vector3(0, 0, 0.7), Vector3(2.1, 0.16, 2.9), ar, B * Basis(Vector3.RIGHT, 0.10))
		for x in [6.6, 20.0]: L.b(Vector3(s * x, 9.6, 1.2), Vector3(1.5, 4.2, 0.9), mu); L.b(Vector3(s * x, 11.7, 1.2), Vector3(1.8, 0.22, 1.2), bl); for k in [-0.4, 0.4]: L.cyl(Vector3(s * x + k, 12.0, 1.2), 0.15, 0.45, Piece.mat("tomettes", Color(0.75, 0.42, 0.30), 1.0))
	# la terrasse : dalles, balustrade, tables et parasols
	L.b(Vector3(0, -0.4, -16.0), Vector3(43.0, 1.0, 10.0), da)
	for i in 41: var x := -21.0 + i * 1.05; if absf(x) > 2.4: L.cyl(Vector3(x, 0.50, -20.8), 0.075, 0.72, bl, Basis.IDENTITY, 0.05, 8)
	for s in [-1.0, 1.0]: L.b(Vector3(s * 11.9, 0.92, -20.8), Vector3(19.0, 0.13, 0.32), bl); L.b(Vector3(s * 11.9, 0.14, -20.8), Vector3(19.0, 0.10, 0.28), bl); _mu(Vector3(s * 11.9, 0.6, -20.8), Vector3(19, 1.4, 0.4)); for x in [2.4, 21.3]: L.b(Vector3(s * x, 0.6, -20.8), Vector3(0.45, 1.15, 0.45), bl); L.cyl(Vector3(s * x, 1.34, -20.8), 0.20, 0.32, vo)
	var pa := _m(Color(0.90, 0.88, 0.80), 0.9); var fe := _m(Color(0.10, 0.11, 0.11), 0.4, 0.6)
	for i in 6:
		var c := Vector3(-17.5 + i * 7.0, 0.1, -16.6 + 1.2 * (i % 2)); L.cyl(c + Vector3(0, 0.72, 0), 0.55, 0.04, bl, Basis.IDENTITY, -1, 22); L.cyl(c + Vector3(0, 1.35, 0), 0.03, 2.7, fe); L.cyl(c + Vector3(0, 2.62, 0), 1.75, 0.55, pa if i % 2 else vo, Basis.IDENTITY, 0.05, 8); L.cyl(c + Vector3(0, 0.05, 0), 0.32, 0.08, fe); _mu(c + Vector3(0, 0.6, 0), Vector3(0.9, 1.2, 0.9))
		for k in 4: var a := k * PI / 2 + 0.5; var B := Basis(Vector3.UP, a); var z := c + B * Vector3(0, 0, 1.05); L.b(z + Vector3(0, 0.44, 0), Vector3(0.46, 0.05, 0.46), fe, B); L.b(z + Vector3(0, 0.49, 0), Vector3(0.42, 0.06, 0.42), pa, B); L.b(z + B * Vector3(0, 0.68, 0.22), Vector3(0.44, 0.48, 0.04), fe, B); for u in [-0.2, 0.2]: for w in [-0.2, 0.2]: L.b(z + B * Vector3(u, 0.22, w), Vector3(0.035, 0.44, 0.035), fe, B)
	Places.pose(v, L.mesh(), centre(), PI, 1500.0)
	Services._mot(v, _w3(Vector3(0, 5.28, 18.24)) - Vector3(0, 0.13, 0), "GOLF DE MONTREVEL", 0.42, Color(0.95, 0.82, 0.52), PI, 0.5); Services._mot(v, _w3(Vector3(0, 6.52, 18.32)) - Vector3(0, 0.13, 0), "GM", 0.62, Color(0.95, 0.82, 0.52), PI, 0.4)
	for p in [Vector3(0, 4.3, 15.5), Vector3(-12, 2.6, 13.5), Vector3(12, 2.6, 13.5), Vector3(-26, 2.8, 15.0), Vector3(26, 2.8, 15.0), Vector3(-10, 3.2, -14.5), Vector3(10, 3.2, -14.5)]: Services._lum(v, _w3(p), Color(1.0, 0.80, 0.55), 12.0)
	var oc := OccluderInstance3D.new(); var bo := BoxOccluder3D.new(); bo.size = Vector3(63, 4.0, 21); oc.occluder = bo; oc.position = centre() + Vector3(0, 2.1, 0); v._aj(oc)
	for x in [-14.0, 14.0, -21.0, 21.0]: v._haie(_w3(Vector3(x, 0, 13.3 if absf(x) < 18 else 14.6)), Vector3(4.6, 0.75, 0.9), 0.0)

# ───── le parking des membres, les voiturettes, l'entrée sur la route
func _parking() -> void:
	var P: Array = D.park; var y := centre().y; var L := Places.Lot.new(); var bl := _m(Color(0.88, 0.88, 0.86), 0.9); var n := 0
	for r in 2:   # deux rangées de part et d'autre de l'allée
		for i in 13:
			var x: float = P[0] + 5.0 + i * 3.4; if x > -28.5 and x < -11.5: x += 18.0 if x > -20.0 else 0.0
			x = P[0] + 4.0 + i * 3.3 if i < 11 else P[0] + 56.0 + (i - 11) * 3.3
			L.b(Vector3(x - 1.65, y + 0.025, P[1] + 5.0 if r == 0 else P[1] + 22.0), Vector3(0.10, 0.02, 5.0), bl)
	for i in VOITURES.size() + 3:
		var x := -64.0 + (i % 7) * 3.3 + 1.65 if i < 7 else 0.5 + (i - 7) * 3.3; var z: float = P[1] + 5.0
		if i < VOITURES.size(): v.places.append([x, z, 0.0, Vector2i(-90, -90), VOITURES[i], i])
	for i in 4: v.places.append([-62.0 + i * 2.4, -988.0, PI / 2 * 0.0 + PI, Vector2i(-90, -90), "voiturette"])
	Places.pose(v, L.mesh(), Vector3.ZERO, 0, 320.0, false)
	var K := Places.Lot.new(); var no := _m(Color(0.05, 0.06, 0.06), 0.4, 0.6)
	for p in [[-66.5, -1043.0], [-42.0, -1043.0], [4.0, -1043.0], [28.5, -1043.0], [-46.0, -1064.5], [8.0, -1064.5]]:   # lampadaires
		K.cyl(Vector3(p[0], y + 1.9, p[1]), 0.05, 3.8, no); K.cyl(Vector3(p[0], y + 3.95, p[1]), 0.22, 0.40, Piece.lum(Color(1.0, 0.86, 0.62), 1.6), Basis.IDENTITY, 0.14); K.cyl(Vector3(p[0], y + 4.2, p[1]), 0.26, 0.10, no, Basis.IDENTITY, 0.05); v.mur(Vector3(p[0], y + 1, p[1]), Vector3(0.3, 2, 0.3)); Services._lum(v, Vector3(p[0], y + 3.6, p[1]), Color(1.0, 0.82, 0.58), 13.0)
	Places.pose(v, K.mesh(), Vector3.ZERO, 0, 320.0)
	for q in [[-69.4, -1043.0, 46.0, PI / 2], [31.4, -1043.0, 46.0, PI / 2], [-48.0, -1067.6, 40.0, 0.0], [9.0, -1067.6, 40.0, 0.0]]: v._haie(Vector3(q[0], y - 0.1, q[1]), Vector3(q[2], 1.0, 1.0), q[3])
func _entree() -> void:
	var R: Array = Dehors.D.routes.golf.p; var L := Places.Lot.new(); var pi := Piece.mat("pierre", Color(0.90, 0.86, 0.77), 0.30, 0.9); var bl := _m(Color(0.88, 0.87, 0.83), 0.5); var a: Array = R[2]; var y := Dehors.terrain(a[0], a[2] + 4.0)
	for s in [-1.0, 1.0]:
		var x: float = a[0] + s * 6.0; var z: float = a[2] + 4.0; var y2 := Dehors.terrain(x, z); L.b(Vector3(x, y2 + 1.3, z), Vector3(1.1, 3.4, 1.1), pi); L.b(Vector3(x, y2 + 3.1, z), Vector3(1.4, 0.22, 1.4), bl); L.cyl(Vector3(x, y2 + 3.55, z), 0.34, 0.7, Piece.lum(Color(1.0, 0.86, 0.62), 1.4), Basis.IDENTITY, 0.2); v.mur(Vector3(x, y2 + 1.5, z), Vector3(1.1, 3.4, 1.1)); Services._lum(v, Vector3(x, y2 + 3.6, z - 1.0), Color(1.0, 0.82, 0.58), 12.0)
		var x2: float = a[0] + s * 11.0; var y3 := Dehors.terrain(x2, z); L.b(Vector3(x2, y3 + 0.8, z), Vector3(8.4, 2.4, 0.5), pi); L.b(Vector3(x2, y3 + 2.05, z), Vector3(8.7, 0.16, 0.7), bl); v.mur(Vector3(x2, y3 + 0.8, z), Vector3(8.4, 2.6, 0.6)); Services._mot(v, Vector3(x2, y3 + 1.05, z - 0.27), "GOLF DE MONTREVEL" if s < 0 else "PRIVÉ · MEMBRES", 0.50, Color(0.95, 0.82, 0.52), PI, 0.6)
	Places.pose(v, L.mesh(), Vector3.ZERO, 0, 700.0)
