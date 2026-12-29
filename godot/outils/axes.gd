extends Node
## Chaque véhicule va-t-il droit devant ? --axes (sans image) : pour chacun, l'angle entre son avant et son axe de symétrie, et son décalage de côté.
func _pts(n: Node, T: Transform3D, P: PackedVector3Array) -> void:
	if n is Node3D: T = T * n.transform
	if n is MeshInstance3D and n.mesh and n.visible:
		for i in n.mesh.get_surface_count(): var V: PackedVector3Array = n.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]; var pas := maxi(1, V.size() / 6000); for j in range(0, V.size(), pas): P.append(T * V[j])
	for c in n.get_children(): _pts(c, T, P)
static func note(P: PackedVector3Array, an: float, dx: float) -> float:      # part des points sans jumeau de l'autre côté de l'axe
	var B := {}; var c := cos(an); var s := sin(an); var q := 0.12
	var R := PackedVector3Array(); for p in P: R.append(Vector3(p.x * c - p.z * s - dx, p.y, p.x * s + p.z * c))
	for p in R: B[Vector3i((p / q).round())] = true
	var n := 0; for p in R: if not B.has(Vector3i((Vector3(-p.x, p.y, p.z) / q).round())): n += 1
	return float(n) / R.size()
func _ready() -> void:
	if DisplayServer.get_name() != "headless": planche(); return
	var L := Auto.CAT.keys(); for k in Engins.TOUS: if not k in L: L.append(k)
	Dehors.new(Ville.new()) if Dehors.MES.is_empty() else null
	for a in OS.get_cmdline_user_args(): if a.begins_with("--de="): L = Array(a.substr(5).split(","))
	for k in L:
		var a := Auto.new(k); add_child(a); var P := PackedVector3Array(); for c in a.get_children(): _pts(c, Transform3D.IDENTITY, P)
		if P.size() < 10: print("AXE %s vide" % k); a.free(); continue
		var Q := PackedVector3Array(); var z := 1.0; var b := AABB(P[0], Vector3.ZERO); for p in P: b = b.expand(p)
		z = 5.0 / maxf(b.size.z, b.size.x); for i in range(0, P.size(), maxi(1, P.size() / 5000)): Q.append(P[i] * z)
		var m := 9.0; var an := 0.0; var de := 0.0
		for pas in [[-90.0, 90.0, 3.0], [-3.0, 3.0, 0.5]]:
			var c0 := an
			for h in int((pas[1] - pas[0]) / pas[2]) + 1:
				for x in [-0.1, 0.0, 0.1]: var g: float = c0 + deg_to_rad(pas[0] + h * pas[2]); var v := note(Q, g, x) + absf(g) * 0.02; if v < m - 0.002: m = v; an = g; de = x / z
		print("AXE %-11s %s angle %5.1f°  décalage %5.2f  dissymétrie %.2f (droit %.2f)  taille %s centre %s" % [k, "<<<" if absf(an) > 0.02 else "   ", rad_to_deg(an), de, m, note(Q, 0, 0), b.size.snappedf(0.1), b.get_center().snappedf(0.1)]); a.free()
	get_tree().quit()
## --axes=image : tous vus de dessus, l'avant vers le haut
func planche() -> void:
	var dos := "/tmp/cap"; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): dos = a.substr(9)
	var L := Auto.CAT.keys(); for k in Engins.TOUS: if not k in L: L.append(k)
	Dehors.charger(); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.45, 0.5, 0.45); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.9; we.environment = e; add_child(we); var so := DirectionalLight3D.new(); so.rotation = Vector3(-1.1, 0.5, 0); add_child(so)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 5.2; c.position = Vector3(0, 30, 0); c.rotation = Vector3(-PI / 2, PI, 0); add_child(c)
	for i in L.size():
		var a := Auto.new(L[i]); add_child(a); a.poser(Vector3.ZERO, 0.0); a.set_process(false); a.set_physics_process(false); var g: float = 1.15 / maxf(a.t().x, a.t().z); var n := Node3D.new(); add_child(n); a.reparent(n); n.scale = Vector3.ONE * g; n.position = Vector3(4.0 - (i % 13) * 0.67 if false else 4.2 - (i % 8) * 1.2, 0, 1.95 - (i / 8 % 4) * 1.25)
		var l := Label3D.new(); l.text = L[i]; l.font_size = 26; l.pixel_size = 0.004; l.rotation = Vector3(-PI / 2, PI, 0); l.position = n.position + Vector3(0, 8, -0.60); add_child(l); var t := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.006, 0.01, 1.2); t.mesh = b; t.position = n.position + Vector3(0, 10, 0); add_child(t); n.add_to_group("pl"); l.add_to_group("pl"); t.add_to_group("pl")
		if i % 32 == 31 or i == L.size() - 1:
			for j in 5: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/axes%d.png" % [dos, i / 32]); for x in get_tree().get_nodes_in_group("pl"): x.free()
	get_tree().quit()
