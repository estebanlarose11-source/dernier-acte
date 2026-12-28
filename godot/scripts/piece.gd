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
static func mat(t: String, c := Color.WHITE, e := 0.5, r := 0.85, m := 0.0) -> StandardMaterial3D:
	var k := "%s%s%.2f%.2f%.2f" % [t, c.to_html(), e, r, m]; if mats.has(k): return mats[k]
	var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = r; a.metallic = m
	if t:
		a.albedo_texture = load("res://assets/tex/%s.webp" % t); a.uv1_triplanar = true; a.uv1_world_triplanar = true; a.uv1_scale = Vector3.ONE * e; var tn := t.trim_suffix("_clair"); if ResourceLoader.exists("res://assets/tex/%s_n.webp" % tn): a.normal_enabled = true; a.normal_texture = load("res://assets/tex/%s_n.webp" % tn); a.normal_scale = 0.7
	mats[k] = a; return a
static func lum(c: Color, f := 2.0) -> StandardMaterial3D:
	var k := "L%s%.1f" % [c.to_html(), f]
	if not mats.has(k): var a := StandardMaterial3D.new(); a.albedo_color = c; a.emission_enabled = true; a.emission = c; a.emission_energy_multiplier = f; mats[k] = a
	return mats[k]
## un bloc (centre, taille) ; plein : on s'y cogne
func b(c: Vector3, t: Vector3, m: Material, plein := false, r := 0.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := BoxMesh.new(); x.size = t; (lots[m] as SurfaceTool).append_from(x, 0, Transform3D(Basis(Vector3.UP, r), c)); if plein: mur(c, t, r)
func cyl(c: Vector3, ray: float, h: float, m: Material, bas := Basis.IDENTITY, haut := -1.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := CylinderMesh.new(); x.bottom_radius = ray; x.top_radius = ray if haut < 0 else haut; x.height = h; x.radial_segments = 14; x.rings = 1; (lots[m] as SurfaceTool).append_from(x, 0, Transform3D(bas, c))
func mur(c: Vector3, t: Vector3, r := 0.0) -> CollisionShape3D: var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = t; s.shape = x; s.transform = Transform3D(Basis(Vector3.UP, r), c); corps.add_child(s); return s
func finir() -> void:
	for m in lots: var i := MeshInstance3D.new(); i.mesh = lots[m].commit(); i.material_override = m; add_child(i)
	lots.clear()
static var _toiles := {}
func _toile(m: MeshInstance3D, i: int) -> void:
	if not _toiles.has(i): var x := StandardMaterial3D.new(); x.albedo_texture = load("res://assets/tex/tableaux.webp"); x.uv1_scale = Vector3(0.242, 0.492, 1); x.uv1_offset = Vector3(i % 4 / 4.0 + 0.004, i / 4 / 2.0 + 0.004, 0); x.roughness = 0.5; _toiles[i] = x
	var a := m.mesh.get_aabb(); var q := MeshInstance3D.new(); var s := QuadMesh.new(); s.size = Vector2(a.size.x * 0.80, a.size.y * 0.72); q.mesh = s; q.material_override = _toiles[i]; q.position = a.get_center(); q.position.z = a.end.z + 0.003; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(q)
func pose(n: String, p: Vector3, r := 0.0, e := 1.0, plein := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = Dehors.MES[n] if Dehors.MES.has(n) else (Materiel.mesh(n.substr(2)) if n.begins_with("m:") else Maison.mesh(n)); i.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p); add_child(i)
	if n == "hanging_picture_frame_01": _toile(i, absi(int(p.x * 7.0 + p.z * 13.0)) % 8)   # le cadre du modèle est vide
	if plein: var a := i.mesh.get_aabb(); mur(p + Basis(Vector3.UP, r) * a.get_center() * e, a.size * e * Vector3(0.94, 1, 0.94), r)
	return i
func lampe(p: Vector3, c := Color(1, 0.84, 0.64), f := 1.6, ray := 6.0, ombre := false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = f; l.omni_range = ray; l.omni_attenuation = 1.1; l.shadow_enabled = ombre and Reglages.v.q > 0; l.light_specular = 0.4; l.distance_fade_enabled = true; l.distance_fade_begin = 28; l.distance_fade_length = 6; add_child(l); return l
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
## un objet des braquages (assets/decor/<fichier>.glb), posé dans un intérieur fabriqué
static var _objets := {}
static func bibelot(f: String, n: String) -> Mesh:
	if not _objets.has(f):
		_objets[f] = {}; var s: Node = load("res://assets/decor/%s.glb" % f).instantiate(); for c in s.find_children("*", "MeshInstance3D", true, false): _objets[f][str(c.name)] = (c as MeshInstance3D).mesh
		s.free()
	return _objets[f].get(n)
func poser(f: String, n: String, p: Vector3, r := 0.0, e := 1.0, bas := Basis.IDENTITY) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = Piece.bibelot(f, n); m.transform = Transform3D((Basis(Vector3.UP, r) * bas).scaled(Vector3.ONE * e), p); add_child(m); return m
func sonde(c: Vector3, t: Vector3, a: Color, f := 0.4) -> void: var r := ReflectionProbe.new(); r.size = t; r.position = c; r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = a; r.ambient_color_energy = f; add_child(r)
