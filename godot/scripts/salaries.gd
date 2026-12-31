class_name Salaries extends RefCounted
## Les employés du gang : qui ils sont, ce qu'ils savent faire, où ils travaillent, ce qu'ils coûtent, s'ils restent. État : V.salaries = {id: fiche}, commun au gang. Le visage vient d'un numéro (voir Mines), le même chez tout le monde.
## Un employé travaille dans une entreprise (clé c_…), pour un service du gang (voir Delegue), ou attend une place ("").
const PRENOMS := [["Karim", "Hugo", "Mehdi", "Paul", "Yanis", "Rachid", "Lucas", "Théo", "Samir", "Bruno", "Ismaël", "Victor", "Omar", "Gilles", "Nassim", "Antoine"], ["Lina", "Sarah", "Chloé", "Inès", "Fatou", "Manon", "Leïla", "Camille", "Nadège", "Jade", "Amina", "Élise", "Sonia", "Clara", "Mina", "Julie"]]
const NOMS := ["Benali", "Marchand", "Diallo", "Perrin", "Costa", "Lefort", "Nguyen", "Haddad", "Girard", "Morin", "Traoré", "Roussel", "Ferreira", "Colin", "Kaya", "Brunet", "Lopez", "Meunier", "Sow", "Vidal"]
const POSTES := {"vente": ["Vente et accueil", "Les clients sont mieux servis"], "stock": ["Réserve et production", "Rien ne manque, rien ne se perd"], "route": ["Livraisons", "Il connaît toutes les rues"], "gestion": ["Bureau et comptes", "Fait un bon responsable"]}
const GRADES := ["Débutant", "Confirmé", "Chef d’équipe"]
const BASE := 85.0; const PRIME := 4.0      # salaire d'un débutant par jour ; ce que coûte l'embauche, en jours de salaire
static func L() -> Dictionary: return Empire.V().get_or_add("salaries", {})
static func de(ou: String) -> Array: return L().keys().filter(func(i): return L()[i].ou == ou)
static func fiche(id: String, x := -1.0) -> Dictionary:      # la même personne pour le même numéro
	var g := RandomNumberGenerator.new(); g.seed = hash("sal" + id); var f := g.randi() % 2; var co := {}; for p in POSTES: co[p] = snappedf(0.15 + 0.45 * g.randf(), 0.01)
	var fort: String = POSTES.keys()[g.randi() % 4]; co[fort] = snappedf(0.55 + 0.4 * g.randf(), 0.01); var e := x if x >= 0 else snappedf(0.05 + 0.6 * g.randf() * g.randf(), 0.01)
	var q := {"n": "%s %s" % [PRENOMS[f][g.randi() % 16], NOMS[g.randi() % NOMS.size()]], "f": f == 1, "vis": visage(g.randi(), f == 1), "t": fort, "gr": 0, "x": e, "co": co, "loy": 62.0 + g.randi() % 20, "ou": "", "resp": false, "jd": 0, "sal": 0.0}; q.sal = juste(q); return q
## son visage : un des passants déjà cousus au chargement (Mines.PRETS), du bon genre ; sa photo est dans assets/ui/gens/e_<numéro>
static func visage(n: int, f: bool) -> int:
	for i in Mines.PRETS: var x := (n + i) % Mines.PRETS; if ("Female" in Mines.passant(x)[0]) == f: return x
	return 0
static func photo(q: Dictionary) -> Texture2D: return Images.de("gens/e_%d" % int(q.vis))
static func juste(q: Dictionary) -> float: var m: float = q.co.values().max(); return snappedf(BASE * (1.0 + 1.3 * float(q.x)) * (0.8 + 0.6 * m) * (1.0 + 0.25 * int(q.gr)) * (1.7 if q.resp else 1.0), 5.0)
static func creer(id: String, ou: String, x: float, r: bool) -> void:
	if L().has(id): return
	var q := fiche(id, x); q.ou = ou; q.resp = r; q.jd = int(Empire.V().jour); if r: q.co.gestion = maxf(q.co.gestion, 0.7); q.t = "gestion"
	q.sal = juste(q); L()[id] = q
## cinq personnes cherchent du travail chaque jour ; celles qu'on a prises ne reviennent pas
static func candidats() -> Array: var J := int(Empire.V().jour); return range(5).map(func(i): return "j%d_%d" % [J, i]).filter(func(i): return not L().has(i))
static func embaucher(id: String, ou := "") -> bool:
	if L().has(id) or not id in candidats(): return false
	var q := fiche(id); if ou and libre(ou) <= 0 or not Empire.payer(roundf(q.sal * PRIME)): return false
	q.ou = ou; q.jd = int(Empire.V().jour); L()[id] = q; Empire.dire("Embauché", "%s%s" % [q.n, " : " + nom_lieu(ou) if ou else " attend une place"]); Campagne.garder(); return true
static func virer(id: String) -> void:
	if L().has(id): var ou: String = L()[id].ou; L().erase(id); if ou: moral(ou, -5.0)
	Campagne.garder()
static func libre(ou: String) -> int: return (Societes.places(ou) if Empire.COMMERCES.has(ou) else Delegue.places(ou)) - de(ou).size()
static func placer(id: String, ou: String) -> bool:
	if not L().has(id) or L()[id].ou == ou or L()[id].ou == "ailleurs" or ou and libre(ou) <= 0: return false
	L()[id].ou = ou; L()[id].resp = false; Campagne.garder(); return true
static func poste(id: String, t: String) -> void: if L().has(id) and POSTES.has(t): L()[id].t = t; Campagne.garder()
static func nommer(id: String) -> bool:      # un seul responsable par endroit
	var q: Dictionary = L().get(id, {}); if q.is_empty() or q.ou == "" or not Empire.COMMERCES.has(q.ou): return false
	if q.resp: q.resp = false; Campagne.garder(); return true
	if float(q.x) < 0.25 and int(q.gr) < 1: return false
	for i in de(q.ou): L()[i].resp = false
	q.resp = true; q.t = "gestion"; q.loy = minf(100.0, q.loy + 8.0); q.sal = maxf(q.sal, juste(q)); Campagne.garder(); return true
static func promu(id: String) -> bool: var q: Dictionary = L()[id]; return int(q.gr) < 2 and float(q.x) >= [0.30, 0.60][int(q.gr)]
static func promouvoir(id: String) -> bool:
	if not promu(id): return false
	var q: Dictionary = L()[id]; q.gr = int(q.gr) + 1; q.loy = minf(100.0, q.loy + 12.0); q.sal = maxf(q.sal, juste(q)); Campagne.garder(); return true
static func augmenter(id: String) -> void: var q: Dictionary = L()[id]; q.sal = snappedf(q.sal * 1.1, 5.0); q.loy = minf(100.0, q.loy + 7.0); Campagne.garder()
static func cond(ou: String) -> int: return Societes.n_am(ou, "cond") if Empire.COMMERCES.has(ou) else 0
static func eff(id: String) -> float: var q: Dictionary = L()[id]; return (0.62 + 0.45 * float(q.x)) * (0.72 + 0.55 * float(q.co.get(q.t, 0.3))) * (0.78 + 0.27 * q.loy / 100.0) * (1.0 + 0.10 * int(q.gr)) * (1.0 + 0.05 * cond(q.ou))
static func paie(ou: String) -> float:
	var s := 0.0; for i in de(ou): s += L()[i].sal
	return s
static func moyenne(ou: String) -> float: var D := de(ou); return 0.0 if D.is_empty() else D.reduce(func(a, i): return a + clampf(eff(i), 0, 1.2), 0.0) / D.size()
static func fidelite(ou: String) -> float: var D := de(ou); return 100.0 if D.is_empty() else D.reduce(func(a, i): return a + L()[i].loy, 0.0) / D.size()
static func moral(ou: String, x: float) -> void: for i in de(ou): L()[i].loy = clampf(L()[i].loy + x, 0.0, 100.0)
static func nom_lieu(ou: String) -> String: return Empire.COMMERCES[ou].n if Empire.COMMERCES.has(ou) else Delegue.S[ou].n if Delegue.S.has(ou) else "Introuvable" if ou == "ailleurs" else "Sans affectation"
static func matin() -> void:      # la paie, l'expérience, l'humeur ; ceux qui n'ont pas de place ne touchent que la moitié
	for id in L().keys():
		var q: Dictionary = L()[id]; var x := roundf(q.sal * (1.0 if q.ou else 0.5)); var ok := true
		if Empire.COMMERCES.has(q.ou): var c := Societes.C(q.ou); var s := minf(x, c.caisse); c.caisse -= s; ok = x - s < 1 or Empire.payer(x - s); c.h.sal += x
		else: ok = Comptes.payer_gens(x) if q.ou else Empire.payer(x)
		if ok: q.x = minf(1.0, float(q.x) + (0.014 if q.ou else 0.0) * (1.0 + 0.2 * cond(q.ou)) * (1.2 - float(q.x)))
		q.loy = clampf(q.loy + (clampf((q.sal / juste(q) - 1.0) * 16.0, -5.0, 2.5) + 0.8 * cond(q.ou) - (2.0 if q.ou == "" else 0.0) if ok else -13.0), 0.0, 100.0)
		if not ok: Empire.dire("Salaires", "Pas d’argent ce matin pour payer %s." % q.n, "bad")
		if q.loy < 9.0: L().erase(id); Empire.dire("Une démission", "%s a trouvé mieux ailleurs." % q.n, "bad")
