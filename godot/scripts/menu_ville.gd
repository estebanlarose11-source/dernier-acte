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
func _init(v: JeuVille) -> void: jv = v; layer = 5; process_mode = PROCESS_MODE_ALWAYS; pg = PagesGarage.new(self); pp = PagesProd.new(self); pc = PagesCasino.new(self); pn = PagesNuits.new(self); pf = PagesFosse.new(self); ps = PagesSecours.new(self); pm = PagesMontres.new(self); pa = PagesArmes.new(self); pgo = PagesGolf.new(self); pna = PagesNature.new(self)
var pg: PagesGarage
var pp: PagesProd
var pc: PagesCasino
var pn: PagesNuits
var pf: PagesFosse
var ps: PagesSecours
var pm: PagesMontres
var pa: PagesArmes
func _armurier() -> void: pa.parler()
func _rayon_armes() -> void: pa.rayon()
func _arme_v() -> void: pa.arme()
func _munitions() -> void: pa.munitions()
func _arriere() -> void: pa.arriere()
func _horloger() -> void: pm.horloger()
func _montre() -> void: pm.montre()
func _collection() -> void: pm.collection()
func _ma_montre() -> void: pm.ma_montre()
var pgo: PagesGolf
var pna: PagesNature
func _nature() -> void: pna.page()
func _secours_accueil() -> void: ps.accueil()
func _golf() -> void: pgo.page()
func _secours_costa() -> void: ps.costa()
func _fosse_book() -> void: pf.book()
func _fosse_soin() -> void: pf.soin()
func _artiste() -> void: pn.artiste()
func _nuit_vente() -> void: pn.vente()
func _nuits() -> void: pn.gestion()
func _nuit_amen() -> void: pn.amenager()
func _nuit_venue() -> void: pn.venue()
func _nuit_gens() -> void: pn.parler()
func _nuit_client() -> void: pn.client()
func _caisse_casino() -> void: pc.caisse()
func _bar_casino() -> void: pc.bar()
func _casino_jeu() -> void: pc.jeu()
func _ready() -> void: Hud.polices(); add_child(racine); racine.mouse_filter = Control.MOUSE_FILTER_IGNORE; racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); racine.theme = th; Menus.styles(th)
func fermer() -> void:
	if id and _dite: jv.sons.voix.stop()
	id = ""; mot = ""; _mob = "-"; fermable = true; _qui = ""; _dite = ""; _vider(); if causerie: causerie.finir()
func _vider() -> void:
	_touches = []
	for c in racine.get_children(): racine.remove_child(c); c.queue_free()
func ouvrir(k: String, a = null) -> void:
	if k != id: mot = ""; _sur = ""; _qui = ""
	neuve = not _refait; id = k; arg = a; fermable = not k in ["arrete", "caid"]; _vider(); call("_" + k); if neuve and k != "carte": Images.entrer(racine)
	if causerie and _touches.is_empty() and not _refait: causerie.finir()
var _refait := false
func refaire() -> void:
	if id: _refait = true; ouvrir(id, arg); _refait = false

# ───── pièces
func _txt(p: Node, t: String, z := 23, f: Font = null, c := Hud.IVOIRE, w := 0.0) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", z); l.add_theme_font_override("font", f if f else Hud.T3); l.add_theme_color_override("font_color", c); if w > 0: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w
	p.add_child(l); if "«" in t: _entendre(t)
	return l
## ce que dit la personne d'en face s'entend, une seule fois
var _qui := ""
var _dite := ""
func _entendre(t: String) -> void: var x := Paroles.phrase(t); if x != _dite and jv.sons.parler(x, _qui, null, Paroles.femme(_qui), hash(_qui)) > 0: _dite = x
func _b(p: Node, t: String, f: Callable, ok := true, z := 24) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", z); b.add_theme_font_override("font", Hud.T2); b.disabled = not ok; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); f.call()); return b
func _achat(p: Node, t: String, x: float, f: Callable, ok := true) -> void:
	var b := _b(p, "%s   %s" % [t, Campagne.gros(x)], _acheter.bind(f), ok and Empire.peut(x)); if not b.disabled: b.add_theme_color_override("font_color", Hud.OR)
func _acheter(f: Callable) -> void: jv.sons.jouer("billets" if f.call() else "non"); refaire()
func _page(titre: String, sous := "", pied := []) -> VBoxContainer:
	var P := Images.panneau(racine, L, titre, Images.page(id, arg)); var ar := VBoxContainer.new(); ar.add_theme_constant_override("separation", -4); ar.size_flags_vertical = Control.SIZE_SHRINK_END; P[1].add_child(ar); _txt(ar, Campagne.gros(Campagne.C.argent), 44, Hud.T1, Hud.IVOIRE).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; if jv.V.propre > 0: _txt(ar, "propre  " + Campagne.gros(jv.V.propre), 19, Hud.T3, Color("a8d8a0"))
	var sc := ScrollContainer.new(); racine.add_child(sc); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.anchor_left = 1; sc.anchor_right = 1; sc.anchor_bottom = 1; sc.offset_left = -L - 48; sc.offset_right = -40; sc.offset_top = P[0]; sc.offset_bottom = -104
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); v.custom_minimum_size.x = L - 20; sc.add_child(v); if sous: _txt(v, sous, 22, Hud.T3, Color(Hud.IVOIRE, 0.85), L - 20)
	Aide.bouton(P[1], id, refaire); Aide.carte(v, id, L - 70, refaire)
	if mot: _txt(v, mot, 25, Hud.T4, Hud.OR, L - 20)
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 12); racine.add_child(f); f.anchor_left = 1; f.anchor_right = 1; f.anchor_top = 1; f.anchor_bottom = 1; f.offset_left = -L - 48; f.offset_right = -50; f.offset_top = -84; f.offset_bottom = -28
	for q in pied: _b(f, q[0], q[1], q[2] if q.size() > 2 else true, 26)
	if fermable: var b := _b(f, "Fermer", jv.fermer, true, 26); Images.avec_touche(b, "Échap"); if Input.get_connected_joypads(): b.grab_focus()
	return v
## quelqu'un en face : son nom, ce qu'il dit, et tes réponses, numérotées. L = [[réponse, détail, geste, possible, danger], …]
var _touches: Array = []
var infos := []                # [[nom, valeur, alerte], …] : montrés dans un coin pendant qu'on parle
var neuve := true              # la page vient d'être ouverte (faux quand elle est refaite)
var causerie: Causerie
func _face(qui: String, sous: String, dit: String, L: Array, barre := -1.0, c := Hud.OR) -> void:
	_qui = qui; var x := mot if mot else dit; if causerie == null: causerie = Causerie.new(jv); add_child(causerie)
	var n := not causerie.active(); if "«" in dit and n: causerie.commencer()
	_touches = causerie.montrer(self, qui, sous, x, L, barre, c, neuve and n or neuve and not causerie.active()); infos = []
func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	var n: int = e.physical_keycode - KEY_1 if e.physical_keycode < KEY_KP_1 else e.physical_keycode - KEY_KP_1
	if id and n >= 0 and n < _touches.size(): _repondre(n)
	elif id == "telephone" and e.physical_keycode == KEY_BACKSPACE and arg != null: get_viewport().set_input_as_handled(); ouvrir("telephone")
func _repondre(n: int) -> void:
	get_viewport().set_input_as_handled(); if not _touches[n].disabled: _touches[n].pressed.emit()
func _etire(l: Control) -> Control: l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return l
func _boite(p: Node, c := Color(1, 1, 1, 0.05)) -> VBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", Menus.carte(c)); p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); a.add_child(v); return v
func _ligne(p: Node) -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); p.add_child(h); return h
func _couple(p: Node, a: String, z: String, c := Hud.IVOIRE) -> void: var h := _ligne(p); _etire(_txt(h, a, 22, null, Color(Hud.IVOIRE, 0.8))); _txt(h, z, 23, Hud.T2, c)
func _jauge(p: Node, a: float, c := Hud.OR) -> void:
	var b := ProgressBar.new(); b.show_percentage = false; b.max_value = 1.0; b.value = clampf(a, 0, 1); b.custom_minimum_size.y = 8; for q in [["background", Color(0, 0, 0, 0.5)], ["fill", c]]: var s := StyleBoxFlat.new(); s.bg_color = q[1]; b.add_theme_stylebox_override(q[0], s)
	p.add_child(b)

# ───── pause, téléphone, carte
func _pause() -> void:
	var p := EcranPause.new(jv.sons, "La rue continue pendant que ce menu est ouvert." if Reseau.a_plusieurs() else "Ta partie s’enregistre toute seule."); var L := [["Reprendre", jv.fermer, true]]
	if not jv.detenu: L.append(["Carte", func(): jv.ouvrir("carte")]); L.append(["Téléphone", func(): jv.ouvrir("telephone")]); L.append(["Le guide : quoi faire ?", func(): jv.ouvrir("telephone", "conseils")])
	L.append(["Réglages", func(): jv.ouvrir("reglages")]); L.append(["Changer les touches", func(): jv.ouvrir("reglages", "touches")])
	if Reseau.role == "hote": L.append(["Sauvegarder la campagne", EcranPause.sauver])
	if Reseau.role != "invite" or Reseau.droit > 0: L.append(["Mode menu  (F10)", func(): jv.fermer(); PanneauHote.montrer(true)])
	L.append(["Quitter vers le titre", jv.quitter]); p.L = L; if not jv.detenu: p.jv = jv
	p.infos = [["En poche", Campagne.gros(Campagne.C.argent)], ["Argent propre", Campagne.gros(jv.V.propre)], ["Niveau du gang", str(Progression.palier() + 1)], ["Police", "%d étoile%s" % [jv.vie.etoiles, "s" if jv.vie.etoiles > 1 else ""] if jv.vie.etoiles else "Tranquille"]]
	var e := Conseils.maintenant(); if e: p.but = Conseils.fiche(e).slice(0, 2)
	racine.add_child(p); if Reseau.role == "hote" and Reseau.amis.size() < Reseau.INVITES: p.loin()
func _reglages() -> void:
	var e := EcranReglages.new(jv.sons); if arg: e.onglet = arg
	racine.add_child(e); e.ferme.connect(func(): jv.ouvrir("pause"))
## en sortant de prison : par où on commence. Une carte par domaine, avec ce que chaque ami a pris
func _depart() -> void:
	fermable = false; var f := ColorRect.new(); f.color = Color(0.030, 0.031, 0.034, 0.94); racine.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); racine.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 90; v.offset_right = -90; v.offset_top = 56; v.offset_bottom = -50
	_txt(v, "Dans quoi tu te lances ?", 62, Hud.T1); _txt(v, "Choisis par où tu commences. Le reste ne se ferme jamais : tu pourras tout faire plus tard." + (" Chacun prend le sien : ainsi le gang démarre plusieurs affaires d’un coup." if Reseau.a_plusieurs() else ""), 25, Hud.T3, Color(Hud.IVOIRE, 0.8))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var un: Button = null
	for k in Conseils.D:
		var D: Dictionary = Conseils.D[k]; var co := Color(D.coul); var a := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0.055, 0.075, 0.105); s.border_width_top = 6; s.border_color = co; s.set_corner_radius_all(6); a.add_theme_stylebox_override("panel", s); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(a)
		var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 0); a.add_child(c); var ph := Affaires.photo({"braquage": "coups", "nuit": "rubis"}.get(k, k)); if ph: var t := TextureRect.new(); t.texture = ph; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.custom_minimum_size = Vector2(0, 250); c.add_child(t)
		var mg := MarginContainer.new(); for q in ["left", "right", "top", "bottom"]: mg.add_theme_constant_override("margin_" + q, 22)
		mg.size_flags_vertical = Control.SIZE_EXPAND_FILL; c.add_child(mg); var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 9); mg.add_child(w); var l := (racine.size.x - 240) / 4.0 - 48
		_txt(w, D.n, 36, Hud.T1); _txt(w, D.d, 22, Hud.T3, Color(Hud.IVOIRE, 0.85), l); _txt(w, D.gain, 21, Hud.T2, Hud.OR, l); _txt(w, D.risque, 20, Hud.T3, Color(Hud.IVOIRE, 0.65)); _txt(w, "Pour démarrer : " + D.don + ".", 21, Hud.T2, co.lightened(0.3), l); _txt(w, "D’abord : " + Conseils.E[D.E[0]][0].to_lower() + ".", 20, Hud.T3, Color(Hud.IVOIRE, 0.7), l)
		var z := Control.new(); z.size_flags_vertical = Control.SIZE_EXPAND_FILL; w.add_child(z); var pr := []
		for p in jv.V.voies: if p != Conseils.moi() and jv.V.voies[p] == k: pr.append(str(Campagne.C.perso.get(p, {}).get("n", "Un ami")))
		if pr: _txt(w, "Déjà pris par " + ", ".join(pr), 20, Hud.T4, co.lightened(0.4), l)
		var b := _b(w, "Je commence par là", func(): Conseils.choisir(k); jv.sons.jouer("billets"); fermable = true; jv.fermer(); jv.hud.carte(D.n, "Pour démarrer : " + D.don, "Le guide est en haut à gauche. Touche G pour y aller")); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; if un == null: un = b
	if un: un.grab_focus()
## la fin d'un acte : ce qu'on a fait, ce qui s'ouvre, qui vient ensuite
func _acte() -> void:
	var n: int = arg; fermable = false; var f := ColorRect.new(); f.color = Color(0.022, 0.023, 0.027, 0.95); racine.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); racine.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 150; v.offset_right = -150; v.offset_top = 70; v.offset_bottom = -50
	_txt(v, "ACTE %d TERMINÉ" % n, 24, Hud.T2, Hud.OR); _txt(v, Missions.ACTES[n][0], 78, Hud.T1); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 22); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h)
	var L: Array = Missions.L().filter(func(m): return int(m.acte) == n); var b1 := _boite(_colonne(h)); _txt(b1, "Ce que tu as repris", 28, Hud.T2, Hud.OR); for m in L: if m.ouvre != "Fin de l’acte %d" % n: _txt(b1, "✓  " + m.ouvre, 23, Hud.T3, Color("8fd69a"), 440)
	var b2 := _boite(_colonne(h)); _txt(b2, "Ils sont avec toi", 28, Hud.T2, Hud.OR); for k in ["pixel", "falco", "tarek"]: _txt(b2, "%s, %s" % [Histoire.GENS[k][0], Histoire.GENS[k][1].to_lower()], 23, Hud.T3, Hud.IVOIRE, 440)
	var d := Missions.choix("a5"); _txt(b2, "Le Borgne", 28, Hud.T2, Hud.ROUGE.lightened(0.3)); _txt(b2, "Il t’attendra debout." if d != "b" else "Il veut ta peau.", 23, Hud.T3, Hud.IVOIRE, 440)
	var b3 := _boite(_colonne(h)); _txt(b3, "Ensuite", 28, Hud.T2, Hud.OR); _txt(b3, "Acte %d : %s" % [n + 1, Missions.ACTES[n + 1][0]], 30, Hud.T1, Hud.IVOIRE, 440); _txt(b3, Missions.ACTES[n + 1][1], 23, Hud.T3, Color(Hud.IVOIRE, 0.85), 440)
	if not Missions.en_acte(): _txt(b3, "Cet acte arrive dans une prochaine version. D’ici là, la ville est à toi : braquages, trafic, voitures, business.", 21, Hud.T4, Color(Hud.IVOIRE, 0.7), 440)
	var b := _b(v, "Continuer", func(): fermable = true; jv.fermer(); if Conseils.voie() == "" and not Missions.en_acte(): jv.ouvrir("depart")); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.grab_focus()
func _colonne(h: Node) -> Control: var c := VBoxContainer.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); return c
func _telephone() -> void:
	if jv.detenu: _avocat(); return
	racine.add_child(Mobile.new(self, arg if arg != null else ""))
var _mob := "-"                # la dernière application montrée
## le cartel achète en gros ; en dessous, les trois bandes
func _cartel() -> void:
	var V = jv.V; var G := jv.gangs; var v := _page("Le cartel", "Ils achètent beaucoup d’un coup, moins cher que dans la rue, mais pas plus que leur compte de la journée. Tu charges un Duster devant le QG et tu le conduis au rendez-vous."); var b := _boite(v, Color(Hud.OR, 0.08)); _couple(b, "Leur confiance", "+ %d %% sur les prix" % int(V.cartel / 4.0), Hud.OR); _jauge(b, V.cartel / 100.0); if Progression.acces("cartel"): _couple(b, "Ils achètent encore aujourd’hui", Campagne.eur(roundf(Empire.cartel_reste())), Hud.OR)
	if not Progression.acces("cartel"): _txt(b, Progression.manque("cartel"), 21, Hud.T4, Hud.ROUGE.lightened(0.3), L - 70)
	elif V.convoi != null:
		var c: Dictionary = V.convoi; _txt(b, "En route : %d %s de %s, %s. Il reste %d h." % [int(c.g), Empire.DROGUES[c.d].u, Empire.DROGUES[c.d].n.to_lower(), Campagne.eur(c.prix), maxi(0, ceili(float(c.get("limite", 0.0)) - Empire.temps()))], 22, null, Hud.IVOIRE, L - 70); var h := _ligne(b)
		if G.a_moi_convoi(): _b(h, "Me guider au rendez-vous", func(): jv.gps = G.rdv(); jv.fermer())
		_b(h, "Tout annuler", func(): G.annuler(); mot = "« On n’aime pas attendre pour rien. »"; refaire())
	elif V.drogue.is_empty(): _txt(b, "Il n’y a rien à vendre au QG. Rapporte de la marchandise de la campagne.", 21, null, Color(Hud.IVOIRE, 0.8), L - 70)
	else: for d in V.drogue:
		var lot: float = Empire.DROGUES[d].caisse; var g: float = floorf(V.drogue[d].g); _txt(b, "%s, %s : %d %s au QG" % [Empire.DROGUES[d].n, Empire.qualite(V.drogue[d].pur), int(g), Empire.DROGUES[d].u], 22)
		if g < lot: _txt(b, "Il leur en faut au moins %d." % int(lot), 20, null, Color(Hud.IVOIRE, 0.65)); continue
		var pris := minf(g, Empire.cartel_prend(d)); if pris < lot: _txt(b, "Ils ont leur compte pour aujourd’hui. Reviens demain, ou agrandis le QG.", 20, null, Color(Hud.IVOIRE, 0.65), L - 70); continue
		g = pris; var h := _ligne(b); for q in ([lot, g] if g < lot * 3 else [lot, floorf(g / 2), g]): _b(h, "%d : %s" % [int(q), Campagne.eur(Empire.offre_cartel(d, q))], func(): if G.charger(d, q): jv.sons.jouer("sac"); jv.fermer(); jv.dire("Le Duster est chargé, devant le QG. Cinq heures pour livrer", "or"), jv.auto == null, 21)
	for g in Bandes.GANGS:
		var Q: Dictionary = Bandes.GANGS[g]; b = _boite(v); var h := _ligne(b); _etire(_txt(h, Q.n, 26, Hud.T2, Color(Q.coul).lightened(0.25))); _txt(h, Bandes.humeur(g), 21, null, Color(Hud.IVOIRE, 0.85)); var C := Bandes.coins(g); _txt(b, "Chef : %s. %s" % [Q.chef, "Ils tiennent %s." % ", ".join(C.map(func(k): return Empire.POINTS[k].n)) if C else "Ils ne tiennent aucun coin."], 20, null, Color(Hud.IVOIRE, 0.75), L - 70); _jauge(b, Bandes.etat(g).haine / 100.0, Hud.ROUGE)
		_txt(b, "%s : environ %s chez eux, %d hommes." % [Rivaux.mot(g), Campagne.gros(Rivaux.richesse(g)), Rivaux.hommes(g)], 20, null, Color(Hud.IVOIRE, 0.75), L - 70)
		if Rivaux.offre(g):
			_txt(b, "%s demande une trêve et propose %s." % [Q.chef, Campagne.eur(Rivaux.dedommage(g))], 22, Hud.T2, Hud.OR, L - 70)
			if Reseau.role != "invite": var z := _ligne(b); _b(z, "Accepter", func(): jv.sons.jouer("billets" if Rivaux.accepter(g, true) else "non"); refaire()); _b(z, "Refuser", func(): Rivaux.accepter(g, false); refaire())
## face à une bande : payer, menacer, ou se battre
func _clan() -> void:
	var g: String = arg.g; var k: String = arg.k; var G := jv.gangs; var coin: bool = arg.r == "coin"; var h: float = Bandes.etat(g).haine; var R := []
	R.append(["Payer la trêve", "Trois jours de paix : %s" % Campagne.eur(Bandes.prix_treve(g)), func(): _acheter(Bandes.faire_treve.bind(g)), not Bandes.treve(g) and Empire.peut(Bandes.prix_treve(g))])
	if coin and Bandes.tient(k): R.append(["Racheter le coin", "Ils s’en vont sans histoire : %s" % Campagne.eur(Bandes.prix_coin(k)), func(): _acheter(_racheter.bind(k)), Empire.peut(Bandes.prix_coin(k))])
	if coin: R.append(["« Dégagez. »", "%d %% de chances. Une arme longue les impressionne" % int(Bandes.chance_peur(g, G.longue()) * 100), _degager.bind(k), int(Bandes.etat(g).dit) != int(jv.V.jour)])
	R.append(["Frapper le premier", "Ils se battent tous", func(): jv.fermer(); G.colere(arg.r, k), true, true])
	_face(Bandes.GANGS[g].n, Bandes.humeur(g), "« On ne se connaît pas. Dis vite ce que tu veux. »" if h < 16 else ("« Tu as du culot de venir ici. »" if h < Bandes.CHERCHE else "« Donne-moi une raison de ne pas te sortir d’ici. »"), R, h / 100.0, Hud.ROUGE.lightened(0.3))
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
func _carte() -> void: racine.add_child(GrandeCarte.new(jv, self))

# ───── la planque à vendre, et le retour d'un braquage quand on n'en a pas encore
func _planque() -> void:
	var x := Empire.PLANQUE; var a: float = Campagne.C.argent; var v := _page("Le QG", "Un ancien dépôt, une porte blindée, pas de voisins. Le propriétaire veut des billets, et ne posera pas de questions.")
	var b := _boite(v); var h := _ligne(b); _etire(_txt(h, "Prix", 27, Hud.T2)); _txt(h, Campagne.eur(x), 34, Hud.T1, Hud.OR); _jauge(b, a / x); _txt(b, "Il te manque %s" % Campagne.eur(x - a) if a < x else "Tu as de quoi payer", 21, null, Color(Hud.IVOIRE, 0.8))
	b = _boite(v); _txt(b, "Ce que ça change", 25, Hud.T2, Hud.OR)
	for q in [["Billets", "%s au studio, 15 000 € ici, puis jusqu’à 120 millions" % Campagne.eur(Campagne.STUDIO)], ["Butin", "%d kg sous le lit, un vrai coffre à bijoux ici" % int(JeuVille.LIT)], ["Drogue", "150 doses au studio, %d ici" % int(Empire.RESERVE[0][1])], ["Équipe", "Perceurs, conducteurs, tireurs, et Pixel sur place"], ["Établi", "Meilleures armes, perceuses, sacs, voiture"]]: _couple(b, q[0], q[1])
	_achat(_ligne(b), "Acheter le QG", x, _prendre_planque)
func _prendre_planque() -> bool:
	if not Empire.acheter_planque(): return false
	jv.sons.jouer("sting"); jv.fermer(); jv.entrer_planque.call_deferred(); return true
func _bilan() -> void:
	var B: Dictionary = arg; var ok: bool = B.ok; var v := _page("Le bilan", Campagne.LIEUX[B.lieu].n, [["Revendre le butin", func(): ouvrir("telephone", "butin"), not Campagne.C.stock.is_empty()]]); _txt(v, B.why, 25, Hud.T2, Hud.IVOIRE, L - 30); var b := _boite(v, Color(1, 1, 1, 0.05) if ok else Color(0.5, 0.08, 0.05, 0.25))
	if ok:
		_txt(b, Campagne.eur(B.brut), 62, Hud.T1, Hud.OR); _couple(b, "Billets rapportés au studio", Campagne.eur(B.cash)); if B.brade > 0: _couple(b, "Plus de place : perdu", "− " + Campagne.eur(B.brade), Hud.ROUGE.lightened(0.2))
		if B.objets: _txt(b, "À revendre : " + ", ".join(B.objets.keys().map(func(k): return "%s × %d" % [Campagne.OBJ[k].n, B.objets[k]])), 21, null, Color(Hud.IVOIRE, 0.85), L - 70)
	else:
		_txt(b, "Arrêté : tout le butin est perdu" if B.arrete else "Aucun butin cette fois", 32, Hud.T1, Hud.ROUGE.lightened(0.15)); if B.caution > 0: _couple(b, "Avocat et caution", Campagne.eur(B.caution))
	if B.get("xp", 0) > 0: _couple(_boite(v, Color(Hud.OR, 0.10)), "Notoriété du gang", "+ %d" % B.xp, Hud.OR)
	for q in B.get("defis", []): _txt(v, ("★  " if q[0] else "☆  ") + q[1], 22, Hud.T3, Hud.OR if q[0] else Color(Hud.IVOIRE, 0.55))
	for x in B.notes: _txt(v, x, 21, null, Color(Hud.IVOIRE, 0.8), L - 30)
func vendre_tout(qui: String) -> void:
	var t := 0.0; for f in Campagne.ACHETEURS[qui]: t += Campagne.vendre(f).t
	mot = "« Marché conclu : %s. »" % Campagne.eur(t) if t > 0 else "« Tu n’as plus de place pour ranger l’argent. »"; jv.sons.jouer("billets" if t > 0 else "non"); jv.garder(); refaire()
# ───── lieux à braquer, gérants
func _lieu() -> void:
	var k: String = arg; var q: Dictionary = Campagne.LIEUX[k]; Campagne.C.cible = k; var m := Campagne.manque(); var faits := int(Campagne.C.faits.get(k, 0))
	var v := _page(q.n, q.d, [["Braquer maintenant" if m == "" else m, func(): jv.braquer(k), m == "" and jv.vie.etoiles == 0], ["Préparer au QG", func(): jv.gps = jv.ville.lieux.planque.porte; jv.fermer(), Empire.abri()]]); var b := _boite(v); _couple(b, "À voler", q.but, Hud.OR); if Grand.total_de(k) > 0.0: Grand.voir(k); _couple(b, "Butin total disponible", Campagne.eur(Grand.total_de(k)), Hud.OR)
	_couple(b, "Déjà braqué", "jamais" if faits == 0 else "%d fois" % faits); if Campagne.vigi(k): _couple(b, "Vigilance", "renforcée", Hud.ROUGE.lightened(0.2))
	if jv.V.badges: _couple(b, "Badge volé", "l’alarme sera retardée", Hud.OR)
	if Campagne.genre(k) == "petit" and k not in ["bijouterie", "galerie", "yacht", "train"] and not Grand.G.has(k): _pression(v, q.n)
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
## ce qu'on sait du code de la grande porte
func _papiers() -> void:
	var l: String = arg; var v := _page("Le code de la grande porte", "%s. Trois papiers, un seul code. Le troisième est toujours à l’intérieur." % Campagne.LIEUX[l].n); Enigme.montrer(v, l, _txt)
var _ps: PagesSoc
func pages_soc() -> PagesSoc:
	if _ps == null: _ps = PagesSoc.new(jv.sons, func(): refaire())
	_ps.ici = false; _ps.quand_gps = func(k: String):
		if k.begins_with("stock:"): jv.sorties.aller_charger(k.substr(6)); return
		if jv.ville.lieux.has(k): jv.fermer(); jv.guide.aller(jv.ville.lieux[k].porte, Empire.COMMERCES[k].n)
	return _ps
func _commerce() -> void:
	var k: String = arg; var C: Dictionary = Empire.COMMERCES[k]; var v := _page(C.n, "" if jv.V.commerces[k].a_moi else "%s. %s" % ["Ouvert" if Empire.ouvert(k) else "Fermé à cette heure", C.bonus]); var p := pages_soc(); p.ici = true; PagesSoc.soc = k; p.une(v, L - 20)
	if not jv.V.commerces[k].a_moi: _pression(v, C.n)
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
		var q: Dictionary = V.garage[i]; var ho := _ligne(_boite(v)); Images.cadre(ho, Images.auto(q.m), 200, 112); var b := VBoxContainer.new(); b.add_theme_constant_override("separation", 6); _etire(b); ho.add_child(b); var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 8); h.add_theme_constant_override("v_separation", 6); b.add_child(h); var four: bool = q.get("four", false); var pr := int(q.get("prep", 0)); _etire(_txt(h, Auto.CAT[q.m][0] + (" · moteur %d/3" % pr if pr else ""), 26, Hud.T2)).custom_minimum_size.x = 560
		if four: _achat(h, "Sortir de la fourrière", jv.prix_fourriere(i), jv.recuperer.bind(i)); continue
		_b(h, "Sortir", func(): jv.sortir_auto(i); jv.fermer(), jv.mienne_i != i); _b(h, "Transformer", _transformer.bind(i)); if jv.mienne_i == i and is_instance_valid(jv.mienne): jv.mienne.noter(q)
		var rep := Tole.frais(q) * (0.0 if V.commerces.c_lavage.a_moi else 1.0); if Tole.abime(q): _achat(h, "Réparer", rep, func(): return _reparer(i, rep))
		if q.get("connue", false): var hp := _ligne(b); _etire(_txt(hp, "Plaques signalées à la police", 20, null, Hud.ROUGE.lightened(0.25))); _achat(hp, "Les changer", JeuVille.PLAQUES, jv.replaquer.bind(jv.mienne if jv.mienne_i == i else null, i))
		if pr < 3: var bh := _ligne(b); _etire(_txt(bh, "Préparer le moteur : 6 % plus rapide, meilleures reprises", 20, null, Color(Hud.IVOIRE, 0.75))); _b(bh, "%d pièces" % JeuVille.MOTEUR[pr], func(): jv.preparer(i); refaire(), V.pieces >= JeuVille.MOTEUR[pr], 21)
	for i in V.garage.size(): var q: Dictionary = V.garage[i]; var h := _ligne(v); _txt(h, "Repeindre la %s (150 €)" % Auto.CAT[q.m][0], 20, null, Color(Hud.IVOIRE, 0.7)).custom_minimum_size.x = 330; for c in Auto.TEINTES.slice(0, 11): var b := ColorRect.new(); b.color = Color(c); b.custom_minimum_size = Vector2(34, 28); h.add_child(b); b.gui_input.connect(_peindre.bind(i, c))
func _transformer(i: int) -> void:
	if jv.mienne_i != i: jv.sortir_auto(i)
	jv.fermer(); jv.antre.tuner(i)
func _reparer(i: int, x: float) -> bool:
	if not Empire.payer(x): return false
	jv.V.garage[i].etat = 1.0; jv.V.garage[i].erase("casse"); if jv.mienne_i == i: jv.mienne.reparer()
	return true
func _peindre(e: InputEvent, i: int, c: String) -> void:
	if not (e is InputEventMouseButton and e.pressed and Empire.payer(150, false, "sale")): return
	jv.V.garage[i].c = c; jv.V.garage[i].get_or_add("tun", {}).peint = true; jv.sons.jouer("zip"); if jv.mienne_i == i: jv.mienne.tuner(jv.V.garage[i].tun, c)
func _concession() -> void:
	var v := _page("Prestige Automobiles", "Ici, pas de niveau ni de réputation : tu paies, tu roules. Une voiture puissante sème la police bien plus vite."); var K := Auto.CAT.keys().filter(func(k): return Auto.CAT[k][5] < 9 and not k in ["taxi", "ambulance", "helico", "voiturette"] and not Engins.est(k)); K.sort_custom(func(a, b): return Auto.CAT[a][1] < Auto.CAT[b][1])
	var g := _grille(v, 2); var w := (L - 32.0) / 2
	for k in K:
		var C: Array = Auto.CAT[k]; var c := _fiche(g, Images.auto(k), w, C[0], "%d km/h   ·   0 à 100 en %s s" % [C[2], str(C[3]).replace(".", ",")]); _jauge(c, Auto.puissance(k)); _achat(c, "Acheter", prix_auto(k), func(): return _acheter_auto(k))
## une grille, et une fiche avec sa grande photo : rend la boîte où ajouter la suite
func _grille(p: Node, n: int) -> GridContainer: var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); p.add_child(g); return g
func _fiche(p: Node, t: Texture2D, w: float, titre: String, sous := "", a := false, r := 0.5) -> VBoxContainer:
	var q := PanelContainer.new(); q.add_theme_stylebox_override("panel", Menus.carte(Color(1, 1, 1, 0.045), Color(Hud.OR, 0.9) if a else Color(1, 1, 1, 0.07), 0, 0)); q.custom_minimum_size.x = w; p.add_child(q); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); q.add_child(v)
	if t: Images.cadre(v, t, w - 2, w * r)
	var m := MarginContainer.new(); for z in [["margin_left", 16], ["margin_right", 16], ["margin_top", 10], ["margin_bottom", 14]]: m.add_theme_constant_override(z[0], z[1])
	m.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(m); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 7); m.add_child(c); _txt(c, titre, 25, Hud.T2); if sous: _txt(c, sous, 19, null, Color(Hud.IVOIRE, 0.72), w - 34)
	return c
static func prix_auto(k: String) -> float: return roundf(Auto.CAT[k][1] * (0.92 if Societes.a("c_auto2") else 1.0) / 10.0) * 10.0
func _acheter_auto(k: String) -> bool:
	if not Empire.payer(prix_auto(k), true): return false
	jv.V.garage.append({"m": k, "c": Auto.TEINTES[randi() % Auto.TEINTES.size()], "etat": 1.0, "ou": Garages.ou_libre()}); jv.V.luxe += Auto.CAT[k][1]; mot = "« Excellent choix. Elle est garée devant. »"; jv.sortir_auto(jv.V.garage.size() - 1, "concession"); jv.garder(); return true
## la cabine : a = un rayon, « friperie », ou « maison » (sa propre garde-robe)
func _cabine() -> void:
	var x := str(arg) if arg else ""; var c := Cabine.new(jv.sons, {"maison": "Ta garde-robe", "friperie": "Deuxième Main"}.get(x, jv.piece.nom if jv.piece is Boutique else "La cabine d’essayage"), x == "maison", 0.5 if x == "friperie" else 1.0, x if Habits.RAYONS.has(x) else ""); racine.add_child(c); c.fini.connect(func(ok: bool):
		if ok: jv.V.look = ""; if "rue" in Campagne.C.tenues: Campagne.C.tenue = "rue"
		if ok: jv.j._mod = ""; jv.garder()
		jv.fermer())
func _tailleur() -> void:
	var v := _page(jv.piece.nom if jv.piece is Boutique else "Chez Lison", "« Change de tête, change de vie. » Essaie pièce par pièce, ou prends une tenue complète : elle se porte en ville et au prochain braquage."); _b(v, "Passer en cabine : essayer pièce par pièce", func(): ouvrir("cabine")); var C: Dictionary = Campagne.C
	var g := _grille(v, 3); var w := (L - 44.0) / 3
	for k in Tenues.TENUES: var T: Dictionary = Tenues.TENUES[k]; _tenue(_fiche(g, Images.de("tenues/" + k), w, T.n, T.d, C.tenue == k, 1.15), k, T.prix)
func _tenue(h: Node, k: String, x: float) -> void:
	if k in Campagne.C.tenues: _b(h, "Portée" if Campagne.C.tenue == k else "Mettre", func(): Campagne.habiller("tenue", k); jv.habit(); refaire(), Campagne.C.tenue != k)
	else: _achat(h, "Acheter", x, func(): return Campagne.habiller("tenue", k))
# ───── les dessous, les garages, le tuning (PagesGarage)
func _porte_planque() -> void:
	_face("Le QG", "", "Par où tu passes ?", [["La grande pièce", "Le plan, l’équipe, les coffres", func(): jv.fermer(); jv.entrer_planque(), jv.vie.etoiles == 0], ["Les dessous", "Tes hommes, le labo, ton bureau, les trophées", func(): jv.fermer(); jv.antre.descendre()]] + ([["Le garage", "%d voitures sur %d places" % [Garages.dedans("planque").size(), Garages.places("planque")], func(): jv.fermer(); jv.antre.entrer("planque")]] if Garages.a_moi("planque") else []))
func _escalier() -> void: pg.escalier()
func _domaine() -> void: pg.domaine()
func _homme() -> void: pg.homme()
func _coupe_labo() -> void: pg.coupe()
func _patron() -> void: pg.patron()
func _trophees() -> void: pg.trophees()
func _garage_vente() -> void: pg.vente()
func _voiture() -> void: pg.voiture()
func _registre() -> void: pg.registre()
func _tuning() -> void: pg.tuning()
# ───── l'immobilier
func _agence() -> void:
	var v := _page("Valmère Immobilier", "Du studio au penthouse. Comptant ou à crédit, sans question. Chaque logement se visite avant.", [["Retour au téléphone", func(): ouvrir("telephone")]])
	var g := _grille(v, 2); var w := (L - 32.0) / 2
	for k in Immo.BIENS:
		var C: Dictionary = Immo.BIENS[k]; var a: bool = Immo.B(k).a_moi; var p: Vector3 = jv.place_de(k)[0]; var b := _fiche(g, Images.logement(k), w, C.n, C.d, a, 0.52); var h := _ligne(b); _etire(_txt(h, "%s, %s" % [Ville.quartier(p.x, p.z), "juste ici" if p.distance_to(jv.ici()) < 25.0 else "à %d m" % int(p.distance_to(jv.ici()))], 18, null, Color(Hud.IVOIRE, 0.55))); _txt(h, "À toi" if a else Campagne.eur(C.prix), 27, Hud.T2, Hud.OR)
		h = _ligne(b); h.add_theme_constant_override("separation", 8); if a: _b(h, "Gérer", func(): ouvrir("bien", k), true, 20)
		_b(h, "Itinéraire", func(): jv.gps = p; jv.fermer(), jv.piece == null, 20); _b(h, "Taxi  %s" % Campagne.eur(jv.prix_taxi(p)), func(): jv.taxi(p, C.n), jv.vie.etoiles == 0 and jv.piece == null and Empire.peut(jv.prix_taxi(p)), 20)
var _sur := ""                 # vendre demande un second clic
func _bien() -> void:
	var k: String = arg; var C: Dictionary = Immo.BIENS[k]; var B := Immo.B(k); var v := _page(C.n, C.d)
	if not B.a_moi:
		var b := _boite(v); _couple(b, "Prix", Campagne.eur(C.prix), Hud.OR); _couple(b, "Loyer si tu le loues", "%s par jour" % Campagne.eur(C.loyer)); _couple(b, "En faire une cache", "%d doses, %d kg, %s" % [C.doses, C.kg, Campagne.eur(C.cash)])
		_couple(b, "Voisins", "Presque personne" if C.vois < 0.5 else ("Tranquilles" if C.vois <= 0.8 else ("Normaux" if C.vois <= 1.1 else "Très curieux"))); _couple(b, "Gardien", "Oui : il voit tout, mais il s’achète" if C.gardien else "Non")
		var F := jv.foyer; var s: String = F.essai if F.essai != "-" else ""; _txt(v, "Choisis ton intérieur : la pièce se transforme sous tes yeux", 25, Hud.T2, Hud.OR); _interieurs(v, k, s, true); var eq: bool = Foyer.equipe() > 1; var nom: String = Styles.S[s].n if s else "Dans son jus"
		b = _boite(v); _couple(b, "Le logement, intérieur « %s »" % nom, Campagne.eur(Immo.total(k, s)), Hud.OR); var hh := _ligne(b)
		if eq: _achat(hh, "Proposer à l’équipe, comptant", Immo.total(k, s), F.proposer.bind(k, "achat", s), Styles.vote(k).is_empty())
		else: _achat(hh, "Acheter comptant", Immo.total(k, s), Immo.acheter.bind(k, false, s))
		_txt(b, "Ou à crédit : %s tout de suite, puis %s chaque matin pendant %d jours. Au troisième oubli, l’huissier prend tout." % [Campagne.eur(Immo.apport(k, s)), Campagne.eur(Immo.mensualite(k, s)), Immo.JOURS], 21, null, Color(Hud.IVOIRE, 0.88), L - 70)
		if eq: _achat(_ligne(b), "Proposer à l’équipe, à crédit", Immo.apport(k, s), F.proposer.bind(k, "credit", s), Styles.vote(k).is_empty())
		else: _achat(_ligne(b), "Signer à crédit", Immo.apport(k, s), Immo.acheter.bind(k, true, s))
		return
	var b := _boite(v); _txt(b, "À quoi il sert", 25, Hud.T2, Hud.OR)
	for r in Immo.ROLES: var R: Array = Immo.ROLES[r]; var h := _ligne(b); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, R[0], 23, Hud.T2); _txt(c, R[1] if B.role == r or Immo.bloque_role(k, r) == "" else Immo.bloque_role(k, r), 19, null, Color(Hud.IVOIRE, 0.7), 520); _b(h, "En ce moment" if B.role == r else "Choisir", func(): Immo.changer(k, r); refaire(), B.role != r and Immo.bloque_role(k, r) == "", 21)
	if B.role == "logement": _b(b, "Tu te réveilles ici après un coup dur" if Immo.chez() == k else "Me réveiller ici après un coup dur", func(): jv.V.chez = k; jv.garder(); refaire(), Immo.chez() != k, 21)
	if B.role == "location": _couple(b, "Loyer", "%s par jour, %s touchés" % [Campagne.eur(Immo.loyer(k)), Campagne.eur(B.gagne)], Hud.OR)
	b = _boite(v); _txt(b, "Les voisins", 25, Hud.T2, Hud.OR); _txt(b, Immo.humeur(k), 21); _jauge(b, B.voisins / 100.0, Hud.ROUGE if B.voisins >= 50 else Hud.OR); var h := _ligne(b); var jour := int(jv.V.jour)
	_achat(h, "Apéro offert aujourd’hui" if int(B.apero_j) == jour else "Offrir l’apéro", Immo.prix_apero(k), Immo.apero.bind(k), int(B.apero_j) != jour)
	if C.gardien: _achat(h, "Gardien payé, %d j" % (int(B.garde_j) - jour) if Immo.garde_paye(k) else "Payer le gardien", Immo.prix_gardien(k), Immo.payer_gardien.bind(k), not Immo.garde_paye(k))
	b = _boite(v); _txt(b, "L’intérieur", 25, Hud.T2, Hud.OR); _couple(b, "En ce moment", Styles.nom(k)); h = _ligne(b); _b(h, "Changer d’intérieur", func(): jv.ouvrir("interieur", k), B.role != "location", 23)
	if B.porte: _txt(h, "Porte blindée posée", 21)
	else: _achat(h, "Porte blindée", Immo.prix_porte(k), Immo.blinder.bind(k))
	if B.dette > 0: b = _boite(v); _txt(b, "Le crédit", 25, Hud.T2, Hud.OR); _couple(b, "Reste à payer", "%s, %s chaque matin" % [Campagne.eur(B.dette), Campagne.eur(B.mens)], Hud.ROUGE.lightened(0.2) if B.retard else Hud.IVOIRE); if B.retard: _txt(b, "%d paiement(s) en retard sur %d" % [B.retard, Immo.RETARDS], 21, null, Hud.ROUGE.lightened(0.3))
	if B.dette > 0: _achat(_ligne(b), "Tout rembourser", B.dette, Immo.solder.bind(k))
	b = _boite(v); var non := Immo.bloque_vente(k); _couple(b, "Revendre", non if non else Campagne.eur(maxf(0, Immo.valeur(k))))
	if non == "": _b(b, "Oui, vendre pour de bon" if _sur == k else "Vendre", _revendre.bind(k), true, 21)
## les intérieurs tout faits, avec leur photo : un clic pour voir (la pièce change derrière le menu), un clic pour prendre
func _interieurs(v: Node, k: String, choisi: String, achat := false) -> void:
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); v.add_child(g); var w := (L - 40.0) / 3.0
	for s: String in ([""] if achat else []) + Styles.CHOIX[k]:
		var b := Button.new(); b.custom_minimum_size = Vector2(w, w * 0.5625 + 62); b.focus_mode = Control.FOCUS_NONE; g.add_child(b); var actif: bool = s == choisi
		for q in [["normal", 0.55], ["hover", 0.62], ["pressed", 1.0]]: b.add_theme_stylebox_override(q[0], Menus.carte(Color(0.10, 0.17, 0.25, q[1]), Hud.OR if actif else (Color(1, 1, 1, 0.5) if q[0] == "hover" else Color(1, 1, 1, 0.10)), 14, 0))
		var im := TextureRect.new(); var f := "res://assets/ui/int/%s_%s.webp" % [k, s if s else "brut"]; if ResourceLoader.exists(f): im.texture = load(f)
		im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(im); im.position = Vector2(6, 6); im.size = Vector2(w - 12, (w - 12) * 0.5625)
		var t := _txt(b, Styles.S[s].n if s else "Dans son jus", 22, Hud.T2, Hud.OR if actif else Hud.IVOIRE); t.position = Vector2(12, w * 0.5625 + 2); var p := Styles.prix(k, s); var t2 := _txt(b, "C’est chez toi" if not achat and s == Styles.de(k) else ("Compris" if p == 0 else "+ " + Campagne.eur(p) if achat else Campagne.eur(p)), 19, null, Color(Hud.IVOIRE, 0.75)); t2.position = Vector2(12, w * 0.5625 + 29)
		b.tooltip_text = Styles.S[s].d if s else "Tel que l’ancien locataire l’a laissé."; b.pressed.connect(func(): jv.sons.jouer("clic"); jv.foyer.essayer(k, s); refaire())
	if choisi and Styles.S.has(choisi): _txt(v, Styles.S[choisi].d, 21, Hud.T4, Color(Hud.IVOIRE, 0.9), L - 40)
func _interieur() -> void:
	var k: String = arg; var F := jv.foyer; var ici := Styles.de(k); var s: String = F.essai if F.essai != "-" else ici; var v := _page("Ton intérieur", "%s. Clique sur une photo pour voir, puis prends celui qui te plaît." % Immo.BIENS[k].n, [["Retour", func(): F.essai = "-"; jv.ouvrir("bien", k)]]); var eq: bool = Foyer.equipe() > 1; var x := Styles.vote(k)
	if x: _txt(v, "L’équipe vote : %s propose %s. %d oui sur %d." % [x.nom, Styles.intitule(x), x.v.values().count(1), int(x.n)], 23, Hud.T2, Hud.OR, L - 40)
	_interieurs(v, k, s)
	if s and s != ici: var h := _ligne(_boite(v)); _achat(h, ("Proposer à l’équipe « %s »" if eq else "Prendre « %s »") % Styles.S[s].n, Styles.prix(k, s), (func(): return F.proposer(k, "style", s)) if eq else (func(): var ok := Styles.refaire(k, s); F.essai = "-"; return ok), x.is_empty()); _b(h, "Garder le mien", func(): F.essayer(k, ici); F.essai = "-"; refaire(), true, 22); return
	if Logis.PLANS[k].W >= 9:
		var b := _boite(v); _txt(b, "Au milieu de la pièce", 25, Hud.T2, Hud.OR); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 10); b.add_child(g); var m0 := Styles.milieu(k)
		for m: String in Styles.MIL:
			var n: String = Styles.MIL[m][0]
			if m == m0: _b(g, n + ", en place", func(): pass, false, 20)
			else: _achat(g, n, Styles.prix_mil(m), (func(): return F.proposer(k, "mil", m)) if eq else Styles.placer.bind(k, m), x.is_empty())
	var b2 := _boite(v); _txt(b2, "Les retouches, %s chacune" % Campagne.eur(Styles.prix_ret(k)), 25, Hud.T2, Hud.OR)
	for q in Styles.RET:
		var h := _ligne(b2); _txt(h, Styles.RET[q][0], 21).custom_minimum_size.x = 130; var f := HFlowContainer.new(); _etire(f); f.add_theme_constant_override("h_separation", 6); f.add_theme_constant_override("v_separation", 6); h.add_child(f)
		for i in Styles.RET[q][1].size(): var bb := _b(f, Styles.RET[q][1][i][0], func(): _acheter(Styles.retoucher.bind(k, q, i)), Styles.retouche(k, q) != i and Empire.peut(Styles.prix_ret(k)), 18); if Styles.retouche(k, q) == i: bb.add_theme_color_override("font_disabled_color", Hud.OR)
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
## le miroir : refaire sa tête, sa peau, sa taille
func _miroir() -> void:
	var c := Createur.new(jv.sons); racine.add_child(c); c.fini.connect(func(ok: bool):
		if ok: jv.V.look = ""; jv.j._mod = ""; jv.garder()
		jv.fermer())
func _penderie() -> void:
	var v := _page("La penderie", "Les tenues que tu as déjà. Lison en vend d’autres."); var C: Dictionary = Campagne.C; _b(v, "Le miroir : changer de tête, de couleurs, de taille", func(): ouvrir("miroir")); _b(v, "Ta garde-robe : composer ta tenue pièce par pièce", func(): ouvrir("cabine", "maison"))
	for k in C.tenues: var T: Dictionary = Tenues.TENUES[k]; var h := _ligne(_boite(v, Color(Hud.OR, 0.12) if C.tenue == k else Color(1, 0.95, 0.85, 0.05))); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, T.n, 25, Hud.T2); _txt(c, T.d, 19, null, Color(Hud.IVOIRE, 0.7), 470); _tenue(h, k, T.prix)
# ───── restaurants, coiffeur, basket, docks, fourrière
func _manger() -> void:
	var S: Salle = jv.piece; var o = jv.sorties; var a_moi: bool = jv.V.commerces.has(S.k) and jv.V.commerces[S.k].a_moi; var v := _page(S.nom, "La maison t’invite, patron." if a_moi else "Manger soigne et donne du souffle : tu cours plus longtemps et tu récupères plus vite.")
	for i in Sorties.CARTES[S.type].size(): var P: Array = Sorties.CARTES[S.type][i]; var h := _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, P[0], 25, Hud.T2); _txt(c, "+ %d santé, en forme %d h" % [int(P[2]), int(P[3])], 20, null, Color(Hud.IVOIRE, 0.75)); _achat(h, "Sur place", 0.0 if a_moi else float(P[1]), o.commander.bind(i))
	var b := _boite(v); var h := _ligne(b); _etire(_txt(h, "À emporter : %d / %d dans ta poche. Touche H pour manger, n’importe où." % [int(jv.V.encas), Sorties.POCHE], 21, null, Hud.IVOIRE, 460)); _achat(h, "Un de plus", Sorties.EMPORTER, o.commander.bind(0, true), int(jv.V.encas) < Sorties.POCHE)
	if S.type == "cafe": b = _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Une tournée pour tout le monde", 25, Hud.T2, Hud.OR); _txt(b, "Les langues se délient : un arrêt du fourgon blindé, ou une belle maison à visiter.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Offrir la tournée" if int(jv.V.tournee) != int(jv.V.jour) else "Déjà fait aujourd’hui", Sorties.TOURNEE, o.tournee, int(jv.V.tournee) != int(jv.V.jour))
	if not a_moi: b = _boite(v, Color(Hud.ROUGE, 0.12)); _txt(b, "La caisse", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); _txt(b, "Quelques centaines d’euros, et la police dans la minute. Tu ne pourras plus revenir pendant trois jours.", 21, null, Hud.IVOIRE, L - 70); _b(b, "« Vide ta caisse. »", o.braquer_caisse)
## ce qu'on demande au comptoir d'un bar, d'une pharmacie, d'une supérette
func _poche() -> void:
	var o := jv.conso; var v := _page("Sur toi", "Ce que tu peux prendre maintenant. Chaque prise coûte de la santé et change quelque chose pendant un moment."); var b := _boite(v); _couple(b, "Ta santé", "%d sur 100" % int(jv.V.sante)); _jauge(b, jv.V.sante / 100.0, Hud.ROUGE if jv.V.sante < 40 else Color("6fd08a")); _couple(b, "Fatigue du corps", "tranquille" if Conso.charge < 1.0 else ("ça monte" if Conso.charge < 2.1 else "danger : malaise")); _jauge(b, Conso.charge / Conso.MALAISE, Hud.ROUGE if Conso.charge > 2.1 else Hud.OR)
	for k in Conso.E: if Conso.P.has(k): _couple(b, {"herbe": "Concentré", "cocaine": "Très rapide", "ecstasy": "Sur un nuage", "champi": "Tu vois des choses", "tabac": "Calme"}.get(k, k), "encore %d s" % int(Conso.E[k]))
	var L := o.poche(); if int(jv.V.encas) > 0: var h := _ligne(_boite(v)); _etire(_txt(h, "Casse-croûte × %d" % int(jv.V.encas), 25, Hud.T2)); _b(h, "Manger", func(): jv.fermer(); jv.sorties.encas())
	if L.is_empty(): _txt(_boite(v), "Tu n’as rien d’autre à prendre sur toi. Ce que tu gardes chez toi se prend chez toi.", 21, null, Color(Hud.IVOIRE, 0.75), 600)
	for q in L:
		var h := _ligne(_boite(v)); var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "%s, %s" % [q[2], q[3]], 24, Hud.T2, Color(Empire.DROGUES[q[1]].coul).lightened(0.35) if q[1] in Empire.DROGUES else Hud.IVOIRE); _txt(c, "Te rend 30 de santé." if q[1] == "soin" else Conso.P[q[1]][6] + "  Santé : - %d." % int(Conso.P[q[1]][3]), 19, null, Color(Hud.IVOIRE, 0.75), 470)
		_b(h, "Avaler" if q[1] == "soin" else Conso.P[q[1]][0], func(): if o.prendre(q): jv.fermer())
func _comptoir() -> void:
	if jv.piece is Boutique: _tailleur(); return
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
	if V.prison: var x := Empire.honoraires(); var v := _page("Maître Ferrand", "« Je connais bien le juge. Un mot de moi, et vous dormez chez vous ce soir. »", [["Sortir tout de suite   %s" % Campagne.eur(x), func(): jv.liberer(true), Empire.peut(x) or Campagne.C.argent + V.prison.argent >= x]]); var b := _boite(v); _couple(b, "Il te reste", "%d jours" % V.prison.reste); _couple(b, "Ton QG, tes voitures, tes coins", "rien n’a bougé", Hud.OR); _couple(b, "L’argent gagné ici", "%s, il sort avec toi" % Campagne.eur(V.prison.argent)); return
	var v := _page("Maître Ferrand", "« Moins vous me voyez, mieux vous vous portez. »"); var b := _boite(v); _couple(b, "Ton casier", "vierge" if V.casier == 0 else "%d affaires" % V.casier); _couple(b, "S’il t’arrivait malheur aujourd’hui", "%d jours, ou %s d’amende" % [Empire.peine(2), Campagne.eur(Empire.amende(2))]); if V.casier: _achat(b, "Effacer une affaire", 1500.0 * V.casier, _effacer)
func _effacer() -> bool:
	if not Empire.payer(1500.0 * jv.V.casier): return false
	jv.V.casier -= 1; return true
func _arrete() -> void:
	var n: int = arg; var x := Empire.amende(n); var v := _page("Arrêté", "Mains sur le capot. Ce que tu portes est saisi, avec un peu d’argent. Le reste est à l’abri au QG.", [["Payer l’amende   %s" % Campagne.eur(x), func(): jv.payer_amende(n), Campagne.C.argent >= x], ["Aller en prison   %d jours" % Empire.peine(n), func(): jv.aller_en_prison(n)]]); var b := _boite(v); _couple(b, "Dans ton sac", "%d doses" % int(Empire.total(jv.V.sac))); _couple(b, "Casier", "%d affaires" % jv.V.casier); _txt(b, "En prison, on travaille aussi : colis, pochons, clients. Et maître Ferrand peut t’en sortir à tout moment.", 21, Hud.T4, Hud.OR, L - 70)

# ───── en prison
func _colis() -> void:
	var T = jv.detenu.T; var v := _page("Le téléphone", "Un appel, et la marchandise se met en route. Si ton QG en a, tu ne paies que le passage."); if T.P.colis != null: _txt(v, "Un colis est en route : %s." % Taule.VOIES[T.P.colis.voie][0].to_lower(), 25, Hud.T4, Hud.OR); return
	for d in Taule.LOTS: var b := _boite(v); _txt(b, "%s : %d %s" % [Empire.DROGUES[d].n, Taule.LOTS[d][0], Empire.DROGUES[d].u], 26, Hud.T2, Hud.OR); for k in Taule.VOIES: var h := _ligne(b); var O: Array = Taule.VOIES[k]; var c := VBoxContainer.new(); _etire(c); h.add_child(c); _txt(c, "%s, %d h environ" % [O[0], int(O[1])], 23, Hud.T2); _txt(c, O[4], 19, null, Color(Hud.IVOIRE, 0.7)); _b(h, Campagne.eur(T.prix_colis(d, k)), _commander.bind(d, k), T.P.argent >= T.prix_colis(d, k) or Campagne.C.argent >= T.prix_colis(d, k), 22)
func _commander(d: String, k: String) -> void: var r = jv.detenu.T.commander(d, k); mot = r if r else "« C’est noté. Sois là. »"; jv.sons.jouer("ok" if r == "" else "non"); refaire()
func _gars() -> void:
	var T = jv.detenu.T; var n: String = arg; var q = T.gars(n); var e: Dictionary = T.P.gars[n]; var o = T.veut(n); var R := []
	if o.has("d"): for z in [["D’accord", 1.0], ["Plus cher", 1.3], ["Prix d’ami", 0.8]]: R.append([z[0], "%d de %s, %s pièce" % [o.n, Empire.DROGUES[o.d].n.to_lower(), Campagne.eur(o.prix * z[1])], _vendre_gars.bind(n, o, z[1])])
	R.append(["Le provoquer", "Aux poings, devant tout le monde", _bagarre.bind(n), jv.detenu.rixe.libre_menu(), true])
	_face(n, "%s, cellule %d, %s en poche" % [{"calme": "Tranquille", "nerveux": "Nerveux", "riche": "Il a les moyens", "caïd": "Un caïd", "balance": "On dit qu’il parle aux surveillants"}[q[4]], q[5] + 1, Campagne.eur(e.argent)], "« %s »" % o.mot, R, e.humeur)
func _vendre_gars(n: String, o: Dictionary, k: float) -> void: var r = jv.detenu.T.vendre(n, o, k); mot = "« %s »" % r.mot; jv.sons.jouer("billets" if r.ok else "non"); refaire()
func _caid() -> void:
	var r: Dictionary = arg; var T = jv.detenu.T; _face(r.qui, "te barre la route", "« Ici, on partage. %s, et on reste amis. »" % Campagne.eur(r.x), [["Payer", Campagne.eur(r.x), func(): T.payer_caid(r); jv.fermer()], ["Se battre", "Aux poings, devant tout le monde", _bagarre.bind(r.qui), true, true]])
func _bagarre(q: String) -> void: jv.fermer(); jv.detenu.rixe.provoquer(q)
# ───── l'usine à drogue et le coin de travail du studio
func _usine_vente() -> void:
	var v := _page("Un atelier à vendre", "Un ancien entrepôt, vingt et un mètres sur vingt-cinq. Assez grand pour tout faire au même endroit.")
	for d in Usine.ORDRE: var C: Dictionary = Usine.COTES[d]; var b := _boite(v); _txt(b, C.n, 27, Hud.T2, Color(Empire.DROGUES[d].coul)); _txt(b, {"herbe": "Huit bacs sous les lampes, prêts dès l’achat. Jusqu’à vingt.", "cocaine": "Une grande table, un séchoir, une presse. À installer : %s." % Campagne.eur(C.niv[0]), "ecstasy": "Une petite machine qui sort des cachets toute seule. À installer : %s." % Campagne.eur(C.niv[0])}[d], 21, null, Hud.IVOIRE, L - 70)
	var b := _boite(v, Color(Hud.OR, 0.12)); _txt(b, "Des employés y travaillent pour toi : jardinier, chimiste, mécano, gardien. Ils se paient chaque matin, et ils se souviennent de tout.", 21, null, Hud.IVOIRE, L - 70); _txt(b, "L’usine sert à la drogue. Le QG reste pour les braquages.", 21, null, Color(Hud.IVOIRE, 0.75), L - 70); var h := _ligne(b)
	_achat(h, "Acheter", Usine.PRIX, _acheter_usine)
func _usine() -> void:
	var X := Usine.U("usine"); var v := _page("L’usine", Ouvrage.quartier()); var b := _boite(v); _couple(b, "Réserve", "%d doses sur %d" % [int(Empire.total(X.stock)), Usine.reserve("usine")]); _jauge(b, Empire.total(X.stock) / Usine.reserve("usine")); _couple(b, "Ce qui se sent dans le quartier", "%d sur 100" % int(X.odeur), Hud.ROUGE.lightened(0.3) if X.odeur > 55 else Hud.IVOIRE); _jauge(b, X.odeur / 100.0, Hud.ROUGE)
	if X.affaire != null and Usine.gens().has(X.affaire.id): b = _boite(v, Color(Hud.ROUGE, 0.2)); _txt(b, "%s t’a trahi" % Usine.gens()[X.affaire.id].n, 26, Hud.T2, Hud.ROUGE.lightened(0.3)); _b(b, "Aller lui parler", func(): ouvrir("employe", X.affaire.id))
	b = _boite(v); _txt(b, "L’équipe : %d sur %d" % [Usine.gens().size(), Usine.places()], 27, Hud.T2, Hud.OR)
	for id in Usine.gens(): var q: Dictionary = Usine.gens()[id]; var h := _ligne(b); _etire(_txt(h, "%s, %s %s · %s" % [q.n, Usine.POSTES[q.poste].to_lower(), "★".repeat(q.tal), Usine.humeur(q).to_lower()], 21, null, Hud.IVOIRE, 540)); _b(h, "Voir", func(): ouvrir("employe", id), true, 21)
	_b(b, "Embaucher quelqu’un", func(): ouvrir("embauche"), Usine.gens().size() < Usine.places()); _b(v, "L’atelier : pots, graines, lots, commandes", func(): ouvrir("prod", "usine"))
	for d in Usine.ORDRE:
		var C: Dictionary = Usine.COTES[d]; var n: int = X[d]; b = _boite(v); _txt(b, C.n, 26, Hud.T2, Color(Empire.DROGUES[d].coul)); _txt(b, ("Pas encore installé" if n == 0 else ("%d bacs" if d == "herbe" else "%d doses par lot") % C.cap[n]) + ("" if n >= 3 else ", puis %d" % C.cap[n + 1]) + ". Ton métier : niveau %d sur 5" % Usine.metier(d), 21, null, Hud.IVOIRE, L - 70); if n < 3: _achat(b, "Installer" if n == 0 else "Agrandir", Usine.prix_niv(d), Usine.agrandir.bind(d))
	for q in [["reserve", "La réserve et les places", "Plus de stock, et plus d’employés"], ["filtre", "Des filtres dans les gaines", "Le quartier sent beaucoup moins l’usine"]]:
		b = _boite(v); _txt(b, q[1], 26, Hud.T2); _txt(b, q[2], 21, null, Color(Hud.IVOIRE, 0.75)); var px := Usine.prix_de(q[0])
		if px > 0: _achat(b, "Améliorer", px, Usine.ameliorer.bind(q[0]))
		else: _txt(b, "Au maximum", 21, Hud.T2, Hud.OR)
func _prod() -> void: pp.atelier()
func _semis() -> void: pp.semis()
func _graines() -> void: pp.graines()
func _gamme() -> void: pp.gamme()
func _tournee() -> void: pp.tournee()
func _palier() -> void: pp.palier()
func _direction() -> void: pp.direction()
func _stock_l() -> void:
	var w: String = arg; var v := _page("La réserve", "%s : %d doses, encore %d de place." % [Usine.NOMS_S[w], int(Empire.total(Usine.stk(w))), int(Usine.place(w))]); _stock_u(v, w); if Tournee.sources(): _b(v, "Partir en livraison", func(): ouvrir("tournee", w))
	_b(v, "L’atelier", func(): ouvrir("prod", w))
func _reserve_u() -> void:
	var v := _page("La réserve", "%d doses sur %d." % [int(Empire.total(Usine.U("usine").stock)), Usine.reserve("usine")]); _stock_u(v, "usine"); if Tournee.sources(): _b(v, "Partir en livraison", func(): ouvrir("tournee", "usine"))
	if Empire.abri(): var b := _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Un homme peut tout porter au QG, pour tes points de vente.", 21, null, Hud.IVOIRE, L - 70); _achat(b, "Tout envoyer au QG", Usine.PORTEUR, Usine.porter, Empire.place() >= 1 and Empire.total(Usine.U("usine").stock) >= 1)
func _stock_u(v: Node, w: String) -> void:
	var S: Dictionary = Usine.U(w).stock; var V = jv.V; if S.is_empty() and V.sac.is_empty(): _txt(v, "Rien pour l’instant.", 23, Hud.T4, Hud.OR)
	for d in Empire.DROGUES:
		if not S.has(d) and not V.sac.has(d): continue
		var D: Dictionary = Empire.DROGUES[d]; var b := _boite(v); _txt(b, D.n, 26, Hud.T2, Color(D.coul))
		if S.has(d): var h := _ligne(b); _etire(_txt(h, "Ici : %d %s, %s" % [int(S[d].g), D.u, Empire.qualite(S[d].pur)], 22)); for q in [50.0, 600.0]: _b(h, "Prendre %d" % int(q) if q < 100 else "Prendre tout", func(): Usine.charger(w, d, minf(q, 600.0 - Empire.total(V.sac)), V.sac); jv.sons.jouer("sac"); refaire(), Empire.total(V.sac) < 600, 21)
		if V.sac.has(d): var h := _ligne(b); _etire(_txt(h, "Dans ton sac : %d %s, %s" % [int(V.sac[d].g), D.u, Empire.qualite(V.sac[d].pur)], 22)); _b(h, "Poser", func(): Usine.poser(w, d, V.sac); jv.sons.jouer("sac"); refaire(), Usine.place(w) >= 1, 21)
func _embauche() -> void:
	var v := _page("Embaucher", "Trois personnes cherchent du travail aujourd’hui. Demain, ce seront d’autres."); if Usine.gens().size() >= Usine.places(): _txt(v, "Plus de place : agrandis la réserve.", 23, Hud.T4, Hud.OR)
	for q in Usine.candidats(): var b := _boite(v); _txt(b, "%s, %s %s" % [q.n, Usine.POSTES[q.poste].to_lower(), "★".repeat(q.tal)], 28, Hud.T2); _txt(b, "%s. %s par jour." % [Usine.TRAITS[q.trait][0], Campagne.eur(q.paye)], 21, null, Hud.IVOIRE, L - 70); _achat(b, "Embaucher, trois jours d’avance", q.paye * 3.0, Usine.embaucher.bind(q), Usine.gens().size() < Usine.places())
	_b(v, "Retour", func(): ouvrir("usine"))
func _employe() -> void:
	var id: String = arg; var q: Dictionary = Usine.gens().get(id, {}); if q.is_empty(): jv.fermer.call_deferred(); return
	var X := Usine.U("usine"); var A = X.affaire; var s := "%s %s · %s · %s par jour" % [Usine.POSTES[q.poste], "★".repeat(q.tal), Usine.TRAITS[q.trait][0].to_lower(), Campagne.eur(q.paye)]
	if A != null and A.id == id:
		_face(q.n, s, ("« Les %d doses… Oui, c’était moi. J’avais des problèmes. »" % int(A.x)) if A.k == "vol" else "« J’avais bu. Je n’aurais pas dû parler de toi. »", [["Je te pardonne", "Il s’en souviendra", _fin_affaire.bind(id, q.n, "pardon")], ["Tu vas rembourser", Campagne.eur(q.paye * 4.0), _fin_affaire.bind(id, q.n, "payer")], ["Lui faire peur", "Les autres regardent", _fin_affaire.bind(id, q.n, "peur"), true, true], ["Dégage d’ici", "Il risque de parler", _fin_affaire.bind(id, q.n, "virer"), true, true]], q.moral / 100.0, Hud.ROUGE.lightened(0.2)); return
	var dit: String = q.mem if q.mem else {"droit": "« Tout est en ordre. Tu peux compter dessus. »", "bavard": "« Tu connais la dernière ? Bon, on m’a dit de rien dire, mais… »", "joueur": "« Dis, tu ne pourrais pas m’avancer un peu ? Pour ce soir. »", "famille": "« La petite rentre à l’école. Ça coûte, tout ça. »", "ancien": "« Ici au moins, la porte s’ouvre de l’intérieur. »", "ambitieux": "« Un jour, j’aurai la mienne, d’usine. »", "discret": "« … »"}[q.trait]
	_face(q.n, s, dit, [["Comment ça va ?", Usine.humeur(q), func(): mot = "« %s »" % ["Bien. Tant que la paie tombe le matin.", "Ça va. On fait aller.", "Franchement ? J’ai connu mieux.", "Ne me demande pas ça."][0 if q.moral > 70 else (1 if q.moral > 45 else (2 if q.moral > 22 else 3))]; refaire()], ["Tiens, une prime", Campagne.eur(q.paye * 2.0), _prime.bind(id), Empire.peut(q.paye * 2.0)], ["Tu es viré", "Sans indemnité", func(): Usine.virer(id); jv.fermer(); jv.dire("%s a pris ses affaires" % q.n, "bad"), true, true]], q.moral / 100.0)
func _prime(id_: String) -> void:
	if Usine.prime(id_): jv.sons.jouer("billets"); mot = "« Merci. Vraiment. »"
	refaire()
func _acheter_usine() -> bool:
	if not Usine.acheter(): return false
	jv.sons.jouer("sting"); jv.hud.carte("L’usine est à toi", "", "Entre, et plante de quoi commencer"); jv.fermer.call_deferred(); return true
func _fin_affaire(id_: String, n: String, c: String) -> void:
	var m := Usine.trancher(c); mot = "« %s »" % m
	if Usine.gens().has(id_): refaire(); return
	jv.fermer(); jv.dire("%s est parti. « %s »" % [n, m], "bad")
func _labo() -> void:
	var k: String = arg; var X := Usine.U("labo")
	if not X.a_moi or X.ou != k:
		var v := _page("Le coin de travail", "Deux pots, une table, une balance. C’est petit, mais c’est à toi.")
		var b := _boite(v, Color(Hud.OR, 0.1)); _txt(b, "Avec ça, tu fabriques toi-même, chez toi. Peu de place : %d doses au plus, et les voisins finissent par le sentir." % Usine.RES_LABO, 22, null, Hud.IVOIRE, L - 70); if X.a_moi: _txt(b, "Ton installation est dans un autre logement. La déplacer perd ce qui pousse.", 21, Hud.T4, Hud.OR, L - 70)
		_achat(b, "Installer ici", Usine.LABO, Usine.installer.bind(k)); return
	arg = "labo"; id = "prod"; pp.atelier()
## quelqu'un t'attendait : ce que tu réponds change la suite
## une rencontre, la nuit : parler, se mettre d'accord ou pas (Trottoir)
func _trottoir() -> void:
	var T := jv.rues; var k: String = arg.k; var g: Array = Trottoir.GENS[k]; var a := T.avis(k); var non := T.refus(k); var sous := "%d ans  ·  %s" % [g[1], "Ne veut plus te voir" if a.x <= -20 else ("Te connaît bien" if a.x >= 40 else ("Se souvient de toi" if a.fois else "Première rencontre"))]
	var L := []
	if arg.get("prix", false):
		for q in [["moment", "Passer un moment", "On prend une chambre à côté"], ["nuit", "Rester jusqu’au matin", "À l’hôtel. Tu repars reposé"]]: var x := T.prix(q[0], k); L.append([q[1], "%s : %s" % [q[2], Campagne.eur(x)], T.partir.bind(k, q[0]), Empire.peut(x)])
		L.append(["« C’est trop cher »", "", func(): _dit_rue(T.marchander(k), false)]); L.append(["« Une autre fois »", "", func(): jv.fermer()])
	else:
		L.append(["« Tu proposes quoi ? »", "", func(): _dit_rue(non, non == "")]); L.append(["« Tu as vu quelque chose ce soir ? »", "Un billet contre un tuyau : %s" % Campagne.eur(T.prix("parler", k)), func(): _dit_rue(T.causer(k), false)])
		L.append(["« Bonne nuit »", "", func(): jv.fermer()]); L.append(["Manquer de respect", "Tout le quartier le saura", func(): T.insulter(k), true, true])
	_face(g[0], sous, "« Un moment, ou la nuit. Tu paies avant, et tu restes correct. »" if arg.get("prix", false) else g[5], L, -1.0, Hud.OR)
func _dit_rue(x: String, p: bool) -> void: jv.ouvrir("trottoir", {"k": arg.k, "prix": p}); if x: mot = x; ouvrir("trottoir", arg)
func _rencontre() -> void:
	var id_: String = Histoire.attend().get("id", ""); if id_ == "": jv.fermer.call_deferred(); return
	var S: Array = Histoire.SCENES[id_]; var G: Array = Histoire.GENS[S[0]]; var so := Histoire.souvenir(S[0]); var L := []
	for q in S[2]: var x: float = {"ch3a": 60000.0, "borgneb": 2000.0, "fenneca": 500.0, "fennec3a": 800.0, "vasseur2a": Histoire.cadeau()}.get(id_ + q[2], 0.0); L.append([q[0], q[1] if x == 0.0 or Campagne.eur(x) in q[1] else "%s : %s" % [q[1], Campagne.eur(x)], _reponse.bind(q[2], G[0]), Empire.peut(x)])
	_face(G[0], G[1] + ("  ·  « %s »" % so.souv[0][1] if so.souv else ""), S[1], L, -1.0, Hud.OR)
func _reponse(c: String, n: String) -> void:
	var r := Histoire.repondre(c); if r == "": jv.sons.jouer("non"); return
	jv.sons.jouer("ok"); jv.fermer(); jv.dire("%s : « %s »" % [n, r], "or")
	if Histoire.H().fini and c == "a" and Histoire.H().choix.has("4"): jv.hud.carte("Fin", "Le dernier acte", "Merci d’avoir joué. La ville reste ouverte")
## une mission ratée : on reprend là où c'était, ou plus tard
func _ratee() -> void:
	var m := Missions.de(arg.id); _face(m.n, "Mission ratée", arg.why + ".", [["Reprendre", "Depuis la dernière étape", func(): jv.fermer(); jv.aventure.recommencer(arg.id, arg.i)], ["Plus tard", "Téléphone, page Histoire", func(): jv.fermer()]], -1.0, Hud.ROUGE)
## les gestes, et ce qu'on passe à un ami
func _gestes() -> void: racine.add_child(Roue.new(jv))
func _donner() -> void:
	var i := int(arg); var L := []; for q in jv.complice.donnables().slice(0, 6): for n in ([q[4]] if q[0] == "objet" else [q[4], q[4] * 5]): if q[3] >= n: L.append([q[2], Campagne.eur(n) if q[0] == "argent" else "%d sur %d" % [int(n), int(q[3])], _passer_a.bind(i, q, n)])
	_face("Donner à %s" % jv.coop.nom(i), "", "Qu’est-ce que tu lui passes ?" if L else "Tu n’as rien à donner.", L.slice(0, 8))
func _passer_a(i: int, q: Array, n: float) -> void: jv.fermer(); if jv.complice.donner(i, q, n): jv.complice.faire("donne", true); jv.dire("%s a reçu : %s" % [jv.coop.nom(i), q[2]], "or")
## le nom, l'emblème et la couleur du gang
func _blason() -> void:
	var B := Blason.B(); var v := _page("Les couleurs du gang", "Sur la carte, sur les drapeaux des quartiers pris, et sur vous."); var h := _ligne(v); h.add_theme_constant_override("separation", 26); h.add_child(Blason.Ecusson.new(B.logo, Blason.coul(), 150.0)); var d := VBoxContainer.new(); d.add_theme_constant_override("separation", 10); _etire(d); h.add_child(d)
	_txt(d, "Votre nom", 21, null, Color(Hud.IVOIRE, 0.7)); var e := LineEdit.new(); e.text = B.nom; e.placeholder_text = "Le gang"; e.max_length = 22; e.add_theme_font_override("font", Hud.T1); e.add_theme_font_size_override("font_size", 36); e.custom_minimum_size = Vector2(520, 60); d.add_child(e); e.text_changed.connect(func(t): Blason.changer(t, B.logo, B.coul)); e.text_submitted.connect(func(_t_): e.release_focus())
	_txt(v, "L’emblème", 21, null, Color(Hud.IVOIRE, 0.7)); var g := HFlowContainer.new(); g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); v.add_child(g)
	for l in Blason.LOGOS: var b := Button.new(); b.custom_minimum_size = Vector2(76, 76); b.icon = HudVille.icone(l); b.expand_icon = true; b.add_theme_stylebox_override("normal", Menus.carte(Color(Blason.coul(), 0.9) if B.logo == l else Color(1, 1, 1, 0.05))); g.add_child(b); b.pressed.connect(func(): jv.sons.jouer("clic"); Blason.changer(B.nom, l, B.coul); refaire())
	_txt(v, "La couleur", 21, null, Color(Hud.IVOIRE, 0.7)); g = HFlowContainer.new(); g.add_theme_constant_override("h_separation", 10); v.add_child(g)
	for c in Blason.COULS:
		var b := Button.new(); b.custom_minimum_size = Vector2(64, 50); var s := Mobile.st(Blason.coul(c), 10); s.set_border_width_all(4 if B.coul == c else 1); s.border_color = Hud.OR if B.coul == c else Color(1, 1, 1, 0.25)
		for z in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(z, s)
		g.add_child(b); b.pressed.connect(_couleur_gang.bind(c))
	_b(v, "Ne plus porter la couleur" if Blason.porte() else "Porter la couleur du gang", func(): if Blason.porter(): jv.habit(); jv.dire("C’est mis" if Blason.porte() else "Rangé", "or"); refaire(), Allure.modele() != "")
func _couleur_gang(c: String) -> void:
	jv.sons.jouer("clic"); var p := Blason.porte(); if p: Blason.porter()
	Blason.changer(Blason.B().nom, Blason.B().logo, c); if p: Blason.porter(); jv.habit()
	refaire()
