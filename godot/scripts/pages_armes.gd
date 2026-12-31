class_name PagesArmes extends RefCounted
## L'armurier : on lui parle, on regarde une arme de près, on achète, on fait monter des accessoires. m : MenuVille.
const DIT := {"p38": "Vieille comme moi, mais elle part à chaque fois.", "juxta": "Deux coups, un sanglier. Pour la chasse, il n’y a pas mieux à ce prix.", "xd": "Simple, solide. C’est ce que je conseille pour commencer.", "deagle": "Un canon dans la main. Tiens-la à deux mains.", "kdw": "Petite, moche, efficace.", "saiga": "Elle ne fait pas plus de bruit qu’un livre qu’on ferme.", "scorpion": "Ça vide un chargeur avant que tu aies fini ta phrase.", "spas12": "On n’a pas besoin de viser. On a besoin d’être sûr.", "ak74": "Tu peux la laisser dans la boue un an.", "m4a1": "Le haut du panier. Précise, douce, chère.", "sniper": "Pour ceux qui n’aiment pas la foule."}
var m: MenuVille
var jv: JeuVille
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _qui() -> String: return (jv.piece as Armurerie).qui if jv.piece is Armurerie else "L’armurier"
## l'arme en vrai dans un petit cadre ; elle tourne si on la regarde de près
func _image(p: Node, k: String, t: Vector2, tourne := false) -> void:
	var c := SubViewportContainer.new(); c.stretch = true; c.custom_minimum_size = t; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c); var s := SubViewport.new(); s.own_world_3d = true; s.transparent_bg = true; s.msaa_3d = Viewport.MSAA_4X; s.size = t; s.render_target_update_mode = SubViewport.UPDATE_ALWAYS if tourne else SubViewport.UPDATE_ONCE; c.add_child(s)
	var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.75, 0.82, 0.95); e.ambient_light_energy = 0.9; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; w.environment = e; s.add_child(w)
	var o := Node3D.new(); s.add_child(o); var x := MeshInstance3D.new(); x.mesh = Armurerie.modele(k); if x.mesh == null: return
	var a := x.mesh.get_aabb(); x.position = -a.get_center(); o.add_child(x); o.rotation.y = -PI / 2 + (0.0 if tourne else 0.18)
	for q in [[Vector3(-0.7, 0.6, 0), 1.9, Color(1.0, 0.93, 0.82)], [Vector3(-0.3, -2.4, 0), 1.1, Color(0.6, 0.75, 1.0)]]: var l := DirectionalLight3D.new(); l.rotation = q[0]; l.light_energy = q[1]; l.light_color = q[2]; s.add_child(l)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.position = Vector3(0, 0.12, 2); cam.rotation.x = -0.06; cam.size = maxf(a.size.y * 1.25, maxf(a.size.z, 0.3) * 1.12 * t.y / t.x); s.add_child(cam); cam.current = true
	if tourne: var tw := o.create_tween().set_loops(); tw.tween_property(o, "rotation:y", TAU, 9.0).as_relative()
func _prix(k: String) -> float: return float(Campagne.ARSENAL[k][0])
func _a(k: String) -> bool: return k in Campagne.C.armes
## la conversation
func parler() -> void:
	var C: Dictionary = Campagne.C; var n: int = C.armes.size(); var dit := "« Entre. Ici on ne demande pas de papiers, on demande si tu sais t’en servir. »" if n < 3 else ("« Ah, te revoilà. Il me reste deux ou trois choses que tu n’as pas. »" if n < Campagne.ARSENAL.size() else "« Tu as tout pris. Il me reste le chien, et il n’est pas à vendre. »")
	if m.mot: dit = m.mot
	m._face(_qui(), "Armurier", dit, [
		["Montre-moi les pistolets", "Ça tient dans la poche. À partir de %s" % Campagne.eur(_prix("xd")), func(): m.ouvrir("rayon_armes", "poche")],
		["Montre-moi les grosses armes", "Pour le sac : deux au plus sur toi", func(): m.ouvrir("rayon_armes", "sac")],
		["Tu peux améliorer les miennes ?", "Chargeur, compensateur, mécanisme de compétition", func(): m.ouvrir("rayon_armes", "miennes")],
		["Il me faut des balles et un gilet", "Munitions, protection", func(): m.ouvrir("munitions")],
		["Tu as des choses… moins officielles ?", "Fumigènes, brouilleur, charges", func(): m.ouvrir("arriere")],
		["Rien aujourd’hui", "S’en aller", func(): jv.fermer()]])
func rayon() -> void:
	var f := str(m.arg); var K := Campagne.ARSENAL.keys().filter(func(k): return _a(k) if f == "miennes" else (k in Campagne.POCHE) == (f == "poche")); var v := m._page({"poche": "Les pistolets", "sac": "Les grosses armes", "miennes": "Tes armes"}[f], "« Regarde autant que tu veux. Clique sur celle qui te plaît. »", [["Retour", func(): m.ouvrir("armurier")]])
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); v.add_child(g)
	for k in K:
		var b := Button.new(); b.custom_minimum_size = Vector2(412, 232); g.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); m.ouvrir("arme_v", k)); var c := VBoxContainer.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c); _image(c, k, Vector2(388, 138))
		for q in [[Donnees.ARMES[k].n, 25, Hud.IVOIRE], ["À toi" + (" · niveau %d sur 3" % Campagne.mod(k) if Campagne.mod(k) else "") if _a(k) else Campagne.eur(_prix(k)), 23, Color("8fd3a0") if _a(k) else (Hud.OR if Campagne.C.argent >= _prix(k) else Hud.ROUGE.lightened(0.3))]]: var t := m._txt(c, q[0], q[1], Hud.T2, q[2]); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
func arme() -> void:
	var k := str(m.arg); var A := Campagne.arme(k); var poche: bool = k in Campagne.POCHE; var v := m._page(A.n, "« %s »" % DIT.get(k, ""), [["Retour aux armes", func(): m.ouvrir("rayon_armes", "poche" if poche else "sac")], ["Parler à %s" % _qui(), func(): m.ouvrir("armurier")]])
	var b := m._boite(v); _image(b, k, Vector2(780, 300), true)
	for q in [["Puissance", clampf(A.dmg * A.pel / 175.0, 0.05, 1), "%d par balle" % int(A.dmg) if A.pel == 1 else "%d plombs de %d" % [A.pel, int(A.dmg)]], ["Cadence", clampf(A.rpm / 1050.0, 0.05, 1), "automatique" if A.auto else "coup par coup"], ["Précision", clampf(1.0 - A.spr / 0.05, 0.05, 1), ""], ["Discrétion", 1.0 - A.bruit / 3.2, ["silencieuse", "discrète", "bruyante", "tout le quartier l’entend"][clampi(A.bruit, 0, 3)]]]:
		m._couple(b, q[0], q[2]); m._jauge(b, q[1])
	m._couple(b, "Chargeur", "%d balles, %d en réserve" % [int(A.mag), int(A.res)])
	if not _a(k): m._achat(b, "L’acheter", _prix(k), acheter.bind(k), Campagne.C.argent >= _prix(k)); return
	var p: bool = Campagne.C.poche == k if poche else k in Campagne.C.prises; m._b(b, ("Sur toi" if poche else "La laisser à la maison") if p else "La prendre sur toi", func(): Campagne.prendre(k); jv.armes.neuves(); jv.sons.jouer("meca"); m.refaire(), not (p and poche))
	var n := Campagne.mod(k); if n < 3: m._achat(b, "Monter : " + Campagne.MODS[n + 1][0].to_lower(), Campagne.prix_mod(k), monter.bind(k), Campagne.C.argent >= Campagne.prix_mod(k))
	else: m._txt(b, "Entièrement équipée", 22, Hud.T3, Hud.OR)
func acheter(k: String) -> bool:
	if not Campagne.acheter(k): return false
	jv.armes.neuves(); jv.sons.jouer("meca"); Empire.stat("armes", 1); jv.dire("%s : à toi. Touche 1, 2 ou 3 dans la rue pour la sortir" % Donnees.ARMES[k].n, "or"); return true
func monter(k: String) -> bool:
	if not Campagne.modifier(k): return false
	jv.armes.neuves(); jv.sons.jouer("meca"); return true
## refaire le plein : on paie ce qui manque
func prix_balles() -> float:
	var x := 0.0; for a in jv.armes.liste(): var A := Donnees.arme(a); var r: Array = jv.armes.reste(a); x += (40.0 + _prix(a) * 0.002) * clampf(1.0 - (r[0] + r[1]) / float(A.mag + A.res), 0, 1)
	return ceilf(x)
func plein() -> bool:
	var x := prix_balles(); if x <= 0 or not Empire.payer(x, false, "sale"): return false
	jv.V.mun = {}; jv.armes.neuves(); jv.sons.jouer("meca"); return true
func munitions() -> void:
	var v := m._page("Balles et protection", "« Une arme vide, c’est un presse-papier. »", [["Retour", func(): m.ouvrir("armurier")]]); var b := m._boite(v); m._txt(b, "Munitions", 27, Hud.T2, Hud.OR)
	for a in jv.armes.liste(): var A := Donnees.arme(a); var r: Array = jv.armes.reste(a); m._couple(b, A.n, "%d sur %d" % [r[0] + r[1], A.mag + A.res])
	var x := prix_balles(); if x > 0: m._achat(b, "Refaire le plein", x, plein)
	else: m._txt(b, "Tout est plein.", 22, null, Color("8fd3a0"))
	b = m._boite(v); m._txt(b, "Protection", 27, Hud.T2, Hud.OR); var n := Campagne.niv("gilet"); var T: Array = Campagne.AM.gilet.lv; m._couple(b, "Sur toi", T[n][2]); m._couple(b, "État", "%d %%" % int(jv.V.gilet)); if jv.V.gilet < 99: m._achat(b, "Changer les plaques", 350.0, plaques)
	if n + 1 < T.size(): m._achat(b, T[n + 1][2], Campagne.prix("gilet"), func(): return Campagne.ameliorer("gilet"), Campagne.C.argent >= Campagne.prix("gilet"))
func arriere() -> void:
	var v := m._page("L’arrière-boutique", "« Tu n’as rien vu, je n’ai rien vendu. »", [["Retour", func(): m.ouvrir("armurier")]])
	for k in Campagne.CONSO: var Q: Dictionary = Campagne.CONSO[k]; var b := m._boite(v); m._txt(b, Q.n, 27, Hud.T2, Hud.OR); m._txt(b, Q.d, 21, null, Hud.IVOIRE, 780); m._couple(b, "Sur toi", "%d sur %d" % [Campagne.C.conso[k], Q.max]); m._achat(b, "En prendre un de plus", float(Q.prix), func(): return Campagne.acheter_conso(k), Campagne.C.conso[k] < Q.max and Campagne.C.argent >= Q.prix)
func plaques() -> bool:
	if not Empire.payer(350.0, false, "sale"): return false
	jv.V.gilet = 100.0; return true
