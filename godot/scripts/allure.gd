class_name Allure extends RefCounted
## Ton personnage : tête, peau, cheveux, haut, bas, taille, carrure. Une allure est un petit texte, « Male_Adult_18|#haut.bas.peau.cheveux.taille.carrure » : il part tel quel chez les amis.
const TETES := {false: ["Meshy_Male_Hugo", "Meshy_Male_Malik", "Meshy_Male_Leo", "Male_Adult_18", "Male_Adult_04", "Male_Adult_13", "Male_Adult_10", "Male_Adult_05", "Male_Adult_08", "Male_Adult_01", "Male_Adult_20", "Male_Adult_02", "Male_Adult_11", "Male_Adult_14", "Male_Adult_17", "Business_Male_01", "Business_Male_03", "Business_Male_06", "Business_Male_07"],
	true: ["Meshy_Female_Jade", "Meshy_Female_Awa", "Meshy_Female_Chloe", "Female_Adult_13", "Female_Adult_09", "Female_Adult_04", "Female_Adult_01", "Female_Adult_08", "Female_Adult_11", "Female_Adult_15", "Female_Adult_05", "Female_Adult_02", "Business_Female_01"]}
const TISSUS := [["D’origine", ""], ["Noir", "17181b"], ["Gris", "6d7178"], ["Blanc", "dcdcd8"], ["Rouge", "a01c1c"], ["Bordeaux", "4e141d"], ["Orange", "c9601c"], ["Moutarde", "b98a24"], ["Vert", "2f6a3c"], ["Kaki", "59603c"], ["Bleu", "2350a0"], ["Marine", "18233f"], ["Violet", "56308a"], ["Rose", "cf6f98"], ["Beige", "b79f7c"], ["Marron", "5b3b25"]]
const PEAUX := [["D’origine", ""], ["Très claire", "e6b89c"], ["Claire", "d9a585"], ["Dorée", "cf9a6c"], ["Mate", "b57f55"], ["Brune", "8d5a3a"], ["Foncée", "643d28"], ["Très foncée", "402519"]]
const CHEVEUX := [["D’origine", ""], ["Noirs", "15110f"], ["Bruns", "35211a"], ["Châtains", "644127"], ["Blonds", "b8925a"], ["Platine", "d8cbb0"], ["Roux", "94431c"], ["Gris", "85868a"], ["Rouges", "a01b26"], ["Bleus", "245a9e"], ["Verts", "2f7f4a"], ["Roses", "c8508c"]]
const LISTES := [TISSUS, TISSUS, PEAUX, CHEVEUX]
const ZERO := [0, 0, 0, 0, 5, 5]              # taille et carrure : de 0 à 10, 5 = normal
static var _z := {}
static var _sh: Shader

static func lire(code: String) -> Array:
	var r := ZERO.duplicate(); if not "#" in code: return r
	var L := code.get_slice("#", 1).get_slice("~", 0).split("."); for i in mini(6, L.size()): r[i] = clampi(int(L[i]), 0, 10 if i > 3 else LISTES[i].size() - 1)
	return r
static func ecrire(L: Array) -> String: return "#" + ".".join(L.map(func(x): return str(int(x))))
static func moi() -> String: return str(Reglages.v.get("moi", ""))
static func modele(a := "") -> String: var x := (a if a else moi()).get_slice("|", 0); return x if x in TETES[false] or x in TETES[true] else ""
static func code(a := "") -> String: var x := a if a else moi(); return ecrire(lire(x)) + Habits.ecrire(Habits.lire(x)) if "#" in x else ""
## ce qui reste de toi quand tu portes une autre tenue : la peau, les cheveux, la taille
static func corps(a := "") -> String:
	var c := code(a); if c == "": return ""
	var L := lire(c); L[0] = 0; L[1] = 0; return ecrire(L)
static func hasard(femme: bool) -> String:
	return TETES[femme].pick_random() + "|" + ecrire([randi() % TISSUS.size(), randi() % TISSUS.size(), randi() % PEAUX.size() if randf() < 0.6 else 0, randi() % 8 if randf() < 0.8 else randi() % CHEVEUX.size(), randi_range(2, 8), randi_range(2, 8)])
static func garder(a: String) -> void: Reglages.v.moi = a; Reglages.v.femme = "Female" in a; Reglages.garder()
## habille un personnage : couleurs sur ses vêtements et sa peau, puis sa taille
static func poser(p: Node, mod: String, coul: String, image: Texture2D = null) -> void:
	var L := lire(coul); if _z.is_empty(): _z = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones.json"))
	var s: Node3D = p.get_child(0) if p.get_child_count() else null
	if s: var h: float = 1.0 + (L[4] - 5) * 0.012; var l: float = h * (1.0 + (L[5] - 5) * 0.022); s.scale = Vector3(l, h, l)
	if "~" in coul and image == null: Habits.vetir(p, mod, coul); return
	if L.slice(0, 4) == [0, 0, 0, 0] or not _z.has(mod): return
	if _sh == null: _sh = load("res://assets/teinte.gdshader")
	for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null: continue
		for k in m.mesh.get_surface_count():
			var a := m.get_active_material(k) as BaseMaterial3D; if a == null: continue
			var x := ShaderMaterial.new(); x.shader = _sh; x.set_shader_parameter("tex", image if image else a.albedo_texture); x.set_shader_parameter("nor", a.normal_texture); x.set_shader_parameter("zones", load("res://assets/persos/zones/%s.png" % mod)); x.set_shader_parameter("coupe", 0.5 if a.transparency else 0.0)
			for i in 4:
				var n: String = ["haut", "bas", "peau", "cheveux"][i]; var q: Array = _z[mod][n]; x.set_shader_parameter("m_" + n, Vector3(q[0], q[1], q[2])); if L[i] == 0: continue
				var c := Color(LISTES[i][L[i]][1]).srgb_to_linear(); x.set_shader_parameter(n, Vector4(c.r, c.g, c.b, 1.0))
			m.set_surface_override_material(k, x)
