class_name PagesTableau extends PagesSoc
## Le tableau de bord de l'empire, large sur l'ordinateur du QG, étroit au téléphone. Les chiffres viennent de tableau.gd.
class Courbe extends Control:      # une seule suite de valeurs : une ligne pour la fortune, des barres pour le bénéfice
	var L: Array = []; var c := Hud.OR; var barres := false; var noms: Array = []
	func _init(v: Array, n: Array, co: Color, b := false) -> void: L = v; noms = n; c = co; barres = b; custom_minimum_size.y = 190; size_flags_horizontal = SIZE_EXPAND_FILL; mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var w := size.x; var h := size.y - 30.0; var f := Hud.T3
		if L.size() < 2: draw_string(f, Vector2(0, h / 2), "Le premier graphique arrive demain matin.", HORIZONTAL_ALIGNMENT_LEFT, w, 20, Color(1, 1, 1, 0.6)); return
		var hi: float = maxf(L.max(), 1.0); var lo: float = minf(L.min(), 0.0) if barres else L.min() * 0.96; if hi - lo < 1.0: hi = lo + 1.0
		var Y := func(v: float) -> float: return 24.0 + (h - 24.0) * (1.0 - (v - lo) / (hi - lo))
		for i in 3: var y: float = 24.0 + (h - 24.0) * i / 2.0; draw_line(Vector2(0, y), Vector2(w, y), Color(1, 1, 1, 0.08), 1.0)
		if barres:
			var p := w / L.size(); var z: float = Y.call(0.0)
			for i in L.size(): var y: float = Y.call(float(L[i])); draw_rect(Rect2(i * p + p * 0.14, minf(y, z), p * 0.72, maxf(2.0, absf(y - z))), c if L[i] >= 0 else Color("ff8a70"))
			draw_line(Vector2(0, z), Vector2(w, z), Color(1, 1, 1, 0.35), 1.0)
		else:
			var P := PackedVector2Array(); for i in L.size(): P.append(Vector2(w * i / (L.size() - 1.0), Y.call(float(L[i]))))
			var Q := P.duplicate(); Q.append(Vector2(w, h)); Q.append(Vector2(0, h)); draw_colored_polygon(Q, Color(c, 0.14)); draw_polyline(P, c, 3.0, true); draw_circle(P[-1], 5.5, c)
		draw_string(f, Vector2(0, 18), Campagne.gros(hi), HORIZONTAL_ALIGNMENT_LEFT, w, 17, Color(1, 1, 1, 0.6)); draw_string(f, Vector2(0, size.y - 4), noms[0], HORIZONTAL_ALIGNMENT_LEFT, w, 17, Color(1, 1, 1, 0.6)); draw_string(f, Vector2(0, size.y - 4), noms[-1], HORIZONTAL_ALIGNMENT_RIGHT, w, 17, Color(1, 1, 1, 0.6))
func _titre(v: Node, t: String) -> void: _t(v, t, 26, Hud.T1, Hud.OR)
static func _plus(x: float) -> String: return ("+ " if x >= 0 else "− ") + Campagne.gros(absf(x))
func tout(v: Node, large: float) -> void:
	W = large; var V := Empire.V(); var J := Tableau.jours(); var f := Tableau.fortune(); var grand := W > 900; var hier := Tableau.hier()
	var a := _c(v, Color(Hud.OR, 0.13)); _t(a, "Fortune totale", 20, Hud.T3, Color(1, 1, 1, 0.7)); _t(a, Campagne.gros(f), 60 if grand else 46, Hud.T1, Hud.OR)
	if hier: var d := f - float(hier.f); _t(a, "%s depuis ce matin" % _plus(d), 21, Hud.T2, VERT if d >= 0 else ROUGE); if J.size() > 7: var s := f - float(J[-8].f); _t(a, "%s en une semaine" % _plus(s), 19, Hud.T3, VERT if s >= 0 else ROUGE)
	var max_ := 1.0; for q in Tableau.parts(): max_ = maxf(max_, q[1])
	var g := _grille(v, 4); for q in Tableau.parts(): var b := _c(g); _t(b, q[0], 17, null, Color(1, 1, 1, 0.65)); _t(b, Campagne.gros(q[1]), 27, Hud.T1); _jauge(b, float(q[1]) / max_, Color(q[2]), 6.0)
	g = _grille(v, 2); var N: Array = J.map(func(q): return "Jour %d" % int(q.j)); var c := _c(g); _t(c, "La fortune, chaque matin", 21, Hud.T2, Hud.OR); c.add_child(Courbe.new(J.map(func(q): return float(q.f)) + ([f] if J else []), N + ["Maintenant"], Hud.OR))
	c = _c(g); _t(c, "Le bénéfice de chaque journée", 21, Hud.T2, VERT); c.add_child(Courbe.new(J.slice(1).map(func(q): return float(q.b)), N.slice(1) if N.size() > 1 else ["", ""], VERT, true))
	_titre(v, "Finances"); var B := Societes.bilan(); var av: Dictionary = J[-2] if J.size() > 1 else {}
	_tuiles(v, [["Argent sale", Campagne.gros(Tableau.liquide()), Hud.OR], ["Argent propre", Campagne.gros(Tableau.banque()), VERT], ["Caisse du gang", Campagne.gros(float(Comptes.K().sale) + float(V.propre))], ["Salaires par jour", Campagne.gros(Tableau.salaires())],
		["Rentré hier", Campagne.gros(hier.get("r", 0.0))], ["Sorti hier", Campagne.gros(hier.get("s", 0.0))], ["Bénéfice d’hier", _plus(hier.get("b", 0.0)), VERT if hier.get("b", 0.0) >= 0 else ROUGE], ["Par rapport à la veille", _plus(float(hier.get("b", 0.0)) - float(av.get("b", hier.get("b", 0.0))))]])
	_titre(v, "Organisation")
	_tuiles(v, [["Personnes employées", str(Personnel.tous().size())], ["Responsables", str(Tableau.responsables())], ["Entreprises", "%d sur %d" % [B.n, Empire.COMMERCES.size()]], ["Propriétés", str(Tableau.proprietes())], ["Véhicules", str(Tableau.vehicules())], ["Quartiers à nous", "%d sur %d" % [Territoire.nb(), Territoire.Q.size()]], ["Coins tenus", "%d sur %d" % [Empire.tenus(), Empire.POINTS.size()]], ["Se fait sans toi", "%d %%" % roundi(Tableau.automatique() * 100)]])
	var r := _c(v); _t(r, "Les organisations rivales", 21, Hud.T2, Hud.OR); for k in Bandes.GANGS: _paire(r, "%s, ils valent %s" % [Bandes.GANGS[k].n, Campagne.gros(Rivaux.richesse(k))], Bandes.humeur(k), VERT if Bandes.treve(k) or Bandes.etat(k).haine < 16 else ROUGE)
	_titre(v, "Activités"); g = _grille(v, 2); var D := Empire.briefing(); c = _c(g); _paire(c, "Mission active", Operation.fiche().n if Operation.en_cours() else "aucune", Hud.OR); if Operation.en_cours(): _t(c, Operation.ligne(), 19)
	_paire(c, "Activités ouvertes", str(Catalogue.tous().filter(func(k): return Catalogue.ferme(k).is_empty()).size())); _paire(c, "Marchandise en stock", Campagne.gros(Tableau.stocks())); _paire(c, "Urgences", str(D.chaud.size()), ROUGE if D.chaud else VERT)
	c = _c(g); _t(c, "Entreprises en difficulté", 21, Hud.T2, Hud.OR); var S := Societes.a_moi().filter(func(k): return Societes.soucis(k)); if S.is_empty(): _t(c, "Aucune.", 19, null, VERT)
	for k in S.slice(0, 5): _paire(c, Empire.COMMERCES[k].n, Societes.soucis(k)[0], ROUGE)
	_titre(v, "Progression"); g = _grille(v, 2); c = _c(g); _paire(c, "Le gang", "%s, palier %d" % [Progression.titre(), Progression.palier() + 1], Hud.OR); _jauge(c, Progression.avance()); _paire(c, "Le QG", "palier %d sur 4" % maxi(1, Palier.niv())); _paire(c, "Braquages réussis", str(int(Campagne.C.casses))); _paire(c, "Gagné depuis le début", Campagne.gros(Campagne.C.gagne))
	c = _c(g); _t(c, "Tes spécialités", 21, Hud.T2, Hud.OR); for b in Progression.BRANCHES: _paire(c, Progression.BRANCHES[b].n, "niveau %d" % Progression.niveau(b))
