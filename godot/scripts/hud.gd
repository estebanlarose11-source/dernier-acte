class_name Hud extends Control
## Affichage pendant la partie. Tout est dessiné ici, sauf le plan et les menus.
const IVOIRE := Color("f3f4f6")
const OR := Color("f2b13c")
const ROUGE := Color("ef4136")
const NUIT := Color(0.025, 0.035, 0.07, 0.78)
const JG := [["conf", "Confiance"], ["peur", "Peur"], ["press", "Pression"], ["moral", "Moral"]]
const ACT := ["", "I", "II", "III", "IV", "V"]
static var T1: Font
static var T2: Font
static var T3: Font
static var T4: Font
var s: Braquage
var S: Dictionary
var j: Joueur
var dit := {}
var infos: Array = []
var conseil := {}   # le conseil du moment, en grand
var carton := {"t": 0.0}
var act = null
var tenu := 0.0
var coup := 0.0
var coup_a := 0.0
var touche_ := 0.0
var touche_k := ""
var flash := {}
var reperes: Array = []
var t := 0.0
var affiche := true
var clav = null          # les chiffres déjà tapés sur le clavier de la grande porte, null : il n’est pas ouvert
var papier := {}         # le papier qu’on vient de lire

static func polices() -> void:
	if T1: return
	T1 = load("res://assets/polices/sofia-sans-extra-condensed-latin-800-normal.woff2"); T2 = load("res://assets/polices/sofia-sans-semi-condensed-latin-700-normal.woff2"); T3 = load("res://assets/polices/sofia-sans-semi-condensed-latin-500-normal.woff2"); T4 = T3
func _ready() -> void: polices(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func brancher(b: Braquage) -> void: s = b; S = b.S; dit = {}; infos.clear(); b.evt.connect(_evt)
static var voile: Texture2D
static func _voile() -> Texture2D:
	var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.35, Color(1, 1, 1, 0.82)); g.add_point(0.7, Color(1, 1, 1, 0.28)); var t := GradientTexture2D.new(); t.gradient = g; t.width = 256; t.height = 256; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1, 0.5); return t
static func mmss(x: float) -> String: var n := maxi(0, ceili(x)); return "%d:%02d" % [n / 60, n % 60]

func _evt(n: String, d: Variant) -> void:
	if n == "papier": var F: Array = S.opt.get("enig", {}).get("f", []); if F: papier = {"i": int(d), "l": 11.0, "f": F[int(d)]}
	match n:
		"dit": dit = {"who": d.who, "txt": d.txt, "l": d.t}
		"info":
			infos.append({"txt": d.txt, "cl": d.cl, "l": 5.5})
			if infos.size() > 4: infos.pop_front()
		"acte": carton = {"h": "Acte %s" % ACT[int(d)], "n": Donnees.ACTES[int(d)].n, "s": Donnees.ACTES[int(d)].s, "t": 5.0}
		"jauge": flash[d.k] = 1.0
		"aie": coup = 1.0; coup_a = atan2(d.by.x - S.pl.x, d.by.z - S.pl.z) if d.by is Dictionary and d.by.has("x") else S.pl.yaw

func _process(dt: float) -> void:
	if not s: return
	t += dt; coup = maxf(0, coup - dt * 1.4); touche_ = maxf(0, touche_ - dt * 4); carton.t = maxf(0, carton.t - dt)
	if dit: dit.l -= dt; if dit.l <= 0: dit = {}
	for i in infos: i.l -= dt
	if papier: papier.l -= dt; if papier.l <= 0: papier = {}
	if conseil: conseil.l -= dt; if conseil.l <= 0: conseil = {}
	infos = infos.filter(func(i): return i.l > 0)
	for k in flash: flash[k] = maxf(0, flash[k] - dt)
	queue_redraw()

func _tx(f: Font, x: float, y: float, v: String, z: int, c := IVOIRE, al := 0, w := -1.0, ombre := true) -> float:
	if ombre: return Cadre.texte(self, f, x, y, v, z, c, al, w)
	v = Touches.txt(v); var l := f.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	draw_string(f, Vector2(x - (l / 2 if al == 1 else (l if al == 2 else 0.0)), y), v, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c); return l
func _barre(x: float, y: float, w: float, h: float, v: float, c: Color) -> void: Cadre.barre(self, x, y, w, minf(h, 7.0), v, c)
func _bloc(x: float, y: float, w: float, h: float, al := 1.0) -> void: Cadre.boite(self, x, y, w, h, minf(1.0, al))

func _draw() -> void:
	if not s or not affiche or S.fin != null: return
	var W := size.x; var H := size.y; var p: Dictionary = S.pl; var M := 48.0
	# voiles sombres derrière les textes, pour les lire même devant le marbre blanc
	if not voile: voile = Hud._voile()
	if S.masque and not s is Casse and not s is Repaire: draw_texture_rect(voile, Rect2(W - 700, -300, 1100, 900), false, Color(0, 0, 0, 0.5)); draw_texture_rect(voile, Rect2(-420, H - 330, 1240, 640), false, Color(0, 0, 0, 0.5))
	# vignette rouge des blessures
	var bl := clampf((1 - p.hp / 100.0) * 0.75 + coup * 0.35, 0, 0.9)
	if bl > 0.02: for i in 14: var e := i * 9.0; draw_rect(Rect2(e, e, W - 2 * e, H - 2 * e), Color(0.45, 0.02, 0.02, bl * (1 - i / 14.0) * 0.5), false, 10)
	if coup > 0: var a: float = coup_a - S.pl.yaw; var c := Vector2(W / 2, H / 2); var d := Vector2(-sin(a), -cos(a)); draw_arc(c, 190, d.angle() - 0.25, d.angle() + 0.25, 20, Color(1, 0.25, 0.15, coup), 9, true)
	if j.lunette(): var r := H * 0.44; var o := Vector2(W / 2, H / 2); draw_arc(o, r + W * 0.6, 0, TAU, 96, Color.BLACK, W * 1.2); draw_arc(o, r, 0, TAU, 96, Color(0, 0, 0, 0.6), 10, true); for q in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(o + q * 14, o + q * r, Color(0, 0, 0, 0.8), 2); draw_line(o + q * r * 0.45, o + q * r, Color(0, 0, 0, 0.95), 6)
	if s is Repaire: _planque(W, H, M)
	elif s is Casse: _casse(W, H, M)
	else: _banque(W, H, M)
	var y := 0.0; var a: Dictionary = Donnees.arme(j.arme)
	if not s is Repaire: _sante(W, H, M)
	# réticule, action
	var c := Vector2(W / 2, H / 2)
	if p.down <= 0:
		if j.dehors() and not j.vise and p.sac <= 0:
			var e: float = 9 + a.spr * 420 + p.mv * 2.5 + j.kick * 16; for q in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(c + q * e, c + q * (e + 9), Color(0, 0, 0, 0.5), 4); draw_line(c + q * e, c + q * (e + 9), Color(1, 1, 1, 0.9), 2)
		elif not j.vise: draw_circle(c, 2.6, Color(1, 1, 1, 0.8))
	if touche_ > 0: var cc := Color(1, 0.3, 0.2, touche_) if touche_k == "tete" else Color(1, 1, 1, touche_); for qq: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: draw_line(c + qq * 9, c + qq * 18, cc, 3)
	if act != null and (S.dlg == null or Reseau.a_plusieurs()):
		Cadre.action(self, W / 2, H * 0.64, Touches.nom(str(act.get("k", "E")).unicode_at(0)), act.txt, tenu)
	if p.get("pris", false): var L: Array = s.joueurs(); _tx(T1, W / 2, H * 0.20, "Arrêté", 60, ROUGE, 1); _tx(T3, W / 2, H * 0.20 + 40, "Tu suis %s. Il faut qu’il s’en sorte pour deux." % L[0].n if L else "", 25, IVOIRE, 1)
	elif p.down > 0: _tx(T1, W / 2, H * 0.44, "À terre", 66, ROUGE, 1); _tx(T3, W / 2, H * 0.44 + 42, "Tes amis peuvent te relever avec E. Encore %d s." % ceili(p.down) if s.debout().size() else ("Un équipier arrive. Tiens encore %d s." if s.ok().size() else "Tu es seul. Encore %d s.") % ceili(p.down), 26, IVOIRE, 1)
	if S.sniper > 0.3: _tx(T2, W / 2, H * 0.36, "SNIPER : quitte la fenêtre", 30, ROUGE.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 20)), 1)
	for r in reperes:
		var v := Vector3(r.x, r.y, r.z); if j.cam.is_position_behind(v): continue
		var q := j.cam.unproject_position(v); q = q.clamp(Vector2(40, 120), Vector2(W - 40, H - 200)); var lw := T2.get_string_size(r.t, 0, -1, 18).x / 2 + 12
		if q.y < 235 and absf(q.x - W / 2) < 210 + lw: q.y = 235   # jamais par-dessus les panneaux du haut
		if q.x - lw < pan_g.x and q.y < pan_g.y + 40: q.y = pan_g.y + 40
		if q.x + lw > W - 330 and q.y < pan_d + 40: q.y = pan_d + 40
		var cc: Color = r.c; draw_colored_polygon([q + Vector2(0, -8), q + Vector2(7, 0), q + Vector2(0, 8), q + Vector2(-7, 0)], cc); _tx(T2, q.x, q.y - 16, r.t, 18, cc, 1); _tx(T3, q.x, q.y + 26, "%d m" % roundi(r.d), 16, Color(cc, 0.8), 1)
	# messages, paroles
	y = H * 0.30
	for i in infos: var o: float = minf(1, i.l); _tx(T2, M, y, i.txt, 21, Color({"ok": Color("bfe3c0"), "bad": ROUGE, "aide": OR}.get(i.cl, IVOIRE), o)); y += 30
	if dit and S.dlg == null:
		var o: float = minf(1, dit.l * 2); var lg := 1000.0; var ts := T3.get_multiline_string_size(dit.txt, HORIZONTAL_ALIGNMENT_CENTER, lg, 27); y = H - M - ts.y - 30; Cadre.fondu(self, Rect2(W / 2 - minf(lg, ts.x) / 2 - 170, y - 34, minf(lg, ts.x) + 340, ts.y + 54), 0, o); _tx(T2, W / 2, y - 4, dit.who.to_upper(), 19, Color(OR, o), 1); draw_multiline_string(T3, Vector2(W / 2 - lg / 2, y + 32), dit.txt, HORIZONTAL_ALIGNMENT_CENTER, lg, 27, -1, Color(IVOIRE, o))
	if conseil and S.dlg == null:
		var ow: float = clampf(minf(conseil.l, (9.0 - conseil.l) * 2.0), 0, 1); var tw := T2.get_multiline_string_size(conseil.txt, HORIZONTAL_ALIGNMENT_CENTER, 780, 28); var cy := H * 0.60; Cadre.fondu(self, Rect2(W / 2 - 560, cy, 1120, tw.y + 62), 0, ow); draw_rect(Rect2(W / 2 - 22, cy, 44, 3), Color(OR, ow))
		_tx(T2, W / 2, cy + 30, "CONSEIL", 18, Color(OR, ow), 1); draw_multiline_string(T2, Vector2(W / 2 - 390, cy + 62), conseil.txt, HORIZONTAL_ALIGNMENT_CENTER, 780, 28, -1, Color(IVOIRE, ow))
	if clav != null: _clavier(W, H)
	elif papier: _papier(W, H, W / 2 - 330, H * 0.42, papier.f, minf(1.0, papier.l * 2.0))
	if S.dlg != null: _dialogue(W, H)
	if carton.t > 0:
		var o: float = clampf(carton.t, 0, 1) * clampf((5 - carton.t) * 2, 0, 1); Cadre.titre(self, W, H * 0.30, carton.h, carton.n, carton.s, o, smoothstep(0.0, 0.8, 5.0 - carton.t))

## les joueurs de la partie, en haut à droite ; renvoie la hauteur de la suite
func _amis(W: float, M: float, y: float) -> float:
	if S.pls.size() < 2: return y
	for q in S.pls:
		if is_same(q, S.pl): continue
		var c: Color = Reseau.COUL[q.i]; var t2 := "avec toi"; if q.pris: t2 = "Arrêté"; c = Color(IVOIRE, 0.4)
		elif q.down > 0: t2 = "À TERRE  %d" % ceili(q.down); c = ROUGE.lerp(Color.WHITE, 0.4 + 0.4 * sin(t * 9))
		elif s is Casse: t2 = "%s dans son sac" % Campagne.gros(q.sacC + Casse._cote(q.sacO))
		elif q.sac > 0: t2 = "porte un sac"
		_tx(T2, W - M, y, q.n, 21, c, 2); _tx(T3, W - M - 158, y, t2, 18, Color(c, c.a * 0.85), 2); if not q.pris: _barre(W - M - 130, y + 6, 130, 4, q.hp / 100.0, c)
		y += 33
	return y + 6
var pan_g := Vector2.ZERO; var pan_d := 0.0   # jusqu’où descendent la liste de gauche et celle de droite
func _panneau_objectifs(M: float, t0: String) -> void:   # en haut à gauche : où l'on est, ce qu'il reste à faire
	var h := 0.0; var w := T1.get_string_size(t0, 0, -1, 28).x
	for o in s.objectifs(): if not (o.sec and o.ok): h += 27.0 if o.sec else 31.0; w = maxf(w, 24 + (T3 if o.sec else T2).get_string_size(o.t, 0, -1, 19 if o.sec else 22).x)
	pan_g = Vector2(M + w + 20, 82 + h); Cadre.fondu(self, Rect2(M - 18, 28, w + 190, 54 + h), -1); draw_rect(Rect2(M - 18, 28, 3, 54 + h), OR); _tx(T1, M, 62, t0.to_upper(), 32, IVOIRE); _objectifs(M, 98)
func _objectifs(M: float, y: float) -> float:
	for o in s.objectifs():
		if o.sec and o.ok: continue
		var c := Color(IVOIRE, 0.45) if o.ok else (Color(IVOIRE, 0.72) if o.sec else IVOIRE); var z := 19 if o.sec else 22
		if o.ok: draw_polyline([Vector2(M, y - 7), Vector2(M + 5, y - 2), Vector2(M + 13, y - 13)], OR, 2.5, true)
		else: draw_circle(Vector2(M + 6, y - 7), 3.5 if o.sec else 4.5, Color(OR, 0.55 if o.sec else 1.0), not o.sec, -1.0 if not o.sec else 1.5, true)
		_tx(T3 if o.sec else T2, M + 24, y, o.t, z, c); y += 27 if o.sec else 31
	return y
func _banque(W: float, H: float, M: float) -> void:
	_panneau_objectifs(M, "Acte %s  ·  %s" % [ACT[S.act], Donnees.ACTES[S.act].n]); var y := 0.0
	# chronomètre
	var t1 := ""; var t2 := 0.0; var al := false; var k := s.k
	if S.act == 5: t1 = "Assaut final"; t2 = S.tFinal - S.t; al = t2 < 60
	elif S.vOn > 0: t1 = "Assaut en cours"; t2 = S.vOn; al = true
	elif S.siege: t1 = "Prochain assaut"; t2 = S.vT - S.t
	elif S.masque: t1 = _eux("La police arrive"); t2 = S.tSiege - S.t
	else: t1 = "Entrée discrète"; t2 = 300 / k - S.t
	if t2 < 1e6: _bloc(W / 2 - 150, 28, 300, 92 if not (S.act == 1 and S.susp > 1) else 136); _tx(T3, W / 2, 56, t1, 21, Color(IVOIRE, 0.85), 1); _tx(T1, W / 2, 104, mmss(t2), 50, ROUGE if al else IVOIRE, 1)
	if S.act == 1 and S.susp > 1: _tx(T2, W / 2, 142, "On t’observe" if S.vu > 0 else "Soupçons", 20, ROUGE if S.vu > 0 else IVOIRE, 1); _barre(W / 2 - 110, 152, 220, 7, S.susp / 100, ROUGE if S.susp > 60 else OR)
	if S.sonneOn and S.dlg == null: _tx(T2, W / 2, 146, "Le téléphone sonne  ·  T pour décrocher", 23, OR.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12)), 1)
	# la Troupe et les perceuses
	y = _amis(W, M, 66.0); pan_d = y if y > 81.0 else 0.0
	if S.masque or S.act > 1:
		_bloc(W - M - 262, y - 28, 280, 27 * S.crew.size() + 18)
		for c in S.crew:
			var cc := IVOIRE; var tt: String = Donnees.JOBS[c.job].n
			match c.st:
				"down": tt = "À TERRE  %d" % ceili(c.bleed); cc = ROUGE.lerp(Color.WHITE, 0.4 + 0.4 * sin(t * 9))
				"distance": tt = "À distance"; cc = Color("a9d2ff")
				"capture": tt = "Capturé"; cc = Color(IVOIRE, 0.4)
				"mort": tt = "Mort"; cc = Color(IVOIRE, 0.4)
			_tx(T2, W - M, y, c.n, 21, cc, 2); _tx(T3, W - M - 138, y, tt, 18, Color(cc, cc.a * 0.75), 2)
			if c.st == "ok" and c.fat > 60: draw_circle(Vector2(W - M + 12, y - 7), 4, OR)
			y += 27
		y += 16
		for d in S.drills:
			if d.c == -1 or d.st in ["fini", "stock"]: continue
			var nn: String = "Porte blindée" if d.c == -2 else ("Mur du tunnel" if d.c == -3 else {"s": "Coffre", "r": "Coffre renforcé", "o": "Coffre d’or"}[Carte.coffres[d.c].k]); var mal: bool = d.st in ["panne", "casse", "coupure"]; var cc := ROUGE.lerp(Color.WHITE, 0.3 + 0.3 * sin(t * 8)) if mal else IVOIRE
			_tx(T2, W - M - 250, y, nn, 18, cc); _tx(T3, W - M, y, {"run": "%d°" % d.h, "chaud": "Trop chaud", "panne": "En panne", "casse": "Foret cassé", "coupure": "Sans courant"}.get(d.st, ""), 18, cc if mal else (OR if d.h > 70 else Color(IVOIRE, 0.8)), 2); _barre(W - M - 250, y + 6, 250, 5, s.avance(d), ROUGE if mal else OR); y += 38
	# jauges et butin
	if S.masque:
		var ok := s.ok(); var mor := 0.0; for c in S.crew: if not c.st in ["mort", "capture", "distance"]: mor += c.moral
		var J := {"conf": S.conf, "peur": S.peur, "press": S.press, "moral": mor / maxf(1, S.crew.filter(func(c): return not c.st in ["mort", "capture", "distance"]).size())}; y = H - M - 3 * 40 - 8; _bloc(M - 18, y - 30, 266, 172)
		for q in JG:
			var v: float = J[q[0]]; var bad: bool = v >= 70 if q[0] == "press" else (v > 85 or v < 25 if q[0] == "peur" else v < 25); var f: float = flash.get(q[0], 0.0)
			_tx(T2, M, y, q[1], 20, IVOIRE.lerp(Color.WHITE, f)); _tx(T2, M + 230, y, str(roundi(v)), 20, ROUGE if bad else IVOIRE, 2); _barre(M, y + 7, 230, 6 + 3 * f, v / 100, ROUGE if bad else OR); y += 40
		if S.porte >= 1: _bloc(M + 262, H - M - 52, 340, 84); _tx(T1, M + 280, H - M - 6, "%s M€" % Braquage.nb(s.somme(S.quai) + s.somme(S.ch)), 44, OR); _tx(T3, M + 280, H - M + 18, "à l’abri  ·  %d pièces  ·  %d bidons" % [S.pieces, S.bidons], 18, Color(IVOIRE, 0.8))
func _sante(W: float, H: float, M: float) -> void:
	var p: Dictionary = S.pl
	# santé et arme, dans leur cadre
	var a: Dictionary = Donnees.arme(j.arme); var mu: Array = j.mun[j.arme]; var x := W - M - 270.0; var y := H - M - 152.0; _bloc(x, y, 270, 160)
	if j.dehors() and p.sac <= 0: Cadre.icone(self, "arme", x + 18, y + 8, 58, Color("d5dbe0")); _tx(T1, x + 196, y + 60, str(mu[0]), 50, ROUGE if mu[0] <= a.mag * 0.2 else IVOIRE, 2, -1, false); _tx(T2, x + 250, y + 60, str(mu[1]), 25, Color(IVOIRE, 0.75), 2, -1, false); _tx(T3, x + 22, y + 88, a.n, 20, Color(IVOIRE, 0.85), 0, 230, false)
	elif p.sac > 0: _tx(T1, x + 22, y + 48, "Sac d’or" if p.sac >= 1.9 else "Sac de billets", 30, OR, 0, 230, false); _tx(T3, x + 22, y + 80, "G pour le lancer", 20, IVOIRE, 0, -1, false)
	else: Cadre.icone(self, "arme", x + 18, y + 8, 58, Color(1, 1, 1, 0.35)); _tx(T3, x + 92, y + 44, "Arme rangée", 20, Color(IVOIRE, 0.7), 0, -1, false)
	Cadre.jauge(self, "coeur", x + 18, y + 98, 200, p.hp / 100.0, Cadre.VIE); Cadre.jauge(self, "gilet", x + 18, y + 126, 200, p.arm / 100.0, Cadre.GILET)

## petits lieux : l'alerte en haut, l'équipe à droite, le sac en bas à gauche
func _casse(W: float, H: float, M: float) -> void:
	_panneau_objectifs(M, s.L.n); var N: Dictionary = s.N; _bloc(W / 2 - 215, 26, 430, 128 if not S.masque and S.susp <= 1 and (S.video or S.siege) else 132)
	if not S.masque:
		_tx(T3, W / 2, 56, "Visage découvert" if s.opt.arr == "client" else "Personne ne t’a vu", 21, Color(IVOIRE, 0.85), 1)
		if S.susp > 1: _tx(T2, W / 2, 92, "On t’observe" if S.vu > 0 else "Soupçons", 22, ROUGE if S.vu > 0 else IVOIRE, 1); _barre(W / 2 - 110, 104, 220, 7, S.susp / 100, ROUGE if S.susp > 60 else OR)
	elif S.talk:
		var te: float = S.tens; var cc := OR if te < 60 else ROUGE.lerp(Color.WHITE, (0.3 + 0.3 * sin(t * 8)) if te > 85 else 0.0)
		_tx(T3, W / 2, 56, "Le lieu est encerclé : ils n’osent pas entrer", 21, Color(IVOIRE, 0.85), 1); _tx(T2, W / 2 - 190, 88, "Tension", 22, cc); _tx(T2, W / 2 + 190, 88, "%d otage%s" % [Pourparlers.tenus(s).size(), "s" if Pourparlers.tenus(s).size() > 1 else ""], 22, IVOIRE, 2); _barre(W / 2 - 190, 97, 380, 11, te / 100, cc)
		if S.sonneOn > 0 and S.dlg == null: _tx(T2, W / 2, 142, "Le téléphone sonne  ·  T pour décrocher", 24, OR.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12)), 1)
		elif S.dlg == null: _tx(T2, W / 2, 142, "T : appeler la capitaine" if S.t > S.negT else "Elle parle à ses hommes", 20, OR if S.t > S.negT else Color(IVOIRE, 0.6), 1)
		if S.route > 0: _tx(T2, W / 2, 172, "Ruelle libre : %s" % mmss(maxf(0, S.routeT - S.t)), 24, Color("bfe3c0"), 1)
	elif S.siege: _tx(T3, W / 2, 56, _eux("La police est là"), 21, Color(IVOIRE, 0.85), 1); _tx(T1, W / 2, 104, "Pars !", 50, ROUGE.lerp(Color.WHITE, 0.25 + 0.25 * sin(t * 7)), 1)
	elif S.tSiege < 1e8: var r: float = S.retenu - S.t; _tx(T3, W / 2, 56, _eux("La police arrive") if r <= 0 else "Pixel retient l’appel", 21, Color(IVOIRE, 0.85), 1); _tx(T1, W / 2, 104, mmss(S.tSiege - S.t), 50, ROUGE if S.tSiege - S.t < 30 else IVOIRE, 1)
	else: _tx(T3, W / 2, 56, "Personne n’a donné l’alerte", 21, Color("bfe3c0"), 1); _tx(T1, W / 2, 104, mmss(S.t - S.tc), 50, IVOIRE, 1)
	# caméras : ce que Pixel voit et fait
	if not S.video and not S.siege:
		var x := "Pixel : caméras en boucle  %s" % mmss(S.camT) if S.camT > 0 else ("Pixel : prochaine boucle dans %d s" % ceili(S.camR) if S.camR > 0 else "T : Pixel coupe les caméras")
		_tx(T2, W / 2, 142, x, 20, Color("a9d2ff") if S.camT > 0 else (Color(IVOIRE, 0.65) if S.camR > 0 else OR), 1)
		if S.masque and S.camT <= 0 and S.get("film", -1) >= 0 and S.tSiege > 1e8: _tx(T2, W / 2, 172, "Une caméra te filme !", 23, ROUGE.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 14)), 1)
	# équipe, coffres, piratages
	var y := _amis(W, M, 66.0)
	for c in S.crew:
		var cc := IVOIRE; var tt: String = {"perceur": "Perceur", "tireur": "Tireur"}.get(c.job, "Guetteur")
		if c.st == "down": tt = "À TERRE  %d" % ceili(c.bleed); cc = ROUGE.lerp(Color.WHITE, 0.4 + 0.4 * sin(t * 9))
		elif c.st == "capture": tt = "Arrêté"; cc = Color(IVOIRE, 0.4)
		elif not S.masque or S.portes.get("arriere", false): tt = "Attend derrière"
		_tx(T2, W - M, y, c.n, 21, cc, 2); _tx(T3, W - M - 138, y, tt, 18, Color(cc, cc.a * 0.75), 2); y += 27
	if s.opt.sor == "chauffeur" and s.opt.equipe.conducteur: _tx(T2, W - M, y, Campagne.GENS[s.opt.equipe.conducteur].n, 21, IVOIRE, 2); _tx(T3, W - M - 138, y, "Moteur tournant", 18, Color(IVOIRE, 0.75), 2); y += 27
	y += 14
	for d in S.drills: if d.st in ["run", "panne"]: var mal: bool = d.st == "panne"; var cc := ROUGE.lerp(Color.WHITE, 0.3 + 0.3 * sin(t * 8)) if mal else IVOIRE; _tx(T2, W - M - 250, y, "Perceuse", 18, cc); _tx(T3, W - M, y, "Bloquée" if mal else "%d %%" % int(s.avance(d) * 100), 18, cc, 2); _barre(W - M - 250, y + 6, 250, 5, s.avance(d), ROUGE if mal else OR); y += 38
	for q in S.hacks: _tx(T2, W - M - 250, y, "Pixel pirate " + {"chambre": "la grille", "haute": "la grande réserve", "caisse": "la caisse"}.get(q.k, "le coffre"), 18, Color("a9d2ff")); _tx(T3, W - M, y, mmss(q.t), 18, IVOIRE, 2); _barre(W - M - 250, y + 6, 250, 5, 1 - q.t / q.d, Color("7fb2ea")); y += 38
	pan_d = y if y > 81.0 else 0.0
	if s is Grand: _grand(W, H, M)
	# le sac
	var k0 := M
	for q in [["fumigene", "X", "fumigène"], ["brouilleur", "B", "brouilleur"], ["explosif", "E", "charge"]]: var n: int = S.pl.conso.get(q[0], 0); if n > 0: Cadre.touche(self, k0, H - M - 132, Touches.nom(q[1].unicode_at(0)), 28); _tx(T3, k0 + 36, H - M - 112, "%d %s%s" % [n, q[2], "s" if n > 1 else ""], 19, Color(IVOIRE, 0.85)); k0 += 175
	if S.brou > 0: _tx(T2, W / 2, 172, "Brouilleur : %d s" % ceili(S.brou), 21, Color("a9d2ff"), 1)
	var cap: float = s.sac_max(); y = H - M; var pl_: bool = S.pl.sacP > cap - 0.5; _bloc(M - 18, y - 84, 336, 112); _tx(T1, M, y - 34, Campagne.eur(s.valeur_sac()), 46, OR); _barre(M, y - 18, 300, 9, S.pl.sacP / cap, ROUGE if pl_ else IVOIRE); _tx(T3, M, y + 14, "Sac  %s / %d kg" % [str(snappedf(S.pl.sacP, 0.1)).replace(".", ",").trim_suffix(",0"), int(cap)] + ("   ·   plein" if pl_ else ""), 20, ROUGE if pl_ else Color(IVOIRE, 0.85))
	if S.chP: _tx(T3, M + 340, y + 14, "Dans la voiture : %d sac%s, %s" % [S.chP, "s" if S.chP > 1 else "", Campagne.eur(S.chC + Casse._cote(S.chO))], 20, Color(OR, 0.95))
## très gros coup : ce qu'il y a, ce qu'on a, ce qui reste, et à quel point la police pousse
func _eux(t_: String) -> String: return Grand.traduire(t_) if s is Grand and s.rival else t_
func _grand(W: float, H: float, M: float) -> void:
	if not S.masque:   # en entrant comme un client : discret, sous le nom du lieu
		_tx(T3, W / 2, 186, "BUTIN TOTAL DISPONIBLE", 17, Color(IVOIRE, 0.7), 1); _tx(T1, W / 2, 226, Campagne.eur(S.total), 38, OR, 1); return
	var p: float = s.pris(); var q: Array = Grand.niveau(S.press); var cc := Color(q[2]); if S.press > 82.0: cc = cc.lerp(Color.WHITE, 0.25 + 0.25 * sin(t * 7))
	var x := W / 2 - 330.0; var y := H - M - 78.0; _bloc(x - 14, y - 12, 688, 98); var i := 0
	for z in [["Butin total", Campagne.gros(S.total), IVOIRE], ["Récupéré", Campagne.gros(p), OR], ["Encore dedans", Campagne.gros(s.reste_a_prendre()), IVOIRE], ["Temps écoulé", mmss(maxf(0.0, S.t - S.t0) if S.t0 > 0.0 else 0.0), IVOIRE]]: _tx(T3, x + i * 168.0, y + 12, z[0], 18, Color(IVOIRE, 0.75)); _tx(T1, x + i * 168.0, y + 46, z[1], 31, z[2]); i += 1
	_barre(x, y + 58, 316, 7, clampf(p / maxf(1.0, S.total), 0, 1), OR); _barre(x + 344, y + 58, 316, 7, S.press / 100.0, cc); _tx(T3, x, y + 82, "%d %% du butin" % int(100.0 * p / maxf(1.0, S.total)), 17, Color(IVOIRE, 0.8)); _tx(T3, x + 344, y + 82, _eux("Pression policière : %s") % str(q[1]).to_lower(), 17, cc)
func _papier(_W: float, _H: float, x: float, y: float, f: Array, o := 1.0) -> float:   # un vrai papier : fond crème, encre sombre
	var h := T3.get_multiline_string_size(f[1], HORIZONTAL_ALIGNMENT_LEFT, 600, 23).y + 74.0; draw_rect(Rect2(x + 5, y + 7, 660, h), Color(0, 0, 0, 0.35 * o)); draw_rect(Rect2(x, y, 660, h), Color(0.93, 0.89, 0.79, o)); draw_rect(Rect2(x + 30, y + 44, 600, 1), Color(0.3, 0.2, 0.1, 0.3 * o))
	draw_string(T2, Vector2(x + 30, y + 34), f[0], HORIZONTAL_ALIGNMENT_LEFT, 600, 21, Color(0.45, 0.16, 0.10, o)); draw_multiline_string(T3, Vector2(x + 30, y + 72), f[1], HORIZONTAL_ALIGNMENT_LEFT, 600, 23, -1, Color(0.10, 0.09, 0.08, o)); return h
func _clavier(W: float, H: float) -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.45)); var x := W / 2; var y := 150.0; _tx(T1, x, y, "Le code de la grande porte", 40, OR, 1)
	for i in 4: var q := Rect2(x - 190 + i * 98, y + 30, 84, 108); draw_rect(q, Color(0.02, 0.03, 0.03, 0.95)); draw_rect(q, Color(OR, 0.9 if i == str(clav).length() else 0.3), false, 2.0); if i < str(clav).length(): _tx(T1, q.position.x + 42, q.position.y + 78, str(clav)[i], 70, Color("9df0b0"), 1)
	_tx(T3, x, y + 172, "Tape quatre chiffres  ·  Retour : effacer  ·  Échap : laisser  ·  %d essai%s avant l’alarme" % [3 - int(S.get("rates", 0)), "" if S.get("rates", 0) >= 2 else "s"], 20, Color(IVOIRE, 0.85), 1)
	var F: Array = S.opt.get("enig", {}).get("f", []); var L: Array = S.get("fr", []); var yy := y + 200.0
	for i in F.size():
		if i in L: yy += _papier(W, H, x - 330, yy, F[i]) + 14.0
	if L.size() < 3: _tx(T3, x, yy + 24, "Il manque %d papier%s. Cherche dans les bureaux." % [3 - L.size(), "s" if L.size() < 2 else ""], 21, Color(IVOIRE, 0.75), 1)
func _planque(W: float, H: float, M: float) -> void:
	_panneau_objectifs(M, "Le QG"); var C: Dictionary = Campagne.C; var cap := Campagne.val("coffre")
	_bloc(W - M - 280, 28, 298, 116 + (32 if Campagne.pieces() else 0)); _tx(T1, W - M, 84, Campagne.gros(C.argent), 54, OR, 2); _barre(W - M - 260, 102, 260, 6, C.argent / cap, OR); _tx(T3, W - M, 132, "Coffre-fort : %s" % Campagne.AM.coffre.lv[Campagne.niv("coffre")][2], 19, Color(IVOIRE, 0.8), 2)
	var n := Campagne.pieces(); if n: _tx(T2, W - M, 164, "%d bijou%s  ·  environ %s" % [n, "x" if n > 1 else "", Campagne.gros(Campagne.valeur() - Campagne.valeur("divers"))], 21, IVOIRE, 2)
	if Reseau.actif():
		var y := 206.0; _tx(T2, W - M, y, "Partie à plusieurs : %d sur 3" % (1 + Reseau.amis.size()), 23, OR, 2); y += 30
		for a in Reseau.amis.values(): _tx(T2, W - M, y, a.n + ("  (hôte)" if a.i == 0 else ""), 21, Reseau.COUL[a.i], 2); y += 27
		if Reseau.role == "hote" and Reseau.amis.size() < 2: var c: Array = Reseau.invitation(); _tx(T3, W - M, y + 4, c[1], 19, Color(IVOIRE, 0.8), 2); _tx(T1, W - M, y + 50, c[0], 46, OR, 2); _tx(T3, W - M, y + 80, c[2], 19, Color(IVOIRE, 0.8), 2)
		elif Reseau.role == "invite": _tx(T3, W - M, y, "L’hôte choisit le coup et donne le départ", 19, Color(IVOIRE, 0.8), 2)
	Cadre.aide(self, W - M, H - M + 6, [[Touches.nom(KEY_TAB), "Le plan"], [Touches.nom(KEY_V), "Changer de vue"]], 2, 0.75)

func _dialogue(W: float, H: float) -> void:
	var d: Dictionary = S.dlg; var w := 980.0; var x := W / 2 - w / 2; var h1 := T3.get_multiline_string_size(d.txt, 0, w - 80, 28).y; var n: int = d.o.size(); var h := 96 + h1 + n * 62 + 24; var y := H - 60 - h
	draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.02, 0.05, 0.35)); Cadre.fondu(self, Rect2(0, y - 10, W, h + 70), 0); draw_rect(Rect2(x + 40, y + 60, (w - 80) * clampf(d.left / d.max, 0, 1), 2), ROUGE if d.left / d.max < 0.3 else OR)
	_tx(T1, x + 40, y + 48, d.who.to_upper(), 36, OR); draw_multiline_string(T3, Vector2(x + 40, y + 96), d.txt, HORIZONTAL_ALIGNMENT_LEFT, w - 80, 28, -1, IVOIRE); var yy := y + 96 + h1
	for i in n: var o: Array = d.o[i]; draw_rect(Rect2(x + 40, yy, w - 80, 52), Color(1, 1, 1, 0.07)); Cadre.touche(self, x + 50, yy + 10, str(i + 1), 32); var l := _tx(T2, x + 100, yy + 35, o[0], 25, IVOIRE, 0, -1, false); _tx(T3, x + w - 58, yy + 34, o[1], 21, Color(IVOIRE, 0.8), 2, w - 220 - l, false); yy += 62
