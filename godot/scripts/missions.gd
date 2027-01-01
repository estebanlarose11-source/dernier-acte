class_name Missions extends RefCounted
## Les missions de l'histoire, « L'héritage » : reprendre la ville aux quatre qui se la sont partagée. Scénario : data/scenes.json (tools/art/scenes.py), toute l'histoire : docs/HISTOIRE.md. Déroulé : aventure.gd ; scènes : cinema.gd.
## État commun au gang : V.histoire.mis {id: 1}, V.histoire.dit {id: réponse}, V.histoire.fin. Une mission commence quand on arrive au rendez-vous ; on peut les revoir depuis le téléphone.
const ACTES := {1: ["Le retour", "Ton père tenait la ville. Il est mort, et quatre personnes se la sont partagée. Tu sors de prison avec 300 €."], 2: ["Les quais", "Le Borgne tient le port et l’entrepôt des Loups. Il n’a pas coupé les freins, mais il sait quelque chose."],
	3: ["Les cités", "Sacha a téléphoné une heure avant l’accident. Chez lui, on rend d’abord service, on parle ensuite."], 4: ["Les nuits", "Madame Sorel savait, à minuit et demi. Le casino, les boîtes, et un cigare qui revient toujours."], 5: ["La ville", "Il reste Vasseur, le commissaire. Et un coffre à la Banque Centrale, celui de ton père."]}
## la fin d'un acte : qui est avec toi, puis celui dont c'était l'acte, et ce qu'il est devenu
static func avec(n: int) -> Array: return ["pixel", "falco", "tarek"] + (["borgne"] if n >= 2 and Cinema.vrai("borgne_la") else []) + (["sacha"] if n >= 3 and Cinema.vrai("sacha_la") else []) + (["sorel"] if n >= 4 and Cinema.vrai("sorel_la") else []) + (["fennec", "lina"] if n >= 5 else [])
static func bilan(n: int) -> Array:
	match n:
		1: return ["borgne", "Il t’attendra debout." if Cinema.vrai("merci") else "Il veut ta peau."]
		2: return ["borgne", "Il garde tes quais, sur sa chaise." if Cinema.vrai("borgne_la") else "Il a pris le train. Il a une sœur, à la mer."]
		3: return ["sacha", "Il garde ses cités, et ta parole." if Cinema.vrai("sacha_la") else "Il t’a rendu les rues. Il n’a pas oublié."]
		4: return ["sorel", "Elle dira tout à un juge." if Cinema.vrai("sorel_la") else "Il restait un billet de bateau."]
	return ["vasseur", "Il a demandé un avocat, et un cendrier."]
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
static func debut() -> bool: return acte() == 1      # le premier acte : le reste de la ville attend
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
		"b3a": Histoire.retenir("borgne", 20.0, "La cassette était encore fermée")
		"b3b": Histoire.retenir("borgne", -5.0, "On a écouté ma cassette avant moi")
		"b4a": Histoire.retenir("borgne", 40.0, "J’ai une chaise, sur mes quais"); Histoire.garde_borgne()
		"b4b": Histoire.retenir("borgne", 10.0, "Il m’a payé le train, et je suis parti")
		"c2a": Histoire.retenir("sacha", 30.0, "Le cahier a brûlé devant tout le monde"); for q in ["Cité des Peupliers", "Les Acacias", "Rive sud"]: Territoire.gagner(q, 15.0)
		"c2b": Histoire.retenir("sacha", -20.0, "Il a gardé le cahier")
		"c4a": H().choix["0"] = "a"; Histoire.retenir("sacha", 40.0, "Il savait tout, et il m’a tendu la main"); Bandes.etat("freres").haine = 0.0
		"c4b": H().choix["0"] = "b"; Histoire.retenir("sacha", -40.0, "Il a repris les rues de son père"); Bandes.hair("freres", 30.0); for q in ["Rive sud", "Les Jardins"]: Territoire.gagner(q, 25.0)
		"d4a": H().choix["2"] = "a"; Histoire.retenir("sorel", 40.0, "Je dirai tout. Je le lui dois"); Bandes.etat("cercle").haine = 0.0
		"d4b": H().choix["2"] = "b"; Histoire.retenir("sorel", -35.0, "Il a pris mes nuits"); Bandes.hair("cercle", 35.0); for q in ["Les Hauts", "Centre d’affaires"]: Territoire.gagner(q, 25.0)
		"e3a": H().choix["3"] = "a"; Histoire.retenir("keller", 30.0, "On m’a promis des papiers")
		"e3b": Histoire.retenir("keller", -5.0, "Je n’ai rien demandé. J’ai noté")
	return true
static func finir(id: String) -> float:   # ce qu'elle rapporte, la première fois
	if faite(id): return 0.0
	if not H().has("mis"): H().mis = {}
	H().mis[id] = 1; var x := float(de(id).gain); if x > 0.0: Empire.sale(x)
	match id:
		"a2": Histoire.retenir("falco", 30.0, "Il est venu me chercher au lavage")
		"a4": Histoire.retenir("pixel", 20.0, "On a rallumé le vieux garage")
		"b1": Territoire.gagner("Zone industrielle", 15.0)
		"b2": Histoire.retenir("tarek", 10.0, "J’ai trouvé l’entrepôt tout seul. À vélo")
		"b4": Bandes.etat("loups").haine = 0.0; Bandes.etat("loups").treve = 99999; Territoire.gagner("Zone industrielle", 35.0)
		"c1": Histoire.retenir("tarek", 40.0, "Il a sauvé ma mère"); Histoire.retenir("sacha", 15.0, "Il a porté une dame dans l’escalier")
		"c3": Histoire.retenir("keller", 10.0, "Il a fait sortir un innocent"); Empire.dossier(-20.0)
		"c4": for q in ["Cité des Peupliers", "Rive sud"]: Territoire.gagner(q, 25.0)
		"d1": Histoire.retenir("sorel", 10.0, "Il a les mains d’Aldo")
		"d2": Histoire.retenir("sorel", 20.0, "Il m’a rendu mes carnets"); Territoire.gagner("Quartier de la nuit", 25.0)
		"d4": Histoire.retenir("pixel", 30.0, "J’ai tout dit, et on m’a gardée"); Territoire.gagner("Quartier de la nuit", 25.0)
		"e1": Histoire.retenir("fennec", 30.0, "J’ai deux fenêtres")
		"e2": Histoire.retenir("lina", 30.0, "Il m’a trouvé le rapport"); Histoire.retenir("falco", 30.0, "Les freins étaient neufs. Il me l’a prouvé")
		"e5": Histoire.retenir("vasseur", -100.0, "Il m’a fait parler devant tout le monde")
	Progression.gang(60.0 + 30.0 * (int(de(id).acte) - 1)); Campagne.garder(); return x
static func fins() -> Array: return Cinema.J().fins.filter(func(f): return f[3] == "" or Cinema.vrai(f[3]))
static func fin() -> Array: var L: Array = Cinema.J().fins.filter(func(f): return f[0] == H().get("fin", "")); return L[0] if L else Cinema.J().fins[0]
static func conclure(k: String) -> void:
	var deja: bool = H().get("fin", "") != ""; H().fin = k; H().fini = true; if deja: Campagne.garder(); return      # revoir la fin ne paie pas deux fois
	match k:
		"fauteuil": H().choix["4"] = "b"
		"arreter": Empire.V().enquete = {"x": 0.0, "notes": []}; H().choix["3"] = "a"; Histoire.retenir("keller", 30.0, "Il a beaucoup plu, ce matin-là")
		"table": for g in Bandes.GANGS: Bandes.etat(g).haine = 0.0; Bandes.etat(g).treve = 99999
	Campagne.garder()
