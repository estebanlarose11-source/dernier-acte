class_name PagesSecours extends RefCounted
## Les gens qui répondent au commissariat, à l'hôpital et à la caserne. m : MenuVille.
var m: MenuVille
var jv: JeuVille
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func accueil() -> void:
	var S := jv.secours; var L := []
	match str(m.arg):
		"police":
			var x: float = jv.V.enquete.x
			L.append(["Vous avez quelque chose sur moi ?", "Savoir où en est ton dossier", func(): m.mot = "« Rien à votre nom. Bonne journée. »" if x < 8 else ("« On a votre nom dans une affaire. Restez joignable. »" if x < 40 else ("« L’inspecteur parle beaucoup de vous. » Dossier : %d sur 100." % int(x) if x < 75 else "« … Ne bougez pas, je vais chercher un collègue. » Dossier : %d sur 100." % int(x))); m.refaire()])
			L.append(["J’ai rendez-vous avec le lieutenant Costa", "Passer dans les bureaux", func(): S.rdv = true; m.mot = "« Costa ? Au fond à gauche, le bureau vitré. Allez-y. »"; m.refaire(), not S.rdv])
			L.append(["J’ai perdu mes papiers", "Faire la conversation", func(): m.mot = "« Prenez un ticket. Il y a trois heures d’attente. »"; m.refaire()])
			m._face("Agente Lemaire", "L’accueil", "« Bonjour. C’est pour une plainte ? »", L)
		"hopital":
			L.append(["Soignez-moi", "%s, santé à %d %%" % [Campagne.eur(Secours.SOIN), int(jv.V.sante)], func(): m.mot = "« Voilà. Et évitez les coups, à l’avenir. »" if S.soigner() else "« Il faut régler avant. »"; m.refaire(), S.peut_soin()])
			L.append(["Vous cherchez des ambulanciers ?", "Une garde, payée en argent propre", func(): S.commencer("ambulance"), jv.vie.etoiles == 0])
			L.append(["Une trousse à emporter", "Déjà les poches pleines" if int(jv.V.trousse) >= Sorties.TROUSSES else Campagne.eur(Sorties.TROUSSE), func(): m.mot = "« Tenez. Ça se garde au sec. »" if jv.sorties.trousse() else "« Non, il manque de l’argent. »"; m.refaire(), int(jv.V.trousse) < Sorties.TROUSSES])
			m._face("Inès", "L’infirmière d’accueil", "« Asseyez-vous, je m’occupe de vous. Qu’est-ce qui vous arrive ? »" if S.peut_soin() else "« Vous avez l’air en forme. Vous venez voir quelqu’un ? »", L, jv.V.sante / 100.0, Color("e05040"))
		"docteur":
			L.append(["Soignez-moi", "%s, santé à %d %%" % [Campagne.eur(Secours.SOIN), int(jv.V.sante)], func(): m.mot = "« C’est recousu. Pas de sport pendant une semaine. »" if S.soigner() else "« Voyez ça avec l’accueil. »"; m.refaire(), S.peut_soin()])
			L.append(["Vous n’avez rien vu", "Lui rappeler le secret médical", func(): m.mot = "« Une balle ? Quelle balle ? Vous êtes tombé dans l’escalier. »"; m.refaire()])
			m._face("Docteur Amrani", "Aux urgences", "« Encore vous. La ville ne dort jamais, hein. »", L)
		"caserne":
			var E := Secours.E(); L.append(["Je veux aider", "Une garde de pompier, payée en argent propre", func(): S.commencer("pompier"), jv.vie.etoiles == 0])
			L.append(["Ça brûle, en ce moment ?", "Savoir s’il y a un feu en ville", _feux])
			m._face("Chef Vasseur", "Il commande la garde", "« On manque de bras. Tu sais conduire un camion ? »" if int(E.feux) == 0 else "« Ah, te revoilà ! Déjà %d feu%s éteint%s grâce à toi. »" % [int(E.feux), "x" if E.feux > 1 else "", "s" if E.feux > 1 else ""], L)
func _feux() -> void:
	var f: Array = jv.V.scenes.filter(func(s): return s.k == "feu"); m.mot = "« %s. Si tu passes par là, prends une lance. »" % f[0].nom if f else "« Tout est calme. Touche du bois. »"
	if f: jv.gps = Vector3(f[0].x, 0, f[0].z)
	m.refaire()
func costa() -> void:
	var S := jv.secours; var L := []
	L.append(["Fais maigrir mon dossier", "%s, moins %d points" % [Campagne.eur(Secours.COSTA), int(Secours.ALLEGE)] if S.costa_libre() else "Reviens dans %d jours" % (int(Secours.E().costa) - int(jv.V.jour)), func(): m.mot = "« Quel dossier ? » Il glisse l’enveloppe sous une pile de papiers." if S.corrompre() else "« Reviens avec la somme. En liquide. »"; m.refaire(), S.costa_libre() and Empire.peut(Secours.COSTA)])
	L.append(["Où en est l’enquête ?", "Il a accès à tout", func(): var N: Array = jv.V.enquete.notes; m.mot = "« Dossier à %d sur 100. Dernière pièce : %s. »" % [int(jv.V.enquete.x), str(N[0][1]).to_lower() if N else "rien de solide"]; m.refaire()])
	L.append(["Et les scellés ?", "La salle au bout des cellules", func(): m.mot = "« De l’argent, de la came et des dossiers. Et un collègue qui fait sa ronde. Moi, je n’ai rien dit. »"; m.refaire()])
	m._face("Lieutenant Costa", "Un policier qui aime les enveloppes", "« Ferme la porte. Tu as cinq minutes. »", L, jv.V.enquete.x / 100.0, Hud.ROUGE)
