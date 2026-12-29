class_name Bouscule extends Node3D
## Le mobilier de rue qu'une voiture envoie voler (moteur Jolt) : poubelles, bancs, bidons, pneus, bornes. L'image fixe est cachée, un vrai corps la remplace, et tout est remis en place quand on est loin.
## Que pour l'œil : chacun voit les siens, rien ne part sur le réseau. À pied, on peut aussi pousser du pied ce qui est déjà tombé.
const POIDS := {"corbeille": 22.0, "banc": 55.0, "barrel_03": 26.0, "old_tyre": 12.0, "fire_hydrant": 70.0, "lampadaire": 110.0, "feu": 75.0, "plastic_monobloc_chair_01": 3.0, "bistrot": 4.5, "side_table_tall_01": 7.0, "trashbag": 9.0, "cardboard_box_01": 3.5}   # kg
const DROIT := ["lampadaire", "feu"]       # plantés dans le trottoir : il faut de l'élan pour les arracher
const ARRACHE := 8.0                     # m/s
const CASE := 24.0
const MAX := 14                          # corps à la fois : les plus vieux se figent
const LOIN := 130.0                      # remis en place au-delà
const LAYER := 1 << 20
const SOL := 1 << 21
signal choc(p: Vector3, f: float, k: String)
var poteaux := {}; var lampes := {}; var mlampes: MultiMesh      # le mur d'un poteau, les lampes d'un feu : à enlever avec lui
var cases := {}                          # Vector2i -> [{k, m, i, T, r}]
var vifs := []                           # {o, r: RigidBody3D, s: StaticBody3D, t, fige}
static func _c(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CASE), floori(p.z / CASE))
func ajouter(k: String, m: MultiMesh, i: int, T: Transform3D) -> void:
	var c := _c(T.origin); if not cases.has(c): cases[c] = []
	cases[c].append({"k": k, "m": m, "i": i, "T": T, "r": null})
func autour(p: Vector3) -> Array:
	var c := _c(p); var L := []
	for x in range(-1, 2): for z in range(-1, 2): L.append_array(cases.get(c + Vector2i(x, z), []))
	return L
## chaque image au volant : ce que le nez, l'arrière ou le flanc touche
func heurter(a: Auto) -> void:
	var v := a.vit.length(); if v < 1.2 or a.vol and a.vol.h > 1.0: return
	var f := a.avant(); var T := a.t(); var d := Vector3(a.vit.x, 0, a.vit.y) * 0.03
	for o in autour(a.position):
		if o.r != null or o.k in DROIT and v < ARRACHE: continue
		var b: AABB = o.m.mesh.get_aabb(); var ray := (minf(b.size.x, b.size.z)) * 0.5 * (o.T as Transform3D).basis.get_scale().x
		var q: Vector3 = o.T.origin - a.position - d; if absf(q.y) > 1.8: continue
		var z := q.dot(f); var l := q.x * f.z - q.z * f.x; if absf(z) > T.z / 2 + ray or absf(l) > T.x / 2 + ray: continue
		if o.k in DROIT: _arracher(o, a, v); continue
		var kg: float = POIDS[o.k]; var cote := Vector3(f.z, 0, -f.x) * clampf(l / (T.x / 2), -1, 1); var e := Vector3(a.vit.x, 0, a.vit.y) * randf_range(0.85, 1.10) + cote * v * 0.28 + Vector3.UP * clampf(v * 0.24, 0.6, 6.0) * clampf(30.0 / kg, 0.5, 1.3)
		lancer(o, e * clampf(38.0 / kg, 0.55, 1.0), Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), randf_range(-1, 1)) * clampf(v * 0.55, 1.0, 9.0))
		a.vit *= 1.0 - clampf(kg / 900.0, 0.01, 0.08); if v > 6.0: a.cogner(o.T.origin + Vector3.UP * 0.5, minf(v * 0.24 * sqrt(kg / 40.0), 6.0))
		choc.emit(o.T.origin, v, o.k); if o.k == "fire_hydrant": _geyser(o.T.origin)
## un poteau cède à la base et tombe devant la voiture
func _arracher(o: Dictionary, a: Auto, v: float) -> void:
	var u := Vector3(a.vit.x, 0, a.vit.y) / v; var g := Vector2i(roundi(o.T.origin.x * 2.0), roundi(o.T.origin.z * 2.0)); if poteaux.has(g) and is_instance_valid(poteaux[g]): poteaux[g].disabled = true
	if lampes.has(g): for i in 3: var T := mlampes.get_instance_transform(lampes[g] + i); o["l%d" % i] = T; mlampes.set_instance_transform(lampes[g] + i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), T.origin))
	lancer(o, u * v * 0.55 + Vector3.UP * minf(1.8, v * 0.09), Vector3.UP.cross(u) * -clampf(v * 0.10, 0.8, 2.4)); a.vit *= 0.78; a.cogner(o.T.origin + Vector3.UP * 0.5, minf(3.0 + v * 0.32, 10.0)); choc.emit(o.T.origin, v, o.k)
	Effets.jouer("choc", self, o.T.origin + Vector3.UP * 2.4, Vector3.UP, 1.0)
## à pied : une chaise, un sac, un carton qu'on bouscule en courant ; ou une balle qui les touche
func pied(p: Vector3, v: Vector3) -> void:
	if v.length() < 2.6: return
	for o in autour(p):
		if o.r != null or POIDS[o.k] > 12.0: continue
		var q: Vector3 = o.T.origin - p; if absf(q.y) > 1.0 or Vector2(q.x, q.z).length() > 0.52 or q.dot(v) < 0.0: continue
		lancer(o, v * clampf(3.4 / POIDS[o.k], 0.3, 0.9) + Vector3.UP * 0.7, Vector3.UP.cross(v.normalized()) * 2.2); choc.emit(o.T.origin, v.length(), o.k)
func balle(a: Vector3, d: Vector3, l: float, f := 1.0) -> void:
	for q in vifs: if not q.fige and is_instance_valid(q.r): var x: Vector3 = q.r.global_position - a; var z := x.dot(d); if z > 0 and z < l and (x - d * z).length() < 0.4: q.r.apply_impulse(d * 7.0 * f, d * -0.1)
	var vus := {}; var pas := 0.0
	while pas < minf(l, 60.0) + CASE:
		var c := _c(a + d * minf(pas, l)); pas += CASE * 0.5; if vus.has(c): continue
		vus[c] = true
		for o in cases.get(c, []).duplicate():
			if o.r != null or o.k in DROIT or POIDS[o.k] > 40.0: continue
			var b: AABB = o.m.mesh.get_aabb(); var m: Vector3 = o.T * b.get_center() - a; var z := m.dot(d); if z < 0.4 or z > l + 0.3: continue
			var e := m - d * z; if Vector2(e.x, e.z).length() < 0.30 and absf(e.y) < b.size.y * 0.5: var kg: float = POIDS[o.k]; lancer(o, d * 9.0 * f / kg + Vector3.UP * minf(1.5, 5.0 / kg), Vector3.UP.cross(d) * clampf(14.0 / kg, 0.4, 4.0))
func lancer(o: Dictionary, e: Vector3, w: Vector3) -> RigidBody3D:
	var T: Transform3D = o.T; o.m.set_instance_transform(o.i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), T.origin - Vector3.UP * 2.0))
	var ech := T.basis.get_scale().x; var b: AABB = o.m.mesh.get_aabb(); var c := b.get_center() * ech; var r := RigidBody3D.new(); r.mass = POIDS[o.k]; r.collision_layer = LAYER; r.collision_mask = 1 | 16 | 32 | LAYER | SOL; r.continuous_cd = e.length() > 12.0
	var ma := PhysicsMaterial.new(); ma.friction = 0.7; ma.bounce = 0.18; r.physics_material_override = ma; r.angular_damp = 0.5; r.linear_damp = 0.05
	var s := CollisionShape3D.new()
	if o.k in ["corbeille", "barrel_03", "fire_hydrant", "old_tyre", "lampadaire", "feu", "side_table_tall_01"]: var y := CylinderShape3D.new(); y.radius = maxf(0.05, minf(b.size.x, b.size.z) * 0.5 * ech); y.height = maxf(0.08, b.size.y * ech); s.shape = y
	else: var x := BoxShape3D.new(); x.size = (b.size * ech).max(Vector3.ONE * 0.05); s.shape = x
	r.add_child(s); var m := MeshInstance3D.new(); m.mesh = o.m.mesh; m.scale = Vector3.ONE * ech; m.position = -c; r.add_child(m); add_child(r)
	var B := T.basis.orthonormalized(); r.global_transform = Transform3D(B, T.origin + B * c + Vector3.UP * 0.05); r.linear_velocity = e; r.angular_velocity = w
	var sol := StaticBody3D.new(); sol.collision_layer = SOL; sol.collision_mask = 0; var fs := CollisionShape3D.new(); var fb := BoxShape3D.new(); fb.size = Vector3(3.2, 1.0, 3.2) if not o.k in DROIT else Vector3(9.0, 1.0, 9.0); fs.shape = fb; fs.position.y = -0.5; sol.add_child(fs); add_child(sol); sol.global_position = Vector3(T.origin.x, Ville.sol(T.origin.x, T.origin.z), T.origin.z)
	o.r = r; vifs.append({"o": o, "r": r, "s": sol, "t": 0.0, "fige": false})
	var n := 0
	for q in vifs: if not q.fige: n += 1
	if n > MAX: for q in vifs: if not q.fige: _figer(q); break
	return r
## une borne arrachée : l'eau jaillit une demi-minute
func _geyser(p: Vector3) -> void:
	var n := Node3D.new(); add_child(n); n.global_position = p; var m := Effets.boucle("geyser", n); if m == null: n.queue_free(); return
	var s := AudioStreamPlayer3D.new(); s.stream = load("res://assets/sons/eau.ogg"); s.bus = "Sons" if AudioServer.get_bus_index("Sons") >= 0 else "Master"; s.unit_size = 7.0; s.max_distance = 60.0; s.finished.connect(s.play); n.add_child(s); s.play()
	get_tree().create_timer(26.0).timeout.connect(func(): if is_instance_valid(n): Effets.finir(m); s.stop())
	get_tree().create_timer(31.0).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
func _figer(q: Dictionary) -> void: q.fige = true; q.r.freeze = true; q.s.queue_free(); q.s = null
func _ranger(q: Dictionary) -> void:
	var g := Vector2i(roundi(q.o.T.origin.x * 2.0), roundi(q.o.T.origin.z * 2.0)); if q.o.k in DROIT and poteaux.has(g): poteaux[g].disabled = false
	if q.o.has("l0"): for i in 3: mlampes.set_instance_transform(lampes[g] + i, q.o["l%d" % i])
	q.o.m.set_instance_transform(q.o.i, q.o.T); q.o.r = null; q.r.queue_free(); if q.s: q.s.queue_free()
func _physics_process(dt: float) -> void:
	if vifs.is_empty(): return
	var c := get_viewport().get_camera_3d(); var p := c.global_position if c else Vector3.ZERO
	for q in vifs.duplicate():
		q.t += dt; var x: Vector3 = q.r.global_position
		if x.distance_to(p) > LOIN and p.distance_to(q.o.T.origin) > LOIN: _ranger(q); vifs.erase(q); continue
		if q.fige: continue
		var h := Ville.sol(x.x, x.z); q.s.global_position = Vector3(x.x, h, x.z)
		if x.y < h - 0.6: q.r.global_position.y = h + 0.6; q.r.linear_velocity.y = 0.0   # jamais sous la rue
		if q.t > 1.5 and q.r.linear_velocity.length() < 0.05 and q.r.angular_velocity.length() < 0.1 or q.t > 25.0: _figer(q)
