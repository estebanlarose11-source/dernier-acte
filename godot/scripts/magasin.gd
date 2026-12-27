class_name Magasin extends Salle
## Les commerces ordinaires de la ville où l'on entre : bars, pharmacies, supérettes. Il y en a dans tous les quartiers (Ville.magasins).
## Ici, seulement ce qui se voit et où sont les choses ; ce qu'on y fait est dans Sorties.
const NOMS := {
	"s_bar": [["BAR DE L’ANCRE", "24405a"], ["LE PERROQUET", "2f6a45"], ["LE MINUIT", "1d1b3a"], ["CHEZ NÉNESSE", "7a2a1e"], ["LE COUP DU SOIR", "5a3a1c"], ["BAR DES SPORTS", "1f5a34"]],
	"s_pharma": [["PHARMACIE DU CANAL", "17803f"], ["PHARMACIE DU MARCHÉ", "1f7a58"], ["PHARMACIE DES ARTS", "0f6a3c"], ["GRANDE PHARMACIE", "138a4a"]],
	"s_market": [["PROXI VALMÈRE", "c0451c"], ["LE PETIT MARCHÉ", "2f7a2c"], ["MARCHÉ 7 / 7", "b01f2c"], ["AU COIN DE LA RUE", "1d5f9a"]]}
const STOCK := 3
const PROD := "shader_type spatial; uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; varying vec3 q; varying vec3 n; varying flat vec2 c; void vertex(){ q = VERTEX; n = NORMAL; c = INSTANCE_CUSTOM.xy; } void fragment(){ vec2 u = abs(n.z) > 0.5 ? vec2(q.x * sign(n.z), -q.y) + 0.5 : (abs(n.x) > 0.5 ? vec2(0.05 + 0.1 * (q.z + 0.5), 0.5 - q.y) : vec2(0.05 + 0.1 * (q.x + 0.5), 0.05)); ALBEDO = texture(tex, (c + clamp(u, 0.02, 0.98)) / 8.0).rgb; ROUGHNESS = 0.5; }"
const FIOLE := "shader_type spatial; uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; varying vec3 q; varying flat vec2 c; void vertex(){ q = VERTEX; c = INSTANCE_CUSTOM.xy; } void fragment(){ vec3 a = COLOR.rgb; ROUGHNESS = 0.08; if (q.y > 0.18 && q.y < 0.46 && length(q.xz) > 0.12) { float u = fract(atan(q.x, q.z) / 6.2832 * 2.0 + 0.5); a = mix(vec3(0.9, 0.87, 0.78), texture(tex, (c + vec2(u, clamp((0.46 - q.y) / 0.28, 0.02, 0.98))) / 8.0).rgb, 0.75); ROUGHNESS = 0.6; } if (q.y > 0.9) { a = vec3(0.10, 0.08, 0.07) + COLOR.gbr * 0.25; ROUGHNESS = 0.5; } ALBEDO = a; }"
static var _ms := {}
var rayons: Array = []         # ce qu'on peut glisser dans son sac : {p, r, n, obj}
var billes: Array = []         # billard : [0] la blanche
var tapis := Vector3.ZERO      # le centre du tapis de billard
var ronde: Array = []          # le tour du vigile
var _bo: Array = []            # emballages : [transformée, case, planche]
var _fi: Array = []            # bouteilles : [transformée, case, couleur]
var _foot: Array = []
var chic := false

func _init(o0: Dictionary, nuit0 := 0.0, casse := false) -> void: nom = joli(o0.nom); graine = int(o0.id); cle = "s%d" % graine; chic = graine % 2 == 1 or o0.nom == "LE MINUIT"; super._init(o0.salle, nuit0, casse)

## l'enseigne écrite comme dans une phrase : « Bar de l'Ancre »
static func joli(n: String) -> String:
	var L := []; for m in n.to_lower().split(" "): L.append("l’" + m.substr(2).capitalize() if m.begins_with("l’") else (m if L and m in ["de", "du", "des", "la", "le"] else m.capitalize()))
	return " ".join(L)
# ───── les produits : un seul dessin pour tous les emballages d'une planche
static func _sh(code: String, t: String) -> ShaderMaterial:
	var k := code.left(60) + str(code.length()) + t
	if not _ms.has(k): var a := ShaderMaterial.new(); a.shader = Shader.new(); a.shader.code = code; a.set_shader_parameter("tex", load("res://assets/tex/%s.webp" % t)); _ms[k] = a
	return _ms[k]
static func _bouteille() -> ArrayMesh:   # tournée d'après son profil, haute de 1
	if _ms.has("bout"): return _ms.bout
	var P := [[0.0, 0.0], [0.13, 0.0], [0.14, 0.03], [0.14, 0.56], [0.125, 0.64], [0.055, 0.74], [0.048, 0.90], [0.056, 0.905], [0.056, 1.0], [0.0, 1.0]]; var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 10
	for i in P.size() - 1:
		for a in N:
			var q := []; for z in [[i, a], [i + 1, a], [i + 1, a + 1], [i, a + 1]]: var an: float = TAU * z[1] / N; q.append(Vector3(sin(an) * P[z[0]][0], P[z[0]][1], cos(an) * P[z[0]][0]))
			for z in [0, 1, 2, 0, 2, 3]: s.add_vertex(q[z])
	s.index(); s.generate_normals(); _ms.bout = s.commit(); return _ms.bout
func _emballer() -> void:
	for t in ["produits", "produits_pharma"]:
		var A := _bo.filter(func(x): return x[2] == t); if A.is_empty(): continue
		var bm := BoxMesh.new(); bm.size = Vector3.ONE; _multi(bm, _sh(PROD, t), A, false)
	if _fi: _multi(_bouteille(), _sh(FIOLE, "produits"), _fi, true)
func _multi(m: Mesh, a: Material, A: Array, coul: bool) -> void:
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_custom_data = true; u.use_colors = coul; u.mesh = m; u.instance_count = A.size()
	for i in A.size():
		u.set_instance_transform(i, A[i][0]); u.set_instance_custom_data(i, Color(A[i][1] % 8, A[i][1] / 8, 0, 0)); if coul: u.set_instance_color(i, A[i][2])
	var n := MultiMeshInstance3D.new(); n.multimesh = u; n.material_override = a; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
## une étagère garnie : p au sol, contre le mur du fond ; r vers où elle regarde ; n planches
func _etagere(p: Vector3, r: float, l: float, n: int, quoi: String, h := 0.40, bas := 0.18, fond := true) -> void:
	var B := Basis(Vector3.UP, r); var blanc := mat("", Color(0.88, 0.88, 0.87), 1, 0.45, 0.1); var bord := mat("", Color(0.80, 0.14, 0.10) if quoi == "produits" else (Color(0.16, 0.55, 0.30) if quoi == "produits_pharma" else Color(0.25, 0.17, 0.11)), 1, 0.5); var pl := mat("bois", Color(0.42, 0.28, 0.18), 0.8, 0.5) if quoi == "bouteilles" else blanc
	if fond: b(p + B * Vector3(0, (bas + n * h) / 2, 0.02), Vector3(l, bas + n * h, 0.04), pl, false, r); for s in [-1.0, 1.0]: b(p + B * Vector3(s * l / 2, (bas + n * h) / 2, 0.21), Vector3(0.03, bas + n * h, 0.42), pl, false, r)
	for i in n:
		var y := bas + i * h; b(p + B * Vector3(0, y - 0.015, 0.21), Vector3(l, 0.03, 0.42), pl, false, r); b(p + B * Vector3(0, y - 0.02, 0.425), Vector3(l, 0.045, 0.012), bord, false, r); var x := -l / 2 + 0.06
		while x < l / 2 - 0.12:
			var c := g.randi() % 64
			if quoi == "bouteilles":
				var co: Color = [Color(0.36, 0.16, 0.04), Color(0.05, 0.16, 0.07), Color(0.66, 0.68, 0.64), Color(0.45, 0.05, 0.05), Color(0.08, 0.12, 0.30), Color(0.55, 0.33, 0.06)][g.randi() % 6]; var hb := g.randf_range(0.28, 0.34)
				for k in g.randi_range(2, 4):
					if x > l / 2 - 0.08: break
					_fi.append([Transform3D(B.scaled(Vector3.ONE) * Basis.from_scale(Vector3(0.30, hb, 0.30)), p + B * Vector3(x + 0.045, y, 0.28)), c, co]); x += 0.095
				continue
			var w := g.randf_range(0.10, 0.19) if quoi == "produits" else g.randf_range(0.09, 0.15); var hh := minf(h - 0.09, g.randf_range(0.17, 0.31) if quoi == "produits" else g.randf_range(0.09, 0.20))
			for k in g.randi_range(1, 3):   # deux ou trois fois le même, côte à côte, et derrière
				if x + w > l / 2 - 0.02: break
				if g.randf() > 0.07: _bo.append([Transform3D(B * Basis.from_scale(Vector3(w * 0.94, hh, 0.28)), p + B * Vector3(x + w / 2, y + hh / 2, 0.24 + g.randf_range(-0.01, 0.02))), c, quoi]); if quoi == "produits_pharma" and hh < 0.13: _bo.append([Transform3D(B * Basis.from_scale(Vector3(w * 0.94, hh, 0.28)), p + B * Vector3(x + w / 2, y + hh * 1.5, 0.23)), c, quoi])
				x += w
			x += 0.02
## un rayon de magasin : deux étagères dos à dos ; on ne voit pas par-dessus
func _gondole(p: Vector3, l: float, quoi: String, long := true) -> void:   # long : dans le sens de la salle
	var r := PI / 2 if long else 0.0; for s in [0.0, PI]: _etagere(p, r + s, l, 4, quoi, 0.42)
	for s in [-1.0, 1.0]: b(p + Basis(Vector3.UP, r) * Vector3(s * (l / 2 + 0.03), 0.95, 0), Vector3(0.05, 1.9, 0.92), mat("", Color(0.80, 0.14, 0.10) if quoi == "produits" else Color(0.16, 0.55, 0.30), 1, 0.5), false, r)
	for s in [-1.0, 1.0]:   # une affiche au bout du rayon
		var x: Array = [["-30 %", "sur les biscuits"], ["2 €", "le lot de trois"], ["NOUVEAU", "recette de Valmère"]][g.randi() % 3] if quoi == "produits" else [["-20 %", "sur les soins"], ["CONSEIL", "Buvez de l’eau"], ["SOLEIL", "Protégez-vous"]][g.randi() % 3]; var a: float = r + s * PI / 2; _affiche(p + Basis(Vector3.UP, r) * Vector3(s * (l / 2 + 0.065), 1.25, 0), a, 0.74, 0.62, x, Color(0.98, 0.95, 0.86), Color("b01414") if quoi == "produits" else Color("0f6a3c")); b(p + Basis(Vector3.UP, r) * Vector3(s * (l / 2 + 0.06), 0.09, 0), Vector3(0.03, 0.18, 0.94), mat("", Color(0.12, 0.12, 0.13), 1, 0.6), false, r)
	mur(p + Vector3(0, 1.0, 0), Vector3(0.9, 2.0, l + 0.1) if long else Vector3(l + 0.1, 2.0, 0.9))
func _rayon(p: Vector3, n: String, obj: String) -> void: rayons.append({"p": p, "n": n, "obj": obj})
func _guichet(c: Vector3, t: Vector3, face: Material, dessus: Material) -> void:   # un comptoir : on voit par-dessus
	b(c + Vector3(0, t.y / 2, 0), t, face); b(c + Vector3(0, t.y + 0.02, 0), Vector3(t.x + 0.10, 0.045, t.z + 0.10), dessus); mur(c + Vector3(0, 0.6, 0), Vector3(t.x, 1.2, t.z))
func _affiche(p: Vector3, r: float, w: float, h: float, x: Array, fond: Color, encre: Color) -> void:
	var B := Basis(Vector3.UP, r); b(p, Vector3(w, h, 0.02), mat("", fond, 1, 0.6), false, r); for i in x.size(): _ecrit(p + B * Vector3(0, h * (0.30 - 0.60 * i / maxf(1, x.size() - 1)), 0.015), x[i], h * (0.20 if i == 0 else 0.10), encre, 1, r)

# ───── la supérette
func _superette() -> void:
	var z := L / 2; var inox := mat("metal", Color(0.78, 0.79, 0.81), 0.6, 0.28, 0.9); var noir := mat("", Color(0.10, 0.10, 0.11), 1, 0.5); var gris := mat("", Color(0.42, 0.44, 0.47), 1, 0.5)
	_murs(mat("carrelage", Color(0.84, 0.83, 0.80), 0.55, 0.28), mat("", Color(0.90, 0.89, 0.85), 1, 0.9), mat("", Color(0.50, 0.53, 0.54), 1, 0.6), null)
	for x in [-2.9, 0.1, 3.1]: _gondole(Vector3(x, 0, -1.2), 5.0, "produits")
	var tete := ["ÉPICERIE", "MAISON", "GOÛTER"]; for i in 3: _enseigne(Vector3(-2.9 + i * 3.0, 2.45, 1.45), tete[i])
	# les frigos au fond, l'alcool à droite, l'épicerie fine à gauche
	for i in 6: _frigo(Vector3(-3.6 + i * 0.98, 0, -L / 2 + 0.34))
	b(Vector3(-1.15, 2.22, -L / 2 + 0.36), Vector3(6.0, 0.38, 0.66), mat("", Color(0.10, 0.30, 0.52), 1, 0.4)); _ecrit(Vector3(-1.15, 2.22, -L / 2 + 0.70), "BOISSONS FRAÎCHES", 0.24, Color.WHITE, 1)
	for i in 2: _etagere(Vector3(W / 2 - 0.02, 0, -3.9 + i * 2.7), -PI / 2, 2.6, 5, "bouteilles", 0.40); _etagere(Vector3(-W / 2 + 0.02, 0, -3.9 + i * 2.7), PI / 2, 2.6, 5, "produits", 0.40)
	mur(Vector3(W / 2 - 0.2, 1, -2.55), Vector3(0.45, 2, 5.4)); mur(Vector3(-W / 2 + 0.2, 1, -2.55), Vector3(0.45, 2, 5.4)); _ecrit(Vector3(W / 2 - 0.02, 2.45, -2.55), "VINS ET SPIRITUEUX", 0.24, Color("7a1a20"), 1, -PI / 2); _ecrit(Vector3(-W / 2 + 0.02, 2.45, -2.55), "ÉPICERIE FINE", 0.24, Color("7a4a10"), 1, PI / 2)
	# les fruits et légumes, dans des cagettes penchées
	var bois := mat("bois", Color(0.72, 0.55, 0.36), 1.2, 0.7)
	for i in 3:
		for e in 2:
			var c := Vector3(W / 2 - 0.42 - e * 0.52, 0.86 - e * 0.22, 1.1 + i * 0.92); b(c, Vector3(0.50, 0.05, 0.84), bois); b(c + Vector3(-0.24, 0.05, 0), Vector3(0.03, 0.15, 0.84), bois); for s in [-1.0, 1.0]: b(c + Vector3(0, 0.05, s * 0.41), Vector3(0.50, 0.15, 0.03), bois); b(Vector3(c.x, c.y / 2, c.z), Vector3(0.46, c.y, 0.80), mat("", Color(0.20, 0.34, 0.18), 1, 0.7))
			var f: Array = [[Color(0.72, 0.09, 0.06), 0.045], [Color(0.92, 0.46, 0.06), 0.048], [Color(0.42, 0.62, 0.14), 0.045], [Color(0.86, 0.74, 0.16), 0.043], [Color(0.55, 0.07, 0.16), 0.030], [Color(0.24, 0.40, 0.12), 0.040]][i * 2 + e]; _fruits(c + Vector3(0, 0.04, 0), f[0], f[1]); b(c + Vector3(-0.27, 0.02, 0), Vector3(0.01, 0.10, 0.18), mat("", Color(0.95, 0.93, 0.84), 1, 0.7)); _ecrit(c + Vector3(-0.28, 0.02, 0), ["2 €", "3 €", "2 €", "4 €", "5 €", "2 €"][i * 2 + e], 0.075, Color("b01f1c"), 1, -PI / 2)
	mur(Vector3(W / 2 - 0.6, 0.6, 2.0), Vector3(1.15, 1.2, 2.8))
	# la caisse : tapis roulant, tabac derrière, portique près de la porte
	_guichet(Vector3(-3.7, 0, z - 2.6), Vector3(2.7, 0.92, 0.66), gris, inox); b(Vector3(-4.2, 0.96, z - 2.55), Vector3(1.5, 0.03, 0.44), noir); _tiroir(Vector3(-2.75, 0.96, z - 2.62)); for i in 5: _bo.append([Transform3D(Basis(Vector3.UP, i * 0.7) * Basis.from_scale(Vector3(0.13, 0.20, 0.09)), Vector3(-4.75 + i * 0.27, 1.07, z - 2.5 + (i % 2) * 0.1)), (i * 11 + 3) % 64, "produits"])
	_etagere(Vector3(-W / 2 + 0.02, 0, z - 1.5), PI / 2, 2.4, 3, "produits_pharma", 0.30, 1.15); _ecrit(Vector3(-W / 2 + 0.05, 2.3, z - 1.5), "TABAC", 0.22, Color("c0391c"), 1, PI / 2); mur(Vector3(-W / 2 + 0.2, 1, z - 1.5), Vector3(0.45, 2, 2.4)); pts.comptoir = Vector3(-3.4, 0, z - 3.55)
	for s in [-0.85, 0.85]: mur(Vector3(s, 0.78, z - 1.75), Vector3(0.09, 1.55, 0.42)); b(Vector3(s, 0.05, z - 1.75), Vector3(0.12, 0.10, 0.50), noir); b(Vector3(s, 1.52, z - 1.75), Vector3(0.05, 0.05, 0.46), gris); b(Vector3(s, 0.80, z - 1.75), Vector3(0.012, 1.40, 0.36), _verre_mat()); b(Vector3(s, 1.44, z - 1.75), Vector3(0.055, 0.03, 0.30), lum(Color(0.3, 1.0, 0.5), 1.5)); for q in [-0.21, 0.21]: b(Vector3(s, 0.80, z - 1.75 + q), Vector3(0.05, 1.45, 0.04), gris)
	for i in 4: b(Vector3(1.65, 0.16 + i * 0.10, z - 0.9), Vector3(0.44 - i * 0.01, 0.16, 0.32), mat("", Color(0.72, 0.10, 0.08), 1, 0.5)); mur(Vector3(1.65, 0.4, z - 0.9), Vector3(0.45, 0.8, 0.35))
	_affiche(Vector3(W / 2 - 0.02, 1.7, z - 2.2), -PI / 2, 1.0, 0.75, ["PROMO", "3 achetés, 1 offert", "sauf le samedi"], Color("ffd21c"), Color("b01414")); _dalles(-L / 2 + 1.6, 5, Color(0.95, 0.97, 1.0), 1.75)
	_rayon(Vector3(W / 2 - 0.7, 0, -4.2), "Whisky", "whisky"); _rayon(Vector3(W / 2 - 0.7, 0, -1.6), "Champagne", "champagne"); _rayon(Vector3(-W / 2 + 0.7, 0, -4.2), "Épicerie fine", "produit"); _rayon(Vector3(-W / 2 + 0.7, 0, -1.6), "Parfum", "parfum"); _rayon(Vector3(-0.65, 0, -L / 2 + 0.95), "Casse-croûte", ""); _rayon(Vector3(-2.2, 0, -1.2), "Piles et rasoirs", "medicament")
	if ferme: _rayon(Vector3(-W / 2 + 0.75, 0, z - 1.3), "Cartouche de cigarettes", "cartouche")
	_personne("Female_Adult_05", Vector3(-3.0, 0, z - 1.7), PI, "", "caisse"); ronde = [Vector3(4.2, 0, 3.9), Vector3(4.55, 0, -4.7), Vector3(-4.45, 0, -4.7), Vector3(-4.45, 0, 2.2), Vector3(1.6, 0, 2.7)];
	var v := _personne("Security_Male_01", ronde[4], 0.0, "", "vigile"); v.i = 0; _personne(_client(), Vector3(1.6, 0, -2.0), PI / 2, "ecoute"); _personne(_client(), Vector3(-1.35, 0, -0.2), -PI / 2, "", ""); _personne(_client(), Vector3(-4.3, 0, z - 3.4), 0.2, "ecoute")
func _enseigne(p: Vector3, x: String) -> void:
	b(p, Vector3(1.2, 0.32, 0.04), mat("", Color(0.80, 0.14, 0.10), 1, 0.5)); for r in [0.0, PI]: _ecrit(p + Vector3(0, 0, 0.03 if r == 0.0 else -0.03), x, 0.17, Color.WHITE, 1, r)
	for s in [-0.5, 0.5]: cyl(p + Vector3(s, (H - p.y) / 2 + 0.08, 0), 0.006, H - p.y - 0.16, mat("", Color(0.5, 0.5, 0.5), 1, 0.4, 0.6))
func _fruits(p: Vector3, c: Color, ray: float) -> void:
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; var s := SphereMesh.new(); s.radius = ray; s.height = ray * 1.9; s.radial_segments = 10; s.rings = 6; u.mesh = s; var P := []; var x := -0.20
	while x < 0.22:
		var z := -0.36
		while z < 0.37: P.append(Vector3(x + g.randf_range(-0.008, 0.008), ray + g.randf_range(0, 0.03), z)); z += ray * 2.05
		x += ray * 2.05
	u.instance_count = P.size(); for i in P.size(): u.set_instance_transform(i, Transform3D(Basis(Vector3(g.randf(), 1, g.randf()).normalized(), g.randf() * 6), p + P[i])); u.set_instance_color(i, c.lerp(Color(c.r * 1.2, c.g * 0.8, c.b), g.randf()).lightened(g.randf() * 0.12))
	var a := StandardMaterial3D.new(); a.vertex_color_use_as_albedo = true; a.vertex_color_is_srgb = true; a.roughness = 0.38; var n := MultiMeshInstance3D.new(); n.multimesh = u; n.material_override = a; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)

# ───── la pharmacie
func _pharmacie() -> void:
	var blanc := mat("", Color(0.93, 0.94, 0.93), 1, 0.3); var vert := mat("", Color(0.10, 0.48, 0.24), 1, 0.4); var bois := mat("bois", Color(0.80, 0.66, 0.48), 0.7, 0.5); var z := -L / 2 + 2.7; var inox := mat("metal", Color(0.78, 0.79, 0.81), 0.6, 0.28, 0.9)
	_murs(mat("carrelage", Color(0.90, 0.90, 0.88), 0.5, 0.2), mat("", Color(0.92, 0.94, 0.92), 1, 0.9))
	# deux postes au comptoir, les tiroirs derrière
	for s in [-1.0, 1.0]: _guichet(Vector3(s * 1.75, 0, z), Vector3(2.5, 1.0, 0.6), blanc, bois); b(Vector3(s * 1.75, 0.62, z + 0.31), Vector3(2.5, 0.10, 0.02), vert); b(Vector3(s * 1.75, 0.30, z + 0.31), Vector3(2.3, 0.02, 0.02), lum(Color(0.35, 1.0, 0.55), 1.8))
	b(Vector3(0, 0.5, z - 0.1), Vector3(1.0, 1.0, 0.36), blanc); b(Vector3(0, 1.02, z - 0.1), Vector3(1.0, 0.04, 0.46), bois); mur(Vector3(0, 0.6, z - 0.1), Vector3(1.0, 1.2, 0.4)); mur(Vector3(-W / 2 + 0.7, 0.6, z), Vector3(1.45, 1.2, 0.3)); b(Vector3(-W / 2 + 0.72, 0.5, z), Vector3(1.44, 1.0, 0.08), blanc)
	_tiroir(Vector3(1.3, 1.05, z)); pts.comptoir = Vector3(1.75, 0, z + 0.95); cyl(Vector3(0, 1.25, z - 0.1), 0.09, 0.16, mat("laiton", Color(0.95, 0.80, 0.52), 0.6, 0.25, 1.0), Basis.IDENTITY, 0.14); cyl(Vector3(0.06, 1.42, z - 0.1), 0.018, 0.30, mat("laiton", Color(0.95, 0.80, 0.52), 0.6, 0.25, 1.0), Basis(Vector3.BACK, -0.5))
	for x in 11:
		for y in 6: var c := Vector3(-W / 2 + 0.55 + x * 0.52, 0.16 + y * 0.17, -L / 2 + 0.24); b(c, Vector3(0.50, 0.155, 0.46), blanc); b(c + Vector3(0, 0, 0.235), Vector3(0.14, 0.02, 0.02), inox); b(c + Vector3(0.17, 0.03, 0.232), Vector3(0.09, 0.05, 0.004), mat("", [Color(0.20, 0.55, 0.32), Color(0.86, 0.62, 0.14), Color(0.20, 0.42, 0.72)][(x + y) % 3], 1, 0.6))
	for i in 2: _etagere(Vector3(-W / 2 + 1.85 + i * 2.9, 1.18, -L / 2 + 0.02), 0.0, 2.8, 4, "produits_pharma", 0.36, 0.04)
	# l'armoire fermée à clé
	var ar := Vector3(W / 2 - 0.85, 0, -L / 2 + 0.32); b(ar + Vector3(0, 1.05, 0), Vector3(1.25, 2.1, 0.6), mat("", Color(0.80, 0.82, 0.83), 1, 0.35, 0.4), true); for s in [-1.0, 1.0]: b(ar + Vector3(s * 0.31, 1.05, 0.305), Vector3(0.59, 1.98, 0.02), mat("", Color(0.86, 0.88, 0.89), 1, 0.3, 0.4)); b(ar + Vector3(s * 0.05, 1.05, 0.33), Vector3(0.03, 0.22, 0.03), inox)
	b(ar + Vector3(0, 1.78, 0.32), Vector3(0.7, 0.16, 0.01), mat("", Color(0.78, 0.10, 0.08), 1, 0.5)); _ecrit(ar + Vector3(0, 1.78, 0.33), "RÉSERVÉ AU PERSONNEL", 0.065, Color.WHITE, 1); pts.armoire = ar + Vector3(0, 0, 0.85)
	# la salle : cosmétiques à gauche, soins à droite, deux rayons bas au milieu
	for i in 2:
		_etagere(Vector3(-W / 2 + 0.02, 0, -0.6 + i * 2.5), PI / 2, 2.4, 5, "produits_pharma", 0.38); _etagere(Vector3(W / 2 - 0.02, 0, -0.6 + i * 2.5), -PI / 2, 2.4, 5, "produits_pharma", 0.38)
		_gondole(Vector3(-1.55 + i * 3.1, 0, 1.2), 2.6, "produits_pharma")
	for s in [-1.0, 1.0]: mur(Vector3(s * (W / 2 - 0.2), 1, 0.65), Vector3(0.45, 2, 5.0)); b(Vector3(s * (W / 2 - 0.05), 2.30, 0.65), Vector3(0.06, 0.34, 5.0), vert); _ecrit(Vector3(s * (W / 2 - 0.09), 2.30, 0.65), "BEAUTÉ ET PARFUMS" if s < 0 else "SOINS ET BIEN-ÊTRE", 0.20, Color.WHITE, 1, -s * PI / 2)
	# la croix verte, la balance, les conseils
	for q in [Vector3(1.0, 0.34, 0.05), Vector3(0.34, 1.0, 0.05)]: b(Vector3(0, 2.42, -L / 2 + 0.06), q * 0.86, lum(Color(0.10, 1.0, 0.35), 2.6))
	lampe(Vector3(0, 2.3, -L / 2 + 0.7), Color(0.3, 1.0, 0.5), 0.9, 3.0); var ba := Vector3(W / 2 - 0.55, 0, L / 2 - 0.9); b(ba + Vector3(0, 0.05, 0), Vector3(0.46, 0.10, 0.46), inox); b(ba + Vector3(0.18, 0.8, 0), Vector3(0.10, 1.5, 0.20), blanc, true); b(ba + Vector3(0.12, 1.45, 0), Vector3(0.04, 0.22, 0.30), lum(Color(0.35, 0.80, 1.0), 0.9))
	_affiche(Vector3(-W / 2 + 0.02, 1.55, L / 2 - 1.1), PI / 2, 0.9, 1.1, ["LA GRIPPE", "Lavez-vous les mains.", "Et reposez-vous."], Color("dff0e4"), Color("0f6a3c")); _dalles(-L / 2 + 1.7, 4, Color(0.96, 1.0, 0.98), 1.8)
	_rayon(Vector3(-W / 2 + 0.7, 0, -0.6), "Parfum", "parfum"); _rayon(Vector3(-W / 2 + 0.7, 0, 1.9), "Parfum de marque", "parfum"); _rayon(Vector3(W / 2 - 0.7, 0, -0.6), "Crèmes chères", "medicament"); _rayon(Vector3(W / 2 - 0.7, 0, 1.9), "Compléments", "medicament"); _rayon(Vector3(-0.85, 0, 1.2), "Rasoirs", "medicament")
	_personne("Medical_Female_01", Vector3(1.75, 0, z - 0.75), 0.0, "", "caisse"); _personne("Medical_Male_02", Vector3(-1.75, 0, z - 0.75), 0.0, "", "caisse"); _personne(_client(), Vector3(-1.75, 0, z + 0.9), PI, "ecoute"); _personne(_client(), Vector3(2.75, 0, 2.6), PI / 2, "", "")

# ───── le bar : zinc au fond, billard et fléchettes à droite, banquettes à gauche
func _bar() -> void:
	var lait := mat("laiton", Color(0.95, 0.80, 0.52), 0.6, 0.25, 1.0); var noir := mat("", Color(0.07, 0.07, 0.08), 1, 0.5); var z := -L / 2 + 2.3; var cu := mat("cuir", Color(0.10, 0.16, 0.26) if chic else Color(0.42, 0.11, 0.09), 1.0, 0.4); var bs := mat("boiserie", Color(0.20, 0.14, 0.12) if chic else Color(0.42, 0.26, 0.17), 0.7, 0.45); env.ambient_light_energy = 1.05 if not chic else 0.95; env.ambient_light_color = Color(1.0, 0.86, 0.70) if not chic else Color(0.80, 0.84, 1.0); var abat := Color(0.55, 0.40, 0.18) if chic else Color(0.10, 0.30, 0.18); var ch := Color(1.0, 0.74, 0.46)
	if chic: _murs(mat("parquet", Color(0.34, 0.25, 0.20), 0.5, 0.35), mat("papier_peint", Color(0.16, 0.22, 0.34), 0.6), bs, mat("", Color(0.10, 0.10, 0.12), 1, 0.9))
	else: _murs(mat("parquet", Color(0.60, 0.46, 0.34), 0.5, 0.5), mat("brique", Color(0.62, 0.52, 0.46), 0.45), bs, mat("", Color(0.34, 0.27, 0.21), 1, 0.9))
	# le comptoir et ses tabourets
	_guichet(Vector3(-1.4, 0, z), Vector3(6.6, 1.06, 0.6), bs, mat("marbre_noir", Color(0.85, 0.85, 0.85), 0.6, 0.12) if chic else mat("metal", Color(0.72, 0.73, 0.74), 0.5, 0.22, 0.95)); mur(Vector3(-W / 2 + 0.4, 0.6, z), Vector3(0.9, 1.2, 0.6)); cyl(Vector3(-1.4, 0.24, z + 0.46), 0.022, 6.5, lait, Basis(Vector3.BACK, PI / 2)); for i in 5: cyl(Vector3(-4.2 + i * 1.4, 0.24, z + 0.38), 0.014, 0.16, lait, Basis(Vector3.RIGHT, PI / 2))
	for i in 5: var p := Vector3(-4.0 + i * 1.12, 0, z + 0.82); cyl(p + Vector3(0, 0.75, 0), 0.18, 0.07, cu); cyl(p + Vector3(0, 0.37, 0), 0.025, 0.72, lait); cyl(p + Vector3(0, 0.02, 0), 0.19, 0.03, lait); cyl(p + Vector3(0, 0.28, 0), 0.13, 0.015, lait)
	pts.comptoir = Vector3(1.45, 0, z + 0.95); _tiroir(Vector3(0.7, 1.11, z)); for i in 4: cyl(Vector3(-1.9 + i * 0.16, 1.26, z - 0.05), 0.022, 0.32, lait); b(Vector3(-1.9 + i * 0.16, 1.44, z - 0.02), Vector3(0.05, 0.15, 0.05), mat("", [Color(0.7, 0.1, 0.08), Color(0.1, 0.3, 0.5), Color(0.8, 0.6, 0.1), Color(0.1, 0.4, 0.2)][i], 1, 0.3))
	b(Vector3(-1.66, 1.10, z - 0.02), Vector3(0.75, 0.05, 0.22), lait); for i in 4: _chope(Vector3(-3.7 + i * 1.12, 1.085, z + 0.12))
	# le mur de bouteilles, éclairé par-dessous
	b(Vector3(-1.4, 0.48, -L / 2 + 0.3), Vector3(6.6, 0.96, 0.6), bs, true); b(Vector3(-1.4, 1.75, -L / 2 + 0.02), Vector3(6.4, 1.45, 0.02), mat("", Color(0.62, 0.62, 0.62), 1, 0.05, 1.0))
	for y in 3: _etagere(Vector3(-1.4, 1.06 + y * 0.46, -L / 2 + 0.02), 0.0, 6.3, 1, "bouteilles", 0.40, 0.02, false); b(Vector3(-1.4, 1.052 + y * 0.46, -L / 2 + 0.10), Vector3(6.2, 0.012, 0.05), lum(Color(0.45, 0.60, 1.0) if chic else Color(1.0, 0.62, 0.26), 4.0))
	lampe(Vector3(-3.2, 1.9, -L / 2 + 0.8), Color(0.5, 0.65, 1.0) if chic else Color(1.0, 0.68, 0.36), 1.4, 3.6); lampe(Vector3(0.4, 1.9, -L / 2 + 0.8), Color(0.5, 0.65, 1.0) if chic else Color(1.0, 0.68, 0.36), 1.4, 3.6)
	for i in 4: _suspension(Vector3(-4.0 + i * 1.75, 2.12, z + 0.1), ch, 1.8, abat, 4.6)
	# les banquettes et leurs tables
	for i in 3:
		var zz := -1.5 + i * 2.15; var x := -W / 2 + 1.35; b(Vector3(x, 0.74, zz), Vector3(1.0, 0.045, 0.62), mat("bois", Color(0.36, 0.24, 0.17), 0.8, 0.35)); cyl(Vector3(x, 0.37, zz), 0.04, 0.72, noir); cyl(Vector3(x, 0.015, zz), 0.24, 0.03, noir); mur(Vector3(x, 0.6, zz), Vector3(0.95, 1.2, 0.5))
		for s in [-1.0, 1.0]: b(Vector3(x, 0.23, zz + s * 0.70), Vector3(1.5, 0.46, 0.42), cu); b(Vector3(x, 0.78, zz + s * 0.94), Vector3(1.5, 0.80, 0.10), cu, true); places.append({"p": Vector3(x + 0.25, 0, zz + s * 0.62), "r": 0.0 if s < 0 else PI, "pris": false}); _chope(Vector3(x + 0.18, 0.765, zz + s * 0.16))
		_suspension(Vector3(x, 1.95, zz), ch, 1.6, abat, 4.2); b(Vector3(-W / 2 + 0.03, 1.72, zz), Vector3(0.05, 0.72, 0.98), noir); b(Vector3(-W / 2 + 0.05, 1.72, zz), Vector3(0.03, 0.64, 0.90), mat("tableaux", Color.WHITE, 0.5 + 0.13 * i))
	# le billard
	tapis = Vector3(2.9, 0.83, 2.6); var v := mat("moquette", Color(0.05, 0.42, 0.20) if not chic else Color(0.08, 0.20, 0.44), 1.4, 0.95); b(tapis + Vector3(0, -0.03, 0), Vector3(1.32, 0.05, 2.46), v)
	for s in [-1.0, 1.0]:
		b(tapis + Vector3(s * 0.74, 0.01, 0), Vector3(0.16, 0.11, 2.80), bs); b(tapis + Vector3(0, 0.01, s * 1.32), Vector3(1.60, 0.11, 0.16), bs); b(tapis + Vector3(s * 0.645, 0.015, 0), Vector3(0.05, 0.06, 2.46), v); b(tapis + Vector3(0, 0.015, s * 1.225), Vector3(1.32, 0.06, 0.05), v)
		for q in [-1.0, 1.0]: b(tapis + Vector3(s * 0.60, -0.45, q * 1.15), Vector3(0.13, 0.76, 0.13), bs)
	b(tapis + Vector3(0, -0.17, 0), Vector3(1.40, 0.22, 2.55), bs); mur(tapis + Vector3(0, -0.2, 0), Vector3(1.6, 1.2, 2.8)); for q in trous(): cyl(tapis + q + Vector3(0, 0.004, 0), 0.062, 0.05, noir)
	_ranger(); b(tapis + Vector3(0, 1.64, 0), Vector3(0.34, 0.16, 1.7), mat("", abat, 1, 0.4)); b(tapis + Vector3(0, 1.555, 0), Vector3(0.28, 0.02, 1.6), lum(Color(1.0, 0.92, 0.74), 4.0)); for s in [-0.6, 0.6]: cyl(tapis + Vector3(0, 1.72 + (H - 0.83 - 1.72) / 2, s), 0.008, H - 0.83 - 1.72, noir)
	lampe(tapis + Vector3(0, 1.42, 0), Color(1.0, 0.90, 0.70), 2.8, 3.8, true); pts.billard = tapis + Vector3(-1.25, -0.83, 0); for i in 4: cyl(Vector3(W / 2 - 0.06, 1.25, 3.0 + i * 0.12), 0.013, 1.45, mat("bois", Color(0.75, 0.55, 0.34), 1.0, 0.3), Basis.IDENTITY, 0.006); b(Vector3(W / 2 - 0.05, 1.5, 3.18), Vector3(0.07, 0.06, 0.6), bs)
	# les fléchettes
	var fz := -1.7; pts.cible = Vector3(W / 2 - 0.08, 1.73, fz); b(pts.cible + Vector3(0.05, 0, 0), Vector3(0.03, 0.80, 0.80), mat("liege", Color(0.60, 0.45, 0.32), 1.0, 0.9)); _cible(); b(Vector3(W / 2 - 2.35, 0.004, fz), Vector3(0.05, 0.008, 0.7), lait); lampe(Vector3(W / 2 - 1.0, 2.5, fz), Color(1.0, 0.92, 0.78), 1.5, 2.8); pts.flech = Vector3(W / 2 - 2.55, 0, fz)
	_ardoise(Vector3(4.4, 1.75, -L / 2 + 0.04), ["CE SOIR", "Pression   4 €", "Planche    9 €", "Crédit : demain"]); _tele(Vector3(2.75, 2.35, -L / 2 + 0.09)); _neon(Vector3(-W / 2 + 0.05, 2.55, 2.4), PI / 2, nom.to_upper(), 0.30, Color(0.55, 0.40, 1.0) if chic else Color(1.0, 0.42, 0.14))
	_jukebox(Vector3(2.75, 0, -L / 2 + 0.42)); lampe(Vector3(1.2, 2.5, 0.2), ch, 2.6, 8.0); lampe(Vector3(-1.6, 2.6, 3.4), ch, 1.9, 7.0); lampe(Vector3(3.4, 2.6, -3.2), ch, 1.3, 5.5)
	_personne("Male_Adult_20" if not chic else "Female_Adult_13", Vector3(-0.6, 0, z - 0.75), 0.0, "", "caisse"); for i in [0, 2]: _personne(_client(), Vector3(-4.0 + i * 1.12, 0.02, z + 0.95), PI, "ecoute" if i else "talk")
	_personne("Male_Adult_10", tapis + Vector3(1.35, -0.83, -0.7), -PI / 2, "", "rene"); _personne("Male_Adult_14", Vector3(W / 2 - 0.9, 0, fz + 1.05), PI, "", "momo"); places[4].pris = true; _clientele(3); places[4].pris = false
	if nuit > 0.3 and not ferme: places[4].pris = true; _personne("Business_Male_07", places[4].p, places[4].r, "assis", "receleur"); pts.receleur = places[4].p + Vector3(0.95, 0, 0)
func _chope(p: Vector3) -> void: cyl(p + Vector3(0, 0.065, 0), 0.034, 0.13, mat("", Color(0.86, 0.52, 0.08), 1, 0.06), Basis.IDENTITY, 0.040); cyl(p + Vector3(0, 0.145, 0), 0.040, 0.03, mat("", Color(0.96, 0.94, 0.88), 1, 0.7))
static func trous() -> Array:
	var r := []; for x in [-1.0, 1.0]: for z in [-1.0, 0.0, 1.0]: r.append(Vector3(x * 0.605, 0, z * 1.185))
	return r
func _ranger() -> void:   # les billes en place pour une partie
	var C := [Color(0.95, 0.94, 0.90), Color(0.92, 0.68, 0.06), Color(0.05, 0.12, 0.55), Color(0.75, 0.06, 0.05), Color(0.30, 0.08, 0.40), Color(0.90, 0.35, 0.05), Color(0.04, 0.04, 0.05), Color(0.04, 0.35, 0.14)]; var P := [Vector3(0, 0, 0.72), Vector3(0, 0, -0.45), Vector3(-0.31, 0, -0.82), Vector3(0.38, 0, -0.10), Vector3(-0.42, 0, 0.22), Vector3(0.22, 0, -0.96), Vector3(-0.12, 0, -0.12), Vector3(0.44, 0, 0.62)]
	for i in 8:
		if billes.size() <= i: var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.030; s.height = 0.060; s.radial_segments = 16; s.rings = 8; m.mesh = s; m.material_override = mat("", C[i], 1, 0.06); add_child(m); billes.append(m)
		billes[i].position = tapis + P[i] + Vector3(0, 0.027, 0); billes[i].visible = true
func _cible() -> void:   # vingt secteurs, dessinés une fois
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.24; c.bottom_radius = 0.24; c.height = 0.03; c.radial_segments = 40; m.mesh = c; var a := ShaderMaterial.new(); a.shader = Shader.new()
	a.shader.code = "shader_type spatial; varying vec3 q; void vertex(){ q = VERTEX; } void fragment(){ float r = length(q.xz) / 0.24; float s = floor(fract(atan(q.x, q.z) / 6.2832 + 0.025) * 20.0); bool p = mod(s, 2.0) < 1.0; vec3 c = p ? vec3(0.03) : vec3(0.82, 0.74, 0.55); if (r > 0.70 && r < 0.76 || r > 0.42 && r < 0.47) c = p ? vec3(0.60, 0.03, 0.03) : vec3(0.02, 0.32, 0.10); if (r > 0.76) c = vec3(0.02); if (r < 0.08) c = vec3(0.02, 0.32, 0.10); if (r < 0.035) c = vec3(0.7, 0.03, 0.03); ALBEDO = c; ROUGHNESS = 0.8; }"; m.material_override = a; m.position = pts.cible; m.rotation.z = PI / 2; add_child(m)
func _tele(p: Vector3) -> void:   # le match, au-dessus du juke-box
	b(p, Vector3(1.24, 0.72, 0.06), mat("", Color(0.03, 0.03, 0.03), 1, 0.3)); b(p + Vector3(0, 0, 0.033), Vector3(1.18, 0.66, 0.004), lum(Color(0.07, 0.36, 0.10), 1.2)); var bl := lum(Color(0.85, 0.92, 0.85), 1.0)
	b(p + Vector3(0, 0, 0.037), Vector3(0.008, 0.62, 0.002), bl); for s in [-1.0, 1.0]: b(p + Vector3(s * 0.46, 0, 0.037), Vector3(0.008, 0.30, 0.002), bl); b(p + Vector3(0, s * 0.31, 0.037), Vector3(1.14, 0.008, 0.002), bl)
	_ecrit(p + Vector3(-0.56, 0.27, 0.041), "VAL 1 - 1 OLY   74’", 0.055, Color.WHITE, 0)
	for i in 11: var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(0.020, 0.034, 0.002) if i < 10 else Vector3(0.012, 0.012, 0.003); m.mesh = x; m.material_override = lum([Color(0.9, 0.12, 0.1), Color(0.2, 0.4, 1.0)][i % 2] if i < 10 else Color.WHITE, 1.6); add_child(m); _foot.append([m, p + Vector3(0, -0.02, 0.040), g.randf() * 6.0])
func _jukebox(p: Vector3) -> void:
	var bs := mat("bois", Color(0.42, 0.16, 0.08), 0.8, 0.25); var v := mat("", Color(0.86, 0.87, 0.90), 1, 0.12, 1.0); b(p + Vector3(0, 0.62, 0), Vector3(0.86, 1.24, 0.60), bs, true); cyl(p + Vector3(0, 1.24, 0), 0.43, 0.60, bs, Basis(Vector3.RIGHT, PI / 2)); b(p + Vector3(0, 1.10, 0.302), Vector3(0.58, 0.40, 0.02), lum(Color(1.0, 0.78, 0.34), 1.6)); b(p + Vector3(0, 0.45, 0.302), Vector3(0.60, 0.55, 0.02), mat("tapis", Color(0.35, 0.12, 0.10), 1.0))
	for s in [-1.0, 1.0]: b(p + Vector3(s * 0.38, 0.72, 0.305), Vector3(0.05, 1.10, 0.03), lum(Color(1.0, 0.30, 0.55) if s < 0 else Color(0.30, 0.75, 1.0), 3.0)); b(p + Vector3(s * 0.32, 0.72, 0.31), Vector3(0.02, 1.12, 0.03), v)
	lampe(p + Vector3(0, 1.0, 0.7), Color(1.0, 0.55, 0.5), 0.8, 2.4)

func finir() -> void: _emballer(); super.finir()
func _process(dt: float) -> void:
	for f in _foot: var h: float = t * 0.5 + f[2]; f[0].position = f[1] + Vector3(sin(h * 1.1) * 0.30 + sin(t * 0.33) * 0.22, cos(h * 0.83 + f[2]) * 0.22, 0)
	if not peur:
		for q in gens:
			match q.role:
				"caisse": q.r = q.get("r0", q.r) + sin(t * 0.55 + q.ph) * 0.9; if not q.has("r0"): q.r0 = q.r
				"vigile":
					var a: Vector3 = ronde[q.i] - q.p; q.att = maxf(0.0, q.get("att", 0.0) - dt)
					if q.att > 0: q.mv = 0.0; q.r += sin(t * 1.3) * dt * 0.9
					elif a.length() < 0.2: q.i = (q.i + 1) % ronde.size(); q.att = 2.6
					else: q.mv = 1.0; q.p += a.normalized() * dt; q.r = lerp_angle(q.r, atan2(a.x, a.z), 1.0 - exp(-dt * 5.0))
	super._process(dt)
