class_name Corps extends Node3D
## Un corps qui tombe pour de vrai (moteur Jolt) : onze morceaux tenus par des articulations. Que pour l'œil : les règles restent dans vie.gd, coups.gd…
## Perso.vivre s'en sert tout seul dès que quelqu'un passe de debout à « lie » ; au-delà de MAX corps à la fois, l'ancienne chute simple prend la place.
const MAX := 6
const LAYER := 256                       # les morceaux ; chacun a son propre sol (512, 1024…)
const CALME := 0.45                      # secondes sans bouger avant de figer
const LONG := 6.0                        # figé de toute façon après ce temps
## nom : [os, os du bout, rayon, masse, parent, articulation (0 : souple, 1 : genou, 2 : coude), ouverture, rallonge]
const M := {
	"bassin": ["Pelvis", "Spine1", 0.125, 13.0, "", 0, 0.0, 0.0], "torse": ["Spine1", "Neck", 0.135, 27.0, "bassin", 0, 0.45, 0.0], "tete": ["Head", "", 0.095, 5.0, "torse", 0, 0.60, 0.0],
	"brasL": ["L UpperArm", "L Forearm", 0.048, 2.4, "torse", 0, 1.45, 0.0], "avantL": ["L Forearm", "L Hand", 0.040, 1.8, "brasL", 2, 2.3, 0.12],
	"brasR": ["R UpperArm", "R Forearm", 0.048, 2.4, "torse", 0, 1.45, 0.0], "avantR": ["R Forearm", "R Hand", 0.040, 1.8, "brasR", 2, 2.3, 0.12],
	"cuisseL": ["L Thigh", "L Calf", 0.075, 9.0, "bassin", 0, 0.95, 0.0], "molletL": ["L Calf", "L Foot", 0.055, 4.8, "cuisseL", 1, 2.2, 0.04],
	"cuisseR": ["R Thigh", "R Calf", 0.075, 9.0, "bassin", 0, 0.95, 0.0], "molletR": ["R Calf", "R Foot", 0.055, 4.8, "cuisseR", 1, 2.2, 0.04]}
static var pris := {}                    # place occupée → Corps
var place := -1
var p: Node3D                            # le Perso
var sq: Skeleton3D
var B := {}                              # nom → [RigidBody3D, os, écart entre le morceau et l'os]
var sol: StaticBody3D
var age := 0.0
var calme := 0.0
var pose := false                        # ne bouge plus : les morceaux sont rangés, la position reste
var libre := false                       # projeté par une voiture : c'est le corps qui décide où il finit
static func de(q: Node3D, elan: Vector3, vire := 0.0) -> Corps:
	var i := 0
	while i < MAX and pris.has(i) and is_instance_valid(pris[i]): i += 1
	if i >= MAX: return null
	var c := Corps.new(); c.place = i; pris[i] = c; c.p = q; c.sq = q.sq; c.top_level = true; q.add_child(c); c.global_transform = Transform3D.IDENTITY; c._naitre(elan, vire); return c
func _exit_tree() -> void: _rendre()
func _rendre() -> void: if pris.get(place) == self: pris.erase(place)
func _os(n: String) -> Transform3D: return sq.global_transform * sq.get_bone_global_pose(sq.find_bone("Bip01 " + n))
func _naitre(elan: Vector3, vire: float) -> void:
	var bit := 512 << place; sol = StaticBody3D.new(); sol.collision_layer = bit; sol.collision_mask = 0; var fs := CollisionShape3D.new(); var fb := BoxShape3D.new(); fb.size = Vector3(60, 2, 60); fs.shape = fb; fs.position.y = -1.0; sol.add_child(fs); add_child(sol); _plancher(p.global_position, p.global_position)
	var ma := PhysicsMaterial.new(); ma.friction = 0.75; ma.bounce = 0.04; sol.physics_material_override = ma
	var pivot := p.global_position + Vector3.UP * 0.9; var droite := p.global_basis.x.normalized()
	for k in M:
		var d: Array = M[k]; var o := _os(d[0]); var a := o.origin; var z := _os(d[1]).origin if d[1] else a + p.global_basis.y * 0.17; var dir := (z - a); var l := maxf(0.05, dir.length()); dir = dir.normalized() if dir.length() > 1e-5 else p.global_basis.y.normalized();   # un membre perdu (mutile.gd) ne mesure presque rien
		l += float(d[7])
		var r := RigidBody3D.new(); r.mass = d[3]; r.collision_layer = LAYER; r.collision_mask = 1 | bit; r.physics_material_override = ma; r.linear_damp = 0.12; r.angular_damp = 1.6; r.continuous_cd = elan.length() > 9.0; r.can_sleep = false
		var s := CollisionShape3D.new(); var c := CapsuleShape3D.new(); c.radius = d[2]; c.height = maxf(l, float(d[2]) * 2.05); s.shape = c; r.add_child(s); add_child(r)
		var x := dir.cross(p.global_basis.z).normalized(); if x.length() < 0.5: x = droite
		r.global_transform = Transform3D(Basis(x, dir, x.cross(dir)), a + dir * l / 2); B[k] = [r, sq.find_bone("Bip01 " + String(d[0])), r.global_transform.affine_inverse() * o]
		r.linear_velocity = elan + Vector3.UP.cross(r.global_position - pivot) * vire + elan.cross(Vector3.DOWN).cross(r.global_position - pivot) * -0.32
		if d[4]: _lier(B[d[4]][0], r, a, dir, _os(M[d[4]][0]).origin, d, droite)
func _lier(a: RigidBody3D, b: RigidBody3D, ou: Vector3, dir: Vector3, haut: Vector3, d: Array, droite: Vector3) -> void:
	var j: Joint3D
	if d[5]:   # genou, coude : une charnière, dans un seul sens
		var h := HingeJoint3D.new(); var ax := droite * (1.0 if d[5] == 1 else -1.0); var pli := (ou - haut).normalized().angle_to(dir); var y := (dir - ax * dir.dot(ax)).normalized(); h.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
		h.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, -minf(pli, 2.0)); h.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, maxf(0.1, float(d[6]) - pli)); j = h; add_child(j); j.global_transform = Transform3D(Basis(y.cross(ax), y, ax), ou)
	else:
		var c := ConeTwistJoint3D.new(); c.swing_span = d[6]; c.twist_span = 0.5; j = c; add_child(j); var z := dir.cross(p.global_basis.z).normalized(); j.global_transform = Transform3D(Basis(dir, z.cross(dir), z), ou)
	j.exclude_nodes_from_collision = true; j.node_a = j.get_path_to(a); j.node_b = j.get_path_to(b)
func bassin() -> Vector3: return B.bassin[0].global_position if not pose else _os("Pelvis").origin
## la hauteur du vrai sol à cet endroit (la ville est en pente) ; sur un lit, une estrade ou dans un casse : le niveau des pieds
var _plat := false
func _haut(x: float, y: float, z: float) -> float: return y if _plat or not Perso.terrain.is_valid() else float(Perso.terrain.call(x, y, z))
## le sol du corps : penché comme la rue, juste sous le bassin. e : la place du jeu, c : où est le corps
func _plancher(e: Vector3, c: Vector3) -> void:
	_plat = false; _plat = absf(_haut(e.x, e.y, e.z) - e.y) > 0.35; var h := _haut(c.x, e.y, c.z); var r := 0.5; var dx := (_haut(c.x + r, e.y, c.z) - _haut(c.x - r, e.y, c.z)) / (2 * r); var dz := (_haut(c.x, e.y, c.z + r) - _haut(c.x, e.y, c.z - r)) / (2 * r)
	var n := Vector3(-clampf(dx, -0.9, 0.9), 1, -clampf(dz, -0.9, 0.9)).normalized(); var x := Vector3(n.y, -n.x, 0).normalized(); sol.global_transform = Transform3D(Basis(x, n, x.cross(n)), Vector3(c.x, h, c.z))
## filet de sécurité : un morceau passé sous le sol (voiture qui repasse, trottoir, image longue) remonte avec tout le corps
func _remonter(e: Vector3) -> void:
	var m := 0.0; for k in B: var o: Vector3 = B[k][0].global_position; m = maxf(m, _haut(o.x, e.y, o.z) + float(M[k][2]) * 0.4 - o.y)
	if m < 0.06: return
	for k in B: var r: RigidBody3D = B[k][0]; r.global_position.y += m; r.linear_velocity.y = maxf(0.0, r.linear_velocity.y)
## chaque image : le sol suit, les os suivent les morceaux
func suivre(e: Vector3, dt: float) -> void:
	if pose: return
	age += dt; _plancher(e, bassin()); _remonter(e)
	if age > 0.35: for k in B: B[k][0].collision_mask |= 16   # une voiture qui repasse le pousse
	var v := 0.0
	for k in B: v = maxf(v, B[k][0].linear_velocity.length())
	if not libre:   # la place du jeu et celle du corps ne s'éloignent pas : on fouille là où il est couché
		var h := Vector3(e.x - bassin().x, 0, e.z - bassin().z); if h.length() > 0.7: for k in B: B[k][0].linear_velocity += h * dt * 14.0
	calme = calme + dt if v < 0.16 else 0.0; _os_suivent()
	if age > 0.6 and calme > CALME or age > LONG: figer()
func _os_suivent() -> void:
	var inv := sq.global_transform.affine_inverse()
	for k in B:
		var q: Array = B[k]; var g: Transform3D = inv * (q[0] as RigidBody3D).global_transform * q[2]; var pa := sq.get_bone_parent(q[1]); var l := (sq.get_bone_global_pose(pa).affine_inverse() if pa >= 0 else Transform3D.IDENTITY) * g
		sq.set_bone_pose_rotation(q[1], l.basis.get_rotation_quaternion()); if k == "bassin": sq.set_bone_pose_position(q[1], l.origin)
func figer() -> void:
	if pose: return
	_os_suivent(); pose = true; _rendre(); for n in get_children(): n.queue_free()
