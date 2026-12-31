class_name Piece extends Node3D
## Base des intérieurs construits par le jeu (maisons, prison) : murs, sols, meubles, lampes. Tout ce qui a la même matière part en un seul dessin.
var o := Vector3.ZERO            # coin du monde où se trouve cet intérieur
var g := RandomNumberGenerator.new()
var corps := StaticBody3D.new()
var lots := {}
var env := Environment.new()
var butins: Array = []           # {p, n, obj, cash, dur, bruit, type, noeud}
var solf: Callable
static var mats := {}

func _init() -> void:
	corps.collision_layer = 1; corps.collision_mask = 0; add_child(corps); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.02, 0.025, 0.04); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.86, 0.84, 0.92); env.ambient_light_energy = 0.38; env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.2; env.tonemap_white = 8.0; env.ssao_enabled = Reglages.q().ssao > 0; env.ssao_intensity = 2.6; env.ssao_radius = 0.9
	env.glow_enabled = true; env.glow_intensity = 0.4; env.glow_hdr_threshold = 1.3
const BRUT := ["banche", "sol_use", "contreplaque", "rouille", "tole_relief", "brique_usee", "caoutchouc", "peinture_usee"]   # matières complètes, avec leur brillance (tools/art/textures_fosse.py)
static func mat(t: String, c := Color.WHITE, e := 0.5, r := 0.85, m := 0.0) -> StandardMaterial3D:
	var k := "%s%s%.2f%.2f%.2f" % [t, c.to_html(), e, r, m]; if mats.has(k): return mats[k]
	var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = r; a.metallic = m
	if t:
		e *= {"brique": 1.9, "brique_claire": 1.7, "cuir": 1.6}.get(t, 1.0)   # la vraie taille d’une brique, d’un grain de cuir
		a.albedo_texture = load("res://assets/tex/%s.webp" % t); a.uv1_triplanar = true; a.uv1_world_triplanar = true; a.uv1_scale = Vector3.ONE * e; var tn := t if ResourceLoader.exists("res://assets/tex/%s_n.webp" % t) else t.trim_suffix("_clair"); if ResourceLoader.exists("res://assets/tex/%s_n.webp" % tn): a.normal_enabled = true; a.normal_texture = load("res://assets/tex/%s_n.webp" % tn); a.normal_scale = 0.7
		if not t in BRUT and m < 0.5 and ResourceLoader.exists("res://assets/tex/%s_r.webp" % t): a.roughness = minf(1.0, r * 1.12); a.roughness_texture = load("res://assets/tex/%s_r.webp" % t); a.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		if t in BRUT: a.normal_scale = 1.0; a.roughness_texture = load("res://assets/tex/%s_r.webp" % t); a.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	elif c.a >= 1.0:   # une couleur unie a quand même un grain : traces sur la laque, peau d'orange sur la peinture, brossage sur le métal
		var n := "fin_metal" if m > 0.5 else ("fin_lisse" if r < 0.42 else "fin_mat"); a.albedo_texture = load("res://assets/tex/%s.webp" % n); a.uv1_triplanar = true; a.uv1_world_triplanar = true; a.uv1_scale = Vector3.ONE * (0.9 if m <= 0.5 else 1.4)
		a.normal_enabled = true; a.normal_texture = load("res://assets/tex/%s_n.webp" % n); a.normal_scale = 0.16 if m > 0.5 else 0.3; a.roughness_texture = load("res://assets/tex/%s_r.webp" % n); a.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; a.roughness = minf(1.0, r * (1.25 if n == "fin_mat" else 1.5))
	mats[k] = a; return a
static func lum(c: Color, f := 2.0) -> StandardMaterial3D:
	var k := "L%s%.1f" % [c.to_html(), f]
	if not mats.has(k): var a := StandardMaterial3D.new(); a.albedo_color = c; a.emission_enabled = true; a.emission = c; a.emission_energy_multiplier = f; mats[k] = a
	return mats[k]
## un bloc aux arêtes adoucies : la lumière accroche les bords comme sur un vrai meuble. Autant de sommets qu'un cube.
static var _blocs := {}
static func _tri(I: PackedInt32Array, V: PackedVector3Array, a: int, c: int, d: int) -> void:   # tourne le triangle vers l'extérieur
	var n := (V[c] - V[a]).cross(V[d] - V[a]); if n.dot(V[a] + V[c] + V[d]) > 0: var z := c; c = d; d = z
	I.append(a); I.append(c); I.append(d)
## une image gardée en mémoire : sans ça, elle est relue sur le disque à chaque fois qu'on entre quelque part
static var _tx := {}
static func img(n: String) -> Texture2D:
	if not _tx.has(n): _tx[n] = load("res://assets/tex/%s.webp" % n)
	return _tx[n]
static func bloc(t: Vector3) -> Mesh:
	t = t.abs(); var k := Vector3i((t * 1000.0).round()); if _blocs.has(k): return _blocs[k]
	var mi := minf(t.x, minf(t.y, t.z)); var ma := maxf(t.x, maxf(t.y, t.z)); if mi < 0.012 or t.x * t.y * t.z > 12.0 or ma > 9.0 and mi < 0.25: var x := BoxMesh.new(); x.size = t; _blocs[k] = x; return x
	var e := clampf(mi * 0.14, 0.0015, 0.022); var h := t / 2; var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for c in 8:
		var s := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
		for a in 3: var p := h - Vector3.ONE * e; p[a] = h[a]; var n := Vector3.ZERO; n[a] = s[a]; V.append(p * s); N.append(n); U.append(Vector2(p[(a + 1) % 3] * s[(a + 1) % 3], p[(a + 2) % 3] * s[(a + 2) % 3]) + Vector2(0.5, 0.5))
	for a in 3:
		var u := 1 << ((a + 1) % 3); var w := 1 << ((a + 2) % 3); var z := 1 << a
		for f in [0, z]: _tri(I, V, f * 3 + a, (f | u) * 3 + a, (f | w) * 3 + a); _tri(I, V, (f | u) * 3 + a, (f | u | w) * 3 + a, (f | w) * 3 + a)
		var b1 := (a + 1) % 3; var b2 := (a + 2) % 3   # les quatre arêtes le long de a
		for q in [0, u, w, u | w]: _tri(I, V, q * 3 + b1, q * 3 + b2, (q | z) * 3 + b1); _tri(I, V, q * 3 + b2, (q | z) * 3 + b2, (q | z) * 3 + b1)
	for c in 8: _tri(I, V, c * 3, c * 3 + 1, c * 3 + 2)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); _blocs[k] = r; return r
## un cylindre bien rond, au bord cassé
static func rond(r0: float, r1: float, h: float) -> Mesh:
	var k := Vector3i((Vector3(r0, r1, h) * 1000.0).round()) + Vector3i(100000, 0, 0); if _blocs.has(k): return _blocs[k]
	var R := maxf(r0, r1); var n := 10 if R < 0.025 else (18 if R < 0.12 else (28 if R < 0.5 else 48)); var e := clampf(minf(R, h) * 0.16, 0.0, 0.018); if R < 0.02 or h < 0.012: e = 0.0
	var P := [[r0 - e, -h / 2, -1.0]]; if e > 0: P.append([r0, -h / 2 + e, 0.0]); P.append([r1, h / 2 - e, 0.0])
	else: P.append([r0, -h / 2, 0.0]); P.append([r1, h / 2, 0.0])
	P.append([r1 - e, h / 2, 1.0]); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var pe := (r0 - r1) / maxf(h, 0.001)
	for q in P: for i in n + 1: var a := i * TAU / n; var d := Vector3(cos(a), 0, sin(a)); V.append(d * q[0] + Vector3.UP * q[1]); N.append(Vector3.UP * q[2] if q[2] else (d + Vector3.UP * pe).normalized()); U.append(Vector2(float(i) / n, q[1]))
	for j in 3: if e > 0 or j == 1: for i in n: var a := j * (n + 1) + i; var c := a + n + 1; I.append_array([a, a + 1, c, a + 1, c + 1, c])
	for q in [[0, -1.0], [3 * (n + 1), 1.0]]: for i in range(1, n - 1): I.append_array([q[0], q[0] + i + 1, q[0] + i] if q[1] < 0 else [q[0], q[0] + i, q[0] + i + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); _blocs[k] = r; return r
## un bloc (centre, taille) ; plein : on s'y cogne
func b(c: Vector3, t: Vector3, m: Material, plein := false, r := 0.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := bloc(t); (lots[m] as SurfaceTool).append_from(x, 0, Transform3D(Basis(Vector3.UP, r), c)); if plein: mur(c, t, r)
## ce qui est mou : matelas, couverture, oreiller, coussin. Bords ronds, tissu un peu bombé et froissé (pli, en mètres). Même appel que b().
func mou(c: Vector3, t: Vector3, m: Material, r := 0.0, pli := 0.012) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	(lots[m] as SurfaceTool).append_from(coussin(t, pli), 0, Transform3D(Basis(Vector3.UP, r), c))
static var _mous := {}
static func coussin(t: Vector3, pli := 0.012, Q := 14) -> Mesh:
	t = t.abs(); var k := "%.3f/%.3f/%.3f/%.4f/%d" % [t.x, t.y, t.z, pli, Q]; if _mous.has(k): return _mous[k]
	var h := t / 2; var e := minf(h.x, minf(h.y, h.z)) * 0.92; var dd := h - Vector3.ONE * e; var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for f in 6:
		var ax := f / 2; var sg := 1.0 if f % 2 else -1.0; var n := Vector3.ZERO; n[ax] = sg; var u := Vector3.ZERO; u[(ax + 1) % 3] = 1.0; var v := n.cross(u); var i0 := V.size()
		for j in Q + 1:
			for i in Q + 1:
				var a := sin((i / float(Q) - 0.5) * PI) * 0.35 + (i / float(Q) * 2.0 - 1.0) * 0.65; var b2 := sin((j / float(Q) - 0.5) * PI) * 0.35 + (j / float(Q) * 2.0 - 1.0) * 0.65; var p := (n + u * a + v * b2) * h; var c0 := p.clamp(-dd, dd); var d := (p - c0); d = d.normalized() if d.length() > 0.0001 else n
				var q := c0 + d * e; var w := Vector2(q.x * 7.0 + q.y * 3.0 + t.x * 5.0, q.z * 6.0 - q.y * 4.0 + t.z * 3.0); var o := pli * (sin(w.x + 1.7 * sin(w.y * 0.8)) + 0.6 * sin(w.y * 1.9 + 1.3 * sin(w.x * 1.3)))
				var gx := pli * 7.0 * cos(w.x + 1.7 * sin(w.y * 0.8)); var gz := pli * 0.6 * 11.4 * cos(w.y * 1.9 + 1.3 * sin(w.x * 1.3)); var bo := 1.0 - 0.10 * (absf(q.x / h.x) ** 4 + absf(q.z / h.z) ** 4) if t.y < 0.4 else 1.0
				var g := Vector3(gx, 0, gz); g -= d * g.dot(d); V.append(Vector3(q.x, q.y * bo, q.z) + d * o * 0.6); N.append((d - g).normalized()); U.append(Vector2(q.x + q.y, q.z + q.y))
		for j in Q: for i in Q: var a := i0 + j * (Q + 1) + i; I.append_array([a, a + 1, a + Q + 1, a + 1, a + Q + 2, a + Q + 1])
	if (V[I[1]] - V[I[0]]).cross(V[I[2]] - V[I[0]]).dot(N[I[0]]) > 0.0: for i in range(0, I.size(), 3): var z := I[i + 1]; I[i + 1] = I[i + 2]; I[i + 2] = z
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var x := ArrayMesh.new(); x.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); _mous[k] = x; return x
func cyl(c: Vector3, ray: float, h: float, m: Material, bas := Basis.IDENTITY, haut := -1.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := rond(ray, ray if haut < 0 else haut, h); (lots[m] as SurfaceTool).append_from(x, 0, Transform3D(bas, c))
func mur(c: Vector3, t: Vector3, r := 0.0) -> CollisionShape3D: var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = t; s.shape = x; s.transform = Transform3D(Basis(Vector3.UP, r), c); corps.add_child(s); return s
## un vrai tapis posé au sol : k = 0 persan, 1 moderne
static func carpette(ou: Node3D, p: Vector3, t: Vector2, k := 0, c := Color.WHITE) -> void:
	var long := t.x < t.y; var g := t if not long else Vector2(t.y, t.x); var m := StandardMaterial3D.new(); m.albedo_texture = img("carpette%d" % k); m.albedo_color = c; m.roughness = 1.0; m.metallic_specular = 0.1; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var x := minf(1.0, g.x / g.y / 1.5); var y := minf(1.0, 1.5 / (g.x / g.y)); if k == 0: x = 1.0; y = 1.0   # le moderne se recoupe, le persan garde ses bordures
	m.uv1_scale = Vector3(x, y, 1); var q := BoxMesh.new(); q.size = Vector3(g.x + 0.02, 0.014, g.y + 0.02); var bd := StandardMaterial3D.new(); bd.albedo_color = Color(0.20, 0.13, 0.10) if k == 0 else Color(0.62, 0.59, 0.54) * c; bd.roughness = 1.0; q.material = bd
	var f := QuadMesh.new(); f.size = g; f.orientation = PlaneMesh.FACE_Y; f.material = m; for i in 2: var n := MeshInstance3D.new(); n.mesh = [q, f][i]; n.position = p + Vector3(0, 0.007 + i * 0.0085, 0); n.rotation.y = PI / 2 if long else 0.0; n.layers = 2; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ou.add_child(n)
var semis := {}                 # petits objets en nombre : nom -> [places], dessinés d'un coup
func semer_tout() -> void:
	for n in semis: Materiel.semer(self, n, semis[n], 1)
	semis.clear()
## une rangée de vraies bouteilles, toutes différentes
func boule(c: Vector3, ray: float, m: Material) -> void: var s := SphereMesh.new(); s.radius = ray; s.height = ray * 2; s.radial_segments = 24; s.rings = 12; _forme(s, Transform3D(Basis.IDENTITY, c), m)
## un anneau debout (penche = PI / 2), couché sinon
func anneau(c: Vector3, dedans: float, dehors: float, m: Material, penche := 0.0) -> void: var t := TorusMesh.new(); t.inner_radius = dedans; t.outer_radius = dehors; t.rings = 20; t.ring_segments = 8; _forme(t, Transform3D(Basis(Vector3.RIGHT, penche), c), m)
func _forme(q: Mesh, t: Transform3D, m: Material) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	(lots[m] as SurfaceTool).append_from(q, 0, t)
func flacons(a: Vector3, d: Vector3, n: int) -> void:
	for i in n:
		var j := (i * 7 + int(absf(a.y) * 31.0)) % 12; var k0 := "bout%d" % j if j < 10 else ("champagne" if j == 10 else "verre_v")
		semis[k0] = semis.get(k0, []) + [Transform3D(Basis(Vector3.UP, atan2(d.z, -d.x) + 0.12 * ((i * 5) % 3 - 1)), a + d * i)]
func finir() -> void:
	semer_tout()
	for m in lots: var i := MeshInstance3D.new(); i.mesh = lots[m].commit(); i.material_override = m; add_child(i)
	lots.clear()
static var _toiles := {}
func _toile(m: MeshInstance3D, i: int) -> void:
	if not _toiles.has(i): var x := StandardMaterial3D.new(); x.albedo_texture = load("res://assets/tex/tableaux.webp"); x.uv1_scale = Vector3(0.242, 0.492, 1); x.uv1_offset = Vector3(i % 4 / 4.0 + 0.004, i / 4 / 2.0 + 0.004, 0); x.roughness = 0.5; _toiles[i] = x
	var a := m.mesh.get_aabb(); var q := MeshInstance3D.new(); var s := QuadMesh.new(); s.size = Vector2(a.size.x * 0.80, a.size.y * 0.72); q.mesh = s; q.material_override = _toiles[i]; q.position = a.get_center(); q.position.z = a.end.z + 0.003; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(q)
## un pneu couché à plat (le modèle est debout) : k = son rang dans la pile
static func a_plat(p: Vector3, k := 0, r := 0.0, e := 1.0) -> Transform3D: var B := Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * e); return Transform3D(B, p + Vector3(0, (0.082 + k * 0.164) * e, 0) - B * Vector3(0, 0.3, 0))
func pneu(p: Vector3, k := 0, r := 0.0, e := 1.0) -> void: var i := pose("old_tyre", p, 0.0, e, false); i.transform = a_plat(p, k, r, e)
static var noter := false   # l'essai --percent veut savoir quel objet est où
func pose(n: String, p: Vector3, r := 0.0, e := 1.0, plein := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = Dehors.MES[n] if Dehors.MES.has(n) else (Materiel.mesh(n.substr(2)) if n.begins_with("m:") else Maison.mesh(n)); i.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p); add_child(i)
	if noter: i.set_meta("objet", n)
	if n == "hanging_picture_frame_01": _toile(i, absi(int(p.x * 7.0 + p.z * 13.0)) % 8)   # le cadre du modèle est vide
	if plein: var a := i.mesh.get_aabb(); mur(p + Basis(Vector3.UP, r) * a.get_center() * e, a.size * e * Vector3(0.94, 1, 0.94), r)
	return i
func lampe(p: Vector3, c := Color(1, 0.84, 0.64), f := 1.6, ray := 6.0, ombre := false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = f; l.omni_range = ray; l.omni_attenuation = 1.1; l.shadow_enabled = ombre and Reglages.v.q > 0; l.light_specular = 0.4; l.distance_fade_enabled = true; l.distance_fade_begin = 28; l.distance_fade_length = 6; add_child(l); return l
## les boules sur un billard : le triangle, la blanche de l'autre côté, une queue posée
func boules(p: Vector3) -> void:
	var C := [Color(0.90, 0.72, 0.08), Color(0.08, 0.18, 0.60), Color(0.75, 0.06, 0.05), Color(0.30, 0.10, 0.42), Color(0.90, 0.36, 0.05), Color(0.05, 0.36, 0.16), Color(0.42, 0.06, 0.07), Color(0.04, 0.04, 0.05), Color(0.92, 0.90, 0.84)]; var B := []
	for i in 5: for j in i + 1: B.append(Vector3((j - i / 2.0) * 0.062, 0, -0.45 - i * 0.054))
	B.append(Vector3(0.12, 0, 0.62))
	for i in B.size():
		var m := MeshInstance3D.new(); var x := SphereMesh.new(); x.radius = 0.03; x.height = 0.06; x.radial_segments = 16; x.rings = 8; m.mesh = x; m.material_override = mat("", C[8] if i == B.size() - 1 else C[i % 8], 1, 0.08); m.position = p + B[i]; m.visibility_range_end = 22.0; add_child(m)
	cyl(p + Vector3(-0.28, 0.0, 0.35), 0.013, 1.42, mat("bois", Color(0.75, 0.55, 0.34), 1.0, 0.3), Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, PI / 2), 0.006)
## un plafonnier : couronne de laiton, dôme de verre opale
func plafonnier(p: Vector3, ray := 0.19) -> void:
	var la := mat("", Color(0.62, 0.48, 0.26), 1, 0.3, 0.9); cyl(p - Vector3(0, 0.015, 0), ray, 0.03, la); cyl(p - Vector3(0, 0.055, 0), ray * 0.80, 0.05, lum(Color(1, 0.86, 0.66), 1.1), Basis.IDENTITY, ray * 0.93); cyl(p - Vector3(0, 0.095, 0), ray * 0.42, 0.03, lum(Color(1, 0.86, 0.66), 1.1), Basis.IDENTITY, ray * 0.80); cyl(p - Vector3(0, 0.118, 0), 0.008, 0.02, la)
## une applique : platine, bras courbé et abat-jour en tissu ; d : vers la pièce
func applique(p: Vector3, d: Vector3) -> void:
	var la := mat("", Color(0.62, 0.48, 0.26), 1, 0.3, 0.9); var r := atan2(d.x, d.z); b(p, Vector3(0.07, 0.17, 0.02), la, false, r); cyl(p + d * 0.05 - Vector3(0, 0.03, 0), 0.007, 0.10, la, Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, PI / 2)); cyl(p + d * 0.10 + Vector3(0, 0.02, 0), 0.007, 0.10, la)
	cyl(p + d * 0.10 + Vector3(0, 0.13, 0), 0.075, 0.15, lum(Color(0.98, 0.76, 0.50), 0.85), Basis.IDENTITY, 0.052); for y in [0.053, 0.207]: cyl(p + d * 0.10 + Vector3(0, y, 0), 0.077 if y < 0.1 else 0.054, 0.007, la)
func texte(p: Vector3, r: float, t: String, h: float, c := Color(0.1, 0.1, 0.12)) -> void:
	var l := Label3D.new(); l.text = t; l.font = Hud.T2; l.font_size = 96; l.pixel_size = h / 96.0; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation.y = r; l.double_sided = false; l.shaded = true; add_child(l)
## un mur droit entre deux points, percé d'ouvertures [position le long, largeur, hauteur, bas]
func cloison(a: Vector2, z: Vector2, y: float, h: float, m: Material, trous := [], ep := 0.12) -> void:
	var d := z - a; var L := d.length(); d /= L; var r := atan2(d.x, d.y); trous.sort_custom(func(u, w): return u[0] < w[0]); var s := 0.0
	var bl := func(u: float, w: float, y0: float, y1: float): if w - u > 0.01 and y1 - y0 > 0.01: var c := a + d * (u + w) / 2; b(Vector3(c.x, y + (y0 + y1) / 2, c.y), Vector3(ep, y1 - y0, w - u), m, true, r)
	for t in trous:
		bl.call(s, t[0] - t[1] / 2, 0.0, h); bl.call(t[0] - t[1] / 2, t[0] + t[1] / 2, t[2], h)
		if t.size() > 3: bl.call(t[0] - t[1] / 2, t[0] + t[1] / 2, 0.0, t[3])
		s = t[0] + t[1] / 2
	bl.call(s, L, 0.0, h)
## la porte (ou les deux battants, au-delà de 1,3 m) d'une ouverture d'une cloison, avec son cadre
func huis(a: Vector2, z: Vector2, x: float, w: float, h: float, c: Color, t := "bois", lisse := false, ep := 0.12) -> void:
	var d := (z - a).normalized(); var q := a + d * x; var r := atan2(-d.y, d.x); var B := Basis(Vector3.UP, r); var o := Vector3(q.x, 0, q.y); var m := mat(t, c.darkened(0.12), 0.7, 0.45)
	for k in [-1.0, 1.0]: b(o + B * Vector3(k * (w / 2 - 0.025), h / 2, 0), Vector3(0.05, h, ep + 0.05), m, false, r)
	b(o + B * Vector3(0, h - 0.025, 0), Vector3(w - 0.1, 0.05, ep + 0.05), m, false, r); var l := w - 0.1
	if w <= 1.32: Porte.poser(self, o, r, l, h - 0.05, c, t, false, lisse)
	else: for k in [-1.0, 1.0]: Porte.poser(self, o + B * Vector3(k * l / 4, 0, 0), r, l / 2, h - 0.05, c, t, k > 0.0, lisse)
## un objet des braquages (assets/decor/<fichier>.glb), posé dans un intérieur fabriqué
static var _objets := {}
static func bibelot(f: String, n: String) -> Mesh:
	if not _objets.has(f):
		_objets[f] = {}; var s: Node = load("res://assets/decor/%s.glb" % f).instantiate(); for c in s.find_children("*", "MeshInstance3D", true, false): _objets[f][str(c.name)] = (c as MeshInstance3D).mesh
		s.free()
	return _objets[f].get(n)
func poser(f: String, n: String, p: Vector3, r := 0.0, e := 1.0, bas := Basis.IDENTITY) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Piece.bibelot(f, n); m.transform = Transform3D((Basis(Vector3.UP, r) * bas).scaled(Vector3.ONE * e), p); add_child(m); if noter: m.set_meta("objet", n)
	return m
func sonde(c: Vector3, t: Vector3, a: Color, f := 0.4) -> void: var r := ReflectionProbe.new(); r.size = t; r.position = c; r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = a; r.ambient_color_energy = f; add_child(r)
# ───── velours : la matière et le rideau aux vrais plis
func _velouter(m: StandardMaterial3D, c: Color) -> void:
	var d := Gradient.new(); d.offsets = PackedFloat32Array([0.0, 0.45, 0.85, 1.0]); d.colors = PackedColorArray([c.darkened(0.88), c.darkened(0.55), c.lightened(0.02), c.lightened(0.16)]); var x := GradientTexture2D.new(); x.gradient = d; x.width = 128; x.height = 4
	m.albedo_color = Color.WHITE; m.albedo_texture = x; m.uv1_triplanar = false; m.uv1_world_triplanar = false; m.uv1_scale = Vector3.ONE; m.normal_enabled = false; m.roughness_texture = null; m.roughness = 0.85; m.metallic_specular = 0.2; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.texture_repeat = false
## un rideau de velours aux vrais plis
func _drape(c: Vector3, l: float, h: float, r: float, m: Material) -> void:
	b(c, Vector3.ONE * 0.0001, m); var n := int(l / 0.045); var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array()
	for i in n + 1:
		var x := (float(i) / n - 0.5) * l; var z := sin(x * 15.0) * 0.055 + sin(x * 6.1 + 1.0) * 0.025; var pe := cos(x * 15.0) * 0.825 + cos(x * 6.1 + 1.0) * 0.15
		for y in [-0.5, 0.5]: V.append(Vector3(x, y * h, z)); N.append(Vector3(-pe, 0, 1).normalized()); U.append(Vector2(0.5 + z / 0.17, y))
		if i < n: var a := i * 2; I.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	(lots[m] as SurfaceTool).append_from(me, 0, Transform3D(Basis(Vector3.UP, r), c))
