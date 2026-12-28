class_name Roue extends Control
## La roue d'actions (B) : tenir B, viser avec la souris, lâcher. Un appui court la laisse ouverte : on clique, ou touches 1 à 8. La molette, Q et D changent de roue.
## Gestes pour rire et danses : mimes.gd. Consommer passe par Conso. Un geste moqueur devant quelqu'un le fait réagir (complice.gd _provoquer).
const R0 := 118.0
const R1 := 318.0
const P := {   # par page : geste, nom, dessin
	0: [["salue", "Saluer", "salut"], ["serre", "Serrer la main", "coeur"], ["pouce", "Bien joué", "etoile"], ["donne", "Donner", "sac"], ["victoire", "Victoire", "couronne"], ["levemains", "Mains en l’air", "alerte"], ["croise", "Croiser les bras", "chemise"], ["assis_sol", "S’asseoir", "epingle"]],
	1: [["doigt", "Le doigt", "main_doigt"], ["doigt2", "Double doigt", "main_doigt"], ["honneur", "Bras d’honneur", "poing"], ["nargue", "Pied de nez", "masque"], ["honte", "La honte", "crane"], ["pleure", "Ouin-ouin", "verre"], ["oeil", "Je te vois", "onde"], ["applaudit", "Bravo, champion", "salut"]],
	2: [["dab", "Le dab", "eclair"], ["floss", "Les bras fous", "danse"], ["poule", "La poule", "resto"], ["robot", "Le robot", "usine"], ["twist", "Le twist", "onde"], ["cosaque", "Le cosaque", "danse"], ["papi", "Papi danse", "chrono"], ["guitare", "Guitare", "flamme"]],
	4: [["bisou", "Bisou", "coeur"], ["chut", "Chut !", "alerte"], ["muscles", "Les muscles", "haltere"], ["reverence", "Révérence", "couronne"], ["gorge", "T’es mort", "dague"], ["zombie", "Zombie", "crane"], ["ventre", "Bien mangé", "resto"], ["fume", "Fumer", "flamme"]]}
const ORDRE := [0, 1, 4, 2, 3]
const TITRES := {0: "Gestes", 1: "Moqueries", 4: "Pour rire", 2: "Danses", 3: "Consommer"}
const TEINTES := {0: "3f8fc4", 1: "c8453a", 4: "d08a2e", 2: "8a55c8", 3: "4a9a5a"}
const DESSIN := {0: "salut", 1: "main_doigt", 4: "masque", 2: "danse", 3: "feuille"}
var jv: JeuVille
var page := 0
var sur := -1
var t := 0.0
var tenue := true              # B encore enfoncé depuis l'ouverture
var L := []                    # [clé, nom, dessin, détail]
var _pad := false
static var derniere := 0
func _init(v: JeuVille) -> void: jv = v; page = derniere; name = "Roue"
func _ready() -> void: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; tenue = not jv.robot and Input.is_physical_key_pressed(KEY_B); _remplir()
func _remplir() -> void:
	derniere = page; sur = -1; L = []
	if ORDRE[page] != 3: L = P[ORDRE[page]].map(func(q): return [q[0], q[1], q[2], ""])
	else: for q in jv.conso.poche().slice(0, 8): L.append([q, str(q[2]).capitalize() if str(q[2]) == str(q[2]).to_lower() else q[2], {"alcool": "verre", "soin": "croix", "tabac": "flamme", "cocaine": "eclair", "ecstasy": "coeur"}.get(q[1], "feuille"), q[3]])
	queue_redraw()
func tourner(d: int) -> void: page = posmod(page + d, ORDRE.size()); _remplir(); jv.sons.jouer("clic", null, -8)
func _process(dt: float) -> void:
	t += dt; var v := get_local_mouse_position() - size / 2; var p := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if p.length() > 0.5: v = p * 200.0; _pad = true
	elif _pad: v = Vector2.ZERO
	if not jv.robot:
		var n := -1; if v.length() > R0 * 0.55 and L.size(): n = posmod(roundi((v.angle() + PI / 2) / (TAU / _n())), _n()); if n >= L.size(): n = -1
		if n != sur: sur = n; if n >= 0: jv.sons.jouer("clic", null, -16)
	if tenue and not Input.is_physical_key_pressed(KEY_B):
		tenue = false; if t > 0.28 and sur >= 0: choisir(sur); return
	queue_redraw()
func _n() -> int: return maxi(4, L.size())
func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: tourner(-1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: tourner(1)
		elif e.button_index == MOUSE_BUTTON_LEFT and sur >= 0: choisir(sur)
		elif e.button_index == MOUSE_BUTTON_RIGHT: jv.fermer()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode in [KEY_A, KEY_LEFT]: tourner(-1)
		elif e.physical_keycode in [KEY_D, KEY_RIGHT]: tourner(1)
		elif e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_8: choisir(e.physical_keycode - KEY_1)
		else: return
		get_viewport().set_input_as_handled()
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_LEFT_SHOULDER: tourner(-1)
		elif e.button_index == JOY_BUTTON_RIGHT_SHOULDER: tourner(1)
		elif e.button_index == JOY_BUTTON_A and sur >= 0: choisir(sur)
		else: return
		get_viewport().set_input_as_handled()
func choisir(i: int) -> void:
	if i < 0 or i >= L.size(): return
	var q = L[i][0]; jv.fermer(); jv.sons.jouer("ok", null, -8)
	if q is Array: jv.conso.prendre(q)
	else: jv.complice.faire(q)
func _part(c: Vector2, a: float, da: float, r0: float, r1: float, col: Color) -> void:
	var P2 := PackedVector2Array(); for i in 17: P2.append(c + Vector2.from_angle(a - da + 2 * da * i / 16.0) * r1)
	for i in 17: P2.append(c + Vector2.from_angle(a + da - 2 * da * i / 16.0) * r0)
	draw_colored_polygon(P2, col); P2.append(P2[0]); draw_polyline(P2, Color(1, 1, 1, 0.10), 1.5, true)
func _mot(f: Font, p: Vector2, s: String, z: int, c: Color, w := 0.0) -> void:
	var l := f.get_string_size(s, 0, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	draw_string_outline(f, p - Vector2(l / 2, 0), s, 0, -1, z, 6, Color(0, 0, 0, 0.55 * c.a)); draw_string(f, p - Vector2(l / 2, 0), s, 0, -1, z, c)
func _draw() -> void:
	var c := size / 2; var o := 1.0 - pow(1.0 - clampf(t * 6.0, 0, 1), 3.0); var k := lerpf(0.86, 1.0, o); var T := Color(TEINTES[ORDRE[page]]); draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.02, 0.04, 0.42 * o)); var n := _n()
	for i in n:
		var a := -PI / 2 + i * TAU / n; var s := i == sur; var plein := i < L.size(); var r1 := (R1 + (16.0 if s else 0.0)) * k; _part(c, a, PI / n - 0.012, R0 * k, r1, Color(T, 0.92 * o) if s else Color(0.045, 0.07, 0.11, (0.86 if plein else 0.45) * o))
		if s: _part(c, a, PI / n - 0.012, r1 + 5, r1 + 11, Color(1, 1, 1, 0.9 * o))
		if not plein: continue
		var m := c + Vector2.from_angle(a) * (R0 + R1) * 0.5 * k; var z := 62.0 if s else 52.0; draw_texture_rect(HudVille.icone(L[i][2]), Rect2(m - Vector2(z / 2, z / 2 + 16), Vector2(z, z)), false, Color(1, 1, 1, o) if s else Color(T.lightened(0.45), o)); _mot(Hud.T2, m + Vector2(0, 36), L[i][1], 21, Color(1, 1, 1, o), 150.0 if n > 5 else 190.0)
		if L[i][3]: _mot(Hud.T3, m + Vector2(0, 57), L[i][3], 16, Color(1, 1, 1, 0.75 * o), 150.0)
	draw_circle(c, (R0 - 9) * k, Color(0.03, 0.05, 0.08, 0.92 * o), true, -1, true); draw_arc(c, (R0 - 9) * k, 0, TAU, 64, Color(T, o), 3.0, true); draw_texture_rect(HudVille.icone(DESSIN[ORDRE[page]]), Rect2(c - Vector2(25, 62), Vector2(50, 50)), false, Color(T.lightened(0.4), o)); _mot(Hud.T1, c + Vector2(0, 22), TITRES[ORDRE[page]], 34, Color(1, 1, 1, o), 180.0)
	_mot(Hud.T3, c + Vector2(0, 50), "molette : changer" if sur < 0 else "lâche B" if tenue else "clique", 17, Color(1, 1, 1, 0.65 * o))
	if L.is_empty(): _mot(Hud.T3, c + Vector2(0, -R1 * 0.66), "Tu n’as rien sur toi à consommer", 24, Hud.IVOIRE)
	for i in ORDRE.size():
		var p := c + Vector2((i - (ORDRE.size() - 1) / 2.0) * 158.0, R1 + 62.0); var s := i == page; var st := StyleBoxFlat.new(); st.set_corner_radius_all(20); st.bg_color = Color(Color(TEINTES[ORDRE[i]]), o) if s else Color(0.04, 0.06, 0.10, 0.8 * o); draw_style_box(st, Rect2(p - Vector2(73, 21), Vector2(146, 42))); _mot(Hud.T2 if s else Hud.T3, p + Vector2(0, 7), TITRES[ORDRE[i]], 20, Color(1, 1, 1, o if s else 0.7 * o))
