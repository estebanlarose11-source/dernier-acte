class_name Chassis extends RefCounted
## La physique d'une voiture : son poids, quatre ressorts, l'adhérence de chaque essieu, les sauts, les chocs entre deux masses. Auto.conduire s'en sert à chaque image.
## Quand elle décolle de travers ou se retourne, le moteur Jolt prend le relais : un vrai corps qui roule (tonneau), jusqu'à ce qu'elle s'arrête, sur ses roues ou sur le toit.
const G := 9.81
static var g := 9.81              # la lune du mode menu
const RESSORT := 95.0            # raideur, par kilo : une caisse qui oscille un peu plus d'une fois et demie par seconde
const AMORTI := 7.5
const COURSE := 0.13             # ce qu'une roue descend avant de quitter le sol
const HAUTEUR := 0.52            # hauteur du centre de gravité
const PAS := 1.0 / 120.0
const RENVERSE := 11.0           # m/s de travers qui la font basculer
const LOURDS := {"bus": 12000.0, "pompier": 13000.0, "blinde": 6500.0, "fourgon": 6500.0, "tracteur": 4200.0, "ambulance": 3400.0, "voiturette": 420.0, "helico": 3000.0}
const SOL := 1 << 22
var a: Auto
var y := 0.0; var vy := 0.0      # la caisse
var ro := 0.0; var vro := 0.0    # roulis
var ta := 0.0; var vta := 0.0    # tangage
var lac := 0.0                   # vitesse de lacet
var h: Array = [0.0, 0.0, 0.0, 0.0]
var pl := 0.0                    # hauteur du plan des roues
var air := 0.0                   # depuis combien de temps elle ne touche plus
var ax := 0.0; var ay := 0.0     # ce que ressent la caisse
var neuf := true
var corps: RigidBody3D; var _sol: StaticBody3D; var _t := 0.0; var _cal := 0.0; var _der := 0.0
static func masse(m: String) -> float:
	if LOURDS.has(m): return LOURDS[m]
	if Auto.POSTE.has(m): return 230.0
	var t: Vector3 = Auto.modeles(m).t; return clampf(t.x * t.y * t.z * 128.0, 700.0, 16000.0)
func _init(x: Auto) -> void: a = x
func raz() -> void: neuf = true; vy = 0.0; vro = 0.0; vta = 0.0; lac = 0.0; ro = 0.0; ta = 0.0; air = 0.0
func en_l_air() -> bool: return air > 0.04
# ───── les pneus : chaque essieu a son adhérence, qui dépend du poids posé dessus
static func _pneu(s: float) -> float: return sin(1.45 * atan(9.0 * s))      # monte vite, plafonne vers 8 degrés, puis faiblit : elle glisse
## avance d'une image dans le plan : rend [vitesse vers l'avant, vitesse de travers, lacet, ce que glissent les pneus]
func rouler(vf: float, vl: float, acc: float, braq: float, adh: float, propulsion: float, main: bool, dt: float) -> Array:
	if en_l_air(): return [vf, vl - lac * vf * 0.0, lac, 0.0]
	var L: float = a.t().z * 0.6; var b := L / 2; var n := clampi(ceili(dt / PAS), 1, 6); var d := dt / n; var mu := 16.5 * adh; var gl := 0.0
	var tr := clampf(acc * HAUTEUR / (L * G), -0.28, 0.13); var pa := 0.5 - tr; var pr := 0.5 + tr      # freiner charge l'avant, accélérer charge l'arrière
	var tir := clampf(maxf(0.0, acc) / maxf(4.0, mu) * propulsion, 0.0, 0.85); var kr := sqrt(1.0 - tir * tir) * (0.46 if main else 1.0)
	for i in n:
		var v := absf(vf); var s := signf(vf) if v > 0.3 else 1.0; var k := smoothstep(2.0, 6.0, v)
		var wk := vf / L * tan(braq)                                 # au pas : elle suit ses roues
		var be := atan2(vl + lac * b, maxf(v, 2.0)); var sa := be - lerpf(braq * s, clampf(braq * s, be - 0.23, be + 0.23), k);   # les roues avant ne braquent pas plus que ce que la route tient
		var sr := atan2(vl - lac * b, maxf(v, 2.0))
		var Fa := -_pneu(sa) * mu * pa * 1.04; var Fr := -_pneu(sr) * mu * pr * kr * 1.10; gl = maxf(gl, maxf(absf(sr), absf(sa) * 0.7))
		var w2 := lac + (2.0 * (Fa * cos(braq) - Fr) / L * 1.15 - lac * 0.9) * d; if not main and absf(sr) > 0.16: w2 -= (lac - clampf(lac, -mu / maxf(v, 6.0), mu / maxf(v, 6.0)) + signf(-sr) * (absf(sr) - 0.16) * 2.2) * minf(1.0, d * 9.0)      # l'aide à la conduite rattrape l'arrière, sauf au frein à main
		lac = lerpf(lerpf(lac, wk, 1.0 - exp(-d * 14.0)), w2, k)
		vf += lac * vl * d * k      # la caisse tourne, sa vitesse non
		vl = lerpf(vl * exp(-d * 9.0 * (0.3 if main else 1.0)), vl + (Fa + Fr) * d, k) - lac * vf * d * k; ay = Fa + Fr
		if v > 9.0: vf -= s * absf(sin(clampf(sr, -1.2, 1.2))) * mu * 0.32 * d      # de travers, les pneus freinent
	lac = clampf(lac, -3.6, 3.6); ax = acc; return [vf, vl, lac, clampf((gl - 0.11) * 3.4, 0.0, 1.0) * smoothstep(4.0, 9.0, Vector2(vf, vl).length())]
# ───── les ressorts : le sol sous chaque roue, la caisse qui suit, qui penche, qui décolle
func porter(dt: float) -> void:
	var t := a.t(); var f := a.avant(); var r := Vector3(f.z, 0, -f.x); var hz := t.z * 0.30; var hx := t.x * 0.40; var p := a.position; var S := [0, 0, 0, 0]
	for i in 4: var q := p + r * (hx if i % 2 else -hx) + f * (hz if i < 2 else -hz); S[i] = Ville.sol(q.x, q.z)
	var m: float = (S[0] + S[1] + S[2] + S[3]) / 4.0; var pt := atan2((S[0] + S[1] - S[2] - S[3]) / 2.0, hz * 2); var pro := atan2((S[1] + S[3] - S[0] - S[2]) / 2.0, hx * 2)
	if neuf or absf(m - pl) > 2.5: neuf = false; pl = m; y = m; ta = pt; ro = pro; h = S
	var dm := clampf((m - pl) / maxf(dt, 0.001), -16.0, 16.0); var vh := []; for i in 4: vh.append(clampf((S[i] - h[i]) / maxf(dt, 0.001), -16.0, 16.0))
	var n := clampi(ceili(dt / PAS), 1, 6); var d := dt / n; var mou := clampf(1.0 + a.haut * 3.5, 0.75, 1.25); var K := RESSORT / mou; var sur := 0; var choc := 0.0
	for j in n:
		var F := 0.0; var Ft := 0.0; var Fr := 0.0; sur = 0
		for i in 4:
			var sz := 1.0 if i < 2 else -1.0; var sx := 1.0 if i % 2 else -1.0; var c: float = S[i] - (y + sz * hz * sin(ta) + sx * hx * sin(ro))
			if c < -COURSE: continue
			sur += 1; var vr: float = vh[i] - (vy + sz * hz * vta + sx * hx * vro); var q := g + K * c + AMORTI * vr; if c > 0.10: q += K * 5.0 * (c - 0.10)
			q = clampf(q, 0.0, 140.0) / 4.0; F += q; Ft += q * sz; Fr += q * sx; choc = maxf(choc, c)
		vy += (F - g) * d; y += vy * d; var tient := sur / 4.0
		vta += (Ft / hz * 1.05 + ax * 0.30 * tient - vta * 1.2) * d; vro += (Fr / hx * 0.95 + ay * 0.40 * tient - vro * 1.6) * d; ta += vta * d; ro += vro * d
	if y < m - 0.14: y = m - 0.14; vy = maxf(vy, dm)      # jamais le châssis dans la route
	if sur == 0: air += dt
	else:
		if air > 0.28 and vy < -3.0 or choc > 0.24 and air > 0.1: a.retombe(maxf(-vy, choc * 16.0))
		air = 0.0
	ta = clampf(ta, pt - 0.5, pt + 0.5); ro = clampf(ro, pro - 0.6, pro + 0.6); h = S; pl = m
	# le nœud suit les roues, la caisse bouge au-dessus
	var base := maxf(m, y - COURSE); a.y = lerpf(a.y, base, 1 - exp(-dt * 30.0)) if absf(a.y - base) < 1.0 else base; a.position.y = a.y; var vol_ := clampf(air * 6.0, 0.0, 1.0); var ptn := lerpf(pt, ta, vol_)
	a.rotation = Vector3(-ptn, a.cap, 0); var pn := lerpf(pro, ro, vol_)
	a.caisse.position.y = clampf(y - a.y, -0.10, 0.13) + a.assise; a.caisse.rotation = Vector3(-(ta - ptn) + a._pench.y, 0, ro + a._pench.x); a.toit = Vector2(ro, -(ta - ptn))
	for i in a.roues.size():   # les roues : dans l'ordre du modèle, on lit leur place
		if a.roues.size() != 4: break
		var q: Node3D = a.roues[i]; var x := q.position; var sz := x.z; var sx := x.x; var c := lerpf(S[2 + int(sx > 0)], S[int(sx > 0)], 1.0 if sz > 0 else 0.0) - (m + (1.0 if sz > 0 else -1.0) * hz * sin(pt)); var but: float = a.axe(i) + (clampf(c, -0.09, 0.09) if sur else -0.09); q.position.y = lerpf(x.y, but, 1 - exp(-dt * 24.0))
	a._tourner()
# ───── deux masses qui se cognent : chacune repart selon son poids, et tourne selon l'endroit touché
static func heurt(m: Auto, o: Auto, n: Vector2, ou: Vector3, F: float) -> void:   # n : de l'autre vers moi ; F : la vitesse du choc ; o reçoit
	var k := masse(m.modele) / (masse(m.modele) + masse(o.modele)); var e := -n * F * 1.18 * k; o.pousser(e); var b := Vector2(ou.x - o.position.x, ou.z - o.position.z); var L := o.t().z
	o._vrille = clampf(o._vrille + (b.y * e.x - b.x * e.y) / (L * L) * 5.0, -3.4, 3.4); var cote := absf(e.dot(Vector2(o.avant().z, -o.avant().x)))
	if cote > RENVERSE * (1.15 if o.t().y < 1.35 else 0.95) and not o.est_moto() and not o.vol: o.chassis().basculer(Vector3(o.vit.x + e.x, 1.6 + cote * 0.16, o.vit.y + e.y), cote)
# ───── le tonneau : un vrai corps de Jolt
func basculer(v: Vector3, f: float) -> void:
	if corps or a.est_moto() or a.vol or not a.is_inside_tree() or Engins.est(a.modele) and a.t().z > 8.0: return
	var t := a.t(); corps = RigidBody3D.new(); corps.mass = masse(a.modele); corps.collision_layer = 0; corps.collision_mask = 1 | SOL; corps.continuous_cd = true; corps.angular_damp = 0.35; corps.linear_damp = 0.04; corps.can_sleep = false; corps.gravity_scale = g / G
	var pm := PhysicsMaterial.new(); pm.friction = 0.55; pm.bounce = 0.12; corps.physics_material_override = pm; corps.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM; corps.center_of_mass = Vector3(0, -0.18, 0)
	# le bas large, le toit plus étroit : elle roule comme une voiture, pas comme une brique
	var x := ConvexPolygonShape3D.new(); var P := PackedVector3Array(); var w := t.x * 0.47; var l := t.z * 0.48; var b := -t.y / 2; for s in [-1, 1]: for z in [-1, 1]: P.append_array([Vector3(s * w * 0.9, b, z * l * 0.86), Vector3(s * w, b + t.y * 0.24, z * l), Vector3(s * w * 0.98, b + t.y * 0.58, z * l * 0.96), Vector3(s * w * 0.68, t.y / 2, z * l * 0.42 - l * 0.08)])
	x.points = P; var c := CollisionShape3D.new(); c.shape = x; corps.add_child(c); corps.top_level = true; a.add_child(corps); corps.global_transform = Transform3D(a.global_basis.orthonormalized() * Basis(Vector3.BACK, ro), a.global_position + Vector3(0, t.y / 2 + 0.06, 0)); corps.linear_velocity = v
	var f3 := a.avant(); var cote := v.dot(Vector3(f3.z, 0, -f3.x)); corps.angular_velocity = -f3 * signf(cote if absf(cote) > 0.5 else randf() - 0.5) * clampf(f * 0.42, 2.0, 7.5) + Vector3.UP * lac
	_sol = StaticBody3D.new(); _sol.top_level = true; _sol.collision_layer = SOL; _sol.collision_mask = 0; var fs := CollisionShape3D.new(); var fb := BoxShape3D.new(); fb.size = Vector3(16, 2, 16); fs.shape = fb; fs.position.y = -1.0; _sol.add_child(fs); a.add_child(_sol); _plateau()
	a.collision_layer = 0; a.vit = Vector2.ZERO; a.elan = Vector2.ZERO; a._vrille = 0.0; _t = 0.0; _cal = 0.0; _der = v.length(); a.caisse.position.y = a.assise; a.caisse.rotation = Vector3(a._pench.y, 0, a._pench.x)
func _plateau() -> void:
	var p := corps.global_position; var s := func(x: float, z: float) -> float: return Ville.sol(p.x + x, p.z + z)
	var nx: float = (s.call(-1.4, 0.0) - s.call(1.4, 0.0)) / 2.8; var nz: float = (s.call(0.0, -1.4) - s.call(0.0, 1.4)) / 2.8; var u := Vector3(nx, 1, nz).normalized(); if u.y < 0.55: u = Vector3.UP
	var z := Vector3.RIGHT.cross(u).normalized(); _sol.global_transform = Transform3D(Basis(u.cross(z), u, z), Vector3(p.x, s.call(0.0, 0.0), p.z))
func culbute(dt: float) -> void:   # tant qu'elle roule : la voiture suit le corps
	_t += dt; _plateau(); var T := corps.global_transform; var t := a.t(); var o := T.origin - T.basis.y * (t.y / 2 + 0.02); var v := corps.linear_velocity.length(); var w := corps.angular_velocity.length()
	var g := Ville.sol(T.origin.x, T.origin.z); if T.origin.y < g + 0.25: corps.global_position.y = g + 0.6; corps.linear_velocity.y = maxf(0.0, corps.linear_velocity.y)
	if _der - v > 1.7: a.cogner(T.origin - Vector3(0, t.y * 0.4, 0) + corps.linear_velocity.normalized() * 0.6, minf((_der - v) * 2.2, 11.0))
	_der = v; a.position = o; a.y = o.y; a.basis = T.basis.orthonormalized(); a.vit = Vector2(corps.linear_velocity.x, corps.linear_velocity.z); a.cap = atan2(T.basis.z.x, T.basis.z.z)
	_cal = _cal + dt if v < 0.25 and w < 0.3 else 0.0; if _cal > 0.35 or _t > 7.0: _fini()
func _fini() -> void:
	var T := corps.global_transform; corps.queue_free(); corps = null; _sol.queue_free(); _sol = null; a.collision_layer = 16; a.vit = Vector2.ZERO; a.elan = Vector2.ZERO
	if T.basis.y.y > 0.72: remettre(); return
	a.renversee = true; a.gaz = 0.0; a.moteur = false
func remettre() -> void:   # sur ses roues
	a.renversee = false; if corps: corps.queue_free(); corps = null; _sol.queue_free(); _sol = null
	a.collision_layer = 16; var p := a.position; a.poser(Vector3(p.x, Ville.sol(p.x, p.z), p.z), a.cap); y = a.y + 0.10
