extends Node
## Réglages et niveaux de qualité. Config du propriétaire : minimum GTX 960 / 1050 Ti, Ryzen 3, 8 Go, disque dur ; maximum RTX 3060.
signal change
const NOMS := ["Léger (GTX 960, 1050 Ti)", "Moyen (GTX 1060, 1650)", "Élevé (RTX 2060)", "Ultra (RTX 3060)"]
const Q := [  # échelle, ombres, taille ombre, ssao, ssr, brouillard, lampes directes (m), foule éloignée (m), particules
	{"ech": 0.77, "omb": 2048, "msaa": 0, "ssao": 0, "ssr": false, "fog": false, "ssil": false, "lampes": 14.0, "loin": 16.0, "part": 0.5, "images": 60},
	{"ech": 0.88, "omb": 2048, "msaa": 0, "ssao": 1, "ssr": false, "fog": true, "ssil": false, "lampes": 20.0, "loin": 24.0, "part": 0.75, "images": 0},
	{"ech": 1.0, "omb": 4096, "msaa": 0, "ssao": 2, "ssr": true, "fog": true, "ssil": false, "lampes": 26.0, "loin": 34.0, "part": 1.0, "images": 0},
	{"ech": 1.0, "omb": 4096, "msaa": 1, "ssao": 3, "ssr": true, "fog": true, "ssil": true, "lampes": 34.0, "loin": 60.0, "part": 1.0, "images": 0}]
var v := {"q": -1, "souris": 1.0, "musique": 0.6, "sons": 0.9, "fov": 78.0, "plein": true, "diff": "normal", "court": false, "arme1": "m4a1", "arme2": "spas12", "tiers": false, "pseudo": "", "hote": "", "internet": true, "voix": "touche", "femme": false, "fluide": true, "guide": true, "carte": ["chez"], "touches": {}, "limite": 0, "vsync": true, "lumiere": 1.0, "secousses": 1.0, "visions_douces": false, "ips": false, "general": 1.0, "voix_v": 1.0, "souris_vise": 1.0, "inverse": false, "id": "", "moi": "", "depart": [], "flou_mvt": 0.0}   # flou de mouvement : éteint, demande du propriétaire (« beaucoup trop »). L'ancien réglage « flou » n'est plus lu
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
	if v.q < 0: v.q = auto()

func auto() -> int:
	var n := RenderingServer.get_video_adapter_name().to_upper(); var r := RegEx.create_from_string("(GTX|RTX|RX)\\s*(\\d{3,4})"); var m := r.search(n)
	if not m: return 0
	var k := int(m.get_string(2)); var g := m.get_string(1)
	if g == "RTX": return 3 if k >= 3060 and k % 100 >= 60 else 2
	if g == "GTX": return 1 if k >= 1650 or (k >= 1060 and k < 1600) or k in [970, 980] else 0
	return 2 if k >= 6600 or k in [5600, 5700] else (1 if k >= 580 and k < 1000 or k >= 5500 else 0)

func q() -> Dictionary: return Q[v.q]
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
var _ips: Label
func _compteur() -> void:
	if v.ips and _ips == null: var c := CanvasLayer.new(); c.layer = 90; add_child(c); _ips = Label.new(); c.add_child(_ips); _ips.position = Vector2(12, 4); _ips.add_theme_font_size_override("font_size", 20); _ips.add_theme_color_override("font_outline_color", Color.BLACK); _ips.add_theme_constant_override("outline_size", 6)
	if _ips: _ips.visible = v.ips; _ips.text = "%d images par seconde" % Engine.get_frames_per_second()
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
	if allege >= 3 and e > PLANCHER + 0.01: _vue.scaling_3d_scale = maxf(PLANCHER, snappedf(e * clampf(sqrt(BUT / m), 0.80, 0.95), 0.01)); return
	allege += 1
	match allege:
		1: _env.ssr_enabled = false; _env.ssil_enabled = false
		2: _env.volumetric_fog_enabled = false
		3: _env.ssao_enabled = false
		4: RenderingServer.directional_shadow_atlas_set_size(1024, true)
## le flou de mouvement se pose sur l'image finale, pour toutes les caméras du lieu
var _flou: Flou
func flouter(w: WorldEnvironment) -> void:
	if DisplayServer.get_name() == "headless": return
	if _flou == null:
		_flou = Flou.new(); change.connect(func(): _flou.enabled = v.flou_mvt >= 0.03)
	_flou.enabled = v.flou_mvt >= 0.03
	var c := Compositor.new(); c.compositor_effects = [_flou]; w.compositor = c
func appliquer(env: Environment, soleil: DirectionalLight3D, vp: Viewport) -> void:
	var p := q(); _env = env; _vue = vp; _vp = vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(_vp, true); _repos = 4.0; allege = 0
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2; vp.scaling_3d_scale = p.ech; vp.fsr_sharpness = 0.0   # 0 = le plus net ; à 100 %, FSR2 sert seulement de lissage
	vp.msaa_3d = Viewport.MSAA_DISABLED; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	RenderingServer.directional_shadow_atlas_set_size(p.omb, true)
	RenderingServer.environment_set_ssao_quality(clampi(p.ssao, 0, 3), p.ssao < 3, 0.5, 2, 50, 300)
	env.ssao_enabled = p.ssao > 0; env.ssr_enabled = p.ssr; env.volumetric_fog_enabled = p.fog; env.ssil_enabled = p.ssil; env.ssil_intensity = 0.5
	soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if v.q > 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	soleil.light_angular_distance = 0.6 if v.q > 1 and not soleil.has_meta("petit") else 0.0   # petits lieux : le flou passait à travers les murs
	_ecran()
