class_name Gibier extends Node3D
## Les animaux de la campagne : le gibier (loin de la ville) et les bêtes des fermes. Ils broutent, écoutent, s'enfuient ; un sanglier blessé charge.
## Chacun fait vivre les bêtes qu'il voit ; un ami tout près les voit aussi (`envoyer`, `recu`) : celui qui a le plus petit numéro s'en occupe pour les deux.
## Modèles : tools/art/betes.py (assets/ville/betes.glb), mouvements : shaders/bete.gdshader.
const E := {   # nom, points de vie, [kilos], prix au kilo, course, à combien il t'entend, corps [hauteur, demi-longueur, rayon], hanches [hauteur, devant, derrière], cou [hauteur, avancée], combien à la fois
	"cerf": {"n": "Cerf", "pv": 120.0, "kg": [95, 160], "prix": 1.7, "v": 11.5, "ouie": 62.0, "c": [1.10, 0.62, 0.30], "h": [1.0, 0.43, -0.52], "cou": [1.18, 0.50], "nb": [1, 1]},
	"biche": {"n": "Biche", "pv": 85.0, "kg": [55, 85], "prix": 1.9, "v": 11.5, "ouie": 66.0, "c": [0.92, 0.52, 0.26], "h": [0.82, 0.35, -0.43], "cou": [0.97, 0.41], "nb": [2, 4]},
	"sanglier": {"n": "Sanglier", "pv": 170.0, "kg": [60, 120], "prix": 1.5, "v": 8.0, "ouie": 38.0, "c": [0.62, 0.62, 0.30], "h": [0.50, 0.31, -0.40], "cou": [0.66, 0.42], "nb": [1, 4]},
	"lievre": {"n": "Lièvre", "pv": 10.0, "kg": [3, 5], "prix": 5.0, "v": 13.0, "ouie": 26.0, "c": [0.18, 0.20, 0.15], "h": [0.13, 0.11, -0.13], "cou": [0.19, 0.13], "nb": [1, 3]},
	"canard": {"n": "Canard colvert", "pv": 8.0, "kg": [1, 1.6], "prix": 11.0, "v": 15.0, "ouie": 34.0, "c": [0.20, 0.18, 0.17], "h": [0.10, 0.0, -0.1], "cou": [0.20, 0.12], "nb": [3, 7]},
	"vache": {"n": "Vache", "pv": 420.0, "kg": [35, 35], "prix": 2.2, "v": 4.0, "ouie": 5.0, "c": [1.08, 0.80, 0.42], "h": [0.92, 0.53, -0.72], "cou": [1.15, 0.72], "nb": [4, 6]},
	"vache2": {"n": "Vache", "pv": 420.0, "kg": [35, 35], "prix": 2.2, "v": 4.0, "ouie": 5.0, "c": [1.08, 0.80, 0.42], "h": [0.92, 0.53, -0.72], "cou": [1.15, 0.72], "nb": [4, 6]},
	"mouton": {"n": "Mouton", "pv": 90.0, "kg": [28, 34], "prix": 2.4, "v": 5.5, "ouie": 8.0, "c": [0.62, 0.42, 0.30], "h": [0.46, 0.25, -0.30], "cou": [0.80, 0.42], "nb": [8, 12]},
	"poule": {"n": "Poule", "pv": 5.0, "kg": [2, 2.6], "prix": 4.0, "v": 4.5, "ouie": 4.0, "c": [0.20, 0.12, 0.13], "h": [0.12, 0.0, 0.0], "cou": [0.26, 0.08], "nb": [6, 9]}}
const SAUVAGES := ["cerf", "biche", "sanglier", "lievre", "canard"]
const PORTE := 40.0            # kilos qu'on porte à pied
const COFFRE := 260.0          # et avec sa voiture juste à côté
const LOIN := 270.0
const TROUPES := 5             # groupes en même temps autour de toi
static var MES := {}
static var MAT := {}
var jv: JeuVille
var L: Array = []              # {id, e, n, p, yaw, mv, etat, t, pv, kg, but, grp, ferme, ph, tete, vol, h, chef}
var F := {}                    # celles d'un ami : "joueur-numéro" -> pareil
var _num := 0
var _grp := 0
var _t := 0.0
var _te := 0.0
var _fermes := {}              # ferme -> son troupeau est là
var tuees := {}                # bêtes de ferme abattues : ferme-numéro -> jour

func _init(v: JeuVille) -> void: jv = v; name = "Gibier"
static func charger() -> void:
	if MES: return
	var s: Node = load("res://assets/ville/betes.glb").instantiate(); var sh: Shader = load("res://shaders/bete.gdshader")
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		MES[str(m.name)] = m.mesh; var a := ShaderMaterial.new(); a.shader = sh; var k := str(m.name)
		if E.has(k): var h: Array = E[k].h; var c: Array = E[k].cou; a.set_shader_parameter("hanche", Vector4(h[0], h[1], h[2], 0)); a.set_shader_parameter("cou", Vector2(c[0], c[1]))
		MAT[k] = a
	s.free()
static func corps(k: String) -> MeshInstance3D: charger(); var m := MeshInstance3D.new(); m.mesh = MES[k]; m.material_override = MAT[k]; m.layers = 2; m.extra_cull_margin = 1.0; return m

# ───── où et quand
static func sauvage(p: Vector3) -> bool:   # assez loin des maisons, hors des routes et des lieux
	for d in [Vector2.ZERO, Vector2(110, 0), Vector2(-110, 0), Vector2(0, 110), Vector2(0, -110)]: if Dehors.dedans(p.x + d.x, p.z + d.y): return false
	if Aeroport.dans(p.x, p.z) or Golf.dans(p.x, p.z) or absf(p.x) > 3480 or p.z < -3100 or p.z > 2600: return false
	for k in Dehors.D.sites: var s: Array = Dehors.D.sites[k]; if Vector2(s[0] - p.x, s[2] - p.z).length() < s[3] + 25.0: return false
	return Dehors.route(p.x, p.z, 16.0).is_empty()
static func foret(p: Vector3) -> int:   # combien d'arbres tout autour
	var n := 0; var k := Vector2i(int(floor(p.x / 12.0)), int(floor(p.z / 12.0))); for i in range(-2, 3): for j in range(-2, 3): n += Dehors.troncs.get(k + Vector2i(i, j), []).size()
	return n
static func eau(p: Vector3) -> bool: return Dehors.mouille(p.x, p.z) and not Golf.dans(p.x, p.z)
func ajouter(e: String, p: Vector3, grp := 0, ferme := "", i := 0) -> Dictionary:
	p.y = -3.46 if e == "canard" and eau(p) else Dehors.sol(p.x, p.z); _num += 1; var n := corps(e); add_child(n); var g := RandomNumberGenerator.new(); g.seed = hash("%s%d%d" % [ferme, i, _num if ferme == "" else 0])
	var q := {"id": _num, "e": e, "n": n, "p": p, "yaw": g.randf() * TAU, "mv": 0.0, "etat": "broute", "t": g.randf_range(1.0, 7.0), "pv": E[e].pv, "kg": snappedf(g.randf_range(E[e].kg[0], E[e].kg[1]), 0.1), "but": p, "grp": grp, "ferme": ferme, "i": i, "ph": g.randf() * 6.0, "tete": 0.0, "vol": 0.0, "h": 0.0, "chef": p}
	n.scale = Vector3.ONE * g.randf_range(0.93, 1.07); L.append(q); _poser(q, 0.0); return q
func troupe(e: String, p: Vector3) -> void:
	_grp += 1; for i in randi_range(E[e].nb[0], E[e].nb[1]): var a := randf() * TAU; var q := p + Vector3(cos(a), 0, sin(a)) * randf_range(1.5, 9.0) * (0.3 if i == 0 else 1.0); if e != "canard" or eau(q): ajouter(e, q, _grp)
func _peupler() -> void:
	var p := jv.ici(); _des_fermes(p)
	if not sauvage(p) or jv.coop.A.values().any(func(a): return a.i < Reseau.moi_i and a.dans == -1 and a.p.distance_to(p) < 240.0): return
	var G := {}; for q in L: if q.ferme == "" and q.etat != "mort": G[q.grp] = 1
	if G.size() >= TROUPES: return
	var cam := get_viewport().get_camera_3d(); var f := -cam.global_basis.z if cam else Vector3.BACK
	for essai in 6:
		var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var e := randf_range(150, 210) if Vector2(d.x, d.z).dot(Vector2(f.x, f.z)) > 0.2 else randf_range(80, 170); var q := p + d * e
		if eau(q):
			if randf() < 0.7: troupe("canard", q); return
			continue
		if not sauvage(q) or Dehors.terrain(q.x, q.z) > 460: continue
		var n := foret(q); var r := randf(); troupe(("sanglier" if r < 0.42 else "biche" if r < 0.74 else "cerf" if r < 0.92 else "lievre") if n > 5 else ("lievre" if r < 0.55 else "biche" if r < 0.85 else "cerf"), q); return
func _des_fermes(p: Vector3) -> void:
	for k in Terroir.TROUPEAUX:
		var s: Array = Dehors.D.sites[k]; var e := Vector2(s[0] - p.x, s[2] - p.z).length()
		if e < 230.0 and not _fermes.has(k):
			_fermes[k] = true; var i := 0
			for t in Terroir.TROUPEAUX[k]: for j in int(t[1]): i += 1; if int(jv.V.jour) - int(tuees.get("%s-%d" % [k, i], -9)) >= 3: var q := Terroir.dans_enclos(k, t[2], hash("%s%d" % [k, i]) % 1000 / 1000.0, hash("%d%s" % [i, k]) % 1000 / 1000.0); ajouter(t[0] if t[0] != "vache" or i % 2 else "vache2", q, -1, k, i)
		elif e > LOIN and _fermes.has(k):
			_fermes.erase(k); for q in L.duplicate(): if q.ferme == k: _oter(q)
func _oter(q: Dictionary) -> void: L.erase(q); q.n.queue_free()
func vider() -> void: for q in L.duplicate(): _oter(q); _fermes = {}

# ───── chaque image
func pas(dt: float) -> void:
	var dehors: bool = jv.piece == null; visible = dehors
	if not dehors: return
	_t -= dt; if _t <= 0: _t = 1.2; _peupler()
	var p := jv.ici()
	for q in L.duplicate(): if q.p.distance_to(p) > LOIN and q.ferme == "": _oter(q)
	for q in L: _vivre(q, dt, p)
	_te -= dt; if _te <= 0 and jv.coop.actif(): _te = 0.15; _envoyer()
	for k in F.keys():
		var q: Dictionary = F[k]; q.age += dt; if q.age > 2.0: q.n.queue_free(); F.erase(k); continue
		q.p = q.p.lerp(q.vrai, 1 - exp(-dt * 8)); q.yaw = lerp_angle(q.yaw, q.cap, 1 - exp(-dt * 8)); q.ph += dt * _cadence(q); _poser(q, dt)
static func _cadence(q: Dictionary) -> float: return 17.0 if q.vol > 0.1 else q.mv * (2.6 if E[q.e].h[0] > 0.4 else 6.0) / maxf(0.35, E[q.e].h[0])
func _fuir(q: Dictionary, de: Vector3, t := 7.0) -> void:
	if q.etat == "mort": return
	var d := Vector3(q.p.x - de.x, 0, q.p.z - de.z).normalized().rotated(Vector3.UP, randf_range(-0.5, 0.5)); q.but = q.p + d * 160.0; q.etat = "vole" if q.e == "canard" else "fuit"; q.t = randf_range(t, t * 1.6)
func bruit(p: Vector3, r: float) -> void: for q in L: if q.etat not in ["mort", "charge"] and q.p.distance_to(p) < r: _fuir(q, p, 9.0)
func _vivre(q: Dictionary, dt: float, moi: Vector3) -> void:
	var K: Dictionary = E[q.e]; var e: float = q.p.distance_to(moi); q.t -= dt
	if q.etat == "mort": _poser(q, dt); return
	if e > 130.0 and (Engine.get_process_frames() + int(q.id)) % 3: return
	if e > 130.0: dt *= 3.0
	# il écoute : accroupi, on s'approche ; en courant ou en voiture, il part de loin
	var o: float = K.ouie * (0.36 if jv.j.bas and jv.auto == null else 0.62 if jv.j.mv < 0.4 else 1.0 if jv.j.mv < 4.0 else 1.5) if jv.auto == null else K.ouie * (0.8 if absf(jv.auto.vit.length()) < 2.0 else 1.35)
	if q.etat in ["broute", "marche", "alerte"] and jv.etat != "noir":
		if e < o * 0.55:
			_fuir(q, moi); for z in L: if z.grp == q.grp and z.grp > 0 and z != q and z.etat != "mort" and z.p.distance_to(q.p) < 30.0: _fuir(z, moi)
		elif e < o and q.etat != "alerte": q.etat = "alerte"; q.t = randf_range(2.0, 4.0)
	var v := 0.0; var tete := 0.0
	match q.etat:
		"broute":
			tete = 1.0 if fposmod(q.t, 6.0) > 1.1 else 0.0; if q.t <= 0: q.etat = "marche"; q.t = randf_range(2.5, 7.0); q.but = _promenade(q)
		"marche":
			v = 0.9 if q.e != "lievre" else 2.0; if q.t <= 0 or q.p.distance_to(q.but) < 1.0: q.etat = "broute"; q.t = randf_range(4.0, 14.0)
		"alerte":
			var d: Vector3 = moi - q.p; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 3)); if q.t <= 0: q.etat = "broute"; q.t = randf_range(3.0, 8.0)
		"fuit", "vole":
			v = K.v; if q.t <= 0: q.etat = "marche"; q.t = 4.0; q.but = q.p + Vector3(sin(q.yaw), 0, cos(q.yaw)) * 12.0
		"charge":
			q.but = moi; v = 8.5; if q.t <= 0 or jv.auto or jv.j.terre > 0: _fuir(q, moi)
			elif e < 1.7: jv.sons.jouer("coup"); jv.blesser(24.0); jv.dire("Le sanglier t’a chargé !", "bad"); _fuir(q, moi)
	if q.e == "canard": _canard(q, dt, v)
	else:
		if v > 0:
			var d: Vector3 = q.but - q.p; d.y = 0; if d.length() > 0.2: q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * (5.0 if v > 3 else 2.0)))
			var av := Vector3(sin(q.yaw), 0, cos(q.yaw)); var z: Vector3 = q.p + av * q.mv * dt; var tr := Dehors.tronc(z.x, z.z, K.c[2]); z += Vector3(tr.x, 0, tr.y)
			if Dehors.mouille(z.x, z.z) or Dehors.dedans(z.x, z.z) or q.ferme != "" and not Terroir.enclos_ok(q.ferme, q.e, z): q.but = q.p - av.rotated(Vector3.UP, randf_range(-0.8, 0.8)) * 60.0 if q.ferme == "" else _promenade(q); q.mv *= 0.5
			else: q.p = z
		q.mv = lerpf(q.mv, v, 1 - exp(-dt * 4)); q.p.y = Dehors.sol(q.p.x, q.p.z)
	q.tete = lerpf(q.tete, tete, 1 - exp(-dt * 2.5)); q.ph += dt * _cadence(q); _poser(q, dt)
	if jv.auto and e < 4.0 and jv.auto.vit.length() > 6.0:   # renversé
		var r: Vector3 = q.p - jv.auto.position; var f := jv.auto.avant(); if absf(r.dot(f)) < jv.auto.t().z / 2 + 0.5 and absf(r.x * f.z - r.z * f.x) < jv.auto.t().x / 2 + 0.3 and q.h < 1.0: jv.sons.jouer("tole", q.p); jv.auto.etat = maxf(0.05, jv.auto.etat - K.c[2] * 0.16); jv.auto.vit *= 1.0 - K.c[2] * 0.7; blesser(q, 900.0, moi)
func _promenade(q: Dictionary) -> Vector3:
	if q.ferme != "": return Terroir.dans_enclos(q.ferme, Terroir.coin_de(q.ferme, q.e), randf(), randf())
	var a := randf() * TAU; return q.chef + Vector3(cos(a), 0, sin(a)) * randf_range(3, 26)
func _canard(q: Dictionary, dt: float, v: float) -> void:
	if q.etat == "vole":
		q.vol = lerpf(q.vol, 1.0, 1 - exp(-dt * 5)); q.h = minf(q.h + dt * 5.5, 26.0); var d: Vector3 = q.but - q.p; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 2.5)); q.mv = lerpf(q.mv, v, 1 - exp(-dt * 2)); q.p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * q.mv * dt; if q.t < 0.2: q.t = 3.0; q.but = q.p + Vector3(sin(q.yaw), 0, cos(q.yaw)) * 200.0
	else:
		q.vol = lerpf(q.vol, 0.0, 1 - exp(-dt * 6)); q.mv = lerpf(q.mv, minf(v, 0.5), 1 - exp(-dt * 2)); var d: Vector3 = q.but - q.p; if v > 0: q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 1.5))
		var z: Vector3 = q.p + Vector3(sin(q.yaw), 0, cos(q.yaw)) * q.mv * dt; if eau(z): q.p = z
		else: q.but = q.chef
	q.p.y = (-3.46 if eau(q.p) else Dehors.terrain(q.p.x, q.p.z)) + q.h
static func _bas(q: Dictionary) -> float: return -3.46 if q.e == "canard" and eau(q.p) else Dehors.sol(q.p.x, q.p.z)
func _poser(q: Dictionary, dt: float) -> void:
	var n: MeshInstance3D = q.n; var K: Dictionary = E[q.e]; var B := Basis(Vector3.UP, q.yaw); var y: float = q.p.y
	if q.etat == "mort":
		q.tb = minf(1.0, q.get("tb", 0.0) + dt * 2.6); q.h = maxf(0.0, q.h - dt * 11.0); var bas := _bas(q); y = bas + q.h; q.p.y = y; var c: float = q.tb * q.tb; B = B * Basis(Vector3.BACK, c * 1.45); y += c * K.c[2] * 0.72; q.vol = 0.0
	elif q.h < 0.1 and q.e != "canard":   # il suit la pente
		var f: Vector3 = Vector3(sin(q.yaw), 0, cos(q.yaw)) * K.c[1]; B = B * Basis(Vector3.RIGHT, -atan2(Dehors.sol(q.p.x + f.x, q.p.z + f.z) - Dehors.sol(q.p.x - f.x, q.p.z - f.z), 2.0 * K.c[1]))
	n.transform = Transform3D(B.scaled(Vector3.ONE * n.scale.x), Vector3(q.p.x, y, q.p.z)); var am: float = 0.0 if q.etat == "mort" else clampf(q.mv * 0.32, 0.0, 0.42) if q.mv < 3.0 else 0.85; n.set_instance_shader_parameter("pas", Vector4(q.ph, am if q.vol < 0.1 else 0.0, q.tete, q.vol))

# ───── la balle, la chute
## la bête la plus proche sur le trajet d'une balle : {q, t, tete} ou rien
func touche(o: Vector3, d: Vector3, loin: float) -> Dictionary:
	var r := {}
	for q in L + F.values():
		if q.etat == "mort": continue
		var K: Dictionary = E[q.e]; var s: float = q.n.scale.x; var av := Vector3(sin(q.yaw), 0, cos(q.yaw)); var c: Vector3 = q.p + Vector3.UP * K.c[0] * s; if (c - o).cross(d).length() > 2.6 * K.c[1] + 0.4: continue
		for i in 4:   # le corps en trois boules, puis la tête
			var z: Vector3 = c + av * K.c[1] * s * (i - 1) * 0.7 if i < 3 else q.p + (Vector3.UP * (K.cou[0] + 0.45 * (1.0 - q.tete * 1.6) * K.c[0] * 0.9) + av * (K.cou[1] + 0.42 * K.c[1])) * s; var ra: float = K.c[2] * s * (1.0 if i < 3 else 0.55)
			var m := z - o; var b := m.dot(d); var x := m.length_squared() - b * b; if b < 0 or x > ra * ra: continue
			var t := b - sqrt(ra * ra - x); if t < loin: loin = t; r = {"q": q, "t": t, "tete": i == 3}
	return r
func blesser(q: Dictionary, x: float, de: Vector3) -> void:
	if q.has("ami"): jv.coop.envoyer(q.ami, "bete", ["touche", q.id, x]); return
	if q.etat == "mort": return
	q.pv -= x
	if q.pv <= 0:
		q.etat = "mort"; q.mv = 0.0; q.tb = 0.0; q.tete = 0.0; jv.sons.jouer("impact_1", q.p)
		if q.ferme != "": tuees["%s-%d" % [q.ferme, q.i]] = int(jv.V.jour); jv.nature.colere(q.ferme)
	elif q.e == "sanglier" and q.p.distance_to(de) < 45.0 and jv.auto == null: q.etat = "charge"; q.t = 6.0
	else: _fuir(q, de, 9.0)

# ───── ramasser
func porte_max() -> float: var a := jv._sur(jv.j.position, 16.0); return COFFRE if a and jv.a_soi(a) else PORTE
func actions(p: Vector3, A: Array) -> void:
	for q in L + F.values():
		if q.etat != "mort" or q.h > 0.3: continue
		var e: float = q.p.distance_to(p); if e > 1.4 + E[q.e].c[1]: continue
		var k: Dictionary = E[q.e]; var libre_: float = porte_max() - Nature.kilos(jv.V.prises)
		if q.ferme != "" or q.kg > PORTE and q.kg > libre_: var x := minf(30.0, q.kg if q.ferme == "" else 30.0); A.append(JeuVille._a("bete", "Prendre 30 kg de viande" + ("" if q.ferme else " (%d kg en tout : gare ta voiture à côté)" % int(q.kg)) if libre_ >= x else "Tu es trop chargé", e, 2.4, prendre.bind(q, x)))
		else: A.append(JeuVille._a("bete", "%s : %s (%s)" % ["Charger" if q.kg > 15 else "Ramasser", k.n.to_lower(), Nature.kg(q.kg)] if libre_ >= q.kg else "Tu es trop chargé : %s" % k.n.to_lower(), e, 2.2 if q.kg > 15 else 0.6, prendre.bind(q, q.kg)))
		return
func prendre(q: Dictionary, x: float) -> void:
	if Nature.kilos(jv.V.prises) + x > porte_max() + 0.01: jv.dire("Trop lourd. À pied, tu portes %d kg ; ta voiture à côté, %d" % [int(PORTE), int(COFFRE)], "bad"); return
	if q.has("ami"):
		if not F.values().has(q): return
		jv.coop.envoyer(q.ami, "bete", ["pris", q.id]); F.erase("%d-%d" % [q.ami, q.id]); q.n.queue_free()
	elif q in L: _oter(q)
	else: return
	jv.V.prises.append([q.e, snappedf(x, 0.1)]); jv.sons.jouer("sac"); jv.dire("+ %s, %s" % [E[q.e].n.to_lower(), Nature.kg(x)], "or"); Nature.note(jv.V, q.e, x); jv.garder()

# ───── à plusieurs
func _envoyer() -> void:
	for i in jv.coop.A:
		var a: Dictionary = jv.coop.A[i]; if a.dans != -1 or a.p.distance_to(jv.ici()) > 320.0: continue
		var M := []; for q in L: if q.p.distance_to(a.p) < 190.0 and M.size() < 24 and (q.ferme == "" or Reseau.moi_i < i): M.append([q.id, q.e, q.p, snappedf(q.yaw, 0.01), snappedf(q.mv, 0.1), q.etat, snappedf(q.h, 0.1), q.kg, q.ferme])
		if M: jv.coop.envoyer(i, "bete", ["la", M])
func recu(i: int, a: Array) -> void:
	match str(a[0]):
		"la":
			if not a[1] is Array: return
			for m in a[1].slice(0, 24):
				if m.size() < 9 or not E.has(str(m[1])) or not m[2] is Vector3 or not m[2].is_finite(): continue
				if str(m[8]) != "" and i > Reseau.moi_i: continue
				var k := "%d-%d" % [i, int(m[0])]; if not F.has(k): var n := corps(str(m[1])); add_child(n); F[k] = {"ami": i, "id": int(m[0]), "e": str(m[1]), "n": n, "p": m[2], "yaw": float(m[3]), "ph": 0.0, "tete": 0.0, "vol": 0.0, "ferme": str(m[8]), "i": 0, "grp": 0}
				F[k].merge({"vrai": m[2], "cap": float(m[3]), "mv": clampf(float(m[4]), 0, 20), "etat": str(m[5]), "h": clampf(float(m[6]), 0, 40), "kg": clampf(float(m[7]), 0, 200), "age": 0.0}, true); F[k].vol = 1.0 if str(m[5]) == "vole" else 0.0; F[k].tete = 0.8 if str(m[5]) == "broute" else 0.0
				if str(m[8]) != "": for q in L.duplicate(): if q.ferme == str(m[8]): _oter(q)
		"touche": for q in L: if q.id == int(a[1]) and jv.coop.A.has(i): blesser(q, clampf(float(a[2]), 0, 400), jv.coop.A[i].p); break
		"pris": for q in L: if q.id == int(a[1]) and q.etat == "mort": _oter(q); break
