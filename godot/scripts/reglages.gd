extends Node
## Réglages et niveaux de qualité. Config du propriétaire : minimum GTX 960 / 1050 Ti, Ryzen 3, 8 Go, disque dur ; maximum RTX 3060.
signal change
## Les quatre profils graphiques et tout ce qu'ils changent : graphismes.gd
const G := preload("res://scripts/graphismes.gd")
var NOMS: Array = G.noms()
var v := {"q": -1, "souris": 1.0, "musique": 0.6, "sons": 0.9, "fov": 78.0, "plein": true, "diff": "normal", "court": false, "arme1": "m4a1", "arme2": "spas12", "tiers": false, "pseudo": "", "hote": "", "internet": true, "voix": "touche", "femme": false, "fluide": true, "guide": true, "carte": ["chez"], "touches": {}, "limite": 0, "vsync": true, "lumiere": 1.0, "secousses": 1.0, "visions_douces": false, "ips": false, "lissage": 0, "gi": true, "general": 1.0, "voix_v": 1.0, "souris_vise": 1.0, "inverse": false, "id": "", "moi": "", "depart": [], "flou_mvt": 0.0}   # flou de mouvement : éteint, demande du propriétaire (« beaucoup trop »). L'ancien réglage « flou » n'est plus lu
const F := "user://reglages.cfg"

func pseudo() -> String: return v.pseudo if v.pseudo != "" else "Joueur"
## Fermer le jeu : la partie est gardée, les amis prévenus, puis on ferme net (le moteur pouvait rester coincé à la fermeture, fenêtre figée).
func partir() -> void:
	for n in get_tree().get_nodes_in_group("partie"): if n.is_inside_tree() and not n.is_queued_for_deletion(): n.garder()
	Reseau.fermer(); for i in 4: await get_tree().process_frame
	OS.kill(OS.get_process_id())
func _notification(n: int) -> void: if n == NOTIFICATION_WM_CLOSE_REQUEST: partir()
func _ready() -> void:
	get_tree().auto_accept_quit = false; process_mode = Node.PROCESS_MODE_ALWAYS
	var c := ConfigFile.new()
	if c.load(F) == OK:
		for k in v: v[k] = c.get_value("r", k, v[k])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qualite="): v.q = int(a.substr(10))
		if a == "--compteur": v.ips = true
	if v.q < 0: v.q = auto()
	change.connect(_change)

func auto() -> int: return G.auto(RenderingServer.get_video_adapter_name())

func q() -> Dictionary: return G.q()
## ce qui se règle à chaud : images par seconde, synchronisation, luminosité
func _ecran() -> void:
	Engine.max_fps = v.limite if v.limite > 0 else q().images
	if DisplayServer.get_name() != "headless": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED)
	if _env: _env.adjustment_enabled = true; _env.adjustment_brightness = v.lumiere
func fenetre() -> void: if DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.plein else DisplayServer.WINDOW_MODE_WINDOWED)
func garder() -> void:
	var c := ConfigFile.new()
	for k in v: c.set_value("r", k, v[k])
	if c.save(F + ".tmp") == OK: DirAccess.rename_absolute(F + ".tmp", F)   # jamais un fichier à moitié écrit
	change.emit()

## Fluidité : quand la carte graphique dépasse le temps d'une image à 60 par seconde, les effets les plus lourds se coupent d'abord, puis la résolution interne
## baisse (jamais l'interface), sans descendre assez pour que l'image devienne floue. Ça ne remonte qu'au lieu suivant : pas de va-et-vient.
const BUT := 15.2   # ms
const PLANCHER := 0.67
var _vp: RID; var _vue: Viewport; var _env: Environment; var _ms := 0.0; var _n := 0; var _t := 0.0; var _repos := 4.0; var allege := 0
var _sol: DirectionalLight3D; var _genre := "lieu"; var _pose := -1; var _liss := ""
var _ips: CanvasLayer
func _compteur() -> void:
	if v.ips and _ips == null: _ips = G.Compteur.new(); add_child(_ips)
	if _ips: _ips.visible = v.ips; _ips.set_process(v.ips)
func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	if e.physical_keycode == KEY_F3: v.ips = not v.ips; garder(); _compteur(); get_viewport().set_input_as_handled()
	elif e.physical_keycode == KEY_F4 and not e.alt_pressed: v.q = posmod(v.q + (-1 if e.shift_pressed else 1), 4); v.ips = true; _compteur(); garder(); get_viewport().set_input_as_handled()
func _process(dt: float) -> void:
	if v.ips or _ips: _compteur()
	if not _vue or not is_instance_valid(_vue) or not v.fluide or "--qualite=" in " ".join(OS.get_cmdline_user_args()): return
	_repos -= dt; if _repos > 0: return   # l'arrivée dans un lieu fait toujours travailler plus : on ne la compte pas
	_ms += RenderingServer.viewport_get_measured_render_time_gpu(_vp); _n += 1; _t += dt
	if _t < 1.5: return
	var m := _ms / _n; _ms = 0; _n = 0; _t = 0
	if m > BUT: alleger(m)
func alleger(m: float) -> void:
	_repos = 2.0; var e := _vue.scaling_3d_scale
	if allege >= 4 and e > PLANCHER + 0.01: _vue.scaling_3d_scale = maxf(PLANCHER, snappedf(e * clampf(sqrt(BUT / m), 0.80, 0.95), 0.01)); return
	allege += 1; G.couper(allege, _env, _vue)
## le flou de mouvement se pose sur l'image finale, pour toutes les caméras du lieu
var _flou: Flou
func flouter(w: WorldEnvironment) -> void:
	if DisplayServer.get_name() == "headless": return
	if _flou == null:
		_flou = Flou.new(); change.connect(func(): _flou.enabled = v.flou_mvt >= 0.03)
	_flou.enabled = v.flou_mvt >= 0.03
	var c := Compositor.new(); c.compositor_effects = [_flou]; w.compositor = c
## un endroit s'ouvre : on lui donne le profil. genre : « lieu », « ville » ou « piece » (graphismes.gd)
func appliquer(env: Environment, soleil: DirectionalLight3D, vp: Viewport, genre := "lieu") -> void:
	_env = env; _sol = soleil; _vue = vp; _genre = genre; _vp = vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(_vp, true); _repos = 4.0; allege = 0; _pose = v.q; _liss = "%s%s" % [int(v.lissage), v.gi]
	G.ecran(vp); G.ambiance(env, genre); if soleil: G.soleil(soleil)
	_ecran()
## le profil a changé dans le menu ou avec F4 : l'endroit où l'on est le prend tout de suite
func _change() -> void:
	if DisplayServer.get_name() == "headless" or not is_instance_valid(_vue) or _env == null or _pose == v.q and _liss == "%s%s" % [int(v.lissage), v.gi]: return
	appliquer(_env, _sol if is_instance_valid(_sol) else null, _vue, _genre)
