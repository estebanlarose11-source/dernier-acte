extends CanvasLayer
## Panneau de réglage de l'hôte (touche F10) : pour essayer vite une partie du jeu. Réservé à celui qui garde la sauvegarde.
var racine: PanelContainer
var mot: Label
func _ready() -> void: layer = 20; process_mode = PROCESS_MODE_ALWAYS; visible = false
func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F10 and Reseau.role != "invite": montrer(not visible)
var _souris := Input.MOUSE_MODE_VISIBLE
func montrer(o: bool) -> void:
	if o == visible: return
	if o and racine == null: _faire()
	if o: _souris = Input.mouse_mode; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else: Input.mouse_mode = _souris
	visible = o
func ville() -> JeuVille:
	if Reseau.main == null or Reseau.main.boite == null: return null
	for n in Reseau.main.boite.get_children(): if n is JeuVille: return n
	return null
func _faire() -> void:
	Hud.polices(); racine = PanelContainer.new(); var th := Theme.new(); Menus.styles(th); racine.theme = th; var s := StyleBoxFlat.new(); s.bg_color = HudVille.FOND; s.border_color = HudVille.BORD; s.set_border_width_all(2); s.set_corner_radius_all(8); s.set_content_margin_all(20); racine.add_theme_stylebox_override("panel", s); racine.position = Vector2(60, 220); add_child(racine)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); racine.add_child(v); var t := Label.new(); t.text = "Panneau de l’hôte   (F10)"; t.add_theme_font_override("font", Hud.T2); t.add_theme_font_size_override("font_size", 26); v.add_child(t)
	for q in [["+ 500 d’expérience pour le gang", "xp"], ["+ 10 000 €", "argent"], ["Aller en prison", "prison"], ["Remplir les stocks", "stock"], ["Oublier la police et la chaleur", "chaleur"], ["Avancer de 6 heures", "heure"], ["Copier la campagne à partager", "export"], ["Copie de secours", "copie"]]:
		var b := Button.new(); b.text = q[0]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", 23); b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(func(): mot.text = faire(q[1])); v.add_child(b)
	mot = Label.new(); mot.add_theme_font_override("font", Hud.T3); mot.add_theme_font_size_override("font_size", 20); mot.custom_minimum_size.x = 430; mot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(mot)
func faire(k: String) -> String:
	var V := Empire.V(); var jv := ville(); var r := "Fait."
	match k:
		"xp": Progression.gang(500); r = "Palier : %s" % Progression.titre()
		"argent": Campagne.C.argent += 10000.0
		"prison":
			if V.prison: return "Tu y es déjà."
			montrer(false)
			if jv: jv.aller_en_prison(2)
			else: V.prison = Taule.neuve(5); Reseau.main.aller("ville", "ville", {})
		"stock":
			for d in Empire.DROGUES: Empire.melanger(V.drogue, d, minf(400, Empire.place() - Empire.total(V.drogue)), 0.8)
			for p in Empire.POINTS: if V.points[p].equipe: for d in Empire.POINTS[p].gout: Empire.melanger(V.points[p].stock, d, 200, 0.75)
			if jv: Empire.melanger(V.sac, "herbe", 60, 0.75); Empire.melanger(V.sac, "cocaine", 20, 0.75)
		"chaleur":
			if jv: jv.vie.calmer()
			V.etoiles = 0; V.casier = 0; V.fisc = 0.0; V.chaleur = {}; Campagne.C.vigi = {}; for p in V.points.values(): p.chaud = 0.0
		"heure": Empire.avancer(6.0, true); r = Empire.jour_nom().capitalize() + ", %d h" % int(V.heure)
		"export": var p = Sauvegarde.exporter(); return p if p else "Pas encore de campagne du gang."
		"copie": Campagne.garder(); var n := "campagne.dat" if Sauvegarde.slot == "solo" else "gang.dat"; var c = Sauvegarde.copier(n, "solo" if Sauvegarde.slot == "solo" else "gang"); return c if c else "Rien à copier."
	Campagne.garder(); return r
