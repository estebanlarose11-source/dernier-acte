class_name Domaine extends RefCounted
## Les dessous du théâtre, sous la planque : quatre salles qui grandissent avec le gang, la salle des trophées, et le garage. Aucun affichage ici.
## Aucun niveau demandé : l'argent seul décide. État commun : V.domaine {dortoir, labo, bureau, garage : 0 à 3}.
const S := {
	"dortoir": {"n": "Le quartier des hommes", "prix": [4000, 18000, 70000], "lits": [0, 4, 8, 14], "niv": ["Une cave vide", "Des lits de camp", "Un vrai dortoir", "Comme à l’hôtel"], "d": "Tes hommes dorment ici. Un homme logé coûte 30 % de moins."},
	"labo": {"n": "Le labo", "prix": [8000, 35000, 140000], "plus": [0.0, 0.05, 0.10, 0.18], "niv": ["Des étagères cassées", "Une table et une balance", "Un vrai labo", "Une salle blanche"], "d": "Couper ici donne plus de doses, partout où tu coupes."},
	"bureau": {"n": "Le bureau du patron", "prix": [5000, 40000, 250000], "plus": [0.0, 0.10, 0.20, 0.35], "niv": ["Une pièce vide", "Une table et une chaise", "Un vrai bureau", "Un bureau de parrain"], "d": "Tes quartiers paient plus, et chaque matin une partie du dossier de police disparaît."},
	"garage": {"n": "Le garage", "prix": [6000, 30000, 120000], "places": [0, 4, 8, 14], "niv": ["Fermé", "Quatre places", "Huit places", "Quatorze places"], "d": "Tes voitures au chaud, et un pont pour les transformer."}}
static func neuf() -> Dictionary: return {"dortoir": 0, "labo": 0, "bureau": 0, "garage": 0, "tournee_j": 0}
static func niv(k: String) -> int: return clampi(int(Empire.V().domaine.get(k, 0)), 0, 3)
static func prix(k: String) -> float: return float(S[k].prix[niv(k)]) if niv(k) < 3 else -1.0
static func ameliorer(k: String) -> bool:
	var x := prix(k); if x < 0 or not Empire.payer(x, false, "sale"): return false
	Empire.V().domaine[k] = niv(k) + 1; Empire.dire(S[k].n, S[k].niv[niv(k)] + "."); Campagne.garder(); return true
# ───── ce que ça rapporte
static func hommes() -> int:
	var n := Usine.gens().size(); for k in Empire.POINTS: n += 2 * int(Empire.V().points[k].equipe)
	return n
static func loges() -> int: return mini(hommes(), S.dortoir.lits[niv("dortoir")])
static func salaires() -> float: return 1.0 - 0.30 * loges() / float(maxi(1, hommes()))
static func coupe() -> float: return 1.0 + S.labo.plus[niv("labo")]
static func tribut() -> float: return 1.0 + S.bureau.plus[niv("bureau")]
static func matin() -> void: if niv("bureau") and Empire.V().enquete.x > 0: Empire.dossier(-1.5 * niv("bureau"))
static func tournee() -> bool:   # une fois par jour, le moral de tous ceux qui travaillent pour toi
	if int(Empire.V().domaine.get("tournee_j", 0)) == int(Empire.V().jour) or not Empire.payer(prix_tournee(), false, "sale"): return false
	Empire.V().domaine.tournee_j = int(Empire.V().jour); for q in Usine.gens().values(): q.moral = minf(100.0, q.moral + 12.0)
	Campagne.garder(); return true
static func prix_tournee() -> float: return 60.0 + 25.0 * hommes()
## ce que tes hommes savent : toujours des choses vraies
static func echos() -> Array:
	var V := Empire.V(); var L := []; var h: Dictionary = V.chaleur; var pire := ""; for q in h: if pire == "" or h[q] > h[pire]: pire = q
	if pire and h[pire] >= 20: L.append("« Évite %s en ce moment. Il y a des patrouilles partout. »" % pire)
	for g in Bandes.GANGS: if Bandes.etat(g).haine >= Bandes.ARMES and not Bandes.treve(g): L.append("« %s : ils sortent armés maintenant. Ne traîne pas seul. »" % Bandes.GANGS[g].n)
	for k in Empire.POINTS: if V.points[k].a_moi and Empire.total(V.points[k].stock) < 5: L.append("« Au point %s, on n’a plus rien à vendre. »" % Empire.POINTS[k].n)
	if V.enquete.x >= 50: L.append("« Une femme de la police pose des questions sur toi. Keller, elle s’appelle. »")
	if V.commande: L.append("« Mirko cherche une %s. Il paie bien. »" % Auto.CAT[V.commande][0])
	if L.is_empty(): L = ["« Rien à signaler. C’est calme, et le calme, moi, j’aime pas ça. »", "« Tout roule, patron. »"]
	return L

# ───── les trophées : [nom, condition, fichier, objet, agrandi]
static func trophees() -> Array:
	var C: Dictionary = Campagne.C; var V := Empire.V(); var f: Dictionary = C.faits; var st: Dictionary = C.get("stats", {}); var pris := Territoire.nb()
	return [["Le premier casse", C.casses >= 1, "lieux", "caisse_enr", 0.9], ["Dix casses réussis", C.casses >= 10, "objets", "sac_or", 0.8], ["La bijouterie", f.has("bijouterie"), "lieux", "collier_rubis", 2.4], ["La grande banque", f.has("banque"), "objets", "lingot", 2.6],
		["Les quatre petites banques", ["agence", "faubourg", "boreale", "delorme"].all(func(k): return f.has(k)), "objets", "liasse", 3.0], ["Les trois coups de maître", ["galerie", "yacht", "train"].all(func(k): return f.has(k)), "objets", "lingot", 3.0], ["Une montre à soi", C.gagne >= 100000, "lieux", "montre_or", 5.0], ["Un million gagné", C.gagne >= 1e6, "lieux", "diamants", 3.0], ["Le premier quartier", pris >= 1, "masques", "loup", 1.0],
		["Toute la ville", pris >= Territoire.Q.size(), "masques", "crane", 1.0], ["Un convoi blindé", int(V.fourgon.pris) > 0, "commerces", "pieces_or", 1.6], ["L’usine", V.usine.a_moi, "commerces", "medicament", 1.6], ["La fin de l’histoire", int(V.histoire.get("ch", 0)) >= Histoire.CH.size(), "lieux", "champagne", 1.6]]
