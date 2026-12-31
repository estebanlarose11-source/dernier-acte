extends CanvasLayer
## Le « mode menu » (touche F10, ou menu Échap) : une colonne à gauche, comme à l'époque des salons en ligne sur console. Le jeu continue derrière : on marche, on conduit, on tire pendant qu'on choisit.
## Flèches : bouger et régler ; Entrée : choisir ; Retour : page d'avant ; F10 : fermer. Manette : croix, A, B. Molette et clic marchent aussi quand la souris est libre. Ce que fait chaque ligne est dans Triche. À plusieurs, un ami a aussi le sien : un cadenas marque ce que l'hôte ne lui a pas permis.
const LARGE := 400.0
const LIGNE := 37.0
const VUES := 11
const COULEURS := [["Rubis", Color("e8233f"), Color("5a0716")], ["Océan", Color("1f9bff"), Color("07264f")], ["Poison", Color("4be36a"), Color("0b3d1c")], ["Or", Color("ffb52e"), Color("5a3205")], ["Violet", Color("a64dff"), Color("2b0b57")], ["Nacre", Color("f2f2f2"), Color("3a3a40")]]
var ec: Control
var mot := ""                    # ce que répond la dernière ligne choisie
var _tm := 0.0
var pile := ["Mode menu"]        # les pages ouvertes, la dernière est à l'écran
var sur := {}                    # page -> ligne où l'on était
var L := []
var _t := 0.0
var _y := 0.0                    # la barre glisse d'une ligne à l'autre
var _o := 0.0                    # ouverture
var _haut := 0.0
var _rep := 0.0
var _tenu := 0
func _ready() -> void:
	layer = 20; process_mode = PROCESS_MODE_ALWAYS; visible = false; ec = Control.new(); ec.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(ec); ec.draw.connect(_dessine)
func page() -> String: return pile[-1]
func ici() -> int:
	var i := clampi(int(sur.get(page(), 0)), 0, maxi(0, L.size() - 1)); if L and L[i][1] == "-": i = _autre(i, 1)
	return i
func _autre(i: int, s: int) -> int:   # la ligne suivante, sans s'arrêter sur un titre
	for z in L.size(): i = posmod(i + s, L.size()); if L[i][1] != "-": break
	return i
## l'hôte a répondu : un mot, et parfois « fais-le chez toi »
func reponse(t: String, ordre: String) -> void: _dire(Triche.faire(ordre, ville(), true) if ordre and Triche.genre(ordre) == "permis" else t); if visible: _relire()
func droit_change() -> void:
	if Reseau.droit <= 0:
		montrer(false); Triche.invincible = false; Triche.paix = false; Triche.balles = false; Triche.vite = false; var v := ville(); if v: v.bazar.normal()
	elif visible: _relire()
func montrer(o: bool) -> void:
	if o and Reseau.role == "invite" and Reseau.droit <= 0: Reseau.mot("L’hôte a fermé le mode menu pour toi", "warn"); return
	if o == visible: return
	if o: Hud.polices(); mot = ""; _o = 0.0; _relire(); _y = ici() * LIGNE; _son("ok")
	visible = o
func montrer_page(p: String) -> void: pile = ["Mode menu"] if p == "Mode menu" else ["Mode menu", p]; mot = ""; _relire()
func _relire() -> void: L = Triche.liste(page(), ville()); _defile()
func _defile() -> void: _haut = clampf(ici() - VUES + 1, 0, maxf(0, L.size() - VUES)) if ici() >= int(_haut) + VUES else minf(_haut, float(ici())); _haut = clampf(_haut, 0, maxf(0, L.size() - VUES))
func ville() -> JeuVille: return Bazar.ici if is_instance_valid(Bazar.ici) and Bazar.ici.is_inside_tree() else null
func _son(k: String) -> void: var v := ville(); if v: v.sons.jouer(k, null, -6.0)
func faire(k: String) -> String: return Triche.faire(k, ville())
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F10: montrer(not visible); get_viewport().set_input_as_handled(); return
	if not visible: return
	var g := 0      # 1 haut, 2 bas, 3 gauche, 4 droite, 5 choisir, 6 retour
	if e is InputEventKey: g = {KEY_UP: 1, KEY_DOWN: 2, KEY_LEFT: 3, KEY_RIGHT: 4, KEY_ENTER: 5, KEY_KP_ENTER: 5, KEY_BACKSPACE: 6, KEY_ESCAPE: 6, KEY_KP_8: 1, KEY_KP_2: 2, KEY_KP_4: 3, KEY_KP_6: 4, KEY_KP_5: 5, KEY_KP_0: 6}.get(e.physical_keycode, 0)
	elif e is InputEventJoypadButton: g = {JOY_BUTTON_DPAD_UP: 1, JOY_BUTTON_DPAD_DOWN: 2, JOY_BUTTON_DPAD_LEFT: 3, JOY_BUTTON_DPAD_RIGHT: 4, JOY_BUTTON_A: 5, JOY_BUTTON_B: 6}.get(e.button_index, 0)
	elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: g = 1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 2
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		var i := _sous(ec.get_local_mouse_position()); if i < 0: return
		if e.pressed and L[i][1] != "-": sur[page()] = i; choisir()
		get_viewport().set_input_as_handled(); return
	if g == 0: return
	get_viewport().set_input_as_handled(); if e is InputEventKey and e.echo: return
	if e.pressed: _tenu = g if g < 5 and not e is InputEventMouseButton else 0; _rep = 0.38; _geste(g)
	elif g == _tenu: _tenu = 0
func _geste(g: int) -> void:
	match g:
		1, 2: if L: sur[page()] = _autre(ici(), 1 if g == 2 else -1); _relire(); _son("clic")
		3, 4: _regler(-1 if g == 3 else 1)
		5: choisir()
		6:
			if pile.size() > 1: pile.pop_back(); mot = ""; _relire(); _y = ici() * LIGNE; _son("clic")
			else: montrer(false)
func _sous(p: Vector2) -> int: var o := _origine(); var i := floori((p.y - o.y) / LIGNE) + int(_haut); return i if p.x > o.x and p.x < o.x + LARGE and p.y > o.y and i < mini(L.size(), int(_haut) + VUES) else -1
func _regler(s: int) -> void:   # gauche et droite : un cran, sans quitter la ligne
	if L.is_empty(): return
	var k: String = L[ici()][1]
	if k.begins_with("c:"): _dire(faire(k + (":-" if s < 0 else ":+")))
	elif k.begins_with("droit:"): _dire(faire(k + (":-" if s < 0 else ":+")))
	elif k == "etoiles": _dire(faire("etoiles:" + ("-" if s < 0 else "+")))
	elif k == "couleur": _couleur(s)
	elif k.begins_with("o:") or k.begins_with("pouvoir:"): _dire(faire(k))
	else: return
	_son("clic")
func choisir() -> void:
	if L.is_empty(): return
	var k: String = L[ici()][1]; _son("clic")
	if k.begins_with("page:"): pile.append(k.trim_prefix("page:")); mot = ""; _relire(); _y = ici() * LIGNE; return
	if k == "couleur": _couleur(1); return
	if k == "etoiles": k = "etoiles:+"
	_dire(faire(k)); if visible: _relire()
func _dire(t: String) -> void: mot = t; _tm = 5.0
func _couleur(s: int) -> void: Reglages.v.menu_c = posmod(int(Reglages.v.get("menu_c", 0)) + s, COULEURS.size()); Reglages.garder()
func _process(dt: float) -> void:
	if not visible: return
	dt = dt / maxf(0.1, Engine.time_scale); _t += dt; _o = minf(1.0, _o + dt * 6.0); _tm = maxf(0.0, _tm - dt); if _tm <= 0.0: mot = ""
	if _tenu: _rep -= dt; if _rep <= 0.0: _rep = 0.09; _geste(_tenu)
	_y = lerpf(_y, ici() * LIGNE, 1 - exp(-dt * 26.0)); ec.queue_redraw()
func _origine() -> Vector2: return Vector2(44.0 - (1.0 - smoothstep(0, 1, _o)) * (LARGE + 60.0), 44.0 + 112.0 + 34.0)
func _bande(R: Rect2, a: Color, b: Color) -> void: ec.draw_polygon([R.position, Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y)], [a, b, b, a])
func _dessine() -> void:
	var T: Array = COULEURS[clampi(int(Reglages.v.get("menu_c", 0)), 0, COULEURS.size() - 1)]; var vif: Color = T[1]; var nuit: Color = T[2]; var o := _origine(); var x := o.x; var v := ville(); var clair := vif.get_luminance() > 0.72
	# l'enseigne : un dégradé, un éclat qui passe, le nom penché
	var H := Rect2(x, o.y - 146.0, LARGE, 112.0); ec.draw_polygon([H.position, Vector2(H.end.x, H.position.y), H.end, Vector2(H.position.x, H.end.y)], [vif, nuit.lerp(vif, 0.35), nuit, nuit.darkened(0.4)])
	for i in 7: var u := fposmod(_t * 0.06 + i * 0.143, 1.0); var px := x + u * (LARGE + 90.0) - 60.0; var a := maxf(x, px); var b := minf(H.end.x, px + 26.0); if b > a: ec.draw_polygon([Vector2(minf(a + 30, H.end.x), H.position.y), Vector2(minf(b + 30, H.end.x), H.position.y), Vector2(b, H.end.y), Vector2(a, H.end.y)], [Color(1, 1, 1, 0.07)])
	var ec_ := fposmod(_t * 0.35, 2.2); if ec_ < 1.0: var px := x + ec_ * (LARGE - 60.0); ec.draw_polygon([Vector2(px + 26, H.position.y), Vector2(px + 60, H.position.y), Vector2(px + 34, H.end.y), Vector2(px, H.end.y)], [Color(1, 1, 1, 0.22 * sin(ec_ * PI))])
	ec.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2(H.position.x + 34, H.position.y + 74))); for d in [Vector2(4, 4), Vector2.ZERO]: ec.draw_string(Hud.T1, d, "BREAKOUT", HORIZONTAL_ALIGNMENT_LEFT, -1, 74, Color(0, 0, 0, 0.45) if d else Color.WHITE)
	ec.draw_string(Hud.T2, Vector2(6, 25), "MODE MENU", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1, 1, 1, 0.85)); ec.draw_set_transform_matrix(Transform2D.IDENTITY)
	# la page et où l'on en est
	ec.draw_rect(Rect2(x, o.y - 34, LARGE, 34), Color(0, 0, 0, 0.94)); var ti: String = page(); if ti.begins_with("ami ") and v: ti = v.coop.nom(int(ti.get_slice(" ", 1)))
	ec.draw_string(Hud.T2, Vector2(x + 14, o.y - 11), ti.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 260, 18, vif.lightened(0.25)); ec.draw_string(Hud.T2, Vector2(x, o.y - 11), "%d / %d" % [ici() + 1 if L else 0, L.size()], HORIZONTAL_ALIGNMENT_RIGHT, LARGE - 14, 18, vif.lightened(0.25))
	var n := mini(VUES, L.size()); var h := int(_haut); _bande(Rect2(x, o.y, LARGE, n * LIGNE), Color(0, 0, 0, 0.84), Color(0, 0, 0, 0.66))
	var yb := clampf(_y - h * LIGNE, 0, maxf(0, (n - 1) * LIGNE)); _bande(Rect2(x, o.y + yb, LARGE, LIGNE), vif, vif.lerp(nuit, 0.45)); ec.draw_rect(Rect2(x, o.y + yb, 4, LIGNE), Color.WHITE)
	for i in n:
		var q: Array = L[h + i]; var y := o.y + i * LIGNE; var ch := h + i == ici(); var c := (Color(0.05, 0.05, 0.06) if clair else Color.WHITE) if ch else Color(1, 1, 1, 0.88); var ty := y + 25.0; if q[1] != "-": ec.draw_string(Hud.T2, Vector2(x + 16, ty), q[0], HORIZONTAL_ALIGNMENT_LEFT, LARGE - 130 if _reglable(q[1]) else LARGE - 40, 20, c)
		if q[1] == "-": ec.draw_rect(Rect2(x, y, LARGE, LIGNE), Color(0, 0, 0, 0.45)); ec.draw_string(Hud.T2, Vector2(x + 16, y + 26), str(q[0]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, LARGE - 40, 15, vif.lightened(0.3)); ec.draw_line(Vector2(x + 16, y + 32), Vector2(x + LARGE - 16, y + 32), Color(vif, 0.55), 1.0); continue
		var k: String = q[1]
		if not Triche.permis(k): _cadenas(Vector2(x + LARGE - 27, y + 19), Color(c, 0.6)); continue
		var e: Variant = Triche.etat(k, v)
		if e is bool:
			var B := Rect2(x + LARGE - 38, y + 9, 20, 20); ec.draw_rect(B, Color(0, 0, 0, 0.55)); ec.draw_rect(B, Color(c, 0.8), false, 1.5); if e: ec.draw_polyline([B.position + Vector2(4, 10), B.position + Vector2(8.5, 15), B.position + Vector2(16, 5)], Color("6bff8c"), 3.0, true)
		elif e is String: ec.draw_string(Hud.T2, Vector2(x, ty), ("‹  %s  ›" if ch else "%s") % e, HORIZONTAL_ALIGNMENT_RIGHT, LARGE - 16, 19, c)
		elif k == "couleur": ec.draw_string(Hud.T2, Vector2(x, ty), ("‹  %s  ›" if ch else "%s") % T[0], HORIZONTAL_ALIGNMENT_RIGHT, LARGE - 16, 19, c)
		elif k.begins_with("page:"): var m := Vector2(x + LARGE - 24, y + LIGNE / 2); ec.draw_polyline([m + Vector2(-3, -6), m + Vector2(3, 0), m + Vector2(-3, 6)], c, 2.0, true)
	# le pied : les flèches, puis l'explication
	var yf := o.y + n * LIGNE; ec.draw_rect(Rect2(x, yf + 2, LARGE, 28), Color(0, 0, 0, 0.94)); var m := Vector2(x + LARGE / 2, yf + 16); for s in [-1, 1]: ec.draw_polygon([m + Vector2(-6, s * 3), m + Vector2(6, s * 3), m + Vector2(0, s * 9)], [vif.lightened(0.3) if L.size() > n else Color(1, 1, 1, 0.25)])
	ec.draw_string(Hud.T2, Vector2(x + 14, yf + 22), Campagne.gros(Campagne.C.argent), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.8))
	ec.draw_string(Hud.T3, Vector2(x, yf + 22), "Entrée   Retour   F10", HORIZONTAL_ALIGNMENT_RIGHT, LARGE - 14, 14, Color(1, 1, 1, 0.55))
	var x2: String = mot if mot else (str(L[ici()][2]) if L and L[ici()].size() > 2 else "")
	if x2: var z := Hud.T3.get_multiline_string_size(x2, HORIZONTAL_ALIGNMENT_LEFT, LARGE - 28, 18).y; ec.draw_rect(Rect2(x, yf + 36, LARGE, z + 18), Color(0, 0, 0, 0.84)); ec.draw_rect(Rect2(x, yf + 36, LARGE, 2), vif); ec.draw_multiline_string(Hud.T3, Vector2(x + 14, yf + 60), x2, HORIZONTAL_ALIGNMENT_LEFT, LARGE - 28, 18, -1, Color("9dffb0") if mot else Color(1, 1, 1, 0.9))
func _cadenas(p: Vector2, c: Color) -> void: ec.draw_rect(Rect2(p.x - 7, p.y - 1, 14, 10), c); ec.draw_arc(p + Vector2(0, -2), 4.5, PI, TAU, 10, c, 2.0, true)
func _reglable(k: String) -> bool: return k.begins_with("c:") or k.begins_with("droit:") or k in ["etoiles", "couleur"]
