class_name Ville extends Node3D
## La ville de Valmère, 26 × 20 pâtés de maisons (2,2 × 1,2 km) : bâtiments, rues, fleuve, ciel, heure du jour. Aucune règle du jeu ici (voir jeu_ville.gd).
## Modèles : tools/art/ville_modeles.py ; tout le reste est posé ici, toujours pareil (hasard fixe).
const NX := 26
const NZ := 20
const PX := 84.0
const PZ := 62.0
const OX := -1092.0
const OZ := -558.0
const HX := 1092.0       # demi-largeur ; la ville va de OZ (nord) à ZS (sud)
const ZS := 682.0
const BX := 33.0       # demi-îlot, sans son trottoir
const BZ := 22.0
const TR := 3.5        # trottoir
const RIV := 10         # la rangée du fleuve
const PONTS := [2, 6, 9, 12, 15, 18, 21, 24]
## la silhouette de la ville : « . » n'est pas la ville mais la campagne qui rentre dedans (ni rue ni maison). R pavillons, V villas, H vieille ville, T tours, L grands ensembles, P parc, I usines et entrepôts, K casino, M musée, C église, G gare, N quartier de la nuit
const PLAN := ["......RRRRR......RRRRR....",
	"....LRRRRRRRR...RRRRVVV...",
	"...LRRCRRRRRRR.HRRRRVVVV..",
	"..PLLRRRRRRRRRRVVVVVVVVVV.",
	".LLLLLRRMHHHHHHHVVPVVVPVVV",
	"LCLLHLRLHHPHHTHHHHVVTTHVV.",
	".LLLHHLLHHHHHTTHPHHVTTTHH.",
	"LLHHHHLPHHCHHTHHHHHHTTPTHH",
	"LPHHHHHHHHHHPHHHHPHHTTTTHH",
	"HHHHHHHHHHHHHHHHHHHHHTTHHH",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"IIIIIIIIKHHPHHHHHHHHHHNNHH",
	"IIIIIIIIHHHHHHLHHHHGHNNNH.",
	".IIIIIIIHHHHLHHHLHHLLHNN..",
	"..IIIIIIIIRRRRRRRRRRRRL...",
	"...IIIIIRRRRRRLLRRRRRRLP..",
	"..IIIIILLLRRRRPRRRRRRLLLL.",
	"..IIIPILLPLRR..RRRRRRRLCL.",
	"...IIIILLLL....RRCRRRRL...",
	".....IIRRR.......RRRRR...."]
const LIEUX := {"laverie": [8, 6], "boulangerie": [11, 4], "epicerie": [8, 8], "tabac": [8, 13], "friperie": [11, 6], "station": [18, 11], "pharmacie": [14, 5], "bar": [11, 13], "caviste": [14, 7], "telephonie": [14, 13], "preteur": [14, 11], "change": [17, 5], "agence": [10, 9], "faubourg": [13, 12], "boreale": [19, 8], "delorme": [18, 6], "bijouterie": [17, 7], "banque": [17, 12], "planque": [13, 8], "garage": [7, 12], "tailleur": [15, 8], "concession": [16, 9], "neon": [22, 11], "velvet": [22, 12], "c_comptoir": [20, 11], "c_lavage": [3, 12], "c_resto": [11, 8], "c_salon": [9, 8], "c_auto": [4, 13], "c_mode": [18, 9], "c_jeux": [21, 13], "c_hotel": [24, 8], "hangar": [3, 16], "avocat": [19, 7],
	"kebab": [10, 8], "burger": [14, 8], "cafe": [12, 7], "sport": [14, 9], "port": [4, 11], "fourriere": [5, 12]}
const ENS := {"laverie": ["LAVOMATIQUE", "2f6f9a"], "boulangerie": ["AU BON LEVAIN", "8a4b1d"], "epicerie": ["ÉPICERIE DES HALLES", "2d6a3c"], "tabac": ["TABAC DU PORT", "9c2a22"], "friperie": ["DEUXIÈME MAIN", "7a3f78"], "station": ["STATION DE L’EST", "b0441c"], "pharmacie": ["PHARMACIE ROYALE", "1f7a4d"], "bar": ["LE ZINC", "3a2f28"], "caviste": ["LA CAVE DU PALAIS", "5b1626"], "telephonie": ["PHONÉO", "1c3f8f"], "preteur": ["CRÉDIT DU PONT", "6b5a1e"], "change": ["CHANGE ROYAL", "123a5c"], "agence": ["CRÉDIT VALMÈRE", "0e3b30"], "faubourg": ["CAISSE DU FAUBOURG", "6b2a1c"], "boreale": ["BANQUE BORÉALE", "0a3a66"], "delorme": ["MAISON DELORME", "17130f"], "bijouterie": ["AURÈLE & FILS", "14202e"], "banque": ["BANQUE CENTRALE", "20242c"], "planque": ["ATELIER FERMÉ", "33363b"], "garage": ["GARAGE MIRKO", "c0721c"], "tailleur": ["CHEZ LISON, TAILLEUR", "5a2446"], "concession": ["PRESTIGE AUTOMOBILES", "101418"],
	"neon": ["NÉON", "c2188f"], "velvet": ["LE VELVET", "5a1030"], "c_comptoir": ["LE COMPTOIR", "4a2c18"], "c_lavage": ["LAVAGE EXPRESS", "1d6fa5"], "c_resto": ["CHEZ MARIUS", "7c1f24"], "c_salon": ["BARBER 21", "1b1b20"], "c_auto": ["GARAGE DU CANAL", "a8581c"], "c_mode": ["MAISON ROZE", "2b2b33"], "c_jeux": ["SALLE DE JEUX LUCKY", "6a1d7a"], "c_hotel": ["HÔTEL TERMINUS", "1f3550"], "hangar": ["HANGAR 9", "33363b"], "avocat": ["CABINET FERRAND", "1c2b3a"],
	"kebab": ["ISTANBUL GRILL", "8a1a12"], "burger": ["BURGER ROYAL", "c07a12"], "cafe": ["CAFÉ DU MARCHÉ", "1f4a36"], "sport": ["LA FORGE, SPORT", "26262b"], "port": ["DOCKS DE VALMÈRE", "14384f"], "fourriere": ["FOURRIÈRE MUNICIPALE", "1d3f7a"]}
const ENS2 := [["COIFFURE", "7a2d4a"], ["LIBRAIRIE", "2c4a35"], ["PRESSING", "2b5d86"], ["OPTIQUE", "23303f"], ["FLEURS", "45703a"], ["ANTIQUITÉS", "5a4326"], ["JOUETS", "a8481f"], ["PHOTO", "3a3a42"], ["CHAUSSURES", "6a3a24"], ["MUSIQUE", "54306e"], ["VÉLOS", "2f6e6a"], ["CRÊPERIE", "9a7420"], ["TRAITEUR", "7c1f24"], ["MERCERIE", "6d4a63"], ["QUINCAILLERIE", "3d4c58"], ["PRIMEUR", "4d7a26"]]
const FASCIA := {"ang2": [0.0, 3.33, 9.9, 0.92, 0.10], "gui1": [-0.05, 3.18, 6.4, 0.62, 0.24]}   # où va l'enseigne : x, y, largeur, hauteur, avancée
const VIEUX := ["tro1", "tro2", "tro3", "tro6", "tro8", "ang1", "niv1", "monc", "tro7a", "troc", "gui1"]
const PIERRE := ["bdx1", "mons2a", "niv9", "ang2", "gui1", "troc", "bdx2", "niv2", "mons2b", "monc"]
const COINV := ["tro7b", "bouc", "tro2", "mons2b"]
const COINP := ["bdx1", "bdx1", "mons2b", "bdx2"]
static var MES := {}     # modèle -> Mesh
static var MAT := {}     # matière -> ShaderMaterial
static var T := {}       # ville_bat.json
static var RUE := {}
var bats: Array = []
var lieux := {}          # nom du lieu -> bâtiment
var places: Array = []   # places de stationnement : [x, z, cap, îlot]
var conteneurs: Array = []   # ceux qu'on peut ouvrir : {i, p}
var projecteurs: Array = []  # allumés la nuit
var basket := {}             # {tir, panier, cap}
var engins: Array = []       # tracteurs, chariot, petit avion : [modèle, décor, place, cap] (engins.gd)
var skate := Vector3.ZERO
var g := RandomNumberGenerator.new()
var env: Environment
var soleil := DirectionalLight3D.new()
var ciel := ShaderMaterial.new()
var heure := 17.6
var jour := 1
var _series := {}
var bouscule := Bouscule.new()
var ou: Node3D            # le morceau de ville en cours de construction
var blocs := {}           # îlot -> {n: nœud, c: centre, loin}
var _num := 0
func _aj(n: Node) -> void:
	if _pl and n is Node3D: n.transform = fr(n.position) * n.transform
	(ou if ou else self).add_child(n)
var _murs := {}
var _t_ciel := 0.0
var corps_murs: Array = []

static func col(x: float) -> int: return int(floor((x - OX) / PX))
static func rang(z: float) -> int: return int(floor((z - OZ) / PZ))
static func _c(c: int, r: int) -> Vector3: return Vector3(OX + (c + 0.5) * PX, 0, OZ + (r + 0.5) * PZ)      # à plat (voir Pli)
static func centre(c: int, r: int) -> Vector3: return Pli.monde(_c(c, r))
static func dans(c: int, r: int, d: Vector3) -> Vector3: return repere(c, r) * (_c(c, r) + d) if rigide(c, r) else Pli.monde(_c(c, r) + d)      # un endroit d'un pâté de maisons
static func case(p: Vector3) -> Vector2i: var q := Pli.plat(p); return Vector2i(col(q.x), rang(q.z))
## les pâtés de maisons d'un seul tenant (place, gare, hôpital, usines…) : posés d'un bloc, sans suivre la courbe
static func rigide(c: int, r: int) -> bool: return PLAN[r][c] in "PTCKMGI" or Services.de(c, r) != ""
static func repere(c: int, r: int) -> Transform3D: return Pli.cadre(_c(c, r))
var _ici := Vector2i.ZERO      # le pâté de maisons en construction
var _pl := false; var _bloc = null      # en train de construire à plat ; le repère du pâté de maisons d'un seul tenant
func fr(p: Vector3) -> Transform3D: return Transform3D.IDENTITY if not _pl else _bloc if _bloc != null else Pli.cadre(p)
func ici_(p: Vector3) -> Vector3: return fr(p) * p
func ancrer(o: Dictionary) -> Dictionary:      # un lieu écrit à plat : à sa vraie place
	var T_ := fr(o.p); o.p = T_ * (o.p as Vector3); o.porte = T_ * (o.porte as Vector3); o.r = o.r + T_.basis.get_euler().y; o.dir = T_.basis * (o.dir as Vector3); return o
## la campagne : hors du plan, ou un creux de la silhouette
static func vide(c: int, r: int) -> bool: return c < 0 or r < 0 or c >= NX or r >= NZ or PLAN[r][c] == "."
## un carrefour de la ville : au moins un pâté de maisons le touche
static func carrefour(n: Vector2i) -> bool: return not (vide(n.x, n.y) and vide(n.x - 1, n.y) and vide(n.x, n.y - 1) and vide(n.x - 1, n.y - 1))
## tout autour, rien que des maisons : ni bord de ville ni campagne
static func dedans_(n: Vector2i) -> bool: return not (vide(n.x, n.y) or vide(n.x - 1, n.y) or vide(n.x, n.y - 1) or vide(n.x - 1, n.y - 1))
const RIVE := 35.0      # aux deux bouts du fleuve, les quais dépassent un peu
## à combien de mètres de la ville est ce point du plan (0 : dedans ; 99 : loin). Les pâtés de maisons du bord ont leur rue de l'autre côté : elle va jusqu'à 8,5.
static func marge(x: float, z: float) -> float:
	var c := col(x); var r := rang(z); if not vide(c, r): return 0.0
	var m := 99.0
	for j in range(maxi(r - 1, 0), mini(r + 2, NZ)): for i in range(maxi(c - 1, 0), mini(c + 2, NX)):
		if PLAN[j][i] == ".": continue
		var ex := RIVE if j >= RIV - 1 and j <= RIV + 1 else 0.0; var a := OX + i * PX - (ex if i == 0 else 0.0); var b := OX + (i + 1) * PX + (ex if i == NX - 1 else 0.0)
		m = minf(m, Vector2(maxf(0.0, maxf(a - x, x - b)), maxf(0.0, maxf(OZ + j * PZ - z, z - OZ - (j + 1) * PZ))).length())
	return m
static func ilot(x: float, z: float) -> String:   # la lettre du pâté de maisons
	var q := Pli.plat(Vector3(x, 0, z)); var c := col(q.x); var r := rang(q.z); return PLAN[r][c] if c >= 0 and c < NX and r >= 0 and r < NZ else ""
## hauteur du sol : chaussée 0, trottoirs et îlots 0,13
static func sol(x: float, z: float) -> float:
	var e := Pli.plat(Vector3(x, 0, z)); if marge(e.x, e.z) > 8.5: return Dehors.sol(x, z)
	x = e.x; z = e.z; var H := -e.y; if H > 90.0: H = 0.0
	if vide(col(x), rang(z)): return H + (0.13 if absf(x) > HX + 8.5 else 0.0)
	var qx := absf(fposmod(x - OX, PX) - PX / 2); var qz := absf(fposmod(z - OZ, PZ) - PZ / 2)
	if rang(z) == RIV and qz < 22.0: var pr := fposmod(x - OX + PX / 2, PX) - PX / 2; return H + (0.13 if absf(pr) > 5.5 else 0.0)
	if qx < BX + TR and qz < BZ + TR and not (qx > BX + TR - 3.0 and qz > BZ + TR - 3.0 and Vector2(qx - BX - TR + 3.0, qz - BZ - TR + 3.0).length() > 3.0): return H + 0.13
	if qx > 34.0 and qz > 23.0: var k := Vector2i(roundi((x - OX) / PX), roundi((z - OZ) / PZ)); if Pli.ronds.has(k) and Vector2(e.x - OX - k.x * PX, e.z - OZ - k.y * PZ).length() < 3.4: return H + 0.16
	return H

func _ready() -> void:
	name = "Ville"; Pli.charger(); _charger(); _ciel(); _sols()
	for r in NZ: for c in NX:
		g.seed = hash("valmere %d %d" % [c, r]); _num = (r * NX + c) * 100; _ici = Vector2i(c, r); ou = Node3D.new(); add_child(ou); blocs[_ici] = {"n": ou, "c": centre(c, r), "loin": 620.0 if PLAN[r][c] in "RIP" else 900.0}; if PLAN[r][c] == ".": continue
		_pl = true; _bloc = repere(c, r) if rigide(c, r) else null; _ilot(c, r, PLAN[r][c]); _pl = false; _bloc = null
	for q in places: _placer(q)
	_societes(); _repaires(); g.seed = 1912; ou = null; _quais(); _rives(); _lointain()
	_feux(); _terrasses(); bouscule.poteaux = poteaux
	for k in Pli.ronds: _rond_point(k)
	for k in _series: _semer(k)
	_series.clear(); add_child(bouscule); regler_heure(heure)
func _placer(q: Array) -> void:      # une place de parking écrite à plat
	if q[3].x < 0 or q[3].y < 0 or q[3].x >= NX or q[3].y >= NZ or q.size() > 6: return
	var p := Vector3(q[0], 0, q[1]); var T_ := repere(q[3].x, q[3].y) if q.size() > 4 else Pli.cadre(p); p = T_ * p; q[0] = p.x; q[1] = p.z; q[2] = wrapf(q[2] + T_.basis.get_euler().y, -PI, PI)
## chaque immeuble de bureaux abrite une société, avec sa plaque près de la porte
func _societes() -> void:
	var n := 0; var K := Acces.BOITES.keys()
	for o in bats:
		if o.genre != "bureau": continue
		o.boite = K[n % 4]; n += 1; var S: Dictionary = Acces.BOITES[o.boite]; if o.nom == "TOUR VALMÈRE": o.boite = "credit"; S = Acces.BOITES.credit
		ou = blocs[Vector2i(int(o.id - 1) / 100 % NX, int(o.id - 1) / 100 / NX)].n; var nom: String = o.nom; var x: Vector3 = Basis(Vector3.UP, -o.r) * (o.porte - o.p); enseigne(o, (S.n as String).to_upper(), S.coul, x.x + 1.75, 2.15, 1.7, 0.42, 0.10); if nom: o.nom = nom
static func quartier(x: float, z: float) -> String:
	if not Dehors.dedans(x, z): return ("Golf de Montrevel" if Golf.dans(x, z) else "La campagne") if not Aeroport.dans(x, z) else "Aéroport"
	var e := case(Vector3(x, 0, z)); var r := e.y; var c := e.x; var k := ilot(x, z)
	if vide(c, r):      # la rue du bord : le pâté de maisons d'à côté
		var q := Pli.plat(Vector3(x, 0, z)); var m := 1e9
		for j in range(r - 1, r + 2): for i in range(c - 1, c + 2): if not vide(i, j): var d := _c(i, j) - q; d.y = 0; var l := maxf(absf(d.x) / PX, absf(d.z) / PZ); if l < m: m = l; e = Vector2i(i, j)
		r = e.y; c = e.x; k = PLAN[clampi(r, 0, NZ - 1)][clampi(c, 0, NX - 1)]
	if k == "P":   # un parc suit ses voisins
		var i := c; while i > 0 and PLAN[r][i] in "P.": i -= 1
		while i < NX - 1 and PLAN[r][i] in "P.": i += 1
		k = PLAN[r][i]
	return "Le fleuve" if r == RIV else ("Quartier de la nuit" if k == "N" else ("Zone industrielle" if k == "I" else ("Les Hauts" if k == "V" else ("Centre d’affaires" if k == "T" and c > 16 or c >= 20 and r in [5, 6, 7, 8, 9] else ("Cité des Peupliers" if c < 6 and r < 10 else ("Les Acacias" if r < 4 else ("Vieille ville" if r < 10 else ("Rive sud" if r < 15 else "Les Jardins"))))))))
const GROS := {"souveraine": [13, 6], "casinof": null, "raffinerie": [2, 13], "r_loups": [7, 13], "r_freres": [17, 13], "r_cercle": [23, 9]}      # les très gros coups : le pâté de maisons (le casino a déjà le sien, « K » du plan)
static func quartier_de(lieu: String) -> String:
	var q = LIEUX.get(lieu, GROS.get(lieu)); if lieu == "casinof": for z in PLAN.size(): if "K" in PLAN[z]: q = [PLAN[z].find("K"), z]
	if q == null: return ""
	var c: Vector3 = centre(q[0], q[1]); return quartier(c.x, c.z)
func _charger() -> void:
	if T: return
	T = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_bat.json"))
	MAT = matieres(T._mat); var s: Node3D = load("res://assets/ville/batiments.glb").instantiate()
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var m := n.mesh; for k in m.get_surface_count(): m.surface_set_material(k, MAT[str(m.surface_get_material(k).resource_name).get_slice(".", 0)])
		MES[str(n.name)] = m
	s.free(); s = load("res://assets/decor/rue.glb").instantiate(); var pl := _mrue(false); var de := _mrue(true)
	for n in s.get_children(): if n is MeshInstance3D:
		var m: Mesh = (n as MeshInstance3D).mesh.duplicate(); for k in m.get_surface_count(): m.surface_set_material(k, de if "rue_d" in str(m.surface_get_material(k).resource_name) or m.surface_get_material(k) is ShaderMaterial and "rue_d" in m.surface_get_material(k).shader.resource_path else pl)
		if str(n.name).begins_with("arbre"): for k in m.get_surface_count(): var w := m.surface_get_material(k) as ShaderMaterial; if w and w.get_shader_parameter("decoupe"): w = w.duplicate(); w.set_shader_parameter("coeur", Vector3(-1.72, 5.2, -1.04) if str(n.name) == "arbre0" else Vector3(0.86, 5.0, 0.53)); m.surface_set_material(k, w)
		RUE[str(n.name)] = m
	s.free()
static func matieres(J: Dictionary) -> Dictionary:
	var r := {}
	for n in J:
		var q: Dictionary = J[n]; var m := ShaderMaterial.new(); m.shader = load("res://shaders/ville_bat%s.gdshader" % ("_t" if q.trou else "")); m.set_shader_parameter("image", load("res://assets/ville/tex/%s.webp" % n)); if n.begins_with("tour2"): m.set_shader_parameter("tour", 2 if n == "tour2_0" else 1)
		m.set_shader_parameter("rugosite", q.r); m.set_shader_parameter("metal", q.m)
		if q.n: m.set_shader_parameter("relief", load("res://assets/ville/tex/%s_n.webp" % n)); m.set_shader_parameter("relief_k", 0.9)
		r[n] = m
	return r
func _mrue(d: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/ville_rue.gdshader"); m.set_shader_parameter("decoupe", d)
	for q in [["enseignes", "rue_ens"], ["affiches", "affiches"], ["feuille", "rue_feuilles"], ["ecorce", "ecorce"], ["ecorce_n", "ecorce_n"], ["bois", "bois"], ["use", "peinture_usee"]]: m.set_shader_parameter(q[0], load("res://assets/tex/%s.webp" % q[1]))
	return m

# ───── sols, quais, ponts, eau
var _msol: ShaderMaterial
func _sols() -> void:
	_msol = ShaderMaterial.new(); _msol.shader = load("res://shaders/ville_sol.gdshader")
	for n in ["goudron", "dalles", "paves", "herbe", "gravier"]:
		_msol.set_shader_parameter(n, load("res://assets/ville/tex/s_%s.webp" % n)); if n != "gravier": _msol.set_shader_parameter(n + "_n", load("res://assets/ville/tex/s_%s_n.webp" % n))
	var zr := OZ + RIV * PZ + PZ / 2; var L := HX * 2 + 88.0; _chaussee()
	var e := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(5200, 74); e.mesh = pm; var me := ShaderMaterial.new(); me.shader = load("res://shaders/ville_eau.gdshader"); e.material_override = me; e.position = Vector3(0, -3.4, zr); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(e)
	var pierre := StandardMaterial3D.new(); pierre.albedo_texture = load("res://assets/tex/pierre.webp"); pierre.albedo_color = Color(0.8, 0.78, 0.74); pierre.uv1_triplanar = true; pierre.uv1_world_triplanar = true; pierre.uv1_scale = Vector3.ONE * 0.45; pierre.roughness = 0.9
	for s in [-1.0, 1.0]:
		_boite(Vector3(0, -2.5, zr + s * 22.25), Vector3(L, 5.0, 0.5), pierre); _boite(Vector3(0, 0.03, zr + s * 23.75), Vector3(L, 0.2, 3.5), _msol, 5.0)
		var a := -L / 2
		for i in PONTS + [99]: var b: float = OX + i * PX - 9.0 if i < 99 else L / 2; _boite(Vector3((a + b) / 2, 0.62, zr + s * 22.2), Vector3(b - a, 1.0, 0.4), pierre); mur(Vector3((a + b) / 2, 2, zr + s * 21.9), Vector3(b - a, 6, 1.2)); a = b + 18.0
	for i in PONTS:
		var x: float = OX + i * PX; _plan(Vector3(x, 0.0, zr), Vector2(11.2, 46)); _boite(Vector3(x, -0.75, zr), Vector3(18, 1.45, 44), pierre)
		for s in [-1.0, 1.0]:
			_boite(Vector3(x + s * 7.25, 0.03, zr), Vector3(3.5, 0.2, 51), _msol, 1.0); _boite(Vector3(x + s * 9.0, 0.62, zr), Vector3(0.4, 1.0, 44.6), pierre); mur(Vector3(x + s * 9.2, 2, zr), Vector3(0.6, 6, 45)); 
			for z in [-22.0, -7.4, 7.4, 22.0]: _boite(Vector3(x + s * 9.0, 0.85, zr + z), Vector3(0.75, 1.7, 0.75), pierre)
		for z in [-7.4, 7.4]: _boite(Vector3(x, -2.6, zr + z), Vector3(20, 3.6, 2.4), pierre)
func _plan(c: Vector3, t: Vector2) -> void:
	var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = t; m.mesh = p; m.position = c; m.material_override = _msol; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_instance_shader_parameter("sorte", 0.0); add_child(m)
func boite(ou: Node3D, c: Vector3, t: Vector3, mat: Material, r := 0.0) -> MeshInstance3D: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; m.mesh = b; m.position = c; m.rotation.y = r; m.material_override = mat; m.visibility_range_end = 700.0; _aj(m); return m
func _boite(c: Vector3, t: Vector3, mat: Material, sorte := -1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; m.mesh = b; m.position = c; m.material_override = mat; if sorte >= 0: m.set_instance_shader_parameter("sorte", sorte)
	_aj(m); return m
## un mur invisible (les murs sont rangés par pâté de maisons)
func mur(c: Vector3, t: Vector3, r := 0.0) -> void:
	var T_ := fr(c); c = T_ * c; r += T_.basis.get_euler().y if _pl else 0.0; var k := Vector2i(int(floor(c.x / 84.0)), int(floor(c.z / 84.0)))
	if not _murs.has(k): var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; add_child(b); _murs[k] = b
	var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = t; s.shape = x; s.transform = Transform3D(Basis(Vector3.UP, r), c); _murs[k].add_child(s); if t.x < 0.3 and t.z < 0.3: poteaux[Vector2i(roundi(c.x * 2.0), roundi(c.z * 2.0))] = s
var poteaux := {}               # ce qui arrête une voiture lente, mais qu'une rapide arrache (bouscule.gd)
## toute la chaussée, d'après la forme de la ville : fine dans les rues, rien sous les maisons
func _chaussee() -> void:
	var gx := [-8.5, -6.4, -4.3, -2.15, 0.0, 2.15, 4.3, 6.4, 8.5, 16.0, 25.0, 33.5, 42.0, 50.5, 59.0, 68.0]; var gz := [-8.5, -6.4, -4.3, -2.15, 0.0, 2.15, 4.3, 6.4, 8.5, 15.0, 23.0, 31.0, 39.0, 47.0]
	for R in range(0, NZ + 1, 2): for C in range(0, NX + 1, 2):
		var U := []; var W := []; for k in 2: for x in gx: if C + k < NX or C + k == NX and x <= 8.5: U.append(OX + (C + k) * PX + x)
		for k in 2: for z in gz: if R + k < NZ or R + k == NZ and z <= 8.5: W.append(OZ + (R + k) * PZ + z)
		if C + 2 <= NX: U.append(OX + (C + 2) * PX - 8.5)
		if R + 2 <= NZ: W.append(OZ + (R + 2) * PZ - 8.5)
		var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array(); var l := W.size()
		for x in U: for z in W: V.append(Pli.monde(Vector3(x, 0, z))); N.append(Vector3(Pli.haut(x - 1.0, z) - Pli.haut(x + 1.0, z), 2.0, Pli.haut(x, z - 1.0) - Pli.haut(x, z + 1.0)).normalized())
		for i in U.size() - 1: for j in l - 1:
			var x: float = fposmod((U[i] + U[i + 1]) / 2 - OX + PX / 2, PX) - PX / 2; var z: float = fposmod((W[j] + W[j + 1]) / 2 - OZ + PZ / 2, PZ) - PZ / 2
			if marge((U[i] + U[i + 1]) / 2, (W[j] + W[j + 1]) / 2) > 8.5: continue
			if absf(x) > 8.5 and absf(z) > 8.5 or (W[j] + W[j + 1]) / 2 > OZ + RIV * PZ + 9.0 and (W[j] + W[j + 1]) / 2 < OZ + (RIV + 1) * PZ - 9.0: continue
			var k := i * l + j; I.append_array([k, k + l, k + 1, k + 1, k + l, k + l + 1])
		if I.is_empty(): continue
		var m := MeshInstance3D.new(); m.mesh = _tisser(V, N, I); m.material_override = _msol; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_instance_shader_parameter("sorte", 0.0); add_child(m)
static func _tisser(V: PackedVector3Array, N: PackedVector3Array, I: PackedInt32Array) -> ArrayMesh:
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_INDEX] = I; var T4 := PackedFloat32Array(); T4.resize(V.size() * 4); for i in V.size(): T4[i * 4] = 1.0; T4[i * 4 + 3] = 1.0
	A[Mesh.ARRAY_TANGENT] = T4; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
static var _bord := PackedVector2Array()
func _socle(c: Vector3, sorte: float) -> void:   # l'îlot : coins arrondis, 13 cm au-dessus de la rue, courbé comme elle
	if _bord.is_empty():
		for k in 4:
			var P := []; var sx: float = [1, -1, -1, 1][k]; var sz: float = [1, 1, -1, -1][k]
			for i in 7: var a := k * PI / 2 + i * PI / 12; P.append(Vector2(sx * (BX + TR - 3.0) + cos(a) * 3.0, sz * (BZ + TR - 3.0) + sin(a) * 3.0))
			var a: Vector2 = P[-1]; var z := Vector2([-1, -1, 1, 1][k] * (BX + TR - 3.0), [1, -1, -1, 1][k] * (BZ + TR - 3.0)) + Vector2.from_angle((k + 1) * PI / 2) * 3.0; var n := 12 if k % 2 == 0 else 9
			for p in P: _bord.append(p)
			for i in range(1, n): _bord.append(a.lerp(z, float(i) / n))
	var V := PackedVector3Array(); var N := PackedVector3Array(); var I := PackedInt32Array(); var l := _bord.size(); var K := [0.0, 0.3, 0.6, 0.82, 0.90, 1.0]; var plat := rigide(col(c.x), rang(c.z))
	for k in K: for p in _bord: var x: float = c.x + p.x * k; var z: float = c.z + p.y * k; V.append(Pli.monde(Vector3(x, 0.13, z))); N.append(Vector3.UP if plat and k < 1.0 else Vector3(Pli.haut(x - 1.0, z) - Pli.haut(x + 1.0, z), 2.0, Pli.haut(x, z - 1.0) - Pli.haut(x, z + 1.0)).normalized())
	for r in K.size() - 1: for i in l: var a := r * l + i; var b := r * l + (i + 1) % l; I.append_array([a, a + l, b, b, a + l, b + l])
	var s0 := V.size()      # la bordure
	for y in [0.0, -0.22]: for i in l: var p := V[(K.size() - 1) * l + i]; var q := V[(K.size() - 1) * l + (i + 1) % l] - V[(K.size() - 1) * l + posmod(i - 1, l)]; V.append(p + Vector3(0, y, 0)); N.append(Vector3(q.z, 0, -q.x).normalized() * -1.0)
	for i in l: var a := s0 + i; var b := s0 + (i + 1) % l; I.append_array([a, a + l, b, b, a + l, b + l])
	var m := MeshInstance3D.new(); m.mesh = _tisser(V, N, I); m.material_override = _msol; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_instance_shader_parameter("sorte", sorte); (ou if ou else self).add_child(m)
## un rond-point : l'îlot de pierre, sa pelouse, et chacun son décor
func _rond_point(k: Vector2i) -> void:
	var C: Vector3 = Pli.ronds[k]; var i: int = Pli.ronds.keys().find(k); var h := RandomNumberGenerator.new(); h.seed = hash("rond %d" % i); var L := Places.Lot.new(); var R := Pli.ILE; var pi := Piece.mat("granit", Color(0.62, 0.61, 0.59), 0.4, 0.8); var he := Piece.mat("", Color(0.13, 0.24, 0.07), 1, 0.95)
	L.cyl(Vector3(0, 0.02, 0), R, 0.30, pi, Basis.IDENTITY, -1.0, 48); L.cyl(Vector3(0, 0.05, 0), R - 0.9, 0.30, Piece.mat("asphalte", Color(0.62, 0.40, 0.32), 0.3, 0.9), Basis.IDENTITY, -1.0, 48); L.cyl(Vector3(0, 0.18, 0), R - 1.7, 0.36, pi, Basis.IDENTITY, -1.0, 48); L.cyl(Vector3(0, 0.24, 0), R - 1.95, 0.34, he, Basis.IDENTITY, -1.0, 48)
	for q in 26: var a := q * TAU / 26; _ranger("buisson", Transform3D(Basis(Vector3.UP, h.randf() * TAU).scaled(Vector3.ONE * h.randf_range(0.55, 0.75)), C + Vector3(cos(a) * (R - 2.35), 0.62, sin(a) * (R - 2.35))))
	mur(C + Vector3(0, 1.0, 0), Vector3((R - 1.7) * 1.72, 2.0, (R - 1.7) * 1.0)); mur(C + Vector3(0, 1.0, 0), Vector3((R - 1.7) * 1.0, 2.0, (R - 1.7) * 1.72))
	match i % 4:
		0: _fontaine_ronde(L, pi)
		1: semer("arbre%d" % (i % 2), C + Vector3(0, 0.4, 0), h.randf() * TAU, 1.25)
		2:      # un obélisque de pierre
			var cl := Piece.mat("pierre", Color(0.88, 0.85, 0.78), 0.5, 0.8); L.b(Vector3(0, 0.75, 0), Vector3(2.0, 0.7, 2.0), pi); L.b(Vector3(0, 1.4, 0), Vector3(1.5, 0.7, 1.5), cl); L.cyl(Vector3(0, 5.0, 0), 0.72, 6.6, cl, Basis(Vector3.UP, PI / 4), 0.46, 4); L.cyl(Vector3(0, 8.65, 0), 0.46, 0.75, Piece.mat("", Color(0.85, 0.62, 0.25), 1, 0.25, 0.9), Basis(Vector3.UP, PI / 4), 0.0, 4)
		3:      # de grands anneaux de métal emmêlés
			var me := Piece.mat("", Color(0.55, 0.20, 0.10), 1, 0.45, 0.7); for q in 3: var B := Basis(Vector3.UP, q * 1.05) * Basis(Vector3.RIGHT, 1.25 - q * 0.22); var O := Vector3(0, 2.6 + q * 0.5, 0); for s in 28: var a := s * TAU / 28; var b := (s + 1) * TAU / 28; L.barre(O + B * Vector3(cos(a) * (2.1 - q * 0.35), 0, sin(a) * (2.1 - q * 0.35)), O + B * Vector3(cos(b) * (2.1 - q * 0.35), 0, sin(b) * (2.1 - q * 0.35)), 0.20, me)
	for q in 4: var a := q * PI / 2 + PI / 4; L.cyl(Vector3(cos(a) * (R - 2.9), 0.55, sin(a) * (R - 2.9)), 0.09, 0.3, Piece.lum(Color(1.0, 0.82, 0.55), 2.2))
	for d in 4:      # la flèche bleue en face de chaque rue
		var u := Vector3([1, 0, -1, 0][d], 0, [0, 1, 0, -1][d]); var c := Vector3(OX + k.x * PX, 0, OZ + k.y * PZ); var w := Pli.dir(c + u * 12.0, u); var p := w * (R - 1.45); var B := Basis(Vector3.UP, atan2(w.x, w.z)); L.cyl(p + Vector3(0, 0.75, 0), 0.035, 1.2, Piece.mat("", Color(0.6, 0.6, 0.62), 1, 0.4, 0.7)); L.b(p + Vector3(0, 1.45, 0), Vector3(1.0, 0.42, 0.04), Piece.mat("", Color(0.03, 0.15, 0.55), 1, 0.4), B)
		for s in 3: for e in [-1.0, 1.0]: L.b(p + B * Vector3(-0.28 + s * 0.28, 1.45 + e * 0.07, 0.03), Vector3(0.18, 0.05, 0.02), Piece.mat("", Color.WHITE, 1, 0.5), B * Basis(Vector3.BACK, -0.75 * e))
	Places.pose(self, L.mesh(), C, 0.0, 500.0)
func _fontaine_ronde(L: Places.Lot, pi: Material) -> void:
	var e := Piece.mat("", Color(0.05, 0.16, 0.18), 1, 0.05); for q in [[2.9, 0.75, 0.55, pi], [2.6, 0.78, 0.56, e], [0.45, 1.6, 1.1, pi], [1.45, 0.22, 1.9, pi], [1.3, 0.05, 2.0, e], [0.25, 1.0, 2.5, pi], [0.7, 0.16, 3.0, pi]]: L.cyl(Vector3(0, q[2], 0), q[0], q[1], q[3], Basis.IDENTITY, -1.0, 32)

# ───── bâtiments
## pose un bâtiment : p = milieu de la façade au sol, r = côté vers lequel il regarde
func batir(m: String, p: Vector3, r: float, genre: String, sx := 1.0, sy := 1.0, sz := 1.0, plein := true) -> Dictionary:
	var q: Dictionary = T[m]; var fond := Vector3.ZERO
	if _pl:
		if _bloc != null: p = _bloc * p; r += (_bloc as Transform3D).basis.get_euler().y
		else:      # la façade suit la rue : d'un coin à l'autre, et la porte au niveau du trottoir
			var u := Basis(Vector3.UP, r).x * float(q.t[0]) * sx / 2.0; var a := Pli.monde(p - u); var z := Pli.monde(p + u); var v := Basis(Vector3.UP, r).z * float(q.t[2]) * sz; fond = (a + z - Pli.monde(p - u - v) - Pli.monde(p + u - v)) / 2.0; var w := z - a; var hy := Pli.monde(p + Basis(Vector3.UP, r).x * float(q.porte) * sx).y; w.y = 0; p = (a + z) / 2.0; p.y = hy; r = atan2(-w.z, w.x); sx *= w.length() / (u.length() * 2.0)
			if maxf(absf(a.y - hy), absf(z.y - hy)) > 0.12: _pied(p, r, Vector3(q.t[0] * sx, 0, q.t[2] * sz))
	var b := Basis(Vector3.UP, r); var pro := b.z * float(q.t[2]) * sz      # du fond vers la façade
	if _pl and _bloc == null and fond != Vector3.ZERO: pro = fond; pro.y = 0
	if _pl: var X := _caser(p, b.x * float(q.t[0]) * sx, pro, _bloc != null); p = X[0]; sx *= X[1]; pro *= X[1]
	var t := Vector3(q.t[0] * sx, q.t[1] * sy, pro.dot(b.z)); var i := MeshInstance3D.new(); i.mesh = MES[m]; i.transform = Transform3D(Basis(b.x * sx, Vector3(0, sy, 0), pro / float(q.t[2])), p); i.layers = 1
	var h := g.randf(); var c := Color(1, 1, 1).lerp([Color(1.1, 1.0, 0.86), Color(0.9, 0.96, 1.08), Color(1.1, 0.95, 0.9), Color(0.95, 1.05, 0.92)][g.randi() % 4], g.randf() * 0.8); var l := g.randf_range(1.05, 1.35) if m not in ["eglise", "hlm", "usine", "tour2", "entrepot1"] else 0.95
	i.set_instance_shader_parameter("genre", Vector4(c.r * l, c.g * l, c.b * l, h)); i.set_instance_shader_parameter("eclairees", {"bureau": 0.25, "entrepot": 0.05, "eglise": 0.0}.get(genre, 0.5)); i.visibility_range_end = 900.0; var pl_ := _pl; _pl = false; _aj(i)
	_num += 1; var o := {"id": _num, "m": m, "p": p, "r": r, "t": t, "genre": genre, "nom": "", "porte": p + b * Vector3(q.porte * sx, 0.0, 0.0), "dir": b * Vector3(0, 0, 1), "noeud": i}
	bats.append(o); if plein: _mur_biais(p, b.x * t.x, pro, minf(t.y, 14.0))
	if t.x * t.y > 60 and m not in ["halle", "galerie", "entrepot1"]:   # cache ce qui est derrière
		var oc := OccluderInstance3D.new(); var bo := BoxOccluder3D.new(); bo.size = Vector3(t.x - 0.4, t.y * 0.62, t.z * 0.7); oc.occluder = bo; oc.transform = Transform3D(Basis(b.x, Vector3.UP, pro / t.z), p - pro / 2 + Vector3(0, t.y * 0.31, 0)); _aj(oc)
	_pl = pl_; return o
## le mur invisible d'un bâtiment dont les côtés suivent la rue (un losange)
func _mur_biais(p: Vector3, u: Vector3, v: Vector3, h: float) -> void:
	mur(p - v / 2, Vector3(1, 1, 1)); var s: CollisionShape3D = _murs[Vector2i(int(floor((p - v / 2).x / 84.0)), int(floor((p - v / 2).z / 84.0)))].get_child(-1); var P := PackedVector3Array()
	for y in [0.0, h]: for x in [-0.5, 0.5]: for z in [-0.5, 0.5]: P.append(u * x + v * z + Vector3(0, y, 0))
	var c := ConvexPolygonShape3D.new(); c.points = P; s.shape = c
## de combien un point du monde sort du pâté de maisons en construction (sur le plan carré)
func _sort(w: Vector3) -> Vector2:
	var d := Pli.plat(w) - _c(_ici.x, _ici.y); return Vector2(signf(d.x) * maxf(0.0, absf(d.x) - BX - 0.35), signf(d.z) * maxf(0.0, absf(d.z) - BZ - 0.35))
## un bâtiment qui dépasse sur la rue rentre dans son pâté ; s'il est trop grand, il rapetisse un peu. Rend [place, échelle]
func _caser(p: Vector3, u: Vector3, v: Vector3, tout: bool) -> Array:
	var e := 1.0
	for k in 14:
		var a := Vector2.ZERO; var z := Vector2.ZERO
		for q in [[-0.5, 0.0], [0.5, 0.0], [-0.5, -1.0], [0.5, -1.0], [0.0, 0.0], [0.0, -1.0], [-0.5, -0.5], [0.5, -0.5]]: var s := _sort(p + (u * q[0] + v * q[1]) * e); a = a.min(s); z = z.max(s)
		var m := maxf(maxf(z.x, z.y), maxf(-a.x, -a.y)); if m < (0.05 if tout else 0.6): break
		if a.x < 0.0 and z.x > 0.0 or a.y < 0.0 and z.y > 0.0 or k > 8: e *= 0.96
		var f := Pli.plat(p); var g_ := Pli.monde(f - Vector3(a.x + z.x, 0, a.y + z.y)); p.x = g_.x; p.z = g_.z
	return [p, e]
## le soubassement de pierre d'une maison dans une pente
func _pied(p: Vector3, r: float, t: Vector3) -> void:
	if not RUE.has("pied"): var b := BoxMesh.new(); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/pierre.webp"); m.albedo_color = Color(0.62, 0.60, 0.57); m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE * 0.5; m.roughness = 0.9; b.material = m; RUE["pied"] = b
	var B := Basis(Vector3.UP, r); _ranger("pied", Transform3D(B * Basis.from_scale(Vector3(t.x - 0.04, 3.4, t.z - 0.06)), p + B * Vector3(0, -1.66, -t.z / 2 + 0.01)))
static var _lettres := {}
var magasins: Array = []       # bars, pharmacies et supérettes où l'on entre (Magasin)
var services: Array = []       # commissariat, hôpital, caserne (Services)
var _nu := false               # rien ne pousse ici : le trottoir devant une caserne
var _nbo := 0
var _nba := 0
var _nbm := 0
func enseigne(o: Dictionary, txt: String, coul: String, x := 0.0, y := 3.4, w := 8.0, h := 0.9, av := 0.12) -> void:
	var n := Node3D.new(); n.transform = Transform3D(Basis(Vector3.UP, o.r), o.p); var pl_ := _pl; _pl = false; _aj(n); _pl = pl_; o.noeud_ens = n; var c := Color(coul); o.nom = txt
	var vit: bool = FASCIA.has(o.m) and h < 1.0 and is_equal_approx(w, FASCIA[o.m][2])   # une vraie devanture
	if vit: n.transform = o.noeud.transform; Vitrines.poser(n, o.m, o.get("vit", o.get("salle", txt)), c, FASCIA[o.m])
	var f := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(w, h, 0.16); f.mesh = b; f.position = Vector3(x, y, av); var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = 0.45; f.material_override = a
	if not vit: n.add_child(f)
	if not _lettres.has(txt): var tm := TextMesh.new(); tm.text = txt; tm.font = load("res://assets/polices/barlow-semi-condensed-latin-600-normal.woff2"); tm.font_size = 64; tm.pixel_size = 0.0085 * h; tm.depth = 0.03; _lettres[txt] = tm
	var l := MeshInstance3D.new(); l.mesh = _lettres[txt]; var la: float = l.mesh.get_aabb().size.x; if la > w * 0.92: l.scale = Vector3.ONE * (w * 0.92 / la)
	l.position = Vector3(x, y, av + 0.1); var e := StandardMaterial3D.new(); e.albedo_color = Color(0.98, 0.93, 0.82); e.emission_enabled = true; e.emission = Color(1.0, 0.86, 0.62); e.emission_energy_multiplier = 0.9; l.material_override = e; n.add_child(l)
	for m: GeometryInstance3D in ([l] if vit else [f, l]): m.visibility_range_end = 220.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vit: f.free()
	if h < 1.4 and not vit:   # le store, au-dessus du trottoir
		var s := MeshInstance3D.new(); var p := PrismMesh.new(); p.size = Vector3(1.15, 0.5, w * 0.94); p.left_to_right = 0.0; s.mesh = p; s.rotation.y = -PI / 2; s.position = Vector3(x, y - h / 2 - 0.22, av + 0.62); var d := StandardMaterial3D.new(); d.albedo_color = c.lightened(0.12); d.roughness = 0.95; d.cull_mode = BaseMaterial3D.CULL_DISABLED; s.material_override = d; s.visibility_range_end = 220.0; n.add_child(s)
func _nommer(o: Dictionary, k := "") -> void:   # une boutique : son enseigne
	var e: Array = ENS[k] if k else ENS2[g.randi() % ENS2.size()]; var f: Array = FASCIA[o.m]
	if k: o.vit = k
	enseigne(o, e[0], e[1], f[0], f[1], f[2], f[3], f[4])
	o.genre = "boutique"; if k: o.genre = "lieu"; o.lieu = k; lieux[k] = o
	else:   # quatre sur dix : un bar, une pharmacie ou une supérette où l'on entre
		_nbo += 1; if _nbo % 5 in [1, 3]: var t: String = ["s_bar", "s_market", "s_pharma"][_nbm % 3]; var N: Array = Magasin.NOMS[t]; var q: Array = N[(_nbm / 3) % N.size()]; _nbm += 1; o.salle = t; magasins.append(o); o.noeud_ens.queue_free(); enseigne(o, q[0], q[1], f[0], f[1], f[2], f[3], f[4])
		# une sur dix, quatre en tout : un horloger
		if _nbo % 10 == 2 and _nbo / 10 % 3 == 0 and _nbo < 120: var q: Array = Horlogerie.NOMS[_nbo / 30 % 4]; o.salle = "s_montre"; magasins.append(o); o.noeud_ens.queue_free(); enseigne(o, q[0], q[1], f[0], f[1], f[2], f[3], f[4])
		# une sur dix, quatre en tout : un magasin de vêtements
		if _nbo % 10 == 2 and _nbo / 10 % 3 == 1 and _nbo < 120: var q: Array = Boutique.ENSEIGNES[_nbo / 30 % 4]; o.salle = "s_mode"; magasins.append(o); o.noeud_ens.queue_free(); enseigne(o, q[0], q[1], f[0], f[1], f[2], f[3], f[4])
		# une sur dix, quatre en tout : une armurerie
		if _nbo % 10 == 2 and _nbo / 10 % 3 == 2 and _nbo < 120: var q: Array = Armurerie.NOMS[_nbo / 30 % 4]; o.salle = "s_arme"; magasins.append(o); o.noeud_ens.queue_free(); enseigne(o, q[0], q[1], f[0], f[1], f[2], f[3], f[4])
		# deux sur dix : un café, un kebab, un restaurant, un coiffeur ou un fast-food
		if _nbo % 5 == 4: var t: String = Salle.ADRESSES.keys()[_nba % 5]; var N: Array = Salle.ADRESSES[t]; var q: Array = N[(_nba / 5) % N.size()]; _nba += 1; o.salle = t; magasins.append(o); o.noeud_ens.queue_free(); enseigne(o, q[0], q[1], f[0], f[1], f[2], f[3], f[4])

## la ville vue de très loin : une boîte par bâtiment, un seul dessin par grand carré
func _lointain() -> void:
	var L := {}; var bm := BoxMesh.new(); bm.size = Vector3.ONE; var a := ShaderMaterial.new(); a.shader = load("res://shaders/ville_loin.gdshader"); bm.material = a
	for o in bats:
		if o.t.y < 5.0: continue
		var k := Vector2i(int(floor(o.p.x / 336.0)), int(floor(o.p.z / 310.0))); if not L.has(k): L[k] = []
		L[k].append(o)
	for k in L:
		var c := Vector3((k.x + 0.5) * 336.0, 0, (k.y + 0.5) * 310.0); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = bm; m.instance_count = L[k].size()
		for i in L[k].size(): var o: Dictionary = L[k][i]; var B := Basis(Vector3.UP, o.r); m.set_instance_transform(i, Transform3D(B * Basis.from_scale(o.t * 0.96), o.p - c + B * Vector3(0, o.t.y * 0.48, -o.t.z / 2))); m.set_instance_color(i, Color(0.62, 0.56, 0.48).lerp(Color(0.5, 0.42, 0.36), fposmod(o.id * 0.37, 1.0)))
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.position = c; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; add_child(n); lointains.append(n)
var lointains: Array = []
## découpage à la demande : autour du joueur, tout est là (murs compris) ; au loin, il ne reste que les boîtes. Appelé par Jeu de la ville, quelques fois par seconde.
var _actifs := {}
func bloc_de(o: Dictionary) -> Vector2i: return Vector2i(int(o.id - 1) / 100 % NX, int(o.id - 1) / 100 / NX)      # son îlot, d’après son numéro
func autour(p: Vector3, tout := false) -> void:
	for k in blocs:
		var b: Dictionary = blocs[k]; var d := Vector2(p.x - b.c.x, p.z - b.c.z).length(); var o: bool = d < b.loin + (40.0 if b.n.visible else 0.0); if b.n.visible != o: b.n.visible = o
	for n in lointains: var d := Vector2(absf(p.x - n.position.x) - 168.0, absf(p.z - n.position.z) - 155.0); n.visible = maxf(d.x, d.y) > 640.0
	var cx := int(floor(p.x / 84.0)); var cz := int(floor(p.z / 84.0))
	for k in _murs:
		var o: bool = tout or absi(k.x - cx) <= 3 and absi(k.y - cz) <= 3
		if _actifs.get(k, true) != o: _actifs[k] = o; PhysicsServer3D.body_set_space(_murs[k].get_rid(), get_world_3d().space if o else RID())
func semer(k: String, p: Vector3, r := 0.0, e := 1.0) -> void:
	_ranger(k, fr(p) * Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p))
func _ranger(k: String, x: Transform3D) -> void:
	var q := [k, col(x.origin.x) / 2, rang(x.origin.z) / 2]; if not _series.has(q): _series[q] = []
	_series[q].append(x)
static var trace = null      # essai --debords : tout ce qui est posé
func _semer(q: Array) -> void:
	var L: Array = _series[q]; if trace != null: trace.append([q[0], L])
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = RUE[q[0]] if RUE.has(q[0]) else Materiel.mesh(q[0]) if q[0] in PETITS and q[0] != "cardboard_box_01" else Maison.mesh(q[0]); m.instance_count = L.size()
	for i in L.size(): m.set_instance_transform(i, L[i])
	if Bouscule.POIDS.has(q[0]): for i in L.size(): bouscule.ajouter(q[0], m, i, L[i])
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.layers = 1; var arbre: bool = "arbre" in q[0]; i.visibility_range_end = 520.0 if arbre else (330.0 if q[0] == "lampadaire" else 260.0 if q[0] == "haie" else 90.0 if q[0] == "buisson" else 70.0 if q[0] in PETITS else 150.0); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if arbre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aj(i)
func arbre(p: Vector3, e := 1.0) -> void:
	if _nu: return
	var k := g.randi() % 2; var r := g.randf() * TAU; e *= g.randf_range(0.85, 1.15); if _bloc != null: var d := _sort(_bloc * p); if maxf(absf(d.x), absf(d.y)) > 2.6: return   # la rue passe là
	semer("arbre%d" % k, p, r, e); mur(p + Vector3.UP, Vector3(0.4, 2.4, 0.4))

const PETITS := ["plastic_monobloc_chair_01", "side_table_tall_01", "trashbag", "cardboard_box_01", "bistrot"]
var _mfeux: ShaderMaterial; var mmfeux: MultiMesh
func temps_feux(t: float) -> void: if _mfeux: _mfeux.set_shader_parameter("temps", t)
## les feux aux quatre coins de chaque carrefour : les mêmes règles que Vie.feu, que suivent les voitures
func _feux() -> void:
	var L := []; for r in NZ: for c in NX:
		if PLAN[r][c] in "~.": continue
		var C := _c(c, r)
		for q in [[Vector3(35.95, 0.13, 22.2), Vector2i(0, 1)], [Vector3(-32.6, 0.13, 24.95), Vector2i(-1, 0)], [Vector3(-35.95, 0.13, -22.2), Vector2i(0, -1)], [Vector3(32.6, 0.13, -24.95), Vector2i(1, 0)]]:
			var p: Vector3 = C + q[0]; var d: Vector2i = q[1]; var x := C + Vector3(signf(q[0].x) * PX / 2, 0, signf(q[0].z) * PZ / 2); var n := Vector2i(roundi((x.x - OX) / PX), roundi((x.z - OZ) / PZ))
			if not dedans_(n) or Pli.ronds.has(n): continue
			var ry := atan2(-d.x, -d.y); _pl = true; semer("feu", p, ry); mur(p + Vector3(0, 1.5, 0), Vector3(0.18, 3, 0.18)); var T_ := fr(p); _pl = false; L.append([T_ * p, ry + T_.basis.get_euler().y, d, n])
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; var di := QuadMesh.new(); di.size = Vector2(0.17, 0.17); _mfeux = ShaderMaterial.new(); _mfeux.shader = load("res://shaders/feux.gdshader"); di.material = _mfeux; m.mesh = di; m.instance_count = L.size() * 3; var i := 0
	for q in L: for k in 3: var B := Basis(Vector3.UP, q[1]); m.set_instance_transform(i, Transform3D(B, q[0] + B * Vector3(0, 2.97 - 0.24 * k, 0.302))); m.set_instance_custom_data(i, Color(float(posmod(q[3].x * 5 + q[3].y * 7, 18)) / 18.0, 1.0 if q[2].x == 0 else 0.0, k / 2.0)); bouscule.lampes[Vector2i(roundi(q[0].x * 2.0), roundi(q[0].z * 2.0))] = i - k; i += 1
	var n := MultiMeshInstance3D.new(); n.multimesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); mmfeux = m; bouscule.mlampes = m
## devant les cafés et les bars : tables et chaises ; devant les autres : sacs et cartons les jours de ramassage. Tout vole si on fonce dedans.
func _terrasses() -> void:
	var h := RandomNumberGenerator.new()
	for o in bats:
		if not o.get("genre", "") in ["boutique", "lieu"] or o.has("lieu") and o.lieu in ["casino", "banque"]: continue
		h.seed = hash("terrasse %d" % int(o.id)); var d: Vector3 = o.dir.normalized(); var w := Vector3(d.z, 0, -d.x); var P: Vector3 = o.porte
		if absf(P.x) > HX + 30.0: continue
		if o.get("salle", "") in ["s_bar", "a_cafe", "a_resto"] or o.get("lieu", "") == "bar":
			for s in [-1.0, 1.0]: for i in 2:
				var c: Vector3 = P + w * s * (2.0 + i * 1.75) + d * 0.55; if not _libre_facade(o, c, w): continue
				semer("side_table_tall_01", c, h.randf() * TAU, 1.18); for z in [-1.0, 1.0]: semer("bistrot" if o.get("salle", "") != "s_bar" else "plastic_monobloc_chair_01", c + w * z * 0.56, atan2(-w.x * z, -w.z * z) + h.randf_range(-0.35, 0.35), 0.92)
		elif h.randf() < 0.30:
			var c: Vector3 = P + w * (2.6 if h.randf() < 0.5 else -2.6) + d * 0.42; if not _libre_facade(o, c, w): continue
			for i in h.randi_range(1, 3): semer("trashbag", c + w * (i * 0.46) + d * h.randf_range(-0.06, 0.10), h.randf() * TAU, h.randf_range(0.85, 1.12))
			if h.randf() < 0.6: semer("cardboard_box_01", c - w * 0.52, h.randf() * TAU, 1.15)
func _libre_facade(o: Dictionary, c: Vector3, w: Vector3) -> bool: return absf((c - (o.p as Vector3)).dot(w)) < float(o.t.x) / 2 + 0.6
func _ilot(c: int, r: int, k: String) -> void:
	var C := _c(c, r); var bl = _bloc; _bloc = null      # le trottoir suit la courbe, même autour d'un pâté d'un seul tenant
	for s in [-1.0, 1.0]:
		for x in [-22.0, 22.0]: semer("lampadaire", C + Vector3(x, 0.13, s * 25.0)); mur(C + Vector3(x, 1.5, s * 25.0), Vector3(0.22, 3, 0.22))
		if k != "~": for z in [-9.0, 9.0]: semer("lampadaire", C + Vector3(s * 36.0, 0.13, z)); mur(C + Vector3(s * 36.0, 1.5, z), Vector3(0.22, 3, 0.22))
	if k == "~": return
	var sv := Services.de(c, r)
	_socle(C, {"N": 1.0, "R": 2.0, "V": 2.0, "L": 2.0, "P": 4.0, "I": 3.0, "T": 1.0, "M": 4.0, "C": 1.0, "K": 4.0, "G": 1.0}.get(k, 1.0) if sv == "" else 1.0)
	for s in [-1.0, 1.0]:
		for i in 9: places.append([C.x - 27.0 + i * 6.1, C.z + s * 26.6, -s * PI / 2, Vector2i(c, r)])
		for i in 5: places.append([C.x + s * 37.6, C.z - 12.6 + i * 6.1, 0.0 if s < 0 else PI, Vector2i(c, r)])
	var av := (r in [3, 4, 6, 8]) or k in ["L", "T", "K"]
	if sv: for x in [-29.0, -13.0, 0.0, 13.0, 29.0]: arbre(C + Vector3(x, 0.13, -24.6), 0.8)
	elif av:
		for s in [-1.0, 1.0]:
			for x in [-29.0, -13.0, 0.0, 13.0, 29.0]:
				if k == "K" and s > 0: g.randi(); g.randf(); g.randf(); continue   # rien ne cache le casino
				arbre(C + Vector3(x, 0.13, s * 24.6), 0.8)
	if g.randf() < 0.8: semer("corbeille", C + Vector3(20.6, 0.13, 24.9)); semer("banc", C + Vector3(-17.5, 0.13, 24.6), PI)
	if g.randf() < 0.16: semer("morris", C + Vector3(17.0, 0.13, -24.0)); mur(C + Vector3(17, 1.5, -24), Vector3(1.2, 3, 1.2))
	_bloc = bl
	match k:
		"H", "N": _vieille(c, r, C)
		"R": _pavillons(C, c, r)
		"V": _villas(C)
		"T":
			if (c + r) % 2 == 0:
				var o := batir("tour2", C + Vector3(0, 0.13, 20.0), 0, "bureau", 0.74, 0.74 * g.randf_range(0.9, 1.25), 0.74); o.nom = "TOUR VALMÈRE"
				for x in [-28.0, 28.0]: for z in [-14.0, 0.0, 14.0]: arbre(C + Vector3(x, 0.13, z))
			elif [c, r] == [13, 6]:
				var o := batir("palais", C + Vector3(0, 0.13, 20.0), 0, "musee", 1.75, 1.7, 1.0); Places.pancarte(self, o, o.porte + o.dir * 3.0 - o.dir.cross(Vector3.UP) * 8.0, o.r, "BANQUE SOUVERAINE", "Dépôts, titres et coffres", Color("16211c")); o.lieu = "souveraine"; lieux["souveraine"] = o
				for x in [-31.0, 31.0]: for z in [-14.0, 0.0, 14.0]: arbre(C + Vector3(x, 0.13, z))
			else: for s in [0.0, PI]: batir("apt3", C + Basis(Vector3.UP, s) * Vector3(0, 0.13, 20.5), s, "appart", 1.1, 1.35, 1.0)
		"L":
			for s in [0.0, PI]: for x in [-16.4, 16.4]: batir("hlm" if (c + r) % 3 else ("apt2" if x > 0 else "hlm"), C + Basis(Vector3.UP, s) * Vector3(x, 0.13, 20.0), s, "appart", 0.95 if (c + r) % 3 or x < 0 else 1.25, [1.0, 1.35, 1.7][g.randi() % 3])
			for x in [-20.0, -7.0, 7.0, 20.0]: arbre(C + Vector3(x, 0.13, 0), 0.9)
		"I": _zone(C, c, r)
		"P": _parc(C)
		"C":
			var o := batir("eglise", C + Vector3(4, 0.13, 20), 0, "eglise", 0.95, 1.1, 0.86); o.nom = "SAINT-AUBIN"
			for z in [-16.0, -6.0, 4.0, 14.0]: arbre(C + Vector3(-27, 0.13, z)); arbre(C + Vector3(27, 0.13, z))
			for z in [-10.0, 0.0, 10.0]: semer("banc", C + Vector3(-22, 0.13, z), PI / 2)
		"K":
			g.randf(); g.randi(); g.randf(); g.randf_range(1.05, 1.35)   # les mêmes tirages qu'avant : le reste de la ville ne bouge pas
			var X := Palace.batir(self, C, Vector2i(c, r)); var i := Places.pose(self, X.mesh, C + Vector3(0, 0.13, 0), 0.0, 1100.0)
			_num += 1; var o := {"id": _num, "m": "palais", "p": C + Vector3(0, 0.13, X.zf), "r": 0.0, "t": X.t, "genre": "musee", "nom": "LE CASINO DU LAC", "porte": C + Palace.PORTE, "dir": Vector3(0, 0, 1), "noeud": i, "lieu": "casino"}; ancrer(o); bats.append(o); lieux["casino"] = o
			_num += 1; var o2 := o.duplicate(); o2.id = _num; o2.nom = "DIRECTION DU CASINO"; o2.lieu = "casinof"; o2.porte = o.porte + o.dir.cross(Vector3.UP) * 9.5; bats.append(o2); lieux["casinof"] = o2      # l’entrée de la direction, à côté des grandes portes
		"M":
			var o := batir("couvent" if T.has("couvent") else "palais", C + Vector3(0, 0.13, 17), 0, "musee"); o.nom = "GALERIE MONTCLAR"; Places.pancarte(self, o, o.porte + o.dir * 3.0 - o.dir.cross(Vector3.UP) * 6.5, o.r, "GALERIE MONTCLAR", "Musée des beaux-arts", Color("1c1f26")); o.lieu = "galerie"; lieux["galerie"] = o
			for x in [-30.0, 30.0]: for z in [-14.0, 0.0, 14.0]: arbre(C + Vector3(x, 0.13, z))
		"G":
			var o := batir("gare1", C + Vector3(0, 0.13, 8), 0, "musee", 1.0, 0.95, 0.9); o.nom = "GARE DE VALMÈRE"; Places.pancarte(self, o, o.porte + o.dir * 4.2 - o.dir.cross(Vector3.UP) * 5.5, o.r, "GARE DE VALMÈRE", "Grandes lignes, train postal", Color("16324a")); o.lieu = "train"; lieux["train"] = o; Places.voie(self, C, C.z + 8.0 - o.t.z)
			for x in [-28.0, -20.0, 14.0, 22.0, 30.0]: arbre(C + Vector3(x, 0.13, 18))
func _vieille(c: int, r: int, C: Vector3) -> void:
	var pi := (c * 7 + r * 5) % 3 != 0; var K: Array = COINP if pi else COINV; var M: Array = PIERRE if pi else VIEUX; var co := []; var ici := ""
	for l in LIEUX: if LIEUX[l] == [c, r]: ici = l
	for k in 4: co.append(K[g.randi() % K.size()] if k % 2 == 0 else [("bdx1" if pi else "bouc"), ("mons2b" if pi else "tro7b")][g.randi() % 2])
	for k in 4:
		var a := k * PI / 2; var B := Basis(Vector3.UP, a); var bu := BX if k % 2 == 0 else BZ; var bf := BZ if k % 2 == 0 else BX; var w: float = T[co[k]].t[0]; var d: float = T[co[(k + 3) % 4]].t[2]
		batir(co[k], C + B * Vector3(bu - w / 2, 0.13, bf), a, "appart")
		var L := 2 * bu - w - d; if L < 3.0: continue
		var S := []; var s := 0.0; var der := ""
		if k == 0 and ici: S = [["ang2", "gui1"][LIEUX.keys().find(ici) % 2]]; s = T[S[0]].t[0]
		while s < L - 3.5:
			var m := ""; var es := 0
			while es < 14: es += 1; m = M[g.randi() % M.size()]; if m != der and s + T[m].t[0] < L + 2.0 and (k % 2 == 0 or T[m].t[2] < 14.0): break
			if s + T[m].t[0] > L + 3.0: break
			if ici and k == 0 and g.randf() < 0.5: S.push_front(m)
			else: S.append(m)
			s += T[m].t[0]; der = m
		if S.is_empty(): continue
		var f := L / s; var x := -bu + d
		for m in S:
			var l: float = T[m].t[0] * f; var o := batir(m, C + B * Vector3(x + l / 2, 0.13, bf), a, "bureau" if m in ["bdx2", "mons2a"] and g.randf() < 0.3 else "appart", f, g.randf_range(0.94, 1.07)); x += l
			if m in FASCIA:
				var ouvert: bool = ici != "" and k == 0 and not lieux.has(ici); _nommer(o, ici if ouvert else "")
	for i in 3: arbre(C + Vector3(-9 + i * 9, 0.13, 0), 0.8)
func _pavillons(C: Vector3, c: int, r: int) -> void:
	var M := ["cott", "tram", "niv9", "tro3", "niv2", "lemc", "niv1", "cott", "tram"]
	for s in [0.0, PI]:
		var B := Basis(Vector3.UP, s); var der := ""
		for i in 3:
			var m: String = M[g.randi() % M.size()]; while m == der: m = M[g.randi() % M.size()]
			der = m; var x := -22.0 + i * 22.0; var e := g.randf_range(0.92, 1.02) * minf(1.0, 17.5 / T[m].t[0]); batir(m, C + B * Vector3(x + g.randf_range(-0.8, 0.8), 0.13, 22.0 - g.randf_range(3.5, 5.5)), s, "maison", e, e, minf(e, 14.0 / T[m].t[2]))
			if i: _haie(C + B * Vector3(x - 11.0, 0.13, 11.5), Vector3(0.7, 1.5, 21), s)
			var po: float = T[m].porte * e + x; var a := x - 11.0; for q in [[a + 0.4, po - 1.3], [po + 1.3, a + 21.6]]: if q[1] - q[0] > 1.0: _haie(C + B * Vector3((q[0] + q[1]) / 2, 0.13, 21.4), Vector3(q[1] - q[0], 1.0, 0.6), s)
			if g.randf() < 0.7: arbre(C + B * Vector3(x + 9.0, 0.13, 18.5), 0.7)
			if g.randf() < 0.6: arbre(C + B * Vector3(x - 5.0, 0.13, 3.0), 0.8)
	_haie(C + Vector3(0, 0.13, 0), Vector3(66, 1.7, 0.8), 0); for s in [-1.0, 1.0]: _haie(C + Vector3(s * 32.6, 0.13, 0), Vector3(0.7, 1.5, 43), 0)
var _buis: ShaderMaterial
func _haie(p: Vector3, t: Vector3, r: float) -> void:
	if _pl and _bloc == null and maxf(t.x, t.z) > 7.0:      # par tronçons, pour suivre la courbe et la pente
		var n := ceili(maxf(t.x, t.z) / 5.5); var ax := t.x >= t.z
		for i in n: var u := ((i + 0.5) / n - 0.5); _haie(p + Basis(Vector3.UP, r) * (Vector3(u * t.x, 0, 0) if ax else Vector3(0, 0, u * t.z)), Vector3(t.x / n + 0.15, t.y, t.z) if ax else Vector3(t.x, t.y, t.z / n + 0.15), r)
		return
	if not _buis: _buis = _feuillu(false); RUE["buisson"] = _touffe(); RUE["haie"] = _coeur(_buis)
	var ax_ := t.x >= t.z; var lo := maxf(t.x, t.z) - 0.52; var nc := maxi(1, roundi(lo / 1.1)) if _pl and _bloc == null else 1; var lc := lo / nc + (0.25 if nc > 1 else 0.0)
	for i in nc:   # le cœur, en petits morceaux là où la rue tourne ; toutes les haies d'un quartier en un seul dessin
		var u := ((i + 0.5) / nc - 0.5) * lo; var pc := p + Basis(Vector3.UP, r) * (Vector3(u, 0, 0) if ax_ else Vector3(0, 0, u)) + Vector3(0, t.y * 0.33, 0)
		_ranger("haie", fr(pc) * Transform3D(Basis(Vector3.UP, r) * Basis.from_scale(Vector3(lc, t.y * 0.66, t.z * 0.30) if ax_ else Vector3(t.x * 0.30, t.y * 0.66, lc)), pc))
	mur(p + Vector3(0, 1.2, 0), Vector3(t.x, 2.4, t.z), r)
	# les touffes : en rangs, sans toucher au hasard commun de la ville (à plusieurs, elle doit rester la même)
	var h := RandomNumberGenerator.new(); h.seed = hash(p); var long := maxf(t.x, t.z); var ep := minf(t.x, t.z); var bas := t.y < 1.0; var nx := maxi(1, roundi(long / (0.30 if not bas else 0.38))); var ny := maxi(1, roundi(t.y / 0.62)); var B := Basis(Vector3.UP, r)
	for i in nx:
		for k in ny:
			var u := (float(i) / maxi(1, nx - 1) - 0.5) * (long - 0.10) + h.randf_range(-0.08, 0.08); var y := (k + 0.62) / ny * t.y + h.randf_range(-0.16, 0.08); var w := (ep * 0.24 if (i + k) % 2 else -ep * 0.24) + h.randf_range(-0.05, 0.05)
			semer("buisson", p + B * (Vector3(u, y, w) if t.x >= t.z else Vector3(w, y, u)), h.randf() * TAU, clampf(ep, 0.7, 0.95) * h.randf_range(1.0, 1.2))
			if bas or i == 0 or i == nx - 1: semer("buisson", p + B * (Vector3(u, y - 0.12, -w) if t.x >= t.z else Vector3(-w, y - 0.12, u)), h.randf() * TAU, clampf(ep, 0.7, 0.95) * h.randf_range(0.95, 1.1))   # le bout d’une haie, et toute haie basse : garnis des deux côtés
## le cœur d'une haie : un volume d'un mètre aux bords arrondis, jamais un bloc
static func _coeur(m: Material) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); const Q := 5
	for f in 6:
		var n := Vector3.ZERO; n[f / 2] = 1.0 if f % 2 else -1.0; var u := Vector3.ZERO; u[(f / 2 + 1) % 3] = 1.0; var v := n.cross(u)
		for j in Q: for i in Q:
			for w: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
				var c := n + u * sin(((i + w.x) / Q - 0.5) * PI) + v * sin(((j + w.y) / Q - 0.5) * PI); var k := pow(pow(absf(c.x), 6) + pow(absf(c.y), 6) + pow(absf(c.z), 6), 1.0 / 6.0); var p := c / k
				s.set_normal(Vector3(pow(p.x, 5), pow(p.y, 5), pow(p.z, 5)).normalized()); s.set_color(Color(f / 2 * 0.5, 0, 0)); s.set_uv(Vector2(p[(f / 2 + 1) % 3], p[(f / 2 + 2) % 3]) * 0.5); s.add_vertex(p * 0.5)
	s.set_material(m); return s.commit()
static func _feuillu(touffe: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/haie.gdshader"); m.set_shader_parameter("feuille", load("res://assets/tex/rue_feuilles.webp")); m.set_shader_parameter("touffe", touffe); return m
## une touffe d'un mètre : huit rameaux tournés dans tous les sens, ombrés comme une boule
static func _touffe() -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var h := RandomNumberGenerator.new(); h.seed = 11
	for q in 8:
		var o := Vector3(cos(q * 2.4), 0, sin(q * 2.4)) * sqrt(1 - pow((q + 0.5) / 4.0 - 1, 2)); o.y = (q + 0.5) / 4.0 - 1; var a := o.cross(Vector3(h.randf_range(-1, 1), 1, h.randf_range(-1, 1))).normalized(); var b := o.cross(a).normalized(); a = (a + o * h.randf_range(-0.5, 0.5)).normalized(); var c := o * 0.30
		for v: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var z := c + (a * (v.x - 0.5) + b * (v.y - 0.5)) * 0.72; s.set_uv(v); s.set_color(Color.WHITE * clampf(0.75 + z.y * 0.7, 0.4, 1.15)); s.set_normal((z + Vector3(0, 0.25, 0)).normalized()); s.add_vertex(z)
	s.set_material(_feuillu(true)); return s.commit()
func _villas(C: Vector3) -> void:
	for s in [0.0, PI]:
		var B := Basis(Vector3.UP, s)
		for x in [-16.5, 16.5]:
			var m: String = ["villa1", "lemc", "galerie", "cott", "niv9"][g.randi() % 5]; var e := 1.15 if m != "galerie" else 1.0; var y := 22.0 - g.randf_range(6.0, 7.5); var o := batir(m, C + B * Vector3(x - 2, 0.13, y), s, "villa", e, e, minf(1.0, 13.5 / T[m].t[2])); o.nom = "VILLA"
			var po: float = x - 2 + T[m].porte * e; for q in [[x - 16.2, po - 2.0], [po + 2.0, x + 16.2]]: if q[1] - q[0] > 1.0: _haie(C + B * Vector3((q[0] + q[1]) / 2, 0.13, 21.3), Vector3(q[1] - q[0], 1.9, 0.8), s)
			_haie(C + B * Vector3(x + 16.2 * signf(x), 0.13, 11), Vector3(0.8, 1.9, 21), s)
			for i in 3: arbre(C + B * Vector3(x + [12.5, -14.0, 13.0][i], 0.13, [18.0, 17.0, 4.0][i]), [0.9, 0.7, 1.05][i])
			_piscine(C + B * Vector3(x + 9.5 if m != "villa1" else x - 14.0, 0.13, 6.5), s)
	_haie(C + Vector3(0, 0.13, 0), Vector3(65, 2.1, 0.9), 0); _haie(C + Vector3(0, 0.13, 0), Vector3(0.9, 2.1, 42), 0)
var _mp: ShaderMaterial
static var _pisc := {}
func _piscine(p: Vector3, r: float) -> void:
	if _pisc.is_empty():
		var e := ShaderMaterial.new(); e.shader = load("res://shaders/piscine.gdshader"); _pisc.eau = e; var pl := PlaneMesh.new(); pl.size = Vector2(4, 7); _pisc.plan = pl
		var S := SurfaceTool.new(); S.begin(Mesh.PRIMITIVE_TRIANGLES)   # la margelle : des dalles arrondies, une par une
		for s in [-1.0, 1.0]:
			for k in 8: S.append_from(Piece.bloc(Vector3(0.42, 0.075, 0.965)), 0, Transform3D(Basis.IDENTITY, Vector3(s * 2.17, 0.10, -3.40 + k * 0.9715)))
			for k in 4: S.append_from(Piece.bloc(Vector3(0.965, 0.075, 0.42)), 0, Transform3D(Basis.IDENTITY, Vector3(-1.4577 + k * 0.9718, 0.10, s * 3.67)))
		_pisc.marg = S.commit(); var T := SurfaceTool.new(); T.begin(Mesh.PRIMITIVE_TRIANGLES)   # la terrasse en lames de bois
		for k in 12: for z in 3: T.append_from(Piece.bloc(Vector3(0.138, 0.05, 2.92)), 0, Transform3D(Basis.IDENTITY, Vector3(2.52 + k * 0.145, 0.03, -2.94 + z * 2.94)))
		_pisc.bois = T.commit(); var E := SurfaceTool.new(); E.begin(Mesh.PRIMITIVE_TRIANGLES)   # l'échelle chromée
		for z in [-0.24, 0.24]:
			E.append_from(Piece.rond(0.021, 0.021, 0.75), 0, Transform3D(Basis.IDENTITY, Vector3(1.86, 0.42, z))); E.append_from(Piece.rond(0.021, 0.021, 0.62), 0, Transform3D(Basis.IDENTITY, Vector3(2.30, 0.42, z)))
			for k in 6: var a := PI * (k + 0.5) / 6.0; E.append_from(Piece.rond(0.021, 0.021, 0.125), 0, Transform3D(Basis(Vector3.BACK, a), Vector3(2.08 + cos(a) * 0.22, 0.76 + sin(a) * 0.20, z)))
		_pisc.ech = E.commit(); var chaise := SurfaceTool.new(); chaise.begin(Mesh.PRIMITIVE_TRIANGLES); var cous := SurfaceTool.new(); cous.begin(Mesh.PRIMITIVE_TRIANGLES)   # deux bains de soleil
		var D := Basis(Vector3.RIGHT, 0.62); for s in [-1.0, 1.0]:
			chaise.append_from(Piece.bloc(Vector3(0.05, 0.06, 1.95)), 0, Transform3D(Basis.IDENTITY, Vector3(s * 0.31, 0.27, 0))); for z in [-0.85, 0.85]: chaise.append_from(Piece.bloc(Vector3(0.05, 0.26, 0.06)), 0, Transform3D(Basis.IDENTITY, Vector3(s * 0.31, 0.13, z)))
		for k in 13: chaise.append_from(Piece.bloc(Vector3(0.60, 0.02, 0.075)), 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.30, -0.28 + k * 0.10)))
		cous.append_from(Piece.bloc(Vector3(0.58, 0.075, 1.25)), 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.35, 0.32))); cous.append_from(Piece.bloc(Vector3(0.58, 0.075, 0.74)), 0, Transform3D(D, Vector3(0, 0.55, -0.60))); cous.append_from(Piece.bloc(Vector3(0.40, 0.09, 0.20)), 0, Transform3D(D, Vector3(0, 0.74, -0.74)))
		_pisc.chaise = chaise.commit(); _pisc.cous = cous.commit()
	var B := Basis(Vector3.UP, r); var ec := (Piece.mat("bois", Color(0.72, 0.52, 0.36), 0.8, 0.6))
	for q in [[_pisc.plan, _pisc.eau, Vector3(0, 0.075, 0), 0.0], [_pisc.marg, Piece.mat("pierre", Color(0.90, 0.87, 0.80), 0.8, 0.7), Vector3.ZERO, 0.0], [_pisc.bois, ec, Vector3.ZERO, 0.0], [_pisc.ech, Piece.mat("", Color(0.80, 0.82, 0.84), 1, 0.15, 1.0), Vector3(0, 0, 2.6), 0.0],
		[_pisc.chaise, ec, Vector3(3.35, 0.05, -1.7), PI / 2], [_pisc.cous, Piece.mat("toile_cage", Color(0.93, 0.92, 0.88), 1.2, 0.95), Vector3(3.35, 0.05, -1.7), PI / 2], [_pisc.chaise, ec, Vector3(3.35, 0.05, -0.5), PI / 2], [_pisc.cous, Piece.mat("toile_cage", Color(0.93, 0.92, 0.88), 1.2, 0.95), Vector3(3.35, 0.05, -0.5), PI / 2]]:
		var m := MeshInstance3D.new(); m.mesh = q[0]; m.material_override = q[1]; m.transform = Transform3D(B * Basis(Vector3.UP, q[3]), p + B * (q[2] as Vector3)); m.visibility_range_end = 130.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aj(m)
func _zone(C: Vector3, c: int, r: int) -> void:
	if Vector2i(c, r) in Places.PORT: Places.port(self, C, c, r); return
	if LIEUX.fourriere == [c, r]: Places.fourriere(self, C)
	for l in LIEUX: if LIEUX[l] == [c, r]:
		var o := batir("entrepot1", C + Vector3(-12, 0.13, 13), 0, "lieu"); enseigne(o, ENS[l][0], ENS[l][1], -3.5, 6.05, 12, 1.45, -0.12); o.lieu = l; lieux[l] = o; o.porte = o.p + Basis(Vector3.UP, o.r) * Vector3(-7, 0, 0); batir("entrepot1", C + Vector3(10, 0.13, -20), PI, "entrepot"); if l != "fourriere": _conteneurs(C + Vector3(23, 0.13, 6))
		return
	var P := []
	if g.randf() < 0.45: P.append(batir("usine", C + Vector3(-18, 0.13, 20), 0, "entrepot")); batir("entrepot1", C + Vector3(14, 0.13, 19), 0, "entrepot"); batir("entrepot1", C + Vector3(14, 0.13, -20), PI, "entrepot"); _conteneurs(C + Vector3(-16, 0.13, -15))
	else: for s in [0.0, PI]: var B := Basis(Vector3.UP, s); P.append(batir("entrepot1", C + B * Vector3(-14, 0.13, 18), s, "entrepot")); _conteneurs(C + B * Vector3(17, 0.13, 11))
	if GROS.raffinerie == [c, r]: var o: Dictionary = P[0]; o.nom = "RAFFINERIE AURIFÈRE"; o.genre = "musee"; o.lieu = "raffinerie"; lieux["raffinerie"] = o; Places.pancarte(self, o, o.porte + o.dir * 1.5 - o.dir.cross(Vector3.UP) * 5.0, o.r, "RAFFINERIE AURIFÈRE", "Affinage, bijoux, lingots", Color("2a2620"))
	if GROS.r_loups == [c, r]: var o: Dictionary = P[0]; o.nom = "TRANSPORTS DU CANAL"; o.genre = "musee"; o.lieu = "r_loups"; lieux["r_loups"] = o; Places.pancarte(self, o, o.porte + o.dir * 1.5 - o.dir.cross(Vector3.UP) * 5.0, o.r, "TRANSPORTS DU CANAL", "Entrée réservée au personnel", Color("1c2a22"))
## les repaires qui ressemblent à une boutique : la première enseigne libre de leur pâté de maisons
func _repaires() -> void:
	for k in ["r_freres", "r_cercle"]:
		var m := Vector2i(GROS[k][0], GROS[k][1])
		for o in bats:
			if o.genre != "boutique" or o.has("salle") or o.has("lieu") or case(o.p) != m: continue
			var e: Array = {"r_freres": ["MARBRERIE FRATRIE", "6a3a14"], "r_cercle": ["LE CERCLE", "2c1c44"]}[k]; var f: Array = FASCIA[o.m]; o.noeud_ens.queue_free(); enseigne(o, e[0], e[1], f[0], f[1], f[2], f[3], f[4]); o.genre = "lieu"; o.lieu = k; lieux[k] = o; break
func _conteneurs(p: Vector3) -> void:
	if _bloc != null: var B: Basis = _bloc.basis; var X := _caser(_bloc * (p + Vector3(0, 0, 3.6)), B.x * 9.0, B.z * 7.0, true); p = (_bloc as Transform3D).affine_inverse() * (X[0] as Vector3) - Vector3(0, 0, 3.6)
	for i in 5:
		var q := p + Vector3((i % 3) * 3.0 - 3.0, 0, (i / 3) * 0.4); var h := g.randi() % 2; semer("conteneur%d" % (g.randi() % 4), q); mur(q + Vector3(0, 1.3, 0), Vector3(2.5, 2.6, 6.1)); if h: semer("conteneur%d" % (g.randi() % 4), q + Vector3(0, 2.6, 0))
func _parc(C: Vector3) -> void:
	var sv := Services.de(col(C.x), rang(C.z)); if sv: Services.batir(self, C, sv); return
	if C == _c(Places.JEUX.x, Places.JEUX.y): Places.jeux(self, C); return
	for i in 34:
		var p := Vector3(g.randf_range(-31, 31), 0.13, g.randf_range(-20, 20)); if Vector2(p.x, p.z).length() < 14 or absf(absf(p.x) / 33 - absf(p.z) / 22) < 0.12 or absf(p.x) < 3: continue
		arbre(C + p, g.randf_range(0.9, 1.4))
	for i in 8: var a := i * TAU / 8 + 0.39; semer("banc", C + Vector3(cos(a) * 13.0, 0.13, sin(a) * 13.0), -a - PI / 2)
	if (int(C.x) + int(C.z)) % 3 == 0: semer("kiosque", C + Vector3(0, 0.13, 0)); mur(C + Vector3.UP, Vector3(3, 3, 2.5))
	else: _fontaine(C)
	var bl = _bloc; _bloc = null; for s in [-1.0, 1.0]: for x in [-24.0, 24.0]: _haie(C + Vector3(x, 0.13, s * 21.4), Vector3(16, 0.9, 0.7), 0)
	_bloc = bl
func _fontaine(C: Vector3) -> void:
	var pi := StandardMaterial3D.new(); pi.albedo_texture = load("res://assets/tex/pierre.webp"); pi.uv1_triplanar = true; pi.uv1_scale = Vector3.ONE * 0.6; pi.roughness = 0.85; var e := StandardMaterial3D.new(); e.albedo_color = Color(0.08, 0.16, 0.17); e.roughness = 0.05
	for q in [[4.0, 4.2, 0.6, 0.3, pi], [3.6, 3.6, 0.62, 0.32, e], [0.5, 0.8, 1.7, 0.85, pi], [1.7, 1.0, 0.25, 1.8, pi], [1.5, 1.5, 0.05, 1.93, e], [0.25, 0.4, 1.0, 2.4, pi], [0.7, 0.3, 0.16, 2.9, pi]]:
		var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = q[0]; y.bottom_radius = q[1]; y.height = q[2]; m.mesh = y; m.position = C + Vector3(0, 0.13 + q[3], 0); m.material_override = q[4]; _aj(m)
	mur(C + Vector3.UP, Vector3(7.4, 2, 7.4))
## une vieille partie peut se rouvrir là où il y a maintenant une maison
func dans_un_mur(p: Vector3) -> bool:
	return bats.any(func(o): var q: Vector3 = Basis(Vector3.UP, -o.r) * (p - o.p); return absf(q.x) < o.t.x / 2 + 0.3 and q.z < 0.3 and q.z > -o.t.z - 0.3)
## les promenades du fleuve : une rangée d'arbres côté rue, des bancs tournés vers l'eau, des lampadaires
func _quais() -> void:
	var zr := OZ + RIV * PZ + PZ / 2; _pl = true
	for c in NX: for s in [-1.0, 1.0]:
		if PLAN[RIV + int(s)][c] == "I": continue      # le port reste nu
		for i in 6:
			var x := OX + c * PX + 14.0 + i * 11.2; var p := Vector3(x, 0.13, zr + s * 24.7); if i % 3 == 1: semer("banc", Vector3(x, 0.13, zr + s * 23.6), 0.0 if s < 0 else PI); mur(Vector3(x, 0.5, zr + s * 23.6), Vector3(1.7, 0.9, 0.6))
			else: arbre(p, 0.62 + 0.1 * g.randf())
	_pl = false
## aux deux bouts du fleuve : une pointe d'herbe et des arbres au-dessus des quais
func _rives() -> void:
	for q in [-1.0, 1.0]: for z in [[OZ + (RIV - 1) * PZ, OZ + RIV * PZ + 5.5], [OZ + (RIV + 1) * PZ - 5.5, OZ + (RIV + 2) * PZ]]:
		var c := Vector3(q * (HX + 22.0), 0.03, (z[0] + z[1]) / 2); _boite(c, Vector3(27, 0.2, z[1] - z[0]), _msol, 2.0)
		for i in 5: arbre(c + Vector3(g.randf_range(-9, 9), 0.1, (i - 2) * 11.0), g.randf_range(0.95, 1.35))

# ───── ciel et heure
const HEURES := [  # heure, zénith, horizon, côté soleil, nuages, soleil (couleur, force), ambiance, nuit
	[0.0, "05070f", "101626", "0c1220", "1a2030", "8fa6d8", 0.42, 0.55, 1.0], [5.2, "070b18", "1c2338", "2a2838", "232838", "8fa6d8", 0.38, 0.55, 1.0], [6.6, "24406e", "d99a72", "ff9a55", "e8a888", "ffb070", 1.0, 0.75, 0.55], [8.0, "2f63ad", "bcd0e6", "ffd9a8", "f5efe8", "ffdcb4", 2.1, 0.9, 0.0], [13.0, "2a64b8", "b9d2ea", "eaf2ff", "ffffff", "fff1dc", 2.7, 1.0, 0.0],
	[17.2, "2c5da4", "d6cdb8", "ffd49a", "ffeede", "ffd3a0", 2.4, 0.95, 0.0], [19.4, "25406f", "f0a267", "ff8a3c", "ffb48a", "ff9450", 1.7, 0.8, 0.35], [20.6, "141d3c", "8a5560", "d0603c", "7a5a68", "ff7a48", 0.35, 0.7, 0.85], [21.8, "070a16", "171d32", "1c1c2c", "202638", "8fa6d8", 0.15, 0.55, 1.0], [24.0, "05070f", "101626", "0c1220", "1a2030", "8fa6d8", 0.42, 0.55, 1.0]]
func _ciel() -> void:
	env = Environment.new(); var s := Sky.new(); ciel.shader = load("res://shaders/ville_ciel.gdshader"); ciel.set_shader_parameter("nuages", load("res://assets/tex/nuages.webp")); s.sky_material = ciel; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.15; env.tonemap_white = 8.0
	env.ssao_enabled = true; env.ssao_radius = 1.2; env.ssao_intensity = 2.0; env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_bloom = 0.03; env.glow_hdr_threshold = 1.2; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_EXPONENTIAL; env.fog_density = 0.00026; env.fog_sky_affect = 0.0; env.fog_aerial_perspective = 0.35; env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.08
	var w := WorldEnvironment.new(); w.environment = env; add_child(w); Reglages.flouter(w); soleil.shadow_enabled = true; soleil.directional_shadow_max_distance = 170.0; soleil.directional_shadow_blend_splits = true; soleil.shadow_normal_bias = 1.2; soleil.shadow_bias = 0.05; add_child(soleil)
	Reglages.appliquer(env, soleil, get_viewport(), "ville")
var nuit := 0.0
var meteo = null                # le temps qu'il fait (meteo.gd)
func regler_heure(h: float) -> void:
	heure = fposmod(h, 24.0); var i := 0; while HEURES[i + 1][0] < heure: i += 1
	var a: Array = HEURES[i]; var b: Array = HEURES[i + 1]; var k: float = (heure - a[0]) / (b[0] - a[0]); var m := func(j: int) -> Color: return Color(a[j]).lerp(Color(b[j]), k)
	nuit = lerpf(a[8], b[8], k); Services.nuit(nuit); Golf.nuit(nuit); if _pisc.has("eau"): _pisc.eau.set_shader_parameter("nuit", nuit)
	if is_inside_tree(): for l in get_tree().get_nodes_in_group("services_nuit"): l.light_energy = 2.2 * nuit; l.visible = nuit > 0.1
	var de := heure > 5.6 and heure < 20.9; var e := (heure - 5.6) / 15.3; var dir := Vector3(cos(e * PI) * 1.0, maxf(0.06, sin(e * PI) * 0.95), 0.42).normalized() if de else Vector3(0.35, 0.55, -0.5).normalized()
	soleil.look_at_from_position(Vector3.ZERO, -dir); soleil.light_color = m.call(5); soleil.light_energy = lerpf(a[6], b[6], k) * (smoothstep(5.6, 6.2, heure) * smoothstep(20.9, 20.3, heure) if de else smoothstep(0.0, 0.7, fposmod(heure - 20.9, 24.0)) * smoothstep(0.0, 0.5, fposmod(5.6 - heure, 24.0)))
	ciel.set_shader_parameter("haut", m.call(1)); ciel.set_shader_parameter("bas", m.call(2)); ciel.set_shader_parameter("lueur", m.call(3)); ciel.set_shader_parameter("nuage", m.call(4)); ciel.set_shader_parameter("soleil", dir if de else Vector3(0, -1, 0)); ciel.set_shader_parameter("etoiles", smoothstep(0.8, 1.0, nuit)); ciel.set_shader_parameter("tour", e * PI if de else PI + fposmod(heure - 20.9, 24.0) / 8.7 * PI)
	env.ambient_light_energy = lerpf(a[7], b[7], k) * (1.0 + nuit * 3.2); env.fog_light_color = m.call(2); env.fog_light_energy = 0.8; env.ambient_light_color = Color(0.42, 0.52, 0.80); env.ambient_light_sky_contribution = lerpf(1.0, 0.86, nuit); RenderingServer.global_shader_parameter_set("nuit", nuit)
	if meteo: meteo.teinter(self)
	for l in projecteurs: if is_instance_valid(l): l.visible = nuit > 0.3; l.light_energy = 40.0 * nuit
func avancer(dh: float) -> void:
	var h := heure + dh; if h >= 24.0: jour += 1; h -= 24.0
	heure = h; _t_ciel += dh; if _t_ciel > 0.03: _t_ciel = 0.0; regler_heure(h)
