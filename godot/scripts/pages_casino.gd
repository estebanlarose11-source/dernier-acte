class_name PagesCasino extends RefCounted
## Les pages du casino : la caisse, le bar, et la barre du bas pendant qu'on joue. m : MenuVille, N : Jetons (les gestes).
var m: MenuVille
var jv: JeuVille
var N: Jetons:
	get: return jv.jetons
const L := MenuVille.L
var _sous: Label
func _init(x: MenuVille) -> void: m = x; jv = x.jv
func _petit(p: Node, t: String, w := L - 70) -> void: m._txt(p, t, 21, null, Color(Hud.IVOIRE, 0.8), w)
func _somme(x: float) -> String: return Campagne.eur(x) if x < 100000 else Campagne.gros(x)
func caisse() -> void:
	var c := N.C(); var v := m._page("La caisse", "« Bonsoir. On ne pose pas de questions, on compte. »"); var b := m._boite(v); m._couple(b, "Jetons en poche", _somme(c.jetons), Hud.OR); m._couple(b, "Joué aux tables et aux machines", _somme(c.total)); if c.top > 0: m._couple(b, "Ton plus beau coup", _somme(c.top))
	for q in [["Acheter avec du liquide", false, Campagne.C.argent], ["Acheter avec l’argent de la banque", true, jv.V.propre]]:
		b = m._boite(v); m._couple(b, q[0], _somme(q[2])); var h := m._ligne(b); for x in [100.0, 1000.0, 5000.0, 25000.0]: m._b(h, Campagne.gros(x), m._acheter.bind(N.acheter.bind(x, q[1])), q[2] >= x)
		if q[2] >= 100: m._b(h, "Tout", m._acheter.bind(func(): return N.acheter(floorf(minf(q[2], 100000.0)), q[1])))
	b = m._boite(v); m._txt(b, "Rendre ses jetons", 25, Hud.T2, Hud.OR); var x := N.lavable(); var j: float = minf(c.jetons, c.pur + c.joue)
	_petit(b, "Ce que tu as vraiment joué ressort propre, avec un reçu : %s aujourd’hui sur %s. Le reste te revient en liquide." % [Campagne.eur(c.blanchi), Campagne.eur(Jetons.LIMITE)])
	m._b(b, "En argent propre, sur ton compte   %s" % _somme(x), _rendu.bind("propre"), x >= 1)
	if j > x + 1: m._b(b, "Tout ce que tu as joué, même au-dessus de la limite   %s   (le fisc le verra)" % _somme(j), _rendu.bind("force"))
	m._b(b, "Tout en liquide   %s" % _somme(c.jetons), _rendu.bind("sale"), c.jetons >= 1)
	b = m._boite(v, Color(Hud.ROUGE, 0.12)); m._txt(b, "Le coffre du casino", 25, Hud.T2, Hud.ROUGE.lightened(0.3)); _petit(b, "Entre %s et %s. Dix secondes sous le feu des vigiles, quatre étoiles à la sortie, et trois jours sans pouvoir revenir." % [Campagne.eur(Salle.LIEUX.casino.caisse[0]), Campagne.eur(Salle.LIEUX.casino.caisse[1])]); m._b(b, "« Videz le coffre ! »", N.braquer)
func _rendu(k: String) -> void: var x := N.rendre(k); m.mot = "%s %s" % [Campagne.eur(x), "sur ton compte, avec un reçu" if k != "sale" else "en liquide"]; m.refaire()
func bar() -> void:
	var L2 := []; for i in Jetons.VERRES.size(): var q: Array = Jetons.VERRES[i]; L2.append([q[0], "Offert par la maison" if N.offert() else Campagne.eur(q[1]), func(): m.mot = ["« À la tienne. »", "« Santé. On dit que la machine du fond est chaude ce soir. »", "« Doucement, il est encore tôt. »"][randi() % 3] if N.boire(i) else "« Pas de quoi payer ? »"; m.refaire(), jv.sorties.ivre < 4.0 and (N.offert() or Empire.peut(q[1]))])
	L2.append(["Un tuyau ?", "Comment ça marche, ici", func(): m.mot = ["« Les machines rendent à peu près quatre-vingt-quinze euros sur cent. À la longue, c’est toujours nous qui gagnons. »", "« Au blackjack, reste à 17, et ne prends jamais de carte quand le croupier montre un 6. »", "« Au poker, Tony bluffe tout le temps. Le Docteur, jamais. »", "« Joue deux mille euros dans la soirée, et tes verres sont pour la maison. »"][randi() % 4]; m.refaire()])
	m._face("Le bar du Lac", "", "« Qu’est-ce que je te sers ? »" if jv.sorties.ivre < 4.0 else "« Toi, tu as assez bu. »", L2)

# ───── la barre du bas, pendant qu'on joue
func jeu() -> void:
	if N.D.is_empty(): return
	m._touches = []; var p := PanelContainer.new(); var s := Cadre.style(26, 20); s.set_corner_radius_all(18); p.add_theme_stylebox_override("panel", s); m.racine.add_child(p); p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 1; p.anchor_bottom = 1; p.offset_left = -760; p.offset_right = 760; p.offset_bottom = -26; p.offset_top = -26; p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v); var h := m._ligne(v); var D := N.D; var c := N.C()
	m._txt(h, Machines.M[D.k].n if D.t == "sous" else Jetons.TITRES[D.t], 34, Hud.T1, Hud.IVOIRE); _sous = m._etire(m._txt(h, N.mot, 25, Hud.T4, Hud.OR)); _sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _sous.size_flags_vertical = Control.SIZE_SHRINK_CENTER; _sous.clip_text = true
	m._txt(h, "Jetons  " + _somme(c.get("montre", c.jetons)), 34, Hud.T1, Hud.OR); h = m._ligne(v); h.alignment = BoxContainer.ALIGNMENT_CENTER
	call({"sous": "_sl"}.get(D.t, "_" + D.t), h, v); var q := Control.new(); m._etire(q); h.add_child(q); Images.avec_touche(_bt(h, "Se lever", jv.fermer), "Échap")
func _bt(h: Node, t: String, f: Callable, ok := true, fort := false) -> Button:
	var b := m._b(h, t, f, ok, 25); b.custom_minimum_size.y = 58; b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_CENTER; if fort: b.add_theme_stylebox_override("normal", Menus.carte(Color(0.50, 0.34, 0.08, 0.85), Hud.OR)); b.add_theme_stylebox_override("hover", Menus.carte(Color(0.64, 0.44, 0.12, 0.95), Hud.OR)); b.custom_minimum_size.x = 210
	return b
func _mise(h: Node, ok := true) -> void:
	_bt(h, " − ", func(): N.miser(-1); m.refaire(), ok); var l := m._txt(h, Campagne.gros(N.mise), 34, Hud.T1, Hud.IVOIRE); l.custom_minimum_size.x = 150; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; _bt(h, " + ", func(): N.miser(1); m.refaire(), ok)
func dessous(k: String) -> void: if is_instance_valid(_sous) and k: _sous.text = "%s : %s%s" % [Cartes.nom_case(k).capitalize() if k.begins_with("n") and k != "noir" else Cartes.nom_case(k), "paie %d fois la mise" % (int(Cartes.paye(k, _exemple(k))) - 1), "   ·   posé : %s" % Campagne.eur(N.R[k]) if N.R.has(k) else ""]
func _exemple(k: String) -> int:
	for n in 37: if Cartes.paye(k, n) > 0: return n
	return 0
func _sl(h: Node, _v: Node) -> void:
	var libre: bool = not N.bandit.occupe; _mise(h, libre and N.auto == 0); _bt(h, "Lancer  (Espace)", N.principal, true, true)
	if N.auto > 0: _bt(h, "Arrêter  (%d)" % N.auto, func(): N.auto = 0; m.refaire())
	else: _bt(h, "25 d’affilée", func(): N.auto = 25; N.lancer(), libre)
	_bt(h, "Vitesse : %s" % ("rapide" if N.rapide else "normale"), func(): N.rapide = not N.rapide; m.refaire()); _bt(h, "Les gains", func(): N.bandit.regles = not N.bandit.regles, libre)
func _bj(h: Node, _v: Node) -> void:
	if N.phase == "mise": _mise(h); _bt(h, "Distribuer  (Espace)", N.distribuer, N.C().jetons >= 10, true); return
	var ok: bool = N.phase == "joue" and N.B.etat == "jeu"; var x: float = Cartes.bj_main(N.B).mise if N.B else 0.0; var t := ""
	if N.B: var M: Array = Cartes.bj_main(N.B).c; t = "Main %d :  " % (N.B.i + 1) if N.B.mains.size() > 1 else ""; t += "%d%s" % [Cartes.points(M), " (as)" if Cartes.souple(M) else ""]; if ok: _sous.text = "Tu as %s, le croupier montre %d" % [t, Cartes.points([N.B.banque[0]])]
	for q in [["Carte", "carte", ok], ["Rester", "rester", ok], ["Doubler  %s" % Campagne.gros(x), "doubler", ok and Cartes.bj_double(N.B) and N.C().jetons >= x], ["Séparer  %s" % Campagne.gros(x), "separer", ok and Cartes.bj_paire(N.B) and N.C().jetons >= x]]: m._touches.append(_bt(h, q[0], N.jouer_bj.bind(q[1]), q[2], q[1] == "carte"))
func _rou(h: Node, v: Node) -> void:
	var ok := N.phase == "mise"; _mise(h, ok); _bt(h, "Lancer la bille  (Espace)", N.lancer_bille, ok and not N.R.is_empty(), true); _bt(h, "Rouge", N.poser.bind("rouge"), ok); _bt(h, "Noir", N.poser.bind("noir"), ok); _bt(h, "Reprendre", N.effacer, ok and not N.R.is_empty()); _bt(h, "Rejouer", N.rejouer, ok and N.R.is_empty() and not N.der.is_empty())
	if N.sorties:
		var l := m._ligne(v); l.add_theme_constant_override("separation", 6); v.move_child(l, 1); m._txt(l, "Derniers numéros", 19, null, Color(Hud.IVOIRE, 0.6))
		for n in N.sorties: var t := m._txt(l, str(n), 21, Hud.T2); t.custom_minimum_size.x = 40; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.add_theme_stylebox_override("normal", Mobile.st(Color(0.05, 0.42, 0.20) if n == 0 else (Color(0.62, 0.08, 0.10) if n in Cartes.ROUGES else Color(0.06, 0.06, 0.08)), 8, 6, 2))
func _pok(h: Node, _v: Node) -> void:
	if N.phase == "table":
		for b in Jetons.TABLES_POKER: m._touches.append(_bt(h, "Table à %s   (cave %s)" % [Campagne.gros(b), Campagne.gros(minf(b * 50, maxf(b * 20, N.C().jetons)))], N.cave.bind(b), N.C().jetons >= b * 20))
		return
	var j: Dictionary = N.P.J[0]; var ok := N.phase == "toi"; var s := Cartes.a_suivre(N.P); var tab: Array = N.P.table
	if N.phase in ["joue", "toi"]: _sous.text = "Tu as jeté tes cartes" if not j.dedans else "%s   ·   pot %s%s" % [Cartes.RUES[mini(N.P.rue, 4)], Campagne.gros(N.P.pot), "   ·   tu as %s" % Cartes.nom(j.c + tab) if tab else ""]
	if N.phase == "fini": _bt(h, "Main suivante  (Espace)", N.donner, true, true); m._txt(h, "Devant toi : %s" % Campagne.gros(N.tp[0]), 27, Hud.T2, Hud.IVOIRE).size_flags_vertical = Control.SIZE_SHRINK_CENTER; return
	m._touches.append(_bt(h, "Se coucher", N.jouer_poker.bind("coucher"), ok)); m._touches.append(_bt(h, "Parole" if s <= 0 else "Suivre  %s" % Campagne.gros(s), N.jouer_poker.bind("suivre"), ok, true)); var peut: bool = ok and j.tapis > s
	_bt(h, " − ", N.regler_relance.bind(-1), peut); m._touches.append(_bt(h, ("Tapis  %s" if N.relance >= j.mise + j.tapis else ("Relancer à  %s" if N.P.haut > 0 else "Miser  %s")) % Campagne.gros(N.relance), N.jouer_poker.bind("relancer"), peut)); _bt(h, " + ", N.regler_relance.bind(1), peut); _bt(h, "Tout", N.regler_relance.bind(9), peut)
	m._txt(h, "Devant toi : %s" % Campagne.gros(j.tapis), 25, Hud.T2, Hud.IVOIRE).size_flags_vertical = Control.SIZE_SHRINK_CENTER
