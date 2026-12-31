class_name EcranPause extends Control
## Le menu pause, le même en ville, au QG et pendant un braquage. À gauche ce qu'on peut faire ; à droite la carte en direct (un clic l'ouvre en grand), ou où en est le coup.
var L: Array = []                  # [[texte, geste, fort], …]
var infos: Array = []              # [[ce que c'est, combien], …]
var sous := ""
var jv: JeuVille
var but: Array = []                # le guide : [titre, comment]
var sons: Sons
var gauche: VBoxContainer
var _carte: Control
var _fond: Node2D
var _des: Control
var _t := 0.0
func _init(s: Sons, x: String) -> void: sons = s; sous = x; process_mode = PROCESS_MODE_ALWAYS
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; var t := Theme.new(); t.default_font = Hud.T3; t.default_font_size = 24; Menus.styles(t); theme = t
	var fl := ColorRect.new(); var ms := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type canvas_item; uniform sampler2D e : hint_screen_texture, filter_linear_mipmap; void fragment() { COLOR = vec4(textureLod(e, SCREEN_UV, 3.2).rgb * 0.8, 1.0); }"; ms.shader = sh; fl.material = ms; fl.mouse_filter = MOUSE_FILTER_IGNORE; add_child(fl); fl.set_anchors_and_offsets_preset(PRESET_FULL_RECT)   # le jeu reste là, flou, derrière
	var g := Gradient.new(); g.set_color(0, Color(0.022, 0.025, 0.031, 0.93)); g.set_color(1, Color(0.022, 0.025, 0.031, 0.50)); var x := GradientTexture2D.new(); x.gradient = g; var r := TextureRect.new(); r.texture = x; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.mouse_filter = MOUSE_FILTER_IGNORE; add_child(r); r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var sc := ScrollContainer.new(); add_child(sc); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.anchor_bottom = 1; sc.offset_left = 84; sc.offset_right = 520; sc.offset_top = 56; sc.offset_bottom = -40; sc.follow_focus = true
	gauche = VBoxContainer.new(); gauche.add_theme_constant_override("separation", 9); gauche.custom_minimum_size.x = 420; sc.add_child(gauche); _txt(gauche, "PAUSE", 92, Hud.T1); _txt(gauche, sous, 21, Hud.T4, Hud.OR, 410); var e := Control.new(); e.custom_minimum_size.y = 14; gauche.add_child(e)
	gauche.add_theme_constant_override("separation", 3); for q in L: var b := bouton(gauche, q[0], q[1], 25); Menus.libre(b, 40 if q.size() > 2 else 30); if q == L[0]: b.grab_focus.call_deferred()
	var d := VBoxContainer.new(); d.add_theme_constant_override("separation", 16); add_child(d); d.set_anchors_and_offsets_preset(PRESET_FULL_RECT); d.offset_left = 580; d.offset_right = -70; d.offset_top = 70; d.offset_bottom = -60
	if jv and jv.detenu == null: _plan(d)
	if but: var p := _cadre(d, Hud.OR); _txt(p, "Ce que tu peux faire maintenant", 19, Hud.T3, Color(Hud.IVOIRE, 0.65)); _txt(p, but[0], 30, Hud.T2, Hud.OR); _txt(p, but[1], 22, Hud.T3, Color(Hud.IVOIRE, 0.9), 600)
	if infos:
		var h := GridContainer.new(); h.columns = mini(4, infos.size()) if jv else 3; h.add_theme_constant_override("h_separation", 14); h.add_theme_constant_override("v_separation", 14); d.add_child(h)
		for q in infos: var p := _cadre(h, Color.TRANSPARENT); _txt(p, q[0], 19, Hud.T3, Color(Hud.IVOIRE, 0.65)); _txt(p, str(q[1]), 32, Hud.T1, Hud.IVOIRE)
func _cadre(p: Node, bord: Color) -> VBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", Menus.carte(Color(0.05, 0.08, 0.12, 0.9), bord, 22, 14)); a.size_flags_horizontal = SIZE_EXPAND_FILL; p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); a.add_child(v); return v
func _txt(p: Node, x: String, z: int, f: Font, c := Hud.IVOIRE, w := 0.0) -> Label:
	var l := Label.new(); l.text = x; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); if w > 0: l.custom_minimum_size.x = w; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l); return l
func bouton(p: Node, x: String, f: Callable, z := 25) -> Button:
	var b := Button.new(); b.text = x; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", z); p.add_child(b); b.pressed.connect(func(): sons.jouer("clic"); f.call(b) if f.get_argument_count() == 1 else f.call()); return b
## inviter quelqu'un qui n'est pas sur la même box
func loin() -> void:
	var b := bouton(gauche, "Inviter par Internet", Reseau.ouvrir_loin); var l := _txt(gauche, "", 22, Hud.T3, Hud.OR, 410); var t := Timer.new(); t.wait_time = 0.3; t.autostart = true; gauche.add_child(t)
	var f := func(): var q: Dictionary = Reseau.loin; b.disabled = q.etat in ["cherche", "ouvert"]; l.text = "Code pour tes amis : %s" % q.code if q.etat == "ouvert" else q.mot; l.visible = l.text != ""
	t.timeout.connect(f); f.call()
static func sauver(b: Button) -> void: Reseau.sauver(); b.text = "Sauvegardé, %s" % Sauvegarde.date(Time.get_unix_time_from_system())
# ───── la carte en direct
func _plan(d: Node) -> void:
	PlanRues.batir(jv.ville); var b := Button.new(); b.size_flags_vertical = SIZE_EXPAND_FILL; b.custom_minimum_size.y = 260; d.add_child(b); b.pressed.connect(func(): sons.jouer("clic"); jv.ouvrir("carte")); _carte = Control.new(); _carte.clip_contents = true; _carte.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(_carte); _carte.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 3)
	_fond = Node2D.new(); _des = Control.new(); _carte.add_child(_fond); _carte.add_child(_des); _des.mouse_filter = MOUSE_FILTER_IGNORE; _des.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _fond.draw.connect(func(): PlanRues.dessiner(_fond)); _des.draw.connect(_marques)
func _process(dt: float) -> void:
	if _carte == null: return
	_t += dt; var p := jv.ici(); _fond.scale = Vector2.ONE * 2.3; _fond.position = _carte.size / 2 - Vector2(p.x, p.z) * 2.3; _des.queue_redraw()
func _marques() -> void:
	var p := jv.ici(); var o := _carte.size / 2; var E := Rect2(Vector2.ZERO, _carte.size); var F := func(v) -> Vector2: return o + Vector2(v.x - p.x, v.z - p.z) * 2.3
	for q in jv.hud.mini.reperes(true).filter(func(x): return CarteVille.voir(CarteVille.famille(x))):
		var a: Vector2 = F.call(q[0]); if not E.has_point(a): continue
		var m: bool = str(q[4]).begins_with("m_"); CarteVille.pastille(_des, a, 11.0 if m else 17.0, CarteVille.signe(q)[0], q[2], 0.0)
		if not m: var n := str(q[3]).get_slice(" (", 0).get_slice(", ", 0); var w := Hud.T2.get_string_size(n, 0, -1, 19).x; _des.draw_string_outline(Hud.T2, a + Vector2(-w / 2, 37), n, 0, -1, 19, 7, Color(0, 0, 0, 0.75)); _des.draw_string(Hud.T2, a + Vector2(-w / 2, 37), n, 0, -1, 19, Color(q[2]).lightened(0.5))
	if jv.gps != null and jv.guide.voie.size() > 1: _des.draw_polyline(PackedVector2Array(Array(jv.guide.voie).map(func(q): return o + (q - Vector2(p.x, p.z)) * 2.3)), Hud.OR, 6.0, true)
	for a in jv.coop.A.values(): if a.dans == -1: _des.draw_circle(F.call(a.p), 10, Reseau.COUL[a.i], true, -1, true)
	_des.draw_circle(o, 24 + sin(_t * 3) * 3, Color(0.3, 0.75, 1.0, 0.25), true, -1, true); var c: float = jv.auto.cap if jv.auto else jv.j.lacet; var d := Vector2(sin(c), cos(c)); var k := d.orthogonal(); _des.draw_colored_polygon(PackedVector2Array([o + d * 16, o - d * 11 + k * 11, o - d * 5, o - d * 11 - k * 11]), Color.WHITE)
	_des.draw_rect(Rect2(0, 0, _carte.size.x, 56), Color(0.030, 0.031, 0.034, 0.80)); _des.draw_string(Hud.T1, Vector2(20, 40), PlanRues.rue(p) if PlanRues.rue(p) else "Valmère", 0, -1, 32, Hud.IVOIRE); var x := "Ouvrir la carte  [%s]" % Touches.nom(KEY_M); var w := Hud.T2.get_string_size(x, 0, -1, 23).x; _des.draw_string(Hud.T2, Vector2(_carte.size.x - w - 20, 37), x, 0, -1, 23, Hud.OR)
