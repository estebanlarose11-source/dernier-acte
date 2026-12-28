class_name PagesNuits extends RefCounted
## Les pages de l'étage du casino et du Rubis : acheter, gérer, accueillir, parler. m : MenuVille.
var m: MenuVille
var jv: JeuVille
const L := MenuVille.L
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _petit(p: Node, t: String, w := L - 70) -> void: m._txt(p, t, 21, null, Color(Hud.IVOIRE, 0.8), w)
func vente() -> void:
	var k: String = m.arg; var D: Dictionary = Nuits.L[k]; var v := m._page(D.n, D.d); var b := m._boite(v)
	_petit(b, "Tout le monde ici est majeur, vient par choix et garde sa part. Traite bien ton équipe et la maison tourne toute seule : prends trop, et ils s’en vont."); m._couple(b, "Ouvert", "de %d h à %d h" % [int(D.de), int(D.a)]); m._couple(b, "Une personne rapporte", "jusqu’à %s de l’heure" % Campagne.eur(D.tarif * 1.5))
	b = m._boite(v, Color(Hud.OR, 0.12)); _petit(b, "Attention : la police regarde ce genre d’adresse. La discrétion s’achète aussi."); m._achat(b, "Acheter", D.prix, func(): return _achete(k))
func _achete(k: String) -> bool:
	if not Nuits.acheter(k): return false
	jv.fermer.call_deferred(); jv.sons.jouer("sting"); jv.hud.carte(Nuits.L[k].n, "C’est à toi", "%s t’attend à l’intérieur" % Nuits.L[k].gerant); return true
func gestion() -> void:
	var k: String = m.arg; var D: Dictionary = Nuits.L[k]; var X := Nuits.N(k); var v := m._page(D.gerant, "« Bonsoir, patron. Voilà où on en est. »"); var b := m._boite(v)
	m._couple(b, "Dans le coffre", Campagne.eur(X.caisse), Hud.OR); m._couple(b, "La nuit dernière", Campagne.eur(X.hier)); m._couple(b, "Depuis le début", Campagne.gros(X.total + X.nuit)); m._couple(b, Nuits.ambiance(k), "%d sur 100" % int(X.regard), Hud.ROUGE.lightened(0.3) if X.regard > 55 else Hud.IVOIRE); m._jauge(b, X.regard / 100.0, Hud.ROUGE)
	if int(X.ferme) > int(jv.V.jour): m._txt(b, "Fermé par la police jusqu’à demain" if int(X.ferme) - int(jv.V.jour) == 1 else "Fermé par la police pour deux jours", 22, Hud.T2, Hud.ROUGE.lightened(0.3))
	b = m._boite(v); m._txt(b, "Ta part", 26, Hud.T2, Hud.OR); var h := m._ligne(b); for x in Nuits.PARTS: var z := m._b(h, "%d %%" % roundi(x * 100), func(): Nuits.regler(k, x); m.refaire(), absf(X.part - x) > 0.01, 23); z.tooltip_text = ""
	_petit(b, {30: "Tout le monde t’adore, et reste.", 40: "Un partage honnête. Personne ne se plaint.", 50: "Ça gronde : le moral baisse chaque nuit."}[roundi(X.part * 100)])
	b = m._boite(v); m._txt(b, "L’équipe : %d sur %d" % [Nuits.gens(k).size(), Nuits.places(k)], 26, Hud.T2, Hud.OR)
	for id in Nuits.gens(k): var q: Dictionary = Nuits.gens(k)[id]; h = m._ligne(b); m._etire(m._txt(h, "%s, %s %s · %s" % [q.n, Nuits.metier(k, q).to_lower(), "★".repeat(q.tal), Nuits.humeur(q).to_lower() if Nuits.present(q) else "en repos"], 21, null, Hud.IVOIRE, 540)); m._b(h, "Voir", func(): m.ouvrir("nuit_gens", [k, id]), true, 21)
	m._b(b, "Accueillir quelqu’un", func(): m.ouvrir("nuit_venue", k), Nuits.gens(k).size() < Nuits.places(k))
	if k == "rubis": m._b(b, "Aménager le club : ambiance, plafond, sol", func(): m.ouvrir("nuit_amen", k))
	for a in Nuits.AM:
		var A: Array = Nuits.AM[a]; var n := int(X[a]); b = m._boite(v); m._txt(b, A[0], 26, Hud.T2); _petit(b, A[1] + ("" if a != "deco" else " (%d places)" % Nuits.places(k))); m._jauge(b, n / 2.0); var px := Nuits.prix_de(k, a)
		if px > 0: m._achat(b, "Améliorer", px, Nuits.ameliorer.bind(k, a))
		else: m._txt(b, "Au maximum", 21, Hud.T2, Hud.OR)
func amenager() -> void:
	var v := m._page("Aménager Le Rubis", "Tu paies une fois, puis tu changes quand tu veux. Chaque nouveauté attire plus de monde : +3 % de recette."); m._txt(v, "Le club rapporte %d %% de plus" % roundi((Nuits.charme("rubis") - 1.0) * 100), 24, Hud.T2, Hud.OR)
	for q in Nuits.AMEN:
		var A: Array = Nuits.AMEN[q]; var b := m._boite(v); m._txt(b, A[0], 26, Hud.T2, Hud.OR)
		for i in A[1].size():
			var O: Array = A[1][i]; var pris: bool = Nuits.en_plus(i) if q == "plus" else Nuits.choix(q) == i; var h := m._ligne(b)
			if q == "amb": for c in O[2]: var r := ColorRect.new(); r.color = c; r.custom_minimum_size = Vector2(22, 22); r.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(r)
			m._etire(m._txt(h, O[0], 22, null, Hud.IVOIRE, 330)); m._b(h, ("Enlever" if q == "plus" else "En place") if pris else ("Choisir" if Nuits.paye(q, i) else Campagne.eur(O[1])), func(): _poser(q, i), not pris or q == "plus", 21)
	m._b(v, "Retour", func(): m.ouvrir("nuits", "rubis"))
func _poser(q: String, i: int) -> void:
	if not Nuits.amenager(q, i): m.mot = "Pas assez d’argent."; jv.sons.jouer("non")
	else: jv.sons.jouer("ok"); jv.soir.rebatir()
	m.refaire()
func venue() -> void:
	var k: String = m.arg; var v := m._page("Qui se présente ?", "Trois personnes par jour, qui viennent d’elles-mêmes. Tu proposes, elles décident."); var plein := Nuits.gens(k).size() >= Nuits.places(k); if plein: m._txt(v, "Plus de place : améliore le décor.", 23, Hud.T4, Hud.OR)
	for q in Nuits.candidats(k): var b := m._boite(v); m._txt(b, "%s, %d ans, %s %s" % [q.n, q.age, Nuits.metier(k, q).to_lower(), "★".repeat(q.tal)], 28, Hud.T2); _petit(b, q.mot + "."); m._achat(b, "Se mettre d’accord, une avance", Nuits.avance(q), Nuits.accueillir.bind(k, q), not plein)
	m._b(v, "Retour", func(): m.ouvrir("nuits", k))
func parler() -> void:
	var k: String = m.arg[0]; var id: String = m.arg[1]; var q: Dictionary = Nuits.gens(k).get(id, {}); if q.is_empty(): jv.fermer.call_deferred(); return
	var dit: String = "« %s »" % ("Je ne partirais pour rien au monde." if q.moral > 85 else ("Ça va bien. Les clients sont corrects, la maison aussi." if q.moral > 60 else ("On fait aller. Tu pourrais passer plus souvent." if q.moral > 40 else ("On m’a proposé une place ailleurs. J’y réfléchis." if q.moral > 20 else "C’est ma dernière semaine, je crois.")))); var L2 := [["Tiens, une prime", Campagne.eur(500), func(): m.mot = "« Merci, patron. Ça compte. »" if Nuits.prime(k, id) else ""; jv.sons.jouer("billets"); m.refaire(), Empire.peut(500.0)]]
	if Nuits.present(q): L2.append(["Prends ta soirée", "Payé en repos : le moral remonte", func(): Nuits.reposer(k, id); jv.fermer(); jv.dire("%s rentre se reposer" % q.n, "ok")])
	L2.append(["Comment vont les affaires ?", "", func(): m.mot = "« Depuis que je suis là, j’ai mis %s de côté. »" % Campagne.eur(q.gagne); m.refaire()]); L2.append(["On s’arrête là", "Chacun reprend sa route", func(): Nuits.partir(k, id); jv.fermer(); jv.dire("%s te serre la main et s’en va" % q.n, "aide"), true, true])
	m._face(q.n, "%s %s · %d ans · %s" % [Nuits.metier(k, q), "★".repeat(q.tal), q.age, Nuits.humeur(q).to_lower()], dit, L2, q.moral / 100.0)
## quelqu'un qui arrive : on se présente, on répond à ses questions, et c'est elle (ou lui) qui décide de monter
func artiste() -> void:
	var v := Vols.de(str(m.arg)); if v.is_empty(): jv.fermer.call_deferred(); return
	var f: bool = "Female" in v.q.mod; var route: bool = v.etat == "route"; var qui: String = Vols.STARS[int(v.q.star)][1] if Vols.star(v) else ("danseuse" if f else "danseur"); var L2 := []
	if route: L2.append(["On y va", "Le Rubis nous attend", jv.fermer])
	else: L2.append(["Ma voiture est devant", "Tu l’emmènes au Rubis", func(): jv.gare.emmener(v.id); jv.fermer()])
	L2.append(["Tu connais les conditions ?", "Le contrat", func(): m.mot = "« Je les ai lues trois fois. Ma part, mes horaires, ma loge fermée à clé, un billet de retour quand je veux. Et mes papiers restent dans mon sac. »"; m.refaire()])
	L2.append(["Rien ne t’oblige, tu sais", "Laisser le choix", func(): m.mot = "« Je sais. C’est pour ça que je suis là : personne ne m’a poussé%s. »" % ("e" if f else ""); m.refaire()])
	L2.append(["Finalement, non", "Le billet de retour est payé", func(): jv.gare.laisser(v.id, true); jv.fermer(), true, true])
	m._face(v.q.n, "%s · vol %s de %s" % [qui.capitalize(), v.vol, v.de], "« Alors, on y va ? »" if route else "« C’est toi qui viens du Rubis ? %s. Le vol était %s. »" % [v.q.n, ["long", "calme", "plein", "en retard"][hash(v.id) % 4]], L2)
func client() -> void:
	var k: String = m.arg; var X := Nuits.N(k); if X.affaire == null or not Nuits.gens(k).has(X.affaire.id): jv.fermer.call_deferred(); return
	var f := func(c: String) -> void: var t := Nuits.regler_client(k, c); jv.fermer(); jv.sons.jouer("ok"); jv.dire(t, "or" if Nuits.N(k).affaire == null else "bad")
	m._face("Un client", "Il refuse de partir, et %s en a assez" % Nuits.gens(k)[X.affaire.id].n, "« Moi je paie, moi. Je reste tant que je veux. »", [["Dehors. Maintenant.", "Ferme. On en parlera un peu", f.bind("dehors")], ["Tiens, ton argent. Au revoir", Campagne.eur(300) + ", sans bruit", f.bind("payer"), Empire.peut(300.0)], ["Je sais qui tu es", "Il paie, ou il se fâche", f.bind("nom"), true, true]], -1.0, Hud.ROUGE.lightened(0.2))
