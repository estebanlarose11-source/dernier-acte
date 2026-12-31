extends "res://outils/vue_int.gd"
## Les meubles qui se traversent : --percent=appart,maison,b_loft… [--ids=8] [--tout] ; pour chaque pièce du jeu, les arêtes d'un objet qui passent à travers les faces d'un autre.
## Écrit : lieu, les deux objets, l'endroit, combien d'arêtes percent, et la taille de la zone (en cm).
var _aretes := {}
func _ready() -> void:
	main.c.visible = false; Piece.noter = true; var L := []; var ids := 6; var tot := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--percent="): L = Array(a.get_slice("=", 1).split(","))
		if a.begins_with("--ids="): ids = int(a.get_slice("=", 1))
		if a.begins_with("--tailles="): for q in a.get_slice("=", 1).split(","): _taille(q)
	await get_tree().process_frame
	var T := []
	for n: String in L:
		if n in ["appart", "maison", "villa", "bureau", "boutique"]: for i in ids: T.append("%s-%d" % [n, i * 7 + 2])
		elif n == "logis": for k in Styles.CHOIX: for s in Styles.CHOIX[k]: T.append(k + "-" + s)
		elif n == "logis0": for k in Styles.CHOIX: for s in ["0", "1", "2"]: T.append(k + "-" + s)
		elif n == "salles": T.append_array(Salle.LIEUX.keys().filter(func(x): return not x.begins_with("e_")) + Societes.F.keys().filter(func(x): return Etablissement.a(x)).map(func(x): return "soc-" + x))
		elif n == "magasins": for k in Magasin.NOMS: for i in Magasin.NOMS[k].size(): T.append("%s-%d" % [k, i])
		elif n == "adresses": for k in Salle.ADRESSES: for i in mini(ids, Salle.ADRESSES[k].size()): T.append("%s-%d" % [k, i])
		else: T.append(n)
	for n: String in T:
		var P := _faire(n, 0.0); if P == null: print("PERCE ? ", n); continue
		add_child(P); for i in 3: await get_tree().process_frame
		tot += _verifier(n, P); P.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	print("PERCENT : %d paires dans %d lieux" % [tot, T.size()]); get_tree().quit()
func _faire(q: String, nuit: float) -> Node3D:
	var k := q.get_slice("-", 0); var i := int(q.get_slice("-", 1))
	if q.begins_with("s_mode"): return Boutique.new({"nom": "RUE 13", "id": 42, "salle": "s_mode"}, nuit)
	if q == "s_arme": return Armurerie.new({"nom": "AU VIEUX CALIBRE", "id": 41, "salle": "s_arme"}, nuit)
	if q == "s_montre": return Horlogerie.new({"nom": "MAISON VAUCLAIR", "id": 41, "salle": "s_montre"}, nuit)
	if q.begins_with("s_"): return Magasin.new({"nom": Magasin.NOMS[k][i][0], "id": 40 + i, "salle": k}, nuit)
	if q.begins_with("a_"): return Salle.new(k, nuit, false, {"nom": Salle.ADRESSES[k][i][0], "id": 40 + i})
	if q.begins_with("ac_"): return Accueil.new(q.substr(3), nuit)
	if q == "casino": return Casino.new(0.8)
	if q == "prison": return Prison.new()
	if q == "cage": return Cage.new()
	if Salle.LIEUX.has(q): return Salle.new(q, nuit)
	if q == "rubis" or q == "hotel": return Nocturne.new(q)
	if q in ["neon", "velvet", "techno"]: return Club.new(q)
	if k == "dessous": return _dessous(i)
	if k == "parking": return _parking(i, int(q.get_slice("-", 2)))
	if q.begins_with("halle"): var w := q.get_slice("-", 1); Usine.U(w).a_moi = true; Empire.V().planque = true; Empire.V().palier.niv = 4; return Halle.new(w)
	if q.begins_with("usine"): return Fabrique.new(_usine(q == "usine"))
	if q.begins_with("b_"): return _bien(q, nuit)
	if q == "golf": return Clubhouse.new({"id": 900301, "m": "golf", "genre": "golf", "nom": "golf", "riche": 2}, nuit)
	if Acces.BOITES.has(q): return Locaux.new({"id": 412, "m": "x", "genre": "bureau", "nom": q, "boite": q}, nuit)
	return Maison.new({"id": i if q.count("-") and k != "entrepot" else 412, "m": "x", "genre": k, "nom": q}.merged({"sorte": q.get_slice("-", 1)} if k == "entrepot" else {}), nuit)
func _bords(m: Mesh) -> PackedVector3Array:   # chaque arête une fois
	if _aretes.has(m): return _aretes[m]
	var R := PackedVector3Array(); var vu := {}
	for s in m.get_surface_count():
		var A := m.surface_get_arrays(s); if A.is_empty(): continue
		var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var I = A[Mesh.ARRAY_INDEX]; var n: int = I.size() if I else V.size()
		for t in range(0, n - 2, 3):
			for e in 3:
				var a := V[I[t + e]] if I else V[t + e]; var b := V[I[t + (e + 1) % 3]] if I else V[t + (e + 1) % 3]
				var k := [a.snappedf(0.001), b.snappedf(0.001)] if a < b else [b.snappedf(0.001), a.snappedf(0.001)]
				if vu.has(k): continue
				vu[k] = 1; R.append(a); R.append(b)
	_aretes[m] = R; return R
func _percees(x: MeshInstance3D, y: MeshInstance3D) -> Array:   # les arêtes de x à travers y
	var T: TriangleMesh = _tri(y.mesh); if T == null: return []
	var d := Transform3D(Basis.IDENTITY, Vector3(0, 0.012, 0)); var M := y.global_transform.affine_inverse() * (d if x.global_position.y > y.global_position.y + 0.05 else Transform3D.IDENTITY) * x.global_transform; var B := y.mesh.get_aabb().grow(0.002); var E := _bords(x.mesh); var R := []
	for i in range(0, E.size(), 2):
		var a := M * E[i]; var b := M * E[i + 1]; if not AABB(a, Vector3.ZERO).expand(b).intersects(B): continue
		var h := T.intersect_segment(a, b); if h and h.has("position"): R.append(y.global_transform * (h.position as Vector3))
		if R.size() > 400: break
	return R
var _tris := {}
func _tri(m: Mesh) -> TriangleMesh:
	if not _tris.has(m): _tris[m] = m.generate_triangle_mesh()
	return _tris[m]
func _verifier(n: String, P: Node3D) -> int:
	var O := []; for i: MeshInstance3D in P.find_children("*", "MeshInstance3D", true, false): if i.has_meta("objet") and i.is_visible_in_tree() and i.mesh: O.append([i, i.global_transform * i.mesh.get_aabb()])
	if "--liste" in OS.get_cmdline_user_args():
		for q in O: var bb: AABB = q[1]; bb.position -= P.get("o"); print("OBJ %s x %.2f…%.2f  z %.2f…%.2f  y %.2f…%.2f" % [q[0].get_meta("objet"), bb.position.x, bb.end.x, bb.position.z, bb.end.z, bb.position.y, bb.end.y])
		for q in (P.get("corps") as Node).get_children(): if q is CollisionShape3D and q.shape is BoxShape3D: var bb: AABB = q.global_transform * AABB(-q.shape.size / 2, q.shape.size); bb.position -= P.get("o"); print("MUR x %.2f…%.2f  z %.2f…%.2f  y %.2f…%.2f" % [bb.position.x, bb.end.x, bb.position.z, bb.end.z, bb.position.y, bb.end.y])
	var c := 0
	for a in O.size():   # le même objet posé deux fois au même endroit
		for b in range(a + 1, O.size()): if O[a][0].mesh == O[b][0].mesh and O[a][0].global_transform.is_equal_approx(O[b][0].global_transform): c += 1; print("DOUBLE %s : %s à %s" % [n, O[a][0].get_meta("objet"), O[a][0].global_position - P.get("o")])
	for a in O.size():
		for b in range(a + 1, O.size()):
			var x: AABB = (O[a][1] as AABB).grow(-0.01); if not x.intersects((O[b][1] as AABB).grow(-0.01)): continue
			var H := _percees(O[a][0], O[b][0]) + _percees(O[b][0], O[a][0]); if H.size() < 6: continue
			var z := AABB(H[0], Vector3.ZERO); for h in H: z = z.expand(h)
			var t := z.size * 100.0; var L := [t.x, t.y, t.z]; L.sort(); if L[1] < 4.0: continue
			c += 1; var p: Vector3 = z.get_center() - P.get("o"); print("PERCE %s : %s × %s, %d arêtes, zone %d×%d×%d cm, à %.1f %.2f %.1f" % [n, O[a][0].get_meta("objet"), O[b][0].get_meta("objet"), H.size(), t.x, t.y, t.z, p.x, p.y, p.z])
	c += _flotte(n, P, O)
	print("LIEU %s : %d objets, %d paires" % [n, O.size(), c]); return c

## ce qui flotte : un objet au-dessus du sol que rien ne touche (3 cm autour), ni dessous, ni derrière
func _flotte(n: String, P: Node3D, O: Array) -> int:
	var T := []; var c := 0
	for i in P.find_children("*", "MeshInstance3D", true, false): if i.mesh and i.is_visible_in_tree(): T.append([i, i.global_transform * i.mesh.get_aabb(), null])
	for i in P.find_children("*", "MultiMeshInstance3D", true, false):
		if i.multimesh and i.multimesh.mesh and i.is_visible_in_tree(): for k in i.multimesh.instance_count: var x: Transform3D = i.global_transform * i.multimesh.get_instance_transform(k); T.append([null, x * i.multimesh.mesh.get_aabb(), x, i.multimesh.mesh])
	for q in O:
		var A: AABB = q[1]; if A.position.y - P.get("o").y < 0.05: continue
		var G := A.grow(0.03); var tenu := false
		for t in T:
			if tenu: break
			if t[0] == q[0] or not (t[1] as AABB).intersects(G): continue
			var tm: TriangleMesh = _tri(t[0].mesh if t[0] else t[3]); if tm == null: continue
			var inv: Transform3D = (t[0].global_transform if t[0] else t[2]).affine_inverse()
			for ax in 3:
				if tenu: break
				for u in 7: for v in 7:
					var a := G.position; var b := G.position; var k1 := (ax + 1) % 3; var k2 := (ax + 2) % 3; a[k1] += G.size[k1] * (u + 0.5) / 7.0; a[k2] += G.size[k2] * (v + 0.5) / 7.0; b = a; b[ax] += G.size[ax]
					var h := tm.intersect_segment(inv * a, inv * b); if h: tenu = true
					if tenu: break
		if not tenu: c += 1; var p: Vector3 = A.get_center() - P.get("o"); var de := _vide(A, q, T, -q[0].global_transform.basis.z.normalized()); var ds := _vide(A, q, T, Vector3.DOWN); print("FLOTTE %s : %s bas à %.2f, centre %.1f %.2f %.1f, vide dessous %.0f cm, derrière %.0f cm" % [n, q[0].get_meta("objet"), A.position.y - P.get("o").y, p.x, p.y, p.z, ds * 100, de * 100])
	return c

func _taille(q: String) -> void:   # la boîte, et la hauteur du dessus à quelques endroits
	var m: Mesh = Materiel.mesh(q.substr(2)) if q.begins_with("m:") else Maison.mesh(q); var b := m.get_aabb(); var t := m.generate_triangle_mesh(); var H := []
	for x in [-0.6, -0.3, 0.0, 0.3, 0.6]: var p := b.get_center() + Vector3(x * b.size.x / 2, 0, 0); var h := t.intersect_segment(Vector3(p.x, 5, p.z), Vector3(p.x, -1, p.z)); H.append(snappedf(h.position.y, 0.01) if h else -1.0)
	print("DIM ", q, " ", b.position.snappedf(0.01), " ", b.end.snappedf(0.01), " dessus ", H)

func _vide(A: AABB, q: Array, T: Array, d: Vector3) -> float:   # du bord de l'objet à la première chose dans cette direction
	var a := A.get_center(); var L := absf(A.size.dot(d.abs())) / 2.0; var best := 9.99
	for t in T:
		if t[0] == q[0]: continue
		var tm: TriangleMesh = _tri(t[0].mesh if t[0] else t[3]); if tm == null: continue
		var inv: Transform3D = (t[0].global_transform if t[0] else t[2]).affine_inverse(); var h := tm.intersect_segment(inv * a, inv * (a + d * 4.0)); if h: best = minf(best, a.distance_to(inv.affine_inverse() * (h.position as Vector3)) - L)
	return best
