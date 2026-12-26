class_name CarteVille extends Control
## Le plan de Valmère, en petit au coin de l'écran ou en grand (touche M).
const ICONES := {"planque": ["P", "d9a653"], "garage": ["G", "c0721c"], "tailleur": ["T", "a4508a"], "concession": ["A", "5a7fd0"], "avocat": ["F", "8fb0d0"], "neon": ["N", "e0308f"], "velvet": ["V", "c02040"], "hangar": ["H", "50c070"], "bijouterie": ["B", "6fd0e0"], "banque": ["€", "e8e2c8"]}
const TEINTE := {"~": "2a4a66", "P": "2f4a35", "V": "3c4438", "T": "3b3f4e", "I": "42403c", "N": "4a3350", "L": "39393c"}
var jv: JeuVille
var grand := false
var ech := 0.55               # points par mètre
var sel = null                # repère sous la souris
signal choisi(p: Vector3, nom: String)
func _init(v: JeuVille, g := false) -> void: jv = v; grand = g; clip_contents = true; mouse_filter = MOUSE_FILTER_STOP if g else MOUSE_FILTER_IGNORE
func _process(_d: float) -> void: queue_redraw()
func reperes() -> Array:
	var L := []; for k in jv.ville.lieux: var i: Array = ICONES.get(k, ["€" if Empire.COMMERCES.has(k) else "·", "7fbf8a" if Empire.COMMERCES.has(k) else "c8b48a"]); L.append([jv.ville.lieux[k].porte, i[0], Color(i[1]), nom(k), k])
	for k in Empire.POINTS: L.append([jv.point(k), "D", Color("7fbf5a") if jv.V.points[k].equipe else Color("8a9a78"), Empire.POINTS[k].n + (" (à toi)" if jv.V.points[k].equipe else ""), "p_" + k])
	for k in Empire.ZONES: var s: Array = Dehors.D.sites[k]; L.append([Vector3(s[0], 0, s[2]), "C", Color("d07a50"), Empire.ZONES[k].n, "z_" + k])
	return L
static func nom(k: String) -> String: return Campagne.LIEUX[k].n if Campagne.LIEUX.has(k) else (Empire.COMMERCES[k].n if Empire.COMMERCES.has(k) else {"planque": "La planque", "garage": "Garage Mirko", "tailleur": "Lison, tailleur", "concession": "Prestige Automobiles", "avocat": "Maître Ferrand, avocat", "neon": "Néon, boîte de nuit", "velvet": "Le Velvet, boîte de nuit", "hangar": "Hangar 9"}.get(k, k))
func _c() -> Vector3: return Vector3(0, 0, 62) if grand else jv.ici()
func pos(p: Vector3) -> Vector2: var c := _c(); return size / 2 + Vector2(p.x - c.x, p.z - c.z) * ech
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("15181d")); if grand: ech = minf(size.x / 2240.0, size.y / 1300.0)
	var a := Ville.PX * ech; var b := Ville.PZ * ech
	for r in Ville.NZ: for c in Ville.NX:
		var q := pos(Ville.centre(c, r)); if q.x < -a or q.y < -b or q.x > size.x + a or q.y > size.y + b: continue
		var k: String = Ville.PLAN[r][c]; draw_rect(Rect2(q - Vector2(a * 0.435, b * 0.41) if k != "~" else q - Vector2(a, b) / 2, Vector2(a * 0.87, b * 0.82) if k != "~" else Vector2(a, b)), Color(TEINTE.get(k, "3a3630")))
	for i in Ville.PONTS: var q := pos(Vector3(Ville.OX + i * Ville.PX, 0, Ville.centre(0, Ville.RIV).z)); draw_rect(Rect2(q - Vector2(a * 0.09, b / 2), Vector2(a * 0.18, b)), Color("4a4d52"))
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
		var p := pos(q[0]); var hors := not Rect2(Vector2(9, 9), size - Vector2(18, 18)).has_point(p); if hors and not (grand or q[4] == "planque"): continue
		if hors: p = p.clamp(Vector2(12, 12), size - Vector2(12, 12))
		var z := 11.0 if grand else 9.0; if q[1] == "·": draw_circle(p, z * 0.45, q[2])
		else: draw_circle(p, z, q[2]); draw_string(Hud.T2, p + Vector2(-20, z * 0.55), q[1], HORIZONTAL_ALIGNMENT_CENTER, 40, int(z * 1.6), Color("10131f"))
		if grand and p.distance_to(souris) < 15: sel = q
	if jv.gps != null: var p := pos(jv.gps); draw_arc(p, 13, 0, TAU, 20, Hud.OR, 2.5)
	if jv.vie.etoiles: for f in jv.vie.flics: draw_circle(pos(f.a.position), 5, Color("4a7dff") if fposmod(jv.vie.t * 3, 1) < 0.5 else Color("ff4a3a"))
	if jv.vie.etoiles and not jv.vie.vus: draw_circle(pos(jv.vie.der), 60 * ech, Color(1, 0.3, 0.2, 0.12))
	if is_instance_valid(jv.mienne) and jv.mienne and jv.mienne != jv.auto: draw_circle(pos(jv.mienne.position), 4.5, Hud.IVOIRE)
	var m := pos(jv.ici()); var c2 = jv.auto.cap if jv.auto else jv.j.lacet; var f2 := Vector2(sin(c2), cos(c2)); var g2 := Vector2(-f2.y, f2.x); draw_colored_polygon(PackedVector2Array([m + f2 * 12, m - f2 * 7 + g2 * 7, m - f2 * 3, m - f2 * 7 - g2 * 7]), Color.WHITE)
	if sel: var w := Hud.T2.get_string_size(sel[3], 0, -1, 22).x; var p := (pos(sel[0]) + Vector2(16, -12)).clamp(Vector2(4, 30), size - Vector2(w + 20, 6)); draw_rect(Rect2(p - Vector2(8, 24), Vector2(w + 16, 32)), Color(0.02, 0.03, 0.06, 0.92)); draw_string(Hud.T2, p, sel[3], 0, -1, 22, Hud.IVOIRE)
	draw_rect(Rect2(Vector2.ZERO, size), Color(Hud.OR, 0.5), false, 2.0)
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
