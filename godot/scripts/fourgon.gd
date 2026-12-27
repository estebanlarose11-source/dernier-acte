class_name Fourgon extends Node3D
## Le fourgon blindé de la société Valgarde. Du lundi au samedi, de 9 h à 18 h, il fait toujours la même tournée pendant une semaine : il s'arrête, un convoyeur
## va chercher la recette, l'autre surveille. On le suit pour repérer ses arrêts, puis on l'attaque à l'arrêt, on le bloque avec une voiture ou on crève ses pneus.
## Loin du joueur, il avance sans être dessiné. État gardé : Campagne.C.ville.fourgon {sem, vus, libre, pris}, .fonds (sacs portés), .sacs_planque.
const NB := 8                  # arrêts de la tournée ; le premier est toujours la banque
const PAUSE := 34.0            # secondes à chaque arrêt, quand personne ne regarde
const KILO := 4.0              # un sac scellé
const VALEUR := 2600.0         # ce que contient un sac pour un gang débutant (+40 % par palier)
const PERCER := 18.0           # secondes devant la serrure avec la perceuse de base
const HORS := ["planque", "garage", "hangar", "avocat", "neon", "velvet"]
var jv: JeuVille
var A: Array = []              # les arrêts : {k, n, d, r, p, porte}
var k := 0                     # le prochain
var route: Array = []          # directions à prendre aux carrefours suivants
var etat := "absent"           # absent, route, arret, coince, bloque, ouvert
var a: Auto                    # le véhicule, quand il est assez près pour être vu
var c := {}                    # sa place dans la circulation (la même chose que les autres voitures de Vie)
var charge := 4                # sacs à bord
var sacs: Array = []           # leur valeur, une fois ouvert
var attaque := false
var cle := false
var chrono := -1.0             # avant l'appel à la police
var pneus := {}
var tole := 1.0
var gardes: Array = []
var ta := 0.0
var pris := 0
var meche := -1.0              # la charge est posée
var balise := 0.0              # avant que Pixel comprenne
var sem := ""
var _bloc := 0.0
var _renfort := -1.0
var _h := -1.0
var _bip := 0.0
var _ouvre := 0.0
var _force := false            # essais : il sort même un dimanche

func _init(v: JeuVille) -> void: jv = v; name = "Fourgon"
func V() -> Dictionary: return jv.V.fourgon
func nb_gardes() -> int: return 3 if Progression.palier() >= 2 else 2
func service() -> bool: var j := int(jv.V.jour); return _force or (j - 1) % 7 != 6 and jv.V.heure >= 9.0 and jv.V.heure < 18.0 and j >= int(V().libre)
func connu(n: String) -> bool: return n in V().vus or Progression.acces("hacker")

# ───── la tournée de la semaine
func preparer() -> void:
	var s := "%d-%d" % [(int(jv.V.jour) - 1) / 7, V().pris]; if s == sem: return
	sem = s; if V().sem != s: V().sem = s; V().vus = []
	var g := RandomNumberGenerator.new(); g.seed = hash("fourgon " + s); var L := []; A = []
	for n in jv.ville.lieux: if n != "banque" and not n in HORS and Dehors.dedans(jv.ville.lieux[n].porte.x, jv.ville.lieux[n].porte.z): L.append(n)
	L.sort(); for i in L.size(): var j := g.randi_range(i, L.size() - 1); var x = L[i]; L[i] = L[j]; L[j] = x
	L = L.slice(0, NB - 1); A.append(arret_de("banque"))
	while L: var p: Vector3 = A[-1].p; L.sort_custom(func(x, y): return jv.ville.lieux[x].porte.distance_to(p) < jv.ville.lieux[y].porte.distance_to(p)); A.append(arret_de(L.pop_front()))
## où il se gare pour ce lieu : sur la voie de droite, juste devant la porte
func arret_de(n: String) -> Dictionary:
	var o: Dictionary = jv.ville.lieux[n]; var q: Vector3 = o.porte; var h := Vector2i(roundi(o.dir.x), roundi(o.dir.z)); var d := Vector2i(-h.y, h.x); var m := Vie.pres(q)
	if d.x: m.x = int(floor((q.x - Ville.OX) / Ville.PX)) + (1 if d.x > 0 else 0)
	else: m.y = int(floor((q.z - Ville.OZ) / Ville.PZ)) + (1 if d.y > 0 else 0)
	var z := Vie.carref(m); var r := clampf((z - q).dot(Vector3(d.x, 0, d.y)), 15.0, (Ville.PX if d.x else Ville.PZ) - 16.0); return {"k": n, "n": m, "d": d, "r": r, "p": z - Vector3(d.x, 0, d.y) * r + Vie.droite(d) * Vie.VOIE, "porte": q}
## les directions à prendre pour rejoindre un arrêt, dans le bon sens et sans demi-tour
static func chemin(n: Vector2i, d: Vector2i, z: Dictionary) -> Array:
	var vu := {}; var F := [[n, d]]; vu[[n, d]] = null; var i := 0
	while i < F.size():
		var e: Array = F[i]; i += 1
		for q in [e[1], Vector2i(e[1].y, -e[1].x), Vector2i(-e[1].y, e[1].x)]:
			if not Vie.libre(e[0], q): continue
			var s := [e[0] + q, q]; if s[0] == z.n and q == z.d:
				var R := [q]; var x = e
				while vu[x] != null: R.push_front(x[1]); x = vu[x]
				return R
			if not vu.has(s): vu[s] = e; F.append(s)
	return [d]
func _sur_arret() -> bool: return c.n == A[k].n and c.d == A[k].d
func tourner() -> Vector2i:   # au prochain carrefour
	if route.is_empty(): route = chemin(c.n, c.d, A[(k + 1) % NB] if _sur_arret() else A[k])
	return route.pop_front()
func _depart() -> void:
	preparer(); k = posmod(hash("%d %s" % [int(jv.V.jour), sem]), NB); var z: Dictionary = A[k]; c = {"a": null, "n": z.n, "d": z.d, "v": 0.0, "vm": 9.5, "suite": Vector2i.ZERO, "arret": 0.0, "peur": 0.0, "plan": self, "r": z.r + 20.0}; route = []; etat = "route"; ta = 0.0; charge = 3 + k; attaque = false; cle = false; chrono = -1; pneus = {}; tole = 1.0; pris = 0; sacs = []; _bloc = 0; meche = -1; _renfort = -1
func ici() -> Vector3: return a.position if a else (Vie.carref(c.n) - Vector3(c.d.x, 0, c.d.y) * float(c.r) + Vie.droite(c.d) * Vie.VOIE if c else Vector3(1e6, 0, 0))
func _servi() -> void:
	var n: String = A[k].k; charge = 3 if n == "banque" else mini(charge + 1, 10); k = (k + 1) % NB; ta = 0.0; etat = "route"

func pas(dt: float) -> void:
	var h: float = jv.V.jour * 24.0 + jv.V.heure; var dh := h - _h if _h >= 0 else 0.0; _h = h
	if etat == "absent":
		if service(): _depart()
		else: return
	if a == null: _loin(minf(dh * JeuVille.JOUR / 24.0, 1500.0))
	elif not is_instance_valid(a) or a.is_queued_for_deletion():
		a = null; _renvoyer(); attaque = false; chrono = -1.0; if etat != "absent": etat = "route"
	elif jv.piece == null: _pres(dt)
	if jv.V.fonds or jv.V.get("balise", false): _balise(dt)
func _loin(s: float) -> void:   # personne ne le voit : il suit sa route sans être dessiné
	if not service(): etat = "absent"; return
	while s > 0:
		var z: Dictionary = A[k]
		if _sur_arret() and c.r <= z.r + 0.5 and c.r > z.r - 8.0: var q := minf(s, PAUSE - ta); ta += q; s -= q; if ta >= PAUSE: _servi(); c.r = z.r - 9.0
		if s <= 0: break
		if c.suite == Vector2i.ZERO: c.suite = tourner()
		var but: float = c.r - z.r if _sur_arret() and c.r > z.r else c.r; var l := minf(but, s * 8.5); c.r -= l; s -= maxf(l / 8.5, 0.001)
		if c.r <= 0.01: c.d = c.suite; c.n += c.d; c.suite = Vector2i.ZERO; c.r = Ville.PX if c.d.x else Ville.PZ
	var e := jv.vie.dist(ici()); if jv.piece == null and e < 215 and (e > 75 or jv.vie.t < 2.0) and Dehors.dedans(jv.ici().x, jv.ici().z) and c.r > 9.0 and c.r < 50.0: apparaitre()
func apparaitre() -> void:
	var p := ici(); for q in jv.vie.circ.duplicate(): if q.a.position.distance_to(p) < 13: jv.vie._oter(q)
	a = Auto.new("fourgon"); jv.vie.add_child(a); a.poser(p + Vector3(0, 0.02, 0), atan2(c.d.x, c.d.y)); c.a = a; c.v = 6.0; c.arret = 0.0; jv.vie.circ.append(c); a.eclairer(jv.ville.nuit > 0.4)
## la vitesse que la tournée lui permet (appelé par la circulation)
func limite(reste: float) -> float:
	c.r = reste; if etat == "arret": return 0.0
	if c.peur > 0 or not _sur_arret(): return 99.0
	var q: float = reste - float(A[k].r); if q < -4.0: return 99.0
	if q < 0.7: etat = "arret"; ta = 0.0; _descente(); return 0.0
	return maxf(0.8, q * 0.55)

# ───── les convoyeurs
func _porte(role: String) -> Vector3: return a.position + Basis(Vector3.UP, a.cap) * (Vector3(-1.55, 0, 0.4) if role != "guet" else Vector3(-0.9, 0, -4.1))
func _garde(role: String, e: String) -> Dictionary:
	var n := Perso.new(["Security_Male_01", "Security_Female_01"][gardes.size() % 2]); n.equiper(null); jv.vie.add_child(n); n.armer(jv.vie.decor, "xd"); var p := _porte(role); n.position = Vector3(p.x, Ville.sol(p.x, p.z), p.z)
	var g := {"n": n, "garde": true, "role": role, "etat": e, "yaw": a.cap - PI / 2, "pv": 130.0, "terre": 0.0, "mains": 0.0, "cd": randf_range(1.2, 2.2), "t": 0.0, "brave": randf()}; gardes.append(g); jv.vie.gardes = gardes; return g
func _descente() -> void: _garde("porteur", "va"); _garde("guet", "guet"); jv.sons.jouer("porte", a.position)
func _renvoyer() -> void:
	for g in gardes: if is_instance_valid(g.n): g.n.queue_free()
	gardes = []; jv.vie.gardes = gardes
func _marche(g: Dictionary, but: Vector3, v: float, dt: float) -> bool:
	var p: Vector3 = g.n.position; var d := Vector3(but.x - p.x, 0, but.z - p.z); var l := d.length(); var o := l < 0.35
	if not o: g.yaw = lerp_angle(g.yaw, atan2(d.x, d.z), 1 - exp(-dt * 9)); p += d.normalized() * minf(l, v * dt)
	_poser(g, p, "", 0.0 if o else v, dt); return o
func _poser(g: Dictionary, p: Vector3, an: String, mv: float, dt: float) -> void: g.n.vivre({"x": p.x, "y": lerpf(p.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": g.yaw, "an": an, "mv": mv, "arme": "xd", "pit": 0.0}, dt, false)
func _sac_en_main(g: Dictionary) -> void:
	if g.has("sac"): return
	var m := MeshInstance3D.new(); m.mesh = Dehors.MES.sac if Dehors.MES.has("sac") else null; m.scale = Vector3.ONE * 0.55; m.position = Vector3(0.34, 0.62, 0.05); m.rotation.y = PI / 2; g.n.add_child(m); g.sac = m
func _vivre(g: Dictionary, dt: float) -> void:
	var n: Perso = g.n; var p := n.position; g.mains = maxf(0, g.mains - dt); g.t += dt; var moi := jv.ici(); var vers := atan2(moi.x - p.x, moi.z - p.z)
	match g.etat:
		"va":
			if _marche(g, A[k].porte, 1.6, dt) or g.t > 25: g.etat = "dedans"; g.t = 0.0; n.visible = false
		"dedans": if g.t > 8.0: g.etat = "revient"; g.t = 0.0; n.visible = true; _sac_en_main(g)
		"revient": if _marche(g, _porte("porteur"), 1.45, dt) or g.t > 25: _fin_arret()
		"guet": g.yaw = lerp_angle(g.yaw, a.cap + PI * 0.75 + sin(ta * 0.5) * 1.1, dt * 2.0); _poser(g, p, "", 0.0, dt)
		"sort": if _marche(g, _porte("guet" if g.role == "guet" else "porteur") + Basis(Vector3.UP, a.cap) * Vector3(-1.4, 0, 0), 3.0, dt) or g.t > 2.0: g.etat = "tire"
		"tire":
			var e := jv.vie.dist(p); g.yaw = lerp_angle(g.yaw, vers, 1 - exp(-dt * 8)); g.cd -= dt; var voit := e < 38 and jv.vie._voit(p + Vector3.UP * 1.5, moi + Vector3.UP * 1.2)
			if voit and jv.auto == null and g.cd <= 0: g.cd = randf_range(1.0, 2.0); jv.vie.evt.emit("tir", {"n": n, "ok": randf() < clampf(0.55 - e * 0.012 - jv.vie.allure * 0.05, 0.08, 0.5)})
			_poser(g, p, "aim" if voit else "", 0.0, dt)
		"rendu":
			g.yaw = lerp_angle(g.yaw, vers, 1 - exp(-dt * 8)); _poser(g, p, "panic", 0.0, dt); if g.mains <= 0: g.etat = "tire"; g.cd = 1.4
		"terre", "mort": g.terre = 9.0; _poser(g, p, "lie", 0.0, dt)
func _fin_arret() -> void: _renvoyer(); jv.sons.jouer("porte", a.position); _servi()
## l'arme est pointée sur un convoyeur : il se rend, ou pas
func menace(g: Dictionary) -> Array:
	assaut(); if g.etat in ["terre", "mort"]: return []
	if g.etat != "rendu":
		var longue: bool = not jv.armes.arme() in Campagne.POCHE; var seul: bool = gardes.filter(func(q): return q.etat in ["tire", "sort"]).size() <= 1
		if g.brave < 0.45 + (0.25 if longue else 0.0) + (0.25 if seul else 0.0): g.etat = "rendu"; g.n.visible = true
		else: return []
	g.mains = 9.0; return [JeuVille._a("f_garde", "Le désarmer et prendre sa clé", 0.1, 0.9, _desarmer.bind(g))]
func _desarmer(g: Dictionary) -> void: g.etat = "terre"; g.terre = 9.0; jv.sons.jouer("zip"); jv.dire("Il est à terre%s" % (" : tu as la clé des portes arrière" if not cle else ""), "or"); cle = true
func garde_touche(g: Dictionary) -> void:   # une balle l'a touché ; ses points de vie sont déjà ôtés
	assaut(); if g.pv > 0: g.cd = maxf(g.cd, 0.9); g.etat = "tire" if g.etat != "terre" else "terre"; return
	g.etat = "mort"; g.terre = 9.0; jv.vie.tues += 1; jv.vie.evt.emit("atterre", {"p": g.n.position, "flic": false}); jv.vie.chercher(4)
	if not cle: cle = true; jv.dire("Il avait la clé des portes arrière", "or")

# ───── l'attaque
func assaut() -> void:
	if attaque or a == null or etat == "ouvert": return
	attaque = true; chrono = 14.0; var C: Dictionary = Campagne.C.conso; if C.get("brouilleur", 0) > 0: C.brouilleur -= 1; chrono = 30.0; jv.dire("Brouilleur allumé : leur radio se tait 30 secondes", "or")
	else: jv.dire("Ils appellent la police !", "bad")
	jv.sons.jouer("sting"); Empire.stat("fourgons", 1); jv.chauffe(18.0); jv.vie.effrayer(a.position, 40.0)
	if etat in ["arret", "coince"]: bloquer()
	else: c.peur = 9.0
	for g in gardes: g.n.visible = true; if g.etat != "rendu": g.etat = "tire"
func bloquer() -> void:   # il ne repartira plus
	if etat in ["bloque", "ouvert"]: return
	etat = "bloque"; jv.vie.circ.erase(c); a.vit = Vector2.ZERO; _renfort = 1.6
## les balles et les coups de pare-chocs : la tôle est blindée, pas les roues
func touche(p: Vector3) -> void:
	var l := (p - a.position).rotated(Vector3.UP, -a.cap); assaut(); if l.y > 1.0: return
	for i in 4: var q: Vector3 = Auto.MOD.fourgon.c[i]; if absf(l.z - q.z) < 0.55 and signf(l.x) == signf(q.x) and not pneus.has(i): pneus[i] = true; jv.sons.jouer("boum", p, -12); jv.dire("Pneu crevé%s" % ("" if pneus.size() < 2 else " : il s’arrête"), "or")
	if pneus.size() >= 2: bloquer()
func choc(f: float) -> void:
	if f < 4.0 or a == null: return
	tole -= f * 0.022; assaut(); if tole < 0.35 and etat == "route": jv.dire("Le moteur du fourgon a lâché", "or"); bloquer()
func arriere(x := 0.0) -> Vector3: return a.position + Basis(Vector3.UP, a.cap) * Vector3(x, 0, -3.75)
func duree_percer() -> float: return PERCER / Campagne.val("outils") * Progression.duree_serrure()
func actions(p: Vector3) -> Array:
	var L := []
	if a and etat in ["arret", "coince", "bloque"] and meche < 0:
		var g := arriere(0.65).distance_to(p); var d := arriere(-0.65).distance_to(p); var n: int = Campagne.C.conso.get("explosif", 0)
		if g < 2.0 and cle: L.append(JeuVille._a("f_cle", "Ouvrir avec la clé du convoyeur", g, 2.2, ouvrir.bind(false)))
		elif g < 2.0: L.append(JeuVille._a("f_percer", "Percer la serrure des portes", g, duree_percer(), ouvrir.bind(false)))
		if d < 2.0 and n > 0 and not cle: L.append(JeuVille._a("f_charge", "Poser une charge explosive (il t’en reste %d) : rapide, mais l’argent brûle" % n, d, 1.6, _charge))
	elif a and etat == "ouvert" and sacs:
		var e := arriere().distance_to(p); if e < 2.3: L.append(JeuVille._a("f_sac", "Prendre un sac : %s" % Campagne.eur(sacs[-1]) if jv.poids() + KILO <= jv.sac_max() else "Tu ne peux plus rien porter : vide-toi dans une voiture", e, 0.7, prendre))
	if jv.V.fonds:
		for v in jv.laissees + [jv.mienne]: if is_instance_valid(v) and v: var e: float = (v.position - v.avant() * v.t().z / 2).distance_to(p); if e < 1.7: L.append(JeuVille._a("f_coffre", "Mettre %d sac%s dans le coffre" % [jv.V.fonds.size(), "s" if jv.V.fonds.size() > 1 else ""], e, 0.8, ranger.bind(v)))
	if jv.V.get("balise", false) and balise <= 0 and (jv.V.fonds or _pleine(p, 4.0)): L.append(JeuVille._a("f_balise", "Fouiller les sacs pour trouver la balise", 3.5, 4.0, trouver_balise))
	return L
func _pleine(p: Vector3, r: float) -> bool: return pleines(p, r).size() > 0
func pleines(p: Vector3, r: float) -> Array: return (jv.laissees + [jv.mienne]).filter(func(v): return is_instance_valid(v) and v and v.coffre.get("sacs", []) and v.position.distance_to(p) < r)
func ranger(v: Auto) -> void: v.coffre.get_or_add("sacs", []).append_array(jv.V.fonds); jv.dire("%d sac%s dans le coffre" % [jv.V.fonds.size(), "s" if jv.V.fonds.size() > 1 else ""], "or"); jv.V.fonds = []; jv.sons.jouer("sac")
func _charge() -> void: assaut(); Campagne.C.conso.explosif -= 1; meche = 4.0; jv.dire("Recule ! Elle saute dans 4 secondes", "bad")
func ouvrir(brule: bool) -> void:
	assaut(); if etat != "bloque": bloquer()
	etat = "ouvert"; var m := VALEUR * (1.0 + 0.4 * Progression.palier()); for i in charge: sacs.append(roundf(m * randf_range(0.75, 1.25) * (randf_range(0.4, 0.7) if brule else 1.0) / 10.0) * 10.0)
	a.butin(true); jv.sons.jouer("coffre", a.position); jv.dire("%d sacs à bord : %s%s" % [charge, Campagne.eur(sacs.reduce(func(x, y): return x + y, 0.0)), ", une partie a brûlé" if brule else ""], "or")
func _boum() -> void:
	meche = -1.0; var p := arriere() + Vector3.UP * 1.5; var R := jv.armes; R.eclair.position = p; R.eclair.light_energy = 40.0; for i in 46: R.feu.add(p, Vector3(randf_range(-7, 7), randf_range(-1, 8), randf_range(-7, 7)), randf_range(0.2, 0.9), randf_range(0.03, 0.09), Color(7, randf_range(2, 4), 0.7), 9)
	for i in 5: R.feu.add(p, Vector3(randf_range(-2, 2), randf_range(0, 2), randf_range(-2, 2)), 0.22, 2.2, Color(6, 3, 0.9))
	for i in 26: R.fumee.add(p, Vector3(randf_range(-2.4, 2.4), randf_range(0.4, 3.2), randf_range(-2.4, 2.4)), randf_range(1.6, 4.0), 0.7, Color(0.16, 0.15, 0.14, 0.6), -0.3, 3.0)
	jv.sons.jouer("boum", p, 6); jv.hud.secousse = 1.0; var e: float = jv.j.position.distance_to(arriere()); if e < 6.5 and jv.auto == null: jv.blesser(60.0 * (1.0 - e / 7.0))
	for g in gardes: if g.n.position.distance_to(arriere()) < 4.5 and g.etat != "mort": g.pv = 0.0; garde_touche(g)
	ouvrir(true); _ouvre = 1.0; jv.vie.effrayer(p, 90.0); jv.vie.chercher(4)
func prendre() -> void:
	if jv.poids() + KILO > jv.sac_max(): jv.dire("Trop lourd : pose tes sacs dans le coffre d’une voiture", "bad"); return
	jv.V.fonds.append(sacs.pop_back()); pris += 1; jv.sons.jouer("sac"); jv.dire("+ un sac de %s" % Campagne.eur(jv.V.fonds[-1]), "or")
	if pris == 1: V().libre = int(jv.V.jour) + 3; V().pris += 1; jv.V.balise = randf() < 0.55; balise = 22.0
	if sacs.is_empty(): a.butin(false); jv.dire("Le fourgon est vide. File !", "or")
func trouver_balise() -> void: jv.V.balise = false; jv.sons.jouer("ok"); jv.dire("Balise trouvée et écrasée. Tu peux disparaître", "or")
func _balise(dt: float) -> void:
	if not jv.V.get("balise", false): return
	if not jv.V.fonds and pleines(jv.ici(), 12.0).is_empty(): return
	if balise > 0: balise -= dt; if balise <= 0: jv.dire("Pixel : « Il y a une balise dans les sacs ! Arrête-toi et trouve-la. »", "bad"); jv.sons.jouer("telephone")
	if jv.piece: return
	if jv.vie.etoiles: jv.vie.cache = minf(jv.vie.cache, 3.0)
	_bip -= dt; if _bip <= 0 and balise <= 0: _bip = 9.0; jv.sons.jouer("touche"); jv.vie.chercher(2); jv.vie.der = jv.ici()

# ───── près du joueur
func _pres(dt: float) -> void:
	var e := jv.vie.dist(a.position); if chrono > 0: chrono -= dt; if chrono <= 0: jv.vie.chercher(3)
	if meche > 0: meche -= dt; _bip -= dt; if _bip <= 0: _bip = 0.4; jv.sons.jouer("touche", arriere()); 
	if meche != -1.0 and meche <= 0: _boum()
	_ouvre = move_toward(_ouvre, 1.0 if etat == "ouvert" else 0.0, dt * 0.9); a.portes(_ouvre)
	if jv.act and jv.tenu > 0.4 and str(jv.act.id) in ["f_percer", "f_cle", "f_charge"]: assaut(); jv.sons.boucle("perceuse", 0.5 if jv.act.id == "f_percer" else 0.0, a.position, dt)
	else: jv.sons.boucle("perceuse", 0.0, null, dt)
	match etat:
		"arret":
			ta += dt; if e < 75 and not A[k].k in V().vus and not attaque: V().vus.append(A[k].k); jv.dire("Arrêt du fourgon repéré : %s (%d sur %d)" % [CarteVille.nom(A[k].k), V().vus.size(), NB], "or"); if V().vus.size() == NB: jv.dire("Tu connais toute sa tournée. Elle change lundi", "or")
			if ta > 60: _fin_arret()
		"route":
			var dev := _devant(); _bloc = _bloc + dt if dev and c.v < 0.4 else 0.0
			if _bloc > 1.4: etat = "coince"; _bloc = 0.0; jv.vie.circ.erase(c); jv.dire("Le fourgon est coincé. Descends et occupe-toi des portes arrière", "or"); jv.sons.jouer("klaxon", a.position)
			if attaque: c.peur = 6.0; if e > 170: attaque = false; chrono = -1.0
		"coince":
			_bloc += dt; if _bloc > 14.0 and not attaque: jv.dire("Les convoyeurs trouvent ça louche", "bad"); assaut()
			if not _devant() and not attaque: etat = "route"; _bloc = 0.0; c.v = 0.0; jv.vie.circ.append(c)
			elif jv.armes.sortie and e < 12.0: assaut()
		"bloque", "ouvert":
			if _renfort > 0:
				_renfort -= dt; if _renfort <= 0: 
					if gardes.size() < nb_gardes(): var g := _garde("guet" if gardes.size() % 2 else "porteur", "sort"); jv.sons.jouer("porte", a.position); g.brave = clampf(g.brave + 0.1, 0, 1); _renfort = 1.3
			if e > 130: _abandon()
	for g in gardes.duplicate(): if gardes.has(g): _vivre(g, dt)
func _devant() -> bool:   # la voiture du joueur en travers de sa route
	for v in [jv.auto, jv.mienne] + jv.laissees:
		if not is_instance_valid(v) or v == null: continue
		var r: Vector3 = v.position - a.position; var f := a.avant(); var z := r.dot(f); if z > 0 and z < 10.5 and absf(r.x * f.z - r.z * f.x) < 2.6: return true
	return false
func _abandon() -> void:
	if pris == 0: V().libre = int(jv.V.jour) + 1
	retirer(); sem = ""
func retirer() -> void:
	_renvoyer(); jv.vie.circ.erase(c); if is_instance_valid(a) and a: a.queue_free()
	a = null; etat = "absent"; attaque = false

# ───── retour à la planque
## les sacs portés, ceux des voitures garées devant, et ceux qui attendaient une place dans le coffre-fort
func livrer() -> float:
	var L: Array = jv.V.fonds; jv.V.fonds = []; for v in pleines(jv.ici(), 60.0): L.append_array(v.coffre.sacs); v.coffre.erase("sacs")
	var neufs := L.size(); L.append_array(jv.V.sacs_planque); L.sort(); jv.V.sacs_planque = []; var x := 0.0; jv.V.balise = false
	while L: 
		if L[-1] + Campagne.C.argent <= Campagne.val("coffre"): x += Empire.sale(L.pop_back())
		else: jv.V.sacs_planque.append(L.pop_back())
	if neufs: Progression.gain("fourgon", "", clampf(neufs / 8.0, 0, 1))
	if x > 0: Empire.dire("Fourgon", "%s rangés dans le coffre-fort" % Campagne.eur(x))
	if jv.V.sacs_planque: Empire.dire("Coffre-fort plein", "%d sacs attendent dans un coin de la planque. Agrandis le coffre-fort." % jv.V.sacs_planque.size(), "bad")
	return x
## ce que le téléphone en dit
func resume() -> Array:
	var L := []; if int(jv.V.jour) < int(V().libre): return ["Valgarde a retiré son fourgon de la rue. Il reviendra %s, par un autre chemin." % Empire.jour_nom(int(V().libre))]
	preparer(); L.append("Du lundi au samedi, de 9 h à 18 h. %d arrêts repérés sur %d. Suis-le sans te faire remarquer : la tournée reste la même toute la semaine." % [A.filter(func(z): return connu(z.k)).size(), NB])
	if etat != "absent" and connu(A[k].k): L.append("Prochain arrêt : %s, avec environ %d sacs à bord." % [CarteVille.nom(A[k].k), charge])
	if connu("banque"): L.append("Il se vide à la banque : c’est juste avant qu’il est le plus plein.")
	return L
