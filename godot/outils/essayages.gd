extends Node3D
## Toutes les combinaisons de vêtements, à la recherche des trous : --essayages=m:hb (m ou f ; hb hauts et bas, th têtes et hauts, bc bas et chaussures, tc têtes et chapeaux) [--part=0/3] --sortie=dossier
## L'envers du tissu est peint en rose vif : ce qu'on en voit de l'extérieur est un trou. Demande un écran (outils/godot.sh 1600x900).
const N := 12
var dos := "/tmp/cap"; var L := []; var notes := []
func _ready() -> void:
	var q := ""; var part := [0, 1]; for a in OS.get_cmdline_user_args():
		if a.begins_with("--essayages="): q = a.substr(12)
		if a.begins_with("--part="): part = Array(a.substr(7).split("/")).map(func(x): return int(x))
		if a.begins_with("--sortie="): dos = a.substr(9)
	DirAccess.make_dir_recursive_absolute(dos); Habits.trous = true; var fe := q[0] == "f"; var T: Array = Allure.TETES[fe]; var P := []
	for i in 3: P.append(Habits.TABLES[i].keys().filter(func(k): return Habits.va(i, k, fe)))
	match q.substr(2):
		"hb": for h in P[0]: for b in P[1]: L.append([T[0], h, b, "", ""])
		"th": for t in T: for h in P[0]: L.append([t, h, "jeanb" if not fe else "jeanj", "", ""])
		"bc": for b in P[1]: for c in P[2]: L.append([T[0], "zippe" if not fe else "teef", b, c, ""])
		"tc": for t in T: for c in [""] + Habits.T.keys(): L.append([t, "", "", "", c])
		_: for x in q.substr(2).split(","): L.append(Array(x.split("+")))      # m:tête+haut+bas+pieds+chapeau
	var X := []; for i in L.size(): if i * part[1] / L.size() == part[0]: X.append(L[i])
	L = X; var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.35, 0.55, 0.35); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.7; we.environment = e; add_child(we); var so := DirectionalLight3D.new(); so.rotation = Vector3(-0.7, 0.5, 0); so.light_energy = 0.8; add_child(so)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.keep_aspect = Camera3D.KEEP_HEIGHT; c.size = 4.3; add_child(c); c.position = Vector3(0, 2.05 + 2.4, 9.7); c.rotation.x = -0.24; c.far = 30
	for d in range(0, L.size(), N * 2):
		var A := []; for i in range(d, mini(d + N * 2, L.size())):
			var z: Array = L[i]; var p := Perso.new(z[0]); add_child(p); Allure.poser(p, z[0], "#0.0.0.0.5.5" + Habits.ecrire([[z[1], 0, 0], [z[2], 0, 0], [z[3], 0, 0], [z[4], 0, 0], ["", 0, 0], 0])); var k := i - d; p.position = Vector3(-3.5 + (k % N) * 0.636, 2.12 if k < N else 0.0, 0); p.vivre({"x": p.position.x, "y": p.position.y, "z": 0.0, "yaw": 0.0, "an": "", "mv": 0.0}, 0.016, false); A.append(p)
		for vue in 2:
			for p in A: p.vivre({"x": p.position.x, "y": p.position.y, "z": 0.0, "yaw": 0.35 + PI * vue, "an": "", "mv": 0.0}, 0.2, false); p.rotation.y = 0.35 + PI * vue
			for i in 2: await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); var s := im.get_height() / 4.3; var pire := 0
			for k in A.size():
				var o := c.unproject_position(A[k].position) * (im.get_height() / float(get_viewport().get_visible_rect().size.y)); var B := {}; var plein := 0
				for y in range(int(o.y - 1.88 * s), int(o.y + 0.1 * s), 1): for x in range(int(o.x - 0.31 * s), int(o.x + 0.31 * s), 1):
					if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height(): continue
					var t := im.get_pixel(x, y); var h := (o.y - y) / s; if t.r > 0.75 and t.b > 0.75 and t.g < 0.3: var b := "tête" if h > 1.52 else "cou" if h > 1.36 else "buste" if h > 1.08 else "taille" if h > 0.80 else "jambes" if h > 0.25 else "pieds"; B[b] = B.get(b, 0) + 1
					elif h > 1.55 and absf(t.r - t.g) + absf(t.b - t.g) > 0.0 and not (t.g > t.r + 0.1 and t.g > t.b + 0.1): plein += 1
				var n := 0; for b in B: n += B[b]
				pire = maxi(pire, n); notes.append([n, "+".join(L[d + k]), ["devant", "dos"][vue], B, plein])
			if pire > 25 or L.size() < 60: im.save_png("%s/%s_%d_%d_%d.png" % [dos, q.substr(0, 4).replace(":", ""), part[0], d / N / 2, vue])
		for p in A: p.free()
		if Habits._m.size() > 40: Habits._m.clear()
	notes.sort_custom(func(a, b): return a[0] > b[0]); print("ESSAYAGES %s : %d tenues, %d vues avec trou" % [q, L.size(), notes.filter(func(x): return x[0] > 12).size()]); for x in notes.filter(func(x): return x[0] > 12).slice(0, 400): print("  %4d  %s  %s  %s" % [x[0], x[1], x[2], x[3]])
	notes.sort_custom(func(a, b): return a[4] < b[4]); print("VISAGES les plus petits : "); for x in notes.slice(0, 8): print("  %d %s %s" % [x[4], x[1], x[2]])
	get_tree().quit()
