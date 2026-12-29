extends Node
## Un vêtement vu de près, devant et dos, arrêté puis en pleine course : --pres=modèle+code,… (code de tenue d'Allure ; « moi » : le personnage par défaut) --sortie=dossier
var dos := "/tmp/cap/pres"
func _ready() -> void:
	var q := ""; for a in OS.get_cmdline_user_args():
		if a.begins_with("--pres="): q = a.substr(7)
		if a.begins_with("--sortie="): dos = a.substr(9)
	Habits.trous = "--trous" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(dos); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.2, 0.75, 0.3); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.75; we.environment = e; add_child(we)
	var cou := "--cou" in OS.get_cmdline_user_args(); var l := DirectionalLight3D.new(); add_child(l); l.rotation = Vector3(-0.7, 0.5, 0); l.light_energy = 0.6; var c := Camera3D.new(); add_child(c); c.fov = 24; var n := 0
	for x in q.split(","):
		var h: Array = Tenues.de({"tenue": "rue", "masque": "cagoules", "g": 0}, 0, false, Allure.moi()) if x == "moi" else Array(x.split("+")); print("PRES ", n, " ", h); var P := []
		for i in 4: var p := Perso.new(h[0]); add_child(p); Allure.poser(p, h[0], h[1]); p.position.x = (i - 1.5) * (0.29 if cou else 0.95); P.append(p)
		c.position = Vector3(0, 1.25, 4.6); c.look_at(Vector3(0, 1.12, 0)); if cou: c.position = Vector3(0, 1.62, 4.6); c.look_at(Vector3(0, 1.52, 0)); c.fov = 8.0
		for k in 24: for i in 4: P[i].vivre({"x": P[i].position.x, "y": 0.0, "z": 0.0, "yaw": 0.3 + PI * (i % 2), "an": "", "mv": 4.2 if i > 1 else 0.0}, 0.05, false); P[i].rotation.y = 0.3 + PI * (i % 2)
		for i in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%d.png" % [dos, n]); n += 1; for p in P: p.free()
	get_tree().quit()
