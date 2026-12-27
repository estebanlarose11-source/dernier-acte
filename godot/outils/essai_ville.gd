extends Node
## Le quartier test joué tout seul : --essaiville (contrôles, sans image) ou --jeuville=rue,volant,… --sortie=dossier (captures).
var main: Node
const INT := ["villa", "maison", "appart", "club", "techno", "cellule", "cour", "nef"]
var jv: JeuVille
var bon := 0
var rate := 0
var part := ""          # rue, police, prison, maison, affaires, pages : une partie seulement (à lancer en même temps)
var dos := "/tmp/cap"
func _init(m: Node) -> void: main = m
func v(o: bool, t: String) -> void:
	if o: bon += 1
	else: rate += 1
	print("OK   " if o else "ESSAI RATÉ : ", t)
func att(s: float) -> void: for i in int(s * (8 if DisplayServer.get_name() != "headless" and RenderingServer.render_loop_enabled else 60)): await get_tree().process_frame
func fin(f: Callable, n := 600) -> bool:
	var i := 0
	while i < n and not f.call(): i += 1; await get_tree().process_frame
	return f.call()
func neuf(x: Dictionary, argent := 3000.0, xp := 0.0) -> void:
	if jv: jv.queue_free(); await get_tree().process_frame
	Campagne.C = Campagne.neuve(); Campagne.C.argent = argent; Campagne.C.xp = xp; Reglages.v.pseudo = "Patron"; for k in x.get("V", {}): Empire.V()[k] = x.V[k]
	jv = JeuVille.new(x); jv.robot = true; add_child(jv); await att(0.2)
func action(id: String) -> Callable:
	for a in jv.actions(): if a.id.begins_with(id): return a.f
	return Callable()
func faire(id: String) -> bool:
	var f := action(id); if f.is_valid(): f.call(); await att(0.1); return true
	return false
func _ready() -> void:
	Campagne.essai = true; main.c.visible = false; var L := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--jeuville="): L = Array(a.substr(11).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
	Reglages.v.tiers_ville = true; Flou.dt_fixe = 0.05 if DisplayServer.get_name() != "headless" else 0.0
	for a in OS.get_cmdline_user_args(): if a.begins_with("--essaiville="): part = a.substr(13)
	if L: for n in L: await _vue(n)
	else: await _essai()
	get_tree().quit(1 if rate else 0)
func _essai() -> void:
	for q in [["rue", _marche], ["police", _police], ["prison", _prison], ["maison", _maison], ["affaires", _affaires], ["pages", _pages], ["armes", _armes]]:
		if part in ["", q[0]]: seed(5); await neuf({"ou": "planque", "V": {"heure": 15.0}}); await q[1].call()
	print("BILAN ville : %d bons, %d ratés" % [bon, rate])
func _marche() -> void:
	print("ville : ", jv.ville.quartier(jv.j.position.x, jv.j.position.z)); v(jv.actions().any(func(a): return a.id == "planque"), "on sort devant la porte de la planque")
	var p = jv.j.position; jv.j.lacet += PI / 2; jv.j.bouge = Vector2(0, 1); await att(1.2); v(jv.j.position.distance_to(p) > 1.5, "marcher (%.1f m)" % jv.j.position.distance_to(p)); jv.j.bouge = Vector2.ZERO
	await att(1.5); v(jv.vie.garees.size() > 3, "%d voitures garées" % jv.vie.garees.size()); v(jv.vie.circ.size() > 2, "%d voitures roulent" % jv.vie.circ.size()); v(jv.vie.gens.size() > 2, "%d passants" % jv.vie.gens.size())
	# voler une voiture garée
	var a: Auto = jv.vie.garees.values()[0]; jv.j.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(a.t().x / 2 + 0.7, 0, 0), 0); jv.appuiF = true; v(await fin(func(): return jv.auto != null, 1500), "voler une voiture garée"); jv.appuiF = false
	if jv.auto:
		var q = jv.auto.position; jv.auto.gaz = 1.0; jv.auto.volant = 0.25; await att(3.0); v(jv.auto.position.distance_to(q) > 4, "rouler (%.0f m, %d km/h)" % [jv.auto.position.distance_to(q), jv.auto.kmh()]); jv.auto.gaz = 0; jv.auto.volant = 0
		var g = jv.libre(jv.ville.lieux.garage.porte); jv.auto.poser(g[0], g[1]); jv.auto.vit = Vector2.ZERO; jv.vie.calmer(); var m: float = Campagne.C.argent; await att(0.2); v(await faire("vendre") and Campagne.C.argent > m and jv.auto == null, "revendue à Mirko : %d €" % int(Campagne.C.argent - m))
func _police() -> void:
	jv.vie.chercher(2); await att(4.0); v(jv.vie.flics.size() > 0, "%d voitures de police" % jv.vie.flics.size())
	for i in 40:
		if jv.etat == "menu": break
		await att(1.0); if i % 6 == 0: print("ville : ", i, " s, vus ", jv.vie.vus, " prise %.1f, agents %s, " % [jv.vie.prise, jv.vie.agents.map(func(q): return snappedf(jv.vie.dist(q.n.position), 0.1))], jv.vie.flics.map(func(f): return "%d m %d km/h" % [int(jv.vie.dist(f.a.position)), int(f.a.kmh())]))
	v(jv.etat == "menu" and jv.menu.id == "arrete", "la police finit par arrêter celui qui ne bouge pas")
func _prison() -> void:
	jv.aller_en_prison(2); await att(0.3); v(jv.detenu != null and jv.piece is Prison, "en cellule")
	var T = jv.detenu.T; var P := jv.piece as Prison; var va := func(k: String): jv.j.poser(P.o + Vector3(P.pts[k].x, 0, P.pts[k].z), 0)
	va.call("tel"); v(action("tel").is_valid(), "le téléphone de la cellule"); Campagne.C.argent = 5000; v(T.commander("herbe", Taule.VOIES.keys()[0]) == "", "commander un colis"); v(await fin(func(): Empire.avancer(0.05); T.avancer(0.05); return T.P.colis != null and T.P.colis.la, 800), "le colis arrive")
	if T.P.colis: var z: Vector3 = P.pts.mur if T.P.colis.voie == "mur" else P.pts.porte; jv.j.poser(P.o + Vector3(z.x, 0, z.z), 0); v(await faire("colis"), "ramasser le colis")
	va.call("table"); v(await faire("pese"), "balance"); if jv.detenu.jauge: jv.detenu.jauge.a = jv.detenu.jauge.z; v(await faire("peser"), "arrêter l’aiguille"); print("ville : prison ", T.P.doses, T.P.vrac.keys())
	T.P.sachets = 40; v(await faire("emb"), "emballer"); while T.P.vrac: jv.detenu._balance(T.P.vrac.keys()[0]); jv.detenu.jauge.a = jv.detenu.jauge.z; jv.detenu._pese()
	while T.P.doses and T.P.sachets > 0: T.emballer(T.P.doses.keys()[0])
	T.P.doses = {}; va.call("table"); v(await faire("poche"), "mettre en poche : %d" % Taule.nb(T.P.poche)); jv.V.heure = 15.0; await att(0.3); var c := 0; var arg: float = T.P.argent
	for k in jv.detenu.gars: var g: Dictionary = jv.detenu.gars[k]; jv.j.poser(P.o + Vector3(g.x, g.y, g.z + 1.0), 0); if action("g_").is_valid(): c += 1; var o = T.veut(k); if o.has("d"): T.vendre(k, o, 1.0)
	v(c >= 5, "parler aux détenus (%d)" % c); v(T.P.argent > arg, "vendre en prison : %d €" % int(T.P.argent - arg)); jv.j.poser(P.o + Vector3(18.2, 0, 0), 0); v(await faire("cour"), "sortir dans la cour"); v(jv.detenu.en_cour(), "dans la cour"); v(await faire("retour") and not jv.detenu.en_cour(), "rentrer")
	va.call("matelas"); T.P.pochons = {"herbe": {"n": 6, "pur": 0.6}} if T.P.pochons.is_empty() else T.P.pochons; v(await faire("c_"), "cacher sous le matelas"); va.call("dormir"); v(await faire("dormir"), "dormir"); jv.ouvrir("telephone"); v(jv.menu.racine.get_child_count() > 2, "appeler l’avocat depuis la prison"); Campagne.C.argent = 50000; jv.liberer(true); await att(0.2); v(jv.V.prison == null and jv.piece == null and jv.detenu == null, "dehors aussitôt payé")
func _maison() -> void:
	jv.vie.calmer(); jv.V.heure = 14.0; jv.ville.regler_heure(14.0); var o: Dictionary = jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "")[3]; jv.poser(o.porte + o.dir, 0); v(await faire("maison"), "crocheter une villa"); v(jv.piece is Maison, "dans la maison"); if not jv.piece is Maison: return
	var M := jv.piece as Maison; print("ville : butins ", M.butins.size()); var n := 0
	for b in M.butins: jv.j.poser(M.o + b.p * Vector3(1, 0, 1), 0); if action("butin").is_valid(): n += 1; await faire("butin")
	v(n >= M.butins.size() * 0.8, "%d cachettes sur %d à portée" % [n, M.butins.size()]); v(jv.poids() > 0 and jv.poids() <= jv.sac_max(), "sac : %.1f kg" % jv.poids()); jv.j.poser(M.o + M.sortie, 0); v(await faire("sortie") and jv.piece == null, "ressortir"); v(jv.vide(o), "la maison reste vide une semaine")
	var st = jv.V.butin.size(); var r = jv.ranger(); v(st > 0 and r.objets.size() == st and jv.V.butin.is_empty(), "le butin part à la planque")
	# réveil et alarme
	jv.entrer_maison(jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "" and not jv.vide(b))[5]); jv.alerte = 0.2; await att(0.5); v(jv.vie.etoiles >= 2, "l’alarme amène la police"); jv.prisT = 0.1; await att(0.5); v(jv.etat == "menu" and jv.menu.id == "arrete" and jv.piece == null, "trop lent : arrêté"); Campagne.C.argent = 90000; jv.payer_amende(1); await att(0.2); v(jv.etat == "pied", "relâché après l’amende")
func _affaires() -> void:
	jv.vie.calmer(); jv.poser(jv.point("halles"), 0); v(action("point").is_valid(), "le coin des Halles"); v(Empire.acheter_nadir("herbe", 50, jv.V.sac), "acheter à Nadir"); var m: float = Campagne.C.argent; v(await fin(func(): return jv.clients.any(func(c): return c.etat == "attend"), 4000), "un client arrive"); if await faire("client"): v(Campagne.C.argent != m, "vendu : %d €" % int(Campagne.C.argent - m))
	Campagne.C.xp = 1600.0; jv.V.heure = 23.6; jv.poser(jv.place_de("neon")[0], 0); await att(0.6); v(jv.figurants.has("f_neon"), "la file devant le Néon"); jv.V.sac = {"cocaine": {"g": 30.0, "pur": 0.7}}; seed(3); v(await faire("neon"), "entrer au Néon")
	if jv.piece is Club:
		var C := jv.piece as Club; var x := 0; Campagne.C.argent = 100.0; m = 100.0
		for f in C.foule: if f.role == "" and x < 6 and jv.piece: jv.j.poser(C.o + f.p + Vector3(0.8, 0, 0), 0); if await faire("fete"): x += 1
		v(x > 0 and Campagne.C.argent > m, "vendre sur la piste : %d fois, %d €" % [x, int(Campagne.C.argent - m)]); if jv.piece: jv.j.poser(C.o + C.pts.bar, 0); v(action("bar").is_valid(), "le barman"); jv.j.poser(C.o + C.pts.sortie, 0); v(await faire("sortie"), "quitter la boîte")
	jv.vie.calmer(); Campagne.C.argent = 500000; Campagne.C.xp = 0.0; v(jv.menu._acheter_auto("i8" if Auto.CAT.has("i8") else Auto.CAT.keys()[0]) and jv.mienne != null, "acheter une voiture sans aucun niveau"); print("ville : taxi ", jv.vie.etoiles, jv.etat, Campagne.C.argent); jv.taxi(jv.place_de("bijouterie")[0], "x"); v(jv.j.position.distance_to(jv.ville.lieux.bijouterie.porte) < 6, "taxi jusqu’à la bijouterie"); v(action("lieu").is_valid(), "la porte de la bijouterie")
func _armes() -> void:
	var A = jv.armes; await att(1.5); jv.touche(KEY_1); await att(1.0); v(A.sortie and A.jr.cam.current, "sortir son arme"); v(jv.vie.arme, "la rue la voit")
	# un passant devant soi : il lève les mains, on prend son portefeuille
	jv.vie.calmer(); if jv.vie.gens.is_empty(): jv.vie._passant()
	var q: Dictionary = jv.vie.gens[0]; q.n.position = jv.j.position + jv.j.avant() * 3.0; jv.j.tiers = false; jv.j.pitch = -0.08; A.vise_ = true; await att(0.6); v(q.get("mains", 0.0) > 0, "le passant lève les mains"); var m: float = Campagne.C.argent + jv.V.get("sale", 0.0); v(await faire("passant") and q.vide, "prendre son portefeuille"); v(Campagne.C.argent + jv.V.get("sale", 0.0) > m, "ça rapporte")
	# la police : ils tirent, on riposte
	jv.vie.chercher(3); var f := {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.add_child(f.a); f.a.poser(jv.j.position + jv.j.avant() * 14.0 + Vector3(0, 0.02, 0), 0); jv.vie.flics.append(f); jv.vie._descendre(f); var s0: float = jv.V.sante + jv.V.gilet
	v(await fin(func(): return jv.V.sante + jv.V.gilet < s0, 1500), "un agent te touche"); v(jv.vie.prise == 0.0, "arme en main, on ne se fait pas menotter")
	var n := 0
	while jv.vie.agents.size() and n < 1500 and jv.etat == "pied":
		n += 1; jv.V.sante = 100.0; var g: Dictionary = jv.vie.agents[0]; var o = A.jr.cam.global_position; var d: Vector3 = (g.n.position + Vector3.UP * 1.25 - o).normalized(); jv.j.lacet = atan2(d.x, d.z); jv.j.pitch = asin(d.y); A.gachette = n % 20 < 3; if A.reste()[0] == 0 and A.reste()[1] == 0: A.reste()[1] = 24
		await get_tree().process_frame
	A.gachette = false; A.vise_ = false; v(jv.vie.tombes.size() > 0, "agents à terre : %d (%d images)" % [jv.vie.tombes.size(), n]); v(jv.vie.etoiles >= 4, "%d étoiles" % jv.vie.etoiles)
	A.reste()[0] = 0; A.reste()[1] = 20; jv.touche(KEY_R); await att(3.0); v(A.reste()[0] > 0, "recharger : %d / %d" % A.reste()); jv.touche(KEY_1); await att(0.2); v(not A.sortie and jv.j.cam.current, "ranger son arme"); jv.vie.calmer(); jv.touche(KEY_1); var a := Auto.new("logan"); jv.add_child(a); a.volee = true; a.poser(jv.j.position, 0); jv.monter(a); await att(0.2); v(not A.sortie and jv.camA.current, "rangée en montant en voiture")
func _pages() -> void:
	Campagne.C.xp = 7000.0; jv.V.fourn.ouvert = true; var b: Dictionary = jv.ville.bats.filter(func(q): return q.genre == "boutique" and q.get("lieu", "") == "")[0]
	for q in [["pause"], ["telephone"], ["carte"], ["lieu", "bijouterie"], ["lieu", "banque"], ["gerant", b], ["point", "halles"], ["commerce", "c_auto"], ["garage"], ["concession"], ["tailleur"], ["club", "neon"], ["avocat"], ["arrete", 2]]: jv.ouvrir(q[0], q[1] if q.size() > 1 else null); await att(0.05); v(jv.menu.racine.get_child_count() >= 3, "page " + q[0]); jv.fermer()
	Empire.acheter_commerce("c_auto"); Empire.recruter("halles"); jv.ouvrir("commerce", "c_auto"); jv.fermer(); jv.ouvrir("point", "halles"); jv.fermer(); jv.garder(); v(jv.V.pos.size() == 4, "position gardée")

# ───── captures
func _vue(n: String) -> void:
	var h: float = {"nuit": 23.6, "file": 23.7, "club": 23.8, "techno": 1.0, "cellule": 15.0, "cour": 15.0}.get(n, 16.5); var x := {"V": {"heure": h, "vu": {"rue": 1, "volant": 1, "maison": 1, "taule": 1}}}; seed(4)
	match n:
		"rue": x.ou = "bijouterie"
		"volant", "police", "poursuite", "vitesse", "nuit": x.ou = "planque"
		"file", "club": x.ou = "neon"
		"garage": x.ou = "garage"
	# rien n'est dessiné pendant l'attente : bien plus rapide, mais il faut lancer avec --fixed-fps 60 (à enlever si le jeu reçoit des particules)
	DirAccess.make_dir_recursive_absolute(dos); 	RenderingServer.render_loop_enabled = not n in INT   # en ville, la première image demande que tout soit déjà dessiné
	await neuf(x, 48200.0, 1800.0); jv.V.sac = {"herbe": {"g": 85.0, "pur": 0.62}}; jv.set_process(true)
	match n:
		"volant", "nuit", "police", "poursuite", "vitesse":
			var a := Auto.new("i8" if Auto.CAT.has("i8") else "logan", Color("b01820")); jv.add_child(a); a.volee = true; var c = Vie.carref(Vector2i(14, 8)); a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.eclairer(jv.ville.nuit > 0.4); jv.monter(a); a.gaz = 1.0 if n == "vitesse" else 0.8; if n == "vitesse": a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.vit = Vector2(30, 0)
			await att(2.0); if n in ["police", "poursuite"]: jv.vie.chercher(2 if n == "police" else 4); await att(3.0)
		"halles", "vendeurs": jv.poser(jv.point("halles") + Vector3(2.6, 0, 3.0), -2.6); if n == "vendeurs": jv.V.points.halles.equipe = 2
		"file": var q: Array = jv.place_de("neon"); jv.poser(q[0] + (jv.ville.lieux.neon.dir as Vector3) * 5.0, q[1] + PI + 0.5)
		"club", "techno": jv.bat = jv.ville.lieux.neon; var C := Club.new("neon" if n == "club" else "techno"); jv._dedans(C, C.pts.entree + Vector3(0, 0, -2.5), PI)
		"villa", "maison", "appart": jv.entrer_maison(jv.ville.bats.filter(func(b): return b.genre == ("villa" if n == "villa" else "immeuble" if n == "appart" else "maison") or n == "maison" and b.genre == "pavillon")[2]); jv.bruit = 24; jv.V.butin = {"montre": 1}
		"arme", "viser", "fusillade":
			Campagne.C.armes = ["p38", "deagle", "m4a1"]; Campagne.C.poche = "deagle"; Campagne.C.prises = ["m4a1"]; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)
			var ce = Vie.carref(Vector2i(14, 8)); jv.poser(ce + Vector3(10, 0, 0.4), PI / 2); await att(1.0); jv.armes.prendre(1 if n == "arme" else 0); jv.j.tiers = n == "fusillade"; jv.armes.vise_ = n != "arme"; jv.vie.dens = 0.0
			if n == "viser": jv.vie._passant(); jv.vie._passant(); await att(4.0); jv.armes.recharger(); jv.armes.jr.recharge = 0.0; jv.armes.jr.jouer("idle"); if jv.vie.gens: jv.vie.gens[0].n.position = jv.j.position + jv.j.avant() * 3.4 + Vector3(0, 0, 0.1); jv.vie.gens[0].mains = 30.0; await att(1.0)
			if n == "fusillade":
				jv.vie.chercher(3); for k in 2: var f := {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.add_child(f.a); f.a.poser(jv.j.position + Vector3(13 + k * 3, 0.02, 2.6 - k * 5.4), PI * (0.3 + k * 0.4)); jv.vie.flics.append(f); jv.vie._descendre(f); jv.vie._descendre(f)
				await att(2.5); jv.armes.tir_ = 9.0
		"cellule": jv.aller_en_prison(2); jv.detenu.T.P.pochons = {"herbe": {"n": 8, "pur": 0.6}}; jv.detenu.P.montrer(jv.detenu.T.P); jv.detenu.P.television(true)
		"cour":
			jv.aller_en_prison(2); jv.j.poser(jv.piece.o + jv.piece.pts.retour + Vector3(0, 0, 3), 0.2); for g in jv.detenu.gars.values(): g.t = 0.0
			jv.detenu.T.P.poche = {"herbe": {"n": 8, "pur": 0.6}}; await att(4.0)
		"nef": jv.aller_en_prison(2); jv.j.poser(jv.piece.o + Vector3(-14, 0, 0.4), PI / 2)
		"telephone", "carte", "garagep", "concession", "tailleur", "avocat": jv.ouvrir(n)
		"point": jv.V.points.halles.equipe = 2; jv.V.points.halles.stock = {"herbe": {"g": 120.0, "pur": 0.6}}; jv.V.points.halles.caisse = 840.0; jv.ouvrir("point", "halles")
		"arrete": jv.ouvrir("arrete", 2)
	print("CAPTURE prépare ", Time.get_ticks_msec()); await att(1.5); jv.hud.activite(20.0); await att(0.8); RenderingServer.render_loop_enabled = true; for i in (5 if jv.piece else 3): await RenderingServer.frame_post_draw; pass
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("CAPTURE ", n, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
