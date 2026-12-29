extends Node
## Rien ne doit déborder sur la rue : --debords. Chaque bâtiment, chaque mur invisible et chaque objet semé est ramené sur le plan carré ;
## on mesure de combien il dépasse de son pâté de maisons (au-delà de 3,5 m : il est sur la chaussée).
func hors(p: Vector3) -> float:
	var e := Pli.plat(p); if absf(e.x) > Ville.HX or e.z < Ville.OZ or e.z > Ville.ZS: return -9.0
	var x := absf(fposmod(e.x - Ville.OX, Ville.PX) - Ville.PX / 2) - Ville.BX; var z := absf(fposmod(e.z - Ville.OZ, Ville.PZ) - Ville.PZ / 2) - Ville.BZ
	return maxf(x, z)
func tour(T: Transform3D, a: Rect2) -> float:
	var m := -9.0
	for i in 9: for q in [Vector2(i / 8.0, 0), Vector2(i / 8.0, 1), Vector2(0, i / 8.0), Vector2(1, i / 8.0)]: var u: Vector2 = a.position + a.size * q; m = maxf(m, hors(T * Vector3(u.x, 0, u.y)))
	return m
func _ready() -> void:
	Ville.trace = []; var v := Ville.new(); add_child(v); await get_tree().process_frame; var L := []; var bon := true
	for o in v.bats:
		if o.id >= 60000: continue
		var i: MeshInstance3D = o.noeud; var a: AABB = i.mesh.get_aabb(); var f := tour(i.global_transform, Rect2(a.position.x, a.position.z, a.size.x, a.size.z)); var c := Ville.case(o.p); L.append([f, o.m, o.genre, c, Ville.PLAN[clampi(c.y, 0, 19)][clampi(c.x, 0, 25)], o.p])
	L.sort_custom(func(x, y): return x[0] > y[0]); var tr := L.filter(func(q): return q[0] > 0.9).size(); var ch := L.filter(func(q): return q[0] > Ville.TR).size()
	print("DÉBORDS bâtiments : %d, dont %d sur le trottoir et %d sur la chaussée" % [L.size(), tr, ch])
	for q in L.slice(0, 40): print("  %.1f m  %s %s  pâté %s (%s)  %s" % [q[0], q[1], q[2], q[3], q[4], q[5].round()])
	bon = bon and ch == 0; L.clear()
	for k in v._murs: for s: CollisionShape3D in v._murs[k].get_children():
		if not s.shape is BoxShape3D: continue   # les bâtiments : déjà vus
		var t: Vector3 = (s.shape as BoxShape3D).size; if t.x < 0.5 and t.z < 0.5 or t.x > 90.0 or t.z > 90.0: continue
		var c := false
		for r in Pli.ronds.values(): if Vector2(r.x - s.position.x, r.z - s.position.z).length() < 2.0: c = true
		if not c: L.append([tour(s.transform, Rect2(-t.x / 2, -t.z / 2, t.x, t.z)), t, s.position])
	L.sort_custom(func(x, y): return x[0] > y[0]); ch = L.filter(func(q): return q[0] > Ville.TR).size()
	print("DÉBORDS murs : %d, dont %d sur la chaussée" % [L.size(), ch]); for q in L.slice(0, 30): print("  %.1f m  %s  %s" % [q[0], q[1].snappedf(0.1), q[2].round()])
	bon = bon and ch == 0; var N := {}; L.clear()      # les objets : lampadaires, arbres, bancs, feux…
	for n in Ville.trace:
		var k: String = n[0]; if k in ["buisson", "pied"]: continue
		for x: Transform3D in n[1]:
			var p: Vector3 = x.origin; var f := hors(p); var c := false
			for r in Pli.ronds.values(): if Vector2(r.x - p.x, r.z - p.z).length() < Pli.ILE: c = true
			if f > Ville.TR and not c: L.append([f, k, p]); N[L[-1][1]] = N.get(L[-1][1], 0) + 1
	L.sort_custom(func(x, y): return x[0] > y[0]); print("DÉBORDS objets sur la chaussée : %d %s" % [L.size(), N]); for q in L.slice(0, 40): print("  %.1f m  %s  %s" % [q[0], q[1], q[2].round()])
	get_tree().quit(0 if bon and L.is_empty() else 1)
