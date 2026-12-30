class_name Dessous extends Piece
## Les dessous du théâtre : un couloir voûté ; à l'ouest le quartier des hommes puis le labo, à l'est la salle des trophées et la porte du garage, au fond le bureau du patron.
## Chaque salle change d'allure à chaque amélioration (Domaine). Le garage est une autre pièce : Parking.
const H := 3.5
var pts := {"entree": Vector3(0, 0, 7.4), "sortie": Vector3(0, 0, 8.6), "dortoir": Vector3(-1.2, 0, 5.0), "labo": Vector3(-1.2, 0, -6.2), "garage": Vector3(1.2, 0, 6.0), "bureau": Vector3(0, 0, -17.4), "trophees": Vector3(6.6, 0, -4.0), "table": Vector3(-6.6, 0, -4.4), "fauteuil": Vector3(0, 0, -21.4)}
var gens: Array = []           # {n: Perso, p, r, an, y}
var _t := 0.0
var _im := 0
static func _noir() -> Material: return mat("", Color(0.05, 0.05, 0.055), 1, 0.5)
static func _inox() -> Material: return mat("", Color(0.76, 0.78, 0.80), 1, 0.24, 0.92)
static func _or() -> Material: return mat("laiton", Color(0.95, 0.80, 0.50), 0.6, 0.25, 1.0)
static func _fer() -> Material: return mat("", Color(0.23, 0.25, 0.27), 1, 0.5, 0.5)
static func _bois(f := 0.0) -> Material: return mat("bois", [Color(0.66, 0.50, 0.36), Color(0.36, 0.22, 0.15)][int(f)], 0.6, 0.42)

func _init(n: Dictionary) -> void:
	super._init(); Maison.charger(); o = Vector3(0, -1000, 0); position = o; g.seed = 31; env.ambient_light_energy = 0.62; env.ambient_light_color = Color(1.0, 0.95, 0.89)
	_murs(); _couloir(); _dortoir(int(n.dortoir)); _labo(int(n.labo)); _bureau(int(n.bureau)); _trophees(); finir(); Echoppe._finir(self)
func _murs() -> void:
	var br := mat("brique", Color(0.62, 0.74, 0.80), 0.42); var pi := mat("pierre", Color(0.86, 0.82, 0.76), 0.35)
	b(Vector3(0, -0.05, -7), Vector3(26, 0.1, 34), mat("tomettes", Color(0.52, 0.62, 0.68), 0.5, 0.55)); b(Vector3(0, H + 0.05, -2), Vector3(26, 0.1, 22.4), mat("beton", Color(0.62, 0.58, 0.54), 0.3))
	cloison(Vector2(-1.9, -13), Vector2(-1.9, 9), 0, H, br, [[6.8, 1.3, 2.3], [18.0, 1.3, 2.3]], 0.3); huis(Vector2(-1.9, -13), Vector2(-1.9, 9), 6.8, 1.3, 2.3, Color(0.46, 0.36, 0.28), "bois", false, 0.3); huis(Vector2(-1.9, -13), Vector2(-1.9, 9), 18.0, 1.3, 2.3, Color(0.46, 0.36, 0.28), "bois", false, 0.3); cloison(Vector2(1.9, -13), Vector2(1.9, 9), 0, H, br, [[9.0, 2.6, 2.7]], 0.3)
	cloison(Vector2(-1.9, 9), Vector2(1.9, 9), 0, H, br); cloison(Vector2(-12, -13), Vector2(12, -13), 0, H, br, [[12.0, 1.6, 2.5]], 0.3)
	for x in [-12.0, 12.0]: cloison(Vector2(x, -13), Vector2(x, 9), 0, H, br)
	for x in [-1.0, 1.0]: cloison(Vector2(x * 1.9, 9), Vector2(x * 12, 9), 0, H, br); cloison(Vector2(x * 7, -23.6), Vector2(x * 7, -13), 0, 4.0, mat("platre", Color(0.20, 0.27, 0.24), 0.6, 0.9) if Domaine.niv("bureau") > 1 else br)
	cloison(Vector2(-7, -23.6), Vector2(7, -23.6), 0, 4.0, mat("platre", Color(0.20, 0.27, 0.24), 0.6, 0.9) if Domaine.niv("bureau") > 1 else br); b(Vector3(0, 4.05, -18.3), Vector3(14.2, 0.1, 10.8), mat("plafond", Color(0.90, 0.86, 0.80), 0.3)); b(Vector3(0, 3.75, -13.05), Vector3(14, 0.5, 0.2), br)
	cloison(Vector2(-12, 0), Vector2(-1.9, 0), 0, H, br, [], 0.25); cloison(Vector2(1.9, 1.6), Vector2(12, 1.6), 0, H, br, [], 0.25)
	for q in [[-1.9, -6.2, 1.3, 2.3], [-1.9, 5.0, 1.3, 2.3], [1.9, -4.0, 2.6, 2.7]]:   # encadrements de pierre
		for s in [-1.0, 1.0]: b(Vector3(q[0], q[3] / 2, q[1] + s * (q[2] / 2 + 0.075)), Vector3(0.42, q[3], 0.18), pi)
		b(Vector3(q[0], q[3] + 0.095, q[1]), Vector3(0.44, 0.22, q[2] + 0.5), pi)
	for s in [-0.885, 0.885]: b(Vector3(s, 1.25, -13), Vector3(0.18, 2.5, 0.42), pi)
	b(Vector3(0, 2.595, -13), Vector3(2.1, 0.22, 0.44), pi)
func _couloir() -> void:
	var pi := mat("pierre", Color(0.80, 0.76, 0.70), 0.35); var tu := mat("", Color(0.42, 0.24, 0.15), 1, 0.45, 0.6)
	for z in [-11.4, -8.4, -1.4, 2.2, 7.6]:   # les arcs
		for s in [-1.0, 1.0]: b(Vector3(s * 1.62, 1.35, z), Vector3(0.28, 2.7, 0.5), pi, true)
		for i in 9: var a := PI * (i + 0.5) / 9.0; b(Vector3(-cos(a) * 1.62, 2.62 + sin(a) * 0.72, z), Vector3(0.62, 0.24, 0.5), pi) if absf(cos(a)) < 0.5 else b(Vector3(-cos(a) * 1.62, 2.62 + sin(a) * 0.72, z), Vector3(0.30, 0.46, 0.5), pi)
	for y in [3.05, 3.22]: cyl(Vector3(-1.55, y, -2), 0.05 if y < 3.1 else 0.03, 21.6, tu, Basis(Vector3.RIGHT, PI / 2))
	for z in [-9.9, -4.0, 0.6, 5.0]: var p := Vector3(0, 2.85, z); cyl(p + Vector3(0, 0.38, 0), 0.008, 0.6, _noir()); cyl(p, 0.17, 0.16, _noir(), Basis.IDENTITY, 0.05); cyl(p - Vector3(0, 0.085, 0), 0.13, 0.01, lum(Color(1.0, 0.80, 0.55), 5.0)); lampe(p - Vector3(0, 0.3, 0), Color(1.0, 0.88, 0.72), 1.9, 5.5, z == 0.6)
	b(Vector3(0, 0.008, -2.4), Vector3(1.5, 0.016, 19.0), mat("tapis", Color(0.80, 0.30, 0.26), 0.5, 1.0))
	b(Vector3(0, 1.1, 8.9), Vector3(1.15, 2.2, 0.08), mat("boiserie", Color(0.70, 0.52, 0.38), 0.6, 0.5)); cyl(Vector3(0.44, 1.05, 8.82), 0.035, 0.07, _or(), Basis(Vector3.RIGHT, PI / 2)); texte(Vector3(0, 2.42, 8.8), PI, "LA PLANQUE", 0.14, Color(0.95, 0.84, 0.60))
	b(Vector3(1.72, 1.2, 6.0), Vector3(0.08, 2.4, 1.7), mat("rideau_fer", Color(0.62, 0.64, 0.66), 0.9, 0.5, 0.4)); for s in [-0.92, 0.92]: b(Vector3(1.70, 1.25, 6.0 + s), Vector3(0.14, 2.5, 0.14), _fer())
	texte(Vector3(1.60, 2.62, 6.0), -PI / 2, "GARAGE", 0.22, Color(0.95, 0.82, 0.40)); b(Vector3(1.70, 2.45, 6.0), Vector3(0.12, 0.10, 1.95), mat("danger", Color.WHITE, 1.2))
	for q in [["LES HOMMES", -1.72, 5.0, PI / 2], ["LABO", -1.72, -6.2, PI / 2], ["TROPHÉES", 1.72, -4.0, -PI / 2]]: texte(Vector3(q[1], (2.86 if q[1] > 0 else 2.40) + 0.02, q[2]), q[3], q[0], 0.13, Color(0.16, 0.10, 0.06))
	poser("commerces", "guitare", Vector3(1.55, 0.02, 3.6), -1.2, 1.0, Basis(Vector3.BACK, 0.12)); pose("standing_picture_frame_01", Vector3(-1.5, 0, 0.9), PI / 2, 1.0, false); pose("wooden_crate_01", Vector3(1.38, 0, 1.0), 0.2, 0.9)

# ───── les hommes
func _lit_(p: Vector3, r: float, n: int, c: Color) -> void:
	var B := Basis(Vector3.UP, r); var bl := func(q: Vector3, t: Vector3, m: Material): b(p + B * q, t, m, false, r)
	var mo := func(q: Vector3, t: Vector3, m: Material, pl: float): mou(p + B * q, t, m, r, pl)
	var dr := mat("rideau", Color(1.05, 1.04, 0.98), 1.2, 1.0); var co := mat("rideau", c, 0.9, 1.0)
	if n == 1:   # lit de camp
		for s in [-0.36, 0.36]: bl.call(Vector3(s, 0.36, 0), Vector3(0.04, 0.04, 1.9), _bois()); for z in [-0.7, 0.0, 0.7]: bl.call(Vector3(s, 0.18, z), Vector3(0.035, 0.36, 0.035), _bois())
		bl.call(Vector3(0, 0.375, 0), Vector3(0.72, 0.02, 1.88), mat("", Color(0.32, 0.36, 0.24), 1, 1.0)); mo.call(Vector3(0, 0.42, 0.3), Vector3(0.74, 0.11, 1.24), co, 0.014); mo.call(Vector3(0, 0.45, -0.72), Vector3(0.50, 0.14, 0.33), dr, 0.012); mur(p + Vector3(0, 0.22, 0), Vector3(0.8, 0.44, 1.9), r); return
	var fe: Material = _fer() if n == 2 else _bois(1); for y in [0.42, 1.52]:
		bl.call(Vector3(0, y, 0), Vector3(0.92, 0.09, 1.98), fe); mo.call(Vector3(0, y + 0.13, 0), Vector3(0.88, 0.18, 1.94), dr, 0.005); mo.call(Vector3(0, y + 0.19, 0.32), Vector3(0.95, 0.15, 1.30), co, 0.016); mo.call(Vector3(0, y + 0.27, -0.76), Vector3(0.58, 0.16, 0.36), dr, 0.012)
	for x in [-0.45, 0.45]: for z in [-0.98, 0.98]: bl.call(Vector3(x, 0.98, z), Vector3(0.06 if n == 2 else 0.09, 1.96, 0.06 if n == 2 else 0.09), fe)
	for i in 4: bl.call(Vector3(0.30, 0.5 + i * 0.3, 1.01), Vector3(0.36, 0.03, 0.03), fe)
	mur(p + Vector3(0, 0.98, 0), Vector3(0.96, 1.96, 2.04), r)
func _dortoir(n: int) -> void:   # x de -12 à -2, z de 0 à 9
	var li: int = Domaine.S.dortoir.lits[n]; var C := [Color(0.40, 0.46, 0.36), Color(0.26, 0.36, 0.50), Color(0.52, 0.20, 0.18)]
	if n == 0:
		for i in 5: pose("wooden_crate_01", Vector3(-11.3 + (i % 3) * 0.75, 0.62 * (i / 3), 8.3), 0.1 * i, 1.0, i < 3)
		pose("cardboard_box_01", Vector3(-9.0, 0, 1.0), 0.6); pose("barrel_03", Vector3(-11.3, 0, 0.8), 0.3); pose("ladder_sectioned_01", Vector3(-7.0, 0, 0.5), 0.0); pose("wooden_crate_01", Vector3(-6.6, 0, 6.2), PI / 2); Plateau.servir(self, "herbe", Vector3(-6.6, 0.352, 6.2), PI / 2); mou(Vector3(-5.5, 0.11, 6.2), Vector3(1.3, 0.22, 1.9), mat("rideau", Color(0.66, 0.62, 0.54), 1.0, 1.0), 0.3, 0.010); mur(Vector3(-5.5, 0.10, 6.2), Vector3(1.3, 0.2, 1.9), 0.3); pts.canape = Vector3(-5.5, 0, 5.0); lampe(Vector3(-7, 2.8, 4.5), Color(1.0, 0.82, 0.6), 1.3, 7.0); return
	if n == 1: for i in 4: _lit_(Vector3(-11.2 + i * 1.75, 0, 1.25), 0.0, 1, C[0])
	else: for i in li / 2: _lit_(Vector3(-11.35 + i * 1.32, 0, 1.18), 0.0, n, C[n - 1])
	var sol := Vector3(-8.4, 0, 6.0); carpette(self, sol + Vector3(0, 0.004, 0), Vector2(4.4, 3.0), int(n < 3), Color(0.8, 0.78, 0.74) if n < 2 else Color.WHITE)
	if n < 3: pose("WoodenTable_01", sol, 0.0); for q in [[-0.7, 0.9, PI], [0.7, 0.9, PI], [-0.6, -0.9, 0.0], [0.7, -0.9, 0.0]]: pose("dining_chair_02", sol + Vector3(q[0], 0, q[1]), q[2])
	if n < 3: for q in [["herbe", -0.55, 0.12], ["cocaine", 0.62, 0.05]]: Plateau.servir(self, q[0], sol + Vector3(q[1], Maison.mesh("WoodenTable_01").get_aabb().end.y, q[2]))
	var ht: float = Maison.mesh("WoodenTable_01").get_aabb().end.y
	if n < 3: for i in 3: poser("lieux", "bouteille", sol + Vector3(-0.22 + i * 0.22, ht, 0.12 * (i % 2)), i, 1.0); poser("lieux", "gobelet", sol + Vector3(-0.2 + i * 0.24, ht, -0.2), i)
	if n == 3:   # le billard, le jukebox, le flipper
		pose("m:billard", sol, 0.0); boules(sol + Vector3(0, 0.835, 0)); for s in [-0.6, 0.6]: cyl(sol + Vector3(0, 2.02, s), 0.20, 0.16, mat("", Color(0.05, 0.22, 0.13), 1, 0.3), Basis.IDENTITY, 0.05); cyl(sol + Vector3(0, 1.945, s), 0.17, 0.01, lum(Color(1.0, 0.86, 0.62), 4.0)); cyl(sol + Vector3(0, 2.75, s), 0.008, 1.4, _noir())
		pose("m:jukebox", Vector3(-11.45, 0, 6.2), PI / 2); pose("m:flipper", Vector3(-11.05, 0, 4.2), PI / 2); lampe(sol + Vector3(0, 1.8, 0), Color(1.0, 0.84, 0.58), 2.0, 4.5)
	if n >= 2:
		pose("m:casier", Vector3(-2.35, 0, 1.9), -PI / 2, 1.03)
		pose("sofa_02" if n == 2 else "sofa_03", Vector3(-4.0, 0, 8.3), PI); pose("Television_01" if n == 2 else "television_02", Vector3(-4.0, Maison.mesh("wooden_crate_01").get_aabb().end.y, 6.0), 0.0, 1.0, false); pose("wooden_crate_01", Vector3(-4.0, 0, 6.0), 0.0); pts.canape = Vector3(-4.0, 0, 7.6)
	else: pose("sofa_02", Vector3(-3.8, 0, 8.3), PI); pose("boombox", Vector3(-9.9, Maison.mesh("wooden_crate_01").get_aabb().end.y, 8.4), PI, 0.9, false); pose("wooden_crate_01", Vector3(-9.9, 0, 8.4), 0.0); pts.canape = Vector3(-3.8, 0, 7.6)
	for i in 3: var a := StandardMaterial3D.new(); a.albedo_texture = Piece.img("affiches"); a.uv1_scale = Vector3(0.24, 1, 1); a.uv1_offset = Vector3(i * 0.25, 0, 0); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.7, 1.0); m.mesh = q; m.material_override = a; m.position = Vector3(-11.92, 1.9, 2.6 + i * 1.2); m.rotation.y = PI / 2; add_child(m)
	for x in [-9.6, -4.6]: lampe(Vector3(x, 2.9, 4.4), Color(1.0, 0.82, 0.58), 1.7, 6.5, x < -5); cyl(Vector3(x, 3.2, 4.4), 0.20, 0.2, _noir(), Basis.IDENTITY, 0.05); cyl(Vector3(x, 3.095, 4.4), 0.16, 0.01, lum(Color(1.0, 0.82, 0.58), 4.0))
	var M := ["Male_Adult_04", "Male_Adult_08", "Male_Adult_11", "Male_Adult_02", "Male_Adult_13", "Male_Adult_14"]; var P := [[Vector3(-6.6, 0, 7.8), PI * 0.8, "croise"], [Vector3(-10.4, 0, 4.0), 1.2, "phone"], [Vector3(-3.4, 0, 4.2), -1.9, "fume"], [Vector3(-6.1, 0, 4.0), 0.4, "boit"], [Vector3(-10.9, 0, 7.6), 2.2, "croise"]]
	for i in mini(Domaine.loges(), P.size()): _homme(M[i], P[i][0], P[i][1], P[i][2])
func _homme(mod: String, p: Vector3, r: float, an: String) -> void: var h := Perso.new(mod); h.equiper(null); add_child(h); gens.append({"n": h, "p": p, "r": r, "an": an, "y": r})

# ───── le labo : x de -12 à -2, z de -13 à 0
func _labo(n: int) -> void:
	if n == 0:
		for i in 3: pose("Shelf_01", Vector3(-11.6, 0, -10.5 + i * 2.4), PI / 2); pose("old_tyre", Vector3(-10.6, 0, -8.0 + i * 2.2), i, 1.0, false)
		pose("barrel_03", Vector3(-3.0, 0, -12.0), 0.2); pose("barrel_03", Vector3(-3.7, 0, -12.2), 1.1); pose("cardboard_box_01", Vector3(-6.0, 0, -12.2), 0.4); lampe(Vector3(-7, 2.8, -6.4), Color(1.0, 0.82, 0.6), 1.2, 7.0); return
	var bl := mat("carrelage", Color(0.93, 0.95, 0.96), 0.5, 0.25); if n >= 2: b(Vector3(-6.95, 0.01, -6.5), Vector3(9.8, 0.02, 12.6), bl); for q in [[Vector3(-11.92, 1.3, -6.5), Vector3(0.03, 2.6, 12.7)], [Vector3(-6.95, 1.3, -12.82), Vector3(9.8, 2.6, 0.03)], [Vector3(-6.95, 1.3, -0.15), Vector3(9.8, 2.6, 0.03)]]: b(q[0], q[1], bl)
	var pl: Material = [_bois(), _inox(), mat("", Color(0.94, 0.95, 0.96), 1, 0.15)][n - 1]; var c := Vector3(-6.6, 0, -6.2); b(c + Vector3(0, 0.88, 0), Vector3(3.6 if n > 1 else 2.2, 0.06, 1.2), pl, true); for x in [-0.42, 0.42]: for z in [-0.42, 0.42]: b(c + Vector3(x * (3.4 if n > 1 else 2.0) / 0.9, 0.43, z), Vector3(0.06, 0.86, 0.06), _fer())
	b(c + Vector3(-0.6, 0.95, 0.1), Vector3(0.30, 0.08, 0.28), _noir()); b(c + Vector3(-0.6, 1.0, 0.1), Vector3(0.24, 0.015, 0.22), _inox()); b(c + Vector3(-0.6, 0.955, 0.245), Vector3(0.13, 0.035, 0.005), lum(Color(0.3, 1.0, 0.45), 3.0))
	for i in 3 + n * 3: b(c + Vector3(0.1 + (i % 4) * 0.27, 0.945 + 0.075 * (i / 8), -0.3 + ((i / 4) % 2) * 0.34), Vector3(0.22, 0.07, 0.15), mat("", Color(0.94, 0.93, 0.90), 1, 0.4), false, 0.05 * (i % 3 - 1)); b(c + Vector3(0.1 + (i % 4) * 0.27, 0.945 + 0.075 * (i / 8), -0.3 + ((i / 4) % 2) * 0.34), Vector3(0.05, 0.073, 0.155), mat("", Color(0.45, 0.35, 0.22), 1, 0.6), false, 0.05 * (i % 3 - 1))
	for i in 2: pose("Shelf_01", Vector3(-11.6, 0, -9.5 + i * 2.2), PI / 2); for k in 5: cyl(Vector3(-11.6, 0.62 + 0.0, -10.0 + i * 2.2 + k * 0.24), 0.08, 0.2, mat("", [Color(0.10, 0.28, 0.55), Color(0.80, 0.82, 0.84), Color(0.65, 0.14, 0.10)][(i + k) % 3], 1, 0.35))
	if n >= 2:   # paillasses, hotte, frigo
		b(Vector3(-7.4, 0.45, -12.45), Vector3(7.4, 0.9, 0.68), mat("", Color(0.90, 0.92, 0.94), 1, 0.3), true); b(Vector3(-7.4, 0.92, -12.45), Vector3(7.5, 0.05, 0.74), _inox()); b(Vector3(-9.4, 2.3, -12.4), Vector3(2.0, 0.5, 0.8), _inox()); cyl(Vector3(-9.4, 3.0, -12.5), 0.18, 1.0, _inox())
		for i in 7: var x := -10.6 + i * 1.0; cyl(Vector3(x, 1.05, -12.4), 0.10, 0.2, Logis.verre()); cyl(Vector3(x, 0.99, -12.4), 0.092, 0.08, mat("", [Color(0.85, 0.88, 0.60), Color(0.60, 0.80, 0.90), Color(0.95, 0.94, 0.92)][i % 3], 1, 0.3)); cyl(Vector3(x, 1.22, -12.4), 0.035, 0.16, Logis.verre())
		b(Vector3(-2.75, 1.0, -11.9), Vector3(1.2, 2.0, 1.3), _inox(), true); b(Vector3(-3.37, 1.25, -11.9), Vector3(0.02, 1.0, 1.0), lum(Color(0.60, 0.85, 1.0), 0.9)); b(Vector3(-3.40, 1.1, -11.35), Vector3(0.04, 0.6, 0.04), _noir())
	if n == 3:   # la machine et les écrans
		_machine(Vector3(-10.6, 0, -3.4))
		for i in 2: pose("tool_cart", Vector3(-4.0, 0, -3.0 - i * 1.6), PI / 2)
	for z in [-3.4, -9.0]: b(Vector3(-6.8, 3.38, z), Vector3(3.0, 0.05, 0.3), lum(Color(0.92, 0.97, 1.0), 3.6 if n > 1 else 2.0)); lampe(Vector3(-6.8, 2.9, z), Color(0.90, 0.96, 1.0) if n > 1 else Color(1.0, 0.88, 0.7), 2.1, 7.0)
	_homme("Male_Adult_10", c + Vector3(-0.5, 0, -1.0), 0.0, "coiffe")

# ───── les trophées : x de 2 à 12, z de -13 à 1,6
func _trophees() -> void:
	var ve := mat("rideau", Color(0.36, 0.05, 0.06), 0.9, 1.0); var ma := mat("marbre_noir", Color(0.9, 0.9, 0.9), 0.5, 0.12); var T := Domaine.trophees(); var i := 0; b(Vector3(6.95, 0.01, -5.7), Vector3(9.8, 0.02, 14.2), mat("damier", Color(0.90, 0.86, 0.80), 0.5, 0.2))
	for z in 23: b(Vector3(11.80 + 0.05 * (z % 2), 1.6, -12.6 + z * 0.62), Vector3(0.10, 3.2, 0.60), ve)   # le vieux rideau de scène
	b(Vector3(11.75, 3.28, -5.7), Vector3(0.22, 0.16, 14.2), _or())
	for t in T:
		var p := Vector3(3.9 + (i % 3) * 3.0, 0, -11.4 + (i / 3) * 2.75); i += 1; b(p + Vector3(0, 0.5, 0), Vector3(0.72, 1.0, 0.72), ma, true); b(p + Vector3(0, 1.02, 0), Vector3(0.80, 0.05, 0.80), _or()); b(p + Vector3(0, 1.045, 0), Vector3(0.66, 0.02, 0.66), mat("", Color(0.05, 0.10, 0.22), 1, 1.0))
		b(p + Vector3(0, 1.42, 0), Vector3(0.70, 0.72, 0.70), Logis.verre()); for x in [-0.35, 0.35]: for z in [-0.35, 0.35]: b(p + Vector3(x, 1.42, z), Vector3(0.02, 0.74, 0.02), _or())
		b(p + Vector3(0, 1.79, 0), Vector3(0.74, 0.03, 0.74), _or()); b(p + Vector3(0, 0.80, 0.37), Vector3(0.56, 0.16, 0.012), _or() if t[1] else _fer()); texte(p + Vector3(0, 0.80, 0.378), 0.0, t[0] if t[1] else "?", 0.045 if t[1] else 0.09, Color(0.10, 0.07, 0.03) if t[1] else Color(0.6, 0.6, 0.6))
		if t[1]:
			var m := Piece.bibelot(t[2], t[3]); if m: var a := m.get_aabb(); var e: float = minf(t[4], 0.52 / maxf(a.size.x, maxf(a.size.y, a.size.z))); var q := MeshInstance3D.new(); q.mesh = m; q.scale = Vector3.ONE * e; q.position = p + Vector3(0, 1.06, 0) - Vector3(a.get_center().x, a.position.y, a.get_center().z) * e; add_child(q)
			lampe(p + Vector3(0, 1.72, 0.18), Color(1.0, 0.88, 0.66), 1.5, 1.6)
	for z in [-9.6, -2.2]: pose("Chandelier_01", Vector3(6.9, H - Maison.mesh("Chandelier_01").get_aabb().end.y, z), 0, 1, false); lampe(Vector3(6.9, 2.4, z), Color(1.0, 0.86, 0.66), 3.6, 9.0, z < -5)
	pose("marble_bust_01", Vector3(2.7, 0, 0.9), PI, 1.6); pose("horse_statue_01", Vector3(11.0, 0, 0.8), -PI / 2, 2.4); pose("sofa_03", Vector3(6.9, 0, 0.9), PI); b(Vector3(6.9, 2.1, 1.44), Vector3(2.7, 1.4, 0.05), _or()); b(Vector3(6.9, 2.1, 1.41), Vector3(2.5, 1.2, 0.05), mat("", Blason.coul(), 1, 0.8)); texte(Vector3(6.9, 1.68, 1.375), PI, Blason.nom().to_upper(), 0.20, Color(0.96, 0.88, 0.66))
	var lo := Sprite3D.new(); lo.texture = HudVille.icone(Blason.B().logo); lo.pixel_size = 0.62 / 96.0; lo.modulate = Color(0.96, 0.88, 0.66); lo.position = Vector3(6.9, 2.28, 1.37); lo.rotation.y = PI; lo.shaded = true; add_child(lo)

# ───── le bureau du patron : x de -7 à 7, z de -23,6 à -13
func _bureau(n: int) -> void:
	var z0 := -23.6
	if n == 0:
		pose("wooden_crate_01", Vector3(-5.9, 0, -22.6), 0.2); pose("covered_car" if false else "barrel_03", Vector3(5.9, 0, -22.4), 0.5); pose("dining_chair_02", Vector3(0.4, 0, -20.6), 0.4); pose("cardboard_box_01", Vector3(-4.6, 0, -22.6), 0.7); lampe(Vector3(0, 3.0, -18.4), Color(1.0, 0.82, 0.6), 1.5, 8.0); return
	b(Vector3(0, 0.01, -18.3), Vector3(13.8, 0.02, 10.4), mat("parquet", [Color(0.80, 0.68, 0.56), Color(0.70, 0.52, 0.40), Color(0.50, 0.34, 0.25)][n - 1], 0.5, 0.3)); var c := Vector3(0, 0, -20.4)
	carpette(self, c + Vector3(0, 0.02, 1.0), Vector2(6.0, 4.4), int(n < 2))
	if n == 1:   # on commence simple : étagères de récup, tableau de liège, lampadaire, canapé fatigué
		for x in [-5.2, -3.9, 3.9, 5.2]: Demeure.etagere(self, Vector3(x, 0, z0 + 0.08), 0.0, 1.25, 1.95, [["boites", "livres", "pots", "boites"], ["livres", "bocaux", "boites", "livres"]][int(x > 0)], _bois(1), 0.36)
		b(Vector3(0, 1.75, z0 + 0.09), Vector3(2.0, 1.2, 0.03), mat("", Color(0.60, 0.44, 0.28), 1, 0.95)); b(Vector3(0, 1.75, z0 + 0.08), Vector3(2.1, 1.3, 0.03), _bois(1)); for i in 9: b(Vector3(-0.8 + (i % 5) * 0.4, 2.05 - (i / 5) * 0.55 + 0.05 * (i % 2), z0 + 0.11), Vector3(0.24, 0.32, 0.004), mat("", [Color(0.94, 0.92, 0.86), Color(0.86, 0.80, 0.62), Color(0.80, 0.86, 0.90)][i % 3], 1, 0.9))
		pose("sofa_03", Vector3(-6.2, 0, -16.6), PI / 2); pose("wooden_crate_01", Vector3(-4.9, 0, -16.6), 0.1, 0.8); Demeure.lampadaire(self, Vector3(-6.3, 0, -18.2)); lampe(Vector3(-6.1, 1.6, -18.0), Color(1.0, 0.80, 0.55), 1.0, 3.2); Demeure.plante(self, Vector3(6.2, 0, -14.2), 1.4)
	if n == 1: pose("WoodenTable_03", c, 0.0); pose("dining_chair_02", c + Vector3(0, 0, -1.0), 0.0); pts.fauteuil = c + Vector3(0, 0, -0.95)
	else:   # un bureau massif
		var bo := _bois(1); var L := 2.6 if n == 2 else 3.4; b(c + Vector3(0, 0.76, 0), Vector3(L, 0.07, 1.15), bo); b(c + Vector3(0, 0.798, 0), Vector3(L - 0.5, 0.008, 0.8), mat("cuir", Color(0.10, 0.22, 0.16), 1.0, 0.5)); mur(c + Vector3(0, 0.4, 0), Vector3(L, 0.8, 1.15)); b(c + Vector3(0, 0.42, 0.48), Vector3(L - 0.2, 0.62, 0.05), bo)
		for s in [-1.0, 1.0]: b(c + Vector3(s * (L / 2 - 0.32), 0.37, 0), Vector3(0.56, 0.74, 1.02), bo); for y in 3: b(c + Vector3(s * (L / 2 - 0.32), 0.16 + y * 0.23, -0.52), Vector3(0.48, 0.19, 0.02), bo); cyl(c + Vector3(s * (L / 2 - 0.32), 0.16 + y * 0.23, -0.54), 0.018, 0.03, _or(), Basis(Vector3.RIGHT, PI / 2))
		if n == 3: for s in [-1.0, 1.0]: b(c + Vector3(s * (L / 2 - 0.02), 0.78, 0), Vector3(0.05, 0.05, 1.17), _or()); b(c + Vector3(s * (L / 4), 0.42, 0.51), Vector3(L / 2 - 0.4, 0.46, 0.012), _or())
		_fauteuil(c + Vector3(0, 0, -1.05), n); pts.fauteuil = c + Vector3(0, 0, -1.0)
	var tx := 0.52 if n < 2 else 0.95; var ty := 0.832 if n < 2 else 0.80   # la petite table du début, puis le bureau massif
	poser("lieux", "telephone", c + Vector3(tx - 0.1 if n >= 2 else 0.24, ty, -0.05), PI, 1.0); pose("desk_lamp_arm_01", c + Vector3(-tx, ty, -0.12), 0.5, 0.8, false); pose("m:champagne", c + Vector3(0.45, ty, 0.25 if n >= 2 else 0.18), 0.0, 1.0, false); pose("m:bout2", c + Vector3(0.62 if n >= 2 else 0.58, ty, 0.10), 0.0, 1.0, false); Demeure.coupe(self, c + Vector3(-0.45, 0.80, 0.42)); for i in n * 2: poser("objets", "liasse", c + Vector3(-0.45 + 0.17 * (i % 3), (0.84 if n < 2 else 0.81) + 0.03 * (i / 3), 0.15), 0.2 * i, 1.0)
	for s in [-1.0, 1.0]: pose("dining_chair_02" if n == 1 else ("ArmChair_01" if n == 3 else "modern_arm_chair_01"), c + Vector3(s * 1.0, 0, 2.0), PI + s * 0.25)
	pts.bureau = c + Vector3(0, 0, 1.5)
	if n >= 2:
		_boiseries(z0, n)
		pose("Sofa_01" if n == 3 else "sofa_03", Vector3(-6.2, 0, -16.6), PI / 2); pose("CoffeeTable_01", Vector3(-4.9, 0, -16.6), PI / 2); for q in [["cocaine", 0.12], ["ecstasy", -0.36]]: Plateau.servir(self, q[0], Vector3(-4.9, Maison.mesh("CoffeeTable_01").get_aabb().end.y, -16.6 + q[1]), PI / 2)
		pose("chinese_cabinet" if n == 3 else "modern_wooden_cabinet", Vector3(6.5, 0, -17.2), -PI / 2)
		b(Vector3(0, 2.35, z0 + 0.09), Vector3(2.3, 1.7, 0.06), _or()); b(Vector3(0, 2.35, z0 + 0.12), Vector3(2.1, 1.5, 0.05), mat("", Blason.coul(), 1, 0.8)); var lo := Sprite3D.new(); lo.texture = HudVille.icone(Blason.B().logo); lo.pixel_size = 1.0 / 96.0; lo.modulate = Color(0.96, 0.88, 0.66); lo.shaded = true; lo.position = Vector3(0, 2.36, z0 + 0.16); add_child(lo)
		b(Vector3(0, 3.32, z0 + 0.2), Vector3(1.0, 0.04, 0.10), _or()); lampe(Vector3(0, 3.1, z0 + 0.7), Color(1.0, 0.82, 0.55), 1.4, 3.0); pose("vintage_grandfather_clock_01", Vector3(6.6, 0, -14.6), -PI / 2)
	if n == 3:
		for x in [-2.6, 2.6]: pose("marble_bust_01", _socle_(Vector3(x, 0, z0 + 0.6)), 0.0, 1.1, false); pose("fancy_picture_frame_01", Vector3(x * 1.1 * 0 + (-6.92 if x < 0 else 6.92), 2.12, -19.6), PI / 2 if x < 0 else -PI / 2, 1.75, false); pose("potted_plant_04", Vector3(x * 2.4, 0, -13.7), 0.4, 3.6, false)
		var co := Vector3(-6.1, 0, -20.6); poser("lieux", "coffre3", co, PI / 2); poser("lieux", "coffre3_porte", co, PI / 2); mur(co + Vector3(0, 0.8, 0), Vector3(0.9, 1.6, 0.9)); pose("Chandelier_01", Vector3(0, 4.0 - Maison.mesh("Chandelier_01").get_aabb().end.y * 1.3, -17.6), 0, 1.3, false)
		_homme("Business_Male_03", Vector3(-1.9, 0, -13.8), 0.0, "croise"); _homme("Business_Male_06", Vector3(1.9, 0, -13.8), 0.0, "croise")
	lampe(Vector3(0, 3.0, -17.8), Color(1.0, 0.80, 0.54), 2.4, 8.0, true); lampe(c + Vector3(-0.9, 1.3, 0), Color(1.0, 0.76, 0.46), 1.0, 2.6)
## les murs du patron : lambris bas, moulures, bibliothèque pleine de chaque côté du blason, coin salon et bar
func _boiseries(z0: float, n: int) -> void:
	var bo := mat("boiserie", Color(0.46, 0.31, 0.21) if n == 3 else Color(0.62, 0.46, 0.34), 0.9, 0.42); var li := _bois(1); var X := 6.94; var zf := -13.15; var zc := (z0 + zf) / 2
	for s in [-1.0, 1.0]:
		b(Vector3(s * (X - 0.02), 0.58, zc), Vector3(0.04, 0.96, zf - z0), bo); b(Vector3(s * (X - 0.03), 1.08, zc), Vector3(0.07, 0.05, zf - z0), li); b(Vector3(s * (X - 0.03), 0.07, zc), Vector3(0.06, 0.14, zf - z0), li); b(Vector3(s * (X - 0.04), 3.90, zc), Vector3(0.10, 0.14, zf - z0), li)
		for q in [[-22.4, 1.3], [-19.6, 1.3], [-17.2, 1.3]]:   # les panneaux de moulure, puis leur tableau
			for y in [1.36, 3.56]: b(Vector3(s * (X - 0.012), y, q[0]), Vector3(0.024, 0.03, q[1] * 1.5), _or())
			for z in [-0.5, 0.5]: b(Vector3(s * (X - 0.012), 2.46, q[0] + z * q[1] * 1.5), Vector3(0.024, 2.2, 0.03), _or())
		for k in 3:   # la bibliothèque : trois travées, corniche et lumière sous la tablette haute
			var x: float = s * (2.24 + k * 1.52); var qs := [["boites", "livres", "livres", "livres", "vases", "livres"], ["livres", "disques", "flacons", "livres", "livres", "livres"], ["boites", "livres", "vases", "livres", "livres", "livres"]]
			Demeure.etagere(self, Vector3(x, 0, z0 + 0.06), 0.0, 1.48, 3.30, qs[(k + int(s > 0)) % 3], li, 0.36); b(Vector3(x, 3.24, z0 + 0.40), Vector3(1.36, 0.012, 0.02), lum(Color(1.0, 0.82, 0.56), 2.6))
		b(Vector3(s * 3.76, 3.42, z0 + 0.24), Vector3(4.70, 0.16, 0.48), li); b(Vector3(s * 3.76, 3.90, z0 + 0.05), Vector3(6.3, 0.14, 0.10), li); lampe(Vector3(s * 3.8, 2.6, z0 + 1.5), Color(1.0, 0.80, 0.55), 0.9, 3.6)
	b(Vector3(0, 0.58, z0 + 0.04), Vector3(2.9, 0.96, 0.04), bo); b(Vector3(0, 1.08, z0 + 0.05), Vector3(2.9, 0.05, 0.07), li)
	# le coin salon : tapis, fauteuils face au canapé, lampadaire
	carpette(self, Vector3(-4.9, 0.02, -16.6), Vector2(3.0, 3.4), 1); for i in 2: _objet_(Vector3(-3.55, 0, -17.25 + i * 1.3), -PI / 2 + (0.12 - 0.24 * i), n)
	Demeure.lampadaire(self, Vector3(-6.45, 0, -18.25)); lampe(Vector3(-6.2, 1.6, -18.1), Color(1.0, 0.80, 0.55), 1.0, 3.2)
	# le bar : comptoir bas de marbre, bouteilles, verres, deux tabourets
	var c := Vector3(5.2, 0, -16.6); b(c + Vector3(0, 0.54, 0), Vector3(0.56, 1.06, 2.5), bo, true); b(c + Vector3(0, 1.09, 0), Vector3(0.72, 0.05, 2.66), mat("marbre_noir", Color(0.62, 0.60, 0.60), 0.8, 0.12)); b(c + Vector3(-0.29, 0.10, 0), Vector3(0.02, 0.05, 2.4), _or())
	for i in 7: pose("m:bout%d" % i, c + Vector3(0.14 - 0.08 * (i % 2), 1.115, -1.05 + i * 0.16), i * 0.9, 1.0, false); Materiel.semer(self, "verre_w", range(8).map(func(i): return Transform3D(Basis.IDENTITY, c + Vector3(0.10 - 0.10 * (i % 2), 1.115, 0.45 + (i / 2) * 0.11))))
	for i in 2: var q := c + Vector3(-0.72, 0, -0.55 + i * 1.1); cyl(q + Vector3(0, 0.02, 0), 0.20, 0.03, _or()); cyl(q + Vector3(0, 0.38, 0), 0.025, 0.72, _or()); cyl(q + Vector3(0, 0.28, 0), 0.15, 0.02, _or()); cyl(q + Vector3(0, 0.77, 0), 0.19, 0.09, mat("cuir", Color(0.30, 0.08, 0.06), 1.0, 0.4)); mur(q + Vector3(0, 0.4, 0), Vector3(0.36, 0.8, 0.36))
	for i in 2: cyl(c + Vector3(-0.05, 3.1, -0.6 + i * 1.2), 0.006, 1.7, _noir()); cyl(c + Vector3(-0.05, 2.22, -0.6 + i * 1.2), 0.14, 0.18, _noir(), Basis.IDENTITY, 0.05); cyl(c + Vector3(-0.05, 2.14, -0.6 + i * 1.2), 0.10, 0.01, lum(Color(1.0, 0.80, 0.54), 4.0))
	lampe(c + Vector3(-0.1, 1.95, 0), Color(1.0, 0.80, 0.54), 1.1, 3.4)
func _objet_(p: Vector3, r: float, n: int) -> void: pose("ArmChair_01" if n == 3 else "modern_arm_chair_01", p, r)
func _socle_(p: Vector3) -> Vector3: b(p + Vector3(0, 0.5, 0), Vector3(0.38, 1.0, 0.38), mat("marbre_noir", Color(0.9, 0.9, 0.9), 0.6, 0.15), true); return p + Vector3(0, 1.0, 0)
func _fauteuil(p: Vector3, n: int) -> void:   # il regarde vers la porte (+z)
	var cu := mat("cuir", Color(0.34, 0.08, 0.06) if n == 3 else Color(0.12, 0.09, 0.08), 1.0, 0.35); b(p + Vector3(0, 0.44, 0), Vector3(0.66, 0.16, 0.62), cu); b(p + Vector3(0, 0.92, -0.30), Vector3(0.70, 0.95, 0.16), cu); for s in [-0.36, 0.36]: b(p + Vector3(s, 0.66, 0), Vector3(0.10, 0.10, 0.56), cu); b(p + Vector3(s, 0.55, 0.2), Vector3(0.05, 0.2, 0.05), _or())
	for i in 4: for j in 2: cyl(p + Vector3(-0.2 + i * 0.13, 0.9 + j * 0.24, -0.215), 0.014, 0.01, _or(), Basis(Vector3.RIGHT, PI / 2))
	cyl(p + Vector3(0, 0.2, 0), 0.05, 0.36, _or()); for i in 5: b(p + Vector3(sin(i * TAU / 5) * 0.17, 0.05, cos(i * TAU / 5) * 0.17), Vector3(0.05, 0.05, 0.34), _noir(), false, i * TAU / 5)
func _process(dt: float) -> void:
	_im += 1; _t += dt; if _im == 4: for q in [[Vector3(0, 1.75, -2), Vector3(3.9, 3.7, 22)], [Vector3(-7, 1.75, 4.5), Vector3(10.2, 3.7, 9.2)], [Vector3(-7, 1.75, -6.5), Vector3(10.2, 3.7, 13.2)], [Vector3(7, 1.75, -5.7), Vector3(10.2, 3.7, 14.8)], [Vector3(0, 2, -18.3), Vector3(14.2, 4.2, 10.8)]]: sonde(q[0], q[1], Color(1.0, 0.94, 0.87), 0.5)
	var cam := get_viewport().get_camera_3d(); var c := cam.global_position - o if cam else Vector3.ZERO
	for q in gens:
		var d := Vector2(c.x - q.p.x, c.z - q.p.z); var pres := d.length() < 2.8; q.y = lerp_angle(q.y, atan2(d.x, d.y) if pres and q.an != "coiffe" else q.r + 0.2 * sin(_t * 0.4 + q.p.z), 1 - exp(-dt * 5)); q.n.vivre({"x": q.p.x, "y": 0.0, "z": q.p.z, "yaw": q.y, "an": q.an, "mv": 0.0}, dt, false)
## la machine du labo : châssis, vantaux, tableau de commande, cuve de verre, tuyaux et pieds
func _machine(p: Vector3) -> void:
	var tole := mat("metal", Color(1.05, 1.08, 1.10), 0.5, 0.34, 0.35); var nr := _noir(); var ix := _inox(); mur(p + Vector3(0, 0.95, 0), Vector3(1.5, 1.9, 2.4))
	b(p + Vector3(0, 0.98, 0), Vector3(1.42, 1.72, 2.34), tole); for x in [-0.6, 0.6]: for z in [-1.05, 1.05]: cyl(p + Vector3(x, 0.06, z), 0.05, 0.12, nr)
	b(p + Vector3(0, 1.86, 0), Vector3(1.48, 0.05, 2.40), ix); b(p + Vector3(0, 0.14, 0), Vector3(1.48, 0.06, 2.40), nr)
	for z in [-0.58, 0.58]:   # deux vantaux et leurs poignées
		b(p + Vector3(0.718, 0.50, z), Vector3(0.022, 0.60, 1.08), ix); b(p + Vector3(0.745, 0.50, z * 0.24), Vector3(0.03, 0.26, 0.025), nr); for y in 5: b(p + Vector3(0.732, 0.32 + y * 0.045, z * 1.25), Vector3(0.008, 0.014, 0.44), nr)
	b(p + Vector3(0.72, 1.32, 0.42), Vector3(0.05, 0.62, 1.16), nr); cyl(p + Vector3(0.72, 1.32, 0.42), 0.27, 1.02, Logis.verre(), Basis(Vector3.RIGHT, PI / 2));   # la cuve, couchée derrière son cadre
	cyl(p + Vector3(0.70, 1.25, 0.42), 0.19, 0.98, mat("", Color(0.62, 0.82, 0.86), 1, 0.12), Basis(Vector3.RIGHT, PI / 2)); for s in [-1.0, 1.0]: cyl(p + Vector3(0.72, 1.32, 0.42 + s * 0.52), 0.29, 0.05, ix, Basis(Vector3.RIGHT, PI / 2))
	b(p + Vector3(0.735, 1.36, -0.68), Vector3(0.05, 0.50, 0.72), nr); b(p + Vector3(0.764, 1.44, -0.68), Vector3(0.008, 0.28, 0.60), lum(Color(0.16, 0.42, 0.56), 0.9))
	for k in 9: b(p + Vector3(0.770, 1.35 + 0.02 * ((k * 5) % 7) / 2.0, -0.92 + k * 0.06), Vector3(0.004, 0.04 + 0.022 * ((k * 5) % 7), 0.03), lum(Color(0.45, 1.0, 0.75), 1.4))
	for k in 5: cyl(p + Vector3(0.768, 1.19, -0.92 + k * 0.12), 0.022, 0.02, lum([Color(0.3, 1.0, 0.4), Color(1.0, 0.8, 0.2), Color(1.0, 0.25, 0.2), Color(0.8, 0.85, 0.9), Color(0.8, 0.85, 0.9)][k], 1.6 if k < 3 else 0.2), Basis(Vector3.BACK, PI / 2))
	for z in [-0.7, 0.0, 0.7]:   # les tuyaux qui montent au plafond
		cyl(p + Vector3(-0.35, 2.60, z), 0.055, 1.5, ix); cyl(p + Vector3(-0.35, 1.93, z), 0.085, 0.10, nr)
	cyl(p + Vector3(0.2, 2.05, 0.7), 0.16, 0.34, ix); cyl(p + Vector3(0.2, 2.24, 0.7), 0.10, 0.06, nr); cyl(p + Vector3(0.2, 2.02, -0.5), 0.07, 0.06, mat("", Color(0.94, 0.94, 0.92), 1, 0.3)); cyl(p + Vector3(0.2, 1.95, -0.5), 0.03, 0.14, ix)
