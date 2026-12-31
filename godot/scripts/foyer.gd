class_name Foyer extends Node
## Chez toi, en ville : visiter un logement à vendre, y entrer, dormir, manger, s'asseoir, ouvrir la cache. Les règles sont dans Immo, le décor dans Logis.
var jv: JeuVille
var _vu := []                  # ce que montre l'intérieur, pour le refaire quand un ami ou un menu change quelque chose
var _t := 0.0
var essai := "-"               # l’intérieur qu’on regarde avant de payer (« - » : aucun)
var _vote: PanelContainer      # la proposition d’un ami, avec oui et non
var _vq := ""
var _vt := {}
var _panneaux := {}            # logement -> la pancarte « À vendre »

func _init(v: JeuVille) -> void: jv = v; name = "Foyer"
func _ready() -> void:
	Immo.placer(jv.ville); Usine.placer(jv.ville); Palier.placer(jv.ville); Societes.installer(jv.ville)
	for k in Immo.BIENS: if jv.ville.lieux.has(k): _panneaux[k] = _pancarte(jv.ville.lieux[k])
	if jv.ville.lieux.has("usine"): _panneaux.usine = _pancarte(jv.ville.lieux.usine)
	if jv.ville.lieux.has("rubis"): _panneaux.rubis = _pancarte(jv.ville.lieux.rubis)
	_panneaux.planque = _pancarte(jv.ville.lieux.planque); _afficher()
func logis() -> Logis: return jv.piece as Logis
static func est(k: String) -> bool: return Immo.BIENS.has(k)
func _pancarte(o: Dictionary) -> Node3D:
	var n := Node3D.new(); jv.ville.add_child(n); n.transform = Transform3D(Basis(Vector3.UP, atan2(o.dir.x, o.dir.z)), o.porte + o.dir * 0.42 + Basis(Vector3.UP, atan2(o.dir.x, o.dir.z)) * Vector3(1.5, 0, 0))
	for q in [[Vector3(0, 1.0, 0), Vector3(0.06, 2.0, 0.06), Color(0.86, 0.85, 0.82)], [Vector3(0, 1.75, 0.05), Vector3(1.0, 0.62, 0.03), Color(0.72, 0.10, 0.08)], [Vector3(0, 1.53, 0.068), Vector3(1.0, 0.18, 0.01), Color(0.95, 0.94, 0.90)]]:
		var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[1]; m.mesh = b; m.position = q[0]; m.material_override = Piece.mat("", q[2], 1, 0.5); m.visibility_range_end = 120.0; n.add_child(m)
	Hud.polices()
	for q in [["À VENDRE", 0.21, 1.86, Color.WHITE], ["VALMÈRE IMMOBILIER", 0.085, 1.53, Color(0.15, 0.15, 0.17)]]:
		var l := Label3D.new(); l.text = q[0]; l.font = Hud.T2; l.font_size = 72; l.pixel_size = q[1] / 72.0; l.outline_size = 0; l.modulate = q[3]; l.position = Vector3(0, q[2], 0.08); l.double_sided = false; l.visibility_range_end = 60.0; n.add_child(l)
	return n
func _afficher() -> void: for k in _panneaux: _panneaux[k].visible = not (Empire.abri() if k == "planque" else Usine.a_moi() if k == "usine" else Nuits.a_moi(k) if k == "rubis" else Immo.B(k).a_moi)

# ───── la porte
func porte(k: String, e: float) -> Dictionary:
	var C: Dictionary = Immo.BIENS[k]; var b := Immo.B(k)
	if not b.a_moi: return JeuVille._a(k, "Visiter : %s, %s" % [C.n, Campagne.eur(C.prix)], e, 0.35, visiter.bind(k))
	if b.role == "location": return JeuVille._a(k, "%s, loué : voir les comptes" % C.n, e, 0.3, func(): jv.ouvrir("bien", k))
	return JeuVille._a(k, "Rentrer chez toi" if b.role == "logement" else "Entrer : " + C.n, e, 0.35, entrer.bind(k))
func visiter(k: String) -> void:
	if jv.vie.etoiles: jv.dire("L’agence ne fait pas visiter avec la police aux trousses", "bad"); return
	jv.noir(func(): _dedans(k, true); jv.hud.carte(Immo.BIENS[k].n, "À vendre", Campagne.eur(Immo.BIENS[k].prix)))
func entrer(k: String) -> void:
	var n: int = jv.vie.etoiles
	if n and jv.vie.vus: jv.dire("La police te voit : disparais d’abord de sa vue", "bad"); return
	if jv.V.balise and jv.V.fonds: jv.dire("Il y a une balise dans les sacs : trouve-la avant de rentrer", "bad"); jv.fourgon.balise = 0.0; return
	if n: jv.vie.calmer(); Immo.mefier(k, 7.0 * n)
	elif Empire.nuit(): Immo.mefier(k, 1.5)
	if Empire.total(jv.V.sac) > 100 or jv.poids() > 15: Immo.mefier(k, 2.0)
	if not Empire.abri(): _poser(k)
	jv.noir(func(): _dedans(k, false); jv.hud.carte(Immo.BIENS[k].n, "", "La police a perdu ta trace" if n else Immo.humeur(k)))
## sans planque, tout se range au studio : le butin sous le lit, les billets sous le matelas, et de quoi repartir
func _poser(k: String) -> void:
	jv.fourgon.livrer(); var n := 0; for z in jv.V.get("butin", {}): n += int(jv.V.butin[z])
	jv.ranger(); jv.V.gilet = 100.0; jv.V.mun = {}; for d in jv.V.drogue.keys(): var pur: float = jv.V.drogue[d].pur; Empire.melanger(Immo.B(k).drogue, d, Empire.retirer(jv.V.drogue, d, Immo.place(k)), pur)
	var reste := 0; for z in jv.V.butin: reste += int(jv.V.butin[z])
	if n > reste: jv.dire("%d objet%s sous le lit. Téléphone, « Revendre »" % [n - reste, "s" if n - reste > 1 else ""], "or")
	if reste: jv.dire("Plus de place ici : %d objets restent dans ton sac. Il te faudrait un QG" % reste, "bad")
func _dedans(k: String, vis: bool) -> void:
	jv.bat = jv.ville.lieux[k]; var L := Logis.new(k, jv.ville.nuit, vu(k), vis); jv._dedans(L, L.pts.entree, PI); _vu = _etat(k, vis)
## le logement tel qu’on le montre : l’intérieur qu’on essaie passe devant le vrai
func vu(k: String) -> Dictionary:
	var b := Immo.B(k); if essai == "-": return b
	var c := b.duplicate(); c.style = essai; c.deco = 2 if essai else 0; c.ret = {}; c.erase("mil"); return c
func essayer(k: String, s: String) -> void:
	essai = s; if logis() and logis().k == k: refaire(); jv.capturer(false)
func _etat(k: String, vis: bool) -> Array: var b := vu(k); return [str([b.deco, b.get("style", ""), b.get("mil", ""), b.get("ret", {})]), b.role, b.a_moi, vis, str(Montres.C()), b.porte, b.drogue.hash(), b.butin.hash(), b.cash, _labo(k)]
func _labo(k: String) -> int: var X := Usine.U("labo"); return ([X.lots.keys()] + X.bacs.keys().map(func(i): return [i, roundi(X.bacs[i].t * 8), X.bacs[i].eau < 0.3, X.bacs[i].get("v", "")])).hash() if X.a_moi and X.ou == k else 0
func quitter() -> void: jv.sorties.lever(); jv.sortir()
var _pose := false
## pendant qu'on choisit son intérieur, la pièce se montre à gauche du menu
func _camera() -> void:
	var S := logis(); var voir: bool = S != null and jv.menu.id in ["bien", "interieur"] and S.k == jv.menu.arg
	if not voir:
		if _pose: _pose = false; if jv.auto == null and jv.piece: jv.j.cam.make_current()
		return
	if not _pose: _pose = true; jv.camA.make_current()
	jv.camA.global_transform = S.vue(); jv.camA.rotate_y(-0.42); jv.camA.fov = S.vue_fov()
func _process(dt: float) -> void:
	_camera()
	_t -= dt; if _t > 0: return
	_t = 0.4; _afficher(); _votes(); if essai != "-" and not jv.menu.id in ["bien", "interieur"]: essai = "-"
	var L := logis(); if L == null or jv.etat == "noir": return
	if jv.sorties.mode == "assis" and jv.V.sante < 100.0: jv.V.sante = minf(100.0, jv.V.sante + (1.6 if L.pts.get("bain") == null or jv.j.position.distance_to(L.o + L.pts.bain) > 1.0 else 3.6))
	var b := Immo.B(L.k); var n := _etat(L.k, L.visite); if n == _vu: return
	if not L.visite and (not b.a_moi or b.role == "location"):
		if jv.etat == "menu": jv.fermer()
		jv.dire("Ce logement n’est plus à toi" if not b.a_moi else "Le locataire emménage", "aide"); quitter(); return
	if n.slice(0, 4) == _vu.slice(0, 4) and not (L.visite and b.a_moi): _vu = n; L.ranger(b)
	else: refaire()
## refaire la pièce sans en sortir : travaux, nouveau rôle, clés remises, ou le jour qui s'est levé
func refaire() -> void:
	var L := logis(); var k := L.k; var vis: bool = L.visite and not Immo.B(k).a_moi; jv.sorties.lever(); var p: Vector3 = jv.j.position; var cap: float = jv.j.lacet; jv.piece = null; L.queue_free()
	jv.ville.regler_heure(jv.V.heure); _dedans(k, vis); if (p - logis().o - logis().pts.gerer).length() < 2.5: jv.j.poser(p, cap)

# ───── ce qu'on peut faire dedans
func dedans(p: Vector3) -> Array:
	var S := logis(); var q := p - S.o; var L := []; var k := S.k; var b := Immo.B(k); var A := func(id: String, t: String, d: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, d, dur, f))
	if jv.sorties.mode: return jv.sorties.gestes()
	var e := q.distance_to(S.pts.sortie); if e < 1.5: A.call("sortie", "Sortir", e, 0.35, quitter)
	e = q.distance_to(S.pts.gerer); if e < 1.1: A.call("bien", "Le dossier de vente" if S.visite else "Gérer le logement", e, 0.3, func(): jv.ouvrir("bien", k))
	if S.visite:
		e = q.distance_to(S.agent.position); if e < 2.2: A.call("agent", "Parler à l’agent immobilier", e, 0.3, func(): jv.ouvrir("bien", k))
		return L
	e = q.distance_to(S.pts.montres); if e < 0.9: A.call("montres", "Ta collection de montres (%d)" % Montres.nb(), e, 0.3, func(): jv.ouvrir("collection"))
	e = q.distance_to(S.pts.cache); if e < 1.8: A.call("cache", "Ouvrir la cache", e, 0.3, func(): jv.ouvrir("cache", k))
	e = q.distance_to(S.pts.canape + Vector3(-0.2, 0, 0)); if e < 1.7: A.call("canape", "S’asseoir", e, 0.4, asseoir)
	if b.role == "atelier": e = q.distance_to(S.pts.table); if e < 1.6: A.call("table", "Couper la marchandise", e, 0.3, func(): jv.ouvrir("atelier", k))
	if S.jeux: for i in S.jeux.size():
		var J: Dictionary = S.jeux[i]; e = Vector2(q.x - J.p.x, q.z - J.p.z).length(); if e < 1.0 and not J.pris and jv.jetons.D.is_empty(): A.call("jeu%d" % i, "Jouer : %s, %s de jetons" % [Machines.M[J.k].n, Campagne.eur(jv.jetons.C().jetons)], e, 0.35, jv.jetons.asseoir.bind(i))
	if S.pts.has("bain"): e = q.distance_to(S.pts.bain); if e < 2.3: A.call("bain", "Se glisser dans le jacuzzi", e, 0.5, baigner)
	if S.pts.has("danse"): e = q.distance_to(S.pts.danse); if e < 2.0: A.call("danse", "Arrêter de danser" if jv.j.an == "danse" else "Danser", e, 0.3, func(): Danse.preparer(self); jv.nuit.danser(jv.j.an != "danse"))
	if b.role == "logement":
		jv.ouvrage.chez_moi(k, q, S, A)
		e = q.distance_to(S.pts.lit); if e < 1.5: A.call("lit", "Dormir jusqu’%s" % ("au soir" if Empire.prochain()[0] > 12.0 else "au matin") if not Reseau.a_plusieurs() else "S’allonger un moment", e, 0.6, dormir)
		e = q.distance_to(S.pts.penderie); if e < 1.2: A.call("penderie", "Changer de tenue", e, 0.3, func(): jv.ouvrir("penderie"))
		e = q.distance_to(S.pts.frigo); if e < 1.2: A.call("frigo", "Manger un morceau" if Empire.temps() >= jv.V.frigo else "Le frigo est vide pour l’instant", e, 0.6, manger)
	return L
func asseoir() -> void: var S := logis(); jv.sorties._fixer(S.o + S.pts.canape + Vector3(-0.12, 0, 0), -PI / 2, "assis", 1.18); jv.sorties.mode = "assis"
func baigner() -> void: var S := logis(); jv.sorties._fixer(S.o + S.pts.bain + Vector3(0, 0.12, 0), PI, "assis", 1.05); jv.sorties.mode = "assis"; jv.dire("Eau chaude, plus un bruit. Tu récupères deux fois plus vite", "or")
func manger() -> void:
	if Empire.temps() < jv.V.frigo: jv.dire("Rien de frais avant quelques heures", "aide"); return
	jv.V.frigo = Empire.temps() + 8.0; jv.sorties._manger(["Chez toi", 0, 30, 8.0])
## seul, on dort jusqu'au soir ou au matin ; à plusieurs, on se repose sans faire avancer l'heure des autres
func dormir() -> void:
	jv.noir(_sommeil, 0.9)
func _sommeil() -> void:
	var V: Dictionary = jv.V; var h := 0.0; if not Reseau.a_plusieurs(): h = Empire.dormir()
	V.sante = 100.0; V.repos = Empire.temps() + 14.0; var L := logis(); if L == null: return
	if not Immo.B(L.k).a_moi: _vu = []; return   # l'huissier est passé pendant la nuit
	refaire(); L = logis(); jv.j.poser(L.o + L.pts.lit, PI); jv.hud.carte(Empire.jour_nom().capitalize() + ", " + jv.heure_txt() if h > 0 else "Un peu de repos", "", "Reposé : tu cours plus longtemps aujourd’hui"); jv.garder()

# ───── à plusieurs, on choisit ensemble (règles : Styles)
static func equipe() -> int: return 1 + (Reseau.amis.size() if Reseau.a_plusieurs() else 0)
func proposer(k: String, quoi: String, s: String) -> bool:
	if not Styles.proposer(k, quoi, s, Reseau.moi_i, equipe(), Reglages.pseudo()): return false
	_vt[k] = 0.0; jv.dire("Proposé à l’équipe : sans refus, c’est fait dans %d secondes" % int(Styles.ATTENTE), "or"); return true
func _votes() -> void:   # appelé toutes les 0,4 s : montrer la question, compter les voix de ce que j'ai proposé
	var q := ""
	for k in Immo.BIENS:
		var x := Styles.vote(k); if x.is_empty(): _vt.erase(k); continue
		if int(x.par) == Reseau.moi_i:
			_vt[k] = _vt.get(k, 0.0) + 0.4; x.n = equipe(); var c := Styles.compte(x, _vt[k]); if c == 0: continue
			var t := Styles.intitule(x); var ok := Styles.conclure(k, c > 0); var m := "%s : %s, %s" % [Immo.BIENS[k].n, t, "c’est fait" if ok else ("refusé par l’équipe" if c < 0 else "pas assez d’argent")]; jv.dire(m, "or" if ok else "bad"); jv.coop.dit("annonce", [m, "ok" if ok else "bad"]); if ok: jv.sons.jouer("billets")
			if ok and jv.menu.id in ["bien", "interieur"]: essai = "-"; jv.menu.refaire()
		elif Reseau.role == "hote" and not Reseau.amis.values().any(func(a): return int(a.i) == int(x.par)): Immo.B(k).erase("vote")   # celui qui proposait est parti
		elif not x.v.has(str(Reseau.moi_i)): q = k
	if q == _vq: return
	_vq = q; if is_instance_valid(_vote) and _vote: _vote.queue_free()
	_vote = null; if q == "": return
	var x := Styles.vote(q); _vote = PanelContainer.new(); _vote.add_theme_stylebox_override("panel", Menus.carte(Color(0.03, 0.06, 0.10, 0.94), Hud.OR, 20, 14)); jv.hud.add_child(_vote); _vote.anchor_left = 0.5; _vote.anchor_right = 0.5; _vote.offset_top = 150; _vote.grow_horizontal = Control.GROW_DIRECTION_BOTH; var v := VBoxContainer.new(); _vote.add_child(v)
	for z in [["%s propose %s" % [x.nom, Styles.intitule(x)], 26, Hud.OR], ["%s, pour %s" % [Immo.BIENS[q].n, Campagne.eur(Styles.cout(q, x.quoi, x.s))], 22, Hud.IVOIRE], ["F1 : oui        F2 : non", 24, Color.WHITE]]: var l := Label.new(); l.text = z[0]; l.add_theme_font_override("font", Hud.T2); l.add_theme_font_size_override("font_size", z[1]); l.add_theme_color_override("font_color", z[2]); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
func repondre(oui: bool) -> bool:
	if _vq == "": return false
	Styles.voter(_vq, Reseau.moi_i, oui); jv.sons.jouer("clic"); jv.dire("Tu as dit %s" % ("oui" if oui else "non"), "aide"); _t = 0.0; return true
func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_F1, KEY_F2] and repondre(e.physical_keycode == KEY_F1): get_viewport().set_input_as_handled()
