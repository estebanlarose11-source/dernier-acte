class_name Postes extends RefCounted
## À deux ou trois, chacun a son poste pendant un petit casse, et tout se fait en même temps : le guetteur à la porte, le perceur aux coffres, le meneur avec les gens. Les postes tournent d'un casse à l'autre.
## Un poste tenu jusqu'au bout rapporte 8 % de butin en plus à tout le monde. Que des règles ; S.jobs = {numéro du joueur : {r, t : secondes ou coups faits, ok}}. Seul, rien ne change.
const R := {
	"guet": {"n": "Guetteur", "d": "Tenir la porte d’entrée : la police met plus de temps à venir", "but": 40, "u": "%d s sur %d"},
	"perce": {"n": "Perceur", "d": "Rester près des coffres : tout s’ouvre plus vite", "but": 45, "u": "%d s sur %d"},
	"gens": {"n": "Meneur", "d": "Garder les gens au calme : ils ne bougent plus", "but": 45, "u": "%d s sur %d"}}
const PRIME := 0.08
const LENT := 0.40               # à la porte, la police arrive 40 % moins vite
static func donner(s: Casse) -> void:
	var S: Dictionary = s.S; S.jobs = {}; var L: Array = S.pls; if L.size() < 2: return
	var K: Array = ["guet", "perce", "gens"] if L.size() > 2 else [["guet", "perce"], ["perce", "gens"], ["guet", "gens"]][int(s.opt.get("tour", 0)) % 3]
	for i in L.size(): S.jobs[int(L[i].i)] = {"r": K[(i + int(s.opt.get("tour", 0))) % K.size()], "t": 0, "ok": false}
static func de(s: Casse, p: Dictionary) -> Dictionary: return s.S.get("jobs", {}).get(int(p.get("i", 0)), {})
static func pas(s: Casse, dt: float) -> void:
	var S: Dictionary = s.S; var F: Dictionary = s.post
	for p in S.pls:   # qui ramasse quoi
		var v: float = p.sacC + Casse._cote(p.sacO); var q: Dictionary = F.get_or_add(int(p.i), {"v": 0.0, "f": 0.0, "t": 0.0}); if v > q.v: q.f += v - q.v
		q.v = v
	if not S.masque: return
	if not S.has("jobs") or S.jobs.size() != S.pls.size(): donner(s)
	for p in S.pls:
		var j := de(s, p); if j.is_empty() or p.down > 0 or p.pris or not _a_son_poste(s, p, j.r): continue
		var q: Dictionary = F[int(p.i)]; q.t += dt
		match j.r:
			"guet": if S.tSiege < 1e8 and not S.siege: S.tSiege += dt * LENT
			"perce": for d in S.drills: if d.st == "run" and Vector2(S.surs[d.c].x - p.x, S.surs[d.c].z - p.z).length() < 4.0: S.surs[d.c].p += dt * 0.35 * s.niv("outils") * 0.75 / s.duree_coffre(S.surs[d.c])
			"gens": for o in S.ot: if o.st == "sol" and s.ecart(o, p) < 8.0: o.w = maxf(o.w, 12.0)
		if int(q.t) > j.t and not j.ok:
			j.t = int(q.t); if j.t >= R[j.r].but: j.ok = true; s.info("%s : poste tenu, +%d %% de butin pour tous" % [R[j.r].n, int(PRIME * 100)], "ok")
static func _a_son_poste(s: Casse, p: Dictionary, r: String) -> bool:
	match r:
		"guet": return Vector2(p.x - float(s.P.entree[0]), p.z - float(s.P.entree[2])).length() < 3.4
		"perce": return s.S.surs.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 4.0)
	return s.S.ot.any(func(o): return o.st == "sol" and s.ecart(o, p) < 8.0)
static func objectif(s: Casse) -> Array:   # [texte, fait] du joueur qu'on regarde
	var j := de(s, s.pl); if j.is_empty(): return []
	return ["%s : %s   (%s)" % [R[j.r].n, R[j.r].d, R[j.r].u % [mini(j.t, R[j.r].but), R[j.r].but]], j.ok]
static func reperes(s: Casse) -> Array:
	var j := de(s, s.pl); if j.is_empty() or j.ok or _a_son_poste(s, s.pl, j.r): return []
	var q: Vector3 = Vector3.ZERO
	match j.r:
		"guet": q = Vector3(float(s.P.entree[0]), 0, float(s.P.entree[2]))
		"perce":
			if s.S.surs.is_empty(): return []
			q = Vector3(s.S.surs[0].x, 0, s.S.surs[0].z)
		"gens":
			var L: Array = s.S.ot.filter(func(o): return o.st == "sol"); if L.is_empty(): return []
			q = Vector3(L[0].x, 0, L[0].z)
	return [[[q.x, 0, q.z], "Ton poste : %s" % R[j.r].n.to_lower(), "or", 1.8]]
## à la fin : la prime, et le meilleur braqueur
static func fin(s: Casse, res: Dictionary, noms: Callable) -> void:
	var S: Dictionary = s.S; if S.pls.size() < 2 or not res.ok: return
	var n: int = S.get("jobs", {}).values().filter(func(j): return j.ok).size(); if n: var x: float = roundf((res.cash + Casse._cote(res.objets)) * PRIME * n / 10.0) * 10.0; res.cash += x; res.notes = res.get("notes", []) + ["Travail d’équipe : %d poste%s tenu%s, + %s." % [n, "s" if n > 1 else "", "s" if n > 1 else "", Campagne.eur(x)]]
	var g := -1; for i in s.post: if g < 0 or s.post[i].f > s.post[g].f: g = i
	if g >= 0 and s.post[g].f > 0.0: res.notes = res.get("notes", []) + ["Meilleur braqueur : %s, %s ramassés." % [noms.call(g), Campagne.eur(s.post[g].f)]]; res.meilleur = noms.call(g)
