extends Node
## L'ouverture de la banque, quelques images : -- --ouverture=2,6,12,15.4 --sortie=<préfixe>
var main: Node; var T: Array
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var f := "/tmp/film"; for a in OS.get_cmdline_user_args(): if a.begins_with("--sortie="): f = a.substr(9)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--ouverture="): T = Array(a.substr(12).split_floats(","))
	var j: Jeu = await main._monter("banque", "banque", {}, false); if j.etat != "intro": j.partie()
	var o: Ouverture = j.find_children("*", "Ouverture", true, false)[0] if j.find_children("*", "Ouverture", true, false) else j.get_children().filter(func(c): return c is Ouverture)[0]
	main.f.visible = false
	for i in T.size():
		if is_instance_valid(o): o.t = T[i] - 0.3
		for k in 7: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%d.png" % [f, i]); print("FILM ", T[i], " ", j.etat)
	get_tree().quit()
