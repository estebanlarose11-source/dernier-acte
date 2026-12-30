class_name Createur extends Control
## L'écran où l'on fabrique son personnage : à gauche les choix, à droite lui, qu'on fait tourner à la souris.
signal fini(ok: bool)
var a := ""                        # l'allure en cours
var sons: Sons
var suite := "C’est moi"
var _scene := SubViewport.new()
var _p: Perso
var _tour := 0.35
var _cam := Camera3D.new()
var _pres := 0.0                   # 0 : en pied, 1 : le visage
var _vers := 0.0
var _v: VBoxContainer
var _prise := false
var neuf := false                 # au tout début : on choisit ses premiers vêtements, ils sont à soi ; au miroir, seulement ce qu'on possède

func _init(s: Sons = null, mot := "") -> void:
	sons = s; if mot: suite = mot
	a = Allure.moi() if Allure.modele() else Allure.TETES[Reglages.v.femme][0] + "|" + Allure.ecrire(Allure.ZERO)
func _ready() -> void:
	Hud.polices(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; var t := Theme.new(); Menus.styles(t); theme = t
	var f := ColorRect.new(); f.color = Color("0a121b"); f.mouse_filter = MOUSE_FILTER_IGNORE; add_child(f); f.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var c := SubViewportContainer.new(); c.stretch = true; c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.anchor_left = 0.46; c.add_child(_scene); _scene.own_world_3d = true; _scene.msaa_3d = Viewport.MSAA_4X; _decor()
	var sc := ScrollContainer.new(); add_child(sc); sc.set_anchors_and_offsets_preset(PRESET_FULL_RECT); sc.anchor_right = 0.5; sc.offset_left = 80; sc.offset_top = 44; sc.offset_bottom = -30; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_v = VBoxContainer.new(); _v.add_theme_constant_override("separation", 14); _v.custom_minimum_size.x = 800; sc.add_child(_v); _page(); _habiller(); _prevoir()
## les têtes et les vêtements qu'on peut choisir ici se lisent en arrière-plan : la flèche ne fige pas l'image
func _prevoir() -> void:
	var M := []; for F in ["Female" in a, not "Female" in a]:
		M.append_array(Allure.TETES[F]); for i in 3: for k in Habits.DEPART[i]: if Habits.va(i, k, F): M.append(Habits.modele(i, k, F))
	Avance.doucement(["res://assets/habit.gdshader"] + Avance.habits(M), true)
func _decor() -> void:
	var e := WorldEnvironment.new(); var x := Environment.new(); x.background_mode = Environment.BG_COLOR; x.background_color = Color("121d29"); x.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; x.ambient_light_color = Color("a9bdd4"); x.ambient_light_energy = 0.55; x.tonemap_mode = Environment.TONE_MAPPER_AGX; x.tonemap_exposure = 1.25; e.environment = x; _scene.add_child(e)
	for q in [[Vector3(1.6, 2.6, 2.2), Color("ffe6c8"), 5.0], [Vector3(-2.2, 1.9, 1.2), Color("8fb8ff"), 2.4], [Vector3(-0.6, 2.4, -2.2), Color("ffb870"), 5.0]]: var l := SpotLight3D.new(); l.light_color = q[1]; l.light_energy = q[2]; l.spot_range = 9; l.spot_angle = 42; l.shadow_enabled = q[2] == 5.0; _scene.add_child(l); l.look_at_from_position(q[0], Vector3(0, 1.0, 0))
	var s := MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 0.95; d.bottom_radius = 1.0; d.height = 0.08; d.radial_segments = 64; s.mesh = d; s.position.y = -0.04; var m := StandardMaterial3D.new(); m.albedo_color = Color("26323f"); m.roughness = 0.35; m.metallic = 0.3; s.material_override = m; _scene.add_child(s)
	_cam.fov = 30; _scene.add_child(_cam); _cam.current = true
func _habiller() -> void:
	if _p: _p.queue_free()
	var m := a.get_slice("|", 0); _p = Perso.new(m); _p.femme = "Female" in m; _p.equiper(null); _scene.add_child(_p); Tenues.teindre(_p, m, a.get_slice("|", 1)); _p.jouer("idle_neutral_01"); _p.rotation.y = _tour
func _process(dt: float) -> void:
	if _p: _p.rotation.y = lerp_angle(_p.rotation.y, _tour, 1 - exp(-dt * 10))
	_pres = lerpf(_pres, _vers, 1 - exp(-dt * 6)); var h: float = 1.0 + (Allure.lire(a)[4] - 5) * 0.012; _cam.position = Vector3(0, lerpf(1.05, 1.60 * h, _pres), lerpf(4.3, 1.55, _pres)); _cam.look_at(Vector3(0, lerpf(0.92, 1.55 * h, _pres), 0)); _cam.h_offset = lerpf(-0.12, 0.0, _pres)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _prise = e.pressed
	elif e is InputEventMouseMotion and _prise: _tour += e.relative.x * 0.011
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _vers = 1.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.0

# ───── les choix
func _t(p: Node, x: String, z: int, f: Font, c := Hud.IVOIRE) -> Label: var l := Label.new(); l.text = x; l.add_theme_font_size_override("font_size", z); l.add_theme_font_override("font", f); l.add_theme_color_override("font_color", c); p.add_child(l); return l
func _b(p: Node, x: String, f: Callable, z := 23) -> Button: var b := Button.new(); b.text = x; b.add_theme_font_size_override("font_size", z); b.add_theme_font_override("font", Hud.T2); p.add_child(b); b.pressed.connect(func(): _clic(); f.call()); return b
func _clic() -> void: if sons: sons.jouer("clic")
func _ligne() -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _v.add_child(h); return h
func changer(i: int, x: int) -> void: var L := Allure.lire(a); L[i] = x; a = a.get_slice("|", 0) + "|" + Allure.ecrire(L) + Habits.ecrire(Habits.lire(a)); _vers = 1.0 if i in [2, 3] else 0.0; _habiller()
func tete(d: int) -> void: var L: Array = Allure.TETES["Female" in a]; var i := posmod(L.find(a.get_slice("|", 0)) + d, L.size()); a = L[i] + "|" + a.get_slice("|", 1); _vers = 1.0; _habiller(); _page()
func genre(f: bool) -> void:
	var Q := Habits.lire(a); for i in 5: if Q[i][0] and not Habits.va(i, Q[i][0], f): Q[i] = ["", 0, 0]
	a = Allure.TETES[f][0] + "|" + Allure.ecrire(Allure.lire(a)) + Habits.ecrire(Q); _habiller(); _page()
## les pièces qu'on peut enfiler ici ; la première, vide : les vêtements de la tête choisie
func choix(i: int) -> Array: var F := "Female" in a; return [""] + Habits.TABLES[i].keys().filter(func(k): return Habits.va(i, k, F) and (Habits.possede(i, k) or neuf and k in Habits.DEPART[i]))
func piece(i: int, d: int) -> void: var L := choix(i); var Q := Habits.lire(a); Q[i] = [L[posmod(L.find(Q[i][0]) + d, L.size())], 0, 0]; _porter(Q, i)
func teindre(i: int, c: int) -> void:
	var Q := Habits.lire(a); if Q[i][0]: Q[i][1] = c; _porter(Q, i, false)
	else: changer(i, c)
func _porter(Q: Array, i: int, page := true) -> void: a = a.get_slice("|", 0) + "|" + Allure.ecrire(Allure.lire(a)) + Habits.ecrire(Q); _vers = 1.0 if i > 2 else 0.0; _habiller(); if page: _page()
func hasard() -> void:
	var F := "Female" in a; a = Allure.hasard(F); var Q := Habits.lire(""); for i in 5: var L := choix(i); if L.size() > 1 and randf() < [0.75, 0.75, 0.75, 0.3, 0.2][i]: Q[i] = [L[randi_range(1, L.size() - 1)], 0, 0]
	_porter(Q, 0)
func valider() -> void:
	if neuf: var Q := Habits.lire(a); Reglages.v.depart = range(5).filter(func(i): return Q[i][0] != "").map(func(i): return "%s_%s" % [Habits.SORTES[i], Q[i][0]])
	Allure.garder(a); fini.emit(true)
func _page() -> void:
	for c in _v.get_children(): _v.remove_child(c); c.queue_free()
	var F := "Female" in a; _t(_v, "Ton personnage", 52, Hud.T1); var h := _ligne(); _t(h, "Nom", 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130; var n := LineEdit.new(); n.text = Reglages.v.pseudo; n.placeholder_text = "Joueur"; n.max_length = 14; n.custom_minimum_size = Vector2(300, 46); n.add_theme_font_size_override("font_size", 23); n.add_theme_stylebox_override("normal", Menus.carte(Color(0.10, 0.17, 0.25, 0.9), Color(1, 1, 1, 0.35), 14, 6)); h.add_child(n); n.text_changed.connect(func(x: String): Reglages.v.pseudo = x.strip_edges())
	h = _ligne(); _t(h, "Tu es", 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130
	for q in [[false, "Un homme"], [true, "Une femme"]]: var b := _b(h, q[1], func(): genre(q[0])); b.toggle_mode = true; b.set_pressed_no_signal(q[0] == F)
	h = _ligne(); _t(h, "Tête", 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130; _b(h, "‹", func(): tete(-1)); var l := _t(h, "%d sur %d" % [Allure.TETES[F].find(a.get_slice("|", 0)) + 1, Allure.TETES[F].size()], 23, Hud.T2); l.custom_minimum_size.x = 120; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _b(h, "›", func(): tete(1)); _b(h, "Au hasard", hasard)
	for i in [2, 3]: _nuancier(i, ["", "", "Peau", "Cheveux"][i])
	for i in 5: if choix(i).size() > 1 or i < 2: _vetement(i)
	for q in [[4, "Taille", "Petit", "Grand"], [5, "Carrure", "Mince", "Costaud"]]:
		h = _ligne(); _t(h, q[1], 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130; _t(h, q[2], 20, Hud.T3, Color(Hud.IVOIRE, 0.7)).custom_minimum_size.x = 64; var s := HSlider.new(); s.min_value = 0; s.max_value = 10; s.value = Allure.lire(a)[q[0]]; s.custom_minimum_size = Vector2(340, 34); s.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(s); s.value_changed.connect(func(x): changer(q[0], int(x))); _t(h, q[3], 20, Hud.T3, Color(Hud.IVOIRE, 0.7))
	h = _ligne(); _b(h, suite, valider, 30); _b(h, "Retour", func(): fini.emit(false), 26); var bas := _t(_v, "Fais-le tourner en glissant la souris, approche avec la molette.\nLes magasins de la ville vendent plein d’autres vêtements.", 20, Hud.T3, Color(Hud.IVOIRE, 0.65)); bas.mouse_filter = MOUSE_FILTER_IGNORE
func _nuancier(i: int, titre: String) -> void:
	var h := _ligne(); _t(h, titre, 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130; var g := GridContainer.new(); g.columns = 16; g.add_theme_constant_override("h_separation", 6); h.add_child(g); var C: Array = Allure.LISTES[i]; var ici: int = Allure.lire(a)[i]; var L := []
	for k in C.size():
		var b := Button.new(); b.custom_minimum_size = Vector2(34, 46); b.tooltip_text = C[k][0]; b.focus_mode = FOCUS_NONE; g.add_child(b); L.append(b)
		b.pressed.connect(func(): _clic(); changer(i, k); for w in L.size(): _pastille(L[w], C[w][1], w == k)); _pastille(b, C[k][1], k == ici)
## une ligne de vêtement : la pièce, puis sa couleur
func _vetement(i: int) -> void:
	var h := _ligne(); _t(h, ["Haut", "Bas", "Chaussures", "Chapeau", "Lunettes"][i], 24, Hud.T2, Hud.OR).custom_minimum_size.x = 130; var Q := Habits.lire(a); var L := choix(i); var k: String = Q[i][0]
	if L.size() > 1: _b(h, "‹", func(): piece(i, -1))
	var n := _t(h, str(Habits.TABLES[i][k][0]) if k else (["Le sien", "Le sien", "Les siennes", "Aucun", "Aucune"][i]), 21, Hud.T2); n.custom_minimum_size.x = 236; n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; n.clip_text = true; n.size_flags_vertical = SIZE_SHRINK_CENTER
	if L.size() > 1: _b(h, "›", func(): piece(i, 1))
	if i == 4 or i > 1 and k == "": return
	var g := GridContainer.new(); g.columns = 8; g.add_theme_constant_override("h_separation", 5); g.add_theme_constant_override("v_separation", 5); g.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(g); var C: Array = Allure.TISSUS; var ici: int = Q[i][1] if k else Allure.lire(a)[i]; var P := []
	for c in C.size(): var b := Button.new(); b.custom_minimum_size = Vector2(28, 24); b.tooltip_text = C[c][0]; b.focus_mode = FOCUS_NONE; b.add_theme_font_size_override("font_size", 12); g.add_child(b); P.append(b); b.pressed.connect(func(): _clic(); teindre(i, c); for w in P.size(): _pastille(P[w], C[w][1], w == c)); _pastille(b, C[c][1], c == ici)
func _pastille(b: Button, c: String, on: bool) -> void:
	b.text = "" if c else "–"; for s in ["normal", "hover", "pressed"]: var x := Mobile.st(Color(c) if c else Color("22303f"), 8); x.set_border_width_all(4 if on else 1); x.border_color = Color.WHITE if on else Color(1, 1, 1, 0.75 if s == "hover" else 0.22); b.add_theme_stylebox_override(s, x)
