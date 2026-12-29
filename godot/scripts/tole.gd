class_name Tole extends RigidBody3D
## La casse des voitures : tôle enfoncée, vitres, feux, capot plié, pare-chocs qui tombent. L'image se déforme dans shaders/auto.gdshader.
## Règles : Auto.cogner() appelle Tole.choc ; l'état d'une voiture tient dans a.casse {b: [[x, y, z, creux]…], v: vitres, f: feux, p: pare-chocs, r: roues voilées}.
const MAX := 6             # endroits enfoncés à la fois
const CREUX := 0.40        # le plus profond, en mètres
const PERTE := 0.0034      # moteur perdu par m/s de choc (au-delà de 6)
const PLANCHER := 0.06     # un mur seul ne tue pas une voiture qui marchait encore : elle finit en boitant
const LONGTEMPS := 60.0    # un morceau reste par terre (secondes)
static var montre := Callable()          # jeu_ville : étincelles, éclats, bruit (auto, quoi, où, force)
static func neuf() -> Dictionary: return {"b": [], "v": 0, "f": 0, "p": 0, "r": 0}
static func intacte(c: Dictionary) -> bool: return c.b.is_empty() and c.v + c.f + c.p + c.r == 0
## ce qu'une sauvegarde ou un ami envoie, remis au propre
static func sain(x: Variant) -> Dictionary:
	var c := neuf(); if not x is Dictionary: return c
	if x.get("b") is Array:
		for q in x.b:
			if c.b.size() >= MAX or not q is Array or q.size() != 4 or not q.all(func(n): return (n is float or n is int) and is_finite(n)): continue
			c.b.append([clampf(q[0], -2, 2), clampf(q[1], 0, 3), clampf(q[2], -6, 6), clampf(q[3], 0, CREUX)])
	for k in [["v", 255], ["f", 15], ["p", 3], ["r", 15]]: if x.get(k[0]) is float or x.get(k[0]) is int: c[k[0]] = int(x[k[0]]) & k[1]
	return c
## de quel côté : 0 avant, 1 arrière, 2 gauche (+x), 3 droite
static func cote(p: Vector3, t: Vector3) -> int: return (2 if p.x > 0 else 3) if absf(p.x) / t.x > absf(p.z) / t.z else (0 if p.z > 0 else 1)
static func creux(c: Dictionary, t: Vector3, q: int) -> float:
	var m := 0.0; for b in c.b: if cote(Vector3(b[0], b[1], b[2]), t) == q: m = maxf(m, b[3])
	return m
## un choc de F m/s au point l (repère de la voiture). Rend la liste de ce qui vient de casser.
static func choc(a: Auto, l: Vector3, F: float) -> Array:
	var T := a.t(); var c: Dictionary = a.casse; var r := []; if F < 2.5: return r
	var q := cote(l, T); var p := Vector3(clampf(l.x, -T.x / 2, T.x / 2), clampf(l.y, T.y * 0.30, T.y * 0.50), clampf(l.z, -T.z / 2, T.z / 2))
	if q < 2: p.z = T.z * 0.5 * (1.0 if q == 0 else -1.0); p.x *= 0.7
	else: p.x = T.x * 0.46 * signf(p.x)
	var d := clampf((F - 2.0) * 0.0135, 0.02, 0.26) * (0.55 if a.modele in ["fourgon", "pompier"] else 1.0) * (0.75 if q > 1 else 1.0)
	var pres: Array = []; var e := 0.55
	for b in c.b:
		var x := p.distance_to(Vector3(b[0], b[1], b[2])); if x < e or c.b.size() >= MAX and pres.is_empty(): e = minf(e, x); pres = b
	if pres: pres[3] = minf(CREUX * (0.8 if q > 1 else 1.0), pres[3] + d * 0.6)
	else: c.b.append([p.x, p.y, p.z, d])
	var k := creux(c, T, q)
	# les feux du côté touché
	if q < 2 and F > 6.0:
		for s in 2:
			var bit := 1 << (s + q * 2); if c.f & bit == 0 and (F > 15.0 or (p.x > -0.15 if s == 0 else p.x < 0.15)): c.f |= bit; r.append("feu")
	# les vitres : fendues, puis en morceaux
	var v: int = c.v >> (q * 2) & 3; var w := v; if F > 10.0 and k > 0.14: w = maxi(w, 1)
	if F > 14.0 and k > 0.24: w = 2
	if w > v: c.v = c.v & ~(3 << (q * 2)) | w << (q * 2); r.append("vitre")
	# le pare-chocs s'arrache
	if q < 2 and c.p & (q + 1) == 0 and k > 0.20 and F > 9.0 and not a.modele in ["fourgon", "pompier", "voiturette"]: c.p |= q + 1; r.append("parechoc%d" % q)
	# une roue prend un coup : la voiture tire un peu
	if F > 13.0 and k > 0.18:
		var C: Array = Auto.MOD[a.modele].c; var i := 0; for n in C.size(): if Vector2(C[n].x - p.x, C[n].z - p.z).length() < Vector2(C[i].x - p.x, C[i].z - p.z).length(): i = n
		if c.r & 1 << i == 0 and Vector2(C[i].x - p.x, C[i].z - p.z).length() < 1.15: c.r |= 1 << i; r.append("roue")
	return r
static func montrer(a: Auto) -> void:
	if a.est_moto() or Engins.est(a.modele): return
	var c: Dictionary = a.casse; var m := a.caisse; var T := a.t()
	for i in MAX: var b: Array = c.b[i] if i < c.b.size() else [0.0, 0.0, 0.0, 0.0]; m.set_instance_shader_parameter("b%d" % i, Vector4(b[0], b[1], b[2], b[3]))
	m.set_instance_shader_parameter("casse", Vector4(c.v, c.f, creux(c, T, 0) / CREUX, c.p))
	for q in 2:   # derrière un pare-chocs tombé : la traverse et le radiateur
		var nom := "traverse%d" % q; var n := m.get_node_or_null(nom); var o: bool = c.p & (q + 1) != 0
		if o and n == null:
			n = Node3D.new(); n.name = nom; m.add_child(n); var s := 1.0 if q == 0 else -1.0
			for z in [[Vector3(T.x * 0.82, T.y * 0.22, 0.05), Vector3(0, T.y * 0.27, -0.10), Color(0.02, 0.02, 0.022), 0.9, 0.0], [Vector3(T.x * 0.76, 0.09, 0.05), Vector3(0, T.y * 0.30, -0.03), Color(0.34, 0.35, 0.37), 0.5, 0.8], [Vector3(T.x * 0.50, 0.03, 0.04), Vector3(0, T.y * 0.20, -0.03), Color(0.12, 0.12, 0.13), 0.6, 0.6]]:
				var h := MeshInstance3D.new(); var g := BoxMesh.new(); g.size = z[0]; var x := StandardMaterial3D.new(); x.albedo_color = z[2]; x.roughness = z[3]; x.metallic = z[4]; g.material = x; h.mesh = g; h.position = Vector3(z[1].x, z[1].y, z[1].z * s); h.visibility_range_end = 90.0; n.add_child(h)
		if n: n.visible = o; n.position.z = (T.z / 2 - 0.26 - creux(c, T, q) * 0.8) * (1.0 if q == 0 else -1.0)
	if a.extra: for n: MeshInstance3D in a.extra.find_children("*", "MeshInstance3D", true, false):   # les pièces de tuning partent avec
		var x := n.get_aabb().get_center() + n.position; var bas := x.y < T.y * 0.40 and absf(x.z) > T.z / 2 - 0.45; if bas: n.visible = c.p & (1 if x.z > 0 else 2) == 0
	if a._ph: a._ph.light_energy = 9.0 * [1.0, 0.5, 0.5, 0.0][c.f & 3]
## la remise en état : moteur et carrosserie (part du prix neuf)
static func abime(q: Dictionary) -> bool: return float(q.get("etat", 1.0)) < 0.97 or not intacte(sain(q.get("casse")))
static func frais(q: Dictionary) -> float:
	var c := sain(q.get("casse")); var x := (1.0 - float(q.get("etat", 1.0))) * 0.12; for b in c.b: x += 0.006 + 0.02 * float(b[3])
	for i in 8: x += 0.0015 * float(int(c.v) >> i & 1)
	for i in 4: x += 0.003 * float((int(c.f) >> i & 1) + (int(c.r) >> i & 1))
	return roundf(Auto.CAT[q.m][1] * (x + 0.008 * float(int(c.p) & 1) + 0.004 * float(int(c.p) & 2)) + 40.0)
## en un seul nombre (14 bits), pour les amis : creux de chaque côté 0 à 3, vitres, pare-chocs
static func court(a: Auto) -> int:
	var x := 0; for q in 4: x |= clampi(ceili(creux(a.casse, a.t(), q) / 0.13), 0, 3) << (q * 2); x |= mini(1, a.casse.v >> (q * 2) & 3) << (8 + q)
	return x | a.casse.p << 12
static func long(x: int, T: Vector3) -> Dictionary:
	var c := neuf(); c.p = x >> 12 & 3
	for q in 4:
		var k := x >> (q * 2) & 3; if x >> (8 + q) & 1: c.v |= (2 if k > 1 else 1) << (q * 2)
		if k: c.b.append([[0.25, T.y * 0.4, T.z / 2], [-0.2, T.y * 0.4, -T.z / 2], [T.x * 0.46, T.y * 0.4, 0.3], [-T.x * 0.46, T.y * 0.4, 0.2]][q] + [k * 0.115])
		if q < 2 and k > 1: c.f |= 3 << (q * 2)
	return c

# ───── un morceau par terre
var age := 0.0
var sol: StaticBody3D
static func tomber(a: Auto, q: int) -> Tole:
	if not a.is_inside_tree(): return null
	var P := a.get_parent(); var L := P.get_children().filter(func(n): return n is Tole); if L.size() > 10: L[0].queue_free()
	var n := Tole.new(); var T := a.t(); var s := 1.0 if q == 0 else -1.0; var c := Vector3(0, T.y * 0.22, (T.z / 2 - 0.15) * s)
	var m := MeshInstance3D.new(); m.mesh = a.caisse.mesh; m.position = -c; n.add_child(m); m.set_instance_shader_parameter("casse", Vector4(0, 0, 0, -(q + 1))); var l := a.coul.srgb_to_linear(); m.set_instance_shader_parameter("peinture", Vector4(l.r, l.g, l.b, 1.0 if a.repeinte else 0.0))
	m.set_instance_shader_parameter("b0", Vector4(c.x + 0.3, c.y, c.z + 0.15 * s, 0.10)); m.custom_aabb = AABB(c - Vector3(T.x, 0.6, 0.6), Vector3(T.x * 2, 1.2, 1.2)); m.visibility_range_end = 120.0
	n.mass = 14.0; n.collision_layer = Bouscule.LAYER; n.collision_mask = 1 | Bouscule.LAYER | Bouscule.SOL; n.angular_damp = 0.6;
	var ph := PhysicsMaterial.new(); ph.friction = 0.6; ph.bounce = 0.22; n.physics_material_override = ph
	var f := CollisionShape3D.new(); var bo := BoxShape3D.new(); bo.size = Vector3(T.x * 0.92, 0.34, 0.24); f.shape = bo; n.add_child(f)
	P.add_child(n); n.global_transform = a.caisse.global_transform * Transform3D(Basis.IDENTITY, c); n.linear_velocity = Vector3(a.vit.x * 0.35, 2.2, a.vit.y * 0.35) + a.avant() * s * 1.6; n.angular_velocity = Vector3(randf_range(-2.5, 2.5), randf_range(-2, 2), randf_range(-1.2, 1.2)); return n
func _ready() -> void:
	sol = StaticBody3D.new(); sol.top_level = true; sol.collision_layer = Bouscule.SOL; sol.collision_mask = 0; var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(4, 1, 4); f.shape = b; f.position.y = -0.5; sol.add_child(f); add_child(sol); _physics_process(0.0)
func _physics_process(dt: float) -> void:
	age += dt; if age > LONGTEMPS: queue_free(); return
	if freeze: return
	if age > 0.4: collision_mask |= 16   # d’abord se détacher de sa propre voiture
	var p := global_position; sol.global_position = Vector3(p.x, Ville.sol(p.x, p.z), p.z); if p.y < sol.global_position.y - 0.6: global_position.y = sol.global_position.y + 0.4; linear_velocity.y = 0.0
	if age > 1.0 and linear_velocity.length() < 0.05 and angular_velocity.length() < 0.1 or age > 20.0: freeze = true; sol.queue_free()
