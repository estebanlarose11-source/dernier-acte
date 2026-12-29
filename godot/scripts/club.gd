class_name Club extends Piece
const INVITEE := preload("res://scripts/invitee_meshy.gd")
const DISTRIBUTION := preload("res://scripts/distribution_nuit.gd")
var _invites_meshy := DISTRIBUTION.disponibles()
## Une boîte de nuit (neon, velvet) ou une soirée techno (hangar, port, casse) : entrée, bar, piste, carré VIP, cabine, foule qui danse, videurs, lumières calées sur la musique.
## Que le décor et les gens. Ce qu'on y fait (vendre, boire, danser, payer le DJ, la descente) est dans nuit.gd.
var genre := "neon"
var tech := false
var site := ""
var W := 22.0
var L := 26.0
var H := 4.8
var pts := {}
var foule: Array = []          # {n, p, r, danse, role, clip, veut, a: où il va, t}
var pj := Vector3(0, 0, -3.0)  # le milieu de la piste
var rp := 4.8                  # sa demi-largeur
var piste: OmniLight3D
var rayons: Array = []         # projecteurs qui balaient
var lasers: Array = []
var neons: Array = []          # lampes de couleur
var tubes: Array = []          # tubes blancs qui claquent (techno)
var leds: Array = []           # surfaces animées
var bpm := 122.0
var temps := 0.0               # en temps de musique
var fete := 0.0                # le DJ fait monter la salle, en secondes
var fuite := false             # tout le monde sort
var t := 0.0
const COUL := {"fosse": [Color(1.0, 0.22, 0.14), Color(1.0, 0.72, 0.42)], "neon": [Color(1.0, 0.10, 0.58), Color(0.08, 0.62, 1.0)], "velvet": [Color(1.0, 0.16, 0.20), Color(1.0, 0.60, 0.20)], "techno": [Color(0.30, 1.0, 0.45), Color(0.62, 0.30, 1.0)], "port": [Color(0.10, 0.75, 1.0), Color(1.0, 0.35, 0.10)], "casse": [Color(1.0, 0.42, 0.08), Color(1.0, 0.08, 0.35)], "hotel": [Color(1.0, 0.78, 0.55), Color(0.55, 0.35, 0.95)], "rubis": [Color(1.0, 0.10, 0.22), Color(1.0, 0.62, 0.30)]}
const GENS := ["Female_Adult_01", "Male_Adult_05", "Female_Adult_04", "Male_Adult_13", "Female_Adult_08", "Sports_Male_02", "Female_Adult_11", "Male_Adult_01", "Female_Adult_15", "Male_Adult_18", "Business_Female_03", "Male_Adult_04", "Female_Adult_09", "Business_Male_02", "Female_Adult_13", "Male_Adult_10"]
const CHIC := ["Business_Female_03", "Business_Male_02", "Female_Adult_05", "Business_Male_05", "Business_Female_04", "Female_Adult_11", "Business_Male_07", "Female_Adult_08", "Male_Adult_05", "Female_Adult_01"]
var C: Array
var noir: StandardMaterial3D
var chrome: StandardMaterial3D

func _init(g0: String, s0 := "hangar") -> void:
	super._init(); Maison.charger(); genre = g0; tech = g0 == "techno"; site = s0 if tech else ""; C = COUL[site if site in COUL else genre]; bpm = BPM.techno if tech else BPM.club; o = Vector3(0, -600, 0); position = o; g.seed = hash(g0 + site)
	env.ambient_light_energy = 1.35; env.ambient_light_color = C[1].lerp(Color(0.62, 0.58, 0.72), 0.65); env.tonemap_exposure = 1.45; env.fog_enabled = true; env.fog_density = 0.006; env.fog_light_color = C[1] * 0.10; env.glow_intensity = 0.55; env.ssao_intensity = 1.8
	noir = mat("", Color(0.045, 0.045, 0.052), 1, 0.45); chrome = mat("", Color(0.75, 0.76, 0.80), 1, 0.22, 0.9)
	if tech: W = 26.0; L = 36.0; H = 8.0; pj = Vector3(0, 0, -7.0); rp = 6.5; _rave()
	else: _boite()
	if not (get_script() as Script).get_global_name() == "Nocturne": semer_tout()
	finir(); _lumieres()
const BPM := {"club": 122.0, "techno": 138.0}

# ───── les murs et les meubles
func _boite() -> void:
	var chic := genre == "velvet"; var mm := mat("boiserie", Color(0.62, 0.36, 0.34), 0.4, 0.45) if chic else mat("brique", Color(0.62, 0.56, 0.66), 0.4); var sol := mat("parquet", Color(0.42, 0.27, 0.20), 0.45, 0.22) if chic else mat("", Color(0.10, 0.10, 0.13), 1, 0.22); var lat := mat("laiton", Color(0.95, 0.78, 0.5), 0.6, 0.25, 1.0) if chic else chrome; var cuir := mat("cuir", Color(0.62, 0.10, 0.14) if chic else Color(0.32, 0.12, 0.42), 1.2, 0.5)
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), sol); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), noir)
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), mm, true)
	pts = {"entree": Vector3(0, 0, L / 2 - 1.8), "sortie": Vector3(0, 0, L / 2 - 0.6), "bar": Vector3(-W / 2 + 2.5, 0, 0.6), "vip": Vector3(W / 2 - 5.4, 0, -2.4), "dj": Vector3(0, 0, -L / 2 + 4.9), "vestiaire": Vector3(-3.6, 0, 9.6), "issue": Vector3(0, 0, L / 2 - 0.6)}
	b(Vector3(0, 1.1, L / 2 - 0.13), Vector3(1.9, 2.3, 0.06), mat("", Color(0.16, 0.16, 0.18), 1, 0.4, 0.5)); b(Vector3(0, 2.5, L / 2 - 0.15), Vector3(0.8, 0.24, 0.05), lum(Color(0.1, 1.0, 0.35), 2.0))
	# l'entrée : vestiaire à gauche, canapé et enseigne à droite, puis la salle derrière l'ouverture
	for s in [-1.0, 1.0]: b(Vector3(s * (W / 4 + 0.95), H / 2, 7.6), Vector3(W / 2 - 1.9, H, 0.18), mm, true); b(Vector3(s * 1.86, H / 2 - 0.4, 7.6), Vector3(0.04, H - 0.8, 0.06), lum(C[0 if s < 0 else 1], 1.6))
	b(Vector3(0, H - 0.6, 7.6), Vector3(3.8, 1.2, 0.18), mm)
	b(Vector3(-5.4, 0.55, 9.4), Vector3(0.6, 1.1, 3.4), noir, true); b(Vector3(-5.4, 1.12, 9.4), Vector3(0.75, 0.05, 3.5), lat); b(Vector3(-5.08, 0.25, 9.4), Vector3(0.02, 0.05, 3.4), lum(C[0], 2.5)); b(Vector3(-W / 2 + 1.6, 1.75, 9.4), Vector3(0.05, 0.05, 4.4), lat)
	for i in 13: var c := [Color(0.10, 0.10, 0.12), Color(0.24, 0.20, 0.16), Color(0.30, 0.10, 0.12), Color(0.14, 0.18, 0.28)][i % 4] as Color; b(Vector3(-W / 2 + 1.6, 1.22, 7.9 + i * 0.27 - 0.1), Vector3(0.42, 0.95, 0.13), mat("", c, 1, 0.95))
	_salon(Vector3(W / 2 - 0.72, 0, 10.0), chic, 0); texte(Vector3(W / 2 - 0.13, 2.5, 10.0), -PI / 2, "Le Velvet" if chic else "NÉON", 1.1, C[0].lightened(0.25)); texte(Vector3(-5.05, 0.72, 9.4), PI / 2, "VESTIAIRE", 0.26, Color(0.95, 0.9, 0.8))
	# la cabine, le mur d'images et le son
	b(Vector3(0, 0.45, -L / 2 + 2.0), Vector3(5.2, 0.9, 3.4), noir, true); b(Vector3(0, 1.38, -L / 2 + 3.3), Vector3(3.4, 0.96, 0.7), noir, true); b(Vector3(0, 0.90, -L / 2 + 3.72), Vector3(5.2, 0.05, 0.03), lum(C[1], 3.0)); _platines(Vector3(0, 1.88, -L / 2 + 3.3))
	_led(Vector3(0, 1.38, -L / 2 + 3.67), Vector2(3.3, 0.86), 0.0, 1, Vector2(56, 14), 1.5); _led(Vector3(0, 2.85, -L / 2 + 0.14), Vector2(9.6, 3.5), 0.0, 1, Vector2(96, 36), 1.7); mur(Vector3(0, 1.5, -L / 2 + 0.6), Vector3(W, 3, 1.2))
	for s in [-1.0, 1.0]: for i in 3: _enceinte(Vector3(s * 5.9, 0.62 + i * 1.24, -L / 2 + 1.0))
	# le bar : comptoir éclairé, bouteilles sur verre lumineux, tabourets
	var x := -W / 2 + 1.7; var bo := mat("bois", Color(0.42, 0.26, 0.18), 0.6, 0.4) if chic else mat("", Color(0.09, 0.09, 0.12), 1, 0.3); b(Vector3(x, 0.55, 0.6), Vector3(0.7, 1.1, 8.6), bo, true); b(Vector3(x + 0.03, 1.12, 0.6), Vector3(0.88, 0.05, 8.8), lat); b(Vector3(x + 0.37, 0.98, 0.6), Vector3(0.02, 0.05, 8.5), lum(C[0], 3.0)); b(Vector3(x + 0.37, 0.14, 0.6), Vector3(0.02, 0.05, 8.5), lum(C[0], 3.0)); mur(Vector3(-W / 2 + 0.7, 1, 0.6), Vector3(1.3, 2, 8.6))
	for i in 9: b(Vector3(x + 0.36, 0.56, -3.1 + i * 0.93), Vector3(0.03, 0.66, 0.05), lat)
	b(Vector3(-W / 2 + 0.13, 2.05, 0.6), Vector3(0.05, 2.1, 7.8), lum(C[1].lerp(Color.WHITE, 0.35) * 0.55, 0.9)); for y in 3:
		b(Vector3(-W / 2 + 0.32, 1.28 + y * 0.62, 0.6), Vector3(0.36, 0.035, 7.8), lat)
		_bouteilles(Vector3(-W / 2 + 0.32, 1.30 + y * 0.62, -3.1), Vector3(0, 0, 0.172), 44)
	for k in 7: _objet("m:bar_chair_round_01", Vector3(x + 0.98, 0, -3.0 + k * 1.2), PI / 2 + 0.3 * ((k * 5) % 3 - 1), Color(1.5, 0.35, 0.4) if chic else Color(0.5, 0.5, 0.62), false)
	for k in 4: _verres(Vector3(x - 0.05, 1.145, -2.4 + k * 1.9), k)
	for k in 5: var z := -2.8 + k * 1.7; cyl(Vector3(x, 3.1, z), 0.16, 0.24, lat, Basis.IDENTITY, 0.05); cyl(Vector3(x, 3.95, z), 0.01, 1.5, noir); cyl(Vector3(x, 3.0, z), 0.07, 0.07, lum(Color(1.0, 0.75, 0.42), 4.0))
	# le carré VIP : une marche, un cordon, trois canapés en alcôve
	var tapis := mat("tapis", Color(0.85, 0.32, 0.34) if chic else Color(0.52, 0.38, 0.72), 0.4); b(Vector3(W / 2 - 2.6, 0.08, -3.2), Vector3(5.0, 0.16, 9.0), tapis); b(Vector3(W / 2 - 5.1, 0.10, -3.2), Vector3(0.03, 0.05, 9.0), lum(C[1], 2.6))
	for i in 3:
		var z := -6.1 + i * 2.9; _salon(Vector3(W / 2 - 0.72, 0.16, z), chic, i + 1); _seau(Vector3(W / 2 - 2.12, 0.16 + _haut("coffee_table_round_01"), z), chrome)
		if i < 2: b(Vector3(W / 2 - 1.1, 0.75, z + 1.45), Vector3(2.0, 1.2, 0.10), mat("rideau", Color(0.75, 0.10, 0.14), 0.6) if chic else noir, true); b(Vector3(W / 2 - 1.1, 1.37, z + 1.45), Vector3(2.0, 0.04, 0.12), lum(C[0], 2.2))
	for i in [0, 1, 2, 3, 4, 6]: var z: float = -7.6 + i * 1.45; cyl(Vector3(W / 2 - 5.0, 0.5, z), 0.03, 1.0, lat); cyl(Vector3(W / 2 - 5.0, 0.02, z), 0.15, 0.03, lat); cyl(Vector3(W / 2 - 5.0, 1.02, z), 0.05, 0.05, lat); if i < 4: _cordon(Vector3(W / 2 - 5.0, 0.93, z), 1.45)
	mur(Vector3(W / 2 - 5.0, 0.6, -5.4), Vector3(0.12, 1.2, 5.8)); texte(Vector3(W / 2 - 0.13, 3.1, -3.2), -PI / 2, "VIP", 0.9, C[1].lightened(0.2))
	# mange-debout, colonnes, rampe de projecteurs
	for q in [Vector3(-3.4, 0, 4.9), Vector3(3.4, 0, 4.9), Vector3(-6.4, 0, 5.8), Vector3(6.9, 0, 5.4), Vector3(-6.7, 0, -6.6)]: _haute(q, lat)
	for q in [Vector2(-5.5, 2.4), Vector2(5.5, 2.4), Vector2(-5.5, -8.4), Vector2(5.5, -8.4)]: b(Vector3(q.x, H / 2, q.y), Vector3(0.46, H, 0.46), mm if chic else noir, true); for s in [-1.0, 1.0]: b(Vector3(q.x + s * 0.235, H / 2, q.y), Vector3(0.02, H, 0.06), lum(C[0 if s < 0 else 1], 2.4)); b(Vector3(q.x, H / 2, q.y + s * 0.235), Vector3(0.06, H, 0.02), lum(C[1 if s < 0 else 0], 2.4))
	_pont(-6.6, H - 0.45, 10.4); _pont(0.6, H - 0.45, 10.4)
	if chic:
		for i in 8: b(Vector3((-1.0 if i % 2 else 1.0) * (W / 2 - 0.16), 2.3, [-10.6, 4.3, 5.6, 6.8][i / 2]), Vector3(0.08, 4.4, 0.9), mat("rideau", Color(0.80, 0.09, 0.13), 0.5))
		for q in [Vector3(0, 0, 4.9), Vector3(0, 0, 10.4), Vector3(8.4, 0, 5.4)]: _lustre(Vector3(q.x, H - 1.15, q.z), lat)
	var pi := _led(Vector3(pj.x, 0.012, pj.z), Vector2(rp * 2, rp * 2), 0.0, 0, Vector2(8, 8), 1.9); pi.rotation = Vector3(-PI / 2, 0, 0); var pl := _led(Vector3(pj.x, H - 0.02, pj.z), Vector2(8.6, 8.6), 0.0, 2, Vector2(8, 8), 2.6); pl.rotation = Vector3(PI / 2, 0, 0)
	for s in [-1.0, 1.0]: b(Vector3(pj.x + s * (rp + 0.06), 0.02, pj.z), Vector3(0.12, 0.05, rp * 2 + 0.24), lat); b(Vector3(pj.x, 0.02, pj.z + s * (rp + 0.06)), Vector3(rp * 2 + 0.24, 0.05, 0.12), lat)
	var bs := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 0.42; sp.height = 0.84; sp.radial_segments = 28; sp.rings = 16; bs.mesh = sp; var am := StandardMaterial3D.new(); am.metallic = 1.0; am.roughness = 0.12; am.albedo_color = Color(0.95, 0.95, 1.0); am.emission_enabled = true; am.emission = Color(0.5, 0.5, 0.6); am.emission_energy_multiplier = 0.25; bs.material_override = am; bs.position = Vector3(pj.x, H - 0.95, pj.z); add_child(bs); cyl(Vector3(pj.x, H - 0.3, pj.z), 0.015, 0.6, chrome)
	_peupler()

## une fête sauvage : le mur de son, les tubes qui claquent, des palettes pour bar. Le lieu change tout autour.
func _rave() -> void:
	var beton := mat("beton", Color(0.66, 0.66, 0.70), 0.25); var pal := mat("bois", Color(0.78, 0.64, 0.44), 0.7)
	b(Vector3(0, -0.05, 0), Vector3(W + 30, 0.1, L + 30), mat("asphalte", Color(0.72, 0.70, 0.70), 0.3, 0.75) if site != "hangar" else mat("beton_sol", Color(0.66, 0.66, 0.70), 0.22, 0.42)); pts = {"entree": Vector3(0, 0, L / 2 - 1.8), "sortie": Vector3(0, 0, L / 2 - 0.6), "issue": Vector3(W / 2 - 0.8, 0, -4.0), "bar": Vector3(-W / 2 + 3.6, 0, 3.0), "vip": Vector3(W / 2 - 4.6, 0, 6.5), "dj": Vector3(0, 0, -L / 2 + 5.6), "vestiaire": Vector3(0, 0, 99)}
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: mur(Vector3(q[0], 3, q[1]), Vector3(q[2], 6, q[3]))
	match site:
		"hangar":
			for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), beton)
			b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), mat("metal", Color(0.22, 0.22, 0.24), 0.3, 0.6)); for i in 6: var z := -L / 2 + 3.0 + i * 6.0; b(Vector3(0, H - 0.4, z), Vector3(W, 0.4, 0.2), noir); for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.25), H / 2, z), Vector3(0.35, H, 0.35), mat("metal", Color(0.45, 0.35, 0.25), 0.5, 0.6))
			for q in [[1, 6.0, -15.0], [-1, 6.0, -15.0]]: pose("conteneur%d" % (1 if q[0] > 0 else 2), Vector3(q[0] * (W / 2 - 1.5), 0, q[2] + 7.0))
			# les murs : un trait de lumière sur chaque poteau, une ligne tout du long, des lampes d'usine au-dessus de l'entrée
			for i in 6: for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.44), 3.3, -L / 2 + 3.0 + i * 6.0), Vector3(0.03, 5.4, 0.06), lum(C[0 if s < 0 else 1], 3.0))
			for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.12), 5.9, 0), Vector3(0.05, 0.05, L - 1.0), lum(C[1 if s < 0 else 0], 2.4))
			for q in [Vector3(-7.6, 3.0, 14.2), Vector3(7.8, 3.0, 14.4), Vector3(0, 3.6, 11.6)]: pose("m:hanging_industrial_lamp", q, 0, 1, false); cyl(q + Vector3(0, (H - q.y) / 2 + 0.2, 0), 0.008, H - q.y, noir); lampe(q - Vector3.UP * 0.35, Color(1.0, 0.72, 0.44), 3.4, 7.0)
			var tg := StandardMaterial3D.new(); tg.albedo_texture = load("res://assets/ville/tex/tags.webp"); tg.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tg.roughness = 0.75; tg.cull_mode = BaseMaterial3D.CULL_BACK      # tags à la bombe : tools/art/tags.py
			for q in [[Vector3(-6.4, 3.1, L / 2 - 0.115), PI, 8.4], [Vector3(W / 2 - 0.115, 3.0, 6.0), -PI / 2, 5.4], [Vector3(-W / 2 + 0.115, 3.1, 12.0), PI / 2, 5.4]]: var qd := QuadMesh.new(); qd.size = Vector2(q[2], q[2] / 2.0); var im := MeshInstance3D.new(); im.mesh = qd; im.material_override = tg; im.position = q[0]; im.rotation.y = q[1]; im.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(im)
			# à gauche en entrant : de vieux canapés récupérés, une caisse pour table, le baby-foot ; à droite : fûts, caisses, sacs
			pose("m:chester", Vector3(-W / 2 + 1.1, 0, 14.4), PI / 2); pose("m:chester", Vector3(-8.6, 0, 16.6), PI); pose("m:old_military_crate", Vector3(-9.4, 0, 14.4), PI / 2); pose("m:babyfoot", Vector3(-5.6, 0, 14.6), 0.2)
			for q in [["Barrel_01", 11.9, 13.2, 0.3], ["barrel_03", 11.9, 14.1, 1.1], ["Barrel_01", 11.2, 13.7, 2.0], ["wooden_crate_01", 11.7, 15.6, 0.2], ["wooden_crate_02", 10.7, 16.5, 0.9], ["trashbag", 9.7, 16.9, 0.4], ["trashbag", 9.1, 17.0, 1.9], ["plastic_crate_01", 8.2, 14.0, 0.5], ["plastic_crate_01", 7.3, 14.9, 1.4], ["metal_trash_can", 3.2, 17.1, 0.0]]: pose("m:" + q[0], Vector3(q[1], 0, q[2]), q[3])
		"port":   # une cour entre les conteneurs empilés, sous les étoiles
			for i in 3: for y in 2: for s in [-1.0, 1.0]: pose("conteneur%d" % ((i + y * 2 + int(s > 0)) % 4), Vector3(s * (W / 2 + 0.6), y * 2.6, -14.0 + i * 12.4 + y * 0.6), 0, 1, false)
			for i in 3: for y in 2: pose("conteneur%d" % ((i * 3 + y) % 4), Vector3(-10.5 + i * 10.6, y * 2.6, -L / 2 - 1.4), PI / 2, 1, false); if i != 1: pose("conteneur%d" % ((i + y + 1) % 4), Vector3(-9.6 + i * 9.6, y * 2.6, L / 2 + 1.4), PI / 2, 1, false)
		"casse":  # au milieu des épaves
			var M := ["clio", "205", "golf", "logan", "twingo", "e46"]; var R := [Color(0.35, 0.16, 0.08), Color(0.20, 0.22, 0.24), Color(0.42, 0.38, 0.30), Color(0.14, 0.24, 0.30)]
			for i in 11: for s in [-1.0, 1.0]: for y in (3 if i % 3 != 1 else 2): _epave(M[(i * 3 + y + int(s > 0)) % 6], Vector3(s * (W / 2 + 0.6 + 0.25 * ((i + y) % 2)), y * 1.22, -15.8 + i * 3.1), PI / 2 + 0.12 * ((i + y) % 3 - 1) + (PI if y % 2 else 0.0), R[(i + y) % 4], y)
			for i in 6: for y in 2: _epave(M[(i + y) % 6], Vector3(-11.0 + i * 4.6, y * 1.25, -L / 2 - 1.2), PI / 2 * (1 if i % 2 else -1), R[(i * 2 + y) % 4], y); if abs(-11.0 + i * 4.6) > 3.4: _epave(M[(i + y + 2) % 6], Vector3(-11.0 + i * 4.6, y * 1.25, L / 2 + 1.2), PI / 2, R[(i + y) % 4], y)
	if site != "hangar":
		env.background_color = Color(0.016, 0.024, 0.055); env.fog_density = 0.004; env.fog_light_color = Color(0.02, 0.03, 0.06); env.fog_sky_affect = 0.0; env.ambient_light_color = Color(0.46, 0.54, 0.78); env.ambient_light_energy = 0.75; _etoiles(); b(Vector3(0, 1.4, L / 2 + 0.1), Vector3(3.2, 2.8, 0.06), mat("metal", Color(0.4, 0.42, 0.45), 0.6, 0.5))
		for q in [Vector3(-9.4, 0, 12.4), Vector3(9.6, 0, 13.0), Vector3(9.8, 0, -1.6)]: cyl(q + Vector3(0, 0.45, 0), 0.30, 0.9, mat("metal", Color(0.42, 0.22, 0.14), 0.8, 0.8)); cyl(q + Vector3(0, 0.92, 0), 0.26, 0.06, lum(Color(1.0, 0.42, 0.10), 6.0)); mur(q + Vector3.UP * 0.5, Vector3(0.6, 1, 0.6)); lampe(q + Vector3(0, 1.4, 0), Color(1.0, 0.50, 0.18), 3.2, 7.0); _flamme(q + Vector3(0, 0.9, 0))
	else: b(Vector3(0, 1.3, L / 2 - 0.13), Vector3(2.6, 2.6, 0.06), mat("metal", Color(0.4, 0.42, 0.45), 0.6, 0.5))
	for q in [[pts.sortie, 0.0], [pts.issue, -PI / 2]]: var dv := Vector3(0, 2.95, 0.3) if q[1] == 0.0 else Vector3(0.6, 2.75, 0); b(q[0] + dv, Vector3(0.9, 0.26, 0.05) if q[1] == 0.0 else Vector3(0.05, 0.26, 0.9), lum(Color(0.1, 1.0, 0.35), 2.2))
	b(pts.issue + Vector3(0.66, 1.15, 0), Vector3(0.06, 2.3, 1.3), mat("", Color(0.55, 0.12, 0.10), 1, 0.5, 0.3))
	# la scène et le mur de son
	b(Vector3(0, 0.6, -L / 2 + 2.6), Vector3(8.4, 1.2, 4.2), noir, true); b(Vector3(0, 1.7, -L / 2 + 4.1), Vector3(3.6, 1.0, 0.8), noir, true); _platines(Vector3(0, 2.22, -L / 2 + 4.1)); b(Vector3(0, 1.18, -L / 2 + 4.72), Vector3(8.4, 0.06, 0.03), lum(C[0], 3.0))
	_led(Vector3(0, 1.7, -L / 2 + 4.52), Vector2(3.5, 0.9), 0.0, 1, Vector2(56, 14), 1.6); _led(Vector3(0, 4.3, -L / 2 + 0.35), Vector2(8.6, 3.8), 0.0, 1, Vector2(72, 32), 1.6)
	for s in [-1.0, 1.0]: for k in 3: for i in 4: _enceinte(Vector3(s * (5.4 + k * 1.32), 0.62 + i * 1.24, -L / 2 + 2.2), i < 2)
	_pont(-L / 2 + 5.2, 6.3, 15.0); _pont(pj.z + 3.0, 6.3, 15.0)
	for q in [-L / 2 + 5.2, pj.z + 3.0]: for s in [-1.0, 1.0]: b(Vector3(s * 7.6, 3.15, q), Vector3(0.28, 6.3, 0.28), chrome, true)
	# les tubes blancs, plantés tout autour de la foule
	for i in 5: for s in [-1.0, 1.0]: var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.07, 2.6, 0.07); m.mesh = bm; var a := StandardMaterial3D.new(); a.albedo_color = Color.BLACK; a.emission_enabled = true; a.emission = Color(0.85, 0.93, 1.0); m.material_override = a; m.position = Vector3(s * (8.6 + 0.2 * (i % 2)), 1.75, -12.0 + i * 3.6); add_child(m); tubes.append(a); b(m.position - Vector3(0, 1.55, 0), Vector3(0.3, 0.4, 0.3), noir, true)
	# le bar en palettes, les fûts, le coin où l'on souffle
	var x := -W / 2 + 2.4; for i in 4: for y in 7: b(Vector3(x, 0.08 + y * 0.145, 0.4 + i * 1.75), Vector3(0.9, 0.03 if y % 2 else 0.09, 1.6), pal)
	mur(Vector3(x, 0.6, 3.0), Vector3(0.9, 1.2, 7.0)); b(Vector3(x, 1.10, 3.0), Vector3(1.05, 0.05, 7.1), pal); b(Vector3(x + 0.54, 1.04, 3.0), Vector3(0.02, 0.05, 7.0), lum(C[1], 3.0)); for i in 5: cyl(Vector3(-W / 2 + 0.85, 0.42, 0.4 + i * 1.3), 0.26, 0.8, chrome)
	for i in 11: cyl(Vector3(x - 0.15 + 0.12 * (i % 3), 1.21, -0.1 + i * 0.6), 0.032, 0.16, mat("", [Color(0.85, 0.25, 0.10), Color(0.15, 0.5, 0.9), Color(0.9, 0.85, 0.7)][i % 3], 1, 0.2))
	for i in 3: var z := 4.4 + i * 2.7; for y in 3: b(Vector3(W / 2 - 1.3, 0.07 + y * 0.14, z), Vector3(1.0, 0.10, 2.0), pal); b(Vector3(W / 2 - 1.3, 0.48, z), Vector3(1.0, 0.14, 2.0), mat("tapis", [Color(0.7, 0.3, 0.3), Color(0.3, 0.42, 0.62), Color(0.62, 0.52, 0.28)][i], 0.6)); b(Vector3(W / 2 - 0.75, 0.85, z), Vector3(0.14, 0.75, 2.0), pal); mur(Vector3(W / 2 - 1.2, 0.4, z), Vector3(1.0, 0.8, 2.0)); _haute(Vector3(W / 2 - 2.7, 0, z), chrome, 0.45)
	for q in [Vector3(-3.6, 0, 6.0), Vector3(3.2, 0, 7.4), Vector3(-5.0, 0, 10.8)]: _haute(q, chrome)
	_peupler()

func _etoiles() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(0.16, 0.16); var a := _add(Color(0.85, 0.9, 1.0), 0.8); a.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; q.material = a; mm.mesh = q; mm.instance_count = 260
	for i in 260: var an := g.randf() * TAU; var h := 0.12 + 0.88 * g.randf(); mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * g.randf_range(0.5, 1.4)), Vector3(cos(an) * sqrt(1.0 - h * h), h, sin(an) * sqrt(1.0 - h * h)) * 70.0))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; add_child(n)
func _canape(p: Vector3, r: float, l: float, m: Material) -> void:   # dossier capitonné ; r : vers où l'on regarde quand on y est assis
	var B := Basis(Vector3.UP, r); b(p + B * Vector3(0, 0.24, 0.05), B_(Vector3(l, 0.24, 0.75), r), m, true); for i in maxi(1, roundi(l / 0.8)): var n := maxi(1, roundi(l / 0.8)); mou(p + B * Vector3((i + 0.5) * l / n - l / 2, 0.40, 0.10), Vector3(l / n + 0.01, 0.20, 0.74), m, r, 0.005)
	b(p + B * Vector3(0, 0.62, -0.38), B_(Vector3(l, 1.05, 0.22), r), m); for s in [-1.0, 1.0]: b(p + B * Vector3(s * (l / 2 + 0.08), 0.38, 0), B_(Vector3(0.18, 0.62, 0.9), r), m)
	for i in int(l / 0.38): mou(p + B * Vector3(-l / 2 + 0.19 + i * 0.38, 0.72, -0.24), Vector3(0.39, 0.72, 0.17), m, r, 0.002)
# ───── les vrais objets : meubles, bouteilles, rideaux, projecteurs (clubs, casino, fosse)
func _anneau(c: Vector3, r: float, e: float, m: Material) -> void:
	b(c, Vector3.ONE * 0.0001, m); var t0 := TorusMesh.new(); t0.inner_radius = r - e; t0.outer_radius = r + e; t0.rings = 40; t0.ring_segments = 6; (lots[m] as SurfaceTool).append_from(t0, 0, Transform3D(Basis.IDENTITY, c))
func _objet(n: String, p: Vector3, r := 0.0, c := Color.WHITE, plein := true, e := 1.0) -> MeshInstance3D: var i := pose(n, p, r, e, plein); Materiel.teindre(i, c); return i
func _bouteilles(a: Vector3, d: Vector3, n: int) -> void: flacons(a, d, n)
func _verres(p: Vector3, i: int) -> void:   # ce qui traîne sur une table
	var V := ["verre_w", "verre_m", "verre_c", "verre_h"]; for v in 2: var n: String = V[(i + v) % 4]; var a := i * 1.7 + v * 2.6; semis[n] = semis.get(n, []) + [Transform3D(Basis.IDENTITY, p + Vector3(cos(a) * 0.24, 0, sin(a) * 0.24))]
## un seau à champagne plein de glace
func _seau(p: Vector3, m: Material) -> void:
	cyl(p + Vector3(0, 0.10, 0), 0.085, 0.20, m, Basis.IDENTITY, 0.115); _anneau(p + Vector3(0, 0.205, 0), 0.115, 0.007, m); cyl(p + Vector3(0, 0.195, 0), 0.105, 0.01, mat("", Color(0.75, 0.85, 0.95), 1, 0.15)); for i in 7: b(p + Vector3(cos(i * 2.4) * 0.06, 0.205, sin(i * 2.4) * 0.06), Vector3(0.035, 0.03, 0.035), mat("", Color(0.80, 0.90, 1.0), 1, 0.06), false, i)
	semis["champagne"] = semis.get("champagne", []) + [Transform3D(Basis(Vector3(0.6, 0, 0.8), 0.32), p + Vector3(0, 0.05, 0))]
func _barre(p: Vector3, h: float, m: Material) -> void:   # la barre de scène, vissée au sol et au plafond
	cyl(p + Vector3(0, h / 2, 0), 0.024, h, m); for y in [0.02, h - 0.02]: cyl(p + Vector3(0, y, 0), 0.11, 0.035, m)
## le velours : le creux des plis est presque noir, la crête accroche la lumière
func _velouter(m: StandardMaterial3D, c: Color) -> void:
	var d := Gradient.new(); d.offsets = PackedFloat32Array([0.0, 0.45, 0.85, 1.0]); d.colors = PackedColorArray([c.darkened(0.88), c.darkened(0.55), c.lightened(0.02), c.lightened(0.16)]); var x := GradientTexture2D.new(); x.gradient = d; x.width = 128; x.height = 4
	m.albedo_color = Color.WHITE; m.albedo_texture = x; m.uv1_triplanar = false; m.uv1_world_triplanar = false; m.uv1_scale = Vector3.ONE; m.normal_enabled = false; m.roughness_texture = null; m.roughness = 0.85; m.metallic_specular = 0.2; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.texture_repeat = false
## un rideau de velours aux vrais plis
func _drape(c: Vector3, l: float, h: float, r: float, m: Material) -> void:
	b(c, Vector3.ONE * 0.0001, m); var n := int(l / 0.045); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for i in n + 1:
		var x := (float(i) / n - 0.5) * l; var z := sin(x * 15.0) * 0.055 + sin(x * 6.1 + 1.0) * 0.025; var pe := cos(x * 15.0) * 0.825 + cos(x * 6.1 + 1.0) * 0.15
		for y in [-0.5, 0.5]: V.append(Vector3(x, y * h, z)); N.append(Vector3(-pe, 0, 1).normalized()); U.append(Vector2(0.5 + z / 0.17, y))
		if i < n: var a := i * 2; I.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	(lots[m] as SurfaceTool).append_from(me, 0, Transform3D(Basis(Vector3.UP, r), c))
func _tabouret(p: Vector3, r: float, m: Material, me: Material) -> void:   # assise ronde capitonnée, petit dossier, pied évasé
	var B := Basis(Vector3.UP, r); cyl(p + Vector3(0, 0.75, 0), 0.20, 0.11, m, Basis.IDENTITY, 0.185); cyl(p + Vector3(0, 0.685, 0), 0.205, 0.025, me); cyl(p + Vector3(0, 0.36, 0), 0.026, 0.66, me); cyl(p + Vector3(0, 0.03, 0), 0.21, 0.05, me, Basis.IDENTITY, 0.03); _anneau(p + Vector3(0, 0.30, 0), 0.15, 0.010, me); for k in 5: var a := (k - 2) * 0.42; b(p + B * Vector3(sin(a) * 0.20, 0.92, -cos(a) * 0.20), Vector3(0.095, 0.26, 0.045), m, false, r - a)
func _applique(p: Vector3, s: float, m: Material, l: Material) -> void: b(p, Vector3(0.05, 0.42, 0.12), m); cyl(p + Vector3(-s * 0.09, 0, 0), 0.045, 0.36, l); for y in [-0.19, 0.19]: cyl(p + Vector3(-s * 0.09, y, 0), 0.056, 0.03, m)
func _pot(p: Vector3, m: Material, me: Material) -> void: cyl(p + Vector3(0, 0.27, 0), 0.20, 0.54, m, Basis.IDENTITY, 0.29); _anneau(p + Vector3(0, 0.53, 0), 0.285, 0.012, me); cyl(p + Vector3(0, 0.52, 0), 0.27, 0.02, mat("", Color(0.10, 0.07, 0.05), 1, 1.0)); _objet("m:pachira_aquatica_01", p + Vector3(0, 0.52, 0), p.x, Color(0.9, 1.0, 0.9), false, 1.25); mur(p + Vector3(0, 0.5, 0), Vector3(0.55, 1.0, 0.55))
func _lyre(p: Vector3, i: int) -> void: var q := pose("m:lyre", p, i * 0.7, 0.72, false); q.rotation = Vector3(PI, i * 0.7, 0)
static func B_(t: Vector3, r: float) -> Vector3: return t if absf(sin(r)) < 0.5 else Vector3(t.z, t.y, t.x)
func _table(p: Vector3, ray: float, h: float, m: Material) -> void: cyl(p + Vector3(0, h, 0), ray, 0.03, m); cyl(p + Vector3(0, h / 2, 0), 0.04, h, m); cyl(p + Vector3(0, 0.01, 0), ray * 0.6, 0.02, m); mur(p + Vector3(0, h / 2, 0), Vector3(ray * 1.3, h, ray * 1.3))
func _haute(p: Vector3, m: Material, h := 1.10) -> void:
	_table(p, 0.34, h, m); _anneau(p + Vector3(0, h, 0), 0.34, 0.014, chrome); _anneau(p + Vector3(0, 0.28, 0), 0.17, 0.011, chrome); _verres(p + Vector3(0, h + 0.016, 0), int(absf(p.x) * 7.0))
	cyl(p + Vector3(0, h + 0.05, 0), 0.036, 0.07, mat("", Color(0.9, 0.5, 0.25, 1.0), 1, 0.08), Basis.IDENTITY, 0.044); cyl(p + Vector3(0, h + 0.088, 0), 0.028, 0.008, lum(Color(1.0, 0.62, 0.28), 4.0))
## un canapé Chesterfield et sa table ronde
func _salon(p: Vector3, chic: bool, i: int) -> void:
	_objet("m:chester", p, -PI / 2, Color(2.6, 0.5, 0.55) if chic else [Color(0.55, 0.6, 1.3), Color(1.2, 0.5, 1.1), Color(0.5, 0.9, 1.2), Color(0.55, 0.6, 1.3)][i], true, 1.08)
	var q := p + Vector3(-1.40, 0, 0); _objet("m:coffee_table_round_01", q, i * 0.9, Color(0.30, 0.28, 0.32)); _verres(q + Vector3(0, _haut("coffee_table_round_01"), 0), i)
static func _haut(n: String) -> float: var a := Materiel.mesh(n).get_aabb(); return a.end.y
func _cordon(p: Vector3, l: float) -> void: for i in 6: var u := (i + 0.5) / 6.0; b(p + Vector3(0, -0.26 * (1.0 - pow(2.0 * u - 1.0, 2.0)), l * u), Vector3(0.045, 0.045, l / 6.0 + 0.03), mat("", Color(0.55, 0.03, 0.07), 1, 0.9))
func _platines(p: Vector3) -> void:
	for s in [-1.0, 1.0]: b(p + Vector3(s * 0.62, 0.03, 0), Vector3(0.52, 0.06, 0.44), mat("", Color(0.22, 0.22, 0.25), 1, 0.3, 0.6)); cyl(p + Vector3(s * 0.62, 0.075, 0), 0.17, 0.03, lum(C[0 if s < 0 else 1], 2.2)); cyl(p + Vector3(s * 0.62, 0.095, 0), 0.13, 0.02, noir)
	b(p + Vector3(0, 0.04, 0), Vector3(0.40, 0.08, 0.44), mat("", Color(0.16, 0.16, 0.18), 1, 0.3, 0.5)); for i in 5: b(p + Vector3(-0.14 + i * 0.07, 0.09, 0.06), Vector3(0.02, 0.02, 0.05), lum([Color(0.2, 1, 0.4), Color(1, 0.7, 0.2)][i % 2], 3.0))
	b(p + Vector3(1.15, 0.15, -0.05), Vector3(0.36, 0.24, 0.03), lum(Color(0.35, 0.5, 0.75), 1.2))
func _enceinte(c: Vector3, plein := true) -> void:
	b(c, Vector3(1.24, 1.2, 1.0), noir, plein); var gr := mat("", Color(0.15, 0.15, 0.165), 1, 0.55, 0.3); for q in [[-0.17, 0.42], [0.40, 0.13]]: cyl(c + Vector3(0, q[0], 0.505), q[1], 0.03, gr, Basis(Vector3.RIGHT, PI / 2)); cyl(c + Vector3(0, q[0], 0.515), q[1] * 0.42, 0.05, mat("", Color(0.30, 0.30, 0.33), 1, 0.35, 0.5), Basis(Vector3.RIGHT, PI / 2), q[1] * 0.15)
func _pont(z: float, y: float, l: float) -> void:   # une poutre en treillis
	for q in [Vector2(-0.14, -0.14), Vector2(0.14, -0.14), Vector2(-0.14, 0.14), Vector2(0.14, 0.14)]: b(Vector3(0, y + q.y, z + q.x), Vector3(l, 0.035, 0.035), chrome)
	for i in int(l / 0.42): for s in [-0.14, 0.14]: b(Vector3(-l / 2 + 0.21 + i * 0.42, y, z + s), Vector3(0.022, 0.30, 0.022), chrome)
func _lustre(p: Vector3, m: Material) -> void:
	cyl(p + Vector3(0, 0.6, 0), 0.015, 1.1, m); for k in 2: for i in (12 if k == 0 else 7): var a := i * TAU / (12 if k == 0 else 7); var r := 0.55 if k == 0 else 0.30; var q := p + Vector3(cos(a) * r, -0.22 * k, sin(a) * r); cyl(q, 0.018, 0.12, m); cyl(q + Vector3(0, 0.09, 0), 0.022, 0.06, lum(Color(1.0, 0.72, 0.38), 5.0)); cyl(q - Vector3(0, 0.14, 0), 0.02, 0.15, lum(Color(1.0, 0.85, 0.65), 0.8), Basis.IDENTITY, 0.004)
	lampe(p - Vector3(0, 0.3, 0), Color(1.0, 0.72, 0.42), 2.6, 8.0)
func _epave(m: String, p: Vector3, r: float, c: Color, y: int) -> void:
	var M := Auto.modeles(m); var i := MeshInstance3D.new(); i.mesh = M.caisse; var l := c.darkened(0.35).srgb_to_linear(); i.set_instance_shader_parameter("peinture", Vector4(l.r, l.g, l.b, 1.0)); i.set_instance_shader_parameter("sale", 1.0); i.position = p - Vector3(0, 0.22, 0); i.rotation = Vector3(0.05 * ((y + int(p.z)) % 3 - 1), r, 0.04 * (int(p.z) % 2)); add_child(i)
func _flamme(p: Vector3) -> void:
	if Effets.la(): Effets.boucle("feu", self, p + Vector3.UP * 0.02, Vector3.UP, 0.5); return
	for i in 3: var m := MeshInstance3D.new(); var q := CylinderMesh.new(); q.bottom_radius = 0.17 - i * 0.04; q.top_radius = 0.0; q.height = 0.55 + i * 0.12; q.radial_segments = 8; m.mesh = q; m.material_override = _add(Color(1.0, 0.40 + i * 0.16, 0.08 + i * 0.08), 0.55); m.position = p + Vector3(0.05 * (i - 1), 0.28, 0.04 * i); add_child(m); m.set_meta("feu", i); _feux.append(m)
var _feux: Array = []
static func _add(c: Color, a: float) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = Color(c, a); m.disable_fog = true; return m
func _led(p: Vector3, tt: Vector2, r: float, genre_: int, gr: Vector2, f: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = tt; m.mesh = q; var a := ShaderMaterial.new(); a.shader = load("res://shaders/led.gdshader"); a.set_shader_parameter("genre", genre_); a.set_shader_parameter("ca", C[0]); a.set_shader_parameter("cb", C[1]); a.set_shader_parameter("grille", gr); a.set_shader_parameter("force", f); m.material_override = a; m.position = p; m.rotation.y = r; add_child(m); leds.append(a); return m

# ───── les lumières
func _lumieres() -> void:
	var n := 8 if Reglages.v.q > 0 else 4
	for i in n:   # des projecteurs qui balaient, avec leur faisceau dans la fumée
		var l := SpotLight3D.new(); l.light_color = C[i % 2]; l.light_energy = 14.0; l.spot_range = 15; l.spot_angle = 15; l.position = Vector3(-4.6 + (i % 4) * 3.07, (H if not tech else 6.3) - 0.62, (-6.6 if i < 4 else 0.6) if not tech else (-L / 2 + 5.2 if i < 4 else pj.z + 3.0)); if tech: l.position.x *= 1.35
		add_child(l); rayons.append(l); var fa := MeshInstance3D.new(); var co := CylinderMesh.new(); co.top_radius = 0.05; co.bottom_radius = 1.5; co.height = 6.4; co.radial_segments = 20; co.rings = 1; co.cap_top = false; co.cap_bottom = false; fa.mesh = co; var am := ShaderMaterial.new(); am.shader = _faisceau(); fa.material_override = am; fa.rotation.x = PI / 2; fa.position.z = -3.2; l.add_child(fa)
	var nl := 14 if Reglages.v.q > 0 else 8; var ml := [_add(C[0].lightened(0.15), 0.5), _add(C[1].lightened(0.15), 0.5)]
	for i in nl:   # les lasers, en éventail depuis la cabine
		var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.014, 0.014, 26.0); bm.material = ml[i % 2]; m.mesh = bm; var pv := Node3D.new(); pv.position = Vector3((-1.0 if i < nl / 2 else 1.0) * (3.6 if tech else 2.3), 3.3 if not tech else 5.6, -L / 2 + (1.0 if not tech else 4.9)); m.position.z = 13.0; pv.add_child(m); add_child(pv); lasers.append(pv)
	# des lampes de couleur en hauteur sur les côtés, une lumière claire sur les visages
	for s in [-1.0, 1.0]: for k in 3: var l := lampe(Vector3(s * (W / 2 - 2.4), (H if not tech else 6.0) - 1.0, -L / 2 + 4.5 + k * (L - 9.0) / 2.0), C[0 if s < 0 else 1].lerp(Color.WHITE, 0.12), (7.0 if site == "hangar" else 3.6) if tech else 4.5, 13.0 if tech else 10.0); l.light_specular = 0.15; neons.append(l)
	piste = lampe(Vector3(pj.x, (H if not tech else 6.0) - 1.3, pj.z + 1.0), C[0], 6.0, 13.0); piste.light_specular = 0.2
	var cl := Color(1.0, 0.80, 0.66); lampe(Vector3(pj.x, 3.6, pj.z + rp + 1.0), cl, 2.6 if not tech else 3.4, 10.0).light_specular = 0.1; lampe(pts.bar + Vector3(-0.2, 2.7, 0), cl, 3.4, 8.0).light_specular = 0.2; lampe(pts.vip + Vector3(2.0, 2.6, -0.8), C[1].lerp(cl, 0.6), 3.2, 8.0).light_specular = 0.1; lampe(Vector3(0, 3.0, L / 2 - 2.8), cl, 2.8, 9.0).light_specular = 0.1; lampe(Vector3(0, 3.4, -L / 2 + 4.4), C[1].lerp(Color.WHITE, 0.5), 2.0, 5.0)
## un faisceau de lumière dans la fumée : net près du projecteur, il se perd vers le bas et sur les bords
static var _f: Shader
static func _faisceau() -> Shader:
	if _f == null: _f = Shader.new(); _f.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; instance uniform vec4 teinte : source_color = vec4(1.0); void fragment(){ float b = pow(abs(dot(normalize(NORMAL), VIEW)), 2.2); float h = clamp(1.0 - UV.y * 2.0, 0.0, 1.0); ALBEDO = teinte.rgb; ALPHA = b * mix(0.02, 0.30, h * h) * teinte.a; }"
	return _f

# ───── les gens
var _qui := 0
func _peupler() -> void: pass   # fait à l'entrée dans l'arbre : les gestes se calculent sur un personnage posé dans le monde
func _ready() -> void:
	Danse.preparer(self); var dense := 1.0 if Reglages.v.q > 0 else 0.6; var P := []; var n := int((34 if tech else 22) * dense); var essais := 0
	while P.size() < n and essais < 900:   # la piste : serrés, mais chacun sa place
		essais += 1; var p := pj + Vector3(g.randf_range(-rp + 0.4, rp - 0.4), 0, g.randf_range(-rp + 0.5, rp - 0.4)); if tech: p = Vector3(g.randf_range(-5.2, 5.2), 0, pj.z + g.randf_range(-3.6, 6.6))
		if P.any(func(z): return z.distance_to(p) < 0.92): continue
		P.append(p); _personne(DISTRIBUTION.piste(_mod(), genre, P.size(), _invites_meshy), p, PI + g.randf_range(-0.6, 0.6) if g.randf() < (0.85 if tech else 0.55) else g.randf() * TAU, "danse", Danse.DANSES[g.randi() % Danse.DANSES.size()])
	var tb := [Vector3(-3.4, 0, 4.9), Vector3(3.4, 0, 4.9), Vector3(-6.4, 0, 5.8), Vector3(6.9, 0, 5.4), Vector3(-6.7, 0, -6.6)] if not tech else [Vector3(-3.6, 0, 6.0), Vector3(3.2, 0, 7.4), Vector3(-5.0, 0, 10.8)]
	for i in tb.size(): for k in (3 if i % 2 == 0 and dense > 0.9 else 2): var a := k * TAU / 3.0 + i * 1.3; _personne(_mod(), tb[i] + Vector3(cos(a), 0, sin(a)) * 0.78, atan2(-cos(a), -sin(a)), "table", "verre")
	for k in (3 if dense > 0.9 else 2): _personne(_mod(), pts.bar + Vector3(-0.05 if not tech else 0.1, 0, [-2.2, 1.0, 3.0][k]), -PI / 2 + [0.3, -0.5, 0.2][k], "bar", "verre")
	if not tech:
		for q in [[-6.6, "canape"], [-5.5, "canape2"], [-3.7, "canape2"], [-2.7, "canape"], [0.1, "canape"]]: _personne(CHIC[_qui % CHIC.size()], Vector3(W / 2 - 0.72, 0.16, q[0]), -PI / 2, "vip", q[1])
		_personne("Female_Adult_09", Vector3(-6.2, 0, 9.4), PI / 2, "vestiaire", ""); _personne("Security_Male_01", Vector3(2.5, 0, 6.9), PI, "videur", ""); _personne("Business_Male_03", Vector3(W / 2 - 5.5, 0, 0.9), -PI / 2, "videur", "")
		_personne("Business_Male_06", Vector3(-5.6, 0, 3.5), PI / 2, "ronde", ""); _personne("Female_Adult_05", Vector3(-W / 2 + 0.95, 0, -0.4), PI / 2, "barman", ""); _personne("Male_Adult_08", Vector3(-W / 2 + 0.95, 0, 2.3), PI / 2, "barman", "")
		ronde = [Vector3(-5.9, 0, 3.5), Vector3(5.2, 0, 3.6), Vector3(0.2, 0, 3.3), Vector3(-6.1, 0, 3.4), Vector3(-6.2, 0, -5.4), Vector3(-6.2, 0, -8.9), Vector3(0, 0, -8.5), Vector3(-6.2, 0, -8.9)]
	else:
		for i in 3: _personne(_mod(), Vector3(W / 2 - 1.35, 0.10, 4.2 + i * 2.7), -PI / 2, "assis", "canape" if i % 2 else "canape2")
		if site == "hangar" and dense > 0.9:
			for q in [[-6.45, 14.3, PI / 2], [-4.75, 14.9, -PI / 2], [7.0, 12.9, 0.6], [8.3, 12.7, -0.7]]: _personne(_mod(), Vector3(q[0], 0, q[1]), q[2], "table", "verre")
			_personne(_mod(), Vector3(-W / 2 + 1.15, 0.0, 14.0), PI / 2, "assis", "canape")
		_personne("Security_Male_01", Vector3(2.2, 0, L / 2 - 1.6), PI, "videur", ""); _personne("Male_Adult_18", Vector3(-8.0, 0, 12.0), PI, "ronde", ""); _personne("Male_Adult_04", Vector3(-W / 2 + 1.5, 0, 2.6), PI / 2, "barman", "")
		ronde = [Vector3(-7.8, 0, 11.5), Vector3(-7.8, 0, 1.2), Vector3(-1.0, 0, 2.6), Vector3(7.4, 0, 1.4), Vector3(7.6, 0, 11.0), Vector3(0, 0, 12.6)]
	for k in (4 if dense > 0.9 else 2): _personne(_mod(), Vector3(-1.2 + k * 0.8, 0, 4.2 + k * 1.2) if not tech else Vector3(-2.0 + k * 1.4, 0, 9.0 + k), g.randf() * TAU, "va", "")
	_personne("Meshy_Male_Dj" if tech else ("Female_Adult_02" if genre == "neon" else "Male_Adult_13"), Vector3(0, 0.9 if not tech else 1.2, -L / 2 + (2.45 if not tech else 3.2)), 0.0, "dj", "dj")
	for q in foule: if q.role in ["danse", "table", "bar"] and g.randf() < 0.38: q.veut = true
var ronde: Array = []
## le public des soirées techno, et leurs couleurs qui changent d'une personne à l'autre
const TECHNO := ["Meshy_Female_Raveuse", "Meshy_Male_Raveur", "Meshy_Female_Awa", "Meshy_Male_Puffer", "Meshy_Female_Teddy", "Meshy_Male_Fennec", "Meshy_Female_Chloe", "Meshy_Male_Malik", "Meshy_Female_Jade", "Meshy_Male_Leo", "Meshy_Female_Raveuse", "Meshy_Male_Hugo"]
const MIEN := [["hawai", "zippe", "techno", "jeanv", "bombc", "doudoune"], ["fluo", "perf", "bombk", "teddy", "frange", "capb"], ["large", "cargob", "jogn", "jogg", "jeanb"], ["para", "jeang", "cargon", "jeanj", "para"]]   # ce qu’on porte à la techno : hauts et bas, lui puis elle
func _mod() -> String:
	_qui += 1; if tech: return TECHNO[_qui % TECHNO.size()]
	return (CHIC if genre == "velvet" and _qui % 3 else GENS)[(_qui * 7 + g.randi() % 3) % (CHIC.size() if genre == "velvet" and _qui % 3 else GENS.size())]
func _personne(mod: String, p: Vector3, r: float, role: String, clip: String) -> void:
	var q: Perso = INVITEE.new(mod) if mod in _invites_meshy else Perso.new(mod)
	add_child(q); q.position = p; q.rotation.y = r; q.set_meta("mod", mod)
	if tech and mod.begins_with("Meshy_") and role != "dj":
		var fe := "Female" in mod; var cd := Allure.ecrire([g.randi() % Allure.TISSUS.size(), [0, 0, 1, 2, 9, 11][g.randi() % 6], 0, g.randi() % Allure.CHEVEUX.size(), g.randi_range(3, 7), g.randi_range(3, 7)])
		if role in ["table", "bar", "va", "assis"]: var hh: Array = MIEN[int(fe)]; var bb: Array = MIEN[2 + int(fe)]; cd = Allure.ecrire([0, 0, 0, g.randi() % Allure.CHEVEUX.size(), 5, 5]) + "~%s.0.0~%s.0.0~%s.0~-~-~0" % [hh[_qui % hh.size()], bb[_qui % bb.size()], ["lacets.1", "hautes.0", "ranger.0" if fe else "lacets.2"][_qui % 3]]      # ceux qu’on croise de près : une vraie tenue, pièce par pièce
		if role != "danse" or foule.size() > TECHNO.size(): Tenues.teindre(q, mod, cd)
	for m: GeometryInstance3D in q.find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 40.0
	var e := {"n": q, "p": p, "r": r, "yaw": r, "role": role, "clip": clip, "veut": false, "a": p, "t": g.randf_range(0.5, 6.0), "i": 0, "dec": float(g.randi() % 2) * 4.0, "mod": mod, "regard": 0.0}; foule.append(e); _geste(e, clip)
	if clip == "verre": Danse.verre(q, C[g.randi() % 2].lerp(Color(1.0, 0.7, 0.3), 0.5))
func tempo(b: float) -> void:   # un autre morceau : tout le monde change de rythme
	bpm = b
	for e in foule: if e.clip and is_instance_valid(e.n): _geste(e, e.clip)
func _geste(e: Dictionary, clip: String) -> void:   # calé sur la musique : tout le monde tape sur le même temps
	var q: Perso = e.n; if clip: Danse.jouer(q, clip, bpm); q.ap.seek(fposmod(temps + e.dec, 8.0), true)
	else: q.jouer("work_table" if e.role == "barman" else ["idle_neutral_01", "idle_look_around_01", "idle_neutral_03"][g.randi() % 3]); q.ap.seek(g.randf() * 4.0, true)

func _process(dt: float) -> void:
	t += dt; var av := temps; temps += dt * bpm / 60.0; RenderingServer.global_shader_parameter_set("club_temps", fposmod(temps, 4096.0)); var tap := exp(-fposmod(temps, 1.0) * 3.6); var f0 := fete > 0; fete = maxf(0.0, fete - dt); var ft := clampf(fete, 0, 1)
	if fuite: piste.light_color = Color(1.0, 0.9, 0.8); piste.light_energy = 9.0; for l in rayons: l.visible = false
	else:
		piste.light_color = C[int(temps / 2.0) % 2].lerp(Color.WHITE, 0.25); piste.light_energy = 4.5 + 5.0 * tap + 6.0 * ft * float(fposmod(temps * 2.0, 1.0) < 0.35)
		for i in rayons.size(): var l: SpotLight3D = rayons[i]; var b0 := temps * (0.25 + 0.25 * ft); l.rotation = Vector3(-PI / 2 + sin(b0 + i * 1.7) * 0.62, cos(b0 * 0.63 + i) * 1.2, 0); l.light_energy = 15.0 * (0.4 + tap); l.light_color = C[(i + int(temps / 8.0)) % 2]; (l.get_child(0) as MeshInstance3D).set_instance_shader_parameter("teinte", Color(l.light_color, 0.5 + 0.7 * tap))
	var phase := fposmod(temps, 64.0); var las: bool = (phase > 32.0 or ft > 0) and not fuite; var nl := lasers.size() / 2
	for i in lasers.size(): var k := i % nl; var s := -1.0 if i < nl else 1.0; var x: Node3D = lasers[i]; x.visible = las; if las: x.rotation = Vector3(-0.06 + 0.08 * sin(temps * 0.25 + s) + 0.03 * sin(temps * PI / 2 + k), s * -0.25 + (k - (nl - 1) / 2.0) * (0.16 + 0.05 * sin(temps * 0.2)) + 0.12 * sin(temps * 0.125 * PI), 0)
	for i in tubes.size(): var on := fposmod(temps + (i / 2) * 0.25, 2.0) < 0.5 if phase < 32.0 else fposmod(temps * 2.0 + i, 4.0) < 1.0; tubes[i].emission_energy_multiplier = 0.0 if fuite else (6.0 if on else 0.25)
	for m in _feux: var i: int = m.get_meta("feu"); m.scale = Vector3(1, 0.8 + 0.35 * sin(t * (9.0 + i * 3.0) + m.position.x), 1); m.rotation.y = t * (1 + i)
	for a in leds: a.set_shader_parameter("fete", ft)
	if fuite: for a in leds: a.set_shader_parameter("force", 0.0)
	if f0 != (fete > 0) or int(av / 32.0) != int(temps / 32.0): _changer()
	for e in foule: _vivre(e, dt)
func _changer() -> void:   # de temps en temps, on change de pas ; quand le DJ lâche tout, on saute
	for e in foule: if e.role == "danse" and not e.has("va"): e.clip = "saut" if fete > 0 and g.randf() < 0.7 else ("bras" if fete > 0 else Danse.DANSES[g.randi() % Danse.DANSES.size()]); _geste(e, e.clip)
func monter(s: float) -> void: fete = s; _changer()
func evacuer() -> void: fuite = true; for e in foule: if e.role != "dj": e.a = pts.sortie if g.randf() < 0.6 or not tech else pts.issue; e.t = g.randf_range(0.0, 1.4)
func _vivre(e: Dictionary, dt: float) -> void:
	var q: Perso = e.n; e.t -= dt; if not q.visible: return
	if fuite and e.role != "dj":
		if e.t > 0: return
		_marcher(e, e.a, 4.4 + 0.6 * e.dec / 4.0, dt); if Vector2(e.p.x - e.a.x, e.p.z - e.a.z).length() < 1.0: q.visible = false
		return
	match e.role:
		"ronde":   # il fait le tour de la salle et s'arrête pour regarder
			if e.t > 0: e.yaw = e.r + sin(t * 0.9) * 0.9; q.rotation.y = lerp_angle(q.rotation.y, e.yaw, 1 - exp(-dt * 4)); return
			if _marcher(e, ronde[e.i], 1.15, dt): e.i = (e.i + 1) % ronde.size(); e.t = g.randf_range(1.5, 5.0); var v := pj - e.p as Vector3; e.r = atan2(v.x, v.z); q.jouer("idle_look_around_01")
		"videur": q.rotation.y = lerp_angle(q.rotation.y, e.r + sin(t * 0.35 + e.p.x) * 0.55, 1 - exp(-dt * 2)); e.yaw = q.rotation.y
		"va":
			if e.t > 0: return
			if _marcher(e, e.a, 1.25, dt): e.t = g.randf_range(5.0, 16.0); _geste(e, "tranquille"); e.a = _coin()
func _coin() -> Vector3: return [Vector3(-7.4, 0, g.randf_range(-3.0, 4.0)), Vector3(g.randf_range(-2.0, 2.0), 0, 3.4), Vector3(g.randf_range(-1.6, 1.6), 0, 6.3), Vector3(5.2, 0, 3.9)][g.randi() % 4] if not tech else [Vector3(-8.0, 0, g.randf_range(0.5, 6.0)), Vector3(g.randf_range(-4.0, 4.0), 0, 4.2), Vector3(7.4, 0, g.randf_range(4.0, 10.0)), Vector3(g.randf_range(-3.0, 3.0), 0, 13.0)][g.randi() % 4]
func _marcher(e: Dictionary, but: Vector3, v: float, dt: float) -> bool:
	var q: Perso = e.n; var d := Vector3(but.x - e.p.x, 0, but.z - e.p.z); var l := d.length(); if l < 0.25: return true
	d /= l; for z in foule: if not is_same(z, e) and z.n.visible and not fuite: var w: Vector3 = e.p - z.p; w.y = 0; var m := w.length(); if m < 0.62 and m > 0.01: d += w / m * (0.62 - m) * 3.0
	d = d.normalized(); e.p += d * v * dt; e.p.y = move_toward(e.p.y, 0.0, dt); q.position = e.p; e.yaw = atan2(d.x, d.z); q.rotation.y = lerp_angle(q.rotation.y, e.yaw, 1 - exp(-dt * 8)); if v > 3.0: q.jouer("run_neutral_01", v / 2.89 * 0.8)
	else: q.jouer("walk_neutral_01", v / 1.01)
	return false
