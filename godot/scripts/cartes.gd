class_name Cartes extends RefCounted
## Les règles des tables : le paquet, le blackjack, la roulette et le poker (Texas Hold'em). Aucun affichage ici.
## Une carte = 0 à 51 : valeur c % 13 (0 = deux … 12 = as), couleur c / 13 (pique, cœur, trèfle, carreau) ; -1 = le dos.
const N1 := ["deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "valet", "dame", "roi", "as"]
static func paquet(n := 1) -> Array:
	var L := []
	for i in n: L.append_array(range(52))
	L.shuffle(); return L

# ───── blackjack
static func points(M: Array) -> int:
	var t := 0; var a := 0
	for c in M: var v: int = c % 13; t += 11 if v == 12 else mini(v + 2, 10); a += int(v == 12)
	while t > 21 and a > 0: t -= 10; a -= 1
	return t
static func souple(M: Array) -> bool:   # un as compté pour onze
	var t := 0
	for c in M: var v: int = c % 13; t += 1 if v == 12 else mini(v + 2, 10)
	return points(M) != t
static func naturel(M: Array) -> bool: return M.size() == 2 and points(M) == 21
## une partie : {sabot, banque, mains: [{c, mise, fini, double}], i, etat: jeu / fini, gain}
static func bj(sabot: Array, mise: float) -> Dictionary:
	if sabot.size() < 80: sabot.clear(); sabot.append_array(paquet(6))
	var J := [sabot.pop_back(), sabot.pop_back()]; var B := [sabot.pop_back(), sabot.pop_back()]
	var P := {"sabot": sabot, "banque": B, "mains": [{"c": J, "mise": mise, "fini": false}], "i": 0, "etat": "jeu", "mise": mise, "rend": 0.0, "mots": []}
	if naturel(J) or naturel(B): P.mains[0].fini = true; bj_fin(P)
	return P
static func bj_main(P: Dictionary) -> Dictionary: return P.mains[P.i]
static func bj_double(P: Dictionary) -> bool: return P.etat == "jeu" and bj_main(P).c.size() == 2
static func bj_paire(P: Dictionary) -> bool: var M: Array = bj_main(P).c; return P.etat == "jeu" and P.mains.size() < 3 and M.size() == 2 and mini(M[0] % 13, 11) == mini(M[1] % 13, 11) or (P.etat == "jeu" and P.mains.size() < 3 and M.size() == 2 and points([M[0]]) == points([M[1]]))
static func bj_jouer(P: Dictionary, g: String) -> void:   # carte, rester, doubler, separer (la mise en plus est déjà payée)
	var m := bj_main(P)
	match g:
		"carte": m.c.append(P.sabot.pop_back()); if points(m.c) >= 21: m.fini = true
		"rester": m.fini = true
		"doubler": m.mise *= 2.0; m.c.append(P.sabot.pop_back()); m.fini = true
		"separer":
			P.mains.insert(P.i + 1, {"c": [m.c.pop_back(), P.sabot.pop_back()], "mise": m.mise, "fini": false, "sep": true}); m.c.append(P.sabot.pop_back()); m.sep = true
	while P.i < P.mains.size() and P.mains[P.i].fini: P.i += 1
	if P.i >= P.mains.size(): P.i = P.mains.size() - 1; bj_fin(P)
static func bj_fin(P: Dictionary) -> void:
	P.etat = "fini"; var B: Array = P.banque
	if P.mains.any(func(m): return points(m.c) <= 21) and not (P.mains.size() == 1 and naturel(P.mains[0].c) and not P.mains[0].has("sep")):
		while points(B) < 17: B.append(P.sabot.pop_back())
	var b := points(B); P.rend = 0.0; P.mots = []
	for m in P.mains:
		var j := points(m.c); var nat: bool = naturel(m.c) and not m.has("sep"); var r := 0.0; var t := "Perdu"
		if j > 21: t = "Trop : %d" % j
		elif nat and not naturel(B): r = m.mise * 2.5; t = "Blackjack !"
		elif naturel(B) and not nat: t = "Blackjack du croupier"
		elif b > 21: r = m.mise * 2.0; t = "Le croupier saute à %d" % b
		elif j > b: r = m.mise * 2.0; t = "Gagné : %d contre %d" % [j, b]
		elif j == b: r = m.mise; t = "Égalité à %d" % j
		else: t = "Perdu : %d contre %d" % [j, b]
		m.rend = r; P.rend += r; P.mots.append(t)

# ───── roulette
const CYLINDRE := [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26]
const ROUGES := [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
## une case du tapis : « n17 », « col0 » (colonne du 1), « d0 » (première douzaine), manque, pair, rouge, noir, impair, passe. Rend ce que touche un numéro : la mise comprise
static func paye(k: String, n: int) -> float:
	if k.begins_with("n"):
		if k == "noir": return 2.0 if n > 0 and not n in ROUGES else 0.0
		return 36.0 if int(k.substr(1)) == n else 0.0
	if n == 0: return 0.0
	if k.begins_with("col"): return 3.0 if (n - 1) % 3 == int(k.substr(3)) else 0.0
	if k.begins_with("d"): return 3.0 if (n - 1) / 12 == int(k.substr(1)) else 0.0
	return 2.0 if {"manque": n <= 18, "passe": n > 18, "pair": n % 2 == 0, "impair": n % 2 == 1, "rouge": n in ROUGES}.get(k, false) else 0.0
static func nom_case(k: String) -> String:
	if k.begins_with("n") and k != "noir": return "le %s" % k.substr(1)
	if k.begins_with("col"): return "la colonne %d" % (int(k.substr(3)) + 1)
	if k.begins_with("d"): return ["la 1re douzaine", "la 2e douzaine", "la 3e douzaine"][int(k.substr(1))]
	return {"manque": "1 à 18", "passe": "19 à 36"}.get(k, k)
## la case sous un point du tapis (u de 0 à 14, v de 0 à 5,2)
static func case_en(u: float, v: float) -> String:
	v -= 0.1
	if u < 0 or u >= 14 or v < 0 or v >= 5: return ""
	if u < 1: return "n0" if v < 3 else ""
	if v < 3: return "col%d" % (2 - int(v)) if u >= 13 else "n%d" % ((int(u) - 1) * 3 + 3 - int(v))
	if u >= 13: return ""
	return "d%d" % int((u - 1) / 4) if v < 4 else ["manque", "pair", "rouge", "noir", "impair", "passe"][int((u - 1) / 2)]
static func centre(k: String) -> Vector2:
	if k == "n0": return Vector2(0.5, 1.6)
	if k.begins_with("col"): return Vector2(13.5, 2.6 - int(k.substr(3)))
	if k.begins_with("d"): return Vector2(3.0 + 4 * int(k.substr(1)), 3.6)
	var s := ["manque", "pair", "rouge", "noir", "impair", "passe"].find(k)
	if s >= 0: return Vector2(2.0 + 2 * s, 4.6)
	var n := int(k.substr(1)) - 1; return Vector2(1.5 + n / 3, 2.6 - n % 3)

# ───── poker : la force d'une main de 5 à 7 cartes, en un seul nombre (plus grand = meilleur)
const MAINS := ["carte haute", "paire", "deux paires", "brelan", "suite", "couleur", "full", "carré", "quinte flush"]
static func _suite(b: int) -> int:   # la plus haute carte d'une suite, -1 sinon ; b : une case par valeur
	for h in range(12, 3, -1): if (b >> (h - 4)) & 31 == 31: return h
	return 3 if b & 4111 == 4111 else -1   # as, 2, 3, 4, 5
static func force(M: Array) -> int:
	var n := []; n.resize(13); n.fill(0); var co := [0, 0, 0, 0]; var q := [0, 0, 0, 0]; var b := 0
	for c in M: var v: int = c % 13; n[v] += 1; co[c / 13] |= 1 << v; q[c / 13] += 1; b |= 1 << v
	for s in 4:
		if q[s] < 5: continue
		var h := _suite(co[s])
		if h >= 0: return _cle(8, [h])
	var par := [[], [], [], [], []]
	for v in range(12, -1, -1): if n[v]: par[n[v]].append(v)
	var reste := func(sauf: Array, k: int) -> Array: return range(12, -1, -1).filter(func(v): return n[v] > 0 and not v in sauf).slice(0, k)
	if par[4]: return _cle(7, [par[4][0]] + reste.call([par[4][0]], 1))
	if par[3] and (par[3].size() > 1 or par[2]): var z: int = par[3][1] if par[3].size() > 1 else -1; return _cle(6, [par[3][0], maxi(z, par[2][0] if par[2] else -1)])
	for s in 4: if q[s] >= 5: return _cle(5, range(12, -1, -1).filter(func(v): return co[s] >> v & 1).slice(0, 5))
	var h2 := _suite(b)
	if h2 >= 0: return _cle(4, [h2])
	if par[3]: return _cle(3, [par[3][0]] + reste.call([par[3][0]], 2))
	if par[2].size() > 1: return _cle(2, par[2].slice(0, 2) + reste.call(par[2].slice(0, 2), 1))
	if par[2]: return _cle(1, [par[2][0]] + reste.call([par[2][0]], 3))
	return _cle(0, reste.call([], 5))
static func _cle(t: int, L: Array) -> int:
	var x := t
	for i in 5: x = x * 13 + (L[i] if i < L.size() else 0)
	return x
static func nom(M: Array) -> String:
	var f := force(M); var t := f / 371293; var v := (f % 371293) / 28561
	return "quinte royale" if t == 8 and v == 12 else MAINS[t] + ({1: " de %s", 3: " de %s", 7: " de %s", 4: " au %s", 5: " au %s", 8: " au %s"}.get(t, "") % ([N1[v]] if t in [1, 3, 4, 5, 7, 8] else [])).replace("de as", "d’as").replace("au as", "à l’as").replace("au dame", "à la dame")
## la chance de gagner contre n adversaires, estimée en finissant la donne au hasard
static func chance(main: Array, table: Array, n: int, essais := 60) -> float:
	var P := range(52).filter(func(c): return not c in main and not c in table); var g := 0.0
	for e in essais:
		var T := table.duplicate(); var pris := {}; var pioche := func() -> int:
			var c: int = P[randi() % P.size()]
			while pris.has(c): c = P[randi() % P.size()]
			pris[c] = 1; return c
		while T.size() < 5: T.append(pioche.call())
		var f := force(main + T); var ok := 1.0
		for a in n:
			var x := force([pioche.call(), pioche.call()] + T)
			if x > f: ok = 0.0; break
			if x == f: ok = 0.5
		g += ok
	return g / essais

## une table de poker : quatre habitués et toi (place 0). Une donne avance par poker_pas jusqu'à ce que ce soit à toi, ou finie.
const HABITUES := [   # nom, modèle, audace (mise gros), prudence (se couche), ce qu'il dit
	["Mme Carole", "Business_Female_03", 0.35, 0.62], ["Le Docteur", "Business_Male_02", 0.22, 0.75], ["Tony", "Male_Adult_05", 0.75, 0.32], ["Sacha", "Female_Adult_11", 0.5, 0.5]]
const AUTRES := [   # les autres tables du grand salon
	[["Monsieur Henri", "Business_Male_06", 0.30, 0.66], ["Inès", "Business_Female_04", 0.62, 0.40], ["Farid", "Male_Adult_13", 0.70, 0.36], ["Mme Lenoir", "Female_Adult_05", 0.20, 0.78]],
	[["Le Boucher", "Male_Adult_10", 0.80, 0.25], ["Yann", "Male_Adult_01", 0.45, 0.50], ["Victoire", "Female_Adult_08", 0.55, 0.45], ["Maître Roux", "Business_Male_07", 0.28, 0.70]],
	[["Nour", "Female_Adult_15", 0.50, 0.55], ["Gaspard", "Business_Male_05", 0.66, 0.38], ["La Comtesse", "Business_Female_02", 0.72, 0.30], ["Bruno", "Male_Adult_18", 0.35, 0.60]]]
static var autour: Array = HABITUES   # ceux qui sont assis à la table où l'on joue
const RUES := ["Avant le flop", "Le flop", "Le tournant", "La rivière", "On montre"]
static func poker(tapis: Array, bl: float, donneur: int) -> Dictionary:   # tapis : les jetons de chacun ; bl : la grosse blinde
	var P := {"p": paquet(), "table": [], "rue": 0, "pot": 0.0, "bl": bl, "don": donneur, "J": [], "tour": 0, "der": -1, "haut": 0.0, "relance": bl, "fini": false, "mot": "", "gagnants": []}
	for i in tapis.size(): P.J.append({"c": [], "tapis": tapis[i], "mise": 0.0, "total": 0.0, "dedans": tapis[i] > 0, "vu": false, "dit": ""})
	for k in 2: for j in P.J: if j.dedans: j.c.append(P.p.pop_back())
	var a := suivant(P, donneur); var z := suivant(P, a); _mettre(P, a, bl / 2); _mettre(P, z, bl); P.J[a].dit = "Petite blinde"; P.J[z].dit = "Grosse blinde"; P.haut = bl; P.tour = suivant(P, z); return P
static func suivant(P: Dictionary, i: int) -> int:
	for k in range(1, P.J.size() + 1): var j: int = (i + k) % P.J.size(); if P.J[j].dedans: return j
	return i
static func _mettre(P: Dictionary, i: int, x: float) -> void: var j: Dictionary = P.J[i]; x = minf(x, j.tapis); j.tapis -= x; j.mise += x; j.total += x; P.pot += x
static func a_suivre(P: Dictionary, i := 0) -> float: return minf(P.haut - P.J[i].mise, P.J[i].tapis)
## g : coucher, suivre (ou parole), relancer (x = la mise totale de la rue)
static func poker_jouer(P: Dictionary, g: String, x := 0.0) -> void:
	var i: int = P.tour; var j: Dictionary = P.J[i]; j.vu = true
	if g == "coucher": j.dedans = false; j.dit = "Se couche"
	elif g == "relancer" and x > P.haut and j.tapis > P.haut - j.mise:
		x = minf(x, j.mise + j.tapis); j.dit = ("Tapis : %s" if x >= j.mise + j.tapis else ("Relance à %s" if P.haut > 0 else "Mise %s")) % Campagne.gros(x); P.relance = maxf(P.relance, x - P.haut); _mettre(P, i, x - j.mise); P.haut = x
		for k in P.J: if not is_same(k, j): k.vu = false
	else: var s := a_suivre(P, i); _mettre(P, i, s); j.dit = "Parole" if s <= 0 else ("Tapis" if j.tapis <= 0 else "Suit")
	if P.J.filter(func(k): return k.dedans).size() == 1: _finir(P); return
	for k in range(1, P.J.size() + 1):   # le prochain qui doit parler
		var n: int = (i + k) % P.J.size(); var q: Dictionary = P.J[n]
		if q.dedans and q.tapis > 0 and (not q.vu or q.mise < P.haut): P.tour = n; return
	rue(P)
static func rue(P: Dictionary) -> void:   # la carte suivante ; si plus personne ne peut miser, on va jusqu'au bout
	P.rue += 1
	if P.rue >= 4: _finir(P); return
	for k in (3 if P.rue == 1 else 1): P.table.append(P.p.pop_back())
	for j in P.J: j.mise = 0.0; j.vu = false; if j.dedans: j.dit = ""
	P.haut = 0.0; P.relance = P.bl; var L: Array = P.J.filter(func(j): return j.dedans and j.tapis > 0)
	if L.size() < 2: P.seuls = true; P.tour = -1; return   # la table continue d'elle-même : rue() encore
	P.tour = P.don
	for k in range(1, P.J.size() + 1): var n: int = (P.don + k) % P.J.size(); if P.J[n].dedans and P.J[n].tapis > 0: P.tour = n; return
static func _finir(P: Dictionary) -> void:   # les parts : un tapis plus petit ne gagne que ce qu'il a couvert
	P.fini = true; P.tour = -1; var V := range(P.J.size()).filter(func(i): return P.J[i].dedans); P.montre = V.size() > 1; var F := {}
	if P.montre: for i in V: F[i] = force(P.J[i].c + P.table)
	else: F[V[0]] = 1
	var niv := {}; for j in P.J: if j.total > 0: niv[j.total] = 1
	var pal := niv.keys(); pal.sort(); var av := 0.0; var G := {}
	for n in pal:
		var part := 0.0; for j in P.J: part += clampf(j.total - av, 0.0, n - av)
		var E := V.filter(func(i): return P.J[i].total >= n); if E.is_empty(): E = V
		var top := 0; for i in E: top = maxi(top, F[i])
		var W := E.filter(func(i): return F[i] == top); for i in W: P.J[i].tapis += part / W.size(); G[i] = G.get(i, 0.0) + part / W.size()
		av = n
	P.gagnants = G.keys(); P.gains = G
## ce que fait un habitué : il compare sa chance au prix à payer, avec son caractère
static func habitue(P: Dictionary, i: int) -> Array:
	var j: Dictionary = P.J[i]; var h: Array = autour[i - 1]; var n: int = P.J.filter(func(k): return k.dedans).size() - 1; var s := a_suivre(P, i); var c := chance(j.c, P.table, n, 50); var juste := 1.0 / (n + 1); var fort := c / juste; var x := randf()
	var mini_: float = P.haut + maxf(P.relance, P.bl); var gros: float = P.haut + maxf(P.bl, roundf((P.pot + s) * lerpf(0.4, 0.95, x) / P.bl) * P.bl)
	if (fort > 1.55 and x < 0.45 + h[2] * 0.5) or (s <= 0 and fort > 1.15 and x < h[2] * 0.6) or (s <= 0 and x < h[2] * 0.12): if j.tapis > s and P.haut < j.total + 40 * P.bl: return ["relancer", maxf(mini_, gros)]
	if s <= 0: return ["suivre", 0.0]
	if c + 0.06 * (1.0 - h[3]) > s / (P.pot + s) + 0.10 * h[3] and (s < j.tapis * 0.5 or fort > 1.35): return ["suivre", 0.0]
	return ["suivre" if s <= P.bl * 0.5 or x < 0.05 * h[2] else "coucher", 0.0]
