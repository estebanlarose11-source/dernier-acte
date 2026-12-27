class_name Geole extends Piece
## La maison d'arrêt vue de dehors, dans la campagne à l'ouest : mur, miradors, bâtiments, cour. On y sort libre, on y dépose un mandat, on lance un colis.
## Repère local : la porte regarde vers +Z (dehors : vers l'ouest). L'intérieur où l'on purge sa peine est dans prison.gd.
const X := 56.0; const Z := 60.0; const HM := 6.0       # demi-largeur, demi-longueur, hauteur du mur
const MANDAT := 150.0
const LANCER := 6.0        # heures entre deux colis
const CACHE := 20.0        # doses au plus dans un colis
const VUE := 9.0           # demi-longueur de la bande éclairée
var jv: JeuVille
var phares: Array = []     # projecteurs des miradors
var fen: StandardMaterial3D
var soupcon := 0.0
var t := 0.0
var baies: Array = []
var barreaux: Array = []

static func route() -> void:   # le chemin d'accès, ajouté aux routes de la campagne avant qu'on les dessine
	var S: Array = Dehors.D.sites.prison; var P := []; var x := -1572.0
	while x < S[0] - Z - 9.0: P.append([x, Dehors.terrain(x, S[2]) + 0.05, S[2]]); x += 5.0
	Dehors.D.routes["prison"] = {"p": P, "pont": []}
func _init() -> void:
	super._init(); var S: Array = Dehors.D.sites.prison; name = "Geole"; o = Vector3(S[0], S[1] + 0.02, S[2]); position = o; rotation.y = -PI / 2; _batir()
func monde(p: Vector3) -> Vector3: return o + Basis(Vector3.UP, -PI / 2) * p
func porte() -> Dictionary: return {"porte": monde(Vector3(-5.2, 0, Z + 3.4)), "dir": Vector3(-1, 0, 0), "r": -PI / 2, "t": Vector3(16, 9, 10), "p": monde(Vector3(0, 0, Z + 3)), "nom": "Maison d’arrêt de Valmère"}
func _batir() -> void:
	var bet := mat("beton", Color(0.80, 0.79, 0.75), 0.22); var br := mat("brique_claire", Color(0.84, 0.79, 0.72), 0.35); var sol := mat("beton_sol", Color(0.62, 0.62, 0.61), 0.22, 0.95); var gou := mat("asphalte", Color(0.72, 0.72, 0.72), 0.25, 0.95); var fer := mat("", Color(0.32, 0.36, 0.38), 1, 0.5, 0.6); var bl := mat("", Color(0.86, 0.86, 0.82), 1, 0.9); var bleu := mat("", Color(0.10, 0.20, 0.36), 1, 0.45, 0.3); var toit := mat("metal", Color(0.42, 0.44, 0.46), 0.3, 0.6, 0.3)
	b(Vector3(0, -0.45, 0), Vector3(X * 2 + 5, 1.0, Z * 2 + 5), sol); b(Vector3(0, -0.45, Z + 14.0), Vector3(52, 0.98, 23), gou)
	# le mur : pans, chaperon rond, soubassement
	var P := [[Vector3(-(X + 9) / 2, 0, Z), X - 9, 0.0], [Vector3((X + 9) / 2, 0, Z), X - 9, 0.0], [Vector3(0, 0, -Z), X * 2, 0.0], [Vector3(-X, 0, 0), Z * 2, PI / 2], [Vector3(X, 0, 0), Z * 2, PI / 2]]
	for q in P:
		var B := Basis(Vector3.UP, q[2]); b(q[0] + Vector3(0, HM / 2, 0), Vector3(q[1], HM, 0.45), bet, true, q[2]); b(q[0] + Vector3(0, 0.35, 0), Vector3(q[1] + 0.1, 0.7, 0.62), mat("beton", Color(0.52, 0.52, 0.50), 0.22), false, q[2]); cyl(q[0] + Vector3(0, HM, 0), 0.34, q[1], bet, B * Basis(Vector3.BACK, PI / 2))
		var n := int(q[1] / 6.0); for i in n + 1: b(q[0] + B * Vector3(-q[1] / 2 + i * q[1] / n, HM / 2, 0), Vector3(0.5, HM, 0.66), bet, false, q[2])
	_barbeles(P)
	# miradors, avec leur projecteur
	for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]:
		var c := Vector3(sx * X, 0, sz * Z); b(c + Vector3(0, 4.6, 0), Vector3(2.6, 9.2, 2.6), bet, true); b(c + Vector3(0, 9.35, 0), Vector3(4.6, 0.3, 4.6), bet); b(c + Vector3(0, 9.95, 0), Vector3(4.2, 0.9, 4.2), bleu); b(c + Vector3(0, 11.0, 0), Vector3(4.0, 1.2, 4.0), mat("", Color(0.10, 0.15, 0.18), 1, 0.08, 0.5)); b(c + Vector3(0, 11.75, 0), Vector3(5.0, 0.25, 5.0), toit)
		for i in 4: var a := i * PI / 2 + PI / 4; b(c + Vector3(cos(a) * 2.75, 11.0, sin(a) * 2.75), Vector3(0.14, 1.3, 0.14), fer)
		for i in 3: b(c + Vector3(sx * 2.32, 9.6, -1.6 + i * 1.6), Vector3(0.05, 0.05, 0.05), fer)
		cyl(c + Vector3(sx * 2.4, 10.2, 0), 0.22, 0.4, fer, Basis(Vector3.BACK, PI / 2)); cyl(c + Vector3(sx * 2.61, 10.2, 0), 0.19, 0.02, lum(Color(1.0, 0.95, 0.8), 3.0), Basis(Vector3.BACK, PI / 2))
		if sz < 0: var l := SpotLight3D.new(); l.position = c + Vector3(sx * 2.7, 10.2, 0); l.light_color = Color(1.0, 0.94, 0.8); l.spot_range = 75; l.spot_angle = 9; l.light_energy = 0; l.distance_fade_enabled = true; l.distance_fade_begin = 260; l.distance_fade_length = 40; add_child(l); phares.append([l, sx])
	# la porte d'entrée : un bâtiment bas, le sas des véhicules, la petite porte
	b(Vector3(0, 4.5, Z - 1), Vector3(18, 9, 9), br, true); b(Vector3(0, 9.15, Z - 1), Vector3(19, 0.35, 10), bet); b(Vector3(0, 7.75, Z + 3.56), Vector3(15.6, 1.5, 0.14), bleu); texte(Vector3(0, 7.75, Z + 3.65), 0, "MAISON D’ARRÊT DE VALMÈRE", 0.95, Color(0.95, 0.95, 0.92))
	b(Vector3(2.6, 2.5, Z + 3.54), Vector3(6.4, 5.0, 0.12), bet); b(Vector3(2.6, 2.4, Z + 3.62), Vector3(5.6, 4.7, 0.12), bleu); for i in 7: b(Vector3(2.6, 0.35 + i * 0.68, Z + 3.70), Vector3(5.5, 0.05, 0.05), fer)
	b(Vector3(-5.2, 1.25, Z + 3.54), Vector3(1.7, 2.6, 0.12), bet); b(Vector3(-5.2, 1.15, Z + 3.62), Vector3(1.15, 2.25, 0.12), bleu); b(Vector3(-5.2, 1.75, Z + 3.70), Vector3(0.6, 0.35, 0.03), mat("", Color(0.08, 0.10, 0.12), 1, 0.1)); b(Vector3(-5.2, 2.8, Z + 4.2), Vector3(2.4, 0.12, 1.4), bet)
	texte(Vector3(-7.4, 1.9, Z + 3.62), 0, "VISITES\n9 h à 17 h", 0.24, Color(0.1, 0.12, 0.2)); b(Vector3(-3.7, 1.5, Z + 3.60), Vector3(0.26, 0.4, 0.08), fer); b(Vector3(-3.7, 1.6, Z + 3.65), Vector3(0.12, 0.06, 0.02), lum(Color(0.4, 0.8, 1.0), 1.5))
	for i in 5: _fenetre(Vector3(-7.0 + i * 3.5, 6.0, Z + 3.55), 0.0)
	for s in [-1.0, 1.0]: lampe(Vector3(s * 6.0, 5.4, Z + 5.5), Color(1.0, 0.82, 0.55), 2.0, 11.0); b(Vector3(s * 6.0, 5.5, Z + 3.8), Vector3(0.5, 0.2, 0.4), lum(Color(1.0, 0.85, 0.6), 2.5))
	# le drapeau
	cyl(Vector3(-9.8, 6.0, Z + 6.0), 0.07, 12.0, mat("", Color(0.85, 0.86, 0.87), 1, 0.3, 0.8)); for i in 3: b(Vector3(-9.35 + i * 0.75, 11.0, Z + 6.0 + sin(i * 1.4) * 0.12), Vector3(0.76, 1.5, 0.03), mat("", [Color(0.05, 0.14, 0.42), Color(0.92, 0.92, 0.92), Color(0.72, 0.06, 0.08)][i], 1, 0.9), false, -0.16 + i * 0.16)
	# le parking des visites
	for i in 9: b(Vector3(-23.0 + i * 2.8, 0.045, Z + 21.0), Vector3(0.1, 0.01, 5.0), bl)
	for i in 4: b(Vector3(14.0, 0.5, Z + 6.0 + i * 2.2), Vector3(0.5, 1.0, 0.5), mat("beton", Color(0.7, 0.7, 0.68), 0.4), true)
	pose("van", Vector3(20, 0.05, Z + 12), 0.1); pose("covered_car", Vector3(-21.6, 0.05, Z + 21), 0.02); pose("covered_car", Vector3(-13.2, 0.05, Z + 21), 0.05); for i in 2: pose("painted_wooden_bench", Vector3(-12.5, 0.05, Z + 5.0 + i * 2.6), -PI / 2, 1.2)
	cyl(Vector3(9.2, 1.0, Z + 24.0), 0.09, 2.0, fer); b(Vector3(6.0, 1.1, Z + 24.0), Vector3(6.6, 0.12, 0.08), mat("danger", Color.WHITE, 1.0)); b(Vector3(10.6, 1.3, Z + 23.0), Vector3(1.8, 2.6, 1.8), bleu, true); b(Vector3(10.6, 1.7, Z + 23.0), Vector3(1.86, 0.9, 1.5), mat("", Color(0.10, 0.15, 0.18), 1, 0.08, 0.5))
	for x: float in [-22.0, 2.0, 22.0]: cyl(Vector3(x, 3.0, Z + 24.8), 0.07, 6.0, fer); b(Vector3(x, 6.0, Z + 24.3), Vector3(0.28, 0.10, 1.1), fer); b(Vector3(x, 5.94, Z + 24.0), Vector3(0.22, 0.04, 0.5), lum(Color(1.0, 0.82, 0.55), 2.5)); lampe(Vector3(x, 5.4, Z + 23.5), Color(1.0, 0.80, 0.52), 3.2, 17.0)
	# les bâtiments de détention : une grande nef et deux ailes
	for q in [[Vector3(0, 0, -10), Vector3(78, 14, 15)], [Vector3(-27, 0, -34), Vector3(15, 14, 34)], [Vector3(27, 0, -34), Vector3(15, 14, 34)], [Vector3(0, 0, 14), Vector3(13, 10.5, 34)]]:
		var c: Vector3 = q[0]; var s: Vector3 = q[1]; b(c + Vector3(0, s.y / 2, 0), s, br, true); b(c + Vector3(0, s.y + 0.2, 0), s * Vector3(1, 0, 1) + Vector3(0.9, 0.4, 0.9), bet); b(c + Vector3(0, 0.6, 0), s * Vector3(1, 0, 1) + Vector3(0.16, 1.2, 0.16), bet); var nt := int(maxf(s.x, s.z) / 9.0)
		b(c + Vector3(0, s.y + 0.9, 0), s * Vector3(0.94, 0, 0.94) + Vector3(0, 1.0, 0), toit); for i in nt: var u := (i + 0.5) / nt - 0.5; b(c + Vector3(u * s.x * 0.9 if s.x > s.z else 0.0, s.y + 1.7, u * s.z * 0.9 if s.z >= s.x else 0.0), Vector3(1.4, 0.9, 1.4), fer)
		for y in int(s.y / 3.2): for f in 4:   # quatre façades
			var L := s.x if f % 2 == 0 else s.z; var r := f * PI / 2; var pr := (s.z if f % 2 == 0 else s.x) / 2 + 0.02; for i in int(L / 3.1): _fenetre(c + Basis(Vector3.UP, r) * Vector3(-L / 2 + (i + 0.5) * L / int(L / 3.1), 2.5 + y * 3.1, pr), r)
	# la cour, à l'est : terrain, bancs, grillage
	for q in [[0, 0, 26, 0.1], [0, 15, 26, 0.1], [-13, 7.5, 0.1, 15], [13, 7.5, 0.1, 15], [0, 7.5, 0.1, 15]]: b(Vector3(34 + q[0] * 0.75, 0.06, 18 + q[1]), Vector3(q[2] * (0.75 if q[2] > 1 else 1.0), 0.01, q[3]), bl)
	for s in [-1.0, 1.0]: cyl(Vector3(34 + s * 10.2, 1.7, 25.5), 0.07, 3.4, fer); b(Vector3(34 + s * 9.9, 3.1, 25.5), Vector3(0.06, 1.0, 1.5), bl)
	for i in 4: pose("painted_wooden_bench", Vector3(26 + i * 5.0, 0.05, 36.5), PI, 1.3, false)
	finir(); _grouper()
func _fenetre(p: Vector3, r: float) -> void: baies.append(Transform3D(Basis(Vector3.UP, r), p))
func _grouper() -> void:   # toutes les fenêtres en trois dessins : allumées, éteintes, barreaux
	fen = StandardMaterial3D.new(); fen.albedo_color = Color(0.20, 0.24, 0.28); fen.roughness = 0.2; fen.emission_enabled = true; fen.emission = Color(1.0, 0.80, 0.50); fen.emission_energy_multiplier = 0.0
	var L := [[], []]; for i in baies.size(): L[0 if hash(i * 7) % 5 < 2 else 1].append(baies[i])
	var v := BoxMesh.new(); v.size = Vector3(1.15, 1.05, 0.05); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var x := BoxMesh.new()
	for q in [[0, 0.58, 1.4, 0.12, 0.2], [0, -0.58, 1.5, 0.12, 0.26], [-0.64, 0, 0.12, 1.2, 0.2], [0.64, 0, 0.12, 1.2, 0.2], [0, 0, 1.2, 0.05, 0.12]]: x.size = Vector3(q[2], q[3], q[4]); st.append_from(x, 0, Transform3D(Basis.IDENTITY, Vector3(q[0], q[1], 0.03)))
	for i in 6: x.size = Vector3(0.04, 1.1, 0.04); st.append_from(x, 0, Transform3D(Basis.IDENTITY, Vector3(-0.5 + i * 0.2, 0, 0.10)))
	_serie(v, L[0], fen); _serie(v, L[1], mat("", Color(0.10, 0.12, 0.14), 1, 0.15, 0.2)); _serie(st.commit(), baies, mat("", Color(0.56, 0.57, 0.56), 1, 0.7, 0.2))
	for c in get_children(): if c is GeometryInstance3D: c.visibility_range_end = 1500.0
	for c in get_children(): if c is MultiMeshInstance3D and c.has_meta("fil"): c.visibility_range_end = 190.0
func _serie(m: Mesh, L: Array, a: Material) -> MultiMeshInstance3D:
	var x := MultiMesh.new(); x.transform_format = MultiMesh.TRANSFORM_3D; x.mesh = m; x.instance_count = L.size(); for i in L.size(): x.set_instance_transform(i, L[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = x; n.material_override = a; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); return n
func _barbeles(P: Array) -> void:   # des rouleaux de barbelés au-dessus du mur
	var T := TorusMesh.new(); T.inner_radius = 0.40; T.outer_radius = 0.43; T.rings = 12; T.ring_segments = 3; var L := []
	for q in P: var B := Basis(Vector3.UP, q[2]); for i in int(q[1] / 0.55): L.append(Transform3D(B * Basis(Vector3.BACK, PI / 2 + 0.28 * (1 if i % 2 else -1)), q[0] + B * Vector3(-q[1] / 2 + (i + 0.5) * 0.55, HM + 0.62, 0)))
	_serie(T, L, mat("", Color(0.62, 0.64, 0.66), 1, 0.35, 0.9)).set_meta("fil", true)

# ───── ce qu'on y fait
## où passe la lumière du mirador, le long du mur (repère local)
func balaye(s: float) -> float: return sin(t * 0.16 + s * 1.3) * (Z - 8.0)
func lieu_lancer(s: float) -> Vector3: return monde(Vector3(s * (X + 2.2), 0, 22.0))
func pas(dt: float) -> void:
	var loin := jv.ici().distance_to(o); if jv.piece != null or loin > 700.0: soupcon = 0.0; return
	t += dt; var n: float = jv.ville.nuit; fen.emission_energy_multiplier = 1.5 * n
	for q in phares: var l: SpotLight3D = q[0]; l.visible = n > 0.3 and loin < 300.0; l.light_energy = 30.0 * n; if l.visible: l.look_at(monde(Vector3(q[1] * (X + 5.0), 0, balaye(q[1]))), Vector3.UP)
	# trop longtemps sous la lumière, au pied du mur : le mirador donne l'alerte
	var p: Vector3 = Basis(Vector3.UP, PI / 2) * (jv.ici() - o); var s := signf(p.x); var e := absf(p.x) - X; var vu := jv.etat == "pied" and e > 0.0 and e < 9.0 and absf(p.z) < Z and absf(p.z - balaye(s)) < VUE and jv.vie.etoiles == 0
	var avant := soupcon; soupcon = clampf(soupcon + (dt * (0.30 if jv.j.bas else 0.5) if vu else -dt * 0.35), 0, 1); if avant <= 0 and vu: jv.dire("Le mirador regarde par ici. Attends qu’il tourne", "aide")
	if soupcon >= 1.0: soupcon = 0.0; jv.vie.chercher(2); jv.sons.jouer("sting"); jv.dire("« Vous, au pied du mur ! » Le mirador appelle la police", "bad")
func actions(p: Vector3, L: Array) -> void:
	if p.distance_to(o) > 140.0: return
	var D: Dictionary = jv.V.dedans; var e: float = porte().porte.distance_to(p)
	if e < 3.0:
		var ou: bool = jv.V.heure >= 9.0 and jv.V.heure < 17.0
		if not ou: L.append(JeuVille._a("parloir", "Visites de 9 h à 17 h", e, 0.3, func(): jv.dire("Reviens entre 9 h et 17 h", "aide")))
		elif int(D.jour) == int(jv.V.jour): L.append(JeuVille._a("parloir", "Mandat déjà déposé aujourd’hui", e, 0.3, func(): jv.dire("Un seul mandat par jour", "aide")))
		else: L.append(JeuVille._a("parloir", "Déposer un mandat pour un détenu : %s" % Campagne.eur(MANDAT), e, 0.8, mandat))
	for s in [-1.0, 1.0]:
		var d := lieu_lancer(s).distance_to(p); if d < 3.2: var k := produit(); L.append(JeuVille._a("lancer", ("Lancer un colis par-dessus le mur : %s" % Empire.DROGUES[k].n.to_lower()) if k else "Le mur de la cour. Il te faudrait de quoi remplir un colis", d, 2.6 if k else 0.3, lancer))
func mandat() -> bool:
	if not Empire.payer(MANDAT, false, "sale"): jv.dire("Il te faut %s" % Campagne.eur(MANDAT), "bad"); return false
	var D: Dictionary = jv.V.dedans; D.jour = int(jv.V.jour); D.amis = mini(8, int(D.amis) + 1); jv.sons.jouer("ok"); jv.hud.carte("Le parloir", "Mandat déposé", "%d ami%s dedans : si tu tombes, on te respectera dès le premier jour" % [D.amis, "s" if D.amis > 1 else ""]); jv.garder(); return true
func produit() -> String:   # ce qu'on a sur soi et qui se vend le mieux dedans
	var r := ""; for k in ["cocaine", "ecstasy", "herbe"]: if r == "" and jv.V.sac.has(k) and jv.V.sac[k].g >= 5.0: r = k
	return r
func gain(k: String, n: float) -> float: return roundf(n * Taule.PRIX[k] / Taule.DOSE[k] * 0.62 * (0.55 + 0.6 * jv.V.sac[k].pur) * (1.0 + 0.03 * jv.V.dedans.amis) / 10.0) * 10.0
func lancer() -> bool:
	var k := produit(); var D: Dictionary = jv.V.dedans; if k == "": jv.dire("Rien à envoyer : il faut au moins 5 doses sur toi", "aide"); return false
	var h: float = jv.V.jour * 24.0 + jv.V.heure; if h < float(D.colis): jv.dire("Trop tôt. Prochain colis dans %d h" % ceili(float(D.colis) - h), "aide"); return false
	var n := minf(CACHE, jv.V.sac[k].g); var x := gain(k, n); jv.V.sac[k].g -= n; if jv.V.sac[k].g < 0.5: jv.V.sac.erase(k)
	D.colis = h + LANCER; _voler(); jv.sons.jouer("zip")
	if randf() < 0.10: jv.dire("Un surveillant a ramassé le colis : perdu", "bad"); jv.chauffe(6.0)
	else: Empire.sale(x); Progression.gain("livraison"); D.amis = mini(8, int(D.amis) + 1); jv.dire("Colis récupéré dans la cour : %s" % Campagne.eur(x), "or"); Empire.stat("ventes", int(n))
	jv.garder(); return true
func _voler() -> void:   # le sac passe au-dessus des barbelés
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.14; s.height = 0.24; m.mesh = s; m.material_override = mat("", Color(0.08, 0.08, 0.09), 1, 0.6); add_child(m); var p: Vector3 = Basis(Vector3.UP, PI / 2) * (jv.j.position - o) + Vector3(0, 1.6, 0); var s_ := signf(p.x); m.position = p
	var w := create_tween(); w.tween_method(func(u: float): m.position = Vector3(p.x - s_ * u * 17.0, p.y + 7.5 * sin(u * PI) - u * 1.5, p.z), 0.0, 1.0, 1.1); w.tween_callback(m.queue_free)
