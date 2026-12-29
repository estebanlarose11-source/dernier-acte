class_name Antre extends Node
## Descendre dans les dessous de la planque, entrer dans ses garages, ranger, sortir et transformer ses voitures.
## Les règles sont dans Domaine, Garages et Tuning ; les décors dans Dessous et Parking ; les pages dans PagesGarage.
const TROP := ["fourgon"]      # ce qu'on ne garde pas
var jv: JeuVille
var _panneaux := {}
var _t := 0.0
var _vu := 0
var pont := -1                 # la voiture (numéro dans V.garage) qui est sur le pont
var angle := 0.7               # la caméra du tuning : où elle se met, où elle va
var but := 0.7
var _pose := false
var essai := false             # une pièce est montrée sans être payée
func _init(v: JeuVille) -> void: jv = v; name = "Antre"
func _ready() -> void:
	Garages.placer(jv.ville)
	for k in Garages.G: if jv.ville.lieux.has(k): _panneaux[k] = jv.foyer._pancarte(jv.ville.lieux[k])
	_afficher()
func _afficher() -> void: for k in _panneaux: _panneaux[k].visible = not Garages.a_moi(k)
func bas() -> Dessous: return jv.piece as Dessous
func auto_de(i: int) -> Node3D:   # la voiture i telle qu'on la voit garée ici
	var P := parc(); var n := rangs.find(i); if P == null or n < 0 or n >= P.places.size(): return null
	var o: Vector3 = P.places[n][0]; for c: Node3D in P.autos.get_children(): if c.position.distance_to(o) < 1.0: return c
	return null
func parc() -> Parking: return jv.piece as Parking
func ids() -> int: return 900029 if jv.piece is Dessous else 900030 + (["planque"] + Garages.G.keys()).find(parc().k)

# ───── entrer, sortir
func porte(k: String, e: float) -> Dictionary:
	if not Garages.a_moi(k): return JeuVille._a(k, "Garage à vendre : %s, %s" % [Garages.G[k].n, Campagne.eur(Garages.G[k].prix)], e, 0.35, func(): jv.ouvrir("garage_vente", k))
	return JeuVille._a(k, "Entrer : %s" % Garages.nom(k), e, 0.35, entrer.bind(k))
func _calme() -> bool:
	if jv.vie.etoiles and jv.vie.vus: jv.dire("La police te voit : disparais d’abord de sa vue", "bad"); return false
	if jv.vie.etoiles: jv.vie.calmer(); jv.dire("La police a perdu ta trace", "aide")
	return true
func descendre() -> void: if _calme(): jv.noir(_dessous.bind("entree", PI))
func _dessous(pt: String, c: float) -> void:
	_vider(); jv.bat = jv.ville.lieux.planque; var D := Dessous.new(jv.V.domaine); jv._dedans(D, D.pts[pt], c); _vu = jv.V.domaine.hash()
func _vider() -> void:   # d'une pièce à l'autre sans repasser par la rue
	pont = -1; if jv.piece: jv.piece.queue_free(); jv.piece = null
func entrer(k: String, arrivee := -1) -> void:
	if not (jv.piece or _calme()): return
	jv.noir(func(): _garage(k, "entree"); jv.hud.carte(Garages.nom(k), "", "%d voiture%s sur %d places" % [Garages.dedans(k).size(), "s" if Garages.dedans(k).size() > 1 else "", Garages.places(k)]); if arrivee >= 0: jv.dire("%s est au chaud" % Auto.CAT[jv.V.garage[arrivee].m][0], "aide"))
func _garage(k: String, pt: String) -> void:
	_vider(); jv.bat = jv.ville.lieux[k]; var P := Parking.new(k, Garages.places(k), Garages.niv(k)); jv._dedans(P, P.pts[pt], PI); remplir()
## les voitures du garage : les siennes d'abord, puis celles des amis
var rangs: Array = []          # numéro dans V.garage de chaque place (-1 : la voiture d'un ami)
func remplir() -> void:
	var P := parc(); var A := []; rangs = []; var p := {}
	for i in Garages.dedans(P.k):
		if i == jv.mienne_i and is_instance_valid(jv.mienne) and jv.mienne: continue
		if i == pont: p = jv.V.garage[i]; continue
		A.append([jv.V.garage[i], A.size()]); rangs.append(i)
	for a in jv.coop.A.values(): for q in a.get("parc", []): if q.get("ou", "") == P.k and A.size() < P.places.size(): A.append([q, A.size()]); rangs.append(-1)
	if p.is_empty(): pont = -1
	P.garnir(A, p); _vu = _etat()
func _etat() -> int: return [jv.V.garage, pont, jv.mienne_i, Domaine.niv("garage"), jv.coop.A.values().map(func(a): return a.get("parc", []))].hash()
func quitter() -> void: jv.sortir()

# ───── chaque image
func _process(dt: float) -> void:
	_camera(dt); _t -= dt; if _t > 0: return
	_t = 0.4; _afficher(); if jv.etat == "noir" or jv.menu.id == "tuning": return
	if jv.piece is Dessous and _vu != jv.V.domaine.hash():   # une salle refaite : on reste où on est
		var p: Vector3 = jv.j.position; var c: float = jv.j.lacet; _dessous("entree", PI); jv.j.poser(p, c)
	elif jv.piece is Parking and _vu != _etat(): remplir()
	var P := parc(); if P and pont >= 0 and P.levee < 0.55: create_tween().tween_method(P._pont_leve, P.levee, 0.6, 1.4)

# ───── ce qu'on peut faire
func dedans(p: Vector3) -> Array:
	var L := []; var q: Vector3 = p - jv.piece.o; var A := func(id: String, t: String, d: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, d, dur, f))
	if jv.sorties.mode: return jv.sorties.gestes()
	var T: Dictionary = jv.piece.pts; var e := q.distance_to(T.sortie)
	if jv.piece is Dessous:
		if e < 1.5: A.call("sortie", "Remonter", e, 0.35, func(): jv.ouvrir("escalier"))
		for k in ["dortoir", "labo", "bureau"]:
			e = q.distance_to(T[k]); if e < 1.6: A.call("salle", "%s : %s" % [Domaine.S[k].n, "aménager" if Domaine.niv(k) == 0 else ("agrandir" if Domaine.niv(k) < 3 else "au maximum")], e + 0.4, 0.3, func(): jv.ouvrir("domaine", k))
		e = q.distance_to(T.garage); if e < 1.8: A.call("garage", "Entrer dans le garage" if Domaine.niv("garage") else "Ouvrir un garage ici", e, 0.35, entrer.bind("planque") if Domaine.niv("garage") else func(): jv.ouvrir("domaine", "garage"))
		if Domaine.niv("labo"): e = q.distance_to(T.table); if e < 2.0: A.call("table", "Couper la marchandise", e, 0.3, func(): jv.ouvrir("coupe_labo"))
		if Domaine.niv("bureau"): e = q.distance_to(T.fauteuil); if e < 1.9: A.call("fauteuil", "S’asseoir au bureau", e, 0.4, func(): jv.ouvrir("patron"))
		e = q.distance_to(T.trophees); if e < 2.6: A.call("trophees", "Regarder les trophées", e + 0.8, 0.3, func(): jv.ouvrir("trophees"))
		for z in bas().gens: e = q.distance_to(z.p); if e < 2.0: A.call("homme", "Parler", e * 0.7, 0.3, func(): jv.ouvrir("homme"))
		return L
	var P := parc(); if e < 1.4: A.call("sortie", "Retourner dans les dessous" if P.k == "planque" else "Sortir", e, 0.35, func(): jv.noir(_dessous.bind("garage", PI / 2)) if P.k == "planque" else quitter())
	e = q.distance_to(T.portail); if e < 2.4: A.call("portail", "Sortir par le portail", e, 0.35, quitter)
	e = q.distance_to(T.etabli); if e < 2.0: A.call("etabli", "Le registre du garage", e, 0.3, func(): jv.ouvrir("registre", P.k))
	if pont >= 0: e = q.distance_to(T.pont) - 1.2; if e < 2.8: A.call("tuning", "Transformer la %s" % Auto.CAT[jv.V.garage[pont].m][0], maxf(0.0, e), 0.3, tuner.bind(pont))
	for n in rangs.size():
		if n >= P.places.size(): break
		var z: Vector3 = P.places[n][0]; e = Vector2(maxf(0, absf(q.x - z.x) - 2.2), maxf(0, absf(q.z - z.z) - 0.9)).length(); if e > 1.3: continue
		if rangs[n] >= 0: A.call("auto%d" % n, Auto.CAT[jv.V.garage[rangs[n]].m][0], e, 0.25, func(): jv.ouvrir("voiture", rangs[n]))
	return L
## au volant, devant un de ses garages
func au_volant(a: Auto, L: Array) -> void:
	for k in Garages.miens():
		if not jv.ville.lieux.has(k) or jv.ville.lieux[k].porte.distance_to(a.position) > 15.0 or a.modele in TROP or Engins.est(a.modele) or a == jv.gangs.van or a.coffre.get("sacs", []): continue
		if a == jv.mienne:
			if Garages.libre(k) or jv.V.garage[jv.mienne_i].get("ou", "") == k: L.append(JeuVille._a("garer", "Rentrer au garage : %s" % Garages.nom(k), 0.2, 0.6, garer.bind(k)))
		elif Garages.libre(k): L.append(JeuVille._a("garer", "Garder cette voiture : %s" % Garages.nom(k), 0.2, 0.9, garer.bind(k)))
func garer(k: String) -> void:
	if jv.vie.etoiles: jv.dire("Pas avec la police derrière toi", "bad"); return
	var a := jv.auto; var i := jv.mienne_i; if a == null: return
	if a == jv.mienne: a.noter(jv.V.garage[i]); jv.mienne = null; jv.mienne_i = -1; jv.V.auto = -1
	else:
		i = jv.V.garage.size(); jv.V.garage.append({"m": a.modele, "c": a.coul.to_html(false), "etat": a.etat, "connue": true, "vole": true, "prep": a.prep, "tun": a.tun.duplicate(), "casse": a.casse.duplicate(true)}); jv.laissees.erase(a)
	Garages.ranger(i, k); jv._descendre(); a.queue_free(); Campagne.garder(); entrer(k, i)
## sortir au volant, depuis le garage où l'on est
func partir(i: int) -> void:
	var k := parc().k if parc() else str(jv.V.garage[i].get("ou", "")); if jv.V.garage[i].get("four", false): jv.dire("Elle est à la fourrière", "bad"); return
	if jv.menu.id: jv.fermer()
	jv.noir(func():
		if jv.piece: jv._dehors(jv.bat)
		jv.sortir_auto(i, k, false); if jv.mienne: jv.monter(jv.mienne); jv.garder())
func sur_pont(i: int) -> void: jv.fermer(); jv.noir(func(): pont = i; parc().levee = 0.0; remplir(); jv.j.poser(jv.piece.o + parc().pont + Vector3(3.6, 0, 0.8), -PI / 2))
func descendre_pont() -> void: jv.noir(func(): pont = -1; remplir())
func prix_vente(i: int) -> float: var q: Dictionary = jv.V.garage[i]; return roundf((Auto.CAT[q.m][1] * (0.22 if q.get("vole", false) else 0.55) * (0.4 + 0.6 * q.get("etat", 1.0)) + Tuning.valeur(q) * 0.45) / 10.0) * 10.0
func vendre(i: int) -> bool:
	var x := prix_vente(i); if jv.V.garage[i].get("four", false): return false
	if jv.mienne_i == i and jv.mienne:
		if jv.auto == jv.mienne: return false
		jv.mienne.queue_free(); jv.mienne = null; jv.mienne_i = -1
	jv.V.garage.remove_at(i); if jv.mienne_i > i: jv.mienne_i -= 1
	jv.V.auto = jv.mienne_i; if pont == i: pont = -1
	elif pont > i: pont -= 1
	Empire.sale(x); jv.sons.jouer("billets"); jv.garder(); return true

# ───── le tuning : la voiture devant soi change pendant qu'on choisit
func tuner(i: int) -> void: angle = 0.5; but = 0.7; jv.ouvrir("tuning", {"i": i, "o": "tout"})
func voiture(i: int) -> Auto:
	if parc() and pont == i and is_instance_valid(parc().sur): return parc().sur
	return jv.mienne if jv.mienne_i == i and is_instance_valid(jv.mienne) and jv.mienne and jv.piece == null else null
## montrer une pièce sans la payer ; vide : revenir à ce qui est à soi
func montrer(i: int, X := {}, c := "") -> void:
	var a := voiture(i); var q: Dictionary = jv.V.garage[i]; if a == null or X.is_empty() and c == "" and not essai: return
	essai = not X.is_empty() or c != ""; var T: Dictionary = q.get("tun", {}).duplicate(); T.merge(X, true); if c: T.peint = true
	a.prep = int(q.get("prep", 0)); a.tuner(T, c if c else q.c)
func applique(i: int) -> void: var a := voiture(i); essai = false; if a: a.prep = int(jv.V.garage[i].get("prep", 0)); a.tuner(jv.V.garage[i].get("tun", {}), jv.V.garage[i].c)
const VUE := {"ail": 2.5, "echap": 2.75, "kit": 0.55, "capot": 0.35, "jan": 1.25, "cjan": 1.25, "bas": 1.35, "neon": 0.95, "vit": 0.8, "deco": 0.9, "fin": 0.75, "tout": 0.7, "mec": 0.5}
func _camera(dt: float) -> void:
	if jv.menu.id != "tuning" or jv.menu.arg == null:
		if _pose: _pose = false; if jv.auto == null: jv.j.cam.make_current()
		return
	var a := voiture(jv.menu.arg.i); if a == null: return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): but += Input.get_last_mouse_velocity().x * dt * 0.006
	angle = lerp_angle(angle, but, 1 - exp(-dt * 3.0)); var s := a.t(); var r: float = maxf(s.z * 0.5 + (2.9 if not a.est_moto() else 2.1), 2.6); if jv.piece: r = minf(r, 5.0)
	var f := angle + a.rotation.y; var c := a.global_position + Vector3(0, s.y * 0.45, 0); var o := c + Vector3(sin(f) * r, 0.75 + 0.15 * sin(jv.vie.t * 0.3), cos(f) * r)
	if parc(): var P := parc(); o.x = clampf(o.x, P.o.x - P.W / 2 + 0.35, P.o.x + P.W / 2 - 0.35); o.z = clampf(o.z, P.o.z - P.L / 2 + 0.35, P.o.z + P.L / 2 - 0.35)
	jv.camA.global_position = o; jv.camA.look_at(c); jv.camA.fov = 58; jv.camA.rotate_y(-0.40); if not _pose: _pose = true; jv.camA.make_current()
