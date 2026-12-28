extends CanvasLayer
## Le « mode menu » (touche F10, ou menu Échap) : argent, pouvoirs, armes, voitures, biens, lieux… Ce que chaque bouton fait est dans Triche. Jamais chez un invité.
var racine: Control
var mot: Label
var tete: Label
var _onglets: VBoxContainer
var _corps: GridContainer
var page := 0
var _souris := Input.MOUSE_MODE_VISIBLE
func _ready() -> void: layer = 20; process_mode = PROCESS_MODE_ALWAYS; visible = false
func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.physical_keycode == KEY_F10 and Reseau.role != "invite": montrer(not visible); get_viewport().set_input_as_handled()
	elif visible and e.physical_keycode == KEY_ESCAPE: montrer(false); get_viewport().set_input_as_handled()
func montrer(o: bool) -> void:
	if o == visible or o and Reseau.role == "invite": return
	if o and racine == null: _faire()
	if o: _souris = Input.mouse_mode; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; mot.text = ""; montrer_page(page)
	else: Input.mouse_mode = _souris
	visible = o
func ville() -> JeuVille:
	if Reseau.main == null or Reseau.main.boite == null: return null
	for n in Reseau.main.boite.get_children(): if n is JeuVille: return n
	return null
func _txt(p: Node, t: String, f: Font, z: int, c := Hud.IVOIRE) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); p.add_child(l); return l
func _bouton(p: Node, t: String, l: float, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.x = l; b.clip_text = true; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", 23); b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(f); p.add_child(b); return b
func _faire() -> void:
	Hud.polices(); racine = Control.new(); var th := Theme.new(); Menus.styles(th); racine.theme = th; add_child(racine); racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var o := ColorRect.new(); o.color = Color(0, 0, 0, 0.45); racine.add_child(o); o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # et rien ne traverse : ni tir, ni clic dans le jeu
	var c := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = HudVille.FOND; s.bg_color.a = 0.97; s.border_color = HudVille.BORD; s.set_border_width_all(2); s.set_corner_radius_all(10); s.set_content_margin_all(24); c.add_theme_stylebox_override("panel", s); racine.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_CENTER); c.grow_horizontal = Control.GROW_DIRECTION_BOTH; c.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); c.add_child(v); var h := HBoxContainer.new(); v.add_child(h); _txt(h, "Mode menu", Hud.T1, 46, Hud.OR).size_flags_horizontal = Control.SIZE_EXPAND_FILL; tete = _txt(h, "", Hud.T1, 34, Hud.OR)
	h = HBoxContainer.new(); h.add_theme_constant_override("separation", 22); v.add_child(h); _onglets = VBoxContainer.new(); _onglets.add_theme_constant_override("separation", 6); h.add_child(_onglets)
	for i in Triche.PAGES.size(): var b := _bouton(_onglets, Triche.PAGES[i][0], 170, func(): mot.text = ""; montrer_page(i)); b.toggle_mode = true
	var z := ScrollContainer.new(); z.custom_minimum_size = Vector2(860, 470); z.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; h.add_child(z); _corps = GridContainer.new(); _corps.columns = 2; _corps.add_theme_constant_override("h_separation", 10); _corps.add_theme_constant_override("v_separation", 8); z.add_child(_corps)
	mot = _txt(v, "", Hud.T3, 22, Color("a8d8a0")); mot.custom_minimum_size = Vector2(1050, 58); mot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_txt(v, "F10 ou Échap : fermer. L’argent et les biens restent dans ta partie ; les pouvoirs s’arrêtent quand tu fermes le jeu.", Hud.T3, 18, Color(Hud.IVOIRE, 0.6))
func montrer_page(i: int) -> void:
	page = i; tete.text = Campagne.gros(Campagne.C.argent); for n in _onglets.get_child_count(): (_onglets.get_child(n) as Button).set_pressed_no_signal(n == i)
	for q in _corps.get_children(): _corps.remove_child(q); q.queue_free()
	for q in Triche.liste(i): var b := _bouton(_corps, q[0], 415, func(): var t := faire(q[1]); mot.text = t; if visible: montrer_page(page)); if q[0].ends_with(": OUI"): b.add_theme_color_override("font_color", Color("8fd3a0"))
func faire(k: String) -> String: return Triche.faire(k, ville())
