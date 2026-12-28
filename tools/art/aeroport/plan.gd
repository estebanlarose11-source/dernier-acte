extends SceneTree
## Le dessin de l'aéroport pour la carte (1 point = 2 m, déjà tourné) : godot --headless --path godot --script ../tools/art/aeroport/plan.gd
func _init() -> void:
	var d: Dictionary = FileAccess.open_compressed("res://data/aeroport.bin", FileAccess.READ, FileAccess.COMPRESSION_ZSTD).get_var(); var s: Node = load("res://assets/aeroport/sol.scn").instantiate(); var g: MeshInstance3D = s.get_child(0); var m: ShaderMaterial = g.mesh.surface_get_material(0)
	var p: Image = m.get_shader_parameter("plan").get_image(); var c: Vector4 = m.get_shader_parameter("cadre"); if p.is_compressed(): p.decompress()
	var W := 1340; var H := 880; var r := Image.create(W, H, false, Image.FORMAT_RGB8); print("plan ", p.get_size(), " cadre ", c)
	for j in H: for i in W:
		var x := 1340.0 - i * 2.0 - 1; var z := 880.0 - j * 2.0 - 1; var q := p.get_pixel(clampi(int((x - c.x) / c.z * p.get_width()), 0, p.get_width() - 1), clampi(int((z - c.y) / c.w * p.get_height()), 0, p.get_height() - 1))
		r.set_pixel(i, j, Color("37583f").lerp(Color("4b5763"), 1.0 - q.g).lerp(Color("66758a"), q.r))
	var boite := func(x0: float, z0: float, x1: float, z1: float, k: Color): r.fill_rect(Rect2i(int((1340 - x1) / 2), int((880 - z1) / 2), maxi(1, int((x1 - x0) / 2)), maxi(1, int((z1 - z0) / 2))), k)
	for j in H: for i in W:   # ce qui est en hauteur : viaducs et rampes
		var x := 1340.0 - i * 2.0 - 1; var z := 880.0 - j * 2.0 - 1; var h := haut(d.niveaux.ville, x, z); if h > 0.3: r.set_pixel(i, j, Color("7d8da3").lerp(Color("a9b8c9"), clampf(h / 5.2, 0, 1)))
	for z in d.niveaux.ville.zones: if not z[4] in ["satellite", "sous1", "sous2"] and z[5] != 0.0 and not (z[4].begins_with("terminal") and z[2] - z[0] < 400): boite.call(z[0], z[1], z[2], z[3], Color("9aa9ba")); boite.call(z[0] + 2, z[1] + 2, z[2] - 2, z[3] - 2, Color("7f93ad"))
	for a in d.avions:
		var L: float = {"avion": 17.0, "cargo": 26.0, "jet": 7.0, "turbo": 9.0, "petit": 4.0}.get(a[0], 8.0); var u := Vector2(cos(a[3]), -sin(a[3])); var v := Vector2(-u.y, u.x)
		for t in range(-20, 21): for e in [u * L * t / 20.0, v * L * 0.9 * t / 20.0]: var k := Vector2i(int((1340 - a[1] - e.x) / 2), int((880 - a[2] - e.y) / 2)); if Rect2i(0, 0, W, H).has_point(k): r.set_pixelv(k, Color("e6edf4"))
	r.save_webp("res://assets/ui/aeroport.webp", true, 0.92); r.save_png("/tmp/plan_aero.png"); quit()
func haut(v: Dictionary, x: float, z: float) -> float:
	var l = v.carres.get(Vector2i(floori(x / 8.0), floori(z / 8.0)))
	if l == null: return v.base
	if l is float: return l
	for i in range(l.size() - 1, -1, -1):
		var e: Array = l[i]
		if e[0] < 2 and x >= e[1] and x < e[3] and z >= e[2] and z < e[4]: return e[5] if e[0] == 0 else lerpf(e[5], e[6], (x - e[1]) / (e[3] - e[1]) if e[7] == 0 else (z - e[2]) / (e[4] - e[2]))
		if e[0] == 2: var q := (x - float(e[1])) ** 2 + (z - float(e[2])) ** 2; if q >= e[3] and q < e[4]: return e[5]
		if e[0] == 3: var p: Vector2 = Vector2(x, z) - e[1]; var u: float = p.dot(e[2]); if u >= 0 and u <= e[3] and absf(p.cross(e[2])) <= e[4]: return lerpf(e[5], e[6], u / e[3])
	return v.base
