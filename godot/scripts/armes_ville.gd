class_name ArmesVille extends Node3D
## Tes armes dans la rue : sortir, viser, tirer, recharger, ranger. Les mains et l'arme sont celles des braquages (Joueur, tenu en laisse ici) ;
## ce qui bouge et qui se touche est dans Vie (`tirer`). Dans une maison, en boîte, en voiture ou en prison, l'arme reste rangée.
var jv: JeuVille
var jr: Joueur                 # les mains et la caméra, quand une arme est sortie
var pl := {"x": 0.0, "y": 0.0, "z": 0.0, "yaw": 0.0, "mv": 0.0, "crouch": false, "arme": true, "down": 0.0, "sac": 0}
var sortie := false
var touche_ := 0.0             # la croix quand une balle touche
var tete := false
var tir_ := 0.0                # le robot des essais garde le doigt dessus
var gachette := false
var vise_ := false
var _t := 0.0                  # avant la balle suivante
var _appui := false
var _pose := 0.0               # l'arme reste en joue un instant après un tir
var _rt := -1.0
var _alarme := 0.0
var _regard := 0.0
var feu := Monde.Pool.new(160, true)
var fumee := Monde.Pool.new(90, false)
var eclair := OmniLight3D.new()
var traits_: Array = []
var it := 0
var marques: MultiMesh
var im := 0
static var objets := {}
const FICHIERS := ["res://assets/decor/armes.glb", "res://assets/decor/objets.glb", "res://assets/decor/juxta.glb"]

func _init(j: JeuVille) -> void: jv = j
func _ready() -> void:
	for f in FICHIERS: if objets.is_empty(): ResourceLoader.load_threaded_request(f)
	for a in liste(): ResourceLoader.load_threaded_request("res://assets/armes/%s.glb" % Joueur.VM[a].get("de", a))
	for q in [feu, fumee]: q.noeud.custom_aabb = AABB(Vector3(-4000, -100, -4000), Vector3(8000, 400, 8000)); add_child(q.noeud)
	eclair.light_color = Color(1, 0.78, 0.5); eclair.omni_range = 14; eclair.light_energy = 0; add_child(eclair)
	var tm := StandardMaterial3D.new(); tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tm.albedo_color = Color(6, 4, 1.8, 0.8); tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; var bm := BoxMesh.new(); bm.size = Vector3(0.014, 0.014, 1); bm.material = tm
	for i in 16: var m := MeshInstance3D.new(); m.mesh = bm; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); traits_.append([m, 0.0])
	var q := QuadMesh.new(); q.size = Vector2(0.09, 0.09); var a := StandardMaterial3D.new(); a.albedo_color = Color(0.03, 0.028, 0.025, 0.95); a.albedo_texture = Monde.point(); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.material = a
	marques = MultiMesh.new(); marques.transform_format = MultiMesh.TRANSFORM_3D; marques.mesh = q; marques.instance_count = 80; marques.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = marques; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = feu.noeud.custom_aabb; add_child(n)
	Donnees.mienne = {}; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)

## l'arme tenue par un personnage (même appel que le décor des braquages)
func objet(n: String) -> Node3D:
	if objets.is_empty():
		for f in FICHIERS:
			var r: PackedScene = ResourceLoader.load_threaded_get(f) if ResourceLoader.load_threaded_get_status(f) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE else load(f); var s := r.instantiate()
			for c in s.get_children(): if c is MeshInstance3D and (str(c.name).begins_with("arme_") or str(c.name) in ["capuche", "masque", "masque2"]): objets[str(c.name)] = (c as MeshInstance3D).mesh
			s.free()
	var o := Node3D.new(); var m := MeshInstance3D.new(); m.mesh = objets.get(n); m.layers = 2; o.add_child(m); return o

## on vient d'acheter ou de modifier une arme : tout reprendre
func neuves() -> void:
	ranger(); if jr: jr.queue_free(); jr = null
	Donnees.mienne = {}; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)
	for a in liste(): ResourceLoader.load_threaded_request("res://assets/armes/%s.glb" % Joueur.VM[a].get("de", a))
func liste() -> Array: var L: Array = Campagne.C.get("prises", []).duplicate(); L.append(Campagne.C.poche); return L   # la même chose que dans un braquage
func arme() -> String: return jr.arme if jr else str(Campagne.C.poche)
func chiffres() -> Dictionary: return Donnees.arme(arme())
func reste(k := "") -> Array:   # [dans le chargeur, en réserve] : gardé d'un jour à l'autre, plein en passant à la planque
	var M: Dictionary = jv.V.get_or_add("mun", {}); var a := k if k else arme(); var A := Donnees.arme(a); if not M.has(a): M[a] = [int(A.mag), int(A.res)]
	return M[a]
func permis() -> bool: return jv.piece == null and jv.auto == null and jv.detenu == null and jv.etat in ["pied", "menu"] and jv.j.terre <= 0
func vise() -> bool: return sortie and jr.vise
func prendre(i: int) -> void:
	var L := liste(); if i < 0 or i >= L.size(): return
	if not permis(): jv.dire("Pas ici", "bad"); return
	if sortie and jr.arme == L[i]: ranger(); return
	if jr == null:
		pl.x = jv.j.position.x; pl.y = jv.j.y; pl.z = jv.j.position.z; jr = Joueur.new(pl); jr.sorties = L; add_child(jr); jr.collision_mask = 0; jr.cam.far = 2600; jr.haut = jv.j.haut
	if jr.arme != L[i] or not sortie: jr.prendre(L[i])
	jr.mun[jr.arme] = reste(); sortie = true; _rt = -1; _regard = 0.0; jr.lacet = jv.j.lacet; jr.pitch = jv.j.pitch; jr._l0 = jr.lacet; jr._p0 = jr.pitch; _placer(0.0); jr.image(0.001, 0); jr.cam.make_current(); jv.sons.cam = jr.cam; jv.sons.jouer("meca"); jv.sons.jouer("zip")
	if not jv.V.vu.has("arme"): jv.V.vu.arme = 1; jv.hud.conseil("Clic gauche : tirer. Clic droit : viser. R : recharger. 1, 2, 3 : changer d’arme, la même touche la range. Une arme qui se voit fait fuir les gens et attire la police.", 12.0)
func roue(d: int) -> void: if sortie: var L := liste(); if L.size() > 1: prendre(posmod(L.find(jr.arme) + d, L.size()))
func ranger() -> void:
	if not sortie: return
	sortie = false; jr.vise = false; jr.ads = 0.0; jr.recharge = 0.0; _rt = -1; jr.cur.h.visible = false; jv.vie.arme = false; _pose = 0.0; jv.j.vise = false; jv.j.joue = false; jv.j.arme = ""
	if jv.auto == null: jv.j.cam.make_current(); jv.sons.cam = jv.j.cam
func recharger() -> void:
	if not sortie or not jr.recharger(): return
	jv.sons.jouer("meca"); _rt = Donnees.arme(jr.arme).rel * 0.92

## chaque image, après la marche
func pas(dt: float) -> void:
	touche_ = maxf(0, touche_ - dt * 4); _t -= dt; _pose = maxf(0, _pose - dt); tir_ = maxf(0, tir_ - dt)
	for q in traits_: if q[1] > 0: q[1] -= dt; q[0].visible = q[1] > 0
	eclair.light_energy *= exp(-dt * 34); feu.pas(dt); fumee.pas(dt)
	if sortie and not permis(): ranger()
	if not sortie: return
	var libre: bool = jv.etat == "pied"; var souris: bool = libre and not jv.robot and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	jr.vise = libre and (vise_ or souris and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or not jv.robot and Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4)
	var g = libre and (gachette or tir_ > 0 or souris and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or not jv.robot and Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.4); var a := chiffres()
	if g and (a.auto or not _appui): _feu()
	_appui = g
	if _rt >= 0:
		_rt -= dt; if _rt < 0 and jr.recharge > 0: jr.finir_recharge(); jv.sons.jouer("meca")
	jv.vie.arme = true; jv.j.vise = jr.vise; jv.j.joue = jr.vise or _pose > 0; jv.j.arme = jr.arme; _placer(dt); jr.image(dt, jv.hud.secousse * 0.6)
	# une arme à la main se remarque
	_regard += dt; _alarme -= dt
	if _alarme <= 0:
		_alarme = 0.5; jv.vie.effrayer(jv.j.position, 16.0 if jr.vise else 8.0); if randf() < 0.12: jv.causeur.crier("arme", jv.j.position)
		if _regard > 1.5 and jv.vie.etoiles == 0:
			if jv.vie.patrouille(jv.j.position, 32.0): jv.vie.chercher(1); jv.dire("Une patrouille a vu ton arme", "bad")
			elif _regard > 6.0 and jv.vie.temoin(jv.j.position, 14.0): _regard = 0.0; jv.vie.chercher(1); jv.dire("Quelqu’un a vu ton arme et a appelé la police", "bad")
func _placer(_dt: float) -> void:
	var j = jv.j; pl.x = j.position.x; pl.y = j.y; pl.z = j.position.z; pl.yaw = j.lacet; pl.mv = j.mv; pl.crouch = j.bas; jr.position = j.position; jr.y = j.y; jr.velocity = j.velocity; jr.vy = j.vy; jr.tiers = j.tiers
	jr.sway += Vector2(wrapf(j.lacet - jr.lacet, -PI, PI), j.pitch - jr.pitch) * 0.28; jr.lacet = j.lacet; jr.pitch = j.pitch; j.sens = (0.6 if jr.vise else 1.0) * (0.4 if jr.lunette() else 1.0)

func _feu() -> void:
	if _t > 0 or jr.recharge > 0 or jr.pret > 0.15: return
	var a := chiffres(); var m := reste(); jr.mun[jr.arme] = m
	if m[0] <= 0:
		if not _appui: jv.sons.jouer("vide"); recharger()
		return
	_t = 60.0 / a.rpm; m[0] -= int(not Triche.balles); jr.jouer("fire", 0.0); _pose = 1.2; var b := jr.cam.global_basis; var o := jr.cam.global_position; var bo := jr.bout()
	if jv.j.tiers: o += -b.z * (1.35 if jr.vise else 2.3); bo = jv.j.position + Vector3(0, 1.42 - (0.4 if jv.j.bas else 0.0), 0) + jv.j.avant() * 0.8 - b.x * -0.12
	var e: float = a.spr * Conso.calme() * (0.12 if jr.vise and a.pel == 1 else (0.75 if jr.vise else 1.0)) * (1 + jv.j.mv * 0.14 + jr.kick * 0.18) * (0.75 if jv.j.bas else 1.0)
	var vus := []   # les traits, pour les amis
	for i in int(a.pel):
		var an := randf() * TAU; var r := sqrt(randf()) * e; var d := (-b.z + b.x * cos(an) * r + b.y * sin(an) * r).normalized(); var q = jv.vie.tirer(o, d, a.dmg); var p: Vector3 = o + d * float(q.t)
		if i < 4: trace(bo, p); vus.append(p)
		if i == 0: jv.bazar.balle(bo, d, p)
		if q.qui: touche_ = 1.0; tete = tete and touche_ > 0 or q.tete; _bouffee(p, 3, 0.16, 0.4)
		elif q.n != Vector3.ZERO: _impact(p, q.n, q.tole); if i < 2: jv.sons.jouer("impact", p)
	jv.coop.dit("tir", [jr.arme, bo, vus])
	if touche_ >= 1.0: jv.sons.jouer("touche", null, 3 if tete else 0)
	else: tete = false
	_eclat(bo, -b.z); jv.sons.jouer("tir_" + jr.arme); if randf() < 0.5: jv.sons.jouer("douille")
	jr.kick = minf(jr.kick + (1.0 if a.pel == 1 else 2.4), 3.4); jv.j.pitch = clampf(jv.j.pitch + a.rec * Conso.calme() * (0.6 if jr.vise else 1.0), -1.3, 1.1); jv.j.lacet += randf_range(-0.4, 0.4) * a.rec
	jv.vie.coup_de_feu(jv.j.position, int(a.bruit))
## un agent tire : on voit et on entend d'où ça vient
func riposte(n: Perso, vers: Vector3, juste: bool) -> void:
	var f := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)); var p := n.position + Vector3.UP * 1.42 + f * 0.8; var z := vers + (Vector3.ZERO if juste else Vector3(randf_range(-0.9, 0.9), randf_range(-0.2, 0.9), randf_range(-0.9, 0.9))); _eclat(p, z - p); trace(p, z if juste else p + (z - p) * 1.6); jv.sons.jouer("tir_xd", p)
func _eclat(p: Vector3, d := Vector3.ZERO) -> void:
	eclair.position = p; eclair.light_energy = 6.0; if d != Vector3.ZERO and Effets.jouer("bouche", self, p, d): return
	feu.add(p, Vector3.ZERO, 0.05, 0.42, Color(5, 3, 1.2)); _bouffee(p, 1, 0.14, 0.18)
func _bouffee(p: Vector3, n: int, t: float, a: float) -> void: for i in n: fumee.add(p, Vector3(randf_range(-0.4, 0.4), randf_range(0.1, 0.7), randf_range(-0.4, 0.4)), randf_range(0.5, 1.1), t * 0.4, Color(0.5, 0.48, 0.46, a), -0.1, t * 2)
func _impact(p: Vector3, n: Vector3, tole: bool) -> void:
	var fx := Effets.jouer("impact_tole" if tole else "impact_mur", self, p + n * 0.02, n) != null
	for i in 0 if fx else (9 if tole else 4): feu.add(p, n * randf_range(0.6, 2.4) + Vector3(randf_range(-1.4, 1.4), randf_range(0, 1.8), randf_range(-1.4, 1.4)), randf_range(0.15, 0.5), randf_range(0.012, 0.03), Color(6, randf_range(2, 3.6), 0.6), 7)
	if not fx: _bouffee(p + n * 0.05, 2, 0.2, 0.25)
	if tole: return   # la voiture s'en irait sans la marque
	marques.set_instance_transform(im % 80, Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT), p + n * 0.008)); im += 1; marques.visible_instance_count = mini(80, im)
func trace(a: Vector3, b: Vector3) -> void:
	it = (it + 1) % 16; var l := a.distance_to(b); if l < 0.5: return
	var m: MeshInstance3D = traits_[it][0]; m.look_at_from_position((a + b) / 2, b, Vector3.UP if absf((b - a).normalized().y) < 0.99 else Vector3.RIGHT); m.scale = Vector3(1, 1, l); m.visible = true; traits_[it][1] = 0.06
