class_name Precieux extends RefCounted
## L'or de la raffinerie et les plaques du casino : petits objets fabriqués par le jeu, et les machines de l'atelier qui tournent.
const A := {"lingotin": 1, "grenaille": 1, "piece_rare": 1, "jetons": 1, "ballot_h": 1, "paquet_c": 1, "ballot_e": 1, "ballot_m": 1}
static var _m := {}
static func mat(c: Color, ru := 0.5, me := 0.0, em := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = ru; m.metallic = me; if em > 0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = em
	return m
static func or_() -> StandardMaterial3D: return mat(Color(1.0, 0.72, 0.28), 0.26, 1.0)
static func _aj(r: ArrayMesh, m: Mesh, t: Transform3D, a: Material) -> void: var s := SurfaceTool.new(); s.append_from(m, 0, t); s.commit(r); r.surface_set_material(r.get_surface_count() - 1, a)
static func _cyl(r: float, h: float, n := 20, r2 := -1.0) -> CylinderMesh: var c := CylinderMesh.new(); c.top_radius = r2 if r2 >= 0 else r; c.bottom_radius = r; c.height = h; c.radial_segments = n; c.rings = 0; return c
static func _boite(t: Vector3) -> BoxMesh: var b := BoxMesh.new(); b.size = t; return b
static func _ou(x: float, y: float, z: float, b := Basis.IDENTITY) -> Transform3D: return Transform3D(b, Vector3(x, y, z))
static func mesh(n: String) -> Mesh:
	if _m.has(n): return _m[n]
	var r := ArrayMesh.new()
	match n:
		"lingotin": var c := PrismMesh.new(); c.size = Vector3(0.05, 0.02, 0.10); _aj(r, _boite(Vector3(0.058, 0.014, 0.105)), _ou(0, 0.007, 0), or_()); _aj(r, _boite(Vector3(0.046, 0.008, 0.092)), _ou(0, 0.018, 0), or_())
		"grenaille":
			_aj(r, _cyl(0.085, 0.16, 28), _ou(0, 0.08, 0), mat(Color(0.33, 0.34, 0.36), 0.35, 0.9)); _aj(r, _cyl(0.080, 0.01, 28), _ou(0, 0.158, 0), mat(Color(0.5, 0.36, 0.12), 0.6, 0.8)); var s := SphereMesh.new(); s.radius = 0.012; s.height = 0.022; s.radial_segments = 8; s.rings = 4; var t := SurfaceTool.new()
			var g := RandomNumberGenerator.new(); g.seed = 4; for i in 90: var a := g.randf() * TAU; var d := sqrt(g.randf()) * 0.07; t.append_from(s, 0, _ou(cos(a) * d, 0.163 + (0.07 - d) * 0.3, sin(a) * d))
			t.commit(r); r.surface_set_material(r.get_surface_count() - 1, or_())
		"piece_rare": _aj(r, _boite(Vector3(0.12, 0.018, 0.12)), _ou(0, 0.009, 0), mat(Color(0.05, 0.05, 0.06), 0.8)); _aj(r, _boite(Vector3(0.105, 0.004, 0.105)), _ou(0, 0.019, 0), mat(Color(0.16, 0.02, 0.04), 0.95)); _aj(r, _cyl(0.034, 0.005, 36), _ou(0, 0.024, 0), or_()); _aj(r, _cyl(0.027, 0.002, 36), _ou(0, 0.0275, 0), mat(Color(0.86, 0.58, 0.20), 0.45, 1.0))
		"jetons":   # une mallette ouverte, des rangées de plaques
			var n0 := mat(Color(0.06, 0.06, 0.07), 0.45); _aj(r, _boite(Vector3(0.44, 0.07, 0.30)), _ou(0, 0.035, 0), n0); _aj(r, _boite(Vector3(0.44, 0.05, 0.30)), _ou(0, 0.20, -0.20, Basis(Vector3.RIGHT, -1.35)), n0); _aj(r, _boite(Vector3(0.40, 0.006, 0.26)), _ou(0, 0.071, 0), mat(Color(0.03, 0.10, 0.07), 0.95))
			var C := [Color(0.62, 0.05, 0.05), Color(0.05, 0.12, 0.48), Color(0.04, 0.32, 0.14), Color(0.85, 0.62, 0.16)]
			for i in 4:
				var t := SurfaceTool.new(); for j in 12: t.append_from(_cyl(0.026, 0.014, 18), 0, _ou(-0.15 + 0.10 * i, 0.090, -0.105 + 0.018 * j, Basis(Vector3.RIGHT, PI / 2)))
				t.commit(r); r.surface_set_material(r.get_surface_count() - 1, mat(C[i], 0.35))
		"ballot_h": _balle(r, Vector3(0.46, 0.20, 0.30), Color(0.20, 0.27, 0.12), Color(0.55, 0.42, 0.22))
		"paquet_c": _balle(r, Vector3(0.24, 0.075, 0.16), Color(0.72, 0.70, 0.66), Color(0.10, 0.10, 0.11))
		"ballot_e":   # un bidon à couvercle
			_aj(r, _cyl(0.13, 0.27, 28, 0.125), _ou(0, 0.135, 0), mat(Color(0.86, 0.87, 0.88), 0.4)); _aj(r, _cyl(0.137, 0.035, 28), _ou(0, 0.285, 0), mat(Color(0.70, 0.16, 0.36), 0.45)); _aj(r, _cyl(0.1335, 0.10, 28, 0.1325), _ou(0, 0.15, 0), mat(Color(0.18, 0.20, 0.24), 0.7))
		"ballot_m":
			_aj(r, _boite(Vector3(0.44, 0.02, 0.30)), _ou(0, 0.01, 0), mat(Color(0.52, 0.38, 0.22), 0.85)); for s in [-1.0, 1.0]: _aj(r, _boite(Vector3(0.44, 0.15, 0.015)), _ou(0, 0.085, s * 0.143), mat(Color(0.58, 0.43, 0.26), 0.85)); _aj(r, _boite(Vector3(0.015, 0.15, 0.30)), _ou(s * 0.213, 0.085, 0), mat(Color(0.58, 0.43, 0.26), 0.85))
			var t := SurfaceTool.new(); var g := RandomNumberGenerator.new(); g.seed = 9; for i in 46: var c := _cyl(0.004, 0.014, 10, 0.022); t.append_from(c, 0, _ou(g.randf_range(-0.19, 0.19), 0.10 + g.randf() * 0.045, g.randf_range(-0.12, 0.12), Basis(Vector3(g.randf(), 0, g.randf() + 0.01).normalized(), g.randf_range(2.5, 3.7))))
			t.commit(r); r.surface_set_material(r.get_surface_count() - 1, mat(Color(0.62, 0.40, 0.22), 0.8))
	_m[n] = r; return r
## un paquet filmé et ficelé, aux bords un peu écrasés
static func _balle(r: ArrayMesh, t: Vector3, c: Color, l: Color) -> void:
	_aj(r, _boite(t * Vector3(0.97, 0.72, 0.97)), _ou(0, t.y * 0.5, 0), mat(c, 0.32)); _aj(r, _boite(t * Vector3(0.90, 1.0, 0.90)), _ou(0, t.y * 0.5, 0), mat(c.lightened(0.05), 0.32))
	for x in [-0.27, 0.27]: _aj(r, _boite(Vector3(t.x * 0.05, t.y * 1.03, t.z * 1.0)), _ou(t.x * x, t.y * 0.505, 0), mat(l, 0.6))

## une machine de l'atelier : fixe pour la partie, animée pour l'œil seulement
class Machine extends Node3D:
	var k := ""; var t := 0.0; var P: Array = []; var lum: OmniLight3D; var l := 1.0
	func _init(q: Dictionary) -> void:
		k = q.k; l = float(q.get("l", 1.0)); position = Vector3(q.x, q.y, q.z); rotation.y = float(q.r); t = position.x * 1.7; var ac := Precieux.mat(Color(0.42, 0.46, 0.48), 0.4, 0.8); var vert := Precieux.mat(Color(0.10, 0.24, 0.20), 0.5, 0.3); var br := Precieux.mat(Color(0.78, 0.80, 0.82), 0.2, 1.0); var o := Precieux.or_()
		match k:
			"laminoir":
				for s in [-0.62, 0.62]: _b(Vector3(0.18, 0.62, 0.42), Vector3(s, 0.31, 0), vert)
				_b(Vector3(1.42, 0.10, 0.44), Vector3(0, 0.66, 0), vert); for y in [0.22, 0.41]: P.append(_c(0.088, 1.06, Vector3(0, y, 0), Basis(Vector3.FORWARD, PI / 2), br))
				P.append(_c(0.20, 0.03, Vector3(0.80, 0.41, 0), Basis(Vector3.FORWARD, PI / 2), ac)); for i in 4: var m := _b(Vector3(0.34, 0.03, 0.03), Vector3.ZERO, ac); m.reparent(P[2], false); m.rotation = Vector3(0, i * PI / 4, 0)
				P.append(_b(Vector3(0.36, 0.008, 1.0), Vector3(0, 0.316, 0), o))
			"presse":
				for s in [-0.42, 0.42]: _c(0.045, 1.35, Vector3(s, 0.67, 0), Basis.IDENTITY, br)
				_b(Vector3(1.05, 0.16, 0.5), Vector3(0, 1.38, 0), vert); _b(Vector3(1.05, 0.10, 0.5), Vector3(0, 0.05, 0), vert); _b(Vector3(0.36, 0.03, 0.30), Vector3(0, 0.115, 0), o); P.append(_b(Vector3(0.95, 0.14, 0.40), Vector3(0, 0.9, 0), ac)); P.append(_c(0.07, 0.6, Vector3(0, 1.2, 0), Basis.IDENTITY, br))
			"polissoir":
				_b(Vector3(0.34, 0.34, 0.30), Vector3(0, 0.30, 0), vert); for s in [-0.42, 0.42]: P.append(_c(0.16, 0.06, Vector3(s, 0.32, 0), Basis(Vector3.FORWARD, PI / 2), Precieux.mat(Color(0.82, 0.76, 0.62), 0.95))); var m := _b(Vector3(0.062, 0.02, 0.33), Vector3.ZERO, Precieux.mat(Color(0.5, 0.42, 0.3), 0.9)); m.reparent(P[-1], false); m.rotation.z = PI / 2
				_c(0.022, 1.0, Vector3(0, 0.32, 0), Basis(Vector3.FORWARD, PI / 2), br)
			"tapis": for i in 9: P.append(_b(Vector3(0.09, 0.045, 0.24), Vector3(0, 0.025, i), o))
			"four": lum = OmniLight3D.new(); lum.light_color = Color(1.0, 0.45, 0.14); lum.omni_range = 4.5; lum.light_energy = 2.0; add_child(lum); P.append(_b(Vector3(0.88, 0.54, 0.01), Vector3(0, 0, 0), Precieux.mat(Color(1.0, 0.36, 0.08), 0.9, 0.0, 3.0)))
	func _b(t_: Vector3, p: Vector3, m: Material) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = Precieux._boite(t_); i.material_override = m; i.position = p; i.layers = 2; add_child(i); return i
	func _c(r: float, h: float, p: Vector3, b: Basis, m: Material) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = Precieux._cyl(r, h, 28); i.material_override = m; i.transform = Transform3D(b, p); i.layers = 2; add_child(i); return i
	func _process(dt: float) -> void:
		t += dt; var c := get_viewport().get_camera_3d(); if c and c.global_position.distance_squared_to(global_position) > 900.0: return
		match k:
			"laminoir": P[0].rotate_object_local(Vector3.UP, dt * 2.2); P[1].rotate_object_local(Vector3.UP, -dt * 2.2); P[2].rotate_object_local(Vector3.UP, -dt * 1.1); P[3].position.z = fposmod(t * 0.16, 0.7) - 0.35
			"presse": var a := fposmod(t, 2.6); var y := 0.23 + 0.62 * (clampf((a - 0.5) / 1.6, 0.0, 1.0) if a > 0.32 else 1.0 - a / 0.32); P[0].position.y = y; P[1].position.y = y + 0.36
			"polissoir": for q in P: q.rotate_object_local(Vector3.UP, dt * 21.0)
			"tapis": for i in P.size(): P[i].position.z = fposmod(t * 0.35 + i * l / P.size(), l) - l / 2.0
			"four": var f := 0.85 + 0.15 * sin(t * 9.0) * sin(t * 5.3); lum.light_energy = 2.0 * f; (P[0].material_override as StandardMaterial3D).emission_energy_multiplier = 3.0 * f
