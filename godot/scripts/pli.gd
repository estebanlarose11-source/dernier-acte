class_name Pli extends RefCounted
## La ville est écrite sur un plan carré (Ville.PLAN, « à plat ») puis pliée : rues qui tournent, collines, ronds-points. data/pli.bin est fabriqué par tools/art/pli.py.
## « à plat » : coordonnées du plan carré, hauteur 0 = la chaussée. « monde » : là où ça se trouve vraiment. Hors de la ville, les deux sont pareils.
const PAS := 4.0
const U0 := Ville.OX - 168.0      # la grille dépasse la ville de tous les côtés : son bord aussi se courbe
const V0 := Ville.OZ - 168.0
const ILE := 5.6                 # rayon de l'îlot d'un rond-point
const ANNEAU := 10.4             # où roulent les voitures autour
static var nu := 0; static var nv := 0; static var nx := 0
static var DX: PackedFloat32Array; static var DZ: PackedFloat32Array; static var IX: PackedFloat32Array; static var IZ: PackedFloat32Array; static var H: PackedFloat32Array
static var ronds := {}           # carrefour (Vector2i) -> centre dans le monde
static func charger() -> void:
	if nu: return
	var f := FileAccess.open("res://data/pli.bin", FileAccess.READ); nu = f.get_32(); nv = f.get_32(); nx = f.get_32(); var n := f.get_32(); var t := nu * nv * 4
	DX = f.get_buffer(t).to_float32_array(); DZ = f.get_buffer(t).to_float32_array(); IX = f.get_buffer(t).to_float32_array(); IZ = f.get_buffer(t).to_float32_array(); H = f.get_buffer(nx * (Ville.NZ + 1) * 4).to_float32_array()
	for i in n: var a := f.get_float(); var b := f.get_float(); var k := Vector2i(roundi(a), roundi(b)); ronds[k] = monde(Vector3(Ville.OX + a * Ville.PX, 0, Ville.OZ + b * Ville.PZ))
	var P := PackedFloat32Array(); P.resize(nu * nv * 4)      # la même chose pour les dessins (ville.gdshaderinc : aplat)
	for j in nv: for i in nu: var k := (j * nu + i) * 4; var q := i * nv + j; P[k] = IX[q]; P[k + 1] = IZ[q]; P[k + 2] = haut(U0 + i * PAS + IX[q], V0 + j * PAS + IZ[q])
	RenderingServer.global_shader_parameter_set("pli_ville", ImageTexture.create_from_image(Image.create_from_data(nu, nv, false, Image.FORMAT_RGBAF, P.to_byte_array())))
static func _lire(A: PackedFloat32Array, B: PackedFloat32Array, x: float, z: float) -> Vector2:
	var u := (x - U0) / PAS; var v := (z - V0) / PAS; if u < 0.0 or v < 0.0 or u >= nu - 1 or v >= nv - 1: return Vector2.ZERO
	var i := int(u); var j := int(v); var s := u - i; var t := v - j; var k := i * nv + j
	return Vector2(lerpf(lerpf(A[k], A[k + 1], t), lerpf(A[k + nv], A[k + nv + 1], t), s), lerpf(lerpf(B[k], B[k + 1], t), lerpf(B[k + nv], B[k + nv + 1], t), s))
## la hauteur de la rue, pour un point à plat
static func haut(x: float, z: float) -> float:
	if nu == 0: charger()
	var a := (x - Ville.OX) / Ville.PX; var b := (z - Ville.OZ) / Ville.PZ; if a <= 0.0 or b <= 0.0 or a >= Ville.NX or b >= Ville.NZ: return 0.0
	var i := int(a); var j := int(b); a -= i; b -= j; a = a * a * (3.0 - 2.0 * a); b = b * b * (3.0 - 2.0 * b); var k := i * (Ville.NZ + 1) + j; var l := k + Ville.NZ + 1
	return lerpf(lerpf(H[k], H[l], a), lerpf(H[k + 1], H[l + 1], a), b)
static func monde(p: Vector3) -> Vector3:   # on peut demander un quartier avant d'avoir jamais vu la ville
	if nu == 0: charger()
	var d := _lire(DX, DZ, p.x, p.z); return Vector3(p.x + d.x, p.y + haut(p.x, p.z), p.z + d.y)
static func plat(p: Vector3) -> Vector3:
	if nu == 0: charger()
	var d := _lire(IX, IZ, p.x, p.z); var x := p.x + d.x; var z := p.z + d.y; return Vector3(x, p.y - haut(x, z), z)
static func sol(x: float, z: float) -> float:
	if nu == 0: charger()
	var d := _lire(IX, IZ, x, z); return haut(x + d.x, z + d.y)
## le repère d'un endroit à plat : le poser là, tourné comme la rue. Donne un passage « à plat » -> « monde » sans rien déformer.
static func cadre(p: Vector3) -> Transform3D:
	var o := monde(Vector3(p.x, 0, p.z)); var a := monde(Vector3(p.x + 3.0, 0, p.z)) - monde(Vector3(p.x - 3.0, 0, p.z)); var b := monde(Vector3(p.x, 0, p.z + 3.0)) - monde(Vector3(p.x, 0, p.z - 3.0))
	var B := Basis(Vector3.UP, -atan2(a.z - b.x, a.x + b.z)); return Transform3D(B, o - B * Vector3(p.x, 0, p.z))
## une direction à plat, vue dans le monde à cet endroit
static func dir(p: Vector3, d: Vector3) -> Vector3: var r := monde(p + d * 2.0) - monde(p - d * 2.0); r.y = 0; return r.normalized()
static func dir_plat(p: Vector3, d: Vector3) -> Vector3: var r := plat(p + d * 2.0) - plat(p - d * 2.0); r.y = 0; return r.normalized()
static func pres_rond(p: Vector3, r: float) -> Vector2i:   # le rond-point à moins de r mètres
	for k in ronds: if absf(ronds[k].x - p.x) < r and absf(ronds[k].z - p.z) < r and Vector2(ronds[k].x - p.x, ronds[k].z - p.z).length() < r: return k
	return Vector2i(-1, -1)
## contourner l'îlot d'un rond-point par la droite : le point à viser à la place de b
static func contourner(a: Vector3, b: Vector3) -> Vector3:
	var k := pres_rond(a, 38.0); if k.x < 0: return b
	var c := Vector2(ronds[k].x, ronds[k].z); var A := Vector2(a.x, a.z); var B := Vector2(b.x, b.z); var q := Geometry2D.get_closest_point_to_segment(c, A, B); if q.distance_to(c) > ILE + 2.4 or q.distance_to(A) < 0.5 and (B - A).dot(c - A) < 0.0: return b
	var f := (B - A).normalized(); if B.distance_to(c) < ILE + 1.0: f = (c - A).normalized()
	var r := c + Vector2(-f.y, f.x) * ANNEAU; var e := (A - c).angle(); if A.distance_to(c) < ANNEAU + 3.0: r = c + Vector2.from_angle(e - 0.75) * ANNEAU
	return Vector3(r.x, b.y, r.y)
