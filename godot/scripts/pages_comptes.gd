class_name PagesComptes extends RefCounted
## L'application Banque : ses comptes, les virements, les cadeaux, la caisse du gang et les relevés. La même au téléphone (étroite) et sur l'ordinateur du QG (large). Les règles sont dans comptes.gd.
static var page := ""; static var vers := -1; static var sorte := false; static var demande := {}      # demande : ce qu'il faut confirmer
var sons; var refaire: Callable; var W := 500.0; var champ := ""; var mot := ""
func _init(s, r: Callable) -> void: sons = s; refaire = r
func aller(p: String) -> void: page = p; demande = {}; mot = ""; champ = ""; refaire.call()
func _c(p: Node, c := Color(1, 1, 1, 0.07)) -> VBoxContainer: var a := PanelContainer.new(); a.add_theme_stylebox_override("panel", Mobile.st(c, 14, 18, 14)); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(a); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); a.add_child(v); return v
func _t(p: Node, x: String, z := 20, f: Font = null, c := Color.WHITE) -> Label: var l := Label.new(); l.text = x; l.add_theme_font_override("font", f if f else Hud.T3); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(l); return l
func _b(p: Node, t: String, f: Callable, ok := true, c := Color(1, 1, 1, 0.14)) -> Button:
	var b := Button.new(); b.text = t; b.disabled = not ok; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", 20); for q in [["normal", c], ["hover", c.lightened(0.2)], ["pressed", c.darkened(0.2)], ["disabled", Color(1, 1, 1, 0.04)], ["focus", Color(0, 0, 0, 0)]]: b.add_theme_stylebox_override(q[0], Mobile.st(q[1], 9, 14, 8))
	b.pressed.connect(func(): sons.jouer("clic"); f.call()); p.add_child(b); return b
func _rang(p: Node) -> HFlowContainer: var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 8); h.add_theme_constant_override("v_separation", 8); h.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.add_child(h); return h
func _solde(p: Node, n: String, x: float, d: String, fond: Color, c: Color) -> VBoxContainer: var b := _c(p, fond); _t(b, n, 19, null, Color(1, 1, 1, 0.7)); _t(b, Campagne.eur(x), 38, Hud.T1, c); _t(b, d, 17, null, Color(1, 1, 1, 0.62)); return b
func montrer(v: Node, large: float) -> void:
	W = large; if demande: _confirmer(v); return
	if page: _b(_rang(v), "‹  Mes comptes", aller.bind(""))
	if mot: _t(_c(v, Color(Hud.OR, 0.16)), mot, 20, Hud.T2, Hud.OR)
	match page:
		"": _comptes(v)
		"virer": _virer(v)
		"cadeau": _cadeau(v)
		"caisse": _caisse(v)
		"releve": _releve(v)
func _comptes(v: Node) -> void:
	var g: Container = VBoxContainer.new(); if W > 900: g = GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("separation", 10); v.add_child(g); var seul := not Reseau.a_plusieurs()
	_solde(g, "Billets cachés, argent sale", Campagne.C.argent, "Place dans ton coffre : %s" % Campagne.eur(Campagne.coffre()), Color("17352f"), Hud.OR)
	if not seul or Comptes.compte() > 0: _solde(g, "Ton compte, argent propre", Comptes.compte(), "À toi seul : loyers, ventes, virements reçus", Color("152c42"), Color("8fd0ff"))
	var b := _solde(g, "Compte en banque" if seul and Comptes.compte() <= 0 else "Compte du gang, argent propre", Empire.V().propre, "Argent propre : personne ne demande d’où il vient", Color("2a2140"), Color("c8b0ff")); if float(Comptes.K().sale) > 0: _t(b, "Et %s en billets dans la caisse" % Campagne.eur(Comptes.K().sale), 18, Hud.T2, Hud.OR)
	if Comptes.recus: _recu(v)
	var h := _rang(v); _b(h, "Virement", aller.bind("virer"), not seul); _b(h, "Offrir", aller.bind("cadeau"), not seul); _b(h, "Caisse du gang", aller.bind("caisse")); _b(h, "Relevé", aller.bind("releve")); if seul: _t(v, "Virements et cadeaux : quand un ami a rejoint ta partie.", 17, null, Color(1, 1, 1, 0.5))
	var O: Dictionary = Empire.V().get("offres", {}); for k in O: if O[k].e == "attend": var c := _c(v); _t(c, "Proposé à %s : %s" % [O[k].a, Comptes.titre(O[k].s, O[k].d)], 20, Hud.T2); _b(_rang(c), "Annuler le cadeau", func(): Comptes.annuler(k); refaire.call())
func _recu(v: Node) -> void:
	var q: Dictionary = Comptes.recus[0]; var b := _c(v, Color(Hud.OR, 0.20)); _t(b, "%s t’offre" % q.n, 19, null, Hud.OR); _t(b, Comptes.titre(q.s, q.d), 28, Hud.T1); var h := _rang(b); _b(h, "Accepter", func(): Comptes.repondre(true); refaire.call(), true, Color("2c6a3c")); _b(h, "Non merci", func(): Comptes.repondre(false); refaire.call())
## à qui : les joueurs présents
func _qui(v: Node) -> bool:
	var A := Reseau.amis.values(); if A.is_empty(): _t(v, "Personne d’autre dans la partie pour l’instant.", 21, Hud.T4); return false
	if not A.any(func(a): return int(a.i) == vers): vers = int(A[0].i)
	var h := _rang(v); for a in A: _b(h, a.n, func(): vers = int(a.i); refaire.call(), true, Color(Reseau.COUL[a.i], 0.55) if int(a.i) == vers else Color(1, 1, 1, 0.10))
	return true
## saisir un montant : au clavier, ou avec les raccourcis
func _montant(p: Node, max_: float, dit: String, f: Callable) -> void:
	var h := _rang(p); var e := LineEdit.new(); e.text = champ; e.placeholder_text = "Montant"; e.max_length = 14; e.custom_minimum_size = Vector2(220, 46); e.add_theme_font_override("font", Hud.T2); e.add_theme_font_size_override("font_size", 26); h.add_child(e)
	var bt: Button = _b(h, dit, func(): var x := lire(champ); if x >= 1 and x <= max_: f.call(x), false, Color(Hud.OR).darkened(0.3)); var maj := func(): var x := lire(champ); bt.disabled = x < 1 or x > max_; e.add_theme_color_override("font_color", Color("ff9a86") if x > max_ else Color.WHITE)
	e.text_changed.connect(func(t): champ = t; maj.call()); e.text_submitted.connect(func(_t2): if not bt.disabled: bt.pressed.emit())
	var r := _rang(p); for x in [100.0, 10000.0, 100000.0, 1000000.0]: _b(r, Campagne.gros(x), func(): champ = str(int(x)); e.text = champ; maj.call(), max_ >= x)
	_b(r, "Tout", func(): champ = str(int(max_)); e.text = champ; maj.call(), max_ >= 1); maj.call()
static func lire(t: String) -> float:      # « 12 500 € » se lit aussi ; un signe moins ou une lettre : rien
	var s := t.replace(" ", "").replace("\u00a0", "").replace("€", ""); return floorf(float(s)) if s.is_valid_int() and not s.begins_with("-") and not s.begins_with("+") else 0.0
func _sale_ou_propre(v: Node, noms: Array) -> void: var h := _rang(v); for i in 2: _b(h, noms[i], func(): sorte = i == 1; refaire.call(), true, Color(Hud.OR if i == 0 else Color("8fd0ff"), 0.45) if sorte == (i == 1) else Color(1, 1, 1, 0.08))
func _virer(v: Node) -> void:
	_t(v, "Virement", 34, Hud.T1); if not _qui(v): return
	var b := _c(v); _sale_ou_propre(b, ["Billets", "Compte propre"]); var x := Comptes.compte() if sorte else float(Campagne.C.argent); _t(b, "Disponible : %s" % Campagne.eur(x), 21, Hud.T2, Color("8fd0ff") if sorte else Hud.OR)
	_montant(b, floorf(x), "Envoyer", func(y): demande = {"t": "Envoyer %s à %s ?" % [Campagne.eur(y), Reseau.nom_de(vers)], "d": "En argent propre, sur son compte." if sorte else "En billets, dans son coffre. Ce qui n’y tient pas te revient.", "f": func(): return Comptes.virer(vers, y, sorte), "ok": "%s envoyés à %s" % [Campagne.eur(y), Reseau.nom_de(vers)]}; refaire.call())
	_t(v, "Pour offrir une voiture ou un logement :", 18, null, Color(1, 1, 1, 0.6)); _b(_rang(v), "Offrir quelque chose", aller.bind("cadeau"))
func _cadeau(v: Node) -> void:
	_t(v, "Offrir", 34, Hud.T1); if not _qui(v): return
	var qui := Reseau.nom_de(vers); _t(v, "L’autre doit accepter. Tout suit : couleur, pièces, moteur, état. Et toi, tu ne l’as plus.", 18, null, Color(1, 1, 1, 0.65)); var V := Empire.V()
	_t(v, "Tes véhicules", 24, Hud.T2, Hud.OR); if V.garage.is_empty(): _t(v, "Aucun.", 19, Hud.T4)
	for i in V.garage.size():
		var q: Dictionary = V.garage[i]; var non := Comptes.bloque_auto(i); var b := _c(v); _t(b, Auto.CAT[q.m][0], 22, Hud.T2); _t(b, "État %d %%, %s, vaut %s" % [roundi(float(q.get("etat", 1.0)) * 100), Garages.nom(str(q.get("ou", ""))).to_lower(), Campagne.eur(Auto.CAT[q.m][1])], 18, null, Color(1, 1, 1, 0.65)); _b(_rang(b), non if non else "L’offrir à " + qui, _offrir.bind("auto", i, Auto.CAT[q.m][0]), non == "")
	_t(v, "Logements et garages", 24, Hud.T2, Hud.OR); var L := Comptes.offrables(); if L.is_empty(): _t(v, "Aucun.", 19, Hud.T4)
	for k in L: var non := Comptes.bloque_lieu(k); var b := _c(v); _t(b, Comptes.nom_lieu(k), 22, Hud.T2); _t(b, "À %s" % (Comptes.proprio(k) if Comptes.proprio(k) else "tout le gang"), 18, null, Color(1, 1, 1, 0.65)); _b(_rang(b), non if non else "L’offrir à " + qui, _offrir.bind("lieu", k, Comptes.nom_lieu(k)), non == "")
func _offrir(s: String, k: Variant, n: String) -> void: demande = {"t": "Offrir « %s » à %s ?" % [n, Reseau.nom_de(vers)], "d": "Tu le perds dès qu’il accepte." if s == "auto" else "Lui seul pourra le vendre ou le louer, et l’argent ira sur son compte. Le gang garde les clés.", "f": func(): return Comptes.proposer(vers, s, k), "ok": "Proposé à %s. Il doit dire oui." % Reseau.nom_de(vers)}; refaire.call()
func _confirmer(v: Node) -> void:
	var b := _c(v, Color(Hud.OR, 0.16)); _t(b, demande.t, 30, Hud.T1); _t(b, demande.d, 20, null, Color(1, 1, 1, 0.8)); var h := _rang(b)
	_b(h, "Confirmer", func(): var ok: bool = demande.f.call(); mot = demande.ok if ok else "Impossible : ça a changé entre-temps."; sons.jouer("billets" if ok else "non"); demande = {}; champ = ""; refaire.call(), true, Color("2c6a3c")); _b(h, "Non", func(): demande = {}; refaire.call())
func _caisse(v: Node) -> void:
	var K := Comptes.K(); var V := Empire.V(); _t(v, "Caisse du gang", 34, Hud.T1); _t(v, "Elle paie le QG, les entreprises, le matériel et les hommes. Chacun y met ce qu’il veut.", 18, null, Color(1, 1, 1, 0.65)); var g: Container = VBoxContainer.new(); if W > 900: g = GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14)
	v.add_child(g); _solde(g, "Billets", K.sale, "Pour le QG, le matériel, les hommes", Color("17352f"), Hud.OR); _solde(g, "Compte propre", V.propre, "Pour les commerces, les logements, les garages", Color("2a2140"), Color("c8b0ff"))
	var b := _c(v); _sale_ou_propre(b, ["Billets", "Compte propre"]); var moi := Comptes.compte() if sorte else float(Campagne.C.argent); var la := float(V.propre) if sorte else float(K.sale); var dr := Comptes.droit()
	_t(b, "Sur toi : %s" % Campagne.eur(moi), 20, Hud.T2); _montant(b, floorf(moi), "Déposer", func(y): _fait(Comptes.deposer(y, sorte), "%s de plus dans la caisse" % Campagne.eur(y)))
	if dr == 2: b = _c(v); _t(b, "Reprendre, sur %s" % Campagne.eur(la), 20, Hud.T2); var h := _rang(b); for x in [1000.0, 10000.0, 100000.0]: _b(h, Campagne.gros(x), func(): _fait(Comptes.retirer(x, sorte), "%s repris" % Campagne.eur(x)), la >= x)
	else: _t(v, "%s : %s" % [Comptes.DROITS[dr][0], Comptes.DROITS[dr][1]], 18, Hud.T4, Hud.OR)
	b = _c(v); _t(b, "Tes achats : %s" % ("la caisse paie d’abord" if Comptes.dabord() else "tu paies tout toi-même"), 20, Hud.T2); _b(_rang(b), "Changer", func(): Campagne.C.caisse_dabord = not bool(Campagne.C.get("caisse_dabord", true)); refaire.call(), dr > 0)
	_t(b, "Salaires : %s" % ("payés par la caisse quand elle a de quoi" if K.paie else "payés par celui qui héberge"), 20, Hud.T2); _b(_rang(b), "Changer", func(): K.paie = not K.paie; refaire.call(), dr > 0)
	if Reseau.role == "hote":
		for a in Reseau.amis.values(): var n := Comptes.droit(a.n); b = _c(v); _t(b, a.n, 22, Hud.T2, Reseau.COUL[a.i]); _t(b, "%s. %s" % Comptes.DROITS[n], 18, null, Color(1, 1, 1, 0.7)); _b(_rang(b), "Changer ses droits", func(): Comptes.regler_droit(a.n, (n + 1) % 3); refaire.call())
	_t(v, "Les mouvements", 24, Hud.T2, Hud.OR); if K.hist.is_empty(): _t(v, "Aucun pour l’instant.", 19, Hud.T4)
	for q in K.hist.slice(0, 14): _mouvement(v, "%s : %s" % [q[2], q[3].to_lower()], q)
func _fait(ok: bool, t: String) -> void: mot = t if ok else "Impossible"; champ = ""; sons.jouer("billets" if ok else "non"); refaire.call()
func _mouvement(v: Node, n: String, q: Array) -> void:
	var h := HBoxContainer.new(); v.add_child(h); _t(h, "Jour %d, %d h   %s" % [int(q[0]), int(q[1]), n], 18, null, Color(1, 1, 1, 0.8)); var l := _t(h, "%s%s%s" % ["+ " if q[4] > 0 else "− ", Campagne.eur(absf(q[4])), ", propre" if q[5] else ""], 19, Hud.T2, Color("7fd08a") if q[4] > 0 else Color("ff9a86")); l.autowrap_mode = TextServer.AUTOWRAP_OFF; l.size_flags_horizontal = Control.SIZE_SHRINK_END
func _releve(v: Node) -> void:
	_t(v, "Tes derniers mouvements", 30, Hud.T1); var L: Array = Campagne.C.get("releve", []); if L.is_empty(): _t(v, "Rien pour l’instant.", 20, Hud.T4)
	for q in L.slice(0, 30): _mouvement(v, q[2] + (", " + q[3] if q[3] else ""), q)
