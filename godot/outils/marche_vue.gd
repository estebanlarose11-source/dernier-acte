extends Node3D
## la marche vue de profil et de face : --marche --sortie=/tmp/cap/ma
func _ready() -> void:
	var dos := "/tmp/cap/ma"; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): dos = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(dos); var ca := Camera3D.new(); add_child(ca); ca.position = Vector3(0, 1.25, 6.2); ca.rotation.x = -0.06; ca.fov = 50; ca.make_current()
	var so := DirectionalLight3D.new(); so.rotation = Vector3(-0.9, 0.5, 0); so.shadow_enabled = true; add_child(so); var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color(0.55, 0.6, 0.66); we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; we.environment.ambient_light_color = Color(0.7, 0.72, 0.78); add_child(we)
	var so2 := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(30, 30); so2.mesh = pl; var ma := StandardMaterial3D.new(); ma.albedo_color = Color(0.4, 0.4, 0.42); so2.material_override = ma; add_child(so2)
	for i in 40: var l := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.012, 0.004, 4); l.mesh = b; l.position = Vector3(-5 + i * 0.25, 0.002, 0); add_child(l)
	# [nom, vitesse, sens du déplacement par rapport au regard, rotation par seconde, lacet, pose]
	for cas in [["marche", 1.4, 0.0, 0.0, PI / 2, "idle"], ["vite", 3.1, 0.0, 0.0, PI / 2, "idle"], ["course", 5.7, 0.0, 0.0, PI / 2, "idle"], ["crabe", 1.7, PI / 2, 0.0, 0.0, "aim"], ["biais", 1.7, PI / 4, 0.0, PI / 4, "idle"], ["recul", 1.7, PI, 0.0, -PI / 2, "aim"], ["pivot", 0.0, 0.0, 2.2, 0.0, "idle"], ["virage", 4.0, 0.0, 1.6, PI / 2, "idle"], ["depart", 3.1, 0.0, 0.0, PI / 2, "idle"]]:
		var p := Perso.new("Meshy_Male_Falco"); add_child(p); p.equiper(null); var pos := Vector3.ZERO; var yaw: float = cas[4]; var dt := 1.0 / 60; var im := Image.create(6 * 320, 360, false, Image.FORMAT_RGB8); var n0 := 30 if cas[0] != "depart" else 60; var N := 66
		if cas[3] == 0.0: pos -= Vector3(sin(yaw + cas[2]), 0, cos(yaw + cas[2])) * float(cas[1]) * (N - 12 if cas[0] != "depart" else 6) * dt
		for i in N + 60:
			var marche: bool = cas[0] != "depart" or i > 60; var v: float = cas[1] if marche else 0.0; yaw += cas[3] * dt if cas[3] else 0.0; pos += Vector3(sin(yaw + cas[2]), 0, cos(yaw + cas[2])) * v * dt
			p.vivre({"x": pos.x, "y": 0.0, "z": pos.z, "yaw": yaw, "an": cas[5], "mv": v}, dt, false)
			var k := (i - N) / 8; if i == N + 20 and "--dit" in OS.get_cmdline_user_args(): print("FOUL ", cas[0], " ", p._al, " ", p.etat, " spine ", p.sq.global_transform.basis.x.normalized(), (p.sq.global_transform * p.sq.get_bone_global_pose(p.sq.find_bone("Bip01 L UpperArm"))).origin - (p.sq.global_transform * p.sq.get_bone_global_pose(p.sq.find_bone("Bip01 R UpperArm"))).origin)
			if i >= N and (i - N) % 8 == 0 and k < 6: await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8); var u := ca.unproject_position(pos + Vector3(0, 0.95, 0)) * (g.get_width() / get_viewport().get_visible_rect().size.x); im.blit_rect(g, Rect2i(clampi(int(u.x) - 160, 0, g.get_width() - 320), clampi(int(u.y) - 180, 0, g.get_height() - 360), 320, 360), Vector2i(k * 320, 0))
		im.save_png("%s/%s.png" % [dos, cas[0]]); p.free()
	print("FINI"); get_tree().quit()
