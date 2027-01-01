class_name Jeu extends Node3D
## Chef d'orchestre : titre, partie, commandes, tirs, interactions, plan, pause, fin.
const F := "user://partie.dat"
const FR := "user://records.cfg"
var decor: Node3D
var monde: Monde
var sons := Sons.new()
var hud := Hud.new()
var menus: Menus
var s: Braquage
var S: Dictionary
var j: Joueur
var camT := Camera3D.new()
var etat := "titre"
var t := 0.0
var tirT := 0.0
var act = null
var tenu := 0.0
var _mains := 3   # le corps vu par ses propres yeux est fabriqué pendant le chargement, pas au premier geste
var relache := false
var scan := 0.0
var masqT := 0.0
var criT := 0.0
var gardT := 20.0
var finT := 0.0
var mitraille := 0
var aide_vue := {}
var robot := false
var rampe := Node3D.new()   # projecteurs de l’écran titre

var mode := ""              # "" et "banque" : la banque ; "titre", "planque", "casse" : les autres lieux
var garde0 := {}
var ouvre := ""             # poste de la planque ouvert
var vise0 := Transform3D()
var vise1 := Transform3D()
var viseT := 1.0
signal voyage(lieu: String, mode: String, x: Dictionary)

func _init(d: Node3D, m := "", g := {}) -> void: decor = d; mode = m; garde0 = g
func vers_titre() -> void:
	get_tree().paused = false
	if mode == "": titre()
	else: voyage.emit("planque", "titre", {})
func petit() -> bool: return Carte.lieu != "banque"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; add_to_group("partie")
	monde = MondeLieu.new(decor) if petit() else Monde.new(decor); add_child(monde); monde.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(sons)
	var c := CanvasLayer.new(); c.layer = 1; add_child(c); c.add_child(hud); hud.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(rampe); menus = Menus.new(self); menus.layer = 5; add_child(menus); filtre = Conso.Filtre.new(); add_child(filtre); add_child(camT); camT.fov = 46; camT.far = 200
	Reglages.change.connect(_regle); Reseau.jeu = self
	if Reseau.role == "invite" and mode in ["casse", "banque"]: etat = "attente"; hud.affiche = false; _projos_non(); Reseau.je_suis_la(Carte.lieu); return
	match mode:
		"titre": titre_planque(); return
		"planque": planque(garde0); return
		"casse": casse(garde0); return
	for q in [[-0.6, 6.2, 11.6, -0.4, 1.0, 15.2, 9.0, 34.0, Color(1, 0.86, 0.68)], [4.6, 5.0, 12.6, 1.6, 1.2, 15.4, 5.0, 30.0, Color(1, 0.62, 0.36)], [-5.6, 5.0, 12.4, -2.4, 1.2, 15.2, 4.0, 30.0, Color(0.5, 0.66, 1)]]:
		var l := SpotLight3D.new(); rampe.add_child(l); l.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); l.light_energy = q[6]; l.spot_angle = q[7]; l.light_color = q[8]; l.spot_range = 14; l.spot_attenuation = 0.7; l.shadow_enabled = true; l.light_volumetric_fog_energy = 3.0
	if mode == "banque": _projos(false); partie(garde0)
	else: titre()
func _projos_non() -> void: monde.lum_max = 1.0; monde.lum = 1.0; monde.expo = 1.0; camT.make_current()
func _projos(o: bool) -> void: rampe.visible = o
func _regle() -> void:
	Reglages.appliquer(decor.env, decor.soleil, get_viewport()); if j: j.fov = Reglages.v.fov

# ───── la planque, les petits braquages
func titre_planque() -> void:
	etat = "titre"; hud.affiche = false; t = 0; s = Repaire.new({"graine": 5}, get_world_3d().direct_space_state); S = s.S
	for q in [["marteau", "Construction_Male_02", "v1"], ["velours", "Construction_Female_01", "v3"], ["machiniste", "Male_Adult_02", "v4"], ["enclume", "Male_Adult_08", "v5"]]:
		if s.crew(q[0]).is_empty(): s._pose_(q[0], q[0], q[1], Carte.d.points[q[2]], "phone" if q[2] == "v4" else "idle")
	monde.brancher(s); camT.make_current(); camT.fov = 52; sons.musique("titre"); menus.titre()
func _armes_moi() -> Array: var L: Array = Campagne.C.get("prises", []).duplicate(); L.append(Campagne.C.poche); return L
func _chiffres(o: bool) -> void:   # tes armes telles que tu les as montées
	Donnees.mienne = {}; if o: for a in Campagne.C.armes: Donnees.mienne[a] = Campagne.arme(a)
func planque(x: Dictionary) -> void:
	s = Repaire.new({"diff": Reglages.v.diff, "ou": x.get("ou", "depart")}, get_world_3d().direct_space_state); S = s.S; _chiffres(true); _entrer([Campagne.C.poche])
	sons.musique("infiltration"); sons.brancher(s, j.cam)
	if x.has("bilan"): bureau("bilan", x.bilan)
	elif not Campagne.C.vu.has("accueil"): Campagne.C.vu.accueil = 1; Campagne.garder(); hud.carton = {"h": "Le QG", "n": "Un vrai repaire", "s": "Un coffre-fort, une réserve, un établi, et de la place pour une équipe", "t": 6.0}; _pixel_dit(6.5, "Il ne reste que toi, moi, un vieux P trente-huit et quelques billets."); _pixel_dit(13.0, "On recommence par des petites boutiques. Laverie, boulangerie, épicerie."); _pixel_dit(20.0, "Avec l’argent, on achète du matériel, des armes, une équipe. Et un jour, on retourne à la banque.")
func _pixel_dit(q: float, x: String) -> void: _apres(q, func(): sons.dire("Pixel", x); hud._evt("dit", {"who": "Pixel", "txt": x.replace("P trente-huit", "P38"), "t": 6.0}))
func casse(x: Dictionary) -> void:
	s = Casse.pour(x.lieu, x, get_world_3d().direct_space_state); S = s.S; _chiffres(true); _entrer(_armes_moi()); var L: Dictionary = s.L; hud.carton = {"h": "Le casse", "n": L.n, "s": L.s, "t": 4.5}; sons.jouer("sting"); sons.brancher(s, j.cam)
	if S.fait.is_empty() and Campagne.C.casses == 0: _apres(5.0, func(): if not (S.masque and x.arr == "client"): astuce("casse", {"client": "Regarde où sont la caisse, les caméras et la porte du fond. Puis garde H appuyé pour mettre le masque.", "derriere": "Garde E appuyé devant la porte de derrière pour la crocheter.", "force": "Crie avec F : ceux qui te voient se couchent."}[x.arr]))
## chez un ami : l’hôte a envoyé toute la partie, on s’y installe
func entrer_ami(e: Dictionary, id: String) -> void:
	for p in e.pls: if p.id == id: e.pl = p
	e.pl.conso = Campagne.C.conso; s = Casse.pour(e.opt.lieu, e.opt, get_world_3d().direct_space_state, e, true) if petit() else Braquage.new(e.opt, get_world_3d().direct_space_state, e, true); S = s.S; _chiffres(true); _entrer(_armes_moi()); sons.brancher(s, j.cam); sons.jouer("sting")
	if petit(): hud.carton = {"h": "Le casse", "n": s.L.n, "s": s.L.s, "t": 4.5}
	else: hud._evt("acte", S.act)
	if S.masque: S.pl.arme = true; j.prendre(j.sorties[0])
func _entrer(armes: Array) -> void:
	if not s.miroir: Reseau.brancher(s)
	j = Joueur.new(S.pl); j.sorties = armes; j.forme = Campagne.tal("force"); add_child(j); j.process_mode = Node.PROCESS_MODE_PAUSABLE; j.tiers = Reglages.v.get("tiers", false); hud.j = j; hud.affiche = true; hud.brancher(s); monde.brancher(s); s.evt.connect(_evt); j.bruit.connect(func(n): sons.jouer(n, null, -4.0)); j.pied.connect(_pied); etat = "jeu"; finT = 0; aide_vue = {}; menus.fermer(); capturer(true); j.cam.make_current()
## partir de la planque : le lieu, le plan et l'équipe choisis
func partir() -> void:
	if Reseau.role == "invite": hud._evt("info", {"txt": "C’est l’hôte de la partie qui choisit le coup et donne le départ", "cl": "aide"}); return
	if Campagne.manque() != "": hud._evt("info", {"txt": Campagne.manque(), "cl": "bad"}); sons.jouer("non"); return
	Campagne.partir(); var o := Campagne.options(); if o.badge: Empire.V().badges -= 1
	o.fuite = not robot and not Campagne.essai
	if o.lieu == "banque": o.court = Reglages.v.court; o.camp = true; oublier(); voyage.emit("banque", "banque", {"opt": o})
	else: voyage.emit(o.lieu, "casse", o)
## à plusieurs : l’hôte partage le butin, chacun rentre avec sa part
func _retour() -> void:
	if not s.miroir:
		var r: Dictionary = s.resultat(); if s is Casse: Postes.fin(s, r, Reseau.nom_de)
		if Reseau.role != "invite" and Rivaux.est(str(r.get("lieu", ""))): Rivaux.pille(r.lieu, r)
		_specialites(r); rentrer(Reseau.partager(r)); return
	var t0 := Time.get_ticks_msec(); while Reseau.bilan.is_empty() and Reseau.role == "invite" and Time.get_ticks_msec() - t0 < 45000: await get_tree().process_frame
	var b := Reseau.bilan; Reseau.bilan = {}; if b: rentrer(b)
	elif Reseau.role == "invite": voyage.emit("planque", "planque", {})
## ce que chacun a appris pendant le coup : tous ceux qui sont sortis, et celui qui conduisait
func _specialites(r: Dictionary) -> void:
	if not r.ok or not Campagne.LIEUX.has(r.get("lieu", "")) or not S.opt.has("tal"): return
	for p in s.joueurs(): Progression.perso("braquage", 20.0 + 10.0 * Campagne.LIEUX[r.lieu].rang, p); Empire.stat("butin", (r.cash + Casse._cote(r.objets)) / s.joueurs().size(), p)
	if S.opt.get("sor", "") == "voiture" and S.has("volant"): Progression.gain("fuite", s.joueur(S.volant), 1.0)
var suivi := 0.0
func _regarde(dt: float) -> void:   # arrêté : on regarde la suite par-dessus l’épaule d’un ami
	var L: Array = s.joueurs(); if L.is_empty(): return
	var p: Dictionary = L[0]; suivi = lerp_angle(suivi, p.yaw, minf(1, dt * 4)); var f := Vector3(sin(suivi), 0, cos(suivi)); var o := Vector3(p.x, p.y + 1.65, p.z); var c := o - f * 2.4 + Vector3(-f.z, 0, f.x) * 0.5 + Vector3.UP * 0.25; var m: Dictionary = s.mur(o, (c - o).normalized(), o.distance_to(c), 3); if not m.is_empty(): c = o.lerp(m.position, 0.85)
	if not camT.current: camT.make_current(); camT.fov = 70; camT.global_position = c
	camT.look_at_from_position(camT.global_position.lerp(c, minf(1, dt * 9)), o + f * 3.0)
func rentrer(res: Dictionary) -> void:
	if Reseau.role != "invite" and res.has("lieu"): Operation.braque(str(res.lieu), bool(res.get("ok", false)))
	if res.has("fuite") and res.ok: voyage.emit("ville", "ville", {"ou": res.lieu, "fuite": res}); return   # la police est là : la fuite se joue
	var b := Campagne.encaisser(res); b.defis = res.get("defis", []); b.t = res.get("t", 0.0); voyage.emit("planque", "planque", {"ou": "voiture", "bilan": b})

# ───── les postes de la planque : la caméra se pose devant, le menu s'ouvre à droite
const VUES := {"ordi": [-1.95, 1.42, -1.62, 0.00, -18.00], "affaires": [0.00, 2.00, -0.90, 0.00, 0.00], "blanchir": [0.00, 2.00, -0.90, 0.00, 0.00], "rue": [0.00, 2.00, -0.90, 0.00, 0.00], "atelier": [-12.20, 1.70, 1.90, 115.00, -6.00], "semis": [-12.20, 1.70, 1.90, 115.00, -6.00], "graines": [-12.20, 1.70, 1.90, 115.00, -6.00], "gamme": [-12.20, 1.70, 1.90, 115.00, -6.00], "tournee": [-17.20, 1.60, -0.50, 90.00, -4.00], "palier": [0.00, 2.00, -0.90, 0.00, 0.00], "direction": [0.00, 2.00, -0.90, 0.00, 0.00], "rdv": [-5.90, 1.60, 10.20, -90.00, -3.00], "reserve": [-17.20, 1.60, -0.50, 90.00, -4.00], "briefing": [0.00, 2.00, -0.90, 0.00, 0.00], "debrief": [0.00, 2.00, -0.90, 0.00, 0.00], "canape": [-5.20, 1.55, 8.90, 78.00, -14.00], "plan": [1.40, 1.78, -1.70, -90.00, 0.00], "equipe": [4.05, 1.78, -2.95, 0.00, 0.00], "pixel": [-5.75, 1.62, -3.85, 90.00, -6.00], "telephone": [-1.05, 1.42, 3.75, 180.00, -12.00], "argent": [0.75, 1.45, 9.35, 180.00, -5.00], "bijoux": [2.70, 1.45, 9.35, 180.00, -5.00], "etabli": [9.90, 1.62, -0.55, -90.00, -9.00], "armes": [12.00, 1.72, -2.75, 0.00, 0.00], "voiture": [10.90, 1.45, 4.60, 8.00, -7.00], "penderie": [-5.00, 1.62, 3.35, 180.00, -6.00], "bilan": [4.60, 1.80, 2.60, 62.00, -5.00]}
## ce qui traîne sur les tables du QG (plateau.gd) : on prépare soi-même, puis on prend
func _consommer(i: int) -> void:
	var q: Array = Plateau.AU_QG[i]; var N: Array = get_tree().get_nodes_in_group("plateau").filter(func(n): return n.k == q[0] and n.position.is_equal_approx(q[1])); if N and N[0].reste() == 0: s.info("Il n’y en a plus, reviens plus tard", "aide"); return
	if j.fg and (j.fg.fin as Callable).is_valid() or Tactile.ouvert(self): return   # une chose à la fois
	Conso.preparer(mains("qg"), q[0], 2.0, func(dose: float, soin: float, _r: float):
		if dose <= 0.0: return
		if N and is_instance_valid(N[0]): N[0].prendre()
		(func(): if is_instance_valid(self) and etat == "jeu": j.fait(Conso.P[q[0]][1], "", null, 0.0, func(): s.info(Conso.sur_place(q[0], dose, soin), "ok"))).call_deferred())
# ───── l'atelier du QG, à la main
func _ouvrer(d: String) -> void:
	var c := Atelier.cote("qg", d)
	match c[0]:
		"semis", "graines": bureau(c[0], "qg")
		"gamme": bureau("gamme", {"w": "qg", "k": c[1]})
		"voir", "fournir", "installer": bureau("semis" if d == "herbe" else "atelier", "qg")
		_: Atelier.faire(mains("qg"), "qg", c[0], c[1])
## ce qu'il faut au gros plan (atelier.gd) : pendant qu'il est ouvert, on ne marche plus ; après, on retrouve la page d'où l'on vient
func mains(_w: String) -> Dictionary:
	var page := [ouvre, menus.bureau.arg] if etat == "bureau" and ouvre in ["semis", "atelier"] else []
	return {"n": self, "sons": sons, "dire": func(t: String, c := ""): s.info(t, "ok" if c == "or" else c), "robot": false, "debut": func(_d: String):
		if etat == "jeu": vise0 = j.cam.global_transform; vise1 = vise0; camT.global_transform = vise0; camT.fov = j.cam.fov; camT.make_current()
		ouvre = "mains"; etat = "bureau"; S.ouvert = [ouvre]; menus.fermer(); hud.affiche = false; hud.queue_redraw(),
	"fin": func():
		if not is_inside_tree(): return
		if page: bureau(page[0], page[1])
		else: fermer_bureau()}
func bureau(k: String, x = null) -> void:
	if ":" in k: x = k.get_slice(":", 1); k = k.get_slice(":", 0)
	if k.begins_with("at_"): _ouvrer(k.trim_prefix("at_")); return
	if k.begins_with("conso_"): _consommer(int(k.get_slice("_", 1))); return
	if k == "adjoint": bureau("ordi", "adjoint"); return
	if k == "ville": voyage.emit("ville", "ville", {"ou": "planque"}); return
	if k == "plan" and Operation.id() == "b_" + str(Campagne.C.cible): Operation.noter("plan")
	if k == "sortie" or k == "plan" and Reseau.role == "invite": partir(); return
	if ouvre == "": vise0 = j.cam.global_transform; camT.global_transform = vise0; camT.fov = j.cam.fov; viseT = 0.0
	else: vise0 = camT.global_transform; viseT = 0.0
	ouvre = k; etat = "bureau"; capturer(false); hud.affiche = false; hud.queue_redraw(); S.ouvert = [k]; if VUES.has(k): var q: Array = VUES[k]; vise1 = Transform3D(Basis.from_euler(Vector3(deg_to_rad(q[4]), deg_to_rad(q[3]), 0)), Vector3(q[0], q[1], q[2])); camT.make_current()
	if k != "bilan" and not Campagne.C.vu.has(k): Campagne.C.vu[k] = 1; Campagne.garder()
	sons.jouer({"pixel": "radio", "telephone": "radio", "argent": "coffre", "bijoux": "coffre", "armes": "meca", "etabli": "meca", "penderie": "zip"}.get(k, "clic"), null, -4); menus.bureau.ouvrir(k, x)
## la soirée : le briefing quand un ami arrive, le débrief avant de fermer
func finir_soiree() -> void: Reseau.montrer("debrief", Empire.debrief())
func fermer_soiree() -> void: Empire.V().soiree = {}; Campagne.garder(); fermer_bureau(); Reseau.fermer(); vers_titre()
func fermer_bureau() -> void:
	ouvre = ""; menus.bureau.id = ""; S.ouvert = []; etat = "jeu"; menus.fermer(); hud.affiche = true; capturer(true); j.cam.make_current(); if s is Repaire: s.equipe(); monde.renouer()

# ───── écran titre : la Troupe devant le grand rideau
func titre() -> void:
	etat = "titre"; get_tree().paused = false; _vider(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.affiche = false; t = 0
	s = Braquage.new({"graine": 5}, get_world_3d().direct_space_state); S = s.S; S.masque = true; S.occulte = true; S.act = 2; S.ot.clear(); S.drills.clear()
	var P := [[-0.62, 15.5], [0.72, 15.2], [-1.72, 14.7], [1.85, 14.5], [-2.85, 15.4], [2.95, 15.3], [-3.9, 14.6], [4.1, 14.8]]
	for i in 8: var q: Dictionary = S.crew[[3, 7, 0, 1, 6, 5, 2, 4][i]]; q.x = P[i][0]; q.z = P[i][1]; q.y = 0.0; q.yaw = PI - P[i][0] * 0.06; q.an = "idle"
	monde.brancher(s); rampe.visible = true; monde.lum_max = 0.10; monde.lum = 0.10; S.courant = 1.0; monde.expo = 1.15; camT.make_current(); sons.musique("titre"); menus.titre()
func _vider() -> void:
	sons.debrancher(); hud.s = null; hud.queue_redraw(); act = null; tenu = 0
	if j: j.queue_free(); j = null

func partie(garde := {}) -> void:
	_vider(); rampe.visible = false; monde.lum_max = 1.0; monde.lum = 1.0; monde.expo = 1.0; var opt: Dictionary = garde.S.opt if garde.has("S") else garde.get("opt", {"diff": Reglages.v.diff, "court": Reglages.v.court, "guide": not FileAccess.file_exists(FR)}); if not garde.has("S"): garde = {}
	for k in Carte.portes.keys(): Carte.porte(k, true)
	if not opt.has("look"): opt.look = Tenues.defaut()
	_chiffres(opt.get("camp", false)); s = Braquage.new(opt, get_world_3d().direct_space_state, garde.S if garde else {}); S = s.S; j = Joueur.new(S.pl)
	j.sorties = garde.sorties if garde else (_armes_moi() if opt.get("camp", false) else [Reglages.v.arme1, Reglages.v.arme2, "xd"]); j.forme = Campagne.tal("force") if opt.get("camp", false) else 0; add_child(j); j.process_mode = Node.PROCESS_MODE_PAUSABLE
	if garde: j.mun = garde.mun; j.prendre(garde.arme)
	hud.j = j; hud.affiche = true; hud.brancher(s); monde.brancher(s); sons.brancher(s, j.cam); Reseau.brancher(s); s.evt.connect(_evt); j.bruit.connect(func(n): sons.jouer(n, null, -4.0)); j.pied.connect(_pied); etat = "jeu"; gardT = 25; finT = 0; aide_vue = {}
	menus.fermer(); capturer(true); j.cam.make_current()
	if garde: return
	if Campagne.essai or robot or Reseau.a_plusieurs(): _lever(); return
	etat = "intro"; hud.affiche = false; hud.queue_redraw(); sons.jouer("sting"); var o := Ouverture.new(self); o.finie.connect(_lever); add_child(o)
func _lever() -> void:   # le rideau se lève : le joueur prend la main
	etat = "jeu"; hud.affiche = true; j.cam.make_current(); hud._evt("acte", 1); sons.jouer("sting"); _apres(2.2, func(): if S.act == 1: s.dit("Le Ténor", "Tout le monde est en place. Le poste de sécurité d’abord, à l’est du hall. On marche, on sourit.", 6))
## la banque jouée pour la première fois : quelques conseils au bon moment
const GUIDE := [["Z Q S D pour marcher, Maj pour courir, la souris pour regarder. Les losanges dorés montrent où aller.", "t8"], ["E : agir. Reste appuyé devant une porte ou un objet jusqu’à ce que la barre soit pleine.", "t20"], ["Le poste de sécurité est à vous. Fais encore un tour, puis garde H appuyé : toute l’équipe met le masque.", "poste"],
	["F : crier. Tout le monde se couche. Un regard et une voix ferme évitent bien des coups de feu.", "masque"], ["Tab : le plan. Donne un travail à chacun : percer, garder les otages, tenir les fenêtres.", "acte3"], ["Les perceuses travaillent seules, mais elles chauffent. Va voir celles qui clignotent.", "perce"], ["Prends les sacs avec E, lance-les avec G et pose-les au quai. Chaque sac compte.", "porte"], ["C’est l’heure. Suis le losange doré jusqu’à la sortie et ne te retourne pas.", "acte5"]]
var guideT := 0.0
var gele := false           # on attend que tout le monde soit arrivé
func _guide() -> void:
	if not S.opt.get("guide", false): return
	for q in GUIDE:
		if aide_vue.has(q[1]): continue
		if {"t8": S.t > 8, "t20": S.t > 20, "poste": S.act == 1 and bool(S.poste) and S.t > 26, "masque": S.masque and S.act >= 2, "acte3": S.act >= 3, "perce": S.act >= 3 and S.drills.size() > 1, "porte": S.porte >= 1, "acte5": S.act >= 5}[q[1]]: guideT = 1.0 if robot else 9.0; aide_vue[q[1]] = 1; hud.conseil = {"txt": q[0], "l": 9.0}; return   # un conseil à la fois
func _apres(x: float, f: Callable) -> void: var q := s; get_tree().create_timer(x, false).timeout.connect(func(): if s == q: f.call())
func capturer(o: bool) -> void:
	if not robot: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if o else Input.MOUSE_MODE_VISIBLE

# ───── sauvegarde (toutes les 25 s)
func garder() -> void:
	if robot or Reseau.actif() or petit() or not s or not j or S.fin != null or S.dlg != null: return
	var f := FileAccess.open(F, FileAccess.WRITE); if f: f.store_var({"v": 1, "S": S, "mun": j.mun, "arme": j.arme, "sorties": j.sorties})
func gardee() -> Dictionary:
	if not FileAccess.file_exists(F): return {}
	var f := FileAccess.open(F, FileAccess.READ); var d = f.get_var() if f else null
	return d if d is Dictionary and d.get("v", 0) == 1 else {}
func oublier() -> void: if FileAccess.file_exists(F): DirAccess.remove_absolute(F)
func record() -> Dictionary:
	var c := ConfigFile.new(); c.load(FR); var k: String = S.opt.get("diff", "normal") + ("_court" if S.opt.get("court", false) else ""); var b: float = c.get_value("r", k, 0.0); var n: bool = S.fin.m > b
	if n and not robot: c.set_value("r", k, S.fin.m)
	var fins: Array = c.get_value("r", "fins", []); fins = fins.filter(func(x): return Donnees.FINS.has(x)); if Donnees.FINS.has(S.fin.f) and not S.fin.f in fins: fins.append(S.fin.f)
	if not robot: c.set_value("r", "fins", fins); c.save(FR)
	return {"bat": n and b > 0, "avant": b, "fins": fins.size()}

func _evt(n: String, d: Variant) -> void:
	match n:
		"bureau": bureau(d)
		"dlg": if d != null and etat == "plan": plan(false)
		"acte": garder()
		"masque": S.pl.arme = true; j.prendre(j.sorties[0]); astuce("combat", "Clic gauche : tirer  ·  Clic droit : viser  ·  1 2 3 : armes  ·  F : crier")
		"ko": if d == S.pl.id: j.vise = false; tenu = 0
		"non": sons.jouer("non")
		"siege":
			if petit() and S.talk: astuce("nego", "Tant que tu tiens des otages, la police attend. T : parler à la capitaine. E sur un otage attaché : l’emmener devant toi.")
			if not petit(): astuce("tel", "T pour répondre à Varga ou l’appeler. Une bonne réponse peut acheter deux minutes.")
		"porte": if not petit(): astuce("sacs", "Prends des sacs avec E, lance-les avec G, et dépose-les au quai.")
		"panne": astuce("panne", "Une perceuse bloquée ne repart pas seule. Va la débloquer avec E." if petit() else "Une perceuse en panne ne repart pas seule. Va la réparer, ou laisse Marteau et Enclume s’en charger.")
		"fin": finT = 0.01; if not petit(): oublier()
		"coffre_l": astuce("sac", "Reste appuyé sur E et balaie du regard : tu ramasses tout ce qui passe.")
func astuce(k: String, x: String) -> void:
	if aide_vue.has(k): return
	aide_vue[k] = 1; _apres(1.5, func(): hud._evt("info", {"txt": x, "cl": "aide"}))
func _pied(court: bool) -> void:
	sons.jouer("pas_beton" if S.pl.y < -1 else "pas_marbre", null, (5 if court else 0) - (8 if S.pl.crouch else 0))

# ───── commandes
func _unhandled_input(e: InputEvent) -> void:
	if etat == "jeu" and e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: j.regarder(e.relative)
	if e is InputEventKey and not e.echo and e.pressed: _touche(Touches.de(e))
	elif e is InputEventMouseButton and e.pressed and Touches.de(e): _touche(Touches.de(e))
	elif e is InputEventMouseButton and e.pressed and etat == "jeu":
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: capturer(true)
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP: _roue(-1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _roue(1)
		elif e.button_index == MOUSE_BUTTON_LEFT: _gachette()
	elif e is InputEventJoypadButton and e.pressed:
		var b: int = e.button_index
		if S and S.dlg != null and etat == "jeu":
			var k: int = {JOY_BUTTON_DPAD_UP: 0, JOY_BUTTON_DPAD_RIGHT: 1, JOY_BUTTON_DPAD_DOWN: 2, JOY_BUTTON_DPAD_LEFT: 3}.get(b, -1); if k >= 0: _choix(k)
			return
		var k: int = {JOY_BUTTON_START: KEY_ESCAPE, JOY_BUTTON_BACK: KEY_TAB, JOY_BUTTON_B: KEY_C, JOY_BUTTON_X: KEY_R, JOY_BUTTON_LEFT_SHOULDER: KEY_F, JOY_BUTTON_RIGHT_SHOULDER: KEY_G, JOY_BUTTON_DPAD_UP: KEY_T, JOY_BUTTON_DPAD_DOWN: KEY_H, JOY_BUTTON_RIGHT_STICK: KEY_V}.get(b, 0)
		if k: _touche(k)
		elif b == JOY_BUTTON_Y and etat == "jeu": _roue(1)
func _roue(d: int) -> void: if S.dlg == null and S.pl.arme: _arme(posmod(j.sorties.find(j.arme) + d, j.sorties.size()))
func _arme(i: int) -> void:
	if s is Repaire: return
	if i >= j.sorties.size() or S.pl.down > 0: return
	if not S.masque and S.pl.arme and j.sorties[i] == j.arme: S.pl.arme = false; return
	S.pl.arme = true
	if j.arme != j.sorties[i]: j.prendre(j.sorties[i]); sons.jouer("meca")
## le clavier de la grande porte : quatre chiffres, retour pour effacer, Échap pour lâcher
func _clavier(k: int) -> void:
	if k in [KEY_ESCAPE, KEY_E]: hud.clav = null; relache = true; return
	if k == KEY_BACKSPACE: hud.clav = str(hud.clav).left(-1); sons.jouer("clic"); return
	var c := k - KEY_0 if k >= KEY_0 and k <= KEY_9 else (k - KEY_KP_0 if k >= KEY_KP_0 and k <= KEY_KP_9 else -1); if c < 0: return
	hud.clav = str(hud.clav) + str(c); sons.jouer("clic"); if str(hud.clav).length() < 4: return
	Reseau.agir(s, "faire", ["essai:" + str(hud.clav)]); hud.clav = null; relache = true
func _choix(i: int) -> void: if S.dlg != null and i < S.dlg.o.size(): Reseau.agir(s, "choisir", [i]); sons.jouer("clic"); sons.voix.stop(); relache = true
func _touche(k: int) -> void:
	if k == KEY_F11: Reglages.v.plein = not Reglages.v.plein; Reglages.garder(); menus.fenetre(); return
	if etat == "pause" and k == KEY_ESCAPE: pause(false); return
	if etat == "plan" and k in [KEY_ESCAPE, KEY_TAB]: plan(false); return
	if etat == "bureau":
		if k == KEY_ESCAPE or k == KEY_TAB and ouvre == "plan":
			if menus.ou == "ville": menus.bureau.ouvrir("plan")
			else: fermer_bureau()
		return
	if etat != "jeu" or S.fin != null: return
	if hud.clav != null: _clavier(k); return
	if S.dlg != null and k >= KEY_1 and k <= KEY_4: _choix(k - KEY_1); return
	if S.dlg != null and k >= KEY_KP_1 and k <= KEY_KP_4: _choix(k - KEY_KP_1); return
	match k:
		KEY_ESCAPE: pause(true)
		KEY_TAB:
			if s is Repaire: bureau("plan")
			elif S.dlg == null and not petit(): plan(true)
		KEY_1: _arme(0)
		KEY_2: _arme(1)
		KEY_3: _arme(2)
		KEY_C: S.pl.crouch = not S.pl.crouch
		KEY_V: j.tiers = not j.tiers; Reglages.v.tiers = j.tiers
		KEY_R: if j.recharger(): sons.jouer("meca"); _rechargee(j.arme)
		KEY_F: if S.masque and criT <= 0 and _libre() and S.pl.down <= 0: criT = 1.6; var n = Reseau.agir(s, "crier"); sons.crier("moi", Sons.V.moi); if not s.miroir: Reseau.aux_autres("voix", {"x": S.pl.x, "y": S.pl.y + 1.6, "z": S.pl.z}, 0); if n: hud._evt("info", {"txt": obeissent(n), "cl": ""})
		KEY_G: if S.pl.sac > 0: Reseau.agir(s, "lacher", [j.lacet, 3.6])
		KEY_T: if not s is Repaire: Reseau.agir(s, "appeler")
		KEY_X: if S.masque and s.has_method("fumiger") and (s is Casse or S.opt.get("camp", false)) and S.pl.down <= 0: sons.jouer("sac" if Reseau.agir(s, "fumiger", [j.lacet]) or s.miroir and S.pl.conso.get("fumigene", 0) > 0 else "non")
		KEY_B: if s is Casse: sons.jouer("panne" if Reseau.agir(s, "brouiller") or s.miroir and S.pl.conso.get("brouilleur", 0) > 0 else "non")
func obeissent(n: int) -> String: return "%d personne%s à terre" % [n, "s" if n > 1 else ""] if petit() else "%d otage%s obéi%s" % [n, "s" if n > 1 else "", "ssent" if n > 1 else "t"]
func _libre() -> bool: return S.dlg == null or Reseau.a_plusieurs()   # à plusieurs, une question n’arrête personne
func _rechargee(a: String) -> void:
	var r: float = Donnees.arme(a).rel; _apres(r * 0.45, func(): sons.jouer("meca")); _apres(r * 0.92, func(): if j.arme == a and j.recharge > 0: j.finir_recharge(); sons.jouer("meca"))
func pause(o: bool) -> void:
	etat = "pause" if o else "jeu"; get_tree().paused = o and not Reseau.actif(); capturer(not o); hud.affiche = not o; hud.queue_redraw()
	if o: garder(); menus.pause()
	else: menus.fermer()
func plan(o: bool) -> void:
	etat = "plan" if o else "jeu"; capturer(not o); hud.affiche = not o; hud.queue_redraw(); sons.jouer("radio")
	if o: menus.plan(s)
	else: menus.fermer()
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT and etat == "jeu" and s and S.fin == null and not robot: pause(true)

# ───── tir
func _peut() -> bool: return etat == "jeu" and _libre() and S.fin == null and S.pl.down <= 0 and S.pl.sac <= 0 and j.bloc <= 0
func _gachette() -> void:
	if not _peut(): return
	if not S.pl.arme: return
	if j.mun[j.arme][0] <= 0 and j.recharge <= 0 and tirT <= 0:
		sons.jouer("vide"); tirT = 0.25
		if j.recharger(): _rechargee(j.arme)
	elif not Donnees.arme(j.arme).auto: _feu()
func _feu() -> void:
	var a: Dictionary = Donnees.arme(j.arme); if tirT > 0 or j.recharge > 0 or j.pret > 0.15 or j.mun[j.arme][0] <= 0: return
	tirT = 60.0 / a.rpm; j.mun[j.arme][0] -= int(not Triche.balles); j.jouer("fire", 0.0); mitraille += 1; var b := j.cam.global_basis; var o := j.cam.global_position; var m := j.bout()
	if j.tiers: o += -b.z * 1.6
	var e: float = a.spr * Conso.calme() * (0.12 if j.vise and a.pel == 1 else (0.75 if j.vise else 1.0)) * (1 + S.pl.mv * 0.14 + j.kick * 0.18) * (0.75 if S.pl.crouch else 1.0); var touche := ""; var pts := []; var tch := []
	for i in int(a.pel):
		var an := randf() * TAU; var r := sqrt(randf()) * e; var d := (-b.z + b.x * cos(an) * r + b.y * sin(an) * r).normalized(); var q := s.tirer(o, d, a.dmg); var p: Vector3 = o + d * float(q.t)
		if i < 4: monde.trace(m, p); pts.append(p)
		if q.qui != null:
			tch.append([q.typ, q.qui.id, a.dmg, q.tete, q.part]); monde.blessure(q.typ, q.qui, q.part, p, d)
			touche = "tete" if q.tete else (touche if touche else "corps"); monde.bouffee(p, 3, 0.16, 0.3, 0.4); monde.etincelles(p, 2, 1.2)
		elif not q.mur.is_empty(): monde.impact(p, q.mur.normal); if i < 2: sons.jouer("impact", p)
	if touche: hud.touche_ = 1.0; hud.touche_k = touche; sons.jouer("touche", null, 3 if touche == "tete" else 0)
	monde.eclat(m, 7.0, -b.z); sons.jouer("tir_" + j.arme); if randf() < 0.5: sons.jouer("douille")
	j.kick = minf(j.kick + (1.0 if a.pel == 1 else 2.4), 3.4); j.pitch = clampf(j.pitch + a.rec * (0.6 if j.vise else 1.0), -1.45, 1.45); j.lacet += randf_range(-0.4, 0.4) * a.rec
	Reseau.coup(j.arme, pts, tch, a.bruit <= 0)
	if s.miroir: return
	if a.bruit > 0: s.bruit()
	else: s.feutre()

# ───── ce qu'on peut faire ici
func _actions() -> void:
	var L := s.actions(); var o := j.cam.global_position; var av := -j.cam.global_basis.z; var b = null; var bs := 1e9
	if not petit() and S.masque and S.pl.sac <= 0: for q in [[2.9, 0, 11.6], [15.5, -5, -18.5]]:
		var d := Vector2(q[0] - S.pl.x, q[2] - S.pl.z).length()
		if d < 1.9 and absf(S.pl.y - q[1]) < 1.5 and j.mun[j.arme][1] < Donnees.arme(j.arme).res: L.append({"id": "mun", "txt": "Prendre des munitions", "dur": 1.5, "x": q[0], "y": q[1] + 0.6, "z": q[2], "d": d})
	for q in L:
		var v := Vector3(q.x, q.y, q.z) - o; var c := av.dot(v.normalized()); var n: float = q.d * 0.4 + (1 - c) * 9.0 if petit() else q.d + (1 - c) * 2.2; if c < 0.2 and q.d > 1.0: continue
		if act != null and q.id == act.id: n -= 0.3
		if q.id.begins_with("cle:") and c > 0.8: n -= 1.2   # la clé passe avant ce qui traîne à côté
		if n < bs: bs = n; b = q
	if b == null or act == null or b.id != act.id: tenu = 0
	act = b
func _interagir(dt: float) -> void:
	var e := Touches.tient(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_A) or robot and Input.is_action_pressed("ui_accept")
	if not e: relache = false
	if s.masquable() and (Touches.tient(KEY_H) or Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN)):
		masqT += dt; hud.act = {"txt": "Mettre le masque et lancer le braquage" if petit() else "Mettre les masques et lancer le braquage", "k": "H"}; hud.tenu = minf(1, masqT / 0.9)
		if masqT > 0.9: masqT = 0; Reseau.agir(s, "masquer", [false])
		return
	masqT = 0
	if act != null and e and not relache and _libre() and S.pl.down <= 0:
		if tenu == 0 and act.dur > 1: sons.jouer("meca", null, -4)
		var ge := Gestes.casse(act.id, act.txt, act.dur); var but = Vector3(act.x, act.y + (1.0 if act.id == "vider" else 0.0), act.z) if ge[1] in ["prend", "ramasse"] and act.id.get_slice(":", 0) in ["prendre", "vider", "sac", "ram"] else null
		if ge[0]: j.tient(ge[0])
		elif ge[1] and (j.fg.is_empty() or j.fg.k != ge[1] or j.fg.t > float(Gestes.QUAND.get(ge[1], 0.4)) + 0.22): j.fait(ge[1], ge[2], but, 0.14)   # la main part dès qu'on appuie
		tenu += dt / maxf(0.05, act.dur); if not ge[0] and not ge[1]: j.bloc = minf(1, j.bloc + dt * 7)
		if tenu >= 1:
			tenu = 0; relache = true; if ge[0] and ge[1]: j.fait(ge[1], ge[2], but, 0.14)
			if act.id == "mun": for a in j.sorties: j.mun[a][1] = Donnees.arme(a).res; sons.jouer("meca")
			elif act.id == "clavier": hud.clav = ""
			else: Reseau.agir(s, "faire", [act.id])
			if act != null and act.get("raf", false): relache = false   # ramassage en continu
			act = null; scan = 0
	else: tenu = maxf(0, tenu - dt * 3); j.bloc = maxf(0, j.bloc - dt * 7)
	hud.act = act; hud.tenu = tenu
func _reperes() -> void:
	var R := []; var p: Dictionary = S.pl; var O := Hud.OR; var V := Hud.ROUGE; var I := Color("cfe0f2")
	var a := func(q, n: String, c: Color, h := 1.4): var y := float(q[1]) + h; R.append({"x": float(q[0]), "y": y, "z": float(q[2]), "t": n, "c": c, "d": Vector3(q[0] - p.x, q[1] - p.y, q[2] - p.z).length()})
	if petit(): for q in s.reperes(): a.call(q[0], q[1], {"or": O, "rouge": V, "clair": I}[q[2]], q[3])
	if petit(): hud.reperes = R; return
	var P := Donnees.POINTS
	match int(S.act):
		1:
			if not S.poste: a.call(P.poste, "Poste de sécurité", O)
			else:
				if not S.fait.has("brouil"): a.call(P.elec, "Brouilleur", I)
				if not S.badge: a.call(P.badge, "Badge", I)
				if S.drills.size() < 4: a.call(P.volet, "4e perceuse", I)
		2:
			for o in S.ot: if o.t == "v" and not o.att and not o.st in ["parti", "mort"]: a.call([o.x, o.y, o.z], "Vigile", V, 2.0)
			if not S.lignes: a.call(P.poste, "Couper les lignes", O)
			if not S.occulte: a.call(P.occulte, "Façade", I)
			if not S.eau: a.call(P.eau, "Eau", I)
		3, 4:
			if S.porte < 1: a.call(P.porteC, "Porte blindée", O)
			if S.vOn > 0: for k in S.barr: if S.barr[k] > 0 and S.barr[k] < 60: a.call(Donnees.BARR[k], "Barricade %d %%" % S.barr[k], V)
		5: if S.exit != "": var e: Dictionary = Donnees.EXITS[S.exit]; a.call([e.x, e.y, e.z], e.n, O)
	if p.sac > 0: a.call([11.5, -5, -14], "Quai", O)
	for d in S.drills: if d.st in ["panne", "casse"]: a.call([d.x, d.y, d.z], "En panne", V)
	for c in S.crew: if c.st == "down": a.call([c.x, c.y, c.z], c.n + " à terre", V)
	if S.sonneOn > 0: a.call(P.tel, "Téléphone", O)
	hud.reperes = R

var filtre: Conso.Filtre
func _process(dt: float) -> void:
	if not get_tree().paused and etat == "jeu": Conso.temps(dt)
	if filtre: filtre.montrer(dt if not get_tree().paused else 0.0)
	dt = minf(dt, 0.06); t += dt
	if etat == "attente" or gele: return
	if etat == "intro": j.image(dt, 0.0); if not camT.current: camT.make_current()
	if etat == "intro": monde.pas(dt, camT, {}); return
	if etat == "titre" and petit():
		var x := sin(t * 0.07); camT.look_at_from_position(Vector3(1.6 + x * 1.1, 1.62 + 0.06 * sin(t * 0.11), 3.9), Vector3(0.9 + x * 0.5, 1.45, -5.5)); s.pas(dt); monde.pas(dt, camT, {}); return
	if etat == "bureau":
		viseT = minf(1, viseT + dt * 1.9); var e := smoothstep(0, 1, viseT); camT.global_transform = vise0.interpolate_with(vise1, e); camT.fov = lerpf(camT.fov, 56.0, minf(1, dt * 4)); s.t_(dt); S.pl.k = j.arme; monde.pas(dt, camT, {}); return
	if etat == "titre":
		var x := sin(t * 0.09) * 1.5; camT.look_at_from_position(Vector3(x + 1.0, 1.35 + 0.12 * sin(t * 0.13), 11.2), Vector3(1.35, 1.52, 16)); monde.pas(dt, camT, {}); return
	if etat == "fin" or not s or not j: 
		if s and etat == "fin": monde.pas(dt, j.cam, {})
		return
	if get_tree().paused: return
	var lent := 0.1 if (etat == "plan" or S.dlg != null) and not Reseau.a_plusieurs() else 1.0; S.pl.k = j.arme; var g := dt * lent; S.pl.yaw = j.lacet
	if s.miroir: Reseau.suivre(dt)
	else: s.pas(g if etat == "plan" and S.dlg == null else dt)
	j.vise = _peut() and S.pl.arme and j.recharge <= 0 and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4)
	if etat == "jeu" and not robot:
		var v := Vector2.ZERO; for q in [[KEY_W, 0, 1], [KEY_S, 0, -1], [KEY_D, 1, 0], [KEY_A, -1, 0], [KEY_UP, 0, 1], [KEY_DOWN, 0, -1], [KEY_RIGHT, 1, 0], [KEY_LEFT, -1, 0]]: if Touches.tient(q[0]): v += Vector2(q[1], q[2])
		var m := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if m.length() > 0.2: v += m
		var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if r.length() > 0.14: j.regarder(r * r.length() * dt * 1300)
		j.bouge = v
		if S.fin == null: j.court_ = Touches.tient(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	elif etat != "jeu": j.bouge = Vector2.ZERO
	if S.fin != null: j.bouge = Vector2.ZERO
	tirT = maxf(0, tirT - dt); criT = maxf(0, criT - dt)
	if etat == "jeu" and _peut() and S.pl.arme:
		var gj := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.4
		if (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED) or gj:
			if Donnees.arme(j.arme).auto: _feu() if j.mun[j.arme][0] > 0 else _gachette()
			elif gj and mitraille == 0: _gachette()
		else: mitraille = 0
	j.bouger(dt, lent); j.image(dt, monde.secousse); scan -= dt
	if scan <= 0 and S.fin == null: scan = 0.05 if petit() else 0.1; _actions(); _reperes()
	if etat == "jeu" and S.fin == null: _interagir(dt)
	else: hud.act = null
	var moi := {}
	if S.pl.get("pris", false) and S.fin == null: _regarde(dt)
	elif j.tiers:
		moi = {"x": S.pl.x, "y": S.pl.y, "z": S.pl.z, "yaw": S.pl.yaw, "mv": S.pl.mv, "an": "lie" if S.pl.down > 0 else ("work" if j.bloc > 0.3 else ("crouch" if S.pl.crouch and S.pl.mv < 0.3 else ("aim" if j.vise or tirT > 0 else "idle"))), "arme": j.arme if S.pl.arme and S.pl.sac <= 0 else "", "k": j.arme, "masque": S.masque, "port": 1 if S.pl.sac > 0 else 0, "pit": j.pitch}
	elif not camT.current and (j.fg and S.pl.sac <= 0 or _mains > 0):
		_mains = maxi(0, _mains - 1)
		moi = {"x": S.pl.x - sin(j.lacet) * 0.10, "y": S.pl.y + 0.02, "z": S.pl.z - cos(j.lacet) * 0.10, "yaw": j.lacet, "mv": S.pl.mv, "an": "crouch" if S.pl.crouch and S.pl.mv < 0.3 else "idle", "arme": "", "k": j.arme, "masque": false, "port": 0, "pit": 0.0, "yeux": true}
	if j.fg and j.fg.k == "fume" and Gestes.souffle("fume", j.fg.t) and randf() < dt * 14.0: monde.bouffee(j.cam.global_position + Vector3(sin(j.lacet), -0.12, cos(j.lacet)) * 0.25, 1, 0.05, 0.4, 0.3)
	if moi and j.fg: moi.fait = {"k": j.fg.k, "t": j.fg.t, "w": j.fg.w, "ce": j.fg.ce, "but": j.fg.but}
	monde.pas(dt, camT if camT.current else j.cam, moi); gardT -= dt; guideT -= dt; if not petit() and guideT <= 0: guideT = 0.5; _guide()
	if gardT <= 0: gardT = 25; garder()
	if S.fin != null:
		finT += dt; hud.queue_redraw()
		if finT > 2.6 and etat == "jeu":
			etat = "fin"
			if Reseau.a_plusieurs(): _retour()
			elif petit(): rentrer(s.resultat())
			else: capturer(false); menus.fin(S, record())
