class_name Parking extends Piece
## L'intérieur d'un garage : les voitures rangées des deux côtés, l'allée au milieu, l'atelier devant (pont, établi, compresseur, cabine), le portail au fond.
## Il sert au garage de la planque et à ceux qu'on achète (Garages). niv : 1 brut, 2 atelier, 3 palace.
var W := 17.0; var L := 20.0; var H := 4.2
var niv := 1
var k := ""
var places: Array = []         # [position, cap]
var pont := Vector3.ZERO       # le centre du pont élévateur
var pts := {}
var autos := Node3D.new()
var levee := 0.0               # hauteur du pont
var _bras: Array = []
var _im := 0
var sur: Auto                  # la voiture sur le pont
static func _noir() -> Material: return mat("", Color(0.045, 0.045, 0.05), 1, 0.45)
static func _inox() -> Material: return mat("", Color(0.76, 0.78, 0.80), 1, 0.24, 0.92)
static func _fer() -> Material: return mat("", Color(0.26, 0.28, 0.30), 1, 0.5, 0.5)
func _teinte() -> Color: return [Color(0.70, 0.12, 0.08), Color(0.85, 0.30, 0.06), Color(0.72, 0.55, 0.22)][niv - 1]

func _init(id: String, nb: int, n: int) -> void:
	super._init(); Maison.charger(); k = id; niv = clampi(n, 1, 3); o = Vector3(0, -1000, 0); position = o; var par := ceili(nb / 2.0); L = maxf(9.0, 3.1 * par) + 8.5; W = 17.0; H = 4.0 if niv < 3 else 4.8
	env.ambient_light_energy = [0.75, 0.9, 0.7][niv - 1]; env.ambient_light_color = [Color(0.95, 0.90, 0.82), Color(0.88, 0.92, 1.0), Color(0.92, 0.90, 0.95)][niv - 1]
	for i in nb: var c := -1.0 if i % 2 == 0 else 1.0; places.append([Vector3(c * 5.6, 0.0, -L / 2 + 2.2 + (i / 2) * 3.1), -c * PI / 2])
	pont = Vector3(-3.0, 0, L / 2 - 4.2); pts = {"entree": Vector3(1.0, 0, L / 2 - 1.8), "sortie": Vector3(1.0, 0, L / 2 - 0.7), "pont": pont, "etabli": Vector3(7.0, 0, L / 2 - 3.6), "portail": Vector3(0, 0, -L / 2 + 0.8)}
	add_child(autos); _murs(); _atelier(); _lumieres(); finir(); _pont_leve(0.0)
func _murs() -> void:
	var m: Material = [mat("brique", Color(0.96, 0.92, 0.88), 0.42), mat("", Color(0.86, 0.87, 0.88), 1, 0.7), mat("beton", Color(0.36, 0.36, 0.38), 0.3, 0.55)][niv - 1]; var s: Material = [mat("beton_sol", Color(0.92, 0.92, 0.92), 0.28, 0.5), mat("damier", Color(0.96, 0.96, 0.96), 0.55, 0.16), mat("marbre_noir", Color(0.92, 0.92, 0.95), 0.25, 0.08)][niv - 1]
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), s); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), [mat("rideau_fer", Color(0.50, 0.52, 0.54), 0.5, 0.7), mat("", Color(0.14, 0.15, 0.17), 1, 0.8), mat("", Color(0.05, 0.05, 0.06), 1, 0.5)][niv - 1])
	for x in [-1.0, 1.0]: cloison(Vector2(x * W / 2, -L / 2), Vector2(x * W / 2, L / 2), 0, H, m)
	cloison(Vector2(-W / 2, L / 2), Vector2(W / 2, L / 2), 0, H, m); cloison(Vector2(-W / 2, -L / 2), Vector2(W / 2, -L / 2), 0, H, m)
	var ba := mat("", _teinte(), 1, 0.4, 0.1); var fi := mat("", Color(0.92, 0.92, 0.90), 1, 0.5)
	for x in [-1.0, 1.0]: b(Vector3(x * (W / 2 - 0.075), 1.15, 0), Vector3(0.03, 0.22 if niv < 3 else 0.05, L), ba); b(Vector3(x * (W / 2 - 0.075), 1.32, 0), Vector3(0.03, 0.05, L), fi) if niv < 3 else null
	b(Vector3(0, 1.8, -L / 2 + 0.09), Vector3(6.0, 3.4, 0.06), mat("rideau_fer", [Color(0.66, 0.67, 0.68), Color(0.90, 0.90, 0.92), Color(0.16, 0.16, 0.18)][niv - 1], 0.8, 0.45, 0.4)); for x in [-3.1, 3.1]: b(Vector3(x, 1.8, -L / 2 + 0.12), Vector3(0.22, 3.6, 0.2), mat("danger", Color.WHITE, 1.2) if niv < 3 else _inox())
	b(Vector3(0, 3.62, -L / 2 + 0.2), Vector3(6.4, 0.34, 0.34), _fer()); b(Vector3(1.0, 1.1, L / 2 - 0.09), Vector3(1.1, 2.2, 0.07), mat("blinde", Color(0.42, 0.44, 0.47), 0.8, 0.4, 0.7)); b(Vector3(1.0, 2.40, L / 2 - 0.1), Vector3(0.7, 0.2, 0.06), lum(Color(0.25, 0.9, 0.45), 1.4)); texte(Vector3(1.0, 2.40, L / 2 - 0.14), PI, "SORTIE", 0.12, Color(0.02, 0.12, 0.05))
	for i in places.size():   # les places, peintes au sol
		var p: Vector3 = places[i][0]; var c := signf(p.x); for z in [-1.5, 1.5]: b(p + Vector3(0, 0.006, z), Vector3(5.2, 0.008, 0.09), fi if niv < 3 else lum(Color(0.75, 0.88, 1.0), 1.6))
		b(p + Vector3(c * 2.45, 0.07, 0), Vector3(0.18, 0.14, 1.9), mat("danger", Color.WHITE, 1.2) if niv < 3 else _inox()); texte(p + Vector3(c * 2.80, 2.0, 0), -c * PI / 2, "%02d" % (i + 1), 0.46, [Color(0.93, 0.92, 0.88), Color(0.85, 0.30, 0.06), Color(0.85, 0.70, 0.36)][niv - 1])
	for z in range(0, int(L) - 1, 6):   # charpente et piliers
		b(Vector3(0, H - 0.16, -L / 2 + 2.0 + z), Vector3(W - 0.2, 0.26, 0.2), _fer())
	for y in [0.0, 0.22]: cyl(Vector3(W / 2 - 0.35 - y, H - 0.45, 0), 0.08, L - 0.4, _inox() if y == 0.0 else mat("", Color(0.70, 0.10, 0.07), 1, 0.4), Basis(Vector3.RIGHT, PI / 2))
func _atelier() -> void:
	var z := L / 2; var ro := mat("", _teinte(), 1, 0.35, 0.2); var in_ := _inox()
	b(Vector3(0, 0.004, z - 8.0), Vector3(W - 0.3, 0.007, 0.10), mat("", Color(0.90, 0.72, 0.14), 1, 0.8)); b(pont + Vector3(0, 0.008, 0), Vector3(6.2, 0.012, 3.6), mat("", Color(0.16, 0.17, 0.18), 1, 0.7) if niv < 3 else mat("", Color(0.08, 0.08, 0.09), 1, 0.2))
	for x in [-1.75, 1.75]: b(pont + Vector3(0, 0.012, x), Vector3(6.2, 0.012, 0.10), mat("danger", Color.WHITE, 1.2))   # le pont à ciseaux : rien autour, on voit toute la voiture
	for x in [-3.05, 3.05]: b(pont + Vector3(x, 0.012, 0), Vector3(0.10, 0.012, 3.6), mat("danger", Color.WHITE, 1.2))
	for s in [-1.0, 1.0]: b(pont + Vector3(0, 0.03, s * 0.72), Vector3(3.6, 0.05, 0.62), _fer())
	var bo := pont + Vector3(-2.6, 0, -2.25); b(bo + Vector3(0, 0.5, 0), Vector3(0.12, 1.0, 0.12), ro); b(bo + Vector3(0, 1.08, 0.03), Vector3(0.30, 0.36, 0.16), _noir()); cyl(bo + Vector3(-0.06, 1.14, 0.12), 0.03, 0.03, lum(Color(0.3, 1.0, 0.4), 2.0), Basis(Vector3.RIGHT, PI / 2)); cyl(bo + Vector3(0.06, 1.14, 0.12), 0.03, 0.03, lum(Color(1.0, 0.2, 0.15), 1.6), Basis(Vector3.RIGHT, PI / 2))
	# établi, panneau d'outils, servantes, pneus, compresseur
	var e := Vector3(W / 2 - 0.42, 0, z - 3.6); b(e + Vector3(0, 0.88, 0), Vector3(0.75, 0.07, 3.8), mat("bois", Color(0.70, 0.55, 0.40), 0.6, 0.5) if niv < 3 else in_); b(e + Vector3(0.05, 0.43, 0), Vector3(0.62, 0.84, 3.7), ro, true); for i in 5: for j in 3: b(e + Vector3(-0.275, 0.18 + j * 0.26, -1.48 + i * 0.74), Vector3(0.012, 0.23, 0.68), mat("", _teinte().darkened(0.18), 1, 0.35, 0.2)); b(e + Vector3(-0.29, 0.26 + j * 0.26, -1.48 + i * 0.74), Vector3(0.02, 0.018, 0.5), in_)
	b(e + Vector3(0.33, 1.75, 0), Vector3(0.04, 1.3, 3.8), _noir()); for i in 15: var zz := -1.75 + i * 0.25; var h: float = 0.22 + 0.10 * (i * 7 % 4); b(e + Vector3(0.29, 2.2 - h / 2, zz), Vector3(0.02, h, 0.035), in_); b(e + Vector3(0.28, 2.2, zz), Vector3(0.025, 0.05, 0.075), in_)
	for i in 6: b(e + Vector3(0.28, 1.46, -1.6 + i * 0.55), Vector3(0.03, 0.05, 0.26), [ro, in_][i % 2]); cyl(e + Vector3(0.27, 1.30, -1.6 + i * 0.55), 0.05, 0.03, [in_, _noir()][i % 2], Basis(Vector3.BACK, PI / 2))
	b(e + Vector3(-0.05, 1.0, 1.4), Vector3(0.18, 0.18, 0.34), mat("", Color(0.10, 0.24, 0.42), 1, 0.4, 0.4)); pose("boombox", e + Vector3(0, 0.915, -1.4), -PI / 2, 0.8, false); poser("commerces", "bidon", e + Vector3(-0.02, 0.915, 0.5), 0.4, 0.8)
	b(e + Vector3(0.0, 2.55, 0), Vector3(0.30, 0.04, 3.4), lum(Color(0.95, 0.97, 1.0), 3.4)); pose("tool_cart", Vector3(1.0, 0, z - 6.2), 0.5); pose("metal_tool_chest", Vector3(-W / 2 + 0.55, 0, z - 0.75), PI / 2)
	for i in 4: for j in 3 + (i % 2): var t := MeshInstance3D.new(); t.mesh = Maison.mesh("old_tyre"); var a := t.mesh.get_aabb(); var q := 0.66 / maxf(a.size.x, a.size.z); t.scale = Vector3.ONE * q; t.position = Vector3(3.2 + i * 0.78, j * a.size.y * q - a.position.y * q, z - 0.55); t.rotation.y = i + j; add_child(t)
	mur(Vector3(4.4, 0.5, z - 0.55), Vector3(3.2, 1.0, 0.8)); cyl(Vector3(7.4, 0.55, z - 0.7), 0.30, 1.0, ro, Basis(Vector3.BACK, PI / 2)); b(Vector3(7.4, 0.98, z - 0.7), Vector3(0.5, 0.26, 0.34), _noir()); mur(Vector3(7.4, 0.5, z - 0.7), Vector3(1.1, 1.0, 0.7))
	var A := ["TURBO", "HUILE", "PNEUS"]; for i in 3: b(Vector3(3.4 + i * 1.5, 2.3, z - 0.08), Vector3(1.25, 0.85, 0.03), mat("", [Color(0.75, 0.12, 0.08), Color(0.10, 0.22, 0.45), Color(0.90, 0.70, 0.12)][i], 1, 0.5)); b(Vector3(3.4 + i * 1.5, 2.3, z - 0.10), Vector3(1.12, 0.72, 0.02), mat("", Color(0.93, 0.92, 0.88), 1, 0.6)); texte(Vector3(3.4 + i * 1.5, 2.3, z - 0.115), PI, A[i], 0.24, [Color(0.75, 0.12, 0.08), Color(0.10, 0.22, 0.45), Color(0.15, 0.13, 0.10)][i])
	if niv == 3:   # le salon des clients, derrière l'atelier
		pose("sofa_03", Vector3(-W / 2 + 0.7, 0, z - 7.2), PI / 2)
func _lumieres() -> void:
	var n := maxi(2, roundi(L / 5.0)); var c: Color = [Color(1.0, 0.94, 0.84), Color(0.94, 0.97, 1.0), Color(0.90, 0.94, 1.0)][niv - 1]
	for i in n:
		var z := -L / 2 + L * (i + 0.5) / n
		if niv == 1: for x in [-4.8, 4.8]: b(Vector3(x, H - 0.42, z), Vector3(0.16, 0.05, 2.2), lum(c, 3.2)); b(Vector3(x, H - 0.37, z), Vector3(0.28, 0.05, 2.4), _fer())
		elif niv == 2: for x in [-5.6, 0.0, 5.6]: _alveole(Vector3(x, H - 0.38, z), minf(1.5, L / n * 0.36), c)
		else:
			for x in [-6.6, -2.2, 2.2, 6.6]: b(Vector3(x, H - 0.34, z), Vector3(0.06, 0.03, L / n), lum(c, 5.0))
		for x in [-4.4, 4.4]: lampe(Vector3(x, H - 0.9, z), c, 2.2 if niv < 3 else 1.9, 8.0, i == n - 1 and x < 0)
	if niv == 3: for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.1), 0.05, 0), Vector3(0.04, 0.04, L), lum(Color(1.0, 0.62, 0.25), 3.0))
	texte(Vector3(-4.6, 3.45, L / 2 - 0.08), PI, "ATELIER", 0.42, Color(0.95, 0.93, 0.88) if niv < 3 else Color(0.90, 0.74, 0.40))
func _alveole(p: Vector3, r: float, c: Color) -> void:   # l'éclairage en nid d'abeilles des ateliers modernes
	for i in 6: var a := i * TAU / 6 + PI / 6; b(p + Vector3(cos(a) * r * 0.87, 0, sin(a) * r * 0.87), Vector3(0.05, 0.035, r), lum(c, 4.2), false, -a)
## les bras du pont et la voiture dessus, à la hauteur demandée
func _pont_leve(h: float) -> void:
	levee = h; if _bras.is_empty():
		for s in [-1.0, 1.0]:
			for t in [[Vector3(4.3, 0.09, 0.56), mat("", _teinte(), 1, 0.4, 0.2)], [Vector3(2.2, 0.09, 0.09), _inox()], [Vector3(2.2, 0.09, 0.09), _inox()]]:   # le chemin de roulement et ses deux jambes croisées
				var m := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = t[0]; m.mesh = q; m.material_override = t[1]; m.position = pont + Vector3(0, 0, s * 0.72); add_child(m); _bras.append(m)
	var a := asin(clampf(h / 2.2, 0.0, 0.9)); var e := 0.27 if is_instance_valid(sur) and sur and sur.est_moto() else 0.72   # une moto : les deux chemins se touchent
	for i in _bras.size():
		var m: MeshInstance3D = _bras[i]; if i % 3 == 0: m.position = Vector3(pont.x, 0.10 + h, pont.z + (e if i > 2 else -e))
		else: m.position.y = 0.08 + h / 2; m.position.z = pont.z + (e if i > 2 else -e) + (0.12 if i % 3 == 1 else -0.12); m.rotation.z = a if i % 3 == 1 else -a
	if is_instance_valid(sur) and sur: sur.position.y = h + 0.14; sur.y = h + 0.14
## ranger les voitures : A = [[voiture du garage, place]]
func garnir(A: Array, pose_: Dictionary) -> void:
	for c in autos.get_children(): autos.remove_child(c); c.queue_free()
	sur = null
	for q in A: if q[1] < places.size(): var a := Auto.de(q[0]); autos.add_child(a); a.poser(places[q[1]][0], places[q[1]][1]); a.set_physics_process(false)
	if pose_: sur = Auto.de(pose_); autos.add_child(sur); sur.poser(pont, PI / 2); _pont_leve(levee)
func _process(_dt: float) -> void:
	_im += 1; if _im == 4: sonde(Vector3(0, H / 2, 0), Vector3(W + 1, H + 1, L + 1), env.ambient_light_color, 0.4)
