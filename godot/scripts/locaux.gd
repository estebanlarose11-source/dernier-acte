class_name Locaux extends Maison
## L'étage de bureaux d'une société : accueil, grand plateau, salle de réunion vitrée, salle de pause, direction et salle fermée par badge.
## La porte d'entrée est au sud. Ici, seulement ce qui se voit et où sont les choses ; ce qui s'y passe est dans Bureaux.
const HB := 3.0
const A := 11.0                # demi-largeur
const B := 9.0                 # demi-longueur
const ZR := 4.2                # le mur entre l'accueil et le plateau
const XD := 4.5                # le mur de la direction et de la salle fermée
const ILOTS := [[-8.7, -6.3], [-8.7, -2.8], [-8.7, 0.7], [-3.4, -6.3], [-3.4, -2.8], [-3.4, 0.7]]
var k := "lormeau"
var S: Dictionary              # la fiche de la société
var portes: Array = []         # {p, n, pivot, mur, led, ouverte}
var postes: Array = []         # où s'assoient les employés : [position, cap]
var grille := AStarGrid2D.new()
var ronde := [Vector3(0.0, 0, 6.2), Vector3(0.0, 0, 3.0), Vector3(1.0, 0, 1.2), Vector3(1.0, 0, -4.4), Vector3(1.0, 0, -8.3), Vector3(-6.05, 0, -8.3), Vector3(-6.05, 0, 3.1), Vector3(0.0, 0, 3.1)]   # le tour du gardien
static var _obj := {}          # objets de assets/meubles : [maillage, place]
var _ecr := SurfaceTool.new()
var _mecr: StandardMaterial3D

static func creer(b0: Dictionary, n: float) -> Maison: return Locaux.new(b0, n) if b0.genre == "bureau" else Clubhouse.new(b0, n) if b0.genre == "golf" else Maison.new(b0, n)

func _bureau() -> void:   # appelé par Maison._init
	k = bat.get("boite", "lormeau"); S = Acces.BOITES[k]; riche = S.riche; W = A * 2; P = B * 2; entree = Vector3(0, 0, B - 1.0); sortie = Vector3(0, 0, B - 0.1); alarme = true
	env.ambient_light_energy = lerpf(0.60, 0.30, nuit); env.ambient_light_color = Color(0.95, 0.96, 1.0).lerp(Color(0.62, 0.74, 1.0), nuit); env.tonemap_exposure = 1.05
	_ecr.begin(Mesh.PRIMITIVE_TRIANGLES); _mecr = StandardMaterial3D.new(); _mecr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mecr.albedo_texture = load("res://assets/tex/bureaux.webp"); _mecr.albedo_color = Color.WHITE * lerpf(1.0, 0.72, nuit)
	_murs(); _accueil(); _plateau(); _reunion(); _pause(); _direction(); _fermee(); _lumieres(); lots[_mecr] = _ecr

# ───── matières et petits outils
func _coul() -> Color: return Color(S.coul)
func _blanc() -> Material: return mat("", Color(0.90, 0.90, 0.89), 1, 0.5)
func _noir() -> Material: return mat("", Color(0.05, 0.05, 0.06), 1, 0.4)
func _acier() -> Material: return mat("", Color(0.72, 0.73, 0.76), 1, 0.25, 0.9)
func _bois() -> Material: return mat("bois", Color(0.80, 0.66, 0.50), 0.6, 0.4)
static func depoli() -> StandardMaterial3D:
	if not mats.has("depoli"): var a := StandardMaterial3D.new(); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0.86, 0.92, 0.95, 0.42); a.roughness = 0.5; a.cull_mode = BaseMaterial3D.CULL_DISABLED; mats.depoli = a
	return mats.depoli
## un objet de la banque (chaise, baie, armoire), posé par terre
func objet(n: String, p: Vector3, r: float, e := 1.0, plein := true) -> MeshInstance3D:
	if not _obj.has(n): var s: Node3D = load("res://assets/meubles/%s.glb" % n).instantiate(); var m: MeshInstance3D = s.find_children("*", "MeshInstance3D", true, false)[0]; var t := m.transform; var bo := t * m.mesh.get_aabb(); _obj[n] = [m.mesh, Transform3D(Basis.IDENTITY, Vector3(-bo.get_center().x, -bo.position.y, -bo.get_center().z)) * t, bo.size]; s.free()
	var i := MeshInstance3D.new(); i.mesh = _obj[n][0]; i.transform = Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), p) * (_obj[n][1] as Transform3D); add_child(i); i.visibility_range_end = 24.0
	if plein: var t: Vector3 = _obj[n][2] * e; mur(p + Vector3(0, t.y / 2, 0), t, r)
	return i
## une image de la planche d'écrans, centrée en p, tournée vers r
func image(p: Vector3, r: float, w: float, h: float, i: int) -> void:
	var q := Basis(Vector3.UP, r); var u := Vector2((i % 2) * 0.5, (i / 2) * 0.25); var no := q * Vector3(0, 0, 1)
	for z in [[-1, -1], [-1, 1], [1, 1], [-1, -1], [1, 1], [1, -1]]: _ecr.set_normal(no); _ecr.set_uv(u + Vector2((z[0] + 1) * 0.25, (1 - z[1]) * 0.125)); _ecr.add_vertex(p + q * Vector3(z[0] * w / 2, z[1] * h / 2, 0))
func ecran(p: Vector3, r: float, w: float, i: int) -> void:   # un moniteur sur son pied, p au ras de la table
	var q := Basis(Vector3.UP, r); var h := w * 0.5; b(p + Vector3(0, 0.12 + h / 2, 0), Vector3(w + 0.03, h + 0.03, 0.03), _noir(), false, r); b(p + q * Vector3(0, 0.09, -0.03), Vector3(0.05, 0.18, 0.03), _noir(), false, r); b(p + Vector3(0, 0.008, 0), Vector3(0.24, 0.016, 0.18), _noir(), false, r); image(p + Vector3(0, 0.12 + h / 2, 0) + q * Vector3(0, 0, 0.018), r, w, h, i)
## un poste de travail : p = milieu du plateau de table au sol, l'employé est assis du côté +z de r
func poste(p: Vector3, r: float, i: int) -> void:
	var q := Basis(Vector3.UP, r); b(p + Vector3(0, 0.745, 0), Vector3(1.6, 0.03, 0.8), _bois() if S.riche > 1 else _blanc(), false, r)
	for s in [-1.0, 1.0]: for z in [-0.34, 0.34]: b(p + q * Vector3(s * 0.75, 0.365, z), Vector3(0.05, 0.73, 0.05), _noir(), false, r)
	mur(p + Vector3(0, 0.4, 0), Vector3(1.6, 0.8, 0.8), r); b(p + q * Vector3(-0.55, 0.36, -0.05), Vector3(0.40, 0.56, 0.52), mat("", Color(0.78, 0.79, 0.81), 1, 0.45, 0.3), false, r)
	for y in [0.22, 0.42]: b(p + q * Vector3(-0.55, y, 0.215), Vector3(0.14, 0.015, 0.02), _acier(), false, r)
	ecran(p + q * Vector3(0.05, 0.76, -0.17), r, 0.62, i); b(p + q * Vector3(0.03, 0.768, 0.12), Vector3(0.44, 0.016, 0.14), _noir(), false, r); b(p + q * Vector3(0.36, 0.77, 0.13), Vector3(0.06, 0.02, 0.10), _noir(), false, r)
	var c: Color = [Color("c8402e"), Color("e8e4da"), Color("2f6f8f"), Color("d9a13a")][g.randi() % 4]; cyl(p + q * Vector3(-0.42, 0.81, 0.02), 0.038, 0.09, mat("", c, 1, 0.3))
	for n in g.randi() % 4: b(p + q * Vector3(0.60, 0.766 + n * 0.012, -0.05), Vector3(0.21, 0.011, 0.297), mat("", [Color(0.96, 0.96, 0.94), Color(0.90, 0.86, 0.72), Color(0.72, 0.80, 0.88)][n % 3]), false, r + g.randf_range(-0.12, 0.12))
	if g.randf() < 0.4: pose("potted_plant_04", p + q * Vector3(0.66, 0.76, -0.26), 0, 0.9, false)
	objet("chaise", p + q * Vector3(0.03 + g.randf_range(-0.08, 0.08), 0, 0.92), r + PI + g.randf_range(-0.35, 0.35), 0.92, false); postes.append([p + q * Vector3(0.03, 0, 0.86), r + PI])
## une cloison vitrée : verre dépoli à hauteur d'yeux, montants noirs
func vitree(a: Vector2, z: Vector2, trous := []) -> void:
	var d := z - a; var L := d.length(); d /= L; var r := atan2(d.x, d.y); cloison(a, z, 0, HB, depoli(), trous.duplicate(), 0.02); var n := roundi(L / 1.15)
	for i in n + 1:
		var u := L * i / n; if trous.any(func(t): return absf(u - t[0]) < t[1] / 2 - 0.02): continue
		b(Vector3(a.x + d.x * u, HB / 2, a.y + d.y * u), Vector3(0.07, HB, 0.05), _noir(), false, r)
	for y in [0.03, HB - 0.03]: b(Vector3((a.x + z.x) / 2, y, (a.y + z.y) / 2), Vector3(0.08, 0.06, L) if y > 1 or trous.is_empty() else Vector3(0.005, 0.01, L), _noir(), false, r)
## une porte vitrée, fermée par un lecteur de badge ou grande ouverte
func porte_v(p: Vector3, r: float, n := "") -> void:   # r : le sens du mur ; la porte pivote autour de son bord
	var q := Basis(Vector3.UP, r); for s in [-1.0, 1.0]: b(p + q * Vector3(0, 1.06, s * 0.53), Vector3(0.10, 2.12, 0.06), _noir(), false, r)
	b(p + Vector3(0, 2.15, 0), Vector3(0.10, 0.06, 1.12), _noir(), false, r); var v := Node3D.new(); v.transform = Transform3D(q, p + q * Vector3(0, 0, -0.5)); add_child(v)
	for z in [[Vector3(0, 1.05, 0.5), Vector3(0.02, 2.06, 0.98), depoli() if n == "" else mat("blinde", Color(0.32, 0.34, 0.37), 0.8, 0.45, 0.5)], [Vector3(0.05, 1.05, 0.9), Vector3(0.03, 0.34, 0.03), _acier()], [Vector3(-0.05, 1.05, 0.9), Vector3(0.03, 0.34, 0.03), _acier()]]: var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = z[1]; m.mesh = x; m.material_override = z[2]; m.position = z[0]; v.add_child(m)
	if n == "":
		var d := Porte.new(); d.larg = 1.0; d.signe = 1.0; d.transform = Transform3D(Basis(Vector3.UP, r - PI / 2), p); add_child(d); v.get_parent().remove_child(v); d.gond.position = Vector3(0.5, 0, 0); d.add_child(d.gond); v.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3.ZERO); d.gond.add_child(v); d.vue.collision_layer = 0; return
	b(p + q * Vector3(-0.09, 1.2, 0.72), Vector3(0.05, 0.16, 0.09), _noir(), false, r); var l := MeshInstance3D.new(); var y := BoxMesh.new(); y.size = Vector3(0.012, 0.025, 0.05); l.mesh = y; l.material_override = lum(Color(1.0, 0.12, 0.08), 4.0); l.position = p + q * Vector3(-0.12, 1.25, 0.72); add_child(l)
	portes.append({"p": p, "n": n, "pivot": v, "mur": mur(p + Vector3(0, 1.05, 0), Vector3(0.12, 2.1, 1.0), r), "led": l, "ouverte": false, "r": r})
func ouvrir(i: int, vite := false) -> void:
	var d: Dictionary = portes[i]; if d.ouverte: return
	d.ouverte = true; d.mur.queue_free(); d.led.material_override = lum(Color(0.2, 1.0, 0.35), 4.0); grille.fill_solid_region(_zone(d.p, Vector3(0.12, 0, 1.0), d.r), false)
	if vite: d.pivot.rotation.y = d.r + 1.5
	else: create_tween().tween_property(d.pivot, "rotation:y", d.r + 1.5, 0.6).set_trans(Tween.TRANS_SINE)

# ───── murs, sols, fenêtres
func _murs() -> void:
	var m := mat("platre", Color(0.88, 0.89, 0.90), 0.4); var pl := mat("plafond", Color(0.93, 0.93, 0.92), 0.55); var mo := mat("moquette", _coul().lerp(Color(1.5, 1.5, 1.52), 0.80), 0.6, 1.0)
	b(Vector3(0, HB + 0.05, 0), Vector3(W, 0.1, P), pl); b(Vector3((XD - A) / 2, -0.05, (ZR - B) / 2), Vector3(A + XD, 0.1, B + ZR), mo); b(Vector3(0, -0.05, (B + ZR) / 2), Vector3(8, 0.1, B - ZR), mat("marbre", Color(0.90, 0.90, 0.90), 0.35, 0.2)); b(Vector3(-7.5, -0.05, (B + ZR) / 2), Vector3(7, 0.1, B - ZR), mo)
	b(Vector3(7.5, -0.05, (B + ZR) / 2), Vector3(7, 0.1, B - ZR), mat("carrelage", Color(0.92, 0.95, 0.98), 0.7, 0.3)); b(Vector3((A + XD) / 2, -0.05, -5.9), Vector3(A - XD, 0.1, 6.2), mat("parquet", Color(0.74, 0.62, 0.50), 0.45, 0.35)); b(Vector3((A + XD) / 2, -0.05, 0.7), Vector3(A - XD, 0.1, 7.0), mat("lino", Color(0.62, 0.66, 0.70), 0.5, 0.35))
	cloison(Vector2(-A, B), Vector2(A, B), 0, HB, m); cloison(Vector2(A, -B), Vector2(A, B), 0, HB, m)
	var tr := []; for x in [-9.0, -6.1, -3.2, -0.3, 2.6, 7.75]: tr.append([x + A, 2.5 if x < 5 else 3.6, 2.6, 0.75])
	cloison(Vector2(-A, -B), Vector2(A, -B), 0, HB, m, tr); mur(Vector3(0, 1.5, -B - 0.1), Vector3(W, 3, 0.2)); var to := []; for z in [-6.6, -2.8, 1.0]: to.append([z + B, 2.7, 2.6, 0.75])
	cloison(Vector2(-A, -B), Vector2(-A, B), 0, HB, m, to); mur(Vector3(-A - 0.1, 1.5, 0), Vector3(0.2, 3, P))
	for x in tr: _baie(Vector3(x[0] - A, 1.675, -B), 0, x[1])
	for z in to: _baie(Vector3(-A, 1.675, z[0] - B), PI / 2, z[1])
	for q in [[Vector3(-1, 3.4, -B - 16.0), 0.0], [Vector3(-A - 16.0, 3.4, -2), PI / 2]]:
		var i := MeshInstance3D.new(); var v := QuadMesh.new(); v.size = Vector2(76, 42.8); i.mesh = v; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_texture = load("res://assets/tex/%s_%s.webp" % ["toits" if q[1] else "ville", "nuit" if nuit > 0.5 else "jour"]); a.albedo_color = Color.WHITE * 1.3; i.material_override = a; i.position = q[0]; i.rotation.y = q[1]; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i)
	# les cloisons intérieures
	cloison(Vector2(-4, ZR), Vector2(4, ZR), 0, HB, m, [[4.0, 2.4, 2.4]]); vitree(Vector2(-A, ZR), Vector2(-4, ZR), [[4.9, 1.0, 2.12]]); cloison(Vector2(-4, ZR), Vector2(-4, B), 0, HB, m)
	cloison(Vector2(4, ZR), Vector2(4, B), 0, HB, m, [[1.3, 1.0, 2.12]]); cloison(Vector2(4, ZR), Vector2(A, ZR), 0, HB, m); cloison(Vector2(XD, -2.8), Vector2(A, -2.8), 0, HB, m)
	vitree(Vector2(XD, -B), Vector2(XD, -2.8), [[4.6, 1.0, 2.12]]); cloison(Vector2(XD, -2.8), Vector2(XD, ZR), 0, HB, m, [[4.3, 1.0, 2.12]])
	porte_v(Vector3(-6.1, 0, ZR), PI / 2); porte_v(Vector3(4, 0, 5.5), 0); porte_v(Vector3(XD, 0, -4.4), 0, "le bureau de la direction"); porte_v(Vector3(XD, 0, 1.5), 0, (S.salle as String).to_lower())
	texte(Vector3(XD - 0.07, 2.36, 1.5), -PI / 2, (S.salle as String).to_upper(), 0.11, Color(0.12, 0.13, 0.16)); texte(Vector3(XD - 0.07, 2.36, -4.4), -PI / 2, "DIRECTION", 0.11, Color(0.92, 0.93, 0.95))
	for q in [[Vector3(-3.2, 0.05, B - 0.075), Vector3(1.5, 0.1, 0.03)], [Vector3(2.7, 0.05, B - 0.075), Vector3(2.5, 0.1, 0.03)], [Vector3(-3.925, 0.05, 6.6), Vector3(0.03, 0.1, 4.7)], [Vector3(XD - 0.075, 0.05, -1.0), Vector3(0.03, 0.1, 3.6)], [Vector3(XD - 0.075, 0.05, 3.1), Vector3(0.03, 0.1, 2.1)]]: b(q[0], q[1], _blanc())
	b(Vector3(0, 2.62, B - 0.09), Vector3(0.46, 0.20, 0.05), lum(Color(0.10, 0.75, 0.32), 1.6)); texte(Vector3(0, 2.62, B - 0.12), PI, "SORTIE", 0.12, Color(1, 1, 1))
func _baie(p: Vector3, r: float, w: float) -> void:
	var q := Basis(Vector3.UP, r); var n := maxi(2, roundi(w / 1.3)); b(p, Vector3(w, 1.85, 0.012), Logis.verre(), false, r)
	for i in n + 1: b(p + q * Vector3(-w / 2 + w * i / n, 0, 0), Vector3(0.05, 1.85, 0.09), _noir(), false, r)
	for y in [-0.925, 0.925]: b(p + Vector3(0, y, 0), Vector3(w + 0.05, 0.05, 0.10), _noir(), false, r)
	b(p + q * Vector3(0, -0.95, 0.13), Vector3(w + 0.1, 0.04, 0.24), _blanc(), false, r); var bas := g.randf_range(0.15, 0.7)   # un store, plus ou moins baissé
	for i in int(bas / 0.055): b(p + q * Vector3(0, 0.88 - i * 0.055, 0.09), Vector3(w - 0.06, 0.006, 0.045), mat("", Color(0.82, 0.83, 0.84), 1, 0.4, 0.4), false, r)

# ───── les pièces
func _accueil() -> void:
	var c := _coul(); var p := Vector3(-2.3, 0, 6.5); b(p + Vector3(0, 0.52, 0), Vector3(0.62, 1.04, 2.7), mat("", c, 1, 0.35), true); b(p + Vector3(0.02, 1.07, 0), Vector3(0.74, 0.05, 2.84), _bois()); b(p + Vector3(0.315, 0.09, 0), Vector3(0.012, 0.03, 2.6), lum(Color(1.0, 0.86, 0.66), 3.0))
	b(p + Vector3(-0.5, 0.74, 0), Vector3(0.5, 0.03, 2.5), _blanc()); ecran(p + Vector3(-0.42, 0.755, 0.35), -PI / 2, 0.55, 1); objet("chaise", p + Vector3(-1.08, 0, 0.35), -PI / 2 + PI, 0.92, false); postes.append([p + Vector3(-1.06, 0, 0.35), PI / 2])
	butins.append({"p": p + Vector3(-0.55, 0.8, -0.7), "n": "Fouiller l’accueil", "obj": {}, "cash": 0.0, "dur": 2.0, "bruit": 6, "type": "tiroir", "badge": g.randf() < 0.65})
	# l'enseigne de la maison, en relief et éclairée, à côté du passage
	b(Vector3(2.62, 1.62, ZR + 0.08), Vector3(2.5, 0.95, 0.05), mat("", c, 1, 0.3)); b(Vector3(2.62, 1.12, ZR + 0.10), Vector3(2.5, 0.02, 0.03), lum(Color(1.0, 0.88, 0.70), 2.2)); var T: PackedStringArray = (S.n as String).split(" "); texte(Vector3(2.62, 1.77, ZR + 0.115), 0, T[0], 0.36, Color(0.97, 0.96, 0.92)); texte(Vector3(2.62, 1.43, ZR + 0.115), 0, " ".join(T.slice(1)), 0.20, Color(0.97, 0.96, 0.92))
	pose("sofa_03", Vector3(3.45, 0, 7.55), -PI / 2, 0.85); pose("modern_coffee_table_01", Vector3(2.35, 0, 7.55), 0, 0.9); b(Vector3(2.35, 0.36, 7.4), Vector3(0.21, 0.01, 0.29), mat("", Color(0.75, 0.25, 0.2)), false, 0.4); _bac(Vector3(1.45, 0, 4.75)); _bac(Vector3(-3.5, 0, 8.5)); _bac(Vector3(-1.45, 0, 4.7)); _tableau(Vector3(-3.92, 1.8, 6.5), PI / 2, 0)
func _bac(p: Vector3) -> void:   # une grande plante
	pose("potted_plant_04", p, g.randf() * TAU, 5.0, false); mur(p + Vector3(0, 0.5, 0), Vector3(0.5, 1.0, 0.5))
func _plateau() -> void:
	var n := 0; var sep := mat("rideau", _coul().lerp(Color(0.7, 0.72, 0.75), 0.35), 1.2, 1.0)
	for q in ILOTS:
		var c := Vector3(q[0], 0, q[1]); b(c + Vector3(0, 0.98, 0), Vector3(3.3, 0.46, 0.05), sep); mur(c + Vector3(0, 0.61, 0), Vector3(3.3, 1.22, 0.08))   # accroupi derrière, on est caché
		for s in [1.0, -1.0]: for x in [-0.83, 0.83]: poste(c + Vector3(x, 0, s * 0.43), 0.0 if s > 0 else PI, [1, 0, 4, 2, 3, 4, S.ecran][(n * 5 + g.randi() % 2) % 7]); n += 1
	# ce qu'on y vole : des portables, des tiroirs, des fichiers
	for i in [2, 6, 11, 15, 20]: var z: Array = postes[i + 1]; var f := Basis(Vector3.UP, z[1]); _objet("classic_laptop", z[0] + f * Vector3(-0.52, 0.765, 0.72), z[1] + PI, "Ordinateur portable", {"ordinateur": 1}, 0, 0.6)
	for i in [0, 9, 18]: var z: Array = postes[i + 1]; var f := Basis(Vector3.UP, z[1]); butins.append({"p": z[0] + f * Vector3(0.4, 0.7, 0.35), "n": "Fouiller les tiroirs", "obj": _tirage("bureau"), "cash": _sous(20, 140), "dur": 2.2, "bruit": 8, "type": "tiroir"})
	for i in [4, 13, 22]: var z: Array = postes[i + 1]; var f := Basis(Vector3.UP, z[1]); butins.append({"p": z[0] + f * Vector3(-0.1, 0.9, 0.5), "n": "Copier les fichiers de cet ordinateur", "obj": {"acces": 1}, "cash": 0.0, "dur": 5.0, "bruit": 2, "type": "fichiers"})
	# photocopieur, armoires, fontaine à eau, coin discussion
	var co := Vector3(3.95, 0, 3.5); b(co + Vector3(0, 0.45, 0), Vector3(0.75, 0.9, 0.62), mat("", Color(0.84, 0.85, 0.86), 1, 0.4), true); b(co + Vector3(0, 0.98, 0), Vector3(0.77, 0.14, 0.60), mat("", Color(0.22, 0.23, 0.26), 1, 0.4)); b(co + Vector3(-0.28, 1.075, 0.16), Vector3(0.18, 0.02, 0.2), lum(Color(0.35, 0.7, 1.0), 1.5)); for y in [0.2, 0.42, 0.64]: b(co + Vector3(0, y, -0.315), Vector3(0.62, 0.17, 0.012), mat("", Color(0.72, 0.73, 0.75), 1, 0.4))
	for i in 3: objet("armoire", Vector3(XD - 0.32, 0, -2.4 + i * 0.95), -PI / 2, 1.0)
	butins.append({"p": Vector3(XD - 0.8, 1.0, -1.45), "n": "Fouiller les classeurs", "obj": _tirage("dossiers"), "cash": 0.0, "dur": 4.0, "bruit": 7, "type": "tiroir"})
	var f := Vector3(XD - 0.3, 0, -8.55); b(f + Vector3(0, 0.5, 0), Vector3(0.32, 1.0, 0.32), _blanc(), true); cyl(f + Vector3(0, 1.22, 0), 0.13, 0.42, mat("", Color(0.45, 0.68, 0.85), 1, 0.1)); pose("modern_arm_chair_01", Vector3(3.4, 0, -6.9), -PI / 2 - 0.3, 0.95); pose("modern_coffee_table_01", Vector3(2.5, 0, -7.9), PI / 2, 0.75); _bac(Vector3(-10.6, 0, 3.75)); _bac(Vector3(1.9, 0, -8.6)); _bac(Vector3(-3.0, 0, 3.8))
	for q in [Vector3(1.6, 0, -2.8), Vector3(1.6, 0, 2.2)]: b(q + Vector3(0, HB / 2, 0), Vector3(0.36, HB, 0.36), mat("beton", Color(0.82, 0.82, 0.82), 0.5), true)
	_tableau(Vector3(-0.9 - 1.6, 1.75, ZR - 0.07), PI, 0); texte(Vector3(2.7, 1.9, ZR - 0.07), PI, "Ensemble, allons plus loin", 0.17, _coul().lightened(0.15)); texte(Vector3(2.7, 1.68, ZR - 0.07), PI, "(la réunion commence sans vous)", 0.09, Color(0.35, 0.37, 0.4))
func _reunion() -> void:
	var c := Vector3(-7.6, 0, 6.7); b(c + Vector3(0, 0.74, 0), Vector3(3.8, 0.04, 1.25), _bois()); for s in [-1.0, 1.0]: b(c + Vector3(s * 1.2, 0.36, 0), Vector3(0.10, 0.72, 0.8), _noir())
	mur(c + Vector3(0, 0.4, 0), Vector3(3.8, 0.8, 1.25)); for s in [-1.0, 1.0]: for x in [-1.3, -0.45, 0.45, 1.3]: objet("chaise", c + Vector3(x, 0, s * 1.05), (PI if s > 0 else 0.0) + g.randf_range(-0.3, 0.3), 0.9, false)
	b(Vector3(-A + 0.09, 1.6, 6.7), Vector3(0.05, 1.22, 2.36), _noir()); image(Vector3(-A + 0.12, 1.6, 6.7), PI / 2, 2.28, 1.14, S.ecran); _objet("Camera_01", c + Vector3(0.9, 0.77, 0.1), 0.6, "Appareil photo", {"photo": 1}, 0); butins.append({"p": c + Vector3(-1.2, 0.8, 0), "n": "Prendre les tablettes de la réunion", "obj": {"tablette": 2}, "cash": 0.0, "dur": 1.2, "bruit": 3, "type": "objet"})
	for x in [-1.35, -1.05]: b(c + Vector3(x, 0.768, 0.1), Vector3(0.18, 0.010, 0.25), _noir(), false, x)
	b(Vector3(-7.4, 1.6, B - 0.09), Vector3(3.0, 1.2, 0.03), mat("", Color(0.96, 0.97, 0.98), 1, 0.15)); texte(Vector3(-7.4, 1.85, B - 0.115), PI, "Idées pour gagner plus", 0.17, Color(0.1, 0.25, 0.6)); texte(Vector3(-7.4, 1.55, B - 0.115), PI, "1. Travailler plus   2. ???", 0.13, Color(0.7, 0.15, 0.1))
func _pause() -> void:
	var z := B - 0.38; b(Vector3(7.6, 0.44, z), Vector3(4.4, 0.88, 0.6), _bois(), true); b(Vector3(7.6, 0.90, z), Vector3(4.46, 0.04, 0.66), mat("marbre_noir", Color(0.7, 0.7, 0.7), 0.5, 0.2)); b(Vector3(7.6, 1.95, z + 0.12), Vector3(4.4, 0.65, 0.34), _bois())
	pose("vintage_microwave", Vector3(9.1, 0.92, z), PI, 0.55, false); b(Vector3(6.3, 1.12, z), Vector3(0.32, 0.40, 0.40), _noir()); b(Vector3(6.3, 1.22, z - 0.205), Vector3(0.10, 0.03, 0.01), lum(Color(0.3, 0.9, 0.5), 2.0)); for i in 4: cyl(Vector3(6.7 + i * 0.12, 0.965, z - 0.1), 0.036, 0.09, mat("", Color.from_hsv(i * 0.23, 0.5, 0.8), 1, 0.3))
	b(Vector3(A - 0.45, 0.95, z), Vector3(0.7, 1.9, 0.66), mat("", Color(0.86, 0.87, 0.88), 1, 0.25, 0.3), true); b(Vector3(A - 0.72, 1.2, z - 0.34), Vector3(0.03, 0.5, 0.03), _acier())
	# distributeur, tables hautes
	var d := Vector3(A - 0.5, 0, 5.2); b(d + Vector3(0, 0.95, 0), Vector3(0.8, 1.9, 0.95), mat("", _coul(), 1, 0.35), true); b(d + Vector3(-0.405, 1.12, 0.1), Vector3(0.012, 1.3, 0.62), lum(Color(0.80, 0.90, 1.0), 0.7)); for y in 5: for x in 4: b(d + Vector3(-0.42, 0.58 + y * 0.25, -0.12 + x * 0.145), Vector3(0.03, 0.15, 0.08), mat("", Color.from_hsv(fposmod(y * 0.31 + x * 0.17, 1.0), 0.7, 0.75), 1, 0.4))
	butins.append({"p": d + Vector3(-0.6, 0.9, 0), "n": "Forcer le distributeur", "obj": {}, "cash": float(20 + g.randi() % 14 * 10), "dur": 4.5, "bruit": 26, "type": "tiroir"})
	for q in [Vector3(6.2, 0, 6.6), Vector3(8.4, 0, 6.3)]:
		cyl(q + Vector3(0, 0.74, 0), 0.42, 0.03, _blanc()); cyl(q + Vector3(0, 0.37, 0), 0.04, 0.74, _acier()); cyl(q + Vector3(0, 0.01, 0), 0.26, 0.02, _acier()); mur(q + Vector3(0, 0.4, 0), Vector3(0.7, 0.8, 0.7)); for i in 3: var a := i * TAU / 3 + 0.5; pose("dining_chair_02", q + Vector3(sin(a), 0, cos(a)) * 0.75, a + PI, 0.95, false)
func _direction() -> void:
	var p := Vector3(8.6, 0, -6.4); b(Vector3(7.6, 0.012, -5.9), Vector3(4.0, 0.02, 3.4), mat("tapis", Color.WHITE if S.riche > 1 else Color(0.6, 0.62, 0.66), 0.4, 1.0)); var bn := mat("bois", Color(0.42, 0.28, 0.19), 0.6, 0.3)
	b(p + Vector3(0, 0.74, 0), Vector3(0.95, 0.06, 2.2), bn); for s in [-1.0, 1.0]: b(p + Vector3(0, 0.36, s * 0.95), Vector3(0.85, 0.71, 0.24), bn)
	b(p + Vector3(-0.36, 0.42, 0), Vector3(0.03, 0.55, 1.7), bn); mur(p + Vector3(0, 0.4, 0), Vector3(0.95, 0.8, 2.2)); ecran(p + Vector3(-0.1, 0.77, 0.45), PI / 2, 0.7, 4); objet("chaise", p + Vector3(1.0, 0, 0), -PI / 2 + PI, 1.05, false); pose("horse_statue_01", p + Vector3(-0.1, 0.77, -0.85), 0.5, 1.4, false)
	_objet("classic_laptop", p + Vector3(0.05, 0.77, -0.3), PI / 2, "Ordinateur du patron", {"ordinateur": 1, "acces": 1}, 0, 0.6); butins.append({"p": p + Vector3(0.4, 0.7, 0.9), "n": "Fouiller le bureau du patron", "obj": _tirage("bureau"), "cash": _sous(80, 400), "dur": 2.6, "bruit": 8, "type": "tiroir"})
	for s in [-1.0, 1.0]: pose("modern_arm_chair_01", p + Vector3(-1.75, 0, s * 0.7), PI / 2 - s * 0.2, 0.95)
	for i in 3: pose("biblio", Vector3(A - 0.27, 0, -4.8 + i * 0.97), -PI / 2)
	butins.append({"p": Vector3(A - 0.75, 1.1, -3.9), "n": "Photographier les dossiers gênants", "obj": {}, "cash": 0.0, "dur": 6.0, "bruit": 3, "type": "vol", "vol": "dossiers", "nb": 1}); _coffre(Vector3(5.5, 0, -3.18), PI); _tableau(Vector3(7.2, 1.7, -2.88), PI, 2); _bac(Vector3(5.0, 0, -8.5)); pose("brass_vase_01", Vector3(A - 0.35, 0, -8.3), 0, 1.6, false)
func _fermee() -> void:   # ce que la société cache : baies, archives, mur d'écrans
	var n := 0
	if k == "lormeau":
		for z in [-2.3, 3.7]: for i in 5: pose("biblio", Vector3(6.0 + i * 1.0, 0, z - (0.25 if z < 0 else -0.25)), 0.0 if z < 0 else PI)
		for i in 4: pose("biblio", Vector3(7.0 + i * 0.96, 0, 0.55), 0.0); b(Vector3(8.44, 0.95, 0.36), Vector3(3.9, 1.9, 0.03), mat("", Color(0.35, 0.36, 0.38)))
		for i in 7: pose("cardboard_box_01", Vector3(5.1 + (i % 2) * 0.55, (i / 4) * 0.42, 3.75 - (i % 4) * 0.12 - (0.4 if i > 1 else 0.0)), g.randf() * 0.5, 0.9, false)
	else:
		for z in [-2.35, 3.75]: for i in 7: objet("baie", Vector3(6.2 + i * 0.66, 0, z), 0.0 if z < 0 else PI, 1.0); n += 1
		for z in [-2.02, 3.42]: for i in 34: b(Vector3(5.98 + (i % 7) * 0.66 + (i * 7 % 5) * 0.05, 0.4 + (i / 7) * 0.31, z), Vector3(0.03, 0.014, 0.01), lum([Color(0.2, 1, 0.4), Color(0.3, 0.6, 1), Color(1, 0.6, 0.1)][(i * 5) % 3], 3.0))
	# la console et le mur d'écrans, à l'est
	var c := Vector3(A - 0.95, 0, 2.05 if k == "lormeau" else 0.7); b(c + Vector3(0, 0.74, 0), Vector3(0.75, 0.05, 2.4), _noir()); mur(c + Vector3(0, 0.4, 0), Vector3(0.75, 0.8, 2.4)); for s in [-1.1, 1.1]: b(c + Vector3(0, 0.36, s), Vector3(0.7, 0.72, 0.05), _noir())
	for s in [-0.7, 0.0, 0.7]: ecran(c + Vector3(0.12, 0.765, s), -PI / 2, 0.6, S.ecran if s == 0.0 else 2); b(c + Vector3(-0.16, 0.775, s), Vector3(0.14, 0.016, 0.42), _noir())
	var hau := 0.80 if k != "lormeau" else 0.62
	for i in 6: var q := Vector3(A - 0.09, 1.55 + (i / 3) * (hau + 0.05), c.z + ((i % 3) - 1) * (hau * 1.6 + 0.05)); if i < 3 or k != "lormeau": b(q + Vector3(0, 0.04, 0), Vector3(0.05, hau, hau * 1.6), _noir()); image(q + Vector3(-0.03, 0.04, 0), -PI / 2, hau * 1.6 - 0.05, hau - 0.05, S.ecran if i != 4 else [5, 6, 7, 0][g.randi() % 4])
	objet("chaise", c + Vector3(-0.95, 0, 0.2), PI / 2 - 0.4, 0.95, false); lampe(c + Vector3(-0.6, 1.6, 0), Color(0.45, 0.72, 1.0), 0.9, 4.5)
	butins.append({"p": c + Vector3(-0.35, 0.95, 0), "n": {"codes": "Copier les codes d’alarme", "comptes": "Copier les accès aux comptes", "freq": "Copier les fréquences de la police", "plans": "Copier les plans des agences"}[S.vol], "obj": {"acces": 2}, "cash": 0.0, "dur": 9.0, "bruit": 2, "type": "vol", "vol": S.vol, "nb": S.nb})
func _lumieres() -> void:
	var jo := nuit < 0.5; var pan := lum(Color(1.0, 0.97, 0.92), 2.2) if jo else lum(Color(0.62, 0.70, 0.82), 0.10)
	_faux_plafond()
	for x in [-9.0, -6.05, -3.1, 0.6]: for z in [-7.4, -3.9, -0.4, 2.8]: b(Vector3(x, HB - 0.01, z), Vector3(0.62, 0.03, 1.24), pan)
	for q in [[-7.6, 6.7], [0, 5.6], [0, 7.6], [7.4, 6.4], [7.6, -4.6], [7.6, -7.4], [7.6, 0.6]]: b(Vector3(q[0], HB - 0.01, q[1]), Vector3(1.24, 0.03, 0.62), pan)
	if jo:
		for q in [[-8.0, -5.6, 1.5], [-8.0, 0.4, 1.5], [-2.2, -5.6, 1.6], [-2.2, 0.4, 1.6], [2.6, -3.0, 1.2], [0, 6.4, 1.7], [-7.6, 6.7, 1.3], [7.4, 6.6, 1.3], [7.6, -6.0, 1.4], [7.6, 1.0, 1.1]]: lampe(Vector3(q[0], HB - 0.6, q[1]), Color(1.0, 0.96, 0.90), q[2], 7.5)
	else:   # la nuit : l'accueil en veilleuse, deux lampes oubliées, la lune par les fenêtres et le vert de la sortie
		lampe(Vector3(0, HB - 0.6, 6.4), Color(1.0, 0.82, 0.62), 1.0, 7.0); lampe(Vector3(0, 2.2, B - 0.6), Color(0.2, 1.0, 0.45), 0.7, 3.5); lampe(Vector3(6.4, 1.6, 7.6), Color(0.7, 0.85, 1.0), 0.7, 4.5); lampe(Vector3(7.6, 2.2, -6.0), Color(1.0, 0.72, 0.45), 0.9, 5.5)
		for q in [Vector3(-8.7, 0, -6.3), Vector3(-3.4, 0, -2.8)]: pose("desk_lamp_arm_01", q + Vector3(1.45, 0.76, 0.3), PI, 0.55, false); lampe(q + Vector3(1.2, 1.35, 0.4), Color(1.0, 0.74, 0.46), 1.3, 4.6)
		for q in [Vector3(-9.6, 1.9, -7.4), Vector3(-9.6, 1.9, 0.6), Vector3(-1.0, 1.9, -8.0), Vector3(2.6, 1.9, -5.0)]: lampe(q, Color(0.50, 0.66, 1.0), 0.8, 7.0)

## les rails des dalles, le cadre des luminaires, les grilles d'air et les détecteurs
func _faux_plafond() -> void:
	var ra := mat("", Color(0.80, 0.81, 0.82), 1, 0.5); var y := HB - 0.003; var i := -A + 0.62
	while i < A: b(Vector3(i, y, 0), Vector3(0.024, 0.010, P), ra); i += 0.62
	i = -B + 1.24
	while i < B: b(Vector3(0, y, i), Vector3(W, 0.010, 0.024), ra); i += 1.24
	for x in [-9.0, -6.05, -3.1, 0.6]: for z in [-7.4, -3.9, -0.4, 2.8]:
		for s in [-1.0, 1.0]: b(Vector3(x + s * 0.325, HB - 0.014, z), Vector3(0.035, 0.04, 1.30), ra); b(Vector3(x, HB - 0.014, z + s * 0.635), Vector3(0.68, 0.04, 0.035), ra)
	for q in [[-7.6, -5.6], [-4.6, 1.2], [-0.9, -5.6], [2.2, 1.2], [1.6, 5.6], [7.4, 4.9], [7.4, -2.0]]:
		b(Vector3(q[0], HB - 0.012, q[1]), Vector3(0.58, 0.03, 0.58), ra); for k in 6: b(Vector3(q[0], HB - 0.030, q[1] - 0.21 + k * 0.084), Vector3(0.48, 0.012, 0.030), mat("", Color(0.10, 0.11, 0.12), 1, 0.8))
		cyl(Vector3(q[0] + 0.95, HB - 0.022, q[1] + 0.3), 0.055, 0.045, _blanc()); cyl(Vector3(q[0] + 0.95, HB - 0.048, q[1] + 0.3), 0.008, 0.008, lum(Color(1.0, 0.15, 0.10), 2.5))

# ───── marcher : une grille pour que le gardien contourne les tables
func _zone(p: Vector3, t: Vector3, r: float) -> Rect2i:
	var d := Vector2(absf(cos(r)) * t.x + absf(sin(r)) * t.z, absf(sin(r)) * t.x + absf(cos(r)) * t.z) / 2; var a := (Vector2(p.x, p.z) - d + Vector2(A, B)) / 0.4; var z := (Vector2(p.x, p.z) + d + Vector2(A, B)) / 0.4
	var i := Vector2i(a.floor()); return Rect2i(i, Vector2i(z.ceil()) - i).intersection(grille.region)
func preparer() -> void:
	grille.region = Rect2i(0, 0, int(A * 5), int(B * 5)); grille.cell_size = Vector2(0.4, 0.4); grille.offset = Vector2(-A + 0.2, -B + 0.2); grille.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grille.update()
	for s: CollisionShape3D in corps.get_children(): var t: Vector3 = (s.shape as BoxShape3D).size; if s.position.y - t.y / 2 < 1.8: grille.fill_solid_region(_zone(s.position, t, s.rotation.y))
func chemin(a: Vector3, z: Vector3) -> PackedVector2Array:
	var i := _libre(a); var j := _libre(z); return grille.get_point_path(i, j, true)
func _libre(p: Vector3) -> Vector2i:   # la case libre la plus proche
	var c := Vector2i(((Vector2(p.x, p.z) + Vector2(A, B)) / 0.4).floor()).clamp(Vector2i.ZERO, grille.region.size - Vector2i.ONE); if not grille.is_point_solid(c): return c
	for r in range(1, 5): for x in range(-r, r + 1): for y in range(-r, r + 1): var q := c + Vector2i(x, y); if grille.region.has_point(q) and not grille.is_point_solid(q): return q
	return c
