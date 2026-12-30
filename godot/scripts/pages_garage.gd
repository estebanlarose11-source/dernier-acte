class_name PagesGarage extends RefCounted
## Les pages des dessous, des garages et du tuning. m : MenuVille (ses boîtes et ses boutons), A : Antre (les gestes).
var m: MenuVille
var jv: JeuVille
var A: Antre:
	get: return jv.antre
const L := MenuVille.L
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _petit(p: Node, t: String, w := L - 70) -> void: m._txt(p, t, 21, null, Color(Hud.IVOIRE, 0.8), w)

# ───── les dessous
func escalier() -> void:
	m._face("L’escalier", "", "Où veux-tu aller ?", [["Le QG", "La grande pièce, l’équipe, le plan", func(): jv.fermer(); jv.noir(func(): jv._dehors(jv.bat); jv.entrer_planque())], ["La rue", "Par la porte de service", func(): jv.fermer(); jv.sortir()]])
func domaine() -> void:
	var v := m._page("Les dessous", "Ce que tu construis ici sert à tout le gang. Aucun niveau demandé : tu paies, on installe."); var K := Domaine.S.keys(); K.erase(m.arg); K.push_front(m.arg)
	for k in K:
		var S: Dictionary = Domaine.S[k]; var n := Domaine.niv(k); var b := m._boite(v, Color(Hud.OR, 0.12) if k == m.arg else Color(1, 1, 1, 0.05)); var h := m._ligne(b); m._etire(m._txt(h, S.n, 27, Hud.T2, Hud.OR)); m._txt(h, "%d sur 3" % n, 23, Hud.T2)
		_petit(b, S.d); m._jauge(b, n / 3.0); m._couple(b, "Aujourd’hui", S.niv[n]); if k == "dortoir": m._couple(b, "Tes hommes logés", "%d sur %d" % [Domaine.loges(), Domaine.hommes()])
		if n < 3: h = m._ligne(b); m._etire(m._txt(h, "Ensuite : " + S.niv[n + 1].to_lower(), 22)); m._achat(h, "Aménager" if n == 0 else "Agrandir", Domaine.prix(k), Domaine.ameliorer.bind(k))
func homme() -> void:
	var fait: bool = int(jv.V.domaine.get("tournee_j", 0)) == int(jv.V.jour); var E := Domaine.echos()
	m._face("Un de tes hommes", "%d logés ici" % Domaine.loges(), E[randi() % E.size()], [["Autre chose ?", "Il te dit ce qu’il a vu", func(): m.mot = E[randi() % E.size()]; m.refaire()],
		["Payer une tournée", "Déjà fait aujourd’hui" if fait else "%s : tout le monde a le moral" % Campagne.eur(Domaine.prix_tournee()), func(): if Domaine.tournee(): m.mot = "« Santé, patron ! »"; jv.sons.jouer("billets"); m.refaire(), not fait and Empire.peut(Domaine.prix_tournee())]])
func coupe() -> void:
	var V: Dictionary = jv.V; var v := m._page("Le labo", "Une vraie table, une vraie balance : ici, couper donne %d %% de doses en plus." % roundi((Domaine.coupe() - 1) * 100)); if V.drogue.is_empty(): m._txt(v, "La réserve du QG est vide.", 24, Hud.T4, Hud.OR)
	for d in V.drogue: var D: Dictionary = Empire.DROGUES[d]; var b := m._boite(v); m._txt(b, D.n, 27, Hud.T2, Color(D.coul)); m._couple(b, "En réserve", "%d %s, %s" % [int(V.drogue[d].g), D.u, Empire.qualite(V.drogue[d].pur)]); var h := m._ligne(b); for f in [1.15, 1.35, 1.6]: m._b(h, "+ %d %% de doses" % roundi((f - 1) * 100), func(): jv.sons.jouer("sac" if Empire.couper(d, f) else "non"); m.refaire(), true, 22)
func patron() -> void:
	var V: Dictionary = jv.V; var v := m._page("Le bureau du patron", "Tout ce qui est à toi, d’un coup d’œil.", [["Le nom et le logo", func(): m.ouvrir("blason")], ["Les quartiers", func(): m.ouvrir("telephone", "quartiers")]]); var b := m._boite(v); m._txt(b, Blason.B().nom if Blason.B().get("nom", "") else "Le gang", 30, Hud.T2, Hud.OR)
	m._couple(b, "Quartiers tenus", "%d sur %d" % [Territoire.nb(), Territoire.Q.size()]); m._couple(b, "Hommes qui travaillent pour toi", str(Domaine.hommes())); m._couple(b, "Points de vente", "%d sur %d" % [Empire.POINTS.keys().filter(func(k): return V.points[k].equipe).size(), Empire.POINTS.size()])
	var c := 0.0; for k in Empire.POINTS: c += V.points[k].caisse
	m._couple(b, "Dans les caisses des points", Campagne.eur(c), Hud.OR); m._couple(b, "Commerces", str(V.commerces.values().filter(func(x): return x.a_moi).size())); m._couple(b, "En réserve", "%d doses" % int(Empire.total(V.drogue))); m._couple(b, "Voitures", str(V.garage.size()))
	b = m._boite(v, Color(Hud.ROUGE, 0.14)); m._txt(b, "La police", 26, Hud.T2, Hud.ROUGE.lightened(0.35)); m._couple(b, "Le dossier de Keller", Histoire.stade()); m._jauge(b, V.enquete.x / 100.0, Hud.ROUGE); _petit(b, "Chaque matin, ton bureau en fait disparaître un peu.")
	var pire := ""; for q in V.chaleur: if pire == "" or V.chaleur[q] > V.chaleur[pire]: pire = q
	if pire and V.chaleur[pire] >= 10: var h := m._ligne(b); m._etire(m._txt(h, "%s est surveillé" % pire, 22)); m._achat(h, "Déjà payé aujourd’hui" if V.arrose == V.jour else "Payer le commissaire", Empire.prix_silence(pire), Empire.acheter_silence.bind(pire), V.arrose != V.jour)
func trophees() -> void:
	var T := Domaine.trophees(); var n := T.filter(func(t): return t[1]).size(); var v := m._page("La salle des trophées", "%d sur %d. Une vitrine se remplit à chaque grand coup." % [n, T.size()]); m._jauge(v, float(n) / T.size())
	for t in T: var h := m._ligne(m._boite(v, Color(Hud.OR, 0.12) if t[1] else Color(1, 1, 1, 0.04))); m._etire(m._txt(h, t[0], 24, Hud.T2, Hud.IVOIRE if t[1] else Color(Hud.IVOIRE, 0.45))); m._txt(h, "Fait" if t[1] else "À faire", 21, null, Hud.OR if t[1] else Color(Hud.IVOIRE, 0.45))

# ───── les garages
func vente() -> void:
	var k: String = m.arg; var C: Dictionary = Garages.G[k]; var v := m._page(C.n, C.d); var b := m._boite(v, Color(Hud.OR, 0.10)); m._couple(b, "Places", str(C.places)); m._couple(b, "L’atelier", ["Un pont et un établi", "Un vrai atelier de mécanique", "Un atelier de compétition"][C.niv - 1]); _petit(b, "Tout le gang peut y ranger ses voitures et les transformer sur le pont. On peut aussi y garder une voiture volée.")
	m._achat(m._ligne(b), "Acheter", C.prix, _acheter_garage.bind(k))
func _acheter_garage(k: String) -> bool:
	if not Garages.acheter(k): return false
	jv.fermer.call_deferred(); return true
func voiture() -> void:
	var i: int = m.arg; if i >= jv.V.garage.size(): jv.fermer.call_deferred(); return
	var q: Dictionary = jv.V.garage[i]; var ici := A.parc() != null; var f := Garages.nom(q.get("ou", "")); var sur: bool = m._sur == "v%d" % i
	m._face(Auto.CAT[q.m][0], ("Plaques signalées" if q.get("connue", false) else f), "%d km/h, 0 à 100 en %s s. État : %d %%." % [Auto.CAT[q.m][2], str(Auto.CAT[q.m][3]).replace(".", ","), roundi(q.get("etat", 1.0) * 100)], [
		["Prendre le volant", "Sortir du garage avec", func(): A.partir(i)], ["Mettre sur le pont", "La transformer : moteur, peinture, ailerons…", func(): A.sur_pont(i), ici],
		["Le registre", "Ranger ailleurs, réparer, changer les plaques", func(): m.ouvrir("registre", q.get("ou", ""))], ["Vendre : %s" % Campagne.eur(A.prix_vente(i)), "Clique encore pour confirmer" if sur else "Avec ce que tu as mis dessus", _vendre.bind(i), true, sur]]); if ici: m.causerie.observer(A.auto_de(i))
func _vendre(i: int) -> void:
	if m._sur == "v%d" % i: A.vendre(i); jv.fermer()
	else: m._sur = "v%d" % i; m.refaire()
func registre() -> void:
	var k := str(m.arg); var D := Garages.dedans(k) if k else []; var v := m._page(Garages.nom(k), "%d places, %d prises." % [Garages.places(k), D.size()] if k else ""); var V: Dictionary = jv.V
	for i in V.garage.size():
		var q: Dictionary = V.garage[i]; var ou := str(q.get("ou", "")); var b := m._boite(v, Color(Hud.OR, 0.12) if ou == k else Color(1, 1, 1, 0.05)); var H := m._ligne(b); H.add_theme_constant_override("separation", 18); var ph := Images.auto(q.m)
		if ph: Images.cadre(H, ph, 178, 100).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b = VBoxContainer.new(); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_constant_override("separation", 6); H.add_child(b); var h := m._ligne(b); m._etire(m._txt(h, Auto.CAT[q.m][0], 26, Hud.T2)); m._txt(h, "À la fourrière" if q.get("four", false) else ("Dehors" if jv.mienne_i == i else Garages.nom(ou)), 21, null, Color(Hud.IVOIRE, 0.7)); if q.get("four", false): continue
		var e: float = q.get("etat", 1.0); m._txt(b, "%d km/h   ·   état %d %%%s" % [Auto.CAT[q.m][2], roundi(e * 100), "   ·   plaques signalées" if q.get("connue", false) else ""], 20, null, Color("ff8a70") if q.get("connue", false) or e < 0.4 else Color(Hud.IVOIRE, 0.62))
		h = m._ligne(b); if jv.mienne_i != i: m._b(h, "Prendre le volant", func(): A.partir(i), true, 21)
		if k and ou != k: m._b(h, "La ranger ici", func(): Garages.ranger(i, k); m.refaire(), Garages.libre(k), 21)
		var rep := Tole.frais(q) * (0.0 if V.commerces.c_lavage.a_moi else 0.7); if Tole.abime(q): m._achat(h, "Réparer", rep, func(): return m._reparer(i, rep))
		if q.get("connue", false): m._achat(h, "Nouvelles plaques", JeuVille.PLAQUES, jv.replaquer.bind(jv.mienne if jv.mienne_i == i else null, i))

# ───── le tuning
const ONGLETS := [["tout", "Tout fait"], ["peint", "Peinture"], ["allure", "Pièces"], ["mec", "Mécanique"]]
func tuning() -> void:
	var i: int = m.arg.i; var o: String = m.arg.o; var q: Dictionary = jv.V.garage[i]; var mo: String = q.m; A.applique(i)
	var v := m._page(Auto.CAT[mo][0], "Passe la souris sur un choix pour le voir sur la voiture. Clic droit et bouge : tourner autour."); var h := m._ligne(v)
	for z in ONGLETS: var b := m._b(h, z[1], func(): m.arg.o = z[0]; A.but = 0.7; m.refaire(), true, 25); if z[0] == o: b.add_theme_color_override("font_color", Hud.OR); b.add_theme_stylebox_override("normal", Menus.carte(Color(Hud.OR, 0.22), Hud.OR))
	match o:
		"tout": _tout(v, i, q, mo)
		"peint": _peint(v, i, q, mo)
		"allure": for k in Tuning.cles(mo): if k not in ["fin", "deco"]: _choix(v, i, q, k)
		"mec": _mec(v, i, q, mo)
func _voir(b: Control, i: int, X: Dictionary, c := "", vue := "") -> void:
	var f := func(): A.montrer(i, X, c); if vue: A.but = Antre.VUE.get(vue, 0.7)
	b.mouse_entered.connect(f); b.focus_entered.connect(f); b.mouse_exited.connect(func(): A.montrer(i))
func _payer(i: int, x: float, X: Dictionary, c := "") -> void:
	var q: Dictionary = jv.V.garage[i]; if x > 0 and not Empire.payer(x, false, "sale"): jv.sons.jouer("non"); return
	var T: Dictionary = q.get_or_add("tun", {}); T.merge(X, true); if c: q.c = c; T.peint = true
	jv.sons.jouer("zip" if c else "meca"); jv.garder(); m.refaire()
func _tout(v: Node, i: int, q: Dictionary, mo: String) -> void:
	for n in Tuning.TOUT.size():
		var T: Array = Tuning.TOUT[n]; var X := Tuning.compris(mo, T[1]); X.c2 = T[3]; var x := Tuning.prix_tout(n, mo); var b := m._boite(v); var h := m._ligne(b); for c in [T[2], T[3]]: var r := ColorRect.new(); r.color = Color(c); r.custom_minimum_size = Vector2(34, 34); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(r)
		m._etire(m._txt(h, T[0], 27, Hud.T2)); var bt := m._b(h, "Tout poser   %s" % Campagne.gros(x), _payer.bind(i, x, X, T[2]), Empire.peut(x)); var L2 := []; for k in Tuning.compris(mo, T[1]): if X[k]: L2.append(Tuning.dire(k, X[k], mo))
		_petit(b, ", ".join(L2)); _voir(bt, i, X, T[2], "tout"); _voir(b.get_parent(), i, X, T[2], "tout")
	var h := m._ligne(v); m._b(h, "Remettre d’origine", func(): q.tun = {"peint": true}; A.applique(i); jv.garder(); m.refaire(), not q.get("tun", {}).is_empty(), 22)
func _pastilles(b: Node, i: int, deux: bool, q: Dictionary) -> void:
	var g := GridContainer.new(); g.columns = 12; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); b.add_child(g); var act := str(q.get("tun", {}).get("c2", "")) if deux else str(q.c)
	for c in Tuning.PEINT:
		var r := Button.new(); r.custom_minimum_size = Vector2(52, 44); g.add_child(r); for e in ["normal", "hover", "pressed", "focus"]: var s := StyleBoxFlat.new(); s.bg_color = Color(c); s.set_corner_radius_all(8); s.set_border_width_all(3 if e != "normal" or c == act else 1); s.border_color = Hud.OR if e != "normal" or c == act else Color(1, 1, 1, 0.25); r.add_theme_stylebox_override(e, s)
		var X := {"c2": c} if deux else {}; r.pressed.connect(_payer.bind(i, Tuning.PRIX_PEINT, X, "" if deux else c)); _voir(r, i, X, "" if deux else c, "fin")
func _peint(v: Node, i: int, q: Dictionary, _mo: String) -> void:
	var b := m._boite(v); var h := m._ligne(b); m._etire(m._txt(h, "La couleur", 26, Hud.T2, Hud.OR)); m._txt(h, Campagne.gros(Tuning.PRIX_PEINT), 23, Hud.T2); _pastilles(b, i, false, q)
	b = m._boite(v); h = m._ligne(b); m._etire(m._txt(h, "La deuxième couleur : bandes, toit, ailerons", 26, Hud.T2, Hud.OR)); m._txt(h, Campagne.gros(Tuning.PRIX_PEINT), 23, Hud.T2); _pastilles(b, i, true, q)
	_choix(v, i, q, "fin"); _choix(v, i, q, "deco")
func _choix(v: Node, i: int, q: Dictionary, k: String) -> void:
	var F := Tuning.fiche(k, q.m); var a := Tuning.choix(q, k); var b := m._boite(v); m._txt(b, F[0], 26, Hud.T2, Hud.OR); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); b.add_child(g)
	for n in F[1].size():
		var x := Tuning.prix(k, n, q.m); var t: String = F[1][n] + ("" if n == a or x <= 0 else "  " + Campagne.gros(x)); var bt := m._b(g, t, _payer.bind(i, x, {k: n}), n != a and Empire.peut(x), 20); bt.custom_minimum_size = Vector2(262, 46); bt.clip_text = true; _voir(bt, i, {k: n}, "", k)
		if n == a: bt.add_theme_color_override("font_disabled_color", Hud.OR)
func _mec(v: Node, i: int, q: Dictionary, mo: String) -> void:
	for k in Tuning.M:
		var F: Array = Tuning.M[k]; var n := Tuning.niv(q, k); var b := m._boite(v); var h := m._ligne(b); m._etire(m._txt(h, F[0], 26, Hud.T2, Hud.OR)); m._txt(h, "★".repeat(n) + "☆".repeat(3 - n), 24, Hud.T2, Hud.OR); _petit(b, F[1]); if n >= 3: m._txt(b, "Au maximum : " + F[2][2].to_lower(), 21, Hud.T2); continue
		h = m._ligne(b); m._etire(m._txt(h, F[2][n], 22)); m._achat(h, "Monter", Tuning.prix_mec(k, n, mo), _monter.bind(i, k))
func _monter(i: int, k: String) -> bool:
	var q: Dictionary = jv.V.garage[i]; var n := Tuning.niv(q, k); if n >= 3 or not Empire.payer(Tuning.prix_mec(k, n, q.m), false, "sale"): return false
	if k == "mot": q.prep = n + 1
	else: q.get_or_add("tun", {})[k] = n + 1
	A.applique(i); jv.garder(); return true
