class_name Acces
## Ce qu'on vole dans les bureaux et à quoi ça sert ailleurs. Que des règles : l'étage est dans Locaux, la visite dans Bureaux.
## État dans Empire.V().acces (ce qu'on a en poche, commun au gang) et .chantages (qui paie pour qu'on se taise).
const MAX := 5
const SORTES := {
	"codes": {"n": "Codes d’alarme", "un": "un code d’alarme", "d": "Un code éteint d’un coup l’alarme d’une maison ou d’un bureau, devant le boîtier."},
	"dossiers": {"n": "Dossiers gênants", "un": "un dossier gênant", "d": "Quelqu’un paiera chaque semaine pour que ça ne sorte pas."},
	"comptes": {"n": "Accès aux comptes", "un": "un accès aux comptes", "d": "De quoi arranger tes déclarations : le fisc te laisse tranquille."},
	"freq": {"n": "Fréquences de la police", "un": "les fréquences de la police", "d": "Tu l’écoutes toute une journée : elle perd ta trace bien plus vite."}}
## les quatre sociétés. « vol » : ce que donne la salle fermée ; « ecran » : ce qu'on voit sur ses écrans
const BOITES := {
	"vigie": {"n": "Vigie Télésurveillance", "d": "Ils gardent les alarmes de toute la ville. Leurs codes ouvrent bien des portes.", "vol": "codes", "nb": 3, "salle": "Salle de contrôle", "coul": "123a42", "ecran": 5, "riche": 1, "patron": "Bertrand Vigier, patron de Vigie"},
	"lormeau": {"n": "Cabinet Lormeau", "d": "Des comptables. Ils savent qui cache quoi, et ils gardent tout.", "vol": "comptes", "nb": 1, "salle": "Archives", "coul": "1f4a34", "ecran": 0, "riche": 1, "patron": "Hélène Lormeau, comptable des notables"},
	"valcom": {"n": "Valcom Réseaux", "d": "Les relais radio de Valmère passent par chez eux, ceux de la police aussi.", "vol": "freq", "nb": 1, "salle": "Salle des relais", "coul": "1d3570", "ecran": 6, "riche": 1, "patron": "Karim Delcourt, directeur de Valcom"},
	"credit": {"n": "Crédit Valmère", "d": "Le siège de la banque. Les plans des agences y dorment, avec un beau coffre.", "vol": "plans", "nb": 1, "salle": "Service sécurité", "coul": "6a1822", "ecran": 7, "riche": 2, "patron": "Édouard de Brissac, banquier"}}
const OUVRE := 8.0
const FERME := 19.0
const FUITE := 0.55            # avec les fréquences : le temps qu'il faut à la police pour lâcher
const PERIODE := 7             # un maître chanteur passe une fois par semaine

static func V() -> Dictionary: return Empire.V()
static func ouvert(h := -1.0) -> bool: var x: float = V().heure if h < 0 else h; return x >= OUVRE and x < FERME
static func nb(k: String) -> int: return int(V().acces.get(k, 0))
static func de(o: Dictionary) -> Dictionary: return BOITES.get(o.get("boite", ""), {})
static func gagner(k: String, n := 1) -> void:
	if k == "plans": Empire.badge(); return   # les plans d'une banque : ils servent au prochain braquage, comme un badge
	V().acces[k] = mini(MAX, nb(k) + n); Empire.dire(SORTES[k].n, SORTES[k].d); Campagne.garder()
static func user(k: String) -> bool:
	if nb(k) < 1: return false
	V().acces[k] = nb(k) - 1; Campagne.garder(); return true

# ───── les fréquences et les comptes
static func ecoute() -> bool: return Empire.temps() < float(V().acces.get("fin", 0.0))
static func fuite() -> float: return FUITE if ecoute() else 1.0
static func ecouter() -> bool:
	if ecoute() or not user("freq"): return false
	V().acces.fin = Empire.temps() + 24.0; Campagne.garder(); return true
static func arranger() -> bool:
	if V().fisc < 5 or not user("comptes"): return false
	V().fisc = maxf(0.0, V().fisc - 45.0); Campagne.garder(); return true

# ───── le chantage : une enveloppe tout de suite, puis une par semaine, et un jour il en a assez
static func cibles() -> Array: return BOITES.keys().filter(func(k): return not V().chantages.has(k))
static func prix(k: String) -> float: return roundf((1400.0 + 1500.0 * BOITES[k].riche) * (1.0 + 0.35 * Progression.palier()) / 50.0) * 50.0
static func chanter(k: String) -> bool:
	if V().chantages.has(k) or not user("dossiers"): return false
	V().chantages[k] = {"x": prix(k), "jour": int(V().jour) + PERIODE, "fois": 1, "ras": 0.0}; Empire.sale(prix(k)); Campagne.garder(); return true
static func risque(k: String) -> float: var c: Dictionary = V().chantages[k]; return clampf(0.06 + 0.09 * c.fois + float(c.ras) / 100.0, 0.0, 0.9)
static func humeur(k: String) -> String: var r := risque(k); return "Il a peur" if r < 0.25 else ("Il s’énerve" if r < 0.5 else "Il prépare quelque chose")
static func hausser(k: String) -> void:   # demander plus : il paie, mais il encaisse mal
	var c: Dictionary = V().chantages[k]; c.x = roundf(c.x * 1.5 / 50.0) * 50.0; c.ras = float(c.ras) + 22.0; Campagne.garder()
static func lacher(k: String) -> void: V().chantages.erase(k); Campagne.garder()
static func matin() -> void:
	for k in V().chantages.keys():
		var c: Dictionary = V().chantages[k]; if V().jour < int(c.jour): continue
		if randf() < risque(k): _represailles(k); continue
		c.jour = int(V().jour) + PERIODE; c.fois = int(c.fois) + 1; Empire.sale(c.x); Empire.dire("Une enveloppe", "%s a payé : %s." % [BOITES[k].patron.get_slice(",", 0), Campagne.eur(c.x)])
static func _represailles(k: String) -> void:   # il porte plainte, ou il paie une bande pour te trouver
	V().chantages.erase(k); var n: String = BOITES[k].patron.get_slice(",", 0)
	if randf() < 0.5: V().casier += 1; Empire.chauffer("Centre d’affaires", 25.0); Empire.dire(n, "Il a tout raconté à la police. Les paiements s’arrêtent.", "bad"); return
	var g: String = Bandes.GANGS.keys().pick_random(); Bandes.hair(g, 50.0); Empire.dire(n, "Il a payé « %s » pour te retrouver. Méfie-toi." % Bandes.GANGS[g].n, "bad")
static func resume(r: Dictionary) -> void:   # pour le point du jour de Pixel
	for k in V().chantages: var c: Dictionary = V().chantages[k]; if int(c.jour) - int(V().jour) <= 1: r.ce_soir.append("%s doit te payer %s" % [BOITES[k].patron.get_slice(",", 0), Campagne.eur(c.x)])
	if ecoute(): r.tourne.append("Tu écoutes la police : elle te perd plus vite")
	if nb("dossiers") and cibles(): r.ce_soir.append("Un dossier gênant à monnayer, dans « Accès volés »")

# ───── le jour, une bonne tenue change tout : part de méfiance qu'il reste
static func couverture(nuit: bool) -> float:
	var t: String = Campagne.C.tenue; if t == "vigiles": return 0.3
	if nuit: return 1.0
	return {"costume": 0.3, "livreurs": 0.35, "chantier": 0.45, "combi": 0.6, "secours": 0.5, "pompiers": 0.45, "rue": 1.0}.get(t, 1.25)
