class_name Cour extends RefCounted
## La promenade : personne n'est là par hasard. Les hommes vont par groupes, par clan ; un groupe a une occupation, tient un endroit, puis change.
## Dans un cercle un seul parle, les autres le regardent. À la muscu on passe chacun son tour, à la cantine on fait la queue, sur la piste on marche côte à côte.
## Lancée par detenu.gd (`pas`) ; chaque homme garde son `but`, son `cap` et sa pose, c'est Detenu._vivre qui le fait marcher.
const PARTS := [["cartes", 4], ["foot", 6], ["tour", 3], ["cercle", 4], ["banc", 3], ["basket", 4], ["cercle", 5], ["tour", 2], ["halt", 3], ["cartes", 4], ["bancs", 3], ["traction", 3], ["cercle", 3], ["cantine", 3], ["tour", 2], ["banc", 3], ["cercle", 4], ["cartes", 4], ["bancs", 3], ["mur", 2], ["tel", 1], ["cercle", 3]]
const COIN := [Vector3(-10.5, 0, 68.2), Vector3(-16.5, 0, 72.6), Vector3(-6.2, 0, 72.0), Vector3(4.6, 0, 60.4), Vector3(4.4, 0, 51.0), Vector3(-1.4, 0, 58.6), Vector3(-11.6, 0, 74.4)]
const NB := {"cartes": 3, "cercle": 7, "banc": 2, "bancs": 3, "tour": 4, "foot": 1, "basket": 1, "halt": 1, "traction": 1, "cantine": 1, "tel": 1, "mur": 1}
const TOUR := [Vector3(-21.8, 0, 47.4), Vector3(21.8, 0, 47.4), Vector3(21.8, 0, 78.2), Vector3(-21.8, 0, 78.2)]
const ROULE := {"banc": 26.0, "traction": 20.0, "halt": 34.0, "cantine": 9.0}      # au bout de combien de temps on passe son tour
var D: Detenu
var G: Array = []              # {k, i, m: [noms], t, r (tour de rôle), tr, dit, td, s}
var ball: MeshInstance3D
var _b := {}
func _init(d: Detenu) -> void: D = d
static func clans() -> Array:     # chaque caïd a les siens
	var C := []; var L := Taule.GARS.filter(func(q): return q[4] != "caïd"); for q in Taule.GARS: if q[4] == "caïd": C.append([q[0]])
	for i in L.size(): C[i % C.size()].append(L[i][0])
	return C
func groupe(nom: String) -> Dictionary: var i := G.find_custom(func(g): return nom in g.m); return G[i] if i >= 0 else {}
func _libre(k: String, sauf = null) -> int:
	var L := range(NB[k]).filter(func(i): return not G.any(func(g): return g != sauf and g.k == k and g.i == i)); return L.pick_random() if L else -1
func ouvrir() -> void:
	G = []; var H := []; for C in clans(): for n in C: if hash(n) % 7 and not D.hs(D.gars[n]): H.append(n)
	for p in PARTS:
		if H.is_empty(): break
		var i := _libre(p[0]); if i < 0: continue
		var m := H.slice(0, p[1]); H = H.slice(p[1]); if m.size() == 1 and p[0] == "cercle": G[-1].m.append(m[0]); continue
		G.append({"k": p[0], "i": i, "m": m, "t": randf_range(40, 110), "r": 0, "tr": randf_range(8, 24), "dit": 0, "td": 0.0, "s": randf() * 140.0})
	for g in G: for z in g.m.size(): var q: Dictionary = D.gars[g.m[z]]; D._quitter(q); q.fait = {}; var S := place(g, z); q.x = S[0].x; q.y = 0.0; q.z = S[0].z; q.yaw = S[1] if S[1] != null else 0.0; q.but = S[0]; q.t = 9.0
	_b = {}
func fermer() -> void: G = []; for b in D.P.barres: b.visible = true
static func long_tour() -> float: return 2 * (43.6 + 30.8)
static func piste(s: float) -> Array:    # [où, vers où]
	s = fposmod(s, long_tour()); for i in 4:
		var a: Vector3 = TOUR[i]; var b: Vector3 = TOUR[(i + 1) % 4]; var l := a.distance_to(b); if s < l: return [a.lerp(b, s / l), (b - a) / l]
		s -= l
	return [TOUR[0], Vector3.RIGHT]
## la place du z-ième du groupe : [où, tourné vers, pose]
func place(g: Dictionary, z: int) -> Array:
	var P := D.P; var n: int = g.m.size(); var u: int = (z + int(g.r)) % n; var z0: float = P.pts.cantine.z - 1.1; var i: int = g.i
	match g.k:
		"cercle":
			var a := TAU * z / n + float(hash(g.m[0]) % 100) * 0.06; var r := 0.62 + 0.13 * n; return [COIN[i] + Vector3(sin(a), 0, cos(a)) * r, a + PI, ""]
		"cartes":
			var x := -20.0 + i * 5.4; if z < 4: var s := 1.0 if z % 2 else -1.0; return [Vector3(x + (0.42 if z < 2 else -0.42) * s, 0, z0 + 2.6 + s * 0.8), PI if s > 0 else 0.0, "assis"]
			return [Vector3(x + 1.3, 0, z0 + 2.6), -PI / 2, ""]
		"banc":
			var c: Vector3 = P.pts["couche%d" % i]; if u == 0: return [Vector3(c.x, 0, c.z), 0.0, "developpe"]
			return [Vector3(c.x, 0, c.z - 2.25), 0.0, "pret"] if u == 1 else [Vector3(c.x + (-1.25 if i == 0 else 1.25), 0, c.z - 0.7), PI / 2 if i == 0 else -PI / 2, ""]
		"halt": var c: Vector3 = P.pts.halt[0]; return [[c + Vector3(1.0, 0, -0.15), 2.8, "curls"], [c + Vector3(2.2, 0, -0.5), 3.5, "epaules"], [c + Vector3(1.6, 0, -1.7), 0.0, ""]][mini(u, 2)]
		"traction": var c: Vector3 = P.pts.traction[1]; return [[c, 0.0, "traction"], [c + Vector3(-0.8, 0, 1.6), PI - 0.45, ""], [c + Vector3(0.7, 0, 1.7), PI + 0.4, ""]][mini(u, 2)]
		"bancs": var c := Vector3([-14.0, -19.0, -7.0][i], 0, 77.4); return [[c + Vector3(-0.4, 0, 0), PI, "assis_bas"], [c + Vector3(0.4, 0, 0), PI, "assis_bas"], [c + Vector3(0.1, 0, -1.5), 0.0, ""]][mini(z, 2)]
		"cantine": return [P.pts.cantine + Vector3(0.1 * (u % 2), 0, 0.15 + 0.85 * u), PI, ""]
		"tel": return [Vector3(-11.4, 0, z0 + 0.62), PI, "phone"]
		"mur": return [Vector3(20.3, 0, 59.4 + 1.1 * z), -PI / 2 - 0.35 + 0.7 * z, "fume"]
		"foot": var F := [Vector3(-6, 0, -2), Vector3(-1.5, 0, 3.2), Vector3(3.2, 0, -3.4), Vector3(6.8, 0, 1.8), Vector3(0.5, 0, -0.6), Vector3(-4.2, 0, 2.4)]; return [Vector3(12.0, 0, 70.5) + F[z % 6], null, "foot"]
		"basket": var F := [Vector3(1.4, 0, 1.0), Vector3(4.6, 0, -2.4), Vector3(3.6, 0, 2.6), Vector3(-1.0, 0, -1.8)]; return [Vector3(-12.5, 0, 57.5) + F[z % 4], null, "ballon"]
		"tour":
			var q := piste(g.s - 0.9 * (z / 3)); var d: Vector3 = q[1]; var r := Vector3(-d.z, 0, d.x); return [q[0] + r * (0.42 if n == 2 else 0.72) * (z % 3 - (0.5 if n == 2 else 1.0)) * (2.0 if n == 2 else 1.0), atan2(d.x, d.z), "marche"]
	return [Vector3.ZERO, 0.0, ""]
func arrive(q: Dictionary) -> bool: return Vector2(q.but.x - q.x, q.but.z - q.z).length() < 0.6
## quelqu'un prend la place (toi) : le groupe s'en va ailleurs, tous ensemble
func ceder(k: String, i: int) -> void:
	for g in G: if g.k == k and (g.i == i or NB[k] == 1): _changer(g)
func _changer(g: Dictionary) -> void:
	if g.k == "banc": D.P.barres[g.i].visible = true
	var n: int = g.m.size(); var L := []
	for k in NB: if k != g.k and k not in ["tel", "mur", "foot", "basket"] and _libre(k, g) >= 0 and (n == 4 or k != "cartes") and (n >= 3 or k in ["tour", "bancs", "cantine"]) and (n <= 3 or k in ["cercle", "cartes"]): L.append(k)
	g.t = randf_range(50, 120); if L.is_empty(): return
	g.k = L.pick_random(); g.i = _libre(g.k, g); g.r = 0; g.tr = ROULE.get(g.k, 30.0); g.dit = 0
	if g.k == "tour": var p: Vector3 = D.lieu(D.gars[g.m[0]]); var m := 1e9; for s in range(0, int(long_tour()), 3): var e: float = p.distance_to(piste(s)[0]); if e < m: m = e; g.s = float(s)
func pas(dt: float) -> void:
	if D.T.moment() != "promenade" or not D.en_cour(): if G: fermer()
	if D.T.moment() != "promenade" or not D.en_cour(): return
	if G.is_empty(): ouvrir()
	for g in G:
		var M: Array = g.m.map(func(n): return D.gars[n]); var ok: Array = M.filter(func(q): return D.libre(q) and not q.has("cercle")); if ok.is_empty(): continue
		var la := ok.all(arrive); g.t -= dt if la else 0.0; if g.t <= 0 and not g.k in ["foot", "basket", "tel", "mur"]: _changer(g)
		if ROULE.has(g.k) and la: g.tr -= dt; if g.tr <= 0: g.tr = ROULE[g.k] * randf_range(0.8, 1.3); g.r = int(g.r) + 1
		if g.k == "tour" and la: g.s += 1.12 * dt
		# la conversation : l'un parle, un autre lui répond
		g.td -= dt; if g.td <= 0: g.td = randf_range(2.6, 7.0); var d0: int = g.dit; g.dit = randi() % M.size(); if g.dit == d0: g.dit = (d0 + 1) % M.size()
		var or_: Dictionary = M[g.dit]
		for z in M.size():
			var q: Dictionary = M[z]; if not q in ok: continue
			var S := place(g, z); q.but = S[0]; q.cap = S[1]; q.t = 9.0; q.vi = 1.0 if g.k == "tour" else 1.05; var an: String = S[2]; var parle: bool = z == g.dit and M.size() > 1 and arrive(or_)
			if an in ["", "pret"]: an = "parle" if parle else ""
			if an == "ballon": an = ""
			elif an == "marche": an = ""
			q.an = an; q.vers = null
			if g.k in ["foot", "basket"]: continue
			if M.size() > 1 and not S[2] in ["developpe", "traction", "curls", "epaules", "phone"]:
				if g.k in ["banc", "traction"]: q.vers = D.lieu(M[(M.size() - int(g.r) % M.size()) % M.size()]) + Vector3.UP * (0.7 if g.k == "banc" else 2.0)
				else: var o: Dictionary = M[(z + 1 + int(D._t / 3.0) % maxi(1, M.size() - 1)) % M.size()] if z == g.dit else or_; q.vers = D.lieu(o) + Vector3.UP * (1.15 if o.an.begins_with("assis") else 1.58)
			# aux cartes, chacun pose la sienne
			if g.k == "cartes" and arrive(q):
				q.tc = q.get("tc", randf() * 6.0) - dt; if q.tc <= 0: q.tc = randf_range(5.0, 12.0); q.fait = {"k": "pose", "t": 0.0, "d": Gestes.duree("pose")}
	for g in G: if g.k == "banc": var u: Dictionary = D.gars[g.m[(g.m.size() - int(g.r) % g.m.size()) % g.m.size()]]; D.P.barres[g.i].visible = not (u.an == "developpe" and arrive(u) and D.libre(u)) and not (D.exo and D.exo.k == "banc" and D.exo.i == g.i)
	_ballon(dt)
## le ballon de basket : dribblé, passé, tiré
func _ballon(dt: float) -> void:
	var i := G.find_custom(func(g): return g.k == "basket"); if i < 0: return
	if ball == null or not is_instance_valid(ball): ball = Sorties.ballon(); ball.top_level = false; D.P.add_child(ball)
	var M: Array = G[i].m; if _b.is_empty(): _b = {"qui": 0, "t": 2.0, "vol": -1.0, "a": Vector3.ZERO, "z": Vector3.ZERO, "but": -1}
	var q: Dictionary = D.gars[M[_b.qui % M.size()]]; var pan: Vector3 = D.P.pts.panier; var tous := M.map(func(n): return D.gars[n])
	for o in tous: if D.libre(o): o.vers = ball.position; o.cap = atan2(ball.position.x - o.x, ball.position.z - o.z)
	if not D.libre(q) or D.exo and D.exo.k == "basket": ball.visible = not (D.exo and D.exo.k == "basket"); _b.qui = (_b.qui + 1) % M.size(); return
	ball.visible = true
	if _b.vol >= 0.0:
		_b.vol += dt; var tir: bool = _b.but < 0; var du := 1.0 if tir else 0.55; var x: float = _b.vol / du
		if x < 1.0: ball.position = (_b.a as Vector3).lerp(_b.z, x) + Vector3.UP * sin(x * PI) * (1.5 if tir else 0.5); return
		if tir and x < 2.2: var y := absf(cos((x - 1.0) * 4.5)) * 2.6 * exp(-(x - 1.0) * 1.5); ball.position = (_b.z as Vector3) + Vector3(-1.6 * (x - 1.0), 0, 0.5 * (x - 1.0)); ball.position.y = maxf(0.12, 0.12 + y); return
		_b.vol = -1.0; _b.qui = _b.but if _b.but >= 0 else (_b.qui + 1) % M.size(); _b.t = randf_range(1.6, 4.0); return
	q.an = "dribble"; q.cap = atan2(pan.x - q.x, pan.z - q.z); var h := absf(sin(Time.get_ticks_msec() * 0.0058)); var c := Vector3(sin(q.yaw), 0, cos(q.yaw)); var r := Vector3(-c.z, 0, c.x)
	ball.position = Vector3(q.x, 0.12 + 0.68 * h, q.z) + c * 0.42 + r * 0.30; _b.t -= dt; if _b.t > 0: return
	_b.a = Vector3(q.x, 1.7, q.z) + c * 0.3; _b.vol = 0.0; _b.but = -1 if randf() < 0.4 else (_b.qui + 1 + randi() % (M.size() - 1)) % M.size(); q.an = "tir"
	_b.z = pan + Vector3(randf_range(-0.05, 0.05), 0, randf_range(-0.3, 0.3)) if _b.but < 0 else Vector3(D.gars[M[_b.but]].x, 1.25, D.gars[M[_b.but]].z)
