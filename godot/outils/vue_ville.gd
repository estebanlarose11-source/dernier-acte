extends Node
## Captures de la ville sans les règles : godot --path . -- --vueville=haut,rue… --sortie=dossier [--heure=18.5] ; ou --vueville=x/y/z/lacet/hauteur (y : au-dessus du sol)
const V := {"haut": [-150, 190, 330, 0.35, -0.55, 17.6], "rue": [-84, 1.8, 62, 0.0, 0.03, 17.6], "avenue": [168, 1.8, 31, 0.6, 0.06, 18.9], "quai": [84, 2.4, 64, -1.25, 0.0, 19.3], "nuit": [-84, 1.8, -31, 1.57, 0.05, 23.0], "pavillons": [-400, 1.8, -341, -1.5, 0.05, 10.0], "villas": [470, 2.2, -310, 1.4, 0.0, 11.0], "parc": [-210, 1.8, -120, 2.4, 0.05, 15.0], "port": [-505, 2.5, 186, 0.9, 0.05, 9.0], "tours": [84, 1.8, -120, 0.4, 0.25, 20.0], "banque": [385, 1.8, 250, -0.6, 0.12, 18.0], "loin": [0, 60, 682, 0.0, -0.18, 18.6], "cite": [-1020, 2, -372, 0.7, 0.1, 9.0], "affaires": [756, 2, -186, -0.5, 0.2, 19.0], "nuits": [756, 2, 155, 0.35, 0.05, 23.0], "autos": [-1000, 7, 480, 0.0, -0.45, 15.0], "autos2": [-1000, 1.7, 466, 0.35, -0.06, 15.0], "prison": [-1290, 26, 440, 1.0, -0.12, 15.0], "autoroute": [-1580, 6, 0, 3.0, -0.05, 17.0], "ferme": [-1892, 14, -330, 0.35, -0.15, 11.0], "piste": [1960, 14, -698, 1.0, -0.15, 18.4], "usine": [-150, 16, 1493, 3.14, -0.12, 20.2], "route": [860, 4, -90, -0.9, 0.0, 16.0], "phare": [2100, 16, -150, -0.8, 0.05, 19.0], "hameau": [-960, 28, 880, -0.6, -0.2, 10.0], "chateau": [-420, 27, -1115, 0.0, 0.0, 15.0], "pont": [-1290, 7, 190, 0.2, -0.02, 17.0], "colline": [-1650, 150, 1300, -0.8, -0.2, 17.0], "plan": [0, 900, 0, 0.0, -1.57, 13.0]}
var V2 := {}
var main: Node
var aero: Aeroport
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var L := []; var dos := "/tmp/cap"; var h := -1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--vueville="): L = Array(a.substr(11).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
		if a.begins_with("--heure="): h = float(a.substr(8))
	DirAccess.make_dir_recursive_absolute(dos); main.c.visible = false; var t := Time.get_ticks_msec(); var v := Ville.new(); add_child(v); v.add_child(Dehors.new(v)); v.add_child(Usure.new(v)); aero = Aeroport.new(v); v.add_child(aero); print("ville : ", Time.get_ticks_msec() - t, " ms, ", v.bats.size(), " bâtiments, lieux ", v.lieux.keys().size(), "/", Ville.LIEUX.size(), " manquants ", Ville.LIEUX.keys().filter(func(k): return not v.lieux.has(k)))
	var c := Camera3D.new(); c.fov = 72; c.far = 6500; add_child(c); c.make_current()
	if DisplayServer.get_name() == "headless": get_tree().quit(); return
	if "--autos" in OS.get_cmdline_user_args() or "autos" in L:
		var i := 0; for k in Auto.CAT: var a := Auto.new(k); v.add_child(a); a.poser(Vector3(-1024 + (i % 9) * 6.0, 0.02, 440 + (i / 9) * 9.0), 0.5); i += 1
	for n in L:
		if n.begins_with("o_"):   # un objet de la rue, de près : o_banc, o_corbeille, o_lampadaire…
			for m in v.find_children("*", "MultiMeshInstance3D", true, false): if m.multimesh.mesh == Ville.RUE.get(n.substr(2)):
				var T: Transform3D = m.multimesh.get_instance_transform(m.multimesh.instance_count / 2); var p: Vector3 = T.origin + T.basis.orthonormalized() * Vector3(1.1, 0, 2.0); V2[n] = [p.x, 1.5, p.z, atan2(p.x - T.origin.x, p.z - T.origin.z), -0.38]; break
			if not V2.has(n): print("PAS TROUVÉ ", n); continue
		if n.begins_with("w_"):   # la même, bien en face
			var o: Dictionary = v.lieux[n.substr(2)]; var d := Basis(Vector3.UP, o.r) * Vector3.BACK; V2[n] = [o.p.x + d.x * 9.0, 2.2 - 0.13, o.p.z + d.z * 9.0, o.r, 0.0]
		if n.begins_with("l_"):   # la façade d'un lieu, de trois quarts
			var o: Dictionary = v.lieux[n.substr(2)]; var d: Vector3 = o.dir; var p: Vector3 = o.porte + d * 5.6 + d.cross(Vector3.UP) * 6.6; V2[n] = [p.x, 1.9, p.z, atan2(p.x - o.porte.x, p.z - o.porte.z) , 0.10]
		var q: Array = V2[n] if V2.has(n) else V[n] if V.has(n) else Array(n.split("/")).map(func(x): return float(x))
		c.position = Vector3(q[0], q[1] + (0.0 if V.has(n) else Ville.sol(q[0], q[2])), q[2]); c.rotation = Vector3(q[4], q[3], 0); v.autour(c.position); Aeroport.niv = "ville"; if Aeroport.loin(c.position) < 1700: aero.tout(); aero.nuit = v.nuit; aero._solide(Aeroport.local(c.position)); aero._voir(Aeroport.local(c.position)); aero._eclairer(Aeroport.local(c.position))
		v.regler_heure(h if h >= 0 else (q[5] if q.size() > 5 else 17.6))
		for qu in ([2, 3] if "--profils=2" in OS.get_cmdline_user_args() else [0, 1, 2, 3] if "--profils" in OS.get_cmdline_user_args() else [-1]):      # la même vue dans les quatre profils graphiques, changés à chaud
			if qu >= 0: Reglages.v.q = qu; Reglages.change.emit(); print("PROFIL ", Graphismes.q().nom, " : ", Graphismes.effets(v.env, get_viewport()))
			for i in (34 if v.env.sdfgi_enabled or v.env.volumetric_fog_enabled else 5): await RenderingServer.frame_post_draw      # SDFGI et la brume se posent en une demi-seconde
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n.replace("/", "_") + ("_q%d" % qu if qu >= 0 else "")]); print("CAPTURE ", n, " objets ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " vidéo ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0), " Mo")
	get_tree().quit()
