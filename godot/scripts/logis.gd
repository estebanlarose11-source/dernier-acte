class_name Logis extends Piece
## L'intérieur d'un logement à acheter. La porte est au sud, les fenêtres au nord, avec une vraie photo de Valmère derrière les vitres.
## Ce qui se voit dépend de trois choses : le logement, l'état des travaux (0 dans son jus, 1 meublé, 2 refait à neuf) et ce que le gang y cache.
const PLANS := {   # largeur, longueur, hauteur ; chambre [largeur, profondeur] au sud-ouest ; fenêtres [x, largeur, hauteur, bas] ; vue ; cuisine (longueur)
	"b_studio": {"W": 6.4, "L": 7.6, "H": 3.2, "ch": [], "f": [[-1.2, 1.5, 1.35, 0.95], [1.5, 0.9, 1.35, 0.95]], "vue": "rue", "cu": 2.4},
	"b_deux": {"W": 8.8, "L": 9.6, "H": 3.2, "ch": [3.5, 4.0], "f": [[-2.3, 1.5, 1.5, 0.85], [0.9, 1.5, 1.5, 0.85]], "vue": "toits", "cu": 3.0},
	"b_loft": {"W": 12.0, "L": 12.0, "H": 4.6, "ch": [], "f": [[-4.0, 3.0, 2.9, 0.9], [0.0, 3.0, 2.9, 0.9], [4.0, 3.0, 2.9, 0.9]], "vue": "toits", "cu": 4.2},
	"b_bourg": {"W": 11.0, "L": 11.6, "H": 3.7, "ch": [4.4, 4.8], "f": [[-3.6, 1.3, 2.6, 0.12], [-0.4, 1.3, 2.6, 0.12], [2.8, 1.3, 2.6, 0.12]], "vue": "toits", "cu": 3.6},
	"b_villa": {"W": 13.4, "L": 12.0, "H": 3.6, "ch": [4.8, 5.0], "f": [[-2.6, 6.6, 2.6, 0.06], [4.2, 3.6, 2.6, 0.06]], "vue": "jardin", "cu": 4.2},
	"b_pent": {"W": 15.6, "L": 12.2, "H": 3.9, "ch": [5.2, 5.2], "f": [[-3.9, 7.4, 3.3, 0.04], [3.9, 7.4, 3.3, 0.04]], "vue": "ville", "cu": 4.8}}
var k := ""
var W := 8.0
var L := 9.0
var H := 2.7
var deco := 0
var role := "logement"
var nuit := 0.0
var visite := false
var st := ""                   # l’intérieur choisi (Styles.S), ce qu’il contient, et les retouches
var S := {}
var ret := {}
var mil := ""                  # ce qui trône au milieu
var jeux: Array = []           # les machines à sous de la maison (comme Casino.jeux)
var vivants: Array = []        # ce qui bouge (Ecrin.animer)
var peur := false
var pts := {}
var agent: Perso               # la dame de l'agence, pendant une visite
var stock := Node3D.new()      # les rayonnages et ce qu'il y a dessus
var _im := 0
var _t := 0.0

func _init(id: String, nuit0: float, b0: Dictionary, vis := false) -> void:
	super._init(); Maison.charger(); k = id; nuit = nuit0; visite = vis; deco = clampi(int(b0.get("deco", 0)), 0, 2); role = b0.get("role", "logement"); st = str(b0.get("style", "")); if not Styles.S.has(st): st = ""
	S = Styles.S[st] if st else {}; ret = b0.get("ret", {}) if b0.get("ret") is Dictionary else {}; if st: deco = 2
	mil = Styles.milieu(k, b0); var C: Dictionary = PLANS[k]; W = C.W; L = C.L; H = C.H
	o = Vector3(0, -1000, 0); position = o; g.seed = hash(k); env.ambient_light_energy = lerpf(0.62, 0.44, nuit) * (1.5 if st in ["gamer", "noir", "boite"] else 1.0); env.ambient_light_color = Color(0.93, 0.92, 0.92).lerp(Color(0.95, 0.88, 0.80), nuit)
	pts = {"entree": Vector3(0, 0, L / 2 - 1.3), "sortie": Vector3(0, 0, L / 2 - 0.5)}
	_boite(C); _fenetres(C); _salon(); _cuisine(C.cu); _chambre(C.ch); _grande_table(); _milieu(); _entree(); _hall(C.ch); _lumieres(); _coffret(); add_child(stock); add_child(mes_montres); finir(); ranger(b0)
	if visite: agent = Perso.new("Business_Female_03"); add_child(agent); agent.equiper(null); agent.position = Vector3(-0.95, 0, L / 2 - 2.6) if C.ch.is_empty() else Vector3(1.0, 0, L / 2 - 2.7); agent.rotation.y = 0.35
## les matières de chaque logement
func _m(q: String) -> Material:
	if S.has(q) or ret.has(q) and int(ret[q]) >= 0:   # l’intérieur choisi, et par-dessus les retouches
		var x: Array = Styles.RET[q][1][clampi(int(ret[q]), 0, 6)][1] if ret.has(q) and Styles.RET.has(q) else S[q]; return mat(x[0], Color(x[1]), x[2], x[3], x[4] if x.size() > 4 else 0.0)
	var neuf := deco == 2; var use := Color(0.80, 0.77, 0.70) if deco == 0 else Color.WHITE
	match q:
		"mur": return {"b_studio": mat("papier_peint", Color(0.80, 0.74, 0.60) if deco == 0 else Color(0.76, 0.82, 0.80), 0.5), "b_deux": mat("platre", Color(0.90, 0.87, 0.80) * use, 0.4), "b_loft": mat("brique", Color(0.95, 0.86, 0.80), 0.42), "b_bourg": mat("platre", Color(0.93, 0.91, 0.86) * use, 0.35), "b_villa": mat("platre", Color(0.95, 0.94, 0.91) * use, 0.3), "b_pent": mat("platre", (Color(0.36, 0.38, 0.42) if neuf else Color(0.90, 0.90, 0.90)) * use, 0.3)}[k]
		"sol": return {"b_studio": mat("lino", Color(0.80, 0.76, 0.66), 0.5, 0.55) if deco == 0 else mat("parquet", Color(0.92, 0.84, 0.72), 0.45, 0.4), "b_deux": mat("parquet", Color(0.86, 0.78, 0.68) * use, 0.45, 0.45), "b_loft": mat("beton_sol", Color(0.80, 0.80, 0.80), 0.3, 0.35 if neuf else 0.7), "b_bourg": mat("parquet", Color(0.74, 0.60, 0.46) * use, 0.5, 0.28 if neuf else 0.45), "b_villa": mat("marbre", Color(0.92, 0.89, 0.84) * use, 0.35, 0.16), "b_pent": mat("marbre_noir" if neuf else "marbre", Color(0.42, 0.42, 0.46) if neuf else Color(0.90, 0.90, 0.92), 0.35, 0.12)}[k]
		"bois": return mat("bois", [Color(0.62, 0.50, 0.38), Color(0.74, 0.58, 0.42), Color(0.34, 0.23, 0.17)][deco], 0.6, 0.45)
		"facade": return mat("", [Color(0.82, 0.80, 0.74), Color(0.90, 0.90, 0.88), Color(0.12, 0.13, 0.15)][deco], 1, [0.6, 0.35, 0.16][deco])
		"plan": return mat("", Color(0.55, 0.50, 0.44), 1, 0.5) if deco == 0 else mat("marbre_noir" if deco == 1 else "marbre", Color(0.9, 0.9, 0.9), 0.5, 0.14)
		"tissu": return mat("rideau", {"b_studio": Color(0.45, 0.52, 0.60), "b_deux": Color(0.62, 0.46, 0.36), "b_loft": Color(0.30, 0.32, 0.34), "b_bourg": Color(0.42, 0.14, 0.14), "b_villa": Color(0.80, 0.76, 0.68), "b_pent": Color(0.22, 0.24, 0.30)}[k], 0.8, 1.0)
		"cuir": return mat("", Color(0.80, 0.76, 0.69), 1, 0.6) if deco == 2 and k in ["b_villa", "b_pent"] else (mat("cuir", Color(0.16, 0.11, 0.09), 0.9, 0.4) if deco == 2 else _m("tissu"))
	return mat("", Color.WHITE)
func teinte_led(i: int) -> Color: return Color(S.led[i]) if S.has("led") else (Color(1.0, 0.72, 0.42) if i == 0 else Color(1.0, 0.45, 0.30))
func _cadre() -> String: return "fancy_picture_frame_01" if S.is_empty() or st in ["chic", "or", "casino", "signature"] else "hanging_picture_frame_01"
func _tapis(p: Vector3, t: Vector2) -> void:
	var C: Dictionary = S; var pe: bool = C.get("motif", false) or C.is_empty() and k in ["b_bourg", "b_deux"]; var c := Color(C.tapis) if C.has("tapis") else Color.WHITE; carpette(self, p + Vector3(0, 0.004, 0), t, 0 if pe else 1, c.lerp(Color.WHITE, 0.35))
func _acier() -> Material: return mat("", Color(0.74, 0.75, 0.78), 1, 0.22, 0.95)
func _noir() -> Material: return mat("", Color(0.05, 0.05, 0.06), 1, 0.4)
func _or() -> Material: return _m("acc") if S.has("acc") else mat("laiton", Color(0.95, 0.80, 0.50), 0.6, 0.25, 1.0)
func _coin(n: String, p: Vector3, r: float) -> Vector3:   # un meuble, le dos contre un mur
	var a := Maison.mesh(n).get_aabb(); var q := p + Basis(Vector3.UP, r) * Vector3(0, 0, -a.position.z + 0.02); pose(n, q, r); return q

# ───── murs, fenêtres
func _boite(C: Dictionary) -> void:
	var m := _m("mur"); b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), _m("sol")); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), mat("plafond" if k != "b_loft" else "beton", (Color(0.94, 0.93, 0.90) if st not in ["gamer", "boite", "noir"] else Color(0.24, 0.24, 0.28)) if deco else Color(0.80, 0.77, 0.70), 0.3))
	cloison(Vector2(-W / 2, -L / 2), Vector2(-W / 2, L / 2), 0, H, m); cloison(Vector2(W / 2, -L / 2), Vector2(W / 2, L / 2), 0, H, m); cloison(Vector2(-W / 2, L / 2), Vector2(W / 2, L / 2), 0, H, m)
	var tr := []; for f in C.f: tr.append([f[0] + W / 2, f[1], f[2] + f[3], f[3]])
	cloison(Vector2(-W / 2, -L / 2), Vector2(W / 2, -L / 2), 0, H, m, tr); mur(Vector3(0, H / 2, -L / 2 - 0.1), Vector3(W, H, 0.2))
	var pl := _m("bois") if k in ["b_deux", "b_villa"] else mat("", Color(0.92, 0.91, 0.88) if k != "b_loft" else Color(0.14, 0.14, 0.15), 1, 0.5)
	for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.075), 0.06, 0), Vector3(0.03, 0.12, L), pl)
	b(Vector3(0, 0.06, L / 2 - 0.075), Vector3(W, 0.12, 0.03), pl)
	if S.has("led"): Ecrin.bandes(self)
	if S.get("moulures", false) and k != "b_loft": Ecrin.moulures(self)
	elif k == "b_bourg":   # corniche, soubassement et cheminée
		var bl := mat("", Color(0.95, 0.94, 0.90), 1, 0.5)
		for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.12), H - 0.08, 0), Vector3(0.14, 0.16, L), bl); b(Vector3(s * (W / 2 - 0.08), 0.95, 0), Vector3(0.05, 0.05, L), bl)
		b(Vector3(0, H - 0.08, -L / 2 + 0.12), Vector3(W, 0.16, 0.14), bl); b(Vector3(0, H - 0.08, L / 2 - 0.12), Vector3(W, 0.16, 0.14), bl)
	if k == "b_loft":   # poutres et poteaux d'acier
		for i in 4: b(Vector3(0, H - 0.18, -L / 2 + 1.6 + i * (L - 3.2) / 3.0), Vector3(W, 0.30, 0.16), mat("metal", Color(0.22, 0.22, 0.24), 0.6, 0.6, 0.6))
		for s in [-1.0, 1.0]: cyl(Vector3(s * 1.9 - 0.2, H / 2, -0.6), 0.09, H, mat("metal", Color(0.24, 0.24, 0.26), 0.6, 0.6, 0.6)); mur(Vector3(s * 1.9 - 0.2, 1.2, -0.6), Vector3(0.2, 2.4, 0.2))
		cyl(Vector3(W / 2 - 0.5, H - 0.6, 0), 0.20, L - 0.3, _acier(), Basis(Vector3.RIGHT, PI / 2))
func _fenetres(C: Dictionary) -> void:
	var z := -L / 2; var cadre := mat("", Color(0.10, 0.10, 0.11) if k in ["b_loft", "b_villa", "b_pent"] else Color(0.93, 0.92, 0.89), 1, 0.4)
	for f in C.f:
		var c := Vector3(f[0], f[3] + f[2] / 2, z); var w: float = f[1]; var h: float = f[2]; var n := maxi(2, roundi(w / 1.25)); var ep := 0.05
		for i in n + 1: b(c + Vector3(-w / 2 + w * i / n, 0, 0), Vector3(ep, h, 0.09), cadre)
		for y in [-h / 2, h / 2] + ([0.0, -h / 4, h / 4] if k == "b_loft" else ([h * 0.22] if k == "b_bourg" else [])): b(c + Vector3(0, y, 0), Vector3(w + 0.05, ep, 0.09), cadre)
		b(c, Vector3(w, h, 0.012), Logis.verre())
		if f[3] > 0.5: b(Vector3(f[0], f[3] - 0.02, z + 0.12), Vector3(w + 0.2, 0.04, 0.24), cadre)
		if deco >= 1 and k != "b_loft":   # rideaux
			var y := H - 0.14; b(Vector3(f[0], y, z + 0.16), Vector3(w + 1.0, 0.03, 0.03), _or() if deco == 2 else cadre); var bas = 0.05 if f[3] < 0.5 or deco == 2 else f[3] - 0.25
			for s in [-1.0, 1.0]: for i in 5: b(Vector3(f[0] + s * (w / 2 + 0.02 + i * 0.075), (y + bas) / 2, z + 0.16 + (0.03 if i % 2 else 0.0)), Vector3(0.08, y - bas, 0.05), _m("tissu"))
		if nuit < 0.8: var l := lampe(Vector3(f[0], minf(c.y, 2.0), z + 1.0), Color(0.86, 0.92, 1.0), 1.7 * (1.0 - nuit) * minf(1.6, w / 2.0), 6.5 + w * 0.5); l.light_specular = 0.1
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); var pr: bool = C.vue == "ville"; q.size = Vector2(32, 18) if pr else Vector2(46, 25.9); m.mesh = q; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = Piece.img("%s_%s" % [C.vue, "nuit" if nuit > 0.5 else "jour"]); a.albedo_color = Color.WHITE * (1.35 if nuit > 0.5 else 1.35); m.material_override = a
	m.position = Vector3(0, {"rue": 3.4, "toits": 0.9, "jardin": 2.6, "ville": 0.9}[C.vue], z - (7.0 if pr else 11.0)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
static func verre() -> StandardMaterial3D:
	if not mats.has("vitre_l"): var a := StandardMaterial3D.new(); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0.02, 0.03, 0.04, 0.10); a.roughness = 0.06; a.metallic_specular = 0.35; a.cull_mode = BaseMaterial3D.CULL_DISABLED; mats.vitre_l = a
	return mats.vitre_l

# ───── le salon : à l'ouest, sous les fenêtres
func _salon() -> void:
	var S_ := self.S
	var z := -L / 2 + (2.1 if L < 10 else 3.0); var x := -W / 2; var ec := 2.75 if W < 9 else 3.7; var S := Vector3(x + ec, 0, z); pts.canape = S
	pts.debout = S + Vector3(1.1, 0, 0.2)
	if deco == 0:
		pose("sofa_02", S, -PI / 2); pose("wooden_crate_01", S + Vector3(-1.1, 0, 0), 0.2); pose("wooden_crate_01", Vector3(x + 0.45, 0, z), PI / 2); pose("Television_01", Vector3(x + 0.42, 0.35, z), PI / 2, 1, false)
		for q in [[0.42, 0.0, 0.1], [0.98, 0.0, 1.35], [0.44, 0.34, -0.25]]: pose("cardboard_box_01", Vector3(x + q[0], q[1], z + 1.12), q[2], 1, false)
		pts.assise = 0.42; _offrir("herbe", "wooden_crate_01", S + Vector3(-1.1, 0, 0), 0.2); return
	var gr := W > 9; _tapis(Vector3(S.x - 1.0, 0, z), Vector2(2.7, 4.0) if gr else Vector2(2.0, 3.0)); pts.assise = 0.44
	if S_.has("fond"): Ecrin.fond(self, S_.fond, x + 0.06, z, 3.6 if gr else 2.9)
	_canape(S, 2.8 if gr else 2.0); pose("modern_coffee_table_01" if deco == 2 else "CoffeeTable_01", S + Vector3(-1.35, 0, 0), 0.0 if deco == 2 else PI / 2)
	var tb := "modern_coffee_table_01" if deco == 2 else "CoffeeTable_01"; for q in [["cocaine", 0.11], ["herbe", -0.36]]: _offrir(q[0], tb, S + Vector3(-1.35 + (0.0 if q[1] > 0 else 0.05), 0, q[1]), PI / 2)
	if S_.has("mur"): Ecrin.meuble_tele(self, Vector3(x, 0, z), 2.6 if gr else 1.9)
	else: pose("modern_wooden_cabinet", Vector3(x + 0.38, 0, z), PI / 2)
	_tele(Vector3(x + (0.12 if not S_.has("fond") else 0.20), 1.45, z), 1.5 if gr else 1.1)
	if not S_.has("mur"): pose("ceramic_vase_01", Vector3(x + 0.38, 0.68, z + 0.95), 0, 1, false); Ecrin.arbre(self, Vector3(x + 0.5, 0, z - (1.85 if gr else 1.5)), 1.4)
	if gr: pose("mid_century_lounge_chair" if k != "b_bourg" else "ArmChair_01", S + Vector3(-1.5, 0, 2.1), PI - 0.35); pose("biblio", Vector3(x + 0.28, 0, z + 2.28), PI / 2); pose("biblio", Vector3(x + 0.28, 0, z + 3.24), PI / 2)
	var np: int = S_.get("plantes", 0)   # des plantes, plus ou moins selon l’intérieur
	for i in mini(np, 9): var q: Array = [[x + 0.45, -L / 2 + 0.45, 1.9], [W / 2 - 0.5, L / 2 - 0.5, 1.9], [S.x + 0.85, -L / 2 + 0.45, 1.4], [x + 0.45, z + 1.52, 1.3], [-1.05, L / 2 - 0.45, 1.7], [0.35, -L / 2 + 0.45, 1.5], [W * 0.22, -L / 2 + 0.45, 1.9], [-W * 0.27, -L / 2 + 0.45, 2.1], [W * 0.31, -L / 2 + 0.45, 1.6]][i]; if (gr or i in [0, 3, 2]) and Vector2(q[0], q[1] - L / 2).length() > 1.0: Ecrin.arbre(self, Vector3(q[0], 0, q[1]), q[2] * (0.85 if not gr else 1.0))
	if deco == 2:
		pose("throw_pillows_01", S + Vector3(0.12, 0.44, -0.75), -PI / 2, 0.9, false); b(Vector3(x + 0.075, H - 0.25, z), Vector3(0.02, 0.03, 4.0 if gr else 2.6), lum(Color(1.0, 0.78, 0.52), 4.0)); lampe(Vector3(x + 0.5, H - 0.5, z), Color(1.0, 0.76, 0.5), 1.0, 4.0)
		if gr: pose("horse_statue_01", Vector3(x + 0.38, 0.68 if not S_.has("mur") else 0.574, z - 0.95), PI / 2, 1.8, false); pose("marble_bust_01", _socle(Vector3(S.x + 0.9, 0, -L / 2 + 0.55)), 0.3, 1.1, false)
	for i in (3 if gr else 1): var pc := Vector3(W / 2 - 0.09, 1.7, -L / 2 + 1.6 + i * 1.5); if role == "logement": pose(_cadre(), pc, -PI / 2, 1.9 if i == 1 else 1.4, false)
	if k == "b_bourg":
		var ma := mat("marbre", Color(0.90, 0.88, 0.84), 0.6, 0.2); var cz := z + 5.4; var cx := x + 0.22; if cz < L / 2 - 5.2: b(Vector3(cx, 0.55, cz), Vector3(0.36, 1.1, 1.5), ma, true); b(Vector3(cx, 1.13, cz), Vector3(0.46, 0.07, 1.7), ma); b(Vector3(cx + 0.17, 0.42, cz), Vector3(0.04, 0.72, 0.85), _noir()); pose("ornate_mirror_01", Vector3(x + 0.09, 1.85, cz), PI / 2, 1.7, false)
## ce qui traîne chez nous, à consommer sur place (pas pendant une visite)
func _offrir(q: String, meuble: String, p: Vector3, r: float) -> void: if not visite and role != "agence": Plateau.servir(self, q, p + Vector3(0, Maison.mesh(meuble).get_aabb().end.y, 0), r)
func _socle(p: Vector3) -> Vector3: b(p + Vector3(0, 0.5, 0), Vector3(0.36, 1.0, 0.36), mat("marbre", Color(0.90, 0.88, 0.85), 0.6, 0.2), true); return p + Vector3(0, 1.0, 0)
func _canape(p: Vector3, l: float) -> void:   # tourné vers l'ouest, vers la télé
	var t := _m("cuir")
	b(p + Vector3(0, 0.21, 0), Vector3(0.95, 0.26, l), t); b(p + Vector3(0.40, 0.55, 0), Vector3(0.20, 0.62, l), t); var n := roundi(l / 0.85)
	for s in [-1.0, 1.0]: b(p + Vector3(0, 0.38, s * (l / 2 - 0.09)), Vector3(0.95, 0.50, 0.18), t)
	for i in n: var z := -l / 2 + 0.18 + (l - 0.36) * (i + 0.5) / n; var e := (l - 0.36) / n - 0.015; b(p + Vector3(-0.08, 0.40, z), Vector3(0.76, 0.14, e), t); b(p + Vector3(0.24, 0.66, z), Vector3(0.16, 0.42, e - 0.02), t)
	for s in [-1.0, 1.0]: for q in [-0.38, 0.38]: b(p + Vector3(q, 0.04, s * (l / 2 - 0.12)), Vector3(0.05, 0.08, 0.05), _noir())
	mur(p + Vector3(0, 0.4, 0), Vector3(0.95, 0.8, l))
func _tele(p: Vector3, w: float) -> void:
	b(p, Vector3(0.05, w * 0.57, w), _noir()); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(w - 0.05, w * 0.57 - 0.05); m.mesh = q; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = Piece.img("ville_jour"); a.albedo_color = Color(0.75, 0.80, 0.95); m.material_override = a; m.position = p + Vector3(0.028, 0, 0); m.rotation.y = PI / 2; add_child(m); lampe(p + Vector3(0.6, 0, 0), Color(0.6, 0.72, 1.0), 0.5, 2.6)

# ───── la cuisine : le long du mur est
func _cuisine(l: float) -> void:
	var x := W / 2 - 0.06; var zs := L / 2 - 1.5; var zn := zs - l; var c := (zs + zn) / 2; var fa := _m("facade"); var pl := _m("plan")
	b(Vector3(x - 0.30, 0.44, c), Vector3(0.60, 0.80, l), fa, true); b(Vector3(x - 0.31, 0.88, c), Vector3(0.66, 0.05, l + 0.02), pl); b(Vector3(x - 0.27, 0.05, c), Vector3(0.52, 0.10, l), _noir()); b(Vector3(x - 0.012, 1.17, c), Vector3(0.02, 0.54, l), mat("metro", Color(0.95, 0.95, 0.93) if deco < 2 or st in ["cosy", "boheme", "aqua", "jungle"] else Color(0.30, 0.32, 0.35), 0.6, 0.2))
	var n := roundi(l / 0.6)
	for i in n: var z := zn + l * (i + 0.5) / n; b(Vector3(x - 0.605, 0.46, z), Vector3(0.016, 0.72, l / n - 0.02), fa); b(Vector3(x - 0.625, 0.74, z), Vector3(0.02, 0.02, 0.22), _acier() if deco < 2 else _or())
	if deco: b(Vector3(x - 0.17, 1.82, c), Vector3(0.34, 0.68, l), fa); b(Vector3(x - 0.30, 1.47, c), Vector3(0.02, 0.015, l - 0.1), lum(Color(1.0, 0.88, 0.70), 3.0)); lampe(Vector3(x - 0.5, 1.4, c), Color(1.0, 0.88, 0.70), 0.7, 2.4)
	b(Vector3(x - 0.31, 0.908, zn + l * 0.72), Vector3(0.42, 0.012, 0.50), _acier()); cyl(Vector3(x - 0.10, 1.05, zn + l * 0.72), 0.014, 0.30, _acier()); b(Vector3(x - 0.18, 1.20, zn + l * 0.72), Vector3(0.18, 0.02, 0.02), _acier())
	b(Vector3(x - 0.31, 0.910, zn + l * 0.32), Vector3(0.50, 0.012, 0.56), _noir()); for s in [-0.13, 0.13]: cyl(Vector3(x - 0.31, 0.918, zn + l * 0.32 + s), 0.09, 0.006, mat("", Color(0.16, 0.16, 0.17), 1, 0.3))
	if deco == 0: pose("vintage_microwave", Vector3(x - 0.32, 0.905, zs - 0.4), -PI / 2, 0.5, false)
	var f := Vector3(x - 0.34, 0.95, zn - 0.38); b(f, Vector3(0.66, 1.9, 0.68), mat("", Color(0.88, 0.88, 0.86), 1, 0.3) if deco == 0 or st in ["cosy", "boheme"] else _acier(), true); b(f + Vector3(-0.335, 0.25, 0), Vector3(0.01, 0.015, 0.67), _noir()); b(f + Vector3(-0.36, 0.50, 0.26), Vector3(0.03, 0.36, 0.03), _acier()); pts.frigo = f + Vector3(-0.75, -0.95, 0)
	if deco and W > 9:   # l'îlot et ses tabourets
		var i := Vector3(x - 2.35, 0, c); b(i + Vector3(0, 0.44, 0), Vector3(0.80, 0.86, l * 0.62), fa, true); b(i + Vector3(0, 0.90, 0), Vector3(1.0, 0.06, l * 0.62 + 0.2), pl)
		for s in [-1.0, 0.0, 1.0]: var t := i + Vector3(-0.78, 0, s * 0.75); cyl(t + Vector3(0, 0.66, 0), 0.17, 0.06, mat("cuir", Color(0.20, 0.14, 0.11), 1.0, 0.4)); cyl(t + Vector3(0, 0.33, 0), 0.025, 0.62, _acier()); cyl(t + Vector3(0, 0.015, 0), 0.19, 0.03, _acier())
		for s in [-0.6, 0.6]: var a := i + Vector3(0, H - 1.25 if H < 4 else 2.3, s); cyl(a, 0.13, 0.20, _noir() if deco == 1 else _or(), Basis.IDENTITY, 0.05); cyl(a + Vector3(0, (H - a.y) / 2, 0), 0.008, H - a.y, _noir()); cyl(a - Vector3(0, 0.105, 0), 0.10, 0.01, lum(Color(1.0, 0.86, 0.66), 4.0)); lampe(a - Vector3(0, 0.35, 0), Color(1.0, 0.84, 0.62), 0.9, 3.0)

# ───── la chambre : au sud-ouest, derrière une cloison quand il y a la place
func _chambre(ch: Array) -> void:
	var x := -W / 2; var z := L / 2; var w: float = ch[0] if ch else 2.6; var d: float = ch[1] if ch else 3.2; var p := Vector3(x + (1.15 if ch.is_empty() else w / 2 - 0.25), 0, z - 0.12)
	if ch: var m := _m("mur"); cloison(Vector2(x + w, z - d), Vector2(x + w, z), 0, H, m, [[1.0, 1.0, 2.12]]); cloison(Vector2(x, z - d), Vector2(x + w, z - d), 0, H, m); for s in [-0.52, 0.52]: b(Vector3(x + w, 1.06, z - d + 1.0 + s), Vector3(0.17, 2.12, 0.06), _m("bois"))
	if ch: b(Vector3(x + w, 2.15, z - d + 1.0), Vector3(0.17, 0.07, 1.1), _m("bois")); Porte.poser(self, Vector3(x + w, 0, z - d + 1.0), -PI / 2, 0.98, 2.1, Color(0.62, 0.50, 0.40) if deco else Color(0.72, 0.71, 0.68), "bois" if deco else "", false)
	if k == "b_loft": p = Vector3(x + 2.6, 0, z - 0.12)
	_lit(p); pts.lit = p + Vector3(1.35 if ch.is_empty() or w > 4 else 1.2, 0, -1.3); pts.oreiller = p + Vector3(0, 0.62 if deco else 0.28, -0.75)
	var pe := Vector3(x + 0.08, 0, z - d + 1.1) if ch else Vector3(x + 0.08, 0, z - (3.3 if k != "b_loft" else 1.98)); var q := Ecrin.armoire(self, pe) if S.has("mur") else _coin("drawer_cabinet" if deco < 2 else "vintage_cabinet_01", pe, PI / 2); pts.penderie = q + Vector3(0.85, 0, 0)
	if deco:
		for s in [-1.0, 1.0]:
			if p.x + s * 1.2 - 0.3 < x + 0.05: continue
			var t := p + Vector3(s * 1.2, 0, -0.32); if ch and absf(t.x - x) > w - 0.3: continue
			pose("side_table_01", t, PI, 1, false); cyl(t + Vector3(0, 0.68, 0), 0.03, 0.26, _or()); cyl(t + Vector3(0, 0.88, 0), 0.13, 0.18, lum(Color(1.0, 0.82, 0.58), 2.4), Basis.IDENTITY, 0.09); lampe(t + Vector3(0, 1.0, -0.2), Color(1.0, 0.76, 0.5), 0.8, 2.8)
		_tapis(p + Vector3(0, 0, -1.7), Vector2(2.4 if w > 3 else 2.0, 1.6 if w > 3 else 1.34)); pose(_cadre(), p + Vector3(0, 1.75, 0.03), PI, 1.6, false)
	if ch: lampe(Vector3(x + w / 2, H - 0.6, z - d / 2), Color(1.0, 0.84, 0.64), 1.2, 5.0); plafonnier(Vector3(x + w / 2, H, z - d / 2), 0.22)
func _lit(p: Vector3) -> void:   # la tête contre le mur sud
	var dr := mat("", [Color(0.62, 0.62, 0.58), Color(0.88, 0.88, 0.86), Color(0.93, 0.92, 0.90)][deco], 1, 0.95); var co := mat("rideau", [Color(0.42, 0.46, 0.40), Color(0.36, 0.46, 0.58), Color(0.30, 0.27, 0.26)][deco], 0.9, 1.0)
	if deco == 0:   # un matelas par terre
		mou(p + Vector3(0, 0.11, -1.0), Vector3(1.42, 0.22, 1.97), dr, 0.0, 0.006); mou(p + Vector3(0.05, 0.215, -1.25), Vector3(1.52, 0.13, 1.38), co, 0.05, 0.022); mou(p + Vector3(-0.05, 0.285, -0.28), Vector3(0.66, 0.17, 0.42), dr, 0.12, 0.014); mur(p + Vector3(0, 0.12, -1.0), Vector3(1.4, 0.24, 1.95)); return
	b(p + Vector3(0, 0.18, -1.05), Vector3(1.75, 0.24, 2.1), _m("bois")); b(p + Vector3(0, 0.62, -0.02), Vector3(1.95, 1.15 if deco == 2 else 0.85, 0.09), mat("cuir", Color(0.30, 0.25, 0.22), 1.0, 0.5) if deco == 2 else _m("bois")); mou(p + Vector3(0, 0.41, -1.05), Vector3(1.66, 0.26, 2.02), dr, 0.0, 0.004); mou(p + Vector3(0, 0.49, -1.33), Vector3(1.86, 0.20, 1.52), co, 0.0, 0.020); mou(p + Vector3(0, 0.565, -0.68), Vector3(1.84, 0.10, 0.30), dr, 0.0, 0.010)
	for s in [-1.0, 1.0]: mou(p + Vector3(s * 0.41, 0.63, -0.30), Vector3(0.72, 0.20, 0.46), dr, s * 0.05, 0.014)
	mur(p + Vector3(0, 0.3, -1.05), Vector3(1.75, 0.6, 2.1))

# ───── la grande table : pour manger, ou pour couper la marchandise
func _grande_table() -> void:
	var p := Vector3(W / 2 - (1.75 if W < 9 else 3.4), 0, -L / 2 + (2.0 if L < 10 else 3.0)); pts.table = p + Vector3(-1.0, 0, 0)
	if role == "atelier" and not visite:
		var in_ := _acier(); b(p + Vector3(0, 0.88, 0), Vector3(0.90, 0.05, 2.2), in_, true); for s in [-1.0, 1.0]: for q in [-0.38, 0.38]: cyl(p + Vector3(q, 0.43, s * 1.0), 0.025, 0.86, in_)
		b(p + Vector3(0, 0.30, 0), Vector3(0.80, 0.03, 2.0), in_); for i in 3: pose("cardboard_box_01", p + Vector3(0, 0.32, -0.7 + i * 0.7), 0.3 * i, 0.8, false)
		b(p + Vector3(-0.10, 0.94, -0.55), Vector3(0.26, 0.06, 0.24), _noir()); b(p + Vector3(-0.10, 0.98, -0.55), Vector3(0.20, 0.012, 0.18), in_); b(p + Vector3(-0.232, 0.94, -0.55), Vector3(0.004, 0.03, 0.10), lum(Color(0.3, 1.0, 0.45), 3.0))   # la balance
		b(p + Vector3(0.10, 0.93, 0.15), Vector3(0.46, 0.04, 0.60), mat("", Color(0.90, 0.91, 0.92), 1, 0.4)); for i in 9: b(p + Vector3(0.24 - 0.13 * (i % 3), 0.935, 0.75 + 0.11 * floorf(i / 3.0)), Vector3(0.10, 0.05, 0.08), mat("", [Color(0.88, 0.88, 0.86), Color(0.40, 0.55, 0.30), Color(0.80, 0.50, 0.62)][i % 3], 1, 0.35))
		for s in [-0.6, 0.6]: var a := p + Vector3(0, 1.95, s); b(a, Vector3(0.24, 0.05, 1.0), _noir()); b(a - Vector3(0, 0.03, 0), Vector3(0.16, 0.012, 0.92), lum(Color(0.92, 0.97, 1.0), 5.0)); cyl(a + Vector3(0, (H - 1.95) / 2, 0), 0.008, H - 1.95, _noir()); lampe(a - Vector3(0, 0.3, 0), Color(0.92, 0.97, 1.0), 1.6, 3.6)
		return
	if deco == 0: pose("WoodenTable_01", p, PI / 2) if W < 9 else pose("WoodenTable_03", p, PI / 2, 1.2); pose("dining_chair_02", p + Vector3(-0.75, 0, 0.1), PI / 2 + 0.3, 1, false); _offrir("cocaine", "WoodenTable_01" if W < 9 else "WoodenTable_03", p + Vector3(0.05, 0, -0.35), PI / 2); _offrir("ecstasy", "WoodenTable_01" if W < 9 else "WoodenTable_03", p + Vector3(0.05, 0, 0.35), 0.0); return
	var gr := W > 9; if not visite: Plateau.servir(self, "ecstasy", p + Vector3(0.1, 0.76 if not gr else 0.935, 0.42), 0.4)
	if gr and S.has("mur"): Ecrin.table(self, p)
	elif gr: pose("dining_table", p, PI / 2, 1.15)
	else: b(p + Vector3(0, 0.74, 0), Vector3(0.80, 0.04, 1.2), _m("bois"), false); cyl(p + Vector3(0, 0.37, 0), 0.05, 0.72, _noir()); cyl(p + Vector3(0, 0.02, 0), 0.30, 0.03, _noir()); mur(p + Vector3(0, 0.4, 0), Vector3(0.7, 0.8, 1.1))
	for s in ([-0.75, 0.0, 0.75] if gr else [0.0]): for q in [-1.0, 1.0]: pose("dining_chair_02", p + Vector3(q * (1.05 if gr else 0.70), 0, s), -q * PI / 2, 1, false)
	if gr and H < 4.0 and deco == 2: pose("Chandelier_01" if k == "b_bourg" else "modern_ceiling_lamp_01", p + Vector3(0, H - (0.81 if k == "b_bourg" else 0.98), 0), 0, 1, false); lampe(p + Vector3(0, H - 1.2, 0), Color(1.0, 0.84, 0.60), 1.6, 5.0)
	if not (gr and S.has("mur")): pose("brass_vase_01" if deco == 2 else "ceramic_vase_01", p + Vector3(0, 0.935 if gr else 0.76, 0.1), 0, 0.6, false)

# ───── le milieu des grandes pièces : ce qui dit chez qui on est
func _milieu() -> void:
	if W < 9: return
	if mil: Ecrin.poser(self, mil, {"b_loft": Vector3(-0.2, 0, 2.1), "b_bourg": Vector3(0.45 if mil != "casino" else 0.9, 0, 1.9), "b_villa": Vector3(0.1, 0, -2.3), "b_pent": Vector3(0.1, 0, -2.3)}[k])
	if deco == 0: return
	var x := -W / 2; var z := -L / 2; var pp := Vector3(W / 2 - 0.6, 0, z + 5.2) if k != "b_bourg" else Vector3(-0.75, 0, 4.6); Ecrin.arbre(self, pp, 1.8)
	match k:
		"b_loft":   # l'établi et la caisse à outils
			_coin("metal_office_desk", Vector3(x + 0.08, 0, 1.96), PI / 2); pose("metal_tool_chest", Vector3(x + 0.5, 0.79, 1.46), PI / 2, 0.8, false); pose("boombox", Vector3(x + 0.4, 0.79, 2.46), PI / 2, 0.9, false); pose("desk_lamp_arm_01", Vector3(x + 0.35, 0.79, 1.96), PI / 2, 0.8, false)
		"b_bourg": if st in ["", "signature", "chic", "or", "casino"]: _coin("GothicCabinet_01" if deco == 2 else "chinese_cabinet", Vector3(W / 2 - 0.08, 0, -1.25), -PI / 2); pose("vintage_grandfather_clock_01", Vector3(-1.6, 0, L / 2 - 0.40), PI); if mil == "": _tapis(Vector3(0.4, 0, 1.2), Vector2(2.2, 3.3))
func _billard(p: Vector3) -> void: carpette(self, p + Vector3(0, 0.004, 0), Vector2(3.0, 4.4)); pose("m:billard", p); boules(p + Vector3(0, 0.835, 0))
## l'entrée et le passage : jamais un grand vide devant la porte
func _hall(ch: Array) -> void:
	if deco == 0 or ch.is_empty(): return
	var xc: float = -W / 2 + ch[0] + 0.08; var zf := L / 2; var gr := W > 9; var zd: float = zf - ch[1] + 1.0   # le mur de la chambre, sa porte
	var long: float = zf - zd - 0.75; var zm := zd + 0.65 + long / 2   # le bout de mur entre la porte de la chambre et celle de l'entrée
	if k != "b_bourg": _tapis(Vector3(xc + (1.05 if not gr else 1.35), 0, zd + 0.9 if not gr else zd + 1.1), Vector2(1.1, 2.4) if not gr else Vector2(1.6, 3.4))
	var q := _coin("modern_wooden_cabinet" if not S.get("motif", false) and st not in ["or", "chic", "casino"] else "GothicCommode_01", Vector3(xc, 0, zm), PI / 2)
	var ht: float = Maison.mesh("modern_wooden_cabinet" if not S.get("motif", false) and st not in ["or", "chic", "casino"] else "GothicCommode_01").get_aabb().end.y
	pose("brass_vase_01" if deco == 2 else "ceramic_vase_01", Vector3(q.x, ht, zm - 0.42), 0.4, 1, false); pose("standing_picture_frame_01", Vector3(q.x, ht, zm + 0.30), PI / 2 - 0.25, 1, false)
	pose("ornate_mirror_01" if deco == 2 else "hanging_picture_frame_01", Vector3(xc + 0.02, 1.72, zm), PI / 2, 1.3, false)
	var ap := Vector3(xc + 0.42, 2.05, zm); lampe(ap, Color(1.0, 0.82, 0.60), 0.55, 2.8); b(Vector3(xc + 0.04, 2.12, zm), Vector3(0.05, 0.05, 0.62), _or()); b(Vector3(xc + 0.075, 2.09, zm), Vector3(0.02, 0.02, 0.58), lum(Color(1.0, 0.86, 0.64), 4.0))
	if k == "b_deux":   # un fauteuil pour lire, une petite table et une lampe, au milieu du passage vers le salon
		var c := Vector3(0.75, 0, zf - ch[1] - 1.35); _tapis(c + Vector3(-0.2, 0, 0), Vector2(2.0, 2.0)); pose("mid_century_lounge_chair", c + Vector3(0.45, 0, 0.1), -PI / 2 - 0.5); pose("side_table_01", c + Vector3(0.55, 0, -0.85), 0.2); _coin("biblio", Vector3(-W / 2 + ch[0] - 0.62, 0, zf - ch[1] - 0.09), PI)
	if k in ["b_villa", "b_pent"]:   # le petit salon de lecture, sur le côté du passage
		var c := Vector3(xc + 0.75, 0, zd - 2.42); var fa := "ArmChair_01" if st in ["or", "chic", "casino", "signature"] else "modern_arm_chair_01"
		_coin("biblio", Vector3(-W / 2 + ch[0] - 0.75, 0, zf - ch[1] - 0.09), PI); _coin("biblio", Vector3(-W / 2 + ch[0] - 1.72, 0, zf - ch[1] - 0.09), PI)
		pose(fa, c + Vector3(-0.35, 0, 0.25), PI - 0.5); pose("side_table_01", c + Vector3(-1.25, 0, 0.35), 0.0); pose(fa, c + Vector3(-2.15, 0, 0.2), PI + 0.45)
# ───── l'entrée : la porte, et la console où l'on gère le logement
func _entree() -> void:
	var z := L / 2; b(Vector3(0, 1.05, z - 0.08), Vector3(0.98, 2.1, 0.06), _m("bois")); for s in [-0.54, 0.54]: b(Vector3(s, 1.08, z - 0.09), Vector3(0.09, 2.16, 0.09), mat("", Color(0.90, 0.89, 0.86), 1, 0.5))
	b(Vector3(0, 2.18, z - 0.09), Vector3(1.17, 0.09, 0.09), mat("", Color(0.90, 0.89, 0.86), 1, 0.5)); b(Vector3(0.38, 1.02, z - 0.13), Vector3(0.12, 0.03, 0.06), _or())
	var p := Vector3(1.35, 0, z - 0.32); pts.gerer = p + Vector3(0, 0, -0.65); b(p + Vector3(0, 0.80, 0), Vector3(0.95, 0.04, 0.34), _m("bois")); for s in [-0.42, 0.42]: b(p + Vector3(s, 0.40, 0), Vector3(0.05, 0.78, 0.30), _m("bois")); mur(p + Vector3(0, 0.4, 0), Vector3(0.95, 0.8, 0.34))
	pose("classic_laptop", p + Vector3(0.16, 0.82, -0.02), PI, 0.62, false); b(p + Vector3(-0.26, 0.835, 0), Vector3(0.24, 0.03, 0.18), mat("", Color(0.92, 0.91, 0.86), 1, 0.9), false, 0.2)
	if deco: pose("ornate_mirror_01", p + Vector3(0, 1.62, 0.22), PI, 1.3, false)
## la vitrine à montres, au mur à droite de l'entrée : vingt cases éclairées, et les beaux écrins posés dessus
var mes_montres := Node3D.new()
const VM := Vector3(0.84, 0.74, 0.13)
func _vm() -> Vector3: return Vector3(2.45, 1.50, L / 2 - 0.06 - VM.z / 2)
func _coffret() -> void:
	var c := _vm(); var bo := mat("bois", Color(0.40, 0.27, 0.19), 0.6, 0.35); pts.montres = Vector3(c.x, 0, c.z - 0.75); b(c + Vector3(0, 0, VM.z / 2 - 0.01), Vector3(VM.x, VM.y, 0.02), mat("moquette", Color(0.12, 0.15, 0.20), 1.0, 1.0))
	for s in [-1.0, 1.0]: b(c + Vector3(s * VM.x / 2, 0, 0), Vector3(0.025, VM.y + 0.025, VM.z), bo); b(c + Vector3(0, s * VM.y / 2, 0), Vector3(VM.x, 0.025, VM.z), bo)
	for i in 3: b(c + Vector3(0, -VM.y / 2 + (i + 1) * VM.y / 4, 0.01), Vector3(VM.x, 0.008, VM.z - 0.03), bo)
	for i in 4: b(c + Vector3(0, -VM.y / 2 + (i + 1) * VM.y / 4 - 0.012 - (0.008 if i == 3 else 0.0), -0.02), Vector3(VM.x - 0.05, 0.004, 0.008), lum(Color(1.0, 0.90, 0.72), 3.5))
	b(c + Vector3(0, 0, -VM.z / 2 + 0.004), Vector3(VM.x - 0.02, VM.y - 0.02, 0.004), verre()); lampe(c + Vector3(0, 0.0, -0.28), Color(1.0, 0.92, 0.80), 0.35, 0.9)
func exposer() -> void:
	for n in mes_montres.get_children(): mes_montres.remove_child(n); n.queue_free()
	if visite: return
	var c := _vm(); var i := 0; var h := 0
	for k: String in Montres.miennes():
		if Montres.M[k][4]:
			var e := Montres.couchee(k, 1.0); e.position = c + Vector3(-0.22 + 0.44 * h, VM.y / 2 + 0.014, 0.0); e.rotation.y = PI; mes_montres.add_child(e); h += 1; continue
		if i >= 20: continue
		var n := Montres.couchee(k, 1.12, 0.35); n.position = c + Vector3(VM.x / 2 - 0.10 - (i % 5) * 0.16, VM.y / 2 - (i / 5 + 1) * VM.y / 4 + 0.006 + (0.008 if i > 14 else 0.0), 0.015); n.rotation.y = PI; mes_montres.add_child(n); i += 1
## la porte blindée : une plaque d'acier et trois verrous
func blinder() -> void:
	var z := L / 2 - 0.125; for q in [[Vector3(0, 1.05, z), Vector3(0.92, 2.04, 0.03), mat("blinde", Color(0.42, 0.44, 0.47), 0.8, 0.4, 0.7)], [Vector3(0.30, 1.35, z - 0.03), Vector3(0.26, 0.07, 0.04), _acier()], [Vector3(0.30, 0.65, z - 0.03), Vector3(0.26, 0.07, 0.04), _acier()], [Vector3(0.30, 1.80, z - 0.03), Vector3(0.26, 0.07, 0.04), _acier()]]:
		var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = q[1]; m.mesh = x; m.material_override = q[2]; m.position = q[0]; stock.add_child(m)
func _lumieres() -> void:
	var f := lerpf(0.75, 1.35, nuit) * (1.55 if st in ["gamer", "noir", "boite"] else 1.0); var c := Color(Styles.RET.lum[1][clampi(int(ret.lum), 0, 6)][1]) if ret.has("lum") else Color(S.lum) if S.has("lum") else Color(1.0, 0.85, 0.66) if k != "b_loft" else Color(1.0, 0.90, 0.76); var P := [Vector3(-W * 0.22, H - 0.5, -L * 0.18), Vector3(W * 0.20, H - 0.5, -L * 0.12), Vector3(W * 0.12, H - 0.5, L * 0.28)]
	if k == "b_loft": P.append(Vector3(-W * 0.24, H - 0.7, L * 0.28))
	for p in P:
		lampe(p, c, f * (1.6 if H > 4 else 1.15), 6.5 + H, p == P[0])
		if deco == 0: cyl(p + Vector3(0, 0.30, 0), 0.006, 0.4, _noir()); cyl(p + Vector3(0, 0.08, 0), 0.035, 0.08, lum(Color(1.0, 0.86, 0.60), 6.0))
		elif H > 4: cyl(p + Vector3(0, 0.05, 0), 0.24, 0.22, _noir(), Basis.IDENTITY, 0.08); cyl(p - Vector3(0, 0.065, 0), 0.20, 0.01, lum(Color(1.0, 0.88, 0.68), 4.0))
		else: plafonnier(Vector3(p.x, H, p.z), 0.22)

# ───── ce qu'on y cache : rayonnages, paquets, cartons et billets ; refait chaque fois que le contenu change
func ranger(b0: Dictionary) -> void:
	exposer()
	for c in stock.get_children(): stock.remove_child(c); c.queue_free()
	if b0.get("porte", false): blinder()
	var n := 1 if W < 9 else (3 if L > 13 else 2); var l := 1.3; var x := W / 2 - 0.34; var z0 := -L / 2 + 0.95; pts.cache = Vector3(x - 0.85, 0, z0 + (n - 1) * l / 2)
	if visite: return
	var vide_: bool = Empire.total(b0.get("drogue", {})) < 0.5 and b0.get("butin", {}).is_empty() and b0.get("cash", 0.0) < 1.0
	var garde := lots; lots = {}
	if role == "logement" and vide_: b(Vector3(x, 0.28, z0), Vector3(0.50, 0.56, 0.95), _m("bois")); b(Vector3(x - 0.255, 0.42, z0), Vector3(0.02, 0.08, 0.14), _or()); pts.cache = Vector3(x - 0.85, 0, z0)
	else:
		var fer := mat("metal", Color(0.36, 0.38, 0.41), 0.8, 0.5, 0.6); var P := []
		for i in n:
			var c := z0 + i * l; for s in [-1.0, 1.0]: for q in [-0.24, 0.24]: b(Vector3(x + q, 1.0, c + s * (l / 2 - 0.04)), Vector3(0.04, 2.0, 0.04), fer)
			for y in [0.18, 0.78, 1.38, 1.96]: b(Vector3(x, y, c), Vector3(0.54, 0.03, l - 0.04), fer)
		for y in [0.80, 1.40, 0.20]: for i in n: for q in 5: P.append(Vector3(x, y, z0 + i * l - l / 2 + 0.16 + q * 0.245))
		var C: Dictionary = Immo.BIENS[k]; var libre := P.size(); var i := 0
		var na := mini(5, ceili(5.0 * b0.cash / C.cash)); var nb := mini(5, ceili(5.0 * Immo.poids(k) / C.kg)); var nd := ceili((libre - 10) * clampf(Empire.total(b0.drogue) / C.doses, 0, 1))
		for d in b0.drogue:   # un tas par marchandise, à sa part
			var co: Color = {"herbe": Color(0.30, 0.46, 0.22), "cocaine": Color(0.90, 0.90, 0.88), "ecstasy": Color(0.82, 0.46, 0.62), "champi": Color(0.60, 0.40, 0.24)}.get(d, Color(0.6, 0.6, 0.6)); var m := mat("", co, 1, 0.3)
			for j in maxi(1, roundi(nd * b0.drogue[d].g / maxf(1.0, Empire.total(b0.drogue)))):
				if i >= libre - na - nb: break
				for h in 3: b(P[i] + Vector3(0, 0.055 + h * 0.085, 0), Vector3(0.40, 0.08, 0.20), m, false, 0.03 * ((i + h) % 3 - 1)); b(P[i] + Vector3(0, 0.055 + h * 0.085, 0), Vector3(0.405, 0.03, 0.205), mat("", Color(0.45, 0.35, 0.22), 1, 0.5), false, 0.03 * ((i + h) % 3 - 1))
				i += 1
		for j in nb: b(P[i] + Vector3(0, 0.15, 0), Vector3(0.42, 0.27, 0.22), mat("", Color(0.58, 0.43, 0.28), 1, 0.9)); b(P[i] + Vector3(0, 0.287, 0), Vector3(0.42, 0.004, 0.05), mat("", Color(0.75, 0.66, 0.48), 1, 0.4)); i += 1
		for j in na: for h in 4: for s in [-0.13, 0.0, 0.13]: b(P[i] + Vector3(s, 0.03 + h * 0.035, 0), Vector3(0.12, 0.032, 0.20), mat("", Color(0.42, 0.55, 0.44) if h % 2 else Color(0.50, 0.62, 0.52), 1, 0.8)); if h == 3 and s == 0.13: i += 1
	var pl := Vector3(-W / 2 + 1.7, 0, -L / 2 + 0.52); pts.labo = pl + Vector3(0.7, 0, 0.75)
	if role == "logement" and Usine.a_moi("labo") and Usine.U("labo").ou == k:
		Fabrique.labo(self, pl, Usine.U("labo"), stock); if not stock.has_meta("labo"): stock.set_meta("labo", true); mur(pl + Vector3(0.55, 0.5, 0), Vector3(2.7, 1.0, 0.75))
	for m in lots: var q := MeshInstance3D.new(); q.mesh = lots[m].commit(); q.material_override = m; stock.add_child(q)
	lots = garde
	if not stock.has_meta("mur"): stock.set_meta("mur", true); mur(Vector3(x, 0.9, pts.cache.z), Vector3(0.54, 1.8, n * l if role != "logement" else 1.0))
func _process(dt: float) -> void:
	_im += 1; _t += dt
	if _im == 4:   # le sol et les vitres reflètent la pièce : une seule photo, quand les lampes sont allumées
		var r := ReflectionProbe.new(); r.size = Vector3(W + 0.6, H + 0.6, L + 0.6); r.position = Vector3(0, H / 2, 0); r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = Color(1.0, 0.95, 0.88); r.ambient_color_energy = 0.5; r.max_distance = 40; add_child(r)
	if vivants: Ecrin.animer(self, _t)
	if agent: agent.vivre({"x": agent.position.x, "y": 0.0, "z": agent.position.z, "yaw": 0.35, "an": "talk", "mv": 0.0}, dt, false)
## l'endroit d'où le logement se montre le mieux : photos du menu et caméra pendant qu'on choisit
func vue() -> Transform3D:
	var v: Array = {"b_loft": [2.3, 2.1, 0.55, 0.42, -0.24], "b_bourg": [1.0, 2.05, 0.5, 0.14, -0.2], "b_deux": [3.0, 1.75, 5.1, 0.62, -0.12]}.get(k, [W * 0.13, 1.75, 2.6 if W > 9 else 1.4, 0.16 if W > 9 else 0.34, -0.12])
	return Transform3D(Basis.from_euler(Vector3(v[4], v[3], 0)), o + Vector3(v[0], v[1], self.L / 2 - v[2]))
func vue_fov() -> float: return 74.0 if W > 9 else 80.0
