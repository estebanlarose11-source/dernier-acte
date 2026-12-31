class_name Alertes extends RefCounted
## Ce qui arrive à l'empire : attaques des rivaux, pannes, disputes, contrôles. Une seule alerte à la fois, liée à ce qu'on possède et à ce que les bandes pensent de nous. On y va, on envoie quelqu'un, on négocie, ou on laisse faire : chaque choix a sa suite.
## État commun au gang : V.alerte = {t: sorte, k: cible, n: son nom, ou: endroit en ville, g: bande, sev: 1 à 3, deb, fin (heures), nb, reste: hommes debout, fait: gestes faits, mode: "" / moi / adj / pnj, res: heure du résultat} ou null.
## V.alertes = {freq: 0 à 3, auto: l'adjoint s'en charge seul, der: fin de la dernière, hist: [[jour, titre, résultat, bien ou mal]], recup: ce qu'on nous a pris}. Seul l'hôte déclenche et tranche ; ce qui se voit dans la rue est dans crise.gd.
const DUREE := 4.0            # heures du jeu pour réagir : huit minutes
const ECART := [0.0, 64.0, 38.0, 24.0]; const FREQ := ["Jamais", "Rares", "Normales", "Fréquentes"]      # heures au moins entre deux alertes
const DEBUT := 5              # aucun ennui avant ce jour, ni tant qu'on tient moins de trois affaires
const PEU := 3
const T := {   # nom, ce que dit l'adjoint, danger, bande derrière, se négocie, gestes à faire sur place, ce qu'on risque
	"entrepot": ["Attaque d’un entrepôt", "Ils sont en train de vider %s. Il faut y aller maintenant.", 3, true, false, [], "Une partie de la marchandise partira avec eux"],
	"vol": ["Des rôdeurs devant la réserve", "Des types tournent autour du QG et regardent la réserve d’un peu trop près.", 2, true, false, [], "Un peu de la réserve du QG peut disparaître"],
	"menace": ["Une entreprise menacée", "On vient de menacer l’équipe à %s. Ils veulent leur part de la caisse.", 2, true, true, [], "Des dégâts, une caisse vidée, une mauvaise réputation"],
	"garage": ["Attaque contre un garage", "Ils sont devant %s avec des barres de fer. Les voitures sont dedans.", 2, true, true, [], "Des réparations à payer"],
	"boite": ["Du grabuge à la porte", "Une bande bloque l’entrée : %s. Les clients repartent.", 2, true, true, [], "Fermé pour la nuit, une partie de la caisse perdue"],
	"otages": ["Prise d’otages", "Patron, c’est grave : ils tiennent l’équipe à %s. Personne n’est blessé, mais il faut quelqu’un, et vite.", 3, true, true, ["Libérer la première personne", "Libérer les autres"], "Fermeture deux nuits et une équipe qui n’y croit plus"],
	"disparu": ["Un employé a disparu", "%s ne répond plus depuis ce matin. On sait où ils le gardent.", 2, true, true, ["Détacher la personne et la ramener"], "Absent plusieurs jours, et beaucoup moins attaché à nous"],
	"degrade": ["Locaux saccagés", "On a retrouvé %s dans un sale état. Ils sont encore dans la rue.", 1, true, true, [], "Des réparations avant de retrouver des clients"],
	"conflit": ["Deux équipes se disputent", "Ça chauffe entre nos propres gens à %s. Une parole du patron calmerait tout le monde.", 1, false, false, ["Écouter le premier", "Écouter le second"], "Deux équipes démotivées"],
	"rachat": ["Un rachat hostile", "Un homme d’affaires veut nous prendre %s et raconte partout qu’on va fermer.", 1, false, true, ["Lui dire non, bien en face"], "Des clients et de la réputation en moins"],
	"crise": ["Grosse panne", "Tout s’est arrêté à %s : plus de courant, la marchandise va se perdre.", 2, false, false, ["Remettre le disjoncteur", "Sauver ce qui est au froid", "Rassurer l’équipe"], "La plus grande partie de la marchandise perdue"],
	"police": ["Un contrôle arrive", "J’ai eu un tuyau : la police passe à %s dans quelques heures. Il faut sortir les caisses.", 2, false, false, ["Sortir une première caisse", "Sortir une deuxième caisse", "Sortir la dernière caisse"], "Une part du stock saisie, et un dossier plus épais"],
	"recup": ["Reprendre ce qui est à nous", "Ils gardent nos caisses devant chez eux. Trois hommes, pas plus.", 2, true, false, ["Reprendre nos caisses"], "Rien de plus : c’est déjà perdu"]}
static var calme := Callable()      # posé par la ville : faux pendant une poursuite, une cinématique, un interrogatoire
static func V() -> Dictionary: return Empire.V()
static func neuf() -> Dictionary: return {"freq": 2, "auto": false, "der": 0.0, "hist": [], "recup": null}
static func S() -> Dictionary: return V().alertes
static func E() -> Dictionary: var a = V().get("alerte"); return a if a is Dictionary and T.has(str(a.get("t", ""))) else {}
static func gestes() -> Array: return T[E().t][5] if E() else []
static func minutes(h: float) -> int: return maxi(0, ceili(h * JeuVille.JOUR / 24.0 / 60.0))
static func reste() -> int: return minutes(float(E().fin) - Empire.temps()) if E() else 0
static func danger() -> String: return ["", "Faible", "Sérieux", "Élevé"][int(E().sev)]

# ───── ce qui peut arriver : seulement à ce qu'on possède vraiment
static func _sites() -> Array: return ["usine", "hangar", "siege"].filter(func(w): return Usine.a_moi(w) and Empire.total(Usine.stk(w)) > 150)
static func _site(w: String) -> Array: return [w, Usine.NOMS_S[w].left(1).to_lower() + Usine.NOMS_S[w].substr(1), Palier.LIEU.get(w, w)]
static func cibles(t: String) -> Array:      # [clé, nom, endroit]
	var C := Societes.a_moi().filter(func(k): return Salaries.de(k).size() > 0); var com := C.map(func(k): return [k, Empire.COMMERCES[k].n, k])
	match t:
		"entrepot": return _sites().map(_site)
		"vol": return [["qg", "le QG", "planque"]] if Empire.abri() and Empire.total(V().drogue) > 300 else []
		"police": return _sites().map(_site) if Empire.V().enquete.x > 15.0 or V().fisc > 40 else []
		"menace", "rachat": return com
		"degrade", "crise": return com.filter(func(q): return Societes.C(q[0]).pb == "")
		"garage": return Garages.G.keys().filter(func(k): return Garages.a_moi(k) and Garages.dedans(k).size() > 0).map(func(k): return [k, Garages.nom(k), k])
		"boite", "otages": return Nuits.L.keys().filter(func(k): return Nuits.a_moi(k) and Nuits.ouvert(k) and Nuits.ce_soir(k).size() >= (1 if t == "boite" else 2) and (t == "boite" or k == "rubis")).map(func(k): return [k, Nuits.L[k].n, "rubis" if k == "rubis" else "casino"])
		"disparu": return Salaries.L().keys().filter(func(i): return Empire.COMMERCES.has(Salaries.L()[i].ou) and Salaries.de(Salaries.L()[i].ou).size() >= 2).map(func(i): return [i, Salaries.L()[i].n, ""])
		"conflit": return com.filter(func(q): return Salaries.de(q[0]).size() >= 2) if C.size() >= 2 else []
	return []
## la bande qui a le plus de raisons de nous en vouloir ; "" : aucune n'ose
static func qui() -> String:
	var b := ""; var m := 14.0
	for g in Bandes.GANGS: var x: float = Bandes.etat(g).haine * (0.4 + 0.6 * Rivaux.force(g)); if not Bandes.treve(g) and x > m: m = x; b = g
	return b
static func protege() -> bool:      # pas pendant un gros braquage, l'histoire, la prison ou une autre attaque
	return V().prison != null or V().attaque != null or Operation.en_cours() and (Operation.histoire() != "" or Operation.id().begins_with("b_")) or calme.is_valid() and not calme.call()
static func ecart() -> float: return ECART[int(S().freq)] * clampf(1.45 - 0.035 * Adjoint.affaires(), 0.7, 1.4)
static func heure() -> void:
	if Reseau.role == "invite" or E() or int(S().freq) < 1: return
	if int(V().jour) < DEBUT or Adjoint.affaires() < PEU or Empire.temps() - float(S().der) < ecart() or protege() or randf() > 0.16: return
	var g := qui(); var L := []
	for t in T:
		if t == "recup" or T[t][3] and g == "": continue
		if S().hist and S().hist[0][1] == T[t][0]: continue      # pas deux fois la même de suite
		for q in cibles(t): L.append([t, q])
	if L.is_empty(): return
	var Q := {}; for x in L: Q[x[0]] = 1
	var t: String = Q.keys()[randi() % Q.size()]; var M := L.filter(func(x): return x[0] == t); lancer(t, M[randi() % M.size()][1], g)
static func lancer(t: String, q: Array, g := "") -> void:
	var D: Array = T[t]; var ga := g if D[3] else ""; var sev: int = clampi(int(D[2]) - (1 if Progression.palier() < 1 else 0), 1, 3); var nb := 0 if ga == "" else sev + 1 + int(Progression.palier() >= 3)
	var ou: String = q[2] if q[2] else str(Rivaux.F[ga].lieu if ga else "planque"); V().alerte = {"t": t, "k": q[0], "n": q[1], "ou": ou, "g": ga, "sev": sev, "deb": Empire.temps(), "fin": Empire.temps() + DUREE, "nb": nb, "reste": nb, "fait": 0, "mode": "", "res": 0.0, "par": ""}
	if t == "disparu" and Salaries.L().has(q[0]): Salaries.L()[q[0]].ou0 = Salaries.L()[q[0]].ou; Salaries.L()[q[0]].ou = "ailleurs"
	var mots: String = D[1] % q[1] if "%s" in D[1] else D[1]
	if Adjoint.la(): Adjoint.dire(mots, "bad", null, not S().auto)
	else: Empire.dire(D[0], mots, "bad")
	if S().auto and Adjoint.la() and t != "recup": envoyer("adj")
	Campagne.garder()

# ───── répondre
static func prix(m: String) -> float:
	if E().is_empty(): return 0.0
	var a := E(); var p := 1.0 + Progression.palier(); return roundf({"pnj": 900.0 * a.sev * p, "nego": 1700.0 * a.sev * p * (1.0 + (Bandes.etat(a.g).haine / 100.0 if a.g else 0.3))}.get(m, 0.0) / 100.0) * 100.0
static func renfort() -> float:      # ce que l'endroit a prévu pour se défendre
	var a := E(); var k := str(a.k); if Empire.COMMERCES.has(k): return 0.04 * Societes.n_am(k, "cond") + (0.08 if Societes.resp(k) else 0.0) + 0.02 * int(Societes.C(k).niv)
	if Nuits.L.has(k): return 0.07 * int(Nuits.N(k).get("secu", 0))
	return 0.05 * Palier.niv() if k in Usine.SITES else 0.0
static func chance(m: String) -> float:
	var a := E(); var x := 0.38 + 0.36 * Adjoint.talent() if m == "adj" else 0.56 + (0.10 if Campagne.engages().size() >= 2 else 0.0)
	return clampf(x + 0.04 * Progression.palier() + renfort() - 0.13 * (int(a.sev) - 1), 0.10, 0.95)
static func peut(m: String) -> bool:
	if E().is_empty() or E().mode in ["adj", "pnj"]: return false
	match m:
		"adj": return Adjoint.la()
		"pnj": return Empire.peut(prix("pnj"))
		"nego": return T[E().t][4] and Empire.peut(prix("nego"))
	return true
static func y_aller() -> void: if E(): E().mode = "moi"; E().par = Reglages.pseudo(); Campagne.garder()
static func envoyer(m: String) -> bool:
	if not peut(m) or m == "pnj" and not Empire.payer(prix("pnj"), false, "sale") and not Empire.payer(prix("pnj")): return false
	var a := E(); a.mode = m; a.par = Reglages.pseudo(); a.res = Empire.temps() + (1.0 if m == "adj" else 0.5); a.ch = chance(m); a.fin = maxf(float(a.fin), float(a.res) + 0.5)
	Empire.dire(T[a.t][0], "%s part sur place. Réponse dans %d minutes." % [Adjoint.nom() if m == "adj" else "Une équipe", minutes(float(a.res) - Empire.temps())]); Campagne.garder(); return true
static func negocier() -> bool:
	var x := prix("nego"); if not peut("nego") or not Empire.payer(x, false, "sale") and not Empire.payer(x): return false
	var a := E(); if a.t == "disparu": _revient(a, 6.0)
	if a.g: Bandes.hair(a.g, -6.0); Rivaux.E(a.g).argent = minf(Rivaux.F[a.g].argent, float(Rivaux.E(a.g).argent) + x); _terrain(a, -3.0)
	_fin("Réglé à l’amiable pour %s. Ils savent maintenant qu’on paie." % Campagne.eur(x), true); return true
static func ignorer() -> void: if E(): _rate(1.0, "Personne n’y est allé")
## regardé sans arrêt chez l'hôte, en ville comme au QG
static func verifier() -> void:
	if Reseau.role == "invite" or E().is_empty(): return
	var a := E(); var t := Empire.temps()
	if a.mode in ["adj", "pnj"]:
		if t < float(a.res): return
		if randf() < float(a.get("ch", 0.5)): reussir(false)
		else: _rate(0.55, "%s n’a pas suffi" % (Adjoint.nom() if a.mode == "adj" else "L’équipe"))
	elif t >= float(a.fin): _rate(1.0, "Trop tard")
static func un_de_moins() -> void: var a := E(); if a: a.reste = maxi(0, int(a.reste) - 1); _voir()
static func geste() -> void: var a := E(); if a: a.fait = int(a.fait) + 1; _voir()
static func _voir() -> void: if int(E().reste) <= 0 and int(E().fait) >= gestes().size(): reussir(true)

# ───── la suite
static func _terrain(a: Dictionary, x: float) -> void: var q := Ville.quartier_de(a.ou) if Ville.LIEUX.has(a.ou) else ""; if q and Territoire.T().has(q): Territoire.gagner(q, x)
static func _revient(a: Dictionary, x: float) -> void:
	if not Salaries.L().has(a.k): return
	var q: Dictionary = Salaries.L()[a.k]; q.ou = q.get("ou0", ""); q.erase("ou0"); if q.ou and Salaries.libre(q.ou) < 0: q.ou = ""
	q.loy = clampf(q.loy + x, 5.0, 100.0)
static func reussir(moi: bool) -> void:
	var a := E(); if a.is_empty(): return
	var x := 1.0 if moi else 0.4; if a.g: Bandes.hair(a.g, -8.0 if moi else 4.0); Rivaux.E(a.g).force = maxf(8.0, float(Rivaux.E(a.g).force) - 6.0 * x)
	_terrain(a, 7.0 * x); Progression.gang(22.0 * a.sev * x); var k := str(a.k)
	if Empire.COMMERCES.has(k): Salaries.moral(k, 8.0 * x); Societes.C(k).rep = minf(100.0, Societes.C(k).rep + 5.0 * x)
	if Nuits.L.has(k): for id in Nuits.gens(k): Nuits.bouger(k, id, 7.0 * x)
	if a.t == "disparu": _revient(a, 18.0 * x)
	if a.t == "recup": _rendre(); return
	_fin(("Tu y es allé, et ça se saura : plus de respect, une équipe soudée." if moi else "%s a réglé l’affaire. Rien de perdu." % (Adjoint.nom() if a.mode == "adj" else "L’équipe")), true)
static func _rate(part: float, mot: String) -> void:
	var a := E(); if a.is_empty(): return
	var L := []; var k := str(a.k); var pris := {"g": a.g, "cash": 0.0, "d": {}, "fin": Empire.temps() + 36.0}
	match a.t:
		"entrepot", "vol", "police":
			var R := Usine.stk(k); var p: float = {"entrepot": 0.24, "vol": 0.12, "police": 0.16}[a.t] * part; var n := 0.0
			for d in R.keys(): var pur: float = R[d].pur; var q := Empire.retirer(R, d, R[d].g * p); n += q; pris.d[d] = [q, pur]
			L.append("%d doses perdues" % int(n)); if a.t == "police": Empire.dossier(4.0 * part, "Des caisses saisies : " + str(a.n)); pris.d = {}
		"menace", "degrade":
			var c := Societes.C(k); c.pb = "degats"; c.rep = maxf(3.0, c.rep - 11.0 * part); L.append("des locaux abîmés"); if a.t == "menace": pris.cash = roundf(c.caisse * 0.6 * part); c.caisse -= pris.cash; if pris.cash >= 1: L.append("%s pris dans la caisse" % Campagne.eur(pris.cash))
			Salaries.moral(k, -7.0 * part)
		"garage":
			var x := roundf(minf(1500.0 * a.sev * (1.0 + Progression.palier()) * part, 0.08 * (Comptes.a_sale() + Comptes.a_propre()))); if x > 0 and Empire.payer(x): L.append("%s de réparations" % Campagne.eur(x))
		"boite", "otages":
			var N := Nuits.N(k); N.ferme = int(V().jour) + (1 if a.t == "otages" and part > 0.8 else 0); pris.cash = roundf(float(N.caisse) * 0.5 * part); N.caisse = float(N.caisse) - pris.cash; L.append("fermé cette nuit" if N.ferme == int(V().jour) else "fermé deux nuits"); if pris.cash >= 1: L.append("%s envolés" % Campagne.eur(pris.cash))
			for id in Nuits.gens(k): Nuits.bouger(k, id, (-14.0 if a.t == "otages" else -6.0) * part)
		"disparu": if Salaries.L().has(k): Salaries.L()[k].rev = Empire.temps() + 60.0 * part; L.append("absent encore %d jours" % ceili(60.0 * part / 24.0))
		"conflit":
			for x in Societes.a_moi(): Salaries.moral(x, -12.0 * part if x == k else -4.0 * part)
			L.append("deux équipes démotivées")
		"rachat": var c := Societes.C(k); c.rep = maxf(3.0, c.rep - 13.0 * part); c.cli = maxf(0.05, c.cli - 0.18 * part); L.append("des clients en moins")
		"crise": var c := Societes.C(k); c.stock *= 1.0 - 0.7 * part; c.pb = "panne"; L.append("la marchandise perdue")
	if a.g: _terrain(a, -8.0 * part); Bandes.hair(a.g, -5.0)      # ils ont eu ce qu'ils voulaient
	if a.g and (pris.cash >= 300 or pris.d.values().any(func(q): return q[0] >= 20)): S().recup = pris
	_fin("%s : %s." % [mot, ", ".join(L) if L else "rien de grave"], false)
static func _fin(t: String, bien: bool) -> void:
	var a := E(); V().alerte = null; S().der = Empire.temps(); S().hist.push_front([int(V().jour), T[a.t][0], "%s. %s" % [(str(a.n).left(1)).to_upper() + str(a.n).substr(1), t], bien]); if S().hist.size() > 12: S().hist.resize(12)
	Empire.dire(T[a.t][0], t, "or" if bien else "bad"); if S().recup is Dictionary and not bien and Adjoint.la(): Adjoint.dire("On sait où ils ont mis nos affaires. Dis un mot et on va les reprendre, avant qu’ils les vendent.", "", {"q": "recup", "k": ""})
	Campagne.garder()
## aller reprendre ce qui a été volé : la même mécanique, devant chez eux
static func peut_reprendre() -> bool: return E().is_empty() and S().recup is Dictionary and Empire.temps() < float(S().recup.fin)
static func reprendre() -> bool:
	if not peut_reprendre(): return false
	var g: String = S().recup.g; lancer("recup", ["", "Nos caisses", Rivaux.F[g].lieu], g); y_aller(); return true
static func _rendre() -> void:
	var r = S().recup; S().recup = null; if not r is Dictionary: _fin("Il n’y avait plus rien.", true); return
	var n := 0.0; for d in r.d: var q := minf(float(r.d[d][0]) * 0.8, Empire.place()); if q > 0: Empire.melanger(V().drogue, d, q, float(r.d[d][1])); n += q
	var c := roundf(float(r.cash) * 0.8); if c > 0: Empire.sale(c)
	_fin("On a repris %s." % " et ".join([("%d doses" % int(n)) if n >= 1 else "", Campagne.eur(c) if c > 0 else ""].filter(func(x): return x != "")), true)
static func matin() -> void:
	for id in Salaries.L().keys():      # ceux qu'on n'a pas été chercher finissent par revenir
		var q: Dictionary = Salaries.L()[id]; if q.ou == "ailleurs" and (E().is_empty() or str(E().k) != id) and Empire.temps() >= float(q.get("rev", 0.0)): _revient({"k": id}, -16.0); Empire.dire(q.n, "De retour. Pas très bavard sur ce qui s’est passé.")
	if S().recup is Dictionary and Empire.temps() > float(S().recup.fin): S().recup = null
static func resume(r: Dictionary) -> void:
	if E(): r.chaud.push_front("%s : %s, encore %d minutes" % [T[E().t][0], E().n, reste()])
	if peut_reprendre(): r.ce_soir.push_front("Reprendre ce que « %s » nous ont volé" % Bandes.GANGS[S().recup.g].n)
