class_name Vols extends RefCounted
## Les vols attendus : des artistes majeurs, sous contrat avec Le Rubis, qui arrivent d'ailleurs et que quelqu'un va chercher en voiture.
## Chacun choisit de venir, garde ses papiers et son billet de retour, et peut dire non jusqu'au bout. Que des règles : l'état est commun au gang (nuits.rubis.vols).
const VILLES := ["Lisbonne", "Berlin", "Montréal", "Milan", "Prague", "Barcelone", "Bruxelles", "Londres", "Dakar", "Rio", "Stockholm", "Athènes"]
const CIES := ["ORIZA", "LUMIA", "NORDSUD"]
const STARS := [   # une tête d'affiche pour un soir : [nom, ce que c'est, cachet, la recette, modèle]
	["Nova", "DJ de Berlin", 3500, 1.5, "Female_Adult_11"], ["Maître Oscar", "magicien", 2200, 1.3, "Business_Male_02"], ["Lady Quartz", "reine du cabaret", 6500, 1.8, "Female_Adult_08"], ["Tito Vega", "chanteur de salsa", 4200, 1.6, "Male_Adult_13"]]
const ATTENTE := 5.0                      # heures avant de prendre un taxi
static func L() -> Array: return Nuits.N("rubis").vols
static func _vol(q: Dictionary, h: float) -> Dictionary:
	var g := RandomNumberGenerator.new(); g.seed = hash(str(q.id)); var c: String = CIES[g.randi() % 3]
	return {"id": q.id, "q": q, "h": Empire.temps() + h, "de": VILLES[g.randi() % VILLES.size()], "vol": "%s %d" % [c.left(2), g.randi_range(110, 980)], "cie": c, "etat": "vol", "qui": -1, "dit": false}
static func reserver(q: Dictionary) -> Dictionary: var v := _vol(q, 1.4 + 0.5 * (hash(str(q.id)) % 3)); L().append(v); Campagne.garder(); return v
static func heure_txt(t: float) -> String: var h := fposmod(t, 24.0); return "%d h %02d" % [int(h), int(fposmod(h, 1.0) * 60.0)]
static func de(id: String) -> Dictionary:
	for v in L(): if v.id == id: return v
	return {}
## toujours par son nom de dossier : à plusieurs, la liste est recopiée d’un ami à l’autre
static func oter(id: String) -> void: Nuits.N("rubis").vols = L().filter(func(v): return v.id != id)
static func etat(id: String, e: String) -> void:
	var v := de(id); if v: v.etat = e; Campagne.garder()
static func pose(v: Dictionary) -> bool: return Empire.temps() >= v.h
static func attendent() -> Array: return L().filter(func(v): return v.etat != "route" and pose(v))
static func star(v: Dictionary) -> bool: return v.q.has("star")
static func nom(v: Dictionary) -> String: return v.q.n
static func vedette() -> Dictionary:   # celle qui est à l'affiche ce soir
	var s = Nuits.N("rubis").get("star"); return s if s is Dictionary and s and s.fin > Empire.temps() else {}
static func inviter(i: int) -> bool:
	var S: Array = STARS[i]; if not Nuits.a_moi("rubis") or vedette() or L().any(star) or not Empire.payer(float(S[2]), true, ""): return false
	reserver({"id": "star%d_%d" % [int(Empire.V().jour), i], "n": S[0], "star": i, "mod": S[4], "tal": 3, "age": 30}); return true
static func pres_du_club(v: Dictionary, sat: float) -> void:   # arrivé au club, content ou non du trajet (0 à 100)
	oter(v.id)
	if star(v): Nuits.N("rubis").star = {"i": v.q.star, "n": v.q.n, "x": 1.0 + (STARS[int(v.q.star)][3] - 1.0) * (0.55 + sat / 220.0), "fin": Empire.temps() + 14.0}; Empire.dire("Le Rubis", "%s est à l’affiche ce soir. La salle va être pleine." % v.q.n)
	else: var q: Dictionary = v.q.duplicate(); q.moral = clampf(50.0 + sat * 0.42, 0.0, 100.0); q.jour = int(Empire.V().jour); Nuits.gens("rubis")[q.id] = q; Empire.dire("Le Rubis", "%s a posé ses valises. Première ce soir." % q.n)
	Campagne.garder()
static func repartir(v: Dictionary, mot: String) -> void:
	oter(v.id); if not star(v): Nuits.N("rubis").refus.append(v.id)
	Empire.dire("Aéroport", "%s a repris l’avion. %s" % [v.q.n, mot], "bad"); Campagne.garder()
static func heure() -> void:   # chaque heure, chez l'hôte
	if not Nuits.a_moi("rubis"): return
	for v in L().duplicate():
		if v.etat == "route" and Empire.temps() - float(v.get("pris", v.h)) > 8.0: v.etat = "vol"
		if v.etat == "route" or not pose(v): continue
		if not v.dit: v.dit = true; Empire.dire("Aéroport", "%s vient de se poser, vol %s. On t’attend dans le hall du Terminal 2." % [v.q.n, v.vol])
		elif Empire.temps() - v.h > ATTENTE: Empire.dire("Le Rubis", "%s a pris un taxi. « Personne n’est venu. »" % v.q.n, "bad"); pres_du_club(v, 8.0)
