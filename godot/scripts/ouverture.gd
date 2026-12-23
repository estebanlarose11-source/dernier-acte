class_name Ouverture extends CanvasLayer
## L'ouverture du casse de la banque : la place au crépuscule, les portes, le hall, puis le regard du joueur. Une touche la passe.
signal finie
const PLANS := [   # durée, d'où, vers où (départ puis arrivée), focale
	[5.6, Vector3(-22, 9.5, 40.5), Vector3(-11, 5.0, 38.5), Vector3(4, 5.0, 20), Vector3(2, 4.4, 20), 58.0],
	[4.6, Vector3(3.4, 1.0, 33.5), Vector3(0.5, 1.75, 21.4), Vector3(0, 3.4, 20), Vector3(0, 1.9, 8), 62.0],
	[5.2, Vector3(-11.5, 6.6, -1.8), Vector3(-9.0, 4.6, 3.0), Vector3(2, 0.6, 12), Vector3(1, 1.0, 14), 66.0]]
const TEXTES := [[1.0, "Dix-neuf heures quarante-deux. La Banque Centrale ferme dans dix-huit minutes."], [6.2, "Une banque, trente-deux otages, soixante coffres. Et personne ne doit mourir."]]
var jeu; var cam: Camera3D; var t := 0.0; var dit := 0
var bandes := []; var texte := Label.new(); var voile := ColorRect.new(); var titre := Label.new()
func _init(j) -> void: jeu = j; cam = j.camT; layer = 4
func _ready() -> void:
	for i in 2:
		var c := ColorRect.new(); c.color = Color.BLACK; add_child(c); bandes.append(c); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q in [[texte, 26, Hud.T3], [titre, 22, Hud.T2]]:
		var l: Label = q[0]; l.add_theme_font_override("font", q[2]); l.add_theme_font_size_override("font_size", q[1]); l.add_theme_color_override("font_color", Color(1, 0.96, 0.88)); add_child(l); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if q[0] == texte else HORIZONTAL_ALIGNMENT_RIGHT
	titre.text = "Espace : passer"; titre.modulate.a = 0.55; voile.color = Color.BLACK; voile.set_anchors_preset(Control.PRESET_FULL_RECT); voile.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(voile); cam.make_current(); _place()
func _unhandled_input(e: InputEvent) -> void:
	if t > 0.6 and ((e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed) or (e is InputEventJoypadButton and e.pressed)): get_viewport().set_input_as_handled(); _fin()
func _process(dt: float) -> void:
	if jeu.get_node("../..").get("occupe"): return   # le carton de chargement est encore là
	t += minf(dt, 0.05); _place()
func _place() -> void:
	var x := t; var n := 0
	while n < PLANS.size() and x > PLANS[n][0]: x -= PLANS[n][0]; n += 1
	if n >= PLANS.size() and x >= 1.3: _fin(); return
	var v := get_viewport().get_visible_rect().size; var h := v.y * 0.105
	if n < PLANS.size():
		var P: Array = PLANS[n]; var e: float = x / P[0]; e = lerpf(e, smoothstep(0, 1, e), 0.6); cam.fov = P[5]; cam.look_at_from_position(P[1].lerp(P[2], e), P[3].lerp(P[4], e)); voile.color.a = maxf(1 - x / (1.2 if n == 0 else 0.35), 1 - (P[0] - x) / 0.35 if n < PLANS.size() - 1 else 0.0)
	else:   # du balcon jusque dans les yeux du joueur
		var P: Array = PLANS[-1]; var a := Transform3D(Basis.IDENTITY, P[2]).looking_at(P[4]); var e := smoothstep(0, 1, x / 1.3); cam.global_transform = a.interpolate_with(jeu.j.cam.global_transform, e); cam.fov = lerpf(P[5], jeu.j.cam.fov, e); h *= 1 - e; voile.color.a = 0
	bandes[0].size = Vector2(v.x, h); bandes[1].position = Vector2(0, v.y - h); bandes[1].size = Vector2(v.x, h); texte.position = Vector2(0, v.y - h * 0.5 - 18); texte.size = Vector2(v.x, 36); titre.position = Vector2(v.x - 260, 14); titre.size = Vector2(236, 30); titre.visible = t > 1.5
	if dit < TEXTES.size() and t > TEXTES[dit][0]: jeu.sons.dire("recit", TEXTES[dit][1]); texte.text = TEXTES[dit][1]; dit += 1
	texte.modulate.a = 1.0 if h > 20 else 0.0
var _f := false
func _fin() -> void:
	if _f: return
	_f = true; finie.emit(); queue_free()
