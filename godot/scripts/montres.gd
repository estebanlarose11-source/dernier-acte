class_name Montres
## Les montres de luxe : la liste, les prix, la collection du gang (Campagne.C.ville.montres), et l'objet en 3D.
## Une montre volée ou en stock est un objet ordinaire (Campagne.OBJ, clé « w_… ») : on peut la revendre, ou la garder dans la collection.
const M := {   # marque, modèle, prix neuf, ce qu'en dit l'horloger, livrée avec son bel écrin, matière de l'écrin sinon
	"w_trace": ["Tissot", "T-Race", 690, "Un chrono de course, solide et honnête.", false, "22242a"],
	"w_presence": ["Longines", "Présence", 1650, "Fine, dorée, discrète. La montre d’un notaire.", false, "1c2f52"],
	"w_pilote": ["Rolex", "Cuir et trois poussoirs", 3900, "Une pièce refaite sur bracelet cuir. On ne pose pas de questions.", false, "14502f"],
	"w_deville": ["Omega", "De Ville", 4600, "Petite seconde, aiguilles d’or rose.", false, "7a1218"],
	"w_carrera": ["TAG Heuer", "Carrera Chrono", 5400, "Née pour les pilotes, portée par les avocats.", false, "1a1a1c"],
	"w_snowflake": ["Grand Seiko", "Snowflake", 6600, "Le cadran imite la neige des montagnes de Shinshu.", false, "23303f"],
	"w_seamaster": ["Omega", "Seamaster", 6900, "Trois cents mètres sous l’eau, et toujours à l’heure.", false, "7a1218"],
	"w_snowflake_bleu": ["Grand Seiko", "Nuit de neige", 7400, "La même neige, mais à minuit.", false, "23303f"],
	"w_tank_acier": ["Cartier", "Tank acier", 4200, "Dessinée en 1917. Personne n’a fait mieux depuis.", false, "8a1220"],
	"w_tank": ["Cartier", "Tank or", 12800, "Dessinée en 1917. Personne n’a fait mieux depuis.", false, "8a1220"],
	"w_breitling": ["Breitling", "Chronographe", 8900, "Un tableau de bord d’avion au poignet.", false, "1c2f52"],
	"w_deepsea": ["Rolex", "Deepsea", 14500, "Faite pour descendre là où personne ne remonte.", false, "14502f"],
	"w_batgirl": ["Rolex", "GMT-Master II « Batgirl »", 19800, "Deux fuseaux horaires, une lunette bleue et noire, et la boîte verte.", true, ""],
	"w_calatrava": ["Patek Philippe", "Calatrava", 32000, "On ne la possède jamais vraiment : on la garde pour la suivante.", false, "3a2418"],
	"w_hublot": ["Hublot", "Big Bang or", 36000, "Elle s’entend avant d’être vue.", false, "0c0c0e"],
	"w_calatrava_or": ["Patek Philippe", "Calatrava or jaune", 38500, "La même, en or massif. Le vrai chic ne crie pas.", false, "3a2418"],
	"w_offshore_acier": ["Audemars Piguet", "Royal Oak Offshore", 41000, "Huit vis, un gros boîtier, aucune excuse.", false, "2a1c12"],
	"w_daydate": ["Rolex", "Day-Date", 42000, "Le jour écrit en toutes lettres. La montre des présidents.", false, "14502f"],
	"w_royaloak": ["Audemars Piguet", "Royal Oak", 46000, "La reine de l’acier. Trois ans d’attente, sauf pour toi.", false, "2a1c12"],
	"w_submariner": ["Rolex", "Submariner diamants", 48000, "Chaque maillon est serti. Même la lune en est jalouse.", false, "14502f"],
	"w_royaloak_b": ["Audemars Piguet", "Royal Oak, écrin laqué", 52000, "La reine de l’acier, dans sa boîte de laque verte.", true, ""],
	"w_daydate_or": ["Rolex", "Day-Date or jaune", 56000, "Tout en or. Même les caïds la rangent avant de dormir.", false, "14502f"],
	"w_aquanaut": ["Patek Philippe", "Aquanaut", 68000, "La plus demandée de Genève. Il n’y en a que deux en ville.", false, "3a2418"],
	"w_offshore": ["Audemars Piguet", "Royal Oak Offshore or rose", 78000, "Le chrono en or rose, lourd comme un secret.", false, "2a1c12"],
	"w_royaloak_or": ["Audemars Piguet", "Royal Oak or rose", 92000, "La pièce qui fait taire une table entière.", false, "2a1c12"]}
static var _me := {}

static func nom(k: String) -> String: return "%s %s" % [M[k][0], M[k][1]]
static func prix(k: String) -> float: return float(M[k][2])
static func marques() -> Array:
	var r := []; for k in M: if not M[k][0] in r: r.append(M[k][0])
	return r
static func C() -> Dictionary: return Campagne.C.ville.get_or_add("montres", {})
static func a(k: String) -> bool: return int(C().get(k, 0)) > 0
static func nb() -> int:
	var n := 0; for k in C(): n += int(C()[k])
	return n
static func valeur() -> float:
	var s := 0.0; for k in C(): if M.has(k): s += prix(k) * int(C()[k])
	return s
static func miennes() -> Array: var L := M.keys().filter(a); L.sort_custom(func(x, y): return prix(x) > prix(y)); return L
## dans ma poche ou à la planque, pas encore rangées dans la collection
static func dehors() -> Dictionary:
	var r := {}; for S: Dictionary in [Campagne.C.ville.get("butin", {}), Campagne.C.stock]: for k in S: if M.has(k) and int(S[k]) > 0: r[k] = int(r.get(k, 0)) + int(S[k])
	return r
static func acheter(k: String) -> bool:
	if not Empire.payer(prix(k)): return false
	C()[k] = int(C().get(k, 0)) + 1; Empire.stat("montres", 1); return true
static func garder(k: String) -> bool:
	for S: Dictionary in [Campagne.C.ville.get("butin", {}), Campagne.C.stock]:
		if int(S.get(k, 0)) <= 0: continue
		S[k] = int(S[k]) - 1
		if S[k] <= 0: S.erase(k)
		C()[k] = int(C().get(k, 0)) + 1; return true
	return false
static func sortir(k: String) -> bool:   # de la collection vers le stock, pour la revendre
	if not a(k): return false
	C()[k] = int(C()[k]) - 1
	if C()[k] <= 0: C().erase(k); if portee() == k: porter("")
	Campagne.C.stock[k] = int(Campagne.C.stock.get(k, 0)) + 1; return true
static func portee() -> String: var k := str(Reglages.v.get("montre", "")); return k if M.has(k) else ""
static func porter(k: String) -> void: Reglages.v.montre = k; Reglages.garder()
## une montre au hasard ; riche : 0 (petite maison) à 2 (villa), 3 (club-house, coffres)
static func hasard(g: RandomNumberGenerator, riche: int) -> String:
	var L := M.keys().filter(func(k): return prix(k) <= [1700, 7000, 48000, 99999][riche] and prix(k) >= [0, 0, 4000, 12000][riche]); return L[g.randi() % L.size()]

# ───── l'objet : cadran vers +z, midi en haut, à sa vraie taille
static func _maille(k: String) -> Mesh:
	var n := k.trim_prefix("w_")
	if not _me.has(n): var s: Node = load("res://assets/montres/%s.glb" % n).instantiate(); _me[n] = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free()
	return _me[n]
static func photo(k: String) -> Texture2D: return load("res://assets/ui/montres/%s.webp" % k.trim_prefix("w_"))
static func objet(k: String, e := 1.0, loin := 16.0) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = _maille(k); i.scale = Vector3.ONE * e; i.visibility_range_end = loin; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return i
static func _m(c: Color, r := 0.6, m := 0.0) -> StandardMaterial3D: return Piece.mat("", c, 1, r, m)
## couchée sur son coussin, penchée vers celui qui regarde (vers +z) ; posée à y = 0
static func couchee(k: String, e := 1.0, pente := 0.95, coussin := Color(0.80, 0.77, 0.70)) -> Node3D:
	var n := Node3D.new()
	if M[k][4]: var i := objet(k, e); n.add_child(i); i.position.y = -i.mesh.get_aabb().position.y * e; return n
	var a := _maille(k).get_aabb(); var p := Node3D.new(); p.rotation.x = -pente; n.add_child(p); p.add_child(objet(k, e)); var L := Places.Lot.new(); var r := minf(a.size.z * 0.36, a.size.y * 0.36)
	L.cyl(Vector3(0, 0, -a.size.z * 0.10), r, a.size.x * 1.15, _m(coussin, 0.95), Basis(Vector3.BACK, PI / 2), -1, 20); var c := MeshInstance3D.new(); c.mesh = L.mesh(); c.scale = Vector3.ONE * e; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(c)
	var b := Basis(Vector3.RIGHT, -pente); var bas := 0.0; for u in 8: bas = minf(bas, (b * a.get_endpoint(u)).y)
	p.position.y = -bas * e * 0.96; return n
## la même dans son écrin ouvert : cuir à la couleur de la maison, soie claire, coussin
static func ecrin(k: String, e := 1.0) -> Node3D:
	if M[k][4]: return couchee(k, e)
	var n := Node3D.new(); var L := Places.Lot.new(); var cu := Piece.mat("cuir", Color(M[k][5]).lightened(0.10), 3.0, 0.45); var so := _m(Color(0.86, 0.82, 0.73), 0.9); var la := _m(Color(0.86, 0.68, 0.36), 0.25, 1.0); var w := 0.125; var h := 0.052
	L.b(Vector3(0, 0.005, 0), Vector3(w, 0.010, w), cu)
	for s in [-1.0, 1.0]: L.b(Vector3(s * (w / 2 - 0.005), h / 2, 0), Vector3(0.010, h, w), cu); L.b(Vector3(0, h / 2, s * (w / 2 - 0.005)), Vector3(w, h, 0.010), cu)
	L.b(Vector3(0, 0.013, 0), Vector3(w - 0.02, 0.006, w - 0.02), so); L.b(Vector3(0, h * 0.7, w / 2 + 0.001), Vector3(0.012, 0.010, 0.004), la)
	var B := Basis(Vector3.RIGHT, -0.35); var q := Vector3(0, h, -w / 2); L.b(q + B * Vector3(0, w / 2, -0.012), Vector3(w, w, 0.024), cu, B); L.b(q + B * Vector3(0, w / 2, 0.0005), Vector3(w - 0.018, w - 0.018, 0.002), so, B); L.b(q + B * Vector3(0, w / 2, 0.002), Vector3(0.034, 0.005, 0.001), la, B)
	var i := MeshInstance3D.new(); i.mesh = L.mesh(); i.scale = Vector3.ONE * e; i.visibility_range_end = 16.0; n.add_child(i); var m := couchee(k, e, 1.0, Color(0.86, 0.82, 0.73)); m.position = Vector3(0, 0.017, 0.008) * e; n.add_child(m); return n
