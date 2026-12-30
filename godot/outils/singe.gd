extends Node
## Le joueur fou : il joue au vrai jeu avec de vraies touches et de vrais clics, au hasard, partout, et note tout ce qui cloche.
## --singe [--graine=3] [--min=6] [--depuis=titre|ville|qg|casse:tabac] : chaque ligne dit ce qu'il fait ; « DÉFAUT » : quelque chose d'anormal.
const TOUCHES := [KEY_1, KEY_2, KEY_3, KEY_R, KEY_X, KEY_C, KEY_V, KEY_B, KEY_T, KEY_M, KEY_J, KEY_H, KEY_G, KEY_K, KEY_F, KEY_SPACE, KEY_Q, KEY_N, KEY_TAB, KEY_4, KEY_ESCAPE, KEY_Z, KEY_I, KEY_P, KEY_L]
var main: Node; var g := RandomNumberGenerator.new(); var t := 0.0; var fin := 360.0; var t0 := 0; var bas := {}; var att := 0.0; var but := ""; var tb := 0.0; var clics := 0; var noir := 0.0; var bloque := 0.0
var vus := {}; var defauts := {}; var pages := {}; var actes := {}; var dern := ""; var lent := {}; var _us := 0; var scene_ := ""; var depuis := 0.0; var sauts := 0; var portes: Array = []; var ip := 0
func _init(m: Node) -> void: main = m; process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = -50
static func opt(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.get_slice("=", 1)
	return d
func _ready() -> void:
	g.seed = int(opt("graine", "1")); seed(g.seed); fin = float(opt("min", "6")) * 60.0; t0 = Time.get_ticks_msec(); var d := opt("depuis", "titre")
	for i in 3: await get_tree().process_frame
	if opt("reseau", ""): await _reseau(); return
	if d == "titre": return
	Campagne.C = Campagne.neuve(); Campagne.C.argent = 900000.0; Campagne.C.xp = 9000.0; Reglages.v.pseudo = "Singe"; Empire.V()["planque"] = true
	while main.occupe: await get_tree().process_frame
	if d == "ville": main.aller("ville", "ville", {"ou": "planque"})
	elif d == "qg": main.aller("planque", "planque", {})
	elif d.begins_with("casse:"): Campagne.C.cible = d.get_slice(":", 1); var oo := Campagne.options(); Campagne.partir(); var bq: bool = oo.lieu == "banque"; oo.merge({"court": true, "camp": true} if bq else {}, true); main.aller(oo.lieu, "banque" if bq else "casse", {"opt": oo} if bq else oo)
func dit(x: String) -> void: print("SINGE %5.1f  %s" % [t, x])
func defaut(k: String, x: String) -> void:
	defauts[k] = defauts.get(k, 0) + 1; if defauts[k] <= 3: print("DÉFAUT %5.1f  %s : %s   (après : %s)" % [t, k, x, dern])
func touche(k: int, b: bool) -> void:
	if b == bas.has(k): return
	if b: bas[k] = true
	else: bas.erase(k)
	var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.pressed = b; Input.parse_input_event(e)
func lacher() -> void: for k in bas.keys(): touche(k, false)
var _tapes: Array = []
func tape(k: int, d := 0.12) -> void: touche(k, true); _tapes.append([k, t + d])
## --reseau=hote|invite : deux (ou trois) joueurs fous dans la même partie
var coupe := 0.0; var pret := opt("reseau", "") == ""; const INTERDITS := ["quitter", "titre", "fermer la partie", "finir la soirée"]
func _reseau() -> void:
	var h := opt("reseau", "") == "hote"; Reglages.v.pseudo = "Fou" + opt("graine", "1"); while main.occupe: await get_tree().process_frame
	if h:
		Reglages.v.internet = false; if not Reseau.ouvrir("solo"): defaut("réseau", "partie pas ouverte"); return
		Campagne.C.argent = 900000.0; Campagne.C.xp = 9000.0; Empire.V()["planque"] = true; main.aller("planque", "planque", {}); pret = true
	else:
		for i in 240: await get_tree().process_frame
		Reseau.chercher(true); for i in 600: await get_tree().process_frame; if Reseau.parties: break
		Reseau.rejoindre("127.0.0.1"); pret = true
func _lien(dt: float) -> void:
	if t < 60.0 or opt("reseau", "") == "": return
	coupe = coupe + dt if not Reseau.actif() or opt("reseau", "") == "hote" and Reseau.amis.is_empty() else 0.0
	if coupe > 1.0 and coupe - dt <= 1.0: defaut("liaison coupée", "rôle « %s », amis %s" % [Reseau.role, Reseau.amis.size()])
	if coupe > 25.0 and opt("reseau", "") == "invite": coupe = 0.0; dit("je reviens"); Reseau.rejoindre("127.0.0.1")
## la mémoire et le nombre d'objets, chaque minute : ce qui grandit sans fin
var mem: Array = []; var _tm := 45.0
func _memoire() -> void:
	var q := [int(t), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(OS.get_static_memory_usage() / 1048576), scene_]
	mem.append(q); print("MEM ", q)
## partir n'importe quand, n'importe où : titre, QG, rue, braquage ; relire sa sauvegarde
var _tva := 90.0
func _voyage(s: Node) -> void:
	_tva = g.randf_range(50, 170); var et := str(s.etat); Campagne.garder(); var av: Dictionary = Campagne.C.duplicate(true); var arg: float = av.argent
	if Reseau.actif(): return
	Campagne.charger()
	for k in av: if not Campagne.C.has(k) or var_to_str(Campagne.C[k]) != var_to_str(av[k]): defaut("sauvegarde " + str(k), "%s → %s" % [str(av[k]).left(120), str(Campagne.C.get(k)).left(120)])
	var ou: Array = [["planque", "planque", {}], ["ville", "ville", {}], ["ville", "ville", {"ou": "planque"}], ["planque", "titre", {}], ["casse"], ["ville", "ville", {}], ["ville", "ville", {}], ["casse"]][g.randi() % 8]
	if ou[0] == "casse":
		var L: Array = Casse.REG.keys(); Campagne.C.cible = L[g.randi() % L.size()]; if Campagne.C.argent < Campagne.avance(): Campagne.C.argent = 200000.0
		var oo := Campagne.options(); Campagne.partir(); ou = [Campagne.C.cible, "casse", oo]
	lacher(); get_tree().paused = false; dern = "voyage %s depuis %s" % [ou[0] + "/" + ou[1], et]; dit(dern); main.aller(ou[0], ou[1], ou[2])
func scene() -> Node:
	if main.boite: for c in main.boite.get_children(): if c is JeuVille or c is Jeu: return c
	return null
func boutons(n: Node) -> Array: return n.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and b.mouse_filter != Control.MOUSE_FILTER_IGNORE)
func texte(b: Node) -> String:
	var s: String = b.text if b is Button else ""
	if s == "": for l in b.find_children("*", "Label", true, false): s += l.text + " "; if s.length() > 40: break
	return s.strip_edges().left(46).replace("\n", " ")
func _process(dt: float) -> void:
	if DisplayServer.get_name() == "headless": RenderingServer.frame_post_draw.emit()
	var us := Time.get_ticks_usec(); if _us and us - _us > 90000 and not main.occupe and depuis > 3.0: var ms := (us - _us) / 1000; lent[dern] = maxi(lent.get(dern, 0), ms)
	_us = us; t += dt; depuis += dt
	for q in _tapes.duplicate(): if t >= q[1]: touche(q[0], false); _tapes.erase(q)
	if t > fin: _bilan(); return
	_lien(dt); _tm -= dt; if _tm <= 0: _tm = 60.0; _memoire()
	var s := scene(); var nom := "rien" if s == null else ("ville" if s is JeuVille else "jeu:" + str(Carte.lieu) + ":" + str(s.etat))
	if main.occupe or s == null:
		noir += dt; if noir > 90.0: defaut("chargement", "plus rien depuis 90 s"); noir = 0.0
		lacher(); depuis = 0.0; return
	_tv -= dt; if _tv <= 0: _tv = 20.0; dit("… %s état %s but %s à %s, %d boutons, après %s" % [nom, s.etat, but, s.ici() if s is JeuVille else (s.j.position if s.j else ""), boutons(s).size(), dern])
	if "--va" in OS.get_cmdline_user_args(): _tva -= dt; if _tva <= 0: _voyage(s); return
	noir = 0.0; if nom != scene_: dit("→ " + nom); scene_ = nom; but = ""
	if not pret or Reseau.role == "" and opt("reseau", ""): return
	att -= dt; if s is JeuVille: _ville(s, dt)
	else: _jeu(s, dt)
func _fini(x: Variant) -> bool: return x is float and is_finite(x) or x is int
func _chiffres(d: Variant, ou: String) -> void:
	if d is float and not is_finite(d): defaut("nombre", ou)
	elif d is Dictionary: for k in d: _chiffres(d[k], ou + "." + str(k))
	elif d is Array: for i in mini(d.size(), 12): _chiffres(d[i], ou + "[%d]" % i)
var _tc := 0.0
var loin := 0
func _parti(j: JeuVille, n: Node) -> void:   # retiré du monde alors que la rue s'en sert encore
	if main.occupe or not is_instance_valid(j) or j.is_queued_for_deletion() or not n.is_queued_for_deletion(): return
	if n is Auto and j.vie.circ.any(func(c): return is_same(c.a, n)): defaut("voiture retirée trop tôt", "%s, volée %s, %s, dans laissées %s" % [n.modele, n.volee, n.get_meta_list(), j.laissees.has(n)])
	if n is Perso and j.vie.gens.any(func(c): return is_same(c.n, n)): defaut("passant retiré trop tôt", "%s" % n.modele)
# ───── la ville
func _ville(j: JeuVille, dt: float) -> void:
	for c in j.vie.circ: if is_instance_valid(c.a) and not c.a.has_meta("guet"): c.a.set_meta("guet", 1); c.a.tree_exiting.connect(_parti.bind(j, c.a))
	for q in j.vie.gens: if is_instance_valid(q.n) and not q.n.has_meta("guet"): q.n.set_meta("guet", 1); q.n.tree_exiting.connect(_parti.bind(j, q.n))
	_tc -= dt
	if _tc <= 0:
		_tc = 0.5; var p := j.ici(); var c := get_viewport().get_camera_3d()
		if not p.is_finite(): defaut("position", str(p))
		elif j.piece == null and j.detenu == null and not Aeroport.dans(p.x, p.z) and p.y < Ville.sol(p.x, p.z) - 1.0: defaut("sous le sol", "%s, sol %.1f" % [p, Ville.sol(p.x, p.z)])
		elif p.y > 900 or absf(p.x) > 9000 or absf(p.z) > 9000: defaut("très loin", str(p))
		elif j.piece and j.etat == "pied" and p.y < j.piece.global_position.y - 6.0: defaut("tombé d'un intérieur", "%s dans %s" % [p, j.piece.name])
		if c == null: defaut("caméra", "aucune")
		elif not c.global_position.is_finite(): defaut("caméra", "perdue")
		elif c.global_position.distance_to(p) > 60 and j.etat in ["pied", "auto"] and not j.robot:
			loin += 1
			if loin > 1: defaut("caméra loin", "%d m, état %s" % [c.global_position.distance_to(p), j.etat])
		else: loin = 0
		if Campagne.C.argent < -0.5: defaut("argent négatif", str(Campagne.C.argent))
		if j.V.sante < 0 or j.V.sante > 101: defaut("santé", str(j.V.sante))
		if get_tree().paused and j.etat != "menu": defaut("pause restée", j.etat)
		if int(t) % 10 == 0: _chiffres(Campagne.C, "C")
		if j.etat != "menu" and j.menu.id != "": defaut("menu fantôme", "état %s, page %s" % [j.etat, j.menu.id])
		if j.etat == "menu" and j.menu.id == "": defaut("état menu sans page", "")
		if j.auto and not is_instance_valid(j.auto): defaut("voiture disparue", "")
	if j.etat == "noir":
		bloque += dt; if bloque > 55: defaut("écran noir", "depuis 55 s"); bloque = 0
		return
	bloque = 0.0
	if j.etat == "menu": _menu(j.menu, j.menu.id, dt, j.menu.fermable); return
	clics = 0; tb -= dt
	if tb <= 0: _coince(j); _choisir(j)
	match but:
		"marche", "auto":
			if att <= 0: att = g.randf_range(0.3, 1.4); touche(KEY_W, g.randf() < 0.85); touche(KEY_SHIFT, g.randf() < 0.5); touche(KEY_A, g.randf() < 0.22); touche(KEY_D, g.randf() < 0.22); touche(KEY_S, g.randf() < 0.08); if j.auto == null: j.j.regarder(Vector2(g.randf_range(-500, 500), g.randf_range(-60, 60)))
		"agir": touche(KEY_E, fmod(t, 4.0) < 3.4); if j.act: _note(j.act.id, j.act.t)
		"touches": if att <= 0: att = g.randf_range(0.2, 1.2); var k: int = TOUCHES[g.randi() % TOUCHES.size()]; dern = "touche " + OS.get_keycode_string(k); tape(k, g.randf_range(0.05, 0.5))
func _note(id: String, x: String) -> void:
	dern = "geste %s (%s)" % [id, x]; if not actes.has(id): actes[id] = 1; dit(dern)
var _cp := Vector3.ZERO; var _cn := 0
func _coince(j: JeuVille) -> void:
	if but == "marche" and j.etat == "pied" and j.auto == null and tb > -1.0: _cn = _cn + 1 if j.ici().distance_to(_cp) < 0.35 else 0; if _cn >= 4: _cn = 0; defaut("coincé", "%s, pièce %s, geste %s" % [j.ici(), j.piece.name if j.piece else "rue", j.j.fg.get("k", "")])
	_cp = j.ici()
func _choisir(j: JeuVille) -> void:
	lacher(); tb = g.randf_range(3.0, 9.0); var r := g.randf(); _dans = _dans + tb if j.piece or j.detenu else 0.0
	if "--libre" in OS.get_cmdline_user_args() and j.vie.etoiles and g.randf() < 0.5: j.vie.calmer()   # sinon il passe sa vie en prison
	if j.detenu and _dans > 70.0 and "--libre" in OS.get_cmdline_user_args(): _dans = 0.0; j.liberer(true); return
	if j.piece and not j.detenu and _dans > 60.0 and j.etat == "pied": _dans = 0.0; dit("dehors, de " + str(j.piece.name)); j.sortir(); return
	if j.auto:
		but = "auto" if r < 0.7 else "touches"
		if r > 0.93: tape(KEY_F)
	elif j.detenu or j.piece:   # à l'intérieur : aller d'un geste à l'autre
		if r < 0.55: but = "agir"; _vers(j)
		else: but = "marche" if r < 0.85 else "touches"
	elif r < 0.55:   # devant une porte, chacune son tour
		if portes.is_empty(): portes = j.ville.bats + j.ville.services + j.ville.magasins.filter(func(q): return q is Dictionary); portes = portes.filter(func(o): return o is Dictionary and o.has("porte")); _melanger(portes)
		var o: Dictionary = portes[ip % portes.size()]; ip += 1; but = "agir"; tb = 4.5; var d: Vector3 = o.get("dir", Vector3.FORWARD); j.poser(o.porte + d * 1.3, atan2(d.x, d.z) + PI); dern = "porte " + str(o.get("nom", o.get("genre", "?"))); sauts += 1
	elif r < 0.68 and j.vie.circ.size():
		var a: Auto = j.vie.circ[g.randi() % j.vie.circ.size()].a; j.j.poser(a.position + a.basis.x * 1.9 + Vector3.UP * 0.1, a.cap); dern = "voler " + a.modele; tape(KEY_F, 1.0); but = "auto"; tb = 14.0
	elif r < 0.76 and j.vie.gens.size(): var q: Dictionary = j.vie.gens[g.randi() % j.vie.gens.size()]; j.j.poser(q.n.position + Vector3(0.9, 0, 0), -PI / 2); but = "agir"; tb = 4.0; dern = "passant"
	elif r < 0.88: but = "marche"
	else: but = "touches"
func _melanger(L: Array) -> void: for i in range(L.size() - 1, 0, -1): var k := g.randi() % (i + 1); var x = L[i]; L[i] = L[k]; L[k] = x
func _vers(j: JeuVille) -> void:   # un pas au hasard dans la pièce, puis le geste le plus proche
	var p: Vector3 = j.j.position + Vector3(g.randf_range(-3, 3), 0, g.randf_range(-3, 3)); var e := j.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(j.j.position + Vector3.UP, p + Vector3.UP, 1)); if e: p = j.j.position.lerp(Vector3(e.position.x, p.y, e.position.z), 0.7)
	j.j.position.x = p.x; j.j.position.z = p.z; j.j.regarder(Vector2(g.randf_range(-900, 900), 0))
# ───── un menu, n'importe lequel
func _menu(n: Node, id: String, dt: float, ferme: bool) -> void:
	for k in [KEY_W, KEY_E, KEY_A, KEY_D, KEY_S, KEY_SHIFT]: touche(k, false)
	tb = 0.0; if not pages.has(id): pages[id] = 0; dit("page " + id)
	if att > 0: return
	att = g.randf_range(0.12, 0.7); var B := boutons(n); B = B.filter(func(b): return not texte(b).to_lower().strip_edges() in ["quitter", "quitter le jeu"])
	if opt("reseau", "") or opt("depuis", "titre") != "titre": B = B.filter(func(b): var x := texte(b).to_lower(); return not INTERDITS.any(func(z): return z in x))
	if B.is_empty():
		bloque += 1; if bloque > 25 and not ferme: defaut("page sans issue", id); bloque = 0
		if ferme and clics > 3: tape(KEY_ESCAPE)
		clics += 1; return
	bloque = 0; clics += 1; pages[id] += 1
	if clics > 9 and ferme and g.randf() < 0.5: tape(KEY_ESCAPE); return
	if clics > 140 and not "titre" in id: defaut("menu sans sortie", id); clics = 0
	var b: BaseButton = B[g.randi() % B.size()]; dern = "%s › %s" % [id, texte(b)]
	if b.toggle_mode: b.button_pressed = not b.button_pressed
	b.pressed.emit()
# ───── QG, titre et braquages
func _jeu(j: Jeu, dt: float) -> void:
	_tc -= dt
	if _tc <= 0:
		_tc = 0.5; if j.j and not j.j.position.is_finite(): defaut("position", str(j.j.position))
		if j.j and j.j.position.y < -8: defaut("sous le sol", "%s %s" % [Carte.lieu, j.j.position])
		if get_tree().paused and j.etat == "jeu" and boutons(j.menus).is_empty() and not PanneauHote.visible: bloque += 0.5; if bloque > 15: defaut("pause sans menu", j.etat); bloque = 0
	if j.etat in ["titre", "bureau", "fin"] or get_tree().paused or boutons(j.menus).size() and j.etat != "jeu": _menu(j.menus, Carte.lieu + ":" + str(j.etat) + (":" + str(j.ouvre) if j.etat == "bureau" else ""), dt, j.etat == "bureau"); return
	if opt("reseau", "") and Carte.lieu == "planque" and depuis > 30.0 and j.etat == "jeu": depuis = 0; dern = "sortir en ville"; dit(dern); j.bureau("ville"); return
	clics = 0; tb -= dt
	if tb <= 0:
		lacher(); tb = g.randf_range(2.5, 8.0); var r := g.randf(); but = "agir" if r < 0.5 else "marche" if r < 0.8 else "touches"
		if but == "agir":
			var A: Array = j.s.actions() if j.s and j.s.has_method("actions") else []; var P: Array = Carte.d.get("points", {}).values(); if P.size(): var p: Array = P[g.randi() % P.size()]; if p.size() >= 3 and j.S.fin == null: j.j.position = Vector3(p[0], j.j.position.y, p[2]); dern = "%s point %s, %d gestes" % [Carte.lieu, Carte.d.points.find_key(p), A.size()]
		if depuis > 150.0 and Carte.lieu != "planque" and j.S.fin == null: depuis = 0; if j.s.has_method("finir"): dern = "abandon"; tape(KEY_ESCAPE)
	match but:
		"marche":
			if att <= 0: att = g.randf_range(0.3, 1.4); touche(KEY_W, g.randf() < 0.85); touche(KEY_SHIFT, g.randf() < 0.4); touche(KEY_A, g.randf() < 0.22); touche(KEY_D, g.randf() < 0.22); j.j.regarder(Vector2(g.randf_range(-500, 500), g.randf_range(-60, 60)))
		"agir": touche(KEY_E, fmod(t, 4.0) < 3.4)
		"touches": if att <= 0: att = g.randf_range(0.2, 1.2); var k: int = TOUCHES[g.randi() % TOUCHES.size()]; dern = "touche " + OS.get_keycode_string(k); tape(k, g.randf_range(0.05, 0.5))
	if j.S.dlg != null and g.randf() < 0.02: tape(KEY_1 + g.randi() % 3)
var _tv := 0.0; var _dans := 0.0
func _bilan() -> void:
	lacher(); set_process(false); print("BILAN SINGE : %d pages, %d gestes différents, %d portes, %d sortes de défauts, en %d s" % [pages.size(), actes.size(), sauts, defauts.size(), (Time.get_ticks_msec() - t0) / 1000])
	var od := {}
	for id in Node.get_orphan_node_ids():
		var x = instance_from_id(id); if x == null or x.get_parent() != null: continue
		var k: String = x.get_class() + "|" + (str(x.get_script().resource_path).get_file() if x.get_script() else "") + "|enf %d" % x.get_child_count() + ("|" + (x as MeshInstance3D).mesh.resource_path.get_file() if x is MeshInstance3D and x.mesh else "") + ("|%.1f" % x.omni_range if x is OmniLight3D else "") + ("|" + str(x.text).left(30) if "text" in x else ""); od[k] = od.get(k, 0) + 1
	print("ORPHELINS ", od)
	print("PAGES ", pages); print("GESTES ", actes.keys()); var L := lent.keys(); L.sort_custom(func(a, b): return lent[a] > lent[b]); for k in L.slice(0, 14): print("LENT %d ms après %s" % [lent[k], k])
	get_tree().quit()
