extends Node3D
## Le décor d'un lieu (banque, planque, commerces) : matières, lumières, reflets, meubles, objets du braquage.
const M := {  # matière : [texture, relief, rugosité, métal, brillant, teinte]
	"marbre": ["marbre", 0.0, 1.0, 0.0, 0.55, Color(0.67, 0.625, 0.56)], "marbre_mur": ["marbre_mur", 0.0, 0.22, 0.0, 0.5], "colonne": ["marbre_mur", 0.0, 0.2, 0.0, 0.5], "marbre_blanc": ["", 0.0, 0.3, 0.0, 0.5, Color(0.80, 0.78, 0.74)], "plateau": ["marbre_noir", 0.0, 0.1, 0.0, 0.6],
	"comptoir": ["bois", 0.5, 1.0, 0.0, 0.5], "boiserie": ["boiserie", 0.9, 1.0, 0.0, 0.5], "pierre": ["pierre", 1.0, 0.85, 0.0, 0.4], "platre": ["platre", 0.6, 0.95, 0.0, 0.3], "cuir": ["cuir", 0.3, 1.0, 0.0, 0.5],
	"moquette": ["moquette", 0.6, 1.0, 0.0, 0.1], "tapis": ["tapis", 0.6, 1.0, 0.0, 0.1], "technique": ["granit", 0.0, 1.0, 0.0, 0.5], "granit": ["granit", 0.0, 1.0, 0.0, 0.5], "granit_mur": ["granit", 0.0, 1.0, 0.0, 0.5], "coffre_sol": ["coffre_sol", 0.7, 1.0, 0.55, 0.5],
	"beton": ["beton_sol", 1.0, 0.6, 0.0, 0.4], "beton_mur": ["beton", 1.0, 0.9, 0.0, 0.3], "beton_plafond": ["beton", 0.0, 1.0, 0.0, 0.2], "brique": ["brique", 1.2, 0.95, 0.0, 0.3],
	"metal": ["", 0.0, 0.42, 0.25, 0.5, Color(0.40, 0.43, 0.47)], "blinde": ["blinde", 0.7, 0.36, 0.45, 0.5], "laiton": ["laiton", 0.0, 1.0, 1.0, 0.5], "plafond": ["plafond", 0.0, 1.0, 0.0, 0.2], "plafond_hall": ["plafond", 0.0, 1.0, 0.0, 0.2], "zinc": ["", 0.0, 0.42, 0.7, 0.5, Color(0.42, 0.45, 0.48)],
	"parquet": ["parquet", 0.7, 0.42, 0.0, 0.5], "carrelage": ["carrelage", 0.6, 0.34, 0.0, 0.5], "bois": ["bois", 0.5, 1.0, 0.0, 0.5], "rideau_fer": ["rideau_fer", 1.0, 0.5, 0.5, 0.5], "affiches": ["affiches", 0.0, 0.6, 0.0, 0.4], "tableau_plan": ["tableau_plan", 0.0, 0.85, 0.0, 0.3], "tableau_equipe": ["tableau_equipe", 0.0, 0.85, 0.0, 0.3], "plan_ville": ["plan_ville", 0.0, 0.8, 0.0, 0.3],
	"brique_claire": ["brique_claire", 1.2, 0.95, 0.0, 0.3], "rideau_bleu": ["", 0.0, 0.92, 0.0, 0.25, Color(0.15, 0.21, 0.47)], "velours": ["", 0.0, 0.95, 0.0, 0.15, Color(0.09, 0.12, 0.26)], "blanc": ["", 0.0, 0.5, 0.0, 0.4, Color(0.83, 0.82, 0.80)], "vert_devanture": ["", 0.0, 0.32, 0.0, 0.5, Color(0.08, 0.29, 0.19)], "nuit": ["", 0.0, 0.22, 0.0, 0.55, Color(0.05, 0.065, 0.13)],
	"asphalte": ["asphalte", 0.5, 1.0, 0.0, 0.18], "immeuble": ["immeuble", 0.0, 0.8, 0.0, 0.4], "noir": ["", 0.0, 0.45, 0.0, 0.4, Color(0.11, 0.11, 0.12)], "bande": ["", 0.0, 0.9, 0.0, 0.2, Color(0.79, 0.76, 0.7)], "jaune": ["", 0.0, 0.5, 0.0, 0.4, Color(0.83, 0.6, 0.06)], "bleu": ["", 0.0, 0.5, 0.0, 0.4, Color(0.08, 0.16, 0.36)], "rideau": ["rideau", 1.0, 1.0, 0.0, 0.2],
	"livres": ["livres", 0.0, 0.7, 0.0, 0.3], "tableaux": ["tableaux", 0.0, 0.45, 0.0, 0.4], "cadran": ["cadran", 0.0, 0.25, 0.0, 0.5], "rosace": ["rosace", 0.0, 0.1, 0.0, 0.55], "etendard": ["etendard", 0.0, 0.85, 0.0, 0.3], "feuille": ["feuille", 0.0, 0.45, 0.0, 0.4], "buis": ["feuille", 0.0, 0.9, 0.0, 0.2, Color(0.75, 0.8, 0.7)], "danger": ["danger", 0.0, 0.7, 0.0, 0.3],
	"eau": ["", 0.0, 0.02, 0.0, 0.7, Color(0.10, 0.15, 0.18)], "rouge": ["", 0.0, 0.5, 0.0, 0.4, Color(0.52, 0.09, 0.10)], "vert": ["", 0.0, 0.12, 0.0, 0.6, Color(0.05, 0.34, 0.24)], "carton": ["", 0.0, 0.95, 0.0, 0.2, Color(0.58, 0.48, 0.36)], "caoutchouc": ["", 0.0, 0.85, 0.0, 0.3, Color(0.12, 0.12, 0.12)],
	"damier": ["damier", 0.5, 0.25, 0.0, 0.5], "tomettes": ["tomettes", 0.9, 0.55, 0.0, 0.45], "metro": ["metro", 0.9, 0.18, 0.0, 0.55], "lino": ["lino", 0.0, 0.38, 0.0, 0.45], "panneaux": ["panneaux", 0.0, 0.5, 0.0, 0.4], "chrome": ["", 0.0, 0.2, 0.9, 0.5, Color(0.78, 0.79, 0.81)],
	"beton_sol": ["beton_sol", 0.9, 0.30, 0.0, 0.5, Color(0.80, 0.82, 0.85)], "acier": ["", 0.0, 0.42, 0.55, 0.5, Color(0.17, 0.18, 0.20)], "acier_b": ["", 0.0, 0.26, 0.85, 0.5, Color(0.72, 0.74, 0.77)], "enduit": ["platre", 0.5, 0.9, 0.0, 0.3, Color(0.76, 0.78, 0.80)], "graphite": ["beton", 0.7, 0.7, 0.0, 0.35, Color(0.42, 0.44, 0.48)], "noyer": ["bois", 0.6, 0.8, 0.0, 0.5, Color(0.40, 0.42, 0.42)], "dalle_mur": ["beton", 1.0, 0.75, 0.0, 0.35, Color(0.86, 0.90, 0.95)],
	# les très gros coups : banque, étage du casino, raffinerie, repaires des bandes
	"creme": ["platre", 0.4, 0.85, 0.0, 0.3, Color(0.95, 0.92, 0.84)], "bleu_s": ["platre", 0.4, 0.8, 0.0, 0.3, Color(0.30, 0.38, 0.50)], "blanc_s": ["platre", 0.4, 0.8, 0.0, 0.3, Color(0.95, 0.96, 0.97)], "nuitp": ["platre", 0.4, 0.75, 0.0, 0.35, Color(0.36, 0.35, 0.37)], "vert_s": ["platre", 0.4, 0.8, 0.0, 0.3, Color(0.40, 0.50, 0.44)],
	"or": ["", 0.0, 0.28, 0.9, 0.6, Color(0.86, 0.62, 0.22)], "jeton_r": ["", 0.0, 0.35, 0.0, 0.5, Color(0.66, 0.08, 0.09)], "jeton_b": ["", 0.0, 0.35, 0.0, 0.5, Color(0.08, 0.20, 0.60)], "jeton_n": ["", 0.0, 0.35, 0.0, 0.5, Color(0.07, 0.07, 0.08)],
	# le musée, le train postal, le yacht
	"vert_m": ["platre", 0.4, 0.88, 0.0, 0.25, Color(0.36, 0.48, 0.44)], "rouge_m": ["platre", 0.4, 0.88, 0.0, 0.25, Color(0.59, 0.25, 0.25)], "blanc_m": ["marbre", 0.0, 0.4, 0.0, 0.45, Color(0.98, 0.97, 0.96)],
	"livree": ["", 0.0, 0.24, 0.1, 0.55, Color(0.17, 0.35, 0.31)], "livree2": ["", 0.0, 0.3, 0.6, 0.5, Color(0.80, 0.74, 0.58)], "lambris_w": ["boiserie", 0.8, 0.8, 0.0, 0.5], "paroi_w": ["platre", 0.2, 0.7, 0.0, 0.3, Color(0.87, 0.84, 0.76)], "ballast": ["beton", 1.0, 0.95, 0.0, 0.2, Color(0.68, 0.66, 0.63)],
	"coque": ["", 0.0, 0.14, 0.0, 0.6, Color(0.86, 0.86, 0.87)], "blanc_y": ["", 0.0, 0.2, 0.0, 0.55, Color(0.87, 0.87, 0.86)], "bleu_y": ["", 0.0, 0.15, 0.0, 0.6, Color(0.12, 0.19, 0.30)], "teck": ["parquet", 0.6, 0.6, 0.0, 0.4, Color(1.0, 0.95, 0.86)], "paroi_y": ["platre", 0.2, 0.7, 0.0, 0.3, Color(0.93, 0.91, 0.87)], "noyer_y": ["bois", 0.5, 0.55, 0.0, 0.5, Color(0.76, 0.66, 0.60)],
	"ens_galerie": ["ens_galerie", 0.0, 0.5, 0.0, 0.4], "ens_train": ["ens_train", 0.0, 0.5, 0.0, 0.4], "ens_yacht": ["ens_yacht", 0.0, 0.3, 0.0, 0.5],
	"facade": ["", 0.0, 0.34, 0.0, 0.5], "store_t": ["", 0.0, 0.8, 0.0, 0.3], "platre_t": ["platre", 0.5, 0.9, 0.0, 0.3], "papier_t": ["papier_peint", 0.0, 0.85, 0.0, 0.3], "lambris_t": ["lambris", 0.9, 0.5, 0.0, 0.45],   # leur teinte vient du lieu (Carte.d.teintes)
}
const RELIEFS := ["beton", "beton_sol", "blinde", "boiserie", "brique", "metal", "pierre", "rideau", "bois", "cuir", "platre", "moquette", "tapis", "coffre_sol", "asphalte", "parquet", "carrelage", "rideau_fer", "brique_claire", "damier", "tomettes", "metro", "lambris"]
const RUGO := ["marbre", "granit", "bois", "boiserie", "cuir", "coffre_sol", "asphalte", "laiton"]
const LUMINEUX := {"lampe": Color(3.4, 3.1, 2.7), "globe": Color(4.6, 3.0, 1.5), "ecrans": Color(1.5, 1.5, 1.5), "neon": Color(2.4, 2.4, 2.4), "ens_bijou": Color(1.35, 1.3, 1.2), "feu": Color(4.2, 1.7, 0.5)}
var env: Environment
var soleil: DirectionalLight3D
var objets := {}       # nom -> Array de [Mesh, Transform3D]
var dirs: Array = []
var lieu := "banque"
func _init(l := "banque") -> void: lieu = l
static var blanc: ImageTexture

func _ready() -> void:
	if not blanc:
		var i := Image.create(4, 4, false, Image.FORMAT_RGB8); i.fill(Color.WHITE); blanc = ImageTexture.create_from_image(i)
	var t := Time.get_ticks_msec()
	for f in [_ciel, _banque, _lumieres, _objets, _meubles, _vitres, _dehors, _caches]: f.call(); print("décor ", f.get_method(), " ", Time.get_ticks_msec() - t, " ms")
	Reglages.appliquer(env, soleil, get_viewport())

## les murs pleins cachent ce qu'il y a derrière : rien de caché n'est envoyé à la carte graphique
func _caches() -> void:
	var P := PackedVector3Array(); var I := PackedInt32Array(); var L: Array = Carte.d.boxes.filter(func(b): return b.t == "mur" and b.m not in ["verre", "grille"])
	for f in Carte.d.floors + Carte.d.ceils: L.append({"x0": f.x0, "x1": f.x1, "z0": f.z0, "z1": f.z1, "y0": f.y - (0.3 if f in Carte.d.floors else 0.0), "y1": f.y + (0.0 if f in Carte.d.floors else 0.3)})
	for b in L:
		var t := Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0); if t[t.min_axis_index()] < 0.08 or t.x * t.y + t.y * t.z + t.x * t.z < 2.0: continue
		var a := Vector3(b.x0, b.y0, b.z0) + Vector3.ONE * 0.03; var c := Vector3(b.x1, b.y1, b.z1) - Vector3.ONE * 0.03; var n := P.size()
		for k in 8: P.append(Vector3(c.x if k & 1 else a.x, c.y if k & 2 else a.y, c.z if k & 4 else a.z))
		for q in [0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 4, 1, 5, 4, 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5]: I.append(n + q)
	var o := ArrayOccluder3D.new(); o.set_arrays(P, I); var i := OccluderInstance3D.new(); i.occluder = o; add_child(i)
func _dehors() -> void: if lieu != "planque": add_child(Rue.new(self))
func _tex(n: String) -> Texture2D:
	return load("res://assets/tex/%s.webp" % n)

func _banque() -> void:
	var s: Node3D = load("res://assets/decor/%s.glb" % lieu).instantiate(); s.name = "Bati"; add_child(s)
	var lum := []; var deja := {}
	if lieu != "banque": lum = [load("res://assets/decor/%s_lum.webp" % lieu)]; dirs = [load("res://assets/decor/%s_dir.webp" % lieu)]
	else: lum = [load("res://assets/decor/lum0.webp"), load("res://assets/decor/lum1.webp")]; dirs = [load("res://assets/decor/dir0.webp"), load("res://assets/decor/dir1.webp")]
	for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var g := 1 if mi.name.begins_with("g1") else 0
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; mi.layers = 1
		if mi.name == "ombres": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; var o := StandardMaterial3D.new(); o.cull_mode = BaseMaterial3D.CULL_DISABLED; mi.set_surface_override_material(0, o); continue
		if lieu == "banque": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # une seule maquette simplifiée fait toutes les ombres
		for k in mi.mesh.get_surface_count():
			var n: String = mi.mesh.surface_get_material(k).resource_name.get_slice(".", 0)
			if n in LUMINEUX or n.begins_with("ens_") or n == "neon_t":
				var l := StandardMaterial3D.new(); l.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; l.albedo_color = LUMINEUX.get(n, Color(1.15, 1.15, 1.15)); mi.set_surface_override_material(k, l)
				if n == "globe": var sh := ShaderMaterial.new(); sh.shader = preload("res://shaders/devanture.gdshader"); sh.set_shader_parameter("clair", Vector3(1.0, 0.652, 0.326)); mi.set_surface_override_material(k, sh)
				if n == "neon_t": var q: Array = Carte.d.get("teintes", {}).get("neon_t", [1.0, 0.86, 0.62]); l.albedo_color = Color(q[0] * 2.6 + 0.3, q[1] * 2.6 + 0.3, q[2] * 2.6 + 0.3)
				if n == "ecrans" or n.begins_with("ens_"): l.albedo_texture = _tex(n)
				continue
			if n == "verre_perle":
				var c := StandardMaterial3D.new(); c.albedo_color = Color(0.95, 0.93, 0.9); c.metallic = 1.0; c.roughness = 0.06; c.emission_enabled = true; c.emission = Color(1, 0.8, 0.55); c.emission_energy_multiplier = 0.35; mi.set_surface_override_material(k, c); continue
			if not deja.has([n, g]): deja[[n, g]] = matiere(n, lum[g], dirs[g])
			mi.set_surface_override_material(k, deja[[n, g]])

func matiere(n: String, lum: Texture2D, dir: Texture2D) -> ShaderMaterial:
	var q: Array = M.get(n, M["platre"]); var m := ShaderMaterial.new(); m.shader = load("res://shaders/decor2f.gdshader" if n in ["feuille", "vert", "etendard"] else "res://shaders/decor.gdshader")
	m.set_shader_parameter("matiere", _tex(q[0]) if q[0] else blanc)
	# une image de relief (nom_n) ou de rugosité (nom_r) posée dans assets/tex est prise toute seule, sans rien changer ici
	var re: bool = q[0] in RELIEFS; if not re and q[0] and ResourceLoader.exists("res://assets/tex/%s_n.webp" % q[0]): re = true; q = q.duplicate(); q[1] = 0.8
	if q[1] > 0.0 and re: m.set_shader_parameter("relief", _tex(q[0] + "_n")); m.set_shader_parameter("relief_k", q[1])
	m.set_shader_parameter("rugo", _tex(q[0] + "_r") if q[0] in RUGO or q[0] and ResourceLoader.exists("res://assets/tex/%s_r.webp" % q[0]) else blanc)
	m.set_shader_parameter("lumiere", lum); m.set_shader_parameter("direction", dir); m.set_shader_parameter("rugosite", q[2]); m.set_shader_parameter("metal", q[3]); m.set_shader_parameter("brillant", q[4])
	if q.size() > 5: m.set_shader_parameter("teinte", q[5])
	var te: Dictionary = Carte.d.get("teintes", {})
	if te.has(n): m.set_shader_parameter("teinte", Color(te[n][0], te[n][1], te[n][2]))
	if n == "brique" and lieu != "banque": m.set_shader_parameter("echelle", 1.8)   # une brique : 22 cm
	if n == "immeuble": m.set_shader_parameter("fenetres", 0.5)
	if n in ["asphalte", "pierre", "granit", "bande", "buis"] : m.set_shader_parameter("ciel", Vector3(0.20, 0.27, 0.46)); m.set_shader_parameter("dehors", 20.0 if lieu == "banque" else 0.24)   # dehors, la lueur du ciel
	if n in ["feuille", "buis"]: m.set_shader_parameter("translucide", 0.35)
	return m

func _ciel() -> void:
	env = Environment.new(); var ciel := Sky.new(); var p := ProceduralSkyMaterial.new()
	p.sky_top_color = Color(0.13, 0.22, 0.45); p.sky_horizon_color = Color(1.0, 0.56, 0.30); p.sky_curve = 0.13; p.ground_horizon_color = Color(0.9, 0.5, 0.3); p.ground_bottom_color = Color(0.1, 0.09, 0.1); p.sun_angle_max = 12; p.sun_curve = 0.08
	ciel.sky_material = p; env.background_mode = Environment.BG_SKY; env.sky = ciel; env.background_energy_multiplier = 1.1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.55, 0.6, 0.75); env.ambient_light_energy = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.25; env.tonemap_white = 8.0
	env.ssao_enabled = true; env.ssao_radius = 0.7; env.ssao_intensity = 2.4; env.ssao_light_affect = 0.25
	env.ssr_enabled = true; env.ssr_max_steps = 72; env.ssr_fade_in = 0.1; env.ssr_fade_out = 1.6; env.ssr_depth_tolerance = 0.25
	env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.3; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.011; env.volumetric_fog_albedo = Color(0.95, 0.9, 0.85); env.volumetric_fog_anisotropy = 0.55; env.volumetric_fog_length = 48; env.volumetric_fog_ambient_inject = 0.0; env.volumetric_fog_sky_affect = 0.0
	env.adjustment_enabled = true; env.adjustment_contrast = 1.08; env.adjustment_saturation = 1.08
	if lieu == "planque": env.volumetric_fog_density = 0.016; env.tonemap_exposure = 1.32; env.background_energy_multiplier = 0.05
	elif lieu != "banque": env.volumetric_fog_density = 0.006
	var w := WorldEnvironment.new(); w.environment = env; add_child(w); Reglages.flouter(w)

func _lumieres() -> void:
	soleil = DirectionalLight3D.new(); soleil.light_color = Color(1, 0.70, 0.42).linear_to_srgb(); soleil.light_energy = 2.9; soleil.shadow_enabled = true; soleil.light_angular_distance = 0.6; soleil.directional_shadow_max_distance = 60; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; soleil.shadow_bias = 0.04; soleil.light_volumetric_fog_energy = 2.2
	if lieu != "banque": soleil.set_meta("petit", true); soleil.shadow_normal_bias = 0.2; soleil.directional_shadow_max_distance = 45
	add_child(soleil); soleil.look_at_from_position(Vector3.ZERO, Vector3(0.42, -0.46, -0.80))
	# les lampes du plafond éclairent en direct tout ce qui bouge ; sur le décor, leur lumière est déjà calculée
	for l in Carte.d.lamps:
		var o := OmniLight3D.new(); o.light_cull_mask = 2 | 4; o.position = Vector3(l.x, l.y - 0.4, l.z); o.light_color = Color(l.c[0], l.c[1], l.c[2]).linear_to_srgb(); o.omni_range = 13.0 if l.y > 8 else 7.5; o.light_energy = clampf(l.e * (0.016 if l.y > 8 else 0.02), 0.4, 5.0); o.omni_attenuation = 1.1; o.light_volumetric_fog_energy = 0.5; o.light_specular = 0.7; o.distance_fade_enabled = true; o.distance_fade_begin = 26; o.distance_fade_length = 8; add_child(o)
		if l.y < 8 and maxf(l.c[0], l.c[2]) > 2.2 * l.c[1]: o.light_color = o.light_color.lerp(Color(1, 0.9, 0.8), 0.45); o.light_energy *= 0.35; o.omni_range = 4.0   # une enseigne colorée : un reflet, pas un visage tout rouge
	soleil.visible = lieu != "planque" and not "--sans-soleil" in OS.get_cmdline_user_args()
	var de: Dictionary = Carte.d.get("deco", {}); var nz: Array = de.get("neon", [])
	if lieu != "planque" and lieu != "banque":
		for x in [-3.2, 3.2]:   # lampes sous le store, ou reflet des néons
			var o := OmniLight3D.new(); o.position = Vector3(x, 2.6, 2.3); o.light_color = Color(nz[0], nz[1], nz[2]) if nz else Color(1, 0.8, 0.58); o.omni_range = 7.5; o.light_energy = 1.7 if nz else 3.2; o.omni_attenuation = 0.9; o.light_specular = 0.12; add_child(o)
	if lieu != "banque":
		# de gros volumes invisibles arrêtent le soleil : les toits et les immeubles voisins
		var om := []
		for q in Carte.d.ceils: om.append([Vector3(q.x1 - q.x0 + 0.6, 5, q.z1 - q.z0 + 0.3), Vector3((q.x0 + q.x1) / 2, q.y + 2.62, (q.z0 + q.z1) / 2 - (0.15 if q.z1 > -1 else 0.0))])
		for q in Carte.d.boxes: if q.x1 - q.x0 > 6 and q.z1 - q.z0 > 6 and q.y1 - q.y0 > 3: om.append([Vector3(q.x1 - q.x0, 9, q.z1 - q.z0 - 0.3), Vector3((q.x0 + q.x1) / 2, 4.5, (q.z0 + q.z1) / 2 - 0.15)])
		for b in om:
			var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = b[0]; m.mesh = bm; m.position = b[1]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(m)
		_sondes(); return
	# la rue : réverbères et lueur du ciel pour les voitures, la police et les passants
	for x in [-21.0, -9.5, 9.5, 21.0]:
		for z in [25.6, 54.0]: var o := OmniLight3D.new(); o.light_cull_mask = 2 | 4; o.position = Vector3(x, 3.7, z); o.light_color = Color(1, 0.68, 0.36).linear_to_srgb(); o.omni_range = 15; o.light_energy = 3.2; o.omni_attenuation = 1.0; o.light_volumetric_fog_energy = 0.4; o.distance_fade_enabled = true; o.distance_fade_begin = 45; o.distance_fade_length = 15; add_child(o)
	for q in [[-13.0, 0.0], [13.0, 0.0], [0.0, 6.0], [-34.0, 2.0], [34.0, 2.0]]:   # la lueur du ciel sur les gens et les voitures de la place
		var o := OmniLight3D.new(); o.light_cull_mask = 2 | 4; o.position = Vector3(q[0], 8.5, 41 + q[1]); o.light_color = Color(0.66, 0.72, 1.0); o.omni_range = 22; o.omni_attenuation = 0.35; o.light_energy = 0.75; o.light_specular = 0.2; o.light_volumetric_fog_energy = 0; add_child(o)
	var rue := ReflectionProbe.new(); rue.size = Vector3(110, 24, 60); rue.position = Vector3(0, 11.5, 51); rue.interior = false; rue.cull_mask = 1; rue.max_distance = 120; rue.update_mode = ReflectionProbe.UPDATE_ONCE; rue.reflection_mask = 2 | 4; rue.origin_offset = Vector3(0, -8.5, -12); rue.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rue.ambient_color = Color(0.56, 0.62, 0.85); rue.ambient_color_energy = 1.25; rue.blend_distance = 1.0; add_child(rue)
	_sondes()
func _sondes() -> void:
	# reflets : une sonde par salle pour le décor, une pour ce qui bouge (avec la lumière ambiante de la salle)
	for z in Carte.zones:
		if z.n in ["Galerie", "Couloir du quai"]: continue
		var h: float = z.get("h", 9.0 if z.n == "Hall" else 4.3)
		for mob in [false, true]:
			var s := ReflectionProbe.new(); s.size = Vector3(z.x1 - z.x0 + 0.6, h + 0.4, z.z1 - z.z0 + 0.6); s.position = Vector3((z.x0 + z.x1) / 2, z.y + h / 2, (z.z0 + z.z1) / 2); s.box_projection = not mob; s.interior = true; s.cull_mask = 1; s.update_mode = ReflectionProbe.UPDATE_ONCE; s.max_distance = 60; s.intensity = 1.0; s.blend_distance = 0.6
			s.origin_offset = Vector3(0, 1.7 - h / 2, 0) if z.n != "Hall" else Vector3(0, -2.6, 2.5)
			s.reflection_mask = 2 | 4 if mob else 1; s.ambient_mode = ReflectionProbe.AMBIENT_ENVIRONMENT if mob else ReflectionProbe.AMBIENT_DISABLED
			if mob: s.interior = true; s.ambient_mode = ReflectionProbe.AMBIENT_COLOR; s.ambient_color = {"hall": Color(1, 0.86, 0.7), "coffre": Color(0.75, 0.85, 1), "tunnel": Color(1, 0.65, 0.35), "secu": Color(0.6, 0.8, 1), "planque": Color(1, 0.74, 0.5), "garage": Color(0.8, 0.86, 1), "ruelle": Color(0.7, 0.6, 0.75)}.get(z.l, Color(1, 0.9, 0.78)); s.ambient_color_energy = 0.34
			add_child(s)

# ───── objets de Blender
func _objets() -> void:
	var s: Node3D = load("res://assets/decor/objets.glb").instantiate()
	for c in s.get_children(): objets[str(c.name)] = [[(c as MeshInstance3D).mesh, Transform3D.IDENTITY]] if c is MeshInstance3D else []
	s.free()
	for f in ["armes", "juxta"]:
		s = load("res://assets/decor/%s.glb" % f).instantiate()
		for c in s.get_children(): if c is MeshInstance3D: objets[str(c.name)] = [[(c as MeshInstance3D).mesh, Transform3D.IDENTITY]]
		s.free()
	if lieu != "banque":
		for f in ["lieux", "commerces"]:
			s = load("res://assets/decor/%s.glb" % f).instantiate()
			for c in s.get_children(): if c is MeshInstance3D: objets["l_" + str(c.name)] = [[(c as MeshInstance3D).mesh, Transform3D.IDENTITY]]
			s.free()
		return
	_modeles(["baie", "pc", "chaise", "armoire", "casiers", "caisse", "police", "ambulance", "suv"])
func _modeles(noms: Array) -> void:
	for n: String in noms:
		if n.begins_with("m:"): objets[n] = [[Materiel.mesh(n.substr(2)), Transform3D.IDENTITY]]; continue
		if Precieux.A.has(n): objets[n] = [[Precieux.mesh(n), Transform3D.IDENTITY]]; continue
		var g: Node3D = load("res://assets/meubles/%s.glb" % n).instantiate(); objets[n] = []
		for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
			var t := mi.transform; var p := mi.get_parent()
			while p and p != g: t = (p as Node3D).transform * t; p = p.get_parent()
			objets[n].append([mi.mesh, t])
		g.free()

const Tenues_ := ["cagoule1", "cagoule2", "cagoule3", "cagoule4", "cagoule5", "citrouille", "clown1", "clown2", "clown3", "clown4", "cochon", "crane", "diable", "fantome", "gaz", "hockey", "lapin", "loup", "lutin", "lutteur1", "lutteur2", "lutteur3", "lutteur4", "moto", "neige", "ours", "panda", "papier1", "papier2", "papier3", "papier4", "perenoel", "porc3", "porc4", "porc5", "renard", "renne", "soudeur"]
func _masques() -> void:
	var s: Node = load("res://assets/decor/masques.glb").instantiate()
	for c in s.get_children(): if c is MeshInstance3D: objets[str(c.name)] = [[(c as MeshInstance3D).mesh, Transform3D.IDENTITY]]
	s.free()
func objet(n: String, couche := 2) -> Node3D:
	var o := Node3D.new(); o.name = n
	if not objets.has(n) and Tenues_.has(n): _masques()
	if n.begins_with("m:"): objets[n] = [[Materiel.mesh(n.substr(2)), Transform3D.IDENTITY]]
	if not objets.has(n): _modeles([n])
	for q in objets[n]:
		var m := MeshInstance3D.new(); m.mesh = q[0]; m.transform = q[1]; m.layers = couche; o.add_child(m)
	return o

func poser(n: String, x: float, y: float, z: float, r := 0.0) -> Node3D:
	var o := objet(n); o.position = Vector3(x, y, z); o.rotation.y = r; add_child(o); return o

const POSE := {"baie": [1.0, 1.0, 0.0], "pc": [0.55, 0.18, 0.0], "chaise": [1.0, 0.0, PI], "armoire": [1.1, 0.0, 0.0], "casiers": [1.0, 0.0, PI / 2], "caisse": [0.28, 0.0, PI], "bureau": [1.0, 0.0, 0.0], "congelateur": [0.82, 0.0, 0.0], "vestiaire": [1.0, 0.0, 0.0]}
func _meubles() -> void:
	for p in Carte.d.props:
		var q: Array = POSE.get(p.k, [1.0, 0.0, 0.0]); var o := poser(p.k, p.x, p.y + q[1], p.z, p.r + q[2]); o.scale = Vector3.ONE * q[0]

func _vitres() -> void:
	var v := StandardMaterial3D.new(); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.albedo_color = Color(0.7, 0.82, 0.86, 0.10); v.roughness = 0.04; v.metallic_specular = 0.8; v.cull_mode = BaseMaterial3D.CULL_DISABLED
	var g := StandardMaterial3D.new(); g.albedo_color = Color(0.55, 0.57, 0.62); g.metallic = 1.0; g.roughness = 0.3
	var bar: Array[Transform3D] = []
	for b in Carte.d.boxes:
		var t := Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0); var c := Vector3(b.x0 + b.x1, b.y0 + b.y1, b.z0 + b.z1) / 2
		if b.m == "verre":
			var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = t; bm.material = v; m.mesh = bm; m.position = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.layers = 1; add_child(m)
		elif b.m == "grille":
			var n := maxi(1, roundi(maxf(t.x, t.z) / 0.13)); var ex := t.x > t.z
			for i in n + 1: bar.append(Transform3D(Basis.from_scale(Vector3(0.03, t.y, 0.03)), Vector3(b.x0 + t.x * i / n if ex else c.x, c.y, c.z if ex else b.z0 + t.z * i / n)))
			for y in [b.y0 + 0.1, c.y, b.y1 - 0.1]: bar.append(Transform3D(Basis.from_scale(Vector3(maxf(0.05, t.x), 0.05, maxf(0.05, t.z))), Vector3(c.x, y, c.z)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var bx := BoxMesh.new(); bx.material = g; mm.mesh = bx; mm.instance_count = bar.size()
	for i in bar.size(): mm.set_instance_transform(i, bar[i])
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.layers = 2; add_child(mmi)
