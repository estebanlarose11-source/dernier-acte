class_name Usure extends Node3D
## La vie laissée sur la ville : tags, vieilles réclames peintes, affiches déchirées, traces de pneus. Images dessinées par tools/art/usure.py. Rien que pour l'œil, aucune règle ici.
const CALMES := ["villa1", "cott", "eglise", "couvent", "palais", "galerie", "tour2", "gare1", "halle", "abribus"]   # là, personne n'écrit
var v: Ville; var g := RandomNumberGenerator.new(); var img := {}; var nb := {"tag": 0, "fresque": 0, "affiche": 0, "pneu": 0}
func _init(ville: Ville) -> void: v = ville; name = "Usure"
func _ready() -> void:
	_ateliers(); var t0 := Time.get_ticks_msec(); g.seed = 77; if DisplayServer.get_name() == "headless" and not OS.get_cmdline_args().has("--campagne") and not OS.get_cmdline_user_args().has("--usure"): return
	for q in [["tag", 14], ["fresque", 6], ["affiche", 6], ["pneu", 3]]: img[q[0]] = []; for i in q[1]: img[q[0]].append(load("res://assets/ville/usure/%s%d.webp" % [q[0], i]))
	var par := {}
	for o in v.bats:
		var k := int(o.id - 1) / 100; if not par.has(k): par[k] = []
		par[k].append(o)
	for k in par: for o in par[k]: if not o.m in CALMES: _murs(o, par[k])
	_pneus(); if OS.get_cmdline_user_args().has("--usure"): print("USURE ", nb, " ", Time.get_ticks_msec() - t0, " ms")
func _murs(o: Dictionary, voisins: Array) -> void:
	var b := Basis(Vector3.UP, o.r); var pro: Vector3 = (o.noeud as Node3D).transform.basis.z * float(v.T[o.m].t[2]); var mil: Vector3 = o.p - pro / 2
	for q in [[1.0, 0.0], [-1.0, 0.0], [0.0, -1.0]]:
		var n: Vector3; var c: Vector3; var large: float
		if q[0] != 0.0: n = Vector3(pro.z, 0, -pro.x).normalized(); n *= signf(n.dot(b.x)) * q[0]; c = mil + b.x * o.t.x / 2 * q[0]; large = pro.length()
		else: n = -b.z; c = o.p - pro; large = o.t.x
		var libre := 0.0
		for d in [0.9, 2.2, 4.5, 8.0]:
			if voisins.any(func(w): return w != o and _dans(w, c + n * d)): break
			libre = d
		if libre < 2.0: continue
		var w := Pli.plat(c + n * 7.5); var rue: bool = absf(fposmod(w.x - Ville.OX, Ville.PX) - Ville.PX / 2) > 36.0 or absf(fposmod(w.z - Ville.OZ, Ville.PZ) - Ville.PZ / 2) > 25.0; var l := Vector3.UP.cross(n)
		var dur: float = {"entrepot1": 0.6, "usine": 0.6, "hlm": 0.7}.get(o.m, 0.03 if o.genre == "maison" else (0.45 if rue else 0.12))      # au bord de la rue et dans les quartiers durs, on écrit plus
		if o.genre != "maison" and o.t.y > 7.0 and large > 6.0 and libre > 4.0 and q[0] != 0.0 and not o.m in ["hlm", "tro1", "tro2", "apt2", "apt3", "mons2b", "lemc", "entrepot1", "usine"] and g.randf() < (0.55 if rue else 0.08):
			var e := minf(minf(large * 0.72, 8.5), o.t.y * 0.62); _pose("fresque", c + Vector3(0, o.t.y * 0.36, 0), n, Vector2(e, e * 0.75), o)
		if g.randf() < dur: _pose("tag", c + l * g.randf_range(-0.32, 0.32) * large + Vector3(0, g.randf_range(1.15, 1.75), 0), n, Vector2(1, 0.5) * g.randf_range(2.0, 3.9), o)
		if large > 9.0 and g.randf() < dur * 0.4: _pose("tag", c + l * g.randf_range(-0.42, 0.42) * large + Vector3(0, g.randf_range(1.0, 1.6), 0), n, Vector2(1, 0.5) * g.randf_range(1.4, 2.6), o)
		if g.randf() < dur * 0.6: _pose("affiche", c + l * g.randf_range(-0.40, 0.40) * large + Vector3(0, 1.55, 0), n, Vector2.ONE * g.randf_range(1.5, 2.1), o)
func _dans(w: Dictionary, p: Vector3) -> bool: var q: Vector3 = Basis(Vector3.UP, -w.r) * (p - w.p); return absf(q.x) < w.t.x / 2 + 0.2 and q.z < 0.2 and q.z > -w.t.z - 0.2
func _pose(k: String, p: Vector3, n: Vector3, t: Vector2, o: Dictionary) -> void:
	var h := v.sol(p.x + n.x, p.z + n.z); if h > o.p.y + 0.4: p.y += h - o.p.y
	_decal(k, Transform3D(Basis(Vector3.UP.cross(n), n, Vector3.DOWN), p), Vector3(t.x, 1.3, t.y), 85.0 if k == "fresque" else 55.0, v.blocs[Vector2i((o.id - 1) / 100 % Ville.NX, (o.id - 1) / 100 / Ville.NX)].n)
func _decal(k: String, x: Transform3D, t: Vector3, loin: float, ou: Node3D) -> void:
	var d := Decal.new(); d.texture_albedo = img[k][g.randi() % img[k].size()]; d.size = t; d.cull_mask = 1; d.normal_fade = 0.55; d.upper_fade = 0.05; d.lower_fade = 0.05; d.distance_fade_enabled = true; d.distance_fade_begin = loin; d.distance_fade_length = 25.0
	d.transform = x; ou.add_child(d); nb[k] += 1
## les coups de frein avant les carrefours, les dérapages sur les terre-pleins du port
func _pneus() -> void:
	for r in Ville.NZ: for c in Ville.NX:
		if Ville.vide(c, r) or r == Ville.RIV: continue
		var C := Ville._c(c, r); var port: bool = Ville.PLAN[r][c] == "I"
		for i in 3 if port else 1:
			if g.randf() > 0.62: continue
			var p := C + Vector3(g.randf_range(-24, 24), 0, (31.0 + g.randf_range(-3, 3)) if not port else g.randf_range(-16, 16)); if not port and g.randf() < 0.5: p = C + Vector3(42.0 + g.randf_range(-3, 3), 0, g.randf_range(-16, 16))
			var a := g.randf() * TAU if port else (PI / 2 if absf(p.x - C.x) < 30.0 else 0.0) + g.randf_range(-0.12, 0.12); var T_ := Pli.cadre(p); var e := g.randf_range(6.5, 10.0)
			_decal("pneu", T_ * Transform3D(Basis(Vector3.UP, a), p + Vector3(0, 0.1, 0)), Vector3(e * 0.55, 0.9, e), 60.0, v.blocs[Vector2i(c, r)].n)

## les cours de la zone industrielle : fûts, caisses, pneus, blocs de béton, voitures bâchées. Solides, et posés pareil chez tous les joueurs.
func _ateliers() -> void:
	g.seed = 41; var S := {}; var portes := []
	for o in v.bats: portes.append(o.porte)
	for r in Ville.NZ: for c in Ville.NX:
		if Ville.PLAN[r][c] != "I" or Vector2i(c, r) in Places.PORT: continue
		var C := Ville._c(c, r); var prises: Array = []; var bats: Array = v.bats.filter(func(o): return int(o.id - 1) / 100 == r * Ville.NX + c)
		for i in 26:
			if prises.size() >= 7: break
			var q := C + Vector3(g.randf_range(-31, 31), 0.13, g.randf_range(-20, 20)); var T_ := Pli.cadre(q); var p := T_ * q; var a := T_.basis.get_euler().y + (g.randi() % 4) * PI / 2 + g.randf_range(-0.15, 0.15); var k := g.randi() % 6
			if bats.any(func(o): var w: Vector3 = Basis(Vector3.UP, -o.r) * (p - o.p); return absf(w.x) < o.t.x / 2 + 2.6 and w.z < 7.0 and w.z > -o.t.z - 2.6): continue
			if prises.any(func(w): return w.distance_to(p) < 9.0) or portes.any(func(w): return Vector2(w.x - p.x, w.z - p.z).length() < 7.0) or _pris(p, 3.0): continue
			prises.append(p); var B := Basis(Vector3.UP, a); var L := []
			match k:
				0: for w in [Vector3(-0.35, 0, 0), Vector3(0.35, 0, 0.1), Vector3(0.0, 0, 0.72), Vector3(-0.7, 0, 0.75)]: L.append(["barrel_03", w, g.randf() * TAU])
				1: for w in 14: L.append(["wooden_crate_01", Vector3((w % 5 / 3) * 0.92 - 0.3, w / 5, (w % 5 % 3) * 0.47), g.randf_range(-0.08, 0.08)])
				2: for w in 9: L.append(["old_tyre", Vector3((w / 4) * 0.85, w % 4, 0.1 * (w % 2)), g.randf() * TAU])
				3: for w in 3: L.append(["concrete_road_barrier", Vector3(0, 0, 0), 0.0] if w == 1 else ["concrete_road_barrier", Vector3((w - 1) * 1.7, 0, g.randf_range(-0.25, 0.25)), g.randf_range(-0.12, 0.12)])
				4: L.append(["covered_car", Vector3.ZERO, 0.0])
				_: L.append(["wooden_crate_01", Vector3.ZERO, 0.1]); L.append(["barrel_03", Vector3(1.1, 0, 0.2), 0.0]); L.append(["old_tyre", Vector3(0.9, 0, 1.0), 0.4])
			var bo := AABB(B * (L[0][1] as Vector3), Vector3.ZERO)
			for w in L:
				var m := Maison.mesh(w[0]); var plat: bool = w[0] == "old_tyre"; var h: float = 0.165 if plat else m.get_aabb().size.y; var x := Transform3D(Basis(Vector3.UP, w[2]) * (Basis(Vector3.RIGHT, PI / 2) if plat else Basis.IDENTITY), Vector3(w[1].x, w[1].y * h + (0.09 if plat else 0.0), w[1].z)); if plat: x.origin -= x.basis * Vector3(0, m.get_aabb().size.y / 2, 0); x.origin.y = w[1].y * h + 0.09
				bo = (x * m.get_aabb()) if w == L[0] else bo.merge(x * m.get_aabb()); var cle := [w[0], c / 2, r / 2]; if not S.has(cle): S[cle] = []
				S[cle].append(Transform3D(B, p) * x)
			v.mur(p + B * bo.get_center(), bo.size, a)
	for cle in S:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = Maison.mesh(cle[0]); m.instance_count = S[cle].size(); var o: Vector3 = S[cle][0].origin
		for i in m.instance_count: m.set_instance_transform(i, Transform3D(S[cle][i].basis, S[cle][i].origin - o))
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.position = o; n.visibility_range_end = 260.0; v.add_child(n)
func _pris(p: Vector3, m: float) -> bool:      # un mur (conteneur, poteau) est déjà là
	for dx in [-1, 0, 1]: for dz in [-1, 0, 1]:
		var k := Vector2i(int(floor(p.x / 84.0)) + dx, int(floor(p.z / 84.0)) + dz); if not v._murs.has(k): continue
		for s: CollisionShape3D in v._murs[k].get_children():
			if s.shape is BoxShape3D: var q: Vector3 = s.transform.affine_inverse() * p; if absf(q.x) < s.shape.size.x / 2 + m and absf(q.z) < s.shape.size.z / 2 + m: return true
	return false
