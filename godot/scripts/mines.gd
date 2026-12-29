class_name Mines extends RefCounted
## La mine des gens de la rue : un numéro (0 à 1023) donne toujours la même personne — modèle, peau, cheveux, habits, taille. Seul ce numéro part chez les amis.
## Les habits ne sont pris que sur des modèles déjà dans la rue : aucune image en plus à charger.
const NB := 1024
const PRETS := 96       # les gens de cette ville : tous cousus pendant le chargement (Avance), pour qu'aucun n'arrête l'image en apparaissant
const AGENTS := 24
const SOBRES := [1, 2, 3, 9, 11, 14, 15, 1, 11, 2, 0, 0, 0]       # noir, gris, blanc, kaki, marine, beige, marron ; 0 : la couleur d'origine
const VIFS := [4, 5, 6, 7, 8, 10, 12, 13]
const METIERS := ["Construction", "Delivery", "Medical"]     # ceux-là gardent leurs habits
const HOMMES := ["Male_Adult_13", "Male_Adult_05", "Male_Adult_08", "Male_Adult_01", "Male_Adult_02", "Male_Adult_10", "Male_Adult_14", "Business_Male_05"]
const FEMMES := ["Female_Adult_04", "Female_Adult_09", "Female_Adult_01", "Female_Adult_08", "Female_Adult_15"]
static var _p := {}

static func _tissu(g: RandomNumberGenerator) -> int: return SOBRES[g.randi() % SOBRES.size()] if g.randf() < 0.78 else VIFS[g.randi() % VIFS.size()]
static func _cheveux(g: RandomNumberGenerator) -> int:
	var x := g.randf(); return 0 if x < 0.34 else [1, 1, 2, 2, 3, 3, 4, 5, 6][g.randi() % 9] if x < 0.86 else 7 if x < 0.97 else 8 + g.randi() % 4
## les pièces du catalogue que la rue peut porter, une fois pour toutes
static func pieces(i: int, femme: bool) -> Array:
	var c := "%d%s" % [i, femme]; if _p.has(c): return _p[c]
	var L := []
	for k in Habits.TABLES[i]: var m := Habits.modele(i, k, femme); if m != "" and m.trim_prefix("f:") in Vie.GENS and Habits.rayon(i, k) != "service" and not Habits.opt(i, k, "robe"): L.append(k)
	_p[c] = L; return L
static func passant(n: int) -> Array:   # [modèle, code]
	var g := RandomNumberGenerator.new(); g.seed = n * 7919 + 31; var m: String = Vie.GENS[g.randi() % Vie.GENS.size()]; var fe := "Female" in m; var q := Habits.VIDE.duplicate(true)
	var a := [_tissu(g), _tissu(g), 0 if g.randf() < 0.5 else 1 + g.randi() % 7, _cheveux(g), g.randi_range(1, 9), g.randi_range(2, 10)]
	if METIERS.any(func(x): return m.begins_with(x)): a[0] = 0; a[1] = 0; return [m, Allure.ecrire(a)]
	if m.begins_with("Business"): a[0] = 0 if a[0] in VIFS else a[0]
	elif g.randf() < (0.55 if not m.begins_with("Sports") else 0.85):
		for i in 3: var P := pieces(i, fe); P = P.filter(func(k): return k != "foot"); if P.size() and (g.randf() < [0.9, 0.75, 0.6][i] or m.begins_with("Sports")): q[i] = [P[g.randi() % P.size()], a[i] if i < 2 else 0, 0]
		if q[0][0] and Habits.opt(0, q[0][0], "m") and g.randf() < 0.35: q[0][2] = 1 + g.randi() % 6
	if g.randf() < 0.16: q[3] = [["casquette", "bonnet", "bob", "casquette", "beret", "envers"][g.randi() % 6], [1, 2, 11, 5, 9, 14][g.randi() % 6], 0]
	if g.randf() < 0.14: q[4] = [["vue", "soleil", "rondes", "vue"][g.randi() % 4], 0, 0]
	return [m, Allure.ecrire(a) + Habits.ecrire(q)]
## un agent en tenue : polo et gilet marine, casquette ; la tête, la peau et la carrure changent
static func agent(n: int) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = n * 104729 + 7; var fe := n % 3 == 1; var m: String = (FEMMES if fe else HOMMES)[g.randi() % (FEMMES if fe else HOMMES).size()]
	var a := [0, 0, 0 if g.randf() < 0.5 else 1 + g.randi() % 7, [0, 1, 2, 3, 4, 7][g.randi() % 6], g.randi_range(4, 9), g.randi_range(4, 9)]
	return [m, Allure.ecrire(a) + Habits.ecrire([["police", 11, 0], ["police", 1, 0], ["police", 1, 0], ["casquette", 11, 0] if g.randf() < 0.6 else ["", 0, 0], ["soleil", 0, 0] if g.randf() < 0.15 else ["", 0, 0], 11])]
static func perso(n: int, flic := false) -> Perso:
	var h := agent(n) if flic else passant(n); var p := Perso.new(h[0]); p.set_meta("mod", h[0]); p.set_meta("mine", n); p.femme = "Female" in h[0]; p.set_meta("flic", flic); p.variante = n % 3; p.equiper(null); return p
## à appeler une fois la personne dans la scène
static func habiller(p: Perso) -> void:
	var n: int = p.get_meta("mine"); var h := agent(n) if p.get_meta("flic", false) else passant(n); Tenues.teindre(p, h[0], h[1])
