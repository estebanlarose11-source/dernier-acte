extends Node3D
## Démarrage et changements de lieu : un carton, l'ancien lieu est libéré, le nouveau est lu sur le disque.
const CARTON := {"titre": ["Breakout", "Le rideau se lève…"], "ville": ["Valmère", "La ville est à toi"], "planque": ["Le QG", "La porte se referme derrière toi"], "banque": ["Banque Centrale de Valmère", "Neuf masques, soixante coffres"]}
const ASTUCES := ["Une vitrine brisée réveille le quartier. Avec le coupe-verre de l’établi, personne n’entend rien.", "X lance un fumigène : la police ne voit plus à travers pendant 12 secondes.", "Une arme impressionnante garde les gens au sol plus longtemps, même sans tirer.", "Dans la penderie, choisis « Surprise » : l’équipe change de masques à chaque casse.", "Chaque rang de réputation ouvre de nouveaux lieux, de nouvelles armes et de meilleurs équipiers.", "Pixel coupe les caméras avec T. Garde la boucle pour le moment où tu passes devant.", "Le patron donne plus souvent le code si ton plan est « Menaçant ».", "Prendre l’enregistreur des caméras fait baisser l’attention de la police sur ce lieu.", "Les cours du bijoutier changent après chaque casse. Attends le bon jour pour vendre.", "Avec un décodeur meilleur, retourne dans les lieux déjà braqués : leurs coffres annexes t’attendent.", "Un coffre-fort trop petit fait perdre la moitié de ce qui dépasse.", "Un sac plein ne sert à rien si la voiture est trop petite. Pense au garage.", "Tiens les gens en joue : personne ne court vers le bouton d’alarme sous ton regard.", "Attacher quelqu’un prend deux secondes. C’est moins qu’une minute de police en avance.", "Un lieu trop souvent braqué est surveillé. Laisse-le refroidir."]
var decor: Node3D
var boite: Node3D
var c := CanvasLayer.new()
var f := ColorRect.new()
var l1 := Label.new()
var l2 := Label.new()
var l3 := Label.new()
var occupe := false
func _ready() -> void:
	Reseau.main = self; Effets.preparer(get_tree())
	var A := Array(OS.get_cmdline_user_args()); var arg := func(k: String) -> bool: return A.any(func(a): return a.begins_with(k))
	if arg.call("--regard="): add_child(load("res://outils/regard.gd").new()); return
	if "--progression" in OS.get_cmdline_user_args(): add_child(load("res://outils/essai_progression.gd").new()); return
	if "--sauvegarde" in OS.get_cmdline_user_args(): add_child(load("res://outils/essai_sauvegarde.gd").new()); return
	for a in OS.get_cmdline_user_args(): if a.begins_with("--machines"): var q := a.get_slice("=", 1) if "=" in a else ""; Machines.essai(Array(q.split(",")) if q else Machines.M.keys(), int(Array(OS.get_cmdline_user_args()).filter(func(x): return x.begins_with("--n="))[0].substr(4)) if Array(OS.get_cmdline_user_args()).any(func(x): return x.begins_with("--n=")) else 20000); get_tree().quit(); return
	if arg.call("--tactile"): add_child(load("res://outils/tactile_vue.gd").new()); return
	if "--marche" in OS.get_cmdline_user_args(): add_child(load("res://outils/marche_vue.gd").new()); return
	if "--gestes=" in " ".join(OS.get_cmdline_user_args()): add_child(load("res://outils/gestes_vue.gd").new()); return
	if "--portes=" in " ".join(OS.get_cmdline_user_args()): add_child(load("res://outils/portes_vue.gd").new()); return
	if "--axes" in OS.get_cmdline_user_args(): add_child(load("res://outils/axes.gd").new()); return
	if "--campagne" in OS.get_cmdline_user_args(): add_child(load("res://outils/campagne_vue.gd").new()); return
	if "--debords" in OS.get_cmdline_user_args(): add_child(load("res://outils/debords.gd").new()); return
	if arg.call("--essayages="): add_child(load("res://outils/essayages.gd").new()); return
	if "--cous" in OS.get_cmdline_user_args(): add_child(load("res://outils/cous.gd").new()); return
	if arg.call("--pres="): add_child(load("res://outils/pres.gd").new()); return
	if "--balance" in OS.get_cmdline_user_args(): add_child(load("res://outils/balance.gd").new()); return
	if "--empire" in OS.get_cmdline_user_args(): add_child(load("res://outils/essai_empire.gd").new()); return
	if "--chemins" in OS.get_cmdline_user_args(): Carte.charger("banque"); Carte.construire_murs(self); add_child(load("res://outils/chemins.gd").new()); return
	if arg.call("--inventaire="): add_child(load("res://outils/inventaire.gd").new()); return
	if arg.call("--robot="): Carte.charger("banque"); Carte.construire_murs(self); add_child(load("res://outils/robot.gd").new()); return
	if arg.call("--valeurs"): add_child(load("res://outils/valeurs.gd").new()); return
	if arg.call("--mains="): add_child(load("res://outils/mains.gd").new()); return
	if arg.call("--braqueur="): add_child(load("res://outils/braqueur.gd").new()); return
	_carton()
	if "--parcours" in OS.get_cmdline_user_args(): Campagne.essai = true; add_child(load("res://outils/parcours.gd").new(self)); return
	if arg.call("--coop="): Campagne.essai = true; add_child(load("res://outils/essai_coop.gd").new(self)); return
	if arg.call("--essaiville") or arg.call("--jeuville="): add_child(load("res://outils/essai_ville.gd").new(self)); return
	if "--otages" in OS.get_cmdline_user_args(): add_child(load("res://outils/essai_otages.gd").new()); return
	if "--siege" in OS.get_cmdline_user_args(): Campagne.essai = true; add_child(load("res://outils/siege.gd").new(self)); return
	if arg.call("--ouverture="): add_child(load("res://outils/film.gd").new(self)); return
	if "--mesure" in OS.get_cmdline_user_args(): Campagne.essai = true; add_child(load("res://outils/mesure.gd").new(self)); return
	if arg.call("--photos="): add_child(load("res://outils/photos.gd").new(self)); return
	if arg.call("--percent"): Campagne.essai = true; add_child(load("res://outils/percent.gd").new(self)); return
	if arg.call("--vueint="): add_child(load("res://outils/vue_int.gd").new(self)); return
	if arg.call("--vueville="): add_child(load("res://outils/vue_ville.gd").new(self)); return
	if arg.call("--decoupes"): Campagne.essai = true; add_child(load("res://outils/decoupes.gd").new()); return
	if "--poids" in OS.get_cmdline_user_args(): Campagne.essai = true; add_child(load("res://outils/poids.gd").new(self)); return
	if "--mires" in OS.get_cmdline_user_args(): Campagne.essai = true; add_child(load("res://outils/mires.gd").new(self)); return
	if arg.call("--survol="): Campagne.essai = true; add_child(load("res://outils/survol.gd").new(self)); return
	if arg.call("--murs="): Campagne.essai = true; add_child(load("res://outils/murs.gd").new(self)); return
	if arg.call("--scenes="): Campagne.essai = true; add_child(load("res://outils/scenes.gd").new(self)); return
	if arg.call("--vues=") or arg.call("--essai"):
		Campagne.essai = true; _dit("titre"); for i in 2: await _image()
		var j := await _monter("banque", "", {}, arg.call("--vues=")); add_child(load("res://outils/vues.gd" if j.robot else "res://outils/essai.gd").new(j)); c.queue_free(); return
	if "--tour" in OS.get_cmdline_user_args(): add_child(load("res://outils/tour.gd").new(self))
	if "--singe" in OS.get_cmdline_user_args(): add_child(load("res://outils/singe.gd").new(self))
	aller("planque", "titre", {})
func _carton() -> void:
	Hud.polices(); c.layer = 9; add_child(c); f.color = Color("05070f"); c.add_child(f); f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for q in [[l1, Hud.T1, 92, Hud.IVOIRE, 0, 0], [l2, Hud.T4, 30, Hud.OR, 170, 0], [l3, Hud.T3, 23, Color(Hud.IVOIRE, 0.75), 0, -110]]: var l: Label = q[0]; l.add_theme_font_override("font", q[1]); l.add_theme_font_size_override("font_size", q[2]); l.add_theme_color_override("font_color", q[3]); f.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); l.offset_top = q[4]; l.offset_bottom = q[5]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if q[5] else VERTICAL_ALIGNMENT_CENTER
var logo: TextureRect
func _dit(k: String) -> void:
	if logo == null: logo = TextureRect.new(); logo.texture = load("res://assets/ui/logo.webp"); logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; logo.set_anchors_preset(Control.PRESET_CENTER); logo.offset_left = -350; logo.offset_right = 350; logo.offset_top = -400; logo.offset_bottom = 300; f.add_child(logo)
	logo.visible = k == "titre"; l1.visible = not logo.visible; l2.offset_top = 740 if logo.visible else 170
	var q: Array = CARTON[k] if CARTON.has(k) else [Casse.REG[k].n, Casse.REG[k].s]; l1.text = q[0]; l2.text = q[1]; l3.text = "" if k == "titre" else ASTUCES[randi() % ASTUCES.size()]
func aller(lieu: String, mode: String, x: Dictionary) -> void:
	if occupe: return
	occupe = true; get_tree().paused = false; _dit("titre" if mode == "titre" else lieu); f.mouse_filter = Control.MOUSE_FILTER_STOP; var t0 := Time.get_ticks_msec()
	if boite: var t := create_tween(); t.tween_property(f, "modulate:a", 1.0, 0.45); await t.finished; for i in 2: await get_tree().process_frame
	f.modulate.a = 1.0; for i in 2: await _image()
	if not Reseau.actif() and (lieu in ["planque", "ville"] or mode == "titre"): Sauvegarde.revenir_solo()   # la partie entre amis est finie
	if lieu == "planque" and mode == "planque" and not Empire.abri():   # pas encore de planque : on rentre au studio
		lieu = "ville"; mode = "ville"; var y := {}; for k in ["bilan", "mot"]: if x.has(k): y[k] = x[k]
		if x.has("bilan"): y.ou = Immo.chez()
		x = y; _dit("ville"); await _image()
	if mode in ["casse", "banque"] and Reseau.role != "invite": (x if mode == "casse" else x.get("opt", {})).nj = Reseau.nb()
	if lieu == "ville":
		Reseau.partir("planque", "planque", {})   # qui arrive maintenant passe par le QG
		if boite: boite.queue_free(); boite = null; for i in 2: await get_tree().process_frame
		Sons.chauffer(); await Avance.code(_image); await Avance.lire(func(a): l3.text = "La ville se réveille…  %d %%" % int(a * 100), _image); boite = Node3D.new(); add_child(boite); decor = null; var v = JeuVille.new(x); v.voyage.connect(aller); boite.add_child(v); await _image(); await Avance.montrer(v, get_viewport().get_camera_3d(), _image); for i in 3: await _image()
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var w := create_tween(); w.tween_property(f, "modulate:a", 0.0, 0.9); occupe = false; Avance.fond(); return
	Reseau.partir(lieu, mode, x); var j := await _monter(lieu, mode, x, false); await _ensemble(j, mode); for i in 3: await get_tree().process_frame
	if mode != "titre": var r := 1.4 - (Time.get_ticks_msec() - t0) / 1000.0; if r > 0: await get_tree().create_timer(r).timeout   # le temps de lire l'astuce
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE; var t := create_tween(); t.tween_property(f, "modulate:a", 0.0, 0.9); occupe = false
	if x.get("mot", "") != "" and j.hud.s: j.hud._evt("info", {"txt": x.mot, "cl": "bad"})
## à plusieurs : personne ne commence avant que tout le monde soit là
func _ensemble(j: Jeu, mode: String) -> void:
	if Reseau.role == "invite": while is_instance_valid(j) and j.etat == "attente" and Reseau.role == "invite": l3.text = "L’hôte prépare la partie…"; await get_tree().process_frame
	elif Reseau.role == "hote" and mode in ["casse", "banque"]:
		j.gele = true; var t0 := Time.get_ticks_msec()
		while Reseau.absents() and Time.get_ticks_msec() - t0 < 60000: l3.text = "On attend %s…" % " et ".join(Reseau.absents()); await get_tree().process_frame
		j.gele = false
func _monter(lieu: String, mode: String, x: Dictionary, robot: bool) -> Jeu:
	if boite: boite.queue_free(); boite = null; for i in 2: await get_tree().process_frame
	RenderingServer.global_shader_parameter_set("courant", 1.0); RenderingServer.global_shader_parameter_set("gyro", Vector4(0, 0, 32, 7)); boite = Node3D.new(); add_child(boite); Carte.charger(lieu, int(x.get("nj", 1)) if mode == "casse" else 1); decor = load("res://scripts/decor.gd").new(lieu); decor.name = "Decor"; boite.add_child(decor); Carte.construire_murs(boite); await get_tree().physics_frame; await get_tree().physics_frame
	var j := Jeu.new(decor, mode, x); j.robot = robot; j.voyage.connect(aller); boite.add_child(j); return j
func _image() -> void:   # attendre que l'image soit à l'écran (sans écran, rien ne se dessine : une image de calcul suffit)
	if DisplayServer.get_name() == "headless": await get_tree().process_frame
	else: await RenderingServer.frame_post_draw
