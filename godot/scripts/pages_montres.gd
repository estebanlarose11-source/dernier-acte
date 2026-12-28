class_name PagesMontres extends RefCounted
## L'horloger (catalogue, une montre de près) et la collection du gang. m : MenuVille.
var m: MenuVille
var jv: JeuVille
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _image(p: Node, k: String, h: float) -> TextureRect:
	var i := TextureRect.new(); i.texture = Montres.photo(k); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(h, h); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(i); return i
func _grille(v: Node) -> GridContainer: var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); v.add_child(g); return g
## une carte : la photo, la marque, le modèle, une ligne en bas ; on clique dessus
func _carte(g: Node, k: String, bas: String, c: Color, f: Callable) -> void:
	var b := Button.new(); b.custom_minimum_size = Vector2(270, 286); g.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); f.call()); var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12); v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
	_image(v, k, 158); for q in [[Montres.M[k][0], 18, Hud.T4, Color(Hud.IVOIRE, 0.65)], [Montres.M[k][1], 21, Hud.T2, Hud.IVOIRE], [bas, 22, Hud.T2, c]]: var t := m._txt(v, q[0], q[1], q[2], q[3]); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; t.custom_minimum_size.x = 244; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
func horloger() -> void:
	var S: Horlogerie = jv.piece; var v := m._page(S.nom, "« Bienvenue. Prenez votre temps, nous en vendons. »" if Montres.nb() < 5 else "« Quel plaisir de revoir un vrai collectionneur. »", [["Ta collection (%d)" % Montres.nb(), func(): m.ouvrir("collection")]])
	var b: Node = m._ligne(v); b.add_theme_constant_override("separation", 6); var f := str(m.arg) if m.arg is String else ""; m._b(b, "Toutes", func(): m.ouvrir("horloger"), f != "", 19); var L := Montres.marques(); L.sort()
	var h2 := m._ligne(v); h2.add_theme_constant_override("separation", 6); for i in L.size(): m._b(b if i < 4 else h2, L[i], func(): m.ouvrir("horloger", L[i]), f != L[i], 19)
	var g := _grille(v); for k in Montres.M: if f == "" or Montres.M[k][0] == f: _carte(g, k, "Dans ta collection" if Montres.a(k) else Campagne.eur(Montres.prix(k)), Color("8fd3a0") if Montres.a(k) else (Hud.OR if Empire.peut(Montres.prix(k)) else Color(Hud.ROUGE.lightened(0.3), 0.9)), func(): m.ouvrir("montre", k))
	b = m._boite(v, Color(Hud.ROUGE, 0.12)); m._txt(b, "Les vitrines", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); m._txt(b, "Tu montres ton arme et tu casses le verre. L’alarme est reliée au commissariat : tu as moins d’une minute.", 21, null, Hud.IVOIRE, 790); m._b(b, "« Personne ne bouge ! »" if not Campagne.C.armes.is_empty() else "Il te faut une arme", jv.sorties.braquer_horloger, not Campagne.C.armes.is_empty())
func montre() -> void:
	var k := str(m.arg); var Q: Array = Montres.M[k]; var v := m._page(Q[0], "", [["Retour aux vitrines", func(): m.ouvrir("horloger")]] if jv.piece is Horlogerie else [["Retour", func(): m.ouvrir("collection")]]); var b := m._boite(v); _image(b, k, 420); m._txt(b, Q[1], 40, Hud.T1, Hud.OR); m._txt(b, "« %s »" % Q[3], 23, Hud.T4, Hud.IVOIRE, 780)
	m._couple(b, "Prix neuf", Campagne.eur(Montres.prix(k))); m._couple(b, "Livrée", "dans son écrin d’origine"); if Montres.a(k): m._couple(b, "Dans ta collection", "× %d" % Montres.C()[k], Color("8fd3a0"))
	if jv.piece is Horlogerie: m._achat(b, "L’acheter pour la collection", Montres.prix(k), func(): var ok := Montres.acheter(k); m.mot = "« Excellent choix. Je vous la mets dans son écrin. »" if ok else ""; jv.garder(); return ok)
	_porter(b, k)
func _porter(b: Node, k: String) -> void:
	if not Montres.a(k): return
	var p := Montres.portee() == k; m._b(b, "La retirer de ton poignet" if p else "La porter au poignet", func(): Montres.porter("" if p else k); jv.j.montrer(Montres.portee()); jv.sons.jouer("zip"); m.refaire())
func collection() -> void:
	var L := Montres.miennes(); var D := Montres.dehors(); var v := m._page("Ta collection", "%s sur %d modèles. Valeur : %s." % [("%d montres" % L.size()) if L.size() != 1 else "Une montre", Montres.M.size(), Campagne.eur(Montres.valeur())] if L else "Rien encore. Les horlogers en vendent, les villas et le golf en cachent.", [["Retour à la boutique", func(): m.ouvrir("horloger")]] if jv.piece is Horlogerie else [])
	if D:
		var b := m._boite(v, Color(Hud.OR, 0.1)); m._txt(b, "Pas encore rangées", 26, Hud.T2, Hud.OR); m._txt(b, "Dans ton sac ou à la planque. Garde-les, ou revends-les au téléphone à monsieur Anselme.", 20, null, Color(Hud.IVOIRE, 0.75), 780)
		for k in D: var h := m._ligne(b); _image(h, k, 74); m._etire(m._txt(h, "%s%s" % [Montres.nom(k), " × %d" % D[k] if D[k] > 1 else ""], 23)); m._b(h, "Garder", func(): if Montres.garder(k): jv.sons.jouer("ok"); m.mot = "Elle rejoint ta collection."; jv.garder(); m.refaire())
	if L:
		var g := _grille(v); for k in L: _carte(g, k, ("À ton poignet" if Montres.portee() == k else Campagne.eur(Montres.prix(k))) + (" × %d" % Montres.C()[k] if Montres.C()[k] > 1 else ""), Hud.OR, func(): m.ouvrir("ma_montre", k))
func ma_montre() -> void:
	var k := str(m.arg); if not Montres.a(k): m.ouvrir("collection"); return
	var Q: Array = Montres.M[k]; var v := m._page(Q[0], "", [["Retour à la collection", func(): m.ouvrir("collection")]]); var b := m._boite(v); _image(b, k, 420); m._txt(b, Q[1], 40, Hud.T1, Hud.OR); m._txt(b, "« %s »" % Q[3], 23, Hud.T4, Hud.IVOIRE, 780); m._couple(b, "Valeur neuve", Campagne.eur(Montres.prix(k))); m._couple(b, "Revente", Campagne.eur(Campagne.revente(k))); _porter(b, k)
	m._b(b, "La sortir pour la revendre", func(): Montres.sortir(k); jv.j.montrer(Montres.portee()); m.mot = "Elle est à la planque, prête à être vendue."; jv.garder(); m.ouvrir("collection"))
