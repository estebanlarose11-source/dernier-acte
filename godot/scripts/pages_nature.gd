class_name PagesNature extends RefCounted
## Parler aux gens de la campagne et du quai : les trois fermiers, Gaspard le chasseur, Lucette la poissonnière. m : MenuVille, arg : la clé de Nature.GENS.
var m: MenuVille
var jv: JeuVille
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _dit(t: String) -> void: m.mot = t; m.refaire()
func page() -> void:
	var k := str(m.arg); var N := jv.nature; var L := []; var P: Array = jv.V.prises; var x := Nature.total(P, k); var g: Array = Nature.GENS[k]
	match k:
		"chasse":
			L.append(["Vendre ce que j’ai", "%d prise%s, %s : %s" % [P.size(), "s" if P.size() > 1 else "", Nature.kg(Nature.kilos(P)), Campagne.eur(x)] if P else "Tu n’as rien sur toi", func(): _vendre(k), not P.is_empty()])
			if "juxta" in Campagne.C.armes: L.append(["Vingt cartouches", "24 €. Il t’en reste %d" % (int(jv.armes.reste("juxta")[1]) + int(jv.armes.reste("juxta")[0])), func(): if N.cartouches(): _dit("« Ne les gaspille pas sur les arbres. »"), Empire.peut(24.0)])
			else: L.append(["Un fusil de chasse", "Verney-Carron, deux coups : %s" % Campagne.eur(Campagne.ARSENAL.juxta[0]), _fusil, Campagne.C.argent >= Campagne.ARSENAL.juxta[0]])
			L.append(["Où sont les bêtes ?", "Un conseil gratuit", func(): _dit(["« Le sanglier et le cerf restent sous les arbres. Le lièvre, en plein champ. Les canards, au bord de l’eau. »", "« Accroupis-toi, touche C, et avance doucement. En courant, ils t’entendent à cent mètres. »", "« Un sanglier blessé, ça charge. Garde ta deuxième cartouche. »", "« Au-dessus de quarante kilos, il faut la voiture à côté. »"][randi() % 4])])
			m._face(g[0], "Le camp de chasse", "« Salut. Fais voir ce que tu as attrapé. »" if P else "« Pose-toi. Ici on parle bas, sinon on mange des pâtes. »", L)
		"quai":
			var c := int(Nature.N(jv.V).canne); L.append(["Vendre ce que j’ai", "%d prise%s : %s" % [P.size(), "s" if P.size() > 1 else "", Campagne.eur(x)] if P else "Tu n’as rien sur toi", func(): _vendre(k), not P.is_empty()])
			if c < 2: L.append(["Une bonne canne", "%s : la ligne casse beaucoup moins" % Campagne.eur(Peche.BONNE), func(): if N.canne(2, Peche.BONNE): _dit("« Celle-là, même un silure ne la plie pas. »"), Empire.peut(Peche.BONNE)])
			if c < 1: L.append(["Je peux en emprunter une ?", "Gratuit, elle est vieille", func(): if N.canne(1, 0.0): _dit("« Garde-la, elle a cent ans. Le parapet est juste là. »")])
			L.append(["Ça mord en ce moment ?", "Un conseil gratuit", func(): _dit(["« Tôt le matin et le soir, ça mord deux fois plus. »", "« Quand il tire, laisse filer. Quand il souffle, mouline. »", "« Lance loin : les gros restent au milieu. »", "« Le silure, c’est la nuit. Et accroche-toi. »"][randi() % 4])])
			m._face(g[0], "Poissons et gibier, sur le quai", "« Tout frais ! Enfin, de ce matin. »", L)
		_:
			var n := N.reste(); L.append(["Tu as vu quelque chose de bizarre ?", "%s. Il reste %d endroit%s à trouver" % [Campagne.eur(Nature.TUYAU), n, "s" if n > 1 else ""] if n else "Tu connais déjà tout", func(): if not N.tuyau(): jv.sons.jouer("non"), n > 0 and Empire.peut(Nature.TUYAU)])
			L.append(["Belles bêtes", "Faire la conversation", func(): _dit({"bergerie": "« Elles redescendent en octobre. Moi, je ne redescends jamais. »", "mas": "« La rousse, c’est Joséphine. Elle comprend tout ce qu’on dit. »", "val": "« Les poules, ça va. C’est le renard qui me coûte cher. »"}[k])])
			L.append(["Où est-ce qu’on chasse ?", "Il montre la direction", func(): jv.gps = Terroir.la("chasse"); _dit("« Va voir Gaspard, au camp. C’est sur ta carte. »")])
			m._face(g[0], Terroir.S[k].n, {"bergerie": "« Tu t’es perdu ? Personne ne monte ici sans raison. »", "mas": "« Bonjour. Referme la barrière derrière toi. »", "val": "« Si c’est pour des œufs, il n’y en a plus. »"}[k], L)
func _vendre(k: String) -> void: var x: float = jv.nature.vendre(k); if x > 0: _dit("« Voilà : %s. Reviens quand tu veux. »" % Campagne.eur(x))
func _fusil() -> void:
	if not Campagne.acheter("juxta"): jv.sons.jouer("non"); return
	jv.armes.neuves(); jv.sons.jouer("meca"); jv.garder(); _dit("« Prends-en soin. Il a plus d’années que toi. »")
