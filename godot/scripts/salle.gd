class_name Salle extends Piece
## Les lieux où l'on entre comme un client : kebab, burger, café, restaurant, coiffeur, salle de sport.
## Ici, seulement ce qui se voit et où sont les choses ; ce qu'on y fait est dans Sorties.
## Une salle : la porte est au sud (z = L / 2), le comptoir au nord.
const LIEUX := {   # type, largeur, longueur, ouverture, fermeture (26 : 2 h du matin), caisse
	"kebab": {"n": "Istanbul Grill", "t": "kebab", "W": 8.4, "L": 11.0, "de": 11, "a": 26, "caisse": [160, 420]},
	"burger": {"n": "Burger Royal", "t": "burger", "W": 11.0, "L": 12.0, "de": 10, "a": 24, "caisse": [260, 620]},
	"cafe": {"n": "Café du Marché", "t": "cafe", "W": 9.0, "L": 11.0, "de": 7, "a": 22, "caisse": [90, 300]},
	"sport": {"n": "La Forge", "t": "sport", "W": 14.0, "L": 16.0, "de": 7, "a": 23, "caisse": [80, 260]},
	"c_comptoir": {"n": "Le Comptoir", "t": "cafe", "W": 9.0, "L": 12.0, "de": 11, "a": 26, "caisse": [200, 520]},
	"c_resto": {"n": "Chez Marius", "t": "resto", "W": 11.0, "L": 14.0, "de": 11, "a": 25, "caisse": [500, 1400]},
	"c_salon": {"n": "Barber 21", "t": "coiffeur", "W": 7.6, "L": 10.0, "de": 10, "a": 20, "caisse": [120, 380]},
	"casino": {"n": "Casino du Lac", "t": "casino", "W": 36.0, "L": 44.0, "de": 10, "a": 28, "caisse": [38000, 82000]},   # voir Casino
	"s_bar": {"n": "Bar", "t": "bar", "W": 11.0, "L": 13.0, "de": 10, "a": 26, "caisse": [180, 520]},       # ces trois-là : voir Magasin
	"s_pharma": {"n": "Pharmacie", "t": "pharmacie", "W": 9.0, "L": 11.0, "de": 8, "a": 20, "caisse": [220, 640]},
	"s_market": {"n": "Supérette", "t": "superette", "W": 12.0, "L": 14.0, "de": 7, "a": 23, "caisse": [200, 560]},
	"s_montre": {"n": "Horlogerie", "t": "horlogerie", "W": 10.0, "L": 12.0, "de": 10, "a": 19, "caisse": [900, 2400]},   # voir Horlogerie
	"s_mode": {"n": "Vêtements", "t": "mode", "W": 11.0, "L": 13.0, "de": 9, "a": 20, "caisse": [300, 1100]},   # voir Boutique
	"s_arme": {"n": "Armurerie", "t": "armurerie", "W": 10.0, "L": 12.0, "de": 9, "a": 20, "caisse": [600, 1800]},   # voir Armurerie
	"e_vente": {"n": "Boutique", "t": "e_vente", "W": 11.0, "L": 13.0, "de": 0, "a": 24, "caisse": [0, 0]}, "e_atelier": {"n": "Atelier", "t": "e_atelier", "W": 14.0, "L": 13.0, "de": 0, "a": 24, "caisse": [0, 0]}, "e_autos": {"n": "Voitures", "t": "e_autos", "W": 14.0, "L": 14.0, "de": 0, "a": 24, "caisse": [0, 0]},   # les entreprises : voir Etablissement
	"e_depot": {"n": "Dépôt", "t": "e_depot", "W": 15.0, "L": 14.0, "de": 0, "a": 24, "caisse": [0, 0]}, "e_accueil": {"n": "Accueil", "t": "e_accueil", "W": 12.0, "L": 13.0, "de": 0, "a": 24, "caisse": [0, 0]}, "e_jeux": {"n": "Jeux", "t": "e_jeux", "W": 12.0, "L": 12.0, "de": 0, "a": 24, "caisse": [0, 0]}, "e_sport": {"n": "Sport", "t": "e_sport", "W": 14.0, "L": 16.0, "de": 0, "a": 24, "caisse": [0, 0]},
	"a_kebab": {"n": "Kebab", "t": "kebab", "W": 8.4, "L": 11.0, "de": 11, "a": 26, "caisse": [160, 420]},        # les autres adresses de la ville, une dizaine de noms : voir ADRESSES
	"a_burger": {"n": "Burger", "t": "burger", "W": 11.0, "L": 12.0, "de": 10, "a": 24, "caisse": [260, 620]},
	"a_cafe": {"n": "Café", "t": "cafe", "W": 9.0, "L": 11.0, "de": 7, "a": 22, "caisse": [90, 300]},
	"a_resto": {"n": "Restaurant", "t": "resto", "W": 11.0, "L": 14.0, "de": 11, "a": 25, "caisse": [400, 1100]},
	"a_salon": {"n": "Coiffeur", "t": "coiffeur", "W": 7.6, "L": 10.0, "de": 10, "a": 20, "caisse": [120, 380]}}
const ADRESSES := {
	"a_cafe": [["CAFÉ DES ARTS", "5a3a1c"], ["LE BALTO", "8a2a1e"], ["CAFÉ DE LA GARE", "24405a"], ["LE TERMINUS", "3a3a42"]],
	"a_kebab": [["LE BOSPHORE", "17607a"], ["ANTALYA", "a0521c"], ["CHEZ SELIM", "7a1a2a"]],
	"a_resto": [["LA TABLE DE JEANNE", "3a4a2c"], ["LE PETIT VALMÈRE", "23303f"], ["LA CIGOGNE", "6a3a24"]],
	"a_salon": [["SALON MIREILLE", "7a2d4a"], ["LE COUP DE PEIGNE", "2f6e6a"], ["L’ATELIER DU CHEVEU", "3a3a42"]],
	"a_burger": [["LE GRAND STEAK", "8a1f1a"], ["BIG VALMÈRE", "1d5f9a"], ["LA FRITERIE", "9a7420"]]}
const CLIENTS := ["Male_Adult_01", "Female_Adult_04", "Male_Adult_05", "Female_Adult_08", "Business_Male_02", "Female_Adult_11", "Male_Adult_13", "Business_Female_03", "Male_Adult_18", "Female_Adult_15", "Male_Adult_10", "Female_Adult_01"]
var k := ""
var type := ""
var nom := ""
var cle := ""              # ce qui la distingue des autres salles, dans la sauvegarde
var graine := 0
var W := 9.0
var L := 11.0
var H := 3.1
var pts := {}
var places: Array = []     # chaises : {p, r, pris}
var gens: Array = []       # {n, p, r, an, mv, role}
var tourne: Array = []     # la broche, les ventilateurs
var barres: Array = []     # sport : la barre de chaque banc {n, p, r}
var sacs: Array = []       # sport : les sacs de frappe {n, choc}
var peur := false
var ferme := false         # entré par effraction : personne, lumières éteintes
var t := 0.0
var nuit := 0.0

func _init(lieu: String, nuit0 := 0.0, casse := false, o0 := {}) -> void:   # o0 : le bâtiment, pour les adresses ordinaires
	super._init(); if o0: nom = Magasin.joli(o0.nom); graine = int(o0.id); cle = "s%d" % graine
	ferme = casse; Maison.charger(); k = lieu; nuit = nuit0; var C: Dictionary = LIEUX[k]; type = C.t; W = C.W; L = C.L; o = Vector3(0, -800, 0); position = o; g.seed = graine if graine else hash(k); if nom == "": nom = C.n; cle = k
	env.ambient_light_energy = 0.55; env.ambient_light_color = Color(0.95, 0.9, 0.84)
	pts = {"entree": Vector3(0, 0, L / 2 - 1.3), "sortie": Vector3(0, 0, L / 2 - 0.5)}
	call("_" + type); _facade(); finir(); if ferme: _eteindre()
func _eteindre() -> void:
	for q in gens: q.n.queue_free()
	gens.clear(); sacs.map(func(s): s.choc = 0.0); for q in places: q.pris = false
	for l: Light3D in find_children("*", "Light3D", true, false): l.light_energy *= 0.22; l.light_color = l.light_color.lerp(Color(0.5, 0.65, 1.0), 0.7)
	env.ambient_light_energy = 0.3; env.ambient_light_color = Color(0.5, 0.62, 0.9)

# ───── la boîte
## deux adresses de la même sorte n'ont pas les mêmes couleurs
func _ton(c: Color) -> Color: return c if graine == 0 else Color.from_ok_hsl(fposmod(c.ok_hsl_h + [0.0, 0.12, 0.35, 0.55, 0.72][graine % 5], 1.0), minf(1.0, c.ok_hsl_s * 1.1 + 0.05), clampf(c.ok_hsl_l * [1.0, 0.88, 0.95][graine % 3], 0.0, 1.0))
func _nom_neon() -> String: return nom.to_upper()
## les miroirs du mur de gauche : une seconde caméra, placée derrière la glace, ne dessine que ce qu'on y voit (rien si on est loin ou de l'autre côté)
const GLACE := "shader_type spatial; render_mode unshaded, shadows_disabled; uniform sampler2D vue : filter_linear, repeat_disable; uniform vec4 part; void fragment(){ ALBEDO = texture(vue, part.xy + vec2(1.0 - UV.x, UV.y) * part.zw).rgb * vec3(0.86, 0.90, 0.90); }"
var _gl := []        # [glace, matière, z, y, taille]
var _gx := 0.0; var _gv: SubViewport; var _gc: Camera3D; var _gr := Rect2()
func _glace(x: float, y: float, z: float, d: Vector2) -> void:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = d; m.mesh = q; m.position = Vector3(x, y, z); m.rotation.y = PI / 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	var k := ShaderMaterial.new(); k.shader = Shader.new(); k.shader.code = GLACE; m.material_override = k; var r := Rect2(z - d.x / 2, y - d.y / 2, d.x, d.y)
	_gr = _gr.merge(r) if _gl else r; _gx = x; _gl.append([m, k, r])
func _miroirs() -> void:
	if _gl.is_empty(): return
	var c := get_viewport().get_camera_3d(); if c == null: return
	if _gv == null:
		_gv = SubViewport.new(); var h := 288 if Reglages.v.q > 0 else 176; _gv.size = Vector2i(clampi(int(h * _gr.size.x / _gr.size.y), 64, 1100), h); _gv.use_hdr_2d = true; _gv.positional_shadow_atlas_size = 1024; _gc = Camera3D.new(); _gc.cull_mask = c.cull_mask
		var e: Environment = env.duplicate(); e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; e.tonemap_exposure = 1.0; e.glow_enabled = false; e.ssao_enabled = false; e.ssil_enabled = false; e.ssr_enabled = false; e.adjustment_enabled = false; _gc.environment = e; _gv.add_child(_gc); add_child(_gv)
		for g in _gl:
			var r: Rect2 = g[2]; g[1].set_shader_parameter("vue", _gv.get_texture())
			g[1].set_shader_parameter("part", Vector4((r.position.x - _gr.position.x) / _gr.size.x, (_gr.end.y - r.end.y) / _gr.size.y, r.size.x / _gr.size.x, r.size.y / _gr.size.y))
	var p := to_local(c.global_position); var n := p.x - _gx; var vu := n > 0.06 and n < 14.0 and is_visible_in_tree()
	_gv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if vu else SubViewport.UPDATE_DISABLED; if not vu: return
	# l'œil de l'autre côté de la glace, tourné vers la salle ; la coupe avant est la glace elle-même
	_gc.global_transform = global_transform * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(_gx - n, p.y, p.z)); var m := _gr.get_center()
	_gc.set_frustum(_gr.size.y, Vector2(m.x - p.z, m.y - p.y), n, 40.0)
## la salle se reflète dans ses miroirs, son zinc et ses chromes : une seule photo, prise en entrant
func _reflets() -> void:
	var r := ReflectionProbe.new(); r.size = Vector3(W + 0.6, H + 0.6, L + 0.6); r.position = Vector3(0, H / 2, 0); r.origin_offset = Vector3(0, 0.1, 0); r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = Color(1.0, 0.96, 0.90); r.ambient_color_energy = 0.12 if ferme else 0.75; r.max_distance = 40; add_child(r)
func _murs(sol: Material, mur_: Material, bas_: Material = null, plaf: Material = null) -> void:
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), sol); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), plaf if plaf else mat("platre", Color(1.12, 1.12, 1.14), 0.35, 0.95))
	for q in [[0, -L / 2 - 0.1, W, 0.2], [-W / 2 - 0.1, 0, 0.2, L + 0.4], [W / 2 + 0.1, 0, 0.2, L + 0.4]]:
		b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), mur_, true)
		if bas_: b(Vector3(q[0], 0.55, q[1]), Vector3(q[2] + (0.04 if q[2] < 1 else 0.0), 1.1, q[3] + (0.04 if q[3] < 1 else 0.0)), bas_); b(Vector3(q[0], 1.12, q[1]), Vector3(q[2] + (0.09 if q[2] < 1 else 0.0), 0.05, q[3] + (0.09 if q[3] < 1 else 0.0)), mat("", Color(0.16, 0.14, 0.13), 1, 0.5))
## la vitrine et la porte : le jour entre, la nuit on ne voit que la rue bleue
func _facade() -> void:
	var z := L / 2; var cadre := mat("", Color(0.09, 0.09, 0.10), 1, 0.45, 0.6); var bas := mat("beton", Color(0.45, 0.44, 0.43), 0.5)
	mur(Vector3(0, H / 2, z + 0.1), Vector3(W, H, 0.2)); b(Vector3(0, H - 0.25, z + 0.05), Vector3(W, 0.5, 0.2), bas); _rue(z)
	for s in [-1.0, 1.0]:
		var l := W / 2 - 0.62; b(Vector3(s * (0.62 + l / 2), 0.24, z + 0.04), Vector3(l, 0.48, 0.2), bas); var n := maxi(1, int(l / 1.7))
		for i in n + 1: b(Vector3(s * (0.62 + l * i / n), H / 2, z + 0.03), Vector3(0.07, H, 0.12), cadre)
		b(Vector3(s * (0.62 + l / 2), 0.5, z + 0.03), Vector3(l, 0.06, 0.14), cadre)
	b(Vector3(0, 2.25, z + 0.03), Vector3(W, 0.07, 0.12), cadre); for y in [0.08, 1.05]: b(Vector3(0, y, z + 0.03), Vector3(1.2, 0.14 if y < 0.5 else 0.05, 0.08), cadre)
	b(Vector3(0.0, 0.01, z - 0.7), Vector3(1.5, 0.02, 0.9), mat("moquette", Color(0.22, 0.22, 0.23), 0.8)); b(Vector3(0, 2.42, z - 0.02), Vector3(0.5, 0.17, 0.03), lum(Color(0.1, 1.0, 0.35), 1.6))
	if nuit < 0.6: var s := lampe(Vector3(0, 1.9, z - 0.5), Color(0.86, 0.93, 1.0), 2.4 * (1.0 - nuit), 7.0); s.light_specular = 0.1
## dehors : une photo de la rue, floue comme derrière une vitre
func _rue(z: float) -> void:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(32, 18); m.mesh = q; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = Piece.img("rue_%s" % ("nuit" if nuit > 0.5 else "jour")); a.albedo_color = Color.WHITE * (1.25 if nuit > 0.5 else 1.5); m.material_override = a; m.position = Vector3(0, 2.6, z + 7.5); m.rotation.y = PI; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	for s in [-1.0, 1.0]: b(Vector3(s * (0.62 + (W / 2 - 0.62) / 2), 1.4, z + 0.06), Vector3(W / 2 - 0.62, 1.8, 0.01), _verre_mat())
func _personne(mod: String, p: Vector3, r: float, an: String, role := "", mv := 0.0) -> Dictionary:
	var q := Perso.new(mod); add_child(q); q.equiper(null); q.variante = g.randi() % 3; q.position = p; q.rotation.y = r
	for m: GeometryInstance3D in q.find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d := {"n": q, "p": p, "r": r, "an": an, "mv": mv, "role": role, "ph": g.randf() * 6.0}; gens.append(d); return d
func _client() -> String: return CLIENTS[(gens.size() * 5 + g.randi() % 4) % CLIENTS.size()]
## une chaise du jeu, tournée vers r, et la place qui va avec
var sorte := "tolix"
func _chaise(p: Vector3, r: float, c: Material = null) -> void:
	if c: pose("m:" + sorte, p, r, 1.0, false)   # la chaise de l’endroit : tôle rouge au kebab, bistrot au café
	else: pose("dining_chair_02", p, r, 1.0, false)
	places.append({"p": p, "r": r, "pris": false})
## assoit des clients sur une partie des chaises
func _clientele(n: int) -> void:
	var L2 := places.duplicate(); var ordre := []; while L2: ordre.append(L2.pop_at(g.randi() % L2.size()))
	for q in ordre.slice(0, mini(n, maxi(0, ordre.size() - 2))): q.pris = true; _personne(_client(), q.p, q.r, "assis")
func _comptoir(z: float, x0: float, x1: float, face: Material, dessus: Material, h := 1.05) -> void:
	var l := x1 - x0; var x := (x0 + x1) / 2; b(Vector3(x, h / 2, z), Vector3(l, h, 0.65), face, true); b(Vector3(x, h + 0.02, z), Vector3(l + 0.08, 0.05, 0.76), dessus); b(Vector3(x, 0.06, z + 0.3), Vector3(l, 0.12, 0.08), mat("", Color(0.07, 0.07, 0.08), 1, 0.5))
	mur(Vector3(x, 1.5, z), Vector3(l, 3.0, 0.65))
func _tiroir(p: Vector3) -> void:   # la caisse enregistreuse
	b(p + Vector3(0, 0.07, 0), Vector3(0.36, 0.13, 0.36), mat("", Color(0.12, 0.12, 0.13), 1, 0.4)); b(p + Vector3(0, 0.30, 0.02), Vector3(0.32, 0.24, 0.03), mat("", Color(0.05, 0.05, 0.06), 1, 0.3)); b(p + Vector3(0, 0.30, 0.0), Vector3(0.28, 0.20, 0.02), lum(Color(0.35, 0.75, 0.95), 0.8))
	pts.caisse = p; b(p + Vector3(0.28, 0.05, 0.1), Vector3(0.09, 0.05, 0.16), mat("", Color(0.16, 0.16, 0.18), 1, 0.4))
func _suspension(p: Vector3, c: Color, f := 1.5, abat := Color(0.10, 0.10, 0.11), ray := 5.5) -> void:
	cyl(p + Vector3(0, (H - p.y) / 2, 0), 0.008, H - p.y, mat("", Color(0.08, 0.08, 0.08), 1, 0.6)); cyl(p + Vector3(0, 0.02, 0), 0.20, 0.20, mat("", abat, 1, 0.45, 0.3), Basis.IDENTITY, 0.06); cyl(p + Vector3(0, -0.08, 0), 0.06, 0.06, lum(c, 5.0)); lampe(p + Vector3(0, -0.2, 0), c, f, ray)
func _dalles(z0: float, n: int, c := Color(0.95, 0.97, 1.0), f := 1.7) -> void:   # néons plats au plafond
	for i in n:
		for x in ([-W / 4, W / 4] if W > 8 else [0.0]): b(Vector3(x, H - 0.02, z0 + i * 2.8), Vector3(1.2, 0.04, 0.3), lum(c, 3.0))
		lampe(Vector3(0, H - 0.5, z0 + i * 2.8), c, f, 6.5).light_specular = 0.15
## panneau lumineux avec des lignes [plat, prix]
func _panneau(p: Vector3, w: float, h: float, titre: String, lignes: Array, fond: Color, encre := Color(0.98, 0.95, 0.88)) -> void:
	b(p, Vector3(w + 0.08, h + 0.08, 0.05), mat("", Color(0.05, 0.05, 0.05), 1, 0.5)); b(p + Vector3(0, 0, 0.03), Vector3(w, h, 0.02), lum(fond, 0.55)); _ecrit(p + Vector3(0, h / 2 - 0.13, 0.05), titre, 0.15, Color("ffcf5a"), 1)
	for i in lignes.size(): var y := h / 2 - 0.32 - i * 0.135; _ecrit(p + Vector3(-w / 2 + 0.08, y, 0.05), lignes[i][0], 0.095, encre, 0); _ecrit(p + Vector3(w / 2 - 0.08, y, 0.05), lignes[i][1], 0.095, Color("ffcf5a"), 2)
func _ecrit(p: Vector3, x: String, h: float, c: Color, al: int, r := 0.0) -> void:
	Hud.polices(); var l := Label3D.new(); l.text = x; l.font = Hud.T2; l.font_size = 72; l.pixel_size = h / 72.0; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation.y = r; l.double_sided = false; l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al]; l.shaded = false; add_child(l)
func _bouteilles(c: Vector3, l: float, n: int) -> void: flacons(c + Vector3(-l / 2 + l * 0.5 / n, 0, 0), Vector3(l / n, 0, 0), n)
func _frigo(p: Vector3, r := 0.0) -> void:   # la vitrine à boissons
	var B := Basis(Vector3.UP, r); pose("m:frigo_boisson", p, r); b(p + B * Vector3(0, 1.86, 0.20), Vector3(0.6, 0.03, 0.04), lum(Color(0.80, 0.92, 1.0), 2.0), false, r); lampe(p + B * Vector3(0, 1.4, 0.8), Color(0.80, 0.92, 1.0), 0.5, 1.8)
	for y in 4: for x in 7: cyl(p + B * Vector3(-0.27 + x * 0.09, 0.50 + y * 0.335, 0.10), 0.030, 0.15, mat("", [Color(0.70, 0.06, 0.06), Color(0.06, 0.20, 0.55), Color(0.90, 0.48, 0.05), Color(0.10, 0.45, 0.18), Color(0.75, 0.76, 0.78)][(y + x / 3) % 5], 1, 0.25, 0.5))
var plat0 := "burger"
func _assiette(p: Vector3, quoi := 0) -> void:
	cyl(p + Vector3(0, 0.012, 0), 0.07, 0.02, mat("", Color(0.93, 0.92, 0.89), 1, 0.2), Basis.IDENTITY, 0.125)
	match quoi:
		0: pose("m:" + plat0, p + Vector3(0, 0.022, 0), g.randf() * TAU, 1.0, false); pose("m:frites", p + Vector3(0.17, 0.0, 0.02), g.randf_range(-0.5, 0.5), 1.0, false)
		1: b(p + Vector3(-0.02, 0.035, 0), Vector3(0.11, 0.03, 0.07), mat("", Color(0.32, 0.14, 0.08), 1, 0.6)); for i in 6: b(p + Vector3(0.05 + (i % 2) * 0.012, 0.03 + i * 0.004, -0.04 + i * 0.015), Vector3(0.06, 0.012, 0.012), mat("", Color(0.90, 0.68, 0.22), 1, 0.7), false, i * 0.6)
func _verre(p: Vector3, c: Color) -> void: cyl(p + Vector3(0, 0.06, 0), 0.027, 0.12, mat("", c, 1, 0.08), Basis.IDENTITY, 0.034)

# ───── le kebab
func _kebab() -> void:
	_murs(mat("damier", Color(0.85, 0.83, 0.80), 0.6, 0.35), mat("metro", _ton(Color(0.94, 0.93, 0.90)), 0.8, 0.25)); var inox := mat("metal", Color(0.78, 0.79, 0.81), 0.6, 0.28, 0.9); var rouge := mat("", _ton(Color(0.62, 0.08, 0.06)), 1, 0.4); var z := -L / 2 + 2.3
	_comptoir(z, -W / 2 + 1.2, W / 2, mat("carrelage", _ton(Color(0.74, 0.12, 0.09)), 1.6, 0.25), inox); b(Vector3(0, 1.15, z), Vector3(W, 0.0, 0.0), inox); pts.comptoir = Vector3(0.6, 0, z + 0.95); _tiroir(Vector3(1.6, 1.07, z))
	# la vitrine à crudités, sur le comptoir
	b(Vector3(-0.9, 1.10, z), Vector3(2.0, 0.08, 0.6), inox); for i in 6: b(Vector3(-1.72 + i * 0.33, 1.15, z), Vector3(0.29, 0.05, 0.46), mat("", [Color(0.24, 0.48, 0.14), Color(0.74, 0.12, 0.08), Color(0.92, 0.90, 0.84), Color(0.52, 0.16, 0.34), Color(0.90, 0.52, 0.10), Color(0.86, 0.80, 0.42)][i], 1, 0.8))
	b(Vector3(-0.9, 1.38, z + 0.30), Vector3(2.0, 0.5, 0.012), _verre_mat()); b(Vector3(-0.9, 1.63, z + 0.05), Vector3(2.0, 0.012, 0.5), _verre_mat())
	plat0 = "sandwich"
	# deux broches qui tournent devant le gril
	for i in 2:
		var p := Vector3(-2.0 + i * 0.95, 1.0, -L / 2 + 0.55); b(p + Vector3(0, -0.52, 0), Vector3(0.9, 0.96, 0.7), inox, true); b(p + Vector3(0, 0.45, -0.32), Vector3(0.62, 0.95, 0.10), inox); for y in 4: b(p + Vector3(0, 0.14 + y * 0.21, -0.25), Vector3(0.48, 0.13, 0.03), lum(Color(1.0, 0.30, 0.06), 3.4))
		var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = 0.10; c.top_radius = 0.185 - i * 0.03; c.height = 0.74; c.radial_segments = 11; c.rings = 8; m.mesh = c; var a := StandardMaterial3D.new(); a.albedo_color = [Color(0.46, 0.22, 0.10), Color(0.66, 0.42, 0.18)][i]; a.roughness = 0.45; a.normal_enabled = true; a.normal_texture = Piece.img("pierre_n"); a.normal_scale = 1.6; a.uv1_scale = Vector3(2, 2, 1); m.material_override = a; m.position = p + Vector3(0, 0.46, 0); add_child(m); tourne.append(m)
		cyl(p + Vector3(0, 0.46, 0), 0.012, 0.98, inox); cyl(p + Vector3(0, 0.05, 0), 0.24, 0.04, inox)
	lampe(Vector3(-1.5, 1.5, -L / 2 + 1.0), Color(1.0, 0.45, 0.15), 1.5, 3.2)
	b(Vector3(1.4, 0.46, -L / 2 + 0.4), Vector3(2.6, 0.92, 0.7), inox, true); for i in 2: b(Vector3(0.7 + i * 0.6, 0.95, -L / 2 + 0.4), Vector3(0.45, 0.06, 0.5), mat("", Color(0.65, 0.45, 0.10), 1, 0.1)); 
	_panneau(Vector3(-1.7, 2.45, -L / 2 + 0.05), 1.9, 1.0, "NOS SANDWICHS", [["Kebab complet", "8 €"], ["Galette poulet", "9 €"], ["Assiette mixte", "14 €"], ["Falafel", "7 €"]], Color("7a1410")); _panneau(Vector3(0.5, 2.45, -L / 2 + 0.05), 1.9, 1.0, "ET AVEC ÇA ?", [["Barquette de frites", "4 €"], ["Ayran", "2 €"], ["Soda", "2 €"], ["Baklava", "3 €"]], Color("7a1410")); _panneau(Vector3(2.7, 2.45, -L / 2 + 0.05), 1.9, 1.0, "ISTANBUL GRILL", [["Salade, tomate, oignon", ""], ["Sauce au choix", ""], ["Ouvert jusqu’à 2 h", ""]], Color("1c4a2a"))
	_frigo(Vector3(W / 2 - 0.42, 0, z + 1.35), -PI / 2); var ro := mat("", Color(0.70, 0.10, 0.08), 1, 0.45)
	for q in [[-W / 2 + 1.0, 0.8], [-W / 2 + 1.0, 2.9], [W / 2 - 1.05, 1.5], [W / 2 - 1.05, 3.5], [-0.9, 3.4]]: _table(Vector3(q[0], 0, q[1]), 0.8, 0.7, mat("bois", Color(0.95, 0.76, 0.55), 1.0, 0.4), ro)
	# lampes de cuivre, faux plafond, banquettes au fond, bocaux, pains, serviettes
	for q in [[-W / 2 + 1.0, 0.8], [-W / 2 + 1.0, 2.9], [W / 2 - 1.05, 1.5], [W / 2 - 1.05, 3.5]]: pose("m:hanging_industrial_lamp", Vector3(q[0], H - 1.36, q[1]), 0.0, 1.0, false); lampe(Vector3(q[0], H - 1.45, q[1]), Color(1.0, 0.72, 0.42), 1.1, 2.8)
	for i in 7: b(Vector3(-W / 2 + 0.6 + i * (W - 1.2) / 6.0, H - 0.16, -L / 2 + 2.0), Vector3(0.10, 0.14, 3.4), mat("bois", Color(0.62, 0.44, 0.28), 0.8, 0.6))
	for i in 5: cyl(Vector3(2.15 + i * 0.24, 1.17, z - 0.12), 0.075, 0.19, _verre_mat()); cyl(Vector3(2.15 + i * 0.24, 1.14, z - 0.12), 0.068, 0.12, mat("", [Color(0.62, 0.10, 0.06), Color(0.82, 0.62, 0.12), Color(0.30, 0.44, 0.12), Color(0.86, 0.84, 0.76), Color(0.55, 0.12, 0.32)][i], 1, 0.6)); cyl(Vector3(2.15 + i * 0.24, 1.27, z - 0.12), 0.078, 0.02, inox)
	for i in 3: flacons(Vector3(1.0 + i * 0.12, 1.07, z + 0.12), Vector3(0.1, 0, 0), 1)
	b(Vector3(1.9, 1.75, -L / 2 + 0.22), Vector3(2.6, 0.035, 0.34), inox); for i in 9: mou(Vector3(0.8 + i * 0.27, 1.82, -L / 2 + 0.22), Vector3(0.22, 0.10, 0.24), mat("", Color(0.80, 0.58, 0.32), 1, 0.9), i * 0.4, 0.01)
	for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.02), 0.55, 1.6), Vector3(0.03, 1.1, L - 3.6), mat("carrelage", _ton(Color(0.74, 0.12, 0.09)), 1.6, 0.3)); b(Vector3(s * (W / 2 - 0.03), 1.12, 1.6), Vector3(0.05, 0.05, L - 3.6), mat("bois", Color(0.62, 0.44, 0.28), 0.8, 0.5))
	pose("metal_trash_can", Vector3(-W / 2 + 0.45, 0, -0.6), 0.3); pose("m:pachira_aquatica_01", Vector3(W / 2 - 0.5, 0, L / 2 - 0.7), 0.4, 1.2)
	_dalles(-L / 2 + 1.8, 4, Color(1.0, 0.95, 0.88), 1.5); b(Vector3(-W / 2 + 0.02, 1.9, 2.0), Vector3(0.03, 1.1, 1.8), mat("tableaux", Color.WHITE, 0.55)); _neon(Vector3(-W / 2 + 0.06, 2.55, -1.0), PI / 2, "DÖNER", 0.42, Color(1.0, 0.25, 0.15))
	_personne("Male_Adult_11", Vector3(-1.4, 0, -L / 2 + 1.25), 0.1, "table", "cuisine"); _personne("Male_Adult_08", Vector3(0.9, 0, -L / 2 + 1.45), 0.0, "", "caisse"); _clientele(4)
func _verre_mat() -> StandardMaterial3D:
	if not mats.has("vitre"): var a := StandardMaterial3D.new(); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0.75, 0.88, 0.90, 0.16); a.roughness = 0.03; a.metallic_specular = 0.9; a.cull_mode = BaseMaterial3D.CULL_DISABLED; mats.vitre = a
	return mats.vitre
func _neon(p: Vector3, r: float, x: String, h: float, c: Color) -> void: _ecrit(p, x, h, c * 1.35, 1, r); lampe(p + Basis(Vector3.UP, r) * Vector3(0, 0, 0.5), c, 1.0, 3.0)
func _table(p: Vector3, w: float, d: float, plat: Material, chaise: Material, n := 2, met := 0) -> void:
	b(p + Vector3(0, 0.74, 0), Vector3(w, 0.035, d), plat); cyl(p + Vector3(0, 0.37, 0), 0.035, 0.72, mat("", Color(0.13, 0.13, 0.14), 1, 0.4, 0.7)); cyl(p + Vector3(0, 0.015, 0), 0.24, 0.03, mat("", Color(0.13, 0.13, 0.14), 1, 0.4, 0.7)); mur(p + Vector3(0, 0.6, 0), Vector3(w * 0.8, 1.2, d * 0.8))
	for s in ([-1.0, 1.0] if n == 2 else [1.0]): _chaise(p + Vector3(0, 0, s * (d / 2 + 0.24)), 0.0 if s < 0 else PI, chaise); _assiette(p + Vector3(-0.08, 0.758, s * d * 0.24), met); _verre(p + Vector3(0.16, 0.758, s * d * 0.2), [Color(0.45, 0.10, 0.05), Color(0.85, 0.80, 0.70), Color(0.80, 0.42, 0.08)][g.randi() % 3])

# ───── le burger : banquettes rouges, bornes, comptoir jaune
func _burger() -> void:
	_murs(mat("carrelage", Color(0.80, 0.78, 0.74), 0.7, 0.3), mat("platre", _ton(Color(0.90, 0.86, 0.78)), 0.4), mat("carrelage", _ton(Color(0.66, 0.12, 0.10)), 1.2, 0.3)); var inox := mat("metal", Color(0.78, 0.79, 0.81), 0.6, 0.28, 0.9); var z := -L / 2 + 2.6; var skai := mat("cuir", _ton(Color(0.72, 0.10, 0.09)), 1.0, 0.4)
	_comptoir(z, -W / 2 + 1.6, W / 2 - 1.6, mat("lambris", Color(1.0, 0.80, 0.52), 0.9, 0.5), mat("", Color(0.92, 0.91, 0.88), 1, 0.2)); pts.comptoir = Vector3(0, 0, z + 0.95); _tiroir(Vector3(-0.7, 1.07, z)); b(Vector3(1.1, 1.13, z), Vector3(0.40, 0.06, 0.30), mat("", Color(0.50, 0.12, 0.08), 1, 0.6))
	# la cuisine derrière : passe-plat, sacs, lampes chaudes
	b(Vector3(0, 0.46, -L / 2 + 0.45), Vector3(W - 3.0, 0.92, 0.8), inox, true); b(Vector3(0, 1.50, -L / 2 + 0.35), Vector3(W - 3.4, 0.05, 0.5), inox); for i in 7: b(Vector3(-3.0 + i * 1.0, 1.62, -L / 2 + 0.35), Vector3(0.20, 0.18, 0.15), mat("", [Color(0.86, 0.80, 0.66), Color(0.74, 0.12, 0.09)][i % 2], 1, 0.8)); b(Vector3(-3.0 + i * 1.0, 0.99, -L / 2 + 0.4), Vector3(0.28, 0.12, 0.28), mat("", Color(0.88, 0.66, 0.24), 1, 0.7) if i % 2 else inox)
	for i in 3: _panneau(Vector3(-2.7 + i * 2.7, 2.42, z - 0.05), 2.4, 1.0, ["LES MENUS", "LES BURGERS", "LE RESTE"][i], [[["Menu Royal", "11 €"], ["Menu Enfant", "6 €"], ["Menu Poulet", "10 €"], ["Menu Géant", "15 €"]], [["Double fromage", "7 €"], ["Le Bacon", "8 €"], ["Le Végé", "7 €"], ["Le Piment", "8 €"]], [["Frites", "4 €"], ["Nuggets", "6 €"], ["Milkshake", "5 €"], ["Café", "2 €"]]][i], Color(0.10, 0.10, 0.11))
	for s in [-1.0, 1.0]:   # les bornes
		var p := Vector3(s * 2.6, 0, z + 2.0); b(p + Vector3(0, 0.95, 0), Vector3(0.62, 1.9, 0.18), mat("", Color(0.12, 0.12, 0.13), 1, 0.35), true); for q in [1.0, -1.0]: b(p + Vector3(0, 1.32, q * 0.10), Vector3(0.52, 0.92, 0.012), lum(Color(0.95, 0.72, 0.30), 0.8)); _ecrit(p + Vector3(0, 1.5, q * 0.115), "COMMANDEZ", 0.075, Color(0.35, 0.05, 0.03), 1, 0.0 if q > 0 else PI); _ecrit(p + Vector3(0, 1.25, q * 0.115), "ICI", 0.18, Color(0.35, 0.05, 0.03), 1, 0.0 if q > 0 else PI)
	for s in [-1.0, 1.0]:   # les box contre les murs
		for i in 3:
			var zz := 0.3 + i * 1.95; var x: float = s * (W / 2 - 0.85); b(Vector3(x, 0.74, zz), Vector3(1.3, 0.05, 0.62), mat("bois", Color(0.80, 0.66, 0.46), 0.8, 0.4)); cyl(Vector3(x, 0.36, zz), 0.045, 0.72, inox); mur(Vector3(x, 0.6, zz), Vector3(1.2, 1.2, 0.5))
			for q in [-1.0, 1.0]:
				var ba := pose("m:banquette", Vector3(x, 0, zz + q * 0.70), 0.0 if q < 0 else PI, 1.0, false); ba.scale = Vector3(1.17, 1.0, 0.70); Materiel.teindre(ba, _ton(Color(1.0, 0.30, 0.26))); mur(Vector3(x, 0.55, zz + q * 0.90), Vector3(1.4, 1.1, 0.12)); places.append({"p": Vector3(x + 0.30 * -s, 0, zz + q * 0.62), "r": 0.0 if q < 0 else PI, "pris": false}); _assiette(Vector3(x - 0.30 * s, 0.77, zz + q * 0.16), 1 if q > 0 else 0); _verre(Vector3(x - 0.08 * s, 0.77, zz + q * 0.18), Color(0.78, 0.10, 0.08))
			_suspension(Vector3(x, 2.05, zz), Color(1.0, 0.82, 0.58), 0.9, Color(0.70, 0.09, 0.07), 3.6)
	_dalles(-L / 2 + 1.4, 2, Color(1.0, 0.95, 0.86), 1.6); lampe(Vector3(0, 2.7, 2.5), Color(1.0, 0.9, 0.75), 1.6, 7.5); _neon(Vector3(-W / 2 + 0.05, 2.35, 2.2), PI / 2, "ROYAL" if graine == 0 else _nom_neon(), 0.55 if graine == 0 else 0.34, Color(1.0, 0.62, 0.12)); _neon(Vector3(W / 2 - 0.05, 2.35, 2.2), -PI / 2, "BURGER", 0.55, Color(1.0, 0.25, 0.15))
	_personne("Female_Adult_13", Vector3(-0.6, 0, z - 0.75), 0.0, "", "caisse"); _personne("Male_Adult_17", Vector3(2.2, 0, -L / 2 + 1.25), PI, "table", "cuisine"); _personne(_client(), Vector3(2.55, 0, z + 2.65), PI, "ecoute"); _clientele(5)

# ───── le café-bar
func _cafe() -> void:
	var soir := k == "c_comptoir" or graine % 2 == 1; _murs(mat("parquet", Color(0.62, 0.50, 0.38), 0.5, 0.5) if soir else mat("tomettes", Color(0.85, 0.80, 0.75), 0.6, 0.5), mat("brique" if soir else "platre", _ton(Color(0.60, 0.52, 0.48) if soir else Color(0.90, 0.84, 0.70)), 0.4), mat("boiserie", Color(0.42, 0.28, 0.20), 0.6, 0.5)); var x := -W / 2 + 1.75; var zinc := mat("metal", Color(0.72, 0.73, 0.74), 0.5, 0.22, 0.95); var lait := mat("laiton", Color(0.95, 0.80, 0.52), 0.6, 0.25, 1.0); var l := 5.4; var zc := -L / 2 + 3.2
	# le zinc, le long du mur de gauche
	b(Vector3(x, 0.54, zc), Vector3(0.6, 1.08, l), mat("boiserie", Color(0.40, 0.25, 0.17), 0.7, 0.45), true); b(Vector3(x + 0.05, 1.10, zc), Vector3(0.78, 0.05, l + 0.1), zinc); mur(Vector3(x, 1.5, zc), Vector3(0.6, 3.0, l)); b(Vector3(x + 0.42, 0.22, zc), Vector3(0.04, 0.04, l), lait); pts.comptoir = Vector3(x + 0.95, 0, zc + 1.4); mur(Vector3(-W / 2 + 0.7, 1.5, zc + l / 2), Vector3(1.4, 3, 0.3))
	for y in 3: b(Vector3(-W / 2 + 0.16, 1.35 + y * 0.42, zc), Vector3(0.28, 0.03, l - 0.6), mat("bois", Color(0.40, 0.26, 0.17), 0.8)); var L0 := 16; for i in L0: var h := g.randf_range(0.22, 0.30); cyl(Vector3(-W / 2 + 0.17, 1.365 + y * 0.42 + h / 2, zc - l / 2 + 0.5 + i * (l - 1.0) / L0), 0.036, h, mat("", [Color(0.42, 0.18, 0.05), Color(0.10, 0.30, 0.16), Color(0.80, 0.78, 0.70), Color(0.55, 0.10, 0.08)][g.randi() % 4], 1, 0.08), Basis.IDENTITY, 0.014)
	b(Vector3(-W / 2 + 0.01, 1.8, zc), Vector3(0.02, 1.3, l - 0.6), mat("", Color(0.80, 0.82, 0.84), 1, 0.06, 0.95)); b(Vector3(-W / 2 + 0.3, 0.45, zc), Vector3(0.6, 0.9, l - 0.4), mat("boiserie", Color(0.36, 0.24, 0.17), 0.7), true)
	# la machine à café
	var c := Vector3(-W / 2 + 0.36, 0.9, zc + 1.0); pose("m:cafetiere", c, PI / 2, 1.0, false); for i in 6: cyl(c + Vector3(-0.08 + 0.09 * (i % 2), 0.565, -0.25 + i * 0.1), 0.035, 0.06, mat("", Color(0.94, 0.93, 0.90), 1, 0.2))
	_tiroir(Vector3(x, 1.13, zc - 1.6)); for i in 3: cyl(Vector3(x - 0.1, 1.27, zc + 0.2 + i * 0.16), 0.022, 0.30, lait); b(Vector3(x - 0.02, 1.37, zc + 0.2 + i * 0.16), Vector3(0.05, 0.14, 0.05), mat("", [Color(0.7, 0.1, 0.08), Color(0.1, 0.3, 0.5), Color(0.8, 0.6, 0.1)][i], 1, 0.3))
	var cu := mat("cuir", Color(0.45, 0.13, 0.10), 1.0, 0.4)
	for i in 3: var p := Vector3(x + 0.85, 0, zc - 2.0 + i * 1.1); cyl(p + Vector3(0, 0.74, 0), 0.18, 0.07, cu); cyl(p + Vector3(0, 0.37, 0), 0.025, 0.72, lait); cyl(p + Vector3(0, 0.02, 0), 0.19, 0.03, lait)
	# les petites tables rondes
	var chaise := mat("bois", Color(0.52, 0.32, 0.18), 1.2, 0.5); sorte = "bistrot"
	for q in [[1.0, -L / 2 + 1.4], [W / 2 - 1.1, -L / 2 + 2.6], [W / 2 - 1.1, 0.2], [W / 2 - 1.1, 2.7], [-W / 2 + 1.3, 2.9]]:
		var p := Vector3(q[0], 0, q[1]); cyl(p + Vector3(0, 0.74, 0), 0.34, 0.03, mat("marbre", Color(0.92, 0.90, 0.88), 1.0, 0.2)); cyl(p + Vector3(0, 0.74, 0), 0.352, 0.022, lait); cyl(p + Vector3(0, 0.37, 0), 0.03, 0.72, mat("", Color(0.08, 0.08, 0.08), 1, 0.5, 0.6)); cyl(p + Vector3(0, 0.02, 0), 0.22, 0.03, mat("", Color(0.08, 0.08, 0.08), 1, 0.5, 0.6)); mur(p + Vector3(0, 0.6, 0), Vector3(0.5, 1.2, 0.5))
		for s in [-1.0, 1.0]: _chaise(p + Vector3(0, 0, s * 0.56), 0.0 if s < 0 else PI, chaise); cyl(p + Vector3(0.05, 0.785, s * 0.15), 0.032, 0.05, mat("", Color(0.94, 0.93, 0.90), 1, 0.2)); cyl(p + Vector3(0.05, 0.765, s * 0.15), 0.06, 0.01, mat("", Color(0.94, 0.93, 0.90), 1, 0.2))
		_suspension(p + Vector3(0, 2.05, 0), Color(1.0, 0.74, 0.44), 1.3 if soir else 1.1, Color(0.12, 0.28, 0.20), 4.4)
	pose("m:babyfoot", Vector3(0.9, 0, 2.2), 0.0)
	for i in 3: _suspension(Vector3(x + 0.1, 2.15, zc - 1.9 + i * 1.9), Color(1.0, 0.76, 0.48), 1.2, Color(0.12, 0.28, 0.20), 4.2)
	_ardoise(Vector3(1.6, 1.9, -L / 2 + 0.04), ["PLAT DU JOUR", "Blanquette   12 €", "Croque       8 €", "Expresso     2 €"]); b(Vector3(W / 2 - 0.02, 1.95, -0.9), Vector3(0.03, 0.9, 1.3), mat("tableaux", Color.WHITE, 0.8)); if soir: _neon(Vector3(W / 2 - 0.05, 2.45, 2.0), -PI / 2, "LE COMPTOIR", 0.34, Color(1.0, 0.55, 0.15))
	_bureau(Vector3(3.3, 0, -L / 2 + 0.05))
	_personne("Male_Adult_20" if soir else "Female_Adult_05", Vector3(-W / 2 + 1.05, 0, zc + 0.7), PI / 2, "", "caisse"); _personne("Male_Adult_02", Vector3(x + 0.85, 0.02, zc - 0.9), -PI / 2, "ecoute"); _personne(_client(), Vector3(x + 0.95, 0, zc - 2.1), -PI / 2 + 0.3, "talk", "", 0.0); _clientele(5)
func _ardoise(p: Vector3, x: Array) -> void:
	b(p, Vector3(1.15, 0.95, 0.04), mat("bois", Color(0.45, 0.30, 0.20), 1.0)); b(p + Vector3(0, 0, 0.015), Vector3(1.03, 0.83, 0.03), mat("", Color(0.06, 0.08, 0.07), 1, 0.9)); for i in x.size(): _ecrit(p + Vector3(0, 0.27 - i * 0.19, 0.035), x[i], 0.12 if i == 0 else 0.095, Color(0.93, 0.92, 0.85) if i else Color("ffd27a"), 1)
func _bureau(p: Vector3) -> void:   # la porte du bureau : c'est là qu'on parle affaires
	if not k.begins_with("c_"): return
	b(p + Vector3(0, 1.05, 0), Vector3(0.95, 2.1, 0.08), mat("boiserie", Color(0.34, 0.22, 0.16), 0.8, 0.5)); b(p + Vector3(0, 1.05, 0.03), Vector3(0.80, 1.95, 0.05), mat("bois", Color(0.46, 0.31, 0.21), 0.8, 0.5)); cyl(p + Vector3(0.32, 1.02, 0.09), 0.03, 0.05, mat("laiton", Color(0.95, 0.8, 0.5), 0.6, 0.25, 1.0)); _ecrit(p + Vector3(0, 1.65, 0.065), "DIRECTION", 0.10, Color(0.95, 0.85, 0.6), 1); pts.bureau = p + Vector3(0, 0, 0.75)

# ───── chez Marius : nappes blanches, lustre, vins
func _resto() -> void:
	_murs(mat("parquet", Color(0.50, 0.36, 0.26), 0.5, 0.4), mat("papier_peint", _ton(Color(0.62, 0.30, 0.28)), 0.6), mat("boiserie", Color(0.38, 0.23, 0.16), 0.6, 0.45)); var z := -L / 2 + 1.9; var lait := mat("laiton", Color(0.95, 0.80, 0.52), 0.6, 0.25, 1.0); var nap := mat("", Color(0.94, 0.93, 0.90), 1, 0.9)
	_comptoir(z, -W / 2, -0.6, mat("boiserie", Color(0.34, 0.19, 0.13), 0.7, 0.4), mat("marbre_noir", Color(0.8, 0.8, 0.8), 0.6, 0.15), 1.1); pts.comptoir = Vector3(-1.8, 0, z + 0.95); _tiroir(Vector3(-1.2, 1.12, z))
	for y in 4: b(Vector3(-3.0, 1.0 + y * 0.45, -L / 2 + 0.2), Vector3(4.4, 0.04, 0.36), mat("bois", Color(0.36, 0.22, 0.14), 0.8)); _bouteilles(Vector3(-3.0, 1.02 + y * 0.45, -L / 2 + 0.2), 4.2, 26)
	var i := 0
	for q in [[-3.7, 0.0], [-3.7, 2.6], [-3.7, 5.2], [0.0, 0.6], [3.6, -1.6], [3.6, 1.2], [3.6, 4.0]]:
		var p := Vector3(q[0], 0, q[1]); cyl(p + Vector3(0, 0.40, 0), 0.60, 0.72, nap, Basis.IDENTITY, 0.52); cyl(p + Vector3(0, 0.765, 0), 0.53, 0.02, nap); mur(p + Vector3(0, 0.6, 0), Vector3(0.85, 1.2, 0.85)); cyl(p + Vector3(0, 0.88, 0), 0.012, 0.20, lait); cyl(p + Vector3(0, 0.99, 0), 0.012, 0.035, lum(Color(1.0, 0.66, 0.24), 6.0), Basis.IDENTITY, 0.002); lampe(p + Vector3(0, 1.25, 0), Color(1.0, 0.66, 0.36), 0.75, 2.6)
		for s in [-1.0, 1.0]: _chaise(p + Vector3(0, 0, s * 0.80), 0.0 if s < 0 else PI); _assiette(p + Vector3(0, 0.78, s * 0.30), 1); _verre(p + Vector3(0.17, 0.78, s * 0.26), Color(0.32, 0.02, 0.05)); b(p + Vector3(-0.17, 0.782, s * 0.30), Vector3(0.015, 0.006, 0.18), lait)
		i += 1
	pose("Chandelier_01", Vector3(0, H - 1.1, 1.8), 0, 1.35, false); lampe(Vector3(0, H - 1.0, 1.8), Color(1.0, 0.78, 0.52), 3.0, 8.5); lampe(Vector3(-2.6, 2.5, -L / 2 + 1.4), Color(1.0, 0.75, 0.5), 1.6, 5.5); lampe(Vector3(3.0, 2.5, -L / 2 + 1.8), Color(1.0, 0.75, 0.5), 1.4, 5.0)
	for s in [-1.0, 1.0]: for n in 3: var p := Vector3(s * (W / 2 - 0.03), 1.55, -2.0 + n * 2.9); pose("hanging_picture_frame_01", p, -s * PI / 2, 1.5, false); b(p + Vector3(-s * 0.08, 1.32, 0), Vector3(0.10, 0.05, 0.4), lait)
	_bureau(Vector3(3.6, 0, -L / 2 + 0.05)); _ardoise(Vector3(1.5, 1.8, -L / 2 + 0.04), ["CE SOIR", "Entrecôte   45 €", "Homard      78 €", "Tarte       12 €"])
	_personne("Business_Male_05", Vector3(-1.9, 0, z - 0.75), 0.0, "", "caisse"); _personne("Business_Female_01", Vector3(1.9, 0, 2.6), 2.4, "ecoute"); _clientele(7)

# ───── le barbier : trois fauteuils devant trois miroirs
func _coiffeur() -> void:
	_murs(mat("damier", Color(0.70, 0.70, 0.72), 0.7, 0.25), mat("brique_claire", _ton(Color(0.62, 0.62, 0.64)), 0.45), null, mat("", Color(0.30, 0.30, 0.32), 1, 0.9)); var chrome := mat("", Color(0.86, 0.87, 0.90), 1, 0.12, 1.0); var cu := mat("cuir", _ton(Color(0.16, 0.09, 0.07)), 1.0, 0.35); var noir := mat("", Color(0.06, 0.06, 0.07), 1, 0.4); pts.fauteuils = []
	b(Vector3(-W / 2 + 0.28, 0.82, -0.4), Vector3(0.52, 0.06, 6.4), mat("marbre_noir", Color(0.85, 0.85, 0.85), 0.7, 0.12)); b(Vector3(-W / 2 + 0.26, 0.42, -0.4), Vector3(0.46, 0.76, 6.4), mat("boiserie", Color(0.28, 0.17, 0.12), 0.8), true)
	for i in 3:
		var z := -2.6 + i * 2.2; b(Vector3(-W / 2 + 0.03, 1.62, z), Vector3(0.05, 1.30, 1.10), noir); _glace(-W / 2 + 0.075, 1.62, z, Vector2(1.0, 1.20)); for s in [-1.0, 1.0]: b(Vector3(-W / 2 + 0.09, 1.62, z + s * 0.60), Vector3(0.05, 1.15, 0.05), lum(Color(1.0, 0.92, 0.80), 3.6))
		lampe(Vector3(-W / 2 + 0.7, 1.9, z), Color(1.0, 0.90, 0.78), 1.5, 3.6)
		for n in 5: cyl(Vector3(-W / 2 + 0.16 + 0.1 * (n % 2), 0.94, z - 0.35 + n * 0.15), 0.026, 0.17, mat("", [Color(0.10, 0.35, 0.55), Color(0.85, 0.82, 0.75), Color(0.55, 0.12, 0.08), Color(0.12, 0.12, 0.13), Color(0.70, 0.50, 0.15)][n], 1, 0.2))
		var p := Vector3(-W / 2 + 1.55, 0, z); pose("m:siege_barbier", p, -PI / 2, 1.0, false); mur(p + Vector3(0, 0.6, 0), Vector3(0.6, 1.2, 0.6))
		pts.fauteuils.append(p); if i < 2: continue
	places.append({"p": pts.fauteuils[1], "r": -PI / 2, "pris": true}); _personne(_client(), pts.fauteuils[0], -PI / 2, "assis_bas"); _personne("Male_Adult_13", pts.fauteuils[0] + Vector3(0.62, 0, 0.12), -PI / 2, "coiffe", "caisse"); _personne("Male_Adult_04", Vector3(0.6, 0, -L / 2 + 1.4), 0.2, "", "")
	pts.comptoir = Vector3(-W / 2 + 2.45, 0, -0.4); pts.reveil = Vector3(-W / 2 + 2.6, 0, -0.4)
	# l'attente et l'enseigne qui tourne
	pose("sofa_02", Vector3(W / 2 - 0.55, 0, 1.6), -PI / 2, 1.0); pose("modern_coffee_table_01", Vector3(W / 2 - 1.6, 0, 1.6), PI / 2, 0.8, false); _tiroir(Vector3(W / 2 - 0.55, 1.02, -1.5)); b(Vector3(W / 2 - 0.45, 0.5, -1.6), Vector3(0.7, 1.0, 1.5), mat("boiserie", Color(0.28, 0.17, 0.12), 0.8), true); b(Vector3(W / 2 - 0.45, 1.01, -1.6), Vector3(0.78, 0.04, 1.56), noir)
	var e := MeshInstance3D.new(); var ce := CylinderMesh.new(); ce.bottom_radius = 0.09; ce.top_radius = 0.09; ce.height = 0.62; e.mesh = ce; var sh := ShaderMaterial.new(); var s0 := Shader.new(); s0.code = "shader_type spatial; void fragment(){ float a = fract(UV.x * 1.0 + UV.y * 2.0); vec3 c = a < 0.25 ? vec3(0.8,0.05,0.05) : (a > 0.5 && a < 0.75 ? vec3(0.05,0.12,0.6) : vec3(0.95)); ALBEDO = c; EMISSION = c * 0.7; ROUGHNESS = 0.15; }"; sh.shader = s0; e.material_override = sh; e.position = Vector3(W / 2 - 0.2, 1.9, L / 2 - 1.0); add_child(e); tourne.append(e); for y in [1.56, 2.24]: cyl(Vector3(W / 2 - 0.2, y, L / 2 - 1.0), 0.11, 0.07, chrome)
	_neon(Vector3(W / 2 - 0.05, 2.25, 1.6), -PI / 2, "BARBER 21" if graine == 0 else _nom_neon(), 0.36 if graine == 0 else 0.26, Color(0.35, 0.75, 1.0)); _bureau(Vector3(-1.6, 0, -L / 2 + 0.05)); for i in 3: b(Vector3(1.0, H - 0.03, -2.6 + i * 2.6), Vector3(0.12, 0.04, 1.5), lum(Color(1.0, 0.95, 0.88), 3.4)); lampe(Vector3(1.0, H - 0.5, -2.6 + i * 2.6), Color(1.0, 0.94, 0.86), 2.8, 7.0)

# ───── la salle de sport
func _sport() -> void:
	H = 4.4; _murs(mat("caoutchouc", Color(0.95, 0.95, 1.0), 0.6, 0.9), mat("beton", Color(0.78, 0.77, 0.75), 0.3), null, mat("", Color(0.20, 0.20, 0.21), 1, 0.9)); var acier := mat("", Color(0.72, 0.73, 0.76), 1, 0.25, 1.0); var noir := mat("", Color(0.05, 0.05, 0.055), 1, 0.6); var cu := mat("cuir", Color(0.12, 0.12, 0.13), 1.0, 0.45); var or_ := mat("", Color(0.92, 0.55, 0.05), 1, 0.45)
	b(Vector3(-W / 2 + 0.03, 1.5, -1.0), Vector3(0.04, 2.4, 9.0), noir); _glace(-W / 2 + 0.056, 1.5, -1.0, Vector2(8.96, 2.36)); b(Vector3(-W / 2 + 0.5, 2.95, -1.0), Vector3(0.02, 0.0, 0.0), noir)
	# les bancs de développé couché
	pts.bancs = []
	for i in 3:
		var p := Vector3(-W / 2 + 2.6, 0, -5.6 + i * 2.7); pose("m:banc_muscu", p + Vector3(-0.08, 0, 0), PI / 2, 1.0, false); mur(p + Vector3(0, 0.3, 0), Vector3(1.2, 0.6, 0.35))
		var n := Gestes.objet("barre"); n.rotation.y = PI / 2; add_child(n); for x: GeometryInstance3D in n.get_children(): x.layers = 1
		n.position = p + Vector3(-0.55, 1.10, 0); barres.append({"n": n, "p": n.position}); pts.bancs.append(p)
	# les tapis de course, face au mur du fond
	pts.tapis = []
	for i in 4:
		var p := Vector3(0.8 + i * 1.5, 0, -L / 2 + 2.0); pose("m:tapis_course", p + Vector3(0, 0, 0.05), 0.0, 1.0, false)
		mur(p + Vector3(0, 0.7, -0.65), Vector3(0.75, 1.4, 0.15)); pts.tapis.append(p + Vector3(0, 0.2, 0.05))
	# au milieu : râteliers et bancs inclinés
	pts.halt = [Vector3(-0.6, 0, -0.65), Vector3(2.0, 0, -2.55)]
	for i in 2: pose("m:halteres", Vector3(-0.6 + i * 2.6, 0, -1.6), PI if i else 0.0); pose("m:incline", Vector3(-0.6 + i * 2.6, 0, 0.6 if i == 0 else -3.6), 0.35 if i else PI - 0.3)
	# les sacs de frappe
	pts.sacs = []
	b(Vector3(3.6, 3.5, 3.0), Vector3(5.4, 0.12, 0.12), noir); for x in [1.0, 6.2]: b(Vector3(x, 1.75, 3.0), Vector3(0.12, 3.5, 0.12), noir, true)
	for i in 3:
		var n := Node3D.new(); n.position = Vector3(2.0 + i * 1.6, 3.45, 3.0); add_child(n); var sf := Materiel.poser(n, "sac_frappe", Vector3(0, -2.25, 0), i * 1.3, 1.36, 1); Materiel.teindre(sf, [Color(1.5, 0.5, 0.5), Color(0.5, 0.5, 0.55), Color(1.3, 1.1, 1.0)][i])
		sacs.append({"n": n, "choc": 0.0}); pts.sacs.append(Vector3(n.position.x, 0, 3.0)); mur(Vector3(n.position.x, 1.5, 3.0), Vector3(0.36, 1.4, 0.36))
	# le râtelier d'haltères, les disques, les tapis de sol
	for y in 2:
		b(Vector3(W / 2 - 0.35, 0.45 + y * 0.42, -1.0), Vector3(0.40, 0.04, 3.6), acier); for i in 9: var p := Vector3(W / 2 - 0.35, 0.55 + y * 0.42, -2.6 + i * 0.40); var r := 0.05 + i * 0.006; cyl(p, 0.015, 0.3, acier, Basis(Vector3.FORWARD, PI / 2)); for s in [-1.0, 1.0]: cyl(p + Vector3(s * 0.11, 0, 0), r, 0.11, noir, Basis(Vector3.FORWARD, PI / 2))
	mur(Vector3(W / 2 - 0.35, 0.6, -1.0), Vector3(0.5, 1.2, 3.7)); for i in 5: cyl(Vector3(-W / 2 + 0.35, 0.24, 4.2 + i * 0.10), 0.24, 0.06, [noir, or_][i % 2], Basis(Vector3.RIGHT, PI / 2))
	# le coin étirements : tapis épais, tapis roulés, ballons, kettlebells
	for i in 3: mou(Vector3(-4.6 + i * 1.3, 0.022, 4.9), Vector3(0.72, 0.045, 1.85), mat("", [Color(0.20, 0.40, 0.62), Color(0.60, 0.20, 0.17), Color(0.26, 0.46, 0.34)][i], 1, 0.85), 0.03 * (i - 1), 0.002)
	for i in 4: cyl(Vector3(-W / 2 + 0.28, 0.09 + 0.15 * (i / 3), 5.4 + (i % 3) * 0.19 + (0.09 if i == 3 else 0.0)), 0.085, 0.72, mat("", [Color(0.20, 0.40, 0.62), Color(0.62, 0.20, 0.18), Color(0.30, 0.32, 0.36), Color(0.24, 0.50, 0.34)][i], 1, 0.85), Basis(Vector3.FORWARD, PI / 2))
	for i in 3: boule(Vector3(-5.4 + i * 0.75, [0.30, 0.34, 0.27][i], 6.9), [0.30, 0.34, 0.27][i], mat("", [Color(0.16, 0.36, 0.62), Color(0.55, 0.56, 0.60), Color(0.72, 0.34, 0.08)][i], 1, 0.38))
	for i in 6: var kb := Vector3(-W / 2 + 0.45, 0, 2.3 + i * 0.30); var kr := 0.085 + i * 0.008; boule(kb + Vector3(0, kr * 0.95, 0), kr, noir); anneau(kb + Vector3(0, kr * 2.05, 0), kr * 0.42, kr * 0.66, acier, PI / 2); cyl(kb + Vector3(0, kr, 0), kr * 1.03, 0.022, [or_, mat("", Color(0.15, 0.35, 0.7), 1, 0.4), mat("", Color(0.6, 0.1, 0.1), 1, 0.4)][i % 3])
	# la cage à tractions, les caisses de saut, les casiers, la fontaine, les affiches
	pose("m:traction", Vector3(-1.6, 0, -L / 2 + 0.32), 0.0, 1.0, false); for i in 3: var h := 0.3 + i * 0.18; b(Vector3(-4.6 + i * 1.05, h / 2, -L / 2 + 0.75), Vector3(0.75, h, 0.6), mat("bois", Color(0.92, 0.76, 0.54), 0.8, 0.6), true)
	for i in 8: var x := W / 2 - 0.32; var zc := 4.05 + i * 0.36 - 1.4; b(Vector3(x, 0.98, zc), Vector3(0.5, 1.9, 0.35), mat("metal", [Color(0.24, 0.27, 0.32), Color(0.72, 0.38, 0.06)][int(i % 4 == 1)], 0.7, 0.45, 0.4), true); for k in 4: b(Vector3(x - 0.252, 1.62 + k * 0.035, zc), Vector3(0.006, 0.012, 0.20), noir); b(Vector3(x - 0.256, 1.05, zc + 0.12), Vector3(0.02, 0.09, 0.025), acier)
	for i in 3: b(Vector3(-W / 2 + 0.03, 2.1, 4.6 + i * 1.25), Vector3(0.02, 1.3, 0.92), mat("tableaux", Color(0.8, 0.8, 0.8), 0.55 + i * 0.1))
	pose("m:pachira_aquatica_01", Vector3(W / 2 - 0.6, 0, L / 2 - 0.6), 0.5, 1.4); pose("m:pachira_aquatica_01", Vector3(-W / 2 + 0.6, 0, L / 2 - 0.5), 1.9, 1.2); pose("painted_wooden_bench", Vector3(W / 2 - 1.15, 0, 4.0), -PI / 2); pose("boombox", Vector3(W / 2 - 2.1, 1.09, L / 2 - 1.9), PI, 0.8, false)
	# l'accueil
	b(Vector3(W / 2 - 1.5, 0.52, L / 2 - 1.9), Vector3(2.0, 1.04, 0.6), mat("", Color(0.10, 0.10, 0.11), 1, 0.4), true); b(Vector3(W / 2 - 1.5, 1.06, L / 2 - 1.9), Vector3(2.1, 0.05, 0.7), mat("bois", Color(0.72, 0.55, 0.36), 0.8)); b(Vector3(W / 2 - 1.5, 0.55, L / 2 - 2.21), Vector3(1.6, 0.06, 0.02), lum(Color(1.0, 0.55, 0.08), 2.4)); _tiroir(Vector3(W / 2 - 1.0, 1.09, L / 2 - 1.9)); pts.comptoir = Vector3(W / 2 - 1.6, 0, L / 2 - 2.8)
	_neon(Vector3(1.4, 3.35, -L / 2 + 0.06), 0, "LA FORGE", 0.85, Color(1.0, 0.45, 0.08)); _ecrit(Vector3(W / 2 - 0.06, 2.6, 1.5), "ENCORE UNE", 0.5, Color(0.95, 0.93, 0.88), 1, -PI / 2)
	for i in 4: for x in [-3.6, 2.6]: b(Vector3(x, H - 0.35, -5.6 + i * 3.8), Vector3(0.14, 0.05, 1.8), lum(Color(0.92, 0.96, 1.0), 3.6)); lampe(Vector3(x, H - 0.8, -5.6 + i * 3.8), Color(0.92, 0.96, 1.0), 3.4, 9.0).light_specular = 0.2
	_personne("Sports_Female_02", Vector3(W / 2 - 1.6, 0, L / 2 - 1.2), PI, "", "caisse"); _personne("Sports_Male_02", pts.tapis[1], PI, "", "", 3.3); _personne("Female_Adult_09", pts.tapis[3], PI, "", "", 1.6); var d := _personne("Male_Adult_05", pts.bancs[2] + Vector3(1.05, 0.42, 0), PI / 2, "developpe"); d.banc = 2; _personne("Sports_Male_03", pts.sacs[2] + Vector3(0, 0, 0.72), PI, "boxe").sac = 2
	pts.reveil = pts.entree

## le banc : où sont les pieds de celui qui s'y couche, la tête du côté de la barre
func couche(i: int) -> Vector3: return (pts.bancs[i] as Vector3) + Vector3(1.05, 0, 0)
func lever(i: int, _a: float) -> void: barres[i].n.visible = false      # elle est dans les mains (perso.gd `_barre`)
func reposer(i: int) -> void: barres[i].n.visible = true
var _im := 0
func _process(dt: float) -> void:
	_miroirs()
	_im += 1; if _im == 4: _reflets()   # la photo des reflets attend que les lampes soient allumées
	t += dt; for m in tourne: m.rotation.y += dt * 0.7
	for s in sacs: s.choc = maxf(0, s.choc - dt * 2.0); s.n.rotation.x = -sin(t * 9.0) * 0.10 * s.choc
	var ca := get_viewport().get_camera_3d(); var oe := ca.global_position - global_position if ca else Vector3.ZERO; var av := -ca.global_basis.z if ca else Vector3.ZERO; var gi := 0; var dt0 := dt
	for q in gens:
		gi += 1; var ve: Vector3 = q.p - oe; dt = dt0
		if gens.size() > 30 and _im > 30 and (ve.length() > 15.0 or ve.length() > 4.0 and ve.dot(av) < 0):   # loin ou dans le dos : une image sur quatre suffit
			if (gi + _im) % 4: continue
			dt = dt0 * 4.0
		var e := {"x": q.p.x, "y": q.p.y, "z": q.p.z, "yaw": q.r, "an": q.an, "mv": q.mv}; var ph: float = t + q.ph
		if peur and q.an not in ["assis", "assis_bas"]: e.an = "panic"; e.mv = 0.0; e.y = 0.0
		elif q.has("banc"): e.lev = 0.5 - 0.5 * cos(ph * 2.2); lever(q.banc, e.lev)
		elif q.has("sac"): var c := fposmod(ph, 0.62) / 0.36; e.coup = clampf(1.0 - absf(c * 2.0 - 1.0), 0, 1); e.main = int(ph / 0.62) % 2; if e.coup > 0.8: sacs[q.sac].choc = 1.0
		q.n.vivre(e, dt, false)
