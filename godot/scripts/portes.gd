class_name Portes
extends RefCounted
## Les portières des voitures : la même carrosserie dessinée deux fois. La voiture ne dessine plus ce qui est dans le cadre de la porte ouverte, la porte ne dessine que ça et tourne sur sa charnière.
## Cadre d'une porte, en mètres : avant, arrière, bas, haut, hauteur du bas des vitres, recul du montant avant, recul du montant arrière (par mètre de haut)
const P := {"205": [0.76, -0.52, 0.27, 1.37, 0.91, 1.15, -0.1], "206": [0.66, -0.62, 0.27, 1.24, 0.83, 1.15, -0.1], "208": [0.8, -0.28, 0.27, 1.36, 0.91, 1.15, -0.1], "500": [0.57, -0.31, 0.27, 1.23, 0.82, 0.8, -0.1], "720s": [0.74, -0.54, 0.27, 1.09, 0.74, 1.15, -0.1], "911": [0.78, -0.5, 0.27, 1.19, 0.8, 1.15, -0.1], "a110": [0.7, -0.58, 0.27, 1.02, 0.69, 1.15, -0.1], "ambulance": [1.72, 0.68, 0.27, 1.58, 1.06, 0.72, 0], "aventador": [0.76, -0.52, 0.27, 1.05, 0.71, 1.15, -0.1], "classeg": [0.87, -0.13, 0.27, 1.85, 1.18, 0.52, 0], "clio": [0.75, -0.27, 0.27, 1.31, 0.96, 1.15, -0.1], "duster": [0.81, -0.21, 0.27, 1.52, 1.19, 1.15, -0.1], "e30": [0.96, -0.36, 0.27, 1.26, 0.84, 1.15, -0.1], "e46": [1.01, -0.2, 0.27, 1.3, 0.87, 1.15, -0.1], "evoque": [0.75, -0.5, 0.27, 1.56, 1.03, 1.15, -0.1], "fourgon": [1.84, 1.15, 0.97, 2.2, 1.46, 0.46, 0], "golf": [0.73, -0.29, 0.27, 1.25, 0.84, 1.15, -0.1], "gta": [0.73, -0.55, 0.27, 1.08, 0.73, 1.15, -0.1], "gtr": [0.83, -0.62, 0.27, 1.22, 0.82, 1.15, -0.1], "logan": [0.9, -0.12, 0.27, 1.43, 0.95, 1.15, -0.1], "mini": [0.73, -0.55, 0.27, 1.27, 0.96, 0.9, -0.1], "model3": [1.06, -0.36, 0.27, 1.35, 0.9, 1.3, -0.1], "mustang": [0.92, -0.58, 0.27, 1.26, 0.84, 1.15, -0.1], "one": [0.81, -0.47, 0.27, 1.08, 0.73, 1.15, -0.1], "police": [0.89, -0.13, 0.27, 1.27, 0.88, 1.15, -0.1], "r34": [0.84, -0.44, 0.27, 1.22, 0.82, 1.15, -0.1], "taxi": [0.92, -0.1, 0.27, 1.26, 0.84, 1.15, -0.1], "twingo": [0.7, -0.5, 0.27, 1.3, 0.95, 1.15, -0.1], "twingo2": [0.67, -0.3, 0.27, 1.38, 0.92, 1.15, -0.1], "pompier": [2.48, 1.33, 1.08, 2.34, 1.6, 0, 0], "voiturette": [0.44, -0.58, 0.27, 1.79, 1.17, 1.15, -0.1]}
const DEUX := ["twingo2", "twingo", "206", "205", "500", "mini", "gta", "e30", "a110", "mustang", "911", "r34", "gtr", "720s", "aventador", "one"]   # deux portes : elles sont plus longues
const HAUT := ["aventador", "720s", "one"]   # elles s'ouvrent vers le ciel
const DIT := ["peinture", "feux", "sale", "style", "deux", "b0", "b1", "b2", "b3", "b4", "b5", "casse"]
static func liste() -> Array: return Auto.CAT.keys().filter(func(m): return a(m))
static func a(m: String) -> bool: return not Auto.POSTE.has(m) and not Auto.SIEGES.has(m) and not Engins.est(m) and m != "helico"
static func cadre(m: String) -> Array:
	if P.has(m): return P[m]
	var J := Auto.infos(m); var zf: float = J.centres[0][2] - J.rayon - 0.14; var h: float = J.taille[1]; var zb := maxf(zf - (1.28 if m in DEUX else 1.02), float(J.centres[2][2]) + J.rayon * 0.6)
	return [zf, zb, 0.27, h - 0.10, h * 0.62, 1.15, -0.1]
static var _hab: Shader
static func dedans(m: String) -> ShaderMaterial:   # l'envers de la carrosserie : garnitures, tapis, ciel de toit
	if _hab == null: _hab = load("res://shaders/habitacle.gdshader")
	var s := ShaderMaterial.new(); s.shader = _hab; regler(s, m); s.set_shader_parameter("taille", Auto.modeles(m).t); return s
static func regler(s: ShaderMaterial, m: String) -> void:
	var c := cadre(m); s.set_shader_parameter("po_a", Vector4(c[0], c[1], c[2], c[3])); s.set_shader_parameter("po_b", Vector4(c[4], c[5], c[6], Auto.infos(m).taille[0] * 0.30))
## où l'on est assis, cote 1 = à gauche
static func siege(m: String, cote: int) -> Vector3:
	var c := cadre(m); var J := Auto.infos(m); return Vector3(cote * float(J.taille[0]) * 0.19, 0.0, lerpf(c[0], c[1], 0.62))
static func poignee(m: String, cote: int) -> Vector3:
	var c := cadre(m); var J := Auto.infos(m); return Vector3(cote * float(J.taille[0]) * 0.46, minf(c[4] - 0.10, 0.92), c[1] + 0.14)
## un vrai siège, un volant, un tableau de bord : la plupart des modèles n'ont rien derrière leurs vitres
static func habitacle(a: Auto) -> Node3D:
	var n := Node3D.new(); n.name = "Habitacle"; var m := a.modele; var J := Auto.infos(m); var c := cadre(m); var l: float = J.taille[0]; var h: float = J.taille[1]
	var fond := MeshInstance3D.new(); fond.mesh = a.caisse.mesh; for i in fond.mesh.get_surface_count(): fond.set_surface_override_material(i, dedans(m))
	fond.name = "fond"; fond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(fond)
	var cuir := _mat("", Color("1b1c20"), 0.62); var noir := _mat("", Color("0e0f11"), 0.8); var alu := _mat("", Color("8d9196"), 0.35, 0.8)
	var s0: float = clampf(h * 0.24, 0.24, 0.62) + (0.45 if h > 2.0 else 0.0)
	for x in [1, -1]:
		var p := siege(m, x); var g := Node3D.new(); g.position = Vector3(p.x, s0, p.z); n.add_child(g)
		_bloc(g, Vector3(0.46, 0.16, 0.50), Vector3(0, 0.06, 0.04), Vector3(-0.10, 0, 0), cuir)
		_bloc(g, Vector3(0.45, minf(0.60, h * 0.42), 0.14), Vector3(0, 0.14 + minf(0.30, h * 0.21), -0.27), Vector3(-0.24, 0, 0), cuir)
		for y in [-1, 1]: _bloc(g, Vector3(0.09, 0.20, 0.46), Vector3(y * 0.21, 0.10, 0.03), Vector3(-0.10, 0, 0), cuir); _bloc(g, Vector3(0.09, minf(0.48, h * 0.34), 0.20), Vector3(y * 0.20, 0.38, -0.25), Vector3(-0.24, 0, 0), cuir)
		_bloc(g, Vector3(0.26, 0.17, 0.10), Vector3(0, 0.20 + minf(0.60, h * 0.42), -0.38), Vector3(-0.2, 0, 0), cuir)
	var zt: float = c[0] - 0.02; _bloc(n, Vector3(l * 0.76, 0.24, 0.34), Vector3(0, s0 + 0.42, zt), Vector3(0.12, 0, 0), noir); _bloc(n, Vector3(0.20, 0.26, 0.90), Vector3(0, s0 - 0.02, zt - 0.55), Vector3.ZERO, noir); _bloc(n, Vector3(l * 0.78, 0.05, 1.5), Vector3(0, s0 - 0.17, zt - 0.62), Vector3.ZERO, noir)
	var v := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 0.155; t.outer_radius = 0.187; t.rings = 32; t.ring_segments = 10; v.mesh = t; v.material_override = noir; v.position = Vector3(l * 0.19, s0 + 0.44, zt - 0.30); v.rotation.x = -1.18; n.add_child(v)
	var mo := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.055; cy.bottom_radius = 0.05; cy.height = 0.05; mo.mesh = cy; mo.material_override = noir; v.add_child(mo)
	for q in 3: _bloc(v, Vector3(0.028, 0.014, 0.15), Vector3(0, 0, 0.09).rotated(Vector3.UP, q * TAU / 3 + PI / 2), Vector3(0, q * TAU / 3 + PI / 2, 0), alu)
	var lu := OmniLight3D.new(); lu.light_color = Color("ffe6bd"); lu.light_energy = 0.55; lu.omni_range = 1.5; lu.position = Vector3(0, h - 0.24, lerpf(c[0], c[1], 0.5)); n.add_child(lu)   # le plafonnier s'allume avec la porte
	return n
static func _mat(_t: String, c: Color, r: float, me := 0.0) -> StandardMaterial3D: var s := StandardMaterial3D.new(); s.albedo_color = c; s.roughness = r; s.metallic = me; return s
static func _bloc(p: Node3D, t: Vector3, o: Vector3, r: Vector3, m: Material) -> void:   # un coussin : coins très arrondis
	var n := MeshInstance3D.new(); n.mesh = _coussin(t); n.material_override = m; n.position = o; n.rotation = r; p.add_child(n)
static var _co := {}
static func _coussin(t: Vector3) -> ArrayMesh:
	if _co.has(t): return _co[t]
	var r := minf(t.x, minf(t.y, t.z)) * 0.40; var N := 10; var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var d := t / 2 - Vector3.ONE * r
	for f in 6:
		var ax := f / 2; var sg := 1.0 if f % 2 == 0 else -1.0
		for i in N:
			for j in N:
				var q := []
				for w in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
					var u := Vector3.ZERO; u[ax] = sg; u[(ax + 1) % 3] = lerpf(-1, 1, float(w[0]) / N); u[(ax + 2) % 3] = lerpf(-1, 1, float(w[1]) / N)
					var p := u * t / 2; var e := p.clamp(-d, d); var nn := (p - e).normalized(); q.append([e + nn * r, nn])
				for k in ([0, 2, 1, 0, 3, 2] if sg > 0 else [0, 1, 2, 0, 2, 3]): s.set_normal(q[k][1]); s.add_vertex(q[k][0])
	_co[t] = s.commit(); return _co[t]
## ouvre ou ferme (o de 0 à 1) ; rend le battant
static func ouvrir(a: Auto, cote: int, o: float) -> void:
	var D: Dictionary = a._po
	if o <= 0.001:
		if D.has(cote): D[cote].queue_free(); D.erase(cote)
		if not D.has(1) and not D.has(-1) and D.has("h"): D.h.queue_free(); D.erase("h")
		_masque(a); return
	if not D.has("h"): D.h = habitacle(a); a.caisse.add_child(D.h)
	if not D.has(cote):
		var c := cadre(a.modele); var g := Vector3(cote * Auto.infos(a.modele).taille[0] * 0.44, 0.0, c[0]); if a.modele in HAUT: g.y = c[4] - 0.2
		var n := Node3D.new(); n.position = g; a.caisse.add_child(n); D[cote] = n
		for x in 2:
			var q := MeshInstance3D.new(); q.mesh = a.caisse.mesh; q.position = -g; n.add_child(q); q.set_instance_shader_parameter("ouvre", -float(1 if cote > 0 else 2))
			if x == 0:
				for k in DIT: var v = a.caisse.get_instance_shader_parameter(k); if v != null: q.set_instance_shader_parameter(k, v)
			else:
				for i in q.mesh.get_surface_count(): q.set_surface_override_material(i, dedans(a.modele)); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_masque(a)
	var k := smoothstep(0.0, 1.0, o); D[cote].rotation = Vector3(0.95 * k, -0.22 * cote * k, 0) if a.modele in HAUT else Vector3(0, -1.12 * cote * k, 0)
static func _masque(a: Auto) -> void:
	var f := float((1 if a._po.has(1) else 0) + (2 if a._po.has(-1) else 0)); a.caisse.set_instance_shader_parameter("ouvre", f)
	if a._po.has("h"): a._po.h.get_node("fond").set_instance_shader_parameter("ouvre", f)
