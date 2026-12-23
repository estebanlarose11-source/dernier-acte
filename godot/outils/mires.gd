extends Node
## Écart entre le viseur de chaque arme et le centre de l'écran (en pixels, écran de 1080 lignes) : -- --mires
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	var jeu: Jeu = await main._monter("banque", "banque", {}, true); var j := jeu.j; jeu.set_process(false); jeu.S.pl.arme = true; var mal := 0
	for a in Joueur.MIRE:
		j.prendre(a); j.vise = true; j.pret = 0; var L := []
		for cas in ["arrêt", "marche", "tir"]:
			var pire := 0.0
			for i in 60:
				j.pl.mv = 2.2 if cas == "marche" else 0.0
				if cas == "tir" and i % 12 == 0: j.jouer("fire", 0); j.kick = 1.0
				j.image(1 / 60.0, 0); await get_tree().process_frame; j.image(0.0001, 0)
				if i < 25 and cas == "arrêt": continue
				var t: Transform3D = j.cam.global_transform.affine_inverse() * j.cam.global_transform * j.cur.h.transform * j._arme_en_main()
				for p in [j.cur.cran, j.cur.guidon]: var v: Vector3 = t * p; pire = maxf(pire, Vector2(v.x, v.y).length() / absf(v.z) * 540.0 / tan(deg_to_rad(26)))
			L.append("%s %.1f" % [cas, pire]); if pire > (22.0 if cas == "tir" else 6.0): mal += 1
		print("MIRE %-9s %s" % [a, "   ".join(L)])
	print("MIRES %d à revoir" % mal); get_tree().quit()
