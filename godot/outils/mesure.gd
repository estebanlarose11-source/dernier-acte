extends Node
## Temps de calcul d'une image (sans dessiner) : godot --headless --path . -- --mesure
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var j: Jeu = await main._monter("banque", "banque", {}, true); var s = j.s; var S: Dictionary = s.S; S.poste = true; S.lignes = true
	for i in 10: await get_tree().process_frame
	j.set_process(false)
	for e in ["discret", "otages", "siège", "riposte", "assaut"]:
		if e == "otages": s.masquer(false); S.act = 2
		if e == "siège": s.siege()
		if e == "assaut": S.vT = S.t - 1
		S.pl.x = -1.0; S.pl.z = 14.0; S.pl.y = 0.0; j.j.position = Vector3(-1, 0, 14); j.j.lacet = 0.0 if e != "riposte" else PI; var a := 0; var b := 0; var c := 0; var pire := 0
		for i in 240:
			S.dlg = null; S.pl.hp = 100; S.pl.down = 0; if e == "riposte": S.rip = 5.0
			var t0 := Time.get_ticks_usec(); s.pas(1 / 60.0); var t1 := Time.get_ticks_usec(); j.j.image(1 / 60.0, 0); j.monde.pas(1 / 60.0, j.j.cam, {}); var t2 := Time.get_ticks_usec(); j._actions(); j._reperes(); var t3 := Time.get_ticks_usec()
			a += t1 - t0; b += t2 - t1; c += t3 - t2; pire = maxi(pire, t2 - t0)
			if i % 30 == 0: await get_tree().physics_frame
		print("MESURE %-9s jeu %.2f ms   personnages et effets %.2f ms   repères %.2f ms   pire %.1f ms" % [e, a / 240000.0, b / 240000.0, c / 240000.0, pire / 1000.0])
	get_tree().quit()
