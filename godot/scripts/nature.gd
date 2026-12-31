class_name Nature extends Node3D
## La vie hors de la ville : la chasse (gibier.gd), la pêche (peche.gd), les endroits à découvrir (terroir.gd), leurs gardes, ce qu'on y prend, et les gens qui rachètent.
## État : V.trouves {lieu: 1} (commun au gang), V.vides « malle12 » et « caisse12 » : le jour où ça se remplit, V.prises [[bête ou poisson, kilos], …] sur soi, V.nature {records, canne}.
const PLEIN := 6               # jours avant que les gars d'en face remettent de la marchandise
const VOIR := 125.0            # on a trouvé l'endroit
const TUYAU := 150.0
const GENS := {   # nom, modèle, où il se tient, ses heures
	"bergerie": ["Blandine", "Female_Adult_11", [16, -14], [6.0, 21.5]], "mas": ["Firmin", "Male_Adult_14", [10, -11], [6.0, 21.5]], "val": ["Odile", "Female_Adult_05", [11, -15], [6.0, 23.5]],
	"chasse": ["Gaspard", "Male_Adult_11", [1.5, -4], [0.0, 24.0]], "quai": ["Lucette", "Female_Adult_13", [0, 0], [6.0, 22.0]]}
var jv: JeuVille
var gibier: Gibier
var peche: Peche
var la := {}                   # qui est là : clé -> Perso
var _t := 0.0
var _ici := ""                 # l'endroit où l'on est

func _init(v: JeuVille) -> void: jv = v; name = "Nature"; gibier = Gibier.new(v); add_child(gibier); peche = Peche.new(v); add_child(peche)
static func N(V: Dictionary) -> Dictionary:
	var n: Dictionary = V.get_or_add("nature", {}); for q in [["canne", 0], ["rec", {}], ["dits", {}]]: if not n.has(q[0]): n[q[0]] = q[1]
	return n
static func kg(x: float) -> String: return "%d kg" % int(x) if x >= 10 else ("%s kg" % str(snappedf(x, 0.1)).replace(".", ","))
static func kilos(P: Array) -> float: return P.reduce(func(a, q): return a + float(q[1]), 0.0)
static func note(V: Dictionary, k: String, x: float) -> bool: 
	var r: Dictionary = N(V).rec; if x <= float(r.get(k, 0.0)): return false
	r[k] = x; return true
static func nom(k: String) -> String: return Gibier.E[k].n if Gibier.E.has(k) else Peche.P[k].n
static func prix(q: Array, chez: String) -> float:   # Gaspard paie bien le gibier, Lucette le poisson
	var b := Gibier.E.has(q[0]); return float(q[1]) * (Gibier.E[q[0]].prix if b else Peche.P[q[0]].prix) * (1.0 if b == (chez == "chasse") else 0.75)
static func total(P: Array, chez: String) -> float: return roundf(P.reduce(func(a, q): return a + prix(q, chez), 0.0))
func vendre(chez: String) -> float:
	var x := total(jv.V.prises, chez); if x <= 0: return 0.0
	jv.V.prises = []; Empire.propre(x); Empire.stat("nature", x); jv.sons.jouer("billets"); jv.garder(); return x

# ───── trouver un endroit
static func connu(V: Dictionary, k: String) -> bool: return not Terroir.S[k].has("cache") or V.get("trouves", {}).has(k)
func trouver(k: String, dit := false) -> void:
	if jv.V.trouves.has(k): return
	jv.V.trouves[k] = 1; var S: Dictionary = Terroir.S[k]; if S.has("cache"): Progression.gain("cache"); jv.sons.jouer("sting"); jv.hud.carte("Sur ta carte" if dit else "Endroit découvert", S.n, S.mot)
	jv.garder()
func reste() -> int: return Terroir.S.keys().filter(func(k): return not connu(jv.V, k)).size()
func reperes() -> Array:
	var L := []; for k in Terroir.S: if connu(jv.V, k): L.append([Terroir.la(k), "♣" if k == "chasse" else "C" if Terroir.S[k].has("cache") else "◇", Color("d07a50") if Terroir.S[k].has("cache") else Color("8fd070"), Terroir.S[k].n, "n_" + k])
	for i in Peche.SPOTS.size(): L.append([Peche.spot(i)[0], "~", Color("5ab8d8"), "Coin de pêche" + (", chez Lucette" if i == Peche.CHEZ else ""), "peche_%d" % i])
	return L
static func infos(k: String, V: Dictionary) -> Array:
	if k.begins_with("peche_"): return ["Une canne est posée là, à qui veut", "Lucette rachète poissons et gibier"] if k == "peche_%d" % Peche.CHEZ else ["Une canne est posée là, à qui veut"]
	return [Terroir.S[k.trim_prefix("n_")].mot]

# ───── chaque image
func pas(dt: float) -> void:
	gibier.pas(dt); peche.pas(dt); _t -= dt; if _t > 0 or jv.etat == "noir": return
	_t = 0.5; var p := jv.ici(); var dehors: bool = jv.piece == null and jv.detenu == null; _ici = ""
	for k in Terroir.S:
		var c := Terroir.la(k); var e := Vector2(c.x - p.x, c.z - p.z).length(); if e > VOIR + 60.0 or not dehors: continue
		if e < VOIR * (0.6 if Terroir.S[k].has("cache") else 1.0): _ici = k; trouver(k)
		if Terroir.S[k].has("garde") and e < 88.0: _garder(k)
	for k in GENS:
		var q := place(k); var e: float = q[0].distance_to(p); var h: Array = GENS[k][3]; var veut: bool = dehors and e < 120.0 and jv.V.heure >= h[0] and jv.V.heure < h[1] and jv.V.jour >= float(N(jv.V).dits.get("fache_" + k, 0))
		if veut and not la.has(k): la[k] = jv._figurant(GENS[k][1], q[0], q[1], "idle_look_around_01")
		elif not veut and la.has(k): la[k].queue_free(); la.erase(k)
		if la.has(k): var d: Vector3 = p - q[0]; la[k].rotation.y = lerp_angle(la[k].rotation.y, atan2(d.x, d.z) if e < 9.0 else float(q[1]), 0.5)
static func place(k: String) -> Array:
	if k == "quai": return Peche.marchande()
	return [Terroir.la(k, GENS[k][2][0], GENS[k][2][1]), 0.0]
## on a tué une bête de la ferme : son propriétaire appelle les gendarmes et ne te parle plus de trois jours
func colere(k: String) -> void:
	if not GENS.has(k): return
	if la.has(k): N(jv.V).dits["fache_" + k] = int(jv.V.jour) + 3; la[k].queue_free(); la.erase(k); jv.dire("%s : « Mes bêtes ! J’appelle les gendarmes ! »" % GENS[k][0], "bad"); jv.vie.chercher(2)

# ───── les hommes qui gardent
func _garder(k: String) -> void:
	var g: String = Bandes.GANGS.keys()[absi(hash(k)) % Bandes.GANGS.size()]; var c := Terroir.la(k); var P := [Vector3(3, 0, 8), Vector3(-9, 0, 1), Vector3(11, 0, 3), Vector3(1, 0, -7)]; var J := int(jv.V.jour)
	for i in int(Terroir.S[k].garde):
		var id := Gangs._id("site", g, Terroir.S.keys().find(k) * 10 + i); var cle := "%s-%d-%d" % [k, i, J / 3]; if jv.gangs._hs.has(cle) or jv.gangs._la(id): continue
		var p: Vector3 = c + P[i]; p.y = Dehors.terrain(p.x, p.z); jv.gangs._homme("site", g, k, i, id, p, p, cle, true)
func alerte(k: String) -> void: jv.gangs.colere("site", k)

# ───── ce qu'on y prend
func pleine(n: String) -> bool: return jv.V.jour >= float(jv.V.vides.get(n, 0))
func actions(p: Vector3, A: Array) -> void:
	peche.actions(p, A); gibier.actions(p, A)
	for k in la: var e: float = la[k].position.distance_to(p); if e < 2.8: A.append(JeuVille._a("nature", "Parler à %s" % GENS[k][0], e * 0.5, 0.3, func(): jv.ouvrir("nature", k)))
	var M: Array = jv.dehors.malles
	for i in M.size():
		var e: float = M[i][1].distance_to(p); if e < 2.1 and pleine("malle%d" % i): A.append(JeuVille._a("malle", M[i][3], e, 1.8, prendre.bind(i)))
func prendre(i: int) -> void:
	var m: Array = jv.dehors.malles[i]; var a := jv._sur(jv.j.position, 14.0); var place_: float = jv.sac_max() * (3.0 if a and jv.a_soi(a) else 1.0) - jv.poids(); var L := []; var B: Dictionary = jv.V.butin
	for k in m[2]:
		var o: Dictionary = Campagne.OBJ[k]; var n := mini(int(m[2][k]), int(place_ / o.p)); if n > 0: B[k] = int(B.get(k, 0)) + n; place_ -= n * o.p; L.append("%d × %s" % [n, o.n.to_lower()])
	if L.is_empty(): jv.dire("Ton sac est plein. Gare ta voiture à côté pour en charger plus", "bad"); return
	jv.V.vides["malle%d" % i] = int(jv.V.jour) + PLEIN; jv.sons.jouer("sac"); jv.dire("+ " + ", ".join(L), "or"); alerte(m[0]); jv.garder()

# ───── ce qu'on se dit
func tuyau() -> bool:   # un endroit caché de plus sur la carte
	var K := Terroir.S.keys().filter(func(k): return not connu(jv.V, k)); if K.is_empty() or not Empire.payer(TUYAU, false, "sale"): return false
	var p := jv.ici(); K.sort_custom(func(a, b): return Terroir.la(a).distance_to(p) < Terroir.la(b).distance_to(p)); jv.sons.jouer("billets"); jv.fermer(); trouver(K[0], true); jv.gps = Terroir.la(K[0]); return true
func cartouches() -> bool:
	if not Empire.payer(24.0, false, "sale"): return false
	var r: Array = jv.armes.reste("juxta"); r[1] = int(r[1]) + 20; jv.sons.jouer("meca"); jv.garder(); return true
func canne(n: int, x: float) -> bool:
	if x > 0 and not Empire.payer(x, false, "sale"): return false
	N(jv.V).canne = maxi(int(N(jv.V).canne), n); jv.sons.jouer("ok"); jv.garder(); return true
