class_name Clubhouse extends Maison
## L'intérieur du clubhouse : hall, grand salon et son bar, restaurant, six suites où dorment les membres, boutique, bureau du directeur, vestiaire, salle des coffres.
## Ici, seulement ce qui se voit et où sont les choses. Ce qui s'y passe (gardien, regards, clés) est dans Membres.
const HC := 3.5
const C0 := 0.0                # le couloir, de C0 à C1
const C1 := 2.2
const SUITES := ["Amen Corner", "Le Birdie", "Sainte-Anne", "Le Fairway", "L’Albatros", "La Pinède"]
var pts := {}
var grille := AStarGrid2D.new()
var postes: Array = []         # le personnel et les membres éveillés, le jour : [rôle, position, cap, pose]
var ronde := [Vector3(-2, 0, 5.5), Vector3(-2, 0, 1.1), Vector3(-30, 0, 1.1), Vector3(-2, 0, 1.1), Vector3(-1.2, 0, -2.0), Vector3(5.9, 0, -9.2), Vector3(7.4, 0, -1.6), Vector3(7.4, 0, 1.1), Vector3(30.4, 0, 1.1), Vector3(5, 0, 1.1)]
var porte_c: Node3D            # la porte de la salle des coffres
var _mur_c: CollisionShape3D
var feu: Array = []
var _t := 0.0

static func ouvert() -> bool: var h: float = Empire.V().heure; return h >= 8.0 and h < 20.0

func _golf() -> void:
	W = 64.0; P = 24.0; riche = 2; entree = Vector3(0, 0, P / 2 - 1.6); sortie = Vector3(0, 0, P / 2 - 0.2); alarme = not ouvert(); g.seed = 9031
	env.ambient_light_energy = lerpf(0.70, 0.34, nuit); env.ambient_light_color = Color(1.0, 0.95, 0.88).lerp(Color(0.86, 0.84, 0.92), nuit); env.tonemap_exposure = 1.05
	_coque(); _hall(); _salon(); _resto(); _boutique(); _direction(); _vestiaire(); _coffres()
	for i in 6: _suite(i)
	_plafonds()
# ───── matières et petits outils
static func _vif(c: Color, k: float) -> Color: return Color(c.r * k, c.g * k, c.b * k)   # les images de bois et de tissu sont sombres
func lampe(p: Vector3, c := Color(1, 0.84, 0.64), f := 1.6, ray := 6.0, ombre := false) -> OmniLight3D: return super.lampe(p, c, f * 2.0, ray * 1.25, ombre)
func _bois(c := Color(0.42, 0.27, 0.17)) -> Material: return mat("boiserie", _vif(c, 2.3), 0.4, 0.42)
func _plein(c := Color(0.36, 0.23, 0.15)) -> Material: return mat("bois", _vif(c, 2.0), 0.7, 0.38)
func _or() -> Material: return mat("", Color(0.80, 0.63, 0.34), 1, 0.28, 0.9)
func _blanc() -> Material: return mat("platre", Color(0.90, 0.87, 0.80), 0.4)
func _vert() -> Material: return mat("papier_peint", Color(0.62, 0.86, 0.70), 0.5)
func _cuir(c := Color(0.36, 0.17, 0.10)) -> Material: return mat("cuir", _vif(c, 2.2), 1.2, 0.45)
func plante(p: Vector3, h := 1.6, t := 0) -> void:
	cyl(p + Vector3(0, 0.24, 0), 0.18, 0.48, mat("", Color(0.90, 0.89, 0.85), 1, 0.35), Basis.IDENTITY, 0.25); mur(p + Vector3(0, 0.6, 0), Vector3(0.45, 1.2, 0.45)); var i := MeshInstance3D.new(); i.mesh = Ecrin.plante(t); i.material_override = Ecrin.feuille_mat(); i.position = p + Vector3(0, 0.44, 0); i.rotation.y = p.x * 3.0; i.scale = Vector3.ONE * maxf(0.6, h - 0.4); add_child(i)
func lustre(p: Vector3, r := 0.9) -> void:   # une couronne de laiton et ses bougies électriques
	cyl(p + Vector3(0, 0.55, 0), 0.015, 1.1, _or()); for i in 16: var a := i * TAU / 16; var B := Basis(Vector3.UP, a); b(p + B * Vector3(0, 0, r), Vector3(r * 0.41, 0.05, 0.05), _or(), false, a); if i % 2 == 0: cyl(p + B * Vector3(0, 0.10, r), 0.022, 0.16, mat("", Color(0.95, 0.93, 0.86))); b(p + B * Vector3(0, 0.22, r), Vector3(0.035, 0.08, 0.035), lum(Color(1, 0.84, 0.58), 5.0)); b(p + B * Vector3(0, 0.02, r / 2), Vector3(0.02, 0.02, r), _or(), false, a)
	lampe(p + Vector3(0, -0.2, 0), Color(1, 0.84, 0.62), lerpf(1.5, 1.05, nuit), 9.0, true)
func plaque(p: Vector3, r: float, t: String, h := 0.14) -> void: var w := t.length() * h * 0.62 + 0.2; b(p, Vector3(w, h * 2.0, 0.02), mat("", Color(0.05, 0.13, 0.09), 1, 0.35), false, r); b(p - Basis(Vector3.UP, r) * Vector3(0, 0, 0.006), Vector3(w + 0.05, h * 2.0 + 0.05, 0.02), _or(), false, r); texte(p + Basis(Vector3.UP, r) * Vector3(0, 0, 0.014), r, t, h, Color(0.95, 0.84, 0.56))
func prendre_a(p: Vector3, n: String, q: Dictionary, cash := 0.0, dur := 2.2, bruit := 8.0, type := "tiroir") -> void: butins.append({"p": p, "n": n, "obj": q, "cash": cash, "dur": dur, "bruit": bruit, "type": type})
func fauteuil(p: Vector3, r: float) -> void:   # un club anglais, en cuir
	var B := Basis(Vector3.UP, r); var c := _cuir(); b(p + Vector3(0, 0.24, 0), Vector3(0.78, 0.30, 0.76), c, false, r); b(p + B * Vector3(0, 0.44, 0.05), Vector3(0.52, 0.14, 0.62), c, false, r); b(p + B * Vector3(0, 0.62, -0.32), Vector3(0.78, 0.62, 0.18), c, false, r); for s in [-1.0, 1.0]: b(p + B * Vector3(s * 0.33, 0.47, 0.03), Vector3(0.15, 0.22, 0.72), c, false, r); cyl(p + B * Vector3(s * 0.33, 0.58, 0.03), 0.085, 0.72, c, B * Basis(Vector3.RIGHT, PI / 2)); for z in [-0.3, 0.3]: cyl(p + B * Vector3(s * 0.32, 0.05, z), 0.03, 0.10, _plein())
	mur(p + Vector3(0, 0.45, 0), Vector3(0.8, 0.9, 0.8), r)
func sac_clubs(p: Vector3, r: float, c: Color, vole := true) -> void:
	var B := Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, -0.13); var n := Node3D.new(); add_child(n); n.position = p; n.basis = B; var L := Places.Lot.new(); var m := mat("", c, 1, 0.45); var no := mat("", Color(0.04, 0.04, 0.045), 1, 0.5); var ac := mat("", Color(0.78, 0.79, 0.81), 1, 0.2, 0.9)
	L.cyl(Vector3(0, 0.42, 0), 0.12, 0.84, m, Basis.IDENTITY, 0.135, 18); L.cyl(Vector3(0, 0.86, 0), 0.145, 0.06, no, Basis.IDENTITY, -1, 18); L.cyl(Vector3(0, 0.03, 0), 0.13, 0.06, no, Basis.IDENTITY, -1, 18); L.b(Vector3(0, 0.36, 0.13), Vector3(0.17, 0.34, 0.09), m); L.b(Vector3(0, 0.66, 0.12), Vector3(0.14, 0.16, 0.05), m); L.b(Vector3(0.14, 0.50, 0.0), Vector3(0.02, 0.60, 0.05), no)
	for i in 8: var a := i * TAU / 8; var e := Vector3(cos(a) * 0.08, 1.06 + 0.05 * (i % 3), sin(a) * 0.08); L.cyl(e - Vector3(0, 0.10, 0), 0.006, 0.34, ac); L.b(e + Vector3(0.02, 0.09, 0), Vector3(0.10, 0.06, 0.07) if i % 3 == 0 else Vector3(0.075, 0.055, 0.02), no if i % 3 == 0 else ac)
	var i := MeshInstance3D.new(); i.mesh = L.mesh(); n.add_child(i); if vole: butins.append({"p": p + Vector3(0, 0.6, 0), "n": "Prendre : clubs de golf de luxe", "obj": {"clubs": 1}, "cash": 0.0, "dur": 0.8, "bruit": 6, "type": "objet", "noeud": n})
func coupe(p: Vector3, h := 0.34, vole := true) -> void:   # un trophée à deux anses
	var n := Node3D.new(); add_child(n); n.position = p; var L := Places.Lot.new(); var ar := mat("", Color(0.86, 0.86, 0.84), 1, 0.14, 1.0) if int(p.x * 10) % 3 else mat("", Color(0.90, 0.72, 0.36), 1, 0.16, 1.0); var so := _plein(Color(0.16, 0.10, 0.07))
	L.b(Vector3(0, h * 0.10, 0), Vector3(h * 0.5, h * 0.2, h * 0.5), so); L.cyl(Vector3(0, h * 0.28, 0), h * 0.16, h * 0.16, ar, Basis.IDENTITY, h * 0.05, 20); L.cyl(Vector3(0, h * 0.50, 0), h * 0.07, h * 0.30, ar, Basis.IDENTITY, h * 0.24, 20); L.cyl(Vector3(0, h * 0.80, 0), h * 0.24, h * 0.34, ar, Basis.IDENTITY, h * 0.28, 20)
	for s in [-1.0, 1.0]: for i in 5: var a := -PI / 2 + i * PI / 4; L.b(Vector3(s * (h * 0.26 + h * 0.13 * cos(a)), h * (0.80 + 0.14 * sin(a)), 0), Vector3(h * 0.05, h * 0.12, h * 0.05), ar, Basis(Vector3.BACK, s * a))
	var i := MeshInstance3D.new(); i.mesh = L.mesh(); n.add_child(i); if vole: butins.append({"p": p + Vector3(0, 0.1, 0), "n": "Prendre : trophée en argent", "obj": {"trophee": 1}, "cash": 0.0, "dur": 0.6, "bruit": 5, "type": "objet", "noeud": n})
func bouteilles(p: Vector3, r: float, n: int, long: float) -> void:
	var d := Basis(Vector3.UP, r) * Vector3(long / n, 0, 0); flacons(p - d * (n - 1) / 2.0, d, n)
func porte_ouverte(x: float, z: float, s: float) -> void:   # une porte du couloir : cadre et battant ouvert vers la pièce, du côté s
	var c := _plein(Color(0.50, 0.33, 0.21)); for k in [-1.0, 1.0]: b(Vector3(x + k * 0.56, 1.10, z), Vector3(0.10, 2.2, 0.20), c)
	b(Vector3(x, 2.24, z), Vector3(1.24, 0.10, 0.20), c); Porte.poser(self, Vector3(x, 0, z), 0.0 if s > 0 else PI, 1.02, 2.18, Color(0.50, 0.33, 0.21), "bois", s < 0)

# ───── les murs
func _coque() -> void:
	var x := W / 2; var z := P / 2; var bl := _blanc(); var ve := _vert(); var bo := _bois()
	for q in [[Vector2(-x, z), Vector2(x, z)], [Vector2(-x, -z), Vector2(x, -z)], [Vector2(-x, -z), Vector2(-x, z)], [Vector2(x, -z), Vector2(x, z)]]: cloison(q[0], q[1], 0, HC, bl)
	# le couloir : plein devant les chambres et les bureaux, grand ouvert entre le hall et le salon
	var D0 := []; var D1 := []; for i in 3: D0.append([3.5 + 7.0 * i, 1.1, 2.2]); D1.append([3.5 + 7.0 * i, 1.1, 2.2])
	cloison(Vector2(-x, C0), Vector2(-11, C0), 0, HC, ve, D0); cloison(Vector2(-x, C1), Vector2(-11, C1), 0, HC, ve, D1); cloison(Vector2(-11, C0), Vector2(9, C0), 0, HC, bo, [[5.0, 5.6, 2.75], [14.0, 5.6, 2.75]]); cloison(Vector2(-11, C1), Vector2(9, C1), 0, HC, bo, [[9.0, 11.0, 2.75]])
	cloison(Vector2(9, C0), Vector2(x, C0), 0, HC, ve, [[4.0, 2.4, 2.5], [18.5, 1.1, 2.2]]); cloison(Vector2(9, C1), Vector2(x, C1), 0, HC, ve, [[4.5, 2.0, 2.4], [12.8, 1.1, 2.2], [20.0, 1.1, 2.2]])
	for q in [[-25.0, 0], [-18.0, 0], [-11.0, 0], [9.0, 0], [18.0, 1], [25.5, 1], [22.0, 2]]:
		if q[1] != 2: cloison(Vector2(q[0], C1), Vector2(q[0], z), 0, HC, bl)
		if q[1] != 1: cloison(Vector2(q[0], -z), Vector2(q[0], C0), 0, HC, bl)
	for i in 3: porte_ouverte(-28.5 + i * 7.0, C0, -1.0); porte_ouverte(-28.5 + i * 7.0, C1, 1.0)
	porte_ouverte(21.8, C1, 1.0); porte_ouverte(29.0, C1, 1.0)
	b(Vector3(0, -0.05, (C0 + C1) / 2), Vector3(W, 0.1, C1 - C0), mat("parquet", Color(1.05, 0.82, 0.61), 0.45, 0.4)); b(Vector3(-21.5, 0.012, 1.1), Vector3(20.6, 0.02, 1.3), mat("moquette", Color(0.48, 0.92, 0.68), 0.7, 1.0)); b(Vector3(20.5, 0.012, 1.1), Vector3(22.4, 0.02, 1.3), mat("moquette", Color(0.48, 0.92, 0.68), 0.7, 1.0))
	for i in 10:   # soubassements, appliques, gravures
		var u: float = [-31.0, -25.0, -18.0, -11.6, 9.8, 17.0, 18.3, 24.6, 26.6, 31.2][i]; for s in [-1.0, 1.0]: applique(Vector3(u, 1.85, 1.1 - s * 1.0), Vector3(0, 0, s))
	for s in [-1.0, 1.0]: for q in [[-32.0, -29.1], [-27.9, -22.1], [-20.9, -15.1], [-13.9, -11.0]]: b(Vector3((q[0] + q[1]) / 2, 0.5, 1.1 - s * 1.02), Vector3(q[1] - q[0], 1.0, 0.03), _bois(Color(0.80, 0.76, 0.68)))
	for i in 6: plaque(Vector3(-27.45 + (i % 3) * 7.0, 1.62, 0.075 if i >= 3 else 2.125), 0.0 if i >= 3 else PI, SUITES[i], 0.09)
	for q in [[14.9, 2.125, PI, "BOUTIQUE"], [23.0, 2.125, PI, "DIRECTION"], [30.2, 2.125, PI, "VESTIAIRE"], [15.2, 0.075, 0.0, "RESTAURANT"], [28.9, 0.075, 0.0, "COFFRES DES MEMBRES"]]: plaque(Vector3(q[0], 2.75 if q[3] in ["BOUTIQUE", "RESTAURANT"] else 1.62, q[1]), q[2], q[3], 0.10)
	for i in 6: _tableau(Vector3([-25.0, -18.0, -25.0, -18.0, 18.0, 20.0][i], 1.75, [0.08, 0.08, 2.12, 2.12, 0.08, 0.08][i]), [0.0, 0.0, PI, PI, 0.0, 0.0][i], 2 if i in [1, 4] else -1)
func _plafonds() -> void:
	var pl := mat("plafond", Color(0.95, 0.94, 0.90), 0.3); b(Vector3(0, HC + 0.05, 0), Vector3(W, 0.1, P), pl); var mo := mat("", Color(0.93, 0.91, 0.86), 1, 0.6)
	for q in [[-1.0, 7.1, 20.0, 9.8], [-1.0, -6.0, 20.0, 12.0], [15.5, -6.0, 13.0, 12.0], [13.5, 7.1, 9.0, 9.8]]:   # caissons du hall, du salon, du restaurant
		for i in 4: b(Vector3(q[0], HC - 0.07, q[1] - q[3] / 2 + q[3] * (i + 0.5) / 4), Vector3(q[2] - 0.1, 0.14, 0.18), mo)
		for i in 5: b(Vector3(q[0] - q[2] / 2 + q[2] * (i + 0.5) / 5, HC - 0.07, q[1]), Vector3(0.18, 0.14, q[3] - 0.1), mo)
	for i in 7: var x := -29.0 + i * 3.4 if i < 5 else 14.0 + (i - 5) * 11.0; lampe(Vector3(x, 2.7, 1.1), Color(1, 0.80, 0.56), lerpf(0.9, 0.55, nuit), 5.5)

# ───── le hall : réception, vitrine des trophées, salons d'attente
func _hall() -> void:
	b(Vector3(-1, -0.05, 7.1), Vector3(20, 0.1, 9.8), mat("marbre", Color(0.92, 0.90, 0.86), 0.35, 0.16)); b(Vector3(0, 0.006, 7.0), Vector3(2.6, 0.012, 9.0), mat("moquette", Color(0.40, 0.84, 0.60), 0.7, 1.0)); for s in [-1.0, 1.0]: b(Vector3(s * 1.34, 0.008, 7.0), Vector3(0.06, 0.014, 9.0), _or())
	for q in [[-11.0, PI / 2], [9.0, -PI / 2]]: var B := Basis(Vector3.UP, q[1]); b(Vector3(q[0], 0.55, 7.1) + B * Vector3(0, 0, 0.08), Vector3(9.8, 1.1, 0.03), _bois(), false, q[1]); b(Vector3(q[0], 1.12, 7.1) + B * Vector3(0, 0, 0.09), Vector3(9.8, 0.05, 0.06), _plein(), false, q[1])
	for x in [-8.8, -4.0, 4.0, 7.0]: _fenetre(Vector3(x, 1.75, P / 2 - 0.09), PI, 1.5, 2.1)
	# la réception
	var c := Vector3(-7.4, 0, 6.6); b(c + Vector3(0, 0.55, 0), Vector3(0.75, 1.10, 4.2), _plein(), true); b(c + Vector3(0.05, 1.13, 0), Vector3(1.0, 0.06, 4.5), mat("marbre_noir", Color(0.8, 0.8, 0.8), 0.6, 0.12)); b(c + Vector3(0.385, 0.62, 0), Vector3(0.02, 0.7, 3.9), _bois(Color(0.55, 0.36, 0.23))); b(c + Vector3(0.40, 0.12, 0), Vector3(0.02, 0.04, 4.2), lum(Color(1, 0.82, 0.56), 1.6)); texte(c + Vector3(0.402, 0.66, 0), PI / 2, "RÉCEPTION", 0.20, Color(0.95, 0.82, 0.50))
	pose("classic_laptop", c + Vector3(-0.10, 1.16, 0.9), -PI / 2, 0.8, false); pose("brass_vase_01", c + Vector3(0.1, 1.16, -1.7), 0, 0.7, false); prendre_a(c + Vector3(-0.5, 0.8, -0.4), "Forcer la caisse de la réception", {"devises": 1}, 2400.0, 3.2, 14)
	postes.append(["accueil", c + Vector3(-0.95, 0, 0.4), PI / 2, ""])
	# derrière : le tableau des clés des voitures du parking
	var k := Vector3(-10.9, 1.75, 6.6); b(k, Vector3(0.06, 1.0, 1.9), _plein(Color(0.22, 0.14, 0.09))); b(k + Vector3(0.03, 0, 0), Vector3(0.02, 0.88, 1.78), mat("moquette", Color(0.24, 0.56, 0.40), 0.8, 1.0)); texte(k + Vector3(0.05, 0.62, 0), PI / 2, "VOITURIER", 0.13, Color(0.95, 0.82, 0.50))
	for i in 10: var q := k + Vector3(0.06, 0.24 - 0.42 * (i / 5), -0.66 + (i % 5) * 0.33); cyl(q, 0.012, 0.05, _or(), Basis(Vector3.BACK, PI / 2)); b(q + Vector3(0.01, -0.11, 0), Vector3(0.018, 0.10, 0.045), mat("", [Color(0.05, 0.05, 0.05), Color(0.5, 0.05, 0.05), Color(0.7, 0.7, 0.72)][i % 3], 1, 0.3)); b(q + Vector3(0.01, -0.20, 0), Vector3(0.012, 0.07, 0.02), mat("", Color(0.75, 0.76, 0.78), 1, 0.2, 0.9))
	pts.cles = Vector3(-10.3, 0, 6.6)
	# les salons d'attente et la vitrine
	carpette(self, Vector3(5.6, 0.004, 8.4), Vector2(4.8, 3.4)); var so := _dos("sofa_03", Vector3(8.85, 0, 8.4), -PI / 2); fauteuil(Vector3(4.0, 0, 7.6), PI / 2 + 0.2); fauteuil(Vector3(4.0, 0, 9.3), PI / 2 - 0.2); pose("CoffeeTable_01", Vector3(5.9, 0, 8.4), PI / 2); pose("ceramic_vase_01", Vector3(5.9, 0.52, 8.4), 0, 1, false)
	_dos("vintage_grandfather_clock_01", Vector3(8.9, 0, 11.0), -PI / 2); plante(Vector3(8.3, 0, 3.0), 2.3, 0); plante(Vector3(-10.3, 0, 11.2), 2.3, 0); plante(Vector3(2.2, 0, 11.2), 1.7, 2); plante(Vector3(-2.2, 0, 11.2), 1.7, 2)
	b(Vector3(8.55, 0.45, 5.0), Vector3(0.7, 0.9, 2.6), _plein(), true); for y in [0.92, 1.46, 2.0]: b(Vector3(8.55, y, 5.0), Vector3(0.64, 0.02, 2.5), mat("", Color(0.7, 0.78, 0.8), 1, 0.05, 0.2) if y > 1 else _plein())
	for z in [3.72, 6.28]: b(Vector3(8.55, 1.5, z), Vector3(0.70, 1.2, 0.04), _or())
	b(Vector3(8.55, 2.12, 5.0), Vector3(0.74, 0.10, 2.66), _plein()); b(Vector3(8.55, 2.06, 5.0), Vector3(0.4, 0.02, 2.3), lum(Color(1, 0.9, 0.7), 2.4)); lampe(Vector3(7.9, 1.7, 5.0), Color(1, 0.88, 0.66), 0.7, 2.6); mur(Vector3(8.55, 1.5, 5.0), Vector3(0.66, 1.3, 2.6))
	for i in 7: coupe(Vector3(8.5, 0.94 if i < 4 else 1.48, 4.0 + (i % 4) * 0.66 + (0.3 if i > 3 else 0.0)), 0.40 if i < 4 else 0.34, i % 2 == 0)
	texte(Vector3(8.16, 0.62, 5.0), -PI / 2, "COUPE DE MONTREVEL", 0.12, Color(0.95, 0.82, 0.50))
	lustre(Vector3(0, 2.35, 7.2), 1.0); lampe(Vector3(-7.6, 2.6, 6.6), Color(1, 0.86, 0.66), 0.9, 5.0); lampe(Vector3(6.0, 2.5, 8.6), Color(1, 0.84, 0.62), 0.7, 5.0)
	for x in [-3.4, 3.4]: b(Vector3(x, HC / 2, C1), Vector3(0.36, HC, 0.36), _bois(), true); b(Vector3(x, 0.12, C1), Vector3(0.46, 0.24, 0.46), _plein())
	postes.append_array([["membre", Vector3(4.0, 0, 7.6), PI / 2 + 0.2, "assis_bas"], ["membre", Vector3(2.0, 0, 4.6), 2.4, ""]])

# ───── le grand salon : cheminée, bar, piano, baies sur le parcours
func _salon() -> void:
	b(Vector3(-1, -0.05, -6), Vector3(20, 0.1, 12), mat("parquet", Color(1.02, 0.77, 0.56), 0.45, 0.35)); for i in 5: _fenetre(Vector3(-8.4 + i * 3.7, 1.6, -P / 2 + 0.09), 0.0, 2.3, 2.5)
	for q in [[-11.0, PI / 2], [9.0, -PI / 2]]: var B := Basis(Vector3.UP, q[1]); b(Vector3(q[0], HC / 2, -6) + B * Vector3(0, 0, 0.08), Vector3(11.8, HC, 0.03), _bois(), false, q[1])
	carpette(self, Vector3(-1.4, 0.004, -7.0), Vector2(7.6, 5.2))
	# la cheminée, contre le mur de gauche
	var c := Vector3(-10.5, 0, -7.0); var pi := mat("pierre", Color(0.86, 0.82, 0.74), 0.5, 0.8); for s in [-1.0, 1.0]: b(c + Vector3(0, 0.65, s * 1.05), Vector3(0.9, 1.3, 0.5), pi, true)
	b(c + Vector3(0, 1.45, 0), Vector3(1.0, 0.34, 2.8), pi); b(c + Vector3(0.05, 1.66, 0), Vector3(1.15, 0.09, 3.0), _plein()); b(c + Vector3(-0.15, 2.6, 0), Vector3(0.6, 1.8, 1.9), pi); b(c + Vector3(-0.30, 0.65, 0), Vector3(0.1, 1.3, 1.7), mat("", Color(0.03, 0.025, 0.02), 1, 1.0)); b(c + Vector3(0.5, 0.03, 0), Vector3(1.2, 0.06, 2.6), mat("granit", Color(0.3, 0.3, 0.3), 0.6, 0.6)); mur(c + Vector3(0, 0.6, 0), Vector3(0.7, 1.2, 1.8))
	for i in 4: cyl(c + Vector3(0.05, 0.16 + 0.09 * (i / 3), -0.25 + 0.25 * (i % 3)), 0.07, 0.75, mat("bois", Color(0.20, 0.13, 0.08), 1.5), Basis(Vector3.UP, 0.3 * i - 0.4) * Basis(Vector3.BACK, PI / 2))
	for i in 7: var f := MeshInstance3D.new(); var y := CylinderMesh.new(); y.bottom_radius = 0.07; y.top_radius = 0.0; y.height = 0.42 - 0.05 * absi(i - 3); y.radial_segments = 6; f.mesh = y; f.material_override = lum([Color(1.0, 0.42, 0.08), Color(1.0, 0.62, 0.16)][i % 2], 4.0); f.position = c + Vector3(0.05 + 0.06 * (i % 2), 0.36, -0.36 + i * 0.12); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); feu.append(f)
	feu.append(lampe(c + Vector3(0.9, 0.6, 0), Color(1.0, 0.50, 0.18), 2.0, 6.5)); _objet("horse_statue_01", c + Vector3(0.05, 1.71, 0.95), PI / 2, "Cheval de bronze", {"pieces_or": 1}, 0, 1.5); _objet("marble_bust_01", c + Vector3(0.0, 1.71, -0.95), PI / 2, "Buste antique", {"collier_rubis": 1}, 0, 1.0); _tableau(c + Vector3(0.17, 2.45, 0), PI / 2, 2)
	fauteuil(Vector3(-7.4, 0, -8.6), -PI / 2 - 0.4); fauteuil(Vector3(-7.4, 0, -5.4), -PI / 2 + 0.4); pose("side_table_01", Vector3(-7.7, 0, -7.0), 0); _dos("sofa_03", Vector3(-3.6, 0, -4.8), PI, false); pose("modern_coffee_table_01", Vector3(-3.6, 0, -6.9), PI / 2); _dos("sofa_03", Vector3(-3.6, 0, -9.2), 0.0, false); fauteuil(Vector3(-0.8, 0, -7.0), -PI / 2)
	_objet("classic_laptop", Vector3(-3.6, 0.40, -6.9), PI, "Ordinateur portable", {"ordinateur": 1}, 0); prendre_a(Vector3(-7.7, 0.6, -7.0), "Prendre le coffret de cigares", {"cigares": 2}, 0.0, 0.6, 2, "objet")
	# la bibliothèque
	for i in 3: var bi := _dos("biblio", Vector3(-10.92, 0, -11.2 + i * 0.98), PI / 2) if i < 2 else {}; if i == 1: _tiroir(bi, "Fouiller la bibliothèque", "salon")
	# le bar
	var x := 5.6; b(Vector3(x, 0.54, -4.6), Vector3(0.62, 1.08, 5.0), _plein(), true); b(Vector3(x - 0.05, 1.11, -4.6), Vector3(0.86, 0.06, 5.3), mat("marbre_noir", Color(0.75, 0.75, 0.75), 0.6, 0.1)); b(Vector3(x - 0.33, 0.6, -4.6), Vector3(0.03, 0.8, 4.8), _bois(Color(0.55, 0.36, 0.23))); cyl(Vector3(x - 0.42, 0.20, -4.6), 0.025, 5.0, _or(), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(x - 0.36, 1.05, -4.6), Vector3(0.02, 0.03, 5.0), lum(Color(1, 0.8, 0.5), 2.0))
	for i in 5: var z := -6.6 + i * 1.0; cyl(Vector3(x - 0.95, 0.76, z), 0.19, 0.09, _cuir()); cyl(Vector3(x - 0.95, 0.36, z), 0.03, 0.72, _or()); cyl(Vector3(x - 0.95, 0.02, z), 0.20, 0.04, _or()); mur(Vector3(x - 0.95, 0.4, z), Vector3(0.36, 0.8, 0.36))
	b(Vector3(8.72, 0.5, -4.6), Vector3(0.5, 1.0, 5.4), _plein(), true); b(Vector3(8.72, 1.02, -4.6), Vector3(0.56, 0.05, 5.5), mat("marbre_noir", Color(0.75, 0.75, 0.75), 0.6, 0.1)); _glace_b(Vector3(8.89, 1.9, -4.6), 5.2, 1.6)
	for y in [1.45, 1.90, 2.35]: b(Vector3(8.76, y, -4.6), Vector3(0.28, 0.03, 5.2), _plein()); b(Vector3(8.88, y - 0.03, -4.6), Vector3(0.02, 0.02, 5.1), lum(Color(1, 0.82, 0.55), 2.2)); bouteilles(Vector3(8.76, y + 0.015, -4.6), -PI / 2, 26, 5.0)
	bouteilles(Vector3(8.62, 1.045, -5.6), -PI / 2, 9, 1.6); prendre_a(Vector3(8.4, 1.5, -5.6), "Prendre les grands whiskys", {"whisky": 4, "grand_cru": 2}, 0.0, 2.6, 9); prendre_a(Vector3(8.4, 0.9, -3.0), "Forcer la caisse du bar", {}, 3100.0, 3.0, 13); b(Vector3(8.62, 1.16, -3.0), Vector3(0.36, 0.24, 0.40), mat("", Color(0.06, 0.06, 0.07), 1, 0.3))
	postes.append_array([["barman", Vector3(7.3, 0, -4.4), -PI / 2, ""], ["membre", Vector3(x - 1.75, 0, -5.1), PI / 2, ""], ["membre", Vector3(x - 1.75, 0, -3.9), PI / 2 + 0.3, ""], ["membre", Vector3(-7.4, 0, -8.6), PI / 2 - 0.4, "assis_bas"], ["membre", Vector3(-0.8, 0, -7.0), -PI / 2, "assis_bas"]])
	pts.bar = Vector3(x - 0.9, 0, -2.0)
	_piano(Vector3(3.0, 0, -9.7), 0.5); lustre(Vector3(-3.4, 2.4, -7.0), 0.9); lustre(Vector3(3.2, 2.4, -7.0), 0.7); lampe(Vector3(7.0, 2.3, -4.6), Color(1, 0.80, 0.52), 1.1, 5.0); plante(Vector3(8.2, 0, -11.2), 2.4, 0); plante(Vector3(-10.2, 0, -0.9), 2.2, 1)
	fauteuil(Vector3(-9.2, 0, -2.2), PI / 2 + 0.6); pose("side_table_01", Vector3(-9.6, 0, -3.3), 0)
func _glace_b(p: Vector3, w: float, h: float) -> void: b(p, Vector3(0.02, h, w), mat("", Color(0.62, 0.64, 0.66), 1, 0.05, 1.0))
func _piano(p: Vector3, r: float) -> void:   # un demi-queue noir
	var B := Basis(Vector3.UP, r); var n := mat("", Color(0.012, 0.012, 0.014), 1, 0.06, 0.1); var iv := mat("", Color(0.94, 0.92, 0.86), 1, 0.3)
	for i in 7: var w := 1.46 - 0.10 * i * i * 0.28; b(p + B * Vector3((1.46 - w) / -2.0, 0.86, 0.1 - i * 0.22), Vector3(w, 0.30, 0.225), n, false, r); b(p + B * Vector3((1.46 - w) / -2.0 + 0.0, 1.24 + 0.0, 0.1 - i * 0.22) + Vector3(0, 0.0, 0), Vector3(w, 0.025, 0.225), n, false, r)
	b(p + B * Vector3(-0.70, 1.12, -0.5), Vector3(0.03, 0.24, 1.4), n, false, r); b(p + B * Vector3(0, 0.80, 0.40), Vector3(1.46, 0.10, 0.36), n, false, r); b(p + B * Vector3(0, 0.865, 0.42), Vector3(1.24, 0.03, 0.16), iv, false, r); for i in 25: b(p + B * Vector3(-0.58 + i * 0.048, 0.89, 0.385), Vector3(0.018, 0.03, 0.09), n, false, r) if i % 7 != 3 else null
	for q in [Vector3(-0.6, 0.36, 0.3), Vector3(0.6, 0.36, 0.3), Vector3(-0.35, 0.36, -1.05)]: cyl(p + B * q, 0.05, 0.72, n, Basis.IDENTITY, 0.07)
	mur(p + B * Vector3(0, 0.6, -0.25), Vector3(1.46, 1.2, 1.7), r); b(p + B * Vector3(0, 0.46, 1.05), Vector3(0.75, 0.10, 0.36), _cuir(Color(0.05, 0.05, 0.05)), false, r); for s in [-0.3, 0.3]: b(p + B * Vector3(s, 0.2, 1.05), Vector3(0.05, 0.42, 0.3), n, false, r)

# ───── le restaurant
func _resto() -> void:
	b(Vector3(15.5, -0.05, -6), Vector3(13, 0.1, 12), mat("parquet", Color(1.12, 0.85, 0.63), 0.45, 0.35)); for i in 3: _fenetre(Vector3(11.4 + i * 4.1, 1.6, -P / 2 + 0.09), 0.0, 2.3, 2.5)
	var na := mat("", Color(0.93, 0.92, 0.89), 1, 0.9); var po := mat("", Color(0.96, 0.96, 0.95), 1, 0.15); var ar := mat("", Color(0.84, 0.84, 0.83), 1, 0.15, 1.0)
	for i in 6:
		var c := Vector3(11.6 + (i % 3) * 3.9, 0, -3.2 - (i / 3) * 4.6); cyl(c + Vector3(0, 0.74, 0), 0.62, 0.04, na); cyl(c + Vector3(0, 0.55, 0), 0.60, 0.36, na, Basis.IDENTITY, 0.62); cyl(c + Vector3(0, 0.2, 0), 0.06, 0.4, _plein()); cyl(c + Vector3(0, 0.02, 0), 0.3, 0.04, _plein()); mur(c + Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 1.0))
		for k in 3: var a := k * TAU / 3 + i; var B := Basis(Vector3.UP, a); pose("dining_chair_02", c + B * Vector3(0, 0, 0.98), a + PI, 1.0, false); cyl(c + B * Vector3(0, 0.768, 0.40), 0.12, 0.012, po); cyl(c + B * Vector3(0.20, 0.82, 0.22), 0.03, 0.10, mat("", Color(0.8, 0.86, 0.88), 1, 0.05, 0.3), Basis.IDENTITY, 0.04); for s in [-0.16, 0.16]: b(c + B * Vector3(s, 0.767, 0.40), Vector3(0.015, 0.008, 0.18), ar, false, a)
		cyl(c + Vector3(0, 0.86, 0), 0.02, 0.20, ar); b(c + Vector3(0, 0.99, 0), Vector3(0.02, 0.05, 0.02), lum(Color(1, 0.75, 0.4), 4.0)); if i % 2 == 0: postes.append(["membre", c + Basis(Vector3.UP, float(i)) * Vector3(0, 0, 0.98), i + PI, "assis"])
	var bu := _dos("vintage_cabinet_01", Vector3(21.9, 0, -4.2), -PI / 2); prendre_a(bu.f, "Prendre l’argenterie", {"pieces_or": 2}, 0.0, 3.0, 12); var b2 := _dos("GothicCommode_01", Vector3(21.9, 0, -8.6), -PI / 2); _objet("brass_vase_01", b2.p + Vector3(0, b2.h, 0), 0, "Vase en vermeil", {"pieces_or": 1}, 0, 0.8)
	b(Vector3(9.35, 1.2, -9.2), Vector3(0.6, 2.4, 3.2), _plein(Color(0.24, 0.15, 0.10)), true); for y in 6: for z in 9: cyl(Vector3(9.62, 0.35 + y * 0.36, -10.6 + z * 0.35), 0.045, 0.10, mat("", Color(0.04, 0.08, 0.04), 1, 0.1), Basis(Vector3.BACK, PI / 2))
	prendre_a(Vector3(9.9, 1.2, -9.2), "Vider la cave à vin", {"grand_cru": 6}, 0.0, 3.6, 10)
	for i in 2: lustre(Vector3(13.4 + i * 4.4, 2.45, -5.6), 0.65); 
	_tableau(Vector3(21.9, 1.9, -6.4), -PI / 2, 2); _tableau(Vector3(9.1, 1.9, -5.0), PI / 2, -1); plante(Vector3(21.3, 0, -11.2), 2.2, 1); postes.append(["serveur", Vector3(17.6, 0, -5.4), -1.2, ""])

# ───── la boutique
func _boutique() -> void:
	b(Vector3(13.5, -0.05, 7.1), Vector3(9, 0.1, 9.8), mat("moquette", Color(0.68, 0.96, 0.80), 0.6, 1.0)); for x in [11.4, 15.8]: _fenetre(Vector3(x, 1.75, P / 2 - 0.09), PI, 1.8, 2.1)
	b(Vector3(17.2, 0.5, 4.4), Vector3(0.7, 1.0, 2.2), _plein(), true); b(Vector3(17.2, 1.02, 4.4), Vector3(0.8, 0.05, 2.3), mat("marbre", Color.WHITE, 0.6, 0.15)); b(Vector3(17.2, 1.16, 4.0), Vector3(0.34, 0.24, 0.38), mat("", Color(0.06, 0.06, 0.07), 1, 0.3)); prendre_a(Vector3(17.5, 0.9, 4.0), "Forcer la caisse de la boutique", {}, 2700.0, 3.0, 13); postes.append(["vendeur", Vector3(17.75, 0, 4.6), -PI / 2, ""]); pts.boutique = Vector3(16.3, 0, 4.5)
	# le mur des clubs
	for z in [4.2, 6.4, 8.6]: b(Vector3(9.12, 1.35, z), Vector3(0.06, 1.9, 1.9), _bois(Color(0.62, 0.45, 0.32))); for i in 9: var q := Vector3(9.24, 1.45, z - 0.76 + i * 0.19); cyl(q, 0.008, 1.05, mat("", Color(0.75, 0.76, 0.78), 1, 0.2, 0.9), Basis(Vector3.BACK, 0.08)); b(q + Vector3(0.09, -0.54, 0), Vector3(0.10, 0.06, 0.09 if i % 3 == 0 else 0.03), mat("", Color(0.05, 0.05, 0.06) if i % 3 == 0 else Color(0.78, 0.79, 0.8), 1, 0.2, 0.7)); cyl(q + Vector3(-0.045, 0.42, 0), 0.014, 0.24, mat("", Color(0.04, 0.04, 0.04)), Basis(Vector3.BACK, 0.08))
	prendre_a(Vector3(9.6, 1.2, 6.4), "Rafler les clubs du mur", {"clubs": 2}, 0.0, 2.4, 14)
	for i in 4: sac_clubs(Vector3(10.0 + i * 0.85, 0, 10.9), PI + 0.15 * (i % 2), [Color(0.05, 0.20, 0.12), Color(0.55, 0.08, 0.08), Color(0.10, 0.12, 0.20), Color(0.86, 0.85, 0.82)][i], i % 2 == 0)
	# polos pliés et boîtes de balles au milieu
	b(Vector3(13.2, 0.42, 7.2), Vector3(1.2, 0.84, 2.6), _plein(Color(0.55, 0.40, 0.28)), true); for i in 12: b(Vector3(12.85 + (i % 2) * 0.7, 0.90 + 0.05 * (i / 6), 6.2 + (i % 6) * 0.38), Vector3(0.34, 0.05, 0.28), mat("", [Color(0.9, 0.9, 0.88), Color(0.1, 0.25, 0.45), Color(0.6, 0.12, 0.14), Color(0.85, 0.75, 0.35), Color(0.2, 0.45, 0.32)][(i * 3) % 5], 1, 0.95))
	for i in 9: b(Vector3(17.7, 0.6 + 0.5 * (i / 3), 7.6 + (i % 3) * 0.5), Vector3(0.24, 0.12, 0.34), mat("", [Color(0.92, 0.92, 0.9), Color(0.85, 0.65, 0.1), Color(0.1, 0.3, 0.6)][i % 3], 1, 0.5))
	for y in [0.52, 1.02, 1.52]: b(Vector3(17.7, y, 8.1), Vector3(0.36, 0.03, 1.8), _plein())
	mur(Vector3(17.7, 0.9, 8.1), Vector3(0.4, 1.8, 1.8)); for i in 3: _montre(Vector3(17.6, 1.545, 7.55 + i * 0.55), -PI / 2, Montres.hasard(g, 2))
	lampe(Vector3(13.5, 2.7, 5.4), Color(1, 0.92, 0.80), 1.2, 7.0); lampe(Vector3(13.5, 2.7, 9.4), Color(1, 0.92, 0.80), 0.9, 6.0)

# ───── le bureau du directeur
func _direction() -> void:
	b(Vector3(21.75, -0.05, 7.1), Vector3(7.5, 0.1, 9.8), mat("parquet", Color(0.85, 0.61, 0.44), 0.45, 0.35)); _fenetre(Vector3(20.0, 1.75, P / 2 - 0.09), PI, 1.8, 2.1); _fenetre(Vector3(23.4, 1.75, P / 2 - 0.09), PI, 1.8, 2.1); _tapis(Vector3(21.7, 0, 7.6), Vector2(4.0, 3.2)); var c := Vector3(21.7, 0, 9.0)
	b(c + Vector3(0, 0.75, 0), Vector3(2.2, 0.06, 1.0), _plein()); for s in [-1.0, 1.0]: b(c + Vector3(s * 0.8, 0.37, 0), Vector3(0.5, 0.74, 0.86), _bois())
	b(c + Vector3(0, 0.45, -0.38), Vector3(1.2, 0.56, 0.04), _bois()); b(c + Vector3(0, 0.783, 0), Vector3(1.0, 0.008, 0.6), _cuir(Color(0.08, 0.22, 0.14))); mur(c + Vector3(0, 0.4, 0), Vector3(2.2, 0.8, 1.0)); _montre(c + Vector3(0.62, 0.79, -0.22), PI, "w_daydate_or"); _objet("classic_laptop", c + Vector3(-0.1, 0.79, 0.1), 0, "Ordinateur portable", {"ordinateur": 1}, 0, 0.8); pose("desk_lamp_arm_01", c + Vector3(0.85, 0.78, 0.1), PI, 0.6, false)
	fauteuil(c + Vector3(0, 0, 1.15), PI); for s in [-0.8, 0.8]: fauteuil(c + Vector3(s, 0, -1.7), 0.2 * -s)
	pts.clef = c + Vector3(0.8, 0.5, 0.6); prendre_a(c + Vector3(-0.8, 0.5, 0.6), "Fouiller le bureau du directeur", {"devises": 3}, 1800.0, 2.6, 7); var bi := _dos("GothicCabinet_01", Vector3(18.1, 0, 8.6), PI / 2); _tiroir(bi, "Fouiller l’armoire", "bureau"); _dos("biblio", Vector3(18.1, 0, 5.8), PI / 2); _dos("biblio", Vector3(18.1, 0, 4.8), PI / 2)
	_coffre(Vector3(25.05, 0, 10.6), -PI / 2); _tableau(Vector3(25.4, 1.9, 7.4), -PI / 2, 2); _objet("marble_bust_01", _dos("GothicCommode_01", Vector3(25.4, 0, 5.6), -PI / 2).p + Vector3(0, 1.21, 0), -PI / 2, "Buste antique", {"diamants": 1}, 0); lampe(Vector3(21.7, 2.5, 8.2), Color(1, 0.82, 0.58), 1.1, 6.5); plante(Vector3(18.7, 0, 11.2), 1.9, 2)

# ───── le vestiaire des membres
func _vestiaire() -> void:
	b(Vector3(28.75, -0.05, 7.1), Vector3(6.5, 0.1, 9.8), mat("carrelage", Color(0.80, 0.84, 0.82), 0.7, 0.3)); _fenetre(Vector3(28.8, 2.1, P / 2 - 0.09), PI, 1.6, 1.2)
	for s in [-1.0, 1.0]:   # casiers en bois, chacun son nom
		var x: float = 28.75 + s * 2.95; for i in 9: b(Vector3(x, 1.05, 3.9 + i * 0.86), Vector3(0.5, 2.1, 0.82), _plein(Color(0.46, 0.31, 0.21))); b(Vector3(x - s * 0.26, 1.05, 3.9 + i * 0.86), Vector3(0.03, 1.9, 0.74), _bois(Color(0.60, 0.42, 0.29))); b(Vector3(x - s * 0.285, 1.70, 3.9 + i * 0.86), Vector3(0.01, 0.06, 0.22), _or()); b(Vector3(x - s * 0.29, 1.05, 3.62 + i * 0.86), Vector3(0.03, 0.14, 0.02), _or())
		mur(Vector3(x, 1, 7.34), Vector3(0.5, 2.1, 7.8))
	var Q := [[{Montres.hasard(g, 2): 1}, 400.0], [{"mobile": 1, "sac_luxe": 1}, 250.0], [{"bague_saphir": 1}, 600.0], [{Montres.hasard(g, 1): 1, "mobile": 1}, 300.0], [{"montre_or": 1, "devises": 1}, 0.0]]; for i in 5: prendre_a(Vector3(28.75 + (2.55 if i % 2 else -2.55), 1.1, 4.4 + i * 1.5), "Forcer un casier", Q[i][0], Q[i][1], 2.6, 12)
	for z in [5.4, 8.6]: b(Vector3(28.75, 0.44, z), Vector3(0.5, 0.07, 2.2), _plein(), true); for k in [-0.8, 0.8]: b(Vector3(28.75, 0.2, z + k), Vector3(0.4, 0.4, 0.06), _plein())
	sac_clubs(Vector3(26.4, 0, 2.9), 0.4, Color(0.62, 0.45, 0.30)); lampe(Vector3(28.75, 2.7, 5.2), Color(0.95, 0.95, 1.0), 1.0, 6.0); lampe(Vector3(28.75, 2.7, 9.2), Color(0.95, 0.95, 1.0), 0.8, 6.0); postes.append(["membre", Vector3(28.75, 0, 7.0), 0.4, ""])

# ───── la salle des coffres, derrière sa porte blindée
func _coffres() -> void:
	var a := mat("blinde", Color(0.50, 0.53, 0.56), 0.8, 0.35, 0.7); b(Vector3(27, -0.05, -6), Vector3(10, 0.1, 12), mat("coffre_sol", Color.WHITE, 0.5, 0.3)); for q in [[Vector3(22.08, HC / 2, -6), Vector3(0.04, HC, 11.9)], [Vector3(31.92, HC / 2, -6), Vector3(0.04, HC, 11.9)], [Vector3(27, HC / 2, -11.92), Vector3(9.9, HC, 0.04)]]: b(q[0], q[1], a)
	porte_c = Node3D.new(); add_child(porte_c); porte_c.position = Vector3(26.95, 0, C0); var L := Places.Lot.new(); var ac := mat("", Color(0.72, 0.73, 0.75), 1, 0.2, 0.95); L.b(Vector3(0.55, 1.1, 0), Vector3(1.10, 2.2, 0.16), a); L.b(Vector3(0.55, 1.1, 0.09), Vector3(0.92, 2.0, 0.03), ac); L.cyl(Vector3(0.55, 1.15, 0.16), 0.17, 0.04, ac, Basis(Vector3.RIGHT, PI / 2), -1, 24)
	for i in 5: var t := i * TAU / 5; L.b(Vector3(0.55 + 0.12 * sin(t), 1.15 + 0.12 * cos(t), 0.19), Vector3(0.03, 0.26, 0.03), _or(), Basis(Vector3.BACK, -t))
	L.b(Vector3(0.95, 1.15, 0.12), Vector3(0.05, 0.16, 0.05), _or()); var m := MeshInstance3D.new(); m.mesh = L.mesh(); porte_c.add_child(m); _mur_c = mur(Vector3(27.5, 1.1, C0), Vector3(1.1, 2.2, 0.16)); pts.porte_c = Vector3(27.5, 0, 0.9)
	# les coffrets : un mur entier, dix s'ouvrent
	for i in 60: var u := 22.6 + (i % 12) * 0.76; var y := 0.45 + (i / 12) * 0.52; b(Vector3(u + 0.2, y, -11.7), Vector3(0.72, 0.48, 0.4), a); b(Vector3(u + 0.2, y, -11.49), Vector3(0.66, 0.42, 0.02), ac); cyl(Vector3(u + 0.38, y, -11.47), 0.022, 0.02, _or(), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(u + 0.08, y + 0.08, -11.475), Vector3(0.14, 0.06, 0.005), _or())
	mur(Vector3(27, 1.4, -11.7), Vector3(9.4, 2.8, 0.4))
	var T := [{"diamants": 1}, {"collier_rubis": 1, "bague_saphir": 1}, {Montres.hasard(g, 3): 1}, {"pieces_or": 1}, {"bague_emeraude": 2}, {"diamants": 1, "devises": 2}, {"collier": 2}, {Montres.hasard(g, 3): 1, "devises": 3}, {"pieces_or": 2}, {"collier_rubis": 1}]
	for i in 10: prendre_a(Vector3(23.0 + i * 0.86, 0.95 + 0.5 * (i % 3), -11.3), "Percer un coffret de membre", T[i], 0.0, 4.5, 11, "tiroir")
	_coffre(Vector3(22.5, 0, -8.4), PI / 2); _coffre(Vector3(22.5, 0, -6.6), PI / 2); butins[-1].obj = {"lingot": 2}; butins[-2].obj = {"lingot": 1, "diamants": 2}
	b(Vector3(27.4, 0.42, -6.6), Vector3(2.4, 0.84, 1.1), a, true); b(Vector3(27.4, 0.86, -6.6), Vector3(2.5, 0.04, 1.2), _cuir(Color(0.08, 0.10, 0.09))); _objet("treasure_chest", Vector3(27.0, 0.88, -6.6), 0, "Coffret à bijoux ancien", {"collier_rubis": 1, "bague_emeraude": 1}, 0, 0.5); for i in 3: _tableau(Vector3(31.88, 1.75, -3.0 - i * 2.6), -PI / 2, 2)
	lampe(Vector3(27, 2.8, -9.0), Color(0.86, 0.93, 1.0), 1.2, 6.5); lampe(Vector3(27, 2.8, -3.6), Color(0.86, 0.93, 1.0), 0.9, 6.0); for z in [-9.0, -3.6]: b(Vector3(27, HC - 0.04, z), Vector3(2.4, 0.05, 0.3), lum(Color(0.88, 0.94, 1.0), 2.4))
func ouvrir_coffres(vite := false) -> void:
	if _mur_c == null: return
	_mur_c.queue_free(); _mur_c = null; if grille.region.size.x: grille.fill_solid_region(_zone(Vector3(27.5, 0, C0), Vector3(1.0, 0, 0.2), 0.0), false)
	if vite: porte_c.rotation.y = 1.9
	else: create_tween().tween_property(porte_c, "rotation:y", 1.9, 1.4).set_trans(Tween.TRANS_SINE)
func fermes() -> bool: return _mur_c != null

# ───── une suite : grand lit, salle de bains, coin salon, coffre dans l'armoire
func _suite(i: int) -> void:
	var x0 := -32.0 + (i % 3) * 7.0; var x1 := x0 + 7.0; var dv := i < 3; var s := 1.0 if dv else -1.0; var z0 := C1 if dv else C0; var L := (P / 2 - C1) if dv else P / 2 + C0; var ro := PI if dv else 0.0; var rc := 0.0 if dv else PI; var xm := (x0 + x1) / 2
	var pt := func(u: float, d: float, y := 0.0) -> Vector3: return Vector3(x0 + u, y, z0 + s * d)
	var co: Color = [Color(0.72, 0.78, 0.84), Color(0.84, 0.76, 0.66), Color(0.70, 0.78, 0.70), Color(0.82, 0.72, 0.72), Color(0.78, 0.76, 0.86), Color(0.80, 0.80, 0.68)][i]; var m := mat("papier_peint", co, 0.5)
	b(pt.call(3.5, L / 2, -0.05), Vector3(7, 0.1, L), mat("moquette", _vif(co, 1.35), 0.6, 1.0)); for q in [[x0 + 0.075, PI / 2], [x1 - 0.075, -PI / 2]]: b(Vector3(q[0], HC / 2, z0 + s * L / 2), Vector3(L, HC, 0.03), m, false, q[1]); b(Vector3(q[0] + (0.02 if q[1] > 0 else -0.02), 0.08, z0 + s * L / 2), Vector3(L, 0.16, 0.03), _bois(Color(0.90, 0.87, 0.80)), false, q[1])
	b(pt.call(3.5, L - 0.075, HC / 2), Vector3(7, HC, 0.03), m); _fenetre(pt.call(2.2, L - 0.10, 1.65), ro, 1.7, 2.1); _fenetre(pt.call(4.9, L - 0.10, 1.65), ro, 1.7, 2.1)
	# la salle de bains, au coin près de la porte
	var ca := mat("carrelage", Color(0.88, 0.92, 0.94), 0.7, 0.25); var mt := mat("marbre_mur", Color(0.92, 0.90, 0.87), 0.5, 0.2); var bw := 2.35; var bd := 3.0
	b(pt.call(7.0 - bw / 2, bd / 2, 0.006), Vector3(bw, 0.012, bd), ca); var za: float = z0; var zb: float = z0 + s * bd
	if s > 0: cloison(Vector2(x1 - bw, za), Vector2(x1 - bw, zb), 0, HC, mt, [[2.2, 0.95, 2.15]])
	else: cloison(Vector2(x1 - bw, za), Vector2(x1 - bw, zb), 0, HC, mt, [[2.2, 0.95, 2.15]])
	huis(Vector2(x1 - bw, za), Vector2(x1 - bw, zb), 2.2, 0.95, 2.15, Color(0.50, 0.33, 0.21), "bois", true)
	cloison(Vector2(x1 - bw, zb), Vector2(x1, zb), 0, HC, mt); _lavabo(pt.call(5.35, 0.10), rc, mat("", Color(0.95, 0.95, 0.94), 1, 0.12)); pose("ornate_mirror_01", pt.call(5.35, 0.10, 1.65), rc, 1.2, false); _wc(pt.call(6.88, 1.0), -PI / 2, mat("", Color(0.95, 0.95, 0.94), 1, 0.12)); b(pt.call(6.35, 2.35, 0.30), Vector3(1.2, 0.56, 1.15), mt, true); b(pt.call(6.35, 2.35, 0.585), Vector3(1.0, 0.01, 0.95), mat("", Color(0.75, 0.88, 0.92), 1, 0.05)); lampe(pt.call(5.8, 1.5, 2.6), Color(0.96, 0.97, 1.0), 0.6, 3.2)
	prendre_a(pt.call(5.35, 0.7, 1.0), "Fouiller la trousse de toilette", {"parfum": 1, "bague": 1} if i % 2 else {"parfum": 2}, 0.0, 1.4, 4)
	# le lit, contre le mur de gauche
	var zl: float = z0 + s * (L - 3.6); var fr := PI / 2; _dos("GothicBed_01", Vector3(x0 + 0.12, 0, zl), fr); lits.append([Vector3(x0 + 1.17, 0.62, zl), fr]); carpette(self, Vector3(x0 + 1.4, 0.004, zl), Vector2(2.3, 3.4))
	for k in [-1.0, 1.0]: var nu := _dos("ClassicNightstand_01", Vector3(x0 + 0.12, 0, zl + k * 1.15), fr); _tiroir(nu, "Fouiller la table de nuit", "nuit") if k > 0 else prendre_a(nu.f, "Prendre ce qui est sur la table de nuit", {Montres.hasard(g, 2): 1} if i % 2 == 0 else {"bague_emeraude": 1, "mobile": 1}, 300.0 + 150 * i, 1.0, 4, "objet"); cyl(nu.p + Vector3(0, 0.82, 0), 0.02, 0.24, _or()); cyl(nu.p + Vector3(0, 1.0, 0), 0.13, 0.18, lum(Color(1, 0.84, 0.62), 1.4), Basis.IDENTITY, 0.09)
	lampe(Vector3(x0 + 0.7, 1.3, zl + 1.15), Color(1, 0.76, 0.48), lerpf(0.5, 0.7, nuit), 4.2); _tableau(Vector3(x0 + 0.10, 2.15, zl), fr, 2 if i in [0, 4] else -1)
	# en face : commode et bijoux, coffre-fort, télévision ; un coin salon à la fenêtre
	var cm := _dos("GothicCommode_01", pt.call(6.88, 4.6), -PI / 2); prendre_a(cm.f, "Fouiller la commode", [{"collier": 1, "bague": 1}, {"collier_rubis": 1}, {"bague_saphir": 2}, {"collier": 1, Montres.hasard(g, 2): 1}, {"diamants": 1}, {"bague_emeraude": 1, "collier": 1}][i], 0.0, 2.4, 8); pose("ornate_mirror_01", pt.call(6.88, 4.6, 1.8), -PI / 2, 1.3, false); _objet("ceramic_vase_01", cm.p + Vector3(0, 1.21, 0.3), 0, "Porcelaine", {"sac_luxe": 1}, 0) if i % 3 == 0 else null
	if i in [1, 2, 4]: _coffre(pt.call(6.55, 5.9), -PI / 2)
	else: var ar := _dos("drawer_cabinet", pt.call(6.88, 5.9), -PI / 2); _tiroir(ar, "Fouiller l’armoire", "vetements")
	fauteuil(pt.call(5.9, L - 1.0), ro + 0.5 * s); pose("side_table_01", pt.call(4.9, L - 0.8), 0); sac_clubs(pt.call(0.45, 0.9), PI / 2, [Color(0.50, 0.08, 0.10), Color(0.07, 0.10, 0.22), Color(0.10, 0.24, 0.15), Color(0.80, 0.78, 0.72), Color(0.08, 0.08, 0.09), Color(0.45, 0.30, 0.18)][i], i % 2 == 0)
	b(pt.call(1.9, 0.75, 0.24), Vector3(0.72, 0.26, 0.46), _cuir([Color(0.34, 0.20, 0.12), Color(0.10, 0.12, 0.18)][i % 2]), true, 0.2); prendre_a(pt.call(1.9, 0.9, 0.5), "Fouiller la valise", {"sac_luxe": 1, "devises": 1} if i % 2 else {"blouson": 1, "tablette": 1}, 200.0, 1.8, 5)
	# le coin salon au milieu, des plantes, et un soubassement de bois tout autour
	carpette(self, pt.call(4.2, 4.5, 0.004), Vector2(2.4, 2.8), 0); pose("m:chester", pt.call(3.6, 4.5), PI / 2); pose("m:modern_coffee_table_02", pt.call(4.62, 4.5), PI / 2, 0.65); pose("m:champagne", pt.call(4.58, 4.4, Materiel.mesh("modern_coffee_table_02").get_aabb().end.y * 0.65), 0.4, 1.0, false); for k in 2: poser("lieux", "gobelet", pt.call(4.66, 4.52 + k * 0.12, Materiel.mesh("modern_coffee_table_02").get_aabb().end.y * 0.65))
	var bi := _dos("vintage_cabinet_01" if i % 2 else "biblio", pt.call(0.12, 2.75), fr); _tableau(Vector3(x0 + 0.10, 2.05, z0 + s * 1.35), fr, -1); if i % 2 == 0: _dos("biblio", pt.call(0.12, 1.82), fr)
	fauteuil(pt.call(3.75, L - 0.95), ro - 0.5 * s); _tableau(pt.call(6.905, 6.95, 1.95), -PI / 2, -1)
	var la: Vector3 = pt.call(6.55, L - 0.45); cyl(la + Vector3(0, 0.02, 0), 0.15, 0.03, _or()); cyl(la + Vector3(0, 0.78, 0), 0.014, 1.52, _or()); cyl(la + Vector3(0, 1.60, 0), 0.20, 0.26, lum(Color(1, 0.84, 0.62), 1.3), Basis.IDENTITY, 0.13); lampe(la + Vector3(0, 1.55, 0) + Vector3(-0.3, 0, -0.3 * s), Color(1, 0.78, 0.52), 0.55, 4.0)
	pose("m:pachira_aquatica_01", pt.call(0.5, L - 0.55, 0.28), i * 1.3, 1.0, false); cyl(pt.call(0.5, L - 0.55, 0.18), 0.17, 0.36, mat("platre", Color(0.90, 0.88, 0.84), 1.2, 0.6), Basis.IDENTITY, 0.23)
	for q in [[x0 + 0.095, PI / 2, L / 2, L], [x1 - 0.095, -PI / 2, (L + bd) / 2, L - bd]]: b(Vector3(q[0], 0.55, z0 + s * q[2]), Vector3(q[3], 0.80, 0.025), mat("boiserie", Color(0.92, 0.89, 0.82), 0.9, 0.5), false, q[1]); b(Vector3(q[0], 0.97, z0 + s * q[2]), Vector3(q[3], 0.045, 0.05), _bois(Color(0.90, 0.87, 0.80)), false, q[1])
	lampe(pt.call(3.4, L * 0.55, 2.7), Color(1, 0.84, 0.64), lerpf(0.9, 0.25, nuit), 6.0); plafonnier(pt.call(3.4, L * 0.55, HC), 0.24)

# ───── marcher : une grille pour que le gardien contourne les meubles
func _zone(p: Vector3, t: Vector3, r: float) -> Rect2i:
	var d := Vector2(absf(cos(r)) * t.x + absf(sin(r)) * t.z, absf(sin(r)) * t.x + absf(cos(r)) * t.z) / 2; var h := Vector2(W, P) / 2; var i := Vector2i(((Vector2(p.x, p.z) - d + h) / 0.4).floor()); return Rect2i(i, Vector2i(((Vector2(p.x, p.z) + d + h) / 0.4).ceil()) - i).intersection(grille.region)
func preparer() -> void:
	grille.region = Rect2i(0, 0, int(W * 2.5), int(P * 2.5)); grille.cell_size = Vector2(0.4, 0.4); grille.offset = Vector2(-W / 2 + 0.2, -P / 2 + 0.2); grille.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grille.update()
	for s: CollisionShape3D in corps.get_children(): var t: Vector3 = (s.shape as BoxShape3D).size; if s.position.y - t.y / 2 < 1.8: grille.fill_solid_region(_zone(s.position, t, s.rotation.y))
func chemin(a: Vector3, z: Vector3) -> PackedVector2Array: return grille.get_point_path(_libre(a), _libre(z), true)
func _libre(p: Vector3) -> Vector2i:
	var c := Vector2i(((Vector2(p.x, p.z) + Vector2(W, P) / 2) / 0.4).floor()).clamp(Vector2i.ZERO, grille.region.size - Vector2i.ONE); if not grille.is_point_solid(c): return c
	for r in range(1, 6): for x in range(-r, r + 1): for y in range(-r, r + 1): var q := c + Vector2i(x, y); if grille.region.has_point(q) and not grille.is_point_solid(q): return q
	return c
func _process(dt: float) -> void:   # les flammes bougent
	_t += dt
	for i in feu.size():
		if feu[i] is OmniLight3D: feu[i].light_energy = 3.8 + 0.7 * sin(_t * 11.0) + 0.5 * sin(_t * 17.3 + 1.0)
		else: feu[i].scale = Vector3(1, 0.75 + 0.35 * absf(sin(_t * (5.0 + i * 0.7) + i)), 1)
