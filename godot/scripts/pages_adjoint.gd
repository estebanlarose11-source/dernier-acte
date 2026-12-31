class_name PagesAdjoint extends PagesSoc
## Parler à son adjoint : l'alerte en cours et ce qu'on y répond, ce qu'il demande, ses messages, ses réglages. La même page au téléphone, sur l'ordinateur et quand on le rencontre au QG. Règles : adjoint.gd, alertes.gd.
var partir := Callable()      # la ville : tracer la route jusqu'à l'alerte
func _alerte(v: Node) -> void:
	var a := Alertes.E(); if a.is_empty(): return
	var D: Array = Alertes.T[a.t]; var b := _c(v, Color(0.45, 0.13, 0.10, 0.80)); _t(b, "ALERTE ORGANISATION", 18, Hud.T2, ROUGE); _t(b, D[0], 34, Hud.T1); _paire(b, "Concerne", str(a.n)); _paire(b, "Niveau de menace", Alertes.danger(), Hud.OR if a.sev < 3 else ROUGE)
	if a.g: _paire(b, "Derrière", Bandes.GANGS[a.g].n, Color(Bandes.GANGS[a.g].coul).lightened(0.3))
	_paire(b, "Temps disponible", "%d minutes" % Alertes.reste(), Hud.OR); _t(b, "Si on laisse faire : %s." % (str(D[6]).left(1).to_lower() + str(D[6]).substr(1)), 19, null, Color(1, 1, 1, 0.85))
	if a.mode in ["adj", "pnj"]: _t(b, "%s est sur place. Réponse dans %d minutes." % [Adjoint.nom() if a.mode == "adj" else "L’équipe", Alertes.minutes(float(a.res) - Empire.temps())], 21, Hud.T2, Hud.OR); return
	if a.mode == "moi": _t(b, "%s y va. Tout le monde peut venir." % a.par, 21, Hud.T2, Hud.OR)
	var g := _grille(b, 2); _b(g, "J’y vais" + (" avec mes amis" if Reseau.a_plusieurs() else ""), func(): Alertes.y_aller(); sons.jouer("ok"); mot = "En route."; (partir.call() if partir.is_valid() else refaire.call()), true, Color("2c6a3c"))
	_b(g, "Envoyer %s : %d %%" % [Adjoint.nom().get_slice(" ", 0) if Adjoint.la() else "un adjoint", roundi(Alertes.chance("adj") * 100)], func(): _dire(Alertes.envoyer("adj"), "En route."), Alertes.peut("adj"))
	var x := Alertes.prix("pnj"); _b(g, "Envoyer une équipe : %d %%, %s" % [roundi(Alertes.chance("pnj") * 100), Campagne.gros(x)], func(): _dire(Alertes.envoyer("pnj"), "Ils partent."), Alertes.peut("pnj"))
	if D[4]: _b(g, "Négocier : %s" % Campagne.gros(Alertes.prix("nego")), func(): _dire(Alertes.negocier(), "C’est réglé."), Alertes.peut("nego"))
	_b(g, "Laisser faire", func(): Alertes.ignorer(); sons.jouer("ferme"); mot = "Comme tu voudras."; refaire.call(), true, Color(1, 1, 1, 0.08))
func tout(v: Node, large: float) -> void:
	W = large; if qui: fiche(v, large); return
	if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	_alerte(v); if not Adjoint.la(): _nommer(v)
	else: _lui(v)
	if Alertes.peut_reprendre(): var r := _c(v, Color(Hud.OR, 0.13)); var R: Dictionary = Alertes.S().recup; _t(r, "Reprendre ce qui est à nous", 24, Hud.T1, Hud.OR); _t(r, "« %s » gardent nos affaires devant chez eux. Encore %d heures avant qu’ils les vendent." % [Bandes.GANGS[R.g].n, ceili(float(R.fin) - Empire.temps())], 19); _b(_rang(r), "On y va", func(): var ok := Alertes.reprendre(); sons.jouer("ok" if ok else "non"); (partir.call() if ok and partir.is_valid() else refaire.call()), true, Color("2c6a3c"))
	_reglages(v)
	if Alertes.S().hist: var h := _c(v); _t(h, "Ce qui est arrivé", 22, Hud.T2, Hud.OR); for q in Alertes.S().hist.slice(0, 8): _t(h, "Jour %d, %s : %s" % [int(q[0]), str(q[1]).to_lower(), q[2]], 18, null, VERT if q[3] else ROUGE)
func _nommer(v: Node) -> void:
	var b := _c(v); _t(b, "Pas encore d’adjoint", 28, Hud.T1)
	if not Adjoint.assez(): _t(b, "Tu peux tout surveiller toi-même pour l’instant. À partir de %d affaires (entreprises, coins, ateliers, club), tu auras besoin de quelqu’un : tu en tiens %d." % [Adjoint.ASSEZ, Adjoint.affaires()], 20); return
	var L := Salaries.L().keys().filter(func(i): return Salaries.L()[i].ou != "ailleurs"); _t(b, "Choisis quelqu’un de confiance parmi tes employés. Il quittera son poste pour tout surveiller avec toi." if L else "Il te faut d’abord un employé : embauche quelqu’un dans l’application Entreprises, puis nomme-le ici.", 20)
	L.sort_custom(func(x, y): return _note_(x) > _note_(y)); var g := _grille(v, 2 if W > 900 else 1)
	for id in L.slice(0, 6): var q: Dictionary = Salaries.L()[id]; var c := _c(g); var h := _rang(c); Images.cadre(h, Salaries.photo(q), 86, 86); var w := VBoxContainer.new(); w.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(w); _t(w, q.n, 23, Hud.T2); _t(w, "%s, bureau %d %%, fidèle à %d %%" % [Salaries.GRADES[int(q.gr)], roundi(float(q.co.gestion) * 100), int(q.loy)], 18, null, Color(1, 1, 1, 0.7)); _b(h, "Nommer", func(): var ok := Salaries.placer(id, "adjoint"); if ok: Salaries.poste(id, "gestion"); q.sal = maxf(q.sal, snappedf(Salaries.juste(q) * 1.6, 5.0)); Adjoint.dire("Merci de ta confiance, patron. Je t’appelle s’il se passe quelque chose."); _dire(ok, "%s est ton bras droit." % q.n, "Pas possible"), true, Color("2c6a3c"))
static func _note_(i: String) -> float: var q: Dictionary = Salaries.L()[i]; return float(q.co.gestion) + float(q.x) * 0.5 + q.loy / 200.0 + 0.2 * int(q.gr)
func _lui(v: Node) -> void:
	var q := Adjoint.fiche(); var b := _c(v, Color(0.12, 0.26, 0.34, 0.75)); var h := _rang(b); Images.cadre(h, Salaries.photo(q), 120, 120); var w := VBoxContainer.new(); w.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(w); _t(w, q.n, 32, Hud.T1); _t(w, "Ton bras droit depuis le jour %d" % int(q.jd), 19, null, Color(1, 1, 1, 0.7)); _paire(w, "Efficacité", "%d %%" % roundi(minf(1.0, Adjoint.talent()) * 100)); _paire(w, "Fidélité", "%d sur 100" % int(q.loy)); _b(_rang(b), "Sa fiche, le remplacer", func(): qui = Adjoint.qui(); refaire.call())
	var m = Adjoint.A().mis; if m is Dictionary: var z := _c(v, Color(Hud.OR, 0.13)); _t(z, "Il te demande", 19, null, Hud.OR); _t(z, Adjoint.MISSIONS[m.k][3], 24, Hud.T1); _t(z, "Encore %d à faire, sans obligation. L’équipe et la réputation y gagnent." % Adjoint.reste(), 18, null, Color(1, 1, 1, 0.75))
	var S: Array = Adjoint.A().sms; _t(v, "Ses messages", 24, Hud.T1, Hud.OR); if S.is_empty(): _t(v, "Rien pour l’instant.", 19)
	for i in mini(S.size(), 12):
		var x: Array = S[i]; var c := _c(v, Color(0.42, 0.14, 0.11, 0.6) if x[2] == "bad" else Color(0.12, 0.23, 0.34, 0.85)); _t(c, x[1], 20, Hud.T3); _t(c, Adjoint.quand(float(x[0])) + ("  ·  accepté" if x[2] == "oui" else ("  ·  refusé" if x[2] == "non" else "")), 16, null, Color(1, 1, 1, 0.55))
		if x[3] is Dictionary: var d: Dictionary = x[3]; var r := _rang(c); var p := Adjoint.prix(d); _b(r, Adjoint.OUI[x[3].q] + ("   " + Campagne.gros(p) if p > 0 else ""), func(): _dire(Adjoint.repondre(i, true, d), "C’est fait.", "Ce n’est plus possible, ou il manque de l’argent"), p <= 0 or Empire.peut(p), Color("2c6a3c")); _b(r, "Non", func(): Adjoint.repondre(i, false, d); sons.jouer("clic"); refaire.call())
	Adjoint.lire()
func _reglages(v: Node) -> void:
	var b := _c(v); _t(b, "Ce qui peut arriver à l’empire", 22, Hud.T2, Hud.OR); _t(b, "Attaques, pannes, disputes. Jamais pendant un gros braquage, l’histoire ou une poursuite, et une seule à la fois.", 18, null, Color(1, 1, 1, 0.7)); var S := Alertes.S(); var hote := Reseau.role != "invite"; var r := _rang(b)
	for i in 4: _b(r, Alertes.FREQ[i], func(): S.freq = i; Campagne.garder(); sons.jouer("clic"); refaire.call(), hote, Color(BLEU, 0.55) if int(S.freq) == i else Color(1, 1, 1, 0.10))
	if Adjoint.la(): for q in [["auto", S, "Il part tout seul quand on est attaqué"], ["soucis", Adjoint.A(), "Il règle seul les petits soucis des entreprises"]]: _b(b, "%s : %s" % [q[2], "oui" if q[1][q[0]] else "non"], func(): q[1][q[0]] = not q[1][q[0]]; Campagne.garder(); sons.jouer("clic"); refaire.call(), hote, Color(0.18, 0.42, 0.26, 0.8) if q[1][q[0]] else Color(1, 1, 1, 0.10))
	if not hote: _t(b, "C’est l’hôte qui règle ça.", 17, null, Color(1, 1, 1, 0.55))
