class_name Bords extends Node3D
## Le bord des routes de campagne (buissons, pierres, balises, ligne électrique : data/campagne_bords.bin, tools/art/bords.py) et ce qui habille les cours : casse, port, station.
var d: Dehors
var v: Ville
func _init(x: Dehors) -> void: d = x; v = x.v; name = "Bords"
func _ready() -> void: _semis(); _lisiere(); _ligne(); _casse(Dehors.D.sites.casse); _port(Dehors.D.sites.port); _station(Dehors.D.sites.station)
static func _uni(c: Color, r := 0.8, m := 0.0) -> StandardMaterial3D: var x := StandardMaterial3D.new(); x.albedo_color = c; x.roughness = r; x.metallic = m; return x
var L := PackedFloat32Array()
func _semis() -> void:
	L = FileAccess.get_file_as_bytes("res://data/campagne_bords.bin").to_float32_array(); var C := {}; var M: Dictionary = {}
	for n in ["roc0", "roc2"]: M[n] = null
	var s: Node3D = load("res://assets/ville/montagne.glb").instantiate()
	for n: MeshInstance3D in s.find_children("roc*", "MeshInstance3D", true, false): M[str(n.name)] = n.mesh
	s.free(); var roc := StandardMaterial3D.new(); roc.albedo_texture = load("res://assets/ville/tex/roc0.webp"); roc.normal_enabled = true; roc.normal_texture = load("res://assets/ville/tex/roc0_n.webp"); roc.roughness = 0.95; roc.metallic_specular = 0.2
	for i in range(0, L.size(), 6):
		var g := int(L[i + 4]); if g > 3 or Dehors._sur_route(L[i], L[i + 2]): continue
		var p := Vector3(L[i], L[i + 1], L[i + 2]); var e := L[i + 3]; var B := Basis(Vector3.UP, L[i + 5]); var k := Vector3i(int(floor(p.x / 180.0)), int(floor(p.z / 180.0)), 0 if g < 2 else g)
		if not C.has(k): C[k] = []
		if g < 2:      # un buisson : deux ou trois boules de feuilles serrées, jamais une seule bien ronde
			for q in 2 + g: var a := L[i + 5] + q * 2.3; var z := e * (1.0 - q * 0.22); C[k].append(Transform3D((B * Basis(Vector3.UP, q * 1.7)).scaled(Vector3(z * 1.25, z * (0.95 if g == 0 else 1.2), z * 1.25)), p + Vector3(cos(a) * e * 0.55 * minf(q, 1), z * 0.42 - 0.1, sin(a) * e * 0.55 * minf(q, 1))))
			if e > 0.95: _tronc(p, 0.30 * e)
		elif g == 2: C[k].append(Transform3D(B.scaled(Vector3(e, e * 0.8, e * 0.8)), p + Vector3(0, e * 0.02, 0)))
		else: C[k].append(Transform3D(B, p))
	var ba := _balise()
	for k in C:
		var n: MultiMeshInstance3D = _serie(Ville.RUE.buisson if k.z == 0 else M["roc0"] if k.z == 2 else ba, C[k], roc if k.z == 2 else null); n.visibility_range_end = [240.0, 0.0, 170.0, 260.0][k.z]
		if k.z != 0 or Reglages.v.q < 1: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _tronc(p: Vector3, r: float) -> void:
	var t := Vector2i(int(floor(p.x / 12.0)), int(floor(p.z / 12.0)))
	if not Dehors.troncs.has(t): Dehors.troncs[t] = []
	Dehors.troncs[t].append(Vector3(p.x, p.z, r))
func _serie(m: Mesh, A: Array, mat: Material = null) -> MultiMeshInstance3D:
	var o: Vector3 = A[0].origin; var x := MultiMesh.new(); x.transform_format = MultiMesh.TRANSFORM_3D; x.mesh = m; x.instance_count = A.size()
	for i in A.size(): x.set_instance_transform(i, Transform3D(A[i].basis, A[i].origin - o))
	var n := MultiMeshInstance3D.new(); n.multimesh = x; n.position = o; n.material_override = mat; add_child(n); return n
## des boîtes de couleur réunies en une seule forme : [centre, taille, couleur]
static func _formes(A: Array, r := 0.6) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in A:
		for f in 6:
			var n := Vector3.ZERO; n[f / 2] = 1.0 if f % 2 == 0 else -1.0; var a := Vector3.ZERO; a[(f / 2 + 1) % 3] = 1.0; var b := n.cross(a)
			for w in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]: s.set_color(q[2]); s.set_normal(n); s.add_vertex(q[0] + (n + a * w[0] + b * w[1]) * q[1] / 2.0)
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = r; s.set_material(m); return s.commit()
static func _balise() -> ArrayMesh:      # la balise blanche du bord des routes, sa bande noire et son œil rouge
	return _formes([[Vector3(0, 0.45, 0), Vector3(0.11, 1.0, 0.09), Color(0.88, 0.88, 0.85)], [Vector3(0, 0.80, 0), Vector3(0.114, 0.18, 0.094), Color(0.07, 0.07, 0.07)], [Vector3(0, 0.80, -0.05), Vector3(0.05, 0.11, 0.01), Color(0.75, 0.10, 0.06)], [Vector3(0, 0.80, 0.05), Vector3(0.05, 0.11, 0.01), Color(0.85, 0.85, 0.80)]])
# ───── la ligne électrique : poteaux de bois, traverses, trois fils qui pendent
func _ligne() -> void:
	var bo := Color(0.30, 0.24, 0.18); var A := [[Vector3(0, 3.6, 0), Vector3(0.22, 8.6, 0.22), bo], [Vector3(0, 7.35, 0), Vector3(2.2, 0.13, 0.13), bo.darkened(0.15)]]
	for x in [-0.95, 0.0, 0.95]: A.append([Vector3(x, 7.55 + (0.42 if x == 0.0 else 0.0), 0), Vector3(0.09, 0.26, 0.09), Color(0.45, 0.52, 0.50)])
	var m := _formes(A, 0.9); var C := {}; var W := {}; var av := []
	for i in range(0, L.size(), 6):
		if L[i + 4] < 3.5: continue
		var p := Vector3(L[i], L[i + 1], L[i + 2]); var r := L[i + 5]; var k := Vector2i(int(floor(p.x / 300.0)), int(floor(p.z / 300.0)))
		if not C.has(k): C[k] = []; W[k] = []
		C[k].append(Transform3D(Basis(Vector3.UP, r), p)); _tronc(p, 0.16)
		if av and p.distance_to(av[0]) < 75.0: W[k].append([av[0], av[1], p, r])
		av = [p, r]
	var noir := _uni(Color(0.03, 0.03, 0.035), 0.7); noir.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in C:
		_serie(m, C[k]).visibility_range_end = 620.0; if W[k].is_empty(): continue
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var o: Vector3 = W[k][0][0]
		for w in W[k]:
			for x in [-0.95, 0.0, 0.95]:
				var h := 7.68 + (0.42 if x == 0.0 else 0.0); var a: Vector3 = w[0] + Basis(Vector3.UP, w[1]) * Vector3(x, h, 0); var b: Vector3 = w[2] + Basis(Vector3.UP, w[3]) * Vector3(x, h, 0); var pl := a
				for q in range(1, 9):
					var t := q / 8.0; var c := a.lerp(b, t) - Vector3(0, 4.0 * t * (1.0 - t) * a.distance_to(b) * 0.022, 0); var co := (c - pl).cross(Vector3.UP).normalized() * 0.014
					for z in [co, Vector3(0, 0.014, 0)]: for e in [pl - z, pl + z, c + z, pl - z, c + z, c - z]: s.set_normal(Vector3.UP); s.add_vertex(e - o)
					pl = c
		var n := MeshInstance3D.new(); n.mesh = s.commit(); n.material_override = noir; n.position = o; n.visibility_range_end = 260.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
# ───── la casse : des murs d'épaves empilées, des tas de pneus, la grue
func _epave(m: String, p: Vector3, r: float, c: Color, y: int) -> void:
	var i := MeshInstance3D.new(); i.mesh = Auto.modeles(m).caisse; var l := c.darkened(0.3).srgb_to_linear(); i.set_instance_shader_parameter("peinture", Vector4(l.r, l.g, l.b, 1.0)); i.set_instance_shader_parameter("sale", 1.0); i.position = p + Vector3(0, y * 1.2 - 0.2, 0); i.rotation = Vector3(0.05 * ((y + int(p.z)) % 3 - 1), r, 0.05 * (int(p.x + y) % 3 - 1)); i.visibility_range_end = 260.0; add_child(i)
func _casse(p: Array) -> void:
	var M := ["clio", "205", "golf", "logan", "twingo", "e46"]; var R := [Color(0.40, 0.17, 0.08), Color(0.24, 0.27, 0.30), Color(0.50, 0.46, 0.38), Color(0.14, 0.26, 0.36), Color(0.45, 0.42, 0.10)]; var n := 0
	for q in [[-38.0, -14.0, 7, PI / 2, 0.0, 3.0], [38.0, -16.0, 8, PI / 2, 0.0, 3.0], [-24.0, 12.0, 5, 0.0, 3.2, 0.0], [10.0, 14.0, 6, 0.0, 3.2, 0.0]]:      # rangées : début, combien, sens, pas
		for i in q[2]:
			var x: float = p[0] + q[0] + q[4] * i; var z: float = p[2] + q[1] + q[5] * i; if Dehors.sur(x, z, 3.0): continue
			var y := Dehors.terrain(x, z); var ha := 3 if (i * 7 + n) % 4 != 1 else 2
			for h in ha: _epave(M[(i * 5 + h + n) % 6], Vector3(x, y, z), q[3] + 0.09 * ((i * 3 + h) % 3 - 1) + (PI if h % 2 else 0.0), R[(i * 2 + h + n) % 5], h)
			v.mur(Vector3(x, y + ha * 0.65, z), Vector3(4.2, ha * 1.3, 2.4) if absf(q[3]) > 1.0 else Vector3(2.4, ha * 1.3, 4.2))
		n += 3
	for q in [[-14.0, 4.0], [-11.5, 5.2], [24.0, -4.0], [25.4, -6.0], [6.0, 6.0]]:      # piles de pneus
		for h in 4: var t := d.pose("old_tyre", p[0] + q[0], p[2] + q[1], h * 1.9, 1.0, false); t.transform = Piece.a_plat(Vector3(p[0] + q[0] + 0.05 * (h % 2), Dehors.terrain(p[0] + q[0], p[2] + q[1]), p[2] + q[1]), h, h * 1.9, 1.0); t.visibility_range_end = 160.0
		v.mur(Vector3(p[0] + q[0], p[1] + 0.5, p[2] + q[1]), Vector3(0.8, 1.2, 0.8))
	# la grue à grappin
	var ja := _uni(Color(0.62, 0.42, 0.06), 0.55, 0.2); var no := _uni(Color(0.06, 0.06, 0.065), 0.7, 0.3); var o := Vector3(p[0] + 28, Dehors.terrain(p[0] + 28, p[2] + 6), p[2] + 6)
	for s in [-1.1, 1.1]: v.boite(self, o + Vector3(s, 0.4, 0), Vector3(0.6, 0.8, 3.6), no)
	v.boite(self, o + Vector3(0, 1.0, 0), Vector3(1.4, 0.4, 1.4), no); v.boite(self, o + Vector3(0, 1.9, 0.5), Vector3(2.4, 1.4, 3.0), ja); v.boite(self, o + Vector3(-0.7, 2.5, -1.2), Vector3(1.0, 1.7, 1.2), ja); v.boite(self, o + Vector3(-0.7, 2.7, -1.2), Vector3(1.04, 1.0, 1.0), _uni(Color(0.05, 0.08, 0.09), 0.1)); v.mur(o + Vector3(0, 1.5, 0), Vector3(3, 3, 4))
	for q in [[Vector3(0.4, 2.2, -1.0), Vector3(0.4, 6.4, -4.2)], [Vector3(0.4, 6.4, -4.2), Vector3(0.4, 4.6, -8.2)]]: _bras(q[0] + o, q[1] + o, 0.38, ja)
	_bras(o + Vector3(0.4, 4.6, -8.2), o + Vector3(0.4, 3.4, -8.2), 0.16, no); for i in 5: var a := i * TAU / 5; _bras(o + Vector3(0.4, 3.4, -8.2), o + Vector3(0.4 + cos(a) * 0.8, 2.9, -8.2 + sin(a) * 0.8), 0.12, no); _bras(o + Vector3(0.4 + cos(a) * 0.8, 2.9, -8.2 + sin(a) * 0.8), o + Vector3(0.4 + cos(a) * 0.35, 2.1, -8.2 + sin(a) * 0.35), 0.10, no)
func _bras(a: Vector3, b: Vector3, e: float, m: Material) -> void:
	var i := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(e, a.distance_to(b), e); i.mesh = q; i.material_override = m; var u := (b - a).normalized(); i.transform = Transform3D(Basis(Quaternion(Vector3.UP, u)) if absf(u.y) < 0.999 else Basis.IDENTITY, (a + b) / 2); i.visibility_range_end = 320.0; add_child(i)
# ───── le port de pêche : barques au sec, casiers, bouées, bittes, lampadaires
func _port(p: Array) -> void:
	for q in [[-2.0, 14.0, 0.5], [6.0, 17.0, 0.8], [14.0, 13.0, 0.2]]: d.pose("barque", p[0] + q[0], p[2] + q[1], q[2], 1, true, Dehors.terrain(p[0] + q[0], p[2] + q[1]) + 0.35); for s in [-1.1, 1.1]: v.boite(self, Vector3(p[0] + q[0] + sin(q[2]) * s, p[1] + 0.18, p[2] + q[1] + cos(q[2]) * s), Vector3(1.7, 0.4, 0.16), _uni(Color(0.33, 0.26, 0.19), 0.9), q[2])
	for q in [[25.0, -2.0, 3], [26.3, -2.2, 2], [25.4, -3.4, 2], [28.0, 9.0, 3], [29.2, 9.4, 1]]: for h in q[2]: d.pose("wooden_crate_01", p[0] + q[0], p[2] + q[1], h * 0.4 + q[0], 1.1, h == 0, Dehors.terrain(p[0] + q[0], p[2] + q[1]) + h * 0.62).visibility_range_end = 200.0
	d._des([["barrel_03", 23, -4], ["barrel_03", 23.7, -4.5, 1.0], ["hand_truck", 22, -1.5, 0.6], ["wooden_picnic_table", -24, -4, 0.3], ["wooden_picnic_table", -2, -7, 1.4], ["wooden_picnic_table", -8, 20, 0.2], ["bidon", 28, 1.6], ["bidon", 28.6, 1.2, 1.0]], p[0], p[2])
	for q in [[-26.0, 6.0], [2.0, 2.0], [28.0, -10.0], [30.0, 14.0]]: d._mat_lampe(p[0] + q[0], p[2] + q[1])
	var or_ := _uni(Color(0.75, 0.24, 0.05), 0.5); var bl := _uni(Color(0.82, 0.82, 0.78), 0.5); var no := _uni(Color(0.05, 0.05, 0.06), 0.5, 0.6); var fil := _uni(Color(0.10, 0.22, 0.20), 1.0)
	for i in 9: var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.24; s.height = 0.5; s.radial_segments = 14; s.rings = 8; m.mesh = s; m.material_override = or_ if i % 3 else bl; var w := Vector2(p[0] + 27.2 + 0.46 * (i % 3), p[2] - 5.6 - 0.44 * (i / 3)); m.position = Vector3(w.x, Dehors.terrain(w.x, w.y) + 0.22, w.y); m.visibility_range_end = 120.0; add_child(m)
	for i in 4: var x: float = p[0] + 25 + (i / 2) * 1.6; var z: float = p[2] + 12.2 + (i % 2) * 1.3; v.boite(self, Vector3(x, Dehors.terrain(x, z) + 0.16, z), Vector3(1.4, 0.36, 1.1), fil, i * 0.4)      # filets pliés
	for i in 8: for s in [-1.75, 1.75]: v.boite(self, Vector3(p[0] + 30 + i * 7.6, 0.82, p[2] + 4 + s), Vector3(0.20, 0.40, 0.20), no)
	for i in 4: d._mat_lampe(p[0] + 34 + i * 16, p[2] + 5.6)
# ───── la station-service : totem des prix, pompes blanches, îlots, vitrine
func _station(p: Array) -> void:
	var bl := _uni(Color(0.86, 0.86, 0.84), 0.45); var ro := _uni(Color(0.62, 0.09, 0.05), 0.4); var gr := _uni(Color(0.30, 0.31, 0.33), 0.7); var no := _uni(Color(0.03, 0.03, 0.035), 0.25); var y: float = p[1]
	for q in [-3.0, 3.0]:
		var c := Vector3(p[0] + q, y, p[2] - 13); v.boite(self, c + Vector3(0, 0.08, 0), Vector3(1.3, 0.2, 5.4), gr); v.boite(self, c + Vector3(0, 0.95, 0), Vector3(0.74, 1.55, 1.14), bl); v.boite(self, c + Vector3(0, 1.72, 0), Vector3(0.78, 0.30, 1.18), ro)
		for s in [-1.0, 1.0]: v.boite(self, c + Vector3(s * 0.38, 1.30, 0), Vector3(0.03, 0.34, 0.62), no); v.boite(self, c + Vector3(s * 0.40, 0.95, 0.36), Vector3(0.10, 0.30, 0.10), no); v.boite(self, c + Vector3(s * 0.40, 0.95, -0.36), Vector3(0.10, 0.30, 0.10), ro)
		for s in [-2.5, 2.5]: v.boite(self, c + Vector3(0, 0.55, s), Vector3(0.16, 0.9, 0.16), ro)
	for x in [-5.0, 0.0, 5.0]: v.boite(self, Vector3(p[0] + x, y + 4.27, p[2] - 13), Vector3(1.6, 0.06, 0.5), d._lum(Color(1.0, 0.95, 0.85)))
	var t := Vector3(p[0] + 15, y, p[2] - 3.5); v.boite(self, t + Vector3(0, 2.6, 0), Vector3(1.9, 5.2, 0.36), bl); v.boite(self, t + Vector3(0, 4.7, 0), Vector3(1.94, 0.95, 0.40), ro); v.mur(t + Vector3(0, 2, 0), Vector3(1.9, 4, 0.5))
	for s in [0.0, PI]:
		var B := Basis(Vector3.UP, s)
		for q in [["STATION", 4.70, 46, Color(0.95, 0.95, 0.92)], ["GAZOLE  1.79", 3.75, 34, Color(0.08, 0.08, 0.08)], ["SP 95  1.88", 3.15, 34, Color(0.08, 0.08, 0.08)], ["SP 98  1.96", 2.55, 34, Color(0.08, 0.08, 0.08)], ["24 h / 24", 1.80, 30, Color(0.5, 0.08, 0.05)]]: var l := Label3D.new(); l.text = q[0]; l.font = Hud.T3; l.font_size = q[2]; l.pixel_size = 0.0075; l.position = t + B * Vector3(0, q[1], 0.215); l.basis = B; l.modulate = q[3]; l.outline_size = 0; l.shaded = true; l.visibility_range_end = 200.0; add_child(l)
	d._des([["bidon", -9, -20], ["bidon", -9.7, -20.2, 1.0], ["old_tyre", 10, -20], ["old_tyre", 10.6, -20.4, 1.0], ["metal_trash_can", 7.6, -11]], p[0], p[2]); d._mat_lampe(p[0] - 15, p[2] - 20); d._mat_lampe(p[0] + 14, p[2] - 20)

## la lisière : là où la ville s'arrête, des arbres et des buissons en rideau irrégulier, jamais sur une route
func _lisiere() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 5; var C := {}
	for r in Ville.NZ: for c in Ville.NX:
		if Ville.vide(c, r) or r == Ville.RIV: continue
		for q in [[-1, 0], [1, 0], [0, -1], [0, 1]]:
			if not Ville.vide(c + q[0], r + q[1]) or r + q[1] == Ville.RIV: continue
			var o := Ville._c(c, r); var u := Vector3(q[0], 0, q[1]); var w := Vector3(-u.z, 0, u.x); var demi := Ville.PX / 2 if q[0] != 0 else Ville.PZ / 2; var long := Ville.PZ if q[0] != 0 else Ville.PX; var t := -long / 2 + 5.0
			while t < long / 2 - 3.0:
				t += g.randf_range(3.5, 9.5); var arb := g.randf() < 0.42; var e := o + u * (demi + g.randf_range(12.5, 24.0)) + w * t; if Ville.marge(e.x, e.z) < 11.0: continue
				var p := Pli.monde(e); p.y = Dehors.sol(p.x, p.z); if Golf.dans(p.x, p.z) or p.y < -2.0: continue
				var ro := Dehors.route(p.x, p.z, 16.0); if ro and ro[0] < Dehors.larg(ro[2]) + (4.5 if arb else 2.5): continue
				var k := "arbre%d" % (g.randi() % 2) if arb else "buisson"; var z := g.randf_range(0.75, 1.25) if arb else g.randf_range(0.7, 1.5); var cle := [k, int(floor(p.x / 180.0)), int(floor(p.z / 180.0))]; if not C.has(cle): C[cle] = []
				C[cle].append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(z, z * (1.0 if arb else 0.8), z)), p + Vector3(0, -0.05 if arb else z * 0.35, 0))); if arb: _tronc(p, 0.32)
	for cle in C: var n := _serie(Ville.RUE[cle[0]], C[cle]); n.visibility_range_end = 700.0 if cle[0] != "buisson" else 260.0
