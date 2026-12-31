class_name Bazar extends Node
## Les effets pour rire du mode menu (l'écran : panneau_hote.gd, les ordres : triche.gd). Tout s'arrête quand on ferme le jeu, et « Tout remettre normal » coupe tout.
## À plusieurs : ce qui touche la rue (danse, lune, pluie de billets, ciel, taille des gens) part de chez l'hôte vers les amis, le reste ne concerne que moi.
const O := {   # interrupteurs : nom, vaut pour tout le monde ?
	"saut": ["Super saut", false], "vole": ["Voler comme un oiseau", false], "sillage": ["Semer des billets derrière soi", false],
	"explose": ["Balles explosives", false], "canon": ["Le fusil tire des voitures", false], "poing": ["Balles coup de poing", false],
	"nitro": ["Nitro sans fin", false], "solide": ["Voiture indestructible", false], "arc": ["Peinture arc-en-ciel", false], "bond": ["La voiture saute (Espace)", false],
	"danse": ["Toute la ville danse", true], "lune": ["Gravité de la lune", true], "fric": ["Il pleut des billets", true], "autos": ["Il pleut des voitures", false], "colere": ["Tout le monde t’en veut", false], "fige": ["Arrêter l’horloge", false]}
const C := {   # réglages à crans : nom, les crans, pour tout le monde ?
	"taille": ["Ma taille", ["Minuscule", "Petit", "Normal", "Grand", "Géant"], false, 2], "gens": ["Taille des gens", ["Minuscules", "Petits", "Normaux", "Grands", "Géants"], true, 2],
	"turbo": ["Moteur", ["Normal", "× 1,5", "× 2", "× 3"], false, 0], "ciel": ["Le ciel", ["Au hasard", "Clair", "Nuages", "Pluie", "Orage", "Brouillard"], true, 0],
	"temps": ["Vitesse du jeu", ["Ralenti", "Lent", "Normal", "Rapide"], false, 2], "danses": ["Quelle danse", ["Mélange", "Bras fous", "La poule", "Le robot", "Le twist", "Le cosaque", "Papi", "Guitare"], true, 0]}
const TAILLES := [0.35, 0.65, 1.0, 1.5, 2.6]
const TURBOS := [1.0, 1.5, 2.0, 3.0]
const CIELS := ["", "clair", "nuages", "pluie", "orage", "brouillard"]
const DANSES := ["floss", "poule", "robot", "twist", "cosaque", "papi", "guitare"]
static var oui := {}
static var cran := {}
static var ici: JeuVille = null        # la ville en cours, pour le menu
static var auto: Auto = null           # la voiture que je conduis
static func a(k: String) -> bool: return oui.get(k, false)
static func c(k: String) -> int: return int(cran.get(k, C[k][3]))
static func turbo() -> float: return TURBOS[c("turbo")]
static func danse(q: Dictionary) -> String: return DANSES[int(q.get("id", 0)) % DANSES.size()] if c("danses") == 0 else DANSES[c("danses") - 1]
var jv: JeuVille
var folies: Folies
var _pluie: GPUParticles3D
var _t := 0.0
var _ta := 0.0
var _tc := 0.0
var _boum := 0.0
var _teinte := 0.0
var _mes: Array = []                   # les voitures tombées du ciel ou sorties du fusil
var _tg := 1.0
var _h := -1.0
func _init(j: JeuVille) -> void: jv = j; ici = j; name = "Bazar"; folies = Folies.new(self); add_child(folies)
func _exit_tree() -> void: Engine.time_scale = 1.0; auto = null; ici = null; Chassis.g = Chassis.G; Pieton.g = 12.0; Pieton.taille = 1.0

# ───── les ordres du menu
func basculer(k: String) -> void: mettre(k, not a(k))
func mettre(k: String, o: bool, dire := true) -> void:
	if not O.has(k): return
	if o: oui[k] = true
	else: oui.erase(k)
	if dire and O[k][1]: jv.coop.dit("bazar", ["o", k, o])
	_regler()
func tourner(k: String, n: int, dire := true) -> void:
	if not C.has(k): return
	cran[k] = clampi(n, 0, C[k][1].size() - 1); if dire and C[k][2]: jv.coop.dit("bazar", ["c", k, cran[k]])
	_regler()
func normal(dire := true) -> void:   # un ami ne coupe que ce qui est à lui
	for k in oui.keys(): if Reseau.role != "invite" or not dire or not O[k][1]: oui.erase(k)
	for k in cran.keys(): if Reseau.role != "invite" or not dire or not C[k][2]: cran.erase(k)
	if Reseau.role != "invite" or not dire: folies.finir(false)
	_regler()
	for z in _mes: if is_instance_valid(z) and z != jv.auto: jv.laissees.erase(z); z.queue_free()
	_mes.clear(); if dire and Reseau.role != "invite": jv.coop.dit("bazar", ["n", "", 0])
func _regler() -> void:
	Chassis.g = Chassis.G * (0.17 if a("lune") else 1.0); Pieton.g = 12.0 * (0.17 if a("lune") else 1.0); Pieton.taille = TAILLES[c("taille")]; if jv.j.corps: jv.j.corps.scale = Vector3.ONE * Pieton.taille
	for q in jv.vie.gens: q.n.scale = Vector3.ONE * float(TAILLES[c("gens")])
	jv.meteo.force = CIELS[c("ciel")]; Engine.time_scale = 1.0 if Reseau.a_plusieurs() else [0.25, 0.55, 1.0, 1.6][c("temps")]
	if not a("vole"): jv.j.vole = false
## un ami reçoit ce que l'hôte a choisi ; personne d'autre n'a le droit
func recu(i: int, x: Array) -> void:
	if i != 0 or x.size() < 3: return
	match str(x[0]):
		"o": mettre(str(x[1]), bool(x[2]), false)
		"c": tourner(str(x[1]), int(x[2]), false)
		"n": normal(false)
		"folie": folies.lancer(str(x[1]), false)
		"arret": folies.finir(true)
		"loup": folies.loup_est(int(x[2]))
		"moi": _sur_moi(str(x[1]), x[2])
## ce que l'hôte fait à un ami (chez lui)
func _sur_moi(k: String, v: Variant) -> void:
	match k:
		"soin": jv.V.sante = 100.0; jv.V.gilet = 100.0; if jv.a_terre: jv.relever("L’hôte")
		"fusee": fusee()
		"viens":
			if not v is Vector3 or not v.is_finite() or Triche._dehors(jv) != "": return
			if jv.auto: jv._descendre()
			jv.poser(v + Vector3(1.2, 0, 0), jv.j.lacet)
		"invincible": Triche.invincible = bool(v); jv.dire("L’hôte t’a rendu invincible" if v else "Tu n’es plus invincible", "or")
		"saut": mettre("saut", bool(v), false); jv.dire("Super saut : Espace" if v else "Fini le super saut", "or")
		"vite": Triche.vite = bool(v); jv.dire("Tu cours deux fois plus vite" if v else "Tu cours normalement", "or")
		"armes":
			for q in Campagne.ARSENAL: if not q in Campagne.C.armes: Campagne.C.armes.append(q)
			jv.armes.neuves(); jv.dire("L’hôte t’a donné toutes les armes", "or")
func a_un_ami(i: int, k: String, v: Variant = 0) -> void: jv.coop.envoyer(i, "bazar", ["moi", k, v])
func fusee() -> void: if jv.auto == null and jv.piece == null: jv.j.vy = -24.0; jv.sons.jouer("boum", jv.j.position, -8.0); Effets.jouer("explosion", jv, jv.j.position, Vector3.UP, 0.4)

# ───── chaque image
func pas(dt: float) -> void:
	auto = jv.auto; _boum = maxf(0.0, _boum - dt); folies.pas(dt); if oui.is_empty() and cran.is_empty(): _il_pleut(false); return
	var dehors := jv.piece == null and jv.detenu == null; _il_pleut(a("fric") and dehors)
	jv.j.vole = a("vole") and jv.etat == "pied" and dehors
	if not a("fige") or _h < 0.0: _h = jv.V.heure if a("fige") else -1.0
	else: jv.V.heure = _h
	if auto:
		if a("nitro"): auto.nmax = maxf(auto.nmax, 1.0); auto.nos = 1.0
		if a("solide") and (auto.etat < 1.0 or auto.pneus): auto.reparer()
		if a("arc"): _teinte = fposmod(_teinte + dt * 0.22, 1.0); _tc -= dt; if _tc <= 0: _tc = 0.1; auto.repeindre(Color.from_hsv(_teinte, 0.82, 0.85), false)
	if not dehors: return
	_tg -= dt
	if _tg <= 0.0:
		_tg = 0.4; var s := Vector3.ONE * float(TAILLES[c("gens")]); for q in jv.vie.gens: q.n.scale = s
		if a("colere"): for q in jv.vie.gens: if jv.vie.dist(q.n.position) < 13.0 and q.terre <= 0 and q.get("rage", 0.0) <= 0 and not q.has("ronde"): q.fuit = 0.0; jv.bagarre.enrager(q)
	_t -= dt
	if a("sillage") and _t <= 0.0 and (jv.j.mv > 1.0 or auto): _t = 0.12; _billet(jv.ici() + Vector3(0, 1.0, 0))
	if a("autos"):
		_ta -= dt; if _ta <= 0.0: _ta = randf_range(1.1, 2.2); var an := randf() * TAU; var r := randf_range(6.0, 26.0); tomber(jv.ici() + Vector3(cos(an) * r, 0, sin(an) * r))
## une voiture tombe du ciel à cet endroit
func tomber(p: Vector3, haut := 26.0) -> Auto:
	p.y = Ville.sol(p.x, p.z) + haut; var z := _voiture(p); z.chassis().basculer(Vector3(randf_range(-2, 2), -14.0, randf_range(-2, 2)), 9.0); return z
func _voiture(p: Vector3) -> Auto:
	_mes = _mes.filter(func(q): return is_instance_valid(q) and q != jv.auto and q != jv.mienne)
	while _mes.size() >= 7: var v: Auto = _mes.pop_front(); jv.laissees.erase(v); Auto.pousses.erase(v); v.queue_free()
	var z := Auto.new(["twingo2", "twingo", "clio", "208", "model3", "golf", "duster"].filter(func(m): return Auto.CAT.has(m)).pick_random(), Color(Auto.TEINTES.pick_random())); jv.add_child(z); z.poser(p, randf() * TAU); z.position.y = p.y; z.y = p.y; z.volee = true; jv.laissees.append(z); _mes.append(z)
	if not z in Auto.pousses: Auto.pousses.append(z)
	return z
## ce que fait une balle en plus (armes_ville.gd)
func balle(depart: Vector3, d: Vector3, p: Vector3) -> void:
	if a("canon") and _boum <= 0.0 and depart.distance_to(p) < 6.0: _boum = 0.25; jv.dire("Trop près du mur pour sortir une voiture", "bad"); return
	if a("canon") and _boum <= 0.0: _boum = 0.25; var z := _voiture(depart + d * 3.2); z.chassis().basculer(d * 30.0 + Vector3.UP * 3.0, 8.0); jv.sons.jouer("boum", depart, -10.0); return
	if a("explose") and _boum <= 0.0: _boum = 0.12; boum(p)
	if a("poing"): pousser(p, 2.6, d, 13.0)
func boum(p: Vector3) -> void:
	var inv := Triche.invincible; Triche.invincible = true; jv.fourgon.boum_vu(p + Vector3.UP * 0.5); Triche.invincible = inv; jv.coop.dit("boum", [p]); pousser(p, 6.5, Vector3.ZERO, 12.0)
	for q in jv.vie.circ.duplicate(): if q.a.position.distance_to(p) < 7.0 and not q.a.vol: jv.vie.circ.erase(q); jv.laissees.append(q.a)
	for k in jv.vie.garees.keys(): var g = jv.vie.garees[k]; if is_instance_valid(g) and g.position.distance_to(p) < 7.0: jv.vie.garees.erase(k); jv.vie.parties[k] = true; jv.laissees.append(g)
	for z in jv.laissees: if is_instance_valid(z) and z != jv.auto and z.position.distance_to(p) < 7.0: _souffler(z, p)
	if not Triche.paix and folies.k == "": jv.vie.chercher(2)
func _souffler(z: Auto, p: Vector3) -> void:
	var d: Vector3 = z.position - p; d.y = 0; d = d.normalized() if d.length() > 0.1 else Vector3.RIGHT
	if z.est_moto(): z.culbuter(Vector2(d.x, d.z) * 9.0, 14.0)
	else: z.chassis().basculer(d * 7.0 + Vector3.UP * 7.5, 11.0)
	if not z in Auto.pousses: Auto.pousses.append(z)
## les gens autour sont soufflés
func pousser(p: Vector3, r: float, d: Vector3, f: float) -> void:
	for q in jv.vie.gens:
		if q.has("jet") or q.terre > 0 or q.n.position.distance_to(p) > r: continue
		var e: Vector3 = d if d != Vector3.ZERO else q.n.position - p; e.y = 0; e = e.normalized() if e.length() > 0.05 else Vector3.BACK; jv.vie._projeter(q, Vector2(e.x, e.z) * f, f)
func sauter() -> bool:      # Espace : à pied ou au volant
	if jv.etat == "pied" and (a("saut") or a("lune")) and jv.piece == null and not jv.j.vole:
		if jv.j.au_sol(): jv.j.vy = -(8.6 if a("saut") else 4.2); jv.sons.jouer("sac", null, -10.0)
		return true
	if jv.etat == "auto" and a("bond") and auto and not auto.est_moto() and not auto.vol and not auto.culbute():
		if not auto.chassis().en_l_air(): auto.chassis().vy = 7.5; jv.sons.jouer("sac", auto.position)
		return true
	return false
# ───── les billets
static var _bm: Mesh
static func mesh_billet() -> Mesh:
	if _bm == null:
		var m := QuadMesh.new(); m.size = Vector2(0.17, 0.088); var s := StandardMaterial3D.new(); var g := Image.create(64, 32, true, Image.FORMAT_RGB8); g.fill(Color("b9d3bb"))
		for y in 32: for x in 64: var b := x < 2 or y < 2 or x > 61 or y > 29; var o := Vector2(x - 44, y - 16).length() < 9.0; var r := x > 7 and x < 25 and y > 6 and y < 13; if b or o or r or (y > 18 and y < 26 and x > 7 and x < 30 and y % 3 == 0): g.set_pixel(x, y, Color("5f8f6c") if not o else Color("7fae86"))
		g.generate_mipmaps(); s.albedo_texture = ImageTexture.create_from_image(g); s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.roughness = 0.9; m.material = s; _bm = m
	return _bm
func _il_pleut(o: bool) -> void:
	if o and _pluie == null:
		_pluie = GPUParticles3D.new(); _pluie.amount = 420; _pluie.lifetime = 7.0; _pluie.preprocess = 4.0; _pluie.local_coords = false; _pluie.draw_pass_1 = mesh_billet(); _pluie.visibility_aabb = AABB(Vector3(-25, -20, -25), Vector3(50, 40, 50)); var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(18, 1, 18); p.direction = Vector3.DOWN; p.spread = 25.0; p.initial_velocity_min = 1.4; p.initial_velocity_max = 2.2; p.gravity = Vector3(0.15, -0.1, 0.1); p.particle_flag_rotate_y = false; p.angle_min = -180; p.angle_max = 180; p.angular_velocity_min = -160; p.angular_velocity_max = 160; p.turbulence_enabled = true; p.turbulence_noise_strength = 0.6; _pluie.process_material = p; add_child(_pluie)
	if _pluie == null: return
	_pluie.emitting = o; _pluie.visible = o
	if o:
		_pluie.position = jv.ici() + Vector3(0, 11, 0); _fr -= get_process_delta_time()
		if _fr <= 0.0: _fr = 1.0; Campagne.C.argent += 150.0
var _fr := 1.0
func _billet(p: Vector3) -> void:
	var m := MeshInstance3D.new(); m.mesh = mesh_billet(); jv.add_child(m); m.position = p + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4)); m.rotation = Vector3(randf() * TAU, randf() * TAU, 0); var s := Ville.sol(p.x, p.z) + 0.02
	var t := m.create_tween(); t.tween_property(m, "position:y", s, 1.3); t.parallel().tween_property(m, "rotation", Vector3(-PI / 2, m.rotation.y + 3.0, 0), 1.3); t.tween_interval(6.0); t.tween_callback(m.queue_free)
