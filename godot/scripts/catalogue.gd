class_name Catalogue extends RefCounted
## Tout ce qu'on peut faire dans le jeu, rangé par rayon : l'ordinateur du QG (pages_ordi.gd) et le téléphone (mobile.gd) lisent d'ici.
## Une activité : n, cat, im (photo), d, lieu, diff (1 à 5), gain, j (joueurs conseillés), mat, cout, risque, recomp, faut (condition), E (étapes). Les braquages et l'histoire se fabriquent tout seuls.
## Une étape : t (ce qu'il y a à faire), h (comment), ou (l'endroit), et soit m + n (un compteur du jeu et combien), soit g (un geste noté par quelqu'un).
const RAYONS := {   # nom, dessin, couleur, ce que c'est ; « gere » : une page de chiffres, pas une liste d'activités
	"bord": ["Tableau de bord", "onde", "d9a653", "Tout d’un coup d’œil", true], "empire": ["Mon empire", "couronne", "e6c98a", "Ce que tout vaut, ce qui rentre, ce qui sort", true], "principales": ["Missions principales", "etoile", "e0913a", "L’histoire : qui t’a donné ?"], "secondaires": ["Missions secondaires", "drapeau", "e8b93a", "Des coups à côté, pour se faire un nom"],
	"petits": ["Petits braquages", "masque", "f0a53a", "Un commerce, une caisse, un coffre"], "grands": ["Grands braquages", "banque", "d9a653", "Banques, bijouterie, musée : avec une équipe et des préparations"], "cambriolages": ["Cambriolages", "crochet", "8fb0d0", "Des maisons, des bureaux, des entrepôts"],
	"autos": ["Activités automobiles", "voiture", "5fa8d8", "Voler, revendre, transformer, courir"], "trafic": ["Trafic et production", "feuille", "7fc16a", "Du premier pot à la grande usine"], "livraisons": ["Livraisons", "fourgon", "e8703a", "Des tournées, arrêt par arrêt"],
	"rivales": ["Organisations rivales", "crane", "e0483a", "Les Loups, la Fratrie, le Cercle"], "territoires": ["Conquête des territoires", "poing", "c0563a", "Quartier par quartier"], "legales": ["Entreprises légales", "boutique", "5fa8d8", "Elles gagnent honnêtement et blanchissent", true],
	"illegales": ["Entreprises illégales", "usine", "a97be0", "Coins de vente, ateliers, club", true], "adjoint": ["Ton adjoint", "poing", "8fc4ff", "Il surveille, il prévient, il part à ta place", true], "employes": ["Employés", "poing", "8fd0a0", "Qui travaille pour toi, et combien ça coûte", true], "proprietes": ["Propriétés", "maison", "e2604f", "Logements et garages", true],
	"qg": ["Le QG", "couronne", "d9a653", "Tout ce qui s’améliore ici", true], "finances": ["Finances", "billets", "3fb0a0", "Propre, sale, et ce qui dort dehors", true], "stocks": ["Stocks", "sac", "c98f5a", "Marchandise et butin", true], "urgences": ["Événements et urgences", "alerte", "ff6a4a", "Ce qui n’attend pas", true]}
const GROS := 3                # à partir de cette taille (Campagne.LIEUX.et), un braquage se prépare
const A := {
	# ── secondaires
	"s_coup": {"cat": "secondaires", "n": "Le gros coup du jour", "im": "lieux/port", "d": "Trois parts à faire le même jour : amener une voiture volée, apporter la marchandise, dégager les gardes. Chacun peut en prendre une.", "lieu": "", "diff": 3, "gain": "11 000 à 45 000 €", "j": "2 à 3", "mat": "Une voiture volée et de la marchandise dans ton sac", "risque": "La bande qui garde l’endroit se défend", "recomp": "Argent, influence dans le quartier",
		"E": [{"t": "Lance le gros coup et réussis tes trois parts", "h": "Téléphone, application Missions, « Lancer le coup ». Le lieu et les trois parts s’affichent.", "ou": "@coup", "m": "coups", "n": 1}]},
	"s_fourgon": {"cat": "secondaires", "n": "Le fourgon Valgarde", "im": "lieux/ville", "d": "Un fourgon blindé fait sa ronde en ville. On le suit, on apprend ses arrêts, puis on le prend.", "lieu": "", "diff": 4, "gain": "20 000 à 120 000 €", "j": "2 à 3", "mat": "Une voiture solide, une arme", "risque": "Des convoyeurs armés, quatre étoiles de police", "recomp": "Des sacs de billets, à vider avant la balise",
		"E": [{"t": "Attaque le fourgon et vide-le", "h": "Application Valgarde du téléphone : ses arrêts déjà repérés. Attaque-le à l’arrêt ou crève ses pneus.", "ou": "", "m": "fois:fourgon", "n": 1}]},
	"s_cache": {"cat": "secondaires", "n": "Les secrets de la campagne", "im": "lieux/hangar", "d": "Des plantations et des dépôts cachés dans la montagne. Personne ne les a marqués sur une carte.", "lieu": "", "diff": 2, "gain": "3 000 à 20 000 € par cachette", "j": "1 à 3", "mat": "Une voiture, une arme par prudence", "risque": "Deux ou trois gardes sur place", "recomp": "Marchandise à rapporter au QG",
		"E": [{"t": "Trouve deux endroits cachés", "h": "Quitte les grandes routes. Les gens des fermes vendent des tuyaux.", "ou": "@campagne", "m": "trouves", "n": 2}, {"t": "Vide une cachette", "h": "Ouvre les caisses et charge ce que ton sac peut porter.", "ou": "", "m": "fois:cache", "n": 1}]},
	# ── cambriolages
	"c_maison": {"cat": "cambriolages", "n": "Vider une maison", "im": "lieux/ville", "d": "Le plus simple pour commencer : une porte, un sac, et personne qui se réveille.", "lieu": "", "diff": 1, "gain": "300 à 2 500 €", "j": "1", "mat": "Rien", "risque": "Les habitants appellent la police si tu fais du bruit", "recomp": "Objets à revendre au téléphone", "E": [
		{"t": "Vide une maison", "h": "Approche une porte et tiens E pour crocheter. C pour marcher sans bruit. Remplis ton sac et ressors.", "ou": "@maison", "m": "fois:maison", "n": 1}, {"t": "Revends le butin : 300 €", "h": "Téléphone (T), application Revendre.", "ou": "", "m": "gagne", "n": 300}]},
	"c_serie": {"cat": "cambriolages", "n": "La tournée des beaux quartiers", "im": "aff/coups", "d": "Trois maisons d’affilée. Les villas des Hauts rapportent le plus.", "lieu": "", "diff": 2, "gain": "2 000 à 15 000 €", "j": "1 à 3", "mat": "De meilleurs crochets, un grand sac", "risque": "Le quartier se met à chauffer", "recomp": "Bijoux, tableaux, coffres", "E": [
		{"t": "Vide trois maisons", "h": "Regarde une maison depuis le trottoir : « Observer » dit si elle vaut le coup.", "ou": "@maison", "m": "fois:maison", "n": 3}, {"t": "Revends pour 2 000 €", "h": "Téléphone, application Revendre.", "ou": "", "m": "gagne", "n": 2000}]},
	"c_coffres": {"cat": "cambriolages", "n": "Perceur de coffres", "im": "lieux/qg_coffre", "d": "Ouvrir trois serrures ou coffres : dans les villas, les bureaux, les commerces la nuit.", "lieu": "", "diff": 3, "gain": "1 000 à 20 000 €", "j": "1 à 2", "mat": "Les crochets de l’établi", "risque": "L’alarme part si tu rates", "recomp": "Argent, bijoux, badges", "E": [{"t": "Ouvre trois serrures ou coffres", "h": "Les bureaux et les villas ont souvent un coffre derrière un tableau.", "ou": "@maison", "m": "fois:serrure,coffre", "n": 3}]},
	# ── voitures
	"a_vol": {"cat": "autos", "n": "Une voiture pour Mirko", "im": "lieux/garage", "d": "Tu montes, tu démarres, tu revends. Le plus rapide pour gagner un peu d’argent.", "lieu": "garage", "diff": 1, "gain": "300 à 20 000 €", "j": "1", "mat": "Rien", "risque": "Un témoin peut appeler la police", "recomp": "Payé tout de suite", "E": [
		{"t": "Prends une voiture", "h": "Approche une voiture garée et appuie sur F.", "ou": "", "m": "fois:vol_voiture", "n": 1}, {"t": "Vends-la à Mirko", "h": "Conduis-la devant son garage.", "ou": "garage", "m": "fois:voiture_vendue", "n": 1}]},
	"a_serie": {"cat": "autos", "n": "La liste de courses", "im": "lieux/parking", "d": "Mirko veut trois voitures cette semaine. Le modèle qu’il cherche vaut 30 % de plus.", "lieu": "garage", "diff": 2, "gain": "1 500 à 60 000 €", "j": "1 à 3", "mat": "Rien", "risque": "La police finit par te chercher", "recomp": "Payé à la voiture", "E": [{"t": "Vends trois voitures à Mirko", "h": "Vise les beaux quartiers : les sportives y dorment dans la rue.", "ou": "garage", "m": "fois:voiture_vendue", "n": 3}]},
	"a_montee": {"cat": "autos", "n": "La montée chronométrée", "im": "lieux/concession", "d": "Une route de montagne, des portiques, un chrono à battre. Ta voiture personnelle suffit.", "lieu": "", "diff": 2, "gain": "1 200 à 7 000 €", "j": "1 à 3", "mat": "Une voiture qui tient la route", "cout": 500, "risque": "Le ravin", "recomp": "Médaille et prime", "E": [{"t": "Finis une montée avec une médaille", "h": "Un portique en bas de chaque route de montagne : E pour partir.", "ou": "@montee", "m": "fois:montee", "n": 1}]},
	"a_semer": {"cat": "autos", "n": "Semer la police", "im": "lieux/police", "d": "Attire-les, puis disparais. Un bon entraînement avant les gros braquages.", "lieu": "", "diff": 2, "gain": "Rien, sauf l’habitude", "j": "1 à 3", "mat": "Une voiture rapide", "risque": "La prison", "recomp": "Tu progresses en conduite", "E": [{"t": "Sème la police deux fois", "h": "Tourne aux carrefours, sors de leur vue, puis ne bouge plus.", "ou": "", "m": "fois:semer,fuite", "n": 2}]},
	# ── trafic
	"t_detail": {"cat": "trafic", "n": "Vendre au coin de la rue", "im": "lieux/ville", "d": "Les clients des Halles viennent à toi. On rachète en gros à Nadir, on revend au détail.", "lieu": "", "diff": 1, "gain": "9 à 62 € la dose", "j": "1", "mat": "De la marchandise dans ton sac", "risque": "Une patrouille qui passe", "recomp": "Argent tout de suite", "E": [{"t": "Fais cinq ventes au coin des Halles", "h": "E pour vendre. Nadir se tient au même endroit pour te fournir.", "ou": "@halles", "m": "fois:detail,livraison", "n": 5}]},
	"t_culture": {"cat": "trafic", "n": "Première récolte au QG", "im": "lieux/qg_culture", "faut": "qg", "d": "Planter, arroser, couper : la marchandise à toi coûte dix fois moins cher.", "lieu": "planque", "diff": 1, "gain": "2 000 à 6 000 € par récolte", "j": "1 à 3", "mat": "Des graines, à l’atelier du QG", "risque": "Faible", "recomp": "De l’herbe dans la réserve", "E": [
		{"t": "Aie quatre plants en terre", "h": "À l’atelier du QG : achète des graines, puis plante pot par pot.", "ou": "planque", "m": "plants", "n": 4, "abs": true}, {"t": "Coupe ta récolte", "h": "Arrose chaque jour. Quand c’est grand, tiens E pour couper.", "ou": "planque", "m": "fois:metier_herbe,recolte", "n": 1}]},
	"t_labo": {"cat": "trafic", "n": "Une grosse journée au labo", "im": "lieux/qg_labo", "faut": "qg", "d": "Quatre belles préparations à la table. La qualité fait le prix.", "lieu": "planque", "diff": 2, "gain": "4 000 à 30 000 €", "j": "1 à 3", "mat": "De la matière première à l’atelier", "risque": "Un geste raté, un lot perdu", "recomp": "Marchandise de qualité", "E": [{"t": "Travaille quatre fois la marchandise", "h": "Au labo du QG ou à l’usine : suis le geste demandé.", "ou": "planque", "m": "fois:metier_herbe,metier_cocaine,metier_ecstasy,coupe,emballage", "n": 4}]},
	"t_vendeur": {"cat": "trafic", "n": "Un coin qui tourne sans toi", "im": "lieux/ville", "faut": "equipe", "d": "Engager une équipe au coin d’une rue, la fournir, ramasser la caisse.", "lieu": "", "diff": 2, "gain": "1 000 à 9 000 € par jour", "j": "1 à 2", "mat": "Au moins 40 doses", "risque": "Descentes de police, bandes rivales", "recomp": "Un revenu qui continue pendant que tu joues", "E": [
		{"t": "Mets une équipe sur un coin", "h": "Va au coin et parle au chef : « Engager ».", "ou": "@halles", "m": "tenus", "n": 1}, {"t": "Ramasse la caisse", "h": "Laisse-les vendre quelques heures, puis repasse.", "ou": "@halles", "m": "fois:recette", "n": 1}]},
	"t_usine": {"cat": "trafic", "n": "Acheter l’usine", "im": "lieux/usine", "faut": "qg", "d": "Beaucoup plus grand que l’atelier du QG, avec des employés.", "lieu": "usine", "diff": 3, "gain": "Le vrai début de la production", "j": "1 à 3", "mat": "De quoi payer", "risque": "Le fisc regarde les gros achats", "recomp": "L’usine, pour toujours", "E": [{"t": "Rachète l’usine", "h": "Sur place, parle au vendeur devant la porte.", "ou": "usine", "m": "usine", "n": 1, "abs": true}]},
	# ── livraisons
	"l_tournee": {"cat": "livraisons", "n": "Une tournée de livraison", "im": "lieux/ville", "faut": "qg", "d": "Tu charges, tu roules d’un arrêt à l’autre, chacun prend sa part et paie.", "lieu": "planque", "diff": 2, "gain": "2 000 à 80 000 €", "j": "1 à 3", "mat": "De la marchandise dans la réserve, un véhicule", "risque": "Contrôles sur la route", "recomp": "Payé à chaque arrêt", "E": [{"t": "Livre quatre arrêts", "h": "À l’atelier du QG ou au téléphone : « Livraisons », puis suis le GPS.", "ou": "planque", "m": "livre", "n": 1}]},
	"l_cartel": {"cat": "livraisons", "n": "Le convoi du cartel", "im": "lieux/port", "faut": "cartel", "d": "Une grosse vente d’un coup, dans un endroit désert.", "lieu": "", "diff": 3, "gain": "10 000 à 120 000 € par jour", "j": "2 à 3", "mat": "Beaucoup de marchandise au QG", "risque": "Une embuscade en chemin", "recomp": "Argent et confiance du cartel", "E": [{"t": "Mène un convoi à bon port", "h": "Téléphone, application Cartel : charge, puis roule jusqu’au rendez-vous.", "ou": "", "m": "fois:cartel", "n": 1}]},
	"l_club": {"cat": "livraisons", "n": "Fournir les boîtes de nuit", "im": "lieux/neon", "faut": "club", "d": "De 23 h à 5 h, au Néon ou au Velvet.", "lieu": "neon", "diff": 2, "gain": "1 000 à 8 000 € par nuit", "j": "1 à 2", "mat": "Cocaïne ou ecstasy dans ton sac", "risque": "Les videurs te regardent", "recomp": "Argent et réputation dans les clubs", "E": [{"t": "Vends trois fois en boîte", "h": "Les clients intéressés portent un losange. Attends que le videur regarde ailleurs.", "ou": "neon", "m": "fois:club,techno", "n": 3}]},
	"l_vip": {"cat": "livraisons", "n": "Un contrat VIP", "im": "lieux/velvet", "faut": "vip", "d": "Une livraison de nuit à quelqu’un de connu. Il paie très bien, il n’attend pas.", "lieu": "", "diff": 3, "gain": "8 000 à 40 000 €", "j": "1", "mat": "De la marchandise très pure", "risque": "Trop tard, et c’est perdu", "recomp": "Argent et notoriété", "E": [{"t": "Livre un client VIP", "h": "L’appel arrive entre 21 h et 22 h. Il attend jusqu’à 5 h.", "ou": "", "m": "fois:vip", "n": 1}]},
	# ── rivaux et territoires
	"r_coin": {"cat": "rivales", "n": "Chasser une bande d’un coin", "im": "lieux/fourriere", "d": "Les bandes tiennent des coins de rue. On les affronte, et le coin est à prendre.", "lieu": "", "diff": 3, "gain": "Un coin de vente", "j": "2 à 3", "mat": "Une arme et un gilet", "risque": "Ils sont armés et ils reviennent", "recomp": "Influence, notoriété", "E": [{"t": "Règle son compte à une bande", "h": "Sur la carte, un coin tenu par une bande porte sa couleur.", "ou": "@bande", "m": "fois:bande", "n": 1}]},
	"r_guerre": {"cat": "rivales", "n": "La guerre des coins", "im": "lieux/fourriere", "d": "Trois victoires contre les bandes : elles y réfléchiront à deux fois.", "lieu": "", "diff": 4, "gain": "Des coins de vente", "j": "2 à 3", "mat": "De bonnes armes, des gilets", "risque": "Représailles pendant plusieurs jours", "recomp": "Influence dans toute la ville", "E": [{"t": "Bats trois fois une bande", "h": "Commence par le coin le moins gardé.", "ou": "@bande", "m": "fois:bande", "n": 3}]},
	"q_un": {"cat": "territoires", "n": "Un quartier à nous", "im": "lieux/ville", "d": "Plus on agit dans un quartier, plus il nous écoute. À la fin il est à nous, avec son avantage.", "lieu": "", "diff": 3, "gain": "Un avantage pour tout le gang", "j": "1 à 3", "mat": "Rien", "risque": "Les bandes et la police remarquent", "recomp": "Clients, blanchiment ou salaires, selon le quartier", "E": [{"t": "Prends un quartier de plus", "h": "Vends, gagne des combats et tiens des coins au même endroit. Téléphone, application La ville.", "ou": "", "m": "quartiers", "n": 1}]}}
static func de(k: String) -> Dictionary:
	if A.has(k): return A[k]
	if k.begins_with("b_") and Campagne.LIEUX.has(k.trim_prefix("b_")): return _braquage(k.trim_prefix("b_"))
	if k.begins_with("h_"): var m := Missions.de(k.trim_prefix("h_")); if m: return {"cat": "principales", "n": m.n, "im": "lieux/avocat", "d": m.d, "lieu": "", "diff": 3, "gain": Campagne.eur(float(m.gain)) if float(m.gain) > 0 else "Elle compte dans l’histoire", "j": "1 à 3", "mat": "Rien : tout se trouve sur place", "risque": "Selon tes choix", "recomp": "La suite de l’histoire, et la notoriété du gang", "E": []}
	return {}
static func _braquage(l: String) -> Dictionary:
	var q: Dictionary = Campagne.LIEUX[l]; var g: int = q.et; return {"cat": "rivales" if Rivaux.est(l) else ("petits" if g < GROS else "grands"), "n": q.n, "im": "lieux/x_" + l, "d": q.d, "lieu": l, "diff": g, "gain": q.but if not Rivaux.est(l) else "Aujourd’hui, environ %s" % Campagne.gros(roundf(Rivaux.richesse(Rivaux.du_lieu(l)) / 10000.0) * 10000.0), "j": ["1", "1", "1 à 2", "2 à 3", "2 à 3", "3"][g], "mat": ["Rien", "Rien", "Un sac, des crochets", "Une bonne perceuse", "Perceuse, décodeur, gilet", "Toute l’équipe et le meilleur matériel"][g],
		"cout": float(q.get("prep", 0)), "risque": ["", "Faible : un patron, peu de police", "Moyen : la police arrive vite", "Élevé : un vigile, un quartier surveillé", "Très élevé : vigiles armés, renforts", "Extrême : siège de la police"][g], "recomp": "Argent, objets à revendre, notoriété"}
static func etapes(k: String) -> Array:
	if A.has(k): return A[k].E
	if k.begins_with("b_"): return _pas(k.trim_prefix("b_"))
	if k.begins_with("h_"): var m := Missions.de(k.trim_prefix("h_")); return m.pas.map(func(p): return {"t": _mot(p), "h": "Suis le repère sur la carte.", "ou": ""}) if m else []
	return []
static func _mot(p: Array) -> String:
	match p[0]:
		"cine": return "Une rencontre"
		"choix": return "Un choix à faire"
		"donner": return "Un coup de main"
		"fins": return "La fin que tu choisis"
		"police", "banque": return str(p[2] if p[0] == "police" else p[1])
		"battre": return str(p[4])
		"suivre": return str(p[5])
		"poursuivis", "chrono": return str(p[3])
		"voler": return str(p[4])
	return str(p[2]) if p.size() > 2 else "La suite"
const MATERIEL := ["port", "fourriere", "hangar", "garage", "sport"]
static func depot(l: String) -> String: return MATERIEL[absi(hash(l)) % MATERIEL.size()]      # où attend le matériel de ce braquage
static func _pas(l: String) -> Array:
	var q: Dictionary = Campagne.LIEUX[l]; var L := [{"t": "Prépare l’opération au QG", "h": "Au tableau du plan : comment on arrive, comment on procède, comment on repart, et avec qui.", "ou": "planque", "g": "plan"}]
	if int(q.et) >= GROS:
		L.append({"t": "Repère les lieux", "h": "Va devant, et observe un moment. L’alarme partira plus tard, et Pixel saura où sont les caméras.", "ou": l, "g": "repere"})
		L.append({"t": "Récupère le matériel", "h": "Un sac t’attend sur place. Les perceuses iront plus vite ce jour-là.", "ou": depot(l), "g": "materiel"})
	if Grand.G.has(l): L.append_array(Enigme.etapes(l))
	L.append({"t": "Braque : %s" % q.n, "h": "Pars du QG par le garage. Prends ce que tu peux, et choisis le moment de partir.", "ou": "planque", "g": "butin"})
	L.append({"t": "Termine la fuite et mets le butin à l’abri", "h": "Sème la police ou trouve un coin où te cacher." if not Rivaux.est(l) else "Sème leurs voitures.", "ou": "", "m": "casse:" + l, "n": 1})
	return L

# ───── ce qui est ouvert, et pourquoi le reste ne l'est pas : [raison, comment faire]
static func ferme(k: String) -> Array:
	if k.begins_with("h_"):
		var m := k.trim_prefix("h_"); if Reseau.role == "invite": return ["C’est l’hôte qui mène l’histoire", "Demande-lui de la lancer depuis l’ordinateur du QG."]
		var mq := Missions.manque(Missions.de(m)); return [] if Missions.ouverte(m) else (["Il te manque quelque chose", Conseils.E[mq][0] + ". " + Conseils.E[mq][1]] if Missions.suivante().get("id", "") == m and mq else ["La mission d’avant n’est pas finie", "Réussis d’abord « %s »." % Missions.suivante().get("n", "")])
	if k.begins_with("b_"):
		var q: Dictionary = Campagne.LIEUX[k.trim_prefix("b_")]; if not Empire.abri(): return ["Il te faut le QG", "Il coûte %s. Vole, revends, et mets de côté." % Campagne.eur(Empire.PLANQUE)]
		if q.has("bientot"): return ["Ce lieu n’est pas encore prêt", "Il arrivera dans une prochaine mise à jour."]
		if Campagne.palier() < int(q.rang): return ["Le gang n’est pas assez connu", "Palier %d, « %s » : il manque %d de notoriété. Chaque activité en rapporte." % [int(q.rang) + 1, Campagne.RANGS[q.rang][0], int(maxf(0, Campagne.RANGS[q.rang][1] - Progression.xp()))]]
		if k == "b_banque" and int(Campagne.C.etoiles.get("bijouterie", 0)) < 1: return ["On ne commence pas par là", "Réussis d’abord un braquage chez Aurèle & Fils."]
		if Rivaux.est(k.trim_prefix("b_")) and Rivaux.vide(Rivaux.du_lieu(k.trim_prefix("b_"))): return ["Leurs réserves sont vides", "Ils se refont peu à peu. Reviens dans quelques jours."]
		return []
	match str(A.get(k, {}).get("faut", "")):
		"qg": return [] if Empire.abri() else ["Il te faut le QG", "Il coûte %s. Vole, revends, et mets de côté." % Campagne.eur(Empire.PLANQUE)]
		"equipe", "club", "cartel", "vip": var f: String = A[k].faut; return [] if Progression.acces(f) else ["Le gang n’est pas assez connu", Progression.manque(f) + ". Chaque activité en rapporte."]
	if k == "t_usine" and Usine.a_moi(): return ["L’usine est déjà à toi", ""]
	return []
static func liste(r: String) -> Array:      # les activités d'un rayon, les plus simples d'abord
	var L: Array = A.keys().filter(func(k): return A[k].cat == r)
	if r == "rivales": L = Rivaux.F.keys().map(func(g): return "b_" + Rivaux.F[g].lieu) + L
	if r in ["petits", "grands"]: L = Campagne.LIEUX.keys().map(func(l): return "b_" + l).filter(func(k): return de(k).cat == r); L.sort_custom(func(a, b): var x: Dictionary = Campagne.LIEUX[a.trim_prefix("b_")]; var y: Dictionary = Campagne.LIEUX[b.trim_prefix("b_")]; return [x.rang, x.et, x.seuils] < [y.rang, y.et, y.seuils])
	if r == "principales": L = Missions.L().map(func(m): return "h_" + m.id)
	return L
static func tous() -> Array:
	var L := []; for r in RAYONS: L.append_array(liste(r))
	return L
static func conseil() -> String:      # la prochaine idée quand on ne sait pas quoi faire
	var L: Array = ["c_maison", "a_vol", "c_serie"] if not Empire.abri() else tous().filter(func(k): return not k.begins_with("h_"))
	for k in L: if Operation.fois(k) == 0 and Campagne.C.faits.get(k.trim_prefix("b_"), 0) == 0 and ferme(k).is_empty(): return k
	return "a_vol"
## où aller dans la rue ; null : n'importe où
static func ou(jv, x: String) -> Variant:
	match x:
		"": return null
		"@halles", "@maison": return Conseils.lieu(jv, {"@halles": "detail", "@maison": "maison"}[x])
		"@coup": var c := Roles.coup(); return jv.place_de(c.ou)[0] if c and jv.ville.lieux.has(c.ou) else null
		"@montee": return Montee.trace("col")[0]
		"@campagne": var L: Array = Terroir.S.keys().filter(func(k): return Terroir.S[k].has("cache") and not Empire.V().trouves.has(k)); return Terroir.la(L[0], 130, 90) if L else null      # tout près, pas dessus : à toi de chercher
		"@bande":
			var b := 1e9; var r = null; for k in Empire.POINTS: if Bandes.tient(k): var e: float = jv.point(k).distance_to(jv.ici()); if e < b: b = e; r = jv.point(k)
			return r
	return jv.place_de(x)[0] if jv.ville.lieux.has(x) else null
