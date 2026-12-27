class_name Tapis extends Node3D
## Ce qu'on voit sur une table pendant qu'on y joue : vraies cartes distribuées une à une, piles de jetons, la bille dans le cylindre. Aucune règle ici (voir Cartes et Jetons).
const CARTE := Vector2(0.150, 0.210)
static var _m := {}
var c := Vector3.ZERO          # le centre du tapis
var sons: Sons
var L: Array = []
var bille: MeshInstance3D
var _b := {}                   # la bille : {t, T, a, cyl}
func _init(centre: Vector3, s: Sons) -> void: c = centre; sons = s; position = c
func vider() -> void:
	for n in L: if is_instance_valid(n): n.queue_free()
	L.clear()
func oter(n: Node) -> void: L.erase(n); if is_instance_valid(n): n.queue_free()
static func _mat(i: int) -> StandardMaterial3D:
	if not _m.has(i): var a := StandardMaterial3D.new(); a.albedo_texture = Casino.image("cartes"); a.uv1_scale = Vector3(1.0 / 13, 0.2, 1); a.uv1_offset = Vector3((i % 13) / 13.0, i / 13 * 0.2, 0) if i >= 0 else Vector3(0, 0.8, 0); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.albedo_color = Color(0.72, 0.71, 0.68); a.roughness = 0.75; a.metallic_specular = 0.2; a.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; _m[i] = a
	return _m[i]
## une carte part du sabot « de », glisse jusqu'à p et se retourne si face ; i = -1 : elle reste cachée
func carte(i: int, p: Vector3, r := 0.0, z := 1.0, retard := 0.0, de := Vector3(-0.72, 0.12, -0.12), vite := 1.0) -> Node3D:
	var n := Node3D.new(); add_child(n); L.append(n); n.set_meta("c", i); n.scale = Vector3.ONE * z; for s in 2: var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = CARTE; m.mesh = q; m.material_override = _mat(i if s == 0 else -1); m.position.y = 0.0007 * (1 if s == 0 else -1); m.rotation.z = PI * s; m.name = "f%d" % s; n.add_child(m)
	p.y += 0.004; n.position = de; n.rotation = Vector3(0, r + 0.9, PI); n.visible = false; var w := n.create_tween(); if retard > 0: w.tween_interval(retard / vite)
	w.tween_callback(func(): n.visible = true; if sons: sons.jouer("carte", to_global(p))); w.tween_method(func(a: float): n.position = de.lerp(p, a) + Vector3.UP * 0.09 * sin(a * PI); n.rotation = Vector3(0, lerpf(r + 0.9, r, a), PI * (1.0 - smoothstep(0.35, 1.0, a)) if i >= 0 else PI), 0.0, 1.0, 0.34 / vite).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); return n
func retourner(n: Node3D, i: int, retard := 0.0, vite := 1.0) -> void:
	n.set_meta("c", i); (n.get_node("f0") as MeshInstance3D).material_override = _mat(i); var y := n.position.y; var w := n.create_tween(); if retard > 0: w.tween_interval(retard / vite)
	w.tween_callback(func(): if sons: sons.jouer("carte", n.global_position)); w.tween_method(func(a: float): n.rotation.z = PI * (1.0 - a); n.position.y = y + 0.10 * sin(a * PI), 0.0, 1.0, 0.30 / vite)
func glisser(n: Node3D, p: Vector3) -> void: if is_instance_valid(n): p.y += 0.004; create_tween().tween_property(n, "position", p, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
## une somme en jetons : des piles, les plus gros devant
const VAL := [[25000, 5], [5000, 4], [1000, 3], [500, 5], [100, 2], [25, 1], [5, 0]]
func jetons(p: Vector3, x: float, de = null, chiffre := true) -> Node3D:
	var n := Node3D.new(); add_child(n); L.append(n); n.position = p; var r := x; var k := 0; var me := CylinderMesh.new(); me.top_radius = 0.0215; me.bottom_radius = 0.0215; me.height = 0.0078; me.radial_segments = 20
	for q in VAL:
		var nb := mini(12, int(r / q[0])); r -= nb * q[0]; if nb == 0: continue
		var o := Vector3([0.0, 0.046, -0.046, 0.023, -0.023, 0.069, -0.069][k % 7], 0, [0.0, 0.0, 0.0, 0.04, 0.04, 0.04, 0.04][k % 7]); k += 1
		for i in nb: var m := MeshInstance3D.new(); m.mesh = me; m.material_override = Casino.jeton_mat(q[1]); m.position = o + Vector3(0.0015 * sin(i * 2.4), 0.005 + i * 0.0088, 0.0015 * cos(i * 3.1)); n.add_child(m); var l := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 0.0125; t.outer_radius = 0.0155; t.rings = 16; t.ring_segments = 5; l.mesh = t; l.material_override = Casino.jeton_mat(0 if q[1] != 0 else 4); l.scale.y = 0.4; l.position.y = 0.0036; if i == nb - 1: m.add_child(l)
	if chiffre and x > 0: ecrire(n, Vector3(0, 0.05 + 0.0088 * 6, 0.0), Campagne.gros(x), 0.032, Hud.OR)
	if de != null: n.position = de; n.create_tween().tween_property(n, "position", p, 0.32).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	return n
func ecrire(sur: Node3D, p: Vector3, t: String, h: float, co := Color.WHITE) -> Label3D:
	Hud.polices(); var l := Label3D.new(); l.text = t; l.font = Hud.T1; l.font_size = 64; l.pixel_size = h / 48.0; l.modulate = co; l.outline_size = 18; l.outline_modulate = Color(0.02, 0.01, 0.02, 0.9); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.render_priority = 4; l.outline_render_priority = 3; l.position = p; sur.add_child(l); return l
func mot(p: Vector3, t: String, h := 0.05, co := Color.WHITE) -> Label3D: var l := ecrire(self, p, t, h, co); L.append(l); return l

# ───── la bille : elle tourne à l'envers du cylindre, descend, rebondit et tombe dans sa case
func lancer(cyl: Node3D, n: int, duree := 6.0) -> void:
	if bille == null: bille = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.0115; s.height = 0.023; bille.mesh = s; var a := StandardMaterial3D.new(); a.albedo_color = Color(0.96, 0.95, 0.92); a.roughness = 0.12; bille.material_override = a; add_child(bille)
	_b = {"t": 0.0, "T": duree, "case": Cartes.CYLINDRE.find(n) * TAU / 37.0, "cyl": cyl}; if sons: sons.jouer("c_bille", cyl.global_position)
func fini() -> bool: return _b.is_empty() or _b.t >= _b.T
func _process(dt: float) -> void:
	if _b.is_empty() or not is_instance_valid(_b.cyl): return
	_b.t += dt; var x := clampf(_b.t / _b.T, 0.0, 1.0); var reste := 1.0 - x; var a: float = _b.case - _b.cyl.rotation.y + reste * reste * TAU * 9.0 + 0.6 * maxf(0.0, 0.14 - reste) * sin(x * 90.0) * reste * 20.0 * float(reste > 0)   # angle absolu, sens des aiguilles
	var r := lerpf(0.395, 0.232, smoothstep(0.62, 0.93, x)); var h := lerpf(0.128, 0.118, smoothstep(0.62, 0.93, x)) + (0.045 * absf(sin((x - 0.80) * 52.0)) * clampf((1.0 - x) * 6.0, 0, 1) if x > 0.80 else 0.0)
	bille.position = _b.cyl.position - Vector3(0, 0.106, 0) - c + Vector3(sin(a) * r, h, -cos(a) * r) + (c - position)
