class_name Tournee extends RefCounted
## Les livraisons : on choisit ce qu'on charge, la quantité fait le nombre d'arrêts, et on les enchaîne dans l'ordre. Que des règles, aucun affichage (livreur.gd : la rue, pages_prod.gd : les menus).
## La tournée est à celui qui conduit (V.route, jamais envoyée aux autres) ; ce qui sort des stocks et ce qui entre dans les points de vente est commun au gang (gang_reseau.gd).
const LOT := {"herbe": 45.0, "cocaine": 12.0, "ecstasy": 50.0, "champi": 35.0}      # ce qu'un arrêt de client prend, à peu près
const MAX := 10                # arrêts au plus
const A_PIED := 120.0          # doses, sans voiture
const COFFRE := 900.0          # doses dans une voiture
const DEMANDES := [20000.0, 20000.0, 35000.0, 90000.0, 270000.0]      # ce que les grossistes de la ville achètent au plus en un jour, selon le palier du QG : plus ils en ont, moins ils paient
const GARDE := 2000.0          # doses de chaque sorte que la flotte laisse toujours en réserve
const QUAI := 2.5              # avec le quai du hangar (palier 3), on charge à fond
const MODES := {   # nom, à partir de quel palier du QG (0 : dès le studio), part du prix de détail, combien de fois le lot d'un client, ce que ça change
	"clients": ["Livrer des clients", 0, 0.95, 1.0, "De petits sachets, le meilleur prix, beaucoup d’arrêts."],
	"points": ["Remplir mes points de vente", 1, 0.0, 0.0, "Rien à encaisser tout de suite : tes vendeurs écoulent tout petit à petit."],
	"gros": ["Livrer des grossistes", 2, 0.66, 9.0, "Peu d’arrêts, de gros colis, un prix plus bas."]}
const PRIME := 0.10            # sans jamais attirer la police, à la fin
const CHAUFFEURS := [[0, 0, "Personne : c’est toi qui livres"], [35000, 500, "Un chauffeur : chaque matin, il remplit tes points de vente les plus vides"], [120000, 1300, "Trois chauffeurs : tous tes points de vente, matin et soir"], [320000, 2600, "Une vraie flotte : tout est rempli, et le surplus part chez les grossistes"]]
static func R() -> Dictionary: var r = Empire.V().get("route"); return r if r is Dictionary else {}
static func en_cours() -> bool: return not R().is_empty()
static func ouvert(m: String) -> bool: return Palier.niv() >= int(MODES[m][1]) and (m != "points" or Empire.tenus() > 0)
static func manque(m: String) -> String: return "" if ouvert(m) else ("Il te faut un point de vente avec une équipe" if m == "points" and Palier.niv() >= 1 else "Il te faut : %s" % Palier.N[maxi(1, int(MODES[m][1]))].n.to_lower())
static func sources() -> Array: return ["qg" if Empire.abri() else "chez"] + ["labo", "usine", "hangar", "siege"].filter(func(w): return Usine.a_moi(w) and Empire.total(Usine.stk(w)) >= 1)
static func stock(w: String) -> Dictionary: return Empire.V().drogue if w == "chez" else Usine.stk(w)
static func nom(w: String) -> String: return "Chez toi" if w == "chez" else Usine.NOMS_S[w]
static func charge_max(voiture: bool) -> float: return (COFFRE * (QUAI if Palier.niv() >= 3 else 1.0)) if voiture else A_PIED
## combien d'arrêts pour ce chargement {d: doses}
static func arrets(L: Dictionary, m: String) -> int:
	var x := 0.0; for d in L: x += float(L[d]) / (float(LOT[d]) * maxf(1.0, float(MODES[m][3])))
	if x <= 0.0: return 0
	return clampi(Empire.tenus(), 1, mini(MAX, maxi(1, ceili(Empire.total_de(L) / 60.0)))) if m == "points" else clampi(ceili(x), 1, MAX)
## combien de doses de d les arrêts possibles peuvent encore prendre, avec ce qui est déjà chargé
static func prenable(L: Dictionary, d: String, m: String) -> float:
	if m == "points": return 1e9
	var x := 0.0; for k in L: if k != d: x += float(L[k]) / (float(LOT[k]) * float(MODES[m][3]))
	return maxf(0.0, MAX - x) * float(LOT[d]) * float(MODES[m][3])
## les grossistes : déjà vendu aujourd'hui, et ce qu'ils paient vraiment pour x de marchandise en plus
static func demande() -> float: return DEMANDES[Palier.niv()]
static func servis() -> float: var l: Dictionary = Empire.V().livre; return float(l.gros) if int(l.jour) == int(Empire.V().jour) else 0.0
static func marche(x: float) -> float: return maxf(0.0, demande() - servis()) * (1.0 - exp(-x / demande()))
static func vendre_gros(x: float) -> float: var y := marche(x); var l: Dictionary = Empire.V().livre; l.gros = servis() + y; l.jour = int(Empire.V().jour); return y
## ce que la tournée devrait rapporter
static func estime(L: Dictionary, S: Dictionary, m: String) -> float:
	var x := 0.0; for d in L: if S.has(d): x += float(L[d]) * Empire.detail(d, S[d].pur, 0.45) * float(MODES[m][2])
	return marche(x) if m == "gros" else x
## préparer : la marchandise sort du stock. ou : les endroits possibles [{p, n, k}], déjà choisis par la rue, dans l'ordre du trajet
static func preparer(w: String, L: Dictionary, m: String, ou: Array, voiture: bool) -> bool:
	if en_cours() or not ouvert(m) or ou.is_empty(): return false
	var S := stock(w); var place := charge_max(voiture); var C := {}; var P := {}
	for d in L:
		if not S.has(d) or float(L[d]) < 1.0 or place < 1.0: continue
		var pur: float = S[d].pur; var n := Empire.retirer(S, d, minf(minf(minf(float(L[d]), place), S[d].g), prenable(P, d, m))); place -= n; Empire.melanger(C, d, n, pur); P[d] = n
	if Empire.total(C) < 1.0: return false
	var A := []; for q in ou: A.append({"p": [q.p.x, q.p.y, q.p.z], "n": q.n, "k": q.get("k", ""), "L": {}, "ok": false})
	for d in C:   # réparti entre les arrêts ; chacun prend un peu plus ou un peu moins
		var reste: float = C[d].g; for i in A.size(): var x := reste if i == A.size() - 1 else minf(reste, roundf(C[d].g / A.size() * randf_range(0.8, 1.2))); if x >= 0.5: A[i].L[d] = x; reste -= x
	Empire.V().route = {"m": m, "de": w, "C": C, "A": A, "i": 0, "gagne": 0.0, "vu": false, "h": Empire.temps()}; Campagne.garder(); return true
static func arret() -> Dictionary: var r := R(); return r.A[int(r.i)] if r and int(r.i) < r.A.size() else {}
static func lieu(a: Dictionary) -> Vector3: return Vector3(a.p[0], a.p[1], a.p[2])
## livrer l'arrêt en cours : rend {x: gagné, n: doses, fin: la tournée est finie, prime}
static func livrer(qui = "") -> Dictionary:
	var r := R(); var a := arret(); if a.is_empty(): return {}
	var x := 0.0; var n := 0.0; var V := Empire.V()
	for d in a.L:
		if not r.C.has(d): continue
		var pur: float = r.C[d].pur
		if r.m == "points" and Empire.POINTS.has(a.k): n += Empire.ravitailler(a.k, d, a.L[d], r.C, qui)
		else: var q := Empire.retirer(r.C, d, a.L[d]); n += q; x += q * Empire.detail(d, pur, 0.45) * float(MODES[r.m][2]) * Progression.marge(qui) * Progression.livreur(qui)
	if r.m == "gros": x = vendre_gros(x)
	x = roundf(x); a.ok = true; r.i = int(r.i) + 1; r.gagne = float(r.gagne) + x; if x > 0: Empire.sale(x); Progression.gain("livraison", qui, clampf(n / 60.0, 0.2, 1.0))
	V.livre.doses = float(V.livre.doses) + n; V.livre.gagne = float(V.livre.gagne) + x
	var fin: bool = int(r.i) >= r.A.size(); var prime := 0.0
	if fin:
		if not r.vu: prime = roundf(maxf(r.gagne * PRIME, 150.0 if r.m == "points" else 0.0)); Empire.sale(prime)
		V.livre.n = int(V.livre.n) + 1; V.livre.suite = int(V.livre.suite) + 1 if not r.vu else 0; V.route = {}
	Campagne.garder(); return {"x": x, "n": n, "fin": fin, "prime": prime}
## tout arrêter : ce qui reste retourne d'où il vient (perdu si la police l'a pris)
static func annuler(perdu := false) -> float:
	var r := R(); if r.is_empty(): return 0.0
	var n := Empire.total(r.C); if not perdu: for d in r.C: Empire.melanger(stock(r.de), d, r.C[d].g, r.C[d].pur)
	Empire.V().route = {}; Campagne.garder(); return n
# ───── plus tard : des chauffeurs le font à ta place
static func auto() -> int: return clampi(int(Palier.P().auto), 0, 3)
static func prix_auto() -> float: return float(CHAUFFEURS[auto() + 1][0]) if auto() < 3 else -1.0
static func manque_auto() -> String: return "" if auto() >= 3 or Palier.niv() >= [3, 4, 4][auto()] else "Il te faut : %s" % Palier.N[[3, 4, 4][auto()]].n.to_lower()
static func embaucher() -> bool:
	if auto() >= 3 or manque_auto() != "" or not Empire.payer(prix_auto(), false, "sale"): return false
	Palier.P().auto = auto() + 1; Campagne.garder(); return true
static func matin() -> void:
	if auto() == 0: return
	var du := roundf(float(CHAUFFEURS[auto()][1]) * Domaine.salaires()); if not Empire.payer(du, false, "sale"): Empire.dire("Les chauffeurs", "Pas payés (%s) : les camions restent au garage." % Campagne.eur(du), "bad"); return
	var P := Empire.POINTS.keys().filter(func(k): return Empire.V().points[k].equipe > 0); P.sort_custom(func(a, b): return Empire.reste_heures(a) < Empire.reste_heures(b)); if auto() == 1: P = P.slice(0, 3)
	var n := 0.0; var perdu := 0.0; var h: float = [0.0, 24.0, 30.0, 40.0][auto()]
	for k in P:
		for d in Empire.POINTS[k].gout:
			var veut: float = maxf(0.0, Empire.POINTS[k].gout[d] * h - Empire.V().points[k].stock.get(d, {"g": 0.0}).g)
			for w in ["siege", "hangar", "usine", "qg"]:
				if veut < 1.0 or not Usine.a_moi(w) or not Usine.stk(w).has(d): continue
				var C := {}; var pur: float = Usine.stk(w)[d].pur; var q := Empire.retirer(Usine.stk(w), d, veut); veut -= q
				if randf() < 0.02: perdu += q; continue
				Empire.melanger(C, d, q, pur); n += Empire.ravitailler(k, d, q, C)
	var x := 0.0
	if auto() >= 3:   # le surplus, et pas plus que ce que les grossistes veulent payer correctement
		for w in ["siege", "hangar"]:
			if not Usine.a_moi(w): continue
			for d in Usine.stk(w).keys():
				var pur: float = Usine.stk(w)[d].pur; var pu := Empire.detail(d, pur, 0.4) * 0.6; var q := Empire.retirer(Usine.stk(w), d, clampf((demande() * 1.1 - x) / pu, 0.0, maxf(0.0, Usine.stk(w)[d].g - GARDE) * 0.7)); x += q * pu
		x = vendre_gros(x)
	if x > 0: Empire.sale(roundf(x))
	Empire.dire("Les chauffeurs", "%d doses livrées%s%s." % [int(n), ", %s chez les grossistes" % Campagne.eur(roundf(x)) if x >= 1 else "", ", %d perdues dans un contrôle" % int(perdu) if perdu >= 1 else ""], "or" if perdu < 1 else "aide")
