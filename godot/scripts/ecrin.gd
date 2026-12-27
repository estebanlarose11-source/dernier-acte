class_name Ecrin extends RefCounted
## Les grosses pièces des intérieurs de luxe, posées par Logis : aquarium géant, piste de danse, jacuzzi, bar, jardin, petit casino, voiture exposée ; et les murs d'exception derrière la télé.
## Chaque fonction reçoit le logement (l) et le milieu (p). Ce qui bouge s'inscrit dans l.vivants et avance dans « animer ».
static func eau(genre: int, c: Color, remous := 0.0) -> ShaderMaterial:
	var k := "eau%d%s%.1f" % [genre, c.to_html(), remous]
	if not Piece.mats.has(k): var a := ShaderMaterial.new(); a.shader = load("res://shaders/bassin.gdshader"); a.set_shader_parameter("genre", genre); a.set_shader_parameter("teinte", c); a.set_shader_parameter("remous", remous); Piece.mats[k] = a
	return Piece.mats[k]
static func _seul(l: Logis, m: Mesh, mt: Material, p: Vector3, r := 0.0) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mt; i.position = p; i.rotation.y = r; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.add_child(i); return i
static func _spot(l: Logis, p: Vector3, v: Vector3, c: Color, f: float, a := 32.0, ombre := false) -> SpotLight3D: var s := SpotLight3D.new(); s.light_color = c; s.light_energy = f; s.spot_range = p.distance_to(v) + 2.5; s.spot_angle = a; s.shadow_enabled = ombre and Reglages.v.q > 0; l.add_child(s); s.look_at_from_position(l.position + p, l.position + v, Vector3.RIGHT if absf((v - p).normalized().y) > 0.95 else Vector3.UP); return s

static func rond(l: Logis, c: Vector3, r: float, h: float, m: Material) -> void: var x := CylinderMesh.new(); x.top_radius = r; x.bottom_radius = r; x.height = h; x.radial_segments = 48; x.rings = 1; l.b(c, Vector3.ONE * 0.0001, m); (l.lots[m] as SurfaceTool).append_from(x, 0, Transform3D(Basis.IDENTITY, c))
static func poser(l: Logis, m: String, p: Vector3) -> void:
	l.pts.mil = p
	match m:
		"billard": l._billard(p)
		"sport": _sport(l, p)
		"bar": _bar(l, p)
		"statue": _statue(l, p)
		"jungle": _jungle(l, p)
		"jacuzzi": _jacuzzi(l, p)
		"casino": _casino(l, p)
		"piste": _piste(l, p)
		"auto": _auto(l, p)
		"aqua": _aqua(l, p)

static func _sport(l: Logis, p: Vector3) -> void:
	l.b(p + Vector3(0, 0.015, 0), Vector3(2.6, 0.03, 2.8), l.mat("", Color(0.09, 0.09, 0.10), 1, 0.9)); var h := l.H
	l.cyl(p + Vector3(0, 1.25, -0.3), 0.19, 1.1, l.mat("cuir", Color(0.34, 0.07, 0.06), 1.0, 0.5)); l.cyl(p + Vector3(0, (h + 1.8) / 2, -0.3), 0.012, h - 1.8, l._acier()); for y in [0.75, 1.75]: l.cyl(p + Vector3(0, y, -0.3), 0.195, 0.05, l._noir())
	l.mur(p + Vector3(0, 1.2, -0.3), Vector3(0.36, 1.2, 0.36))
	for i in 5:   # les haltères sur leur rack
		var q := p + Vector3(-0.8 + i * 0.4, 0.36, 1.15); var r := 0.07 + i * 0.012; for s in [-0.11, 0.11]: l.cyl(q + Vector3(0, 0, s), r, 0.09, l._noir(), Basis(Vector3.RIGHT, PI / 2))
		l.cyl(q, 0.016, 0.24, l._acier(), Basis(Vector3.RIGHT, PI / 2))
	l.b(p + Vector3(0, 0.24, 1.15), Vector3(2.1, 0.05, 0.36), l._acier()); for s in [-1.0, 1.0]: l.b(p + Vector3(s, 0.12, 1.15), Vector3(0.05, 0.24, 0.36), l._noir())
	l.mur(p + Vector3(0, 0.25, 1.15), Vector3(2.1, 0.5, 0.4))
static func _statue(l: Logis, p: Vector3) -> void:
	var ma := l.mat("marbre_noir", Color(0.95, 0.95, 0.95), 0.6, 0.12); rond(l, p + Vector3(0, 0.06, 0), 1.25, 0.12, ma); rond(l, p + Vector3(0, 0.50, 0), 0.62, 0.76, ma); rond(l, p + Vector3(0, 0.90, 0), 0.72, 0.06, l._or()); rond(l, p + Vector3(0, 0.14, 0), 1.27, 0.03, l._or()); l.mur(p + Vector3(0, 0.6, 0), Vector3(1.2, 1.2, 1.2))
	var s := l.pose("horse_statue_01", p + Vector3(0, 0.93, 0), 0.5, 5.2, false); s.material_override = l.mat("", Color(1.0, 0.70, 0.27), 1.4, 0.26, 0.72)
	for i in 3: var a := i * TAU / 3 + 0.4; _spot(l, p + Vector3(cos(a) * 1.6, l.H - 0.25, sin(a) * 1.6), p + Vector3(0, 1.5, 0), Color(1.0, 0.88, 0.66), 5.0, 26.0, i == 0)
static func _bouteilles(l: Logis, p: Vector3, n: int, long: float) -> void:   # une rangée de bouteilles le long de z
	var C := [Color(0.45, 0.20, 0.05), Color(0.06, 0.22, 0.09), Color(0.72, 0.62, 0.38), Color(0.30, 0.05, 0.06), Color(0.55, 0.70, 0.78), Color(0.10, 0.10, 0.12)]
	for i in n: var q := p + Vector3(0, 0, -long / 2 + long * (i + 0.5) / n); var m := l.mat("", C[(i * 7 + int(p.y * 10)) % 6], 1, 0.08); var h := 0.20 + 0.04 * (i % 3); l.cyl(q + Vector3(0, h / 2, 0), 0.036, h, m); l.cyl(q + Vector3(0, h + 0.05, 0), 0.034, 0.05, m, Basis.IDENTITY, 0.013); l.cyl(q + Vector3(0, h + 0.10, 0), 0.013, 0.08, m); l.cyl(q + Vector3(0, h * 0.48, 0), 0.0368, h * 0.4, l.mat("", Color(0.90, 0.86, 0.74) if i % 2 else Color(0.12, 0.12, 0.13), 1, 0.7))
static func _tabouret(l: Logis, p: Vector3) -> void: l.cyl(p + Vector3(0, 0.76, 0), 0.19, 0.08, l._m("cuir")); l.cyl(p + Vector3(0, 0.70, 0), 0.195, 0.02, l._or()); l.cyl(p + Vector3(0, 0.36, 0), 0.028, 0.70, l._acier()); l.cyl(p + Vector3(0, 0.015, 0), 0.21, 0.03, l._acier())
static func _bar(l: Logis, p: Vector3) -> void:   # le comptoir le long de z, les tabourets à l'ouest, les bouteilles derrière
	l.b(p + Vector3(0, 0.52, 0), Vector3(0.55, 1.04, 2.6), l._m("facade"), true); l.b(p + Vector3(-0.05, 1.07, 0), Vector3(0.75, 0.05, 2.75), l._m("plan")); for i in 7: l.b(p + Vector3(-0.285, 0.55, -1.14 + i * 0.38), Vector3(0.02, 0.86, 0.03), l._or())
	l.b(p + Vector3(-0.29, 0.10, 0), Vector3(0.03, 0.02, 2.5), l.lum(l.teinte_led(0), 3.0)); l.cyl(p + Vector3(-0.42, 0.22, 0), 0.02, 2.5, l._or(), Basis(Vector3.RIGHT, PI / 2)); for z in [-0.85, 0.0, 0.85]: _tabouret(l, p + Vector3(-0.72, 0, z))
	var q := p + Vector3(1.25, 0, 0); l.b(q + Vector3(0.10, 0.95, 0), Vector3(0.06, 1.9, 2.4), l._m("bois"), true); for y in [0.45, 0.95, 1.45]: l.b(q + Vector3(-0.08, y, 0), Vector3(0.30, 0.03, 2.4), l.mat("", Color(0.75, 0.80, 0.84), 1, 0.1, 0.2)); l.b(q + Vector3(0.05, y + 0.03, 0), Vector3(0.02, 0.02, 2.3), l.lum(Color(1.0, 0.76, 0.46), 3.0)); _bouteilles(l, q + Vector3(-0.10, y + 0.015, 0), 17, 2.2)
	l.b(q + Vector3(-0.05, 1.92, 0), Vector3(0.42, 0.05, 2.5), l._or()); l.lampe(q + Vector3(-0.6, 1.6, 0), Color(1.0, 0.78, 0.5), 1.4, 3.4)
	for z in [-0.8, 0.0, 0.8]: var a := p + Vector3(-0.05, minf(l.H - 0.7, 2.25), z); l.cyl(a, 0.13, 0.18, l._or(), Basis.IDENTITY, 0.04); l.cyl(a - Vector3(0, 0.092, 0), 0.10, 0.008, l.lum(Color(1.0, 0.86, 0.62), 5.0)); l.cyl(a + Vector3(0, (l.H - a.y) / 2, 0), 0.006, l.H - a.y, l._noir()); l.lampe(a - Vector3(0, 0.3, 0), Color(1.0, 0.84, 0.60), 0.8, 2.4)
	for z in [-0.35, 0.55]: l.cyl(p + Vector3(-0.15, 1.17, z), 0.035, 0.14, l.mat("", Color(0.86, 0.90, 0.92), 1, 0.05, 0.2), Basis.IDENTITY, 0.042)

# ───── le vert : arbres en pot, mur de feuilles, bassin
static var _pl := {}
static func feuille_mat() -> StandardMaterial3D:
	if not Piece.mats.has("feuille_l"): var a := StandardMaterial3D.new(); a.vertex_color_use_as_albedo = true; a.vertex_color_is_srgb = true; a.cull_mode = BaseMaterial3D.CULL_DISABLED; a.roughness = 0.42; a.backlight_enabled = true; a.backlight = Color(0.10, 0.16, 0.04); Piece.mats.feuille_l = a
	return Piece.mats.feuille_l
## une plante fabriquée, haute d'un mètre : 0 palmier (longues feuilles découpées), 1 monstera (grandes feuilles rondes), 2 figuier (tronc et petites feuilles), 3 touffe pour les murs végétaux
static func plante(t: int) -> ArrayMesh:
	if _pl.has(t): return _pl[t]
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new(); g.seed = 40 + t
	var tri := func(a: Vector3, b: Vector3, c: Vector3, n: Vector3, k: Color, k2: Color) -> void: for q in [[a, k], [b, k2], [c, k2]]: s.set_normal(n); s.set_color(q[1]); s.add_vertex(q[0])
	var limbe := func(o: Vector3, d: Vector3, l: float, w: float, k: Color) -> void:   # une feuille en gouttière qui retombe
		var co := d.cross(Vector3.UP).normalized(); var n := 5; var av := []
		for i in n + 1:
			var u := float(i) / n; var c := o + d * l * u + Vector3.DOWN * l * 0.42 * u * u; var ww := w * sin(PI * clampf(u * 0.86 + 0.12, 0, 1)); var q := [c - co * ww + Vector3.UP * ww * 0.28, c, c + co * ww + Vector3.UP * ww * 0.28]
			if av: var no := (co.cross(d)).normalized() * -1.0; no = no if no.y > 0 else -no; for z in [[av[1], av[0], q[0], -1.0], [av[1], q[0], q[1], -1.0], [av[1], q[1], q[2], 1.0], [av[1], q[2], av[2], 1.0]]: tri.call(z[0], z[1], z[2], (no - co * z[3] * 0.3).normalized(), k.lightened(0.18), k)
			av = q
	var tige := func(a: Vector3, b: Vector3, r: float, k: Color) -> void: var d := (b - a).normalized(); var x := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized() * r; var y := d.cross(x); var P := [x, y, -x, -y]; for i in 4: tri.call(a + P[i], a + P[(i + 1) % 4], b + P[(i + 1) % 4] * 0.7, P[i].normalized(), k, k); tri.call(a + P[i], b + P[(i + 1) % 4] * 0.7, b + P[i] * 0.7, P[i].normalized(), k, k)
	match t:
		0: for i in 15:
			var an := i * 2.4; var h := g.randf_range(0.35, 1.0); var d := Vector3(cos(an), 0, sin(an)); var a := Vector3.ZERO; var k := Color(0.16, 0.36, 0.12).lerp(Color(0.30, 0.52, 0.18), g.randf())
			for j in 12:   # la nervure monte puis retombe, deux folioles à chaque pas
				var u := (j + 1) / 12.0; var b := d * 0.55 * u * u * (1.35 - h * 0.35) + Vector3.UP * h * (u * 1.55 - 0.62 * u * u * u) * 0.92; tige.call(a, b, 0.007 * (1.2 - u), k.darkened(0.2))
				if j > 3: var f := (b - a).normalized(); var co := f.cross(Vector3.UP).normalized(); for z in [-1.0, 1.0]: limbe.call(b, (f * 0.75 + co * z).normalized(), 0.20 * sin(PI * (0.22 + 0.72 * (u - 0.33) / 0.67)) + 0.05, 0.016, k)
				a = b
		1: for i in 17: var an := i * 2.4; var h := 0.30 + 0.62 * i / 16.0; var e := (0.34 - 0.012 * i) * g.randf_range(0.8, 1.2); var p := Vector3(cos(an) * e, h, sin(an) * e); var k := Color(0.10, 0.30, 0.12).lerp(Color(0.20, 0.46, 0.16), g.randf()); tige.call(Vector3(cos(an), 0, sin(an)) * 0.03, p, 0.008, k); limbe.call(p, Vector3(cos(an), 0.35, sin(an)).normalized(), 0.30, 0.115, k)
		2:
			var tr := Color(0.36, 0.28, 0.20); tige.call(Vector3.ZERO, Vector3(0.02, 0.42, 0.01), 0.022, tr)
			for i in 9:
				var an := i * 2.4; var b := Vector3(cos(an) * 0.24, 0.55 + 0.05 * i, sin(an) * 0.24); tige.call(Vector3(0.02, 0.36 + 0.03 * i, 0.01), b, 0.009, tr)
				for j in 11: var o := b.lerp(Vector3(0.02, 0.45 + 0.03 * i, 0.01), g.randf() * 0.6) + Vector3(g.randf() - 0.5, g.randf() - 0.4, g.randf() - 0.5) * 0.14; var a2 := g.randf() * TAU; limbe.call(o, Vector3(cos(a2), 0.25, sin(a2)).normalized(), 0.13, 0.034, Color(0.13, 0.34, 0.13).lerp(Color(0.26, 0.48, 0.18), g.randf()))
		3: for i in 13: var an := i * 2.4; var r := 0.25 + 0.75 * g.randf(); limbe.call(Vector3(cos(an), 0, sin(an)) * 0.03, Vector3(cos(an) * r, 1.0 - r * 0.6, sin(an) * r).normalized(), g.randf_range(0.6, 1.0), g.randf_range(0.10, 0.20), Color(0.12, 0.32, 0.10).lerp(Color(0.34, 0.56, 0.18), g.randf()))
	s.index(); _pl[t] = s.commit(); return _pl[t]
static func arbre(l: Logis, p: Vector3, h := 1.5, t := -1) -> void:   # une plante en pot, haute de h
	var pot := {"cosy": Color(0.88, 0.86, 0.82), "boheme": Color(0.66, 0.34, 0.22), "chic": Color(0.92, 0.90, 0.86), "or": Color(1, 1, 1), "jap": Color(0.20, 0.24, 0.24), "aqua": Color(0.90, 0.93, 0.95)}.get(l.st, Color(0.13, 0.13, 0.14)) as Color; var m: Material = l._or() if l.st == "or" else l.mat("", pot, 1, 0.55)
	l.cyl(p + Vector3(0, 0.22, 0), 0.17, 0.44, m, Basis.IDENTITY, 0.23); l.cyl(p + Vector3(0, 0.435, 0), 0.215, 0.02, l.mat("", Color(0.09, 0.06, 0.045), 1, 1.0)); l.mur(p + Vector3(0, 0.6, 0), Vector3(0.45, 1.2, 0.45)); if t < 0: t = absi(int(p.x * 7.0 + p.z * 5.0)) % 3
	var i := MeshInstance3D.new(); i.mesh = plante(t); i.material_override = feuille_mat(); i.position = p + Vector3(0, 0.42, 0); i.rotation.y = p.x * 3.0; i.scale = Vector3.ONE * maxf(0.6, h - 0.4); l.add_child(i)
static func feuilles(l: Logis, c: Vector3, t: Vector2, r: float) -> void:   # un mur végétal : c son milieu, t sa taille, r vers où il regarde
	var B := Basis(Vector3.UP, r); l.b(c, Vector3(t.x, t.y, 0.06) if absf(sin(r)) < 0.5 else Vector3(0.06, t.y, t.x), l.mat("", Color(0.05, 0.10, 0.05), 1, 1.0))
	var n := int(t.x * t.y * 26.0); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = plante(3); mm.instance_count = n; var g := RandomNumberGenerator.new(); g.seed = 7
	for i in n: var u := B * Vector3((g.randf() - 0.5) * (t.x - 0.1), (g.randf() - 0.5) * (t.y - 0.12), 0.02); mm.set_instance_transform(i, Transform3D((B * Basis(Vector3.RIGHT, g.randf_range(1.0, 1.5)) * Basis(Vector3.UP, g.randf() * TAU)).scaled(Vector3.ONE * g.randf_range(0.18, 0.34)), c + u)); var k := g.randf_range(0.6, 1.15); mm.set_instance_color(i, Color(k * g.randf_range(0.8, 1.1), k, k * g.randf_range(0.7, 0.9)) if g.randf() > 0.07 else Color(1.5, 0.55, 0.7))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = feuille_mat(); l.add_child(m)
	for s in [-0.3, 0.3]: _spot(l, c + B * Vector3(s * t.x, t.y / 2 + 0.05, 1.1), c + B * Vector3(s * t.x, -0.2, 0), Color(1.0, 0.95, 0.82), 4.0, 42.0)
static func _jungle(l: Logis, p: Vector3) -> void:
	var pi_ := l.mat("pierre", Color(0.62, 0.62, 0.58), 0.8, 0.8); var W := 2.6; var Z := 2.2
	for s in [-1.0, 1.0]: l.b(p + Vector3(s * W / 2, 0.20, 0), Vector3(0.24, 0.40, Z + 0.24), pi_, true); l.b(p + Vector3(0, 0.20, s * Z / 2), Vector3(W, 0.40, 0.24), pi_, true)
	l.b(p + Vector3(0, 0.06, 0), Vector3(W, 0.04, Z), l.mat("", Color(0.05, 0.12, 0.12), 1, 0.8)); var q := PlaneMesh.new(); q.size = Vector2(W - 0.2, Z - 0.2); _seul(l, q, eau(0, Color(0.06, 0.34, 0.30)), p + Vector3(0, 0.31, 0)); l.mur(p + Vector3(0, 0.2, 0), Vector3(W, 0.4, Z))
	for r in [[-0.7, -0.6, 0.34], [0.55, -0.75, 0.42], [0.85, 0.35, 0.26], [-0.25, -0.85, 0.28]]: var b := SphereMesh.new(); b.radius = r[2]; b.height = r[2] * 1.3; b.radial_segments = 9; b.rings = 5; _seul(l, b, pi_, p + Vector3(r[0], 0.30, r[1]), r[0] * 3.0)
	for r in [[-0.35, 0.45], [0.30, 0.62], [0.10, 0.10]]: l.cyl(p + Vector3(r[0], 0.325, r[1]), 0.17, 0.008, l.mat("", Color(0.12, 0.34, 0.12), 1, 0.6)); l.cyl(p + Vector3(r[0], 0.345, r[1]), 0.02, 0.04, l.mat("", Color(0.95, 0.55, 0.70), 1, 0.6), Basis.IDENTITY, 0.06)
	arbre(l, p + Vector3(-W / 2 - 0.05, 0, -Z / 2 - 0.45), 2.4, 0); arbre(l, p + Vector3(W / 2 - 0.1, 0, -Z / 2 - 0.45), 2.7, 0); arbre(l, p + Vector3(W / 2 + 0.35, 0, 0.7), 1.5, 1); arbre(l, p + Vector3(-W / 2 - 0.4, 0, 0.5), 1.7, 2); l.lampe(p + Vector3(0, 1.2, 0), Color(0.45, 0.95, 0.80), 0.8, 3.5); _spot(l, p + Vector3(0.4, l.H - 0.2, 0.3), p, Color(1.0, 0.94, 0.80), 5.0, 40.0, true)
	poissons(l, p + Vector3(0, 0.24, 0), Vector3(W * 0.38, 0.03, Z * 0.34), 7, 1.6, [Color(0.95, 0.40, 0.12, 0.0), Color(0.95, 0.92, 0.88, 0.0), Color(0.95, 0.35, 0.08, 1.0)])
static var _pm: ArrayMesh
static func poissons(l: Logis, c: Vector3, t: Vector3, n: int, e: float, C: Array) -> void:
	if _pm == null:   # un corps en fuseau, deux nageoires, une queue
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P := [[0.060, 0.002, 0.002], [0.045, 0.014, 0.006], [0.015, 0.024, 0.009], [-0.020, 0.018, 0.006], [-0.045, 0.006, 0.002]]
		for i in P.size() - 1:
			for k in 6:
				var a0 := k * TAU / 6; var a1 := (k + 1) * TAU / 6; var f := func(u: Array, a: float) -> Vector3: return Vector3(u[0], sin(a) * u[1], cos(a) * u[2])
				var q := [f.call(P[i], a0), f.call(P[i], a1), f.call(P[i + 1], a1), f.call(P[i + 1], a0)]; var no := Vector3(0, sin((a0 + a1) / 2) * 0.4, cos((a0 + a1) / 2)).normalized(); for z in [0, 1, 2, 0, 2, 3]: s.set_normal(no); s.add_vertex(q[z])
		for q in [[Vector3(-0.043, 0, 0), Vector3(-0.082, 0.026, 0), Vector3(-0.070, 0, 0)], [Vector3(-0.043, 0, 0), Vector3(-0.070, 0, 0), Vector3(-0.082, -0.026, 0)], [Vector3(0.020, 0.022, 0), Vector3(-0.020, 0.040, 0), Vector3(-0.026, 0.015, 0)]]: for v in q: s.set_normal(Vector3.BACK); s.add_vertex(v)
		_pm = s.commit()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = _pm; mm.instance_count = n; mm.custom_aabb = AABB(-t - Vector3.ONE * 0.2, t * 2 + Vector3.ONE * 0.4); var g := RandomNumberGenerator.new(); g.seed = 11
	for i in n: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * e * g.randf_range(0.7, 1.5)), Vector3.ZERO)); mm.set_instance_color(i, C[i % C.size()]); mm.set_instance_custom_data(i, Color(g.randf(), g.randf(), g.randf(), g.randf()))
	var a := ShaderMaterial.new(); a.shader = load("res://shaders/poisson.gdshader"); a.set_shader_parameter("cuve", t); var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = a; m.position = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.add_child(m)
static func _aqua(l: Logis, p: Vector3) -> void:   # en travers de la pièce, on en fait le tour
	var T := Vector3(4.0 if l.W > 13 else 2.6, 1.55, 0.80); var bas := 0.55; var c := p + Vector3(0, bas + T.y / 2, 0); var no := l._m("bois"); l.b(p + Vector3(0, bas / 2, 0), Vector3(T.x + 0.12, bas, T.z + 0.12), no, true); l.b(p + Vector3(0, bas + T.y + 0.08, 0), Vector3(T.x + 0.12, 0.16, T.z + 0.12), no); l.mur(c, T)
	for s in [-1.0, 1.0]: for q in [-1.0, 1.0]: l.b(c + Vector3(s * T.x / 2, 0, q * T.z / 2), Vector3(0.03, T.y, 0.03), l._or())
	l.b(p + Vector3(0, bas + 0.05, 0), Vector3(T.x - 0.04, 0.10, T.z - 0.04), l.mat("", Color(0.86, 0.76, 0.56), 1, 1.0)); l.b(p + Vector3(0, bas + T.y - 0.01, 0), Vector3(T.x - 0.1, 0.02, T.z * 0.5), l.lum(Color(0.70, 0.92, 1.0), 5.0))
	var g := RandomNumberGenerator.new(); g.seed = 5; var CO := [Color(0.95, 0.36, 0.30), Color(0.96, 0.62, 0.20), Color(0.70, 0.30, 0.75), Color(0.95, 0.55, 0.65), Color(0.35, 0.75, 0.55)]; var y0 := bas + 0.09
	for i in int(T.x * 6.0):   # coraux, rochers, algues
		var q := p + Vector3((g.randf() - 0.5) * (T.x - 0.4), y0, (g.randf() - 0.5) * (T.z - 0.35)); var k: Color = CO[g.randi() % 5]
		match i % 4:
			0: var b := SphereMesh.new(); b.radius = g.randf_range(0.10, 0.22); b.height = b.radius * 1.5; b.radial_segments = 10; b.rings = 6; _seul(l, b, l.mat("pierre", Color(0.42, 0.44, 0.48), 1.6, 0.9), q, g.randf() * 6.0)
			1: for j in 7: var a := j * 0.9; l.cyl(q + Vector3(cos(a) * 0.05, 0.10 + 0.02 * (j % 3), sin(a) * 0.05), 0.016, 0.20 + 0.05 * (j % 3), l.mat("", k, 1, 0.8), Basis(Vector3(sin(a), 0, -cos(a)).normalized(), 0.35), 0.010)
			2: for j in 5: l.cyl(q + Vector3((j - 2) * 0.03, 0.22 + 0.05 * (j % 2), 0.02 * (j % 3)), 0.012, 0.46 + 0.12 * (j % 3), l.mat("", Color(0.15, 0.50, 0.24), 1, 0.7), Basis(Vector3.BACK, 0.10 * (j - 2)), 0.003)
			3: l.cyl(q + Vector3(0, 0.05, 0), 0.05, 0.12, l.mat("", k.darkened(0.2), 1, 0.8), Basis.IDENTITY, 0.12)
	poissons(l, c, Vector3(T.x * 0.44, T.y * 0.34, T.z * 0.30), 46 if l.W > 13 else 28, 1.5, [Color(1.0, 0.42, 0.06, 1.0), Color(0.12, 0.40, 0.95, 0.0), Color(1.0, 0.85, 0.12, 0.0), Color(0.90, 0.92, 0.95, 1.0), Color(0.75, 0.20, 0.60, 0.0)])
	for i in 2:   # deux grandes raies tranquilles
		poissons(l, c + Vector3(0, -0.2 + 0.4 * i, 0), Vector3(T.x * 0.40, 0.12, T.z * 0.22), 1, 4.6, [Color(0.30, 0.36, 0.44, 0.0), Color(0.85, 0.55, 0.25, 1.0)].slice(i, i + 1))
	var bo := BoxMesh.new(); bo.size = Vector3(T.x, T.y, T.z); var v := _seul(l, bo, eau(1, Color(0.10, 0.52, 0.85)), c); v.sorting_offset = -1.0
	for s in [-1.0, 1.0]: l.lampe(c + Vector3(0, 0, s * 1.3), Color(0.35, 0.75, 1.0), 1.8, 5.0); l.lampe(c + Vector3(T.x * 0.25 * s, 0.4, 0), Color(0.80, 0.95, 1.0), 1.2, 1.8)
	if l.st == "aqua": var pl := PlaneMesh.new(); pl.size = Vector2(l.W - 1.0, l.L * 0.6); var x := _seul(l, pl, eau(2, Color(0.35, 0.80, 1.0)), Vector3(0, l.H - 0.012, p.z)); x.rotation.x = PI   # l'eau danse au plafond
static func _jacuzzi(l: Logis, p: Vector3) -> void:
	var bo := l.mat("bois", Color(0.62, 0.44, 0.30), 0.7, 0.6); for i in 11: l.b(p + Vector3(-1.45 + i * 0.29, 0.11, 0), Vector3(0.275, 0.22, 3.2), bo); l.mur(p + Vector3(0, 0.05, 0), Vector3(3.2, 0.22, 3.2))
	for i in 28: var a := i * TAU / 28; l.b(p + Vector3(cos(a) * 1.16, 0.52, sin(a) * 1.16), Vector3(0.10, 0.64, 0.275), l.mat("", Color(0.93, 0.93, 0.92), 1, 0.2), false, -a); l.b(p + Vector3(cos(a) * 1.16, 0.85, sin(a) * 1.16), Vector3(0.22, 0.05, 0.29), l._or() if l.st in ["or", "noir", "chic"] else l.mat("", Color(0.96, 0.96, 0.96), 1, 0.15), false, -a)
	var d := CylinderMesh.new(); d.top_radius = 1.10; d.bottom_radius = 1.10; d.height = 0.02; _seul(l, d, eau(0, Color(0.10, 0.55, 0.75), 1.0), p + Vector3(0, 0.74, 0)); l.lampe(p + Vector3(0, 1.1, 0), Color(0.35, 0.80, 1.0), 1.6, 4.0)
	for i in 8: var a := i * TAU / 8 + 0.2; l.mur(p + Vector3(cos(a) * 1.16, 0.5, sin(a) * 1.16), Vector3(0.2, 0.8, 0.95), -a)
	l.b(p + Vector3(1.36, 0.30, 1.30), Vector3(0.40, 0.16, 0.30), l.mat("", Color(0.92, 0.90, 0.86), 1, 1.0)); _seau(l, p + Vector3(-1.36, 0.22, 1.30)); l.pts.bain = p + Vector3(0, 0, 0.55); l.pts.bain_bord = p + Vector3(0, 0, 1.95)
static func _seau(l: Logis, p: Vector3) -> void: l.cyl(p + Vector3(0, 0.12, 0), 0.10, 0.24, l._acier(), Basis.IDENTITY, 0.13); l.cyl(p + Vector3(0.02, 0.26, 0), 0.036, 0.30, l.mat("", Color(0.05, 0.18, 0.08), 1, 0.1), Basis(Vector3.BACK, 0.25), 0.016); l.cyl(p + Vector3(-0.02, 0.40, 0), 0.018, 0.09, l._or(), Basis(Vector3.BACK, 0.25))

# ───── la nuit : piste, platines, lasers
static func _piste(l: Logis, p: Vector3) -> void:
	var a := ShaderMaterial.new(); a.shader = load("res://shaders/led.gdshader"); var c0 := l.teinte_led(0); var c1 := l.teinte_led(1); a.set_shader_parameter("ca", c0); a.set_shader_parameter("cb", c1); a.set_shader_parameter("grille", Vector2(6, 6)); a.set_shader_parameter("force", 2.4)
	l.b(p + Vector3(0, 0.03, 0), Vector3(3.5, 0.06, 3.5), l._noir()); var q := PlaneMesh.new(); q.size = Vector2(3.3, 3.3); _seul(l, q, a, p + Vector3(0, 0.064, 0)); l.mur(p + Vector3(0, 0.03, 0), Vector3(3.5, 0.06, 3.5))
	var z := p + Vector3(0, 0, -2.25); l.b(z + Vector3(0, 0.50, 0), Vector3(2.0, 1.0, 0.62), l._noir(), true); l.b(z + Vector3(0, 0.55, 0.32), Vector3(1.8, 0.03, 0.02), l.lum(c0, 4.0)); l.b(z + Vector3(0, 0.35, 0.32), Vector3(1.8, 0.03, 0.02), l.lum(c1, 4.0))
	for s in [-1.0, 1.0]: l.b(z + Vector3(s * 0.52, 1.03, 0), Vector3(0.50, 0.06, 0.42), l.mat("", Color(0.22, 0.22, 0.25), 1, 0.3, 0.6)); l.cyl(z + Vector3(s * 0.52, 1.075, 0), 0.16, 0.03, l.lum(c0 if s < 0 else c1, 2.2)); l.cyl(z + Vector3(s * 0.52, 1.095, 0), 0.12, 0.02, l._noir())
	l.b(z + Vector3(0, 1.04, 0), Vector3(0.40, 0.08, 0.42), l.mat("", Color(0.16, 0.16, 0.18), 1, 0.3, 0.5)); for i in 5: l.b(z + Vector3(-0.14 + i * 0.07, 1.09, 0.06), Vector3(0.02, 0.02, 0.05), l.lum([Color(0.2, 1, 0.4), Color(1, 0.7, 0.2)][i % 2], 3.0))
	for s in [-1.0, 1.0]:   # deux colonnes d'enceintes
		var e := z + Vector3(s * 1.45, 0, 0.05); l.b(e + Vector3(0, 0.80, 0), Vector3(0.62, 1.6, 0.55), l._noir(), true); for y in [0.42, 1.05]: l.cyl(e + Vector3(0, y, 0.285), 0.23, 0.02, l.mat("", Color(0.16, 0.16, 0.175), 1, 0.55, 0.3), Basis(Vector3.RIGHT, PI / 2)); l.cyl(e + Vector3(0, y, 0.30), 0.09, 0.05, l.mat("", Color(0.34, 0.34, 0.37), 1, 0.35, 0.5), Basis(Vector3.RIGHT, PI / 2), 0.03)
		l.cyl(e + Vector3(0, 1.42, 0.285), 0.07, 0.02, l._acier(), Basis(Vector3.RIGHT, PI / 2))
	var h := l.H - 0.55 if l.H < 4 else 3.4; var bm := SphereMesh.new(); bm.radius = 0.24; bm.height = 0.48; bm.radial_segments = 20; bm.rings = 11; var mi := StandardMaterial3D.new(); mi.albedo_color = Color(0.95, 0.95, 1.0); mi.metallic = 1.0; mi.roughness = 0.12; mi.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL; mi.emission_enabled = true; mi.emission = Color(0.35, 0.32, 0.45); var bo := _seul(l, _facettes(), mi, p + Vector3(0, h, 0)); l.cyl(p + Vector3(0, (h + l.H) / 2 + 0.1, 0), 0.008, l.H - h - 0.2, l._acier())
	l.vivants.append(["boule", bo])
	for i in 6: var s := SpotLight3D.new(); s.light_energy = 8.0; s.spot_range = 7; s.spot_angle = 14; s.position = p + Vector3((i % 3 - 1) * 1.5, h + 0.25, -1.3 if i < 3 else 1.3); l.add_child(s); var fa := MeshInstance3D.new(); var co := CylinderMesh.new(); co.top_radius = 0.04; co.bottom_radius = 0.75; co.height = 3.2; co.radial_segments = 18; co.rings = 1; co.cap_top = false; co.cap_bottom = false; fa.mesh = co; var am := ShaderMaterial.new(); am.shader = Club._faisceau(); fa.material_override = am; fa.rotation.x = PI / 2; fa.position.z = -1.6; s.add_child(fa); l.vivants.append(["spot", s, i, [c0, c1]])
	l.vivants.append(["temps", l.lampe(p + Vector3(0, 1.0, 0), c0, 2.0, 5.0), [c0, c1]]); l.pts.danse = p; l.pts.platines = z + Vector3(0, 0, -0.75)
static var _fac: ArrayMesh
static func _facettes() -> ArrayMesh:   # la boule : mille petits miroirs plats
	if _fac: return _fac
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 12:
		var n := maxi(5, int(26 * sin((j + 0.5) * PI / 12)))
		for i in n:
			var f := func(u: float, w: float) -> Vector3: return Vector3(sin(w) * cos(u), cos(w), sin(w) * sin(u)) * 0.24
			var u0 := i * TAU / n; var u1 := (i + 0.93) * TAU / n; var w0 := j * PI / 12; var w1 := (j + 0.93) * PI / 12; var q := [f.call(u0, w0), f.call(u1, w0), f.call(u1, w1), f.call(u0, w1)]; var no: Vector3 = f.call((u0 + u1) / 2, (w0 + w1) / 2).normalized()
			for z in [0, 1, 2, 0, 2, 3]: s.set_normal(no); s.add_vertex(q[z])
	_fac = s.commit(); return _fac
static func animer(l: Logis, t: float) -> void:
	var m := t * 2.0; var tap := exp(-fposmod(m, 1.0) * 3.4)
	for v in l.vivants:
		match v[0]:
			"boule": v[1].rotation.y = t * 0.5
			"temps": RenderingServer.global_shader_parameter_set("club_temps", fposmod(m, 4096.0)); v[1].light_color = (v[2][int(m / 2.0) % 2] as Color).lerp(Color.WHITE, 0.2); v[1].light_energy = 1.2 + 1.8 * tap
			"spot": var s: SpotLight3D = v[1]; var i: int = v[2]; s.rotation = Vector3(-PI / 2 + sin(m * 0.3 + i * 1.7) * 0.6, cos(m * 0.19 + i) * 1.4, 0); s.light_color = v[3][(i + int(m / 8.0)) % 2]; s.light_energy = 9.0 * (0.4 + tap); (s.get_child(0) as MeshInstance3D).set_instance_shader_parameter("teinte", Color(s.light_color, 0.35 + 0.5 * tap))
			"tourne": v[1].rotation.y = v[2] + t * 0.12

# ───── le petit casino et la voiture
static func _casino(l: Logis, p: Vector3) -> void:
	var K := ["zeus", "hydre"] if Machines.M.has("zeus") and Machines.M.has("hydre") else [Machines.M.keys()[0], Machines.M.keys()[3]]; l.b(p + Vector3(0, 0.012, 0.2), Vector3(3.3, 0.02, 3.8), l.mat("tapis", Color(1.0, 0.9, 0.9), 0.4, 1.0))
	for i in 2: borne(l, K[i], p + Vector3(-0.62 + i * 1.24, 0, -1.35), 0.0)
	var q := p + Vector3(0, 0, 1.15); var ve := l.mat("", Color(0.04, 0.30, 0.16), 1, 1.0); rond(l, q + Vector3(0, 0.74, 0), 0.80, 0.06, l._m("bois")); rond(l, q + Vector3(0, 0.775, 0), 0.70, 0.02, ve); l.cyl(q + Vector3(0, 0.36, 0), 0.10, 0.70, l._or()); l.cyl(q + Vector3(0, 0.03, 0), 0.42, 0.06, l._m("bois")); l.mur(q + Vector3(0, 0.4, 0), Vector3(1.2, 0.8, 1.2))
	for i in 4:
		var a := i * TAU / 4 + PI / 4; l.pose("dining_chair_02", q + Vector3(cos(a) * 1.12, 0, sin(a) * 1.12), -a - PI / 2, 1, false)
		for j in 3: for n in 4 + (i + j) % 4: l.cyl(q + Vector3(cos(a + (j - 1) * 0.12) * 0.50, 0.789 + n * 0.0085, sin(a + (j - 1) * 0.12) * 0.50), 0.0215, 0.0072, Casino.jeton_mat([1, 2, 4, 3][(i + j) % 4]))
		for j in 2: l.b(q + Vector3(cos(a + 0.34 + j * 0.10) * 0.44, 0.787 + j * 0.001, sin(a + 0.34 + j * 0.10) * 0.44), Vector3(0.063, 0.001, 0.088), l.mat("", Color(0.75, 0.10, 0.12) if j else Color(0.95, 0.94, 0.90), 1, 0.5), false, -a + j * 0.2)
	var o := q + Vector3(0, minf(l.H - 0.6, 2.2), 0); l.cyl(o, 0.34, 0.20, l.mat("", Color(0.03, 0.22, 0.12), 1, 0.3), Basis.IDENTITY, 0.12); l.cyl(o - Vector3(0, 0.10, 0), 0.345, 0.012, l._or()); l.cyl(o - Vector3(0, 0.104, 0), 0.30, 0.008, l.lum(Color(1.0, 0.88, 0.66), 5.0)); l.cyl(o + Vector3(0, (l.H - o.y) / 2, 0), 0.01, l.H - o.y, l._or()); l.lampe(o - Vector3(0, 0.35, 0), Color(1.0, 0.86, 0.62), 1.8, 3.4)
## une machine à sous comme celles du Casino du Lac ; on y joue vraiment (Jetons)
static func borne(l: Logis, k: String, p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var X := Transform3D(B, p); var co := Color(Machines.M[k].co); var or_m := l._or(); var li := l.lum(co, 2.6); _seul(l, Casino._borne(), l.mat("", Color(0.055, 0.05, 0.06), 1, 0.22, 0.5), p, r).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; l.mur(p + Vector3(0, 1.25, 0), Vector3(0.84, 2.5, 0.72), r)
	var pl := func(c: Vector3, t: Vector3, m: Material, inc := 0.0) -> void: var x := BoxMesh.new(); x.size = t; l.b(Vector3.ZERO, Vector3.ONE * 0.0001, m); (l.lots[m] as SurfaceTool).append_from(x, 0, X * Transform3D(Basis(Vector3.RIGHT, inc), c))
	for s in [-1.0, 1.0]: pl.call(Vector3(s * 0.405, 1.99, 0.176), Vector3(0.022, 0.84, 0.014), li); pl.call(Vector3(s * 0.405, 1.215, 0.135), Vector3(0.022, 0.62, 0.014), li, -0.095); pl.call(Vector3(s * 0.405, 0.32, 0.268), Vector3(0.022, 0.56, 0.014), li)
	for q in [[Vector3(0, 0.77, 0.424), Vector3(0.84, 0.05, 0.012)], [Vector3(0, 1.55, 0.14), Vector3(0.84, 0.035, 0.08)], [Vector3(0, 0.34, 0.268), Vector3(0.62, 0.42, 0.01)], [Vector3(0, 0.03, 0.27), Vector3(0.84, 0.06, 0.02)]]: pl.call(q[0], q[1], or_m)
	pl.call(Vector3(0, 0.34, 0.274), Vector3(0.58, 0.38, 0.012), l.mat("boiserie", Color(0.45, 0.28, 0.20), 0.6, 0.35)); for i in 5: pl.call(Vector3(-0.30 + i * 0.105, 0.852, 0.31), Vector3(0.078, 0.022, 0.05), l.lum([Color(1.0, 0.9, 0.7), Color(1.0, 0.35, 0.25), Color(1.0, 0.75, 0.2)][i % 3], 1.2), 0.367)
	var af := QuadMesh.new(); af.size = Vector2(0.75, 0.80); var a := StandardMaterial3D.new(); a.albedo_color = Color.BLACK; a.emission_enabled = true; a.emission = Color.BLACK; a.emission_texture = Casino.image(k + "_aff"); a.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; a.emission_energy_multiplier = 1.25; a.uv1_scale = Vector3(1, 0.80, 1); a.uv1_offset = Vector3(0, 0.04, 0); a.roughness = 0.2
	_seul(l, af, a, Vector3.ZERO).transform = X * Transform3D(Basis.IDENTITY, Vector3(0, 1.99, 0.178)); var q2 := QuadMesh.new(); q2.size = Vector2(0.76, 0.57); var ec := _seul(l, q2, Casino.ecran_mat(k), Vector3.ZERO); ec.transform = X * Transform3D(Basis(Vector3.RIGHT, -0.095), Vector3(0, 1.215, 0.139)); ec.set_instance_shader_parameter("ph", l.jeux.size() * 1.7)
	var t := X * Vector3(0, 0, 0.98); l.cyl(t + Vector3(0, 0.62, 0), 0.20, 0.09, l._m("cuir"), Basis.IDENTITY, 0.19); l.cyl(t + Vector3(0, 0.31, 0), 0.03, 0.60, l._acier()); l.cyl(t + Vector3(0, 0.015, 0), 0.22, 0.03, l._acier())
	l.jeux.append({"t": "sous", "k": k, "p": t, "r": r, "c": X * Vector3(0, 1.215, 0.139), "f": B * Vector3(0, 0, 1), "ecran": ec, "pris": false})
static func _auto(l: Logis, p: Vector3) -> void:   # un plateau tournant, des projecteurs, et la voiture la plus chère du garage
	var q := {}; for x in Empire.V().get("garage", []): if Auto.CAT.has(x.get("m", "")) and not x.get("four", false) and (q.is_empty() or Auto.CAT[x.m][1] > Auto.CAT[q.m][1]): q = x
	var r := 2.45; rond(l, p + Vector3(0, 0.06, 0), r, 0.12, l.mat("", Color(0.07, 0.07, 0.08), 1, 0.18)); rond(l, p + Vector3(0, 0.125, 0), r - 0.10, 0.02, l.mat("", Color(0.16, 0.165, 0.18), 1, 0.12, 0.3))
	for i in 48: var a := i * TAU / 48; l.b(p + Vector3(cos(a) * (r + 0.01), 0.07, sin(a) * (r + 0.01)), Vector3(0.02, 0.03, TAU * r / 48), l.lum(l.teinte_led(0), 4.0), false, -a)
	l.mur(p + Vector3(0, 0.06, 0), Vector3(4.2, 0.13, 4.2)); var n := Node3D.new(); l.add_child(n); n.position = p + Vector3(0, 0.135, 0)
	if q: var a := Auto.de(q); a.etat = maxf(a.etat, 0.95); n.add_child(a); a.poser(Vector3.ZERO, 0.0); a.set_physics_process(false); a.collision_layer = 0
	else: var c := l.pose("covered_car", Vector3.ZERO, 0, 1, false); l.remove_child(c); n.add_child(c)
	l.vivants.append(["tourne", n, 0.45]); l.mur(p + Vector3(0, 0.7, 0), Vector3(2.0, 1.4, 4.4), 0.45); n.rotation.y = 0.45; l.pts.auto = p
	for i in 4: var a := i * TAU / 4 + 0.6; _spot(l, p + Vector3(cos(a) * 2.2, l.H - 0.15, sin(a) * 2.2), p + Vector3(0, 0.5, 0), Color(1.0, 0.97, 0.92), 6.5, 38.0, i == 0)

# ───── le mur derrière la télé : S.fond ; x : la face du mur ouest, z : son milieu, lo : sa longueur
static func fond(l: Logis, f: String, x: float, z: float, lo: float) -> void:
	var H := l.H; var m := minf(H, 3.4)
	match f:
		"lattes":
			l.b(Vector3(x + 0.012, m / 2, z), Vector3(0.02, m, lo), l._noir()); var n := int(lo / 0.09); for i in n: l.b(Vector3(x + 0.035, m / 2, z - lo / 2 + lo * (i + 0.5) / n), Vector3(0.04, m, 0.05), l._m("bois"))
		"marbre", "or":
			var ma: Material = l.mat("marbre_noir" if f == "marbre" and l.st != "aqua" else "marbre", Color(0.95, 0.95, 0.95) if f == "marbre" else Color(1.0, 0.95, 0.86), 0.45, 0.1); l.b(Vector3(x + 0.03, m / 2, z), Vector3(0.05, m, lo), ma); for s in [-1.0, -0.33, 0.33, 1.0]: l.b(Vector3(x + 0.058, m / 2, z + s * lo / 2 * 0.98), Vector3(0.012, m, 0.03), l._or())
			for s in [-1.0, 1.0]: l.b(Vector3(x + 0.07, m / 2, z + s * (lo / 2 + 0.01)), Vector3(0.02, m, 0.02), l.lum(Color(l.S.lum), 3.0))
		"neon":
			var a := l.teinte_led(0); var c := l.teinte_led(1); for i in 5: var w := lo / 5; for j in 3: var pl := Vector3(x + 0.03, 0.55 + j * 0.72, z - lo / 2 + w * (i + 0.5)); l.b(pl, Vector3(0.05, 0.70, w - 0.02), l.mat("cuir", Color(0.13, 0.13, 0.17), 1.2, 0.6))
			for q in [[a, -0.36], [c, 0.36]]: for s in [-1.0, 1.0]: var tr := Basis(Vector3.RIGHT, s * 0.6); l.cyl(Vector3(x + 0.10, 1.45 + s * 0.42, z + q[1] * lo * 1.15), 0.014, 0.95, l.lum(q[0], 6.0), tr)
			l.lampe(Vector3(x + 0.7, 1.5, z - lo * 0.4), a, 1.8, 4.0); l.lampe(Vector3(x + 0.7, 1.5, z + lo * 0.4), c, 1.8, 4.0)
		"papier":
			var pa := l.lum(Color(1.0, 0.92, 0.76), 0.55); var n := maxi(2, int(lo / 0.95)); for i in n: var w := lo / n; var c := Vector3(x + 0.03, 1.15, z - lo / 2 + w * (i + 0.5)); l.b(c, Vector3(0.02, 2.2, w - 0.04), pa); for u in 4: l.b(c + Vector3(0.015, 0, (u - 1.5) * w / 3 * 0.98), Vector3(0.02, 2.2, 0.018), l._m("bois")); l.b(c + Vector3(0.015, (u - 1.5) * 0.72, 0), Vector3(0.02, 0.018, w), l._m("bois"))
			l.lampe(Vector3(x + 0.6, 1.4, z), Color(1.0, 0.88, 0.68), 0.9, 3.4)
		"etageres":
			for s in [-1.0, 1.0]: for y in [0.9, 1.45, 2.0]: var c := Vector3(x + 0.16, y, z + s * (lo / 2 - 0.45)); l.b(c, Vector3(0.28, 0.035, 0.85), l._m("bois")); for u in [-0.38, 0.38]: l.b(c + Vector3(-0.02, 0.27, u), Vector3(0.03, 0.55, 0.03), l._noir()); l.b(c + Vector3(0, 0.11, -0.12), Vector3(0.16, 0.20, 0.34), l.mat("livres", Color.WHITE, 1.4, 0.8)); l.cyl(c + Vector3(0, 0.08, 0.26), 0.05, 0.13, l.mat("", [Color(0.7, 0.35, 0.2), Color(0.25, 0.35, 0.4)][int(y * 10) % 2], 1, 0.6), Basis.IDENTITY, 0.03)
		"miroirs":
			for s in [-1.0, 1.0]: var c := Vector3(x + 0.03, 1.45, z + s * (lo / 2 - 0.35)); l.b(c, Vector3(0.03, 1.9, 0.62), l._or()); l.b(c + Vector3(0.012, 0, 0), Vector3(0.02, 1.78, 0.50), l.mat("", Color(0.80, 0.80, 0.80), 1, 0.04, 1.0)); l.cyl(c + Vector3(0.10, 0.45, -s * 0.52), 0.05, 0.16, l.lum(Color(1.0, 0.82, 0.56), 3.0), Basis.IDENTITY, 0.08); l.lampe(c + Vector3(0.35, 0.5, -s * 0.52), Color(1.0, 0.80, 0.54), 0.7, 2.4)
		"vegetal": feuilles(l, Vector3(x + 0.05, minf(m, 2.7) / 2 + 0.05, z), Vector2(lo, minf(m, 2.7)), PI / 2)
## moulures et cimaises
static func moulures(l: Logis) -> void:
	var a := l._or(); var bl := l.mat("", Color(0.94, 0.92, 0.86), 1, 0.5)
	for s in [-1.0, 1.0]: l.b(Vector3(s * (l.W / 2 - 0.11), l.H - 0.07, 0), Vector3(0.12, 0.14, l.L), bl); l.b(Vector3(s * (l.W / 2 - 0.075), l.H - 0.17, 0), Vector3(0.03, 0.025, l.L), a); l.b(Vector3(s * (l.W / 2 - 0.075), 0.95, 0), Vector3(0.035, 0.05, l.L), bl)
	for s in [-1.0, 1.0]: l.b(Vector3(0, l.H - 0.07, s * (l.L / 2 - 0.11)), Vector3(l.W, 0.14, 0.12), bl); l.b(Vector3(0, l.H - 0.17, s * (l.L / 2 - 0.075)), Vector3(l.W, 0.025, 0.03), a)
## les bandes de lumière, en haut des murs
static func bandes(l: Logis) -> void:
	for s in [-1.0, 1.0]: var c := l.teinte_led(0 if s < 0 else 1); l.b(Vector3(s * (l.W / 2 - 0.10), l.H - 0.10, 0), Vector3(0.03, 0.03, l.L - 0.3), l.lum(c, 4.5)); for z in [-0.28, 0.22]: l.lampe(Vector3(s * (l.W / 2 - 0.5), l.H - 0.45, l.L * z), c, 1.3, 5.0)

# ───── les meubles des intérieurs choisis : dans leurs matières à eux
static func armoire(l: Logis, p: Vector3) -> Vector3:   # contre le mur ouest ; renvoie son milieu
	var c := p + Vector3(0.32, 0, 0); var h := minf(l.H - 0.25, 2.25); l.b(c + Vector3(0, h / 2, 0), Vector3(0.60, h, 1.60), l._m("facade"), true)
	for i in 3: l.b(c + Vector3(0.305, h / 2 + 0.02, -0.53 + i * 0.53), Vector3(0.018, h - 0.10, 0.51), l._m("bois") if i != 1 else l.mat("", Color(0.78, 0.80, 0.82), 1, 0.05, 1.0)); l.b(c + Vector3(0.33, h / 2, -0.32 + i * 0.53 if i < 2 else 0.33), Vector3(0.02, 0.30, 0.02), l._or())
	return c
static func meuble_tele(l: Logis, p: Vector3, lo: float) -> void:
	var c := p + Vector3(0.26, 0, 0); l.b(c + Vector3(0, 0.38, 0), Vector3(0.44, 0.34, lo), l._m("bois"), true); l.b(c + Vector3(0, 0.56, 0), Vector3(0.46, 0.025, lo + 0.03), l._m("plan")); var n := maxi(2, roundi(lo / 0.6)); for i in n: l.b(c + Vector3(0.222, 0.38, -lo / 2 + lo * (i + 0.5) / n), Vector3(0.014, 0.30, lo / n - 0.015), l._m("facade"))
	for s in [-1.0, 1.0]: l.b(c + Vector3(0, 0.10, s * (lo / 2 - 0.12)), Vector3(0.38, 0.21, 0.04), l._or())
	if l.S.has("led"): l.b(c + Vector3(0.10, 0.195, 0), Vector3(0.02, 0.015, lo - 0.1), l.lum(l.teinte_led(1), 4.0))
	for i in 4: l.b(c + Vector3(0, 0.59 + i * 0.03, lo * 0.34), Vector3(0.22 - i * 0.01, 0.028, 0.30 - i * 0.02), l.mat("", [Color(0.7, 0.3, 0.2), Color(0.85, 0.82, 0.74), Color(0.2, 0.3, 0.4), Color(0.15, 0.15, 0.16)][i], 1, 0.7), false, 0.1 * i)
static func table(l: Logis, p: Vector3) -> void:   # la grande table, sa longueur le long de z
	l.b(p + Vector3(0, 0.745, 0), Vector3(1.0, 0.05, 2.3), l._m("plan")); for s in [-0.75, 0.75]: l.b(p + Vector3(0, 0.36, s), Vector3(0.56, 0.72, 0.07), l._or()); l.b(p + Vector3(0, 0.02, s), Vector3(0.80, 0.04, 0.16), l._or())
	l.mur(p + Vector3(0, 0.4, 0), Vector3(1.0, 0.8, 2.3)); l.cyl(p + Vector3(0, 0.80, 0.1), 0.17, 0.06, l._m("facade"), Basis.IDENTITY, 0.24); for i in 5: var b := SphereMesh.new(); b.radius = 0.042; b.height = 0.08; b.radial_segments = 12; b.rings = 6; _seul(l, b, l.mat("", [Color(0.75, 0.12, 0.08), Color(0.90, 0.55, 0.10), Color(0.45, 0.62, 0.15)][i % 3], 1, 0.35), p + Vector3(cos(i * 1.3) * 0.09, 0.86, 0.1 + sin(i * 1.3) * 0.09))
