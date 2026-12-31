class_name Immo extends RefCounted
## L'immobilier du gang : acheter (comptant ou à crédit), choisir à quoi sert chaque logement, garder les voisins calmes.
## Rien ici ne se voit : l'intérieur est dans Logis, les pages dans MenuVille. L'état est dans Campagne.C.ville.biens, commun à tout le gang.
## Aucun niveau demandé pour acheter : l'argent seul décide.
const BIENS := {   # ilot et genre : le bâtiment ; doses, kg, cash : ce qu'on peut y cacher ; vois : les voisins (1 = normal)
	"b_studio": {"n": "Studio des Halles", "d": "Une pièce, un lit, une plaque. Les murs sont fins et tout le monde s’en fiche.", "prix": 14000, "loyer": 90, "ilot": [11, 7], "genre": "appart", "doses": 600, "kg": 40, "cash": 15000, "vois": 0.8, "gardien": false},
	"b_deux": {"n": "Deux-pièces du Canal", "d": "Une vraie chambre, une cuisine, et madame Pinto dans la loge du rez-de-chaussée.", "prix": 42000, "loyer": 260, "ilot": [12, 12], "genre": "appart", "doses": 1500, "kg": 80, "cash": 40000, "vois": 1.0, "gardien": true},
	"b_loft": {"n": "Loft des Entrepôts", "d": "Un ancien atelier en brique, loin de tout. Personne pour se plaindre du bruit.", "prix": 95000, "loyer": 520, "ilot": [6, 13], "genre": "entrepot", "doses": 6000, "kg": 250, "cash": 120000, "vois": 0.35, "gardien": false},
	"b_bourg": {"n": "Appartement Montclar", "d": "Moulures, parquet, cheminée. Des voisins qui regardent par le judas.", "prix": 240000, "loyer": 1250, "ilot": [16, 8], "genre": "appart", "doses": 3000, "kg": 150, "cash": 300000, "vois": 1.35, "gardien": true},
	"b_villa": {"n": "Villa des Hauts", "d": "Un jardin, des baies vitrées, une rue sans un bruit.", "prix": 650000, "loyer": 3100, "ilot": [22, 2], "genre": "villa", "m": "villa1", "doses": 8000, "kg": 400, "cash": 900000, "vois": 0.6, "gardien": false},
	"b_pent": {"n": "Penthouse Valmère", "d": "Le dernier étage de la tour. Toute la ville à tes pieds.", "prix": 1500000, "loyer": 6800, "ilot": [21, 7], "genre": "bureau", "m": "tour2", "doses": 5000, "kg": 300, "cash": 2500000, "vois": 1.1, "gardien": true}}
const ROLES := {
	"logement": ["Chez toi", "Tu y dors, tu y manges, tu y sèmes la police. C’est là que tu te réveilles après un coup dur."],
	"cache": ["Une cache", "Quatre fois plus de place pour la drogue, le butin et les billets. Plus c’est plein, plus les voisins se méfient."],
	"atelier": ["Un atelier de coupe", "Couper ailleurs qu’au QG, avec 10 % de doses en plus. L’odeur finit par se sentir."],
	"location": ["En location", "Un locataire paie chaque matin, en argent propre. Tu n’y entres plus."]}
const PART := {"logement": 0.25, "cache": 1.0, "atelier": 0.6, "location": 0.0}   # ce qu'on peut y cacher, selon à quoi il sert
const DECO := [["Dans son jus", 0.0], ["Meublé", 0.12], ["Refait à neuf", 0.30]]   # nom, prix en part du logement
const PORTE := 0.08            # porte blindée, en part du prix
const APPORT := 0.30
const INTERET := 1.15          # ce qu'on emprunte coûte 15 % de plus
const JOURS := 20              # durée du crédit
const RETARDS := 3             # au troisième paiement manqué, l'huissier passe
const REVENTE := 0.78
const GARDE := 5               # jours avant de pouvoir revendre
static var Q := {}             # logement -> quartier, connu quand la ville est construite

static func neuf() -> Dictionary:
	var r := {}
	for k in BIENS: r[k] = {"a_moi": false, "role": "logement", "deco": 0, "porte": false, "dette": 0.0, "mens": 0.0, "retard": 0, "voisins": 0.0, "garde_j": 0, "apero_j": 0, "achat_j": 0, "drogue": {}, "butin": {}, "cash": 0.0, "gagne": 0.0, "don": false, "style": "", "ret": {}}
	return r
static func B(k: String) -> Dictionary: return Empire.V().biens[k]
static func a_moi() -> Array: return BIENS.keys().filter(func(k): return B(k).a_moi)
static func deco(k: String) -> int: return clampi(int(B(k).deco), 0, DECO.size() - 1)
## où l'on se réveille : le logement choisi, sinon la planque
static func chez() -> String: var k: String = Empire.V().get("chez", ""); return k if BIENS.has(k) and B(k).a_moi and B(k).role == "logement" else "planque"

# ───── acheter, payer, revendre
## l’intérieur choisi à la signature (Styles.S) est compris dans le prix et dans le crédit
static func total(k: String, s := "") -> float: return BIENS[k].prix + Styles.prix(k, s)
static func apport(k: String, s := "") -> float: return roundf(total(k, s) * APPORT)
static func mensualite(k: String, s := "") -> float: return roundf(total(k, s) * (1.0 - APPORT) * INTERET / JOURS)
static func acheter(k: String, credit := false, s := "") -> bool:
	var b := B(k); if s and not Styles.S.has(s) or b.a_moi or not Empire.payer(apport(k, s) if credit else total(k, s), true): return false
	b.merge(neuf()[k], true); b.erase("mil"); b.erase("vote"); b.a_moi = true; if s: Styles.poser(k, s)
	b.achat_j = int(Empire.V().jour)
	if credit: b.mens = mensualite(k, s); b.dette = b.mens * JOURS
	if chez() == "planque": Empire.V().chez = k
	Empire.dire("Les clés sont à toi", "%s%s" % [BIENS[k].n, " : %s par jour pendant %d jours" % [Campagne.eur(b.mens), JOURS] if credit else ""]); Campagne.garder(); return true
static func solder(k: String) -> bool:
	var b := B(k); if b.dette <= 0 or not Empire.payer(b.dette, true): return false
	b.dette = 0.0; b.mens = 0.0; b.retard = 0; Empire.dire("Crédit remboursé", "%s est entièrement à toi." % BIENS[k].n); Campagne.garder(); return true
static func vide(k: String) -> bool: var b := B(k); return Empire.total(b.drogue) < 0.5 and b.butin.is_empty() and b.cash < 1.0
static func valeur(k: String) -> float: return roundf(BIENS[k].prix * (REVENTE + (Styles.S[Styles.de(k)].part if Styles.de(k) else DECO[deco(k)][1]) * 0.6) - B(k).dette)
static func bloque_vente(k: String) -> String:
	if not Comptes.a_moi(k): return "C’est à %s : à lui de le vendre" % Comptes.proprio(k)
	if B(k).don: return "On te l’a prêté à ta sortie : il n’est pas à vendre"
	var j: int = int(B(k).achat_j) + GARDE - int(Empire.V().jour)
	if j > 0: return "Le notaire ne signera pas avant %d jour%s" % [j, "s" if j > 1 else ""]
	return "" if vide(k) else "Vide d’abord la cache"
static func vendre(k: String) -> bool:
	if not B(k).a_moi or bloque_vente(k) != "": return false
	var pr := Comptes.proprio(k); if pr: Comptes.verser(pr, maxf(0.0, valeur(k)), "Vente du logement")
	else: Empire.propre(maxf(0.0, valeur(k)))
	_perdre(k); Empire.dire("Vendu", "%s a trouvé preneur." % BIENS[k].n); Campagne.garder(); return true
static func _perdre(k: String) -> void:
	B(k).merge(neuf()[k], true); B(k).erase("mil"); B(k).erase("vote"); Comptes.perdu(k)
	if Empire.V().get("chez", "") == k: Empire.V().chez = ""

# ───── à quoi il sert, ce qu'on y améliore
static func bloque_role(k: String, r: String) -> String: return "C’est à %s de décider" % Comptes.proprio(k) if not Comptes.a_moi(k) else "Vide d’abord la cache : un locataire fouille partout" if r == "location" and not vide(k) else ""
static func changer(k: String, r: String) -> bool:
	if not B(k).a_moi or not Comptes.a_moi(k) or not ROLES.has(r) or bloque_role(k, r) != "": return false
	B(k).role = r; Campagne.garder(); return true
static func prix_porte(k: String) -> float: return roundf(BIENS[k].prix * PORTE)
static func blinder(k: String) -> bool:
	if B(k).porte or not Empire.payer(prix_porte(k), true): return false
	B(k).porte = true; Campagne.garder(); return true
static func loyer(k: String) -> float: return roundf(BIENS[k].loyer * (1.0 + 0.35 * deco(k)) * (1.15 if Societes.a("c_immo") else 1.0))

# ───── la cache
static func cap(k: String, quoi: String) -> float: return roundf(BIENS[k][quoi] * PART[B(k).role])
static func place(k: String) -> float: return maxf(0.0, cap(k, "doses") - Empire.total(B(k).drogue))
static func poids(k: String) -> float:
	var s := 0.0; var D: Dictionary = B(k).butin
	for z in D: s += Campagne.OBJ[z].p * D[z]
	return s
static func cacher(k: String, d: String, q: float, sac: Dictionary) -> float:   # du sac vers la cache
	if not sac.has(d): return 0.0
	var pur: float = sac[d].pur; var n := Empire.retirer(sac, d, minf(q, place(k))); Empire.melanger(B(k).drogue, d, n, pur); Campagne.garder(); return n
static func reprendre(k: String, d: String, q: float, sac: Dictionary) -> float:
	var D: Dictionary = B(k).drogue; if not D.has(d): return 0.0
	var pur: float = D[d].pur; var n := Empire.retirer(D, d, q); Empire.melanger(sac, d, n, pur); Campagne.garder(); return n
static func poser_butin(k: String, sac: Dictionary) -> int:
	var n := 0; var D: Dictionary = B(k).butin
	for z in sac.keys():
		while int(sac.get(z, 0)) > 0 and poids(k) + Campagne.OBJ[z].p <= cap(k, "kg"):
			D[z] = int(D.get(z, 0)) + 1; sac[z] = int(sac[z]) - 1; n += 1
		if int(sac.get(z, 0)) <= 0: sac.erase(z)
	Campagne.garder(); return n
static func prendre_butin(k: String, sac: Dictionary, libre: float) -> int:   # libre : les kilos qui restent dans le sac
	var n := 0; var D: Dictionary = B(k).butin
	for z in D.keys():
		while int(D.get(z, 0)) > 0 and Campagne.OBJ[z].p <= libre:
			sac[z] = int(sac.get(z, 0)) + 1; D[z] = int(D[z]) - 1; libre -= Campagne.OBJ[z].p; n += 1
		if int(D.get(z, 0)) <= 0: D.erase(z)
	Campagne.garder(); return n
static func deposer(k: String, x: float) -> float:
	var b := B(k); var n := floorf(minf(minf(x, Campagne.C.argent), cap(k, "cash") - b.cash)); if n <= 0: return 0.0
	Campagne.C.argent -= n; b.cash += n; Campagne.garder(); return n
static func retirer(k: String, x: float) -> float:   # seulement ce que le coffre-fort de la planque peut encore contenir
	var b := B(k); var n := floorf(minf(minf(x, b.cash), maxf(0.0, Campagne.coffre() - Campagne.C.argent))); if n <= 0: return 0.0
	b.cash -= n; Campagne.C.argent += n; Campagne.garder(); return n
static func couper(k: String, d: String, f: float, qui = "") -> bool:
	var D: Dictionary = B(k).drogue; if B(k).role != "atelier" or not D.has(d) or D[d].pur / f < 0.15: return false
	var plus: float = D[d].g * (f - 1.0) * Progression.rendement(qui) * 1.1; if plus > place(k): return false
	D[d].g += plus; D[d].pur /= f; B(k).voisins = minf(100.0, B(k).voisins + 5.0 * BIENS[k].vois); Progression.gain("coupe", qui); Campagne.garder(); return true

# ───── les voisins et le gardien
static func garde_paye(k: String) -> bool: return int(Empire.V().jour) < int(B(k).garde_j)
static func prix_gardien(k: String) -> float: return roundf((120.0 + BIENS[k].prix * 0.0015) / 10.0) * 10.0
static func payer_gardien(k: String) -> bool:
	if not BIENS[k].gardien or garde_paye(k) or not Empire.payer(prix_gardien(k), false, "sale"): return false
	B(k).garde_j = int(Empire.V().jour) + 7; Campagne.garder(); return true
static func prix_apero(k: String) -> float: return roundf((80.0 + BIENS[k].prix * 0.0006) / 10.0) * 10.0
static func apero(k: String) -> bool:
	if int(B(k).apero_j) == int(Empire.V().jour) or not Empire.payer(prix_apero(k), false, "sale"): return false
	B(k).apero_j = int(Empire.V().jour); B(k).voisins = maxf(0.0, B(k).voisins - 35.0); Campagne.garder(); return true
static func _oeil(k: String) -> float: return BIENS[k].vois * (1.0 if not BIENS[k].gardien else (0.5 if garde_paye(k) else 1.4))
static func mefier(k: String, x: float) -> void:   # on t'a vu faire quelque chose de louche
	if B(k).a_moi: B(k).voisins = clampf(B(k).voisins + x * _oeil(k), 0.0, 100.0)
static func humeur(k: String) -> String:
	var x: float = B(k).voisins; return "Personne ne fait attention à toi" if x < 25 else ("On se retourne sur ton passage" if x < 50 else ("Les voisins parlent de toi" if x < 75 else "Quelqu’un va appeler la police"))
static func perquisition(k: String) -> void:
	var b := B(k); var part := 0.4 if b.porte else 1.0; var g := 0.0; var x := roundf(b.cash * 0.5 * part); b.cash -= x
	for d in b.drogue.keys(): g += Empire.retirer(b.drogue, d, b.drogue[d].g * part)
	for z in b.butin.keys():
		b.butin[z] = int(b.butin[z]) - ceili(int(b.butin[z]) * part)
		if b.butin[z] <= 0: b.butin.erase(z)
	b.voisins = 30.0; Empire.V().casier += 1; if Q.has(k): Empire.chauffer(Q[k], 22.0)
	Empire.dire("Perquisition", "%s : la police a pris %d doses et %s.%s" % [BIENS[k].n, int(g), Campagne.eur(x), " La porte blindée a laissé le temps de sauver le reste." if b.porte else ""], "bad")

# ───── chaque matin
static func matin() -> void:
	var loyers := 0.0
	for k in a_moi():
		var b := B(k); var n: String = BIENS[k].n
		if b.role == "location":
			if randf() < 0.06: Empire.dire(n, "Le locataire dit qu’il paiera demain.", "bad")
			else: var x := loyer(k); Empire.propre(x) if Comptes.proprio(k) == "" else Comptes.verser(Comptes.proprio(k), x, "Loyer"); b.gagne += x; loyers += x
		if b.dette > 0:
			var x := minf(b.mens, b.dette)
			if Empire.payer(x, true): b.dette = maxf(0.0, b.dette - x); b.retard = 0
			else: b.retard += 1
			if b.dette <= 0: b.mens = 0.0; Empire.dire("Crédit terminé", "%s est entièrement à toi." % n)
			if b.retard >= RETARDS: _saisie(k); continue
			if b.retard > 0: Empire.dire("Crédit impayé", "%s : %s. L’huissier passe au troisième oubli (%d sur %d)." % [n, Campagne.eur(b.mens), b.retard, RETARDS], "bad")
		var plein := clampf(Empire.total(b.drogue) / BIENS[k].doses, 0.0, 1.0); var a: float = b.voisins
		b.voisins = clampf(a - 6.0 + ((3.0 + 11.0 * plein) * _oeil(k) if plein > 0.02 else 0.0) + (5.0 * _oeil(k) if b.role == "atelier" else 0.0), 0.0, 100.0)
		if b.voisins >= 75.0 and randf() < (b.voisins - 60.0) / 70.0 and not vide(k): perquisition(k)
		elif b.voisins >= 50.0 and a < 50.0: Empire.dire(n, "Les voisins parlent de toi. Offre l’apéro, ou vide la cache.", "bad")
	if loyers > 0: Empire.dire("Loyers", "%s d’argent propre." % Campagne.eur(loyers))
## les lignes du briefing
static func resume(r: Dictionary) -> void:
	for k in a_moi():
		var b := B(k); var n: String = BIENS[k].n
		if b.role == "location": r.tourne.append("%s rapporte %s par jour" % [n, Campagne.eur(loyer(k))])
		if b.retard > 0: r.chaud.append("%s : %d paiement%s en retard, l’huissier arrive" % [n, b.retard, "s" if b.retard > 1 else ""])
		if b.voisins >= 50.0: r.chaud.append("%s : %s" % [n, humeur(k).to_lower()])
		if b.role == "cache" and Empire.total(b.drogue) >= 1: r.tourne.append("%s cache %d doses" % [n, int(Empire.total(b.drogue))])
static func _saisie(k: String) -> void:
	var b := B(k); var x := roundf(maxf(0.0, BIENS[k].prix * 0.55 - b.dette)); if x > 0: Empire.propre(x)
	_perdre(k); Empire.dire("L’huissier est passé", "%s est saisi, avec tout ce qu’il y avait dedans.%s" % [BIENS[k].n, " Il te reste %s après la vente." % Campagne.eur(x) if x > 0 else ""], "bad")

# ───── dans la ville : chaque logement prend le bâtiment libre le plus proche de son îlot
static func placer(v: Ville) -> void:
	for k in BIENS:
		if v.lieux.has(k): continue
		var C: Dictionary = BIENS[k]; var c := Ville.centre(C.ilot[0], C.ilot[1]); var o = null; var d := 1e9
		for z in v.bats:
			if z.genre != C.genre or z.get("lieu", "") != "" or C.has("m") and z.m != C.m: continue
			var e: float = (z.porte as Vector3).distance_squared_to(c)
			if e < d: d = e; o = z
		if o: o.lieu = k; v.lieux[k] = o; Q[k] = Ville.quartier(o.porte.x, o.porte.z)
