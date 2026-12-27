class_name Garages extends RefCounted
## Les garages : celui de la planque (il grandit avec elle) et ceux qu'on achète en ville. On y range ses voitures, on les transforme sur le pont.
## Achetés pour tout le gang (V.garages) ; les voitures restent à chacun : V.garage[i].ou = le garage où elle dort ("" : dans la rue).
const G := {
	"g_box": {"n": "Box des Halles", "d": "Deux places et un pont. Personne ne viendra chercher ici.", "prix": 9000, "places": 2, "niv": 1, "ilot": [12, 8], "genre": "boutique"},
	"g_quai": {"n": "Atelier des Quais", "d": "Un vrai atelier de mécanique, six places, sol en damier.", "prix": 85000, "places": 6, "niv": 2, "ilot": [6, 12], "genre": "entrepot"},
	"g_show": {"n": "Le Showroom", "d": "Douze places, marbre noir et lumières de concession.", "prix": 420000, "places": 12, "niv": 3, "ilot": [20, 7], "genre": "boutique"},
	"g_bunker": {"n": "Le Bunker", "d": "Vingt places sous la terre. La collection d’une vie.", "prix": 1900000, "places": 20, "niv": 3, "ilot": [21, 3], "genre": "boutique"}}
static func neuf() -> Dictionary:
	var r := {}
	for k in G: r[k] = false
	return r
static func a_moi(k: String) -> bool: return Domaine.niv("garage") > 0 and Empire.abri() if k == "planque" else bool(Empire.V().garages.get(k, false))
static func miens() -> Array: return (["planque"] + G.keys()).filter(a_moi)
static func nom(k: String) -> String: return "Garage de la planque" if k == "planque" else (G[k].n if G.has(k) else "Dans la rue")
static func places(k: String) -> int: return Domaine.S.garage.places[Domaine.niv("garage")] if k == "planque" else (int(G[k].places) if G.has(k) else 0)
static func niv(k: String) -> int: return maxi(1, Domaine.niv("garage")) if k == "planque" else int(G[k].niv)
static func acheter(k: String) -> bool:
	if a_moi(k) or not Empire.payer(float(G[k].prix), true): return false
	Empire.V().garages[k] = true; Empire.dire("Le garage est à toi", G[k].n); Campagne.garder(); return true
static func dedans(k: String) -> Array: var A: Array = Empire.V().garage; return range(A.size()).filter(func(i): return A[i].get("ou", "") == k and not A[i].get("four", false))
static func libre(k: String) -> bool: return a_moi(k) and dedans(k).size() < places(k)
static func ranger(i: int, k: String) -> bool:
	if k != "" and not libre(k) and Empire.V().garage[i].get("ou", "") != k: return false
	Empire.V().garage[i].ou = k; Campagne.garder(); return true
static func ou_libre() -> String:
	for k in miens(): if libre(k): return k
	return ""
static func placer(v: Ville) -> void:
	for k in G:
		if v.lieux.has(k): continue
		var C: Dictionary = G[k]; var c := Ville.centre(C.ilot[0], C.ilot[1]); var o = null; var d := 1e9
		for z in v.bats:
			if z.genre != C.genre or z.get("lieu", "") != "" or z.has("salle"): continue
			var e: float = (z.porte as Vector3).distance_squared_to(c); if e < d: d = e; o = z
		if o: o.lieu = k; v.lieux[k] = o
