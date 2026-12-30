class_name Habits extends RefCounted
## Les vêtements pièce par pièce. Tous les hommes ont le même squelette, toutes les femmes aussi : on découpe le haut, le bas et les chaussures d'un modèle, et on les pose sur un autre.
## Une tenue s'écrit à la fin de l'allure (allure.gd) : « …~haut.couleur.motif~bas.couleur.motif~pieds.couleur~chapeau.couleur~lunettes.couleur ». Elle part telle quelle chez les amis.
const TETE := 0
const HAUT := 1
const BAS := 2
const PIEDS := 3
const MIXTE := 6               # un triangle à cheval : coupé au point près par l'image des zones
const POIL := 5                # les cheveux : coupés sous un chapeau
const COU := 4                 # la peau du cou : à la tête ou au haut, selon la hauteur
const SECT := 16
static var _d := {}            # modèle -> découpe
static var _m := {}            # pièce assemblée -> maillage
static var _z := {}
static var _sh: Shader
static var calcul := false       # outils/decoupes.gd : recalculer au lieu de lire data/decoupes.bin
const PRE := "res://data/decoupes.bin"
static var _pre := {}             # modèle -> [points, classe de chaque triangle, touche() de chaque point]
## pour chaque point : 1, il touche la tête (il garde sa place ; le reste du cou peut rentrer dans un col) ; 2, il n'est pas que de la peau du cou (gorge)
static func touche(D: Dictionary) -> PackedByteArray:
	if D.has("T"): return D.T
	var V: PackedVector3Array = D.A[Mesh.ARRAY_VERTEX]; var I: PackedInt32Array = D.A[Mesh.ARRAY_INDEX]; var menton := {}; var gorge := {}
	for t in D.C.size():
		if D.C[t] == TETE or D.C[t] == POIL: for j in 3: menton[V[I[t * 3 + j]]] = true
		if D.C[t] != COU: for j in 3: gorge[V[I[t * 3 + j]]] = true
	var T := PackedByteArray(); T.resize(V.size()); for i in V.size(): T[i] = int(menton.has(V[i])) | int(gorge.has(V[i])) << 1
	D.T = T; return T
## les points des triangles d'une classe, à la suite
static func _tri(D: Dictionary, c: int) -> PackedInt32Array:
	if not D.has("P"):
		var P := {}; for k in [TETE, HAUT, BAS, PIEDS, COU, POIL, MIXTE]: P[k] = PackedInt32Array()
		var I: PackedInt32Array = D.A[Mesh.ARRAY_INDEX]; var C: PackedByteArray = D.C; var t := 0; var n := C.size()
		while t < n:   # les triangles voisins sont presque toujours de la même classe : on copie par paquets
			var z := t; var k := C[t]; while z < n and C[z] == k: z += 1
			P[k].append_array(I.slice(t * 3, z * 3)); t = z
		D.P = P
	return D.P[c]
static var trous := false        # essai : l'envers du tissu en rose (outils/essayages.gd)
static func groupe(n: String) -> int:   # 0 tête, 1 cou, 2 buste, 3 bras, 4 jambes, 5 pieds
	if "Head" in n or "Eye" in n or "Jaw" in n or "Lip" in n or "Nose" in n or "Cheek" in n or "Tongue" in n or "Pony" in n: return 0
	if "Neck" in n: return 1
	if "Arm" in n or "arm" in n or "Hand" in n or "Finger" in n: return 3
	if "Thigh" in n or "Calf" in n: return 4
	if "Foot" in n or "Toe" in n: return 5
	return 2
static func _mixte(im: Image, u: Vector2, a: Vector2, b: Vector2, c: Vector2, w: int, h: int) -> bool:   # à cheval sur le haut et le bas
	var r := false; var v := false
	for q: Vector2 in [u, u.lerp(a, 0.85), u.lerp(b, 0.85), u.lerp(c, 0.85), u.lerp((a + b) / 2, 0.85), u.lerp((b + c) / 2, 0.85), u.lerp((a + c) / 2, 0.85)]:
		var z := im.get_pixel(clampi(int(fposmod(q.x, 1.0) * w), 0, w - 1), clampi(int(fposmod(q.y, 1.0) * h), 0, h - 1)); r = r or z.r > 0.5; v = v or z.g > 0.5
	return r and v
static func _racine(il: PackedInt32Array, i: int) -> int:
	while il[i] != i: i = il[i]
	return i
static func de(mod: String) -> Dictionary:   # la découpe d'un modèle, faite une fois
	if _d.has(mod): return _d[mod]
	if mod.begins_with("f:"): return _pour_elle(mod)
	var s: Node3D = Perso.scene(mod).instantiate(); var mi: MeshInstance3D = s.find_children("*", "MeshInstance3D", true, false)[0]; var A := mi.mesh.surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
	var ma := mi.get_active_material(0) as BaseMaterial3D
	if _pre.is_empty() and not calcul and FileAccess.file_exists(PRE): _pre = bytes_to_var(FileAccess.get_file_as_bytes(PRE).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP))
	if not calcul and _pre.has(mod) and _pre[mod][0] == V.size() and _pre[mod][1].size() == I.size() / 3:
		_d[mod] = {"A": A, "C": _pre[mod][1], "T": _pre[mod][2], "skin": mi.skin, "tex": ma.albedo_texture, "nor": ma.normal_texture, "coupe": 0.5 if ma.transparency else 0.0, "bord": {}}; s.free(); return _d[mod]
	var im: Image = (load("res://assets/persos/zones/%s.png" % mod) as Texture2D).get_image(); if im.is_compressed(): im.decompress()
	var w := im.get_width(); var h := im.get_height(); var G := PackedByteArray(); for i in mi.skin.get_bind_count(): G.append(groupe(mi.skin.get_bind_name(i)))
	var nw := W.size() / V.size(); var gv := PackedByteArray(); gv.resize(V.size())
	for i in V.size():
		var b := 0; var m := -1.0; for k in nw: if W[i * nw + k] > m: m = W[i * nw + k]; b = B[i * nw + k]
		gv[i] = G[b]
	# les morceaux de l'image : une chaussure est un morceau à part, un bas de pantalon non
	var il := PackedInt32Array(); il.resize(V.size()); for i in V.size(): il[i] = i
	for t in I.size() / 3:
		var ra := _racine(il, I[t * 3]); il[_racine(il, I[t * 3 + 1])] = ra; il[_racine(il, I[t * 3 + 2])] = ra
	var bas := {}; var haut := {}; for i in V.size(): var ra := _racine(il, i); bas[ra] = minf(bas.get(ra, 9.0), V[i].y); haut[ra] = maxf(haut.get(ra, 0.0), V[i].y)
	var maille := mod.begins_with("Meshy_"); var n := I.size() / 3; var C := PackedByteArray(); C.resize(n)
	for t in n:
		var a := I[t * 3]; var b := I[t * 3 + 1]; var c := I[t * 3 + 2]; var u := (U[a] + U[b] + U[c]) / 3.0; var p := (V[a] + V[b] + V[c]) / 3.0; var z := im.get_pixel(clampi(int(fposmod(u.x, 1.0) * w), 0, w - 1), clampi(int(fposmod(u.y, 1.0) * h), 0, h - 1))
		var g := gv[a] if gv[a] == gv[b] or gv[a] == gv[c] else gv[b]; var ha := z.r > 0.5; var ba := z.g > 0.5; var pe := z.b > 0.5
		if z.a < 0.5 and p.y > 1.2: C[t] = POIL
		elif g == 0: C[t] = TETE
		elif (g == 2 or g == 4) and p.y > 0.6 and p.y < 1.3 and _mixte(im, u, U[a], U[b], U[c], w, h): C[t] = MIXTE
		elif g == 1: C[t] = COU if pe else HAUT
		elif g == 3: C[t] = HAUT
		elif maille and g >= 4 and p.y < 0.6 and not ha: C[t] = BAS if ba or pe and p.y > 0.13 else PIEDS      # la carte des zones dit où est la chaussure
		elif g >= 4 and p.y < 0.6 and not ha: C[t] = PIEDS if bas[_racine(il, a)] < 0.05 and haut[_racine(il, a)] < 0.5 or bas[_racine(il, a)] < 0.13 and haut[_racine(il, a)] < 0.32 else BAS
		elif g == 5: C[t] = PIEDS
		elif ha: C[t] = HAUT
		elif ba: C[t] = BAS
		elif pe: C[t] = (COU if p.y > 1.45 else HAUT) if p.y > 1.0 else BAS
		elif p.y < 0.55: C[t] = PIEDS
		else: C[t] = BAS if p.y < 1.08 else HAUT
	_d[mod] = {"A": A, "C": C, "skin": mi.skin, "tex": ma.albedo_texture, "nor": ma.normal_texture, "coupe": 0.5 if ma.transparency else 0.0, "bord": {}}; s.free(); return _d[mod]
## une coupe d'homme mise à la taille d'une femme : chaque point suit ses os d'un squelette à l'autre
static func _pour_elle(cle: String) -> Dictionary:
	var D := de(cle.substr(2)); var F := de("Female_Adult_13"); var s0: Skin = D.skin; var s1: Skin = F.skin; var N := {}; for i in s1.get_bind_count(): N[s1.get_bind_name(i)] = i
	var T: Array = []; var K := PackedInt32Array(); for i in s0.get_bind_count(): var j: int = N.get(s0.get_bind_name(i), 0); K.append(j); T.append(s1.get_bind_pose(j).affine_inverse() * s0.get_bind_pose(i))
	var A: Array = D.A.duplicate(); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX].duplicate(); var B: PackedInt32Array = A[Mesh.ARRAY_BONES].duplicate(); var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var nw := W.size() / V.size()
	for i in V.size():
		var p := Vector3.ZERO; for k in nw: var w := W[i * nw + k]; if w > 0.0: p += (T[B[i * nw + k]] as Transform3D) * V[i] * w
		V[i] = p
	for i in B.size(): B[i] = K[B[i]]
	A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_BONES] = B; _d[cle] = {"A": A, "C": D.C, "T": touche(D), "tex": D.tex, "nor": D.nor, "coupe": D.coupe, "skin": s1, "bord": {}}; return _d[cle]
static func _sec(p: Vector3, jambe: bool) -> int:
	var x := p.x - (signf(p.x) * 0.10 if jambe else 0.0); var i := int(floorf((atan2(x, p.z) / TAU + 0.5) * SECT)) % SECT; return i + (SECT if jambe and p.x > 0 else 0)
## jusqu'où va une pièce, par secteur autour du corps : le plus bas (sens -1) ou le plus haut (sens 1) ; bornes : la bande où l'on regarde
static func bord(mod: String, cl: Array, sens: int, y0: float, y1: float, jambe := false) -> PackedFloat32Array:
	var k := str([cl, sens, y0, jambe]); var D := de(mod); if D.bord.has(k): return D.bord[k]
	var r := PackedFloat32Array(); r.resize(SECT * 2 if jambe else SECT); r.fill(NAN); var V: PackedVector3Array = D.A[Mesh.ARRAY_VERTEX]
	for c in cl:
		for i in _tri(D, c):
			var p := V[i]; if p.y < y0 or p.y > y1 or absf(p.x) > 0.27: continue
			var s := _sec(p, jambe); if is_nan(r[s]) or (p.y < r[s] if sens < 0 else p.y > r[s]): r[s] = p.y
	for q in 4: for i in r.size(): if is_nan(r[i]): var o := i / SECT * SECT; var a := r[o + (i + 1) % SECT]; r[i] = a if not is_nan(a) else r[o + (i + SECT - 1) % SECT]
	D.bord[k] = r; return r
## entiers : {classe: raccord}, pris d'un bloc ; tries : les classes où garder(classe, milieu) choisit (-1 : non ; sinon la sorte de raccord)
static func _assembler(mod: String, entiers: Dictionary, tries: Array, garder: Callable, tete_ := false) -> ArrayMesh:
	var D := de(mod); var A: Array = D.A; var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var J := [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	for c in entiers: J[entiers[c]].append_array(_tri(D, c))
	for cl in tries:
		var L := _tri(D, cl); for t in L.size() / 3:
			var a := L[t * 3]; var b := L[t * 3 + 1]; var c := L[t * 3 + 2]; var q: int = garder.call(cl, (V[a] + V[b] + V[c]) / 3.0)
			if q >= 0: J[q].append(a); J[q].append(b); J[q].append(c)
	var ck := "K1" if tete_ else "K0"
	if not D.has("U"): var uv2 := PackedVector2Array(); uv2.resize(V.size()); for i in V.size(): uv2[i] = Vector2(V[i].x, V[i].y); D.U = uv2
	if not D.has(ck):
		var T := touche(D); var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var K := PackedColorArray(); K.resize(V.size())
		for i in V.size(): K[i] = Color(0.0, N[i].z * 0.5 + 0.5 if not tete_ else clampf(0.5 + V[i].z * 4.0, 0.0, 1.0), 0.0 if T[i] & 1 else 1.0, 0.0 if T[i] & 2 else 1.0)
		D[ck] = K
	var m := ArrayMesh.new()
	for q in 4:
		if J[q].is_empty(): continue
		var K: PackedColorArray = D[ck]
		if q: K = K.duplicate(); for i in J[q]: K[i].r = q * 0.25
		var B := []; B.resize(Mesh.ARRAY_MAX); for x in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]: B[x] = A[x]
		B[Mesh.ARRAY_TEX_UV2] = D.U; B[Mesh.ARRAY_COLOR] = K; B[Mesh.ARRAY_INDEX] = J[q]; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, B)
	return m
## un manchon à la forme du corps, entre deux hauteurs : la doublure d'un pantalon sous un haut, la gorge sous un col. Il suit les mêmes os que les points voisins
static func _boyau(m: ArrayMesh, mod: String, cl: Array, r0: float, r1: float, y0: float, y1: float, marge: float) -> void:
	const N := 24; const K := 7
	var D := de(mod); var cle := "b%s%.2f%.2f%.3f" % [cl, y0, y1, marge]
	if not D.bord.has(cle):
		var A: Array = D.A; var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var nw := W.size() / V.size(); var P := {}
		for z in cl: for i in _tri(D, z): if V[i].y > r0 and V[i].y < r1 and absf(V[i].x) < 0.27: P[i] = true
		if P.size() < 8: D.bord[cle] = []
		else:
			var a := Vector3(9, 9, 9); var b := -a; for i in P: a = a.min(V[i]); b = b.max(V[i])
			var c := (a + b) / 2.0; var S := []; S.resize(N); for i in N: S[i] = []
			for i in P: var d := V[i] - c; S[int(floorf((atan2(d.x, d.z) / TAU + 0.5) * N)) % N].append(Vector2(d.x, d.z).length())
			var Q := PackedFloat32Array(); for q in S: q.sort(); Q.append(q[q.size() / 2] if q else NAN)
			for k in N: for i in N: if is_nan(Q[i]): var u := Q[(i + 1) % N]; var v := Q[(i + N - 1) % N]; Q[i] = v if is_nan(u) else (u if is_nan(v) else (u + v) / 2.0)
			var pres := PackedInt32Array(); for i in V.size(): if V[i].y > y0 - 0.05 and V[i].y < y1 + 0.05 and absf(V[i].x) < 0.27: pres.append(i)
			var parts := []; for i in N: parts.append(PackedInt32Array())   # rangés par direction : on ne cherche le point le plus proche que de ce côté-là
			for i in pres: var d := V[i] - c; var o := int(floorf((atan2(d.x, d.z) / TAU + 0.5) * N)); for e in [-2, -1, 0, 1, 2]: parts[posmod(o + e, N)].append(i)
			var X := [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array(), PackedFloat32Array(), PackedInt32Array(), PackedFloat32Array(), PackedVector2Array()]
			for k in K: for i in N + 1:
				var an := ((i % N + 0.5) / N - 0.5) * TAU; var n := Vector3(sin(an), 0, cos(an)); var r := (Q[(i + N - 1) % N] + Q[i % N] * 2.0 + Q[(i + 1) % N]) / 4.0 - marge; var p := Vector3(c.x, lerpf(y0, y1, k / (K - 1.0)), c.z) + n * r; var cote: PackedInt32Array = parts[i % N] if parts[i % N].size() > 7 else pres; var best := cote[0]; var bd := 9.0
				for j in cote: var e := V[j].distance_squared_to(p); if e < bd: bd = e; best = j
				X[0].append(p); X[1].append((n * 1.001).slerp(D.A[Mesh.ARRAY_NORMAL][best].normalized(), 0.0 if D.A[Mesh.ARRAY_NORMAL][best].dot(n) < 0.3 else k / (K - 1.0)).normalized()); X[2].append(Vector2(p.x, p.y)); X[3].append(Color(0.25, n.z * 0.5 + 0.5, 1.0, 1.0)); X[7].append_array([n.z, 0.0, -n.x, 1.0]); X[8].append(Vector2.ZERO); for w in nw: X[4].append(B[best * nw + w]); X[5].append(W[best * nw + w])
			for k in K - 1: for i in N: var o := k * (N + 1) + i; X[6].append_array([o, o + N + 1, o + 1, o + 1, o + N + 1, o + N + 2])
			D.bord[cle] = X
	var X: Array = D.bord[cle]; if X.is_empty(): return
	var R := []; R.resize(Mesh.ARRAY_MAX); R[Mesh.ARRAY_VERTEX] = X[0]; R[Mesh.ARRAY_NORMAL] = X[1]; R[Mesh.ARRAY_TANGENT] = X[7]; R[Mesh.ARRAY_TEX_UV] = X[8]; R[Mesh.ARRAY_TEX_UV2] = X[2]; R[Mesh.ARRAY_COLOR] = X[3]; R[Mesh.ARRAY_BONES] = X[4]; R[Mesh.ARRAY_WEIGHTS] = X[5]; R[Mesh.ARRAY_INDEX] = X[6]; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, R, [], {}, 0 if X[5].size() / X[0].size() == 4 else Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
const NUQUE := 1.475
const OUVERTS := ["Meshy_Male_Camel"]   # manteau long, ouvert : le pantalon se voit devant
static func mailles(tete: String, haut: String, bas: String, pieds: String, coiffe := false, rentre := false) -> Array:   # les quatre maillages qui vont ensemble
	var cle := "|".join([tete, haut, bas, pieds, str(coiffe), str(rentre)]); if _m.has(cle): return _m[cle]
	if _m.size() > 340: for k in _m.keys().slice(160, 220): _m.erase(k)   # jamais tout d'un coup : les passants (préparés au chargement, en tête) seraient à recoudre un par un, avec un à-coup à chaque fois
	var ourlet := bord(haut, [HAUT], -1, 0.45, 1.3); var taille := bord(bas, [BAS], 1, 0.7, 1.25); var cou := bord(tete, [COU, TETE], -1, 1.36, 1.62); var bout := bord(bas, [BAS], -1, 0.0, 0.7, true); var tige := bord(pieds, [PIEDS], 1, 0.0, 0.6, true)
	var neuf := "Meshy_" in haut and haut != bas; var ouvert: bool = haut.trim_prefix("f:") in OUVERTS and haut != bas
	var R := []
	var bc := 0.06 if "Female" in tete else 0.0; var front := 1.735 if not "Female" in tete else 1.665
	R.append(_assembler(tete, {TETE: 0} if coiffe else {TETE: 0, POIL: 0}, [POIL, COU] if coiffe else [COU], func(c, p): return 0 if c == TETE or c == POIL and not (coiffe and p.y > front) or c == COU and p.y > (1.38 if haut == tete else 1.485 - bc) else -1, true))
	if haut != tete: _boyau(R[0], tete, [COU], 1.47 - bc, 1.54 - bc, 1.35 - bc, 1.615 - bc, 0.004)      # la gorge continue sous le col
	R.append(_assembler(haut, {HAUT: 0, MIXTE: 2}, [BAS, COU] + ([TETE, POIL] if "Meshy_" in haut and haut != tete else []), func(c, p):
		var s := _sec(p, false)
		if "Meshy_" in haut and haut != tete and c in [COU, TETE, POIL]: return 0 if p.y < 1.72 else -1      # le shader garde le tissu (capuche, col, casque) et jette le reste, au point près
		if c == COU: return 0 if p.y < maxf(NUQUE, cou[s]) + 0.012 else -1
		if ouvert and c == BAS: return 1 if p.y > taille[s] - 0.06 else -1
		if c == BAS and (rentre or ourlet[s] > taille[s] - 0.015) and p.y > taille[s] - 0.06 and p.y < 1.25 and absf(p.x) < 0.27: return 1
		return -1))
	R.append(_assembler(bas, {BAS: 0, MIXTE: 2} if ouvert else {}, [PIEDS] if ouvert else [BAS, MIXTE, PIEDS], func(c, p):
		var s := _sec(p, false)
		if c == BAS: return 0 if p.y < 0.7 or p.y < ourlet[s] + 0.05 else -1
		if c == MIXTE: return 2 if not neuf or p.y < ourlet[s] + 0.03 else -1
		if c == PIEDS and p.y > tige[_sec(p, true)] - 0.012: return 3
		return -1))
	if haut != bas and (not rentre or "Meshy_" in bas): var tl := Array(taille); tl.sort(); var ol := Array(ourlet); ol.sort(); _boyau(R[2], bas, [BAS], tl[3] - 0.09, tl[12] + 0.01, tl[0] - 0.05, maxf(ol[-2], tl[-1]) + (0.10 if not rentre else 0.0), 0.004)      # la doublure : le pantalon monte sous le haut, jamais de jour à la taille
	R.append(_assembler(pieds, {}, [PIEDS], func(c, p): return 0 if c == PIEDS and p.y < maxf(bout[_sec(p, true)], 0.05) + 0.035 else -1))
	_m[cle] = R; return R

# ───── le catalogue. Clé : [nom, prix, modèle homme, modèle femme (« f: » : coupe homme ajustée ; vide : pas pour elle ou lui), rayon, réglages]
## réglages : r (rentré dans le pantalon, coupé droit : 1 lui, 2 elle, 3 les deux), e (épaule nue à partir de cette largeur), m (motifs et imprimés possibles), t (se teint), c (cravate à reteindre)
const RAYONS := {"tshirts": "T-shirts et débardeurs", "chemises": "Chemises", "pulls": "Pulls et sweats", "vestes": "Vestes et blousons", "costumes": "Costumes et tailleurs", "jeans": "Jeans", "pantalons": "Pantalons", "joggings": "Joggings et shorts", "jupes": "Jupes", "chaussures": "Chaussures", "chapeaux": "Casquettes et chapeaux", "lunettes": "Lunettes"}
const H := {
	"zippe": ["Sweat zippé gris", 75, "Meshy_Male_Hugo", "f:Meshy_Male_Hugo", "pulls", {}], "jeanv": ["Veste en jean", 160, "Meshy_Male_Malik", "f:Meshy_Male_Malik", "vestes", {}], "surch": ["Surchemise à carreaux", 90, "Meshy_Male_Leo", "f:Meshy_Male_Leo", "chemises", {}], "bombc": ["Bombers camel", 190, "Meshy_Male_Fennec", "f:Meshy_Male_Fennec", "vestes", {}], "fourr": ["Blouson à col fourré", 480, "Meshy_Male_Sacha", "f:Meshy_Male_Sacha", "vestes", {}], "manteau": ["Manteau en laine camel", 890, "Meshy_Male_Camel", "f:Meshy_Male_Camel", "vestes", {}], "doudoune": ["Doudoune bleue", 240, "Meshy_Male_Puffer", "f:Meshy_Male_Puffer", "vestes", {}], "smok": ["Veste de smoking ivoire", 1200, "Meshy_Male_Smoking", "f:Meshy_Male_Smoking", "costumes", {}], "pail": ["Chemise à paillettes", 260, "Meshy_Male_Danseur", "f:Meshy_Male_Danseur", "chemises", {}], "hawai": ["Chemise imprimée ouverte", 95, "Meshy_Male_Raveur", "f:Meshy_Male_Raveur", "chemises", {}], "techno": ["T-shirt large imprimé", 55, "Meshy_Male_Dj", "f:Meshy_Male_Dj", "tshirts", {}], "capb": ["Sweat à capuche bordeaux", 70, "", "Meshy_Female_Jade", "pulls", {}], "bombk": ["Bombers kaki", 185, "", "Meshy_Female_Awa", "vestes", {}], "perf": ["Perfecto en cuir", 420, "", "Meshy_Female_Chloe", "vestes", {}], "tailb": ["Veste de tailleur bleu ciel", 760, "", "Meshy_Female_Tailleur", "costumes", {}], "teddy": ["Blouson teddy", 210, "", "Meshy_Female_Teddy", "vestes", {}], "frange": ["Veste à franges argentées", 650, "", "Meshy_Female_Etoile", "costumes", {}], "fluo": ["Coupe-vent fluo", 120, "", "Meshy_Female_Raveuse", "vestes", {}], "tailr": ["Veste de tailleur bordeaux", 540, "", "Meshy_Female_Irene", "costumes", {}],      # Meshy
	"tee": ["T-shirt", 25, "Medical_Male_04", "f:Medical_Male_04", "tshirts", {"m": 1}], "teef": ["T-shirt ajusté", 29, "", "Medical_Female_01", "tshirts", {"m": 1}], "teep": ["T-shirt imprimé usé", 35, "", "Female_Adult_08", "tshirts", {}],
	"deb": ["Débardeur", 19, "Medical_Male_04", "Sports_Female_02", "tshirts", {"m": 1, "e": 0.152, "r": 2}], "debl": ["Débardeur large", 22, "Sports_Male_02", "f:Medical_Male_04", "tshirts", {"m": 1, "e": 0.165, "u": 1, "r": 3}], "polo": ["Polo rayé", 45, "Male_Adult_01", "f:Male_Adult_01", "tshirts", {}], "foot": ["Maillot de foot", 75, "Sports_Male_02", "f:Sports_Male_02", "tshirts", {"r": 3}],
	"blanche": ["Chemise de ville", 60, "Business_Male_06", "Pilot_Female_01", "chemises", {"m": 1, "r": 3}], "lin": ["Chemise en lin", 70, "Male_Adult_14", "f:Male_Adult_14", "chemises", {"m": 1, "r": 3}], "ciel": ["Chemise manches retroussées", 65, "Male_Adult_08", "Female_Adult_01", "chemises", {"m": 1}], "courte": ["Chemisette", 40, "Male_Adult_11", "f:Male_Adult_11", "chemises", {"m": 1}], "bucheron": ["Chemise de bûcheron", 55, "Delivery_Male_01", "f:Delivery_Male_01", "chemises", {"r": 3}], "cravate": ["Chemise et cravate", 95, "Business_Male_07", "f:Business_Male_07", "chemises", {"c": 1}],
	"laine": ["Pull en laine", 80, "Male_Adult_02", "Female_Adult_02", "pulls", {"m": 1}], "losange": ["Gilet à losanges", 85, "Male_Adult_13", "Female_Adult_09", "pulls", {}], "capuche": ["Sweat à capuche", 60, "Male_Adult_20", "f:Male_Adult_20", "pulls", {"m": 1}], "ceinture": ["Robe en maille ceinturée", 120, "", "Female_Adult_11", "pulls", {"robe": 1}],
	"survet": ["Veste de survêtement", 70, "Male_Adult_10", "f:Male_Adult_10", "vestes", {}], "coupevent": ["Coupe-vent à capuche", 95, "Male_Adult_17", "f:Male_Adult_17", "vestes", {}], "bomber": ["Blouson", 140, "Male_Adult_04", "f:Male_Adult_04", "vestes", {}], "cuir": ["Blouson de cuir", 320, "", "Female_Adult_04", "vestes", {}], "chasse": ["Veste sans manches", 110, "Male_Adult_05", "f:Male_Adult_05", "vestes", {}], "gilet": ["Petit gilet", 75, "", "Female_Adult_13", "vestes", {}],
	"zip": ["Blouson noir zippé", 130, "", "Security_Female_01", "vestes", {}], "officier": ["Veste d’officier", 340, "Pilot_Male_01", "f:Pilot_Male_01", "costumes", {"c": 1}],
	"noir": ["Veste de costume noire", 390, "Business_Male_01", "Business_Female_01", "costumes", {"c": 1}], "marine": ["Veste de costume marine", 420, "Business_Male_02", "f:Business_Male_02", "costumes", {"c": 1}], "anthracite": ["Veste de costume anthracite", 460, "Business_Male_03", "f:Business_Male_03", "costumes", {"c": 1}], "prune": ["Veste à carreaux, chemise prune", 520, "Business_Male_05", "Business_Female_04", "costumes", {"c": 1}], "tweed": ["Veste en tweed", 480, "", "Business_Female_02", "costumes", {}], "beige": ["Veste de tailleur beige", 440, "", "Business_Female_03", "costumes", {}], "pastel": ["Blazer pastel", 260, "", "Female_Adult_05", "costumes", {}],
	"police": ["Gilet de police", 0, "Police_Male_07", "f:Police_Male_07", "service", {"c": 1, "r": 3}]}   # « service » : jamais en magasin
const B := {
	"cargob": ["Cargo beige", 95, "Meshy_Male_Malik", "f:Meshy_Male_Malik", "pantalons", {}], "jeanb": ["Jean bleu foncé", 85, "Meshy_Male_Leo", "f:Meshy_Male_Leo", "jeans", {}], "jogn": ["Jogging noir ajusté", 60, "Meshy_Male_Hugo", "f:Meshy_Male_Hugo", "joggings", {}], "jogg": ["Jogging gris clair", 60, "Meshy_Male_Puffer", "f:Meshy_Male_Puffer", "joggings", {}], "smokp": ["Pantalon de smoking", 320, "Meshy_Male_Smoking", "f:Meshy_Male_Smoking", "pantalons", {}], "large": ["Jean large clair", 90, "Meshy_Male_Raveur", "f:Meshy_Male_Raveur", "jeans", {}], "jeanj": ["Jean droit bleu", 80, "", "Meshy_Female_Jade", "jeans", {}], "cargon": ["Cargo noir", 95, "", "Meshy_Female_Awa", "pantalons", {}], "jeang": ["Jean gris ajusté", 85, "", "Meshy_Female_Chloe", "jeans", {}], "tailp": ["Pantalon de tailleur bleu ciel", 380, "", "Meshy_Female_Tailleur", "pantalons", {}], "para": ["Pantalon parachute", 110, "", "Meshy_Female_Raveuse", "pantalons", {}], "jupet": ["Jupe de tailleur bordeaux", 260, "", "Meshy_Female_Irene", "jupes", {}],      # Meshy
	"clair": ["Jean délavé", 60, "Male_Adult_11", "Female_Adult_01", "jeans", {}], "brut": ["Jean brut", 70, "Male_Adult_17", "Female_Adult_13", "jeans", {}], "gris": ["Jean droit", 65, "Male_Adult_20", "f:Male_Adult_20", "jeans", {}], "troue": ["Jean troué", 85, "Delivery_Male_01", "Female_Adult_08", "jeans", {}], "evase": ["Jean évasé", 75, "Male_Adult_13", "Female_Adult_05", "jeans", {}],
	"chino": ["Chino", 70, "Male_Adult_14", "f:Male_Adult_14", "pantalons", {}], "ville": ["Pantalon noir", 90, "Business_Male_06", "Pilot_Female_01", "pantalons", {}], "cargo": ["Pantalon cargo", 80, "Male_Adult_04", "Female_Adult_04", "pantalons", {}], "costume": ["Pantalon de costume", 180, "Business_Male_01", "Business_Female_01", "pantalons", {}], "costumem": ["Pantalon de costume marine", 190, "Business_Male_02", "f:Business_Male_02", "pantalons", {}], "costumec": ["Pantalon à fines rayures", 220, "Business_Male_05", "Business_Female_04", "pantalons", {}], "treillis": ["Treillis", 110, "Military_Male_01", "Military_Female_01", "pantalons", {}],
	"jog": ["Jogging à bandes", 45, "Male_Adult_10", "f:Male_Adult_10", "joggings", {}], "jogl": ["Jogging large", 50, "Medical_Male_04", "Sports_Female_02", "joggings", {"m": 1}],
	"bermuda": ["Bermuda", 40, "Male_Adult_01", "f:Male_Adult_01", "joggings", {"m": 1}], "sport": ["Short de sport", 30, "Sports_Male_02", "f:Sports_Male_02", "joggings", {}], "jupej": ["Jupe en jean", 50, "", "Female_Adult_02", "jupes", {}], "crayon": ["Jupe crayon", 75, "", "Female_Adult_15", "jupes", {}], "tailleur": ["Jupe de tailleur", 120, "", "Business_Female_03", "jupes", {}], "police": ["Pantalon de police", 0, "Police_Male_07", "f:Police_Male_07", "service", {}]}
const C := {
	"lacets": ["Bottines à lacets", 170, "Meshy_Male_Malik", "f:Meshy_Male_Malik", "chaussures", {}], "chelsea": ["Chelsea en cuir", 280, "Meshy_Male_Camel", "f:Meshy_Male_Camel", "chaussures", {}], "hautes": ["Baskets hautes rouge et noir", 190, "Meshy_Male_Puffer", "f:Meshy_Male_Puffer", "chaussures", {}], "vernies": ["Souliers vernis", 340, "Meshy_Male_Smoking", "f:Meshy_Male_Smoking", "chaussures", {}], "basj": ["Baskets blanches fines", 95, "", "Meshy_Female_Jade", "chaussures", {}], "ranger": ["Rangers noires", 160, "", "Meshy_Female_Awa", "chaussures", {}], "bottine": ["Bottines à talon", 230, "", "Meshy_Female_Chloe", "chaussures", {}], "escb": ["Escarpins blancs", 290, "", "Meshy_Female_Tailleur", "chaussures", {}],      # Meshy
	"blanches": ["Baskets blanches", 90, "Male_Adult_17", "f:Male_Adult_17", "chaussures", {}], "colorees": ["Baskets montantes", 130, "Male_Adult_04", "f:Male_Adult_04", "chaussures", {}], "course": ["Chaussures de course", 110, "Male_Adult_10", "Sports_Female_02", "chaussures", {}], "toile": ["Chaussures en toile", 55, "Male_Adult_18", "Female_Adult_13", "chaussures", {}], "derby": ["Chaussures de ville noires", 160, "Business_Male_01", "Business_Female_01", "chaussures", {}], "cuir": ["Chaussures en cuir", 150, "Male_Adult_14", "Female_Adult_08", "chaussures", {}], "daim": ["Chaussures en daim", 120, "Male_Adult_05", "f:Male_Adult_05", "chaussures", {}], "chantier": ["Bottines de chantier", 140, "Construction_Male_08", "f:Construction_Male_08", "chaussures", {}], "rangers": ["Rangers", 170, "Delivery_Male_01", "Female_Adult_04", "chaussures", {}], "sable": ["Bottes militaires", 180, "Military_Male_01", "Military_Female_01", "chaussures", {}], "bottes": ["Bottes en cuir", 240, "", "Female_Adult_11", "chaussures", {}], "escarpins": ["Escarpins", 190, "", "Business_Female_03", "chaussures", {}], "police": ["Chaussures de police", 0, "Police_Male_07", "f:Police_Male_07", "service", {}]}
const T := {"casquette": ["Casquette", 25, "chapeaux"], "envers": ["Casquette à l’envers", 25, "chapeaux"], "bonnet": ["Bonnet", 20, "chapeaux"], "bob": ["Bob", 22, "chapeaux"], "bandana": ["Bandana", 15, "chapeaux"], "beret": ["Béret", 35, "chapeaux"], "feutre": ["Chapeau de feutre", 120, "chapeaux"]}
const L := {"soleil": ["Lunettes de soleil", 60, "lunettes"], "aviateur": ["Lunettes d’aviateur", 180, "lunettes"], "rondes": ["Lunettes rondes dorées", 90, "lunettes"], "vue": ["Lunettes de vue", 70, "lunettes"]}
const TABLES := [H, B, C, T, L]
const SORTES := ["haut", "bas", "pieds", "tete", "yeux"]
const MOTIFS := [[0, "Uni"], [1, "Marinière"], [2, "Fines rayures"], [3, "Carreaux"], [4, "Camouflage"], [5, "Bande"], [6, "Pois"], [10, "Breakout"], [11, "Crâne"], [12, "Couronne"], [13, "Étoile"], [14, "Flamme"], [15, "Éclair"], [16, "Dague"], [17, "Pique"]]
const DESSINS := ["", "crane", "couronne", "etoile", "flamme", "eclair", "dague", "pique"]
const VIDE := [["", 0, 0], ["", 0, 0], ["", 0, 0], ["", 0, 0], ["", 0, 0], 0]
## « ~haut.couleur.motif~bas.… » -> [[clé, couleur, motif] × 5, couleur de la cravate] ; tout ce qui n'est pas au catalogue est ignoré
static func lire(code: String) -> Array:
	var r := VIDE.duplicate(true); if not "~" in code: return r
	var P := code.split("~"); for i in mini(5, P.size() - 1): var q := P[i + 1].split("."); if TABLES[i].has(q[0]): r[i] = [str(q[0]), clampi(int(q[1]) if q.size() > 1 else 0, 0, Allure.TISSUS.size() - 1), clampi(int(q[2]) if q.size() > 2 else 0, 0, 20)]
	if P.size() > 6: r[5] = clampi(int(P[6]), 0, Allure.TISSUS.size() - 1)
	return r
static func ecrire(q: Array) -> String:
	if range(5).all(func(i): return q[i][0] == ""): return ""
	var s := ""; for i in 5: s += "~" + (("%s.%d.%d" % q[i]) if q[i][0] else "-")
	return s + "~%d" % q[5]
static func modele(i: int, k: String, femme: bool) -> String: return TABLES[i][k][3 if femme else 2] if i < 3 else k
static func va(i: int, k: String, femme: bool) -> bool: return modele(i, k, femme) != ""
static func prix(i: int, k: String) -> float: return float(TABLES[i][k][1])
static func opt(i: int, k: String, o: String, d = 0): return TABLES[i][k][5].get(o, d) if i < 3 else d
static func rayon(i: int, k: String) -> String: return TABLES[i][k][4 if i < 3 else 2]

# ───── porter
static func _lin(c: String) -> Vector4: var x := Color(c).srgb_to_linear(); return Vector4(x.r, x.g, x.b, 1.0)
static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
static func _zone(mod: String, n: String) -> Vector3:
	if _z.is_empty(): _z = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones.json"))
	return _v3(_z[mod.trim_prefix("f:")][n])
static var _cm := {}
static func _gorge(mod: String) -> Vector3:   # la vraie couleur du cou de cette tête (outils/cous.gd)
	if _cm.is_empty(): _cm = JSON.parse_string(FileAccess.get_file_as_string("res://data/cous.json"))
	return _v3(_cm[mod]) if _cm.has(mod) else _zone(mod, "peau")
static var _pm := {}
static func _main(mod: String, i := 3) -> Vector3:   # la peau des mains de ce modèle (tools/art/zones_fines.py)
	if _pm.is_empty(): _pm = JSON.parse_string(FileAccess.get_file_as_string("res://data/peaux.json"))
	var k := mod.trim_prefix("f:"); return _v3(_pm[k].slice(i)) if _pm.has(k) else _zone(mod, "peau")
static func _moy(L: PackedFloat32Array) -> float:
	var s := 0.0; for x in L: s += x
	return s / L.size()
static func matiere(piece: int, mod: String, peau: Vector4, t: int, motif: int, chez := true) -> ShaderMaterial:
	if _sh == null: _sh = load("res://assets/habit.gdshader")
	var D := de(mod); var nu := mod.trim_prefix("f:"); var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("tex", D.tex); m.set_shader_parameter("nor", D.nor); m.set_shader_parameter("zones", load("res://assets/persos/zones/%s.png" % nu)); m.set_shader_parameter("piece", piece); if trous: m.set_shader_parameter("essai", true)
	m.set_shader_parameter("coupe", D.coupe); m.set_shader_parameter("peau", peau); m.set_shader_parameter("m_peau", _zone(mod, "peau") if chez else _main(mod)); m.set_shader_parameter("moyenne", _zone(mod, "bas" if piece == BAS else "haut") if piece != PIEDS else Vector3(0.09, 0.09, 0.09))
	m.set_shader_parameter("suite", piece == HAUT and mod.trim_prefix("f:") == H.bucheron[2].trim_prefix("f:"))
	if t: m.set_shader_parameter("teinte", _lin(Allure.TISSUS[t][1]))
	if motif:
		m.set_shader_parameter("motif", motif); var c := Color(Allure.TISSUS[t][1]) if t else Color(0.5, 0.5, 0.5); m.set_shader_parameter("c2", Vector3(0.80, 0.80, 0.78) if c.get_luminance() < 0.55 else Vector3(0.015, 0.018, 0.03)) if motif != 4 else Vector3(0.30, 0.26, 0.16); if motif >= 10: m.set_shader_parameter("dessin", load("res://assets/ui/logo.webp") if motif == 10 else HudVille.icone(DESSINS[clampi(motif - 10, 1, DESSINS.size() - 1)]))
	return m
## jusqu'où descendent les cheveux de cette tête (cheveux longs : sous 1,48 m)
static func _poil_bas(mod: String) -> float:
	var D := de(mod); if D.has("poil"): return D.poil
	var V: PackedVector3Array = D.A[Mesh.ARRAY_VERTEX]; var Q := _tri(D, POIL); var L := []; for t in Q.size() / 3: L.append((V[Q[t * 3]].y + V[Q[t * 3 + 1]].y + V[Q[t * 3 + 2]].y) / 3.0)
	L.sort(); D.poil = L[L.size() / 50] if L else 2.0; return D.poil
static func vetir(p: Node, mod: String, coul: String) -> void:
	var q := lire(coul); var a := Allure.lire(coul); var mi: MeshInstance3D; for x: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false): if x.skin != null: mi = x; break
	if mi == null: return
	var fe := "Female" in mod; var M := [mod, mod, mod, mod]; for i in 3: if q[i][0] and va(i, q[i][0], fe): M[i + 1] = modele(i, q[i][0], fe)
	if q[0][0] and opt(0, q[0][0], "robe"): M[2] = M[1]   # une robe : les jambes viennent avec
	var ren: bool = q[0][0] != "" and int(opt(0, q[0][0], "r")) & (2 if fe else 1) > 0
	var R := mailles(M[0], M[1], M[2], M[3], q[3][0] != "", ren); var sq := mi.get_parent(); var pe: Vector4 = _lin(Allure.PEAUX[a[2]][1]) if a[2] else Vector4.ZERO; var z := _zone(mod, "peau"); var mh := (_main(mod, 0) + z) / 2.0; var pa := Vector4(mh.x, mh.y, mh.z, 1.0) if not a[2] else Vector4(pe.x * mh.x / z.x, pe.y * mh.y / z.y, pe.z * mh.z / z.z, 1.0)
	for i in 4:
		var n: MeshInstance3D = mi if i == 0 else MeshInstance3D.new(); n.mesh = R[i]; n.skin = de(M[i]).skin
		if i: n.name = "piece%d" % i; n.layers = mi.layers; n.cast_shadow = mi.cast_shadow; sq.add_child(n); n.skeleton = NodePath("..")
		var de_moi: bool = M[i] == mod and (i == 0 or q[i - 1][0] == ""); var t: int = 0 if i == 0 else (q[i - 1][1] if not de_moi else (a[i - 1] if i < 3 else 0)); var m := matiere(i, M[i], pe if M[i] == mod else pa, t, 0 if i == 0 or de_moi or M[i] == M[1] and i == 2 else q[i - 1][2], M[i] == mod)
		if i == 0 and mod == "Male_Adult_18":   # sa capuche fait partie de la tête : elle prend la couleur du haut
			var h := _zone(M[1], "haut"); m.set_shader_parameter("cheveux", _lin(Allure.TISSUS[q[0][1]][1]) if q[0][1] and q[0][0] else Vector4(h.x, h.y, h.z, 1.0)); m.set_shader_parameter("m_cheveux", _zone(mod, "cheveux"))
		elif i == 0 and a[3]: m.set_shader_parameter("cheveux", _lin(Allure.CHEVEUX[a[3]][1])); m.set_shader_parameter("m_cheveux", _zone(mod, "cheveux"))
		var go := _gorge(mod); var gz := Vector4(go.x, go.y, go.z, 1.0) if not a[2] else Vector4(pe.x * go.x / z.x, pe.y * go.y / z.y, pe.z * go.z / z.z, 1.0); if i < 2: m.set_shader_parameter("gorge", gz if M[1] != mod else Vector4.ZERO)
		m.set_shader_parameter("bc", 0.06 if fe else 0.0); if i == 2 and M[1] != M[2] and not ren: m.set_shader_parameter("plein", true)
		if i == 1: m.set_shader_parameter("tuyau", M[1] != M[2] and (not ren or "Meshy_" in M[2]) and de(M[2]).bord.keys().any(func(k): return k is String and k.begins_with("b[%d]" % BAS) and not de(M[2]).bord[k].is_empty()))
		if i == 0 and q[3][0] != "": m.set_shader_parameter("chapeau", 1.735 if not fe else 1.665)
		if i == 0: m.set_shader_parameter("tete_neuve", "Meshy_" in mod and M[1] != mod)
		if i == 0: m.set_shader_parameter("nuque", (1.618 if not fe else 1.555) if _poil_bas(mod) > (1.48 if not fe else 1.545) else 0.0)
		if i == 1 and ren: var hem := Array(bord(M[1], [HAUT], -1, 0.45, 1.3)); hem.sort(); m.set_shader_parameter("droit", minf(hem[7], 1.12))
		if i == 1: m.set_shader_parameter("ceinture", _moy(bord(M[2], [BAS], 1, 0.7, 1.25)) - 0.02)
		if i == 0 and M[1] != mod and "Meshy_" in M[1]: m.set_shader_parameter("col", _moy(bord(M[1], [HAUT], 1, 1.36, 1.60)))      # le cou passe dans le col au lieu de le percer
		if i == 1 and not de_moi and "Meshy_" in M[1] and M[1] != M[2]:      # entre l’ourlet et la taille : le haut du pantalon qu’on porte, pas un bout de veste
			var hb := _zone(M[2], "bas"); m.set_shader_parameter("culotte", _lin(Allure.TISSUS[q[1][1]][1]) if q[1][1] and q[1][0] else Vector4(hb.x, hb.y, hb.z, 1.0)); m.set_shader_parameter("m_culotte", _zone(M[1], "bas"))
		if i == 1 and not de_moi and "Meshy_" in M[1]: m.set_shader_parameter("sans_cou", true); m.set_shader_parameter("natte_", M[1].ends_with("_Awa"))
		if i > 0 and "Meshy_" in M[i]: m.set_shader_parameter("net_bord", M[i] != M[2 if i != 2 else 1] or i == 2 and M[2] != M[3])
		if i == 2 and M[1].trim_prefix("f:") in OUVERTS and M[1] != M[2]: m.set_shader_parameter("cache", true)
		if i == 2 and M[2] != M[3] and "Meshy_" in M[2]: m.set_shader_parameter("fin", 0.030); if M[3].trim_prefix("f:") in ["Meshy_Female_Tailleur", "Business_Female_03"]: m.set_shader_parameter("bas_peau", pa); m.set_shader_parameter("fin", 0.045)
		if i == 1 and not de_moi:
			m.set_shader_parameter("net", H[q[0][0]][4] in ["tshirts", "chemises", "pulls"]); if q[0][0] == "foot": m.set_shader_parameter("sous", Vector4(0.62, 0.62, 0.62, 1))
			m.set_shader_parameter("epaule", opt(0, q[0][0], "e", 0.0)); if q[5] and int(opt(0, q[0][0], "c")): m.set_shader_parameter("cravate", _lin(Allure.TISSUS[q[5]][1]))
			if opt(0, q[0][0], "u") and t == 0: m.set_shader_parameter("teinte", Vector4(0.6, 0.6, 0.6, 1))
		if i == 2 and q[0][0]: m.set_shader_parameter("net", H[q[0][0]][4] in ["tshirts", "chemises", "pulls"])
		if i == 2: m.set_shader_parameter("ourlet", _moy(bord(M[1], [HAUT], -1, 0.45, 1.3)) if not ren else 9.0); m.set_shader_parameter("long", _moy(bord(M[2], [BAS], -1, 0.0, 0.7, true)) < 0.2 and not opt(1, q[1][0], "court", 0) if q[1][0] else false)
		for s in n.mesh.get_surface_count(): n.set_surface_override_material(s, m)
	if q[3][0] or q[4][0]: _coiffer(p, q, fe)
static var _tetes: PackedScene
static func _coiffer(p: Perso, q: Array, fe: bool) -> void:   # chapeau et lunettes, posés sur l'os de la tête comme les masques
	var b := BoneAttachment3D.new(); p.sq.add_child(b); b.bone_name = "Bip01 Head"; var o := Node3D.new(); b.add_child(o); var i := p.sq.find_bone("Bip01 Head"); var t := Transform3D.IDENTITY; var n: Node = p.sq
	while n != p.get_child(0): t = (n as Node3D).transform * t; n = n.get_parent()
	var g := t * p.sq.get_bone_global_rest(i); o.transform = g.affine_inverse() * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.955 if fe else 1.0)), g.origin + (Vector3(0, 0.078, 0.062) if fe else Vector3(0, 0.085, 0.062)))
	for z in [q[3], q[4]]: if z[0]: var x := objet(z[0], z[1]); x.layers = 2; o.add_child(x)
## un chapeau ou une paire de lunettes, l'origine au centre du visage
static func objet(k: String, coul: int) -> MeshInstance3D:
	if _tetes == null: _tetes = load("res://assets/habits/tete.glb")
	var s := _tetes.instantiate(); var x: MeshInstance3D = s.get_node("casquette" if k == "envers" else k); s.remove_child(x); x.owner = null; s.free(); if L.has(k): x.position.z = -0.014
	if k == "envers": x.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.044)) * x.transform
	for i in x.mesh.get_surface_count():
		var m: StandardMaterial3D = x.mesh.surface_get_material(i); if m.resource_name == "tissu": m = m.duplicate(); m.albedo_color = Color(Allure.TISSUS[coul][1]) if coul else Color("17181b")
		x.set_surface_override_material(i, m)
	return x

# ───── ce qu'on possède : par joueur, dans la partie
static func a_moi() -> Dictionary:
	var V: Dictionary = Empire.V(); if not V.get("habits") is Dictionary: V.habits = {}
	var n := Reglages.pseudo(); if not V.habits.get(n) is Dictionary: V.habits[n] = {}
	return V.habits[n]
## ce qu'on peut choisir en créant son personnage ; le reste s'achète en ville
const DEPART := [["zippe", "jeanv", "surch", "bombc", "doudoune", "hawai", "techno", "capb", "bombk", "teddy", "fluo", "tee", "teef", "deb", "capuche", "survet", "coupevent", "blanche", "laine"], ["cargob", "jeanb", "jogn", "jogg", "large", "jeanj", "cargon", "jeang", "para", "clair", "brut", "jog", "chino", "cargo"], ["lacets", "hautes", "basj", "ranger", "blanches", "colorees", "toile", "course"], ["casquette", "envers", "bonnet", "bob"], ["soleil", "vue"]]
static func possede(i: int, k: String) -> bool: var c := "%s_%s" % [SORTES[i], k]; return a_moi().has(c) or c in Reglages.v.get("depart", [])
static func acheter(i: int, k: String, remise := 1.0) -> bool:
	if possede(i, k): return true
	if not Empire.payer(roundf(prix(i, k) * remise), false): return false
	a_moi()["%s_%s" % [SORTES[i], k]] = 1; Empire.stat("habits", 1); return true
