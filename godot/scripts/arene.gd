class_name Arene extends Node
## Ce qu'on fait dans la Fosse : descendre depuis le casino, parier, écouter le soigneur, regarder de près, filer pendant une descente. Règles : fosse.gd, décor : cage.gd.
const FUITE := 24.0            # secondes pour sortir quand la police arrive
var jv: JeuVille
var paris := {}                # ce que tu as misé sur ce combat : "0", "1" ou "vite" -> le pari
var mise := 500.0
var avance := 0.0              # seul, on peut demander au gong de sonner plus tôt
var h := 0.0                   # l'horloge de la salle, en secondes
var n := -1
var regle := true              # les paris de ce combat sont payés
var vue := false               # collé au grillage
var file := -1.0
var descente := false          # ce combat-ci sera interrompu
var _lac := 0.0
var _cam := Transform3D()
var _cri := 0.0
func _init(v: JeuVille) -> void: jv = v; name = "Arene"
func S() -> Cage: return jv.piece as Cage
func c() -> Dictionary: return Fosse.combat(n)

# ───── entrer, sortir
func porte(e: float) -> Dictionary:   # la porte de service, au fond du casino
	if not Fosse.ouvert(jv.V.heure): return JeuVille._a("fosse", "« Local technique. » Le vigile te fixe. Reviens après 22 h", e, 0.3, func(): jv.dire("« Y a rien à voir ici. Avant 22 heures, en tout cas. »", "aide"))
	return JeuVille._a("fosse", "Descendre à la Fosse : %s" % Campagne.eur(Fosse.ENTREE), e, 0.45, entrer)
func entrer() -> void:
	if not Fosse.ouvert(jv.V.heure): return
	if not Empire.payer(Fosse.ENTREE, false, ""): jv.dire("« L’entrée, c’est %s. Pas de crédit. »" % Campagne.eur(Fosse.ENTREE), "bad"); return
	jv.sons.jouer("billets"); jv.noir(_entree)
func _entree() -> void:
	if jv.piece: jv.jetons.lever(); jv.piece.queue_free(); jv.piece = null
	jv.bat = jv.ville.lieux.casino; var P := Cage.new(); jv._dedans(P, P.pts.entree, PI); P.brut = _coup; paris = {}; regle = true; file = -1.0; descente = false; vue = false; avance = 0.0; n = -1; _caler(0.0, true)
	if not Reseau.a_plusieurs() and phase() > Fosse.CYCLE - 30.0: avance += 30.0; _caler(0.0, true)
	jv.hud.carte("La Fosse", "Un seul ressort", "Le bookmaker est à gauche"); if not jv.V.vu.has("fosse"): jv.V.vu.fosse = 1; jv.hud.conseil("Regarde les deux hommes et leur cote, puis parie au guichet, à gauche, avant le gong. Le soigneur, à droite, sait parfois quelque chose que le bookmaker ignore.", 11.0)
func sortir() -> void:
	vue = false; if not Sorties.ouvert("casino", jv.V.heure) or file >= 0 or jv.jetons.interdit(): file = -1.0; jv.sortir(); return
	jv.noir(func(): S().queue_free(); jv.piece = null; jv.jetons._entree(); jv.j.poser(jv.piece.o + jv.piece.pts.fosse + Vector3(0, 0, 1.3), 0.0))

# ───── l'heure du combat
func phase() -> float: return fposmod(h, Fosse.CYCLE)
func reste() -> float: return Fosse.PARIS - phase()
func ouverts() -> bool: return reste() > 1.0 and file < 0 and regle or reste() > 1.0 and file < 0
func _caler(dt: float, net := false) -> void:
	var v: float = Empire.temps() * JeuVille.JOUR / 24.0 + avance; h += dt; if net or not Reseau.a_plusieurs() or absf(v - h) > 0.8: h = v
	var k := int(floor(h / Fosse.CYCLE)); if k == n: return
	if n >= 0 and not regle: _payer()
	n = k; paris = {}; regle = false; descente = posmod(hash([k, "flics"]), 1000) < 45 and Fosse.F().vus > 2; S().lutter(c()); if jv.menu.id in ["fosse_book", "fosse_soin"]: jv.menu.refaire()
func gong() -> void:   # seul, on n'attend pas
	if Reseau.a_plusieurs() or reste() < 5.0: return
	avance += reste() - 4.0
func pas(dt: float) -> void:
	if not jv.piece is Cage: vue = false; return
	var P := S(); if file >= 0: _filer(dt); return
	_caler(dt); var ta := phase() - Fosse.PARIS; var av := P.ta; P.ta = ta; var C := c()
	if av < 0 and ta >= 0 and ta < 1.0: jv.sons.jouer("sonnerie", P.o + Cage.PC, -4.0); if jv.menu.id in ["fosse_book", "fosse_soin"]: jv.fermer(); jv.dire("Le gong ! Les paris sont fermés", "aide")
	if ta >= C.fin + 1.2 and not regle: _payer()
	jv.sons.boucle("foule", (0.16 + 0.30 * float(ta > 0) + 0.45 * P.chaud) * float(file < 0), null, dt)
	if descente and ta > C.fin * 0.45 and ta < C.fin: lancer_descente(); return
	if not Fosse.ouvert(jv.V.heure) and regle and ta > C.fin + 6.0: jv.dire("« C’est fini pour ce soir. Dehors, et vous n’avez rien vu. »", "aide"); sortir(); return
	_cri -= dt; if ta > 0 and P.chaud > 0.6 and _cri <= 0: _cri = randf_range(3.0, 6.0); jv.dire(["« Finis-le ! »", "« Debout ! Debout ! »", "« J’ai misé sur toi, relève-toi ! »", "« Au foie ! Au foie ! »"].pick_random(), "aide")
	if vue: _camera(dt)
	elif _lac > 0: _lac = 0.0; jv.j.cloue = false; if jv.auto == null: jv.j.cam.make_current()
func _coup(p: Vector3, e: Array) -> void:   # un coup vient de porter
	var P := S(); jv.sons.jouer("coup", P.o + p, -8.0 if e[5] else (0.0 if e[2] == 0 else 4.0)); if vue: jv.hud.secousse = maxf(jv.hud.secousse, 0.05 if e[5] else 0.10)
	if e[6]: jv.sons.jouer("sac", P.o + p, 3.0); jv.sons.jouer("aie", P.o + p, -2.0)
func _payer() -> void:
	regle = true; var C := c(); Fosse.F().vus += 1; if paris.is_empty(): return
	var x := 0.0; var m := 0.0; for k in paris: m += paris[k].x; x += Fosse.regler(C, paris[k])
	paris = {}; if x > 0: jv.sons.jouer("billets"); var tout := encaisser(x); jv.hud.carte("%s sort vivant" % C.L[C.g].n.get_slice(" ", 0), "+ %s" % Campagne.eur(x), "Le bookmaker te glisse une enveloppe" if tout else "Ton coffre-fort est plein : le reste en jetons du casino"); Progression.gain("recette", "", clampf((x - m) / 20000.0, 0.05, 1.0)) if x > m else null
	else: jv.dire("Perdu : %s" % Campagne.eur(m), "bad")
	jv.garder()
## ce qui ne tient pas dans le coffre-fort est payé en jetons du casino : rien ne se perd
func encaisser(x: float) -> bool:
	var r := x - Empire.sale(x); if r < 1.0: return true
	jv.jetons.C().jetons += r; return false
func miser(sur: String) -> bool:
	if not ouverts() or paris.has(sur): return false
	var B := Fosse.parier(c(), sur, mise); if B.is_empty(): return false
	paris[sur] = B; jv.sons.jouer("billets"); return true
func regler_mise(d: int) -> void: var K := [100.0, 200.0, 500.0, 1000.0, 2000.0, 5000.0, 10000.0]; mise = K[clampi(K.find(mise) + d, 0, K.size() - 1)]

# ───── collé au grillage
func regarder() -> void:
	vue = not vue; if vue: _lac = 1.0; _cam = jv.j.cam.global_transform.orthonormalized(); jv.j.cloue = true; jv.j.bouge = Vector2.ZERO; jv.camA.fov = 58; jv.camA.global_transform = _cam; jv.camA.make_current()
func _camera(dt: float) -> void:
	var P := S(); var E := Fosse.etat(c(), maxf(P.ta, 0.0)); var m: Vector2 = (E.q[0].p + E.q[1].p) / 2; var ap: float = P.ta - c().fin; var d: Vector2 = E.q[0].p - E.q[1].p
	if P.ta < 0: m = Vector2.ZERO
	var a := d.angle() + PI / 2 if P.ta > 1.6 and ap < 0 else 1.57 + 0.12 * sin(P.t * 0.2); var u := Vector2(cos(a), sin(a)); if u.dot(Vector2(_cam.origin.x - P.o.x - Cage.PC.x, _cam.origin.z - P.o.z - Cage.PC.z)) < 0: u = -u
	var o := m + u * (2.7 if ap < 0 else 3.1); o = o.limit_length(Cage.R * 0.86); var vers := Vector3(m.x, Cage.Y0 + (1.15 if ap < 0 else 0.55), m.y); var ou := P.o + Cage.PC + Vector3(o.x, Cage.Y0 + 1.55, o.y); vers += P.o + Cage.PC
	var T := Transform3D(Basis.looking_at(vers - ou), ou); _cam = _cam.interpolate_with(T, 1.0 - exp(-dt * 1.9)); jv.camA.global_transform = _cam

# ───── la descente
func lancer_descente() -> void:
	descente = false; file = FUITE; vue = false; jv.j.cloue = false; jv.j.cam.make_current(); if jv.menu.id: jv.fermer()
	var m := 0.0; for k in paris: m += paris[k].x
	if m > 0: encaisser(m)
	paris = {}; regle = true; S().evacuer(); jv.sons.jouer("sting"); jv.hud.carte("Descente !", "La police arrive : la porte verte, au fond à gauche", "Les mises sont rendues" if m > 0 else "")
func _filer(dt: float) -> void:
	file -= dt; if file < 0: jv.dire("La police bloque les sorties", "bad"); jv._arrete(2)

# ───── ce qu'on peut faire
func actions(p: Vector3) -> Array:
	var P := S(); var q := p - P.o; var L := []; var a := func(id: String, t: String, ou: Vector3, r: float, dur: float, f: Callable): var e := Vector2(q.x - ou.x, q.z - ou.z).length(); if e < r: L.append(JeuVille._a(id, t, e, dur, f))
	if vue: return [JeuVille._a("grille", "Lâcher le grillage", 0.0, 0.2, regarder)]
	a.call("issue", "Filer par la porte de secours", P.pts.issue, 1.9, 0.4, sortir)
	if file >= 0: return L
	a.call("sortie", "Remonter au casino" if Sorties.ouvert("casino", jv.V.heure) else "Sortir", P.pts.sortie, 1.9, 0.4, sortir)
	a.call("book", "Parier" if ouverts() else "Les paris sont fermés", P.pts.book, 2.3, 0.25, func(): jv.ouvrir("fosse_book") if ouverts() else jv.dire("« Trop tard, mon grand. Au prochain. »", "aide"))
	a.call("soin", "Parler au soigneur", P.pts.soin, 2.1, 0.25, func(): jv.ouvrir("fosse_soin")); a.call("verre", "Prendre une bière : 10 €", P.pts.bar, 1.9, 0.3, verre)
	var e := Vector2(q.x - Cage.PC.x, q.z - Cage.PC.z).length(); if e < Cage.R + 2.6 and absf(q.x) < 5.6: L.append(JeuVille._a("grille", "Se coller au grillage", e - Cage.R + 0.5, 0.25, regarder))
	return L
func verre() -> void:
	if not Empire.payer(10.0, false, ""): return
	jv.sons.jouer("verre"); jv.sorties.ivre += 0.8; jv.V.sante = minf(100.0, jv.V.sante + 3.0); jv.dire("Tiède. Comme d’habitude", "aide")
func objectif() -> Array:
	if file >= 0: return ["Descente !", "Sors par la porte verte, au fond à gauche"]
	if ouverts(): return ["La Fosse", "Parie au guichet, à gauche. Le gong sonne dans %d s" % ceili(reste())]
	return ["La Fosse", "Regarde jusqu’au bout" if S().ta < c().fin else "On emporte le perdant. Prochain combat dans un instant"]
func reperes() -> Array: return [[S().o + S().pts.issue + Vector3.UP * 2.2, "Sortie", Color("6ee08a")]] if file >= 0 else []
func dessiner(H: HudVille, W: float) -> void:   # au-dessus de l'image : les deux hommes, leur vie, ce que tu as misé
	var P := S(); if P.c.is_empty(): return
	if file >= 0: H._tx(Hud.T1, W / 2, 128, "%d s" % ceili(file), 54, Hud.ROUGE.lightened(0.2), 1); H._tx(Hud.T3, W / 2, 156, "avant que la police bloque les portes", 22, Hud.IVOIRE, 1); return
	H.draw_rect(Rect2(W / 2 - 440, 28, 880, 92 + 28 * paris.size()), Color(0.02, 0.03, 0.05, 0.55))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var co := Color("ff4632") if i == 0 else Color("5a9cff"); var x := W / 2 + s * 60.0; H._tx(Hud.T2, x, 58, P.c.L[i].n, 25, co.lerp(Color.WHITE, 0.25), 2 if i == 0 else 0); var a := P.pv(i) / 100.0
		if i == 0: H._barre(x - 360, 72, 360, 12, 0.0, co); H.draw_rect(Rect2(x - 360 * a, 72, 360 * a, 12), co)
		else: H._barre(x, 72, 360, 12, a, co)
		H._tx(Hud.T3, x, 108, "cote %.2f" % P.c.cotes[i], 19, Color(Hud.IVOIRE, 0.75), 2 if i == 0 else 0)
	H._tx(Hud.T1, W / 2, 88, "%d" % ceili(-P.ta) if P.ta < 0 else ("%d:%02d" % [int(minf(P.ta, P.c.fin)) / 60, int(minf(P.ta, P.c.fin)) % 60]), 40, Hud.IVOIRE, 1)
	var y := 140.0; for k in paris: H._tx(Hud.T2, W / 2, y, "%s sur %s : %s à gagner" % [Campagne.eur(paris[k].x), "un combat court" if k == "vite" else ("rouge" if k == "0" else "bleu"), Campagne.eur(paris[k].x * paris[k].c)], 21, Hud.OR, 1); y += 28
