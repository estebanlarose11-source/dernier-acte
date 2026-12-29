class_name Nocturne extends Club
## Les deux affaires de nuit du gang : l'étage d'hôtel au-dessus du casino, et le cabaret Le Rubis. Le décor et les gens seulement ; les gestes sont dans soir.gd, les règles dans nuits.gd.
## Rien de sexuel n'est montré : à l'hôtel les portes sont fermées, au Rubis la revue danse habillée.
const PORTES := [Vector3(-1.75, 0, 0.6), Vector3(1.75, 0, 0.6), Vector3(-1.75, 0, -3.4), Vector3(1.75, 0, -3.4), Vector3(-1.75, 0, -7.4), Vector3(1.75, 0, -7.4), Vector3(-1.75, 0, -11.4), Vector3(1.75, 0, -11.4)]
const SCENE := [Vector3(0, 0.8, 1.2), Vector3(-1.7, 0.8, -8.2), Vector3(1.7, 0.8, -8.2), Vector3(0, 0.8, -3.6), Vector3(-3.4, 0.8, -9.2), Vector3(3.4, 0.8, -9.2), Vector3(0, 0.8, -8.0), Vector3(0, 0.8, -6.0)]
var k := ""                    # hotel ou rubis
var lampes: Array = []         # hôtel : la lumière au-dessus de chaque porte (rouge : occupée)
var equipe := {}               # numéro d'une personne -> sa fiche dans `foule`
var client = null              # celui qui fait des histoires
var _vu := []

func _init(k0: String) -> void: k = k0; super._init(k0)
func _boite() -> void:
	if k == "hotel": _hotel()
	else: _rubis()
func _plante(p: Vector3) -> void: b(p + Vector3(0, 0.21, 0), Vector3(0.9, 0.42, 0.32), noir, true); for i in 3: pose("potted_plant_04", p + Vector3(-0.24 + i * 0.24, 0.40, 0), i * 1.4, 2.4 + 0.4 * (i % 2), false)

# ───── l'étage : l'ascenseur au sud, le salon, puis le couloir des huit suites
func _hotel() -> void:
	W = 18.0; L = 30.0; H = 3.5; var X := Nuits.N("hotel"); var luxe := int(X.deco); env.tonemap_exposure = 1.35; env.ambient_light_energy = 1.25; env.ambient_light_color = Color(1.0, 0.92, 0.84); env.fog_enabled = false
	var or_ := mat("", Color(0.80, 0.64, 0.45), 1, 0.26, 0.85); var chaud := lum(Color(1.0, 0.80, 0.56), 2.6); var noyer := mat("bois", Color(0.78, 0.66, 0.52), 0.5, 0.45); var mu := mat("platre", [Color(0.42, 0.38, 0.36), Color(0.34, 0.38, 0.44), Color(0.27, 0.34, 0.46)][luxe], 0.35, 0.7); var mn := mat("marbre_noir", Color(0.40, 0.44, 0.52), 0.4, 0.08); var tap := mat("moquette", [Color(0.44, 0.40, 0.42), Color(0.40, 0.36, 0.52), Color(0.36, 0.38, 0.62)][luxe], 0.6, 1.0); var cuir := mat("cuir", [Color(0.50, 0.42, 0.36), Color(0.34, 0.42, 0.52), Color(0.66, 0.26, 0.30)][luxe], 1.4, 0.45); var bl := mat("", Color(0.75, 0.73, 0.70) if luxe == 0 else Color(0.34, 0.35, 0.40), 1, 0.8)
	pts = {"entree": Vector3(0, 0, 12.8), "sortie": Vector3(0, 0, 14.0), "issue": Vector3(0, 0, 14.0), "gerant": Vector3(-5.3, 0, 9.6), "coffre": Vector3(-7.9, 0, 6.0), "bar": Vector3(5.4, 0, 12.0), "vip": Vector3(4.0, 0, 6.0), "dj": Vector3(0, 0, -13)}
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), tap); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), bl); b(Vector3(0, 0.005, 12.6), Vector3(5.0, 0.012, 4.6), mat("marbre", Color(0.80, 0.83, 0.88), 0.35, 0.10))
	for q in [[0, L / 2, W, 0.2], [-W / 2, 8.8, 0.2, 12.6], [W / 2, 8.8, 0.2, 12.6], [0, -L / 2, 3.6, 0.2]]: b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), mu, true)
	for s in [-1.0, 1.0]:
		b(Vector3(s * 5.4, H / 2, 2.5), Vector3(7.2, H, 0.2), mu, true); b(Vector3(s * 1.9, H / 2, -6.25), Vector3(0.2, H, 17.5), mu, true)   # le fond du salon, puis le couloir
		b(Vector3(s * 1.76, 0.06, -6.25), Vector3(0.05, 0.12, 17.5), mn); b(Vector3(s * 1.76, H - 0.12, -6.25), Vector3(0.05, 0.03, 17.5), chaud); b(Vector3(s * (W / 2 - 0.13), H - 0.12, 8.8), Vector3(0.05, 0.03, 12.4), chaud)
		for i in 38: b(Vector3(s * (2.05 + i * 0.18), 1.72, 2.63), Vector3(0.09, 3.2, 0.05), noyer)
		pose("hanging_picture_frame_01", Vector3(s * 5.4, 1.35, 2.72), 0, 2.2, false)
	for i in PORTES.size():
		var p: Vector3 = PORTES[i]; var s := signf(p.x); b(p + Vector3(0, 1.08, 0), Vector3(0.10, 2.16, 1.02), noyer); b(p + Vector3(-s * 0.03, 2.20, 0), Vector3(0.10, 0.08, 1.18), or_); for z in [-0.56, 0.56]: b(p + Vector3(-s * 0.03, 1.08, z), Vector3(0.10, 2.24, 0.07), or_)
		b(p + Vector3(-s * 0.09, 1.02, 0.38), Vector3(0.05, 0.05, 0.16), or_); texte(p + Vector3(-s * 0.058, 1.72, 0), -s * PI / 2, "80%d" % (i + 1), 0.17, Color(0.95, 0.82, 0.60))
		var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.05, 0.05, 0.46); m.mesh = bm; var a := StandardMaterial3D.new(); a.emission_enabled = true; a.albedo_color = Color.BLACK; m.material_override = a; m.position = p + Vector3(-s * 0.10, 2.36, 0); add_child(m); lampes.append(a)
		if i % 2 == 0 and i < 6: for w in [-1.0, 1.0]: b(Vector3(w * 1.74, 1.95, p.z - 2.0), Vector3(0.10, 0.34, 0.12), lum(Color(1.0, 0.80, 0.56), 3.4)); b(Vector3(w * 1.76, 1.95, p.z - 2.0), Vector3(0.08, 0.42, 0.18), or_)
	b(Vector3(0, 1.7, -L / 2 + 0.12), Vector3(2.4, 2.5, 0.05), or_); b(Vector3(0, 1.7, -L / 2 + 0.16), Vector3(2.28, 2.38, 0.05), mat("", Color(0.03, 0.05, 0.10), 1, 0.05, 0.4)); _ville_au_loin(Vector3(0, 1.7, -L / 2 + 0.20), 2.2, 2.2); _plante(Vector3(0, 0, -L / 2 + 0.6))
	# l'ascenseur privé
	b(Vector3(0, 1.25, L / 2 - 0.14), Vector3(2.1, 2.5, 0.08), or_); for s in [-1.0, 1.0]: b(Vector3(s * 0.46, 1.18, L / 2 - 0.19), Vector3(0.90, 2.30, 0.04), mat("", Color(0.42, 0.40, 0.38), 1, 0.22, 0.95))
	b(Vector3(1.32, 1.2, L / 2 - 0.13), Vector3(0.12, 0.22, 0.04), mn); b(Vector3(1.32, 1.22, L / 2 - 0.16), Vector3(0.05, 0.05, 0.02), chaud); texte(Vector3(0, 2.72, L / 2 - 0.13), PI, "CASINO  ▾", 0.22, Color(1.0, 0.86, 0.62))
	# l'accueil de madame Irène, le coffre derrière elle
	b(Vector3(-6.1, 0.55, 9.6), Vector3(0.7, 1.1, 3.2), mn, true); b(Vector3(-6.1, 1.12, 9.6), Vector3(0.84, 0.05, 3.3), or_); b(Vector3(-5.73, 0.16, 9.6), Vector3(0.02, 0.04, 3.1), chaud); cyl(Vector3(-6.1, 1.30, 10.8), 0.06, 0.34, or_); cyl(Vector3(-6.1, 1.56, 10.8), 0.16, 0.22, lum(Color(1.0, 0.82, 0.58), 3.0), Basis.IDENTITY, 0.10)
	b(Vector3(-W / 2 + 0.14, 1.9, 9.6), Vector3(0.06, 1.9, 3.6), noyer); texte(Vector3(-W / 2 + 0.19, 2.35, 9.6), PI / 2, "HUITIÈME ÉTAGE", 0.26, Color(1.0, 0.86, 0.62)); for i in 8: b(Vector3(-W / 2 + 0.20, 1.55 + 0.26 * (i / 4), 8.9 + (i % 4) * 0.46), Vector3(0.03, 0.12, 0.06), or_)
	b(Vector3(-8.35, 0.55, 5.6), Vector3(0.9, 1.1, 0.9), mat("", Color(0.16, 0.18, 0.20), 1, 0.35, 0.7), true); cyl(Vector3(-7.88, 0.62, 5.6), 0.12, 0.05, or_, Basis(Vector3.FORWARD, PI / 2)); b(Vector3(-7.89, 0.62, 5.86), Vector3(0.03, 0.22, 0.05), or_)
	# le salon : canapés, table basse, petit bar
	_canape(Vector3(4.6, 0, 3.5), 0.0, 2.8, cuir); _canape(Vector3(W / 2 - 0.75, 0, 6.2), -PI / 2, 2.8, cuir); _canape(Vector3(-4.6, 0, 3.5), 0.0, 2.4, cuir); for q in [Vector3(4.6, 0, 5.4), Vector3(-4.6, 0, 5.1)]: _table(q, 0.55, 0.42, or_); cyl(q + Vector3(0, 0.44, 0), 0.54, 0.03, mn); cyl(q + Vector3(0.1, 0.53, 0), 0.05, 0.14, lum(Color(1.0, 0.62, 0.30), 3.0))
	if Nuits.a_moi("hotel"): for q in [["cocaine", 4.35, 5.4], ["ecstasy", -4.75, 5.1]]: Plateau.servir(self, q[0], Vector3(q[1], 0.476, q[2]))
	b(Vector3(5.4, 0.55, 13.1), Vector3(4.4, 1.1, 0.6), mn, true); b(Vector3(5.4, 1.12, 13.1), Vector3(4.5, 0.05, 0.74), or_); b(Vector3(5.4, 0.98, 12.78), Vector3(4.3, 0.04, 0.02), chaud); for y in 2: b(Vector3(5.4, 1.65 + y * 0.55, L / 2 - 0.26), Vector3(4.2, 0.03, 0.26), or_); b(Vector3(5.4, 1.63 + y * 0.55, L / 2 - 0.14), Vector3(4.2, 0.02, 0.02), chaud); for i in 17: var ha := 0.24 + 0.05 * ((i * 5 + y) % 3); cyl(Vector3(3.45 + i * 0.245, 1.67 + y * 0.55 + ha / 2, L / 2 - 0.26), 0.036, ha, mat("", [Color(0.55, 0.22, 0.05), Color(0.10, 0.42, 0.22), Color(0.85, 0.82, 0.72), Color(0.16, 0.24, 0.62)][(i * 3 + y) % 4], 1, 0.08))
	for i in 3: var z := 4.1 + i * 1.3; cyl(Vector3(z, 0.72, 12.3), 0.18, 0.08, cuir); cyl(Vector3(z, 0.36, 12.3), 0.03, 0.70, or_); cyl(Vector3(z, 0.02, 12.3), 0.19, 0.03, or_)
	for z in [5.0, 10.0]: _anneau(Vector3(0, H - 0.30, z), 1.0 if z < 6 else 0.75, 0.022, lum(Color(1.0, 0.86, 0.66), 4.0))
	for p in [Vector3(2.4, 0, 14.4), Vector3(-2.4, 0, 14.4)]: _plante(p)
	for q in [Vector3(8.4, 0, 3.4), Vector3(-8.4, 0, 3.4), Vector3(8.4, 0, 9.0)]: cyl(q + Vector3(0, 0.02, 0), 0.17, 0.03, or_); cyl(q + Vector3(0, 0.8, 0), 0.016, 1.6, or_); cyl(q + Vector3(0, 1.66, 0), 0.22, 0.30, lum(Color(1.0, 0.82, 0.60), 2.4), Basis.IDENTITY, 0.15)   # des lampadaires
	for z in [6.2, 11.6]: pose("hanging_picture_frame_01", Vector3(W / 2 - 0.12, 1.35, z), -PI / 2, 2.0, false)
	for w in [-1.0, 1.0]: b(Vector3(w * 1.5, 0.013, -6.2), Vector3(0.04, 0.012, 17.0), or_)
	if luxe >= 1: for i in 5: b(Vector3(W / 2 - 0.14, 1.75, 8.2 + i * 0.36), Vector3(0.06, 2.6, 0.16), noyer)
	if luxe >= 2: b(Vector3(0, 0.02, 7.2), Vector3(3.6, 0.03, 5.0), mat("tapis", Color(0.42, 0.14, 0.22), 0.5)); b(Vector3(0, 0.016, 7.2), Vector3(3.9, 0.03, 5.3), or_)
func _ville_au_loin(c: Vector3, w: float, h: float) -> void:   # la ville de nuit, par la fenêtre
	for i in 90: var y := pow(g.randf(), 1.6); b(c + Vector3((g.randf() - 0.5) * w, -h / 2 + y * h * 0.62, 0.0), Vector3(0.012, 0.016, 0.004), lum([Color(1.0, 0.82, 0.55), Color(0.75, 0.86, 1.0), Color(1.0, 0.55, 0.30)][i % 3], 2.6))

# ───── Le Rubis : un club d'aujourd'hui, laque noire et lumière. Ambiance, plafond, sol et équipements au choix (Nuits.AMEN)
func _hexa(c: Vector3, r: float, m: Material) -> void: for i in 6: var a := i * TAU / 6.0 + TAU / 12.0; b(c + Vector3(cos(a) * r * 0.866, 0, sin(a) * r * 0.866), Vector3(0.05, 0.05, r * 0.94), m, false, -a)
func _dalles(c: Vector3, tt: Vector2, gr: Vector2, f: float) -> void: var m := _led(c, tt, 0.0, 0, gr, f); m.rotation.x = -PI / 2
func _tube(c: Vector3, r: float, h: float, m: Material) -> void: cyl(c + Vector3(0, h / 2, 0), r, h, m)
func _rubis() -> void:
	W = 20.0; L = 28.0; H = 5.0; pj = Vector3(0, 0, -1.0); rp = 2.2; var X := Nuits.N("rubis"); var luxe := int(X.deco); C = Nuits.AMEN.amb[1][Nuits.choix("amb")][2]; env.tonemap_exposure = 1.5; env.ambient_light_energy = 1.35; env.ambient_light_color = C[0].lerp(Color.WHITE, 0.72)
	var ton: Color = C[0].lerp(Color(0.30, 0.02, 0.05), 0.55)                                                  # la couleur de la maison, assombrie : cuirs, velours, moquette
	var ch := mat("laiton", Color(1.0, 0.80, 0.52), 0.6, 0.24, 1.0) if luxe >= 1 else mat("", Color(0.78, 0.79, 0.83), 1, 0.16, 0.95); var acier := mat("", Color(0.86, 0.87, 0.90), 1, 0.08, 1.0)
	var c0 := lum(C[0], 3.0); var c1 := lum(C[1], 2.4); var bl := lum(Color(1.0, 0.92, 0.82), 2.6); var laque := mat("", Color(0.045, 0.045, 0.055), 1, 0.10, 0.2); var plein := mat("", Color(0.05, 0.05, 0.06), 1, 0.8)
	var capi := mat("capiton", ton.lerp(Color(0.10, 0.07, 0.08), 0.35).lightened(0.12), 1.25, 0.5); var capn := mat("capiton", Color(0.24, 0.21, 0.24), 1.25, 0.42); var velours := mat("", ton.lightened(0.16), 1, 0.92); _velouter(velours, ton)
	var noyer := mat("boiserie", Color(0.42, 0.33, 0.32), 0.4, 0.35); var mn := mat("marbre_noir", Color(0.62, 0.62, 0.68), 0.45, 0.07); var tap := mat("moquette", ton.lerp(Color(0.40, 0.22, 0.26), 0.45), 0.7, 1.0)
	var so := Nuits.choix("sol"); var sol: Material = [mat("beton_sol", Color(0.42, 0.40, 0.44), 0.22, 0.22), mn, mat("", Color(0.05, 0.05, 0.06), 1, 0.07, 0.1)][so]
	pts = {"entree": Vector3(0, 0, 12.2), "sortie": Vector3(0, 0, 13.4), "issue": Vector3(0, 0, 13.4), "bar": Vector3(-W / 2 + 2.7, 0, 3.0), "vip": Vector3(W / 2 - 3.2, 0, 0), "dj": Vector3(0, 0, -9), "gerant": Vector3(5.6, 0, 10.6), "coffre": Vector3(8.6, 0, 12.0)}
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), sol); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), plein)
	if so == 2: for s in [-1.0, 1.0]: _dalles(Vector3(s * 4.0, 0.006, 1.4), Vector2(3.6, 10.8), Vector2(5, 15), 0.55)
	else: for s in [-1.0, 1.0]: b(Vector3(s * 4.05, 0.008, 1.6), Vector3(4.1, 0.016, 10.6), tap); for e in [-1.0, 1.0]: b(Vector3(s * 4.05 + e * 2.05, 0.010, 1.6), Vector3(0.03, 0.02, 10.6), ch)
	b(Vector3(0, 0.010, 9.9), Vector3(2.2, 0.018, 7.0), tap); for e in [-1.0, 1.0]: b(Vector3(e * 1.1, 0.011, 9.9), Vector3(0.03, 0.022, 7.0), ch)
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), plein, true)
	# les murs : cuir capitonné en bas, une moulure éclairée, puis boiserie sombre et grands rideaux
	for s in [-1.0, 1.0]:
		var xm: float = s * (W / 2 - 0.15); b(Vector3(xm, 1.42, 0), Vector3(0.10, 2.0, L - 0.3), capi); b(Vector3(xm, 0.20, 0), Vector3(0.13, 0.40, L - 0.3), noyer); b(Vector3(xm, 0.42, 0), Vector3(0.15, 0.04, L - 0.3), ch); b(Vector3(xm, 2.45, 0), Vector3(0.16, 0.07, L - 0.3), ch); b(Vector3(xm, 2.52, 0), Vector3(0.08, 0.03, L - 0.3), c0); b(Vector3(xm, 3.75, 0), Vector3(0.08, 2.46, L - 0.3), noyer); b(Vector3(xm, H - 0.10, 0), Vector3(0.22, 0.20, L - 0.3), laque); b(Vector3(xm - s * 0.06, H - 0.22, 0), Vector3(0.05, 0.03, L - 0.3), c1)
		for i in 6: var z := -7.4 + i * 3.9; _applique(Vector3(xm - s * 0.06, 3.35, z), s, ch, bl)
		b(Vector3(s * 5.6, 1.42, L / 2 - 0.15), Vector3(8.6, 2.0, 0.10), capi); b(Vector3(s * 5.6, 0.20, L / 2 - 0.15), Vector3(8.6, 0.40, 0.13), noyer); b(Vector3(s * 5.6, 2.45, L / 2 - 0.15), Vector3(8.6, 0.07, 0.16), ch); b(Vector3(s * 5.6, 3.75, L / 2 - 0.15), Vector3(8.6, 2.46, 0.08), noyer); _drape(Vector3(s * 1.55, 1.75, L / 2 - 0.30), 0.95, 3.5, PI, velours)
	b(Vector3(0, 1.1, L / 2 - 0.13), Vector3(1.9, 2.3, 0.06), noyer); for s in [-1.0, 1.0]: cyl(Vector3(s * 0.12, 1.1, L / 2 - 0.21), 0.018, 0.7, ch); b(Vector3(0, 1.1, L / 2 - 0.10), Vector3(0.02, 2.2, 0.08), noir)
	b(Vector3(0, 3.55, L / 2 - 0.27), Vector3(4.3, 0.16, 0.22), ch); b(Vector3(0, 2.5, L / 2 - 0.15), Vector3(0.8, 0.24, 0.05), lum(Color(0.1, 1.0, 0.35), 2.0)); texte(Vector3(0, 4.15, L / 2 - 0.20), PI, "LE RUBIS", 0.8, C[0].lightened(0.5))
	for s in [-1.0, 1.0]: for i in 2: _objet("m:cordon", Vector3(s * 1.35, 0, 11.3 - i * 1.95), PI / 2, Color(0.42, 0.40, 0.40), false); if i == 0: mur(Vector3(s * 1.35, 0.5, 10.3), Vector3(0.3, 1.0, 3.8))
	for s in [-1.0, 1.0]: _pot(Vector3(s * 2.45, 0, 13.2), laque, ch)
	# la scène : laque noire usée par les talons, bandeau capitonné, filets de lumière, trois barres
	var pl := mat("", Color(0.035, 0.035, 0.045), 1, 0.05, 0.25)
	b(Vector3(0, 0.38, -10.2), Vector3(11.0, 0.76, 5.0), capn, true); b(Vector3(0, 0.38, -4.4), Vector3(2.4, 0.76, 6.8), capn, true); cyl(Vector3(0, 0.38, 0.6), 2.2, 0.76, capn); mur(Vector3(0, 0.4, 0.6), Vector3(3.9, 0.8, 3.9))
	b(Vector3(0, 0.78, -10.2), Vector3(11.1, 0.05, 5.1), pl); b(Vector3(0, 0.78, -4.4), Vector3(2.5, 0.05, 6.9), pl); cyl(Vector3(0, 0.78, 0.6), 2.26, 0.05, pl); mur(Vector3(0, 0.4, -10.2), Vector3(11.0, 0.8, 5.0)); mur(Vector3(0, 0.4, -4.4), Vector3(2.4, 0.8, 6.8))
	_dalles(Vector3(0, 0.808, -4.6), Vector2(1.7, 6.0), Vector2(4, 14), 0.40); _anneau(Vector3(0, 0.80, 0.6), 2.26, 0.028, ch); _anneau(Vector3(0, 0.735, 0.6), 2.24, 0.02, c0); _anneau(Vector3(0, 0.05, 0.6), 2.22, 0.025, c0); _anneau(Vector3(0, 0.806, 0.6), 1.55, 0.012, c0); _anneau(Vector3(0, 0.806, 0.6), 0.75, 0.012, c1)
	for s in [-1.0, 1.0]:
		b(Vector3(s * 1.26, 0.795, -4.75), Vector3(0.04, 0.05, 5.9), ch); b(Vector3(s * 1.25, 0.735, -4.75), Vector3(0.03, 0.03, 5.9), c0); b(Vector3(s * 1.22, 0.05, -4.75), Vector3(0.03, 0.04, 5.9), c0)
		b(Vector3(s * 3.40, 0.795, -7.64), Vector3(4.3, 0.05, 0.04), ch); b(Vector3(s * 3.40, 0.735, -7.65), Vector3(4.3, 0.03, 0.03), c0); b(Vector3(s * 3.40, 0.05, -7.68), Vector3(4.3, 0.04, 0.03), c0)
		_barre(Vector3(s * 3.4, 0.80, -9.75), H - 0.80, acier)
		for i in 3: b(Vector3(s * 6.0, 0.13 + i * 0.13 - 0.02, -8.6) + Vector3(-s * i * 0.28 + s * 0.45, 0, 0), Vector3(0.30, 0.26 + i * 0.26, 1.6), capn)   # les marches
	_barre(Vector3(0, 0.80, 0.35), H - 0.80, acier)
	# le comptoir du premier rang, tout autour du podium, et ses tabourets
	for i in 11: var a := 0.35 + i * 0.244; var q := Vector3(cos(a), 0, sin(a)); b(Vector3(0, 0.90, 0.6) + q * 2.62, Vector3(0.68, 0.045, 0.30), mn, false, PI / 2 - a); if i % 2 == 0: cyl(Vector3(0, 0.44, 0.6) + q * 2.62, 0.022, 0.88, ch)
	for i in 5: var a := 0.59 + i * 0.488; _tabouret(Vector3(0, 0, 0.6) + Vector3(cos(a), 0, sin(a)) * 3.18, PI * 1.5 - a, capi, ch)
	# le fond : mur d'images encadré de grands rideaux rouges, cantonnière en velours
	b(Vector3(0, 2.85, -L / 2 + 0.30), Vector3(8.0, 4.0, 0.30), noir); _led(Vector3(0, 2.85, -L / 2 + 0.47), Vector2(7.7, 3.7), 0.0, 1, Vector2(96, 46), 0.9 + 0.15 * luxe)
	for s in [-1.0, 1.0]: _drape(Vector3(s * 4.65, 2.85, -L / 2 + 0.75), 2.1, 4.1, 0.0, velours); _drape(Vector3(s * 7.9, 2.5, -L / 2 + 0.42), 3.9, 5.0, 0.0, velours); _enceinte(Vector3(s * 7.6, 0.62, -9.2)); _enceinte(Vector3(s * 7.6, 1.86, -9.2), false); mur(Vector3(s * 7.6, 0.9, -9.2), Vector3(1.24, 1.9, 1.0))
	_drape(Vector3(0, 4.55, -L / 2 + 0.95), 11.6, 0.85, 0.0, velours); b(Vector3(0, 4.12, -L / 2 + 0.99), Vector3(11.6, 0.035, 0.05), ch)
	for z in [-6.4, 1.6]:
		_pont(z, H - 0.42, 10.4); for i in 5: _lyre(Vector3(-4.4 + i * 2.2, H - 0.60, z), i)
	# le plafond
	match Nuits.choix("plaf"):
		0: for i in 9: var z := -11.0 + i * 2.9; b(Vector3(0, H - 0.05, z), Vector3(W - 1.0, 0.05, 0.06), c0 if i % 2 == 0 else c1); b(Vector3(0, H - 0.09, z + 1.45), Vector3(W - 0.8, 0.18, 0.22), laque)
		1: for i in 7: for j in 9: _hexa(Vector3((i - 3) * 2.6, H - 0.06, -11.4 + j * 3.0 + (1.5 if i % 2 else 0.0)), 1.55, [c0, c1, bl][(i + j * 2) % 3])
		2:
			for q in [[Vector3(0, H - 0.75, 0.6), 2.5, bl], [Vector3(0, H - 0.45, 0.6), 1.7, c0], [Vector3(-4.6, H - 0.5, 5.4), 1.6, c0], [Vector3(4.6, H - 0.7, 5.0), 1.9, c1], [Vector3(-5.6, H - 0.6, -2.6), 1.5, c1], [Vector3(5.6, H - 0.5, -3.0), 1.5, c0], [Vector3(0, H - 0.6, 9.2), 1.7, bl]]:
				_anneau(q[0], q[1], 0.04, q[2]); for i in 3: var a := i * TAU / 3; b(Vector3(q[0].x + cos(a) * q[1], (q[0].y + H) / 2, q[0].z + sin(a) * q[1]), Vector3(0.012, H - q[0].y, 0.012), ch)
		3: for i in 210: var a := i * 2.399; var d := sqrt(i / 210.0); var h := 0.3 + 0.75 * (0.5 + 0.5 * sin(d * 9.0)); var p := Vector3(cos(a) * d * 8.4, H - h, 3.0 + sin(a) * d * 8.4); b(p + Vector3(0, h / 2, 0), Vector3(0.006, h, 0.006), ch); b(p, Vector3(0.05, 0.13, 0.05), [bl, c0, c1][i % 3])
	# les tables basses et leurs fauteuils de velours, tournés vers la scène
	var T := _tables(); for i in T.size():
		var q: Vector3 = T[i]; _objet("m:coffee_table_round_01", q, i * 0.9, Color(0.30, 0.28, 0.32), false, 0.62); mur(q + Vector3(0, 0.25, 0), Vector3(0.55, 0.5, 0.55)); _verres(q + Vector3(0, 0.31, 0), i); cyl(q + Vector3(0, 0.345, 0), 0.04, 0.07, lum(Color(1.0, 0.55, 0.22), 3.5))
		for s in [-1.0, 1.0]: var f := _place(i, s); _objet("ArmChair_01", f[0], f[1], ton * 1.0)
	# les alcôves de droite : canapés capitonnés, rideaux entre deux, champagne sur la table
	for i in 3:
		var z := -4.6 + i * 3.4; b(Vector3(W / 2 - 1.45, 0.06, z), Vector3(2.7, 0.12, 3.3), tap, true); b(Vector3(W / 2 - 2.81, 0.10, z), Vector3(0.03, 0.05, 3.3), c0); _objet("m:chester", Vector3(W / 2 - 0.72, 0.12, z), -PI / 2, ton.lightened(0.05) * 6.0, true, 1.08)
		_objet("m:coffee_table_round_01", Vector3(W / 2 - 2.12, 0.12, z), 0.4, Color(0.34, 0.32, 0.36), false, 0.66); mur(Vector3(W / 2 - 2.12, 0.35, z), Vector3(0.6, 0.5, 0.6)); _seau(Vector3(W / 2 - 2.12, 0.445, z), ch); _verres(Vector3(W / 2 - 2.12, 0.445, z), i + 2)
		b(Vector3(W / 2 - 1.15, 0.66, z + 1.68), Vector3(2.0, 1.10, 0.14), capn, true); b(Vector3(W / 2 - 1.15, 1.23, z + 1.68), Vector3(2.06, 0.05, 0.18), ch); _drape(Vector3(W / 2 - 0.62, 2.3, z + 1.68), 0.85, 4.4, 0.0, velours); cyl(Vector3(W / 2 - 1.95, 3.4, z), 0.008, 3.0, noir); cyl(Vector3(W / 2 - 1.95, 1.98, z), 0.17, 0.20, ch, Basis.IDENTITY, 0.05); cyl(Vector3(W / 2 - 1.95, 1.90, z), 0.07, 0.07, bl)
	b(Vector3(W / 2 - 1.15, 0.66, -6.32), Vector3(2.0, 1.10, 0.14), capn, true); b(Vector3(W / 2 - 1.15, 1.23, -6.32), Vector3(2.06, 0.05, 0.18), ch); _drape(Vector3(W / 2 - 0.62, 2.3, -6.32), 0.85, 4.4, 0.0, velours)
	# le bar : façade capitonnée, plateau de marbre, repose-pied, miroir et vraies bouteilles
	var x := -W / 2 + 1.7; b(Vector3(x, 0.55, 3.0), Vector3(0.66, 1.06, 7.0), capn, true); b(Vector3(x + 0.03, 1.11, 3.0), Vector3(0.92, 0.06, 7.3), mn); b(Vector3(x + 0.06, 1.065, 3.0), Vector3(0.80, 0.03, 7.1), ch); b(Vector3(x + 0.38, 1.035, 3.0), Vector3(0.03, 0.03, 7.0), c0); b(Vector3(x, 0.05, 3.0), Vector3(0.70, 0.10, 7.04), laque); cyl(Vector3(x + 0.52, 0.20, 3.0), 0.022, 7.0, ch, Basis(Vector3.RIGHT, PI / 2)); for i in 6: b(Vector3(x + 0.44, 0.20, -0.2 + i * 1.28), Vector3(0.16, 0.03, 0.03), ch)
	for z in [-0.52, 6.52]: b(Vector3(x, 0.55, z), Vector3(0.72, 1.06, 0.08), noyer)
	var mi := mat("", Color(0.62, 0.60, 0.64), 1, 0.03, 1.0); b(Vector3(-W / 2 + 0.23, 2.15, 3.0), Vector3(0.04, 2.3, 6.7), mi); for z in [0.7, 3.0, 5.3]: b(Vector3(-W / 2 + 0.26, 2.15, z), Vector3(0.02, 2.2, 2.2), lum(C[1].lerp(Color(1.0, 0.62, 0.30), 0.5) * 0.36, 0.7)); b(Vector3(-W / 2 + 0.42, 0.50, 3.0), Vector3(0.50, 1.0, 6.9), noyer, true); b(Vector3(-W / 2 + 0.42, 1.02, 3.0), Vector3(0.54, 0.05, 7.0), mn)
	for y in 3: var yy := 1.045 if y == 0 else 1.10 + y * 0.56; _bouteilles(Vector3(-W / 2 + 0.44, yy + 0.015, -0.16), Vector3(0, 0, 0.158), 41); if y: b(Vector3(-W / 2 + 0.42, yy, 3.0), Vector3(0.30, 0.03, 6.6), mat("", Color(0.75, 0.85, 0.90), 1, 0.05, 0.1)); b(Vector3(-W / 2 + 0.58, yy, 3.0), Vector3(0.012, 0.035, 6.6), ch); b(Vector3(-W / 2 + 0.27, yy + 0.03, 3.0), Vector3(0.02, 0.02, 6.6), c0)
	for z in [-0.45, 1.85, 4.15, 6.45]: b(Vector3(-W / 2 + 0.38, 2.15, z), Vector3(0.34, 2.36, 0.07), noyer); b(Vector3(-W / 2 + 0.56, 2.15, z), Vector3(0.02, 2.36, 0.09), ch)
	b(Vector3(-W / 2 + 0.42, 3.40, 3.0), Vector3(0.56, 0.16, 7.1), noyer); b(Vector3(-W / 2 + 0.70, 3.31, 3.0), Vector3(0.02, 0.03, 7.0), bl)
	for i in 6: _tabouret(Vector3(x + 1.02, 0, 0.2 + i * 1.12), -PI / 2, capi, ch)
	for i in 5: var z := 0.2 + i * 1.4; cyl(Vector3(x + 0.05, 3.7, z), 0.008, 2.6, noir); cyl(Vector3(x + 0.05, 2.38, z), 0.13, 0.22, ch, Basis.IDENTITY, 0.04); cyl(Vector3(x + 0.05, 2.27, z), 0.09, 0.03, bl); _verres(Vector3(x + 0.12, 1.14, z + 0.4), i)
	_seau(Vector3(x - 0.1, 1.14, 5.9), ch); b(Vector3(x - 0.16, 1.30, 0.55), Vector3(0.04, 0.30, 0.42), noir); b(Vector3(x - 0.185, 1.30, 0.55), Vector3(0.012, 0.25, 0.37), lum(Color(0.35, 0.55, 0.85), 0.9)); b(Vector3(x - 0.16, 1.17, 0.55), Vector3(0.24, 0.05, 0.30), noir)
	# le coin de Sandro : un bureau, le coffre
	b(Vector3(6.6, 0.42, 11.0), Vector3(1.9, 0.8, 0.8), noyer, true); b(Vector3(6.6, 0.84, 11.0), Vector3(2.0, 0.05, 0.9), mn); b(Vector3(6.6, 0.06, 10.59), Vector3(1.8, 0.04, 0.02), c0); b(Vector3(6.6, 0.42, 10.585), Vector3(1.6, 0.56, 0.03), capn); b(Vector3(7.1, 0.88, 11.0), Vector3(0.21, 0.02, 0.297), mat("", Color(0.92, 0.90, 0.84), 1, 0.9), false, 0.2); pose("desk_lamp_arm_01", Vector3(5.9, 0.865, 11.15), 2.4, 1.0, false); _objet("mid_century_lounge_chair", Vector3(6.6, 0, 12.6), PI, Color(0.75, 0.62, 0.62)); Materiel.semer(self, "billets_pile", [Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 0.8), Vector3(6.6, 0.865, 11.1))])
	b(Vector3(9.2, 0.55, 13.0), Vector3(0.9, 1.1, 0.9), mat("blinde", Color(0.42, 0.43, 0.46), 1, 0.35, 0.7), true); b(Vector3(9.2, 0.57, 12.54), Vector3(0.78, 0.94, 0.04), mat("", Color(0.16, 0.17, 0.19), 1, 0.3, 0.7)); cyl(Vector3(9.2, 0.66, 12.51), 0.12, 0.03, ch, Basis(Vector3.RIGHT, PI / 2)); for i in 3: cyl(Vector3(9.2, 0.66, 12.485), 0.012, 0.30, ch, Basis(Vector3.BACK, i * PI / 3))
	# les équipements achetés
	if Nuits.en_plus(0): for i in 26: b(Vector3(W / 2 - 0.30, 2.3, 6.0 + i * 0.13), Vector3(0.05, 4.3, 0.09), lum(C[1].lerp(Color(0.3, 0.7, 1.0), 0.5), 0.35 + 0.9 * absf(sin(i * 1.9)))); if i == 0: b(Vector3(W / 2 - 0.5, 0.15, 7.6), Vector3(0.7, 0.3, 3.6), laque, true)
	if Nuits.en_plus(1): b(Vector3(-7.0, 0.5, -6.4), Vector3(2.6, 1.0, 0.8), capn, true); b(Vector3(-7.0, 1.02, -6.4), Vector3(2.7, 0.05, 0.86), mn); _platines(Vector3(-7.0, 1.05, -6.4))
	if Nuits.en_plus(3): for q in [Vector3(-8.9, 0, -3.0), Vector3(-8.9, 0, 8.6), Vector3(8.9, 0, -7.4), Vector3(3.4, 0, 12.9), Vector3(-3.4, 0, 12.9)]: cyl(q + Vector3(0, 0.15, 0), 0.30, 0.3, laque); cyl(q + Vector3(0, H - 0.15, 0), 0.30, 0.3, laque); _tube(q + Vector3(0, 0.3, 0), 0.20, H - 0.6, lum(C[0].lerp(C[1], 0.4), 0.55)); for i in 40: var a := i * 2.4; b(q + Vector3(cos(a) * 0.2, 0.4 + i * 0.105, sin(a) * 0.2), Vector3.ONE * (0.03 + 0.02 * (i % 3)), bl)
	_salons(capi, noyer, ch, velours, tap)
	if Nuits.a_moi("rubis"): for q in [["cocaine", 6.15, 10.95], ["herbe", 6.65, 11.05]]: Plateau.servir(self, q[0], Vector3(q[1], 0.866, q[2]), PI)   # chez nous : sur le bureau du fond
	semer_tout()
	sonde(Vector3(0, 2.4, 0), Vector3(W, H, L), env.ambient_light_color, 0.5)
## la place d'un client à une table : fauteuil et sens (il regarde la scène)
func _place(i: int, s: float) -> Array: var p: Vector3 = _tables()[i] + Vector3(s * 0.92, 0, 0.55); var d := Vector3(0, 0, -0.6) - p; return [p, atan2(d.x, d.z)]

const PRIVEE := [Vector3(-7.6, 0, 13.55), Vector3(-5.0, 0, 13.55)]
const CENTRES := [Vector3(-6, 0, 23), Vector3(6, 0, 23)]
const TITRES := ["Grenat", "Saphir"]
const TARIFS := [250.0, 400.0]
var salon_prive := -1
var invite: Dictionary = {}
var retour := Vector3.ZERO

func _salons(cuir: Material, bois: Material, metal: Material, velours: Material, tap: Material) -> void:
	for i in 2:
		var teinte := Color("fb4464") if i == 0 else Color("669aff")
		var neon := lum(teinte, 2.2)
		var entree: Vector3 = PRIVEE[i]
		var centre: Vector3 = CENTRES[i]
		for cote: float in [-1.0, 1.0]:
			b(centre + Vector3(cote * 3.3, 1.8, 0), Vector3(0.2, 3.6, 8.2), bois, true)
			b(centre + Vector3(0, 1.8, cote * 4), Vector3(6.6, 3.6, 0.2), bois, true)
			b(centre + Vector3(cote * 3.17, 1.45, 0), Vector3(0.10, 1.9, 7.8), cuir)
			b(centre + Vector3(cote * 3.15, 2.44, 0), Vector3(0.14, 0.06, 7.8), metal)
			b(centre + Vector3(cote * 3.10, 0.19, 0), Vector3(0.04, 0.04, 7.8), neon)
			b(centre + Vector3(cote * 3.14, 3.45, 0), Vector3(0.05, 0.04, 7.8), neon)
			_objet("m:chester", centre + Vector3(cote * 2.55, 0, 1.1), -cote * PI / 2, teinte.lerp(Color(0.25, 0.02, 0.06), 0.55) * 3.0, true, 1.08)
			_objet("m:coffee_table_round_01", centre + Vector3(cote * 1.55, 0, 2.0), 0.0, Color(0.34, 0.32, 0.36), false, 0.6)
			_verres(centre + Vector3(cote * 1.55, 0.30, 2.0), i)
			_drape(centre + Vector3(cote * 2.1, 1.8, -3.78), 2.1, 3.5, 0.0, velours)
			_applique(centre + Vector3(cote * 3.10, 3.0, 1.1), cote, metal, neon)
		_seau(centre + Vector3(1.55, 0.30, 2.0), metal)
		b(centre + Vector3.DOWN * 0.05, Vector3(6.6, 0.1, 8), tap, true)
		b(centre + Vector3.UP * 3.65, Vector3(6.6, 0.1, 8), noir)
		b(centre + Vector3(0, 1.8, -3.86), Vector3(2.4, 3.4, 0.05), mat("", Color(0.62, 0.60, 0.64), 1, 0.03, 1.0))
		var podium := centre + Vector3(0, 0, -1.35)
		cyl(podium + Vector3.UP * 0.14, 1.22, 0.26, cuir)
		cyl(podium + Vector3.UP * 0.285, 1.27, 0.035, mat("", Color(0.035, 0.035, 0.045), 1, 0.05, 0.25))
		mur(podium + Vector3.UP * 0.15, Vector3(2.36, 0.3, 2.36))
		_anneau(podium + Vector3.UP * 0.285, 1.28, 0.02, metal)
		_anneau(podium + Vector3.UP * 0.04, 1.24, 0.03, neon)
		_barre(podium + Vector3(0.84, 0.3, -0.5), 3.3, mat("", Color(0.86, 0.87, 0.90), 1, 0.08, 1.0))
		lampe(centre + Vector3(0, 2.85, 0.5), Color(1,0.83,0.72), 2.6, 5.0)
		lampe(centre + Vector3(0, 2.2, -3), teinte, 3.5, 4.0)
		texte(centre + Vector3(0, 2.9, -3.80), 0, TITRES[i], 0.55, teinte)
		for p0: Vector3 in [entree, centre + Vector3(0, 0, 3.68)]:
			b(p0 + Vector3(0, 1.14, 0.11), Vector3(1.48, 2.28, 0.1), cuir)
			b(p0 + Vector3(0.53, 1.05, 0.02), Vector3(0.04, 0.38, 0.08), metal)
			b(p0 + Vector3(0, 2.32, 0), Vector3(1.54, 0.04, 0.06), neon)
			texte(p0 + Vector3(0, 2.62, 0), PI, TITRES[i] if p0 == entree else "Retour", 0.27, Color.WHITE)

func disponible() -> Dictionary:
	for e in equipe.values():
		if e.role == "danse" and e.libre:
			return e
	return {}

func deplacer_artiste(e: Dictionary, p: Vector3, angle: float) -> void:
	e.p = p
	e.r = angle
	e.n.position = p
	e.n.rotation.y = angle

func _tables() -> Array: return [Vector3(-4.0, 0, -2.4), Vector3(4.0, 0, -2.4), Vector3(-4.2, 0, 1.6), Vector3(4.2, 0, 1.6), Vector3(-2.6, 0, 5.2), Vector3(2.6, 0, 5.2)]

func _lumieres() -> void:
	if k == "hotel":
		var c := Color(1.0, 0.86, 0.68); for q in [[Vector3(0, 2.7, 12.4), 3.2, 8.0], [Vector3(-5.0, 2.7, 8.2), 4.0, 8.0], [Vector3(5.0, 2.7, 8.6), 4.0, 8.5], [Vector3(0, 2.7, 5.0), 3.0, 7.5], [Vector3(0, 2.7, -1.4), 2.6, 6.5], [Vector3(0, 2.7, -6.4), 2.6, 6.5], [Vector3(0, 2.7, -11.6), 2.6, 6.5]]: lampe(q[0], c, q[1], q[2]).light_specular = 0.2
		return
	for i in 6:
		var l := SpotLight3D.new(); l.light_energy = 12.0; l.spot_range = 13; l.spot_angle = 14; l.position = Vector3(-4.5 + (i % 3) * 4.5, H - 0.6, -6.4 if i < 3 else 1.6); add_child(l); rayons.append(l); var fa := MeshInstance3D.new(); var co := CylinderMesh.new(); co.top_radius = 0.05; co.bottom_radius = 1.4; co.height = 6.0; co.radial_segments = 20; co.rings = 1; co.cap_top = false; co.cap_bottom = false; fa.mesh = co; var am := ShaderMaterial.new(); am.shader = _faisceau(); fa.material_override = am; fa.rotation.x = PI / 2; fa.position.z = -3.0; l.add_child(fa)
	piste = lampe(Vector3(0, 3.6, -4.0), C[0], 4.0, 11.0); piste.light_specular = 0.2
	if Nuits.en_plus(2):   # les lasers, en éventail depuis le fond
		var ml := [_add(C[0].lightened(0.15), 0.5), _add(C[1].lightened(0.15), 0.5)]; for i in 12: var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.014, 0.014, 26.0); bm.material = ml[i % 2]; m.mesh = bm; var pv := Node3D.new(); pv.position = Vector3(-5.2 if i < 6 else 5.2, 4.2, -L / 2 + 0.9); m.position.z = 13.0; pv.add_child(m); add_child(pv); lasers.append(pv)
	var cl := Color(1.0, 0.78, 0.60)
	for q in [[Vector3(0, 3.4, 1.4), 3.2, 8.0], [Vector3(0, 3.6, -9.0), 3.4, 8.0], [pts.bar + Vector3(-0.2, 2.6, 0), 3.0, 8.0], [Vector3(W / 2 - 2.6, 2.7, -1.0), 2.6, 8.0], [Vector3(0, 3.0, 10.6), 2.6, 9.0], [Vector3(6.6, 2.6, 11.0), 2.0, 5.0]]: lampe(q[0], cl, q[1], q[2]).light_specular = 0.12

# ───── les gens
func _ready() -> void:
	Danse.preparer(self); var ouvert := Nuits.ouvert(k); _personne(Nuits.L[k].gmod, Vector3(-7.0, 0, 9.6) if k == "hotel" else Vector3(6.6, 0, 11.9), PI / 2 if k == "hotel" else PI, "gerant", "")
	if ouvert:
		if k == "hotel":
			_personne("Security_Male_01", Vector3(1.9, 0, 13.6), PI, "videur", ""); _personne("Male_Adult_08", Vector3(5.4, 0, 14.0), PI, "barman", ""); for q in [[Vector3(4.1, 0, 12.25), 0.3, "bar", "verre"], [Vector3(W / 2 - 0.80, 0, 6.8), -PI / 2, "vip", "canape"]]: _personne(["Business_Male_06", "Business_Male_07", "Business_Male_02"][_qui % 3], q[0], q[1], q[2], q[3]); _qui += 1
		else:
			_personne("Security_Male_01", Vector3(1.9, 0, 12.4), PI, "videur", ""); _personne("Male_Adult_08", Vector3(-W / 2 + 0.95, 0, 2.0), PI / 2, "barman", ""); _personne("Female_Adult_02", Vector3(-W / 2 + 0.95, 0, 4.6), PI / 2, "barman", "")
			var T := _tables(); var n := mini(T.size(), 2 + 2 * Nuits.ce_soir(k).size()); for i in n: for s in ([-1.0, 1.0] if i % 2 == 0 else [1.0]): var f := _place(i, s); _personne(GENS[(i * 3 + int(s > 0) * 5) % GENS.size()], f[0], f[1], "table", ["canape", "canape2"][(i + int(s > 0)) % 2])
			for z in [-4.6, 2.2]: _personne(CHIC[1 + int(z > 0) * 2], Vector3(W / 2 - 0.80, 0.12, z + 0.45), -PI / 2, "vip", "canape")
			_personne("Business_Male_06", pts.bar + Vector3(0, 0, 1.0), -PI / 2, "bar", "verre")
			if Nuits.en_plus(1): _personne("Male_Adult_20", Vector3(-7.0, 0, -7.5), 0.0, "dj", "")
	montrer()
## ceux qui travaillent ce soir : dans le salon ou en rendez-vous, ou bien sur scène
const SALON := [[Vector3(4.0, 0, 3.55), 0.0, "canape"], [Vector3(-4.2, 0, 3.55), 0.0, "canape2"], [Vector3(2.4, 0, 7.6), 2.2, "tranquille"], [Vector3(5.2, 0, 3.55), 0.0, "canape2"], [Vector3(6.7, 0, 12.25), 0.2, "verre"], [Vector3(-2.6, 0, 7.0), 1.0, "tranquille"], [Vector3(-5.0, 0, 3.55), 0.0, "canape"], [Vector3(W0, 0, 5.4), -1.5707, "canape2"]]
const W0 := 8.2
const NUANCES := ["da244d", "13a699", "af6aff", "ed9039", "2e73ce", "edbad8", "7ec75d", "dad5ed"]

func _artiste(mod: String, rang: int) -> String:
	if not "Female" in mod: return "Meshy_Male_Danseur"
	var choix := ["Meshy_Female_Diva", "Meshy_Female_Etoile", "Meshy_Female_Cabaret", "Meshy_Female_Etoile", "Meshy_Female_Diva", "RubisBeach", "Rubis2", "Rubis7"]
	var place := 6
	for extra in ["RubisJeny", "RubisEster", "RubisCity", "RubisBlack"]:
		if ResourceLoader.exists("res://assets/persos/%s.glb" % extra):
			choix.insert(place, extra)
			place += 1
	if not _invites_meshy.is_empty():
		var mixte: Array = []
		for i in maxi(choix.size(), _invites_meshy.size()):
			if i < _invites_meshy.size(): mixte.append(_invites_meshy[i])
			if i < choix.size(): mixte.append(choix[i])
		return mixte[rang % mixte.size()]
	return choix[rang % choix.size()]

func _costume(n: Node3D, mod: String, i: int) -> void:
	if mod.begins_with("Meshy_Female") and i >= 3: Tenues.teindre(n, mod, Allure.ecrire([[14, 7, 12, 4][i % 4] % Allure.TISSUS.size(), [14, 7, 12, 4][i % 4] % Allure.TISSUS.size(), 0, 1 + (i * 3) % (Allure.CHEVEUX.size() - 1), 5, 5])); return      # la même coupe, une autre couleur et d’autres cheveux
	if mod not in ["RubisBeach", "Rubis2", "Rubis7", "RubisJeny"]: return
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for q in m.mesh.get_surface_count():
			var a := m.get_active_material(q) as BaseMaterial3D
			if not a or not a.albedo_texture: continue
			if mod == "RubisJeny" and not a.resource_name in ["Extract1", "Extract7"]: continue
			if mod in ["Rubis2", "Rubis7"] and a.resource_name != "Rubis": continue
			var x := ShaderMaterial.new()
			x.shader = preload("res://assets/rubis.gdshader")
			x.set_shader_parameter("tissu", a.albedo_texture)
			x.set_shader_parameter("teinte", Color(NUANCES[i % NUANCES.size()]))
			x.set_shader_parameter("coupe", ["RubisBeach", "Rubis2", "Rubis7", "RubisJeny"].find(mod))
			m.set_surface_override_material(q, x)

func montrer() -> void:
	var G := Nuits.gens(k); var T: Array = Nuits.ce_soir(k) if Nuits.ouvert(k) else []; var A = Nuits.N(k).affaire; var v := [T.duplicate(), A.id if A != null else ""]; if v == _vu: return
	invite = {}
	_vu = v; for id in equipe: foule.erase(equipe[id]); equipe[id].n.queue_free()
	equipe.clear(); if client != null: foule.erase(client); client.n.queue_free(); client = null
	var rang := 0
	for i in T.size():
		var q: Dictionary = G[T[i]]
		if k == "hotel": var s: Array = SALON[i % 8]; _personne(q.mod, s[0], s[1], "salon", s[2])
		else:
			var modele := _artiste(q.mod, rang)
			_personne(modele, SCENE[i % 8], 0.0 if i != 0 else 0.4, "danse", ["hanches", "bras", "pas", "tranquille"][i % 4])
			_costume(foule[-1].n, modele, rang)
			if "Female" in modele or modele.begins_with("Rubis"): rang += 1
		var e: Dictionary = foule[-1]; e.id = T[i]; e.porte = i % 8; e.libre = true; e.t = g.randf_range(12.0, 50.0); equipe[T[i]] = e
		if k == "hotel" and A == null and i % 2 == 1: _absent(e, true)   # déjà en rendez-vous quand on arrive
	if A != null and equipe.has(A.id):
		var e: Dictionary = equipe[A.id]; var p: Vector3 = (PORTES[e.porte] * Vector3(0.45, 0, 1) + Vector3(0, 0, 0.9)) if k == "hotel" else Vector3(-2.9, 0, 3.6); _absent(e, false); _personne("Business_Male_07", p, PI if k == "hotel" else PI / 2, "client", ""); client = foule[-1]
		if k == "hotel": e.p = p + Vector3(0, 0, -1.5); e.r = 0.0; _geste(e, ""); e.role = "gene"
		else: e.p = p + Vector3(1.0, 0, 0.9); e.r = -2.3; _geste(e, ""); e.role = "gene"
		e.n.position = e.p; e.n.rotation.y = e.r
	_lampes()
func _absent(e: Dictionary, o0: bool) -> void: e.libre = not o0; e.n.visible = not o0; e.t = g.randf_range(25.0, 70.0)
func _lampes() -> void:
	for i in lampes.size(): var pris := equipe.values().any(func(e): return e.porte == i and not e.libre); lampes[i].emission = Color(1.0, 0.12, 0.16) if pris else Color(0.30, 1.0, 0.55); lampes[i].emission_energy_multiplier = 3.0 if pris else 1.4
func _process(dt: float) -> void:
	if k == "rubis":
		super._process(dt)
		if salon_prive < 0: montrer()
		return
	t += dt; temps += dt * bpm / 60.0; montrer()
	for e in foule: _vivre(e, dt)
	for id in equipe:   # un client arrive : elle ou il se lève, prend le couloir, la porte se ferme, la lampe passe au rouge
		var e: Dictionary = equipe[id]; if e.role == "gene": continue
		if e.has("va"):
			if _marcher(e, e.va[0], 1.3, dt):
				e.va.pop_front(); if e.va.is_empty():
					e.erase("va"); if e.but == "chambre": _absent(e, true)
					else: var s: Array = SALON[e.porte]; e.p = s[0]; e.r = s[1]; e.n.position = e.p; e.n.rotation.y = e.r; _geste(e, s[2]); e.t = g.randf_range(20.0, 60.0)
					_lampes()
		elif e.t <= 0:
			var d: Vector3 = PORTES[e.porte]; var a := Vector3(signf(d.x) * 0.7, 0, d.z); if e.libre: e.but = "chambre"; e.va = [Vector3(e.p.x * 0.6, 0, 6.6), Vector3(0, 0, 4.2), Vector3(0, 0, 2.0), a, a + Vector3(signf(d.x) * 0.45, 0, 0)]
			else: e.but = "salon"; e.libre = true; e.p = a; e.n.position = a; e.n.visible = true; var s: Vector3 = SALON[e.porte][0]; e.va = [Vector3(0, 0, d.z + 0.3), Vector3(0, 0, 2.0), Vector3(0, 0, 4.2), Vector3(s.x * 0.6, 0, 6.6), Vector3(s.x, 0, s.z + (1.0 if s.z < 6 else 0.0))]; _lampes()
