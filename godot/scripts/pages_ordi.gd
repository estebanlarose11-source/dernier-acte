class_name PagesOrdi extends RefCounted
## L'ordinateur portable du QG : à gauche les rayons, au milieu les activités ou les chiffres, à droite la fiche. Le contenu vient de catalogue.gd et des règles ; ici on ne fait que montrer.
const FOND := Color(0.045, 0.052, 0.064)
const CASE := Color(0.085, 0.098, 0.120)
var B: Bureau; var m: Menus
var pc: PagesComptes
var rayon := "bord"; var choix := ""; var sur := false; var aide := false
func _init(b: Bureau) -> void: B = b; m = b.m
func _st(c: Color, r := 8, mx := 0.0, my := 0.0) -> StyleBoxFlat: return Mobile.st(c, r, mx, my)
func aller(r: String, k := "") -> void: rayon = r; choix = k; sur = false; aide = false; B.refaire()
func montrer() -> void:
	m.fermer(); m.ou = "bureau"; if B.arg is String and B.arg: var k: String = B.arg; B.arg = null; if Catalogue.RAYONS.has(k): rayon = k; choix = ""
	var f := ColorRect.new(); f.color = Color(0, 0, 0, 0.62); m.racine.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# l'écran de l'ordinateur, avec sa barre du haut
	var e := PanelContainer.new(); var s := _st(FOND, 14); s.border_color = Color(0.16, 0.175, 0.20); s.set_border_width_all(3); e.add_theme_stylebox_override("panel", s); m.racine.add_child(e); e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); e.offset_left = 46; e.offset_right = -46; e.offset_top = 34; e.offset_bottom = -34
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); e.add_child(v); _barre(v); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 0); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); _rayons(h)
	var c := MarginContainer.new(); for q in ["left", "right"]: c.add_theme_constant_override("margin_" + q, 28)
	c.add_theme_constant_override("margin_top", 20); c.add_theme_constant_override("margin_bottom", 20); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 14); c.add_child(w)
	if Conseils.fois("portable") == 0: Conseils.compter("portable")
	if aide: _aide(w); return
	var R: Array = Catalogue.RAYONS[rayon]
	if choix == "": Aide.carte(w, "o_" + rayon, 1150, B.refaire)
	if rayon == "bord": _bord(w)
	elif R.size() > 4: _titre(w, R); call("_" + rayon, _defile(w))
	elif choix: _fiche(w, choix)
	else: _titre(w, R); _liste(w)
## « ? » : l'aide du rayon si elle existe, sinon celle de l'ordinateur
func _aider() -> void:
	var k := "o_" + rayon
	if aide: aide = false
	elif choix or not Aide.a(k): aide = true
	elif Aide.montree(k): Aide.lue(k); aide = true
	else: Aide.ouverte = k
	B.refaire()
func _barre(p: Node) -> void:
	var a := PanelContainer.new(); var s := _st(Color(0.062, 0.072, 0.088), 12, 26, 9); s.corner_radius_bottom_left = 0; s.corner_radius_bottom_right = 0; a.add_theme_stylebox_override("panel", s); p.add_child(a); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 26); a.add_child(h)
	m._txt(h, "BREAKOUT  /  ORGANISATION", 25, Hud.T1, Hud.OR); var x := Control.new(); x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(x)
	m._txt(h, "%s au coffre" % Campagne.gros(Campagne.C.argent), 23, Hud.T2); m._txt(h, "%s propres" % Campagne.gros(Empire.V().propre), 23, Hud.T2, Color("63d08a")); m._txt(h, "%s, jour %d" % [Empire.jour_nom().capitalize(), int(Empire.V().jour)], 21, Hud.T3, Color(Hud.IVOIRE, 0.7))
	_bouton(h, "?", _aider, CASE); var fe := _bouton(h, "Fermer", m.jeu.fermer_bureau, CASE); fe.alignment = HORIZONTAL_ALIGNMENT_LEFT; fe.custom_minimum_size.x = 190; Images.avec_touche(fe, "Échap")
func _bouton(p: Node, t: String, f: Callable, c := CASE, z := 22) -> Button:
	var b := m._bouton(p, t, f, z); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; for q in [["normal", c], ["hover", c.lightened(0.16)], ["pressed", c.darkened(0.2)], ["disabled", Color(1, 1, 1, 0.04)]]: b.add_theme_stylebox_override(q[0], _st(q[1], 7, 20, 8))
	return b
func _signe(p: Node, n: String, c: Color, z := 28.0) -> TextureRect:
	var i := TextureRect.new(); i.texture = HudVille.icone(n); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(z, z); i.modulate = c; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_child(i); return i
func _rayons(p: Node) -> void:
	var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", _st(Color(0.054, 0.062, 0.076), 0, 12, 12)); a.custom_minimum_size.x = 344; p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 1); a.add_child(v)
	for k in Catalogue.RAYONS:
		var R: Array = Catalogue.RAYONS[k]; if k in ["principales", "legales"]: var t := m._txt(v, "ACTIVITÉS" if k == "principales" else "GESTION", 15, Hud.T2, Color(Hud.IVOIRE, 0.45)); t.custom_minimum_size.y = 24; t.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		var b := Button.new(); b.custom_minimum_size.y = 44; v.add_child(b); b.pressed.connect(func(): m.jeu.sons.jouer("clic"); aller(k)); b.set_meta("rayon", k); var on: bool = k == rayon
		for q in [["normal", Color(R[2], 0.20) if on else Color(1, 1, 1, 0.0)], ["hover", Color(R[2], 0.28)], ["pressed", Color(R[2], 0.4)], ["focus", Color(1, 1, 1, 0.0)]]: 
			var s := _st(q[1], 6); s.border_color = Color(R[2]); s.border_width_left = 4 if on else 0
			b.add_theme_stylebox_override(q[0], s)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 14; h.offset_right = -12; _signe(h, R[1], Color(R[2]).lightened(0.25) if on else Color(Hud.IVOIRE, 0.8), 24); var l := m._txt(h, R[0], 21, Hud.T2 if on else Hud.T3, Color.WHITE if on else Color(Hud.IVOIRE, 0.86)); B._etire(l)
		var n := _nombre(k); if n: m._txt(h, str(n), 18, Hud.T2, Color(R[2]).lightened(0.3))
func _nombre(k: String) -> int:
	if k == "urgences": return Empire.briefing().chaud.size()
	if k == "adjoint": return Adjoint.neufs() + int(not Alertes.E().is_empty())
	return Catalogue.liste(k).filter(func(q): return Catalogue.ferme(q).is_empty()).size() if Catalogue.RAYONS[k].size() < 5 else 0
func _titre(p: Node, R: Array) -> void: var h := B._ligne(p); _signe(h, R[1], Color(R[2]), 40); m._txt(h, R[0].to_upper(), 46, Hud.T1); var l := m._txt(h, R[3], 21, Hud.T3, Color(Hud.IVOIRE, 0.65)); l.size_flags_vertical = Control.SIZE_SHRINK_END
func _defile(p: Node) -> VBoxContainer:
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; p.add_child(sc); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(v); return v
func _case(p: Node, c := CASE) -> VBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", _st(c, 8, 20, 14)); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); a.add_child(v); return v
func _jauge(p: Node, x: float, c := Hud.OR, h := 7.0) -> void: var f := Panel.new(); f.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.12), 3)); f.custom_minimum_size = Vector2(0, h); f.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(f); var b := Panel.new(); b.add_theme_stylebox_override("panel", _st(c, 3)); f.add_child(b); b.anchor_right = clampf(x, 0, 1); b.anchor_bottom = 1
func _etoiles(p: Node, n: int, c: Color) -> void: m._txt(p, "●".repeat(n) + "○".repeat(5 - n), 17, Hud.T3, c)

# ───── les activités d'un rayon : une carte chacune, avec sa photo
## ce que chaque bande possède aujourd'hui, et ce qu'elle pense de nous
func _bandes(v: Node) -> void:
	for g in Rivaux.F:
		var Q: Dictionary = Bandes.GANGS[g]; var e := Rivaux.E(g); var c := Color(Q.coul).lightened(0.2); var a := _case(v, Color(c, 0.10)); var h := B._ligne(a); B._etire(m._txt(h, Q.n, 32, Hud.T1, c)); m._txt(h, "%s  ·  %s" % [Rivaux.mot(g), Bandes.humeur(g)], 20, Hud.T2, Color(Hud.IVOIRE, 0.85))
		var L := HBoxContainer.new(); L.add_theme_constant_override("separation", 14); a.add_child(L); var st: Array = []; for d in e.stock: if e.stock[d] >= 1.0: st.append("%d %s de %s" % [int(e.stock[d]), Empire.DROGUES[d].u, Empire.DROGUES[d].n.to_lower()])
		for q in [["Argent", Campagne.gros(e.argent), Rivaux.F[g].argent, e.argent], ["Marchandise", Campagne.gros(Rivaux.marchandise(g)), 1.0, 0.0], ["Objets de valeur", Campagne.gros(e.objets), Rivaux.F[g].objets, e.objets], ["Hommes", str(Rivaux.hommes(g)), Rivaux.F[g].hommes, Rivaux.hommes(g)], ["Voitures", str(Rivaux.autos(g)), Rivaux.F[g].autos, Rivaux.autos(g)]]:
			var z := VBoxContainer.new(); z.add_theme_constant_override("separation", 0); z.size_flags_horizontal = Control.SIZE_EXPAND_FILL; L.add_child(z); m._txt(z, q[0], 17, Hud.T3, Color(Hud.IVOIRE, 0.6)); m._txt(z, q[1], 30, Hud.T1); var mx := 1.0; for d in Rivaux.F[g].stock: mx += Rivaux.F[g].stock[d] * Empire.DROGUES[d].gros
			_jauge(z, clampf((Rivaux.marchandise(g) / maxf(1.0, mx)) if q[0] == "Marchandise" else float(q[3]) / float(q[2]), 0.0, 1.0), c, 5.0)
		var C := Bandes.coins(g); m._txt(a, "Vivent de %s.  %s  À eux : %s.  En réserve : %s." % [Rivaux.F[g].de, "Tiennent %s." % ", ".join(C.map(func(k): return Empire.POINTS[k].n)) if C else "Ne tiennent plus aucun coin.", ", ".join(Rivaux.F[g].biens).to_lower(), ", ".join(st) if st else "rien"], 19, Hud.T3, Color(Hud.IVOIRE, 0.75), 1330)
		if e.guerre: m._txt(a, "En guerre contre « %s »." % Bandes.GANGS[e.guerre].n, 20, Hud.T2, Hud.OR)
		if Rivaux.offre(g):
			var o := B._ligne(a); B._etire(m._txt(o, "%s demande une trêve de cinq jours et propose %s." % [Q.chef, Campagne.eur(Rivaux.dedommage(g))], 22, Hud.T2, Hud.OR))
			if Reseau.role == "invite": m._txt(o, "L’hôte répond", 19, Hud.T3)
			else: _bouton(o, "Accepter", func(): m.jeu.sons.jouer("billets" if Rivaux.accepter(g, true) else "non"); B.refaire(), Color("2f6b3f")); _bouton(o, "Refuser", func(): Rivaux.accepter(g, false); B.refaire(), Color("7a2a22"))
func _liste(p: Node) -> void:
	var v := _defile(p); if rayon == "rivales": _bandes(v)
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 16); v.add_child(g); var L := Catalogue.liste(rayon); var W := 446.0
	for k in L:
		var F := Catalogue.de(k); var non: Array = Catalogue.ferme(k); var on: bool = Operation.id() == k; var c := Color(Catalogue.RAYONS[rayon][2]); var b := Button.new(); b.custom_minimum_size = Vector2(W, 292); g.add_child(b); b.set_meta("activite", k); b.pressed.connect(func(): m.jeu.sons.jouer("clic"); choix = k; B.refaire())
		for q in [["normal", CASE], ["hover", CASE.lightened(0.08)], ["pressed", CASE.darkened(0.2)], ["focus", Color(0, 0, 0, 0)]]: var s := _st(q[1], 8); s.border_color = c if on or q[0] == "hover" else Color(1, 1, 1, 0.05); s.set_border_width_all(2 if on or q[0] == "hover" else 1); b.add_theme_stylebox_override(q[0], s)
		var w := VBoxContainer.new(); w.mouse_filter = Control.MOUSE_FILTER_IGNORE; w.add_theme_constant_override("separation", 0); b.add_child(w); w.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); w.offset_left = 3; w.offset_right = -3; w.offset_top = 3
		var i := Images.cadre(w, Images.de(F.im), W - 6, 150); if non: i.modulate = Color(0.42, 0.44, 0.48)
		var mg := MarginContainer.new(); mg.mouse_filter = Control.MOUSE_FILTER_IGNORE; for q in ["left", "right"]: mg.add_theme_constant_override("margin_" + q, 16)
		mg.add_theme_constant_override("margin_top", 9); w.add_child(mg); var t := VBoxContainer.new(); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.add_theme_constant_override("separation", 3); mg.add_child(t); var tn := m._txt(t, F.n, 24, Hud.T2, Color(Hud.IVOIRE, 0.6) if non else Color.WHITE); tn.clip_text = true; tn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; tn.custom_minimum_size.x = W - 40
		var h := B._ligne(t); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; _etoiles(h, int(F.diff), c); m._txt(h, F.gain, 19, Hud.T2, Hud.OR)
		var n := Operation.fois(k); var x: String = "En cours : étape %d sur %d" % [Operation.rang() + 1, Operation.etapes().size()] if on else (non[0] if non else ("Réussie %d fois" % n if n else ("Déjà braqué %d fois" % Campagne.C.faits.get(k.trim_prefix("b_"), 0) if k.begins_with("b_") and Campagne.C.faits.get(k.trim_prefix("b_"), 0) else "Disponible")))
		m._txt(t, x, 18, Hud.T3, Color("7fd0ff") if on else (Color("ff9a86") if non else Color("7fd08a")))
		if on: _jauge(t, Operation.avance(), c, 5.0)

# ───── la fiche complète
func _fiche(p: Node, k: String) -> void:
	var F := Catalogue.de(k); var R: Array = Catalogue.RAYONS[F.cat]; var c := Color(R[2]); var on: bool = Operation.id() == k; var non: Array = Operation.empeche(k) if not on else []
	var h := B._ligne(p); _bouton(h, "‹  " + R[0], func(): choix = ""; sur = false; B.refaire()); var v := _defile(p); var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 26); v.add_child(H)
	var g := VBoxContainer.new(); g.add_theme_constant_override("separation", 12); g.custom_minimum_size.x = 690; H.add_child(g); Images.cadre(g, Images.de(F.im), 690, 292); m._txt(g, F.n.to_upper(), 46, Hud.T1, Color.WHITE, 690); m._txt(g, F.d, 23, Hud.T3, Color(Hud.IVOIRE, 0.86), 690)
	var T := GridContainer.new(); T.columns = 2; T.add_theme_constant_override("h_separation", 12); T.add_theme_constant_override("v_separation", 12); g.add_child(T); var l: String = F.get("lieu", ""); var ou := Ville.quartier_de(l) if l and Ville.LIEUX.has(l) else ("Selon l’étape" if F.cat != "principales" else "Le repère te guide")
	for q in [["Où", ou], ["Gains possibles", F.gain], ["Joueurs conseillés", F.j + ("" if F.j == "3" else "  ·  seul, c’est possible")], ["À avoir", F.mat], ["À payer pour lancer", Campagne.gros(float(F.cout)) if float(F.get("cout", 0)) > 0 else "Rien"], ["Risques", F.risque], ["Ce que ça rapporte", F.recomp], ["Difficulté", "●".repeat(int(F.diff)) + "○".repeat(5 - int(F.diff))]]: var b := _case(T); m._txt(b, q[0], 17, Hud.T3, Color(Hud.IVOIRE, 0.55)); m._txt(b, q[1], 21, Hud.T2, c.lightened(0.35) if q[0] in ["Gains possibles", "Difficulté"] else Hud.IVOIRE, 296)
	var d := VBoxContainer.new(); d.add_theme_constant_override("separation", 12); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; H.add_child(d); var z := _case(d); m._txt(z, "LES ÉTAPES", 26, Hud.T1, c.lightened(0.2)); if on: _jauge(z, Operation.avance(), c)
	var E := Catalogue.etapes(k); for i in E.size():
		if F.cat == "principales" and i > (Operation.rang() if on else 0): m._txt(z, "%d.  …" % (i + 1), 20, Hud.T3, Color(Hud.IVOIRE, 0.35)); continue      # l'histoire garde ses surprises
		var fa := on and Operation.faite(i); var ici := on and i == Operation.rang(); m._txt(z, ("✓  " if fa else "%d.  " % (i + 1)) + E[i].t, 23, Hud.T2, Color("7fd08a") if fa else (Color.WHITE if ici or not on else Color(Hud.IVOIRE, 0.7)), 530)
		if fa and Operation.O().ok.get(str(i)) is String: m._txt(z, "Fait par %s" % Operation.O().ok[str(i)], 17, Hud.T4, Color(Hud.IVOIRE, 0.55))
		elif ici or not on: m._txt(z, E[i].h, 18, Hud.T3, Color(Hud.IVOIRE, 0.65), 530)
		if ici: var q := Operation.compte(i); if q[1] > 1: _jauge(z, q[0] / q[1], c, 5.0)
	if k.begins_with("b_"): _preparer(d, k.trim_prefix("b_"), c)
	var a := _case(d, Color(c, 0.14)); if on:
		m._txt(a, "En cours" + ("" if not int(Operation.O().get("rate", 0)) else ", %d essai%s raté%s" % [Operation.O().rate, "s" if Operation.O().rate > 1 else "", "s" if Operation.O().rate > 1 else ""]), 24, Hud.T2)
		if not sur: _bouton(a, "Abandonner", func(): sur = true; B.refaire(), Color("7a2a22"))
		elif Operation.arret(): m._txt(a, "Question posée aux autres joueurs…", 20, Hud.T4, Hud.OR, 520)
		else: m._txt(a, Operation.CONFIRME, 21, Hud.T3, Hud.IVOIRE, 520); var hb := B._ligne(a); _bouton(hb, "Oui, abandonner", func(): Operation.demander_arret(); sur = Operation.en_cours(); B.refaire(), Color("7a2a22")); _bouton(hb, "Continuer l’activité", func(): sur = false; B.refaire())
	elif non: m._txt(a, non[0], 24, Hud.T2, Color("ff9a86"), 520); if non[1]: m._txt(a, non[1], 20, Hud.T3, Color(Hud.IVOIRE, 0.85), 520)
	if not on and non.is_empty():
		var b := _bouton(a, "COMMENCER", _commencer.bind(k), Hud.OR.darkened(0.08), 30); for q in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]: b.add_theme_color_override(q, Color("10131f"))
		m._txt(a, "Le point apparaît sur la carte, et toute l’équipe reçoit l’activité.", 18, Hud.T3, Color(Hud.IVOIRE, 0.7), 520)
func _commencer(k: String) -> void: var ok := Operation.commencer(k); m.jeu.sons.jouer("sting" if ok else "non"); B.refaire()
## un braquage : ce qui est prêt, et les pages du QG pour s'en occuper
func _preparer(p: Node, l: String, c: Color) -> void:
	if Campagne.C.cible != l or not Empire.abri(): return
	var b := _case(p); m._txt(b, "LA PRÉPARATION", 26, Hud.T1, c.lightened(0.2)); var q := Campagne.manque(); m._txt(b, "Tout est prêt : pars par le garage" if q == "" else q, 20, Hud.T2, Color("7fd08a") if q == "" else Color("ff9a86"), 530); m._txt(b, "Équipe : %s   ·   police sur ses gardes : %d sur 4" % ["tout seul" if Campagne.engages().is_empty() else ", ".join(Campagne.engages().map(func(i): return Campagne.GENS[i].n)), Campagne.vigi(l)], 19, Hud.T3, Color(Hud.IVOIRE, 0.75), 530)
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 10); h.add_theme_constant_override("v_separation", 10); b.add_child(h); if Reseau.role != "invite": _bouton(h, "Le plan", func(): m.jeu.bureau("plan"))
	_bouton(h, "L’équipe", func(): m.jeu.bureau("equipe")); _bouton(h, "Outils et sacs", func(): m.jeu.bureau("etabli"))

# ───── le tableau de bord
func _bord(p: Node) -> void:
	var V := Empire.V(); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); p.add_child(h); var a := _case(h, Color(Hud.OR, 0.13)); a.custom_minimum_size.x = 780
	if Operation.en_cours():
		m._txt(a, "ACTIVITÉ EN COURS", 19, Hud.T2, Hud.OR); m._txt(a, Operation.fiche().n, 40, Hud.T1); m._txt(a, "Étape %d sur %d : %s" % [mini(Operation.rang() + 1, Operation.etapes().size()), Operation.etapes().size(), Operation.ligne()], 23, Hud.T2, Hud.IVOIRE, 760); if Operation.etape(): m._txt(a, Operation.etape().h, 19, Hud.T3, Color(Hud.IVOIRE, 0.7), 760)
		_jauge(a, Operation.avance()); _bouton(B._ligne(a), "Voir la fiche", func(): aller(Operation.fiche().cat, Operation.id()), CASE.lightened(0.06))
	else:
		var k := Catalogue.conseil(); var F := Catalogue.de(k); m._txt(a, "PAS D’ACTIVITÉ EN COURS", 19, Hud.T2, Hud.OR); m._txt(a, "Pixel te conseille : " + F.n, 36, Hud.T1, Color.WHITE, 760); m._txt(a, F.d, 21, Hud.T3, Color(Hud.IVOIRE, 0.75), 760); m._txt(a, "Gain : " + F.gain, 21, Hud.T2, Hud.OR); var hb := B._ligne(a); _bouton(hb, "Voir la fiche", func(): aller(F.cat, k), CASE.lightened(0.06)); _bouton(hb, "Commencer", _commencer.bind(k), Hud.OR.darkened(0.35))
	var b := _case(h); m._txt(b, "LE GANG", 19, Hud.T2, Color("8fc4ff")); m._txt(b, Progression.titre(), 36, Hud.T1); m._txt(b, "Palier %d sur %d" % [Progression.palier() + 1, Progression.PALIERS.size()], 20, Hud.T3, Color(Hud.IVOIRE, 0.7)); _jauge(b, Progression.avance(), Color("8fc4ff")); m._txt(b, "%d de notoriété" % int(Progression.xp()) + ("" if Progression.palier() + 1 >= Progression.PALIERS.size() else ", %s à %d" % [Progression.PALIERS[Progression.palier() + 1].n.to_lower(), Progression.PALIERS[Progression.palier() + 1].xp]), 19, Hud.T3, Color(Hud.IVOIRE, 0.7))
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 16); p.add_child(g); var Bf := Empire.briefing()
	for q in [["À NE PAS LAISSER TRAÎNER", Bf.chaud, "ff8a70", "urgences"], ["IL MANQUE", Bf.manque, "f5c063", "stocks"], ["À FAIRE AUJOURD’HUI", Bf.ce_soir, "7fd08a", "finances"]]:
		var z := _case(g); z.get_parent().custom_minimum_size.y = 350; m._txt(z, q[0], 19, Hud.T2, Color(q[2])); if q[1].is_empty(): m._txt(z, "Rien pour l’instant.", 20, Hud.T4, Color(Hud.IVOIRE, 0.6))
		for x in q[1].slice(0, 7): m._txt(z, "·  " + str(x), 20, Hud.T3, Color(Hud.IVOIRE, 0.9), 430)
		if q[1].size() > 7: m._txt(z, "et %d autres" % (q[1].size() - 7), 18, Hud.T4, Color(Hud.IVOIRE, 0.6))
		var vi := Control.new(); vi.size_flags_vertical = Control.SIZE_EXPAND_FILL; z.add_child(vi); _bouton(B._ligne(z), Catalogue.RAYONS[q[3]][0], aller.bind(q[3]), CASE.lightened(0.06), 19)
	var j := _case(p); j.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL; m._txt(j, "LES DERNIÈRES NOUVELLES", 19, Hud.T2, Color("8fc4ff")); if V.journal.is_empty(): m._txt(j, "Rien à raconter pour l’instant.", 20, Hud.T4, Color(Hud.IVOIRE, 0.6))
	for q in V.journal.slice(0, 5): m._txt(j, "Jour %d, %d h   %s : %s" % [q[0], int(q[1]), q[2], q[3]], 19, Hud.T3, Color("ff9a86") if q[4] == "bad" else Color(Hud.IVOIRE, 0.85), 1360)

# ───── les pages de gestion : des chiffres vrais, et un bouton vers la page qui s'en occupe
func _ligne(p: Node, im: Texture2D, n: String, d: String, gros: String, sous: String, x := -1.0, c := Hud.OR, bts := []) -> void:
	var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", _st(CASE, 8, 12, 10)); p.add_child(a); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); a.add_child(h); if im: Images.cadre(h, im, 152, 84)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); v.size_flags_vertical = Control.SIZE_SHRINK_CENTER; B._etire(v); h.add_child(v); m._txt(v, n, 25, Hud.T2); m._txt(v, d, 19, Hud.T3, Color(Hud.IVOIRE, 0.7), 640); if x >= 0.0: _jauge(v, x, c, 6.0)
	var w := VBoxContainer.new(); w.custom_minimum_size.x = 250; w.size_flags_vertical = Control.SIZE_SHRINK_CENTER; w.add_theme_constant_override("separation", 0); h.add_child(w); m._txt(w, gros, 28, Hud.T1, c.lightened(0.2)); m._txt(w, sous, 18, Hud.T3, Color(Hud.IVOIRE, 0.6))
	for q in bts: var b := _bouton(h, q[0], q[1], CASE.lightened(0.09), 19); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
func _page_qg(k: String) -> Callable: return func(): m.jeu.bureau(k)
func _resume(p: Node, L: Array) -> void:
	var g := GridContainer.new(); g.columns = L.size(); g.add_theme_constant_override("h_separation", 14); p.add_child(g); for q in L: var b := _case(g); m._txt(b, q[0], 18, Hud.T3, Color(Hud.IVOIRE, 0.6)); m._txt(b, q[1], 34, Hud.T1, q[2] if q.size() > 2 else Color.WHITE)
var ps: PagesSoc
func _soc() -> PagesSoc:
	if ps == null: ps = PagesSoc.new(m.jeu.sons, func(): m.refaire())
	return ps
var pt: PagesTableau; var pa: PagesAdjoint
func _empire(v: Node) -> void:
	if pt == null: pt = PagesTableau.new(m.jeu.sons, B.refaire)
	pt.tout(v, 1320.0)
func _adjoint(v: Node) -> void:
	if pa == null: pa = PagesAdjoint.new(m.jeu.sons, B.refaire)
	pa.tout(v, 1320.0)
func _legales(v: Node) -> void: _soc().liste(v, 1300)
func _illegales(v: Node) -> void:
	var V := Empire.V(); _resume(v, [["Coins tenus", "%d" % Empire.tenus()], ["Dans leurs caisses", Campagne.gros(Affaires.dehors()), Hud.OR], ["Réserve du QG", "%d doses" % int(Empire.total(V.drogue))], ["Cartel, aujourd’hui", Campagne.gros(Empire.cartel_reste())]])
	for w in Usine.SITES: if Usine.a_moi(w): var X := Usine.U(w); _ligne(v, Images.de("lieux/" + {"qg": "qg_labo", "usine": "usine", "hangar": "hangar", "siege": "siege"}.get(w, "qg_labo")), Usine.NOMS_S[w], "%d plants, %d lots en route" % [X.bacs.size(), X.lots.size()], "%d sur %d" % [X.bacs.size(), Usine.cap(w, "herbe")], "pots occupés", float(X.bacs.size()) / maxf(1, Usine.cap(w, "herbe")), Color("7fc16a"), [["L’atelier", _page_qg("atelier:qg")]] if w == "qg" else [])
	for k in Nuits.L: if Nuits.a_moi(k): var X := Nuits.N(k); _ligne(v, Images.de("aff/hotel" if k == "hotel" else "lieux/rubis"), Nuits.L[k].n, "%d personnes, réputation %d sur 100. %s" % [Nuits.gens(k).size(), Nuits.reputation(k), Nuits.ambiance(k)], Campagne.gros(X.caisse), "dans la caisse", Nuits.reputation(k) / 100.0, Color("e0405e"), [["Rendez-vous", _page_qg("rdv:" + k)]])
	for k in Empire.POINTS: var p: Dictionary = V.points[k]; if p.equipe > 0: _ligne(v, Images.de("lieux/ville"), Empire.POINTS[k].n, "%s  ·  %s" % [Empire.EQUIPES[p.equipe][0], Empire.ambiance(k)], Campagne.gros(p.caisse), "%d doses en stock" % int(Empire.total(p.stock)), p.chaud / 100.0, Color("ff8a5a") if p.chaud > 45 else Color("7fc16a"))
func _proprietes(v: Node) -> void:
	var V := Empire.V(); var L := Immo.BIENS.keys().filter(func(k): return Immo.B(k).a_moi); var G := Garages.G.keys().filter(func(k): return Garages.a_moi(k)); _resume(v, [["Logements", "%d sur %d" % [L.size(), Immo.BIENS.size()]], ["Garages", "%d sur %d" % [G.size(), Garages.G.size()]], ["Véhicules", str(V.garage.size())]])
	for k in Immo.BIENS: _ligne(v, Images.logement(k), Immo.BIENS[k].n, Ville.quartier_de(k) if Ville.LIEUX.has(k) else "À l’agence, au téléphone", "À toi" if k in L else Campagne.gros(Immo.BIENS[k].prix), "" if k in L else "à vendre", -1.0, Color("7fd08a") if k in L else Color(0.7, 0.72, 0.75))
	for k in Garages.G: _ligne(v, Images.de("lieux/parking"), Garages.nom(k), "%d places" % Garages.places(k), "À toi" if k in G else Campagne.gros(Garages.G[k].prix), "" if k in G else "à vendre", -1.0, Color("7fd08a") if k in G else Color(0.7, 0.72, 0.75))
func _employes(v: Node) -> void:
	if PagesSoc.qui: _soc().fiche(v, 1300); return
	var L := Personnel.tous(); var s := 0.0; for q in L: s += q.paie
	_resume(v, [["Travaillent pour toi", str(L.size())], ["Salaires par jour", Campagne.gros(s), Hud.OR], ["Équipe de braquage", "%d engagés" % Campagne.engages().size()]])
	if L.is_empty(): m._txt(v, "Personne pour l’instant. Un vendeur sur un coin, un employé à l’usine : dès le premier, une partie du travail se fait sans toi.", 22, Hud.T4, Color(Hud.IVOIRE, 0.75), 1300)
	_soc().personnel(v, 1300); m._txt(v, "Les autres : coins de vente, usine, livraisons, clubs", 26, Hud.T1)
	for q in L: if not q.has("fiche"): _ligne(v, null, q.n, q.role, Campagne.eur(q.paie) if q.paie > 0 else q.get("sous", "une part"), "par jour" if q.paie > 0 else "du butin", q.get("x", -1.0), Color("8fd0a0"))
func _qg(v: Node) -> void:
	_resume(v, [["Palier du QG", "%d sur 4" % maxi(1, Palier.niv())], ["Coffre", "%d %% plein" % roundi(100.0 * Campagne.C.argent / maxf(1.0, Campagne.coffre()))], ["Coffre à bijoux", "%d sur %d" % [Campagne.pieces(), int(Campagne.val("ecrins"))]]])
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 10); v.add_child(h); for q in [["Agrandir le QG", "palier"], ["Pixel et ses machines", "pixel"], ["Outils et sacs", "etabli"], ["Arsenal", "armes"], ["Voiture de fuite", "voiture"], ["Tenues et masques", "penderie"]]: _bouton(h, q[0], _page_qg(q[1]))
	for k in Campagne.AM: var A: Dictionary = Campagne.AM[k]; var n := Campagne.niv(k); var pr := Campagne.prix(k); _ligne(v, null, A.n, "%s%s" % [A.lv[n][2], "" if pr < 0 else "   ›   " + A.lv[n + 1][2]], Campagne.gros(pr) if pr >= 0 else "Au maximum", "niveau %d sur %d" % [n, A.lv.size() - 1], float(n) / (A.lv.size() - 1), Hud.OR, [["Améliorer", func(): m.jeu.sons.jouer("ok" if Campagne.ameliorer(k) else "non"); B.refaire()]] if pr >= 0 and pr <= Campagne.C.argent else [])
func _finances(v: Node) -> void:
	var V := Empire.V(); var de := Affaires.dehors(); _resume(v, [["Argent liquide, au coffre", Campagne.gros(Campagne.C.argent), Hud.OR], ["Argent propre, à la banque", Campagne.gros(V.propre), Color("7fd08a")], ["Dans les caisses, en ville", Campagne.gros(de)], ["Butin à écouler", Campagne.gros(Campagne.valeur())]])
	if pc == null: pc = PagesComptes.new(m.jeu.sons, B.refaire)
	pc.montrer(v, 1320.0); if PagesComptes.page: return
	_ligne(v, null, "Le coffre-fort", "Ce qui dépasse sa capacité est à moitié perdu.", "%s" % Campagne.gros(Campagne.coffre()), "de capacité", Campagne.C.argent / maxf(1.0, Campagne.coffre()), Hud.OR, [["Agrandir", _page_qg("argent")]])
	_ligne(v, null, "Le fisc", "Il compare ce que tu montres (%s) à ce que tu déclares (%s)." % [Campagne.gros(V.luxe), Campagne.gros(Empire.excuse())], "%d sur 100" % int(V.fisc), "contrôle possible au-dessus de 60", V.fisc / 100.0, Color("ff8a70") if V.fisc >= 60 else Color("7fd08a"), [["Blanchir", _page_qg("blanchir")]] if Empire.a_moi() else [])
	_ligne(v, null, "Faire rentrer les caisses", "Un homme fait le tour des coins et des clubs. Il garde un dixième.", Campagne.gros(de * (1.0 - Affaires.PORT)), "à récupérer", -1.0, Hud.OR, [["Envoyer", func(): var x := Affaires.rentrer(); m.jeu.sons.jouer("billets" if x > 0 else "non"); B.refaire()]] if de >= 100.0 else [])
	_ligne(v, null, "Gagné depuis le début", "Tout ce qui est passé par tes mains.", Campagne.gros(Campagne.C.gagne), "%d braquages réussis" % int(Campagne.C.casses))
func _stocks(v: Node) -> void:
	var V := Empire.V(); var cap: float = Empire.RESERVE[V.reserve][1]; _resume(v, [["Marchandise", "%d doses" % int(Empire.total(V.drogue))], ["Place dans la réserve", "%d" % int(cap)], ["Butin", "%d objets" % (Campagne.pieces() + Campagne.marchandises())], ["Il vaut", Campagne.gros(Campagne.valeur()), Hud.OR]])
	for d in V.drogue: _ligne(v, Images.de("lieux/qg_labo"), Empire.DROGUES[d].n, "Qualité %s" % Empire.qualite(V.drogue[d].pur), "%d %s" % [int(V.drogue[d].g), Empire.DROGUES[d].u], "au QG", V.drogue[d].g / cap, Color(Empire.DROGUES[d].coul), [["Livrer", _page_qg("tournee:qg")]])
	for f in Campagne.FAM: var n := Campagne.combien(f); if n > 0: _ligne(v, null, Campagne.FAM[f], "%d objet%s. Cours du moment : %d %%" % [n, "s" if n > 1 else "", roundi(Campagne.C.cours[f] * 100)], Campagne.gros(Campagne.valeur(f)), "chez l’acheteur", -1.0, Hud.OR, [["Vendre", _page_qg("telephone")]] if Campagne.vendable(f) else [])
func _urgences(v: Node) -> void:
	var L := Empire.briefing(); for q in [["Ça chauffe", L.chaud, "ff8a70"], ["Il manque", L.manque, "f5c063"], ["Tourne tout seul", L.tourne, "7fd08a"]]:
		var b := _case(v); m._txt(b, q[0], 26, Hud.T2, Color(q[2])); if q[1].is_empty(): m._txt(b, "Rien pour l’instant.", 20, Hud.T4, Color(Hud.IVOIRE, 0.6))
		for x in q[1]: m._txt(b, "·  " + str(x), 21, Hud.T3, Hud.IVOIRE, 1300)
	var j := _case(v); m._txt(j, "Le journal", 26, Hud.T2, Color("8fc4ff")); for q in Empire.V().journal.slice(0, 14): m._txt(j, "Jour %d, %d h   %s : %s" % [q[0], int(q[1]), q[2], q[3]], 19, Hud.T3, Color("ff9a86") if q[4] == "bad" else Color(Hud.IVOIRE, 0.85), 1300)
func _aide(p: Node) -> void:
	m._txt(p, "COMMENT ÇA MARCHE", 46, Hud.T1); for q in [["Choisir", "Prends un rayon à gauche, puis une activité. La fiche dit ce qu’il faut, ce que ça rapporte et ce que tu risques."], ["Commencer", "Une seule grande activité à la fois. Un point apparaît sur la carte et les étapes se valident toutes seules."], ["À plusieurs", "Tout le groupe a la même activité. Chacun peut faire une étape : elle compte pour tous."], ["Abandonner", "Les préparations sont perdues, jamais ce que tu possèdes. À plusieurs, les autres votent."], ["Rester libre", "Rien ne t’oblige à la finir tout de suite : promène-toi, achète, gère. Elle t’attend, même après avoir fermé le jeu."], ["Retrouver l’activité", "Sur le téléphone (T), application Activités."]]: var b := _case(p); m._txt(b, q[0], 24, Hud.T2, Hud.OR); m._txt(b, q[1], 21, Hud.T3, Hud.IVOIRE, 1300)
	_bouton(B._ligne(p), "J’ai compris", func(): aide = false; B.refaire())
