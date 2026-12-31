class_name Societes extends RefCounted
## Les entreprises légales : clients, réputation, marchandise, caisse, personnel, améliorations, petits soucis. Que des règles, tous les nombres en tête ; l'état est dans V.commerces[k], les gens dans V.salaries (voir Salaries).
## Le prix, les horaires et ce qu'elle peut traiter comme argent sale sont dans Empire.COMMERCES. Seul l'hôte fait passer les heures.
const F := {   # famille de décor, monde qu'il faut, métier, ce qu'on y range, enseigne
	"c_lavage": ["atelier", 2, "Laveur", "du savon et des brosses"], "c_salon": ["salon", 2, "Coiffeur", "des soins et des lames"], "c_comptoir": ["bar", 3, "Serveur", "des fûts et des bouteilles"], "c_auto": ["atelier", 3, "Mécanicien", "des pièces"],
	"c_mode": ["vente", 3, "Vendeur", "des vêtements"], "c_resto": ["resto", 4, "Serveur", "des produits frais"], "c_jeux": ["jeux", 4, "Hôte de salle", "des boissons et des lots"], "c_hotel": ["accueil", 6, "Réceptionniste", "du linge et des petits déjeuners"],
	"c_pain": ["vente", 2, "Boulanger", "de la farine et du beurre"], "c_tel": ["vente", 2, "Vendeur", "des téléphones"], "c_demenage": ["depot", 3, "Déménageur", "des cartons et des sangles"], "c_sport": ["sport", 2, "Coach", "des boissons et du matériel"],
	"c_relais": ["atelier", 3, "Pompiste", "du carburant"], "c_super": ["vente", 5, "Caissier", "des palettes de produits"], "c_loc": ["autos", 3, "Agent de location", "des pièces d’entretien"], "c_fret": ["depot", 4, "Chauffeur", "du gazole et des palettes"],
	"c_immo": ["accueil", 3, "Agent immobilier", "des dossiers et des clés"], "c_depot": ["depot", 5, "Cariste", "des palettes à trier"], "c_auto2": ["autos", 4, "Vendeur auto", "des véhicules à préparer"]}
const NEUVES := {"c_pain": ["MAISON LEVAIN", "8a5a24"], "c_tel": ["MOBILIS", "1a5a9c"], "c_demenage": ["LES BRAS DU CANAL", "2f6e4a"], "c_sport": ["TITAN GYM", "1c1c22"], "c_relais": ["RELAIS VALMÈRE", "b0441c"], "c_super": ["MARCHÉ FRAIS", "2d7a3c"], "c_loc": ["ROULE VALMÈRE", "a8321c"], "c_fret": ["VALMÈRE FRET", "14384f"], "c_immo": ["VALMÈRE IMMOBILIER", "1f3550"], "c_depot": ["LOGIS EST", "33506a"], "c_auto2": ["PRESTIGE SUD", "141418"]}
const AM := {   # nom, ce que ça change, ce que ça fait voir, prix des trois niveaux en part du prix d'achat
	"loc": ["Agrandir les locaux", "Plus de clients, et une place de plus dans l’équipe", [0.20, 0.34, 0.55]], "mat": ["Moderniser l’équipement", "Chaque client rapporte plus, et les pannes se font rares", [0.12, 0.22, 0.36]],
	"deco": ["Refaire la décoration", "La réputation monte plus haut", [0.07, 0.13, 0.22]], "cond": ["Soigner les conditions de travail", "Une équipe plus fidèle et plus efficace", [0.06, 0.11, 0.18]],
	"veh": ["Véhicules professionnels", "Livraisons chez les clients, marchandise moins chère", [0.10, 0.18, 0.30]], "stk": ["Agrandir la réserve", "La marchandise dure plus longtemps", [0.05, 0.09, 0.15]]}
const PB := {   # nom, ce qui se passe, ce qu'il reste de la recette, [réponse, prix en part du bénéfice d'un jour, effet]
	"panne": ["Matériel en panne", "La machine principale s’est arrêtée ce matin.", 0.55, [["Faire venir un réparateur", 0.45, "ok"], ["Bricoler soi-même", 0.05, "hasard"]]],
	"hygiene": ["Contrôle surprise", "Deux inspecteurs trouvent la réserve mal rangée.", 0.75, [["Tout remettre aux normes", 0.35, "ok"], ["Payer l’amende et passer à autre chose", 0.20, "rep"]]],
	"avis": ["Mauvais avis", "Un client mécontent a écrit une page entière sur l’accueil.", 0.80, [["Une journée de remises", 0.30, "bien"], ["Ne pas répondre", 0.0, "rep"]]],
	"caisse": ["La caisse ne tombe pas juste", "Il manque des billets, plusieurs soirs de suite.", 0.90, [["Poser une caméra", 0.25, "ok"], ["Faire la leçon à tout le monde", 0.0, "moral"]]],
	"greve": ["L’équipe traîne des pieds", "Ils trouvent qu’ils travaillent trop pour ce qu’ils gagnent.", 0.40, [["Une prime pour chacun", 0.40, "prime"], ["Ne rien céder", 0.0, "moral"]]],
	"degats": ["Locaux abîmés", "Vitrine cassée, meubles renversés : les clients passent sans entrer.", 0.30, [["Tout réparer aujourd’hui", 0.80, "ok"], ["Ouvrir comme ça", 0.0, "rep"]]],
	"commande": ["Grosse commande", "Un client important veut tout pour demain, et paie d’avance.", 1.0, [["Accepter", 0.0, "bonus"], ["Refuser poliment", 0.0, "ok"]]]}
const MARGE := 2.2            # recette d'une journée normale, pour un bénéfice de 1
const ACHAT := 0.32; const CHARGES := 0.17; const RESERVE := 1.6; const REVENTE := 0.72; const AIDE := 4.0      # part de la marchandise, des charges ; jours de réserve ; revente ; heures que dure un coup de main
static func neuf() -> Dictionary: return {"pret": false, "am": {"loc": 0, "mat": 0, "deco": 0, "cond": 0, "veh": 0, "stk": 0}, "rep": 45.0, "cli": 0.35, "stock": 0.0, "caisse": 0.0, "aide": 0.0, "pb": "", "mis": 0.0, "j": {"ca": 0.0, "dep": 0.0, "sal": 0.0}, "h": {"ca": 0.0, "dep": 0.0, "sal": 0.0}, "ops": []}
static func C(k: String) -> Dictionary:
	var c: Dictionary = Empire.V().commerces[k]
	if c.a_moi and not c.get("pret", false): _reprendre(k, c)
	return c
## un commerce acheté avant cette version : il tournait tout seul, il garde son équipe, son gérant et sa réserve pleine
static func _reprendre(k: String, c: Dictionary) -> void:
	c.merge(neuf()); c.pret = true; c.rep = 60.0; c.cli = 0.55; c.stock = reserve(k); if Reseau.role == "invite": return
	for i in int(F[k][1]): Salaries.creer("v%s%d" % [k, i], k, 0.45, false)
	Salaries.creer("v%sr" % k, k, 0.55, true)
static func a_moi() -> Array: return Empire.COMMERCES.keys().filter(func(k): return Empire.V().commerces[k].a_moi)
static func acheter(k: String) -> bool:
	var c: Dictionary = Empire.V().commerces[k]; if c.a_moi or not Empire.payer(Empire.COMMERCES[k].prix, true): return false
	c.merge(neuf(), true); c.a_moi = true; c.pret = true; c.stock = reserve(k) * 0.35
	Empire.dire("Acte signé", "%s est à toi. Il faut quelqu’un pour ouvrir : toi, ou un premier employé." % Empire.COMMERCES[k].n); Campagne.garder(); return true
static func valeur(k: String) -> float: return roundf((Empire.COMMERCES[k].prix + float(C(k).mis)) * REVENTE * (0.8 + 0.4 * C(k).rep / 100.0))
static func bloque_vente(k: String) -> String: return "De l’argent y est encore en cours de traitement" if C(k).sale >= 1.0 else "Vide d’abord la caisse" if C(k).caisse >= 1.0 else ""
static func vendre(k: String) -> bool:
	if not C(k).a_moi or bloque_vente(k): return false
	var x := valeur(k); for id in Salaries.de(k): Salaries.L()[id].ou = ""; Salaries.L()[id].resp = false
	Empire.V().commerces[k].merge(neuf(), true); Empire.V().commerces[k].a_moi = false; Empire.V().commerces[k].niv = 0; Empire.propre(x); Empire.dire("Vendu", "%s : %s sur le compte du gang. L’équipe attend une nouvelle place." % [Empire.COMMERCES[k].n, Campagne.eur(x)]); Campagne.garder(); return true
# ───── améliorer
static func n_am(k: String, a: String) -> int: return clampi(int(C(k).am.get(a, 0)), 0, 3)
static func prix_am(k: String, a: String) -> float: var n := n_am(k, a); return roundf(Empire.COMMERCES[k].prix * AM[a][2][n] / 100.0) * 100.0 if n < 3 else -1.0
static func ameliorer(k: String, a: String) -> bool:
	var p := prix_am(k, a); if p < 0 or not C(k).a_moi or not Empire.payer(p, true): return false
	C(k).am[a] = n_am(k, a) + 1; C(k).mis = float(C(k).mis) + p; Campagne.garder(); return true
static func taille(k: String) -> String:
	var n := int(C(k).niv); for a in AM: n += n_am(k, a)
	return ["Toute petite affaire", "Petite affaire", "Affaire connue", "Belle entreprise", "Grande entreprise", "Une institution"][clampi(n / 4, 0, 5)]
# ───── les gens
static func besoin(k: String) -> int: return int(F[k][1]) + n_am(k, "loc")
static func places(k: String) -> int: return besoin(k) + 1
static func force(k: String) -> float:
	var s := 0.0; for id in Salaries.de(k): if not Salaries.L()[id].resp: s += Salaries.eff(id)
	return s + (1.0 if float(C(k).aide) > 0 else 0.0)
static func resp(k: String) -> String:
	for id in Salaries.de(k): if Salaries.L()[id].resp: return id
	return ""
static func rythme(k: String) -> float: return clampf(force(k) / besoin(k), 0.0, 1.15) * (1.08 if resp(k) else 1.0)
## ce qui se fait sans toi : 1 il vend, 2 il commande la marchandise, 3 il porte la recette à la banque, 4 il règle les soucis
const AUTO := ["Tout repose sur toi", "Quelqu’un tient la boutique", "La marchandise se commande toute seule", "La recette part toute seule à la banque", "Les soucis se règlent sans toi"]
static func auto(k: String) -> int: var n := Salaries.de(k).filter(func(i): return not Salaries.L()[i].resp).size(); return 0 if n == 0 else 4 if resp(k) else mini(n, 4)
static func ouverte(k: String) -> bool: return Empire.ouvert(k) and force(k) > 0
# ───── l'argent
static func plein(k: String) -> float: return MARGE * Empire.COMMERCES[k].gain * Empire.AMELIO[C(k).niv][2] ** 0.6 * (1.0 + 0.12 * n_am(k, "mat") + 0.18 * n_am(k, "loc") + 0.08 * n_am(k, "veh"))      # recette d'un jour quand tout va bien
static func a(k: String) -> bool: return bool(Empire.V().commerces[k].a_moi)      # chaque entreprise rend un service aux autres : voir « bonus » dans Empire.COMMERCES
static func reserve(k: String) -> float: return plein(k) * (RESERVE + 1.4 * n_am(k, "stk")) * (1.33 if a("c_depot") else 1.0)      # ce qu'on peut vendre avec une réserve pleine
static func cout(k: String) -> float: return ACHAT * (1.0 - 0.05 * n_am(k, "veh")) * (0.92 if a("c_fret") else 1.0) * (0.90 if a("c_super") and F[k][0] in ["bar", "resto"] else 1.0)
static func recette(k: String) -> float: var c := C(k); return plein(k) * (0.40 + 1.2 * c.cli) * rythme(k) * (PB[c.pb][2] if PB.has(c.pb) else 1.0) * (1.0 if c.stock > 0 else 0.12)      # par jour, telle qu'elle est maintenant
static func prevu(k: String) -> float: return recette(k) * (1.0 - cout(k) - CHARGES) - Salaries.paie(k)
static func rentable(k: String) -> float: return prevu(k) / (Empire.COMMERCES[k].prix + float(C(k).mis))      # par jour
static func manque(k: String) -> float: return maxf(0.0, reserve(k) - C(k).stock)
static func prix_stock(k: String, livre := true) -> float: return roundf(manque(k) * cout(k) * (1.12 if livre else 0.85))      # livré : plus cher ; allé chercher soi-même : moins
static func commander(k: String) -> bool:
	var p := prix_stock(k); if p < 1 or not Empire.payer(p): return false
	_dep(k, p); C(k).stock = reserve(k); Campagne.garder(); return true
static func _dep(k: String, x: float) -> void: C(k).j.dep += x
static func encaisser(k: String) -> float: var x := floorf(C(k).caisse); C(k).caisse = 0.0; Empire.propre(x); Campagne.garder(); return x
static func heure(k: String) -> void:
	var c := C(k); if not c.a_moi: return
	var D: Dictionary = Empire.COMMERCES[k]; if not Empire.ouvert(k): return
	var but := clampf(c.rep / 100.0 + 0.04 * int(c.niv), 0.08, 1.0) if force(k) > 0 else 0.05; c.cli = lerpf(c.cli, but, 0.07)
	if force(k) > 0:
		var x := minf(recette(k) / maxf(1.0, D.a - D.de) * (1.6 if k == "c_loc" and (int(Empire.V().jour) - 1) % 7 >= 5 else 1.0), maxf(c.stock, plein(k) * 0.02)); c.stock = maxf(0.0, c.stock - x); c.j.ca += x; c.j.dep += x * CHARGES; c.caisse += x * (1.0 - CHARGES); c.gain += x * (1.0 - CHARGES)
	c.aide = maxf(0.0, c.aide - 1.0)
	if auto(k) >= 2 and c.stock < reserve(k) * 0.35:
		var p := prix_stock(k); var s := minf(p, c.caisse); if p - s <= 0 or Empire.payer(p - s): c.caisse -= s; c.stock = reserve(k); _dep(k, p)
	if auto(k) >= 3 and c.caisse > 0: Empire.propre(c.caisse); c.caisse = 0.0
static func matin() -> void:
	for k in a_moi():
		var c := C(k); c.h = c.j; c.j = {"ca": 0.0, "dep": 0.0, "sal": 0.0}; var moy := Salaries.moyenne(k)
		var but := 38.0 + 9.0 * n_am(k, "deco") + 26.0 * moy + (6.0 if resp(k) else 0.0) + (4.0 if a("c_pain") else 0.0) - (25.0 if c.h.ca < 1 else 0.0) - (18.0 if c.stock <= 0 else 0.0) - (15.0 if c.pb and c.pb != "commande" else 0.0); c.rep = clampf(c.rep + clampf((but - c.rep) * 0.25, -6.0, 5.0), 3.0, 100.0)
		if c.pb == "commande": c.pb = ""
		if c.pb == "" and c.h.ca > 0 and randf() < 0.11 * (1.0 - 0.18 * n_am(k, "mat")): c.pb = "greve" if Salaries.fidelite(k) < 38 else ["panne", "hygiene", "avis", "caisse", "commande", "commande"].pick_random(); if auto(k) < 4: Empire.dire(Empire.COMMERCES[k].n, PB[c.pb][0] + ". " + PB[c.pb][1], "aide" if c.pb == "commande" else "bad")
		if c.pb and auto(k) >= 4: var p := prix_pb(k, 0); if Comptes.a_propre() >= p or Comptes.a_sale() >= p: regler(k, 0, true)
		if c.caisse > plein(k) * 2.5 and randf() < 0.3: var x := roundf(c.caisse * 0.35); c.caisse -= x; Empire.dire(Empire.COMMERCES[k].n, "Trop d’argent dormait dans la caisse : %s ont disparu cette nuit." % Campagne.eur(x), "bad")
	Salaries.matin()
static func prix_pb(k: String, i: int) -> float: return roundf(PB[C(k).pb][3][i][1] * Empire.COMMERCES[k].gain * Empire.AMELIO[C(k).niv][2] ** 0.6 / 10.0) * 10.0
static func regler(k: String, i: int, seul := false) -> String:
	var c := C(k); if not PB.has(c.pb): return ""
	var P: Array = PB[c.pb][3][i]; var p := prix_pb(k, i); if p > 0 and not Empire.payer(p): return ""
	if p > 0: _dep(k, p)
	var r := "C’est réglé."; match P[2]:
		"hasard": if randf() < 0.5: r = "Raté : ça fume encore plus qu’avant."; return r
		"rep": c.rep = maxf(3.0, c.rep - 9.0); r = "C’est passé, mais ça se sait dans le quartier."
		"bien": c.rep = minf(100.0, c.rep + 6.0); r = "Les clients reviennent, contents."
		"moral": Salaries.moral(k, -9.0); r = "Le silence est revenu. L’ambiance, moins."
		"prime": Salaries.moral(k, 16.0); r = "Tout le monde a retrouvé le sourire."
		"bonus":
			if c.stock < reserve(k) * 0.3: return "Pas assez de marchandise pour la tenir."
			var x := roundf(Empire.COMMERCES[k].gain * randf_range(0.8, 1.5)); c.stock = maxf(0.0, c.stock - reserve(k) * 0.25); c.caisse += x; c.j.ca += x; r = "Livrée à l’heure : %s dans la caisse." % Campagne.eur(x); c.rep = minf(100.0, c.rep + 3.0)
	c.pb = ""; if seul: c.ops.push_front([int(Empire.V().jour), P[0]]); if c.ops.size() > 8: c.ops.resize(8)
	Campagne.garder(); return r
## tenir la boutique soi-même : quelques heures, comme un employé de plus
static func aider(k: String) -> void: C(k).aide = AIDE; C(k).rep = minf(100.0, C(k).rep + 0.6); Conseils.compter("aide"); Campagne.garder()
static func soucis(k: String) -> Array:
	var c := C(k); var L := []; if force(k) <= 0: L.append("Fermé : personne pour ouvrir")
	if c.stock <= 0: L.append("Plus rien à vendre")
	elif c.stock < reserve(k) * 0.2 and auto(k) < 2: L.append("Bientôt plus de marchandise")
	if PB.has(c.pb): L.append(PB[c.pb][0])
	if c.caisse > plein(k) * 1.5: L.append("Trop d’argent dans la caisse")
	if Salaries.de(k) and Salaries.fidelite(k) < 35: L.append("L’équipe est à bout")
	return L
static func bilan() -> Dictionary:      # toutes les entreprises ensemble
	var r := {"ca": 0.0, "dep": 0.0, "sal": 0.0, "net": 0.0, "caisse": 0.0, "stock": 0.0, "gens": 0, "n": 0}
	for k in a_moi(): var c := C(k); r.n += 1; r.ca += c.j.ca; r.dep += c.j.dep; r.sal += Salaries.paie(k); r.net += prevu(k); r.caisse += c.caisse; r.stock += c.stock * cout(k); r.gens += Salaries.de(k).size()
	return r
# ───── en ville : chaque nouvelle entreprise prend la place d'une boutique ordinaire ou d'un entrepôt, toujours la même (appelé une fois la ville bâtie)
static func installer(v: Ville) -> void:
	var B := v.bats.filter(func(o): return o.genre == "boutique" and not o.has("salle") and not o.has("lieu") and Ville.FASCIA.has(o.m)); var E := v.bats.filter(func(o): return o.genre == "entrepot" and o.m == "entrepot1" and not o.has("lieu")); var ib := 0; var ie := 0
	for k in NEUVES:
		if v.lieux.has(k): continue
		var grand: bool = F[k][0] in ["depot", "autos"] or k == "c_relais"; var X := E if grand else B; if X.is_empty(): continue
		var o: Dictionary = X[(ie * 7 + 2) % X.size()] if grand else X[int((ib + 0.5) / 6.0 * X.size()) % X.size()]; while o.has("lieu"): o = X[(X.find(o) + 1) % X.size()]
		if grand: ie += 1
		else: ib += 1
		o.lieu = k; o.genre = "lieu"; v.lieux[k] = o; if o.get("noeud_ens"): o.noeud_ens.queue_free()
		var b: Dictionary = v.blocs.get(v.bloc_de(o), {}); var av := v.ou; if b: v.ou = b.n
		if grand: v.enseigne(o, NEUVES[k][0], NEUVES[k][1], -3.5, 6.05, 12.0, 1.45, -0.12)
		else: var f: Array = Ville.FASCIA[o.m]; o.vit = k; v.enseigne(o, NEUVES[k][0], NEUVES[k][1], f[0], f[1], f[2], f[3], f[4])
		v.ou = av
