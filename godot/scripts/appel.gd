class_name Appel extends CanvasLayer
## Le téléphone sonne : une alerte ou un message pressé de l'adjoint. F1 décroche (la page de l'adjoint s'ouvre), F2 : plus tard. En ville comme au QG ; ne sonne qu'une fois par appel, chez chacun.
static var vus := {}
var ouvrir: Callable; var libre: Callable; var sons
var _p: PanelContainer; var _q := ""; var _t := 0.0; var _s := 0.0
func _init(o: Callable, l: Callable, s) -> void: ouvrir = o; libre = l; sons = s; layer = 9; process_mode = PROCESS_MODE_ALWAYS
func pas(dt: float) -> void:
	Alertes.verifier(); var a := Alertes.E(); var k := "%.2f" % float(a.deb) if a and a.mode == "" else ""
	if k and vus.has(k): k = ""
	if k and not libre.call(): return
	if _q: _t += dt; _s -= dt; if _s <= 0.0 and _t < 14.0: _s = 3.4; sons.jouer("sonnerie")
	if _q and _t > 22.0: vus[_q] = 1; k = ""
	if k == _q: return
	_q = k; _t = 0.0; _s = 0.0; if is_instance_valid(_p) and _p: _p.queue_free()
	_p = null; if k == "": return
	_p = PanelContainer.new(); _p.add_theme_stylebox_override("panel", Menus.carte(Color(0.03, 0.06, 0.10, 0.95), Color("ff8a70"), 20, 14)); add_child(_p); _p.anchor_left = 0.5; _p.anchor_right = 0.5; _p.offset_top = 150; _p.grow_horizontal = Control.GROW_DIRECTION_BOTH; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); _p.add_child(h)
	if Adjoint.la(): Images.cadre(h, Salaries.photo(Adjoint.fiche()), 92, 92)
	var v := VBoxContainer.new(); h.add_child(v); for z in [["%s appelle" % Adjoint.nom() if Adjoint.la() else "On t’appelle", 20, Color("ff9a86")], ["%s : %s" % [Alertes.T[a.t][0], a.n], 28, Hud.OR], ["Menace %s, %d minutes pour réagir" % [Alertes.danger().to_lower(), Alertes.reste()], 20, Hud.IVOIRE], ["F1 : décrocher        F2 : plus tard", 21, Color.WHITE]]:
		var l := Label.new(); l.text = z[0]; l.add_theme_font_override("font", Hud.T2); l.add_theme_font_size_override("font_size", z[1]); l.add_theme_color_override("font_color", z[2]); v.add_child(l)
func _unhandled_key_input(e: InputEvent) -> void:
	if _q == "" or not e is InputEventKey or not e.pressed or e.echo or not e.physical_keycode in [KEY_F1, KEY_F2]: return
	vus[_q] = 1; pas(0.0); get_viewport().set_input_as_handled(); if e.physical_keycode == KEY_F1: ouvrir.call()
