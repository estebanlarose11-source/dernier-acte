class_name PagesGolf extends RefCounted
## Les gens du golf : l'accueil, le barman, la boutique, et le départ d'un trou. m : MenuVille.
var m: MenuVille
var jv: JeuVille
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func page() -> void:
	var P := jv.parcours; var J := Parcours.V(); var L := []; var ar := str(m.arg)
	if ar.begins_with("depart"):
		var i := int(ar.substr(6)); var px := P.prix(); var pt := Campagne.eur(px) if px > 0 else ("Tu es membre" if J.carte else "La nuit, personne ne surveille")
		L.append(["Je joue seul", pt, func(): _jouer(i, 0.0), px <= 0 or Empire.peut(px)])
		if Clubhouse.ouvert(): for x in [500.0, 2000.0, 10000.0]: L.append(["Contre Édouard, %s" % Campagne.eur(x), "Le moins de coups prend tout", func(): _jouer(i, x), Campagne.C.argent >= x + px])
		var r: int = J.trous.get(str(i), 0); m._face("Trou %d" % (i + 1), "Par %d, %d mètres%s" % [Golf.par(i), int(Golf.D.trous[i].m), "   Ton meilleur : %d" % r if r else ""], "Tu joues ce trou, puis les suivants tant que tu veux. " + ("Record sur les neuf trous : %d coups." % int(J.record) if J.record else "Personne n’a encore ta carte complète."), L); return
	if ar == "arret":      # Échap en pleine partie : on doit toujours pouvoir s'en aller
		L.append(["Reprendre la partie", "Trou %d" % (P.n + 1), jv.fermer]); L.append(["Arrêter de jouer", "Ranger les clubs et repartir à pied%s" % (". Les trous finis comptent pour la mise" if P.mise > 0 and P.marque else ""), func(): jv.fermer(); P.quitter()])
		L.append(["Menu du jeu", "Réglages, sauvegarde, quitter", func(): jv.ouvrir("pause")]); m._face("Golf de Montrevel", "Trou %d, %d coups" % [P.n + 1, P.coups], "On fait une pause ?", L); return
	match ar:
		"accueil":
			L.append(["Je voudrais jouer", "%s la partie" % Campagne.eur(Parcours.PRIX), func(): m.mot = "« Le premier départ est derrière le clubhouse. Les voiturettes sont au bout du parking. »"; jv.gps = Golf.depart(0); m.refaire()])
			L.append(["Devenir membre", "Tu l’es déjà" if J.carte else Campagne.eur(Parcours.CARTE) + ", et tu joues sans payer", func(): _carte(), not J.carte and Empire.peut(Parcours.CARTE)])
			L.append(["Vos membres dorment ici ?", "Faire la conversation", func(): m.mot = "« Six suites, au bout du couloir. Ils ferment rarement leur porte, on est entre gens bien. »"; m.refaire()])
			L.append(["Belles voitures, dehors", "Faire la conversation", func(): m.mot = "« Le voiturier garde toutes les clés ici, au tableau derrière moi. »"; m.refaire()])
			m._face("Apolline", "L’accueil du clubhouse", "« Bienvenue au golf de Montrevel. Vous êtes attendu ? »" if not J.carte else "« Ravie de vous revoir ! Le parcours est superbe ce matin. »", L)
		"bar":
			L.append(["Un verre", "30 €", func(): _verre(), Empire.peut(30.0)])
			L.append(["Il y a du beau monde", "Écouter ce qu’il raconte", func(): m.mot = ["« Le directeur garde la clé des coffres dans son bureau. À la place du mort, elle serait mieux gardée. »", "« Les membres laissent tout là-bas : les montres, les lingots… Moi, je sers les glaçons. »", "« La nuit, il n’y a qu’un gardien. Et il passe surtout devant le bar. »"][randi() % 3]; m.refaire()])
			L.append(["Qui est Édouard ?", "Savoir contre qui on joue", func(): m.mot = "« Il joue tous les jours et il parie toujours. Attends-le à un départ, il ne refuse jamais. »"; m.refaire()])
			m._face("Anselme", "Le barman", "« Qu’est-ce que je vous sers ? »", L)
		"boutique":
			for i in range(1, Parcours.SERIES.size()): var q: Array = Parcours.SERIES[i]; L.append([q[0], "Tu les as" if int(J.serie) >= i else "%s, tape plus droit et plus loin" % Campagne.eur(q[1]), func(): _serie(i), int(J.serie) < i and Empire.peut(q[1])])
			m._face("Hugo", "La boutique du golf", "« Un bon club, c’est trois coups de moins. Tu joues avec : %s. »" % Parcours.SERIES[int(J.serie)][0].to_lower(), L)
func _jouer(i: int, x: float) -> void: if not jv.parcours.commencer(i, x): jv.sons.jouer("non")
func _carte() -> void: if Empire.payer(Parcours.CARTE, true): Parcours.V().carte = true; jv.sons.jouer("caisse"); m.mot = "« Félicitations, et bienvenue parmi nous. »"; jv.garder(); m.refaire()
func _serie(i: int) -> void: if Empire.payer(Parcours.SERIES[i][1], true): Parcours.V().serie = i; jv.sons.jouer("caisse"); m.mot = "« Excellent choix. »"; jv.garder(); m.refaire()
func _verre() -> void: if Empire.payer(30.0): jv.sons.jouer("eau"); jv.V.sante = minf(100, jv.V.sante + 10); m.mot = "« À votre santé. »"; m.refaire()
