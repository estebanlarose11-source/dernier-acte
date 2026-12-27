class_name MenuVille extends CanvasLayer
## Les pages qu'on ouvre dehors : téléphone, carte, gérants, coins de vente, commerces, garages, tailleur, boîtes, avocat, arrestation.
const L := 860.0
var jv: JeuVille
var racine := Control.new()
var th := Theme.new()
var id := ""
var arg = null
var mot := ""
var fermable := true
func _init(v: JeuVille) -> void: jv = v; layer = 5; process_mode = PROCESS_MODE_ALWAYS
func _ready() -> void: Hud.polices(); add_child(racine); racine.mouse_filter = Control.MOUSE_FILTER_IGNORE; racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); racine.theme = th; Menus.styles(th)
func fermer() -> void:
	id = ""; mot = ""; fermable = true; _vider()
func _vider() -> void:
	for c in racine.get_children(): racine.remove_child(c); c.queue_free()
func ouvrir(k: String, a = null) -> void:
	if k != id: mot = ""; _sur = ""
	id = k; arg = a; fermable = not k in ["arrete", "caid"]; _vider(); call("_" + k)
func refaire() -> void: if id: ouvrir(id, arg)

# ───── pièces
func _txt(p: Node, t: String, z := 23, f: Font = null, c := Hud.IVOIRE, w := 0.0) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", z); l.add_theme_font_override("font", f if f else Hud.T3); l.add_theme_color_override("font_color", c); if w > 0: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w
	p.add_child(l); return l
func _b(p: Node, t: String, f: Callable, ok := true, z := 24) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", z); b.add_theme_font_override("font", Hud.T2); b.disabled = not ok; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); f.call()); return b
func _achat(p: Node, t: String, x: float, f: Callable, ok := true) -> void:
	var b := _b(p, "%s   %s" % [t, Campagne.gros(x)], _acheter.bind(f), ok and Empire.peut(x)); if not b.disabled: b.add_theme_color_override("font_color", Hud.OR)
func _acheter(f: Callable) -> void: jv.sons.jouer("billets" if f.call() else "non"); refaire()
func _page(titre: String, sous := "", pied := []) -> VBoxContainer:
	var g := Gradient.new(); g.set_color(0, Color(0.012, 0.018, 0.04, 0.0)); g.set_color(1, Color(0.012, 0.018, 0.04, 0.96)); g.add_point(0.2, Color(0.012, 0.018, 0.04, 0.93)); var t := GradientTexture2D.new(); t.gradient = g; var r := TextureRect.new(); r.texture = t; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; racine.add_child(r); r.anchor_left = 1; r.anchor_right = 1; r.anchor_bottom = 1; r.offset_left = -L - 260; r.offset_right = 0
	var h := HBoxContainer.new(); racine.add_child(h); h.anchor_left = 1; h.anchor_right = 1; h.offset_left = -L - 40; h.offset_right = -50; h.offset_top = 36; _etire(_txt(h, titre, 54, Hud.T1)); var ar := VBoxContainer.new(); ar.add_theme_constant_override("separation", -4); h.add_child(ar); _txt(ar, Campagne.gros(Campagne.C.argent), 36, Hud.T1, Hud.OR).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; if jv.V.propre > 0: _txt(ar, "propre : " + Campagne.gros(jv.V.propre), 19, Hud.T3, Color("a8d8a0"))
	var sc := ScrollContainer.new(); racine.add_child(sc); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.anchor_left = 1; sc.anchor_right = 1; sc.anchor_bottom = 1; sc.offset_left = -L - 40; sc.offset_right = -40; sc.offset_top = 126; sc.offset_bottom = -112
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); v.custom_minimum_size.x = L - 20; sc.add_child(v); if sous: _txt(v, sous, 22, Hud.T3, Color(Hud.IVOIRE, 0.85), L - 20)
	if mot: _txt(v, mot, 25, Hud.T4, Hud.OR, L - 20)
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 12); racine.add_child(f); f.anchor_left = 1; f.anchor_right = 1; f.anchor_top = 1; f.anchor_bottom = 1; f.offset_left = -L - 40; f.offset_right = -50; f.offset_top = -92; f.offset_bottom = -34
	for q in pied: _b(f, q[0], q[1], q[2] if q.size() > 2 else true, 26)
	if fermable: var b := _b(f, "Fermer  (Échap)", jv.fermer, true, 26); if Input.get_connected_joypads(): b.grab_focus()
	return v
func _etire(l: Control) -> Control: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return l
func _boite(p: Node, c := Color(1, 0.95, 0.85, 0.05)) -> VBoxContainer: var a := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = c; s.content_margin_left = 20; s.content_margin_right = 20; s.content_margin_top = 12; s.content_margin_bottom = 13; a.add_theme_stylebox_override("panel", s); p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); a.add_child(v); return v
func _ligne(p: Node) -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); p.add_child(h); return h
func _couple(p: Node, a: String, z: String, c := Hud.IVOIRE) -> void: var h := _ligne(p); _etire(_txt(h, a, 22, null, Color(Hud.IVOIRE, 0.8))); _txt(h, z, 23, Hud.T2, c)
func _jauge(p: Node, a: float, c := Hud.OR) -> void:
	var b := ProgressBar.new(); b.show_percentage = false; b.max_value = 1.0; b.value = clampf(a, 0, 1); b.custom_minimum_size.y = 8; for q in [["background", Color(0, 0, 0, 0.5)], ["fill", c]]: var s := StyleBoxFlat.new(); s.bg_color = q[1]; b.add_theme_stylebox_override(q[0], s)
	p.add_child(b)

# ───── pause, téléphone, carte
func _pause() -> void:
	var v := _page("Pause", "La ville t’attend. Ta partie s’enregistre toute seule." if not Reseau.a_plusieurs() else "La rue continue pendant que ce menu est ouvert.", ([["Sauvegarder", func(): Reseau.sauver(); mot = "Sauvegardé, %s." % Sauvegarde.date(Time.get_unix_time_from_system()); refaire()]] if Reseau.role == "hote" else []) + [["Quitter vers le titre", jv.quitter]]); var b := _boite(v); for q in [["Z Q S D", "marcher, conduire"], ["Maj / C", "courir, marcher sans bruit"], ["E", "agir, garder appuyé"], ["F", "monter, voler une voiture, descendre"], ["V", "changer de vue"], ["T  ·  M", "téléphone, carte"], ["R  ·  K", "radio, klaxon"]]: _couple(b, q[1].capitalize(), q[0], Hud.OR)
	var h := _ligne(v); _txt(h, "Souris", 23, Hud.T2, Hud.OR); var s := HSlider.new(); s.min_value = 0.3; s.max_value = 2.5; s.step = 0.05; s.value = Reglages.v.souris; s.custom_minimum_size = Vector2(320, 30); h.add_child(s); s.value_changed.connect(func(x): Reglages.v.souris = x; Reglages.garder())
	h = _ligne(v); _txt(h, "Musique", 23, Hud.T2, Hud.OR); var s2 := HSlider.new(); s2.max_value = 1.0; s2.step = 0.02; s2.value = Reglages.v.musique; s2.custom_minimum_size = Vector2(320, 30); h.add_child(s2); s2.value_changed.connect(func(x): Reglages.v.musique = x; jv.sons.regler(); Reglages.garder())
	h = _ligne(v); _txt(h, "Flou de mouvement", 23, Hud.T2, Hud.OR); var s3 := HSlider.new(); s3.max_value = 1.0; s3.step = 0.05; s3.value = Reglages.v.flou_mvt; s3.custom_minimum_size = Vector2(320, 30); h.add_child(s3); s3.value_changed.connect(func(x): Reglages.v.flou_mvt = x; Reglages.garder())
func _telephone() -> void:
	if jv.detenu: _avocat(); return
	var V = jv.V; var v := _page("Téléphone", "%s, %s" % [Empire.jour_nom().capitalize(), jv.heure_txt()], [["Voir la carte", func(): ouvrir("carte")]])
	var D := Empire.briefing(); var b := _boite(v); _txt(b, "Pixel", 25, Hud.T2, Hud.OR); for t in (D.ce_soir + D.chaud + D.manque).slice(0, 5): _txt(b, "·  " + t, 21, null, Hud.IVOIRE, L - 70)
	var J = Sauvegarde.journal(5); if J: b = _boite(v); _txt(b, "Journal du gang", 25, Hud.T2, Hud.OR)
	for q in J: _txt(b, "%s   %s" % [q[0], q[1]], 20, null, Color(Hud.IVOIRE, 0.85), L - 70)
	if Reseau.actif():
		b = _boite(v); _txt(b, "Mes amis", 25, Hud.T2, Hud.OR)
		if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES: var c: Array = Reseau.invitation(); _couple(b, c[1], c[0], Hud.OR)
		if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES:
			if Reseau.loin.etat != "ouvert": _txt(b, Reseau.loin.mot if Reseau.loin.mot else "Un ami est chez lui ? Il lui faut un code Internet.", 20, null, Color(Hud.IVOIRE, 0.8), L - 70); _b(_ligne(b), "Inviter à distance", Reseau.ouvrir_loin, Reseau.loin.etat != "cherche", 20)
		for a in Reseau.amis.values():
			var h2 := _ligne(b); var la: Dictionary = jv.coop.A.get(a.i, {}); var ou := "à la planque" if la.is_empty() else ("dans un bâtiment" if la.dans != -1 else "%s, à %d m" % [Ville.quartier(la.p.x, la.p.z), int(la.p.distance_to(jv.ici()))]); _etire(_txt(h2, "%s : %s" % [a.n, ou], 22, null, Reseau.COUL[a.i]))
			_b(h2, "Le rejoindre", func(): jv.gps = la.p; jv.coop.suivi = a.i; jv.fermer(), not la.is_empty() and la.dans == -1, 20)
			for x in [100.0, 1000.0]: _b(h2, "Donner %d €" % int(x), func(): if Reseau.gang.donner(a.i, x): jv.sons.jouer("billets"); mot = "%s a reçu %s." % [a.n, Campagne.eur(x)]; refaire(), Campagne.C.argent >= x, 20)
	b = _boite(v); var hi := _ligne(b); var ci := VBoxContainer.new(); _etire(ci); hi.add_child(ci); _txt(ci, "Valmère Immobilier", 25, Hud.T2, Hud.OR); _txt(ci, "%d logement%s à toi, %d à vendre en ville." % [Immo.a_moi().size(), "s" if Immo.a_moi().size() > 1 else "", Immo.BIENS.size() - Immo.a_moi().size()], 20, null, Color(Hud.IVOIRE, 0.75), 520); _b(hi, "Voir les logements", func(): ouvrir("agence"))
	b = _boite(v); _txt(b, "Taxi", 25, Hud.T2, Hud.OR); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); b.add_child(g)
	for k in ["planque", "garage", "bijouterie", "neon", "velvet", "avocat", "concession", "tailleur", "kebab", "sport", "port", "fourriere"]: var p: Vector3 = jv.place_de(k)[0]; _b(g, "%s   %s" % [CarteVille.nom(k), Campagne.eur(jv.prix_taxi(p))], func(): jv.taxi(p, CarteVille.nom(k)), jv.vie.etoiles == 0 and Empire.peut(jv.prix_taxi(p)), 21)
	for k in Immo.a_moi(): var p: Vector3 = jv.place_de(k)[0]; _b(g, "%s   %s" % [Immo.BIENS[k].n, Campagne.eur(jv.prix_taxi(p))], func(): jv.taxi(p, Immo.BIENS[k].n), jv.vie.etoiles == 0 and Empire.peut(jv.prix_taxi(p)), 21)
	for k in Empire.POINTS: if V.points[k].equipe or k == "halles": var p = jv.point(k); _b(g, "%s   %s" % [Empire.POINTS[k].n, Campagne.eur(jv.prix_taxi(p))], func(): jv.taxi(p, Empire.POINTS[k].n), jv.vie.etoiles == 0 and Empire.peut(jv.prix_taxi(p)), 21)
	b = _boite(v); var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Une voiture du gang", 25, Hud.T2, Hud.OR); _txt(c, "Une Dacia Logan sans histoire, garée au coin de la rue." if Progression.acces("equipe") else Progression.manque("equipe"), 20, null, Color(Hud.IVOIRE, 0.75), 520); _b(h, "Appeler", _fonction, Progression.acces("equipe") and jv.auto == null and jv.piece == null)
	var qq := Ville.quartier(jv.ici().x, jv.ici().z)
	if Empire.chaleur(qq) >= 10:
		b = _boite(v); _txt(b, "Le commissaire Vasseur", 25, Hud.T2, Hud.OR); _txt(b, ("%s : la police y tourne à %d sur 100. Contre une enveloppe, il envoie ses hommes ailleurs, une fois par jour." % [qq, int(Empire.chaleur(qq))]) if Progression.acces("commissaire") else Progression.manque("commissaire"), 21, null, Color(Hud.IVOIRE, 0.88), L - 70)
		if Progression.acces("commissaire"): _achat(_ligne(b), "Déjà vu aujourd’hui" if V.arrose == V.jour else "Donner l’enveloppe", Empire.prix_silence(qq), Empire.acheter_silence.bind(qq), V.arrose != V.jour)
	b = _boite(v); var hg := _ligne(b); var cg := VBoxContainer.new(); _etire(cg); hg.add_child(cg); _txt(cg, "Le cartel et les bandes", 25, Hud.T2, Hud.OR); var fach := Bandes.GANGS.keys().filter(func(g): return Bandes.etat(g).haine >= Bandes.CHERCHE and not Bandes.treve(g)); _txt(cg, "%s te cherchent." % " et ".join(fach.map(func(g): return Bandes.GANGS[g].n)) if fach else "Vendre en gros, et savoir qui tient quoi.", 20, null, Color(Hud.IVOIRE, 0.75), 520); _b(hg, "Voir", func(): ouvrir("cartel"))
	b = _boite(v); var ha := _ligne(b); var ca := VBoxContainer.new(); _etire(ca); ha.add_child(ca); _txt(ca, "Accès volés", 25, Hud.T2, Hud.OR); var tas := Acces.SORTES.keys().filter(func(q): return Acces.nb(q) > 0); _txt(ca, ", ".join(tas.map(func(q): return "%s × %d" % [Acces.SORTES[q].n, Acces.nb(q)])) if tas else "Codes, dossiers, fréquences : ce qui dort dans les bureaux.", 20, null, Color(Hud.IVOIRE, 0.75), 520); _b(ha, "Voir", func(): ouvrir("acces"))
	b = _boite(v); _txt(b, "Le fourgon blindé Valgarde", 25, Hud.T2, Hud.OR); for t in jv.fourgon.resume(): _txt(b, t, 21, null, Color(Hud.IVOIRE, 0.88), L - 70)
	if V.fourn.ouvert: b = _boite(v); _txt(b, "Le contact du club", 25, Hud.T2, Hud.OR); _txt(b, "Cocaïne très pure, livrée à la planque. Encore %d g aujourd’hui." % int(Empire.fourn_reste()), 21); h = _ligne(b); for q in [25.0, 50.0, 150.0]: _achat(h, "%d g" % int(q), q * Empire.FOURN[1], func(): return Empire.acheter_fourn(q), Empire.fourn_reste() >= q)
	if V.vip: b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Contrat VIP : %s" % V.vip.qui, 25, Hud.T2, Hud.OR); _txt(b, "%d %s de %s, %s au moins, avant 5 h. Il paie %s." % [int(V.vip.g), Empire.DROGUES[V.vip.d].u, Empire.DROGUES[V.vip.d].n.to_lower(), Empire.qualite(V.vip.pur), Campagne.eur(V.vip.prix)], 21, null, Hud.IVOIRE, L - 70); var pv = jv.point(V.vip.ou); _b(b, "Livrer maintenant" if pv.distance_to(jv.ici()) < 30 else "Me guider jusqu’à lui", _vip.bind(pv))
## le cartel achète en gros ; en dessous, les trois bandes
func _cartel() -> void:
	var V = jv.V; var G := jv.gangs; var v := _page("Le cartel", "Ils achètent tout, d’un coup, moins cher que dans la rue. Tu charges un Duster devant la planque et tu le conduis au rendez-vous."); var b := _boite(v, Color(Hud.OR, 0.08)); _couple(b, "Leur confiance", "+ %d %% sur les prix" % int(V.cartel / 4.0), Hud.OR); _jauge(b, V.cartel / 100.0)
	if not Progression.acces("cartel"): _txt(b, Progression.manque("cartel"), 21, Hud.T4, Hud.ROUGE.lightened(0.3), L - 70)
	elif V.convoi != null:
		var c: Dictionary = V.convoi; _txt(b, "En route : %d %s de %s, %s. Il reste %d h." % [int(c.g), Empire.DROGUES[c.d].u, Empire.DROGUES[c.d].n.to_lower(), Campagne.eur(c.prix), maxi(0, ceili(float(c.get("limite", 0.0)) - Empire.temps()))], 22, null, Hud.IVOIRE, L - 70); var h := _ligne(b)
		if G.a_moi_convoi(): _b(h, "Me guider au rendez-vous", func(): jv.gps = G.rdv(); jv.fermer())
		_b(h, "Tout annuler", func(): G.annuler(); mot = "« On n’aime pas attendre pour rien. »"; refaire())
	elif V.drogue.is_empty(): _txt(b, "Il n’y a rien à vendre à la planque. Rapporte de la marchandise de la campagne.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70)
	else: for d in V.drogue:
		var lot: float = Empire.DROGUES[d].caisse; var g: float = floorf(V.drogue[d].g); _txt(b, "%s, %s : %d %s à la planque" % [Empire.DROGUES[d].n, Empire.qualite(V.drogue[d].pur), int(g), Empire.DROGUES[d].u], 22)
		if g < lot: _txt(b, "Il leur en faut au moins %d." % int(lot), 20, null, Color(Hud.IVOIRE, 0.65)); continue
		var h := _ligne(b); for q in ([lot, g] if g < lot * 3 else [lot, floorf(g / 2), g]): _b(h, "%d : %s" % [int(q), Campagne.eur(Empire.offre_cartel(d, q))], func(): if G.charger(d, q): jv.sons.jouer("sac"); jv.fermer(); jv.dire("Le Duster est chargé, devant la planque. Cinq heures pour livrer", "or"), jv.auto == null, 21)
	for g in Bandes.GANGS:
		var Q: Dictionary = Bandes.GANGS[g]; b = _boite(v); var h := _ligne(b); _etire(_txt(h, Q.n, 26, Hud.T2, Color(Q.coul).lightened(0.25))); _txt(h, Bandes.humeur(g), 21, null, Color(Hud.IVOIRE, 0.85)); var C := Bandes.coins(g); _txt(b, "Chef : %s. %s" % [Q.chef, "Ils tiennent %s." % ", ".join(C.map(func(k): return Empire.POINTS[k].n)) if C else "Ils ne tiennent aucun coin."], 20, null, Color(Hud.IVOIRE, 0.75), L - 70); _jauge(b, Bandes.etat(g).haine / 100.0, Hud.ROUGE)
## face à une bande : payer, menacer, ou se battre
func _clan() -> void:
	var g: String = arg.g; var k: String = arg.k; var Q: Dictionary = Bandes.GANGS[g]; var G := jv.gangs; var coin: bool = arg.r == "coin"; var h: float = Bandes.etat(g).haine; var v := _page(Q.n, "« On ne se connaît pas. Dis vite ce que tu veux. »" if h < 16 else ("« Tu as du culot de venir ici. »" if h < Bandes.CHERCHE else "« Donne-moi une raison de ne pas te sortir d’ici. »")); var b := _boite(v)
	_couple(b, "Ce qu’ils pensent de toi", Bandes.humeur(g)); _jauge(b, h / 100.0, Hud.ROUGE)
	b = _boite(v); _txt(b, "La paix, trois jours", 25, Hud.T2, Hud.OR); _txt(b, "Ils n’attaquent plus tes coins et ne te cherchent plus. Tu peux même vendre chez eux.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70); _achat(b, "Payer la trêve", Bandes.prix_treve(g), Bandes.faire_treve.bind(g), not Bandes.treve(g))
	if coin and Bandes.tient(k): b = _boite(v); _txt(b, "%s, pour de bon" % Empire.POINTS[k].n, 25, Hud.T2, Hud.OR); _txt(b, "Ils s’en vont sans histoire. À toi d’y mettre tes vendeurs.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70); _achat(b, "Racheter le coin", Bandes.prix_coin(k), func(): return _racheter(k))
	b = _boite(v); _txt(b, "Autrement", 25, Hud.T2, Hud.OR); var l := _ligne(b)
	if coin: _b(l, "Leur dire de dégager (%d %%)" % int(Bandes.chance_peur(g, G.longue()) * 100), _degager.bind(k), int(Bandes.etat(g).dit) != int(jv.V.jour))
	_b(l, "Frapper le premier", func(): jv.fermer(); G.colere(arg.r, k))
	_txt(b, "Une arme longue à la main les impressionne. Si ça tourne mal, ils se battent tous.", 20, null, Color(Hud.IVOIRE, 0.65), L - 70)
func _racheter(k: String) -> bool:
	if not Bandes.racheter(k): return false
	jv.gangs.partir(k); jv.dire("%s est libre" % Empire.POINTS[k].n, "or"); jv.fermer.call_deferred(); return true
func _degager(k: String) -> void:
	var x := jv.gangs.intimider(k); jv.fermer(); jv.dire("« C’est bon… On s’en va. »" if x == 1 else "« T’es sérieux, là ? »", "or" if x == 1 else "bad"); if x == 1: jv.sons.jouer("ok")
## ce qu'on a volé dans les bureaux, à quoi ça sert, et où en trouver d'autres
func _acces() -> void:
	var v := _page("Accès volés", "Les sociétés de Valmère gardent des choses qui valent plus que des billets.", [["Retour au téléphone", func(): ouvrir("telephone")]]); var V = jv.V; var b: Node
	for k in Acces.SORTES:
		var S: Dictionary = Acces.SORTES[k]; b = _boite(v, Color(Hud.OR, 0.1) if Acces.nb(k) else Color(1, 0.95, 0.85, 0.05)); var h := _ligne(b); _etire(_txt(h, S.n, 25, Hud.T2, Hud.OR)); _txt(h, "%d sur %d" % [Acces.nb(k), Acces.MAX], 23, Hud.T2, Hud.IVOIRE if Acces.nb(k) else Color(Hud.IVOIRE, 0.45)); _txt(b, S.d, 20, null, Color(Hud.IVOIRE, 0.8), L - 70)
		match k:
			"freq":
				if Acces.ecoute(): _txt(b, "Tu écoutes : encore %d h." % ceili(float(V.acces.fin) - Empire.temps()), 21, Hud.T2, Hud.IVOIRE)
				else: _b(_ligne(b), "Écouter pendant 24 h", func(): if Acces.ecouter(): jv.sons.jouer("ok"); refaire(), Acces.nb(k) > 0)
			"comptes": _couple(b, "Le fisc s’intéresse à toi", "%d sur 100" % int(V.fisc)); _b(_ligne(b), "Arranger tes déclarations", func(): if Acces.arranger(): mot = "Tes comptes n’ont jamais été aussi propres."; jv.sons.jouer("ok"); refaire(), Acces.nb(k) > 0 and V.fisc >= 5)
			"dossiers": if Acces.nb(k): for q in Acces.cibles(): var h2 := _ligne(b); _etire(_txt(h2, Acces.BOITES[q].patron, 21, null, Hud.IVOIRE, 520)); _b(h2, "Faire payer %s" % Campagne.eur(Acces.prix(q)), func(): if Acces.chanter(q): mot = "« D’accord. Mais que ça reste entre nous. »"; jv.sons.jouer("billets"); refaire(), true, 21)
	if V.chantages:
		b = _boite(v); _txt(b, "Ils paient pour que tu te taises", 25, Hud.T2, Hud.OR)
		for q in V.chantages:
			var c: Dictionary = V.chantages[q]; _couple(b, Acces.BOITES[q].patron.get_slice(",", 0), "%s, %s" % [Campagne.eur(c.x), Empire.jour_nom(int(c.jour))], Hud.OR); _couple(b, Acces.humeur(q), ""); _jauge(b, Acces.risque(q), Hud.ROUGE); var h3 := _ligne(b)
			_b(h3, "Demander plus", func(): Acces.hausser(q); jv.sons.jouer("clic"); refaire(), true, 20); _b(h3, "Le laisser tranquille", func(): Acces.lacher(q); refaire(), true, 20)
		_txt(b, "Chaque paiement l’énerve un peu plus. Un jour, il parle à la police ou il paie une bande.", 20, null, Color(Hud.IVOIRE, 0.65), L - 70)
	b = _boite(v); _txt(b, "Où aller", 25, Hud.T2, Hud.OR); _txt(b, "De 8 h à 19 h, tu entres comme un client. La nuit, c’est vide, mais il y a une alarme et un gardien.", 20, null, Color(Hud.IVOIRE, 0.75), L - 70)
	for k in Acces.BOITES:
		var o := jv.societe(k); var S: Dictionary = Acces.BOITES[k]; var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, S.n, 22, Hud.T2); _txt(c, S.d, 19, null, Color(Hud.IVOIRE, 0.7), 520); _b(h, "%d m" % int(o.porte.distance_to(jv.ici())) if o else "Tous vidés", func(): jv.gps = o.porte; jv.fermer(), not o.is_empty(), 21)
func _vip(p: Vector3) -> void:
	if p.distance_to(jv.ici()) > 30: jv.gps = p; jv.fermer(); return
	mot = "« %s »" % Empire.livrer_vip(jv.V.sac).mot; refaire()
func _fonction() -> void:
	var a := Auto.new("logan", Color("3c4046")); jv.add_child(a); var p = jv.libre(jv.ici()); a.poser(p[0], p[1]); a.volee = true; jv.laissees.append(a); jv.dire("La Logan est garée à %d m" % int(a.position.distance_to(jv.ici())), "aide"); jv.gps = a.position; jv.fermer()
func _carte() -> void:
	var f := ColorRect.new(); f.color = Color(0.012, 0.018, 0.04, 0.94); racine.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var t := _txt(racine, "Valmère", 50, Hud.T1); t.position = Vector2(60, 22); var s := _txt(racine, "Clique sur un endroit pour y être guidé.", 22, null, Color(Hud.IVOIRE, 0.8)); s.position = Vector2(300, 48)
	var c = CarteVille.new(jv, true); racine.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.offset_left = 60; c.offset_top = 96; c.offset_right = -60; c.offset_bottom = -92; c.choisi.connect(func(p, _n): jv.gps = p; jv.sons.jouer("ok"); jv.fermer())
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); racine.add_child(h); h.anchor_top = 1; h.anchor_bottom = 1; h.offset_left = 60; h.offset_top = -76; h.offset_bottom = -26; _b(h, "Fermer  (Échap)", jv.fermer); _b(h, "Effacer le repère", func(): jv.gps = null; jv.fermer(), jv.gps != null)
	for q in [["D", "coin de vente", "8fd06a"], ["€", "commerce à acheter", "7fbf8a"], ["·", "lieu à braquer", "c8b48a"], ["C", "marchandise, à la campagne", "d07a50"], ["■", "la police surveille", "c8452e"]]: _txt(h, "%s  %s" % [q[0], q[1]], 20, null, Color(q[2])).size_flags_vertical = Control.SIZE_SHRINK_CENTER

# ───── lieux à braquer, gérants
func _lieu() -> void:
	var k: String = arg; var q: Dictionary = Campagne.LIEUX[k]; Campagne.C.cible = k; var m := Campagne.manque(); var faits := int(Campagne.C.faits.get(k, 0))
	var v := _page(q.n, q.d, [["Braquer maintenant" if m == "" else m, func(): jv.braquer(k), m == "" and jv.vie.etoiles == 0], ["Préparer à la planque", func(): jv.gps = jv.ville.lieux.planque.porte; jv.fermer()]]); var b := _boite(v); _couple(b, "À voler", q.but, Hud.OR); _couple(b, "Déjà braqué", "jamais" if faits == 0 else "%d fois" % faits); if Campagne.vigi(k): _couple(b, "Vigilance", "renforcée", Hud.ROUGE.lightened(0.2))
	if jv.V.badges: _couple(b, "Badge volé", "l’alarme sera retardée", Hud.OR)
	if Campagne.genre(k) == "petit" and k != "bijouterie": _pression(v, q.n)
func _gerant() -> void: var v := _page((arg.nom as String).capitalize(), "Un petit commerce du quartier. Le gérant te regarde entrer."); _pression(v, arg.nom)
func _pression(v: Node, n: String) -> void:
	var r: Dictionary = jv.V.rackets.get(n, {}); var b := _boite(v); _txt(b, "Protection", 26, Hud.T2, Hud.OR); var tg := Bandes.territoire(_ou()); if tg: _txt(b, "Ici, c’est la rue de « %s ». Ils n’aimeront pas." % Bandes.GANGS[tg].n, 21, Hud.T4, Color(Bandes.GANGS[tg].coul).lightened(0.3), L - 70)
	_txt(b, "Tu passes, il paie, chaque jour. Trop de pression, et il finit par appeler la police.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70)
	if r: _couple(b, "Il te verse", "%d %% de la recette, environ %s par jour" % [r.pct, Campagne.eur(Empire.rente(n))] if r.pct else "rien", Hud.OR); _couple(b, "Peur", ""); _jauge(b, r.peur / 100.0); _couple(b, "Envie d’appeler la police", ""); _jauge(b, r.flics / 90.0, Hud.ROUGE)
	var h := _ligne(b); for q in [["Lui parler calmement", 0.2], ["Hausser le ton", 0.6], ["Casser quelque chose", 1.0]]: _b(h, q[0], _presser.bind(n, q[1]))
func _ou() -> Vector3: return jv.bat.porte if jv.piece else jv.ici()
func _presser(n: String, f: float) -> void:
	var z := Empire.pression(n, f); if z.ok: Bandes.racket(n, _ou())
	mot = "« %s »" % z.mot; jv.sons.jouer("verre" if f >= 1 else "clic")
	if z.police: jv.fermer(); if jv.piece is Salle: jv.piece.peur = true
	if z.police: jv.vie.chercher(2); jv.dire(z.mot, "bad")
	else: refaire()

# ───── un coin de vente
func _point() -> void:
	var k: String = arg; var P: Dictionary = Empire.POINTS[k]; var p: Dictionary = jv.V.points[k]; var v := _page(P.n, Empire.ambiance(k) + ". Les clients d’ici veulent une marchandise %s." % Empire.qualite(P.pur)); var b := _boite(v); _txt(b, Empire.EQUIPES[p.equipe][0], 28, Hud.T2, Hud.OR); _txt(b, Empire.EQUIPES[p.equipe][3], 21, null, Color(Hud.IVOIRE, 0.8), L - 70)
	_couple(b, "Clientèle", ""); _jauge(b, p.clients); if p.chaud > 5: _couple(b, "Attention de la police", ""); _jauge(b, p.chaud / 100.0, Hud.ROUGE)
	if P.bande > 0: _couple(b, "Bande d’en face", "tient le coin" if p.bande > 50 else "affaiblie"); _jauge(b, p.bande / 100.0, Color("c06ad0"))
	if p.equipe < 3: var h := _ligne(b); var E: Array = Empire.EQUIPES[p.equipe + 1]; var m := Empire.bloque_point(k); _etire(_txt(h, "%s : %s" % [E[0], E[3]] if m == "" else m, 20, null, Color(Hud.IVOIRE, 0.8), 520)); _achat(h, "Engager", E[1], func(): return Empire.recruter(k), m == "")
	if p.caisse >= 1: b = _boite(v, Color(Hud.OR, 0.1)); var h := _ligne(b); _etire(_txt(h, "La caisse : %s" % Campagne.eur(p.caisse), 28, Hud.T2, Hud.OR)); _b(h, "Ramasser", func(): Empire.ramasser(k); jv.sons.jouer("billets"); refaire())
	if p.equipe: b = _boite(v); _txt(b, "Stock du coin", 25, Hud.T2, Hud.OR); if p.stock.is_empty(): _txt(b, "Vide. Les vendeurs attendent.", 21, null, Hud.ROUGE.lightened(0.3))
	if p.equipe: for d in p.stock: _couple(b, "%s, %s" % [Empire.DROGUES[d].n, Empire.qualite(p.stock[d].pur)], "%d %s" % [int(p.stock[d].g), Empire.DROGUES[d].u])
	if p.equipe: for d in jv.V.sac: var h := _ligne(b); _etire(_txt(h, "Dans ton sac : %d %s de %s" % [int(jv.V.sac[d].g), Empire.DROGUES[d].u, Empire.DROGUES[d].n.to_lower()], 21)); for q in [50.0, 9999.0]: _b(h, "Laisser %s" % ("50" if q < 99 else "tout"), func(): Empire.ravitailler(k, d, q, jv.V.sac); Progression.gain("livraison", "", 0.5) if q > 99 else null; jv.sons.jouer("sac"); refaire(), true, 21)
	if p.equipe >= 2 and Progression.acces("stocks"): var h := _ligne(b); _txt(h, "Pureté à viser", 21); for q in [0.4, 0.55, 0.7, 0.85]: _b(h, "%d %%" % int(q * 100), func(): Empire.regler_coupe(k, q); refaire(), absf(p.get("vise", P.pur + 0.06) - q) > 0.01, 20)
	b = _boite(v); _txt(b, "Nadir, au bout de la rue", 25, Hud.T2, Hud.OR); _txt(b, "Petites quantités, qualité moyenne. De quoi commencer. Reviens demain pour la suite.", 20, null, Color(Hud.IVOIRE, 0.75), L - 70)
	for d in Empire.NADIR: var r := Empire.reste_nadir(d); var h := _ligne(b); _etire(_txt(h, "%s : encore %d %s" % [Empire.DROGUES[d].n, int(r), Empire.DROGUES[d].u], 21)); for q in ([10.0, 50.0] if d == "herbe" else ([5.0, 20.0] if d == "ecstasy" else [1.0, 5.0])): _achat(h, "%d" % int(q), roundf(q * Empire.prix_nadir(d)), func(): return Empire.acheter_nadir(d, q, jv.V.sac), r >= q)

# ───── commerces, garages, tenues, boîtes
func _commerce() -> void:
	var k: String = arg; var C: Dictionary = Empire.COMMERCES[k]; var c: Dictionary = jv.V.commerces[k]; var v := _page(C.n, "%s. %s" % ["Ouvert" if Empire.ouvert(k) else "Fermé à cette heure", C.bonus]); var b := _boite(v)
	if not c.a_moi: var m := Empire.bloque_commerce(); _couple(b, "Il peut blanchir", "%s par heure" % Campagne.eur(C.h)); _couple(b, "Réserve d’argent sale", Campagne.eur(C.max)); _couple(b, "Bénéfice honnête", "%s par jour" % Campagne.eur(C.gain)); if m: _txt(b, m, 21, Hud.T4, Hud.ROUGE.lightened(0.3), L - 70)
	if not c.a_moi: _achat(b, "Acheter le commerce", C.prix, func(): return Empire.acheter_commerce(k), Empire.bloque_commerce() == "")
	if not c.a_moi: _pression(v, C.n); return
	_couple(b, "Argent sale en cours", "%s sur %s" % [Campagne.eur(c.sale), Campagne.eur(Empire.plafond(k))], Hud.OR); _jauge(b, c.sale / Empire.plafond(k)); _couple(b, "Il ressort propre", "%s par heure, moins %d %%" % [Campagne.eur(Empire.vitesse(k)), int(C.frais * 100)]); _couple(b, "Déjà blanchi ici", Campagne.eur(c.blanchi)); var h := _ligne(b)
	for q in [500.0, 5000.0, 1e9]: _b(h, "Déposer %s" % ("tout" if q > 1e8 else Campagne.eur(q)), _acheter.bind(func(): return Empire.deposer(k, q) > 0), Campagne.C.argent >= 1 and c.sale < Empire.plafond(k))
	var pr := Empire.prix_amelio(k); if pr > 0: b = _boite(v); _txt(b, "Aujourd’hui : %s" % Empire.AMELIO[c.niv][0], 22); _achat(b, Empire.AMELIO[c.niv + 1][0], pr, func(): return Empire.ameliorer_commerce(k))
func _garage() -> void:
	var V = jv.V; var v := _page("Garage Mirko", "« Amène-moi ce que tu trouves. Je ne demande jamais d’où ça vient. » Arrête une voiture volée devant l’atelier pour la vendre."); if V.commande: var b := _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Commande du jour : %s, payée 30 %% de plus" % Auto.CAT[V.commande][0], 25, Hud.T2, Hud.OR)
	if not Progression.acces("garagiste"): _txt(v, "Il te prend encore pour un débutant et paie mal. " + Progression.manque("garagiste"), 21, Hud.T4, Color(Hud.IVOIRE, 0.75), L - 30)
	var dv = jv.devant_atelier()
	if dv:
		var bd := _boite(v, Color(Hud.OR, 0.1)); _txt(bd, "Devant l’atelier : %s%s" % [Auto.CAT[dv.modele][0], ", plaques signalées" if dv.connue else ""], 26, Hud.T2, Hud.OR); var hd := _ligne(bd)
		_b(hd, "Vendre entière : %s" % Campagne.eur(jv.prix_volee(dv)), func(): if jv._ceder(dv, jv.prix_volee(dv)): jv.sons.jouer("billets"); refaire(), true, 22)
		_b(hd, "Démonter : %s et %d pièces" % [Campagne.eur(jv.prix_demonte(dv)), JeuVille.nb_pieces(dv.modele)], func(): jv.demonter(dv); refaire(), true, 22); _achat(hd, "Nouvelles plaques", JeuVille.PLAQUES, jv.replaquer.bind(dv))
	_txt(v, "Pièces détachées en réserve : %d" % V.pieces, 22, Hud.T3)
	_txt(v, "Tes voitures", 27, Hud.T2, Hud.OR); if V.garage.is_empty(): _txt(v, "Aucune pour l’instant. Prestige Automobiles en vend, sans condition.", 21)
	for i in V.garage.size():
		var q: Dictionary = V.garage[i]; var b := _boite(v); var h := _ligne(b); var four: bool = q.get("four", false); var pr := int(q.get("prep", 0)); _etire(_txt(h, Auto.CAT[q.m][0] + (" · moteur %d/3" % pr if pr else ""), 26, Hud.T2))
		if four: _achat(h, "Sortir de la fourrière", jv.prix_fourriere(i), jv.recuperer.bind(i)); continue
		_b(h, "Sortir", func(): jv.sortir_auto(i); jv.fermer(), jv.mienne_i != i); var rep := roundf(Auto.CAT[q.m][1] * 0.12 * (1.0 - q.get("etat", 1.0)) + 40) * (0.0 if V.commerces.c_lavage.a_moi else 1.0); if q.get("etat", 1.0) < 0.97: _achat(h, "Réparer", rep, func(): return _reparer(i, rep))
		if q.get("connue", false): var hp := _ligne(b); _etire(_txt(hp, "Plaques signalées à la police", 20, null, Hud.ROUGE.lightened(0.25))); _achat(hp, "Les changer", JeuVille.PLAQUES, jv.replaquer.bind(jv.mienne if jv.mienne_i == i else null, i))
		if pr < 3: var bh := _ligne(b); _etire(_txt(bh, "Préparer le moteur : 6 % plus rapide, meilleures reprises", 20, null, Color(Hud.IVOIRE, 0.75))); _b(bh, "%d pièces" % JeuVille.MOTEUR[pr], func(): jv.preparer(i); refaire(), V.pieces >= JeuVille.MOTEUR[pr], 21)
	for i in V.garage.size(): var q: Dictionary = V.garage[i]; var h := _ligne(v); _txt(h, "Repeindre la %s (150 €)" % Auto.CAT[q.m][0], 20, null, Color(Hud.IVOIRE, 0.7)).custom_minimum_size.x = 330; for c in Auto.TEINTES.slice(0, 11): var b := ColorRect.new(); b.color = Color(c); b.custom_minimum_size = Vector2(34, 28); h.add_child(b); b.gui_input.connect(_peindre.bind(i, c))
func _reparer(i: int, x: float) -> bool:
	if not Empire.payer(x): return false
	jv.V.garage[i].etat = 1.0; if jv.mienne_i == i: jv.mienne.reparer()
	return true
func _peindre(e: InputEvent, i: int, c: String) -> void:
	if not (e is InputEventMouseButton and e.pressed and Empire.payer(150, false, "sale")): return
	jv.V.garage[i].c = c; jv.sons.jouer("zip"); if jv.mienne_i == i: jv.mienne.repeindre(Color(c))
func _concession() -> void:
	var v := _page("Prestige Automobiles", "Ici, pas de niveau ni de réputation : tu paies, tu roules. Une voiture puissante sème la police bien plus vite."); var K := Auto.CAT.keys().filter(func(k): return Auto.CAT[k][5] < 9 and not k in ["taxi", "ambulance"]); K.sort_custom(func(a, b): return Auto.CAT[a][1] < Auto.CAT[b][1])
	for k in K: var C: Array = Auto.CAT[k]; var b := _boite(v); var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, C[0], 26, Hud.T2); _txt(c, "%d km/h   ·   0 à 100 en %s s" % [C[2], str(C[3]).replace(".", ",")], 20, null, Color(Hud.IVOIRE, 0.75)); _jauge(c, Auto.puissance(k)); _achat(h, "Acheter", C[1], func(): return _acheter_auto(k))
func _acheter_auto(k: String) -> bool:
	if not Empire.payer(Auto.CAT[k][1], true): return false
	jv.V.garage.append({"m": k, "c": Auto.TEINTES[randi() % Auto.TEINTES.size()], "etat": 1.0}); jv.V.luxe += Auto.CAT[k][1]; mot = "« Excellent choix. Elle est garée devant. »"; jv.sortir_auto(jv.V.garage.size() - 1, "concession"); jv.garder(); return true
func _tailleur() -> void:
	var v := _page("Chez Lison", "« Change de tête, change de vie. » La tenue choisie se porte en ville et au prochain braquage. Aucun niveau demandé."); var C: Dictionary = Campagne.C
	for k in Tenues.TENUES: var T: Dictionary = Tenues.TENUES[k]; var b := _boite(v, Color(Hud.OR, 0.12) if C.tenue == k else Color(1, 0.95, 0.85, 0.05)); var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, T.n, 25, Hud.T2); _txt(c, T.d, 19, null, Color(Hud.IVOIRE, 0.7), 470); _tenue(h, k, T.prix)
func _tenue(h: Node, k: String, x: float) -> void:
	if k in Campagne.C.tenues: _b(h, "Portée" if Campagne.C.tenue == k else "Mettre", func(): Campagne.habiller("tenue", k); jv.habit(); refaire(), Campagne.C.tenue != k)
	else: _achat(h, "Acheter", x, func(): return Campagne.habiller("tenue", k))
# ───── l'immobilier
func _agence() -> void:
	var v := _page("Valmère Immobilier", "Du studio au penthouse. Comptant ou à crédit, sans question. Chaque logement se visite avant.", [["Retour au téléphone", func(): ouvrir("telephone")]])
	for k in Immo.BIENS:
		var C: Dictionary = Immo.BIENS[k]; var a: bool = Immo.B(k).a_moi; var b := _boite(v, Color(Hud.OR, 0.12) if a else Color(1, 0.95, 0.85, 0.05)); var h := _ligne(b); _etire(_txt(h, C.n, 27, Hud.T2)); _txt(h, "À toi" if a else Campagne.eur(C.prix), 25, Hud.T2, Hud.OR)
		_txt(b, C.d, 21, null, Color(Hud.IVOIRE, 0.8), L - 70); var p: Vector3 = jv.place_de(k)[0]; h = _ligne(b); _etire(_txt(h, "%s, à %d m" % [Ville.quartier(p.x, p.z), int(p.distance_to(jv.ici()))], 20, null, Color(Hud.IVOIRE, 0.6)))
		if a: _b(h, "Gérer", func(): ouvrir("bien", k), true, 21)
		_b(h, "Itinéraire", func(): jv.gps = p; jv.fermer(), jv.piece == null, 21); _b(h, "Taxi   %s" % Campagne.eur(jv.prix_taxi(p)), func(): jv.taxi(p, C.n), jv.vie.etoiles == 0 and jv.piece == null and Empire.peut(jv.prix_taxi(p)), 21)
var _sur := ""                 # vendre demande un second clic
func _bien() -> void:
	var k: String = arg; var C: Dictionary = Immo.BIENS[k]; var B := Immo.B(k); var v := _page(C.n, C.d)
	if not B.a_moi:
		var b := _boite(v); _couple(b, "Prix", Campagne.eur(C.prix), Hud.OR); _couple(b, "Loyer si tu le loues", "%s par jour" % Campagne.eur(C.loyer)); _couple(b, "En faire une cache", "%d doses, %d kg, %s" % [C.doses, C.kg, Campagne.eur(C.cash)])
		_couple(b, "Voisins", "Presque personne" if C.vois < 0.5 else ("Tranquilles" if C.vois <= 0.8 else ("Normaux" if C.vois <= 1.1 else "Très curieux"))); _couple(b, "Gardien", "Oui : il voit tout, mais il s’achète" if C.gardien else "Non")
		b = _boite(v); _txt(b, "Comptant", 25, Hud.T2, Hud.OR); _achat(_ligne(b), "Acheter", C.prix, Immo.acheter.bind(k))
		b = _boite(v); _txt(b, "À crédit", 25, Hud.T2, Hud.OR); _txt(b, "%s tout de suite, puis %s chaque matin pendant %d jours. Au troisième oubli, l’huissier prend tout." % [Campagne.eur(Immo.apport(k)), Campagne.eur(Immo.mensualite(k)), Immo.JOURS], 21, null, Color(Hud.IVOIRE, 0.88), L - 70); _achat(_ligne(b), "Signer", Immo.apport(k), Immo.acheter.bind(k, true)); return
	var b := _boite(v); _txt(b, "À quoi il sert", 25, Hud.T2, Hud.OR)
	for r in Immo.ROLES: var R: Array = Immo.ROLES[r]; var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, R[0], 23, Hud.T2); _txt(c, R[1] if B.role == r or Immo.bloque_role(k, r) == "" else Immo.bloque_role(k, r), 19, null, Color(Hud.IVOIRE, 0.7), 520); _b(h, "En ce moment" if B.role == r else "Choisir", func(): Immo.changer(k, r); refaire(), B.role != r and Immo.bloque_role(k, r) == "", 21)
	if B.role == "logement": _b(b, "Tu te réveilles ici après un coup dur" if Immo.chez() == k else "Me réveiller ici après un coup dur", func(): jv.V.chez = k; jv.garder(); refaire(), Immo.chez() != k, 21)
	if B.role == "location": _couple(b, "Loyer", "%s par jour, %s touchés" % [Campagne.eur(Immo.loyer(k)), Campagne.eur(B.gagne)], Hud.OR)
	b = _boite(v); _txt(b, "Les voisins", 25, Hud.T2, Hud.OR); _txt(b, Immo.humeur(k), 21); _jauge(b, B.voisins / 100.0, Hud.ROUGE if B.voisins >= 50 else Hud.OR); var h := _ligne(b); var jour := int(jv.V.jour)
	_achat(h, "Apéro offert aujourd’hui" if int(B.apero_j) == jour else "Offrir l’apéro", Immo.prix_apero(k), Immo.apero.bind(k), int(B.apero_j) != jour)
	if C.gardien: _achat(h, "Gardien payé, %d j" % (int(B.garde_j) - jour) if Immo.garde_paye(k) else "Payer le gardien", Immo.prix_gardien(k), Immo.payer_gardien.bind(k), not Immo.garde_paye(k))
	b = _boite(v); _txt(b, "Les travaux", 25, Hud.T2, Hud.OR); _couple(b, "État", Immo.DECO[Immo.deco(k)][0]); h = _ligne(b); var x := Immo.prix_deco(k); if x > 0: _achat(h, ["Meubler", "Tout refaire à neuf"][Immo.deco(k)], x, Immo.decorer.bind(k))
	if B.porte: _txt(h, "Porte blindée posée", 21)
	else: _achat(h, "Porte blindée", Immo.prix_porte(k), Immo.blinder.bind(k))
	if B.dette > 0: b = _boite(v); _txt(b, "Le crédit", 25, Hud.T2, Hud.OR); _couple(b, "Reste à payer", "%s, %s chaque matin" % [Campagne.eur(B.dette), Campagne.eur(B.mens)], Hud.ROUGE.lightened(0.2) if B.retard else Hud.IVOIRE); if B.retard: _txt(b, "%d paiement(s) en retard sur %d" % [B.retard, Immo.RETARDS], 21, null, Hud.ROUGE.lightened(0.3))
	if B.dette > 0: _achat(_ligne(b), "Tout rembourser", B.dette, Immo.solder.bind(k))
	b = _boite(v); var non := Immo.bloque_vente(k); _couple(b, "Revendre", non if non else Campagne.eur(maxf(0, Immo.valeur(k))))
	if non == "": _b(b, "Oui, vendre pour de bon" if _sur == k else "Vendre", _revendre.bind(k), true, 21)
func _revendre(k: String) -> void:
	if _sur != k: _sur = k; refaire(); return
	_sur = ""; Immo.vendre(k); jv.fermer()
func _cache() -> void:
	var k: String = arg; var B := Immo.B(k); var V = jv.V; var v := _page("La cache", "%s : %d doses sur %d, %d kg sur %d." % [Immo.BIENS[k].n, int(Empire.total(B.drogue)), int(Immo.cap(k, "doses")), int(Immo.poids(k)), int(Immo.cap(k, "kg"))])
	if B.role == "logement": _txt(v, "Tu habites ici : peu de place. En faire une vraie cache la multiplie par quatre.", 21, Hud.T4, Hud.OR, L - 30)
	for d in Empire.DROGUES:
		var D: Dictionary = Empire.DROGUES[d]; var ici: Dictionary = B.drogue.get(d, {}); var sac: Dictionary = V.sac.get(d, {}); if ici.is_empty() and sac.is_empty(): continue
		var b := _boite(v); _txt(b, D.n, 26, Hud.T2, Color(D.coul))
		if ici: var h := _ligne(b); _etire(_txt(h, "Ici : %d %s, %s" % [int(ici.g), D.u, Empire.qualite(ici.pur)], 22)); for q in [50.0, 600.0]: _b(h, "Prendre %d" % int(q) if q < 100 else "Prendre tout", func(): Immo.reprendre(k, d, minf(q, 600.0 - Empire.total(V.sac)), V.sac); jv.sons.jouer("sac"); refaire(), Empire.total(V.sac) < 600, 21)
		if sac: var h := _ligne(b); _etire(_txt(h, "Dans ton sac : %d %s, %s" % [int(sac.g), D.u, Empire.qualite(sac.pur)], 22)); _b(h, "Tout poser", func(): Immo.cacher(k, d, 1e6, V.sac); jv.sons.jouer("sac"); refaire(), Immo.place(k) >= 1, 21)
	var b := _boite(v); _txt(b, "Le butin", 26, Hud.T2, Hud.OR); var n := 0; for z in B.butin: n += int(B.butin[z])
	_txt(b, "%d objet%s ici, %.1f kg dans ton sac" % [n, "s" if n > 1 else "", jv.poids()], 22); var h := _ligne(b); _b(h, "Tout poser", func(): Immo.poser_butin(k, V.butin); jv.sons.jouer("sac"); refaire(), not V.butin.is_empty(), 21); _b(h, "Reprendre", func(): Immo.prendre_butin(k, V.butin, jv.sac_max() - jv.poids()); jv.sons.jouer("sac"); refaire(), n > 0, 21)
	b = _boite(v); _txt(b, "Les billets", 26, Hud.T2, Hud.OR); _txt(b, "%s ici, sur %s possibles. Ce qui est ici, un coffre plein ne l’arrête pas." % [Campagne.eur(B.cash), Campagne.eur(Immo.cap(k, "cash"))], 22, null, Hud.IVOIRE, L - 70); h = _ligne(b)
	for q in [1000.0, 10000.0, 1e9]: _b(h, "Poser %s" % Campagne.gros(q) if q < 1e8 else "Poser tout", func(): Immo.deposer(k, q); jv.sons.jouer("billets"); refaire(), Campagne.C.argent >= minf(q, 1.0) and B.cash < Immo.cap(k, "cash"), 21)
	_b(h, "Reprendre", func(): Immo.retirer(k, 1e9); jv.sons.jouer("billets"); refaire(), B.cash >= 1, 21)
func _atelier() -> void:
	var k: String = arg; var B := Immo.B(k); var v := _page("L’atelier de coupe", "Couper ici donne 10 % de doses en plus. Trop coupée, elle se vend moins cher.")
	if B.drogue.is_empty(): _txt(v, "Rien à couper. Pose d’abord ta marchandise dans la cache.", 23, Hud.T4, Hud.OR, L - 30)
	for d in B.drogue: var D: Dictionary = Empire.DROGUES[d]; var q: Dictionary = B.drogue[d]; var b := _boite(v); _txt(b, D.n, 26, Hud.T2, Color(D.coul)); _txt(b, "%d %s, %s. Place libre : %d" % [int(q.g), D.u, Empire.qualite(q.pur), int(Immo.place(k))], 22); var h := _ligne(b); for f in [1.15, 1.35, 1.6]: _b(h, "+ %d %% de doses" % roundi((f - 1) * 110), func(): jv.sons.jouer("zip" if Immo.couper(k, d, f, Progression.moi()) else "non"); refaire(), true, 21)
func _penderie() -> void:
	var v := _page("La penderie", "Les tenues que tu as déjà. Lison en vend d’autres."); var C: Dictionary = Campagne.C
	for k in C.tenues: var T: Dictionary = Tenues.TENUES[k]; var h := _ligne(_boite(v, Color(Hud.OR, 0.12) if C.tenue == k else Color(1, 0.95, 0.85, 0.05))); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, T.n, 25, Hud.T2); _txt(c, T.d, 19, null, Color(Hud.IVOIRE, 0.7), 470); _tenue(h, k, T.prix)
# ───── restaurants, coiffeur, basket, docks, fourrière
func _manger() -> void:
	var S: Salle = jv.piece; var o = jv.sorties; var a_moi: bool = jv.V.commerces.has(S.k) and jv.V.commerces[S.k].a_moi; var v := _page(S.nom, "La maison t’invite, patron." if a_moi else "Manger soigne et donne du souffle : tu cours plus longtemps et tu récupères plus vite.")
	for i in Sorties.CARTES[S.type].size(): var P: Array = Sorties.CARTES[S.type][i]; var h := _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, P[0], 25, Hud.T2); _txt(c, "+ %d santé, en forme %d h" % [int(P[2]), int(P[3])], 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Sur place", 0.0 if a_moi else float(P[1]), o.commander.bind(i))
	var b := _boite(v); var h := _ligne(b); _etire(_txt(h, "À emporter : %d / %d dans ta poche. Touche H pour manger, n’importe où." % [int(jv.V.encas), Sorties.POCHE], 21, null, Hud.IVOIRE, 460)); _achat(h, "Un de plus", Sorties.EMPORTER, o.commander.bind(0, true), int(jv.V.encas) < Sorties.POCHE)
	if S.type == "cafe": b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Une tournée pour tout le monde", 25, Hud.T2, Hud.OR); _txt(b, "Les langues se délient : un arrêt du fourgon blindé, ou une belle maison à visiter.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Offrir la tournée" if int(jv.V.tournee) != int(jv.V.jour) else "Déjà fait aujourd’hui", Sorties.TOURNEE, o.tournee, int(jv.V.tournee) != int(jv.V.jour))
	if not a_moi: b = _boite(v, Color(Hud.ROUGE, 0.12)); _txt(b, "La caisse", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); _txt(b, "Quelques centaines d’euros, et la police dans la minute. Tu ne pourras plus revenir pendant trois jours.", 21, null, Hud.IVOIRE, L - 70); _b(b, "« Vide ta caisse. »", o.braquer_caisse)
## ce qu'on demande au comptoir d'un bar, d'une pharmacie, d'une supérette
func _comptoir() -> void:
	var S: Magasin = jv.piece; var o = jv.sorties; var V = jv.V; var b: Node; var h: Node
	var v := _page(S.nom, {"s_bar": "« Qu’est-ce que je te sers ? »", "s_pharma": "« Bonjour. Mon Dieu, qu’est-ce qui vous est arrivé ? »" if V.sante < 60 else "« Bonjour. C’est pour vous ? »", "s_market": "« Bonjour. Vous avez la carte de fidélité ? »"}[S.k])
	match S.k:
		"s_bar":
			b = _boite(v); h = _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Une pression", 25, Hud.T2); _txt(c, "Tes coups font plus mal, mais tu marches moins droit et tu vises moins bien aux jeux.", 20, null, Color(Hud.IVOIRE, 0.75), 480); _achat(h, "Boire", Sorties.BIERE, o.boire, o.ivre < 3.0); if o.ivre > 0.3: _jauge(b, o.ivre / 4.0, Hud.OR)
			h = _ligne(_boite(v)); c = VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Une planche à partager", 25, Hud.T2); _txt(c, "+ 30 santé, en forme 5 h", 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Sur le pouce", 9.0, o.avaler.bind("La planche", 30.0, 5.0, 9.0))
			b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Une tournée pour tout le monde", 25, Hud.T2, Hud.OR); _txt(b, "Les langues se délient : un arrêt du fourgon blindé, ou une belle maison à visiter.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Offrir la tournée" if int(V.tournee) != int(V.jour) else "Déjà fait aujourd’hui", Sorties.TOURNEE, o.tournee, int(V.tournee) != int(V.jour))
		"s_pharma":
			b = _boite(v); _couple(b, "Ta santé", "%d sur 100" % int(V.sante)); _jauge(b, V.sante / 100.0, Hud.ROUGE if V.sante < 40 else Color("6fd08a")); h = _ligne(b); _etire(_txt(h, "Nettoyer et panser tes blessures", 23)); _achat(h, "Se faire soigner", Sorties.SOIN, o.soigner, V.sante < 100)
			h = _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Trousse de soins : %d / %d sur toi" % [int(V.trousse), Sorties.TROUSSES], 25, Hud.T2); _txt(c, "Touche H quand tu es blessé, n’importe où : + 70 santé.", 20, null, Color(Hud.IVOIRE, 0.75), 480); _achat(h, "Acheter", Sorties.TROUSSE, o.trousse, int(V.trousse) < Sorties.TROUSSES)
			h = _ligne(_boite(v)); c = VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Vitamines", 25, Hud.T2); _txt(c, "Tu cours plus longtemps pendant 8 h.", 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Prendre", Sorties.VITAMINES, o.vitamines, Empire.temps() + 7.0 > float(V.repos))
		"s_market":
			h = _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Casse-croûte : %d / %d dans ta poche" % [int(V.encas), Sorties.POCHE], 25, Hud.T2); _txt(c, "Touche H pour manger, n’importe où.", 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Un de plus", Sorties.SANDWICH, o.sandwich, int(V.encas) < Sorties.POCHE)
			h = _ligne(_boite(v)); c = VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Un café et un biscuit", 25, Hud.T2); _txt(c, "+ 12 santé, en forme 2 h", 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Prendre", 3.0, o.avaler.bind("Le café", 12.0, 2.0, 3.0))
			h = _ligne(_boite(v)); c = VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Ticket à gratter", 25, Hud.T2); _txt(c, "Jusqu’à 500 €. %s aujourd’hui." % ("Encore %d" % o.tickets() if o.tickets() else "Plus un seul"), 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Gratter", Sorties.TICKET, func(): var x: float = o.gratter(); if x >= 0: mot = "Gagné : %s !" % Campagne.eur(x) if x else "Perdu."; return x >= 0, o.tickets() > 0)
	_pression(v, S.nom); b = _boite(v, Color(Hud.ROUGE, 0.12)); _txt(b, "La caisse", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); _txt(b, "Quelques centaines d’euros, et la police dans la minute. Tu ne pourras plus revenir pendant trois jours.", 21, null, Hud.IVOIRE, L - 70); _b(b, "« Vide ta caisse. »", o.braquer_caisse)
func _defi() -> void:
	var o = jv.sorties; var fl: bool = arg == "flech"; var n: int = o.reste_defis(arg); var v := _page("Les fléchettes" if fl else "Le billard", "Momo lance trois fléchettes, tu en lances trois. Le plus haut score prend tout." if fl else "René joue quatre coups, tu en joues quatre. Celui qui rentre le plus de billes prend tout."); var b := _boite(v); _couple(b, "Parties aujourd’hui", "encore %d" % n); if o.ivre >= 1.0: _txt(b, "Tu as bu : l’aiguille va plus vite.", 21, null, Hud.OR)
	for x in Sorties.MISES: _b(b, "Miser %s" % Campagne.eur(x), func(): o.defier(arg, x), Campagne.C.argent >= x and n > 0)
func _receleur() -> void:
	var o = jv.sorties; var v := _page("Le type du fond", "« Je n’ai pas de nom, tu n’as pas de nom. Je paie moins qu’Odette, mais je paie tout de suite. »"); var b := _boite(v); var B: Dictionary = jv.V.get("butin", {}); var tot := 0.0
	for k in B: if B[k] > 0: var x: float = o.prix_receleur(k) * B[k]; tot += x; _couple(b, "%s × %d" % [Campagne.OBJ[k].n, B[k]], Campagne.eur(x))
	if tot <= 0: _txt(b, "Ton sac est vide. Reviens avec quelque chose.", 23)
	else: _b(b, "Tout lui vendre : %s" % Campagne.eur(tot), func(): o.receler(); jv.sons.jouer("billets"); refaire(), true)
	_txt(v, "Il est là tous les soirs, dans tous les bars. Il prend aussi ce que la police recherche.", 21, null, Color(Hud.IVOIRE, 0.75), L - 30)
func _salon() -> void:
	var o = jv.sorties; var v := _page(jv.piece.nom if jv.piece is Salle else "Barber 21", "« Assieds-toi. Quand tu te lèves, même ta mère hésite. » Une nouvelle tête fait oublier la tienne : videurs, patrouilles, voisins."); var F: bool = Reglages.v.get("femme", false); var L0: Array = Sorties.TETES[F]; var vu: String = arg if arg is String else ""
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); v.add_child(g)
	for i in L0.size(): var m: String = L0[i]; _b(g, "Tête %d%s" % [i + 1, " (la tienne)" if jv.V.look == m else ""], func(): o.essayer(m); ouvrir("salon", m), vu != m, 24)
	if vu: var b := _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Regarde-toi dans le miroir.", 23); _achat(b, "Garder cette tête", o.prix_coupe(), o.coiffer.bind(vu), jv.V.look != vu)
func _basket() -> void:
	var o = jv.sorties; var v := _page("Le terrain", "Malik tire cinq fois, tu tires cinq fois. Le meilleur prend tout."); var b := _boite(v); _couple(b, "Parties aujourd’hui", "encore %d" % o.parties()); for x in Sorties.MISES: _b(b, "Miser %s" % Campagne.eur(x), func(): o.jouer(x), Campagne.C.argent >= x and o.parties() > 0)
func _docks() -> void:
	var o = jv.sorties; var v := _page("Les docks", "Basile, docker depuis trente ans : « Moi, je ne vois rien. Mais je sais lire un bordereau. »"); var b := _boite(v); var su: bool = int(jv.V.manifeste) == int(jv.V.jour); _txt(b, "Les arrivages du jour", 25, Hud.T2, Hud.OR)
	if su:
		for c in o.meilleurs(): var h := _ligne(b); _etire(_txt(h, o.contenu(c.i)[0], 23)); _b(h, "Me guider", func(): jv.gps = c.p; jv.fermer(), true, 21)
	else: _txt(b, "Il te dit ce qu’il y a dans chaque conteneur. Sans lui, plus d’un sur trois est vide.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Lire les bordereaux", Sorties.MANIFESTE, o.manifeste)
	_txt(b, "La nuit, trois gardiens tournent avec une lampe. Accroupi, ils te voient de bien moins loin. Le jour, les dockers voient tout.", 20, null, Color(Hud.IVOIRE, 0.75), L - 70)
	b = _boite(v); _txt(b, "Le cargo", 25, Hud.T2, Hud.OR); _txt(b, "Amène une voiture volée devant l’entrepôt : elle part à l’étranger, payée 35 % de plus que chez Mirko.", 21, null, Hud.IVOIRE, L - 70); _couple(b, "Places à bord aujourd’hui", str(o.cales()))
func _fourriere() -> void:
	var o = jv.sorties; var v := _page("Fourrière municipale", "« Carte grise, pièce d’identité, et le sourire. » La nuit, il n’y a personne au guichet."); var A0: Array = o.a_sortir(); if A0.is_empty(): _txt(_boite(v), "Aucune voiture à toi ici.", 23)
	for i in A0: var h := _ligne(_boite(v)); _etire(_txt(h, Auto.CAT[jv.V.garage[i].m][0], 25, Hud.T2)); _achat(h, "La reprendre", jv.prix_fourriere(i), _sortir_four.bind(i))
func _sortir_four(i: int) -> bool:
	if not jv.recuperer(i): return false
	jv.sortir_auto(i, "fourriere"); return true
func _club() -> void:
	var k: String = arg; var C: Dictionary = Empire.CLUBS[k]; var c: Dictionary = jv.V.clubs[k]; var v := _page("Au bar du %s" % C.n, "Vendre soi-même sur la piste rapporte, mais les videurs regardent. Le barman, lui, vend toute la nuit sans bouger."); var b := _boite(v); _couple(b, "Ta réputation ici", ""); _jauge(b, c.rep / 100.0)
	_achat(b, "Boire un verre", Nuit.VERRE, jv.nuit.boire)
	if not c.contact: _txt(b, "Il prend %d %% de ce qu’il vend. Avec lui, plus de fouille à l’entrée." % int(C.part * 100) if Progression.acces("club") else Progression.manque("club"), 21, null, Hud.IVOIRE, L - 70); _achat(b, "Se faire un ami", C.contact, func(): return Empire.contact(k), Progression.acces("club")); return
	for d in c.stock: _couple(b, "Derrière le bar : " + Empire.DROGUES[d].n, "%d %s" % [int(c.stock[d].g), Empire.DROGUES[d].u])
	for d in jv.V.sac: if C.gout.has(d): var h := _ligne(b); _etire(_txt(h, "Tu as %d %s de %s, %s" % [int(jv.V.sac[d].g), Empire.DROGUES[d].u, Empire.DROGUES[d].n.to_lower(), Empire.qualite(jv.V.sac[d].pur)], 21)); _b(h, "Tout lui laisser", _barman.bind(c, d))
	if c.caisse >= 1: var h := _ligne(b); _etire(_txt(h, "Ta part : %s" % Campagne.eur(c.caisse), 27, Hud.T2, Hud.OR)); _b(h, "Prendre", func(): Empire.sale(roundf(c.caisse)); c.caisse = 0.0; jv.sons.jouer("billets"); refaire())

func _barman(c: Dictionary, d: String) -> void:
	var pur: float = jv.V.sac[d].pur; var n := Empire.retirer(jv.V.sac, d, 99999); Empire.melanger(c.stock, d, n, pur); Progression.gain("club", "", clampf(n / 80.0, 0, 1)); jv.sons.jouer("sac"); if n >= 20: Empire.contact_club()
	refaire()

# ───── justice
func _avocat() -> void:
	var V = jv.V
	if V.prison: var x := Empire.honoraires(); var v := _page("Maître Ferrand", "« Je connais bien le juge. Un mot de moi, et vous dormez chez vous ce soir. »", [["Sortir tout de suite   %s" % Campagne.eur(x), func(): jv.liberer(true), Empire.peut(x) or Campagne.C.argent + V.prison.argent >= x]]); var b := _boite(v); _couple(b, "Il te reste", "%d jours" % V.prison.reste); _couple(b, "Ta planque, tes voitures, tes coins", "rien n’a bougé", Hud.OR); _couple(b, "L’argent gagné ici", "%s, il sort avec toi" % Campagne.eur(V.prison.argent)); return
	var v := _page("Maître Ferrand", "« Moins vous me voyez, mieux vous vous portez. »"); var b := _boite(v); _couple(b, "Ton casier", "vierge" if V.casier == 0 else "%d affaires" % V.casier); _couple(b, "S’il t’arrivait malheur aujourd’hui", "%d jours, ou %s d’amende" % [Empire.peine(2), Campagne.eur(Empire.amende(2))]); if V.casier: _achat(b, "Effacer une affaire", 1500.0 * V.casier, _effacer)
func _effacer() -> bool:
	if not Empire.payer(1500.0 * jv.V.casier): return false
	jv.V.casier -= 1; return true
func _arrete() -> void:
	var n: int = arg; var x := Empire.amende(n); var v := _page("Arrêté", "Mains sur le capot. Ce que tu portes est saisi, avec un peu d’argent. Le reste est à l’abri à la planque.", [["Payer l’amende   %s" % Campagne.eur(x), func(): jv.payer_amende(n), Campagne.C.argent >= x], ["Aller en prison   %d jours" % Empire.peine(n), func(): jv.aller_en_prison(n)]]); var b := _boite(v); _couple(b, "Dans ton sac", "%d doses" % int(Empire.total(jv.V.sac))); _couple(b, "Casier", "%d affaires" % jv.V.casier); _txt(b, "En prison, on travaille aussi : colis, pochons, clients. Et maître Ferrand peut t’en sortir à tout moment.", 21, Hud.T4, Hud.OR, L - 70)

# ───── en prison
func _colis() -> void:
	var T = jv.detenu.T; var v := _page("Le téléphone", "Un appel, et la marchandise se met en route. Si ta planque en a, tu ne paies que le passage."); if T.P.colis != null: _txt(v, "Un colis est en route : %s." % Taule.VOIES[T.P.colis.voie][0].to_lower(), 25, Hud.T4, Hud.OR); return
	for d in Taule.LOTS: var b := _boite(v); _txt(b, "%s : %d %s" % [Empire.DROGUES[d].n, Taule.LOTS[d][0], Empire.DROGUES[d].u], 26, Hud.T2, Hud.OR); for k in Taule.VOIES: var h := _ligne(b); var O: Array = Taule.VOIES[k]; var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "%s, %d h environ" % [O[0], int(O[1])], 23, Hud.T2); _txt(c, O[4], 19, null, Color(Hud.IVOIRE, 0.7)); _b(h, Campagne.eur(T.prix_colis(d, k)), _commander.bind(d, k), T.P.argent >= T.prix_colis(d, k) or Campagne.C.argent >= T.prix_colis(d, k), 22)
func _commander(d: String, k: String) -> void: var r = jv.detenu.T.commander(d, k); mot = r if r else "« C’est noté. Sois là. »"; jv.sons.jouer("ok" if r == "" else "non"); refaire()
func _gars() -> void:
	var T = jv.detenu.T; var n: String = arg; var q = T.gars(n); var e: Dictionary = T.P.gars[n]; var o = T.veut(n); var v := _page(n, "%s, cellule %d. En poche : %s." % [{"calme": "Tranquille", "nerveux": "Nerveux", "riche": "Il a les moyens", "caïd": "Un caïd", "balance": "On dit qu’il parle aux surveillants"}[q[4]], q[5] + 1, Campagne.eur(e.argent)]); var b := _boite(v); _couple(b, "Humeur", ""); _jauge(b, e.humeur); _txt(b, "« %s »" % o.mot, 27, Hud.T4, Hud.OR, L - 70)
	if not o.has("d"): return
	_couple(b, "Il prend %d de %s" % [o.n, Empire.DROGUES[o.d].n.to_lower()], "%s pièce" % Campagne.eur(o.prix), Hud.OR); var h := _ligne(b); for z in [["D’accord", 1.0], ["Plus cher", 1.3], ["Prix d’ami", 0.8]]: _b(h, z[0], _vendre_gars.bind(n, o, z[1]))
func _vendre_gars(n: String, o: Dictionary, k: float) -> void: var r = jv.detenu.T.vendre(n, o, k); mot = "« %s »" % r.mot; jv.sons.jouer("billets" if r.ok else "non"); refaire()
func _caid() -> void:
	var r: Dictionary = arg; var T = jv.detenu.T; _page("%s te barre la route" % r.qui, "« Ici, on partage. %s, et on reste amis. »" % Campagne.eur(r.x), [["Payer", func(): T.payer_caid(r); jv.fermer()], ["Se battre", _bagarre.bind(r.qui)]])
func _bagarre(q: String) -> void:
	var g = randf() < 0.42 + jv.V.prison.rep / 250.0; jv.detenu.T.bagarre(q, g); jv.fermer(); jv.sons.jouer("coup"); jv.dire("%s est au tapis. Personne n’a rien vu." % q if g else "Tu te réveilles par terre. Une partie de ton argent a disparu.", "or" if g else "bad"); if not g: jv.j.terre = 2.5; Empire.stat("terre", 1)
