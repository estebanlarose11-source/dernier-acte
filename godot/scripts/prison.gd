class_name Prison extends Piece
## La maison d'arrêt : une nef de trois étages et quatre-vingt-quatre cellules, les escaliers, les coursives, la grande cour, le réfectoire et le cachot.
## Repère local : la nef va de x = −36 à 20, z = −4 à 4 ; les cellules sont derrière, jusqu'à |z| = 8,5 ; un étage fait 3,1 m.
## La cour commence à z = 40, le réfectoire est autour de z = −50, le cachot autour de z = −80.
const ET := 3.1
const LARGE := 4.0
const N := 14                  # cellules par côté et par étage : 0-13 au nord, 14-27 au sud, puis l'étage au-dessus
const NIV := 3
const X0 := -36.0
const MOI := 8                 # ta cellule : en bas, au nord
const COUR := Rect2(-26, 40, 52, 44)
const REF := Vector3(-8, 0, -50)
const TROU := Vector3(0, 0, -80)
var ouvertes := [MOI]
signal claque(ou: Vector3)     # une porte de cellule qui roule
var portes := {}               # cellule -> [porte, x fermé, x ouvert, collision]
var barres: Array = []      # la barre de chaque banc : cachée quand quelqu'un l'a en main
var pts := {}                  # repères : lit, wc, table, tele, tel, grille, chasse, matelas, souslit, cour, retour, mur…
var mu: Material; var mb: Material; var so: Material; var fer: Material; var inox: Material; var porte_m: Material; var jaune: Material
var ecran: StandardMaterial3D
var soleil := DirectionalLight3D.new()
var balance_n: Node3D
var table_n: Node3D

var postes := {"nef": [], "cour": [], "refec": []}   # où un détenu peut se mettre : [place, cap, ce qu'il y fait]
var foot: MeshInstance3D       # le ballon de la cour
var sac_: Node3D               # le sac de frappe

static func niveau(i: int) -> int: return i / (N * 2)
static func numero(i: int) -> int: return (niveau(i) + 1) * 100 + i % (N * 2) + 1
static func centre(i: int) -> Vector3: var s := -1.0 if (i / N) % 2 == 0 else 1.0; return Vector3(X0 + 2.0 + (i % N) * LARGE, niveau(i) * ET, s * 6.3)
static func seuil(i: int) -> Vector3: var c := centre(i); return Vector3(c.x - 0.9, c.y, signf(c.z) * 3.3)
## où l'on se trouve : nef, cour, refec ou cachot
static func zone(p: Vector3) -> String: return "cour" if p.z > 30 else ("nef" if p.z > -20 else ("refec" if p.z > -65 else "cachot"))
func _init() -> void:
	super._init(); Maison.charger(); o = Vector3(0, -400, 0); position = o; g.seed = 77; env.background_color = Color(0.55, 0.64, 0.74); env.ambient_light_energy = 0.42; env.ambient_light_color = Color(0.86, 0.90, 0.95); env.fog_enabled = true; env.fog_light_color = Color(0.55, 0.6, 0.62); env.fog_density = 0.0035; env.fog_sky_affect = 0.0
	var ci := ShaderMaterial.new(); ci.shader = load("res://shaders/ville_ciel.gdshader"); var sk := Sky.new(); sk.sky_material = ci; sk.radiance_size = Sky.RADIANCE_SIZE_64; env.background_mode = Environment.BG_SKY; env.sky = sk; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED   # un vrai ciel au-dessus de la cour
	for q in [["haut", Color("2c5da4")], ["bas", Color("c9d2dc")], ["lueur", Color("ffe0b0")], ["nuage", Color("fff4e8")], ["soleil", Vector3(0.36, 0.78, 0.51)], ["couvert", 0.55]]: ci.set_shader_parameter(q[0], q[1])
	mu = mat("peinture_usee", Color(1.0, 0.98, 0.88), 0.45, 0.9); mb = mat("peinture_usee", Color(0.42, 0.60, 0.56), 0.45, 0.6); so = mat("sol_use", Color(1.5, 1.55, 1.5), 0.35, 0.65); fer = mat("", Color(0.30, 0.36, 0.38), 1, 0.45, 0.5); inox = mat("", Color(0.66, 0.68, 0.69), 1, 0.35, 0.3); porte_m = mat("peinture_usee", Color(0.30, 0.56, 0.72), 0.8, 0.5, 0.2); jaune = mat("", Color(0.85, 0.66, 0.12), 1, 0.5)
	for q in Taule.GARS: if not q[5] in ouvertes: ouvertes.append(q[5])
	_nef(); for i in N * 2 * NIV: _cellule(i)
	_cour(); _refectoire(); _cachot(); finir(); soleil.light_energy = 0.0; soleil.shadow_enabled = Reglages.v.q > 0; soleil.rotation = Vector3(-0.9, 0.6, 0); soleil.directional_shadow_max_distance = 70; soleil.light_color = Color(1, 0.93, 0.82); add_child(soleil)
## le sol sous les pieds (repère local) : le plus haut des planchers qu'on peut atteindre d'un pas
func sol(x: float, z: float, y: float) -> float:
	if z > 20 or z < -12: return 0.0
	var h := 0.0; var L := []
	if x > 9.0 and x < 16.0 and z > -2.5 and z < -1.1: L.append(clampf((x - 9.0) / 6.6, 0, 1) * ET)
	if x > 9.0 and x < 15.9 and z > 1.1 and z < 2.5: L.append(ET + clampf((15.6 - x) / 6.6, 0, 1) * ET)
	if absf(z) > 2.6: L.append(ET); L.append(ET * 2)
	if x > 15.9: L.append(ET)
	if x > 7.4 and x < 9.05: L.append(ET * 2)
	for k in L: if k <= y + 0.6: h = maxf(h, k)
	return h
func _rampe(a: Vector3, z: Vector3) -> void:   # un garde-corps entre deux points, et le mur invisible qui va avec
	var d := z - a; var l := d.length(); var c := (a + z) / 2; var t := Vector3(l, 0.05, 0.05) if absf(d.x) > absf(d.z) else Vector3(0.05, 0.05, l)
	for y in [0.10, 0.55, 1.08]: b(c + Vector3(0, y, 0), t, fer)
	var n := int(l / 0.5); for i in n + 1: b(a + d * (i / float(maxi(1, n))) + Vector3(0, 0.55, 0), Vector3(0.035, 1.1, 0.035), fer)
	mur(c + Vector3(0, 0.9, 0), Vector3(maxf(0.12, t.x), 1.8, maxf(0.12, t.z)))
func _volee(y: float, z: float, sens: float) -> void:   # un escalier de fer, de 9 à 15,6 m ; sens −1 : il monte vers l'ouest
	for i in 18: var x := 9.2 + i * 0.367; b(Vector3(x if sens > 0 else 24.6 - x, y + (i + 0.5) * ET / 18.0, z), Vector3(0.36, 0.06, 1.4), fer)
	for q in [-0.72, 0.72]:
		for i in 7: var x := 9.4 + i * 1.0; b(Vector3(x if sens > 0 else 24.6 - x, y + i * 0.47 + 0.55, z + q), Vector3(0.04, 1.1, 0.04), fer)
		var m := Vector3(12.3, y + ET / 2 + 1.0, z + q); var a := atan2(ET, 6.6) * sens; var x := BoxMesh.new(); x.size = Vector3(7.3, 0.05, 0.05); (lots[fer] as SurfaceTool).append_from(x, 0, Transform3D(Basis(Vector3.BACK, a), m)); x = BoxMesh.new(); x.size = Vector3(7.3, 0.24, 0.05); (lots[fer] as SurfaceTool).append_from(x, 0, Transform3D(Basis(Vector3.BACK, a), m - Vector3(0, 1.05, 0)))
		mur(Vector3(12.6, y + (ET + 1.2) / 2, z + q), Vector3(6.2, ET + 1.2, 0.06))
func _nef() -> void:
	var L := 20.0 - X0; var XC := (20.0 + X0) / 2; var top := ET * NIV + 0.55; var dalle := mat("beton_sol", Color(0.75, 0.76, 0.76), 0.4); var gris := mat("beton", Color(0.8, 0.82, 0.84), 0.25); var lin := [Color(0.75, 0.73, 0.68), Color(0.30, 0.38, 0.52), Color(0.52, 0.28, 0.24), Color(0.30, 0.42, 0.34), Color(0.20, 0.20, 0.23)]
	b(Vector3(XC, -0.05, 0), Vector3(L + 0.4, 0.1, 17.4), so); b(Vector3(XC, top, 0), Vector3(L + 0.4, 0.1, 17.4), gris)
	for x in [20.1, X0 - 0.1]: b(Vector3(x, top / 2, 0), Vector3(0.2, top + 0.2, 17.2), mu, true); b(Vector3(x + (0.11 if x < 0 else -0.11), 0.62, 0), Vector3(0.02, 1.24, 8.0), mb)
	for s in [-1.0, 1.0]:
		b(Vector3(XC, 0.004, s * 2.45), Vector3(L, 0.006, 0.09), jaune)   # la ligne à ne pas franchir
		for e in range(1, NIV):
			b(Vector3(XC, ET * e - 0.1, s * 3.3), Vector3(L, 0.2, 1.4), dalle); b(Vector3(XC, ET * e - 0.1, s * 2.62), Vector3(L, 0.26, 0.06), jaune)
			if e == 1: _rampe(Vector3(X0, ET, s * 2.65), Vector3(15.8, ET, s * 2.65))
			else: _rampe(Vector3(X0, ET * e, s * 2.65), Vector3(7.4, ET * e, s * 2.65)); _rampe(Vector3(9.05, ET * e, s * 2.65), Vector3(20, ET * e, s * 2.65))
			for i in 9: var x := X0 + 3.0 + ((i * 7 + e * 3 + int(s)) % 13) * 3.1; b(Vector3(x, ET * e + 0.72, s * 2.61), Vector3(0.62 + 0.2 * (i % 3), 0.72, 0.03), mat("", lin[(i + e) % 5], 1, 1.0)); b(Vector3(x, ET * e + 1.10, s * 2.65), Vector3(0.62 + 0.2 * (i % 3), 0.03, 0.12), mat("", lin[(i + e) % 5], 1, 1.0))   # le linge qui sèche
		for i in N + 1: b(Vector3(X0 + i * LARGE, top / 2, s * 4.02), Vector3(0.22, top, 0.14), mu)
		for q in [0.0, 0.16]: b(Vector3(XC, top - 0.55 - q, s * 3.85), Vector3(L, 0.09, 0.09), mat("", Color(0.62, 0.20, 0.14) if q == 0.0 else Color(0.55, 0.57, 0.58), 1, 0.5, 0.4))   # tuyaux
	b(Vector3(17.95, ET - 0.1, 0), Vector3(4.1, 0.2, 5.4), dalle); _rampe(Vector3(15.92, ET, -1.05), Vector3(15.92, ET, 1.05))
	b(Vector3(8.2, ET * 2 - 0.1, 0), Vector3(1.65, 0.2, 5.4), dalle); _rampe(Vector3(7.42, ET * 2, -2.6), Vector3(7.42, ET * 2, 2.6)); _rampe(Vector3(9.03, ET * 2, -2.6), Vector3(9.03, ET * 2, 1.0))
	b(Vector3(9.0, 0, 0), Vector3(0.01, 0.01, 0.01), fer); _volee(0.0, -1.8, 1.0); _volee(ET, 1.8, -1.0); mur(Vector3(14.6, 1.0, -1.8), Vector3(2.4, 2.0, 1.3))
	for i in 7:   # verrière et tubes
		var x := X0 + 4.0 + i * 8.0; b(Vector3(x, top - 0.08, 0), Vector3(5.0, 0.06, 2.4), lum(Color(0.80, 0.90, 1.0), 1.3)); for k in 6: b(Vector3(x - 2.5 + k, top - 0.13, 0), Vector3(0.05, 0.05, 2.4), fer)
		lampe(Vector3(x, top - 1.4, 0), Color(0.86, 0.93, 1.0), 3.6, 15.0, i % 2 == 0)
		for s in [-1.0, 1.0]: for e in range(1, NIV): b(Vector3(x, ET * e - 0.24, s * 3.3), Vector3(1.2, 0.05, 0.12), lum(Color(0.95, 1.0, 0.95), 2.2))
		if i % 2: _camera_(Vector3(x, ET * 2 - 0.5, 3.92 if i % 4 == 1 else -3.92), 0.0 if i % 4 == 1 else PI)
	# le poste des surveillants : cabine vitrée au bout, écrans, clés
	var vitre := StandardMaterial3D.new(); vitre.albedo_color = Color(0.55, 0.75, 0.78, 0.22); vitre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vitre.roughness = 0.08; vitre.metallic = 0.4; var noir := mat("", Color(0.08, 0.08, 0.09)); var w := X0 + 2.9
	b(Vector3(w, 0.5, 0), Vector3(0.12, 1.0, 2.6), mb); b(Vector3(w, 1.65, 0), Vector3(0.04, 1.3, 2.6), vitre); b(Vector3(w, 2.38, 0), Vector3(0.14, 0.16, 2.7), fer); mur(Vector3(w, 1.2, 0), Vector3(0.14, 2.4, 2.6))
	for s in [-1.0, 1.0]: b(Vector3(w - 1.45, 0.5, s * 1.3), Vector3(2.9, 1.0, 0.12), mb); b(Vector3(w - 1.45, 1.65, s * 1.3), Vector3(2.9, 1.3, 0.04), vitre); b(Vector3(w - 1.45, 2.38, s * 1.3), Vector3(2.9, 0.16, 0.14), fer); mur(Vector3(w - 1.45, 1.2, s * 1.3), Vector3(2.9, 2.4, 0.14)); b(Vector3(w, 1.2, s * 1.3), Vector3(0.1, 2.4, 0.1), fer)
	b(Vector3(w - 1.45, 2.48, 0), Vector3(3.0, 0.06, 2.8), mu); b(Vector3(w - 0.42, 0.86, 0), Vector3(0.7, 0.05, 2.2), mat("bois", Color(0.7, 0.62, 0.5), 0.6))
	for k in 3: b(Vector3(w - 0.35, 1.12, -0.7 + k * 0.7), Vector3(0.05, 0.36, 0.52), noir); b(Vector3(w - 0.38, 1.12, -0.7 + k * 0.7), Vector3(0.01, 0.30, 0.46), lum(Color(0.35, 0.55, 0.62), 0.9))
	texte(Vector3(w + 0.09, 2.38, 0), PI / 2, "SURVEILLANCE", 0.20, Color(0.92, 0.9, 0.82)); pts.brac = Vector3(w + 0.9, 0, 0.4)
	# la grille vers la cour, au bout de la nef, sous la passerelle ; de l'autre côté, le réfectoire
	for i in 12: b(Vector3(19.9, 1.15, -1.1 + i * 0.2), Vector3(0.05, 2.3, 0.05), porte_m)
	for y in [0.1, 1.2, 2.3]: b(Vector3(19.88, y, 0), Vector3(0.08, 0.1, 2.5), porte_m)
	texte(Vector3(19.92, 2.62, 0), -PI / 2, "PROMENADE", 0.26, Color(0.1, 0.16, 0.2)); pts.cour = Vector3(18.7, 0, 0)
	b(Vector3(X0 + 0.05, 1.1, 3.1), Vector3(0.08, 2.2, 1.3), porte_m); b(Vector3(X0 + 0.1, 1.5, 3.1), Vector3(0.05, 0.4, 0.5), vitre); texte(Vector3(X0 + 0.08, 2.42, 3.1), PI / 2, "RÉFECTOIRE", 0.20, Color(0.1, 0.16, 0.2)); pts.refec = Vector3(X0 + 1.1, 0, 3.1)
	texte(Vector3(X0 + 0.08, 6.4, 0), PI / 2, "BÂTIMENT A", 0.9, Color(0.25, 0.36, 0.38)); cyl(Vector3(X0 + 0.08, 5.0, 0), 0.34, 0.06, mat("", Color(0.93, 0.93, 0.9)), Basis(Vector3.BACK, PI / 2)); b(Vector3(X0 + 0.13, 5.10, 0), Vector3(0.01, 0.22, 0.025), noir); b(Vector3(X0 + 0.13, 5.0, 0.08), Vector3(0.01, 0.025, 0.18), noir)
	for q in [-29.0, -23.0, -10.0]:   # tables du bloc
		b(Vector3(q, 0.74, 0), Vector3(1.6, 0.05, 0.8), inox); b(Vector3(q, 0.36, 0), Vector3(0.12, 0.72, 0.12), fer); mur(Vector3(q, 0.6, 0), Vector3(1.6, 1.2, 0.8))
		for s in [-1.0, 1.0]:
			b(Vector3(q, 0.45, s * 0.75), Vector3(1.5, 0.05, 0.3), inox); for k in [-0.6, 0.6]: b(Vector3(q + k, 0.22, s * 0.75), Vector3(0.05, 0.44, 0.2), fer)
			for k in [-0.4, 0.4]: postes.nef.append([Vector3(q + k, 0, s * 0.75), PI if s > 0 else 0.0, "assis"])
		for k in 7: b(Vector3(q - 0.5 + 0.16 * k, 0.77, 0.15 * ((k * 5) % 3 - 1)), Vector3(0.06, 0.004, 0.09), mat("", Color(0.93, 0.92, 0.88) if k % 3 else Color(0.6, 0.15, 0.12)), false, k * 0.7)
	# le ping-pong, le baby-foot, la télé, les chariots, les poubelles, les panneaux
	var P := -16.5; b(Vector3(P, 0.76, 0), Vector3(2.74, 0.04, 1.52), mat("", Color(0.10, 0.26, 0.42), 1, 0.4)); b(Vector3(P, 0.785, 0), Vector3(2.74, 0.004, 0.03), mat("", Color(0.93, 0.93, 0.9))); b(Vector3(P, 0.86, 0), Vector3(0.02, 0.15, 1.7), mat("", Color(0.9, 0.9, 0.9))); mur(Vector3(P, 0.6, 0), Vector3(2.7, 1.2, 1.5))
	for k in [Vector2(-1.1, -0.6), Vector2(1.1, -0.6), Vector2(-1.1, 0.6), Vector2(1.1, 0.6)]: b(Vector3(P + k.x, 0.37, k.y), Vector3(0.06, 0.74, 0.06), fer)
	postes.nef.append([Vector3(P - 1.8, 0, 0), PI / 2, "ping"]); postes.nef.append([Vector3(P + 1.8, 0, 0), -PI / 2, "ping"])
	var F := 2.0; pose("m:babyfoot", Vector3(F, 0, 0), 0.0)
	for s in [-1.0, 1.0]: postes.nef.append([Vector3(F + s * 0.3, 0, s * 0.85), PI if s > 0 else 0.0, "ping"])
	b(Vector3(-4.0, 2.55, 0), Vector3(0.14, 0.75, 1.25), noir); b(Vector3(-4.08, 2.55, 0), Vector3(0.01, 0.64, 1.12), lum(Color(0.42, 0.55, 0.72), 1.1)); for z in [-0.5, 0.5]: b(Vector3(-4.0, 6.2, z), Vector3(0.03, 6.6, 0.03), fer)
	for k in 5: pose("dining_chair_02", Vector3(-6.4 - (k % 2) * 0.9, 0, -1.3 + k * 0.65), -PI / 2 + 0.2 * (k % 3 - 1), 1.0, false); postes.nef.append([Vector3(-6.4 - (k % 2) * 0.9, 0, -1.3 + k * 0.65), PI / 2, "assis_bas"])
	for q in [Vector3(6.2, 0, 2.2), Vector3(-20.0, 0, -2.2), Vector3(-32.0, 0, 2.2)]: pose("metal_trash_can", q, 0.4)
	b(Vector3(-13.0, 0.55, 2.15), Vector3(1.3, 0.8, 0.7), mat("", Color(0.30, 0.42, 0.55), 1, 1.0)); b(Vector3(-13.0, 1.0, 2.15), Vector3(1.1, 0.25, 0.55), mat("", Color(0.86, 0.85, 0.80), 1, 1.0)); mur(Vector3(-13.0, 0.6, 2.15), Vector3(1.3, 1.2, 0.7))   # le chariot de linge
	for k in 3: b(Vector3(5.2, 0.35 + k * 0.4, -2.0), Vector3(1.1, 0.03, 0.6), inox); for z in 3: b(Vector3(4.9 + z * 0.3, 0.40 + k * 0.4, -2.0), Vector3(0.24, 0.06, 0.34), mat("", Color(0.62, 0.55, 0.42)))
	mur(Vector3(5.2, 0.6, -2.0), Vector3(1.1, 1.2, 0.6))
	for s in [-1.0, 1.0]:   # sur le mur du fond : téléphones et panneau d'affichage
		pass
	for k in 3: b(Vector3(19.94, 1.45, -3.6 + k * 0.62 + (4.6 if k == 2 else 0.0)), Vector3(0.12, 0.42, 0.28), noir); b(Vector3(19.86, 1.47, -3.66 + k * 0.62 + (4.6 if k == 2 else 0.0)), Vector3(0.07, 0.26, 0.07), mat("", Color(0.2, 0.2, 0.22)))
	b(Vector3(19.96, 4.75, 0), Vector3(0.05, 1.2, 2.4), mat("liege", Color.WHITE, 0.8)); for k in 6: b(Vector3(19.92, 4.6 + 0.3 * (k % 2), -0.95 + k * 0.38), Vector3(0.01, 0.4, 0.29), mat("", [Color(0.95, 0.94, 0.9), Color(0.95, 0.88, 0.6), Color(0.75, 0.86, 0.92)][k % 3]), false, 0.0)
	for i in range(3, 40, 4): var x := X0 + 1.1 + (i % N) * LARGE; if x < 6 or x > 17: postes.nef.append([Vector3(x + 1.6, 0, -2.2 if i % 8 < 4 else 2.2), 0.0 if i % 8 < 4 else PI, ["", "talk", "ecoute"][i % 3]])
func _camera_(p: Vector3, r: float) -> void: var B := Basis(Vector3.UP, r); var bl := mat("", Color(0.88, 0.88, 0.86)); b(p, Vector3(0.12, 0.12, 0.12), bl); b(p + B * Vector3(0, -0.10, -0.22), Vector3(0.13, 0.13, 0.34), bl, false, r); b(p + B * Vector3(0, -0.10, -0.40), Vector3(0.09, 0.09, 0.02), mat("", Color(0.03, 0.03, 0.04), 1, 0.1), false, r)
## une affiche ou une photo scotchée au mur, à l'endroit
static var _aff := {}
func affiche(p: Vector3, r: float, t: Vector2, n: int) -> void:
	n = posmod(n, 11)
	if not _aff.has(n):
		var a := StandardMaterial3D.new(); a.roughness = 0.75; a.cull_mode = BaseMaterial3D.CULL_DISABLED; a.normal_enabled = true; a.normal_texture = load("res://assets/tex/fin_mat_n.webp"); a.normal_scale = 0.4
		if n < 3: a.albedo_texture = load("res://assets/tex/affiches.webp"); a.uv1_scale = Vector3(1 / 3.0, 1, 1); a.uv1_offset = Vector3(n / 3.0, 0, 0)
		else: a.albedo_texture = load("res://assets/tex/tableaux.webp"); a.uv1_scale = Vector3(0.242, 0.492, 1); a.uv1_offset = Vector3((n - 3) % 4 / 4.0 + 0.004, (n - 3) / 4 / 2.0 + 0.004, 0)
		_aff[n] = a
	var q := MeshInstance3D.new(); var s := QuadMesh.new(); s.size = t; q.mesh = s; q.material_override = _aff[n]; q.transform = Transform3D(Basis(Vector3.UP, r) * Basis(Vector3.BACK, sin(n * 5.0) * 0.05), p); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.visibility_range_end = 25.0; add_child(q)
static var _grille: StandardMaterial3D
static func grillage() -> StandardMaterial3D:   # une clôture en fil croisé, dessinée ici
	if _grille: return _grille
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8); im.fill(Color(0.6, 0.62, 0.63, 0))
	for x in 64: for k in range(-2, 3): im.set_pixel(x, posmod(x + k, 64), Color(0.62, 0.64, 0.65, 1)); im.set_pixel(x, posmod(63 - x + k, 64), Color(0.5, 0.52, 0.53, 1))
	im.generate_mipmaps(); var a := StandardMaterial3D.new(); a.albedo_texture = ImageTexture.create_from_image(im); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.uv1_triplanar = true; a.uv1_world_triplanar = true; a.uv1_scale = Vector3.ONE * 9.0; a.roughness = 0.5; a.metallic = 0.5; a.cull_mode = BaseMaterial3D.CULL_DISABLED; _grille = a; return a
func _cloture(a: Vector3, z: Vector3, h: float, barb := false) -> void:
	var d := z - a; var l := d.length(); var r := atan2(d.x, d.z); var c := (a + z) / 2; b(c + Vector3(0, h / 2, 0), Vector3(0.01, h, l), grillage(), false, r); mur(c + Vector3(0, h / 2, 0), Vector3(0.12, h, l), r)
	var n := maxi(1, roundi(l / 3.0)); for i in n + 1: cyl(a + d * (i / float(n)) + Vector3(0, h / 2, 0), 0.035, h, inox)
	b(c + Vector3(0, h, 0), Vector3(0.05, 0.05, l), inox, false, r)
	if barb: for i in int(l / 0.42): cyl(a + d.normalized() * (i * 0.42) + Vector3(0, h + 0.22 + sin(i * 2.0) * 0.12, 0), 0.010, 0.44, inox, Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, i * 2.0))
func _cellule(i: int) -> void:
	var c := centre(i); var s := signf(c.z); var y := c.y; var no := numero(i); var ouv := i in ouvertes; var B := Basis(Vector3.UP, 0.0 if s < 0 else PI); var W := func(p: Vector3) -> Vector3: return c + B * p     # dedans : z = −2,2 au fond, +2,2 côté porte
	var za := s * 4.06; var x0 := c.x - LARGE / 2; var pc := c.x + (-0.9 if s < 0 else 0.9) * 1.0; pc = c.x - 0.9
	if y > 0: b(Vector3(c.x, y - 0.1, s * 6.4), Vector3(LARGE, 0.2, 4.7), so)
	# façade : soubassement coloré, porte
	cloison(Vector2(x0, za), Vector2(x0 + LARGE, za), y, 1.25, mb, [[pc - x0, 1.0, 2.1]]); cloison(Vector2(x0, za), Vector2(x0 + LARGE, za), y + 1.25, ET - 1.25 + (0.55 if niveau(i) == NIV - 1 else 0.0), mu, [[pc - x0, 1.0, 0.85]])
	if ouv:
		var p := Node3D.new(); p.position = Vector3(pc, y, s * 3.93); add_child(p)
		for q in [[0.0, 1.05, 1.04, 2.1, porte_m, 0.07], [0.0, 1.55, 0.16, 0.22, inox, 0.09], [0.0, 0.95, 0.42, 0.10, fer, 0.09], [0.40, 1.02, 0.10, 0.26, jaune, 0.09]]: var n := MeshInstance3D.new(); var bn := BoxMesh.new(); bn.size = Vector3(q[2], q[3], q[5]); n.mesh = bn; n.material_override = q[4]; n.position = Vector3(q[0], q[1], 0); n.visibility_range_end = 45.0; p.add_child(n)
		portes[i] = [p, pc, pc + 1.05, mur(Vector3(pc, y + 1.05, s * 3.95), Vector3(1.0, 2.1, 0.14)), false]
	else:   # une porte qui ne s'ouvre jamais part avec les murs
		for q in [[0.0, 1.05, 1.04, 2.1, porte_m, 0.07], [0.0, 1.55, 0.16, 0.22, inox, 0.09], [0.0, 0.95, 0.42, 0.10, fer, 0.09], [0.40, 1.02, 0.10, 0.26, jaune, 0.09]]: b(Vector3(pc + q[0], y + q[1], s * 3.93), Vector3(q[2], q[3], q[5]), q[4])
		mur(Vector3(pc, y + 1.05, s * 3.95), Vector3(1.0, 2.1, 0.14))
	texte(Vector3(c.x + 0.45, y + 1.75, s * 3.985), 0.0 if s < 0 else PI, "%d" % no, 0.24, Color(0.92, 0.9, 0.82)); (get_child(-1) as Label3D).visibility_range_end = 24.0
	if not ouv: return
	# dedans
	b(W.call(Vector3(0, ET - 0.12, 0)), Vector3(LARGE, 0.06, 4.6), mu); b(Vector3(c.x, y + ET / 2, s * 8.55), Vector3(LARGE, ET, 0.14), mu, true)
	for q in [-1.0, 1.0]: b(Vector3(c.x + q * (LARGE / 2 - 0.03), y + ET / 2, s * 6.3), Vector3(0.1, ET, 4.5), mu, true); b(Vector3(c.x + q * (LARGE / 2 - 0.085), y + 0.62, s * 6.3), Vector3(0.012, 1.24, 4.4), mb)
	b(W.call(Vector3(0.3, 1.95, -2.16)), Vector3(1.1, 0.8, 0.04), lum(Color(0.72, 0.84, 1.0), 1.5)); for k in 8: b(W.call(Vector3(-0.2 + k * 0.143, 1.95, -2.11)), Vector3(0.03, 0.84, 0.03), fer)
	for k in 3: b(W.call(Vector3(0.3, 1.6 + k * 0.35, -2.11)), Vector3(1.14, 0.03, 0.03), fer)
	b(W.call(Vector3(0, ET - 0.2, 0.3)), Vector3(0.16, 0.07, 1.2), lum(Color(0.94, 1.0, 0.94), 1.8)); if i == MOI or i % 3 == 0: lampe(W.call(Vector3(0, 2.4, 0.2)), Color(0.94, 1.0, 0.92), 1.3, 4.6, i == MOI)
	_lit(W, B, i); _sanitaire(W, B); _table(W, B, i)
	for k in 5 if i == MOI else 2:
		var t: float = 0.28 + 0.1 * ((k * 7 + i) % 3); var p: Vector3 = W.call(Vector3(1.892, 1.35 + 0.28 * ((k * 5 + i) % 3), -1.6 + k * 0.42)); affiche(p, B.get_euler().y - PI / 2, Vector2(t, t * 1.35), k * 3 + i)
	if i == MOI: _chez_moi(W, B, c); return
	# un peu de vie : tapis, fil à linge, radio, bouteilles, rideau
	if i % 3 == 0: b(W.call(Vector3(0.1, 0.008, 0.2)), Vector3(1.1, 0.012, 1.7), mat("tapis", [Color(0.8, 0.5, 0.45), Color(0.5, 0.6, 0.75), Color(0.7, 0.7, 0.55)][i % 4 % 3], 0.5))
	if i % 2 == 0:
		b(W.call(Vector3(0.45, 2.32, -1.95)), Vector3(2.7, 0.012, 0.012), inox); for k in 4: b(W.call(Vector3(-0.5 + k * 0.42, 2.10 - 0.05 * (k % 2), -1.95)), Vector3(0.30, 0.42 + 0.1 * (k % 2), 0.02), mat("", [Color(0.85, 0.85, 0.82), Color(0.25, 0.3, 0.42), Color(0.5, 0.2, 0.18), Color(0.3, 0.3, 0.32)][(k + i) % 4], 1, 1.0))
	if i % 4 == 1: pose("boombox", W.call(Vector3(1.62, 0.785, -1.45)), PI / 2 * B.z.z, 0.8, false)
	for k in 3: cyl(W.call(Vector3(1.75, 1.72, -0.55 + k * 0.10)), 0.032, 0.16, mat("", [Color(0.2, 0.45, 0.3), Color(0.75, 0.75, 0.7), Color(0.65, 0.35, 0.15)][k]))
func _lit(W: Callable, B: Basis, i: int) -> void:   # deux couchettes en fer, contre le mur gauche, au fond
	var dr := mat("tapis", [Color(0.42, 0.50, 0.62), Color(0.55, 0.40, 0.33), Color(0.62, 0.60, 0.52)][i % 3], 0.8, 1.0); var ma := mat("rideau", Color(1.02, 1.02, 0.98), 1.2, 1.0)
	for y in [0.42, 1.52]:
		b(W.call(Vector3(-1.42, y, -1.15)), Vector3(0.92, 0.07, 2.0), fer); var ry := B.get_euler().y + 0.03 * ((i + int(y)) % 3 - 1); mou(W.call(Vector3(-1.42, y + 0.11, -1.15)), Vector3(0.88, 0.16, 1.96), ma, 0.0, 0.006); mou(W.call(Vector3(-1.40, y + 0.175, -0.83)), Vector3(0.95, 0.11, 1.34), dr, ry, 0.013); mou(W.call(Vector3(-1.40, y + 0.225, -1.44)), Vector3(0.93, 0.07, 0.26), ma, ry, 0.008); mou(W.call(Vector3(-1.42, y + 0.255, -1.86)), Vector3(0.58, 0.15, 0.36), ma, ry * 3.0, 0.012)
		b(W.call(Vector3(-0.97, y + 0.30, -0.55)), Vector3(0.03, 0.03, 0.9), fer)
	for y in [0.42, 1.52]: for k in 7: b(W.call(Vector3(-1.42, y - 0.045, -2.0 + k * 0.29)), Vector3(0.90, 0.02, 0.04), fer)
	for q in [Vector2(-1.86, -2.12), Vector2(-0.97, -2.12), Vector2(-1.86, -0.16), Vector2(-0.97, -0.16)]: b(W.call(Vector3(q.x, 0.95, q.y)), Vector3(0.05, 1.9, 0.05), fer)
	for k in 4: b(W.call(Vector3(-0.945, 0.35 + k * 0.3, -0.33)), Vector3(0.03, 0.03, 0.34), fer)
	mur(W.call(Vector3(-1.42, 0.9, -1.15)), Vector3(0.95, 1.8, 2.0))
func _sanitaire(W: Callable, B: Basis) -> void:   # bloc inox : toilettes et lavabo, derrière un muret
	b(W.call(Vector3(1.55, 0.62, 0.62)), Vector3(0.8, 1.24, 0.07), mb, true); var r := PI / 2 if B.z.z > 0 else -PI / 2; b(W.call(Vector3(1.78, 0.55, 1.15)), Vector3(0.22, 1.1, 0.75), inox, true); pose("m:wc_prison", W.call(Vector3(1.40, 0, 1.15)), -r, 0.86, false)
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
	b(W.call(Vector3(1.72, 2.02, -1.62)), Vector3(0.36, 0.03, 0.62), fer); pose("television_02", W.call(Vector3(1.72, 2.035, -1.62)), B.get_euler().y - PI / 2, 1.15, false)
	var e := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.30, 0.24); e.mesh = q; e.material_override = ecran; e.position = W.call(Vector3(1.565, 2.27, -1.62)); e.rotation.y = -PI / 2; add_child(e)
	b(W.call(Vector3(1.88, 1.42, 0.12)), Vector3(0.07, 0.32, 0.22), noir); b(W.call(Vector3(1.82, 1.44, 0.17)), Vector3(0.07, 0.24, 0.06), mat("", Color(0.15, 0.15, 0.16), 1, 0.25)); for k in 9: b(W.call(Vector3(1.84, 1.38 + 0.035 * (k / 3), 0.04 + 0.03 * (k % 3))), Vector3(0.01, 0.02, 0.02), inox)
	b(W.call(Vector3(-1.90, 2.45, 0.55)), Vector3(0.04, 0.34, 0.5), fer); for k in 6: b(W.call(Vector3(-1.87, 2.32 + k * 0.05, 0.55)), Vector3(0.02, 0.018, 0.44), inox)
	table_n = Node3D.new(); table_n.position = W.call(Vector3(1.58, 0.785, -1.2)); add_child(table_n); balance_n = Node3D.new(); balance_n.position = Vector3(0, 0, 0.12); table_n.add_child(balance_n)   # la balance et ce qu'on prépare
	for z in [[Vector3(0, 0.02, 0), Vector3(0.18, 0.04, 0.2), noir], [Vector3(0, 0.05, 0), Vector3(0.15, 0.012, 0.16), inox], [Vector3(-0.095, 0.025, 0), Vector3(0.004, 0.022, 0.08), lum(Color(0.3, 1.0, 0.5), 1.5)]]: var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = z[1]; m.mesh = bm; m.material_override = z[2]; m.position = z[0]; balance_n.add_child(m)
	b(W.call(Vector3(-1.05, 0.04, 1.4)), Vector3(0.10, 0.08, 0.28), mat("", Color(0.85, 0.85, 0.85))); b(W.call(Vector3(-1.22, 0.04, 1.42)), Vector3(0.10, 0.08, 0.28), mat("", Color(0.85, 0.85, 0.85))); pose("painted_wooden_nightstand", W.call(Vector3(-1.68, 0, 1.35)), B.get_euler().y + PI / 2); for k in 2: mou(W.call(Vector3(-1.68, 0.0, 1.35)) + Vector3(0, 0.655 + k * 0.07, 0), Vector3(0.34, 0.08, 0.42), mat("tapis", [Color(0.42, 0.46, 0.56), Color(0.62, 0.60, 0.55)][k], 0.8, 1.0), 0.08 * k, 0.01)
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
	var z0 := COUR.position.y; var z1 := COUR.end.y; var X := COUR.end.x; var zc := (z0 + z1) / 2; var pr := z1 - z0; var bet := mat("beton", Color(0.80, 0.79, 0.75), 0.22); var bl := mat("", Color(0.86, 0.86, 0.82), 1, 0.9); var noir := mat("", Color(0.07, 0.07, 0.08), 1, 0.6)
	b(Vector3(0, -0.05, zc), Vector3(X * 2, 0.1, pr), mat("beton_sol", Color(0.70, 0.71, 0.70), 0.25, 0.9))
	for q in [[Vector3(0, 3.0, z0 - 0.15), Vector3(X * 2 + 0.6, 6.0, 0.3)], [Vector3(0, 3.0, z1 + 0.15), Vector3(X * 2 + 0.6, 6.0, 0.3)], [Vector3(-X - 0.15, 3.0, zc), Vector3(0.3, 6.0, pr)], [Vector3(X + 0.15, 3.0, zc), Vector3(0.3, 6.0, pr)]]: b(q[0], q[1], bet, true)
	for i in 14: b(Vector3(-X + 2.0 + i * 3.7, 3.0, z1 - 0.06), Vector3(0.35, 6.0, 0.16), bet)
	for s in [-1.0, 1.0]: for i in 12: b(Vector3(s * (X - 0.06), 3.0, z0 + 2.0 + i * 3.7), Vector3(0.16, 6.0, 0.35), bet)
	b(Vector3(0, 9.0, z0 - 3.5), Vector3(X * 2 + 0.6, 18, 6.4), mat("brique_claire", Color(0.86, 0.82, 0.76), 0.35)); b(Vector3(0, 18.2, z0 - 3.4), Vector3(X * 2 + 1.2, 0.4, 7.2), bet)   # le bâtiment, avec ses fenêtres à barreaux
	for y in 4:
		b(Vector3(0, 5.45 + y * 2.9, z0 - 0.22), Vector3(X * 2, 0.16, 0.18), bet)
		for i in 17:
			var x := -24.0 + i * 3.0; b(Vector3(x, 6.9 + y * 2.9, z0 - 0.28), Vector3(1.1, 1.2, 0.06), lum(Color(0.16, 0.20, 0.26), 0.25) if (i * 7 + y * 3) % 5 else lum(Color(1.0, 0.86, 0.6), 0.8)); b(Vector3(x, 6.24 + y * 2.9, z0 - 0.18), Vector3(1.3, 0.08, 0.2), bet)
			for k in 5: b(Vector3(x - 0.4 + k * 0.2, 6.9 + y * 2.9, z0 - 0.22), Vector3(0.03, 1.2, 0.03), fer)
			if (i * 5 + y) % 4 == 0: b(Vector3(x + 0.2, 6.35 + y * 2.9, z0 - 0.12), Vector3(0.5, 0.7, 0.03), mat("", [Color(0.75, 0.73, 0.68), Color(0.52, 0.28, 0.24), Color(0.30, 0.38, 0.52)][i % 3], 1, 1.0))
	for q in [-1.0, 1.0]:   # barbelés en rouleaux
		for i in int(pr / 0.4): var a := i * 0.4; cyl(Vector3(q * X, 6.25 + sin(a * 5.0) * 0.22, z0 + a), 0.012, 0.42, inox, Basis(Vector3.RIGHT, a * 5.0) * Basis(Vector3.BACK, PI / 2 * (i % 2)))
	for i in int(X * 5.0): var a := i * 0.4; cyl(Vector3(-X + a, 6.25 + sin(a * 5.0) * 0.22, z1), 0.012, 0.42, inox, Basis(Vector3.BACK, a * 5.0))
	for q in [Vector2(-1, z1 + 1.6), Vector2(1, z1 + 1.6), Vector2(1, z0 + 9.0)]:   # miradors
		var c := Vector3(q.x * (X + 1.6), 0, q.y); var ve := mat("", Color(0.25, 0.32, 0.36), 1, 0.2, 0.3); b(c + Vector3(0, 4.0, 0), Vector3(1.4, 8.0, 1.4), bet); b(c + Vector3(0, 8.4, 0), Vector3(2.8, 0.8, 2.8), bet); b(c + Vector3(0, 9.4, 0), Vector3(2.6, 1.2, 2.6), ve); b(c + Vector3(0, 10.2, 0), Vector3(3.4, 0.2, 3.4), bet); for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: b(c + Vector3(k.x * 1.3, 9.4, k.y * 1.3), Vector3(0.12, 1.3, 0.12), fer)
		b(c + Vector3(-q.x * 1.5, 8.95, 0.4), Vector3(0.4, 0.4, 0.4), noir); b(c + Vector3(-q.x * 1.72, 8.95, 0.4), Vector3(0.04, 0.32, 0.32), lum(Color(1, 0.96, 0.86), 1.5))
	# la zone interdite, le long du mur du fond et des côtés
	_cloture(Vector3(-X + 2.2, 0, z1 - 2.4), Vector3(X - 2.2, 0, z1 - 2.4), 3.4, true); for s in [-1.0, 1.0]: _cloture(Vector3(s * (X - 2.2), 0, z0 + 0.1), Vector3(s * (X - 2.2), 0, z1 - 2.4), 3.4, true)
	for i in 5: var x := -18.0 + i * 9.0; b(Vector3(x, 1.9, z1 - 2.46), Vector3(1.5, 0.55, 0.03), mat("", Color(0.90, 0.88, 0.82))); texte(Vector3(x, 1.98, z1 - 2.48), PI, "NE PAS APPROCHER", 0.15, Color(0.6, 0.12, 0.1)); texte(Vector3(x, 1.80, z1 - 2.48), PI, "TIR DE SOMMATION", 0.10, Color(0.2, 0.2, 0.2))
	for q in [Vector2(-22.5, 62.0), Vector2(22.5, 62.0), Vector2(-9.0, 80.6), Vector2(9.0, 80.6)]:   # mâts : projecteurs, haut-parleur, caméra
		var c := Vector3(q.x, 0, q.y); cyl(c + Vector3(0, 4.0, 0), 0.10, 8.0, inox); mur(c + Vector3(0, 1.0, 0), Vector3(0.3, 2, 0.3)); b(c + Vector3(0, 7.9, 0), Vector3(1.8, 0.1, 0.1), fer); for k in 3: b(c + Vector3(-0.65 + k * 0.65, 8.15, 0), Vector3(0.46, 0.36, 0.2), noir)
		cyl(c + Vector3(0, 5.2, -0.3), 0.08, 0.4, mat("", Color(0.6, 0.62, 0.6)), Basis(Vector3.RIGHT, PI / 2), 0.24); _camera_(c + Vector3(0.16, 4.4, 0), 0.6 if q.x < 0 else -0.6)
	# la piste : un couloir peint qui fait le tour
	for d in [0.0, 1.5]:
		for s in [-1.0, 1.0]: b(Vector3(s * (22.6 - d), 0.018, 62.0), Vector3(0.08, 0.012, 34.0 - d * 2), bl); b(Vector3(0, 0.018, 62.0 + s * (17.0 - d)), Vector3(45.2 - d * 2, 0.012, 0.08), bl)
	# basket
	var cb := Vector3(-12.5, 0, 57.5); b(cb + Vector3(0, 0.002, 0), Vector3(16.4, 0.006, 13.4), mat("beton_sol", Color(0.55, 0.85, 0.72), 0.3, 0.9))
	for q in [[0, -6.5, 16, 0.08], [0, 6.5, 16, 0.08], [-8, 0.0, 0.08, 13], [8, 0.0, 0.08, 13], [0, 0.0, 0.08, 13], [-5.6, -1.8, 4.8, 0.08], [-5.6, 1.8, 4.8, 0.08], [5.6, -1.8, 4.8, 0.08], [5.6, 1.8, 4.8, 0.08], [-3.2, 0, 0.08, 3.6], [3.2, 0, 0.08, 3.6]]: b(cb + Vector3(q[0], 0.018, q[1]), Vector3(q[2], 0.012, q[3]), bl)
	for k in 28: var a := k * TAU / 28; b(cb + Vector3(cos(a) * 1.8, 0.018, sin(a) * 1.8), Vector3(0.08, 0.012, 0.42), bl, false, -a)
	for s in [-1.0, 1.0]:
		cyl(cb + Vector3(s * 8.4, 1.8, 0), 0.08, 3.6, fer); b(cb + Vector3(s * 8.0, 3.5, 0), Vector3(0.9, 0.08, 0.08), fer); b(cb + Vector3(s * 7.6, 3.45, 0), Vector3(0.05, 1.05, 1.8), bl); b(cb + Vector3(s * 7.56, 3.3, 0), Vector3(0.05, 0.45, 0.6), mat("", Color(0.75, 0.2, 0.12))); b(cb + Vector3(s * 7.545, 3.3, 0), Vector3(0.05, 0.36, 0.50), bl); mur(cb + Vector3(s * 8.4, 1.5, 0), Vector3(0.3, 3, 0.3))
		for k in 14: var a := k * TAU / 14; cyl(cb + Vector3(s * 7.27 + cos(a) * 0.23, 3.05, sin(a) * 0.23), 0.012, 0.11, mat("", Color(0.85, 0.3, 0.1)), Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI / 2)); cyl(cb + Vector3(s * 7.27 + cos(a) * 0.19, 2.86, sin(a) * 0.19), 0.006, 0.38, bl)
	pts.panier = cb + Vector3(7.27, 3.05, 0); pts.basket = cb + Vector3(3.4, 0, 0.2); for q in [[-3.5, 1.5, 1.2, "dribble"], [5.5, -2.6, 1.0, ""], [-5.8, -1.6, -1.2, "tir"], [-6.4, 2.4, 2.2, "talk"]]: postes.cour.append([cb + Vector3(q[0], 0, q[1]), q[2], q[3]])
	# le terrain de foot, grillagé sur deux côtés
	var cf := Vector3(12.0, 0, 70.5); b(cf + Vector3(0, 0.002, 0), Vector3(19.4, 0.006, 13.4), mat("beton_sol", Color(0.75, 0.95, 0.60), 0.3, 0.95)); for q in [[0, -6.5, 19, 0.08], [0, 6.5, 19, 0.08], [-9.5, 0, 0.08, 13], [9.5, 0, 0.08, 13], [0, 0, 0.08, 13], [-7.2, -2.6, 4.6, 0.08], [-7.2, 2.6, 4.6, 0.08], [7.2, -2.6, 4.6, 0.08], [7.2, 2.6, 4.6, 0.08], [-4.9, 0, 0.08, 5.2], [4.9, 0, 0.08, 5.2]]: b(cf + Vector3(q[0], 0.018, q[1]), Vector3(q[2], 0.012, q[3]), bl)
	for s in [-1.0, 1.0]:
		for k in [-1.0, 1.0]: cyl(cf + Vector3(s * 9.5, 1.0, k * 1.5), 0.05, 2.0, bl); cyl(cf + Vector3(s * 10.3, 0.5, k * 1.5), 0.03, 1.0, bl)
		b(cf + Vector3(s * 9.5, 2.0, 0), Vector3(0.1, 0.1, 3.1), bl); b(cf + Vector3(s * 10.3, 0.7, 0), Vector3(0.01, 1.4, 3.0), grillage()); mur(cf + Vector3(s * 10.3, 0.7, 0), Vector3(0.1, 1.4, 3.0))
	for q in [[-6.0, -2.0], [-1.5, 3.2], [3.2, -3.4], [6.8, 1.8], [0.5, -0.6]]: postes.cour.append([cf + Vector3(q[0], 0, q[1]), 0.0, "foot"])
	foot = MeshInstance3D.new(); var sb := SphereMesh.new(); sb.radius = 0.11; sb.height = 0.22; foot.mesh = sb; foot.material_override = mat("", Color(0.92, 0.91, 0.86), 1, 0.6); foot.position = cf + Vector3(0, 0.11, 0); add_child(foot)
	# la musculation : sol en caoutchouc, barres, bancs, sac, haltères
	var cm := Vector3(15.5, 0, 51.5); b(cm + Vector3(0, 0.01, 0), Vector3(14.0, 0.025, 12.0), mat("caoutchouc", Color(0.9, 0.9, 0.95), 0.6, 1.0)); pts.traction = []
	for i in 3:
		var h := 2.25; var x := -5.6 + i * 1.7; for k in [-0.75, 0.75]: cyl(cm + Vector3(x + k, h / 2, -4.6), 0.05, h, inox)
		cyl(cm + Vector3(x, h, -4.6), 0.02, 1.6, inox, Basis(Vector3.BACK, PI / 2)); pts.traction.append(cm + Vector3(x, 0, -4.62)); if i: postes.cour.append([cm + Vector3(x, 0, -4.62), 0.0, "traction"])
	for k in [-0.3, 0.3]: cyl(cm + Vector3(1.8 + k, 1.15, -4.4), 0.022, 1.6, inox, Basis(Vector3.RIGHT, PI / 2)); for z in [-0.7, 0.7]: cyl(cm + Vector3(1.8 + k, 0.57, -4.4 + z), 0.03, 1.15, inox)
	pts.banc = []
	for i in 2:
		var c := cm + Vector3(-4.0 + i * 3.4, 0, 1.0); b(c + Vector3(0, 0.44, -0.55), Vector3(0.34, 0.09, 1.5), mat("cuir", Color(0.3, 0.1, 0.1))); for z in [-1.15, 0.1]: b(c + Vector3(0, 0.2, z), Vector3(0.30, 0.4, 0.06), fer)
		for k in [-0.52, 0.52]: cyl(c + Vector3(k, 0.62, -1.42), 0.035, 1.24, fer); b(c + Vector3(k, 1.0, -1.36), Vector3(0.05, 0.05, 0.16), fer)
		var ba := Gestes.objet("barre"); ba.position = c + Vector3(0, 1.05, -1.36); add_child(ba); barres.append(ba); for x: GeometryInstance3D in ba.get_children(): x.layers = 1; x.visibility_range_end = 40.0
		mur(c + Vector3(0, 0.5, -0.7), Vector3(0.4, 1.0, 1.6)); pts.banc.append(c + Vector3(0.75, 0, -0.4)); pts["couche%d" % i] = c + Vector3(0, 0.36, 0.2)
	var cs := cm + Vector3(4.6, 0, -1.0); for k in [-0.9, 0.9]: cyl(cs + Vector3(k, 1.35, -0.9), 0.05, 2.7, fer)
	b(cs + Vector3(0, 2.7, -0.9), Vector3(1.9, 0.08, 0.08), fer); b(cs + Vector3(0, 2.7, -0.45), Vector3(0.08, 0.08, 1.0), fer)
	sac_ = Node3D.new(); sac_.position = cs + Vector3(0, 2.66, 0); add_child(sac_); Materiel.poser(sac_, "sac_frappe", Vector3(0, -1.75, 0), 0.4, 1.15, 1)
	mur(cs + Vector3(0, 1.4, 0), Vector3(0.3, 1.6, 0.3)); pts.sac = cs + Vector3(0, 0, 0.85)
	b(cm + Vector3(3.6, 0.5, 4.8), Vector3(2.6, 0.06, 0.5), fer); b(cm + Vector3(3.6, 0.9, 4.95), Vector3(2.6, 0.06, 0.4), fer); mur(cm + Vector3(3.6, 0.5, 4.8), Vector3(2.6, 1.0, 0.5)); for k in 7: for s in [-0.08, 0.08]: cyl(cm + Vector3(2.5 + k * 0.36, 0.60, 4.8 + s), 0.05 + 0.006 * k, 0.09, noir, Basis(Vector3.RIGHT, PI / 2)); cyl(cm + Vector3(2.5 + k * 0.36, 1.0, 4.95 + s), 0.04 + 0.005 * k, 0.08, noir, Basis(Vector3.RIGHT, PI / 2))
	pose("m:halteres", cm + Vector3(-4.6, 0, 5.0), PI); pose("m:incline", cm + Vector3(0.4, 0, 2.2), 2.6); pose("m:traction", cm + Vector3(-9.6, 0, -4.6), 0.0, 1.0, false).material_override = mat("peinture_usee", Color(0.46, 0.49, 0.50), 0.8, 0.5, 0.4); for k in 4: mur(cm + Vector3(-12.1 + k * 1.68, 1.2, -4.6), Vector3(0.12, 2.4, 0.12))
	pts.halt = [cm + Vector3(-4.6, 0, 4.05), cm + Vector3(3.2, 0, 3.95)]; postes.cour.append([cm + Vector3(-3.6, 0, 3.9), 2.8, "curls"]); postes.cour.append([cm + Vector3(4.2, 0, 3.8), 3.6, "epaules"])
	texte(cm + Vector3(0, 2.6, -5.95), 0.0, "", 0.2); postes.cour.append([cm + Vector3(-1.0, 0, 3.6), 2.4, "talk"]); postes.cour.append([cm + Vector3(-1.9, 0, 3.0), 0.9, "ecoute"]); postes.cour.append([cm + Vector3(5.6, 0, 0.4), -2.4, ""])
	# le préau : tables, bancs, cartes, téléphones
	var tole := mat("metal", Color(0.55, 0.60, 0.60), 0.6, 0.5, 0.4); b(Vector3(-14.0, 3.05, z0 + 2.7), Vector3(18.0, 0.08, 5.4), tole); b(Vector3(-14.0, 2.92, z0 + 5.35), Vector3(18.0, 0.22, 0.08), fer)
	for i in 5: cyl(Vector3(-22.6 + i * 4.3, 1.5, z0 + 5.2), 0.07, 3.0, fer); mur(Vector3(-22.6 + i * 4.3, 1.5, z0 + 5.2), Vector3(0.16, 3, 0.16)); b(Vector3(-22.6 + i * 4.3, 2.98, z0 + 2.7), Vector3(0.08, 0.12, 5.3), fer)
	for i in 3:
		var x := -20.0 + i * 5.4; b(Vector3(x, 0.76, z0 + 2.6), Vector3(1.7, 0.06, 0.8), bet); b(Vector3(x, 0.38, z0 + 2.6), Vector3(0.4, 0.76, 0.4), bet); mur(Vector3(x, 0.6, z0 + 2.6), Vector3(1.7, 1.2, 0.8)); for k in 9: b(Vector3(x - 0.55 + k * 0.14, 0.793, z0 + 2.6 + 0.16 * ((k * 5) % 3 - 1)), Vector3(0.06, 0.004, 0.09), bl if k % 4 else mat("", Color(0.6, 0.15, 0.12)), false, k * 0.8)
		for s in [-1.0, 1.0]:
			b(Vector3(x, 0.45, z0 + 2.6 + s * 0.8), Vector3(1.6, 0.06, 0.32), bet); for k in [-0.42, 0.42]: postes.cour.append([Vector3(x + k, 0, z0 + 2.6 + s * 0.8), PI if s > 0 else 0.0, "assis"])
	pts.cartes = Vector3(-14.6, 0, z0 + 4.3)
	for k in 4: b(Vector3(-11.4 + k * 0.9, 1.45, z0 + 0.08), Vector3(0.28, 0.42, 0.14), noir); b(Vector3(-11.4 + k * 0.9, 1.5, z0 + 0.02), Vector3(0.7, 1.0, 0.02), mb)
	# le guichet de la cantine
	b(Vector3(8.0, 1.65, z0 + 0.02), Vector3(2.6, 1.5, 0.06), lum(Color(1.0, 0.88, 0.62), 0.7)); for k in 13: b(Vector3(6.75 + k * 0.21, 1.9, z0 + 0.10), Vector3(0.025, 1.0, 0.025), fer)
	b(Vector3(8.0, 1.05, z0 + 0.25), Vector3(2.8, 0.06, 0.5), inox); b(Vector3(8.0, 0.52, z0 + 0.1), Vector3(2.8, 1.04, 0.16), mb); b(Vector3(8.0, 2.75, z0 + 0.6), Vector3(3.2, 0.08, 1.2), tole); texte(Vector3(8.0, 2.95, z0 + 0.06), 0, "CANTINE", 0.34, Color(0.1, 0.16, 0.2)); pts.cantine = Vector3(8.0, 0, z0 + 1.1); for k in 6: b(Vector3(7.1 + k * 0.34, 1.16, z0 + 0.3), Vector3(0.12, 0.18, 0.10), mat("", [Color(0.7, 0.2, 0.15), Color(0.2, 0.4, 0.6), Color(0.85, 0.7, 0.25)][k % 3]))
	postes.cour.append([Vector3(8.6, 0, z0 + 1.9), PI, ""]); postes.cour.append([Vector3(8.4, 0, z0 + 2.8), PI, "ecoute"])
	# au milieu : les jardinières et les bancs, la fontaine, les poubelles, les flaques
	for q in [Vector3(-1.5, 0, 63.5), Vector3(-1.5, 0, 68.5), Vector3(0.6, 0, 54.0)]: pose("planter_box_01", q, 0.0, 1.0)
	for q in [[Vector3(-3.4, 0, 66.0), PI / 2], [Vector3(-1.2, 0, 71.2), PI], [Vector3(-14.0, 0, 77.6), PI], [Vector3(-19.0, 0, 77.6), PI], [Vector3(-7.0, 0, 77.6), PI], [Vector3(1.0, 0, 48.6), 0.0]]: _banc(q[0], q[1])
	for q in [[Vector3(-14.4, 0, 77.4), PI, "assis_bas"], [Vector3(-13.6, 0, 77.4), PI, "assis_bas"], [Vector3(-19.2, 0, 77.4), PI, "assis_bas"], [Vector3(-7.4, 0, 76.0), 0.3, "talk"], [Vector3(-6.6, 0, 76.9), -2.6, "ecoute"], [Vector3(-3.0, 0, 73.2), 1.0, "talk"], [Vector3(-2.0, 0, 73.6), -2.0, "ecoute"], [Vector3(-20.5, 0, 69.0), 1.6, "pompes"], [Vector3(-18.8, 0, 70.0), 1.6, "pompes"], [Vector3(20.2, 0, 58.5), -1.6, ""], [Vector3(3.0, 0, 62.0), 0.4, "phone"]]: postes.cour.append(q)
	cyl(Vector3(-4.6, 0.45, z0 + 0.5), 0.16, 0.9, inox); cyl(Vector3(-4.6, 0.93, z0 + 0.5), 0.24, 0.08, inox); pts.fontaine = Vector3(-4.6, 0, z0 + 1.2)
	for q in [Vector3(3.6, 0, z0 + 0.7), Vector3(-9.5, 0, 77.7), Vector3(7.2, 0, 59.2)]: pose("metal_trash_can", q)
	for q in [Vector3(-2.0, 0, 51.0), Vector3(5.5, 0, 77.5), Vector3(-19.5, 0, 67.2)]: for k in 3: cyl(q + Vector3(k * 0.5, 0.004, 0.25 * (k % 2)), 0.7 - k * 0.12, 0.006, mat("", Color(0.24, 0.27, 0.29), 1, 0.03, 0.2))
	b(Vector3(0, 1.15, z0 + 0.04), Vector3(1.3, 2.3, 0.08), porte_m); b(Vector3(0, 2.75, z0 + 0.5), Vector3(2.2, 0.08, 1.0), tole); texte(Vector3(0, 2.5, z0 + 0.06), 0, "RETOUR EN CELLULE", 0.18, Color(0.1, 0.16, 0.2)); texte(Vector3(16.0, 4.6, z0 + 0.03), 0, "COUR A", 0.9, Color(0.35, 0.40, 0.42)); pts.retour = Vector3(0, 0, z0 + 1.2); pts.mur = Vector3(4.0, 0, z1 - 3.4)

# ───── le réfectoire
func _refectoire() -> void:
	var W := 20.0; var L := 14.0; var c := REF; var car := mat("damier", Color(0.85, 0.86, 0.84), 0.5, 0.4); var bois := mat("bois", Color(0.78, 0.70, 0.58), 0.6); b(c + Vector3(0, -0.05, 0), Vector3(W, 0.1, L), car); b(c + Vector3(0, 3.65, 0), Vector3(W, 0.1, L), mat("plafond", Color.WHITE, 0.8))
	for q in [[Vector3(0, 1.8, -L / 2), Vector3(W, 3.6, 0.2)], [Vector3(0, 1.8, L / 2), Vector3(W, 3.6, 0.2)], [Vector3(-W / 2, 1.8, 0), Vector3(0.2, 3.6, L)], [Vector3(W / 2, 1.8, 0), Vector3(0.2, 3.6, L)]]: b(c + q[0], q[1], mu, true); var t: Vector3 = q[1]; b(c + q[0] - Vector3(0, 1.2, 0) , Vector3(t.x + (0.03 if t.x < 1 else 0.0), 1.2, t.z + (0.03 if t.z < 1 else 0.0)), mb)
	for i in 5: b(c + Vector3(-7.6 + i * 3.8, 2.5, L / 2 - 0.12), Vector3(1.6, 0.9, 0.04), lum(Color(0.80, 0.90, 1.0), 1.5)); for k in 9: b(c + Vector3(-8.32 + i * 3.8 + k * 0.18, 2.5, L / 2 - 0.16), Vector3(0.03, 0.95, 0.03), fer)
	for x in [-5.0, 0.0, 5.0]: for z in [-2.6, 3.0]: b(c + Vector3(x, 3.57, z), Vector3(2.4, 0.06, 0.2), lum(Color(0.95, 1.0, 0.96), 2.4)); lampe(c + Vector3(x, 3.2, z), Color(0.92, 0.97, 1.0), 1.7, 8.0, x == 0.0)
	for r in 3: for k in 3:   # rangées de tables scellées, tabourets, plateaux
		var x := -6.2 + k * 5.6; var z := -1.6 + r * 2.7; b(c + Vector3(x, 0.74, z), Vector3(3.6, 0.05, 0.8), inox); for u in [-1.4, 1.4]: b(c + Vector3(x + u, 0.36, z), Vector3(0.1, 0.72, 0.5), fer)
		mur(c + Vector3(x, 0.6, z), Vector3(3.6, 1.2, 0.8))
		for s in [-1.0, 1.0]: for u in 4:
			var t := c + Vector3(x - 1.35 + u * 0.9, 0, z + s * 0.72); cyl(t + Vector3(0, 0.44, 0), 0.17, 0.05, bois); cyl(t + Vector3(0, 0.22, 0), 0.03, 0.44, fer)
			if (u + r + k) % 2 == 0: postes.refec.append([t, PI if s > 0 else 0.0, "assis"])
			b(c + Vector3(t.x - c.x, 0.775, z + s * 0.2), Vector3(0.36, 0.02, 0.27), mat("", [Color(0.55, 0.36, 0.20), Color(0.30, 0.42, 0.48)][(u + r) % 2])); cyl(c + Vector3(t.x - c.x - 0.06, 0.795, z + s * 0.2), 0.08, 0.02, mat("", Color(0.9, 0.9, 0.86))); cyl(c + Vector3(t.x - c.x + 0.12, 0.82, z + s * 0.15), 0.03, 0.08, mat("", Color(0.75, 0.82, 0.85), 1, 0.1))
	var K := c + Vector3(0, 0, -L / 2 + 2.0); b(K + Vector3(0, 0.46, 0), Vector3(12, 0.92, 0.8), inox, true); b(K + Vector3(0, 1.0, 0.55), Vector3(12, 0.03, 0.3), inox); for i in 6: b(K + Vector3(-4.9 + i * 1.95, 0.94, 0), Vector3(1.5, 0.05, 0.6), mat("", [Color(0.75, 0.55, 0.25), Color(0.55, 0.22, 0.14), Color(0.35, 0.48, 0.22), Color(0.88, 0.84, 0.70)][i % 4], 1, 0.8))
	b(K + Vector3(0, 1.75, 0.1), Vector3(12, 0.05, 0.5), inox); for i in 6: b(K + Vector3(-4.9 + i * 1.95, 1.71, 0.1), Vector3(0.7, 0.04, 0.12), lum(Color(1.0, 0.72, 0.4), 2.5))
	for x in [-6.0, 6.0]: b(K + Vector3(x, 1.4, 0.1), Vector3(0.06, 0.8, 0.06), inox)
	for i in 3: pose("electric_stove", K + Vector3(-3.0 + i * 1.2, 0, -1.55), 0.0, 1.0, false)
	for i in 2: b(K + Vector3(3.0 + i * 1.3, 1.0, -1.5), Vector3(1.1, 2.0, 0.7), inox)
	texte(c + Vector3(0, 3.0, -L / 2 + 0.14), 0.0, "LE CALME OU LA CELLULE", 0.34, Color(0.55, 0.14, 0.10)); b(c + Vector3(W / 2 - 0.12, 1.1, 5.4), Vector3(0.08, 2.2, 1.2), porte_m); texte(c + Vector3(W / 2 - 0.14, 2.45, 5.4), -PI / 2, "BÂTIMENT A", 0.20, Color(0.1, 0.16, 0.2)); _camera_(c + Vector3(-W / 2 + 0.2, 3.1, 0), -PI / 2)
	pts.refec_sortie = c + Vector3(W / 2 - 1.0, 0, 5.4); pts.service = K + Vector3(0, 0, 1.3)

# ───── le cachot : quatre murs, un lit de béton, une meurtrière
func _cachot() -> void:
	var c := TROU; var be := mat("beton", Color(0.52, 0.53, 0.52), 0.5); b(c + Vector3(0, -0.05, 0), Vector3(2.8, 0.1, 3.8), mat("beton_sol", Color(0.45, 0.46, 0.45), 0.5)); b(c + Vector3(0, 2.65, 0), Vector3(2.8, 0.1, 3.8), be)
	for q in [[Vector3(0, 1.3, -1.9), Vector3(2.8, 2.6, 0.2)], [Vector3(0, 1.3, 1.9), Vector3(2.8, 2.6, 0.2)], [Vector3(-1.4, 1.3, 0), Vector3(0.2, 2.6, 3.8)], [Vector3(1.4, 1.3, 0), Vector3(0.2, 2.6, 3.8)]]: b(c + q[0], q[1], be, true)
	b(c + Vector3(-0.85, 0.22, -0.8), Vector3(0.9, 0.44, 2.0), be, true); b(c + Vector3(-0.85, 0.49, -0.8), Vector3(0.80, 0.10, 1.9), mat("", Color(0.22, 0.27, 0.34), 1, 1.0)); cyl(c + Vector3(1.0, 0.22, -1.4), 0.17, 0.44, inox); cyl(c + Vector3(1.0, 0.45, -1.4), 0.19, 0.03, mat("", Color(0.06, 0.07, 0.08), 1, 0.2))
	b(c + Vector3(0.3, 2.1, -1.78), Vector3(0.7, 0.16, 0.05), lum(Color(0.75, 0.86, 1.0), 2.4)); b(c + Vector3(0.45, 1.05, 1.78), Vector3(0.95, 2.1, 0.08), porte_m); b(c + Vector3(0.45, 1.5, 1.73), Vector3(0.34, 0.12, 0.05), fer); b(c + Vector3(0.45, 0.95, 1.73), Vector3(0.42, 0.10, 0.05), fer)
	for i in 23: b(c + Vector3(1.29, 1.3 + 0.16 * (i / 10), -0.6 + (i % 10) * 0.06 + 0.05 * ((i % 10) / 5)), Vector3(0.004, 0.11, 0.010), mat("", Color(0.85, 0.85, 0.82)))   # les jours comptés au mur
	b(c + Vector3(0, 2.58, 0.6), Vector3(0.24, 0.05, 0.24), lum(Color(1.0, 0.86, 0.6), 1.8)); lampe(c + Vector3(0, 2.3, 0.5), Color(1.0, 0.86, 0.62), 0.7, 4.0, true); pts.cachot = c + Vector3(0.35, 0, 0.7)
## un banc de cour : deux blocs de béton scellés, trois lattes d'acier peint et un dossier bas
func _banc(p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var be := mat("banche", Color(0.62, 0.61, 0.58), 0.6); var ac := mat("peinture_usee", Color(0.16, 0.30, 0.33), 1.4)
	for x in [-0.72, 0.72]: b(p + B * Vector3(x, 0.21, 0), Vector3(0.18, 0.42, 0.44), be, false, r); b(p + B * Vector3(x, 0.62, -0.23), Vector3(0.06, 0.42, 0.05), ac, false, r)
	for k in 3: b(p + B * Vector3(0, 0.445, -0.15 + k * 0.15), Vector3(1.84, 0.045, 0.125), ac, false, r)
	for k in 2: b(p + B * Vector3(0, 0.66 + k * 0.15, -0.20), Vector3(1.84, 0.10, 0.035), ac, false, r)
	mur(p + Vector3.UP * 0.23, Vector3(1.86, 0.46, 0.44), r)
