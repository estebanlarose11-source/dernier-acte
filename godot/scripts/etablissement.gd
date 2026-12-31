class_name Etablissement extends Magasin
## L'intérieur des entreprises du gang (Societes) : sept décors selon le métier, qui changent avec les améliorations. Les gens qui y travaillent sont les vrais employés : même visage que sur leur fiche, chacun à son poste.
## Ici, ce qui se voit et où sont les choses ; ce qu'on y fait est dans Sorties._etabli.
const TYPES := {"vente": "e_vente", "atelier": "e_atelier", "autos": "e_autos", "depot": "e_depot", "accueil": "e_accueil", "jeux": "e_jeux", "sport": "e_sport"}
const VENTE := {   # sol, teinte, murs, bois, rayon de gauche, rayon de droite, titres
	"c_pain": ["tomettes", "d9b49a", "efe3cc", "8a5a30", "bocaux", "produits", ["CONFITURES", "ÉPICERIE"]], "c_tel": ["lino", "d8d8d6", "eef0f0", "e4e6ea", "photo", "boites", ["TÉLÉPHONES", "ACCESSOIRES"]],
	"c_mode": ["parquet", "d8bd9a", "e8e2d8", "4a3626", "tissus", "souliers", ["MAILLES", "CHAUSSURES"]], "c_super": ["carrelage", "d6d4cc", "e6e3d8", "d8d8d4", "produits", "bouteilles", ["ÉPICERIE", "BOISSONS"]]}
var soc := ""; var equipe: Array = []; var postes: Array = []; var rang := {}      # l'entreprise, ses gens {id, n, p…}, les endroits où l'on travaille [place, direction, métier], les niveaux d'amélioration
static func a(k: String) -> bool: return Societes.F.has(k) and TYPES.has(Societes.F[k][0])
func _init(k0: String, nuit0 := 0.0) -> void:
	soc = k0; for z in Societes.AM: rang[z] = Societes.n_am(k0, z) if Empire.V().commerces[k0].a_moi else 1
	super._init({"nom": Empire.COMMERCES[k0].n, "id": 40 + Societes.F.keys().find(k0) * 2, "salle": TYPES[Societes.F[k0][0]]}, nuit0); nom = Empire.COMMERCES[k0].n; cle = "soc_" + k0
func _co(c: Color, r := 0.5, m := 0.0) -> Material: return mat("", c, 1, r, m)
## la fin commune : bureau du responsable, plantes et cadres selon la décoration, puis l'équipe
func _fond(coul: Color, bz := -1.0) -> void:
	var z := -L / 2; var x := W / 2 - 1.5; var bo := _co(Color("6a4a30") if rang.deco else Color("8a8c90")); if bz > -1: z = bz
	pose("metal_office_desk", Vector3(x, 0, z + 1.5), PI, 1.0); pose("classic_laptop", Vector3(x - 0.2, 0.78, z + 1.45), 0.0, 1.0, false); pose("m:chaise_bureau", Vector3(x, 0, z + 0.75), 0.0, 1.0, false); b(Vector3(x, 1.75, z + 0.03), Vector3(1.6, 0.8, 0.03), bo); texte(Vector3(x, 1.75, z + 0.06), 0.0, "PLANNING", 0.16, Color.WHITE); pts.bureau = Vector3(x - 0.2, 0, z + 2.3)
	postes.append([Vector3(x, 0, z + 0.72), 0.0, "gestion"]); lampe(Vector3(x, 2.4, z + 1.6), Color(1.0, 0.92, 0.80), 0.9, 4.0)
	if rang.deco: for s in [-1.0, 1.0]: pose("potted_plant_04", Vector3(s * (W / 2 - 0.55), 0, L / 2 - 1.0), 0.0, 1.0)
	if rang.deco >= 2: for i in 3: pose("fancy_picture_frame_01" if i % 2 else "hanging_picture_frame_01", Vector3(-W / 2 + 0.05, 2.35, -1.5 + i * 1.9), PI / 2, 1.1, false)
	if rang.deco >= 3: b(Vector3(0, H - 0.06, 0), Vector3(W - 1.6, 0.05, 0.06), lum(coul.lerp(Color.WHITE, 0.6), 3.0)); b(Vector3(0, H - 0.06, -2.5), Vector3(W - 1.6, 0.05, 0.06), lum(coul.lerp(Color.WHITE, 0.6), 3.0))
	if rang.cond: pose("m:cafetiere", Vector3(-W / 2 + 0.45, 0.92, z + 0.5), 0.4, 1.0, false); b(Vector3(-W / 2 + 0.55, 0.45, z + 0.42), Vector3(1.0, 0.9, 0.6), bo, true)
	if rang.cond >= 2: pose("sofa_02", Vector3(-W / 2 + 2.6, 0, z + 0.7), 0.0, 0.9)
	texte(Vector3(0, H - 0.55, -L / 2 + 0.05), 0.0, nom.to_upper(), 0.34, coul); Echoppe._finir(self); _venir()
func _venir() -> void:
	if not Empire.V().commerces[soc].a_moi:
		for i in mini(2, postes.size()): _personne(_client(), postes[i][0], postes[i][1], "", "")
	else:
		var libre := postes.duplicate(); var ids := Salaries.de(soc); ids.sort_custom(func(x, y): return int(Salaries.L()[x].resp) > int(Salaries.L()[y].resp))
		for id in ids:
			var q: Dictionary = Salaries.L()[id]; var veut: String = "gestion" if q.resp else {"route": "stock", "gestion": "vente"}.get(q.t, q.t); var P: Array = libre.filter(func(z): return z[2] == veut); if P.is_empty(): P = libre
			var ou: Array = P[0] if P else [Vector3(-W / 4 + equipe.size() * 0.8, 0, 1.0), 0.0, ""]; libre.erase(ou)
			var p := Mines.perso(int(q.vis)); add_child(p); Mines.habiller(p); p.position = ou[0]; for m: GeometryInstance3D in p.find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var d := {"n": p, "p": ou[0], "r": ou[1], "an": "assis" if ou[2] == "gestion" else "", "mv": 0.0, "role": "va" if ou.size() > 3 else "employe", "ph": g.randf() * 6.0, "id": id, "nom": q.n, "tour": ou[3] if ou.size() > 3 else [], "i": 0}; gens.append(d); equipe.append(d)
	if Empire.ouvert(soc) and type != "e_depot": for i in clampi(roundi(Societes.C(soc).cli * 5.0), 0, 5): _personne(_client(), Vector3(-W * 0.22 + (i % 3) * W * 0.2, 0, L * 0.12 + (i / 3) * 1.3), g.randf() * TAU, "ecoute" if i % 2 else "")
func _process(dt: float) -> void:
	for q in equipe:
		if q.role == "va" and not peur:
			var v: Vector3 = q.tour[q.i] - q.p; q.att = maxf(0.0, q.get("att", 0.0) - dt)
			if q.att > 0: q.mv = 0.0
			elif v.length() < 0.15: q.i = (q.i + 1) % q.tour.size(); q.att = 3.5
			else: q.mv = 1.0; q.p += v.normalized() * dt * 1.1; q.r = lerp_angle(q.r, atan2(v.x, v.z), 1.0 - exp(-dt * 6.0))
		elif q.role == "employe" and q.an == "":
			if not q.has("r0"): q.r0 = q.r
			q.r = q.r0 + sin(t * 0.5 + q.ph) * 0.5
	super._process(dt)
func _caisse(p: Vector3, l: float, c: Color) -> void:      # un comptoir face à la porte, avec son écran
	_guichet(p, Vector3(l, 1.02, 0.7), _co(c, 0.45), mat("bois", Color(0.72, 0.58, 0.42), 1.0, 0.4)); _tiroir(p + Vector3(l / 2 - 0.5, 1.04, 0)); pts.comptoir = p + Vector3(0, 0, 1.0); for i in maxi(1, int(l / 1.6)): postes.append([p + Vector3(-l / 2 + 0.7 + i * 1.5, 0, -0.75), 0.0, "vente"])
# ───── les décors
func _e_vente() -> void:
	var T: Array = VENTE[soc]; var bo := mat("bois", Color(T[3]), 1.0, 0.5) if soc != "c_tel" else _co(Color(T[3]), 0.35); H = 3.3; _murs(mat(T[0], Color(T[1]), 0.6, 0.5), mat("platre", Color(T[2]), 0.5, 0.9)); var n: int = 1 + int(rang.loc); var l: float = 2.4 + n * 1.1
	Echoppe.rayon(self, Vector3(-W / 2 + 0.02, 0, 0.6), PI / 2, l, 5, T[4], bo, T[6][0]); Echoppe.rayon(self, Vector3(W / 2 - 0.02, 0, 0.6), -PI / 2, l, 5, T[5], bo, T[6][1])
	for i in 1 + int(rang.loc >= 2):
		var z := 2.0 - i * 2.4; if soc == "c_super": _gondole(Vector3(0, 0, z - 0.8), 3.2, "produits", false); continue
		Echoppe.table(self, Vector3(0, 0, z), Vector3(2.6, 0.82, 1.0), bo); for s in 5: Echoppe.garnir(self, Vector3(-1.0 + s * 0.5, 0.82, z - 0.42), Basis.IDENTITY, 0.46, 0.4, "boites" if soc != "c_mode" else "tissus")
	_caisse(Vector3(-1.2, 0, -3.6), 4.2, Color(T[3]))
	if soc == "c_pain": Echoppe.rayon(self, Vector3(-1.2, 0, -L / 2 + 0.02), 0.0, 5.0, 4, "bocaux", bo, "LE FOURNIL"); for i in 8: _bo.append([Transform3D(Basis(Vector3.UP, 0.2 * i) * Basis.from_scale(Vector3(0.12, 0.1, 0.5)), Vector3(-2.8 + i * 0.3, 1.12, -3.55)), 9, "produits"])
	else: Echoppe.rayon(self, Vector3(-1.2, 0, -L / 2 + 0.02), 0.0, 5.0, 5, "boites" if soc != "c_super" else "produits", bo, "EN RÉSERVE")
	postes.append([Vector3(-W / 2 + 1.2, 0, 0.6), -PI / 2, "stock", [Vector3(-W / 2 + 1.2, 0, 1.6), Vector3(-W / 2 + 1.2, 0, -1.4)]]); postes.append([Vector3(W / 2 - 1.2, 0, 0.6), PI / 2, "stock", [Vector3(W / 2 - 1.2, 0, 1.8), Vector3(W / 2 - 1.2, 0, -1.0)]])
	if rang.mat >= 2: b(Vector3(W / 2 - 3.4, 2.1, -L / 2 + 0.05), Vector3(1.6, 0.9, 0.05), lum(Color(0.3, 0.55, 0.85), 1.4))
	_dalles(-4.6, 4, Color(1.0, 0.95, 0.86) if soc in ["c_pain", "c_mode"] else Color(0.95, 0.97, 1.0)); _fond(Color("7a4a1c") if soc == "c_pain" else Color("2a62a0") if soc == "c_tel" else Color("3a2a20") if soc == "c_mode" else Color("2d7a3c"))
func _e_atelier() -> void:
	H = 4.6; var bleu := {"c_lavage": Color("2a7aa8"), "c_auto": Color("a03a1c"), "c_relais": Color("b0541c")}[soc] as Color; _murs(mat("beton_sol", Color(1.9, 1.9, 1.9), 0.4, 0.4), mat("beton", Color(1.35, 1.35, 1.35), 0.4), _co(bleu, 0.45)); var ac := _co(Color(0.55, 0.57, 0.6), 0.35, 0.8)
	var A := ["twingo2", "mustang", "model3"]; A = A.filter(func(m): return Auto.CAT.has(m)); if A.is_empty(): A = [Auto.CAT.keys()[0]]
	for i in 1 + int(rang.loc >= 1) + int(rang.loc >= 3):
		var p := Vector3(-W / 2 + 2.4 + i * 3.7, 0, -0.6); b(p + Vector3(0, 0.012, 0), Vector3(3.0, 0.02, 5.2), _co(Color(0.30, 0.32, 0.34), 0.25)); for s in [-1.0, 1.0]: b(p + Vector3(s * 1.55, 0.02, 0), Vector3(0.10, 0.02, 5.2), _co(Color(0.95, 0.78, 0.1)))
		var leve := 0.9 if soc == "c_auto" and i == 0 else 0.0; Hangar.voiture(self, A[i % A.size()], p + Vector3(0, leve, 0), 0.0, true); mur(p + Vector3(0, 0.8, 0), Vector3(1.9, 1.6 + leve, 4.3))
		if leve > 0: for s in [-1.0, 1.0]: b(p + Vector3(s * 1.35, 1.3, 0), Vector3(0.22, 2.6, 0.3), _co(Color(0.75, 0.10, 0.06), 0.4, 0.3)); b(p + Vector3(s * 0.75, 0.88, 0), Vector3(1.2, 0.08, 0.14), ac)
		if soc == "c_lavage": for s in [-1.0, 1.0]: cyl(p + Vector3(s * 1.35, 1.2, -1.2), 0.32, 2.2, _co(Color("2f8fd0") if s < 0 else Color("d04a3a"), 0.95)); b(p + Vector3(s * 1.35, 2.5, -1.2), Vector3(0.12, 0.3, 0.12), ac); mur(p + Vector3(s * 1.35, 1, -1.2), Vector3(0.5, 2, 0.5))
		if soc == "c_lavage": b(p + Vector3(0, 2.7, -1.2), Vector3(3.1, 0.14, 0.4), ac)
	if soc == "c_relais": for i in 5: _frigo(Vector3(-3.4 + i * 0.98, 0, -L / 2 + 0.34))
	else: for i in 2 + rang.mat: pose(["metal_tool_chest", "tool_cart"][i % 2], Vector3(-W / 2 + 1.0 + i * 1.3, 0, -L / 2 + 0.6), 0.0)
	for i in 2 + rang.stk: pose("old_tyre" if soc == "c_auto" else "barrel_03" if soc == "c_relais" else "cardboard_box_01", Vector3(W / 2 - 0.7, 0, 1.2 + i * 0.85), i * 0.7)
	_caisse(Vector3(W / 2 - 2.6, 0, -2.6), 2.4, bleu.darkened(0.3)); for i in 3: postes.append([Vector3(-W / 2 + 2.4 + i * 3.7, 0, 2.7), PI, "stock"])
	postes.append([Vector3(-W / 2 + 0.7, 0, 1.6), PI / 2, "vente"])
	_dalles(-4.4, 4, Color(0.94, 0.97, 1.0), 2.2); _fond(bleu)
func _e_autos() -> void:
	H = 4.8; var chic: bool = soc == "c_auto2"; _murs(mat("carrelage", Color("e4e4e2") if chic else Color("b8bcc0"), 0.4, 0.14), _co(Color("23252a") if chic else Color("d8dde2"), 0.6)); var A := ["aventador", "mustang", "model3"] if chic else ["twingo2", "model3", "mustang"]; A = A.filter(func(m): return Auto.CAT.has(m))
	for i in 2 + int(rang.loc >= 2):
		var p := Vector3(-W / 2 + 2.6 + i * 3.8, 0, 0.6 - (i % 2) * 1.2); cyl(p + Vector3(0, 0.05, 0), 2.5, 0.1, _co(Color("111114") if chic else Color("f0f0f0"), 0.2)); anneau(p + Vector3(0, 0.05, 0), 2.46, 2.54, lum(Color(1.0, 0.86, 0.66) if chic else Color(0.5, 0.8, 1.0), 2.5)); Hangar.voiture(self, A[i % A.size()], p + Vector3(0, 0.1, 0), 0.5, true); mur(p + Vector3(0, 0.8, 0), Vector3(2.2, 1.7, 4.4), 0.5); lampe(p + Vector3(0, 3.6, 1.0), Color(1, 0.96, 0.9), 2.6, 6.0)
	_caisse(Vector3(-1.4, 0, -4.4), 3.4, Color("1a1a1e") if chic else Color("a8321c")); for i in 3: pose("modern_arm_chair_01", Vector3(-W / 2 + 0.9, 0, -4.4 + i * 1.2), PI / 2, 0.9)
	postes.append([Vector3(0.0, 0, 3.2), 0.0, "stock", [Vector3(0.0, 0, 3.4), Vector3(3.0, 0, 3.6), Vector3(-3.0, 0, 3.6)]]); postes.append([Vector3(2.6, 0, -2.4), 0.0, "vente"]); _dalles(-4.4, 4, Color(1.0, 0.96, 0.90) if chic else Color(0.94, 0.97, 1.0), 1.8); _fond(Color("d8b45a") if chic else Color("a8321c"))
func _e_depot() -> void:
	H = 5.6; _murs(mat("beton_sol", Color(1.8, 1.8, 1.78), 0.35, 0.5), mat("beton", Color(1.3, 1.31, 1.33), 0.35)); var or_ := _co(Color("d8761c"), 0.45, 0.3); var bl := _co(Color("1f4f8a"), 0.45, 0.3)
	var plein := clampf(Societes.C(soc).stock / maxf(1.0, Societes.reserve(soc)), 0.05, 1.0) if Empire.V().commerces[soc].a_moi else 0.6
	for r in 1 + mini(2, rang.stk + rang.loc):      # les grands rayonnages : plus la réserve est grande, plus il y en a ; plus elle est pleine, plus ils sont garnis
		var x := -W / 2 + 0.9 + r * 3.1
		for i in 4: for s in [-0.45, 0.45]: b(Vector3(x + s, 2.0, -4.6 + i * 2.6), Vector3(0.09, 4.0, 0.09), bl)
		for e in 3: for s in [-0.45, 0.45]: b(Vector3(x + s, 0.35 + e * 1.35, -0.7), Vector3(0.06, 0.12, 7.9), or_)
		for e in 3:
			b(Vector3(x, 0.42 + e * 1.35, -0.7), Vector3(0.95, 0.03, 7.8), mat("bois", Color(0.6, 0.48, 0.34), 1.2, 0.8))
			for i in 9: if g.randf() < plein: pose("cardboard_box_01" if g.randf() < 0.7 else "wooden_crate_01", Vector3(x, 0.44 + e * 1.35, -4.2 + i * 0.87), g.randf() * 0.4 - 0.2, 1.15, false)
		mur(Vector3(x, 1.5, -0.7), Vector3(1.0, 3.0, 7.9))
	for i in 1 + rang.mat: Hangar._chariot(self, Vector3(W / 2 - 1.6 - i * 1.6, 0, 3.6), PI + 0.3 * i)
	for i in 3: Hangar._palette(self, Vector3(1.6 + i * 1.3, 0, 0.4), 0.1 * i); for z in 2: pose("cardboard_box_01", Vector3(1.6 + i * 1.3, 0.15 + z * 0.45, 0.4), z * 0.3, 1.2, z == 0)
	_caisse(Vector3(W / 2 - 2.0, 0, -2.2), 2.6, Color("33506a")); pose("hand_truck", Vector3(0.6, 0, 3.0), 0.7)
	for i in 5: postes.append([Vector3(0.7 + i * 0.9, 0, 1.5), PI, "stock", [Vector3(0.6 + i * 1.1, 0, 1.5), Vector3(0.7 + i * 0.3, 0, -3.8 + i * 0.5), Vector3(1.4 + i * 0.9, 0, 2.4)]])
	_dalles(-4.6, 4, Color(0.92, 0.96, 1.0), 2.8); _fond(Color("d8761c"))
func _e_accueil() -> void:
	H = 3.8; var hotel: bool = soc == "c_hotel"; _murs(mat("marbre", Color("e8e0d2"), 0.4, 0.2) if hotel else mat("moquette", Color(1.0, 1.05, 1.1), 0.8, 0.95), mat("platre", Color("e6dccb") if hotel else Color("eef0f2"), 0.4, 0.9)); var bo := mat("bois", Color("5a3820") if hotel else Color("b8a48a"), 1.0, 0.35)
	_caisse(Vector3(-0.8, 0, -4.2), 5.0, Color("4a2e1c") if hotel else Color("1f3550")); b(Vector3(-0.8, 1.9, -L / 2 + 0.04), Vector3(5.4, 2.4, 0.06), bo)
	if hotel:
		for i in 24:
			b(Vector3(-2.9 + (i % 8) * 0.6, 1.3 + (i / 8) * 0.42, -L / 2 + 0.12), Vector3(0.42, 0.3, 0.12), _co(Color("2a1a10")))
			if g.randf() < 0.6: b(Vector3(-2.9 + (i % 8) * 0.6, 1.26 + (i / 8) * 0.42, -L / 2 + 0.19), Vector3(0.05, 0.14, 0.02), _co(Color("d8a840"), 0.3, 0.9))
	else:
		for i in 10: b(Vector3(-2.7 + (i % 5) * 0.95, 1.5 + (i / 5) * 0.75, -L / 2 + 0.09), Vector3(0.8, 0.6, 0.03), _co(Color("f4f4f2"))); b(Vector3(-2.7 + (i % 5) * 0.95, 1.58 + (i / 5) * 0.75, -L / 2 + 0.11), Vector3(0.72, 0.36, 0.01), _co(Color.from_hsv(g.randf(), 0.3, 0.6)))
	for s in 1 + int(rang.loc >= 1): var x := -W / 2 + 2.3 + s * (W - 4.6); pose("sofa_02" if hotel else "sofa_03", Vector3(x, 0, 3.4), PI, 1.0); pose("modern_coffee_table_01", Vector3(x, 0, 1.9), 0.0, 1.0); pose("modern_arm_chair_01", Vector3(x, 0, 0.6), 0.0, 0.95); carpette(self, Vector3(x, 0.015, 2.0), Vector2(3.4, 3.6), s, Color(0.9, 0.8, 0.7))
	if hotel: pose("Chandelier_01", Vector3(0, H - 1.0, 0.8), 0.0, 1.1, false); pose("vintage_grandfather_clock_01", Vector3(-W / 2 + 0.4, 0, -2.0), PI / 2)
	else:
		for i in 2: pose("metal_office_desk", Vector3(-W / 2 + 1.2, 0, -2.4 + i * 1.9), PI / 2, 0.9); pose("classic_laptop", Vector3(-W / 2 + 1.2, 0.72, -2.4 + i * 1.9), -PI / 2, 1.0, false)
	postes.append([Vector3(2.4, 0, 1.0), 0.0, "stock", [Vector3(1.2, 0, 1.4), Vector3(3.6, 0, -1.6), Vector3(0.2, 0, -1.4)]]); postes.append([Vector3(-2.6, 0, -1.8), 0.0, "route"]); postes.append([Vector3(3.4, 0, -1.2), 0.0, "vente"])
	_dalles(-4.4, 4, Color(1.0, 0.90, 0.76) if hotel else Color(0.95, 0.97, 1.0), 1.5); _fond(Color("8a5a24") if hotel else Color("1f3550"))
func _e_jeux() -> void:
	H = 3.6; _murs(mat("moquette", Color("2a2350"), 0.8, 0.95), _co(Color("18162a"), 0.7), _co(Color("30205a"), 0.5)); var n: int = 3 + int(rang.loc); pose("m:billard", Vector3(1.4, 0, 1.8), 0.0, 1.0); pose("m:babyfoot", Vector3(-1.8, 0, 2.2), PI / 2, 1.0)
	for i in n: pose("m:flipper", Vector3(-W / 2 + 0.75, 0, 2.6 - i * 1.15), PI / 2, 1.0); b(Vector3(-W / 2 + 0.04, 2.0, 2.6 - i * 1.15), Vector3(0.03, 0.5, 0.9), lum(Color.from_hsv(fmod(i * 0.23, 1.0), 0.7, 1.0), 1.6))
	pose("m:jukebox", Vector3(W / 2 - 0.5, 0, 3.4), -PI / 2, 1.0); for i in 2 + rang.mat: b(Vector3(W / 2 - 0.5, 0.9, 1.6 - i * 1.0), Vector3(0.7, 1.8, 0.75), _co(Color.from_hsv(fmod(0.55 + i * 0.17, 1.0), 0.7, 0.35), 0.4), true); b(Vector3(W / 2 - 0.87, 1.3, 1.6 - i * 1.0), Vector3(0.03, 0.5, 0.6), lum(Color.from_hsv(fmod(0.1 + i * 0.31, 1.0), 0.6, 1.0), 1.8))
	_caisse(Vector3(-1.2, 0, -3.8), 4.0, Color("30205a")); for i in 4: _frigo(Vector3(-2.9 + i * 0.98, 0, -L / 2 + 0.34))
	postes.append([Vector3(0, 0, -0.4), 0.0, "stock", [Vector3(-2.6, 0, 0.2), Vector3(3.4, 0, -0.6), Vector3(0.0, 0, -1.6)]]); postes.append([Vector3(3.2, 0, 3.2), PI, "route"])
	for q in [[Vector3(-3, 3.0, 1.5), Color(0.7, 0.3, 1.0)], [Vector3(3, 3.0, 1.5), Color(0.2, 0.6, 1.0)], [Vector3(0, 3.0, -2.5), Color(1.0, 0.4, 0.7)]]: lampe(q[0], q[1], 2.6, 7.0)
	_dalles(-4.0, 3, Color(1.0, 0.94, 0.96), 0.9); _fond(Color(0.8, 0.6, 1.0))
func _e_sport() -> void:
	_sport(); var garde: Array = []
	for q in gens:
		if q.get("role", "") == "" and not Empire.V().commerces[soc].a_moi or q.has("banc") or q.has("sac") or q.mv > 0: garde.append(q)
		else: q.n.queue_free()
	gens = garde; postes = [[pts.comptoir + Vector3(0, 0, -1.6), 0.0, "vente"], [Vector3(-W / 2 + 4.6, 0, -2.0), -PI / 2, "stock"], [Vector3(2.0, 0, 1.6), 0.0, "vente"], [Vector3(-1.0, 0, 3.0), 0.0, "stock"]]; _fond(Color("d83a2a"), 0.6)
