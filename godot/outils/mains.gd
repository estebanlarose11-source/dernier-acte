extends Node3D
## Les armes vues de près dans les mains : --mains=aim|idle|run [--sortie=dossier] (une planche, toutes les armes)
const L := ["p38", "xd", "deagle", "kdw", "scorpion", "m4a1", "ak74", "saiga", "spas12", "sniper"]
func _ready() -> void:
	var an := "aim"; var dos := "/tmp/cap"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mains="): an = a.get_slice("=", 1)
		if a.begins_with("--sortie="): dos = a.get_slice("=", 1)
	var A := ArmesVille.new(null); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.42, 0.46, 0.5); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color.WHITE; e.environment.ambient_light_energy = 0.7; add_child(e)
	var s := DirectionalLight3D.new(); s.rotation = Vector3(-0.7, 0.6, 0); add_child(s); var W := Vector2i(1920, 1080); var P := []
	for i in L.size():
		var v := SubViewport.new(); v.size = Vector2i(W.x / 5, W.y / 2); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; var c := SubViewportContainer.new(); c.position = Vector2((i % 5) * W.x / 5, (i / 5) * W.y / 2); c.add_child(v); add_child(c)
		var p := Perso.new("Male_Adult_02"); p.equiper(null); p.position.x = i * 6.0; add_child(p); p.armer(A, L[i]); P.append(p); var k := Camera3D.new(); v.add_child(k); k.fov = 34; var o := Vector3(i * 6.0, 1.36 if an == "aim" else 1.1, 0.25)
		k.look_at_from_position(o + (Vector3(-1.25, 0.25, 0.9) if not OS.get_cmdline_user_args().has("--dos") else Vector3(1.1, 0.3, 0.9)), o); k.current = true
	for f in 12:
		for i in L.size(): P[i].vivre({"x": i * 6.0, "y": 0.0, "z": 0.0, "yaw": 0.0, "an": an if an != "run" else "", "mv": 4.5 if an == "run" else 0.0, "arme": L[i], "pit": 0.0}, 0.05, false)
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/mains_%s.png" % [dos, an]); print("CAPTURE mains"); get_tree().quit()
