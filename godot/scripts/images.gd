class_name Images extends RefCounted
## Les vraies photos des menus, prises dans le jeu (outils/photos.gd, tools/art/photos.py), et les pièces de menu qui les montrent.
const PAGES := {   # la photo en haut de chaque page
	"concession": "concession", "garage": "garage", "avocat": "avocat", "effacer": "avocat", "docks": "port", "colis": "port", "fourriere": "fourriere", "commerce": "commerce", "gerant": "commerce", "lieu": "commerce", "pression": "commerce",
	"tailleur": "mode", "penderie": "mode", "salon": "coiffeur", "manger": "resto", "comptoir": "resto", "agence": "ville", "reserve_u": "usine", "stock_u": "usine", "usine": "usine", "usine_vente": "usine", "fournir": "usine", "embauche": "usine", "employe": "usine",
	"rayon_armes": "armurerie", "arme_v": "armurerie", "munitions": "armurerie", "arriere": "armurerie", "horloger": "montres", "montre": "montres", "collection": "montres", "ma_montre": "montres",
	"domaine": "dessous", "patron": "dessous", "trophees": "dessous", "coupe_labo": "qg_labo", "garage_vente": "parking", "registre": "parking", "nuit_amen": "rubis", "nuits": "rubis", "nuit_venue": "rubis", "nuit_vente": "rubis", "fosse_book": "fosse", "golf": "golf", "defi": "sport", "point": "ville", "cartel": "port", "bar_casino": "casino", "caisse_casino": "casino", "casino_jeu": "casino", "secours_costa": "police", "artiste": "rubis", "acces": "ville", "bilan": "qg", "planque": "qg", "receleur": "qg_coffre", "cache": "qg_coffre", "labo": "qg_labo", "atelier_v": "qg_garage"}
const QG := {"plan": "qg", "equipe": "qg_affaires", "pixel": "qg", "telephone": "qg", "argent": "qg_coffre", "bijoux": "qg_coffre", "etabli": "qg_garage", "armes": "qg_garage", "voiture": "qg_garage", "penderie": "mode", "talents": "qg_affaires", "briefing": "ville", "debrief": "ville", "reserve": "qg_labo", "canape": "qg_salon", "bilan": "ville", "atelier": "qg_culture", "rdv": "qg_salon", "blanchir": "commerce", "rue": "ville", "ville": "ville"}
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
## le panneau de droite, commun à la ville et au QG : la photo du lieu, le titre dessus, l'argent. Rend [le haut du contenu, la ligne du titre]
static func panneau(ou: Control, l: float, titre: String, ph: Texture2D) -> Array:
	var f := ColorRect.new(); f.color = Menus.NOIR; f.mouse_filter = Control.MOUSE_FILTER_STOP; ou.add_child(f); f.anchor_left = 1; f.anchor_right = 1; f.anchor_bottom = 1; f.offset_left = -l - 90
	var g := Gradient.new(); g.set_color(0, Color(0, 0, 0, 0)); g.set_color(1, Color(0, 0, 0, 0.55)); var t := GradientTexture2D.new(); t.gradient = g; var o := TextureRect.new(); o.texture = t; o.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; o.stretch_mode = TextureRect.STRETCH_SCALE; o.mouse_filter = Control.MOUSE_FILTER_IGNORE; ou.add_child(o); o.anchor_left = 1; o.anchor_right = 1; o.anchor_bottom = 1; o.offset_left = -l - 290; o.offset_right = -l - 90
	var li := ColorRect.new(); li.color = Hud.OR; ou.add_child(li); li.anchor_left = 1; li.anchor_right = 1; li.anchor_bottom = 1; li.offset_left = -l - 93; li.offset_right = -l - 90
	var h := 262.0 if ph else 118.0
	if ph:
		var i := cadre(ou, ph, 0, 0); i.anchor_left = 1; i.anchor_right = 1; i.offset_left = -l - 90; i.offset_bottom = h - 8; var d := fondu(ou, Menus.NOIR); d.anchor_left = 1; d.anchor_right = 1; d.offset_left = -l - 90; d.offset_bottom = h - 7
	var tl := HBoxContainer.new(); tl.add_theme_constant_override("separation", 18); ou.add_child(tl); tl.anchor_left = 1; tl.anchor_right = 1; tl.offset_left = -l - 48; tl.offset_right = -46; tl.offset_top = h - 98; tl.offset_bottom = h - 20
	var a := Label.new(); a.text = titre; a.add_theme_font_size_override("font_size", 56); a.add_theme_font_override("font", Hud.T1); a.add_theme_color_override("font_color", Color.WHITE); a.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); a.add_theme_constant_override("shadow_offset_y", 2); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; a.size_flags_vertical = Control.SIZE_SHRINK_END; a.clip_text = true; a.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; tl.add_child(a)
	return [h, tl]
