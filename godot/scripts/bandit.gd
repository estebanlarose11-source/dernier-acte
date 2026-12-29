class_name Bandit extends Control
## L'écran d'une machine à sous pendant qu'on y joue : les rouleaux tournent, les symboles éclatent et retombent, les multiplicateurs, les bonus.
## Rien n'est décidé ici : Machines tire toute la partie d'avance (prevoir), Bandit la montre étape par étape.
const Z := Vector2(1024, 768)
var k := ""
var m := {}
var co := Color.WHITE
var mise := 10.0
var g: Array = []
var v := {}                    # ce que porte une pièce ou un orbe
var mm := {}                   # multiplicateur d'une case
var mul := {}                  # multiplicateur d'un rouleau
var fixes := {}
var dy: Array = []             # décalage d'une case, en cases
var tl: Array = []             # taille d'une case
var clair := {}                # les cases qui gagnent
var lignes: Array = []
var vises := {}                # les impacts du revolver
var tourne := -1.0             # temps depuis le départ des rouleaux
var arret: Array = []
var bonus := {}                # {n: titre, reste, total, mult}
var gain := 0.0
var vu := 0.0                  # le compteur, qui rattrape le gain
var mot := ""
var mot_t := 0.0
var grand := []                # [titre, dessous, temps]
var eclats: Array = []
var vite := 1.0
var occupe := false
var regles := false            # le tableau des gains
var t := 0.0
var sons: Sons
var ou = null                  # où l'on entend la machine
var _p: Texture2D
var _f: Texture2D
signal fini
signal gros                    # un vrai gros gain : la salle le voit
func _init(k0: String, s0: Sons = null) -> void: k = k0; m = Machines.M[k]; sons = s0; co = Color(m.co); _p = Casino.image(k); _f = Casino.image(k + "_fond"); size = Z; Hud.polices(); g = Machines.ecran(k, {}); _neuf()
func _neuf() -> void: dy.resize(g.size()); dy.fill(0.0); tl.resize(g.size()); tl.fill(1.0); arret.resize(m.c); arret.fill(0.0)
static func prevoir(k0: String) -> Dictionary:   # toute la partie, bonus compris : {T, E, B: [{T ou N, E}], x}
	var T := Machines.tour(k0); var P := {"T": T, "B": [], "x": float(T.x)}
	if T.bonus:
		var E := Machines.ouvrir(k0, T); P.E = E.duplicate(true)
		for i in 400:
			if E.reste <= 0 or E.total >= Machines.MAXI: break
			if E.mode == "pieces": var N := Machines.piocher(k0, E); P.B.append({"N": N, "E": E.duplicate(true)})
			else: var q := Machines.tour(k0, E); P.B.append({"T": q, "E": E.duplicate(true)})
		P.x += E.total
	return P
func _son(n: String, vol := 0.0, ton := 0.03) -> void: if sons: sons.jouer(n, ou, vol, ton)
func _at(s: float) -> void:
	var x := 0.0
	while x < s and is_inside_tree(): await get_tree().process_frame; x += get_process_delta_time() * vite
func _anime(s: float, f: Callable) -> void:   # f(0 à 1) pendant s secondes
	var x := 0.0
	while x < s and is_inside_tree(): await get_tree().process_frame; x += get_process_delta_time() * vite; f.call(minf(1.0, x / s))

# ───── la partie
func jouer(P: Dictionary, x: float) -> void:
	occupe = true; regles = false; mise = x; gain = 0.0; vu = 0.0; bonus = {}; fixes = {}; mm = {}; mul = {}; grand = []; clair = {}; lignes = []; vises = {}
	await _tour(P.T, 1.0)
	if P.B or P.has("E"):
		clair = {}; for i in g.size(): if g[i] in [Machines.SCAT, Machines.PIECE]: clair[i] = 1
		_son("c_bonus"); await _at(1.0); var pi: bool = m.b == "pieces"; await _annonce("BONUS", "Les pièces restent. Trois essais" if pi else "%d tours gratuits" % int(m.t), 2.0); clair = {}
		bonus = {"reste": int(P.E.reste), "total": P.E.total * mise, "mult": P.E.mult}; fixes = P.E.get("fixes", {}).duplicate(); mm = P.E.get("mm", {}).duplicate(); var base := gain
		if pi: v = P.E.v.duplicate(); for i in g.size(): g[i] = Machines.PIECE if v.has(i) else -2
		for q in P.B:
			if not is_inside_tree(): return
			if q.has("N"): await _pioche(q)
			else: await _tour(q.T, Machines.kp(k), q.E)
			bonus.reste = int(q.E.reste); bonus.total = q.E.total * mise; bonus.mult = q.E.mult; gain = base + bonus.total
		if P.B and P.B[-1].E.get("plein", false): _son("c_gros"); await _annonce("ÉCRAN PLEIN", "Tout est doublé", 2.0)
		_son("c_gros"); await _annonce("TOTAL DU BONUS", Campagne.eur(bonus.total), 2.6); bonus = {}; fixes = {}; mm = {}; if pi: g = Machines.ecran(k, {}); v = {}; _neuf()
	gain = P.x * mise; if P.x >= 20.0 and not P.B: _son("c_gros"); gros.emit(); _pluie(80); await _annonce("ÉNORME !" if P.x >= 100 else "GROS GAIN", Campagne.eur(gain), 2.2)
	elif P.x > 0: _son("c_gain")
	await _at(0.15); occupe = false; fini.emit()
func _annonce(a: String, b: String, s: float) -> void: grand = [a, b, 0.0]; await _anime(s, func(_x): grand[2] += get_process_delta_time() * vite); grand = []
func _tour(T: Dictionary, f: float, E := {}) -> void:
	clair = {}; lignes = []; vises = {}; mul = {}; var e0: Dictionary = T.etapes[0]; var tombe: bool = m.g in ["amas", "partout", "paires"]; var x := 0.0; var avant := gain
	if tombe: await _chute(e0.g, e0.v, {}, true)
	else: await _rouleaux(e0.g, e0.v)
	mul = e0.get("mul", {}); if E.has("fixes"): fixes = E.fixes.duplicate()
	for n in T.etapes.size():
		var e: Dictionary = T.etapes[n]; if not is_inside_tree(): return
		if e.has("tirs"):
			for i in e.tirs: vises[i] = 0.0; mm[i] = e.mm.get(i, 1.0); _son("tir_p38", -14); await _at(0.28)
		mm = e.mm.duplicate() if m.b in ["cases", "balles"] else mm
		if e.gains:
			for q in e.gains: for i in q.cases: clair[i] = 1
			if m.g == "lignes": lignes = e.gains.map(func(q): return q.cases)
			x += e.x * f; gain = avant + x * mise; mot = "+ %s%s" % [Campagne.eur(e.x * f * mise), "   × %d" % int(e.m) if e.m > 1 else ""]; mot_t = 0.0; _son("c_point", 0, 0.0); await _at(0.75)
		if not e.has("part") or n + 1 >= T.etapes.size(): break
		for i in e.part: _eclate(i)
		_son("c_eclat"); await _anime(0.16, func(a): for i in e.part: tl[i] = 1.0 - a)
		clair = {}; var h: Dictionary = T.etapes[n + 1]; var pa := {}; for i in e.part: pa[i] = 1
		await _chute(h.g, h.v, pa, false)
	if T.m > 1 and T.x > 0:
		clair = {}; for i in g.size(): if g[i] == Machines.ORBE: clair[i] = 1; _eclate(i)
		mot = "× %d" % int(T.m); mot_t = 0.0; _son("c_bonus", -6); await _at(0.9)
	if T.x > 0: gain = avant + T.x * mise
	if T.get("rab", 0) > 0 and E: mot = "+ %d tours" % T.rab; mot_t = 0.0; _son("c_bonus", -6); await _at(0.8)
	if E: await _at(0.25)
## les rouleaux : ils s'arrêtent l'un après l'autre ; s'il ne manque qu'un symbole pour le bonus, les derniers font attendre
func _rouleaux(h: Array, hv: Dictionary) -> void:
	var R: int = m.r; var s := 0; var a := 0.42; var but: int = Machines.PIECE if m.b == "pieces" else Machines.SCAT
	for c in m.c: arret[c] = a; for r in R: if h[c * R + r] == but: s += 1
	s = 0
	for c in m.c:
		a += 0.17 + (0.9 if s >= m.a - 1 and s < m.a else 0.0); arret[c] = a; for r in R: if h[c * R + r] == but: s += 1
	tourne = 0.0; var fait := 0; var fin: float = arret[-1]; var v0 := hv.duplicate()
	while tourne < fin + 0.18 and is_inside_tree():
		await get_tree().process_frame; tourne += get_process_delta_time() * vite
		while fait < m.c and tourne >= arret[fait]:
			for r in R: var i: int = fait * R + r; g[i] = h[i]; if v0.has(i): v[i] = v0[i]
			_son("c_rouleau", 0, 0.05); if range(R).any(func(r): return h[fait * R + r] == but): _son("c_point", -5, 0.0)
			fait += 1
	g = h.duplicate(); v = v0; tourne = -1.0; dy.fill(0.0)
## les cases tombent : celles de « part » ont disparu, ce qui est au-dessus descend ; tout : l'écran entier est neuf
func _chute(h: Array, hv: Dictionary, part: Dictionary, tout: bool) -> void:
	var R: int = m.r; var d0 := []; d0.resize(h.size()); d0.fill(0.0)
	if tout: await _anime(0.16, func(a): for i in dy.size(): dy[i] = a * a * (R + 1.0))
	for c in m.c:
		var garde := range(R).filter(func(r): return not part.has(c * R + r)); var man := R - garde.size()
		for r in R: d0[c * R + r] = -float(R + 1) - c * 0.55 if tout else (float(garde[r - man] - r) if r >= man else -float(man) - 0.4)
	g = h.duplicate(); v = hv.duplicate(); tl.fill(1.0); var d := 0.36 if not tout else 0.42
	await _anime(d, func(a): for i in dy.size(): dy[i] = d0[i] * (1.0 - a * a) if a < 1.0 else 0.0)
	dy.fill(0.0); _son("c_rouleau", -2)
func _pioche(q: Dictionary) -> void:   # le bonus des pièces : les cases vides clignotent, les nouvelles pièces se posent
	_son("c_rouleau", -6); tourne = 0.0; arret.fill(0.45); await _anime(0.45, func(a): tourne = a * 0.44); tourne = -1.0
	for i in q.N: v[i] = q.E.v[i]; g[i] = Machines.PIECE; tl[i] = 1.6; clair[i] = 1; _eclate(i)
	if q.N: _son("c_point", 0, 0.0); await _anime(0.22, func(a): for i in q.N: tl[i] = 1.6 - 0.6 * a)
	await _at(0.35 if q.N else 0.12); clair = {}
func _pluie(n: int) -> void: for i in n: eclats.append({"p": Vector2(randf() * Z.x, -randf() * 300), "v": Vector2(randf_range(-40, 40), randf_range(200, 480)), "t": randf_range(1.6, 2.6), "c": [Hud.OR, co, Color.WHITE][i % 3], "z": randf_range(4, 10), "g": 260.0})
func _eclate(i: int) -> void:
	var p := centre(i); for n in 9: var a := randf() * TAU; eclats.append({"p": p, "v": Vector2(cos(a), sin(a)) * randf_range(80, 300), "t": randf_range(0.3, 0.6), "c": co if n % 2 else Hud.IVOIRE, "z": randf_range(3, 7), "g": 300.0})

# ───── le dessin
func grille() -> Rect2:
	var c := minf(940.0 / m.c, 556.0 / m.r); var w := minf(940.0 / m.c, c * 1.18); return Rect2((Z.x - w * m.c) / 2, 96 + (556 - c * m.r) / 2, w * m.c, c * m.r)
func centre(i: int) -> Vector2: var G := grille(); return G.position + Vector2((i / int(m.r) + 0.5) * G.size.x / m.c, (i % int(m.r) + 0.5) * G.size.y / m.r)
func _process(dt: float) -> void:
	t += dt; mot_t += dt * vite; vu = lerpf(vu, gain, 1.0 - exp(-dt * 9.0 * vite)); if absf(gain - vu) < 0.6: vu = gain
	for i in vises: vises[i] += dt
	for e in eclats: e.t -= dt; e.v.y += e.g * dt; e.p += e.v * dt
	eclats = eclats.filter(func(e): return e.t > 0); queue_redraw()
func _ecrit(p: Vector2, s: String, z: int, c: Color, f: Font = null, bord := 0) -> void:   # centré
	f = f if f else Hud.T1; var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var q := p + Vector2(-w / 2, (f.get_ascent(z) - f.get_descent(z)) / 2)
	if bord: draw_string_outline(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, bord, Color(0.03, 0.01, 0.03, c.a))
	draw_string(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)
func _indice(s: int) -> int: var n: int = m.w.size(); return s if s < Machines.JOKER else n + {Machines.JOKER: 0, Machines.SCAT: 1, Machines.PIECE: 2, Machines.ORBE: 2, Machines.VIDE: 3}[s]
func _symbole(i: int, s: int, p: Vector2, d: Vector2, z := 1.0, a := 1.0) -> void:
	if s < 0 or z <= 0: return
	var n := _indice(s); var q := minf(d.x, d.y) * 0.96 * z; draw_texture_rect_region(_p, Rect2(p - Vector2(q, q) / 2, Vector2(q, q)), Rect2(n % 5 * 192, n / 5 * 192, 192, 192), Color(1, 1, 1, a))
	if i >= 0 and v.has(i):
		var x: float = v[i]; var tx: String = "×%d" % int(x) if s == Machines.ORBE else Machines.LOTS.get(x, Campagne.eur(maxf(1.0, x * Machines.kp(k) * mise))); _ecrit(p + Vector2(0, q * 0.04), tx, int(q * (0.36 if tx.length() < 4 else (0.27 if tx.length() < 6 else 0.21))), Color(1, 0.97, 0.80, a), null, 9)
func _boite(r: Rect2, c: Color, bord: Color, ray := 14, ep := 3) -> void: var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = bord; s.set_border_width_all(ep); s.set_corner_radius_all(ray); s.anti_aliasing = true; draw_style_box(s, r)
func _draw() -> void:
	draw_texture_rect(_f, Rect2(Vector2.ZERO, Z), false, Color(1.5, 1.5, 1.5)); var G := grille(); var R: int = m.r; var d := Vector2(G.size.x / m.c, G.size.y / R)
	_boite(G.grow(10), Color(0.02, 0.015, 0.03, 0.72), co.lerp(Color.WHITE, 0.15), 18, 4); _ecrit(Vector2(Z.x / 2, 48), String(m.n).to_upper(), 52, Hud.IVOIRE, null, 12)
	for c in range(1, m.c): draw_line(G.position + Vector2(c * d.x, 4), G.position + Vector2(c * d.x, G.size.y - 4), Color(1, 1, 1, 0.07), 2)
	for i in mm: if mm[i] > 1: var p := centre(i); _boite(Rect2(p - d * 0.48, d * 0.96), Color(co, 0.22), Color(co, 0.6), 8, 2)
	# les cases ; ce qui dépasse de la grille est caché par un masque dessiné après
	for c in m.c:
		var roule: bool = tourne >= 0 and tourne < arret[c] and m.g in ["lignes", "facons"] and not (bonus and m.b == "pieces")
		if roule:
			var pos: float = tourne * 17.0; var fr := fposmod(pos, 1.0)
			for r in range(-1, R): var s: int = absi(hash(Vector2i(c * 7 + 3, int(pos) - r + 90))) % int(m.w.size()); _symbole(-1, s, G.position + Vector2((c + 0.5) * d.x, (r + 0.5 + fr) * d.y), d, 0.96, 0.78)
			if c > 0 and arret[c] - arret[c - 1] > 0.6 and tourne > arret[c - 1]: draw_rect(Rect2(G.position + Vector2(c * d.x, 0), Vector2(d.x, G.size.y)), Color(co, 0.18 + 0.14 * sin(t * 22)))
			continue
		var rebond := 0.0; if tourne >= arret[c] and tourne < arret[c] + 0.16: rebond = 0.16 * sin((tourne - arret[c]) / 0.16 * PI)
		for r in R:
			var i: int = c * R + r; var s: int = g[i]; var p := centre(i) + Vector2(0, (dy[i] + rebond) * d.y); if p.y < G.position.y - d.y or p.y > G.end.y + d.y: continue
			if s == -2 or (tourne >= 0 and bonus and m.b == "pieces" and not v.has(i)): draw_circle(p, minf(d.x, d.y) * (0.10 + 0.03 * sin(t * 9 + i)), Color(co, 0.16 + 0.2 * absf(sin(t * 12 + i * 1.7)) * float(tourne >= 0))); continue
			var on := clair.has(i); if on: draw_circle(p, minf(d.x, d.y) * 0.52, Color(co.lerp(Color.WHITE, 0.4), 0.30 + 0.12 * sin(t * 10)))
			if fixes.has(i) and s == Machines.JOKER: _boite(Rect2(p - d * 0.47, d * 0.94), Color(co, 0.16), Color(Hud.OR, 0.9), 10, 4)
			_symbole(i, s, p, d, tl[i] * (1.05 + 0.05 * sin(t * 9) if on else 0.96), 1.0 if on or clair.is_empty() else 0.38)
	for i in mm: if mm[i] > 1: var p := centre(i) + d * Vector2(0.27, 0.32); _ecrit(p, "×%d" % int(mm[i]), int(d.y * 0.26), Hud.OR, null, 10)
	for c in mul: _ecrit(G.position + Vector2((c + 0.5) * d.x, 22), "×%d" % int(mul[c]), 44, Hud.OR, null, 12)
	for i in vises: var p := centre(i); draw_circle(p, 15, Color(0.03, 0.03, 0.03)); draw_arc(p, 15 + 40 * minf(1, vises[i] * 3), 0, TAU, 24, Color(1, 0.9, 0.6, maxf(0, 1 - vises[i] * 3)), 5); draw_arc(p, 15, 0, TAU, 20, Color(0.7, 0.68, 0.62), 3)
	for n in lignes.size(): var P := PackedVector2Array(); for i in lignes[n]: P.append(centre(i)); if P.size() > 1: draw_polyline(P, Color(Color.from_hsv(fposmod(0.09 + n * 0.17, 1.0), 0.6, 1.0), 0.75), 6, true)
	# le masque du haut et du bas, le bandeau
	for q in [Rect2(0, 0, Z.x, G.position.y - 8), Rect2(0, G.end.y + 8, Z.x, Z.y - G.end.y)]: draw_texture_rect_region(_f, q, Rect2(q.position / Z * _f.get_size(), q.size / Z * _f.get_size()), Color(1.5, 1.5, 1.5))
	_ecrit(Vector2(Z.x / 2, 46), String(m.n).to_upper(), 52, Hud.IVOIRE, null, 12); _boite(Rect2(32, 676, Z.x - 64, 74), Color(0.02, 0.015, 0.03, 0.82), Color(co, 0.7), 16, 3)
	if bonus:
		_ecrit(Vector2(170, 713), ("Essais : %d" if m.b == "pieces" else "Tours : %d") % maxi(0, bonus.reste), 36, Hud.IVOIRE, Hud.T2); _ecrit(Vector2(Z.x / 2, 713), Campagne.eur(vu), 50, Hud.OR)
		if bonus.mult > 1: _ecrit(Vector2(860, 713), "× %d" % int(bonus.mult), 48, co.lightened(0.4), null, 8)
	else: _ecrit(Vector2(170, 713), "Mise : %s" % Campagne.eur(mise), 34, Hud.IVOIRE, Hud.T2); _ecrit(Vector2(Z.x / 2 + 60, 713), Campagne.eur(vu) if gain > 0 else ("Bonne chance" if occupe else "À toi de jouer"), 50 if gain > 0 else 34, Hud.OR if gain > 0 else Color(Hud.IVOIRE, 0.75))
	if mot and mot_t < 1.0: var a := clampf(4.0 - mot_t * 4.0, 0, 1); _ecrit(Vector2(Z.x / 2, G.get_center().y - 40 * mot_t), mot, int(78 * (0.7 + 0.3 * minf(1, mot_t * 6))), Color(1, 0.93, 0.62, a), null, 18)
	for e in eclats: draw_circle(e.p, e.z, Color(e.c, clampf(e.t * 3, 0, 1)))
	if grand:
		var a := minf(1, grand[2] * 4); draw_rect(Rect2(Vector2.ZERO, Z), Color(0, 0, 0, 0.72 * a)); for i in 18: var an := i * TAU / 18 + t * 0.25; draw_colored_polygon([Z / 2, Z / 2 + Vector2(cos(an), sin(an)) * 900, Z / 2 + Vector2(cos(an + 0.16), sin(an + 0.16)) * 900], Color(co, 0.10 * a))
		_ecrit(Z / 2 - Vector2(0, 50), grand[0], int(110 * (0.6 + 0.4 * minf(1, grand[2] * 5)) * (0.72 if grand[0].length() > 11 else 1.0)), Color(Hud.OR, a), null, 26); _ecrit(Z / 2 + Vector2(0, 66), grand[1], 58, Color(Hud.IVOIRE, a), Hud.T1, 16)
	if regles: _regles()
func _regles() -> void:
	draw_rect(Rect2(Vector2.ZERO, Z), Color(0.01, 0.01, 0.02, 0.93)); _ecrit(Vector2(Z.x / 2, 44), "LES GAINS, POUR %s" % Campagne.eur(mise), 40, Hud.OR); var f: String = m.g; var n: int = m.w.size(); var col := 3 if n > 8 else 2; var h := minf(150.0, 480.0 / ceilf(float(n) / col)); var w := 960.0 / col
	var A: Array = {"lignes": ["3", "4", "5"], "facons": ["3", "4", "5"], "partout": ["%d" % m.get("min", 8), "%d" % (m.get("min", 8) + 2), "%d" % (m.get("min", 8) + 4)]}.get(f, [])
	for s in n:
		var p := Vector2(32 + (s % col) * w, 84 + (s / col) * h); _symbole(-1, s, p + Vector2(h * 0.5, h * 0.5), Vector2(h, h), 0.9); var K: float = m.K * mise
		if A:
			for i in 3: if i < m.p[s].size(): draw_string(Hud.T2, p + Vector2(h + 10, h * (0.30 + 0.27 * i)), "%s  ·  %s" % [A[i], Campagne.eur(m.p[s][i] * K) if m.p[s][i] * K >= 1 else "%.2f €" % (m.p[s][i] * K)], HORIZONTAL_ALIGNMENT_LEFT, -1, int(h * 0.22), Hud.IVOIRE)
		else: var x: float = m.p[s] * K; draw_string(Hud.T2, p + Vector2(h + 10, h * 0.58), ("La paire  ·  %s" if f == "paires" else "Dès %d  ·  %%s" % m.get("min", 5)) % (Campagne.eur(x) if x >= 1 else "%.2f €" % x), HORIZONTAL_ALIGNMENT_LEFT, -1, int(minf(28, h * 0.26)), Hud.IVOIRE)
	draw_multiline_string(Hud.T3, Vector2(40, 620), m.d, HORIZONTAL_ALIGNMENT_LEFT, Z.x - 80, 28, 4, Hud.IVOIRE)
