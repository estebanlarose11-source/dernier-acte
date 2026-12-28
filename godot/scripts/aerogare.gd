class_name Aerogare extends Node3D
## Ce qui vit à l'aéroport : les voyageurs (assis, pressés, au téléphone), les avions qui se posent et décollent, et les artistes qu'on vient chercher (règles : vols.gd).
const ZONES := ["terminal", "jetee", "gare", "satellite", "sous", "hotel", "chambres"]
const RDV := Vector2(250, 121)            # le hall du Terminal 2, près des portes du viaduc
const CHANTIER := ["Construction_Male_02", "Construction_Male_04", "Construction_Female_01", "Construction_Male_07"]
const DIT := ["Merci d’être là. J’ai cru que j’allais devoir prendre un taxi.", "C’est grand, ici. Je connais déjà la chanson, la scène, tout. Il me manquait la ville.", "J’ai relu le contrat dans l’avion : ma loge, mes horaires, mon billet de retour. Ça me va.", "Tu conduis toujours comme ça ?", "Je garde mes papiers sur moi, c’est la règle. Sandro est d’accord.", "On m’a dit que le public du Rubis était bon. On verra ce soir.", "Je répète à dix-huit heures. On sera à l’heure ?"]
var jv: JeuVille
var aero: Aeroport
var avec: Array = []                      # ceux qui me suivent : {v, n, etat, sat, t, dit, yaw}
var traces: Array = []                    # mes derniers pas : [position, étage]
var valises: Array = []
var g := RandomNumberGenerator.new()
var _t := 0.0
func _init(v: JeuVille, a: Aeroport) -> void: jv = v; aero = a; name = "Aerogare"; g.randomize()

# ───── où peut-on marcher
static func libre(x: float, z: float, r: float, n: int) -> bool:
	var i := floori(x / Aeroport.M); var j := floori(z / Aeroport.M)
	for a in range(i - 1, i + 2): for b in range(j - 1, j + 2): for m in Aeroport._murs.get(Vector3i(a, b, n), []): if x > m[0] - r and x < m[2] + r and z > m[1] - r and z < m[3] + r: return false
	return true
static func droit(a: Vector2, b: Vector2, n: int) -> bool:   # une ligne sans mur ni marche
	var k := maxi(1, int(a.distance_to(b) / 0.7)); var s: String = Aeroport.NOMS[n]; var h := Aeroport._haut(a.x, a.y, s)
	for i in range(1, k + 1):
		var p := a.lerp(b, float(i) / k); var y1 := Aeroport._haut(p.x, p.y, s)
		if absf(y1 - h) > 0.25: return false
		h = y1
	var L := []; var u := Rect2(a, Vector2.ZERO).expand(b).grow(0.45); var i0 := floori(u.position.x / Aeroport.M) - 1; var i1 := floori(u.end.x / Aeroport.M) + 1; var j0 := floori(u.position.y / Aeroport.M) - 1; var j1 := floori(u.end.y / Aeroport.M) + 1
	for x in range(i0, i1 + 1): for z in range(j0, j1 + 1): for m in Aeroport._murs.get(Vector3i(x, z, n), []): if m[0] < u.end.x and m[2] > u.position.x and m[1] < u.end.y and m[3] > u.position.y: L.append(m)
	for i in range(k + 1): var p := a.lerp(b, float(i) / k); for m in L: if p.x > m[0] - 0.45 and p.x < m[2] + 0.45 and p.y > m[1] - 0.45 and p.y < m[3] + 0.45: return false
	return true

# ───── les voyageurs : de vrais passants (on peut leur parler, les voler, se battre)
func peupler(vie: Vie) -> void:
	var but := vie._nb([20, 32, 46]); var debut := vie.t < 3.0
	for i in (70 if debut else 5): if vie.gens.size() + vie.fant_gens < but: _voyageur(vie, debut)
func _voyageur(vie: Vie, debut: bool) -> void:
	var n := Aeroport.NOMS.find(Aeroport.niv); var o := Aeroport.local(vie.moi); var a := g.randf() * TAU; var p := Vector2(o.x, o.z) + Vector2.from_angle(a) * g.randf_range(5.0 if debut else 20.0, 58.0); var x := {}; var nv: String = Aeroport.niv
	if g.randf() < 0.42:   # sur un banc
		var B: Array = Aeroport._assis.get(Vector3i(floori(p.x / Aeroport.M), floori(p.y / Aeroport.M), n), []); if B.is_empty(): return
		var b: Array = B[g.randi() % B.size()]; var r := Basis(Vector3.UP, b[3]); var s := r * Vector3([-0.62, 0.0, 0.62][g.randi() % 3], 0, 0.04); p = Vector2(b[1] + s.x, b[2] + s.z); x = {"assis": true, "yaw": b[3] + PI}
	else:
		var z := Aeroport.zone_l(p.x, p.y, nv); var dedans_: bool = z and ZONES.any(func(k): return (z[4] as String).begins_with(k)); if z and not dedans_: return
		if not z:   # dehors : les agents près des avions, ou le trottoir du viaduc
			if nv != "ville": return
			if Aeroport._haut(p.x, p.y, nv) < 5.0:
				var A: Array = Aeroport.D.avions.filter(func(q): return absf(q[1] - p.x) < 26 and absf(q[2] - p.y) < 26); if A.is_empty(): return
				var v: Array = A[0]; var c := Vector2.from_angle(g.randf() * TAU) * g.randf_range(8, 14); p = Vector2(v[1], v[2]) + c; x = {"agent": true, "yaw": atan2(c.x, c.y)}
			elif g.randf() < 0.6: return
		if not libre(p.x, p.y, 0.5, n): return
	var w := Aeroport.monde(p.x, 0, p.y); w.y = Aeroport.hauteur(w.x, w.z, nv); if w.distance_to(Vector3(vie.moi.x, w.y, vie.moi.z)) < (3.0 if debut else 14.0) or vie._sous_les_yeux(w, 16.0) or vie.gens.any(func(q): return q.n.position.distance_to(w) < 0.9): return
	var h: Perso; if x.has("agent"): var m: String = CHANTIER[g.randi() % 4]; h = Perso.new(m); h.set_meta("mod", m); h.equiper(null); vie.add_child(h)
	else: h = vie._quelqu_un()
	h.visible = true; h.position = w; var yaw: float = x.get("yaw", g.randf() * TAU); var q := {"n": h, "b": Vector2i.ZERO, "k": 0, "s": 1, "v": g.randf_range(0.95, 1.45), "terre": 0.0, "fuit": 0.0, "yaw": yaw, "dec": 0.0, "id": Vie.neuf(), "mod": h.get_meta("mod"), "aero": nv, "attente": g.randf_range(0, 9), "an": ["", "", "phone", ""][g.randi() % 4]}
	if x.has("assis"): q.assis = true
	if x.has("agent"): q.agent = true; q.an = ["work", "", "talk"][g.randi() % 3]
	elif not x.has("assis") and g.randf() < 0.6 or x.has("assis") and g.randf() < 0.4: _valise(h, x.has("assis"))
	vie.gens.append(q)
static var _scenes := {}
func _valise(h: Node3D, assis := false) -> void:
	var k: String = ["x_aero_valise_rouge", "x_aero_valises_bleues", "x_rue_valise"][g.randi() % 3]; if not _scenes.has(k): _scenes[k] = load("res://assets/aeroport/%s.scn" % k)
	var n: Node3D = _scenes[k].instantiate(); n.name = "valise"; var c: Node = h.get_node_or_null("valise"); if c: c.free()
	h.add_child(n); n.position = Vector3(0.62, 0, 0.1) if assis else Vector3(0.36, 0.0, -0.42); n.rotation.y = g.randf_range(-0.2, 0.2)
static func y(q: Dictionary, p: Vector3) -> float: return Aeroport.hauteur(p.x, p.z, q.aero) if q.has("aero") and Aeroport.dans(p.x, p.z) else Ville.sol(p.x, p.z)
func vivre(q: Dictionary, dt: float) -> void:   # appelé par Vie à la place de la marche en ville
	var n: Perso = q.n; var p := n.position; var e := jv.vie.dist(p); var mv := 0.0; var an: String = q.an
	if q.fuit > 0: q.fuit -= dt; q.erase("assis"); q.erase("agent"); q.attente = 0.0; an = ""
	if q.has("assis"): n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": "assis", "mv": 0.0}, dt, e > 34); return
	if q.has("agent"): n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": an, "mv": 0.0}, dt, e > 34); return
	if q.has("va"):
		var d := Vector3(q.va.x - p.x, 0, q.va.z - p.z); mv = 4.4 if q.fuit > 0 else q.v
		if d.length() < 0.35: q.erase("va"); q.attente = g.randf_range(1.5, 14.0); q.an = ["", "phone", "", "talk", ""][g.randi() % 5]; mv = 0.0
		else: d = d.normalized(); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 7)); p += d * mv * dt; an = ""
	else:
		q.attente -= dt
		if q.attente <= 0:
			q.attente = 0.4; var o := Aeroport.local(p); var k := Aeroport.NOMS.find(q.aero)
			for i in 2:
				var a: float = q.yaw + PI + g.randf_range(-2.2, 2.2); var c := Vector2(o.x, o.z) + Vector2(sin(a), cos(a)) * g.randf_range(5, 26); var z := Aeroport.zone_l(c.x, c.y, q.aero); if q.aero == "ville" and z.is_empty() and Aeroport._haut(c.x, c.y, "ville") < 5.0: continue
				if droit(Vector2(o.x, o.z), c, k): q.va = Aeroport.monde(c.x, 0, c.y); break
	p.y = Aeroport.hauteur(p.x, p.z, q.aero); n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": an, "mv": mv}, dt, e > 34)

# ───── les artistes à aller chercher
func rdv(i := 0) -> Vector3: var p := Aeroport.monde(RDV.x + i * 2.2, 0, RDV.y); p.y = Aeroport.hauteur(p.x, p.z); return p
func depose() -> Vector3: return Vector3(3850, 6.8, 502)   # le viaduc, devant les portes du Terminal 2
var la := {}                              # id -> celui qui attend dans le hall
func _attente() -> void:
	var L := Vols.attendent() if Nuits.a_moi("rubis") and jv.piece == null and jv.ici().distance_to(rdv()) < 95.0 else []; var V := {}; for v in L: V[v.id] = v
	for k in la.keys(): if not V.has(k): la[k].queue_free(); la.erase(k)
	for k in V:
		if la.has(k): continue
		var h := Perso.new(V[k].q.mod); h.femme = "Female" in V[k].q.mod; h.equiper(null); add_child(h); h.position = rdv(la.size()); _valise(h); la[k] = h
func reperes() -> Array:   # pour la carte et l'écran
	var L := [[Aeroport.monde(560, 0, 98), "✈", Color("6fb0e8"), "Aéroport du Pont Aérien", "aeroport"]]
	if Nuits.a_moi("rubis"): for v in Vols.attendent(): L.append([rdv(), "♥", Color("ff9ac0"), "%s t’attend, vol %s" % [v.q.n, v.vol], "vol_" + str(v.id)])
	return L
func actions(p: Vector3, L: Array) -> void:
	for k in la:
		var v := Vols.de(k); var d: float = la[k].position.distance_to(p); if v and d < 3.0: L.append(JeuVille._a("artiste", "Accueillir %s" % v.q.n, d * 0.5, 0.25, func(): jv.ouvrir("artiste", k)))
	for a in avec:
		var d: float = a.n.position.distance_to(p); if a.etat == "suit" and d < 2.2: L.append(JeuVille._a("artiste", "Parler à %s" % a.v.q.n, d + 0.8, 0.25, func(): jv.ouvrir("artiste", a.v.id)))
func emmener(id: String) -> void:
	var v := Vols.de(id); if v.is_empty() or v.etat == "route": return
	v.etat = "route"; v.qui = Reseau.moi_i; v.pris = Empire.temps(); var h: Perso = la.get(id); la.erase(id); if h == null: h = Perso.new(v.q.mod); h.equiper(null); add_child(h); h.position = rdv(); _valise(h)
	avec.append({"v": v.duplicate(true), "n": h, "etat": "suit", "sat": 85.0, "t": 0.0, "yaw": h.rotation.y, "dit": 0, "loin": 0.0}); traces = [[jv.j.position, Aeroport.niv]]; jv.guide.aller(_porte(), "Le Rubis"); Campagne.garder(); jv.dire("%s te suit. Emmène-la au Rubis" % v.q.n if "Female" in v.q.mod else "%s te suit. Emmène-le au Rubis" % v.q.n, "or")
func laisser(id: String, retour: bool) -> void:   # rien ne l'oblige : elle repart, ou attend quelqu'un d'autre
	for a in avec.duplicate(): if a.v.id == id: _oter(a)
	var v := Vols.de(id); if v.is_empty(): return
	if retour: Vols.repartir(v, "Son billet de retour était prêt, comme promis.")
	else: v.etat = "vol"; Campagne.garder()
func _oter(a: Dictionary) -> void: avec.erase(a); if is_instance_valid(a.n): a.n.queue_free()
func _porte() -> Vector3: return jv.ville.lieux.rubis.porte if jv.ville.lieux.has("rubis") else Vector3.ZERO
## ce qu'il y a à faire, pour l'écran
func objectif() -> String:
	if avec: var a: Dictionary = avec[0]; return "Emmène %s au Rubis. %s" % [a.v.q.n, "Tout va bien à l’arrière" if a.sat > 70 else ("On commence à s’inquiéter à l’arrière" if a.sat > 35 else "Ralentis, ou tu vas finir le trajet seul")] if a.etat == "bord" else ("Le Rubis est juste là : descends" if _pres(a.n.position) else "Retourne à ta voiture, %s te suit" % a.v.q.n)
	if not Nuits.a_moi("rubis"): return ""
	var L := Vols.attendent(); if L: return "Va chercher %s au Terminal 2, vol %s" % [L[0].q.n, L[0].vol]
	return ""
func choc(f: float) -> void: for a in avec: if a.etat == "bord": a.sat = maxf(0.0, a.sat - f * 1.5); if f > 6.0: jv.dire("« %s »" % ["Doucement !", "Tu veux nous tuer ?", "Ma valise !"][g.randi() % 3], "bad")
func pas(dt: float) -> void:
	_t -= dt; if _t <= 0: _t = 0.4; _attente()
	for k in la: var h: Perso = la[k]; var d := jv.ici() - h.position; h.vivre({"x": h.position.x, "y": h.position.y, "z": h.position.z, "yaw": atan2(d.x, d.z) if d.length() < 9 else PI, "an": "" if d.length() < 9 else "phone", "mv": 0.0}, dt, d.length() > 34)
	_voler(dt); if avec.is_empty(): return
	var au: Auto = jv.auto if jv.passe < 0 else jv.coop.auto_de(jv.passe)
	if jv.piece == null and au == null: var m: Vector3 = jv.j.position; if traces.is_empty() or traces[-1][0].distance_to(m) > 0.7: traces.append([m, Aeroport.niv if Aeroport.dans(m.x, m.z) else ""]); if traces.size() > 160: traces.pop_front()
	for i in range(avec.size() - 1, -1, -1): _suivre(avec[i], i, au, dt)
func _suivre(a: Dictionary, i: int, au: Auto, dt: float) -> void:
	var n: Perso = a.n; var p := n.position
	if a.etat == "bord":
		n.visible = false
		if au == null: a.etat = "suit"; n.visible = true; var c := Basis(Vector3.UP, jv.j.lacet) * Vector3(0.9 + 0.6 * i, 0, 0); n.position = jv.j.position + c; n.position.y = Ville.sol(n.position.x, n.position.z); traces = [[n.position, ""], [jv.j.position, ""]]; _arrive(a); return
		var v := au.vit.length(); n.position = au.position; a.t += dt; if jv.vie.etoiles: a.sat = maxf(0.0, a.sat - dt * 0.7 * jv.vie.etoiles)
		if v > 47.0: a.sat = maxf(0.0, a.sat - dt * 0.8)
		elif v > 5.0: a.sat = minf(100.0, a.sat + dt * 0.05 * (1 + Auto.CAT[au.modele][5]))
		if a.t > 14.0 + a.dit * 24.0 and a.dit < DIT.size(): jv.dire("%s : « %s »" % [a.v.q.n, DIT[a.dit] if a.dit != 3 or a.sat < 80 else "Tu conduis bien. On m’avait prévenue du contraire." if n.femme else "Tu conduis bien. On m’avait prévenu du contraire."]); a.dit += 1
		if a.sat <= 4.0 and v < 1.0: n.visible = true; avec.erase(a); n.queue_free(); Vols.repartir(a.v, "« Je ne monte pas avec des fous. »"); return
		if v < 1.2 and _pres(p): a.etat = "suit"; n.visible = true; var c := Basis(Vector3.UP, au.cap) * Vector3(-au.t().x / 2 - 0.6, 0, 0); n.position = au.position + c; n.position.y = Ville.sol(n.position.x, n.position.z); jv.sons.jouer("porte"); _arrive(a)
		return
	var but := p; var mv := 0.0
	if a.etat == "entre":
		but = _porte(); if p.distance_to(but) < 1.6: avec.erase(a); n.queue_free(); return
	elif au:
		if au.est_moto():
			if a.t <= 0: a.t = 6.0; jv.dire("« Sur une moto, avec ma valise ? Trouve une voiture. »", "aide")
		else:
			but = au.position + Basis(Vector3.UP, au.cap) * Vector3(-au.t().x / 2 - 0.5, 0, 0)
			if p.distance_to(but) < 1.3 and au.vit.length() < 1.5: a.etat = "bord"; a.t = 0.0; jv.sons.jouer("porte"); jv.dire("%s monte. Conduis doucement" % a.v.q.n, "or"); return
			if au.vit.length() < 1.5 and p.distance_to(but) < 9.0: a.pousse = a.get("pousse", 0.0) + dt
			if a.get("pousse", 0.0) > 5.0: n.position = but; a.pousse = 0.0; return   # coincée derrière un poteau
		a.t -= dt
	elif jv.piece == null:
		a.pousse = 0.0; var L := traces.filter(func(q): return true); var k := -1; for z in L.size(): if L[z][0].distance_to(p) < 1.4: k = z
		var s: float = jv.j.position.distance_to(p); if s > 2.0 + i * 1.1: but = L[mini(k + 1, L.size() - 1)][0] if L else jv.j.position
	var d := Vector3(but.x - p.x, 0, but.z - p.z)
	if d.length() > 0.25: mv = 4.2 if p.distance_to(jv.ici()) > 7.0 and a.etat != "entre" else 1.6; d = d.normalized(); a.yaw = lerp_angle(a.yaw, atan2(d.x, d.z), 1 - exp(-dt * 9)); p += d * mv * dt
	var nv := ""; for q in traces: if q[0].distance_to(p) < 2.5: nv = q[1]
	p.y = Aeroport.hauteur(p.x, p.z, nv if nv else Aeroport.niv) if Aeroport.dans(p.x, p.z) else Ville.sol(p.x, p.z); n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": a.yaw, "an": "", "mv": mv}, dt, false)
	var e := p.distance_to(jv.ici()); a.loin = a.loin + dt if e > 60.0 else 0.0
	if a.loin > 3.0 and Aeroport.dans(p.x, p.z) and absf(p.y - jv.ici().y) > 2.0 and e < 200 and traces: n.position = traces[-1][0]; a.loin = 0.0
	elif a.loin > 30.0: _oter(a); Vols.etat(a.v.id, "vol"); jv.dire("Tu as perdu %s. Un taxi la ramène au Terminal 2" % a.v.q.n if n.femme else "Tu as perdu %s. Un taxi le ramène au Terminal 2" % a.v.q.n, "bad")
	elif a.etat == "suit" and au == null: _arrive(a)
func _pres(p: Vector3) -> bool: var o := _porte(); return Vector2(o.x - p.x, o.z - p.z).length() < 26.0
func _arrive(a: Dictionary) -> void:
	if a.etat != "suit" or not _pres(a.n.position): return
	a.etat = "entre"; Vols.pres_du_club(a.v, a.sat); Progression.gain("club", "", clampf(a.sat / 100.0, 0.2, 1.0)); jv.sons.jouer("ok"); jv.dire("%s : « %s »" % [a.v.q.n, "C’est exactement ce qu’on m’avait promis. Merci pour la route." if a.sat > 65 else ("On est arrivés, c’est déjà ça." if a.sat > 30 else "Plus jamais dans ta voiture.")], "or" if a.sat > 30 else "bad"); jv.garder()

# ───── un avion : il se pose, fait demi-tour, remonte la piste et redécolle vers la ville
var avion: Node3D
var vol := 0.0
var _son: AudioStreamPlayer3D
const PISTE := -170.0
static func trajet(t: float) -> Array:   # position, cap, cabré ; tout est en secondes
	if t < 40: var u := t / 40.0; return [Vector3(7760 - 2860 * u, 1.6 + 235.0 * (1 - u) ** 1.35, PISTE), -PI / 2, 0.03 + 0.05 * u]
	t -= 40
	if t < 45: return [Vector3(4900 - 72 * t + 0.70 * t * t, 1.6, PISTE), -PI / 2, 0.08 * maxf(0, 1 - t / 5)]
	t -= 45; var x0 := 4900 - 72 * 45 + 0.70 * 2025.0
	if t < 14: var a := t / 14.0 * PI; return [Vector3(x0 - sin(a) * 22, 1.6, PISTE - 22 + cos(a) * 22), -PI / 2 - a, 0.0]
	t -= 14; var L := 5230 - x0
	if t < L / 19.0: return [Vector3(x0 + t * 19, 1.6, PISTE - 44), PI / 2, 0.0]
	t -= L / 19.0
	if t < 14: var a := t / 14.0 * PI; return [Vector3(5230 + sin(a) * 22, 1.6, PISTE - 22 - cos(a) * 22), PI / 2 - a, 0.0]
	t -= 14
	if t < 8: return [Vector3(5230, 1.6, PISTE), -PI / 2, 0.0]
	t -= 8; var d := 1.35 * t * t if t < 29 else 1.35 * 841 + 78.3 * (t - 29); var h := maxf(0, t - 28); return [Vector3(5230 - d, 1.6 + 0.42 * h * h if h < 12 else 1.6 + 60.5 + 10.1 * (h - 12), PISTE), -PI / 2, minf(0.17, h * 0.05)]
const CYCLE := 330.0
func _voler(dt: float) -> void:
	vol = fmod(vol + dt, CYCLE); var d := Vector2(jv.ici().x - 3000, jv.ici().z).length(); var voir: bool = jv.piece == null and jv.ici().x > -1500 and d < 4600
	if not voir: if avion: avion.queue_free(); avion = null
	if not voir: return
	if avion == null: avion = (load("res://assets/aeroport/x_aero_avion.scn") as PackedScene).instantiate(); add_child(avion); _son = AudioStreamPlayer3D.new(); _son.stream = jv.sons.flux("b_tunnel").duplicate(); _son.stream.loop = true; _son.bus = "Sons"; _son.unit_size = 60; _son.max_distance = 1500; avion.add_child(_son); _son.play()
	var q := trajet(vol); var s: Vector3 = trajet(minf(vol + 0.1, CYCLE))[0] - q[0]; avion.position = q[0]; avion.rotation = Vector3(-q[2], q[1], 0); _son.volume_db = -6.0 if s.length() > 4.0 else -20.0; _son.pitch_scale = 1.35 if vol > 200 else 1.05; avion.visible = q[0].x > -4500
