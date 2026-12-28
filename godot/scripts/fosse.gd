class_name Fosse
## La Fosse, sous le casino : une cage, deux hommes, un seul ressort. Que des règles : qui se bat, la cote, le déroulé coup par coup, les paris.
## Tout se calcule à partir de l'heure et du numéro du combat : à plusieurs, chacun voit donc le même combat au même moment, sans rien s'envoyer.
## Décor : cage.gd, gestes : arene.gd, menus : pages_fosse.gd.
const DE := 22.0               # ouvert de 22 h à 4 h
const A := 4.0
const ENTREE := 200.0
const PARIS := 60.0            # secondes pour parier
const CYCLE := 160.0           # paris + combat + on nettoie
const FIN := 14.0              # après le dernier coup
const MARGE := 0.91            # la part de la maison
const MIN := 100.0
const MAX := 10000.0
const PLAFOND := 40000.0       # au-delà, dans la même nuit, le bookmaker ne prend plus tes paris
const TUYAU := 600.0
const AVANT := 40.0            # pari en plus : « fini avant 40 secondes »
const SURNOMS := ["Le Boucher", "La Mule", "Tonton", "Deux-Mains", "Le Corse", "Marteau", "Le Muet", "Béton", "La Scie", "Le Curé", "Kalach", "Dogue", "Le Notaire", "Sans-Dents", "Grizzli", "La Flèche", "Ciment", "Le Lillois", "Requin", "L’Enclume", "Vipère", "Le Forain", "Tank", "Le Gitan blond"]
const PRENOMS := ["Marek", "Yanis", "Dragan", "Steeve", "Bruno", "Idris", "Lucas", "Viktor", "Omar", "Franck", "Dylan", "Pavel", "Karim", "Tony", "Sacha", "Moussa", "Éric", "Goran", "Mehdi", "Jordan", "Milos", "Kévin", "Anton", "Rachid"]
const MODS := ["Sports_Male_02", "Male_Adult_10", "Male_Adult_18", "Male_Adult_13", "Male_Adult_14", "Male_Adult_01", "Male_Adult_08", "Male_Adult_04"]
const MAUX := [["Il cache une côte cassée. Il ne tiendra pas longtemps.", -3], ["Sa main droite est foutue, on l’a bandée serré.", -2], ["Il n’a pas dormi, il tremble.", -1], ["", 0], ["Il s’est entraîné comme jamais, celui-là.", 1], ["Il n’a rien à perdre : il se bat pour sa fille.", 2], ["On lui a donné quelque chose. Il ne sentira pas les coups.", 3]]

static func neuf() -> Dictionary: return {"jour": 0, "net": 0.0, "vus": 0, "gagnes": 0, "perdus": 0, "top": 0.0, "su": 0}
static func F() -> Dictionary:
	var v := Empire.V(); if not v.get("fosse") is Dictionary: v.fosse = neuf()
	var f: Dictionary = v.fosse; var n := nuit_de(v); if int(f.jour) != n: f.jour = n; f.net = 0.0
	return f
static func nuit_de(v: Dictionary) -> int: return int(v.jour) - int(float(v.heure) < 12.0)
static func ouvert(h: float) -> bool: return h >= DE or h < A

# ───── les combattants
static func _rng(a: int, b: int) -> RandomNumberGenerator: var g := RandomNumberGenerator.new(); g.seed = hash([a, b, "fosse"]); return g
static func lutteur(n: int, cote: int) -> Dictionary:
	var g := _rng(n, cote); var i := g.randi() % MODS.size(); var f := g.randi_range(0, 9)
	return {"n": "%s « %s »" % [PRENOMS[g.randi() % PRENOMS.size()], SURNOMS[g.randi() % SURNOMS.size()]], "mod": MODS[i], "force": g.randi_range(3, 9), "vite": g.randi_range(3, 9), "dur": g.randi_range(3, 9), "vic": g.randi_range(0, 6), "mal": 3 if f < 4 else [0, 1, 2, 4, 5, 6][f - 4], "soir": 0}
static func valeur(q: Dictionary) -> float: return q.force * 1.0 + q.vite * 0.9 + q.dur * 1.1 + q.vic * 0.35 - q.soir * 1.2
static func chance(a: Dictionary, b: Dictionary, tout: bool) -> float:   # celle de a. tout : avec ce que personne ne sait
	var d := valeur(a) - valeur(b); if tout: d += (MAUX[a.mal][1] - MAUX[b.mal][1]) * 1.7
	return clampf(1.0 / (1.0 + exp(-d / 4.6)), 0.06, 0.94)
static func cote(p: float) -> float: return maxf(1.05, snappedf(MARGE / p, 0.05))

static var _garde := {}
## le combat numéro n. Quatre combats de suite forment une série : celui qui sort vivant de la cage y retourne, plus fatigué, contre un nouveau
static func combat(n: int) -> Dictionary:
	if _garde.has(n): return _garde[n]
	var s := n - posmod(n, 4); var a := lutteur(s, 0); var c := {}
	for i in range(s, n + 1):
		var b := lutteur(i, 1); if b.mod == a.mod: b.mod = MODS[(MODS.find(b.mod) + 1) % MODS.size()]
		if b.n.get_slice(" ", 0) == a.n.get_slice(" ", 0): b.n = PRENOMS[(PRENOMS.find(b.n.get_slice(" ", 0)) + 5) % PRENOMS.size()] + b.n.substr(b.n.find(" "))
		c = _tirer(i, a, b)
		if i < n: a = c.L[c.g].duplicate(); a.vic += 1; a.soir += 1; a.mal = [3, 2, 3, 4][posmod(hash([i, s]), 4)]
	if _garde.size() > 12: _garde.clear()
	_garde[n] = c; return c
## qui gagne, puis tout le combat : [instant, qui frappe, geste, main, dégâts, paré, fait tomber, sonne]
static func _tirer(n: int, a: Dictionary, b: Dictionary) -> Dictionary:
	var g := _rng(n, 7); var p := chance(a, b, false); var win := 0 if g.randf() < chance(a, b, true) else 1; var E := []; var t := 2.4; var duree := g.randf_range(24.0, 66.0) - 14.0 * absf(p - 0.5); var serre := g.randf(); var der := -1; var main := 0
	while t < duree:
		var q := g.randf(); var qui := win if q < 0.55 else 1 - win; if der >= 0 and g.randf() < 0.35: qui = der   # il enchaîne
		var ge: int = [0, 0, 0, 1, 1, 2, 4 - 1][g.randi() % 7]; main = 1 - main; if ge == Coups.PIED: main = 1
		var par := g.randf() < 0.30 and ge != Coups.PIED; var tombe := not par and ge >= Coups.UPPERCUT and g.randf() < 0.30 and t < duree - 6.0
		E.append([t, qui, ge, main, Coups.G[ge][3] * (0.22 if par else 1.0) * g.randf_range(0.8, 1.2), par, tombe, false]); der = qui
		t += Coups.G[ge][0] * 1.35 + (2.9 if tombe else (0.10 if g.randf() < 0.5 else g.randf_range(0.5, 1.7)))
	E[-1][7] = E[-1][1] == win; t = maxf(t, E[-1][0] + 1.2)
	if E.size() > 1 and not E[-1][7]: E.append([t, win, Coups.CROCHET, 0, 1.2, false, false, true]); t += 1.2
	E.append([t, win, Coups.UPPERCUT, 1, 2.2, false, true, false])
	var S := [0.0, 0.0]; for e in E: S[1 - e[1]] += e[4]
	var reste := lerpf(0.50, 0.08, serre); for e in E: e[4] *= (100.0 if e[1] == win else 100.0 * (1.0 - reste)) / maxf(S[1 - e[1]], 1.0)
	return {"n": n, "L": [a, b], "p": p, "cotes": [cote(p), cote(1.0 - p)], "vite": cote(clampf(0.38 + absf(p - 0.5) * 0.5, 0.1, 0.9)), "g": win, "E": E, "fin": t, "r": g.randf() * TAU}

# ───── où en est le combat, à la seconde t après le gong
static func _bosse(x: float, l: float) -> float: return smoothstep(1.0, 0.0, absf(x) / l)
static func etat(c: Dictionary, t: float) -> Dictionary:
	var q := [{"pv": 100.0, "k": {}}, {"pv": 100.0, "k": {}}]; var u := minf(t, c.fin); var pres := 0.0; var au_sol := -1; var sang := 0.0
	for e in c.E:
		var D: float = Coups.G[e[2]][0] * 1.35; var x: float = t - e[0]; if x < -0.8: break
		var a: Dictionary = q[e[1]]; var v: Dictionary = q[1 - e[1]]; var ph := x / D + float(Coups.G[e[2]][1])
		if ph > 0 and ph < 1: a.k.merge({"frappe": (1.0 - ph) * D, "geste": e[2], "main": e[3]}, true)
		pres = maxf(pres, _bosse(x, 0.8)); if e[5] and x > -0.22 and x < 0.3: v.k.pare_t = 0.3
		if x < 0: continue
		v.pv = maxf(0.0, v.pv - e[4]); var ch := (0.4 if e[5] else 1.0) - x * 3.2; if ch > 0: v.k.merge({"choc": ch, "ou": Coups.G[e[2]][5], "sens": 1.0 if e[3] == 0 else -1.0}, true)
		if e[7] and x < 1.2: v.k.etourdi = 1.0
		if e[6]:
			if e[0] < c.fin: u -= clampf(x, 0.0, 2.6)
			if x < 2.6 or e[0] >= c.fin: au_sol = 1 - e[1]; pres = maxf(pres, 0.35)
		if not e[5]: sang += e[4]
	# ils tournent l'un autour de l'autre ; on s'arrête quand l'un est à terre
	var an: float = c.r + 0.33 * u + 0.8 * sin(0.41 * u); var m := Vector2(sin(0.31 * u + c.r) * 1.15, cos(0.23 * u + c.r * 2.0) * 1.15); var d := Vector2(sin(an), cos(an)); var ec := lerpf(1.72, 1.12, pres)
	var entre := smoothstep(0.0, 1.6, t); m *= entre; ec = lerpf(5.0, ec, entre) if t < 1.6 else ec   # chacun part de son coin
	if t < 1.6: d = Vector2(-1, 0).slerp(d, entre)
	for i in 2: var s := 1.0 if i == 0 else -1.0; q[i].p = m + d * ec / 2 * s; q[i].yaw = atan2(-d.x * s, -d.y * s)
	return {"q": q, "sol": au_sol, "sang": sang, "fini": t >= c.fin}

# ───── les paris
static func potentiel() -> bool: return F().net < PLAFOND
static func parier(c: Dictionary, sur: String, x: float) -> Dictionary:   # sur : "0", "1" ou "vite"
	if x < MIN or x > MAX or not potentiel() or not Empire.payer(x, false, "sale"): return {}
	return {"n": c.n, "sur": sur, "x": x, "c": c.vite if sur == "vite" else c.cotes[int(sur)]}
static func gagne(c: Dictionary, sur: String) -> bool: return c.fin < AVANT if sur == "vite" else int(sur) == c.g
## rend ce qui est touché (0 : perdu)
static func regler(c: Dictionary, B: Dictionary) -> float:
	var f := F(); if not gagne(c, B.sur): f.perdus += 1; f.net -= B.x; return 0.0
	var r: float = roundf(B.x * B.c); f.gagnes += 1; f.net += r - B.x; f.top = maxf(f.top, r - B.x); return r
## le soigneur parle : ce qu'il a vu sur l'un des deux, ou rien
static func tuyau(c: Dictionary) -> String:
	if not Empire.payer(TUYAU, false, ""): return ""
	var f := F(); f.su = c.n; return su(c)
static func su(c: Dictionary) -> String:
	var a: int = c.L[0].mal; var b: int = c.L[1].mal; var i := 0 if absi(a - 3) >= absi(b - 3) else 1; var m: int = c.L[i].mal
	return "« Rien à dire. Les deux sont en forme, tu paries au hasard. »" if m == 3 else "« %s ? %s »" % [c.L[i].n.get_slice(" ", 0), MAUX[m][0]]
