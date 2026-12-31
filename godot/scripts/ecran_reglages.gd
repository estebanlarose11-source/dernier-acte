class_name EcranReglages extends Control
## Les réglages, les mêmes partout (titre, braquage, ville) : quatre onglets, chaque ligne dit à quoi elle sert. Tout s'applique tout de suite.
signal ferme
const ON := [["image", "Image"], ["son", "Son"], ["touches", "Commandes"], ["jeu", "Jeu"]]
var onglet := "image"
var sons: Sons
var diff := false                  # la difficulté ne se change qu'au titre ou au QG
var _v: VBoxContainer
var _dit: Label
var _attend := 0                   # la touche d'origine qu'on est en train de changer
var _bout: Button
func _init(s: Sons = null, d := false) -> void: sons = s; diff = d; process_mode = PROCESS_MODE_ALWAYS
func _ready() -> void:
	Hud.polices(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; var t := Theme.new(); t.default_font = Hud.T3; t.default_font_size = 23; Menus.styles(t); theme = t
	var f := ColorRect.new(); f.color = Color(0.040, 0.041, 0.045, 0.96); add_child(f); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _page()
func _t(p: Node, x: String, z := 23, f: Font = null, c := Hud.IVOIRE, w := 0.0) -> Label:
	var l := Label.new(); l.text = x; l.add_theme_font_override("font", f if f else Hud.T3); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; if w > 0: l.custom_minimum_size.x = w; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l); return l
func _b(p: Node, x: String, f: Callable, z := 23) -> Button: var b := Button.new(); b.text = x; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", z); p.add_child(b); b.pressed.connect(func(): if sons: sons.jouer("clic"); f.call()); return b
func _page() -> void:
	for c in get_children(): if c is not ColorRect: remove_child(c); c.queue_free()
	_attend = 0; var g := VBoxContainer.new(); add_child(g); g.add_theme_constant_override("separation", 10); g.position = Vector2(90, 70); g.custom_minimum_size.x = 330; _t(g, "RÉGLAGES", 78, Hud.T1); var ec := Control.new(); ec.custom_minimum_size.y = 24; g.add_child(ec)
	for q in ON: var b := _b(g, q[1], func(): onglet = q[0]; _page(), 28); Menus.libre(b, 36); b.toggle_mode = true; b.set_pressed_no_signal(onglet == q[0]); if onglet == q[0]: b.grab_focus.call_deferred()
	var e2 := Control.new(); e2.custom_minimum_size.y = 40; g.add_child(e2); var re := _b(g, "Revenir", fermer, 25); re.alignment = HORIZONTAL_ALIGNMENT_LEFT; Images.avec_touche(re, "Échap")
	_dit = _t(g, "", 20, Hud.T4, Hud.OR, 320)
	var sc := ScrollContainer.new(); add_child(sc); sc.set_anchors_and_offsets_preset(PRESET_FULL_RECT); sc.offset_left = 480; sc.offset_top = 80; sc.offset_right = -70; sc.offset_bottom = -50; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.follow_focus = true
	_v = VBoxContainer.new(); _v.size_flags_horizontal = SIZE_EXPAND_FILL; _v.add_theme_constant_override("separation", 8); sc.add_child(_v); call("_" + onglet)
func _exit_tree() -> void: Reglages.garder.call_deferred()   # les curseurs aussi, même si on quitte sans « Revenir »
func fermer() -> void: ferme.emit()
func _titre(x: String) -> void: var e := Control.new(); e.custom_minimum_size.y = 8; _v.add_child(e); _t(_v, x, 27, Hud.T2, Hud.OR)
func _ligne(n: String, d: String) -> HBoxContainer:
	var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", Menus.carte(Color(0.08, 0.12, 0.17, 0.85), Color(1, 1, 1, 0.06), 20, 9)); _v.add_child(a); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); a.add_child(h)
	var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 0); c.size_flags_horizontal = SIZE_EXPAND_FILL; c.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(c); _t(c, n, 24, Hud.T2); if d: _t(c, d, 18, Hud.T3, Color(Hud.IVOIRE, 0.62))
	return h
func _choix(n: String, d: String, k: String, O: Array, apres := Callable()) -> void:
	var h := _ligne(n, d); var B := []
	for o in O:
		var b := _b(h, o[1], _mis.bind(k, o[0], apres), 21)
		b.toggle_mode = true; b.set_pressed_no_signal(Reglages.v[k] == o[0]); b.size_flags_vertical = SIZE_SHRINK_CENTER; B.append(b); b.pressed.connect(func(): for i in B.size(): B[i].set_pressed_no_signal(O[i][0] == Reglages.v[k]))
func _mis(k: String, x, apres: Callable) -> void:
	Reglages.v[k] = x; Reglages.garder(); if apres.is_valid(): apres.call()
func _curseur(n: String, d: String, k: String, a: float, z: float, u := "%", apres := Callable()) -> void:
	var h := _ligne(n, d); var c := HSlider.new(); c.min_value = a; c.max_value = z; c.step = 1.0 if u == "°" else 0.05; c.value = Reglages.v[k]; c.custom_minimum_size = Vector2(330, 40); c.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(c)
	var f := func(x: float) -> String: return "%d°" % roundi(x) if u == "°" else "%d %%" % roundi(x * 100)
	var l := _t(h, f.call(c.value), 24, Hud.T2, Hud.OR); l.custom_minimum_size.x = 84; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	c.value_changed.connect(func(x: float): Reglages.v[k] = x; l.text = f.call(x); Reglages.change.emit(); if apres.is_valid(): apres.call())
func _image() -> void:
	_titre("Qualité"); _choix("Qualité de l’image", "Du plus léger au plus beau. F4 en jeu passe au suivant. Les passants et les décors suivent au prochain lieu", "q", range(4).map(func(i): return [i, Graphismes.P[i].nom])); _t(_v, "      Conseillé pour ta carte graphique : %s" % Reglages.NOMS[Reglages.auto()], 19, Hud.T4, Hud.OR)
	_choix("Fluidité automatique", "Baisse un peu les effets quand le jeu ralentit, puis les remet", "fluide", [[true, "Oui"], [false, "Non"]]); _choix("Images par seconde", "Limiter fait moins chauffer l’ordinateur", "limite", [[0, "Sans limite"], [30, "30"], [60, "60"], [120, "120"]]); _choix("Synchronisation verticale", "Évite que l’image se coupe en deux quand on tourne", "vsync", [[true, "Oui"], [false, "Non"]])
	_choix("Lissage des bords", "MSAA 4x : à partir du profil Élevé", "lissage", range(2).map(func(i): return [i, Graphismes.LISSAGE[i]]))
	_choix("Lumière indirecte en direct", "Dehors, en Ultra seulement (SDFGI). À couper si la ville te paraît trop sombre ou trop lente", "gi", [[true, "Oui"], [false, "Non"]])
	_titre("Affichage"); _choix("Écran", "", "plein", [[true, "Plein écran"], [false, "Fenêtre"]], Reglages.fenetre); _curseur("Luminosité", "Monte-la si les intérieurs te paraissent trop sombres", "lumiere", 0.7, 1.5); _curseur("Champ de vision", "Plus grand : on voit plus large", "fov", 60, 105, "°"); _curseur("Flou de mouvement", "Éteint d’origine", "flou_mvt", 0.0, 1.0); _curseur("Secousses de la caméra", "Chocs, tirs, explosions", "secousses", 0.0, 1.0); _choix("Visions des champignons", "Plus douces si les images qui bougent te gênent", "visions_douces", [[false, "Normales"], [true, "Douces"]])
	_choix("Afficher les images par seconde", "Avec le profil et la mémoire utilisée. F3 en jeu", "ips", [[true, "Oui"], [false, "Non"]])
func _son() -> void:
	_titre("Volume"); var r := func(): if sons: sons.regler()
	_curseur("Volume général", "", "general", 0.0, 1.0, "%", r); _curseur("Musique", "", "musique", 0.0, 1.0, "%", r); _curseur("Bruits", "Moteurs, tirs, pas, ville", "sons", 0.0, 1.0, "%", r); _curseur("Voix", "Ce que disent les personnages", "voix_v", 0.0, 1.0, "%", r)
	_titre("Avec tes amis"); _choix("Ton micro", "La voix porte autour de toi, comme dans la rue", "voix", [["touche", "Tenir %s" % Touches.nom(KEY_N)], ["ouverte", "Toujours ouvert"], ["coupee", "Coupé"]])
func _jeu() -> void:
	_titre("Aides"); _choix("Le guide", "En haut à gauche : quoi faire, comment, et où aller pour gagner de l’argent", "guide", [[true, "Oui"], [false, "Non"]])
	if diff: _titre("Difficulté des braquages"); _choix("Difficulté", "Vitesse de la police, dégâts reçus", "diff", [["facile", "Facile"], ["normal", "Normal"], ["dur", "Difficile"]])
	_titre("À plusieurs"); _choix("Ouvrir par Internet", "Un code de 8 lettres pour les amis qui sont chez eux", "internet", [[true, "Oui"], [false, "Même box seulement"]])
func _touches() -> void:
	_titre("Souris"); _curseur("Vitesse de la souris", "", "souris", 0.2, 3.0); _curseur("Vitesse quand tu vises", "", "souris_vise", 0.3, 1.5); _choix("Haut et bas inversés", "", "inverse", [[false, "Non"], [true, "Oui"]])
	_t(_v, "Clic gauche : tirer ou frapper.   Clic droit : viser ou parer.   Molette : changer d’arme.   Une manette Xbox ou PlayStation marche aussi.", 19, Hud.T3, Color(Hud.IVOIRE, 0.7))
	for g in Touches.L:
		_titre(g[0]); var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 12); gr.add_theme_constant_override("v_separation", 8); _v.add_child(gr); var garde := _v
		for q in g[1]:
			var c := VBoxContainer.new(); c.size_flags_horizontal = SIZE_EXPAND_FILL; gr.add_child(c); _v = c; var h := _ligne(q[1], ""); _v = garde
			var b := _b(h, Touches.nom(q[0]), func(): pass, 24); b.custom_minimum_size = Vector2(150, 46); b.set_meta("k", q[0]); if Touches.choisie(q[0]) != q[0]: b.add_theme_color_override("font_color", Hud.OR)
			b.pressed.connect(func(): _demander(q[0], b))
	var z := Control.new(); z.custom_minimum_size.y = 14; _v.add_child(z); _b(_v, "Remettre les touches d’origine", func(): Touches.origine(); _page(); _dit.text = "Tout est revenu comme au début.").size_flags_horizontal = SIZE_SHRINK_BEGIN
func _demander(k: int, b: Button) -> void:
	if _attend and _bout: _bout.text = Touches.nom(_attend)
	_attend = k; _bout = b; b.text = "…"; _dit.text = "Appuie sur la nouvelle touche. Échap pour annuler."
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if e is InputEventKey and e.pressed and not e.echo:
		if _attend == 0:
			if e.physical_keycode == KEY_ESCAPE: get_viewport().set_input_as_handled(); fermer()
			return
		get_viewport().set_input_as_handled(); prendre(e.physical_keycode)
	elif _attend and e is InputEventMouseButton and e.pressed and e.button_index in [3, 8, 9]: get_viewport().set_input_as_handled(); prendre(Touches.SOURIS + e.button_index)
func prendre(p: int) -> void:
	var k := _attend; _attend = 0
	if p == KEY_ESCAPE: _bout.text = Touches.nom(k); _dit.text = ""; return
	if p in [KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F10, KEY_F11]: _bout.text = Touches.nom(k); _dit.text = "Cette touche sert déjà au jeu."; return
	var autre := Touches.donner(k, p); for b in _v.find_children("*", "Button", true, false): if b.has_meta("k"): b.text = Touches.nom(b.get_meta("k")); if Touches.choisie(b.get_meta("k")) != b.get_meta("k"): b.add_theme_color_override("font_color", Hud.OR)
	_dit.text = "C’est noté." if autre == 0 else "Elle servait déjà : les deux ont été échangées. « %s » est maintenant sur %s." % [_quoi(autre), Touches.nom(autre)]
static func _quoi(k: int) -> String:
	for g in Touches.L: for q in g[1]: if q[0] == k: return q[1]
	return ""
