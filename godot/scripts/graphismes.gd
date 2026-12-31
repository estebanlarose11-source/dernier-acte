class_name Graphismes extends RefCounted
## LE script des graphismes : quatre profils (Bas, Moyen, Élevé, Ultra). Tout ce qui se règle selon la carte graphique est ici, et nulle part ailleurs.
## Le profil choisi est dans Reglages.v.q (menu Réglages, ou F4 en jeu). F3 : images par seconde, profil, mémoire (Compteur, en bas du fichier).
## Trois sortes d'endroits (« genre ») n'ont pas le même éclairage, donc pas les mêmes effets :
##   lieu   : les braquages et le QG. Leur lumière indirecte est calculée d'avance (Blender, l'équivalent d'un LightmapGI) : gratuite, et plus juste que SDFGI. Jamais les deux, elle compterait double.
##   ville  : la ville, la campagne, la montagne. Le soleil bouge : rien n'est calculé d'avance, SDFGI y a sa place (Ultra).
##   piece  : les intérieurs de la ville, éclairés en direct, avec une sonde de reflets par salle.
const P := [
	# Bas : GTX 960, 1050 Ti (2 à 4 Go). Tout ce qui coûte par pixel est coupé, l'image est calculée à 77 % puis agrandie
	{"nom": "Bas", "carte": "GTX 960, 1050 Ti", "ech": 0.77, "omb": 2048, "omb_l": 2048, "doux": 1, "coupes": 2, "omb_loin": 0.65, "ssao": 0, "ssao_p": true, "ssil": false, "ssr": 0, "fog": false, "fog_v": false, "grille": 64, "sdfgi": false, "aniso": 2, "lod": 2.0, "ciel": 1,
		"lampes": 14.0, "loin": 16.0, "part": 0.5, "images": 60, "aces": false},
	# Moyen : GTX 1650 Super (4 Go), 1080p fluide. Ombres 2048, ombres de contact légères, éclairage indirect calculé d'avance
	{"nom": "Moyen", "carte": "GTX 1650 Super, 1060", "ech": 0.88, "omb": 2048, "omb_l": 2048, "doux": 2, "coupes": 2, "omb_loin": 0.8, "ssao": 1, "ssao_p": true, "ssil": false, "ssr": 0, "fog": true, "fog_v": false, "grille": 64, "sdfgi": false, "aniso": 3, "lod": 1.4, "ciel": 1,
		"lampes": 20.0, "loin": 24.0, "part": 0.75, "images": 0, "aces": false},
	# Élevé : RTX 2060, 3060 (6 à 12 Go). Pleine définition, reflets à l'écran, ombres 4096
	{"nom": "Élevé", "carte": "RTX 2060, 3060", "ech": 1.0, "omb": 4096, "omb_l": 4096, "doux": 3, "coupes": 4, "omb_loin": 1.0, "ssao": 2, "ssao_p": true, "ssil": false, "ssr": 48, "fog": true, "fog_v": false, "grille": 96, "sdfgi": false, "aniso": 4, "lod": 1.0, "ciel": 1,
		"lampes": 26.0, "loin": 34.0, "part": 1.0, "images": 0, "aces": false},
	# Ultra : RTX 3060 Ti (8 Go). Tout est allumé
	{"nom": "Ultra", "carte": "RTX 3060 Ti", "ech": 1.0, "omb": 4096, "omb_l": 4096, "doux": 4, "coupes": 4, "omb_loin": 1.25, "ssao": 3, "ssao_p": false, "ssil": true, "ssr": 72, "fog": true, "fog_v": true, "grille": 128, "sdfgi": true, "aniso": 4, "lod": 0.6, "ciel": 2,
		"lampes": 34.0, "loin": 60.0, "part": 1.0, "images": 0, "aces": true}]
const ACES_EXPO := 0.86       # ACES est plus lumineux et plus contrasté que l'image d'origine (AgX) : même clarté moyenne pour les deux
const LISSAGE := ["Temporel (le plus net)", "MSAA 4x"]
static func q() -> Dictionary: return P[clampi(Reglages.v.q, 0, 3)]
static func noms() -> Array: return P.map(func(p): return "%s (%s)" % [p.nom, p.carte])

## le profil conseillé, d'après le nom de la carte graphique
static func auto(n: String) -> int:
	n = n.to_upper(); var r := RegEx.create_from_string("(GTX|RTX|RX)\\s*(\\d{3,4})"); var m := r.search(n)
	if not m: return 0
	var k := int(m.get_string(2)); var g := m.get_string(1); var ti: bool = "TI" in n.substr(m.get_end()).strip_edges().left(3) or "SUPER" in n
	if g == "RTX": return 3 if k % 100 >= 70 and k >= 2080 or k % 100 == 60 and (k >= 4060 or k == 3060 and ti) or k == 2080 else 2
	if g == "GTX": return 1 if k >= 1650 or k >= 1060 and k < 1600 or k in [970, 980] else 0
	return 3 if k >= 6750 else (2 if k >= 6600 or k in [5600, 5700] else (1 if k >= 580 and k < 1000 or k >= 5500 else 0))

## tout ce qui dépend de l'écran et du moteur, le même partout
static func ecran(vp: Viewport) -> void:
	var p := q(); var msaa: bool = int(Reglages.v.get("lissage", 0)) == 1 and Reglages.v.q >= 2
	if msaa: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = p.ech
	else: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2; vp.scaling_3d_scale = p.ech; vp.fsr_sharpness = 0.0      # à 100 %, FSR2 sert de lissage temporel (le TAA) ; 0 : le plus net
	vp.msaa_3d = Viewport.MSAA_4X if msaa else Viewport.MSAA_DISABLED; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; vp.use_taa = false; vp.use_debanding = Reglages.v.q > 0
	vp.anisotropic_filtering_level = p.aniso as Viewport.AnisotropicFiltering; vp.mesh_lod_threshold = p.lod; vp.positional_shadow_atlas_size = p.omb_l
	RenderingServer.directional_shadow_atlas_set_size(p.omb, true); RenderingServer.directional_soft_shadow_filter_set_quality(p.doux); RenderingServer.positional_soft_shadow_filter_set_quality(mini(p.doux, 3))
	RenderingServer.environment_set_ssao_quality(p.ssao as RenderingServer.EnvironmentSSAOQuality, p.ssao_p, 0.5, 2, 50, 300)
	RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_MEDIUM, true, 0.5, 4, 50, 300)
	RenderingServer.environment_set_ssr_half_size(Reglages.v.q < 3); RenderingServer.environment_set_volumetric_fog_volume_size(p.grille, p.grille); RenderingServer.environment_set_volumetric_fog_filter_active(true)
	RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_16); RenderingServer.environment_set_sdfgi_frames_to_converge(RenderingServer.ENV_SDFGI_CONVERGE_IN_25_FRAMES); RenderingServer.environment_set_sdfgi_frames_to_update_light(RenderingServer.ENV_SDFGI_UPDATE_LIGHT_IN_4_FRAMES)
	RenderingServer.environment_glow_set_use_bicubic_upscale(Reglages.v.q > 0)

## l'ambiance d'un endroit. Sert aussi à revenir en arrière : on peut changer de profil en jeu
static func ambiance(e: Environment, genre: String) -> void:
	var p := q(); if not e.has_meta("expo"): e.set_meta("expo", e.tonemap_exposure); e.set_meta("contr", e.adjustment_contrast)
	e.tonemap_mode = Environment.TONE_MAPPER_ACES if p.aces else Environment.TONE_MAPPER_AGX; e.tonemap_white = 8.0; e.tonemap_exposure = float(e.get_meta("expo")) * expo(); e.adjustment_contrast = 1.0 if p.aces else float(e.get_meta("contr"))
	e.ssao_enabled = p.ssao > 0; e.ssil_enabled = p.ssil; e.ssil_intensity = 0.5; e.ssil_radius = 3.0
	e.ssr_enabled = p.ssr > 0; if p.ssr > 0: e.ssr_max_steps = p.ssr
	match genre:
		"ville":
			e.sdfgi_enabled = gi(); e.volumetric_fog_enabled = p.fog_v
			if gi(): e.sdfgi_cascades = 4; e.sdfgi_min_cell_size = 0.4; e.sdfgi_use_occlusion = true; e.sdfgi_read_sky_light = true; e.sdfgi_bounce_feedback = 0.4; e.sdfgi_energy = 1.0; e.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
			# une brume à peine visible, qui montre les rayons du soleil et le halo des lampadaires. Sans densité écrite, Godot en met cinquante fois trop
			e.volumetric_fog_density = 0.0009; e.volumetric_fog_length = 140.0; e.volumetric_fog_anisotropy = 0.6; e.volumetric_fog_albedo = Color(0.92, 0.94, 1.0); e.volumetric_fog_sky_affect = 0.0; e.volumetric_fog_ambient_inject = 0.0; e.volumetric_fog_gi_inject = 0.0
			if e.sky: e.sky.radiance_size = Sky.RADIANCE_SIZE_256 if p.ciel > 1 else Sky.RADIANCE_SIZE_128
		"piece":
			e.ssao_radius = 0.6; e.ssao_intensity = 1.6; e.ssao_light_affect = 0.15; e.volumetric_fog_enabled = false; e.sdfgi_enabled = false
			e.ssr_fade_in = 0.1; e.ssr_fade_out = 1.6; e.ssr_depth_tolerance = 0.25
		_: e.volumetric_fog_enabled = p.fog; e.sdfgi_enabled = false
## SDFGI : seulement en Ultra, si le réglage est allumé, et sur une vraie carte graphique (calculé par le processeur, il ne donne que du noir : vérifié sur une scène vide)
static func gi() -> bool: return q().sdfgi and Reglages.v.get("gi", true) and RenderingServer.get_video_adapter_type() != RenderingDevice.DEVICE_TYPE_CPU
static func expo() -> float: return ACES_EXPO if q().aces else 1.0
static func soleil(s: DirectionalLight3D) -> void:
	var p := q(); if not s.has_meta("loin"): s.set_meta("loin", s.directional_shadow_max_distance)
	s.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if p.coupes > 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; s.directional_shadow_max_distance = float(s.get_meta("loin")) * (1.0 if s.has_meta("petit") else p.omb_loin)
	s.light_angular_distance = 0.6 if p.coupes > 2 and not s.has_meta("petit") else 0.0      # petits lieux : le flou passait à travers les murs

## quand la carte graphique ne suit plus, on coupe du plus cher au moins visible. Rend vrai tant qu'il reste quelque chose à couper
static func couper(n: int, e: Environment, vp: Viewport) -> bool:
	match n:
		1: e.sdfgi_enabled = false; e.ssil_enabled = false
		2: e.ssr_enabled = false; vp.msaa_3d = Viewport.MSAA_DISABLED
		3: e.volumetric_fog_enabled = false
		4: e.ssao_enabled = false
		5: RenderingServer.directional_shadow_atlas_set_size(1024, true)
		_: return false
	return true
## ce qui est vraiment allumé en ce moment
static func effets(e: Environment, vp: Viewport) -> String:
	var L := ["ombres %d" % (1024 if Reglages.allege >= 5 else q().omb)]
	for x in [["SDFGI", e.sdfgi_enabled], ["SSR", e.ssr_enabled], ["SSIL", e.ssil_enabled], ["SSAO", e.ssao_enabled], ["brume", e.volumetric_fog_enabled], ["MSAA 4x", vp.msaa_3d == Viewport.MSAA_4X], ["temporel", vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2], ["ACES" if q().aces else "AgX", true]]: if x[1]: L.append(x[0])
	return " · ".join(L)

## F3 : l'affichage pour tester ; F4 : profil suivant, tout de suite ; Maj + F4 : profil d'avant
class Compteur extends CanvasLayer:
	var l := Label.new(); var _t := 0.0; var _im: Array = []; var _der := 0
	func _init() -> void:
		layer = 90; var p := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0, 0, 0, 0.62); s.set_corner_radius_all(6); s.set_content_margin_all(9); p.add_theme_stylebox_override("panel", s); p.position = Vector2(12, 12); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(p); p.add_child(l); l.add_theme_font_size_override("font_size", 18); l.add_theme_constant_override("line_spacing", 1)
	func _process(dt: float) -> void:
		var m := Time.get_ticks_usec(); if _der > 0: _im.append((m - _der) / 1000.0)
		_der = m; if _im.size() > 300: _im.pop_front()
		_t -= dt; if _t > 0.0 or _im.is_empty(): return
		_t = 0.25; var tri := _im.duplicate(); tri.sort(); var bas: float = 1000.0 / maxf(0.1, tri[int(tri.size() * 0.99) if tri.size() > 1 else 0]); var f := Engine.get_frames_per_second(); var R := RenderingServer; var vp: Viewport = Reglages._vue if is_instance_valid(Reglages._vue) else get_viewport(); var id := vp.get_viewport_rid()
		var T := ["%d images par seconde   (au plus bas : %d)" % [f, roundi(bas)], "Profil : %s%s" % [Graphismes.q().nom, "" if Reglages.allege == 0 else "   (allégé, cran %d : Fluidité automatique)" % Reglages.allege]]
		T.append("Carte graphique %.1f ms   Processeur %.1f ms" % [R.viewport_get_measured_render_time_gpu(id), R.viewport_get_measured_render_time_cpu(id) + R.get_frame_setup_time_cpu()])
		T.append("Mémoire vidéo %.2f Go   Dessins %d   Triangles %.2f M" % [R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) / 1073741824.0, R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])
		T.append("%d × %d, calculée à %d %%" % [vp.get_visible_rect().size.x if not vp is Window else (vp as Window).size.x, vp.get_visible_rect().size.y if not vp is Window else (vp as Window).size.y, roundi(vp.scaling_3d_scale * 100)])
		if is_instance_valid(Reglages._env): T.append(Graphismes.effets(Reglages._env, vp))
		T.append(R.get_video_adapter_name().left(46)); T.append("F3 : cacher   F4 : profil suivant"); l.text = "\n".join(T); l.add_theme_color_override("font_color", Color("8dff9a") if f >= 58 else (Color("ffd76a") if f >= 40 else Color("ff8a7a")))
