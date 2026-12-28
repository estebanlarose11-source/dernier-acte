class_name Maison extends Piece
## L'intérieur de n'importe quel bâtiment, fabriqué d'après son numéro : toujours le même quand on y revient.
static var MES := {}
static func charger() -> void:
	if MES: return
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_meubles.json")); var MAT := Ville.matieres(J._mat); var s: Node3D = load("res://assets/ville/meubles.glb").instantiate()
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var m := n.mesh; for k in m.get_surface_count(): m.surface_set_material(k, MAT[str(m.surface_get_material(k).resource_name).get_slice(".", 0)])
		MES[str(n.name)] = m
	s.free()
	for i in 4:
		MES["conteneur%d" % i] = _conteneur([Color("7e2a20"), Color("1d4c66"), Color("385c36"), Color("a5661f")][i])
## un conteneur de port : tôles pliées en vrai relief, cadre, coins, portes avec leurs barres
static func _conteneur(c: Color) -> ArrayMesh:
	var t := StandardMaterial3D.new(); t.albedo_color = c; t.roughness = 0.62; t.metallic = 0.25; var f := t.duplicate(); f.albedo_color = c.darkened(0.3); var g := StandardMaterial3D.new(); g.albedo_color = Color("8d9094"); g.metallic = 0.8; g.roughness = 0.45
	var tol := SurfaceTool.new(); tol.begin(Mesh.PRIMITIVE_TRIANGLES); var cad := SurfaceTool.new(); cad.begin(Mesh.PRIMITIVE_TRIANGLES); var bar := SurfaceTool.new(); bar.begin(Mesh.PRIMITIVE_TRIANGLES); var por := SurfaceTool.new(); por.begin(Mesh.PRIMITIVE_TRIANGLES)   # à part : les pavés sont numérotés, pas les tôles
	_tole(tol, Vector3(1.21, 0.12, -2.95), Vector3(0, 0, 5.9), Vector3(0, 2.36, 0)); _tole(tol, Vector3(-1.21, 0.12, 2.95), Vector3(0, 0, -5.9), Vector3(0, 2.36, 0)); _tole(tol, Vector3(-1.15, 0.12, -3.02), Vector3(2.3, 0, 0), Vector3(0, 2.36, 0)); _tole(tol, Vector3(-1.15, 2.56, -2.95), Vector3(0, 0, 5.9), Vector3(2.3, 0, 0))
	for x in [-1.16, 1.16]:
		for z in [-2.97, 2.97]: _pave(cad, Vector3(x, 1.295, z), Vector3(0.12, 2.59, 0.12)); for y in [0.06, 2.53]: _pave(cad, Vector3(x, y, z), Vector3(0.19, 0.125, 0.19))
		for y in [0.07, 2.53]: _pave(cad, Vector3(x, y, 0), Vector3(0.10, 0.12, 5.9))
	for y in [0.07, 2.53]: for z in [-2.98, 2.98]: _pave(cad, Vector3(0, y, z), Vector3(2.3, 0.12, 0.10))
	for x in [-0.565, 0.565]: _pave(por, Vector3(x, 1.3, 2.96), Vector3(1.11, 2.36, 0.06)); for y in [0.45, 1.3, 2.15]: _pave(cad, Vector3(x, y, 2.99), Vector3(1.0, 0.07, 0.03))
	for x in [-0.86, -0.28, 0.28, 0.86]: _pave(bar, Vector3(x, 1.3, 3.03), Vector3(0.035, 2.4, 0.035)); _pave(bar, Vector3(x * 0.86, 1.05, 3.05), Vector3(0.26, 0.04, 0.03))
	var m := ArrayMesh.new(); for q in [[tol, t], [por, t], [cad, f], [bar, g]]: q[0].set_material(q[1]); q[0].commit(m)
	return m
static func _pave(st: SurfaceTool, c: Vector3, t: Vector3) -> void: var b := BoxMesh.new(); b.size = t; st.append_from(b, 0, Transform3D(Basis.IDENTITY, c))
## une paroi pliée, de o, le long de l, haute de h ; l'extérieur est du côté de h × l
static func _tole(st: SurfaceTool, o: Vector3, l: Vector3, h: Vector3) -> void:
	var n := h.cross(l).normalized(); var d := l.normalized(); var k := roundi(l.length() / 0.28); var pas := l.length() / k; var P := []
	for i in k: for q in [[0.0, 0.0], [0.34, 0.0], [0.5, -0.045], [0.84, -0.045]]: P.append(o + d * (i + q[0]) * pas + n * q[1])
	P.append(o + l)
	for i in P.size() - 1:
		var a: Vector3 = P[i]; var b: Vector3 = P[i + 1]; var no := h.cross(b - a).normalized()
		for q in [a, b, a + h, b, b + h, a + h]: st.set_normal(no); st.set_uv(Vector2.ZERO); st.add_vertex(q)
static func mesh(n: String) -> Mesh: charger(); return MES[n]

const TAILLES := {"appart": [11.0, 9.5], "maison": [12.0, 12.0], "villa": [17.0, 16.0], "bureau": [15.0, 14.0], "entrepot": [18.0, 22.0], "boutique": [9.0, 11.0], "musee": [20.0, 20.0], "eglise": [14.0, 24.0], "golf": [64.0, 24.0]}
## les plans : [à gauche du couloir, à droite], de la porte vers le fond. Le numéro du bâtiment choisit, toujours le même pour une adresse.
const PROG := {
	"appart": [[["salon", "cuisine"], ["chambre", "bain"]], [["chambre", "bain"], ["salon", "cuisine"]], [["cuisine", "salon"], ["bain", "chambre"]], [["bain", "chambre"], ["cuisine", "salon"]], [["salon", "bain"], ["cuisine", "chambre"]], [["salon", "cuisine"], ["buanderie", "bain", "chambre"]]],
	"maison": [[["salon", "cuisine"], ["chambre", "bain", "enfant"]], [["chambre", "bain", "enfant"], ["cuisine", "salon"]], [["salon", "buanderie", "cuisine"], ["enfant", "bain", "chambre"]], [["cuisine", "salon"], ["jeux", "bain", "chambre"]], [["bain", "salon"], ["cuisine", "buanderie", "chambre"]], [["salon", "bureau"], ["cuisine", "bain", "chambre"]]],
	"villa": [[["grand_salon", "cuisine"], ["bureau", "bain", "maitre", "enfant"]], [["bureau", "maitre", "dressing", "bain"], ["grand_salon", "cuisine"]], [["cuisine", "grand_salon"], ["sport", "bain", "maitre", "dressing"]], [["grand_salon", "jeux"], ["cuisine", "bureau", "bain", "maitre"]]]}
const DORMEUR := {"appart": 1, "maison": 2, "villa": 2, "golf": 6}
var bat := {}
var genre := "appart"
var W := 11.0
var P := 9.5
var riche := 0         # 0 modeste, 1 aisé, 2 fortune
var lits: Array = []   # où dormir : [position, cap]
var assis: Array = []  # où attendre éveillé
var sortie := Vector3.ZERO
var entree := Vector3.ZERO
var alarme := false
var nuit := 0.0
const H := 2.7

func _init(b0: Dictionary, n: float) -> void:
	super._init(); charger(); bat = b0; genre = b0.genre if TAILLES.has(b0.genre) else "appart"; o = Vector3(0, -200, 0); position = o; g.seed = hash("%d-%s" % [b0.id, b0.m]); nuit = n; riche = int(b0.get("riche", {"villa": 2, "bureau": 1, "musee": 2, "maison": g.randi() % 2}.get(genre, 1 if g.randf() < 0.22 else 0)))
	W = TAILLES[genre][0] * (g.randf_range(0.94, 1.12)); P = TAILLES[genre][1] * g.randf_range(0.94, 1.08); entree = Vector3(0, 0, P / 2 - 0.9); sortie = Vector3(0, 0, P / 2 - 0.1); alarme = riche == 2 or genre in ["bureau", "musee"] or riche == 1 and g.randf() < 0.4
	if PROG.has(genre): _logement()
	else: call("_" + genre)
	b(Vector3(0, 1.05, P / 2 - 0.03), Vector3(0.95, 2.1, 0.06), mat("bois", Color(0.55, 0.42, 0.32), 0.6)); b(Vector3(0.36, 1.02, P / 2 - 0.09), Vector3(0.12, 0.03, 0.06), mat("", Color(0.8, 0.7, 0.45), 1, 0.25, 0.9))
	if alarme: b(Vector3(0.9, 1.45, P / 2 - 0.1), Vector3(0.16, 0.22, 0.04), mat("", Color(0.9, 0.9, 0.88))); b(Vector3(0.9, 1.5, P / 2 - 0.125), Vector3(0.1, 0.05, 0.01), lum(Color(1, 0.2, 0.1), 3))
	finir(); mur(Vector3(0, 1.3, P / 2 + 0.2), Vector3(W, 3, 0.4))
func _sol(x: float, z: float, w: float, p: float, m: Material, pl: Material, h := H) -> void: b(Vector3(x, -0.05, z), Vector3(w, 0.1, p), m); b(Vector3(x, h + 0.05, z), Vector3(w, 0.1, p), pl)
func _fenetre(p: Vector3, r: float, w := 1.3, h := 1.3) -> void:   # le ciel derrière les carreaux, des rideaux
	var B := Basis(Vector3.UP, r); var c := Color(0.62, 0.78, 1.0).lerp(Color(0.05, 0.07, 0.16), nuit); b(p, Vector3(w, h, 0.03), lum(c, lerpf(1.6, 0.5, nuit)), false, r); var bl := mat("", Color(0.92, 0.91, 0.88), 1, 0.5)
	for q in [[0, h / 2, w + 0.14, 0.09], [0, -h / 2, w + 0.2, 0.09], [0, 0, 0.05, h], [-w / 2, 0, 0.08, h], [w / 2, 0, 0.08, h], [0, 0, w, 0.04]]: b(p + B * Vector3(q[0], q[1], 0.05), Vector3(q[2], q[3], 0.09), bl, false, r)
	var ri := mat("rideau", [Color(0.7, 0.62, 0.52), Color(0.42, 0.5, 0.6), Color(0.62, 0.34, 0.3), Color(0.5, 0.56, 0.42)][int(absf(p.x * 3 + p.z)) % 4], 0.8, 1.0); for s in [-1.0, 1.0]: b(p + B * Vector3(s * (w / 2 + 0.16), -0.12, 0.14), Vector3(0.36, h + 0.6, 0.07), ri, false, r)
	b(p + B * Vector3(0, h / 2 + 0.24, 0.15), Vector3(w + 0.9, 0.03, 0.03), mat("", Color(0.3, 0.22, 0.14), 1, 0.4), false, r)
	if nuit < 0.6: var l := lampe(o * 0 + p + B * Vector3(0, 0, 0.8), Color(0.8, 0.88, 1.0), 1.1 * (1.0 - nuit), 5.0)
func _logement() -> void:
	var mu: Array = [[mat("papier_peint", [Color(0.86, 0.8, 0.68), Color(0.72, 0.78, 0.74), Color(0.85, 0.72, 0.66), Color(0.7, 0.74, 0.82)][g.randi() % 4], 0.5)], [mat("platre", [Color(0.88, 0.85, 0.78), Color(0.8, 0.84, 0.86)][g.randi() % 2], 0.4)], [mat("boiserie", Color(0.86, 0.82, 0.74), 0.4), mat("platre", Color(0.9, 0.88, 0.84), 0.4)]][riche]; var m: Material = mu[g.randi() % mu.size()]; if genre == "bureau": m = mat("platre", Color(0.86, 0.88, 0.9), 0.4)
	var pl := mat("plafond", Color(0.94, 0.93, 0.9), 0.3); var pa := mat("parquet", [Color(0.9, 0.85, 0.8), Color(0.75, 0.68, 0.62)][g.randi() % 2], 0.45, 0.45); var c := 0.85 if genre != "villa" else 1.3
	if genre == "bureau": pa = mat("moquette", Color(0.5, 0.55, 0.62), 0.5, 1.0)
	_sol(0, 0, c * 2, P, pa if genre != "villa" else mat("marbre", Color(0.9, 0.88, 0.84), 0.35, 0.18), pl)
	cloison(Vector2(-c, -P / 2), Vector2(c, -P / 2), 0, H, m); cloison(Vector2(-c, P / 2), Vector2(c, P / 2), 0, H, m); _tableau(Vector3(0, 1.6, -P / 2 + 0.09), 0)
	for l in int(P / 5.5) + 1: var z := P / 2 - 2.2 - l * 5.0; lampe(Vector3(0, H - 0.5, z), Color(1, 0.8, 0.58), 0.9, 5.0); b(Vector3(0, H - 0.06, z), Vector3(0.36, 0.1, 0.36), lum(Color(1, 0.86, 0.66), 1.6))
	# le couloir : tapis, appliques ; dans une villa, une console et un miroir
	b(Vector3(0, 0.012, -0.2), Vector3(c * 0.95, 0.02, P - 2.6), mat("moquette", [Color(1.0, 0.30, 0.28), Color(0.36, 0.55, 0.90), Color(0.45, 0.75, 0.50), Color(0.95, 0.75, 0.50)][absi(int(bat.id)) % 4], 0.7, 1.0))
	for i in int(P / 5.0): for q in [-1.0, 1.0]: b(Vector3(q * (c - 0.10), 1.85, P / 2 - 1.15 - i * 5.0), Vector3(0.07, 0.24, 0.15), lum(Color(1, 0.80, 0.55), 1.8)); b(Vector3(q * (c - 0.075), 1.70, P / 2 - 1.15 - i * 5.0), Vector3(0.05, 0.10, 0.07), mat("", Color(0.6, 0.47, 0.25), 1, 0.3, 0.9))
	if genre == "villa": var cc := _dos("side_table_01", Vector3(-0.5, 0, -P / 2 + 0.1), 0.0); pose("ceramic_vase_01", cc.p + Vector3(0, cc.h, 0), 0, 1, false)
	var plan: Array = PROG[genre][absi(hash("plan-%d" % int(bat.id))) % PROG[genre].size()]
	for s in 2:
		var L: Array = plan[s]; var x0 := -W / 2 if s == 0 else c; var x1 := -c if s == 0 else W / 2; var po := []; var tot := 0.0; for n in L: tot += _part(n)
		var z := P / 2; var tr := []
		for n in L:
			var d: float = P * _part(n) / tot; var za := z - d; var cz := (z + za) / 2; tr.append([P / 2 - cz, 0.95, 2.12]); po.append([n, x0, x1, za, z, cz]); z = za
		cloison(Vector2(-c if s == 0 else c, P / 2), Vector2(-c if s == 0 else c, -P / 2), 0, H, m, tr)
		for q in po:
			var sg := -1.0 if s == 0 else 1.0; for k in [-1.0, 1.0]: b(Vector3(sg * c, 1.06, q[5] + k * 0.5), Vector3(0.18, 2.12, 0.07), mat("bois", Color(0.85, 0.78, 0.7), 0.6)); 
			b(Vector3(sg * c, 2.15, q[5]), Vector3(0.18, 0.08, 1.07), mat("bois", Color(0.85, 0.78, 0.7), 0.6)); b(Vector3(sg * (c + 0.45), 1.04, q[5] + 0.5 + 0.0), Vector3(0.86, 2.05, 0.045), mat("bois", Color(0.72, 0.6, 0.5), 0.5))
			_piece(q[0], Rect2(q[1], q[3], q[2] - q[1], q[4] - q[3]), s, m, pl, pa)
func _glace_mur(p: Vector3, t: Vector2) -> void: b(p, Vector3(t.x, t.y, 0.02), mat("", Color(0.75, 0.80, 0.84), 1, 0.04, 1.0))
func _part(n: String) -> float: return {"salon": 1.35, "grand_salon": 1.6, "bain": 0.62, "buanderie": 0.55, "dressing": 0.62, "sport": 0.95, "enfant": 0.85, "archives": 0.6, "serveurs": 0.6, "openspace": 1.5}.get(n, 1.0)
## une pièce : R = rectangle au sol, s = 0 à gauche du couloir (la porte est à droite), 1 à droite
func _piece(n: String, R: Rect2, s: int, m: Material, pl: Material, pa: Material) -> void:
	var c := R.get_center(); var w := R.size.x; var p := R.size.y; var sg := -1.0 if s == 0 else 1.0; var xm := R.position.x if s == 0 else R.end.x   # mur du fond, celui de la fenêtre
	if n == "bain": m = mat("metro", Color(0.92, 0.95, 0.96), 0.6, 0.2)
	elif n in ["chambre", "enfant", "maitre"]: m = mat("papier_peint", [Color(0.78, 0.82, 0.9), Color(0.9, 0.8, 0.8), Color(0.82, 0.86, 0.76)][g.randi() % 3], 0.5)
	_sol(c.x, c.y, w, p, {"cuisine": mat("damier", Color.WHITE, 0.5, 0.3), "bain": mat("carrelage", Color(0.9, 0.95, 1), 0.7, 0.25), "buanderie": mat("carrelage", Color(0.78, 0.76, 0.72), 0.7, 0.4), "sport": mat("lino", Color(0.45, 0.48, 0.52), 0.5, 0.7), "archives": mat("lino", Color.WHITE, 0.5, 0.5), "serveurs": mat("lino", Color(0.7, 0.75, 0.8), 0.5, 0.4)}.get(n, pa), pl)
	cloison(Vector2(xm, R.position.y), Vector2(xm, R.end.y), 0, H, m); cloison(Vector2(R.position.x, R.position.y + 0.02), Vector2(R.end.x, R.position.y + 0.02), 0, H, m); cloison(Vector2(R.position.x, R.end.y - 0.02), Vector2(R.end.x, R.end.y - 0.02), 0, H, m)
	var fr := sg * -PI / 2; if n not in ["bain", "serveurs", "archives", "buanderie", "dressing"]: _fenetre(Vector3(xm - sg * 0.09, 1.5, c.y), fr, minf(1.9, p * 0.4))
	lampe(Vector3(c.x, H - 0.55, c.y), Color(1, 0.86, 0.68) if n != "bain" else Color(0.95, 0.97, 1), 1.7 if nuit > 0.3 else 1.0, 6.5, n in ["salon", "grand_salon"])
	for z in [R.position.y + 0.09, R.end.y - 0.09]: b(Vector3(c.x, 0.05, z), Vector3(w, 0.1, 0.03), mat("", Color(0.9, 0.89, 0.86), 1, 0.5))
	var N := R.position.y + 0.12; var S := R.end.y - 0.12; var fo := xm - sg * 0.12   # les trois murs où l'on pose des meubles
	match n:
		"salon", "grand_salon":
			var gr := n == "grand_salon"; var so: String = ["sofa_03", "Sofa_01", "sofa_02"][g.randi() % 3] if not gr else "sofa_03"; _dos(so, Vector3(c.x + sg * 0.2, 0, S), PI); assis.append([Vector3(c.x + sg * 0.2, 0, S - 1.3), PI]); pose("CoffeeTable_01" if not gr else "modern_coffee_table_01", Vector3(c.x + sg * 0.2, 0, S - 1.75), PI / 2 if gr else 0.0, 1, true); _tapis(Vector3(c.x + sg * 0.2, 0, S - 1.8), Vector2(2.8, 2.0))
			var me := _dos("modern_wooden_cabinet", Vector3(c.x + sg * 0.2, 0, N), 0.0); _tele(Vector3(c.x + sg * 0.2, 0.68, N + 0.28), 0.0, riche); _tiroir(me, "Fouiller le meuble", "salon"); _objet("boombox", Vector3(c.x + sg * 0.2 - 0.95, 0.68, N + 0.26), 0, "Chaîne stéréo", {"casque": 1}, 0) if g.randf() < 0.5 else null
			var bi := _dos("wooden_bookshelf_worn" if not gr else "GothicCabinet_01", Vector3(fo - sg * 0.0, 0, S - 0.9 if not gr else c.y - p * 0.36), fr); _tiroir(bi, "Fouiller la bibliothèque", "salon"); pose("ArmChair_01", Vector3(c.x + sg * 0.2 - sg * 1.75, 0, S - 1.9), -fr + 0.4 * sg) if w > 5.2 else null; pose("potted_plant_04", Vector3(fo - sg * 0.35, 0, N + 0.4), 0, 2.6, false)
			if riche: _objet("marble_bust_01" if riche == 2 else "brass_vase_01", Vector3(c.x - sg * 0.75, 0.68, N + 0.26), 0, "Buste en marbre" if riche == 2 else "Vase ancien", {"toile": 1} if riche == 2 and g.randf() < 0.3 else {"sac_luxe": 1}, 0)
			if gr: pose("vintage_grandfather_clock_01", Vector3(fo - sg * 0.3, 0, N + 0.5), fr); var ta := _dos("dining_table", Vector3(c.x, 0, c.y - 0.2), 0.0, false); for k in [-1.0, 1.0]: for q in [-0.6, 0.6]: pose("dining_chair_02", Vector3(c.x + q, 0, c.y + 0.5 + k * 1.0), PI if k > 0 else 0.0, 1, false)
			if gr: pose("Chandelier_01", Vector3(c.x, H - 0.85, c.y + 0.4), 0, 1, false)
			_tableau(Vector3(c.x + sg * (0.2 if not gr else -1.9), 1.75, S - 0.03), PI, riche); if g.randf() < 0.45 + 0.3 * riche: _objet("classic_laptop", Vector3(c.x + sg * 0.2, 0.40 if gr else 0.52, S - 1.75), PI, "Ordinateur portable", {"ordinateur": 1}, 0)
			if g.randf() < 0.4: _objet("gaming_console", Vector3(c.x + sg * 0.2 + 0.75, 0.68, N + 0.3), 0, "Console de jeux", {"console": 1}, 0)
		"cuisine":
			var x0 := R.position.x + 0.15; var x1 := R.end.x - 0.15; var L := x1 - x0; var pt := mat("bois", Color(0.62, 0.5, 0.4) if riche else Color(0.85, 0.84, 0.8), 0.6); var pla := mat("marbre_noir" if riche else "", Color(0.7, 0.7, 0.7), 0.5, 0.2)
			b(Vector3((x0 + x1) / 2 , 0.43, N + 0.3), Vector3(L, 0.86, 0.6), pt, true); b(Vector3((x0 + x1) / 2, 0.88, N + 0.31), Vector3(L, 0.04, 0.66), pla); b(Vector3((x0 + x1) / 2, 1.85, N + 0.17), Vector3(L * 0.8, 0.7, 0.34), pt)
			for i in int(L / 0.6): b(Vector3(x0 + 0.3 + i * 0.6, 0.45, N + 0.607), Vector3(0.56, 0.74, 0.015), mat("bois", Color(0.72, 0.6, 0.5) if riche else Color(0.92, 0.91, 0.88), 0.5)); b(Vector3(x0 + 0.5 + i * 0.6, 0.72, N + 0.625), Vector3(0.12, 0.015, 0.02), mat("", Color(0.8, 0.8, 0.8), 1, 0.25, 0.9))
			b(Vector3(x0 + 0.9, 0.905, N + 0.32), Vector3(0.5, 0.02, 0.4), mat("", Color(0.75, 0.77, 0.79), 1, 0.2, 0.9)); cyl(Vector3(x0 + 0.9, 1.05, N + 0.12), 0.015, 0.3, mat("", Color(0.8, 0.8, 0.82), 1, 0.15, 1.0)); pose("electric_stove", Vector3(x1 - 0.5, 0.02, N + 0.36), 0, 1.05, false); pose("vintage_microwave", Vector3(x0 + 1.7, 0.9, N + 0.3), 0, 0.5, false)
			var fg := Vector3(x1 - 0.4 if s == 0 else x0 + 0.4, 0.95, S - 0.4); b(fg, Vector3(0.7, 1.9, 0.66), mat("", Color(0.9, 0.91, 0.92), 1, 0.25, 0.2), true); b(fg + Vector3(0, 0.25, -0.335), Vector3(0.69, 0.015, 0.01), mat("", Color(0.3, 0.3, 0.3))); b(fg + Vector3(-0.27, 0.45, -0.36), Vector3(0.03, 0.35, 0.03), mat("", Color(0.75, 0.75, 0.77), 1, 0.2, 1.0))
			pose("WoodenTable_03", Vector3(c.x, 0, c.y + 0.5), 0); for k in [-1.0, 1.0]: pose("dining_chair_02", Vector3(c.x + k * 0.35, 0, c.y + 0.5 + k * 0.75), PI if k > 0 else 0.0, 1, false)
			butins.append({"p": Vector3(x0 + 1.4, 0.9, N + 0.6), "n": "Fouiller les tiroirs de la cuisine", "obj": _tirage("cuisine"), "cash": _sous(20, 90), "dur": 2.2, "bruit": 9, "type": "tiroir"}); if riche: butins.append({"p": Vector3(x1 - 1.4, 1.7, N + 0.4), "n": "Vider la cave à vin", "obj": {"grand_cru": 1 + g.randi() % 3} if riche == 2 else {"whisky": 2}, "cash": 0, "dur": 1.8, "bruit": 6, "type": "tiroir"})
		"chambre", "enfant", "maitre":
			var lit := "GothicBed_01" if n != "enfant" else "vintage_day_bed"; 
			if n != "enfant":
				_dos(lit, Vector3(fo, 0, c.y + p * 0.18), fr); lits.append([Vector3(fo - sg * 1.05, 0.62, c.y + p * 0.18), fr]); _tapis(Vector3(c.x - sg * 0.3, 0, c.y), Vector2(1.6, 2.2))
				for k in [-1.0, 1.0]:
					var nu := _dos("ClassicNightstand_01" if riche else "painted_wooden_nightstand", Vector3(fo, 0, c.y + p * 0.18 + k * 1.15), fr) if absf(c.y + p * 0.18 + k * 1.15 - c.y) < p / 2 - 0.35 else {}
					if nu: _tiroir(nu, "Fouiller la table de nuit", "nuit"); pose("desk_lamp_arm_01", nu.p + Vector3(0, 0.66, 0), fr, 0.5, false)
			else: _dos(lit, Vector3(c.x + sg * 0.6, 0, S), PI); lits.append([Vector3(c.x + sg * 0.6, 0.5, S - 0.42), PI / 2]); _objet("gaming_console", Vector3(c.x, 0.56, N + 0.35), 0, "Console de jeux", {"console": 1}, 0); pose("WoodenTable_01", Vector3(c.x, 0, N + 0.4), 0); _dos("Shelf_01", Vector3(fo, 0, N + 0.7), fr)
			var ar := _dos({"chambre": "drawer_cabinet", "enfant": "chinese_cabinet", "maitre": "GothicCabinet_01"}[n], Vector3(c.x - sg * 0.6, 0, N if n != "enfant" else S), 0.0 if n != "enfant" else PI) if n != "enfant" else {}; if ar: _tiroir(ar, "Fouiller l’armoire", "vetements")
			if n != "enfant": var co := _dos("GothicCommode_01" if riche else "GothicCommode_01", Vector3(c.x + sg * 0.9, 0, N), 0.0); _tiroir(co, "Fouiller la commode", "bijoux"); _belle(n, co.p + Vector3(0.42 * sg, 1.21, 0.02)); pose("ornate_mirror_01", Vector3(c.x + sg * 0.9, 1.75, N + 0.04), 0, 1.2, false); if riche and g.randf() < 0.6: _objet("treasure_chest", co.p + Vector3(0, 1.21, 0), 0, "Coffret à bijoux", {"collier": 1, "bague": 1 + g.randi() % 2} if riche == 1 else {"collier_rubis": 1, "bague_saphir": 1, "montre_or": 1}, 1, 0.35)
			_tableau(Vector3(c.x - sg * 0.2, 1.7, S - 0.03), PI, riche); if n == "maitre" or riche == 2 and n == "chambre": _coffre(Vector3(c.x - sg * 1.5, 0.0, S - 0.3), PI)
		"buanderie":
			var bla := mat("", Color(0.90, 0.91, 0.92), 1, 0.25, 0.1); var no := mat("", Color(0.06, 0.07, 0.08), 1, 0.12, 0.3); var chr := mat("", Color(0.75, 0.76, 0.78), 1, 0.2, 0.9)
			for i in 2: var q := Vector3(fo - sg * (0.45 + i * 0.68), 0.43, N + 0.32); b(q, Vector3(0.62, 0.86, 0.60), bla, true); cyl(q + Vector3(0, -0.03, 0.31), 0.20, 0.03, chr, Basis(Vector3.RIGHT, PI / 2)); cyl(q + Vector3(0, -0.03, 0.325), 0.155, 0.03, no, Basis(Vector3.RIGHT, PI / 2)); b(q + Vector3(0, 0.36, 0.305), Vector3(0.56, 0.09, 0.012), no)
			b(Vector3(fo - sg * 0.8, 1.45, N + 0.17), Vector3(1.5, 0.03, 0.32), mat("bois", Color(0.8, 0.7, 0.6), 0.6)); for i in 4: b(Vector3(fo - sg * (0.25 + i * 0.36), 1.56, N + 0.17), Vector3(0.12, 0.20, 0.12), mat("", [Color(0.2, 0.45, 0.8), Color(0.9, 0.55, 0.15), Color(0.85, 0.85, 0.85), Color(0.3, 0.65, 0.35)][i], 1, 0.4))
			var ou := _dos("metal_tool_chest", Vector3(c.x - sg * 0.6, 0, S), PI); _tiroir(ou, "Fouiller la caisse à outils", "outils"); pose("cardboard_box_01", Vector3(fo - sg * 0.4, 0, S - 0.35), 0.3, 1, false)
		"dressing":
			var tr2 := mat("", Color(0.7, 0.6, 0.4), 1, 0.3, 0.9); var bo2 := mat("bois", Color(0.42, 0.30, 0.22), 0.6); var lo := w - 1.2
			for z: float in [N, S]: var d := 1.0 if z == N else -1.0; b(Vector3(c.x, 2.05, z + d * 0.28), Vector3(lo, 0.04, 0.56), bo2); b(Vector3(c.x, 1.88, z + d * 0.28), Vector3(lo, 0.03, 0.03), tr2); for i in int(lo / 0.13): b(Vector3(c.x - lo / 2 + 0.08 + i * 0.13, 1.38 + 0.06 * (i % 3), z + d * 0.28), Vector3(0.055, 0.92 - 0.12 * (i % 3), 0.42), mat("moquette", Color.from_hsv(fposmod(i * 0.137 + d * 0.2, 1.0), 0.28, 0.25 + 0.12 * (i % 5)), 1.0, 1.0))
			mur(Vector3(c.x, 1, N + 0.2), Vector3(lo, 2, 0.4)); mur(Vector3(c.x, 1, S - 0.2), Vector3(lo, 2, 0.4)); pose("ornate_mirror_01", Vector3(fo, 1.5, c.y), fr, 1.5, false)
			for z: float in [N + 0.6, S - 0.6]: butins.append({"p": Vector3(c.x, 1.3, z), "n": "Fouiller la penderie", "obj": {"sac_luxe": 1} if z > c.y else _tirage("vetements"), "cash": 0.0, "dur": 2.0, "bruit": 5, "type": "tiroir"})
		"sport":
			var ac := mat("", Color(0.10, 0.10, 0.11), 1, 0.4, 0.5); var tap := mat("moquette", Color(0.16, 0.26, 0.42), 0.6, 1.0); b(Vector3(c.x - sg * 0.3, 0.015, S - 1.0), Vector3(1.9, 0.03, 0.9), tap); pose("painted_wooden_bench", Vector3(fo - sg * 1.1, 0, c.y), fr)
			b(Vector3(c.x, 0.42, N + 0.22), Vector3(1.8, 0.05, 0.36), ac); b(Vector3(c.x, 0.82, N + 0.22), Vector3(1.8, 0.05, 0.36), ac); for x: float in [-0.88, 0.88]: b(Vector3(c.x + x, 0.45, N + 0.22), Vector3(0.05, 0.9, 0.4), ac)
			for i in 5: for y: float in [0.51, 0.91]: for k: float in [-0.1, 0.1]: cyl(Vector3(c.x - 0.66 + i * 0.33, y, N + 0.22 + k), 0.045 + i * 0.008, 0.07, ac, Basis(Vector3.RIGHT, PI / 2))
			mur(Vector3(c.x, 0.5, N + 0.22), Vector3(1.8, 1, 0.4)); _glace_mur(Vector3(c.x, 1.65, N + 0.02), Vector2(2.2, 1.2)); butins.append({"p": Vector3(c.x, 0.9, N + 0.5), "n": "Fouiller le sac de sport", "obj": {"montre_or": 1} if g.randf() < 0.5 else {"baskets": 1}, "cash": _sous(20, 80), "dur": 1.6, "bruit": 5, "type": "tiroir"}); pose("boombox", Vector3(fo - sg * 0.4, 0, S - 0.5), PI, 1.2, false)
		"jeux":
			_dos("sofa_02", Vector3(c.x, 0, S), PI); assis.append([Vector3(c.x, 0, S - 1.3), PI]); _tapis(Vector3(c.x, 0, c.y), Vector2(2.2, 1.6)); var mj := _dos("modern_wooden_cabinet", Vector3(c.x, 0, N), 0.0); _tele(Vector3(c.x, 0.68, N + 0.28), 0.0, 1); _tiroir(mj, "Fouiller le meuble", "salon")
			_objet("gaming_console", Vector3(c.x + 0.75, 0.68, N + 0.3), 0, "Console de jeux", {"console": 1}, 0); _objet("boombox", Vector3(c.x - 0.8, 0.68, N + 0.26), 0, "Chaîne stéréo", {"casque": 1}, 0); _dos("Shelf_01", Vector3(fo, 0, N + 0.7), fr); _tableau(Vector3(c.x, 1.7, S - 0.03), PI)
		"bain":
			var bl := mat("", Color(0.95, 0.95, 0.94), 1, 0.12); pose("douche", Vector3(fo - sg * 1.0, 0, N + 0.55), 0.0); _wc(Vector3(c.x - sg * 0.1, 0, N + 0.05), 0.0, bl); _lavabo(Vector3(c.x, 0, S - 0.02), PI, bl); pose("ornate_mirror_01", Vector3(c.x, 1.6, S - 0.03), PI, 1.1, false); butins.append({"p": Vector3(c.x, 1.0, S - 0.35), "n": "Ouvrir l’armoire à pharmacie", "obj": _tirage("bain"), "cash": 0, "dur": 1.2, "bruit": 5, "type": "tiroir"})
		"bureau", "direction":
			var bu := _dos("metal_office_desk", Vector3(fo - sg * 1.0, 0, c.y), fr, false); _tiroir(bu, "Fouiller le bureau", "bureau"); _objet("classic_laptop", bu.p + Vector3(0, 0.79, 0), fr, "Ordinateur portable", {"ordinateur": 1}, 0); pose("mid_century_lounge_chair", Vector3(fo - sg * 0.3 - sg * 0.35, 0, c.y), fr, 0.95, false); var bi := _dos("biblio", Vector3(c.x, 0, N), 0.0); _dos("biblio", Vector3(c.x + sg * 0.98, 0, N), 0.0); _tiroir(bi, "Copier les dossiers", "dossiers"); _coffre(Vector3(c.x - sg * 0.9, 0, S - 0.3), PI); pose("horse_statue_01", bu.p + Vector3(0.0, 0.79, 0.6), 0, 1.4, false); _tableau(Vector3(c.x + sg * 0.6, 1.7, S - 0.03), PI, 2); assis.append([Vector3(fo - sg * 1.9, 0, c.y), fr])
		"openspace":
			for i in 3:
				for k in 2:
					var q := Vector3(c.x + (k - 0.5) * 2.7, 0, R.position.y + 1.6 + i * (p - 2.4) / 2.5); var e := _dos("metal_office_desk", q, 0.0 if k else PI, false); pose("dining_chair_02", q + Vector3(0, 0, 0.8 if k else -0.8), PI if k else 0.0, 1, false)
					if g.randf() < 0.7: _objet("classic_laptop", q + Vector3(0.2, 0.79, 0), 0.0 if k else PI, "Ordinateur portable", {"ordinateur": 1}, 0)
					if (i + k) % 2: _tiroir(e, "Fouiller le poste de travail", "dossiers")
		"reunion":
			pose("dining_table", Vector3(c.x, 0, c.y), PI / 2, 1.25); for k in [-1.0, 1.0]: for q in [-0.9, 0.0, 0.9]: pose("dining_chair_02", Vector3(c.x + k * 1.25, 0, c.y + q), -k * PI / 2, 1, false)
			b(Vector3(c.x, 1.55, N + 0.04), Vector3(2.4, 1.3, 0.05), mat("", Color(0.94, 0.95, 0.96), 1, 0.2)); _objet("Camera_01", Vector3(c.x, 1.1, c.y), 0.6, "Appareil photo", {"photo": 1}, 0)
		"archives": for i in 4: var e := _dos("biblio", Vector3(R.position.x + 0.7 + i * 1.0, 0, N), 0.0) if R.position.x + 1.2 + i < R.end.x else {}; if e and i % 2 == 0: _tiroir(e, "Fouiller les archives", "dossiers")
		"serveurs":
			for i in 3: var x := c.x - 1.2 + i * 0.85; b(Vector3(x, 1.0, N + 0.5), Vector3(0.7, 2.0, 0.9), mat("", Color(0.08, 0.085, 0.1), 1, 0.4, 0.4), true); for k in 9: b(Vector3(x - 0.18 + (k * 7 % 5) * 0.09, 0.35 + k * 0.18, N + 0.955), Vector3(0.03, 0.015, 0.01), lum([Color(0.2, 1, 0.4), Color(0.3, 0.6, 1), Color(1, 0.6, 0.1)][k % 3], 3))
			butins.append({"p": Vector3(c.x, 1.1, N + 1.0), "n": "Copier les accès du serveur (Pixel t’aide)", "obj": {"acces": 3}, "cash": 0, "dur": 9.0, "bruit": 2, "type": "donnees"}); lampe(Vector3(c.x, 1.4, N + 1.4), Color(0.3, 0.6, 1), 0.8, 3)
# ───── pièces de mobilier
func _dos(n: String, p: Vector3, r: float, mur_ := true) -> Dictionary:   # posé dos au mur
	var a := mesh(n).get_aabb(); var q := p + Basis(Vector3.UP, r) * Vector3(0, 0, (-a.position.z + 0.02) if mur_ else 0.0); pose(n, q, r); return {"p": q, "r": r, "h": a.size.y, "f": q + Basis(Vector3.UP, r) * Vector3(0, minf(a.size.y * 0.6, 1.1), a.end.z)}
func _sous(a: int, z: int) -> float: return float(int(g.randf_range(a, z) * [1.0, 2.2, 6.0][riche] / 5) * 5) if g.randf() < 0.7 else 0.0
func _tirage(l: String) -> Dictionary:
	var r := {}; var n := 1 + (1 if g.randf() < 0.3 + riche * 0.25 else 0); var T: Array = {"salon": ["photo", "tablette", "bouteille", "devises", "cigares"], "nuit": ["montre", "mobile", "bague", "medicament", "montre"], "vetements": ["blouson", "sac_luxe", "baskets", "parfum"], "bijoux": ["bague", "collier", "montre", "bague_emeraude"], "cuisine": ["bouteille", "produit", "champagne"], "outils": ["outillage", "outillage", "produit"], "bain": ["parfum", "medicament"], "bureau": ["devises", "mobile", "tablette", "cigares"], "dossiers": ["acces", "tablette", "acces"]}[l]
	for i in n:
		if g.randf() > 0.62 + 0.18 * riche: continue
		var k: String = T[g.randi() % T.size()]
		if k == "montre" and g.randf() < [0.08, 0.40, 0.85][riche]: k = Montres.hasard(g, riche)   # une montre de marque
		elif riche == 2: k = {"montre": "montre_or", "bague": "bague_saphir", "collier": "collier_rubis", "bouteille": "grand_cru"}.get(k, k)
		elif riche == 0 and k in ["bague_emeraude", "sac_luxe"]: k = "montre"
		r[k] = int(r.get(k, 0)) + 1
	return r
func _tiroir(m: Dictionary, n: String, l: String) -> void: butins.append({"p": m.f, "n": n, "obj": _tirage(l), "cash": _sous(10, 120) if l != "dossiers" else 0.0, "dur": 2.4 if l != "dossiers" else 4.0, "bruit": 8, "type": "tiroir" if l != "dossiers" else "donnees"})
func _belle(n: String, p: Vector3) -> void:
	if n == "maitre" and riche and g.randf() < 0.45 + 0.25 * riche: _montre(p, 0.0, Montres.hasard(g, riche))
## une montre de marque dans son écrin, posée sur un meuble
func _montre(p: Vector3, r: float, k: String) -> void: var n := Montres.ecrin(k, 1.35); n.position = p; n.rotation.y = r; add_child(n); butins.append({"p": p + Vector3(0, 0.1, 0), "n": "Prendre : %s et son écrin" % Montres.nom(k), "obj": {k: 1}, "cash": 0.0, "dur": 0.5, "bruit": 2, "type": "objet", "noeud": n})
func _objet(m: String, p: Vector3, r: float, n: String, q: Dictionary, cash: int, e := 1.0) -> void: butins.append({"p": p + Vector3(0, 0.1, 0), "n": "Prendre : " + n, "obj": q, "cash": 0.0, "dur": 0.45, "bruit": 2, "type": "objet", "noeud": pose(m, p, r, e, false)})
func _tableau(p: Vector3, r: float, ri := -1) -> void:
	var n: String = ["fancy_picture_frame_01", "hanging_picture_frame_01"][g.randi() % 2]; var v := ri == 2 and g.randf() < 0.5; var m := pose(n, p, r, 1.5 if v else 1.15, false); if v: butins.append({"p": p, "n": "Décrocher le tableau de maître", "obj": {"toile": 1}, "cash": 0.0, "dur": 3.0, "bruit": 6, "type": "objet", "noeud": m})
func _tapis(p: Vector3, t: Vector2) -> void: b(p + Vector3(0, 0.012, 0), Vector3(t.x, 0.02, t.y), mat("tapis", Color.WHITE, 0.4, 1.0))
func _tele(p: Vector3, r: float, ri: int) -> void:
	var B := Basis(Vector3.UP, r); var w := 0.95 + ri * 0.35; var h := w * 0.57; b(p + Vector3(0, h / 2 + 0.08, 0), Vector3(w, h, 0.05), mat("", Color(0.03, 0.03, 0.035), 1, 0.15), false, r); b(p + B * Vector3(0, h / 2 + 0.08, 0.027), Vector3(w - 0.05, h - 0.05, 0.006), lum(Color(0.1, 0.14, 0.24), 0.6), false, r); b(p + Vector3(0, 0.03, 0), Vector3(0.35, 0.05, 0.2), mat("", Color(0.05, 0.05, 0.05)))
func _wc(p: Vector3, r: float, m: Material) -> void: var B := Basis(Vector3.UP, r); b(p + B * Vector3(0, 0.62, 0.1), Vector3(0.38, 0.42, 0.18), m, false, r); cyl(p + B * Vector3(0, 0.2, 0.36), 0.15, 0.4, m, Basis.IDENTITY, 0.2); cyl(p + B * Vector3(0, 0.42, 0.4), 0.21, 0.04, m); mur(p + B * Vector3(0, 0.4, 0.3), Vector3(0.45, 0.8, 0.6), r)
func _lavabo(p: Vector3, r: float, m: Material) -> void:
	var B := Basis(Vector3.UP, r); var ch := mat("", Color(0.8, 0.81, 0.83), 1, 0.12, 1.0); b(p + B * Vector3(0, 0.82, 0.24), Vector3(0.58, 0.14, 0.44), m, false, r); b(p + B * Vector3(0, 0.892, 0.25), Vector3(0.42, 0.01, 0.28), mat("", Color(0.7, 0.72, 0.73), 1, 0.2), false, r); cyl(p + B * Vector3(0, 0.4, 0.2), 0.09, 0.8, m); cyl(p + B * Vector3(0, 0.98, 0.08), 0.014, 0.18, ch); b(p + B * Vector3(0, 1.06, 0.14), Vector3(0.025, 0.02, 0.14), ch, false, r); mur(p + B * Vector3(0, 0.5, 0.24), Vector3(0.58, 1, 0.46), r)
func _coffre(p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var a := mat("blinde", Color(0.45, 0.48, 0.5), 0.8, 0.4, 0.6); b(p + Vector3(0, 0.42, 0), Vector3(0.62, 0.8, 0.55), a, true, r); b(p + B * Vector3(0, 0.42, 0.285), Vector3(0.52, 0.68, 0.03), mat("", Color(0.22, 0.24, 0.26), 1, 0.3, 0.7), false, r); cyl(p + B * Vector3(0.12, 0.45, 0.32), 0.07, 0.05, mat("", Color(0.8, 0.7, 0.4), 1, 0.2, 1.0), B * Basis(Vector3.RIGHT, PI / 2)); b(p + B * Vector3(-0.12, 0.45, 0.32), Vector3(0.03, 0.2, 0.04), mat("", Color(0.8, 0.8, 0.82), 1, 0.2, 1.0), false, r)
	butins.append({"p": p + B * Vector3(0, 0.6, 0.4), "n": "Percer le coffre-fort", "obj": {"lingot": 1, "diamants": 1} if riche == 2 and g.randf() < 0.35 else {"pieces_or": 1 + riche, "devises": 1 + g.randi() % 3}, "cash": float(int(g.randf_range(4, 14) * [60, 160, 900][riche])), "dur": 16.0 + riche * 8.0, "bruit": 22, "type": "coffre"})

# ───── grands volumes d'un seul tenant
func _halle(h: float, sol: Material, m: Material, pl: Material) -> void:
	_sol(0, 0, W, P, sol, pl, h); for q in [[Vector2(-W / 2, -P / 2), Vector2(W / 2, -P / 2)], [Vector2(-W / 2, P / 2), Vector2(W / 2, P / 2)], [Vector2(-W / 2, -P / 2), Vector2(-W / 2, P / 2)], [Vector2(W / 2, -P / 2), Vector2(W / 2, P / 2)]]: cloison(q[0], q[1], 0, h, m)
	for i in range(-1, 2): for k in range(-1, 2): if (i + k) % 2 == 0: lampe(Vector3(i * W * 0.32, h - 0.8, k * P * 0.32), Color(1, 0.9, 0.76), 2.2, h + 5.0); b(Vector3(i * W * 0.32, h - 0.3, k * P * 0.32), Vector3(0.9, 0.08, 0.25), lum(Color(1, 0.94, 0.84), 2.0))
func _bureau() -> void: pass   # les bureaux : voir Locaux
func _golf() -> void: pass     # le golf : voir Clubhouse
func _entrepot() -> void: Hangar.batir(self)   # cinq métiers
func _boutique() -> void:
	_halle(3.0, mat("parquet", Color(0.85, 0.8, 0.75), 0.45, 0.5), mat("platre", Color(0.88, 0.84, 0.76), 0.4), mat("plafond", Color.WHITE, 0.3)); var bo := mat("bois", Color(0.6, 0.45, 0.33), 0.6)
	b(Vector3(W * 0.2, 0.5, -P * 0.18), Vector3(2.6, 1.0, 0.6), bo, true); b(Vector3(W * 0.2, 1.02, -P * 0.18), Vector3(2.7, 0.05, 0.7), mat("marbre", Color.WHITE, 0.6, 0.2)); b(Vector3(W * 0.2 + 0.7, 1.16, -P * 0.18), Vector3(0.38, 0.22, 0.4), mat("", Color(0.14, 0.14, 0.16), 1, 0.4)); butins.append({"p": Vector3(W * 0.2 + 0.7, 1.1, -P * 0.18), "n": "Forcer la caisse", "obj": {}, "cash": float(int(g.randf_range(12, 60)) * 10), "dur": 3.5, "bruit": 14, "type": "coffre_petit"})
	for i in 4: var e := _dos("wooden_bookshelf_worn" if i % 2 else "Shelf_01", Vector3(-W / 2 + 0.1, 0, P / 2 - 2.0 - i * 1.7), PI / 2); if i % 2: _tiroir(e, "Vider l’étagère", ["salon", "vetements", "cuisine"][g.randi() % 3])
	for i in 2: pose("wooden_display_shelves_01", Vector3(-0.6 + i * 1.5, 0, 1.0), i * PI / 2); _objet(["ceramic_vase_01", "Camera_01", "boombox"][g.randi() % 3], Vector3(-0.6 + i * 1.5, 1.57, 1.0), 0.4, "Article en vitrine", [{"photo": 1}, {"sac_luxe": 1}, {"casque": 1}][g.randi() % 3], 0)
	cloison(Vector2(-W / 2, -P * 0.32), Vector2(W / 2, -P * 0.32), 0, 3.0, mat("platre", Color(0.8, 0.77, 0.7), 0.4), [[W * 0.3, 0.95, 2.1]]); for i in 5: pose("cardboard_box_01", Vector3(-W / 2 + 0.6 + i * 0.7, 0, -P / 2 + 0.6), i * 0.3, 1.2, i < 2); _coffre(Vector3(W / 2 - 0.6, 0, -P / 2 + 0.5), 0); butins.append({"p": Vector3(-W / 2 + 1.6, 0.6, -P / 2 + 1.0), "n": "Fouiller la réserve", "obj": _tirage("cuisine"), "cash": 0.0, "dur": 2.6, "bruit": 7, "type": "tiroir"})
func _musee() -> void:
	riche = 2; _halle(5.0, mat("marbre", Color.WHITE, 0.3, 0.12), mat("platre", Color(0.62, 0.22, 0.2), 0.35), mat("plafond", Color(0.95, 0.94, 0.9), 0.25)); var so := mat("marbre", Color(0.95, 0.94, 0.92), 0.5, 0.2)
	for i in 6: var a := i * TAU / 6; var p := Vector3(cos(a) * W * 0.27, 0, sin(a) * P * 0.27); b(p + Vector3(0, 0.5, 0), Vector3(0.6, 1.0, 0.6), so, true); _objet(["marble_bust_01", "horse_statue_01", "brass_vase_01", "ceramic_vase_01"][i % 4], p + Vector3(0, 1.0, 0), -a, ["Buste antique", "Cheval de bronze", "Vase Empire", "Porcelaine"][i % 4], [{"collier_rubis": 1}, {"diamants": 1}, {"pieces_or": 1}, {"montre_or": 1}][i % 4], 0, 1.3)
	for k in [-1.0, 1.0]: for i in 4: _tableau(Vector3(k * (W / 2 - 0.09), 1.9, -P * 0.36 + i * P * 0.24), -k * PI / 2, 2)
	for i in 2: pose("painted_wooden_bench", Vector3(0, 0, -2 + i * 4), 0)
func _eglise() -> void:
	riche = 1; alarme = false; _halle(8.5, mat("pierre", Color(0.8, 0.77, 0.72), 0.3, 0.7), mat("pierre", Color(0.9, 0.86, 0.78), 0.25), mat("platre", Color(0.85, 0.82, 0.76), 0.3))
	for s in [-1.0, 1.0]: for i in 6: pose("painted_wooden_bench", Vector3(s * 2.4, 0, P * 0.28 - i * 1.7), PI, 1.5)
	for s in [-1.0, 1.0]: for i in 4: cyl(Vector3(s * W * 0.38, 4.2, P * 0.3 - i * 4.6), 0.38, 8.4, mat("pierre", Color(0.95, 0.9, 0.82), 0.4)); mur(Vector3(s * W * 0.38, 2, P * 0.3 - i * 4.6), Vector3(0.7, 4, 0.7)); b(Vector3(s * (W / 2 - 0.08), 4.6, P * 0.3 - i * 4.6), Vector3(0.05, 3.0, 1.2), lum([Color(0.7, 0.2, 0.2), Color(0.2, 0.35, 0.8), Color(0.8, 0.6, 0.2), Color(0.25, 0.6, 0.35)][i], 1.5 - nuit))
	b(Vector3(0, 0.5, -P * 0.36), Vector3(2.4, 1.0, 0.9), mat("marbre", Color.WHITE, 0.4, 0.2), true); for x in [-0.8, 0.8]: _objet("brass_vase_01", Vector3(x, 1.0, -P * 0.36), 0, "Vase en vermeil", {"pieces_or": 1}, 0); 
	b(Vector3(0, 3.6, -P / 2 + 0.1), Vector3(0.18, 2.6, 0.1), mat("bois", Color(0.5, 0.35, 0.22), 0.6)); b(Vector3(0, 4.2, -P / 2 + 0.1), Vector3(1.5, 0.18, 0.1), mat("bois", Color(0.5, 0.35, 0.22), 0.6)); butins.append({"p": Vector3(3.4, 1.0, P / 2 - 1.2), "n": "Vider le tronc", "obj": {"monnaie": 1}, "cash": 60.0, "dur": 2.5, "bruit": 10, "type": "tiroir"}); b(Vector3(3.4, 0.5, P / 2 - 1.2), Vector3(0.3, 1.0, 0.3), mat("bois", Color(0.4, 0.28, 0.18), 0.6), true)
