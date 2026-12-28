class_name Blason extends RefCounted
## Le nom, l'emblème et la couleur du gang : sur la carte, sur les drapeaux des quartiers pris, au téléphone, et sur le dos de ceux qui portent ses couleurs. Commun : V.blason {nom, logo, coul}.
const LOGOS := ["couronne", "crane", "eclair", "flamme", "pique", "dague", "etoile", "poing", "bijou", "ancre", "feuille", "arme"]
const COULS := ["Rouge", "Bordeaux", "Orange", "Moutarde", "Vert", "Bleu", "Marine", "Violet", "Rose", "Noir"]   # des tissus de Allure.TISSUS
static func neuf() -> Dictionary: return {"nom": "", "logo": "couronne", "coul": "Moutarde"}
static func B() -> Dictionary: return Empire.V().blason
static func nom() -> String: return B().nom if B().nom else "Le gang"
static func tissu(c := "") -> int:
	var k := c if c else str(B().coul)
	for i in Allure.TISSUS.size(): if Allure.TISSUS[i][0] == k: return i
	return 1
static func coul(c := "") -> Color: return Color(Allure.TISSUS[tissu(c)][1])
static func vive() -> Color: var c := coul(); return c.lightened(0.28) if c.v < 0.75 else c   # lisible sur la carte
static func changer(n: String, l: String, c: String) -> void:
	B().merge({"nom": n.strip_edges().left(22), "logo": l if l in LOGOS else "couronne", "coul": c if c in COULS else "Moutarde"}, true); Campagne.garder()
## porter ses couleurs : le haut de sa tenue
static func porter() -> bool:
	var m := Allure.moi(); if Allure.modele(m) == "": return false
	var L := Allure.lire(m); L[0] = 0 if porte() else tissu(); Allure.garder(Allure.modele(m) + "|" + Allure.ecrire(L) + Habits.ecrire(Habits.lire(m))); return true
static func porte() -> bool: return Allure.modele() != "" and Allure.lire(Allure.moi())[0] == tissu()

## l'écusson, dans un menu
class Ecusson extends Control:
	var logo := ""; var c := Color.WHITE
	func _init(l: String, k: Color, t := 84.0) -> void: logo = l; c = k; custom_minimum_size = Vector2(t, t); size_flags_vertical = Control.SIZE_SHRINK_CENTER; mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var s := custom_minimum_size.x; var P := PackedVector2Array(); for q in [[0.08, 0.06], [0.92, 0.06], [0.92, 0.55], [0.80, 0.76], [0.5, 0.96], [0.20, 0.76], [0.08, 0.55]]: P.append(Vector2(q[0], q[1]) * s)
		draw_colored_polygon(P, c); P.append(P[0]); draw_polyline(P, Color("f0dba4"), maxf(2.0, s * 0.035), true); draw_texture_rect(HudVille.icone(logo), Rect2(s * 0.25, s * 0.17, s * 0.5, s * 0.5), false, Color("fff6e0"))
## un mât et son drapeau, là où le quartier est à nous
static func drapeau() -> Node3D:
	var n := Node3D.new(); var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.035; y.bottom_radius = 0.05; y.height = 5.2; var fer := StandardMaterial3D.new(); fer.albedo_color = Color(0.16, 0.16, 0.17); fer.metallic = 0.8; fer.roughness = 0.4; m.mesh = y; m.material_override = fer; m.position.y = 2.6; n.add_child(m)
	var t := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(1.7, 1.1); p.orientation = PlaneMesh.FACE_Z; p.subdivide_width = 14; p.subdivide_depth = 4; t.mesh = p; var x := ShaderMaterial.new(); x.shader = load("res://shaders/drapeau.gdshader"); x.set_shader_parameter("coul", coul()); x.set_shader_parameter("logo", HudVille.icone(B().logo)); t.material_override = x; t.position = Vector3(0.9, 4.55, 0); n.add_child(t); return n
