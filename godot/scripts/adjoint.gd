class_name Adjoint extends RefCounted
## Le bras droit : un employé du gang qu'on nomme (service « adjoint » de Delegue). Il surveille, prévient, demande ton accord, règle ce qu'on lui laisse régler, et part à ta place quand on est attaqué (alertes.gd).
## Tout ce qu'il dit vient d'un vrai chiffre de la partie. État commun au gang : V.adj = {sms: [[heure, texte, genre, demande ou null]], lu: heure du dernier message lu, vus: {sujet: heure}, soucis: vrai s'il règle les petits soucis seul, mis: mission en cours}.
## Seul l'hôte le fait parler ; accepter ou refuser marche chez tout le monde.
const ASSEZ := 3             # affaires qu'il faut tenir pour avoir besoin d'un adjoint
const OUBLI := {"plein": 72.0, "monde": 48.0, "depart": 40.0, "rival": 60.0, "achat": 96.0, "cours": 48.0, "coffre": 30.0, "fisc": 72.0, "place": 48.0, "chef": 72.0}      # heures avant de reparler du même sujet
const MISSIONS := {   # ce qu'il propose de faire soi-même : [phrase, compteur, combien, à faire, condition]
	"aider": ["Passe donner un coup de main dans une de nos entreprises. Quand le patron sert les clients, ça se sait.", "aide", 1, "Sers les clients d’une entreprise", "soc"],
	"livrer": ["Les grossistes veulent voir ta tête de temps en temps. Fais une livraison toi-même.", "livraison", 1, "Termine une livraison", "stock"],
	"caisses": ["Fais le tour des coins. Les gars bossent mieux quand c’est toi qui ramasses.", "recette", 2, "Ramasse deux caisses de coins", "coins"],
	"auto": ["Mirko manque de voitures. Trouve-lui quelque chose.", "voiture_vendue", 1, "Revends une voiture volée", ""],
	"maison": ["Il faut entretenir la main. Une petite maison, vite fait.", "maison", 1, "Cambriole une maison", ""]}
static func V() -> Dictionary: return Empire.V()
static func neuf() -> Dictionary: return {"sms": [], "lu": 0.0, "vus": {}, "soucis": true, "mis": null, "refus": 0}
static func A() -> Dictionary: return V().adj
static func qui() -> String: var L := Salaries.de("adjoint"); return L[0] if L else ""
static func la() -> bool: return qui() != ""
static func fiche() -> Dictionary: return Salaries.L()[qui()] if la() else {}
static func nom() -> String: return str(fiche().get("n", "Ton adjoint"))
static func talent() -> float: return clampf(Salaries.eff(qui()), 0.2, 1.3) if la() else 0.0
## tout ce qu'on tient : ce qu'il y a à surveiller, et ce que les autres peuvent vouloir
static func affaires() -> int: return Societes.a_moi().size() + Empire.tenus() + Usine.SITES.filter(func(w): return w != "qg" and w != "labo" and Usine.a_moi(w)).size() + Nuits.L.keys().filter(func(k): return Nuits.a_moi(k)).size()
static func assez() -> bool: return Empire.abri() and affaires() >= ASSEZ

# ───── parler
static func dire(t: String, g := "", dem = null, sonne := false) -> void:
	A().sms.push_front([Empire.temps(), t, g, dem]); if A().sms.size() > 24: A().sms.resize(24)
	if sonne: A().appel = Empire.temps()
	Empire.dire(nom(), "« %s »" % t, "bad" if g == "bad" else "or")
static func neufs() -> int: return A().sms.filter(func(q): return float(q[0]) > float(A().lu)).size()
static func lire() -> void: if A().sms: A().lu = Empire.temps()
static func quand(h: float) -> String: var d := Empire.temps() - h; return "à l’instant" if d < 1.0 else ("il y a %d h" % int(d) if d < 24.0 else "il y a %d jour%s" % [int(d / 24.0), "s" if d >= 48.0 else ""])
static func _peut(s: String, x := "") -> bool:      # pas deux fois le même sujet trop vite
	var k := s + ":" + x; if Empire.temps() - float(A().vus.get(k, -1e9)) < float(OUBLI.get(s, 48.0)): return false
	A().vus[k] = Empire.temps(); return true

# ───── heure par heure (l'hôte)
static func heure() -> void:
	if not la(): return
	if not assez() and Alertes.E().is_empty() and A().sms.size() > 6: return      # plus rien à surveiller
	_mission(); if A().soucis: _soucis()
	var h := int(V().heure); if h == 21: _bilan()
	elif h == 9 or h == 13 or h == 17: _regarde()
static func _soucis() -> void:      # les petits soucis des entreprises sans responsable, payés par l'entreprise
	for k in Societes.a_moi():
		var c := Societes.C(k); if c.pb == "" or not Societes.PB.has(c.pb) or Societes.auto(k) >= 4 or randf() > 0.25 * talent(): continue
		var n: String = Societes.PB[c.pb][0]; var r := Societes.regler(k, 0, true); if r and c.pb == "": dire("%s, à %s : c’est réglé. %s" % [n, Empire.COMMERCES[k].n, r])
		return
## le soir, le vrai compte de la journée
static func _bilan() -> void:
	var b := Societes.bilan(); var L := []; if b.n: L.append("%d entreprise%s, %s de recette et %s dans les caisses" % [b.n, "s" if b.n > 1 else "", Campagne.gros(b.ca), Campagne.gros(b.caisse)])
	var d := 0.0; for k in Empire.POINTS: d += V().points[k].caisse
	if Empire.tenus(): L.append("%d coin%s, %s à ramasser" % [Empire.tenus(), "s" if Empire.tenus() > 1 else "", Campagne.gros(d)])
	for k in Nuits.L: if Nuits.a_moi(k): L.append("%s : %s cette nuit" % [Nuits.L[k].n, Campagne.gros(Nuits.N(k).nuit)])
	var hier: Array = Tableau.jours(); var x := Tableau.fortune() - float(hier[-1].f) if hier else 0.0
	if L: dire(("Grosse journée. On vaut %s de plus que ce matin. " % Campagne.gros(x) if x > 1000 else ("Journée difficile : %s de moins que ce matin. " % Campagne.gros(-x) if x < -1000 else "Journée calme. ")) + ". ".join(L) + ".")
## ce qui mérite que tu le saches : une chose à la fois, la plus pressée d'abord
static func _regarde() -> void:
	for g in Bandes.GANGS:
		if Bandes.etat(g).haine >= Bandes.CHERCHE and not Bandes.treve(g) and _peut("rival", g): dire("« %s » s’intéressent de près à nos affaires. On peut payer la paix (%s), ou se préparer." % [Bandes.GANGS[g].n, Campagne.eur(Bandes.prix_treve(g))], "bad", {"q": "paix", "k": g}); return
	for id in Salaries.L():
		var q: Dictionary = Salaries.L()[id]; if q.loy < 28.0 and q.ou and id != qui() and _peut("depart", id): dire("%s pense à partir. Une augmentation, et on garde quelqu’un qui connaît la maison." % q.n, "bad", {"q": "augmente", "k": id}); return
	if Campagne.C.argent > Campagne.coffre() * 0.92 and _peut("coffre"): dire("Le coffre du QG déborde. Tout ce qu’on y ajoute se perd à moitié : confie des billets aux entreprises ou agrandis-le.", "bad"); return
	if V().fisc > 60 and _peut("fisc"): dire("Le fisc prépare quelque chose (%d sur 100). Il faut des recettes déclarées, ou un mot à Maître Ferrand." % int(V().fisc), "bad"); return
	for k in Societes.a_moi():
		var n := _manque(k); if n > 0 and Societes.C(k).rep > 30 and _peut("monde", k): dire("J’ai besoin de ton accord pour recruter %s à %s. Compte %s d’embauche." % ["quelqu’un" if n == 1 else "%d personnes" % n, Empire.COMMERCES[k].n, Campagne.eur(_embauche(k, n)[1])], "", {"q": "recrute", "k": k}); return
	for k in Societes.a_moi():
		if Societes.resp(k) == "" and Salaries.de(k).size() >= 2:
			var L := Salaries.de(k).filter(func(i): return float(Salaries.L()[i].x) >= 0.25 or int(Salaries.L()[i].gr) >= 1)
			if L and _peut("chef", k): dire("%s ferait un bon responsable à %s. Les soucis se régleraient sans nous." % [Salaries.L()[L[0]].n, Empire.COMMERCES[k].n], "", {"q": "chef", "k": L[0]}); return
	for k in Societes.a_moi():
		var c := Societes.C(k); var p := Societes.prix_am(k, "loc"); if c.cli > 0.62 and Societes.rythme(k) > 0.9 and p > 0 and Empire.peut(p * 1.5) and _peut("plein", k): dire("%s tourne à pleine capacité. On pourrait agrandir les locaux pour %s." % [Empire.COMMERCES[k].n, Campagne.eur(p)], "", {"q": "agrandir", "k": k}); return
	for f in Campagne.FAM:
		if f in Campagne.C.cours and Campagne.C.cours[f] >= 1.15 and Campagne.valeur(f) > 8000.0 and _peut("cours", f): dire("Le cours est monté à %d %% pour : %s. On en a pour %s au QG, c’est le moment de vendre." % [roundi(Campagne.C.cours[f] * 100), str(Campagne.FAM[f]).to_lower(), Campagne.gros(Campagne.valeur(f))]); return
	if Empire.total(V().drogue) > 400 and Empire.place() < 200 and _peut("place"): dire("La réserve du QG est pleine. Il faudrait une grosse livraison.", ""); return
	var M := Empire.COMMERCES.keys().filter(func(k): return not Societes.a(k) and Comptes.a_propre() >= Empire.COMMERCES[k].prix * 1.4)
	if M: M.sort_custom(func(a, b): return Empire.COMMERCES[a].gain / Empire.COMMERCES[a].prix > Empire.COMMERCES[b].gain / Empire.COMMERCES[b].prix); if _peut("achat"): dire("%s est à vendre, %s. Bien tenue, elle peut rapporter %s par jour." % [Empire.COMMERCES[M[0]].n, Campagne.eur(Empire.COMMERCES[M[0]].prix), Campagne.gros(Empire.COMMERCES[M[0]].gain)], "", {"q": "acheter", "k": M[0]}); return
	if A().mis == null and Alertes.E().is_empty() and not Operation.en_cours() and randf() < 0.35: _confier()

# ───── ce qu'il demande : un oui ou un non
static func _manque(k: String) -> int: return maxi(0, Societes.besoin(k) - Salaries.de(k).size())
static func _embauche(k: String, n: int) -> Array:      # [qui, combien ça coûte]
	var L := Salaries.candidats(); L.sort_custom(func(a, b): return Salaries.fiche(a).co.values().max() > Salaries.fiche(b).co.values().max()); L = L.slice(0, n); var x := 0.0
	for i in L: x += roundf(Salaries.fiche(i).sal * Salaries.PRIME)
	return [L, x]
const OUI := {"paix": "Payer la paix", "augmente": "L’augmenter", "recrute": "D’accord, recrute", "chef": "Nomme-le", "agrandir": "D’accord, agrandis", "acheter": "Achète", "recup": "On y va"}
static func prix(d: Dictionary) -> float:
	match d.q:
		"paix": return Bandes.prix_treve(d.k)
		"recrute": return _embauche(d.k, _manque(d.k))[1]
		"agrandir": return maxf(0.0, Societes.prix_am(d.k, "loc"))
		"acheter": return Empire.COMMERCES[d.k].prix
	return 0.0
## d : la question à laquelle on répond (un nouveau message a pu passer devant entre-temps)
static func repondre(i: int, oui: bool, de = null) -> bool:
	var S: Array = A().sms
	if de is Dictionary: i = S.find_custom(func(x): return x[3] is Dictionary and x[3].q == de.q and x[3].k == de.k); if i < 0: return false
	if i >= S.size() or S[i][3] == null: return false
	var d: Dictionary = S[i][3]; if not oui: S[i][3] = null; S[i][2] = "non"; Campagne.garder(); return true
	var ok := false
	match d.q:
		"paix": ok = Bandes.faire_treve(d.k)
		"augmente": if Salaries.L().has(d.k): Salaries.augmenter(d.k); Salaries.augmenter(d.k); ok = true
		"recrute": for id in _embauche(d.k, _manque(d.k))[0]: ok = Salaries.embaucher(id, d.k) or ok
		"chef": ok = Salaries.nommer(d.k)
		"agrandir": ok = Societes.ameliorer(d.k, "loc")
		"acheter": ok = Societes.acheter(d.k)
		"recup": ok = Alertes.reprendre()
	if ok: S[i][3] = null; S[i][2] = "oui"
	Campagne.garder(); return ok

# ───── ses petites missions : du concret, une par une, sans obligation
static func _confier() -> void:
	var L := MISSIONS.keys().filter(func(k): var c: String = MISSIONS[k][4]; return c == "" or c == "soc" and Societes.a_moi() or c == "stock" and Empire.total(V().drogue) >= 60 or c == "coins" and Empire.tenus() >= 2)
	var k: String = L[randi() % L.size()]; A().mis = {"k": k, "deb": Conseils.fois(MISSIONS[k][1]), "fin": Empire.temps() + 48.0}; dire(MISSIONS[k][0])
static func reste() -> int: var m = A().mis; return maxi(0, int(MISSIONS[m.k][2]) - Conseils.fois(MISSIONS[m.k][1]) + int(m.deb)) if m is Dictionary else 0
static func _mission() -> void:
	var m = A().mis; if not m is Dictionary: return
	if reste() <= 0:
		A().mis = null; Progression.gang(18.0); for id in Salaries.L(): Salaries.L()[id].loy = minf(100.0, Salaries.L()[id].loy + 3.0)
		for k in Societes.a_moi(): Societes.C(k).rep = minf(100.0, Societes.C(k).rep + 1.5)
		dire("Bien joué. Toute l’équipe en parle, et ça fait du bien à nos affaires.")
	elif Empire.temps() > float(m.fin): A().mis = null
static func resume(r: Dictionary) -> void:
	if la() and A().mis is Dictionary: r.ce_soir.append("%s te demande : %s" % [nom(), (MISSIONS[A().mis.k][3] as String).to_lower()])
