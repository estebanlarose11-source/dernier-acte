class_name Pansement extends BoneAttachment3D
## Une bande de gaze sur l'avant-bras, à la forme du bras qu'on a (manche comprise). Elle s'enroule tour après tour, puis reste un moment.
const TOURS := 7
var T: Array = []
var _fin := 0.0
static func poser(p: Perso, c: String, x: float) -> void:
	var a: Pansement = p.sq.get_node_or_null("bande" + c)
	if a == null: a = Pansement.new(); a.name = "bande" + c; p.sq.add_child(a); a.bone_name = "Bip01 %s Forearm" % c; a._faire(p)
	a.visible = x > 0.0; a._fin = 100.0
	for i in a.T.size(): a.T[i].visible = x * a.T.size() > i
func _process(dt: float) -> void:
	if visible: _fin -= dt; if _fin <= 0.0: queue_free()
func _faire(p: Perso) -> void:
	const S := 18; const R := 9; var l := 0.0; var n := p.sq.find_bone(bone_name); for e in p.sq.get_bone_children(n): l = maxf(l, p.sq.get_bone_rest(e).origin.x * 0.01)   # les os comptent en centimètres
	if l < 0.1: l = 0.25
	var x0 := l * 0.42; var x1 := l * 0.86; var G := []; for k in R + 1: var L := PackedFloat32Array(); L.resize(S); G.append(L)
	var couche := 1; var ref: Transform3D
	for m: MeshInstance3D in p.sq.find_children("*", "MeshInstance3D", true, false):   # le tour du bras, mesuré sur ce qu'on porte
		if m.skin == null or m.mesh == null or not m.visible: continue
		var b := -1; for i in m.skin.get_bind_count(): if m.skin.get_bind_name(i) == bone_name: b = i
		if b < 0: continue
		couche = m.layers; ref = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.01), Vector3.ZERO) * m.skin.get_bind_pose(b)
		for s in m.mesh.get_surface_count():
			var A := m.mesh.surface_get_arrays(s); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var nw := B.size() / V.size(); var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var vu := {}
			for i in I:
				if vu.has(i): continue
				vu[i] = true; var w := 0.0; for k in nw: if B[i * nw + k] == b: w += W[i * nw + k]
				if w < 0.35: continue
				var q := ref * V[i]; if q.x < x0 - 0.02 or q.x > x1 + 0.02: continue
				var k := clampi(roundi((q.x - x0) / (x1 - x0) * R), 0, R); var a := posmod(roundi(atan2(q.z, q.y) / TAU * S), S); G[k][a] = maxf(G[k][a], Vector2(q.y, q.z).length())
	for z in 4: for k in R + 1: for a in S: if G[k][a] < 0.01: G[k][a] = maxf(maxf(G[k][(a + 1) % S], G[k][(a + S - 1) % S]), maxf(G[mini(k + 1, R)][a], G[maxi(k - 1, 0)][a]))
	for k in R + 1: var Z := Array(G[k]); Z.sort(); var m: float = Z[S / 2]; for a in S: G[k][a] = clampf(G[k][a], m * 0.86, m * 1.10)      # un pli de manche ne déforme pas la bande
	for z in 2: for k in R + 1: var C: PackedFloat32Array = G[k].duplicate(); for a in S: G[k][a] = C[a] * 0.5 + (C[(a + 1) % S] + C[(a + S - 1) % S]) * 0.25
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.80, 0.78, 0.74); mat.albedo_texture = load("res://assets/tex/gaze.webp"); mat.roughness = 0.95; mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ray := func(x: float, a: int) -> float: var f := clampf((x - x0) / (x1 - x0) * R, 0, R); var k := mini(int(f), R - 1); var i := posmod(a, S); return maxf(0.026, lerpf(G[k][i], G[k + 1][i], f - k) * 0.6 + (G[k][(i + 1) % S] + G[k][(i + S - 1) % S]) * 0.2)
	const LA := 0.034
	for t in TOURS:
		var c := lerpf(x1 - LA / 2, x0 + LA / 2, t / (TOURS - 1.0)); var pen := (0.008 if t % 2 else -0.006); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var P := func(a: int, j: int) -> void:
			var g := a * TAU / S; var x := c + (j / 3.0 - 0.5) * LA + sin(g + t) * pen; var r: float = ray.call(x, a) + 0.0035 + t % 2 * 0.0012 - (0.0014 if j in [0, 3] else 0.0); st.set_uv(Vector2(a * 5.0 / S, j / 3.0)); st.set_normal(Vector3(0, cos(g), sin(g))); st.add_vertex(Vector3(x, cos(g) * r, sin(g) * r))
		for a in S: for j in 3:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: P.call(a + q[0], j + q[1])
		st.generate_tangents(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mat; mi.layers = couche; mi.scale = Vector3.ONE * 100.0; add_child(mi); T.append(mi)
