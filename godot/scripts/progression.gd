extends Node
## La progression à deux niveaux. 1) Le GANG : une notoriété commune, cinq paliers, elle ouvre des accès et des contacts (Campagne.C.xp).
## 2) Les SPÉCIALITÉS : trois branches par joueur, rangées par pseudo dans la sauvegarde de l'hôte (Campagne.C.perso) ; elles rendent plus efficace, elles ne ferment rien.
## Règle : l'argent seul décide des voitures, des tenues et des armes. Jamais un niveau. Tous les nombres sont dans ce fichier.
signal palier_gagne(n: int)                              # 0 à 4
signal niveau_gagne(cle: String, branche: String, n: int)   # n : 1 à 5
signal change

# ───── le gang
const PALIERS := [
	{"n": "Petite frappe", "xp": 0, "points": 1, "commerces": 0, "ouvre": ["Vente de drogue au détail, en solo", "Cambriolages de maisons", "Petits commerces", "La prison, avec caution ou avocat"]},
	{"n": "Équipe de rue", "xp": 500, "points": 1, "commerces": 0, "ouvre": ["Un point de deal tenu par une équipe", "Les boîtes de nuit", "Le receleur : bijoux et montres"]},
	{"n": "Réseau installé", "xp": 1500, "points": 3, "commerces": 1, "ouvre": ["Trois points de deal", "La recette livrée toute seule au QG", "Les soirées techno", "Le cartel : la vente en gros", "Un premier commerce légal", "Le garagiste véreux", "Un commissaire qui regarde ailleurs"]},
	{"n": "Organisation", "xp": 3500, "points": 3, "commerces": 3, "ouvre": ["Les bijouteries", "Alertes de stock et réglage de la coupe", "Trois commerces légaux", "La hackeuse : alarme et caméras retardées", "Avocat 20 % moins cher"]},
	{"n": "Gros bonnet", "xp": 7000, "points": 999, "commerces": 999, "ouvre": ["Les banques", "Des points de deal dans toute la ville", "Les contrats VIP, la nuit", "Le blanchiment au maximum"]}]
## chaque accès : le palier qu'il demande (0 à 4)
const ACCES := {"detail": 0, "maison": 0, "commerce": 0, "prison": 0, "equipe": 1, "club": 1, "receleur": 1, "livraison_auto": 2, "techno": 2, "cartel": 2, "blanchir": 2, "garagiste": 2, "commissaire": 2, "bijouterie": 3, "stocks": 3, "hacker": 3, "avocat": 3, "banque": 4, "vip": 4, "blanchir_max": 4}

# ───── les spécialités
const SEUILS := [0, 150, 400, 800, 1500]
const BRANCHES := {
	"trafic": {"n": "Drogue et trafic", "niv": ["Les bases", "Découpe et emballage 15 % plus rapides, en prison aussi", "+10 % sur les ventes : rue, clubs, techno", "En rupture, les clients partent 20 % moins vite", "+20 % de volume à la coupe, moins de contrôles et de balances"]},
	"braquage": {"n": "Braquages et action", "niv": ["Les bases", "Serrures et coffres ouverts 15 % plus vite", "Moins de bruit dans les maisons", "+5 secondes avant l’alarme", "Ton sac porte 15 % de plus, les coups font 25 % moins mal"]},
	"conduite": {"n": "Business, auto et logistique", "niv": ["Les bases", "Voitures volées 15 % plus vite, revendues 10 % plus cher", "L’argent se blanchit 20 % plus vite", "La police te perd 20 % plus facilement, avocat 15 % moins cher", "Convois et livraisons 40 % moins risqués"]}}

# ───── d'où vient l'expérience : [gang au moins, gang au plus, branche, points de spécialité]
const SOURCES := {
	"detail": [10, 25, "trafic", 6], "livraison": [10, 25, "trafic", 10], "club": [40, 80, "trafic", 22], "techno": [40, 80, "trafic", 22], "vip": [60, 80, "trafic", 30], "cartel": [60, 80, "trafic", 30], "recette": [50, 50, "trafic", 14], "blanchiment": [60, 60, "conduite", 16],
	"taule": [15, 15, "trafic", 10], "maison": [30, 60, "braquage", 28], "fourgon": [110, 220, "braquage", 70],
	# gestes : rien pour le gang, un peu pour celui qui les fait
	"metier_herbe": [0, 4, "m_herbe", 45], "metier_cocaine": [0, 8, "m_cocaine", 45], "metier_ecstasy": [0, 6, "m_ecstasy", 45], "coupe": [0, 0, "trafic", 5], "emballage": [0, 0, "trafic", 2], "serrure": [0, 0, "braquage", 5], "coffre": [0, 0, "braquage", 9], "nego": [0, 0, "braquage", 8], "vol_voiture": [0, 0, "conduite", 10], "montee": [5, 15, "conduite", 30], "bande": [40, 90, "braquage", 24], "voiture_vendue": [0, 0, "conduite", 14], "fuite": [0, 0, "conduite", 22], "semer": [0, 0, "conduite", 18]}
## un braquage : [gang au moins, gang au plus], selon ce que vaut le lieu
const BRAQUAGES := [[30, 60], [60, 110], [110, 190], [200, 350], [350, 500]]

var recu := {}      # chez un ami : {xp, perso, moi}, envoyé par l'hôte
var _der := -1

# ───── lire
func chez_un_ami() -> bool: return Reseau.role == "invite" and not recu.is_empty()
func xp() -> float: return float(recu.xp) if chez_un_ami() else float(Campagne.C.xp)
static func palier_de(x: float) -> int:
	var r := 0
	for i in PALIERS.size(): if x >= PALIERS[i].xp: r = i
	return r
func palier() -> int: return palier_de(xp())
func titre(n := -1) -> String: return PALIERS[palier() if n < 0 else n].n
func avance() -> float:   # vers le palier suivant, de 0 à 1
	var p := palier(); return 1.0 if p + 1 >= PALIERS.size() else (xp() - PALIERS[p].xp) / float(PALIERS[p + 1].xp - PALIERS[p].xp)
func acces(k: String) -> bool: return palier() >= int(ACCES[k])
func manque(k: String) -> String: return "" if acces(k) else "Palier %d du gang nécessaire : « %s »" % [int(ACCES[k]) + 1, PALIERS[ACCES[k]].n]
func perso_tout() -> Dictionary: return recu.perso if chez_un_ami() else Campagne.C.perso

## la clé d'un joueur : son pseudo en minuscules. Chez soi, si l'hôte change de nom, ses niveaux le suivent.
static func cle(n: String) -> String: return n.strip_edges().to_lower().left(18)
func moi() -> String:
	if chez_un_ami(): return str(recu.moi)
	var k := cle(Reglages.pseudo()); var C: Dictionary = Campagne.C; var a: String = C.hote_n
	if a != k:
		if a != "" and C.perso.has(a) and not C.perso.has(k): C.perso[k] = C.perso[a]; C.perso[k].n = Reglages.pseudo(); C.perso.erase(a)
		C.hote_n = k
	return k
func de(p) -> String:   # le joueur p d'une partie (dictionnaire pl), ou déjà une clé ; rien = moi
	if p is String: return p if p != "" else moi()
	if p is Dictionary and int(p.get("i", 0)) != Reseau.moi_i: return cle(str(p.get("n", "")))
	return moi()
func fiche(k: String) -> Dictionary: return perso_tout().get(k, {})
func points(b: String, p = "") -> float: return float(fiche(de(p)).get(b, 0.0))
static func niveau_de(x: float) -> int:
	var r := 1
	for i in SEUILS.size(): if x >= SEUILS[i]: r = i + 1
	return r
func niveau(b: String, p = "") -> int: return niveau_de(points(b, p))
func a(b: String, n: int, p = "") -> bool: return niveau(b, p) >= n
func meilleur(b: String, L: Array) -> int:
	var m := 1
	for p in L: m = maxi(m, niveau(b, p))
	return m

# ───── les bonus, chacun à un seul endroit
func duree_drogue(p = "") -> float: return (0.85 if a("trafic", 2, p) else 1.0) * (1.0 - 0.25 * Roles.force("chimiste", p))
func marge(p = "") -> float: return (1.10 if a("trafic", 3, p) else 1.0) * Territoire.marge()
func usure(p = "") -> float: return 0.80 if a("trafic", 4, p) else 1.0
func rendement(p = "") -> float: return (1.20 if a("trafic", 5, p) else 1.0) * Domaine.coupe()
func risque(p = "") -> float: return 0.65 if a("trafic", 5, p) else 1.0
func duree_serrure(p = "") -> float: return (0.85 if a("braquage", 2, p) else 1.0) * Territoire.porte()
func bruit(p = "") -> float: return 0.60 if a("braquage", 3, p) else 1.0
func alarme(L: Array) -> float: return 5.0 if meilleur("braquage", L) >= 4 else 0.0
func sac(p = "") -> float: return 1.15 if a("braquage", 5, p) else 1.0
func resiste(p = "") -> float: return (0.75 if a("braquage", 5, p) else 1.0) * (1.0 - 0.22 * Roles.force("bras", p))
func duree_vol(p = "") -> float: return (0.85 if a("conduite", 2, p) else 1.0) * (1.0 - 0.35 * Roles.force("chauffeur", p))
func livreur(p = "") -> float: return 1.10 if a("conduite", 2, p) else 1.0
func blanchir(p = "") -> float: return (1.20 if a("conduite", 3, p) else 1.0) * Territoire.blanchir()
func avocat(p = "") -> float: return 0.85 if a("conduite", 4, p) else 1.0
func fuite(p = "") -> float: return (0.80 if a("conduite", 4, p) else 1.0) * Territoire.fuite() * (1.0 - 0.18 * Roles.force("chauffeur", p))
func convoi(p = "") -> float: return (0.60 if a("conduite", 5, p) else 1.0) * Territoire.convoi() * (1.0 - 0.2 * Roles.force("chauffeur", p))

# ───── gagner : toujours chez l'hôte (ou seul)
## source : clé de SOURCES ; p : qui l'a fait ; q : qualité du travail, de 0 à 1 (elle place le gain entre le minimum et le maximum)
func gain(source: String, p = "", q := 0.5) -> int:
	Roles.compte(source, p, q); if p is String and p == "": Histoire.compte(source); Conseils.compter(source)
	if Reseau.role == "invite":
		if not Reseau._sim() and multiplayer.get_unique_id() != 1: Reseau.gang.gagne.rpc_id(1, source, q)
		return 0
	var s: Array = SOURCES[source]; perso(s[2], s[3], p); return gang(roundf(lerpf(s[0], s[1], clampf(q, 0, 1))))
func gang(x: float) -> int:   # renvoie le gain
	if Reseau.role == "invite" or x <= 0: return 0
	Campagne.gagner(x); change.emit(); return int(x)
func perso(b: String, x: float, p = "") -> void:
	if Reseau.role == "invite" or x <= 0: return
	var k := de(p); if k == "": return
	var T: Dictionary = Campagne.C.perso; if not T.has(k): T[k] = {"n": p.n if p is Dictionary and p.has("n") and k != moi() else (Reglages.pseudo() if k == moi() else k)}
	var n := niveau_de(T[k].get(b, 0.0)); T[k][b] = float(T[k].get(b, 0.0)) + x; var m := niveau_de(T[k][b])
	if m > n: niveau_gagne.emit(k, b, m)
	change.emit()
## ce que vaut un braquage pour le gang ; et : le palier du lieu, e : défis réussis (0 à 3), neuf : première fois
func braquage(rang: int, e: int, neuf: bool) -> float: var f: Array = BRAQUAGES[clampi(rang, 0, 4)]; return roundf(lerpf(f[0], f[1], clampf(e / 3.0 + (0.34 if neuf else 0.0), 0, 1)))

# ───── les annonces : chez soi et chez les amis
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Campagne.rang_gagne.connect(func(n: int): palier_gagne.emit(n); _dire("Le gang devient « %s » : %s" % [PALIERS[n].n, ", ".join(PALIERS[n].ouvre).to_lower()], "ok"))
	niveau_gagne.connect(func(k: String, b: String, n: int): if BRANCHES.has(b): _dire("%s : %s niveau %d. %s" % [Campagne.C.perso[k].get("n", k), BRANCHES[b].n.to_lower(), n, BRANCHES[b].niv[n - 1]], "ok"))
func _dire(t: String, c: String) -> void: if not Campagne.essai: Reseau._dire(t, c)
