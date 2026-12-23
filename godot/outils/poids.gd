extends Node
## Ce qui pèse dans l'image : on cache une famille à la fois.  -- --poids
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var j: Jeu = await main._monter("banque", "banque", {}, true); main.f.visible = false; var v = load("res://outils/vues.gd").new(j); v.set_script(load("res://outils/vues.gd")); v.jeu = j; v.scene("otages"); j.hud.affiche = false
	for i in 6: await RenderingServer.frame_post_draw
	var P: Array = j.monde.P.values(); var rue: Array = main.decor.get_children().filter(func(c): return c is Rue)
	var F := {"tout": [], "personnages": P, "rue": rue, "décor": main.decor.get_children().filter(func(c): return not c is Rue and not c is Light3D and not c is WorldEnvironment), "monde (objets)": j.monde.get_children().filter(func(c): return not c is Perso and c is Node3D), "lampes": main.decor.get_children().filter(func(c): return c is OmniLight3D or c is SpotLight3D), "soleil": [main.decor.soleil]}
	var b := []
	for k in F:
		for n in F[k]: if n.visible: n.visible = false; n.set_meta("vu", 1)
		j.monde.set_process(false); get_tree().paused = true
		for i in 3: await RenderingServer.frame_post_draw
		var r := [Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]
		if b.is_empty(): b = r
		print("POIDS %-16s objets %5d  dessins %4d  triangles %7d" % [k, r[0] if k == "tout" else b[0] - r[0], r[1] if k == "tout" else b[1] - r[1], r[2] if k == "tout" else b[2] - r[2]])
		for n in F[k]: if n.has_meta("vu"): n.visible = true; n.remove_meta("vu")
	get_tree().quit()
