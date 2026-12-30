class_name Demeure
## Ce qui rend habitée une maison à cambrioler : la cuisine, les étagères pleines, la penderie, la salle de bains, les murs, le couloir.
## Aucun butin ici (voir Maison) : que du décor, tiré avec son propre hasard, donc pareil chez tous les joueurs.
const GOUTS := [   # façades, plan de travail, bois, tissu, accent
	{"fa": Color(0.90, 0.89, 0.85), "pl": ["bois", Color(0.78, 0.60, 0.42)], "bo": Color(0.80, 0.62, 0.45), "ti": Color(0.36, 0.44, 0.52), "ac": Color(0.20, 0.34, 0.46)},
	{"fa": Color(0.36, 0.44, 0.38), "pl": ["marbre", Color(0.92, 0.90, 0.86)], "bo": Color(0.62, 0.46, 0.32), "ti": Color(0.62, 0.52, 0.38), "ac": Color(0.52, 0.26, 0.16)},
	{"fa": Color(0.24, 0.30, 0.38), "pl": ["marbre", Color(0.90, 0.90, 0.90)], "bo": Color(0.52, 0.38, 0.28), "ti": Color(0.70, 0.66, 0.60), "ac": Color(0.60, 0.42, 0.18)},
	{"fa": Color(0.74, 0.67, 0.57), "pl": ["marbre_noir", Color(0.80, 0.80, 0.80)], "bo": Color(0.46, 0.33, 0.24), "ti": Color(0.46, 0.22, 0.20), "ac": Color(0.24, 0.30, 0.22)}]
static func gout(M: Maison) -> Dictionary: return GOUTS[absi(int(M.bat.get("id", 0))) % 4]
static func _acier() -> Material: return Piece.mat("", Color(0.76, 0.77, 0.79), 1, 0.24, 0.92)
static func _noir() -> Material: return Piece.mat("", Color(0.05, 0.05, 0.055), 1, 0.35)
static func _or() -> Material: return Piece.mat("laiton", Color(0.90, 0.74, 0.46), 0.6, 0.28, 1.0)
static func _bois(M: Maison) -> Material: return Piece.mat("bois", gout(M).bo, 0.6, 0.45)
static func rideau(c: Color) -> Material: var m := Piece.mat("rideau", c, 0.8, 1.0); m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m

## une suspension au-dessus d'une table
static func suspension(M: Maison, p: Vector3, c: Color) -> void:
	var h := Maison.H - 1.72; var a := p + Vector3(0, 1.72, 0); M.cyl(a + Vector3(0, h / 2 + 0.1, 0), 0.006, h - 0.1, _noir()); M.cyl(a, 0.19, 0.17, Piece.mat("", c, 1, 0.3), Basis.IDENTITY, 0.045); M.cyl(a - Vector3(0, 0.084, 0), 0.15, 0.008, M.lum(Color(1.0, 0.86, 0.66), 3.0)); M.cyl(p + Vector3(0, Maison.H - 0.02, 0), 0.05, 0.03, _noir())
## une table dressée ou presque : assiettes, verres, coupe de fruits
static func table(M: Maison, p: Vector3, t: Vector3, couverts: int) -> void:
	Echoppe.table(M, p, t, _bois(M)); var bl := Piece.mat("", Color(0.93, 0.92, 0.89), 1, 0.15); var y := t.y
	for i in couverts:
		var s := 1.0 if i % 2 else -1.0; var q := p + Vector3(s * t.x * 0.24, y, (0.5 - (i / 2)) * t.z * 0.5 * (1.0 if couverts > 2 else 0.4)); M.cyl(q + Vector3(0, 0.006, 0), 0.085, 0.012, bl, Basis.IDENTITY, 0.125); M.cyl(q + Vector3(0, 0.0125, 0), 0.08, 0.002, bl)
		M.b(q + Vector3(0, 0.003, 0.16), Vector3(0.022, 0.004, 0.19), _acier()); M.b(q + Vector3(0, 0.003, -0.16), Vector3(0.018, 0.004, 0.20), _acier()); M.semis["verre_w"] = M.semis.get("verre_w", []) + [Transform3D(Basis.IDENTITY, q + Vector3(-s * 0.17, 0, -0.10))]
	coupe(M, p + Vector3(0, y, 0))
static func coupe(M: Maison, p: Vector3) -> void:   # une coupe de fruits
	M.cyl(p + Vector3(0, 0.035, 0), 0.06, 0.07, Piece.mat("", gout(M).ac, 1, 0.25), Basis.IDENTITY, 0.15)
	for i in 7: var a := i * TAU / 6.0; var r := 0.075 if i < 6 else 0.0; Echoppe._n("boule", Transform3D(Basis.from_scale(Vector3(0.037, 0.034, 0.037)), p + Vector3(cos(a) * r, 0.085 if i < 6 else 0.125, sin(a) * r)), [Color("c8301e"), Color("e0902a"), Color("8aa62c")][i % 3])
## une étagère ouverte dont chaque planche est pleine : quoi = ce qu'on y range, de bas en haut (voir Echoppe.garnir)
static func etagere(M: Maison, p: Vector3, r: float, l: float, h: float, quoi: Array, bo: Material, d := 0.34) -> Dictionary:
	var B := Basis(Vector3.UP, r); var n := quoi.size(); var pas := (h - 0.12) / n; M.b(p + B * Vector3(0, h / 2, 0.012), Vector3(l, h, 0.024), bo, false, r)
	for s in [-1.0, 1.0]: M.b(p + B * Vector3(s * (l / 2 - 0.0125), h / 2, d / 2), Vector3(0.025, h, d), bo, false, r)
	M.b(p + B * Vector3(0, h - 0.0125, d / 2), Vector3(l + 0.03, 0.028, d + 0.02), bo, false, r); M.b(p + B * Vector3(0, 0.04, d / 2 - 0.01), Vector3(l - 0.03, 0.08, d - 0.03), bo, false, r)
	for k in n:
		var y := 0.10 + k * pas; M.b(p + B * Vector3(0, y - 0.011, d / 2), Vector3(l - 0.03, 0.022, d - 0.01), bo, false, r); Echoppe.garnir(M, p + B * Vector3(0, y, minf(0.0, d - 0.36)), B, l - 0.05, pas - 0.02, quoi[k])
	M.mur(p + B * Vector3(0, h / 2, d / 2), Vector3(l, h, d), r); return {"p": p, "r": r, "h": h, "f": p + B * Vector3(0, 1.1, d)}
## un cadre et sa photo de famille, une horloge, une petite étagère au mur
static func murs(M: Maison, p: Vector3, r: float, i: int) -> void:
	var B := Basis(Vector3.UP, r)
	match i % 4:
		0: for q in [[-0.42, 0.0, 1.0], [0.18, 0.20, 0.72], [0.20, -0.26, 0.72]]: M.pose("hanging_picture_frame_01" if q[2] == 1.0 else "fancy_picture_frame_01", p + B * Vector3(q[0], q[1] - 0.35, 0), r, q[2], false)
		1: M.cyl(p + B * Vector3(0, 0.25, 0.02), 0.17, 0.035, _noir(), B * Basis(Vector3.RIGHT, PI / 2)); M.cyl(p + B * Vector3(0, 0.25, 0.036), 0.155, 0.006, Piece.mat("", Color(0.94, 0.93, 0.89), 1, 0.3), B * Basis(Vector3.RIGHT, PI / 2)); M.b(p + B * Vector3(0, 0.295, 0.044), Vector3(0.012, 0.10, 0.003), _noir(), false, r); M.b(p + B * Vector3(0.045, 0.25, 0.046), Vector3(0.11, 0.009, 0.003), _noir(), false, r)
		2: M.b(p + B * Vector3(0, 0, 0.11), Vector3(1.0, 0.03, 0.22), _bois(M), false, r); Echoppe.garnir(M, p + B * Vector3(-0.20, 0.015, -0.03), B, 0.52, 0.30, "livres"); M.pose("ceramic_vase_01", p + B * Vector3(0.18, 0.015, 0.11), 0, 0.55, false); M.pose("standing_picture_frame_01", p + B * Vector3(0.36, 0.015, 0.11), r - 0.3, 0.8, false)
		3: M.pose("ornate_mirror_01", p + B * Vector3(0, 0, 0.0), r, 1.25, false)
static func lampadaire(M: Maison, p: Vector3) -> void: M.cyl(p + Vector3(0, 0.015, 0), 0.14, 0.03, _noir()); M.cyl(p + Vector3(0, 0.78, 0), 0.012, 1.5, _noir()); M.cyl(p + Vector3(0, 1.56, 0), 0.19, 0.24, M.lum(Color(1.0, 0.84, 0.62), 1.3), Basis.IDENTITY, 0.13)
static func plante(M: Maison, p: Vector3, h: float, t := 0) -> void: M.cyl(p + Vector3(0, 0.16, 0), 0.13, 0.32, Piece.mat("platre", Color(0.88, 0.85, 0.79), 1.2, 0.7), Basis.IDENTITY, 0.17); M.pose(["m:pachira_aquatica_01", "m:calathea_orbifolia_01"][t % 2], p + Vector3(0, 0.26, 0), p.x * 2.0, h, false)

## la cuisine le long du mur nord : meubles bas et hauts, crédence, évier, plaque et hotte, frigo ; une table ou un îlot
static func cuisine(M: Maison, R: Rect2, s: int) -> void:
	var G := gout(M); var N := R.position.y + 0.12; var S := R.end.y - 0.12; var x0 := R.position.x + 0.15; var x1 := R.end.x - 0.15; var L := x1 - x0; var c := R.get_center(); var cx := (x0 + x1) / 2
	var fa := Piece.mat("", G.fa, 1, 0.38); var pl := Piece.mat(G.pl[0], G.pl[1], 0.6, 0.2); var poi := _acier() if absi(int(M.bat.id)) % 2 else _or(); var n := maxi(3, roundi(L / 0.6)); var e := L / n
	M.b(Vector3(cx, 0.05, N + 0.27), Vector3(L, 0.10, 0.52), _noir()); M.b(Vector3(cx, 0.48, N + 0.29), Vector3(L, 0.78, 0.56), fa); M.mur(Vector3(cx, 0.45, N + 0.3), Vector3(L, 0.9, 0.62)); M.b(Vector3(cx, 0.89, N + 0.315), Vector3(L + 0.02, 0.04, 0.65), pl)
	M.b(Vector3(cx, 1.19, N + 0.012), Vector3(L, 0.56, 0.016), Piece.mat("metro", Color(0.95, 0.95, 0.92), 1.25, 0.2))
	var ip := n - 2; var ie := 1; var xp := x0 + e * (ip + 0.5); var xe := x0 + e * (ie + 0.5)   # la plaque, l'évier
	for i in n:
		var x := x0 + e * (i + 0.5); M.b(Vector3(x, 0.48, N + 0.576), Vector3(e - 0.008, 0.76, 0.018), fa)
		if i == ip: M.b(Vector3(x, 0.44, N + 0.588), Vector3(e - 0.05, 0.48, 0.012), Piece.mat("", Color(0.02, 0.02, 0.025), 1, 0.08)); M.b(Vector3(x, 0.72, N + 0.60), Vector3(e - 0.10, 0.018, 0.022), _acier()); M.b(Vector3(x, 0.79, N + 0.588), Vector3(e - 0.05, 0.09, 0.012), _acier()); for q in 4: M.cyl(Vector3(x - 0.15 + q * 0.10, 0.79, N + 0.605), 0.014, 0.022, _noir(), Basis(Vector3.RIGHT, PI / 2))
		elif i % 3 == 0: for y in [0.76, 0.52, 0.24]: M.b(Vector3(x, y, N + 0.592), Vector3(0.16, 0.012, 0.02), poi); M.b(Vector3(x, y - 0.13 if y > 0.3 else 0.11, N + 0.5865), Vector3(e - 0.01, 0.005, 0.004), _noir())
		else: M.b(Vector3(x + (e * 0.36 if i % 2 else -e * 0.36), 0.70, N + 0.592), Vector3(0.012, 0.16, 0.02), poi)
		if i == ip: M.b(Vector3(x, 1.56, N + 0.22), Vector3(e, 0.10, 0.44), _acier()); M.b(Vector3(x, 1.94, N + 0.15), Vector3(0.26, 0.66, 0.26), _acier()); M.b(Vector3(x, 1.505, N + 0.24), Vector3(e * 0.6, 0.006, 0.06), M.lum(Color(1.0, 0.92, 0.78), 3.0))
		elif i == ie and L > 3.0: M.b(Vector3(x, 1.62, N + 0.12), Vector3(e - 0.02, 0.024, 0.24), _bois(M)); M.b(Vector3(x, 1.96, N + 0.12), Vector3(e - 0.02, 0.024, 0.24), _bois(M)); Echoppe.garnir(M, Vector3(x, 1.632, N - 0.14), Basis.IDENTITY, e - 0.06, 0.30, "bocaux"); Echoppe.garnir(M, Vector3(x, 1.972, N - 0.10), Basis.IDENTITY, e - 0.06, 0.30, "pots")
		else: M.b(Vector3(x, 1.84, N + 0.165), Vector3(e, 0.68, 0.33), fa); M.b(Vector3(x, 1.84, N + 0.336), Vector3(e - 0.008, 0.67, 0.016), fa); M.b(Vector3(x + (e * 0.36 if i % 2 else -e * 0.36), 1.60, N + 0.35), Vector3(0.012, 0.14, 0.018), poi)
	# l'évier et son robinet col de cygne, la plaque
	M.b(Vector3(xe, 0.912, N + 0.33), Vector3(0.50, 0.008, 0.42), _acier()); M.b(Vector3(xe, 0.917, N + 0.34), Vector3(0.40, 0.004, 0.32), Piece.mat("", Color(0.32, 0.33, 0.35), 1, 0.3, 0.8)); M.cyl(Vector3(xe, 1.05, N + 0.10), 0.013, 0.28, poi); M.cyl(Vector3(xe, 1.19, N + 0.18), 0.012, 0.17, poi, Basis(Vector3.RIGHT, PI / 2)); M.cyl(Vector3(xe, 1.16, N + 0.265), 0.012, 0.06, poi); M.b(Vector3(xe + 0.06, 0.96, N + 0.10), Vector3(0.07, 0.012, 0.016), poi)
	M.b(Vector3(xp, 0.914, N + 0.33), Vector3(0.52, 0.008, 0.48), _noir()); for q in [[-0.12, -0.11, 0.09], [0.12, -0.11, 0.07], [-0.12, 0.11, 0.07], [0.12, 0.11, 0.09]]: M.cyl(Vector3(xp + q[0], 0.92, N + 0.33 + q[1]), q[2], 0.004, Piece.mat("", Color(0.17, 0.17, 0.18), 1, 0.3))
	M.cyl(Vector3(xp + 0.12, 0.99, N + 0.44), 0.105, 0.13, Piece.mat("", G.ac, 1, 0.22)); M.cyl(Vector3(xp + 0.12, 1.06, N + 0.44), 0.107, 0.012, _acier()); M.cyl(Vector3(xp + 0.12, 1.08, N + 0.44), 0.014, 0.03, _noir())   # la cocotte
	# ce qui reste sur le plan : bouteilles d'huile, planche, couteaux, micro-ondes
	M.flacons(Vector3(xe + 0.40, 0.91, N + 0.12), Vector3(0.11, 0, 0), 3); M.b(Vector3(xe - 0.42, 1.08, N + 0.05), Vector3(0.24, 0.34, 0.02), _bois(M)); var xc := (xe + xp) / 2 + 0.25
	if L > 3.6: M.b(Vector3(xc, 1.05, N + 0.24), Vector3(0.48, 0.27, 0.34), _acier()); M.b(Vector3(xc - 0.05, 1.05, N + 0.413), Vector3(0.32, 0.21, 0.008), Piece.mat("", Color(0.02, 0.02, 0.025), 1, 0.08)); M.b(Vector3(xc + 0.18, 1.12, N + 0.414), Vector3(0.07, 0.03, 0.006), M.lum(Color(0.3, 0.9, 0.5), 1.5))
	# le frigo, au coin du couloir : deux portes, poignées, papiers aimantés
	var fr := Vector3(x1 - 0.4 if s == 0 else x0 + 0.4, 0, S - 0.4); var ff := _acier() if M.riche else Piece.mat("", Color(0.90, 0.90, 0.88), 1, 0.28); M.b(fr + Vector3(0, 0.96, 0.03), Vector3(0.70, 1.88, 0.60), ff); M.mur(fr + Vector3(0, 0.95, 0), Vector3(0.7, 1.9, 0.70))
	M.b(fr + Vector3(0, 1.52, -0.30), Vector3(0.69, 0.75, 0.05), ff); M.b(fr + Vector3(0, 0.62, -0.30), Vector3(0.69, 1.03, 0.05), ff); for q in [[1.32, 0.26], [0.92, 0.36]]: M.b(fr + Vector3(0.27, q[0], -0.355), Vector3(0.022, q[1], 0.022), _acier()); for y in [-0.10, 0.10]: M.b(fr + Vector3(0.27, q[0] + y, -0.335), Vector3(0.016, 0.016, 0.03), _acier())
	for q in [[-0.16, 1.62, Color(0.95, 0.94, 0.88), 0.12, 0.16], [0.02, 1.70, Color(0.96, 0.86, 0.42), 0.075, 0.075], [-0.20, 1.40, Color(0.55, 0.75, 0.88), 0.10, 0.07], [0.0, 1.50, Color(0.90, 0.45, 0.35), 0.03, 0.03]]: M.b(fr + Vector3(q[0], q[1], -0.3275), Vector3(q[3], q[4], 0.004), Piece.mat("", q[2], 1, 0.9))
	# la table et ses chaises ; dans une villa, un îlot de marbre et ses tabourets
	var ta := Vector3(c.x, 0, c.y + 0.5)
	if M.riche == 2 and R.size.x > 6.0:
		M.b(ta + Vector3(0, 0.45, 0), Vector3(2.0, 0.86, 0.75), fa); M.mur(ta + Vector3(0, 0.45, 0), Vector3(2.2, 0.9, 0.9)); M.b(ta + Vector3(0, 0.90, 0.10), Vector3(2.25, 0.05, 1.05), pl); coupe(M, ta + Vector3(-0.6, 0.925, 0)); M.flacons(ta + Vector3(0.65, 0.925, -0.1), Vector3(0.12, 0, 0), 3)
		for i in 3: M.pose("m:bar_chair_round_01", ta + Vector3(-0.7 + i * 0.7, 0, 0.92), PI, 1.0, false)
		for x in [-0.55, 0.55]: suspension(M, ta + Vector3(x, 0.12, 0), G.ac)
	else:
		table(M, ta, Vector3(0.80, 0.75, 1.15) if R.size.y > 4.3 else Vector3(0.75, 0.75, 0.95), 2); suspension(M, ta, G.ac); for k in [-1.0, 1.0]: M.pose("dining_chair_02", ta + Vector3(k * 0.62, 0, 0.04 * k), -k * PI / 2 + 0.12, 1, false)
	if R.size.x > 4.0: plante(M, Vector3(x0 + 0.30 if s == 0 else x1 - 0.30, 0, S - 0.30), 0.8, 0)

## des vêtements pendus, de profil, sous une tringle : c = le milieu de la tringle
static func pendre(M: Maison, c: Vector3, l: float, n: int, r := 0.0) -> void:
	var B := Basis(Vector3.UP, r); M.cyl(c, 0.013, l, _acier(), B * Basis(Vector3.BACK, PI / 2)); var T := [Color("23262e"), Color("4b5563"), Color("b9b2a4"), Color("6b2f2c"), Color("2f4a3f"), Color("8a6a48"), Color("e6e1d6"), Color("36476a"), Color("7a7f86")]
	for i in n:
		var x := -l / 2 + l * (i + 0.5) / n; var k := M.g.randi(); var h := [0.72, 0.80, 1.02, 0.66][k % 4] as float; var e := [0.045, 0.06, 0.075][k % 3] as float; var t := Piece.mat("rideau", T[(k / 7) % T.size()], 1.6, 1.0); var q := c + B * Vector3(x, 0, 0); var a := r + M.g.randf_range(-0.10, 0.10)
		M.cyl(q - Vector3(0, 0.03, 0), 0.0035, 0.07, _acier()); M.mou(q - Vector3(0, 0.10 + h / 2, 0), Vector3(e, h, 0.40), t, a, 0.016); M.mou(q - Vector3(0, 0.09, 0), Vector3(e * 0.8, 0.07, 0.24), t, a, 0.006)   # l'épaule tombe
static func piles(M: Maison, p: Vector3, r: float, l: float, n: int) -> void:   # des piles de linge plié
	var B := Basis(Vector3.UP, r); var T := [Color(0.90, 0.88, 0.83), Color(0.52, 0.60, 0.68), Color(0.66, 0.50, 0.44), Color(0.36, 0.40, 0.44), Color(0.78, 0.74, 0.60)]
	for i in n: for k in 2 + M.g.randi() % 3: M.mou(p + B * Vector3(-l / 2 + l * (i + 0.5) / n, 0.028 + k * 0.052, 0), Vector3(l / n * 0.82, 0.056, 0.27), Piece.mat("rideau", T[M.g.randi() % 5], 1.4, 1.0), r + M.g.randf_range(-0.04, 0.04), 0.006)
static func dressing(M: Maison, R: Rect2, sg: float) -> void:
	var bo := _bois(M); var c := R.get_center(); var lo := R.size.x - 1.2
	for d in [1.0, -1.0]:
		var z := (R.position.y + 0.12) if d > 0 else (R.end.y - 0.12); var r := 0.0 if d > 0 else PI; var n := maxi(2, roundi(lo / 1.15)); var e := lo / n; M.b(Vector3(c.x, 1.10, z + d * 0.012), Vector3(lo, 2.2, 0.024), bo); M.b(Vector3(c.x, 2.21, z + d * 0.27), Vector3(lo + 0.03, 0.03, 0.55), bo); M.b(Vector3(c.x, 0.05, z + d * 0.26), Vector3(lo, 0.10, 0.50), bo)
		M.b(Vector3(c.x, 2.17, z + d * 0.50), Vector3(lo - 0.1, 0.01, 0.02), M.lum(Color(1.0, 0.88, 0.70), 3.0))
		for i in n + 1: M.b(Vector3(c.x - lo / 2 + i * e, 1.10, z + d * 0.27), Vector3(0.025, 2.2, 0.53), bo)
		for i in n:
			var x := c.x - lo / 2 + (i + 0.5) * e
			if (i + (0 if d > 0 else 1)) % 3 != 2: pendre(M, Vector3(x, 1.98, z + d * 0.28), e - 0.06, 8 + M.g.randi() % 4); M.b(Vector3(x, 0.62, z + d * 0.27), Vector3(e - 0.03, 0.022, 0.50), bo); Echoppe.garnir(M, Vector3(x, 0.10, z + d * 0.08), Basis(Vector3.UP, r), e - 0.08, 0.34, "baskets"); piles(M, Vector3(x, 0.632, z + d * 0.27), r, e - 0.1, 3)
			else: for k in 5: M.b(Vector3(x, 0.52 + k * 0.36, z + d * 0.27), Vector3(e - 0.03, 0.022, 0.50), bo); piles(M, Vector3(x, 0.532 + k * 0.36, z + d * 0.27), r, e - 0.1, 3)
	M.pose("m:Ottoman_01", Vector3(c.x + sg * 0.3, 0, c.y), PI / 2, 0.9); M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.22)
static func sport(M: Maison, R: Rect2, sg: float, S: float) -> void:
	var c := R.get_center(); var fo := (R.end.x if sg > 0 else R.position.x) - sg * 0.12; M.pose("m:tapis_course", Vector3(fo - sg * 0.75, 0, c.y + 0.2), sg * PI / 2 + PI); M.pose("m:banc_muscu", Vector3(c.x + sg * 0.1, 0, S - 1.05), PI / 2)
	M.b(Vector3(c.x - sg * 1.9, 0.012, S - 1.0), Vector3(1.8, 0.024, 0.7), Piece.mat("caoutchouc", Color(0.42, 0.52, 0.60), 1.0, 0.9)); M.pose("m:sac_frappe", Vector3(c.x - sg * 1.6, Maison.H - 1.75, c.y - 0.5), 0, 1, false); M.cyl(Vector3(c.x - sg * 1.6, Maison.H - 0.13, c.y - 0.5), 0.01, 0.26, _acier()); M.mur(Vector3(c.x - sg * 1.6, 1.2, c.y - 0.5), Vector3(0.36, 1.4, 0.36))
	for i in 3: M.mou(Vector3(fo - sg * 0.25, 0.06 + i * 0.07, S - 0.4), Vector3(0.34, 0.07, 0.26), Piece.mat("rideau", Color(0.90, 0.90, 0.88), 1.4, 1.0), 0.05 * i, 0.006)
static func bain(M: Maison, R: Rect2, sg: float, N: float, S: float) -> void:
	var c := R.get_center(); var fo := (R.end.x if sg > 0 else R.position.x) - sg * 0.12; var bl := Piece.mat("", Color(0.95, 0.95, 0.94), 1, 0.12); var ch := _acier(); var se := Piece.mat("rideau", [Color(0.50, 0.62, 0.66), Color(0.86, 0.80, 0.70), Color(0.60, 0.36, 0.32), Color(0.40, 0.48, 0.42)][absi(int(M.bat.id)) % 4], 1.6, 1.0)
	M.b(Vector3(c.x, 1.90, S - 0.03), Vector3(0.50, 0.03, 0.05), ch); M.b(Vector3(c.x, 1.88, S - 0.06), Vector3(0.44, 0.014, 0.02), M.lum(Color(1.0, 0.96, 0.88), 4.0)); M.mou(Vector3(c.x, 0.016, S - 0.85), Vector3(0.85, 0.03, 0.55), se, 0.0, 0.004)
	Echoppe.garnir(M, Vector3(c.x - sg * 0.62, 1.265, S + 0.12), Basis(Vector3.UP, PI), 0.44, 0.30, "flacons"); M.b(Vector3(c.x - sg * 0.62, 1.25, S - 0.10), Vector3(0.50, 0.02, 0.24), Piece.mat("", Color(0.72, 0.80, 0.82), 1, 0.08))
	var xt := (R.position.x if sg > 0 else R.end.x) + sg * 0.09; var zt := N + 0.55; M.cyl(Vector3(xt + sg * 0.06, 1.35, zt), 0.010, 0.62, ch, Basis(Vector3.RIGHT, PI / 2)); M.mou(Vector3(xt + sg * 0.065, 1.05, zt), Vector3(0.035, 0.62, 0.46), se, 0.0, 0.010)   # le porte-serviettes
	if R.size.x > 5.0 or M.riche:   # une vraie baignoire
		var l := 1.70; var p := Vector3(fo - sg * (l / 2 + 0.02), 0, S - 0.40); for q in [[0, 0.28, -0.355, l, 0.56, 0.07], [0, 0.28, 0.355, l, 0.56, 0.07], [-l / 2 + 0.05, 0.28, 0, 0.10, 0.56, 0.70], [l / 2 - 0.05, 0.28, 0, 0.10, 0.56, 0.70], [0, 0.10, 0, l - 0.1, 0.16, 0.66]]: M.b(p + Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), bl)
		M.mur(p + Vector3(0, 0.3, 0), Vector3(l, 0.6, 0.78)); M.b(p + Vector3(0, 0.40, 0), Vector3(l - 0.16, 0.006, 0.64), Piece.mat("", Color(0.66, 0.82, 0.86), 1, 0.04)); M.cyl(p + Vector3(sg * (l / 2 - 0.05), 0.68, 0), 0.016, 0.24, ch); M.cyl(p + Vector3(sg * (l / 2 - 0.13), 0.80, 0), 0.014, 0.18, ch, Basis(Vector3.BACK, PI / 2)); M.mou(p + Vector3(-sg * 0.3, 0.50, -0.37), Vector3(0.46, 0.34, 0.05), se, 0.0, 0.008)
	else:
		var p := Vector3(fo - sg * 0.32, 0, S - 0.30); M.cyl(p + Vector3(0, 0.27, 0), 0.17, 0.54, Piece.mat("bois", Color(0.72, 0.56, 0.38), 3.0, 0.9), Basis.IDENTITY, 0.21); M.mou(p + Vector3(0.02, 0.55, 0), Vector3(0.32, 0.12, 0.30), se, 0.4, 0.02); M.mur(p + Vector3(0, 0.3, 0), Vector3(0.4, 0.6, 0.4))
	M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.17)
static func buanderie(M: Maison, R: Rect2, sg: float, N: float, S: float) -> void:
	var c := R.get_center(); var fo := (R.end.x if sg > 0 else R.position.x) - sg * 0.12; var bl := Piece.mat("", Color(0.91, 0.92, 0.93), 1, 0.25)
	piles(M, Vector3(fo - sg * 1.75, 0.0, N + 0.25), 0.0, 0.01, 0); Echoppe.garnir(M, Vector3(fo - sg * 0.8, 1.465, N - 0.04), Basis.IDENTITY, 1.4, 0.30, "boites"); M.mou(Vector3(fo - sg * 0.45, 0.90, N + 0.32), Vector3(0.40, 0.08, 0.30), Piece.mat("rideau", Color(0.55, 0.66, 0.74), 1.4, 1.0), 0.1, 0.014)
	var e := Vector3(c.x - sg * 0.95, 0, N + 0.42); for x in [-0.45, 0.45]: for k in [-1.0, 1.0]: M.cyl(e + Vector3(x, 0.48, k * 0.12), 0.009, 0.98, bl, Basis(Vector3.RIGHT, k * 0.24))   # l'étendoir et le linge qui sèche
	for i in 5: M.cyl(e + Vector3(0, 0.96, -0.22 + i * 0.11), 0.005, 0.95, bl, Basis(Vector3.BACK, PI / 2))
	for i in 3: M.mou(e + Vector3(-0.28 + i * 0.27, 0.72, -0.11 + i * 0.11), Vector3(0.23, 0.48, 0.022), Piece.mat("rideau", [Color(0.88, 0.86, 0.80), Color(0.34, 0.44, 0.58), Color(0.70, 0.38, 0.34)][i], 1.4, 1.0), 0.0, 0.010)
	M.mur(e + Vector3(0, 0.5, 0), Vector3(0.95, 1.0, 0.5)); M.cyl(Vector3(fo - sg * 0.30, 1.72, S - 0.32), 0.24, 1.15, bl); M.cyl(Vector3(fo - sg * 0.30, 1.05, S - 0.32), 0.012, 0.30, Piece.mat("", Color(0.72, 0.42, 0.26), 1, 0.3, 0.9)); M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.17)   # le ballon d'eau chaude
static func enfant(M: Maison, R: Rect2, sg: float, N: float, S: float) -> void:
	var c := R.get_center(); var bx := (R.position.x if sg > 0 else R.end.x) + sg * 0.12; Piece.carpette(M, Vector3(c.x, 0.004, c.y), Vector2(2.1, 1.5), 1)
	for i in 5: var a := i * 1.9; Echoppe._n("cube" if i % 2 else "boule", Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * (0.07 if i % 2 else 0.06)), Vector3(c.x + cos(a) * 0.55, 0.05 if i % 2 else 0.075, c.y + sin(a) * 0.4)), [Color("d8342a"), Color("2a72c8"), Color("e8b41e"), Color("3a9a52"), Color("b04a9a")][i])
	for i in 2: affiche(M, Vector3(c.x - sg * (0.2 + i * 0.75), 1.65, N + 0.012), 0.0, 4 + (absi(int(M.bat.id)) + i * 3) % 4)
	M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.20); if R.size.y > 3.6: etagere(M, Vector3(bx, 0, S - 0.62), sg * PI / 2, 0.80, 1.05, ["jouets", "livres"], Piece.mat("", Color(0.90, 0.89, 0.86), 1, 0.4), 0.32)
static func affiche(M: Maison, p: Vector3, r: float, i: int) -> void:   # une affiche punaisée
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(0.50, 0.70); q.mesh = m; var a := StandardMaterial3D.new(); a.albedo_texture = load("res://assets/tex/tableaux.webp"); a.uv1_scale = Vector3(0.242, 0.492, 1); a.uv1_offset = Vector3(i % 4 / 4.0 + 0.004, i / 4 / 2.0 + 0.004, 0); a.roughness = 0.8; q.material_override = a; q.transform = Transform3D(Basis(Vector3.UP, r), p); M.add_child(q)
static func salon(M: Maison, R: Rect2, sg: float, N: float, S: float, gr: bool) -> void:
	var c := R.get_center(); var bx := (R.position.x if sg > 0 else R.end.x) + sg * 0.12; var fo := (R.end.x if sg > 0 else R.position.x) - sg * 0.12; var r := sg * PI / 2
	lampadaire(M, Vector3(bx + sg * 0.32, 0, S - 0.35)); plante(M, Vector3(fo - sg * 0.36, 0, N + 0.42), 1.05, 0); var i := absi(int(M.bat.id))
	if R.size.y > 4.6: var z := R.position.y + R.size.y * 0.18; etagere(M, Vector3(bx, 0, z), r, minf(1.5, R.size.y * 0.24), 0.95, ["disques", "livres"], _bois(M), 0.32); M.pose("boombox" if i % 2 else "ceramic_vase_01", Vector3(bx + sg * 0.17, 0.95, z), r, 0.7, false); murs(M, Vector3(bx - sg * 0.02, 1.62, z), r, i % 3)
	if not gr: M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.22)
	else: for q in [[-0.4, -0.30], [0.3, 0.30]]: M.lampe(Vector3(c.x + sg * q[0], 2.2, c.y + R.size.y * q[1]), Color(1.0, 0.86, 0.68), 1.5 if M.nuit > 0.3 else 1.0, 6.5)
	if gr: M.pose("biblio", Vector3(bx + sg * 0.20, 0, R.end.y - R.size.y * 0.27), r); M.pose("biblio", Vector3(bx + sg * 0.20, 0, R.end.y - R.size.y * 0.27 + 0.98), r); murs(M, Vector3(fo + sg * 0.02, 1.7, c.y + R.size.y * 0.30), -r, 0)
static func chambre(M: Maison, R: Rect2, sg: float, N: float, S: float) -> void:
	var c := R.get_center(); var bx := (R.position.x if sg > 0 else R.end.x) + sg * 0.12; var i := absi(int(M.bat.id)); M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.20)
	var z := R.end.y - 0.62; var p := Vector3(bx, 0, z); M.b(p + Vector3(sg * 0.02, 1.62, 0), Vector3(0.03, 0.10, 0.80), _bois(M))   # la patère de la porte, un pull et une veste
	for k in 3: M.cyl(p + Vector3(sg * 0.06, 1.61, -0.28 + k * 0.28), 0.008, 0.07, _acier(), Basis(Vector3.BACK, PI / 2)); if k != 1: M.mou(p + Vector3(sg * 0.09, 1.20, -0.28 + k * 0.28), Vector3(0.11, 0.78, 0.30), Piece.mat("rideau", [Color(0.24, 0.28, 0.36), Color.WHITE, Color(0.55, 0.42, 0.30)][k], 1.4, 1.0), 0.0, 0.022)
	if R.size.x > 5.5: M.pose("ArmChair_01", Vector3(bx + sg * 1.5, 0, S - 0.75), PI - 0.4 * sg); lampadaire(M, Vector3(bx + sg * 2.25, 0, S - 0.35)); murs(M, Vector3(c.x - sg * 1.6, 1.65, N - 0.02), 0.0, i)
static func bureau(M: Maison, R: Rect2, sg: float) -> void: var c := R.get_center(); var bx := (R.position.x if sg > 0 else R.end.x) + sg * 0.12; M.plafonnier(Vector3(c.x, Maison.H, c.y), 0.20); Piece.carpette(M, Vector3(c.x + sg * 0.5, 0.004, c.y), Vector2(1.9, 2.6), 0); lampadaire(M, Vector3(bx + sg * 0.3, 0, R.position.y + 0.42))
## le couloir : portemanteau et chaussures à l'entrée, paillasson, cadres entre les portes
static func couloir(M: Maison, c: float, portes: Array) -> void:
	var z1 := M.P / 2; M.b(Vector3(0, 0.026, z1 - 0.42), Vector3(0.85, 0.02, 0.52), Piece.mat("moquette", Color(0.34, 0.28, 0.22), 1.6, 1.0)); var i := absi(int(M.bat.id)); var mis := false
	for s in 2:
		var sg := -1.0 if s == 0 else 1.0; var x := sg * (c - 0.075); var D: Array = portes[s]; var r := -sg * PI / 2   # D : les milieux des portes, du plus près de l'entrée au plus loin
		if not mis and z1 - D[0] > 1.55:
			mis = true; var z := z1 - 0.62; M.b(Vector3(x - sg * 0.01, 1.66, z), Vector3(0.03, 0.12, 0.78), _bois(M)); M.b(Vector3(x - sg * 0.12, 1.86, z), Vector3(0.24, 0.022, 0.80), _bois(M)); M.mou(Vector3(x - sg * 0.13, 1.93, z + 0.2), Vector3(0.20, 0.10, 0.22), Piece.mat("rideau", Color(0.30, 0.26, 0.24), 1.6, 1.0), 0.2, 0.01)
			for k in 4: M.cyl(Vector3(x - sg * 0.05, 1.63, z - 0.29 + k * 0.19), 0.008, 0.07, _or(), Basis(Vector3.BACK, PI / 2)); if k != 2: M.mou(Vector3(x - sg * 0.085, 1.19, z - 0.29 + k * 0.19), Vector3(0.12, 0.84, 0.22), Piece.mat("rideau", [Color("2b3444"), Color("7a5a3a"), Color.WHITE, Color("4a5a48")][k], 1.6, 1.0), 0.0, 0.022)
			for k in 3: M.poser("commerces", "baskets", Vector3(x - sg * 0.18, 0.025, z - 0.28 + k * 0.28), r + 0.1 * (k - 1), 1.0)
		for k in D.size() - 1:
			var zm: float = (D[k] + D[k + 1]) / 2; if absf(D[k] - D[k + 1]) > 1.9: murs(M, Vector3(x + sg * 0.005, 1.68, zm), r, 0 if (k + s) % 2 == 0 else (1 if s else 3)) if absf(D[k] - D[k + 1]) > 2.4 else M.pose("hanging_picture_frame_01", Vector3(x + sg * 0.005, 1.40, zm), r, 1.0, false)
	if M.genre != "villa": plante(M, Vector3(c - 0.32, 0, -M.P / 2 + 0.32), 0.9, 0)
	else: plante(M, Vector3(c - 0.38, 0, -M.P / 2 + 0.40), 1.2, 0); plante(M, Vector3(-c + 0.36, 0, z1 - 0.40), 1.1, 0)
