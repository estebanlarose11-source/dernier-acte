class_name Nuits extends RefCounted
## Les règles des deux affaires de nuit du gang : l'étage d'hôtel au-dessus du casino (des escortes) et le cabaret Le Rubis (la revue).
## Tout le monde est majeur, choisit de venir, garde sa part et repart quand il veut : c'est le moral qui fait tourner la maison. Rien d'autre que de la gestion n'est montré.
## Que des nombres ici : le décor est dans nocturne.gd, les gestes dans soir.gd, les menus dans pages_nuits.gd. L'état est commun au gang : Campagne.C.ville.nuits.
const L := {
	"hotel": {"n": "L’étage du Casino", "prix": 65000, "tarif": 780.0, "de": 20.0, "a": 6.0, "metier": ["Escorte", "Escorte"], "gerant": "Madame Irène", "gmod": "Meshy_Female_Irene", "gens": "escortes",
		"d": "Le dernier étage de l’hôtel, au-dessus des tables. Un salon, huit suites, un ascenseur privé. Des escortes y reçoivent les clients riches du casino."},
	"rubis": {"n": "Le Rubis", "prix": 42000, "tarif": 620.0, "de": 22.0, "a": 5.0, "metier": ["Danseuse", "Danseur"], "gerant": "Sandro", "gmod": "Meshy_Male_Sandro", "gens": "artistes",
		"d": "Un club de strip-tease à reprendre : une scène, des tables, un bar. La salle paie l’entrée, les verres et la revue."}}
## ce que disent les gérants (voix : tools/art/paroles.py)
const DIT := {
	"Sandro": {"bien": ["Ah, patron ! Belle nuit, hier. La salle était pleine à craquer.", "Patron ! Ça tourne tout seul, en ce moment. Je touche du bois."], "normal": ["Salut, patron. Rien de cassé, la maison tourne.", "Ah, te voilà. Tu veux boire quelque chose, ou on parle boulot ?"], "police": ["Patron, faut qu’on parle. La police tourne un peu trop autour d’ici."], "ferme": ["On est fermés, patron. Ils sont venus cette nuit, ils ont tout bouclé."], "vide": ["J’ai une scène, des lumières, et personne dessus. Il nous faut du monde, patron."],
		"coffre": ["Le coffre déborde, patron. Vide-le avant que quelqu’un d’autre y pense."], "part": ["Ta part ? Dis-moi combien tu prends. Je m’arrange avec les autres."], "part30": ["Trente. Ils vont t’adorer, patron."], "part40": ["Quarante, c’est correct. Personne ne dira rien."], "part50": ["Cinquante ? Bon… Mais ils vont râler, je te préviens."],
		"equipe": ["Tu veux voir qui ? Ils sont presque tous là, ce soir."], "mieux": ["On peut faire mieux, ici. Dis-moi par quoi on commence."], "fait": ["Ça, c’est une bonne idée. Je m’en occupe."], "pauvre": ["Avec quel argent, patron ?"], "pris": ["Et voilà. Compte, si tu veux. Moi, je t’ai jamais volé un billet."]},
	"Madame Irène": {"bien": ["Bonsoir. Très belle nuit, hier. Nos clients sont repartis ravis.", "Vous voilà. Tout est complet ce soir, comme vous aimez."], "normal": ["Bonsoir. Tout est calme à l’étage, et c’est très bien ainsi.", "Bonsoir. Installez-vous, je vous explique où nous en sommes."], "police": ["Il faut être prudents. Deux messieurs ont posé beaucoup de questions à la réception."], "ferme": ["L’étage est fermé. La police est passée. Il faudra patienter."], "vide": ["De belles suites, et personne pour y recevoir. Il faut recruter."],
		"coffre": ["Le coffre est plein. Je dormirais mieux si vous le vidiez."], "part": ["Votre part. Quel pourcentage souhaitez-vous garder ?"], "part30": ["Trente. C’est généreux, ils s’en souviendront."], "part40": ["Quarante, c’est un partage honnête."], "part50": ["Cinquante. Attendez-vous à des visages fermés."],
		"equipe": ["Avec qui voulez-vous parler ?"], "mieux": ["Quelques travaux ne feraient pas de mal. Par quoi commençons-nous ?"], "fait": ["Excellent choix. Je m’en charge."], "pauvre": ["Il faudrait d’abord en avoir les moyens."], "pris": ["Tout y est, au billet près."]}}
const AM := {   # prix des niveaux ; ce que ça change
	"deco": ["Le décor", "Les clients paient plus, et plus de monde peut travailler ici", [0, 12000, 38000], [1.0, 1.35, 1.8]],
	"secu": ["La sécurité", "Moins de clients pénibles, et le personnel se sent protégé", [0, 8000, 26000], [1.0, 0.5, 0.2]],
	"discr": ["La discrétion", "La police remarque moins ce qui se passe ici", [0, 9000, 30000], [1.0, 0.6, 0.3]]}
const PLACES := [3, 5, 8]
const PARTS := [0.3, 0.4, 0.5]            # la part du gang ; plus elle est grosse, moins on t'aime
const ENVIE := {0.3: 3.0, 0.4: 0.5, 0.5: -4.0}
const FOUILLE := 80.0                     # au-dessus, la police peut entrer
## l'aménagement du Rubis : [nom, prix, ce que c'est]. Une chose payée reste à toi : on en change quand on veut.
const AMEN := {
	"amb": ["L’ambiance", [["Rubis", 0, [Color(1.0, 0.10, 0.22), Color(1.0, 0.55, 0.30)]], ["Glace", 4000, [Color(0.15, 0.65, 1.0), Color(0.80, 0.92, 1.0)]], ["Ultraviolet", 4000, [Color(0.55, 0.15, 1.0), Color(1.0, 0.15, 0.70)]], ["Or", 6000, [Color(1.0, 0.62, 0.18), Color(1.0, 0.86, 0.60)]], ["Émeraude", 4000, [Color(0.05, 0.95, 0.50), Color(0.20, 0.75, 1.0)]]]],
	"plaf": ["Le plafond", [["Lignes", 0], ["Alvéoles", 6000], ["Anneaux", 8000], ["Pluie de lumière", 11000]]],
	"sol": ["Le sol", [["Résine noire", 0], ["Marbre", 5000], ["Dalles lumineuses", 12000]]],
	"plus": ["En plus", [["Mur d’eau", 6500], ["Cabine DJ", 7000], ["Lasers", 5000], ["Colonnes de bulles", 5500]]]}
const PRENOMS := {false: ["Adrien", "Malo", "Sacha", "Idris", "Ruben", "Noé", "Elio", "Dimitri"], true: ["Victoria", "Jade", "Salomé", "Inès", "Roxane", "Diane", "Mila", "Apolline", "Alma", "Carmen", "Lola", "Naomi"]}
const MODS := {false: ["Business_Male_02", "Male_Adult_05", "Business_Male_07", "Male_Adult_13"], true: ["Business_Female_01", "Business_Female_02", "Business_Female_04", "Female_Adult_05", "Female_Adult_08", "Female_Adult_11", "Female_Adult_01", "Female_Adult_04"]}
const RAISONS := ["Veut ouvrir son salon de thé", "Finance ses études de droit", "Préfère la nuit au bureau", "Met de côté pour une maison", "Vient d’un autre club, mal tenu", "Travaille à son compte depuis des années", "Aime la scène et l’argent, dans cet ordre", "Parle quatre langues"]

static func choix(q: String) -> int: return int(N("rubis").get("amen", {}).get(q, 0))
static func en_plus(i: int) -> bool: return N("rubis").get("amen", {}).get("plus", []).any(func(x): return int(x) == i)
static func paye(q: String, i: int) -> bool: return AMEN[q][1][i][1] == 0 or "%s%d" % [q, i] in N("rubis").amen.eu
static func amenager(q: String, i: int) -> bool:   # payer une fois, puis choisir librement
	var A: Dictionary = N("rubis").amen
	if not paye(q, i):
		if not Empire.payer(float(AMEN[q][1][i][1])): return false
		A.eu.append("%s%d" % [q, i])
	if q != "plus": A[q] = i
	elif en_plus(i): A.plus = A.plus.filter(func(x): return int(x) != i)
	else: A.plus.append(i)
	Campagne.garder(); return true
static func charme(k: String) -> float: return 1.0 + 0.03 * mini(10, N(k).get("amen", {}).get("eu", []).size()) if k == "rubis" else 1.0
static func neuf() -> Dictionary:
	var r := {}; for k in L: r[k] = {"a_moi": false, "deco": 0, "secu": 0, "discr": 0, "part": 0.4, "gens": {}, "caisse": 0.0, "regard": 0.0, "ferme": 0, "total": 0.0, "hier": 0.0, "nuit": 0.0, "affaire": null, "amen": {"amb": 0, "plaf": 0, "sol": 0, "plus": [], "eu": []}, "refus": [], "vols": [], "star": {}}
	return r
static func N(k: String) -> Dictionary: return Empire.V().nuits[k]
static func a_moi(k: String) -> bool: return N(k).a_moi
static func gens(k: String) -> Dictionary: return N(k).gens
static func places(k: String) -> int: return PLACES[int(N(k).deco)]
static func ouvert(k: String, h := -1.0) -> bool:
	if h < 0: h = Empire.V().heure
	return (h >= L[k].de or h < L[k].a) and int(N(k).ferme) <= int(Empire.V().jour)
static func present(q: Dictionary) -> bool: return int(q.get("repos", 0)) <= int(Empire.V().jour)
static func ce_soir(k: String) -> Array: return gens(k).keys().filter(func(i): return present(gens(k)[i]))
static func metier(k: String, q: Dictionary) -> String: return L[k].metier[0 if "Female" in str(q.mod) else 1]
static func prix(k: String) -> float: return L[k].prix * (0.85 if k == "rubis" and Conseils.dans("nuit") else 1.0)
static func acheter(k: String) -> bool:
	if a_moi(k) or not Empire.payer(prix(k), true): return false
	N(k).a_moi = true; Empire.dire(L[k].n, "C’est à nous. %s t’attend à l’intérieur. Et Nadia, dans ton téléphone, connaît du monde." % L[k].gerant); Campagne.garder(); return true
static func prix_de(k: String, q: String) -> float: var n := int(N(k)[q]); return float(AM[q][2][n + 1]) if n < 2 else -1.0
static func ameliorer(k: String, q: String) -> bool:
	var x := prix_de(k, q); if x < 0 or not Empire.payer(x): return false
	N(k)[q] = int(N(k)[q]) + 1; if q == "secu": for i in gens(k): bouger(k, i, 8.0)
	Campagne.garder(); return true
static func regler(k: String, x: float) -> void: N(k).part = x; Campagne.garder()

# ───── le personnel
static func candidats(k: String) -> Array:   # trois personnes par jour, les mêmes pour tout le gang
	var g := RandomNumberGenerator.new(); g.seed = hash("%s %d" % [k, int(Empire.V().jour)]); var r := []; var pris := gens(k).values().map(func(q): return q.n)
	for i in 3:
		var f := g.randf() < (0.72 if k == "hotel" else 0.88); var id := "%d_%d" % [int(Empire.V().jour), i]; var tal := 1 + int(g.randf() < 0.5) + int(g.randf() < 0.25); var T: Array = PRENOMS[f]; var x := g.randi() % T.size(); for z in T.size(): if T[x] in pris: x = (x + 1) % T.size()
		pris.append(T[x]); if not gens(k).has(id): r.append({"id": id, "n": T[x], "age": g.randi_range(24, 39), "mod": _modele(k, f, g), "tal": tal, "moral": 65.0, "gagne": 0.0, "repos": 0, "suite": 0, "mot": RAISONS[g.randi() % RAISONS.size()], "jour": int(Empire.V().jour)})
	return r
static func _modele(k: String, f: bool, g: RandomNumberGenerator) -> String: var T: Array = SCENE if k == "rubis" and f else MODS[f]; return T[g.randi() % T.size()]
const SCENE := ["Female_Adult_09", "Female_Adult_05", "Female_Adult_08", "Female_Adult_11", "Female_Adult_01", "Female_Adult_04", "Female_Adult_13", "Female_Adult_02"]
# ───── Nadia, la contact : une agence qui présente des femmes majeures cherchant une bonne maison. Elle ne décide pas pour elles : chacune regarde comment tu traites les tiens, puis dit oui ou non.
static func presentees(k: String) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = hash("nadia %s %d" % [k, int(Empire.V().jour) / 2]); var r := []; var pris := gens(k).values().map(func(q): return q.n)
	for i in 4:
		var id := "n%d_%d" % [int(Empire.V().jour) / 2, i]; var T: Array = PRENOMS[true]; var x := g.randi() % T.size(); for z in T.size(): if T[x] in pris: x = (x + 1) % T.size()
		pris.append(T[x]); var q := {"id": id, "n": T[x], "age": g.randi_range(24, 39), "mod": _modele(k, true, g), "tal": 1 + int(g.randf() < 0.7) + int(g.randf() < 0.5), "moral": 72.0, "gagne": 0.0, "repos": 0, "suite": 0, "mot": RAISONS[g.randi() % RAISONS.size()], "jour": int(Empire.V().jour)}; if not gens(k).has(id): r.append(q)
	return r
static func reputation(k: String) -> int:   # sur 100
	var X := N(k); var m := 60.0; if not gens(k).is_empty(): m = gens(k).values().reduce(func(a, q): return a + q.moral, 0.0) / gens(k).size()
	return int(clampf(m * 0.5 + 10.0 * int(X.deco) + 10.0 * int(X.secu) + (18.0 if X.part < 0.35 else (8.0 if X.part < 0.45 else -14.0)) - X.regard * 0.15, 0, 100))
static func en_vol(k: String) -> int: return 0 if k != "rubis" else N(k).vols.filter(func(v): return not Vols.star(v)).size()
static func exige(q: Dictionary) -> int: return [0, 25, 42, 62][q.tal]
static func commission(q: Dictionary) -> float: return 900.0 * q.tal
static func proposer(k: String, q: Dictionary) -> String:
	if not a_moi(k) or gens(k).size() + en_vol(k) >= places(k) or gens(k).has(q.id) or q.id in N(k).refus or Vols.de(q.id): return ""
	if reputation(k) < exige(q): N(k).refus.append(q.id); while N(k).refus.size() > 12: N(k).refus.pop_front()
	else:
		if not Empire.payer(commission(q), false, "sale"): return "« Reviens avec de quoi payer. »"
		if k == "rubis": var v := Vols.reserver(q.duplicate()); return "« %s signe : son contrat, son billet de retour. Elle arrive de %s à %s. Va la chercher à l’aéroport. »" % [q.n, v.de, Vols.heure_txt(v.h)]
		gens(k)[q.id] = q.duplicate(); Campagne.garder(); return "« %s dit oui. Elle commence ce soir. »" % q.n
	Campagne.garder(); return "« %s a dit non. Soigne ton équipe et ta maison, et on en reparle. »" % q.n
static func avance(q: Dictionary) -> float: return 400.0 * q.tal
static func accueillir(k: String, q: Dictionary) -> bool:
	if not a_moi(k) or gens(k).size() + en_vol(k) >= places(k) or gens(k).has(q.id) or not Empire.payer(avance(q), false, "sale"): return false
	gens(k)[q.id] = q.duplicate(); Campagne.garder(); return true
static func bouger(k: String, id: String, x: float) -> void: if gens(k).has(id): gens(k)[id].moral = clampf(gens(k)[id].moral + x, 0.0, 100.0)
static func humeur(q: Dictionary) -> String: return "Ne partirait pour rien au monde" if q.moral > 85 else ("Se plaît ici" if q.moral > 60 else ("Fait ses heures" if q.moral > 40 else ("Pense à partir" if q.moral > 20 else "Fait ses valises")))
static func prime(k: String, id: String) -> bool:
	if not gens(k).has(id) or not Empire.payer(500.0, false, "sale"): return false
	bouger(k, id, 12.0); return true
static func reposer(k: String, id: String) -> void: var q: Dictionary = gens(k)[id]; if present(q): q.repos = int(Empire.V().jour) + 1; q.suite = 0; bouger(k, id, 9.0); Campagne.garder()
static func partir(k: String, id: String) -> void:
	gens(k).erase(id); if N(k).affaire != null and N(k).affaire.id == id: N(k).affaire = null
	Campagne.garder()

# ───── les nuits
static func recette(k: String, q: Dictionary) -> float: return L[k].tarif * AM.deco[3][int(N(k).deco)] * (0.75 + 0.25 * q.tal) * (0.6 + q.moral / 250.0) * charme(k) * (float(Vols.vedette().get("x", 1.0)) if k == "rubis" else 1.0)   # ce que quelqu'un rapporte en une heure, avant partage
static func heure() -> void:
	Vols.heure()
	for k in L:
		var X := N(k); if not X.a_moi: continue
		var T := ce_soir(k); if not ouvert(k) or T.is_empty(): X.regard = maxf(0.0, X.regard - 1.6); continue
		for id in T:
			if X.affaire != null and X.affaire.id == id or randf() < 0.25: continue
			var q: Dictionary = gens(k)[id]; var x := roundf(recette(k, q) * randf_range(0.8, 1.2)); X.caisse += roundf(x * X.part); X.nuit += roundf(x * X.part); q.gagne += x - roundf(x * X.part)
		X.regard = clampf(X.regard + 0.32 * T.size() * AM.discr[3][int(X.discr)] * (1.4 if k == "hotel" else 1.0) - 0.3, 0.0, 100.0)
		if X.affaire == null and randf() < 0.07 * AM.secu[3][int(X.secu)]:
			var id: String = T[randi() % T.size()]; X.affaire = {"id": id, "jour": int(Empire.V().jour)}; Empire.dire(L[k].n, "Un client fait des histoires à %s. Quelqu’un doit y aller." % gens(k)[id].n, "bad")
		if X.regard >= FOUILLE and randf() < 0.12: descente(k)
static func descente(k: String) -> void:
	var X := N(k); var x: float = X.caisse; X.caisse = 0.0; X.regard = 25.0; X.ferme = int(Empire.V().jour) + 2; X.affaire = null; for i in gens(k): bouger(k, i, -8.0)
	Empire.dossier(5.0, "Descente : " + L[k].n); Empire.dire(L[k].n, "La police est entrée. Fermé deux jours%s." % (", et %s saisis" % Campagne.eur(x) if x >= 1 else ""), "bad")
static func matin() -> void:
	for k in L:
		var X := N(k); if not X.a_moi: continue
		if X.affaire != null: var id: String = X.affaire.id; X.affaire = null; if gens(k).has(id): bouger(k, id, -20.0); Empire.dire(L[k].n, "Personne n’est venu aider %s cette nuit. Ça ne s’oublie pas." % gens(k)[id].n, "bad")
		X.hier = X.nuit; X.total += X.nuit; X.nuit = 0.0
		for id in gens(k).keys():
			var q: Dictionary = gens(k)[id]; if not present(q) or int(X.ferme) > int(Empire.V().jour): continue
			q.suite += 1; bouger(k, id, ENVIE.get(snappedf(X.part, 0.1), 0.0) - (4.0 if q.suite > 5 else 0.0)); if q.moral < 14: partir(k, id); Empire.dire(L[k].n, "%s a rendu sa clé. Tu prenais trop, ou tu n’étais jamais là." % q.n, "bad")
		if k == "hotel" and not ce_soir(k).is_empty() and randf() < 0.05 * ce_soir(k).size(): Empire.dossier(-3.0); Empire.dire(L[k].n, "Un juge a trop parlé au salon cette nuit. L’enquête sur toi recule.", "ok")
static func vider(k: String) -> float:
	var x: float = N(k).caisse; if x < 1: return 0.0
	var n := Empire.sale(x); N(k).caisse = maxf(0.0, x - n); Progression.gain("recette", "", clampf(n / 4000.0, 0.0, 1.0)); Campagne.garder(); return n
## le client pénible : ferme, payer, ou lui rappeler qui il est
static func regler_client(k: String, c: String) -> String:
	var X := N(k); if X.affaire == null: return ""
	var id: String = X.affaire.id; var n: String = gens(k)[id].n if gens(k).has(id) else ""
	match c:
		"dehors": X.affaire = null; X.regard = minf(100.0, X.regard + 7.0); bouger(k, id, 16.0); return "Il descend sans se retourner. %s te remercie d’un signe" % n
		"payer":
			if not Empire.payer(300.0, false, "sale"): return "Tu n’as pas de quoi payer"
			X.affaire = null; bouger(k, id, 8.0); return "Il reprend son argent et s’en va. Sans bruit"
		"nom":
			if randf() < 0.65: X.affaire = null; bouger(k, id, 14.0); X.caisse += 900.0; return "Il pâlit, laisse 900 € et disparaît"
			X.affaire = null; X.regard = minf(100.0, X.regard + 16.0); bouger(k, id, 10.0); return "Il connaît du monde, lui aussi. La police va regarder par ici"
	return ""
static func ambiance(k: String) -> String: var x: float = N(k).regard; return "La police regarde ailleurs" if x < 25 else ("On en parle un peu en ville" if x < 55 else ("La police pose des questions" if x < FOUILLE else "Une descente se prépare"))
static func resume(r: Dictionary) -> void:
	for k in L:
		var X := N(k); if not X.a_moi: continue
		if X.caisse >= 500: r.ce_soir.append("%s : %s dans le coffre" % [L[k].n, Campagne.eur(X.caisse)])
		if gens(k).is_empty(): r.manque.append("%s : personne n’y travaille" % L[k].n)
		if X.affaire != null: r.chaud.append("%s : un client fait des histoires" % L[k].n)
		elif X.regard > 55: r.chaud.append("%s : la police pose des questions" % L[k].n)

# ───── dans la ville : Le Rubis, près du Néon
static func placer(v: Ville) -> void:
	if v.lieux.has("rubis") or not v.lieux.has("neon"): return
	var c: Vector3 = v.lieux.neon.porte; var o = null; var m := 1e9
	for z in v.bats:
		if z.get("lieu", "") != "" or z.has("salle") or not z.genre in ["appart", "boutique"] or z.nom != "": continue
		var e: float = (z.porte as Vector3).distance_squared_to(c); if e > 900.0 and e < m: m = e; o = z
	if o: o.lieu = "rubis"; v.lieux.rubis = o; v.enseigne(o, "LE RUBIS", "6a0c1c", (Basis(Vector3.UP, o.r).inverse() * (o.porte - o.p)).x, 3.9, 6.4, 1.0, 0.18)
