class_name Images extends RefCounted
## Les vraies photos des menus, prises dans le jeu (outils/photos.gd, tools/art/photos.py), et les pièces de menu qui les montrent.
const PAGES := {   # la photo en haut de chaque page
	"concession": "concession", "garage": "garage", "avocat": "avocat", "effacer": "avocat", "docks": "port", "colis": "port", "fourriere": "fourriere", "commerce": "commerce", "gerant": "commerce", "lieu": "commerce", "pression": "commerce",
	"tailleur": "mode", "penderie": "mode", "salon": "coiffeur", "manger": "resto", "comptoir": "resto", "agence": "ville", "reserve_u": "usine", "stock_u": "usine", "prod": "qg_labo", "semis": "qg_culture", "graines": "qg_culture", "gamme": "qg_labo", "tournee": "ville", "palier": "hangar", "direction": "siege", "stock_l": "qg_labo", "usine": "usine", "usine_vente": "usine", "fournir": "usine", "embauche": "usine", "employe": "usine",
	"rayon_armes": "armurerie", "arme_v": "armurerie", "munitions": "armurerie", "arriere": "armurerie", "horloger": "montres", "montre": "montres", "collection": "montres", "ma_montre": "montres",
	"domaine": "dessous", "patron": "dessous", "trophees": "dessous", "coupe_labo": "qg_labo", "garage_vente": "parking", "registre": "parking", "nuit_amen": "rubis", "nuits": "rubis", "nuit_venue": "rubis", "nuit_vente": "rubis", "fosse_book": "fosse", "golf": "golf", "defi": "sport", "point": "ville", "cartel": "port", "bar_casino": "casino", "caisse_casino": "casino", "casino_jeu": "casino", "secours_costa": "police", "artiste": "rubis", "acces": "ville", "bilan": "qg", "planque": "qg", "receleur": "qg_coffre", "cache": "qg_coffre", "labo": "qg_labo", "atelier_v": "qg_garage"}
const QG := {"ordi": "qg_affaires", "plan": "qg", "equipe": "qg_affaires", "pixel": "qg", "telephone": "qg", "argent": "qg_coffre", "bijoux": "qg_coffre", "etabli": "qg_garage", "armes": "qg_garage", "voiture": "qg_garage", "penderie": "mode", "talents": "qg_affaires", "briefing": "ville", "debrief": "ville", "reserve": "qg_labo", "canape": "qg_salon", "bilan": "ville", "atelier": "qg_culture", "semis": "qg_culture", "graines": "qg_culture", "gamme": "qg_labo", "tournee": "qg_garage", "palier": "qg", "direction": "qg_affaires", "stock_l": "qg_labo", "rdv": "qg_salon", "blanchir": "commerce", "rue": "ville", "ville": "ville"}
static func de(f: String) -> Texture2D: var p := "res://assets/ui/%s.webp" % f; return load(p) if ResourceLoader.exists(p) else null
static func lieu(k: String) -> Texture2D: return de("lieux/x_" + k)
static func auto(m: String) -> Texture2D: return de("autos/" + m)
static func logement(k: String) -> Texture2D: return de("int/%s_%s" % [k, Styles.de(k) if Immo.B(k).a_moi and Styles.de(k) else "signature"])
static func page(id: String, arg) -> Texture2D:
	if id in ["bien", "interieur"] and arg is String: return logement(arg)
	if id == "tuning" or id == "voiture": return de("lieux/parking")
	if id in ["nuits", "nuit_vente", "nuit_venue"] and str(arg) == "hotel": return de("aff/hotel")
	if id == "secours_accueil": return de("lieux/" + (str(arg) if str(arg) in ["police", "caserne"] else "hopital"))
	return de("lieux/" + PAGES[id]) if PAGES.has(id) else null
## une photo aux coins nets, recadrée, qui ne bloque pas la souris
static func cadre(p: Node, t: Texture2D, w: float, h: float) -> TextureRect:
	var i := TextureRect.new(); i.texture = t; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; i.custom_minimum_size = Vector2(w, h); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.clip_contents = true; p.add_child(i); return i
static func fondu(p: Node, bas: Color, haut := 0.0) -> TextureRect:   # un dégradé vertical par-dessus la photo
	var g := Gradient.new(); g.set_color(0, Color(bas, haut)); g.set_color(1, bas); g.add_point(0.45, Color(bas, maxf(haut, 0.12))); var t := GradientTexture2D.new(); t.gradient = g; t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1); var r := TextureRect.new(); r.texture = t; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_SCALE; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(r); return r
const NUIT := Color(0.022, 0.025, 0.031)
static var _vo: ShaderMaterial
static func _voile() -> ShaderMaterial:   # la photo se fond dans le panneau, en bas et vers la scène
	if _vo == null: var c := Shader.new(); c.code = "shader_type canvas_item; void fragment() { COLOR.a *= smoothstep(1.0, 0.35, UV.y) * smoothstep(0.0, 0.34, UV.x) * 0.92; }"; _vo = ShaderMaterial.new(); _vo.shader = c
	return _vo
## la page qu'on ouvre glisse depuis la droite ; une page refaite sur place ne bouge pas
static func entrer(ou: Control) -> void:
	if not ou.is_inside_tree(): return
	ou.modulate.a = 0.0; ou.position.x = 46.0; var t := ou.create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.tween_property(ou, "modulate:a", 1.0, 0.16); t.tween_property(ou, "position:x", 0.0, 0.24)
## un bouton du bas, avec sa touche dessinée à droite
static func avec_touche(b: Button, k: String) -> Button:
	var p := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0.95, 0.955, 0.965, 0.94); s.set_corner_radius_all(5); s.content_margin_left = 9; s.content_margin_right = 9; p.add_theme_stylebox_override("panel", s); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new(); l.text = k; l.add_theme_font_override("font", Hud.T2); l.add_theme_font_size_override("font_size", 19); l.add_theme_color_override("font_color", Cadre.ENCRE); p.add_child(l); b.add_child(p); var w := Hud.T2.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 18
	p.anchor_left = 1; p.anchor_right = 1; p.anchor_top = 0.5; p.anchor_bottom = 0.5; p.offset_left = -w - 16; p.offset_right = -16; p.offset_top = -14; p.offset_bottom = 14; b.custom_minimum_size.x = Hud.T2.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x + 22 + 14 + w + 16; return b
## le panneau de droite, commun à la ville et au QG : la photo du lieu, le titre dessus, l'argent. Rend [le haut du contenu, la ligne du titre]
static func panneau(ou: Control, l: float, titre: String, ph: Texture2D) -> Array:
	var f := ColorRect.new(); f.color = Color(0, 0, 0, 0); f.mouse_filter = Control.MOUSE_FILTER_STOP; ou.add_child(f); f.anchor_left = 1; f.anchor_right = 1; f.anchor_bottom = 1; f.offset_left = -l - 90
	# le fond : du verre fumé qui s'efface vers la scène, sans bord
	var g := Gradient.new(); g.set_color(0, Color(NUIT, 0.0)); g.set_color(1, Color(NUIT, 0.95)); g.add_point(0.26, Color(NUIT, 0.90)); var t := GradientTexture2D.new(); t.gradient = g; var o := TextureRect.new(); o.texture = t; o.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; o.stretch_mode = TextureRect.STRETCH_SCALE; o.mouse_filter = Control.MOUSE_FILTER_IGNORE; ou.add_child(o); o.anchor_left = 1; o.anchor_right = 1; o.anchor_bottom = 1; o.offset_left = -l - 330
	var h := 270.0 if ph else 132.0
	if ph:
		var i := cadre(ou, ph, 0, 0); i.anchor_left = 1; i.anchor_right = 1; i.offset_left = -l - 330; i.offset_bottom = h + 30; i.material = _voile()
	var tl := HBoxContainer.new(); tl.add_theme_constant_override("separation", 18); ou.add_child(tl); tl.anchor_left = 1; tl.anchor_right = 1; tl.offset_left = -l - 48; tl.offset_right = -46; tl.offset_top = h - 108; tl.offset_bottom = h - 22
	var tr := ColorRect.new(); tr.color = Hud.OR; tr.mouse_filter = Control.MOUSE_FILTER_IGNORE; ou.add_child(tr); tr.anchor_left = 1; tr.anchor_right = 1; tr.offset_left = -l - 48; tr.offset_right = -l + 6; tr.offset_top = h - 18; tr.offset_bottom = h - 15
	var a := Label.new(); a.text = titre.to_upper(); a.add_theme_font_size_override("font_size", 66); a.add_theme_font_override("font", Hud.T1); a.add_theme_color_override("font_color", Color.WHITE); a.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55)); a.add_theme_constant_override("shadow_offset_y", 2); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; a.size_flags_vertical = Control.SIZE_SHRINK_END; a.clip_text = true; a.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; tl.add_child(a)
	return [h, tl]
