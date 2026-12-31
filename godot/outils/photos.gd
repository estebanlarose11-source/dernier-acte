extends Node
## Le studio photo du jeu : une image de chaque voiture et de chaque tenue, pour les menus.
## godot -- --photos=autos[:de:à], tenues ou gens (l'équipe et les masques) --sortie=dossier ; puis python3 tools/art/photos.py dossier (réduit et range dans assets/ui)
var main: Node
func _init(m: Node) -> void: main = m
func _lum(p: Vector3, vers: Vector3, e: float, c := Color.WHITE, a := 60.0) -> void:
	var l := SpotLight3D.new(); add_child(l); l.look_at_from_position(p, vers); l.light_energy = e; l.light_color = c; l.spot_range = 40; l.spot_angle = a; l.light_size = 0.8; l.shadow_enabled = e > 3; l.spot_attenuation = 0.6; l.light_specular = 0.025
func _ready() -> void:
	main.c.visible = false; var quoi := "autos"; var dos := "/tmp/cap"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--photos="): quoi = a.substr(9)
		if a.begins_with("--sortie="): dos = a.substr(9)
	DirAccess.make_dir_recursive_absolute(dos); Hud.polices(); Dehors.charger()
	var W := WorldEnvironment.new(); var e := Environment.new(); W.environment = e; e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.030, 0.032, 0.036); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.75, 0.80, 0.88); e.ambient_light_energy = 0.6; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.25; e.ssr_enabled = true; e.ssao_enabled = true; add_child(W)
	var sol := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(140, 140); sol.mesh = pl; sol.material_override = Piece.mat("beton_sol", Color(0.20, 0.205, 0.215), 0.12, 0.42); add_child(sol)
	var c := Camera3D.new(); add_child(c); c.make_current()
	for q in [[Vector3(0, 7.5, 0), Vector3(9.0, 0.1, 3.0)], [Vector3(-9, 4.5, 6), Vector3(0.1, 4.0, 7.0)], [Vector3(9, 4.5, 3), Vector3(0.1, 3.0, 8.0)]]:   # les panneaux lumineux, vus dans la carrosserie
		var m := MeshInstance3D.new(); var bo := BoxMesh.new(); bo.size = q[1]; m.mesh = bo; m.material_override = Piece.lum(Color(0.93, 0.97, 1.0), 3.2); m.position = q[0]; m.layers = 512; add_child(m)
	c.cull_mask = 0xFFFFF ^ 512; _lum(Vector3(-5, 8, 9), Vector3(0, 0.5, 0), 3.4, Color(1.0, 0.97, 0.92)); _lum(Vector3(9, 5, 5), Vector3(0, 0.6, 0), 1.3, Color(0.80, 0.90, 1.0)); _lum(Vector3(5, 6, -9), Vector3(0, 0.6, 0), 2.2, Color(1.0, 0.85, 0.62)); _lum(Vector3(-8, 5, -7), Vector3(0, 0.6, 0), 1.4, Color(0.72, 0.85, 1.0))
	var so := ReflectionProbe.new(); so.size = Vector3(40, 18, 40); so.position = Vector3(0, 1.4, 0); so.update_mode = ReflectionProbe.UPDATE_ONCE; so.cull_mask = 512; so.intensity = 1.0; so.ambient_mode = ReflectionProbe.AMBIENT_COLOR; so.ambient_color = Color(0.6, 0.66, 0.74); so.ambient_color_energy = 0.35; add_child(so)
	if quoi.begins_with("autos"):
		var K := Auto.CAT.keys(); if ":" in quoi: K = K.slice(int(quoi.get_slice(":", 1)), int(quoi.get_slice(":", 2)))
		var T := ["8b1218", "1d2b45", "c9ccd0", "17181b", "c47a12", "2e4a3a", "e8e6e0", "5b6068"]
		for k: String in K:
			var a := Auto.new(k) if Engins.est(k) or k == "helico" else Auto.de({"m": k, "c": T[hash(k) % T.size()]}); add_child(a); a.poser(Vector3.ZERO, 0.0); await get_tree().process_frame
			var t: Vector3 = a.t(); var g := maxf(t.z, t.x) * 0.62 + t.x * 0.30; g = maxf(g, t.y * 1.25); c.fov = 26; var d := g / tan(deg_to_rad(13.0)) * 0.60; _toile(c, d * 3.0); var v := Vector3(0.62, 0.20, 0.78).normalized(); c.far = d * 6 + 60; c.look_at_from_position(Vector3(0, t.y * 0.42, 0) + v * d, Vector3(0, t.y * 0.40, 0))
			await _prendre(dos, k); a.queue_free()
	elif quoi == "visages":      # les employés : les passants de la ville, un portrait chacun
		c.fov = 16; _toile(c, 6.0)
		for i in Mines.PRETS:
			var p := Mines.perso(i); add_child(p); Mines.habiller(p); for j in 8: p.vivre({"x": 0.0, "y": 0.0, "z": 0.0, "yaw": 0.22, "an": "", "mv": 0.0}, 0.1, false)
			c.look_at_from_position(Vector3(0.0, 1.60, 2.2), Vector3(0, 1.56, 0)); await _prendre(dos, "e_%d" % i); p.queue_free()
	elif quoi == "gens":
		c.fov = 20; _toile(c, 6.0); var L := []; var dec: Node = load("res://scripts/decor.gd").new(); var av := ArmesVille.new(null); av.objet("arme_xd").free(); for z in ["capuche", "masque", "masque2"]: dec.objets[z] = [[ArmesVille.objets.get(z), Transform3D.IDENTITY]]
		for i: String in Campagne.GENS: L.append(["g_" + i, [[Campagne.GENS[i].mod, ""]]])
		for i: String in Tenues.MASQUES: var M: Array = Tenues.MASQUES[i].m; L.append(["m_" + i, [["Male_Adult_17", M[0]], ["Male_Adult_08", M[1]]]])
		for q in L:
			var P := []; var n: int = q[1].size()
			for j in n: var p := Perso.new(q[1][j][0]); add_child(p); p.femme = "Female" in q[1][j][0]; p.equiper(dec, "", q[1][j][1]); P.append(p)
			for i in 8: for j in n: P[j].vivre({"x": 0.0 if n == 1 else -0.27 + 0.54 * j, "y": 0.0, "z": 0.0, "yaw": 0.25 if n == 1 else 0.2 - 0.4 * j, "an": "", "mv": 0.0, "masque": n == 2}, 0.1, false)
			c.look_at_from_position(Vector3(0.0, 1.62, 2.1 if n == 1 else 2.5), Vector3(0, 1.55, 0)); await _prendre(dos, q[0]); for p in P: p.queue_free()
		for a: String in Campagne.ARSENAL:
			var o := av.objet("arme_" + a); add_child(o); var bo: AABB = (o.get_child(0) as MeshInstance3D).mesh.get_aabb(); o.position = Vector3(0, 1.6, 0) - bo.get_center(); (o.get_child(0) as MeshInstance3D).layers = 1
			var g := maxf(maxf(bo.size.z, bo.size.x) * 0.62, bo.size.y * 1.1); c.near = 0.02; var d := g / tan(deg_to_rad(10.0)) * 0.72; _toile(c, d + 1.2); c.look_at_from_position(Vector3(0, 1.6, 0) + Vector3(-0.93, 0.12, 0.34).normalized() * d, Vector3(0, 1.6, 0)); await _prendre(dos, "a_" + a); o.queue_free()
	else:
		c.fov = 24; _toile(c, 9.0)
		for k: String in Tenues.TENUES:
			var T: Dictionary = Tenues.TENUES[k]; var L := []
			for q in [[T.h[0], -0.34, 0.22], [T.f[0], 0.36, -0.20]]:
				var mo: String = q[0].get_slice("|", 0); var p := Perso.new(mo); add_child(p); p.femme = "Female" in mo; p.equiper(null); Tenues.teindre(p, mo, q[0].get_slice("|", 1) if "|" in q[0] else ""); p.vivre({"x": q[1], "y": 0.0, "z": 0.0, "yaw": q[2], "an": "", "mv": 0.0}, 0.03, false); L.append(p)
			c.look_at_from_position(Vector3(0.0, 1.30, 4.3), Vector3(0, 1.10, 0))
			for i in 8: for p in L: p.vivre({"x": p.position.x, "y": 0.0, "z": 0.0, "yaw": 0.22 if p.position.x < 0 else -0.20, "an": "", "mv": 0.0}, 0.1, false)
			await _prendre(dos, "t_" + k); for p in L: p.queue_free()
	get_tree().quit()
func _prendre(dos: String, n: String) -> void:
	for i in 5: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("PHOTO ", n)
var _to: MeshInstance3D
func _toile(c: Camera3D, d: float) -> void:   # le fond de studio : un halo gris qui s'éteint vers les bords
	if not _to:
		_to = MeshInstance3D.new(); c.add_child(_to); _to.mesh = QuadMesh.new(); var g := Gradient.new(); g.set_color(0, Color(0.36, 0.38, 0.42)); g.set_color(1, Color(0.022, 0.024, 0.028)); var t := GradientTexture2D.new(); t.gradient = g; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.52); t.fill_to = Vector2(1.0, 0.75)
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = t; _to.material_override = m; _to.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h := 2.0 * d * tan(deg_to_rad(c.fov / 2)); (_to.mesh as QuadMesh).size = Vector2(h * 16 / 9, h) * 1.02; _to.position = Vector3(0, 0, -d)
