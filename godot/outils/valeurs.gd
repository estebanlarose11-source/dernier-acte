extends Node
## Ce qu'il y a à voler dans chaque boutique à 1, 2 et 3 joueurs : --valeurs
func _ready() -> void:
	Campagne.essai = true; print("%-12s %10s %10s %10s   par joueur à 2 / 3" % ["", "seul", "à 2", "à 3"])
	for l in Casse.REG:
		var T := []
		for n in [1, 2, 3]:
			Carte.charger(l, n); var tot := 0.0
			for g in 24:
				Campagne.C = Campagne.neuve(); Campagne.C.cible = l; var o := Campagne.options(); o.graine = g; o.nj = n; var s := Casse.pour(o.lieu, o, get_viewport().get_world_3d().direct_space_state); s.pl.down = 0.0
				for i in s.S.surs.size(): if s.S.surs[i].t != "annexe": s._ouvre(i)
				tot += s.S.cais; for b in s.S.but: tot += b.v if b.k == "liasse" else Campagne.cote(b.k)
				for i in s.S.lots.size(): tot += Campagne.cote(s.lotk())
			T.append(tot / 24)
		print("%-12s %10s %10s %10s   %.2f  %.2f" % [l, Campagne.gros(T[0]), Campagne.gros(T[1]), Campagne.gros(T[2]), T[1] / T[0] / 2, T[2] / T[0] / 3])
	get_tree().quit()
