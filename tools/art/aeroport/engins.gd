extends SceneTree
## Sort de l'aéroport tous ses véhicules et ses avions, pour qu'on puisse les conduire : sh godot/outils/godot.sh 320x240 --script ../tools/art/aeroport/engins.gd
## Écrit assets/aeroport/v_<nom>.res (caisse), v_<nom>_r<i>.res (roues) et data/engins.json : dimensions, roues, et où chacun est garé (quels morceaux du décor cacher quand on le prend).
const T := {"aero/tracteur": "bagagiste", "aero/repousseur": "repousseur", "aero/traiteur": "traiteur", "aero/citerne": "citerne", "ville/bus": "bus", "aero/escalier_avion": "escalier", "aero/voiturette": "navette", "avion": "avion", "turbo": "turbo", "jet": "jet", "petit": "petit", "cargo": "cargo"}
const TOUR := {"navette": PI / 2}
var D: Dictionary
func haut(x: float, z: float) -> float:
	var v: Dictionary = D.niveaux.ville; var l = v.carres.get(Vector2i(floori(x / 8.0), floori(z / 8.0)))
	if l == null: return v.base
	if l is float: return l
	for i in range(l.size() - 1, -1, -1):
		var e: Array = l[i]
		if e[0] < 2 and x >= e[1] and x < e[3] and z >= e[2] and z < e[4]: return e[5] if e[0] == 0 else lerpf(e[5], e[6], (x - e[1]) / (e[3] - e[1]) if e[7] == 0 else (z - e[2]) / (e[4] - e[2]))
		if e[0] == 2: var q := (x - float(e[1])) ** 2 + (z - float(e[2])) ** 2; if q >= e[3] and q < e[4]: return e[5]
		if e[0] == 3: var p: Vector2 = Vector2(x, z) - e[1]; var u: float = p.dot(e[2]); if u >= 0 and u <= e[3] and absf(p.cross(e[2])) <= e[4]: return lerpf(e[5], e[6], u / e[3])
	return v.base
func _init() -> void:
	D = FileAccess.open_compressed("res://data/aeroport.bin", FileAccess.READ, FileAccess.COMPRESSION_ZSTD).get_var(); var S := {"m": {}, "g": []}
	var s: Node = load("res://assets/aeroport/objets_ville.scn").instantiate(); var G := {}
	for c in s.get_child_count():
		var m = s.get_child(c)
		for i in m.multimesh.instance_count:
			var X: Transform3D = m.transform * m.multimesh.get_instance_transform(i); var k := Vector2i(floori(X.origin.x / 8), floori(X.origin.z / 8)); if not G.has(k): G[k] = []
			G[k].append([c, i, X, m.multimesh.mesh])
	for t in T:
		if not "/" in t: continue
		var A: Array = D.autos.filter(func(a): return a[0] == t); var N := {}; var ex := {}; var L := []
		for a in A:
			var V := Transform3D(Basis(Vector3.UP, a[3]), Vector3(a[1], haut(a[1], a[2]), a[2])).affine_inverse(); var k := Vector2i(floori(a[1] / 8), floori(a[2] / 8)); var M := []; L.append(M)
			for dx in range(-2, 3): for dz in range(-2, 3): for q in G.get(k + Vector2i(dx, dz), []):
				var R: Transform3D = V * q[2]; if Vector2(R.origin.x, R.origin.z).length() > 14: continue
				var key := str(q[3].get_rid().get_id(), "|", R.origin.snapped(Vector3(0.05, 0.4, 0.05)), "|", R.basis.x.normalized().snapped(Vector3.ONE * 0.1)); N[key] = N.get(key, 0) + 1; ex[key] = [q[3], R]; M.append([key, q[0], q[1]])
		var P := []; for k in N: if N[k] >= maxi(2, A.size() * 0.5): P.append(ex[k])
		sortir(T[t], P, S); var n := 0
		for i in A.size():
			var M: Array = L[i].filter(func(q): return N[q[0]] >= maxi(2, A.size() * 0.5)); if M.size() < P.size(): continue
			n += 1; S.g.append([T[t], snappedf(A[i][1], 0.01), snappedf(A[i][2], 0.01), snappedf(A[i][3] + TOUR.get(T[t], 0.0), 0.001), M.map(func(q): return [q[1], q[2]])])
		print("SORTI ", T[t], " : ", n, " sur ", A.size())
	var av: Node = load("res://assets/aeroport/avions.scn").instantiate(); var vus := {}
	for c in av.get_child_count():
		var o: Node3D = av.get_child(c); var pl := Vector2(o.position.x, o.position.z); var i: int = D.avions.find_custom(func(a): return absf(a[1] - pl.x) < 0.5 and absf(a[2] - pl.y) < 0.5)
		if i < 0: print("  hors liste ", o.name, " ", o.position); continue
		var k: String = T[D.avions[i][0]]; var P := []
		for m in o.find_children("*", "MeshInstance3D", true, false):
			var X: Transform3D = m.transform; var u: Node = m.get_parent(); while u != o: X = u.transform * X; u = u.get_parent()
			P.append([m.mesh, Transform3D(Basis.from_scale(o.scale), Vector3.ZERO) * X])
			if m.material_override: P[-1].append(m.material_override)
		if not vus.has(k): vus[k] = true; sortir(k, P, S)
		S.g.append([k, snappedf(pl.x, 0.01), snappedf(pl.y, 0.01), snappedf(o.rotation.y, 0.001), c])
	FileAccess.open("res://data/engins.json", FileAccess.WRITE).store_string(JSON.stringify(S)); print("SORTI total ", S.g.size()); quit()
## les morceaux d'un véhicule : une caisse, et les roues quand on les reconnaît
func sortir(k: String, P: Array, S: Dictionary) -> void:
	var F := {}   # matière -> tableaux
	var tour := Transform3D(Basis(Vector3.UP, -TOUR.get(k, 0.0)), Vector3.ZERO)
	for q in P: for i in q[0].get_surface_count():
		var m: Material = q[2] if q.size() > 2 else q[0].surface_get_material(i); if not F.has(m): F[m] = SurfaceTool.new(); F[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		F[m].append_from(q[0], i, tour * q[1])
	var tout := []; var par := {}; var bas := 1e9
	for m in F: F[m].index(); tout.append([m, F[m].commit_to_arrays()])
	for e in tout: for v in e[1][Mesh.ARRAY_VERTEX]: bas = minf(bas, v.y)
	# des îlots : triangles qui se touchent
	var num := {}; var pere := PackedInt32Array(); var tr := []
	var trouve := func(x: int) -> int:
		while pere[x] != x: pere[x] = pere[pere[x]]; x = pere[x]
		return x
	for e in tout:
		var V: PackedVector3Array = e[1][Mesh.ARRAY_VERTEX]; var I: PackedInt32Array = e[1][Mesh.ARRAY_INDEX]; var id := PackedInt32Array(); id.resize(V.size())
		for i in V.size(): var c := Vector3i((V[i] * 500.0).round()); if not num.has(c): num[c] = pere.size(); pere.append(pere.size())
		for i in V.size(): id[i] = num[Vector3i((V[i] * 500.0).round())]
		for i in range(0, I.size(), 3): var a: int = trouve.call(id[I[i]]); for j in [1, 2]: var b: int = trouve.call(id[I[i + j]]); if a != b: pere[b] = a
		tr.append(id)
	var B := {}
	for e in tout.size(): var V: PackedVector3Array = tout[e][1][Mesh.ARRAY_VERTEX]; for i in V.size(): var r: int = trouve.call(tr[e][i]); B[r] = B[r].expand(V[i]) if B.has(r) else AABB(V[i], Vector3.ZERO)
	var t := AABB(); for r in B: t = B[r] if t.size == Vector3.ZERO else t.merge(B[r])
	var R := []
	if not k in ["avion", "turbo", "jet", "petit", "cargo"]:
		for r in B:
			var b: AABB = B[r]; var s := b.size
			if s.y > 0.32 and s.y < 1.5 and absf(s.y - s.z) < 0.14 * s.y and s.x < 0.8 and b.position.y - bas < 0.12 and absf(b.get_center().x) > t.size.x * 0.2: R.append([b.get_center(), maxf(s.y, s.z) / 2])
	var W := []   # une roue par endroit (les jumelées ensemble)
	for q in R:
		var i := W.find_custom(func(w): return signf(w[0].x) == signf(q[0].x) and absf(w[0].z - q[0].z) < 0.35)
		if i < 0: W.append(q)
		elif q[1] > W[i][1]: W[i] = q
	W.sort_custom(func(a, b): return a[0].z > b[0].z + 0.1 or absf(a[0].z - b[0].z) <= 0.1 and a[0].x > b[0].x)
	var de := {}
	for r in B:
		var b: AABB = B[r]; de[r] = -1
		for i in W.size():
			var c: Vector3 = W[i][0]; var ra: float = W[i][1] + 0.03; var e := b.end; var p := b.position
			if signf(b.get_center().x) == signf(c.x) and p.y > c.y - ra and e.y < c.y + ra and p.z > c.z - ra and e.z < c.z + ra and absf(b.get_center().x - c.x) < 0.45 and s_ok(b, ra): de[r] = i
	var M := []; for i in W.size() + 1: M.append(ArrayMesh.new())
	for e in tout.size():
		var A: Array = tout[e][1]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var L := []; for i in M.size(): L.append(PackedInt32Array())
		for i in range(0, I.size(), 3): var w: int = de[trouve.call(tr[e][I[i]])] + 1; for j in 3: L[w].append(I[i + j])
		for w in M.size():
			if L[w].is_empty(): continue
			var o: Vector3 = Vector3(0, bas, 0) if w == 0 else W[w - 1][0]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var U = A[Mesh.ARRAY_TEX_UV]; var C = A[Mesh.ARRAY_COLOR]; var TA = A[Mesh.ARRAY_TANGENT]
			for i in L[w]:
				st.set_normal(N[i]); if U: st.set_uv(U[i])
				if C: st.set_color(C[i])
				if TA: st.set_tangent(Plane(TA[i * 4], TA[i * 4 + 1], TA[i * 4 + 2], TA[i * 4 + 3]))
				st.add_vertex(V[i] - o)
			st.index(); st.commit(M[w]); M[w].surface_set_material(M[w].get_surface_count() - 1, tout[e][0])
	for w in M.size(): ResourceSaver.save(M[w], "res://assets/aeroport/v_%s%s.res" % [k, "" if w == 0 else "_r%d" % (w - 1)], ResourceSaver.FLAG_COMPRESS)
	S.m[k] = {"t": [snappedf(t.size.x, 0.01), snappedf(t.size.y, 0.01), snappedf(t.size.z, 0.01)], "c": W.map(func(q): return [snappedf(q[0].x, 0.001), snappedf(q[0].y - bas, 0.001), snappedf(q[0].z, 0.001)]), "r": snappedf(W[0][1], 0.001) if W else 0.4, "m": [snappedf(t.get_center().x, 0.01), snappedf(t.get_center().z, 0.01)], "bas": snappedf(bas, 0.001)}
	print("  ", k, " taille ", t.size.snapped(Vector3.ONE * 0.01), " centre ", t.get_center().snapped(Vector3.ONE * 0.01), " bas ", snappedf(bas, 0.01), " îlots ", B.size(), " roues ", W.map(func(q): return [q[0].snapped(Vector3.ONE * 0.01), snappedf(q[1], 0.01)]), " surfaces ", M[0].get_surface_count())
func s_ok(b: AABB, ra: float) -> bool: return b.size.x < 0.9 and b.size.y <= ra * 2.0
