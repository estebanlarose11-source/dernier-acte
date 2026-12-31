extends Node
## Le plan du lieu où l'on est : murs, sols, coffres, zones, chemins. La banque : data/carte.json (src/map.js) ; les autres : data/<lieu>.json (tools/art/lieux.py).
const PAS := 0.5
var d: Dictionary
var coffres: Array
var zones: Array
var portes := {"coffre": true, "tunnel": true, "quai": true}  # true = fermée
var niveaux := {}      # nom -> { y, x0, z0, g: AStarGrid2D }
var corps_portes := {}

var lieu := ""
var _base := {}   # coffres et murs d’origine : à plusieurs, des coffres s’ajoutent (data/coop.json)

## charge le plan d'un lieu : "banque", "planque", "epicerie", "bijouterie"
func charger(nom: String, nj := 1) -> void:
	if lieu == nom: _en_plus(nj); portes_neuves(); return
	lieu = nom; d = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % ("carte" if nom == "banque" else nom)))
	if d.has("seuils"): d.floors.append_array(d.seuils)   # le pas des portes, entre deux sols
	coffres = d.coffres; zones = d.zones; niveaux = {}; _base = {}; if d.has("surs"): _base = {"surs": d.surs, "boxes": d.boxes}
	_en_plus(nj); portes_neuves()
func _en_plus(nj: int) -> void:   # à 2 : le coffre à deux clés ; à 3 : un coffre de plus à percer
	if _base.is_empty(): return
	d.surs = _base.surs.duplicate(); d.boxes = _base.boxes.duplicate(); if nj < 2: return
	var L: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/coop.json")).get(lieu, []).duplicate(); L.reverse()
	for q in L.slice(0, nj - 1):
		var D: Array = Casse.DIM[int(q.k)]; var c := absf(cos(q.r)); var s := absf(sin(q.r)); var a: float = (D[0] * c + D[2] * s) / 2; var b: float = (D[0] * s + D[2] * c) / 2
		d.surs.append(q); d.boxes.append({"x0": q.x - a, "x1": q.x + a, "z0": q.z - b, "z1": q.z + b, "y0": 0.0, "y1": D[1], "t": "coffre", "m": ""})
func portes_neuves() -> void:
	portes = {}; corps_portes = {}
	for k in d.gates: portes[k] = true
	refaire_chemins()

func zone(p: Vector3) -> Dictionary:
	for q in zones:
		if p.x >= q.x0 and p.x <= q.x1 and p.z >= q.z0 and p.z <= q.z1 and p.y > q.y - 1.2 and p.y < q.y + 4.0:
			return q
	if lieu != "banque": return {"n": "Rue" if p.z > -4 else "Ruelle", "l": "rue"}
	return {"n": "Parvis" if p.z > 20 else "Banque", "l": "rue" if p.z > 20 else ("anti" if p.y < -1 else "bureau")}

func sol(x: float, z: float, y: float, haut := 0.7) -> float:
	var g := -99.0
	for f in d.floors:
		if x >= f.x0 and x <= f.x1 and z >= f.z0 and z <= f.z1 and f.y <= y + haut and f.y > g:
			g = f.y
	for r in d.ramps:
		if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1:
			var h: float = r.y0 + (r.y1 - r.y0) * (x - r.x0) / (r.x1 - r.x0)
			if h <= y + haut and h > g:
				g = h
	return g

# ───── collisions (murs = couche 1, verre et grilles = couche 2)
func construire_murs(parent: Node3D) -> void:
	var murs := StaticBody3D.new(); murs.name = "Murs"; murs.collision_layer = 1; parent.add_child(murs)
	var verre := StaticBody3D.new(); verre.name = "Verre"; verre.collision_layer = 2; parent.add_child(verre)
	for b in d.boxes:
		_boite(verre if b.t == "verre" else murs, b)
	for f in d.floors:
		_boite(murs, {"x0": f.x0, "x1": f.x1, "z0": f.z0, "z1": f.z1, "y0": f.y - 0.3, "y1": f.y})
	for c in d.ceils:
		_boite(murs, {"x0": c.x0, "x1": c.x1, "z0": c.z0, "z1": c.z1, "y0": c.y, "y1": c.y + 0.3})
	for r in d.ramps:
		var s := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for z in [r.z0, r.z1]:
			for k in [[r.x0, r.y0], [r.x1, r.y1]]:
				pts.append(Vector3(k[0], k[1], z)); pts.append(Vector3(k[0], k[1] - 0.4, z))
		s.points = pts
		var c := CollisionShape3D.new(); c.shape = s; murs.add_child(c)
	for k in d.gates:
		var p := StaticBody3D.new(); p.name = "Porte_" + k; p.collision_layer = 1; parent.add_child(p)
		_boite(p, d.gates[k]); corps_portes[k] = p
	_solides(parent, murs); ouvrir_tout_selon_etat()

## Ce qui n'est pas dans les plans mais doit arrêter le joueur (vérifié par outils/murs.gd) : x0, y0, z0, x1, y1, z1. Les chaises : couche 4, pour le joueur seulement.
const SOLIDES := {
	"banque": [[-3.17, 0, 21.18, -2.33, 6, 22.02], [2.33, 0, 21.18, 3.17, 6, 22.02], [-13.05, 0, 22.3, -11.95, 1.9, 23.4], [-6.95, 0, 22.3, -5.85, 1.9, 23.4], [5.85, 0, 22.3, 6.95, 1.9, 23.4], [11.95, 0, 22.3, 13.05, 1.9, 23.4],
		[-8.9, 0, -20.2, -7.1, 2.5, -19.8], [18.1, 0, -20.2, 19.9, 2.5, -19.8], [-8.85, 0, -19.75, -1.35, 2.5, -19.17], [23.2, 0, 11, 23.8, 0.82, 16.2], [3.8, -5, -44, 4.2, 0.4, -22], [19.8, -5, -44, 20.2, 0.4, -22], [0.55, -5, -19.65, 1.45, -4.1, -18.35],
		[1.15, -5, 3.3, 2.0, -2.6, 6.7], [7.95, -5, -21.05, 8.25, -3.9, -20.75], [15.75, -5, -21.05, 16.05, -3.9, -20.75], [-2.0, 0, 18.7, -1.86, 3.2, 19.8], [1.86, 0, 18.7, 2.0, 3.2, 19.8], [-3.6, 0, 18.4, -2.3, 1.2, 19.4], [2.3, 0, 18.4, 3.6, 1.2, 19.4]],
	"planque": [[11.5, 0, 0.35, 12.4, 1.2, 1.15]],
	"laverie": [[0.4, 0, -6.35, 0.95, 0.95, -5.65]],
	"agence": [[0.5, 0, -6.45, 0.7, 1.0, -2.35], [-5.6, 0, -1.2, -4.5, 1.3, -0.1], [-5.6, 0, -9.6, -4.5, 1.3, -8.5], [0.45, 0, -9.6, 1.55, 1.3, -8.5]],
	"change": [[-0.78, 0, -5.85, -0.62, 1.0, -2.3], [-3.8, 0, -6.8, -2.65, 1.3, -5.6], [-3.8, 0, -1.4, -2.65, 1.3, -0.1]]}
const CHAISES := {"chaise": 0.27, "l_chaise_b": 0.2, "l_tabouret": 0.18, "l_gueridon": 0.3, "m:bar_chair_round_01": 0.24}
func _solides(parent: Node3D, murs: StaticBody3D) -> void:
	for q in SOLIDES.get(lieu, []): _boite(murs, {"x0": q[0], "y0": q[1], "z0": q[2], "x1": q[3], "y1": q[4], "z1": q[5]})
	var ch := StaticBody3D.new(); ch.name = "Chaises"; ch.collision_layer = 8; parent.add_child(ch)
	for q in d.props: if CHAISES.has(q.k): var r: float = CHAISES[q.k]; _boite(ch, {"x0": q.x - r, "x1": q.x + r, "z0": q.z - r, "z1": q.z + r, "y0": q.y, "y1": q.y + 1.0})

func _boite(corps: Node, b: Dictionary) -> void:
	var s := BoxShape3D.new(); s.size = Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0)
	var c := CollisionShape3D.new(); c.shape = s
	c.position = Vector3(b.x0 + b.x1, b.y0 + b.y1, b.z0 + b.z1) * 0.5
	corps.add_child(c)

func ouvrir_tout_selon_etat() -> void:
	for k in corps_portes:
		if is_instance_valid(corps_portes[k]): corps_portes[k].collision_layer = 1 if portes[k] else 0

func porte(k: String, fermee: bool) -> void:
	if portes[k] == fermee: return
	portes[k] = fermee
	ouvrir_tout_selon_etat()
	refaire_chemins()

# ───── chemins : une grille de 0,5 m par étage, reliées par les escaliers
func refaire_chemins() -> void:
	if d.has("bornes"):
		var b: Array = d.bornes; for y in d.get("etages", [0]): _grille("sous" if y < -1 else ("etage" if y > 1 else "rdc"), float(y), b[0], b[1], b[2], b[3])
		return
	_grille("sous", -5.0, -33, -45, 27, 61)
	_grille("rdc", 0.0, -40, -36, 40, 70)
	_grille("etage", 4.6, -25, -21, 25, 21)

func _grille(nom: String, y: float, x0: float, z0: float, x1: float, z1: float) -> void:
	var w := int((x1 - x0) / PAS); var h := int((z1 - z0) / PAS)
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, w, h); g.cell_size = Vector2(PAS, PAS); g.offset = Vector2(x0 + PAS / 2, z0 + PAS / 2)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update(); g.fill_solid_region(g.region, true)
	for f in d.floors:
		if f.y != y: continue
		var bx: float = 0.1 if fmod(f.x1, 1.0) != 0.0 else -0.1
		g.fill_solid_region(_cases(x0, z0, w, h, f.x0 + 0.1, f.z0 - 0.1, f.x1 - bx, f.z1 + 0.1), false)
	if lieu != "banque": for k in d.gates: var q: Dictionary = d.gates[k]; if absf(q.y0 - y) < 1.0: g.fill_solid_region(_cases(x0, z0, w, h, q.x0 - 0.3, q.z0 - 0.4, q.x1 + 0.3, q.z1 + 0.4), false)   # le seuil des portes
	var bs: Array = d.boxes.duplicate()
	for k in d.gates:
		if portes[k]: bs.append(d.gates[k])
	for b in bs:
		if b.y0 >= y + 1.7 or b.y1 <= y + 0.4: continue
		var r := _cases(x0, z0, w, h, b.x0 - 0.75, b.z0 - 0.75, b.x1 + 0.75, b.z1 + 0.75)
		for j in range(r.position.y, r.end.y):
			for i in range(r.position.x, r.end.x):
				var x := x0 + (i + 0.5) * PAS; var z := z0 + (j + 0.5) * PAS
				var e := Vector2(maxf(maxf(b.x0 - x, 0), x - b.x1), maxf(maxf(b.z0 - z, 0), z - b.z1)).length()
				if e < (0.33 if lieu == "banque" else 0.29): g.set_point_solid(Vector2i(i, j))
				elif e < 0.75: g.set_point_weight_scale(Vector2i(i, j), 3.0)
	niveaux[nom] = {"y": y, "x0": x0, "z0": z0, "w": w, "h": h, "g": g}

func _cases(x0: float, z0: float, w: int, h: int, ax: float, az: float, bx: float, bz: float) -> Rect2i:
	var i0 := clampi(ceili((ax - x0) / PAS - 0.5), 0, w); var j0 := clampi(ceili((az - z0) / PAS - 0.5), 0, h)
	var i1 := clampi(floori((bx - x0) / PAS - 0.5) + 1, i0, w); var j1 := clampi(floori((bz - z0) / PAS - 0.5) + 1, j0, h)
	return Rect2i(i0, j0, i1 - i0, j1 - j0)

func etage_de(y: float) -> String:
	return "sous" if y < -2.4 else ("rdc" if y < 2.6 else "etage")

func _proche(L: Dictionary, x: float, z: float) -> Vector2i:
	var c := Vector2i(floori((x - L.x0) / PAS), floori((z - L.z0) / PAS)); var g: AStarGrid2D = L.g
	if g.is_in_boundsv(c) and not g.is_point_solid(c): return c
	for r in range(1, 14):
		var best := Vector2i(-1, -1); var bd := 1e9
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r: continue
				var q := c + Vector2i(i, j)
				if not g.is_in_boundsv(q) or g.is_point_solid(q): continue
				var e := Vector2(L.x0 + (q.x + 0.5) * PAS - x, L.z0 + (q.y + 0.5) * PAS - z).length()
				if e < bd: bd = e; best = q
		if best.x >= 0: return best
	return Vector2i(-1, -1)

func _plan(nom: String, a: Vector2, b: Vector2) -> PackedVector2Array:
	var L: Dictionary = niveaux[nom]; var g: AStarGrid2D = L.g
	var s := _proche(L, a.x, a.y); var t := _proche(L, b.x, b.y)
	if s.x < 0 or t.x < 0: return PackedVector2Array()
	var r := g.get_point_path(s, t)
	if r.size() < 3: return r
	var out := PackedVector2Array([r[0]]); var i := 0   # on saute les points visibles
	while i < r.size() - 1:
		var j := mini(r.size() - 1, i + 24)
		while j > i + 1:
			var ok := true; var m := ceili(r[i].distance_to(r[j]) / 0.25)
			for k in range(1, m):
				var p := r[i].lerp(r[j], float(k) / m); var c := Vector2i(floori((p.x - L.x0) / PAS), floori((p.y - L.z0) / PAS))
				if g.is_point_solid(c) or g.get_point_weight_scale(c) > 1.5: ok = false; break
			if ok: break
			j -= 1
		out.append(r[j]); i = j
	return out

## chemin complet, escaliers compris (vide si impossible)
func _escalier(p: Vector3) -> int:   # numéro du lien si p est sur les marches
	for i in d.links.size():
		var r = d.ramps[int(d.links[i].ramp)]
		if p.x < r.x0 or p.x > r.x1 or p.z < r.z0 or p.z > r.z1: continue
		if absf(p.y - (r.y0 + (r.y1 - r.y0) * (p.x - r.x0) / (r.x1 - r.x0))) < 0.9: return i
	return -1

func _bout(i: int, vers: int) -> Array:   # le bout de l'escalier le plus proche de l'étage voulu
	const OR := ["sous", "rdc", "etage"]
	var l = d.links[i]; return l.a if absi(OR.find(l.a[0]) - vers) <= absi(OR.find(l.b[0]) - vers) else l.b

## chemin complet ; un départ ou une arrivée au milieu des marches passe toujours par un bout de l'escalier
func chemin(a: Vector3, b: Vector3) -> PackedVector2Array:
	const OR := ["sous", "rdc", "etage"]; const H := {"sous": -5.0, "rdc": 0.0, "etage": 4.6}
	var ea := _escalier(a); var eb := _escalier(b); var fin := PackedVector2Array()
	if ea >= 0 and ea == eb: return PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z)])
	var deb := PackedVector2Array(); var va := OR.find(etage_de(a.y)); var vb := OR.find(etage_de(b.y))
	if ea >= 0: var q := _bout(ea, vb); deb = PackedVector2Array([Vector2(a.x, a.z), Vector2(q[1], q[2])]); a = Vector3(q[1], H[q[0]], q[2]); va = OR.find(q[0])
	if eb >= 0: var q := _bout(eb, va); fin.append(Vector2(b.x, b.z)); b = Vector3(q[1], H[q[0]], q[2])
	var m := _chemin(a, b)
	if m.is_empty(): return m
	deb.append_array(m); deb.append_array(fin); return deb

func _chemin(a: Vector3, b: Vector3) -> PackedVector2Array:
	const OR := ["sous", "rdc", "etage"]
	var ia := OR.find(etage_de(a.y)); var ib := OR.find(etage_de(b.y)); var c := Vector2(a.x, a.z); var out := PackedVector2Array()
	while ia != ib:
		var nx := ia + (1 if ib > ia else -1); var p; var q
		for l in d.links:
			if l.a[0] == OR[ia] and l.b[0] == OR[nx]: p = l.a; q = l.b
			elif l.b[0] == OR[ia] and l.a[0] == OR[nx]: p = l.b; q = l.a
		var s := _plan(OR[ia], c, Vector2(p[1], p[2]))
		if s.is_empty(): return s
		out.append_array(s); out.append(Vector2(p[1], p[2])); out.append(Vector2(q[1], q[2]))
		c = Vector2(q[1], q[2]); ia = nx
	var s2 := _plan(OR[ia], c, Vector2(b.x, b.z))
	if s2.is_empty(): return s2
	out.append_array(s2); return out
