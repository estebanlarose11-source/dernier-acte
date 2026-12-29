class_name Cadre extends RefCounted
## Le dessin de tout ce qui s'écrit à l'écran, le même en ville, en prison et pendant les casses : verre fumé sans bordure, blanc cassé, un seul accent ambre.
## `boite` : un fond ; `fondu` : un fond qui s'efface sur les côtés ; `action` : la touche à presser et son anneau ; `aide` : une rangée de petites touches ; `texte` : une ligne avec son ombre ; `barre` : une jauge fine.
const FOND := Color(0.020, 0.024, 0.031, 0.62)
const CIEL := Color("8fd0f5")
const VIE := Color("ef5a4c")
const GILET := Color("7fa8f0")
const ENCRE := Color("0d1016")
static var _s := {}
static func style(ombre := 12, marge := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new(); b.bg_color = Color(FOND, 0.86); b.set_corner_radius_all(6); b.shadow_color = Color(0, 0, 0, 0.28); b.shadow_size = ombre; b.corner_detail = 5; b.set_content_margin_all(marge); return b
static func boite(c: CanvasItem, x: float, y: float, w: float, h: float, a := 1.0) -> void:
	if not _s.has("b"): _s.b = style(10)
	var b: StyleBoxFlat = _s.b; b.bg_color = Color(FOND, FOND.a * a); b.shadow_color = Color(0, 0, 0, 0.20 * a); c.draw_style_box(b, Rect2(x, y, w, h))
## sens : -1 plein à gauche, 1 plein à droite, 0 plein au milieu
static func fondu(c: CanvasItem, R: Rect2, sens := 0, a := 1.0, k := Color(0.012, 0.015, 0.02, 0.66)) -> void:
	var p := Color(k, k.a * a); var v := Color(k, 0.0); var P := R.position; var E := R.end; var L := [[P.x, p], [P.x + R.size.x * 0.45, p], [E.x, v]] if sens < 0 else ([[P.x, v], [P.x + R.size.x * 0.55, p], [E.x, p]] if sens > 0 else [[P.x, v], [P.x + R.size.x * 0.28, p], [E.x - R.size.x * 0.28, p], [E.x, v]])
	for i in L.size() - 1: c.draw_polygon([Vector2(L[i][0], P.y), Vector2(L[i + 1][0], P.y), Vector2(L[i + 1][0], E.y), Vector2(L[i][0], E.y)], [L[i][1], L[i + 1][1], L[i + 1][1], L[i][1]])
static func icone(c: CanvasItem, n: String, x: float, y: float, z: float, k: Color) -> void: c.draw_texture_rect(HudVille.icone(n), Rect2(x, y, z, z), false, k)
static func barre(c: CanvasItem, x: float, y: float, w: float, h: float, v: float, k: Color) -> void:
	v = clampf(v, 0, 1); c.draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.38 * k.a)); c.draw_rect(Rect2(x, y, w, h), Color(1, 1, 1, 0.16 * k.a)); if v > 0.0: c.draw_rect(Rect2(x, y, w * v, h), k)
static func jauge(c: CanvasItem, n: String, x: float, y: float, w: float, v: float, k: Color) -> void: icone(c, n, x, y + 1, 20, Color(1, 1, 1, 0.9)); barre(c, x + 32, y + 9, w, 5, v, k)
static func texte(c: CanvasItem, f: Font, x: float, y: float, v: String, z: int, k := Hud.IVOIRE, al := 0, w := -1.0) -> float:
	v = Touches.txt(v); var l := f.get_string_size(v, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	var p := Vector2(x - (l / 2 if al == 1 else (l if al == 2 else 0.0)), y); c.draw_string_outline(f, p + Vector2(0, 1.5), v, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 5, Color(0, 0, 0, 0.30 * k.a)); c.draw_string(f, p + Vector2(0, 1.5), v, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(0, 0, 0, 0.55 * k.a)); c.draw_string(f, p, v, HORIZONTAL_ALIGNMENT_LEFT, -1, z, k); return l
## une touche du clavier, dessinée ; rend sa largeur. `v` : combien de temps on l'a tenue (0 à 1), en anneau autour
static func large(k: String, h: float) -> float: return maxf(h, Hud.T2.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, int(h * 0.68)).x + h * 0.5)
static func touche(c: CanvasItem, x: float, y: float, k: String, h := 34.0, v := 0.0, a := 1.0) -> float:
	if not _s.has("k"): var t := StyleBoxFlat.new(); t.corner_detail = 5; _s.k = t
	var w := large(k, h); var b: StyleBoxFlat = _s.k; b.set_corner_radius_all(int(h * 0.2)); b.bg_color = Color(0.95, 0.955, 0.965, 0.96 * a); c.draw_style_box(b, Rect2(x, y, w, h)); c.draw_string(Hud.T2, Vector2(x, y + h * 0.74), k, HORIZONTAL_ALIGNMENT_CENTER, w, int(h * 0.68), Color(ENCRE, a))
	if v > 0.0:
		var g := 5.0; var R := Rect2(x - g, y - g, w + g * 2, h + g * 2); var P := PackedVector2Array([Vector2(x + w / 2, R.position.y), Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y), R.position, Vector2(x + w / 2, R.position.y)]); c.draw_rect(R, Color(1, 1, 1, 0.22 * a), false, 3.0); var reste := (R.size.x + R.size.y) * 2 * clampf(v, 0, 1); var O := PackedVector2Array([P[0]])
		for i in 5: var d := P[i].distance_to(P[i + 1]); O.append(P[i].lerp(P[i + 1], minf(1.0, reste / d))); reste -= d; if reste <= 0.0: break
		c.draw_polyline(O, Color(Hud.OR, a), 4.0)
	return w
## ce qu'on peut faire ici : la touche, puis ce qu'elle fait
static func action(c: CanvasItem, x: float, y: float, k: String, tx: String, v := 0.0, a := 1.0) -> void:
	var h := 36.0; var lt := Hud.T2.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x; var w := large(k, h) + 16 + lt; fondu(c, Rect2(x - w / 2 - 90, y - 27, w + 180, 54), 0, a); var l := touche(c, x - w / 2, y - h / 2, k, h, v, a); c.draw_string(Hud.T2, Vector2(x - w / 2 + l + 16, y + 9), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(Hud.IVOIRE, a))
static func aide(c: CanvasItem, x: float, y: float, L: Array, al := 0, a := 0.9) -> void:   # L : [[touche, texte], …]
	var h := 24.0; var w := -22.0; for q in L: w += large(q[0], h) + 9 + Hud.T3.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 22
	x -= w if al == 2 else (w / 2 if al == 1 else 0.0); for q in L: x += touche(c, x, y - 18, q[0], h, 0.0, a * 0.85) + 9; x += texte(c, Hud.T3, x, y, q[1], 19, Color(Hud.IVOIRE, a)) + 22
## un grand titre qui passe : une ligne fine s'ouvre, le nom, une phrase
static func titre(c: CanvasItem, W: float, y: float, h: String, n: String, s: String, a: float, u := 1.0) -> void:
	fondu(c, Rect2(W * 0.12, y - 44, W * 0.76, 190), 0, a * 0.8); texte(c, Hud.T2, W / 2, y, h.to_upper(), 22, Color(Hud.OR, a), 1); texte(c, Hud.T1, W / 2, y + 74, n.to_upper(), 78, Color(Hud.IVOIRE, a), 1, W * 0.7); var l := 150.0 * u; c.draw_rect(Rect2(W / 2 - l, y + 92, l * 2, 2), Color(Hud.OR, a * 0.8)); texte(c, Hud.T3, W / 2, y + 124, s, 25, Color(Hud.IVOIRE, a * 0.92), 1, W * 0.7)
