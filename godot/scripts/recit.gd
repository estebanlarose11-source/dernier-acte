class_name Recit extends Node
## L'histoire dans la rue : la personne qui t'attend près de chez toi, la voiture de Keller à fouiller, le mandat d'arrêt, les cartons de chapitre. Règles : Histoire.
var jv: JeuVille
var qui: Perso; var _id := ""
var auto: Auto
var _t := 0.0
var _ch := -1
const FOUILLE := 26.0          # ce que la fouille enlève au dossier
func _init(v: JeuVille) -> void: jv = v; name = "Recit"
## où elle attend : sur le trottoir, à quelques pas de chez toi
func lieu() -> Vector3:
	var k := "planque" if Empire.abri() else Immo.chez(); if Histoire.attend().get("id", "") == "ch4": k = "port"
	var P := jv.place_de(k); var s := Vector3(cos(P[1]), 0, -sin(P[1])); return P[0] + s * 5.5
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or jv.etat == "noir": return
	_t = 0.5; var H := Histoire.H()
	if _ch >= 0 and int(H.ch) != _ch: jv.hud.carte("Chapitre %d" % (int(H.ch) + 1), Histoire.chapitre().n, Histoire.chapitre().d); jv.sons.jouer("sting")
	_ch = int(H.ch); var a: String = Histoire.attend().get("id", "")
	if a != _id or qui != null and not is_instance_valid(qui):
		if is_instance_valid(qui) and qui: qui.queue_free()
		qui = null; _id = a
	if _id != "" and qui == null and jv.piece == null and not jv.detenu: var p := lieu(); if p.distance_to(jv.ici()) < 140.0: qui = jv._figurant(Histoire.GENS[Histoire.SCENES[_id][0]][2], p, 0.0, "idle_look_around_01")
	if qui: qui.visible = jv.piece == null; var d := jv.ici() - qui.position; if d.length() < 12.0: qui.rotation.y = lerp_angle(qui.rotation.y, atan2(d.x, d.z), 0.5)
	_keller()
	var V: Dictionary = jv.V; if int(V.get("mandat", 0)) == int(V.jour) and int(V.jour) > 0 and jv.piece == null and not jv.detenu and jv.vie.etoiles == 0 and not jv.robot: V.mandat = 0; jv.vie.chercher(3); V.enquete.x = 60.0; jv.dire("Ils ont un mandat à ton nom. Cours !", "bad")
## tous les trois jours, quand le dossier pèse, sa voiture banalisée est garée en ville
func voiture_la() -> bool: var V: Dictionary = jv.V; return V.enquete.x >= 30.0 and int(V.jour) % 3 == 0 and int(V.fouille_j) != int(V.jour)
func _keller() -> void:
	if not voiture_la() or jv.detenu:
		if is_instance_valid(auto) and auto and auto != jv.auto: auto.queue_free()
		auto = null; return
	if auto and is_instance_valid(auto): return
	var L := ["bijouterie", "avocat", "cafe"]; var p := jv.libre(jv.place_de(L[int(jv.V.jour) / 3 % 3])[0]); auto = Auto.new("golf", Color("23272e")); jv.add_child(auto); auto.poser(p[0], p[1]); auto.age = -1e6
func actions(p: Vector3, L: Array) -> void:
	if qui and is_instance_valid(qui): var e := qui.position.distance_to(p); if e < 3.0: L.append(JeuVille._a("rencontre", "Parler à %s" % Histoire.GENS[Histoire.SCENES[_id][0]][0], e * 0.4, 0.3, func(): jv.ouvrir("rencontre")))
	if auto and is_instance_valid(auto): var e := auto.position.distance_to(p); if e < 3.4: L.append(JeuVille._a("fouille", "Fouiller la voiture de Keller", e * 0.2, 6.0, fouiller))
func fouiller() -> void:
	jv.V.fouille_j = int(jv.V.jour); Empire.dossier(-FOUILLE); jv.sons.jouer("zip"); jv.dire("Des photos, des noms, un carnet. Tu emportes tout", "or"); Progression.gain("serrure", "", 1.0)
	if randf() < 0.45 or jv.vie.temoin(jv.j.position, 18.0): jv.vie.chercher(2); jv.dire("Quelqu’un t’a vu la forcer !", "bad")
	jv.garder()
func reperes() -> Array:
	var L := []; if _id != "": L.append([(qui.position if qui and is_instance_valid(qui) else lieu()) + Vector3.UP * 2.2, "%s t’attend" % Histoire.GENS[Histoire.SCENES[_id][0]][0], Color("ffd76a"), "!"])
	if auto and is_instance_valid(auto): L.append([auto.position + Vector3.UP * 1.9, "La voiture de Keller", Color("7ab8ff"), "!"])
	return L
