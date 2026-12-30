extends "res://outils/singe.gd"
## Le tour complet : chaque lieu de la ville, chaque geste, chaque bouton de menu, une fois chacun, dans la vraie partie.
## --tour [--h=14] [--part=0/3] [--seul=hopital] ; « DÉFAUT » : quelque chose d'anormal ; « VIDE » : une porte où rien ne se passe.
var j: JeuVille; var faits := {}; var boutons_ := {}
func _ready() -> void:
	g.seed = 7; seed(7); t0 = Time.get_ticks_msec(); fin = 1e9
	for i in 3: await get_tree().process_frame
	Campagne.C = Campagne.neuve(); Reglages.v.pseudo = "Tour"; Empire.V()["planque"] = true; _remplir()
	Empire.V().heure = float(opt("h", "14"))
	while main.occupe: await get_tree().process_frame
	main.aller("ville", "ville", {"ou": "planque"}); await _attendre(5)
	while main.occupe or not scene() is JeuVille: await get_tree().process_frame
	j = scene(); await _attendre(30)
	if "--riche" in OS.get_cmdline_user_args(): for k in ["planque", "materiel", "logements", "garages", "commerces", "nuits", "usine", "stock", "autos", "armes", "montres", "tenues"]: Triche.faire(k, j)
	if "--menus" in OS.get_cmdline_user_args(): await _menus()
	else: await _tout()
	_bilan()
## le téléphone, la carte, la pause, la poche, les passants, puis chaque ligne du mode menu
func _menus() -> void:
	for a in [""] + Mobile.APPS.map(func(q): return q[0]):
		if not await _calme(): await _retour()
		j.ouvrir("telephone", a); await _attendre(4); dit("application " + a); await _page()
	for a in ["carte", "poche", "gestes", "pause", "depart", "blason", "patron", "registre", "histoire"]:
		if not await _calme(): await _retour()
		if j.menu.has_method("_" + a): j.ouvrir(a); await _attendre(4); await _page()
	for i in 250:   # deux cent cinquante passants, chaque geste possible
		if not await _calme(): await _retour()
		if j.piece or j.vie.gens.is_empty(): j.poser(j.place_de("planque")[0], 0.0); await _attendre(40); continue
		var q: Dictionary = j.vie.gens[g.randi() % j.vie.gens.size()]; j.j.poser(q.n.position + Vector3(0.8, 0, 0), -PI / 2); await _attendre(2)
		var A: Array = j.actions(); if A.is_empty(): continue
		var a: Dictionary = A[g.randi() % A.size()]; dern = "passant : %s (%s)" % [a.id, a.t]; dit(dern); actes[a.id] = 1; a.f.call(); await _attendre(30)
		if _la() and j.etat == "menu":
			for b in boutons(j.menu).size() + 3:   # une vraie conversation : une réponse au hasard à chaque fois
				var B := boutons(j.menu) if _la() and j.etat == "menu" else []; if B.is_empty(): break
				var w: BaseButton = B[g.randi() % B.size()]; dern = "%s › %s" % [j.menu.id, texte(w)]; w.pressed.emit(); await _attendre(12)
	if "--gens" in OS.get_cmdline_user_args(): return
	for p in Triche.P:
		for l in Triche.liste(p, j):
			if l[1].begins_with("page:") or l[1] in ["-", "rien", "couleur"]: continue
			if not await _calme(): await _retour()
			for z in (["", ":+", ":-"] if l[1].begins_with("c:") else ["", ""] if l[1].get_slice(":", 0) in ["o", "pouvoir", "folie"] else [""]):
				dern = "mode menu %s : %s (%s)" % [p, l[0], l[1] + z]; dit(dern); var r = Triche.faire(l[1] + z, j); if r is String and r == "": dit("  sans réponse")
				await _attendre(90 if l[1].begins_with("folie") else 45)
				if not _la(): await _retour()
func _process(dt: float) -> void:
	RenderingServer.frame_post_draw.emit(); t += dt
	for q in _tapes.duplicate(): if t >= q[1]: touche(q[0], false); _tapes.erase(q)
	var s := scene(); if s is JeuVille and s == j and not main.occupe: _tc -= dt; if _tc <= 0: _garde()
func _garde() -> void:
	_tc = 0.25; var p := j.ici(); var c := get_viewport().get_camera_3d()
	if not p.is_finite(): defaut("position", str(p))
	elif j.piece == null and j.detenu == null and not Aeroport.dans(p.x, p.z) and p.y < Ville.sol(p.x, p.z) - 1.0: defaut("sous le sol", str(p))
	if c == null or not c.global_position.is_finite(): defaut("caméra", "perdue")
	if Campagne.C.argent < -0.5: defaut("argent négatif", str(Campagne.C.argent))
	if j.V.sante < 0 or j.V.sante > 101: defaut("santé", str(j.V.sante))
	_chiffres(Campagne.C, "C")
func _la() -> bool: return is_instance_valid(j) and not main.occupe and scene() == j
func _attendre(n: int) -> void: for i in n: await get_tree().process_frame
func _remplir() -> void:
	if "--pauvre" in OS.get_cmdline_user_args(): Campagne.C.argent = float(g.randi() % 60); Campagne.C.xp = 9000.0; Empire.V().sale = 0.0; Empire.V().sante = 100.0; return   # rien ne doit s'acheter à crédit
	Campagne.C.argent = 9e6; Campagne.C.xp = 9000.0; Empire.V().sale = 9e5; Empire.V().sante = 100.0
func _calme() -> bool:   # revenir à pied, dans la rue, sans menu
	for i in 1500:
		if not _la(): return false
		_remplir(); if j.vie.etoiles: j.vie.calmer()
		if j.etat == "menu":
			if j.menu.fermable: j.fermer()
			else: await _page()
		elif j.detenu and j.etat == "pied": j.liberer(true)
		elif j.auto: j.auto.vit = Vector2.ZERO; j._descendre()
		elif j.passe >= 0: j.debarquer()
		elif j.etat == "pied": return true
		await get_tree().process_frame
	defaut("bloqué", "état %s, page %s" % [j.etat, j.menu.id]); return false
func _page() -> void:   # chaque bouton de chaque page, une fois
	var n0 := 0
	while _la() and j.etat == "menu" and n0 < 90:
		n0 += 1; var id: String = j.menu.id; if not pages.has(id): pages[id] = 0; dit("page " + id)
		var B := boutons(j.menu).filter(func(b): return not (id + "|" + texte(b)) in boutons_ and not texte(b).to_lower().begins_with("quitter") and texte(b) != "Fermer")
		if B.is_empty():
			if not j.menu.fermable and n0 > 60: defaut("page sans issue", id); return
			if j.menu.fermable: return
			for q in boutons_.keys(): if q.begins_with(id + "|"): boutons_.erase(q)
		else:
			var b: BaseButton = B[0]; boutons_[id + "|" + texte(b)] = 1; dern = "%s › %s" % [id, texte(b)]; pages[id] += 1; _remplir(); b.pressed.emit()
		await _attendre(4)
		for i in 400: if _la() and j.etat == "noir": await get_tree().process_frame
func _gestes(ou: String, L: Array) -> bool:   # le premier geste jamais fait ici ; faux s'il n'y en a pas
	for a in L:
		var k: String = ou + "|" + str(a.id).rstrip("0123456789"); if faits.has(k) or a.id in ["sortie", "sortir"]: continue
		faits[k] = 1; dern = "%s : %s (%s)" % [ou, a.id, a.t]; dit(dern); actes[a.id] = 1; (a.f as Callable).call(); await _attendre(12)
		for i in 600: if _la() and j.etat == "noir": await get_tree().process_frame
		if _la() and j.etat == "menu": await _page()
		await _attendre(20); return _la()
	return false
func _interieur(ou: String) -> void:
	var P: Piece = j.piece; var x0 := P.o; var W: float = P.get("W") if P.get("W") else 20.0; var L: float = P.get("L") if P.get("L") else (P.get("P") if P.get("P") else 20.0); var n := 0; var Y := [j.j.position.y]
	var pas := maxf(1.1, sqrt(W * L / 700.0)); var R := []
	if P.get("pts") is Dictionary: for z in P.pts.values(): if z is Vector3: R.append(z)
	var x := -W / 2 + 0.5
	while x < W / 2:
		var z := -L / 2 + 0.5
		while z < L / 2: R.append(Vector3(x, 0, z)); z += pas
		x += pas
	for q: Vector3 in R:
		for k in 6:
			if not _la() or not is_instance_valid(P) or j.piece != P: return
			if j.etat == "menu": await _page(); j.fermer(); await _attendre(3)
			j.j.position = Vector3(x0.x + q.x, x0.y + q.y if absf(q.y) > 1.5 else Y[0], x0.z + q.z); _remplir(); n += 1; if not await _gestes(ou, j.actions()): break
	if "sortie" in P.get_property_list().map(func(z): return z.name) or true: dit("  %s : %d points regardés" % [ou, R.size()])
func _tout() -> void:
	var L := []; for k in j.ville.lieux: L.append([k, j.ville.lieux[k]])
	var vu := {}
	for o in j.ville.bats + j.ville.services + j.ville.magasins:
		if not (o is Dictionary and o.has("porte")): continue
		var k: String = str(o.get("genre", "")) + "/" + str(o.get("salle", "")) + "/" + str(o.get("boite", o.get("sorte", ""))); vu[k] = vu.get(k, 0) + 1; if vu[k] <= 2: L.append([k, o])
	var pa := opt("part", "0/1").split("/"); var se := opt("seul", ""); var i := -1
	for q in L:
		i += 1; if se != "" and not se in q[0] or i % int(pa[1]) != int(pa[0]) or not q[1].has("porte"): continue
		if not await _calme(): await _retour()
		if j.piece: j.sortir(); await _attendre(60); await _calme()
		var o: Dictionary = q[1]; var d: Vector3 = o.get("dir", Vector3.FORWARD); dit("— " + q[0] + " " + str(o.get("nom", ""))); var rien := true
		for k in 14:
			if not _la(): await _retour()
			if j.etat != "pied": await _calme()
			if j.piece: rien = false; await _interieur(q[0]); if _la() and await _calme() and j.piece: j.sortir(); await _attendre(60); await _calme()
			j.poser(o.porte + d * 1.3, atan2(d.x, d.z) + PI); await _attendre(4)
			var A := j.actions(); if A.size(): rien = false
			if not await _gestes(q[0], A): break
		if rien: print("VIDE ", q[0], " ", o.get("nom", ""))
func _retour() -> void:   # un geste nous a menés au QG ou dans un braquage : revenir en ville
	dit("parti ailleurs : " + str(Carte.lieu))
	for i in 3000: if main.occupe: await get_tree().process_frame
	await _attendre(20); if not scene() is JeuVille: main.aller("ville", "ville", {"ou": "planque"})
	await _attendre(5); while main.occupe or not scene() is JeuVille: await get_tree().process_frame
	j = scene(); await _attendre(20)
