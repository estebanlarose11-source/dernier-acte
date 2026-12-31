class_name Enigme extends RefCounted
## Les préparations d'un très gros coup : trois papiers qui donnent, ensemble, le code de la dernière porte, et une façon d'entrer qui change à chaque opération.
## Tout sort du numéro de l'opération (Grand.op(l).g) : pareil pour tout le groupe, et jamais deux fois de suite le même. Ce qu'on a trouvé est noté dans V.gros[l] : fr (les papiers lus), acc (l'entrée obtenue).
## Deux papiers se trouvent en ville, dans l'ordre qu'on veut ; le troisième est toujours à l'intérieur. Ce qu'on n'a pas trouvé dehors attend aussi à l'intérieur : on n'est jamais bloqué.
## Les énigmes sont des petits jeux inventés : elles n'apprennent rien sur de vraies serrures.
const MOIS := ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"]
const COULEURS := ["bleu", "rouge", "noir", "vert"]
## où traînent les deux premiers papiers : [lieu de la ville, point de l'intérieur ou "", ce que c'est]
const PISTES := {
	"souveraine": [["cafe", "", "La sacoche oubliée d’un guichetier"], ["sport", "", "Le casier d’un gardien"], ["c_resto", "", "Une serviette griffonnée au déjeuner"], ["avocat", "", "Une corbeille à papier devant le cabinet"], ["c_hotel", "", "Le courrier d’un directeur de passage"], ["tailleur", "", "La poche d’un costume au pressing"]],
	"casinof": [["casino", "bar", "Un sous-verre annoté, au bar du casino"], ["casino", "roue", "Un papier plié sous la grande roue"], ["casino", "caisse", "Un reçu tombé devant la caisse"], ["casino", "voiture", "Une carte glissée sous la voiture à gagner"], ["fosse", "bar", "Un ticket de pari, au bar de la Fosse"], ["bar", "", "Le carnet d’un croupier au Zinc"], ["c_jeux", "", "Une enveloppe devant la salle de jeux"]],
	"raffinerie": [["port", "", "Un bon de livraison sur les docks"], ["cafe", "", "Le thermos d’un orfèvre, et son carnet"], ["c_auto", "", "La boîte à gants d’un chef d’atelier"], ["bijouterie", "", "Un paquet de retour devant la bijouterie"], ["c_lavage", "", "Un badge et un papier au lavage"], ["hangar", "", "Un registre jeté derrière le hangar"]]}
const RIVAUX := [["bar", "", "Un dessous de verre au Zinc"], ["fourriere", "", "La boîte à gants de leur voiture saisie"], ["kebab", "", "Un ticket griffonné à l’Istanbul Grill"], ["sport", "", "Le vestiaire de la salle de sport"], ["c_salon", "", "Un journal oublié chez le barbier"]]
## l'entrée de cette opération : clé -> [ce qu'il faut faire, comment, le lieu, le geste, ce que ça change]
const ACCES := {
	"badge": ["Récupère un badge du personnel", "Un employé fume sa cigarette dehors. Tiens E à côté de lui pour lui prendre son badge.", "Prendre le badge dans sa poche", "Badge en poche : la porte de service et la grille des coffres s’ouvriront sans bruit"],
	"tenue": ["Récupère une tenue du personnel", "Un sac de linge propre attend devant l’adresse indiquée.", "Prendre les tenues", "Tenues prises : dedans, personne ne se méfiera de vous tant que vous restez sans masque"],
	"complice": ["Mets un employé dans la poche", "Il attend au coin de la rue. Il lui faut une enveloppe.", "Glisser l’enveloppe : %s", "Marché conclu : il coupera les caméras à votre entrée, et l’alerte partira plus tard"]}
const OU_ACCES := {"badge": ["cafe", "kebab", "burger", "bar"], "tenue": ["laverie", "tailleur", "c_mode", "friperie"], "complice": ["c_resto", "c_hotel", "c_salon", "neon"]}
const PRIX := {"souveraine": 45000.0, "casinof": 35000.0, "raffinerie": 40000.0}

# ───── tirage : tout vient du numéro de l'opération
static func _r(l: String, n: int) -> int: return absi(hash("%s-%d-%d" % [l, int(Grand.op(l).get("g", 1)), n]))
static func fr(l: String) -> Array: return [] if not Grand.grand(l) else Grand.op(l).get("fr", []).map(func(i): return int(i))
static func lu(l: String, i: int) -> bool: return i in fr(l)
static func lire(l: String, i: int) -> void:
	var L := fr(l); if i in L: return
	L.append(i); Grand.op(l).fr = L
static func piste(l: String, i: int) -> Array:
	var L: Array = PISTES.get(l, RIVAUX); var a := _r(l, 10) % L.size(); return L[a] if i == 0 else L[(a + 1 + _r(l, 11) % (L.size() - 1)) % L.size()]
static func acces(l: String) -> String: return ACCES.keys()[_r(l, 12) % 3]
static func ou_acces(l: String) -> String: var L: Array = OU_ACCES[acces(l)]; return L[_r(l, 13) % L.size()]
static func prix(l: String) -> float: return float(PRIX.get(l, 15000.0))
static func obtenu(l: String) -> String: return str(Grand.op(l).get("acc", ""))
static func obtenir(l: String) -> void: Grand.op(l).acc = acces(l)

# ───── l'énigme : {code: "4827", f: [trois papiers : [titre, texte]]}
static func de(l: String) -> Dictionary: return fabriquer(_r(l, 1))
static func fabriquer(n: int) -> Dictionary:
	var g := RandomNumberGenerator.new(); g.seed = n; var d := func(a, b): return g.randi_range(a, b)
	match n % 6:
		0:   # une date, dans un ordre à trouver
			var j: int = d.call(1, 28); var m: int = d.call(1, 12); var inv: bool = g.randf() < 0.5; return {"code": ("%02d%02d" % [m, j]) if inv else ("%02d%02d" % [j, m]), "f": [
				["Carton d’invitation", "« Le directeur fête son anniversaire le %d du mois. Merci d’être discrets, il a horreur des surprises. »" % j], ["Mot d’une secrétaire", "« Il est né en %s, pas étonnant qu’il soit si têtu. Sa date de naissance lui sert à tout, même pour la grande porte. »" % MOIS[m - 1]],
				["Consigne du poste de garde", "« Rappel : code à quatre chiffres. %s. Un zéro devant quand il n’y a qu’un chiffre. »" % ("Le mois d’abord, le jour ensuite" if inv else "Le jour d’abord, le mois ensuite")]]}
		1:   # un nombre à l'envers, plus un
			var x: int = d.call(1023, 8976); while x % 10 == 0: x += 1
			var t := str(x); var e := t.reverse(); var k: int = d.call(1, 9 - int(e[0])) if int(e[0]) < 9 else 0; var c := str(int(e[0]) + k) + e.substr(1); return {"code": c, "f": [
				["Post-it collé sous un clavier", "« Code de la semaine : %s. Mais depuis lundi, ça ne marche plus tel quel… »" % t], ["Message du chef de la sécurité", "« Pour ceux qui notent le code sur un papier : maintenant il se lit à l’envers. Bien fait. »"],
				["Dernière consigne", "« Une fois le nombre retourné, %s. Et on brûle ce papier. »" % ("on ajoute %d au premier chiffre" % k if k else "on n’y touche plus")]]}
		2:   # quatre couleurs, un ordre
			var o := COULEURS.duplicate(); for i in range(3, 0, -1): var z: int = d.call(0, i); var w = o[i]; o[i] = o[z]; o[z] = w
			var v := {}; for q in COULEURS: v[q] = d.call(0, 9)
			var c := ""; for q in o: c += str(v[q])
			return {"code": c, "f": [["Inventaire des clés, page 1", "« Clé bleue : casier %d. Clé rouge : casier %d. »" % [v["bleu"], v["rouge"]]], ["Inventaire des clés, page 2", "« Clé noire : casier %d. Clé verte : casier %d. »" % [v["noir"], v["vert"]]],
				["Aide-mémoire du gardien-chef", "« Le code, c’est le numéro des casiers, dans l’ordre du drapeau de la maison : %s, %s, %s, %s. »" % o]]}
		3:   # deux nombres à additionner
			var a: int = d.call(1100, 4600); var b: int = d.call(1100, 4600); return {"code": str(a + b), "f": [["Fiche d’entretien de la porte", "« Numéro de série gravé dans l’acier : %d. »" % a], ["Contrat d’assurance", "« Police d’assurance n° %d, à garder sous clé. »" % b],
				["Carnet du serrurier", "« Le client voulait un code facile : la série de la porte plus le numéro de l’assurance. Je lui ai dit que c’était idiot. »"]]}
		4:   # les heures de ronde
			var h: int = d.call(20, 23); var m: int = 5 * d.call(1, 11); var p: int = 5 * d.call(1, 4); var t := h * 60 + m + p; return {"code": "%02d%02d" % [int(t / 60.0) % 24, t % 60], "f": [["Planning de nuit", "« Première ronde : %02d h %02d. »" % [h, m]], ["Note du chef d’équipe", "« La ronde a encore pris %d minutes de retard. C’est l’heure réelle qui compte, pas celle du planning. »" % p],
				["Consigne collée près de la porte", "« Le code du jour est l’heure à laquelle la première ronde est vraiment partie. Quatre chiffres. »"]]}
	var a: int = d.call(2, 9); var b: int = d.call(2, 9); var y: int = d.call(1902, 1989); return {"code": "%d%d%02d" % [a, b, y % 100], "f": [["Plan de table d’un déjeuner", "« Table %d pour le directeur, comme toujours. »" % a], ["Plaque de cuivre, photographiée", "« Maison fondée en %d. »" % y],
		["Lettre au successeur", "« Premier chiffre : ma table. Deuxième : le nombre de mes petits-enfants, ils sont %d. Et les deux derniers : ceux de l’année de fondation. »" % b]]}

# ───── ce que l'ordinateur du QG ajoute aux étapes
static func etapes(l: String) -> Array:
	var a := acces(l); var L := []
	for i in 2: var p := piste(l, i); L.append({"t": "Trouve le papier n° %d sur le code" % (i + 1), "h": p[2] + ". Approche-toi et tiens E.", "ou": "casino" if p[0] == "fosse" else p[0], "g": "piste%d" % i})
	L.append({"t": ACCES[a][0], "h": ACCES[a][1], "ou": ou_acces(l), "g": "acces"}); return L
## les papiers trouvés, lisibles : dans la page de la ville et au tableau du plan (txt : la fonction qui écrit une ligne)
static func montrer(p: Node, l: String, txt: Callable) -> void:
	var F: Array = de(l).f
	for i in 3:
		if not lu(l, i): txt.call(p, "Papier %d : pas encore trouvé" % (i + 1), 20, Hud.T3, Color(Hud.IVOIRE, 0.55)); continue
		var b := PanelContainer.new(); var s := StyleBoxFlat.new(); s.bg_color = Color(0.93, 0.89, 0.79); s.set_content_margin_all(16); b.add_theme_stylebox_override("panel", s); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; p.add_child(b); var v := VBoxContainer.new(); b.add_child(v)
		txt.call(v, F[i][0], 20, Hud.T2, Color(0.45, 0.16, 0.10)); var e := Label.new(); e.text = F[i][1]; e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; e.custom_minimum_size.x = 720; e.add_theme_font_override("font", Hud.T3); e.add_theme_font_size_override("font_size", 23); e.add_theme_color_override("font_color", Color(0.10, 0.09, 0.08)); v.add_child(e)
