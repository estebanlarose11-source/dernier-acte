class_name Montagne extends Node3D
## La montagne autour de Valmère : sapins, rochers, glissières, panneaux de virage, belvédère et refuge du sommet (données : tools/art/montagne.py ; modèles : sapin.py).
const ROUTES := ["col", "sommet", "corniche", "cretes", "vignes"]
var d: Dehors
var v: Ville
var MOD := {}
func _init(x: Dehors) -> void: d = x; v = x.v; name = "Montagne"
func _ready() -> void:
	var s: Node3D = load("res://assets/ville/montagne.glb").instantiate()
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): MOD[str(n.name)] = n.mesh
	s.free(); _sapins(); _rochers(); _routes(); _belvedere(); _sommet()
static func _lire(n: String) -> PackedFloat32Array: return FileAccess.get_file_as_bytes("res://data/campagne_%s.bin" % n).to_float32_array()
func _sapins() -> void:
	var A := _lire("sapins"); var C := {}; var g := RandomNumberGenerator.new(); g.seed = 5; var m := []
	for q in 2: var x := ShaderMaterial.new(); x.shader = load("res://shaders/sapin.gdshader"); x.set_shader_parameter("image", load("res://assets/ville/tex/sapin.webp")); x.set_shader_parameter("loin", float(q)); m.append(x)
	for i in A.size() / 4:
		var p := Vector3(A[i * 4], A[i * 4 + 1], A[i * 4 + 2]); var k := Vector2i(int(floor(p.x / 200.0)), int(floor(p.z / 200.0))); var e := A[i * 4 + 3]
		if not C.has(k): C[k] = [[], [], []]
		var b := Basis(Vector3.UP, g.randf() * TAU); var h := g.randf_range(0.9, 1.15); var z := 0 if g.randf() < 0.6 else 1
		C[k][z].append(Transform3D(b.scaled(Vector3(e, e * h, e)), p)); C[k][2].append(Transform3D(b.scaled(Vector3(e, e * h * (1.0 if z == 0 else 0.73), e) * (1.0 if z == 0 else 0.92)), p))
		var t := Vector2i(int(floor(p.x / 12.0)), int(floor(p.z / 12.0)))
		if not Dehors.troncs.has(t): Dehors.troncs[t] = []
		Dehors.troncs[t].append(Vector3(p.x, p.z, 0.22 * e))
	for k in C:
		for q in 3:
			if C[k][q].is_empty(): continue
			var n := _serie(MOD[["sapin0", "sapin1", "sapin_l"][q]], C[k][q], m[1 if q == 2 else 0]); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if q == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			if q == 2: n.visibility_range_begin = 230; n.visibility_range_end = 3200 if Reglages.v.q > 0 else 1900
			else: n.visibility_range_end = 230
func _serie(m: Mesh, L: Array, mat: Material) -> MultiMeshInstance3D:
	var o: Vector3 = L[0].origin; var x := MultiMesh.new(); x.transform_format = MultiMesh.TRANSFORM_3D; x.mesh = m; x.instance_count = L.size()
	for i in L.size(): x.set_instance_transform(i, Transform3D(L[i].basis, L[i].origin - o))
	var n := MultiMeshInstance3D.new(); n.multimesh = x; n.position = o; n.material_override = mat; add_child(n); return n
func _rochers() -> void:
	var A := _lire("rochers"); var C := {}; var g := RandomNumberGenerator.new(); g.seed = 8; var m := []
	for q in 2: var x := StandardMaterial3D.new(); x.albedo_texture = load("res://assets/ville/tex/roc%d.webp" % q); x.normal_enabled = true; x.normal_texture = load("res://assets/ville/tex/roc%d_n.webp" % q); x.roughness = 0.95; x.metallic_specular = 0.2; m.append(x)
	for i in A.size() / 4:
		var p := Vector3(A[i * 4], A[i * 4 + 1], A[i * 4 + 2]); var z := g.randi() % 4; var k := Vector3i(int(floor(p.x / 200.0)), int(floor(p.z / 200.0)), z); var e := A[i * 4 + 3] * 1.4
		if not C.has(k): C[k] = []
		C[k].append(Transform3D((Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.RIGHT, g.randf_range(-0.3, 0.3))).scaled(Vector3.ONE * e), p))
		if e > 0.6:
			var t := Vector2i(int(floor(p.x / 12.0)), int(floor(p.z / 12.0)))
			if not Dehors.troncs.has(t): Dehors.troncs[t] = []
			Dehors.troncs[t].append(Vector3(p.x, p.z, 0.7 * e))
	for k in C: _serie(MOD["roc%d" % k.z], C[k], m[k.z / 2]).visibility_range_end = 420.0
# ───── le bord des routes
func _routes() -> void:
	var fer := StandardMaterial3D.new(); fer.albedo_color = Color(0.62, 0.64, 0.66); fer.metallic = 0.35; fer.roughness = 0.5; var vi := StandardMaterial3D.new(); vi.albedo_texture = load("res://assets/ville/tex/m_virage.webp"); vi.roughness = 0.5; vi.emission_enabled = true; vi.emission_texture = vi.albedo_texture; vi.emission_energy_multiplier = 0.10
	var G := {}; var V := {}; var S: Array = Dehors.D.plats.values()
	for n in ROUTES:
		var P: Array = Dehors.D.routes[n].p; var mu := [null, null]
		for i in range(4, P.size() - 5):
			var a := Vector3(P[i][0], P[i][1], P[i][2]); var b := Vector3(P[i + 1][0], P[i + 1][1], P[i + 1][2]); var u := (b - a).normalized(); var c := Vector3(u.z, 0, -u.x).normalized(); var m := (a + b) / 2
			var o1 := Vector3(P[i - 1][0], P[i - 1][1], P[i - 1][2]); var o2 := Vector3(P[i + 2][0], P[i + 2][1], P[i + 2][2]); var ca := (b - o1).cross(Vector3.UP).normalized() * -1.0; var cb := (o2 - a).cross(Vector3.UP).normalized() * -1.0
			var f := Vector2(P[i + 5][0] - a.x, P[i + 5][2] - a.z).angle_to(Vector2(a.x - P[i - 4][0], a.z - P[i - 4][2])); var plat := false
			for s in S: if Vector2(m.x - s[0], m.z - s[2]).length() < s[3] + 3.0: plat = true
			for q in 2:
				var s := 1.0 if q == 0 else -1.0; var p := m + c * s * (Dehors.LARG + 0.95); var bas := Dehors.terrain(p.x + c.x * s * 9.0, p.z + c.z * s * 9.0); var ex := f * s < -0.75
				if plat or bas > m.y - 2.2 and not (ex and bas < m.y + 1.0):
					mu[q] = null; continue
				var pr := Dehors.route(p.x + c.x * s * 2.0, p.z + c.z * s * 2.0, 8.0)
				var o3 := Dehors.route(p.x, p.z, 8.0)
				if pr and pr[0] < 2.6 or o3 and o3[0] < Dehors.larg(o3[2]) + 0.6 or Dehors.sur(m.x + c.x * s * (Dehors.LARG + 0.95) + u.x * 3.0, m.z + c.z * s * (Dehors.LARG + 0.95) + u.z * 3.0, 0.35) or mu[q] != null and (Dehors.sur((mu[q].x + p.x) / 2, (mu[q].z + p.z) / 2, 0.35) or Dehors.sur(mu[q].x, mu[q].z, 0.35)): mu[q] = null; continue   # une autre route part de là, ou passe là
				var k := Vector2i(int(floor(p.x / 160.0)), int(floor(p.z / 160.0)))
				if not G.has(k): G[k] = []
				var g1 := a + ca * s * (Dehors.LARG + 0.95); var g2 := b + cb * s * (Dehors.LARG + 0.95); G[k].append(Transform3D(Basis(c * s, Vector3.UP, (g2 - g1) * 1.01), (g1 + g2) / 2 + Vector3(0, -0.05, 0)))
				if mu[q] == null: mu[q] = p
				else: var o: Vector3 = (mu[q] + p) / 2; var l: float = mu[q].distance_to(p); v.mur(o + Vector3(0, 0.6, 0), Vector3(0.3, 2.4, l + 0.4), atan2(p.x - mu[q].x, p.z - mu[q].z)); mu[q] = p
				if ex and i % 2 == 0:
					if not V.has(k): V[k] = []
					V[k].append(Transform3D(Basis(u * -s, Vector3.UP, c * -s), p + c * s * 0.35 + Vector3(0, 1.35, 0)))
	var gl := _glissiere(); for k in G: _serie(gl, G[k], fer).visibility_range_end = 520.0
	var qm := QuadMesh.new(); qm.size = Vector2(2.2, 0.55); for k in V: var w := _serie(qm, V[k], vi); w.visibility_range_end = 520.0; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in [["col", 6, "COL DU VEILLEUR", "237 m"], ["sommet", 5, "ROUTE DU SOMMET", "352 m"], ["corniche", 6, "LA CORNICHE", "149 m"]]: _panneau(q[0], q[1], q[2], q[3])
	var P: Array = Dehors.D.routes.col.p; _panneau("col", P.size() - 7, "COL DU VEILLEUR", "237 m", true); P = Dehors.D.routes.corniche.p; _panneau("corniche", P.size() - 7, "LA CORNICHE", "149 m", true)
## une glissière d'un mètre : la lisse ondulée et ses poteaux
func _glissiere() -> Mesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var F := [[0.0, 0.42], [-0.07, 0.49], [-0.07, 0.54], [-0.01, 0.59], [-0.07, 0.64], [-0.07, 0.69], [0.0, 0.76]]
	for i in F.size() - 1:
		var a: Array = F[i]; var b: Array = F[i + 1]; var n := Vector3(-(b[1] - a[1]), b[0] - a[0], 0).normalized()
		for r in 2: for w in ([[a, -0.5], [b, -0.5], [b, 0.5], [a, -0.5], [b, 0.5], [a, 0.5]] if r == 0 else [[a, -0.5], [b, 0.5], [b, -0.5], [a, -0.5], [a, 0.5], [b, 0.5]]): st.set_normal(n if r == 0 else -n); st.add_vertex(Vector3(w[0][0] + r * 0.012, w[0][1], w[1]))
	for z in [-0.25, 0.25]:   # poteaux : larges de 10 cm une fois la glissière étirée
		for q in 4: var a := q * PI / 2; var n := Vector3(cos(a), 0, sin(a)); var t := Vector3(-n.z, 0, n.x); for w in [[-1, -0.5], [1, 0.74], [1, -0.5], [-1, -0.5], [-1, 0.74], [1, 0.74]]: var p: Vector3 = (n + t * w[0]) * Vector3(0.06, 0, 0.011); st.set_normal(n); st.add_vertex(Vector3(0.09 + p.x, w[1], z + p.z))
	return st.commit()
func _mat(c: Color, r := 0.7, m := 0.0) -> StandardMaterial3D: var x := StandardMaterial3D.new(); x.albedo_color = c; x.roughness = r; x.metallic = m; return x
func _panneau(n: String, i: int, t: String, h: String, rev := false) -> void:   # panneau bleu au départ d'une route
	var P: Array = Dehors.D.routes[n].p; var a := Vector3(P[i][0], P[i][1], P[i][2]); var b := Vector3(P[i + 1][0], P[i + 1][1], P[i + 1][2]); var u := (b - a).normalized() * (-1.0 if rev else 1.0); var c := Vector3(u.z, 0, -u.x).normalized(); var p := a - c * 6.4; p.y = Dehors.terrain(p.x, p.z); var r := atan2(-u.x, -u.z)
	var gr := _mat(Color(0.45, 0.46, 0.48), 0.5, 0.6); var B := Basis(Vector3.UP, r); for s in [-1.2, 1.2]: v.boite(self, p + B * Vector3(s, 1.4, -0.06), Vector3(0.09, 3.2, 0.09), gr, r)
	v.boite(self, p + Vector3(0, 2.45, 0), Vector3(3.3, 1.25, 0.05), _mat(Color(0.88, 0.88, 0.86)), r); v.boite(self, p + B * Vector3(0, 2.45, 0.012), Vector3(3.2, 1.15, 0.05), _mat(Color(0.03, 0.12, 0.42), 0.5), r); v.mur(p + Vector3(0, 1.4, 0), Vector3(2.6, 3, 0.3), r)
	for q in [[t, 2.62, 44], [h, 2.2, 36]]: var l := Label3D.new(); l.text = q[0]; l.font = Hud.T3; l.font_size = q[2]; l.pixel_size = 0.0068; l.position = p + B * Vector3(0, q[1], 0.045); l.basis = B; l.modulate = Color(0.95, 0.95, 0.93); l.outline_size = 0; l.shaded = true; l.visibility_range_end = 260.0; add_child(l)
func _dalle(s: Array, coul := Color(0.30, 0.29, 0.28)) -> void:   # un rond de goudron
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = s[3]; c.bottom_radius = s[3] + 0.6; c.height = 0.6; c.radial_segments = 48; m.mesh = c; m.position = Vector3(s[0], s[1] - 0.29, s[2]); var x := StandardMaterial3D.new(); x.albedo_texture = load("res://assets/ville/tex/s_goudron.webp"); x.normal_enabled = true; x.normal_texture = load("res://assets/ville/tex/s_goudron_n.webp"); x.uv1_triplanar = true; x.uv1_world_triplanar = true; x.uv1_scale = Vector3.ONE * 0.2; x.albedo_color = coul * 3.0; x.roughness = 0.9; m.material_override = x; m.visibility_range_end = 1500; add_child(m)
func _garde(s: Array, a: float, b: float, r: float) -> void:   # muret de pierre et rambarde de bois, en arc
	var pi := StandardMaterial3D.new(); pi.albedo_texture = load("res://assets/tex/pierre.webp"); pi.uv1_triplanar = true; pi.uv1_world_triplanar = true; pi.uv1_scale = Vector3.ONE * 0.5; pi.albedo_color = Color(0.85, 0.82, 0.78); var n := int((b - a) * r / 2.4)
	for i in n: var q := a + (b - a) * (i + 0.5) / n; var p := Vector3(s[0] + cos(q) * r, s[1], s[2] + sin(q) * r); var l := (b - a) * r / n; v.boite(self, p + Vector3(0, 0.20, 0), Vector3(0.45, 0.8, l + 0.1), pi, -q); v.boite(self, p + Vector3(0, 0.64, 0), Vector3(0.55, 0.09, l + 0.12), _mat(Color(0.5, 0.48, 0.45), 0.9), -q); v.mur(p + Vector3(0, 0.8, 0), Vector3(0.5, 2.0, l + 0.2), -q)
func _belvedere() -> void:
	var s: Array = Dehors.D.plats.belvedere; _dalle(s); _garde(s, 0.12, PI - 0.12, s[3] - 1.2)
	for x in [-9.0, 0.0, 9.0]: d.pose("wooden_picnic_table", s[0] + x, s[2] + 12.0 - absf(x) * 0.35, x * 0.07, 1.0, true, s[1])
	for x in [-13.0, -4.5, 4.5, 13.0]: _longue_vue(Vector3(s[0] + x, s[1], s[2] + sqrt(pow(s[3] - 2.4, 2) - x * x)))
	_table(Vector3(s[0], s[1], s[2] + 6.5)); d._mat_lampe(s[0] - 14, s[2] - 2); d._mat_lampe(s[0] + 14, s[2] - 2); d.pose("poubelle" if Dehors.MES.has("poubelle") else "bidon", s[0] - 16, s[2] + 5, 0, 1, false, s[1])
func _longue_vue(p: Vector3) -> void:   # la lunette à pièce des belvédères
	var f := _mat(Color(0.10, 0.25, 0.22), 0.4, 0.5); var l := _mat(Color(0.70, 0.52, 0.25), 0.3, 0.8); v.boite(self, p + Vector3(0, 0.6, 0), Vector3(0.12, 1.2, 0.12), f); v.boite(self, p + Vector3(0, 0.04, 0), Vector3(0.42, 0.08, 0.42), f)
	var c := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.11; y.bottom_radius = 0.075; y.height = 0.62; c.mesh = y; c.material_override = f; c.position = p + Vector3(0, 1.36, 0.02); c.rotation.x = PI / 2 + 0.08; add_child(c); v.boite(self, p + Vector3(0, 1.22, -0.02), Vector3(0.20, 0.16, 0.24), l); c.visibility_range_end = 200.0
func _table(p: Vector3) -> void:   # la table d'orientation
	var c := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.9; y.bottom_radius = 0.9; y.height = 0.10; c.mesh = y; c.material_override = _mat(Color(0.75, 0.73, 0.68), 0.35); c.position = p + Vector3(0, 0.95, 0); add_child(c); v.boite(self, p + Vector3(0, 0.45, 0), Vector3(0.6, 0.9, 0.6), _mat(Color(0.45, 0.43, 0.40), 0.9)); v.mur(p + Vector3(0, 0.6, 0), Vector3(1.4, 1.4, 1.4))
	for q in [["VALMÈRE", 0.0], ["LE PHARE", 1.1], ["LA CORNICHE", -0.9]]: var l := Label3D.new(); l.text = q[0]; l.font = Hud.T3; l.font_size = 22; l.pixel_size = 0.004; l.basis = Basis(Vector3.UP, q[1]) * Basis(Vector3.RIGHT, -PI / 2); l.position = p + Vector3(sin(q[1]) * 0.55, 1.004, cos(q[1]) * 0.55); l.modulate = Color(0.1, 0.1, 0.1); l.outline_size = 0; l.visibility_range_end = 30.0; add_child(l)
func _sommet() -> void:
	var s: Array = Dehors.D.plats.sommet; _dalle(s, Color(0.36, 0.37, 0.40)); _garde(s, -PI * 0.42, PI * 0.30, s[3] - 1.2); _garde(s, PI * 0.72, PI * 1.05, s[3] - 1.2)
	d.maisonnette("cott", s[0] - 12, s[2] - 9, 0.0, "REFUGE DU SOMMET", "maison", 1.0)
	# le relais : un pylône rouge et blanc, ses paraboles, son feu
	var p := Vector3(s[0] + 17, s[1], s[2] - 15); var ro := _mat(Color(0.62, 0.07, 0.05), 0.5, 0.3); var bl := _mat(Color(0.82, 0.82, 0.80), 0.5, 0.3)
	for e in 8:
		var y := e * 3.6; var w := 1.5 - e * 0.15; var w2 := w - 0.15; var m := ro if e % 2 == 0 else bl
		for q in 4:
			var a := q * PI / 2 + PI / 4; var A := p + Vector3(cos(a) * w, y, sin(a) * w); var B := p + Vector3(cos(a) * w2, y + 3.6, sin(a) * w2); var C := p + Vector3(cos(a + PI / 2) * w2, y + 3.6, sin(a + PI / 2) * w2); _barre(A, B, 0.13, m); _barre(A, C, 0.07, m); _barre(B, C, 0.08, m)
	_barre(p + Vector3(0, 28.8, 0), p + Vector3(0, 34, 0), 0.09, bl); v.mur(p + Vector3(0, 3, 0), Vector3(2.6, 8, 2.6)); v.boite(self, p + Vector3(0, 34, 0), Vector3(0.3, 0.3, 0.3), d._lum(Color(1, 0.08, 0.04))).visibility_range_end = 5000.0
	for q in [[14.0, 0.4], [17.0, 2.6], [21.0, 4.4]]: var c := MeshInstance3D.new(); var y := SphereMesh.new(); y.radius = 0.9; y.height = 0.7; y.is_hemisphere = true; c.mesh = y; c.material_override = bl; var n := Vector3(cos(q[1]), 0, sin(q[1])); c.position = p + n * 1.3 + Vector3(0, q[0], 0); c.basis = Basis(Quaternion(Vector3.UP, -n)); c.visibility_range_end = 900; add_child(c)
	v.boite(self, p + Vector3(-4.5, 1.2, -1), Vector3(3.2, 2.6, 2.6), _mat(Color(0.58, 0.60, 0.58), 0.8)); v.mur(p + Vector3(-4.5, 1.2, -1), Vector3(3.2, 3, 2.6)); d._mat_lampe(s[0] - 20, s[2] + 8); d._mat_lampe(s[0] + 6, s[2] - 20)
	for x in [4.0, 12.0]: _longue_vue(Vector3(s[0] + x + 8, s[1], s[2] + sqrt(pow(s[3] - 2.4, 2) - pow(x + 8, 2)))); d.pose("wooden_picnic_table", s[0] + x + 9, s[2] + 14 - x * 0.7, 0.2, 1.0, true, s[1])
func _barre(a: Vector3, b: Vector3, e: float, m: Material) -> void:
	var n := v.boite(self, (a + b) / 2, Vector3(e, a.distance_to(b), e), m); n.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized())); n.visibility_range_end = 3500.0
