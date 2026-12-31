class_name Imprevus extends RefCounted
## Ce qu'on n'avait pas prévu pendant un petit casse : un client armé, une alarme muette, une patrouille qui passe, un livreur qui entre, un complice qui panique…
## Tiré au sort à chaque casse (jamais au tout premier), avec toujours de quoi réagir. Que des règles ; l'hôte calcule. S.imp = [{k, t : secondes après le masque, st : 0 à venir, 1 en cours, 2 fini, f : heure limite}].
const NB := {1: [1, 1], 2: [1, 2], 3: [2, 2], 4: [2, 3], 5: [2, 3]}     # combien, selon la taille du lieu
const POIDS := {"arme": 3.0, "muette": 2.5, "ronde": 3.0, "livreur": 3.0, "tel": 2.5, "panique": 2.0, "sac": 2.0, "coupure": 2.0, "releve": 2.0}
const QUAND := {"arme": [12, 40], "muette": [6, 14], "ronde": [16, 50], "livreur": [10, 45], "tel": [10, 40], "panique": [20, 60], "sac": [6, 30], "coupure": [15, 55], "releve": [25, 60]}

# ───── avant d'entrer : rien n'est jamais tout à fait à la même place
static func disposer(s: Casse) -> void:
	var S: Dictionary = s.S; if not s.opt.get("imp", false): return
	# les coffres de même taille s'échangent leur contenu ; parfois l'un a été vidé dans l'autre
	for k in [1, 2, 3]:
		var L: Array = range(S.surs.size()).filter(func(i): return S.surs[i].k == k and S.surs[i].t in ["mecanique", "electronique"]); if L.size() < 2: continue
		var C: Array = L.map(func(i): return [S.surs[i].cash, S.surs[i].o])
		for i in C.size(): var z: int = s.alea.randi() % C.size(); var x: Array = C[i]; C[i] = C[z]; C[z] = x
		if s.h() < 0.25 and C[0][0] > 0: C[1] = [C[1][0] + C[0][0] * 1.15, C[1][1] + C[0][1]]; C[0] = [s.R(80, 400), []]
		for i in L.size(): S.surs[L[i]].cash = roundf(C[i][0] / 10.0) * 10.0; S.surs[L[i]].o = C[i][1]
	# le vigile n'est pas toujours au même endroit
	for o in S.ot:
		if o.key == "vigile" and absf(o.y) < 0.1 and s.h() < 0.6: var q: Array = Carte.d.pnj[s.alea.randi() % Carte.d.pnj.size()]; if q.size() < 3 and not S.ot.any(func(w): return w.id != o.id and Vector2(w.x - q[0], w.z - q[1]).length() < 1.2): o.x = float(q[0]); o.z = float(q[1]); o.hx = o.x; o.hz = o.z; o.yaw = s.R(0, 6)
	# une caméra en panne, de temps en temps
	if S.cams.size() > 1 and s.h() < 0.35: S.cams[s.alea.randi() % S.cams.size()] = 0

static func tirer(s: Casse) -> void:
	var S: Dictionary = s.S; S.imp = []; if not s.opt.get("imp", false): return
	var et: int = clampi(int(Campagne.LIEUX[S.lieu].et), 1, 5); var n := s.inter(NB[et]) + int(int(s.opt.get("fait", 0)) > 1 and s.h() < 0.4); var K: Dictionary = POIDS.duplicate()
	if S.crew.is_empty(): K.erase("panique")
	if S.ot.filter(func(o): return o.key == "").is_empty(): K.erase("arme")
	if S.ot.any(func(o): return o.key == "vigile"): K.erase("releve")
	if et < 2: K.erase("releve"); K.erase("arme" if int(s.opt.get("fait", 0)) < 1 else "")
	if s.opt.has("force"): K = {s.opt.force: 1.0}; n = 1     # essais et captures
	var t := 0.0
	for i in n:
		if K.is_empty(): break
		var tot := 0.0; for k in K: tot += K[k]
		var x := s.h() * tot; var c := ""
		for k in K: x -= K[k]; if x <= 0.0 and c == "": c = k
		if c == "": c = K.keys()[-1]
		K.erase(c); t += s.R(QUAND[c][0], QUAND[c][1]); S.imp.append({"k": c, "t": t, "st": 0, "f": 0.0, "o": -1, "h": 0.0})

static func pas(s: Casse, dt: float) -> void:
	var S: Dictionary = s.S; if not S.masque: return
	for e in S.imp:
		if e.st == 0 and S.t > S.tA + e.t:
			if S.siege or S.talk: e.st = 2
			else: e.st = 1; _lancer(s, e)
		elif e.st == 1: _suivre(s, e, dt)

static func _lancer(s: Casse, e: Dictionary) -> void:
	var S: Dictionary = s.S
	match e.k:
		"arme":
			var L: Array = S.ot.filter(func(o): return o.key == "" and o.t == "c" and not o.att and o.st in ["sol", "panique"]); if L.is_empty(): e.st = 2; return
			var o: Dictionary = L[s.alea.randi() % L.size()]; e.o = o.id; e.f = S.t + 7.0; o.st = "panique"; o.w = 99.0; s.info("Un client glisse la main sous sa veste : tiens-le en joue !", "bad")
		"muette":
			if S.tSiege < 1e8: e.st = 2; return
			e.f = S.t + maxf(20.0, s.L.pol * 0.85 + s.niv("antenne") - 32.0)
		"ronde":
			if S.tSiege < 1e8: e.st = 2; return
			e.f = S.t + 18.0; e.h = 0.0; s.dit("Pixel", "Une patrouille remonte la rue. Éloigne-toi de la vitrine, et plus un bruit.", 5); s.info("Patrouille : cache-toi de la vitrine et ne tire pas", "bad"); s.E("ronde", 18.0)
		"livreur":
			var q: Array = s.P.dehors; s._gens("c", [2, 3, 6, 7, 10][s.alea.randi() % 5], float(q[0]), float(q[2]) + 1.5, ""); var o: Dictionary = S.ot[-1]; o.st = "libre"; o.w = 99.0; o.go = [float(s.P.entree[0]), float(s.P.entree[2]) - 1.6]; e.o = o.id; e.f = S.t + 14.0
			s.info("Quelqu’un entre dans le magasin !", "bad"); s.E("clochette")
		"tel": e.f = S.t + 17.0; s.E("tel", 17.0); s.info("Le téléphone du comptoir sonne : réponds, ou il se doutera de quelque chose", "bad")
		"panique":
			var L: Array = S.crew.filter(func(c): return c.st == "ok"); if L.is_empty(): e.st = 2; return
			var c: Dictionary = L[s.alea.randi() % L.size()]; c.peur = 26.0; e.f = S.t + 26.0; e.o = S.crew.find(c); s.info("%s panique et ne bouge plus : va lui parler" % c.n, "bad")
		"sac":
			e.st = 2; var q := []
			for i in 12: var w: Array = Carte.d.pnj[s.alea.randi() % Carte.d.pnj.size()]; if w.size() < 3 and not S.ot.any(func(o): return Vector2(o.x - w[0], o.z - w[1]).length() < 0.9): q = w; break
			if q.is_empty(): return
			var v: float = Campagne.LIEUX[S.lieu].seuils * s.R(0.05, 0.14)
			for i in 3: S.but.append({"k": "liasse", "x": float(q[0]) - 0.16 + i * 0.16, "y": 0.02, "z": float(q[1]), "r": s.R(0, 6), "i": 0, "vit": -1, "v": roundf(v / 3.0), "s": -1, "p": false})
			S.ver += 1; S.imp_sac = [float(q[0]), 0.0, float(q[1])]; s.info("Un client a jeté une enveloppe pleine de billets par terre", "ok")
		"coupure":
			S.courant = 0; e.f = S.t + 40.0; S.camT = maxf(S.camT, 40.0); s.E("coupure"); s.dit("Pixel", "Panne de courant dans tout le quartier. Plus de caméras, mais plus de réseau pour moi non plus.", 5)
		"releve":
			var a: Array = s.P.arriere; if S.portes.get("arriere", false): s.ouvrir_porte("arriere"); s.E("porte_l", "arriere")
			s._gens("v", 13, float(a[0]), float(a[2]), "vigile"); var o: Dictionary = S.ot[-1]; o.w = 99.0; var g: Array = s.P.get("garde", [1.6, 0, -1.2, PI]); o.go = [float(g[0]), float(g[2])]; e.o = o.id; e.f = S.t + 25.0; s.info("Des pas, derrière : le vigile du soir prend son service", "bad")

static func _suivre(s: Casse, e: Dictionary, dt: float) -> void:
	var S: Dictionary = s.S
	match e.k:
		"arme":
			var o: Dictionary = S.ot[e.o]
			if o.att or o.st in ["parti", "mort", "sort"]: e.st = 2; return
			if o.st == "sol": o.w = maxf(o.w, 60.0); e.st = 2; s.info("Il lâche son arme. Attache-le avant qu’il change d’avis", "ok"); return
			if s._tenu(o): e.h += dt; if e.h > 1.4: o.st = "sol"
			if S.t > e.f and o.st != "sol": o.t = "v"; o.st = "arme"; o.cd = 1.1; e.st = 2; s.info("Le client a sorti un pistolet !", "bad")
		"muette":
			if S.tSiege < 1e8 or S.siege: e.st = 2; return
			if S.t < e.f: return
			e.st = 2; if S.brou > 0: s.info("Une alarme silencieuse… mais ton brouilleur l’a avalée", "ok"); return
			S.tSiege = S.t + 32.0; S.retenu = S.t; s.info("Alarme silencieuse : ils sont presque là !", "bad"); s.dit("Pixel", "Quelqu’un a appuyé sur un bouton sans rien dire. Ils roulent vers toi depuis un moment : trente secondes !", 5)
		"ronde":
			if S.tSiege < 1e8: e.st = 2; return
			if S.t < e.f - 13.0: return     # le temps de se cacher
			var d: Array = s.P.dehors; var oeil := Vector3(float(d[0]), 1.4, float(d[2]) + 1.0); var vu := false
			for p in s.joueurs(): if p.down <= 0 and not p.crouch and Vector2(p.x - oeil.x, p.z - oeil.z).length() < 9.0 and s.voit(oeil, s.oeil(p)): vu = true
			if vu: e.h += dt
			if S.bruitT > e.f - 18.0 or S.sonore: e.st = 2; _serre(s, "La patrouille a entendu : ils appellent des renforts"); return
			if e.h > 2.2: e.st = 2; _serre(s, "La patrouille t’a vu par la vitrine"); return
			if S.t > e.f: e.st = 2; s.info("La patrouille est passée sans rien voir", "ok")
		"livreur":
			var o: Dictionary = S.ot[e.o]; if o.st != "libre": e.st = 2; return
			if o.go == null or S.t > e.f or s.joueurs().any(func(p): return p.down <= 0 and s.ecart(o, p) < 6.0 and s.voit(s.oeil(o), s.oeil(p))): o.go = null; o.st = "panique"; o.w = 3.2; e.st = 2; s.info("Il t’a vu masqué : couche-le avant qu’il ressorte !", "bad")
		"tel":
			if e.h > 0.0: e.st = 2; s.E("tel", 0.0); s.info("« Oui, tout va bien, on ferme. » Il a raccroché", "ok"); return
			if S.siege: e.st = 2; s.E("tel", 0.0); return
			if S.t > e.f: e.st = 2; s.E("tel", 0.0); s.alerte(false, "Personne n’a répondu : le patron a prévenu la police")
		"panique":
			var c: Dictionary = S.crew[e.o]; if c.st != "ok": c.peur = 0.0; e.st = 2; return
			if c.get("peur", 0.0) <= 0.0: e.st = 2; s.info("%s se reprend" % c.n, "ok")
		"coupure": if S.t > e.f: e.st = 2; S.courant = 1; s.E("courant"); s.info("Le courant est revenu, et les caméras avec", "warn")
		"releve":
			var o: Dictionary = S.ot[e.o]; if o.st != "libre": e.st = 2; return
			if o.go == null or S.t > e.f or s.joueurs().any(func(p): return p.down <= 0 and s.ecart(o, p) < 7.0 and s.voit(s.oeil(o), s.oeil(p))): o.go = null; o.st = "panique"; o.w = 4.0; e.st = 2; s.info("Le vigile t’a vu : tiens-le en joue !", "bad")
static func _serre(s: Casse, mot: String) -> void:   # ils sont déjà dans la rue : bien plus rapide qu'un appel
	s.alerte(false, mot); if s.S.tSiege < 1e8: s.S.tSiege = minf(s.S.tSiege, s.S.t + 26.0); s.S.retenu = minf(s.S.retenu, s.S.t)

## un complice qui a peur ne fait plus rien ; vrai tant que ça dure
static func fige(c: Dictionary, dt: float) -> bool:
	if c.get("peur", 0.0) <= 0.0: return false
	c.peur = maxf(0.0, c.peur - dt); c.an = "panic"; c.mv = 0.0; return true

# ───── ce qu'on peut faire
static func actions(s: Casse) -> void:
	var S: Dictionary = s.S; if not S.masque: return
	for e in S.imp: if e.st == 1 and e.k == "tel" and e.h <= 0.0: s._a("repondre", s.P.caissier, "Décrocher et prendre une voix normale", 1.2, 2.2)
	for i in S.crew.size(): if S.crew[i].get("peur", 0.0) > 0.0 and S.crew[i].st == "ok": s._a("calmer:%d" % i, [S.crew[i].x, 0, S.crew[i].z], "Calmer %s : « Regarde-moi. Respire. »" % S.crew[i].n, 1.4, 2.4)
static func faire(s: Casse, a: String, b: String) -> void:
	if a == "repondre": for e in s.S.imp: if e.k == "tel" and e.st == 1: e.h = 1.0
	if a == "calmer": s.S.crew[int(b)].peur = 0.0
static func reperes(s: Casse) -> Array:
	var r := []; var S := s.S
	for e in S.imp:
		if e.st != 1: continue
		match e.k:
			"arme", "livreur", "releve": var o: Dictionary = S.ot[e.o]; r.append([[o.x, 0, o.z], {"arme": "Il cherche une arme", "livreur": "Quelqu’un entre", "releve": "Vigile"}[e.k], "rouge", 2.0])
			"tel": r.append([s.P.caissier, "Téléphone  %d s" % maxi(0, ceili(e.f - S.t)), "rouge", 1.5])
			"panique": var c: Dictionary = S.crew[e.o]; r.append([[c.x, 0, c.z], c.n + " panique", "rouge", 2.0])
	return r
static func objectif(s: Casse) -> Array:   # [texte, fait]
	for e in s.S.imp: if e.st == 1 and e.k == "ronde": return ["Patrouille dehors : accroupi ou loin de la vitrine, pas un coup de feu, %d s" % maxi(0, ceili(e.f - s.S.t)), false]
	return []
