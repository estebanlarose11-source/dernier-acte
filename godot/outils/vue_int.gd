extends Node
## Captures des intérieurs fabriqués par le jeu : --vueint=cellule,nef,cour,club_neon,club_velvet,techno,villa,maison,appart… --sortie=dossier
const V := {"cellule": ["prison", 0.6, 1.62, -4.45, 0.5, -0.12], "cellule2": ["prison", -3.4, 1.7, -8.0, -2.6, -0.15], "nef": ["prison", -16.5, 1.65, 0.6, -1.5, 0.08], "coursive": ["prison", 14.0, 4.8, 3.2, 1.15, -0.12], "cour": ["prison", -9, 1.7, 65, -0.45, 0.06], "cour2": ["prison", 10, 1.7, 43.5, 2.6, 0.05],
	"club_neon": ["neon", 5.0, 1.75, 10.5, 0.35, 0.0], "club_velvet": ["velvet", -4.0, 1.7, 8.5, -0.3, 0.0], "techno": ["techno", 3.0, 1.75, 11.0, 0.2, 0.06]}
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	main.c.visible = false
	var L := []; var dos := "/tmp/cap"; var nuit := 0.9
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--vueint="): L = Array(a.substr(9).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
		if a == "--jour": nuit = 0.0
	DirAccess.make_dir_recursive_absolute(dos); var W := WorldEnvironment.new(); add_child(W); var c := Camera3D.new(); c.fov = 78; add_child(c); c.make_current(); var P: Node3D; var quoi := ""
	for n: String in L:
		var v: Array = V.get(n, [n, 1.2 if Salle.LIEUX.has(n) else 0.0, 1.65, Salle.LIEUX[n].L / 2 - 0.7, 0.12, -0.08] if Salle.LIEUX.has(n) else [n, 0.0, 1.65, 0.0, 0.0, -0.1]); if quoi != v[0]:
			if P: P.queue_free()
			quoi = v[0]
			if quoi == "prison": P = Prison.new(); P.montrer({"vrac": {"herbe": {"g": 60.0}}, "doses": {"herbe": {"n": 8}}, "pochons": {"cocaine": {"n": 10}}}); P.television(true)
			elif Salle.LIEUX.has(quoi): P = Salle.new(quoi, nuit)
			elif quoi in ["neon", "velvet", "techno"]: P = Club.new(quoi)
			else: P = Maison.new({"id": 412, "m": "x", "genre": quoi.get_slice("-", 0), "nom": quoi}, nuit)
			add_child(P)
		if P is Prison: P.soleil.light_energy = 2.4 if v[3] > 20 else 0.0; P.env.ambient_light_energy = 0.9 if v[3] > 20 else 0.42; for i in 40: P.porte(i, true, 5.0)
		W.environment = P.env; c.position = P.o + Vector3(v[1], v[2], v[3]); c.rotation = Vector3(v[5], v[4], 0)
		if P is Maison:
			var h: float = 9.0 if P.W < 13 else 14.0; c.position = P.o + Vector3(0, 1.65, P.P / 2 - 0.6); c.rotation = Vector3(-0.05, 0, 0); print("BUTINS ", n, " ", P.butins.map(func(q): return q.n))
			if "--dessus" in OS.get_cmdline_user_args(): c.position = P.o + Vector3(0, 2.62 if false else h, 0.1); c.rotation = Vector3(-PI / 2, 0, 0); c.near = h - 2.5; W.environment.ambient_light_energy = 1.0
		for i in 6: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("CAPTURE ", n, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
