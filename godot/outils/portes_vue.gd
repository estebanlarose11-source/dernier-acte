extends Node3D
## Les portières : `--portes=clio,911 [--ouvertes] --sortie=dossier` (rien = toutes). Fermées : de côté, à plat, 140 points par mètre (pour placer la découpe). Ouvertes : de trois quarts.
func _ready() -> void:
	var so := "/tmp/cap/po"; var L: Array = Portes.liste(); var ouv := "--ouvertes" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sortie="): so = a.get_slice("=", 1)
		if a.begins_with("--portes=") and a.length() > 9: L = Array(a.get_slice("=", 1).split(","))
	DirAccess.make_dir_recursive_absolute(so)
	var we := WorldEnvironment.new(); var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color(0.55, 0.6, 0.66); en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color.WHITE; en.ambient_light_energy = 0.9; we.environment = en; add_child(we)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-40, 60, 0); s.shadow_enabled = true; add_child(s)
	var sol := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.3, 0.3, 0.31); pm.material = sm; sol.mesh = pm; add_child(sol)
	var c := Camera3D.new(); add_child(c); c.make_current(); var W := get_window().size
	for m in L:
		var a := Auto.new(m, Color("8a1f1f")); add_child(a); a.set_process(false); a.set_physics_process(false)
		if ouv:
			c.projection = Camera3D.PROJECTION_PERSPECTIVE; c.fov = 45; c.position = Vector3(4.2, 1.75, -1.6); c.look_at(Vector3(0.3, 0.75, 0.1)); a.portiere(1, 1.0)
		else: c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = W.y / 140.0; c.position = Vector3(8, c.size / 2 - 0.05, 0); c.rotation = Vector3(0, PI / 2, 0)
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [so, m]); a.queue_free(); await get_tree().process_frame
	print("PORTES FINI"); get_tree().quit()
