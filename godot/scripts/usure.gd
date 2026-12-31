class_name Usure extends Node3D
## La vie laissée sur la ville : tags, vieilles réclames peintes, affiches déchirées, traces de pneus. Images dessinées par tools/art/usure.py. Rien que pour l'œil, aucune règle ici.
const CALMES := ["villa1", "cott", "eglise", "couvent", "palais", "galerie", "tour2", "gare1", "halle", "abribus"]   # là, personne n'écrit
var v: Ville; var g := RandomNumberGenerator.new(); var img := {}; var nb := {"tag": 0, "fresque": 0, "affiche": 0, "pneu": 0}
func _init(ville: Ville) -> void: v = ville; name = "Usure"
func _ready() -> void:
	var t0 := Time.get_ticks_msec(); g.seed = 77; if DisplayServer.get_name() == "headless" and not OS.get_cmdline_args().has("--campagne") and not OS.get_cmdline_user_args().has("--usure"): return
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
