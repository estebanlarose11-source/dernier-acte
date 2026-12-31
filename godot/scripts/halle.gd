class_name Halle extends Piece
## Les deux grands ateliers des paliers 3 et 4 : le hangar, et la halle du siège avec sa salle de contrôle. Même plan : la serre à l'ouest, les tables et les machines à l'est, les palettes au nord, le quai et le bureau au sud.
## Ce qui bouge (plants, lots, palettes, équipe) est refait par montrer(). Les petits objets viennent de Fabrique.
const W := 34.0; const L := 44.0; const H := 7.4
const EQUIPE := {"hangar": ["Male_Adult_18", "Female_Adult_05", "Male_Adult_04", "Female_Adult_15", "Male_Adult_17", "Female_Adult_04"], "siege": ["Male_Adult_20", "Female_Adult_13", "Male_Adult_08", "Female_Adult_05", "Male_Adult_13", "Female_Adult_15", "Male_Adult_10", "Female_Adult_02"]}
var w := "hangar"
var beau := false
var pts := {"entree": Vector3(0, 0, L / 2 - 2.4), "sortie": Vector3(0, 0, L / 2 - 0.8), "bureau": Vector3(10.6, 0, 15.2), "herbe": Vector3(-3.4, 0, -8.5), "cocaine": Vector3(3.6, 0, -11.0), "ecstasy": Vector3(3.6, 0, 0.6), "reserve": Vector3(0, 0, -18.6), "quai": Vector3(-7.4, 0, 15.6)}
var vivants := Node3D.new()
var gens: Array = []           # {n: Perso, p, r}
var _pistons: Array = []
var _signe := []
var _t := 0.0
var _im := 0
var _st := 0
var ecran: SubViewport
var tab: TableauAffaires
func _init(q := "hangar") -> void:
	w = q; beau = w == "siege"; super._init(); Maison.charger(); Dehors.charger(); o = Vector3(0, -1000, 0); position = o; g.seed = 91; env.ambient_light_energy = 0.95; env.ambient_light_color = Color(0.88, 0.92, 0.98)
	add_child(vivants); _murs(); _serre(); _tables(); _machines(); _rayons(); _quai(); _bureau(); _emballage(); finir(); montrer(Usine.U(w))
	if beau: _tableau()
func _murs() -> void:
	var fe := Fabrique._gris(); var mu := mat("beton_sol", Color(0.86, 0.87, 0.90), 0.35, 0.8) if beau else mat("rideau_fer", Color(0.88, 0.91, 0.94), 0.30, 0.55, 0.15)
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), mat("beton_sol", Color(0.74, 0.76, 0.80) if beau else Color.WHITE, 0.26, 0.20 if beau else 0.42)); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), mat("rideau_fer", Color(0.34, 0.36, 0.40), 0.4, 0.7))
	for q in [[Vector2(-W / 2, -L / 2), Vector2(-W / 2, L / 2)], [Vector2(W / 2, -L / 2), Vector2(W / 2, L / 2)], [Vector2(-W / 2, L / 2), Vector2(W / 2, L / 2)], [Vector2(-W / 2, -L / 2), Vector2(W / 2, -L / 2)]]: cloison(q[0], q[1], 0, H, mu)
	var so := mat("", Color(0.05, 0.06, 0.08) if beau else Color(0.13, 0.22, 0.24), 1, 0.5); for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.075), 0.7, 0), Vector3(0.03, 1.4, L), so); b(Vector3(0, 0.7, s * (L / 2 - 0.075)), Vector3(W, 1.4, 0.03), so)
	for i in 7:
		var z := -L / 2 + 1.6 + i * (L - 3.2) / 6.0
		for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.22), H / 2, z), Vector3(0.24, H, 0.24), fe)
		for y in [H - 0.9, H - 0.2]: b(Vector3(0, y, z), Vector3(W - 0.3, 0.12, 0.14), fe)
		for k in 22: b(Vector3(-W / 2 + 0.6 + k * (W - 1.2) / 21.0, H - 0.55, z), Vector3(0.05, 0.62, 0.06), fe)
	for x in [-10.0, 0.0, 10.0]: cyl(Vector3(x, H - 1.35, 0), 0.26, L - 0.8, Fabrique._inox(), Basis(Vector3.RIGHT, PI / 2))
	for i in 5: for x in [0.0, 10.4]: var p := Vector3(x, H - 1.75, -17.0 + i * 8.2); b(p, Vector3(0.30, 0.07, 3.0), lum(Color(1.0, 0.97, 0.92), 3.6)); b(p + Vector3(0, 0.06, 0), Vector3(0.44, 0.06, 3.2), fe); lampe(p - Vector3(0, 0.5, 0), Color(1.0, 0.96, 0.90), 3.4, 13.0, x == 0.0 and i == 3)
	for x in [-2.6, 2.6]: b(Vector3(x, 0.004, -1.5), Vector3(0.10, 0.006, L - 8.0), mat("", Color(0.86, 0.66, 0.12), 1, 0.9))
	b(Vector3(0, 1.15, L / 2 - 0.09), Vector3(1.9, 2.3, 0.07), mat("blinde", Color(0.42, 0.44, 0.47), 0.8, 0.4, 0.7)); b(Vector3(0, 2.52, L / 2 - 0.1), Vector3(0.8, 0.24, 0.06), lum(Color(0.25, 0.9, 0.45), 1.6)); texte(Vector3(0, 2.52, L / 2 - 0.14), PI, "SORTIE", 0.14, Color(0.02, 0.12, 0.05))
	for z in [-13.0, 1.6, 10.6]: for s in [-1.0, 1.0]: b(Vector3(s * 2.9, 0.5, z), Vector3(0.12, 1.0, 0.12), mat("peinture_usee", Color(1.0, 0.74, 0.10), 1.0), true)

# ───── à l'ouest : la serre
func rangs() -> int: return ceili(Usine.cap(w, "herbe") / 8.0)
func place_bac(i: int) -> Vector3: return Vector3(-15.4 + (i % 8) * 1.42, 0.33, -14.6 + (i / 8) * 2.55)
func _serre() -> void:
	var fe := Fabrique._inox(); var ba := StandardMaterial3D.new(); ba.albedo_color = Color(0.90, 0.88, 0.96, 0.14); ba.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ba.roughness = 0.15; ba.cull_mode = BaseMaterial3D.CULL_DISABLED
	var z0 := -16.2; var z1 := z0 + rangs() * 2.55 + 0.7; var x := -3.95
	for z in [z0, z1]: b(Vector3((x - W / 2) / 2.0, 1.7, z), Vector3(W / 2 + x - 0.2, 3.4, 0.012), ba); mur(Vector3((x - W / 2) / 2.0, 1.7, z), Vector3(W / 2 + x, 3.4, 0.12)); b(Vector3((x - W / 2) / 2.0, 3.4, z), Vector3(W / 2 + x, 0.08, 0.08), fe)
	var za := -9.6; var zb := -7.4      # l'entrée, à lanières
	for q in [[z0, za], [zb, z1]]: b(Vector3(x, 1.7, (q[0] + q[1]) / 2), Vector3(0.012, 3.4, q[1] - q[0]), ba); mur(Vector3(x, 1.7, (q[0] + q[1]) / 2), Vector3(0.12, 3.4, q[1] - q[0])); for z in q: b(Vector3(x, 1.7, z), Vector3(0.08, 3.4, 0.08), fe)
	b(Vector3(x, 3.4, (z0 + z1) / 2), Vector3(0.08, 0.08, z1 - z0), fe); for i in 6: b(Vector3(x + 0.03 * (i % 2), 1.6, za + 0.22 + i * 0.36), Vector3(0.01, 3.0, 0.30), ba)
	for r in rangs():
		var z := -14.6 + r * 2.55; var cx := -10.43; b(Vector3(cx, 0.30, z), Vector3(11.4, 0.05, 1.0), fe); mur(Vector3(cx, 0.5, z), Vector3(11.4, 1.0, 1.0)); for k in 5: b(Vector3(cx - 5.6 + k * 2.8, 0.15, z), Vector3(0.05, 0.3, 0.9), fe)
		b(Vector3(cx, 2.86, z), Vector3(11.4, 0.05, 0.32), Fabrique._noir()); for k in 8: b(Vector3(-15.4 + k * 1.42, 2.825, z), Vector3(1.05, 0.015, 0.22), lum(Color(1.0, 0.42, 0.86) if not beau else Color(0.96, 0.60, 1.0), 5.0))
		cyl(Vector3(cx, 0.38, z - 0.46), 0.022, 11.3, mat("", Color(0.05, 0.16, 0.36), 1, 0.4), Basis(Vector3.BACK, PI / 2)); if r % 2 == 0: for k in 2: lampe(Vector3(-13.6 + k * 6.2, 2.3, z + 0.6), Color(1.0, 0.48, 0.86), 2.8, 6.4)
	for i in 3: pose("m:Barrel_01", Vector3(-15.9 + i * 0.75, 0, z1 + 0.7), i * 1.3, 1.1)
	texte(Vector3(x + 0.05, 3.75, -8.5), PI / 2, "CULTURE", 0.42, Color(0.95, 0.80, 0.92))

# ───── à l'est : une rangée de tables, une rangée de machines
func nb() -> int: return int(Usine.GRANDS[w].lignes)
func col(i: int) -> float: return 5.6 + i * 3.2
func _tables() -> void:
	b(Vector3(10.3, 0.005, -11.0), Vector3(12.8, 0.01, 9.6), mat("carrelage", Color(0.86, 0.90, 0.92), 0.6, 0.22))
	for i in nb(): Fabrique.table_coke(self, Vector3(col(i), 0, -11.0), 7.0, 2)
	for i in 2: b(Vector3(8.0 + i * 5.0, 1.0, -15.5), Vector3(2.0, 2.0, 0.7), Fabrique._blanc(), true); for y in 4: b(Vector3(8.0 + i * 5.0, 0.35 + y * 0.45, -15.14), Vector3(1.8, 0.03, 0.03), Fabrique._inox())      # les séchoirs
	for i in 3: Materiel.poser(self, "presse", Vector3(6.4 + i * 4.0, 0.0, -6.6), PI, 1.6, 1); mur(Vector3(6.4 + i * 4.0, 0.5, -6.6), Vector3(0.7, 1.0, 0.6))
	texte(Vector3(3.9, 3.75, -11.0), -PI / 2, "LABO", 0.42, Color(0.80, 0.92, 1.0)); for x in [6.5, 13.0]: lampe(Vector3(x, 3.6, -11.0), Color(0.92, 0.97, 1.0), 2.4, 8.0)
func _machines() -> void:
	var ve := mat("peinture_usee", Color(0.16, 0.20, 0.26) if beau else Color(0.24, 0.46, 0.43), 1.2); var fe := Fabrique._inox(); var no := Fabrique._noir()
	for i in nb():
		var c := Vector3(col(i) + 0.4, 0, -0.6); b(c + Vector3(0, 0.55, -1.0), Vector3(1.3, 1.1, 1.5), ve, true); b(c + Vector3(0, 1.45, -1.0), Vector3(1.0, 0.7, 1.1), fe); cyl(c + Vector3(0, 2.2, -1.0), 0.20, 0.8, fe, Basis.IDENTITY, 0.52); cyl(c + Vector3(0, 2.62, -1.0), 0.52, 0.04, fe)
		b(c + Vector3(-0.66, 0.85, -1.3), Vector3(0.03, 0.34, 0.5), no); for k in 3: cyl(c + Vector3(-0.69, 0.92, -1.46 + k * 0.16), 0.03, 0.02, lum([Color(0.3, 1.0, 0.4), Color(1.0, 0.8, 0.2), Color(1.0, 0.2, 0.15)][k], 2.0), Basis(Vector3.BACK, PI / 2))
		b(c + Vector3(0, 0.82, 1.1), Vector3(0.6, 0.06, 2.8), no, true); for s in [-0.33, 0.33]: b(c + Vector3(s, 0.86, 1.1), Vector3(0.04, 0.12, 2.8), fe)
		for z in [0.1, 2.3]: for s in [-0.28, 0.28]: b(c + Vector3(s, 0.40, z), Vector3(0.05, 0.8, 0.05), fe)
		Fabrique._pilules(self, c + Vector3(0, 0.851, 1.2), Vector2(0.27, 1.25), 700, i + 3); pose("m:plastic_crate_01", c + Vector3(0, 0, 2.9), PI / 2); Fabrique._pilules(self, c + Vector3(0, 0.12, 2.9), Vector2(0.16, 0.20), 320, i + 9)
		for s in [-0.24, 0.24]: var q := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.05; y.bottom_radius = 0.05; y.height = 0.5; q.mesh = y; q.material_override = fe; q.position = c + Vector3(s, 1.95, -1.6); add_child(q); _pistons.append(q)
	texte(Vector3(3.9, 3.75, 0.6), -PI / 2, "CACHETS", 0.42, Color(1.0, 0.75, 0.90)); lampe(Vector3(10.0, 3.6, 0.6), Color(1.0, 0.90, 0.94), 2.6, 9.0)

# ───── au nord : les palettes, jusqu'en haut
const RY := [0.16, 1.76, 3.36]
func _rayons() -> void:
	var bl := mat("peinture_usee", Color(0.12, 0.26, 0.52), 1.4); var ora := mat("peinture_usee", Color(0.92, 0.42, 0.08), 1.4)
	for k in 5:
		var x := -12.8 + k * 6.4
		for s in [-1.45, 1.45]: for z in [-20.9, -19.95]: b(Vector3(x + s, 2.5, z), Vector3(0.10, 5.0, 0.10), bl)
		for y in RY: for z in [-20.9, -19.95]: b(Vector3(x, y - 0.06, z), Vector3(2.9, 0.12, 0.06), ora)
		mur(Vector3(x, 1.5, -20.4), Vector3(3.0, 3.0, 1.1)); for y in RY: b(Vector3(x, y + 0.01, -20.42), Vector3(2.8, 0.03, 1.0), mat("bois", Color(0.85, 0.72, 0.54), 0.8, 0.95))
	texte(Vector3(0, 5.6, -L / 2 + 0.14), 0.0, "RÉSERVE", 0.5, Color(0.95, 0.93, 0.88)); lampe(Vector3(0, 4.2, -17.0), Color(1.0, 0.94, 0.84), 2.8, 11.0)

# ───── au milieu : l'emballage, les colis prêts à partir, le chariot, et des puits de lumière au plafond
func _emballage() -> void:
	var no := Fabrique._noir(); var fe := Fabrique._inox(); var bl := Fabrique._blanc(); var ja := mat("", Color(0.86, 0.66, 0.12), 1, 0.9)
	for i in 6: for x in [-5.2, 5.2]: b(Vector3(x, H - 0.02, -18.0 + i * 7.2), Vector3(3.0, 0.03, 4.4), lum(Color(0.80, 0.90, 1.0), 1.5))
	for x in [-9.6, 11.0]: for z in [4.4, 11.0] if x < 0 else [6.4]: lampe(Vector3(x, 5.6, z), Color(0.90, 0.95, 1.0), 3.0, 11.0)
	for z in [3.4, 6.6]:   # deux longues tables : on pèse, on ensache, on met en carton
		b(Vector3(-10.4, 0.88, z), Vector3(8.6, 0.06, 1.05), bl, true); mur(Vector3(-10.4, 0.44, z), Vector3(8.6, 0.88, 1.0)); for k in 5: for s in [-0.46, 0.46]: b(Vector3(-14.5 + k * 2.05, 0.43, z + s), Vector3(0.06, 0.86, 0.06), fe)
		b(Vector3(-10.4, 0.28, z), Vector3(8.5, 0.03, 0.9), fe); b(Vector3(-10.4, 2.5, z), Vector3(8.4, 0.06, 0.22), no); b(Vector3(-10.4, 2.465, z), Vector3(8.2, 0.015, 0.14), lum(Color(1.0, 0.98, 0.94), 4.0))
		for k in 2: cyl(Vector3(-13.2 + k * 5.6, 4.3, z), 0.012, 3.6, no)
		for k in 6:
			var x := -14.0 + k * 1.45; if k % 3 == 0: b(Vector3(x, 0.945, z), Vector3(0.30, 0.07, 0.26), no); b(Vector3(x, 0.985, z - 0.01), Vector3(0.24, 0.012, 0.21), fe); b(Vector3(x, 0.945, z + 0.132), Vector3(0.12, 0.03, 0.004), lum(Color(0.3, 1.0, 0.45), 3.0))
			elif k % 3 == 1: for h in 4: Materiel.poser(self, "colis", Vector3(x + 0.03 * (h % 2), 0.91 + h * 0.07, z - 0.12), 0.2 * h, 0.9, 1)
			else: pose("cardboard_box_01", Vector3(x, 0.91, z), 0.1 * k, 0.8, false)
		for k in 5: pose("cardboard_box_01", Vector3(-14.0 + k * 1.7, 0.30, z), 0.2 * k, 0.8, false)
	texte(Vector3(-6.0, 3.0, 5.0), PI / 2, "EMBALLAGE", 0.42, Color(0.98, 0.92, 0.78)); b(Vector3(-6.04, 3.0, 5.0), Vector3(0.05, 0.62, 3.0), no); for z in [3.8, 6.2]: cyl(Vector3(-6.04, 5.2, z), 0.012, 3.8, no)
	for i in 6:   # des palettes de cartons filmés, le long du mur et devant les machines
		var p := Vector3(-15.6, 0, 9.4) if i == 0 else Vector3([0, 14.9, 14.9, 7.6, 9.4, 11.2][i], 0, [0, 6.2, 8.2, 7.6, 7.6, 7.6][i]); b(p + Vector3(0, 0.07, 0), Vector3(1.25, 0.14, 1.05), mat("bois", Color(0.85, 0.72, 0.54), 0.8, 0.95)); mur(p + Vector3(0, 0.6, 0), Vector3(1.25, 1.2, 1.05))
		for h in 3 + i % 2: for k in 6: pose("cardboard_box_01", p + Vector3(-0.395 + (k % 3) * 0.395, 0.14 + h * 0.326, -0.26 + (k / 3) * 0.52), 0.03 * ((h + k) % 3 - 1), 0.95, false)
	for q in [[-15.4, -5.6, 1.9], [-15.4, -5.6, 8.1]]: b(Vector3((q[0] + q[1]) / 2, 0.005, q[2]), Vector3(q[1] - q[0], 0.008, 0.10), ja)
	var c := Auto.new("chariot"); add_child(c); c.poser(Vector3(-5.0, 0, 10.6), 0.7); c.set_physics_process(false)

# ───── au sud : le quai et son camion, le bureau vitré
func _quai() -> void:
	b(Vector3(-9.6, 2.2, L / 2 - 0.10), Vector3(5.2, 4.4, 0.06), mat("rideau_fer", Color(0.72, 0.73, 0.74), 0.8, 0.5, 0.3)); for s in [-2.8, 2.8]: b(Vector3(-9.6 + s, 2.2, L / 2 - 0.14), Vector3(0.24, 4.4, 0.12), mat("danger", Color.WHITE, 1.2) if ResourceLoader.exists("res://assets/tex/danger.webp") else Fabrique._gris())
	texte(Vector3(-9.6, 4.75, L / 2 - 0.13), PI, "QUAI", 0.42, Color(0.95, 0.93, 0.88)); for i in 7: b(Vector3(-13.4 + i * 1.27, 0.005, 13.6), Vector3(0.7, 0.008, 0.18), mat("", Color(0.86, 0.66, 0.12), 1, 0.9))
	var a := Auto.de({"m": "traiteur", "c": "e8e8e6" if not beau else "15171c", "etat": 1.0}); add_child(a); a.poser(Vector3(-9.6, 0, 17.4), PI); a.set_physics_process(false)
	for i in 5: pose("m:wooden_crate_0%d" % (1 + i % 2), Vector3(-15.0 + (i % 2) * 1.45, 0, 11.0 + (i / 2) * 1.5), 0.06 * i, 1.1)
	pose("hand_truck", Vector3(-6.0, 0, 12.6), 0.5); lampe(Vector3(-9.6, 4.4, 15.0), Color(1.0, 0.92, 0.78), 2.6, 9.0)
func _bureau() -> void:
	var ve := StandardMaterial3D.new(); ve.albedo_color = Color(0.75, 0.86, 0.92, 0.13); ve.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ve.roughness = 0.04; ve.cull_mode = BaseMaterial3D.CULL_DISABLED; var no := Fabrique._noir(); var x0 := 5.2; var z0 := 9.6; var h := 3.2; var lx := W / 2 - x0; var lz := L / 2 - z0
	b(Vector3(x0 + lx / 2, 0.008, z0 + lz / 2), Vector3(lx, 0.016, lz), mat("parquet", Color(0.46, 0.34, 0.26) if beau else Color(0.95, 0.84, 0.70), 0.5, 0.35)); b(Vector3(x0 + lx / 2, h, z0), Vector3(lx, 0.10, 0.12), no); b(Vector3(x0, h, z0 + lz / 2), Vector3(0.12, 0.10, lz), no)
	b(Vector3(x0 + lx / 2, h / 2, z0), Vector3(lx, h, 0.02), ve); mur(Vector3(x0 + lx / 2, h / 2, z0), Vector3(lx, h, 0.14)); for i in 6: b(Vector3(x0 + i * lx / 5.0, h / 2, z0), Vector3(0.07, h, 0.07), no)
	for q in [[z0, 13.6], [15.6, L / 2]]: b(Vector3(x0, h / 2, (q[0] + q[1]) / 2), Vector3(0.02, h, q[1] - q[0]), ve); mur(Vector3(x0, h / 2, (q[0] + q[1]) / 2), Vector3(0.14, h, q[1] - q[0])); for z in q: b(Vector3(x0, h / 2, z), Vector3(0.07, h, 0.07), no)
	var p := Vector3(11.0, 0, 17.4); pose("metal_office_desk", p, PI); pose("classic_laptop", p + Vector3(0.2, 0.77, 0), PI + 0.2, 1, false); pose("desk_lamp_arm_01", p + Vector3(-0.6, 0.77, 0.1), 2.6, 0.8, false); pose("dining_chair_02", p + Vector3(0, 0, 1.0), PI)
	pose("sofa_02", Vector3(15.9, 0, 14.0), -PI / 2); pose("CoffeeTable_01", Vector3(14.6, 0, 14.0), PI / 2); Plateau.servir(self, "herbe", Vector3(14.6, Maison.mesh("CoffeeTable_01").get_aabb().end.y, 14.2), PI / 2); pose("potted_plant_04", Vector3(16.2, 0, 10.4), 0.4, 3.6, false); pose("potted_plant_04", Vector3(6.0, 0, 21.2), 1.4, 3.2, false); pose("drawer_cabinet", Vector3(14.6, 0, 21.4), PI)
	lampe(Vector3(11.0, 2.8, 15.6), Color(1.0, 0.86, 0.66) if beau else Color(1.0, 0.92, 0.80), 3.0, 9.0); texte(Vector3(x0 - 0.05, 3.45, 14.6), -PI / 2, "DIRECTION" if beau else "BUREAU", 0.32, Color(1.0, 0.86, 0.56))
	if not beau: b(Vector3(11.0, 2.0, L / 2 - 0.12), Vector3(3.0, 1.4, 0.04), mat("liege", Color.WHITE, 1.0)); return
	# le siège : une table ronde, du bois noir, un trait de lumière, et le mur d'écrans
	cyl(Vector3(8.4, 0.74, 12.4), 1.15, 0.06, mat("bois", Color(0.24, 0.16, 0.11), 0.6, 0.3)); cyl(Vector3(8.4, 0.36, 12.4), 0.14, 0.72, no); mur(Vector3(8.4, 0.4, 12.4), Vector3(1.7, 0.8, 1.7)); for i in 5: var t := i * TAU / 5.0 + 0.3; pose("dining_chair_02", Vector3(8.4 + cos(t) * 1.55, 0, 12.4 + sin(t) * 1.55), PI / 2 - t)
	b(Vector3(11.0, 1.9, L / 2 - 0.13), Vector3(11.0, 3.6, 0.06), mat("bois", Color(0.20, 0.13, 0.09), 0.5, 0.4)); b(Vector3(11.0, 3.62, L / 2 - 0.20), Vector3(10.6, 0.03, 0.03), lum(Color(1.0, 0.76, 0.40), 5.0)); b(Vector3(11.0, 0.06, L / 2 - 0.20), Vector3(10.6, 0.03, 0.03), lum(Color(1.0, 0.76, 0.40), 5.0))
## le mur d'écrans : toutes les affaires du gang, à jour
func _tableau() -> void:
	ecran = SubViewport.new(); ecran.size = Vector2i(TableauAffaires.T); ecran.disable_3d = true; ecran.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(ecran); tab = TableauAffaires.new(); ecran.add_child(tab)
	var pm := QuadMesh.new(); pm.size = Vector2(5.72, 2.156); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = ecran.get_texture(); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; pm.material = m
	var q := MeshInstance3D.new(); q.mesh = pm; q.position = Vector3(11.0, 2.25, L / 2 - 0.24); q.rotation.y = PI; add_child(q); var no := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(5.92, 2.36, 0.05); bm.material = Fabrique._noir(); no.mesh = bm; no.position = q.position + Vector3(0, 0, 0.03); add_child(no)

# ───── ce qui change
func montrer(X: Dictionary) -> void:
	var B: Array = X.bacs.keys().map(func(i): return [i, roundi(X.bacs[i].t * 6), X.bacs[i].eau < 0.3, Souches.de(X.bacs[i])]); var S: Array = X.stock.keys().map(func(d): return [d, ceili(X.stock[d].g / 900.0)]); var e := [B, S, X.lots.keys(), Palier.paye(w)]
	if e == _signe: return
	_signe = e; for c in vivants.get_children(): vivants.remove_child(c); c.queue_free()
	var garde := lots; lots = {}; gens = []
	for i in Usine.cap(w, "herbe"):
		if X.bacs.has(str(i)): Fabrique._plant(vivants, place_bac(i), X.bacs[str(i)], i * 1.7)
		else: Fabrique._pot(self, place_bac(i))
	var P := []; for y in RY: for k in 5: for x in 5: for z in 2: P.append(Vector3(-12.8 + k * 6.4 - 1.12 + x * 0.56, y + 0.03, -20.68 + z * 0.50))
	var tot := maxf(1.0, Empire.total(X.stock)); var nb_ := ceili(P.size() * clampf(tot / Usine.reserve(w), 0.0, 1.0)) if X.stock else 0; var Se := {}; var j := 0
	for d in X.stock:
		var no: String = {"herbe": "beuh_sac", "cocaine": "coke_pain"}.get(d, "colis"); var ab := Materiel.mesh(no).get_aabb().size; var tour := PI / 2 if ab.x > ab.z else 0.0; var e0 := minf(0.46 / maxf(ab.x, ab.z), 0.40 / ab.y)
		for q in maxi(1, roundi(nb_ * X.stock[d].g / tot)):
			if j >= P.size(): break
			for h in clampi(int(1.2 / (ab.y * e0)), 1, 5): Se[no] = Se.get(no, []) + [Transform3D(Basis(Vector3.UP, tour + 0.05 * ((j + h) % 3 - 1)).scaled(Vector3.ONE * e0), P[j] + Vector3(0, h * ab.y * e0, 0))]
			j += 1
	for no in Se: Materiel.semer(vivants, no, Se[no], 1)
	var nc := Usine.lots_de(w, "cocaine").size(); for t in nc: for i in 10: Materiel.poser(vivants, "coke_pain", Vector3(col(t) - 0.15 + (i % 2) * 0.32, 0.905, -13.6 + (i / 2) * 1.15), 0.1 * i, 0.8, 1)
	for m in lots: var q := MeshInstance3D.new(); q.mesh = lots[m].commit(); q.material_override = m; vivants.add_child(q)
	lots = garde; if not Palier.paye(w): return
	var E: Array = EQUIPE[w]; for i in E.size():
		var fin_ := E.size() - i; var p: Array = [Vector3(-11.3, 0, 4.35), PI] if fin_ == 2 else [Vector3(-9.0, 0, 5.62), 0.0] if fin_ == 1 else [[Vector3(col(0) - 0.85, 0, -10.0), PI / 2], [Vector3(-6.0, 0, -13.3), PI], [Vector3(col(1) - 0.45, 0, 0.5), PI / 2], [Vector3(col(2) - 0.85, 0, -12.6), PI / 2], [Vector3(-9.0, 0, -5.6), PI], [Vector3(col(3) - 0.45, 0, 1.0), PI / 2]][i]
		var h := Perso.new(E[i]); h.femme = "Female" in E[i]; h.equiper(null); vivants.add_child(h); gens.append({"n": h, "p": p[0], "r": p[1]})
func _process(dt: float) -> void:
	_im += 1; _t += dt; var ma := Usine.lots_de(w, "ecstasy").size()
	for i in _pistons.size(): _pistons[i].position.y = 1.95 + (0.14 * sin(_t * 9.0 + i * PI) if i / 2 < ma else 0.0)
	for q in gens: q.n.vivre({"x": q.p.x, "y": 0.0, "z": q.p.z, "yaw": q.r + 0.2 * sin(_t * 0.4 + q.p.z), "an": "coiffe", "mv": 0.0}, dt, false)
	if _im == 4: sonde(Vector3(0, H / 2, 0), Vector3(W + 1, H + 1, L + 1), Color(0.88, 0.92, 0.98), 0.4)
	if tab and _im % 30 == 0: var s := Affaires.signe(); if s != _st: _st = s; tab.queue_redraw(); ecran.render_target_update_mode = SubViewport.UPDATE_ONCE
