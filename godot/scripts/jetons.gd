class_name Jetons extends Node
## Ce qu'on fait au Casino du Lac : changer son argent, s'asseoir, miser, jouer, boire, tourner la roue du jour, braquer la caisse.
## Les règles des jeux sont dans Machines et Cartes ; ce qu'on voit dans Casino, Bandit et Tapis ; les pages dans PagesCasino.
## L'argent : on achète des jetons (sale ou propre) ; à la sortie, ce qu'on a vraiment joué ressort propre, le reste comme il est entré.
const LIMITE := 50000.0        # ce qu'on peut faire laver par jour sans que le fisc regarde
const TITRES := {"sous": "Machine à sous", "bj": "Blackjack", "rou": "Roulette", "pok": "Poker"}
const MISES := [10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 25000]
const ROUE := [[500, 14], [1000, 9], ["verre", 12], [2500, 5], [500, 14], [5000, 2.5], [0, 14], [1000, 9], [10000, 1.0], [500, 14], ["verre", 12], [2500, 5], ["voiture", 0.25], [1000, 9], [0, 14], [25000, 0.35]]   # dans l'ordre du dessin : lot, chance
const VERRES := [["Une bière", 8.0, 4], ["Un cocktail du lac", 18.0, 7], ["Une coupe de champagne", 35.0, 10]]
const TABLES_POKER := [20.0, 200.0, 2000.0]   # la grosse blinde ; on s'assoit avec cinquante fois plus
var jv: JeuVille
var D := {}                    # le jeu où l'on est assis (Casino.jeux)
var i_jeu := -1
var sess := 0                  # change quand on se lève : arrête ce qui était en route
var phase := ""                # mise, joue, fini
var mise := 50.0
var mot := ""
var tapis: Tapis
var bandit: Bandit
var _sv: SubViewport
var auto := 0                  # parties automatiques qui restent
var rapide := false
var fin_vite := false
var _pose := false
var _cam := Transform3D()
var _fov := 60.0
# blackjack
var sabot: Array = []
var B := {}
var _bn: Array = []            # les cartes de la banque
var _mn: Array = []            # celles de chaque main
var _bx: Array = []
# roulette
var R := {}                    # les mises posées : case -> somme
var der := {}                  # celles d'avant
var _rn := {}
var sorties: Array = []        # les derniers numéros
var survol := ""
var _halo: MeshInstance3D
var _bille_vue := false
# poker
var P := {}
var bl := 0.0
var tp: Array = []
var _don := 0
var _pn := {"main": [], "table": [], "j": [[], [], [], [], []], "mots": [], "pot": null, "piles": []}
var relance := 0.0
# la caisse
var vol := -1.0
var _coup := 0.0
var roue_t := -1.0
var _r0 := 0.0
var _r1 := 0.0
var _lot := 0

func _init(v: JeuVille) -> void: jv = v; name = "Jetons"
func K() -> Variant: return jv.piece if jv.piece is Casino or jv.piece is Logis and not jv.piece.jeux.is_empty() else null   # le casino, ou chez soi avec ses propres machines
func C() -> Dictionary:
	if not jv.V.get("casino") is Dictionary: jv.V.casino = {"jetons": 0.0, "joue": 0.0, "pur": 0.0, "jour": 0, "blanchi": 0.0, "roue": 0, "total": 0.0, "du_jour": 0.0, "top": 0.0}
	var c: Dictionary = jv.V.casino
	if int(c.jour) != int(jv.V.jour): c.jour = int(jv.V.jour); c.blanchi = 0.0; c.du_jour = 0.0
	return c
func interdit() -> bool: return jv.V.jour < float(jv.V.vides.get("caisse_casino", 0))

# ───── entrer, sortir
func porte(e: float) -> Dictionary:
	if interdit(): return JeuVille._a("casino", "Les vigiles du casino te cherchent encore", e, 0.3, func(): jv.dire("« C’est lui ! » Reviens dans quelques jours", "bad"))
	if Sorties.ouvert("casino", jv.V.heure): return JeuVille._a("casino", "Entrer au Casino du Lac", e, 0.35, entrer)
	if Nuits.a_moi("hotel"): return JeuVille._a("casino", "Le casino est fermé : monter à l’étage par derrière", e, 0.35, jv.soir.entrer.bind("hotel"))
	return JeuVille._a("casino", "Le Casino du Lac ouvre à 10 h, jusqu’à 4 h du matin", e, 0.3, func(): pass)
func entrer() -> void:
	if jv.vie.etoiles: jv.dire("« Pas de police chez nous. » Sème-la d’abord", "bad"); return
	jv.noir(_entree)
func _entree() -> void:
	vol = -1.0; roue_t = -1.0; jv.bat = jv.ville.lieux.casino; var S := Casino.new(jv.ville.nuit); jv._dedans(S, S.pts.entree, PI); jv.hud.carte("Le Casino du Lac", "", "Jetons en poche : %s" % Campagne.eur(C().jetons) if C().jetons > 0 else "Prends des jetons à la caisse, à gauche")
	var c := C(); if c.has("cave"): c.jetons += c.cave; c.erase("cave")
	if int(c.roue) != int(jv.V.jour) and not jv.V.vu.has("roue"): jv.V.vu.roue = 1; jv.hud.conseil("Un tour gratuit chaque jour à la grande roue, à droite de l’entrée. La voiture sur le plateau est vraiment à gagner.", 9.0)
func quitter() -> void: lever(); jv.sortir()

# ───── ce qu'on peut faire, debout
func actions(p: Vector3) -> Array:
	var L := []; var S = K(); var q: Vector3 = p - S.o; var A := func(id: String, t: String, d: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, d, dur, f))
	if vol >= 0 or roue_t >= 0 or D: return L
	var e: float = q.distance_to(S.pts.sortie); if e < 1.8: A.call("sortie", "Sortir", e, 0.35, quitter)
	if S.peur: return L
	if S is Casino: e = Vector2(q.x - S.pts.ascenseur.x, q.z - S.pts.ascenseur.z).length(); if e < 1.9: L.append(jv.soir.ascenseur(e))
	if S is Casino: e = Vector2(q.x - S.pts.fosse.x, q.z - S.pts.fosse.z).length(); if e < 1.8: L.append(jv.arene.porte(e))
	e = Vector2(q.x - S.pts.caisse.x, clampf(absf(q.z - S.pts.caisse.z) - 3.0, 0, 99)).length(); if e < 1.3: A.call("caisse", "La caisse : jetons, %s en poche" % Campagne.eur(C().jetons), e, 0.3, func(): jv.ouvrir("caisse_casino"))
	e = Vector2(clampf(absf(q.x - S.pts.bar.x) - 5.6, 0, 99), q.z - S.pts.bar.z).length(); if e < 1.5: A.call("bar", "Commander un verre", e + 0.5, 0.3, func(): jv.ouvrir("bar_casino"))
	e = Vector2(q.x - S.pts.roue.x, q.z - S.pts.roue.z).length(); if e < 2.0: A.call("roue", "Tourner la roue du jour (gratuit)" if int(C().roue) != int(jv.V.jour) else "La roue du jour : reviens demain", e, 0.4, tourner_roue)
	for i in S.jeux.size():
		var J: Dictionary = S.jeux[i]; e = Vector2(q.x - J.p.x, q.z - J.p.z).length(); if e > (1.15 if J.t == "sous" else 1.7) or J.pris: continue
		A.call("jeu%d" % i, "Jouer : %s" % Machines.M[J.k].n if J.t == "sous" else {"bj": "S’asseoir au blackjack", "rou": "Jouer à la roulette", "pok": "S’asseoir au poker"}[J.t], e, 0.35, asseoir.bind(i))
	return L
func asseoir(i: int) -> void:
	var S = K(); var J: Dictionary = S.jeux[i]
	if C().jetons < 5: jv.dire("Il te faut des jetons : passe à la caisse, à gauche de l’entrée" if S is Casino else "Il te faut des jetons du Casino du Lac : prends-en à sa caisse", "aide"); return
	sess += 1; i_jeu = i; D = J; phase = "mise"; mot = ""; auto = 0; mise = clampf(mise, 10.0, maxf(10.0, C().jetons)); mise = _cran(mise, 0); J.pris = true
	jv.sorties._fixer(S.o + J.p, J.r + PI if J.t == "sous" else PI, "" if J.t == "rou" else "assis", 1.22 if J.t != "rou" else 0.0); jv.j.lacet = atan2(-(J.c.x - J.p.x), -(J.c.z - J.p.z)); jv.j.cap = jv.j.lacet
	jv.j.visible = false   # à table, on voit par ses yeux
	if J.t == "sous":
		_sv = SubViewport.new(); _sv.size = Vector2i(1024, 768); _sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _sv.disable_3d = true; bandit = Bandit.new(J.k, jv.sons); bandit.mise = mise; bandit.ou = S.o + J.c; _sv.add_child(bandit); add_child(_sv); bandit.gros.connect(func(): fete(S.o + J.c + Vector3.UP * 0.6))
		var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = _sv.get_texture(); (J.ecran as MeshInstance3D).material_override = a
	else:
		tapis = Tapis.new(J.c, jv.sons); S.add_child(tapis)
		if J.t == "pok": Cartes.autour = J.get("qui", Cartes.HABITUES); bl = 0.0; phase = "table"; mot = "Choisis ta table. Tu peux te lever quand tu veux avec ce qui te reste."
		elif J.t == "bj": mot = "« Faites vos jeux. »"
		else: mot = "« Faites vos jeux. » Clique sur le tapis pour poser un jeton, clic droit pour l’enlever."; R = {}; _rn = {}; sorties = (S.tableaux[i][0] as Array).duplicate()
	jv.ouvrir("casino_jeu")
## se lever : ce qui est posé sur une table revient, une main en cours se termine toute seule
func lever() -> void:
	if D.is_empty(): return
	var c := C(); sess += 1
	match D.t:
		"bj":
			if phase == "joue" and B:
				while B.etat == "jeu": Cartes.bj_jouer(B, "rester")
				gagner(B.rend)
		"rou": if phase == "mise": for k in R: c.jetons += R[k]
		"pok":
			if P and not P.fini: tp[0] = P.J[0].tapis
			if bl > 0: c.jetons += tp[0]; c.erase("cave")
	if D.has("ecran") and is_instance_valid(D.ecran): (D.ecran as MeshInstance3D).material_override = Casino.ecran_mat(D.k)
	if _sv: _sv.queue_free(); _sv = null; bandit = null
	if is_instance_valid(tapis) and tapis: tapis.queue_free()
	tapis = null; _halo = null; _bille_vue = false; _pn = {"main": [], "table": [], "j": [[], [], [], [], []], "mots": [], "pot": null, "piles": []}; P = {}; B = {}; R = {}; auto = 0; phase = ""; D.pris = false; var J := D; D = {}; i_jeu = -1; var j = jv.j
	j.visible = true; j.cloue = false; j.an = ""; j.oeil = 0.0; j.hausse = 0.0; j.collision_mask = 17; if K(): j.poser(K().o + J.p + (J.p - J.c) * Vector3(1, 0, 1).normalized() * (0.0 if J.t == "rou" else 0.55), j.lacet)
	jv.garder()

# ───── les jetons
func payer(x: float) -> bool:
	var c := C(); if c.jetons < x or x <= 0: return false
	c.jetons -= x; c.joue += x; c.total += x; c.du_jour += x; return true
func gagner(x: float) -> void: var c := C(); c.jetons += x; c.top = maxf(c.top, x)
func acheter(x: float, propre: bool) -> bool:
	if not Empire.payer(x, false, "propre" if propre else "sale"): return false
	C().jetons += x; if propre: C().pur += x
	jv.sons.jouer("jeton"); jv.garder(); return true
## ce qui ressortirait propre maintenant
func lavable() -> float: var c := C(); return minf(c.jetons, c.pur + minf(c.joue, maxf(0.0, LIMITE - c.blanchi)))
## rendre ses jetons : « propre » : seulement ce qui a été joué ; « force » : tout ce qui a été joué, même au-delà de la limite (le fisc s'en mêle) ; « sale » : le reste
func rendre(comment: String) -> float:
	var c := C(); var x: float = lavable() if comment == "propre" else (minf(c.jetons, c.pur + c.joue) if comment == "force" else c.jetons); if x <= 0: return 0.0
	if comment == "sale": x = Empire.sale(x); c.jetons -= x; c.pur = minf(c.pur, c.jetons)
	else:
		c.jetons -= x; var pu := minf(c.pur, x); c.pur -= pu; var l := x - pu; c.joue -= l; var trop := maxf(0.0, c.blanchi + l - LIMITE); c.blanchi += l; Empire.propre(x); Empire.stat("casino", int(l)); if trop > 0: jv.V.fisc = minf(100.0, jv.V.fisc + trop / 4000.0)
	if c.jetons < 1: c.pur = 0.0; c.joue = 0.0
	jv.sons.jouer("billets"); jv.garder(); return x
## la mise au cran voisin (d = -1, 0, 1), jamais plus que ce qu'on a
func _cran(x: float, d: int) -> float:
	var L: Array = Machines.MISES if D and D.t == "sous" else MISES; var i := 0
	while i + 1 < L.size() and L[i + 1] <= x + 0.1: i += 1
	i = clampi(i + d, 0, L.size() - 1)
	while i > 0 and L[i] > C().jetons and d > 0: i -= 1
	return float(L[i])
func miser(d: int) -> void: mise = _cran(mise, d); if bandit and not bandit.occupe: bandit.mise = mise
func offert() -> bool: return C().du_jour >= 2000.0   # on gâte ceux qui jouent
func boire(i: int) -> bool:
	var v: Array = VERRES[i]; if jv.sorties.ivre >= 4.0 or not offert() and not Empire.payer(v[1], false, "sale"): return false
	jv.sorties.ivre += 1.0; jv.V.sante = minf(100.0, jv.V.sante + v[2]); jv.sons.jouer("verre", null, -8); return true

# ───── chaque image
func _process(dt: float) -> void:
	if D and (K() == null or jv.menu.id != "casino_jeu"): lever()
	_camera(dt); if K() == null: return
	if roue_t >= 0: _roue(dt)
	if vol >= 0: _vol(dt)
	if D and D.t == "rou" and phase == "mise": _survol()
func _camera(dt: float) -> void:
	if D.is_empty() and roue_t < 0:
		if _pose: _pose = false; if jv.auto == null and jv.piece: jv.j.cam.make_current()
		return
	var S = K(); var o: Vector3; var v: Vector3; var f := 60.0
	if roue_t >= 0: o = S.o + S.pts.roue + Vector3(-0.5, 1.9, -0.9); v = S.o + S.pts.roue + Vector3(0, 2.15, 3.1); f = 58
	else:
		var c: Vector3 = S.o + D.c
		match D.t:
			"sous": var a: Vector3 = D.f; o = c + a * 0.60 + Vector3.UP * 0.075; v = c + Vector3.UP * -0.045; f = 62
			"bj": o = c + Vector3(0, 1.12, 1.06); v = c + Vector3(0, 0.0, 0.24); f = 62
			"pok": o = c + Vector3(0, 0.92, 1.18); v = c + Vector3(0, 0.06, -0.12); f = 66
			"rou":
				if _bille_vue: o = c + Vector3(-0.78, 0.98, 0.52); v = c + Vector3(-0.80, 0.0, -0.05); f = 58   # la roue de près, le début de la grille à côté
				else: o = c + Vector3(-0.06, 1.42, 0.62); v = c + Vector3(-0.06, 0.0, 0.13); f = 66   # toute la table : la roue à gauche, la grille à droite
	var T := Transform3D(Basis.looking_at(v - o), o); if not _pose: _pose = true; _cam = T if jv.robot else jv.j.cam.global_transform.orthonormalized(); _fov = jv.j.cam.fov; jv.camA.make_current()
	var a := 1.0 - exp(-dt * 5.5); _cam = _cam.interpolate_with(T, a); _fov = lerpf(_fov, f, a); jv.camA.global_transform = _cam; jv.camA.fov = _fov
func _maj() -> void: if jv.menu.id == "casino_jeu": jv.menu.refaire()
func _att(s: float) -> bool:   # vrai si on est toujours assis au même jeu
	var n := sess; await get_tree().create_timer(s / (8.0 if jv.robot else (2.5 if fin_vite else 1.0))).timeout; return n == sess
func _unhandled_input(e: InputEvent) -> void:
	if D.is_empty(): return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ENTER]: get_viewport().set_input_as_handled(); principal()
	elif D.t == "rou" and phase == "mise" and e is InputEventMouseButton and e.pressed and survol:
		get_viewport().set_input_as_handled(); if e.button_index == MOUSE_BUTTON_LEFT: poser(survol)
		elif e.button_index == MOUSE_BUTTON_RIGHT: enlever(survol)
## Espace : le geste évident du moment
func principal() -> void:
	match D.t:
		"sous": if bandit.occupe: bandit.vite = 3.5
		else: lancer()
		"bj": if phase == "mise": distribuer()
		"rou": if phase == "mise": lancer_bille()
		"pok": if phase == "fini": donner()

# ───── les machines à sous
func lancer() -> void:
	if bandit == null or bandit.occupe: return
	mise = minf(mise, _cran(maxf(5.0, C().jetons), 0)); if not payer(mise): mot = "Plus assez de jetons"; auto = 0; _maj(); return
	var n := sess; var X := Bandit.prevoir(D.k); var x: float = roundf(X.x * mise * 100.0) / 100.0; gagner(x); C().montre = C().jetons - x; phase = "joue"; mot = ""; bandit.vite = 40.0 if jv.robot else (1.9 if rapide else 1.0); jv.sons.jouer("jeton"); _maj()   # le gain est déjà en poche : se lever ne le fait pas perdre
	await bandit.jouer(X, mise); if n != sess: return
	C().erase("montre"); phase = "mise"; if X.x >= 50: Empire.dire("Gros gain au casino", "%s d’un coup sur %s." % [Campagne.eur(x), Machines.M[D.k].n], "or")
	if auto > 0: auto -= 1
	_maj(); if auto > 0: if await _att(0.35): lancer()
	else: jv.garder()

# ───── le blackjack
func _place_main(m: int, n: int, i: int, nb: int) -> Vector3: var x := 0.0 if n == 1 else (m - (n - 1) / 2.0) * 0.46; return Vector3(x + (i - (nb - 1) / 2.0) * 0.062, 0.0012 * i, 0.40 - 0.022 * i)
func _place_banque(i: int) -> Vector3: return Vector3(-0.09 + i * 0.165, 0.0012 * i, -0.13)
func distribuer() -> void:
	if phase != "mise": return
	mise = minf(mise, _cran(maxf(10.0, C().jetons), 0)); if not payer(mise): mot = "Plus assez de jetons"; _maj(); return
	tapis.vider(); _bx = []; _mn = [[]]; _bn = []; B = Cartes.bj(sabot, mise); phase = "donne"; mot = ""; _bx.append(tapis.jetons(Vector3(0, 0, 0.60), mise, Vector3(0.3, 0.05, 0.9))); jv.sons.jouer("jeton"); _maj(); var J: Array = B.mains[0].c
	for i in 2: _mn[0].append(tapis.carte(J[i], _place_main(0, 1, i, 2), 0, 1, i * 0.5)); _bn.append(tapis.carte(B.banque[i] if i == 0 else -1, _place_banque(i), 0, 1, 0.25 + i * 0.5))
	if not await _att(1.4): return
	phase = "joue"; if B.etat == "fini": _banque()
	else: _maj()
func jouer_bj(g: String) -> void:
	if phase != "joue" or B.etat != "jeu": return
	var i: int = B.i; var x: float = Cartes.bj_main(B).mise; if g in ["doubler", "separer"] and not payer(x): mot = "Plus assez de jetons pour ça"; _maj(); return
	Cartes.bj_jouer(B, g); phase = "donne"; var n: int = B.mains.size(); var r := 0.0
	if g == "separer": var z: Node3D = _mn[i].pop_back(); _mn.insert(i + 1, [z]); _bx.insert(i + 1, null)
	for m in n:
		var c: Array = B.mains[m].c
		for k in c.size():
			if k < _mn[m].size(): tapis.glisser(_mn[m][k], _place_main(m, n, k, c.size()))
			else: _mn[m].append(tapis.carte(c[k], _place_main(m, n, k, c.size()), 0, 1, r)); r += 0.35
	if g in ["doubler", "separer"]:
		for q in _bx: if q: tapis.oter(q)
		_bx = []; for m in n: _bx.append(tapis.jetons(Vector3(0.0 if n == 1 else (m - (n - 1) / 2.0) * 0.46, 0, 0.60), B.mains[m].mise))
		jv.sons.jouer("jeton")
	_maj(); if not await _att(0.5 + r): return
	phase = "joue"; if B.etat == "fini": _banque()
	else: _maj()
func _banque() -> void:   # le croupier retourne sa carte, tire, et paie
	phase = "banque"; _maj(); var b: Array = B.banque; tapis.retourner(_bn[1], b[1]); if not await _att(0.75): return
	for i in range(2, b.size()): _bn.append(tapis.carte(b[i], _place_banque(i))); if not await _att(0.7): return
	gagner(B.rend); var mi := 0.0; for m in B.mains: mi += m.mise
	mot = "   ·   ".join(B.mots) + ("     + %s" % Campagne.eur(B.rend - mi) if B.rend > mi else ""); jv.sons.jouer("c_gain" if B.rend > mi else ("jeton" if B.rend == mi else "non"))
	for m in B.mains.size():
		var x: float = B.mains[m].rend; var p := Vector3(0.0 if B.mains.size() == 1 else (m - (B.mains.size() - 1) / 2.0) * 0.46, 0, 0.60); if x <= 0: if _bx[m]: _bx[m].create_tween().tween_property(_bx[m], "position", Vector3(0, 0, -0.3), 0.4)
		elif x > B.mains[m].mise: tapis.jetons(p + Vector3(0.13, 0, 0), x - B.mains[m].mise, Vector3(0, 0, -0.3))
	phase = "mise"; _maj(); jv.garder()

# ───── la roulette
func _case_monde(k: String) -> Vector3: var q := Cartes.centre(k) * 0.14; return Vector3(-0.52 + q.x, 0, -0.355 + q.y)
func _survol() -> void:
	var s := ""; var vp := get_viewport(); var m := vp.get_mouse_position(); var f := jv.camA.project_ray_normal(m); var o := jv.camA.project_ray_origin(m); var y: float = K().o.y + D.c.y
	if f.y < -0.05 and vp.gui_get_hovered_control() == null and not jv.robot: var p: Vector3 = o + f * ((y - o.y) / f.y) - K().o - D.c; s = Cartes.case_en((p.x + 0.52) / 0.14, (p.z + 0.355) / 0.14)
	if s == survol: return
	survol = s; if _halo == null: _halo = MeshInstance3D.new(); _halo.mesh = BoxMesh.new(); var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(1, 0.95, 0.6, 0.34); _halo.material_override = a; tapis.add_child(_halo)
	_halo.visible = s != ""; if s == "": return
	var t := Vector2(1, 1); if s == "n0": t = Vector2(1, 3)
	elif s.begins_with("d"): t = Vector2(4, 1)
	elif s in ["manque", "pair", "rouge", "noir", "impair", "passe"]: t = Vector2(2, 1)
	(_halo.mesh as BoxMesh).size = Vector3(t.x * 0.14 - 0.006, 0.002, t.y * 0.14 - 0.006); _halo.position = _case_monde(s) + Vector3(0, 0.002, 0); jv.menu.pc.dessous(s)
func poser(k: String, x := 0.0) -> void:
	x = x if x > 0 else mise; if C().jetons < x: mot = "Plus assez de jetons"; _maj(); return
	C().jetons -= x; R[k] = R.get(k, 0.0) + x; _pile(k); jv.sons.jouer("jeton"); _maj()
func enlever(k: String) -> void:
	if not R.has(k): return
	C().jetons += R[k]; R.erase(k); _pile(k); jv.sons.jouer("jeton"); _maj()
func _pile(k: String) -> void:
	if _rn.has(k): tapis.oter(_rn[k]); _rn.erase(k)
	if R.has(k): var t := tapis.jetons(_case_monde(k), R[k]); t.scale = Vector3(1.5, 1.2, 1.5); _rn[k] = t; for l in t.find_children("*", "Label3D", true, false): (l as Label3D).pixel_size *= 0.72; (l as Label3D).modulate = Color.WHITE
func effacer() -> void: for k in R.keys(): enlever(k)
func rejouer() -> void:
	var s := 0.0; for k in der: s += der[k]
	if s <= 0 or C().jetons < s: return
	for k in der: poser(k, der[k])
func total_mise() -> float:
	var s := 0.0; for k in R: s += R[k]
	return s
func lancer_bille(force := -1) -> void:
	if phase != "mise" or R.is_empty(): return
	var s := total_mise(); var c := C(); c.joue += s; c.total += s; c.du_jour += s; der = R.duplicate(); phase = "joue"; mot = "« Rien ne va plus. »"; if _halo: _halo.visible = false
	survol = ""; var n := force if force >= 0 else randi() % 37; var x := 0.0; for k in R: x += R[k] * Cartes.paye(k, n)
	gagner(x); c.montre = c.jetons - x; _bille_vue = true; _maj(); tapis.lancer(D.cyl, n, 6.0 if not jv.robot else 0.6); var id := sess
	while not tapis.fini(): await get_tree().process_frame; if id != sess: return
	(K() as Casino).numeros(i_jeu, n); jv.sons.jouer("c_gain" if x > s else ("jeton" if x > 0 else "non")); sorties.push_front(n); if sorties.size() > 14: sorties.pop_back()
	var coul := "zéro" if n == 0 else ("rouge" if n in Cartes.ROUGES else "noir"); mot = "%d, %s.  %s" % [n, coul, "Tu touches %s" % Campagne.eur(x) if x > 0 else "Rien cette fois"]; c.erase("montre"); _maj()
	if not await _att(1.9): return
	_bille_vue = false; var p := _case_monde("n%d" % n); tapis.mot(p + Vector3(0, 0.10, 0), str(n), 0.09, Hud.OR); for k in R:
		if Cartes.paye(k, n) <= 0:
			if _rn.has(k): _rn[k].create_tween().tween_property(_rn[k], "position", Vector3(0, 0, -0.5), 0.5)
		else: tapis.jetons(_case_monde(k) + Vector3(0.05, 0, 0.05), R[k] * (Cartes.paye(k, n) - 1.0), Vector3(0, 0, -0.5))
	if not await _att(1.8): return
	tapis.vider(); _halo = null if not is_instance_valid(_halo) else _halo; _rn = {}; R = {}; phase = "mise"; _maj(); jv.garder()

# ───── le poker
func cave(b: float) -> void:
	var x := minf(b * 50.0, C().jetons); if x < b * 20.0: return
	C().jetons -= x; bl = b; tp = [x]; for i in 4: tp.append(roundf(b * randf_range(35, 80)))
	C().cave = x; _don = randi() % 5; donner()
func donner() -> void:
	if bl <= 0 or phase not in ["table", "fini"]: return
	if tp[0] < bl: phase = "table"; bl = 0.0; C().erase("cave"); mot = "Tu n’as plus rien devant toi. Reprends une cave, ou lève-toi."; tapis.vider(); _maj(); return
	for i in range(1, 5): if tp[i] < bl * 8: tp[i] = roundf(bl * randf_range(40, 70))   # l'habitué sort de quoi continuer
	tapis.vider(); _pn = {"main": [], "table": [], "j": [[], [], [], [], []], "mots": [], "pot": null, "piles": [null, null, null, null, null]}; _don = (_don + 1) % 5; P = Cartes.poker(tp, bl, _don); phase = "joue"; mot = ""; var r := 0.0
	for k in 2: for i in 5: if P.J[i].c: var q := _siege(i); _pn.j[i].append(tapis.carte(P.J[i].c[k] if i == 0 else -1, q[0] + Basis(Vector3.UP, q[1]) * Vector3(-0.045 + k * (0.09 if i else 0.16) - (0.035 if i == 0 else 0.0), 0.001 * k, 0), q[1] + (0.06 - 0.12 * k if i else 0.0), 0.72 if i else 1.12, r, Vector3(0, 0.1, -0.5))); r += 0.11
	_montrer(); var n := sess; if await _att(1.0) and n == sess: _suite()
func _siege(i: int) -> Array:   # où sont ses cartes, et vers où elles regardent
	if i == 0: return [Vector3(0, 0, 0.47), 0.0]
	var q: Array = Casino.PLACES[i - 1]; return [Vector3(q[0] * 0.60, 0, q[1] * 0.56), q[2] - PI]
func _montrer() -> void:   # les mots, les tapis, le pot
	for n in _pn.mots: tapis.oter(n)
	_pn.mots = []; for i in 5:
		var j: Dictionary = P.J[i]; var q := _siege(i); var pl: Array = Casino.PLACES[i - 1] if i else [0, 0, 0]
		if i: _pn.mots.append(tapis.mot(Vector3(pl[0] * 0.98, 0.80, pl[1] * 0.98), "%s  %s" % [Cartes.autour[i - 1][0], Campagne.gros(j.tapis)], 0.036, Hud.IVOIRE if j.dedans else Color(0.6, 0.6, 0.6)))
		if i and j.dit: _pn.mots.append(tapis.mot(Vector3(pl[0] * 0.98, 0.72, pl[1] * 0.98), j.dit, 0.042, Hud.OR if P.tour != i else Color.WHITE))
		if _pn.piles[i]: tapis.oter(_pn.piles[i]); _pn.piles[i] = null
		if j.mise > 0: _pn.piles[i] = tapis.jetons(q[0] * 0.62 + Vector3(0.0 if i else 0.30, 0, 0.0 if i else -0.02), j.mise, null, true)
	if _pn.pot: tapis.oter(_pn.pot); _pn.pot = null
	var dej := 0.0; for j in P.J: dej += j.mise
	if P.pot - dej > 0: _pn.pot = tapis.jetons(Vector3(0, 0, -0.21), P.pot - dej)
	while _pn.table.size() < P.table.size(): var k: int = _pn.table.size(); _pn.table.append(tapis.carte(P.table[k], Vector3((k - 2) * 0.20625, 0, 0), 0, 1.0, 0.22 * (k if k < 3 else 0), Vector3(0, 0.1, -0.5)))
func _suite() -> void:   # la table joue jusqu'à ce que ce soit à toi
	var n := sess; _montrer(); _maj()
	while n == sess and not P.fini:
		if P.tour == 0: C().cave = P.J[0].tapis; relance = minf(P.haut + maxf(P.relance, P.bl), P.J[0].mise + P.J[0].tapis); phase = "toi"; _maj(); return
		fin_vite = not P.J[0].dedans; if not await _att(0.95): fin_vite = false; return
		fin_vite = false
		if P.tour < 0: Cartes.rue(P)
		else: var a := Cartes.habitue(P, P.tour); Cartes.poker_jouer(P, a[0], a[1]); jv.sons.jouer("carte" if a[0] == "coucher" else "jeton")
		_couche(); _montrer(); _maj()
	if n == sess: _abattre()
func _couche() -> void: for i in range(1, 5): if not P.J[i].dedans: for q in _pn.j[i]: if is_instance_valid(q): tapis.glisser(q, Vector3(0.1, 0, -0.42))
func jouer_poker(g: String) -> void:
	if phase != "toi" or P.tour != 0: return
	var av: float = P.J[0].total; Cartes.poker_jouer(P, g, relance); var x: float = P.J[0].total - av; var c := C(); c.joue += x; c.total += x; c.du_jour += x; c.cave = P.J[0].tapis; phase = "joue"; jv.sons.jouer("carte" if g == "coucher" else "jeton"); if g == "coucher": for q in _pn.j[0]: tapis.glisser(q, Vector3(0.1, 0, -0.42))
	_suite()
func regler_relance(d: int) -> void:
	var j: Dictionary = P.J[0]; var bas: float = minf(P.haut + maxf(P.relance, P.bl), j.mise + j.tapis); var pas := maxf(P.bl, roundf(P.pot * 0.25 / P.bl) * P.bl)
	relance = clampf(relance + d * pas if absi(d) < 9 else j.mise + j.tapis, bas, j.mise + j.tapis); _maj()
func _abattre() -> void:
	phase = "montre"; _montrer(); for i in 5: tp[i] = P.J[i].tapis
	C().cave = tp[0]; if P.montre:
		for i in range(1, 5): if P.J[i].dedans: for k in 2: tapis.retourner(_pn.j[i][k], P.J[i].c[k], 0.15 * i)
	var L := []; for i in P.gagnants: L.append("%s %s%s" % ["Tu gagnes" if i == 0 else Cartes.autour[i - 1][0] + " gagne", Campagne.eur(P.gains[i]), " avec %s" % Cartes.nom(P.J[i].c + P.table) if P.montre else ""])
	mot = "   ·   ".join(L); jv.sons.jouer("c_gain" if 0 in P.gagnants else "jeton"); C().top = maxf(C().top, P.gains.get(0, 0.0)); if _pn.pot and P.gagnants: var q := _siege(P.gagnants[0]); _pn.pot.create_tween().tween_property(_pn.pot, "position", q[0] * 0.85, 0.6)
	_maj(); if not await _att(1.2): return
	phase = "fini"; _maj(); jv.garder()

# ───── la roue du jour
func tourner_roue() -> void:
	var c := C(); if int(c.roue) == int(jv.V.jour): jv.dire("Un seul tour par jour. Reviens demain", "aide"); return
	c.roue = int(jv.V.jour); _lot = Machines.tire(range(16).map(func(i): return [i, ROUE[i][1]])); jv.garder(); roue_t = 0.0; _r0 = fposmod(K().roue.rotation.z, TAU); jv.j.cloue = true; jv.sons.jouer("c_bille")
	_r1 = TAU * 6.0 + _lot * TAU / 16.0 + randf_range(-0.13, 0.13)
func _roue(dt: float) -> void:
	var av := roue_t; roue_t += dt * (6.0 if jv.robot else 1.0); var x := minf(1.0, roue_t / 6.0); var S = K(); var a := lerpf(_r0, _r1, 1.0 - pow(1.0 - x, 3.0)); var pas := TAU / 16.0; if int(a / pas) != int(S.roue.rotation.z / pas) and av < 6.0: jv.sons.jouer("clic", null, -4)
	S.roue.rotation = Vector3(0, PI, a); if av < 6.0 and roue_t >= 6.0: _donner_lot()
	if roue_t > 8.2: roue_t = -1.0; jv.j.cloue = false
## des confettis au-dessus d'une machine ou de la roue
func fete(p: Vector3) -> void: for x in [-0.8, 0.8]: Effets.jouer("confettis", jv, p + Vector3(x, 0, 0), Vector3(-x * 0.4, 1, 0))
func _donner_lot() -> void:
	var l = ROUE[_lot][0]; if l is String and l == "voiture" or not l is String and l >= 5000: fete((K().roue as Node3D).global_position - Vector3.UP * 1.0)
	if l is String and l == "voiture":
		jv.sons.jouer("c_gros"); jv.V.garage.append({"m": Casino.VOITURE, "c": "d8a93a", "etat": 1.0, "ou": Garages.ou_libre()}); jv.hud.carte("Elle est à toi !", Auto.CAT[Casino.VOITURE][0], "Elle t’attend à ton garage"); Empire.dire("La voiture du casino", "La roue du jour s’est arrêtée au bon endroit.", "or")
	elif l is String: jv.sons.jouer("verre"); jv.sorties.ivre += 1.0; jv.V.sante = minf(100.0, jv.V.sante + 8.0); jv.dire("Un verre offert par la maison", "or")
	elif l > 0: C().jetons += float(l); C().pur += float(l); jv.sons.jouer("c_gros" if l >= 5000 else "c_gain"); jv.dire("La roue du jour : %s en jetons" % Campagne.eur(l), "or")
	else: jv.sons.jouer("non"); jv.dire("Rien aujourd’hui. Reviens demain", "aide")
	jv.garder()

# ───── braquer la caisse : dix secondes sous le feu des vigiles
func braquer() -> void:
	var S = K(); if S.peur: return
	jv.fermer(); S.peur = true; vol = 10.0; _coup = 2.6; jv.j.cloue = true; jv.V.vides["caisse_casino"] = jv.V.jour + 3; jv.sons.jouer("aie"); jv.sons.jouer("sting"); jv.dire("« Le coffre, vite ! » Tiens bon dix secondes, les vigiles tirent", "bad")
func _vol(dt: float) -> void:
	vol -= dt * (8.0 if jv.robot else 1.0); _coup -= dt; var S = K()
	if _coup < 0 and vol > 0:
		_coup = randf_range(1.1, 1.8); var q: Array = S.gens.filter(func(g): return g.role == "vigile"); if q: jv.sons.jouer("tir_xd", S.o + q.pick_random().p)
		if randf() < 0.75: jv.blesser(randf_range(7, 12))
	if S == null or jv.j.terre > 0: vol = -1.0; jv.j.cloue = false; return
	if vol > 0: return
	vol = -1.0; jv.j.cloue = false; var F: Array = Salle.LIEUX.casino.caisse; var x := roundf(randf_range(F[0], F[1])); Empire.sale(x); jv.sons.jouer("billets"); jv.dire("+ %s ! Sors de là, toute la police arrive" % Campagne.eur(x), "or"); jv.vie.chercher(4); jv.chauffe_en(jv.bat.porte, 25.0); Empire.stat("caisses", 1); jv.garder()
