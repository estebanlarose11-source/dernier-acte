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
	for m in scenes(): var p := Perso.new(m); p.equiper(null); n.add_child(p); p.position = Vector3(-9 + (i % 18) * 1.05, -2.6 + (i / 18) * 2.0, -12); i += 1
	for k in 3: await image.call()
	n.queue_free()
