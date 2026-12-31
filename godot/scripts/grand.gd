class_name Grand extends Casse
## Les très gros coups : la Banque Souveraine, et les autres lieux à plusieurs étages dont le butin change à chaque opération.
## Le total est tiré une fois par opération (V.gros[lieu], commun au gang), affiché dès l'entrée, et réparti entre des blocs de billets, des coffres et des objets : tout ce qu'on voit compte.
## Jamais de chronomètre qui fait perdre : c'est la pression policière (S.press, 0 à 100) qui monte tant qu'on reste. On part quand on veut.
const G := {
	"souveraine": {"tot": [[750e3, 18], [1.5e6, 24], [3e6, 22], [5e6, 17], [8e6, 12], [12e6, 7]],
		"part": {"t": 0.10, "b": 0.42, "c": 0.14, "s": 0.34},      # comptage, réserve des billets, grande réserve, coffres : la part de chacun
		"obj": 0.30, "monte": 520.0, "sacs": 3, "employes": [11, 15], "gardes": 2, "emp": "Un employé"},
	"casinof": {"tot": [[600e3, 20], [1.1e6, 26], [2e6, 24], [3.2e6, 18], [6e6, 9]],
		"part": {"t": 0.14, "b": 0.34, "c": 0.20, "s": 0.32}, "obj": 0.34, "monte": 480.0, "sacs": 3, "employes": [11, 15], "gardes": 2, "emp": "Un employé"},
	"raffinerie": {"tot": [[700e3, 20], [1.4e6, 26], [2.6e6, 24], [4.2e6, 18], [7e6, 9]], "or": {"l": ["lingot", "lingot", "lingotin"], "p": ["pieces_or", "pieces_or", "piece_rare"], "m": ["grenaille"], "j": ["bague_saphir", "montre_or", "collier_rubis", "bague_emeraude", "bague", "montre"]},
		"part": {"l": 0.66, "p": 0.12, "m": 0.10, "j": 0.12}, "obj": 0.16, "monte": 540.0, "sacs": 3, "employes": [13, 18], "gardes": 2, "emp": "Un employé"},
	# les repaires des bandes : le contenu vient de leurs comptes (Rivaux), pas d’un tirage
	"r_loups": {"tot": [[200e3, 1]], "part": {"t": 0.10, "b": 0.42, "c": 0.16, "s": 0.32}, "obj": 0.9, "monte": 340.0, "sacs": 2, "employes": [6, 9], "gardes": 2, "emp": "Un de leurs hommes"},
	"r_freres": {"tot": [[300e3, 1]], "part": {"t": 0.10, "b": 0.42, "c": 0.16, "s": 0.32}, "obj": 0.9, "monte": 330.0, "sacs": 2, "employes": [6, 9], "gardes": 2, "emp": "Un de leurs hommes"},
	"r_cercle": {"tot": [[700e3, 1]], "part": {"t": 0.10, "b": 0.42, "c": 0.16, "s": 0.32}, "obj": 0.9, "monte": 320.0, "sacs": 2, "employes": [6, 9], "gardes": 2, "emp": "Un de leurs hommes"}}
const NIV := [[0.0, "Calme", "bfe3c0"], [8.0, "Surveillée", "f2d58a"], [28.0, "Forte", "f0a53a"], [55.0, "Très forte", "ff7a4a"], [82.0, "Extrême", "ff4a3a"]]
const HAUTE := 46.0           # secondes pour que Pixel ouvre la dernière porte
var _tp := 0.0
var A: Dictionary:
	get: return G[opt.lieu]
var rival: String:      # la bande chez qui on est, ou ""
	get: return Rivaux.du_lieu(opt.lieu) if str(opt.lieu).begins_with("r_") else ""
const MOTS := [["la police est prévenue", "ils ont prévenu les leurs"], ["la police cherchera", "ils chercheront"], ["Pression policière", "Pression"], ["La police", "Leur bande"], ["la police", "leur bande"], ["alarme du quartier", "alarme"]]
static func traduire(t: String) -> String:
	for q in MOTS: t = t.replace(q[0], q[1])
	return t
func info(txt: String, cl := "") -> void: super.info(traduire(txt) if rival else txt, cl)
func dit(qui: String, txt: String, t := 5.0) -> void: super.dit(qui, traduire(txt) if rival else txt, t)

# ───── la somme de l'opération : la même du repérage à la fuite, pour tout le monde
static func grand(l: String) -> bool: return G.has(l)
static func op(l: String) -> Dictionary:
	if not G.has(l): return {"t": 0.0, "g": 1}      # un petit lieu n’a pas d’opération
	var T: Dictionary = Empire.V().get_or_add("gros", {}); if not T.has(l) and Reseau.role != "invite": T[l] = piger(l)
	return T.get(l, {"t": 0.0, "g": 1})
static func piger(l: String) -> Dictionary:
	if Rivaux.est(l): return {"t": roundf(Rivaux.richesse(Rivaux.du_lieu(l))), "g": randi() % 1000000}      # leurs comptes du jour ; le code, lui, est toujours nouveau
	var L: Array = G[l].tot; var n := 0.0; for q in L: n += q[1]
	var x := randf() * n; var v: float = L[0][0]; for q in L: x -= q[1]; if x <= 0.0: v = q[0]; break
	return {"t": roundf(v * randf_range(0.93, 1.09) / 10000.0) * 10000.0, "g": randi() % 1000000}
static func vu(l: String) -> bool: return G.has(l) and bool(op(l).get("vu", false))
static func voir(l: String) -> void:   # quelqu’un du groupe est passé sur place
	if G.has(l) and op(l).t > 0.0: op(l).vu = true
static func jouee(l: String) -> void: if G.has(l) and Reseau.role != "invite": Empire.V().get_or_add("gros", {}).erase(l)
static func total_de(l: String) -> float:
	if Rivaux.est(l): return roundf(Rivaux.richesse(Rivaux.du_lieu(l)))
	return float(op(l).t) if G.has(l) else 0.0

# ───── remplir le bâtiment
func _nouveau(o: Dictionary) -> void:
	super._nouveau(o); S.total = float(o.get("gros", 0.0)); if S.total <= 0.0: S.total = float(A.tot[1][0])
	S.press = 0.0; S.t0 = 0.0; _garnir(); _personnel(); _papiers()
	if o.get("acc", "") == "badge": S.portes.arriere = false; S.portes.chambre = false; ouvrir_porte("arriere"); ouvrir_porte("chambre")
## les papiers qu'on n'a pas trouvés en ville traînent dans les bureaux
func _papiers() -> void:
	S.fr = opt.get("fr", []).duplicate(); S.doc = []; S.ok_code = false; S.rates = 0; var L: Array = Carte.d.get("documents", []).duplicate()
	if not L: for q in Carte.d.props: if q.k == "papiers": L.append([q.x, float(q.y) + 0.012, q.z])
	for i in 3:
		if i in S.fr or not L: continue
		var q: Array = L.pop_at(alea.randi() % L.size()); S.doc.append({"x": float(q[0]), "y": float(q[1]), "z": float(q[2]), "i": i, "p": false})
func essai(c: String) -> void:   # quatre chiffres tapés sur le clavier de la dernière porte
	if S.ok_code or not S.portes.get("haute", false): return
	if c == str(opt.get("enig", {}).get("code", "")): S.ok_code = true; E("fait", "hack"); ouvrir_porte("haute"); E("porte_l", "haute"); info("Bon code : la grande réserve s’ouvre, sans un bruit", "ok"); Progression.gain("coffre", pl); return
	S.rates += 1; E("non"); if S.rates >= 3: S.rates = 0; alerte(true, "Trois mauvais codes : l’alarme de la porte est partie")
	else: info("Mauvais code. Encore %d essai%s avant l’alarme" % [3 - S.rates, "s" if S.rates < 2 else ""], "warn")
func _garnir() -> void:
	if rival: _en_rival(); return
	var T: float = S.total; var libre: float = T * A.obj; var L := []
	for q in S.but:   # les objets de valeur : pas plus que leur part, le reste n'est pas là aujourd'hui
		var c: float = Campagne.cote(q.k) if not q.k in LIASSES else 0.0
		if c <= libre: L.append(q); libre -= c
	S.but = L; var objets := 0.0; for q in S.but: objets += Campagne.cote(q.k) if not q.k in LIASSES else 0.0
	S.cais = roundf(minf(S.cais, T * 0.01)); var argent: float = T - objets - S.cais; var B: Array = Carte.d.get("briques", []); var n := {}; var p := {}
	for q in B: n[q[4]] = int(n.get(q[4], 0)) + 1
	var tp := 0.0; for k in A.part: if k == "s" and S.surs.size() or n.has(k): tp += A.part[k]
	for k in n: p[k] = argent * float(A.part.get(k, 0.05)) / tp / n[k]
	if A.has("or"): _en_or(argent, B, objets); return
	var mis := 0.0
	for q in B: var v := roundf(p[q[4]] * R(0.75, 1.25) / 10.0) * 10.0; mis += v; S.but.append({"k": "brique", "x": float(q[0]), "y": float(q[1]), "z": float(q[2]), "r": float(q[3]), "i": 0, "vit": -1, "v": v, "s": -1, "p": false})
	var w := 0.0; for q in S.surs: w += [0, 1.0, 1.6, 2.6][q.k]
	for i in S.surs.size(): var q: Dictionary = S.surs[i]; q.o = []; q.cash = roundf((argent - mis) * [0, 1.0, 1.6, 2.6][q.k] / w / 10.0) * 10.0
	S.total = roundf(objets + S.cais + mis); for q in S.surs: S.total += q.cash
	S.ver += 1
## chez une bande : l'argent dans la réserve et les coffres, la marchandise en ballots, les objets de valeur. Exactement ce que disent leurs comptes, ni plus ni moins
func _en_rival() -> void:
	var X: Dictionary = opt.get("riv", {}); if X.is_empty(): X = Rivaux.butin(rival)
	var B: Array = Carte.d.get("briques", []).duplicate(); var L := []; var libre: float = X.objets; S.total = 0.0
	for q in S.but:
		if q.k in LIASSES: continue
		var c: float = Campagne.OBJ[q.k].v; if c <= libre: L.append(q); libre -= c; S.total += Campagne.cote(q.k)
	S.but = L; var M_: Array = B.filter(func(q): return q[4] in ["d", "h"]); var A_: Array = B.filter(func(q): return not q[4] in ["d", "h"]); var F_ := []
	for d in X.stock:
		var k: String = Rivaux.LOTS.get(d, ""); if k: for i in int(float(X.stock[d]) / Campagne.OBJ[k].d[1]): F_.append(k)
	for i in range(F_.size() - 1, 0, -1): var z := alea.randi() % (i + 1); var w = F_[i]; F_[i] = F_[z]; F_[z] = w
	var par: int = clampi(ceili(float(F_.size()) / maxf(1.0, M_.size())), 1, 6); var ar := {}      # plusieurs ballots empilés à la même place
	for q in M_:
		var y := float(q[1]); for j in par:
			if F_.is_empty(): break
			var k: String = F_.pop_back(); S.but.append({"k": k, "x": float(q[0]), "y": y, "z": float(q[2]), "r": float(q[3]) + 0.12 * (j % 3 - 1), "i": 0, "vit": -1, "v": 0.0, "s": -1, "p": false}); S.total += Campagne.cote(k); y += Precieux.mesh(k).get_aabb().size.y + 0.004
	S.cais = roundf(minf(S.cais, X.argent * 0.02)); var arg: float = maxf(0.0, X.argent - S.cais); var mur_ := arg * (0.62 if S.surs.size() else 1.0); var nb := clampi(ceili(mur_ / 9000.0), 0, A_.size()); var mis := 0.0
	for i in nb: var q: Array = A_.pop_at(alea.randi() % A_.size()); var v := roundf(mur_ / nb / 10.0) * 10.0; mis += v; S.but.append({"k": "brique", "x": float(q[0]), "y": float(q[1]), "z": float(q[2]), "r": float(q[3]), "i": 0, "vit": -1, "v": v, "s": -1, "p": false})
	var w := 0.0; for q in S.surs: w += [0, 1.0, 1.6, 2.6][q.k]
	for q in S.surs: q.o = []; q.cash = roundf(maxf(0.0, arg - mis) * [0, 1.0, 1.6, 2.6][q.k] / w / 10.0) * 10.0; S.total += q.cash
	S.total = roundf(S.total + S.cais + mis); S.ver += 1
## la raffinerie : tout est en métal et en bijoux. On remplit les places de chaque sorte jusqu'à sa part, le reste va dans les coffres
## l'or sur les palettes : des piles serrées, partagées entre toutes. Les grands lingots d'un côté, les petits sur la dernière palette. Rend la valeur posée
func _palettes(L: Array, pot: float) -> float:
	var G_ := {}; for q in L: G_.get_or_add(Vector2i(roundi((float(q[0]) - 1.3) / 3.2), roundi(float(q[2]) / 3.0)), []).append(q)
	var C_ := []
	for M_ in G_.values():
		var m := Vector3(0, INF, 0); for q in M_: m = Vector3(m.x + float(q[0]) / M_.size(), minf(m.y, float(q[1])), m.z + float(q[2]) / M_.size())
		C_.append(m)
	if C_.is_empty(): return 0.0
	C_.sort_custom(func(a, b): return a.z > b.z or a.z == b.z and a.x < b.x); var mis := 0.0; var petite: Vector3 = C_.pop_back() if C_.size() > 1 else C_[0]
	for f in [["lingot", C_, Vector3(0.262, 0.0455, 0.092), 0.85], ["lingotin", [petite], Vector3(0.072, 0.0225, 0.122), 1.0]]:
		var c := Campagne.cote(f[0]); var n := int((pot * f[3] - mis) / c); var nx := 2 if f[0] == "lingot" else 5; var nz := 4 if f[0] == "lingot" else 3; var t: Vector3 = f[2]; var L_: Array = f[1].slice(0, clampi(ceili(n / 16.0), 1, f[1].size()))      # peu d'or : une belle pile plutôt que des miettes partout
		for i in mini(n, L_.size() * nx * nz * 14):
			var o: Vector3 = L_[i % L_.size()]; var k: int = i / L_.size(); var e := k / (nx * nz); var r := k % (nx * nz)
			S.but.append({"k": f[0], "x": o.x + (r % nx - (nx - 1) / 2.0) * t.x, "y": o.y + e * t.y, "z": o.z + (r / nx - (nz - 1) / 2.0) * t.z, "r": 0.0, "i": 0, "vit": -1, "v": 0.0, "s": -1, "p": false}); mis += c
	return mis
func _en_or(argent: float, B: Array, objets: float) -> void:
	var r: float = argent * 0.22; var libre: float = argent - r; var mis := 0.0; B = B.duplicate()
	for g in A.or:
		var P_: Array = B.filter(func(q): return q[4] == g); var pot: float = libre * float(A.part[g]); var ra := {}
		if g == "l": var x := _palettes(P_.filter(func(q): return float(q[1]) < 0.35), pot * 0.7); pot -= x; mis += x; P_ = P_.filter(func(q): return float(q[1]) >= 0.35)      # palette par palette, du bas vers le haut : des piles pleines, jamais un lingot en l'air
		for q in P_: var z := Vector2i(roundi(float(q[0]) / 1.6), roundi(float(q[2]) / 1.6)); ra.get_or_add(z, alea.randf())
		var cl := func(q) -> float: return ra[Vector2i(roundi(float(q[0]) / 1.6), roundi(float(q[2]) / 1.6))] * 1000.0 + float(q[1])
		P_.sort_custom(func(a, b): return cl.call(a) > cl.call(b))
		while P_ and pot > 0.0:
			var q: Array = P_.pop_back(); var k: String = A.or[g][alea.randi() % A.or[g].size()]; var c := Campagne.cote(k); if c > pot * 1.6: break
			pot -= c; mis += c; S.but.append({"k": k, "x": float(q[0]), "y": float(q[1]), "z": float(q[2]), "r": float(q[3]), "i": 0, "vit": -1, "v": 0.0, "s": -1, "p": false})
	r = argent - mis; var w := 0.0; for q in S.surs: w += [0, 1.0, 1.6, 2.6][q.k]
	S.total = objets + S.cais + mis
	for q in S.surs:   # un coffre : des lingots d’abord, des billets pour finir le compte
		var v: float = r * [0, 1.0, 1.6, 2.6][q.k] / w; var n := mini(int(v * 0.8 / Campagne.cote("lingot")), 14 if q.k == 3 else 8); q.o = [["lingot", n]] if n > 0 else []; q.cash = roundf((v - n * Campagne.cote("lingot")) / 10.0) * 10.0; S.total += v
	S.total = roundf(S.total); S.ver += 1
func _personnel() -> void:
	var E_: Array = Carte.d.get("employes", []).duplicate(); var n := mini(E_.size(), inter(A.employes))
	while E_.size() > n: E_.remove_at(alea.randi() % E_.size())
	for q in E_: _gens("c", 0, float(q[0]), float(q[2]), "", float(q[1])); var o: Dictionary = S.ot[-1]; o.mod2 = q[5]; o.fixe = q[4]; o.an = q[4]; o.yaw = float(q[3]); o.hy = q[3]
	var g: Array = Carte.d.get("gardes", []); for i in mini(g.size(), int(A.gardes) + nj() - 1 + (roundi(Rivaux.force(rival) * 1.4) - 1 if rival else 0)): _gens("v", 13, float(g[i][0]), float(g[i][2]), "vigile", float(g[i][1])); S.ot[-1].yaw = float(g[i][3]); if rival: S.ot[-1].mod2 = Bandes.GANGS[rival].mods[1 + i % 3]
func _personne(o: Dictionary, dt: float) -> void:
	if o.st == "libre" and o.has("fixe"): o.an = o.fixe; o.mv = 0.0; return
	super._personne(o, dt)

# ───── ce qu'on a pris, ce qui reste
func pris() -> float:
	var v: float = S.chC + _cote(S.chO); for p in S.pls: v += p.sacC + _cote(p.sacO)
	return v
func reste_a_prendre() -> float: return maxf(0.0, S.total - pris())
func nplaces() -> int:
	var n := super.nplaces(); return n * 2 + int(A.sacs) if n else 0      # un gros véhicule : on fait plusieurs voyages
func acces(i: int) -> bool: return not (S.portes.get("chambre", false) and S.surs[i].y < -1.0)

# ───── la pression : elle monte tant qu'on reste, et rien d'autre n'arrête la partie
static func niveau(p: float) -> Array:
	var r: Array = NIV[0]; for q in NIV: if p >= q[0]: r = q
	return r
func pas(dt: float) -> void:
	super.pas(dt); if S.fin != null or not S.masque: return
	if S.t0 <= 0.0: S.t0 = S.t
	var v := 0.0; if S.siege: v = 100.0 / float(A.monte) * (0.45 if S.talk else 1.0)
	elif S.tSiege < 1e8: v = 0.05
	_tp = clampf(_tp + v * dt, 0.0, 100.0); var a := niveau(S.press); if absf(S.press - _tp) >= 0.5 or _tp >= 100.0: S.press = snappedf(_tp, 0.5)
	var b := niveau(S.press); if b[0] > a[0] and S.siege: info("Pression policière : %s" % str(b[1]).to_lower(), "bad"); if b[0] > 50.0: dit("Pixel", "Ils amènent de plus en plus de monde. Rien ne t’oblige à tout prendre.", 5)
func _vague() -> void:
	S.nV += 1; S.talk = false; S.vague = S.nV; var f: float = S.press / 100.0; S.vT = S.t + lerpf(float(L.vague), 12.0, f); var viv: int = S.pol.filter(func(q): return q.st != "hors").size(); var np := joueurs().size() - 1; var n := mini(int(5 + 5 * f) + 2 * np - viv, int(L.force) + int(f * 4.0) + np)
	for i in n:
		var p: Array = P[["police1", "police2", "police3"][(i + S.nV) % (3 if f > 0.12 else 2)]]; var lourd: bool = f > 0.25 and i % (3 if f < 0.6 else 2) == 0
		S.pol.append({"id": _id(), "t": "lourd" if lourd else "std", "k": "m4a1" if not rival else ["ak74", "scorpion", "xd"][i % 3], "g": rival, "st": "va", "x": float(p[0]) + (i % 3 - 1) * 0.8, "y": float(p[1]), "z": float(p[2]) + (i % 2) * 0.8, "yaw": float(p[3]), "hp": 100.0 if lourd else 62.0, "hit": 0.0, "an": "run", "w": R(0, 1.6), "mv": 0.0, "tt": 0.0, "tg": null, "vt": 0.0, "vx": pl.x, "vy": pl.y, "vz": pl.z, "cd": R(0.5, 1.2), "nb": 0, "adv": R(0, 4)})
	E("assaut", S.nV)
func masquer(force: bool) -> void:
	var avant: bool = S.masque; super.masquer(force)
	if not avant and opt.get("acc", "") == "complice": S.camT = maxf(S.camT, 60.0); info("Ton complice a coupé les caméras pour une minute", "ok")
func _vue() -> float: return super._vue() * (0.25 if opt.get("acc", "") == "tenue" and not pl.arme else 1.0)      # habillé comme eux
func plus_de_poursuivants() -> int: return int(S.press / 28.0) - 1      # partir vite : une fuite presque tranquille
func tenaces() -> float: return 1.0 + 0.7 * S.press / 100.0

# ───── la dernière porte
func actions() -> Array:
	super.actions(); if pl.down > 0 or S.fin != null: return _r
	for i in S.doc.size(): var q: Dictionary = S.doc[i]; if not q.p: _a("lire:%d" % i, [q.x, q.y, q.z], "Lire ce papier", 1.0 / vite, 1.7)
	if S.ok_code and S.masque: for i in S.surs.size(): var q: Dictionary = S.surs[i]; if q.t == "electronique" and q.s == 0: var w := devant(q); _a("ouvrir:%d" % i, [w.x, w.y, w.z], "Le code de la grande porte marche aussi ici", 1.6 / vite, 1.6)
	if not S.portes.get("haute", false): return _r
	if S.masque: _a("clavier", P.haute, "Composer le code   (%d papier%s sur 3)" % [S.fr.size(), "s" if S.fr.size() > 1 else ""], 0.3, 2.1)
	if not S.hacks.any(func(q): return q.k == "haute"):
		if int(N.decodeur) >= 2: _a("hack:haute", P.haute, "Brancher le décodeur sur la grande réserve", 2.0 / vite, 1.9)
		else: _a("porte:haute", P.haute, "Percer les gonds de la grande réserve (bruyant)", 34.0 / niv("outils") * serrure() / vite, 1.9)
		if pl.conso.get("explosif", 0) > 0: _a("souffler", P.haute, "Faire sauter la porte de la grande réserve", 2.0 / vite, 2.2)
	return _r
func faire(id: String) -> void:
	if id.begins_with("essai:"): essai(id.get_slice(":", 1)); return
	if id.begins_with("lire:"):
		var q: Dictionary = S.doc[int(id.get_slice(":", 1))]; if q.p: return
		q.p = true; if not q.i in S.fr: S.fr.append(q.i)
		Enigme.lire(opt.lieu, q.i); E("fait", "lire"); E("papier", q.i); return
	match id:
		"hack:haute": E("fait", "hack"); pirater("haute", HAUTE)
		"porte:haute": E("fait", "porte"); Progression.gain("coffre", pl); ouvrir_porte("haute"); E("porte_l", "haute"); alerte(true, "La porte percée a déclenché l’alarme")
		"souffler": pl.conso.explosif -= 1; E("boom", {"x": P.haute[0], "y": float(P.haute[1]) + 1.0, "z": P.haute[2] - 1.0}); ouvrir_porte("haute"); E("porte_l", "haute"); alerte(true, "L’explosion a réveillé tout le quartier")
		_: super.faire(id)
func _pirate(k: String) -> void:
	if k == "haute": ouvrir_porte("haute"); E("porte_l", "haute"); info("La grande réserve est ouverte", "ok")
	else: super._pirate(k)

func objectifs() -> Array:
	var r := super.objectifs(); if not S.masque: return r
	r = r.filter(func(q): return not q.t.begins_with("Vider la caisse")); var i := mini(1, r.size())
	if S.portes.get("chambre", false): r.insert(i, {"t": "Ouvrir la grille des coffres, au sous-sol", "ok": false, "sec": false}); i += 1
	elif S.portes.get("haute", false): r.insert(i, {"t": "Ouvrir la grande réserve", "ok": false, "sec": true}); i += 1
	if S.portes.get("haute", false) and S.fr.size() < 3: r.insert(i, {"t": "Papiers sur le code : %d sur 3" % S.fr.size(), "ok": false, "sec": true}); i += 1
	r.insert(i, {"t": "Remplir les sacs : %s sur %s" % [Campagne.gros(pris()), Campagne.gros(S.total)], "ok": reste_a_prendre() < S.total * 0.03, "sec": false}); return r
func reperes() -> Array:
	var r := super.reperes(); if S.masque and not S.portes.get("chambre", false) and S.portes.get("haute", false): r.append([P.haute, "Grande réserve", "clair", 1.6])
	if S.portes.get("haute", false): for q in S.doc: if not q.p and Vector2(q.x - pl.x, q.z - pl.z).length() < 9.0 and absf(q.y - 0.8 - pl.y) < 2.0: r.append([[q.x, q.y, q.z], "Un papier", "clair", 0.35])
	return r
func resultat() -> Dictionary:
	var r := super.resultat(); if not r.has("defis"): return r
	var v: float = r.cash + _cote(r.objets); var bien: bool = v >= S.total * 0.4; var av: bool = r.defis[0][0]; r.defis[0] = [bien and r.ok, "Sortir avec plus de 40 % du butin"]; if r.ok: r.etoiles = clampi(int(r.etoiles) + int(bien) - int(av), 0, 3)
	r.total = S.total; r.notes.append("Butin total ce jour-là : %s. Emporté : %d %%." % [Campagne.eur(S.total), int(100.0 * v / maxf(1.0, S.total))]); return r
