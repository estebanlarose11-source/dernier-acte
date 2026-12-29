class_name Taule extends RefCounted
## La prison, côté règles : emploi du temps, colis, préparation, cachettes, ventes, fouilles, tensions, avocat. Aucun affichage (voir prison.gd).
## L'état est dans Empire.V().prison : il survit à une sauvegarde. Rien ne se mélange avec le stock de dehors.
signal evt(n: String, d: Variant)
const CACHETTES := {   # capacité en pochons, chance d'être trouvée, temps pour ranger
	"matelas": {"n": "Dans le matelas", "max": 24, "vu": 0.42, "dur": 1.6}, "lit": {"n": "Sous le lit", "max": 40, "vu": 0.60, "dur": 0.9},
	"grille": {"n": "Dans la grille d’aération", "max": 14, "vu": 0.10, "dur": 4.5}, "chasse": {"n": "Derrière les toilettes", "max": 10, "vu": 0.20, "dur": 3.0}}
const POCHE := 12          # pochons sur soi
const VOIES := {   # comment entre la marchandise : [nom, attente en heures, commission, risque de perte, texte]
	"ripou": ["Le surveillant Brac", 4.0, 0.35, 0.05, "Il glisse le colis sous ta porte. Cher, mais sûr."],
	"parloir": ["Le parloir", 7.0, 0.15, 0.16, "Une visite, une poignée de main un peu longue."],
	"mur": ["Par-dessus le mur", 5.0, 0.05, 0.30, "Un ami lance le sac dans la cour. À toi d’arriver le premier."]}
const LOTS := {"herbe": [40, 6.0], "cocaine": [12, 42.0], "ecstasy": [40, 7.0]}   # quantité d'un colis, prix d'achat à la dose
const PRIX := {"herbe": 34.0, "cocaine": 170.0, "ecstasy": 30.0}                  # un pochon, dedans : bien plus cher que dehors
const DOSE := {"herbe": 2.0, "cocaine": 0.8, "ecstasy": 2.0}                      # ce qu'il y a dans un pochon
## nom, modèle, goûts, argent par jour, caractère, cellule (voir Prison.centre)
const GARS := [
	["Momo", "Male_Adult_04", ["herbe"], 90, "calme", 7], ["Le Grand", "Male_Adult_10", ["herbe", "cocaine"], 220, "caïd", 22], ["Titi", "Male_Adult_13", ["ecstasy", "herbe"], 70, "nerveux", 10], ["Monsieur Paul", "Male_Adult_18", ["cocaine"], 420, "riche", 19],
	["Sacha", "Sports_Male_02", ["herbe"], 110, "calme", 21], ["Fennec", "Meshy_Male_Fennec", ["herbe", "ecstasy"], 100, "balance", 9], ["Le Belge", "Sports_Male_03", ["cocaine", "ecstasy"], 260, "calme", 24], ["Rocco", "Male_Adult_20", ["herbe"], 80, "caïd", 5],
	["Doc", "Business_Male_05", ["cocaine"], 340, "riche", 34], ["Petit Jean", "Male_Adult_11", ["herbe", "ecstasy"], 60, "nerveux", 36], ["Vlad", "Male_Adult_17", ["cocaine", "herbe"], 180, "caïd", 39], ["Nino", "Male_Adult_01", ["ecstasy"], 90, "balance", 49], ["Le Breton", "Male_Adult_08", ["herbe"], 130, "calme", 51],
	["Marco", "Male_Adult_02", ["herbe", "cocaine"], 150, "calme", 1], ["Gros Louis", "Male_Adult_05", ["herbe"], 120, "caïd", 3], ["Le Prof", "Business_Male_05", ["cocaine"], 280, "riche", 12], ["Tic-Tac", "Male_Adult_13", ["ecstasy"], 60, "nerveux", 15], ["Igor", "Male_Adult_10", ["cocaine", "herbe"], 200, "caïd", 17], ["Bébert", "Male_Adult_08", ["herbe"], 70, "balance", 26],
	["Zack", "Sports_Male_02", ["herbe", "ecstasy"], 110, "nerveux", 30], ["Le Marin", "Male_Adult_17", ["herbe", "cocaine"], 140, "calme", 32], ["Falco", "Meshy_Male_Falco", ["cocaine"], 240, "caïd", 44], ["Le Postier", "Male_Adult_18", ["herbe"], 80, "balance", 47], ["Gus", "Sports_Male_03", ["ecstasy", "herbe"], 100, "calme", 54],
	["Le Muet", "Male_Adult_14", ["cocaine"], 190, "calme", 60], ["Rémi", "Male_Adult_01", ["herbe", "ecstasy"], 70, "nerveux", 64], ["L’Ancien", "Male_Adult_11", ["herbe"], 90, "calme", 75], ["Dragan", "Male_Adult_04", ["cocaine", "herbe"], 230, "caïd", 79]]
var P: Dictionary
var g := RandomNumberGenerator.new()
var qui = ""   # le détenu qui joue (pseudo)

func _init(p = null) -> void:
	g.randomize(); if p: P = p
	if P: for q in GARS: if not P.gars.has(q[0]): P.gars[q[0]] = _neuf(q)   # une partie commencée quand il y avait moins de monde
	if P: for k in {"coups": 0, "fautes": 0}: if not P.has(k): P[k] = 0
static func _neuf(q: Array) -> Dictionary: return {"argent": float(q[3]), "humeur": 0.5, "dette": 0.0, "vu": -99.0, "ko": 0.0}
static func neuve(jours: int) -> Dictionary:
	var ga := {}; for q in GARS: ga[q[0]] = _neuf(q)
	return {"reste": jours, "t": 0.0, "rep": 5.0 + 5.0 * int(Empire.V().dedans.amis), "tension": 10.0, "soupcon": 10.0, "argent": 120.0, "vrac": {}, "doses": {}, "sachets": 20, "pochons": {}, "caches": {"matelas": {}, "lit": {}, "grille": {}, "chasse": {}}, "poche": {},
		"colis": null, "fouille": 9.0, "alerte": 0.0, "gars": ga, "racket": 0.0, "gagne": 0.0, "vendu": 0, "tel": false, "cachot": 0.0, "vie": 100.0, "journal": []}

# ───── l'heure et la journée
func h() -> float: return Empire.V().heure
func moment() -> String: var x := h(); return "nuit" if x < 7.0 or x >= 21.0 else ("promenade" if x >= 9.0 and x < 11.5 or x >= 14.0 and x < 18.0 else ("repas" if x >= 12.0 and x < 13.0 or x >= 19.0 and x < 20.0 else "ouvert"))
func ouvertes() -> bool: return moment() != "nuit" and P.cachot <= 0
func cour_ouverte() -> bool: return moment() == "promenade" and P.cachot <= 0
const MOMENTS := {"nuit": "Portes fermées jusqu’à 7 h", "promenade": "Promenade : la cour est ouverte", "repas": "Repas au réfectoire", "ouvert": "Portes ouvertes"}

# ───── pochons : {drogue: {n, pur, juste}} ; juste = part de pochons bien pesés
static func nb(D: Dictionary) -> int:
	var s := 0
	for k in D: s += int(D[k].n)
	return s
static func ajouter(D: Dictionary, d: String, n: int, pur: float, juste: float) -> void:
	if n <= 0: return
	var l: Dictionary = D.get(d, {"n": 0, "pur": pur, "juste": juste}); l.pur = (l.pur * l.n + pur * n) / (l.n + n); l.juste = (l.juste * l.n + juste * n) / (l.n + n); l.n += n; D[d] = l
static func deplacer(A: Dictionary, B: Dictionary, place: int) -> int:   # vide A dans B tant qu'il y a de la place
	var t := 0
	for d in A.keys():
		var n := mini(int(A[d].n), place - t); if n <= 0: continue
		ajouter(B, d, n, A[d].pur, A[d].juste); A[d].n -= n; t += n
		if A[d].n <= 0: A.erase(d)
	return t

# ───── 1. se faire livrer
func prix_colis(d: String, voie: String) -> float: return roundf(LOTS[d][0] * LOTS[d][1] * (1.0 + VOIES[voie][2]))
## payé avec l'argent d'ici, ou par tes hommes dehors ; si tu as la marchandise à la planque, tu ne paies que le passage
func commander(d: String, voie: String) -> String:
	if P.colis != null: return "Un colis est déjà en route."
	var V := Empire.V(); var q: float = LOTS[d][0]; var x := prix_colis(d, voie); var pur := 0.62
	if V.drogue.has(d) and V.drogue[d].g >= q: pur = V.drogue[d].pur; x = roundf(x * VOIES[voie][2] + 25.0)
	else: q = LOTS[d][0]
	if P.argent >= x: P.argent -= x
	elif Campagne.C.argent >= x: Campagne.C.argent -= x
	else: return "Il manque %s." % Campagne.eur(x)
	if V.drogue.has(d) and pur != 0.62: Empire.retirer(V.drogue, d, q)
	P.colis = {"d": d, "g": q, "pur": pur, "voie": voie, "t": P.t + VOIES[voie][1] * g.randf_range(0.8, 1.2), "la": false}; return ""
func _colis() -> void:
	var c = P.colis; if c == null: return
	if not c.la and P.t >= c.t:
		if g.randf() < VOIES[c.voie][3] * (0.6 + P.soupcon / 100.0): P.colis = null; P.soupcon = minf(100, P.soupcon + 12); evt.emit("info", ["Le colis a été intercepté. Ils ne savent pas encore pour qui il était.", "bad"]); return
		if c.voie == "mur" and not cour_ouverte(): c.t = P.t + 0.5; return
		c.la = true; c.t = P.t; evt.emit("colis", c); evt.emit("info", ["Le colis est là : %s" % ("dans la cour, près du mur du fond. Dépêche-toi." if c.voie == "mur" else "sous ta porte."), "or"])
	elif c.la and P.t - c.t > (1.6 if c.voie == "mur" else 12.0): P.colis = null; evt.emit("colis", null); evt.emit("info", ["Quelqu’un s’est servi avant toi. Le colis a disparu.", "bad"])
func ouvrir_colis() -> bool:
	if P.colis == null or not P.colis.la: return false
	var c: Dictionary = P.colis; Empire.melanger(P.vrac, c.d, c.g, c.pur); P.colis = null; evt.emit("colis", null); return true

# ───── 2. peser et couper : une aiguille à arrêter dans le vert. justesse de 0 à 1
func duree() -> float: return Progression.duree_drogue(qui)   # multiplie le temps passé à peser et à emballer
func peser(d: String, justesse: float, coupe := 1.0) -> int:
	if not P.vrac.has(d): return 0
	var l: Dictionary = P.vrac[d]; var n := 10; var q: float = DOSE[d] * n / coupe * (1.0 + (1.0 - justesse) * 0.25); q = minf(q, l.g); n = int(floorf(q * coupe / (DOSE[d] * (1.0 + (1.0 - justesse) * 0.25)) + 0.01)); if n < 1: P.vrac.erase(d); return 0
	var pur: float = l.pur / coupe; Empire.retirer(P.vrac, d, q); ajouter(P.doses, d, n, pur, justesse); Progression.gain("coupe", qui); return n
# ───── 3. emballer : un sachet par dose
func emballer(d: String) -> int:
	if not P.doses.has(d) or P.sachets < 1: return 0
	var l: Dictionary = P.doses[d]; var n := mini(mini(5, int(l.n)), int(P.sachets)); ajouter(P.pochons, d, n, l.pur, l.juste); l.n -= n; P.sachets -= n
	if l.n <= 0: P.doses.erase(d)
	Progression.gain("emballage", qui); return n
func acheter_sachets() -> bool:
	if P.argent < 15: return false
	P.argent -= 15; P.sachets += 20; return true
# ───── 4. cacher
func cacher(c: String) -> int: return deplacer(P.pochons, P.caches[c], CACHETTES[c].max - nb(P.caches[c]))
func sortir(c: String) -> int: return deplacer(P.caches[c], P.pochons, 999)
func empocher() -> int: return deplacer(P.pochons, P.poche, POCHE - nb(P.poche))
func vider_poche() -> int: return deplacer(P.poche, P.pochons, 999)

# ───── 5. vendre : l'offre d'un détenu, puis sa réaction
func gars(n: String) -> Array:
	for q in GARS: if q[0] == n: return q
	return []
func veut(n: String) -> Dictionary:   # {d, n, prix} ou {mot}
	var q := gars(n); var e: Dictionary = P.gars[n]
	if e.ko > 0: return {"mot": "Lâche-moi."}
	if e.humeur < 0.12: return {"mot": "J’achète plus rien chez toi."}
	if P.t - e.vu < 1.5: return {"mot": "J’ai ce qu’il me faut pour l’instant."}
	for d in q[2]:
		if not P.poche.has(d): continue
		var l: Dictionary = P.poche[d]; var x: float = PRIX[d] * (0.55 + 0.6 * l.pur) * (0.75 + 0.35 * e.humeur) * (1.0 + P.rep / 250.0) * (1.25 if q[4] == "riche" else 1.0); var k := mini(int(l.n), mini(4 if q[4] == "riche" else 3, int(e.argent / x)))
		if k >= 1: return {"d": d, "n": k, "prix": roundf(x), "mot": {"calme": "Fais voir… %d, si c’est bien pesé.", "nerveux": "Vite, vite. %d, et tu m’as jamais vu.", "riche": "Mettez-m’en %d. Et du bon.", "balance": "Tiens, tiens… %d pour moi. T’en as beaucoup, dans ta cellule ?", "caïd": "%d. Et le prix, c’est moi qui le discute."}[q[4]] % k}
		return {"mot": "Je suis à sec. Reviens demain."}
	return {"mot": "T’as rien pour moi. Moi, c’est %s." % " ou ".join(q[2].map(func(z): return Empire.DROGUES[z].n.to_lower()))}
func vendre(n: String, o: Dictionary, dur := 1.0) -> Dictionary:   # dur : 1 prix normal, 1,3 on pousse, 0,8 cadeau
	var q := gars(n); var e: Dictionary = P.gars[n]; var l: Dictionary = P.poche[o.d]; var x: float = roundf(o.prix * dur)
	if dur > 1.0 and g.randf() < 0.45 - P.rep / 300.0: e.humeur -= 0.12; P.tension += 5; return {"ok": false, "mot": "Tu me prends pour un pigeon ? Garde ta camelote."}
	var k := mini(o.n, int(e.argent / x)); if k < 1: return {"ok": false, "mot": "C’est trop cher."}
	l.n -= k; var pur: float = l.pur; var juste: float = l.juste
	if l.n <= 0: P.poche.erase(o.d)
	e.argent -= x * k; P.argent += x * k; P.gagne += x * k; Empire.stat("ventes", x * k, qui); P.vendu += k; e.vu = P.t; Progression.gain("taule", qui); P.soupcon = minf(100, P.soupcon + 1.5 + (5.0 if cour_ouverte() else 0.5)); var bien := pur * 0.6 + juste * 0.4
	e.humeur = clampf(e.humeur + (bien - 0.45) * 0.4 + (0.10 if dur < 1.0 else 0.0), 0, 1); P.rep = clampf(P.rep + (1.6 if bien > 0.45 else -2.2) + (1.0 if dur < 1.0 else 0.0), 0, 100); P.tension = clampf(P.tension + (0.8 if bien > 0.45 else 4.0), 0, 100)
	var r := {"ok": true, "n": k, "total": x * k, "mot": "Bien pesé, ça. On se reverra." if bien > 0.62 else ("Ça passe." if bien > 0.45 else "Il manque la moitié du poids, là. Je m’en souviendrai."), "balance": false}
	if g.randf() < {"balance": 0.34, "nerveux": 0.08}.get(q[4], 0.025) * (1.3 - e.humeur) * Progression.risque(qui): r.balance = true; P.soupcon = minf(100, P.soupcon + 16); P.fouille = minf(P.fouille, P.t + g.randf_range(0.6, 2.0))
	if r.ok and not r.balance and e.humeur > 0.7 and g.randf() < 0.18: r.tuyau = Empire.tuyau(n)   # un client content donne un bon plan pour dehors
	return r

# ───── 6. fouilles et tensions
func fouiller() -> Dictionary:   # la cellule : tout ce qui traîne est trouvé, les cachettes seulement parfois
	var pris := nb(P.pochons) + nb(P.doses); var vrac := Empire.total(P.vrac); P.pochons = {}; P.doses = {}; P.vrac = {}; var ou := []
	for c in CACHETTES: if nb(P.caches[c]) > 0 and g.randf() < CACHETTES[c].vu * (0.75 + P.soupcon / 160.0): pris += nb(P.caches[c]); P.caches[c] = {}; ou.append(CACHETTES[c].n.to_lower())
	P.fouille = P.t + g.randf_range(7.0, 16.0) * (1.25 - P.soupcon / 130.0)
	if pris or vrac > 0: P.soupcon = minf(100, P.soupcon + 14); P.reste += 1; P.cachot = 6.0 if pris + vrac > 25 else 0.0
	else: P.soupcon = maxf(0, P.soupcon - 22)
	return {"pris": pris, "vrac": vrac, "ou": ou}
func palper() -> Dictionary:   # en passant la porte de la cour
	var n := nb(P.poche); if n == 0 or g.randf() > 0.10 + P.soupcon / 260.0 + n * 0.008 or g.randf() > Progression.risque(qui): return {"pris": 0}
	P.poche = {}; P.soupcon = minf(100, P.soupcon + 10); return {"pris": n}
## un caïd vient réclamer sa part
func racket() -> Dictionary:
	if P.t < P.racket or P.tension < 32 or P.argent < 150: return {}
	var L := GARS.filter(func(q): return q[4] == "caïd" and P.gars[q[0]].ko <= 0); if L.is_empty(): return {}
	P.racket = P.t + g.randf_range(9, 16); var q: Array = L[g.randi() % L.size()]; return {"qui": q[0], "x": roundf(P.argent * 0.25 / 10.0) * 10.0}
func payer_caid(r: Dictionary) -> void: P.argent = maxf(0, P.argent - r.x); P.tension = maxf(0, P.tension - 22); P.rep = maxf(0, P.rep - 5)
func bagarre(n: String, gagne: bool) -> void:
	if gagne: P.rep = minf(100, P.rep + (14 if gars(n)[4] == "caïd" else 7)); P.tension = maxf(0, P.tension - (18 if gars(n)[4] == "caïd" else -6)); P.gars[n].ko = 24.0; P.gars[n].humeur = 0.6 if gars(n)[4] == "caïd" else 0.25; P.coups += 1
	else: P.rep = maxf(0, P.rep - 8); P.argent = roundf(P.argent * 0.6); P.tension = maxf(0, P.tension - 10)
	P.soupcon = minf(100, P.soupcon + 5)
## combien de coups il encaisse, et ce qu'il fait quand on le cherche : au-dessus de 0,4 il se bat
func coriace(n: String) -> float: return {"calme": 105.0, "caïd": 150.0, "nerveux": 80.0, "riche": 70.0, "balance": 80.0}[gars(n)[4]]
func cran(n: String) -> float: return {"calme": 0.6, "caïd": 1.0, "nerveux": 0.5, "riche": 0.15, "balance": 0.3}[gars(n)[4]]
## les poches d'un homme à terre : [argent, pochons]
func poches(n: String) -> Array:
	var e: Dictionary = P.gars[n]; var x := roundf(e.argent * 0.7); e.argent -= x; e.fouille = true; P.argent += x; var k := 0
	if g.randf() < 0.35 and nb(P.poche) + 2 <= POCHE: k = g.randi_range(1, 2); ajouter(P.poche, gars(n)[2][0], k, 0.55, 0.8)
	return [x, k]
func punir(h: float, jours := 0) -> void: P.cachot = h; P.reste += jours; P.soupcon = minf(100, P.soupcon + 12); P.fautes += 1

# ───── le temps, en heures ; renvoie "libre" le jour de la sortie
func avancer(dh: float) -> void:
	var a: float = P.t; P.t += dh; P.soupcon = maxf(0, P.soupcon - dh * 0.9); P.tension = maxf(0, P.tension - dh * 0.5); P.cachot = maxf(0, P.cachot - dh); P.vie = minf(100, P.vie + dh * 9.0); _colis()
	for n in P.gars:
		var e: Dictionary = P.gars[n]; if e.ko > 0: e.ko = maxf(0, e.ko - dh); if e.ko <= 0: e.erase("fouille")
	if int(a / 24.0) != int(P.t / 24.0):
		P.reste -= 1
		for q in GARS: P.gars[q[0]].argent = minf(q[3] * 2.5, P.gars[q[0]].argent + q[3] * g.randf_range(0.7, 1.3))
	if P.alerte <= 0 and P.t >= P.fouille and P.cachot <= 0: P.alerte = 0.42; evt.emit("fouille", null)     # une vingtaine de secondes pour tout ranger
	elif P.alerte > 0:
		P.alerte -= dh
		if P.alerte <= 0: P.alerte = 0.0; evt.emit("fouillee", fouiller())
func finie() -> bool: return P.reste <= 0
