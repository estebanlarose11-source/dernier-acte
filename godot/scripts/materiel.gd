class_name Materiel extends RefCounted
## Les objets de l'atelier et du butin (plants, pains, colis, billets, verrerie, porte de coffre…) : modèles de Sketchfab, auteurs dans assets/ville/credits_materiel.json.
## Refaire : python3 -W ignore tools/art/ville_modeles.py materiel
static var MES := {}
static func mesh(n: String) -> Mesh:
	if MES.is_empty():
		var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_materiel.json")); var MAT := Ville.matieres(J._mat); var s: Node3D = load("res://assets/ville/materiel.glb").instantiate()
		for q: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
			var m := q.mesh; for k in m.get_surface_count(): m.surface_set_material(k, MAT[str(m.surface_get_material(k).resource_name).get_slice(".", 0)])
			MES[str(q.name)] = m
		s.free()
	return MES.get(n)
static func a(n: String) -> bool: return mesh(n) != null
static func poser(ou: Node3D, n: String, p: Vector3, r := 0.0, e := 1.0, couche := 2) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = mesh(n); i.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p); i.layers = couche; ou.add_child(i); return i
## beaucoup de fois le même objet, en un seul dessin par matière
static func semer(ou: Node3D, n: String, T: Array, couche := 2) -> void:
	if T.is_empty(): return
	var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.mesh = mesh(n); M.instance_count = T.size(); for i in T.size(): M.set_instance_transform(i, T[i])
	var q := MultiMeshInstance3D.new(); q.multimesh = M; q.layers = couche; ou.add_child(q)
