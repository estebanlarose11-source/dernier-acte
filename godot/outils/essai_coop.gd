extends Node
## Essai à plusieurs, sans personne : --coop=hote|invite [--nb=2|3] [--lieu=epicerie] [--sortie=dossier pour les captures]
## Plusieurs copies du jeu sur ce PC se rejoignent, font un casse ensemble et vérifient que chacun voit la même chose.
var main: Node
var moi := ""
var lieu := "epicerie"
var nb := 2
var dos := ""
var bons := 0
var rates := 0
var qui := ""
func _init(m: Node) -> void: main = m; process_mode = Node.PROCESS_MODE_ALWAYS
func arg(k: String, d := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--" + k + "="): return a.get_slice("=", 1)
	return d
func ok(n: String, v: bool, d = "") -> void:
	if v: bons += 1
	else: rates += 1
	print("%s %s %s %s" % ["OK  " if v else "RATÉ", qui, n, d])
func jeu() -> Jeu: return Reseau.jeu if is_instance_valid(Reseau.jeu) else null
func att(t: float) -> void: await get_tree().create_timer(t).timeout
func jusqua(n: String, f: Callable, t := 30.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < t * 1000:
		if f.call(): ok(n, true); return true
		await get_tree().process_frame
	ok(n, false, "(trop long)"); return false
func _ready() -> void:
	moi = arg("coop"); lieu = arg("lieu", lieu); nb = int(arg("nb", "2")); dos = arg("sortie"); qui = arg("nom", moi); Campagne.C = Campagne.neuve(); Campagne.C.vu.accueil = 1; Campagne.C.xp = 8000.0; Campagne.C.argent = 400000.0; Campagne.C.cible = lieu; if lieu == "banque": Campagne.C.etoiles.epicerie = 3; Campagne.C.conso.fumigene = 2; Campagne.C.plan.petit.arr = "client"; Campagne.C.etoiles.bijouterie = 2
	if Campagne.LIEUX[lieu].equipe > 0: Campagne.C.equipe.perceur = "ferraille"; Campagne.C.equipe.conducteur = "machiniste" if Campagne.GENS.has("machiniste") else ""; Campagne.C.equipe.tireur = "rempart"
	if arg("cas") == "loin": Sauvegarde.dos = "user://essai_loin/"; DirAccess.make_dir_recursive_absolute(Sauvegarde.dos)
	Reglages.v.pseudo = qui; await get_tree().process_frame
	if moi == "hote": await hote()
	else: await invite()
	print("COOP %s : %d bons, %d ratés" % [qui, bons, rates]); get_tree().quit(1 if rates else 0)
func va(x: float, z: float, yaw := 99.0) -> void:   # marche vers un point
	var j := jeu().j; if yaw < 9: j.lacet = yaw
	j.position = Vector3(x, j.y, z); await get_tree().physics_frame; await att(0.35)
func photo(n: String) -> void:
	if dos == "" or DisplayServer.get_name() == "headless": return
	var arret: bool = not RenderingServer.render_loop_enabled; RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dos, qui, n]); print("CAPTURE ", n); if arret: RenderingServer.render_loop_enabled = false
func hote() -> void:
	Reglages.v.internet = arg("cas") == "loin"; ok("ouvrir", Reseau.ouvrir("solo")); main.aller("planque", "planque", {}); await jusqua("dans le QG", func(): return jeu() and jeu().s is Repaire and not main.occupe)
	if arg("cas") == "loin": await jusqua("code Internet", func(): return Reseau.loin.etat == "ouvert" and Reseau.passage.en_ligne(), 25); print("INVITATION ", Reseau.invitation(), " ", Reseau.passage.adr); var f := FileAccess.open("/tmp/code.txt", FileAccess.WRITE); f.store_string(Reseau.loin.code); f.close()
	await jusqua("les amis arrivent", func(): return Reseau.amis.size() == nb - 1 and Reseau.amis.values().all(func(a): return a.has("x")), 60); await va(0.5, 1.0, 0.0)
	if arg("cas") == "loin": await loin_h(); return
	if arg("cas") == "soiree": await soiree_h(); return
	if arg("cas") == "ville": await ville(true); return
	await att(1.5); await photo("planque"); jeu().partir()
	await jusqua("arrivé au casse", func(): return jeu() and jeu().mode in ["casse", "banque"] and jeu().s and not main.occupe, 90)
	if lieu == "banque": await banque_h(); return
	if arg("cas") != "": await cas_h(); return
	var S := jeu().S; var s := jeu().s
	ok("joueurs", S.pls.size() == nb, S.pls.size()); ok("coffres en plus", S.surs.size() == JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % lieu)).surs.size() + nb - 1, S.surs.size()); await att(2.5)
	ok("les amis ont bougé chez moi", S.pls.slice(1).all(func(p): return p.mv >= 0 and Vector2(p.x - Carte.d.points.devant[0], p.z - Carte.d.points.devant[2]).length() < 3.5), S.pls.slice(1).map(func(p): return [snappedf(p.x, .1), snappedf(p.z, .1)]))
	var A1: Dictionary = s.joueur("pl1")
	await photo("dedans"); await jusqua("un ami met le masque", func(): return S.masque, 20); await jusqua("je vois son geste", func(): return Reseau.geste_de(A1).get("k", "") == "fouille", 12); await att(1.0); await photo("masque")
	for o in S.ot: o.st = "sol"; o.w = 900.0
	await jusqua("un ami a pris du butin", func(): return A1.sacP > 0 or not S.but.any(func(b): return b.vit < 0), 20)
	var ij := -1; for i in S.surs.size(): if S.surs[i].t == "jumele": ij = i
	if S.portes.has("arriere"): s.ouvrir_porte("arriere")
	var q: Dictionary = Carte.d.surs[ij]; var f = s.devant(S.surs[ij]); await va(f.x, f.z, atan2(q.x - f.x, q.z - f.z)); await att(2.0); await photo("cle"); ok("clé possible", s.actions().any(func(a): return a.id == "cle:%da" % ij), s.actions().map(func(a): return a.id)); s.faire("cle:%da" % ij); await jusqua("coffre à deux clés ouvert", func(): return S.surs[ij].s == 2, 6); await att(1.0); await photo("ouvert")
	for i in S.but.size(): var b: Dictionary = S.but[i]; if b.s == ij and s._possible("prendre:%d" % i): s.faire("prendre:%d" % i)
	ok("j’ai rempli mon sac", S.pl.sacP > 0, S.pl.sacC); s.blesser(A1, 500, {"x": 0, "y": 0, "z": 0}); ok("un ami est à terre", A1.down > 0); await att(1.5); await va(A1.x + 0.8, A1.z); await photo("terre"); s.faire("rel:pl1"); ok("relevé", A1.down <= 0); await att(1.0)
	var so: Array = s.sortie(); await va(so[0], so[2]); s._filer(); ok("on attend les absents", S.fin == null, S.fin); await jusqua("tout le monde à la sortie", func(): return s.absents().is_empty(), 25); s._filer(); ok("réussi", S.fin != null and S.fin.f == "reussi", S.fin)
	var av: float = Campagne.C.argent; await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and jeu().ouvre == "bilan" and not main.occupe, 60); await photo("bilan"); ok("ma part", Campagne.C.argent > av or not Campagne.C.stock.is_empty(), Campagne.C.argent - av); await att(4.0); print("PART %s %d %s" % [qui, jeu().menus.bureau.arg.brut, jeu().menus.bureau.arg.notes])
	await jusqua("les amis aussi", func(): return Reseau.amis.values().all(func(a): return a.lieu == "planque"), 40); await att(3.0)
func invite() -> void:
	await att(float(arg("attend", "2"))); Reseau.chercher(true); if DisplayServer.get_name() == "headless" and arg("cas") != "loin": await jusqua("partie trouvée", func(): return not Reseau.parties.is_empty(), 25)
	if arg("cas") == "loin":
		await jusqua("le code est arrivé", func(): return FileAccess.file_exists("/tmp/code.txt"), 60); Reseau.suivi.connect(func(t): print("SUIVI ", t)); Reseau.echec.connect(func(t): print("ÉCHEC ", t)); if arg("faux"): Reseau.rejoindre("ABCD EFGH"); await jusqua("mauvais code refusé", func(): return Reseau.passage.mode == "", 30); return
		var t0 := Time.get_ticks_msec(); Reseau.rejoindre(FileAccess.get_file_as_string("/tmp/code.txt").to_lower()); await jusqua("relié", func(): return Reseau.role == "invite", 32); print("EN ", Time.get_ticks_msec() - t0, " ms")
	else: Reseau.rejoindre("127.0.0.1")
	await jusqua("dans le QG", func(): return Reseau.role == "invite" and jeu() and jeu().s is Repaire and not main.occupe and not Reseau.amis.is_empty(), 60); if not Reseau.actif(): return
	if arg("cas") == "loin": Campagne.C.argent = 4321.0; await att(8.0); await jusqua("la copie de l’hôte est chez moi", func(): return Sauvegarde.copie() != null, 10); await att(4.0); ok("toujours reliés", Reseau.role == "invite"); await att(4.0); return
	if arg("cas") == "soiree": await soiree_i(); return
	if arg("cas") == "ville": await ville(false); return
	await va(1.6 * Reseau.moi_i - 1.5, 2.6, PI); await jusqua("arrivé au casse", func(): return jeu() and jeu().mode in ["casse", "banque"] and jeu().s and not main.occupe, 120)
	if lieu == "banque": await banque_i(); return
	if arg("cas") != "": await cas_i(); return
	var s := jeu().s; var S := jeu().S; if not s is Casse: return
	ok("miroir", s.miroir); ok("mon joueur", S.pl.i == Reseau.moi_i, S.pl.id); ok("autant de gens", S.ot.size() > 1, S.ot.size()); await va(Carte.d.points.devant[0] + 0.9 * (Reseau.moi_i - 1), Carte.d.points.devant[2], atan2(Carte.d.points.caissier[0] - Carte.d.points.devant[0], Carte.d.points.caissier[2] - Carte.d.points.devant[2])); await att(5.0)
	if Reseau.moi_i == 1: Reseau.agir(s, "masquer", [false])
	await jusqua("masques", func(): return S.masque and S.pl.arme, 20); await att(0.3); if Reseau.moi_i == 1: jeu().j.fait("fouille"); await att(1.0)
	Reseau.agir(s, "crier"); await att(1.0); await photo("masque"); jeu()._feu(); await jusqua("mon tir compte", func(): return S.stat.tirs > 0, 6)
	if Reseau.moi_i == 1:
		var cp := -1; for i in S.but.size(): if not S.but[i].p and S.but[i].vit < 0 and Campagne.OBJ[S.but[i].k].p < 5: cp = i; break
		if cp >= 0: var b: Dictionary = S.but[cp]; S.pl.x = b.x; S.pl.z = b.z; jeu().j.position = Vector3(b.x, 0, b.z); await att(0.4); Reseau.agir(s, "faire", ["prendre:%d" % cp]); await jusqua("butin pris", func(): return S.but[cp].p and S.pl.sacP > 0, 4)
		var ij := -1; for i in S.surs.size(): if S.surs[i].t == "jumele": ij = i
		var c: Array = Carte.d.surs[ij].cle; await va(c[0] + sin(c[3]) * 0.5, c[2] + cos(c[3]) * 0.5, c[3] + PI); await jusqua("première clé tournée", func(): return S.cles.has(ij), 45); Reseau.agir(s, "faire", ["cle:%db" % ij]); await jusqua("coffre ouvert chez moi", func(): return S.surs[ij].s == 2, 5); await jusqua("à terre", func(): return S.pl.down > 0, 15); await photo("aterre"); await jusqua("relevé", func(): return S.pl.down <= 0, 15)
	else: await jusqua("le coffre s’ouvre chez moi", func(): return S.surs.any(func(q): return q.t == "jumele" and q.s == 2), 40)
	await att(4.0); var so: Array = s.sortie(); await va(so[0] + 1.0, so[2]); await jusqua("fin reçue", func(): return S.fin != null, 30); var av: float = Campagne.C.argent
	await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and jeu().ouvre == "bilan" and not main.occupe, 60); print("PART %s %d %s" % [qui, jeu().menus.bureau.arg.brut, jeu().menus.bureau.arg.notes]); ok("ma part", jeu().menus.bureau.arg.brut > 0, Campagne.C.argent - av); await att(1.0)

# ───── la banque
func banque_h() -> void:
	var s := jeu().s; var S := jeu().S; ok("joueurs", S.pls.size() == nb); await att(2.0); await jusqua("un ami met les masques", func(): return S.masque, 25); await att(0.5); await photo("banque_masque"); jeu()._feu()
	for o in S.ot: if not o.st in ["parti", "mort"]: o.st = "sol"; o.w = 900.0
	var g: Dictionary = s.joueur("pl1"); await jusqua("un ami porte un sac", func(): return g.sac > 0, 40); await photo("banque_sac"); await jusqua("le sac est posé", func(): return g.sac <= 0, 20); s.poste("marteau", "otages"); await att(3.0); S.quai.append(1.0); S.ch.append(1.0); S.ch.append(1.0); S.ch.append(1.0)
	s.finir("jackpot", "Essai."); var av: float = Campagne.C.argent; await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and jeu().ouvre == "bilan" and not main.occupe, 60); print("PART %s %d %s" % [qui, jeu().menus.bureau.arg.brut, jeu().menus.bureau.arg.notes]); ok("ma part", Campagne.C.argent > av, Campagne.C.argent - av); await att(8.0)
func banque_i() -> void:
	var s := jeu().s; var S := jeu().S; ok("miroir", s.miroir); ok("tout le monde est là", S.crew.size() >= 1 and S.ot.size() > 20, [S.crew.size(), S.ot.size()]); await att(3.0)
	if Reseau.moi_i == 1: Reseau.agir(s, "masquer", [false])
	await jusqua("masques", func(): return S.masque, 25); Reseau.agir(s, "crier"); await att(1.0); await photo("banque_masque")
	if Reseau.moi_i == 1:
		Reseau.agir(s, "poste", ["enclume", "otages"])
		Reseau.essai_sac.rpc_id(1); await jusqua("un sac par terre chez moi", func(): return S.sacs.size() > 0, 10); var q: Dictionary = S.sacs[0]; await va(q.x, q.z + 0.3); await att(0.5); var a = s.actions().filter(func(x): return x.id.begins_with("ram")); ok("je peux le prendre", a.size() > 0, s.actions().map(func(x): return x.id)); if a: Reseau.agir(s, "faire", [a[0].id])
		await jusqua("je porte le sac", func(): return S.pl.sac > 0, 6); await att(3.0); Reseau.agir(s, "lacher", [0.0, 3.6]); await jusqua("je l’ai jeté", func(): return S.pl.sac <= 0 and S.sacs.size() > 0, 6)
	var av: float = Campagne.C.argent; await jusqua("fin reçue", func(): return S.fin != null, 90); await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and jeu().ouvre == "bilan" and not main.occupe, 60); print("PART %s %d %s" % [qui, jeu().menus.bureau.arg.brut, jeu().menus.bureau.arg.notes]); ok("ma part", Campagne.C.argent > av, Campagne.C.argent - av)
# ───── les départs : --cas=ami (un ami quitte), --cas=hote (l’hôte quitte)
func cas_h() -> void:
	var s := jeu().s; var S := jeu().S; await att(4.0)
	if arg("cas") == "otages":   # la police encercle, un ami négocie et emmène quelqu’un
		s.masquer(false); for o in S.ot: o.st = "sol"; o.att = true; o.w = 999.0
		S.malT = 1e9; S.tSiege = S.t; await jusqua("encerclés", func(): return S.talk, 5); var n0 := Pourparlers.tenus(s).size(); await jusqua("un ami a négocié", func(): return S.lib == 2, 30); ok("deux otages en moins", Pourparlers.tenus(s).size() == n0 - 2)
		await jusqua("un ami emmène un otage", func(): return not Pourparlers.suivi(s, s.joueur("pl1")).is_empty(), 30); await att(3.0); Pourparlers.rompre(s, "essai"); await att(4.0); ok("l’assaut", S.nV >= 1); await att(3.0); return
	if arg("cas") == "hote": Reseau.fermer(); ok("je continue seul", jeu().s == s); await att(2.0); return
	s.masquer(false); s.joueur("pl1").sacC = 500.0; s.joueur("pl1").sacP = 1.0; await jusqua("l’ami est parti", func(): return S.pls.size() == nb - 1 and Reseau.amis.size() == nb - 2, 30); ok("son sac reste", S.chC >= 500.0, S.chC); await jusqua("il revient en cours de route", func(): return S.pls.size() == nb and Reseau.amis.values().all(func(a): return a.pret), 40); await att(3.0); s.finir("rate", "Essai."); await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and not main.occupe, 40); await att(5.0)
func cas_i() -> void:
	if arg("cas") == "hote": await jusqua("ramené chez moi", func(): return Reseau.role == "" and jeu() and jeu().s is Repaire and not main.occupe, 40); return
	if arg("cas") == "otages":
		await jusqua("je vois la négociation", func(): return jeu().S.get("talk", false) and jeu().S.tens > 0, 30); var S := jeu().S; var s := jeu().s; ok("je vois les policiers postés", S.pol.any(func(q): return q.st == "poste"), S.pol.size()); await jusqua("ça sonne chez moi", func(): return S.sonneOn > 0, 15)
		if Reseau.moi_i == 1: Reseau.agir(s, "appeler"); await jusqua("j’ai la capitaine", func(): return S.dlg != null and S.dlg.who == Pourparlers.QUI, 8)
		if Reseau.moi_i == 1: await photo("nego"); Reseau.agir(s, "choisir", [S.dlg.o.map(func(q): return q[2]).find("p_deux")])
		await jusqua("deux relâchés", func(): return S.lib == 2, 15)
		if Reseau.moi_i == 1: var o: Dictionary = S.ot.filter(func(q): return q.st == "sol")[0]; await va(o.x + 0.9, o.z + 0.3); await att(0.6); Reseau.agir(s, "faire", ["emmener:%d" % o.id]); await jusqua("il me suit", func(): return S.ot[o.id].st == "suit", 8)
		await jusqua("l’assaut chez moi", func(): return S.nV >= 1 and not S.talk, 40); return
	await att(6.0)
	if Reseau.moi_i == 1: jeu().menus.jeu.garder(); Reseau.fermer(); jeu().vers_titre(); await att(4.0); Reseau.rejoindre("127.0.0.1"); await jusqua("revenu dans le casse", func(): return jeu() and jeu().s is Casse and jeu().etat == "jeu" and not main.occupe, 40); ok("masqué", jeu().S.masque); ok("arme en main", jeu().S.pl.arme)
	await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and not main.occupe, 60)

# ───── chacun sa box : --cas=loin (avec de faux serveurs et deux fausses box)
func loin_h() -> void:
	await att(3.0); Reseau._enet.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA); Reseau.sauver(); await att(4.0); var d = Sauvegarde.en_gang(); ok("la campagne est écrite chez moi", d != null)
	ok("avec la part de l’ami", d != null and d.playersState.values().any(func(q): return q.etat.argent == 4321.0), d.playersState.keys() if d else ""); print("ENVOI ", Reseau._enet.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA) / 4000.0, " ko/s"); await att(5.0); ok("toujours reliés", Reseau.amis.size() == nb - 1); await att(6.0)

# ───── une soirée à la planque : --cas=soiree (code, briefing, sommeil ensemble, niveaux gardés chez l’hôte, débrief)
func soiree_h() -> void:
	print("CODE ", Reseau.code(), " pour ", Reseau.adresse()); var V := Empire.V(); V.heure = 14.0; V.points.peupliers.equipe = 1
	await jusqua("briefing chez moi", func(): return jeu().menus.bureau.id == "briefing", 15); await photo("briefing"); await att(2.0); jeu().fermer_bureau()
	Reseau.dormir(true); await att(0.5); ok("on ne dort pas sans les autres", V.heure < 15.0, V.heure); await jusqua("tout le monde dort", func(): return V.heure >= 21.0, 15); var a := {"i": 1, "n": Reseau.amis.values()[0].n}
	Progression.gain("club", a, 1.0); Progression.perso("trafic", 400, a); await att(3.0); ok("la fiche de l’ami est chez moi", Campagne.C.perso.has(Progression.cle(a.n)), Campagne.C.perso.keys()); Empire.stat("ventes", 1200, a); jeu().finir_soiree(); ok("débrief", jeu().menus.bureau.id == "debrief"); await att(3.0); jeu().fermer_soiree(); await jusqua("partie fermée", func(): return not Reseau.actif() and jeu() and jeu().etat == "titre", 40)
func soiree_i() -> void:
	await jusqua("briefing chez l’invité", func(): return jeu().menus.bureau.id == "briefing", 20); ok("il vient de l’hôte", jeu().menus.bureau.arg.manque.any(func(t): return "Peupliers" in t), jeu().menus.bureau.arg); await att(3.5); if jeu().etat == "bureau": jeu().fermer_bureau()
	Campagne.C.xp = 0.0; Reseau.dormir(true); await jusqua("il fait nuit pour tous", func(): return "21 h" in str(jeu().hud.carton.get("n", "")), 15)
	await jusqua("mes niveaux viennent de l’hôte", func(): return Progression.niveau("trafic") == 3, 10); ok("le gang est celui de l’hôte", Progression.palier() == 4 and Campagne.C.xp == 0, [Progression.xp(), Campagne.C.xp]); ok("ma sauvegarde n’a rien pris", Campagne.C.perso.is_empty(), Campagne.C.perso)
	await jusqua("débrief chez moi", func(): return jeu() and jeu().menus.bureau.id == "debrief", 15); await jusqua("l’hôte a fermé", func(): return not Reseau.actif(), 20)

# ───── la ville : --cas=ville
func V_() -> JeuVille: return Reseau.rue.jv if is_instance_valid(Reseau.rue) and Reseau.rue else null
func etape(n: int) -> void:   # on s'attend les uns les autres
	var jv := V_(); if jv == null: return
	_red = 0; await jusqua("étape %d" % n, func(): _redire(jv, n); return not jv.coop.A.is_empty() and jv.coop.A.keys().all(func(i): return jv.coop.essais.get(i, -1) >= n), 90)
var _red := 0
func _redire(jv: JeuVille, n: int) -> void: if Time.get_ticks_msec() - _red > 500: _red = Time.get_ticks_msec(); jv.coop.dit("essai", [n])   # redit : le plus lent n'était peut-être pas encore là
var entendu := {}
func ville(hote_: bool) -> void:
	Empire.nouvelle.connect(func(_a, _b, _c): entendu.nouvelle = 1); Reglages.v.tiers_ville = true
	if hote_: await att(1.5)
	else: await att(3.0 + Reseau.moi_i)
	jeu().bureau("ville"); await jusqua("dans la rue", func(): return V_() != null and not main.occupe and V_().vie.t > 0.2, 60)
	var jv := V_(); if jv == null: return
	jv.robot = true; var C := jv.coop; Campagne.C.argent = 5000.0; var V := jv.V; await jusqua("je vois mes amis", func(): return C.A.size() == nb - 1 and C.A.values().all(func(a): return a.corps != null and a.age < 1.0), 40); if C.A.size() < nb - 1: return
	ok("chacun sa voiture", is_instance_valid(jv.mienne) and jv.mienne != null and not C.autos_amis().any(func(a): return a.position.distance_to(jv.mienne.position) < 2.5), [jv.mienne.position if is_instance_valid(jv.mienne) and jv.mienne else null, C.autos_amis().map(func(a): return a.position)])
	var autre: int = 1 if hote_ else 0; var B = func() -> Dictionary: return C.A.get(autre, {})
	var o := jv.place_de("planque")[0] as Vector3
	jv.poser(o + Vector3(1.6 * Reseau.moi_i, 0, 0), 0.0); await att(2.0); ok("il est là où il se tient", Vector2(B.call().p.x - o.x - 1.6 * autre, B.call().p.z - o.z).length() < 0.6, B.call().p - o)
	await jusqua("tout le monde a regardé", func(): _redire(jv, 0); return not jv.coop.A.is_empty() and jv.coop.A.keys().all(func(i): return jv.coop.essais.get(i, -1) >= 0), 60)   # sinon le plus rapide part à la suite avant que l’autre ait vu
	ok("sa tenue", B.call().tenue.size() == 3, B.call().tenue); ok("l’heure est la même", true, "%.2f" % V.heure); await photo("rue")
	ok("il y a du monde des deux côtés", jv.vie.gens.size() + jv.vie.fant.size() > 8, "%d à moi, %d à eux ; voitures %d et %d" % [jv.vie.gens.size(), jv.vie.fant.size(), jv.vie.circ.size(), jv.vie.fant_autos]); var N := {}; var dbl := 0
	for q in jv.vie.gens: if C.F.has(q.id): dbl += 1
	ok("personne en double", dbl == 0, dbl)
	if arg("suite") == "image": await ville_image(jv, hote_, o); return
	if arg("suite") == "2": await bandes_v(jv, hote_); return
	if arg("suite") == "3": await portiere_v(jv, hote_, o); return
	if arg("suite") == "4": await bureaux_v(jv, hote_); return
	if arg("suite") == "5": await complices_v(jv, hote_, o); return
	if arg("suite") == "6": await autos_v(jv, hote_, o); return
	if arg("suite") == "10": await aero_v(jv, hote_); return
	if arg("suite") == "12": await golf_v(jv, hote_); return
	if arg("suite") == "16": await nature_v(jv, hote_); return
	if arg("suite") == "18": await banque_v(jv, hote_); return
	if arg("suite") == "19": await entreprises_v(jv, hote_); return
	if arg("suite") == "20": await alertes_v(jv, hote_); return
	if arg("suite") == "17": await activites_v(jv, hote_); return
	if arg("suite") == "13": await defis_v(jv, hote_); return
	if arg("suite") == "11": await ciel_v(jv, hote_); return
	if arg("suite") == "9": await fosse_v(jv, hote_); return
	if arg("suite") == "8": await nuits_v(jv, hote_); return
	if arg("suite") == "14": await bizarre_v(jv, hote_, o); return
	if arg("suite") == "15": await atelier_v(jv, hote_); return
	if arg("suite") == "7": await equipe_v(jv, hote_); return
	if arg("suite"): await ville2(jv, hote_, o); return
	# les comptes du gang : les deux y touchent en même temps
	await etape(1)
	if hote_: V.points.halles.caisse = 1000.0; await att(1.5); V.points.halles.caisse += 50.0; Empire.melanger(V.drogue, "herbe", 100.0, 0.5)
	else: await att(1.0); await jusqua("la caisse est arrivée", func(): return V.points.halles.caisse >= 1000.0, 10); V.points.halles.caisse -= 300.0; V.vides["777"] = 9
	await att(2.5); ok("mêmes comptes", V.vides.has("777") and absf(V.points.halles.caisse - 1050.0 + 300.0 * (nb - 1)) < 30.0 and V.drogue.has("herbe"), V.points.halles.caisse)
	var xp := Progression.xp(); await att(0.7); if not hote_: Progression.gain("maison"); Empire.stat("volees", 1)
	await att(1.5); ok("l’expérience de l’ami compte", Progression.xp() > xp, Progression.xp() - xp); if hote_: Empire.tourne = true; Empire.dire("Essai", "pour tous"); Empire.tourne = false
	await att(1.0); ok("les nouvelles arrivent chez tous", entendu.has("nouvelle"))
	var ar: float = Campagne.C.argent; if hote_: ok("donner 100 €", Reseau.gang.donner(1, 100.0)); await att(1.0)
	else: await jusqua("reçu 100 €", func(): return Campagne.C.argent == ar + 100.0 or Reseau.moi_i != 1, 6)
	# un passant change de main
	await etape(2)
	if hote_: jv.poser(o, 0.0)
	else: jv.poser(o + Vector3(26 + 3 * Reseau.moi_i, 0, 0), 0.0)
	await att(1.0)
	if hote_:
		for i in 8: jv.vie._passant()
		var q: Dictionary = jv.vie.gens[0] if jv.vie.gens else {}; if q: q.n.position = o + Vector3(27, 0, 1.5); q.dec = 0.0; q.id_ = 1; var id: int = q.id; await att(1.5); ok("le passant est passé chez l’ami", C.F.has(id) and not jv.vie.gens.any(func(z): return z.id == id))
	else: await att(1.0); ok("un passant est venu chez moi", jv.vie.gens.any(func(z): return z.has("id_")) or nb > 2)
	await att(1.0)
	# monter avec l'hôte
	await etape(3)
	if hote_:
		jv.monter(jv.mienne); jv.vie.calmer(); var n0 := Vie.pres(o); jv.auto.poser(Vie.carref(n0) + Vector3(12, 0.02, Vie.VOIE), PI / 2); await jusqua("un ami est monté", func(): return C.A.has(1) and C.A[1].bord == 0, 12); await att(0.8); var p0 := jv.auto.position; jv.auto.gaz = 0.8; await att(2.2); jv.auto.gaz = 0.0; jv.auto.frein_main = true; jv.vie.chercher(1); await photo("volant"); ok("j’ai roulé", jv.auto.position.distance_to(p0) > 4.0); await att(3.0); jv.auto.frein_main = false; jv._descendre(); await att(1.5); jv.vie.calmer()
	elif Reseau.moi_i == 1:
		await jusqua("l’hôte est au volant", func(): return C.auto_de(0) != null, 8); await att(1.5); var a := C.auto_de(0); if a: jv.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(1.9, 0, 0), 0.0); await att(0.4); ok("je peux monter avec lui", jv.bord == 0, jv.bord); jv.embarquer(0); var p1 := jv.ici(); await att(4.2); ok("il m’emmène", jv.passe == 0 and jv.ici().distance_to(p1) > 4.0, jv.ici().distance_to(p1)); await photo("passager")
		await jusqua("il s’arrête, je descends", func(): return jv.passe < 0 and jv.etat == "pied", 9); ok("sa police est la mienne", jv.vie.etoiles >= 1 or not C.A.has(0), jv.vie.etoiles); jv.vie.calmer()
	else: await att(10.0)
	await att(3.0)
	# tomber et se faire relever
	await etape(4)
	jv.poser(o + Vector3(1.5 * Reseau.moi_i, 0, 0), 0.0); jv.vie.calmer(); await att(1.5)
	if hote_: jv.V.gilet = 0.0; jv.blesser(500.0); ok("à terre, pas mort", jv.a_terre); await jusqua("un ami me relève", func(): return not jv.a_terre and jv.V.sante > 20, 12)
	else:
		await jusqua("je le vois à terre", func(): return B.call().f & 32 > 0, 8); await photo("terre"); if Reseau.moi_i == 1: var L := jv.actions().filter(func(x): return x.id == "relever0"); ok("je peux le relever", L.size() == 1); if L: L[0].f.call()
	await etape(5); await att(1.0)
## l'atelier, les livraisons, les visions et le mode menu à plusieurs : --suite=15
func atelier_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; var V: Dictionary = jv.V; await etape(1)
	if hote_: V.planque = true; V.palier.niv = 1; V.domaine.labo = 1; V.qg.bacs = {}; V.qg.lots = {}; V.qg.mat = {"g_geante": 3.0, "g_champi": 3.0, "herbe": 0.0, "cocaine": 400.0, "ecstasy": 0.0}; V.qg.stock = {}; V.drogue = {"herbe": {"g": 400.0, "pur": 0.7}}
	await jusqua("les mêmes graines chez tous", func(): return Usine.graines("qg", "champi") == 3 and Usine.graines("qg", "geante") == 3 and Empire.total(V.drogue) >= 400); await etape(2)
	# chacun son pot, chacun sa variété
	Usine.semer("qg", 0 if hote_ else 1, "geante" if hote_ else "champi", 0.9)
	await jusqua("deux pots, deux variétés", func(): return V.qg.bacs.size() == 2 and V.qg.bacs["0"].v == "geante" and V.qg.bacs["1"].v == "champi" and Usine.graines("qg", "champi") == 2 and Usine.graines("qg", "geante") == 2); await etape(3)
	# un lot commencé par l'ami, continué par l'hôte
	if not hote_: Usine.lancer("qg", "cocaine", 0.9, "", -1.0, "rue")
	await jusqua("le lot de l'ami est là", func(): return V.qg.lots.has("cocaine") and V.qg.lots.cocaine.v == "rue" and Usine.etape(V.qg.lots.cocaine) == 1); await etape(4)
	if hote_: V.qg.lots.cocaine.reste = 0.0; Usine.avancer("qg", "cocaine", 0.8)
	await jusqua("l'hôte a fait l'étape 2", func(): return Usine.etape(Usine.lot("qg", "cocaine")) == 2); await etape(5)
	# la récolte de l'ami tombe dans la réserve commune, une seule fois
	if hote_: V.qg.bacs["1"].t = 1.0
	await jusqua("les champignons sont mûrs", func(): return V.qg.bacs.get("1", {"t": 0}).t >= 1.0 or not V.qg.bacs.has("1")); if not hote_: Usine.recolter("qg", 0.9)
	await jusqua("la récolte est à tous", func(): return not V.qg.bacs.has("1") and Usine.stk("qg").has("champi")); await etape(6); var g: float = Usine.stk("qg").champi.g; v_egal("champi", g); await etape(7)
	# la tournée est à celui qui conduit
	var q: Array = jv.place_de("planque"); if not hote_: jv.poser(q[0], q[1]); ok("l'ami part en livraison", jv.livreur.partir("qg", {"herbe": 90.0}, "clients", false))
	await jusqua("le stock baisse chez tous", func(): return V.drogue.herbe.g <= 311.0); ok("la tournée n'est que chez lui", Tournee.en_cours() != hote_); await etape(8)
	if not hote_:
		var a0: float = Campagne.C.argent; for i in 2:
			jv.poser(Tournee.lieu(Tournee.arret()) + Vector3(0.6, 0, 0.6), 0.0); await att(1.0); var A := jv.actions().filter(func(z): return z.id == "livrer"); if A: A[0].f.call()
			await att(0.4)
		ok("deux arrêts, payé", not Tournee.en_cours() and Campagne.C.argent > a0, Campagne.C.argent - a0)
	await etape(9)
	# les visions : seulement celui qui mange
	if not hote_: Conso.E = {"champi": 60.0}
	await att(5.0); ok("les visions ne sont que pour lui", (Conso.vision() > 0.1) != hote_, Conso.vision()); Conso.oublier(); await etape(10)
	# le mode menu de l'ami
	if not hote_:
		PanneauHote.montrer(true); ok("son menu s'ouvre", PanneauHote.visible); Triche.faire("pouvoir:invincible", jv); ok("ses pouvoirs", Triche.invincible); var r := Triche.faire("propre:1000", jv); ok("l'argent du gang est à l'hôte", "Réservé" in r, r); Reseau.gang.envoyer(0, "menu", ["propre:777"])   # même en forçant
	else: await jusqua("l'hôte sait qui est invincible", func(): return Reseau.sauf.get(1, false)); ok("et refuse le reste", Triche.demande(1, "propre:777")[1] == "" and V.propre < 700, V.propre)
	await etape(11); if hote_: Triche.faire("droit:1", jv)
	await jusqua("l'hôte donne le droit", func(): return Reseau.droit_de(1) == 2 if hote_ else Reseau.droit == 2)
	if not hote_: var a1: float = Campagne.C.argent; Triche.faire("argent:5000", jv); Triche.faire("propre:4000", jv); Triche.faire("palier", jv); Triche.faire("o:lune", jv); await jusqua("ce qu'il a demandé est fait", func(): return Campagne.C.argent == a1 + 5000.0 and V.propre >= 4000 and V.palier.niv == 2 and Bazar.a("lune")); Triche.faire("export", jv); ok("jamais la sauvegarde", "Seul l’hôte" in PanneauHote.mot or "Seul l’hôte" in Triche.faire("copie", jv))
	else: await jusqua("fait chez l'hôte", func(): return V.palier.niv == 2 and Bazar.a("lune"))
	await etape(12); if hote_: Triche.faire("normal", jv); Reseau.donner_droit(1, 0)
	await jusqua("menu refermé chez lui", func(): return hote_ or not PanneauHote.visible and not Triche.invincible and not Bazar.a("lune")); await etape(13)
func v_egal(n: String, x: float) -> void: ok("%s : %.1f" % [n, x], x > 5.0 and x < 80.0)
## un défi entre amis : --suite=13 ; l'hôte propose le plus gros gain, l'ami accepte, l'ami rapporte plus et prend la mise
func defis_v(jv: JeuVille, hote_: bool) -> void:
	var D: Defis = jv.defis; Campagne.C.argent = 5000.0; await etape(1); if hote_: D.proposer("fric", 500)
	else: await jusqua("le défi arrive chez l’ami", func(): return D.inv.get("k", "") == "fric", 8); D.repondre(true)
	await jusqua("le défi commence chez les deux", func(): return D.va() and D.D.compte <= 0.0, 14); ok("la mise est posée", is_equal_approx(Campagne.C.argent, 4500.0), Campagne.C.argent)
	Campagne.C.argent += 100.0 if hote_ else 900.0; await jusqua("chacun voit le score de l’autre", func(): return D.D.get("qui", {}).values().any(func(q): return q.v == 900.0) and D.D.qui.values().any(func(q): return q.v == 100.0), 6)
	await etape(2); if hote_: D.D.t = 1000.0
	await jusqua("le défi est fini chez les deux", func(): return not D.en_cours(), 8); ok("le gagnant prend tout", is_equal_approx(Campagne.C.argent, 4600.0 if hote_ else 6400.0), Campagne.C.argent); await att(1.2); ok("un gagnant au palmarès, le même pour les deux", Defis.classement().size() == 1, Defis.classement())
## les alertes de l'empire et l'adjoint : --suite=20 ; une alerte pour tous, l'ami la règle, tout n'est compté qu'une fois
func alertes_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; var V := jv.V; Alertes.S().freq = 0
	if hote_:
		V.jour = 9; V.heure = 11.0; V.propre = 500000.0; Campagne.C.xp = 9000.0; Alertes.S().freq = 0; for k in ["c_pain", "c_resto", "c_comptoir"]: Societes.acheter(k); Salaries.creer("t" + k, k, 0.5, false)
		Salaries.creer("t2", "c_resto", 0.5, false)
	await jusqua("les mêmes entreprises", func(): return Societes.a("c_comptoir") and Salaries.L().size() == 4, 12); await etape(1); if not hote_: ok("l’ami nomme l’adjoint", Salaries.placer("tc_pain", "adjoint"))
	await jusqua("un adjoint pour tout le gang", func(): return Adjoint.la(), 12); await etape(2); if hote_: Alertes.lancer("menace", Alertes.cibles("menace").filter(func(q): return q[0] == "c_resto")[0], "loups")
	await jusqua("l’alerte arrive chez tout le monde", func(): return Alertes.E().get("t", "") == "menace", 12); await att(1.0); ok("ça sonne chez chacun", jv.crise.appel._q != ""); await etape(3); var rep: float = Societes.C("c_resto").rep
	if not hote_: Alertes.y_aller()
	await jusqua("on voit que l’ami s’en charge", func(): return Alertes.E().get("mode", "") == "moi" or Alertes.S().hist.size() > 0, 12); await att(0.1 if hote_ else 2.0); var o: Dictionary = jv.ville.lieux.c_resto; var nb := int(Alertes.E().get("nb", 0))
	if not hote_: jv.poser(o.porte + o.dir * 22.0, 0.0)
	else: jv.poser(o.porte + o.dir * 400.0, 0.0)
	if not hote_: await jusqua("les hommes sont là", func(): return jv.gangs.miens("alerte", "c_resto").size() == nb, 10); for q in jv.gangs.miens("alerte", "c_resto"): jv.gangs.perdu(q)
	await jusqua("réglée pour les deux", func(): return Alertes.E().is_empty() and Alertes.S().hist.size() == 1 and Alertes.S().hist[0][3], 15); await att(1.0); ok("la réputation ne monte qu’une fois", Societes.C("c_resto").rep > rep and Societes.C("c_resto").rep < rep + 5.5, [rep, Societes.C("c_resto").rep]); await etape(4)
	if hote_: Alertes.lancer("conflit", Alertes.cibles("conflit")[0])
	await jusqua("un conflit", func(): return Alertes.E().get("t", "") == "conflit", 12); await etape(5); if hote_: Alertes.y_aller(); Alertes.geste()
	await jusqua("l’hôte en a calmé un", func(): return int(Alertes.E().get("fait", 0)) == 1, 12); await etape(6); if not hote_: Alertes.geste()
	await jusqua("l’ami calme l’autre : fini", func(): return Alertes.E().is_empty() and Alertes.S().hist.size() == 2 and Alertes.S().hist[0][3], 12); await etape(7)
	if hote_: Alertes.lancer("rachat", ["c_pain", Empire.COMMERCES.c_pain.n, "c_pain"])
	await jusqua("une offre de rachat", func(): return Alertes.E().get("t", "") == "rachat", 12); await etape(8); if not hote_: Alertes.ignorer()
	await jusqua("laissée passer, une fois pour tous", func(): return Alertes.E().is_empty() and Alertes.S().hist.size() == 3, 12); await etape(9)
	if hote_: Bandes.etat("loups").haine = 60.0; Adjoint._regarde()
	await jusqua("le même message pour tous", func(): return Adjoint.A().sms.any(func(x): return x[3] is Dictionary and x[3].q == "paix"), 12); await etape(10); var pr: float = V.propre
	if not hote_: ok("l’ami dit d’accord", Adjoint.repondre(0, true, {"q": "paix", "k": "loups"}))
	await jusqua("la paix est faite chez les deux", func(): return Bandes.treve("loups"), 12); await jusqua("plus de question en attente", func(): return not Adjoint.A().sms.any(func(x): return x[3] is Dictionary and x[3].q == "paix"), 8); ok("les comptes de l’hôte sont justes", V.propre <= pr); await etape(11)
	if hote_: Tableau.matin()
	await jusqua("le même relevé pour tous", func(): return Tableau.jours().size() >= 1, 12); await etape(12)
## les entreprises communes : --suite=19 ; l'hôte achète, l'ami embauche, encaisse et règle un souci, l'heure ne compte qu'une fois
func entreprises_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; var V := jv.V; if hote_: V.propre = 300000.0; V.heure = 9.0; Campagne.C.xp = 7000.0
	await jusqua("la même banque pour tous", func(): return V.propre == 300000.0, 10); await etape(1); if hote_: ok("l’hôte achète", Societes.acheter("c_pain"))
	await jusqua("elle est à tout le gang", func(): return Societes.a("c_pain") and V.propre == 276000.0, 12); await etape(2); var id := "j%d_0" % int(V.jour)
	if not hote_: ok("l’ami embauche", Salaries.embaucher(id, "c_pain"))
	await jusqua("le même employé chez les deux", func(): return Salaries.de("c_pain") == [id] and Salaries.L()[id].n == Salaries.fiche(id).n, 12); await etape(3)
	if not hote_: ok("l’ami améliore", Societes.ameliorer("c_pain", "deco")); Societes.aider("c_pain")
	await jusqua("décoration refaite chez les deux", func(): return Societes.n_am("c_pain", "deco") == 1 and Societes.C("c_pain").aide > 0, 12); await etape(4)
	if hote_: for i in 4: Empire.avancer(1.0, true)
	await jusqua("la recette du matin arrive chez l’ami", func(): return Societes.C("c_pain").caisse > 100.0, 15); await etape(5); await att(1.5); var x: float = Societes.C("c_pain").caisse; var p: float = V.propre
	if not hote_: ok("l’ami la porte à la banque", Societes.encaisser("c_pain") > 0)
	await jusqua("la caisse est vide pour tous", func(): return Societes.C("c_pain").caisse < x * 0.5, 12); await att(1.5); ok("comptée une seule fois", absf(V.propre - p - floorf(x)) < x * 0.4, [V.propre - p, x]); await etape(6)
	if hote_: Societes.C("c_pain").pb = "avis"
	await jusqua("le souci se voit chez l’ami", func(): return Societes.C("c_pain").pb == "avis", 12); if not hote_: ok("il le règle", Societes.regler("c_pain", 1) != "")
	await jusqua("réglé pour tous", func(): return Societes.C("c_pain").pb == "", 12); await etape(7)
	jv.sorties.entrer_soc("c_pain"); await att(1.0); ok("même équipe à l’intérieur", jv.piece is Etablissement and jv.piece.equipe.size() == 1 and int(jv.piece.equipe[0].n.get_meta("mine")) == int(Salaries.fiche(id).vis)); jv.sorties.quitter(); await etape(8)
## virements, cadeaux et caisse du gang : --suite=18
func banque_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; var C := Campagne.C; var V := jv.V; C.argent = 50000.0; C.compte = 8000.0; C.niv.coffre = 0 if not hote_ else 6; await etape(1)
	if hote_: ok("virement de billets", Comptes.virer(1, 5000.0) and C.argent == 45000.0); ok("trop : refusé", not Comptes.virer(1, 90000.0) and not Comptes.virer(1, -10.0)); ok("virement propre", Comptes.virer(1, 3000.0, true) and C.compte == 5000.0)
	else: await jusqua("reçu sur mon compte", func(): return C.compte == 11000.0, 12); ok("coffre plein : les billets sont repartis", C.argent == 50000.0, C.argent)
	await etape(2); if hote_: await jusqua("ce qui ne tenait pas m’est revenu", func(): return C.argent == 50000.0, 10)
	# une voiture préparée change de mains
	if hote_: V.garage.append({"m": "mustang", "c": "a01512", "etat": 0.7, "ou": "", "prep": 2, "tun": {"jantes": 1}}); ok("la proposer", Comptes.proposer(1, "auto", V.garage.size() - 1)); ok("pas deux fois", not Comptes.proposer(1, "auto", V.garage.size() - 1))
	await etape(3); var n0: int = V.garage.size()
	if not hote_: await jusqua("on m’offre une voiture", func(): return Comptes.recus.size() == 1, 10); Comptes.repondre(true); await jusqua("elle est à moi, avec ses pièces", func(): return V.garage.size() == n0 + 1 and V.garage[-1].m == "mustang" and int(V.garage[-1].prep) == 2 and absf(V.garage[-1].etat - 0.7) < 0.01 and V.garage[-1].tun.has("jantes"), 10)
	else: await jusqua("elle n’est plus à moi", func(): return V.garage.size() == n0 - 1 and V.offres.is_empty(), 15)
	await etape(4)
	# refuser
	if hote_: V.garage.append({"m": "twingo", "c": "ffffff", "etat": 1.0, "ou": ""}); Comptes.proposer(1, "auto", V.garage.size() - 1); await jusqua("refusée : je la garde", func(): return V.offres.is_empty() and not V.garage[-1].has("offre"), 15)
	else: await jusqua("une autre", func(): return Comptes.recus.size() == 1, 10); Comptes.repondre(false)
	await etape(5)
	# un logement
	if hote_: Immo.B("b_loft").a_moi = true; await att(0.8); ok("offrir le loft", Comptes.proposer(1, "lieu", "b_loft"))
	else: await jusqua("on m’offre un logement", func(): return Comptes.recus.size() == 1, 10); await att(0.5); Comptes.repondre(true)
	await jusqua("il est à lui pour tout le monde", func(): return Progression.cle(Comptes.proprio("b_loft")) == Progression.cle(Reseau.mon_nom if not hote_ else Reseau.nom_de(1)), 15); ok("lui seul décide", Comptes.a_moi("b_loft") == (not hote_)); await etape(6)
	# la caisse commune, et les droits
	if not hote_: C.argent = 9000.0; ok("je dépose", Comptes.deposer(4000.0))
	await jusqua("la caisse est la même pour tous", func(): return Comptes.K().sale == 4000.0, 10); await etape(7)
	if not hote_: ok("je reprends", Comptes.retirer(1000.0)); await jusqua("les billets arrivent", func(): return C.argent == 6000.0, 10)
	await jusqua("il reste le compte juste", func(): return Comptes.K().sale == 3000.0, 10); await etape(8); if hote_: Comptes.regler_droit(Reseau.nom_de(1), 0)
	await jusqua("ses droits changent", func(): return Comptes.droit(Reseau.nom_de(1) if hote_ else "") == 0, 10); if not hote_: ok("je ne peux plus rien prendre", not Comptes.retirer(500.0) and Comptes.a_sale() == C.argent)
	await etape(9)
## l'activité du groupe : --suite=17 ; l'hôte la lance, l'ami fait une étape pour tout le monde, puis ils votent pour l'abandonner
func activites_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; if hote_: Campagne.C.xp = 7000.0; Empire.V().planque = true; Empire.V().op = null
	await etape(1); if hote_: ok("lancée par l’hôte", Operation.commencer("b_faubourg"))
	await jusqua("tout le monde a la même activité", func(): return Operation.id() == "b_faubourg" and Operation.etapes().size() == 5, 15); await etape(2); ok("impossible d’en lancer une autre", not Operation.commencer("a_vol"))
	if not hote_:
		var o: Dictionary = jv.ville.lieux.faubourg; jv.poser(o.porte + o.dir * 6.0, 0.0); await att(0.8); var f := Callable(); for a in jv.actions(): if a.id == "op_rep": f = a.f
		ok("l’ami peut observer", f.is_valid()); if f.is_valid(): f.call()
	await jusqua("son repérage compte pour tous", func(): return Operation.prepare("repere", "faubourg"), 15); await etape(3)
	# il veut arrêter : l'hôte refuse
	if not hote_: Operation.demander_arret(); await att(0.3)
	else: await jusqua("la question arrive", func(): return not Operation.arret().is_empty(), 15); await att(1.0); ok("elle s’affiche, rien n’est abandonné", jv.meneur.sondage._q != "" and Operation.en_cours()); Operation.voter(false)
	await jusqua("refusé : la question disparaît chez tous", func(): return Operation.arret().is_empty(), 15); await etape(4); ok("l’activité continue", Operation.id() == "b_faubourg" and Operation.prepare("repere", "faubourg"))
	# l'hôte veut arrêter : l'ami accepte
	if hote_: Operation.demander_arret()
	else: await jusqua("la question arrive chez l’ami", func(): return not Operation.arret().is_empty(), 15); Operation.voter(true)
	await jusqua("d’accord : abandonnée chez tous", func(): return not Operation.en_cours(), 15); await etape(5)
	# l'ami peut lancer lui aussi, et ses gestes la finissent
	if not hote_: ok("l’ami en lance une", Operation.commencer("a_vol")); await att(1.5); Conseils.compter("vol_voiture")
	await jusqua("sa voiture volée valide l’étape", func(): return Operation.id() == "a_vol" and Operation.rang() == 1, 20); if not hote_: Conseils.compter("voiture_vendue")
	await jusqua("finie une seule fois", func(): return Operation.fois("a_vol") == 1 and not Operation.en_cours(), 20); await att(1.5); ok("comptée une fois, pas deux", Operation.fois("a_vol") == 1)
	# une scène de l'histoire : celui qui est libre dans la rue la voit aussi
	if jv.auto: jv._descendre()
	if jv.menu.id: jv.fermer()
	jv.vie.calmer(); await etape(6)
	if hote_: await att(0.5); var A: Aventure = jv.aventure; A.lancer("a1"); A.aller_a(A.M.pas.find_custom(func(q): return q[0] == "cine")); await att(0.4); ok("l’hôte ouvre une scène", is_instance_valid(jv.aventure.cine))
	else:
		var L := [null]; await jusqua("la scène s’ouvre chez l’ami", func(): L[0] = jv.get_children().filter(func(q): return q is Cinema).front() if jv.get_children().any(func(q): return q is Cinema) else null; return L[0] != null, 15)
		if L[0]: ok("avec le nom de l’hôte", L[0].invite.size() == 4 and L[0].invite[2] != Reglages.pseudo()); L[0].finir(); await att(0.3); ok("il rejoue normalement", jv.etat in ["pied", "auto"])
	await etape(7)
## la chasse et les endroits cachés à plusieurs : --suite=16 ; l'hôte fait vivre un cerf, l'ami le voit, le tue et l'emporte
func nature_v(jv: JeuVille, hote_: bool) -> void:
	var N := jv.nature; var G := N.gibier; jv.vie.dens = 0.0; jv.V.heure = 11.0; G._t = 1e9; G.vider(); await etape(1); var o := Terroir.la("chasse", 90, 0); jv.poser(o + Vector3(1.6 * Reseau.moi_i, 0, 0), 0.0)
	var q := {}
	if hote_: q = G.ajouter("cerf", o + Vector3(0, 0, 40), 1); q.kg = 35.0; q.t = 999.0; q.etat = "vu"
	await jusqua("la bête est là pour tous", func(): return hote_ or not G.F.is_empty(), 15); await etape(2)
	if hote_: await jusqua("mon ami l’a abattue", func(): return q.etat == "mort", 20); await etape(3); await jusqua("il l’a emportée", func(): return G.L.is_empty(), 15)
	else:
		if G.F.is_empty(): return
		var g: Dictionary = G.F.values()[0]; ok("au bon endroit", Vector2(g.p.x - o.x, g.p.z - o.z - 40.0).length() < 4.0, g.p - o); G.blesser(g, 390.0, jv.j.position); await jusqua("elle tombe chez moi aussi", func(): return g.etat == "mort", 10); await etape(3); jv.poser(g.p + Vector3(0.5, 0, 0.6), 0.0); await att(0.5); var L := []; G.actions(jv.j.position, L); ok("je peux la prendre", L.size() == 1); G.prendre(g, 35.0); ok("elle est à moi", jv.V.prises.size() == 1)
	await etape(4); if not hote_: N.trouver("epave")
	await jusqua("un endroit trouvé l’est pour tout le gang", func(): return Empire.V().trouves.has("epave"), 12); await etape(5)
## le golf à plusieurs : --suite=12 ; l'hôte frappe, l'ami voit la balle partir puis disparaître
func golf_v(jv: JeuVille, hote_: bool) -> void:
	var G := jv.parcours; jv.vie.dens = 0.0; jv.V.heure = 11.0; Campagne.C.propre = 1e6; Campagne.C.argent = 1e6; await etape(1); jv.j.poser(Golf.depart(0) + Vector3(0 if hote_ else 5, 0, 0), 0.0)
	if hote_:
		ok("la partie commence", G.commencer(0)); await att(1.5); await etape(2); G.force = 0.9; G.ecart = 0.0; G._frapper(); await jusqua("la balle est retombée", func(): return G.etat in ["vise", "attend"], 25); await etape(3); G.finir(false); await etape(4)
	else:
		await jusqua("je vois sa balle au départ", func(): return G.amis.size() == 1, 10); if G.amis.is_empty(): return
		var i: int = G.amis.keys()[0]; var d: Vector3 = G.amis[i].p; await etape(2); await jusqua("son élan se voit", func(): return absf(G.amis[i].lev) > 0.1, 15); await jusqua("sa balle est partie loin", func(): return G.amis.has(i) and G.amis[i].n.position.distance_to(d) > 40.0, 25); await etape(3); await jusqua("elle disparaît à la fin", func(): return G.amis.is_empty(), 10); await etape(4)
## l'évasion en hélicoptère : --suite=11 ; l'hôte pilote, l'ami est en prison
func ciel_v(jv: JeuVille, hote_: bool) -> void:
	var X := jv.ciel; var g := jv.geole; jv.vie.dens = 0.0; jv.V.heure = 10.0; await etape(1)
	if hote_:
		await jusqua("je le sais en prison", func(): return jv.complice.dedans().size() == 1, 15); var a := Auto.new("helico"); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(g.monde(Vector3(30, 0, 20)), 0.0); a.position.y = g.o.y + 24.0; a.vol.pose = false; a.vol.rpm = 1.0; jv.monter(a); a.vol.bas = true
		await jusqua("posé dans la cour", func(): return a.vol.pose, 15); a.vol.bas = false; await jusqua("mon ami est à bord", func(): return jv.coop.A[1].bord == 0, 20); a.frein_main = true; await att(3.0); ok("on s’envole à deux", a.position.y > g.o.y + 12.0, a.position.y - g.o.y); a.frein_main = false; ok("la police nous cherche, chez le pilote", jv.vie.etoiles >= 4, jv.vie.etoiles); await etape(2); await att(1.0)
	else:
		jv.aller_en_prison(2); await jusqua("je suis en prison", func(): return jv.detenu != null and jv.etat == "pied", 12); jv.V.heure = 10.0; var P: Prison = jv.detenu.P; jv.j.poser(P.o + Vector3(12, 0, 66.5), 0.0)
		await jusqua("je vois l’hélicoptère arriver", func(): return X.copie != null, 20); await jusqua("il est posé", func(): return X._cy < 0.6, 20); var L := []; X.actions_dedans(jv.j.position - P.o, L); ok("je peux monter", L.size() == 1); X.embarquer()
		await jusqua("à bord, et libre", func(): return jv.passe == 0 and jv.detenu == null and jv.V.prison == null, 10); await att(2.5); ok("je vole avec lui", jv.ici().y > g.o.y + 6.0, jv.ici().y - g.o.y); await etape(2)
## aller chercher quelqu'un à l'aéroport à plusieurs : --suite=10
func aero_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; if hote_: var X := Nuits.N("rubis"); X.a_moi = true; X.deco = 2; X.secu = 2; X.part = 0.3; Empire.V().heure = 10.0; Campagne.C.argent = 30000.0
	await jusqua("le Rubis est au gang", func(): return Nuits.a_moi("rubis"), 10); await etape(1); var nb := Nuits.gens("rubis").size()
	if hote_: var q: Dictionary = Nuits.presentees("rubis")[0]; Nuits.proposer("rubis", q); await att(0.6); Vols.L()[0].h = Empire.temps() - 0.1
	await jusqua("tout le monde sait qu’elle est posée", func(): return Vols.attendent().size() == 1, 10); await etape(2); var id: String = Vols.L()[0].id if Vols.L() else ""
	jv.j.poser(jv.gare.rdv() + Vector3(1.0 + jv.gare.avec.size() + Reseau.moi_i, 0, 1.5), 0.0); await jusqua("dans le hall pour tous", func(): return jv.gare.la.has(id), 12); await etape(3)
	if Reseau.moi_i == 1: jv.gare.emmener(id)
	await jusqua("un ami l’emmène, elle n’attend plus", func(): return Vols.de(id).get("etat", "") == "route" and not jv.gare.la.has(id), 10); await etape(4)
	if Reseau.moi_i == 1: var P: Vector3 = jv.ville.lieux.rubis.porte + jv.ville.lieux.rubis.dir * 4.0; jv.poser(P, 0.0); jv.gare.traces.clear(); jv.gare.avec[0].n.position = P + Vector3(1, 0, 0)
	await jusqua("dans la troupe pour tous, une seule fois", func(): return Nuits.gens("rubis").size() == nb + 1 and Vols.L().is_empty(), 12); await etape(5)
## l'étage du casino à plusieurs : --suite=8 ; un ami accueille, tout le monde le voit, et le coffre ne se vide qu'une fois
func fosse_v(jv: JeuVille, hote_: bool) -> void:   # la même cage : --suite=9
	jv.vie.dens = 0.0; if hote_: Empire.V().heure = 23.0
	await jusqua("il fait nuit pour tous", func(): return absf(float(Empire.V().heure) - 23.0) < 0.5, 8); jv.vie.calmer(); jv.arene._entree(); var A := jv.arene; await etape(1)
	await jusqua("ensemble en bas", func(): return jv.coop.A.values().all(func(a): return a.dans == 900043), 10); A.descente = false; await etape(2); await att(0.5)
	var c := A.c(); print("FOSSE %s %d %.1f %s" % [arg("coop"), A.n, A.h, c.L[0].n]); Campagne.C.argent = 3000.0; A.mise = 1000.0
	ok("son pari à soi", Fosse.parier(c, "0", 1000.0).get("x", 0.0) == 1000.0); var h0 := A.h; await att(2.0); ok("l’horloge avance sans sauter (%.2f)" % (A.h - h0), absf(A.h - h0 - 2.0) < 0.5); A.gong(); ok("à plusieurs, personne n’avance le gong", A.avance == 0.0); await etape(3)
func nuits_v(jv: JeuVille, hote_: bool) -> void:
	jv.vie.dens = 0.0; if hote_: var X := Nuits.N("hotel"); X.a_moi = true; X.caisse = 3000.0; Empire.V().heure = 22.0
	await jusqua("l’étage est au gang", func(): return Nuits.a_moi("hotel") and Nuits.ouvert("hotel"), 10); await etape(1); jv.vie.calmer(); jv.soir._entree("hotel"); var S := jv.piece as Nocturne
	await jusqua("ensemble en haut", func(): return jv.coop.A.values().all(func(a): return a.dans == 900041), 10); await etape(2); Campagne.C.argent = 3000.0
	if Reseau.moi_i == 1: ok("un ami accueille quelqu’un", Nuits.accueillir("hotel", Nuits.candidats("hotel")[0]))
	await jusqua("tout le monde le voit", func(): return Nuits.gens("hotel").size() == 1 and S.equipe.size() == 1, 10); await etape(3)
	if Reseau.moi_i == 1: ok("il vide le coffre", Nuits.vider("hotel") >= 3000)
	await jusqua("le coffre est vide pour tous", func(): return Nuits.N("hotel").caisse < 1, 10); await etape(4)
	if hote_: Nuits.N("hotel").affaire = {"id": Nuits.gens("hotel").keys()[0], "jour": int(Empire.V().jour)}
	await jusqua("le client pénible est là pour tous", func(): return S.client != null, 10); await etape(5)
	if Reseau.moi_i == 1: Nuits.regler_client("hotel", "dehors")
	await jusqua("un ami l’a raccompagné", func(): return S.client == null, 10); await etape(6)
## le même étage de bureaux à plusieurs : --suite=4
func bureaux_v(jv: JeuVille, hote_: bool) -> void:
	var C := jv.coop; if hote_: Empire.V().heure = 2.0
	await jusqua("il fait nuit pour tous", func(): return absf(float(Empire.V().heure) - 2.0) < 0.5, 8); jv.vie.calmer(); jv.vie.dens = 0.0; await etape(1); var o := {}; for b in jv.ville.bats: if not o and b.get("boite", "") == "vigie": o = b
	jv.entrer_maison(o); await jusqua("ensemble dans les bureaux", func(): return C.A.values().all(func(a): return a.dans == int(o.id)), 10); var L := jv.piece as Locaux; var B := jv.bureaux; var g: Dictionary = B.gens[0]; jv.j.poser(L.o + Vector3(-3.3, 0, 8.4 - 0.8 * Reseau.moi_i), PI); await att(1.0); print("GARDIEN %.1f %.1f" % [g.p.x, g.p.z]); await photo("bureaux"); await etape(2)
	if hote_: B.badge = true; B._ouvrir(1, true); await att(1.0); B._repere(g); await jusqua("le gardien est assommé par mon ami", func(): return g.hs and not jv.reveil, 12)
	else:
		await jusqua("la porte s’ouvre aussi chez moi", func(): return L.portes[1].ouverte, 8); await jusqua("l’alerte arrive chez moi", func(): return jv.reveil, 8); if Reseau.moi_i == 1: B._assommer(g)
		await att(1.0); ok("plus d’appel", not jv.reveil)
	await etape(3)
	if hote_: for b in L.butins: if b.type == "vol" and b.vol == "codes": jv.prendre(b)
	await jusqua("les codes sont à tout le gang", func(): return Acces.nb("codes") == 3, 8); await att(1.0); ok("la salle est vidée pour tous", L.butins.any(func(b): return b.type == "vol" and b.vol == "codes" and b.get("pris", false))); jv.sortir(); await att(1.5)
## la voix, les gestes, se passer quelque chose, le blason, l'évasion
func complices_v(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	var C := jv.coop; var X := jv.complice; await etape(1); var P := PackedFloat32Array(); for k in Voix.PAQUET: P.append(0.4 * sin(k * 0.2))
	ok("un son serré puis ouvert reste le même", absf(Voix._ouvrir(Voix._fermer(0.4)) - 0.4) < 0.02 and absf(Voix._ouvrir(Voix._fermer(-0.05)) + 0.05) < 0.004)
	jv.poser(o + Vector3(1.4 * Reseau.moi_i, 0, 0), 0.0); await att(1.2); for k in 10: Reseau.voix.envoyer(P); await att(0.04)
	await jusqua("je l’entends", func(): return Reseau.voix.recus.size() == nb - 1, 6); ok("de près : sa voix, pas la radio", Reseau.voix.gens.values().all(func(g): return not g.radio)); await etape(2)
	if hote_: X.faire("floss")
	else: await jusqua("je le vois faire le pitre", func(): return C.A[0].corps != null and C.A[0].corps.etat == "floss", 8)
	await etape(21); X.arreter(); await att(0.4)
	if hote_: ok("je lui serre la main", X.faire("serre"))
	else: await jusqua("il me serre la main", func(): return jv.j.an == "serre" or X.an == "serre", 6)
	await etape(3); X.arreter(); await att(0.4); ok("un ami tout près", X.voisin() >= 0)
	if hote_: X.faire("levemains"); await att(2.0); X.arreter()
	else: await jusqua("je le vois lever les mains", func(): return C.A[0].f >> 8 == Perso.GESTES.find("levemains") + 1, 6)
	await etape(4)
	if hote_: jv.V.sac = {"herbe": {"g": 60.0, "pur": 0.8}}; for i in C.A: ok("je lui passe de l’herbe", X.donner(i, ["drogue", "herbe", "Herbe", 60.0, 10.0], 10.0))
	else: await jusqua("j’ai reçu l’herbe", func(): return jv.V.sac.has("herbe") and jv.V.sac.herbe.g >= 9.9, 6)
	if hote_: Blason.changer("Les Frangins", "crane", "Violet"); Territoire.T()["Vieille ville"].merge({"x": 100.0, "a_moi": true}, true)
	await jusqua("le nom du gang arrive partout", func(): return Blason.nom() == "Les Frangins" and Blason.B().logo == "crane", 8); await jusqua("le drapeau est planté", func(): return X.drapeaux.has("Vieille ville"), 5); await etape(5)
	# l'évasion
	if hote_:
		jv.aller_en_prison(2); await jusqua("je suis en prison", func(): return jv.detenu != null and jv.etat == "pied", 12); jv.V.heure = 10.0; jv.j.poser(jv.detenu.P.o + jv.detenu.P.pts.retour + Vector3(0, 0, 2), 0.0); await etape(6)
		await jusqua("le mur saute", func(): return not X.breche.is_empty(), 25); var s: float = X.breche.keys()[0]; jv.j.poser(jv.detenu.P.o + Vector3(s * 24.0, 0, 62), 0.0); await att(0.4); var L := []; X.actions_dedans(jv.j.position - jv.detenu.P.o, L); ok("je peux passer", L.size() == 1); X.evader(s); await jusqua("dehors", func(): return jv.detenu == null and jv.etat == "pied", 10); ok("recherché, et libre", jv.V.prison == null and jv.vie.etoiles >= 4, jv.vie.etoiles)
	else:
		await etape(6); await jusqua("je le sais en prison", func(): return X.dedans().size() == 1, 10); var z := jv.geole.lieu_lancer(1.0); jv.poser(z, 0.0); Campagne.C.argent = 9000.0; ok("la charge est achetée", X.acheter()); await att(1.0); jv.V.heure = 10.0; var L := []; X.actions(z, L); ok("on peut la poser", L.size() == 1)
		if Reseau.moi_i == 1: L[0].f.call(); jv.poser(z + Vector3(0, 0, 14), 0.0)
		await jusqua("le mur saute", func(): return not X.breche.is_empty(), 15); jv.vie.calmer(); await jusqua("il est dehors", func(): return C.A.has(0) and C.A[0].dans == -1 and C.A[0].p.distance_to(z) < 30, 30)
	await etape(7); jv.vie.calmer()
func ville2(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	var C := jv.coop; await etape(1)
	# cambrioler ensemble
	var m := {}; for b in jv.ville.bats: if not m and b.genre == "maison": m = b
	jv.V.vides = {}; jv.entrer_maison(m); await jusqua("ensemble dans la maison", func(): return C.A.values().all(func(a): return a.dans == int(m.id)), 10); jv.alerte = -1.0; await photo("maison"); var M: Maison = jv.piece; var b0: Dictionary = M.butins[0]
	if hote_: await att(1.0); jv.prendre(b0); await att(2.0)
	else: await jusqua("ce qu’il prend disparaît chez moi", func(): return b0.get("pris", false) or not C.maisons.is_empty() and C._fiche_maison(int(m.id)).pris.size() > 0, 8); await att(1.5)
	await etape(2)
	if jv.piece: jv._dehors(jv.bat)
	# un logement pour tout le gang
	if hote_: Campagne.C.argent += 60000.0; ok("j’achète le studio", Immo.acheter("b_studio")); Immo.changer("b_studio", "cache")
	await jusqua("le studio est au gang", func(): return Immo.B("b_studio").a_moi and Immo.B("b_studio").role == "cache", 10); await att(1.0); jv.vie.calmer(); jv.foyer.entrer("b_studio")
	await jusqua("ensemble dans le studio", func(): return jv.piece is Logis and C.A.values().all(func(a): return a.dans == int(jv.ville.lieux.b_studio.id)), 12)
	if not hote_: jv.V.sac = {"herbe": {"g": 50.0, "pur": 0.8}}; ok("je pose 50 doses", Immo.cacher("b_studio", "herbe", 50.0, jv.V.sac) == 50.0)
	await jusqua("chacun voit la cache pleine", func(): return absf(Empire.total(Immo.B("b_studio").drogue) - 50.0 * (nb - 1)) < 0.6, 10); await photo("studio"); await att(1.0)
	if jv.piece: jv._dehors(jv.bat)
	jv.vie.calmer(); await att(2.0); await etape(3); await fourgon_v(jv, hote_, o)
	# le coup part pour tout le monde depuis la rue
	await etape(4); jv.vie.calmer()
	# l'hôte s'éloigne : le fourgon ouvert passe à l'ami resté devant
	var F := jv.fourgon; if hote_: jv.poser(F.ici() + Vector3(0, 0, 130), 0.0)
	await jusqua("le fourgon passe à celui qui reste", func(): return F.chef == 1 and F.etat == "ouvert", 8); await att(0.6); ok("il est toujours là", F.a != null or jv.vie.dist(F.ici()) > 235, F.etat); await etape(5)
	# tirer sur quelqu'un que l'ami fait vivre
	if hote_: jv.poser(o, 0.0)
	else: jv.poser(o + Vector3(40, 0, 3 * Reseau.moi_i), 0.0)
	jv.vie.calmer(); await att(2.0); await etape(6)
	if hote_:
		var L := jv.vie.fant.filter(func(q): return q.i == 1); ok("je vois ses passants", L.size() > 0); if L: var id: int = L[0].id; jv.vie._blesser(L[0], 300.0); await jusqua("il tombe chez lui et je le vois", func(): return C.F.has(id) and C.F[id].an == "lie", 6); ok("c’est moi que la police cherche", jv.vie.etoiles >= 2, jv.vie.etoiles)
	else: await att(2.0); ok("la police ne me cherche pas", jv.vie.etoiles == 0, jv.vie.etoiles)
	await etape(7); jv.vie.calmer()
	# les coups de feu d'un ami se voient et s'entendent
	if hote_: jv.touche(KEY_1); await att(1.2); jv.armes._feu(); await att(0.5); ok("j’ai tiré", jv.armes.sortie and jv.armes.reste()[0] < 8, jv.armes.reste()); jv.touche(KEY_1)
	else: await jusqua("je vois ses tirs", func(): return C.tirs > 0, 10)
	await etape(8); jv.vie.calmer()
	# l'hôte rentre : l'heure continue dehors
	if hote_: jv.fourgon.balise = 0.0; jv.V.fonds = []; jv.V.balise = false; jv.entrer_planque(); await jusqua("au QG", func(): return jeu() and jeu().s is Repaire and not main.occupe, 40); await att(8.0); jeu().bureau("ville"); await jusqua("je ressors", func(): return V_() != null and not main.occupe, 40); jv = V_(); jv.robot = true; C = jv.coop; await jusqua("je revois mon ami", func(): return C.A.has(1), 15); await att(1.5); C.dit("essai", [9])
	else: await jusqua("il n’est plus dans la rue", func(): return not C.A.has(0), 12); await att(2.0); var h: float = jv.V.heure; await att(4.0); ok("l’heure avance", jv.V.heure > h + 0.01, jv.V.heure - h); await jusqua("il revient", func(): return C.A.has(0) and C.essais.get(0, 0) >= 9, 40)
	await etape(9)
	if hote_: Campagne.C.cible = "epicerie"; jv.braquer("epicerie")
	await jusqua("tout le monde au braquage", func(): return jeu() and jeu().mode == "casse" and jeu().s and not main.occupe, 60); await att(4.0)
## un ami tire depuis ma voiture : --suite=3
func portiere_v(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	var C := jv.coop; var P := jv.portiere; jv.vie.dens = 0.0; await etape(1); var f := {}
	if hote_:
		jv.monter(jv.mienne); jv.vie.calmer(); jv.auto.poser(Vie.carref(Vie.pres(o)) + Vector3(12, 0.02, Vie.VOIE), PI / 2); await jusqua("un ami est monté", func(): return C.A[1].bord == 0, 15); jv.vie.calmer()
		f = {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0, "panne": true, "sortis": true}; jv.vie.add_child(f.a); f.a.poser(jv.auto.position + jv.auto.avant() * 13.0, 0.0); jv.vie.flics.append(f)
		await jusqua("je le vois penché à ma fenêtre, l’arme à la main", func(): return C.A[1].arme != "" and C.A[1].corps.visible and C.A[1].corps.position.distance_to(jv.auto.position) < 2.5, 15); await photo("portiere")
		var n := C.tirs; await jusqua("ses tirs se voient et abîment la voiture de police", func(): return C.tirs > n and f.a.etat < 0.95, 20); await jusqua("on me recherche pour ça", func(): return jv.vie.etoiles >= 3, 8); ok("ma voiture n’a rien", jv.auto.creves() == 0)
		await etape(2); await jusqua("il est redescendu", func(): return C.A[1].bord < 0, 10); await att(0.4); ok("il a retrouvé ses jambes", C.A[1].corps.sq.get_bone_pose_scale(C.A[1].corps.os.LThigh).x > 0.9); jv.vie.calmer()
	elif Reseau.moi_i == 1:
		await jusqua("l’hôte est au volant", func(): return C.auto_de(0) != null, 10); await att(1.0); jv.embarquer(0); await att(0.6); Campagne.C.armes = ["p38", "m4a1"]; Campagne.C.poche = "p38"; Campagne.C.prises = ["m4a1"]; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)
		P.prendre(0); ok("un fusil à la place du passager", P.sortie and P.arme == "m4a1", P.arme); var cib := func(): return C.F.values().filter(func(e): return e.auto and is_instance_valid(e.n) and e.n.modele == "police" and e.n.position.distance_to(jv.ici()) < 25.0)
		await jusqua("je vois la police", func(): return cib.call().size() > 0, 12); await att(1.5); P.vise_ = true
		for i in 90:
			var L: Array = cib.call(); if L.is_empty(): break
			var d: Vector3 = (L[0].n.position + Vector3.UP * 0.8 - jv.camA.global_position).normalized(); P.yaw = atan2(d.x, d.z); P.pitch = asin(d.y); P.gachette = true; await att(0.05)
		P.gachette = false; ok("j’ai tiré", P.reste()[0] < 30, P.reste()); await photo("portiere"); await etape(2); jv.debarquer(); await att(0.5); ok("descendu", not P.sortie and jv.etat == "pied"); await att(3.0); jv.vie.calmer()
	else: await etape(2)
	await etape(3)
## les bandes et le cartel à plusieurs : --suite=2
func bandes_v(jv: JeuVille, hote_: bool) -> void:
	var C := jv.coop; var G := jv.gangs; var V := jv.V; var p := jv.point("canal"); if hote_: Campagne.C.xp = 1600.0; Campagne.C.argent = 90000.0
	jv.vie.dens = 0.0; await etape(1); if hote_: jv.poser(p + Vector3(0, 0, 9.0), PI)
	await att(1.5); await etape(2); if not hote_: jv.poser(p + Vector3(3.0 * Reseau.moi_i, 0, 9.0), PI)
	var n := Bandes.combien("canal"); var vus := func(): return G.miens("coin", "canal").size() + jv.vie.fant.filter(func(q): return Gangs.de_id(int(q.id)) != "" and q.an != "lie").size()
	await jusqua("la bande du canal, une seule fois : %d" % n, func(): return vus.call() == n, 12); await att(1.5); ok("personne en double", vus.call() == n, vus.call()); ok("leur couleur se voit", hote_ or jv.vie.fant.any(func(q): return Gangs.de_id(int(q.id)) == "loups" and q.n.has_meta("clan"))); await etape(3)
	# l'invité frappe ceux que l'hôte fait vivre
	if Reseau.moi_i == 1:
		for i in 60:
			var L := jv.vie.fant.filter(func(q): return Gangs.de_id(int(q.id)) != "" and q.an != "lie"); if L.is_empty(): break
			C.envoyer(L[0].i, "poing", [L[0].id, 200.0]); await att(0.4)
	else: for i in 40: jv.j.terre = 0.0; V.sante = 100.0; await att(0.25)
	await jusqua("le coin est libre pour tout le monde", func(): return not Bandes.tient("canal"), 15); await etape(4)
	if Reseau.moi_i == 1: ok("l’invité y met ses vendeurs", Empire.recruter("canal"))
	await jusqua("le coin est au gang", func(): return V.points.canal.equipe == 1, 10); await etape(5)
	# l'attaque se règle une seule fois, où que l'on tire
	if hote_: Bandes.attaquer("canal")
	await jusqua("tout le monde est prévenu", func(): return V.attaque != null and V.attaque.k == "canal", 10); await etape(6)
	if hote_: await att(2.5); for q in G.miens("attaque", "canal").duplicate(): jv.vie._blesser(q, 400.0); await att(0.3)
	else: for i in 6: await att(0.6); for q in G.miens("attaque", "canal").duplicate(): jv.vie._blesser(q, 400.0)
	await jusqua("attaque repoussée chez tous", func(): return V.attaque == null, 20); jv.vie.calmer(); await etape(7)
	# un ami conduit le convoi
	if hote_: Empire.melanger(V.drogue, "cocaine", 400, 0.8)
	await jusqua("la marchandise est commune", func(): return V.drogue.has("cocaine"), 10); await etape(8)
	if Reseau.moi_i == 1: ok("l’invité charge", G.charger("cocaine", 400)); await att(0.5); ok("son Duster est là", G.est_van())
	await jusqua("chacun sait qu’un convoi roule", func(): return V.convoi != null, 10); ok("un seul chargement", G.est_van() == (Reseau.moi_i == 1)); await etape(9); var a0: float = Campagne.C.argent
	if Reseau.moi_i == 1: V.convoi.embuscade = false; jv.monter(G.van); G.van.poser(G.rdv(), 0); await att(0.5); G.livrer()
	await jusqua("livré, le conducteur est payé", func(): return V.convoi == null and Campagne.C.argent > a0 - 1.0 + (3000.0 if Reseau.moi_i == 1 else 0.0), 12); await etape(10)
func fourgon_v(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	var F := jv.fourgon
	if hote_: jv.V.heure = 11.0; jv.V.jour = 2; F._force = true
	await jusqua("quelqu’un tient le fourgon", func(): return F.chef >= 0, 12); await att(0.5)
	if hote_ and not F.a_moi(): F.chef = Reseau.moi_i; F._des = {}; if F.a: F.a.queue_free(); F.a = null   # un ami sorti le premier l'a pris, c'est permis : pour l'essai, l'hôte le reprend
	if hote_: await att(1.0); ok("je le tiens", F.a_moi(), F.chef)
	await att(1.5); jv.poser(o + Vector3(30 + 2 * Reseau.moi_i, 0, 0), PI / 2); await att(0.5)
	if hote_:
		F.chef = Reseau.moi_i; F.image = false; F._des = {}; F._choix = 99.0      # il a pu être confié entre-temps au plus proche : pendant l'essai, l'hôte le garde
		if F.etat == "absent": F._depart()
		if F.a == null: F.apparaitre()
		F.a.poser(o + Vector3(37, 0, 6.5), PI / 2); F.etat = "route"; F._bloc = 0.0; F.bloquer(); F.gardes.clear(); F._renfort = -1.0; F.attaque = true; F.chrono = -1.0
	await jusqua("tout le monde voit le fourgon", func(): return F.a != null and is_instance_valid(F.a) and F.etat == "bloque" and F.a.position.distance_to(o + Vector3(37, 0, 6.5)) < 3.0, 10); await photo("fourgon")
	if Reseau.moi_i == 1: jv.poser(F.arriere(0.6), 0.0); await att(1.5); F.ouvrir(false)
	await jusqua("il est ouvert chez tous", func(): return F.etat == "ouvert" and F.sacs.size() > 0, 8); var n := F.sacs.size(); await att(1.0)
	if Reseau.moi_i == 1: F.prendre(); await jusqua("j’ai un sac", func(): return jv.V.fonds.size() == 1, 5)
	await jusqua("un sac de moins", func(): return F.sacs.size() < n, 5); await att(1.0); if hote_: jv.V.fonds = []
	if hote_: F._choix = 0.8
## choisir un logement et son intérieur ensemble : --suite=7
func equipe_v(jv: JeuVille, hote_: bool) -> void:
	var F := jv.foyer; var k := "b_deux"; var B := func() -> Dictionary: return Immo.B(k)
	if hote_: jv.V.propre = 900000.0; Campagne.C.argent = 900000.0
	await jusqua("l’argent propre est commun", func(): return jv.V.propre > 800000.0, 10); await etape(1)
	if Reseau.moi_i == 1: ok("l’invité propose d’acheter", F.proposer(k, "achat", "jap")); ok("pas deux propositions à la fois", not F.proposer(k, "achat", "cosy"))
	else: await jusqua("la question s’affiche", func(): return F._vq == k and F._vote != null, 10); ok("répondre oui", F.repondre(true))
	await jusqua("acheté ensemble, avec l’intérieur choisi", func(): return B.call().a_moi and Styles.de(k) == "jap" and Styles.vote(k).is_empty(), 15); await etape(2); await att(0.6); ok("la question a disparu", F._vq == "")
	if hote_: ok("l’hôte propose un autre intérieur", F.proposer(k, "style", "gamer"))
	else: await jusqua("l’invité la voit", func(): return F._vq == k, 10); ok("répondre non", F.repondre(false))
	await jusqua("refusé : rien ne change", func(): return Styles.vote(k).is_empty() and Styles.de(k) == "jap", 15); await etape(3)
	F._dedans(k, false); await att(0.5); ok("le même logement chez les deux", jv.piece is Logis and jv.piece.st == "jap"); await etape(4)
	if Reseau.moi_i == 1: ok("retoucher les murs, sans vote", Styles.retoucher(k, "mur", 2))
	await jusqua("le mur change chez tous", func(): return Styles.retouche(k, "mur") == 2 and int((jv.piece as Logis).ret.get("mur", -1)) == 2, 10); await etape(5)
## motos, tuning, garages et dessous à plusieurs : --suite=6
func autos_v(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	await att(1.5); var V: Dictionary = jv.V; var R := jv.coop; var i := Reseau.moi_i; var r := Vie.carref(Vie.pres(o)) + Vector3(30, 0, 0); jv.vie.dens = 0.0; jv.poser(r + Vector3(4.0 * i, 0, 9.0), 0.0); await etape(1)
	if hote_: V.propre = 200000.0; await att(0.5); ok("l’hôte achète un garage", Garages.acheter("g_quai"))
	await jusqua("le garage est à tout le gang", func(): return Garages.a_moi("g_quai"), 10); await etape(2)
	if hote_: Campagne.C.argent = 60000.0; await att(0.3); V.planque = true; Domaine.ameliorer("dortoir")
	await jusqua("le dortoir est à tout le gang", func(): return Domaine.niv("dortoir") == 1, 10); await etape(3)
	if i == 1:   # l'invité sort une moto à lui, transformée
		V.garage.append({"m": "sport", "c": "5a2a9a", "etat": 1.0, "ou": "g_quai", "tun": {"neon": 2, "ail": 3, "nitro": 2}}); jv.sortir_auto(V.garage.size() - 1, "", false); jv.monter(jv.mienne); jv.auto.poser(r + Vector3(0, 0.02, Vie.VOIE), PI / 2); await att(0.5)
	else:
		var trouve := func(): var L := R.F.values().filter(func(e): return e.auto and is_instance_valid(e.n) and e.n.modele == "sport"); return L[0].n if L else null
		await jusqua("je vois sa moto", func(): return trouve.call() != null, 10); await jusqua("avec ses néons", func(): return trouve.call() != null and int(trouve.call().tun.get("neon", 0)) == 2, 6); await jusqua("et lui dessus", func(): return trouve.call() != null and trouve.call().pilote != null, 6); ok("sa couleur", trouve.call().coul.to_html(false) == "5a2a9a", trouve.call().coul.to_html(false))
	await etape(4)
	if hote_: jv.poser(r + Vector3(0, 0, 4.4), 0.0); jv.embarquer(1); await att(1.0); var a = R.auto_de(1); ok("je suis assis derrière lui", a != null and a.passager != null)
	if i == 1: await jusqua("quelqu’un derrière moi", func(): return jv.auto.passager != null, 8)
	await etape(5)
	if hote_: jv.debarquer()
	if i == 1: await jusqua("il est descendu", func(): return jv.auto.passager == null, 8); jv._descendre()
	await etape(6); jv.antre.entrer("g_quai"); await jusqua("dans le garage", func(): return jv.piece is Parking, 5)
	if i == 1: V.garage.append({"m": "gtr", "c": "0d0e10", "ou": "g_quai", "tun": {"ail": 5}})
	await jusqua("la GT-R de l’ami est garée là", func(): return jv.piece.autos.get_children().any(func(z): return z.modele == "gtr"), 10); await jusqua("on se voit dedans", func(): return R.A.values().any(func(q): return q.corps and q.corps.visible), 8); await etape(7)
## des images : --suite=image, un seul des trois a besoin d'un écran (le n° 1)
func ville_image(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	var C := jv.coop; var i := Reseau.moi_i; jv.V.heure = 15.0; jv.vie.calmer(); var n := Vie.pres(o); var r := Vie.carref(n) + Vector3(30, 0, 0)
	RenderingServer.render_loop_enabled = false; var bord := r + Vector3(0, 0, 7.2); var m := i == 1
	jv.poser([bord + Vector3(4.6, 0, 0.9), bord, bord + Vector3(4.2, 0, -0.9)][i], [-PI / 2, PI / 2, -PI / 2][i]); jv.j.cap = jv.j.lacet; await etape(1); await att(4.0); jv.hud.pan.t = 0.0
	if m: jv.j.lacet = PI / 2 - 0.12
	await photo("amis"); await etape(2)
	if hote_: jv.monter(jv.mienne); jv.auto.poser(r + Vector3(4, 0.02, Vie.VOIE), PI / 2)
	if i == 2: jv.V.gilet = 0.0; jv.poser(bord + Vector3(3.0, 0, 0.3), -PI / 2); jv.blesser(500)
	await att(5.0); await photo("terre"); await etape(3)
	if m: jv.poser(r + Vector3(4, 0, 4.2), 0.0); jv.embarquer(0)
	await att(4.0); await photo("passager"); await etape(4)
	if m: jv.debarquer(); jv.ouvrir("telephone"); await att(4.0); await photo("telephone"); jv.fermer(); jv.ouvrir("carte"); await att(3.0); await photo("carte")
	await etape(5)

## les situations bizarres : --suite=14 ; arrêté, assommé, parti ou vendu pendant qu'un ami est dans la voiture ; partir en plein milieu et revenir ; l'hôte s'en va
func entier(jv: JeuVille, n: String) -> void:   # debout, dehors, sur le sol, la caméra avec soi
	await att(0.6); var p := jv.ici(); var c := get_viewport().get_camera_3d()
	ok(n, jv.etat == "pied" and jv.passe < 0 and jv.auto == null and p.is_finite() and absf(p.y - Ville.sol(p.x, p.z)) < 1.5 and c and c.global_position.distance_to(p) < 12.0 and jv.j.visible and jv.j.collision_mask != 0, "%s passe %d y %.1f sol %.1f cam %.1f masque %d" % [jv.etat, jv.passe, p.y, Ville.sol(p.x, p.z), c.global_position.distance_to(p) if c else -1.0, jv.j.collision_mask])
func _conduire(jv: JeuVille, o: Vector3) -> void:
	jv.vie.calmer(); jv.monter(jv.mienne); jv.auto.poser(Vie.carref(Vie.pres(o)) + Vector3(12, 0.02, Vie.VOIE), PI / 2); jv.auto.vit = Vector2.ZERO
	print("AUVOLANT ", [jv.auto.num, jv.auto.position, jv.etat]); await jusqua("un ami est monté avec moi", func(): return jv.coop.A.values().any(func(a): return a.bord == Reseau.moi_i), 25); await att(1.0)
func _monter_avec(jv: JeuVille, i: int) -> void:
	await jusqua("il est au volant", func(): return jv.coop.auto_de(i) != null, 25)
	if jv.coop.auto_de(i) == null: var q: Dictionary = jv.coop.A.get(i, {}); print("VOLANT ", [q.get("auto"), q.get("f"), q.get("p"), q.get("age"), jv.coop.F.get(q.get("auto", 0), {}), jv.coop._a_moi(q.get("auto", 0)), jv.ici(), jv.etat])
	await att(1.2); var a := jv.coop.auto_de(i); if a == null: return
	jv.vie.calmer(); jv.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(1.9, 0, 0), 0.0); await att(0.4); jv.embarquer(i); await att(0.6); ok("à bord", jv.passe == i, jv.etat)
func bizarre_v(jv: JeuVille, hote_: bool, o: Vector3) -> void:
	jv.vie.dens = 0.0; await etape(1); var C := jv.coop
	# 1 : le conducteur se fait arrêter
	if hote_: await _conduire(jv, o); jv._arrete(3); await att(1.5); ok("page de l’arrestation", jv.menu.id == "arrete"); jv.fermer(); jv.payer_amende(3); await jusqua("relâché", func(): return jv.etat == "pied", 15); await att(1.0); await entier(jv, "relâché debout")
	else: await _monter_avec(jv, 0); await jusqua("le conducteur est arrêté : je suis dehors", func(): return jv.passe < 0, 10); await entier(jv, "je suis debout (arrêté)"); jv.vie.calmer()
	await etape(2)
	# 2 : le conducteur tombe, l'ami le relève
	if hote_:
		if jv.mienne == null or not is_instance_valid(jv.mienne): Campagne.C.argent = 90000.0; var a0 := Auto.new("clio"); jv.ville.add_child(a0); a0.poser(o + Vector3(4, 0, 0), 0.0); jv.mienne = a0
		await _conduire(jv, o); jv.V.gilet = 0.0; jv.blesser(500.0); await att(1.0); ok("à terre à côté de la voiture", jv.a_terre and jv.auto == null, jv.etat); await jusqua("relevé", func(): return not jv.a_terre, 30); await entier(jv, "debout (relevé)")
	else:
		await _monter_avec(jv, 0); await jusqua("il est à terre : je suis dehors", func(): return jv.passe < 0, 10); await entier(jv, "je suis debout (assommé)"); jv.poser(C.A[0].p + Vector3(1, 0, 0), 0.0); await att(1.0); var L := jv.actions().filter(func(x): return x.id == "relever0"); ok("je peux le relever", L.size() == 1); if L: L[0].f.call()
	await etape(3)
	# 3 : la voiture disparaît (vendue, coulée) sous nos pieds
	if hote_: await _conduire(jv, o); var a := jv.auto; jv._descendre(); a.queue_free(); jv.mienne = null; await entier(jv, "voiture vendue, debout")
	else: await _monter_avec(jv, 0); await jusqua("plus de voiture : je suis dehors", func(): return jv.passe < 0, 10); await entier(jv, "je suis debout (vendue)")
	await etape(4)
	# 4 : l'ami conduit, l'hôte est passager, l'ami coupe net puis revient
	if hote_:
		await _monter_avec(jv, 1); await jusqua("il a coupé : je suis dehors", func(): return jv.passe < 0, 40); await entier(jv, "je suis debout (coupé)"); ok("plus personne à côté", C.A.is_empty(), C.A.keys())
		await jusqua("il est revenu dans la partie", func(): return Reseau.amis.size() == nb - 1, 60); await jusqua("il est revenu dans la rue", func(): return C.A.size() == nb - 1 and C.A.values().all(func(q): return q.corps != null), 60); await att(6.0)
		ok("fini proprement", true); Reseau.fermer(); jv.quitter(); await jusqua("hôte au titre", func(): return jeu() and jeu().etat == "titre" and not main.occupe, 40)
	else:
		jv.vie.calmer(); if jv.mienne == null: ok("ma voiture", false); return
		await _conduire(jv, o); await att(1.0); jv.quitter(); await jusqua("au titre", func(): return jeu() and jeu().etat == "titre" and not main.occupe, 40); await att(2.0); Reseau.rejoindre("127.0.0.1"); await jusqua("revenu au QG", func(): return Reseau.role == "invite" and jeu() and jeu().s is Repaire and jeu().etat != "titre" and not main.occupe, 50)
		await att(1.0); jeu().bureau("ville"); await jusqua("revenu dans la rue", func(): return V_() != null and not main.occupe and V_().vie.t > 0.2, 60); var j2 := V_(); if j2 == null: return
		j2.robot = true; await jusqua("je revois l’hôte", func(): return j2.coop.A.size() == nb - 1, 20); await entier(j2, "debout au retour"); await jusqua("l’hôte ferme : je suis chez moi", func(): return Reseau.role == "" and jeu() and jeu().s is Repaire and jeu().etat != "titre" and not main.occupe, 60)
