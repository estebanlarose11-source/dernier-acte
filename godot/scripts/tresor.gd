class_name Tresor extends Node3D
## Les richesses visibles du QG : liasses sur la table de comptage, piles, sacs, palettes, puis la salle des richesses ; et ce qu'on possède vraiment (or, montres, œuvres, butin).
## Tout suit l'argent liquide du coffre : chaque objet a un seuil en euros, il apparaît au-dessus et disparaît en dessous. Rien ici ne se ramasse : ce n'est que l'image du coffre.
const Y_T := 0.78             # le plateau de la table de comptage
var decor; var _s := ""; var _murs: StaticBody3D
func _init(d) -> void: decor = d; name = "Tresor"
## [seuil en euros, objet, place, lacet, taille], du premier billet à la dernière palette
static func liste() -> Array:
	var L := []; var g := RandomNumberGenerator.new(); g.seed = 12
	for i in 12: L.append([5000.0 + i * 1300.0, "liasse", Vector3(-5.45 + (i % 4) * 0.21, Y_T + 0.004 + 0.0236 * (i / 8), 2.14 + (i / 4 % 2) * 0.13), g.randf_range(-0.2, 0.2), 1.0])      # quelques liasses
	for i in 6: L.append([22000.0 + i * 5000.0, "billets_pile", Vector3(-5.86 + (i % 3) * 0.40, Y_T, 2.68 - (i / 3) * 0.24 if i < 3 else 2.42), PI / 2 + g.randf_range(-0.12, 0.12) if i % 3 == 2 else g.randf_range(-0.1, 0.1), 0.86])
	for i in 12: L.append([52000.0 + i * 4200.0, "billets_film" if i % 3 == 2 else "billets_pile", Vector3(4.66, 0.78 + 0.65 * (i % 2), 7.15 + 0.52 * (i / 2)), PI / 2 + g.randf_range(-0.1, 0.1), 1.0])      # les étagères de la chambre forte
	for i in 6: L.append([110000.0 + i * 62000.0, "billets_sac", [Vector3(4.62, 0.10, 7.3), Vector3(4.62, 0.10, 8.15), Vector3(4.62, 0.10, 9.0), Vector3(4.62, 0.10, 9.85), Vector3(-6.65, 0, 2.5), Vector3(-4.42, Y_T, 2.42)][i], i * 1.3, 1.0 if i < 5 else 0.72])
	for i in 14: L.append([125000.0 + i * 27000.0, "billets_film" if i % 3 == 1 else "billets_pile", Vector3(4.66, 0.78 + 0.65 * (i % 2), 7.41 + 0.52 * (i / 2)) if i < 12 else Vector3(4.66, 0.78 + 0.65 * (i % 2), 10.42), PI / 2 + g.randf_range(-0.1, 0.1), 1.0])
	for i in 4: L.append([520000.0 + i * 110000.0, "billets_tas", Vector3(3.62, 0, 10.45), PI / 2 + i * 0.5, 0.62 + 0.14 * i])      # un tas qui grossit, au pied des étagères
	for i in 6: L.append([560000.0 + i * 70000.0, "billets_film", Vector3(0.96 + (i % 6) * 0.44, 1.255, 7.55), g.randf_range(-0.1, 0.1), 0.9])
	L.append([950000.0, "billets_caisse", Vector3(-1.0, 0, 6.88), PI / 2, 1.0])
	for i in 80: L.append([1000000.0 + i * 50000.0, "billets_film", _brique(i / 20, i % 20), g.randf_range(-0.03, 0.03), 1.1])      # quatre palettes…
	for i in 64: L.append([5000000.0 + i * 234000.0, "billets_film", _brique(i / 16, 20 + i % 16), g.randf_range(-0.03, 0.03), 1.1])      # … qui montent plus haut qu'un homme
	for i in 3: L.append([7000000.0 + i * 4000000.0, "billets_caisse", [Vector3(3.72, 0, 9.35), Vector3(3.76, 0.745, 10.45 - 1.10), Vector3(-0.98, 0.745, 6.88)][i], [0.0, 0.14, PI / 2][i], 0.82 if i < 2 else 0.9])
	return L
static func _brique(p: int, i: int) -> Vector3: return Vector3(-1.0 + (i % 2 - 0.5) * 0.47, 0.128 + (i / 4) * 0.209, 7.98 + p * 1.02 + (i / 2 % 2 - 0.5) * 0.42)
static func combien(a: float) -> int: return LISTE().filter(func(q): return a >= q[0]).size()
static var _L := []
static func LISTE() -> Array:
	if _L.is_empty(): _L = liste()
	return _L
## ce qui change l'image : on ne refait le décor que quand un objet apparaît ou disparaît
static func signe() -> String: return "%d %s %s" % [combien(argent()), argent() >= 20000000.0, [stock(), Montres.miennes()]]
## à plusieurs, tout le monde voit les richesses de la campagne : celles de l'hôte, envoyées avec le reste (V.vitrine)
static func argent() -> float: return float(Empire.V().get("vitrine", {}).get("a", 0.0)) if Reseau.role == "invite" else float(Campagne.C.argent)
static func stock() -> Dictionary: return Empire.V().get("vitrine", {}).get("s", {}) if Reseau.role == "invite" else Campagne.C.stock
static func exposer() -> void:
	var L := LISTE(); var n := combien(Campagne.C.argent); var a: float = 0.0 if n == 0 else L.map(func(q): return q[0]).filter(func(x): return x <= Campagne.C.argent).max(); if Campagne.C.argent >= 20000000.0: a = 20000000.0
	var S := {}; for k in Campagne.C.stock: if k in ["lingot", "toile"] or MondeLieu.ART.has(k) or k == "trophee": S[k] = Campagne.C.stock[k]
	Empire.V().vitrine = {"a": a, "s": S}
func montrer() -> void:
	var s := signe(); if s == _s: return
	_s = s; for c in get_children(): c.queue_free()
	var a := argent(); var F := {}; _murs = StaticBody3D.new(); _murs.collision_layer = 1; add_child(_murs); var haut := 0.0
	for q in LISTE():
		if a < q[0]: continue
		F.get_or_add(q[1], []).append(Transform3D(Basis(Vector3.UP, q[3]).scaled(Vector3.ONE * q[4]), q[2])); if q[2].x < -0.5 and q[2].z > 6.0: haut = maxf(haut, q[2].z + 0.5)
	for n in F:
		if Materiel.a(n): Materiel.semer(self, n, F[n])
		else: for t in F[n]: _objet(n, t)
	var bois := QG._m(Color(0.42, 0.29, 0.17), 0.9)
	for p in 4: if a >= 1000000.0 + p * 1000000.0: for i in 5: _b(Vector3(0.90, 0.025, 0.13), Vector3(-1.0, 0.115, 7.60 + p * 1.02 + i * 0.19), bois); if i % 2 == 0: _b(Vector3(0.10, 0.10, 0.92), Vector3(-1.38 + i * 0.19, 0.05, 7.98 + p * 1.02), bois)
	if haut > 0.0: _solide(Vector3(-1.56, 0, 6.35), Vector3(-0.46, 2.0, haut))
	if a >= 520000.0: _solide(Vector3(3.15, 0, 9.92), Vector3(4.12, 1.0, 11.0))
	if a >= 7000000.0: _solide(Vector3(3.28, 0, 8.9), Vector3(4.2, 1.4, 9.8))
	if a >= 20000000.0: _salle()
	_or(); _montres(); _oeuvres(); _butin()
func _b(t: Vector3, p: Vector3, m: Material, r := 0.0) -> MeshInstance3D: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; b.material = m; i.mesh = b; i.transform = Transform3D(Basis(Vector3.UP, r), p); i.layers = 2; add_child(i); return i
func _solide(a: Vector3, b: Vector3) -> void: var c := CollisionShape3D.new(); var f := BoxShape3D.new(); f.size = b - a; c.shape = f; c.position = (a + b) / 2; _murs.add_child(c)
func _objet(n: String, t: Transform3D) -> Node3D:
	var k := n if decor.objets.has(n) else ("l_" + n if decor.objets.has("l_" + n) else ""); if k == "": return null
	var o: Node3D = decor.objet(k); if o == null: return null
	o.transform = t; add_child(o); return o
## vingt millions : la salle des richesses. Tapis, cordons, filets d'or au plafond et lumière chaude
func _salle() -> void:
	var o := QG._m(Color(1.0, 0.76, 0.34), 0.4, 0.0, 3.2); var ro := QG._m(Color(0.16, 0.02, 0.03), 0.95); var la := QG._m(Color(0.86, 0.62, 0.24), 0.25, 0.9)
	_b(Vector3(1.30, 0.012, 4.55), Vector3(3.52, 0.008, 8.55), ro); for x in [2.88, 4.16]: _b(Vector3(0.03, 0.014, 4.55), Vector3(x, 0.010, 8.55), la)
	for x in [-1.72, 4.92]: _b(Vector3(0.04, 0.04, 5.5), Vector3(x, 3.18, 9.1), o)
	for z in [6.38, 11.92]: _b(Vector3(6.5, 0.04, 0.04), Vector3(1.6, 3.18, z), o)
	for q in [[Vector3(-0.2, 2.6, 9.3), 1.5], [Vector3(3.4, 2.5, 8.6), 1.0]]: var l := OmniLight3D.new(); l.position = q[0]; l.light_color = Color(1.0, 0.74, 0.36); l.light_energy = q[1]; l.omni_range = 5.2; l.light_specular = 0.6; add_child(l)
	for i in 2: Materiel.poser(self, "cordon", Vector3(-0.30, 0, 8.35 + i * 1.75), PI / 2)
## les lingots : en pyramide, sur leur socle, entre les deux coffres
func _or() -> void:
	var n := mini(30, int(stock().get("lingot", 0))); if n == 0: return
	var no := QG._m(Color(0.05, 0.05, 0.055), 0.3, 0.3); _b(Vector3(1.00, 0.86, 0.52), Vector3(1.8, 0.43, 10.05), no); _b(Vector3(1.04, 0.02, 0.56), Vector3(1.8, 0.87, 10.05), QG._m(Color(0.30, 0.03, 0.05), 0.9)); _solide(Vector3(1.28, 0, 9.77), Vector3(2.32, 1.0, 10.33))
	var i := 0; var e := 0
	while i < n:
		var c := maxi(1, 4 - e); var r := maxi(1, 3 - e / 2)
		for z in r: for x in c: if i < n: _objet("lingot", Transform3D(Basis(Vector3.UP, PI / 2), Vector3(1.8 + (x - (c - 1) / 2.0) * 0.22, 0.885 + e * 0.07, 10.05 + (z - (r - 1) / 2.0) * 0.16))); i += 1
		e += 1; if e > 4: break
## la collection de montres, couchée sur le velours du deuxième îlot
func _montres() -> void:
	var L := Montres.miennes().filter(func(k): return not Montres.M[k][4])
	for i in mini(18, L.size()): var n := Montres.couchee(L[i], 1.15, 0.30); n.position = Vector3(0.95 + (i % 9) * 0.212, 0.962, 8.70 + (i / 9) * 0.30); n.rotation.y = PI; add_child(n)
## les œuvres volées qu'on n'a pas encore vendues : aux murs et sur le dessus des vitrines
func _oeuvres() -> void:
	var S := stock(); var i := 0
	for k in ["buste", "vase", "bronze", "baleine", "elephant", "laiton_v", "katana", "trophee"]:
		for z in mini(3, int(S.get(k, 0))):
			if i >= 6: return
			var n: String = str(MondeLieu.ART.get(k, k)); var p := Vector3(0.92 + i * 0.36, 1.252, 8.85); if n.begins_with("m:"): Materiel.poser(self, n.trim_prefix("m:"), p, PI + 0.15 * sin(i * 2.0), 0.62 if k == "baleine" else (0.36 if k == "katana" else 0.82))
			else: _objet(n, Transform3D(Basis(Vector3.UP, PI), p))
			i += 1
	for z in mini(4, int(S.get("toile", 0))): _objet("toile", Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.10), Vector3(-1.0 + z * 0.55 if z < 2 else 3.6 + (z - 2) * 0.55, 0.02, 6.44)))
## le butin en vrac, sur le haut des étagères
func _butin() -> void:
	for i in mini(6, ceili(Campagne.marchandises() / 5.0)): Materiel.poser(self, "colis", Vector3(4.65, 2.09, 7.3 + i * 0.5), i)
