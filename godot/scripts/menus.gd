class_name Menus extends CanvasLayer
## Titre, préparation, réglages, commandes, plan tactique, pause et écran de fin.
var jeu: Jeu
var racine := Control.new()
var th := Theme.new()
var ou := ""
var bureau: Bureau

func _init(g: Jeu) -> void: jeu = g; bureau = Bureau.new(self); process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	Hud.polices(); add_child(racine); racine.mouse_filter = Control.MOUSE_FILTER_IGNORE; racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); racine.theme = th; th.default_font = Hud.T3; th.default_font_size = 25
	styles(th); fenetre()
## l'allure des boutons et des textes, la même partout
## les cadres bleu nuit de tous les menus : une carte, un bouton, le même survolé
const NOIR := Color(0.043, 0.044, 0.048, 0.965)
static func gris(c: Color) -> Color:   # plus de bleu nuit : tout ce qui était bleu sombre devient anthracite, les vraies couleurs restent
	if c.b <= c.r * 1.25 or c.v > 0.92: return c
	var v := c.get_luminance() * (0.62 if c.v < 0.5 else 0.9); return Color(v + 0.02, v + 0.021, v + 0.024, c.a)
static func carte(c: Color, bord := Color(1, 1, 1, 0.07), mx := 20.0, my := 13.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = gris(c); s.border_color = gris(bord); s.set_border_width_all(1 if bord.a > 0.2 else 0); s.set_corner_radius_all(6); s.corner_detail = 5; s.content_margin_left = mx; s.content_margin_right = mx; s.content_margin_top = my; s.content_margin_bottom = my; return s
static func styles(th: Theme) -> void:
	var B := func(c: Color, bord: Color, g := 1) -> StyleBoxFlat: var x := carte(c, bord, 22, 10); x.set_border_width_all(g); return x   # au survol : un trait ambre à gauche
	for k in ["Button", "OptionButton"]:
		th.set_stylebox("normal", k, B.call(Color(1, 1, 1, 0.065), Color.TRANSPARENT, 0)); var su: StyleBoxFlat = B.call(Color(1, 1, 1, 0.19), Hud.OR, 0); su.border_width_left = 4; th.set_stylebox("hover", k, su); th.set_stylebox("pressed", k, B.call(Color(Hud.OR, 0.94), Hud.OR)); th.set_stylebox("hover_pressed", k, B.call(Color(Hud.OR, 1.0), Color.WHITE)); th.set_stylebox("disabled", k, B.call(Color(1, 1, 1, 0.025), Color(1, 1, 1, 0.04)))
		var fo: StyleBoxFlat = B.call(Color.TRANSPARENT, Hud.OR, 2); fo.draw_center = false; th.set_stylebox("focus", k, fo)
		for q in [["font_color", Hud.IVOIRE], ["font_hover_color", Color.WHITE], ["font_focus_color", Color.WHITE], ["font_pressed_color", Color("10131f")], ["font_hover_pressed_color", Color("10131f")], ["font_disabled_color", Color(Hud.IVOIRE, 0.38)]]: th.set_color(q[0], k, q[1])
	var ra := Mobile.st(Color(1, 1, 1, 0.16), 2); ra.content_margin_top = 5; ra.content_margin_bottom = 5; th.set_stylebox("slider", "HSlider", ra); var rp := Mobile.st(Hud.OR, 2); rp.content_margin_top = 5; rp.content_margin_bottom = 5; th.set_stylebox("grabber_area", "HSlider", rp); th.set_stylebox("grabber_area_highlight", "HSlider", rp)
	for k in ["VScrollBar"]: th.set_stylebox("scroll", k, Mobile.st(Color(1, 1, 1, 0.05), 4, 4)); th.set_stylebox("grabber", k, Mobile.st(Color(1, 1, 1, 0.28), 4, 4)); th.set_stylebox("grabber_highlight", k, Mobile.st(Hud.OR, 4, 4)); th.set_stylebox("grabber_pressed", k, Mobile.st(Hud.OR, 4, 4))
	th.set_color("font_color", "Label", Hud.IVOIRE); var pm := carte(Color("17181b"), Color(1, 1, 1, 0.15), 10, 10); th.set_stylebox("panel", "PopupMenu", pm); th.set_font_size("font_size", "PopupMenu", 22)
## un choix de menu sans cadre : un mot en capitales ; quand on passe dessus il s'avance, avec un trait ambre
static func libre(b: Button, z := 34) -> void:
	b.text = b.text.to_upper(); b.add_theme_font_override("font", Hud.T1); b.add_theme_font_size_override("font_size", z); b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var S := func(fond: Color, x: float, tr: bool) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = fond; s.border_color = Hud.OR; s.border_width_left = 5 if tr else 0; s.content_margin_left = x; s.content_margin_right = 20; s.content_margin_top = 3; s.content_margin_bottom = 3; return s
	b.add_theme_stylebox_override("normal", S.call(Color(1, 1, 1, 0), 6, false)); b.add_theme_stylebox_override("disabled", S.call(Color(1, 1, 1, 0), 6, false)); for k in ["hover", "pressed", "hover_pressed", "focus"]: b.add_theme_stylebox_override(k, S.call(Color(1, 1, 1, 0.10), 20, true))
	for k in ["font_color", "font_focus_color"]: b.add_theme_color_override(k, Color(Hud.IVOIRE, 0.82) if k == "font_color" else Color.WHITE)
	for k in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, Color.WHITE)
func fenetre() -> void: if not jeu.robot: Reglages.fenetre()
func fermer() -> void:
	ou = ""
	for c in racine.get_children(): racine.remove_child(c); c.queue_free()

# ───── petites pièces
func _fond(a: float, gauche := false) -> void:
	var g := Gradient.new(); g.set_color(0, Color(0.030, 0.031, 0.034, a)); g.set_color(1, Color(0.030, 0.031, 0.034, 0.0 if gauche else a)); var x := GradientTexture2D.new(); x.gradient = g; var r := TextureRect.new(); r.texture = x; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; racine.add_child(r); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); if gauche: r.anchor_right = 0.72
func _colonne(x: float, w: float, haut := 0.0, bas := 0.0) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); racine.add_child(v); v.anchor_top = 0; v.anchor_bottom = 1; v.offset_left = x; v.offset_right = x + w; v.offset_top = haut; v.offset_bottom = -bas; return v
func _txt(p: Node, t: String, z := 25, f: Font = null, c := Hud.IVOIRE, w := 0.0) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", z); if f: l.add_theme_font_override("font", f)
	l.add_theme_color_override("font_color", c); if w > 0: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w
	p.add_child(l); return l
func _bouton(p: Node, t: String, f: Callable, z := 27) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", z); b.add_theme_font_override("font", Hud.T2); p.add_child(b); b.pressed.connect(func(): jeu.sons.jouer("clic"); f.call()); return b
func _choix(p: Node, L: Array, val, f: Callable, z := 23) -> void: # L = [[valeur, texte]…]
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 8); h.add_theme_constant_override("v_separation", 8); p.add_child(h); var g := ButtonGroup.new()
	for q in L: var b := _bouton(h, q[1], func(): f.call(q[0]), z); b.toggle_mode = true; b.button_group = g; b.set_pressed_no_signal(q[0] == val)
func _vide(p: Node, h: float) -> void: var c := Control.new(); c.custom_minimum_size.y = h; p.add_child(c)
func _premier(b: Button) -> void: if Input.get_connected_joypads(): b.grab_focus()

# ───── écran titre
func titre() -> void:
	fermer(); ou = "titre"; _fond(0.93, true); var v := _colonne(110, 640, 40, 30)
	var lo := TextureRect.new(); lo.texture = load("res://assets/ui/logo.webp"); lo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; lo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; lo.custom_minimum_size = Vector2(400, 400); lo.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; lo.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(lo); _vide(v, 18)
	var d := VBoxContainer.new(); d.add_theme_constant_override("separation", 10); d.custom_minimum_size.x = 470; d.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(d); var g := jeu.gardee(); var b: Button
	if jeu.petit():
		var C: Dictionary = Campagne.C
		if Campagne.commencee(): b = _bouton(d, "Continuer   (%s)" % Campagne.gros(C.argent), func(): jeu.voyage.emit("planque", "planque", {}), 31)
		var n := _bouton(d, "Nouvelle carrière", nouvelle, 31 if not b else 27)
		if g: _bouton(d, "Reprendre la banque   (acte %s, %s)" % [Hud.ACT[g.S.act], Hud.mmss(g.S.t)], func(): jeu.voyage.emit("banque", "banque", g))
		_bouton(d, "Jouer à 2 ou 3", func(): plusieurs(), 29)
		_bouton(d, "Partie libre : la banque", prepare); _bouton(d, "Mon personnage", func(): personnage(titre, titre)); _bouton(d, "Réglages", func(): reglages(titre)); _bouton(d, "Commandes", func(): reglages(titre, "touches")); _bouton(d, "Crédits", credits); _bouton(d, "Quitter", func(): Reglages.partir()); _premier(b if b else n)
	else:
		if g: b = _bouton(d, "Reprendre   (acte %s, %s)" % [Hud.ACT[g.S.act], Hud.mmss(g.S.t)], func(): jeu.partie(g), 31)
		var n := _bouton(d, "Préparer le braquage", prepare, 31); _bouton(d, "Réglages", func(): reglages(titre)); _bouton(d, "Commandes", func(): reglages(titre, "touches")); _bouton(d, "Quitter", func(): Reglages.partir()); _premier(b if b else n)
	if Sauvegarde.repris: _txt(d, "Ton dernier fichier de partie était abîmé : la copie la plus récente a été reprise.", 19, Hud.T3, Hud.OR)
	for x in d.get_children(): if x is Button: libre(x, 40 if x == b or b == null and x.get_index() == 0 else 31)
	d.add_theme_constant_override("separation", 2)
	if jeu.petit(): _journal()
	var c := ConfigFile.new()
	if c.load(Jeu.FR) == OK: var f: Array = c.get_value("r", "fins", []).filter(func(k): return Donnees.FINS.has(k)); if f: _vide(v, 20); _txt(v, "Fins vues : %d / 7   %s" % [f.size(), "  ·  ".join(f.map(func(k): return Donnees.FINS[k].n))], 21, Hud.T3, Color(Hud.IVOIRE, 0.7), 640)

func _journal() -> void:   # ce qui s'est passé la dernière fois : le gang d'abord, sinon ta carrière
	var J: Array = Sauvegarde.dernier(6); if J.is_empty(): return
	var p := PanelContainer.new(); racine.add_child(p); p.anchor_left = 1; p.anchor_right = 1; p.anchor_top = 1; p.anchor_bottom = 1; p.offset_left = -620; p.offset_right = -70; p.offset_bottom = -70; p.offset_top = -70; p.grow_vertical = Control.GROW_DIRECTION_BEGIN; p.add_theme_stylebox_override("panel", Cadre.style(12, 24))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); p.add_child(v); _txt(v, "Journal du gang" if J[0][2] else "Ta dernière partie", 27, Hud.T2, Hud.OR)
	for q in J: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); v.add_child(h); _txt(h, q[0], 19, Hud.T3, Color(Hud.IVOIRE, 0.6), 150); _txt(h, q[1], 20, Hud.T3, Hud.IVOIRE, 330)
func nouvelle() -> void:
	fermer(); ou = "nouvelle"; _fond(0.95, true); var v := _colonne(110, 800, 200, 60); var vieux := Campagne.commencee(); _txt(v, "Tout recommencer ?" if vieux else "Tout reprendre à zéro", 70, Hud.T1)
	if vieux: _txt(v, "Ta carrière actuelle sera effacée : %s, %d casses réussis et toutes tes améliorations." % [Campagne.eur(Campagne.C.argent), Campagne.C.casses], 26, Hud.T3, Hud.ROUGE.lightened(0.25), 760); _vide(v, 10)
	_txt(v, "Tu sors de prison. Il te reste 300 €, un studio aux Halles et une vieille Twingo. Vole, revends, achète ton QG, monte ton équipe. Et un jour, la Banque Centrale.", 26, Hud.T3, Color(Hud.IVOIRE, 0.88), 760); _vide(v, 16)
	_premier(_bouton(v, "Sortir de prison", func(): personnage(func(): Campagne.debut(); jeu.oublier(); jeu.voyage.emit("ville", "ville", {"ou": "b_studio", "sortie": true}), nouvelle, "Sortir de prison"), 32)); _bouton(v, "Garder ma carrière" if vieux else "Retour", titre, 27)

## fabriquer son personnage : au début d'une carrière, avant de rejoindre des amis, ou quand on veut
func personnage(apres: Callable, retour: Callable, mot := "") -> void:
	fermer(); ou = "personnage"; var c := Createur.new(jeu.sons, mot); c.neuf = true; racine.add_child(c); c.fini.connect(func(ok: bool): (apres if ok else retour).call())
func prepare() -> void:
	fermer(); ou = "prepare"; _fond(0.96, true); var v := _colonne(110, 900, 90, 50); var R: Dictionary = Reglages.v
	_txt(v, "Le plan", 76, Hud.T1); _txt(v, "Tu es le Metteur en scène. Vous entrez à neuf dans la Banque Centrale de Valmère, en bleu de travail. Trente-deux personnes sont à l’intérieur. Soixante coffres sont au sous-sol. La police arrivera, c’est prévu. Ce qui ne l’est pas : comment tu sortiras.", 25, Hud.T3, Color(Hud.IVOIRE, 0.88), 860); _vide(v, 6)
	_txt(v, "Difficulté", 25, Hud.T2, Hud.OR); _choix(v, [["facile", "Répétition (facile)"], ["normal", "Première (normal)"], ["dur", "Gala (difficile)"]], R.diff, func(k): R.diff = k)
	_txt(v, "Durée", 25, Hud.T2, Hud.OR); _choix(v, [[false, "Complète : 45 minutes"], [true, "Courte : 25 minutes"]], R.court, func(k): R.court = k)
	var A := [["m4a1", "Colt M4A1"], ["ak74", "AK-74M"], ["spas12", "Franchi SPAS-12"], ["scorpion", "CZ Scorpion Evo 3"]]
	_txt(v, "Arme principale", 25, Hud.T2, Hud.OR); _choix(v, A, R.arme1, func(k): R.arme1 = k)
	_txt(v, "Deuxième arme (le Springfield XD est toujours dans ta poche)", 25, Hud.T2, Hud.OR); _choix(v, A, R.arme2, func(k): R.arme2 = k); _vide(v, 14)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h); var b := _bouton(h, "Entrer dans la banque", func(): 
		if R.arme1 == R.arme2: R.arme2 = "spas12" if R.arme1 != "spas12" else "m4a1"
		Reglages.garder(); jeu.oublier(); if jeu.petit(): jeu.voyage.emit("banque", "banque", {})
		else: jeu.partie(), 32); _bouton(h, "Retour", titre, 32); _premier(b)

# ───── jouer à plusieurs, sur le même réseau
func plusieurs(mot := "") -> void:
	fermer(); ou = "plusieurs"; _fond(0.96, true); var v := _colonne(110, 860, 80, 40); var R: Dictionary = Reglages.v
	_txt(v, "Jouer à 2 ou 3", 76, Hud.T1); _txt(v, "Chacun chez soi, par Internet, ou tous sur la même box. À plusieurs, il y a plus d’argent, des coffres en plus, et un coffre à deux clés qu’on ne peut ouvrir qu’à deux.", 24, Hud.T3, Color(Hud.IVOIRE, 0.88), 820)
	if mot: _txt(v, mot, 25, Hud.T2, Hud.ROUGE.lightened(0.25), 820)
	_vide(v, 4); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); v.add_child(h); _txt(h, "Ton nom", 25, Hud.T2, Hud.OR).custom_minimum_size.x = 170; var nom := _champ(h, R.pseudo, "Joueur", 300); nom.max_length = 14; nom.text_changed.connect(func(t: String): R.pseudo = t.strip_edges())
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 14); v.add_child(h2); _txt(h2, "Personnage", 25, Hud.T2, Hud.OR).custom_minimum_size.x = 170; _bouton(h2, "Mon personnage" if Allure.modele() else "Créer mon personnage", func(): personnage(plusieurs, plusieurs), 24); _vide(v, 8)
	_txt(v, "Tu invites", 28, Hud.T4, Hud.OR); var g = Sauvegarde.en_gang(); var b: Button; if g != null: b = _bouton(v, "Continuer la campagne du gang   (%s, le %s)" % [Campagne.gros(g.gangState.argent), Sauvegarde.date(g.meta.updatedAt)], func(): heberger("suite"), 28)
	if Sauvegarde.copie_plus_recente(): var q: Dictionary = Sauvegarde.copie(); var b2 := _bouton(v, "Reprendre celle de %s   (%s, le %s)" % [q.meta.get("host", "?"), Campagne.gros(q.gangState.argent), Sauvegarde.date(q.meta.updatedAt)], func(): heberger("copie"), 25); if b == null: b = b2
	var h4 := HBoxContainer.new(); h4.add_theme_constant_override("separation", 12); v.add_child(h4); var bn := _bouton(h4, "Nouvelle campagne du gang", func(): heberger("neuve") if g == null else _sur_neuve("neuve"), 24); if Campagne.commencee(): _bouton(h4, "Partir d’une copie de ma carrière", func(): heberger("solo") if g == null else _sur_neuve("solo"), 24)
	if FileAccess.file_exists(Sauvegarde.fichier()): _bouton(h4, "Charger le fichier partagé", func(): var w := Sauvegarde.importer(Sauvegarde.fichier()); plusieurs(w if w else "C’est chargé."), 24)
	_choix(v, [[true, "Mes amis viennent par Internet"], [false, "Même box seulement"]], R.internet, func(k): R.internet = k, 21)
	_choix(v, [["touche", "Voix : tenir N"], ["ouverte", "Voix : micro ouvert"], ["coupee", "Voix coupée"]], R.voix, func(k): R.voix = k, 21)
	_premier(b if b else bn); _txt(v, "La campagne du gang est à part : ta carrière solo ne bouge jamais. C’est l’hôte qui la garde : elle s’enregistre toute seule et vous la reprenez quand il la rouvre. Ton code s’affiche en haut de l’écran, donne-le à tes amis.", 21, Hud.T3, Color(Hud.IVOIRE, 0.7), 820); _vide(v, 8)
	_txt(v, "Tu rejoins", 28, Hud.T4, Hud.OR); var L := VBoxContainer.new(); L.add_theme_constant_override("separation", 8); v.add_child(L); var att := _txt(v, "", 22, Hud.T3, Color(Hud.IVOIRE, 0.8), 820)
	var liste := func():
		if ou != "plusieurs": return
		for c in L.get_children(): c.queue_free()
		for a in Reseau.parties: var q: Dictionary = Reseau.parties[a]; var x := _bouton(L, "Partie de %s   (%d sur 3)%s" % [q.n, q.nj, "" if q.v == Reseau.VERSION else "   autre version du jeu"], func(): aller_chez(a, att), 27); x.disabled = q.nj >= 3 or q.v != Reseau.VERSION
		if Reseau.role == "" and Reseau.passage.mode == "": att.text = "Recherche des parties ouvertes sur ton réseau…" if Reseau.parties.is_empty() else ""
	var h3 := HBoxContainer.new(); h3.add_theme_constant_override("separation", 14); v.add_child(h3); _txt(h3, "Son code", 25, Hud.T2, Hud.OR).custom_minimum_size.x = 170; var ad := _champ(h3, R.hote, "8 lettres", 300); ad.max_length = 21; _bouton(h3, "Rejoindre", func(): R.hote = ad.text.strip_edges(); aller_chez(ad.text, att), 24)
	_vide(v, 8); var re := _bouton(v, "Retour", func(): Reseau.chercher(false); Reseau.fermer(); Reglages.garder(); pause() if jeu.etat == "pause" else titre()); re.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	for q in [[Reseau.trouvees, liste], [Reseau.echec, func(w: String): if ou == "plusieurs": plusieurs(w)], [Reseau.suivi, func(t: String): if ou == "plusieurs" and is_instance_valid(att): att.text = t]]:
		for c in q[0].get_connections(): q[0].disconnect(c.callable)
		q[0].connect(q[1])
	Reseau.chercher(true); liste.call()
func aller_chez(a: String, att: Label) -> void: Reglages.garder(); att.text = "Connexion…"; Reseau.rejoindre(a)
func _sur_neuve(quoi: String) -> void:   # l'ancienne campagne part dans les copies datées
	fermer(); ou = "plusieurs"; _fond(0.96, true); var v := _colonne(110, 860, 200, 40); _txt(v, "Recommencer à zéro avec tes amis ?", 60, Hud.T1); _txt(v, "La campagne actuelle du gang est rangée dans les copies de secours. Ta carrière solo n’est pas touchée.", 25, Hud.T3, Hud.IVOIRE, 820); _vide(v, 10)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h); _bouton(h, "Oui, recommencer", func(): heberger(quoi), 30); _premier(_bouton(h, "Non", func(): plusieurs(), 30))
func heberger(quoi := "suite") -> void:
	Reglages.garder(); Reseau.chercher(false); if not Reseau.ouvrir(quoi): plusieurs("Impossible d’ouvrir la partie : le jeu est peut-être déjà ouvert deux fois sur ce PC."); return
	if not Campagne.commencee(): Campagne.lancer()
	jeu.voyage.emit("planque", "planque", {})   # même depuis le QG : c'est celui du gang qu'il faut montrer
func _champ(p: Node, t: String, vide: String, w: float) -> LineEdit:
	var e := LineEdit.new(); e.text = t; e.placeholder_text = vide; e.custom_minimum_size.x = w; e.add_theme_font_size_override("font_size", 25); var s := StyleBoxFlat.new(); s.bg_color = Color(1, 0.95, 0.85, 0.10); s.set_content_margin_all(9); s.content_margin_left = 16; e.add_theme_stylebox_override("normal", s); p.add_child(e); return e

# ───── réglages, commandes, crédits
func reglages(retour: Callable, onglet := "image") -> void:
	fermer(); ou = "reglages"; var e := EcranReglages.new(jeu.sons, jeu.etat == "titre" or jeu.s is Repaire); e.onglet = onglet; racine.add_child(e); e.ferme.connect(retour)
func credits() -> void:
	fermer(); ou = "credits"; _fond(0.96); var v := _colonne(110, 1500, 80, 40); _txt(v, "Crédits", 76, Hud.T1); var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(sc); var f := "res://data/credits.txt"; _txt(sc, FileAccess.get_file_as_string(f) if FileAccess.file_exists(f) else "", 21, Hud.T3, Color(Hud.IVOIRE, 0.9), 1460); var b := _bouton(v, "Retour", titre); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; _premier(b)

# ───── pause
func pause() -> void:
	fermer(); ou = "pause"; var cs: bool = jeu.s is Casse; var qg: bool = jeu.s is Repaire; var S: Dictionary = jeu.S
	var x := "La partie continue pendant que ce menu est ouvert." if Reseau.actif() else (("Si tu pars maintenant, tu perds ce que tu portes." if S.masque else "Personne ne t’a vu : tu peux repartir sans risque.") if cs else "Partie enregistrée.")
	var p := EcranPause.new(jeu.sons, x); var L := [["Reprendre", func(): jeu.pause(false), true]]
	if qg: L.append(["Le plan du prochain coup", func(): jeu.pause(false); jeu.bureau("plan")]); L.append(["Les affaires", func(): jeu.pause(false); jeu.bureau("affaires")])
	elif not cs: L.append(["Le plan de la banque", func(): jeu.pause(false); jeu.plan(true)])
	L.append(["Réglages", func(): reglages(pause)]); L.append(["Changer les touches", func(): reglages(pause, "touches")])
	if Reseau.role == "hote": L.append(["Sauvegarder la campagne", EcranPause.sauver])
	if qg and (Reseau.role != "invite" or Reseau.droit > 0): L.append(["Mode menu  (F10)", func(): jeu.pause(false); PanneauHote.montrer(true)])
	if qg and not Reseau.actif(): L.append(["Jouer avec des amis", func(): get_tree().paused = false; plusieurs()])
	if qg and Reseau.role != "invite": L.append(["Finir la soirée", func(): jeu.pause(false); jeu.finir_soiree()])
	if cs and not Reseau.a_plusieurs(): L.append(["Abandonner, rentrer au QG", func(): get_tree().paused = false; jeu.s.finir("arrete" if S.masque else "rate", "Tu as abandonné en plein casse." if S.masque else "Tu as préféré repartir."); jeu.rentrer(jeu.s.resultat())])
	if cs and Reseau.role == "hote" and Reseau.a_plusieurs(): L.append(["Abandonner : tout le monde rentre", func(): jeu.pause(false); jeu.s.finir("arrete" if S.masque else "rate", "Le coup est abandonné.")])
	L.append(["Quitter la partie de mes amis" if Reseau.role == "invite" else ("Fermer la partie, revenir au titre" if Reseau.actif() else "Revenir au titre"), func(): jeu.garder(); Reseau.fermer(); jeu.vers_titre()])
	p.L = L; var C: Dictionary = Campagne.C
	if qg: p.infos = [["Au coffre", Campagne.gros(C.argent)], ["Niveau du gang", str(Progression.palier() + 1)], ["Prochain coup", Campagne.LIEUX[C.cible].n if C.cible in Campagne.LIEUX else "À choisir"]]
	elif cs: p.infos = [["Dans ton sac", Campagne.gros(jeu.s.valeur_sac())], ["Coffres ouverts", "%d sur %d" % [S.surs.filter(func(q): return q.s == 2).size(), S.surs.size()]], ["Police", "En route" if S.get("alarme", false) else "Pas prévenue"]]
	if qg and Conseils.maintenant(): var q: Array = Conseils.E[Conseils.maintenant()]; p.but = [q[0], q[1]]
	racine.add_child(p); if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES: p.loin()

# ───── plan tactique
func plan(s: Braquage, niveau := -1) -> void:
	fermer(); ou = "plan"; _fond(0.9); var S := s.S; var P := Plan.new(); P.s = s; P.lv = niveau if niveau >= 0 else (0 if S.pl.y < -2 else (2 if S.pl.y > 3 else 1)); racine.add_child(P); P.anchor_right = 1; P.anchor_bottom = 1; P.offset_left = 60; P.offset_top = 150; P.offset_right = -760; P.offset_bottom = -50
	var h := HBoxContainer.new(); h.position = Vector2(60, 50); h.add_theme_constant_override("separation", 26); racine.add_child(h); _txt(h, "Le plan", 60, Hud.T1); var hh := HBoxContainer.new(); hh.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(hh); _choix(hh, [[0, "Sous-sol"], [1, "Rez-de-chaussée"], [2, "Étage"]], P.lv, func(k): P.lv = k); hh.get_child(0).custom_minimum_size.x = 480
	var sc := ScrollContainer.new(); racine.add_child(sc); sc.anchor_left = 1; sc.anchor_right = 1; sc.anchor_bottom = 1; sc.offset_left = -720; sc.offset_right = -50; sc.offset_top = 50; sc.offset_bottom = -40; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); v.custom_minimum_size.x = 650; sc.add_child(v); var refaire := func(): plan(s, P.lv)
	_txt(v, "La Troupe", 26, Hud.T2, Hud.OR); var J := Donnees.JOBS.keys().filter(func(k): return k != "tunnel" or (S.act >= 3 and S.tunnel < 1))
	for c in S.crew:
		var l := HBoxContainer.new(); l.add_theme_constant_override("separation", 12); v.add_child(l); var n := _txt(l, c.n, 25, Hud.T2, Hud.IVOIRE if c.st in ["ok", "distance"] else Hud.ROUGE); n.custom_minimum_size.x = 160
		var e := _txt(l, "Moral %d · Fatigue %d" % [c.moral, c.fat] if c.st == "ok" else {"down": "À terre", "mort": "Mort", "capture": "Capturé", "distance": "Au QG"}[c.st], 19, Hud.T3, Color(Hud.IVOIRE, 0.72)); e.custom_minimum_size.x = 180; e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if c.st != "ok": continue
		var o := OptionButton.new(); o.custom_minimum_size.x = 280; o.add_theme_font_size_override("font_size", 21); l.add_child(o)
		for i in J.size(): o.add_item(Donnees.JOBS[J[i]].n + ("  ★" if J[i] in Donnees.SPEC.get(c.id, [c.job]) else "")); o.set_item_tooltip(i, Donnees.JOBS[J[i]].d); if J[i] == c.job: o.select(i)
		o.item_selected.connect(func(i: int): Reseau.agir(s, "poste", [c.id, J[i]]); jeu.sons.jouer("clic"))
	_txt(v, "★ son métier. Hors de son métier, un équipier travaille moins vite.", 18, Hud.T3, Color(Hud.IVOIRE, 0.65))
	_txt(v, "Régime des perceuses", 26, Hud.T2, Hud.OR); _choix(v, [["doux", "Doux"], ["normal", "Normal"], ["force", "Forcé (chauffe)"]], S.mode, func(k): Reseau.agir(s, "regime", [k]), 21)
	_txt(v, "Coffres en priorité", 26, Hud.T2, Hud.OR); _choix(v, [["proche", "Au plus près"], ["std", "Les petits"], ["or", "L’or d’abord"]], S.prio, func(k): Reseau.agir(s, "priorite", [k]), 21)
	if S.act >= 3:
		_txt(v, "Sortie" + ("" if S.act >= 5 else " : la choisir lance le dernier acte"), 26, Hud.T2, Hud.OR)
		for k in Donnees.EXITS: var w := s.sortie_bloquee(k); var x: Dictionary = Donnees.EXITS[k]; var b := _bouton(v, x.n + "\n" + (x.d if w == "" else w), func(): Reseau.agir(s, "choisir_sortie", [k]); jeu._apres(0.25, refaire), 20); b.disabled = w != ""; b.toggle_mode = true; b.set_pressed_no_signal(S.exit == k)
		if S.exit != "": var b := _bouton(v, "Troupe rappelée" if S.rappel else "Rappeler toute la Troupe à la sortie", func(): Reseau.agir(s, "rappeler"); jeu._apres(0.25, refaire), 25); b.disabled = S.rappel
	_bouton(v, "Fermer le plan  (Tab)", func(): jeu.plan(false), 25)

# ───── fin
func fin(S: Dictionary, r: Dictionary) -> void:
	fermer(); ou = "fin"; _fond(0.0); var fd: TextureRect = racine.get_child(0); fd.modulate.a = 1; var nuit := ColorRect.new(); nuit.color = Color(0.030, 0.031, 0.034, 0.0); racine.add_child(nuit); nuit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); create_tween().tween_property(nuit, "color:a", 0.9, 1.4)
	var f: Dictionary = S.fin; var q: Dictionary = Donnees.FINS.get(f.f, {"n": "Coup abandonné", "s": f.why, "e": "La Troupe rentre au QG. La banque sera encore là demain."}); var bad: bool = f.f in Braquage.PERDUES; var v := _colonne(150, 1100, 90, 40); v.modulate.a = 0; create_tween().tween_property(v, "modulate:a", 1.0, 1.6).set_delay(0.8)
	_txt(v, q.s, 32, Hud.T4, Hud.OR); _txt(v, q.n, 130, Hud.T1, Hud.ROUGE if bad else Hud.IVOIRE); _txt(v, f.why, 28, Hud.T2, Color(Hud.IVOIRE, 0.9), 1000); _vide(v, 10)
	var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 40); g.add_theme_constant_override("v_separation", 12); v.add_child(g); var n: int = S.crew.filter(func(c): return c.st in ["ok", "distance"]).size() + 1
	var L := [["Butin sorti", Braquage.nb(f.m) + " M€"], ["Par personne", Braquage.nb(f.m / f.libres) + " M€" if f.libres and f.m else "Rien"], ["La Troupe", "Tous morts" if f.f == "carnage" else ("Arrêtée" if f.f == "echec" else "%d sur %d libres" % [n, S.crew.size() + 1])], ["Coffres ouverts", "%d / 60" % S.ouverts], ["Otages libérés", str(S.stat.liberes)], ["Morts", str(S.morts.otages + S.morts.police + S.morts.equipe)], ["Assauts repoussés", str(S.vague)], ["Durée", Hud.mmss(f.t)]]
	for x in L: var c := VBoxContainer.new(); c.custom_minimum_size.x = 220; g.add_child(c); _txt(c, x[1], 40, Hud.T1); _txt(c, x[0], 21, Hud.T3, Color(Hud.IVOIRE, 0.7))
	if r.bat: _txt(v, "Nouveau record pour cette difficulté : avant, %s M€." % Braquage.nb(r.avant), 24, Hud.T2, Hud.OR)
	_vide(v, 8); _txt(v, q.e, 30, Hud.T4, Hud.IVOIRE, 980); _vide(v, 12); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h);
	if jeu.S.opt.get("camp", false): _premier(_bouton(h, "Rentrer au QG", func(): jeu.rentrer(jeu.s.resultat()), 32))
	else: _premier(_bouton(h, "Refaire le braquage", prepare2, 30)); _bouton(h, "Revenir au titre", jeu.vers_titre, 30)
	; _txt(v, "Fins vues : %d / 7" % r.fins, 21, Hud.T3, Color(Hud.IVOIRE, 0.65))
func prepare2() -> void: jeu.voyage.emit("banque", "banque", {"opt": jeu.S.opt})
