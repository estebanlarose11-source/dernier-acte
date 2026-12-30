extends Node
## Planche des gestes : par les yeux et de dos, à plusieurs moments. --gestes=sniffe,fume|tout [--assis] [--arme] --sortie=dossier
func _ready() -> void:
	var L := []; var s := "/tmp/cap/ge"; var mod := "Meshy_Male_Falco"; var an0 := ""; var ce := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gestes="): L = a.get_slice("=", 1).split(",")
		if a.begins_with("--sortie="): s = a.get_slice("=", 1)
		if a.begins_with("--qui="): mod = a.get_slice("=", 1)
		if a == "--assis": an0 = "assis"
		if a.begins_with("--ce="): ce = a.get_slice("=", 1)
	if L[0] == "tout": L = Gestes.G.keys()
	DirAccess.make_dir_recursive_absolute(s); var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.42, 0.44, 0.47); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.75, 0.78, 0.85); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; w.environment = e; add_child(w)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.9, 0.6, 0); l.light_energy = 1.4; l.light_cull_mask = 0xFFFFF; add_child(l); var so := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(12, 12); so.mesh = pm; so.material_override = Plateau._m(Color(0.30, 0.27, 0.24), 0.9); add_child(so)
	var ta := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.6, 0.04, 0.7); ta.mesh = bm; ta.position = Vector3(0, 0.86, 0.95); ta.material_override = Plateau._m(Color(0.35, 0.22, 0.13), 0.6); add_child(ta); var mu := MeshInstance3D.new(); var b2 := BoxMesh.new(); b2.size = Vector3(8, 3, 0.1); mu.mesh = b2; mu.position = Vector3(0, 1.5, 2.6); mu.material_override = Plateau._m(Color(0.55, 0.52, 0.47), 0.9); add_child(mu)
	var j := Pieton.new(); add_child(j); j.habiller(mod); j.poser(Vector3.ZERO, 0.0); j.cam.make_current(); j.recul = 2.3; ta.visible = an0 != ""
	j.sol = func(_x, _y, _z): return 0.0
	for k in L:
		if k in ["curls", "epaules", "developpe", "traction", "pompes"]:   # les exercices, par les yeux puis de côté
			ta.visible = k == "developpe"; ta.position = Vector3(0, 0.80, -0.45); ta.scale = Vector3(0.25, 2.0, 2.2); ta.visible = false; j.an = k; j.cloue = true; j.pitch = 0.0; j.hausse = 0.36 if k == "developpe" else 0.0; j.oeil = 0.75 if k == "developpe" else 0.0
			for tiers in [false, true]:
				j.tiers = tiers
				for i in 6:
					j.lev = [0.0, 0.25, 0.5, 0.75, 1.0, 0.6][i]; for z in 8: j.image(0.05)
					if tiers: j.cam.global_position = Vector3(1.9, 1.5, 1.5) if k != "developpe" else Vector3(1.6, 1.6, -0.2); j.cam.look_at(Vector3(0, 1.1, 0) if k != "developpe" else Vector3(0, 0.6, -0.9)); j.cam.fov = 50
					await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%s%d.png" % [s, k, "t" if tiers else "y", i])
			j.an = ""; j.cloue = false; j.hausse = 0; j.oeil = 0; continue
		var d := Gestes.duree(k); var B: bool = Gestes.G[k].has("boucle")
		for tiers in [false, true]:
			j.tiers = tiers; j.fg = {}; j.an = an0; j.cloue = an0 != ""; j.oeil = 1.2 if an0 else 0.0; j.pitch = -0.08; for i in 20: j.image(0.05)
			if B: j.tient(k, "paquet")
			else: j.fait(k, ce if ce else "liasse" if k == "donne" else "burger" if k == "mange" and an0 else "" if k in ["mange", "trinque"] else "paquet")
			var t := 0.0; var n := 0
			for u in [0.14, 0.30, 0.45, 0.60, 0.78, 0.92]:
				var but: float = d * u + (d if B else 0.0)
				while t < but:
					if B: j.tient(k, "paquet")
					var p := minf(1 / 30.0, but - t + 0.0001); j.image(p); j.cam.fov = lerpf(j.cam.fov, 66.0 + j.zoom, 1 - exp(-p * 9)); t += p
				if DisplayServer.get_name() == "headless": var q := j.corps; print(k, " ", snappedf(t, 0.01), " ", tiers, " ", Gestes._bout(q, "R"), " ", Gestes._prise(q, "R").origin, " ", q._objets.keys().map(func(x): return [x, q._objets[x].visible, q._objets[x].position])); continue
				await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%s%d.png" % [s, k, "t" if tiers else "y", n]); n += 1
	print("GESTES FINI"); get_tree().quit()
