class_name Aeroport extends Node3D
## L'aéroport du Pont Aérien (chapitre 2 de Zombieland, remis en service) : sur la mer, à l'est, au bout d'un pont.
## Le décor sort de tools/art/aeroport (morceaux dans assets/aeroport, sols et murs dans data/aeroport.bin) ; il se charge quand on approche.
## Plusieurs étages : « niv » est celui du joueur ; les autres (voitures, passants) sont toujours au niveau « ville ».
const C := Vector3(4100, 1.6, 600)        # le centre ; tout est tourné d'un demi-tour (l'entrée regarde la ville)
const LX := 1346.0
const LZ := 886.0
const K := 8.0
const M := 64.0
const PRES := ["petits_ville", "objets_ville", "details_ville", "textes", "gros_sous1", "gros_sous2", "details_sous1", "details_sous2", "objets_sous1", "objets_sous2", "petits_sous1", "petits_sous2", "gros_hotel", "gros_chambres", "gros_terrasse", "details_hotel", "details_chambres", "details_terrasse", "objets_hotel", "objets_chambres", "objets_terrasse", "petits_hotel", "petits_chambres", "details_vigie", "objets_vigie", "objets_passerelles", "details_cabineB2", "details_cabineD2", "details_cabineS04", "objets_cabineB2", "objets_cabineD2", "objets_cabineS04", "petits_cabineB2", "petits_cabineD2", "petits_cabineS04"]
const LOIN := ["sol", "gros_ville", "avions", "peintures"]
static var D := {}
static var niv := "ville"
static var _murs := {}                    # Vector3i(case x, case z, étage) -> murs
static var _lampes := {}                  # pareil -> lampes
static var _assis := {}                   # pareil -> bancs
static var NOMS := []
var jv: JeuVille
var morceaux := {}                        # nom -> décor en place
var _file: Array = []
var _lit := ""                            # le morceau en train d'être lu
var _tache := -1
var _neuf: Node3D
var _corps := {}
var _feux: Array = []
var _t := 0.0
var _tl := 0.0

static func dans(x: float, z: float) -> bool: return absf(x - C.x) < LX and absf(z - C.z) < LZ
static func loin(p: Vector3) -> float: return Vector2(maxf(0, absf(p.x - C.x) - LX), maxf(0, absf(p.z - C.z) - LZ)).length()
static func monde(x: float, y: float, z: float) -> Vector3: return Vector3(C.x - x, C.y + y, C.z - z)
static func local(p: Vector3) -> Vector3: return Vector3(C.x - p.x, p.y - C.y, C.z - p.z)
static func charger() -> void:
	if D: return
	var f := FileAccess.open_compressed("res://data/aeroport.bin", FileAccess.READ, FileAccess.COMPRESSION_ZSTD); D = f.get_var(); NOMS = D.niveaux.keys()
	for n in NOMS.size():
		for m in D.niveaux[NOMS[n]].murs: _range(_murs, (m[0] + m[2]) / 2, (m[1] + m[3]) / 2, n, m)
	for l in D.lampes: var z := zone_l(l.p.x, l.p.z, l.n); l.dehors = l.n in ["ville", "terrasse"] and (z.is_empty() or z[5] <= 0.0 or l.p.y > z[5] + 0.5); _range(_lampes, l.p.x, l.p.z, NOMS.find(l.n), l)
	for a in D.assises: if a[5] in NOMS: _range(_assis, a[1], a[2], NOMS.find(a[5]), a)
	_route()
static func _range(d: Dictionary, x: float, z: float, n: int, q: Variant) -> void:
	var k := Vector3i(floori(x / M), floori(z / M), n); if not d.has(k): d[k] = []
	d[k].append(q)
## la hauteur du sol d'un étage, en mètres du monde
static func hauteur(x: float, z: float, n := "ville") -> float: return C.y + _haut(C.x - x, C.z - z, n)
static func _haut(x: float, z: float, n: String) -> float:
	var v: Dictionary = D.niveaux[n]; var l = v.carres.get(Vector2i(floori(x / K), floori(z / K)))
	if l == null: return v.base
	if l is float: return l
	for i in range(l.size() - 1, -1, -1):
		var e: Array = l[i]
		if e[0] < 2:
			if x < e[1] or x >= e[3] or z < e[2] or z >= e[4]: continue
			return e[5] if e[0] == 0 else lerpf(e[5], e[6], (x - e[1]) / (e[3] - e[1]) if e[7] == 0 else (z - e[2]) / (e[4] - e[2]))
		if e[0] == 2:
			var d: float = (x - e[1]) ** 2 + (z - e[2]) ** 2
			if d >= e[3] and d < e[4]: return e[5]
			continue
		var p: Vector2 = Vector2(x, z) - e[1]; var u: float = p.dot(e[2])
		if u >= 0.0 and u <= e[3] and absf(p.cross(e[2])) <= e[4]: return lerpf(e[5], e[6], u / e[3])
	return v.base
static func zone_l(x: float, z: float, n: String) -> Array:
	var Z: Array = D.niveaux[n].zones
	for i in range(Z.size() - 1, -1, -1): if x >= Z[i][0] and x < Z[i][2] and z >= Z[i][1] and z < Z[i][3]: return Z[i]
	return []
const LIEUX := {"terminal1": "Terminal 1", "terminal2": "Terminal 2", "jetee": "Salles d’embarquement", "sous": "Arrivées et bagages", "gare": "Gare de l’aéroport", "parking": "Parking de l’aéroport", "satellite": "Le Satellite", "tour": "Tour de contrôle", "hangar": "Les hangars", "fret": "Le fret", "pompiers": "Pompiers de l’aéroport", "depot": "Dépôt des navettes", "hotel": "Hôtel Le Zénith", "chambres": "Hôtel Le Zénith", "vigie": "Tour de contrôle", "avion": "À bord"}
static func nom(p: Vector3) -> String:
	var q := local(p); var z := zone_l(q.x, q.z, niv); if z: for k in LIEUX: if (z[4] as String).begins_with(k): return LIEUX[k]
	return "Aéroport"

# ───── la route : elle quitte l'autoroute, passe la colline et prend le pont
const DEPART := 560.0
static var pont := []                     # les points au-dessus de l'eau
static func _route() -> void:
	var E: Array = Dehors.D.routes.ceinture_e.p; var a: Array = E[0]
	for q in E: if q[0] > 1300 and absf(q[2] - DEPART) < absf(a[2] - DEPART): a = q
	var X := [Vector2(a[0], a[2]), Vector2(1720, 566), Vector2(1960, 590), Vector2(2200, 600), Vector2(2480, 600), Vector2(C.x - LX + 6, 600)]; var P := []
	for i in X.size() - 1:
		var p0: Vector2 = X[maxi(0, i - 1)]; var p3: Vector2 = X[mini(X.size() - 1, i + 2)]; var n := maxi(1, int(X[i].distance_to(X[i + 1]) / 6.0))
		for k in n: var q := (X[i] as Vector2).cubic_interpolate(X[i + 1], p0, p3, float(k) / n); P.append([q.x, 0.0, q.y])
	P.append([X[-1].x, 0.0, X[-1].y]); var H := []
	for q in P: H.append(Dehors.terrain(q[0], q[2]) if q[0] < 2190 else lerpf(12.0, C.y, smoothstep(2190.0, C.x - LX - 60, q[0])))
	H[0] = a[1]
	for tour in 60:   # la pente s'adoucit
		var G := H.duplicate(); for i in range(1, H.size() - 1): G[i] = (H[i - 1] + H[i] + H[i + 1]) / 3.0
		H = G
	for i in P.size(): P[i][1] = H[i] + 0.05
	Dehors.D.routes["aeroport"] = {"p": P, "pont": []}; pont = P.filter(func(q): return Dehors.terrain(q[0], q[2]) < q[1] - 1.6 and q[0] > 2150)
	for q in [["aerogare2", [[2754, 600], [3400, 600], [3470, 580], [3500, 520], [3540, 502], [4170, 502]]], ["aerogare1", [[3400, 600], [3470, 620], [3500, 680], [3540, 698], [4170, 698]]]]:
		var R := []; for i in q[1].size() - 1: var a0 := Vector2(q[1][i][0], q[1][i][1]); var b0 := Vector2(q[1][i + 1][0], q[1][i + 1][1]); var n := maxi(1, int(a0.distance_to(b0) / 12.0)); for k in n: var w := a0.lerp(b0, float(k) / n); R.append([w.x, hauteur(w.x, w.y), w.y])
		R.append([q[1][-1][0], hauteur(q[1][-1][0], q[1][-1][1]), q[1][-1][1]]); Dehors.D.routes[q[0]] = {"p": R, "pont": []}
	# la colline est taillée pour laisser passer la route
	var W := {}
	for i in P.size() - 1:
		var q: Array = P[i]
		if q[0] > 2250: break
		for dx in range(-6, 7): for dz in range(-6, 7):
			var k := Vector2i(int((q[0] - Dehors.X0) / Dehors.PAS) + dx, int((q[2] - Dehors.Z0) / Dehors.PAS) + dz); var d := Vector2(Dehors.X0 + k.x * Dehors.PAS - q[0], Dehors.Z0 + k.y * Dehors.PAS - q[2]).length()
			if not W.has(k) or W[k][0] > d: W[k] = [d, q[1]]
	for k in W:
		var n: int = k.y * Dehors.NX + k.x; var d: float = W[k][0]; if i_ceinture(k): continue
		Dehors.H[n] = lerpf(W[k][1] - 0.35, Dehors.H[n], smoothstep(13.0, 46.0, d))
static func i_ceinture(k: Vector2i) -> bool:   # on ne creuse pas sous l'autoroute
	var x := Dehors.X0 + k.x * Dehors.PAS; var z := Dehors.Z0 + k.y * Dehors.PAS
	for q in Dehors.D.routes.ceinture_e.p: if absf(q[0] - x) < 13.0 and absf(q[2] - z) < 13.0: return true
	return false
func _init(v: Ville) -> void:
	name = "Aeroport"; charger(); position = C; rotation.y = PI; _quai(v); _pont(v)
	for a in D.autos:
		if not (a[0] as String).begins_with("ville/") or a[0] == "ville/bus": continue
		var p := monde(a[1], 0, a[2]); var q := [p.x, p.z, a[3] + PI, Vector2i(Ville.col(p.x), Ville.rang(p.z))]
		if a[0] in ["ville/taxi", "ville/ambulance", "ville/police", "ville/pompiers"]: q.append({"ville/pompiers": "pompier"}.get(a[0], (a[0] as String).get_slice("/", 1)))
		v.places.append(q)
static func _mat(t: String, e := 0.25) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_texture = load(t); m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE * e; m.roughness = 0.9; return m
func _bloc(c: Vector3, t: Vector3, m: Material) -> MeshInstance3D: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; i.mesh = b; i.material_override = m; i.position = c; add_child(i); return i
## le bord de l'île : un quai de béton et ses rochers
func _quai(_v: Ville) -> void:
	var b := _mat("res://assets/tex/beton_sol.webp"); var r := _mat("res://assets/ville/tex/m_roche.webp", 0.12)
	for s in [-1.0, 1.0]:
		_bloc(Vector3(0, -4.05, s * (LZ - 3)), Vector3(LX * 2, 8, 8), b)
		for t in ([[-1.0, LZ - 14.0], [1.0, LZ - 14.0]] if s > 0 else [[0.0, LZ * 2]]): _bloc(Vector3(s * (LX - 3), -4.05, t[0] * (LZ + 14.0) / 2), Vector3(8, 8, t[1]), b)
		var e := _bloc(Vector3(0, -5.6, s * (LZ + 4)), Vector3(LX * 2 + 20, 5, 13), r); e.rotation.x = s * 0.42
		for t in ([-1.0, 1.0] if s > 0 else [0.0]): var L := LZ - 24.0 if t else LZ * 2; var f := _bloc(Vector3(s * (LX + 4), -5.6, t * (LZ + 24.0) / 2), Vector3(13, 5, L), r); f.rotation.z = -s * 0.42
	_bloc(Vector3(LX - 1.0, -4.05, 0), Vector3(4, 8, 50), b)
func _pont(v: Ville) -> void:
	var b := _mat("res://assets/tex/beton_sol.webp"); var acier := StandardMaterial3D.new(); acier.albedo_color = Color(0.62, 0.65, 0.68); acier.metallic = 0.7; acier.roughness = 0.45; var w := Dehors.larg("aeroport"); var lum := StandardMaterial3D.new(); lum.albedo_color = Color(1, 0.93, 0.8); lum.emission_enabled = true; lum.emission = Color(1, 0.86, 0.62); lum.emission_energy_multiplier = 2.0
	var T := {"b": [], "s": [], "l": [], "p": []}
	for i in pont.size() - 1:
		var p := Vector3(pont[i][0], pont[i][1], pont[i][2]); var q := Vector3(pont[i + 1][0], pont[i + 1][1], pont[i + 1][2]); var c := (p + q) / 2; var L := p.distance_to(q) + 0.1; var r := atan2(q.x - p.x, q.z - p.z); var B := Basis.looking_at(q - p); T.b.append(Transform3D(B * Basis.from_scale(Vector3(w * 2 + 3.0, 1.2, L)), c - Vector3(0, 0.62, 0)))
		for s in [-1.0, 1.0]:
			T.b.append(Transform3D(B * Basis.from_scale(Vector3(0.4, 0.75, L)), c + B * Vector3(s * (w + 0.9), 0.35, 0))); T.s.append(Transform3D(B * Basis.from_scale(Vector3(0.12, 0.12, L)), c + B * Vector3(s * (w + 0.9), 1.05, 0))); v.mur(c + B * Vector3(s * (w + 1.1), 1.2, 0), Vector3(0.8, 6, L + 0.4), r)
			if i % 5 == 2: T.s.append(Transform3D(Basis.from_scale(Vector3(0.16, 8.0, 0.16)), c + B * Vector3(s * (w + 1.0), 4.0, 0))); T.s.append(Transform3D(B * Basis.from_scale(Vector3(2.4, 0.12, 0.16)), c + B * Vector3(s * (w - 0.1), 8.0, 0))); T.l.append(Transform3D(B * Basis.from_scale(Vector3(0.9, 0.08, 0.3)), c + B * Vector3(s * (w - 0.8), 7.92, 0)))
		if i % 7 == 3: for s in [-1.0, 1.0]: T.b.append(Transform3D(Basis.from_scale(Vector3(2.0, 20.0, 3.4)), Vector3(c.x, c.y - 11.2, c.z + s * 4.4)))
	for k in {"b": b, "s": acier, "l": lum}:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; var x := BoxMesh.new(); m.mesh = x; m.instance_count = T[k].size(); for i in T[k].size(): m.set_instance_transform(i, transform.affine_inverse() * T[k][i])
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = {"b": b, "s": acier, "l": lum}[k]; n.visibility_range_end = 2600.0 if k == "b" else 900.0; add_child(n)

# ───── le décor : lu petit à petit, à côté du jeu
func tout(dehors_ := false) -> void:   # d'un coup, derrière un écran noir ou pour les images
	for k in LOIN + PRES: if not morceaux.has(k) and (not dehors_ or not ["sous1", "sous2", "hotel", "chambres", "terrasse", "vigie"].any(func(z): return k.ends_with(z)) and not "cabine" in k): _poser(k, (load("res://assets/aeroport/%s.scn" % k) as PackedScene).instantiate())
	_file.clear(); _voir()
func _poser(k: String, n: Node3D) -> void: morceaux[k] = n; add_child(n)
func _charger(d: float) -> void:
	if _lit:
		if _neuf: WorkerThreadPool.wait_for_task_completion(_tache); _poser(_lit, _neuf); _neuf = null; _lit = ""; _vus = ""
		return
	if d > 2400.0:
		if morceaux: for k in morceaux: morceaux[k].queue_free()
		morceaux.clear(); return
	for k in (LOIN if d < 1700.0 else []) + (PRES if d < 520.0 else []):
		if morceaux.has(k): continue
		_lit = k; _tache = WorkerThreadPool.add_task(func(): var s: PackedScene = load("res://assets/aeroport/%s.scn" % k); _neuf = s.instantiate()); return
func _exit_tree() -> void: if _lit and _tache >= 0: WorkerThreadPool.wait_for_task_completion(_tache); if _neuf: _neuf.free(); _neuf = null
var _vus := ""
## ce qu'on ne peut pas voir d'où l'on est ne se dessine pas
func _voir(p := Vector3.INF) -> void:
	var o := Vector2(p.x, p.z); var pres := func(s: String, r: float) -> bool: return D.portes.any(func(q): return s in [q.bas, q.haut] and o.distance_to(Vector2((q.r[0] + q.r[2]) / 2, (q.r[1] + q.r[3]) / 2)) < r)
	var haut := niv in ["hotel", "chambres", "terrasse"]; var sous := niv.begins_with("sous"); var L := {}
	for k in morceaux:
		var s: String = (k as String).get_slice("_", 1); var g: String = (k as String).get_slice("_", 0); var o1 := true
		if s == niv: pass
		elif k in ["sol", "peintures", "avions", "textes"]: o1 = not sous or k == "textes" or pres.call(niv, 40.0)
		elif s.begins_with("sous"): o1 = niv == "ville" and pres.call(s, 46.0)
		elif s.begins_with("cabine"): o1 = niv == "ville" and pres.call(s, 90.0)
		elif sous: o1 = s == "ville" and pres.call(niv, 40.0)
		elif s in ["hotel", "chambres", "terrasse"] and not haut: o1 = g in ["gros", "details"]
		elif s == "vigie": o1 = g == "details" or o.distance_to(Vector2(-110, 0)) < 160.0
		elif haut: o1 = g in ["gros", "details"] or g == "objets" and s != "ville"
		L[k] = o1
	var c := str(L); if c == _vus: return
	_vus = c; for k in L: morceaux[k].visible = L[k]

# ───── chaque image
func pas(dt: float, p: Vector3) -> void:
	_t -= dt; _tl -= dt; var d := loin(p); if _neuf or _t <= 0: _charger(d)
	if _t > 0: return
	_t = 0.12; if d > 60.0: niv = "ville"; if _corps: _solide(Vector3.INF)
	if d > 700.0: _eclairer(Vector3.INF); return
	var q := local(p); _solide(q); _voir(q)
	if _tl <= 0: _tl = 0.3; _eclairer(q)
func etage(p: Vector3) -> void:   # les escaliers et passerelles mènent d'un étage à l'autre
	var q := local(p)
	for e in D.portes:
		if niv != e.bas and niv != e.haut or q.x < e.r[0] or q.x > e.r[2] or q.z < e.r[1] or q.z > e.r[3]: continue
		var v: float = (Vector2(q.x, q.z) - e.o).dot(e.u) if e.axe == "u" else {"x": q.x, "z": q.z, "y": q.y}[e.axe]
		if v < e.s - 0.12 and niv == e.haut: changer(e.bas); return
		if v > e.s + 0.12 and niv == e.bas: changer(e.haut); return
func changer(n: String) -> void: niv = n; _t = 0.0; _tl = 0.0
func refaire(k: Vector3i) -> void: if _corps.has(k): _corps[k].queue_free(); _corps.erase(k)
func _solide(q: Vector3) -> void:   # les murs autour du joueur, à son étage
	var V := {}
	if q != Vector3.INF:
		var n := NOMS.find(niv); for i in range(floori((q.x - 46) / M), floori((q.x + 46) / M) + 1): for j in range(floori((q.z - 46) / M), floori((q.z + 46) / M) + 1): V[Vector3i(i, j, n)] = true
	for k in _corps.keys(): if not V.has(k): _corps[k].queue_free(); _corps.erase(k)
	for k in V:
		if _corps.has(k): continue
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var n: String = NOMS[k.z]
		for m in _murs.get(k, []):
			var y0 := 1e9; var y1 := -1e9; for x in [m[0] - 0.1, m[2] + 0.1]: for z in [m[1] - 0.1, m[3] + 0.1]: var h := _haut(x, z, n); y0 = minf(y0, h); y1 = maxf(y1, h)
			var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(m[2] - m[0], minf(m[4], 12.0) + y1 - y0 + 0.3, m[3] - m[1]); c.shape = x; c.position = Vector3((m[0] + m[2]) / 2, y0 - 0.3 + x.size.y / 2, (m[1] + m[3]) / 2); b.add_child(c)
		_corps[k] = b; add_child(b)
## une trentaine de vraies lumières, toujours les plus proches ; dehors, seulement la nuit
var nuit := 0.0
func _eclairer(q: Vector3) -> void:
	var nb: int = [14, 24, 32][clampi(Reglages.v.q, 0, 2)]; var L := []
	if q != Vector3.INF:
		var n := NOMS.find(niv)
		for i in range(floori((q.x - 60) / M), floori((q.x + 60) / M) + 1): for j in range(floori((q.z - 60) / M), floori((q.z + 60) / M) + 1): for l in _lampes.get(Vector3i(i, j, n), []): if not l.dehors or nuit > 0.3: L.append([q.distance_to(l.p) - minf(l.r, 30.0) * 0.6, l])
		L.sort_custom(func(a, b): return a[0] < b[0]); L.resize(mini(L.size(), nb))
	while _feux.size() < L.size(): var o := OmniLight3D.new(); o.shadow_enabled = false; o.light_specular = 0.4; o.set_meta("l", {}); o.omni_attenuation = 1.2; add_child(o); _feux.append(o)
	var pris := {}; var libres := []
	for o in _feux:
		var i := L.find_custom(func(k): return o.visible and is_same(o.get_meta("l"), k[1])); if i >= 0: pris[i] = true
		else: libres.append(o)
	for i in L.size():
		if pris.has(i): continue
		var o: OmniLight3D = libres.pop_back(); var l: Dictionary = L[i][1]; o.set_meta("l", l); o.visible = true; o.position = l.p; o.light_color = l.c; o.light_energy = l.e * 0.55; o.omni_range = minf(l.r, 40.0)
	for o in libres: o.visible = false

# ───── les ascenseurs
func actions(p: Vector3, L: Array) -> void:
	if not dans(p.x, p.z): return
	var q := local(p)
	for a in D.ascenseurs:
		if niv != a.bas and niv != a.haut: continue
		var d := Vector2(q.x - a.x, q.z - a.z).length(); if d > 3.6: continue
		var m: bool = niv == a.bas; L.append(JeuVille._a("ascenseur", ("Monter : " + {"hotel": "Hôtel Le Zénith", "tour": "salle de contrôle"}[a.nom]) if m else "Redescendre au rez-de-chaussée", d, 0.4, func(): monter(a, m)))
func monter(a: Dictionary, m: bool) -> void:
	jv.sons.jouer("porte"); jv.noir(func():
		niv = a.haut if m else a.bas; var s := Basis(Vector3.UP, a.ry) * Vector3(0, 0, 2.4); var q := monde(a.x + s.x, a.yh if m else a.yb, a.z + s.z); q.y = hauteur(q.x, q.z, niv); jv.j.poser(q, a.ry + PI); _t = 0.0; _tl = 0.0; pas(0.2, q))
