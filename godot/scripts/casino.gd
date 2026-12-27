class_name Casino extends Salle
## Le Casino du Lac : ce qui se voit et où sont les choses. Trente machines à sous (les quinze de Machines, deux fois), deux blackjacks, deux roulettes, un salon de poker, la caisse, le bar, la roue du jour et sa voiture.
## Les règles sont dans Machines et Cartes ; les gestes et l'argent dans Jetons ; ce qu'on voit pendant qu'on joue dans Bandit (machines) et Tapis (tables).
## L'entrée est au sud. À gauche la caisse puis les machines, à droite les tables, au fond le bar et le poker.
const VOITURE := "aventador"
var jeux: Array = []           # {t: sous / bj / rou / pok, k, p: où l'on s'assoit, r: vers où l'on regarde, c: le centre du jeu, ecran, pris}
var roue: MeshInstance3D
var plateau: Node3D            # la voiture à gagner, sur son plateau qui tourne
var or_m: Material
var bois_m: Material
var cuir_m: Material
var croupiers := {}            # numéro du jeu : son croupier
var habitues: Array = []       # les quatre du poker
static var _me := {}
static func image(n: String) -> Texture2D: return load("res://assets/casino/%s.webp" % n)

func _init(nuit0 := 0.0) -> void: super._init("casino", nuit0)
func _facade() -> void: pass
func _casino() -> void:
	H = 5.6; or_m = mat("laiton", Color(1.0, 0.84, 0.55), 0.8, 0.30, 0.85); bois_m = mat("boiserie", Color(0.46, 0.26, 0.20), 0.35, 0.35); cuir_m = mat("cuir", Color(0.34, 0.10, 0.10), 1.4, 0.5)
	env.ambient_light_energy = 0.62; env.ambient_light_color = Color(1.0, 0.86, 0.74); env.background_color = Color(0.02, 0.01, 0.01); env.glow_intensity = 0.5
	pts = {"entree": Vector3(0, 0, L / 2 - 2.2), "sortie": Vector3(0, 0, L / 2 - 0.9), "caisse": Vector3(-12.6, 0, 16.0), "bar": Vector3(-9.5, 0, -17.6), "roue": Vector3(12.6, 0, 18.6), "voiture": Vector3(11.0, 0, 13.6)}
	_coque(); _entree(); _bornes(); _tables(); _bar(); _gens()

# ───── les murs, les colonnes, le plafond à caissons
func _coque() -> void:
	var sol := StandardMaterial3D.new(); sol.albedo_texture = image("moquette"); sol.uv1_triplanar = true; sol.uv1_world_triplanar = true; sol.uv1_scale = Vector3.ONE * 0.42; sol.roughness = 0.95; sol.albedo_color = Color(0.95, 0.92, 0.92)
	var ma := mat("marbre", Color(0.95, 0.90, 0.84), 0.35, 0.16); var mn := mat("marbre_noir", Color(0.9, 0.86, 0.86), 0.4, 0.14); var mur_ := mat("", Color(0.36, 0.09, 0.11), 1, 0.8); var cr := mat("", Color(0.90, 0.84, 0.74), 1, 0.8)
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), sol); b(Vector3(0, 0.004, 2.0), Vector3(4.2, 0.012, L - 4.0), ma); b(Vector3(0, 0.004, L / 2 - 5.2), Vector3(W, 0.012, 10.4), ma)
	for s in [-1.0, 1.0]: b(Vector3(s * 2.16, 0.006, 2.0), Vector3(0.16, 0.014, L - 4.0), mn); b(Vector3(s * 2.05, 0.007, 2.0), Vector3(0.03, 0.016, L - 4.0), or_m)
	b(Vector3(0, 0.006, L / 2 - 10.5), Vector3(W, 0.014, 0.22), mn)
	b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), cr)
	for q in [[0, -L / 2 - 0.1, W, 0.2], [0, L / 2 + 0.1, W, 0.2], [-W / 2 - 0.1, 0, 0.2, L], [W / 2 + 0.1, 0, 0.2, L]]:
		var fin: bool = q[2] < 1; var pl := func(y: float, h: float, e: float, m: Material) -> void: b(Vector3(q[0], y, q[1]), Vector3(q[2] + (e if fin else 0.0), h, q[3] + (0.0 if fin else e)), m)
		mur(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3])); pl.call(H / 2, H, 0.0, mur_); pl.call(0.62, 1.24, 0.06, bois_m); pl.call(1.27, 0.06, 0.14, or_m); pl.call(0.09, 0.18, 0.12, mn); pl.call(H - 0.14, 0.28, 0.30, cr); pl.call(H - 0.34, 0.07, 0.20, or_m); pl.call(H - 0.42, 0.03, 0.10, lum(Color(1.0, 0.72, 0.38), 1.6))
	for i in 6:   # poutres et rubans de lumière
		var z := -L / 2 + 3.6 + i * 7.36; b(Vector3(0, H - 0.16, z), Vector3(W, 0.34, 0.5), cr); b(Vector3(0, H - 0.34, z), Vector3(W, 0.04, 0.56), or_m)
	for x in [-9.7, 9.7]: b(Vector3(x, H - 0.16, 0), Vector3(0.5, 0.33, L), cr); b(Vector3(x, H - 0.335, 0), Vector3(0.56, 0.04, L), or_m)
	for x in [-3.3, 3.3]: for z in [-14.8, -7.4, 0.0, 7.4, 14.8]: _colonne(Vector3(x, 0, z), mn if absf(z) > 10 else ma)
	for x in [-1.0, 1.0]:   # des panneaux moulurés sur les murs
		for i in 9: var z := -L / 2 + 2.4 + i * 4.9; for q in [[1.62, 4.5], [4.55, 4.5]]: b(Vector3(x * (W / 2 - 0.015), q[0], z), Vector3(0.05, 0.05, 4.0), or_m)
		for i in 9: var z := -L / 2 + 2.4 + i * 4.9; for d in [-2.0, 2.0]: b(Vector3(x * (W / 2 - 0.015), 3.085, z + d), Vector3(0.05, 2.98, 0.05), or_m)
	# les lustres et la lumière de la salle
	for z in [11.4, 3.7, -3.7, -11.4]: _lustre(Vector3(0, H - 0.3, z)); lampe(Vector3(0, 3.7, z), Color(1.0, 0.80, 0.56), 3.6, 9.5, z > 0 and z < 5)
	for q in [Vector3(-13.6, 4.4, 4.4), Vector3(-13.6, 4.4, -4.6), Vector3(-7.0, 4.4, -0.2)]: lampe(q, Color(1.0, 0.70, 0.62), 2.6, 8.5)
	for x in [-14.0, 14.0]: lampe(Vector3(x, 4.2, 17.0), Color(1.0, 0.84, 0.62), 3.4, 9.0)
	for q in [Vector3(7.0, 3.5, 7.4), Vector3(13.6, 3.5, 7.4), Vector3(7.0, 3.5, 0.0), Vector3(13.6, 3.5, 0.0), Vector3(10.6, 3.5, -9.6)]: _abatjour(q)
	for x in [-1.0, 1.0]: for z in [-9.0, -1.6, 5.8]:   # des miroirs dorés, des tableaux
		for d in [-2.2, 2.2]: b(Vector3(x * (W / 2 - 0.05), 2.9, z + d), Vector3(0.06, 0.34, 0.12), or_m); cyl(Vector3(x * (W / 2 - 0.16), 3.04, z + d), 0.05, 0.22, lum(Color(1.0, 0.80, 0.52), 3.6), Basis.IDENTITY, 0.09)
		var m := pose("ornate_mirror_01" if z == -1.6 else "fancy_picture_frame_01", Vector3(x * (W / 2 - 0.05), 2.2, z), -x * PI / 2, 1.0, false); var a := m.mesh.get_aabb(); m.position.y = 3.0 - a.get_center().y; if z != -1.6: _toile(m, int(z + 20) % 8)
func _colonne(p: Vector3, m: Material) -> void:
	cyl(p + Vector3(0, H / 2, 0), 0.30, H, m); cyl(p + Vector3(0, 0.12, 0), 0.44, 0.24, or_m, Basis.IDENTITY, 0.38); cyl(p + Vector3(0, 0.30, 0), 0.36, 0.12, or_m, Basis.IDENTITY, 0.31); cyl(p + Vector3(0, H - 0.62, 0), 0.31, 0.44, or_m, Basis.IDENTITY, 0.50); b(p + Vector3(0, H - 0.36, 0), Vector3(1.04, 0.10, 1.04), or_m); mur(p + Vector3(0, H / 2, 0), Vector3(0.62, H, 0.62))
func _lustre(p: Vector3) -> void:   # trois couronnes de cristal
	var v := lum(Color(1.0, 0.82, 0.55), 5.0); var cri := mat("", Color(1.0, 0.95, 0.86), 1, 0.05, 0.4); cyl(p + Vector3(0, -0.45, 0), 0.025, 0.9, or_m); cyl(p + Vector3(0, -0.02, 0), 0.22, 0.08, or_m)
	for c in [[0.95, -1.0, 22], [0.64, -1.32, 15], [0.32, -1.60, 8]]:
		for i in c[2]:
			var a: float = i * TAU / c[2]; var q := p + Vector3(cos(a) * c[0], c[1], sin(a) * c[0]); b(q, Vector3(0.05, 0.05, TAU * c[0] / c[2] + 0.02), or_m, false, -a); cyl(q + Vector3(0, 0.09, 0), 0.018, 0.12, v); cyl(q - Vector3(0, 0.13, 0), 0.004, 0.2, cri, Basis.IDENTITY, 0.03); if i % 3 == 0: b(p + Vector3(cos(a) * c[0] / 2, c[1] + 0.10, sin(a) * c[0] / 2), Vector3(c[0], 0.02, 0.02), or_m, false, -a)
	cyl(p + Vector3(0, -1.86, 0), 0.02, 0.24, cri, Basis.IDENTITY, 0.09)
func _abatjour(p: Vector3) -> void:   # un abat-jour vert et or au-dessus de chaque table
	cyl(p + Vector3(0, (H - p.y) / 2, 0), 0.012, H - p.y, or_m)
	for s in [-0.75, 0.0, 0.75]: cyl(p + Vector3(s, -0.62, 0), 0.24, 0.20, mat("", Color(0.05, 0.22, 0.15), 1, 0.3), Basis.IDENTITY, 0.08); cyl(p + Vector3(s, -0.73, 0), 0.25, 0.02, or_m); cyl(p + Vector3(s, -0.72, 0), 0.20, 0.03, lum(Color(1.0, 0.86, 0.62), 4.0)); cyl(p + Vector3(s, -0.26, 0), 0.008, 0.52, or_m)
	b(p, Vector3(1.7, 0.035, 0.035), or_m); var l := lampe(p + Vector3(0, -0.95, 0), Color(1.0, 0.88, 0.70), 2.1, 5.2); l.light_specular = 0.05

# ───── l'entrée : la porte, la caisse et ses barreaux, la roue du jour, la voiture
func _entree() -> void:
	var z := L / 2; for s in [-1.0, 1.0]: b(Vector3(s * 0.72, 1.35, z - 0.02), Vector3(1.40, 2.7, 0.08), or_m); b(Vector3(s * 0.72, 1.40, z - 0.05), Vector3(1.14, 2.3, 0.06), mat("", Color(0.05, 0.06, 0.09), 1, 0.05, 0.3)); cyl(Vector3(s * 0.16, 1.2, z - 0.13), 0.02, 0.9, or_m)
	b(Vector3(0, 2.86, z - 0.04), Vector3(3.3, 0.30, 0.16), or_m); texte(Vector3(0, 3.42, z - 0.08), PI, "LE CASINO DU LAC", 0.62, Color(1.0, 0.80, 0.42)); b(Vector3(0, 0.012, z - 2.8), Vector3(2.6, 0.02, 5.4), mat("tapis", Color(0.62, 0.12, 0.14), 0.5))
	for s in [-1.0, 1.0]: pose("ArmChair_01", Vector3(s * 5.4, 0, z - 1.0), PI, 1.0); pose("ArmChair_01", Vector3(s * 7.4, 0, z - 1.0), PI, 1.0); pose("side_table_01", Vector3(s * 6.4, 0, z - 0.9), 0, 1.0); _plante(Vector3(s * 3.4, 0, z - 0.9))
	# la caisse
	var x := -13.6; b(Vector3(x, 0.55, 16.0), Vector3(0.62, 1.10, 7.0), bois_m, true); b(Vector3(x, 1.12, 16.0), Vector3(0.86, 0.06, 7.1), mat("marbre_noir", Color(0.9, 0.86, 0.86), 0.4, 0.14)); b(Vector3(x, 2.72, 16.0), Vector3(0.40, 0.46, 7.1), bois_m); b(Vector3(x, 2.97, 16.0), Vector3(0.52, 0.06, 7.2), or_m); mur(Vector3(x, 2.0, 16.0), Vector3(0.3, 2.4, 7.0))
	for i in 57: var zz := 12.56 + i * 0.123; if fposmod(zz - 12.5, 2.33) > 0.62 or fposmod(zz - 12.5, 2.33) < 0.02: cyl(Vector3(x, 1.82, zz), 0.011, 1.36, or_m)
	for y in [1.62, 2.10]: b(Vector3(x, y, 16.0), Vector3(0.03, 0.03, 7.0), or_m)
	for q in [12.5, 19.5]: b(Vector3(x, H / 2, q), Vector3(0.7, H, 0.3), bois_m, true); b(Vector3(-15.8, H / 2, q), Vector3(4.4, H, 0.2), bois_m, true)
	texte(Vector3(x + 0.23, 2.72, 16.0), PI / 2, "CAISSE", 0.36, Color(1.0, 0.80, 0.42)); poser("lieux", "coffre3", Vector3(-W / 2 + 0.62, 0, 14.0), PI / 2); poser("lieux", "coffre3_porte", Vector3(-W / 2 + 0.62, 0, 14.0), PI / 2)
	for i in 4: for k in 9: _pile(Vector3(-W / 2 + 0.35, 1.06 + 0.0, 16.4 + i * 0.5 + (k % 3) * 0.13), 6 + (i * 5 + k * 3) % 9, (i + k) % 6) if k < 3 else null
	b(Vector3(-W / 2 + 0.36, 0.53, 17.4), Vector3(0.6, 1.04, 2.8), bois_m, true); lampe(Vector3(-15.9, 3.0, 16.0), Color(1.0, 0.90, 0.72), 2.4, 5.0)
	# la roue du jour
	var R: Vector3 = pts.roue; R.z = z - 0.32; roue = MeshInstance3D.new(); var d := QuadMesh.new(); d.size = Vector2(2.5, 2.5); roue.mesh = d; var a := StandardMaterial3D.new(); a.albedo_texture = image("roue"); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.roughness = 0.35; a.emission_enabled = true; a.emission_texture = a.albedo_texture; a.emission_energy_multiplier = 0.35; roue.material_override = a
	roue.position = Vector3(R.x, 2.15, R.z); roue.rotation.y = PI; add_child(roue); cyl(Vector3(R.x, 2.15, R.z + 0.08), 1.32, 0.10, or_m, Basis(Vector3.RIGHT, PI / 2)); cyl(Vector3(R.x, 3.50, R.z - 0.04), 0.10, 0.05, mat("", Color(0.75, 0.10, 0.10), 1, 0.3), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(R.x, 3.40, R.z - 0.05), Vector3(0.05, 0.22, 0.03), mat("", Color(0.75, 0.10, 0.10), 1, 0.3))
	b(Vector3(R.x, 0.42, R.z), Vector3(1.6, 0.84, 0.5), bois_m, true); b(Vector3(R.x, 0.86, R.z), Vector3(1.7, 0.05, 0.6), or_m); texte(Vector3(R.x, 3.86, z - 0.14), PI, "LA ROUE DU JOUR", 0.34, Color(1.0, 0.80, 0.42))
	# la voiture à gagner
	var V: Vector3 = pts.voiture; cyl(V + Vector3(0, 0.12, 0), 3.0, 0.24, mat("marbre_noir", Color(0.9, 0.86, 0.86), 0.4, 0.14)); cyl(V + Vector3(0, 0.245, 0), 3.02, 0.03, or_m); cyl(V + Vector3(0, 0.02, 0), 3.08, 0.04, lum(Color(1.0, 0.72, 0.36), 2.6)); mur(V + Vector3(0, 0.6, 0), Vector3(4.6, 1.2, 4.6))
	plateau = Node3D.new(); plateau.position = V + Vector3(0, 0.262, 0); add_child(plateau)
	for i in 14: var an := i * TAU / 14; var q := V + Vector3(cos(an), 0, sin(an)) * 3.7; cyl(q + Vector3(0, 0.45, 0), 0.03, 0.9, or_m); cyl(q + Vector3(0, 0.93, 0), 0.05, 0.06, or_m); cyl(q + Vector3(0, 0.02, 0), 0.14, 0.04, or_m); var q2 := V + Vector3(cos(an + TAU / 28), 0, sin(an + TAU / 28)) * 3.62; b(q2 + Vector3(0, 0.74, 0), Vector3(0.05, 0.05, TAU * 3.7 / 14 - 0.05), mat("", Color(0.55, 0.05, 0.08), 1, 0.9), false, -(an + TAU / 28))
	for q in [Vector3(2.6, 4.6, 2.0), Vector3(-2.6, 4.6, 1.2)]: var l := SpotLight3D.new(); l.position = V + q; l.spot_range = 9; l.spot_angle = 34; l.light_energy = 9.0; l.light_color = Color(1.0, 0.95, 0.86); add_child(l); l.look_at_from_position(V + q, V + Vector3.UP * 0.5)
func _plante(p: Vector3) -> void: pose("planter_box_01", p, 0, 1.0); for i in 3: pose("potted_plant_04", p + Vector3(-0.26 + i * 0.26, 0.24, 0), i * 1.4, 2.6 + 0.4 * (i % 2), false)

# ───── les jetons : une pile
const JETONS := [Color(0.88, 0.86, 0.80), Color(0.72, 0.08, 0.10), Color(0.08, 0.34, 0.72), Color(0.06, 0.44, 0.24), Color(0.07, 0.07, 0.09), Color(0.42, 0.14, 0.60)]
static func jeton_mat(c: int) -> StandardMaterial3D:
	if not _me.has(c): var a := StandardMaterial3D.new(); a.albedo_color = JETONS[c]; a.roughness = 0.45; _me[c] = a
	return _me[c]
func _pile(p: Vector3, n: int, c: int) -> void: for i in n: cyl(p + Vector3(0, 0.004 + i * 0.0085, 0), 0.0215, 0.0072, jeton_mat(c) if i % 5 != 4 else jeton_mat(0))

# ───── les machines à sous
const PROFIL := [Vector2(-0.34, 0.0), Vector2(0.26, 0.0), Vector2(0.27, 0.60), Vector2(0.42, 0.74), Vector2(0.42, 0.80), Vector2(0.16, 0.90), Vector2(0.10, 1.53), Vector2(0.17, 1.57), Vector2(0.17, 2.42), Vector2(0.06, 2.50), Vector2(-0.34, 2.50)]   # vu de côté : (avant, hauteur)
static func _borne() -> ArrayMesh:
	if _me.has("borne"): return _me.borne
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P := PackedVector2Array(PROFIL); var l := 0.42; var T := Geometry2D.triangulate_polygon(P)
	for i in P.size():
		var u := P[i]; var v := P[(i + 1) % P.size()]; var n := Vector3(0, -(v.x - u.x), v.y - u.y).normalized(); if n.length() < 0.5: continue
		for q in [[-l, u], [l, u], [l, v], [-l, u], [l, v], [-l, v]]: s.set_normal(n); s.add_vertex(Vector3(q[0], q[1].y, q[1].x))
	for sx in [-1.0, 1.0]:
		for i in range(0, T.size(), 3):
			for k in ([0, 1, 2] if sx > 0 else [0, 2, 1]): var q := P[T[i + k]]; s.set_normal(Vector3(sx, 0, 0)); s.add_vertex(Vector3(sx * l, q.y, q.x))
	_me.borne = s.commit(); return _me.borne
static func ecran_mat(k: String) -> ShaderMaterial:
	if not _me.has(k): var a := ShaderMaterial.new(); a.shader = load("res://shaders/ecran_sous.gdshader"); a.set_shader_parameter("planche", image(k)); a.set_shader_parameter("fond", image(k + "_fond")); a.set_shader_parameter("n", float(Machines.M[k].w.size())); var c := Color(Machines.M[k].co); a.set_shader_parameter("teinte", Vector3(c.r, c.g, c.b)); _me[k] = a
	return _me[k]
func _bornes() -> void:
	var K := Machines.M.keys(); var n := 0; var P := []
	for i in 8: P.append([Vector3(-W / 2 + 0.36, 0, 7.6 - i * 2.0), PI / 2])
	for i in 5: P.append([Vector3(-12.55, 0, 5.6 - i * 2.2), -PI / 2]); P.append([Vector3(-11.85, 0, 5.6 - i * 2.2), PI / 2])
	for i in 6: P.append([Vector3(-6.95, 0, 6.7 - i * 2.2), -PI / 2]); P.append([Vector3(-6.25, 0, 6.7 - i * 2.2), PI / 2])
	for q in P: _une(K[(n * 7) % 15] if n < 15 else K[(n * 7 + 4) % 15], q[0], q[1]); n += 1
	for x in [-12.2, -6.6]:   # l'estrade et l'enseigne lumineuse de chaque rangée
		var l := 10.4 if x < -10 else 12.6; var z := 1.2; b(Vector3(x, 0.03, z), Vector3(1.7, 0.06, l), mat("marbre_noir", Color(0.9, 0.86, 0.86), 0.4, 0.14)); b(Vector3(x, 2.62, z), Vector3(0.5, 0.16, l), or_m); b(Vector3(x, 2.74, z), Vector3(0.16, 0.10, l - 0.2), lum(Color(1.0, 0.45, 0.70), 2.4))
func _une(k: String, p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var X := Transform3D(B, p); var co := Color(Machines.M[k].co); var corps_ := mat("", Color(0.055, 0.05, 0.06), 1, 0.22, 0.5); if not lots.has(corps_): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[corps_] = s
	(lots[corps_] as SurfaceTool).append_from(_borne(), 0, X); mur(p + Vector3(0, 1.25, 0) + B * Vector3(0, 0, -0.02), Vector3(0.84, 2.5, 0.72), r); var li := lum(co, 2.6)
	for s in [-1.0, 1.0]:   # filets de lumière et joncs dorés
		_plaque(X, Vector3(s * 0.405, 1.99, 0.176), Vector3(0.022, 0.84, 0.014), li); _plaque(X, Vector3(s * 0.405, 1.215, 0.135), Vector3(0.022, 0.62, 0.014), li, -0.095); _plaque(X, Vector3(s * 0.405, 0.32, 0.268), Vector3(0.022, 0.56, 0.014), li)
	_plaque(X, Vector3(0, 0.77, 0.424), Vector3(0.84, 0.05, 0.012), or_m); _plaque(X, Vector3(0, 1.55, 0.14), Vector3(0.84, 0.035, 0.08), or_m); _plaque(X, Vector3(0, 0.34, 0.268), Vector3(0.62, 0.42, 0.01), or_m); _plaque(X, Vector3(0, 0.34, 0.272), Vector3(0.58, 0.38, 0.012), bois_m); _plaque(X, Vector3(0, 0.03, 0.27), Vector3(0.84, 0.06, 0.02), or_m)
	for i in 5: _plaque(X, Vector3(-0.30 + i * 0.105, 0.852, 0.31), Vector3(0.078, 0.022, 0.05), lum([Color(1.0, 0.9, 0.7), Color(1.0, 0.35, 0.25), Color(1.0, 0.75, 0.2)][i % 3], 1.2), 0.367)
	cyl(X * Vector3(0.29, 0.856, 0.30), 0.062, 0.03, or_m, B * Basis(Vector3.RIGHT, 0.367)); cyl(X * Vector3(0.29, 0.868, 0.304), 0.050, 0.03, li, B * Basis(Vector3.RIGHT, 0.367))
	var af := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.75, 0.80); af.mesh = q; var ka := k + "a"
	if not _me.has(ka): var a := StandardMaterial3D.new(); a.albedo_color = Color.BLACK; a.emission_enabled = true; a.emission = Color.BLACK; a.emission_texture = image(k + "_aff"); a.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; a.emission_energy_multiplier = 1.25; a.uv1_scale = Vector3(1, 0.80, 1); a.uv1_offset = Vector3(0, 0.04, 0); a.roughness = 0.2; _me[ka] = a
	af.material_override = _me[ka]; af.transform = X * Transform3D(Basis.IDENTITY, Vector3(0, 1.99, 0.178)); add_child(af)
	var ec := MeshInstance3D.new(); var q2 := QuadMesh.new(); q2.size = Vector2(0.76, 0.57); ec.mesh = q2; ec.material_override = ecran_mat(k); ec.transform = X * Transform3D(Basis(Vector3.RIGHT, -0.095), Vector3(0, 1.215, 0.139)); add_child(ec); ec.set_instance_shader_parameter("ph", fposmod(jeux.size() * 0.37, 5.0))
	for m in [af, ec]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var si := p + B * Vector3(0, 0, 0.98); _tabouret(si, 0.46); jeux.append({"t": "sous", "k": k, "p": si, "r": r + PI, "c": X * Vector3(0, 1.215, 0.14), "ecran": ec, "pris": false, "f": B * Vector3(0, 0, 1)})
func _plaque(X: Transform3D, c: Vector3, t: Vector3, m: Material, inc := 0.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := BoxMesh.new(); x.size = t; (lots[m] as SurfaceTool).append_from(x, 0, X * Transform3D(Basis(Vector3.RIGHT, inc), c))
func _tabouret(p: Vector3, h: float) -> void: cyl(p + Vector3(0, h - 0.03, 0), 0.20, 0.09, cuir_m, Basis.IDENTITY, 0.19); cyl(p + Vector3(0, h - 0.08, 0), 0.205, 0.03, or_m); cyl(p + Vector3(0, h / 2, 0), 0.03, h, or_m); cyl(p + Vector3(0, 0.02, 0), 0.21, 0.04, or_m, Basis.IDENTITY, 0.19); mur(p + Vector3(0, h / 2, 0), Vector3(0.3, h, 0.3))

# ───── les tables : un contour, son tapis, son bourrelet de cuir et son jupon de bois
const Y := 0.80
func _contour(P: PackedVector2Array, c: Vector3, tex: String, R: Rect2) -> void:   # R : la part du monde (autour de c) que couvre l'image du tapis
	var m := MeshInstance3D.new(); var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var T := Geometry2D.triangulate_polygon(P)
	for i in range(0, T.size(), 3): for k in [0, 1, 2]: var q := P[T[i + k]]; s.set_normal(Vector3.UP); s.set_uv((q - R.position) / R.size); s.add_vertex(Vector3(q.x, 0, q.y))
	m.mesh = s.commit(); var a := StandardMaterial3D.new(); a.albedo_texture = image(tex); a.roughness = 0.95; a.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = a; m.position = c + Vector3(0, Y, 0); add_child(m)
	for i in P.size():
		var u := P[i]; var v := P[(i + 1) % P.size()]; var d := v - u; var l := d.length(); var r := atan2(d.x, d.y); var mi := (u + v) / 2; var ce := c + Vector3(mi.x, 0, mi.y); var n := Vector2(d.y, -d.x).normalized(); if n.dot(mi) < 0: n = -n
		var bo := Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, PI / 2); cyl(ce + Vector3(n.x * 0.05, Y + 0.012, n.y * 0.05), 0.062, l + 0.05, cuir_m, bo); b(ce + Vector3(n.x * 0.03, Y - 0.10, n.y * 0.03), Vector3(0.05, 0.16, l + 0.05), bois_m, false, r); b(ce + Vector3(n.x * 0.035, Y - 0.17, n.y * 0.035), Vector3(0.06, 0.02, l + 0.05), or_m, false, r)
func _pied(c: Vector3, t: Vector2) -> void:
	b(c + Vector3(0, 0.36, 0), Vector3(t.x, 0.68, t.y), bois_m); b(c + Vector3(0, 0.05, 0), Vector3(t.x + 0.12, 0.10, t.y + 0.12), or_m); mur(c + Vector3(0, 0.42, 0), Vector3(t.x + 0.7, 0.84, t.y + 0.35))
func _tables() -> void:
	for x in [6.6, 13.4]: _blackjack(Vector3(x, 0, 7.4), 7.4 if x < 10 else 7.4)
	for x in [6.6, 13.4]: _roulette(Vector3(x, 0, 0.0))
	_salon(Vector3(10.6, 0, -9.6))
func _blackjack(c: Vector3, _z: float) -> void:
	var P := PackedVector2Array([Vector2(-1.10, -0.42), Vector2(1.10, -0.42)]); for i in 19: var a := i * PI / 18; P.append(Vector2(cos(a) * 1.10, -0.10 + sin(a) * 0.86))
	_contour(P, c, "tapis_bj", Rect2(-1.10, -0.46, 2.2, 1.24)); _pied(c + Vector3(0, 0, 0.1), Vector2(1.0, 0.5)); var y := Vector3(0, Y, 0)
	b(c + y + Vector3(0, 0.02, -0.31), Vector3(0.78, 0.04, 0.16), or_m); for i in 6: for k in 2: _pile(c + y + Vector3(-0.30 + i * 0.12, 0.03, -0.35 + k * 0.07), 8 + (i * 3 + k) % 6, i)
	b(c + y + Vector3(-0.78, 0.07, -0.22), Vector3(0.14, 0.13, 0.30), mat("", Color(0.05, 0.05, 0.06), 1, 0.2, 0.3), false, 0.4); b(c + y + Vector3(0.80, 0.04, -0.24), Vector3(0.12, 0.07, 0.18), mat("", Color(0.05, 0.05, 0.06), 1, 0.2, 0.3), false, -0.3)
	var n := jeux.size(); jeux.append({"t": "bj", "k": "", "p": c + Vector3(0, 0, 1.22), "r": PI, "c": c + y, "pris": false})
	for a in [-0.60, -0.30, 0.0, 0.30, 0.60]: _tabouret(c + Vector3(sin(a) * 1.75, 0, -0.52 + cos(a) * 1.75), 0.48)
	croupiers[n] = _personne("Business_Male_01" if c.x < 10 else "Business_Female_01", c + Vector3(0, 0, -0.86), 0.0, "table", "croupier"); _client_en(c + Vector3(sin(-0.6) * 1.75, 0, -0.52 + cos(0.6) * 1.75), PI - 0.6); if c.x > 10: _client_en(c + Vector3(sin(0.6) * 1.75, 0, -0.52 + cos(0.6) * 1.75), PI + 0.6)
func _roulette(c: Vector3) -> void:
	var P := PackedVector2Array(); for i in 24: var a := i * TAU / 24 + PI / 24; var v := Vector2(cos(a), sin(a)); P.append(Vector2(signf(v.x) * pow(absf(v.x), 0.45) * 1.55, signf(v.y) * pow(absf(v.y), 0.45) * 0.72))
	_contour(P, c, "tapis_roulette", Rect2(-0.52, -0.355, 1.96, 0.728)); _pied(c, Vector2(2.0, 0.7)); var w := c + Vector3(-1.02, Y, 0)
	# la cuvette : du bois verni tourné, le cylindre au milieu (Tapis le fait tourner)
	for q in [[0.47, 0.44, 0.02, bois_m], [0.45, 0.45, 0.10, or_m]]: cyl(w + Vector3(0, q[2] / 2, 0), q[0], q[2], q[3], Basis.IDENTITY, q[1])
	for i in 36: var a := i * TAU / 36; b(w + Vector3(cos(a) * 0.435, 0.085, sin(a) * 0.435), Vector3(0.035, 0.07, 0.082), bois_m, false, -a); b(w + Vector3(cos(a) * 0.435, 0.122, sin(a) * 0.435), Vector3(0.045, 0.012, 0.082), or_m, false, -a)
	var cy := Node3D.new(); cy.position = w + Vector3(0, 0.106, 0); add_child(cy); var d := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(0.82, 0.82); d.mesh = qm; d.rotation.x = -PI / 2; var a := StandardMaterial3D.new(); a.albedo_texture = image("cylindre"); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.roughness = 0.18; a.metallic = 0.1; d.material_override = a; cy.add_child(d)
	for q in [[0.07, 0.03, 0.05], [0.028, 0.02, 0.13], [0.04, 0.0, 0.17]]: var m := MeshInstance3D.new(); var x := CylinderMesh.new(); x.bottom_radius = q[0]; x.top_radius = q[1]; x.height = 0.06; m.mesh = x; m.position.y = q[2] - 0.02; m.material_override = or_m; cy.add_child(m)
	for i in 4: var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(0.10, 0.012, 0.012); m.mesh = x; m.rotation.y = i * PI / 2; m.position = Vector3(cos(i * PI / 2) * 0.05, 0.09, -sin(i * PI / 2) * 0.05); m.material_override = or_m; cy.add_child(m)
	tourne.append(cy); for i in 6: _pile(c + Vector3(-0.42 + (i % 3) * 0.06, Y, -0.58 + (i / 3) * 0.06), 10 + i * 2 % 7, i)
	var n := jeux.size(); jeux.append({"t": "rou", "k": "", "p": c + Vector3(0.45, 0, 1.20), "r": PI, "c": c + Vector3(0, Y, 0), "cyl": cy, "pris": false})
	croupiers[n] = _personne("Business_Female_01" if c.x < 10 else "Business_Male_01", c + Vector3(0.1, 0, -1.10), 0.0, "table", "croupier"); _personne(_client(), c + Vector3(1.32, 0, 1.02), PI + 0.5, "ecoute"); _personne(_client(), c + Vector3(-0.62, 0, 1.14), PI - 0.2, "")
	if c.x > 10: _personne(_client(), c + Vector3(1.95, 0, -0.1), -PI / 2, "ecoute")
func _salon(c: Vector3) -> void:   # le poker : une estrade, une balustrade, un tapis à part
	b(c + Vector3(0, 0.012, 0), Vector3(8.4, 0.02, 7.0), mat("moquette", Color(0.30, 0.42, 0.86), 0.9))
	for s in [-1.0, 1.0]: _balustre(c + Vector3(s * 4.2, 0, -3.5), c + Vector3(s * 4.2, 0, 3.5))
	_balustre(c + Vector3(-4.2, 0, 3.5), c + Vector3(-1.3, 0, 3.5)); _balustre(c + Vector3(1.3, 0, 3.5), c + Vector3(4.2, 0, 3.5)); _balustre(c + Vector3(-4.2, 0, -3.5), c + Vector3(4.2, 0, -3.5))
	var P := PackedVector2Array(); for i in 32: var a := i * TAU / 32; var v := Vector2(cos(a), sin(a)); P.append(Vector2(signf(v.x) * pow(absf(v.x), 0.72) * 1.30, signf(v.y) * pow(absf(v.y), 0.72) * 0.72))
	_contour(P, c, "tapis_poker", Rect2(-1.30, -0.70, 2.6, 1.4)); _pied(c, Vector2(1.3, 0.5)); var n := jeux.size(); jeux.append({"t": "pok", "k": "", "p": c + Vector3(0, 0, 1.22), "r": PI, "c": c + Vector3(0, Y, 0), "pris": false})
	croupiers[n] = _personne("Business_Male_01", c + Vector3(0, 0, -1.0), 0.0, "table", "croupier"); _chaise(c + Vector3(0, 0, 1.20), PI)
	for i in 4: var q: Array = PLACES[i]; var p := c + Vector3(q[0], 0, q[1]); _chaise(p, q[2]); habitues.append(_personne(Cartes.HABITUES[i][1], p, q[2], "assis", "habitue"))
	for x in [-3.6, 3.6]: _plante(c + Vector3(x, 0, -3.1)); 
	texte(Vector3(W / 2 - 0.12, 3.9, c.z), -PI / 2, "LE SALON DE POKER", 0.42, Color(1.0, 0.80, 0.42))
const PLACES := [[-1.62, 0.42, PI / 2 + 0.25], [-1.28, -0.92, 0.75], [1.28, -0.92, -0.75], [1.62, 0.42, -PI / 2 - 0.25]]
func _balustre(a: Vector3, z: Vector3) -> void:
	var d := z - a; var l := d.length(); var r := atan2(d.x, d.z); for i in int(l / 0.24) + 1: cyl(a + d / l * minf(l, i * 0.24) + Vector3(0, 0.45, 0), 0.016, 0.86, or_m)
	b((a + z) / 2 + Vector3(0, 0.90, 0), Vector3(0.09, 0.06, l + 0.08), bois_m, false, r); b((a + z) / 2 + Vector3(0, 0.04, 0), Vector3(0.10, 0.08, l + 0.08), or_m, false, r); mur((a + z) / 2 + Vector3(0, 0.5, 0), Vector3(0.10, 1.0, l), r)
func _client_en(p: Vector3, r: float) -> void: _personne(_client(), p, r, "assis")

# ───── le bar
func _bar() -> void:
	var z := -L / 2; var x0 := -9.5; var l := 12.0; var mn := mat("marbre_noir", Color(0.9, 0.86, 0.86), 0.4, 0.14)
	b(Vector3(x0, 0.54, z + 2.6), Vector3(l, 1.08, 0.60), bois_m, true); b(Vector3(x0, 1.11, z + 2.62), Vector3(l + 0.2, 0.06, 0.84), mn); b(Vector3(x0, 1.05, z + 3.0), Vector3(l, 0.03, 0.02), lum(Color(1.0, 0.62, 0.28), 2.6)); cyl(Vector3(x0, 0.20, z + 3.12), 0.025, l, or_m, Basis(Vector3.FORWARD, PI / 2))
	for i in 13: b(Vector3(x0 - l / 2 + i * l / 12, 0.54, z + 2.92), Vector3(0.08, 1.0, 0.04), or_m)
	b(Vector3(x0, 1.9, z + 0.06), Vector3(l, 3.0, 0.04), mat("", Color(0.10, 0.05, 0.04), 1, 0.12, 0.5)); b(Vector3(x0, 0.5, z + 0.35), Vector3(l, 1.0, 0.5), bois_m); b(Vector3(x0, 1.02, z + 0.35), Vector3(l, 0.05, 0.56), mn)
	var R := [] 
	for y in 4:
		b(Vector3(x0, 1.42 + y * 0.52, z + 0.24), Vector3(l - 0.3, 0.03, 0.32), or_m); b(Vector3(x0, 1.40 + y * 0.52, z + 0.10), Vector3(l - 0.3, 0.02, 0.03), lum(Color(1.0, 0.70, 0.36), 3.2))
		for i in int((l - 0.6) / 0.115):
			if (i * 7 + y * 5) % 17 == 0: continue
			var co: Color = [Color(0.36, 0.16, 0.04), Color(0.05, 0.16, 0.07), Color(0.66, 0.68, 0.64), Color(0.45, 0.05, 0.05), Color(0.08, 0.12, 0.30), Color(0.55, 0.33, 0.06)][(i * 3 / 4 + y * 2) % 6]; var h := 0.28 + 0.05 * float((i / 3 + y) % 3) / 2; R.append([Transform3D(Basis.from_scale(Vector3(h, h, h)), Vector3(x0 - l / 2 + 0.35 + i * 0.115, 1.435 + y * 0.52, z + 0.24)), g.randi() % 64, co])
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_custom_data = true; u.use_colors = true; u.mesh = Magasin._bouteille(); u.instance_count = R.size()
	for i in R.size(): u.set_instance_transform(i, R[i][0]); u.set_instance_custom_data(i, Color(R[i][1] % 8, R[i][1] / 8, 0, 0)); u.set_instance_color(i, R[i][2])
	var n := MultiMeshInstance3D.new(); n.multimesh = u; n.material_override = Magasin._sh(Magasin.FIOLE, "produits"); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	for i in 8: _tabouret(Vector3(x0 - 4.9 + i * 1.4, 0, z + 3.7), 0.78)
	for i in 4: var x := x0 - 4.5 + i * 3.0; cyl(Vector3(x, 3.6, z + 2.7), 0.010, H - 3.2, or_m); cyl(Vector3(x, 2.62, z + 2.7), 0.16, 0.24, or_m, Basis.IDENTITY, 0.05); cyl(Vector3(x, 2.50, z + 2.7), 0.10, 0.04, lum(Color(1.0, 0.80, 0.50), 4.0)); lampe(Vector3(x, 2.2, z + 2.9), Color(1.0, 0.76, 0.48), 1.7, 4.0)
	texte(Vector3(x0, 4.35, z + 0.10), 0, "LE BAR DU LAC", 0.62, Color(1.0, 0.80, 0.42))
	for i in 3:   # des fauteuils autour de tables basses
		var c := Vector3(-15.0 + i * 5.2, 0, -12.2); for s in [-1.0, 1.0]: pose("ArmChair_01", c + Vector3(s * 1.05, 0, 0), -s * PI / 2, 1.0)
		cyl(c + Vector3(0, 0.46, 0), 0.42, 0.04, mn); cyl(c + Vector3(0, 0.23, 0), 0.03, 0.46, or_m); cyl(c + Vector3(0, 0.02, 0), 0.26, 0.04, or_m); cyl(c + Vector3(0, 0.53, 0), 0.05, 0.10, lum(Color(1.0, 0.62, 0.30), 3.0)); mur(c + Vector3(0, 0.3, 0), Vector3(0.7, 0.6, 0.7))
		if i != 1: _personne(_client(), c + Vector3(-1.0, -0.02, 0), PI / 2, "assis_bas"); _personne(_client(), c + Vector3(1.0, -0.02, 0), -PI / 2, "assis_bas")
	for q in [Vector3(-2.6, 0, z + 0.7), Vector3(3.6, 0, z + 0.7), Vector3(W / 2 - 1.0, 0, z + 0.8)]: _plante(q)

# ───── les gens
var marche: Array = []         # ceux qui se promènent : {q, a, t}
const TOURS := [Vector3(0.6, 0, 9.0), Vector3(-9.4, 0, 9.4), Vector3(-9.4, 0, -6.6), Vector3(-0.8, 0, -8.0), Vector3(3.9, 0, 3.8), Vector3(16.6, 0, 3.8), Vector3(-9.4, 0, 1.0), Vector3(0.9, 0, 0.6), Vector3(-1.0, 0, -13.2), Vector3(-15.2, 0, 9.4), Vector3(-15.0, 0, 0.0), Vector3(3.9, 0, -4.0)]
const VOISINS := [[0, 1, 2 + 2, 7], [0, 6, 9], [6, 3], [2, 8, 7, 11], [0, 5, 7, 11], [4], [1, 2], [0, 3, 4], [3], [1, 10], [9], [3, 4]]
func _gens() -> void:
	for q in [Vector3(1.9, 0, L / 2 - 1.2), Vector3(-1.9, 0, L / 2 - 1.2)]: _personne("Security_Male_01", q, PI, "", "vigile")
	_personne("Business_Female_01", Vector3(-14.5, 0, 14.9), PI / 2, "", "caissier"); _personne("Business_Male_03", Vector3(-14.5, 0, 17.2), PI / 2, "table", "caissier2")
	_personne("Business_Male_01", Vector3(-10.4, 0, -L / 2 + 1.55), 0.0, "table", "barman"); _personne("Female_Adult_05", Vector3(-6.4, 0, -L / 2 + 1.55), 0.0, "", "barmaid")
	for i in [2, 5]: _personne(_client(), Vector3(-9.5 - 4.9 + i * 1.4 + 0.7, 0, -L / 2 + 3.6), PI, "ecoute")
	var J := range(jeux.size()).filter(func(i): return jeux[i].t == "sous"); var n := 0
	for i in J: if (i * 7) % 30 in [1, 6, 10, 17, 21, 25, 28]: jeux[i].pris = true; _personne(_client(), jeux[i].p, jeux[i].r, "assis"); n += 1
	for i in (6 if Reglages.v.q > 0 else 3): var d := i * 2 % TOURS.size(); var q := _personne(_client() if i else "Business_Male_06", TOURS[d], 0.0, "", "va"); marche.append({"q": q, "i": d, "a": d, "t": g.randf() * 5.0})
func _ready() -> void:
	var M := Auto.new(VOITURE, Color("d8a93a")); plateau.add_child(M); M.position = Vector3.ZERO; M.set_process(false); M.set_physics_process(false)
var _lance := 0.0              # vitesse de la roue du jour
func _process(dt: float) -> void:
	super._process(dt); plateau.rotation.y += dt * 0.25
	for m in marche:
		var q: Dictionary = m.q; m.t -= dt; if peur or m.t > 0: q.mv = 0.0; continue
		var v: Vector3 = TOURS[m.a] - q.p; v.y = 0
		if v.length() < 0.3:
			m.i = m.a; m.a = VOISINS[m.i][g.randi() % VOISINS[m.i].size()]; if g.randf() < 0.45: m.t = g.randf_range(2.0, 9.0)
		else: v = v.normalized(); q.p += v * 1.15 * dt; q.r = lerp_angle(q.r, atan2(v.x, v.z), 1 - exp(-dt * 6)); q.mv = 1.15; q.n.position = q.p; q.n.rotation.y = q.r
