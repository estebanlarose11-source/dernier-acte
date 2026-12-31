class_name Fabrique extends Piece
## L'intérieur de l'usine : au sud la porte et le bureau, à l'ouest les bacs sous leurs lampes, à l'est la table de cocaïne puis la machine à cachets, au nord la réserve.
## Ce qui bouge (plants, lots, employés, stock) est refait par montrer(). Les petits meubles du studio viennent d'ici aussi (Fabrique.labo).
const W := 21.0; const L := 25.0; const H := 5.4
var pts := {"entree": Vector3(0.6, 0, L / 2 - 2.2), "sortie": Vector3(0.6, 0, L / 2 - 0.7), "bureau": Vector3(-6.6, 0, 9.0), "herbe": Vector3(-3.1, 0, -1.5), "cocaine": Vector3(3.5, 0, -5.0), "ecstasy": Vector3(3.5, 0, 4.4), "reserve": Vector3(0.0, 0, -9.7)}
var vivants := Node3D.new()
var gens := {}                 # id -> {n: Perso, p, r, an}
var _tambour: MeshInstance3D
var _pistons: Array = []
var _signe := []
var _t := 0.0
var _im := 0
static func _gris() -> Material: return mat("", Color(0.40, 0.43, 0.46), 1, 0.5, 0.4)
static func _inox() -> Material: return mat("", Color(0.76, 0.78, 0.80), 1, 0.24, 0.92)
static func _noir() -> Material: return mat("", Color(0.05, 0.05, 0.055), 1, 0.55)
static func _blanc() -> Material: return mat("", Color(0.90, 0.91, 0.92), 1, 0.35)

func _init(X: Dictionary) -> void:
	super._init(); Maison.charger(); Dehors.charger(); o = Vector3(0, -1000, 0); position = o; g.seed = 77; env.ambient_light_energy = 0.95; env.ambient_light_color = Color(0.86, 0.90, 0.96)
	add_child(vivants); _halle(); _serre(); _cocaine(int(X.cocaine)); _cachets(int(X.ecstasy)); _bureau(); _reserve(); finir(); montrer(X)
func _halle() -> void:
	var fe := _gris(); var mu := mat("brique", Color(1.0, 0.95, 0.90), 0.42); b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), mat("beton_sol", Color(1.0, 1.0, 1.0), 0.28, 0.42)); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), mat("rideau_fer", Color(0.50, 0.52, 0.54), 0.5, 0.7))
	for q in [[Vector2(-W / 2, -L / 2), Vector2(-W / 2, L / 2)], [Vector2(W / 2, -L / 2), Vector2(W / 2, L / 2)], [Vector2(-W / 2, L / 2), Vector2(W / 2, L / 2)], [Vector2(-W / 2, -L / 2), Vector2(W / 2, -L / 2)]]: cloison(q[0], q[1], 0, H, mu)
	var so := mat("", Color(0.13, 0.22, 0.24), 1, 0.6); for x in [-1.0, 1.0]: b(Vector3(x * (W / 2 - 0.075), 0.6, 0), Vector3(0.03, 1.2, L), so)
	for z in [-1.0, 1.0]: b(Vector3(0, 0.6, z * (L / 2 - 0.075)), Vector3(W, 1.2, 0.03), so)
	for i in 5:   # charpente
		var z := -L / 2 + 1.5 + i * (L - 3.0) / 4.0
		for x in [-1.0, 1.0]: b(Vector3(x * (W / 2 - 0.2), H / 2, z), Vector3(0.2, H, 0.2), fe)
		for y in [4.5, 5.1]: b(Vector3(0, y, z), Vector3(W - 0.3, 0.1, 0.12), fe)
		for k in 14: b(Vector3(-W / 2 + 0.5 + k * (W - 1.0) / 13.0, 4.8, z), Vector3(0.05, 0.6, 0.06), fe)
	for x in [-6.8, 0.6, 7.0]: cyl(Vector3(x, 4.2, 0), 0.22, L - 0.6, _inox(), Basis(Vector3.RIGHT, PI / 2))   # gaines d'air
	for z in [-8.0, 0.0, 8.0]: for x in [-6.8, 7.0]: b(Vector3(x, 3.95, z), Vector3(0.6, 0.12, 0.6), _noir())
	for i in 4: var z := -9.0 + i * 6.0; b(Vector3(0.6, 3.75, z), Vector3(0.24, 0.06, 2.4), lum(Color(1.0, 0.97, 0.90), 3.4)); b(Vector3(0.6, 3.80, z), Vector3(0.36, 0.05, 2.6), fe); lampe(Vector3(0.6, 3.4, z), Color(1.0, 0.95, 0.86), 2.6, 9.0, i == 1)
	for x in [-1.05, 2.25]: b(Vector3(x, 0.004, -0.6), Vector3(0.09, 0.006, L - 5.0), mat("", Color(0.86, 0.66, 0.12), 1, 0.9))
	b(Vector3(0.6, 1.1, L / 2 - 0.09), Vector3(1.1, 2.2, 0.07), mat("blinde", Color(0.42, 0.44, 0.47), 0.8, 0.4, 0.7)); for s in [-0.6, 0.6]: b(Vector3(0.6 + s, 1.12, L / 2 - 0.10), Vector3(0.09, 2.24, 0.1), mat("danger", Color.WHITE, 1.2) if ResourceLoader.exists("res://assets/tex/danger.webp") else fe)
	b(Vector3(0.6, 2.42, L / 2 - 0.1), Vector3(0.7, 0.22, 0.06), lum(Color(0.25, 0.9, 0.45), 1.6)); texte(Vector3(0.6, 2.42, L / 2 - 0.14), PI, "SORTIE", 0.13, Color(0.02, 0.12, 0.05))
	b(Vector3(5.6, 1.8, L / 2 - 0.09), Vector3(3.8, 3.6, 0.06), mat("rideau_fer", Color(0.72, 0.73, 0.74), 0.8, 0.5, 0.3))
	for i in 4: pose("m:wooden_crate_0%d" % (1 + i % 2), Vector3(8.9, 0.0 if i < 3 else Maison.mesh("wooden_crate_01").get_aabb().size.y * 1.2, 10.9 - (i % 3) * 1.05), 0.1 + i * 0.3, 1.2, i < 3)
	_passage(); pose("hand_truck", Vector3(2.85, 0, 10.9), 0.5); for i in 4: pose("cardboard_box_01", Vector3(7.36 + (i % 2) * 0.60, 0.392 * (i / 2), 11.36), (i % 2) * 0.16 - (i / 2) * 0.08, 1.15, i < 2)

## le long de l'allée : palettes chargées, fûts, extincteurs, chasse-roues, vestiaires, affiches
func _palette(p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var bo := mat("bois", Color(0.92, 0.78, 0.58), 0.8, 0.95); for k in 3: b(p + B * Vector3(0, 0.06, -0.44 + k * 0.44), Vector3(1.2, 0.10, 0.09), bo, false, r)
	for k in 7: b(p + B * Vector3(-0.54 + k * 0.18, 0.122, 0), Vector3(0.12, 0.022, 1.0), bo, false, r)
func _passage() -> void:
	var ja := mat("peinture_usee", Color(1.0, 0.74, 0.10), 1.0); var ro := mat("", Color(0.70, 0.04, 0.03), 1, 0.3)
	for q in [[Vector3(3.55, 0, 0.95), 0.04], [Vector3(3.55, 0, 8.1), -0.05], [Vector3(5.05, 0, 8.15), 0.03]]:
		var p: Vector3 = q[0]; var B := Basis(Vector3.UP, q[1]); _palette(p, q[1]); mur(p + Vector3(0, 0.55, 0), Vector3(1.2, 1.1, 1.0), q[1])
		if p.x > 4.5: for k in 4: pose("m:Barrel_01", p + B * Vector3(-0.29 + 0.58 * (k % 2), 0.133, -0.24 + 0.50 * (k / 2)), k * 1.3, 0.86, false)
		else:
			for y in 3: for k in 6: if y < 2 or k in [0, 1, 4]: pose("cardboard_box_01", p + B * Vector3(-0.39 + 0.39 * (k % 3), 0.133 + y * 0.335, -0.25 + 0.51 * (k / 3)), q[1] + (PI if (k + y) % 2 else 0.0), 0.97, false)
	for z in [-10.4, -0.2, 8.9]:   # chasse-roues et poteaux peints
		for x in [-1.75, 2.75]: if x > 0 or z < 5: cyl(Vector3(x, 0.45, z), 0.055, 0.90, ja); cyl(Vector3(x, 0.72, z), 0.057, 0.12, _noir()); cyl(Vector3(x, 0.02, z), 0.11, 0.03, _noir()); mur(Vector3(x, 0.45, z), Vector3(0.14, 0.9, 0.14))
	for p in [Vector3(-1.6, 0, 11.9), Vector3(W / 2 - 0.45, 0, 7.4)]: pose("m:korean_fire_extinguisher_01", p, 0.4, 1.0, false); b(p + Vector3(0, 1.75, 0.0) + (Vector3(0, 0, 0.40) if p.z > 11 else Vector3(0.27, 0, 0)), Vector3(0.28, 0.28, 0.03) if p.z > 11 else Vector3(0.03, 0.28, 0.28), ro)
	pose("m:casier", Vector3(-4.0, 0, L / 2 - 0.38), PI, 1.0); pose("m:power_box_01", Vector3(3.15, 1.35, L / 2 - 0.30), PI, 1.2, false); for k in 3: cyl(Vector3(3.05 + k * 0.09, 3.2, L / 2 - 0.16), 0.022, 3.0, _gris())
	pose("m:tool_cart" if Materiel.a("tool_cart") else "tool_cart", Vector3(4.1, 0, 10.7), -0.5); pose("ladder_sectioned_01", Vector3(W / 2 - 0.35, 0, 9.3), -PI / 2, 1.0, false)

# ───── à l'ouest : les bacs, derrière une bâche, sous des lampes roses
func place_bac(i: int) -> Vector3: return Vector3(-9.35 + (i % 4) * 1.62, 0, -8.6 + (i / 4) * 2.55)
func _serre() -> void:
	var fe := _inox(); var ba := StandardMaterial3D.new(); ba.albedo_color = Color(0.90, 0.88, 0.96, 0.16); ba.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ba.roughness = 0.2; ba.cull_mode = BaseMaterial3D.CULL_DISABLED; var x := -2.45
	for z in [-9.9, -6.6, -3.3, 0.2, 3.4]: b(Vector3(x, 1.6, z), Vector3(0.07, 3.2, 0.07), fe)
	for y in [0.05, 3.2]: b(Vector3(x, y, -3.25), Vector3(0.07, 0.07, 13.3), fe)
	for q in [[-8.25, 3.3], [-4.95, 3.3], [1.8, 3.2]]: b(Vector3(x, 1.62, q[0]), Vector3(0.012, 3.1, q[1]), ba); mur(Vector3(x, 1.6, q[0]), Vector3(0.12, 3.2, q[1]))
	for z in [-9.9, 3.4]: b(Vector3(-6.45, 1.62, z), Vector3(8.0, 3.1, 0.012), ba); mur(Vector3(-6.45, 1.6, z), Vector3(8.0, 3.2, 0.12)); for y in [0.05, 3.2]: b(Vector3(-6.45, y, z), Vector3(8.0, 0.07, 0.07), fe)
	for i in 7: b(Vector3(x + 0.03 * (i % 2), 1.45, -3.05 + i * 0.48), Vector3(0.01, 2.8, 0.40), ba)   # rideau à lanières
	for i in 5:
		var z := -8.6 + i * 2.55; b(Vector3(-6.92, 2.72, z), Vector3(6.3, 0.05, 0.30), _noir()); for k in 4: b(Vector3(-9.35 + k * 1.62, 2.685, z), Vector3(1.2, 0.015, 0.20), lum(Color(1.0, 0.42, 0.86), 5.0))
		for s in [-9.6, -4.3]: cyl(Vector3(s, 3.35, z), 0.008, 1.2, _noir())
		if i % 2 == 0: for s in [-8.4, -5.0]: lampe(Vector3(s, 2.2, z), Color(1.0, 0.46, 0.84), 2.4, 4.8)
		b(Vector3(-6.92, 0.30, z), Vector3(6.5, 0.05, 1.0), fe); mur(Vector3(-6.92, 0.5, z), Vector3(6.5, 1.0, 1.05)); for s in [-10.0, -7.0, -3.85]: b(Vector3(s, 0.15, z), Vector3(0.05, 0.3, 0.9), fe)
		cyl(Vector3(-6.92, 0.37, z - 0.46), 0.022, 6.4, mat("", Color(0.05, 0.16, 0.36), 1, 0.4), Basis(Vector3.BACK, PI / 2))   # l'eau
	pose("m:Barrel_01", Vector3(-3.2, 0, -9.0), 0.7, 1.25)
	for i in 3: cyl(Vector3(-10.37, 2.2, -7.3 + i * 5.0), 0.30, 0.12, _noir(), Basis(Vector3.BACK, PI / 2)); cyl(Vector3(-10.29, 2.2, -7.3 + i * 5.0), 0.26, 0.05, _inox(), Basis(Vector3.BACK, PI / 2))
	texte(Vector3(-2.38, 3.42, -1.6), PI / 2, "CULTURE", 0.30, Color(0.95, 0.80, 0.92))

# ───── à l'est, au fond : la table de cocaïne
func _vide(c: Vector3, t: String) -> void:   # pas encore installé : palettes, bâche, ruban
	for i in 3: b(c + Vector3(0, 0.07, -1.5 + i * 1.5), Vector3(1.2, 0.12, 1.2), mat("bois", Color(0.74, 0.62, 0.46), 0.9), true)
	b(c + Vector3(0, 0.62, 0), Vector3(1.5, 1.0, 3.6), mat("", Color(0.16, 0.30, 0.46), 1, 0.7), true); for z in [-1.0, 0.2, 1.1]: b(c + Vector3(0, 0.63, z), Vector3(1.53, 1.03, 0.05), mat("", Color(0.75, 0.72, 0.62), 1, 0.8))
	b(c + Vector3(-1.4, 1.5, 0), Vector3(0.03, 0.55, 1.7), _blanc()); texte(c + Vector3(-1.43, 1.60, 0), -PI / 2, t, 0.17, Color(0.1, 0.1, 0.12)); texte(c + Vector3(-1.43, 1.38, 0), -PI / 2, "À INSTALLER", 0.12, Color(0.7, 0.1, 0.08)); cyl(c + Vector3(-1.4, 0.62, 0), 0.03, 1.24, _gris())
func _cocaine(n: int) -> void:
	var c := Vector3(7.0, 0, -5.0)
	for z in [-9.4, -0.2]: cloison(Vector2(4.6, z), Vector2(W / 2, z), 0, 2.4, mat("carrelage", Color(0.92, 0.94, 0.95), 0.5, 0.3), [])
	b(Vector3(7.55, 0.004, -4.8), Vector3(5.8, 0.008, 9.1), mat("carrelage", Color(0.86, 0.90, 0.92), 0.6, 0.25)); texte(Vector3(4.66, 2.62, -4.8), -PI / 2, "LABO", 0.30, Color(0.80, 0.92, 1.0))
	if n < 1: _vide(c, "TABLE DE COUPE"); return
	table_coke(self, c, 5.6, n); if n >= 1: Plateau.servir(self, "cocaine", c + Vector3(-0.2, 0.905, 2.45), PI / 2)
	var fe := _inox()
	b(Vector3(9.9, 1.0, -7.4), Vector3(0.9, 2.0, 1.8), fe, true); b(Vector3(9.44, 1.3, -7.4), Vector3(0.02, 0.8, 1.4), lum(Color(1.0, 0.55, 0.22), 1.4)); texte(Vector3(9.42, 1.86, -7.4), -PI / 2, "SÉCHOIR", 0.12, Color(0.1, 0.1, 0.1))   # l'armoire de séchage
	for i in 1 + n: pose("m:" + ["Barrel_01", "barrel_03"][i % 2], Vector3(9.95, 0, -5.6 + i * 0.75), i * 1.3)
	if n >= 2:   # la presse
		var ro := mat("peinture_usee", Color(0.66, 0.13, 0.09), 1.2); var g := Vector3(9.8, 0, -1.6); mur(g + Vector3(0, 1, 0), Vector3(0.9, 2.0, 1.3))
		for z in [-0.52, 0.52]:
			b(g + Vector3(0, 1.05, z), Vector3(0.22, 2.1, 0.09), ro); b(g + Vector3(0, 0.05, z), Vector3(0.95, 0.10, 0.14), ro); for x in [-1.0, 1.0]: cyl(g + Vector3(x * 0.25, 0.28, z), 0.022, 0.58, ro, Basis(Vector3.BACK, x * 0.72))
			for y in 5: cyl(g + Vector3(-0.115, 0.45 + y * 0.17, z), 0.022, 0.012, _noir(), Basis(Vector3.BACK, PI / 2))
		for x in [-0.10, 0.10]: b(g + Vector3(x, 1.98, 0), Vector3(0.05, 0.20, 1.12), ro); b(g + Vector3(x, 0.78, 0), Vector3(0.05, 0.16, 1.12), ro)
		b(g + Vector3(0, 0.88, 0), Vector3(0.52, 0.04, 0.70), fe); cyl(g + Vector3(0, 1.72, 0), 0.085, 0.42, _noir()); cyl(g + Vector3(0, 1.42, 0), 0.045, 0.36, fe); b(g + Vector3(0, 1.23, 0), Vector3(0.36, 0.05, 0.46), fe)
		Materiel.poser(self, "coke_pain", g + Vector3(0, 0.90, 0.12), PI / 2, 1.0, 1); Materiel.poser(self, "coke_pain", g + Vector3(0, 0.90, -0.12), PI / 2, 1.0, 1)
		b(g + Vector3(-0.16, 1.55, 0.52), Vector3(0.10, 0.26, 0.16), _noir()); cyl(g + Vector3(-0.22, 1.60, 0.52), 0.055, 0.02, _blanc(), Basis(Vector3.BACK, PI / 2)); cyl(g + Vector3(-0.38, 1.38, 0.62), 0.014, 0.50, fe, Basis(Vector3.BACK, 0.9))
	for z in [-7.0, -3.0]: lampe(Vector3(6.6, 2.5, z), Color(0.88, 0.95, 1.0), 2.2, 6.0)
## une table inox avec balances, plateaux et lampes (au studio aussi, en petit)
static func table_coke(M: Piece, c: Vector3, l: float, n: int, haut := 0.90) -> void:
	var fe := _inox(); M.b(c + Vector3(0, haut - 0.02, 0), Vector3(1.0, 0.05, l), fe, true); M.b(c + Vector3(0, 0.28, 0), Vector3(0.9, 0.03, l - 0.2), fe); for s in [-1.0, 1.0]: for q in [-0.43, 0.43]: M.cyl(c + Vector3(q, haut / 2, s * (l / 2 - 0.1)), 0.025, haut, fe)
	var k := maxi(1, int(l / 1.4))
	for i in k:
		var z := -l / 2 + (i + 0.5) * l / k; var p := c + Vector3(0, haut, z)
		M.b(p + Vector3(-0.22, 0.035, -0.3), Vector3(0.24, 0.07, 0.24), _noir()); M.b(p + Vector3(-0.22, 0.075, -0.3), Vector3(0.19, 0.01, 0.19), fe); M.b(p + Vector3(-0.342, 0.035, -0.3), Vector3(0.004, 0.03, 0.10), M.lum(Color(0.3, 1.0, 0.45), 3.0))
		M.b(p + Vector3(0.12, 0.02, 0.12), Vector3(0.50, 0.03, 0.62), _blanc()); _poudre(M, p + Vector3(0.12, 0.035, 0.12), Vector3(0.20, 0.10, 0.24), i); Materiel.poser(M, "coke_coupe" if i % 2 else "coke_pain", p + Vector3(0.34, 0.0, -0.36), 0.3 + i, 0.8, 1)
		if n >= 1: M.b(p + Vector3(0, 1.35, 0), Vector3(0.22, 0.05, 1.1), _noir()); M.b(p + Vector3(0, 1.32, 0), Vector3(0.15, 0.012, 1.0), M.lum(Color(0.92, 0.97, 1.0), 4.0))

# ───── à l'est, devant : la machine à cachets
func _cachets(n: int) -> void:
	var c := Vector3(7.2, 0, 4.4); texte(Vector3(4.5, 2.9, 4.4), -PI / 2, "CACHETS", 0.30, Color(1.0, 0.75, 0.90)); if n < 1: _vide(c, "MACHINE À CACHETS"); return
	var ve := mat("peinture_usee", Color(0.24, 0.46, 0.43), 1.2); var fe := _inox(); b(c + Vector3(0, 0.55, -0.9), Vector3(1.3, 1.1, 1.5), ve, true); b(c + Vector3(0, 1.45, -0.9), Vector3(1.0, 0.7, 1.1), fe); cyl(c + Vector3(0, 2.2, -0.9), 0.20, 0.8, fe, Basis.IDENTITY, 0.52); cyl(c + Vector3(0, 2.62, -0.9), 0.52, 0.04, fe)   # la trémie
	b(c + Vector3(-0.66, 0.85, -1.2), Vector3(0.03, 0.34, 0.5), _noir()); for i in 3: cyl(c + Vector3(-0.69, 0.92, -1.36 + i * 0.16), 0.03, 0.02, lum([Color(0.3, 1.0, 0.4), Color(1.0, 0.8, 0.2), Color(1.0, 0.2, 0.15)][i], 2.0), Basis(Vector3.BACK, PI / 2)); b(c + Vector3(-0.51, 1.45, -0.9), Vector3(0.02, 0.44, 0.7), lum(Color(0.55, 0.85, 0.95), 0.5))
	b(c + Vector3(0, 0.82, 1.2), Vector3(0.6, 0.06, 2.8), _noir(), true); for s in [-0.33, 0.33]: b(c + Vector3(s, 0.86, 1.2), Vector3(0.04, 0.12, 2.8), fe)
	for z in [0.2, 2.4]: for s in [-0.28, 0.28]: b(c + Vector3(s, 0.40, z), Vector3(0.05, 0.8, 0.05), fe)   # le tapis
	_pilules(self, c + Vector3(0, 0.851, 1.3), Vector2(0.27, 1.25), 700 + 500 * n, n)
	pose("m:plastic_crate_01", c + Vector3(0, 0, 2.98), PI / 2); pose("m:plastic_crate_01", c + Vector3(-0.75, 0, 3.1), 0.3); _pilules(self, c + Vector3(0, 0.12, 2.98), Vector2(0.16, 0.20), 420, 9)
	for z in [-1.28, -0.52]: b(c + Vector3(-0.655, 0.50, z), Vector3(0.012, 0.86, 0.68), ve); b(c + Vector3(-0.67, 0.50, z + (0.26 if z < -1 else -0.26)), Vector3(0.03, 0.18, 0.025), fe)   # les portes
	for z in [-1.62, -0.18]: for x in [-0.62, 0.62]: cyl(c + Vector3(x, 0.02, z), 0.05, 0.04, _noir())
	for z in 7: for x in [-0.505, 0.505]: cyl(c + Vector3(x, 1.76, -1.38 + z * 0.16), 0.014, 0.012, _noir(), Basis(Vector3.BACK, PI / 2))
	cyl(c + Vector3(0.62, 1.55, -0.5), 0.035, 0.9, fe); cyl(c + Vector3(0.62, 1.1, -0.35), 0.035, 0.34, fe, Basis(Vector3.RIGHT, PI / 2))
	_tambour = MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 0.42; d.bottom_radius = 0.42; d.height = 0.5; d.radial_segments = 8; _tambour.mesh = d; _tambour.material_override = fe; _tambour.position = c + Vector3(2.0, 1.3, 0.6); _tambour.rotation.z = PI / 2; add_child(_tambour); b(c + Vector3(2.0, 0.42, 0.6), Vector3(0.9, 0.84, 0.7), ve, true)
	for s in [-0.24, 0.24]: var q := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.05; y.bottom_radius = 0.05; y.height = 0.5; q.mesh = y; q.material_override = fe; q.position = c + Vector3(s, 1.95, -1.5); add_child(q); _pistons.append(q)
	if n >= 2: for i in n: b(c + Vector3(2.35, 0.5, -1.4 - i * 1.1), Vector3(0.8, 1.0, 0.9), ve, true); b(c + Vector3(2.35, 1.15, -1.4 - i * 1.1), Vector3(0.6, 0.3, 0.6), fe)
	lampe(c + Vector3(-0.6, 2.9, 0.4), Color(1.0, 0.86, 0.92), 2.4, 6.0)

# ───── devant à gauche : le bureau du chef et la table de pause
func _bureau() -> void:
	var p := Vector3(-6.6, 0, 10.4); b(Vector3(-6.3, 0.006, 8.6), Vector3(7.4, 0.012, 6.6), mat("parquet", Color(0.95, 0.84, 0.70), 0.5, 0.5)); pose("metal_office_desk", p, PI); pose("classic_laptop", p + Vector3(0.2, 0.77, 0), PI + 0.2, 1, false); pose("desk_lamp_arm_01", p + Vector3(-0.6, 0.77, 0.1), 2.6, 0.8, false)
	b(Vector3(-6.6, 2.1, L / 2 - 0.12), Vector3(2.6, 1.3, 0.04), mat("liege", Color.WHITE, 1.0)); texte(Vector3(-6.6, 2.62, L / 2 - 0.15), PI, "ÉQUIPE", 0.12, Color(0.15, 0.1, 0.06)); for i in 9: b(Vector3(-7.6 + (i % 5) * 0.48, 2.3 - 0.45 * (i / 5), L / 2 - 0.15), Vector3(0.2, 0.26, 0.005), mat("", [Color(0.95, 0.94, 0.88), Color(0.95, 0.88, 0.55), Color(0.8, 0.9, 0.95)][i % 3], 1, 0.95))
	pose("sofa_02", Vector3(-9.6, 0, 8.6), PI / 2); pose("CoffeeTable_01", Vector3(-8.4, 0, 8.6), PI / 2); for q in [["herbe", 0.32], ["ecstasy", -0.36], ["champi", 0.0]]: Plateau.servir(self, q[0], Vector3(-8.4, Maison.mesh("CoffeeTable_01").get_aabb().end.y, 8.6 + q[1]), PI / 2)
	pose("boombox", Vector3(-9.95, 0.94, 7.0), 1.4, 0.8, false); pose("vintage_microwave", Vector3(-9.95, 0.92, 6.4), PI / 2, 0.55, false); b(Vector3(-9.95, 0.45, 6.4), Vector3(0.7, 0.9, 1.6), _blanc(), true)
	b(Vector3(-9.95, 0.92, 6.4), Vector3(0.74, 0.04, 1.64), mat("bois", Color(0.62, 0.50, 0.38), 0.6, 0.45)); for i in 3: b(Vector3(-9.59, 0.46, 5.87 + i * 0.53), Vector3(0.02, 0.80, 0.50), mat("", Color(0.80, 0.82, 0.84), 1, 0.4)); b(Vector3(-9.57, 0.72, 5.87 + i * 0.53), Vector3(0.02, 0.02, 0.2), _noir())
	for i in 5: b(Vector3(-3.0, 0.95, 11.9 - i * 0.46), Vector3(0.5, 1.9, 0.44), mat("", Color(0.22, 0.36, 0.42), 1, 0.5, 0.3), true); b(Vector3(-3.26, 0.95, 11.9 - i * 0.46), Vector3(0.02, 1.8, 0.40), mat("", Color(0.27, 0.42, 0.48), 1, 0.45, 0.3)); b(Vector3(-3.28, 1.0, 11.78 - i * 0.46), Vector3(0.02, 0.12, 0.03), _inox())   # les vestiaires
	pose("dining_chair_02", p + Vector3(0.0, 0, 1.0), PI); pose("drawer_cabinet", Vector3(-9.0, 0, 12.0), PI); pose("potted_plant_04", Vector3(-10.0, 0, 11.6), 0.4, 3.4, false); b(Vector3(-10.36, 2.1, 8.6), Vector3(0.04, 0.9, 1.5), mat("", Color(0.93, 0.93, 0.90), 1, 0.5)); texte(Vector3(-10.33, 2.3, 8.6), PI / 2, "ON NE FUME PAS", 0.13, Color(0.7, 0.1, 0.08)); texte(Vector3(-10.33, 2.05, 8.6), PI / 2, "LA MARCHANDISE", 0.13, Color(0.7, 0.1, 0.08))
	lampe(Vector3(-6.8, 3.0, 8.8), Color(1.0, 0.84, 0.62), 2.4, 7.0)
func _reserve() -> void:   # les rayonnages, au fond
	var fe := _gris(); for s in [-1.0, 1.0]: for x in 4: b(Vector3(-1.5 + x * 1.4, 1.2, -11.7 + s * 0.35), Vector3(0.05, 2.4, 0.05), fe)
	for y in [0.15, 0.85, 1.55, 2.25]: b(Vector3(0.6, y, -11.7), Vector3(4.3, 0.04, 0.75), fe)
	mur(Vector3(0.6, 1.2, -11.7), Vector3(4.3, 2.4, 0.8)); texte(Vector3(0.6, 2.62, L / -2 + 0.14), 0.0, "RÉSERVE", 0.26, Color(0.95, 0.93, 0.88))

# ───── ce qui change
static func _plant(n: Node3D, p: Vector3, b0: Dictionary, r: float) -> void:
	if Souches.de(b0) == "champi": Plateau.pot(n, p); Plateau.grappe(n, p + Vector3(0, 0.30, 0), b0.t, int(r * 10.0), 0.17); return
	var t: float = b0.t; var m := MeshInstance3D.new(); m.mesh = Materiel.mesh(("plant_p%d" if t < 0.45 else "plant_m%d") % (1 + int(r * 10.0) % 2)); var e := lerpf(0.75, 1.25, t / 0.45) if t < 0.45 else lerpf(0.72, 1.0, (t - 0.45) / 0.55); m.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3(e, e, e)), p); n.add_child(m)
	if b0.eau < 0.3 and t < 1.0: m.rotation.z = 0.16
static func _pot(M: Piece, p: Vector3) -> void: M.cyl(p + Vector3(0, 0.15, 0), 0.20, 0.30, M.mat("", Color(0.09, 0.09, 0.10), 1, 0.7), Basis.IDENTITY, 0.25); M.cyl(p + Vector3(0, 0.295, 0), 0.235, 0.02, M.mat("", Color(0.16, 0.10, 0.07), 1, 1.0))
static func _poudre(n: Node3D, p: Vector3, t: Vector3, i: int) -> void:
	var m := MeshInstance3D.new(); m.mesh = Plateau.tas(); m.material_override = Plateau._m(Color(0.95, 0.95, 0.93), 0.95); m.transform = Transform3D(Basis(Vector3.UP, i * 1.9) * Basis.from_scale(t), p); n.add_child(m)
static func _pilules(n: Node3D, p: Vector3, t: Vector2, nb: int, g0: int) -> void:   # des cachets en vrac, sur t.x × t.y (demi-tailles)
	var g := RandomNumberGenerator.new(); g.seed = g0; var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.use_colors = true; M.mesh = Plateau.cachet(); M.instance_count = nb; var C := [Color(0.90, 0.36, 0.58), Color(0.36, 0.66, 0.90), Color(0.94, 0.76, 0.26)]
	for i in nb: var x := (g.randf() + g.randf() - 1.0); M.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(g.randf_range(-0.5, 0.5), g.randf() * TAU, g.randf_range(-0.5, 0.5))).scaled(Vector3.ONE * 1.9), p + Vector3(x * t.x, g.randf() * 0.022 * (1.0 - absf(x)), g.randf_range(-1, 1) * t.y))); M.set_instance_color(i, C[g.randi() % 3].srgb_to_linear())
	var q := MultiMeshInstance3D.new(); q.multimesh = M; var a := Plateau._m(Color.WHITE, 0.55); a.vertex_color_use_as_albedo = true; q.material_override = a; n.add_child(q)
func etat(X: Dictionary) -> Array:
	var B := []; for i in X.bacs: B.append([i, roundi(X.bacs[i].t * 8), X.bacs[i].eau < 0.3, Souches.de(X.bacs[i])])
	var S := []; for d in X.stock: S.append([d, ceili(X.stock[d].g / 60.0)])
	return [X.herbe, B, S, X.lots.keys(), X.gens.keys(), X.reserve]
func montrer(X: Dictionary) -> void:
	var e := etat(X); if e == _signe: return
	_signe = e; for c in vivants.get_children(): vivants.remove_child(c); c.queue_free()
	gens = {}; var garde := lots; lots = {}
	for i in Usine.COTES.herbe.cap[clampi(int(X.herbe), 0, 3)]:
		for k in 2: 
			var q := place_bac(i) + Vector3(-0.38 + k * 0.76, 0.33, 0.05 * (k * 2 - 1))
			if X.bacs.has(str(i)): _plant(vivants, q, X.bacs[str(i)], i * 1.7 + k * 2.1)
			else: _pot(self, q)
	var P := []; for y in [0.17, 0.87, 1.57, 2.27]: for x in 14: P.append(Vector3(-1.4 + x * 0.305, y, -11.62))
	var Se := {}; var j := 0; var tot := maxf(1.0, Empire.total(X.stock)); var nb := ceili(P.size() * clampf(tot / Usine.RESERVE[int(X.reserve)][1], 0.0, 1.0)) if X.stock else 0
	for d in X.stock:
		for q in maxi(1, roundi(nb * X.stock[d].g / tot)):
			if j >= P.size(): break
			var no: String = {"herbe": "beuh_sac", "cocaine": "coke_pain", "ecstasy": "colis"}.get(d, "colis"); var ab := Materiel.mesh(no).get_aabb().size; var e0 := minf(0.27 / minf(ab.x, ab.z), 0.42 / maxf(ab.x, ab.z)); var tour := PI / 2 if ab.x > ab.z else 0.0; e0 = minf(e0, 0.52 / ab.y)
			for h in clampi(int(0.50 / (ab.y * e0)), 1, 5): Se[no] = Se.get(no, []) + [Transform3D(Basis(Vector3.UP, tour + 0.04 * ((j + h) % 3 - 1)).scaled(Vector3.ONE * e0), P[j] + Vector3(0, h * ab.y * e0, 0))]
			j += 1
	for no in Se: Materiel.semer(vivants, no, Se[no], 1)
	if Usine.lots_de("usine", "cocaine"): for i in 10: Materiel.poser(vivants, "coke_pain", Vector3(6.75 + (i % 2) * 0.32, 0.905, -6.9 + (i % 5) * 0.9), 0.1 * i, 0.8, 1)
	for m in lots: var q := MeshInstance3D.new(); q.mesh = lots[m].commit(); q.material_override = m; vivants.add_child(q)
	lots = garde; var n := {"herbe": 0, "cocaine": 0, "ecstasy": 0, "garde": 0}
	for id in X.gens:
		var q: Dictionary = X.gens[id]; var i: int = n[q.poste]; n[q.poste] += 1; var pl: Array = {"herbe": [Vector3(-3.4 - i * 1.7, 0, -4.9 + (i % 3) * 2.55), PI, "coiffe"], "cocaine": [Vector3(6.15, 0, -6.6 + i * 1.5), PI / 2, "coiffe"], "ecstasy": [Vector3(6.25, 0, 3.4 + i * 1.5), PI / 2, "coiffe"], "garde": [Vector3(2.4 - i * 3.4, 0, 10.6), PI, "croise"]}[q.poste]
		var h := Perso.new(q.mod); h.femme = "Female" in q.mod; h.equiper(null); vivants.add_child(h); Tenues.teindre(h, q.mod, str(q.get("coul", ""))); gens[id] = {"n": h, "p": pl[0], "r": pl[1], "an": pl[2], "y": pl[1]}
func _process(dt: float) -> void:
	_im += 1; _t += dt; var ma: bool = Usine.lots_de("usine", "ecstasy").any(func(k): return Usine.lot("usine", k).reste > 0)
	if _tambour: _tambour.rotate_object_local(Vector3.UP, dt * (2.2 if ma else 0.0)); for i in _pistons.size(): _pistons[i].position.y = 1.95 + (0.14 * sin(_t * 9.0 + i * PI) if ma else 0.0)
	var cam := get_viewport().get_camera_3d(); var c := cam.global_position - o if cam else Vector3.ZERO
	for id in gens:
		var q: Dictionary = gens[id]; var d := Vector2(c.x - q.p.x, c.z - q.p.z); var pres := d.length() < 3.2; q.y = lerp_angle(q.y, atan2(d.x, d.y) if pres else q.r + 0.25 * sin(_t * 0.4 + q.p.z), 1 - exp(-dt * 5)); q.n.vivre({"x": q.p.x, "y": 0.0, "z": q.p.z, "yaw": q.y, "an": "" if pres and q.an == "coiffe" else q.an, "mv": 0.0}, dt, false)
	if _im == 4: var r := ReflectionProbe.new(); r.size = Vector3(W + 1, H + 1, L + 1); r.position = Vector3(0, H / 2, 0); r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = Color(0.86, 0.90, 0.96); r.ambient_color_energy = 0.4; add_child(r)

## la petite installation du studio : deux pots sous une lampe, une balance ; posée dans S.stock pour être refaite avec le reste
static func labo(S: Piece, p: Vector3, X: Dictionary, n: Node3D) -> void:
	Dehors.charger()
	var fe := _gris(); S.b(p + Vector3(0, 0.02, 0), Vector3(1.5, 0.03, 0.75), S.mat("", Color(0.07, 0.07, 0.08), 1, 0.8)); for s in [-0.72, 0.72]: S.b(p + Vector3(s, 0.85, 0), Vector3(0.03, 1.7, 0.03), fe)
	S.b(p + Vector3(0, 1.70, 0), Vector3(1.48, 0.04, 0.22), _noir()); S.b(p + Vector3(0, 1.675, 0), Vector3(1.2, 0.012, 0.15), S.lum(Color(1.0, 0.42, 0.86), 5.0)); var l := OmniLight3D.new(); l.position = p + Vector3(0, 1.4, 0.1); l.light_color = Color(1.0, 0.46, 0.84); l.light_energy = 1.3; l.omni_range = 2.8; n.add_child(l)
	for i in 2:
		var q := p + Vector3(-0.36 + i * 0.72, 0.03, 0); q.y += 0.005
		if X.bacs.has(str(i)): _plant(n, q, X.bacs[str(i)], 1.0 + i * 2.2)
		else: _pot(S, q)
	var t := p + Vector3(1.35, 0, 0); S.b(t + Vector3(0, 0.74, 0), Vector3(0.95, 0.04, 0.6), S.mat("bois", Color(0.62, 0.50, 0.38), 0.6, 0.6)); for a in [-0.43, 0.43]: for c in [-0.26, 0.26]: S.b(t + Vector3(a, 0.36, c), Vector3(0.04, 0.72, 0.04), fe)
	S.b(t + Vector3(-0.25, 0.795, 0.05), Vector3(0.22, 0.06, 0.2), _noir()); S.b(t + Vector3(-0.25, 0.83, 0.05), Vector3(0.17, 0.01, 0.16), _inox()); S.b(t + Vector3(-0.25, 0.795, 0.152), Vector3(0.09, 0.025, 0.004), S.lum(Color(0.3, 1.0, 0.45), 3.0)); S.b(t + Vector3(0.15, 0.775, 0), Vector3(0.36, 0.03, 0.44), _blanc())
	if X.lots.has("cocaine"): _poudre(n, t + Vector3(0.15, 0.79, -0.06), Vector3(0.12, 0.055, 0.14), 2)
	if X.lots.has("ecstasy"): _pilules(n, t + Vector3(0.15, 0.79, 0.12), Vector2(0.14, 0.07), 90, 3)
	S.cyl(t + Vector3(0.55, 0.16, 0.3), 0.14, 0.32, S.mat("", Color(0.10, 0.28, 0.55), 1, 0.4))
