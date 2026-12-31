class_name Plateau extends Node3D
## Ce qui traîne chez nous, à consommer sur place : le miroir et ses traces, le cendrier et ses joints, la coupelle de cachets.
## Posé par Plateau.servir (n'importe quelle pièce, le QG aussi) ; le geste et les effets sont dans conso.gd. Chaque prise enlève un objet ; tout est regarni quand on revient.
const MOTS := {"cocaine": "Consommer : une trace de cocaïne", "herbe": "Consommer : un joint", "ecstasy": "Consommer : un cachet d’ecstasy", "champi": "Consommer : des champignons"}
const AU_QG := [["cocaine", Vector3(-1.04, 0.88, -2.28), 0.0], ["herbe", Vector3(-6.15, 0.42, 8.78), 0.6], ["ecstasy", Vector3(-5.80, 0.42, 9.75), 0.0], ["champi", Vector3(-6.32, 0.42, 9.62), 0.3], ["cocaine", Vector3(-15.55, 0.91, -3.0), 0.0], ["ecstasy", Vector3(-10.9, 0.91, -3.05), 0.8]]
var k := ""
var objets: Array = []        # ce qui disparaît, un par un
var _c := 2
static var _pil: Mesh
static func servir(ou: Node, k0: String, p: Vector3, r := 0.0, couche := 1) -> Plateau:
	var n := Plateau.new(); n.k = k0; n._c = couche; n.position = p; n.rotation.y = r; n.scale = Vector3.ONE * 1.3; n.add_to_group("plateau"); ou.add_child(n); n._batir(); return n
func reste() -> int: return objets.filter(func(o): return o.visible).size()
func prendre() -> void:
	for i in range(objets.size() - 1, -1, -1): if objets[i].visible: objets[i].visible = false; return
func _i(m: Mesh, p: Vector3, a: Material = null, bas := Basis.IDENTITY) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = m; i.transform = Transform3D(bas, p); i.layers = _c; if a: i.material_override = a
	add_child(i); return i
func _r(r0: float, r1: float, h: float) -> CylinderMesh: var c := CylinderMesh.new(); c.bottom_radius = r0; c.top_radius = r1; c.height = h; c.radial_segments = 20; c.rings = 1; return c
func _t(a: float, b: float) -> TorusMesh: var t := TorusMesh.new(); t.inner_radius = a; t.outer_radius = b; t.rings = 32; t.ring_segments = 8; return t
static func _m(c: Color, r := 0.6, m := 0.0, a := 1.0) -> StandardMaterial3D:
	var x := StandardMaterial3D.new(); x.albedo_color = Color(c, a); x.roughness = r; x.metallic = m; if a < 1.0: x.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return x
## une trace : une petite crête de poudre, irrégulière
static func _trace(l: float, g: int) -> ArrayMesh:
	var a := RandomNumberGenerator.new(); a.seed = g; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := []; var n := 26
	for i in n + 1:
		var u := i / float(n); var e := sqrt(maxf(0.0, 1.0 - pow(absf(2.0 * u - 1.0), 5.0))); var w := 0.0042 * e * a.randf_range(0.75, 1.2); var h := 0.0030 * e * a.randf_range(0.7, 1.2); var d := a.randf_range(-0.0007, 0.0007); P.append([Vector3((u - 0.5) * l, 0, d - w), Vector3((u - 0.5) * l, h, d), Vector3((u - 0.5) * l, 0, d + w)])
	for i in n: for s in 2: for v in [P[i][s], P[i + 1][s], P[i + 1][s + 1], P[i][s], P[i + 1][s + 1], P[i][s + 1]]: st.add_vertex(v)
	st.generate_normals(); return st.commit()
## un tas de poudre de rayon 1 et de hauteur 1 : pentes éboulées, grumeaux, bord irrégulier
static var _ta: Mesh
static func tas() -> Mesh:
	if _ta: return _ta
	var b := FastNoiseLite.new(); b.seed = 12; b.frequency = 1.3; b.fractal_octaves = 4; var U := 40; var W := 18; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in U: for j in W: for q in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]:
		var t: float = ((i + q[0]) % U) * TAU / U; var u: float = (j + q[1]) / float(W); var r := u * (1.0 + 0.22 * b.get_noise_2d(cos(t) * 1.4, sin(t) * 1.4)); var x := cos(t) * r; var z := sin(t) * r; var h := pow(1.0 - u, 1.15) * (1.0 - 0.25 * (1.0 - u)) / 0.75
		st.set_smooth_group(0); st.add_vertex(Vector3(x, maxf(0.0, h + 0.20 * b.get_noise_2d(x * 2.4 + 5.0, z * 2.4) * minf(1.0, (1.0 - u) * 4.0)), z))
	st.generate_normals(); _ta = st.commit(); return _ta
static func cachet() -> Mesh:   # un comprimé bombé, avec sa barre
	if _pil: return _pil
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := [[0.0, 0.0], [0.0034, 0.0], [0.0042, 0.0009], [0.0042, 0.0028], [0.0034, 0.0037], [0.0, 0.0040]]; var n := 14
	for i in n: for j in P.size() - 1:
		var q := func(a: int, b: int) -> Vector3: var t := a * TAU / n; return Vector3(cos(t) * P[b][0], P[b][1], sin(t) * P[b][0])
		for v in [q.call(i, j), q.call(i, j + 1), q.call(i + 1, j + 1), q.call(i, j), q.call(i + 1, j + 1), q.call(i + 1, j)]: st.add_vertex(v)
	st.generate_normals(); _pil = st.commit(); return _pil
## une tête d'herbe séchée : une boule toute en bosses, verte, avec des filaments orangés
static var _tt := {}
static func _tete(s: int) -> Mesh:
	if _tt.has(s): return _tt[s]
	var b := FastNoiseLite.new(); b.seed = s + 3; b.frequency = 0.9; var f := FastNoiseLite.new(); f.seed = s + 9; f.frequency = 2.6; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var U := 22; var W := 14
	for i in U: for j in W: for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
		var t: float = (i + q[0]) % U * TAU / U; var u: float = (j + q[1]) * PI / W; var d := Vector3(cos(t) * sin(u), cos(u), sin(t) * sin(u)); var n := b.get_noise_3dv(d * 2.2); var m := f.get_noise_3dv(d * 3.0); var c := Color(0.20, 0.30, 0.09).lerp(Color(0.46, 0.55, 0.24), clampf(0.5 + n + m * 0.8, 0, 1))
		if m > 0.30: c = Color(0.62, 0.34, 0.12)
		st.set_color(c.srgb_to_linear()); st.add_vertex(Vector3(d.x * 0.85, d.y * 1.15, d.z * 0.85) * 0.0135 * (1.0 + 0.55 * n + 0.38 * m))
	st.generate_normals(); _tt[s] = st.commit(); return _tt[s]
static func _herbe() -> StandardMaterial3D: var m := _m(Color.WHITE, 0.95); m.vertex_color_use_as_albedo = true; return m
## des champignons, d'un seul bloc : pied clair, chapeau brun et bombé
static var _ch: Mesh
static func champignon() -> Mesh:   # un mètre de haut, à réduire
	if _ch: return _ch
	var P := [[0.0, 0.10, 0], [0.12, 0.085, 0], [0.50, 0.060, 0], [0.70, 0.055, 0], [0.70, 0.10, 1], [0.665, 0.26, 1], [0.70, 0.30, 2], [0.80, 0.255, 2], [0.91, 0.155, 2], [0.975, 0.06, 2], [1.0, 0.0, 2]]; var C := [Color(0.88, 0.83, 0.70), Color(0.34, 0.25, 0.20), Color(0.60, 0.36, 0.18)]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 12
	for i in P.size() - 1: for k in n:
		var q := func(a: int, b: int) -> void: var t := a * TAU / n; st.set_color((C[P[b][2]] as Color).lightened(0.18 if P[b][0] > 0.9 else 0.0).srgb_to_linear()); st.add_vertex(Vector3(cos(t) * P[b][1], P[b][0], sin(t) * P[b][1]))
		for v in [[k, i], [k + 1, i + 1], [k, i + 1], [k, i], [k + 1, i], [k + 1, i + 1]]: q.call(v[0], v[1])
	st.generate_normals(); _ch = st.commit(); return _ch
static func pot(n: Node3D, p: Vector3) -> void:
	for q in [[0.20, 0.25, 0.30, 0.15, Color(0.09, 0.09, 0.10)], [0.235, 0.235, 0.02, 0.295, Color(0.13, 0.085, 0.055)]]: var c := CylinderMesh.new(); c.bottom_radius = q[0]; c.top_radius = q[1]; c.height = q[2]; c.radial_segments = 20; var i := MeshInstance3D.new(); i.mesh = c; i.position = p + Vector3(0, q[3], 0); i.material_override = _m(q[4], 0.9); n.add_child(i)
## une grappe qui sort de terre ; t : de 0 (à peine visible) à 1 (mûre)
static func grappe(n: Node3D, p: Vector3, t: float, graine: int, ray: float, couche := 1) -> void:
	var g := RandomNumberGenerator.new(); g.seed = graine + 77; var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.mesh = champignon(); M.instance_count = 11
	for i in 11: var a := i * 2.4; var d := ray * sqrt(i / 11.0); var e := g.randf_range(0.10, 0.19) * lerpf(0.18, 1.0, t); M.set_instance_transform(i, Transform3D(Basis(Vector3(cos(a), 0, sin(a)).cross(Vector3.UP).normalized() if i else Vector3.RIGHT, -0.22 * d / ray) * Basis(Vector3.UP, a) * Basis.from_scale(Vector3(e, e, e)), p + Vector3(cos(a) * d, -0.004, sin(a) * d)))
	var q := MultiMeshInstance3D.new(); q.multimesh = M; q.layers = couche; var m := _m(Color.WHITE, 0.62); m.vertex_color_use_as_albedo = true; q.material_override = m; n.add_child(q)
func _batir() -> void:
	var g := RandomNumberGenerator.new(); g.seed = hash([k, snappedf(position.x, 0.1), snappedf(position.z, 0.1)]); var poudre := _m(Color(0.95, 0.95, 0.93), 0.95); var acier := _m(Color(0.78, 0.79, 0.80), 0.22, 0.95)
	match k:
		"cocaine":   # un miroir cerclé, un petit tas, quatre traces, une carte, un billet roulé, un pochon
			var mi := BoxMesh.new(); mi.size = Vector3(0.36, 0.008, 0.26); _i(mi, Vector3(0, 0.006, 0), _m(Color(0.60, 0.63, 0.66), 0.04, 1.0)); var ca := BoxMesh.new(); ca.size = Vector3(0.376, 0.008, 0.276); _i(ca, Vector3(0, 0.004, 0), _m(Color(0.05, 0.05, 0.055), 0.35))
			_i(tas(), Vector3(-0.09, 0.0095, -0.045), poudre, Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(0.062, 0.030, 0.055)))
			for i in 4: objets.append(_i(_trace(0.075, g.randi()), Vector3(0.075, 0.010, -0.055 + i * 0.026), poudre, Basis(Vector3.UP, g.randf_range(-0.10, 0.10))))
			var cb := BoxMesh.new(); cb.size = Vector3(0.0856, 0.0009, 0.054); _i(cb, Vector3(-0.09, 0.0112, 0.075), _m([Color(0.06, 0.07, 0.09), Color(0.70, 0.55, 0.20), Color(0.10, 0.22, 0.48)][g.randi() % 3], 0.3), Basis(Vector3.UP, 0.35)); var pu := BoxMesh.new(); pu.size = Vector3(0.011, 0.0011, 0.009); _i(pu, Vector3(-0.115, 0.0114, 0.083), _m(Color(0.85, 0.70, 0.35), 0.3, 0.9), Basis(Vector3.UP, 0.35))
			var ro := Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, PI / 2); _i(_r(0.0042, 0.0042, 0.078), Vector3(0.075, 0.0142, 0.082), _m(Color(0.62, 0.68, 0.55), 0.9), ro); _i(_r(0.0030, 0.0030, 0.0785), Vector3(0.075, 0.0142, 0.082), _m(Color(0.10, 0.11, 0.09), 1.0), ro)
			_i(Materiel.mesh("coke_coupe"), Vector3(-0.255, 0.0, 0.0), null, Basis(Vector3.UP, 0.06).scaled(Vector3.ONE * 0.36))
		"herbe":   # un cendrier de verre, des joints roulés, un moulin, la réserve
			var ve := _m(Color(0.72, 0.80, 0.82), 0.05, 0.0, 0.38); ve.metallic_specular = 0.9; _i(_r(0.066, 0.070, 0.010), Vector3(0, 0.005, 0), ve); _i(_t(0.052, 0.074), Vector3(0, 0.020, 0), ve, Basis.from_scale(Vector3(1, 1.6, 1))); _i(_r(0.045, 0.030, 0.006), Vector3(0, 0.012, 0), _m(Color(0.30, 0.29, 0.28), 1.0))
			var pa := _m(Color(0.90, 0.87, 0.79), 0.95); var fi := _m(Color(0.74, 0.62, 0.42), 0.95)
			for i in 5:
				var n := Node3D.new(); add_child(n); n.position = Vector3(0.145 + 0.006 * (i % 2), 0.0055, -0.050 + i * 0.023); n.rotation = Vector3(0, g.randf_range(-0.14, 0.14), PI / 2)
				if i == 4: n.position = Vector3(0.040, 0.036, 0.012); n.rotation = Vector3(0, 0.3, PI / 2 + 0.22)
				for q in [[_r(0.0034, 0.0050, 0.074), 0.0, pa], [_r(0.0050, 0.0008, 0.010), 0.042, pa], [_r(0.0034, 0.0034, 0.020), -0.0375, fi]]: var c := MeshInstance3D.new(); c.mesh = q[0]; c.position.y = q[1]; c.material_override = q[2]; c.layers = _c; n.add_child(c)
				objets.append(n)
			for y in [[0.026, 0.020, 0.010], [0.027, 0.004, 0.022], [0.026, 0.014, 0.031]]: _i(_r(y[0], y[0], y[1]), Vector3(-0.115, y[2], 0.055), acier)
			var co := BoxMesh.new(); co.size = Vector3(0.15, 0.006, 0.11); _i(co, Vector3(-0.13, 0.003, -0.065), _m(Color(0.30, 0.20, 0.12), 0.7), Basis(Vector3.UP, 0.25))
			for i in 9: var a := i * 2.4; var d := 0.012 * sqrt(i); _i(_tete(i % 3), Vector3(-0.13 + cos(a) * d, 0.013 + (0.012 if i < 3 else 0.0), -0.065 + sin(a) * d), _herbe(), Basis.from_euler(Vector3(g.randf() * 0.8, g.randf() * TAU, g.randf() * 0.8)).scaled(Vector3.ONE * g.randf_range(0.8, 1.15)))
		"ecstasy":   # une coupelle de porcelaine pleine de cachets, quelques-uns à côté
			var po := _m(Color(0.90, 0.90, 0.88), 0.18); _i(_r(0.030, 0.034, 0.008), Vector3(0, 0.004, 0), po); _i(_r(0.038, 0.076, 0.020), Vector3(0, 0.017, 0), po); _i(_t(0.072, 0.080), Vector3(0, 0.027, 0), po); _i(_r(0.071, 0.071, 0.002), Vector3(0, 0.0268, 0), po)
			var C := [Color(0.90, 0.36, 0.58), Color(0.36, 0.66, 0.90), Color(0.94, 0.76, 0.26), Color(0.52, 0.80, 0.46), Color(0.95, 0.55, 0.30)]
			for s in 5:   # cinq poignées, une par prise
				var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.use_colors = true; M.mesh = cachet(); M.instance_count = 26
				for i in 26: var a := g.randf() * TAU; var d := sqrt(g.randf()) * 0.060 * (1.0 - 0.13 * s); var h := 0.0275 + 0.0040 * s; var b := Basis(Vector3(cos(a), 0, sin(a)), g.randf_range(-0.6, 0.6)); M.set_instance_transform(i, Transform3D(b, Vector3(cos(a) * d, h + g.randf_range(0, 0.003), sin(a) * d))); M.set_instance_color(i, C[g.randi() % 5].srgb_to_linear())
				var q := MultiMeshInstance3D.new(); q.multimesh = M; q.layers = _c; var am := _m(Color.WHITE, 0.55); am.vertex_color_use_as_albedo = true; q.material_override = am; add_child(q); objets.append(q)
			for i in 6: _i(cachet(), Vector3(0.10 + g.randf_range(-0.02, 0.05), 0.0002, g.randf_range(-0.05, 0.05)), _m(C[i % 5], 0.55), Basis(Vector3.UP, i))
		"champi":   # une petite planche, des champignons couchés dessus
			var pl := BoxMesh.new(); pl.size = Vector3(0.20, 0.010, 0.14); _i(pl, Vector3(0, 0.005, 0), _m(Color(0.42, 0.28, 0.16), 0.7)); var mc := _m(Color.WHITE, 0.62); mc.vertex_color_use_as_albedo = true
			for s in 4:
				var n := Node3D.new(); add_child(n); objets.append(n)
				for h in 2: var c := MeshInstance3D.new(); c.mesh = champignon(); c.material_override = mc; c.layers = _c; var e := g.randf_range(0.055, 0.075); c.transform = Transform3D(Basis(Vector3.UP, g.randf_range(-0.5, 0.5) + h * 0.5) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * e), Vector3(-0.07 + s * 0.045, 0.010 + e * 0.27, -0.045 + h * 0.03)); n.add_child(c)
