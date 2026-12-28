class_name TableauAffaires extends Control
## Ce que montre le grand écran du QG : une colonne par affaire. Dessiné une fois, puis seulement quand un chiffre change.
const T := Vector2(1984, 748)
func _init() -> void: size = T; custom_minimum_size = T
func _t(f: Font, x: float, y: float, s: String, z: int, c: Color, w := 0.0, al := 0) -> void:
	var l := f.get_string_size(s, 0, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	draw_string(f, Vector2(x - (l if al == 2 else 0.0), y), s, 0, -1, z, c)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, T), Color("0a0d12")); var C := Affaires.colonnes(); var w := T.x / C.size(); var gris := Color(0.72, 0.77, 0.83)
	for i in C.size():
		var c: Dictionary = C[i]; var x := i * w + 9; var l := w - 18; var ph := Affaires.photo(c.k)
		draw_rect(Rect2(x, 12, l, T.y - 24), Color("151a22"))
		if ph: var s := ph.get_size(); var h := s.x * 190.0 / l; draw_texture_rect_region(ph, Rect2(x, 12, l, 190), Rect2(0, (s.y - h) / 2, s.x, h))
		else: draw_rect(Rect2(x, 12, l, 190), c.coul.darkened(0.62))
		for k in 24: draw_rect(Rect2(x, 202 - 96 + k * 4, l, 4), Color(0.05, 0.065, 0.09, k / 24.0 * 0.92))
		draw_rect(Rect2(x, 202, l, 5), c.coul); _t(Hud.T2, x + 18, 188, c.n.to_upper(), 34, Color.WHITE, l - 36)
		_t(Hud.T1, x + 18, 278, c.gros, 58, c.coul.lightened(0.25), l - 36); _t(Hud.T3, x + 18, 312, c.sous, 24, gris, l - 36); var y := 372.0
		for q in c.L: draw_line(Vector2(x + 18, y + 16), Vector2(x + l - 18, y + 16), Color(1, 1, 1, 0.08), 2); _t(Hud.T3, x + 18, y, q[0], 23, gris, l * 0.52); _t(Hud.T2, x + l - 18, y, q[1], 24, Color.WHITE, l * 0.40, 2); y += 56
		draw_rect(Rect2(x, T.y - 88, l, 76), Color(0.45, 0.10, 0.10, 0.55) if c.mal else Color(1, 1, 1, 0.045)); draw_circle(Vector2(x + 30, T.y - 50), 8, Color("ff6a50") if c.mal else Color("63d08a")); _t(Hud.T2, x + 52, T.y - 42, c.mot, 24, Color.WHITE, l - 70)
