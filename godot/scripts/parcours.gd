class_name Parcours extends Node3D
## Jouer au golf : on se place à un départ, on vise à la souris, on change de club à la molette, et trois clics font le coup (élan, force, précision).
## La balle vole avec le vent, rebondit et roule selon le sol (Golf.sorte), s'enfonce dans le sable, se perd dans l'eau et suit la pente du green jusqu'au trou.
const CLUBS := [   # nom, portée en mètres, angle d'envol en degrés
	["Driver", 225.0, 13.0], ["Bois 3", 195.0, 16.0], ["Fer 5", 160.0, 23.0], ["Fer 7", 130.0, 31.0], ["Fer 9", 102.0, 40.0], ["Wedge", 72.0, 50.0], ["Sandwedge", 42.0, 57.0], ["Putter", 22.0, 0.0]]
const PUTTER := 7
const PRIX := 60.0             # une partie, le jour (la nuit, personne ne regarde)
const CARTE := 25000.0         # carte de membre : on joue sans payer
const SERIES := [["Clubs de location", 0.0], ["Série du club", 2400.0], ["Série forgée", 9500.0], ["Série du champion", 28000.0]]   # plus droit, un peu plus loin
const RIVAL := "Édouard"
const MISES := [0.0, 500.0, 2000.0, 10000.0]
const FREIN := {0: 3.6, 1: 2.2, 2: 0.62, 3: 14.0, 4: 0.9, 5: 1.2, 6: 9.0}      # ce que le sol prend à la balle qui roule (m/s²)
const REBOND := {0: 0.20, 1: 0.34, 2: 0.26, 3: 0.0, 4: 0.62, 5: 0.30, 6: 0.0}
const SOLS := {0: "Herbe haute", 1: "Allée", 2: "Green", 3: "Bunker", 4: "Chemin", 5: "Départ", 6: "Eau"}
const PERTE := {0: 0.80, 1: 0.97, 2: 0.97, 3: 0.55, 4: 0.9, 5: 1.0, 6: 0.5}     # force du coup selon où l'on est
const R := 0.028
var jv: JeuVille
var etat := ""                 # "", vise, elan, force, frappe, vol, fini
var n := 0                     # le trou en cours
var coups := 0
var marque: Array = []         # [trou, coups, coups d'Édouard]
var mise := 0.0
var club := 0
var a := 0.0                   # où l'on vise
var x := 0.0                   # la jauge : 0 au repos, 1 à fond
var force := 0.0
var ecart := 0.0
var b := Vector3.ZERO
var av := Vector3.ZERO         # d'où le coup est parti
var vb := Vector3.ZERO
var vole := false
var vent := Vector2.ZERO
var balle: MeshInstance3D
var cible: MeshInstance3D
var trace: MeshInstance3D
var ec: Control
var mot := ""
var tm := 0.0
var _t := 0.0
var _haut := 0.0
var _arret := 0.0
var _pts := PackedVector3Array()
var _cam := Transform3D()
var _tiers := false
var _attente: Array = []       # les golfeurs du jour
var _tg := 0.0

func _init(v: JeuVille) -> void: jv = v; name = "Parcours"
static func V() -> Dictionary:
	var g := Membres.G(); if not g.has("jeu"): g.jeu = {"record": 0, "trous": {}, "serie": 0, "carte": false, "gains": 0.0, "parties": 0}
	return g.jeu
func en_cours() -> bool: return etat != ""
static func plat(p: Vector3) -> Vector2: return Vector2(p.x, p.z)
func reste() -> float: return plat(b).distance_to(plat(Golf.trou(n)))
func sol() -> int: return Golf.sorte(b.x, b.z)
static func total(M: Array, k := 1) -> int:
	var s := 0; for q in M: s += int(q[k])
	return s
static func pars(M: Array) -> int:
	var s := 0; for q in M: s += Golf.par(int(q[0]))
	return s
static func signe(d: int) -> String: return "par" if d == 0 else "%+d" % d
static func nom_score(c: int, p: int) -> String: return "Trou en un !" if c == 1 else {-3: "Albatros !", -2: "Eagle !", -1: "Birdie !", 0: "Par", 1: "Bogey", 2: "Double bogey"}.get(c - p, "%d au-dessus" % (c - p))

# ───── les gestes
func actions(p: Vector3, A: Array) -> void:
	if en_cours():
		if etat == "fini": A.append(JeuVille._a("golf_suite", "Aller au trou %d" % (n + 2) if n < Golf.n_trous() - 1 and marque.size() < Golf.n_trous() else "Rendre la carte", 0.1, 0.2, suite))
		elif etat == "vise": A.append(JeuVille._a("golf_fin", "Ranger les clubs", 0.5, 0.9, quitter))
		return
	if jv.vie.etoiles or not Golf.dans(p.x, p.z): return
	for i in Golf.n_trous():
		var e := Golf.depart(i).distance_to(p)
		if e < 6.5: A.append(JeuVille._a("golf_%d" % i, "Jouer au golf : trou %d, par %d, %d m" % [i + 1, Golf.par(i), int(Golf.D.trous[i].m)], 0.6 + e * 0.1, 0.3, func(): jv.ouvrir("golf", "depart%d" % i)))
func prix() -> float: return 0.0 if V().carte or not Clubhouse.ouvert() else PRIX
func commencer(i: int, m := 0.0) -> bool:
	if en_cours() or m > 0 and Campagne.C.argent < m: return false
	if prix() > 0 and not Empire.payer(prix()): return false
	if ec: finir(false)
	mise = m; Campagne.C.argent -= m; marque = []; V().parties += 1; jv.fermer(); jv.armes.ranger(); _tiers = jv.j.tiers; jv.hud.pan.t = 0.0; ec = Control.new(); ec.set_anchors_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; ec.draw.connect(_dessine); jv.hud.add_child(ec)
	balle = MeshInstance3D.new(); balle.mesh = _boule(); _dit = []; add_child(balle)
	cible = MeshInstance3D.new(); var o := TorusMesh.new(); o.inner_radius = 0.90; o.outer_radius = 1.0; o.rings = 40; o.ring_segments = 6; cible.mesh = o; var mc := StandardMaterial3D.new(); mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mc.albedo_color = Color(1.0, 0.86, 0.35, 0.9); mc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mc.no_depth_test = true; o.material = mc; add_child(cible)
	trace = MeshInstance3D.new(); trace.mesh = ImmediateMesh.new(); var mr := StandardMaterial3D.new(); mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mr.vertex_color_use_as_albedo = true; mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; trace.material_override = mr; add_child(trace)
	_au_trou(i); _cam = jv.j.cam.global_transform.orthonormalized(); jv.camA.global_transform = _cam; jv.camA.make_current(); jv.sons.cam = jv.camA
	if not jv.V.vu.has("golf_jeu"): jv.V.vu.golf_jeu = 1; jv.hud.conseil("Souris : viser. Molette : changer de club. Trois clics pour frapper : un pour lancer l’élan, un pour la force, un quand l’aiguille repasse dans le blanc. Clic droit : voir le drapeau.", 14.0)
	if jv.coop.actif(): jv.coop.dit("golf", [n, 0])
	return true
static func _boule() -> SphereMesh: var s := SphereMesh.new(); s.radius = R; s.height = R * 2; var mt := StandardMaterial3D.new(); mt.albedo_color = Color.WHITE; mt.roughness = 0.4; mt.emission_enabled = true; mt.emission = Color.WHITE; mt.emission_energy_multiplier = 0.35; s.material = mt; return s
func _au_trou(i: int) -> void:
	n = i; coups = 0; b = Golf.depart(i); b.y += R; vent = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 5.5); _viser(); a = float(Golf.D.trous[i].dep); jv.hud.carte("Trou %d" % (i + 1), "Par %d, %d mètres" % [Golf.par(i), int(Golf.D.trous[i].m)], "Partie contre %s" % RIVAL if mise > 0 else "")
func _viser() -> void:   # devant la balle, prêt à taper
	var d := plat(Golf.trou(n)) - plat(b); a = atan2(d.x, d.y); etat = "vise"; x = 0.0; force = 0.0; _haut = 0.0; club = PUTTER if sol() == Golf.GREEN else _choix(d.length()); _pts.clear(); (trace.mesh as ImmediateMesh).clear_surfaces(); _placer()
func _choix(d: float) -> int:
	if sol() == Golf.SABLE and d < 90: return 6
	for i in range(PUTTER - 1, -1, -1): if portee(i) >= d: return maxi(i, 0 if sol() == Golf.DEPART else 1)
	return 0 if sol() == Golf.DEPART else 1
func portee(c: int) -> float: return CLUBS[c][1] * (1.0 if c == PUTTER else (1.0 + 0.03 * int(V().serie)) * PERTE[sol()])
func _placer() -> void:   # le golfeur est à côté de la balle, l'épaule gauche vers le trou
	var y := a - PI / 2; var f := Vector3(sin(y), 0, cos(y)); var p := b - f * (0.70 if club != PUTTER else 0.50); p.y = Dehors.terrain(p.x, p.z); jv.sorties._fixer(p, y, "putt" if club == PUTTER else "golf"); jv.j.tiers = true; jv.j.corps.visible = true
func quitter() -> void: finir(false)
func suite() -> void:
	if n < Golf.n_trous() - 1 and marque.size() < Golf.n_trous(): jv.noir(_au_trou.bind(n + 1))
	else: finir(true)

# ───── la souris
func tourner(d: Vector2) -> void: if etat == "vise": a -= d.x * 0.0011 * (0.45 if club == PUTTER else 1.0); _haut = clampf(_haut - d.y * 0.004, -0.6, 2.5); _placer()
func roue(s: int) -> void: if etat == "vise": club = clampi(club + s, 0, PUTTER); jv.sons.jouer("clic", null, -8); _placer()
func cliquer() -> void:
	match etat:
		"vise": etat = "elan"; x = 0.0
		"elan": if x > 0.06: force = x; etat = "force"
		"force": ecart = x; _frapper()

func _frapper() -> void:
	etat = "frappe"; _t = 0.0; jv.j.lev = 0.0
func _partir() -> void:   # le club touche la balle
	coups += 1; etat = "vol"; av = b; _arret = 0.0; var s := int(V().serie); var e := ecart * (1.0 - 0.17 * s) * (1.35 if sol() in [Golf.ROUGH, Golf.SABLE] else 1.0); var u := a - e * (0.55 if club != PUTTER else 0.16); var d := Vector3(sin(u), 0, cos(u)); _pts = PackedVector3Array([b])
	if club == PUTTER: vb = d * sqrt(2.0 * FREIN[Golf.GREEN] * maxf(0.1, portee(PUTTER) * force * force)); vole = false; jv.sons.jouer("clic", b, 2)
	else:
		var t := deg_to_rad(CLUBS[club][2]); vb = (d * cos(t) + Vector3.UP * sin(t)) * sqrt(maxf(1.0, portee(club) * force * (1.0 - 0.25 * absf(ecart))) * 9.8 / sin(2.0 * t)); vole = true; b.y += 0.03; jv.sons.jouer("impact_1", b, 1); jv.sons.jouer("clic", b, 4)
## un pas de la balle ; renvoie vrai quand elle est arrêtée (etat dit où)
func avancer(dt: float) -> String:
	var g := Dehors.terrain(b.x, b.z) + R
	if vole:
		vb.y -= 9.8 * dt; vb.x += vent.x * 0.16 * dt; vb.z += vent.y * 0.16 * dt; b += vb * dt; g = Dehors.terrain(b.x, b.z) + R
		var tr := Dehors.tronc(b.x, b.z, 0.1)
		if tr != Vector2.ZERO and b.y - g < 7.0: var no := Vector3(tr.x, 0, tr.y).normalized(); b += Vector3(tr.x, 0, tr.y); vb = vb.bounce(no) * 0.35 if vb.dot(no) < 0 else vb; jv.sons.jouer("impact_2", b)
		var c := Golf.centre(); if absf(b.x - c.x) < 33.0 and absf(b.z - c.z) < 13.0 and b.y < c.y + 8.0: vb = Vector3(-vb.x, vb.y, -vb.z) * 0.3; b -= Vector3(signf(c.x - b.x), 0, signf(c.z - b.z)) * 0.6; jv.sons.jouer("impact_1", b)
		if b.y > g: return ""
		b.y = g; var q := sol(); if q == Golf.EAU: return "eau"
		var p := Golf.pente(b.x, b.z); var N := Vector3(-p.x, 1, -p.y).normalized(); var h := -vb.dot(N); vb += N * h * (1.0 + REBOND[q]); var gl := {Golf.SABLE: 0.12, Golf.ROUGH: 0.34, Golf.GREEN: 0.40, Golf.ALLEE: 0.50}.get(q, 0.7) as float; vb = Vector3(vb.x * gl, vb.y, vb.z * gl)
		if h * REBOND[q] < 0.9: vole = false; vb.y = 0.0
		elif h > 3.0: jv.sons.jouer("clic", b, -6)
		return ""
	var p2 := Golf.pente(b.x, b.z); var w := Vector2(vb.x, vb.z); var s := sol(); w -= p2 * 9.8 * 0.55 * dt; var l := w.length(); w = w * maxf(0.0, l - FREIN[s] * dt) / maxf(l, 0.0001); vb = Vector3(w.x, 0, w.y); b += vb * dt; b.y = Dehors.terrain(b.x, b.z) + R
	if s == Golf.EAU: return "eau"
	var t := Golf.trou(n); if plat(b).distance_to(plat(t)) < Golf.TROU and w.length() < 2.6: return "trou"
	if w.length() < 0.05: _arret += dt
	return "arret" if _arret > 0.35 else ""

# ───── à chaque image
func pas(dt: float) -> void:
	_golfeurs(dt); _des_amis(dt)
	if not en_cours(): return
	_env -= dt
	if _env <= 0 and jv.coop.actif():   # mes amis voient ma balle et mon élan
		_env = 0.1; var m := [b, snappedf(jv.j.lev, 0.02)]; if m != _dit: _dit = m; jv.coop.dit("balle", m)
	if jv.piece != null or jv.auto != null or jv.vie.etoiles or jv.j.terre > 0: finir(false); return
	ec.queue_redraw(); tm = maxf(0, tm - dt); var j = jv.j
	match etat:
		"elan": x += dt / (1.05 if club != PUTTER else 1.5); j.lev = -minf(1, x); if x >= 1.12: force = 1.0; x = 1.0; etat = "force"
		"force":
			x -= dt / 0.62; if x < -0.30: ecart = -0.30; _frapper()
		"frappe":
			_t += dt / (0.24 if club != PUTTER else 0.45); j.lev = lerpf(-force, 0.0, minf(1, _t * _t)); if _t >= 1.0: _partir()
		"vol":
			j.lev = minf(1.0 if club != PUTTER else maxf(0.25, force), j.lev + dt * 3.4); var f := ""; for i in 8: if f == "": f = avancer(dt / 8.0)
			if _pts.is_empty() or _pts[-1].distance_to(b) > 0.7: _pts.append(b); _tracer()
			if f: _pose(f)
		"attend": _t -= dt; if _t <= 0: etat = "noir"; jv.noir(_viser, 0.25)
	if balle: balle.position = b; balle.scale = Vector3.ONE * clampf(b.distance_to(jv.camA.global_position) * 0.06, 1.0, 7.0); balle.visible = etat != "fini"
	_camera(dt); _anneau()
## la balle d'un ami qui joue : numéro -> {n, p, lev}
var amis := {}
var _env := 0.0
var _dit := []
func vue(i: int, m: Array) -> void:
	if m.size() < 2 or not m[0] is Vector3:
		if amis.has(i): amis[i].n.queue_free(); amis.erase(i)
		return
	if not amis.has(i): var o := MeshInstance3D.new(); o.mesh = _boule(); add_child(o); o.position = m[0]; amis[i] = {"n": o, "p": m[0], "lev": 0.0}
	amis[i].p = m[0]; amis[i].lev = clampf(float(m[1]), -1, 1)
func _des_amis(dt: float) -> void:
	for i in amis.keys():
		if not jv.coop.A.has(i): vue(i, []); continue
		var e: Dictionary = amis[i]; var o: MeshInstance3D = e.n; o.position = e.p if o.position.distance_to(e.p) > 25.0 else o.position.lerp(e.p, 1 - exp(-dt * 11.0)); var c := get_viewport().get_camera_3d()
		if c: o.scale = Vector3.ONE * clampf(o.position.distance_to(c.global_position) * 0.06, 1.0, 7.0)
func _pose(f: String) -> void:
	match f:
		"trou":
			jv.sons.jouer("caisse"); b = Golf.trou(n) - Vector3.UP * 0.1; _fin_trou()
			return
		"eau": coups += 1; jv.sons.jouer("eau", b); _mot("À l’eau : un coup de pénalité"); b = av; b.y = Dehors.terrain(b.x, b.z) + R
		_:
			var s := sol(); if not Golf.dans(b.x, b.z): coups += 1; _mot("Hors limites : un coup de pénalité"); b = av
			else: _mot("%s. Encore %s" % [SOLS[s], _m(reste())])
	if coups >= Golf.par(n) + 5: _mot("Trop de coups : on ramasse la balle"); coups = Golf.par(n) + 5; _fin_trou(); return
	etat = "attend"; _t = 1.5
static func _m(d: float) -> String: return "%.1f m" % d if d < 10 else "%d m" % int(d)
func _mot(t: String) -> void: mot = t; tm = 3.5
func _fin_trou() -> void:
	etat = "fini"; var p := Golf.par(n); var r := _rival(p); marque.append([n, coups, r]); var T: Dictionary = V().trous; if not T.has(str(n)) or int(T[str(n)]) > coups: T[str(n)] = coups
	jv.hud.carte(nom_score(coups, p), "%d coup%s, par %d" % [coups, "s" if coups > 1 else "", p], "%s : %d" % [RIVAL, r] if mise > 0 else "Total : %s" % signe(total(marque) - pars(marque))); jv.sons.jouer("sting" if coups < p else "ok")
	Progression.perso("conduite", 2 if coups <= p else 1, ""); jv.garder()
	if coups == 1: var x1 := 5000.0; Empire.propre(x1); jv.dire("Trou en un : le club t’offre %s" % Campagne.eur(x1), "or")
	if jv.coop.actif(): jv.coop.dit("golf", [n, coups])
func _rival(p: int) -> int: var h := randf(); return p + (-1 if h < 0.13 else 0 if h < 0.56 else 1 if h < 0.88 else 2)
func finir(tout: bool) -> void:
	if not en_cours(): return
	etat = ""; ec.queue_free(); ec = null; for o in [balle, cible, trace]: o.queue_free()
	if jv.coop.actif(): jv.coop.dit("balle", [])
	balle = null; var j = jv.j; j.cloue = false; j.an = ""; j.lev = 0.0; j.oeil = 0.0; j.collision_mask = 17; j.tiers = _tiers
	if jv.auto == null: j.cam.make_current(); jv.sons.cam = j.cam
	if marque.is_empty():
		if mise > 0: Campagne.C.argent += mise; mise = 0.0; jv.dire("Aucun trou fini : la mise t’est rendue", "aide")
		return
	var moi := total(marque); var e := moi - pars(marque); var ligne := "%d trou%s, %s" % [marque.size(), "s" if marque.size() > 1 else "", signe(e)]
	if marque.size() == Golf.n_trous():
		var r: int = V().record; if r == 0 or moi < r: V().record = moi; ligne += ". Ton record : %d coups" % moi
	if mise > 0:
		var lui := total(marque, 2); var g := mise * 2 if moi < lui else mise if moi == lui else 0.0; Campagne.C.argent += g; V().gains += g - mise
		jv.hud.carte("Gagné !" if moi < lui else "Égalité" if moi == lui else "Perdu", "Toi %d, %s %d" % [moi, RIVAL, lui], "Il te laisse %s" % Campagne.eur(mise) if moi < lui else "Chacun reprend sa mise" if moi == lui else "Il empoche %s" % Campagne.eur(mise)); jv.sons.jouer("caisse" if moi < lui else "non")
	else: jv.dire(ligne, "or" if e <= 0 else "aide")
	mise = 0.0; jv.garder()

# ───── ce qu'on voit
func _tracer() -> void:
	var m: ImmediateMesh = trace.mesh; m.clear_surfaces(); if _pts.size() < 2: return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var c := jv.camA.global_position
	for i in _pts.size():
		var d := (_pts[mini(i + 1, _pts.size() - 1)] - _pts[maxi(i - 1, 0)]).normalized(); var l := d.cross((c - _pts[i]).normalized()).normalized() * clampf(c.distance_to(_pts[i]) * 0.0022, 0.008, 0.25); m.surface_set_color(Color(1, 1, 1, 0.75 * float(i) / _pts.size())); m.surface_add_vertex(_pts[i] + l); m.surface_set_color(Color(1, 1, 1, 0.75 * float(i) / _pts.size())); m.surface_add_vertex(_pts[i] - l)
	m.surface_end()
func _anneau() -> void:   # où tomberait un coup plein, sans vent ; au green, le trou
	if cible == null: return
	cible.visible = etat in ["vise", "elan", "force"]; if not cible.visible: return
	var u := Vector3(sin(a), 0, cos(a)); var d := portee(club) if club != PUTTER else minf(portee(PUTTER), reste()); var p := b + u * d; p.y = Dehors.terrain(p.x, p.z) + 0.15; cible.position = p; cible.scale = Vector3.ONE * (clampf(d * 0.022, 1.0, 5.0) if club != PUTTER else 0.10)
func _camera(dt: float) -> void:
	var u := Vector3(sin(a), 0, cos(a)); var lac := Vector3(u.z, 0, -u.x); var o: Vector3; var v: Vector3; var loin := etat == "vise" and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if etat in ["vol", "attend", "noir", "fini"]:
		if etat == "fini": var t := Golf.trou(n); o = t - u * 4.5 + Vector3(0, 1.7, 0) + lac * 1.4; v = t + Vector3(0, 0.5, 0)
		elif club == PUTTER: o = av - u * 2.6 + Vector3(0, 1.5, 0) + lac * 0.5; v = b
		else: var w := Vector3(vb.x, 0, vb.z); w = w.normalized() if w.length() > 1.5 else u; o = b - w * 11.0 + Vector3(0, 3.6, 0) if b.distance_to(av) > 26.0 else av - u * 4.4 + Vector3(0, 1.9, 0) + lac * 0.7; v = b
	elif loin: var t := Golf.trou(n); o = t - (t - b).normalized() * 16.0 + Vector3(0, 6.0, 0); v = t
	elif club == PUTTER: o = b - u * 2.9 + Vector3(0, 1.75 + _haut * 0.8, 0) - lac * 0.55; v = b + u * 2.5
	else: o = b - u * 4.3 + Vector3(0, 1.9 + _haut, 0) + lac * 0.55; v = b + u * 22.0 + Vector3(0, 1.2, 0)
	o.y = maxf(o.y, Dehors.terrain(o.x, o.z) + 0.9); var T := Transform3D(Basis.looking_at(v - o), o); _cam = T if jv.robot else _cam.interpolate_with(T, 1.0 - exp(-dt * (5.0 if etat != "vol" else 3.4))); _cam = _cam.orthonormalized(); jv.camA.global_transform = _cam; jv.camA.fov = 62.0
	if not jv.camA.current: jv.camA.make_current()
	var j = jv.j; if j.corps: j.corps.visible = o.distance_to(j.position + Vector3.UP) > 0.8
func _dessine() -> void:
	if not en_cours(): return
	var W := ec.size.x; var H := ec.size.y; var T1: Font = Hud.T1; var T2: Font = Hud.T2; var C := Menus.carte(Color(0.03, 0.09, 0.06, 0.88), Color(1, 1, 1, 0.10), 10, 10)
	var tx := func(f: Font, X: float, Y: float, t: String, z: int, c: Color, al := 0, w := -1.0) -> void: ec.draw_string(f, Vector2(X, Y), t, [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al], w, z, c)
	# en haut : le trou, le score
	var Q := Rect2(W / 2 - 290, 24, 580, 92); ec.draw_style_box(C, Q); tx.call(T1, Q.position.x + 24, 74, "Trou %d" % (n + 1), 40, Hud.IVOIRE); tx.call(T2, Q.position.x + 24, 102, "Par %d" % Golf.par(n), 21, Color(Hud.IVOIRE, 0.7)); tx.call(T1, Q.position.x, 74, _m(reste()) if etat != "fini" else "—", 40, Hud.OR, 1, 580.0); tx.call(T2, Q.position.x, 102, SOLS[sol()] if etat != "fini" else "Dans le trou", 21, Color(Hud.IVOIRE, 0.7), 1, 580.0)
	tx.call(T1, Q.position.x, 74, "Coup %d" % (coups + (1 if etat in ["vise", "elan", "force", "frappe"] else 0)), 40, Hud.IVOIRE, 2, 556.0); tx.call(T2, Q.position.x, 102, ("Total %s" % signe(total(marque) - pars(marque)) if marque else "Premier trou") + ("   %s %s" % [RIVAL, signe(total(marque, 2) - pars(marque))] if mise > 0 and marque else ""), 21, Color(Hud.IVOIRE, 0.7), 2, 556.0)
	# le vent
	var c := Vector2(W / 2 + 350, 70); ec.draw_circle(c, 40, Color(0.03, 0.09, 0.06, 0.88)); var l := vent.length(); if l > 0.3: var k := vent.angle() ; var r := -PI / 2 - (atan2(cos(k), sin(k)) - a); var u := Vector2.from_angle(r); ec.draw_line(c - u * 22, c + u * 18, Hud.OR, 5, true); ec.draw_colored_polygon(PackedVector2Array([c + u * 30, c + u * 12 + u.orthogonal() * 11, c + u * 12 - u.orthogonal() * 11]), Hud.OR)
	tx.call(T2, c.x - 60, 134, "%d km/h" % int(l * 3.6), 20, Hud.IVOIRE, 1, 120.0)
	if tm > 0: tx.call(T1, 0, H * 0.30, mot, 40, Color(Hud.IVOIRE, minf(1, tm)), 1, W)
	if not etat in ["vise", "elan", "force", "frappe"]: return
	# en bas : le club et la jauge
	var w := 620.0; var X := W / 2 - w / 2; var Y := H - 118.0; ec.draw_style_box(C, Rect2(X - 24, Y - 62, w + 48, 140)); tx.call(T1, X, Y - 18, CLUBS[club][0], 32, Hud.IVOIRE); tx.call(T2, X, Y - 18, "jusqu’à %s" % _m(portee(club)), 22, Color(Hud.IVOIRE, 0.75), 2, w)
	var z := X + w * 0.20; var m := w * 0.78; ec.draw_rect(Rect2(X, Y, w, 26), Color(0, 0, 0, 0.6)); var bon := 0.045 + 0.012 * int(V().serie); ec.draw_rect(Rect2(z - bon * m, Y, bon * 2 * m, 26), Color(0.95, 0.97, 0.95, 0.9)); ec.draw_rect(Rect2(z - 0.13 * m, Y + 20, 0.26 * m, 6), Color(0.45, 0.85, 0.5))
	for i in range(1, 5): ec.draw_line(Vector2(z + m * i / 4, Y), Vector2(z + m * i / 4, Y + 26), Color(1, 1, 1, 0.35), 2)
	var be := besoin(); if be > 0.03 and be <= 1.0: var q := z + m * be; ec.draw_colored_polygon(PackedVector2Array([Vector2(q, Y - 1), Vector2(q - 9, Y - 14), Vector2(q + 9, Y - 14)]), Hud.OR)
	if etat in ["force", "frappe"]: ec.draw_rect(Rect2(z, Y, m * force, 26), Color(Hud.OR, 0.35)); ec.draw_line(Vector2(z + m * force, Y - 4), Vector2(z + m * force, Y + 30), Hud.OR, 4)
	if etat == "elan": ec.draw_rect(Rect2(z, Y, m * minf(1, x), 26), Color(Hud.OR, 0.75))
	var q2 := z + m * (x if etat != "frappe" else ecart); ec.draw_line(Vector2(q2, Y - 6), Vector2(q2, Y + 32), Hud.IVOIRE, 5)
	tx.call(T2, X, Y + 60, {"vise": "Clic : lancer l’élan     Molette : club     Clic droit : le drapeau     Échap : arrêter de jouer", "elan": "Clic : régler la force", "force": "Clic dans le blanc : taper droit", "frappe": ""}[etat], 21, Hud.IVOIRE, 1, w)
## la force qu'il faudrait pour être au drapeau (le petit triangle au-dessus de la jauge)
func besoin() -> float:
	if club != PUTTER: return reste() / portee(club)
	var h := Golf.trou(n).y - (b.y - R); var d := maxf(0.2, reste() + 0.35 + h * 9.8 * 0.55 / FREIN[Golf.GREEN]); return sqrt(d / portee(PUTTER))

# ───── les golfeurs du jour : deux par deux, aux départs et sur les greens
const MODS := ["Sports_Male_02", "Sports_Female_02", "Sports_Male_03", "Business_Male_03", "Business_Male_07", "Female_Adult_15", "Male_Adult_08", "Male_Adult_20"]
func _golfeurs(dt: float) -> void:
	_tg -= dt; var p := jv.ici(); var la: bool = jv.piece == null and Clubhouse.ouvert() and Golf.dans(p.x, p.z)
	if not la:
		if _attente: for q in _attente: q.n.queue_free()
		_attente = []; return
	if _attente.is_empty() and _tg <= 0:
		_tg = 1.0
		for i in 6:
			var t: int = [0, 0, 8, 3, 5, 8][i]; var green := i in [2, 5, 3]; var c := Golf.trou(t) if green else Golf.depart(t); var ax := float(Golf.D.trous[t].dep) - PI / 2; var u := Vector3(sin(ax), 0, cos(ax)); c += u * [3.2, 5.2, -2.6, -2.2, 3.4, 2.4][i] + Vector3(u.z, 0, -u.x) * [0.0, -1.4, 1.2, -1.5, 0.4, -1.6][i]
			if t == n and en_cours(): c += u * 2.0
			var h := Perso.new(MODS[(i * 3 + int(jv.V.jour)) % MODS.size()]); h.equiper(null); add_child(h); c.y = Dehors.terrain(c.x, c.z); _attente.append({"n": h, "p": c, "yaw": ax if i != 1 else ax + PI, "an": "" if i == 1 else "putt" if green else "golf", "t": i * 1.7})
	for q in _attente:
		var e: float = q.p.distance_to(p); q.n.visible = e < 220.0; if e > 150.0: continue
		q.t += dt; var k := fmod(q.t, 9.0); var l := 0.0; if k > 6.0: k -= 6.0; l = -minf(1, k / 1.0) if k < 1.15 else lerpf(-1, 1, minf(1, (k - 1.15) / 0.5)) if k < 2.6 else (3.0 - k) / 0.4
		if e < 3.0 and etat == "": q.yaw = lerp_angle(q.yaw, atan2(p.x - q.p.x, p.z - q.p.z), dt * 4); l = 0.0
		q.n.vivre({"x": q.p.x, "y": q.p.y, "z": q.p.z, "yaw": q.yaw, "an": q.an, "mv": 0.0, "lev": l * (0.35 if q.an == "putt" else 1.0)}, dt, e > 60.0)
