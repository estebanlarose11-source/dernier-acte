class_name Armurerie extends Salle
## L'armurerie : les longues au mur du fond, les pistolets sous verre dans le comptoir, les munitions sur les côtés. L'armurier parle, on choisit, on paie.
## La nuit, on peut décrocher ce qui n'est pas derrière le verre blindé. Les gestes sont dans Sorties (_armurier), les pages dans PagesArmes.
const NOMS := [["ARMURERIE DU CANAL", "1f2a1c"], ["AU VIEUX CALIBRE", "3a2416"], ["ARMURERIE VALMÈRE", "1a2430"], ["TIR ET CHASSE", "4a2018"]]
const QUI := [["Raymond", "Male_Adult_18"], ["Odile", "Business_Female_03"], ["Marcel", "Male_Adult_10"], ["Yvan", "Male_Adult_04"]]
const BLINDE := 40000.0        # au-dessus de ce prix, l'arme dort derrière un verre qu'on ne casse pas
const REVENIR := 4             # jours avant qu'on puisse y retourner la nuit
var qui := "Raymond"
var expo: Array = []           # {k, c : où elle est, p : où l'on se tient, n : l'objet, verre}
func _init(o0: Dictionary, nuit0 := 0.0, casse := false) -> void:
	nom = Magasin.joli(o0.nom); graine = int(o0.id); cle = "a%d" % graine; super._init("s_arme", nuit0, casse)
## le modèle seul, sans les mains
static func modele(k: String) -> Mesh:
	if k == "juxta": return Piece.bibelot("juxta", "arme_juxta")
	var m := Piece.bibelot("armes", "arme_" + k); return m if m else Piece.bibelot("objets", "arme_" + k)
func _arme(k: String, c: Vector3, base: Basis, ou: Vector3, verre := false) -> void:
	var m := MeshInstance3D.new(); m.mesh = modele(k); if m.mesh == null: m.free(); return
	var a := m.mesh.get_aabb(); m.transform = Transform3D(base, c - base * a.get_center()); m.visibility_range_end = 30.0; add_child(m); expo.append({"k": k, "c": c, "p": ou, "n": m, "verre": verre})
## où les crochets touchent le dessous de chaque arme (mesuré sur les modèles, à l'échelle du mur)
const CROCHETS := {"sniper": [[-0.61, -0.139], [0.51, 0.173]], "m4a1": [[-0.47, -0.008], [0.30, 0.055]], "ak74": [[-0.51, 0.032], [0.25, 0.084]], "spas12": [[-0.31, -0.014], [0.37, -0.116]], "scorpion": [[0.08, -0.092], [0.26, -0.001]], "saiga": [[-0.36, 0.025], [0.30, 0.069]], "kdw": [[-0.27, 0.164], [0.23, 0.15]], "juxta": [[-0.45, -0.13], [0.42, 0.055]]}
func _armurerie() -> void:
	H = 3.3; var bois := mat("bois", Color(0.62, 0.50, 0.38), 0.55, 0.55); var sombre := mat("", Color(0.075, 0.08, 0.085), 1, 0.55, 0.3); var acier := mat("", Color(0.42, 0.43, 0.45), 1, 0.35, 0.85); var vert := mat("", Color(0.36, 0.41, 0.34), 1, 0.9); var chaud := lum(Color(1.0, 0.88, 0.68), 3.2)
	_murs(mat("beton", Color(0.60, 0.58, 0.55), 0.4, 0.45), vert, bois, mat("", Color(0.62, 0.61, 0.58), 1, 0.9)); env.ambient_light_energy = 0.95; b(Vector3(0, 0.012, 1.2), Vector3(2.6, 0.02, 5.6), mat("moquette", Color(0.17, 0.19, 0.17), 0.8, 1.0))
	# le mur du fond : panneau noir, barres d'acier, les longues armes couchées, éclairées par-dessous
	var f := -L / 2 + 0.06; var clair := mat("", Color(0.70, 0.66, 0.58), 1, 0.85); b(Vector3(0, 1.88, f), Vector3(8.2, 2.24, 0.08), clair); for s in [-1.0, 1.0]: b(Vector3(s * 4.14, 1.6, f + 0.08), Vector3(0.12, 3.2, 0.24), bois); b(Vector3(s * 1.22, 1.88, f + 0.06), Vector3(0.06, 2.24, 0.06), bois)
	for i in 11: b(Vector3(0, 0.90 + i * 0.2, f + 0.042), Vector3(8.1, 0.006, 0.004), mat("", Color(0.40, 0.37, 0.32), 1, 0.9))   # les rainures du panneau
	b(Vector3(0, 3.06, f + 0.12), Vector3(8.3, 0.16, 0.30), bois); b(Vector3(0, 2.97, f + 0.22), Vector3(8.0, 0.02, 0.04), chaud); b(Vector3(0, 2.66, f + 0.07), Vector3(2.2, 0.34, 0.03), sombre); texte(Vector3(0, 2.70, f + 0.09), 0.0, nom.to_upper(), 0.17 if nom.length() < 17 else 0.14, Color(1.0, 0.87, 0.62))
	var z := -L / 2 + 2.1; var L0 := [["sniper", -2.62, 2.60], ["m4a1", 2.62, 2.60], ["ak74", -2.62, 1.94], ["spas12", 2.62, 1.94], ["scorpion", -2.62, 1.26], ["saiga", 2.62, 1.26], ["kdw", 0.0, 1.92], ["juxta", 0.0, 1.26]]
	for q in L0:
		_arme(q[0], Vector3(q[1], q[2], f + 0.17), Basis(Vector3.UP, PI / 2).scaled(Vector3.ONE * (1.5 if q[0] != "kdw" else 1.8)), Vector3(q[1] * 0.75, 0, z - 0.75))
		for s in CROCHETS[q[0]]: b(Vector3(q[1] + s[0], q[2] + s[1] - 0.008, f + 0.12), Vector3(0.022, 0.016, 0.17), acier); b(Vector3(q[1] + s[0], q[2] + s[1] + 0.006, f + 0.205), Vector3(0.022, 0.044, 0.012), acier); b(Vector3(q[1] + s[0], q[2] + s[1] - 0.012, f + 0.046), Vector3(0.05, 0.07, 0.010), acier)
		b(Vector3(q[1], q[2] - 0.36, f + 0.055), Vector3(1.7, 0.10, 0.012), sombre); texte(Vector3(q[1], q[2] - 0.345, f + 0.066), 0.0, "%s   ·   %s" % [Donnees.ARMES[q[0]].n, Campagne.eur(Campagne.ARSENAL[q[0]][0])], 0.085, Color(1.0, 0.92, 0.76))
	for x in [-2.6, 0.0, 2.6]: lampe(Vector3(x, 2.75, f + 1.25), Color(1.0, 0.93, 0.82), 2.6, 3.6)
	# le comptoir : trois pistolets sous verre, la caisse
	b(Vector3(0, 0.42, z), Vector3(5.0, 0.84, 0.70), bois, true); b(Vector3(0, 0.05, z + 0.36), Vector3(5.0, 0.10, 0.02), sombre); mur(Vector3(0, 1.3, z), Vector3(5.0, 2.6, 0.7)); b(Vector3(-0.8, 0.85, z), Vector3(3.2, 0.02, 0.66), mat("moquette", Color(0.12, 0.05, 0.05), 1.0, 1.0)); b(Vector3(1.65, 0.93, z), Vector3(1.7, 0.18, 0.74), bois); b(Vector3(1.65, 1.03, z), Vector3(1.74, 0.03, 0.78), sombre)
	b(Vector3(-0.8, 0.95, z), Vector3(3.2, 0.18, 0.66), Logis.verre()); for s in [-1.0, 1.0]: b(Vector3(-0.8, 1.035, z + s * 0.33), Vector3(3.22, 0.016, 0.016), acier); b(Vector3(-0.8, 0.985, z - s * 0.31), Vector3(3.1, 0.006, 0.012), lum(Color(1.0, 0.94, 0.82), 4.0))
	for i in 3:
		var k: String = Campagne.POCHE[i]; var x := -1.9 + i * 1.1; _arme(k, Vector3(x, 0.885, z), Basis(Vector3.UP, PI / 2 + 0.25) * Basis(Vector3.BACK, PI / 2) * Basis.IDENTITY.scaled(Vector3.ONE * 1.25), Vector3(x, 0, z + 1.0), true); b(Vector3(x, 0.895, z + 0.285), Vector3(0.40, 0.07, 0.006), mat("", Color(0.92, 0.90, 0.84), 1, 0.8)); texte(Vector3(x, 0.905, z + 0.290), 0.0, Donnees.ARMES[k].n, 0.034, Color(0.08, 0.07, 0.06)); texte(Vector3(x, 0.876, z + 0.290), 0.0, Campagne.eur(Campagne.ARSENAL[k][0]) if Campagne.ARSENAL[k][0] else "déjà à toi", 0.028, Color(0.45, 0.10, 0.06))
	_tiroir(Vector3(2.05, 1.045, z - 0.05)); b(Vector3(1.35, 1.055, z + 0.1), Vector3(0.5, 0.012, 0.32), mat("", Color(0.10, 0.22, 0.15), 1, 0.95))
	# à droite : boîtes de munitions ; à gauche : le râtelier fermé, les cibles
	var T := [Color(0.42, 0.14, 0.11), Color(0.17, 0.25, 0.18), Color(0.52, 0.42, 0.22), Color(0.15, 0.18, 0.25), Color(0.46, 0.38, 0.28)]; var X := W / 2 - 0.22
	for y in [0.10, 0.62, 1.14, 1.66, 2.18]: b(Vector3(X, y, 0.6), Vector3(0.42, 0.03, 4.6), bois)
	for zz in [-1.7, 0.6, 2.9]: b(Vector3(X, 1.12, zz), Vector3(0.42, 2.24, 0.04), bois)
	mur(Vector3(X, 1.1, 0.6), Vector3(0.44, 2.2, 4.7))
	for i in 5:   # des petites boîtes de carton rangées par calibre, une bande claire sur chacune
		for j in 15:
			var zz := -1.52 + j * 0.30 + (0.0 if j < 8 else 0.06); var c: Color = T[((i * 2 + j / 3) % 5)]; var h := 0.11 if (i + j / 3) % 2 else 0.17
			for k in 2 if h < 0.15 else 1: b(Vector3(X - 0.02, 0.115 + 0.52 * i + h * (k + 0.5) + 0.004 * k, zz), Vector3(0.26, h, 0.24), mat("", c, 1, 0.85)); b(Vector3(X - 0.152, 0.115 + 0.52 * i + h * (k + 0.5) + 0.004 * k, zz), Vector3(0.004, h * 0.42, 0.19), mat("", Color(0.88, 0.85, 0.76), 1, 0.85))
	texte(Vector3(W / 2 - 0.03, 2.62, 0.6), -PI / 2, "MUNITIONS", 0.20, Color(0.95, 0.88, 0.70))
	for i in 3: _cible(Vector3(-W / 2 + 0.03, 1.95, 2.9 - i * 1.25))
	b(Vector3(-W / 2 + 0.20, 1.05, -2.0), Vector3(0.36, 2.1, 1.5), sombre, true); for i in 5: b(Vector3(-W / 2 + 0.40, 1.1, -2.6 + i * 0.3), Vector3(0.02, 1.9, 0.015), acier); b(Vector3(-W / 2 + 0.40, 1.1, -2.0), Vector3(0.03, 0.12, 0.10), mat("laiton", Color(0.9, 0.76, 0.45), 1, 0.3, 1.0))
	texte(Vector3(-W / 2 + 0.42, 1.98, -2.0), PI / 2, "COFFRE BLINDÉ", 0.09, Color(0.9, 0.86, 0.76))
	b(Vector3(-W / 2 + 0.75, 0.24, 1.7), Vector3(0.7, 0.48, 1.0), mat("bois", Color(0.33, 0.36, 0.24), 0.8, 0.9), true, 0.12); b(Vector3(-W / 2 + 0.72, 0.62, 1.7), Vector3(0.5, 0.28, 0.7), mat("bois", Color(0.36, 0.38, 0.27), 0.8, 0.9), false, -0.2)
	for q in [[-2.2, 1.4], [2.2, 1.4], [0.0, 3.6]]: _suspension(Vector3(q[0], 2.45, q[1]), Color(1.0, 0.88, 0.70), 2.6, Color(0.10, 0.12, 0.10), 7.0)
	lampe(Vector3(0, 2.75, z + 0.5), Color(1.0, 0.90, 0.74), 2.0, 5.5, true); lampe(Vector3(W / 2 - 1.3, 2.7, 0.6), Color(1.0, 0.92, 0.80), 1.6, 4.5)
	# au milieu : une table de chasse, jumelles, étuis et caisses ouvertes
	b(Vector3(0, 0.80, 1.4), Vector3(1.9, 0.06, 0.85), bois); for x in [-0.86, 0.86]: for y in [1.06, 1.74]: b(Vector3(x, 0.39, y), Vector3(0.08, 0.78, 0.08), bois)
	mur(Vector3(0, 0.6, 1.4), Vector3(1.9, 1.2, 0.85)); b(Vector3(0, 0.25, 1.4), Vector3(1.7, 0.03, 0.7), bois); for i in 3: b(Vector3(-0.55 + i * 0.55, 0.38, 1.4), Vector3(0.42, 0.22, 0.5), mat("bois", Color(0.40, 0.42, 0.30), 0.8, 0.9))
	b(Vector3(-0.35, 0.865, 1.4), Vector3(1.05, 0.07, 0.34), mat("", Color(0.09, 0.09, 0.10), 1, 0.6), false, 0.12); b(Vector3(-0.35, 0.885, 1.4), Vector3(1.06, 0.006, 0.35), acier, false, 0.12); for i in 3: b(Vector3(0.45 + 0.17 * i, 0.89, 1.32 + 0.06 * i), Vector3(0.13, 0.12, 0.20), mat("", T[i], 1, 0.85), false, 0.2 * i)
	pts.comptoir = Vector3(1.4, 0, z + 1.05); pts.reveil = pts.comptoir
	var Q: Array = QUI[graine % QUI.size()]; qui = Q[0]; _personne(Q[1], Vector3(1.22, 0, z - 0.72), 0.0, "", "caisse"); if graine % 2: _personne("Male_Adult_05", Vector3(3.7, 0, 2.3), PI / 2, "", "")
func _cible(p: Vector3) -> void:
	b(p, Vector3(0.02, 1.0, 0.72), mat("", Color(0.90, 0.88, 0.82), 1, 0.95)); var R := Basis(Vector3.BACK, PI / 2); for i in 4: cyl(p + Vector3(0.012 + i * 0.002, 0.04, 0), 0.31 - i * 0.08, 0.004, mat("", Color(0.07, 0.07, 0.07) if i % 2 == 0 else Color(0.90, 0.88, 0.82), 1, 0.95), R)
	for i in 5: cyl(p + Vector3(0.022, 0.04 + g.randf_range(-0.2, 0.2), g.randf_range(-0.2, 0.2)), 0.012, 0.004, mat("", Color(0.45, 0.42, 0.38), 1, 1.0), R)
## décrocher une arme : elle disparaît du mur
func decrocher(i: int) -> String: var e: Dictionary = expo[i]; e.n.visible = false; e.pris = true; return e.k
