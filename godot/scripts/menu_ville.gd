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
	if k != id: mot = ""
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
	var v := _page("Pause", "La ville t’attend. Ta partie s’enregistre toute seule." if not Reseau.a_plusieurs() else "La rue continue pendant que ce menu est ouvert.", [["Quitter vers le titre", jv.quitter]]); var b := _boite(v); for q in [["Z Q S D", "marcher, conduire"], ["Maj / C", "courir, marcher sans bruit"], ["E", "agir, garder appuyé"], ["F", "monter, voler une voiture, descendre"], ["V", "changer de vue"], ["T  ·  M", "téléphone, carte"], ["R  ·  K", "radio, klaxon"]]: _couple(b, q[1].capitalize(), q[0], Hud.OR)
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
		if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES: _couple(b, "Le code pour te rejoindre", Reseau.code(), Hud.OR)
		for a in Reseau.amis.values():
			var h2 := _ligne(b); var la: Dictionary = jv.coop.A.get(a.i, {}); var ou := "à la planque" if la.is_empty() else ("dans un bâtiment" if la.dans != -1 else "%s, à %d m" % [Ville.quartier(la.p.x, la.p.z), int(la.p.distance_to(jv.ici()))]); _etire(_txt(h2, "%s : %s" % [a.n, ou], 22, null, Reseau.COUL[a.i]))
			_b(h2, "Le rejoindre", func(): jv.gps = la.p; jv.coop.suivi = a.i; jv.fermer(), not la.is_empty() and la.dans == -1, 20)
			for x in [100.0, 1000.0]: _b(h2, "Donner %d €" % int(x), func(): if Reseau.gang.donner(a.i, x): jv.sons.jouer("billets"); mot = "%s a reçu %s." % [a.n, Campagne.eur(x)]; refaire(), Campagne.C.argent >= x, 20)
	b = _boite(v); _txt(b, "Taxi", 25, Hud.T2, Hud.OR); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 8); b.add_child(g)
	for k in ["planque", "garage", "bijouterie", "neon", "velvet", "avocat", "concession", "tailleur", "kebab", "sport", "port", "fourriere"]: var p: Vector3 = jv.place_de(k)[0]; _b(g, "%s   %s" % [CarteVille.nom(k), Campagne.eur(jv.prix_taxi(p))], func(): jv.taxi(p, CarteVille.nom(k)), jv.vie.etoiles == 0 and Empire.peut(jv.prix_taxi(p)), 21)
	for k in Empire.POINTS: if V.points[k].equipe or k == "halles": var p = jv.point(k); _b(g, "%s   %s" % [Empire.POINTS[k].n, Campagne.eur(jv.prix_taxi(p))], func(): jv.taxi(p, Empire.POINTS[k].n), jv.vie.etoiles == 0 and Empire.peut(jv.prix_taxi(p)), 21)
	b = _boite(v); var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "Une voiture du gang", 25, Hud.T2, Hud.OR); _txt(c, "Une Dacia Logan sans histoire, garée au coin de la rue." if Progression.acces("equipe") else Progression.manque("equipe"), 20, null, Color(Hud.IVOIRE, 0.75), 520); _b(h, "Appeler", _fonction, Progression.acces("equipe") and jv.auto == null and jv.piece == null)
	var qq := Ville.quartier(jv.ici().x, jv.ici().z)
	if Empire.chaleur(qq) >= 10:
		b = _boite(v); _txt(b, "Le commissaire Vasseur", 25, Hud.T2, Hud.OR); _txt(b, ("%s : la police y tourne à %d sur 100. Contre une enveloppe, il envoie ses hommes ailleurs, une fois par jour." % [qq, int(Empire.chaleur(qq))]) if Progression.acces("commissaire") else Progression.manque("commissaire"), 21, null, Color(Hud.IVOIRE, 0.88), L - 70)
		if Progression.acces("commissaire"): _achat(_ligne(b), "Déjà vu aujourd’hui" if V.arrose == V.jour else "Donner l’enveloppe", Empire.prix_silence(qq), Empire.acheter_silence.bind(qq), V.arrose != V.jour)
	b = _boite(v); _txt(b, "Le fourgon blindé Valgarde", 25, Hud.T2, Hud.OR); for t in jv.fourgon.resume(): _txt(b, t, 21, null, Color(Hud.IVOIRE, 0.88), L - 70)
	if V.fourn.ouvert: b = _boite(v); _txt(b, "Le contact du club", 25, Hud.T2, Hud.OR); _txt(b, "Cocaïne très pure, livrée à la planque. Encore %d g aujourd’hui." % int(Empire.fourn_reste()), 21); h = _ligne(b); for q in [25.0, 50.0, 150.0]: _achat(h, "%d g" % int(q), q * Empire.FOURN[1], func(): return Empire.acheter_fourn(q), Empire.fourn_reste() >= q)
	if V.vip: b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Contrat VIP : %s" % V.vip.qui, 25, Hud.T2, Hud.OR); _txt(b, "%d %s de %s, %s au moins, avant 5 h. Il paie %s." % [int(V.vip.g), Empire.DROGUES[V.vip.d].u, Empire.DROGUES[V.vip.d].n.to_lower(), Empire.qualite(V.vip.pur), Campagne.eur(V.vip.prix)], 21, null, Hud.IVOIRE, L - 70); var pv = jv.point(V.vip.ou); _b(b, "Livrer maintenant" if pv.distance_to(jv.ici()) < 30 else "Me guider jusqu’à lui", _vip.bind(pv))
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
	var r: Dictionary = jv.V.rackets.get(n, {}); var b := _boite(v); _txt(b, "Protection", 26, Hud.T2, Hud.OR); _txt(b, "Tu passes, il paie, chaque jour. Trop de pression, et il finit par appeler la police.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70)
	if r: _couple(b, "Il te verse", "%d %% de la recette, environ %s par jour" % [r.pct, Campagne.eur(Empire.rente(n))] if r.pct else "rien", Hud.OR); _couple(b, "Peur", ""); _jauge(b, r.peur / 100.0); _couple(b, "Envie d’appeler la police", ""); _jauge(b, r.flics / 90.0, Hud.ROUGE)
	var h := _ligne(b); for q in [["Lui parler calmement", 0.2], ["Hausser le ton", 0.6], ["Casser quelque chose", 1.0]]: _b(h, q[0], _presser.bind(n, q[1]))
func _presser(n: String, f: float) -> void:
	var z := Empire.pression(n, f); mot = "« %s »" % z.mot; jv.sons.jouer("verre" if f >= 1 else "clic")
	if z.police: jv.fermer(); jv.vie.chercher(2); jv.dire(z.mot, "bad")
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
	jv.V.garage[i].etat = 1.0; if jv.mienne_i == i: jv.mienne.etat = 1.0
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
# ───── restaurants, coiffeur, basket, docks, fourrière
func _manger() -> void:
	var S: Salle = jv.piece; var o = jv.sorties; var a_moi: bool = jv.V.commerces.has(S.k) and jv.V.commerces[S.k].a_moi; var v := _page(Salle.LIEUX[S.k].n, "La maison t’invite, patron." if a_moi else "Manger soigne et donne du souffle : tu cours plus longtemps et tu récupères plus vite.")
	for i in Sorties.CARTES[S.type].size(): var P: Array = Sorties.CARTES[S.type][i]; var h := _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, P[0], 25, Hud.T2); _txt(c, "+ %d santé, en forme %d h" % [int(P[2]), int(P[3])], 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Sur place", 0.0 if a_moi else float(P[1]), o.commander.bind(i))
	var b := _boite(v); var h := _ligne(b); _etire(_txt(h, "À emporter : %d / %d dans ta poche. Touche H pour manger, n’importe où." % [int(jv.V.encas), Sorties.POCHE], 21, null, Hud.IVOIRE, 460)); _achat(h, "Un de plus", Sorties.EMPORTER, o.commander.bind(0, true), int(jv.V.encas) < Sorties.POCHE)
	if S.type == "cafe": b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Une tournée pour tout le monde", 25, Hud.T2, Hud.OR); _txt(b, "Les langues se délient : un arrêt du fourgon blindé, ou une belle maison à visiter.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Offrir la tournée" if int(jv.V.tournee) != int(jv.V.jour) else "Déjà fait aujourd’hui", Sorties.TOURNEE, o.tournee, int(jv.V.tournee) != int(jv.V.jour))
	if not a_moi: b = _boite(v, Color(Hud.ROUGE, 0.12)); _txt(b, "La caisse", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); _txt(b, "Quelques centaines d’euros, et la police dans la minute. Tu ne pourras plus revenir pendant trois jours.", 21, null, Hud.IVOIRE, L - 70); _b(b, "« Vide ta caisse. »", o.braquer_caisse)
func _salon() -> void:
	var o = jv.sorties; var v := _page("Barber 21", "« Assieds-toi. Quand tu te lèves, même ta mère hésite. » Une nouvelle tête fait oublier la tienne : videurs, patrouilles, voisins."); var F: bool = Reglages.v.get("femme", false); var L0: Array = Sorties.TETES[F]; var vu: String = arg if arg is String else ""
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
