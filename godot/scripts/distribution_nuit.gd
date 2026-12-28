extends RefCounted

# Les modèles Meshy utilisent les mouvements de invitee_meshy.gd.
static func disponibles() -> Array[String]:
	var noms: Array[String] = []
	for i in range(1, 5):
		var nom := "RubisMeshy%02d" % i
		if ResourceLoader.exists("res://assets/persos/%s.glb" % nom):
			noms.append(nom)
	return noms

static func piste(modele: String, lieu: String, rang: int, noms: Array[String]) -> String:
	# La foule commence par les danseurs. Une seule apparition par modèle.
	if noms.is_empty() or rang < 2 or rang > 11 or (rang - 2) % 3 != 0:
		return modele
	var index := floori((rang - 2) / 3.0)
	if index >= noms.size(): return modele
	var debut := 1 if lieu == "techno" else (2 if lieu == "velvet" else 0)
	return noms[(debut + index) % noms.size()]

static func casino(modele: String, rang: int, noms: Array[String]) -> String:
	if rang < 1 or rang > mini(2, noms.size()): return modele
	return noms[(rang * 2 - 1) % noms.size()] if noms.size() == 4 else noms[rang - 1]
