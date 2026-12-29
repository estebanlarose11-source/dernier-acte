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
## parler au gérant : il raconte, on répond pendant qu'il parle ; les chiffres restent dans un coin
var _su := ""
var _accueil := ""
func _di(k: String, x: String) -> String: var T: Array = Nuits.DIT[Nuits.L[k].gerant][x]; return "« %s »" % T[randi() % T.size()]
func _salut(k: String) -> String:
	var X := Nuits.N(k)
	if int(X.ferme) > int(jv.V.jour): return "ferme"
	if Nuits.gens(k).is_empty(): return "vide"
	if X.regard > 55: return "police"
	if X.caisse > 6000: return "coffre"
	return "bien" if X.hier > 2500 else "normal"
func _aller(x: String, dit := "") -> void: _su = x; m.mot = dit; m.refaire()
func gestion() -> void:
	var k: String = m.arg; var D: Dictionary = Nuits.L[k]; var X := Nuits.N(k); var L2 := []; if m.neuve: _su = ""; _accueil = _di(k, _salut(k))
	m.infos = [["Dans le coffre", Campagne.eur(X.caisse)], ["La nuit dernière", Campagne.eur(X.hier)], ["Regard de la police", "%d %%" % int(X.regard), X.regard > 55]]
	var fin := ["C’est tout. Continue comme ça.", "", jv.fermer]; var ret := ["Autre chose…", "", func(): _aller("")]; var dit := _accueil
	match _su:
		"part":
			dit = _di(k, "part")
			for x in Nuits.PARTS: L2.append(["%d %%" % roundi(x * 100), {30: "Tout le monde t’adore, et reste", 40: "Un partage honnête", 50: "Le moral baisse chaque nuit"}[roundi(x * 100)] + ("  ·  en ce moment" if absf(X.part - x) < 0.01 else ""), func(): Nuits.regler(k, x); _aller("", _di(k, "part%d" % roundi(x * 100)))])
			L2.append(ret)
		"equipe":
			dit = _di(k, "equipe")
			for id in Nuits.gens(k): var q: Dictionary = Nuits.gens(k)[id]; if L2.size() < 7: L2.append(["%s  %s" % [q.n, "★".repeat(q.tal)], "%s · %s" % [Nuits.metier(k, q), Nuits.humeur(q).to_lower() if Nuits.present(q) else "en repos"], func(): m.ouvrir("nuit_gens", [k, id])])
			if Nuits.gens(k).size() < Nuits.places(k): L2.append(["Qui voudrait venir travailler ici ?", "%d place%s libre%s" % [Nuits.places(k) - Nuits.gens(k).size(), "s" if Nuits.places(k) - Nuits.gens(k).size() > 1 else "", "s" if Nuits.places(k) - Nuits.gens(k).size() > 1 else ""], func(): m.ouvrir("nuit_venue", k)])
			L2.append(ret)
		"mieux":
			dit = _di(k, "mieux")
			for a in Nuits.AM: var px := Nuits.prix_de(k, a); L2.append([Nuits.AM[a][0] + "  " + "●".repeat(int(X[a])) + "○".repeat(2 - int(X[a])), Nuits.AM[a][1] + ("  ·  " + Campagne.eur(px) if px > 0 else "  ·  au maximum"), func(): _ameliore(k, a), px > 0])
			if k == "rubis": L2.append(["Changer l’ambiance de la salle", "Lumières, plafond, sol, attractions", func(): m.ouvrir("nuit_amen", k)])
			L2.append(ret)
		_:
			if X.caisse >= 1.0: L2.append(["Je prends l’argent du coffre", Campagne.eur(X.caisse), func(): jv.soir.vider(); _aller("", _di(k, "pris"))])
			L2.append(["Parlons de ma part", "%d %% en ce moment" % roundi(X.part * 100), func(): _aller("part")]); L2.append(["Comment va l’équipe ?", "%d sur %d" % [Nuits.gens(k).size(), Nuits.places(k)], func(): _aller("equipe")]); L2.append(["On améliore la maison ?", "Décor, sécurité, discrétion", func(): _aller("mieux")]); L2.append(fin)
	m._face(D.gerant, D.n, dit, L2)
func _ameliore(k: String, a: String) -> void: var ok := Nuits.ameliorer(k, a); jv.sons.jouer("billets" if ok else "non"); _aller("mieux", _di(k, "fait" if ok else "pauvre"))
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
