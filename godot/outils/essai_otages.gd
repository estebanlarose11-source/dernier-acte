extends Node
## Otages et négociation des petits lieux, sans image : --otages. Chaque règle de pourparlers.gd, puis dix sièges joués passivement et en parlant.
var n := 0; var ko := 0; var s: Casse; var S: Dictionary
func v(x: bool, t: String, d = "") -> void:
	n += 1
	if not x: ko += 1; print("ESSAI RATÉ : ", t, " ", d)
func neuf(nb := 5, g := 5, o2 := {}) -> void:   # masqué, nb personnes attachées, la police arrive
	Carte.portes_neuves(); for k in Carte.d.gates: Carte.portes[k] = true
	Campagne.C = Campagne.neuve(); Campagne.C.cible = Carte.lieu; var o := Campagne.options(); o.graine = g; o.arr = "client"; o.man = "menace"; o.sor = "voiture"; o.merge(o2, true)
	s = Casse.pour(o.lieu, o, get_viewport().world_3d.direct_space_state); S = s.S; s.masquer(false); S.pl.x = float(s.P.devant[0]); S.pl.z = float(s.P.devant[2])
	while S.ot.size() < nb: s._gens("c", 2, s.P.devant[0] - 1.0, s.P.devant[2] - 0.6 * S.ot.size(), "")
	for i in S.ot.size(): S.ot[i].st = "sol" if i < nb else "parti"; S.ot[i].att = i < nb; S.ot[i].w = 999.0
	S.tSiege = S.t; tour(0.2)
func tour(t: float) -> void:
	var f: float = S.t + t; var i := 0
	while S.t < f and S.fin == null and i < 60000: s.pas(0.05); i += 1
func poste() -> int: return S.pol.filter(func(q): return q.st == "poste").size()
func rep(f: String) -> void: S.dlg = null; S.negT = 0.0; Pourparlers.effet(s, f)
func a(id: String) -> bool: return s.actions().any(func(q): return q.id.begins_with(id))
func _ready() -> void:
	Campagne.essai = true; seed(2); var murs := Node3D.new(); add_child(murs); Carte.charger("faubourg"); Carte.construire_murs(murs); await get_tree().physics_frame; await get_tree().physics_frame
	neuf(1); v(S.siege and not S.talk, "un seul otage : pas de pourparlers"); tour(3); v(S.pol.size() > 0 and S.pol[0].st == "va", "ils entrent tout de suite")
	neuf(5); v(S.talk and poste() >= 4, "cinq otages : ils encerclent", poste()); v(S.tens < 25, "tension basse au début", S.tens); tour(6); v(S.sonneOn > 0, "le téléphone sonne"); v(S.nV == 0, "pas d’assaut")
	v(s.appeler() and S.dlg != null and S.dlg.o.size() >= 3, "on décroche"); v(S.dlg.who == Pourparlers.QUI, "c’est la capitaine"); var t0: float = S.t; for i in 20: s.pas(0.05)
	v(S.t - t0 < 0.2, "le temps s’étire pendant la réponse", S.t - t0); var i := 0
	for q in S.dlg.o: if q[2] == "p_deux": i = S.dlg.o.find(q)
	var t1: int = S.tens; s.choisir(i); v(S.dlg == null and S.lib == 2 and S.tens < t1 or S.tens == 0, "deux otages relâchés", [S.lib, S.tens]); v(Pourparlers.tenus(s).size() == 3, "il en reste trois"); v(not s.appeler(), "elle ne répond pas deux fois de suite")
	tour(25); v(S.ot.filter(func(o): return o.st == "parti").size() == S.ot.size() - 3, "ils sont sortis par la porte", S.ot.map(func(o): return o.st))
	# la promesse
	neuf(5); rep("p_promet"); v(S.gage > S.t and S.gageN == 3, "promesse faite"); S.malT = 1e9; var p0: int = S.parole; S.tens = 0; s.tens = 0.0; tour(Pourparlers.GAGE + 1); v(S.gage == 0 and S.parole < p0 and S.tens >= 30, "promesse rompue : elle s’en souvient", [S.parole, S.tens])
	neuf(6); rep("p_promet"); p0 = S.parole; rep("p_tenir"); v(S.gage == 0 and S.parole > p0 and S.lib == 3, "promesse tenue", [S.parole, S.lib])
	# la ruelle
	var sortie: Array = s.P.arriere; var r3: Array = s.P.police3
	neuf(5); s.ouvrir_porte("arriere"); S.pl.x = float(r3[0]) * 0.4; S.pl.z = float(r3[2]); tour(0.3); v(not S.talk and poste() == 0, "sortir sans rien : le policier te voit")
	neuf(5); s.ouvrir_porte("arriere"); var o0: Dictionary = S.ot[0]; s.faire("emmener:0"); v(o0.st == "suit", "un otage te suit"); o0.x = float(r3[0]) * 0.45; o0.z = float(r3[2]); S.pl.x = float(r3[0]) * 0.4; S.pl.z = float(r3[2]); v(Pourparlers.bouclier(s, S.pl), "il est devant toi"); tour(0.3); v(S.talk, "avec un otage, ils ne tirent pas")
	S.pl.x = float(s.P.devant[0]); S.pl.z = float(s.P.devant[2]); tour(20); v(s.ecart(o0, S.pl) < 2.0, "il suit jusque dans la boutique", s.ecart(o0, S.pl)); v(a("lacher"), "on peut le laisser partir"); S.malT = 1e9; s.tens = 50.0; s.faire("lacher:0"); v(o0.st == "sort" and s.tens < 40, "relâché : la tension retombe", s.tens)
	neuf(5); S.parole = 9; var ok := 0; for k in 40: S.route = 0; s.tens = 0.0; rep("p_route"); ok += int(S.route > 0)
	v(ok > 28, "une parole tenue ouvre la ruelle", ok); neuf(5); S.parole = -2; ok = 0; for k in 40: S.route = 0; s.tens = 0.0; rep("p_route"); ok += int(S.route > 0)
	v(ok < 12, "sans confiance, elle refuse", ok); neuf(5); S.parole = 9; S.malT = 1e9; while S.route == 0: s.tens = 0.0; rep("p_route")
	S.sonne = 1e9; v(S.route == 1, "pas de piège quand elle te croit"); S.pl.x = float(r3[0]) * 0.4; S.pl.z = float(r3[2]); s.ouvrir_porte("arriere"); tour(1); v(S.talk, "la ruelle libre est vraiment libre"); S.pl.x = float(s.P.devant[0]); S.pl.z = float(s.P.devant[2]); s.tens = 0.0; for k in 24: s.tens = 0.0; tour(5)
	v(S.route == 0, "puis elle se referme")
	# les coups de feu, les blessés, les fuites
	neuf(5); var t2: float = s.tens; s.bruit(); v(S.talk and s.tens > t2 + 15, "un coup de feu fait monter la tension", s.tens); s.toucher_policier(S.pol[0], 20, false, true); v(not S.talk, "tirer sur un policier : l’assaut"); tour(3); v(S.nV == 1 and S.pol.any(func(q): return q.st == "va"), "ils entrent")
	neuf(5); s.tuer_otage(S.ot[1], true); v(S.tens >= 50, "un blessé : elle voit rouge", S.tens); s.appeler(); v(S.dlg.o.any(func(q): return q[2] == "p_medecin"), "un médecin est proposé"); rep("p_medecin"); v(S.ot[1].st == "parti" and S.tens < 40, "le blessé est soigné", S.tens)
	neuf(2); rep("p_deux"); tour(1); v(not S.talk, "plus d’otage : plus de pourparlers"); neuf(5); S.malT = S.t; tour(0.2); v(S.dlg != null and S.dlg.who == "Un otage", "un malaise"); v(S.dlg.def == S.dlg.o.size() - 1, "sans réponse, on continue"); var l0: int = S.lib; rep("p_mal1"); v(S.lib == l0 + 1, "il sort")
	# l'assaut libère les otages
	neuf(5); Pourparlers.rompre(s, "essai"); S.pl.x = float(s.P.enregistreur[0]); S.pl.z = float(s.P.enregistreur[2]); var q0: Dictionary = S.pol[0]; q0.w = 0.0; q0.x = S.ot[0].x + 0.8; q0.z = S.ot[0].z; q0.tt = 9.0; s._flic(q0, 0.05); v(S.ot[0].st == "sort", "pendant l’assaut, la police libère les otages", S.ot[0].st)
	# combien de temps gagne-t-on ?
	var seul := 0.0; var parle := 0.0
	for g in 6:
		neuf(5, g); var d: float = S.t
		while S.talk and S.t - d < 600: tour(1)
		seul += S.t - d
	for g in 6:
		neuf(6, g); var d: float = S.t
		while S.talk and S.t - d < 600:
			tour(1); if S.talk and S.dlg == null and (S.sonneOn > 0 or S.tens > 55): s.appeler()
			if S.dlg != null: s.choisir(0)
		parle += S.t - d
	print("ESSAI durée : %.0f s sans rien dire, %.0f s en parlant" % [seul / 6, parle / 6]); v(seul / 6 > 90, "le temps gagné sans parler", seul / 6); v(parle > seul * 1.25, "parler fait gagner du temps", parle / 6)
	print("ESSAI OTAGES : %d vérifications, %d ratées" % [n, ko]); get_tree().quit(1 if ko else 0)
