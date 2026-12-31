extends Node
## Captures de la campagne : godot --path . -- --scenes=titre,planque,plan,epi_client… --sortie=dossier
var main: Node
var dos := "/tmp/cap"
var riche := false
func _init(m: Node) -> void: main = m; process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	var L := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scenes="): L = a.substr(9)
		if a.begins_with("--sortie="): dos = a.substr(9)
		if a == "--riche": riche = true
	DirAccess.make_dir_recursive_absolute(dos); seed(4); Campagne.C = Campagne.neuve(); Campagne.C.vu.accueil = 1; var C: Dictionary = Campagne.C; main.c.visible = false
	if riche: C.argent = 2340500.0; C.niv.merge({"coffre": 4, "ecrins": 3, "cameras": 4, "antenne": 3, "decodeur": 3, "outils": 3, "perceuses": 1, "crochets": 3, "verre": 1, "sac": 3, "gilet": 3, "trousse": 1, "garage": 2, "salle": 2, "contacts": 1}, true); C.xp = 820.0; C.points = 3; C.talents.doigts = 2; C.talents.ombre = 1; C.exp = {"enclume": 3, "rempart": 1}; C.mods = {"m4a1": 2, "deagle": 1}; C.poche = "deagle"; C.masques = Tenues.MASQUES.keys().slice(0, 6); C.tenues = Tenues.TENUES.keys().slice(0, 8); C.conso.fumigene = 2; C.armes = Campagne.ARSENAL.keys(); C.prises = ["m4a1", "spas12"]; C.casses = 14; C.gagne = 5200000.0; C.equipe = {"perceur": "enclume", "conducteur": "mistral", "tireur": "rempart", "guetteur": "radar"}; C.stock = {"bague": 14, "bague_saphir": 8, "collier": 9, "collier_rubis": 5, "montre_or": 12, "diamants": 14, "lingot": 6, "bouteille": 20}; C.etoiles = {"epicerie": 3, "bijouterie": 2}; C.faits = {"epicerie": 6, "bijouterie": 4}; C.cours.montres = 1.18; C.cours.lingots = 0.88
	else: C.argent = 4820.0; C.xp = 64.0; C.points = 2; C.faits = {"laverie": 1}; C.etoiles = {"laverie": 2}; C.stock = {"montre": 1, "champagne": 6, "produit": 5, "terminal": 1}; C.casses = 1
	var ici := ""; var j: Jeu
	for v in L.split(","):
		if v == "prologue":   # la banque, avec un conseil à l'écran
			var jp: Jeu = await main._monter("banque", "banque", {"opt": {"diff": "facile", "court": true, "guide": true}}, true); jp.S.t = 9.0; ici = ""; jp.hud.carton.t = 0.0
			for i in 6: await RenderingServer.frame_post_draw
			jp.hud.conseil = {"txt": jp.GUIDE[0][0], "l": 6.0}; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dos + "/prologue.png"); print("CAPTURE prologue")
			jp.hud.conseil = {}; jp.S.masque = true; jp.S.act = 3; jp.S.porte = 1; jp.S.pl.arme = true; jp.gele = true; for i in 4: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dos + "/banque3.png"); print("CAPTURE banque3"); continue
		var t0 := Time.get_ticks_msec(); var lieu: String = _lieu(v); var n := 14
		if lieu == "planque":
			if ici != "planque" or v in ["titre", "plusieurs"] or j.etat == "titre": j = await main._monter("planque", "titre" if v in ["titre", "plusieurs"] else "planque", {}, true); ici = lieu
			if v == "titre": Empire.V().journal = [[3, 21.0, "Tabac du Port", "2 480 € en liquide, personne à terre"], [3, 14.0, "Coin des Halles", "Milo a vendu 40 g, 360 €"], [2, 23.0, "Police", "Semée sur les quais après quatre minutes"], [2, 11.0, "Mirko", "Une Clio revendue 640 €"]]; j.menus.titre()
			if v == "plusieurs": j.menus.plusieurs(); Reseau.parties["192.168.1.20"] = {"n": "Alba", "nj": 2, "v": Reseau.VERSION, "lieu": "planque", "t": 1 << 40}; Reseau.trouvees.emit()
			elif v.begins_with("ordi"):
				C.xp = 3600.0; C.argent = 148000.0; var E := Empire.V(); E.planque = true; E.propre = 64000.0; E.jour = 12; E.heure = 19.0; E.points.halles.equipe = 2; E.points.halles.caisse = 4200.0; E.points.peupliers.equipe = 1; E.commerces[E.commerces.keys()[0]].a_moi = true; E.commerces[E.commerces.keys()[0]].sale = 9000.0; Empire.melanger(E.drogue, "herbe", 420, 0.7); C.stock = {"montre": 3, "bague": 4}; C.casses = 6
				var q := v.trim_prefix("ordi").trim_prefix("_").split("-"); if "x" in q: Operation.commencer("b_faubourg"); Operation.noter("plan")
				if q[0] in ["legales", "employes", "empire", "adjoint"]:      # ordi_legales, ordi_legales-c_pain, ordi_legales-c_pain-sale, ordi_employes, ordi_employes-fiche
					E.propre = 900000.0; for z in ["c_pain", "c_resto", "c_super"]: Societes.acheter(z)
					for z in 9: Salaries.creer("s%d" % z, ["c_pain", "c_pain", "c_resto", "c_resto", "c_resto", "c_super", "collecte", "atelier", ""][z], 0.2 + 0.07 * z, z == 1)
					E.heure = 9.0; for z in 28: Empire.avancer(1.0)
					Societes.C("c_resto").pb = "panne"; PagesSoc.soc = q[1] if q.size() > 1 and q[1] != "fiche" else ""; PagesSoc.volet = q[2] if q.size() > 2 else "jour"; PagesSoc.qui = "s1" if "fiche" in q else ""; q = PackedStringArray([q[0]])
					if q[0] in ["empire", "adjoint"]: E.alertes.freq = 0; Salaries.placer("s1", "adjoint"); Bandes.etat("loups").haine = 60.0; Adjoint._regarde(); Alertes.lancer("menace", ["c_resto", Empire.COMMERCES.c_resto.n, "c_resto"], "loups"); Tableau.matin()
				j.bureau("ordi", q[0] if q[0] else "bord"); if q.size() > 1 and q[1] != "x": j.menus.bureau.ordi.choix = q[1]; j.menus.bureau.refaire()
			elif v == "bilan": j.bureau("bilan", {"lieu": "bijouterie", "ok": true, "why": "Au volant, sans se retourner.", "brut": 184300.0, "part": 21, "cash": 31200.0, "objets": {"bague": 12, "montre_or": 7, "diamants": 4}, "perdu": 0.0, "brade": 0.0, "caution": 0.0, "etoiles": 2, "nouv": 1, "bonus": 22500.0, "pris": [], "notes": ["L’enregistreur est avec toi : aucune image de vous."], "defis": [[true, "Sortir avec plus de 150 000 €"], [false, "Sans un coup de feu, sans un blessé"], [true, "Tous les coffres ouverts (hors annexe)"]], "t": 411.0, "xp": 74.0, "rangs": 1, "points": 2, "promus": ["enclume"]})
			elif v == "reserve":
				var E := Empire.V(); C.stock = {"champagne": 46, "produit": 30, "terminal": 14}; for d in Empire.DROGUES: Empire.melanger(E.drogue, d, 1500, 0.7)
				E.sacs_planque = [1, 2, 3, 4, 5]; _va(j, 9.3, 0.2, 0.0, -0.2)
			elif v == "talents":
				C.xp = 1980.0; C.perso = {"patron": {"n": "Patron", "trafic": 460.0, "braquage": 900.0, "conduite": 90.0}}; C.hote_n = "patron"; Reglages.v.pseudo = "Patron"; j.bureau("talents")
			elif v == "briefing":
				var E := Empire.V(); C.xp = 1980.0; E.heure = 20.5; E.jour = 5; E.points.peupliers.equipe = 1; E.points.halles.equipe = 1; Empire.melanger(E.points.halles.stock, "herbe", 600, 0.6); E.points.halles.caisse = 2140.0; E.points.halles.chaud = 60.0; Empire.melanger(E.drogue, "cocaine", 120, 0.8); j.bureau("briefing")
			elif v == "debrief": j.bureau("debrief", [["Meilleur dealer", "Alba", "12 400 € vendus"], ["Abonné à la prison", "Milo", "9 jours"], ["Plus gros carton au volant", "Patron", "137 km/h dans le mur"], ["Fléau des serrures", "Alba", "6 cambriolages"]])
			elif v == "code": Reseau.role = "hote"; Reseau.amis = {2: {"i": 1, "n": "Alba", "f": true, "pret": false, "q": [], "lieu": "planque"}}
			elif v == "ville": j.bureau("plan"); j.menus.bureau.ouvrir("ville")
			elif v != "titre" and v != "planque" and v != "plusieurs" and not v.begins_with("pl_"): j.bureau(v)
			elif v.begins_with("pl_"):
				j.hud.visible = not "--nu" in OS.get_cmdline_user_args()
				if j.etat == "bureau": j.fermer_bureau()
				for z in OS.get_cmdline_user_args(): if z.begins_with("--riche="): Empire.V().planque = true; C.argent = float(z.get_slice("=", 1)); C.niv.coffre = 0 if C.argent < 2e4 else (3 if C.argent < 5e5 else 6); C.stock = {} if C.argent < 5e4 else {"montre": 3, "bague": 6, "lingot": 3 if C.argent < 1e6 else 22, "buste": 1, "bronze": 1, "vase": 2, "toile": 2}
				if v == "pl_culture": _rempli()
				if "--palier=2" in OS.get_cmdline_user_args(): Campagne.C.ville.planque = true; Palier.P().niv = 2
				if v == "pl_equipe" or v == "pl_plan": Campagne.C.equipe.perceur = "enclume"; Campagne.C.equipe.conducteur = "virage"
				var q: Array = {"pl_passage": [2.1, -1.2, PI / 2, 0.0], "pl_plan": [2.1, -2.95, PI / 2, 0.10], "pl_equipe": [3.05, -3.7, PI, 0.12], "pl_tas": [-6.15, 7.95, 0.0, -0.62], "pl_tas2": [-0.75, -1.45, PI, -0.62], "pl_salle": [4.2, 4.6, -2.55, -0.05], "pl_affaires": [-0.6, 0.2, PI, 0.03], "pl_est": [-6.4, -0.6, 1.75, -0.06], "pl_culture": [-9.6, 1.45, -1.05, -0.08], "pl_culture2": [-12.3, 1.6, -0.75, -0.12], "pl_labo": [-12.6, -1.6, -2.25, -0.16], "pl_labo2": [-17.0, -1.7, 2.75, -0.18], "pl_couloir": [-10.0, 0.0, -PI / 2, -0.05], "pl_compte": [-2.9, 3.9, -2.35, -0.22], "pl_riche": [2.4, 6.75, -0.62, -0.10], "pl_riche2": [2.6, 10.9, 2.3, -0.1], "pl_coffre": [2.4, 4.0, 0.0, -0.06], "pl_coffre2": [2.4, 6.7, -0.25, -0.2], "pl_salon": [-6.9, 6.9, 0.25, -0.1], "pl_salon2": [-3.6, 7.6, -0.75, -0.1], "pl_garage": [6.4, 4.6, 2.4, -0.05], "pl_pixel": [-4.6, 0.6, -2.3, -0.02], "pl_masques": [-3.75, 2.6, 0.0, -0.05], "pl_porte": [9.6, 4.6, -2.0, -0.04]}[v]; _va(j, q[0], q[1], q[2], q[3]); if q.size() > 4: j.j.position.y = q[4]; j.S.pl.y = q[4]   # à quel étage
		else:
			C.cible = lieu; var o := Campagne.options(); o.arr = "derriere" if "arr" in v else "client"; o.graine = 7; for z in OS.get_cmdline_user_args(): if z.begins_with("--look="): o.look = {"tenue": z.get_slice("=", 1).get_slice("/", 0), "masque": z.get_slice("/", 1), "g": 0}
			for z in OS.get_cmdline_user_args(): if z.begins_with("--arme="): C.poche = z.get_slice("=", 1); C.prises = []
			if "coop" in v: o.nj = 3; Reseau.role = "hote"; Reseau.amis = {2: {"i": 1, "n": "Milo", "f": false, "pret": false, "q": []}, 3: {"i": 2, "n": "Zoé", "f": true, "pret": false, "q": []}}
			if lieu != "epicerie": o.sor = "chauffeur" if riche else "voiture"
			Engine.time_scale = 1.0
			if not ("coop" in v and ici == lieu and Reseau.role != ""): j = await main._monter(lieu, "casse", o, true)   # mêmes lieux : on déplace seulement la caméra
			ici = lieu; await _casse(j, v); n = 6 if "coop" in v else 10; if v.ends_with("_pause"): j.menus.pause()
		if v.ends_with("_mains"):   # chaque arme en main, à la hanche puis en visée : --armes=p38,deagle…
			j.s.masquer(false); j.S.pl.arme = true; j.S.ot.clear(); var pz: Dictionary = Carte.d.zones[0]; _va(j, pz.x1 - 0.9, pz.z1 - 0.9, -PI * 0.75, -0.05); for z in OS.get_cmdline_user_args(): if z.begins_with("--armes="):
				for w in z.substr(8).split(","):
					for vs in [false, true]:
						j.j.sorties = [w]; if j.j.arme != w: j.j.prendre(w)
						j.S.pl.arme = true; var bt := InputEventMouseButton.new(); bt.button_index = MOUSE_BUTTON_RIGHT; bt.pressed = vs; Input.parse_input_event(bt)
						for i in 14: await RenderingServer.frame_post_draw
						get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [dos, w, int(vs)])
		if v.ends_with("_equipe"):   # une image par style : --looks=costume/zoo,rouges/clowns…
			j.hud.affiche = false; j.S.pl.arme = false; j.S.ot.clear(); for z in OS.get_cmdline_user_args(): if z.begins_with("--looks="):
				for w in z.substr(8).split(","):
					j.S.opt.look = {"tenue": w.get_slice("/", 0), "masque": w.get_slice("/", 1), "g": int(w.get_slice("/", 2))}
					for c in j.S.crew: if j.monde.P.has(c.id): j.monde.P[c.id].queue_free(); j.monde.P.erase(c.id)
					for i in 6: j.S.masque = true; await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png("%s/look_%s_%s.png" % [dos, w.get_slice("/", 0), w.get_slice("/", 1)])
		for a in OS.get_cmdline_user_args(): if a.begins_with("--geste="): for i in 3: await get_tree().process_frame   # les mains au QG : --scenes=pl_tas --geste=sniffe/1.4
		for a in OS.get_cmdline_user_args(): if a.begins_with("--geste="): Engine.time_scale = 0.002; j.j.fait(a.get_slice("=", 1).get_slice("/", 0), "", null, float(a.get_slice("/", 1))); j.j.fg.d = 90.0; j.j.fg.w = 1.0
		j.hud.carton.t = 0.0; j.viseT = 1.0 if j.etat == "bureau" else j.viseT
		for i in n: await RenderingServer.frame_post_draw
		if v.ends_with("_vitrine"): j.hud.visible = false; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, v]); print("CAPTURE ", v, " ", Time.get_ticks_msec() - t0, " ms, vidéo ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576), " Mo, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, " k triangles, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " dessins")
		if "--ombres" in OS.get_cmdline_user_args():   # essai : d'où vient une tache de soleil
			var d: Node = j.decor; var so: DirectionalLight3D = d.soleil
			var T := {"dure": func(): so.light_angular_distance = 0.0, "biais": func(): so.shadow_normal_bias = 0.2, "vus": func(): for q in d.get_children(): if q is MeshInstance3D and q.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "sondes": func(): for q in d.get_children(): if q is ReflectionProbe: q.visible = false, "sans": func(): so.visible = false}
			for k in T:
				T[k].call()
				for i in 5: await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dos, v, k])
	get_tree().quit()
## « tabac_client » → le tabac ; epi_ et bij_ : les deux premiers lieux
func _lieu(v: String) -> String: var k := "r_" + v.get_slice("_", 1) if v.begins_with("r_") else v.get_slice("_", 0); return "epicerie" if k == "epi" else ("bijouterie" if k == "bij" else (k if Casse.REG.has(k) else "planque"))
func _va(j: Jeu, x: float, z: float, l: float, p := 0.0) -> void: j.j.position = Vector3(x, 0, z); j.S.pl.x = x; j.S.pl.z = z; j.j.lacet = l; j.j.pitch = p; j.S.pl.yaw = l
func _casse(j: Jeu, v: String) -> void:
	var s: Casse = j.s; var S := s.S; var k := v.get_slice("_", 2 if v.begins_with("r_") else 1); var P: Dictionary = Carte.d.points
	if k == "client": return
	if k.begins_with("libre"):   # caméra libre, sans affichage : --scenes=yacht_libre0,yacht_libre1 --vu=x/z/lacet/pitch/hauteur,… (en radians)
		for a in OS.get_cmdline_user_args(): if a.begins_with("--vu="):
			var q: Array = Array(a.substr(5).split(",")[int(k.substr(5))].split("/")).map(func(t): return float(t)); _va(j, q[0], q[1], q[2], q[3]); if q.size() > 4: j.j.position.y = q[4]; j.j.y = q[4]; j.S.pl.y = q[4]   # à quel étage
		j.hud.visible = false; return
	if k == "rue": var q: Array = P.get("entree", P.devant); _va(j, 0.6, 7.4, PI, 0.06); return
	if k == "vitrine": var q: Array = P.get("entree", P.devant); _va(j, q[0] * 0.5, -0.55, PI, -0.03); return   # pour les vitrines de la ville (tools/art/vitrines.py)
	if k == "fond": var z: Dictionary = Carte.d.zones[0]; _va(j, z.x1 - 0.7, z.z1 - 0.7, -PI * 0.75, -0.10); return
	if k == "equipe":   # toute la bande, alignée devant toi
		s.masquer(false); var i := 0
		for id in ["enclume", "rempart", "vipere", "bitume"]:
			var c: Dictionary = S.crew[0].duplicate(true) if S.crew.size() else {"job": "perceur", "x": 0.0, "y": 0.0, "z": 0.0, "yaw": 0.0, "hp": 100.0, "hpm": 100.0, "moral": 70.0, "fat": 0.0, "st": "ok", "an": "idle", "mv": 0.0, "cart": null, "port": 0, "hit": 0.0}
			c.id = "e%d" % i; c.n = id; c.mod = "f" if i in [1, 3] else "m"; c.arme = ["ak74", "saiga", "spas12", "sniper"][i]; c.x = P.devant[0] - 1.5 + i * 0.95; c.z = P.devant[2] - 0.2 + 0.2 * (i % 2); c.yaw = 0.0; c.an = "idle"; if S.crew.size() > i: S.crew[i] = c
			else: S.crew.append(c)
			i += 1
		_va(j, P.devant[0], P.devant[2] + 2.7, PI, -0.03); j.monde.temps = 3.0; await get_tree().process_frame; return
	if k.begins_with("coop"):   # à trois : coopcle, coopclef (la clé au mur), cooppercer, cooptrio, coopdos
		var A: Dictionary = s.joueur("pl1"); var B: Dictionary = s.joueur("pl2"); if A.is_empty(): A = s.arriver(1, "Milo", {}, {}); B = s.arriver(2, "Zoé", {}, {}); B.f = true; s.masquer(false)
		if S.portes.has("arriere"): s.ouvrir_porte("arriere")
		if S.portes.has("chambre"): s.ouvrir_porte("chambre")
		for o in S.ot: o.st = "sol"; o.w = 99.0
		for p in S.pls: p.arme = true; p.k = ["p38", "ak74", "spas12"][p.i]
		var q: Dictionary = Carte.d.surs[-2 if k.begins_with("coopcle") else -1]; var w := s.devant(S.surs[S.surs.size() - (2 if k.begins_with("coopcle") else 1)], 1.7); var pose := func(p, x, z, l): p.x = x; p.z = z; p.yaw = l
		if k.begins_with("coopge-"):   # l'ami en plein geste, vu de côté : coopge-perce, coopge-fouille… (au coffre)
			var ge := k.get_slice("-", 1); for p in [A, B]: p.arme = false
			var w9 := s.devant(S.surs[-1], 0.95); pose.call(A, w9.x, w9.z, q.r + PI); pose.call(B, P.devant[0], P.devant[2], 0.0); A.ge = 101 + Gestes.G.keys().find(ge); _va(j, w9.x + cos(q.r) * -1.5 + sin(q.r) * 0.9, w9.z + sin(q.r) * 1.5 + cos(q.r) * 0.9, q.r + PI + (-0.9), -0.12)
			var t9 := Time.get_ticks_msec(); while Time.get_ticks_msec() - t9 < 900: await get_tree().process_frame
			return
		if k == "coopcle": var c: Array = q.cle; pose.call(A, c[0] + sin(c[3]) * 0.6, c[2] + cos(c[3]) * 0.6, c[3] + PI); A.work = true; pose.call(B, P.devant[0], P.devant[2], 0.0); _va(j, w.x, w.z, q.r + PI, -0.1); S.pl.arme = false; j.hud.affiche = true
		elif k == "coopclef": var c: Array = q.cle; for p in [A, B]: pose.call(p, P.devant[0], P.devant[2], 0.0)
		elif k == "cooppercer": s._pose(S.surs.size() - 1, ""); pose.call(A, w.x + 0.9, w.z, q.r + PI); pose.call(B, P.devant[0], P.devant[2], 0.0); _va(j, w.x, w.z, q.r + PI, -0.1)
		else: pose.call(A, P.devant[0] - 0.55, P.devant[2], 0.15); pose.call(B, P.devant[0] + 0.65, P.devant[2] + 0.25, -0.2); A.sacO = {"montre_or": 2}; A.sacC = 5200.0; B.sacC = 3100.0; B.hp = 62.0; _va(j, P.devant[0], P.devant[2] + 2.3, PI, -0.04)
		if k == "coopclef": var c: Array = q.cle; _va(j, c[0] + sin(c[3]) * 0.95, c[2] + cos(c[3]) * 0.95, c[3] + PI, -0.25)
		j.monde.temps = 3.0; await get_tree().process_frame; return
	if k == "salle": var z: Dictionary = Carte.d.zones[0]; _va(j, z.x0 + 0.9, z.z1 - 0.8, PI * 0.78, -0.08); return
	if k == "arr": _va(j, P.arriere[0], P.arriere[2] - 0.6, 0.0); return
	s.masquer(false); j.j.prendre(j.j.sorties[-1]); for i in 40: s.pas(0.05)
	s.crier()
	for o in S.ot: if o.st != "parti": o.st = "sol"; o.w = 99.0; if o.id % 2: o.att = true
	if k.begins_with("g-"):   # les mains pendant un geste : --scenes=tabac_g-prend-0.42,tabac_g-perce-1.0
		var u := k.split("-"); S.caisse = 1; s.ouvrir_porte("arriere"); if S.portes.has("chambre"): s.ouvrir_porte("chambre")
		if u[1] in ["perce", "tape", "crochete", "clef"]: var q0: Dictionary = S.surs[0]; var w0 := s.devant(q0, 0.95); _va(j, w0.x, w0.z, q0.r + PI, -0.1)
		else: _va(j, P.devant[0], P.devant[2] + 0.3, atan2(Carte.d.caisses[0].x - P.devant[0], Carte.d.caisses[0].z - P.devant[2]), -0.15)
		S.pl.arme = true; for i in 3: await get_tree().process_frame
		var ca: Dictionary = Carte.d.caisses[0]; Engine.time_scale = 0.002; j.j.fait(u[1], {"prend": "liasse", "ramasse": "sac"}.get(u[1], ""), Vector3(ca.x, ca.y, ca.z) if u[1] == "prend" else null, float(u[2])); j.j.fg.d = 90.0; j.j.fg.w = float(u[3]) if u.size() > 3 else 1.0
	if k == "caisse": S.caisse = 1; _va(j, P.devant[0], P.devant[2] + 0.3, atan2(Carte.d.caisses[0].x - P.devant[0], Carte.d.caisses[0].z - P.devant[2]), -0.15)
	if k == "vitrine": S.vit[1] = 1; S.ver += 1; s.alerte(true, "Vitrine brisée"); var q: Dictionary = Carte.d.vitrines[1]; _va(j, q.x + 1.35, q.z, -PI / 2, -0.35)
	if k == "coffre": s.ouvrir_porte("arriere"); if S.portes.has("chambre"): s.ouvrir_porte("chambre")
	if k == "coffre": s._ouvre(0); var q: Dictionary = S.surs[0]; var w := s.devant(q, 1.05); _va(j, w.x, w.z, q.r + PI, -0.12)
	if k == "perce": s._pose(1 if S.surs.size() > 2 else 0, ""); S.drills[0].chk = 99; var i: int = S.drills[0].c; S.surs[i].p = 0.42; if S.portes.has("chambre"): s.ouvrir_porte("chambre")
	if k == "perce": var q: Dictionary = S.surs[S.drills[0].c]; var w := s.devant(q, 1.9); _va(j, w.x + 0.5, w.z, q.r + PI + 0.1, -0.12)
	if k == "police": S.tSiege = S.t; s.siege(); for i in 60: s.pas(0.05)
	if k == "police": S.pl.hp = 74.0; _va(j, 0.2, -3.0, 0.2 if S.lieu == "epicerie" else 0.0)
	if k in ["nego", "mots", "otage", "dehors"]:   # les pourparlers : la jauge, le téléphone, l’otage qu’on emmène, la police postée
		for o in S.ot: if o.st == "sol": o.att = true
		S.tSiege = S.t; s.siege(); for i in 100: s.pas(0.05)
		S.pl.arme = true; _va(j, P.devant[0] - 0.6, P.devant[2] - 2.6, 0.15, -0.08); j.hud.affiche = true
		if k == "mots": s.appeler()
		if k == "otage":
			var l := Pourparlers.tenus(s).filter(func(o): return o.key == ""); s.faire("emmener:%d" % l[0].id); j.j.tiers = true; l[0].x = P.devant[0] - 0.9; l[0].z = P.devant[2] - 1.2
		if k == "dehors": j.hud.affiche = false; _va(j, P.entree[0] - 1.5, 1.6, atan2(P.police1[0] + 2.0 - P.entree[0], 8.0), 0.0)
		if k == "dehors":   # les voitures de police sont déjà arrivées
			for i in 3: await get_tree().process_frame
			for q in j.monde.pol: q[0].position = q[1]
	if k == "fuite": S.pl.sacC = 3400.0; S.pl.sacP = 9.5; S.pl.sacO = {"montre_or": 5}; s.ouvrir_porte("arriere"); var q: Array = s.sortie(); _va(j, q[0] - 2.4, q[2] + 1.2, 2.2)
	if k == "tiers": j.j.tiers = true; _va(j, P.devant[0] - 0.4, P.devant[2] + 1.6, PI - 0.5)
	j.monde.temps = 3.0
	await get_tree().process_frame

## un QG qui tourne : plants à tous les âges, lots en route, réserve et chambre forte garnies
func _rempli() -> void:
	var V := Empire.V(); V.domaine.labo = 3; var X := Usine.U("qg"); for i in Usine.cap("qg", "herbe"): X.bacs[str(i)] = {"t": 0.15 + 0.12 * (i % 8), "eau": 20.0, "soin": 1.0}
	for d in ["cocaine", "ecstasy"]: X.lots[d] = {"g": 180.0, "pur": 0.7, "reste": 2.0}
	V.reserve = 2; for d in Empire.DROGUES: Empire.melanger(V.drogue, d, 6000, 0.7)
	var C: Dictionary = Campagne.C; C.argent = 1240000.0; for f in ["w_sub", "bague", "montre_or", "collier", "montre", "diamant"]: if Campagne.OBJ.has(f): C.stock[f] = 6
	for k in Montres.M: C.stock[k] = 1
	V.nuits.rubis.a_moi = true
