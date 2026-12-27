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
	Reglages.v.pseudo = qui; await get_tree().process_frame
	if moi == "hote": await hote()
	else: await invite()
	print("COOP %s : %d bons, %d ratés" % [qui, bons, rates]); get_tree().quit(1 if rates else 0)
func va(x: float, z: float, yaw := 99.0) -> void:   # marche vers un point
	var j := jeu().j; if yaw < 9: j.lacet = yaw
	j.position = Vector3(x, j.y, z); await get_tree().physics_frame; await att(0.35)
func photo(n: String) -> void:
	if dos == "": return
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dos, qui, n]); print("CAPTURE ", n)
func hote() -> void:
	ok("ouvrir", Reseau.ouvrir("solo")); main.aller("planque", "planque", {}); await jusqua("dans la planque", func(): return jeu() and jeu().s is Repaire and not main.occupe)
	await jusqua("les amis arrivent", func(): return Reseau.amis.size() == nb - 1 and Reseau.amis.values().all(func(a): return a.has("x")), 60); await va(0.5, 1.0, 0.0)
	if arg("cas") == "soiree": await soiree_h(); return
	await att(1.5); await photo("planque"); jeu().partir()
	await jusqua("arrivé au casse", func(): return jeu() and jeu().mode in ["casse", "banque"] and jeu().s and not main.occupe, 90)
	if lieu == "banque": await banque_h(); return
	if arg("cas") != "": await cas_h(); return
	var S := jeu().S; var s := jeu().s
	ok("joueurs", S.pls.size() == nb, S.pls.size()); ok("coffres en plus", S.surs.size() == Casse.REG[lieu].coffres.size() + nb - 1, S.surs.size()); await att(2.5)
	ok("les amis ont bougé chez moi", S.pls.slice(1).all(func(p): return p.mv >= 0 and Vector2(p.x - Carte.d.points.devant[0], p.z - Carte.d.points.devant[2]).length() < 3.5), S.pls.slice(1).map(func(p): return [snappedf(p.x, .1), snappedf(p.z, .1)]))
	var A1: Dictionary = s.joueur("pl1")
	await photo("dedans"); await jusqua("un ami met le masque", func(): return S.masque, 20); await att(1.0); await photo("masque")
	for o in S.ot: o.st = "sol"; o.w = 900.0
	await jusqua("un ami a pris du butin", func(): return A1.sacP > 0 or not S.but.any(func(b): return b.vit < 0), 20)
	var ij := -1; for i in S.surs.size(): if S.surs[i].t == "jumele": ij = i
	if S.portes.has("arriere"): s.ouvrir_porte("arriere")
	var q: Dictionary = Carte.d.surs[ij]; var f = s.devant(S.surs[ij]); await va(f.x, f.z, atan2(q.x - f.x, q.z - f.z)); await att(2.0); await photo("cle"); ok("clé possible", s.actions().any(func(a): return a.id == "cle:%da" % ij), s.actions().map(func(a): return a.id)); s.faire("cle:%da" % ij); await jusqua("coffre à deux clés ouvert", func(): return S.surs[ij].s == 2, 6); await att(1.0); await photo("ouvert")
	for i in S.but.size(): var b: Dictionary = S.but[i]; if b.s == ij and s._possible("prendre:%d" % i): s.faire("prendre:%d" % i)
	ok("j’ai rempli mon sac", S.pl.sacP > 0, S.pl.sacC); s.blesser(A1, 500, {"x": 0, "y": 0, "z": 0}); ok("un ami est à terre", A1.down > 0); await att(1.5); await va(A1.x + 0.8, A1.z); await photo("terre"); s.faire("rel:pl1"); ok("relevé", A1.down <= 0); await att(1.0)
	var so: Array = s.sortie(); await va(so[0], so[2]); s._filer(); ok("on attend les absents", S.fin == null, S.fin); await jusqua("tout le monde à la sortie", func(): return s.loin_de({"x": so[0], "y": 0.0, "z": so[2]}, 9).is_empty(), 25); s._filer(); ok("réussi", S.fin != null and S.fin.f == "reussi", S.fin)
	var av: float = Campagne.C.argent; await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and jeu().ouvre == "bilan" and not main.occupe, 60); await photo("bilan"); ok("ma part", Campagne.C.argent > av or not Campagne.C.stock.is_empty(), Campagne.C.argent - av); await att(4.0); print("PART %s %d %s" % [qui, jeu().menus.bureau.arg.brut, jeu().menus.bureau.arg.notes])
	await jusqua("les amis aussi", func(): return Reseau.amis.values().all(func(a): return a.lieu == "planque"), 40); await att(3.0)
func invite() -> void:
	await att(float(arg("attend", "2"))); Reseau.chercher(true); if DisplayServer.get_name() == "headless": await jusqua("partie trouvée", func(): return not Reseau.parties.is_empty(), 25)
	Reseau.rejoindre("127.0.0.1"); await jusqua("dans la planque", func(): return Reseau.role == "invite" and jeu() and jeu().s is Repaire and not main.occupe and not Reseau.amis.is_empty(), 60); if not Reseau.actif(): return
	if arg("cas") == "soiree": await soiree_i(); return
	await va(1.6 * Reseau.moi_i - 1.5, 2.6, PI); await jusqua("arrivé au casse", func(): return jeu() and jeu().mode in ["casse", "banque"] and jeu().s and not main.occupe, 120)
	if lieu == "banque": await banque_i(); return
	if arg("cas") != "": await cas_i(); return
	var s := jeu().s; var S := jeu().S; if not s is Casse: return
	ok("miroir", s.miroir); ok("mon joueur", S.pl.i == Reseau.moi_i, S.pl.id); ok("autant de gens", S.ot.size() > 1, S.ot.size()); await va(Carte.d.points.devant[0] + 0.9 * (Reseau.moi_i - 1), Carte.d.points.devant[2], atan2(Carte.d.points.caissier[0] - Carte.d.points.devant[0], Carte.d.points.caissier[2] - Carte.d.points.devant[2])); await att(5.0)
	if Reseau.moi_i == 1: Reseau.agir(s, "masquer", [false])
	await jusqua("masques", func(): return S.masque and S.pl.arme, 20); await att(0.3); Reseau.agir(s, "crier"); await att(1.0); await photo("masque"); jeu()._feu(); await jusqua("mon tir compte", func(): return S.stat.tirs > 0, 6)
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
	if arg("cas") == "hote": Reseau.fermer(); ok("je continue seul", jeu().s == s); await att(2.0); return
	s.masquer(false); s.joueur("pl1").sacC = 500.0; s.joueur("pl1").sacP = 1.0; await jusqua("l’ami est parti", func(): return S.pls.size() == nb - 1 and Reseau.amis.size() == nb - 2, 30); ok("son sac reste", S.chC >= 500.0, S.chC); await jusqua("il revient en cours de route", func(): return S.pls.size() == nb and Reseau.amis.values().all(func(a): return a.pret), 40); await att(3.0); s.finir("rate", "Essai."); await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and not main.occupe, 40); await att(5.0)
func cas_i() -> void:
	if arg("cas") == "hote": await jusqua("ramené chez moi", func(): return Reseau.role == "" and jeu() and jeu().s is Repaire and not main.occupe, 40); return
	await att(6.0)
	if Reseau.moi_i == 1: jeu().menus.jeu.garder(); Reseau.fermer(); jeu().vers_titre(); await att(4.0); Reseau.rejoindre("127.0.0.1"); await jusqua("revenu dans le casse", func(): return jeu() and jeu().s is Casse and jeu().etat == "jeu" and not main.occupe, 40); ok("masqué", jeu().S.masque); ok("arme en main", jeu().S.pl.arme)
	await jusqua("rentré", func(): return jeu() and jeu().s is Repaire and not main.occupe, 60)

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
