class_name Territoire extends RefCounted
## La ville à prendre, quartier par quartier. L'influence (0 à 100) monte avec ce qu'on y tient : vendeurs, commerces, logements, gérants qui paient, bandes chassées.
## À PRISE, on lance la prise du quartier : une dernière bagarre contre la bande d'en face, ou une tournée des anciens là où il n'y a pas de bande. Chaque quartier pris donne un avantage au gang.
## État commun : Campagne.C.ville.territoire = {quartier: {x, a_moi, jour}}.
const PRISE := 60.0
const PERTE := 35.0            # en dessous, un quartier pris est perdu
const TRIBUT := 450.0          # par quartier et par matin, multiplié par le palier
const Q := {   # coin de vente du quartier (ou rien), avantage, ce qu'il fait
	"Cité des Peupliers": {"k": "peupliers", "n": "Des guetteurs", "d": "La police te perd 15 % plus vite, partout."},
	"Les Acacias": {"k": "acacias", "n": "Des voisins muets", "d": "Les portes se crochètent 20 % plus vite."},
	"Vieille ville": {"k": "halles", "n": "Le bouche-à-oreille", "d": "20 % de clients en plus sur tous tes coins."},
	"Zone industrielle": {"k": "canal", "n": "Les entrepôts", "d": "L’usine se sent deux fois moins, ses fournitures coûtent 25 % de moins."},
	"Rive sud": {"k": "gare", "n": "Les passeurs", "d": "Tes livraisons et tes convois risquent 40 % de moins."},
	"Centre d’affaires": {"k": "affaires", "n": "Des comptables", "d": "L’argent se blanchit 25 % plus vite."},
	"Les Hauts": {"k": "hauts", "n": "Le beau monde", "d": "Tout se vend 8 % plus cher."},
	"Les Jardins": {"k": "sud", "n": "Des bras", "d": "Tes hommes coûtent 25 % de moins chaque matin."},
	"Quartier de la nuit": {"k": "", "n": "Les videurs", "d": "20 % de plus sur ce que tu vends en boîte."}}

static func neuf() -> Dictionary:
	var r := {}
	for q in Q: r[q] = {"x": 0.0, "a_moi": false, "jour": 0}
	return r
static func T() -> Dictionary: return Empire.V().territoire
static func a_moi(q: String) -> bool: return T().has(q) and T()[q].a_moi
static func nb() -> int: return T().values().filter(func(t): return t.a_moi).size()
static func influence(q: String) -> float: return float(T()[q].x) if T().has(q) else 0.0
static func quartier_du_coin(k: String) -> String:
	for q in Q: if Q[q].k == k: return q
	return ""
static func bande(q: String) -> String: return Bandes.de(Q[q].k) if Q[q].k else ""
static func gagner(q: String, x: float) -> void:
	if not T().has(q): return
	var a: float = T()[q].x; T()[q].x = clampf(a + x, 0.0, 100.0)
	if a < PRISE and T()[q].x >= PRISE and not a_moi(q): Empire.dire(q, "On commence à dire que c’est chez toi. Il est temps de prendre le quartier.", "ok")

# ───── les avantages, chacun à un seul endroit
static func fuite() -> float: return 0.85 if a_moi("Cité des Peupliers") else 1.0
static func porte() -> float: return 0.80 if a_moi("Les Acacias") else 1.0
static func clients() -> float: return 1.20 if a_moi("Vieille ville") else 1.0
static func odeur() -> float: return 0.5 if a_moi("Zone industrielle") else 1.0
static func fourniture() -> float: return 0.75 if a_moi("Zone industrielle") else 1.0
static func convoi() -> float: return 0.60 if a_moi("Rive sud") else 1.0
static func blanchir() -> float: return 1.25 if a_moi("Centre d’affaires") else 1.0
static func marge() -> float: return 1.08 if a_moi("Les Hauts") else 1.0
static func salaires() -> float: return 0.75 if a_moi("Les Jardins") else 1.0
static func boites() -> float: return (1.20 if a_moi("Quartier de la nuit") else 1.0) * (1.10 if Histoire.a(2, "a") else 1.0)

# ───── l'influence, heure par heure
static func presence(q: String) -> Array:   # [combien par heure, ce qui compte]
	var v := Empire.V(); var x := 0.0; var L := []; var k: String = Q[q].k
	if k and v.points[k].equipe: x += 1.4 + 0.5 * v.points[k].equipe; L.append("ton équipe au coin")
	var n := 0; for c in Empire.COMMERCES: if v.commerces[c].a_moi and Ville.quartier_de(c) == q: n += 1
	if n: x += 0.9 * n; L.append("%d commerce%s" % [n, "s" if n > 1 else ""])
	n = 0; for b in Immo.a_moi(): if Immo.Q.get(b, "") == q: n += 1
	if Usine.a_moi() and q == "Zone industrielle": n += 1
	if n: x += 0.5 * n; L.append("%d adresse%s" % [n, "s" if n > 1 else ""])
	n = 0; for r in v.rackets: if v.rackets[r].has("x") and not v.rackets[r].get("garde", false) and Ville.quartier(v.rackets[r].x, v.rackets[r].z) == q: n += 1
	if n: x += minf(1.5, 0.5 * n); L.append("%d gérant%s qui paie%s" % [n, "s" if n > 1 else "", "nt" if n > 1 else ""])
	if q == "Quartier de la nuit": for c in Empire.CLUBS: if v.clubs[c].contact: x += 0.9; L.append("ton contact au %s" % Empire.CLUBS[c].n)
	return [x, L]
static func heure() -> void:
	for q in Q:
		var t: Dictionary = T()[q]; var p := presence(q); gagner(q, p[0] if p[0] > 0 else (-0.9 if t.a_moi else -0.35)); var k: String = Q[q].k
		if k and Bandes.tient(k) and not t.a_moi: t.x = minf(t.x, 45.0)   # tant qu'une bande est au coin, on ne va pas plus loin
		if t.a_moi and t.x < PERTE: perdre(q)
static func matin() -> void:
	var x := roundf(TRIBUT * nb() * (1 + Progression.palier()) * (2.0 if Histoire.a(4, "b") else 1.0) * Domaine.tribut()); if x > 0: Empire.sale(x); Empire.dire("Tes quartiers", "%d quartier%s à toi : %s ce matin." % [nb(), "s" if nb() > 1 else "", Campagne.eur(x)])

# ───── prendre, perdre
static func prix(q: String) -> float: return roundf(3500.0 * (1.0 + Progression.palier()) * (1.0 + 0.35 * nb()) / 100.0) * 100.0
static func manque(q: String) -> String:
	if a_moi(q): return "Il est déjà à toi"
	if influence(q) < PRISE: return "Influence : %d sur %d" % [int(influence(q)), int(PRISE)]
	if Empire.V().attaque != null: return "Une bagarre est déjà en cours en ville"
	if Q[q].k and Empire.V().points[Q[q].k].equipe < 1: return "Mets d’abord des vendeurs au coin"
	return ""
static func prendre(q: String) -> bool:   # contre une bande : ils viennent tous ; sinon on paie la tournée des anciens
	if manque(q) != "": return false
	var g := bande(q)
	if g == "":
		if not Empire.payer(prix(q), false, "sale"): return false
		pris(q); return true
	var n := 4 + int(Bandes.etat(g).haine > 50) + int(nb() > 3); Empire.V().attaque = {"k": Q[q].k, "g": g, "fin": Empire.temps() + 4.0, "deb": Empire.temps(), "reste": n, "n": n, "prise": q}
	Empire.dire("La prise du quartier", "%s : « %s » arrivent à %d. Si tu tiens le coin, tout le quartier est à toi." % [q, Bandes.GANGS[g].n, n], "bad"); return true
static func pris(q: String) -> void:
	T()[q].merge({"x": 100.0, "a_moi": true, "jour": int(Empire.V().jour)}, true); Progression.gang(80.0); if bande(q): Bandes.hair(bande(q), 25.0)
	Empire.dire("%s est à toi" % q, "%s : %s" % [Q[q].n, Q[q].d], "or"); if nb() == Q.size(): Empire.dire("Toute la ville", "Neuf quartiers, un seul nom : le tien.", "or")
	Campagne.garder()
static func perdre(q: String) -> void: T()[q].a_moi = false; T()[q].x = minf(T()[q].x, 30.0); Empire.dire("%s est perdu" % q, "Plus personne n’y tient la rue pour toi. Il faudra revenir.", "bad"); Campagne.garder()
## une attaque vient de se finir sur un coin
static func apres(a: Dictionary, tenu: bool) -> void:
	var q := quartier_du_coin(a.k); if q == "": return
	if tenu and a.has("prise"): pris(a.prise); return
	if tenu: gagner(q, 15.0); return
	T()[q].x = maxf(0.0, T()[q].x - (45.0 if a.has("prise") else 30.0))
	if T()[q].a_moi and T()[q].x < 65.0: perdre(q)
static func resume(r: Dictionary) -> void:
	for q in Q: if not a_moi(q) and influence(q) >= PRISE: r.ce_soir.append("%s est prêt à tomber" % q)
	for q in Q: if a_moi(q) and influence(q) < 55.0: r.chaud.append("%s t’échappe" % q)
static func couleur(q: String) -> Color:   # pour la carte ; transparent : à personne
	if a_moi(q): return Blason.vive()
	var g := bande(q) if T().has(q) else ""; return Color(Bandes.GANGS[g].coul) if g and Bandes.tient(Q[q].k) else Color(0, 0, 0, 0)
