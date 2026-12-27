class_name Cadre extends RefCounted
## Les cadres bleu nuit de l'image de référence, communs à l'écran de la ville et à celui des braquages.
const FOND := Color(0.035, 0.07, 0.11, 0.90)
const BORD := Color(0.20, 0.42, 0.60, 0.85)
const HALO := Color(0.10, 0.30, 0.50, 0.38)
const CIEL := Color("5cc4f0")
const VIE := Color("e2473d")
const GILET := Color("4f7fd0")
static var _s := {}
static func style(ombre := 12, marge := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new(); b.bg_color = FOND; b.border_color = BORD; b.set_border_width_all(2); b.set_corner_radius_all(8); b.shadow_color = HALO; b.shadow_size = ombre; b.corner_detail = 6; b.set_content_margin_all(marge); return b
static func boite(c: CanvasItem, x: float, y: float, w: float, h: float, a := 1.0) -> void:
	if not _s.has("b"): _s.b = style()
	var b: StyleBoxFlat = _s.b; b.bg_color = Color(FOND, FOND.a * a); b.border_color = Color(BORD, BORD.a * a); b.shadow_color = Color(HALO, HALO.a * a); c.draw_style_box(b, Rect2(x, y, w, h))
static func tete(c: CanvasItem, x: float, y: float, w: float, a := 1.0) -> void:   # le bandeau d'un panneau
	if not _s.has("t"): var t := style(0); t.set_border_width_all(0); t.corner_radius_bottom_left = 0; t.corner_radius_bottom_right = 0; _s.t = t
	var b: StyleBoxFlat = _s.t; b.bg_color = Color(0.09, 0.20, 0.30, 0.9 * a); c.draw_style_box(b, Rect2(x + 2, y + 2, w - 4, 40))
static func icone(c: CanvasItem, n: String, x: float, y: float, z: float, k: Color) -> void: c.draw_texture_rect(HudVille.icone(n), Rect2(x, y, z, z), false, k)
static func jauge(c: CanvasItem, n: String, x: float, y: float, w: float, v: float, k: Color) -> void:
	icone(c, n, x, y, 24, k); c.draw_rect(Rect2(x + 34, y + 6, w, 13), Color(0.25, 0.32, 0.40, 0.6)); c.draw_rect(Rect2(x + 34, y + 6, w * clampf(v, 0, 1), 13), k)
