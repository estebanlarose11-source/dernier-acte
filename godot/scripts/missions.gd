class_name Missions extends RefCounted
## Les missions du mode histoire : qui a donné l'équipe à la police, il y a huit ans ? Scénario : data/scenes.json (tools/art/scenes.py). Déroulé : aventure.gd ; scènes : cinema.gd.
## État commun au gang : V.histoire.mis {id: 1}, V.histoire.dit {id: réponse}, V.histoire.fin. On les lance quand on veut, on peut les refaire.
static func L() -> Array: return Cinema.J().missions
static func de(id: String) -> Dictionary:
	for m in L(): if m.id == id: return m
	return {}
static func H() -> Dictionary: return Histoire.H()
static func faite(id: String) -> bool: return H().get("mis", {}).has(id)
static func choix(id: String) -> String: return H().get("dit", {}).get(id, "")
static func ouverte(id: String) -> bool:
	var l := L(); for i in l.size(): if l[i].id == id: return i == 0 or faite(l[i - 1].id)
	return false
static func suivante() -> Dictionary:
	for m in L(): if not faite(m.id): return m
	return {}
static func nb() -> int: return L().filter(func(m): return faite(m.id)).size()
static func prix(q: Array) -> float: return float(q[3])
static func decider(id: String, c: String) -> bool:   # faux : pas assez d'argent
	for q in de(id).choix: if q[2] == c:
		if prix(q) > 0.0 and not Empire.payer(prix(q), false, "sale"): return false
		if faite(id): return true   # en la refaisant, on ne change pas le passé
		if prix(q) < 0.0: Empire.sale(-prix(q))
	if not H().has("dit"): H().dit = {}
	H().dit[id] = c
	match id + c:
		"m2a": Bandes.hair("loups", -30.0); Histoire.retenir("falco", 25.0, "Il a payé ma dette sans discuter")
		"m2b": Bandes.hair("loups", 25.0); Histoire.retenir("falco", 10.0, "Il est venu me chercher, seul contre trois")
		"m4a": Histoire.retenir("fennec", 30.0, "Il ne m’a pas jugé")
		"m4b": Histoire.retenir("fennec", -15.0, "Il m’a regardé comme les autres")
		"m5a": Histoire.retenir("sorel", 25.0, "De l’élégance, enfin"); Bandes.hair("cercle", -25.0)
		"m5b": Histoire.retenir("sorel", -25.0, "Il a gardé mon carnet"); Empire.dossier(-15.0)
		"m6a": Histoire.retenir("lina", 25.0, "Il m’a promis une preuve")
		"m6b": Histoire.retenir("lina", 5.0, "Il m’a payé un billet de train"); Empire.dossier(-8.0)
		"m8a": Histoire.retenir("falco", 50.0, "Il m’a pardonné quatre minutes et huit ans")
		"m8b": Histoire.retenir("falco", -30.0, "Il m’a laissé partir")
		"m8c": Histoire.retenir("falco", -60.0, "Il m’a donné à Keller"); Empire.dossier(-30.0)
		"m9a": Histoire.retenir("keller", 35.0, "Il m’a donné la page. Pour rien"); Histoire.retenir("vasseur", -60.0, "Il m’a donné à Keller"); Empire.dossier(-40.0)
		"m9b": Histoire.retenir("keller", -20.0, "Il m’a vendu la vérité au kilo"); Empire.dossier(-15.0)
		"m9c": Histoire.retenir("vasseur", 10.0, "Il a la page, et il ne s’en est pas servi"); Empire.dossier(10.0, "Il cache une pièce du dossier")
	return true
static func finir(id: String) -> float:   # ce qu'elle rapporte, la première fois
	if faite(id): return 0.0
	if not H().has("mis"): H().mis = {}
	H().mis[id] = 1; var x := float(de(id).gain); if x > 0.0: Empire.sale(x)
	Progression.gang(60.0); Campagne.garder(); return x
static func fins() -> Array: return Cinema.J().fins.filter(func(f): return f[3] == "" or Cinema.vrai(f[3]))
static func conclure(k: String) -> void:
	Antenne.fait("f_" + k); H().fin = k; H().fini = true; if not H().choix.has("4"): H().choix["4"] = "b" if k == "ville" else "a"
	match k:
		"verite": Empire.V().enquete = {"x": 0.0, "notes": []}; Histoire.retenir("keller", 40.0, "On a fait tomber Vasseur, chacun de son côté")
		"ville": Histoire.retenir("vasseur", 0.0, "Il me tient, et il le sait")
		"livrer": Empire.V().enquete = {"x": 0.0, "notes": []}; Histoire.retenir("fennec", -100.0, "Il nous a donnés")
	Campagne.garder()
