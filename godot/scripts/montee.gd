class_name Montee extends Node3D
## Les montées chronométrées : on s'arrête au départ d'une route de montagne, on mise, on grimpe. Trois temps à battre, ton record, et les amis partent en même temps.
const E := {   # suite de morceaux de route [route, du début ou de la fin], temps d'or, d'argent, de bronze en km/h de moyenne
	"col": {"n": "La montée du col", "s": [["col", 14, 720]], "v": [92, 76, 60]},
	"sommet": {"n": "Jusqu’à la neige", "s": [["col", 14, -1], ["sommet", 2, 340]], "v": [88, 73, 58]},
	"ouest": {"n": "Le versant ouest", "s": [["col", -14, 760]], "v": [86, 72, 57]},
	"corniche": {"n": "La Corniche", "s": [["corniche", 14, 560]], "v": [84, 70, 55]}}
const MISE := 500.0
const PRIX := [7000.0, 3200.0, 1200.0]     # une fois par jour et par temps battu
const MEDAILLE := ["or", "argent", "bronze"]
const COUL := [Color("ffd25a"), Color("d5dde6"), Color("d08a50")]
const PAS := 340.0
var jv: JeuVille
var id := ""
var P := PackedVector3Array()
var L := 0.0
var portes: Array = []        # [position, travers]
var ip := 0
var t := 0.0
var compte := 0.0
var loin := 0.0
var gr: Node3D
var ec: Control
var _dit := 9
static var _tr := {}
func _init(v: JeuVille) -> void: jv = v; name = "Montee"
static func C() -> Dictionary:
	var V := Empire.V()
	if not V.has("montees"): V.montees = {}
	return V.montees
func de(k: String) -> Dictionary: return C().get_or_add(k, {"t": 0.0, "auto": "", "jour": [-1, -1, -1]})
## le tracé d'une montée : ses points, dans l'ordre où l'on roule
static func trace(k: String) -> PackedVector3Array:
	if _tr.has(k): return _tr[k]
	var r := PackedVector3Array()
	for q in E[k].s:
		var R: Array = Dehors.D.routes[q[0]].p; var a: int = q[1] if q[1] >= 0 else R.size() + q[1]; var b: int = q[2]
		if b < 0:   # jusqu'à l'embranchement de la route d'après
			var z: Array = Dehors.D.routes.sommet.p[0]; var m := 1e9; for i in R.size(): var e := Vector2(R[i][0] - z[0], R[i][2] - z[2]).length(); if e < m: m = e; b = i
		b = mini(b, R.size() - 6); var pas := 1 if b > a else -1
		while a != b: r.append(Vector3(R[a][0], R[a][1], R[a][2])); a += pas
	_tr[k] = r; return r
static func longueur(k: String) -> float:
	var T := trace(k); var s := 0.0
	for i in T.size() - 1: s += T[i].distance_to(T[i + 1])
	return s
static func temps(k: String, m: int) -> float: return longueur(k) / (E[k].v[m] / 3.6)
static func depart(k: String) -> Vector3: return trace(k)[0]
static func chrono(x: float) -> String: var q := roundi(x * 10.0); return "%d:%02d,%d" % [q / 600, q / 10 % 60, q % 10]
func en_cours() -> bool: return id != ""
func au_volant(a: Auto, A: Array) -> void:
	if en_cours() or jv.vie.etoiles: return
	for k in E:
		if depart(k).distance_to(a.position) > 11.0: continue
		var d := de(k); A.append(JeuVille._a("montee_" + k, "%s, %s : miser %s%s" % [E[k].n, Guide.dist(longueur(k)), Campagne.eur(MISE), ("   Ton record : " + chrono(d.t)) if d.t > 0 else ""], 0.2, 0.7, func(): miser(k)))
func miser(k: String) -> void:
	if not Empire.payer(MISE, true): jv.dire("Il te faut %s pour miser" % Campagne.eur(MISE), "bad"); return
	partir(k)
	if jv.coop.actif(): jv.coop.dit("depart", [k])
## un ami lance la montée : si on est garé à côté de lui, on part avec
func invite(k: String, qui: String) -> void:
	if not E.has(k) or en_cours() or jv.auto == null or jv.auto.position.distance_to(depart(k)) > 26.0: return
	if Empire.payer(MISE, true): partir(k); jv.dire("%s lance la course !" % qui, "or")
func partir(k: String) -> void:
	id = k; P = trace(k); L = longueur(k); portes = []; ip = 0; t = 0.0; compte = 3.6; loin = 0.0; _dit = 9; var s := 0.0; var pr := PAS
	for i in range(1, P.size()):
		s += P[i].distance_to(P[i - 1])
		if s >= pr and L - s > 120.0 or i == P.size() - 1: var u := (P[i] - P[i - 1]).normalized(); portes.append([P[i], Vector3(u.z, 0, -u.x).normalized(), i == P.size() - 1]); pr += PAS
	gr = Node3D.new(); add_child(gr); for q in portes: _porte(q)
	ec = Control.new(); ec.set_anchors_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; ec.draw.connect(_dessine); jv.hud.add_child(ec); jv.auto.vit = Vector2.ZERO
func _porte(q: Array) -> void:   # deux mâts et une bannière ; la dernière est à damier
	var n := Node3D.new(); gr.add_child(n); n.position = q[0]; n.basis = Basis(q[1], Vector3.UP, q[1].cross(Vector3.UP)); var co: Color = Color(0.92, 0.92, 0.90) if q[2] else Color(1.0, 0.55, 0.10); var fer := StandardMaterial3D.new(); fer.albedo_color = Color(0.15, 0.15, 0.17); fer.metallic = 0.5; fer.roughness = 0.5
	var lu := StandardMaterial3D.new(); lu.albedo_color = co; lu.emission_enabled = true; lu.emission = co; lu.emission_energy_multiplier = 1.6; q.append(lu)
	for s in [-1.0, 1.0]: _b(n, Vector3(s * 5.6, 2.6, 0), Vector3(0.16, 5.6, 0.16), fer); _b(n, Vector3(s * 5.6, 3.0, 0.10), Vector3(0.10, 3.4, 0.05), lu); _b(n, Vector3(s * 5.6, 3.0, -0.10), Vector3(0.10, 3.4, 0.05), lu)
	if not q[2]: _b(n, Vector3(0, 5.3, 0), Vector3(11.3, 0.16, 0.16), fer); _b(n, Vector3(0, 5.12, 0), Vector3(11.0, 0.08, 0.20), lu); return
	var no := StandardMaterial3D.new(); no.albedo_color = Color(0.03, 0.03, 0.03); var bl := StandardMaterial3D.new(); bl.albedo_color = Color(0.9, 0.9, 0.9)
	for i in 22: for j in 2: _b(n, Vector3(-5.35 + i * 0.51, 4.8 + j * 0.51, 0), Vector3(0.51, 0.51, 0.08), no if (i + j) % 2 else bl)
static func _b(n: Node3D, p: Vector3, d: Vector3, m: Material) -> void: var x := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = d; b.material = m; x.mesh = b; x.position = p; x.visibility_range_end = 900.0; n.add_child(x)
func pas(dt: float) -> void:
	if not en_cours(): return
	if ec: ec.queue_redraw()
	if jv.auto == null or jv.piece != null: finir(false, "Tu es descendu : la mise est perdue"); return
	if compte > 0.0:
		compte -= dt; jv.auto.vit = Vector2.ZERO; var k := ceili(compte - 0.6)
		if k != _dit and k >= 0: _dit = k; jv.sons.jouer("clic" if k > 0 else "ok")
		return
	t += dt; var p := jv.auto.position; var q: Array = portes[ip]; var v: Vector3 = p - q[0]
	if absf(v.dot(q[1])) < 7.5 and absf(v.dot(q[1].cross(Vector3.UP))) < 7.0 and absf(v.y) < 8.0:
		(q[3] as StandardMaterial3D).emission = Color(0.2, 1.0, 0.4); (q[3] as StandardMaterial3D).albedo_color = Color(0.2, 1.0, 0.4); ip += 1; jv.sons.jouer("clic")
		if ip >= portes.size(): finir(true); return
	var r := Dehors.route(p.x, p.z, 40.0); loin = 0.0 if r else loin + dt
	if loin > 6.0: finir(false, "Trop loin de la route : la mise est perdue")
	elif t > temps(id, 2) * 2.2: finir(false, "Trop lent : tout le monde est rentré")
func finir(bon: bool, mot := "") -> void:
	var k := id; id = ""; if ec: ec.queue_free(); ec = null
	var g := gr; gr = null; if g: get_tree().create_timer(6.0).timeout.connect(func(): if is_instance_valid(g): g.queue_free())
	if not bon: jv.dire(mot, "bad"); jv.sons.jouer("non"); return
	var d := de(k); var x := 0.0; var m := -1; var rec: bool = d.t <= 0.0 or t < d.t
	for i in [2, 1, 0]: if t <= temps(k, i):
		m = i
		if int(d.jour[i]) != int(jv.V.jour): d.jour[i] = int(jv.V.jour); x += PRIX[i]
	if rec: d.t = t; d.auto = jv.auto.modele
	if x > 0: Campagne.C.argent += x + MISE; Progression.gain("montee", "", 1.0 - m * 0.4)
	elif m >= 0: Campagne.C.argent += MISE
	jv.sons.jouer("sting" if m == 0 else ("caisse" if m > 0 else "ok")); jv.hud.carte(chrono(t), "%s%s" % [E[k].n, ", temps en " + MEDAILLE[m] if m >= 0 else ""], ("Record battu ! " if rec else "") + ("Tu gagnes " + Campagne.eur(x) if x > 0 else ("Mise rendue" if m >= 0 else "Bronze à battre : " + chrono(temps(k, 2)))))
	jv.garder(); if jv.coop.actif(): jv.coop.dit("montee", [k, t])
func reperes() -> Array:
	var r := []; for k in E: var d := de(k); r.append([depart(k), "W", Color("f0a040"), E[k].n + (", " + chrono(d.t) if d.t > 0 else ""), "t_" + k])
	return r
static func infos(k: String) -> Array: return ["%s. Or : %s, argent : %s, bronze : %s" % [Guide.dist(longueur(k)), chrono(temps(k, 0)), chrono(temps(k, 1)), chrono(temps(k, 2))], "Arrête-toi au départ, en voiture ou à moto"]
func _dessine() -> void:
	if ec == null or not en_cours(): return
	var W := ec.size.x; var f: Font = Hud.T1
	if compte > 0.0:
		var k := ceili(compte - 0.6); var s := str(k) if k > 0 else "Partez !"; ec.draw_string_outline(f, Vector2(0, 420), s, HORIZONTAL_ALIGNMENT_CENTER, W, 150, 14, Color(0, 0, 0, 0.7)); ec.draw_string(f, Vector2(0, 420), s, HORIZONTAL_ALIGNMENT_CENTER, W, 150, Hud.OR); return
	var m := 0; while m < 2 and t > temps(id, m): m += 1
	var R := Rect2(W / 2 - 210, 26, 420, 104); ec.draw_style_box(Menus.carte(Color(0.02, 0.024, 0.031, 0.86), Color(1, 1, 1, 0.10), 10, 10), R); ec.draw_string(f, Vector2(R.position.x, 82), chrono(t), HORIZONTAL_ALIGNMENT_CENTER, 420, 52, Hud.IVOIRE)
	var bas := "%s : %s" % [MEDAILLE[m].capitalize(), chrono(temps(id, m))] if t <= temps(id, 2) else "Trop tard pour le bronze"; ec.draw_string(Hud.T2, Vector2(R.position.x + 20, 114), bas, HORIZONTAL_ALIGNMENT_LEFT, 250, 22, COUL[m]); ec.draw_string(Hud.T2, Vector2(R.position.x + 250, 114), "Portique %d sur %d" % [mini(ip + 1, portes.size()), portes.size()], HORIZONTAL_ALIGNMENT_RIGHT, 150, 20, Color(Hud.IVOIRE, 0.85))
	if loin > 0.5: ec.draw_string(f, Vector2(0, 190), "Reviens sur la route", HORIZONTAL_ALIGNMENT_CENTER, W, 34, Hud.ROUGE)
