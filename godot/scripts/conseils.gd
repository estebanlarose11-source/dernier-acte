class_name Conseils extends RefCounted
## Le guide : quoi faire, comment, et où, pour gagner de l'argent. Quatre domaines, chacun avec ses étapes ; on en choisit un en sortant de prison (chacun le sien à plusieurs), les autres restent ouverts.
## Se coupe dans les réglages (Reglages.v.guide). Tout se lit dans la partie : une étape faite avant le guide compte aussi. V.voies : {joueur: domaine} ; V.fait : {geste: combien de fois}, rempli par Progression.gain.
const D := {
	"braquage": {"n": "Les braquages", "ic": "banque", "coul": "d9a653", "d": "Vider des maisons, puis des commerces, puis des banques. De gros coups, de vrais risques.", "gain": "300 € à 10 000 € au début, des millions à la fin", "risque": "Risque élevé",
		"don": "700 € d’avance et un fumigène", "E": ["maison", "vendre", "qg", "casse", "equipe", "decodeur", "agence"]},
	"drogue": {"n": "La drogue", "ic": "feuille", "coul": "7fc16a", "d": "Vendre au coin de la rue, faire pousser, puis produire en grand. Ça rapporte même quand tu dors.", "gain": "9 € à 62 € la dose, tous les jours", "risque": "Risque moyen",
		"don": "60 g d’herbe à vendre, et Nadir te fait 10 % de moins", "E": ["detail", "nadir", "qg", "plants", "recolte", "tournee", "vendeur", "usine", "palier"]},
	"nuit": {"n": "Le strip-club", "ic": "club", "coul": "e0405e", "d": "Racheter Le Rubis, engager des artistes, soigner la salle. Peu de police, mais il faut une mise.", "gain": "Quelques milliers d’euros par nuit", "risque": "Risque faible",
		"don": "500 € d’avance, et Le Rubis à moins 15 %", "E": ["mise", "rubis", "rdv", "artiste", "salle", "caisse", "hotel"]},
	"auto": {"n": "Les voitures volées", "ic": "voiture", "coul": "5fa8d8", "d": "Tu montes, tu démarres, tu revends chez Mirko. Le plus simple pour commencer.", "gain": "300 € à 20 000 € par voiture", "risque": "Risque moyen",
		"don": "400 € d’avance, et Mirko paie 15 % de plus", "E": ["voler", "mirko", "mirko3", "qg", "garage", "belle"]}}
## une étape : [ce qu'il y a à faire, comment s'y prendre, où aller (lieu de la ville, ou rien)]
const E := {
	"tel": ["Ouvre ton téléphone", "Touche T, puis « Activités » : tout ce qu’on peut faire y est, avec ce que ça rapporte et ce que tu risques.", ""],
	"clefs": ["Monte dans ta Twingo", "Elle t’attend devant le studio. E pour monter, M pour la carte, G pour que le GPS te guide.", ""],
	"argent": ["Comprends ton argent", "Ce que tu voles est de l’argent sale. Au téléphone, « Argent » montre la différence et ce qu’on peut en faire.", ""],
	"portable": ["Ouvre l’ordinateur du QG", "Il est sur le bureau. Toutes les activités, tes finances, tes employés : tout se lance de là.", "planque"],
	"operation": ["Lance une grande activité", "À l’ordinateur ou au téléphone, « Activités » : choisis-en une, appuie sur Commencer, et suis les étapes.", ""],
	"employe": ["Recrute ton premier employé", "À l’ordinateur, « Employés » : regarde les candidats du jour. Chacun a ses qualités.", "planque"],
	"entreprise": ["Achète ta première entreprise", "Elle gagne de l’argent propre tous les jours. Le GPS te mène à la moins chère.", "@societe"],
	"auto": ["Fais tourner une affaire sans toi", "Mets des employés dans ton entreprise et nomme un responsable : elle n’a plus besoin de toi.", ""],
	"maison": ["Vide une maison", "Approche une porte et tiens E pour crocheter. À l’intérieur, C pour marcher sans bruit. Remplis ton sac et ressors.", "@maison"],
	"vendre": ["Revends ton butin", "Ouvre ton téléphone avec T, application Revendre. Odette prend les objets, monsieur Anselme les bijoux.", ""],
	"qg": ["Achète le QG", "Il faut 9 000 €. C’est là que tu ranges, que tu produis et que tu prépares les gros coups.", "planque"],
	"casse": ["Braque un petit commerce", "Au QG, va au plan des coups et choisis la laverie ou le tabac. Entre, braque, vide la caisse et file.", "planque"],
	"equipe": ["Engage quelqu’un", "Au QG, le tableau de l’équipe. Un perceur ouvre les coffres, un conducteur t’attend dehors. Ils prennent leur part.", "planque"],
	"decodeur": ["Améliore le décodeur de Pixel", "Au QG, parle à Pixel. Un meilleur décodeur ouvre les coffres annexes, là où est le vrai argent.", "planque"],
	"agence": ["Braque une petite banque", "Choisis l’agence dans le plan des coups. Prépare l’arrivée, la méthode et la fuite avant de partir.", "planque"],
	"detail": ["Vends au coin des Halles", "Va au coin de rue avec la marchandise dans ton sac. Les clients viennent te voir : E pour leur vendre.", "@halles"],
	"nadir": ["Rachète à Nadir et gagne 1 500 €", "Nadir se tient au coin de vente. Tu achètes en gros, tu revends au détail, et la différence est pour toi.", "@halles"],
	"plants": ["Plante au QG", "À l’atelier du QG, achète des graines, puis plante-les pot par pot. Certaines donnent beaucoup, d’autres se vendent plus cher. Il faut les arroser chaque jour.", "planque"],
	"recolte": ["Coupe ta première récolte", "Quand les plants sont grands, tiens E pour couper. Tout part dans la réserve, au bout du couloir.", "planque"],
	"vendeur": ["Mets un vendeur sur un coin", "Va au coin des Halles et engage une équipe. Elle vend sans toi : ravitaille-la et ramasse la caisse.", "@halles"],
	"tournee": ["Fais une tournée", "À l’atelier, « Livraisons » : choisis ce que tu charges. Plus tu en prends, plus il y a d’arrêts, et le GPS te guide de l’un à l’autre.", "planque"],
	"palier": ["Agrandis le QG", "Au tableau des affaires du QG : refais-le à neuf, puis prends le hangar et le siège. Tu gardes tout ce que tu as.", "planque"],
	"usine": ["Achète l’usine", "Beaucoup plus grand que l’atelier du QG, avec des employés. C’est là que ça devient sérieux.", "usine"],
	"mise": ["Mets de côté pour Le Rubis", "Vole des voitures pour Mirko et vide des maisons : c’est le plus rapide pour réunir la somme.", "garage"],
	"rubis": ["Rachète Le Rubis", "Passe le soir, après 22 h, et parle à Sandro, le gérant.", "rubis"],
	"rdv": ["Prends rendez-vous avec une artiste", "Nadia t’attend au salon du QG, ou dans ton téléphone. Chaque artiste décide selon ta réputation.", "planque"],
	"artiste": ["Va la chercher à l’aéroport", "Elle arrive au Terminal 2. Roule doucement jusqu’au club : elle s’en souviendra.", "@aeroport"],
	"salle": ["Améliore Le Rubis", "Le décor, la sécurité ou la discrétion : parles-en à Sandro. Une belle salle attire et rapporte.", "rubis"],
	"caisse": ["Ramasse 3 000 € au club", "La caisse se remplit chaque nuit. Va la vider, ou fais-la rentrer depuis le tableau du QG.", "rubis"],
	"hotel": ["Rachète l’étage du casino", "Madame Irène reçoit le soir, au dernier étage de l’hôtel.", "casino"],
	"voler": ["Prends une voiture", "Approche n’importe quelle voiture garée et appuie sur F. Si quelqu’un te voit, éloigne-toi vite.", ""],
	"mirko": ["Vends-la à Mirko", "Conduis-la devant son garage et vends-la. Plus elle est belle, plus il paie.", "garage"],
	"mirko3": ["Vends-lui trois voitures", "Mirko cherche souvent un modèle précis : celui-là vaut 30 % de plus. Demande-lui.", "garage"],
	"garage": ["Achète un garage", "Pour cacher tes voitures et les transformer toi-même. Regarde les adresses sur la carte, touche M.", "g_box"],
	"nom1": ["Fais connaître ton nom", "Il faut que les cités aient entendu parler de toi. Chaque braquage, chaque vente, chaque coin gagné compte.", ""],
	"nom2": ["Deviens quelqu’un", "Le gang doit être plus connu pour ce coup-là. Braquages, livraisons, quartiers : tout rapporte de la notoriété.", ""],
	"nom3": ["Fais parler toute la ville", "On n’entre pas chez ces gens-là sans un nom. Braquages, entreprises, quartiers : monte encore.", ""],
	"nom4": ["Prépare-toi pour la Banque Centrale", "C’est le plus gros coup de la ville. Il te faut la réputation la plus haute.", ""],
	"bijou": ["Braque la bijouterie Aurèle & Fils", "La répétition avant la Banque Centrale. Choisis-la au plan des coups, et réussis au moins une étoile.", "planque"],
	"belle": ["Vends dix voitures", "Vise les beaux quartiers : les sportives et les berlines y dorment dans la rue.", "garage"]}
## les premiers pas, communs à tout le monde : les premiers en sortant de prison, les autres une fois le QG acheté, quand on peut se les payer
const DEBUT := ["tel", "clefs", "argent"]
const SUITE := ["portable", "operation", "employe", "entreprise", "auto"]
static func commun() -> String:
	if voie() == "" and not Missions.debut(): return ""
	for e in ["clefs"] if Missions.debut() else DEBUT + (SUITE if Empire.abri() else []): if not faite(e) and pret(e): return e
	return ""
static func pret(e: String) -> bool:
	var a: float = Campagne.C.argent + Empire.V().propre
	match e:
		"argent": return Campagne.C.gagne > 0
		"operation": return not Operation.en_cours()
		"employe": return a >= 4000.0
		"entreprise": return a >= _premiere()[1]
		"auto": return not Societes.a_moi().is_empty()
	return true
static func _premiere() -> Array:      # l'entreprise la moins chère
	var r := ["", 1e12]
	for k in Empire.COMMERCES: if Empire.COMMERCES[k].prix < r[1]: r = [k, Empire.COMMERCES[k].prix]
	return r
## l'histoire passe avant tout : ce qu'il faut pour la prochaine mission, puis le rendez-vous. Rien pendant une mission (elle a son propre panneau), ni pour un invité
static func recit() -> String:
	if Reseau.role == "invite" or Histoire.H().get("encours", {}): return ""
	var s := Missions.suivante(); if s.is_empty(): return ""
	var m := Missions.manque(s); return m if m else ("@suite" if Missions.depart(s) else "")
static func fiche(e: String) -> Array:      # [quoi faire, comment, où]
	if e == "@suite": var s := Missions.suivante(); return [s.pas[0][2], s.d, Missions.depart(s)]
	return E.get(e, ["", "", ""])
static func domaine() -> Dictionary: return HISTOIRE if Missions.debut() or recit() or voie() == "" else D[voie()]
const HISTOIRE := {"n": "L’héritage", "ic": "etoile", "coul": "ffd25a"}
## ce qu'on écrit au-dessus de l'étape
static func entete() -> String:
	if recit() and (not Missions.debut() or commun() == ""): return "Acte %d, %s  ·  mission %d sur %d" % [Missions.acte(), Missions.ACTES[Missions.acte()][0], Missions.nb() + 1, Missions.L().size()]
	var c := commun(); if c: return "Premiers pas" if Missions.debut() else "Premiers pas  ·  %d sur %d" % [(DEBUT + SUITE).find(c) + 1, DEBUT.size() + SUITE.size()]
	var k := voie(); return "%s  ·  étape %d sur %d" % [D[k].n, numero(k) + 1, D[k].E.size()]
static func moi() -> String: return Progression.moi()
static func actif() -> bool: return bool(Reglages.v.get("guide", true))
static func voie(p := "") -> String: return str(Empire.V().voies.get(p if p else moi(), ""))
static func dans(k: String) -> bool: return k in Empire.V().voies.values()          # quelqu'un du gang a commencé par là
static func fois(k: String) -> int: return int(Empire.V().fait.get(k, 0))
static func compter(k: String) -> void: var f: Dictionary = Empire.V().fait; f[k] = int(f.get(k, 0)) + 1
## où en est une étape : [fait, à faire]
static func etat(e: String) -> Array:
	var V := Empire.V(); var C: Dictionary = Campagne.C
	var vieux: bool = int(C.casses) > 0 or C.gagne >= 3000.0      # une partie déjà lancée n'a pas à réapprendre
	match e:
		"@suite": return [0, 1]
		"tel": return [int(vieux or fois("app_activites") > 0), 1]
		"clefs": return [int(vieux or fois("volant") > 0), 1]
		"argent": return [int(fois("app_banque") > 0 or C.gagne >= 60000.0), 1]
		"portable": return [fois("portable"), 1]
		"operation": return [V.get("ops", {}).size(), 1]
		"employe": return [Salaries.L().size() + Campagne.engages().size(), 1]
		"entreprise": return [Societes.a_moi().size(), 1]
		"auto": return [int(Societes.a_moi().any(func(q): return Societes.resp(q) != "")), 1]
		"maison": return [fois("maison"), 1]
		"vendre": return [int(C.gagne > 0), 1]
		"qg": return [1, 1] if Empire.abri() else [minf(C.argent, Empire.PLANQUE - 1), Empire.PLANQUE]
		"casse": return [int(C.casses), 1]
		"equipe": return [Campagne.engages().size() + int(int(C.casses) >= 6), 1]
		"decodeur": return [Campagne.niv("decodeur"), 1]
		"agence": return [int(Histoire.mesure("agences")), 1]
		"detail": return [fois("detail") + fois("livraison"), 1]
		"nadir": return [C.gagne, 1500]
		"plants": return [Usine.U("qg").bacs.size() + fois("metier_herbe") + fois("recolte"), 1]
		"recolte": return [fois("metier_herbe") + fois("recolte"), 1]
		"vendeur": return [Empire.tenus(), 1]
		"tournee": return [int(Empire.V().livre.n), 1]
		"palier": return [Palier.niv(), 2]
		"usine": return [int(Usine.a_moi()), 1]
		"mise": return [1, 1] if Nuits.a_moi("rubis") else [C.argent + V.propre, Nuits.prix("rubis")]
		"rubis": return [int(Nuits.a_moi("rubis")), 1]
		"rdv": return [Vols.L().size() + Nuits.gens("rubis").size(), 1]
		"artiste": return [Nuits.gens("rubis").size(), 1]
		"salle": return [int(Nuits.N("rubis").deco) + int(Nuits.N("rubis").secu) + int(Nuits.N("rubis").discr), 1]
		"caisse": return [maxf(0.0, Nuits.N("rubis").total - Nuits.N("rubis").caisse), 3000]
		"hotel": return [int(Nuits.a_moi("hotel")), 1]
		"voler": return [fois("vol_voiture"), 1]
		"mirko": return [fois("voiture_vendue"), 1]
		"mirko3": return [fois("voiture_vendue"), 3]
		"garage": return [Garages.G.keys().filter(func(k): return k != "planque" and Garages.a_moi(k)).size(), 1]
		"belle": return [fois("voiture_vendue"), 10]
		"nom1", "nom2", "nom3", "nom4": return [int(Progression.xp()), int(Progression.PALIERS[int(e.right(1))].xp)]
		"bijou": return [int(C.etoiles.get("bijouterie", 0)), 1]
	return [0, 1]
static func faite(e: String) -> bool: var q := etat(e); return q[0] >= q[1]
## l'étape en cours d'un domaine, ou "" quand tout est fait
static func etape(k: String) -> String:
	for e in D[k].E: if not faite(e): return e
	return ""
static func maintenant() -> String:
	var c := commun(); if c and Missions.debut(): return c
	var h := recit(); if h: return h
	if c: return c
	var k := voie(); return etape(k) if k else ""
static func numero(k: String) -> int: var e := etape(k); return D[k].E.size() if e == "" else D[k].E.find(e)
## où c'est, dans la rue ; null : n'importe où
static func lieu(jv: JeuVille, e: String) -> Variant:
	if e == "@suite": return jv.aventure.rendezvous()
	var l: String = E[e][2]
	match l:
		"": return null
		"@halles": return jv.point("halles")
		"@societe": return jv.ville.lieux[_premiere()[0]].porte if jv.ville.lieux.has(_premiere()[0]) else null
		"@aeroport": return jv.gare.depose()
		"@maison":
			var b := 1e9; var r = null; var p := jv.ici()
			for o in jv.ville.bats: if o.genre in ["maison", "appart", "villa"] and not jv.vide(o): var d: float = o.porte.distance_to(p); if d < b: b = d; r = o.porte
			return r
	return jv.ville.lieux[l].porte if jv.ville.lieux.has(l) else null
## on choisit : le coup de pouce ne se donne qu'une fois par joueur
static func choisir(k: String) -> void:
	var V := Empire.V(); var neuf: bool = not V.voies.has(moi()); V.voies[moi()] = k
	if neuf:
		match k:
			"braquage": Empire.sale(700.0); Campagne.C.conso.fumigene = int(Campagne.C.conso.get("fumigene", 0)) + 1
			"drogue": Empire.melanger(V.sac, "herbe", 60.0, 0.6)
			"nuit": Empire.sale(500.0)
			"auto": Empire.sale(400.0)
	Campagne.garder()
