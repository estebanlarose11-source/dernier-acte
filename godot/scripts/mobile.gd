class_name Mobile extends Control
## Le téléphone que l'on tient : un vrai écran, des applications, des messages. Les règles sont ailleurs, ici on ne fait que montrer et appuyer.
const LG := 486.0; const HT := 968.0; const W := 418.0        # coque, et largeur utile de l'écran
const APPS := [   # nom, titre, dessin, deux couleurs
	["activites", "Activités", "etoile", "d9a653", "8a5f1c"], ["conseils", "Le guide", "drapeau", "f0a53a", "b8562a"], 	["empire", "Mon empire", "couronne", "d9a653", "8a5f1c"], ["adjoint", "Adjoint", "groupe", "5fa8d8", "2a5f94"], ["messages", "Messages", "bulle", "35c759", "1f9a45"], ["carte", "Plan", "plan", "4aa3f0", "2f6fd0"], ["butin", "Revendre", "sac", "f0a53a", "d06a1c"], ["banque", "Argent", "billets", "3fb0a0", "1f7f78"],
	["livrer", "Livraisons", "plan", "e8703a", "a03c14"], ["taxi", "Taxi", "auto", "f5c83a", "d89a12"], ["soc", "Entreprises", "boutique", "2f8f6a", "1a5a44"], ["immo", "Immobilier", "maison", "e2604f", "a82f3a"], ["gang", "Le gang", "groupe", "8a6cf0", "5a3fc0"], ["roles", "Missions", "etoile", "e0913a", "a8561a"], ["defis", "Défis", "drapeau", "e0483a", "8a1f2a"], ["quartiers", "La ville", "drapeau", "e8b93a", "a87a12"], ["helico", "Hélico", "helico", "4a90c8", "24507c"], ["histoire", "Histoire", "feu", "c0463a", "7a1f1c"], ["cartel", "Cartel", "club", "c0466a", "7a1f48"],
	["acces", "Accès", "cle", "5f7488", "35465a"], ["fourgon", "Valgarde", "gilet", "5a6f3a", "36481f"], ["amis", "Amis", "coeur", "f0568a", "b82a62"], ["nadia", "Nadia", "coeur", "b8436a", "6e1f3e"], ["reglages", "Réglages", "roue", "8a8f98", "565b64"]]
var m: MenuVille; var jv: JeuVille; var app := ""
var ecran := Panel.new()
static func st(c: Color, r := 18, mx := 0.0, my := 0.0) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.corner_detail = 10; s.content_margin_left = mx; s.content_margin_right = mx; s.content_margin_top = my; s.content_margin_bottom = my; return s
func _init(q: MenuVille, a := "") -> void: m = q; jv = q.jv; app = a
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_RIGHT_WIDE); offset_left = -LG - 120; offset_right = -120; mouse_filter = MOUSE_FILTER_IGNORE
	var co := Panel.new(); co.anchor_top = 0.5; co.anchor_bottom = 0.5; co.offset_top = -HT / 2; co.offset_bottom = HT / 2; co.size.x = LG; co.custom_minimum_size.x = LG; var s := st(Color("0b0c10"), 66); s.border_color = Color("6d727c"); s.set_border_width_all(4); s.shadow_color = Color(0, 0, 0, 0.6); s.shadow_size = 34; co.add_theme_stylebox_override("panel", s); add_child(co)
	for q in [[-7.0, 190.0, 62.0], [-7.0, 268.0, 62.0], [LG + 3.0, 224.0, 104.0]]: var b := Panel.new(); b.add_theme_stylebox_override("panel", st(Color("565b64"), 3)); b.position = Vector2(q[0], q[1]); b.size = Vector2(4, q[2]); co.add_child(b)
	ecran.position = Vector2(14, 14); ecran.size = Vector2(LG - 28, HT - 28); ecran.add_theme_stylebox_override("panel", st(Color("10141d"), 52)); ecran.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW; co.add_child(ecran)
	if app == "": _accueil()
	else: _appli()
	var f := _Fond.new(); f.mode = 1; f.heure = jv.heure_txt().replace(" h ", ":"); f.amis = Reseau.actif(); f.size = ecran.size; ecran.add_child(f)
	if app != m._mob: m._mob = app; ecran.modulate.a = 0.0; ecran.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(ecran, "modulate:a", 1.0, 0.14)

# ───── l'écran d'accueil
func _accueil() -> void:
	var f := _Fond.new(); f.nuit = Empire.nuit(); f.size = ecran.size; ecran.add_child(f); var v := VBoxContainer.new(); v.position = Vector2(20, 58); v.size = Vector2(W, 0); v.add_theme_constant_override("separation", 0); ecran.add_child(v)
	_t(v, jv.heure_txt().replace(" h ", ":"), 78, Hud.T1, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); _t(v, Empire.jour_nom().capitalize() + "  ·  " + Ville.quartier(jv.ici().x, jv.ici().z), 21, Hud.T3, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER); _vide(v, 12)
	var w := _carte(v, Color(0.04, 0.07, 0.12, 0.62)); var o: Array = jv.objectif(); _t(w, "Pixel", 19, Hud.T2, Hud.OR); _t(w, o[1], 21, Hud.T3, Color.WHITE); _vide(v, 18)
	var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 22); g.add_theme_constant_override("v_separation", 11); v.add_child(g); for a in APPS: if a[0] != "amis" or Reseau.actif(): _icone(g, a)
	_barre()
func badge(k: String) -> int:
	match k:
		"adjoint": return mini(9, Adjoint.neufs() + int(not Alertes.E().is_empty()))
		"messages": return mini(9, _messages().size())
		"butin": return mini(99, Campagne.C.stock.values().reduce(func(n, q): return n + int(q), 0))
		"amis": return Reseau.amis.size()
		"acces": return Acces.SORTES.keys().reduce(func(n, q): return n + Acces.nb(q), 0)
	return 0
func _icone(p: Node, a: Array) -> void:
	var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 5); c.custom_minimum_size.x = 88; p.add_child(c); var b := Button.new(); b.custom_minimum_size = Vector2(78, 78); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.tooltip_text = ""; c.add_child(b); b.set_meta("app", a[0])
	for q in [["normal", 0.0], ["hover", 0.18], ["pressed", -0.15], ["focus", 0.0]]: var s := st((Color(a[3]) as Color).lerp(Color(a[4]), 0.35).lightened(maxf(0, q[1])).darkened(maxf(0, -q[1])), 23); s.border_color = Color(1, 1, 1, 0.9 if q[0] in ["hover", "focus"] else 0.16); s.set_border_width_all(3 if q[0] in ["hover", "focus"] else 1); s.draw_center = q[0] != "focus"; b.add_theme_stylebox_override(q[0], s)
	var d := _Dessin.new(); d.n = a[2]; d.size = Vector2(78, 78); d.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(d); b.pressed.connect(func(): jv.sons.jouer("clic"); ouvrir(a[0]))
	_t(c, a[1], 18, Hud.T3, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER); var n := badge(a[0]); if n <= 0: return
	var r := Label.new(); r.text = str(n); r.add_theme_font_override("font", Hud.T2); r.add_theme_font_size_override("font_size", 17); r.add_theme_stylebox_override("normal", st(Color("ff3b30"), 14, 8, 1)); r.position = Vector2(57, -8); r.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(r)
func ouvrir(k: String) -> void:
	match k:
		"carte": m.ouvrir("carte")
		"immo": m.ouvrir("agence")
		"cartel", "acces": m.ouvrir(k)
		"reglages": m.ouvrir("reglages")
		_: m.ouvrir("telephone", k if k else null)

# ───── une application
func _appli() -> void:
	var A: Array = APPS.filter(func(a): return a[0] == app)[0]; var h := HBoxContainer.new(); h.position = Vector2(12, 54); h.size = Vector2(W + 16, 56); h.add_theme_constant_override("separation", 8); ecran.add_child(h)
	var r := _bouton(h, "‹", func(): m.ouvrir("telephone"), true, Color(1, 1, 1, 0.10)); r.add_theme_font_size_override("font_size", 34); r.custom_minimum_size = Vector2(54, 50); var t := _t(h, A[1], 32, Hud.T1, Color.WHITE); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; Aide.bouton(h, "t_" + app, m.refaire, 24.0)
	if app in ["activites", "conseils", "banque"] and Conseils.fois("app_" + app) == 0: Conseils.compter("app_" + app)
	var sc := ScrollContainer.new(); sc.position = Vector2(20, 122); sc.size = Vector2(W + 8, ecran.size.y - 122 - 34); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; ecran.add_child(sc); var v := VBoxContainer.new(); v.custom_minimum_size.x = W; v.add_theme_constant_override("separation", 12); sc.add_child(v)
	if app in ["immo", "cartel", "acces", "carte", "reglages"]: ouvrir.call_deferred(app); return
	Aide.carte(v, "t_" + app, W - 44, m.refaire, 19)
	if m.mot: _t(_carte(v, Color(Hud.OR, 0.16)), m.mot, 21, Hud.T4, Hud.OR)
	call("_" + app, v); _barre()
func _barre() -> void: var b := Panel.new(); b.add_theme_stylebox_override("panel", st(Color(1, 1, 1, 0.75), 3)); b.position = Vector2(ecran.size.x / 2 - 72, ecran.size.y - 15); b.size = Vector2(144, 5); b.mouse_filter = MOUSE_FILTER_IGNORE; ecran.add_child(b)

## la tournée en cours : où l'on va, ce qu'il reste, et tout arrêter
func _livrer(v: Control) -> void:
	var r := Tournee.R()
	if r:
		var c := _carte(v); _t(c, Tournee.MODES[r.m][0], 26, Hud.T1, Hud.OR); _t(c, "Arrêt %d sur %d  ·  %d doses à bord  ·  %s" % [int(r.i) + 1, r.A.size(), int(Empire.total(r.C)), Campagne.eur(r.gagne)], 20, Hud.T3, Color.WHITE)
		if r.vu: _t(c, "La police t’a vu : plus de prime.", 19, Hud.T4, Color("ff8a7a"))
		for i in r.A.size():
			var a: Dictionary = r.A[i]; var q := _carte(v, Color(Hud.OR, 0.20) if i == int(r.i) else Color(1, 1, 1, 0.05)); _t(q, "%s %d.  %s" % ["✓" if a.ok else ("→" if i == int(r.i) else "  "), i + 1, a.n], 22, Hud.T2, Color(1, 1, 1, 0.45) if a.ok else Color.WHITE)
			if not a.ok: _t(q, ", ".join(a.L.keys().map(func(d): return "%d %s" % [int(a.L[d]), Empire.DROGUES[d].n.to_lower()])), 18, Hud.T4, Color(1, 1, 1, 0.7))
		_bouton(v, "Tout arrêter, rapporter le reste", func(): Tournee.annuler(); m.ouvrir("telephone", "livrer")); return
	var S := Tournee.sources(); var c := _carte(v); _t(c, "Aucune livraison en cours", 25, Hud.T1, Color.WHITE); _t(c, "On charge depuis un stock : au QG, à l’usine, au hangar ou au siège. Plus tu charges, plus il y a d’arrêts, et le GPS te les donne un par un.", 20, Hud.T3, Color(1, 1, 1, 0.8))
	for w in S: var q := _carte(v); _t(q, Tournee.nom(w), 23, Hud.T2, Hud.OR); _t(q, "%d doses en réserve" % int(Empire.total(Tournee.stock(w))), 19, Hud.T4, Color.WHITE)
	var l: Dictionary = Empire.V().livre; if int(l.n) > 0: var z := _carte(v); _t(z, "%d tournée%s, %d doses, %s" % [int(l.n), "s" if int(l.n) > 1 else "", int(l.doses), Campagne.gros(l.gagne)], 20, Hud.T3, Color.WHITE); _t(z, "Chauffeurs : " + Tournee.CHAUFFEURS[Tournee.auto()][2].to_lower() if Tournee.auto() else "Personne ne livre à ta place pour l’instant.", 19, Hud.T4, Color(1, 1, 1, 0.75))
## le guide : les quatre façons de gagner de l'argent, étape par étape
func _conseils(v: Node) -> void:
	var moi := Conseils.voie(); var on := Conseils.actif(); _t(v, "Quatre façons de gagner de l’argent. Suis-en une, change quand tu veux : rien n’est jamais fermé.", 19, Hud.T3, Color(1, 1, 1, 0.75))
	_bouton(v, "Guide à l’écran : %s" % ("activé" if on else "coupé"), func(): Reglages.v.guide = not on; Reglages.garder(); m.refaire(), true, Color(1, 1, 1, 0.12))
	_bouton(v, "Revoir toutes les explications", func(): Aide.tout_revoir(); jv.sons.jouer("ok"); m.refaire(), true, Color(1, 1, 1, 0.12))
	var pas := Conseils.maintenant(); var pp := _carte(v, Color(Hud.OR, 0.12)); _t(pp, "Tes premiers pas", 27, Hud.T2, Hud.OR)
	for e in Conseils.DEBUT + Conseils.SUITE:
		var fa := Conseils.faite(e); var ici: bool = e == pas; _t(pp, ("✓  " if fa else ("▶  " if ici else "·   ")) + Conseils.E[e][0], 20, Hud.T2 if ici else Hud.T3, Color(1, 1, 1, 0.45) if fa else (Color.WHITE if ici else Color(1, 1, 1, 0.75))); if ici: _t(pp, Conseils.E[e][1], 18, Hud.T3, Color(1, 1, 1, 0.8))
	for k in ([moi] if moi else []) + Conseils.D.keys().filter(func(q): return q != moi):
		var D: Dictionary = Conseils.D[k]; var n := Conseils.numero(k); var co := Color(D.coul); var b := _carte(v, Color(co, 0.20) if k == moi else Color(1, 1, 1, 0.07)); _t(b, D.n, 27, Hud.T2, co.lightened(0.3)); _t(b, D.d, 18, Hud.T3, Color(1, 1, 1, 0.75)); _t(b, D.gain + "  ·  " + D.risque.to_lower(), 17, Hud.T3, Hud.OR)
		if k == moi:
			for i in D.E.size(): var q: Array = Conseils.E[D.E[i]]; var fa := Conseils.faite(D.E[i]); _t(b, ("✓  " if fa else ("▶  " if i == n else "·   ")) + q[0], 20, Hud.T2 if i == n else Hud.T3, Color(1, 1, 1, 0.45) if fa else (Color.WHITE if i == n else Color(1, 1, 1, 0.75))); if i == n: _t(b, q[1], 18, Hud.T3, Color(1, 1, 1, 0.8)); if q[2]: _bouton(b, "M’y emmener", func(): jv.fermer(); jv.y_aller())
			if n >= D.E.size(): _t(b, "Tu as tout fait. Choisis-en une autre.", 19, Hud.T4, Hud.OR)
		else: _t(b, "Étape %d sur %d : %s" % [n + 1, D.E.size(), Conseils.E[D.E[n]][0].to_lower()] if n < D.E.size() else "Terminé", 18, Hud.T3, Color(1, 1, 1, 0.7)); _bouton(b, "Suivre celle-ci", func(): Conseils.choisir(k); jv.sons.jouer("ok"); m.refaire())
## toutes les activités du jeu, en version simple : celle en cours, puis les rayons, puis la fiche. Marche dès le studio, sans le QG
static var _ray := ""; static var _act := ""; static var _sur := false
func _activites(v: Node) -> void:
	if _act: _une(v, _act); return
	if Operation.en_cours(): var F := Operation.fiche(); var b := _carte(v, Color(Hud.OR, 0.20)); _t(b, "En cours", 18, Hud.T4, Hud.OR); _t(b, F.n, 28, Hud.T1, Color.WHITE); _t(b, "Étape %d sur %d : %s" % [mini(Operation.rang() + 1, Operation.etapes().size()), Operation.etapes().size(), Operation.ligne()], 20, Hud.T3, Color.WHITE); _jauge(b, Operation.avance()); _bouton(b, "Voir l’activité", func(): _act = Operation.id(); m.refaire())
	elif _ray == "": var k := Catalogue.conseil(); var F := Catalogue.de(k); var b := _carte(v, Color(Hud.OR, 0.16)); _t(b, "Pixel te conseille", 18, Hud.T4, Hud.OR); _t(b, F.n, 26, Hud.T1, Color.WHITE); _t(b, F.gain, 19, Hud.T2, Hud.OR); _bouton(b, "Voir", func(): _act = k; m.refaire())
	if _ray == "":
		_t(v, "Choisis une activité : le téléphone te guide, étape par étape.", 19, Hud.T3, Color(1, 1, 1, 0.75))
		for r in Catalogue.RAYONS:
			if Catalogue.RAYONS[r].size() > 4: continue
			var L := Catalogue.liste(r); var n := L.filter(func(k): return Catalogue.ferme(k).is_empty()).size(); _bouton(v, "%s   (%d)" % [Catalogue.RAYONS[r][0], n], func(): _ray = r; m.refaire(), true, Color(Catalogue.RAYONS[r][2]).darkened(0.5))
		return
	_bouton(v, "‹  Tous les rayons", func(): _ray = ""; m.refaire(), true, Color(1, 1, 1, 0.12)); _t(v, Catalogue.RAYONS[_ray][0], 30, Hud.T1, Color(Catalogue.RAYONS[_ray][2]).lightened(0.25))
	for k in Catalogue.liste(_ray): var F := Catalogue.de(k); var non := Catalogue.ferme(k); var b := _carte(v, Color(1, 1, 1, 0.04 if non else 0.08)); _t(b, F.n, 22, Hud.T2, Color(1, 1, 1, 0.55) if non else Color.WHITE); _t(b, non[0] if non else F.gain, 18, Hud.T3, Color("ff9a86") if non else Hud.OR); _bouton(b, "Voir", func(): _act = k; m.refaire(), true, Color(1, 1, 1, 0.13))
func _une(v: Node, k: String) -> void:
	var F := Catalogue.de(k); var on := Operation.id() == k; var non := Operation.empeche(k) if not on else []; _bouton(v, "‹  Retour", func(): _act = ""; _sur = false; m.refaire(), true, Color(1, 1, 1, 0.12)); Images.cadre(v, Images.de(F.im), W, 190); _t(v, F.n, 32, Hud.T1, Color.WHITE); _t(v, F.d, 19, Hud.T3, Color(1, 1, 1, 0.8))
	for q in [["Gains", F.gain], ["Joueurs", F.j], ["À avoir", F.mat], ["Risques", F.risque], ["Récompense", F.recomp]]: _t(v, "%s : %s" % q, 18, Hud.T3, Hud.OR if q[0] == "Gains" else Color(1, 1, 1, 0.7))
	var b := _carte(v, Color(1, 1, 1, 0.07)); var E := Catalogue.etapes(k); for i in E.size():
		if F.cat == "principales" and i > (Operation.rang() if on else 0): continue
		var fa := on and Operation.faite(i); _t(b, ("✓  " if fa else "%d.  " % (i + 1)) + E[i].t, 20, Hud.T2, Color("7fd08a") if fa else Color.WHITE); if not fa: _t(b, E[i].h, 17, Hud.T3, Color(1, 1, 1, 0.65))
	if on:
		_bouton(v, "M’y emmener", func(): jv.fermer(); jv.y_aller()); if Operation.histoire() and not jv.aventure.en_cours(): _bouton(v, "Relancer la mission", func(): jv.fermer(); jv.aventure.lancer(Operation.histoire()))
		if not _sur: _bouton(v, "Abandonner", func(): _sur = true; m.refaire(), true, Color(0.5, 0.16, 0.13))
		else: _t(v, Operation.CONFIRME, 19, Hud.T4, Hud.OR); _bouton(v, "Oui, abandonner", _lacher, true, Color(0.5, 0.16, 0.13)); _bouton(v, "Non, je continue", func(): _sur = false; m.refaire())
	elif non: var z := _carte(v, Color(0.5, 0.16, 0.13, 0.35)); _t(z, non[0], 21, Hud.T2, Color("ffb0a0")); _t(z, non[1], 18, Hud.T3, Color.WHITE)
	else: _bouton(v, "Commencer", func(): _lancer(k), true, Color(Hud.OR).darkened(0.2))
func _lancer(k: String) -> void:
	jv.fermer(); if k.begins_with("h_"): var non: String = jv.aventure.empeche(); if non or not jv.aventure.lancer(k.trim_prefix("h_")): jv.dire(non if non else "Impossible pour l’instant", "bad"); jv.sons.jouer("non")
	elif Operation.commencer(k): jv.sons.jouer("sting")
func _lacher() -> void:
	_sur = false; if Reseau.role == "invite" or Reseau.a_plusieurs(): Operation.demander_arret(); jv.dire("La question est posée à tout le groupe", "aide"); m.refaire(); return
	if jv.aventure.en_cours(): jv.aventure.abandonner()
	else: Operation.abandonner()
	jv.guide.effacer(); m.refaire()
## Nadia : elle présente des femmes qui cherchent une maison ; chacune décide, d'après ta réputation
func _nadia(v: Node) -> void:
	var K := Nuits.L.keys().filter(func(k): return Nuits.a_moi(k)); _bulle(v, "Je connais des femmes qui cherchent une bonne maison. Je te les présente, elles choisissent. Celles qui ont le choix regardent comment tu traites les autres.", true)
	if K.is_empty(): _bulle(v, "Mais il te faut un endroit d’abord : l’étage du casino, ou Le Rubis.", true); return
	for k in K:
		var plein := Nuits.gens(k).size() >= Nuits.places(k); _t(v, "%s · %d sur %d" % [Nuits.L[k].n, Nuits.gens(k).size(), Nuits.places(k)], 24, Hud.T2, Hud.OR); _t(v, "Ta réputation : %d sur 100%s" % [Nuits.reputation(k), ". Plus de place" if plein else ""], 19, Hud.T3, Color(1, 1, 1, 0.75))
		if k == "rubis": _vols(v)
		for q in Nuits.presentees(k):
			var non: bool = q.id in Nuits.N(k).refus; var c := _carte(v); _t(c, "%s, %d ans  %s" % [q.n, q.age, "★".repeat(q.tal)], 23, Hud.T2, Color.WHITE); _t(c, "%s. Demande une réputation de %d." % [q.mot, Nuits.exige(q)], 18, Hud.T3, Color(1, 1, 1, 0.75))
			_bouton(c, "A dit non" if non else "Proposer · " + Campagne.eur(Nuits.commission(q)), func(): m.mot = Nuits.proposer(k, q); m.refaire(), not non and not plein)

## les arrivées attendues, et les têtes d'affiche à inviter pour un soir
func _vols(v: Node) -> void:
	for w in Vols.L():
		var c := _carte(v, Color(Hud.OR, 0.16)); _t(c, "%s · vol %s, de %s" % [w.q.n, w.vol, w.de], 22, Hud.T2, Color.WHITE); _t(c, "En route avec quelqu’un du gang" if w.etat == "route" else ("Attend dans le hall du Terminal 2" if Vols.pose(w) else "Se pose à %s, Terminal 2" % Vols.heure_txt(w.h)), 18, Hud.T3, Color(1, 1, 1, 0.75))
		if w.etat != "route": _bouton(c, "Aller à l’aéroport", func(): m.jv.guide.aller(m.jv.gare.depose(), "Terminal 2"); m.jv.fermer())
	var s := Vols.vedette(); if s: _t(v, "À l’affiche ce soir : %s" % s.n, 21, Hud.T2, Hud.OR); return
	if Vols.L().any(Vols.star): return
	_t(v, "Inviter une tête d’affiche, pour un soir", 21, Hud.T2, Hud.OR)
	for i in Vols.STARS.size(): var S: Array = Vols.STARS[i]; _bouton(v, "%s, %s · %s" % [S[0], S[1], Campagne.eur(S[2])], func(): m.mot = "« Son avion se pose à %s. Va chercher %s à l’aéroport. »" % [Vols.heure_txt(Vols.L()[-1].h), S[0]] if Vols.inviter(i) else "« Pas assez d’argent pour ce cachet. »"; m.refaire(), true)

func _messages(_v = null) -> Array:
	var D := Empire.briefing(); var L: Array = D.ce_soir + D.chaud + D.manque; if _v == null: return L
	var v: Node = _v; _t(v, "Pixel", 24, Hud.T2, Hud.OR); if L.is_empty(): _bulle(v, "Rien de neuf. Profites-en pour repérer un coup.", true)
	for x in L.slice(0, 7): _bulle(v, x, true)
	var J = Sauvegarde.journal(8); if J: _vide(v, 6); _t(v, "Journal", 24, Hud.T2, Hud.OR)
	for q in J if J else []: _bulle(v, "%s\n%s" % [q[0], q[1]], false)
	return L
func _bulle(v: Node, x: String, lui: bool) -> void: var c := _carte(v, Color("1f3a55") if lui else Color("232a36"), 20); _t(c, x, 20, Hud.T3, Color(1, 1, 1, 0.94))
func _butin(v: Node) -> void:
	_t(v, "Un coup de fil, un coursier passe, tu es payé en billets.", 20, Hud.T3, Color(1, 1, 1, 0.7)); _paire(v, "Place pour l’argent", Campagne.eur(Campagne.place()))
	var W := Montres.dehors(); var nw := 0
	for z in W: nw += int(W[z])
	if nw or Montres.nb(): _bouton(v, "Tes montres : %d à ranger, %d en collection" % [nw, Montres.nb()] if nw else "Ta collection de montres : %d" % Montres.nb(), func(): m.ouvrir("collection"), true, Color(0.55, 0.42, 0.08))
	for q in [["anselme", "Monsieur Anselme", "Bijoutier"], ["odette", "Odette", "Brocanteuse"]]:
		var b := _carte(v); _paire(b, q[1], q[2], Color(1, 1, 1, 0.6), Hud.OR); var F: Array = Campagne.ACHETEURS[q[0]]; var tot := 0.0; var n := 0
		for f in F: n += Campagne.combien(f); tot += Campagne.valeur(f)
		if not Campagne.vendable(F[0]): _t(b, "« Je ne reprends rien à des inconnus. »", 20, Hud.T4, Hud.ROUGE.lightened(0.35)); _t(b, Progression.manque("receleur"), 19, Hud.T3, Color(1, 1, 1, 0.6)); continue
		if n == 0: _t(b, "Rien à lui proposer", 20, Hud.T3, Color(1, 1, 1, 0.55)); continue
		for f in F: if Campagne.combien(f): var co: float = Campagne.C.cours[f]; _paire(b, "%s × %d" % [Campagne.FAM[f], Campagne.combien(f)], "%s %s" % ["▲" if co >= 1 else "▼", Campagne.eur(Campagne.valeur(f))], Color("9fd8a4") if co >= 1 else Hud.ROUGE.lightened(0.35))
		var pl := Campagne.place(); _or(b, "Tout vendre", tot, func(): m.vendre_tout(q[0]), pl >= 1.0)
		if pl < tot: _t(b, "Plus de place pour les billets : dépense, ou agrandis ton coffre." if pl < 1.0 else "Il te manque de la place : tu ne vendras qu’une partie.", 19, Hud.T3, Hud.ROUGE.lightened(0.35))
func _soc(v: Node) -> void:
	var p := m.pages_soc(); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h); _bouton(h, "Entreprises", func(): PagesSoc.soc = ""; PagesSoc.qui = ""; gens = false; m.refaire(), true, Color("2a5f94") if not gens else Color("2b303c")); _bouton(h, "Personnel", func(): PagesSoc.soc = ""; PagesSoc.qui = ""; gens = true; m.refaire(), true, Color("2a5f94") if gens else Color("2b303c"))
	if gens: p.personnel(v, W)
	else: p.liste(v, W)
static var gens := false
var _pt: PagesTableau; var _pa: PagesAdjoint
func _empire(v: Node) -> void:
	if _pt == null: _pt = PagesTableau.new(jv.sons, func(): m.refaire())
	_pt.tout(v, W)
func _adjoint(v: Node) -> void:
	if _pa == null: _pa = PagesAdjoint.new(jv.sons, func(): m.refaire()); _pa.partir = func(): jv.fermer(); jv.crise.guider()
	_pa.tout(v, W)
var _pc: PagesComptes
func _banque(v: Node) -> void:
	if _pc == null: _pc = PagesComptes.new(jv.sons, func(): m.refaire())
	_pc.montrer(v, W); if PagesComptes.page: return
	var V: Dictionary = jv.V; var b: Node
	b = _carte(v); _paire(b, "Le fisc", "tranquille" if V.fisc < 30 else ("curieux" if V.fisc < 65 else "sur ton dos"), Color("9fd8a4") if V.fisc < 30 else Hud.ROUGE.lightened(0.3)); _jauge(b, V.fisc / 100.0, Hud.ROUGE)
	if not Empire.abri(): b = _carte(v, Color(Hud.OR, 0.14)); _paire(b, "Le QG", Campagne.eur(Empire.PLANQUE), Hud.OR); _jauge(b, Campagne.C.argent / Empire.PLANQUE); _bouton(b, "M’y guider", func(): jv.gps = jv.ville.lieux.planque.porte; jv.fermer())
func _taxi(v: Node) -> void:
	_t(v, "On paie d’avance, on arrive tout de suite." if jv.vie.etoiles == 0 else "Aucun taxi ne s’arrête quand la police te cherche.", 20, Hud.T3, Color(1, 1, 1, 0.7)); var L := []
	for k in Immo.a_moi(): L.append([jv.place_de(k)[0], Immo.BIENS[k].n])
	for k in ["planque", "garage", "bijouterie", "neon", "velvet", "avocat", "concession", "tailleur", "kebab", "sport", "port", "fourriere"]: L.append([jv.place_de(k)[0], CarteVille.nom(k)])
	for k in Empire.POINTS: if jv.V.points[k].equipe or k == "halles": L.append([jv.point(k), Empire.POINTS[k].n])
	for q in L:
		var x := jv.prix_taxi(q[0]); var h := _rang(v); var c := VBoxContainer.new(); c.size_flags_horizontal = SIZE_EXPAND_FILL; c.add_theme_constant_override("separation", -2); h.add_child(c); _t(c, q[1], 21, Hud.T2, Color.WHITE); _t(c, "à %d m" % int(jv.ici().distance_to(q[0])), 17, Hud.T3, Color(1, 1, 1, 0.55))
		_bouton(h, Campagne.eur(x), func(): jv.taxi(q[0], q[1]), jv.vie.etoiles == 0 and Empire.peut(x), Color(0.55, 0.42, 0.08))
func _helico(v: Node) -> void:
	var E := Ciel.E(); var b: Node; _t(v, "Prends-en un, ou achète le tien. À deux, on se pose dans la cour de la prison pendant la promenade et on repart avec son ami.", 20, Hud.T3, Color(1, 1, 1, 0.75))
	if E.mien != null: b = _carte(v, Color(Hud.OR, 0.14)); _t(b, "Le tien", 24, Hud.T2, Hud.OR); _t(b, "À %d m d’ici, en %s." % [int(jv.ici().distance_to(Vector3(E.mien.p[0], E.mien.p[1], E.mien.p[2]))), "bon état" if E.mien.etat > 0.7 else "mauvais état"], 19, Hud.T3, Color.WHITE); _bouton(b, "M’y guider", func(): jv.guide.aller(Vector3(E.mien.p[0], 0, E.mien.p[2]), "Ton hélicoptère"); jv.fermer()); if E.mien.etat < 0.95: _or(b, "Le faire réparer", 40000.0, func(): m._acheter(_reparer_helico), true)
	for k in Ciel.OU:
		if k == "vente" and E.mien != null: continue
		var q: Array = Ciel.OU[k]; var la := Ciel.la(k); b = _carte(v); _t(b, q[0] + ("  ·  à vendre" if k == "vente" else ""), 23, Hud.T2, Color.WHITE if la else Color(1, 1, 1, 0.5)); _t(b, q[1] if la else "Pris. Un autre arrive dans %d j." % maxi(1, int(E.pris[k]) - int(jv.V.jour)), 19, Hud.T3, Color(1, 1, 1, 0.65)); if k == "vente": _paire(b, "Prix", Campagne.eur(Ciel.PRIX), Hud.OR)
		_bouton(b, "M’y guider", func(): jv.guide.aller(jv.ciel.porte_toit() if k == "samu" else Ciel.ou(k)[0], "Hélicoptère, " + q[0]); jv.fermer(), la)
	var f = E.fuite; b = _carte(v, Color("3a1a1c")); _t(b, "Le contrat de l’avocat", 24, Hud.T2, Hud.OR)
	if f == null: _t(b, "Un détenu paie %s à qui le fait sortir par les airs. Pose-toi dans la cour entre 9 h et 11 h 30 ou entre 14 h et 18 h, puis dépose-le sur la piste." % Campagne.eur(Ciel.PAIE), 19, Hud.T3, Color(1, 1, 1, 0.75)); _bouton(b, "Accepter", func(): jv.ciel.prendre(); jv.sons.jouer("ok"); m.refaire())
	else: _t(b, jv.ciel.ligne() + ".", 20, Hud.T3, Color.WHITE); _bouton(b, "M’y guider", func(): jv.guide.aller(Ciel.rdv() if f.etat == "bord" else jv.geole.porte().porte, "La piste" if f.etat == "bord" else "La prison"); jv.fermer())
func _gang(v: Node) -> void:
	var V: Dictionary = jv.V; var b := _carte(v, Color(Blason.coul(), 0.45)); var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 16); b.add_child(hb); hb.add_child(Blason.Ecusson.new(Blason.B().logo, Blason.coul(), 74.0)); _t(hb, Blason.nom(), 30, Hud.T1, Color.WHITE); _bouton(b, "Nom, emblème et couleur", func(): jv.ouvrir("blason")); b = _carte(v); _t(b, Progression.titre(Progression.palier()), 26, Hud.T1, Hud.OR); _t(b, "%d homme%s au travail" % [_hommes(), "s" if _hommes() > 1 else ""], 20, Hud.T3, Color(1, 1, 1, 0.7))
	b = _carte(v); _t(b, "Une voiture du gang", 23, Hud.T2, Color.WHITE); _t(b, "Une Dacia Logan sans histoire, garée au coin de la rue." if Progression.acces("equipe") else Progression.manque("equipe"), 19, Hud.T3, Color(1, 1, 1, 0.65)); _bouton(b, "L’appeler", m._fonction, Progression.acces("equipe") and jv.auto == null and jv.piece == null)
	var q := Ville.quartier(jv.ici().x, jv.ici().z); b = _carte(v); _t(b, "Le commissaire Vasseur", 23, Hud.T2, Color.WHITE); _t(b, Progression.manque("commissaire") if not Progression.acces("commissaire") else ("%s est calme." % q if Empire.chaleur(q) < 10 else "%s : la police y tourne à %d sur 100. Une enveloppe par jour, et il regarde ailleurs." % [q, int(Empire.chaleur(q))]), 19, Hud.T3, Color(1, 1, 1, 0.65))
	if Progression.acces("commissaire") and Empire.chaleur(q) >= 10: _or(b, "Déjà vu aujourd’hui" if V.arrose == V.jour else "Donner l’enveloppe", Empire.prix_silence(q), func(): m._acheter(Empire.acheter_silence.bind(q)), V.arrose != V.jour)
	if V.fourn.ouvert:
		b = _carte(v); _t(b, "Le contact du club", 23, Hud.T2, Color.WHITE); _t(b, JeuVille._chez("Cocaïne très pure, livrée au QG. Encore %d g aujourd’hui." % int(Empire.fourn_reste())), 19, Hud.T3, Color(1, 1, 1, 0.65)); for g in [25.0, 50.0, 150.0]: _or(b, "%d g" % int(g), g * Empire.FOURN[1], func(): m._acheter(func(): return Empire.acheter_fourn(g)), Empire.fourn_reste() >= g)
	if V.vip: b = _carte(v, Color(Hud.OR, 0.14)); _t(b, "Contrat : %s" % V.vip.qui, 23, Hud.T2, Hud.OR); _t(b, "%d %s de %s, %s au moins, avant 5 h. Il paie %s." % [int(V.vip.g), Empire.DROGUES[V.vip.d].u, Empire.DROGUES[V.vip.d].n.to_lower(), Empire.qualite(V.vip.pur), Campagne.eur(V.vip.prix)], 20, Hud.T3, Color.WHITE); var p = jv.point(V.vip.ou); _bouton(b, "Livrer maintenant" if p.distance_to(jv.ici()) < 30 else "Me guider jusqu’à lui", m._vip.bind(p))
## ton rôle, ta mission du jour, et le gros coup du gang
func _roles(v: Node) -> void:
	var n := Roles.combien(); _t(v, "Seul, tu fais tout, un peu moins bien. Avec des amis, chacun son rôle." if not Reseau.a_plusieurs() else ("Choisis %s." % ("ton rôle" if n == 1 else "tes deux rôles")), 19, Hud.T3, Color(1, 1, 1, 0.75))
	for r in Roles.R:
		var D: Dictionary = Roles.R[r]; var moi: bool = r in Roles.de(); var b := _carte(v, Color(Color(D.coul), 0.20) if moi else Color(1, 1, 1, 0.07)); _t(b, D.n + ("  ·  toi" if moi else ""), 25, Hud.T2, Color(D.coul).lightened(0.25)); _t(b, D.d, 18, Hud.T3, Color(1, 1, 1, 0.72))
		var Q: Array = Roles.qui(r).filter(func(x): return x != Reglages.pseudo()); if Q: _t(b, "Déjà pris par %s" % ", ".join(Q), 18, Hud.T4, Hud.OR)
		if moi: var q := Roles.mission(r); _t(b, ("Fait aujourd’hui : " if q.fait >= q.but else "Aujourd’hui : ") + q.t, 20, Hud.T2, Color.WHITE); _t(b, "%d sur %d, payé %s" % [q.fait, q.but, Campagne.eur(q.prix)], 18, Hud.T3, Hud.OR)
		if Reseau.a_plusieurs(): _bouton(b, "Laisser ce rôle" if moi else "Prendre ce rôle", func(): Roles.choisir(r); m.refaire())
	var c := Roles.coup(); var b := _carte(v, Color(Hud.OR, 0.16)); _t(b, "Le gros coup", 25, Hud.T2, Hud.OR)
	if c:
		_t(b, "%s. Il reste %d h." % [c.n, ceili(float(c.fin) - Empire.temps())], 20, Hud.T3, Color.WHITE)
		for r in Roles.R: _t(b, ("✓ " if c[r] else "○ ") + (Roles.R[r].part if r != "chimiste" else "Apporter %d %s de %s" % [int(c.q), Empire.DROGUES[c.d].u, Empire.DROGUES[c.d].n.to_lower()]) + (" (%s)" % c[r] if c[r] else ""), 19, Hud.T3, Color("7fd08a") if c[r] else Color(1, 1, 1, 0.8))
		_bouton(b, "Aller sur place", func(): jv.guide.aller(jv.place_de(c.ou)[0], c.n); jv.fermer())
	else:
		var C := Roles.proposer(); _t(b, C[0], 22, Hud.T2, Color.WHITE); _t(b, C[1], 19, Hud.T3, Color(1, 1, 1, 0.75)); _t(b, "Trois parts à faire dans le même temps : une voiture volée, %d %s de %s, et les gardes à dégager. Gain : %s." % [int(C[5]), Empire.DROGUES[C[4]].u, Empire.DROGUES[C[4]].n.to_lower(), Campagne.eur(Roles.prix_coup())], 19, Hud.T3, Color(1, 1, 1, 0.75)); _bouton(b, "Lancer le coup" if Roles.attendre() == 0 else "Pas avant %d jour%s" % [Roles.attendre(), "s" if Roles.attendre() > 1 else ""], func(): Roles.monter(); m.refaire(), Roles.attendre() == 0)
## le chapitre en cours, l'enquête de Keller, et ceux qui se souviennent
## les défis : courses et paris
func _defis(v: Node) -> void:
	var D: Defis = jv.defis; var ami: bool = jv.coop.actif() and not jv.coop.A.is_empty()
	if D.en_cours(): var b := _carte(v, Color(Hud.OR, 0.2)); _t(b, Defis.T[D.D.k].n, 28, Hud.T1, Color.WHITE); _t(b, "En attente des réponses" if D.D.st == "attend" else "En cours", 20, Hud.T3, Hud.OR); _bouton(b, "Abandonner", func(): D.abandonner(); m.refaire(), true, Color(0.5, 0.16, 0.13)); return
	_t(v, "Chacun mise, le premier prend tout. %s" % ("Tes amis reçoivent le défi à l’écran." if ami else "Seul, tu cours contre Vito, La Comète et Sanchez."), 19, Hud.T3, Color(1, 1, 1, 0.75)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h)
	for x in Defis.MISES: _bouton(h, "Sans" if x == 0 else Campagne.eur(x), func(): Defis_mise = x; m.refaire(), true, Color(Hud.OR, 0.45) if x == Defis_mise else Color(1, 1, 1, 0.10))
	for k in Defis.T: if k == "course" or ami: var non: String = D.empeche(k, Defis_mise); var b := _carte(v, Color(1, 1, 1, 0.07)); _t(b, Defis.T[k].n, 26, Hud.T2, Color.WHITE); _t(b, Defis.T[k].d, 19, Hud.T3, Color(1, 1, 1, 0.75)); _bouton(b, "Lancer" if non == "" else non, func(): jv.fermer(); D.proposer(k, Defis_mise), non == "")
	var L := Defis.classement(); if L: var b := _carte(v, Color(Hud.OR, 0.14)); _t(b, "Palmarès", 24, Hud.T2, Hud.OR); for i in mini(6, L.size()): _t(b, "%d.  %s   %d victoire%s" % [i + 1, L[i][0], L[i][1], "s" if L[i][1] > 1 else ""], 20, Hud.T3, Color.WHITE)
static var Defis_mise := 500
func _histoire(v: Node) -> void:
	var A: Aventure = jv.aventure; var bm := _carte(v, Color(Hud.OR, 0.20)); var ac := mini(Missions.acte(), Missions.ACTES.size()); _t(bm, "L’héritage", 32, Hud.T1, Color.WHITE); _t(bm, "Acte %d, %s  ·  %d missions sur %d" % [ac, Missions.ACTES[ac][0], Missions.nb(), Missions.L().size()], 19, Hud.T4, Hud.OR); m._jauge(bm, float(Missions.nb()) / Missions.L().size(), Hud.OR); _t(bm, Missions.ACTES[ac][1], 19, Hud.T3, Color(1, 1, 1, 0.75))
	if A.en_cours(): _t(bm, "En cours : %s" % A.M.n, 22, Hud.T2, Color.WHITE); _t(bm, A.objectif()[1] if A.objectif() else A.M.d, 19, Hud.T3, Color(1, 1, 1, 0.8)); _bouton(bm, "Abandonner la mission", func(): A.abandonner(); m.refaire(), true, Color(0.5, 0.16, 0.13))
	else:
		var s := Missions.suivante(); var non := A.empeche(); var mq := Missions.manque(s) if s else ""
		if s: _t(bm, s.n, 25, Hud.T2, Color.WHITE); _t(bm, s.d, 19, Hud.T3, Color(1, 1, 1, 0.8))
		if mq: _t(bm, "D’abord : %s. %s" % [Conseils.E[mq][0].to_lower(), Conseils.E[mq][1]], 19, Hud.T3, Hud.OR)
		elif s: _bouton(bm, "Aller au rendez-vous" if non == "" else non, func(): jv.fermer(); jv.y_aller(), non == "")
		else: _t(bm, "L’acte 2 arrive dans une prochaine version.", 19, Hud.T3, Color(1, 1, 1, 0.8))
		for q in Missions.L(): if Missions.faite(q.id): _bouton(bm, "✓  %s  ·  revoir" % q.n, func(): jv.fermer(); A.lancer(q.id), non == "", Color(1, 1, 1, 0.09))
	if Missions.en_acte(): _dossier(v); return
	var H := Histoire.H(); var c := Histoire.chapitre(); var b := _carte(v, Color(Hud.OR, 0.16)); _t(b, "Chapitre %d" % (int(H.ch) + 1) if not H.fini else "Terminé", 19, Hud.T4, Hud.OR); _t(b, c.n, 32, Hud.T1, Color.WHITE); _t(b, c.d, 19, Hud.T3, Color(1, 1, 1, 0.75))
	if not H.fini:
		for q in Histoire.buts():
			var fait_: bool = q[1] >= q[2]; var ou := ""
			if not fait_ and q[2] > 1: ou = "  (%s sur %s)" % ([Campagne.eur(q[1]), Campagne.eur(q[2])] if q[2] > 1000 else [int(q[1]), int(q[2])])
			_t(b, ("✓ " if fait_ else "○ ") + q[0] + ou, 19, Hud.T3, Color("7fd08a") if fait_ else Color.WHITE)
	if Histoire.attend(): b = _carte(v, Color(0.95, 0.75, 0.3, 0.22)); _t(b, "%s t’attend" % Histoire.GENS[Histoire.SCENES[Histoire.attend().id][0]][0], 22, Hud.T2, Hud.OR); _bouton(b, "Y aller", func(): jv.guide.aller(jv.recit.lieu(), "Rendez-vous"); jv.fermer())
	_dossier(v)
func _dossier(v: Node) -> void:
	var b: Node; var e: Dictionary = jv.V.enquete; b = _carte(v, Color(0.25, 0.45, 0.8, 0.20)); _t(b, "Le dossier de Keller", 24, Hud.T2, Color("9cc8ff")); m._jauge(b, e.x / 100.0, Hud.ROUGE if e.x >= 70 else Color("5a9cf0")); _t(b, "%s (%d sur 100)" % [Histoire.stade(), int(e.x)], 19, Hud.T3, Color.WHITE)
	for q in e.notes.slice(0, 4): _t(b, "Jour %d : %s" % [int(q[0]), q[1]], 17, Hud.T4, Color(1, 1, 1, 0.65))
	_t(b, "Il baisse un peu chaque matin. Tous les trois jours, sa voiture est garée en ville : on peut la fouiller.", 17, Hud.T3, Color(1, 1, 1, 0.55)); var fait: bool = int(jv.V.temoin_j) == int(jv.V.jour); _or(b, "Un faux témoin" if not fait else "Déjà fait aujourd’hui", Histoire.temoin(), func(): m._acheter(Histoire.faux_temoin), not fait and e.x > 1)
	if jv.V.memoire: _t(v, "Ils se souviennent", 24, Hud.T1, Hud.OR)
	for k in jv.V.memoire: var s := Histoire.souvenir(k); b = _carte(v); _t(b, "%s  ·  %s" % [Histoire.GENS[k][0], Histoire.avis(k).to_lower()], 21, Hud.T2, Color("7fd08a") if s.x > 12 else (Color("f0705a") if s.x < -12 else Color.WHITE)); _t(b, "« %s »" % s.souv[0][1], 18, Hud.T4, Color(1, 1, 1, 0.75))
func H_fin() -> String:
	var k: String = Histoire.H().get("fin", "")
	for f in Cinema.J().fins: if f[0] == k: return f[4]
	return ""
## les neuf quartiers : à qui, ce qu'ils donnent, et les prendre
func _quartiers(v: Node) -> void:
	_t(v, "%d quartier%s sur %d à toi" % [Territoire.nb(), "s" if Territoire.nb() > 1 else "", Territoire.Q.size()], 24, Hud.T1, Hud.OR); var L := Territoire.Q.keys(); L.sort_custom(func(a, b): return Territoire.influence(a) > Territoire.influence(b))
	for q in L:
		var D: Dictionary = Territoire.Q[q]; var moi := Territoire.a_moi(q); var g := Territoire.bande(q); var b := _carte(v, Color(Hud.OR, 0.17) if moi else Color(1, 1, 1, 0.07)); _t(b, q, 24, Hud.T2, Hud.OR if moi else Color.WHITE); var pr := Territoire.presence(q)
		_t(b, "À toi" if moi else ("Tenu par %s" % Bandes.GANGS[g].n if g and Bandes.tient(D.k) else "À personne"), 18, Hud.T3, Color(Bandes.GANGS[g].coul).lightened(0.3) if g and not moi and Bandes.tient(D.k) else Color(1, 1, 1, 0.7)); m._jauge(b, Territoire.influence(q) / 100.0, Hud.OR if moi else Color("5fb0f0"))
		_t(b, "%s : %s" % [D.n, D.d], 18, Hud.T3, Color(1, 1, 1, 0.78)); _t(b, "Ce qui compte ici : %s" % (", ".join(pr[1]) if pr[1] else "rien encore. Un vendeur, un commerce, un logement, un gérant qui paie"), 17, Hud.T3, Color(1, 1, 1, 0.55)); if moi: continue
		var x := Territoire.manque(q)
		if g: _bouton(b, "Prendre le quartier" if x == "" else x, func(): if Territoire.prendre(q): jv.guide.aller(jv.point(D.k), q); jv.fermer(), x == "")
		elif x: _bouton(b, x, func(): pass, false)
		else: _or(b, "Payer les anciens", Territoire.prix(q), func(): m._acheter(Territoire.prendre.bind(q)))
func _voix(v: Node) -> void:
	var b := _carte(v); _t(b, "Se parler", 23, Hud.T2, Color.WHITE); _t(b, "En ville, on t’entend de près, puis par la radio quand vous êtes loin.", 18, Hud.T3, Color(1, 1, 1, 0.65)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); b.add_child(h)
	for q in [["touche", "Tenir N"], ["ouverte", "Micro ouvert"], ["coupee", "Coupé"]]: _bouton(h, q[1], func(): Reglages.v.voix = q[0]; Reglages.garder(); m.refaire(), true, Color(0.55, 0.42, 0.08) if Reglages.v.voix == q[0] else Color(0.16, 0.36, 0.60))
func _hommes() -> int: return Empire.POINTS.keys().reduce(func(n, k): return n + int(jv.V.points[k].equipe), 0)
func _fourgon(v: Node) -> void: _t(v, "Le fourgon blindé Valgarde", 24, Hud.T2, Hud.OR); for x in jv.fourgon.resume(): _bulle(v, x, false)
func _amis(v: Node) -> void:
	if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES:
		var c: Array = Reseau.invitation(); var b := _carte(v, Color(Hud.OR, 0.14)); _t(b, c[1], 20, Hud.T3, Color(1, 1, 1, 0.75)); _t(b, c[0], 40, Hud.T1, Hud.OR)
		if Reseau.loin.etat != "ouvert": _t(b, Reseau.loin.mot if Reseau.loin.mot else "Un ami est chez lui ? Il lui faut un code Internet.", 19, Hud.T3, Color(1, 1, 1, 0.7)); _bouton(b, "Inviter à distance", Reseau.ouvrir_loin, Reseau.loin.etat != "cherche")
	_voix(v)
	for a in Reseau.amis.values():
		var la: Dictionary = jv.coop.A.get(a.i, {}); var ou := "au QG" if la.is_empty() else ("dans un bâtiment" if la.dans != -1 else "%s, à %d m" % [Ville.quartier(la.p.x, la.p.z), int(la.p.distance_to(jv.ici()))]); var b := _carte(v); _t(b, a.n, 25, Hud.T2, Reseau.COUL[a.i]); _t(b, ou, 19, Hud.T3, Color(1, 1, 1, 0.7)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); b.add_child(h)
		if la and la.dans == 900010:
			_t(b, "En prison. On peut faire sauter le mur de la cour pendant la promenade (9 h à 11 h 30, 14 h à 18 h) : il aura %d secondes pour passer." % int(Complice.TROU), 19, Hud.T3, Color("ffb8a8")); if jv.complice.charge: _bouton(b, "Aller au mur de la prison", func(): jv.guide.aller(jv.geole.lieu_lancer(1.0), "Le mur de la prison"); jv.fermer())
			else: _or(b, "Acheter la charge", Complice.CHARGE, func(): m._acheter(jv.complice.acheter), jv.detenu == null)
		_bouton(h, "Le rejoindre", func(): jv.gps = la.p; jv.coop.suivi = a.i; jv.fermer(), not la.is_empty() and la.dans == -1)
		_bouton(h, "Virement, cadeau", func(): PagesComptes.vers = int(a.i); PagesComptes.page = "virer"; jv.ouvrir("telephone", "banque"))
		for x in [100.0, 1000.0]: _bouton(h, "+ %d €" % int(x), func(): if Reseau.gang.donner(a.i, x): jv.sons.jouer("billets"); m.mot = "%s a reçu %s." % [a.n, Campagne.eur(x)]; m.refaire(), Campagne.C.argent >= x)

# ───── petites pièces
func _t(p: Node, x: String, z: int, f: Font, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label: var l := Label.new(); l.text = x; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); l.horizontal_alignment = al; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = SIZE_EXPAND_FILL; p.add_child(l); return l
func _vide(p: Node, h: float) -> void: var c := Control.new(); c.custom_minimum_size.y = h; p.add_child(c)
func _carte(p: Node, c := Color("1b212c"), r := 22) -> VBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", st(c, r, 18, 13)); p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); a.add_child(v); return v
func _rang(p: Node) -> HBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", st(Color("1b212c"), 18, 16, 8)); p.add_child(a); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); a.add_child(h); return h
func _paire(p: Node, a: String, z: String, c := Color.WHITE, c0 := Color.WHITE) -> void: var h := HBoxContainer.new(); p.add_child(h); _t(h, a, 21, Hud.T2, c0); var l := _t(h, z, 20, Hud.T3, c, HORIZONTAL_ALIGNMENT_RIGHT); l.autowrap_mode = TextServer.AUTOWRAP_OFF; l.size_flags_horizontal = SIZE_SHRINK_END
func _jauge(p: Node, x: float, c := Hud.OR) -> void: var b := ProgressBar.new(); b.show_percentage = false; b.max_value = 1.0; b.value = clampf(x, 0, 1); b.custom_minimum_size.y = 9; b.add_theme_stylebox_override("background", st(Color(1, 1, 1, 0.12), 5)); b.add_theme_stylebox_override("fill", st(c, 5)); p.add_child(b)
func _bouton(p: Node, x: String, f: Callable, ok := true, c := Color("2a5f94")) -> Button:
	var b := Button.new(); b.text = x; b.disabled = not ok; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", 21); b.size_flags_vertical = SIZE_SHRINK_CENTER; p.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); f.call())
	for q in [["normal", c], ["hover", c.lightened(0.22)], ["pressed", c.darkened(0.2)], ["disabled", Color(1, 1, 1, 0.05)]]: b.add_theme_stylebox_override(q[0], st(q[1], 16, 16, 8))
	return b
func _or(p: Node, x: String, prix: float, f: Callable, ok := true) -> void: var gagne := x == "Tout vendre"; var b := _bouton(p, "%s   %s" % [x, Campagne.gros(prix)], f, ok and (gagne or Empire.peut(prix)), Color(Hud.OR).darkened(0.12)); if not b.disabled: for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Color("10131f"))

## le fond d'écran (la ville la nuit ou au matin), et par-dessus la ligne du haut : heure, réseau, batterie
class _Fond extends Control:
	var mode := 0; var nuit := false; var heure := ""; var amis := false
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var w := size.x; var h := size.y
		if mode == 0:
			var A: Array = [Color("0b1030"), Color("3a2a5c"), Color("b0566a")] if nuit else [Color("1c3a66"), Color("5a6fa0"), Color("e8a070")]
			for k in 2: draw_polygon(PackedVector2Array([Vector2(0, h * 0.42 * k), Vector2(w, h * 0.42 * k), Vector2(w, h * (0.42 + 0.58 * k)), Vector2(0, h * (0.42 + 0.58 * k))]), PackedColorArray([A[k], A[k], A[k + 1], A[k + 1]]))
			draw_circle(Vector2(w * 0.76, h * 0.60), 62, Color(1, 0.90, 0.74, 0.9), true, -1, true)
			for c in 3:
				var x := -10.0; var n := c * 31; var co: Color = (A[1] as Color).lerp(Color("080a16"), 0.35 + 0.30 * c)
				while x < w:
					n += 1; var l := 34.0 + hash(n) % 34; var t := h * (0.70 + 0.09 * c) - hash(n * 7) % 90; draw_rect(Rect2(x, t, l - 3, h - t), co)
					for i in 3: for j in 9: if hash(n * 99 + i * 13 + j) % 5 < 2: draw_rect(Rect2(x + 6 + i * (l - 14) / 3.0, t + 10 + j * 17, 5, 8), Color(1, 0.84, 0.5, 0.55 if nuit else 0.28))
					x += l
			return
		draw_string(Hud.T2, Vector2(30, 36), heure, 0, -1, 20, Color.WHITE); var b := StyleBoxFlat.new(); b.bg_color = Color.BLACK; b.set_corner_radius_all(15); b.corner_detail = 10; draw_style_box(b, Rect2(w / 2 - 58, 13, 116, 30))
		for i in 4: draw_rect(Rect2(w - 112 + i * 7, 34 - 5 - i * 4, 5, 5 + i * 4), Color.WHITE)
		draw_string(Hud.T2, Vector2(w - 80, 35), "5G", 0, -1, 16, Color("7fe0a0") if amis else Color.WHITE); draw_rect(Rect2(w - 54, 20, 26, 14), Color.WHITE, false, 2.0); draw_rect(Rect2(w - 51, 23, 16, 8), Color.WHITE); draw_rect(Rect2(w - 27, 24, 3, 6), Color.WHITE)
## les dessins des applications
class _Dessin extends Control:
	var n := ""
	func _draw() -> void:
		var B := Color.WHITE; var c := size / 2
		match n:
			"bulle": _rond(Rect2(17, 20, 50, 36), 17, B); draw_colored_polygon(PackedVector2Array([Vector2(28, 52), Vector2(44, 54), Vector2(26, 67)]), B); for i in 3: draw_circle(Vector2(31 + i * 11, 38), 3.2, Color("1f9a45"), true, -1, true)
			"feu": _rond(Rect2(24, 16, 36, 50), 5, B); for i in 4: draw_rect(Rect2(31, 26 + i * 9, 22 if i < 3 else 13, 4), Color("7a1f1c"))
			"plan": draw_colored_polygon(PackedVector2Array([Vector2(18, 24), Vector2(34, 18), Vector2(34, 60), Vector2(18, 66)]), B); draw_colored_polygon(PackedVector2Array([Vector2(35, 18), Vector2(50, 24), Vector2(50, 66), Vector2(35, 60)]), Color(1, 1, 1, 0.72)); draw_colored_polygon(PackedVector2Array([Vector2(51, 24), Vector2(66, 18), Vector2(66, 60), Vector2(51, 66)]), B); draw_circle(Vector2(50, 36), 9, Color("ff4b3a"), true, -1, true); draw_circle(Vector2(50, 36), 3.4, B, true, -1, true)
			"auto": _rond(Rect2(15, 38, 54, 18), 6, B); draw_colored_polygon(PackedVector2Array([Vector2(24, 39), Vector2(31, 25), Vector2(53, 25), Vector2(60, 39)]), B); draw_colored_polygon(PackedVector2Array([Vector2(30, 37), Vector2(34, 29), Vector2(50, 29), Vector2(54, 37)]), Color("b07c10")); _rond(Rect2(35, 17, 14, 8), 2, B); for x in [28.0, 56.0]: draw_circle(Vector2(x, 57), 7, Color("2a2410"), true, -1, true); draw_circle(Vector2(x, 57), 3, B, true, -1, true)
			"maison": draw_colored_polygon(PackedVector2Array([Vector2(14, 42), Vector2(42, 17), Vector2(70, 42)]), B); draw_rect(Rect2(22, 41, 40, 25), B); draw_rect(Rect2(37, 49, 11, 17), Color("a82f3a"))
			"groupe": for q in [[25.0, 34.0, 8.0, 0.7], [59.0, 34.0, 8.0, 0.7], [42.0, 30.0, 10.5, 1.0]]: draw_circle(Vector2(q[0], q[1]), q[2], Color(1, 1, 1, q[3]), true, -1, true); _rond(Rect2(q[0] - q[2] * 1.5, q[1] + q[2] * 1.15, q[2] * 3.0, 18 + q[2] * 0.6), 9, Color(1, 1, 1, q[3]))
			"roue":
				for i in 8: draw_set_transform(c, i * PI / 4); draw_rect(Rect2(-5, -28, 10, 14), B)
				draw_set_transform(Vector2.ZERO); draw_circle(c, 20, B, true, -1, true); draw_circle(c, 8, Color("565b64"), true, -1, true)
			_: draw_texture_rect(HudVille.icone(n), Rect2(17, 17, 50, 50), false, B)
	func _rond(r: Rect2, z: int, k: Color) -> void: draw_style_box(Mobile.st(k, z), r)
func _reparer_helico() -> bool:
	if not Empire.payer(40000.0, false): return false
	Ciel.E().mien.etat = 1.0
	if is_instance_valid(jv.ciel.mien): jv.ciel.mien.etat = 1.0
	return true
