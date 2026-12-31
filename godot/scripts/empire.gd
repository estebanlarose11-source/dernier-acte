extends Node
## L'empire : drogue, points de deal, nuit, commerces, blanchiment, rackets, justice. Que des règles et des nombres, aucun affichage.
## Tout l'état est dans Campagne.C.ville (enregistré avec la carrière). L'horloge appelle heure() une fois par heure du jeu.
signal nouvelle(titre: String, texte: String, genre: String)   # genre : "or", "bad", "aide"

# ───── données fixes
## prix : la dose vendue au détail, pure ; gros : au kilo chez le cartel, ramené à la dose
const DROGUES := {
	"herbe": {"n": "Herbe", "u": "g", "prix": 9.0, "gros": 4.6, "zone": "ferme", "caisse": 700, "coul": "7fbf5a"},
	"cocaine": {"n": "Cocaïne", "u": "g", "prix": 62.0, "gros": 31.0, "zone": "piste", "caisse": 350, "coul": "e8e6e0"},
	"ecstasy": {"n": "Ecstasy", "u": "cachets", "prix": 11.0, "gros": 5.2, "zone": "usine", "caisse": 900, "coul": "e07fb8"},
	"champi": {"n": "Champignons", "u": "g", "prix": 13.0, "gros": 6.0, "zone": "", "caisse": 400, "coul": "c98f5a"}}
const ZONES := {"ferme": {"n": "La ferme des Garrigues", "d": "herbe", "mot": "Six gardes, trois serres. La nuit, ils dorment à moitié."}, "piste": {"n": "La piste des Marais", "d": "cocaine", "mot": "Un avion se pose, le chargement ne reste jamais longtemps."}, "usine": {"n": "L’usine de la Combe", "d": "ecstasy", "mot": "Ils fabriquent jour et nuit derrière les grillages."}}
## les coins de rue : pâté de maisons, débit (doses par heure et goût), pureté attendue, bande qui tient le coin (0 à 100)
const POINTS := {
	"peupliers": {"n": "Cité des Peupliers", "c": [2, 4], "gout": {"herbe": 26, "cocaine": 1.2, "ecstasy": 4}, "pur": 0.35, "bande": 0, "prix": 0},
	"acacias": {"n": "Les Acacias", "c": [10, 2], "gout": {"herbe": 18, "cocaine": 1.6, "ecstasy": 5, "champi": 3}, "pur": 0.45, "bande": 20, "prix": 0},
	"halles": {"n": "Les Halles", "c": [9, 7], "gout": {"herbe": 22, "cocaine": 3.0, "ecstasy": 8, "champi": 4}, "pur": 0.50, "bande": 45, "prix": 0},
	"canal": {"n": "Le Canal", "c": [6, 12], "gout": {"herbe": 30, "cocaine": 2.0, "ecstasy": 6}, "pur": 0.35, "bande": 60, "prix": 0},
	"gare": {"n": "La Gare", "c": [18, 12], "gout": {"herbe": 34, "cocaine": 4.0, "ecstasy": 12, "champi": 6}, "pur": 0.45, "bande": 70, "prix": 0},
	"affaires": {"n": "Centre d’affaires", "c": [21, 8], "gout": {"herbe": 8, "cocaine": 11.0, "ecstasy": 6, "champi": 3}, "pur": 0.72, "bande": 62, "prix": 0},
	"hauts": {"n": "Les Hauts", "c": [22, 2], "gout": {"herbe": 7, "cocaine": 9.0, "ecstasy": 7, "champi": 4}, "pur": 0.80, "bande": 25, "prix": 0},
	"sud": {"n": "Cité du Sud", "c": [23, 16], "gout": {"herbe": 38, "cocaine": 1.8, "ecstasy": 9, "champi": 5}, "pur": 0.35, "bande": 80, "prix": 0}}
## ce qu'une équipe sait faire : [nom, prix, salaire par jour, explication]
const EQUIPES := [["Tu vends seul", 0, 0, "Les clients viennent te voir. Rien ne se vend sans toi."], ["Deux vendeurs", 2500, 260, "Ils vendent jour et nuit. À toi d’apporter la marchandise et de ramasser la caisse."],
	["Un atelier de coupe", 9000, 520, "Ils coupent ce que tu apportes, juste assez pour que les clients restent."], ["Un chef de coin", 26000, 1100, "Si tu ne passes pas de la journée, il porte la caisse au QG et revient chargé."]]
## la nuit
const CLUBS := {"neon": {"n": "Néon", "gout": {"cocaine": 11.0, "ecstasy": 7.0}, "pur": 0.60, "prix": 1.45, "entree": 60, "contact": 1800, "part": 0.15, "videur": 0.25}, "velvet": {"n": "Le Velvet", "gout": {"cocaine": 17.0, "ecstasy": 3.0}, "pur": 0.75, "prix": 1.85, "entree": 200, "contact": 9000, "part": 0.20, "videur": 0.40}}
const TECHNO := [{"n": "Hangar 9", "lieu": "hangar", "fouille": 0.30, "gout": {"ecstasy": 95.0, "herbe": 30.0, "cocaine": 3.0, "champi": 26.0}}, {"n": "Les docks du port", "site": "port", "fouille": 0.18, "gout": {"ecstasy": 120.0, "herbe": 38.0, "cocaine": 3.0, "champi": 26.0}}, {"n": "La casse", "site": "casse", "fouille": 0.10, "gout": {"ecstasy": 75.0, "herbe": 30.0, "cocaine": 2.0, "champi": 26.0}}]
## commerces : prix (argent propre ou sale), blanchi par heure ouverte, réserve d'argent sale, bénéfice honnête par jour, ouverture, perte
const COMMERCES := {
	"c_lavage": {"n": "Lavage Express", "prix": 18000, "h": 90, "max": 4000, "gain": 1500, "de": 8, "a": 20, "frais": 0.18, "bonus": "Tes voitures sont lavées et réparées gratuitement."},
	"c_salon": {"n": "Barber 21", "prix": 32000, "h": 150, "max": 7000, "gain": 2600, "de": 10, "a": 20, "frais": 0.17, "bonus": "Un peu de tête neuve : la police t’oublie plus vite."},
	"c_comptoir": {"n": "Le Comptoir", "prix": 65000, "h": 280, "max": 15000, "gain": 5200, "de": 11, "a": 26, "frais": 0.15, "bonus": "Les rumeurs du bar : tu connais la prochaine soirée techno."},
	"c_auto": {"n": "Garage du Canal", "prix": 110000, "h": 420, "max": 26000, "gain": 8500, "de": 8, "a": 19, "frais": 0.14, "bonus": "Les voitures volées se revendent 15 % plus cher."},
	"c_mode": {"n": "Maison Roze", "prix": 190000, "h": 700, "max": 45000, "gain": 14000, "de": 10, "a": 20, "frais": 0.13, "bonus": "Un train de vie plus facile à expliquer."},
	"c_resto": {"n": "Chez Marius", "prix": 340000, "h": 1150, "max": 80000, "gain": 25000, "de": 11, "a": 25, "frais": 0.12, "bonus": "Une table pour le cartel : ils paient 8 % de plus."},
	"c_jeux": {"n": "Salle de jeux Lucky", "prix": 700000, "h": 2600, "max": 190000, "gain": 50000, "de": 14, "a": 28, "frais": 0.11, "bonus": "Beaucoup d’espèces, peu de questions."},
	"c_hotel": {"n": "Hôtel Terminus", "prix": 1600000, "h": 5200, "max": 420000, "gain": 110000, "de": 0, "a": 24, "frais": 0.09, "bonus": "Ouvert jour et nuit."},
	"c_pain": {"n": "Maison Levain", "prix": 24000, "h": 110, "max": 5000, "gain": 1900, "de": 6, "a": 20, "frais": 0.18, "bonus": "Tout le quartier te salue : tes autres entreprises gagnent un peu en réputation."},
	"c_tel": {"n": "Mobilis", "prix": 48000, "h": 200, "max": 10000, "gain": 3700, "de": 9, "a": 20, "frais": 0.16, "bonus": "Les téléphones et tablettes volés se revendent 10 % plus cher."},
	"c_demenage": {"n": "Les Bras du Canal", "prix": 75000, "h": 300, "max": 17000, "gain": 5700, "de": 7, "a": 19, "frais": 0.15, "bonus": "Des sangles et des astuces : tu portes 8 kg de plus."},
	"c_sport": {"n": "Titan Gym", "prix": 88000, "h": 340, "max": 20000, "gain": 6600, "de": 7, "a": 23, "frais": 0.15, "bonus": "Tu frappes un peu plus fort."},
	"c_relais": {"n": "Relais Valmère", "prix": 130000, "h": 480, "max": 30000, "gain": 9600, "de": 0, "a": 24, "frais": 0.14, "bonus": "Le plein est offert, ici, toute l’année."},
	"c_super": {"n": "Marché Frais", "prix": 155000, "h": 580, "max": 36000, "gain": 11400, "de": 8, "a": 22, "frais": 0.14, "bonus": "La marchandise de tes bars et de tes restos coûte 10 % de moins."},
	"c_loc": {"n": "Roule Valmère", "prix": 175000, "h": 640, "max": 40000, "gain": 12700, "de": 8, "a": 20, "frais": 0.13, "bonus": "Le week-end, tout est loué : la recette grimpe de 60 %."},
	"c_fret": {"n": "Valmère Fret", "prix": 225000, "h": 800, "max": 52000, "gain": 16200, "de": 5, "a": 23, "frais": 0.13, "bonus": "La marchandise de toutes tes entreprises coûte 8 % de moins."},
	"c_immo": {"n": "Valmère Immobilier", "prix": 265000, "h": 930, "max": 62000, "gain": 19000, "de": 9, "a": 19, "frais": 0.12, "bonus": "Les loyers de tes logements montent de 15 %."},
	"c_depot": {"n": "Logis Est", "prix": 420000, "h": 1450, "max": 105000, "gain": 30500, "de": 5, "a": 23, "frais": 0.12, "bonus": "Une réserve pleine dure un tiers de temps en plus, partout."},
	"c_auto2": {"n": "Prestige Sud", "prix": 480000, "h": 1700, "max": 125000, "gain": 35000, "de": 9, "a": 19, "frais": 0.12, "bonus": "Les voitures neuves te coûtent 8 % de moins."}}
const AMELIO := [["D’origine", 0.0, 1.0], ["Double caisse", 0.35, 1.6], ["Comptable discret", 0.8, 2.5], ["Franchise", 1.6, 4.0]]   # nom, prix en part du commerce, vitesse et réserve
## place pour la drogue à la planque, en doses
const RESERVE := [[0, 2500, "Une cave humide"], [6000, 9000, "Une cache derrière l’établi"], [38000, 32000, "Une cave aménagée"], [220000, 130000, "Un entrepôt sous le QG"]]
const JOURS := ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"]

# ───── état
func neuf() -> Dictionary:
	var po := {}; for k in POINTS: po[k] = {"a_moi": false, "equipe": 0, "stock": {}, "clients": 0.5, "caisse": 0.0, "chaud": 0.0, "bande": float(POINTS[k].bande), "passe": 0.0, "vide": 0, "taxe": false, "vendu": 0.0}
	var cl := {}; for k in CLUBS: cl[k] = {"contact": false, "rep": 0.0, "stock": {}, "caisse": 0.0, "grille": 0}
	var co := {}; for k in COMMERCES: co[k] = {"a_moi": false, "niv": 0, "sale": 0.0, "blanchi": 0.0, "gain": 0.0}
	for k in COMMERCES: co[k].merge(Societes.neuf()); co[k].erase("pret")      # « pret » n’est posé qu’à l’achat : un commerce d’une vieille partie se reconnaît à ça
	return {"v": 1, "heure": 9.0, "jour": 1, "pos": [], "propre": 0.0, "declare": 0.0, "fisc": 0.0, "luxe": 0.0, "drogue": {}, "sac": {}, "reserve": 0, "points": po, "clubs": cl, "techno": {"rep": 0.0, "der": 0, "grille": 0}, "commerces": co, "montres": {},
		"rackets": {}, "renom": 0.0, "palmares": {}, "flash": [], "garage": [], "auto": -1, "vides": {}, "casier": 0, "avocat": 0.0, "prison": null, "rep": 0.0, "cartel": 0.0, "convoi": null, "journal": [], "gilet": 100.0, "commande": "", "etoiles": 0, "dab": {}, "vu": {}, "sante": 100.0,
		"badges": 0, "fourn": {"ouvert": false, "jour": 0, "g": 0.0}, "tuyaux": [], "vip": null, "soiree": {}, "acces": {}, "chantages": {},
		"fourgon": {"sem": "", "vus": [], "libre": 1, "pris": 0}, "fonds": [], "balise": false, "sacs_planque": [], "chaleur": {}, "arrose": 0, "reperes": {}, "butin": {}, "butin_chaud": {}, "prises": [], "trouves": {}, "nature": {}, "op": null, "ops": {}, "gros": {}, "vitrine": {}, "salaries": {}, "services": {}, "caisse": Comptes.neuf(), "props": {}, "offres": {}, "livres": [], "pieces": 0, "premiere": false,
		"scenes": [], "scene": "", "feu": 0.0, "dedans": {"amis": 0, "jour": -1, "colis": 0.0}, "repas": 0.0, "encas": 0, "trousse": 0, "defis": {}, "rayons": {}, "tickets": [0, 0], "force": 0.0, "cardio": 0.0, "sport": {"jour": 0, "force": 0, "cardio": 0}, "look": "", "tournee": 0, "route": {}, "basket": [0, 0], "manifeste": 0, "cargo": [0, 0],
		"gangs": Bandes.neuf(), "rivaux": Rivaux.neuf(), "attaque": null, "alerte": null, "alertes": Alertes.neuf(), "adj": Adjoint.neuf(), "bilans": [], "biens": Immo.neuf(), "usine": Usine.neuf(), "nuits": Nuits.neuf(), "voies": {}, "fait": {}, "labo": Usine.neuf(), "qg": Usine.neuf(), "hangar": Usine.neuf(), "siege": Usine.neuf(), "palier": Palier.neuf(), "livre": {"n": 0, "doses": 0.0, "gagne": 0.0, "suite": 0, "gros": 0.0, "jour": 0, "cartel": 0.0, "cartel_j": 0}, "territoire": Territoire.neuf(), "roles": {}, "missions": {}, "coup": null, "coup_j": 0, "blason": Blason.neuf(), "domaine": Domaine.neuf(), "garages": Garages.neuf(), "histoire": Histoire.neuf(), "memoire": {}, "rencontre": null, "recents": {}, "temoin_j": 0, "fouille_j": 0, "mandat": 0, "enquete": {"x": 0.0, "notes": []}, "points_moi": [], "planque": true, "chez": "", "repos": 0.0, "frigo": 0.0}
func V() -> Dictionary:
	if not Campagne.C.get("ville") is Dictionary or Campagne.C.ville.is_empty(): Campagne.C.ville = neuf()
	elif not is_same(_ok, Campagne.C.ville): _completer(Campagne.C.ville, neuf()); _ok = Campagne.C.ville
	return Campagne.C.ville
var _ok = null
static func _completer(a: Dictionary, b: Dictionary) -> void:
	for k in b:
		if not a.has(k): a[k] = b[k]
		elif a[k] is Dictionary and b[k] is Dictionary and k in ["points", "clubs", "commerces", "techno", "biens", "usine", "labo", "qg", "hangar", "siege", "palier", "paye", "livre", "mat", "territoire", "histoire", "blason", "domaine", "garages", "nuits", "hotel", "rubis", "amen"] + POINTS.keys() + CLUBS.keys() + COMMERCES.keys() + Immo.BIENS.keys(): _completer(a[k], b[k])
func dire(t: String, x: String, g := "or") -> void:
	var v := V(); v.journal.push_front([v.jour, v.heure, t, x, g]); if v.journal.size() > 40: v.journal.resize(40)
	nouvelle.emit(t, x, g)
## le dossier que l'enquêteur monte sur le gang, de 0 à 100
func dossier(x: float, note := "") -> void:
	var e: Dictionary = V().enquete; x *= 0.6 if x > 0 and Histoire.a(1, "a") else (0.5 if x > 0 and Histoire.a(3, "a") else 1.0); e.x = clampf(e.x + x, 0.0, 100.0)
	if note: e.notes.push_front([int(V().jour), note]); if e.notes.size() > 12: e.notes.resize(12)
func jour_nom(j := -1) -> String: return JOURS[(int(V().jour if j < 0 else j) - 1) % 7]
func temps() -> float: var v := V(); return v.jour * 24.0 + v.heure
func nuit(h := -1.0) -> bool: var x: float = V().heure if h < 0 else h; return x >= 22.0 or x < 5.0

# ───── la planque : on l'achète, sauf dans la campagne du gang où elle sert de salon
const PLANQUE := 9000.0
func abri() -> bool: return V().planque or Reseau.actif()
func acheter_planque() -> bool:
	if V().planque or not payer(PLANQUE, false, "sale"): return false
	V().planque = true; dire("Le QG est à toi", "Un vrai coffre-fort, une réserve, un établi, une équipe à monter."); Campagne.garder(); return true
# ───── argent : sale dans le coffre de la planque, propre à la banque
func sale(x: float) -> float:   # renvoie ce qui est vraiment entré
	var C := Campagne.C; var n := minf(x, maxf(0, Campagne.coffre() - C.argent)) if x > 0 else x; C.argent = maxf(0, C.argent + n); if x > 0: C.gagne += n
	if x > n + 1: dire("Coffre plein", "%s n’ont pas trouvé de place au QG." % Campagne.eur(x - n), "bad")
	return n
func propre(x: float) -> void: var v := V(); v.propre = maxf(0, v.propre + x); if x > 0: v.declare += x
## payer : en propre si on peut, sinon en sale (et le fisc regarde les gros achats)
func payer(x: float, luxe := false, comment := "") -> bool:
	var v := V()
	if comment != "sale" and Comptes.a_propre() >= x: Comptes.prendre_propre(x)
	elif comment != "propre" and Comptes.a_sale() >= x:
		Comptes.prendre_sale(x)
		if luxe: v.fisc = minf(100, v.fisc + clampf(x / 9000.0, 1.0, 30.0))
	else: return false
	if luxe: v.luxe += x
	return true
func peut(x: float) -> bool: return Comptes.a_propre() >= x or Comptes.a_sale() >= x
## le train de vie : ce qu'on montre contre ce qu'on a déclaré
func excuse() -> float: return (30000.0 + V().declare) * (1.35 if V().commerces.c_mode.a_moi else 1.0)

# ───── marchandise : un lot = {g: quantité, pur: pureté de 0 à 1}
static func melanger(D: Dictionary, d: String, q: float, pur: float) -> void:
	if q <= 0: return
	var l: Dictionary = D.get(d, {"g": 0.0, "pur": pur}); l.pur = (l.g * l.pur + q * pur) / (l.g + q); l.g += q; D[d] = l
static func retirer(D: Dictionary, d: String, q: float) -> float:
	if not D.has(d): return 0.0
	var n := minf(q, D[d].g); D[d].g -= n; if D[d].g < 0.5: D.erase(d)
	return n
static func total(D: Dictionary) -> float:
	var s := 0.0
	for k in D: s += D[k].g
	return s
static func total_de(L: Dictionary) -> float: return L.values().reduce(func(a, x): return a + float(x), 0.0)      # {marchandise: doses}
func place() -> float: return maxf(0, (RESERVE[V().reserve][1] if abri() else 150) - total(V().drogue))
## couper : plus de volume, moins de pureté. k = 1,25 donne un quart de doses en plus
## celui qui a la main (spécialité trafic niveau 5) en tire un cinquième de plus sans perdre davantage en pureté
func couper(d: String, k: float, p = "") -> bool:
	var D: Dictionary = V().drogue; if not D.has(d) or D[d].pur / k < 0.15: return false
	var plus: float = D[d].g * (k - 1.0) * Progression.rendement(p); if plus > place(): return false
	D[d].g += plus; D[d].pur /= k; Progression.gain("coupe", p); Campagne.garder(); return true
func duree_coupe(p = "") -> float: return 6.0 * Progression.duree_drogue(p)   # secondes devant la table
static func qualite(p: float) -> String: return "exceptionnelle" if p > 0.88 else ("pure" if p > 0.7 else ("correcte" if p > 0.5 else ("coupée" if p > 0.32 else "très coupée")))
## prix d'une dose au détail : la pureté compte, et un client déçu paie moins
func detail(d: String, pur: float, attendu := 0.4, k := 1.0) -> float: return DROGUES[d].prix * k * (0.5 + 0.7 * pur) * (1.0 if pur >= attendu else 0.6)

# ───── points de deal
func gout(id: String, d: String) -> float:   # doses par heure, maintenant
	var P: Dictionary = POINTS[id]; var p: Dictionary = V().points[id]; var h: float = V().heure; var n := 1.35 if h > 17 or h < 2 else (0.25 if h < 9 else 0.8)
	return P.gout.get(d, 0.0) * p.clients * n * (1.0 - 0.6 * p.bande / 100.0)
func ravitailler(id: String, d: String, q: float, D: Dictionary, qui = "") -> float:   # D : le sac ou la réserve
	var p: Dictionary = V().points[id]; if not D.has(d): return 0.0
	var pur: float = D[d].pur; var n := retirer(D, d, q); melanger(p.stock, d, n, pur); if n > 0: p.vide = 0; p.passe = temps(); p.bas = false; p.par = Progression.de(qui)   # le dernier à passer donne ses qualités au coin
	return n
const RECETTE := 250.0   # en dessous, la récolte ne fait pas parler de toi
func ramasser(id: String, qui = "") -> float:
	var p: Dictionary = V().points[id]; var x: float = roundf(p.caisse); p.caisse = 0.0; p.passe = temps(); sale(x); if x >= RECETTE: Progression.gain("recette", qui)
	Campagne.garder(); return x
func tenus() -> int: return V().points.values().filter(func(p): return p.equipe > 0).size()
func points_max() -> int: return Progression.PALIERS[Progression.palier()].points
func bloque_point(id: String) -> String:   # pourquoi on ne peut pas y mettre du monde, ou ""
	var p: Dictionary = V().points[id]
	if p.equipe < 1 and not Progression.acces("equipe"): return Progression.manque("equipe")
	if p.equipe < 1 and tenus() >= points_max(): return "Ton gang ne peut tenir que %d point%s de deal pour l’instant" % [points_max(), "s" if points_max() > 1 else ""]
	return "Une autre bande tient ce coin" if p.bande > 50 else ""
func regler_coupe(id: String, x: float) -> bool:   # palier 4 : la pureté que l'atelier doit viser
	if not Progression.acces("stocks"): return false
	V().points[id].vise = clampf(x, 0.2, 0.95); Campagne.garder(); return true
func reste_heures(id: String) -> float:   # combien de temps avant la rupture
	var p: Dictionary = V().points[id]; var h := 0.0
	for d in p.stock: h = maxf(h, p.stock[d].g / maxf(0.1, gout(id, d)))
	return h
func recruter(id: String) -> bool:
	var p: Dictionary = V().points[id]; if p.equipe >= EQUIPES.size() - 1 or bloque_point(id) != "": return false
	if not payer(EQUIPES[p.equipe + 1][1], false, "sale"): return false
	p.equipe += 1; p.a_moi = true; p.passe = temps(); Campagne.garder(); return true
func ambiance(id: String) -> String:
	var p: Dictionary = V().points[id]; return "Rupture : les clients s’en vont" if p.a_moi and p.equipe > 0 and total(p.stock) < 1 else ("Les clients font la queue" if p.clients > 0.8 else ("Ça tourne" if p.clients > 0.4 else "Presque personne"))
func _point(id: String) -> void:
	var p: Dictionary = V().points[id]; p.chaud = maxf(0, p.chaud - 1.1)
	if not p.a_moi and p.bande < POINTS[id].bande: p.bande = minf(POINTS[id].bande, p.bande + 0.4)
	if p.equipe < 1: return
	var vendu := 0.0; var P: Dictionary = POINTS[id]; var qui: String = p.get("par", Progression.moi())
	if p.equipe >= 2:
		for d in p.stock:
			var l: Dictionary = p.stock[d]; var vise: float = p.get("vise", P.pur + 0.06)
			if l.pur > vise * 1.08: l.g *= 1.0 + (l.pur / vise - 1.0) * Progression.rendement(qui); l.pur = vise
	for d in p.stock.keys():
		var pur: float = p.stock[d].pur; var n := retirer(p.stock, d, gout(id, d) * randf_range(0.8, 1.2) * Territoire.clients()); if n <= 0: continue
		vendu += n * detail(d, pur, P.pur) * Progression.marge(qui); p.clients = clampf(p.clients + (0.012 if pur >= P.pur else -0.02), 0.05, 1.0); p.chaud += n * DROGUES[d].prix * 0.0017
	if vendu > 0: p.caisse += vendu * (0.62 if p.taxe else 0.78); p.vendu += vendu; p.vide = 0
	else:
		p.vide += 1; p.clients = maxf(0.05, p.clients - 0.025 * Progression.usure(qui))
		if p.vide in [3, 12]: dire(P.n, "Plus rien à vendre. Les clients commencent à aller voir ailleurs." if p.vide == 3 else "Toujours rien. Le coin se vide.", "bad")
	if vendu > 0 and Progression.acces("stocks") and not p.get("bas", false) and reste_heures(id) < 5.0: p.bas = true; dire(P.n, "Il reste moins de cinq heures de stock.", "aide")
	# la bande d'en face tente de revenir ; un coin qui tourne la repousse
	p.bande = clampf(p.bande + (0.35 if vendu <= 0 else -0.25) * (0.0 if POINTS[id].bande == 0 else 1.0), 0, 100)
	if p.bande > 85 and randf() < 0.08: p.equipe = maxi(0, p.equipe - 1); p.a_moi = p.equipe > 0; p.caisse *= 0.4; dire(P.n, "Une autre bande a chassé une partie de ton équipe.", "bad")
	if p.chaud > 70 and randf() < (p.chaud - 60) / 400.0 * Progression.risque(qui):   # un chef de coin sait en cacher une bonne moitié
		var perdu := 0.0; for d in p.stock.keys(): perdu += retirer(p.stock, d, p.stock[d].g * (0.45 if p.equipe >= 3 else 1.0))
		p.caisse *= 0.3; p.chaud = 25.0; p.clients *= 0.6; dire("Descente de police", "%s : %d doses saisies. Laisse le coin se calmer." % [P.n, int(perdu)], "bad")
	if p.caisse > 9000 + 6000 * p.equipe and p.equipe < 3 and randf() < 0.05: var vol: float = roundf(p.caisse * 0.2); p.caisse -= vol; dire(P.n, "%s ont disparu de la caisse. Passe plus souvent." % Campagne.eur(vol), "bad")
	if Progression.acces("livraison_auto") and temps() - p.passe > 24.0 and (p.caisse > 0 or p.equipe >= 3): _livraison(id)
## palier 3 : si personne ne passe de la journée, un homme porte la caisse à la planque, avec un petit risque. Un chef de coin revient en plus chargé.
func _livraison(id: String) -> void:
	var p: Dictionary = V().points[id]; p.passe = temps(); var risque = 0.03 + p.chaud * 0.0008 + p.bande * 0.0006
	risque *= Progression.convoi(p.get("par", ""))
	if randf() < risque: var x: float = p.caisse; p.caisse = 0.0; dire("Convoi intercepté", "%s : la caisse de %s n’est jamais arrivée." % [POINTS[id].n, Campagne.eur(x)], "bad"); return
	var c: float = roundf(p.caisse); p.caisse = 0.0; sale(c); var R: Dictionary = V().drogue; var pris := 0.0
	if p.equipe >= 3: for d in POINTS[id].gout: if R.has(d): pris += ravitailler(id, d, minf(R[d].g, POINTS[id].gout[d] * 20.0), R)
	dire("Livraison", "%s : %s rentrés au QG, %d doses reparties." % [POINTS[id].n, Campagne.eur(c), int(pris)], "or" if pris > 0 else "aide")
## vendre soi-même à un client : {ok, prix, n, mot, balance}
func vente(d: String, D: Dictionary, attendu: float, k := 1.0, gros := 1, qui = "", ou := "detail") -> Dictionary:   # ou : detail, livraison, club, techno
	if not D.has(d): return {"ok": false, "mot": "Tu n’as pas ça sur toi."}
	var pur: float = D[d].pur; var n := retirer(D, d, float(gros)); var x := roundf(n * detail(d, pur, attendu, k) * Progression.marge(qui) * (Progression.livreur(qui) if ou == "livraison" else (Territoire.boites() if ou == "club" else 1.0))); Progression.gain(ou, qui, clampf(0.3 + pur - attendu + n / 60.0, 0, 1)); stat("ventes", x, qui); V().rep = clampf(V().rep + (0.12 if pur >= attendu else -0.25), 0, 100); sale(x)
	return {"ok": true, "n": n, "prix": x, "mot": "Toujours aussi bon chez toi." if pur >= attendu + 0.15 else ("Ça ira." if pur >= attendu else "C’est coupé à mort, ton truc…"), "embrouille": pur < attendu * 0.7 and randf() < 0.35, "balance": randf() < (0.05 + 0.02 * V().casier) * Progression.risque(qui)}

# ───── la nuit : clubs et soirées techno
func club_ouvert() -> bool: var h: float = V().heure; return h >= 23.0 or h < 5.0
func techno() -> Dictionary:   # la soirée de la semaine : vendredi et samedi, jamais deux fois de suite au même endroit
	var v := V(); var j: int = int(v.jour) - (1 if v.heure < 7.0 else 0); var q = TECHNO[(j / 7 * 2 + (1 if (j - 1) % 7 == 5 else 0)) % TECHNO.size()]; var bon := (j - 1) % 7 in [4, 5]; return {"T": q, "ce_soir": bon, "ouvert": bon and (v.heure >= 23.0 or v.heure < 7.0)}
func gout_nuit(q: Dictionary, d: String, rep: float) -> float: var h: float = V().heure; var r := 1.4 if h >= 1.0 and h < 4.0 else 0.8; return q.gout.get(d, 0.0) * r * (0.35 + rep / 100.0)
func contact(id: String) -> bool:
	if V().clubs[id].contact or not Progression.acces("club") or not payer(CLUBS[id].contact, false, "sale"): return false
	V().clubs[id].contact = true; Campagne.garder(); return true
func _club(id: String) -> void:   # le barman de confiance vend pour toi quand le club est ouvert
	var c: Dictionary = V().clubs[id]; c.grille = maxi(0, c.grille - 1); if not c.contact or not club_ouvert() or c.grille > 0: return
	var vendu := 0.0
	for d in c.stock.keys(): var pur: float = c.stock[d].pur; var n := retirer(c.stock, d, gout_nuit(CLUBS[id], d, c.rep)); vendu += n * detail(d, pur, CLUBS[id].pur, CLUBS[id].prix); c.rep = clampf(c.rep + (1.2 if pur >= CLUBS[id].pur else -2.5), 0, 100)
	c.caisse += vendu * (1.0 - CLUBS[id].part); if vendu > 0 and randf() < 0.02: c.grille = 48; c.stock = {}; dire(CLUBS[id].n, "Les videurs ont trouvé la réserve. Personne ne te connaît pendant deux jours.", "bad")

# ───── commerces et blanchiment
func ouvert(id: String) -> bool: var c: Dictionary = COMMERCES[id]; var h: float = V().heure; return h >= c.de and h < c.a or c.a > 24 and h < c.a - 24
func vitesse(id: String) -> float: return COMMERCES[id].h * Progression.blanchir() * AMELIO[V().commerces[id].niv][2] * (1.5 if Progression.acces("blanchir_max") else 1.0)
func benefice(id: String) -> float: return Societes.prevu(id) if V().commerces[id].a_moi else float(COMMERCES[id].gain)   # ce qu’il gagne honnêtement en une journée, tel qu’il tourne
func plafond(id: String) -> float: return COMMERCES[id].max * AMELIO[V().commerces[id].niv][2] * (1.5 if Progression.acces("blanchir_max") else 1.0)
func a_moi() -> int: return V().commerces.values().filter(func(c): return c.a_moi).size()
func bloque_blanchir() -> String: return "" if Progression.acces("blanchir") else Progression.manque("blanchir")      # acheter une entreprise ne demande que de l’argent ; y passer de l’argent sale, un gang qui tient la route
func acheter_commerce(id: String) -> bool: return Societes.acheter(id)
func prix_amelio(id: String) -> float: var n: int = V().commerces[id].niv; return roundf(COMMERCES[id].prix * AMELIO[n + 1][1]) if n + 1 < AMELIO.size() else -1.0
func ameliorer_commerce(id: String) -> bool:
	var p := prix_amelio(id); if p < 0 or not payer(p, true): return false
	V().commerces[id].niv += 1; V().commerces[id].mis = float(V().commerces[id].get("mis", 0.0)) + p; Campagne.garder(); return true
func deposer(id: String, x: float) -> float:
	if bloque_blanchir(): return 0.0
	var c: Dictionary = V().commerces[id]; var n := floorf(minf(minf(x, Campagne.C.argent), plafond(id) - c.sale)); if n <= 0: return 0.0
	Campagne.C.argent -= n; c.sale += n; Campagne.garder(); return n
func _commerce(id: String) -> void:
	var c: Dictionary = V().commerces[id]; var C: Dictionary = COMMERCES[id]; if not c.a_moi or not ouvert(id): return
	Societes.heure(id); if c.sale <= 0: return
	var n := minf(c.sale, vitesse(id)); c.sale -= n; var net = n * (1.0 - C.frais); c.blanchi += net; propre(net)
	V().fisc = minf(100, V().fisc + n / 60000.0); c.cycle = c.get("cycle", 0.0) + n
	if c.cycle >= plafond(id) * 0.5: c.cycle = 0.0; Progression.gain("blanchiment"); dire(C.n, "Un cycle de blanchiment terminé : tout est propre.")   # un cycle : une demi-réserve passée à la caisse
func _fisc() -> void:   # chaque matin : ce que tu montres, ce que tu déclares
	var v := V(); var trop: float = v.luxe / excuse(); v.fisc = clampf(v.fisc + (clampf((trop - 1.0) * 9.0, 0, 14) if trop > 1.0 else -6.0), 0, 100)
	if v.fisc > 60 and randf() < (v.fisc - 50) / 160.0: var a := roundf(minf(v.propre * 0.22, 400000)); v.propre -= a; v.fisc = 25.0; dire("Contrôle fiscal", "Ton train de vie ne colle pas avec tes revenus : %s d’amende. Blanchis plus, ou montre moins." % Campagne.eur(a), "bad")
	elif v.fisc > 60: dire("Un inspecteur pose des questions", "Trop de belles choses, pas assez de revenus déclarés.", "bad")

# ───── coups sales : racket et accès volés
func pression(nom: String, force: float) -> Dictionary:   # un gérant : il cède, il refuse, ou il appelle
	var R: Dictionary = V().rackets; var r: Dictionary = R.get(nom, {"pct": 0, "peur": 0.0, "du": 0.0, "jour": 0, "flics": 0.0})
	if r.jour == V().jour: return {"ok": false, "mot": "Pas deux fois le même jour. Il est déjà blanc comme un linge.", "police": false}
	r.jour = V().jour; r.peur = clampf(r.peur + 18.0 + force * 22.0, 0, 100); r.flics += 9.0 + force * 7.0; R[nom] = r; var ok: bool = randf() < 0.3 + r.peur / 140.0
	if ok: r.pct = mini(20, r.pct + 5); Campagne.garder(); return {"ok": true, "mot": "D’accord… %d %% de la recette, chaque jour. Mais plus de casse, hein ?" % r.pct, "police": false}
	Campagne.garder(); return {"ok": false, "mot": "Sortez de chez moi !" if r.flics < 40 else "La police est déjà en route, espèce de voyou !", "police": randf() < r.flics / 90.0}
func rente(nom: String) -> float: return 1300.0 * V().rackets[nom].pct / 20.0 * (0.6 + 0.4 * absf(sin(hash(nom))))
func _rackets() -> void:
	var t := 0.0
	for n in V().rackets.keys():
		var r: Dictionary = V().rackets[n]; r.flics = maxf(0, r.flics - 3.0); r.peur = maxf(0, r.peur - 5.0); if r.pct <= 0 or Bandes.proteger(n): continue
		if r.peur < 12 and randf() < 0.3: r.pct = 0; dire(n, "Le gérant ne paie plus. Il a repris courage, ou trouvé des amis.", "bad"); continue
		if randf() < r.flics / 700.0: r.pct = 0; V().casier += 1; dire(n, "Le gérant a porté plainte. Les paiements s’arrêtent.", "bad"); continue
		t += rente(n)
	if t > 0: sale(roundf(t)); dire("Les enveloppes", "%s ramassés chez les commerçants." % Campagne.eur(t))

# ───── le cartel : la vente en gros
const CARTEL_JOUR := [25000.0, 25000.0, 65000.0, 80000.0, 120000.0]      # ce que le cartel achète au plus en un jour, selon le palier du QG ; sa confiance l'augmente
func bonus_cartel() -> float: return (1.08 if V().commerces.c_resto.a_moi else 1.0) * (1.0 + V().cartel / 400.0)
func offre_cartel(d: String, q: float) -> float: var l: Dictionary = V().drogue.get(d, {"pur": 0.0}); return roundf(q * DROGUES[d].gros * (0.35 + 0.95 * l.pur) * bonus_cartel())
func cartel_reste() -> float: var l: Dictionary = V().livre; return maxf(0.0, CARTEL_JOUR[Palier.niv()] * bonus_cartel() - (float(l.cartel) if int(l.cartel_j) == int(V().jour) else 0.0))
## combien de doses il prend encore aujourd'hui
func cartel_prend(d: String) -> float: return floorf(cartel_reste() / maxf(0.01, offre_cartel(d, 1000.0) / 1000.0))
func _cartel_compte(x: float) -> void: var l: Dictionary = V().livre; l.cartel = maxf(0.0, (float(l.cartel) if int(l.cartel_j) == int(V().jour) else 0.0) + x); l.cartel_j = int(V().jour)
## la marchandise rentre au QG : ce qui n'a pas été vendu ne compte pas
func rendre_convoi() -> void:
	if V().convoi == null: return
	var c: Dictionary = V().convoi; melanger(V().drogue, c.d, c.g, c.pur); V().convoi = null; if int(c.get("jour", -1)) == int(V().jour): _cartel_compte(-float(c.prix))
func charger_convoi(d: String, q: float) -> bool:
	var v := V(); if v.convoi != null or not v.drogue.has(d) or v.drogue[d].g < q or q > cartel_prend(d): return false
	var x := offre_cartel(d, q); _cartel_compte(x); var pur: float = v.drogue[d].pur; retirer(v.drogue, d, q); v.convoi = {"jour": int(v.jour), "d": d, "g": q, "pur": pur, "prix": x, "embuscade": randf() < clampf(0.22 + x / 400000.0 - v.cartel / 300.0, 0.1, 0.6) * Progression.convoi()}; Campagne.garder(); return true
func finir_convoi(ok: bool) -> float:
	var v := V(); if v.convoi == null: return 0.0
	var x: float = v.convoi.prix; v.convoi = null; v.cartel = clampf(v.cartel + (6.0 if ok else -8.0), 0, 100); if ok: sale(x); Progression.gain("cartel", "", clampf(x / 60000.0, 0, 1))
	Campagne.garder(); return x if ok else 0.0


# ───── justice : amende volontairement légère, petite saisie, jamais tout
func amende(etoiles: int) -> float: return roundf(clampf(Campagne.C.argent * 0.03, 0, 6000) + 120.0 + 90.0 * etoiles + 40.0 * mini(10, V().casier))
func peine(etoiles: int) -> int: return clampi(2 + etoiles * 2 + V().casier / 2, 3, 14)   # en jours
func saisir(qui = "") -> Dictionary:   # ce qu'on a sur soi : la drogue part, un peu d'argent aussi, on garde de quoi repartir
	var v := V(); var g := total(v.sac); v.sac = {}; v.fonds = []; var x := roundf(clampf((Campagne.C.argent - 400.0) * 0.06, 0, 15000)); Campagne.C.argent -= x; v.casier += 1; dossier(3.0, "Une arrestation"); return {"doses": g, "argent": x}
func honoraires() -> float: var p = V().prison; return roundf((250.0 + 160.0 * (p.reste if p else 3) + 60.0 * V().casier) * (1.0 + clampf(Campagne.C.gagne / 400000.0, 0, 9)) * (0.8 if Progression.acces("avocat") else 1.0) * Progression.avocat())

# ───── contrats VIP : une livraison de nuit, à forte marge (palier 5)
const VIP := ["Un joueur de football", "Un animateur de télé", "Une héritière", "Un ministre, dit-on", "Un DJ en tournée", "Un acteur"]
func _vip() -> void:
	var v := V(); if v.vip != null and temps() > v.vip.fin: v.vip = null; dire("Contrat VIP", "Trop tard. Il a appelé quelqu’un d’autre.", "bad")
	if v.vip == null and Progression.acces("vip") and v.heure >= 21.0 and v.heure < 22.0: var d: String = ["cocaine", "cocaine", "ecstasy"][randi() % 3]; var g := float(randi_range(40, 120)); v.vip = {"qui": VIP[randi() % VIP.size()], "d": d, "g": g, "pur": randf_range(0.72, 0.86), "prix": roundf(g * DROGUES[d].prix * 2.4), "ou": ["hauts", "affaires"][randi() % 2], "fin": temps() + 7.0}; dire("Contrat VIP", "%s veut %d %s avant cinq heures. %s, et pas un mot." % [v.vip.qui, int(g), DROGUES[d].u, Campagne.eur(v.vip.prix)], "or")
func livrer_vip(D: Dictionary, qui = "") -> Dictionary:
	var c = V().vip; if c == null: return {"ok": false, "mot": "Personne ne t’attend."}
	if not D.has(c.d) or D[c.d].g < c.g: return {"ok": false, "mot": "Il en manque. Il en voulait %d." % int(c.g)}
	if D[c.d].pur < c.pur: return {"ok": false, "mot": "Ce n’est pas assez pur pour lui."}
	retirer(D, c.d, c.g); V().vip = null; var x := roundf(c.prix * Progression.marge(qui)); sale(x); stat("ventes", x, qui); Progression.gain("vip", qui); Campagne.garder(); return {"ok": true, "prix": x, "mot": "On m’avait dit que tu étais sérieux."}

# ───── les passerelles : ce qu'on fait ici sert là-bas
func badge() -> void: V().badges = mini(3, V().badges + 1); dire("Un badge et un code griffonné", "Au prochain braquage, l’alarme mettra plus longtemps à partir.")   # trouvé en cambriolant
func contact_club() -> void: if not V().fourn.ouvert: V().fourn.ouvert = true; dire("Un nouveau contact", "Le patron du club connaît quelqu’un : de la cocaïne pure, moitié prix, 150 g par jour.")
const FOURN := [150.0, 30.0, 0.9]   # par jour, prix du gramme, pureté
func fourn_reste() -> float: var f: Dictionary = V().fourn; return 0.0 if not f.ouvert else (FOURN[0] if f.jour != V().jour else FOURN[0] - f.g)
func acheter_fourn(q: float) -> bool:
	q = minf(q, minf(fourn_reste(), place())); if q < 1 or not payer(q * FOURN[1], false, "sale"): return false
	var f: Dictionary = V().fourn; if f.jour != V().jour: f.jour = V().jour; f.g = 0.0
	f.g += q; melanger(V().drogue, "cocaine", q, FOURN[2]); Campagne.garder(); return true
## le semi-grossiste du quartier : de quoi commencer, cher et moyen, en petite quantité chaque jour
const NADIR := {"herbe": 200.0, "ecstasy": 80.0, "cocaine": 15.0}
func prix_nadir(d: String) -> float: return DROGUES[d].prix * (0.495 if Conseils.dans("drogue") else 0.55)
func reste_nadir(d: String) -> float: var n: Dictionary = V().get_or_add("nadir", {"jour": 0}); return NADIR[d] if n.jour != V().jour else NADIR[d] - n.get(d, 0.0)
func acheter_nadir(d: String, q: float, D: Dictionary) -> bool:
	q = minf(q, reste_nadir(d)); if q < 1 or not payer(roundf(q * prix_nadir(d)), false, "sale"): return false
	var n: Dictionary = V().nadir; if n.jour != V().jour: V().nadir = {"jour": V().jour}; n = V().nadir
	n[d] = n.get(d, 0.0) + q; melanger(D, d, q, 0.52); Campagne.garder(); return true
## un codétenu content parle : une adresse riche, un acheteur, ou un coin à prendre
const TUYAUX := {"villa": "« La villa des Hauts, volet gauche. Ils sont au ski. »", "acheteur": "« Dis que tu viens de ma part : on te reprendra tes bijoux 10 % plus cher. »", "coin": "« La bande du Canal se dispute. C’est le moment d’y aller. »"}
func tuyau(qui: String) -> String:
	var L := TUYAUX.keys().filter(func(k): return not k in V().tuyaux); if L.is_empty(): return ""
	var k: String = L[randi() % L.size()]; V().tuyaux.append(k); if k == "coin": V().points.canal.bande = minf(V().points.canal.bande, 35.0)
	dire("Un bon plan de %s" % qui, TUYAUX[k]); return k

# ───── la soirée : briefing, sommeil, statistiques pour rire
func stat(k: String, x: float, p = "") -> void:
	if Reseau.role == "invite":
		if not Reseau._sim(): Reseau.gang.compte.rpc_id(1, k, x)
		return
	var q := Progression.de(p); var S: Dictionary = V().soiree; if not S.has(q): S[q] = {"n": p.n if p is Dictionary and p.has("n") else Progression.fiche(q).get("n", Reglages.pseudo() if q == Progression.moi() else q)}
	S[q][k] = maxf(S[q].get(k, 0.0), x) if k == "choc" else S[q].get(k, 0.0) + x
func briefing() -> Dictionary:   # {tourne: [], manque: [], chaud: [], ce_soir: []}
	var v := V(); var r := {"tourne": [], "manque": [], "chaud": [], "ce_soir": []}
	for k in POINTS:
		var p: Dictionary = v.points[k]; var n: String = POINTS[k].n; if p.equipe < 1: continue
		if total(p.stock) < 1: r.manque.append("%s est en rupture" % n)
		elif reste_heures(k) < 8.0: r.manque.append("%s : moins de %d h de stock" % [n, ceili(reste_heures(k))])
		else: r.tourne.append("%s vend sans toi" % n)
		if p.caisse >= RECETTE: r.ce_soir.append("Ramasser %s : %s" % [n, Campagne.eur(p.caisse)])
		if p.chaud > 45: r.chaud.append("%s attire la police" % n)
		if p.bande > 60: r.chaud.append("%s : une autre bande tourne autour" % n)
	for k in Societes.a_moi():
		var S: Array = Societes.soucis(k); if S: r.manque.append("%s : %s" % [COMMERCES[k].n, (S[0] as String).to_lower()])
		else: r.tourne.append("%s gagne %s par jour" % [COMMERCES[k].n, Campagne.eur(Societes.prevu(k))])
	Immo.resume(r); Bandes.resume(r); Rivaux.resume(r); Acces.resume(r); Usine.resume(r); Nuits.resume(r); Territoire.resume(r); Roles.resume(r); Histoire.resume(r); Alertes.resume(r); Adjoint.resume(r)
	for d in DROGUES: if v.drogue.has(d): r.tourne.append("Au QG : %d %s de %s, %s" % [int(v.drogue[d].g), DROGUES[d].u, DROGUES[d].n.to_lower(), qualite(v.drogue[d].pur)])
	if v.drogue.is_empty() and tenus() > 0: r.manque.append("Plus rien en réserve au QG")
	for q in v.chaleur: if degre(q): r.chaud.append("%s : quartier %s" % [q, degre(q)])
	if v.fisc > 45: r.chaud.append("Le fisc s’intéresse à toi (%d sur 100)" % int(v.fisc))
	if Campagne.C.argent > Campagne.coffre() * 0.9: r.chaud.append("Le coffre-fort est presque plein")
	if Progression.acces("club") and v.drogue.has("cocaine"): r.ce_soir.append("Livrer un club, à partir de 23 h")
	if Progression.acces("techno") and techno().ce_soir: r.ce_soir.append("Soirée techno : %s" % techno().T.n)
	if v.vip != null: r.ce_soir.append("Contrat VIP : %s" % Campagne.eur(v.vip.prix))
	if v.badges > 0: r.ce_soir.append("Un badge volé : l’alarme du prochain braquage sera retardée")
	if r.ce_soir.is_empty(): r.ce_soir.append("Braquer un petit commerce" if Campagne.rang() < 1 else "Aller chercher de la marchandise")
	return r
## dormir jusqu'au soir ou jusqu'au matin : le temps passe pour de vrai, les coins vendent, les commerces blanchissent
func prochain() -> Array: var h: float = V().heure; return [21.0, "ce soir, 21 h"] if h >= 6.0 and h < 20.0 else [8.0, "demain matin, 8 h"]
func dormir() -> float: var h: float = V().heure; var d := fposmod(prochain()[0] - h, 24.0); avancer(d, true); Campagne.garder(); return d
const PRIX_RIRE := [["ventes", "Meilleur dealer", "%s vendus", true], ["prison", "Abonné à la prison", "%d jours", false], ["choc", "Plus gros carton au volant", "%d km/h dans le mur", false], ["semees", "Roi de la fuite", "%d poursuites semées", false], ["volees", "Voleur de voitures", "%d voitures", false], ["maisons", "Fléau des serrures", "%d cambriolages", false], ["butin", "Plus gros sac", "%s de butin", true], ["terre", "Le plus souvent par terre", "%d fois", false]]
func debrief() -> Array:   # [titre, joueur, texte] ; on ne garde que ce qui s'est passé
	var r := []; var S: Dictionary = V().soiree
	for q in PRIX_RIRE:
		var b := ""; for k in S: if S[k].get(q[0], 0.0) > (S[b].get(q[0], 0.0) if b else 0.0): b = k
		if b: var x: float = S[b][q[0]]; r.append([q[1], S[b].n, q[2] % (Campagne.eur(x) if q[3] else int(x))])
	return r

# ───── la chaleur : à force de coups au même endroit, la police s'y installe. De 0 à 100 par quartier, elle retombe d'environ 30 par jour.
const REFROIDIT := 1.25        # par heure
const DEGRES := [[25.0, "surveillé"], [50.0, "sous tension"], [75.0, "bouclé par la police"]]
func chaleur(q: String) -> float: return float(V().chaleur.get(q, 0.0))
func chauffer(q: String, x: float) -> void:
	if q in ["", "La campagne", "Le fleuve"]: return
	var a := chaleur(q); var b := clampf(a + x, 0, 100); V().chaleur[q] = b
	var n := ""; for d in DEGRES: if a < d[0] and b >= d[0]: n = d[1]
	if n: dire(q, "Quartier %s. Va faire tes coups ailleurs quelques jours." % n, "bad")
func degre(q: String) -> String:
	var r := ""; for d in DEGRES: if chaleur(q) >= d[0]: r = d[1]
	return r
func prix_silence(q: String) -> float: return roundf((400.0 + chaleur(q) * 25.0) * (1.0 + 0.6 * Progression.palier()) * Histoire.silence() / 50.0) * 50.0
func acheter_silence(q: String) -> bool:   # le commissaire regarde ailleurs : une fois par jour
	if V().arrose == V().jour or not payer(prix_silence(q), false, "sale"): return false
	V().arrose = V().jour; V().chaleur[q] = maxf(0, chaleur(q) - 40.0); return true

# ───── l'horloge
func heure() -> void:
	for k in POINTS: _point(k)
	Bandes.heure(); Rivaux.heure(); Usine.heure(); Nuits.heure(); Territoire.heure(); Roles.heure(); Histoire.heure(); Delegue.heure(); Adjoint.heure(); Alertes.heure()
	for k in CLUBS: _club(k)
	for k in COMMERCES: _commerce(k)
	_vip(); var h: Dictionary = V().chaleur
	for q in h.keys():
		h[q] = float(h[q]) - REFROIDIT; if h[q] <= 0: h.erase(q)
func matin() -> void:
	_fisc(); _rackets(); Acces.matin(); Immo.matin(); Usine.matin(); Palier.matin(); Tournee.matin(); Nuits.matin(); Territoire.matin(); Histoire.matin(); Domaine.matin(); Antenne.matin(); Societes.matin(); Delegue.matin(); Alertes.matin(); Tableau.matin(); var v := V(); var s := 0.0
	for k in POINTS: s += EQUIPES[v.points[k].equipe][2]
	s = roundf(s * Territoire.salaires() * Domaine.salaires())
	if s > 0 and not Comptes.payer_gens(s):
		dire("Salaires", "Tu n’as pas pu payer tout le monde. Des hommes sont partis.", "bad")
		for k in POINTS: if v.points[k].equipe > 0: v.points[k].equipe -= 1; v.points[k].clients *= 0.8
	v.casier = maxi(0, v.casier - (1 if v.jour % 3 == 0 else 0)); v.commande = ["golf", "mini", "208", "e46", "duster", "evoque", "model3", "mustang", "911", "classeg", "gtr"][randi() % (5 + mini(6, Campagne.rang() * 2))]
	if techno().ce_soir and v.commerces.c_comptoir.a_moi: dire("Ce soir", "Soirée techno : %s, à partir de 23 h." % techno().T.n, "aide")
	Campagne.garder()
## fait passer le temps, heure par heure ; renvoie vrai si la journée a changé
var tourne := false     # le temps est en train de passer : les nouvelles concernent tout le gang
func avancer(dh: float, ensemble := false) -> bool:   # à plusieurs, personne ne fait sauter le temps tout seul
	if Reseau.role == "invite" or dh > 0.1 and Reseau.a_plusieurs() and not ensemble: return false
	var v := V(); var a: float = v.heure; var b := a + dh; var n := int(floorf(b)) - int(floorf(a)); var change := false; tourne = true
	for i in n:
		v.heure = fposmod(floorf(a) + i + 1.0, 24.0)
		if v.heure == 0.0: v.jour += 1; change = true
		if v.heure == 7.0: matin()
		heure()
	tourne = false; v.heure = fposmod(b, 24.0); return change
