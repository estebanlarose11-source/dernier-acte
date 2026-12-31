extends Node
## Le tour de la carte en photos, sans rien sauter : --survol=rues|haut|routes|sites|golf [--part=0/2] [--heure=15] --sortie=dossier (par outils/godot.sh). Une planche de 42 photos : tools/art/planches.py
## rues : chaque rue, dans les deux sens de la grille ; haut : chaque pâté de maisons vu du ciel ; routes : toutes les routes de campagne, tous les 130 m ; sites : chaque endroit de campagne sous quatre angles
var main: Node
func _init(m: Node) -> void: main = m
func opt(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--" + k + "="): return a.get_slice("=", 1)
	return d
func _vues(k: String) -> Array:   # [nom, œil, ce qu'on regarde]
	var L := []
	match k:
		"rues":
			for r in Ville.NZ: for c in Ville.NX:
				if Ville.vide(c, r) or r == Ville.RIV: continue
				var a := Vector3(Ville.OX + c * Ville.PX, 0, Ville.OZ + r * Ville.PZ)
				for q in [["x", Vector3(10, 0, 2), Vector3(48, 0, -3)], ["z", Vector3(-2, 0, 10), Vector3(3, 0, 40)]]:
					var o := Pli.monde(a + q[1]); var b := Pli.monde(a + q[2]); L.append(["%02d_%02d_%s" % [r, c, q[0]], o + Vector3(0, 1.9, 0), b + Vector3(0, 3.6, 0)])
		"haut":
			for r in Ville.NZ: for c in Ville.NX: if not Ville.vide(c, r) and r != Ville.RIV: var p := Ville.centre(c, r); L.append(["%02d_%02d" % [r, c], p + Vector3(0, 78, 58), p])
		"routes":
			for n in Dehors.D.routes:
				var P: Array = Dehors.D.routes[n].p; var d := 999.0
				for i in P.size() - 2: 
					d += Vector2(P[i + 1][0] - P[i][0], P[i + 1][2] - P[i][2]).length(); if d < 130.0: continue
					d = 0.0; var j := i; while j < P.size() - 1 and Vector2(P[j][0] - P[i][0], P[j][2] - P[i][2]).length() < 30.0: j += 1
					L.append(["%s_%04d" % [n, i], Vector3(P[i][0], P[i][1] + 2.2, P[i][2]), Vector3(P[j][0], P[j][1] + 2.0, P[j][2])])
		"sites":
			for n in Dehors.D.sites:
				var s: Array = Dehors.D.sites[n]; var R: float = clampf(s[3] * 0.75, 24.0, 110.0)
				for i in 4: var a := i * PI / 2 + 0.6; var x: float = s[0] + sin(a) * R; var z: float = s[2] + cos(a) * R; L.append(["%s_%d" % [n, i], Vector3(x, Dehors.sol(x, z) + 7.0 + R * 0.12, z), Vector3(s[0], Dehors.sol(s[0], s[2]) + 2.0, s[2])])
		"golf":
			for i in Golf.n_trous(): for q in [[Golf.depart(i), Golf.trou(i)], [Golf.trou(i), Golf.depart(i)]]: var d: Vector3 = (q[1] - q[0]).normalized(); L.append(["trou%d_%d" % [i, L.size() % 2], q[0] - d * 9.0 + Vector3(0, 4, 0), q[0] + d * 20.0 + Vector3(0, 1, 0)])
	return L
func _ready() -> void:
	var k := opt("survol", "rues"); var dos := opt("sortie", "/tmp/survol"); DirAccess.make_dir_recursive_absolute(dos); main.c.visible = false; var p := opt("part", "0/1").split("/")
	RenderingServer.render_loop_enabled = false; var v := Ville.new(); add_child(v); v.add_child(Dehors.new(v)); v.add_child(Usure.new(v)); var c := Camera3D.new(); c.fov = 74; c.far = 6500; add_child(c); c.make_current(); v.regler_heure(float(opt("heure", "14"))); for i in 3: await get_tree().process_frame
	# vite et net : une image suffit, sans lissage dans le temps ni ombres (« --ombres » pour les avoir)
	var vp := get_viewport(); vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = 1.0; v.env.ssao_enabled = false; v.env.glow_enabled = false; v.soleil.shadow_enabled = "--ombres" in OS.get_cmdline_user_args(); if k in ["rues", "haut"]: c.far = 1200.0
	if "--pluie" in OS.get_cmdline_user_args(): RenderingServer.global_shader_parameter_set("mouille", 1.0); v.ciel.set_shader_parameter("couvert", 1.05)
	if opt("que", ""):   # seulement les photos dont le nom commence par…
		var Q := opt("que", "").split(","); RenderingServer.render_loop_enabled = true; var A := _vues(k).filter(func(x): return Array(Q).any(func(y): return str(x[0]).begins_with(y))); await _photos(A, dos, p, v, c); return
	RenderingServer.render_loop_enabled = true; await _photos(_vues(k), dos, p, v, c)
func _photos(L: Array, dos: String, p: PackedStringArray, v: Ville, c: Camera3D) -> void:
	var k := opt("survol", "rues"); print("SURVOL ", k, " : ", L.size(), " photos"); var n := 0; var t := Time.get_ticks_msec()
	for i in L.size():
		if i % int(p[1]) != int(p[0]): continue
		var q: Array = L[i]; c.look_at_from_position(q[1], q[2]); v.autour(q[1])
		for f in (2 if n else 8): await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.resize(480, 270, Image.INTERPOLATE_BILINEAR); im.save_jpg("%s/%s.jpg" % [dos, q[0]], 0.86); n += 1
		if n % 10 == 0: print(n, "  ", (Time.get_ticks_msec() - t) / n, " ms par photo")
	print("FIN SURVOL"); Reglages.partir()
