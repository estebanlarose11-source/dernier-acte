class_name GrandeCarte extends Control
## La grande carte (touche M) : on la fait glisser, on zoome à la molette, on choisit un endroit ou n'importe quel point, et le GPS y mène, étape par étape.
## ce qu'on allume si on veut ; les objectifs, eux, sont toujours là
const FILTRES := [["chez", "À moi", "maison", "f5a23a"], ["vendre", "À vendre", "cle", "f0d080"], ["coups", "À braquer", "crochet", "e6c98a"], ["boutiques", "Boutiques", "boutique", "5a96f0"], ["trafic", "Drogue", "feuille", "7fd06a"], ["sorties", "Sorties", "verre", "d08af0"], ["police", "Police", "gyro", "ff6a5a"], ["zones", "Qui tient quoi", "drapeau", "9a6af0"]]
const ZMIN := 0.30
const ZMAX := 7.0
static var der_z := 1.35
var jv: JeuVille
var m: MenuVille
var c := Vector2.ZERO             # le centre, en mètres
var z := 1.35                     # points d'écran par mètre
var _vz := 1.35                   # le zoom vers lequel on glisse
var _anc := Vector2.ZERO
var teintes := Node2D.new()      # qui tient quel quartier, par-dessus le dessin
var boutons := {}
var O: Array = []                 # les objectifs
var _grp: Array = []; var _grz := -1.0      # les endroits trop serrés, réunis
var fond := Node2D.new()   # pas un Control : Godot ne dessine plus un Control dont le cadre sort de l’écran
var dessus := Control.new()
var fiche := VBoxContainer.new()
var cadre: PanelContainer
var liste := VBoxContainer.new()
var trajet: VBoxContainer
var R: Array = []
var sel = null                    # [position, nom, clé, couleur, icône]
var sous = null
var _prise := false
var _bouge := 0.0
var t := 0.0

func _init(v: JeuVille, menu: MenuVille) -> void:
	jv = v; m = menu; clip_contents = true; mouse_filter = MOUSE_FILTER_STOP; focus_mode = FOCUS_ALL; PlanRues.batir(v.ville); z = der_z; _vz = z; var p := v.ici(); c = Vector2(p.x, p.z)
	add_child(fond); fond.add_child(teintes); teintes.draw.connect(_zones); add_child(dessus); dessus.mouse_filter = MOUSE_FILTER_IGNORE
	fond.draw.connect(func(): PlanRues.dessiner(fond)); dessus.draw.connect(_dessiner)
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); dessus.set_anchors_and_offsets_preset(PRESET_FULL_RECT); R = jv.hud.mini.reperes(true); O = jv.hud.mini.objectifs(); _cadres(); grab_focus()
func _enter_tree() -> void: get_viewport().msaa_2d = Viewport.MSAA_4X
func _exit_tree() -> void: get_viewport().msaa_2d = Viewport.MSAA_DISABLED; der_z = _vz

# ───── les panneaux
func _colonne(gauche: bool, haut: float, w: float) -> VBoxContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Menus.carte(Color(0.02, 0.024, 0.031, 0.92), Color(1, 1, 1, 0.10), 20, 16)); add_child(p); p.custom_minimum_size.x = w; p.offset_top = haut
	if gauche: p.offset_left = 30
	else: p.anchor_left = 1; p.anchor_right = 1; p.offset_left = -30 - w; p.offset_right = -30
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); p.add_child(v); return v
func _cadres() -> void:
	var g := _colonne(true, 28, 372); m._txt(g, "Valmère", 46, Hud.T1); m._txt(g, "%s, %s" % [Empire.jour_nom().capitalize(), jv.heure_txt()], 20, null, Color(Hud.IVOIRE, 0.7))
	var e := LineEdit.new(); e.placeholder_text = "Chercher un endroit"; e.add_theme_font_size_override("font_size", 21); e.add_theme_font_override("font", Hud.T3); e.custom_minimum_size.y = 44; for q in [["normal", 0.35], ["focus", 1.0]]: e.add_theme_stylebox_override(q[0], Menus.carte(Color(0.10, 0.17, 0.25, 0.9), Color(Color(1, 1, 1, 0.10) if q[1] < 1 else Hud.OR, q[1]), 14, 6))
	g.add_child(e); g.add_child(liste); e.text_changed.connect(chercher)
	m._txt(g, "Tes objectifs", 27, Hud.T2, Hud.OR)
	if O.is_empty(): m._txt(g, "Rien de pressé : cherche un endroit, ou allume ce que tu veux voir.", 19, null, Color(Hud.IVOIRE, 0.75), 332)
	for q in O.slice(0, 5): _but(g, q)
	var hh := m._ligne(g); m._etire(m._txt(hh, "Voir aussi", 23, Hud.T2, Hud.IVOIRE)); m._b(hh, "Tout", func(): tout(true), true, 17); m._b(hh, "Rien", func(): tout(false), true, 17)
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 8); g.add_child(gr); for f in FILTRES: _filtre(gr, f)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); g.add_child(h); m._b(h, "Me voir", centrer, true, 20); m._b(h, "Toute la ville", func(): c = Vector2(0, 62); _vz = minf((size.x - 420) / 2300.0, size.y / 1360.0); _anc = size / 2, true, 20)
	cadre = PanelContainer.new(); cadre.add_theme_stylebox_override("panel", Menus.carte(Color(0.03, 0.06, 0.10, 0.94), Hud.OR, 22, 18)); add_child(cadre); cadre.custom_minimum_size.x = 400; cadre.anchor_left = 1; cadre.anchor_right = 1; cadre.offset_left = -430; cadre.offset_right = -30; cadre.offset_top = 28; cadre.add_child(fiche); fiche.add_theme_constant_override("separation", 9); cadre.visible = false
	trajet = _colonne(false, 0, 400); var p: Control = trajet.get_parent(); p.anchor_top = 1; p.anchor_bottom = 1; p.offset_bottom = -76; p.offset_top = -76; p.grow_vertical = GROW_DIRECTION_BEGIN; _trajet()
	var b := ColorRect.new(); b.color = Color(0.02, 0.04, 0.07, 0.9); b.mouse_filter = MOUSE_FILTER_STOP; add_child(b); b.anchor_top = 1; b.anchor_bottom = 1; b.anchor_right = 1; b.offset_top = -52
	var l := m._txt(b, "Glisser : bouger     Molette : zoomer     Clic : choisir     Clic droit : poser le GPS tout de suite     Entrée : y aller     Suppr : effacer le trajet     M : fermer", 20, Hud.T3, Color(Hud.IVOIRE, 0.85)); l.position = Vector2(34, 13)
## une ligne d'objectif : son nom, à combien, et un clic y emmène la carte
func _but(g: Node, q: Array) -> void:
	var b := Button.new(); b.focus_mode = FOCUS_NONE; b.custom_minimum_size = Vector2(332, 58); b.mouse_default_cursor_shape = CURSOR_POINTING_HAND; for x in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(x, Menus.carte(Color(q[2], 0.12 if x == "normal" else 0.24), Color(q[2], 0.55), 12, 4))
	b.pressed.connect(func(): choisir(q); aller_voir(q[0]); jv.sons.jouer("clic")); g.add_child(b); var im: String = CarteVille.signe(q)[0]; var p := jv.ici(); var e := Guide.dist(Vector2(q[0].x - p.x, q[0].z - p.z).length())
	b.draw.connect(func(): CarteVille.pastille(b, Vector2(28, 29), 15, im, q[2], 0.25); var w := Hud.T2.get_string_size(e, 0, -1, 17).x; b.draw_string(Hud.T2, Vector2(52, 25), q[3], 0, b.size.x - 62, 20, Hud.IVOIRE); b.draw_string(Hud.T3, Vector2(52, 47), q[5], 0, b.size.x - 74 - w, 16, Color(Hud.IVOIRE, 0.7)); b.draw_string(Hud.T2, Vector2(b.size.x - w - 10, 47), e, 0, -1, 17, Color(q[2]).lightened(0.4)))
func tout(oui: bool) -> void:
	for f in FILTRES: CarteVille.montrer(f[0], oui); boutons[f[0]].set_pressed_no_signal(oui)
	_grz = -1.0; teintes.queue_redraw(); jv.sons.jouer("clic")
func _filtre(g: Node, f: Array) -> void:
	var n := R.filter(func(q): return CarteVille.famille(q) == f[0]).size(); var b := Button.new(); boutons[f[0]] = b; b.toggle_mode = true; b.button_pressed = CarteVille.voir(f[0]); b.focus_mode = FOCUS_NONE; b.text = f[1] + (" %d" % n if n else ""); b.custom_minimum_size.x = 162; b.clip_text = true; b.icon = HudVille.icone(f[2]); b.expand_icon = true; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size", 17); b.add_theme_font_override("font", Hud.T2); b.add_theme_constant_override("icon_max_width", 22); b.add_theme_constant_override("h_separation", 7); var k := Color(f[3])
	for s in ["normal", "hover"]: b.add_theme_stylebox_override(s, Menus.carte(Color(1, 1, 1, 0.03 if s == "normal" else 0.08), Color(1, 1, 1, 0.08), 9, 4))
	for s in ["pressed", "hover_pressed"]: b.add_theme_stylebox_override(s, Menus.carte(Color(k, 0.20 if s == "pressed" else 0.30), Color(k, 0.65), 9, 4))
	for s in ["icon_pressed_color", "icon_hover_pressed_color"]: b.add_theme_color_override(s, k.lightened(0.25))
	for s in ["icon_normal_color", "icon_hover_color", "font_color"]: b.add_theme_color_override(s, Color(Hud.IVOIRE, 0.72))
	for s in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(s, Hud.IVOIRE)
	b.toggled.connect(func(o): CarteVille.montrer(f[0], o); _grz = -1.0; teintes.queue_redraw(); jv.sons.jouer("clic")); g.add_child(b)
func chercher(x: String) -> void:
	for n in liste.get_children(): liste.remove_child(n); n.queue_free()
	x = x.strip_edges().to_lower(); if x.length() < 2: return
	var L := R.filter(func(q): return x in (q[3] as String).to_lower() or x in PlanRues.rue(q[0]).to_lower()); var i := jv.ici(); L.sort_custom(func(a, b): var u: bool = x in (a[3] as String).to_lower(); var w: bool = x in (b[3] as String).to_lower(); return u if u != w else a[0].distance_to(i) < b[0].distance_to(i))
	if L.is_empty(): m._txt(liste, "Rien à ce nom", 20, null, Color(Hud.IVOIRE, 0.7))
	for q in L.slice(0, 6): var b := m._b(liste, q[3], func(): choisir(q); aller_voir(q[0]), true, 19); b.clip_text = true; b.custom_minimum_size.x = 330
func centrer() -> void: var p := jv.ici(); c = Vector2(p.x, p.z); _vz = maxf(_vz, 1.6); _anc = size / 2
func aller_voir(p: Vector3) -> void: c = Vector2(p.x, p.z); _vz = maxf(_vz, 2.2); _anc = size / 2
func _trajet() -> void:
	for n in trajet.get_children(): trajet.remove_child(n); n.queue_free()
	var E := jv.guide.etapes(); (trajet.get_parent() as Control).visible = not E.is_empty(); if E.is_empty(): return
	m._txt(trajet, "Ton trajet", 27, Hud.T2, Hud.OR); var tot := jv.guide.reste + PlanRues.longueur(jv.guide.apres())
	for i in E.size(): var h := m._ligne(trajet); m._txt(h, str(i + 1), 21, Hud.T2, Hud.OR); var l := m._txt(h, E[i][1], 21); m._etire(l); l.clip_text = true; m._b(h, "Ôter", func(): jv.guide.oter(i); _trajet(), true, 18)
	m._txt(trajet, "%s en tout" % Guide.dist(tot), 20, null, Color(Hud.IVOIRE, 0.8)); m._b(trajet, "Effacer le trajet", func(): jv.guide.effacer(); _trajet(), true, 20)

# ───── ce qu'on a choisi
func choisir(q: Array) -> void:
	if q[4] == "groupe": _vz = clampf(maxf(_vz * 2.0, 1.3), ZMIN, ZMAX); _anc = ecran(Vector2(q[0].x, q[0].z)); return      # plusieurs endroits serrés : on se rapproche
	var s := CarteVille.signe(q) if q[1] != "moi" else ["epingle", ""]; sel = [q[0], q[3], q[4], q[2], s[0]]; _fiche()
func _point(p: Vector2) -> void: var w := monde(p); var v := Vector3(w.x, 0, w.y); sel = [v, "Point sur la carte", "", Hud.OR, "drapeau"]; _fiche()
func _fiche() -> void:
	for n in fiche.get_children(): fiche.remove_child(n); n.queue_free()
	cadre.visible = sel != null; cadre.reset_size(); if sel == null: return
	var p: Vector3 = sel[0]; var k: String = sel[2]; var V: Dictionary = jv.V; m._txt(fiche, sel[1], 30, Hud.T2, Color(sel[3]).lightened(0.45), 356); var L := PlanRues.trajet(jv.ici(), p); var r := PlanRues.rue(p); m._txt(fiche, "%s%s" % [r + ", " if r else "", Ville.quartier(p.x, p.z).to_lower() if r else "La campagne"], 21, null, Color(Hud.IVOIRE, 0.8), 356); m._txt(fiche, "À %s par la route" % Guide.dist(PlanRues.longueur(L)), 21, Hud.T2, Hud.IVOIRE)
	for x in infos(k): m._txt(fiche, x, 20, null, Color(Hud.IVOIRE, 0.9), 356)
	var n: String = sel[1] if k else (r if r else "Ton point"); m._b(fiche, "Y aller", func(): aller(p, n)); if jv.gps != null: m._b(fiche, "Ajouter au trajet", func(): jv.guide.ajouter(p, n); jv.sons.jouer("ok"); _trajet())
	if jv.piece == null and jv.auto == null and p.distance_to(jv.ici()) > 60.0: m._b(fiche, "Taxi   %s" % Campagne.eur(jv.prix_taxi(p)), func(): jv.taxi(p, n), jv.vie.etoiles == 0)
	if jv.coop.actif(): m._b(fiche, "Montrer aux amis", func(): jv.coop.dit("repere", [p, n]); jv.dire("Le point est sur leur carte", "or"))
	if k.begins_with("moi_"): m._b(fiche, "Retirer ce point", func(): V.points_moi.remove_at(int(k.trim_prefix("moi_"))); sel = null; _fiche())
	elif k == "": m._b(fiche, "Garder ce point", garder, V.points_moi.size() < 20)
func garder() -> void: var p: Vector3 = sel[0]; var L: Array = jv.V.points_moi; var r := PlanRues.rue(p); L.append([p.x, p.z, "Mon point %d%s" % [L.size() + 1, ", " + r if r else ""]]); jv.sons.jouer("ok"); jv.garder(); sel = [p, L[-1][2], "moi_%d" % (L.size() - 1), Color("ff8ac0"), "epingle"]; _fiche()
func aller(p: Vector3, n: String) -> void: jv.guide.aller(p, n); jv.sons.jouer("ok"); sel = null; _fiche(); _trajet()
## deux ou trois lignes utiles sur un endroit
func infos(k: String) -> Array:
	var L := []; var V: Dictionary = jv.V
	if Campagne.LIEUX.has(k): var f := int(Campagne.C.faits.get(k, 0)); L.append("À voler : " + str(Campagne.LIEUX[k].but)); L.append("Jamais braqué" if f == 0 else "Déjà braqué %d fois" % f)
	elif k == "rubis": L.append("À toi : %s dans le coffre" % Campagne.eur(Nuits.N(k).caisse) if Nuits.a_moi(k) else "Club à vendre : " + Campagne.eur(Nuits.prix("rubis")))
	elif k == "usine": L.append("À toi : herbe, cocaïne, ecstasy" if Usine.a_moi() else "À vendre : " + Campagne.eur(Usine.PRIX))
	elif k in ["p_hangar", "p_siege"]: var w := k.trim_prefix("p_"); L.append("À toi : %d doses en réserve" % int(Empire.total(Usine.stk(w))) if Usine.a_moi(w) else "Palier %d du QG : %s" % [3 if w == "hangar" else 4, Campagne.eur(Palier.N[3 if w == "hangar" else 4].prix)])
	elif Garages.G.has(k): L.append("À toi : %d voitures sur %d places" % [Garages.dedans(k).size(), Garages.places(k)] if Garages.a_moi(k) else "Garage à vendre : %s, %d places" % [Campagne.eur(Garages.G[k].prix), Garages.G[k].places])
	elif Immo.BIENS.has(k): L.append("À toi : " + Immo.ROLES[Immo.B(k).role][0].to_lower() if Immo.B(k).a_moi else "À vendre : " + Campagne.eur(Immo.BIENS[k].prix))
	elif k == "planque" and not Empire.abri(): L.append("À vendre : " + Campagne.eur(Empire.PLANQUE))
	elif Empire.COMMERCES.has(k): L.append("Ton commerce : %s à récupérer" % Campagne.eur(V.commerces[k].propre if V.commerces[k].has("propre") else V.commerces[k].blanchi) if V.commerces[k].a_moi else "Commerce à acheter")
	elif k.begins_with("p_"):
		var p: Dictionary = V.points[k.trim_prefix("p_")]; var g := Bandes.de(k.trim_prefix("p_"))
		if p.equipe: L.append("À toi. Stock : %d doses, caisse : %s" % [int(Empire.total(p.stock)), Campagne.eur(p.caisse)])
		elif Bandes.tient(k.trim_prefix("p_")): L.append("Tenu par %s" % Bandes.GANGS[g].n)
		else: L.append("Personne ne le tient")
	elif k.begins_with("z_"): var D: Dictionary = Empire.ZONES[k.trim_prefix("z_")]; L.append("%s à voler" % Empire.DROGUES[D.d].n); L.append(D.mot)
	elif k.begins_with("n_") or k.begins_with("peche_"): L.append_array(Nature.infos(k, V))
	elif k.begins_with("t_"): L.append_array(Montee.infos(k.trim_prefix("t_")))
	elif k in ["neon", "velvet"]: L.append("Ouvert en ce moment" if Empire.club_ouvert() else "Fermé : ouvre le soir")
	return L

# ───── bouger, zoomer, cliquer
func ecran(p: Vector2) -> Vector2: return size / 2 + (p - c) * z
func monde(p: Vector2) -> Vector2: return c + (p - size / 2) / z
func zoomer(f: float, ou: Vector2) -> void: _vz = clampf(_vz * f, ZMIN, ZMAX); _anc = ou
func _process(dt: float) -> void:
	t += dt; var L: bool = get_viewport().gui_get_focus_owner() is LineEdit
	if not L and not jv.robot:
		var k := func(a: int, b: int) -> float: return 1.0 if Touches.tient(a) or Touches.tient(b) else 0.0
		var d := Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_S, KEY_DOWN) - k.call(KEY_W, KEY_UP)) + jv._manche(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) * Vector2(1, -1); c += d * dt * 900.0 / z
		var r := k.call(KEY_KP_ADD, KEY_PAGEUP) - k.call(KEY_KP_SUBTRACT, KEY_PAGEDOWN) + jv._manche(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y).y as float; if r: _vz = clampf(_vz * exp(r * dt * 1.6), ZMIN, ZMAX); _anc = size / 2
	if absf(_vz - z) > 0.0005: var a := monde(_anc); z = lerpf(z, _vz, 1.0 - exp(-dt * 14.0)); c += a - monde(_anc)
	c = c.clamp(Vector2(-3400, -3050), Vector2(5450, 2550)); fond.scale = Vector2.ONE * z; fond.position = size / 2 - c * z
	sous = null; var s := get_local_mouse_position(); if not _prise and not jv.robot: sous = _dessous(s)
	mouse_default_cursor_shape = CURSOR_DRAG if _prise and _bouge > 6 else (CURSOR_POINTING_HAND if sous else CURSOR_ARROW); dessus.queue_redraw()
func _dessous(s: Vector2) -> Variant:
	var b = null; var d := 17.0
	for q in _montres(): var e := ecran(Vector2(q[0].x, q[0].z)).distance_to(s); if e < d: d = e; b = q
	return b
## les endroits montrés. Ceux qui se toucheraient à l'écran sont réunis sous un seul rond, avec leur nombre ; les objectifs et mes points restent toujours seuls
func _montres() -> Array:
	if absf(_grz / z - 1.0) > 0.03 or _grz < 0.0: _grouper()
	var L := _grp.duplicate(); var i := 0
	for q in jv.V.points_moi: L.append([Vector3(q[0], 0, q[1]), "moi", Color("ff8ac0"), q[2], "moi_%d" % i]); i += 1
	return L + O
func _grouper() -> void:
	_grz = z; _grp = []; var pas := lerpf(130.0, 34.0, clampf((z - 0.7) / 1.8, 0.0, 1.0)) / z; var G := {}; var cl := {}
	for q in R:
		var f := CarteVille.famille(q); if f == "but" and q[4] in O.map(func(o): return o[4]) or not CarteVille.voir(f) or O.any(func(o): return Vector2(o[0].x - q[0].x, o[0].z - q[0].z).length() < 8.0): continue
		var seul: bool = f in ["but", "chez"] or z > 3.2; var p := Vector2(q[0].x, q[0].z); var k = null
		if not seul:
			var c0 := Vector2i((p / pas).floor()); for dx in range(-1, 2): for dy in range(-1, 2): for g in cl.get(c0 + Vector2i(dx, dy), []): if k == null and g.f == f and g.p.distance_to(p) < pas: k = g
		if k != null: k.L.append(q); k.p += (p - k.p) / k.L.size()
		else: var g := {"f": f, "p": p, "L": [q]}; G[G.size()] = g; if not seul: var c1 := Vector2i((p / pas).floor()); cl[c1] = cl.get(c1, []); cl[c1].append(g)
	for i in G:
		var g: Dictionary = G[i]; if g.L.size() == 1: _grp.append(g.L[0]); continue
		var F: Array = FILTRES.filter(func(x): return x[0] == g.f); if F: _grp.append([Vector3(g.p.x, 0, g.p.y), F[0][2], Color(F[0][3]), "%s : %d endroits, clique pour te rapprocher" % [F[0][1], g.L.size()], "groupe", g.L.size()])
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: zoomer(1.22, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: zoomer(1 / 1.22, e.position)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: var q = _dessous(e.position) if not (_dessous(e.position) and _dessous(e.position)[4] == "groupe") else null; var w := monde(e.position); aller(q[0] if q else Vector3(w.x, 0, w.y), q[3] if q else PlanRues.rue(Vector3(w.x, 0, w.y)))
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _prise = true; _bouge = 0.0; grab_focus()
			elif _prise:
				_prise = false; if _bouge > 6.0: return
				var q = _dessous(e.position); if q: choisir(q)
				else: _point(e.position)
				jv.sons.jouer("clic")
	elif e is InputEventMouseMotion and _prise:
		_bouge += e.relative.length()
		if _bouge > 6.0: c -= e.relative / z
	elif e is InputEventMagnifyGesture: zoomer(e.factor, e.position)
	elif e is InputEventPanGesture: c += e.delta * 14.0 / z
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER] and sel: aller(sel[0], sel[1]); accept_event()
		elif e.keycode == KEY_DELETE: jv.guide.effacer(); _trajet()
		elif e.physical_keycode == KEY_SPACE: centrer()
		elif e.physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]: accept_event()

# ───── ce qui se dessine par-dessus la ville
var _pris: Array = []              # les textes déjà posés : on ne les empile pas
func _texte(p: Vector2, x: String, h: int, k: Color, f: Font, force := false, centre := true) -> bool:
	var w := f.get_string_size(x, 0, -1, h).x; var o := p - Vector2(w / 2 if centre else 0.0, 0); var r := Rect2(o - Vector2(5, h * 0.95), Vector2(w + 10, h * 1.3))
	if not force: for q in _pris: if q.intersects(r): return false
	_pris.append(r); dessus.draw_string_outline(f, o, x, 0, -1, h, 7, Color(0.02, 0.04, 0.07, 0.85 * k.a)); dessus.draw_string(f, o, x, 0, -1, h, k); return true
## un nom de rue, penché comme la rue
func _nom_rue(p: Vector3, d: Vector3, x: String, h: int, k: Color) -> void:
	var a := Pli.monde(p - d); var b := Pli.monde(p + d); var o := ecran(Vector2(a.x + b.x, a.z + b.z) / 2.0); if not Rect2(Vector2(-40, -40), size + Vector2(80, 80)).has_point(o): return
	var w := Hud.T3.get_string_size(x, 0, -1, h).x; dessus.draw_set_transform(o, atan2(b.z - a.z, b.x - a.x)); dessus.draw_string_outline(Hud.T3, Vector2(-w / 2, h * 0.36), x, 0, -1, h, 7, Color(0.02, 0.04, 0.07, 0.85 * k.a)); dessus.draw_string(Hud.T3, Vector2(-w / 2, h * 0.36), x, 0, -1, h, k); dessus.draw_set_transform(Vector2.ZERO)
func _ligne_(L: PackedVector2Array, k: Color, w: float) -> void:
	if L.size() < 2: return
	var K := PackedVector2Array(); for q in L: K.append(ecran(q))
	dessus.draw_polyline(K, Color(0.02, 0.04, 0.08, 0.85 * k.a), w + 5.0, true); dessus.draw_polyline(K, k, w, true)
func _dessiner() -> void:
	_pris = []; var E := Rect2(Vector2(-40, -40), size + Vector2(80, 80)); var D := dessus; 
	# les noms : quartiers de loin, rues de près
	var loin := clampf((2.0 - z) / 0.5, 0.0, 1.0)
	if z > 1.25:
		var ka := Color("e9eef4", clampf((z - 1.25) / 0.5, 0, 0.85)); var h := int(clampf(9.0 + z * 4.0, 13, 22))
		for j in Ville.NZ + 1: for x0 in range(-1008, 1100, 420): _nom_rue(Vector3(x0 + (j % 3) * 84 + 42, 0, Ville.OZ + j * Ville.PZ), Vector3(9, 0, 0), PlanRues.HORI[j], h, ka)
		for i in Ville.NX + 1: for y0 in range(-480, 640, 372): _nom_rue(Vector3(Ville.OX + i * Ville.PX, 0, y0 + (i % 3) * 62 + 15), Vector3(0, 0, -9), PlanRues.VERT[i], h, ka)
	_ligne_(jv.guide.apres(), Color(Hud.OR, 0.45), 5.0); if jv.gps != null: _ligne_(jv.guide.voie, Hud.OR, 6.5)
	_noms_quartiers()
	# les endroits
	var L := _montres().filter(func(q): return E.has_point(ecran(Vector2(q[0].x, q[0].z)))); var ray := clampf(9.0 + z * 3.2, 9.5, 19.0)
	for q in L:
		if q[4] == "groupe": var g := ecran(Vector2(q[0].x, q[0].z)); CarteVille.pastille(D, g, ray * 1.12, q[1], q[2], 0.35 if sous and sous[3] == q[3] and sous[0] == q[0] else 0.0); D.draw_circle(g + Vector2(ray, -ray), 9.5, Color("10131f"), true, -1, true); D.draw_string(Hud.T2, g + Vector2(ray - 12, -ray + 6), str(q[5]), HORIZONTAL_ALIGNMENT_CENTER, 24, 16, q[2]); continue
		if q in O: continue
		var s := CarteVille.signe(q) if q[1] != "moi" else ["epingle", ""]; var p := ecran(Vector2(q[0].x, q[0].z)); var petit: bool = q[4].begins_with("m_"); var k: Color = q[2]
		if q[1] == "D": k = Color("7fd06a") if q[2] == Color("7fbf5a") else q[5]
		if q[4] == "planque": k = Color("f5a23a")
		CarteVille.pastille(D, p, ray * (0.72 if petit else (1.25 if q[4] in ["planque", "banque", "bijouterie"] else 1.0)), s[0], k, 0.35 if sous and sous[4] == q[4] else 0.0)
	for tour in 2:   # d'abord les noms importants
		for q in L:
			if q[4] == "groupe" or q in O: continue
			var petit: bool = q[4].begins_with("m_"); if petit != (tour == 1) or z < (2.6 if petit else (0.95 if q[4] in ["planque", "banque", "bijouterie", "garage", "neon", "velvet", "prison"] else 1.55)): continue
			_texte(ecran(Vector2(q[0].x, q[0].z)) + Vector2(0, ray * 1.2 + 17), (q[3] as String).get_slice(" (", 0).get_slice(", ", 0) if not q[1] == "moi" else q[3], 17 if petit else 19, Color(q[2]).lightened(0.5), Hud.T2)
	for q in O:   # tes objectifs : toujours visibles, au bord de l'écran s'ils sont loin
		var p := ecran(Vector2(q[0].x, q[0].z)); var B := Rect2(Vector2(440, 40), size - Vector2(480, 140)); var v := B.has_point(p); if not v: p = p.clamp(B.position, B.end)
		D.draw_circle(p, 25.0 + sin(t * 3.0) * 4.0, Color(q[2], 0.22), true, -1, true); CarteVille.pastille(D, p, 19.0 if v else 14.0, CarteVille.signe(q)[0], q[2], 0.45 if sous and sous[4] == q[4] else 0.2); _texte(p + Vector2(0, 45 if v else 36), q[3], 21 if v else 18, Color(q[2]).lightened(0.55), Hud.T2, v)
	# les gens : police, fourgon, amis, ta voiture, toi
	var F = jv.fourgon; if F.etat != "absent" and (F.a != null and jv.vie.dist(F.ici()) < 140 or Progression.acces("hacker")): CarteVille.pastille(D, ecran(Vector2(F.ici().x, F.ici().z)), 15, "fourgon", Color("ffc53a"), 0.4)
	for a in jv.vie.flics.map(func(f): return f.a) + jv.vie.circ.filter(func(q): return q.a.modele == "police").map(func(q): return q.a): CarteVille.pastille(D, ecran(Vector2(a.position.x, a.position.z)), 12, "gyro", Color("ff5a48") if fposmod(t * 2, 1) < 0.5 else Color("5a8cff"), 0.2)
	if is_instance_valid(jv.mienne) and jv.mienne and jv.mienne != jv.auto: var p := ecran(Vector2(jv.mienne.position.x, jv.mienne.position.z)); CarteVille.pastille(D, p, 12, "voiture", Hud.IVOIRE, 0.1); if z > 1.2: _texte(p + Vector2(0, 31), "Ta voiture", 18, Hud.IVOIRE, Hud.T2)
	for a in jv.coop.A.values(): if a.dans == -1: _fleche(ecran(Vector2(a.p.x, a.p.z)), a.yaw, Reseau.COUL[a.i], 13); _texte(ecran(Vector2(a.p.x, a.p.z)) + Vector2(0, 34), jv.coop.nom(a.i), 20, Reseau.COUL[a.i], Hud.T2, true)
	var i := 0; for q in jv.guide.etapes(): i += 1; var p := ecran(Vector2(q[0].x, q[0].z)); CarteVille.pastille(D, p, 17, "drapeau", Hud.OR, 0.3); if jv.guide.suite.size(): D.draw_circle(p + Vector2(14, -14), 11, Color("10131f"), true, -1, true); D.draw_string(Hud.T2, p + Vector2(4, -7), str(i), HORIZONTAL_ALIGNMENT_CENTER, 20, 19, Hud.OR)
	if sel: var p := ecran(Vector2(sel[0].x, sel[0].z)); D.draw_arc(p, 25 + sin(t * 4) * 2, 0, TAU, 40, Color.WHITE, 3.0, true); CarteVille.pastille(D, p, 18, sel[4], sel[3], 0.3)
	var m0 := ecran(Vector2(jv.ici().x, jv.ici().z)); D.draw_circle(m0, 24 + sin(t * 3) * 3, Color(0.3, 0.75, 1.0, 0.22), true, -1, true); _fleche(m0, jv.auto.cap if jv.auto else jv.j.lacet, Color.WHITE, 16)
	if sous: var p := ecran(Vector2(sous[0].x, sous[0].z)) + Vector2(0, -28); _bulle(p, sous[3])
	_echelle()
func _bulle(p: Vector2, x: String) -> void: var w := Hud.T2.get_string_size(x, 0, -1, 22).x; p.x = clampf(p.x, w / 2 + 20, size.x - w / 2 - 20); dessus.draw_rect(Rect2(p - Vector2(w / 2 + 12, 26), Vector2(w + 24, 36)), Color(0.02, 0.04, 0.07, 0.95)); dessus.draw_string(Hud.T2, p - Vector2(w / 2, 0), x, 0, -1, 22, Hud.IVOIRE)
func _fleche(p: Vector2, cap: float, k: Color, r: float) -> void:
	var f := Vector2(sin(cap), cos(cap)); var g := Vector2(-f.y, f.x); dessus.draw_colored_polygon(PackedVector2Array([p + f * r * 1.35, p - f * r * 0.95 + g * r, p - f * r * 0.35, p - f * r * 0.95 - g * r]), Color(0.02, 0.04, 0.08)); r *= 0.74; dessus.draw_colored_polygon(PackedVector2Array([p + f * r * 1.35, p - f * r * 0.95 + g * r, p - f * r * 0.35, p - f * r * 0.95 - g * r]), k)
func _echelle() -> void:   # combien de mètres fait ce trait
	var x := 50.0; for q in [100.0, 200.0, 500.0, 1000.0]: if q * z < 260: x = q
	var o := Vector2(size.x / 2 - x * z / 2, size.y - 74); dessus.draw_line(o, o + Vector2(x * z, 0), Hud.IVOIRE, 3.0); for u in [0.0, x * z]: dessus.draw_line(o + Vector2(u, -7), o + Vector2(u, 1), Hud.IVOIRE, 3.0)
	_texte(o + Vector2(x * z / 2, -9), Guide.dist(x), 18, Hud.IVOIRE, Hud.T3, true)
## le nom des quartiers, dans leur couleur ; qui les tient seulement si on l'a demandé
func _noms_quartiers() -> void:
	var a := clampf((2.6 - z) / 0.6, 0.0, 1.0); if a <= 0.0: return
	for q in PlanRues.quartiers:
		if q[0] == "Le fleuve": continue
		var p := ecran(q[1]); var h := int(clampf(17.0 + z * 9.0, 20, 34)); _texte(p, (q[0] as String).to_upper(), h, Color(Color(PlanRues.TEINTE.get(q[0], "a0b0a0")).lightened(0.72), 0.95 * a), Hud.T1, true)
		if Territoire.a_moi(q[0]): _texte(p + Vector2(0, 26), "À toi", 20, Color(Hud.OR, a), Hud.T2, true)
		elif CarteVille.voir("zones") and Territoire.T().has(q[0]): _texte(p + Vector2(0, 26), "Influence %d %%" % int(Territoire.influence(q[0])), 18, Color(Hud.IVOIRE, 0.85 * a), Hud.T2, true)
## dans la couleur de ceux qui tiennent les rues, et en rouge là où la police fait des rondes ; tes quartiers ont un bord doré, toujours
func _zones() -> void:
	if CarteVille.voir("zones"):
		for k in PlanRues.cases:
			var o := Ville.centre(k.x, k.y); var qu := Ville.quartier(o.x, o.z); var co := Territoire.couleur(qu); var b := Bandes.territoire(o); var h := Empire.chaleur(qu); var P: PackedVector2Array = PlanRues.cases[k]
			if co.a > 0: teintes.draw_colored_polygon(P, Color(co, 0.45 if Territoire.a_moi(qu) else 0.32))
			elif b: teintes.draw_colored_polygon(P, Color(Color(Bandes.GANGS[b].coul), 0.25))
			if h > 8: teintes.draw_colored_polygon(P, Color(0.95, 0.15, 0.08, 0.06 + h * 0.0035))
	for q in PlanRues.limites: if Territoire.a_moi(q): for L in PlanRues.limites[q]: teintes.draw_polyline(L, Blason.vive(), 7.0)
