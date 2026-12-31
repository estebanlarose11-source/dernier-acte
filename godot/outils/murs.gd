extends Node
## Ce qu'on voit doit arrêter le joueur : un fantôme de la taille du joueur parcourt chaque lieu et signale les murs et les meubles qu'il traverse.
## godot --headless --path . -- --murs=banque,tabac  (tout : --murs=tout)
const TOUS := ["banque", "planque", "tabac", "epicerie", "station", "bijouterie", "laverie", "friperie", "boulangerie", "bar", "pharmacie", "caviste", "telephonie", "change", "preteur", "agence", "faubourg", "boreale", "delorme", "galerie", "yacht", "train", "souveraine", "casinof", "raffinerie", "r_loups", "r_freres", "r_cercle"]
const P := 0.25
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var L: Array = []; for a in OS.get_cmdline_user_args(): if a.begins_with("--murs="): L = TOUS if a == "--murs=tout" else Array(a.substr(7).split(","))
	var tot := 0
	for l in L: tot += await voir(l)
	print("MURS TRAVERSÉS : ", tot); get_tree().quit(0 if tot == 0 else 1)
func voir(lieu: String) -> int:
	var op := {}; if lieu not in ["banque", "planque"]: Campagne.C.cible = lieu; op = Campagne.options(); op.arr = "client"
	var j: Jeu = await main._monter(lieu, "casse" if op else lieu, op, true)
	for k in Carte.corps_portes: Carte.corps_portes[k].collision_layer = 0
	var vus := StaticBody3D.new(); vus.collision_layer = 1 << 7; vus.collision_mask = 0; main.boite.add_child(vus); var noms := []
	var sauf: Array = [j.monde.pivot, j.monde.volet, j.monde.mur_tunnel, j.monde.rideau] if lieu == "banque" else j.monde.gates.values()
	for mi: MeshInstance3D in main.boite.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.mesh == null or mi.skin != null or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY or j.j.is_ancestor_of(mi) or sauf.any(func(g): return g == mi or g.is_ancestor_of(mi)): continue
		var q: Node = mi; var perso := false
		while q: perso = perso or q is Skeleton3D or q is Perso; q = q.get_parent()
		var bb: AABB = mi.global_transform * mi.get_aabb(); if perso or bb.size.y < 0.45 or maxf(bb.size.x, bb.size.z) < 0.25: continue
		var f := mi.mesh.create_trimesh_shape(); if f == null: continue
		f.backface_collision = true; var c := CollisionShape3D.new(); c.shape = f; c.transform = mi.global_transform; vus.add_child(c); var o: Node = mi; while o.get_parent() != j.monde and o.get_parent() != main.decor and o.get_parent(): o = o.get_parent()
		noms.append(str(o.name) + "/" + str(mi.name) + " " + str(bb.size.snappedf(0.1)))
	for i in 3: await get_tree().physics_frame
	var w := j.get_world_3d().direct_space_state; var cyl := CylinderShape3D.new(); cyl.radius = 0.31; cyl.height = 1.2; var qs := PhysicsShapeQueryParameters3D.new(); qs.shape = cyl; qs.collision_mask = 11
	var file := []; var vu := {}; var dep := [Vector3(j.S.pl.x, j.S.pl.y, j.S.pl.z)]
	for d in dep: var k := Vector3i(roundi(d.x / P), roundi(d.y / 0.5), roundi(d.z / P)); vu[k] = d.y; file.append([k, d.y])
	var res := {}; var n := 0
	while n < file.size():
		var k: Vector3i = file[n][0]; var y: float = file[n][1]; n += 1; var a := Vector3(k.x * P, y, k.z * P)
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var b := Vector3((k.x + dd.x) * P, y, (k.z + dd.y) * P); var s := Carte.sol(b.x, b.z, y, 0.55); if s < -90 or s < y - 0.6 or absf(b.x) > 34 or b.z > 34 or b.z < -46: continue
			b.y = s; qs.transform = Transform3D(Basis.IDENTITY, b + Vector3(0, 1.05, 0)); if w.intersect_shape(qs, 1): continue
			for h in [0.65, 1.1, 1.55]:
				var r := w.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3(0, h, 0), b + Vector3(0, h, 0), 1 << 7))
				if r and absf(r.normal.y) < 0.7:
					var g := "%s  (%.0f, %.1f, %.0f)" % [noms[r.shape], r.position.x, snappedf(s, 0.5), r.position.z]; res[g] = res.get(g, 0) + 1
			var kb := Vector3i(k.x + dd.x, roundi(s / 0.5), k.z + dd.y); if not vu.has(kb): vu[kb] = s; file.append([kb, s])
	var L := res.keys(); L.sort_custom(func(a, b): return res[a] > res[b]); print("== ", lieu, " : ", file.size(), " cases, ", noms.size(), " objets, ", res.size(), " endroits"); for x in L.slice(0, 400): print("   ", res[x], "  ", x)
	return res.size()
