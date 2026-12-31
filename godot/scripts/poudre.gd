class_name Poudre extends MeshInstance3D
## Une matière en grains que l'on pousse : poudre sur un miroir, terre dans un pot. Une grille de hauteurs, rien d'autre ; elle s'éboule quand la pente est trop raide.
## Tout est local : rien ne part sur le réseau.
const NX := 96
const NZ := 60
var t := Vector2(0.30, 0.1875)   # la taille au sol, en mètres
var c := 0.003125                # le côté d'une case
var H := PackedFloat32Array()
var talus := 0.0021              # différence de hauteur tenue entre deux cases
var fond := 0.0                  # hauteur de départ (la terre d'un pot)
var rond := false                # la matière reste dans un cercle (un pot)
var _im: Image
var _tx: ImageTexture
var _z := Rect2i()               # la zone qui bouge encore
func _init(taille := Vector2(0.30, 0.1875), coul := Color(0.95, 0.95, 0.93), creux := Color(0.80, 0.80, 0.79), grain := 1.0) -> void:
	t = taille; c = t.x / NX; talus = c * 0.68; H.resize(NX * NZ); var p := PlaneMesh.new(); p.size = t; p.subdivide_width = NX * 2 - 1; p.subdivide_depth = NZ * 2 - 1; mesh = p; custom_aabb = AABB(Vector3(-t.x, -0.1, -t.y), Vector3(t.x * 2, 0.3, t.y * 2))
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/poudre.gdshader"); m.set_shader_parameter("teinte", coul); m.set_shader_parameter("creux", creux); m.set_shader_parameter("taille", t); m.set_shader_parameter("grain", grain); m.set_shader_parameter("seuil", c * 0.11); material_override = m
	_im = Image.create(NX, NZ, false, Image.FORMAT_RF); _tx = ImageTexture.create_from_image(_im); m.set_shader_parameter("haut", _tx)
func remplir(h: float, rayon := 0.0) -> void:
	fond = h; rond = rayon > 0.0
	for j in NZ: for i in NX: H[j * NX + i] = h if not rond or centre(i, j).length() < rayon else 0.0
	montrer()
func centre(i: int, j: int) -> Vector2: return Vector2((i + 0.5) * c - t.x / 2, (j + 0.5) * c - t.y / 2)
func case_(p: Vector2) -> Vector2i: return Vector2i(clampi(int((p.x + t.x / 2) / c), 0, NX - 1), clampi(int((p.y + t.y / 2) / c), 0, NZ - 1))
func haut(p: Vector2) -> float: var k := case_(p); return H[k.y * NX + k.x]
func masse() -> float:
	var s := 0.0; for x in H: s += x
	return s
func _sale(p: Vector2, r: float) -> void:
	var a := case_(p - Vector2(r, r) - Vector2(c, c) * 2.0); var b := case_(p + Vector2(r, r) + Vector2(c, c) * 2.0); var z := Rect2i(a, b - a + Vector2i.ONE); _z = z if _z.size == Vector2i.ZERO else _z.merge(z)
## verser m (somme des hauteurs) autour d'un point
func verser(p: Vector2, m: float, r := 0.006) -> void:
	for i in 14:
		var a := randf() * TAU; var q := p + Vector2(cos(a), sin(a)) * r * sqrt(randf()); if absf(q.x) >= t.x / 2 or absf(q.y) >= t.y / 2: continue
		var k := case_(q); H[k.y * NX + k.x] += m / 14.0
	_sale(p, r)
## retirer dans un rond : rend ce qui est parti
func aspirer(p: Vector2, r: float, part: float) -> float:
	var s := 0.0; var a := case_(p - Vector2(r, r)); var b := case_(p + Vector2(r, r))
	for j in range(a.y, b.y + 1): for i in range(a.x, b.x + 1):
		if centre(i, j).distance_to(p) >= r: continue
		var k := j * NX + i; var x := minf(H[k] * part + 0.00004, H[k]); H[k] -= x; s += x
	if s > 0: _sale(p, r)
	return s
## creuser (h < 0) ou remblayer (h > 0) en restant dans le pot
func modeler(p: Vector2, r: float, h: float, mini_: float, maxi_: float) -> void:
	var a := case_(p - Vector2(r, r)); var b := case_(p + Vector2(r, r))
	for j in range(a.y, b.y + 1): for i in range(a.x, b.x + 1):
		var k := j * NX + i; var d := centre(i, j).distance_to(p); if d < r and H[k] > 0.0: H[k] = clampf(H[k] + h * (1.0 - d / r), mini_, maxi_)
	_sale(p, r)
## une lame posée : centre p, direction d, demi-longueur l, déplacée de m. Elle emporte ce qu'elle trouve et le laisse devant elle.
func pousser(p: Vector2, m: Vector2, d: Vector2, l: float) -> float:
	var n := Vector2(-d.y, d.x); var av := m.dot(n); if absf(av) < 0.00001: return 0.0
	if av < 0: n = -n; av = -av
	var pas := maxi(1, ceili(av / (c * 0.5))); var tout := 0.0
	for s in pas:
		var q := p + m * ((s + 1.0) / pas); var r := Vector2(absf(d.x) * l + c * 2, absf(d.y) * l + c * 2); var a := case_(q - r); var b := case_(q + r)
		for j in range(a.y, b.y + 1): for i in range(a.x, b.x + 1):
			var k := j * NX + i; if H[k] <= 0.00002: continue
			var e := centre(i, j) - q; var x := e.dot(n); if x > c * 0.55 or x < -c * 0.9 or absf(e.dot(d)) > l: continue
			var g := H[k] * 0.97; H[k] -= g; var w := case_(centre(i, j) + n * (c * 1.05 - minf(x, 0.0) * 0.6)); H[w.y * NX + w.x] += g; tout += g
	_sale(p, l + c); _sale(p + m, l + c); return tout
## les éboulements, puis l'image. À appeler à chaque image du jeu.
func pas() -> void:
	if _z.size == Vector2i.ZERO: return
	var a := _z.position; var b := _z.end; var bouge := false; var na := Vector2i(NX, NZ); var nb := Vector2i(-1, -1)
	for j in range(maxi(1, a.y), mini(NZ - 1, b.y)): for i in range(maxi(1, a.x), mini(NX - 1, b.x)):
		var k := j * NX + i; var h := H[k]; if h <= talus and fond <= 0.0: continue
		for v: int in [1, -1, NX, -NX]:
			if rond and H[k + v] <= 0.0: continue
			var x := h - H[k + v] - talus; if x > 0.00004: x *= 0.24; H[k] -= x; H[k + v] += x; h -= x; bouge = true; na = na.min(Vector2i(i, j)); nb = nb.max(Vector2i(i, j))
	_z = Rect2i(na - Vector2i(2, 2), nb - na + Vector2i(5, 5)).intersection(Rect2i(0, 0, NX, NZ)) if bouge else Rect2i()
	montrer()
func montrer() -> void: _im.set_data(NX, NZ, false, Image.FORMAT_RF, H.to_byte_array()); _tx.update(_im)
## les tas séparés : [{m: masse, p: centre, l: longueur, e: épaisseur, d: direction}], du plus gros au plus petit
func tas(seuil := 0.0009) -> Array:
	var vu := PackedByteArray(); vu.resize(NX * NZ); var L := []
	for k0 in NX * NZ:
		if vu[k0] or H[k0] < seuil: continue
		var P := [k0]; vu[k0] = 1; var m := 0.0; var s := Vector2.ZERO; var xx := 0.0; var zz := 0.0; var xz := 0.0
		while P:
			var k: int = P.pop_back(); var i := k % NX; var j := k / NX; var h := H[k]; var q := centre(i, j); m += h; s += q * h; xx += q.x * q.x * h; zz += q.y * q.y * h; xz += q.x * q.y * h
			for v in [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]:
				var x: int = i + v[0]; var z: int = j + v[1]; if x < 0 or z < 0 or x >= NX or z >= NZ: continue
				var w := z * NX + x; if not vu[w] and H[w] >= seuil: vu[w] = 1; P.append(w)
		var p := s / m; xx = xx / m - p.x * p.x; zz = zz / m - p.y * p.y; xz = xz / m - p.x * p.y; var tr := (xx + zz) / 2; var de := sqrt(maxf(0.0, (xx - zz) * (xx - zz) / 4 + xz * xz)); var a := 0.5 * atan2(2 * xz, xx - zz)
		L.append({"m": m, "p": p, "l": sqrt(12 * maxf(0.0, tr + de)), "e": sqrt(12 * maxf(1e-8, tr - de)), "d": Vector2(cos(a), sin(a))})
	L.sort_custom(func(a, b): return a.m > b.m); return L
