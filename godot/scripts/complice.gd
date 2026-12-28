class_name Complice extends Node
## Entre amis, dans la rue : les gestes (B), la poignée de main, se passer quelque chose, les drapeaux du gang, et l'évasion d'un ami en prison.
const G := [   # geste, nom, durée (0 : jusqu'à ce qu'on bouge)
	["salue", "Saluer", 2.2], ["serre", "Serrer la main", 2.6], ["pouce", "Bien joué", 2.0], ["donne", "Donner quelque chose", 1.6], ["levemains", "Lever les mains", 0.0], ["croise", "Croiser les bras", 0.0], ["assis_sol", "S’asseoir par terre", 0.0], ["fume", "Fumer une cigarette", 0.0],
	["doigt", "", 2.4], ["doigt2", "", 2.8], ["honneur", "", 1.9], ["nargue", "", 2.8], ["bisou", "", 1.9], ["honte", "", 3.0], ["pleure", "", 3.0], ["chut", "", 2.0], ["oeil", "", 3.9], ["muscles", "", 5.6], ["applaudit", "", 4.0], ["gorge", "", 1.8], ["reverence", "", 2.4], ["dab", "", 2.6], ["victoire", "", 4.0], ["ventre", "", 4.0]]
const VEXE := ["doigt", "doigt2", "honneur", "nargue", "gorge"]      # celui qui est devant le prend mal
const CHARGE := 2500.0         # la charge pour le mur de la prison
const MECHE := 6.0
const TROU := 100.0            # secondes avant que les gardiens rebouchent
var jv: JeuVille
var an := ""; var t := 0.0; var dur := 0.0
var charge := false
var meche := {}                # côté du mur -> secondes
var breche := {}               # côté du mur -> secondes qui restent
var trous := {}                # côté -> décor
var drapeaux := {}             # quartier -> [mât, ce qu'il montre]
var _t := 0.0
func _init(v: JeuVille) -> void: jv = v; name = "Complice"
func voisin(d := 2.3) -> int:   # l'ami le plus proche
	var r := -1
	for i in jv.coop.A: var a: Dictionary = jv.coop.A[i]; if a.dans == jv.coop.dans() and a.bord < 0 and a.f & 48 == 0: var e: float = a.p.distance_to(jv.j.position); if e < d: d = e; r = i
	return r
func libre() -> bool: return jv.auto == null and jv.passe < 0 and jv.j.terre <= 0 and not jv.a_terre and not jv.j.cloue and jv.sorties.mode == "" and jv.conso.en.is_empty() and jv.piece is not Fabrique
func faire(k: String, de_loin := false) -> bool:
	if not libre() or jv.j.an != "" and jv.j.an != an: return false
	if k == "fume": return _fumer()
	if k in ["serre", "donne"]:
		var i := voisin(); if i >= 0:
			var d: Vector3 = jv.coop.A[i].p - jv.j.position; jv.j.lacet = atan2(d.x, d.z); jv.j.cap = jv.j.lacet
			if k == "serre" and not de_loin: jv.coop.envoyer(i, "main", [])
			if k == "donne" and not de_loin: jv.ouvrir("donner", i); return true
		elif k == "donne": jv.dire("Approche-toi d’un ami", "aide"); return false
	jv.armes.ranger(); an = k; jv.j.an = k; t = 0.0; dur = 0.0; for q in G: if q[0] == k: dur = q[2]
	if k in Mimes.L: _scene(true)
	if k in VEXE: _provoquer()
	return true
func _fumer() -> bool:
	for q in jv.conso.poche(): if q[1] == "tabac": return jv.conso.prendre(q)
	jv.dire("Tu n’as pas de cigarettes", "aide"); return false
func arreter() -> void:
	if an != "" and jv.j.an == an: jv.j.an = ""
	_scene(false)
	an = ""
## pour rire, on se voit : la caméra passe derrière et tourne librement autour de lui
var _tiers := false; var scene := false
func _scene(o: bool) -> void:
	if o == scene: return
	scene = o; jv.j.libre = o
	if o: _tiers = jv.j.tiers; jv.j.tiers = true
	else: jv.j.tiers = _tiers; if jv.j.bouge == Vector2.ZERO: jv.j.lacet = jv.j.cap
## un passant moqué réagit ; un policier aussi
func _provoquer() -> void:
	if jv.piece or jv.detenu: return
	var p: Vector3 = jv.j.position; var f := Vector3(sin(jv.j.cap), 0, cos(jv.j.cap)); var b := {}; var m := 7.0
	for q in jv.vie.gens: var d: Vector3 = q.n.position - p; var e := d.length(); if e < m and e > 0.1 and d.dot(f) / e > 0.5 and q.n.visible and not q.get("ko", false): m = e; b = q
	if b: jv.bagarre.embrouiller(b)
	if jv.vie.etoiles == 0 and jv.vie.flics.any(func(c): return is_instance_valid(c.a) and c.a.position.distance_to(p) < 14.0): jv.vie.chercher(1); jv.dire("Outrage à agent ! Ils n’ont pas ri", "bad")
func pas(dt: float) -> void:
	if an != "": t += dt; if jv.j.an != an or jv.etat == "pied" and jv.j.bouge != Vector2.ZERO or dur > 0 and t > dur or not libre(): arreter()
	for s in meche.keys():
		meche[s] -= dt; if meche[s] <= 0: meche.erase(s); sauter(s, true); jv.coop.dit("mur", [s])
	for s in breche.keys():
		breche[s] -= dt; if breche[s] <= 0: breche.erase(s); if trous.has(s): trous[s].queue_free(); trous.erase(s)
	_t -= dt; if _t <= 0: _t = 1.0; _drapeaux()

# ───── se passer quelque chose
func donnables() -> Array:   # [sorte, clé, nom, combien au plus, pas]
	var L := [["argent", "", "Des billets", Campagne.C.argent, 500.0]]; for d in jv.V.sac: if jv.V.sac[d].g >= 1.0: L.append(["drogue", d, Empire.DROGUES[d].n, jv.V.sac[d].g, 10.0])
	for k in jv.V.butin: if int(jv.V.butin[k]) > 0: L.append(["objet", k, Campagne.OBJ[k].n, float(jv.V.butin[k]), 1.0])
	return L
func donner(i: int, q: Array, n: float) -> bool:
	n = minf(n, q[3]); if n <= 0 or not jv.coop.A.has(i): return false
	match q[0]:
		"argent": if not Reseau.gang.donner(i, n): return false
		"drogue": var pur: float = jv.V.sac[q[1]].pur; Empire.retirer(jv.V.sac, q[1], n); jv.coop.envoyer(i, "don", ["drogue", q[1], n, pur])
		"objet":
			n = floorf(n); jv.V.butin[q[1]] = int(jv.V.butin[q[1]]) - int(n); if jv.V.butin[q[1]] <= 0: jv.V.butin.erase(q[1])
			jv.coop.envoyer(i, "don", ["objet", q[1], n, 0.0])
	jv.sons.jouer("sac"); jv.garder(); return true
func recu(i: int, n: String, a: Array) -> void:
	match n:
		"main": if jv.etat == "pied": faire("serre", true); jv.dire("%s te serre la main" % jv.coop.nom(i), "or")
		"don":
			var x := clampf(float(a[2]), 0, 5000); var k := str(a[1])
			if a[0] == "drogue" and Empire.DROGUES.has(k): Empire.melanger(jv.V.sac, k, x, clampf(float(a[3]), 0, 1)); jv.dire("%s te passe %d %s de %s" % [jv.coop.nom(i), int(x), Empire.DROGUES[k].u, Empire.DROGUES[k].n.to_lower()], "or")
			elif a[0] == "objet" and Campagne.OBJ.has(k): jv.V.butin[k] = int(jv.V.butin.get(k, 0)) + int(x); jv.dire("%s te passe : %s" % [jv.coop.nom(i), Campagne.OBJ[k].n], "or")
			jv.sons.jouer("sac"); jv.garder()
		"mur": sauter(-1.0 if float(a[0]) < 0 else 1.0, false)

# ───── l'évasion : un ami est dedans, les autres font sauter le mur de la cour pendant la promenade
func dedans() -> Array: return jv.coop.A.keys().filter(func(i): return jv.coop.A[i].dans == 900010)
func acheter() -> bool:
	if charge or not Empire.payer(CHARGE, false, "sale"): return false
	charge = true; jv.guide.aller(jv.geole.lieu_lancer(1.0), "Le mur de la prison"); return true
static func promenade() -> bool: var h: float = Empire.V().heure; return h >= 9.0 and h < 11.5 or h >= 14.0 and h < 18.0
func actions(p: Vector3, L: Array) -> void:
	if p.distance_to(jv.geole.o) > 140.0: return
	for s in [-1.0, 1.0]:
		var d := jv.geole.lieu_lancer(s).distance_to(p); if d > 3.6 or not charge or meche.has(s) or breche.has(s): continue
		if promenade(): L.append(JeuVille._a("charge", "Poser la charge contre le mur", 0.0, 5.0, func(): charge = false; meche[s] = MECHE; jv.sons.jouer("zip"); jv.dire("Recule ! %d secondes" % int(MECHE), "bad")))
		else: L.append(JeuVille._a("charge", "Attends la promenade : 9 h ou 14 h", 0.0, 0.3, func(): jv.dire("Ton ami n’est dans la cour que de 9 h à 11 h 30 et de 14 h à 18 h", "aide")))
func sauter(s: float, moi: bool) -> void:
	breche[s] = TROU; var G_ := jv.geole; var p := G_.monde(Vector3(s * Geole.X, 0, 22.0)); jv.fourgon.boum_vu(p + Vector3.UP * 1.4); trous[s] = _trou(p, s)
	if moi: jv.vie.effrayer(p, 120.0); jv.vie.chercher(4); jv.dire("Le mur est ouvert. Attends-le ici", "or")
	if jv.detenu: jv.sons.jouer("boum", null, 2); jv.hud.secousse = 1.0; jv.hud.carte("Le mur a sauté", "C’est maintenant", "Cours vers le trou, au fond de la cour" if jv.detenu.en_cour() else "Sors dans la cour, vite"); _trou_dedans(s)
func _trou(p: Vector3, s: float) -> Node3D:   # un trou noir irrégulier et des gravats de chaque côté
	var n := Node3D.new(); jv.add_child(n); n.position = p; n.rotation.y = -PI / 2; _briser(n, s); return n
func _trou_dedans(s: float) -> void:
	var n := Node3D.new(); jv.detenu.P.add_child(n); n.position = Vector3(s * 26.0, 0, 62.0); _briser(n, s)
static func _briser(n: Node3D, s: float) -> void:
	var noir := StandardMaterial3D.new(); noir.albedo_color = Color(0.015, 0.014, 0.013); noir.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; var bet := StandardMaterial3D.new(); bet.albedo_texture = load("res://assets/tex/beton.webp"); bet.uv1_triplanar = true; bet.uv1_scale = Vector3.ONE * 0.4; bet.albedo_color = Color(0.72, 0.70, 0.66); var g := RandomNumberGenerator.new(); g.seed = 5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := []; for i in 15: var a := PI * i / 14.0; P.append(Vector3(0, sin(a) * 2.6 * g.randf_range(0.82, 1.12) + 0.02, cos(a) * 1.7 * g.randf_range(0.85, 1.15)))
	for x in [-0.42, 0.42]: for i in 14: for q in [Vector3(0, 0.02, 0), P[i], P[i + 1]]: st.add_vertex(q + Vector3(x, 0, 0))
	var m := MeshInstance3D.new(); m.mesh = st.commit(); noir.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = noir; n.add_child(m)
	for i in 46:
		var c := MeshInstance3D.new(); var b := BoxMesh.new(); var k := g.randf_range(0.10, 0.62) if i > 6 else g.randf_range(0.7, 1.1); b.size = Vector3(k, k * 0.6, k * 0.8); c.mesh = b; c.material_override = bet; c.position = Vector3(g.randf_range(-3.6, 3.6), k * 0.22, g.randf_range(-2.6, 2.6)); c.rotation = Vector3(g.randf() * 0.7, g.randf() * TAU, g.randf() * 0.7); n.add_child(c)
	for i in 14: if i % 2 == 0: var f := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.012; y.bottom_radius = 0.012; y.height = 0.5; f.mesh = y; f.position = P[i]; f.rotation = Vector3(g.randf(), 0, g.randf() * 2.0); f.material_override = noir; n.add_child(f)
## dans la cour, devant le trou
func actions_dedans(q: Vector3, L: Array) -> void:
	for s in breche: if Vector2(q.x - s * 26.0, q.z - 62.0).length() < 3.4: L.append(JeuVille._a("fuir", "Passer par le trou !", -1.0, 0.6, evader.bind(s)))
func evader(s: float) -> void:
	var V: Dictionary = jv.V; Empire.sale(V.prison.argent); V.casier = int(V.casier) + 1; V.prison = null; var p := jv.geole.lieu_lancer(s)
	jv.noir(func(): jv.detenu.queue_free(); jv.detenu = null; jv._dehors(jv.geole.porte()); jv.poser(p, 0.0); jv.habit(); jv.vie.chercher(4); jv.hud.carte("Évadé", "Merci les amis", "La police arrive. Montez, et roulez !"); Progression.gain("fuite", "", 1.0); jv.garder(), 0.4)

# ───── nos drapeaux
func _drapeaux() -> void:
	if jv.piece: return
	var sig := "%s %s" % [Blason.B().logo, Blason.B().coul]
	for q in Territoire.Q:
		var o := Territoire.a_moi(q); if drapeaux.has(q) and (not o or drapeaux[q][1] != sig): drapeaux[q][0].queue_free(); drapeaux.erase(q)
		if o and not drapeaux.has(q): var p := _place(q); var n := Blason.drapeau(); jv.add_child(n); n.position = Vector3(p.x, Ville.sol(p.x, p.z), p.z); drapeaux[q] = [n, sig]
func _place(q: String) -> Vector3: var k: String = Territoire.Q[q].k; return (jv.point(k) if k else jv.place_de("neon")[0]) + Vector3(-1.6, 0, 1.2)
