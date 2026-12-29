class_name Services extends RefCounted
## Le commissariat, l'hôpital et la caserne vus de la rue : trois pâtés de maisons à eux, avec leurs véhicules garés devant. L'intérieur est dans accueil.gd, ce qu'on y fait dans secours.gd.
## Repère local d'un îlot : la rue est vers +Z.
const S := {
	"police": {"c": Vector2i(16, 6), "nom": "COMMISSARIAT CENTRAL", "n": "Commissariat", "porte": Vector3(-6.0, 0.13, 3.0), "v": [["police", 11.5, 13.5, PI], ["police", 15.5, 13.5, PI], ["police", 23.5, 13.5, PI], ["police", -27.0, 12.0, 0.0]]},
	"hopital": {"c": Vector2i(10, 5), "nom": "HÔPITAL SAINT-AUBIN", "n": "Hôpital Saint-Aubin", "porte": Vector3(-10.0, 0.13, 2.0), "v": [["ambulance", 17.0, 8.6, 0.0], ["ambulance", 22.0, 8.6, 0.0], ["ambulance", 29.5, 16.0, 0.0]]},
	"caserne": {"c": Vector2i(17, 8), "nom": "SAPEURS-POMPIERS", "n": "Caserne des pompiers", "porte": Vector3(20.0, 0.13, 3.0), "v": [["pompier", -15.4, 11.0, 0.0], ["pompier", -4.0, 11.0, 0.0], ["ambulance", 7.4, 9.5, 0.0]]}}
static var fen: StandardMaterial3D      # les fenêtres allumées, réglées par l'heure
static func de(c: int, r: int) -> String:
	for k in S: if S[k].c == Vector2i(c, r): return k
	return ""
static func centre(k: String) -> Vector3: return Ville.centre(S[k].c.x, S[k].c.y)
static func dans(k: String, d: Vector3) -> Vector3: return Ville.dans(S[k].c.x, S[k].c.y, d)
static func nuit(x: float) -> void:
	if Palace.baie: Palace.baie.set_shader_parameter("nuit", 0.10 + 1.5 * smoothstep(0.25, 0.8, x))
	if fen: fen.emission_energy_multiplier = 0.02 + 1.5 * smoothstep(0.25, 0.8, x)

static func batir(v: Ville, C: Vector3, k: String) -> void:
	if fen == null: fen = StandardMaterial3D.new(); fen.albedo_color = Color(0.10, 0.12, 0.15); fen.roughness = 0.12; fen.metallic = 0.0; fen.emission_enabled = true; fen.emission = Color(1.0, 0.86, 0.62)
	var q: Dictionary = S[k]; var L := Places.Lot.new(); var i: int = S.keys().find(k)
	# pas de voitures garées devant les sorties
	v.places = v.places.filter(func(p): return not (p[3] == q.c and p[1] > C.z + 20.0 and _sort(k, p[0] - C.x)))
	for z in q.v: v.places.append([C.x + z[1], C.z + z[2], z[3], q.c, z[0]])
	{"police": _police, "hopital": _hopital, "caserne": _caserne}[k].call(v, L, C)
	Places.pose(v, L.mesh(), C + Vector3(0, 0.13, 0), 0.0, 800.0)
	var o := {"id": 900101 + i, "m": "", "p": C + Vector3(q.porte.x, 0.13, q.porte.z), "r": 0.0, "t": Vector3(20, 11, 18), "genre": "service", "nom": q.nom, "porte": C + q.porte, "dir": Vector3(0, 0, 1), "lieu": k}; var u := o.duplicate(); v.ancrer(o); v.lieux[k] = o; v.services.append(o)
	if k == "hopital": u.id = 900110; u.porte = C + Vector3(22.0, 0.13, 3.0); u.urgences = true; v.ancrer(u); v.services.append(u)
static func _sort(k: String, x: float) -> bool: return {"police": x > 6.0 and x < 29.0, "hopital": x > 9.0, "caserne": x < 12.0 and x > -23.0}[k]

# ───── les morceaux communs
static func _m(c: Color, r := 0.6, m := 0.0) -> StandardMaterial3D: return Piece.mat("", c, 1, r, m)
static func _verre() -> StandardMaterial3D: return _m(Color(0.07, 0.10, 0.13), 0.06, 0.4)
## un bâtiment simple : murs, soubassement, corniche, rangées de fenêtres sur les quatre côtés. trou : [x0, x1] à laisser libre au rez-de-chaussée, devant.
static func _corps(v: Ville, L: Places.Lot, C: Vector3, c: Vector3, t: Vector3, mu: Material, ca: Material, etages: int, pas := 2.6, trou := [], bas := 0.0) -> void:
	L.b(c + Vector3(0, t.y / 2, 0), t, mu); L.b(c + Vector3(0, 0.35, 0), Vector3(t.x + 0.16, 0.7, t.z + 0.16), Piece.mat("granit", Color(0.55, 0.55, 0.56), 0.4, 0.7)); L.b(c + Vector3(0, t.y + 0.12, 0), Vector3(t.x + 0.5, 0.30, t.z + 0.5), ca); L.b(c + Vector3(0, t.y + 0.55, 0), Vector3(t.x + 0.1, 0.7, t.z + 0.1), mu); L.b(c + Vector3(0, t.y + 0.93, 0), Vector3(t.x + 0.24, 0.08, t.z + 0.24), ca)
	var hE := (t.y - bas) / etages; var no := _verre(); var h := hash(c)
	for f in 4:
		var B := Basis(Vector3.UP, f * PI / 2); var lg := t.x if f % 2 == 0 else t.z; var pr := t.z / 2 if f % 2 == 0 else t.x / 2; var n := int((lg - 1.2) / pas)
		for e in etages:
			var y := bas + e * hE + hE * 0.56
			if e > 0: L.b(c + B * Vector3(0, bas + e * hE, pr + 0.03), Vector3(lg + 0.1, 0.14, 0.10), ca, B)
			for i in n:
				var x := (i - (n - 1) / 2.0) * pas; if f == 0 and e == 0 and trou and c.x + x > trou[0] and c.x + x < trou[1]: continue
				h = hash(h + i); var lit := posmod(h, 100) < 46; var p := c + B * Vector3(x, y, pr); var w := pas * 0.62; var hf := hE * 0.52
				L.b(p + B * Vector3(0, 0, 0.02), Vector3(w + 0.16, hf + 0.16, 0.08), ca, B); L.b(p + B * Vector3(0, 0, 0.045), Vector3(w, hf, 0.06), fen if lit else no, B); L.b(p + B * Vector3(0, 0, 0.10), Vector3(0.06, hf, 0.05), ca, B); L.b(p + B * Vector3(0, -hf / 2 - 0.12, 0.09), Vector3(w + 0.3, 0.07, 0.22), ca, B)
	v.mur(C + c + Vector3(0, minf(t.y, 14.0) / 2, 0), Vector3(t.x, minf(t.y, 14.0), t.z))
	var oc := OccluderInstance3D.new(); var bo := BoxOccluder3D.new(); bo.size = Vector3(t.x - 0.4, t.y * 0.8, t.z - 1.0); oc.occluder = bo; oc.position = C + c + Vector3(0, t.y * 0.42, 0); v._aj(oc)
	for i in 3: var x := t.x * (0.28 * i - 0.28); L.b(c + Vector3(x, t.y + 1.2, -t.z * 0.2), Vector3(2.2, 1.3, 1.6), _m(Color(0.52, 0.54, 0.56), 0.5, 0.4)); L.cyl(c + Vector3(x, t.y + 1.9, -t.z * 0.2), 0.55, 0.16, _m(Color(0.16, 0.17, 0.18), 0.6))
## l'entrée vitrée : montants, portes, auvent, lumière
static func _entree(v: Ville, L: Places.Lot, C: Vector3, p: Vector3, w: float, h: float, au: Material) -> void:
	var a := _m(Color(0.14, 0.15, 0.17), 0.35, 0.7); L.b(p + Vector3(0, h / 2, 0.05), Vector3(w, h, 0.12), a); var n := int(round(w / 1.25))
	for i in n: L.b(p + Vector3((i - (n - 1) / 2.0) * w / n, h / 2, 0.10), Vector3(w / n - 0.12, h - 0.18, 0.06), fen)
	for s in [-1.0, 1.0]: L.b(p + Vector3(s * 0.09, 1.05, 0.17), Vector3(0.03, 0.5, 0.05), _m(Color(0.8, 0.8, 0.82), 0.2, 0.9))
	L.b(p + Vector3(0, 0.02, 1.2), Vector3(w + 0.6, 0.06, 2.4), Piece.mat("granit", Color(0.5, 0.5, 0.51), 0.4, 0.8)); L.b(p + Vector3(0, h + 0.16, 1.1), Vector3(w + 1.0, 0.24, 2.3), au); L.b(p + Vector3(0, h + 0.03, 1.1), Vector3(w * 0.8, 0.03, 0.4), Piece.lum(Color(1.0, 0.95, 0.85), 2.0))
	_lum(v, C + p + Vector3(0, h - 0.2, 1.6), Color(1.0, 0.90, 0.74), 9.0)
static func _lum(v: Ville, p: Vector3, c: Color, r: float) -> void:
	var l := OmniLight3D.new(); l.position = p + Vector3(0, 0.13, 0); l.light_color = c; l.omni_range = r; l.light_energy = 0.0; l.distance_fade_enabled = true; l.distance_fade_begin = 70; l.distance_fade_length = 15; l.add_to_group("services_nuit"); v._aj(l)
static func _mot(v: Ville, p: Vector3, t: String, h: float, c: Color, r := 0.0, f := 1.4) -> void:
	var tm := TextMesh.new(); tm.text = t; tm.font = load("res://assets/polices/barlow-semi-condensed-latin-600-normal.woff2"); tm.font_size = 64; tm.pixel_size = h / 46.0; tm.depth = 0.08; var e := StandardMaterial3D.new(); e.albedo_color = c; e.emission_enabled = true; e.emission = c; e.emission_energy_multiplier = f; e.roughness = 0.4
	var m := MeshInstance3D.new(); m.mesh = tm; m.material_override = e; m.transform = Transform3D(Basis(Vector3.UP, r), p + Vector3(0, 0.13, 0)); m.visibility_range_end = 380.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v._aj(m)
static func _mat(L: Places.Lot, p: Vector3, C3: Array) -> void:   # un mât et son drapeau
	var a := _m(Color(0.82, 0.82, 0.84), 0.3, 0.7); L.cyl(p + Vector3(0, 4.0, 0), 0.05, 8.0, a); L.cyl(p + Vector3(0, 0.15, 0), 0.22, 0.3, Piece.mat("granit", Color(0.6, 0.6, 0.6), 0.5)); for i in 3: L.b(p + Vector3(0.36 + i * 0.6, 7.1 - i * 0.05, 0.06 * (i % 2)), Vector3(0.6, 1.2, 0.02), _m(C3[i], 0.9))
static func _ligne(L: Places.Lot, x: float, z: float, w: float, l: float, c := Color(0.88, 0.88, 0.86)) -> void: L.b(Vector3(x, 0.012, z), Vector3(w, 0.016, l), _m(c, 0.9))
static func _haies(v: Ville, C: Vector3, H: Array) -> void: for h in H: v._haie(C + Vector3(h[0], 0.13, h[1]), Vector3(h[2], 0.8, 0.8), h[3])

# ───── le commissariat : pierre claire, bandeau bleu, sas vitré, grilles basses et voitures sur le parvis
static func _police(v: Ville, L: Places.Lot, C: Vector3) -> void:
	var mu := Piece.mat("pierre", Color(0.90, 0.88, 0.83), 0.35, 0.85); var ca := _m(Color(0.80, 0.79, 0.76), 0.7); var bl := _m(Color(0.03, 0.10, 0.30), 0.35, 0.1)
	_corps(v, L, C, Vector3(-4, 0, -7), Vector3(46, 11.4, 20), mu, ca, 3, 2.7, [-13.0, 1.0]); L.b(Vector3(-4, 3.72, 3.08), Vector3(46.2, 0.75, 0.18), bl)
	for s in [-1.0, 1.0]: L.b(Vector3(-6 + s * 4.6, 2.0, 3.5), Vector3(0.7, 4.0, 1.1), Piece.mat("granit", Color(0.42, 0.43, 0.46), 0.4, 0.6)); v.mur(C + Vector3(-6 + s * 4.6, 2.0, 3.5), Vector3(0.7, 4, 1.1))
	_entree(v, L, C, Vector3(-6, 0, 3.0), 6.4, 3.1, bl); _mot(v, C + Vector3(-6, 4.85, 3.45), "POLICE", 0.95, Color(0.35, 0.60, 1.0)); L.b(Vector3(-6, 4.85, 3.16), Vector3(6.4, 1.35, 0.3), _m(Color(0.06, 0.08, 0.13), 0.4))
	_mot(v, C + Vector3(12.0, 3.72, 3.2), "COMMISSARIAT CENTRAL", 0.42, Color(0.95, 0.95, 0.98), 0.0, 0.5)
	# le totem bleu, au bord du trottoir, et la lanterne
	L.b(Vector3(3.6, 1.5, 18.5), Vector3(1.2, 3.0, 0.24), bl); _mot(v, C + Vector3(3.6, 2.35, 18.64), "POLICE", 0.24, Color(0.95, 0.97, 1.0), 0.0, 0.9); L.b(Vector3(3.6, 1.2, 18.63), Vector3(0.9, 0.05, 0.02), _m(Color.WHITE)); v.mur(C + Vector3(3.6, 1.5, 18.5), Vector3(1.2, 3, 0.4))
	var fr := [Color(0.03, 0.12, 0.45), Color(0.92, 0.92, 0.92), Color(0.75, 0.05, 0.08)]; _mat(L, Vector3(-13.5, 0, 8.0), fr); _mat(L, Vector3(-16.2, 0, 8.0), [Color(0.02, 0.12, 0.5), Color(0.02, 0.12, 0.5), Color(0.02, 0.12, 0.5)])
	# le stationnement de service
	L.b(Vector3(17.5, 0.004, 13.0), Vector3(24.0, 0.014, 17.0), Piece.mat("asphalte", Color(0.62, 0.62, 0.63), 0.25, 0.95)); for i in 6: _ligne(L, 9.5 + i * 4.0, 13.5, 0.12, 5.2)
	for i in 9: var x := -20.0 + i * 2.6; if absf(x + 6.0) > 1.6: L.cyl(Vector3(x, 0.5, 20.6), 0.09, 1.0, _m(Color(0.12, 0.14, 0.20), 0.4, 0.6)); L.cyl(Vector3(x, 0.86, 20.6), 0.095, 0.12, _m(Color(0.9, 0.9, 0.9), 0.4)); v.mur(C + Vector3(x, 0.5, 20.6), Vector3(0.2, 1.0, 0.2))
	# les antennes du toit
	for q in [[-20.0, 6.0], [-18.6, 4.0], [12.0, 7.5]]: L.cyl(Vector3(q[0], 12.0 + q[1] / 2, -8), 0.05, q[1], _m(Color(0.7, 0.7, 0.72), 0.4, 0.7)); L.b(Vector3(q[0], 11.6 + q[1], -8), Vector3(1.4, 0.04, 0.04), _m(Color(0.7, 0.7, 0.72), 0.4, 0.7))
	_haies(v, C, [[-22.0, 5.2, 9.0, 0.0], [-29.5, -4.0, 20.0, PI / 2]]); for x in [-24.0, -17.0]: v.semer("banc", C + Vector3(x, 0.13, 16.0), PI)
	v.arbre(C + Vector3(-30, 0.13, 18), 0.9); v.arbre(C + Vector3(30, 0.13, -14), 1.0); v.arbre(C + Vector3(30, 0.13, -2), 0.9)

# ───── l'hôpital : grand bloc clair de cinq étages, urgences à droite sous un auvent, hélisurface sur le toit
static func _hopital(v: Ville, L: Places.Lot, C: Vector3) -> void:
	var mu := Piece.mat("platre", Color(0.94, 0.95, 0.95), 0.3, 0.8); var ca := _m(Color(0.62, 0.68, 0.70), 0.5, 0.2); var ve := _m(Color(0.02, 0.36, 0.33), 0.4, 0.1); var ro := _m(Color(0.72, 0.03, 0.04), 0.4)
	_corps(v, L, C, Vector3(-10, 0, -8), Vector3(42, 17.5, 20), mu, ca, 5, 2.4, [-15.0, -5.0]); _corps(v, L, C, Vector3(21, 0, -6), Vector3(20, 4.8, 18), mu, ca, 1, 2.4, [14.0, 32.0])
	for x in [-31.0, 11.0]: L.b(Vector3(x, 9.2, 2.0), Vector3(1.4, 18.4, 0.6), ve)
	_entree(v, L, C, Vector3(-10, 0, 2.0), 7.5, 3.0, ve); _mot(v, C + Vector3(-10, 16.05, 2.22), "HÔPITAL SAINT-AUBIN", 1.15, Color(0.01, 0.30, 0.26), 0.0, 0.6); L.b(Vector3(-10, 16.05, 2.06), Vector3(19.0, 1.7, 0.12), _m(Color(0.96, 0.97, 0.97), 0.5))
	# la croix, sur le pignon et sur la façade
	for q in [[Vector3(-26.0, 13.0, 2.25), 0.0]]: L.b(q[0], Vector3(3.0, 0.95, 0.22), Piece.lum(Color(0.04, 0.72, 0.42), 1.2)); L.b(q[0], Vector3(0.95, 3.0, 0.24), Piece.lum(Color(0.04, 0.72, 0.42), 1.2))
	# les urgences : portes vitrées, grand auvent sur poteaux, bandeau rouge
	_entree(v, L, C, Vector3(22, 0, 3.0), 5.0, 2.8, ro); L.b(Vector3(21, 4.35, 7.9), Vector3(19.0, 0.5, 10.6), _m(Color(0.93, 0.94, 0.94), 0.5)); L.b(Vector3(21, 4.35, 13.25), Vector3(19.1, 0.9, 0.14), ro); _mot(v, C + Vector3(21, 4.35, 13.34), "URGENCES", 0.62, Color(1.0, 0.96, 0.92), 0.0, 1.6)
	for x in [12.2, 19.5, 25.0, 29.8]: L.cyl(Vector3(x, 2.05, 12.7), 0.15, 4.1, _m(Color(0.75, 0.77, 0.78), 0.35, 0.6)); v.mur(C + Vector3(x, 1.6, 12.7), Vector3(0.35, 3.2, 0.35))
	for x in [15.0, 21.0, 27.0]: L.b(Vector3(x, 4.08, 8.0), Vector3(2.4, 0.04, 0.5), Piece.lum(Color(0.92, 0.97, 1.0), 2.2)); _lum(v, C + Vector3(x, 3.4, 8.0), Color(0.90, 0.96, 1.0), 10.0)
	L.b(Vector3(21.0, 0.004, 12.5), Vector3(23.5, 0.014, 18.8), Piece.mat("asphalte", Color(0.60, 0.60, 0.61), 0.25, 0.95)); for x in [14.6, 19.5, 24.5]: _ligne(L, x, 8.6, 0.12, 7.0); L.b(Vector3(27.0, 0.014, 17.0), Vector3(0.35, 0.014, 2.2), ro); L.b(Vector3(27.0, 0.014, 17.0), Vector3(2.2, 0.015, 0.35), ro)
	# l'hélisurface
	v.mur(C + Vector3(-20, 19.07, -9), Vector3(12.6, 0.64, 12.6))
	L.cyl(Vector3(-20, 19.2, -9), 7.0, 0.35, Piece.mat("beton_sol", Color(0.42, 0.44, 0.46), 0.3, 0.9), Basis.IDENTITY, -1.0, 32); for s in [-1.0, 1.0]: L.b(Vector3(-20 + s * 1.3, 19.39, -9), Vector3(0.6, 0.02, 4.2), _m(Color.WHITE, 0.9))
	L.b(Vector3(-20, 19.39, -9), Vector3(2.4, 0.02, 0.6), _m(Color.WHITE, 0.9)); for i in 28: var a := i * TAU / 28; L.b(Vector3(-20 + cos(a) * 6.2, 19.39, -9 + sin(a) * 6.2), Vector3(0.3, 0.02, 1.1), _m(Color(0.95, 0.8, 0.1), 0.9), Basis(Vector3.UP, -a))
	for i in 4: var a := i * PI / 2 + 0.78; L.cyl(Vector3(-20 + cos(a) * 5.0, 18.3, -9 + sin(a) * 5.0), 0.16, 1.7, ca)
	# l'escalier de secours qui monte au toit
	L.b(Vector3(-29.0, 1.15, 2.05), Vector3(1.2, 2.3, 0.14), _m(Color(0.30, 0.34, 0.36), 0.45, 0.5)); L.b(Vector3(-28.6, 1.1, 2.14), Vector3(0.05, 0.3, 0.06), ca); L.b(Vector3(-29.0, 2.62, 2.10), Vector3(1.9, 0.42, 0.06), Piece.lum(Color(0.02, 0.32, 0.18), 0.8)); _mot(v, C + Vector3(-29.0, 2.62, 2.15), "HÉLISURFACE", 0.24, Color.WHITE, 0.0, 0.8)
	# le jardin devant l'entrée
	_haies(v, C, [[-22.0, 6.5, 13.0, 0.0], [0.5, 6.5, 9.0, 0.0], [-20.0, 19.5, 14.0, 0.0]]); for x in [-19.0, -15.5, -4.5, -1.0]: v.semer("banc", C + Vector3(x, 0.13, 9.0), PI)
	for q in [[-28, 14], [-20, 14], [1, 14], [6, 17], [-31, 9], [32, -17]]: v.arbre(C + Vector3(q[0], 0.13, q[1]), 0.85)

# ───── la caserne : briques, quatre grandes portes rouges, la tour où l'on s'entraîne et où sèchent les tuyaux
static func _caserne(v: Ville, L: Places.Lot, C: Vector3) -> void:
	var mu := Piece.mat("brique", Color(0.98, 0.86, 0.80), 0.38, 0.9); var ca := _m(Color(0.88, 0.86, 0.80), 0.7); var ro := _m(Color(0.62, 0.02, 0.02), 0.32, 0.1); var al := _m(Color(0.78, 0.79, 0.80), 0.3, 0.7)
	var c := Vector3(-6.8, 0, -7); L.b(c + Vector3(0, 3.6, 0), Vector3(25.6, 7.2, 20), mu); L.b(c + Vector3(0, 7.3, 0), Vector3(26.1, 0.35, 20.5), ca); L.b(c + Vector3(0, 7.75, 0), Vector3(25.7, 0.6, 20.1), mu); L.b(c + Vector3(0, 8.1, 0), Vector3(26.0, 0.1, 20.4), ca); v.mur(C + c + Vector3(0, 3.6, 0), Vector3(25.6, 7.2, 20))
	for i in 4:   # les portes à panneaux, avec leurs hublots
		var x := -15.4 + i * 5.7; L.b(Vector3(x, 2.35, 3.04), Vector3(5.0, 4.7, 0.18), ca); L.b(Vector3(x, 2.2, 3.12), Vector3(4.4, 4.4, 0.12), ro)
		for y in 5: L.b(Vector3(x, 0.88 * y + 0.88, 3.19), Vector3(4.4, 0.035, 0.03), _m(Color(0.32, 0.01, 0.01), 0.5))
		for u in 4: L.b(Vector3(x - 1.62 + u * 1.08, 3.05, 3.17), Vector3(0.86, 0.55, 0.06), fen)
		L.b(Vector3(x, 5.15, 3.12), Vector3(0.9, 0.65, 0.1), ca); _mot(v, C + Vector3(x, 5.15, 3.2), str(i + 1), 0.42, Color(0.62, 0.04, 0.03), 0.0, 0.2); L.b(Vector3(x, 4.75, 3.35), Vector3(0.5, 0.12, 0.35), Piece.lum(Color(1.0, 0.92, 0.78), 2.5))
		if i % 2 == 0: _lum(v, C + Vector3(x + 2.8, 4.4, 4.6), Color(1.0, 0.90, 0.74), 12.0)
		L.b(Vector3(x, 0.006, 11.5), Vector3(4.6, 0.014, 16.6), Piece.mat("beton_sol", Color(0.66, 0.66, 0.64), 0.3, 0.9)); for s in [-1.0, 1.0]: _ligne(L, x + s * 2.35, 11.5, 0.14, 16.6, Color(0.92, 0.72, 0.06))
		for z in 6: L.b(Vector3(x, 0.02, 20.3 + (z % 2) * 0.0), Vector3(4.6, 0.012, 0.14), _m(Color(0.92, 0.72, 0.06), 0.9)) if z == 0 else null
	_mot(v, C + Vector3(-6.8, 6.3, 3.12), "SAPEURS-POMPIERS", 1.0, Color(0.96, 0.92, 0.84), 0.0, 0.7)
	_corps(v, L, C, Vector3(15.6, 0, -5), Vector3(19.0, 7.0, 16), mu, ca, 2, 2.6, [16.0, 24.0]); _entree(v, L, C, Vector3(20.0, 0, 3.0), 4.4, 2.8, ro); L.b(Vector3(20.0, 3.86, 3.1), Vector3(6.2, 0.7, 0.14), _m(Color(0.10, 0.10, 0.11), 0.5)); _mot(v, C + Vector3(20.0, 3.86, 3.2), "CASERNE DE VALMÈRE", 0.40, Color(0.96, 0.92, 0.84), 0.0, 0.6)
	# la tour
	var T := Vector3(-24.0, 0, -11.0); L.b(T + Vector3(0, 9.0, 0), Vector3(5.6, 18.0, 5.6), mu); v.mur(C + T + Vector3(0, 7, 0), Vector3(5.6, 14, 5.6)); L.b(T + Vector3(0, 18.15, 0), Vector3(6.3, 0.35, 6.3), ca); for s in [-1.0, 1.0]: for w in [-1.0, 1.0]: L.b(T + Vector3(s * 2.6, 19.3, w * 2.6), Vector3(0.4, 2.0, 0.4), ca)
	L.b(T + Vector3(0, 20.4, 0), Vector3(6.5, 0.3, 6.5), ro); for e in 5: L.b(T + Vector3(0, 2.6 + e * 3.3, 2.82), Vector3(1.6, 1.9, 0.10), _verre()); L.b(T + Vector3(0, 1.55 + e * 3.3, 2.95), Vector3(2.0, 0.12, 0.35), ca)
	for i in 3: L.cyl(T + Vector3(1.7 + 0.3 * i, 10.0, 2.95), 0.06, 14.0, _m([Color(0.85, 0.78, 0.55), Color(0.70, 0.08, 0.06), Color(0.85, 0.78, 0.55)][i], 0.9))
	var fr := [Color(0.03, 0.12, 0.45), Color(0.92, 0.92, 0.92), Color(0.75, 0.05, 0.08)]; _mat(L, Vector3(13.2, 0, 8.0), fr)
	# une borne d'incendie, des bancs, un peu de vert devant les bureaux
	v.semer("fire_hydrant", C + Vector3(12.6, 0.13, 20.4)); _haies(v, C, [[26.5, 5.0, 8.0, 0.0], [24.0, 20.0, 14.0, 0.0]]); v.semer("banc", C + Vector3(25.0, 0.13, 8.0), PI); for q in [[29, 13], [15.5, 15], [30, -17]]: v.arbre(C + Vector3(q[0], 0.13, q[1]), 0.8)
