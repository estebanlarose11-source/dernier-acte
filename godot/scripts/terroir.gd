class_name Terroir extends RefCounted
## Les endroits à découvrir dans la campagne et les montagnes : trois fermes, deux plantations et deux entrepôts cachés, un avion tombé, un labo, un camp de chasse.
## Ici le décor (posé par Dehors) et les listes ; ce qu'on y fait est dans nature.gd. Les terrains plats et les chemins viennent de tools/art/pays.py.
const S := {   # nom, caché ?, ce qu'on en dit sur la carte, bande qui garde, combien d'hommes
	"bergerie": {"n": "La bergerie des Crêtes", "mot": "Des moutons, une vieille maison, et Blandine qui voit tout de là-haut."},
	"mas": {"n": "Le mas des Genêts", "mot": "Des vaches, une grange pleine d’outils. Firmin connaît tous les chemins."},
	"val": {"n": "La ferme du Val", "mot": "Des poules, des vaches, et Odile qui se couche tard."},
	"herbe1": {"n": "La clairière", "cache": true, "d": "herbe", "garde": 2, "mot": "Une plantation au milieu des bois. Deux hommes la gardent."},
	"herbe2": {"n": "Les serres du ravin", "cache": true, "d": "herbe", "garde": 3, "mot": "Des serres qu’on ne voit que d’en haut."},
	"depot1": {"n": "L’entrepôt des Crêtes", "cache": true, "garde": 4, "mot": "Un hangar sans enseigne, des camions la nuit. Marchandise de contrebande."},
	"depot2": {"n": "Le dépôt du Bois noir", "cache": true, "garde": 4, "mot": "De l’alcool et des cigarettes jusqu’au plafond."},
	"epave": {"n": "L’avion tombé", "cache": true, "mot": "Il transportait quelque chose. Personne n’est venu le chercher."},
	"labo": {"n": "Le chalet du Loup", "cache": true, "d": "ecstasy", "garde": 3, "mot": "Une cabane qui fume tout le temps, même l’été."},
	"chasse": {"n": "Le camp de chasse", "mot": "Gaspard achète le gibier et vend des cartouches."}}
const TROUPEAUX := {"bergerie": [["mouton", 10, 0], ["poule", 4, 1]], "mas": [["vache", 6, 0], ["poule", 5, 1]], "val": [["vache", 4, 0], ["poule", 8, 1]]}      # bête, combien, dans quel enclos
const ENCLOS := {   # par ferme : [décalage x, z, demi-largeurs] ; le premier est clôturé
	"bergerie": [[-20, 14, 15, 13], [12, 6, 6, 5]], "mas": [[-20, 16, 16, 13], [16, 2, 6, 5]], "val": [[-20, -16, 16, 13], [8, 8, 7, 5]]}
static func coin_de(k: String, e: String) -> int: return 1 if e == "poule" else 0
static func dans_enclos(k: String, i: int, a: float, b: float) -> Vector3:
	var s: Array = Dehors.D.sites[k]; var q: Array = ENCLOS[k][i]; var x: float = s[0] + q[0] + (a * 2 - 1) * (q[2] - 1.4); var z: float = s[2] + q[1] + (b * 2 - 1) * (q[3] - 1.4); return Vector3(x, Dehors.terrain(x, z), z)
static func enclos_ok(k: String, e: String, p: Vector3) -> bool: var s: Array = Dehors.D.sites[k]; var q: Array = ENCLOS[k][coin_de(k, e)]; return absf(p.x - s[0] - q[0]) < q[2] - 0.7 and absf(p.z - s[2] - q[1]) < q[3] - 0.7
static func la(k: String, x := 0.0, z := 0.0) -> Vector3: var s: Array = Dehors.D.sites[k]; var p := Vector3(s[0] + x, 0, s[2] + z); p.y = Dehors.terrain(p.x, p.z); return p

# ───── le décor
static func batir(d: Dehors) -> void:
	var T: Dictionary = Dehors.D.sites
	_bergerie(d, T.bergerie[0], T.bergerie[2]); _mas(d, T.mas[0], T.mas[2]); _val(d, T.val[0], T.val[2]); _herbe1(d, T.herbe1[0], T.herbe1[2]); _herbe2(d, T.herbe2[0], T.herbe2[2])
	_depot(d, T.depot1[0], T.depot1[2], "depot1"); _depot(d, T.depot2[0], T.depot2[2], "depot2"); _epave(d, T.epave[0], T.epave[2]); _labo(d, T.labo[0], T.labo[2]); _chasse(d, T.chasse[0], T.chasse[2])
static func _pre(d: Dehors, k: String) -> void:   # l'enclos des bêtes, avec sa barrière ouverte d'un côté et son abreuvoir
	var s: Array = Dehors.D.sites[k]; var q: Array = ENCLOS[k][0]; var x: float = s[0] + q[0]; var z: float = s[2] + q[1]; var a: float = q[2]; var b: float = q[3]
	d.cloture([[x + a, z - 1.6], [x + a, z - b], [x - a, z - b], [x - a, z + b], [x + a, z + b], [x + a, z + 1.6]]); var y := Dehors.terrain(x, z + b - 1.6); var zinc := StandardMaterial3D.new(); zinc.albedo_color = Color(0.55, 0.57, 0.58); zinc.metallic = 0.7; zinc.roughness = 0.45; var eau := StandardMaterial3D.new(); eau.albedo_color = Color(0.08, 0.14, 0.15); eau.roughness = 0.05
	d.v.boite(d, Vector3(x, y + 0.25, z + b - 1.6), Vector3(2.6, 0.5, 0.9), zinc); d.v.boite(d, Vector3(x, y + 0.44, z + b - 1.6), Vector3(2.4, 0.14, 0.7), eau); for i in 2: d.pose("foin", x - a * 0.5 + i * 1.9, z - b + 1.8, PI / 2 + i * 0.2, 1, false)
static func malle(d: Dehors, k: String, x: float, z: float, o: Dictionary, t: String, m := "wooden_crate_01") -> void:   # quelque chose à fouiller
	if m: d._des([[m, 0, 0, x * 0.7, 1.15 if m == "wooden_crate_01" else 1.0]], x, z)
	d.malles.append([k, Vector3(x, Dehors.terrain(x, z), z), o, t])
static func caisse(d: Dehors, k: String, x: float, z: float) -> void: d._des([["wooden_crate_01", 0, 0, z * 0.9, 1.2], ["sac", 0.9, 0.5, 1.0]], x, z); d.caisses.append([k, Vector3(x, Dehors.terrain(x, z), z), S[k].d])
static func _bergerie(d: Dehors, x: float, z: float) -> void:
	d.maisonnette("cott", x + 24, z - 24, 0.0, "BERGERIE DES CRÊTES", "maison", 0.9); d.pose("grange", x - 18, z - 20, 0.0, 0.8); _pre(d, "bergerie"); d._tracteur(x + 6, z - 14, 2.2); d.pose("chien", x + 14, z - 8, 2.4, 1, false); d._mat_lampe(x + 8, z - 22)
	d._des([["barrel_03", -8, -12], ["barrel_03", -7.3, -12.3, 1.0], ["old_tyre", 2, -20, 0.4], ["hand_truck", -7.4, -14, 0.6], ["wooden_picnic_table", 20, -10, 0.4], ["planter_box_01", 30, -17], ["planter_box_01", 32, -17]], x, z); malle(d, "bergerie", x - 10, z - 11.6, {"outillage": 2, "bouteille": 3}, "Fouiller la caisse de la grange"); for q in [[34, 6], [36, 14], [-38, -8], [30, 24]]: d._un_arbre(x + q[0], z + q[1])
static func _mas(d: Dehors, x: float, z: float) -> void:
	d.maisonnette("ferme", x + 22, z - 24, 0.0, "MAS DES GENÊTS", "maison", 0.8); d.pose("grange", x - 18, z - 18, 0.0, 0.9); d.pose("silo", x - 34, z - 20); d.pose("silo", x - 34, z - 13.5); d.pose("chateau_eau", x + 34, z + 22); _pre(d, "mas"); d._tracteur(x + 2, z - 12, 0.8); d.pose("van", x + 30, z - 6, 2.0); d.pose("chien", x + 12, z - 8, 2.0, 1, false); d._mat_lampe(x + 4, z - 20)
	d._des([["barrel_03", -6.6, -11], ["hand_truck", -7.4, -9, 1.6], ["ladder_sectioned_01", -7.2, -12.4, 0.4], ["old_tyre", 5, -8], ["old_tyre", 5.6, -8.6, 1.0], ["wooden_picnic_table", 14, -14, 1.2], ["tool_cart", -5, -14, 0.6]], x, z); malle(d, "mas", x - 8.4, z - 7.4, {"outillage": 3, "bidon": 1}, "Fouiller les outils de la grange"); for i in 6: d.pose("foin", x + 2 + (i % 3) * 1.75, z + 24 + (i / 3) * 1.0, PI / 2, 1, i < 3)
	for q in [[36, 6], [-40, 2], [6, 34], [38, -20]]: d._un_arbre(x + q[0], z + q[1])
static func _val(d: Dehors, x: float, z: float) -> void:
	d.maisonnette("lemc", x + 20, z - 26, 0.0, "FERME DU VAL", "maison", 1.0); d.pose("grange", x - 20, z + 16, PI, 0.8); _pre(d, "val"); d.pose("cabane", x + 18, z + 12, -PI / 2); d.pose("epouvantail", x + 28, z + 4, 2.0, 1, false); d.pose("chateau_eau", x - 36, z + 12); d._tracteur(x + 4, z + 22, 2.6); d.pose("chien", x + 13, z - 12, 0.4, 1, false); d._mat_lampe(x + 8, z - 18)
	d._des([["barrel_03", -9, 12], ["barrel_03", -8.4, 12.5, 1.0], ["wooden_picnic_table", 26, -14, 0.2], ["planter_box_01", 14, -19], ["planter_box_01", 12, -19], ["old_tyre", -6, 20, 0.4]], x, z); malle(d, "val", x - 10.5, z + 9.0, {"bouteille": 6, "outillage": 1}, "Fouiller la réserve de vin"); for q in [[34, 14], [36, -8], [-38, -4], [10, 34]]: d._un_arbre(x + q[0], z + q[1])
static func _plants(d: Dehors, x: float, z: float, nx: int, nz: int) -> void:
	var A := []; for i in nx: for j in nz: var u := x + (i - nx / 2.0) * 1.9; var w := z + (j - nz / 2.0) * 1.9; A.append(Transform3D(Basis(Vector3.UP, i * 2.3 + j).scaled(Vector3.ONE * (1.35 + 0.45 * fposmod(sin(i * 12.9 + j * 78.2) * 43758.5, 1.0))), Vector3(u, Dehors.terrain(u, w), w)))
	for v in 2: d._serie(Materiel.mesh("plant_m%d" % (v + 1)), A.filter(func(q): return A.find(q) % 2 == v), 220.0)      # de vrais pieds adultes, les mêmes qu'à l'usine
static func _bois_autour(d: Dehors, x: float, z: float, r: float, n: int, trou: float) -> void:   # un rideau d'arbres, ouvert du côté du chemin
	for i in n: var a := i * TAU / n; if absf(angle_difference(a, trou)) > 0.45: d._un_arbre(x + cos(a) * (r + sin(i * 5.1) * 1.6), z + sin(a) * (r + cos(i * 3.7) * 1.6))
static func _herbe1(d: Dehors, x: float, z: float) -> void:
	_plants(d, x - 7, z - 5, 7, 8); d.pose("caravane", x + 12, z - 12, 0.5); d._brasero(x + 8, z - 4); caisse(d, "herbe1", x + 6, z - 12); caisse(d, "herbe1", x + 15, z - 5); malle(d, "herbe1", x + 9.4, z - 14.2, {"devises": 2, "mobile": 1}, "Fouiller la glacière"); d._des([["wooden_picnic_table", 5, -6.5, 0.4], ["bidon", 17, -9], ["bidon", 17.7, -9.3, 1.0], ["barrel_03", 1, -17]], x, z); _bois_autour(d, x, z, 24.0, 20, 0.95)
static func _herbe2(d: Dehors, x: float, z: float) -> void:
	for i in 2: d._serre(x - 14 + i * 10.5, z + 2, 0, 20)
	d.pose("caravane", x + 13, z + 12, 1.8); d.pose("cabane", x + 15, z - 1, -PI / 2); d._brasero(x + 7, z + 9); caisse(d, "herbe2", x + 7, z + 2.5); caisse(d, "herbe2", x + 8.4, z + 5.5); malle(d, "herbe2", x + 9, z - 10, {"devises": 3, "tablette": 1}, "Fouiller la caisse des ouvriers"); d._des([["bidon", 5.4, -9], ["bidon", 6.1, -9.2, 2.0], ["wooden_picnic_table", 9.5, 12, 0.3], ["hand_truck", 6, 0, 1.0]], x, z); _bois_autour(d, x, z, 25.0, 18, -0.9)
static func _depot(d: Dehors, x: float, z: float, k: String) -> void:
	var un := k == "depot1"; d.pose("hangar", x - 6, z - 16, 0.0, 1.1); d.pose("van", x + 12, z - 4, 2.4 if un else 0.7); d.cloture([[x - 26, z + 20], [x - 26, z - 26], [x + 26, z - 26], [x + 26, z + 2]], 2.4, true); d._mat_lampe(x - 14, z - 3); d._mat_lampe(x + 9, z - 14); d._brasero(x + 3, z + 6)
	for q in [[-20, 9.4, 1.57, 1], [-20, 12.6, 1.57, 2], [-20, 2, 1.57, 3], [-20, 5.5, 1.57, 0]]: d.pose("conteneur%d" % q[3], x + q[0], z + q[1], q[2])
	d.pose("conteneur2", x - 20, z + 3.7, 1.57, 1, true, Dehors.terrain(x - 20, z + 3.7) + 2.6); d._des([["wooden_crate_01", -11.5, -4, 0.2, 1.2], ["wooden_crate_01", -13, -4.4, 1.1, 1.2], ["barrel_03", 8, -8], ["barrel_03", 8.7, -8.3, 1.0], ["hand_truck", -3, -3.6, 0.6], ["old_tyre", 22, -8], ["old_tyre", 22.6, -8.5, 1.0], ["wooden_picnic_table", 7, 9, 0.6], ["concrete_road_barrier", 22, 8, 0.4]], x, z)
	malle(d, k, x - 7, z - 3.4, {"mobile": 4, "tablette": 2} if un else {"whisky": 8, "champagne": 4}, "Ouvrir une caisse : téléphones" if un else "Ouvrir une caisse : alcool"); malle(d, k, x - 4.8, z - 4.0, {"ordinateur": 3} if un else {"cartouche": 10}, "Ouvrir une caisse : ordinateurs" if un else "Ouvrir une caisse : cigarettes"); malle(d, k, x - 14, z + 4, {"parfum": 4, "sac_luxe": 2} if un else {"cigares": 3, "grand_cru": 1}, "Ouvrir une caisse : luxe" if un else "Ouvrir une caisse : cigares"); malle(d, k, x - 16.2, z + 11, {"devises": 4}, "Fouiller le conteneur : des liasses")
static func _epave(d: Dehors, x: float, z: float) -> void:
	var y := Dehors.terrain(x, z); var a := MeshInstance3D.new(); a.mesh = Dehors.MES.avion; a.transform = Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, 0.20) * Basis(Vector3.BACK, 0.24), Vector3(x, y - 0.35, z)); a.visibility_range_end = 900.0; d.add_child(a); d.v.mur(Vector3(x, y + 1, z), Vector3(2.4, 3, 8.5), 0.7)
	var brule := StandardMaterial3D.new(); brule.albedo_color = Color(0.045, 0.035, 0.03); brule.roughness = 1.0; for i in 9: var q := Vector3(x - 3.0 - i * 2.1 + sin(i * 2.7), 0, z - 4.0 - i * 2.3); d.v.boite(d, Vector3(q.x, Dehors.terrain(q.x, q.z) + 0.10, q.z), Vector3(0.5 + 0.3 * (i % 3), 0.2, 0.9 - 0.2 * (i % 2)), brule, i * 1.3)
	malle(d, "epave", x + 4.6, z + 3.4, {"pieces_or": 2, "devises": 4}, "Ouvrir la mallette de l’avion"); malle(d, "epave", x - 5.6, z - 2.6, {"diamants": 1}, "Fouiller le sac du pilote", "sac"); d._des([["wooden_crate_01", 6.4, -2, 0.8, 1.1], ["sac", 3.4, 5.6, 0.6], ["bidon", -8, 3, 1.0]], x, z)
static func _labo(d: Dehors, x: float, z: float) -> void:
	d.pose("cabane", x - 6, z - 8, 0.0, 1.25); d.pose("cabane", x + 4, z - 10, 0.0, 1.0); d.pose("caravane", x + 13, z - 2, 2.0); d._brasero(x + 2, z + 2); d._mat_lampe(x - 1, z - 3); caisse(d, "labo", x + 8.6, z - 6.4); caisse(d, "labo", x - 11.5, z - 3); malle(d, "labo", x - 1, z - 7.4, {"medicament": 12, "devises": 2}, "Fouiller le carton de cachets"); for i in 8: d.pose("bidon", x - 14 + (i % 4) * 0.7, z - 9 + (i / 4) * 0.7, i, 1, i < 1)
	d._des([["barrel_03", -13, 0], ["barrel_03", -12.3, 0.4, 1.0], ["wooden_picnic_table", 6, 5, 0.6], ["hand_truck", 7, -4.4, 0.6]], x, z); _bois_autour(d, x, z, 22.0, 16, 1.2)
static func _chasse(d: Dehors, x: float, z: float) -> void:
	d.pose("cabane", x - 6, z - 10, 0.0, 1.4); d.pose("caravane", x + 12, z - 8, 0.4); d.pose("chien", x - 1, z - 2, 0.6, 1, false); d._brasero(x + 4, z + 1); d._mat_lampe(x - 12, z - 4); d._des([["wooden_picnic_table", 5, -4, 0.3], ["wooden_crate_01", -1.4, -7, 0.3, 1.1], ["barrel_03", -11.5, -6], ["old_tyre", 15, -2], ["foin", -14, 4, 0.4]], x, z); _bois_autour(d, x, z, 27.0, 12, 1.2)
	# le portique où l'on pend le gibier, et une biche dessus
	var bois := d._bois(Color(0.42, 0.33, 0.25)); var y := Dehors.terrain(x - 14, z - 1); for s in [-1.4, 1.4]: d.v.boite(d, Vector3(x - 14 + s, y + 1.3, z - 1), Vector3(0.14, 2.6, 0.14), bois)
	d.v.boite(d, Vector3(x - 14, y + 2.6, z - 1), Vector3(3.2, 0.14, 0.14), bois); var b := Gibier.corps("lievre"); for i in 3: var q := Gibier.corps("lievre"); q.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2 + 0.1), Vector3(x - 14.8 + i * 0.75, y + 2.15, z - 1)); q.visibility_range_end = 120.0; d.add_child(q)
	b.free()
