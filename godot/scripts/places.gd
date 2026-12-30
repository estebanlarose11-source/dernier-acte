class_name Places extends RefCounted
## Les grands morceaux de ville faits à la main : le port (quai, grues, cargo, conteneurs), le terrain de basket et le skatepark, la cour de la fourrière.
## Rien que des formes ; ce qu'on y fait est dans Sorties.
const PORT := [Vector2i(2, 11), Vector2i(3, 11), Vector2i(4, 11), Vector2i(5, 11)]
const JEUX := Vector2i(12, 8)
## des boîtes et des cylindres rangés par matière : un seul objet à dessiner
class Lot:
	var s := {}
	func _st(m: Material) -> SurfaceTool:
		if not s.has(m): var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); s[m] = t
		return s[m]
	func b(c: Vector3, t: Vector3, m: Material, B := Basis.IDENTITY) -> void: var x := BoxMesh.new(); x.size = t; _st(m).append_from(x, 0, Transform3D(B, c))
	func cyl(c: Vector3, r: float, h: float, m: Material, B := Basis.IDENTITY, haut := -1.0, n := 14) -> void: var x := CylinderMesh.new(); x.bottom_radius = r; x.top_radius = r if haut < 0 else haut; x.height = h; x.radial_segments = n; x.rings = 1; _st(m).append_from(x, 0, Transform3D(B, c))
	func barre(a: Vector3, z: Vector3, e: float, m: Material) -> void:   # une poutre d'un point à un autre
		var d := z - a; var u := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT; b((a + z) / 2, Vector3(e, e, d.length()), m, Basis.looking_at(d, u))
	func plaque(P: Array, m: Material) -> void:   # un polygone (points dans l'ordre), deux faces
		var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var n: Vector3 = (P[1] - P[0]).cross(P[2] - P[0]).normalized(); var ix := 0
		for i in range(1, P.size() - 1):
			for q in [[P[0], P[i + 1], P[i], n], [P[0], P[i], P[i + 1], -n]]:
				for k in 3: t.set_normal(q[3]); t.set_uv(Vector2(q[k].x, q[k].z + q[k].y) * 0.5); t.set_tangent(Plane(1, 0, 0, 1)); t.add_vertex(q[k]); t.add_index(ix); ix += 1
		_st(m).append_from(t.commit(), 0, Transform3D.IDENTITY)
	func mesh() -> ArrayMesh:
		var r: ArrayMesh = null
		for m in s: r = s[m].commit(r); r.surface_set_material(r.get_surface_count() - 1, m)
		return r
static var _cache := {}
static func pose(v: Ville, m: Mesh, p: Vector3, r := 0.0, loin := 700.0, ombre := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = m; i.transform = Transform3D(Basis(Vector3.UP, r), p); i.visibility_range_end = loin; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v._aj(i); return i
static func _peinture(c: Color, r := 0.55, m := 0.2) -> StandardMaterial3D: return Piece.mat("", c, 1, r, m)

# ───── le port
static func port(v: Ville, C: Vector3, c: int, r: int) -> void:
	var i := c - PORT[0].x; var y := 0.13; var base := i * 20
	if not _cache.has("grue"): _cache.grue = _grue(); _cache.cargo = _cargo(); _cache.bitte = _bitte(); _cache.grillage = _grillage(); _cache.mat = _mat(); _cache.chariot = _chariot()
	# le long du quai : bittes d'amarrage et lignes jaunes ; les grues enjambent la rue jusqu'au bateau
	for x in [-26.0, -9.0, 9.0, 26.0]: pose(v, _cache.bitte, C + Vector3(x, y, -24.2), 0, 160.0, false); v.mur(C + Vector3(x, 0.6, -24.2), Vector3(0.5, 1.2, 0.5))
	if i in [0, 2]: pose(v, _cache.grue, C + Vector3(4.0, y, -14.0), 0, 1400.0); for x in [-5.0, 5.0]: for z in [-5.5, 5.5]: v.mur(C + Vector3(4.0 + x, 2.0, -14.0 + z), Vector3(1.1, 4.0, 1.1))
	if i == 1: pose(v, _cache.cargo, Vector3(C.x + 42.0, 0, Ville.OZ + Ville.RIV * Ville.PZ + Ville.PZ / 2 + 13.6), 0, 1400.0)
	for x in [-31.5, 31.5]: pose(v, _cache.mat, C + Vector3(x, y, 18.0), 0, 600.0); v.mur(C + Vector3(x, 2, 18.0), Vector3(0.5, 4, 0.5)); _projecteur(v, C + Vector3(x, 12.0, 17.0))
	if i == 3: _yacht(v, C)
	# le grillage côté ville, avec un passage au milieu
	for s in [-1.0, 1.0]: for k in 4: pose(v, _cache.grillage, C + Vector3(s * (8.9 + k * 6.0), y, 21.2), 0, 220.0, false)
	for s in [-1.0, 1.0]: v.mur(C + Vector3(s * 18.0, 1.5, 21.2), Vector3(24.0, 3.0, 0.2))
	if i == 2:   # les docks : l'entrepôt et le bureau
		var o := v.batir("entrepot1", C + Vector3(-14, y, 16), 0, "lieu"); v.enseigne(o, Ville.ENS.port[0], Ville.ENS.port[1], -3.5, 6.05, 12, 1.45, -0.12); o.lieu = "port"; v.lieux.port = o; o.porte = o.p + Basis(Vector3.UP, o.r) * Vector3(-7, 0, 0)
		_rangee(v, C + Vector3(13.0, y, 6.0), 4, base, 1); _rangee(v, C + Vector3(13.0, y, 15.5), 4, base + 5, 0); v.engins.append(["chariot", pose(v, _cache.chariot, C + Vector3(24.0, y, -2.0), 0.7, 200.0), v.ici_(C + Vector3(24.0, y, -2.0)), 0.7 - PI])
	else:
		var z0 := 12.5 if i in [0] else 13.5
		for k in 3: _rangee(v, C + Vector3(-27.0 + (2.0 if k == 1 else 0.0), y, z0 - k * 10.5), 5, base + k * 5, 2 if k != 1 else 1); _rangee(v, C + Vector3(10.5 if k < 2 else 13.0, y, z0 - k * 10.5), 5 if k < 2 else 4, base + 100 + k * 5, 1 + (k + i) % 2) if not (i in [0] and k == 2) else null
	for k in 5: v.semer("barrel_03" if k % 2 else "wooden_crate_01", C + Vector3(-31.0 + k * 0.9, y, -20.5 + 0.4 * (k % 2)), k * 0.7, 1.0 if k % 2 else 1.5)
	v.semer("concrete_road_barrier", C + Vector3(-5.3, y, 21.2)); v.semer("concrete_road_barrier", C + Vector3(5.3, y, 21.2))
## le Belle de Mai, amarré le long du quai : sa passerelle passe par-dessus le parapet
static func _yacht(v: Ville, C: Vector3) -> void:
	var zq := Ville.OZ + Ville.RIV * Ville.PZ + Ville.PZ / 2 + 22.0; var n := pose(v, Materiel.mesh("yacht"), Vector3(C.x, -3.95, zq - 3.95), 0, 1200.0); var L := Lot.new(); var bl := _peinture(Color(0.86, 0.87, 0.88), 0.3, 0.3); var bois := Piece.mat("bois", Color(0.72, 0.52, 0.36), 0.8, 0.6); var ch := _peinture(Color(0.78, 0.80, 0.82), 0.2, 0.9)
	L.b(Vector3(0, 0.66, 2.3), Vector3(1.3, 0.08, 1.9), bois, Basis(Vector3.RIGHT, 0.55)); L.b(Vector3(0, 1.17, 0.45), Vector3(1.3, 0.08, 1.9), bois); L.b(Vector3(0, 0.55, -1.35), Vector3(1.3, 0.08, 2.1), bois, Basis(Vector3.RIGHT, -0.62))
	for s in [-0.62, 0.62]: L.barre(Vector3(s, 1.1, 3.1), Vector3(s, 2.15, 1.3), 0.04, ch); L.barre(Vector3(s, 2.15, 1.3), Vector3(s, 2.15, -0.4), 0.04, ch); L.barre(Vector3(s, 2.15, -0.4), Vector3(s, 0.95, -2.1), 0.04, ch); for q in [[1.3, 1.2], [-0.4, 1.2], [3.1, 0.2]]: L.b(Vector3(s, q[1] + 0.47, q[0]), Vector3(0.035, 0.95, 0.035), ch)
	for x in [-1.5, 1.5]: L.cyl(Vector3(x, 0.55, 3.0), 0.05, 1.1, ch); L.cyl(Vector3(x, 1.14, 3.0), 0.08, 0.10, Piece.lum(Color(1.0, 0.86, 0.62), 2.0))
	L.b(Vector3(2.6, 1.25, 2.6), Vector3(1.5, 0.75, 0.06), bl); L.b(Vector3(2.6, 0.5, 2.6), Vector3(0.08, 1.0, 0.08), ch); pose(v, L.mesh(), Vector3(C.x, 0.13, zq), 0, 260.0)
	var t := Label3D.new(); t.text = "BELLE DE MAI"; t.font = Hud.T2; t.font_size = 44; t.pixel_size = 0.004; t.modulate = Color(0.09, 0.14, 0.24); t.outline_size = 0; t.position = Vector3(C.x + 2.6, 1.40, zq + 2.64); t.visibility_range_end = 60.0; v._aj(t)
	for s in [-1.0, 1.0]: v.mur(Vector3(C.x + s * 2.6, 0.9, zq + 2.6) if s > 0 else Vector3(C.x, 0.9, zq + 1.7), Vector3(1.5, 1.8, 0.2) if s > 0 else Vector3(1.4, 1.8, 2.2))
	v.lieux["yacht"] = {"id": 90001, "m": "palais", "p": Vector3(C.x, 0.13, zq + 1.0), "r": 0.0, "t": Vector3(12, 8, 4), "genre": "lieu", "nom": "LE BELLE DE MAI", "porte": Vector3(C.x, 0.13, zq + 3.0), "dir": Vector3(0, 0, 1), "noeud": n, "lieu": "yacht"}; v.ancrer(v.lieux["yacht"])
## une pancarte plantée au sol, sur deux poteaux, sous une lampe
static func pancarte(v: Ville, o: Dictionary, p: Vector3, r: float, haut: String, bas: String, c: Color) -> void:
	var L := Lot.new(); var fo := _peinture(c, 0.35, 0.3); var or_ := _peinture(Color(0.78, 0.62, 0.34), 0.3, 0.9); var pi := Piece.mat("pierre", Color(0.80, 0.77, 0.72), 0.6, 0.9); L.b(Vector3(0, 0.22, 0), Vector3(4.4, 0.44, 0.7), pi); L.b(Vector3(0, 1.25, 0), Vector3(4.0, 1.5, 0.12), fo)
	for y in [0.53, 1.97]: L.b(Vector3(0, y, 0), Vector3(4.06, 0.05, 0.16), or_)
	for x in [-1.99, 1.99]: L.b(Vector3(x, 1.25, 0), Vector3(0.05, 1.45, 0.16), or_)
	L.b(Vector3(0, 0.50, 0.24), Vector3(2.6, 0.05, 0.08), Piece.lum(Color(1.0, 0.86, 0.62), 1.6)); var pl_ := v._pl; v._pl = false; var n := pose(v, L.mesh(), p, r, 320.0); o.noeud_ens = n; o.nom = haut; v.mur(p + Vector3(0, 1, 0), Vector3(4.3, 2.0, 0.6), r); v._pl = pl_
	for q in [[haut, 1.42, 78, Color(0.95, 0.88, 0.70)], [bas, 0.88, 38, Color(0.86, 0.84, 0.78)]]: for f in [0.0, PI]: var t := Label3D.new(); t.text = q[0]; t.font = Hud.T2; t.font_size = q[2]; t.pixel_size = 0.0046; t.outline_size = 0; t.shaded = false; t.modulate = q[3]; t.position = Vector3(0, q[1], 0.066 if f == 0.0 else -0.066); t.rotation.y = f; t.visibility_range_end = 110.0; t.width = 860.0; n.add_child(t)
## derrière la gare : les voies, le quai et le postal de nuit
static func voie(v: Ville, C: Vector3, fond: float) -> void:
	var z: float = fond - C.z - 6.6; var y := 0.13; var L := Lot.new(); var pi := Piece.mat("pierre", Color(0.80, 0.78, 0.74), 0.5, 0.9); var fer := _peinture(Color(0.34, 0.31, 0.29), 0.4, 0.8); var bois := Piece.mat("bois", Color(0.30, 0.24, 0.20), 0.8, 0.9); var ver := _peinture(Color(0.05, 0.16, 0.13), 0.4, 0.4); var bal := Piece.mat("beton", Color(0.42, 0.39, 0.36), 0.7, 1.0)
	L.b(Vector3(0, 0.03, z), Vector3(66, 0.08, 4.4), bal); for s in [-0.75, 0.75]: L.b(Vector3(0, 0.17, z + s), Vector3(66, 0.14, 0.08), fer)
	for k in 88: L.b(Vector3(-32.6 + k * 0.75, 0.08, z), Vector3(0.24, 0.08, 2.5), bois)
	L.b(Vector3(0, 0.42, z + 3.75), Vector3(56, 0.84, 3.6), pi); L.b(Vector3(0, 0.845, z + 2.15), Vector3(56, 0.012, 0.12), _peinture(Color(0.9, 0.86, 0.76), 0.7))
	L.b(Vector3(0, 4.75, z + 3.4), Vector3(44, 0.12, 4.6), Piece.mat("metal", Color(0.45, 0.47, 0.50), 0.8, 0.5)); L.b(Vector3(0, 4.62, z + 1.12), Vector3(44, 0.34, 0.06), ver); L.b(Vector3(0, 4.62, z + 5.68), Vector3(44, 0.34, 0.06), ver)
	for k in 8: var x := -21.0 + k * 6.0; L.cyl(Vector3(x, 2.75, z + 4.4), 0.09, 3.9, ver); L.barre(Vector3(x, 3.7, z + 4.4), Vector3(x, 4.65, z + 2.6), 0.07, ver); L.cyl(Vector3(x + 3.0, 4.35, z + 3.2), 0.24, 0.16, Piece.lum(Color(1.0, 0.84, 0.6), 1.4), Basis.IDENTITY, 0.08)
	pose(v, L.mesh(), C + Vector3(0, y, 0), 0, 420.0)
	pose(v, Materiel.mesh("loco"), C + Vector3(-23.0, y + 0.22, z), 0, 700.0); for k in 2: pose(v, Materiel.mesh("wagon"), C + Vector3(-8.4 + k * 16.0, y - 0.35, z), 0, 700.0)
	v.mur(C + Vector3(-3.0, 2.0, z), Vector3(54, 4.2, 3.0)); v.mur(C + Vector3(0, 0.5, z + 3.75), Vector3(56, 0.9, 3.6))
## une rangée de n conteneurs côte à côte, portes vers le sud ; haut : combien dessus
static func _rangee(v: Ville, p: Vector3, n: int, id: int, haut: int) -> void:
	for i in n:
		var q := p + Vector3(i * 2.75, 0, 0); var e := v.g.randf_range(-0.25, 0.25); v.semer("conteneur%d" % (v.g.randi() % 4), q + Vector3(0, 0, e)); v.mur(q + Vector3(0, 1.3, e), Vector3(2.5, 2.6, 6.1))
		for h in haut:
			if v.g.randf() > 0.8 - h * 0.3: break
			v.semer("conteneur%d" % (v.g.randi() % 4), q + Vector3(0, 2.6 * (h + 1), 0))
		if i % 2 == 0: v.conteneurs.append({"i": id + i, "p": v.ici_(q + Vector3(0, 0, 3.05 + e))})
static func _projecteur(v: Ville, p: Vector3) -> void:
	var l := SpotLight3D.new(); l.position = p; l.rotation = Vector3(-1.05, 0, 0); l.light_color = Color(1.0, 0.86, 0.62); l.light_energy = 0.0; l.spot_range = 34; l.spot_angle = 52; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 110; l.distance_fade_length = 30; v._aj(l); v.projecteurs.append(l)
static func _bitte() -> ArrayMesh: var L := Lot.new(); var f := _peinture(Color(0.10, 0.10, 0.11), 0.5, 0.6); L.cyl(Vector3(0, 0.05, 0), 0.30, 0.10, f); L.cyl(Vector3(0, 0.32, 0), 0.16, 0.50, f); L.cyl(Vector3(0, 0.58, 0), 0.24, 0.12, f, Basis.IDENTITY, 0.20); L.cyl(Vector3(0, 0.25, 0), 0.20, 0.16, Piece.mat("tapis", Color(0.75, 0.68, 0.52), 2.0)); return L.mesh()
static func _mat() -> ArrayMesh:
	var L := Lot.new(); var f := _peinture(Color(0.50, 0.51, 0.53), 0.45, 0.7); L.cyl(Vector3(0, 6, 0), 0.16, 12.0, f, Basis.IDENTITY, 0.09); L.b(Vector3(0, 12.0, 0), Vector3(2.2, 0.12, 0.12), f); for x in [-0.8, 0.0, 0.8]: L.b(Vector3(x, 11.85, -0.25), Vector3(0.55, 0.40, 0.14), f, Basis(Vector3.RIGHT, 0.5)); L.b(Vector3(x, 11.82, -0.33), Vector3(0.46, 0.32, 0.04), Piece.lum(Color(1.0, 0.86, 0.62), 1.6), Basis(Vector3.RIGHT, 0.5)); 
	return L.mesh()
static func _grillage() -> ArrayMesh:
	var L := Lot.new(); var f := _peinture(Color(0.42, 0.44, 0.45), 0.5, 0.7); for x in [-3.0, 0.0, 3.0]: L.cyl(Vector3(x, 1.3, 0), 0.035, 2.6, f)
	for y in [0.12, 1.3, 2.45]: L.b(Vector3(0, y, 0), Vector3(6.0, 0.04, 0.04), f)
	for i in 30: L.b(Vector3(-2.9 + i * 0.2, 1.3, 0), Vector3(0.012, 2.4, 0.012), f)
	for i in 11: L.b(Vector3(0, 0.25 + i * 0.2, 0), Vector3(6.0, 0.012, 0.012), f)
	return L.mesh()
static func _chariot() -> ArrayMesh:
	var L := Lot.new(); var j := _peinture(Color(0.92, 0.60, 0.05)); var n := _peinture(Color(0.07, 0.07, 0.08), 0.8, 0.0); var a := _peinture(Color(0.25, 0.25, 0.27), 0.4, 0.8)
	L.b(Vector3(0, 0.62, 0.35), Vector3(1.10, 0.62, 1.55), j); L.b(Vector3(0, 0.85, 1.05), Vector3(1.05, 0.75, 0.40), n); L.b(Vector3(0, 1.05, 0.35), Vector3(0.52, 0.14, 0.50), n); L.b(Vector3(0, 1.35, 0.62), Vector3(0.50, 0.50, 0.10), n)
	for x in [-0.5, 0.5]: L.barre(Vector3(x, 0.9, 0.95), Vector3(x, 2.1, 0.75), 0.06, n); L.barre(Vector3(x, 0.9, -0.40), Vector3(x, 2.1, -0.15), 0.06, n); L.barre(Vector3(x, 2.1, 0.75), Vector3(x, 2.1, -0.15), 0.06, n); L.b(Vector3(x * 0.55, 1.25, -0.62), Vector3(0.10, 2.4, 0.12), a); L.b(Vector3(x * 0.55, 0.10, -1.25), Vector3(0.12, 0.05, 1.1), a)
	for x in [-0.55, 0.55]: for z in [-0.25, 0.95]: L.cyl(Vector3(x, 0.32, z), 0.32, 0.24, n, Basis(Vector3.FORWARD, PI / 2), -1.0, 20); L.cyl(Vector3(x * 1.04, 0.32, z), 0.15, 0.24, j, Basis(Vector3.FORWARD, PI / 2))
	for y in 4: L.b(Vector3(0, 2.1, -0.10 + y * 0.26), Vector3(1.0, 0.04, 0.05), n)
	return L.mesh()
## la grue : un portique sur quatre jambes, une flèche au-dessus de la rue et du bateau
static func _grue() -> ArrayMesh:
	var L := Lot.new(); var f := _peinture(Color(0.78, 0.30, 0.06), 0.5, 0.25); var b := _peinture(Color(0.86, 0.86, 0.84), 0.5); var n := _peinture(Color(0.10, 0.10, 0.11), 0.6, 0.5); var H := 24.0
	for x in [-5.0, 5.0]:
		for z in [-5.5, 5.5]: L.b(Vector3(x, H / 2, z), Vector3(0.75, H, 0.75), f); L.b(Vector3(x, 0.45, z), Vector3(1.1, 0.9, 1.9), n)
		L.b(Vector3(x, 9.0, 0), Vector3(0.6, 0.8, 11.0), f); L.barre(Vector3(x, 9.4, -5.5), Vector3(x, H - 0.6, 5.5), 0.40, f); L.b(Vector3(x, H, 0), Vector3(0.8, 1.0, 12.0), f)
	for z in [-5.5, 5.5]: L.b(Vector3(0, H, z), Vector3(10.6, 1.0, 0.8), f); L.b(Vector3(0, 9.0, z), Vector3(10.0, 0.7, 0.5), f)
	for x in [-1.4, 1.4]:   # la flèche, en treillis
		for y in [H + 1.2, H + 2.8]: L.b(Vector3(x, y, -11.0), Vector3(0.32, 0.32, 58.0), f)
		for i in 19: var z := 17.0 - i * 3.0; L.barre(Vector3(x, H + 1.2, z), Vector3(x, H + 2.8, z - 1.5), 0.14, f); L.barre(Vector3(x, H + 2.8, z - 1.5), Vector3(x, H + 1.2, z - 3.0), 0.14, f)
	for i in 20: L.b(Vector3(0, H + 1.2, 17.5 - i * 3.0), Vector3(2.8, 0.18, 0.18), f)
	for x in [-1.4, 1.4]: L.barre(Vector3(x, H + 2.8, 4.0), Vector3(0, H + 11.0, 0.0), 0.35, f); L.barre(Vector3(x, H + 2.8, -5.0), Vector3(0, H + 11.0, 0.0), 0.35, f); L.barre(Vector3(0, H + 11.0, 0.0), Vector3(x, H + 2.9, -34.0), 0.09, n); L.barre(Vector3(0, H + 11.0, 0.0), Vector3(x, H + 2.9, 16.0), 0.09, n)
	L.b(Vector3(0, H + 2.6, 13.5), Vector3(4.6, 3.6, 6.0), b); L.b(Vector3(0, H + 2.6, 13.5), Vector3(4.7, 0.5, 6.1), f); L.b(Vector3(2.7, H - 0.9, -9.0), Vector3(2.0, 2.3, 2.6), b); L.b(Vector3(2.7, H - 0.7, -10.32), Vector3(1.8, 1.3, 0.04), _peinture(Color(0.10, 0.16, 0.20), 0.08, 0.4))
	L.b(Vector3(0, H + 0.8, -26.0), Vector3(3.4, 0.6, 2.4), n); for x in [-0.9, 0.9]: L.barre(Vector3(x, H + 0.6, -26.0), Vector3(x, 13.6, -26.0), 0.05, n)
	L.b(Vector3(0, 13.4, -26.0), Vector3(6.0, 0.35, 2.4), _peinture(Color(0.92, 0.72, 0.08))); L.b(Vector3(0, 11.95, -26.0), Vector3(6.06, 2.55, 2.42), Piece.mat("rideau_fer", Color(0.30, 0.46, 0.60), 0.5, 0.6, 0.3))
	for i in 12: L.b(Vector3(5.6, 0.9 + i * 2.0, 6.2 if i % 2 else 4.8), Vector3(0.9, 0.08, 1.6), n)
	return L.mesh()
## le cargo : coque en deux couleurs, conteneurs, château arrière. 84 m, l'avant vers l'est
static func _cargo() -> ArrayMesh:
	var L := Lot.new(); var bleu := _peinture(Color(0.05, 0.10, 0.17), 0.5); var rouge := _peinture(Color(0.38, 0.06, 0.05), 0.7); var blanc := _peinture(Color(0.88, 0.88, 0.85), 0.5); var pont := Piece.mat("metal", Color(0.42, 0.22, 0.16), 0.4, 0.8); var vit := _peinture(Color(0.04, 0.07, 0.10), 0.08, 0.5)
	var plan := func(k: float) -> Array:
		var P := []; for q in [[-42.0, 4.6], [-39.0, 6.1], [24.0, 6.2], [32.0, 5.0], [38.0, 2.7], [42.0 + k * 2.0, 0.15]]: P.append(Vector2(q[0], q[1] * lerpf(0.82, 1.0, k))); 
		var R := P.duplicate(); R.reverse(); for q: Vector2 in R: P.append(Vector2(q.x, -q.y)); 
		return P
	var N := [[-5.0, 0.0], [-2.7, 0.45], [2.6, 1.0]]; var A: Array = N.map(func(q): return plan.call(q[1]).map(func(w: Vector2): return Vector3(w.x, q[0], w.y)))
	for e in 2: for i in A[0].size(): var j: int = (i + 1) % A[0].size(); L.plaque([A[e][i], A[e][j], A[e + 1][j], A[e + 1][i]], rouge if e == 0 else bleu)
	var D: Array = A[2]; for i in range(0, D.size() / 2 - 1): var z: int = D.size() - 1 - i; L.plaque([D[i], D[i + 1], D[z - 1], D[z]].map(func(q): return q - Vector3(0, 0.75, 0)), pont)
	for i in A[2].size(): var j: int = (i + 1) % A[2].size(); L.barre(A[2][i], A[2][j], 0.16, blanc)
	for x in range(-24, 26, 1): if x % 7 == 0: L.b(Vector3(x + 0.0, 2.05, 0), Vector3(0.3, 0.4, 11.6), blanc)
	var co := []; for c in [Color(0.42, 0.12, 0.09), Color(0.09, 0.26, 0.36), Color(0.17, 0.32, 0.16), Color(0.60, 0.36, 0.10), Color(0.58, 0.58, 0.56)]: co.append(Piece.mat("rideau_fer", c * 1.5, 0.5, 0.65, 0.2))
	var g := RandomNumberGenerator.new(); g.seed = 77
	for n in 28:
		var i := n / 4; var k := n % 4; var h := g.randi_range(1, 3); for y in h: L.b(Vector3(-21.0 + i * 7.0, 3.2 + y * 2.6, -4.0 + k * 2.65), Vector3(6.1, 2.55, 2.45), co[g.randi() % 5])
	# le château : quatre étages, la passerelle, la cheminée
	for y in 4: L.b(Vector3(-34.0, 3.2 + y * 2.7, 0), Vector3(9.0 - y * 0.8, 2.6, 10.6 - y * 0.7), blanc); for z in 5: for s in [-1.0, 1.0]: L.b(Vector3(-34.0 + s * (4.52 - y * 0.4), 3.6 + y * 2.7, -3.6 + z * 1.8), Vector3(0.05, 0.75, 0.8), vit)
	for y in 4: for x in 4: for s in [-1.0, 1.0]: L.b(Vector3(-36.6 + x * 1.7, 3.6 + y * 2.7, s * (5.32 - y * 0.35)), Vector3(0.8, 0.75, 0.05), vit)
	L.b(Vector3(-33.0, 14.6, 0), Vector3(5.6, 2.5, 13.0), blanc); L.b(Vector3(-33.0, 14.9, 0), Vector3(5.7, 1.1, 12.4), vit); L.b(Vector3(-33.0, 15.95, 0), Vector3(6.2, 0.25, 13.4), blanc); L.cyl(Vector3(-37.4, 14.5, 0), 1.4, 6.5, bleu, Basis.IDENTITY, 1.2); L.cyl(Vector3(-37.4, 16.6, 0), 1.33, 0.9, _peinture(Color(0.85, 0.55, 0.08))); L.cyl(Vector3(-32.0, 19.0, 0), 0.12, 6.0, blanc); L.b(Vector3(-32.0, 20.5, 0), Vector3(0.2, 0.2, 3.4), blanc); L.cyl(Vector3(30.0, 6.0, 0), 0.16, 8.0, blanc)
	for y in 3: L.b(Vector3(-29.3, 5.6 + y * 2.7, 0), Vector3(1.4, 0.08, 9.6 - y), blanc)
	for x in [-38.0, 34.0]: L.barre(Vector3(x, 2.4, 4.6 if x < 0 else 4.0), Vector3(x + (6.0 if x < 0 else -4.0), 0.6, 9.2), 0.10, Piece.mat("tapis", Color(0.75, 0.68, 0.52), 2.0))
	for x in [-20.0, 0.0, 20.0]: L.cyl(Vector3(x, -1.6, 6.9), 0.55, 1.9, _peinture(Color(0.06, 0.06, 0.06), 0.9, 0.0), Basis.IDENTITY, -1.0, 16)
	return L.mesh()

# ───── la fourrière : une cour grillagée devant l'entrepôt
static func fourriere(v: Ville, C: Vector3) -> void:
	if not _cache.has("grillage"): _cache.grillage = _grillage()
	for k in 4: pose(v, _cache.grillage, C + Vector3(5.0 + k * 6.0, 0.13, 21.0), 0, 220.0, false)
	v.mur(C + Vector3(14.0, 1.5, 21.0), Vector3(24.0, 3.0, 0.2)); for k in 2: pose(v, _cache.grillage, C + Vector3(26.0, 0.13, 18.0 - k * 6.0), PI / 2, 220.0, false)
	v.mur(C + Vector3(26.0, 1.5, 15.0), Vector3(0.2, 3.0, 12.0)); for k in 3: v.semer("covered_car", C + Vector3(7.6 + k * 2.8 + (2.8 if k == 2 else 0.0), 0.13, 16.0), 0.04 * k); v.mur(C + Vector3(7.6 + k * 2.8 + (2.8 if k == 2 else 0.0), 0.9, 16.0), Vector3(1.8, 1.5, 4.3))
	for k in 6: var pp: Transform3D = v.fr(C) * Piece.a_plat(C + Vector3(4.4 + 0.72 * (k % 2), 0.13, 19.6), k / 2, k * 0.8); v._ranger("old_tyre", pp)

# ───── le terrain de basket et le skatepark, à côté de la planque
const R := 2.6            # rayon des rampes
const PLAT := 5.2         # demi-longueur du plat
static func jeux(v: Ville, C: Vector3) -> void:
	var y := 0.13; if not _cache.has("panier"): _cache.panier = _panier(); _cache.rampe = _rampe(); _cache.terrain = _terrain(); _cache.dalle = _dalle(); _cache.gradin = _gradin()
	if not _cache.has("grillage"): _cache.grillage = _grillage()
	var B := C + Vector3(-17.0, y, 2.0); pose(v, _cache.terrain, B, 0, 260.0, false); for s in [-1.0, 1.0]: pose(v, _cache.panier, B + Vector3(s * 12.6, 0, 0), PI / 2 if s < 0 else -PI / 2, 320.0); v.mur(B + Vector3(s * 13.6, 1.5, 0), Vector3(0.4, 3, 0.4))
	v.basket = {"tir": v.ici_(B + Vector3(-7.4, 0, 0)), "panier": v.ici_(B + Vector3(-12.05, 3.05, 0)), "cap": -PI / 2 + v.fr(B).basis.get_euler().y}
	for k in 4: pose(v, _cache.grillage, B + Vector3(-9.0 + k * 6.0, 0, -8.6), 0, 220.0, false)
	v.mur(B + Vector3(0, 1.5, -8.6), Vector3(24, 3, 0.2)); for k in 2: pose(v, _cache.gradin, B + Vector3(-4.5 + k * 9.0, 0, 9.6), PI, 260.0); v.mur(B + Vector3(-4.5 + k * 9.0, 0.6, 9.6), Vector3(6.0, 1.2, 1.7))
	var S := C + Vector3(17.5, y, 2.0); v.skate = v.ici_(S); v.basket.b = v.fr(S).basis; pose(v, _cache.dalle, S, 0, 260.0, false)
	for s in [-1.0, 1.0]: pose(v, _cache.rampe, S + Vector3(s * PLAT, 0, 0), 0.0 if s > 0 else PI, 320.0); v.mur(S + Vector3(s * (PLAT + R * 0.80), 0.8, 0), Vector3(1.9, 1.7, 9.0)); v.mur(S + Vector3(s * (PLAT + R + 0.6), 1.2, 0), Vector3(1.6, 2.6, 9.0))
	for q in [[-31, -20], [-18, -20], [-6, -20], [8, -20], [20, -20], [31, -20], [0, -8], [0.5, 9], [-31, 18], [32, 18], [32, 12], [8, 19.5], [22, 19.5]]: v.arbre(C + Vector3(q[0], y, q[1]), 0.95)
	for x in [8.0, 14.0, 26.0]: v.semer("banc", C + Vector3(x, y, 15.5), PI)
	v.semer("corbeille", C + Vector3(11.0, y, 15.6)); v.semer("lampadaire", C + Vector3(0.0, y, 1.0)); v.mur(C + Vector3(0, 1.5, 1.0), Vector3(0.22, 3, 0.22))
static func _terrain() -> ArrayMesh:
	var L := Lot.new(); var bl := _peinture(Color(0.92, 0.92, 0.88), 0.9, 0.0); var z := func(x: float, w: float, l: float, c: Material, h := 0.012, d := 0.0): L.b(Vector3(x, h, d), Vector3(w, 0.012, l), c)
	z.call(0.0, 28.0, 16.6, Piece.mat("beton_sol", Color(0.24, 0.40, 0.50), 0.4, 0.85), 0.004); z.call(0.0, 26.0, 14.0, Piece.mat("beton_sol", Color(0.62, 0.30, 0.20), 0.4, 0.8), 0.010)
	for s in [-1.0, 1.0]:
		z.call(s * 10.1, 5.8, 4.9, Piece.mat("beton_sol", Color(0.24, 0.40, 0.50), 0.4, 0.8), 0.016); z.call(s * 7.2, 0.06, 4.9, bl, 0.022); z.call(s * 13.0, 0.06, 14.0, bl, 0.022); for q in [-1.0, 1.0]: z.call(s * 10.1, 5.8, 0.06, bl, 0.022, q * 2.45); L.b(Vector3(0, 0.022, s * 7.0), Vector3(26.0, 0.012, 0.06), bl)
		for i in 20: var a := -PI / 2 + (i + 0.5) * PI / 20; L.b(Vector3(s * (11.45 - cos(a) * 6.75), 0.022, sin(a) * 6.75), Vector3(0.06, 0.012, 1.08), bl, Basis(Vector3.UP, a * s))
	z.call(0.0, 0.06, 14.0, bl, 0.022); for i in 24: var a := i * TAU / 24; L.b(Vector3(cos(a) * 1.8, 0.022, sin(a) * 1.8), Vector3(0.06, 0.012, 0.49), bl, Basis(Vector3.UP, -a))
	return L.mesh()
static func _panier() -> ArrayMesh:   # tourné vers +z : le poteau derrière, le cercle à 0,55 m devant
	var L := Lot.new(); var f := _peinture(Color(0.10, 0.18, 0.30), 0.5, 0.4); var o := _peinture(Color(0.90, 0.28, 0.04), 0.5, 0.3); var bl := _peinture(Color(0.90, 0.90, 0.88), 0.5, 0.0); var fi := _peinture(Color(0.88, 0.88, 0.84), 0.9, 0.0)
	L.cyl(Vector3(0, 1.7, -1.0), 0.09, 3.4, f); L.barre(Vector3(0, 3.35, -1.0), Vector3(0, 3.5, 0.0), 0.12, f); L.b(Vector3(0, 3.45, 0.03), Vector3(1.8, 1.05, 0.05), bl); L.b(Vector3(0, 3.33, 0.06), Vector3(0.62, 0.48, 0.01), o); L.b(Vector3(0, 3.33, 0.065), Vector3(0.52, 0.38, 0.01), bl)
	for i in 16: var a := i * TAU / 16; var p := Vector3(cos(a) * 0.23, 3.05, 0.33 + 0.0 + sin(a) * 0.23); L.b(p, Vector3(0.02, 0.02, 0.095), o, Basis(Vector3.UP, -a)); var q := Vector3(cos(a + 0.2) * 0.13, 2.62, 0.33 + sin(a + 0.2) * 0.13); L.barre(p, q, 0.008, fi)
	for y in [2.75, 2.9]: var r: float = lerpf(0.13, 0.23, (y - 2.62) / 0.43); for i in 12: var a := i * TAU / 12; L.b(Vector3(cos(a) * r, y, 0.33 + sin(a) * r), Vector3(0.008, 0.008, r * 0.54), fi, Basis(Vector3.UP, -a))
	return L.mesh()
static func _dalle() -> ArrayMesh:
	var L := Lot.new(); L.b(Vector3(0, 0.012, 0), Vector3(17.4, 0.02, 12.0), Piece.mat("beton", Color(0.95, 0.95, 0.94), 0.3, 0.6)); var j := _peinture(Color(0.92, 0.72, 0.08)); for s in [-1.0, 1.0]: L.b(Vector3(0, 0.45, s * 5.3), Vector3(5.0, 0.06, 0.06), j); for x in [-2.0, 2.0]: L.b(Vector3(x, 0.22, s * 5.3), Vector3(0.05, 0.45, 0.05), j)
	return L.mesh()
static func _rampe() -> ArrayMesh:   # un quart de tuyau : il monte vers +x
	var L := Lot.new(); var s := Piece.mat("beton", Color(1.0, 1.0, 1.0), 0.4, 0.45); var d := Piece.mat("bois", Color(0.55, 0.42, 0.30), 0.7); var ac := _peinture(Color(0.75, 0.76, 0.78), 0.25, 1.0); var n := 12; var P := []; var h := 1.7; var am := acos(1.0 - h / R)
	for i in n + 1: var a := am * i / n; P.append(Vector3(sin(a) * R, R - cos(a) * R, 0))
	for i in n: var a: Vector3 = P[i]; var b: Vector3 = P[i + 1]; L.b((a + b) / 2 - Vector3(-sin(am * (i + 0.5) / n), cos(am * (i + 0.5) / n), 0) * 0.03, Vector3(a.distance_to(b) + 0.01, 0.06, 9.0), s, Basis(Vector3.BACK, am * (i + 0.5) / n))
	var x: float = P[n].x; L.b(Vector3(x + 0.6, h - 0.03, 0), Vector3(1.2, 0.06, 9.0), d); L.cyl(Vector3(x, h + 0.01, 0), 0.035, 9.0, ac, Basis(Vector3.RIGHT, PI / 2)); L.b(Vector3(x + 1.18, h / 2, 0), Vector3(0.05, h, 9.0), d)
	for z in [-4.5, 4.5]:
		var F := [Vector3(0, 0, z)]; for q in P: F.append(q + Vector3(0, -0.03, z))
		F.append(Vector3(x + 1.2, h, z)); F.append(Vector3(x + 1.2, 0, z)); for i in range(1, F.size() - 2): L.plaque([F[i], F[i + 1], Vector3(F[i + 1].x, 0, z), Vector3(F[i].x, 0, z)], d)
	for z in [-4.4, 0.0, 4.4]: L.cyl(Vector3(x + 1.15, h + 0.5, z), 0.025, 1.0, ac)
	L.b(Vector3(x + 1.15, h + 1.0, 0), Vector3(0.05, 0.05, 8.8), ac); return L.mesh()
static func _gradin() -> ArrayMesh:
	var L := Lot.new(); var m := _peinture(Color(0.55, 0.56, 0.58), 0.4, 0.8); var w := Piece.mat("bois", Color(0.70, 0.52, 0.34), 0.8); for i in 3: L.b(Vector3(0, 0.40 * (i + 1), -0.55 + i * -0.0 + (1 - i) * -0.0 + (i - 1) * -0.55 + 0.55), Vector3(6.0, 0.05, 0.42), w); for x in [-2.7, 0.0, 2.7]: L.b(Vector3(x, 0.20 * (i + 1), (i - 1) * -0.55), Vector3(0.06, 0.40 * (i + 1), 0.36), m)
	return L.mesh()
## où passe la planche d'un skateur : a varie sans cesse, u = travers de la rampe. [position, inclinaison]
static func glisse(a: float, amp: float, u: float) -> Array:
	var s := sin(a) * amp; var l := absf(s); var e := signf(s); if l <= PLAT: return [Vector3(s, 0.03, u), 0.0]
	var an := (l - PLAT) / R; return [Vector3(e * (PLAT + sin(an) * R), R - cos(an) * R + 0.03, u), an * e]
