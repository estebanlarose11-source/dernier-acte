class_name Machines extends RefCounted
## Les quinze machines à sous du casino, d'après celles de SpinBet (le site du propriétaire) : mêmes images, mêmes grilles, mêmes symboles, mêmes poids.
## Que des règles : tour(k, E) tire une partie et dit tout ce qui se passe, étape par étape ; Bandit la montre. Les gains sont en multiples de la mise.
## Réglage : --machines[=zeus,candy] --n=40000 donne ce que chaque machine rend (le but : 94 %) ; on corrige K (les gains) ou les chances du bonus.
const JOKER := 50              # remplace tout
const SCAT := 51               # ouvre le bonus
const PIECE := 52              # porte une somme
const ORBE := 53               # multiplie
const MAXI := 5000.0
const MISES := [5, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000]
const P5 := [[5, 15, 40], [5, 15, 40], [5, 20, 50], [5, 20, 50], [10, 30, 100], [10, 30, 100], [15, 40, 125], [15, 40, 125], [20, 75, 250], [25, 100, 300], [40, 150, 500]]
## n : nom ; c, r : colonnes, rangées ; g : ce qui paye (lignes, facons = de gauche à droite, amas = 5 qui se touchent, partout) ; w : poids ; p : gains ; K : réglage ; j : poids du joker ; s : chance du symbole bonus par case ; a : combien il en faut
## b : le bonus (fixes, orbes, monte, cases, balles, grimpe, pieces) ; t : ses tours ; img : joker, bonus, pièce ; co : couleur
const M := {
	"viking": {"n": "Le Valhalla", "c": 5, "r": 4, "g": "lignes", "w": [30, 30, 28, 28, 17, 17, 15, 15, 9, 8, 7], "p": P5, "K": 0.1684, "j": 3.2, "s": 0.031, "a": 3, "b": "fixes", "t": 10, "img": ["wild", "scat", ""], "co": "4a7dff", "d": "Trois vieux vikings : dix tours gratuits. Les valkyries restent collées jusqu’au bout."},
	"zeus": {"n": "L’Olympe", "c": 6, "r": 5, "g": "partout", "min": 8, "w": [21, 19, 17, 15, 13, 10, 8, 6.5, 4.5], "p": [[0.25, 0.75, 2], [0.4, 0.9, 4], [0.5, 1, 5], [0.8, 1.2, 8], [1, 1.5, 10], [1.5, 2, 12], [2, 5, 15], [2.5, 10, 25], [10, 25, 50]], "K": 0.6301, "j": 0.0, "s": 0.0185, "a": 4, "b": "orbes", "t": 12, "o": 0.014, "of": 0.09, "img": ["", "scatter", "orb"], "co": "5ec8ff", "d": "Huit pareils n’importe où. Quatre Zeus : douze tours où les éclairs s’additionnent."},
	"barillet": {"n": "La Roulette Russe", "c": 5, "r": 4, "bord": 1, "g": "facons", "w": [10, 10, 10, 10, 10, 9, 9, 9, 8, 8, 8], "p": [[0.1, 0.25, 1], [0.1, 0.25, 1], [0.12, 0.3, 1.2], [0.15, 0.4, 1.5], [0.15, 0.4, 1.5], [0.25, 1, 4], [0.3, 1.2, 5], [0.4, 1.5, 6], [0.6, 2.5, 10], [0.8, 3.5, 15], [1, 5, 25]], "K": 0.522, "j": 2.0, "jmax": 3, "s": 0.022, "a": 3, "b": "balles", "t": 10, "img": ["wild", "scat", ""], "co": "d98a3a", "d": "Un tir du revolver enflamme les cases gagnantes. Trois avis de recherche : le duel, où le feu ne s’éteint plus."},
	"fortune": {"n": "La Fortune", "c": 5, "r": 3, "g": "facons", "w": [26, 24, 22, 20, 12, 10, 8, 6], "p": [[0.2, 0.5, 1.5], [0.2, 0.5, 1.5], [0.3, 0.8, 2], [0.3, 0.8, 2], [0.5, 1.2, 4], [0.6, 1.5, 5], [0.8, 2, 7], [1.2, 4, 12]], "K": 1.31, "j": 3.0, "jmax": 3, "s": 0.12, "a": 6, "b": "pieces", "t": 3, "h": 0.085, "img": ["wild", "", "coin"], "co": "ff4030", "d": "Six pièces d’or : elles restent, et trois tours pour en trouver d’autres. MINI, MAJOR, JACKPOT."},
	"candy": {"n": "La Sweety", "c": 6, "r": 5, "g": "amas", "min": 5, "w": [40, 34, 26, 18, 12, 8, 6, 4, 3, 2], "p": [0.06, 0.08, 0.1, 0.14, 0.2, 0.35, 0.5, 1, 2, 4], "K": 8.081, "j": 0.0, "s": 0.016, "a": 3, "b": "cases", "t": 10, "img": ["", "crown", ""], "co": "ff6fc0", "d": "Cinq bonbons qui se touchent. Chaque case gagnante double. Trois couronnes : le bal de la Reine."},
	"cosmic": {"n": "Le Cosmique", "c": 6, "r": 5, "g": "amas", "min": 5, "w": [40, 34, 26, 18, 12, 8, 5, 3, 2], "p": [0.1, 0.12, 0.15, 0.2, 0.3, 0.5, 0.8, 1.5, 3], "K": 5.013, "j": 0.0, "s": 0.0155, "a": 3, "b": "monte", "t": 10, "img": ["", "scatter", ""], "co": "8a5cff", "d": "Cinq astres qui se touchent. Trois balises : un multiplicateur qui monte à chaque gain."},
	"redk": {"n": "Diamants REDK", "c": 5, "r": 3, "g": "lignes", "w": [32, 31, 30, 29, 28, 13, 11, 9, 7], "p": [[5, 15, 50], [5, 15, 50], [5, 20, 75], [10, 25, 100], [10, 30, 125], [15, 50, 200], [20, 75, 300], [30, 100, 400], [50, 150, 750]], "K": 0.07212, "j": 18.0, "s": 0.13, "a": 6, "b": "pieces", "t": 3, "h": 0.07, "img": ["wild", "", "ruby"], "co": "ff2a50", "d": "Vingt lignes. Six rubis : ils restent en place, et trois tours pour remplir l’écran."},
	"filon": {"n": "Le Filon", "c": 7, "r": 7, "g": "partout", "min": 10, "w": [11, 11, 11, 11, 11, 11, 11, 11, 11], "p": [[0.2, 1, 3], [0.25, 1.2, 3.5], [0.3, 1.5, 4], [0.35, 1.8, 5], [0.4, 2, 6], [0.6, 3, 9], [0.8, 4, 12], [1, 5, 15], [1.5, 8, 25]], "K": 0.3174, "j": 0.2, "s": 0.0068, "a": 3, "b": "cases", "t": 8, "sym": ["quartz", "cuivre", "emeraude", "saphir", "rubis", "lanterne", "pioche", "wagonnet", "lingots"], "img": ["joker", "bonus", ""], "co": "e0a03a", "d": "Dix minerais pareils n’importe où, chaque case creusée double. Trois portes : la galerie, où rien ne s’efface."},
	"labo": {"n": "Le Labo", "c": 5, "r": 4, "g": "facons", "w": [26, 24, 22, 20, 15, 13, 11, 8, 5], "p": [[0.2, 0.5, 1.5], [0.2, 0.5, 1.5], [0.25, 0.6, 2], [0.25, 0.75, 2.5], [0.4, 1, 3], [0.5, 1.25, 4], [0.6, 1.5, 5], [0.8, 2.5, 8], [1.5, 5, 20]], "K": 0.3104, "j": 4.0, "s": 0.026, "a": 3, "b": "monte", "t": 10, "img": ["w", "sc", ""], "co": "46e07a", "d": "1 024 façons de gagner. Trois spirales : la Descente, + 1 au multiplicateur à chaque gain."},
	"pharaon": {"n": "Le Totem", "c": 5, "r": 4, "g": "amas", "min": 5, "w": [3, 4, 6, 8, 10, 12], "p": [8, 6, 4, 3, 2, 1], "K": 0.6461, "j": 0.0, "s": 0.024, "a": 3, "b": "monte", "t": 8, "img": ["", "sc", ""], "co": "38c9b0", "d": "Cinq symboles qui se touchent. Trois soleils : huit tours où le totem monte sans redescendre."},
	"anubis": {"n": "Le Jugement d’Anubis", "c": 5, "r": 6, "g": "amas", "min": 5, "w": [2, 3, 4, 5, 30, 30, 28, 26, 24], "p": [40, 20, 12, 8, 3, 2, 1.5, 1, 0.8], "K": 0.6005, "j": 1.3, "s": 0.055, "a": 6, "b": "pieces", "t": 3, "h": 0.045, "img": ["w", "", "jc-gold"], "co": "ffb52e", "d": "Cinq symboles qui se touchent. Six cubes d’or : le Jugement, trois tours pour en empiler d’autres."},
	"bling": {"n": "Bling Tower", "c": 6, "r": 7, "g": "amas", "min": 5, "w": [2, 3, 4, 6, 8, 9, 9], "p": [40, 20, 10, 5, 3, 2, 1.5], "K": 0.1708, "j": 0.0, "s": 0.0095, "a": 3, "b": "cases", "t": 10, "img": ["", "sc", ""], "co": "ffd23a", "d": "Cinq qui se touchent, et la case garde son multiplicateur. Trois dollars : dix tours en haut de la tour."},
	"noel": {"n": "Le Père Noël", "c": 5, "r": 7, "g": "facons", "w": [30, 30, 29, 28, 27, 22, 21, 20, 19], "p": [[0.1, 0.2, 0.5], [0.1, 0.2, 0.5], [0.1, 0.25, 0.6], [0.12, 0.3, 0.75], [0.15, 0.35, 0.9], [0.2, 0.5, 1.2], [0.4, 1, 2.5], [1, 2.5, 8], [1.5, 4, 12]], "K": 0.09032, "j": 2.2, "s": 0.0105, "a": 3, "b": "grimpe", "t": 10, "img": ["wild", "scat", ""], "co": "ff5a4a", "d": "16 807 façons de gagner. Trois lettres : le traîneau grimpe et multiplie toute sa colonne."},
	"pirates": {"n": "Les Pirates", "c": 5, "r": 4, "g": "facons", "w": [30, 29, 28, 27, 16, 15, 14, 13, 12, 8, 7, 6, 5, 4, 3], "p": [[0.05, 0.1, 0.25], [0.05, 0.1, 0.25], [0.05, 0.12, 0.3], [0.05, 0.12, 0.3], [0.08, 0.2, 0.5], [0.08, 0.2, 0.5], [0.1, 0.25, 0.6], [0.1, 0.25, 0.6], [0.12, 0.3, 0.75], [0.15, 0.4, 1], [0.2, 0.5, 1.5], [0.25, 0.75, 2], [0.3, 1, 3], [0.4, 1.5, 4], [0.5, 2, 6]], "K": 3.904, "j": 9.0, "s": 0.10, "a": 6, "b": "pieces", "t": 3, "h": 0.06, "sym": ["s0", "s1", "s2", "s3", "lei", "bottle", "map", "compass", "cannon", "mask", "macaw", "tiki", "s4", "s5", "s6"], "img": ["wild", "", "cash"], "co": "2ec4d6", "d": "Six pièces d’or : la chasse au trésor. Elles restent, et trois tours pour remplir la cale."},
	"dragons": {"n": "L’Hydre", "c": 6, "r": 3, "g": "paires", "w": [30, 25, 20, 14, 8, 4, 1.4, 0.4, 0.05], "p": [2, 5, 10, 20, 50, 100, 200, 500, 2000], "K": 0.06602, "j": 2.0, "s": 0.030, "a": 3, "b": "orbes", "t": 10, "o": 0.0, "of": 0.06, "vide": 60.0, "sym": ["d0", "d1", "d2", "d3", "d4", "d5", "d6", "d7", "d8"], "img": ["pearl", "scat", "mult"], "co": "d8a24a", "d": "Deux moitiés d’un même dragon côte à côte et il s’éveille. Trois œufs : les dragons multiplicateurs."}}
const VIDE := 54               # une pierre : ne gagne jamais (L'Hydre)
const LIGNES4 := [[1, 1, 1, 1, 1], [2, 2, 2, 2, 2], [0, 0, 0, 0, 0], [3, 3, 3, 3, 3], [0, 1, 2, 1, 0], [3, 2, 1, 2, 3], [1, 2, 3, 2, 1], [2, 1, 0, 1, 2], [0, 0, 1, 0, 0], [3, 3, 2, 3, 3], [1, 0, 0, 0, 1], [2, 3, 3, 3, 2], [0, 1, 1, 1, 0], [3, 2, 2, 2, 3], [1, 1, 0, 1, 1], [2, 2, 3, 2, 2], [1, 1, 2, 1, 1], [2, 2, 1, 2, 2], [0, 1, 0, 1, 0], [3, 2, 3, 2, 3], [1, 0, 1, 0, 1], [2, 3, 2, 3, 2], [0, 2, 0, 2, 0], [3, 1, 3, 1, 3], [1, 2, 1, 2, 1]]
const LIGNES3 := [[1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2], [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [0, 1, 1, 1, 0], [2, 1, 1, 1, 2], [1, 0, 1, 2, 1], [1, 2, 1, 0, 1], [0, 1, 0, 1, 0], [2, 1, 2, 1, 2], [1, 1, 0, 1, 1], [1, 1, 2, 1, 1], [0, 2, 0, 2, 0], [2, 0, 2, 0, 2], [0, 2, 2, 2, 0]]
const VAL := [[0.5, 34], [1, 28], [2, 18], [3, 9], [5, 6], [10, 3], [20, 1.2], [50, 0.3]]
const LOTS := {10.0: "MINI", 50.0: "MAJOR", 500.0: "JACKPOT"}
const ORBES := [[2, 400], [3, 260], [4, 160], [5, 140], [6, 70], [8, 50], [10, 50], [15, 30], [25, 12], [50, 5], [100, 2]]
static var _tot := {}

static func tire(L: Array):
	var t := 0.0
	for x in L: t += x[1]
	var q := randf() * t
	for x in L:
		if q < x[1]: return x[0]
		q -= x[1]
	return L[-1][0]
## ce qui tombe dans une case ; E : le bonus en cours ({} sinon)
static func symbole(k: String, c: int, E: Dictionary) -> int:
	var m: Dictionary = M[k]; var bo: bool = m.b == "pieces"; var x := randf()
	if not (bo and E): if x < m.s * (0.55 if E else 1.0): return PIECE if bo else SCAT
	if m.has("o"): if randf() < (m.of if E else m.o): return ORBE
	if not _tot.has(k): var s := 0.0; for w in m.w: s += w; _tot[k] = s
	var j: float = m.j if (c >= 1 or m.g in ["amas", "partout", "paires"]) and c <= m.get("jmax", 9) else 0.0; if E and m.b == "grimpe": j = 0.0
	var vi: float = m.get("vide", 0.0) * (0.75 if E else 1.0); var q: float = randf() * (_tot[k] + j + vi)
	if q < j: return JOKER
	q -= j
	if q < vi: return VIDE
	q -= vi
	for i in m.w.size():
		if q < m.w[i]: return i
		q -= m.w[i]
	return 0
static func ecran(k: String, E := {}) -> Array:
	var m: Dictionary = M[k]; var L := []; var R: int = m.r; var unique: bool = m.g in ["lignes", "facons"]   # un seul symbole bonus par rouleau
	for c in m.c:
		var vu := false
		for r in R:
			if m.has("bord") and r == R - 1 and (c == 0 or c == m.c - 1): L.append(-1); continue
			var s := symbole(k, c, E); while s == SCAT and vu and unique: s = symbole(k, c, E)
			if s == SCAT: vu = true
			L.append(s)
	return L
static func valeur() -> float: return 10.0 if randf() < 0.03 else (50.0 if randf() < 0.006 else (500.0 if randf() < 0.0005 else float(tire(VAL))))

# ───── ce qui gagne : [{s, n, x, cases}]
static func gains(k: String, g: Array) -> Array:
	var f: String = M[k].g
	if f == "lignes": return _lignes(k, g)
	if f == "facons": return _facons(k, g)
	if f == "amas": return _amas(k, g)
	return _paires(k, g) if f == "paires" else _partout(k, g)
static func _lignes(k: String, g: Array) -> Array:
	var m: Dictionary = M[k]; var R: int = m.r; var L := []
	for l in (LIGNES4 if R == 4 else LIGNES3):
		var s := -1; var n := 0; var i := 0
		for c in 5:
			var v: int = g[c * R + l[c]]
			if v != JOKER:
				if v >= JOKER or v < 0 or (s >= 0 and v != s): break
				s = v
			n += 1
		if s < 0: s = m.w.size() - 1
		if n >= 3: L.append({"s": s, "n": n, "x": m.p[s][n - 3] * m.K, "cases": range(n).map(func(c): return c * R + l[c])})
	return L
static func _facons(k: String, g: Array) -> Array:
	var m: Dictionary = M[k]; var R: int = m.r; var L := []
	for s in m.w.size():
		var n := 0; var f := 1; var ca := []
		for c in m.c:
			var q := 0
			for r in R: if g[c * R + r] == s or g[c * R + r] == JOKER: q += 1; ca.append(c * R + r)
			if q == 0: break
			n += 1; f *= q
		if n >= 3: L.append({"s": s, "n": n, "f": f, "x": m.p[s][n - 3] * f * m.K, "cases": ca})
	return L
static func _partout(k: String, g: Array) -> Array:
	var m: Dictionary = M[k]; var L := []; var par := {}; var J := []
	for i in g.size():
		if g[i] == JOKER: J.append(i)
		elif g[i] >= 0 and g[i] < JOKER: par.get_or_add(g[i], []).append(i)
	for s in par:
		var n: int = par[s].size() + J.size()
		if n >= m.min: L.append({"s": s, "n": n, "x": m.p[s][2 if n >= m.min + 4 else (1 if n >= m.min + 2 else 0)] * m.K, "cases": par[s] + J})
	return L
static func _amas(k: String, g: Array) -> Array:
	var m: Dictionary = M[k]; var R: int = m.r; var L := []; var vu := {}
	for d in g.size():
		var s: int = g[d]
		if s < 0 or s >= JOKER or vu.has(d): continue
		var pile := [d]; var ici := {d: 1}; vu[d] = 1
		while pile:
			var i: int = pile.pop_back(); var c := i / R; var r := i % R
			for q in [[c - 1, r], [c + 1, r], [c, r - 1], [c, r + 1]]:
				if q[0] < 0 or q[0] >= m.c or q[1] < 0 or q[1] >= R: continue
				var o: int = q[0] * R + q[1]
				if ici.has(o) or (g[o] != s and g[o] != JOKER): continue
				ici[o] = 1; pile.append(o)
				if g[o] == s: vu[o] = 1
		if ici.size() >= m.min: L.append({"s": s, "n": ici.size(), "x": m.p[s] * m.K * (ici.size() - m.min + 1), "cases": ici.keys()})
	return L
static func _paires(k: String, g: Array) -> Array:   # deux moitiés côte à côte dans une paire de rouleaux
	var m: Dictionary = M[k]; var R: int = m.r; var L := []
	for c in [0, 2, 4]: for r in R:
		var a: int = g[c * R + r]; var z: int = g[(c + 1) * R + r]
		if (a >= JOKER and a != JOKER) or (z >= JOKER and z != JOKER) or (a != z and a != JOKER and z != JOKER): continue
		var s := a if a != JOKER else (z if z != JOKER else 5); L.append({"s": s, "n": 2, "x": m.p[s] * m.K, "cases": [c * R + r, (c + 1) * R + r]})
	return L

# ───── une partie. Rend {etapes: [{g, v, mm, gains, x, m}], x, bonus} ; les cases gagnantes éclatent et d'autres tombent dans « amas », « partout » et « paires »
static func tour(k: String, E := {}) -> Dictionary:
	var m: Dictionary = M[k]; var R: int = m.r; var g := ecran(k, E); var T := {"etapes": [], "x": 0.0, "bonus": false, "m": 1.0, "rab": 0}; var v := {}; var cascade: bool = m.g in ["amas", "partout", "paires"]; var mm: Dictionary = E.mm if E.has("mm") else {}; var mul := {}
	for i in E.get("fixes", {}): g[i] = JOKER
	if E and m.b == "grimpe":
		for c in range(1, m.c): if randf() < 0.13: var d := randi() % R; mul[c] = 2 + d; for r in d + 1: g[c * R + r] = JOKER
	for i in g.size(): _garnir(g, i, v)
	if not cascade and E.has("fixes"): for i in g.size(): if g[i] == JOKER: E.fixes[i] = 1
	for tr in 40:
		var L := gains(k, g); var et := {"g": g.duplicate(), "v": v.duplicate(), "mm": mm.duplicate(), "gains": L, "x": 0.0, "m": 1.0, "mul": mul}; T.etapes.append(et)
		if L and m.b == "balles" and (E or randf() < 0.22):   # le revolver tire sur les cases gagnantes
			var tirs := []; for n in tire([[1, 60], [2, 30], [3, 10]]): var i: int = (L.pick_random().cases as Array).pick_random(); mm[i] = minf(25.0, mm.get(i, 1.0) * float(tire([[2, 45], [3, 32], [5, 18], [10, 5]] if E else [[2, 50], [3, 28], [5, 15], [10, 7]]))); tirs.append(i)
			et.tirs = tirs; et.mm = mm.duplicate()
		for q in L:
			var f := 1.0
			if m.b == "cases": f = _somme(q.cases, mm)
			elif m.b == "balles" and mm: f = _produit(q.cases, mm, R)
			elif mul: for c in q.n: f *= mul.get(c, 1)
			q.x *= f; q.m = f; et.x += q.x
		if L and m.b == "monte": et.m = E.mult if E else 1.0; et.x *= et.m; if E: E.mult += 1.0
		T.x += et.x
		if L.is_empty() or not cascade: break
		var part := {}; for q in L: for i in q.cases: part[i] = 1
		if m.b == "cases": for i in part: mm[i] = minf(128.0, mm.get(i, 1.0) * 2.0)
		et.part = part.keys(); g = g.duplicate()
		var v2 := {}
		for c in m.c:
			var garde := []; for r in R: if not part.has(c * R + r): garde.append([g[c * R + r], v.get(c * R + r)])
			var man := R - garde.size()
			for r in R:
				var i: int = c * R + r
				if r < man: g[i] = symbole(k, c, E); _garnir(g, i, v2); continue
				g[i] = garde[r - man][0]
				if garde[r - man][1] != null: v2[i] = garde[r - man][1]
		v = v2
	g = T.etapes[-1].g; var o := 0.0; for i in g.size(): if g[i] == ORBE: o += v[i]
	if o > 0 and T.x > 0:   # les orbes : leur somme multiplie ; dans le bonus, elle s'ajoute à ce qui est déjà là
		if E: E.mult = (E.mult if E.mult > 1 else 0.0) + o; T.m = E.mult
		else: T.m = o
		T.x *= T.m
	var S := g.count(PIECE if m.b == "pieces" else SCAT); T.scat = S
	if S >= m.a and E: T.rab = 5
	elif S >= m.a: T.bonus = true
	elif E and S == m.a - 1 and m.b != "pieces" and randf() < 0.3: T.rab = 2
	if E: T.x = minf(T.x * kp(k), MAXI - E.total); E.total += T.x; E.reste += T.rab - 1; E.fait += 1
	T.x = minf(T.x, MAXI); return T
static func _garnir(g: Array, i: int, v: Dictionary) -> void:
	if g[i] == PIECE: v[i] = valeur()
	elif g[i] == ORBE: v[i] = float(tire(ORBES))
static func _somme(ca: Array, mm: Dictionary) -> float:
	var s := 0.0
	for i in ca: s += mm.get(i, 1.0)
	return maxf(1.0, s / ca.size() * (1.0 if mm.is_empty() else 1.35))
static func _produit(ca: Array, mm: Dictionary, R: int) -> float:
	var S := {}; var N := {}; var f := 1.0
	for i in ca: S[i / R] = S.get(i / R, 0.0) + mm.get(i, 1.0); N[i / R] = N.get(i / R, 0) + 1
	for c in S: f *= S[c] / N[c]
	return minf(f, 150.0)

# ───── les bonus
static func ouvrir(k: String, T: Dictionary) -> Dictionary:
	var m: Dictionary = M[k]; var E := {"mode": m.b, "reste": int(m.t), "total": 0.0, "mult": 1.0, "fait": 0}
	if m.b == "fixes":
		E.fixes = {}
		while E.fixes.size() < 3: E.fixes[randi_range(m.r, m.c * m.r - 1)] = 1
	match m.b:
		"cases": E.mm = {}; for i in m.c * m.r: E.mm[i] = 2.0
		"balles": E.mm = {}
		"pieces": var f: Dictionary = T.etapes[-1]; E.v = {}; for i in f.v: E.v[i] = f.v[i]; E.total += f.v[i] * kp(k)
	return E
const KB := {"viking": 0.303, "zeus": 1.89, "barillet": 1.42, "fortune": 1.88, "candy": 0.766, "filon": 1.55, "dragons": 0.143, "cosmic": 1, "bling": 1.29, "redk": 1.53, "labo": 1.55, "pharaon": 1.84, "anubis": 1.02, "noel": 0.059, "pirates": 0.83}
static func kp(k: String) -> float: return KB.get(k, 1.0)   # ce que vaut le bonus (réglé au simulateur)
## un tour du bonus « pièces » : les nouvelles restent et remettent le compteur à trois ; l'écran plein double tout
static func piocher(k: String, E: Dictionary) -> Array:
	var m: Dictionary = M[k]; var N := []; E.reste -= 1; E.fait += 1
	for i in m.c * m.r: if not E.v.has(i) and randf() < m.h: E.v[i] = valeur(); N.append(i); E.total += E.v[i] * kp(k)
	if N: E.reste = int(m.t)
	if E.v.size() == m.c * m.r: E.reste = 0; E.plein = true; E.total *= 2.0
	E.total = minf(E.total, MAXI); return N
static func derouler(k: String, E: Dictionary) -> float:
	for i in 400:
		if E.reste <= 0 or E.total >= MAXI: break
		if E.mode == "pieces": piocher(k, E)
		else: tour(k, E)
	return float(E.total)
static func image(k: String, s: int) -> String:
	var m: Dictionary = M[k]
	if s >= JOKER: return m.img[mini(s - JOKER, 2)] if s != VIDE else "stone"
	return m.sym[s] if m.has("sym") else "s%d" % s

# ───── le contrôle : ce que rend chaque machine
static func essai(L: Array, n: int) -> void:
	for k in L:
		var b := 0.0; var bo := 0.0; var nb := 0; var ga := 0; var top := 0.0; var t := Time.get_ticks_msec()
		for i in n:
			var T := tour(k); b += T.x; if T.x > 0: ga += 1
			if T.bonus: var x := derouler(k, ouvrir(k, T)); bo += x; nb += 1; top = maxf(top, x)
		print("MACHINE %-9s rend %5.1f %% (jeu %5.1f, bonus %5.1f) ; gagne 1 sur %.1f ; bonus 1 sur %d, moyenne x%.0f, record x%.0f ; %d ms" % [k, (b + bo) / n * 100, b / n * 100, bo / n * 100, float(n) / maxi(1, ga), n / maxi(1, nb), bo / maxi(1, nb), top, Time.get_ticks_msec() - t])
