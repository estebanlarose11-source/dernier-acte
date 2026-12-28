class_name Usine extends RefCounted
## L'usine à drogue et sa petite sœur, l'installation du studio : les règles, sans rien d'affiché. Tous les nombres sont en tête.
## « labo » : deux bacs et une table chez toi, peu de place. « usine » : le grand atelier à acheter, un côté par marchandise, avec des employés.
## L'état est dans Campagne.C.ville (labo, usine), commun au gang. Les recettes n'existent pas : on achète des fournitures, on fait des gestes, on attend.
const PRIX := 48000
const LABO := 350.0
const ORDRE := ["herbe", "cocaine", "ecstasy"]
const COTES := {   # nom, métier, matière première, prix d'une unité, durée (heures), prix des trois niveaux, ce que chaque niveau peut faire (bacs, ou doses par lot), au studio
	"herbe": {"n": "Le côté cannabis", "poste": "Jardinier", "mat": "plants", "prix": 45.0, "h": 8.0, "niv": [0, 14000, 42000], "cap": [0, 8, 14, 20], "labo": 2, "etapes": ["Couper", "Effeuiller", "Peser"]},
	"cocaine": {"n": "Le côté cocaïne", "poste": "Chimiste", "mat": "g de pâte", "prix": 20.0, "h": 3.0, "niv": [18000, 40000, 95000], "cap": [0, 80, 180, 400], "labo": 15, "etapes": ["Doser", "Mélanger", "Presser"]},
	"ecstasy": {"n": "La machine à cachets", "poste": "Mécano", "mat": "doses de poudre", "prix": 2.2, "h": 1.0, "niv": [12000, 32000, 78000], "cap": [0, 250, 600, 1500], "labo": 30, "etapes": ["Remplir", "Régler", "Lancer"]}}
const BAC := 34.0              # grammes par plant
const SOIF := 0.14             # eau perdue par heure
const RESERVE := [[0, 3000], [16000, 12000], [60000, 40000]]
const RES_LABO := 120
const FILTRE := [[0, 1.0], [9000, 0.55], [30000, 0.25]]
const PLACES := [2, 4, 7]      # employés, selon la réserve
const POSTES := {"herbe": "Jardinier", "cocaine": "Chimiste", "ecstasy": "Mécano", "garde": "Gardien"}
const NOMS := {false: ["Karim", "Loïc", "Marcel", "Yanis", "Bruno", "Sofiane", "Gaël", "Mamadou", "Tony", "Rémi", "Vasile", "Enzo"], true: ["Nadia", "Sandrine", "Aïssa", "Clara", "Mireille", "Inès", "Jo", "Lucie", "Salima", "Vera"]}
const TRAITS := {"droit": ["Droit dans ses bottes", 0.95], "bavard": ["Parle un peu trop", 0.7], "joueur": ["Des dettes de jeu", 0.35], "famille": ["Deux enfants à nourrir", 0.75], "ancien": ["Sort de prison, comme toi", 0.8], "ambitieux": ["Veut ta place, un jour", 0.5], "discret": ["Ne dit jamais un mot", 0.9]}

static func neuf() -> Dictionary: return {"a_moi": false, "herbe": 1, "cocaine": 0, "ecstasy": 0, "reserve": 0, "filtre": 0, "mat": {"herbe": 0.0, "cocaine": 0.0, "ecstasy": 0.0}, "bacs": {}, "lots": {}, "stock": {}, "gens": {}, "affaire": null, "odeur": 0.0, "fait": 0.0, "ou": "", "num": 0}
## « qg » : l'atelier du QG. Il grandit avec Domaine (« labo ») et range tout droit dans la réserve du gang.
const QG := {"herbe": [4, 8, 12, 16], "cocaine": [40, 90, 180, 320], "ecstasy": [60, 180, 420, 900]}
static func U(w: String) -> Dictionary: return Empire.V()[w]
static func a_moi(w := "usine") -> bool: return Empire.abri() if w == "qg" else bool(U(w).a_moi)
static func niv(w: String, d: String) -> int: return int(U(w)[d]) if w == "usine" else (Domaine.niv("labo") if w == "qg" else 1)
static func stk(w: String) -> Dictionary: return Empire.V().drogue if w == "qg" else U(w).stock
static func cap(w: String, d: String) -> int: return int(COTES[d].labo) if w == "labo" else int(QG[d][niv(w, d)]) if w == "qg" else int(COTES[d].cap[clampi(niv(w, d), 0, 3)])
static func reserve(w: String) -> int: return RES_LABO if w == "labo" else int(RESERVE[int(U(w).reserve)][1])
static func place(w: String) -> float: return Empire.place() if w == "qg" else maxf(0.0, reserve(w) - Empire.total(U(w).stock))

# ───── acheter et agrandir
static func acheter() -> bool:
	if a_moi() or not Empire.payer(PRIX, true): return false
	U("usine").a_moi = true; Empire.dire("L’usine est à toi", "Le côté cannabis est prêt. Le reste s’installe quand tu veux."); Campagne.garder(); return true
static func installer(k: String) -> bool:   # la petite installation, dans un logement
	var L := U("labo"); if L.a_moi and L.ou == k or not Empire.payer(LABO, false, "sale"): return false
	L.a_moi = true; L.ou = k; L.bacs = {}; L.lots = {}; Campagne.garder(); return true
static func prix_niv(d: String) -> float: var n: int = U("usine")[d]; return float(COTES[d].niv[n]) if n < 3 else -1.0
static func agrandir(d: String) -> bool:
	var x := prix_niv(d); if x < 0 or not a_moi() or not Empire.payer(x, false, "sale"): return false
	U("usine")[d] = int(U("usine")[d]) + 1; Campagne.garder(); return true
static func prix_de(q: String) -> float: var T: Array = RESERVE if q == "reserve" else FILTRE; var n: int = U("usine")[q]; return float(T[n + 1][0]) if n + 1 < T.size() else -1.0
static func ameliorer(q: String) -> bool:
	var x := prix_de(q); if x < 0 or not a_moi() or not Empire.payer(x, false, "sale"): return false
	U("usine")[q] = int(U("usine")[q]) + 1; Campagne.garder(); return true
static func commander(w: String, d: String, n: float) -> bool:
	if not Empire.payer(roundf(n * COTES[d].prix * Territoire.fourniture()), false, "sale"): return false
	U(w).mat[d] = float(U(w).mat[d]) + n; Campagne.garder(); return true

# ───── le métier : on apprend chaque marchandise en la travaillant (par joueur, comme les spécialités)
static func metier(d: String, p = "") -> int: return Progression.niveau("m_" + d, p)
static func aisance(d: String, p = "") -> float: return (1.0 - 0.07 * (metier(d, p) - 1)) * (1.0 - 0.15 * Roles.force("chimiste", p))      # vitesse de l'aiguille
static func rendement(d: String, p = "") -> float: return (1.0 + 0.08 * (metier(d, p) - 1)) * (1.0 + 0.15 * Roles.force("chimiste", p))
static func purete(d: String, q: float, p = "") -> float: return clampf(0.32 + 0.38 * q + 0.055 * (metier(d, p) - 1), 0.15, 0.97)   # q : le soin, de 0 à 1

# ───── le cannabis : planter, arroser, attendre, couper
static func bacs(w: String) -> Dictionary: return U(w).bacs
static func libres(w: String) -> int: return maxi(0, cap(w, "herbe") - bacs(w).size())
static func planter(w: String, n := 99) -> int:
	var r := 0; var B := bacs(w)
	for i in cap(w, "herbe"):
		if r >= n or U(w).mat.herbe < 1.0: break
		if B.has(str(i)): continue
		B[str(i)] = {"t": 0.0, "eau": 1.0, "soin": 1.0}; U(w).mat.herbe -= 1.0; r += 1
	if r: Campagne.garder()
	return r
static func secs(w: String) -> int: return bacs(w).values().filter(func(b): return b.eau < 0.55 and b.t < 1.0).size()
static func arroser(w: String) -> int:
	var r := 0
	for b in bacs(w).values(): if b.eau < 0.95 and b.t < 1.0: b.eau = 1.0; r += 1
	return r
static func murs_(w: String) -> Array: return bacs(w).keys().filter(func(i): return bacs(w)[i].t >= 1.0)
static func recolter(w: String, q: float, p = "", tal := -1.0) -> float:   # q : la qualité du geste ; tal : un employé s'en occupe
	var n := 0.0; var s := 0.0; var B := bacs(w)
	for i in murs_(w):
		var g := BAC * (rendement("herbe", p) if tal < 0 else 0.85 + 0.12 * tal); if place(w) < n + g: break
		n += g; s += g * (purete("herbe", 0.6 * float(B[i].soin) + 0.4 * q, p) if tal < 0 else 0.40 + 0.11 * tal * float(B[i].soin)); B.erase(i)
	if n > 0:
		Empire.melanger(stk(w), "herbe", n, s / n); U(w).fait += n; Campagne.garder()
		if tal < 0: Conseils.compter("recolte")
	return n

# ───── la cocaïne et l'ecstasy : un lot à la fois, trois gestes, puis ça sèche ou ça tourne
static func lot(w: String, d: String) -> Dictionary: return U(w).lots.get(d, {})
static func peut_lancer(w: String, d: String) -> String:
	if cap(w, d) <= 0: return "Pas encore installé"
	if lot(w, d): return "Déjà en route" if lot(w, d).reste > 0 else "Le lot précédent attend"
	return "" if U(w).mat[d] >= 1.0 else "Il manque la matière première"
static func lancer(w: String, d: String, q: float, p = "", tal := -1.0) -> float:
	if peut_lancer(w, d) != "": return 0.0
	var n := minf(float(cap(w, d)), U(w).mat[d]); U(w).mat[d] -= n; U(w).lots[d] = {"g": n * (rendement(d, p) if tal < 0 else 0.9 + 0.08 * tal), "pur": purete(d, q, p) if tal < 0 else 0.42 + 0.13 * tal, "reste": COTES[d].h}; Campagne.garder(); return n
static func pret(w: String, d: String) -> bool: return not lot(w, d).is_empty() and lot(w, d).reste <= 0
static func ramasser(w: String, d: String) -> float:
	if not pret(w, d): return 0.0
	var l := lot(w, d); var n := minf(place(w), l.g); if n < 1.0: return 0.0
	Empire.melanger(stk(w), d, n, l.pur); l.g -= n; U(w).fait += n; if l.g < 1.0: U(w).lots.erase(d)
	Campagne.garder(); return n
## du stock vers le sac, ou vers la planque
static func charger(w: String, d: String, n: float, D: Dictionary) -> float:
	var S: Dictionary = U(w).stock; if not S.has(d): return 0.0
	var pur: float = S[d].pur; var r := Empire.retirer(S, d, n); Empire.melanger(D, d, r, pur); Campagne.garder(); return r
static func poser(w: String, d: String, D: Dictionary) -> float:
	if not D.has(d): return 0.0
	var pur: float = D[d].pur; var r := Empire.retirer(D, d, place(w)); Empire.melanger(U(w).stock, d, r, pur); Campagne.garder(); return r
const PORTEUR := 150.0
static func porter() -> bool:   # tout le stock à la planque, par un homme
	if not Empire.abri() or Empire.place() < 1.0 or Empire.total(U("usine").stock) < 1.0 or not Empire.payer(PORTEUR, false, "sale"): return false
	for d in U("usine").stock.keys(): charger("usine", d, Empire.place(), Empire.V().drogue)
	return true

# ───── les employés : un nom, un caractère, une mémoire
static func gens() -> Dictionary: return U("usine").gens
static func places() -> int: return PLACES[int(U("usine").reserve)]
static func candidats() -> Array:   # trois personnes par jour, les mêmes pour tout le gang
	var g := RandomNumberGenerator.new(); g.seed = hash("embauche %d" % int(Empire.V().jour)); var L := []; var T := TRAITS.keys(); var pris := gens().values().map(func(q): return q.n)
	for i in 3:
		var f := g.randf() < 0.45; var tal := 1 + int(g.randf() < 0.5) + int(g.randf() < 0.22); var id := "%d_%d" % [int(Empire.V().jour), i]; var tr: String = T[g.randi() % T.size()]
		var x := g.randi(); while NOMS[f][x % NOMS[f].size()] in pris and gens().size() + i < 9: x += 1
		pris.append(NOMS[f][x % NOMS[f].size()]); var q := {"n": NOMS[f][x % NOMS[f].size()], "mod": Allure.TETES[f][g.randi() % 9], "coul": Allure.ecrire([g.randi() % 16, g.randi() % 16, 0, 0, g.randi_range(3, 7), g.randi_range(3, 7)]), "poste": POSTES.keys()[g.randi() % 4], "tal": tal, "paye": 60.0 + 70.0 * tal + 10.0 * g.randi_range(-2, 2), "trait": tr, "moral": 62.0, "jour": int(Empire.V().jour), "retards": 0, "mem": "", "id": id}
		if not gens().has(id): L.append(q)
	return L
static func embaucher(q: Dictionary) -> bool:
	if gens().size() >= places() or gens().has(q.id) or not Empire.payer(q.paye * 3.0, false, "sale"): return false
	gens()[q.id] = q.duplicate(); Campagne.garder(); return true
static func humeur(q: Dictionary) -> String: return "Te suivrait en enfer" if q.moral > 85 else ("Content de travailler ici" if q.moral > 60 else ("Fait son travail" if q.moral > 40 else ("Fait la tête" if q.moral > 22 else "Prêt à te trahir")))
static func loyal(q: Dictionary) -> float: return clampf(float(q.moral) / 100.0 * 0.6 + float(TRAITS[q.trait][1]) * 0.4, 0, 1)
static func bouger(id: String, x: float, mot := "") -> void:
	var q: Dictionary = gens().get(id, {}); if q.is_empty(): return
	q.moral = clampf(q.moral + x, 0.0, 100.0); if mot: q.mem = mot
static func prime(id: String) -> bool:
	var q: Dictionary = gens()[id]; if not Empire.payer(q.paye * 2.0, false, "sale"): return false
	bouger(id, 18.0, "« Tu m’as donné une prime. Je m’en souviens. »"); Campagne.garder(); return true
static func virer(id: String) -> void:
	var q: Dictionary = gens()[id]; var fache: bool = loyal(q) < 0.45; gens().erase(id)
	for z in gens(): bouger(z, -4.0, "« %s est parti. On se demande qui sera le suivant. »" % q.n)
	if fache: U("usine").odeur = minf(100.0, U("usine").odeur + 22.0); Empire.dossier(6.0, "%s a parlé en partant" % q.n)
	Campagne.garder()
static func au_poste(k: String) -> Array: return gens().values().filter(func(q): return q.poste == k and not q.get("absent", false))
static func _tal(k: String) -> float: return float(au_poste(k).reduce(func(m, q): return maxf(m, q.tal * (0.7 + 0.3 * q.moral / 100.0)), 0.0))

# ───── le temps qui passe
static func heure() -> void:
	for w in ["labo", "usine", "qg"]:
		var X := U(w); if not a_moi(w): continue
		var actif := 0.0
		for b in X.bacs.values():
			if b.t >= 1.0: actif += 0.5; continue
			b.eau = maxf(0.0, b.eau - SOIF); actif += 1.0
			if b.eau > 0.0: b.t = minf(1.0, b.t + 1.0 / COTES.herbe.h)
			if b.eau < 0.3: b.soin = maxf(0.0, b.soin - 0.09)
		for d in X.lots: if X.lots[d].reste > 0: X.lots[d].reste = maxf(0.0, X.lots[d].reste - 1.0); actif += 2.0
		if w == "qg":   # tes hommes arrosent dès qu'ils sont logés à l'atelier ; plus haut, ils rentrent aussi la marchandise
			if niv(w, "herbe") >= 1: arroser(w)
			if niv(w, "herbe") >= 2: recolter(w, 0.0, "", 1.5)
			if niv(w, "herbe") >= 2: for d in ["cocaine", "ecstasy"]: ramasser(w, d)
			if actif > 0: Empire.chauffer(Ville.quartier_de("planque"), 0.05 * actif)
			continue
		if w == "labo": if X.ou != "" and actif > 0: Immo.mefier(X.ou, 0.22 * actif); continue
		_travail(); X.odeur = clampf(X.odeur + actif * 0.10 * FILTRE[int(X.filtre)][1] * Territoire.odeur() - 0.45 - 0.35 * _tal("garde"), 0.0, 100.0)
		if X.odeur >= 80.0 and randf() < 0.10: descente()
static func _travail() -> void:
	var h := _tal("herbe")
	if h > 0: arroser("usine"); recolter("usine", 0.0, "", h); planter("usine")
	for d in ["cocaine", "ecstasy"]:
		var t := _tal(d); if t <= 0: continue
		if pret("usine", d): ramasser("usine", d)
		if peut_lancer("usine", d) == "": lancer("usine", d, 0.0, "", t)
static func descente() -> void:
	var X := U("usine"); var part := 0.75 - 0.15 * _tal("garde"); var n := 0.0
	for d in X.stock.keys(): n += Empire.retirer(X.stock, d, X.stock[d].g * part)
	X.lots = {}; X.odeur = 25.0; for i in X.bacs.keys(): if randf() < part: X.bacs.erase(i)
	Empire.V().casier += 1; Empire.dossier(10.0, "La descente à l’usine"); Empire.dire("Descente à l’usine", "%d doses saisies, des bacs arrachés. Des filtres ou un gardien l’auraient évité." % int(n), "bad")
static func matin() -> void:
	if not a_moi(): return
	var X := U("usine"); var G := gens(); var du := 0.0; for q in G.values(): du += roundf(q.paye * Territoire.salaires() * Domaine.salaires())
	if du > 0:
		if Campagne.C.argent >= du:
			Campagne.C.argent -= du; for id in G: G[id].retards = 0; bouger(id, 3.0 if G[id].moral < 78 else 0.0)
		else:
			Empire.dire("L’usine", "Pas de quoi payer les employés ce matin (%s). Ils n’oublieront pas." % Campagne.eur(du), "bad")
			for id in G: G[id].retards += 1; bouger(id, -16.0 - 5.0 * G[id].retards, "« Tu ne m’as pas payé, %s. »" % ("hier" if G[id].retards == 1 else "%d jours de suite" % G[id].retards))
	if X.affaire != null and int(X.affaire.jour) + 2 <= int(Empire.V().jour): trancher("rien")
	for id in G.keys():
		var q: Dictionary = G[id]; if X.affaire != null: break
		if q.retards >= 3 and q.moral < 20: G.erase(id); Empire.dire("L’usine", "%s est parti sans dire au revoir." % q.n, "bad"); continue
		var r := 1.0 - loyal(q)
		if randf() < r * r * 0.55:   # il a fait quelque chose : à toi de décider
			var k := "vol" if q.trait in ["joueur", "ambitieux", "famille"] or X.stock.is_empty() and randf() < 0.5 else "parle"; if X.stock.is_empty(): k = "parle"
			var x := 0.0
			if k == "vol": var d: String = X.stock.keys().pick_random(); x = roundf(minf(X.stock[d].g * 0.12, 250.0)); Empire.retirer(X.stock, d, x)
			else: Empire.dossier(5.0, "%s a parlé dans un bar" % q.n); X.odeur = minf(100.0, X.odeur + 12.0)
			X.affaire = {"id": id, "k": k, "x": x, "jour": int(Empire.V().jour)}; Empire.dire("L’usine", ("Il manque %d doses. Quelqu’un a vu %s." % [int(x), q.n]) if k == "vol" else "%s a trop parlé. Va lui demander des comptes." % q.n, "bad")
		elif q.moral > 70 and int(Empire.V().jour) - int(q.jour) >= 4 and q.tal < 3 and randf() < 0.18: q.tal += 1; q.paye += 60.0; bouger(id, 5.0, "« J’ai appris vite, non ? »"); Empire.dire("L’usine", "%s a progressé : meilleur, et un peu plus cher." % q.n)
## face à celui qui a trahi : pardonner, le faire payer, le renvoyer. Les autres regardent.
static func trancher(c: String) -> String:
	var X := U("usine"); var A = X.affaire; if A == null: return ""
	X.affaire = null; var id: String = A.id; if not gens().has(id): return ""
	var q: Dictionary = gens()[id]; var mot := ""
	match c:
		"pardon": bouger(id, 26.0 if q.trait != "ambitieux" else 4.0, "« Tu m’as pardonné. Je te dois tout. »" if q.trait != "ambitieux" else "« Il pardonne. Donc on peut recommencer. »"); mot = "Merci. Ça n’arrivera plus."; for z in gens(): if z != id: bouger(z, 2.0)
		"payer": Empire.sale(roundf(q.paye * 4.0)); bouger(id, -8.0, "« Tu m’as fait tout rembourser. »"); mot = "D’accord… voilà l’argent."; for z in gens(): if z != id: bouger(z, 1.0)
		"peur": bouger(id, -14.0, "« Je n’oublie pas ce que tu m’as dit. »"); q.peur = int(Empire.V().jour) + 6; mot = "Je… j’ai compris. J’ai compris !"; for z in gens(): if z != id: bouger(z, -5.0, "« J’ai vu comment tu lui as parlé. »")
		"virer": virer(id); mot = "Tu vas le regretter."
		_: bouger(id, -4.0, "« Il ne m’a rien dit. Il a peur de moi. »"); for z in gens(): bouger(z, -3.0)
	Campagne.garder(); return mot
static func resume(r: Dictionary) -> void:
	var L := U("labo"); var X := U("usine")
	for w in ["labo", "usine", "qg"]:
		if not a_moi(w): continue
		var n: String = {"labo": "Le studio", "qg": "Le QG"}.get(w, "L’usine"); if murs_(w): r.ce_soir.append("%s : %d plants à couper" % [n, murs_(w).size()])
		for d in ["cocaine", "ecstasy"]: if pret(w, d): r.ce_soir.append("%s : un lot de %s est prêt" % [n, Empire.DROGUES[d].n.to_lower()])
		if secs(w) and (w == "labo" or w == "qg" and niv(w, "herbe") < 1 or w == "usine" and _tal("herbe") <= 0): r.manque.append("%s : %d plants ont soif" % [n, secs(w)])
		if place(w) < 1: r.manque.append("%s : la réserve est pleine" % n)
	if X.a_moi and X.affaire != null and gens().has(X.affaire.id): r.chaud.append("%s t’attend à l’usine. Il faut qu’on parle" % gens()[X.affaire.id].n)
	if X.a_moi and X.odeur > 55: r.chaud.append("L’usine se sent dans tout le quartier")

# ───── dans la ville
const ILOT := [3, 13]
static func placer(v: Ville) -> void:
	if v.lieux.has("usine"): return
	var c := Ville.centre(ILOT[0], ILOT[1]); var o = null; var m := 1e9
	for z in v.bats:
		if z.genre != "entrepot" or z.get("lieu", "") != "": continue
		var e: float = (z.porte as Vector3).distance_squared_to(c); if e < m: m = e; o = z
	if o: o.lieu = "usine"; v.lieux.usine = o
