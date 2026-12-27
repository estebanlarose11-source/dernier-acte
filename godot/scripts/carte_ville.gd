class_name CarteVille extends Control
## Le plan de Valmère, en petit au coin de l'écran ou en grand (touche M).
const ICONES := {"planque": ["P", "d9a653"], "garage": ["G", "c0721c"], "tailleur": ["T", "a4508a"], "concession": ["A", "5a7fd0"], "avocat": ["F", "8fb0d0"], "neon": ["N", "e0308f"], "velvet": ["V", "c02040"], "hangar": ["H", "50c070"], "bijouterie": ["B", "6fd0e0"], "banque": ["€", "e8e2c8"],
	"kebab": ["R", "e07040"], "burger": ["R", "e07040"], "cafe": ["R", "e07040"], "sport": ["S", "e0a030"], "port": ["Q", "4aa0c0"], "fourriere": ["X", "6a88c8"],
	"b_studio": ["L", "d07a9a"], "b_deux": ["L", "d07a9a"], "b_loft": ["L", "d07a9a"], "b_bourg": ["L", "d07a9a"], "b_villa": ["L", "d07a9a"], "b_pent": ["L", "d07a9a"]}
const TEINTE := {"~": "2a4a66", "P": "1c3a33", "V": "182a2e", "T": "15243a", "I": "1d2428", "N": "2a1e3a", "L": "18222a"}
var jv: JeuVille
var grand := false
var ech := 0.55               # points par mètre
var sel = null                # repère sous la souris
signal choisi(p: Vector3, nom: String)
const ROND := "shader_type canvas_item; uniform float r = 150.0; uniform int mode = 0; varying vec2 p; void vertex(){ p = VERTEX - vec2(r); } void fragment(){ float d = length(p); vec3 c = COLOR.rgb; float l = dot(c, vec3(0.3, 0.6, 0.1)); if (mode == 1) c = mix(c, vec3(0.42 + l * 1.3, 0.05 + l * 0.25, 0.05 + l * 0.2), 0.82); if (mode == 2) c = mix(c, vec3(0.05 + l * 0.25, 0.12 + l * 0.5, 0.55 + l * 1.3), 0.82); COLOR = vec4(c * mix(1.0, 0.62, smoothstep(r * 0.4, r, d)), COLOR.a * (1.0 - smoothstep(r - 1.5, r, d))); }"
static var _sh: Shader
func teinter(k: int) -> void: (material as ShaderMaterial).set_shader_parameter("mode", k)
func _init(v: JeuVille, g := false) -> void:
	if not g:
		if _sh == null: _sh = Shader.new(); _sh.code = ROND
		var m := ShaderMaterial.new(); m.shader = _sh; material = m
	jv = v; grand = g; clip_contents = true; mouse_filter = MOUSE_FILTER_STOP if g else MOUSE_FILTER_IGNORE
func _process(_d: float) -> void: queue_redraw()
func reperes() -> Array:
	var L := []; for k in jv.ville.lieux: var i: Array = ICONES.get(k, ["€" if Empire.COMMERCES.has(k) else "·", "7fbf8a" if Empire.COMMERCES.has(k) else "c8b48a"]); L.append([jv.ville.lieux[k].porte, i[0], Color("7fd08a") if Foyer.est(k) and Immo.B(k).a_moi else Color(i[1]), nom(k), k])
	for k in Empire.POINTS: L.append([jv.point(k), "D", Color("7fbf5a") if jv.V.points[k].equipe else Color("8a9a78"), Empire.POINTS[k].n + (" (à toi)" if jv.V.points[k].equipe else (" (%s)" % Bandes.GANGS[Bandes.de(k)].n if Bandes.tient(k) else "")), "p_" + k, Color(Bandes.GANGS[Bandes.de(k)].coul) if Bandes.tient(k) else Color("e2473d")])
	for k in Empire.ZONES: var s: Array = Dehors.D.sites[k]; L.append([Vector3(s[0], 0, s[2]), "C", Color("d07a50"), Empire.ZONES[k].n, "z_" + k])
	if Progression.acces("techno") and Empire.techno().ce_soir and (jv.V.commerces.c_comptoir.a_moi or Empire.techno().ouvert): L.append([jv.nuit.porte("techno").porte, "♪", Color("5af07a"), "Soirée techno : %s" % Empire.techno().T.n, "g_techno"])
	for s in jv.V.scenes: L.append([Vector3(s.x, 0, s.z), "!", Color("ff8a3a") if s.k == "feu" else Color("5a8cff"), s.nom, "s_%d" % int(s.x)])
	L.append([jv.geole.porte().porte, "X", Color("8fa3b8"), "Maison d’arrêt", "prison"])
	for q in jv.gangs.reperes(): L.append([q[0], q[3], q[2], q[1], "g_" + q[1]])
	for i in jv.fourgon.A.size(): var z: Dictionary = jv.fourgon.A[i]; if jv.fourgon.connu(z.k): L.append([z.p, str(i + 1), Color("e8b030"), "Arrêt %d du fourgon : %s" % [i + 1, nom(z.k)], "f_" + z.k])
	for o in jv.ville.magasins: var z: Array = {"s_bar": ["Y", "c08ae0"], "s_pharma": ["+", "3fd070"], "s_market": ["M", "f0a040"], "a_salon": ["✂", "c08ae0"]}.get(o.salle, ["R", "e07040"]); if grand or o.porte.distance_to(jv.ici()) < 320.0: L.append([o.porte, z[0], Color(z[1]), Magasin.joli(o.nom), "m_%d" % o.id])
	return L
static func nom(k: String) -> String: return Immo.BIENS[k].n + ("" if Immo.B(k).a_moi else " (à vendre)") if Immo.BIENS.has(k) else Campagne.LIEUX[k].n if Campagne.LIEUX.has(k) else (Empire.COMMERCES[k].n if Empire.COMMERCES.has(k) else {"planque": "La planque" if Empire.abri() else "La planque (à vendre)", "garage": "Garage Mirko", "tailleur": "Lison, tailleur", "concession": "Prestige Automobiles", "avocat": "Maître Ferrand, avocat", "neon": "Néon, boîte de nuit", "velvet": "Le Velvet, boîte de nuit", "hangar": "Hangar 9", "kebab": "Istanbul Grill", "burger": "Burger Royal", "cafe": "Café du Marché", "sport": "La Forge, sport", "port": "Les docks", "fourriere": "La fourrière"}.get(k, k))
func _c() -> Vector3: return Vector3(0, 0, 62) if grand else jv.ici()
func pos(p: Vector3) -> Vector2: var c := _c(); return size / 2 + Vector2(p.x - c.x, p.z - c.z) * ech
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("4d5a64") if not grand else Color("3a434b")); if grand: ech = minf(size.x / 2240.0, size.y / 1300.0)
	var a := Ville.PX * ech; var b := Ville.PZ * ech
	for r in Ville.NZ: for c in Ville.NX:
		var q := pos(Ville.centre(c, r)); if q.x < -a or q.y < -b or q.x > size.x + a or q.y > size.y + b: continue
		var k: String = Ville.PLAN[r][c]; draw_rect(Rect2(q - Vector2(a * 0.435, b * 0.41) if k != "~" else q - Vector2(a, b) / 2, Vector2(a * 0.87, b * 0.82) if k != "~" else Vector2(a, b)), Color(TEINTE.get(k, "14222c")))
		var ch := Empire.chaleur(Ville.quartier(Ville.centre(c, r).x, Ville.centre(c, r).z)); if grand and ch > 8 and k != "~": draw_rect(Rect2(q - Vector2(a, b) / 2, Vector2(a, b)), Color(0.95, 0.22, 0.12, 0.08 + ch * 0.0042))
	for i in Ville.PONTS: var q := pos(Vector3(Ville.OX + i * Ville.PX, 0, Ville.centre(0, Ville.RIV).z)); draw_rect(Rect2(q - Vector2(a * 0.09, b / 2), Vector2(a * 0.18, b)), Color("4d5a64"))
	if not grand:
		for n in Dehors.D.routes:
			var P: Array = Dehors.D.routes[n].p; var avant := pos(Vector3(P[0][0], 0, P[0][2]))
			for i in range(3, P.size(), 3):
				var q := pos(Vector3(P[i][0], 0, P[i][2])); if Rect2(Vector2(-60, -60), size + Vector2(120, 120)).has_point(q): draw_line(avant, q, Color("6a675e"), 3.0)
				avant = q
	if jv.gps != null:
		var L := chemin(jv.ici(), jv.gps); for i in L.size() - 1: draw_line(pos(L[i]), pos(L[i + 1]), Color(Hud.OR, 0.9), 4.0 if grand else 3.5)
	sel = null; var souris := get_local_mouse_position(); var R := reperes()
	for q in R:
		var p := pos(q[0]); var hors: bool = (not Rect2(Vector2(9, 9), size - Vector2(18, 18)).has_point(p) if grand else p.distance_to(size / 2) > size.x / 2 - 18); if hors and not (grand or q[4] == "planque" or q[4].begins_with("g_")): continue
		if hors: p = p.clamp(Vector2(12, 12), size - Vector2(12, 12)) if grand else size / 2 + (p - size / 2).normalized() * (size.x / 2 - 18)
		var z := 11.0 if grand else 10.0; var im: String = {"P": "etoile", "€": "boutique", "N": "club", "V": "club", "H": "club"}.get(q[1], "")
		if q[1] == "·": draw_circle(p, z * 0.36, q[2])
		elif q[1] == "D": draw_circle(p, z * 0.75, q[5]); draw_arc(p, z * 0.95, 0, TAU, 16, Color(1, 1, 1, 1.0 if q[2] == Color("7fbf5a") else 0.0), 1.5)
		elif im: draw_circle(p, z * 1.15, Color(0.04, 0.08, 0.12, 0.85)); draw_texture_rect(HudVille.icone(im), Rect2(p - Vector2(z, z) * 0.85, Vector2(z, z) * 1.7), false, {"etoile": Color("f5a23a"), "boutique": Color("4a86e0"), "club": Color("3fd0e0")}[im])
		else: draw_circle(p, z, q[2]); draw_string(Hud.T2, p + Vector2(-20, z * 0.55), q[1], HORIZONTAL_ALIGNMENT_CENTER, 40, int(z * 1.6), Color("10131f"))
		if grand and p.distance_to(souris) < 15: sel = q
	if jv.gps != null: var p := pos(jv.gps); draw_arc(p, 13, 0, TAU, 20, Hud.OR, 2.5)
	# la police : un cône vers la voiture la plus proche, un gyrophare sur chacune
	var P = jv.vie.flics.map(func(f): return f.a) + jv.vie.circ.filter(func(c): return c.a.modele == "police").map(func(c): return c.a); var pr: Auto = null
	for f in jv.gangs.autos: var q := pos(f.a.position); if Rect2(Vector2.ZERO, size).has_point(q): draw_circle(q, 7, Color("10131f")); draw_circle(q, 5.5, Color(Bandes.GANGS[f.g].coul))
	for a2: Auto in P: if pr == null or jv.vie.dist(a2.position) < jv.vie.dist(pr.position): pr = a2
	if pr and not grand and jv.vie.dist(pr.position) < 170: _cone(pos(pr.position) - size / 2)
	for a2: Auto in P: var q := pos(a2.position); draw_circle(q, 9, Color(1, 0.2, 0.15, 0.4)); draw_texture_rect(HudVille.icone("gyro"), Rect2(q - Vector2(8, 8), Vector2(16, 16)), false, Color("ff5a48") if fposmod(jv.vie.t * 2, 1) < 0.5 or jv.vie.etoiles == 0 else Color("5a8cff"))
	var F = jv.fourgon; if F.etat != "absent" and (F.a != null and jv.vie.dist(F.ici()) < 140 or Progression.acces("hacker")): var q := pos(F.ici()); if Rect2(Vector2.ZERO, size).has_point(q) and (grand or q.distance_to(size / 2) < size.x / 2 - 8): draw_rect(Rect2(q - Vector2(9, 6), Vector2(18, 12)), Color("10131f")); draw_rect(Rect2(q - Vector2(7, 4), Vector2(14, 8)), Color("ffc53a")); draw_rect(Rect2(q + Vector2(2, -4), Vector2(3, 8)), Color("10131f"))
	if jv.vie.etoiles and not jv.vie.vus: draw_circle(pos(jv.vie.der), 60 * ech, Color(1, 0.3, 0.2, 0.18))
	if is_instance_valid(jv.mienne) and jv.mienne and jv.mienne != jv.auto: draw_circle(pos(jv.mienne.position), 4.5, Hud.IVOIRE)
	for ami in jv.coop.A.values():   # les amis : une flèche de leur couleur, au bord du radar s'ils sont loin
		if ami.dans != -1: continue
		var q := pos(ami.p); if not grand and q.distance_to(size / 2) > size.x / 2 - 14: q = size / 2 + (q - size / 2).normalized() * (size.x / 2 - 14)
		var f3 := Vector2(sin(ami.yaw), cos(ami.yaw)); var g3 := Vector2(-f3.y, f3.x); draw_circle(q, 11, Color(0.03, 0.05, 0.08, 0.85)); draw_colored_polygon(PackedVector2Array([q + f3 * 10, q - f3 * 6 + g3 * 6, q - f3 * 3, q - f3 * 6 - g3 * 6]), Reseau.COUL[ami.i])
		if grand: draw_string(Hud.T2, q + Vector2(14, 7), jv.coop.nom(ami.i), 0, -1, 22, Reseau.COUL[ami.i])
	var m := pos(jv.ici()); var c2 = jv.auto.cap if jv.auto else jv.j.lacet; var f2 := Vector2(sin(c2), cos(c2)); var g2 := Vector2(-f2.y, f2.x); draw_colored_polygon(PackedVector2Array([m + f2 * 12, m - f2 * 7 + g2 * 7, m - f2 * 3, m - f2 * 7 - g2 * 7]), Color.WHITE)
	if sel: var w := Hud.T2.get_string_size(sel[3], 0, -1, 22).x; var p := (pos(sel[0]) + Vector2(16, -12)).clamp(Vector2(4, 30), size - Vector2(w + 20, 6)); draw_rect(Rect2(p - Vector2(8, 24), Vector2(w + 16, 32)), Color(0.02, 0.03, 0.06, 0.92)); draw_string(Hud.T2, p, sel[3], 0, -1, 22, Hud.IVOIRE)
	if grand: draw_rect(Rect2(Vector2.ZERO, size), Color(HudVille.BORD, 0.8), false, 2.0)
	else:
		for i in [0.33, 0.66]: draw_arc(size / 2, size.x / 2 * i, 0, TAU, 48, Color(0.7, 0.85, 1, 0.13), 1.2)
		draw_line(Vector2(size.x / 2, 0), Vector2(size.x / 2, size.y), Color(0.7, 0.85, 1, 0.10), 1); draw_line(Vector2(0, size.y / 2), Vector2(size.x, size.y / 2), Color(0.7, 0.85, 1, 0.10), 1)
func _cone(d: Vector2) -> void:
	var V := PackedVector2Array([size / 2]); for i in 11: V.append(size / 2 + Vector2.from_angle(d.angle() - 0.34 + i * 0.068) * size.x / 2)
	draw_colored_polygon(V, Color(0.9, 0.12, 0.1, 0.42)); draw_line(V[0], V[1], Color(1, 0.35, 0.3, 0.8), 1.5); draw_line(V[0], V[11], Color(1, 0.35, 0.3, 0.8), 1.5)
## le trajet par les rues, de carrefour en carrefour
static func chemin(a: Vector3, z: Vector3) -> Array:
	var L := [a]; if not Dehors.dedans(a.x, a.z) or not Dehors.dedans(z.x, z.z): return [a, z]
	var n = Vie.pres(a); var f = Vie.pres(z); L.append(Vie.carref(n))
	if (n.y <= Ville.RIV) != (f.y <= Ville.RIV):   # il faut un pont
		var b: int = Ville.PONTS[0]; for i in Ville.PONTS: if absi(i - n.x) + absi(i - f.x) < absi(b - n.x) + absi(b - f.x): b = i
		L.append(Vie.carref(Vector2i(b, n.y))); L.append(Vie.carref(Vector2i(b, f.y)))
	else: L.append(Vie.carref(Vector2i(f.x, n.y)))
	L.append(Vie.carref(f)); L.append(z); return L
func _gui_input(e: InputEvent) -> void:
	if grand and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var c := _c(); var p := Vector3(c.x + (e.position.x - size.x / 2) / ech, 0, c.z + (e.position.y - size.y / 2) / ech); choisi.emit(sel[0] if sel else p, sel[3] if sel else "")
