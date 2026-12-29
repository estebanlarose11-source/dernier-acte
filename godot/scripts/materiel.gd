class_name Materiel extends RefCounted
## Les objets de l'atelier et du butin (plants, pains, colis, billets, verrerie, porte de coffre…) : modèles de Sketchfab, auteurs dans assets/ville/credits_materiel.json.
## Refaire : python3 -W ignore tools/art/ville_modeles.py materiel (ou nuit : canapés, bouteilles, verres, projecteurs, cordons, tables de poker)
static var MES := {}
static func mesh(n: String) -> Mesh:
	if MES.is_empty():
		for lot in ["materiel", "nuit", "brut", "vie", "pro", "musee"]:
			var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_%s.json" % lot)); var MAT := Ville.matieres(J._mat); var s: Node3D = load("res://assets/ville/%s.glb" % lot).instantiate()
			if lot == "nuit": MAT["verres_0"] = _verre(); MAT["champagne_0"] = _bouteille()
			for q: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
				var m := q.mesh; for k in m.get_surface_count(): m.surface_set_material(k, MAT[str(m.surface_get_material(k).resource_name).get_slice(".", 0)])
				MES[str(q.name)] = m
			s.free()
	return MES.get(n)
static func _verre() -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.86, 0.92, 1.0, 0.22); m.roughness = 0.04; m.metallic_specular = 0.9; m.rim_enabled = true; m.rim = 0.6; m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m
static func _bouteille() -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(0.02, 0.05, 0.025); m.roughness = 0.08; m.metallic_specular = 0.8; return m
## teinter un cuir ou un velours
static func teindre(i: GeometryInstance3D, c: Color) -> void: i.set_instance_shader_parameter("genre", Vector4(c.r, c.g, c.b, 0.0))
static func a(n: String) -> bool: return mesh(n) != null
static func poser(ou: Node3D, n: String, p: Vector3, r := 0.0, e := 1.0, couche := 2) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = mesh(n); i.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p); i.layers = couche; ou.add_child(i); return i
## beaucoup de fois le même objet, en un seul dessin par matière
static func semer(ou: Node3D, n: String, T: Array, couche := 2) -> void:
	if T.is_empty(): return
	var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.mesh = mesh(n); M.instance_count = T.size(); for i in T.size(): M.set_instance_transform(i, T[i])
	var q := MultiMeshInstance3D.new(); q.multimesh = M; q.layers = couche; ou.add_child(q)
