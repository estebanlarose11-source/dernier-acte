class_name Boutique extends Magasin
## Le magasin de vêtements : portants, étagères à chaussures, chapeaux, mannequins, cabines et miroirs. Tout ce qui est exposé est vraiment à vendre (Habits) ; on essaie dans Cabine.
const ENSEIGNES := [["RUE 13", "1c1c22"], ["ATELIER VALMÈRE", "2a3a4c"], ["FIL & CIE", "5a2a3a"], ["GRANDE TAILLE", "2f5a4a"]]
var coins: Array = []        # [{p : où l'on se tient, r : le rayon, n}]
var chic2 := false
static var _os := {}
static var _fig := {}

func _init(o0: Dictionary, nuit0 := 0.0, casse := false) -> void:
	chic2 = o0.get("lieu", "") == "tailleur" or int(o0.id) % 2 == 0; super._init(o0, nuit0, casse); if o0.get("lieu", "") == "tailleur": nom = "Chez Lison"
static func pieces() -> Array:   # [[pièce, modèle]] : tout ce qui se vend
	var L := []
	for i in 3: for k in Habits.TABLES[i]: for fe in [false, true]:
		var m: String = Habits.modele(i, k, fe) if Habits.va(i, k, fe) else ""; if m and not [i + 1, m] in L: L.append([i + 1, m])
	return L
## une pièce de vêtement toute seule, dans la forme d'un corps debout, sans squelette
static func figee(piece: int, mod: String) -> ArrayMesh:
	var cle := "%d%s" % [piece, mod]; if _fig.has(cle): return _fig[cle]
	var fe := "Female" in mod or mod.begins_with("f:"); if not _os.has(fe):
		var p := Perso.new("Female_Adult_13" if fe else "Male_Adult_05"); p.equiper(null); var O := {}; var t := Transform3D.IDENTITY; var n: Node = p.sq
		while n != p: t = (n as Node3D).transform * t; n = n.get_parent()
		for i in p.sq.get_bone_count(): O[p.sq.get_bone_name(i)] = t * p.sq.get_bone_global_pose(i)
		_os[fe] = O; p.free()
	var D := Habits.de(mod); var T: Array = []; for i in D.skin.get_bind_count(): T.append(_os[fe].get(D.skin.get_bind_name(i), Transform3D.IDENTITY) * D.skin.get_bind_pose(i))
	var src: ArrayMesh = Habits.mailles(mod, mod, mod, mod)[piece]; var A := src.surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var G: PackedFloat32Array = A[Mesh.ARRAY_TANGENT]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var U2: PackedVector2Array = A[Mesh.ARRAY_TEX_UV2]; var K: PackedColorArray = A[Mesh.ARRAY_COLOR]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	var nw := W.size() / V.size(); var R := {}; var v2 := PackedVector3Array(); var n2 := PackedVector3Array(); var g2 := PackedFloat32Array(); var u2 := PackedVector2Array(); var w2 := PackedVector2Array(); var k2 := PackedColorArray(); var i2 := PackedInt32Array()
	for i in I:
		if not R.has(i):
			R[i] = v2.size(); var p := Vector3.ZERO; var q := Vector3.ZERO; var tg := Vector3(G[i * 4], G[i * 4 + 1], G[i * 4 + 2]); var tn := Vector3.ZERO
			for k in nw: var w := W[i * nw + k]; if w > 0.0: var X: Transform3D = T[B[i * nw + k]]; p += X * V[i] * w; q += X.basis * N[i] * w; tn += X.basis * tg * w
			tn = tn.normalized(); v2.append(p); n2.append(q.normalized()); g2.append_array([tn.x, tn.y, tn.z, G[i * 4 + 3]]); u2.append(U[i]); w2.append(U2[i]); k2.append(K[i])
		i2.append(R[i])
	var F := []; F.resize(Mesh.ARRAY_MAX); F[Mesh.ARRAY_VERTEX] = v2; F[Mesh.ARRAY_NORMAL] = n2; F[Mesh.ARRAY_TANGENT] = g2; F[Mesh.ARRAY_TEX_UV] = u2; F[Mesh.ARRAY_TEX_UV2] = w2; F[Mesh.ARRAY_COLOR] = k2; F[Mesh.ARRAY_INDEX] = i2; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, F); _fig[cle] = m; return m
const PLATRE := Vector4(0.62, 0.60, 0.57, 1.0)
func _piece(i: int, k: String, fe: bool, x: Transform3D, coul := 0, motif := 0, mannequin := false) -> void:
	var mod := Habits.modele(i, k, fe); var n := MeshInstance3D.new(); n.mesh = figee(i + 1, mod); var m := Habits.matiere(i + 1, mod, PLATRE, coul, motif, false); if i == 0: m.set_shader_parameter("epaule", Habits.opt(0, k, "e", 0.0))
	m.set_shader_parameter("sans_peau", not mannequin); n.material_override = m; n.transform = x; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mannequin else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_end = 30.0; add_child(n)
func _tire(L: Array, fe: bool) -> Array: var K := L.filter(func(z): return Habits.va(z[0], z[1], fe)); return K[g.randi() % K.size()]
static func du_rayon(R: Array) -> Array:
	var L := []; for i in 5: for k in Habits.TABLES[i]: if Habits.rayon(i, k) in R: L.append([i, k])
	return L
## un portant contre le mur : la barre, les cintres, les vêtements de profil
func _portant(p: Vector3, r: float, l: float, R: Array, y: float, titre: String) -> void:
	var B_ := Basis(Vector3.UP, r); var fer := mat("", Color(0.08, 0.08, 0.09), 1, 0.35, 0.8); cyl(p + B_ * Vector3(0, y + 0.10, 0.34), 0.014, l, fer, B_ * Basis(Vector3.BACK, PI / 2)); for s in [-1.0, 1.0]: cyl(p + B_ * Vector3(s * l / 2, y + 0.10, 0.17), 0.012, 0.34, fer, B_ * Basis(Vector3.RIGHT, PI / 2))
	var L_ := du_rayon(R); var n := int(l / 0.21); var z: Array = []
	for i in n:
		if i % 2 == 0 or z.is_empty(): z = _tire(L_, i % 4 < 2 != (graine % 2 == 0))
		var fe := i % 4 < 2 != (graine % 2 == 0); if not Habits.va(z[0], z[1], fe): fe = not fe
		var c := g.randi() % 16 if g.randf() < 0.45 else 0; var mo := 0; if int(Habits.opt(z[0], z[1], "m")) and g.randf() < 0.45: mo = Habits.MOTIFS[1 + g.randi() % (Habits.MOTIFS.size() - 1)][0]
		var h := 1.46 if not fe else 1.40; if z[0] == 1: h = 1.02
		var q := p + B_ * Vector3(-l / 2 + (i + 0.5) * l / n, y, 0.34); _piece(z[0], z[1], fe, Transform3D(B_ * Basis(Vector3.UP, PI / 2 + g.randf_range(-0.10, 0.10)) * Basis.from_scale(Vector3(0.92, 1.0, 0.42)), q + Vector3(0, -h, 0)), c, mo)
		cyl(q + Vector3(0, 0.03, 0), 0.006, 0.12, fer); b(q + Vector3(0, -0.035, 0), Vector3(0.012, 0.018, 0.36 if z[0] == 0 else 0.30), mat("bois", Color(0.55, 0.38, 0.24), 1.0, 0.5), false, r)
	texte(p + B_ * Vector3(0, y + 0.42, 0.06), r, titre.to_upper(), 0.15, Color(0.95, 0.90, 0.80) if chic2 else Color(0.10, 0.10, 0.12))
func _pile(p: Vector3, n: int, r: float, t := Vector3(0.30, 0.035, 0.24)) -> void:   # vêtements pliés
	var c: Color = [Color(0.10, 0.11, 0.13), Color(0.62, 0.62, 0.60), Color(0.13, 0.19, 0.32), Color(0.45, 0.12, 0.12), Color(0.36, 0.38, 0.24), Color(0.70, 0.60, 0.46)][g.randi() % 6]
	for i in n: b(p + Vector3(g.randf_range(-0.006, 0.006), t.y * (i + 0.5), 0), t * Vector3(g.randf_range(0.95, 1.0), 0.90, 1), mat("", c.lightened(0.10) if i % 3 else c.lightened(0.25), 1, 0.95), false, r + g.randf_range(-0.04, 0.04))
func _mannequin(p: Vector3, r: float, fe: bool, T: Array) -> void:   # T : [haut, bas, chaussures, chapeau, lunettes, couleur, motif]
	var X := Transform3D(Basis(Vector3.UP, r), p); for i in 3: if T[i] and Habits.va(i, T[i], fe): _piece(i, T[i], fe, X, T[5] if i == 0 else 0, T[6] if i == 0 else 0, true)
	var pl := mat("", Color(0.80, 0.79, 0.77), 1, 0.35); var h := 1.60 if fe else 1.66; var tete := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.082; s.height = 0.235; s.radial_segments = 28; tete.mesh = s; tete.material_override = pl; tete.position = p + Vector3(0, h, 0) + Basis(Vector3.UP, r) * Vector3(0, 0, 0.018); add_child(tete); cyl(p + Vector3(0, h - 0.13, 0), 0.050, 0.14, pl)
	if T[3]: _coiffe(3, T[3], Transform3D(Basis(Vector3.UP, r), p + Vector3(0, h - 0.028, 0) + Basis(Vector3.UP, r) * Vector3(0, 0, 0.035)), g.randi() % 8)
	if T[4]: _coiffe(4, T[4], Transform3D(Basis(Vector3.UP, r), p + Vector3(0, h - 0.015, 0) + Basis(Vector3.UP, r) * Vector3(0, 0, 0.022)), 0)
	cyl(p + Vector3(0, 0.006, 0), 0.24, 0.012, mat("metal", Color(0.7, 0.7, 0.72), 0.5, 0.3, 0.9)); mur(p + Vector3(0, 0.9, 0), Vector3(0.45, 1.8, 0.45))
func _coiffe(i: int, k: String, x: Transform3D, coul: int) -> void:
	var n := Habits.objet(k, coul); n.transform = x * n.transform; add_child(n)
func _coin(p: Vector3, r: String) -> void: coins.append({"p": p, "r": r, "n": Habits.RAYONS[r]})

func _mode() -> void:
	H = 3.4; env.ambient_light_energy = 0.8; var bois := mat("bois", Color(0.90, 0.72, 0.54) if chic2 else Color(1.0, 0.90, 0.76), 0.6, 0.45); var noir := mat("", Color(0.06, 0.06, 0.07), 1, 0.4); var or_ := mat("laiton", Color(0.95, 0.80, 0.50), 0.6, 0.25, 1.0) if chic2 else mat("metal", Color(0.75, 0.76, 0.78), 0.5, 0.3, 0.9)
	if chic2: _murs(mat("parquet", Color(0.95, 0.86, 0.74), 0.5, 0.4), mat("", _ton(Color(0.26, 0.33, 0.32)), 1, 0.85), mat("bois", Color(0.78, 0.62, 0.46), 0.6, 0.45), mat("", Color(0.88, 0.86, 0.82), 1, 0.9))
	else: _murs(mat("beton", Color(0.62, 0.62, 0.62), 0.4, 0.35), mat("", Color(0.80, 0.80, 0.78), 1, 0.9), null, mat("", Color(0.10, 0.10, 0.11), 1, 0.9))
	var g0 := -W / 2; var d0 := W / 2
	# à gauche : trois portants ; à droite : pantalons, chaussures, chapeaux
	var LG := [[["costumes"], "Costumes"], [["chemises", "pulls"], "Chemises et pulls"], [["tshirts"], "T-shirts"]] if chic2 else [[["vestes"], "Vestes"], [["pulls", "chemises"], "Sweats et chemises"], [["tshirts"], "T-shirts"]]
	for i in 3:
		var z := 3.9 - i * 2.9; _portant(Vector3(g0, 0, z), PI / 2, 2.4, LG[i][0], 1.86, LG[i][1]); b(Vector3(g0 + 0.24, 0.20, z), Vector3(0.44, 0.05, 2.4), bois); for j in 5: _pile(Vector3(g0 + 0.25, 0.225, z - 0.95 + j * 0.47), 2 + g.randi() % 4, PI / 2)
		mur(Vector3(g0 + 0.3, 1, z), Vector3(0.6, 2, 2.4)); _coin(Vector3(g0 + 1.05, 0, z - 0.55), LG[i][0][0]); _coin(Vector3(g0 + 1.05, 0, z + 0.55), LG[i][0][-1] if LG[i][0].size() > 1 else ("vestes" if LG[i][0][0] == "costumes" else LG[i][0][0])); lampe(Vector3(g0 + 1.2, 2.75, z), Color(1.0, 0.93, 0.82), 1.0, 3.4); b(Vector3(g0 + 0.62, 2.62, z), Vector3(0.05, 0.05, 2.3), lum(Color(1.0, 0.93, 0.82), 4.0))
	_portant(Vector3(d0, 0, 3.9), -PI / 2, 2.4, ["jeans", "pantalons", "joggings", "jupes"], 1.70, "Pantalons et shorts"); mur(Vector3(d0 - 0.3, 1, 3.9), Vector3(0.6, 2, 2.4)); b(Vector3(d0 - 0.24, 0.32, 3.9), Vector3(0.44, 0.05, 2.4), bois); for j in 5: _pile(Vector3(d0 - 0.25, 0.345, 2.95 + j * 0.47), 3 + g.randi() % 4, -PI / 2, Vector3(0.32, 0.04, 0.24))
	for j in 4: _coin(Vector3(d0 - 1.05, 0, 3.0 + j * 0.6), ["jupes", "joggings", "pantalons", "jeans"][j])
	_chaussures(Vector3(d0, 0, 1.0), bois, noir); _chapeaux(Vector3(d0, 0, -1.9), bois, noir)
	for z in [3.9, 1.0, -1.9]: lampe(Vector3(d0 - 1.2, 2.75, z), Color(1.0, 0.93, 0.82), 1.0, 3.4); b(Vector3(d0 - 0.62, 2.62, z), Vector3(0.05, 0.05, 2.3), lum(Color(1.0, 0.93, 0.82), 4.0))
	# les tables du milieu, et un podium de mannequins
	for i in 2:
		var z := 2.6 - i * 3.0; b(Vector3(0, 0.80, z), Vector3(1.7, 0.06, 0.95), bois); for x in [-0.75, 0.75]: for w in [-0.38, 0.38]: b(Vector3(x, 0.39, z + w), Vector3(0.05, 0.78, 0.05), or_)
		b(Vector3(0, 0.25, z), Vector3(1.55, 0.04, 0.85), bois); mur(Vector3(0, 0.5, z), Vector3(1.7, 1.0, 0.95)); for x in 4: for w in 2: _pile(Vector3(-0.62 + x * 0.41, 0.83, z - 0.22 + w * 0.44), 2 + g.randi() % 5, 0.0)
		for x in 3: _pile(Vector3(-0.5 + x * 0.5, 0.27, z), 4, 0.0, Vector3(0.34, 0.05, 0.26))
		_coin(Vector3(0, 0, z + 0.95), "tshirts" if i == 0 else "pulls"); _suspension(Vector3(0, 2.35, z), Color(1.0, 0.90, 0.75), 1.5, Color(0.08, 0.08, 0.09), 4.2)
	b(Vector3(0, 0.09, 1.1), Vector3(2.6, 0.18, 0.95), noir, true); b(Vector3(0, 0.185, 1.1), Vector3(2.5, 0.012, 0.85), mat("", Color(0.85, 0.84, 0.82), 1, 0.3)); var P := [["noir", "ville", "derby", "", "", 0, 0], ["ciel", "chino", "daim", "feutre", "vue", 0, 0], ["marine", "costumem", "cuir", "", "aviateur", 0, 0]] if chic2 else [["capuche", "jog", "colorees", "casquette", "", 5, 10], ["tee", "cargo", "rangers", "bob", "soleil", 1, 11], ["survet", "jog", "course", "bandana", "", 0, 0]]
	for i in 3: _mannequin(Vector3(-0.85 + i * 0.85, 0.19, 1.1), [0.25, 0.0, -0.25][i], i == 1, P[i])
	for s in [-1.0, 1.0]:   # la vitrine
		b(Vector3(s * 3.1, 0.12, L / 2 - 0.55), Vector3(3.2, 0.24, 0.9), noir, true)
		for i in 2: _mannequin(Vector3(s * (2.3 + i * 1.5), 0.25, L / 2 - 0.55), 0.15 * s, (i + int(s > 0)) % 2 == 0, [["cuir", "brut", "rangers", "", "soleil", 0, 0], ["anthracite", "costume", "derby", "", "", 0, 0], ["pastel", "clair", "escarpins", "", "rondes", 0, 0], ["bomber", "troue", "blanches", "bonnet", "", 0, 0]][i + (2 if s > 0 else 0)])
	# au fond : les cabines à rideau, le grand miroir, la caisse
	var zf := -L / 2; var ri := mat("", Color(0.42, 0.07, 0.11) if chic2 else Color(0.13, 0.20, 0.30), 1, 0.95); _velouter(ri, Color(0.42, 0.07, 0.11) if chic2 else Color(0.13, 0.20, 0.30))
	for i in 3:
		var x := g0 + 0.85 + i * 1.35; for s in [-0.66, 0.66]: b(Vector3(x + s, 1.15, zf + 0.75), Vector3(0.05, 2.3, 1.5), bois, true)
		cyl(Vector3(x, 2.22, zf + 1.5), 0.012, 1.3, or_, Basis(Vector3.BACK, PI / 2)); var ouvert := i == 1
		_drape(Vector3(x - (0.42 if ouvert else 0.0), 1.15, zf + 1.5), 0.40 if ouvert else 1.24, 2.10, 0.0, ri)
		b(Vector3(x, 1.2, zf + 0.03), Vector3(0.8, 1.9, 0.03), mat("", Color(0.75, 0.78, 0.80), 1, 0.04, 1.0)); b(Vector3(x, 0.45, zf + 0.3), Vector3(1.1, 0.05, 0.4), bois); lampe(Vector3(x, 2.5, zf + 0.9), Color(1.0, 0.92, 0.80), 0.7, 2.2)
	texte(Vector3(g0 + 2.2, 2.62, zf + 1.55), 0.0, "CABINES", 0.17, Color(0.95, 0.90, 0.80)); pts.cabine = Vector3(g0 + 2.2, 0, zf + 2.2)
	_glace(g0 + 0.035, 1.35, zf + 2.55, Vector2(1.1, 2.1)); b(Vector3(g0 + 0.01, 1.35, zf + 2.55), Vector3(0.02, 2.24, 1.24), or_)
	var zc := zf + 1.75; b(Vector3(3.2, 0.52, zc), Vector3(3.2, 1.04, 0.65), bois, true); b(Vector3(3.2, 1.06, zc), Vector3(3.3, 0.05, 0.75), mat("marbre_noir", Color(0.85, 0.85, 0.85), 0.6, 0.12) if chic2 else mat("", Color(0.90, 0.90, 0.89), 1, 0.3)); mur(Vector3(3.2, 1.5, zc), Vector3(3.2, 3.0, 0.65)); _tiroir(Vector3(3.9, 1.09, zc)); pts.comptoir = Vector3(2.9, 0, zc + 1.0)
	b(Vector3(3.2, 1.75, zf + 0.06), Vector3(3.6, 1.9, 0.08), bois); texte(Vector3(3.2, 2.45, zf + 0.12), 0.0, _nom_neon() if o.y > 0 or nom != "" else "MODE", 0.24, Color(1.0, 0.90, 0.72)); for i in 3: b(Vector3(3.2, 1.25 + i * 0.36, zf + 0.22), Vector3(3.2, 0.03, 0.28), or_); for j in 6: if j != 2: _pile(Vector3(1.85 + j * 0.54, 1.265 + i * 0.36, zf + 0.22), 3 + (i + j) % 4, 0.0)
	lampe(Vector3(3.2, 2.8, zc - 0.2), Color(1.0, 0.92, 0.80), 1.2, 4.0)
	for x in [[Vector3(g0 + 0.9, 1.0, 1.0), "Blouson en rayon", "blouson"], [Vector3(d0 - 0.9, 1.0, 1.0), "Baskets de collection", "baskets"], [Vector3(d0 - 0.9, 1.0, -1.9), "Sac de créateur", "sac_luxe"]]: _rayon(x[0], x[1], x[2])
	_personne("Female_Adult_15" if chic2 else "Male_Adult_04", Vector3(2.6, 0, zc - 0.75), 0.0, "", "caisse"); _personne(_client(), Vector3(g0 + 1.35, 0, 1.6), -PI / 2, "", ""); _personne(_client(), Vector3(d0 - 1.4, 0, -0.4), PI / 2 + 0.3, "", ""); 
	if graine % 3 == 0:
		ronde = [Vector3(1.6, 0, L / 2 - 1.9), Vector3(2.4, 0, 1.4), Vector3(2.0, 0, -2.6), Vector3(-2.2, 0, -2.6), Vector3(-2.4, 0, 2.4)]; var vi := _personne("Security_Male_01", ronde[2], 0.0, "", "vigile"); vi.i = 3
func _chaussures(p: Vector3, bois: Material, noir: Material) -> void:
	var K := du_rayon(["chaussures"]); b(p + Vector3(-0.03, 1.2, 0), Vector3(0.05, 2.2, 2.5), noir); mur(p + Vector3(-0.2, 1, 0), Vector3(0.4, 2, 2.5)); var i := 0
	for y in 5:
		b(p + Vector3(-0.20, 0.35 + y * 0.40, 0), Vector3(0.36, 0.03, 2.4), bois); b(p + Vector3(-0.05, 0.62 + y * 0.40, 0), Vector3(0.02, 0.015, 2.3), lum(Color(1.0, 0.93, 0.82), 2.5))
		for x in 5:
			var z: Array = K[i % K.size()]; i += 1; var fe := (x + y) % 2 == 1; if not Habits.va(2, z[1], fe): fe = not fe
			_piece(2, z[1], fe, Transform3D(Basis(Vector3.UP, -PI / 2), p + Vector3(-0.16, 0.368 + y * 0.40, -0.94 + x * 0.47)), 0, 0)
	texte(p + Vector3(-0.08, 2.44, 0), -PI / 2, "CHAUSSURES", 0.15, Color(0.95, 0.92, 0.85) if chic2 else Color(0.10, 0.10, 0.12)); for s in [-0.6, 0.6]: _coin(p + Vector3(-1.05, 0, s), "chaussures")
	b(p + Vector3(-1.55, 0.22, 0), Vector3(0.42, 0.44, 1.2), mat("cuir", Color(0.75, 0.55, 0.40), 1.0, 0.5), true)
func _chapeaux(p: Vector3, bois: Material, noir: Material) -> void:
	b(p + Vector3(-0.03, 1.2, 0), Vector3(0.05, 2.2, 2.5), noir); mur(p + Vector3(-0.2, 1, 0), Vector3(0.4, 2, 2.5)); var K := Habits.T.keys(); var E := Habits.L.keys()
	for y in 4:
		b(p + Vector3(-0.20, 0.55 + y * 0.45, 0), Vector3(0.36, 0.03, 2.4), bois)
		for x in 6: _coiffe(3, K[(x + y * 3) % K.size()], Transform3D(Basis(Vector3.UP, -PI / 2 + g.randf_range(-0.2, 0.2)), p + Vector3(-0.20, 0.515 + y * 0.45, -0.98 + x * 0.39)), (x * 5 + y * 3) % 16)
	b(p + Vector3(-0.24, 0.30, 0), Vector3(0.44, 0.30, 2.4), bois); for x in 8: _coiffe(4, E[x % 4], Transform3D(Basis(Vector3.UP, -PI / 2), p + Vector3(-0.34, 0.455, -1.0 + x * 0.285)), 0)
	texte(p + Vector3(-0.08, 2.52, 0), -PI / 2, "CASQUETTES ET LUNETTES", 0.13, Color(0.95, 0.92, 0.85) if chic2 else Color(0.10, 0.10, 0.12)); _coin(p + Vector3(-1.05, 0, -0.5), "chapeaux"); _coin(p + Vector3(-1.05, 0, 0.5), "lunettes")
