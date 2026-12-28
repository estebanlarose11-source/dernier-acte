class_name Vitrines extends RefCounted
## Les vraies devantures des magasins : vitrine où l'on voit l'intérieur en profondeur, menuiserie, enseigne peinte, store en toile, lampes ; rideau de fer quand c'est fermé.
## Un seul objet par magasin. Photos : --scenes=<lieu>_vitrine et --vueint, rangées par tools/art/vitrines.py (même ordre que PHOTOS).
const PHOTOS := ["laverie", "boulangerie", "epicerie", "tabac", "friperie", "station", "pharmacie", "bar", "caviste", "telephonie", "preteur", "change", "agence", "faubourg", "boreale", "delorme", "bijouterie",
	"s_arme", "s_montre", "s_mode", "salon", "kebab", "burger", "cafe", "sport", "s_bar", "s_market", "s_pharma", "auto", "avocat"]
const COMME := {"banque": "boreale", "tailleur": "s_mode", "concession": "auto", "c_comptoir": "s_bar", "c_lavage": "laverie", "c_resto": "cafe", "c_salon": "salon", "c_mode": "s_mode", "c_jeux": "s_bar", "c_hotel": "avocat", "a_cafe": "cafe", "a_kebab": "kebab", "a_resto": "cafe", "a_salon": "salon", "a_burger": "burger",
	"COIFFURE": "salon", "PRESSING": "laverie", "CHAUSSURES": "s_mode", "TRAITEUR": "epicerie", "PRIMEUR": "epicerie", "MERCERIE": "friperie", "ANTIQUITÉS": "preteur", "PHOTO": "telephonie", "CRÊPERIE": "cafe"}   # le reste a baissé son rideau
static var _mailles := {}
static var _mat: ShaderMaterial
static func numero(k: String) -> int: return PHOTOS.find(COMME.get(k, k))
static func poser(n: Node3D, m: String, k: String, c: Color, sens: Array) -> void:
	if not _mat:
		_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/vitrine.gdshader"); _mat.set_shader_parameter("salles", load("res://assets/ville/tex/vitrines.webp")); _mat.set_shader_parameter("usure", load("res://assets/tex/peinture_usee.webp"))
	if not _mailles.has(m): _mailles[m] = _maille(m, sens)
	var i := MeshInstance3D.new(); i.mesh = _mailles[m]; i.material_override = _mat; i.visibility_range_end = 260.0; n.add_child(i)
	c = c.srgb_to_linear(); i.set_instance_shader_parameter("teinte", Vector4(c.r, c.g, c.b, numero(k))); i.set_instance_shader_parameter("milieu", 0.4 if m == "ang2" else -0.4)
static var _s: SurfaceTool
static func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, part: float, uv := [Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)], t := Vector2.ONE) -> void:   # a b c d dans le sens où on la regarde
	var no := (d - a).cross(b - a).normalized() * -1.0; var P := [a, b, c, d]
	for j in [0, 2, 1, 0, 3, 2]: _s.set_normal(no); _s.set_color(Color(part / 10.0, 0, 0)); _s.set_uv(uv[j]); _s.set_uv2(t); _s.add_vertex(P[j])
static func _bloc(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, part: float) -> void:   # sans la face arrière
	var w := x1 - x0; var h := y1 - y0; var t := Vector2(w, h)
	_face(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), part, [Vector2.ZERO, Vector2(w, 0), t, Vector2(0, h)], t)
	_face(Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), part); _face(Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), part)
	_face(Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0), part); _face(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), part)
static func _baie(x0: float, x1: float, y0: float, y1: float, z: float, bas: float, porte: bool) -> void:
	var a := z + 0.09; var e := 0.065; var ni := y0 + bas
	_bloc(x0, x1, y0, ni, z, a + (0.0 if porte else 0.05), 1); _bloc(x0, x0 + e, ni, y1, z, a, 1); _bloc(x1 - e, x1, ni, y1, z, a, 1); _bloc(x0 + e, x1 - e, y1 - e, y1, z, a, 1)
	var im := minf(y1 - 0.42, 2.28); _bloc(x0 + e, x1 - e, im, im + 0.05, z, a - 0.01, 1)
	if not porte and x1 - x0 > 2.6: var xm := (x0 + x1) / 2; _bloc(xm - 0.03, xm + 0.03, ni, y1 - e, z, a - 0.01, 1)
	if porte: _bloc(x0 + 0.13, x0 + 0.16, 0.85, 1.55, a + 0.03, a + 0.06, 7)
	_face(Vector3(x0 + e, ni, z + 0.03), Vector3(x1 - e, ni, z + 0.03), Vector3(x1 - e, y1 - e, z + 0.03), Vector3(x0 + e, y1 - e, z + 0.03), 0)
static func _maille(m: String, f: Array) -> ArrayMesh:
	_s = SurfaceTool.new(); _s.begin(Mesh.PRIMITIVE_TRIANGLES)
	if m == "ang2": _baie(-3.09, -0.95, 0.15, 2.8, -0.47, 0.35, false); _baie(-0.12, 2.95, 0.15, 2.8, -0.47, 0.35, false); _baie(3.45, 4.46, 0.15, 2.8, -0.47, 0.25, true)
	if m == "ang2": for q in [[-3.66, -3.09], [-0.95, -0.12], [2.95, 3.45], [4.46, 4.99]]: _bloc(q[0], q[1], 0.0, 0.30, -0.40, -0.215, 1); _bloc(q[0] + 0.015, q[1] - 0.015, 0.30, 2.62, -0.40, -0.25, 8); _bloc(q[0], q[1], 2.62, 2.80, -0.40, -0.20, 1)   # les pilastres
	if m != "ang2": _baie(-2.24, 1.10, 0.0, 2.60, -0.39, 0.5, false); _baie(1.16, 2.28, 0.0, 2.60, -0.39, 0.25, true)
	var x: float = f[0]; var y: float = f[1]; var w: float = f[2]; var h: float = f[3]; var z: float = f[4]; var x0 := x - w / 2; var x1 := x + w / 2
	_bloc(x0, x1, y - h / 2, y + h / 2, z - 0.3, z + 0.08, 2)
	for i in 3:   # les lampes en col de cygne
		var xl := x0 + w * (i + 0.5) / 3.0; var yl := y + h / 2
		_bloc(xl - 0.013, xl + 0.013, yl, yl + 0.20, z + 0.0, z + 0.026, 5); _bloc(xl - 0.013, xl + 0.013, yl + 0.18, yl + 0.206, z + 0.0, z + 0.44, 5); _bloc(xl - 0.09, xl + 0.09, yl + 0.09, yl + 0.18, z + 0.34, z + 0.50, 5); _bloc(xl - 0.05, xl + 0.05, yl + 0.06, yl + 0.09, z + 0.37, z + 0.47, 6)
	var l := w * 0.955; x0 = x - l / 2; x1 = x + l / 2; var yh := y - h / 2 - 0.01; var yb := yh - 0.42; var za := z - 0.05; var zb := z + 1.15; var pe := Vector2(zb - za, yh - yb).length()   # le store
	_face(Vector3(x0, yb, zb), Vector3(x1, yb, zb), Vector3(x1, yh, za), Vector3(x0, yh, za), 3, [Vector2(0, pe), Vector2(l, pe), Vector2(l, 0), Vector2(0, 0)])
	_face(Vector3(x0, yb - 0.21, zb), Vector3(x1, yb - 0.21, zb), Vector3(x1, yb, zb), Vector3(x0, yb, zb), 4, [Vector2(0, 0.21), Vector2(l, 0.21), Vector2(l, 0), Vector2(0, 0)])
	for q in [x0, x1]: _face(Vector3(q, yb, za), Vector3(q, yb, zb), Vector3(q, yh, za), Vector3(q, yh, za), 3, [Vector2(0, pe), Vector2(0.4, pe), Vector2(0.2, 0), Vector2(0.2, 0)])
	_bloc(x0, x1, yb - 0.012, yb + 0.012, zb - 0.03, zb - 0.005, 5); return _s.commit()
