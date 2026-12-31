class_name Pourparlers
## Les otages et la négociation des petits lieux. Quand la police encercle un lieu où l’on tient au moins deux personnes, elle attend au lieu d’entrer.
## La tension monte (0 à 100) ; à 100, ou au premier coup de feu, c’est l’assaut. On parle à la capitaine Morel avec T. Que des règles, aucun affichage. L’hôte calcule.
const QUI := "Capitaine Morel"
const PATIENCE := {"souveraine": 170.0, "casinof": 160.0, "raffinerie": 165.0, "galerie": 150.0, "yacht": 150.0, "train": 120.0, "faubourg": 200.0, "agence": 180.0, "delorme": 170.0, "boreale": 155.0, "bijouterie": 140.0, "change": 130.0, "preteur": 130.0}   # secondes avant l’assaut si on ne fait rien
const PETIT := 85.0          # partout ailleurs
const TENU := ["sol", "suit"]
const DEUX := -32.0          # effet de chaque geste sur la tension
const TROIS := -26.0
const MEDECIN := -36.0
const PREUVE := -10.0
const RELACHE := -15.0
const PROMESSE := -30.0
const GAGE := 75.0           # secondes pour tenir une promesse
const ROUTE := 110.0         # secondes où la ruelle reste libre
const TIR := 18.0
const FUITE := 10.0
const BLESSE := 45.0

static func tenus(s: Casse) -> Array: return s.S.ot.filter(func(o): return o.st in TENU)
static func blesses(s: Casse) -> Array: return s.S.ot.filter(func(o): return o.st == "mort" and not o.get("vu", false))
static func voix(s: Casse) -> int:
	var m := 0
	for p in s.joueurs(): m = maxi(m, int(p.get("tal", {}).get("voix", 0)))
	return m
static func patience(s: Casse) -> float:
	var q: float = PATIENCE.get(s.S.lieu, PETIT); q *= clampf(0.70 + 0.07 * tenus(s).size(), 0.75, 1.25) * (1.0 + 0.08 * voix(s))
	return q / float(s.D.press)
static func bouge(s: Casse, x: float) -> void:
	if not s.S.talk: return
	s.tens = clampf(s.tens + x, 0.0, 100.0); s.S.tens = int(s.tens)
	if s.tens >= 100: rompre(s, "La capitaine n’attend plus : ils entrent")

## la police vient d’arriver : vrai si elle préfère parler
static func ouvrir(s: Casse) -> bool:
	if s is Grand and s.rival: return false      # une bande ne négocie pas
	var S := s.S; var n := tenus(s).size(); if n < 2: return false
	S.talk = true; S.vT = 1e9; s.tens = 10.0 + 14.0 * S.blesses_civ + (8.0 if S.stat.tirs else 0.0); S.tens = int(s.tens); S.sonne = S.t + 4.0; S.sonneOn = 0.0; S.malT = S.t + s.R(45, 75); S.fait.oN = n
	postes(s); s.dit("Pixel", "Ils encerclent tout, mais ils n’entrent pas : tu as des otages. Elle va appeler. Décroche.", 5)
	return true
## à côté de leurs voitures : ils visent, ils ne tirent pas
static func postes(s: Casse) -> void:
	var P := s.P; var z: float = float(Carte.d.get("deco", {}).get("zpol", 8.6)); var L := []
	for i in 3 + s.joueurs().size(): var c: Array = P.police1 if i % 2 == 0 else P.police2; L.append([float(c[0]) + (2.9 if (i % 4 < 2) == (i % 2 == 0) else -2.9), z - 0.9 * (i / 4) - 0.3 * (i % 3), "devant"])
	L.append([float(P.police3[0]), float(P.police3[2]), "ruelle"])
	for i in L.size():
		var q: Array = L[i]; s.S.pol.append({"id": s._id(), "t": "std", "k": s.L.arme, "st": "poste", "ou": q[2], "x": q[0], "y": 0.0, "z": q[1], "yaw": PI if q[2] == "devant" else float(P.police3[3]), "hp": 62.0, "hit": 0.0, "an": "aim", "w": 0.0, "mv": 0.0, "tt": 0.0, "tg": null, "cd": 1.0, "adv": 0.0, "nb": 0, "ac": "", "vx": s.pl.x, "vz": s.pl.z, "vt": 0.0})
static func rompre(s: Casse, why: String) -> void:
	var S := s.S; if not S.talk: return
	S.talk = false; S.sonneOn = 0.0; S.sonne = 1e9; S.gage = 0.0; S.route = 0; S.tens = 100; S.vT = S.t + 1.5; S.q = []
	if S.dlg != null: S.dlg = null; s.E("dlg", null)
	for q in S.pol: if q.st == "poste": q.st = "va"; q.w = s.R(0.3, 1.6)
	s.info(why, "bad"); s.dit(QUI, ["Vous ne me laissez plus le choix. À toutes les équipes : on entre.", "C’est fini pour les mots. On y va."][s.alea.randi() % 2], 4)

static func pas(s: Casse, dt: float) -> void:
	var S := s.S; if not S.talk: return
	var n := tenus(s).size()
	if n == 0: rompre(s, "Plus aucun otage : plus rien ne les retient"); return
	bouge(s, dt * 100.0 / patience(s)); if not S.talk: return
	if s.tens > 60 and s.fois("t60"): s.dit("Pixel", "Ça s’agite dehors. Rappelle-la, donne-lui quelque chose.", 4)
	if s.tens > 85 and s.fois("t85"): s.dit("Pixel", "Ils mettent les boucliers. C’est maintenant ou jamais !", 4)
	if S.sonneOn <= 0 and S.t > S.sonne: S.sonneOn = S.t + 25.0; S.sonne = 1e9; s.E("sonne")
	if S.sonneOn > 0 and S.t > S.sonneOn: S.sonneOn = 0.0; S.sonne = S.t + 40.0; s.info("Tu n’as pas décroché : la tension monte", "bad"); bouge(s, 12); if not S.talk: return
	if S.gage > 0 and S.t > S.gage:
		S.gage = 0.0; S.parole -= 2; s.info("Promesse non tenue : elle ne te croit plus", "bad"); s.dit(QUI, "Trois personnes, vous aviez dit. Je n’ai vu personne sortir.", 4); bouge(s, 30); if not S.talk: return
	if S.route > 0 and S.t > S.routeT: S.route = 0; S.fait.rt = S.t; s.info("La ruelle se referme", "bad"); s.dit(QUI, "Le temps est passé. La ruelle est de nouveau à nous.", 4); _ruelle(s, true)
	if S.t > S.malT and S.dlg == null and PATIENCE.has(S.lieu): S.malT = 1e9; _malaise(s)
	# celui de la ruelle : il laisse passer un otage devant soi, ou une route promise
	for q in S.pol:
		if q.st != "poste" or q.ou != "ruelle": continue
		for p in s.debout():
			if S.route == 0 and not bouclier(s, p) and s.ecart(p, q) < 15 and p.z < q.z + 3.4 and p.z > q.z - 4 and s.voit(s.oeil(q), s.oeil(p)): rompre(s, "Le policier de la ruelle t’a vu sortir"); return
static func _ruelle(s: Casse, la: bool) -> void:
	for q in s.S.pol: if q.get("ou", "") == "ruelle" and q.st == "poste": q.x = float(s.P.police3[0]) + (0.0 if la else 5.0 * signf(float(s.P.police3[0])))
static func _malaise(s: Casse) -> void:
	var S := s.S; var l := tenus(s).filter(func(o): return o.key == "" and o.st == "sol"); if l.size() < 2: return
	S.mal = l[s.alea.randi() % l.size()].id; var o := [["Le laisser sortir", "Un otage en moins, la tension retombe", "p_mal1"]]
	if S.secours > 0: o.append(["Le soigner", "Prend une trousse de secours", "p_mal2"])
	o.append(["Continuer", "Une chance sur deux qu’il s’effondre", "p_mal3"]); s.demander("tel", {"who": "Un otage", "txt": "Il respire mal, là… C’est son cœur. S’il vous plaît, faites quelque chose.", "o": o}); if S.dlg != null: S.dlg.def = o.size() - 1

# ───── le téléphone
static func telephone(s: Casse) -> bool:
	var S := s.S; if S.dlg != null: return false
	if S.t < S.negT: s.info("Elle parle à ses hommes : attends un peu", "warn"); return false
	S.sonneOn = 0.0; S.sonne = S.t + s.R(35, 50); S.negT = S.t + 14.0; var n := tenus(s).size(); var o := []
	if S.gage > 0 and n >= S.gageN - S.lib: o.append(["Tenir parole", "%d otage%s sorte%s" % [S.gageN - S.lib, "s" if S.gageN - S.lib > 1 else "", "nt" if S.gageN - S.lib > 1 else ""], "p_tenir"])
	if blesses(s).size(): o.append(["Laisser entrer un médecin", "Le blessé sort, la tension retombe beaucoup", "p_medecin"])
	if S.lib >= 2 and S.route == 0 and S.t - S.fait.get("rt", -99.0) > 30: o.append(["Exiger la ruelle libre", "%d %% de chances, sinon elle se fâche" % int(chance(s) * 100), "p_route"])
	if n >= 2 and S.gage <= 0: o.append(["Relâcher deux otages", "La tension retombe, elle te fait confiance", "p_deux"])
	if n >= 4 and S.gage <= 0 and S.parole >= 0: o.append(["Promettre trois otages", "Du calme tout de suite, à tenir vite", "p_promet"])
	if not S.fait.has("preuve"): o.append(["Lui faire entendre un otage", "Un peu de calme, une seule fois", "p_preuve"])
	o.append(["Menacer", "Une chance sur deux : elle recule, ou elle s’énerve", "p_menace"])
	s.demander("tel", {"who": QUI, "txt": REPLIQUES[mini(int(S.nAp), REPLIQUES.size() - 1)], "o": o.slice(0, 4)}); S.nAp += 1; return true
const REPLIQUES := [
	"Ici la capitaine Morel. Personne n’a encore fait de bêtise. Dites-moi comment vont les gens avec vous.",
	"Je tiens mes hommes, mais il me faut un geste. Donnez-moi quelqu’un.",
	"On me demande au-dessus pourquoi je ne suis pas encore entrée. Aidez-moi à répondre.",
	"Je vous écoute. Mais faites court, ils s’impatientent."]
static func chance(s: Casse) -> float: return clampf(0.30 + 0.15 * s.S.parole + 0.04 * voix(s) + (0.08 if s.opt.man == "menace" else 0.0), 0.05, 0.92)
static func liberer(s: Casse, n: int) -> int:   # les clients d’abord, le patron et le vigile en dernier
	var l := tenus(s).filter(func(o): return o.st == "sol"); l.sort_custom(func(a, b): return int(a.key != "") < int(b.key != "")); l = l.slice(0, n)
	for o in l: sortir(s, o)
	return l.size()
static func sortir(s: Casse, o: Dictionary) -> void:
	o.st = "sort"; o.att = false; o.suit = ""; o.tr = 0.0; s.S.lib += 1; s.E("libere", 1)
	if s.S.gage > 0 and s.S.lib >= s.S.gageN: s.S.gage = 0.0; s.S.parole += 2; s.info("Promesse tenue : elle te croit", "ok"); s.dit(QUI, "Vous avez tenu parole. Je m’en souviendrai.", 4); bouge(s, TROIS)
static func effet(s: Casse, f: String) -> void:
	var S := s.S; var pl := s.pl
	match f:
		"p_deux": liberer(s, 2); S.parole += 1; bouge(s, DEUX); s.dit(QUI, "Deux personnes dehors. Merci. Continuez comme ça.", 4); Progression.gain("nego", pl)
		"p_tenir": liberer(s, S.gageN - S.lib); Progression.gain("nego", pl)
		"p_medecin":
			for o in blesses(s): o.vu = true; o.st = "parti"
			S.parole += 1; bouge(s, MEDECIN); s.dit(QUI, "Le médecin l’a sorti. Il va s’en tirer. Vous avez bien fait.", 4); Progression.gain("nego", pl)
		"p_promet": S.gage = S.t + GAGE; S.gageN = S.lib + 3; bouge(s, PROMESSE); s.info("Promesse : 3 otages dehors avant %d secondes" % int(GAGE), "warn"); s.dit(QUI, "Trois personnes. Je regarde ma montre.", 4)
		"p_preuve": S.fait.preuve = 1; bouge(s, PREUVE); s.dit(QUI, "D’accord. Elle va bien. On respire, tous.", 4)
		"p_menace":
			if s.h() < 0.42 + (0.18 if s.opt.man == "menace" else 0.0) + 0.05 * voix(s): bouge(s, -22); s.dit(QUI, "Calmez-vous ! Je recule mes hommes. Regardez, ils reculent.", 4)
			else: S.parole -= 1; s.dit(QUI, "On ne me parle pas comme ça. Préparez-vous, derrière.", 4); bouge(s, 22)
		"p_route":
			if s.h() < chance(s):
				S.route = 2 if S.parole <= 1 and s.h() < 0.5 else 1; S.routeT = S.t + ROUTE; bouge(s, -15); _ruelle(s, false); s.info("La ruelle est libre pendant %d secondes" % int(ROUTE), "ok"); s.dit(QUI, "La ruelle est à vous. Deux minutes. Et vous laissez tout le monde derrière.", 4); Progression.gain("nego", pl, 1.0)
				if S.route == 2 and s.opt.get("hack", false): s._q_dit("Pixel", "Méfie-toi : je les entends à la radio, ils t’attendent au coin.", 5)
			else: S.fait.rt = S.t; s.dit(QUI, "Une route libre ? Pas après ce que j’ai vu ce soir.", 4); bouge(s, 9)
		"p_mal1": var o: Dictionary = S.ot[S.mal]; if o.st == "sol": sortir(s, o); S.parole += 1; bouge(s, -22); s.dit(QUI, "Il est avec nos médecins. Merci pour lui.", 4)
		"p_mal2": S.secours -= 1; S.parole += 1; bouge(s, -8); s.info("Il respire mieux", "ok")
		"p_mal3":
			var o: Dictionary = S.ot[S.mal]
			if s.h() < 0.5 and o.st == "sol": o.st = "mort"; o.an = "lie"; o.att = false; S.blesses_civ += 1; s.info("Il s’est effondré. Il lui faut un médecin.", "bad"); bouge(s, 28)
			else: s.info("Il tient le coup", "ok")

# ───── l’otage qu’on emmène avec soi
static func suivi(s: Casse, p: Dictionary) -> Dictionary:
	for o in s.S.ot: if o.st == "suit" and o.get("suit", "") == p.id: return o
	return {}
static func bouclier(s: Casse, p: Dictionary) -> bool: var o := suivi(s, p); return not o.is_empty() and s.ecart(o, p) < 3.0
static func suivre(s: Casse, o: Dictionary, dt: float) -> void:
	var p := s.joueur(str(o.suit))
	if p.is_empty() or p.pris or p.down > 0: o.st = "panique"; o.att = false; o.w = 1.5; o.suit = ""; return
	if s.vers(o, p, 4.4 if s.ecart(o, p) > 2.4 else 2.4, dt, 1.0): o.an = "panic"; o.yaw = float(p.yaw)
