class_name Dehors extends Node3D
## La campagne autour de Valmère : relief, routes, champs, forêts, mer, et les endroits où l'on va (tools/art/campagne.py en fabrique les données).
const PAS := 8.0
const NX := 769
const NZ := 737
const X0 := -3584.0        # agrandie par tools/art/montagne.py
const Z0 := -3200.0
const LARG := 3.9          # demi-largeur d'une route
## l'autoroute qui fait le tour est deux fois plus large
static func larg(n: String) -> float: return 7.6 if n.begins_with("ceinture") or n == "aeroport" else 2.5 if n.begins_with("ch_") else LARG
static var H := PackedFloat32Array()
static var D := {}
static var cases := {}     # carrés de 64 m -> morceaux de route [route, point]
static var MES := {}
static var T := {}
var v: Ville
var caisses: Array = []    # [zone, position, sorte de marchandise]
var malles: Array = []     # [endroit, position, {objet: combien}, ce qu'on lit] (terroir.gd)
var gardes: Array = []     # [zone, x, z, cap]
var avion: Node3D
var helice := 0.0

static func charger() -> void:
	if D: return
	D = JSON.parse_string(FileAccess.get_file_as_string("res://data/campagne.json")); H = FileAccess.get_file_as_bytes("res://data/campagne_h.bin").to_float32_array(); Geole.route(); Aeroport.charger()
	for n in D.routes:
		var p: Array = D.routes[n].p
		for i in p.size() - 1: for d in [Vector2.ZERO, Vector2(8, 8), Vector2(-8, 8), Vector2(8, -8), Vector2(-8, -8)]:
			var k := Vector2i(int(floor((p[i][0] + d.x) / 64.0)), int(floor((p[i][2] + d.y) / 64.0)))
			if not cases.has(k): cases[k] = []
			if not [n, i] in cases[k]: cases[k].append([n, i])
	T = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_campagne.json")); var M := Ville.matieres(T._mat); var s: Node3D = load("res://assets/ville/campagne.glb").instantiate()
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var m := n.mesh; for k in m.get_surface_count(): m.surface_set_material(k, M[str(m.surface_get_material(k).resource_name).get_slice(".", 0)])
		MES[str(n.name)] = m; Ville.MES[str(n.name)] = m; Ville.T[str(n.name)] = T[str(n.name)]
	s.free()
static func dedans(x: float, z: float) -> bool:      # en ville, rue du bord comprise
	if absf(x) > Ville.HX + 170.0 or z < Ville.OZ - 170.0 or z > Ville.ZS + 170.0: return false
	var e := Pli.plat(Vector3(x, 0, z)); return Ville.marge(e.x, e.z) < 10.0
static func terrain(x: float, z: float) -> float:
	var u := clampf((x - X0) / PAS, 0, NX - 1.001); var w := clampf((z - Z0) / PAS, 0, NZ - 1.001); var i := int(u); var j := int(w); var f := u - i; var g := w - j; var k := j * NX + i
	return H[k] + f * (H[k + 1] - H[k]) + g * (H[k + NX] - H[k]) if f + g < 1.0 else H[k + NX + 1] + (1 - f) * (H[k + NX] - H[k + NX + 1]) + (1 - g) * (H[k + 1] - H[k + NX + 1])
## la route la plus proche : [distance, hauteur, nom, point, cap] ou vide
static func route(x: float, z: float, loin := 60.0) -> Array:
	var r := []; var b := loin; var kx := int(floor(x / 64.0)); var kz := int(floor(z / 64.0)); var n := 0 if loin < 9.0 else 1
	for dx in range(-n, n + 1): for dz in range(-n, n + 1):
		for q in cases.get(Vector2i(kx + dx, kz + dz), []):
			var P: Array = D.routes[q[0]].p; var a: Array = P[q[1]]; var c: Array = P[q[1] + 1]; var ux: float = c[0] - a[0]; var uz: float = c[2] - a[2]; var t := clampf(((x - a[0]) * ux + (z - a[2]) * uz) / maxf(0.01, ux * ux + uz * uz), 0, 1); var d := Vector2(x - a[0] - ux * t, z - a[2] - uz * t).length()
			if d < b: b = d; r = [d, lerpf(a[1], c[1], t), q[0], q[1], atan2(ux, uz)]
	return r
static func sol(x: float, z: float) -> float:
	if x > 2700.0 and Aeroport.dans(x, z): return Aeroport.hauteur(x, z)
	var h := terrain(x, z); var r := route(x, z, 8.9); return maxf(h, r[1]) if r and r[0] < larg(r[2]) + 1.3 else h
static func mouille(x: float, z: float) -> bool: return not dedans(x, z) and (sol(x, z) < -2.6 or Golf.eau(x, z))

func _init(ville: Ville) -> void: v = ville; charger(); name = "Dehors"
func _ready() -> void: _terrain(); _routes(); _arbres(); _lieux(); add_child(Montagne.new(self)); add_child(Golf.new(self)); add_child(Bords.new(self))
## les cours des lieux : [lieu, décalage x, z, demi-largeurs, couleur, dalle]. Ni herbe ni blé dessus.
const COURS := [["ferme", 26, 20, 34, 22, Color(0.135, 0.112, 0.084), 0], ["ferme", -10, -26, 26, 26, Color(0.125, 0.104, 0.078), 0], ["ferme", -61, -7, 20, 36, Color(0.10, 0.068, 0.046), 0],
	["piste", 0, -29, 118, 16, Color(0.25, 0.225, 0.185), 0], ["usine", 0, 0, 73, 58, Color(0.86, 0.90, 0.95), 1], ["casse", 0, 8, 46, 36, Color(0.17, 0.15, 0.13), 0], ["station", 0, -14, 26, 18, Color(0.86, 0.90, 0.95), 1], ["port", 0, 4, 44, 30, Color(0.165, 0.15, 0.125), 0], ["piste", 0, 0, 260, 11, Color(0.2, 0.2, 0.2), 0], ["prison", 0, 0, 62, 58, Color(0.6, 0.6, 0.6), 1], ["prison", -74, 0, 11, 25.5, Color(0.5, 0.5, 0.5), 1], ["phare", -14, 0, 16, 13, Color(0.15, 0.135, 0.105), 0]]
static func _cours(k: int) -> PackedVector4Array:
	var L := PackedVector4Array(); L.resize(12)
	for i in COURS.size(): var q: Array = COURS[i]; var s: Array = D.sites[q[0]]; L[i] = Vector4(s[0] + q[1], s[2] + q[2], q[3], q[4]) if k == 0 else Vector4(q[5].r, q[5].g, q[5].b, q[6])
	return L
## une dalle de 256 m tout entière sous les maisons
static func _sous_ville(c: Vector3) -> bool:
	for i in 17: for j in 17: var e := Pli.plat(Vector3(c.x - 136 + i * 17, 0, c.z - 136 + j * 17)); if Ville.marge(e.x, e.z) > 0.0: return false
	return true
var msol := ShaderMaterial.new()
## une dalle de 256 m coupée en n × n, avec une jupe qui cache les fentes entre dalles fines et grosses
static func _grille(n: int) -> ArrayMesh:
	var V := PackedVector3Array(); var I := PackedInt32Array(); var N := n + 3
	for j in N: for i in N: V.append(Vector3(clampi(i - 1, 0, n) * 256.0 / n - 128.0, -14.0 if i == 0 or j == 0 or i == N - 1 or j == N - 1 else 0.0, clampi(j - 1, 0, n) * 256.0 / n - 128.0))
	for j in N - 1: for i in N - 1: var k := j * N + i; for w in [0, 1, N + 1, 0, N + 1, N]: I.append(k + w)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
func _terrain() -> void:
	var im := Image.create_from_data(NX, NZ, false, Image.FORMAT_RF, H.to_byte_array()); var th := ImageTexture.create_from_image(im); msol.shader = load("res://shaders/campagne_sol.gdshader"); var tc: Texture2D = load("res://assets/ville/tex/campagne_sol.webp")
	for q in [["hauteurs", th], ["couleur", tc], ["herbe", load("res://assets/ville/tex/s_herbe.webp")], ["herbe_n", load("res://assets/ville/tex/s_herbe_n.webp")], ["gravier", load("res://assets/ville/tex/s_gravier.webp")], ["dalle", load("res://assets/tex/beton_sol.webp")], ["cours", _cours(0)], ["cours_t", _cours(1)], ["golf", load("res://assets/ville/tex/golf_sol.png")], ["routes", load("res://assets/ville/tex/routes.png")]]: msol.set_shader_parameter(q[0], q[1])
	msol.set_shader_parameter("roche", load("res://assets/ville/tex/m_roche.webp")); msol.set_shader_parameter("paroi", load("res://assets/ville/tex/m_paroi.webp")); msol.set_shader_parameter("paroi_n", load("res://assets/ville/tex/m_paroi_n.webp")); msol.set_shader_parameter("roche_n", load("res://assets/ville/tex/m_roche_n.webp")); var fin := _grille(32); var gros := _grille(8)
	for i in (NX - 1) / 32: for j in (NZ - 1) / 32:
		var c := Vector3(X0 + 128 + i * 256, 0, Z0 + 128 + j * 256); if _sous_ville(c): continue
		var lo := 1e9; var hi := -1e9
		for a in range(0, 33, 2): for b in range(0, 33, 2): var h := H[mini(j * 32 + b, NZ - 1) * NX + mini(i * 32 + a, NX - 1)]; lo = minf(lo, h); hi = maxf(hi, h)
		if hi < -7.0: continue
		for q in 2:   # de près, le relief fin ; au loin, seize fois moins de triangles
			var m := MeshInstance3D.new(); m.mesh = gros if q else fin; m.position = c; m.material_override = msol; m.custom_aabb = AABB(Vector3(-128, lo - 30, -128), Vector3(256, hi - lo + 40, 256)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
			if q: m.visibility_range_begin = 900; m.visibility_range_end = 6000
			else: m.visibility_range_end = 900
	# la mer
	var e := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(9000, 9000); e.mesh = p; var me := ShaderMaterial.new(); me.shader = load("res://shaders/ville_eau.gdshader"); e.material_override = me; e.position = Vector3(6560, -3.38, 0); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(e)
	# l'herbe haute, autour de la caméra
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7: var a := k * TAU / 7; var o := Vector3(cos(a), 0, sin(a)) * 0.16; var l := Vector3(-sin(a), 0, cos(a)) * 0.022; var s := Vector3(cos(a * 2.3) * 0.12, 0.34 + 0.12 * sin(k * 2.1), sin(a * 2.3) * 0.12); for q in [[o - l, 0.0], [o + l, 0.0], [o + s, 1.0]]: st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.add_vertex(q[0])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = st.commit(); mm.instance_count = 9000 if Reglages.v.q > 0 else 5000; var g := RandomNumberGenerator.new(); g.seed = 4
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * g.randf_range(0.7, 1.5)), Vector3(g.randf_range(0, 56), 0, g.randf_range(0, 56))))
	var h := MultiMeshInstance3D.new(); h.multimesh = mm; h.custom_aabb = AABB(Vector3(-4000, -100, -4000), Vector3(8000, 400, 8000)); var mh := ShaderMaterial.new(); mh.shader = load("res://shaders/campagne_herbe.gdshader"); mh.set_shader_parameter("hauteurs", th); mh.set_shader_parameter("couleur", tc); mh.set_shader_parameter("cours", _cours(0)); mh.set_shader_parameter("golf", load("res://assets/ville/tex/golf_sol.png")); mh.set_shader_parameter("routes", load("res://assets/ville/tex/routes.png")); h.material_override = mh; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(h); herbe = h
var herbe: MultiMeshInstance3D
func _process(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c: herbe.visible = not dedans(c.global_position.x, c.global_position.z) and c.global_position.y < 200
	if avion and helice > 0: avion.get_child(1).rotation.z += dt * helice
static var mroute := {}
static func matroute(s: float, demi: float) -> ShaderMaterial:
	var k := "%s_%s" % [s, demi]; if mroute.has(k): return mroute[k]
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/campagne_route.gdshader"); m.set_shader_parameter("goudron", load("res://assets/ville/tex/s_goudron.webp")); m.set_shader_parameter("goudron_n", load("res://assets/ville/tex/s_goudron_n.webp")); m.set_shader_parameter("sorte", s); m.set_shader_parameter("demi", demi); mroute[k] = m; return m
func _routes() -> void:   # celles de l’aéroport sont déjà dans son décor
	var pierre := StandardMaterial3D.new(); pierre.albedo_texture = load("res://assets/tex/pierre.webp"); pierre.uv1_triplanar = true; pierre.uv1_world_triplanar = true; pierre.uv1_scale = Vector3.ONE * 0.4; pierre.albedo_color = Color(0.8, 0.77, 0.72)
	for n in D.routes:
		if n.begins_with("aerogare"): continue
		var P: Array = D.routes[n].p; var s := 0.0; var i := 0
		while i < P.size() - 1:   # des morceaux d'une centaine de mètres
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var f := mini(i + 18, P.size() - 1); var no := 0; var o := Vector3(P[i][0], P[i][1], P[i][2])
			for k in range(i, f + 1):
				var p := Vector3(P[k][0], P[k][1] + 0.05, P[k][2]); var a: Array = P[maxi(0, k - 1)]; var b: Array = P[mini(P.size() - 1, k + 1)]; var d := Vector3(b[0] - a[0], 0, b[2] - a[2]).normalized(); var c := Vector3(d.z, 0, -d.x) * larg(n)
				if k > i: s += Vector2(P[k][0] - P[k - 1][0], P[k][2] - P[k - 1][2]).length()
				for q in [-1.0, 0.0, 1.0]: st.set_uv(Vector2(q, s)); st.set_normal(Vector3.UP); st.set_tangent(Plane(1, 0, 0, 1)); st.add_vertex(p + c * q + (Vector3(0, 0.04, 0) if q == 0 else Vector3.ZERO) - o)
				if k > i: for q in 2: for w in [0, 1, 3, 1, 4, 3]: st.add_index(no - 3 + q + w)
				no += 3
			var m := MeshInstance3D.new(); m.mesh = st.commit(); m.position = o; var mr := matroute(2.0 if larg(n) > 5 else 3.0 if n.begins_with("ch_") else 0.0, larg(n)); m.material_override = mr; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if false else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 2200 if P[0][1] < 300 else 1500; add_child(m); i = f
		var po: Array = D.routes[n].pont
		if po:
			for k in range(int(po[0]) - 1, int(po[1]) + 1):
				var a := Vector3(P[k][0], P[k][1], P[k][2]); var b := Vector3(P[k + 1][0], P[k + 1][1], P[k + 1][2]); var c := (a + b) / 2; var L := a.distance_to(b) + 0.3; var r := atan2(b.x - a.x, b.z - a.z); var B := Basis(Vector3.UP, r); v.boite(self, c - Vector3(0, 0.65, 0), Vector3(larg(n) * 2 + 1.2, 1.3, L), pierre, r)
				for q in [-1.0, 1.0]: v.boite(self, c + B * Vector3(q * (larg(n) + 0.35), 0.45, 0), Vector3(0.35, 1.0, L), pierre, r); v.mur(c + B * Vector3(q * (larg(n) + 0.6), 1.2, 0), Vector3(0.8, 5, L), r)
			for z in [77.0, 109.0]: var m: Array = P[(int(po[0]) + int(po[1])) / 2]; v.boite(self, Vector3(m[0], -3.6, z), Vector3(larg(n) * 2 + 2, 9, 2.6), pierre)
func _arbres() -> void:
	var A := FileAccess.get_file_as_bytes("res://data/campagne_arbres.bin").to_float32_array(); var C := {}; var g := RandomNumberGenerator.new(); g.seed = 9
	for i in A.size() / 4:
		if _sur_route(A[i * 4], A[i * 4 + 2]): continue
		var k := Vector3i(int(floor(A[i * 4] / 200.0)), int(floor(A[i * 4 + 2] / 200.0)), g.randi() % 2)
		if not C.has(k): C[k] = []
		C[k].append(Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(1, g.randf_range(0.9, 1.25), 1) * A[i * 4 + 3]), Vector3(A[i * 4], A[i * 4 + 1], A[i * 4 + 2])))
	for k in C: _serie(Ville.RUE["arbre%d" % k.z], C[k], 720.0, true)
	for i in A.size() / 4:
		if _sur_route(A[i * 4], A[i * 4 + 2]): continue
		var k := Vector2i(int(floor(A[i * 4] / 12.0)), int(floor(A[i * 4 + 2] / 12.0)))
		if not troncs.has(k): troncs[k] = []
		troncs[k].append(Vector3(A[i * 4], A[i * 4 + 2], 0.25))
static func _sur_route(x: float, z: float) -> bool: return x > 1500.0 and absf(z - 585.0) < 60.0 and sur(x, z, 5.0) or x < -1380.0 and x > -1600.0 and absf(z - 330.0) < 12.0 and sur(x, z, 2.0)   # les routes de l’aéroport et de la prison
static var troncs := {}
## un tronc touché ? renvoie de combien il faut s'écarter
static func tronc(x: float, z: float, r: float) -> Vector2:
	var k := Vector2i(int(floor(x / 12.0)), int(floor(z / 12.0)))
	for i in range(-1, 2): for j in range(-1, 2): for t: Vector3 in troncs.get(k + Vector2i(i, j), []): var d := Vector2(x - t.x, z - t.y); var l := d.length(); if l < r + t.z: return d / maxf(l, 0.01) * (r + t.z - l)
	return Vector2.ZERO
func _serie(m: Mesh, L: Array, loin: float, ombre := false) -> void:
	if L.is_empty(): return
	var o: Vector3 = L[0].origin; var x := MultiMesh.new(); x.transform_format = MultiMesh.TRANSFORM_3D; x.mesh = m; x.instance_count = L.size(); for i in L.size(): x.set_instance_transform(i, Transform3D(L[i].basis, L[i].origin - o))
	var n := MultiMeshInstance3D.new(); n.multimesh = x; n.position = o; n.visibility_range_end = loin; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)

# ───── les endroits
func pose(n: String, x: float, z: float, r := 0.0, e := 1.0, plein := true, y := -99.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = MES[n] if MES.has(n) else Maison.mesh(n); var p := Vector3(x, terrain(x, z) if y < -90 else y, z); m.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p); m.visibility_range_end = 900.0; add_child(m)
	if n == "hangar": var a := m.mesh.get_aabb(); var tol := StandardMaterial3D.new(); tol.albedo_texture = load("res://assets/tex/rideau_fer.webp"); tol.albedo_color = Color(0.62, 0.63, 0.62); tol.uv1_scale = Vector3(6, 2, 1); tol.metallic = 0.3; tol.roughness = 0.6; v.boite(self, p + Basis(Vector3.UP, r) * Vector3(a.get_center().x, a.size.y * 0.30, a.position.z + 0.25) * e, Vector3(a.size.x * 0.94, a.size.y * 0.60, 0.12) * e, tol, r)   # le grand côté est fermé
	if plein: var b := m.mesh.get_aabb(); v.mur(p + Basis(Vector3.UP, r) * b.get_center() * e, b.size * e, r)
	return m
func _tracteur(x: float, z: float, r: float) -> void: var m := pose("tracteur", x, z, r, 1.0, false); v.engins.append(["tracteur", m, m.position, r])
func maisonnette(m: String, x: float, z: float, r: float, nom: String, genre := "maison", e := 1.0) -> Dictionary:
	var y := terrain(x, z); var T: Array = Ville.T[m].t; var B := Basis(Vector3.UP, r); var bas := y; var haut := y
	for q in [[-0.48, 0], [0.48, 0], [-0.48, -1], [0.48, -1], [0, -0.5]]: var w := B * Vector3(T[0] * e * q[0], 0, T[2] * e * q[1]); var h := terrain(x + w.x, z + w.z); bas = minf(bas, h); haut = maxf(haut, h)
	y = maxf(y, minf(haut, y + 0.35)); var o := v.batir(m, Vector3(x, y + 0.05, z), r, genre, e, e, e); o.nom = nom
	if y - bas > 0.15:      # une assise de pierre là où le terrain descend
		if not pierre: pierre = StandardMaterial3D.new(); pierre.albedo_texture = load("res://assets/tex/pierre.webp"); pierre.albedo_color = Color(0.62, 0.60, 0.57); pierre.uv1_triplanar = true; pierre.uv1_world_triplanar = true; pierre.uv1_scale = Vector3.ONE * 0.5; pierre.roughness = 0.9
		var hp := y - bas + 0.5; v.boite(self, Vector3(x, y + 0.02 - hp / 2, z) + B * Vector3(0, 0, -T[2] * e / 2 + 0.02), Vector3(T[0] * e - 0.03, hp, T[2] * e - 0.03), pierre, r)
	return o
var pierre: StandardMaterial3D
## une maison à cet endroit laisse-t-elle la route libre ? (deux mètres de marge, cinq devant la porte)
static func degage(m: String, x: float, z: float, r: float, e := 1.0, marge := 2.0) -> bool:
	var T: Array = Ville.T[m].t; var B := Basis(Vector3.UP, r); var a: float = T[0] * e / 2 + marge; var nx := int(a / 2.0) + 1
	for i in range(-nx, nx + 1): for j in range(-1, int(T[2] * e / 2.0) + 3): var w := B * Vector3(a * i / nx, 0, 2.0 - j * 2.0); if sur(x + w.x, z + w.z, 0.5): return false
	return true
static func sur(x: float, z: float, marge := 0.0) -> bool: var r := route(x, z, 8.9 if marge < 1.2 else 20.0); return not r.is_empty() and r[0] < larg(r[2]) + marge
func _bois(c: Color) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/bois.webp"); m.albedo_color = c; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * 0.7; m.roughness = 0.9; return m
func cloture(L: Array, haut := 1.1, grillage := false) -> void:   # suite de points [x, z]
	var bois := _bois(Color(0.75, 0.62, 0.48)); var gr := StandardMaterial3D.new(); gr.albedo_color = Color(0.5, 0.53, 0.55, 0.30); gr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gr.metallic = 0.6; gr.roughness = 0.4; gr.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in L.size() - 1:
		var a := Vector2(L[i][0], L[i][1]); var b := Vector2(L[i + 1][0], L[i + 1][1]); var n := maxi(1, int(a.distance_to(b) / 3.0)); var r := atan2(b.x - a.x, b.y - a.y); var deb := a
		for k in n:
			var p := a.lerp(b, float(k) / n); var q := a.lerp(b, float(k + 1) / n); var c := (p + q) / 2; var y := terrain(c.x, c.y); var ouvert := sur(c.x, c.y, 1.9)
			if ouvert or k == n - 1:
				var f := p if ouvert else q
				if f.distance_to(deb) > 0.5: var m := (deb + f) / 2; v.mur(Vector3(m.x, terrain(m.x, m.y) + 1, m.y), Vector3(0.3, 6, deb.distance_to(f)), r)
				deb = q
			if ouvert: continue
			v.boite(self, Vector3(p.x, terrain(p.x, p.y) + haut / 2, p.y), Vector3(0.12, haut, 0.12), bois if not grillage else gr)
			if grillage: v.boite(self, Vector3(c.x, y + haut / 2, c.y), Vector3(0.03, haut, p.distance_to(q)), gr, r)
			else: for h in [0.45, 0.9]: v.boite(self, Vector3(c.x, y + haut * h, c.y), Vector3(0.05, 0.12, p.distance_to(q)), bois, r)
func _lieux() -> void:
	var S: Dictionary = D.sites; _ferme(S.ferme); _piste(S.piste); _usine(S.usine); _divers(S); Terroir.batir(self)
func _serre(x: float, z: float, r: float, L: float) -> void:   # tunnel de culture : arceaux, bâche, plants dedans
	var y := terrain(x, z); var B := Basis(Vector3.UP, r); var o := Vector3(x, y, z); var fer := StandardMaterial3D.new(); fer.albedo_color = Color(0.75, 0.77, 0.78); fer.metallic = 0.7; fer.roughness = 0.4
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 12
	for i in N:
		var a := PI * i / N; var b := PI * (i + 1) / N; var P := Vector3(cos(a) * 3.6, sin(a) * 3.0, 0); var Q := Vector3(cos(b) * 3.6, sin(b) * 3.0, 0); var n := Vector3(cos((a + b) / 2), sin((a + b) / 2), 0); var h := Vector3(0, 0, L / 2)
		for q in [P - h, Q - h, P + h, P + h, Q - h, Q + h]: st.set_normal(n); st.add_vertex(q)
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.transform = Transform3D(B, o); var ba := StandardMaterial3D.new(); ba.albedo_color = Color(0.92, 0.95, 0.93, 0.34); ba.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ba.cull_mode = BaseMaterial3D.CULL_DISABLED; ba.roughness = 0.25; ba.emission_enabled = true; ba.emission = Color(0.55, 0.25, 0.75); ba.emission_energy_multiplier = 0.12; m.material_override = ba; add_child(m)
	var k := -L / 2
	while k <= L / 2 + 0.1:
		for i in N: var a := PI * i / N; var b := PI * (i + 1) / N; var P := Vector3(cos(a) * 3.6, sin(a) * 3.0, k); var Q := Vector3(cos(b) * 3.6, sin(b) * 3.0, k); var t := v.boite(self, o + B * ((P + Q) / 2), Vector3(0.06, P.distance_to(Q), 0.06), fer); t.basis = B * Basis(Vector3.BACK, (a + b) / 2)
		k += 4.0
	var A := []; for i in int(L / 1.5): for q in [-2.3, -0.95, 0.95, 2.3]: A.append(Transform3D(Basis(Vector3.UP, i * 1.7 + q), o + B * Vector3(q, 0.0, -L / 2 + 1.0 + i * 1.5)))
	_serie(MES.plant1, A, 160.0); for s in [-1.0, 1.0]: v.mur(o + B * Vector3(s * 3.6, 1, 0), Vector3(0.3, 4, L), r)
	for i in int(L / 8): var l := OmniLight3D.new(); l.position = o + B * Vector3(0, 2.5, -L / 2 + 4 + i * 8); l.light_color = Color(0.8, 0.45, 1.0); l.light_energy = 1.2; l.omni_range = 7; l.distance_fade_enabled = true; l.distance_fade_begin = 60; l.distance_fade_length = 20; add_child(l)
func _ferme(s: Array) -> void:   # l'herbe
	var x: float = s[0]; var z: float = s[2]; var A := []
	for i in 14: for j in 26: A.append(Transform3D(Basis(Vector3.UP, i * 2.3 + j).scaled(Vector3.ONE * (0.8 + 0.4 * fposmod(sin(i * 12.9 + j * 78.2) * 43758.5, 1.0))), Vector3(x - 78 + i * 2.6, terrain(x - 78 + i * 2.6, z - 40 + j * 2.6), z - 40 + j * 2.6)))
	_serie(MES.plant2, A, 260.0)
	for i in 3: _serre(x - 20 + i * 10.5, z - 48, 0, 28)
	pose("grange", x + 14, z + 22, PI, 1.0); pose("silo", x - 8, z + 35); pose("silo", x - 1.5, z + 35); pose("chateau_eau", x - 32, z + 34); _tracteur(x + 2, z + 4, 0.6); pose("caravane", x + 46, z - 14, 0.4); pose("cabane", x - 36, z + 6, PI / 2); pose("epouvantail", x - 60, z - 6, 2.0, 1, false); pose("van", x + 30, z + 2, 2.2); pose("chien", x + 9, z + 8, 2.0, 1, false)
	maisonnette("ferme", x + 52, z + 34, PI, "FERME DES GARRIGUES", "maison", 0.8)
	for i in 14: pose("foin", x + 24 + (i % 4) * 1.75, z + 9 + (i / 4) * 0.95, PI / 2, 1, i < 4, terrain(x + 24, z + 9) + (0.0 if i < 8 else 0.82))
	cloture([[x + 62, z - 66], [x - 86, z - 66], [x - 86, z + 46], [x + 62, z + 46], [x + 62, z + 34]]); cloture([[x + 62, z + 18], [x + 62, z - 66]])
	for q in [[14, 14], [16.5, 14], [12, 14.5], [-20, -31], [-9.5, -31], [1, -31]]: caisses.append(["ferme", Vector3(x + q[0], terrain(x + q[0], z + q[1]), z + q[1]), "herbe"])
	for q in [[6, 0, 0.0], [-30, -20, 1.5], [40, 12, 3.0], [20, -40, 0.5], [-10, 20, 2.0]]: gardes.append(["ferme", x + q[0], z + q[1], q[2]])
	# la vie de la ferme : caisses et bidons devant la grange, table des gardes, arbres le long de la clôture
	_des([["wooden_crate_01", 6, 13.5, 0.2, 1.1], ["wooden_crate_01", 7.2, 13.2, 1.4, 1.1], ["barrel_03", 8.6, 12.6], ["barrel_03", 9.3, 12.9, 1.0], ["barrel_03", 9.0, 12.1, 2.0], ["hand_truck", 11, 12.4, 0.6], ["old_tyre", 4, 8, 0.4], ["old_tyre", 4.5, 8.8, 1.4], ["wooden_picnic_table", 40, -6, 0.3], ["wooden_picnic_table", -26, -2, 1.2], ["wooden_crate_01", -24, -30, 0.1, 1.2], ["wooden_crate_01", -23.6, -28.7, 0.9, 1.2], ["barrel_03", 6, -34], ["barrel_03", 6.7, -34.4, 1.0], ["bidon", -4, -33, 1.0], ["bidon", -4.7, -33.2, 2.0], ["planter_box_01", 50, 20], ["ladder_sectioned_01", 21, 14, 0.4], ["concrete_road_barrier", 58, 15, 1.57], ["concrete_road_barrier", 58, 36, 1.57], ["foin", -50, 34, 0.4], ["foin", -48, 34.6, 1.1], ["foin", -40, -52, 2.0]], x, z)
	for i in 12: for q in [[-83.0, -60 + i * 9.0], [-74.0 + i * 11.5, -63.0]]: if (i * 7 + int(q[0])) % 4 != 0: _un_arbre(x + q[0] + sin(i * 3.1) * 1.4, z + q[1] + cos(i * 2.3) * 1.2)
	_brasero(x + 36, z - 2); _brasero(x - 30, z - 6); _mat_lampe(x + 22, z + 12); _mat_lampe(x - 12, z - 28)
## des objets posés d'un coup : [nom, x, z, tour, taille]
func _des(L: Array, x: float, z: float) -> void: for q in L: pose(q[0], x + q[1], z + q[2], q[3] if q.size() > 3 else 0.0, q[4] if q.size() > 4 else 1.0).visibility_range_end = 260.0
## un bidon où brûle du bois : les gardes s'y chauffent
func _brasero(x: float, z: float) -> void:
	pose("bidon", x, z); var y := terrain(x, z); var h: float = MES.bidon.get_aabb().size.y; var br := v.boite(self, Vector3(x, y + h - 0.02, z), Vector3(0.40, 0.06, 0.40), _lum(Color(1.0, 0.36, 0.08))); br.visibility_range_end = 200.0
	var l := OmniLight3D.new(); l.position = Vector3(x, y + h + 0.5, z); l.light_color = Color(1.0, 0.52, 0.2); l.light_energy = 2.2; l.omni_range = 11; l.distance_fade_enabled = true; l.distance_fade_begin = 90; add_child(l)
func _mat_lampe(x: float, z: float) -> void:
	var y := terrain(x, z); var fer := StandardMaterial3D.new(); fer.albedo_color = Color(0.20, 0.21, 0.22); fer.metallic = 0.6; fer.roughness = 0.5; v.boite(self, Vector3(x, y + 3.0, z), Vector3(0.12, 6.0, 0.12), fer); v.boite(self, Vector3(x + 0.35, y + 5.95, z), Vector3(0.9, 0.12, 0.26), fer); v.boite(self, Vector3(x + 0.55, y + 5.87, z), Vector3(0.42, 0.05, 0.2), _lum(Color(1.0, 0.86, 0.6))); v.mur(Vector3(x, y + 1.5, z), Vector3(0.2, 3, 0.2))
	var l := OmniLight3D.new(); l.position = Vector3(x + 0.55, y + 5.4, z); l.light_color = Color(1.0, 0.85, 0.6); l.light_energy = 2.6; l.omni_range = 17; l.distance_fade_enabled = true; l.distance_fade_begin = 130; add_child(l)
func _piste(s: Array) -> void:   # la cocaïne
	var x: float = s[0]; var z: float = s[2]; var y: float = s[1]; var m := MeshInstance3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[-1, 0], [-1, 1], [1, 0], [1, 0], [-1, 1], [1, 1]]: st.set_uv(Vector2(q[0], q[1] * 520.0)); st.set_normal(Vector3.UP); st.set_tangent(Plane(0, 0, 1, 1)); st.add_vertex(Vector3(-260 + q[1] * 520.0, 0.06, q[0] * 11.0))
	m.mesh = st.commit(); m.position = Vector3(x, y, z); m.material_override = matroute(1.0, 11.0); add_child(m)
	for i in 14: for q in [-1.0, 1.0]: var b := v.boite(self, Vector3(x - 255 + i * 39, y + 0.2, z + q * 11.8), Vector3(0.25, 0.4, 0.25), _lum(Color(1, 0.75, 0.3))); b.visibility_range_end = 700
	avion = Node3D.new(); avion.position = Vector3(x + 90, y, z + 3); avion.rotation.y = -PI / 2; add_child(avion); var a := MeshInstance3D.new(); a.mesh = MES.avion; avion.add_child(a); var he := MeshInstance3D.new(); var hb := BoxMesh.new(); hb.size = Vector3(1.9, 0.13, 0.05); he.mesh = hb; he.position = Vector3(0, 1.25, 3.7); avion.add_child(he); v.engins.append(["coucou", avion, avion.position, -PI / 2])
	for i in 3: pose("hangar", x - 60 + i * 24, z - 34, 0); 
	pose("navire", 2330, z + 60, 0.15, 1.0, false, -5.0)
	var g := 0; for q in [[-22, -20], [-18.5, -20], [-15, -20], [30, -24], [33.5, -24], [40, 20]]: g += 1; pose("conteneur%d" % (g % 4), x + q[0], z + q[1], 0)
	pose("conteneur1", x - 18.5, z - 20, 0, 1, true, y + 2.6); pose("van", x + 10, z - 16, 1.2); pose("caravane", x - 80, z - 20, 1.0); pose("chien", x + 20, z - 12, 1.0, 1, false)
	for i in 8: pose("bidon", x + 52 + (i % 4) * 0.7, z - 24 + (i / 4) * 0.7, i, 1, i < 1)
	cloture([[x - 130, z - 46], [x + 130, z - 46], [x + 130, z - 16]], 2.4, true); cloture([[x - 130, z - 46], [x - 130, z - 16]], 2.4, true)
	for q in [[86, 6.5], [88, 7], [84, 7], [-60, -26], [-36, -26], [-12, -26]]: caisses.append(["piste", Vector3(x + q[0], y, z + q[1]), "cocaine"])
	for q in [[80, 0, 0.0], [95, -8, 2.0], [10, -10, 1.0], [-50, -14, 0.0], [40, -14, 3.0], [-90, -8, 1.5]]: gardes.append(["piste", x + q[0], z + q[1], q[2]])
	_des([["wooden_crate_01", 44, -17, 0.1, 1.2], ["wooden_crate_01", 45.4, -17.3, 0.8, 1.2], ["wooden_crate_01", 44.6, -18.6, 0.3, 1.2], ["barrel_03", 47, -18], ["barrel_03", 47.7, -18.3], ["hand_truck", 43, -15.6, 2.0], ["wooden_picnic_table", -72, -17, 0.2], ["old_tyre", -46, -21], ["old_tyre", -45.4, -21.6, 1.0], ["old_tyre", -46.2, -22.2, 2.0], ["concrete_road_barrier", -112, -18, 1.57], ["concrete_road_barrier", -112, -21, 1.57], ["concrete_road_barrier", 112, -18, 1.57], ["concrete_road_barrier", 112, -21, 1.57], ["tool_cart", 81, -15.5, 0.4], ["metal_tool_chest", 82.6, -15.8, 0.1], ["ladder_sectioned_01", 88, -14.8, 1.3], ["conteneur2", 62, -36, 1.57], ["conteneur0", 62, -39, 1.57], ["conteneur3", 90, -36, 0.1]], x, z)
	# la citerne à carburant et la manche à air
	var tole := StandardMaterial3D.new(); tole.albedo_color = Color(0.80, 0.80, 0.77); tole.metallic = 0.4; tole.roughness = 0.45; var ci := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1.25; cy.bottom_radius = 1.25; cy.height = 6.0; cy.material = tole; ci.mesh = cy; ci.position = Vector3(x + 104, y + 1.9, z - 26); ci.rotation.x = PI / 2; ci.visibility_range_end = 500; add_child(ci); v.mur(Vector3(x + 104, y + 1.5, z - 26), Vector3(2.5, 3, 6))
	for q in [-2.0, 2.0]: v.boite(self, Vector3(x + 104, y + 0.4, z - 26 + q), Vector3(2.0, 0.8, 0.35), tole)
	v.boite(self, Vector3(x + 104, y + 1.9, z - 26), Vector3(2.53, 0.35, 6.02), _rouge()); v.boite(self, Vector3(x - 100, y + 3, z - 15), Vector3(0.12, 6, 0.12), tole)
	for i in 5: var ma := MeshInstance3D.new(); var mc := CylinderMesh.new(); mc.top_radius = 0.46 - i * 0.05; mc.bottom_radius = 0.51 - i * 0.05; mc.height = 0.62; mc.material = _rouge() if i % 2 == 0 else tole; ma.mesh = mc; ma.position = Vector3(x - 99.4 + i * 0.6, y + 5.8 - i * i * 0.05, z - 15); ma.rotation.z = -PI / 2 - i * 0.07; ma.visibility_range_end = 500; add_child(ma)
	_brasero(x - 68, z - 19); _brasero(x + 36, z - 17); for i in 4: _mat_lampe(x - 84 + i * 50, z - 18)
func _lum(c: Color) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = c; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = 3.0; return m
func _usine(s: Array) -> void:   # l'ecstasy
	var x: float = s[0]; var z: float = s[2]; var y: float = s[1]
	pose("usine", x - 34, z + 20, 0, 1.1); pose("usine", x + 36, z + 34, PI / 2, 0.9); pose("hangar", x - 4, z + 40, PI, 1.3); pose("hangar", x + 30, z - 10, -PI / 2, 1.0)
	for q in [[-14, -10, 0.0, 1], [-10.5, -10, 0.0, 2], [8, 12, 1.57, 0], [8, 15.5, 1.57, 3], [-50, -14, 0.3, 2]]: pose("conteneur%d" % q[3], x + q[0], z + q[1], q[2])
	for i in 22: pose("bidon", x + [12.0, -20.0, 26.0][i % 3] + (i / 3 % 4) * 0.68, z + [-4.0, 4.0, 18.0][i % 3] + (i / 12) * 0.7, i * 1.3, 1, i < 3)
	pose("van", x - 2, z - 24, 0.4); pose("caravane", x + 52, z - 20, 2.0); pose("chien", x + 2, z - 4, 0.0, 1, false)
	cloture([[x - 8, z - 58], [x - 74, z - 58], [x - 74, z + 60], [x + 74, z + 60], [x + 74, z - 58], [x + 8, z - 58]], 2.4, true)
	for q in [[-4, 28], [-1.5, 28], [1, 28], [24, -10], [24, -7.5], [-12, 3]]: caisses.append(["usine", Vector3(x + q[0], y, z + q[1]), "ecstasy"])
	for q in [[0, -30, PI], [-20, -6, 1.0], [18, 4, 2.0], [0, 24, 0.0], [44, 14, 3.0], [-48, 6, 1.2]]: gardes.append(["usine", x + q[0], z + q[1], q[2]])
	for q in [[0, -20], [-22, 14], [18, 26]]: var l := OmniLight3D.new(); l.position = Vector3(x + q[0], y + 5.5, z + q[1]); l.light_color = Color(0.75, 1.0, 0.7); l.light_energy = 2.5; l.omni_range = 18; l.distance_fade_enabled = true; l.distance_fade_begin = 120; add_child(l); v.boite(self, Vector3(x + q[0], y + 2.8, z + q[1]), Vector3(0.12, 5.6, 0.12), _bois(Color(0.5, 0.45, 0.4)))
	_des([["conteneur0", -52, 32, 1.57], ["conteneur3", -52, 35, 1.57], ["conteneur1", -58, 44, 0.0], ["conteneur2", 52, 48, 0.0], ["conteneur0", 48.5, 48, 0.0], ["conteneur1", -64, -30, 0.0], ["conteneur3", -64, -44, 0.0], ["concrete_road_barrier", -11, -48, 0.3], ["concrete_road_barrier", 11, -48, -0.3], ["concrete_road_barrier", -5, -38, 0.1], ["concrete_road_barrier", 5, -30, 0.0], ["wooden_crate_01", -6.4, 24, 0.2, 1.2], ["wooden_crate_01", -5.0, 24.2, 1.1, 1.2], ["wooden_crate_01", 4, 25, 0.4, 1.2], ["barrel_03", 5.6, 25], ["barrel_03", 6.3, 25.4], ["barrel_03", 6.0, 24.3], ["hand_truck", -8, 23, 1.0], ["old_tyre", 40, -34], ["old_tyre", 40.8, -34.4, 1.0], ["old_tyre", 40.3, -35.2, 2.0], ["old_tyre", 41.4, -35.0, 0.3], ["covered_car", 50, -40, 0.5], ["covered_car", -40, -40, 2.6], ["wooden_picnic_table", 46, 4, 0.7], ["metal_trash_can", 48.5, 4.5], ["ladder_sectioned_01", -18, 12, 0.4]], x, z)
	pose("conteneur2", x - 52, z + 33.4, 1.57, 1, true, y + 2.6)
	# les tuyaux entre les deux bâtiments, sur leurs portiques
	var rou := StandardMaterial3D.new(); rou.albedo_color = Color(0.42, 0.27, 0.18); rou.metallic = 0.4; rou.roughness = 0.7
	for q in [0.0, 0.55]: var tu := MeshInstance3D.new(); var tc := CylinderMesh.new(); tc.top_radius = 0.2; tc.bottom_radius = 0.2; tc.height = 46.0; tc.material = rou; tu.mesh = tc; tu.position = Vector3(x, y + 5.6, z + 14 + q); tu.rotation.z = PI / 2; tu.visibility_range_end = 500; add_child(tu)
	for i in 5: var px := x - 21 + i * 10.5; for q in [-0.6, 1.15]: v.boite(self, Vector3(px, y + 2.7, z + 14 + q), Vector3(0.2, 5.4, 0.2), rou); v.mur(Vector3(px, y + 1.5, z + 14 + q), Vector3(0.25, 3, 0.25))
	for i in 5: v.boite(self, Vector3(x - 21 + i * 10.5, y + 5.3, z + 14.28), Vector3(0.2, 0.2, 2.0), rou)
	_brasero(x + 3, z - 34); _brasero(x + 44, z + 1); _brasero(x - 22, z + 2); for q in [[-12, -44], [30, -24], [-44, -8], [6, 20]]: _mat_lampe(x + q[0], z + q[1])
	for i in 13: for q in [-79.0, 79.0]: if (i + int(q)) % 5 != 0: _un_arbre(x + q + sin(i * 2.0) * 1.5, z - 56 + i * 9.4)
func _divers(S: Dictionary) -> void:
	var p: Array = S.phare; pose("phare", p[0] + 20, p[2] - 6); maisonnette("cott", p[0] - 6, p[2] + 24, PI, "MAISON DU PHARE", "maison", 0.9)
	p = S.port; for i in 5: pose("barque", p[0] + 62 + (i % 2) * 5, p[2] - 30 + i * 11, i * 0.4, 1, false, -3.75)
	var bois := _bois(Color(0.6, 0.52, 0.44)); v.boite(self, Vector3(p[0] + 55, 0.5, p[2] + 4), Vector3(64, 0.3, 4), bois); for i in 8: for q in [-1.8, 1.8]: v.boite(self, Vector3(p[0] + 26 + i * 8, -2.4, p[2] + 4 + q), Vector3(0.35, 6.4, 0.35), bois)
	for q in [["cott", -34, -14, 0.0], ["lemc", -14, -16, 0.0], ["niv1", 8, -15, 0.0], ["cabane", -30, 26, PI], ["cabane", -18, 27, PI]]:
		if q[0] == "cabane": pose("cabane", p[0] + q[1], p[2] + q[2], q[3])
		else: maisonnette(q[0], p[0] + q[1], p[2] + q[2], q[3], "MAISON DE PÊCHEUR")
	p = S.domaine; var o := maisonnette("palais", p[0], p[2] + 10, 0, "CHÂTEAU DE MONTREVEL", "villa", 1.0); o.riche = 2; cloture([[p[0] - 40, p[2] + 60], [p[0] - 46, p[2] - 40], [p[0] + 46, p[2] - 40], [p[0] + 40, p[2] + 60]], 1.6); for i in 6: for q in [-1.0, 1.0]: _un_arbre(p[0] + q * 9, p[2] + 18 + i * 9)
	p = S.casse; for i in 10: pose("conteneur%d" % (i % 4), p[0] - 30 + (i % 5) * 9, p[2] + 24 + (i / 5) * 7, 1.57)
	pose("hangar", p[0], p[2] - 10, 0, 1.2); _tracteur(p[0] + 20, p[2] + 4, 1.0); pose("caravane", p[0] - 24, p[2] - 2, 0.5)
	p = S.station; pose("hangar", p[0], p[2] - 26, 0, 0.8); var blanc := StandardMaterial3D.new(); blanc.albedo_color = Color(0.9, 0.9, 0.88); v.boite(self, Vector3(p[0], p[1] + 4.6, p[2] - 13), Vector3(16, 0.6, 8), blanc); v.boite(self, Vector3(p[0], p[1] + 4.6, p[2] - 8.9), Vector3(16, 0.6, 0.1), _lum(Color(0.85, 0.25, 0.12)))
	for q in [-6.0, 6.0]: v.boite(self, Vector3(p[0] + q, p[1] + 2.3, p[2] - 13), Vector3(0.4, 4.6, 0.4), blanc); v.mur(Vector3(p[0] + q * 0.5, p[1] + 1, p[2] - 13), Vector3(0.7, 2, 1.1))
	for n in ["hameau1", "hameau2", "hameau3"]:
		p = S[n]; var M := ["cott", "lemc", "niv1", "tro3", "cott", "niv2"]; var P := []
		for i in 6:      # autour de la place, chacune la porte vers le milieu ; jamais sur la route, jamais l'une sur l'autre
			var mo: String = M[(i + n.length() + int(p[0])) % 6]; var ok := false
			for da in [0.0, 0.2, -0.2, 0.4, -0.4, 0.6]:
				for d in [40.0, 45.0, 34.0, 50.0, 56.0, 30.0]:
					var a: float = i * TAU / 6 + 0.3 + da; var x: float = p[0] + cos(a) * d; var z: float = p[2] + sin(a) * d; var r := atan2(-cos(a), -sin(a)); if ok or not degage(mo, x, z, r) or P.any(func(q): return q.distance_to(Vector2(x, z)) < 25.0): continue
					ok = true; P.append(Vector2(x, z)); maisonnette(mo, x, z, r, "MAISON DE CAMPAGNE"); var w := Vector2(-sin(a), cos(a)) * (float(Ville.T[mo].t[0]) / 2 + 4.5); _un_arbre(x + w.x, z + w.y)
		_tracteur(p[0], p[2] + 6, 1.2); for i in 5: pose("foin", p[0] - 8 + i * 1.8, p[2] - 6, 1.57)
func _rouge() -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(0.75, 0.16, 0.10); m.roughness = 0.4; return m
func _un_arbre(x: float, z: float) -> void:
	if sur(x, z, 1.0): return
	var m := MeshInstance3D.new(); m.mesh = Ville.RUE["arbre%d" % (int(absf(x)) % 2)]; m.position = Vector3(x, terrain(x, z) - 0.1, z); m.visibility_range_end = 600; add_child(m); v.mur(m.position + Vector3.UP, Vector3(0.5, 3, 0.5))
