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

static func neuf() -> Dictionary: return {"a_moi": false, "herbe": 1, "cocaine": 0, "ecstasy": 0, "reserve": 0, "filtre": 0, "mat": {"herbe": 0.0, "cocaine": 0.0, "ecstasy": 0.0, "g_geante": 0.0, "g_eclair": 0.0, "g_givree": 0.0, "g_royale": 0.0, "g_champi": 0.0}, "bacs": {}, "lots": {}, "stock": {}, "gens": {}, "affaire": null, "odeur": 0.0, "fait": 0.0, "ou": "", "num": 0}
## « qg » : l'atelier du QG. Il grandit avec Domaine (« labo ») et range tout droit dans la réserve du gang.
const QG := {"herbe": [4, 8, 12, 16], "cocaine": [40, 90, 180, 320], "ecstasy": [60, 180, 420, 900]}
## tous les endroits où l'on produit : le coin du studio, l'usine, le QG, puis le hangar et le siège (paliers 3 et 4 du QG, voir palier.gd). Aucun n'en remplace un autre.
const SITES := ["labo", "usine", "qg", "hangar", "siege"]
const NOMS_S := {"labo": "Le studio", "usine": "L’usine", "qg": "Le QG", "hangar": "Le hangar", "siege": "Le siège"}
const GRANDS := {"hangar": {"herbe": 32, "cocaine": 600, "ecstasy": 2200, "lignes": 3, "reserve": 90000, "tal": 2.0}, "siege": {"herbe": 48, "cocaine": 900, "ecstasy": 3600, "lignes": 4, "reserve": 220000, "tal": 2.8}}
const EN_GROS := 0.6           # le hangar et le siège achètent leur matière par camions entiers
static func cher(w: String) -> float: return Territoire.fourniture() * (EN_GROS if GRANDS.has(w) else 1.0)
static func U(w: String) -> Dictionary: return Empire.V()[w]
static func a_moi(w := "usine") -> bool: return Empire.abri() if w == "qg" else bool(U(w).a_moi)
static func niv(w: String, d: String) -> int: return int(U(w)[d]) if w == "usine" else (Domaine.niv("labo") if w == "qg" else (3 if GRANDS.has(w) else 1))
static func stk(w: String) -> Dictionary: return Empire.V().drogue if w == "qg" else U(w).stock
static func cap(w: String, k: String) -> int:
	var d := sorte(k); return int(COTES[d].labo) if w == "labo" else (mini(16, int(QG.herbe[niv(w, d)]) + Palier.pots_plus()) if d == "herbe" else int(QG[d][niv(w, d)] * Palier.qg_plus())) if w == "qg" else int(GRANDS[w][d]) if GRANDS.has(w) else int(COTES[d].cap[clampi(niv(w, d), 0, 3)])
static func reserve(w: String) -> int: return RES_LABO if w == "labo" else int(GRANDS[w].reserve) if GRANDS.has(w) else int(RESERVE[int(U(w).reserve)][1])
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
	if not Empire.payer(roundf(n * COTES[d].prix * cher(w)), false, "sale"): return false
	U(w).mat[d] = float(U(w).mat[d]) + n; Campagne.garder(); return true

# ───── le métier : on apprend chaque marchandise en la travaillant (par joueur, comme les spécialités)
static func metier(d: String, p = "") -> int: return Progression.niveau("m_" + d, p)
static func aisance(d: String, p = "") -> float: return (1.0 - 0.07 * (metier(d, p) - 1)) * (1.0 - 0.15 * Roles.force("chimiste", p))      # vitesse de l'aiguille
static func rendement(d: String, p = "") -> float: return (1.0 + 0.08 * (metier(d, p) - 1)) * (1.0 + 0.15 * Roles.force("chimiste", p))
static func purete(d: String, q: float, p = "") -> float: return clampf(0.32 + 0.38 * q + 0.055 * (metier(d, p) - 1), 0.15, 0.97)   # q : le soin, de 0 à 1

# ───── le cannabis : planter, arroser, attendre, couper
static func bacs(w: String) -> Dictionary: return U(w).bacs
static func libres(w: String) -> int: return maxi(0, cap(w, "herbe") - bacs(w).size())
static func graines(w: String, v: String) -> int: return int(U(w).mat.get(Souches.mat(v), 0.0))
static func en_stock(w: String) -> Array: return Souches.H.keys().filter(func(v): return graines(w, v) >= 1)      # les graines qu'on a ici
static func acheter_graines(w: String, v: String, n: int) -> bool:
	if not Souches.ouverte(v, metier("herbe")) or n < 1 or not Empire.payer(roundf(n * float(Souches.H[v][1]) * cher(w)), false, "sale"): return false
	U(w).mat[Souches.mat(v)] = float(U(w).mat.get(Souches.mat(v), 0.0)) + n; Campagne.garder(); return true
## une graine, dans ce pot-là. soin : comment elle a été plantée
static func semer(w: String, i: int, v: String, soin := 1.0) -> bool:
	if i < 0 or i >= cap(w, "herbe") or bacs(w).has(str(i)) or not Souches.H.has(v) or graines(w, v) < 1: return false
	U(w).mat[Souches.mat(v)] -= 1.0; bacs(w)[str(i)] = {"t": 0.0, "eau": 1.0, "soin": clampf(soin, 0.4, 1.0), "v": v}; Campagne.garder(); return true
static func pot_libre(w: String) -> int:
	for i in cap(w, "herbe"): if not bacs(w).has(str(i)): return i
	return -1
## les employés remplissent les pots vides avec ce qu'il y a (v vide : n'importe quelle graine)
static func planter(w: String, n := 99, v := "") -> int:
	var r := 0
	while r < n:
		var L := en_stock(w); var i := pot_libre(w); if i < 0 or L.is_empty() or v and not v in L: break
		semer(w, i, v if v else L[0]); r += 1
	return r
static func arroser_pot(w: String, i: int) -> bool:
	var b: Dictionary = bacs(w).get(str(i), {}); if b.is_empty() or b.t >= 1.0 or b.eau > 0.95: return false
	b.eau = 1.0; return true
static func pousse(b: Dictionary) -> float: return (1.0 - b.t) * float(Souches.H[Souches.de(b)][2])      # heures qui restent
static func secs(w: String) -> int: return bacs(w).values().filter(func(b): return b.eau < 0.55 and b.t < 1.0).size()
static func arroser(w: String) -> int:
	var r := 0
	for b in bacs(w).values(): if b.eau < 0.95 and b.t < 1.0: b.eau = 1.0; r += 1
	return r
static func murs_(w: String) -> Array: return bacs(w).keys().filter(func(i): return bacs(w)[i].t >= 1.0)
static func recolter(w: String, q: float, p = "", tal := -1.0) -> float:   # q : la qualité du geste ; tal : un employé s'en occupe
	var n := 0.0; var R := {}; var B := bacs(w); var libre := place(w)
	for i in murs_(w):
		var h: Array = Souches.H[Souches.de(B[i])]; var g := BAC * float(h[3]) * (rendement("herbe", p) if tal < 0 else 0.85 + 0.12 * tal); if libre < n + g: break
		var pu := clampf((purete("herbe", 0.6 * float(B[i].soin) + 0.4 * q, p) if tal < 0 else 0.40 + 0.11 * tal * float(B[i].soin)) + float(h[4]), 0.12, 0.99)
		var x: Array = R.get(h[7], [0.0, 0.0]); R[h[7]] = [x[0] + g, x[1] + g * pu]; n += g; B.erase(i)
	for d in R: Empire.melanger(stk(w), d, R[d][0], R[d][1] / R[d][0])
	if n > 0:
		U(w).fait += n; Campagne.garder()
		if tal < 0: Conseils.compter("recolte")
	return n

# ───── la cocaïne et l'ecstasy : plusieurs lots en parallèle, chacun avec ses trois étapes. On fait les gestes, on attend, on revient.
## Un lot est rangé sous « cocaine », « cocaine_2 »… : k est cette clé, sorte(k) la marchandise.
static func sorte(k: String) -> String: return k.get_slice("_", 0)
static func lignes(w: String, d: String) -> int: return 1 if w == "labo" else int(GRANDS[w].lignes) if GRANDS.has(w) else ([1, 1, 2, 3][niv(w, d)] + Palier.lignes_plus() if w == "qg" else mini(2, niv(w, d)))
static func cles(w: String, d: String) -> Array: return range(lignes(w, d)).map(func(i): return d if i == 0 else "%s_%d" % [d, i + 1])
static func lot(w: String, k: String) -> Dictionary: return U(w).lots.get(k, {})
static func lots_de(w: String, d: String) -> Array: return U(w).lots.keys().filter(func(k): return sorte(k) == d)
static func libre(w: String, d: String) -> String:   # la première ligne vide, ou ""
	for k in cles(w, d): if lot(w, k).is_empty(): return k
	return ""
static func peut_lancer(w: String, k: String) -> String:
	if cap(w, k) <= 0: return "Pas encore installé"
	if lot(w, k): return "Le lot précédent attend" if pret(w, k) else "Déjà en route"
	return "" if U(w).mat[sorte(k)] >= 1.0 else "Il manque la matière première"
static func _finir(l: Dictionary, d: String, q: float, p, tal: float) -> void:   # une étape de plus : la qualité est la moyenne des gestes
	l.qz = float(l.get("qz", 0.0)) + q; l.etp = int(l.get("etp", 0)) + 1; var G := Souches.gamme(d, l.get("v", "normale")); l.reste = float(Souches.ETAPES[d][mini(l.etp, Souches.NB) - 1][2]) * float(G[3]); l.att = 0
	l.pur = clampf((purete(d, l.qz / l.etp, p) if tal < 0 else 0.42 + 0.13 * tal) + float(G[2]) - float(l.get("mal", 0.0)), 0.12, 0.99)
## la première étape : la matière part dans le lot
static func lancer(w: String, k: String, q: float, p = "", tal := -1.0, v := "normale") -> float:
	if peut_lancer(w, k) != "": return 0.0
	var d := sorte(k); if not Souches.GAMMES[d].has(v): v = "normale"
	var n := minf(float(cap(w, d)), U(w).mat[d]); U(w).mat[d] -= n; var l := {"g": n * float(Souches.GAMMES[d][v][1]) * (rendement(d, p) if tal < 0 else 0.9 + 0.08 * tal), "v": v, "etp": 0, "qz": 0.0, "mal": 0.0, "att": 0}
	_finir(l, d, q, p, tal); U(w).lots[k] = l; Campagne.garder(); return n
static func etape(l: Dictionary) -> int: return int(l.get("etp", Souches.NB))       # un lot d'avant les étapes est fini dès que son attente l'est
static func a_la_main(w: String, k: String) -> bool: var l := lot(w, k); return not l.is_empty() and etape(l) < Souches.NB and l.reste <= 0
static func avancer(w: String, k: String, q: float, p = "", tal := -1.0) -> bool:
	if not a_la_main(w, k): return false
	_finir(lot(w, k), sorte(k), q, p, tal); Campagne.garder(); return true
static func pret(w: String, k: String) -> bool: return not lot(w, k).is_empty() and lot(w, k).reste <= 0 and etape(lot(w, k)) >= Souches.NB
static func ramasser(w: String, k: String) -> float:
	if not pret(w, k): return 0.0
	var l := lot(w, k); var n := minf(place(w), l.g); if n < 1.0: return 0.0
	Empire.melanger(stk(w), sorte(k), n, l.pur); l.g -= n; U(w).fait += n; if l.g < 1.0: U(w).lots.erase(k)
	Campagne.garder(); return n
## ce qu'il y a à faire de plus utile sur ces lignes : [quoi, clé]. quoi : ranger, etape, lancer, attend, manque, installer
static func a_faire(w: String, d: String) -> Array:
	if cap(w, d) <= 0: return ["installer", d]
	for k in lots_de(w, d): if pret(w, k): return ["ranger", k]
	for k in lots_de(w, d): if a_la_main(w, k): return ["etape", k]
	var l := libre(w, d); if l and U(w).mat[d] >= 1.0: return ["lancer", l]
	var m := ""; for k in lots_de(w, d): if m == "" or lot(w, k).reste < lot(w, m).reste: m = k
	return ["attend", m] if m else ["manque", d]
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
	for w in SITES:
		var X := U(w); if not a_moi(w): continue
		var actif := 0.0
		for b in X.bacs.values():
			if b.t >= 1.0: actif += 0.5; continue
			var h: Array = Souches.H[Souches.de(b)]; b.eau = maxf(0.0, b.eau - SOIF * float(h[5])); actif += 1.0
			if b.eau > 0.0: b.t = minf(1.0, b.t + 1.0 / float(h[2]))
			if b.eau < 0.3: b.soin = maxf(0.0, b.soin - 0.09)
		for l in X.lots.values():
			if l.reste > 0: l.reste = maxf(0.0, l.reste - 1.0); actif += 2.0
			elif etape(l) < Souches.NB:   # laissé en plan : il s'abîme petit à petit
				l.att = int(l.get("att", 0)) + 1; if l.att > Souches.OUBLI: l.mal = minf(0.25, float(l.get("mal", 0.0)) + 0.02); l.pur = maxf(0.12, l.pur - 0.02)
		if w == "qg":   # tes hommes arrosent dès qu'ils sont logés à l'atelier ; plus haut, ils rentrent aussi la marchandise
			if niv(w, "herbe") >= 1: arroser(w)
			if niv(w, "herbe") >= 2: recolter(w, 0.0, "", 1.5)
			if niv(w, "herbe") >= 2: for k in X.lots.keys(): ramasser(w, k)
			if Palier.niv() >= 2: _equipe_de(w, 1.6)
			if actif > 0: Empire.chauffer(Ville.quartier_de("planque"), 0.05 * actif)
			continue
		if w == "labo": if X.ou != "" and actif > 0: Immo.mefier(X.ou, 0.22 * actif); continue
		if GRANDS.has(w):
			if Palier.paye(w): _equipe_de(w, GRANDS[w].tal)
			if actif > 0: X.odeur = clampf(X.odeur + 0.02 * actif - 0.4, 0.0, 100.0)
			continue
		_travail(); X.odeur = clampf(X.odeur + actif * 0.10 * FILTRE[int(X.filtre)][1] * Territoire.odeur() - 0.45 - 0.35 * _tal("garde"), 0.0, 100.0)
		if X.odeur >= 80.0 and randf() < 0.10: descente()
static func _travail() -> void:
	var h := _tal("herbe")
	if h > 0: arroser("usine"); recolter("usine", 0.0, "", h); planter("usine")
	for d in ["cocaine", "ecstasy"]:
		var t := _tal(d); if t <= 0: continue
		_lignes("usine", d, t)
## une équipe complète : elle arrose, coupe, replante, et fait avancer tous les lots. Il reste à commander et à choisir
static func _equipe_de(w: String, tal: float) -> void:
	arroser(w); recolter(w, 0.0, "", tal); planter(w); for d in ["cocaine", "ecstasy"]: _lignes(w, d, tal)
static func _lignes(w: String, d: String, tal: float) -> void:
	for k in cles(w, d):
		if pret(w, k): ramasser(w, k)
		if a_la_main(w, k): avancer(w, k, 0.0, "", tal)
		elif peut_lancer(w, k) == "": lancer(w, k, 0.0, "", tal, U(w).get("gamme_" + d, "normale"))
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
	for w in SITES:
		if not a_moi(w): continue
		var n: String = NOMS_S[w]; if murs_(w): r.ce_soir.append("%s : %d plants à couper" % [n, murs_(w).size()])
		for k in U(w).lots:
			if pret(w, k): r.ce_soir.append("%s : un lot de %s est prêt" % [n, Empire.DROGUES[sorte(k)].n.to_lower()])
			elif a_la_main(w, k): r.ce_soir.append("%s : %s, il faut « %s »" % [n, Empire.DROGUES[sorte(k)].n.to_lower(), str(Souches.ETAPES[sorte(k)][etape(lot(w, k))][0]).to_lower()])
		if secs(w) and (w == "labo" or w == "qg" and niv(w, "herbe") < 1 or GRANDS.has(w) and not Palier.paye(w) or w == "usine" and _tal("herbe") <= 0): r.manque.append("%s : %d plants ont soif" % [n, secs(w)])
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
