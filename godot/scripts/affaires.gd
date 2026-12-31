class_name Affaires extends RefCounted
## Le tableau des affaires du QG : tout ce que le gang possède, rangé en colonnes, avec de quoi agir sans courir la ville. Que des règles et des chiffres.
## Une colonne : {k, n, coul, gros, sous, L: [[quoi, combien]], mot, mal (le mot est une mauvaise nouvelle), A: [[bouton, page du QG ou geste]]}
const PORT := 0.10             # ce que garde celui qui rapporte les caisses
static func colonnes() -> Array: return [_coups(), _drogue(), _maison("rubis"), _maison("hotel"), _commerces(), _rue()]
static func _coups() -> Dictionary:
	var C: Dictionary = Campagne.C; var m := Campagne.manque(); var n := Campagne.engages().size()
	return {"k": "coups", "n": "Braquages", "coul": Color("d9a653"), "gros": Campagne.gros(Campagne.valeur()), "sous": "de butin à écouler",
		"L": [["Prochain coup", Campagne.LIEUX[C.cible].n], ["Équipe", "Tout seul" if n == 0 else "%d engagé%s" % [n, "s" if n > 1 else ""]], ["Bijoux et montres", "%d pièces" % Campagne.pieces()], ["Casses réussis", str(int(C.casses))]],
		"mot": "Tout est prêt" if m == "" else m, "mal": m != "", "A": [["Préparer le coup", "plan"], ["Écouler le butin", "telephone"]]}
static func _drogue() -> Dictionary:
	var V := Empire.V(); var X := Usine.U("qg"); var mu := Usine.murs_("qg").size(); var lo: int = X.lots.size(); var pr: int = X.lots.keys().filter(func(k): return Usine.pret("qg", k)).size(); var ma: int = X.lots.keys().filter(func(k): return Usine.a_la_main("qg", k)).size(); var se := Usine.secs("qg")
	var mot := "%d plants à couper" % mu if mu else ("%d lot%s à ranger" % [pr, "s" if pr > 1 else ""] if pr else ("%d lot%s t’attend%s" % [ma, "s" if ma > 1 else "", "ent" if ma > 1 else ""] if ma else "%d plants ont soif" % se if se else ("L’atelier ne tourne pas" if X.bacs.is_empty() and lo == 0 else "L’atelier tourne")))
	return {"k": "drogue", "n": "Drogue", "coul": Color("7fc16a"), "gros": "%d doses" % int(Empire.total(V.drogue)), "sous": "sur %d dans la réserve" % int(Empire.RESERVE[V.reserve][1]),
		"L": [["Plants", "%d sur %d" % [X.bacs.size(), Usine.cap("qg", "herbe")]], ["Lots en route", str(lo)], ["Points de vente", "%d tenus" % Empire.tenus()], ["Leurs caisses", Campagne.gros(V.points.values().reduce(func(a, p): return a + p.caisse, 0.0))]],
		"mot": mot, "mal": se > 0 or X.bacs.is_empty() and lo == 0, "A": [["L’atelier", "atelier:qg"], ["Livrer", "tournee:qg"], ["Agrandir", "palier"]] if Palier.niv() < 3 else [["Livrer", "tournee:qg"], ["Tout diriger", "direction"], ["Agrandir", "palier"]]}
static func _maison(k: String) -> Dictionary:
	var X := Nuits.N(k); var r := k == "rubis"; var c := {"k": k, "n": "Strip-club" if r else "Hôtel du casino", "coul": Color("e0405e") if r else Color("a97be0"), "A": []}
	if not X.a_moi: c.merge({"gros": "À vendre", "sous": Campagne.eur(Nuits.prix(k)), "L": [["Nom", Nuits.L[k].n], ["Le voir", "Sur place, " + ("22 h" if r else "20 h")], ["Gérant", Nuits.L[k].gerant]], "mot": "Pas encore à toi", "mal": false}, true); return c
	var g := Nuits.gens(k).size(); var v := Vols.L().size() if r else 0
	c.merge({"gros": Campagne.gros(X.caisse), "sous": "dans la caisse", "L": [["Les " + Nuits.L[k].gens, "%d sur %d" % [g, Nuits.places(k)]], ["Hier", Campagne.gros(X.hier)], ["Réputation", "%d sur 100" % Nuits.reputation(k)], ["Arrivées prévues", str(v)] if r else ["Ta part", "%d %%" % roundi(X.part * 100)]],
		"mot": "Un client pose problème" if X.affaire != null else Nuits.ambiance(k), "mal": X.affaire != null or X.regard >= 55, "A": [["Prendre rendez-vous", "rdv:" + k]]}, true); return c
static func _commerces() -> Dictionary:
	var V := Empire.V(); var n := Empire.a_moi(); var s := 0.0; var h := 0.0; var g := 0.0
	for k in V.commerces: if V.commerces[k].a_moi: s += V.commerces[k].sale; h += Empire.vitesse(k); g += Empire.benefice(k)
	return {"k": "commerces", "n": "Commerces", "coul": Color("5fa8d8"), "gros": Campagne.gros(V.propre), "sous": "d’argent propre", "L": [["À toi", "%d sur %d" % [n, V.commerces.size()]], ["En train d’être blanchi", Campagne.gros(s)], ["Par heure ouverte", Campagne.gros(h)], ["Gagné honnêtement", Campagne.gros(g) + " par jour"]],
		"mot": "Le fisc te regarde de près" if V.fisc >= 60 else ("Aucun commerce pour l’instant" if n == 0 else ("Les caisses sont vides" if s < 1 else "Les comptes sont bons")), "mal": V.fisc >= 60 or n > 0 and s < 1, "A": [["Déposer de l’argent", "blanchir"]] if n else []}
static func _rue() -> Dictionary:
	var V := Empire.V(); var ch := 0.0; var ou := ""; for q in V.chaleur: if V.chaleur[q] > ch: ch = V.chaleur[q]; ou = q
	return {"k": "rue", "n": "La rue", "coul": Color("e08a4a"), "gros": "%d sur %d" % [Territoire.nb(), Territoire.Q.size()], "sous": "quartiers à nous", "L": [["Hommes", str(Domaine.hommes())], ["Gérants rackettés", str(V.rackets.size())], ["Dossier de police", "%d sur 100" % int(V.enquete.x)], ["Voitures", str(V.garage.size())]],
		"mot": "Ça chauffe : " + ou if ch >= 40 else ("L’enquête avance" if V.enquete.x >= 50 else "C’est calme"), "mal": ch >= 40 or V.enquete.x >= 50, "A": [["Voir le dossier", "rue"]]}
## tout ce qui dort dans les caisses, partout en ville
static func dehors() -> float:
	var V := Empire.V(); var x: float = V.points.values().reduce(func(a, p): return a + p.caisse, 0.0); for k in Nuits.L: if Nuits.a_moi(k): x += Nuits.N(k).caisse
	return x
## un homme fait le tour des caisses et rapporte tout au coffre, moins sa part
static func rentrer() -> float:
	var x := dehors(); if x < 100.0: return 0.0
	var place := maxf(0.0, Campagne.coffre() - Campagne.C.argent); if place < 1.0: return -1.0
	var V := Empire.V(); var pris := 0.0
	var net := 1.0 - PORT
	for p in V.points.values(): var t := minf(p.caisse, (place - pris) / net); p.caisse -= t; pris += t * net; if t > 0: p.passe = Empire.temps()
	for k in Nuits.L: if Nuits.a_moi(k): var t := minf(Nuits.N(k).caisse, (place - pris) / net); Nuits.N(k).caisse -= t; pris += t * net
	Empire.sale(pris); Campagne.garder(); return pris
static var _ph := {}   # gardées : dessinée puis oubliée, une photo sort toute blanche
static func photo(k: String) -> Texture2D:
	if not _ph.has(k): var f := "res://assets/ui/aff/%s.webp" % k; _ph[k] = load(f) if ResourceLoader.exists(f) else null
	return _ph[k]
static func signe() -> int: return str(colonnes().map(func(c): return [c.gros, c.L, c.mot])).hash()
