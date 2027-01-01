class_name Missions extends RefCounted
## Les missions de l'histoire, « L'héritage » : reprendre la ville aux quatre qui se la sont partagée. Scénario : data/scenes.json (tools/art/scenes.py), toute l'histoire : docs/HISTOIRE.md. Déroulé : aventure.gd ; scènes : cinema.gd.
## État commun au gang : V.histoire.mis {id: 1}, V.histoire.dit {id: réponse}, V.histoire.fin. Une mission commence quand on arrive au rendez-vous ; on peut les revoir depuis le téléphone.
const ACTES := {1: ["Le retour", "Ton père tenait la ville. Il est mort, et quatre personnes se la sont partagée. Tu sors de prison avec 300 €."], 2: ["Les quais", "Le Borgne. L’usine, les livraisons, le port : tout ce qu’il t’a pris est là."]}
static func L() -> Array: return Cinema.J().missions
static func de(id: String) -> Dictionary:
	for m in L(): if m.id == id: return m
	return {}
static func H() -> Dictionary: return Histoire.H()
static func faite(id: String) -> bool: return H().get("mis", {}).has(id)
static func choix(id: String) -> String: return H().get("dit", {}).get(id, "")
static func ouverte(id: String) -> bool:
	var l := L(); for i in l.size(): if l[i].id == id: return faite(id) or (i == 0 or faite(l[i - 1].id)) and manque(l[i]) == ""
	return false
static func suivante() -> Dictionary:
	for m in L(): if not faite(m.id): return m
	return {}
static func nb() -> int: return L().filter(func(m): return faite(m.id)).size()
## l'acte où l'on en est ; un de plus que le dernier écrit quand tout est joué
static func acte() -> int: var s := suivante(); return int(s.acte) if s else int(L()[-1].acte) + 1
static func en_acte() -> bool: return not suivante().is_empty()
## ce qu'il faut avoir fait avant : la première étape du guide qui manque, ou rien
static func manque(m: Dictionary) -> String:
	for e in m.get("faut", []): if not Conseils.faite(e): return e
	return ""
static func depart(m: Dictionary) -> String: return m.pas[0][1] if m and m.pas[0][0] == "aller" else ""      # où l'on te donne rendez-vous
static func prix(q: Array) -> float: return float(q[3])
static func decider(id: String, c: String) -> bool:   # faux : pas assez d'argent
	for q in de(id).choix: if q[2] == c:
		if prix(q) > 0.0 and not Empire.payer(prix(q), false, "sale"): return false
		if faite(id): return true   # en la refaisant, on ne change pas le passé
		if prix(q) < 0.0: Empire.sale(-prix(q))
	if not H().has("dit"): H().dit = {}
	H().dit[id] = c
	match id + c:
		"a3a": Histoire.retenir("tarek", 15.0, "Il a vendu à côté de moi, comme le Vieux")
		"a3b": Histoire.retenir("tarek", 20.0, "Il m’a débarrassé des Loups sans rien demander")
		"a5a": Histoire.retenir("borgne", 20.0, "Il m’a dit merci. Son père, jamais"); Bandes.hair("loups", -15.0)
		"a5b": Histoire.retenir("borgne", -35.0, "Il m’a donné un ordre, devant les siens"); Bandes.hair("loups", 20.0)
	return true
static func finir(id: String) -> float:   # ce qu'elle rapporte, la première fois
	if faite(id): return 0.0
	if not H().has("mis"): H().mis = {}
	H().mis[id] = 1; var x := float(de(id).gain); if x > 0.0: Empire.sale(x)
	match id:
		"a2": Histoire.retenir("falco", 30.0, "Il est venu me chercher au lavage")
		"a4": Histoire.retenir("pixel", 20.0, "On a rallumé le vieux garage")
	Progression.gang(60.0); Campagne.garder(); return x
static func fins() -> Array: return Cinema.J().fins.filter(func(f): return f[3] == "" or Cinema.vrai(f[3]))
static func conclure(k: String) -> void: H().fin = k; H().fini = true; Campagne.garder()
