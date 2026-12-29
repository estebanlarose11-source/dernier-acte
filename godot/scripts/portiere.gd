class_name Portiere extends Node3D
## Tirer depuis une voiture : on se penche par la fenêtre. Au volant, une arme de poing seulement ; à côté d'un ami, n'importe laquelle.
## Aussi : la police et les bandes qui tirent en roulant, et ce que les balles font aux voitures (pneus dans Auto, dégâts dans Vie.percer).
const CROISE := 1.4            # au volant, tirer du côté du passager est moins précis
const VOLANT := 1.3            # tirer en conduisant aussi
const BALLE := 0.020           # ce qu'une balle de la police prend à ta voiture (1 = neuve)
var jv: JeuVille
var sortie := false
var arme := "p38"
var vise := false
var yaw := 0.0                 # où l'on regarde, dans le monde
var pitch := 0.0
var cote := 1.0                # 1 : fenêtre gauche, -1 : droite
var recul := 0.0
var recharge := -1.0           # secondes avant la fin, -1 : prête
var gachette := false          # le robot des essais
var vise_ := false
var _t := 0.0
var _appui := false
var _calme := 9.0              # depuis combien de temps la souris ne bouge plus
var _cap := 0.0
var _d := 5.0
var _regard := 0.0
var _alarme := 0.0
var _fum := 0.0
var _mort := false
func _init(v: JeuVille) -> void: jv = v; name = "Portiere"
func auto() -> Auto: return jv.auto if jv.auto else (jv.coop.auto_de(jv.passe) if jv.passe >= 0 else null)
func possible() -> bool: return (auto() == null or not auto().est_moto() and auto().vol.is_empty()) and jv.piece == null and jv.detenu == null and jv.etat in ["auto", "passager", "menu"] and auto() != null
func liste() -> Array: return jv.armes.liste().filter(func(a): return jv.auto == null or a in Campagne.POCHE)
func reste() -> Array: return jv.armes.reste(arme)
func chiffres() -> Dictionary: return Donnees.arme(arme)

func prendre(i: int) -> void:
	var L := liste(); if not possible(): return
	if i >= L.size(): if jv.auto and i < jv.armes.liste().size(): jv.dire("Au volant, seulement une arme de poing", "bad")
	if i < 0 or i >= L.size(): return
	if sortie and arme == L[i]: ranger(); return
	var a := auto(); arme = L[i]; recharge = -1.0; jv.sons.jouer("meca")
	if sortie: return
	var f := -jv.camA.global_basis.z; yaw = atan2(f.x, f.z); pitch = -0.03; _cap = a.cap; _d = a.t().z; _calme = 9.0; _regard = 0.0; sortie = true; jv.act = null
	if not jv.V.vu.has("portiere"): jv.V.vu.portiere = 1; jv.hud.conseil("Souris : viser. Clic gauche : tirer. Clic droit : bien viser. R : recharger. Deux pneus crevés, et une voiture s’arrête.", 10.0)
func roue(d: int) -> void: var L := liste(); if sortie and L.size() > 1: prendre(posmod(L.find(arme) + d, L.size()))
func ranger() -> void:
	if not sortie: return
	sortie = false; vise = false; recharge = -1.0; recul = 0.0; jv.vie.arme = false; rentrer(jv.j.corps); jv.j.corps.visible = jv.etat == "pied"; jv.j.arme = ""; var a := auto()
	if a: jv.camL = wrapf(yaw - a.cap, -PI, PI); jv.camP = 0.16; jv._rot = 0.0
func recharger() -> void:
	var m := reste(); var A := chiffres(); if not sortie or recharge >= 0 or m[0] >= int(A.mag) or m[1] <= 0: return
	recharge = A.rel * (1.35 if jv.auto else 1.0); jv.sons.jouer("meca")
func tourner(r: Vector2) -> void:
	var k: float = 0.0021 * Reglages.v.souris * (0.6 * Reglages.v.souris_vise if vise else 1.0); if Reglages.v.inverse: r.y = -r.y
	yaw = wrapf(yaw - r.x * k, -PI, PI); pitch = clampf(pitch - r.y * k, -0.6, 0.6); _calme = 0.0
func devant() -> Vector3: return Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))

func pas(dt: float) -> void:
	_t -= dt; _voitures(dt)
	if sortie and not possible(): ranger()
	if not sortie: return
	var a := auto(); var libre: bool = jv.etat != "menu"; var souris: bool = libre and not jv.robot and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	vise = libre and (vise_ or souris and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)); recul = maxf(0.0, recul - dt * 5.0); _calme += dt
	if not vise: yaw = wrapf(yaw + wrapf(a.cap - _cap, -PI, PI), -PI, PI)
	_cap = a.cap; if _calme > 3.0 and not vise and a.vit.length() > 4.0: yaw = lerp_angle(yaw, a.cap, 1 - exp(-dt * 1.6))
	if recharge >= 0:
		recharge -= dt
		if recharge < 0: var m := reste(); var n: int = mini(int(chiffres().mag) - m[0], m[1]); m[0] += n; m[1] -= n; jv.sons.jouer("meca")
	# la fenêtre : la sienne ; le conducteur tend le bras vers l'autre quand il vise à droite
	var rel := wrapf(yaw - a.cap, -PI, PI); var au_volant: bool = jv.auto != null
	if not au_volant: cote = -1.0
	elif rel < -0.45 and rel > -2.7: cote = -1.0
	elif rel > -0.3 or rel < -2.85: cote = 1.0
	var c: Perso = jv.j.corps; c.visible = not au_volant or cote > 0; jv.j.arme = arme
	if c.visible: c.armer(jv.armes, arme); percher(c, a, cote, 0, yaw, pitch, dt, arme)
	jv.vie.arme = true; _alarme -= dt; _regard += dt
	if _alarme <= 0:
		_alarme = 0.5; jv.vie.effrayer(a.position, 14.0); if randf() < 0.12: jv.causeur.crier("arme", a.position)
		if jv.vie.etoiles == 0 and _regard > 1.5 and jv.vie.patrouille(a.position, 32.0): jv.vie.chercher(1); jv.dire("Une patrouille a vu ton arme", "bad")
	var g: bool = libre and (gachette or souris and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or not jv.robot and Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER))
	if g and (chiffres().auto or not _appui): _feu(a)
	_appui = g
func ecart() -> float:
	var a := auto(); var k: float = chiffres().spr * (0.4 if vise else 1.0) * (1.0 + (a.vit.length() * 0.018 if a else 0.0) + recul * 0.2)
	return k * (VOLANT * (CROISE if cote < 0 else 1.0) if jv.auto else 1.0)
func bout(a: Auto) -> Vector3:
	var c: Perso = jv.j.corps; if c.visible and c.arme: return c.arme.global_position + devant() * 0.3
	return a.position + Basis(Vector3.UP, a.cap) * Vector3(cote * (a.t().x / 2 + 0.1), a.t().y * 0.72, 0.15)
func _feu(a: Auto) -> void:
	if _t > 0 or recharge >= 0: return
	var A := chiffres(); var m := reste(); var S := jv.sons
	if m[0] <= 0:
		if not _appui: S.jouer("vide"); recharger()
		return
	_t = 60.0 / A.rpm; m[0] -= int(not Triche.balles); var d := devant(); var o: Vector3 = jv.camA.global_position + d * _d; var x := Vector3(-d.z, 0, d.x).normalized(); var y := x.cross(d); var e := ecart(); var bo := bout(a); var vus := []; var T := jv.armes; T.touche_ = 0.0
	for i in int(A.pel):
		var an := randf() * TAU; var r := sqrt(randf()) * e; var z := (d + x * cos(an) * r + y * sin(an) * r).normalized(); var q := jv.vie.tirer(o, z, A.dmg, a); var p: Vector3 = o + z * float(q.t)
		if i < 4: T.trace(bo, p); vus.append(p)
		if q.qui: T.touche_ = 1.0; T.tete = q.tete; T._bouffee(p, 3, 0.16, 0.4)
		elif q.n != Vector3.ZERO: T._impact(p, q.n, q.tole); if q.tole: T.touche_ = 1.0; T.tete = false
		if i < 2 and not q.qui: S.jouer("impact", p)
	jv.coop.dit("tir", [arme, bo, vus]); if T.touche_ >= 1.0: S.jouer("touche", null, 3 if T.tete else 0)
	T._eclat(bo, d); S.jouer("tir_" + arme); recul = minf(recul + (1.0 if A.pel == 1 else 2.4), 3.4); pitch = clampf(pitch + A.rec * (0.5 if vise else 0.8), -0.6, 0.6); yaw += randf_range(-0.4, 0.4) * A.rec
	jv.vie.coup_de_feu(a.position, int(A.bruit))

## la caméra, derrière l'épaule, au-dessus du toit
func camera(dt: float, a: Auto) -> void:
	var cam: Camera3D = jv.camA; var d := devant(); var r := Vector3(-cos(yaw), 0, sin(yaw)); _d = lerpf(_d, a.t().z * 0.45 + 1.1 if vise else a.t().z * 0.8 + 1.5, 1 - exp(-dt * 9)); var c := a.position + Vector3.UP * (a.t().y + 0.45) + r * (0.35 if vise else 0.55)
	var z := c - d * _d; var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, z, 1)); if not m.is_empty(): z = c.lerp(m.position, 0.9)
	z.y = maxf(z.y, Ville.sol(z.x, z.z) + 0.3); cam.global_position = z; cam.look_at(z + d); cam.fov = lerpf(cam.fov, 46.0 if vise else 68.0, 1 - exp(-dt * 10))

## un personnage penché par une fenêtre ; rang 0 devant, 1 derrière
static func percher(n: Perso, a: Auto, c: float, rang: int, y: float, p: float, dt: float, k: String) -> void:
	for s in ["LThigh", "RThigh"]: n.sq.set_bone_pose_scale(n.os[s], Vector3.ONE * 0.01)   # les jambes restent dans la voiture
	var B := Basis(Vector3.UP, a.cap); var t := a.t(); var h := a.position + B * Vector3(c * (t.x / 2 - 0.10), t.y * 0.60, 0.05 - 0.85 * rang); n.vivre({"x": h.x, "y": h.y, "z": h.z, "yaw": y, "an": "aim", "mv": 0.0, "arme": k, "pit": p}, dt, false)
	var b := Basis(a.avant(), -c * 0.30) * Basis(Vector3.UP, y); n.transform = Transform3D(b, h - b * Vector3(0, 0.92, 0))
static func rentrer(n: Perso) -> void: for s in ["LThigh", "RThigh"]: n.sq.set_bone_pose_scale(n.os[s], Vector3.ONE)

# ───── ceux d'en face
## f : une voiture de police ou d'une bande ; sa balle part vers ta voiture
func tire_sur_toi(f: Dictionary, ok: bool) -> void:
	var au := jv.auto; if au == null: return
	var a: Auto = f.a; var d := au.position - a.position; f.penche = 3.0; f.vers = 1.0 if wrapf(atan2(d.x, d.z) - a.cap, -PI, PI) >= 0 else -1.0
	encaisser(a.position + Basis(Vector3.UP, a.cap) * Vector3(f.vers * (a.t().x / 2 + 0.35), a.t().y * 0.8, 0.5) + d.normalized() * 0.5, ok, "xd")
func encaisser(o: Vector3, ok: bool, k := "xd", prend := BALLE) -> void:
	var au := jv.auto; if au == null: return
	var p := au.position + Vector3(randf_range(-0.7, 0.7), randf_range(0.5, 1.1), randf_range(-0.7, 0.7)) if ok else au.position + Vector3(randf_range(-2.5, 2.5), randf_range(1.6, 2.6), randf_range(-2.5, 2.5)); if not ok: p = o + (p - o) * 1.7
	jv.armes._eclat(o, p - o); jv.armes.trace(o, p); jv.sons.jouer("tir_" + k, o); jv.coop.dit("tir", [k, o, [p]]); if not ok: return
	au.etat = maxf(0.0, au.etat - prend); jv.armes._impact(p, (o - p).normalized(), true); jv.sons.jouer("tole", au.position, -6.0); jv.hud.secousse = maxf(jv.hud.secousse, 0.25)
	if jv.vie.etoiles >= 4 and randf() < 0.07 and au.crever(2 + randi() % 2): jv.sons.jouer("boum", au.position, -12.0); jv.dire("Un pneu a éclaté", "bad")
	if randf() < 0.22: jv.blesser(5.0)
## fumée puis feu (Effekseer) sur le capot des six voitures abîmées les plus proches ; au-delà, les petites particules de _voitures
var _fx := {}
func _moteurs() -> void:
	if not Effets.la() or Engine.get_process_frames() % 12: return
	var L := []; for a in jv.laissees + [auto()] + (jv.vie.flics + jv.gangs.autos + jv.vie.circ).map(func(f): return f.a): if is_instance_valid(a) and a != null and a.is_inside_tree() and a.etat <= 0.24 and jv.vie.dist(a.position) < 90.0 and not a in L: L.append(a)
	L.sort_custom(func(x, y): return jv.vie.dist(x.position) < jv.vie.dist(y.position)); L = L.slice(0, 6)
	for a in _fx.keys(): if not is_instance_valid(a) or not a in L or _fx[a][0] != ("feu" if a.etat < 0.05 else "fumee"): Effets.finir(_fx[a][1]); _fx.erase(a)
	for a in L: if not a in _fx: var k := "feu" if a.etat < 0.05 else "fumee"; _fx[a] = [k, Effets.boucle(k, a, Vector3(0, a.t().y * 0.60, a.t().z * 0.34))]
## les tireurs penchés, la fumée et le feu des voitures abîmées
func _voitures(dt: float) -> void:
	for f in jv.vie.flics + jv.gangs.autos:
		if f.get("penche", 0.0) <= 0: continue
		f.penche -= dt; var n = f.get("tireur"); var a: Auto = f.a
		if f.penche <= 0 or jv.auto == null or f.get("hs", 0) + f.agents >= 2 or f.get("panne", false): f.penche = 0.0; f.erase("tireur"); if is_instance_valid(n): n.queue_free()
		if f.penche <= 0: continue
		if not is_instance_valid(n): var po: bool = a.modele == "police"; n = Mines.perso(a.get_instance_id() % Mines.AGENTS, true) if po else Perso.new(Bandes.GANGS[f.g].mods[1]); n.top_level = true; a.add_child(n); if po: Mines.habiller(n)
		if n.gk == "" and n.get_meta("mine", -1) < 0: n.equiper(null)
		if n.gk == "": n.armer(jv.armes, "xd"); f.tireur = n
		var d := jv.auto.position - a.position; percher(n, a, f.vers, 0, atan2(d.x, d.z), 0.0, dt, "xd")
	_moteurs()
	_fum -= dt; if _fum > 0: return
	_fum = 0.09; var L: Array = jv.laissees.duplicate(); L.append(auto()); for f in jv.vie.flics + jv.gangs.autos + jv.vie.circ: L.append(f.a)
	for a in L:
		if not is_instance_valid(a) or a == null or a.etat > 0.24 or a in _fx or jv.vie.dist(a.position) > 90.0: continue
		var p: Vector3 = a.position + Basis(Vector3.UP, a.cap) * Vector3(randf_range(-0.4, 0.4), a.t().y * 0.62, a.t().z * 0.36); var g := lerpf(0.05, 0.42, a.etat / 0.24); jv.armes.fumee.add(p, Vector3(a.vit.x * 0.3, 1.9, a.vit.y * 0.3), 1.7, 0.4, Color(g, g, g, lerpf(0.75, 0.35, a.etat / 0.24)), -0.2, 1.7)
		if a.etat < 0.05: for i in 5: jv.armes.feu.add(p + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)), Vector3(a.vit.x * 0.6, randf_range(0.9, 1.9), a.vit.y * 0.6), randf_range(0.25, 0.5), randf_range(0.3, 0.65), Color(6, randf_range(1.6, 3.0), 0.4))
	var m: bool = jv.auto != null and jv.auto.etat <= 0.03; if m and not _mort: jv.dire("Le moteur a rendu l’âme. Descends !", "bad")
	_mort = m
