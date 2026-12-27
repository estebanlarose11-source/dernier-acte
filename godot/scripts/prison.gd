class_name Prison extends Piece
## La maison d'arrêt : une nef de deux étages, quarante cellules dont quatorze ouvertes, l'escalier, les coursives, et la cour. Que du décor et des repères.
## Repère local : la nef va de x = −20 à 20, z = −4 à 4 ; les cellules sont derrière, jusqu'à |z| = 8,5 ; l'étage est à 3,1 m ; la cour commence à z = 40.
const ET := 3.1
const LARGE := 4.0
const MOI := 4                 # ta cellule : en bas, au nord
var ouvertes := [3, 4, 5, 6, 1, 11, 13, 14, 16, 22, 24, 27, 33, 35]
signal claque(ou: Vector3)     # une porte de cellule qui roule
var portes := {}               # cellule -> [porte, x fermé, x ouvert, collision]
var pts := {}                  # repères : lit, wc, table, tele, tel, grille, chasse, matelas, souslit, cour, retour, mur…
var mu: Material; var mb: Material; var so: Material; var fer: Material; var inox: Material; var porte_m: Material; var jaune: Material
var ecran: StandardMaterial3D
var soleil := DirectionalLight3D.new()
var balance_n: Node3D
var table_n: Node3D

static func centre(i: int) -> Vector3: var n := i % 20; var s := -1.0 if n < 10 else 1.0; return Vector3(-18.0 + (n % 10) * LARGE, ET if i >= 20 else 0.0, s * 6.3)
static func seuil(i: int) -> Vector3: var c := centre(i); return Vector3(c.x - 0.9, c.y, signf(c.z) * 3.3)
func _init() -> void:
	super._init(); Maison.charger(); o = Vector3(0, -400, 0); position = o; g.seed = 77; env.background_color = Color(0.55, 0.64, 0.74); env.ambient_light_energy = 0.42; env.ambient_light_color = Color(0.86, 0.90, 0.95); env.fog_enabled = true; env.fog_light_color = Color(0.55, 0.6, 0.62); env.fog_density = 0.006
	mu = mat("platre", Color(0.80, 0.82, 0.76), 0.35); mb = mat("platre", Color(0.38, 0.52, 0.50), 0.35, 0.55); so = mat("lino", Color(0.62, 0.66, 0.66), 0.4, 0.35); fer = mat("", Color(0.30, 0.36, 0.38), 1, 0.45, 0.5); inox = mat("", Color(0.72, 0.74, 0.75), 1, 0.25, 0.9); porte_m = mat("", Color(0.20, 0.36, 0.44), 1, 0.4, 0.3); jaune = mat("", Color(0.85, 0.66, 0.12), 1, 0.5)
	_nef(); for i in 40: _cellule(i)
	_cour(); finir(); soleil.light_energy = 0.0; soleil.shadow_enabled = Reglages.v.q > 0; soleil.rotation = Vector3(-0.9, 0.6, 0); soleil.directional_shadow_max_distance = 60; soleil.light_color = Color(1, 0.93, 0.82); add_child(soleil)
## le sol sous les pieds (repère local), avec les deux niveaux et l'escalier
func sol(x: float, z: float, y: float) -> float:
	if z > 20: return 0.0
	var h := 0.0
	if x > 9.0 and x < 16.0 and z > -2.5 and z < -1.1: h = clampf((x - 9.0) / 6.6, 0, 1) * ET
	elif absf(z) > 2.6 or x > 15.9 and z > -4.0: h = ET
	return h if h <= y + 0.6 else 0.0
func _nef() -> void:
	b(Vector3(0, -0.05, 0), Vector3(40.4, 0.1, 17.4), so); b(Vector3(0, ET * 2 + 0.55, 0), Vector3(40.4, 0.1, 17.4), mat("beton", Color(0.8, 0.82, 0.84), 0.25))
	for s in [-1.0, 1.0]:   # pignons, verrière, coursives, garde-corps
		b(Vector3(s * 20.1, ET, 0), Vector3(0.2, ET * 2 + 1.2, 17.2), mu, true)
		b(Vector3(0, ET - 0.1, s * 3.3), Vector3(40, 0.2, 1.4), mat("beton_sol", Color(0.75, 0.76, 0.76), 0.4)); b(Vector3(0, ET - 0.1, s * 2.62), Vector3(40, 0.26, 0.06), jaune)
		var a := -20.0; var z := 20.0 if s > 0 else 15.8
		for y in [0.55, 1.08]: b(Vector3((a + z) / 2, ET + y, s * 2.65), Vector3(z - a, 0.05, 0.05), fer)
		var x := a; while x <= z: b(Vector3(x, ET + 0.55, s * 2.65), Vector3(0.035, 1.1, 0.035), fer); x += 0.5
		mur(Vector3((a + z) / 2, ET + 0.9, s * 2.62), Vector3(z - a, 1.8, 0.12))
		for i in 11: b(Vector3(-20 + i * 4.0, 0.0 + ET, s * 4.02), Vector3(0.22, ET * 2 + 0.6, 0.14), mu)
	b(Vector3(17.95, ET - 0.1, 0), Vector3(4.1, 0.2, 5.4), mat("beton_sol", Color(0.75, 0.76, 0.76), 0.4)); b(Vector3(15.92, ET + 1.08, 0.75), Vector3(0.05, 0.05, 3.8), fer); for i in 9: b(Vector3(15.92, ET + 0.55, -1.1 + i * 0.47), Vector3(0.035, 1.1, 0.035), fer)
	mur(Vector3(15.92, ET + 0.9, 0.78), Vector3(0.12, 1.8, 3.8))
	for i in 18: b(Vector3(9.2 + i * 0.367, (i + 0.5) * ET / 18.0, -1.8), Vector3(0.36, 0.06, 1.4), fer)
	for q in [-2.52, -1.08]:
		for i in 7: b(Vector3(9.4 + i * 1.0, i * 0.47 + 0.55, q), Vector3(0.04, 1.1, 0.04), fer)
		mur(Vector3(12.6, 1.6, q), Vector3(6.2, 3.2, 0.06))
	mur(Vector3(14.6, 1.0, -1.8), Vector3(2.4, 2.0, 1.3))
	for i in 5:   # verrière et tubes
		var x := -16.0 + i * 8.0; b(Vector3(x, ET * 2 + 0.47, 0), Vector3(5.0, 0.06, 2.4), lum(Color(0.80, 0.90, 1.0), 1.3)); lampe(Vector3(x, ET * 2 - 0.4, 0), Color(0.86, 0.93, 1.0), 2.6, 11.0, i % 2 == 0)
		for s in [-1.0, 1.0]: b(Vector3(x, ET - 0.24, s * 3.3), Vector3(1.2, 0.05, 0.12), lum(Color(0.95, 1.0, 0.95), 2.2))
	b(Vector3(-19.6, 0.55, 0), Vector3(0.7, 1.1, 2.6), mb, true); b(Vector3(-19.6, 1.12, 0), Vector3(0.8, 0.05, 2.7), inox); b(Vector3(-19.6, 1.35, 0.6), Vector3(0.4, 0.35, 0.5), mat("", Color(0.08, 0.08, 0.09))); texte(Vector3(-19.94, 2.35, 0), PI / 2, "SURVEILLANCE", 0.26, Color(0.1, 0.16, 0.2))
	# la grille vers la cour, au bout de la nef, sous la passerelle
	for i in 12: b(Vector3(19.9, 1.15, -1.1 + i * 0.2), Vector3(0.05, 2.3, 0.05), porte_m)
	for y in [0.1, 1.2, 2.3]: b(Vector3(19.88, y, 0), Vector3(0.08, 0.1, 2.5), porte_m)
	texte(Vector3(19.92, 2.62, 0), -PI / 2, "PROMENADE", 0.26, Color(0.1, 0.16, 0.2)); pts.cour = Vector3(18.7, 0, 0); pts.brac = Vector3(-18.3, 0, 0.4)
	for q in [[-10.0, 0.0], [-2.0, 0.0]]:   # tables du bloc
		b(Vector3(q[0], 0.74, q[1]), Vector3(1.6, 0.05, 0.8), inox); b(Vector3(q[0], 0.36, q[1]), Vector3(0.12, 0.72, 0.12), fer); mur(Vector3(q[0], 0.6, q[1]), Vector3(1.6, 1.2, 0.8))
		for s in [-1.0, 1.0]: b(Vector3(q[0], 0.45, q[1] + s * 0.75), Vector3(1.5, 0.05, 0.3), inox)
func _cellule(i: int) -> void:
	var c := centre(i); var s := signf(c.z); var y := c.y; var no := i % 20 + 1 + (100 if i < 20 else 200); var ouv := i in ouvertes; var B := Basis(Vector3.UP, 0.0 if s < 0 else PI); var W := func(p: Vector3) -> Vector3: return c + B * p     # dedans : z = −2,2 au fond, +2,2 côté porte
	var za := s * 4.06; var x0 := c.x - LARGE / 2; var pc := c.x + (-0.9 if s < 0 else 0.9) * 1.0; pc = c.x - 0.9
	if y > 0: b(Vector3(c.x, y - 0.1, s * 6.4), Vector3(LARGE, 0.2, 4.7), so)
	# façade : soubassement coloré, porte
	cloison(Vector2(x0, za), Vector2(x0 + LARGE, za), y, 1.25, mb, [[pc - x0, 1.0, 2.1]]); cloison(Vector2(x0, za), Vector2(x0 + LARGE, za), y + 1.25, ET - 1.25 + (0.5 if y > 0 else 0.0), mu, [[pc - x0, 1.0, 0.85]])
	var p := Node3D.new(); p.position = Vector3(pc, y, s * 3.93); add_child(p); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.04, 2.1, 0.07); m.mesh = bm; m.material_override = porte_m; m.position.y = 1.05; p.add_child(m)
	for q in [[0.0, 1.55, 0.16, 0.22, inox], [0.0, 0.95, 0.42, 0.10, fer], [0.40, 1.02, 0.10, 0.26, jaune]]: var n := MeshInstance3D.new(); var bn := BoxMesh.new(); bn.size = Vector3(q[2], q[3], 0.09); n.mesh = bn; n.material_override = q[4]; n.position = Vector3(q[0], q[1], 0); p.add_child(n)
	for n: GeometryInstance3D in p.find_children("*", "GeometryInstance3D", true, false): n.visibility_range_end = 45.0
	texte(Vector3(c.x + 0.45, y + 1.75, s * 3.985), 0.0 if s < 0 else PI, "%d" % no, 0.24, Color(0.92, 0.9, 0.82)); var co := mur(Vector3(pc, y + 1.05, s * 3.95), Vector3(1.0, 2.1, 0.14)); portes[i] = [p, pc, pc + 1.05, co, false]
	if not ouv: return
	# dedans
	b(W.call(Vector3(0, ET - 0.12, 0)), Vector3(LARGE, 0.06, 4.6), mu); b(Vector3(c.x, y + ET / 2, s * 8.55), Vector3(LARGE, ET, 0.14), mu, true)
	for q in [-1.0, 1.0]: b(Vector3(c.x + q * (LARGE / 2 - 0.03), y + ET / 2, s * 6.3), Vector3(0.1, ET, 4.5), mu, true); b(Vector3(c.x + q * (LARGE / 2 - 0.085), y + 0.62, s * 6.3), Vector3(0.012, 1.24, 4.4), mb)
	b(W.call(Vector3(0.3, 1.95, -2.16)), Vector3(1.1, 0.8, 0.04), lum(Color(0.72, 0.84, 1.0), 1.5)); for k in 8: b(W.call(Vector3(-0.2 + k * 0.143, 1.95, -2.11)), Vector3(0.03, 0.84, 0.03), fer)
	for k in 3: b(W.call(Vector3(0.3, 1.6 + k * 0.35, -2.11)), Vector3(1.14, 0.03, 0.03), fer)
	b(W.call(Vector3(0, ET - 0.2, 0.3)), Vector3(0.16, 0.07, 1.2), lum(Color(0.94, 1.0, 0.94), 1.8)); if i == MOI or y < 1 and i % 2: lampe(W.call(Vector3(0, 2.4, 0.2)), Color(0.94, 1.0, 0.92), 1.3, 4.6, i == MOI)
	_lit(W, B, i); _sanitaire(W, B); _table(W, B, i)
	for k in 5 if i == MOI else 2: var t: float = 0.28 + 0.1 * ((k * 7 + i) % 3); b(W.call(Vector3(1.905, 1.35 + 0.28 * ((k * 5 + i) % 3), -1.6 + k * 0.42)), Vector3(0.008, t * 1.35, t), mat("tableaux", Color(1, 0.95, 0.9), 0.9 + k * 0.2) if (k + i) % 2 else mat("affiches", Color.WHITE, 0.7))
	if i == MOI: _chez_moi(W, B, c)
func _lit(W: Callable, B: Basis, i: int) -> void:   # deux couchettes en fer, contre le mur gauche, au fond
	var dr := mat("", [Color(0.36, 0.42, 0.50), Color(0.45, 0.34, 0.28), Color(0.55, 0.53, 0.47)][i % 3], 1, 1.0); var ma := mat("rideau_bleu" if false else "", Color(0.80, 0.80, 0.76), 1, 1.0)
	for y in [0.42, 1.52]:
		b(W.call(Vector3(-1.42, y, -1.15)), Vector3(0.92, 0.07, 2.0), fer); b(W.call(Vector3(-1.42, y + 0.10, -1.15)), Vector3(0.86, 0.14, 1.94), ma); b(W.call(Vector3(-1.40, y + 0.185, -0.85)), Vector3(0.90, 0.05, 1.30), dr); b(W.call(Vector3(-1.42, y + 0.22, -1.88)), Vector3(0.55, 0.11, 0.34), ma)
		b(W.call(Vector3(-0.97, y + 0.30, -0.55)), Vector3(0.03, 0.03, 0.9), fer)
	for q in [Vector2(-1.86, -2.12), Vector2(-0.97, -2.12), Vector2(-1.86, -0.16), Vector2(-0.97, -0.16)]: b(W.call(Vector3(q.x, 0.95, q.y)), Vector3(0.05, 1.9, 0.05), fer)
	for k in 4: b(W.call(Vector3(-0.945, 0.35 + k * 0.3, -0.33)), Vector3(0.03, 0.03, 0.34), fer)
	mur(W.call(Vector3(-1.42, 0.9, -1.15)), Vector3(0.95, 1.8, 2.0))
func _sanitaire(W: Callable, B: Basis) -> void:   # bloc inox : toilettes et lavabo, derrière un muret
	b(W.call(Vector3(1.55, 0.62, 0.62)), Vector3(0.8, 1.24, 0.07), mb, true); var r := PI / 2 if B.z.z > 0 else -PI / 2; b(W.call(Vector3(1.78, 0.55, 1.15)), Vector3(0.22, 1.1, 0.75), inox, true); cyl(W.call(Vector3(1.48, 0.22, 1.15)), 0.15, 0.42, inox, Basis.IDENTITY, 0.19); cyl(W.call(Vector3(1.48, 0.445, 1.15)), 0.205, 0.03, inox); cyl(W.call(Vector3(1.48, 0.455, 1.15)), 0.13, 0.02, mat("", Color(0.05, 0.07, 0.08), 1, 0.1))
	b(W.call(Vector3(1.66, 0.86, 1.82)), Vector3(0.42, 0.14, 0.44), inox, true); b(W.call(Vector3(1.64, 0.935, 1.82)), Vector3(0.28, 0.012, 0.30), mat("", Color(0.35, 0.37, 0.38), 1, 0.3, 0.8)); cyl(W.call(Vector3(1.80, 1.02, 1.82)), 0.013, 0.16, inox); b(W.call(Vector3(1.72, 1.09, 1.82)), Vector3(0.16, 0.02, 0.025), inox)
	b(W.call(Vector3(1.905, 1.55, 1.82)), Vector3(0.012, 0.5, 0.38), mat("", Color(0.75, 0.8, 0.82), 1, 0.05, 1.0)); b(W.call(Vector3(1.86, 1.24, 1.82)), Vector3(0.1, 0.02, 0.4), inox); cyl(W.call(Vector3(1.86, 1.30, 1.70)), 0.03, 0.1, mat("", Color(0.85, 0.85, 0.8)))
func _table(W: Callable, B: Basis, i: int) -> void:
	var bo := mat("bois", Color(0.78, 0.68, 0.55), 0.6); b(W.call(Vector3(1.60, 0.76, -1.15)), Vector3(0.62, 0.04, 1.25), bo); for z in [-1.7, -0.6]: b(W.call(Vector3(1.36, 0.38, z)), Vector3(0.05, 0.76, 0.05), fer)
	mur(W.call(Vector3(1.60, 0.4, -1.15)), Vector3(0.62, 0.8, 1.25)); cyl(W.call(Vector3(0.95, 0.44, -1.1)), 0.17, 0.05, bo); cyl(W.call(Vector3(0.95, 0.22, -1.1)), 0.035, 0.42, fer); cyl(W.call(Vector3(0.95, 0.02, -1.1)), 0.15, 0.03, fer)
	b(W.call(Vector3(1.78, 1.62, -0.75)), Vector3(0.28, 0.03, 0.9), bo)
	for k in 5: b(W.call(Vector3(1.80, 1.73, -1.1 + k * 0.055)), Vector3(0.16, 0.19 + 0.02 * (k % 3), 0.04), mat("", [Color(0.5, 0.2, 0.15), Color(0.2, 0.3, 0.45), Color(0.75, 0.65, 0.4), Color(0.25, 0.4, 0.3)][(k + i) % 4]))
	cyl(W.call(Vector3(1.52, 0.83, -0.72)), 0.035, 0.09, mat("", Color(0.8, 0.3, 0.2)))
## ta cellule : télévision, téléphone mural, grille d'aération, balance, carnet, chaussures
func _chez_moi(W: Callable, B: Basis, c: Vector3) -> void:
	var noir := mat("", Color(0.05, 0.05, 0.055), 1, 0.3); ecran = StandardMaterial3D.new(); ecran.albedo_color = Color.BLACK; ecran.emission_enabled = true; ecran.emission_texture = load("res://assets/tex/ecrans.webp"); ecran.emission_energy_multiplier = 0.0; ecran.uv1_scale = Vector3(1.5, 1.0, 1)
	b(W.call(Vector3(1.72, 2.02, -1.62)), Vector3(0.36, 0.03, 0.62), fer); b(W.call(Vector3(1.74, 2.26, -1.62)), Vector3(0.34, 0.44, 0.56), noir)
	var e := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.48, 0.36); e.mesh = q; e.material_override = ecran; e.position = W.call(Vector3(1.565, 2.27, -1.62)); e.rotation.y = -PI / 2; add_child(e)
	b(W.call(Vector3(1.88, 1.42, 0.12)), Vector3(0.07, 0.32, 0.22), noir); b(W.call(Vector3(1.82, 1.44, 0.17)), Vector3(0.07, 0.24, 0.06), mat("", Color(0.15, 0.15, 0.16), 1, 0.25)); for k in 9: b(W.call(Vector3(1.84, 1.38 + 0.035 * (k / 3), 0.04 + 0.03 * (k % 3))), Vector3(0.01, 0.02, 0.02), inox)
	b(W.call(Vector3(-1.90, 2.45, 0.55)), Vector3(0.04, 0.34, 0.5), fer); for k in 6: b(W.call(Vector3(-1.87, 2.32 + k * 0.05, 0.55)), Vector3(0.02, 0.018, 0.44), inox)
	table_n = Node3D.new(); table_n.position = W.call(Vector3(1.58, 0.785, -1.2)); add_child(table_n); balance_n = Node3D.new(); balance_n.position = Vector3(0, 0, 0.12); table_n.add_child(balance_n)   # la balance et ce qu'on prépare
	for z in [[Vector3(0, 0.02, 0), Vector3(0.18, 0.04, 0.2), noir], [Vector3(0, 0.05, 0), Vector3(0.15, 0.012, 0.16), inox], [Vector3(-0.095, 0.025, 0), Vector3(0.004, 0.022, 0.08), lum(Color(0.3, 1.0, 0.5), 1.5)]]: var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = z[1]; m.mesh = bm; m.material_override = z[2]; m.position = z[0]; balance_n.add_child(m)
	b(W.call(Vector3(-1.05, 0.04, 1.4)), Vector3(0.10, 0.08, 0.28), mat("", Color(0.85, 0.85, 0.85))); b(W.call(Vector3(-1.22, 0.04, 1.42)), Vector3(0.10, 0.08, 0.28), mat("", Color(0.85, 0.85, 0.85))); b(W.call(Vector3(-1.72, 0.28, 1.35)), Vector3(0.4, 0.56, 0.7), mat("bois", Color(0.7, 0.62, 0.5), 0.6), true); b(W.call(Vector3(-1.72, 0.60, 1.35)), Vector3(0.36, 0.1, 0.5), mat("", Color(0.35, 0.38, 0.44), 1, 1.0))
	for k in [["matelas", Vector3(-1.0, 0.62, -0.9)], ["lit", Vector3(-1.0, 0.2, -0.4)], ["grille", Vector3(-1.8, 2.35, 0.55)], ["chasse", Vector3(1.65, 0.75, 1.15)], ["table", Vector3(1.5, 0.85, -1.15)], ["tele", Vector3(1.6, 2.1, -1.62)], ["tel", Vector3(1.8, 1.4, 0.12)], ["lavabo", Vector3(1.6, 1.0, 1.82)], ["dormir", Vector3(-1.2, 0.7, -1.5)], ["porte", Vector3(-0.9, 0.1, 1.75)]]: pts[k[0]] = W.call(k[1])
	pts.arrivee = W.call(Vector3(0.1, 0, 1.0))
func television(o_: bool) -> void: ecran.emission_energy_multiplier = 1.6 if o_ else 0.0
## les pochons posés sur la table se voient
func montrer(P: Dictionary) -> void:
	for n in table_n.get_children(): if n != balance_n: n.queue_free()
	var i := 0
	for d in ["herbe", "cocaine", "ecstasy"]:
		var c := mat("", Color(Empire.DROGUES[d].coul), 1, 0.9)
		if P.vrac.has(d): var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.05 + 0.02 * minf(2, P.vrac[d].g / 40.0); s.height = s.radius; m.mesh = s; m.material_override = c; m.position = Vector3(0.02, 0.01, -0.20 - i * 0.12); table_n.add_child(m)
		var n: int = (P.pochons[d].n if P.pochons.has(d) else 0) + (P.doses[d].n if P.doses.has(d) else 0)
		for k in mini(18, n): var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(0.035, 0.016, 0.045); m.mesh = x; m.material_override = c; m.position = Vector3(-0.2 + 0.045 * (k % 6), 0.01 + 0.017 * (k / 18), -0.05 - i * 0.16 - 0.055 * (k / 6)); m.rotation.y = k * 1.3; table_n.add_child(m)
		i += 1
func porte(i: int, ouverte: bool, dt: float) -> void:
	var q: Array = portes[i]; if not i in ouvertes: ouverte = false
	q[0].position.x = lerpf(q[0].position.x, q[2] if ouverte else q[1], 1 - exp(-dt * 5)); if q[4] != ouverte: q[4] = ouverte; claque.emit(q[0].global_position); (q[3] as CollisionShape3D).set_deferred("disabled", ouverte)

# ───── la cour
func _cour() -> void:
	var z0 := 40.0; var z1 := 68.0; var X := 17.0; var bet := mat("beton", Color(0.80, 0.79, 0.75), 0.22); b(Vector3(0, -0.05, 54), Vector3(X * 2, 0.1, 28), mat("beton_sol", Color(0.70, 0.71, 0.70), 0.25, 0.9))
	for q in [[Vector3(0, 2.6, z0 - 0.15), Vector3(X * 2 + 0.6, 5.2, 0.3)], [Vector3(0, 2.6, z1 + 0.15), Vector3(X * 2 + 0.6, 5.2, 0.3)], [Vector3(-X - 0.15, 2.6, 54), Vector3(0.3, 5.2, 28)], [Vector3(X + 0.15, 2.6, 54), Vector3(0.3, 5.2, 28)]]: b(q[0], q[1], bet, true)
	b(Vector3(0, 7.5, z0 - 3.5), Vector3(X * 2 + 0.6, 15, 6.4), mat("brique_claire", Color(0.86, 0.82, 0.76), 0.35))   # le bâtiment, avec ses fenêtres à barreaux
	for y in 4: for i in 11: b(Vector3(-15 + i * 3.0, 6.4 + y * 2.3, z0 - 0.28), Vector3(1.1, 1.2, 0.06), lum(Color(0.16, 0.20, 0.26), 0.25) if (i * 7 + y * 3) % 5 else lum(Color(1.0, 0.86, 0.6), 0.8)); for k in 5: b(Vector3(-15.4 + i * 3.0 + k * 0.2, 6.4 + y * 2.3, z0 - 0.22), Vector3(0.03, 1.2, 0.03), fer)
	for q in [-1.0, 1.0]:   # barbelés en rouleaux
		for i in 70: var a := i * 0.4; cyl(Vector3(q * X, 5.45 + sin(a * 5.0) * 0.22, z0 + a), 0.012, 0.42, inox, Basis(Vector3.RIGHT, a * 5.0) * Basis(Vector3.BACK, PI / 2 * (i % 2)))
	for i in 85: var a := i * 0.4; cyl(Vector3(-X + a, 5.45 + sin(a * 5.0) * 0.22, z1), 0.012, 0.42, inox, Basis(Vector3.BACK, a * 5.0))
	for q in [-1.0, 1.0]:   # miradors
		var c := Vector3(q * (X + 1.6), 0, z1 + 1.6); b(c + Vector3(0, 3.6, 0), Vector3(1.4, 7.2, 1.4), bet); b(c + Vector3(0, 8.0, 0), Vector3(2.6, 1.7, 2.6), mat("", Color(0.25, 0.32, 0.36), 1, 0.2, 0.3)); b(c + Vector3(0, 9.0, 0), Vector3(3.0, 0.2, 3.0), bet)
	var bl := mat("", Color(0.86, 0.86, 0.82), 1, 0.9)
	for q in [[0, 47.0, 14, 0.08], [0, 61.0, 14, 0.08], [-7, 54.0, 0.08, 14], [7, 54.0, 0.08, 14], [0, 54.0, 14, 0.08]]: b(Vector3(q[0], 0.006, q[1]), Vector3(q[2], 0.004, q[3]), bl)
	for k in 28: var a := k * TAU / 28; b(Vector3(cos(a) * 1.8, 0.006, 54 + sin(a) * 1.8), Vector3(0.08, 0.004, 0.42), bl, false, -a)
	for s in [-1.0, 1.0]: cyl(Vector3(s * 7.6, 1.8, 54), 0.07, 3.6, fer); b(Vector3(s * 7.3, 3.2, 54), Vector3(0.06, 1.0, 1.5), bl); cyl(Vector3(s * 6.95, 2.95, 54), 0.23, 0.03, mat("", Color(0.85, 0.3, 0.1))); mur(Vector3(s * 7.6, 1.5, 54), Vector3(0.3, 3, 0.3))
	for q in [[-13.5, 45.0], [-13.5, 51.0], [13.5, 46.0]]: pose("wooden_picnic_table", Vector3(q[0], 0, q[1]), PI / 2)
	for i in 4: pose("painted_wooden_bench", Vector3(-9 + i * 6, 0, 66.9), PI, 1.3)
	for i in 3: cyl(Vector3(11 + i * 1.5, 1.15 + i * 0.12, 63.5), 0.04, 2.3 + i * 0.24, inox)
	for i in 2: b(Vector3(11.75 + i * 1.5, 2.3 + i * 0.24, 63.5), Vector3(1.5, 0.05, 0.05), inox)
	b(Vector3(15.6, 0.5, 60), Vector3(1.6, 0.1, 0.5), mat("cuir", Color(0.3, 0.1, 0.1)), true); cyl(Vector3(15.6, 0.95, 60), 0.025, 1.9, inox, Basis(Vector3.BACK, PI / 2)); for s in [-1.0, 1.0]: cyl(Vector3(15.6 + s * 0.85, 0.95, 60), 0.2, 0.12, fer, Basis(Vector3.BACK, PI / 2))
	b(Vector3(0, 1.15, z0 + 0.04), Vector3(1.3, 2.3, 0.08), porte_m); texte(Vector3(0, 2.6, z0 + 0.02), 0, "RETOUR EN CELLULE", 0.24); texte(Vector3(-8, 3.4, z1 - 0.02), PI, "NE PAS APPROCHER DU MUR", 0.4, Color(0.6, 0.12, 0.1)); pts.retour = Vector3(0, 0, z0 + 1.2); pts.mur = Vector3(4.0, 0, z1 - 2.6); finir()
