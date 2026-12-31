extends Node
## La campagne sans défaut : --campagne. Rien sur les routes, aucun arbre dans une maison, aucune maison en l'air ou enterrée, et en ville aucun arbre dans un mur.
func boites(v: Ville) -> Array:   # [repère, taille, nom]
	var L := []
	for k in v._murs: for s: CollisionShape3D in v._murs[k].get_children(): if s.shape is BoxShape3D: L.append([s.global_transform, (s.shape as BoxShape3D).size, "mur"])
	for o in v.bats: var B := Basis(Vector3.UP, o.r); L.append([Transform3D(B, o.p - B.z * o.t.z / 2.0 + Vector3(0, o.t.y / 2.0, 0)), o.t, o.m])
	return L
func _ready() -> void:
	Ville.trace = []; var v := Ville.new(); add_child(v); var d := Dehors.new(v); v.add_child(d); v.add_child(Usure.new(v)); await get_tree().process_frame; var L := boites(v); var tot := 0; var G := {}
	print("CAMPAGNE : ", L.size(), " murs"); var n := 0
	for s in L:
		var t: Vector3 = s[1]; var p: Vector3 = s[0].origin; var b := Aeroport.dans(p.x, p.z)
		if t.x < 60 and t.z < 60: for i in range(floori((p.x - 20) / 24.0), floori((p.x + 20) / 24.0) + 1): for j in range(floori((p.z - 20) / 24.0), floori((p.z + 20) / 24.0) + 1): var k := Vector2i(i, j); if not G.has(k): G[k] = []; G[k].append(s)
		if b or Dehors.dedans(p.x, p.z) or Golf.dans(p.x, p.z): continue
		var pire := 0.0; var ou := ""; var nx := maxi(1, int(t.x / 2)); var nz := maxi(1, int(t.z / 2))
		for i in nx + 1: for j in nz + 1:
			var q: Vector3 = s[0] * Vector3(t.x * (float(i) / nx - 0.5), 0, t.z * (float(j) / nz - 0.5)); var r := Dehors.route(q.x, q.z, 8.9); if r.is_empty() or absf(p.y - r[1]) > t.y / 2 + 1.5 or p.y - t.y / 2 > r[1] + 4.0: continue
			if Dehors.larg(r[2]) - r[0] > pire: pire = Dehors.larg(r[2]) - r[0]; ou = r[2]
		if pire > 0.15: n += 1; print("  SUR LA ROUTE %.1f m  %s  %s %s en %s" % [pire, ou, s[2], t.snappedf(0.1), p.round()])
	print("sur la route : ", n); tot += n; n = 0
	for o in v.bats:
		if Dehors.dedans(o.p.x, o.p.z): continue
		var B := Basis(Vector3.UP, o.r); var bas := 1e9; var haut := -1e9
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var w: Vector3 = o.p + B * Vector3(q.x * o.t.x * 0.45, 0, (q.y - 1.0) * o.t.z * 0.45); var y := Dehors.sol(w.x, w.z); bas = minf(bas, y); haut = maxf(haut, y)
		if o.p.y - bas > 2.5 or haut - o.p.y > 0.8: n += 1; print("  EN PENTE  %s %s en %s : vide %.1f m, enterré %.1f m" % [o.m, o.get("nom", ""), (o.p as Vector3).round(), o.p.y - bas, haut - o.p.y])
	print("maisons en l'air ou enterrées : ", n); tot += n; n = 0
	var A := []
	for k in Dehors.troncs: for t: Vector3 in Dehors.troncs[k]: A.append(["campagne", Vector3(t.x, Dehors.sol(t.x, t.y), t.y)])
	for q in Ville.trace: if "arbre" in str(q[0]): for x: Transform3D in q[1]: A.append(["ville", x.origin])
	for a in A:
		var p: Vector3 = a[1]; var hit := ""
		for s in G.get(Vector2i(floori(p.x / 24.0), floori(p.z / 24.0)), []):
			var t: Vector3 = s[1]; if minf(t.x, t.z) < 1.0: continue
			var q: Vector3 = (s[0] as Transform3D).affine_inverse() * (p + Vector3(0, 1.5, 0)); if absf(q.x) < t.x / 2 + 0.6 and absf(q.z) < t.z / 2 + 0.6 and absf(q.y) < t.y / 2 + 1.0: hit = s[2] + str(t.snappedf(0.1)); break
		var r := Dehors.route(p.x, p.z, 8.9) if a[0] == "campagne" else []; if r and r[0] < Dehors.larg(r[2]) + 0.2: hit = "route " + r[2]
		if hit: n += 1; if n < 40: print("  ARBRE ", a[0], " ", p.round(), " dans ", hit)
	print("arbres mal placés : ", n, " sur ", A.size()); tot += n
	print("BILAN CAMPAGNE : ", tot); Reglages.partir()
