class_name Echoppe extends RefCounted
## L'intérieur des petites boutiques de la ville (appelé par Maison._boutique) : seize métiers, celui de l'enseigne.
## Rayonnages garnis à la main (tout part en lots : un dessin par sorte d'objet), comptoir, vitrine, réserve derrière.
## metier : [sol, teinte, mur, bois, rayon de gauche, rayon de droite, titres, ce qu'on y prend]
const T := {
	"LIBRAIRIE": ["parquet", "c9ab8a", "4b5b4c", "4a2f20", "livres", "livres", ["ROMANS", "POLICIERS"], ["devises", "tablette"]],
	"FLEURS": ["tomettes", "d8c2b0", "dfe5d6", "6d5a45", "pots", "pots", ["PLANTES", "BOUQUETS"], ["parfum", "produit"]],
	"ANTIQUITÉS": ["parquet", "b08a6a", "6b3a2e", "3b2417", "vases", "livres", ["CURIOSITÉS", "LIVRES ANCIENS"], ["pieces_or", "bague", "photo"]],
	"JOUETS": ["lino", "e6dcc8", "e9c96a", "c98a4c", "jouets", "boites", ["PREMIER ÂGE", "JEUX DE SOCIÉTÉ"], ["console", "tablette"]],
	"PHOTO": ["lino", "8b8d92", "d9d9d6", "2a2a2e", "photo", "boites", ["ARGENTIQUE", "TIRAGES"], ["photo", "photo", "tablette"]],
	"CHAUSSURES": ["parquet", "d8bd9a", "e8e2d8", "7a5538", "baskets", "souliers", ["SPORT", "VILLE"], ["baskets", "baskets", "sac_luxe"]],
	"MUSIQUE": ["parquet", "a5805e", "3b3550", "3a2418", "disques", "disques", ["VINYLES", "OCCASIONS"], ["guitare", "casque"]],
	"VÉLOS": ["beton_sol", "c8c8c4", "d8dedd", "5a5f64", "pieces", "pieces", ["ACCESSOIRES", "ENTRETIEN"], ["outillage", "casque"]],
	"CRÊPERIE": ["tomettes", "d9b49a", "efe3cc", "6b4328", "bocaux", "bouteilles", ["CONFITURES", "CIDRES"], ["bouteille", "champagne"]],
	"TRAITEUR": ["damier", "ffffff", "e6ddd0", "3e2a20", "bocaux", "bouteilles", ["CONSERVES FINES", "VINS"], ["champagne", "bouteille", "produit"]],
	"MERCERIE": ["parquet", "d6bd9c", "ddd0d6", "8a6a50", "bobines", "tissus", ["FILS ET RUBANS", "TISSUS"], ["blouson", "parfum"]],
	"QUINCAILLERIE": ["beton_sol", "bdbab2", "d2cdbf", "5b4632", "pots_peinture", "casiers", ["PEINTURE", "VISSERIE"], ["outillage", "outillage"]],
	"PRIMEUR": ["tomettes", "d6b8a0", "e8ead8", "8a6a45", "bocaux", "produits", ["CONSERVES", "ÉPICERIE"], ["produit", "bouteille"]],
	"OPTIQUE": ["lino", "d8d8d6", "eef0f0", "c9b08c", "lunettes", "lunettes", ["SOLAIRES", "MONTURES"], ["sac_luxe", "montre"]],
	"PRESSING": ["carrelage", "e8e8e6", "dbe5ec", "9aa4ac", "tissus", "produits", ["LINGE PLIÉ", "LESSIVES"], ["blouson", "blouson", "sac_luxe"]],
	"COIFFURE": ["damier", "e4e0dc", "e6d8d6", "2e2a2a", "flacons", "flacons", ["SOINS", "COULEURS"], ["parfum", "parfum"]]}
static var _mes := {}
static var _lots := {}
static func _n(k: String, x: Transform3D, c := Color.WHITE) -> void:
	if not _lots.has(k): _lots[k] = []
	_lots[k].append([x, c])
static func _cube(c: Vector3, t: Vector3, B: Basis, col: Color) -> void: _n("cube", Transform3D(B * Basis.from_scale(t), c), col)
static func _rond(c: Vector3, r: float, h: float, B: Basis, col: Color, q := "rond") -> void: _n(q, Transform3D(B * Basis.from_scale(Vector3(r, h, r)), c), col)
static func _tube(s: SurfaceTool, a: Vector3, z: Vector3, r: float) -> void:
	var m := CylinderMesh.new(); m.top_radius = r; m.bottom_radius = r; m.height = a.distance_to(z); m.radial_segments = 8; m.rings = 1; var y := (z - a).normalized(); var x := y.cross(Vector3(0.3, 0.2, 0.9)).normalized(); s.append_from(m, 0, Transform3D(Basis(x, y, x.cross(y)), (a + z) / 2))
static func _st() -> SurfaceTool: var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); return s
static func _poser_en(m: ArrayMesh, s: SurfaceTool, a: Material) -> void: s.set_material(a); s.commit(m)
static func _vif(r := 0.55, m := 0.0) -> StandardMaterial3D: var a := StandardMaterial3D.new(); a.vertex_color_use_as_albedo = true; a.vertex_color_is_srgb = true; a.roughness = r; a.metallic = m; return a
static func _uni(c: Color, r := 0.5, m := 0.0) -> StandardMaterial3D: var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = r; a.metallic = m; return a
## les formes fabriquées ici : une fois pour toutes
static func forme(k: String) -> Mesh:
	if _mes.has(k): return _mes[k]
	var m := ArrayMesh.new()
	match k:
		"cube": var x := BoxMesh.new(); x.material = _vif(); _mes[k] = x; return x
		"rond", "verre", "metal": var x := CylinderMesh.new(); x.top_radius = 1.0; x.bottom_radius = 1.0; x.height = 1.0; x.radial_segments = 18; x.rings = 1; x.material = _vif({"rond": 0.6, "verre": 0.06, "metal": 0.3}[k], 0.8 if k == "metal" else 0.0); _mes[k] = x; return x
		"habit":   # un vêtement sur son cintre, vu de profil : le corps, deux manches qui tombent, l'épaule ; l'origine est au crochet
			var s := _st(); s.append_from(Piece.coussin(Vector3(0.060, 0.74, 0.34), 0.012, 6), 0, Transform3D(Basis.IDENTITY, Vector3(0, -0.46, 0))); s.append_from(Piece.coussin(Vector3(0.045, 0.10, 0.26), 0.004, 4), 0, Transform3D(Basis.IDENTITY, Vector3(0, -0.10, 0)))
			for z in [-1.0, 1.0]: s.append_from(Piece.coussin(Vector3(0.056, 0.56, 0.095), 0.010, 5), 0, Transform3D(Basis(Vector3.RIGHT, -z * 0.10), Vector3(0.004 * z, -0.40, z * 0.185)))
			_poser_en(m, s, _vif(1.0))
		"plie": var s := _st(); s.append_from(Piece.coussin(Vector3(0.30, 0.056, 0.27), 0.006, 5), 0, Transform3D.IDENTITY); _poser_en(m, s, _vif(1.0))
		"boule": var x := SphereMesh.new(); x.radius = 1.0; x.height = 2.0; x.radial_segments = 16; x.rings = 8; x.material = _vif(0.35); _mes[k] = x; return x
		"fleur":   # six pétales creusés et un cœur, sur une tige avec deux feuilles
			var s := _st(); var t := _st()
			for i in 12:
				var e := 1.0 if i < 6 else 0.66; var B := Basis(Vector3.UP, i * TAU / 6 + (0.52 if i > 5 else 0.0)); var P := []
				for q in [[0.0, 0.0, 0.0], [0.55, 0.42, 0.10], [1.0, 0.0, 0.24], [0.55, -0.42, 0.10], [0.55, 0.0, 0.02]]: P.append(B * Vector3(q[0] * 0.038 * e, q[2] * 0.055 + (0.012 if i > 5 else 0.0), q[1] * 0.036 * e))
				for q in [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]]: for z in q: s.set_color(Color.WHITE if z != 4 else Color(0.8, 0.8, 0.8)); s.set_normal((B * Vector3(0.25, 1, 0)).normalized()); s.add_vertex(P[z])
			var pe := _vif(0.6); pe.cull_mode = BaseMaterial3D.CULL_DISABLED; _poser_en(m, s, pe); _tube(t, Vector3.ZERO, Vector3(0, -0.40, 0), 0.0028)
			var bo := SphereMesh.new(); bo.radius = 0.009; bo.height = 0.012; bo.radial_segments = 8; bo.rings = 4; var j := _st(); j.append_from(bo, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.012, 0))); _poser_en(m, t, _uni(Color(0.16, 0.32, 0.10), 0.7)); _poser_en(m, j, _uni(Color(0.75, 0.52, 0.10), 0.8))
		"lunettes":
			var s := _st(); var v := _st()
			for x in [-0.033, 0.033]:
				var to := TorusMesh.new(); to.inner_radius = 0.022; to.outer_radius = 0.027; to.rings = 20; to.ring_segments = 6; s.append_from(to, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, 0.03, 0))); var q := CylinderMesh.new(); q.top_radius = 0.023; q.bottom_radius = 0.023; q.height = 0.002; q.radial_segments = 20; v.append_from(q, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, 0.03, 0)))
				_tube(s, Vector3(signf(x) * 0.059, 0.036, 0), Vector3(signf(x) * 0.062, 0.030, -0.12), 0.0022)
			_tube(s, Vector3(-0.009, 0.035, 0), Vector3(0.009, 0.035, 0), 0.0025); _poser_en(m, s, _vif(0.25)); _poser_en(m, v, _uni(Color(0.03, 0.035, 0.04), 0.05, 0.3))
		"velo":   # roues, rayons, cadre, guidon, selle, pédalier ; long de 1,75 m, il regarde vers +z
			var pn := _st(); var f := _st(); var c := _st(); var A := Vector3(0, 0.34, -0.52); var R := Vector3(0, 0.34, 0.55); var P := Vector3(0, 0.29, -0.09); var S := Vector3(0, 0.82, -0.22); var D := Vector3(0, 0.80, 0.36); var E := Vector3(0, 0.68, 0.41)
			for o in [A, R]:
				var to := TorusMesh.new(); to.inner_radius = 0.305; to.outer_radius = 0.345; to.rings = 40; to.ring_segments = 8; pn.append_from(to, 0, Transform3D(Basis(Vector3.BACK, PI / 2), o)); var ja := TorusMesh.new(); ja.inner_radius = 0.292; ja.outer_radius = 0.308; ja.rings = 40; ja.ring_segments = 6; f.append_from(ja, 0, Transform3D(Basis(Vector3.BACK, PI / 2), o))
				_tube(f, o - Vector3(0.05, 0, 0), o + Vector3(0.05, 0, 0), 0.018); for i in 18: _tube(f, o + Vector3(0.03 if i % 2 else -0.03, 0, 0), o + Vector3(0, sin(i * TAU / 18), cos(i * TAU / 18)) * 0.30, 0.0012)
			for q in [[P, S, 0.016], [S, D, 0.016], [P, E, 0.019]]: _tube(c, q[0], q[1], q[2])
			_tube(c, D + Vector3(0, 0.05, -0.02), E + Vector3(0, -0.05, 0.02), 0.021)
			for x in [-0.045, 0.045]: _tube(c, P + Vector3(x * 0.6, 0, 0), A + Vector3(x, 0, 0), 0.009); _tube(c, S + Vector3(x * 0.4, -0.04, 0.01), A + Vector3(x, 0, 0), 0.008); _tube(c, E + Vector3(x, -0.06, 0.02), R + Vector3(x, 0, 0), 0.011)
			_tube(f, S, S + Vector3(0, 0.13, -0.035), 0.013); _tube(f, D, D + Vector3(0, 0.13, -0.03), 0.013); _tube(f, D + Vector3(-0.24, 0.14, -0.02), D + Vector3(0.24, 0.14, -0.02), 0.011)
			for x in [-1.0, 1.0]: _tube(pn, D + Vector3(x * 0.24, 0.14, -0.02), D + Vector3(x * 0.30, 0.14, -0.10), 0.016); _tube(f, P + Vector3(x * 0.03, 0, 0), P + Vector3(x * 0.07, x * 0.15, 0.06 * x), 0.009); var pd := BoxMesh.new(); pd.size = Vector3(0.09, 0.02, 0.07); pn.append_from(pd, 0, Transform3D(Basis.IDENTITY, P + Vector3(x * 0.12, x * 0.15, 0.06 * x)))
			var pl := CylinderMesh.new(); pl.top_radius = 0.09; pl.bottom_radius = 0.09; pl.height = 0.006; f.append_from(pl, 0, Transform3D(Basis(Vector3.BACK, PI / 2), P + Vector3(0.05, 0, 0))); for y in [0.085, -0.085]: _tube(f, P + Vector3(0.05, y, 0), A + Vector3(0.05, y * 0.4, 0), 0.004)
			var se := SphereMesh.new(); se.radius = 0.5; se.height = 1.0; pn.append_from(se, 0, Transform3D(Basis.from_scale(Vector3(0.14, 0.055, 0.27)), S + Vector3(0, 0.15, -0.04)))
			_poser_en(m, pn, _uni(Color(0.035, 0.035, 0.04), 0.75)); _poser_en(m, f, _uni(Color(0.72, 0.73, 0.75), 0.25, 0.9)); _poser_en(m, c, _vif(0.22))
		_: _mes[k] = Piece.bibelot(k.get_slice("/", 0), k.get_slice("/", 1)); return _mes[k]
	_mes[k] = m; return m
static func _finir(M: Piece) -> void:
	for k: String in _lots:
		var A: Array = _lots[k]; var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; var im := k.begins_with("img:"); u.use_colors = not im; u.use_custom_data = im
		if im: var bm := BoxMesh.new(); u.mesh = bm
		elif k == "fiole": u.use_custom_data = true; u.mesh = Magasin._bouteille()
		else: u.mesh = forme(k)
		u.instance_count = A.size()
		for i in A.size():
			u.set_instance_transform(i, A[i][0]); if u.use_colors: u.set_instance_color(i, A[i][1])
			if u.use_custom_data: var h := absi(hash(A[i][0].origin * 100.0)) % 64 if not im else int(A[i][1].r8); u.set_instance_custom_data(i, Color(h % 8, h / 8, 0, 0))
		var n := MultiMeshInstance3D.new(); n.multimesh = u; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k != "velo" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if im: n.material_override = Magasin._sh(Magasin.PROD, k.substr(4))
		elif k == "fiole": n.material_override = Magasin._sh(Magasin.FIOLE, "produits")
		M.add_child(n)
	_lots = {}
static func _hz(g: RandomNumberGenerator, L: Array) -> Variant: return L[g.randi() % L.size()]
static func _teinte(g: RandomNumberGenerator, s := 0.55, v := 0.6) -> Color: return Color.from_hsv(g.randf(), s * g.randf_range(0.5, 1.2), v * g.randf_range(0.55, 1.25))
## une planche garnie : o le milieu du bord arrière, B le repère (z vers la salle), l sa longueur, h la place en hauteur
static func garnir(M: Piece, o: Vector3, B: Basis, l: float, h: float, quoi: String) -> void:
	var g := M.g; var x := -l / 2 + 0.03; var fin := l / 2 - 0.03
	while x < fin:
		var w := 0.1; var p := func(dx: float, y: float, z: float) -> Vector3: return o + B * Vector3(x + dx, y, z)
		match quoi:
			"livres":
				w = g.randf_range(0.022, 0.052); if x + w > fin: break
				if g.randf() < 0.035: x += g.randf_range(0.05, 0.16); continue
				var hh := minf(h - 0.05, g.randf_range(0.19, 0.29)); var d := g.randf_range(0.15, 0.20); var c: Color = _hz(g, [Color("5a1f1c"), Color("1f3350"), Color("22402e"), Color("d8cbb0"), Color("1c1b1e"), Color("8a5a24"), Color("a33a28"), Color("e8e2d4"), Color("3d2a4a"), Color("c0922e")]); c = c.lerp(_teinte(g), 0.2)
				_cube(p.call(w / 2, hh / 2, 0.06 + d / 2), Vector3(w * 0.95, hh, d), B, c); _cube(p.call(w / 2, hh * 0.72, 0.061 + d), Vector3(w * 0.72, hh * 0.13, 0.002), B, Color("d9c48a") if c.v < 0.6 else Color("3a2a20"))
			"souliers", "boites", "baskets":
				w = 0.36 if quoi != "boites" else g.randf_range(0.24, 0.36); if x + w > fin + 0.02: break
				if quoi == "baskets" and h > 0.3 and g.randf() < 0.4: _n("commerces/baskets", Transform3D(B * Basis(Vector3.UP, g.randf_range(-0.25, 0.25)), p.call(w / 2, 0.0, 0.19)))
				elif quoi == "boites": var t := 0.0; while t + 0.07 < h - 0.04 and t < 0.30: var e := g.randf_range(0.075, 0.14); _n("img:produits", Transform3D(B * Basis(Vector3.UP, g.randf_range(-0.05, 0.05)) * Basis(Vector3.RIGHT, 0.0) * Basis.from_scale(Vector3(w * 0.94, e, 0.27)), p.call(w / 2, t + e / 2, 0.19)), Color8(g.randi() % 64, 0, 0)); t += e
				else:
					var t := 0.0; var c: Color = _hz(g, [Color("b9562c"), Color("26262a"), Color("d8d2c4"), Color("2f4a6a"), Color("7a2430")])
					while t + 0.125 < h - 0.03: _cube(p.call(w / 2, t + 0.055, 0.19), Vector3(w * 0.90, 0.11, 0.30), B, c); _cube(p.call(w / 2, t + 0.108, 0.19), Vector3(w * 0.93, 0.03, 0.31), B, c.lightened(0.12)); _cube(p.call(w / 2, t + 0.052, 0.342), Vector3(0.09, 0.05, 0.002), B, Color("f2efe6")); t += 0.127
			"photo":
				w = 0.20; if x + w > fin: break
				if g.randf() < 0.5: _n("commerces/photo", Transform3D(B * Basis(Vector3.UP, g.randf_range(-0.4, 0.4)), p.call(w / 2, 0.0, 0.22)))
				else: var hh := g.randf_range(0.12, 0.2); _cube(p.call(w / 2, hh / 2, 0.2), Vector3(w * 0.8, hh, 0.14), B, _hz(g, [Color("e8b82a"), Color("1e6a3c"), Color("202024"), Color("c03020")])); _cube(p.call(w / 2, hh * 0.6, 0.271), Vector3(w * 0.55, hh * 0.3, 0.002), B, Color("f4f1ea"))
			"disques":
				w = g.randf_range(0.004, 0.009); if x + w > fin: break
				_cube(p.call(w / 2, minf(0.155, h / 2 - 0.02), 0.20), Vector3(w * 0.9, minf(0.31, h - 0.04), 0.31), B, _teinte(g, 0.5, 0.65))
			"bobines":
				w = 0.065; if x + w > fin: break
				var c := _teinte(g, 0.8, 0.8); for k in 3: if k * 0.095 + 0.09 < h - 0.02: _rond(p.call(w / 2, 0.045 + k * 0.095, 0.28), 0.024, 0.062, B, c); for y in [0.007, 0.083]: _rond(p.call(w / 2, y + k * 0.095, 0.28), 0.028, 0.01, B, Color("c9a878"))
			"tissus":
				w = 0.34; if x + w > fin: break
				var t := 0.0; while t + 0.06 < h - 0.05 and t < 0.32: var e := g.randf_range(0.03, 0.06); _cube(p.call(w / 2, t + e / 2, 0.2), Vector3(w * g.randf_range(0.86, 0.94), e * 0.94, 0.29), B * Basis(Vector3.UP, g.randf_range(-0.03, 0.03)), _teinte(g, 0.45, 0.75)); t += e
			"pots_peinture":
				w = 0.19; if x + w > fin: break
				var c := _teinte(g, 0.8, 0.8); for k in 2: if k * 0.19 + 0.18 < h: _rond(p.call(w / 2, 0.09 + k * 0.19, 0.22), 0.082, 0.18, B, Color("b9bcc0"), "metal"); _rond(p.call(w / 2, 0.09 + k * 0.19, 0.22), 0.0835, 0.12, B, Color("eeeae0")); _rond(p.call(w / 2, 0.06 + k * 0.19, 0.22), 0.0842, 0.045, B, c)
			"casiers":
				w = 0.135; if x + w > fin + 0.02: break
				var k := 0; while (k + 1) * 0.105 < h: _cube(p.call(w / 2, 0.0525 + k * 0.105, 0.2), Vector3(w * 0.94, 0.097, 0.32), B, Color("7d5c3a").lightened(g.randf() * 0.12)); _rond(p.call(w / 2, 0.045 + k * 0.105, 0.37), 0.011, 0.022, B * Basis(Vector3.RIGHT, PI / 2), Color("c8a860"), "metal"); _cube(p.call(w / 2, 0.076 + k * 0.105, 0.362), Vector3(0.06, 0.022, 0.002), B, Color("efe8d4")); k += 1
			"bocaux":
				w = 0.10; if x + w > fin: break
				var c: Color = _hz(g, [Color("7a1420"), Color("b8651a"), Color("5d7a22"), Color("d6a62a"), Color("4a1c3a"), Color("8a3a1a")]); for k in 2: if k * 0.145 + 0.14 < h: _rond(p.call(w / 2, 0.055 + k * 0.145, 0.27), 0.040, 0.11, B, c, "verre"); _rond(p.call(w / 2, 0.122 + k * 0.145, 0.27), 0.041, 0.022, B, _hz(g, [Color("c9a040"), Color("b02820"), Color("e8e4da")]), "metal"); _rond(p.call(w / 2, 0.052 + k * 0.145, 0.27), 0.0407, 0.05, B, Color("f3ead2"))
			"bouteilles":
				w = 0.095; if x + w > fin: break
				_n("fiole", Transform3D(B * Basis.from_scale(Vector3(0.30, minf(h - 0.04, 0.31), 0.30)), p.call(w / 2, 0, 0.26)), _hz(g, [Color(0.05, 0.16, 0.07), Color(0.36, 0.16, 0.04), Color(0.66, 0.60, 0.30), Color(0.40, 0.05, 0.06)]))
			"flacons":
				w = 0.075; if x + w > fin: break
				var hh := g.randf_range(0.14, 0.22); var c: Color = _hz(g, [Color("22242a"), Color("e9e4dc"), Color("7a4a8a"), Color("c9883a"), Color("3a7a86"), Color("b84a5a")]);
				for k in 3:
					if x + (k + 1) * w > fin: break
					_rond(p.call((k + 0.5) * w, hh / 2, 0.27), 0.028, hh, B, c, "verre"); _rond(p.call((k + 0.5) * w, hh + 0.02, 0.27), 0.012, 0.04, B, Color("1a1a1c")); _cube(p.call((k + 0.5) * w, hh * 0.5, 0.2985), Vector3(0.026, hh * 0.4, 0.002), B, Color("f4f0e8"))
				x += w * 2.15
			"pieces":
				w = 0.24; if x + w > fin: break
				match g.randi() % 4:
					0: _n("commerces/casque", Transform3D(B * Basis(Vector3.UP, g.randf_range(-0.5, 0.5)), p.call(w / 2, 0, 0.2)))
					1: for k in 3: _rond(p.call(0.05 + k * 0.07, 0.10, 0.25), 0.027, 0.20, B, _hz(g, [Color("d23a24"), Color("2a62a8"), Color("e0b020")])); _rond(p.call(0.05 + k * 0.07, 0.215, 0.25), 0.014, 0.03, B, Color("17171a"))
					2: for k in 2: _rond(p.call(w / 2, 0.035 + k * 0.06, 0.2), 0.11, 0.05, B, Color("1d1d1f")); _rond(p.call(w / 2, 0.036 + k * 0.06, 0.2), 0.05, 0.053, B, Color("c8372a"))
					_: _n("img:produits", Transform3D(B * Basis.from_scale(Vector3(w * 0.85, 0.2, 0.2)), p.call(w / 2, 0.1, 0.2)), Color8(g.randi() % 64, 0, 0))
			"jouets":
				w = 0.24; if x + w > fin: break
				match g.randi() % 4:
					0: var r := minf(h * 0.42, 0.105); _n("boule", Transform3D(B * Basis.from_scale(Vector3.ONE * r), p.call(w / 2, r, 0.2)), _hz(g, [Color("d8342a"), Color("2a72c8"), Color("e8b41e"), Color("3a9a52")]))
					1: for k in 6: var c := _teinte(g, 0.9, 0.95); _cube(p.call(0.05 + (k % 3) * 0.066, 0.03 + (k / 3) * 0.06, 0.24), Vector3.ONE * 0.058, B * Basis(Vector3.UP, g.randf() * 0.5), c)
					2:   # une petite voiture en bois
						var c := _teinte(g, 0.9, 0.85); _cube(p.call(w / 2, 0.055, 0.2), Vector3(0.20, 0.05, 0.09), B, c); _cube(p.call(w / 2 - 0.01, 0.10, 0.2), Vector3(0.10, 0.045, 0.08), B, Color("f0e6d0")); for q in [[-0.06, 0.05], [0.06, 0.05], [-0.06, -0.05], [0.06, -0.05]]: _rond(p.call(w / 2 + q[0], 0.028, 0.2 + q[1]), 0.026, 0.018, B * Basis(Vector3.RIGHT, PI / 2), Color("26201c"))
					_: _n("img:produits", Transform3D(B * Basis.from_scale(Vector3(w * 0.88, minf(h - 0.05, 0.28), 0.12)), p.call(w / 2, minf(h - 0.05, 0.28) / 2, 0.22)), Color8(g.randi() % 64, 0, 0))
			"lunettes":
				w = 0.21; if x + w > fin: break
				_n("lunettes", Transform3D(B.scaled(Vector3.ONE * 1.12), p.call(w / 2, 0.0, 0.27)), _hz(g, [Color("16151a"), Color("5a3218"), Color("b08a3a"), Color("7a1f28"), Color("33475e"), Color("c9c9cc")])); if g.randf() < 0.25: _cube(p.call(w / 2 + 0.09, 0.03, 0.12), Vector3(0.14, 0.05, 0.06), B, Color("2a2430"))
			"vases":
				w = 0.34; if x + w > fin: break
				var n: String = _hz(g, ["ceramic_vase_01", "brass_vase_01", "marble_bust_01", "horse_statue_01", "Camera_01", "brass_vase_01"]); var a := Maison.mesh(n).get_aabb(); var e := minf(1.0, minf((h - 0.04) / a.size.y, 0.30 / maxf(a.size.x, a.size.z))); M.pose(n, p.call(w / 2, 0, 0.2), atan2(B.z.x, B.z.z) + g.randf_range(-0.3, 0.3), e, false)
			"pots":
				w = 0.26; if x + w > fin: break
				var c: Color = _hz(g, [Color("a8583a"), Color("e6e2d8"), Color("4a5a62"), Color("b98a5a")]); M.cyl(p.call(w / 2, 0.075, 0.2), 0.065, 0.15, M.mat("platre", c, 1.4, 0.8), Basis.IDENTITY, 0.085)
				if g.randf() < 0.5: bouquet(M, p.call(w / 2, 0.15, 0.2), 9, 0.10, minf(h - 0.2, 0.18))
				else: M.pose("m:calathea_orbifolia_01", p.call(w / 2, 0.10, 0.2), g.randf() * 6.0, 0.30, false)
			_:
				w = g.randf_range(0.10, 0.18); if x + w > fin: break
				var hh := minf(h - 0.06, g.randf_range(0.17, 0.29)); _n("img:produits", Transform3D(B * Basis.from_scale(Vector3(w * 0.94, hh, 0.22)), p.call(w / 2, hh / 2, 0.21)), Color8(g.randi() % 64, 0, 0))
		x += w
static func bouquet(M: Piece, p: Vector3, n: int, r: float, h: float, c := Color(0, 0, 0, 0)) -> void:
	var g := M.g; var co: Color = c if c.a > 0 else _hz(g, [Color("c81e34"), Color("f0c23a"), Color("f3eef0"), Color("d8609a"), Color("8a56b8"), Color("e8742a")])
	for i in n: var a := i * 2.4; var d := r * sqrt((i + 0.5) / n); var B := Basis(Vector3(-sin(a), 0, cos(a)).normalized(), -d * 3.4) * Basis(Vector3.UP, a); _n("fleur", Transform3D(B.scaled(Vector3.ONE * g.randf_range(1.0, 1.35)), p + Vector3(cos(a) * d, h * (1.1 - d / r * 0.35) + g.randf_range(-0.01, 0.02), sin(a) * d)), co.lerp(Color.WHITE, g.randf() * 0.2))
## un meuble de rayonnage contre un mur : montants, fond, planches, corniche et titre
static func rayon(M: Maison, p: Vector3, r: float, l: float, n: int, quoi: String, bo: Material, titre: String) -> void:
	var B := Basis(Vector3.UP, r); var H := 2.25; var pas := (H - 0.22) / n; M.b(p + B * Vector3(0, H / 2, 0.015), Vector3(l, H, 0.03), bo, false, r); var nb := maxi(1, roundi(l / 1.25)); var lt := l / nb
	for i in nb + 1: M.b(p + B * Vector3(-l / 2 + i * lt, H / 2, 0.2), Vector3(0.035, H, 0.40), bo, false, r)
	M.b(p + B * Vector3(0, 0.08, 0.19), Vector3(l, 0.16, 0.36), bo, false, r); M.b(p + B * Vector3(0, H + 0.03, 0.22), Vector3(l + 0.08, 0.07, 0.48), bo, false, r); M.b(p + B * Vector3(0, H - 0.02, 0.38), Vector3(l - 0.1, 0.012, 0.03), M.lum(Color(1.0, 0.90, 0.72), 2.4), false, r)
	for k in n:
		var y := 0.18 + k * pas; M.b(p + B * Vector3(0, y - 0.012, 0.2), Vector3(l, 0.024, 0.38), bo, false, r)
		for i in nb: garnir(M, p + B * Vector3(-l / 2 + (i + 0.5) * lt, y, 0.0), B, lt - 0.05, pas - 0.02, quoi)
	M.texte(p + B * Vector3(0, H + 0.26, 0.05), r, titre, 0.17, Color(0.95, 0.90, 0.80) if M.has_meta("sombre") else Color(0.16, 0.13, 0.11)); M.mur(p + B * Vector3(0, 1.1, 0.2), Vector3(l, 2.2, 0.42), r)
## une table d'exposition
static func table(M: Maison, p: Vector3, t: Vector3, bo: Material) -> void:
	M.b(p + Vector3(0, t.y - 0.025, 0), Vector3(t.x, 0.05, t.z), bo); M.b(p + Vector3(0, t.y - 0.09, 0), Vector3(t.x - 0.12, 0.08, t.z - 0.12), bo); for x in [-1.0, 1.0]: for z in [-1.0, 1.0]: M.b(p + Vector3(x * (t.x / 2 - 0.07), t.y / 2 - 0.03, z * (t.z / 2 - 0.07)), Vector3(0.07, t.y - 0.06, 0.07), bo)
	M.mur(p + Vector3(0, t.y / 2, 0), t)
static func _prendre(M: Maison, f: String, k: String, p: Vector3, r: float, nom: String, obj: String) -> void: M.butins.append({"p": p + Vector3(0, 0.1, 0), "n": "Prendre : " + nom, "obj": {obj: 1}, "cash": 0.0, "dur": 0.45, "bruit": 2, "type": "objet", "noeud": M.poser(f, k, p, r)})
static func batir(M: Maison) -> void:
	_lots = {}; var k := metier(M.bat); var d: Array = T[k]; var g := M.g; var W := M.W; var P := M.P; var zb := -P * 0.32; var av := P / 2; var mu := Color(d[2]); if mu.v < 0.5: M.set_meta("sombre", true)
	var bo := M.mat("bois", Color(d[3]).lightened(0.12), 0.8, 0.5); var clair := M.mat("platre", Color(0.92, 0.91, 0.88), 0.35); var fer := M.mat("", Color(0.07, 0.07, 0.08), 1, 0.4, 0.7); var mm := M.mat("platre", mu, 0.35)
	M._sol(0, 0, W, P, M.mat(d[0], Color(d[1]), 0.5, 0.45), clair, 3.0)
	for q in [[Vector2(-W / 2, -P / 2), Vector2(W / 2, -P / 2)], [Vector2(-W / 2, P / 2), Vector2(W / 2, P / 2)], [Vector2(-W / 2, -P / 2), Vector2(-W / 2, P / 2)], [Vector2(W / 2, -P / 2), Vector2(W / 2, P / 2)]]: M.cloison(q[0], q[1], 0, 3.0, mm)
	# plinthes, corniche, puis la lumière : des spots sur rail et trois suspensions
	for s in [-1.0, 1.0]: for y in [[0.07, 0.14], [2.95, 0.10]]: M.b(Vector3(s * (W / 2 - 0.075), y[0], 0), Vector3(0.03, y[1], P), clair)
	for s in [-1.0, 1.0]:
		var x: float = s * W * 0.2; M.b(Vector3(x, 2.95, (zb + av) / 2), Vector3(0.04, 0.035, av - zb - 1.2), fer)
		for i in 5: var z := zb + 1.0 + i * (av - zb - 2.0) / 4; var R := Basis(Vector3.BACK, s * 0.6); M.cyl(Vector3(x, 2.84, z), 0.045, 0.15, fer, R); M.cyl(Vector3(x, 2.84, z) + R * Vector3(0, -0.078, 0), 0.038, 0.006, M.lum(Color(1.0, 0.93, 0.80), 4.0), R)
		for i in 2: M.lampe(Vector3(x, 2.55, zb + 1.8 + i * 3.6), Color(1, 0.91, 0.78), 2.1, 6.5, i == 1 and s > 0)
	# la devanture : deux grandes vitres et leurs estrades
	for s in [-1.0, 1.0]:
		var l := W / 2 - 1.15; var c: float = s * (0.85 + l / 2); M.b(Vector3(c, 1.62, av - 0.07), Vector3(l, 1.95, 0.02), M.lum(Color(0.62, 0.78, 1.0).lerp(Color(0.05, 0.07, 0.15), M.nuit), lerpf(1.3, 0.5, M.nuit)))
		for i in 3: M.b(Vector3(c + (i - 1) * l / 2, 1.62, av - 0.10), Vector3(0.07, 2.05, 0.09), bo)
		for y in [0.62, 2.62]: M.b(Vector3(c, y, av - 0.10), Vector3(l + 0.07, 0.08, 0.10), bo)
		M.b(Vector3(c, 0.24, av - 0.40), Vector3(l, 0.48, 0.60), bo, true); _vitrine(M, k, Vector3(c, 0.48, av - 0.40), l, s)
	M.b(Vector3(0, 0.008, av - 0.75), Vector3(1.4, 0.016, 0.8), M.mat("moquette", Color(0.16, 0.16, 0.17), 0.8))
	# les rayons le long des murs
	var lg := av - 1.0 - zb - 0.5; var zc := zb + 0.35 + lg / 2; var gau := k in ["COIFFURE", "PRESSING", "PRIMEUR"]
	if not gau: rayon(M, Vector3(-W / 2 + 0.06, 0, zc), PI / 2, lg, 5, d[4], bo, d[6][0]); M._tiroir({"f": Vector3(-W / 2 + 0.55, 1.1, zc - 1.4)}, "Vider l’étagère", "salon")
	rayon(M, Vector3(W / 2 - 0.06, 0, zc + 0.9), -PI / 2, lg - 1.8, 5, d[5], bo, d[6][1]); M._tiroir({"f": Vector3(W / 2 - 0.55, 1.1, zc + 1.6)}, "Vider l’étagère", "salon")
	# le comptoir, au fond à droite
	var cp := Vector3(W * 0.24, 0, zb + 1.45); M.b(cp + Vector3(0, 0.5, 0), Vector3(2.5, 1.0, 0.6), bo, true); for i in 4: M.b(cp + Vector3(-0.93 + i * 0.62, 0.5, 0.305), Vector3(0.54, 0.76, 0.02), M.mat("bois", Color(d[3]).lightened(0.24), 0.8, 0.5))
	M.b(cp + Vector3(0, 1.02, 0), Vector3(2.62, 0.045, 0.72), M.mat("marbre", Color.WHITE, 0.6, 0.2)); M.poser("lieux", "caisse_enr", cp + Vector3(0.75, 1.04, -0.02), PI); M.butins.append({"p": cp + Vector3(0.75, 1.1, 0), "n": "Forcer la caisse", "obj": {}, "cash": float(int(g.randf_range(12, 60)) * 10), "dur": 3.5, "bruit": 14, "type": "coffre_petit"})
	M.poser("lieux", "telephone", cp + Vector3(1.14, 1.04, 0.05), PI - 0.4); M.poser("lieux", "carnet", cp + Vector3(0.42, 1.045, 0.05), 0.2); M.pose("m:bar_chair_round_01", cp + Vector3(0.5, 0, -0.75), 0.4, 1.0, false); bouquet(M, cp + Vector3(-0.95, 1.18, 0.02), 9, 0.09, 0.12); M.cyl(cp + Vector3(-0.95, 1.12, 0.02), 0.04, 0.17, M.mat("", Color(0.75, 0.82, 0.84), 1, 0.05), Basis.IDENTITY, 0.055)
	for i in 3: var q := cp + Vector3(-0.8 + i * 0.8, 0, 0); M.b(q + Vector3(0, 2.55, 0), Vector3(0.012, 0.9, 0.012), fer); M.cyl(q + Vector3(0, 2.05, 0), 0.14, 0.14, M.mat("", mu.darkened(0.45), 1, 0.35), Basis.IDENTITY, 0.05); M.cyl(q + Vector3(0, 1.975, 0), 0.05, 0.03, M.lum(Color(1, 0.88, 0.66), 4.0))
	_milieu(M, k, bo, fer, zb, av, W)
	# l'arrière-boutique
	M.cloison(Vector2(-W / 2, zb), Vector2(W / 2, zb), 0, 3.0, mm, [[W * 0.3, 0.95, 2.1]]); M.huis(Vector2(-W / 2, zb), Vector2(W / 2, zb), W * 0.3, 0.95, 2.1, Color(d[3]).lightened(0.2)); M.lampe(Vector3(0, 2.6, (zb - P / 2) / 2), Color(0.95, 0.96, 1.0), 1.4, 5.5); M.b(Vector3(0, 2.96, (zb - P / 2) / 2), Vector3(1.3, 0.06, 0.16), M.lum(Color(0.95, 0.97, 1.0), 2.4))
	var ar := -P / 2 + 0.06; var pl := M.mat("metal", Color(0.62, 0.64, 0.67), 0.6, 0.4, 0.7)
	for y in 4: M.b(Vector3(-W / 2 + 1.75, 0.18 + y * 0.6, ar + 0.24), Vector3(3.2, 0.03, 0.46), pl); garnir(M, Vector3(-W / 2 + 1.75, 0.195 + y * 0.6, ar), Basis.IDENTITY, 3.1, 0.55, ["souliers", "boites", d[4] if d[4] not in ["pots", "vases"] else "boites", "souliers"][y])
	for x in 3: for z in [0.02, 0.45]: M.b(Vector3(-W / 2 + 0.17 + x * 1.58, 1.1, ar + z), Vector3(0.04, 2.2, 0.04), pl)
	M.mur(Vector3(-W / 2 + 1.75, 1.1, ar + 0.24), Vector3(3.2, 2.2, 0.48)); M.pose("cardboard_box_01", Vector3(0.7, 0, ar + 0.5), 0.2, 1.2); M.pose("cardboard_box_01", Vector3(0.72, 0.42, ar + 0.5), 0.7, 0.9, false); M.pose("hand_truck", Vector3(1.6, 0, ar + 0.35), 0.0); M._coffre(Vector3(W / 2 - 0.6, 0, ar + 0.45), 0)
	M.butins.append({"p": Vector3(-W / 2 + 1.6, 0.8, ar + 0.7), "n": "Fouiller la réserve", "obj": {_hz(g, d[7]): 1}, "cash": 0.0, "dur": 2.6, "bruit": 7, "type": "tiroir"}); _finir(M)
static func metier(o: Dictionary) -> String: var n: String = str(o.get("nom", "")); return n if T.has(n) else T.keys()[absi(int(o.get("id", 0))) % T.size()]
## ce qui est montré derrière la vitre
static func _vitrine(M: Maison, k: String, p: Vector3, l: float, s: float) -> void:
	var g := M.g
	match k:
		"VÉLOS": _n("velo", Transform3D(Basis(Vector3.UP, PI / 2), p + Vector3(0, 0, 0)), Color("b5202a") if s < 0 else Color("1f5f8a"))
		"FLEURS", "PRIMEUR": for i in 4: M.cyl(p + Vector3(-l / 2 + (i + 0.5) * l / 4, 0.15, 0), 0.10, 0.30, M.mat("metal", Color(0.75, 0.77, 0.78), 0.5, 0.35, 0.8), Basis.IDENTITY, 0.13); bouquet(M, p + Vector3(-l / 2 + (i + 0.5) * l / 4, 0.30, 0), 18, 0.17, 0.26)
		"ANTIQUITÉS": M.pose("horse_statue_01", p + Vector3(-l * 0.28, 0, 0), 0.4, 1.4, false); M.pose("ceramic_vase_01", p + Vector3(l * 0.22, 0, 0.05), 0.0, 1.2, false); M.pose("standing_picture_frame_01", p + Vector3(0, 0, -0.1), PI, 1.3, false)
		"MUSIQUE": for x in [-0.28, 0.28]: M.poser("commerces", "guitare", p + Vector3(x * l, 0.45, 0), PI, 1.0)
		"CHAUSSURES": for i in 4: M.poser("commerces", "baskets", p + Vector3(-l / 2 + (i + 0.5) * l / 4, 0, 0), PI + 0.4)
		"PRESSING", "MERCERIE": M.poser("commerces", "mannequin", p + Vector3(0, 0, 0), PI); garnir(M, p + Vector3(-l * 0.25, 0, -0.2), Basis.IDENTITY, l * 0.4, 0.3, "tissus")
		"COIFFURE": garnir(M, p + Vector3(0, 0, -0.25), Basis.IDENTITY, l - 0.2, 0.4, "flacons")
		_: var q: String = T[k][4]; for y in 2: M.b(p + Vector3(0, 0.17 + y * 0.0 if y else 0.0, -0.1 - y * 0.12), Vector3(l * 0.9, 0.34 if y else 0.02, 0.22), M.mat("bois", Color(T[k][3]).lightened(0.3), 0.8, 0.5)); garnir(M, p + Vector3(0, 0.34 if y else 0.01, -0.45 + (0.16 if y == 0 else 0.0)), Basis.IDENTITY, l * 0.88, 0.36, q)
## le milieu de la salle, selon le métier
static func _milieu(M: Maison, k: String, bo: Material, fer: Material, zb: float, av: float, W: float) -> void:
	var g := M.g; var z0 := zb + 3.3; var c := Vector3(-0.35, 0, z0)
	match k:
		"COIFFURE":
			M.sonde(Vector3(0, 1.5, (zb + av) / 2), Vector3(W, 3.0, av - zb), Color(0.9, 0.86, 0.8), 0.5); var xg := -W / 2 + 0.06; M.b(Vector3(xg + 0.24, 0.80, z0), Vector3(0.48, 0.05, 4.6), M.mat("marbre_noir", Color(0.85, 0.85, 0.85), 0.7, 0.12)); M.b(Vector3(xg + 0.2, 0.42, z0), Vector3(0.4, 0.72, 4.6), bo, true)
			for i in 3:
				var z := z0 - 1.55 + i * 1.55; M.b(Vector3(xg + 0.02, 1.62, z), Vector3(0.04, 1.3, 1.02), fer); M.b(Vector3(xg + 0.045, 1.62, z), Vector3(0.008, 1.2, 0.92), M.mat("", Color(0.72, 0.75, 0.78), 1, 0.04, 1.0)); for s in [-1.0, 1.0]: M.b(Vector3(xg + 0.05, 1.62, z + s * 0.56), Vector3(0.04, 1.1, 0.04), M.lum(Color(1.0, 0.92, 0.80), 3.0))
				M.pose("m:siege_barbier", Vector3(xg + 1.35, 0, z), -PI / 2, 1.0, false); M.mur(Vector3(xg + 1.35, 0.6, z), Vector3(0.6, 1.2, 0.6)); garnir(M, Vector3(xg + 0.0, 0.825, z), Basis(Vector3.UP, PI / 2), 0.7, 0.4, "flacons")
		"PRESSING":
			for i in 4: M.poser("commerces", "lave_linge", Vector3(-W / 2 + 0.42, 0, zb + 0.9 + i * 0.75), PI / 2)
			M.mur(Vector3(-W / 2 + 0.4, 0.55, zb + 2.0), Vector3(0.7, 1.1, 3.0)); for i in 2: M.poser("commerces", "sechoir", Vector3(-W / 2 + 0.42, 0, zb + 3.95 + i * 0.8), PI / 2)
			M.mur(Vector3(-W / 2 + 0.4, 1, zb + 4.35), Vector3(0.7, 2, 1.6))
			for i in 2: M.poser("commerces", "portant", c + Vector3(0.1, 0, -0.5 + i * 1.7), 0.0); M.mur(c + Vector3(0.1, 0.8, -0.5 + i * 1.7), Vector3(1.7, 1.6, 0.6))
		"PRIMEUR":
			for r in 2:
				for i in 5: for e in 3: _cagette(M, Vector3(-W / 2 + 0.40 + e * 0.50 if r == 0 else -0.55 + e * 0.5, 0.92 - e * 0.20, zb + 1.2 + i * 0.95) if r == 0 or i > 1 else Vector3.INF, (i * 3 + e + r * 4) % 8, bo)
			M.mur(Vector3(-W / 2 + 0.85, 0.5, zb + 3.1), Vector3(1.6, 1.0, 4.8)); M.mur(Vector3(-0.05, 0.5, zb + 4.05), Vector3(1.55, 1.0, 2.9))
		"FLEURS":
			for r in 3: for i in 5: var p := c + Vector3(-1.1 + i * 0.52, 0.0, -0.7 + r * 0.45); M.b(p + Vector3(0, 0.12 + (2 - r) * 0.12, 0), Vector3(0.52, 0.24 + (2 - r) * 0.24, 0.45), bo); M.cyl(p + Vector3(0, 0.40 + (2 - r) * 0.24, 0), 0.10, 0.30, M.mat("metal", Color(0.72, 0.75, 0.74), 0.5, 0.35, 0.8), Basis.IDENTITY, 0.14); bouquet(M, p + Vector3(0, 0.55 + (2 - r) * 0.24, 0), 16, 0.18, 0.26)
			M.mur(c + Vector3(-0.05, 0.6, -0.25), Vector3(2.6, 1.2, 1.4)); for x in [-2.3, 1.9]: M.cyl(c + Vector3(x, 0.17, 1.3), 0.15, 0.34, M.mat("platre", Color("a8583a"), 1.4, 0.8), Basis.IDENTITY, 0.20); M.pose("m:pachira_aquatica_01", c + Vector3(x, 0.26, 1.3), x, 1.0, false)
		"VÉLOS":
			for i in 4: _n("velo", Transform3D(Basis(Vector3.UP, 0.35), c + Vector3(-1.35 + i * 0.75, 0, 0.1)), [Color("20242a"), Color("c8571e"), Color("3a7a4a"), Color("d8d2c2")][i]); M.b(c + Vector3(-1.35 + i * 0.75 - 0.18, 0.12, -0.42), Vector3(0.06, 0.24, 0.3), fer)
			M.mur(c + Vector3(-0.2, 0.5, 0.1), Vector3(2.8, 1.0, 1.7)); M.pose("tool_cart", Vector3(-0.35, 0, zb + 0.55), 0.0)
		"MUSIQUE":
			for r in 2:   # les bacs à disques
				var p := c + Vector3(0, 0, -0.7 + r * 1.5); M.b(p + Vector3(0, 0.45, 0), Vector3(2.4, 0.9, 0.72), bo, true); for i in 4: M.b(p + Vector3(-1.19 + i * 0.793, 1.0, 0), Vector3(0.02, 0.22, 0.72), bo)
				for s in [-0.36, 0.36]: M.b(p + Vector3(0, 1.0, s), Vector3(2.4, 0.22, 0.02), bo)
				for i in 3: for n in 26: _cube(p + Vector3(-0.79 + i * 0.793, 1.06, -0.32 + n * 0.0245), Vector3(0.31, 0.31, 0.006), Basis(Vector3.RIGHT, -0.18 + g.randf() * 0.05), _teinte(g, 0.55, 0.7))
			for i in 4: _prendre(M, "commerces", "guitare", Vector3(-0.9 + i * 0.5, 1.55, zb + 0.13), 0.0, "guitare", "guitare") if i == 1 else M.poser("commerces", "guitare", Vector3(-0.9 + i * 0.5, 1.55, zb + 0.13), 0.0)
		"ANTIQUITÉS":
			M._tapis(c, Vector2(3.0, 2.0)); M.pose("ArmChair_01", c + Vector3(-1.0, 0, 0.7), 2.6); M.pose("treasure_chest", c + Vector3(0.9, 0, 0.8), -0.5, 0.8); M.pose("CoffeeTable_01", c + Vector3(0, 0, -0.1), 0.0); M._objet("brass_vase_01", c + Vector3(0, Maison.mesh("CoffeeTable_01").get_aabb().end.y, -0.1), 0, "Vase ancien", {"pieces_or": 1}, 0)
			M.pose("GothicCommode_01", Vector3(-0.3, 0, zb + 0.45), 0.0); M.pose("vintage_grandfather_clock_01", Vector3(-W * 0.39, 0, zb + 0.35), 0.0); M.pose("Chandelier_01", c + Vector3(0, 3.0 - Maison.mesh("Chandelier_01").get_aabb().end.y, 0), 0, 1.0, false); for i in 2: M._tableau(Vector3(-0.7 + i * 0.85, 1.95, zb + 0.08), 0.0)
		"CRÊPERIE", "TRAITEUR":
			for i in 3:
				var p := Vector3(-W / 2 + 1.75 + (i % 2) * 1.9, 0, zb + 1.6 + i * 1.75); M.cyl(p + Vector3(0, 0.735, 0), 0.34, 0.03, M.mat("marbre", Color(0.95, 0.94, 0.92), 0.7, 0.2)); M.cyl(p + Vector3(0, 0.37, 0), 0.028, 0.72, fer); M.cyl(p + Vector3(0, 0.012, 0), 0.22, 0.024, fer); M.mur(p + Vector3(0, 0.4, 0), Vector3(0.6, 0.8, 0.6)); for s in [-1.0, 1.0]: M.pose("m:tolix", p + Vector3(0, 0, s * 0.62), 0.0 if s < 0 else PI, 1.0, false)
				M.poser("lieux", "gobelet", p + Vector3(0.12, 0.75, 0.1)); M.pose("m:gateau" if k == "TRAITEUR" else "m:gaufre", p + Vector3(-0.08, 0.75, -0.05), 0.3, 1.0, false)
			for i in 2: M.poser("commerces", ["patisseries", "croissants"][i], Vector3(W * 0.24 - 0.55 + i * 0.62 - 0.2, 1.045, zb + 1.5), PI)
		"CHAUSSURES":
			M._tapis(c, Vector2(2.6, 1.8)); M.mou(c + Vector3(0, 0.34, 0.25), Vector3(1.6, 0.16, 0.5), M.mat("cuir", Color(0.45, 0.26, 0.18), 1.0, 0.45)); M.b(c + Vector3(0, 0.20, 0.25), Vector3(1.5, 0.14, 0.42), bo); for x in [-0.65, 0.65]: M.b(c + Vector3(x, 0.07, 0.25), Vector3(0.06, 0.14, 0.36), fer)
			M.mur(c + Vector3(0, 0.3, 0.25), Vector3(1.6, 0.6, 0.5)); for i in 3: var q := c + Vector3(-1.0 + i * 1.0, 0, -1.2); var h := 0.5 + (i % 2) * 0.25; M.b(q + Vector3(0, h / 2, 0), Vector3(0.5, h, 0.5), M.mat("", Color(0.92, 0.91, 0.89), 1, 0.3), true); _prendre(M, "commerces", "baskets", q + Vector3(0, h, 0), 0.5, "baskets de collection", "baskets") if i == 1 else M.poser("commerces", "baskets", q + Vector3(0, h, 0), 0.5)
		_:   # deux tables d'exposition, garnies des deux côtés
			for r in 2:
				var p := c + Vector3(0, 0, -0.75 + r * 1.75); table(M, p, Vector3(2.2, 0.82, 0.9), bo)
				var q: String = {"LIBRAIRIE": "piles", "PHOTO": "photo", "OPTIQUE": "lunettes", "MERCERIE": "tissus", "QUINCAILLERIE": "pots_peinture", "JOUETS": "jouets"}.get(k, "produits")
				if q == "piles":
					for i in 6: for s in [-0.2, 0.2]: var co := _teinte(g, 0.5, 0.6); var n := g.randi_range(2, 7); for y in n: _cube(p + Vector3(-0.88 + i * 0.35, 0.836 + y * 0.032, s), Vector3(0.16, 0.029, 0.23), Basis(Vector3.UP, g.randf_range(-0.06, 0.06)), co); _cube(p + Vector3(-0.88 + i * 0.35, 0.8175 + y * 0.032, s), Vector3(0.15, 0.004, 0.22), Basis.IDENTITY, Color("efe8d8"))
				else: for s in [0.0, PI]: garnir(M, p + Vector3(0, 0.82, 0), Basis(Vector3.UP, s), 2.0, 0.30, q)
			if k == "LIBRAIRIE": M.pose("mid_century_lounge_chair", Vector3(-W / 2 + 1.2, 0, av - 1.35), 2.4); M.pose("ladder_sectioned_01", Vector3(-0.6, 0, zb + 0.25), 0.0, 0.8, false)
	if not k in ["ANTIQUITÉS", "MUSIQUE", "VÉLOS", "LIBRAIRIE"]: M._tableau(Vector3(-W * 0.38, 1.75, zb + 0.08), 0.0)
	if k in ["PHOTO", "JOUETS", "LIBRAIRIE"]: _prendre(M, "commerces", {"PHOTO": "photo", "JOUETS": "console", "LIBRAIRIE": "tablette"}[k], Vector3(W * 0.24 - 0.35, 1.045, zb + 1.5), 0.3, {"PHOTO": "appareil photo", "JOUETS": "console", "LIBRAIRIE": "liseuse"}[k], {"PHOTO": "photo", "JOUETS": "console", "LIBRAIRIE": "tablette"}[k])
static func _cagette(M: Maison, p: Vector3, i: int, bo: Material) -> void:
	if p == Vector3.INF: return
	var g := M.g; var c: Color = [Color(0.72, 0.09, 0.06), Color(0.92, 0.46, 0.06), Color(0.42, 0.62, 0.14), Color(0.86, 0.74, 0.16), Color(0.45, 0.07, 0.16), Color(0.24, 0.40, 0.12), Color(0.55, 0.36, 0.18), Color(0.80, 0.24, 0.10)][i]; var r: float = [0.040, 0.044, 0.042, 0.045, 0.030, 0.038, 0.036, 0.032][i]
	M.b(p, Vector3(0.48, 0.03, 0.86), bo); M.b(Vector3(p.x, p.y / 2 - 0.02, p.z), Vector3(0.44, p.y - 0.04, 0.82), M.mat("", Color(0.17, 0.28, 0.17), 1, 0.7)); for s in [-1.0, 1.0]: M.b(p + Vector3(0, 0.06, s * 0.42), Vector3(0.48, 0.13, 0.02), bo); M.b(p + Vector3(s * 0.23, 0.06, 0), Vector3(0.02, 0.13, 0.86), bo)
	var x := -0.19
	while x < 0.2:
		var z := -0.38
		while z < 0.39: _n("boule", Transform3D(Basis(Vector3(g.randf(), 1, g.randf()).normalized(), g.randf() * 6) * Basis.from_scale(Vector3(r, r * 0.92, r)), p + Vector3(x + g.randf_range(-0.006, 0.006), 0.03 + r + g.randf_range(0, 0.035), z)), c.lerp(Color(minf(c.r * 1.25, 1), c.g * 0.8, c.b), g.randf()).lightened(g.randf() * 0.1)); z += r * 2.05
		x += r * 2.05
	M.b(p + Vector3(0.245, 0.09, 0), Vector3(0.006, 0.09, 0.16), M.mat("", Color(0.10, 0.10, 0.11), 1, 0.8)); M.texte(p + Vector3(0.25, 0.09, 0), PI / 2, ["2 €", "3 €", "2 €", "4 €", "5 €", "2 €", "1 €", "3 €"][i], 0.06, Color(0.96, 0.94, 0.88))

# ───── l'église Saint-Aubin (appelée par Maison._eglise)
const VITRAIL := "shader_type spatial; render_mode cull_disabled; uniform float jour; uniform vec3 teinte : source_color; vec2 h2(vec2 p){ return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); } void fragment(){ vec2 u = (UV - 0.5) * vec2(1.2, 3.2); float y = -u.y; float arc = y > 0.7 ? length(vec2(abs(u.x) + 0.6, y - 0.7)) - 1.2 : abs(u.x) - 0.6; if (arc > 0.0) discard; vec2 g = u * 7.0; vec2 n = floor(g); float a = 9.0; float b = 9.0; vec2 id = vec2(0.0); for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) { vec2 c = n + vec2(float(i), float(j)); vec2 o = c + 0.15 + 0.7 * h2(c); float d = length(g - o); if (d < a) { b = a; a = d; id = c; } else if (d < b) b = d; } float r = h2(id).x; vec3 c = r < 0.3 ? vec3(0.05, 0.12, 0.62) : (r < 0.5 ? vec3(0.62, 0.04, 0.05) : (r < 0.68 ? vec3(0.85, 0.52, 0.06) : (r < 0.82 ? vec3(0.06, 0.40, 0.16) : teinte))); float ro = length(u - vec2(0.0, -0.75)); if (ro < 0.34) c = mix(vec3(0.95, 0.72, 0.2), vec3(0.65, 0.06, 0.10), step(0.5, fract(atan(u.x, u.y + 0.75) * 1.909 + ro * 2.0))); float pl = smoothstep(0.03, 0.09, b - a) * smoothstep(0.0, 0.03, -arc) * smoothstep(0.0, 0.012, abs(ro - 0.34)) * smoothstep(0.0, 0.012, abs(fract(y * 1.25) - 0.5) - 0.006); c *= 0.75 + 0.5 * h2(id + 3.0).y; ALBEDO = c * 0.25 * pl; EMISSION = c * pl * mix(0.10, 1.9, jour); ROUGHNESS = 0.15; }"
static func eglise(M: Maison) -> void:
	var W := M.W; var P := M.P; var H := 8.5; var pi := M.mat("pierre", Color(0.90, 0.86, 0.78), 0.28, 0.85); var ner := M.mat("pierre", Color(0.97, 0.93, 0.85), 0.5, 0.8); var bo := M.mat("bois", Color(0.42, 0.29, 0.19), 0.7, 0.5); var orr := M.mat("", Color(0.80, 0.60, 0.26), 1, 0.28, 0.95); var g := M.g
	M._sol(0, 0, W, P, M.mat("marbre", Color(0.80, 0.74, 0.64), 0.5, 0.35), pi, H)
	for q in [[Vector2(-W / 2, -P / 2), Vector2(W / 2, -P / 2)], [Vector2(-W / 2, P / 2), Vector2(W / 2, P / 2)], [Vector2(-W / 2, -P / 2), Vector2(-W / 2, P / 2)], [Vector2(W / 2, -P / 2), Vector2(W / 2, P / 2)]]: M.cloison(q[0], q[1], 0, H, pi)
	var tr := 5; var pas := (P - 3.0) / tr; var z0 := P / 2 - 1.5; var xc := W * 0.36
	for i in tr + 1:   # les colonnes en faisceau, leurs chapiteaux, et les arcs brisés qui partent dessus
		var z := z0 - i * pas
		for s in [-1.0, 1.0]:
			var p := Vector3(s * xc, 0, z); M.cyl(p + Vector3(0, 2.3, 0), 0.24, 4.6, ner); for k in 4: var a := k * PI / 2 + PI / 4; M.cyl(p + Vector3(cos(a) * 0.23, 2.3, sin(a) * 0.23), 0.075, 4.6, ner)
			M.b(p + Vector3(0, 0.16, 0), Vector3(0.78, 0.32, 0.78), ner); M.cyl(p + Vector3(0, 0.38, 0), 0.36, 0.12, ner); M.cyl(p + Vector3(0, 4.68, 0), 0.30, 0.30, ner, Basis.IDENTITY, 0.44); M.b(p + Vector3(0, 4.88, 0), Vector3(0.94, 0.12, 0.94), ner); M.mur(p + Vector3(0, 2, 0), Vector3(0.75, 4, 0.75))
			_arc(M, p + Vector3(0, 4.94, 0), Vector3(-s * xc, 4.94, z), 3.2, 0.26, ner, true); _arc(M, p + Vector3(0, 4.94, 0), Vector3(s * W / 2, 4.94, z), 1.0, 0.20, ner, true)
			if i < tr: _arc(M, p + Vector3(0, 4.94, 0), Vector3(s * xc, 4.94, z - pas), 1.9, 0.24, ner, false); _arc(M, p + Vector3(0, 4.94, 0), Vector3(-s * xc, 4.94, z - pas), 3.3, 0.15, ner, true)
	var sh := Shader.new(); sh.code = VITRAIL
	for i in tr:   # les vitraux entre les colonnes
		for s in [-1.0, 1.0]:
			var p := Vector3(s * (W / 2 - 0.07), 3.6, z0 - (i + 0.5) * pas); _verriere(M, sh, p, -s * PI / 2, 1.5, 3.6, [Color(0.5, 0.75, 0.95), Color(0.9, 0.85, 0.6), Color(0.55, 0.2, 0.6)][i % 3], ner)
			if M.nuit < 0.6: M.lampe(p + Vector3(-s * 1.4, -0.8, 0), [Color(0.75, 0.80, 1.0), Color(1.0, 0.85, 0.65), Color(0.95, 0.75, 0.95)][i % 3], 1.3 * (1.0 - M.nuit), 5.0)
	var zf := -P / 2; _verriere(M, sh, Vector3(0, 4.9, zf + 0.07), 0.0, 2.6, 5.4, Color(0.55, 0.75, 0.95), ner)
	# les bancs, l'allée et son tapis
	for s in [-1.0, 1.0]:
		for i in 7:
			var p := Vector3(s * 2.15, 0, P * 0.26 - i * 1.25); M.b(p + Vector3(0, 0.45, 0), Vector3(2.6, 0.045, 0.38), bo); M.b(p + Vector3(0, 0.74, 0.20), Vector3(2.6, 0.50, 0.035), bo); M.b(p + Vector3(0, 1.0, 0.20), Vector3(2.6, 0.05, 0.07), bo); M.b(p + Vector3(0, 0.80, 0.29), Vector3(2.5, 0.03, 0.16), bo); M.b(p + Vector3(0, 0.14, 0.50), Vector3(2.5, 0.05, 0.16), bo)
			for e in [-1.32, 1.32]: M.b(p + Vector3(e, 0.50, 0.05), Vector3(0.06, 1.0, 0.50), bo); M.b(p + Vector3(e, 1.02, 0.05), Vector3(0.08, 0.05, 0.54), bo)
			M.mur(p + Vector3(0, 0.5, 0.05), Vector3(2.7, 1.0, 0.5))
	M.b(Vector3(0, 0.008, 0.6), Vector3(1.3, 0.016, P - 4.5), M.mat("moquette", Color(1.0, 0.16, 0.18), 0.7, 0.95))
	# le chœur : deux marches, l'autel nappé, la croix dorée, le retable, les cierges
	var za := zf + 2.6; for k in 2: M.b(Vector3(0, 0.08 + k * 0.16, zf + 2.0 - k * 0.2), Vector3(7.0 - k * 1.0, 0.16, 4.0 - k * 0.8), ner)
	M.b(Vector3(0, 0.80, za - 0.7), Vector3(2.4, 0.96, 0.85), M.mat("marbre", Color(0.96, 0.95, 0.92), 0.5, 0.2), true); M.b(Vector3(0, 1.30, za - 0.7), Vector3(2.62, 0.05, 1.0), M.mat("marbre", Color(0.96, 0.95, 0.92), 0.5, 0.2)); M.b(Vector3(0, 1.333, za - 0.7), Vector3(2.3, 0.012, 1.02), M.mat("rideau", Color(0.95, 0.94, 0.90), 1.2, 0.95)); for s in [-1.0, 1.0]: M.b(Vector3(0, 1.20, za - 0.7 + s * 0.512), Vector3(2.3, 0.26, 0.012), M.mat("rideau", Color(0.95, 0.94, 0.90), 1.2, 0.95))
	M.b(Vector3(0, 2.05, zf + 0.75), Vector3(0.09, 1.55, 0.06), orr); M.b(Vector3(0, 2.38, zf + 0.75), Vector3(0.80, 0.09, 0.06), orr); M.b(Vector3(0, 0.80, zf + 0.55), Vector3(3.4, 1.0, 0.5), bo, true); M.b(Vector3(0, 1.32, zf + 0.55), Vector3(3.6, 0.06, 0.62), orr)
	for x in [-1.35, -1.0, 1.0, 1.35]: _cierge(M, Vector3(x, 1.35, zf + 0.60), 0.30 + 0.08 * (2.0 - absf(x)), orr)
	for x in [-0.95, 0.95]: _cierge(M, Vector3(x, 1.34, za - 0.7), 0.22, orr)
	for s in [-1.0, 1.0]:   # les brûloirs à cierges, le long des bas-côtés
		var p := Vector3(s * (W / 2 - 0.55), 0, zf + 5.0); M.cyl(p + Vector3(0, 0.45, 0), 0.03, 0.9, orr); M.cyl(p + Vector3(0, 0.02, 0), 0.22, 0.04, orr); for k in 3: M.b(p + Vector3(0, 0.88 + k * 0.10, 0), Vector3(0.24 - k * 0.07, 0.02, 0.9 - k * 0.15), orr)
		for k in 9: var q := p + Vector3(s * -0.08, 0.89, -0.40 + k * 0.10); M.cyl(q + Vector3(0, 0.05, 0), 0.012, 0.10, M.mat("", Color(0.94, 0.90, 0.80), 1, 0.6)); if k % 3 != 1: _flamme(M, q + Vector3(0, 0.115, 0))
		M.lampe(p + Vector3(-s * 0.3, 1.3, 0), Color(1.0, 0.66, 0.32), 1.5, 4.5); M.mur(p + Vector3(0, 0.6, 0), Vector3(0.3, 1.2, 0.9))
	# le confessionnal, le bénitier, la chaire
	var cf := Vector3(-W / 2 + 0.62, 0, P / 2 - 2.6); M.b(cf + Vector3(0, 1.15, 0), Vector3(1.0, 2.3, 2.6), bo, true); M.b(cf + Vector3(0, 2.36, 0), Vector3(1.16, 0.12, 2.8), bo); for k in 3: M._drape(cf + Vector3(0.52, 1.10, (k - 1) * 0.84), 0.66, 1.7, PI / 2, _pourpre(M))
	for k in 4: M.b(cf + Vector3(0.53, 1.12, -1.26 + k * 0.84), Vector3(0.08, 2.2, 0.10), bo)
	var be := Vector3(1.6, 0, P / 2 - 1.3); M.cyl(be + Vector3(0, 0.42, 0), 0.13, 0.84, ner); M.cyl(be + Vector3(0, 0.92, 0), 0.20, 0.20, ner, Basis.IDENTITY, 0.36); M.cyl(be + Vector3(0, 1.0, 0), 0.29, 0.02, M.mat("", Color(0.16, 0.22, 0.24), 1, 0.03)); M.mur(be + Vector3(0, 0.5, 0), Vector3(0.6, 1.0, 0.6))
	for i in 3: M._tableau(Vector3(W / 2 - 0.10, 1.35, z0 - (i + 0.5) * pas), -PI / 2, 1)
	for i in 3: var l := Vector3(0, 5.2, P * 0.27 - i * P * 0.26); M.pose("Chandelier_01", l - Vector3(0, Maison.mesh("Chandelier_01").get_aabb().end.y, 0), 0, 1.0, false); M.b(l + Vector3(0, 1.5, 0), Vector3(0.015, 3.0, 0.015), orr); M.lampe(l - Vector3(0, 0.9, 0), Color(1, 0.82, 0.58), 3.0, 9.5, i == 1)
	M.lampe(Vector3(0, 3.0, zf + 2.6), Color(1.0, 0.76, 0.46), 2.4, 6.5)
	for x in [-0.6, 0.6]: M._objet("brass_vase_01", Vector3(x, 1.34, za - 0.75), 0, "Vase en vermeil", {"pieces_or": 1}, 0)
	M._objet("brass_vase_01", Vector3(1.9, 0.33, zf + 1.4), 0, "Chandelier d’argent", {"pieces_or": 1}, 0, 1.4)
	var tc := Vector3(-1.6, 0, P / 2 - 1.2); M.b(tc + Vector3(0, 0.5, 0), Vector3(0.34, 1.0, 0.34), bo, true); M.b(tc + Vector3(0, 1.02, 0), Vector3(0.40, 0.05, 0.40), orr); M.b(tc + Vector3(0, 1.048, 0), Vector3(0.12, 0.006, 0.02), M.mat("", Color(0.02, 0.02, 0.02))); M.butins.append({"p": tc + Vector3(0, 1.0, 0), "n": "Vider le tronc", "obj": {"monnaie": 1}, "cash": 60.0, "dur": 2.5, "bruit": 10, "type": "tiroir"})
static func _pourpre(M: Maison) -> StandardMaterial3D:
	var m := Piece.mat("rideau", Color(0.301, 0.05, 0.09), 1.0, 0.9); if not m.has_meta("v"): m.set_meta("v", true); M._velouter(m, Color(0.36, 0.05, 0.10))
	return m
## un arc brisé entre deux appuis ; f sa flèche ; moitie : jusqu'à la clef seulement (l'autre côté fait le reste)
static func _arc(M: Maison, a: Vector3, z: Vector3, f: float, e: float, m: Material, moitie: bool) -> void:
	var n := 9 if moitie else 16; var pr := a
	for i in n:
		var t := float(i + 1) / 9.0 * 0.5 if moitie else float(i + 1) / 16.0; var u := 1.0 - absf(1.0 - 2.0 * t); var q := a.lerp(z, t) + Vector3(0, f * sqrt(maxf(0.0, 1.0 - pow(1.0 - u, 2.2))), 0)
		var d := q - pr; var B := Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT); M.cyl((pr + q) / 2, e / 2, d.length() + 0.05, m, B * Basis(Vector3.RIGHT, PI / 2)); pr = q
static func _verriere(M: Maison, sh: Shader, p: Vector3, r: float, l: float, h: float, c: Color, ner: Material) -> void:
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(l, h); n.mesh = q; var a := ShaderMaterial.new(); a.shader = sh; a.set_shader_parameter("jour", 1.0 - M.nuit); a.set_shader_parameter("teinte", c); n.material_override = a; n.position = p; n.rotation.y = r; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; M.add_child(n)
	var B := Basis(Vector3.UP, r); var kx := l / 1.2; var ky := h / 3.2; M.b(p + B * Vector3(0, -h / 2 - 0.05, 0.08), Vector3(l + 0.34, 0.14, 0.30), ner, false, r)
	for s in [-1.0, 1.0]:
		M.b(p + B * Vector3(s * (l / 2 + 0.05), (-1.6 + 0.7) / 2 * ky, 0.05), Vector3(0.16, 2.3 * ky, 0.16), ner, false, r)
		var pr := Vector3(s * 0.6 * kx, 0.7 * ky, 0.05)
		for i in 7: var an := (i + 1) / 7.0 * PI / 3; var z := Vector3(s * (cos(an) * 1.2 - 0.6) * kx, (0.7 + sin(an) * 1.2) * ky, 0.05); var d := z - pr; M.cyl(p + B * ((pr + z) / 2), 0.085, d.length() + 0.05, ner, B * Basis(Vector3.BACK, atan2(-d.x, d.y))); pr = z
static func _flamme(M: Maison, p: Vector3) -> void: M.cyl(p, 0.007, 0.026, M.lum(Color(1.0, 0.70, 0.28), 7.0), Basis.IDENTITY, 0.001)
static func _cierge(M: Maison, p: Vector3, h: float, orr: Material) -> void: M.cyl(p + Vector3(0, 0.02, 0), 0.07, 0.04, orr); M.cyl(p + Vector3(0, 0.13, 0), 0.016, 0.2, orr); M.cyl(p + Vector3(0, 0.235, 0), 0.05, 0.015, orr); M.cyl(p + Vector3(0, 0.24 + h / 2, 0), 0.018, h, M.mat("", Color(0.94, 0.90, 0.80), 1, 0.6)); _flamme(M, p + Vector3(0, 0.255 + h, 0))
