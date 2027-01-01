class_name Avance extends RefCounted
## Le chargement en avance : tout ce qui peut apparaître au coin d'une rue est lu et dessiné une fois derrière l'écran de chargement,
## pour qu'une voiture, un passant ou une porte ouverte ne fasse jamais sauter l'image. Gardé en mémoire jusqu'à la fermeture du jeu.
const GARDES := ["Police_Male_02", "Police_Female_01", "Police_Male_07", "Security_Male_01", "Security_Female_01"]
static var fait := false
static var montre := false
static func scenes() -> Array:
	var L := []; for m in Vie.GENS + GARDES: L.append(m)
	for b in Bandes.GANGS: for m in Bandes.GANGS[b].mods: if not m in L: L.append(m)
	return L
## dire(0 à 1) à chaque pas ; image() attend la prochaine image
static func lire(dire: Callable, image: Callable) -> void:
	if fait: return
	var L := scenes(); var F := L.map(func(m): return "res://assets/persos/%s.glb" % m); for f in F: ResourceLoader.load_threaded_request(f)
	var A := Auto.CAT.keys().filter(func(k): return not Engins.est(k)); var t := Time.get_ticks_msec(); var n := float(A.size() + F.size())
	for i in A.size():
		Auto.modeles(A[i]); if Time.get_ticks_msec() - t > 60: dire.call(i / n); await image.call(); t = Time.get_ticks_msec()
	for i in F.size():
		while ResourceLoader.load_threaded_get_status(F[i]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: await image.call()
		Perso.scene(L[i]); if Time.get_ticks_msec() - t > 60: dire.call((A.size() + i) / n); await image.call(); t = Time.get_ticks_msec()
	var K := Boutique.pieces(); for i in K.size():   # les vêtements découpés : sinon trois secondes d'arrêt en entrant dans la première boutique
		Boutique.figee(K[i][0], K[i][1]); if Time.get_ticks_msec() - t > 60: dire.call(1.0); await image.call(); t = Time.get_ticks_msec()
	var D := Vie.GENS + ["Police_Male_07", "f:Police_Male_07"]   # les passants et les policiers s'habillent de pièces découpées dans ces modèles
	for q in [Habits.H, Habits.B, Habits.C]: for k in q: if q[k][3].begins_with("f:") and q[k][3].trim_prefix("f:") in Vie.GENS and not q[k][3] in D: D.append(q[k][3])
	for m in D:
		Habits.de(m); if Time.get_ticks_msec() - t > 60: dire.call(1.0); await image.call(); t = Time.get_ticks_msec()
	var gens: Array = []
	for i in Mines.PRETS + Mines.AGENTS:   # les gens de la ville, habillés une première fois
		var ag := i >= Mines.PRETS; var p := Mines.perso(i - Mines.PRETS if ag else i, ag); Mines.habiller(p); gens.append(p); if Time.get_ticks_msec() - t > 60: dire.call(1.0); await image.call(); t = Time.get_ticks_msec()
	await image.call(); for p in gens: p.free()
	fait = true
## une rangée de tout, devant la caméra, le temps de deux images : la carte graphique prépare textures et matières
static func montrer(v: Node3D, cam: Camera3D, image: Callable) -> void:
	if montre or DisplayServer.get_name() == "headless" or cam == null: return
	montre = true; var n := Node3D.new(); v.add_child(n); n.global_transform = cam.global_transform; var i := 0
	for m in Auto.CAT.keys().filter(func(k): return not Engins.est(k)): var a := Auto.new(m); a.collision_layer = 0; a.collision_mask = 0; n.add_child(a); a.position = Vector3(-26 + (i % 9) * 6.5, -4.0 + (i / 9) * 3.0, -34); i += 1
	i = 0
	for m in scenes(): var p := Perso.new(m); p.equiper(null); n.add_child(p); p.position = Vector3(-9 + (i % 18) * 1.05, -2.6 + (i / 18) * 2.0, -12); i += 1; if i < 3: p.vivre({"x": p.position.x, "y": p.position.y, "z": p.position.z, "yaw": 0.0, "an": "idle", "mv": 0.0}, 0.1, false); Mutile.impact(p, ["torse", "brasL"][i - 1], p.global_position + Vector3.UP, Vector3.BACK)      # le sang aussi : sinon la première balle arrête l’image
	for k in 3: await image.call()
	n.queue_free()

## tout le code du jeu, lu une fois derrière l'écran noir : sinon chaque lieu et chaque page arrête l'image la première fois
static var codes := []
static func code(image := Callable()) -> void:   # avec « image » : petit à petit, l'écran et le réseau continuent de vivre
	if codes: return
	if image.is_valid():
		var t := Time.get_ticks_msec(); var L: Array[Resource] = []
		for f in ResourceLoader.list_directory("res://scripts"):
			if f.ends_with(".gd"): L.append(load("res://scripts/" + f))
			if Time.get_ticks_msec() - t > 60: await image.call(); t = Time.get_ticks_msec()
		codes = L; return
	for f in ResourceLoader.list_directory("res://scripts"): if f.ends_with(".gd"): codes.append(load("res://scripts/" + f))
## ───── lire en arrière-plan, sans jamais arrêter l'image : deux fichiers à la fois, gardés en mémoire
static var _file: Array = []
static var _cours: Array = []
static var garde := {}
static func doucement(L: Array, devant := false) -> void:
	var N := L.filter(func(f): return not garde.has(f) and not f in _cours and ResourceLoader.exists(f))
	if devant: _file = N + _file.filter(func(f): return not f in N)
	else: _file.append_array(N.filter(func(f): return not f in _file))
	if (_file or _cours) and Engine.get_main_loop() is SceneTree and not Engine.get_main_loop().process_frame.is_connected(_avancer): Engine.get_main_loop().process_frame.connect(_avancer)
static func _avancer() -> void:
	for f in _cours.duplicate():
		if ResourceLoader.load_threaded_get_status(f) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
		garde[f] = ResourceLoader.load_threaded_get(f); _cours.erase(f)
	while _file and _cours.size() < 2:
		var f: String = _file.pop_front(); if ResourceLoader.load_threaded_request(f) == OK: _cours.append(f)
	if _file.is_empty() and _cours.is_empty(): Engine.get_main_loop().process_frame.disconnect(_avancer)
## tout ce qu'un personnage habillé demande : son modèle et l'image de ses zones
static func habits(M: Array) -> Array:
	var L := []; for m in M: var n: String = m.trim_prefix("f:"); if n: for f in ["res://assets/persos/%s.glb" % n, "res://assets/persos/zones/%s.png" % n]: if not f in L: L.append(f)
	return L
## une fois en ville : les meubles des intérieurs et les photos des pages, pour que la première porte et la première page s'ouvrent d'un coup
static func fond() -> void:
	var L := ["res://assets/decor/commerces.glb", "res://assets/decor/lieux.glb", "res://assets/decor/objets.glb", "res://assets/ville/musee.glb", "res://shaders/fenetre.gdshader", "res://shaders/ville_bat_t.gdshader", "res://assets/ville/meubles.glb", "res://assets/ville/nuit.glb", "res://assets/ville/pro.glb", "res://assets/ville/materiel.glb", "res://assets/ville/brut.glb", "res://assets/ville/vie.glb", "res://assets/tex/carpette0.webp", "res://assets/tex/carpette1.webp"]
	for n in ["fin_lisse", "fin_lisse_n", "fin_lisse_r", "fin_mat", "fin_mat_n", "fin_mat_r", "fin_metal", "fin_metal_n", "fin_metal_r", "lino", "pierre", "pierre_n", "papier_peint", "parquet", "parquet_n", "parquet_clair", "platre", "platre_n", "plafond", "damier", "damier_n", "metro", "metro_n", "carrelage", "carrelage_n", "moquette", "moquette_n", "rideau", "rideau_n", "bois", "bois_n", "marbre", "marbre_noir", "laiton", "produits", "tableaux"]: L.append("res://assets/tex/%s.webp" % n)
	for n in ["rue", "toits", "ville", "jardin"]: for h in ["jour", "nuit"]: L.append("res://assets/tex/%s_%s.webp" % [n, h])
	for p in Images.PAGES.values() + Images.QG.values(): var f := "res://assets/ui/lieux/%s.webp" % p; if not f in L: L.append(f)
	for k in Empire.COMMERCES: L.append("res://assets/ui/soc/%s.webp" % k)      # l'application Entreprises les montre toutes d'un coup
	doucement(L); _chauffer()
## puis ce qui se calcule une fois pour toutes (meubles, formes des vêtements), une chose par image
static func _chauffer() -> void:
	var a: SceneTree = Engine.get_main_loop(); while _file or _cours: await a.process_frame
	for f in ["commerces", "lieux", "objets"]: Piece.bibelot(f, ""); await a.process_frame
	Materiel.mesh(""); for k in ["habit", "plie", "boule", "rond", "fleur"]: await a.process_frame; Echoppe.forme(k)
