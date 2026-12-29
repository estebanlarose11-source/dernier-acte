class_name Detenu extends Node3D
## Jouer en prison : la cellule et ses cachettes, le colis, la balance, les sachets, les ventes de cellule en cellule et dans la cour, les fouilles.
## Règles dans Taule, décor dans Prison.
var jv: JeuVille
var P: Prison
var T: Taule
var gars := {}                  # nom -> {n: Perso, but, yaw, ch}
var gardes: Array = []
var jauge = null                # la pesée en cours : {d, a, v, z}
var tele := false
var colis: MeshInstance3D
var racket := {}
var der_moment := ""
var _t := 0.0
var rixe: Rixe
var exo := {}                   # la séance en cours : {k, n, pts}
var prom: Cour                 # qui fait quoi pendant la promenade
var _pris := {}                # poste -> qui y est
var _balle := {}
var _choc := 0.0
var _der_zone := ""
func _init(v: JeuVille, p: Prison) -> void: jv = v; P = p
func _ready() -> void:
	P.claque.connect(_claque); T = Taule.new(jv.V.prison); T.qui = Progression.moi(); T.evt.connect(_evt); P.montrer(T.P); position = Vector3.ZERO
	rixe = Rixe.new(self); prom = Cour.new(self); var vus := {}
	for q in Taule.GARS:
		var n := Perso.new(q[1]); n.equiper(null); if vus.has(q[1]): _teinter(n, vus[q[1]])
		vus[q[1]] = int(vus.get(q[1], 0)) + 1; P.add_child(n); var c := Prison.centre(q[5]); gars[q[0]] = {"nom": q[0], "n": n, "x": c.x, "y": c.y, "z": c.z, "yaw": randf() * TAU, "but": c, "t": randf() * 6.0, "c": q[5], "an": "", "vi": 1.0 + 0.3 * randf()}
	for i in 7:   # trois dans la nef, trois dans la cour, un au réfectoire
		var n := Perso.new("Security_Female_01" if i in [1, 5] else "Security_Male_01"); n.equiper(null); P.add_child(n); var z: Vector3 = [Vector3(-24, 0, 0), Vector3(12, 0, 0.4), Vector3(-6, Prison.ET, -3.3), Vector3(5, 0, 47), Vector3(-20, 0, 66), Vector3(14, 0, 62), Vector3(-15, 0, -45)][i]; gardes.append({"n": n, "x": z.x, "y": z.y, "z": z.z, "yaw": 0.0, "but": z, "t": 0.0, "zone": Prison.zone(z), "haut": i == 2})
	if T.P.cachot > 0: jv.j.poser(P.o + P.pts.cachot, PI)
	if not jv.V.vu.has("taule"): jv.V.vu.taule = 1; jv.hud.conseil("Décroche le téléphone mural pour commander un colis. T : l’avocat, à tout moment.", 12.0)
func moi() -> Vector3: return jv.j.position - P.o
func en_cour() -> bool: return moi().z > 30
func lieu(q: Dictionary) -> Vector3: return Vector3(q.x, q.y, q.z)
func hs(q: Dictionary) -> bool: return q.has("nom") and T.P.gars[q.nom].ko > 0
func libre(q: Dictionary) -> bool: return not hs(q) and q.get("sol", 0.0) <= 0 and q.get("rage", 0.0) <= 0 and q.get("fuit", 0.0) <= 0
## le même modèle pour deux hommes : pas les mêmes habits
static func _teinter(n: Perso, i: int) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for k in m.mesh.get_surface_count(): var a = m.get_active_material(k); if a is StandardMaterial3D and "body" in str(a.resource_name).to_lower(): var c: StandardMaterial3D = a.duplicate(); c.albedo_color = [Color(0.72, 0.80, 0.95), Color(0.95, 0.80, 0.70), Color(0.75, 0.90, 0.76)][i % 3]; m.set_surface_override_material(k, c)
func bulle(q: Dictionary, x: String) -> void:
	var l: Label3D = q.n.get_node_or_null("bulle")
	if l == null: l = Label3D.new(); l.name = "bulle"; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.font = Hud.T2; l.font_size = 40; l.pixel_size = 0.0036; l.outline_size = 12; l.outline_modulate = Color(0, 0, 0, 0.8); l.position.y = 2.02; l.no_depth_test = true; l.visibility_range_end = 14.0; q.n.add_child(l)
	l.text = x; l.visible = true; q.bulle = maxf(3.0, jv.sons.parler(x, "agent" if q.has("garde") else "", q.n.global_position + Vector3.UP * 1.6, null, hash(q.get("nom", ""))) + 0.3)
## avancer sans traverser les murs ; s'il y a quelque chose, on le contourne
func glisser(q: Dictionary, v: Vector3) -> Vector3:
	var p := lieu(q); var l := v.length(); if l < 1e-4: return p
	var o := P.o + p + Vector3.UP * 0.7; var S := get_world_3d().direct_space_state; var u := v / l; if q.get("cote", 0) and _t > q.get("coteT", 0.0): q.cote = 0
	for a in ([0.0, 0.9, -0.9, 1.6, -1.6] if not q.get("cote", 0) else [0.9 * q.cote, 1.6 * q.cote, 0.0]):
		var w := u.rotated(Vector3.UP, a); if S.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + w * (0.45 + l), 1)).is_empty():
			if a != 0.0 and not q.get("cote", 0): q.cote = signf(a); q.coteT = _t + 0.7
			return p + w * l
	return p
func recoucher(q: Dictionary) -> void: var c := Prison.centre(q.c); q.x = c.x; q.y = c.y; q.z = c.z; q.but = c; q.sol = 0.0
var _bruits := 12.0
func _claque(ou: Vector3) -> void:   # les portes roulent l'une après l'autre, au bout du couloir
	if ou.distance_to(jv.j.position) < 26: get_tree().create_timer(randf() * 0.7).timeout.connect(func(): if is_instance_valid(jv): jv.sons.jouer("cellule", ou, -5.0, 0.12))
func _ambiance(dt: float) -> void:
	_bruits -= dt; if _bruits <= 0 and not en_cour(): _bruits = randf_range(14, 34); jv.sons.jouer("cellule", jv.j.position + Vector3(-22 if moi().x > -8 else 22, 2, 0), -10.0, 0.2)
	for q in gardes:
		if q.zone != Prison.zone(moi()): continue
		q.cles = q.get("cles", 2.0) - dt; if q.cles <= 0: q.cles = randf_range(3.5, 8.0); jv.sons.jouer("cles", q.n.global_position + Vector3.UP, -3.0, 0.12)
	jv.sons.boucle("foule", 0.0 if der_moment == "nuit" else (0.10 if en_cour() else 0.055), null, dt)
func pas(dt: float, dh: float) -> void:
	_ambiance(dt)
	T.avancer(dh); _t += dt; var o := T.ouvertes(); for i in P.portes: P.porte(i, o, dt)
	var m := T.moment(); if m != der_moment:
		if der_moment != "": jv.sons.jouer("sonnerie"); jv.sons.jouer("barr"); jv.dire(Taule.MOMENTS[m], "aide")
		der_moment = m
		if m == "nuit" and T.P.cachot <= 0 and moi().distance_to(P.pts.arrivee) > 3.0: jv.noir(func(): _finir(); jv.j.poser(P.o + P.pts.arrivee, PI)); jv.dire("Un surveillant te raccompagne en cellule", "aide")
	var z := Prison.zone(moi()); if jv.etat != "noir":
		if z == "cour" and not T.cour_ouverte(): jv.noir(func(): _finir(); jv.j.poser(P.o + Vector3(17.5, 0, 0), -PI / 2)); jv.dire("Fin de la promenade", "aide")
		if z == "refec" and m != "repas": jv.noir(func(): _finir(); jv.j.poser(P.o + P.pts.refec, PI / 2)); jv.dire("Fin du repas", "aide")
		if z == "cachot" and T.P.cachot <= 0: jv.noir(func(): jv.j.poser(P.o + P.pts.arrivee, PI)); jv.hud.carte("Fin du cachot", "Retour en cellule", "On t’attendait"); jv.sons.jouer("barr")
	var dehors_: bool = z == "cour"; jv.monde.environment = jv.ville.env if dehors_ else P.env; P.soleil.light_energy = 2.2 if dehors_ else 0.0; P.env.ambient_light_energy = {"nef": 0.42 if m != "nuit" else 0.22, "refec": 0.5, "cachot": 0.16}.get(z, 0.85)
	if z != _der_zone: _der_zone = z; for q in gars.values(): q.t = minf(q.t, randf() * 2.0)
	rixe.pas(dt); _ballon(dt); prom.pas(dt)
	for k in gars: _vivre(gars[k], dt, false, k)
	for q in gardes: _vivre(q, dt, true, "")
	if exo: _exercice(dt)
	if jauge: jauge.a += dt * jauge.v; if jauge.a > 1.0 or jauge.a < 0.0: jauge.v = -jauge.v; jauge.a = clampf(jauge.a, 0, 1)
	if T.finie(): jv.liberer(false); return
	if exo or rixe.en_cours() or rixe.alerte or z == "cachot": return
	var r := T.racket(); if r: racket = r; jv.ouvrir("caid", r)
## un homme choisit où aller : son poste dans la cour, au réfectoire ou dans la nef, ou sa cellule
func _choisir(q: Dictionary) -> void:
	q.t = randf_range(14, 34); _quitter(q); var m := T.moment(); var h := hash(q.nom); var z := "nef"; var ouv := T.ouvertes(); q.an = ""; q.cap = null
	if m == "promenade" and h % 7: z = "cour"
	elif m == "repas" and h % 5: z = "refec"
	var zq := Prison.zone(lieu(q)); var c := Prison.centre(q.c)
	if zq != z or not ouv or q.y != c.y and z == "nef": q.x = c.x; q.y = c.y; q.z = c.z; q.but = c   # hors de vue, il a changé d'endroit
	if not ouv: q.but = c; return
	if z != "nef" and zq != z: var e: Vector3 = P.pts.retour if z == "cour" else P.pts.refec_sortie; q.x = e.x + randf_range(-0.5, 0.5); q.y = 0.0; q.z = e.z + randf_range(0, 0.8); zq = z
	if z == "nef":
		if randf() < 0.35: q.but = c; return
		if c.y > 0: q.but = Vector3(Prison.seuil(q.c).x + randf_range(-5, 5), c.y, signf(c.z) * 2.95); q.but.x = clampf(q.but.x, -35, 7); q.cap = 0.0 if c.z < 0 else PI; q.an = ["", "phone", "talk"][h % 3]; return   # accoudé à la rambarde
	var L: Array = P.postes[z]; for essai in 8:
		var i := randi() % L.size(); if _pris.has(z + str(i)): continue
		_pris[z + str(i)] = q.nom; q.poste = z + str(i); q.but = L[i][0]; q.cap = L[i][1]; q.an = L[i][2]; return
	q.but = Vector3(randf_range(-10, 10), 0, 64) if z == "cour" else c
func _quitter(q: Dictionary) -> void: if q.has("poste"): _pris.erase(q.poste); q.erase("poste")
func _vivre(q: Dictionary, dt: float, garde: bool, nom: String) -> void:
	if q.has("bulle"): q.bulle -= dt; if q.bulle <= 0: q.erase("bulle"); var l = q.n.get_node_or_null("bulle"); if l: l.visible = false
	var ici_z := Prison.zone(moi()); var meme: bool = Prison.zone(lieu(q)) == ici_z; var loin := lieu(q).distance_to(moi())
	q.n.visible = meme and loin < 60 and (ici_z != "nef" or absf(q.z) < 4.1 or loin < 13.0)
	if meme and rixe.vivre(q, dt): return
	if garde and rixe.alerte == false and q.zone != Prison.zone(lieu(q)): var z0: Vector3 = {"nef": P.pts.brac, "cour": P.pts.retour, "refec": P.pts.refec_sortie}[q.zone]; q.x = z0.x; q.y = 0.0; q.z = z0.z
	if garde: q.y = Prison.ET if q.haut else 0.0
	if not garde and hs(q):
		if q.get("sol", 0.0) <= 0: recoucher(q)
		if q.n.visible: q.n.vivre({"x": q.x, "y": q.y, "z": q.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, loin > 22)
		return
	q.t -= dt
	if q.t <= 0:
		if garde: q.t = randf_range(5, 14); q.but = {"nef": Vector3(randf_range(-30, 7), q.y, -3.2 if q.haut else signf(randf() - 0.5) * randf_range(1.7, 2.2)), "cour": Vector3(randf_range(-20, 20), 0, randf_range(47, 79)), "refec": Vector3(randf_range(-16, 0), 0, -45.4)}[q.zone]
		else: _choisir(q)
	var p := lieu(q); var b: Vector3 = q.but
	# passer par la porte de sa cellule
	if not garde and absf(q.z) < 12 and signf(p.z) == signf(b.z if absf(b.z) > 0.1 else p.z) and (absf(p.z) > 4.05) != (absf(b.z) > 4.05): var s := Prison.seuil(q.c); if absf(p.x - s.x) > 0.25: b = Vector3(s.x, p.y, p.z if absf(p.z) > 4.05 else s.z)
	var d := b - p; d.y = 0; var l := d.length(); var mv := 0.0; var pose: String = "" if garde else q.an; var fixe: bool = pose in ["assis", "assis_bas", "traction", "pompes", "foot", "ping", "dribble", "curls", "epaules", "developpe", "fume"]; var pres := loin < 1.7 and not fixe and ici_z != "cachot"
	if fixe and l < 1.4 and l > 0.03 and q.n.visible and pose != "foot":   # les derniers pas : il se met en place, il ne saute pas
		mv = 1.0; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z) if l > 0.5 else (q.cap if q.get("cap") != null else q.yaw), 1 - exp(-dt * 7)); var g0 := p.move_toward(Vector3(b.x, p.y, b.z), 1.0 * dt); q.x = g0.x; q.z = g0.z
	elif l > 0.22 and not pres:
		mv = 2.9 if q.get("fuit", 0.0) > 0 else 1.15 * q.get("vi", 1.0); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 6)); var av := p; p = glisser(q, d / l * minf(mv * dt, l)) if q.n.visible and loin < 30 and absf(p.z) < 3.9 or p.z > 30 and q.n.visible and loin < 30 else p + d / l * minf(mv * dt, l)
		q.x = p.x; q.z = p.z; if l < 1.0 and p.distance_to(av) < mv * dt * 0.3 or l < 0.7 and fixe: q.x = b.x; q.z = b.z   # il s'assoit, il attrape la barre
	elif pres: q.yaw = lerp_angle(q.yaw, atan2(moi().x - q.x, moi().z - q.z), 1 - exp(-dt * 5))
	elif not garde and q.get("cap") != null: q.yaw = lerp_angle(q.yaw, q.cap, 1 - exp(-dt * 6))
	if not q.n.visible: return
	var an := pose if mv == 0 and (not pres or fixe) else ""; var x := {"x": q.x, "y": q.y, "z": q.z, "yaw": q.yaw, "an": an, "mv": mv}
	if an == "foot": var o := P.foot.position; q.yaw = lerp_angle(q.yaw, atan2(o.x - q.x, o.z - q.z), 1 - exp(-dt * 6)); x.an = ""; x.yaw = q.yaw
	elif an == "ping": x.an = "boxe"; x.coup = 0.22 + 0.10 * maxf(0.0, sin(_t * 5.0 + q.z * 3.0 + q.x)); x.main = 1
	elif an == "developpe": x.lev = effort(fmod(_t * 0.40 + q.c, 1.0), true); x.y = q.y + 0.36
	elif an == "fume": x.geste_t = fmod(_t + q.c * 1.7, 6.0)
	elif an in ["traction", "pompes"]: x.lev = 0.5 - 0.5 * cos(_t * (1.9 if an == "traction" else 2.6) + q.c)
	elif an == "curls": var u: float = _t * 0.62 + float(q.c); x.lev = effort(fmod(u, 1.0), true); x.lev2 = effort(fmod(u + 0.5, 1.0), true)
	elif an == "epaules": x.lev = effort(fmod(_t * 0.42 + q.c, 1.0), true)
	if q.get("vers") != null and not (pres and not fixe): x.vers = P.o + q.vers
	elif pres: x.vers = jv.j.position + Vector3.UP * 1.6
	if q.get("fait", {}): q.fait.t += dt; x.fait = {"k": q.fait.k, "t": q.fait.t, "w": Gestes.poids(q.fait.k, q.fait.t, q.fait.d)}; if q.fait.t > q.fait.d: q.fait = {}
	q.n.vivre(x, dt, loin > 26)
## le ballon passe d'un joueur à l'autre
func _ballon(dt: float) -> void:
	if not en_cour(): return
	var L: Array = gars.values().filter(func(q): return q.an == "foot" and lieu(q).distance_to(q.but) < 0.4)
	if L.size() < 2: P.foot.position.y = 0.11; return
	if _balle.is_empty() or not L.any(func(q): return is_same(q, _balle.a)): _balle = {"a": L.pick_random(), "de": P.foot.position, "t": 0.0, "T": 1.4}
	_balle.t += dt; var k := clampf(_balle.t / _balle.T, 0, 1); var z: Vector3 = lieu(_balle.a) + Vector3(sin(_balle.a.yaw), 0, cos(_balle.a.yaw)) * 0.45; P.foot.position = (_balle.de as Vector3).lerp(z, k); P.foot.position.y = 0.11 + sin(k * PI) * 0.5; P.foot.rotate_x(dt * 7.0 * (1.0 - k))
	if _balle.t > _balle.T + 0.45: var M: Array = L.filter(func(q): return not is_same(q, _balle.a)); _balle = {"a": M.pick_random(), "de": P.foot.position, "t": 0.0, "T": randf_range(0.8, 1.5)}

# ───── la promenade : muscu, sac, basket, cartes, cantine
const EXOS := {"traction": ["Faire des tractions", 6], "banc": ["Développé couché", 6], "sac": ["Frapper dans le sac", 8], "pompes": ["Faire des pompes", 6], "curls": ["Soulever les haltères", 8], "epaules": ["Haltères : les épaules", 6], "basket": ["Tirer au panier", 5]}
func commencer(k: String, i := 0) -> void:
	exo = {"k": k, "n": EXOS[k][1], "pts": 0.0, "i": i, "lev": 0.0, "co": 0.0, "bon": 0}; var j = jv.j; j.lev = 0.0; prom.ceder({"curls": "halt", "epaules": "halt"}.get(k, k), i)
	match k:
		"traction": j.poser(P.o + P.pts.traction[i], 0.0); j.cloue = true; j.an = "traction"
		"banc": j.poser(P.o + P.pts["couche%d" % i], 0.0); j.cloue = true; j.an = "developpe"; j.pitch = 0.0; j.lacet = 2.2 if j.tiers else 0.0; j.hausse = 0.36; j.oeil = 0.75; j.collision_mask = 0; P.barres[i].visible = false
		"pompes": j.cloue = true; j.an = "pompes"
		"curls", "epaules": j.poser(P.o + P.pts.halt[i], 0.0); j.cloue = true; j.an = k; j.pitch = 0.0; jv.sons.jouer("clic")
		"sac": j.poser(P.o + P.pts.sac, PI); j.cloue = true
		"basket": j.poser(P.o + P.pts.basket, PI / 2); j.cloue = true; j.an = "dribble"
	_aiguille()
## une répétition : on pousse, ça tient en haut, ça redescend en se retenant ; ratée, ça tremble et ça ne monte pas
const LENTS := ["banc", "curls", "epaules"]
static func effort(k: float, ok: bool) -> float:
	var y := smoothstep(0.0, 0.40, k) * (1.0 - smoothstep(0.52, 1.0, k)); return y if ok else y * 0.5 + 0.02 * sin(k * 60.0) * sin(k * PI)
func _aiguille() -> void: jauge = {"exo": true, "a": 0.0, "v": 0.9 + 0.35 * randf(), "z": randf_range(0.35, 0.72)}
func _rep() -> void:
	var x := Sorties.juste(jauge); jauge = null; exo.pts += x; exo.n -= 1; exo.co = 1.5 if exo.k in LENTS else 0.9; exo.ok = x > 0.45; exo.x = x
	match exo.k:
		"sac": jv.j.boxer(exo.n % 2); _choc = x; jv.sons.jouer("coup")
		"basket": jv.j.an = "tir"; exo.balle = P.foot.position; exo.but = P.pts.panier; exo.bon += int(x > 0.62)
		_: jv.sons.jouer("ok" if x > 0.6 else "clic")
func _exercice(dt: float) -> void:
	_choc = maxf(0, _choc - dt * 1.3); P.sac_.rotation.x = sin(_t * 7.0) * _choc * 0.35
	if exo.co > 0:
		exo.co -= dt; var k: float = 1.0 - exo.co / (1.5 if exo.k in LENTS else 0.9); if exo.k in ["traction", "pompes"] or exo.k in LENTS: jv.j.lev = effort(clampf(k, 0, 1), exo.ok)
		if exo.k == "basket": var a: Vector3 = moi() + Vector3(0.3, 2.0, 0); var z: Vector3 = exo.but + (Vector3.ZERO if exo.x > 0.62 else Vector3(0.1, 0.1, 0.45 - exo.x)); P.foot.position = a.lerp(z, minf(1, k * 1.2)) + Vector3.UP * sin(minf(1, k * 1.2) * PI) * 1.3
		if exo.co <= 0:
			if exo.k == "basket": P.foot.position = exo.balle; jv.j.an = "dribble"
			if exo.n > 0: _aiguille()
			else: var e := exo; _finir(); _bilan(e)
func _bilan(e: Dictionary) -> void:
	var m: float = e.pts / EXOS[e.k][1]
	if e.k == "basket": jv.dire("%d paniers sur 5" % e.bon, "or" if e.bon > 2 else "aide"); T.P.tension = maxf(0, T.P.tension - 6); T.P.rep = minf(100, T.P.rep + (2.0 if e.bon >= 4 else 0.0))
	else: jv.sorties.gagner("force", 0.25 + 0.35 * m)
func _finir() -> void:
	if exo.is_empty(): return
	var j = jv.j; var c: Vector3 = j.position; if exo.k == "banc": c = P.o + P.pts.banc[exo.i]; P.barres[exo.i].visible = true
	exo = {}; jauge = null; j.cloue = false; j.an = ""; j.oeil = 0.0; j.hausse = 0.0; j.lev = 0.0; j.collision_mask = 17; j.poser(c, j.lacet)
func _cartes() -> void:
	if T.P.argent < 20: jv.dire("Il te faut 20 €", "bad"); return
	jv.geste("donne", "billet"); if randf() < 0.47: T.P.argent += 20; jv.dire("Belle main : + 20 €", "or"); T.P.tension = minf(100, T.P.tension + 2)
	else: T.P.argent -= 20; jv.dire("Perdu : − 20 €", "bad")
func _manger(prix: float) -> void:
	if T.P.argent < prix: jv.dire("Il te faut %s" % Campagne.eur(prix), "bad"); return
	T.P.argent -= prix; jv.V.sante = minf(100, jv.V.sante + 40); jv.geste("mange", "sandwich"); jv.dire("Ça va mieux", "or")
func _vider(k: String) -> void:
	var r := T.poches(k); jv.sons.jouer("zip"); jv.dire("+ %s%s" % [Campagne.eur(r[0]), ", %d pochons" % r[1] if r[1] else ""], "or")

# ───── gestes
func actions(p: Vector3) -> Array:
	var L := []; var q := p - P.o; var D: Dictionary = T.P; var A = JeuVille._a
	if jauge: return [A.call("effort", {"sac": "Frapper", "basket": "Tirer"}.get(exo.k, "Pousser"), 0.0, 0.0, _rep) if exo else A.call("peser", "Arrêter l’aiguille", 0.0, 0.0, _pese)]
	if exo or rixe.en_cours(): return L
	if Prison.zone(q) == "cachot": return [A.call("attendre", "Attendre, allongé (encore %d h)" % ceili(D.cachot), 0.5, 1.0, func(): jv.noir(func(): _passer(maxf(0.05, T.P.cachot + 0.01)), 0.6))]
	var ici := func(k: String, r := 1.25) -> float: var z: Vector3 = P.pts[k]; var e := Vector2(z.x - q.x, z.z - q.z).length() + absf(z.y - q.y - 1.0) * 0.12; return e if e < r and absf(q.y) < 1.5 else 99.0
	var e: float = ici.call("table", 1.35)
	if e < 99:
		var pese = D.vrac.keys(); var dose = D.doses.keys()
		if D.colis != null and D.colis.la and D.colis.voie != "mur": pass
		if dose and D.sachets > 0: L.append(A.call("emb", "Emballer %s (%d sachets)" % [Empire.DROGUES[dose[0]].n.to_lower(), D.sachets], e, 1.6 * T.duree(), _emballer.bind(dose[0])))
		elif dose: L.append(A.call("sach", "Plus de sachets : en racheter 20 pour 15 €", e, 0.5, func(): jv.dire("20 sachets" if T.acheter_sachets() else "Il te faut 15 €", "aide")))
		elif pese: L.append(A.call("pese", "Peser %s : encore %d" % [Empire.DROGUES[pese[0]].n.to_lower(), int(D.vrac[pese[0]].g)], e, 0.3, _balance.bind(pese[0])))
		elif Taule.nb(D.pochons): L.append(A.call("poche", "Mettre dans tes poches (%d prêts)" % Taule.nb(D.pochons), e, 0.5, func(): var n := T.empocher(); jv.dire("%d pochons sur toi" % n, "or"); P.montrer(T.P)))
	for c in Taule.CACHETTES:
		e = ici.call(c, 1.4); if e > 90: continue
		var n: int = Taule.nb(D.caches[c]); if Taule.nb(D.pochons) + Taule.nb(D.poche) > 0 and n < Taule.CACHETTES[c].max: L.append(A.call("c_" + c, "Cacher %s (%d / %d)" % [Taule.CACHETTES[c].n.to_lower(), n, Taule.CACHETTES[c].max], e, Taule.CACHETTES[c].dur, func(): T.vider_poche(); T.cacher(c); jv.sons.jouer("zip"); P.montrer(T.P)))
		elif n: L.append(A.call("s_" + c, "Reprendre %d pochons" % n, e, Taule.CACHETTES[c].dur * 0.6, func(): T.sortir(c); T.empocher(); jv.sons.jouer("sac"); P.montrer(T.P)))
	e = ici.call("tel"); if e < 99: L.append(A.call("tel", "Téléphoner", e, 0.3, func(): jv.ouvrir("colis")))
	e = ici.call("tele", 1.6); if e < 99: L.append(A.call("tele", "Éteindre la télé" if tele else "Allumer la télé", e + 0.5, 0.2, func(): tele = not tele; P.television(tele)))
	e = ici.call("dormir", 1.5); if e < 99: L.append(A.call("dormir", "Dormir jusqu’à %s" % ("7 h" if jv.V.heure < 6.5 or jv.V.heure > 17 else "la promenade, 9 h" if jv.V.heure < 8.8 else "la promenade, 14 h" if jv.V.heure < 13.5 else "demain, 7 h"), e + 0.35, 1.0, _dormir))
	e = ici.call("lavabo"); if e < 99 and not L: L.append(A.call("lav", "Se passer de l’eau sur le visage", e, 0.6, func(): jv.sons.jouer("eau"); T.P.tension = maxf(0, T.P.tension - 2)))
	if D.colis != null and D.colis.la: var z: Vector3 = P.pts.mur if D.colis.voie == "mur" else P.pts.porte; if Vector2(z.x - q.x, z.z - q.z).length() < 1.5: L.append(A.call("colis", "Ramasser le colis", 0.0, 0.8, func(): T.ouvrir_colis(); jv.sons.jouer("sac"); jv.dire("Pose-toi à la table pour le peser", "or"); P.montrer(T.P)))
	if absf(q.x - 18.4) < 1.6 and absf(q.z) < 2.6 and q.y < 1 and q.z > -30: L.append(A.call("cour", "Sortir dans la cour" if T.cour_ouverte() else "La cour ouvre à 9 h et à 14 h", 0.4, 0.5, _cour))
	if en_cour() and q.distance_to(P.pts.retour) < 2.2: L.append(A.call("retour", "Rentrer", 0.4, 0.4, func(): jv.noir(func(): jv.j.poser(P.o + Vector3(17.5, 0, 0), -PI / 2))))
	if absf(q.y) < 1 and Vector2(q.x - P.pts.refec.x, q.z - P.pts.refec.z).length() < 1.6 and Prison.zone(q) == "nef": L.append(A.call("refec", "Aller manger" if T.moment() == "repas" and T.ouvertes() else "Le réfectoire ouvre à 12 h et à 19 h", 0.4, 0.4, _refec))
	if Prison.zone(q) == "refec":
		if q.distance_to(P.pts.refec_sortie) < 1.8: L.append(A.call("refec_s", "Retourner dans la nef", 0.4, 0.4, func(): jv.noir(func(): jv.j.poser(P.o + P.pts.refec, PI / 2))))
		if absf(q.z - P.pts.service.z) < 1.2 and absf(q.x - P.pts.service.x) < 6.0: L.append(A.call("plateau", "Prendre un plateau", 0.3, 0.8, _manger.bind(0.0)))
	if en_cour():
		jv.complice.actions_dedans(q, L); jv.ciel.actions_dedans(q, L)
		for i in 3: if q.distance_to(P.pts.traction[i]) < 1.3 and not _occupe(P.pts.traction[i]): L.append(A.call("ex_traction", EXOS.traction[0], 0.3, 0.3, commencer.bind("traction", i)))
		for i in 2: if q.distance_to(P.pts.banc[i]) < 1.4: L.append(A.call("ex_banc", EXOS.banc[0], 0.3, 0.3, commencer.bind("banc", i)))
		for i in 2: if q.distance_to(P.pts.halt[i]) < 1.3: var ke: String = ["curls", "epaules"][i]; L.append(A.call("ex_" + ke, EXOS[ke][0], 0.3, 0.3, commencer.bind(ke, i)))
		if q.distance_to(P.pts.sac) < 1.3: L.append(A.call("ex_sac", EXOS.sac[0], 0.3, 0.3, commencer.bind("sac")))
		if q.distance_to(P.pts.basket) < 1.8: L.append(A.call("ex_basket", EXOS.basket[0], 0.5, 0.3, commencer.bind("basket")))
		if q.distance_to(P.pts.cartes) < 1.6: L.append(A.call("cartes", "Jouer aux cartes, 20 € la partie", 0.5, 1.4, _cartes))
		if q.distance_to(P.pts.cantine) < 1.5: L.append(A.call("cantine", "Un sandwich et un café : 8 €", 0.4, 0.6, _manger.bind(8.0)))
		if q.distance_to(P.pts.fontaine) < 1.2: L.append(A.call("lav", "Boire", 0.5, 0.6, func(): jv.sons.jouer("eau"); jv.geste("trinque", "eau"); T.P.tension = maxf(0, T.P.tension - 2)))
	for k in gars:
		var g: Dictionary = gars[k]; var d := lieu(g).distance_to(q); if d > 2.0 or not g.n.visible: continue
		if g.get("sol", 0.0) > 0:
			if not T.P.gars[k].get("fouille", false): L.append(A.call("v_" + k, "Vider ses poches", d * 0.4, 0.9, _vider.bind(k)))
		elif not hs(g): L.append(A.call("g_" + k, "Parler à " + k, d * 0.6, 0.25, func(): jv.ouvrir("gars", k)))
	return L
func _occupe(p: Vector3) -> bool: return gars.values().any(func(g): return lieu(g).distance_to(p) < 0.5)
func _refec() -> void: if T.moment() == "repas" and T.ouvertes(): jv.noir(func(): jv.j.poser(P.o + P.pts.refec_sortie, -PI / 2))
func _cour() -> void:
	if not T.cour_ouverte(): return
	var r := T.palper(); if r.pris: jv.dire("Palpation à la porte : %d pochons saisis" % r.pris, "bad")
	jv.noir(func(): jv.j.poser(P.o + P.pts.retour + Vector3(0, 0, 1.2), 0.0))
func _dormir() -> void:
	var h: float = jv.V.heure; var a: float = 9.0 if h >= 6.5 and h < 8.8 else (14.0 if h >= 8.8 and h < 13.5 else 7.0); var d := fposmod(a - jv.V.heure, 24.0); jv.noir(func(): _passer(d), 0.6)
func _passer(d: float) -> void:
	# par petits bouts : le colis, la fouille, les coins dehors, tout avance
	while d > 0 and jv.detenu: var x := minf(d, 0.25); d -= x; Empire.avancer(x); T.avancer(x)
	if T.moment() != der_moment: der_moment = T.moment()
	P.montrer(T.P); jv.garder()
func _balance(d: String) -> void: jauge = {"d": d, "a": 0.0, "v": 0.85 + 0.25 * randf(), "z": randf_range(0.35, 0.72)}
func _pese() -> void:
	var j: Dictionary = jauge; jauge = null; var e := absf(j.a - j.z); var juste := clampf(1.0 - maxf(0, e - 0.03) / 0.3, 0.1, 1.0); var n := T.peser(j.d, juste); jv.sons.jouer("ok" if juste > 0.8 else "clic"); jv.dire("%d doses, %s" % [n, "au milligramme" if juste > 0.92 else ("correct" if juste > 0.6 else "à peu près")], "or" if juste > 0.6 else "bad"); P.montrer(T.P)
func _emballer(d: String) -> void: var n := T.emballer(d); jv.sons.jouer("zip"); jv.dire("%d pochons prêts" % n, "or"); P.montrer(T.P)
func dessiner(h: HudVille, W: float, H: float) -> void:
	var x := W / 2 - 220; var y := H * 0.58; draw_jauge(h, x, y)
func draw_jauge(h: HudVille, x: float, y: float) -> void:
	h._tx(Hud.T2, x + 220, y - 18, "Arrête l’aiguille dans le vert" + ("   (encore %d)" % exo.n if exo else ""), 24, Hud.IVOIRE, 1); h.draw_rect(Rect2(x, y, 440, 26), Color(0, 0, 0, 0.7)); h.draw_rect(Rect2(x + (jauge.z - 0.13) * 440, y, 0.26 * 440, 26), Color(0.8, 0.7, 0.2, 0.5)); h.draw_rect(Rect2(x + (jauge.z - 0.04) * 440, y, 0.08 * 440, 26), Color(0.3, 0.85, 0.4, 0.85)); h.draw_rect(Rect2(x + jauge.a * 440 - 2, y - 6, 4, 38), Color.WHITE)
func reperes() -> Array:
	var L := []; var D: Dictionary = T.P; if D.colis != null and D.colis.la: L.append([P.o + (P.pts.mur if D.colis.voie == "mur" else P.pts.porte) + Vector3.UP * 0.4, "Colis", Hud.OR])
	for k in gars: var g: Dictionary = gars[k]; var p := P.o + Vector3(g.x, g.y + 2.0, g.z); if p.distance_to(jv.j.position) < 9 and absf(g.y - moi().y) < 2 and g.n.visible and (absf(g.z) < 4.1 or absf(g.z) > 30 or absf(g.x - moi().x) < 2.2): L.append([p, k, Color("a9d2ff") if D.gars[k].ko <= 0 else Color(1, 1, 1, 0.4)])
	if Prison.zone(moi()) == "nef":
		if absf(moi().x - Prison.centre(Prison.MOI).x) > 3: L.append([P.o + Prison.seuil(Prison.MOI) + Vector3.UP * 2.3, "Ta cellule", Hud.OR])
		if T.cour_ouverte(): L.append([P.o + Vector3(18.8, 1.8, 0), "La cour", Color("8fd06a")])
		if T.moment() == "repas": L.append([P.o + P.pts.refec + Vector3.UP * 1.8, "Réfectoire", Color("8fd06a")])
	elif en_cour() and not exo:
		for k in [["traction", P.pts.traction[1], "Muscu"], ["", P.pts.cartes, "Cartes"], ["", P.pts.cantine, "Cantine"], ["", P.pts.basket, "Basket"], ["", P.pts.retour, "Rentrer"]]: if (k[1] as Vector3).distance_to(moi()) > 4.0: L.append([P.o + k[1] + Vector3.UP * 2.2, k[2], Color("8fd06a")])
	return L
func _evt(n: String, d: Variant) -> void:
	match n:
		"info": jv.dire(d[0], d[1])
		"colis":
			if colis: colis.queue_free(); colis = null
			if d: colis = MeshInstance3D.new(); colis.mesh = Maison.mesh("cardboard_box_01"); colis.scale = Vector3.ONE * 0.55; colis.position = P.pts.mur if d.voie == "mur" else P.pts.porte + Vector3(0.1, -0.1, -0.35); P.add_child(colis)
		"fouille": jv.sons.jouer("sting"); jv.sons.jouer("barr"); jv.dire("Fouille de l’étage ! Cache tout avant qu’ils arrivent", "bad")
		"fouillee": jv.sons.jouer("coffre"); jv.dire("Fouille : rien trouvé" if d.pris == 0 and d.vrac <= 0 else "Fouille : %d pochons saisis, un jour de plus%s" % [d.pris, ", et six heures de cachot" if T.P.cachot > 0 else ""], "aide" if d.pris == 0 and d.vrac <= 0 else "bad"); P.montrer(T.P); if T.P.cachot > 0: jv.noir(func(): jv.j.poser(P.o + P.pts.cachot, PI))
