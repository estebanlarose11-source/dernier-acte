class_name Hangar extends RefCounted
## L'intérieur des entrepôts de la zone industrielle : cinq métiers, tirés au sort une fois pour toutes par bâtiment (appelé par Maison._entrepot).
const N := {"stock": "Entrepôt de colis", "atelier": "Atelier mécanique", "grossiste": "Grossiste alimentaire", "menuiserie": "Menuiserie", "friche": "Friche abandonnée"}
static func sorte(b: Dictionary) -> String:
	if b.has("sorte"): return b.sorte
	return ["stock", "atelier", "grossiste", "friche", "menuiserie", "stock", "atelier"][absi(hash("h%d" % b.id)) % 7]
static func _ob(M: Maison, p: Vector3, n: String, q: Dictionary, cash := 0, dur := 2.8, br := 7) -> void: M.butins.append({"p": p, "n": n, "obj": q, "cash": float(cash), "dur": dur, "bruit": br, "type": "tiroir"})
static func batir(M: Maison) -> void:
	var s := sorte(M.bat); var W := M.W; var P := M.P; var friche := s == "friche"; M.riche = 0; M.alarme = s in ["stock", "grossiste"]
	var so := M.mat("beton", Color(0.98, 0.96, 0.92) if not friche else Color(0.66, 0.62, 0.56), 0.16, 0.55 if not friche else 0.9); var mu := M.mat({"stock": "beton", "atelier": "brique", "grossiste": "metro", "menuiserie": "brique_claire", "friche": "brique"}[s], {"stock": Color(0.86, 0.87, 0.88), "atelier": Color(0.9, 0.84, 0.8), "grossiste": Color(0.95, 0.96, 0.97), "menuiserie": Color(0.95, 0.9, 0.84), "friche": Color(0.72, 0.64, 0.58)}[s], 0.75)
	M._halle(5.4, so, mu, M.mat("rideau_fer", Color(0.86, 0.87, 0.88), 0.5, 0.6)); var fe := M.mat("", Color(0.40, 0.43, 0.46), 1, 0.5, 0.4)
	for c in M.get_children(): if c is OmniLight3D: c.light_energy *= 0.7 if friche else 2.3; c.light_color = Color(0.72, 0.8, 1.0) if friche else Color(1.0, 0.95, 0.86)
	M.env.ambient_light_energy = 0.55 if friche else 0.95
	if not friche: for x in [-W * 0.18, W * 0.18]: for i in 4: M.b(Vector3(x, 4.35, -P / 2 + (i + 0.5) * P / 4), Vector3(0.22, 0.07, 2.4), M.lum(Color(1.0, 0.97, 0.9), 2.6)); M.b(Vector3(x, 4.42, -P / 2 + (i + 0.5) * P / 4), Vector3(0.34, 0.06, 2.6), fe)
	M.b(Vector3(0, 0.55, -P / 2 + 0.08), Vector3(W, 1.1, 0.03), M.mat("", {"stock": Color(0.16, 0.30, 0.46), "atelier": Color(0.42, 0.44, 0.46), "grossiste": Color(0.18, 0.42, 0.26), "menuiserie": Color(0.36, 0.26, 0.18), "friche": Color(0.3, 0.28, 0.26)}[s], 1, 0.8))
	# la charpente : poteaux et fermes en acier, porte de quai, bandes au sol, verrières
	for i in 4:
		var z := -P / 2 + 1.4 + i * (P - 2.8) / 3.0
		for x in [-1.0, 1.0]: for k in [-0.11, 0.11]: M.b(Vector3(x * (W / 2 - 0.22), 2.7, z + k), Vector3(0.2, 5.4, 0.03), fe)
		for x in [-1.0, 1.0]: M.b(Vector3(x * (W / 2 - 0.22), 2.7, z), Vector3(0.03, 5.4, 0.22), fe)
		for y in [4.45, 5.05]: M.b(Vector3(0, y, z), Vector3(W - 0.4, 0.1, 0.12), fe)
		for k in 8: M.b(Vector3(-W / 2 + 0.2 + (k + 0.5) * (W - 0.4) / 8.0, 4.75, z), Vector3(0.05, 0.6, 0.06), fe)
	for x in [-1.0, 1.0]: for i in 3: _verriere(M, Vector3(x * (W / 2 - 0.08), 3.9, -P / 3 + i * P / 3), -x * PI / 2, friche)
	var q := Vector3(W * 0.27, 0, P / 2 - 0.07); M.b(q + Vector3(0, 1.8, 0), Vector3(3.6, 3.6, 0.06), M.mat("rideau_fer", Color(0.75, 0.76, 0.76), 0.8, 0.5, 0.3)); for x in [-1.0, 1.0]: M.b(q + Vector3(x * 1.9, 1.85, -0.03), Vector3(0.18, 3.8, 0.12), M.mat("danger", Color.WHITE, 1.2))
	M.b(q + Vector3(0, 3.8, -0.1), Vector3(4.0, 0.4, 0.35), fe)
	if not friche: for x in [-1.0, 1.0]: M.b(Vector3(x * 1.9, 0.004, -0.6), Vector3(0.09, 0.006, P - 4.5), M.mat("", Color(0.86, 0.66, 0.12), 1, 0.9))
	match s:
		"stock": _stock(M, W, P)
		"atelier": _atelier(M, W, P)
		"grossiste": _grossiste(M, W, P)
		"menuiserie": _menuiserie(M, W, P)
		_: _friche(M, W, P)
static func _verriere(M: Maison, p: Vector3, r: float, casse: bool) -> void:
	var B := Basis(Vector3.UP, r); var c := Color(0.62, 0.78, 1.0).lerp(Color(0.05, 0.07, 0.16), M.nuit); var f := M.mat("", Color(0.2, 0.22, 0.24), 1, 0.6, 0.4)
	for i in 6: if not (casse and (i + int(absf(p.z))) % 3 == 0): M.b(p + B * Vector3(-1.25 + i * 0.5, 0, 0), Vector3(0.47, 0.95, 0.02), M.lum(c, lerpf(1.3, 0.35, M.nuit)), false, r)
	for i in 7: M.b(p + B * Vector3(-1.5 + i * 0.5, 0, 0.02), Vector3(0.04, 1.0, 0.06), f, false, r)
	for y in [-0.5, 0.0, 0.5]: M.b(p + B * Vector3(0, y, 0.02), Vector3(3.04, 0.05, 0.06), f, false, r)
static func _palette(M: Maison, p: Vector3, r: float) -> void:
	var bo := M.mat("bois", Color(0.78, 0.66, 0.5), 0.9); var B := Basis(Vector3.UP, r); for i in 5: M.b(p + B * Vector3(-0.5 + i * 0.25, 0.13, 0), Vector3(0.11, 0.02, 1.15), bo, false, r)
	for z in [-0.5, 0.0, 0.5]: M.b(p + B * Vector3(0, 0.06, z), Vector3(1.15, 0.1, 0.1), bo, false, r)
static func _bureau(M: Maison, p: Vector3, r: float, txt: String) -> void:   # le coin du chef : table, ordinateur, papiers
	var B := Basis(Vector3.UP, r); M.pose("metal_office_desk", p, r); M.pose("classic_laptop", p + Vector3(0, 0.77, 0), r + 0.2, 1, false); _ob(M, p + Vector3(0, 0.8, 0), "Fouiller le bureau", {"mobile": 1} if M.g.randf() < 0.6 else {"tablette": 1}, M.g.randi_range(4, 30) * 10, 2.4)
	M.b(p + B * Vector3(0, 1.7, -0.42), Vector3(1.1, 0.75, 0.03), M.mat("liege", Color.WHITE, 1.0), false, r); M.texte(p + B * Vector3(0, 1.93, -0.39), r, txt, 0.09, Color(0.15, 0.1, 0.06))
	for i in 5: M.b(p + B * Vector3(-0.4 + i * 0.2, 1.6 + 0.05 * (i % 2), -0.40), Vector3(0.15, 0.2, 0.005), M.mat("", [Color(0.95, 0.94, 0.88), Color(0.95, 0.88, 0.55), Color(0.8, 0.9, 0.95)][i % 3], 1, 0.95), false, r)
static func _stock(M: Maison, W: float, P: float) -> void:
	var g := M.g; var or_ := M.mat("", Color(0.80, 0.40, 0.10), 1, 0.45, 0.4); var bl := M.mat("", Color(0.14, 0.28, 0.46), 1, 0.45, 0.4); var fi := M.mat("", Color(0.86, 0.90, 0.93, 1), 1, 0.25)
	for s in [-1.0, 1.0]: for i in 3:   # palettiers : montants bleus, lisses orange
		var c := Vector3(s * W * 0.33, 0, -P * 0.33 + i * P * 0.27)
		for y in [1.35, 2.75]: for x in [-0.5, 0.5]: M.b(c + Vector3(x, y, 0), Vector3(0.05, 0.12, 4.3), or_); M.b(c + Vector3(0, y + 0.07, 0), Vector3(1.05, 0.03, 4.2), M.mat("bois", Color(0.7, 0.6, 0.48), 0.8))
		for x in [-0.5, 0.5]: for z in [-2.15, 0.0, 2.15]: M.b(c + Vector3(x, 2.05, z), Vector3(0.09, 4.1, 0.09), bl)
		for z in [-2.15, 2.15]: for k in 4: var t := Vector3(0.03, 1.2, 0.03); M.b(c + Vector3(0, 0.55 + k, z), Vector3(1.0, 0.04, 0.04), bl)
		for y in [0.0, 1.43, 2.83]: for k in 3:
			if g.randf() > 0.88: continue
			var p := c + Vector3(0, y, -1.4 + k * 1.4); _palette(M, p, 0.0); var h := g.randf_range(0.65, 1.0); var t := g.randi() % 3
			if t == 0: M.b(p + Vector3(0, 0.15 + h / 2, 0), Vector3(1.0, h, 1.0), fi); for q in 3: M.b(p + Vector3(0, 0.3 + q * h * 0.28, 0), Vector3(1.012, 0.03, 1.012), M.mat("", Color(0.65, 0.72, 0.78), 1, 0.3))
			else: for q in 4: M.pose("cardboard_box_01", p + Vector3(-0.24 + (q % 2) * 0.48, 0.15, -0.24 + (q / 2) * 0.48), g.randf_range(-0.12, 0.12) + PI * (q % 2), 1.05 + 0.25 * (t - 1), false)
		M.mur(c + Vector3(0, 1.5, 0), Vector3(1.2, 3, 4.5)); _ob(M, c + Vector3(-s * 0.75, 1.2, 0), "Ouvrir les cartons", [{"produit": 3}, {"baskets": 4}, {"mobile": 2, "casque": 2}, {"console": 2}, {"cartouche": 5}, {"parfum": 5}, {"tablette": 2}][g.randi() % 7], 0, 3.2)
		M.texte(c + Vector3(-s * 0.56, 3.9, 0), -s * PI / 2, "ALLÉE %s%d" % ["A" if s < 0 else "B", i + 1], 0.24, Color(0.95, 0.95, 0.9))
	# la table de tri et son tapis roulant
	var a := M.mat("", Color(0.55, 0.58, 0.6), 1, 0.35, 0.7); M.b(Vector3(0, 0.82, -P * 0.30), Vector3(0.9, 0.08, 6.0), M.mat("", Color(0.06, 0.06, 0.065), 1, 0.7), true); for i in 5: for x in [-0.42, 0.42]: M.b(Vector3(x, 0.4, -P * 0.30 - 2.7 + i * 1.35), Vector3(0.06, 0.8, 0.06), a)
	for x in [-0.48, 0.48]: M.b(Vector3(x, 0.88, -P * 0.30), Vector3(0.05, 0.14, 6.0), a)
	for i in 4: M.pose("cardboard_box_01", Vector3(g.randf_range(-0.1, 0.1), 0.87, -P * 0.30 - 2.3 + i * 1.45), i * 0.5, 0.95, false)
	_chariot(M, Vector3(1.3, 0, 1.6), 0.5)
	for i in 6: M.pose("cardboard_box_01", Vector3(-W * 0.12 + (i % 3) * 0.5, 0.45 * (i / 3), P * 0.27), i * 0.4, 1.2, i < 3)
	M.pose("hand_truck", Vector3(-1.2, 0, 3), 0.6); _palette(M, Vector3(1.1, 0, 5.4), 0.2); _palette(M, Vector3(1.1, 0.15, 5.4), 0.05); _bureau(M, Vector3(-W / 2 + 1.7, 0, P / 2 - 0.75), PI, "TOURNÉES DU JOUR"); M._coffre(Vector3(-W / 2 + 0.5, 0, P / 2 - 2.6), PI / 2)
static func _chariot(M: Maison, p: Vector3, r: float) -> void:   # un chariot élévateur
	var B := Basis(Vector3.UP, r); var ja := M.mat("", Color(0.90, 0.56, 0.06), 1, 0.4, 0.2); var no := M.mat("", Color(0.06, 0.06, 0.065), 1, 0.6); var a := M.mat("", Color(0.35, 0.37, 0.4), 1, 0.4, 0.7)
	for q in [[0, 0.55, -0.35, 1.05, 0.6, 1.5, ja], [0, 0.95, -0.85, 1.0, 0.35, 0.55, ja], [0, 0.92, -0.15, 0.5, 0.12, 0.5, no], [0, 1.2, -0.42, 0.5, 0.55, 0.1, no], [0, 2.08, -0.35, 1.05, 0.06, 1.3, ja], [-0.3, 1.1, 0.72, 0.08, 2.1, 0.12, a], [0.3, 1.1, 0.72, 0.08, 2.1, 0.12, a], [0, 2.1, 0.72, 0.7, 0.08, 0.1, a], [0, 0.45, 0.82, 0.9, 0.5, 0.05, a], [-0.26, 0.10, 1.35, 0.12, 0.05, 1.1, a], [0.26, 0.10, 1.35, 0.12, 0.05, 1.1, a], [-0.48, 1.5, -0.95, 0.06, 1.15, 0.06, ja], [0.48, 1.5, -0.95, 0.06, 1.15, 0.06, ja], [-0.48, 1.45, 0.28, 0.06, 1.25, 0.06, ja], [0.48, 1.45, 0.28, 0.06, 1.25, 0.06, ja], [0, 1.15, 0.22, 0.3, 0.3, 0.04, no]]: M.b(p + B * Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), q[6], false, r)
	for x in [-0.5, 0.5]: for z in [-0.85, 0.35]: M.cyl(p + B * Vector3(x, 0.27, z), 0.27, 0.2, no, B * Basis(Vector3.BACK, PI / 2)); M.cyl(p + B * Vector3(x * 1.22, 0.27, z), 0.13, 0.02, ja, B * Basis(Vector3.BACK, PI / 2))
	M.mur(p + B * Vector3(0, 1, 0.1), Vector3(1.2, 2, 2.4), r)
static func _atelier(M: Maison, W: float, P: float) -> void:
	var g := M.g; var ro := M.mat("", Color(0.62, 0.08, 0.06), 1, 0.4, 0.3); var a := M.mat("", Color(0.55, 0.58, 0.6), 1, 0.35, 0.7); var no := M.mat("", Color(0.05, 0.05, 0.055), 1, 0.7)
	for i in 2:   # deux ponts élévateurs, une voiture dessus
		var c := Vector3(-W * 0.24, 0, -P * 0.27 + i * P * 0.34); var y := 1.55 if i == 0 else 0.12
		for x in [-1.45, 1.45]: M.b(c + Vector3(x, 1.5, 0), Vector3(0.32, 3.0, 0.4), ro, true); M.b(c + Vector3(x, 0.03, 0), Vector3(0.6, 0.06, 0.8), ro); for z in [-0.75, 0.75]: M.b(c + Vector3(x * 0.72, y - 0.05, z), Vector3(0.95, 0.09, 0.14), a)
		M.b(c + Vector3(0, 3.0, 0), Vector3(3.2, 0.14, 0.2), ro); voiture(M, ["golf", "clio", "e46", "206", "208"][g.randi() % 5], c + Vector3(0, y, 0), 0.0 if i else PI, i == 1); if i: M.mur(c + Vector3(0, 0.7, 0), Vector3(1.8, 1.4, 4.2))
	voiture(M, ["205", "clio", "logan", "e30"][g.randi() % 4], Vector3(W * 0.17, 0, P * 0.22), -0.35, true); M.mur(Vector3(W * 0.17, 0.7, P * 0.22), Vector3(1.8, 1.4, 4.0), -0.35)
	for i in 3: M.pose("metal_tool_chest", Vector3(W / 2 - 0.5, 0, -P * 0.36 + i * 1.3), -PI / 2)
	_ob(M, Vector3(W / 2 - 0.9, 0.9, -P * 0.36), "Vider la servante d’outils", {"outillage": 2}, 0, 2.6, 9)
	var eb := M.mat("bois", Color(0.6, 0.48, 0.36), 0.7); M.b(Vector3(W / 2 - 0.45, 0.88, P * 0.05), Vector3(0.8, 0.09, 3.6), eb, true); for z in [-1.6, 0.0, 1.6]: M.b(Vector3(W / 2 - 0.45, 0.42, P * 0.05 + z), Vector3(0.7, 0.84, 0.08), a)
	M.b(Vector3(W / 2 - 0.10, 1.75, P * 0.05), Vector3(0.03, 1.2, 3.4), M.mat("", Color(0.36, 0.38, 0.4), 1, 0.7))
	for i in 11: var z := P * 0.05 - 1.5 + i * 0.3; var h := 0.18 + 0.05 * (i % 4); M.b(Vector3(W / 2 - 0.13, 1.95 - (i % 3) * 0.12, z), Vector3(0.02, h, 0.035), a); M.b(Vector3(W / 2 - 0.13, 1.95 - (i % 3) * 0.12 - h / 2 - 0.05, z), Vector3(0.03, 0.1, 0.045), [ro, no, M.mat("", Color(0.85, 0.65, 0.1), 1, 0.5)][i % 3])
	_ob(M, Vector3(W / 2 - 0.9, 1.0, P * 0.05), "Fouiller l’établi", {"outillage": 1, "mobile": 1}, g.randi_range(2, 12) * 10); M.pose("tool_cart", Vector3(-W * 0.24 + 2.4, 0, -P * 0.25), 0.4)
	# l'établi habité : étau, caisse à outils, bidons, lampe ; le long des murs : armoires, échelle, extincteur, compteur, diable
	M.pose("boombox", Vector3(W / 2 - 0.4, 0.925, P * 0.05 + 1.35), -PI / 2 + 0.2, 0.8, false); M.pose("metal_tool_chest", Vector3(W / 2 - 0.42, 0.925, P * 0.05 - 1.3), -PI / 2, 0.6, false); M.pose("desk_lamp_arm_01", Vector3(W / 2 - 0.35, 0.925, P * 0.05 - 0.4), -PI / 2, 1.0, false); for i in 2: M.pose("m:plastic_crate_01", Vector3(W / 2 - 0.4, 0.0, P * 0.05 - 0.8 + i * 1.6), i * 0.9, 0.8, false)
	for i in 3: M.pose("drawer_cabinet", Vector3(-W / 2 + 0.42, 0, -P * 0.08 + i * 1.25), PI / 2)
	M.pose("ladder_sectioned_01", Vector3(-W / 2 + 0.3, 0, P * 0.24), PI / 2, 1.25); M.pose("m:korean_fire_extinguisher_01", Vector3(W / 2 - 0.3, 0, P * 0.19), -PI / 2, 1.0, false); M.pose("m:power_box_01", Vector3(-W / 2 + 0.22, 1.4, P * 0.18), PI / 2, 1.2, false); M.pose("hand_truck", Vector3(3.2, 0, -P / 2 + 0.6), 0.3); M.pose("wooden_display_shelves_01", Vector3(4.6, 0, -P / 2 + 0.45), PI / 2, 1.2)
	for i in 3: M.pose("m:plastic_crate_01", Vector3(-W / 2 + 1.3 + i * 0.05, i * 0.26, -P * 0.17), 0.1 * i, 1.0, i == 0)
	for i in 3: M.pneu(Vector3(-W * 0.24 + 2.25, 0.0, P * 0.13 + 1.2), i, i * 0.9)
	M.mur(Vector3(-W * 0.24 + 2.25, 0.25, P * 0.13 + 1.2), Vector3(0.56, 0.5, 0.56))
	for i in 4: for k in 4 + i % 2: M.pneu(Vector3(-W / 2 + 0.6 + (i % 2) * 0.72 + 0.02 * (k % 2), 0, P / 2 - 3.4 + (i / 2) * 0.75), k, k * 0.7 + i)
	for i in 4: M.mur(Vector3(-W / 2 + 0.6 + (i % 2) * 0.72, 0.37, P / 2 - 3.4 + (i / 2) * 0.75), Vector3(0.6, 0.74, 0.6))
	for i in 3: M.pose("barrel_03", Vector3(W / 2 - 0.6, 0, P * 0.24 + i * 0.75), i * 1.1)
	for q in [[-W * 0.24, -P * 0.18, 0.9], [-W * 0.2, P * 0.13, 0.6], [1.2, 1.0, 0.4]]: for i in 4: var an := i * 1.7; M.cyl(Vector3(q[0] + cos(an) * q[2] * 0.3, 0.003 + i * 0.0006, q[1] + sin(an) * q[2] * 0.3), q[2] * (0.75 - i * 0.12), 0.002, M.mat("", Color(0.07, 0.065, 0.06), 1, 0.12))
	M.b(Vector3(1.6, 0.9, -P / 2 + 1.0), Vector3(1.1, 1.8, 0.9), ro, true); M.cyl(Vector3(1.6, 1.95, -P / 2 + 1.0), 0.28, 0.5, a); _bureau(M, Vector3(-W / 2 + 4.2, 0, P / 2 - 0.75), PI, "VOITURES À RENDRE"); M._coffre(Vector3(-W / 2 + 0.5, 0, -P / 2 + 0.7), PI / 2)
	M.texte(Vector3(0, 3.6, -P / 2 + 0.09), 0, "ATELIER DU CANAL · ENTRETIEN TOUTES MARQUES", 0.34, Color(0.95, 0.93, 0.88))
## une vraie voiture du jeu, posée comme un meuble
static func voiture(M: Maison, m: String, p: Vector3, r: float, roues: bool) -> void:
	var Q := Auto.modeles(m); var n := Node3D.new(); n.transform = Transform3D(Basis(Vector3.UP, r), p); M.add_child(n); var c: Color = [Color("8d1a1a"), Color("1f3f6e"), Color("c9ccd0"), Color("22262b"), Color("3f6b4a")][M.g.randi() % 5].srgb_to_linear()
	var ca := MeshInstance3D.new(); ca.mesh = Q.caisse; n.add_child(ca); ca.set_instance_shader_parameter("peinture", Vector4(c.r, c.g, c.b, 1.0 if not m in Auto.LIVREE else 0.0))
	if roues: for i in 4: var q := MeshInstance3D.new(); q.mesh = Q["r%d" % i]; q.position = Q.c[i]; q.scale = Vector3.ONE * Q.get("k", 1.0); n.add_child(q)
static func _grossiste(M: Maison, W: float, P: float) -> void:
	var g := M.g; var a := M.mat("", Color(0.80, 0.82, 0.84), 1, 0.3, 0.6); var pr := M.mat("produits", Color.WHITE, 1.0); var ve := M.mat("", Color(0.16, 0.42, 0.20), 1, 0.6); var ro := M.mat("", Color(0.62, 0.12, 0.08), 1, 0.6); var bo := M.mat("bois", Color(0.85, 0.74, 0.55), 1.0)
	for s in [-1.0, 1.0]: for i in 3:   # rayons inox de cagettes et de conserves
		var c := Vector3(s * W * 0.34, 0, -P * 0.30 + i * P * 0.25); for y in [0.25, 1.0, 1.75, 2.5]: M.b(c + Vector3(0, y, 0), Vector3(0.95, 0.04, 3.9), a)
		for x in [-0.45, 0.45]: for z in [-1.93, 1.93]: M.b(c + Vector3(x, 1.35, z), Vector3(0.05, 2.7, 0.05), a)
		for y in [0.27, 1.02, 1.77]: for k in 6: if g.randf() < 0.9: _caisse(M, c + Vector3(0, y, -1.62 + k * 0.65), [bo, ve, ro, bo][g.randi() % 4], g.randi() % 5)
		M.mur(c + Vector3(0, 1.4, 0), Vector3(1.05, 2.8, 4.0)); _ob(M, c + Vector3(-s * 0.7, 1.1, 0), "Prendre des cartons", [{"produit": 4}, {"bouteille": 5}, {"champagne": 3}, {"cartouche": 4}][g.randi() % 4], 0, 2.6, 5)
	# la chambre froide, avec sa porte à lanières
	var bl := M.mat("", Color(0.92, 0.94, 0.95), 1, 0.35); var z0 := -P / 2 + 3.6; M.cloison(Vector2(-3.4, z0), Vector2(3.4, z0), 0, 3.2, bl, [[3.4, 1.7, 2.4]], 0.2); M.huis(Vector2(-3.4, z0), Vector2(3.4, z0), 3.4, 1.7, 2.4, Color(0.42, 0.46, 0.50), "", true, 0.2); for x in [-3.4, 3.4]: M.cloison(Vector2(x, -P / 2), Vector2(x, z0), 0, 3.2, bl, [], 0.2)
	M.b(Vector3(0, 3.25, -P / 2 + 1.8), Vector3(7.0, 0.12, 3.8), bl); for i in [0, 1, 6, 7]: M.b(Vector3(-0.74 + i * 0.21, 1.25, z0 + 0.02 * (i % 2)), Vector3(0.17, 2.3, 0.01), M.mat("", Color(0.62, 0.74, 0.80), 1, 0.12))
	M.lampe(Vector3(0, 2.8, -P / 2 + 1.8), Color(0.72, 0.88, 1.0), 2.0, 5.5); M.b(Vector3(0, 3.15, -P / 2 + 1.8), Vector3(1.4, 0.06, 0.2), M.lum(Color(0.85, 0.95, 1.0), 2.5)); M.b(Vector3(0, 2.7, -P / 2 + 0.35), Vector3(2.2, 0.6, 0.5), a); M.texte(Vector3(0, 2.75, z0 + 0.12), 0, "CHAMBRE FROIDE", 0.22, Color(0.08, 0.2, 0.4))
	for i in 7: var x := -2.7 + i * 0.9; M.cyl(Vector3(x, 2.35, -P / 2 + 1.5), 0.012, 0.5, a); M.cyl(Vector3(x, 1.55, -P / 2 + 1.5), 0.15, 1.15, M.mat("", Color(0.55, 0.16, 0.13), 1, 0.45), Basis.IDENTITY, 0.10); M.cyl(Vector3(x, 1.3, -P / 2 + 1.5), 0.17, 0.5, M.mat("", Color(0.85, 0.72, 0.62), 1, 0.5), Basis.IDENTITY, 0.155)
	M.b(Vector3(0, 2.6, -P / 2 + 1.5), Vector3(6.2, 0.05, 0.05), a); _ob(M, Vector3(1.2, 1.2, -P / 2 + 2.2), "Vider la chambre froide", {"champagne": 3, "produit": 2}, 0, 3.0, 4)
	for i in 3: _palette(M, Vector3(-0.9 + i * 1.3, 0, 1.0), 0.1 * i); M.pose("wooden_crate_01", Vector3(-0.9 + i * 1.3, 0.15, 1.0), 0.1 * i, 1.1, true)
	M.pose("hand_truck", Vector3(1.2, 0, 4), 2.0); _bureau(M, Vector3(-W / 2 + 1.7, 0, P / 2 - 0.75), PI, "COMMANDES"); M._coffre(Vector3(-W / 2 + 0.5, 0, P / 2 - 2.6), PI / 2)
static func _caisse(M: Maison, p: Vector3, m: Material, k: int) -> void:   # une cagette, et ce qu'il y a dedans
	for x in [-0.38, 0.38]: M.b(p + Vector3(x, 0.14, 0), Vector3(0.02, 0.24, 0.55), m)
	for z in [-0.27, 0.27]: M.b(p + Vector3(0, 0.14, z), Vector3(0.78, 0.24, 0.02), m)
	M.b(p + Vector3(0, 0.03, 0), Vector3(0.76, 0.02, 0.54), m); var c: Color = [Color(0.80, 0.16, 0.08), Color(0.92, 0.55, 0.10), Color(0.45, 0.62, 0.16), Color(0.92, 0.80, 0.20), Color(0.42, 0.14, 0.32)][k]; var f := M.mat("", c, 1, 0.45)
	for i in 12: M.cyl(p + Vector3(-0.29 + (i % 4) * 0.19, 0.20 + 0.03 * (i * 7 % 3), -0.18 + (i / 4) * 0.18), 0.055, 0.13, f, Basis(Vector3.RIGHT, i * 1.3), 0.085)
static func _menuiserie(M: Maison, W: float, P: float) -> void:
	var g := M.g; var bo := M.mat("bois", Color(0.92, 0.78, 0.58), 0.7); var fo := M.mat("bois", Color(0.55, 0.38, 0.26), 0.7); var a := M.mat("", Color(0.42, 0.46, 0.5), 1, 0.4, 0.6); var ve := M.mat("", Color(0.12, 0.30, 0.22), 1, 0.5, 0.3)
	for i in 3: M.b(Vector3(-W * 0.16, 0.86, -P * 0.28 + i * 3.4), Vector3(1.1, 0.1, 2.5), bo, true); for x in [-0.42, 0.42]: for z in [-1.05, 1.05]: M.b(Vector3(-W * 0.16 + x, 0.4, -P * 0.28 + i * 3.4 + z), Vector3(0.12, 0.82, 0.12), fo)
	for i in 2:   # scie à ruban et scie circulaire
		var c := Vector3(W * 0.12, 0, -P * 0.26 + i * 4.6); M.b(c + Vector3(0, 0.45, 0), Vector3(1.0, 0.9, 1.3), ve, true); M.b(c + Vector3(0, 0.93, 0), Vector3(1.6, 0.05, 1.8), a)
		if i: M.cyl(c + Vector3(0, 0.98, 0), 0.24, 0.012, M.mat("", Color(0.8, 0.81, 0.82), 1, 0.2, 1.0), Basis(Vector3.BACK, PI / 2)); M.b(c + Vector3(0.35, 1.02, 0), Vector3(0.06, 0.12, 1.7), a)
		else: M.b(c + Vector3(0.45, 1.6, 0), Vector3(0.2, 1.5, 0.35), ve); M.b(c + Vector3(0.1, 2.3, 0), Vector3(0.95, 0.75, 0.32), ve); M.b(c + Vector3(-0.2, 1.45, 0), Vector3(0.012, 1.0, 0.03), a)
	for s in 2: M.mur(Vector3(W / 2 - 0.9, 1.5, -P * 0.18 + s * P * 0.30), Vector3(1.4, 3, 4.4))
	for s in 2: var c := Vector3(W / 2 - 0.9, 0, -P * 0.18 + s * P * 0.30); for y in 5: M.b(c + Vector3(0, 0.5 + y * 0.6, 0), Vector3(1.3, 0.05, 0.08), a); for k in 7: M.b(c + Vector3(-0.5 + k * 0.17, 0.56 + y * 0.6 + 0.03 * (k % 2), 0), Vector3(0.15, 0.05, g.randf_range(3.4, 4.4)), [bo, fo, M.mat("bois", Color(0.75, 0.56, 0.36), 0.7)][(k + y) % 3])
	for i in 3: M.pose(["modern_wooden_cabinet", "WoodenTable_01", "drawer_cabinet"][i], Vector3(-W / 2 + 1.0, 0, -P * 0.32 + i * 2.6), PI / 2)
	_ob(M, Vector3(-W / 2 + 1.6, 1.0, -P * 0.32), "Ouvrir le meuble presque fini", {"pieces_or": 1} if g.randf() < 0.3 else {"bouteille": 2}, g.randi_range(3, 15) * 10); _ob(M, Vector3(-W * 0.16 + 0.7, 1.0, -P * 0.28), "Prendre l’outillage", {"outillage": 2}, 0, 2.4, 8); _ob(M, Vector3(-W * 0.16 + 0.7, 1.0, -P * 0.28 + 3.4), "Prendre la défonceuse", {"outillage": 2}, 0, 2.4, 8)
	for i in 7: M.b(Vector3(-W / 2 + 0.35 + i * 0.05, 1.15, P * 0.06), Vector3(0.03, 2.2 - 0.06 * (i % 3), 1.5 + 0.12 * (i % 4)), [bo, fo, M.mat("", Color(0.90, 0.88, 0.82), 1, 0.7)][i % 3])
	M.mur(Vector3(-W / 2 + 0.5, 1.0, P * 0.06), Vector3(0.6, 2, 1.8))
	for k in 2: var c := Vector3(W * 0.08 - k * 2.4, 0, P * 0.22 + k * 1.2); _palette(M, c, 0.05); M.mur(c + Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 2.4)); for y in 9: for x in 5: M.b(c + Vector3(-0.46 + x * 0.23, 0.18 + y * 0.075, 0.02 * ((x + y) % 3)), Vector3(0.21, 0.06, 2.3), bo if k else fo)
	for i in 4: M.pose("dining_chair_02", Vector3(-W * 0.16 + (i % 2) * 0.1, 0.92, -P * 0.28 + 6.0 + i * 0.55), i * 0.6, 1, false)
	for i in 60: var x := g.randf_range(-W * 0.3, W * 0.3); var z := g.randf_range(-P * 0.4, P * 0.2); M.cyl(Vector3(x, 0.004, z), g.randf_range(0.05, 0.3), 0.004, M.mat("", Color(0.86, 0.70, 0.46), 1, 1.0))
	M.pose("ladder_sectioned_01", Vector3(-W / 2 + 0.4, 0, P * 0.18), PI / 2); _bureau(M, Vector3(-W / 2 + 1.7, 0, P / 2 - 0.75), PI, "DEVIS"); M._coffre(Vector3(-W / 2 + 0.5, 0, P / 2 - 2.6), PI / 2)
static func _friche(M: Maison, W: float, P: float) -> void:
	var g := M.g; var cen := M.mat("", Color(0.12, 0.11, 0.10), 1, 1.0); var ro := M.mat("metal", Color(0.45, 0.24, 0.14), 0.6, 0.9, 0.2); var gr := M.mat("beton", Color(0.5, 0.49, 0.47), 0.6)
	# un squat : matelas, canapé, feu dans un bidon, bâches
	var f := Vector3(-W * 0.18, 0, -P * 0.12); M.pose("barrel_03", f, 0.4); M.lampe(f + Vector3(0, 1.5, 0), Color(1.0, 0.50, 0.18), 3.2, 8.5); for i in 5: M.cyl(f + Vector3(cos(i * 1.3) * 0.10, 1.02 + 0.04 * i, sin(i * 1.3) * 0.10), 0.10 - 0.012 * i, 0.34, M.lum(Color(1.0, 0.45 + 0.08 * i, 0.10), 3.5), Basis.IDENTITY, 0.01)
	M.pose("sofa_02", f + Vector3(-2.2, 0, 0.3), PI / 2); for i in 2: M.pose("old_tyre", f + Vector3(1.4, 0, 0.7 - i * 1.4), i, 1.3)
	for i in 3: var c := Vector3(-W / 2 + 1.3 + i * 2.3, 0.10, -P / 2 + 1.5); M.mou(c, Vector3(0.95, 0.2, 1.95), M.mat("rideau", [Color(0.55, 0.52, 0.46), Color(0.36, 0.42, 0.5), Color(0.5, 0.36, 0.32)][i], 0.6, 1.0), 0.1 * i, 0.009); M.mou(c + Vector3(0.05, 0.11, 0.35), Vector3(1.04, 0.12, 1.25), M.mat("rideau", [Color(0.25, 0.32, 0.4), Color(0.4, 0.2, 0.18), Color(0.3, 0.34, 0.24)][i], 0.6, 1.0), 0.1 * i + 0.06, 0.022); if i < 2: _ob(M, c + Vector3(0, 0.3, 0.6), "Fouiller sous le matelas", [{"mobile": 1}, {"montre": 1}, {"cartouche": 2}, {}][g.randi() % 4], g.randi_range(1, 14) * 10, 1.8, 3)
	# gravats, ferraille, flaques, bidons
	for i in 70: var a := g.randf() * TAU; var c: Vector3 = [Vector3(W * 0.30, 0, -P * 0.30), Vector3(W * 0.34, 0, P * 0.16), Vector3(-W * 0.36, 0, P * 0.25)][i % 3]; var d := g.randf() * g.randf() * 2.2; var s := g.randf_range(0.08, 0.36); M.b(c + Vector3(cos(a) * d, s * 0.3 + maxf(0, 0.5 - d * 0.4), sin(a) * d), Vector3(s, s * 0.6, s * 0.8), [gr, M.mat("brique", Color(0.7, 0.5, 0.42), 1.0), gr][i % 3], false, a)
	for q in [Vector3(W * 0.30, 0, -P * 0.30), Vector3(W * 0.34, 0, P * 0.16), Vector3(-W * 0.36, 0, P * 0.25)]: M.mur(q + Vector3(0, 0.4, 0), Vector3(1.8, 0.8, 1.8))
	for i in 5: M.b(Vector3(W * 0.12 + i * 0.35, 0.05 + i * 0.03, -P * 0.36), Vector3(0.09, 0.09, 4.0), ro, false, 0.7 + i * 0.12)
	M.pose("covered_car", Vector3(W * 0.10, 0, P * 0.12), 0.5)
	for i in 6: M.cyl(Vector3(g.randf_range(-3, 5), 0.003, g.randf_range(-P * 0.3, P * 0.3)), g.randf_range(0.4, 1.2), 0.003, M.mat("", Color(0.10, 0.11, 0.12), 1, 0.05))
	for i in 5: M.pose("barrel_03", Vector3(W / 2 - 0.7 - (i / 3) * 0.7, 0, -1.0 + (i % 3) * 0.75), i * 1.7)
	# des tags aux murs
	for q in [["VALMÈRE NOUS APPARTIENT", Vector3(0, 2.3, -P / 2 + 0.08), 0.0, 0.62, Color(0.85, 0.20, 0.45)], ["KASH", Vector3(-W / 2 + 0.08, 1.9, 1.5), PI / 2, 0.95, Color(0.20, 0.65, 0.85)], ["KRÖM", Vector3(W / 2 - 0.08, 2.0, -3.5), -PI / 2, 1.2, Color(0.75, 0.82, 0.22)], ["LA MEUTE", Vector3(-W / 2 + 0.08, 2.4, -5.0), PI / 2, 0.8, Color(0.90, 0.55, 0.15)]]: M.texte(q[1], q[2], q[0], q[3], q[4])
	# la cache d'un dealer, derrière une plaque
	var k := Vector3(W / 2 - 0.12, 0.7, P * 0.32); M.b(k, Vector3(0.06, 0.9, 0.9), ro); _ob(M, k + Vector3(-0.4, 0, 0), "Forcer la plaque descellée", {"devises": 1} if g.randf() < 0.5 else {"montre_or": 1}, g.randi_range(20, 90) * 10, 5.0, 14)
