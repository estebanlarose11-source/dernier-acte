class_name Cage extends Club
## La Fosse : une cave de béton sous le casino, une cage à huit côtés, la foule autour, le bookmaker, le soigneur. Le décor et les gens ; les règles sont dans fosse.gd, les gestes dans arene.gd.
const R := 4.3                 # du centre de la cage à un poteau
const Y0 := 0.95               # hauteur du plancher
const PC := Vector3(0, 0, -3.4)
var c := {}                    # le combat en cours
var ta := -99.0                # secondes depuis le gong (négatif : on parie)
var hommes: Array = []         # les deux combattants
var porteurs: Array = []
var ecrans: Array = []         # étiquettes des panneaux
var goutte: MultiMesh
var taches: MultiMeshInstance3D
var mare: MeshInstance3D
var gicle: GPUParticles3D
var spots: Array = []
var _vuE := 0                  # coups déjà vus
var _nT := 0
var chaud := 0.0               # la foule
var brut: Callable             # appelé à chaque coup (sons)

func _init() -> void: super._init("fosse")
func _pose(n: String, p: Vector3, r := 0.0, plein := true, e := 1.0) -> MeshInstance3D: var i := pose("m:" + n, p, r, e, plein); return i
func _tuyau(x: float, y: float, r: float, m: Material, col: Material) -> void:   # tout le long de la salle, avec ses colliers
	var B := Basis(Vector3.RIGHT, PI / 2); cyl(Vector3(x, y, 0), r, L, m, B)
	for i in 7: var z := -L / 2 + 1.6 + i * 4.0; cyl(Vector3(x, y, z), r + 0.022, 0.09, col, B); b(Vector3(x, (y + r + H) / 2, z), Vector3(0.03, H - y - r, 0.03), col)
func _boite() -> void:
	W = 24.0; L = 27.0; H = 6.2; pj = PC; env.tonemap_exposure = 1.45; env.ambient_light_energy = 0.62; env.ambient_light_color = Color(0.74, 0.74, 0.84); env.fog_density = 0.012; env.fog_light_color = Color(0.10, 0.09, 0.09); env.background_color = Color(0.01, 0.01, 0.012)
	var be := mat("banche", Color(0.62, 0.58, 0.53), 0.33); var so := mat("sol_use", Color(0.62, 0.61, 0.60), 0.28, 0.62); var br := mat("brique_usee", Color(0.50, 0.38, 0.34), 0.42); var pla := mat("banche", Color(0.30, 0.30, 0.31), 0.33); var fer := mat("", Color(0.10, 0.10, 0.11), 1, 0.45, 0.8); var rou := mat("rouille", Color(0.42, 0.33, 0.28), 0.5, 0.9, 0.35); var relief := mat("tole_relief", Color(0.42, 0.42, 0.44), 0.8, 0.75, 0.6); var ro := lum(Color(1.0, 0.10, 0.06), 3.4)
	var rouge := mat("peinture_usee", Color(0.52, 0.09, 0.07), 0.4, 0.8); var gal := mat("", Color(0.52, 0.54, 0.56), 1, 0.38, 0.85); var bo := mat("contreplaque", Color(0.80, 0.72, 0.62), 0.7, 0.9); var jau := mat("peinture_usee", Color(0.80, 0.58, 0.07), 0.5, 0.85); var bla := mat("peinture_usee", Color(0.72, 0.71, 0.67), 0.5, 0.9)
	pts = {"entree": Vector3(0, 0, L / 2 - 2.0), "sortie": Vector3(0, 0, L / 2 - 0.8), "book": Vector3(-7.6, 0, 7.6), "soin": Vector3(8.2, 0, 5.4), "bar": Vector3(7.4, 0, 10.2), "issue": Vector3(-W / 2 + 0.8, 0, -10.4), "vip": Vector3(9, 0, -4), "vestiaire": Vector3(0, 0, 99), "dj": Vector3(0, 0, 99)}
	# un ancien parking : murs en béton banché, bas peint en rouge, places encore marquées au sol
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), so); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), pla)
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]:
		b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), br if q[2] > 1 else be, true); var n := Vector3(-signf(q[0]), 0, -signf(q[1])); var la := Vector3(q[2] - 0.2 if q[2] > 1 else 0.02, 1, q[3] - 0.2 if q[3] > 1 else 0.02)
		b(Vector3(q[0], 0.70, q[1]) + n * 0.105, Vector3(la.x, 1.40, la.z), rouge); b(Vector3(q[0], 1.43, q[1]) + n * 0.106, Vector3(la.x, 0.06, la.z), bla); b(Vector3(q[0], 0.07, q[1]) + n * 0.13, Vector3(la.x + 0.05, 0.14, la.z + 0.05), pla)
	for s in [-1.0, 1.0]: for i in 9: b(Vector3(s * (W / 2 - 2.6), 0.003, -11.6 + i * 2.9), Vector3(4.8, 0.006, 0.11), jau)
	b(Vector3(0, 0.003, 4.6), Vector3(13.0, 0.006, 0.11), jau); for i in 2: b(Vector3(-2.2 + i * 4.4, 0.012, 3.4), Vector3(0.6, 0.02, 0.6), relief)
	# le plafond : poutrelles d'acier, gaine d'air, tuyaux et chemins de câbles
	for z in [-9.6, -3.4, 2.8, 9.0]:
		b(Vector3(0, H - 0.06, z), Vector3(W, 0.05, 0.34), rou); b(Vector3(0, H - 0.26, z), Vector3(W, 0.38, 0.05), rou); b(Vector3(0, H - 0.46, z), Vector3(W, 0.05, 0.34), rou)
		for s in [-1.0, 1.0]:
			b(Vector3(s * 9.3, H / 2, z), Vector3(0.62, H, 0.62), be, true); b(Vector3(s * 9.3, 0.62, z), Vector3(0.65, 1.24, 0.65), jau); for y in 3: b(Vector3(s * 9.3, 0.24 + y * 0.40, z), Vector3(0.656, 0.16, 0.656), mat("", Color(0.05, 0.05, 0.05), 1, 0.7))
			for e in [-1.0, 1.0]: b(Vector3(s * 9.3 + e * 0.32, H - 0.70, z), Vector3(0.05, 0.5, 0.36), rou)
	_tuyau(-10.9, 5.3, 0.17, rou, fer); _tuyau(-10.45, 5.45, 0.08, gal, fer); _tuyau(-10.15, 5.5, 0.05, mat("", Color(0.65, 0.10, 0.07), 1, 0.4), fer); _tuyau(10.8, 5.2, 0.21, gal, fer); _tuyau(10.3, 5.45, 0.07, rou, fer)
	var X := Basis(Vector3.BACK, PI / 2); cyl(Vector3(0, 5.12, 6.0), 0.40, W, gal, X); for i in 13: cyl(Vector3(-W / 2 + 0.9 + i * 1.85, 5.12, 6.0), 0.425, 0.05, gal, X)
	for x in [-6.0, 0.0, 6.0]: b(Vector3(x, 4.74, 6.0), Vector3(0.9, 0.12, 0.42), fer); for k in 5: b(Vector3(x, 4.675, 5.86 + k * 0.07), Vector3(0.84, 0.015, 0.035), gal)
	for s in [-1.0, 1.0]: b(Vector3(s * 6.4, 5.55, 0), Vector3(0.36, 0.02, L), gal); for e in [-1.0, 1.0]: b(Vector3(s * 6.4 + e * 0.18, 5.59, 0), Vector3(0.015, 0.09, L), gal); for k in 4: cyl(Vector3(s * 6.4 - 0.11 + k * 0.07, 5.585, 0), 0.022, L, noir, Basis(Vector3.RIGHT, PI / 2))
	# l'escalier par où l'on descend, la porte de secours
	b(Vector3(0, 1.2, L / 2 - 0.12), Vector3(1.9, 2.5, 0.06), fer); b(Vector3(0, 1.15, L / 2 - 0.155), Vector3(1.5, 2.25, 0.05), relief); b(Vector3(0.55, 1.1, L / 2 - 0.21), Vector3(0.05, 0.42, 0.06), gal); b(Vector3(0, 2.68, L / 2 - 0.16), Vector3(1.1, 0.26, 0.07), ro)
	for i in 3: b(Vector3(0, 0.08 + i * 0.16, L / 2 - 1.5 + i * 0.32), Vector3(2.0, 0.16, 0.34), be); b(Vector3(0, 0.162 + i * 0.16, L / 2 - 1.65 + i * 0.32), Vector3(2.0, 0.012, 0.05), jau)
	b(Vector3(-W / 2 + 0.13, 1.1, -10.4), Vector3(0.06, 2.2, 1.2), mat("peinture_usee", Color(0.12, 0.34, 0.20), 0.5, 0.7)); b(Vector3(-W / 2 + 0.18, 1.05, -10.4), Vector3(0.05, 0.06, 0.95), gal); b(Vector3(-W / 2 + 0.15, 2.5, -10.4), Vector3(0.05, 0.24, 0.8), lum(Color(0.1, 1.0, 0.35), 2.2))
	# l'enseigne : des lettres rouges sur une tôle rouillée, tenue par des équerres
	b(Vector3(0, 4.05, -L / 2 + 0.24), Vector3(7.4, 1.75, 0.06), rou); for x in [-3.5, 3.5]: b(Vector3(x, 4.05, -L / 2 + 0.17), Vector3(0.08, 1.9, 0.14), fer); for y in [-0.87, 0.87]: b(Vector3(0, 4.05 + y, -L / 2 + 0.27), Vector3(7.4, 0.05, 0.05), ro)
	texte(Vector3(0, 4.20, -L / 2 + 0.30), 0.0, "LA FOSSE", 1.35, Color(1.9, 0.20, 0.12)); texte(Vector3(0, 3.42, -L / 2 + 0.30), 0.0, "UN SEUL RESSORT", 0.32, Color(1.3, 1.2, 1.05))
	_octogone(fer, relief, gal); _affiches()
	# les gradins : des planches sur des échafaudages, de chaque côté
	for s in [-1.0, 1.0]:
		for i in 3:
			var x: float = s * (7.3 + i * 0.95); var y := 0.34 + i * 0.40
			for k in 3: b(Vector3(x + (k - 1) * 0.205, y, -3.4), Vector3(0.19, 0.045, 7.6), bo)
			for z in [-6.9, -4.6, -2.2, 0.1]: for e in [-0.27, 0.27]: cyl(Vector3(x + e, y / 2, z), 0.024, y, gal); cyl(Vector3(x + e, 0.012, z), 0.06, 0.024, fer)
			for z in [-6.9, -4.6, -2.2, 0.1]: cyl(Vector3(x, y - 0.045, z), 0.024, 0.66, gal, X)
			for e in [-0.27, 0.27]: cyl(Vector3(x + e, y * 0.45, -3.4), 0.018, 7.2, gal, Basis(Vector3.RIGHT, PI / 2))
		for z in [-6.9, -2.2]: var p := Vector3(s * 8.25, 0.62, z); var d := Vector3(s * 1.95, 0.80, 0); cyl(p, 0.02, d.length(), gal, Basis(Quaternion(Vector3.UP, d.normalized())))
		mur(Vector3(s * 8.3, 0.7, -3.4), Vector3(2.7, 1.4, 7.6))
	# le bookmaker : un guichet grillagé, la caisse, les billets
	b(Vector3(-9.0, 0.52, 7.6), Vector3(0.7, 1.04, 3.2), relief, true); b(Vector3(-9.0, 1.07, 7.6), Vector3(0.95, 0.06, 3.4), bo); _grille(Vector3(-8.75, 1.10, 9.2), Vector3(-8.75, 1.10, 6.0), 1.30); for z in [6.0, 7.6, 9.2]: b(Vector3(-8.75, 1.75, z), Vector3(0.06, 1.3, 0.06), fer)
	b(Vector3(-8.75, 2.42, 7.6), Vector3(0.09, 0.07, 3.3), fer); mur(Vector3(-10.4, 1.2, 7.6), Vector3(2.6, 2.4, 3.2)); _pose("CashRegister_01", Vector3(-9.12, 1.10, 8.72), -PI / 2, false, 0.75)
	for i in 5: _pose("billets_tas" if i % 2 else "billets_pile", Vector3(-9.14 + 0.12 * (i % 2), 1.10, 6.35 + i * 0.36), i * 1.3, false)
	_panneau(Vector3(-8.62, 3.55, 7.6), PI / 2, 4.2); _panneau(Vector3(8.92, 3.55, 2.8), -PI / 2, 4.2); _pose("metal_office_desk", Vector3(-11.2, 0, 7.6), PI / 2, false, 0.9); _pose("billets_caisse", Vector3(-11.2, 0.75, 7.2), 0.3, false); _pose("security_camera_01", Vector3(-11.85, 4.4, 10.6), 2.2, false)
	# le coin du soigneur : une table d'acier, la trousse, des bandages, un seau d'eau rougie
	for x in [-0.38, 0.38]: for z in [-0.85, 0.85]: cyl(Vector3(9.3 + x, 0.42, 5.4 + z), 0.025, 0.84, gal)
	b(Vector3(9.3, 0.80, 5.4), Vector3(0.9, 0.05, 1.9), gal); mur(Vector3(9.3, 0.42, 5.4), Vector3(0.9, 0.84, 1.9)); b(Vector3(9.3, 0.88, 5.4), Vector3(0.92, 0.10, 1.95), mat("cuir", Color(0.16, 0.30, 0.34), 1.2, 0.6)); b(Vector3(9.3, 0.25, 5.4), Vector3(0.8, 0.03, 1.8), gal)
	_pose("medical_box", Vector3(9.32, 0.93, 4.75), 1.2, false); for i in 4: cyl(Vector3(9.05 + 0.10 * (i % 2), 0.965, 5.2 + i * 0.10), 0.035, 0.07, mat("", Color(0.86, 0.83, 0.76), 1, 0.95)); b(Vector3(9.3, 0.94, 5.95), Vector3(0.5, 0.02, 0.5), mat("cuir", Color(0.42, 0.06, 0.05), 1, 0.95))
	cyl(Vector3(8.4, 0.17, 6.5), 0.13, 0.34, gal, Basis.IDENTITY, 0.17); cyl(Vector3(8.4, 0.31, 6.5), 0.155, 0.02, mat("", Color(0.32, 0.03, 0.03), 1, 0.1)); _anneau(Vector3(8.4, 0.34, 6.5), 0.17, 0.008, gal); _pose("metal_stool_03", Vector3(8.3, 0, 4.2), 0.4); _pose("metal_trash_can", Vector3(11.0, 0, 4.4), PI / 2)
	# la buvette : une planche sur des fûts, des bouteilles, des caisses
	b(Vector3(8.6, 0.97, 10.2), Vector3(0.8, 0.06, 3.1), bo); for z in [9.0, 10.2, 11.4]: _pose("Barrel_01" if z != 10.2 else "barrel_03", Vector3(8.6, 0, z), z, false)
	mur(Vector3(8.6, 0.6, 10.2), Vector3(0.8, 1.2, 3.1)); _bouteilles(Vector3(8.75, 1.0, 9.0), Vector3(0, 0, 0.17), 9); for i in 3: _verres(Vector3(8.5, 1.0, 10.75 + i * 0.32), i); _pose("boombox", Vector3(8.75, 1.0, 11.35), -PI / 2 + 0.2, false)
	for i in 5: _pose("plastic_crate_01", Vector3(11.2, 0.31 * (i % 3), 9.2 + (i / 3) * 0.6), PI / 2 + 0.1 * i, false, 1.0)
	_pose("wooden_crate_01", Vector3(11.0, 0, 11.6), 0.2); _pose("hanging_industrial_lamp", Vector3(8.6, 3.3, 10.2), 0.0, false); cyl(Vector3(8.6, 4.9, 10.2), 0.008, 2.6, noir)
	for i in 2: var q: Vector3 = [Vector3(-3.4, 0, 6.4), Vector3(3.2, 0, 6.8)][i]; _pose("barrel_03" if i else "Barrel_01", q, i * 2.0); cyl(q + Vector3(0, 0.90, 0), 0.38, 0.04, bo); _verres(q + Vector3(0, 0.92, 0), i)
	# ce qui traîne : caisses, sacs, chaises, extincteurs, coffret électrique
	for q in [["wooden_crate_02", -10.9, 11.9, 0.1], ["wooden_crate_02", -10.2, 12.2, 1.5], ["old_military_crate", -10.6, 10.7, 0.05], ["trashbag", 10.9, -11.9, 0.4], ["trashbag", 10.2, -12.3, 2.0], ["metal_trash_can", 10.6, -10.6, PI / 2], ["painted_wooden_bench", -4.2, -12.7, 0.0], ["painted_wooden_bench", 4.4, -12.7, 0.0], ["plastic_monobloc_chair_01", 6.4, 7.6, -2.6], ["plastic_monobloc_chair_01", -5.5, 10.9, 2.3], ["plastic_monobloc_chair_01", 4.9, 11.6, -2.0], ["Barrel_01", -11.1, -7.9, 0.0], ["barrel_03", -11.2, -7.1, 1.0], ["Barrel_01", -10.5, -7.4, 2.0]]: _pose(q[0], Vector3(q[1], 0, q[2]), q[3])
	for q in [["old_military_crate", 10.9, 0.6, PI / 2], ["wooden_crate_02", 11.2, 12.3, 1.6], ["wooden_crate_01", -11.2, 4.2, PI / 2], ["plastic_monobloc_chair_01", -4.6, 7.4, -2.2], ["plastic_monobloc_chair_01", -2.2, 7.3, 2.0], ["plastic_monobloc_chair_01", 4.4, 6.0, 0.6], ["metal_stool_03", 7.6, 9.4, 0.0], ["metal_stool_03", 7.6, 11.2, 0.7], ["metal_trash_can", 5.6, 12.9, PI], ["trashbag", 6.8, 12.7, 1.0], ["wooden_crate_02", -7.4, 12.4, 0.3], ["Barrel_01", -8.3, 12.6, 0.3]]: _pose(q[0], Vector3(q[1], 0, q[2]), q[3])
	for q in [Vector3(-3.4, 3.1, 6.4), Vector3(3.2, 3.1, 6.8), Vector3(0, 3.3, 10.4), Vector3(-9.0, 3.0, 7.6), Vector3(9.3, 3.0, 5.4)]: _pose("hanging_industrial_lamp", q, 0.0, false); cyl(q + Vector3(0, (H - q.y) / 2 + 0.2, 0), 0.008, H - q.y - 0.4, noir); cyl(q + Vector3(0, 0.02, 0), 0.05, 0.07, lum(Color(1.0, 0.80, 0.52), 6.0))
	_pose("korean_fire_extinguisher_01", Vector3(-1.7, 0, L / 2 - 0.4), PI, false); _pose("power_box_01", Vector3(W / 2 - 0.12, 1.5, -9.0), -PI / 2, false)

## six affiches de combats, collées de travers sur les murs
func _affiches() -> void:
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/affiches_fosse.webp"); m.roughness = 0.9
	for q in [[-W / 2 + 0.13, 2.45, -5.2, PI / 2, 0], [-W / 2 + 0.13, 2.38, -4.2, PI / 2, 1], [-W / 2 + 0.13, 2.5, 2.4, PI / 2, 4], [W / 2 - 0.13, 2.45, -6.2, -PI / 2, 2], [W / 2 - 0.13, 2.4, 7.4, -PI / 2, 5], [W / 2 - 0.13, 2.5, 8.4, -PI / 2, 3], [-6.4, 2.45, L / 2 - 0.13, PI, 3], [-5.4, 2.5, L / 2 - 0.13, PI, 0], [4.2, 2.45, L / 2 - 0.13, PI, 2], [5.2, 2.36, L / 2 - 0.13, PI, 4], [-6.2, 2.4, -L / 2 + 0.13, 0.0, 5], [6.3, 2.45, -L / 2 + 0.13, 0.0, 1]]:
		var i := MeshInstance3D.new(); var g0 := QuadMesh.new(); g0.size = Vector2(0.86, 1.28); i.mesh = g0; var x := m.duplicate() as StandardMaterial3D; x.uv1_scale = Vector3(1 / 3.0, 0.5, 1); x.uv1_offset = Vector3((q[4] % 3) / 3.0, (q[4] / 3) * 0.5, 0); i.material_override = x; i.position = Vector3(q[0], q[1], q[2]); i.rotation = Vector3(0, q[3], 0.03 * (q[4] % 3 - 1)); add_child(i)

## un pan de vrai grillage gainé, du point a au point z, haut de h
static var _g0: StandardMaterial3D
static func fil() -> StandardMaterial3D:
	if _g0: return _g0
	var a := StandardMaterial3D.new(); a.albedo_texture = load("res://assets/tex/grille_cage.webp"); a.normal_enabled = true; a.normal_texture = load("res://assets/tex/grille_cage_n.webp"); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.alpha_scissor_threshold = 0.35; a.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE; a.alpha_antialiasing_edge = 0.3; a.cull_mode = BaseMaterial3D.CULL_DISABLED; a.roughness = 0.45; a.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; _g0 = a; return a
func _grille(a: Vector3, z: Vector3, h: float) -> void:
	var l := Vector2(z.x - a.x, z.z - a.z).length(); var n := (z - a).cross(Vector3.UP).normalized(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.set_normal(n); st.set_tangent(Plane((z - a).normalized(), 1)); st.set_uv(Vector2(q[0] * l, -q[1] * h) / 0.30); st.add_vertex(a.lerp(z, q[0]) + Vector3(0, q[1] * h, 0))
	var i := MeshInstance3D.new(); i.mesh = st.commit(); i.material_override = fil(); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i)
func _barreau(a: Vector3, z: Vector3, r: float, m: Material) -> void: var d := z - a; cyl((a + z) / 2, r, d.length(), m, Basis(Quaternion(Vector3.UP, d.normalized())))

func _pt(i: int, r := R) -> Vector3: var a := (i + 0.5) * TAU / 8; return PC + Vector3(sin(a) * r, 0, cos(a) * r)
func _octogone(fer: Material, relief: Material, gal: Material) -> void:
	var cu := func(c: Color) -> Material: return mat("cuir", c, 1.4, 0.42)
	var pad := [cu.call(Color(0.62, 0.05, 0.04)), cu.call(Color(0.05, 0.14, 0.52)), cu.call(Color(0.07, 0.07, 0.08))]; var jupe := mat("", Color(0.02, 0.02, 0.022), 1.0, 0.85).duplicate() as StandardMaterial3D; _velouter(jupe, Color(0.10, 0.10, 0.11))
	for q in [[mat("caoutchouc", Color(0.75, 0.75, 0.78), 0.8, 0.8), R + 0.55, Y0 - 0.03], [_toile_(), R, Y0]]:   # l'estrade, puis la toile
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 8: var A0 := _pt(i, q[1]); var B0 := _pt(i + 1, q[1]); for p in [PC, B0, A0]: st.set_normal(Vector3.UP); st.set_uv(Vector2(p.x - PC.x, p.z - PC.z) / (2.0 * R) + Vector2(0.5, 0.5)); st.set_tangent(Plane(1, 0, 0, 1)); st.add_vertex(p + Vector3(0, q[2], 0))
		var so := MeshInstance3D.new(); so.mesh = st.commit(); so.material_override = q[0]; add_child(so)
	for i in 8:
		var a := _pt(i, R + 0.55); var z := _pt(i + 1, R + 0.55); var m := (a + z) / 2; var r := (i + 1) * TAU / 8; var l := a.distance_to(z); var de := (m - PC).normalized()
		_drape(m + Vector3(0, (Y0 - 0.14) / 2, 0) - de * 0.07, l, Y0 - 0.14, r, jupe); b(m + Vector3(0, Y0 - 0.085, 0), Vector3(l + 0.02, 0.11, 0.05), relief, false, r); b(m + Vector3(0, Y0 - 0.155, 0) + de * 0.01, Vector3(l, 0.018, 0.02), lum(Color(1.0, 0.12, 0.07), 3.0), false, r)
		var a2 := _pt(i); var z2 := _pt(i + 1); var m2 := (a2 + z2) / 2; var l2 := a2.distance_to(z2); _grille(a2 + Vector3(0, Y0 + 0.14, 0), z2 + Vector3(0, Y0 + 0.14, 0), 1.76); var pd: Material = pad[0] if i in [1, 2] else (pad[1] if i in [5, 6] else pad[2])
		_barreau(a2 + Vector3(0, Y0 + 1.94, 0), z2 + Vector3(0, Y0 + 1.94, 0), 0.085, pd); _barreau(a2 + Vector3(0, Y0 + 0.09, 0), z2 + Vector3(0, Y0 + 0.09, 0), 0.075, pd)
		for k in range(1, 4): var c := a2.lerp(z2, k / 4.0); for y in [0.09, 1.94]: cyl(c + Vector3(0, Y0 + y, 0), (0.0775 if y < 1 else 0.0875), 0.035, fer, Basis(Quaternion(Vector3.UP, (z2 - a2).normalized())))
		cyl(a2 + Vector3(0, Y0 + 1.0, 0), 0.115, 1.98, pad[0] if i in [2, 3] else (pad[1] if i in [6, 7] else pad[2])); for y in [0.35, 0.8, 1.25, 1.7]: cyl(a2 + Vector3(0, Y0 + y, 0), 0.118, 0.03, fer)
		cyl(a2 + Vector3(0, Y0 + 2.02, 0), 0.115, 0.07, pad[2], Basis.IDENTITY, 0.05); var ex := _pt(i, R + 0.40); _barreau(ex + Vector3(0, Y0, 0), a2 + Vector3(0, Y0 + 1.5, 0), 0.022, gal)
		mur(m2 + Vector3(0, 1.5, 0) + (m2 - PC).normalized() * 0.3, Vector3(l2 + 0.4, 3.0, 0.7), r)
	b(PC + Vector3(0, 0.44, (R + 0.55) * cos(PI / 8) + 0.03), Vector3(2.7, 0.56, 0.03), fer); texte(PC + Vector3(0, 0.44, (R + 0.55) * cos(PI / 8) + 0.055), 0.0, "LA FOSSE", 0.50, Color(1.5, 0.16, 0.10))
	# la porte de la cage, côté nord, ses marches et ses rampes
	var n := PC + Vector3(0, 0, -(R + 0.55) * cos(PI / 8)); for i in 3: b(n + Vector3(0, 0.28 + i * 0.28, -0.75 + i * 0.28), Vector3(1.4, 0.04, 0.30), relief); b(n + Vector3(0, 0.15 + i * 0.28, -0.61 + i * 0.28), Vector3(1.4, 0.24, 0.02), fer)
	for s in [-1.0, 1.0]: _barreau(n + Vector3(s * 0.74, 0, -0.9), n + Vector3(s * 0.74, 1.05, -0.9), 0.022, gal); _barreau(n + Vector3(s * 0.74, 1.05, -0.9), n + Vector3(s * 0.74, 1.85, 0.0), 0.022, gal)
	mur(n + Vector3(0, 0.5, -0.5), Vector3(1.4, 1.0, 1.1)); for s in [-1.0, 1.0]: b(PC + Vector3(s * 0.62, Y0 + 1.0, -R * cos(PI / 8) - 0.02), Vector3(0.06, 1.8, 0.06), fer)
	for y in [0.45, 1.05, 1.6]: b(PC + Vector3(0.62, Y0 + y, -R * cos(PI / 8) - 0.06), Vector3(0.12, 0.12, 0.05), gal)
	# le pont de lumière au-dessus : un carré de poutres en treillis, tenu par des chaînes, quatre gros projecteurs et leurs faisceaux
	var yp := H - 1.15
	for s in [-1.0, 1.0]:
		_pont(PC.z + s * 2.9, yp, 6.2)
		for q in [Vector2(-0.14, -0.14), Vector2(0.14, -0.14), Vector2(-0.14, 0.14), Vector2(0.14, 0.14)]: b(Vector3(s * 2.96 + q.x, yp + q.y, PC.z), Vector3(0.035, 0.035, 5.6), chrome)
		for i in 13: for e in [-0.14, 0.14]: b(Vector3(s * 2.96 + e, yp, PC.z - 2.6 + i * 0.43), Vector3(0.022, 0.30, 0.022), chrome)
		for e in [-1.0, 1.0]: cyl(Vector3(s * 2.96, (yp + H) / 2, PC.z + e * 2.9), 0.014, H - yp, gal)
	for q in [Vector3(-2.6, 0, -1.6), Vector3(2.6, 0, -1.6), Vector3(-2.6, 0, 1.6), Vector3(2.6, 0, 1.6)]:
		var p: Vector3 = PC + q + Vector3(0, yp - 0.38, 0); cyl(p, 0.36, 0.34, noir, Basis.IDENTITY, 0.16); cyl(p + Vector3(0, 0.22, 0), 0.15, 0.12, noir); _anneau(p - Vector3(0, 0.17, 0), 0.36, 0.014, gal); cyl(p - Vector3(0, 0.155, 0), 0.33, 0.01, lum(Color(1.0, 0.96, 0.88), 7.0)); for i in 8: var a := i * TAU / 8; b(p + Vector3(cos(a) * 0.27, 0.04, sin(a) * 0.27), Vector3(0.012, 0.26, 0.05), fer, false, -a)
		var fa := MeshInstance3D.new(); var co := CylinderMesh.new(); co.top_radius = 0.30; co.bottom_radius = 1.9; co.height = 3.6; co.radial_segments = 24; co.rings = 1; co.cap_top = false; co.cap_bottom = false; fa.mesh = co; var am := ShaderMaterial.new(); am.shader = _faisceau(); fa.material_override = am; fa.set_instance_shader_parameter("teinte", Color(1.0, 0.95, 0.86, 0.32)); fa.position = p - Vector3(0, 1.95, 0); fa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fa)
## la toile : tissu, coutures, nom imprimé et vieilles taches brunes qui ne partent plus (tools/art/textures_fosse.py)
static var _t0: StandardMaterial3D
static func _toile_() -> StandardMaterial3D:
	if _t0 == null: _t0 = StandardMaterial3D.new(); _t0.albedo_texture = load("res://assets/tex/toile_cage.webp"); _t0.albedo_color = Color(0.46, 0.45, 0.43); _t0.roughness = 0.82; _t0.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return _t0
## une éclaboussure : une goutte, des bras, des petites autour. Quatre dessins dans la même image
static var _e0: Texture2D
static func eclat() -> Texture2D:
	if _e0: return _e0
	var N := 256; var im := Image.create(N, N, true, Image.FORMAT_RGBA8); im.fill(Color(0.5, 0.5, 0.5, 0)); var ge := RandomNumberGenerator.new(); ge.seed = 21; var B := []
	for k in 4:
		var c0 := Vector2(64 + 128 * (k % 2), 64 + 128 * (k / 2)); B.append([c0, 15.0 + k * 3.0])
		for i in 9: var an := ge.randf() * TAU; var l := ge.randf_range(14, 50); for j in 5: B.append([c0 + Vector2(cos(an), sin(an)) * l * (j + 1) / 5.0, lerpf(8.0, 2.0, j / 4.0) * ge.randf_range(0.6, 1.1)])
		for i in 14: B.append([c0 + Vector2.from_angle(ge.randf() * TAU) * ge.randf_range(24, 58), ge.randf_range(0.8, 3.2)])
	for q in B: for y in range(int(q[0].y - q[1]) - 1, int(q[0].y + q[1]) + 2): for x in range(int(q[0].x - q[1]) - 1, int(q[0].x + q[1]) + 2):
		if x < 0 or y < 0 or x >= N or y >= N: continue
		var a := clampf(q[1] + 0.5 - Vector2(x, y).distance_to(q[0]), 0, 1); if a > im.get_pixel(x, y).a: im.set_pixel(x, y, Color(1, 1, 1, a))
	im.generate_mipmaps(); _e0 = ImageTexture.create_from_image(im); return _e0
static func _rouge(tex: Texture2D) -> ShaderMaterial:
	var s := Shader.new(); s.code = "shader_type spatial; render_mode blend_mix, depth_draw_never, shadows_disabled; uniform sampler2D tex; varying vec4 d; void vertex(){ d = INSTANCE_CUSTOM; } void fragment(){ vec2 u = UV * 0.5 + d.xy; float a = texture(tex, u).a; ALBEDO = mix(vec3(0.105, 0.002, 0.002), vec3(0.040, 0.004, 0.003), d.z); ROUGHNESS = mix(0.12, 0.6, d.z); SPECULAR = 0.6; ALPHA = a * d.w; }"
	var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("tex", tex); return m
func _panneau(p: Vector3, r: float, l: float) -> void:   # les cotes en lettres de lumière
	var B := Basis(Vector3.UP, r); b(p, Vector3(l, 1.7, 0.10), mat("", Color(0.02, 0.02, 0.024), 1, 0.3), false, r); for y in [-0.86, 0.86]: b(p + Vector3(0, y, 0), Vector3(l + 0.06, 0.05, 0.13), chrome, false, r)
	for q in [["ROUGE", Vector2(-l / 2 + 0.16, 0.36), Color(1.0, 0.22, 0.14), 0, 0.27], ["BLEU", Vector2(-l / 2 + 0.16, -0.06), Color(0.35, 0.62, 1.0), 0, 0.27], ["", Vector2(l / 2 - 0.16, 0.36), Color(1.0, 0.80, 0.30), 2, 0.34], ["", Vector2(l / 2 - 0.16, -0.06), Color(1.0, 0.80, 0.30), 2, 0.34], ["", Vector2(0, -0.54), Color(0.92, 0.90, 0.84), 1, 0.27]]:
		var t0 := Label3D.new(); t0.text = q[0]; t0.font = Hud.T2; t0.font_size = 96; t0.pixel_size = q[4] / 96.0; t0.modulate = q[2] * 1.5; t0.outline_size = 0; t0.horizontal_alignment = q[3]; t0.position = p + B * Vector3(q[1].x, q[1].y, 0.07); t0.rotation.y = r; t0.shaded = false; add_child(t0); ecrans.append(t0)

func _lumieres() -> void:
	for q in [Vector3(-2.6, 0, -1.6), Vector3(2.6, 0, -1.6), Vector3(-2.6, 0, 1.6), Vector3(2.6, 0, 1.6)]:
		var l := SpotLight3D.new(); l.light_color = Color(1.0, 0.96, 0.88); l.light_energy = 11.0; l.spot_range = 7.5; l.spot_angle = 46; l.spot_angle_attenuation = 0.7; l.position = PC + q + Vector3(0, H - 1.74, 0); l.rotation.x = -PI / 2; l.shadow_enabled = q.x * q.z > 0 and Reglages.v.q > 0; add_child(l); spots.append(l)
	for q in [Vector3(-6.6, 0, -8.6), Vector3(6.6, 0, -8.6), Vector3(-6.4, 0, 2.2), Vector3(6.4, 0, 2.2)]: lampe(q + Vector3(0, 3.6, 0), Color(1.0, 0.34, 0.22), 2.6, 8.5).light_specular = 0.1
	for q in [[pts.book + Vector3(-0.9, 2.8, 0), Color(1.0, 0.80, 0.52), 3.8], [pts.soin + Vector3(0.9, 2.8, 0), Color(0.90, 0.95, 1.0), 3.2], [pts.bar + Vector3(1.0, 3.0, 0), Color(1.0, 0.76, 0.48), 3.2], [Vector3(0, 3.1, 10.4), Color(1.0, 0.80, 0.58), 4.2], [Vector3(-3.4, 2.9, 6.4), Color(1.0, 0.80, 0.56), 2.6], [Vector3(3.2, 2.9, 6.8), Color(1.0, 0.80, 0.56), 2.6]]: lampe(q[0], q[1], q[2], 9.0).light_specular = 0.2

# ───── les gens
func _ready() -> void:
	Danse.preparer(self)
	for s in [-1.0, 1.0]: for i in 3: for k in ([-6.2, -4.7, -3.0, -1.4, -0.2] if Reglages.v.q > 0 else [-5.6, -3.0, -0.8]): if g.randf() < 0.80: _spectateur(Vector3(s * (7.3 + i * 0.95), 0.37 + i * 0.40, k + g.randf_range(-0.25, 0.25)))
	for k in (16 if Reglages.v.q > 0 else 7): var a := -1.35 + 2.7 * k / (15.0 if Reglages.v.q > 0 else 6.0); if absf(a) > 0.16: _spectateur(PC + Vector3(sin(a), 0, cos(a)) * (5.75 + 0.5 * (k % 2)))
	if Reglages.v.q > 0: for k in 9: var a := -1.15 + 2.3 * k / 8.0; if absf(a) > 0.2: _spectateur(PC + Vector3(sin(a), 0, cos(a)) * (6.95 + 0.4 * (k % 2)))
	_personne("Business_Male_02", Vector3(-10.1, 0, 7.6), PI / 2, "book", ""); _personne("Business_Male_03", Vector3(-7.0, 0, 9.9), PI / 2 + 0.5, "videur", ""); _personne("Business_Male_06", Vector3(1.8, 0, L / 2 - 1.1), PI, "videur", ""); _personne("Male_Adult_05", Vector3(9.0, 0, 6.8), -PI / 2 - 0.4, "soin", ""); _personne("Male_Adult_04", Vector3(9.6, 0, 10.2), -PI / 2, "barman", "")
	for q in [[Vector3(-3.0, 0, 7.1), 2.8], [Vector3(-4.1, 0, 6.2), 1.4], [Vector3(3.9, 0, 6.5), -1.2]]: _personne(_mod(), q[0], q[1], "table", "verre")
	# le sang
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var pl := PlaneMesh.new(); pl.size = Vector2.ONE; mm.mesh = pl; mm.instance_count = 170; mm.visible_instance_count = 0; goutte = mm; taches = MultiMeshInstance3D.new(); taches.multimesh = mm; taches.material_override = _rouge(eclat()); taches.custom_aabb = AABB(PC - Vector3(6, 1, 6), Vector3(12, 4, 12)); add_child(taches)
	var me := MultiMesh.new(); me.transform_format = MultiMesh.TRANSFORM_3D; me.use_custom_data = true; me.mesh = pl; me.instance_count = 1; me.set_instance_transform(0, Transform3D.IDENTITY); me.set_instance_custom_data(0, Color(0, 0, 0.15, 0.96)); var mi := MultiMeshInstance3D.new(); mi.multimesh = me; mi.material_override = _rouge(_mare()); mare = MeshInstance3D.new(); mare.add_child(mi); add_child(mare); mare.visible = false
	gicle = GPUParticles3D.new(); gicle.one_shot = true; gicle.emitting = false; gicle.amount = 26; gicle.lifetime = 0.7; gicle.explosiveness = 1.0; var pm := ParticleProcessMaterial.new(); pm.direction = Vector3(0, 0.35, 1); pm.spread = 28; pm.initial_velocity_min = 1.2; pm.initial_velocity_max = 3.8; pm.gravity = Vector3(0, -9.8, 0); pm.scale_min = 0.4; pm.scale_max = 1.4; gicle.process_material = pm; var sp := SphereMesh.new(); sp.radius = 0.011; sp.height = 0.030; sp.radial_segments = 6; sp.rings = 3; sp.material = mat("", Color(0.36, 0.01, 0.01), 1, 0.15); gicle.draw_pass_1 = sp; add_child(gicle)
static func _mare() -> Texture2D:   # une flaque au bord irrégulier, dans le premier quart de l'image
	var im := Image.create(256, 256, true, Image.FORMAT_RGBA8); im.fill(Color(1, 1, 1, 0)); var br := FastNoiseLite.new(); br.frequency = 0.7
	for y in 128: for x in 128: var u := Vector2(x - 64, y - 64); var r := 46.0 + 14.0 * br.get_noise_2d(cos(u.angle()) * 2, sin(u.angle()) * 2); im.set_pixel(x, y, Color(1, 1, 1, clampf((r - u.length()) / 2.0, 0, 1)))
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func _spectateur(p: Vector3) -> void: var d := PC - p; _personne(_mod(), p, atan2(d.x, d.z), "public", ""); foule[-1].y = p.y

## un nouveau combat : les deux hommes entrent
func lutter(c0: Dictionary) -> void:
	c = c0; for h in hommes: h.queue_free()
	hommes.clear(); for z in porteurs: z.queue_free()
	porteurs.clear(); _vuE = 0; mare.visible = false
	var Z: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones.json"))
	for i in 2: var q := Perso.new(c.L[i].mod); add_child(q); q.equiper(null); hommes.append(q); _couleurs(q, c.L[i].mod, Color("8a1a12") if i == 0 else Color("1a357e"), Z)
	# les traces des combats d'avant restent sur la toile
	var ge := RandomNumberGenerator.new(); ge.seed = c.n; _nT = 0; for i in 46: var r := sqrt(ge.randf()) * R * 0.80; var a := ge.randf() * TAU; _tache(Vector3(sin(a) * r, 0, cos(a) * r), ge.randf_range(0.18, 0.75), 0.55 + 0.4 * ge.randf(), ge)
	for i in 2: ecrans[i].text = c.L[i].n; ecrans[5 + i].text = c.L[i].n; for k in [2, 7]: ecrans[k + i].text = "%.2f" % c.cotes[i]
func _couleurs(n: Node3D, mod: String, co: Color, Z: Dictionary) -> void:   # chacun la couleur de son coin
	if not Z.has(mod): return
	var x0 := co.srgb_to_linear()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null: continue
		for q in m.mesh.get_surface_count():
			var a := m.get_active_material(q) as BaseMaterial3D; if a == null: continue
			var x := ShaderMaterial.new(); x.shader = load("res://assets/teinte.gdshader"); x.set_shader_parameter("tex", a.albedo_texture); x.set_shader_parameter("nor", a.normal_texture); x.set_shader_parameter("zones", load("res://assets/persos/zones/%s.png" % mod)); x.set_shader_parameter("coupe", 0.5 if a.transparency else 0.0)
			for z in ["haut", "bas"]: var k0: Array = Z[mod][z]; x.set_shader_parameter("m_" + z, Vector3(k0[0], k0[1], k0[2])); var f := 1.0 if z == "haut" else 0.35; x.set_shader_parameter(z, Vector4(x0.r * f, x0.g * f, x0.b * f, 1.0))
			m.set_surface_override_material(q, x)
func _tache(p: Vector3, tt: float, vieux: float, ge: RandomNumberGenerator) -> void:
	if _nT >= goutte.instance_count or Vector2(p.x, p.z).length() > R * 0.90: return
	goutte.set_instance_transform(_nT, Transform3D(Basis(Vector3.UP, ge.randf() * TAU).scaled(Vector3(tt, 1, tt)), PC + Vector3(p.x, Y0 + 0.004 + _nT * 0.00004, p.z))); var k := ge.randi() % 4; goutte.set_instance_custom_data(_nT, Color(0.5 * (k % 2), 0.5 * (k / 2), vieux, 0.92 - 0.35 * vieux)); _nT += 1; goutte.visible_instance_count = _nT
func pv(i: int) -> float: return 100.0 if ta < 0 or c.is_empty() else float(Fosse.etat(c, ta).q[i].pv)
## la scène à l'instant ta
func montrer(dt: float) -> void:
	if c.is_empty(): return
	var E := Fosse.etat(c, maxf(ta, 0.0)); var ge := RandomNumberGenerator.new()
	var neuf := 0; for e in c.E: if e[0] <= ta: neuf += 1
	while _vuE < neuf:   # un coup vient de porter
		var e: Array = c.E[_vuE]; _vuE += 1; var v: Dictionary = E.q[1 - e[1]]; var frais: bool = ta - e[0] < 0.25; ge.seed = hash([c.n, _vuE])
		if not e[5] and e[2] > 0: var de: Vector2 = -Vector2(sin(v.yaw), cos(v.yaw)); for i in (3 if e[2] > 1 else 2): var z: Vector2 = v.p + de.rotated(ge.randf_range(-0.9, 0.9)) * ge.randf_range(0.1, 1.2); _tache(Vector3(z.x, 0, z.y), ge.randf_range(0.14, 0.50), 0.0, ge)
		if frais:
			chaud = minf(1.0, chaud + (0.12 if e[5] else 0.30 + 0.5 * float(e[6]))); if not e[5] and e[2] > 0: gicle.position = PC + Vector3(v.p.x, Y0 + 1.55, v.p.y); gicle.rotation.y = v.yaw + PI + (0.7 if e[3] == 0 else -0.7); gicle.restart()
			if brut.is_valid(): brut.call(PC + Vector3(v.p.x, Y0 + 1.4, v.p.y), e)
	var ap: float = ta - c.fin
	for i in 2:
		var h: Perso = hommes[i]; var q: Dictionary = E.q[i]; var p := PC + Vector3(q.p.x, Y0, q.p.y); var an := "boxe"; var mv := 0.7 if ta > 0 and ta < c.fin and E.sol < 0 else 0.0; var yaw: float = q.yaw
		if ta < 0: an = "boxe" if ta > -8.0 or fposmod(t * 0.13 + i * 0.5, 1.0) < 0.55 else "idle"
		if E.sol == i: an = "lie"
		elif ap > 1.4: an = "idle"; yaw = lerp_angle(yaw, 0.0, smoothstep(1.4, 2.4, ap)); 
		if E.sol == i and ap > 6.0: p = _sortie(p, ap - 6.0)   # on le traîne dehors
		h.vivre(Coups.pose(q.k, {"x": p.x, "y": p.y, "z": p.z, "yaw": yaw, "an": an, "mv": mv}), dt, false)
		if ap > 1.6 and E.sol != i: for s in [["L", 1.0], ["R", -1.0]]: h.bras(s[0], Vector3(s[1] * (0.34 + 0.05 * sin(t * 7.0)), 1.92 + 0.06 * sin(t * 7.0), 0.10), Vector3(s[1], -0.4, 0))
	if ap > 0: var q: Dictionary = E.q[1 - c.g]; mare.visible = true; var r := 1.75 * smoothstep(0.2, 9.0, ap) + 0.05; var de := -Vector2(sin(q.yaw), cos(q.yaw)) * 1.45; mare.transform = Transform3D(Basis.from_scale(Vector3(r, 1, r)), PC + Vector3(q.p.x + de.x, Y0 + 0.013, q.p.y + de.y))
	_porter(E, ap, dt); _affiche(ap)
func _sortie(p: Vector3, x: float) -> Vector3:
	var a := PC + Vector3(0, Y0, -R * 0.80); var z := PC + Vector3(0, 0.0, -R - 2.2); var l := p.distance_to(a) / 1.1; return p.lerp(a, clampf(x / l, 0, 1)) if x < l else a.lerp(z, clampf((x - l) / 2.6, 0, 1))
func _porter(E: Dictionary, ap: float, dt: float) -> void:
	if ap < 3.0: return
	if porteurs.is_empty(): for i in 2: var q := Perso.new(["Male_Adult_02", "Male_Adult_01"][i]); add_child(q); q.equiper(null); porteurs.append(q)
	var v: Dictionary = E.q[1 - c.g]; var pv0 := PC + Vector3(v.p.x, Y0, v.p.y); var b0 := _sortie(pv0, maxf(0.0, ap - 6.0)); var avant := PC + Vector3(0, Y0, -R * 0.80)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var de := Vector3(sin(v.yaw), 0, cos(v.yaw)); var place := b0 - de * (0.9 if i == 0 else -0.1) + Vector3(de.z, 0, -de.x) * 0.55 * s; var p := (avant + Vector3(s * 0.4, 0, 0)).lerp(place, smoothstep(3.0, 5.6, ap)); var d := pv0 - p if ap < 6.0 else avant - pv0; var bouge: bool = ap < 5.6 or ap > 6.0 and b0.y > 0.05
		porteurs[i].vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": atan2(d.x, d.z), "an": "idle" if bouge else "crouch", "mv": 1.1 if bouge else 0.0}, dt, false)
func _affiche(ap: float) -> void:
	var s := "FAITES VOS JEUX   %d" % ceili(-ta) if ta < 0 else ("%d %%   ·   %d %%" % [roundi(pv(0)), roundi(pv(1))] if ap < 0 else "VAINQUEUR : %s" % ["ROUGE", "BLEU"][c.g]); for k in [4, 9]: ecrans[k].text = s
func _process(dt: float) -> void:
	t += dt; temps += dt * bpm / 60.0; chaud = maxf(0.0, chaud - dt * 0.42); montrer(dt)
	for l in spots: l.light_energy = 11.0 * (1.0 if ta > -4.0 else 0.72)
	for e in foule: _vivre(e, dt)
func _vivre(e: Dictionary, dt: float) -> void:
	if e.role != "public" or fuite: super._vivre(e, dt); return
	var q: Perso = e.n; e.t -= dt; var fort: bool = chaud > 0.30 or not c.is_empty() and ta > c.fin and ta < c.fin + 7.0
	var veut := "cheer_01" if fort and e.dec == 0.0 or fort and e.t < 1.0 else ("nuit_poings" if ta > 0 and e.dec > 0 else ("gestic_talk_angry_01" if ta > 0 else "idle_neutral_01"))
	if e.get("fait", "") != veut and e.t <= 0: e.fait = veut; e.t = g.randf_range(0.8, 2.4); q.jouer(veut); q.ap.seek(g.randf() * 1.5, true)
	e.p.y = e.y
