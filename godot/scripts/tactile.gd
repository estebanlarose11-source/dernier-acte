class_name Tactile extends CanvasLayer
## Le gros plan où l'on travaille de ses mains : une table, un outil au bout de la souris, et des gestes à faire pour de vrai (manips.gd).
## Marche partout, en ville comme au QG. Purement local : seul le résultat (une qualité de 0 à 1) sort d'ici, et c'est celui qui l'a demandé qui l'envoie aux règles.
signal clos
const SENS := 0.00062          # mètres de table par point de souris
var titre := ""
var L: Array = []              # les gestes à la suite : [nom, réglages]
var i := 0
var notes: Array = []
var chaque: Callable           # appelé après chaque geste : (numéro, qualité)
var fin: Callable              # appelé une fois avec la qualité moyenne (et le dernier geste)
var m: Manips = null           # le geste en cours
var sons = null
var cu := Vector2.ZERO         # la main, sur la table
var tenu := false
var clic := false
var roue := 0
var robot := false             # essais : le geste se fait tout seul
var soin := 1.0                # essais : bien ou mal fait
var fermer_ := false
var _fond: Viewport
var _de := Vector2.ZERO
var _t := 0.0
var _attend := -1.0
var _av := Input.MOUSE_MODE_CAPTURED
var vue := SubViewport.new()
var img := TextureRect.new()
var cam := Camera3D.new()
var table := Node3D.new()
var _tt: Label; var _ta: Label; var _tq: Label; var _ti: Label; var _bar: ProgressBar
static func ouvert(n: Node) -> bool: return n.is_inside_tree() and n.get_tree().get_first_node_in_group("tactile") != null
## tout fermer d'un coup : la police arrive, on change d'endroit…
static func couper(n: Node) -> void: if n.is_inside_tree(): for x in n.get_tree().get_nodes_in_group("tactile"): x.fermer()
static func ouvrir(ou: Node, t: String, gestes: Array, sons_, f: Callable, rob := false) -> Tactile:
	var x := Tactile.new(); x.titre = t; x.sons = sons_; x.fin = f; x.robot = rob; for g in gestes: x.L.append(g if g is Array else [g, {}])
	ou.add_child(x); return x
func _init() -> void: layer = 7; name = "Tactile"; add_to_group("tactile")
func _ready() -> void:
	Hud.polices(); var taille := Vector2i(get_viewport().get_visible_rect().size); vue.own_world_3d = true; vue.size = taille; vue.msaa_3d = Viewport.MSAA_4X; vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vue)
	img.texture = vue.get_texture(); img.set_anchors_preset(Control.PRESET_FULL_RECT); img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; img.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(img)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.03, 0.03, 0.035); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.80, 0.84, 0.95); e.ambient_light_energy = 0.62; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.ssao_enabled = true; e.ssao_radius = 0.03; e.ssao_intensity = 2.4
	var w := WorldEnvironment.new(); w.environment = e; vue.add_child(w); vue.add_child(cam); cam.near = 0.01; cam.far = 8.0; cam.fov = 40.0; cam.make_current(); vue.add_child(table)
	var s := SpotLight3D.new(); s.position = Vector3(-0.38, 0.72, -0.30); s.look_at_from_position(s.position, Vector3(0.02, 0, 0.02), Vector3.UP); s.spot_range = 2.4; s.spot_angle = 44; s.light_energy = 1.05; s.light_specular = 0.35; vue.positional_shadow_atlas_size = 4096; vue.set_positional_shadow_atlas_quadrant_subdiv(0, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1); s.light_color = Color(1.0, 0.93, 0.82); s.shadow_enabled = true; s.shadow_bias = 0.01; s.shadow_normal_bias = 0.4; s.light_size = 0.01; vue.add_child(s)
	var r := OmniLight3D.new(); r.position = Vector3(0.6, 0.5, 0.5); r.light_color = Color(0.65, 0.78, 1.0); r.light_energy = 0.30; r.light_specular = 0.3; r.omni_range = 2.0; vue.add_child(r)
	_cadre(); _av = Input.mouse_mode; if not robot and DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_fond = get_viewport(); _fond.disable_3d = true      # le gros plan couvre tout l'écran : inutile de dessiner la rue derrière
	_suivant()
func _lab(z: int, f: Font, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label: var l := Label.new(); l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75)); l.add_theme_constant_override("outline_size", 8); l.horizontal_alignment = al; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _cadre() -> void:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c)
	for q in [[0.0, 0.17, 0.0], [0.80, 1.0, 1.0]]: var g := TextureRect.new(); var d := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = [Color(0, 0, 0, 0.72), Color(0, 0, 0, 0)] if q[2] == 0.0 else [Color(0, 0, 0, 0), Color(0, 0, 0, 0.78)]; d.gradient = gr; d.fill_to = Vector2(0, 1); g.texture = d; g.anchor_right = 1.0; g.anchor_top = q[0]; g.anchor_bottom = q[1]; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(g)
	_ti = _lab(38, Hud.T1, Hud.IVOIRE); _ti.position = Vector2(46, 26); c.add_child(_ti); _tt = _lab(23, Hud.T2, Hud.OR); _tt.position = Vector2(48, 78); c.add_child(_tt)
	_ta = _lab(27, Hud.T2, Hud.IVOIRE, HORIZONTAL_ALIGNMENT_CENTER); _ta.anchor_left = 0.0; _ta.anchor_right = 1.0; _ta.anchor_top = 1.0; _ta.anchor_bottom = 1.0; _ta.offset_top = -126; c.add_child(_ta)
	_tq = _lab(20, Hud.T3, Color(Hud.IVOIRE, 0.7), HORIZONTAL_ALIGNMENT_CENTER); _tq.anchor_right = 1.0; _tq.anchor_top = 1.0; _tq.anchor_bottom = 1.0; _tq.offset_top = -40; c.add_child(_tq)
	_bar = ProgressBar.new(); _bar.show_percentage = false; _bar.max_value = 1.0; _bar.anchor_left = 0.34; _bar.anchor_right = 0.66; _bar.anchor_top = 1.0; _bar.anchor_bottom = 1.0; _bar.offset_top = -68; _bar.offset_bottom = -58; c.add_child(_bar)
	for q in [["background", Color(1, 1, 1, 0.16)], ["fill", Hud.OR]]: var s := StyleBoxFlat.new(); s.bg_color = q[1]; s.set_corner_radius_all(5); _bar.add_theme_stylebox_override(q[0], s)
func _suivant() -> void:
	if m: table.remove_child(m); m.queue_free(); m = null
	if i >= L.size(): _finir(); return
	var g: Array = L[i]; m = Manips.creer(g[0], g[1] if g.size() > 1 else {}); m.T = self; table.add_child(m); m.batir(); cu = m.depart; _attend = -1.0; _ti.text = titre
	cam.fov = m.ouverture; cam.look_at_from_position(m.oeil, m.cible, Vector3.UP)
func _finir() -> void:
	var q := 0.0; for x in notes: q += x
	var f := fin; fin = Callable(); if f.is_valid(): f.call(q / maxf(1.0, notes.size()))
	fermer()
## fermer sans rien valider
func fermer() -> void:
	if fermer_: return
	fermer_ = true; if _fond: _fond.disable_3d = false
	if not robot and DisplayServer.get_name() != "headless": Input.mouse_mode = _av
	remove_from_group("tactile"); clos.emit(); queue_free()
func son(n: String, v := 0.0) -> void: if sons: sons.jouer(n, null, v)
func _input(e: InputEvent) -> void:
	if fermer_ or robot: return
	if e is InputEventMouseMotion: _de += e.relative
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT: tenu = e.pressed; clic = clic or e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: roue += 1
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: roue -= 1
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_ESCAPE: get_viewport().set_input_as_handled(); _echap(); return
		if e.physical_keycode in [KEY_E, KEY_ENTER, KEY_SPACE] and m: m.valider()
	if not e is InputEventJoypadMotion: get_viewport().set_input_as_handled()
func _noter() -> void:
	notes.append(clampf(m.q, 0.0, 1.0)); son("ok" if m.q > 0.6 else "clic", -5); if chaque.is_valid(): chaque.call(i, notes[-1])
func _echap() -> void: if m == null or not m.echap(): fermer()
func _process(dt: float) -> void:
	if fermer_ or m == null: return
	dt = minf(dt, 0.05); _t += dt; var a := cu
	if robot: m.auto(dt)
	else: cu += _de * SENS * m.sens * clampf(1080.0 / maxf(1.0, get_viewport().get_visible_rect().size.y), 0.5, 2.0); _de = Vector2.ZERO
	cu = cu.clamp(m.bord.position, m.bord.end); m.pas(dt, cu - a); clic = false; roue = 0
	_tt.text = "%s%s" % [m.nom, "   %d / %d" % [i + 1, L.size()] if L.size() > 1 else ""]; _ta.text = m.aide(); _bar.value = lerpf(_bar.value, m.av, 1 - exp(-dt * 12)); _bar.visible = m.barre; _tq.text = m.touches()
	if m.fini and _attend < 0: _attend = 0.0 if robot else 0.55; _noter()
	elif _attend >= 0: _attend -= dt; if _attend < 0: i += 1; _suivant()
func _exit_tree() -> void: if _fond: _fond.disable_3d = false
