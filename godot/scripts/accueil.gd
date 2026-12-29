class_name Accueil extends Piece
## L'intérieur du commissariat, de l'hôpital et de la caserne. Ici, ce qui se voit et où sont les choses ; ce qu'on y fait est dans secours.gd.
## L'entrée est au sud (+Z), on avance vers le nord. Les endroits réservés au personnel sont dans `zones`.
const D := {"police": [24.0, 20.0, 3.3], "hopital": [26.0, 20.0, 3.1], "caserne": [28.0, 20.0, 5.4]}
var k := ""
var W := 24.0; var L := 20.0; var H := 3.3
var nuit := 0.0
var pts := {}
var gens: Array = []
var zones: Array = []          # {r: Rect2 (x, z), n}
var verrous := {}              # nom -> {n: le battant, c: ce qui bloque, p}
var malades: Array = []
var t := 0.0
var blanc: StandardMaterial3D

func _init(lieu: String, nuit0 := 0.0) -> void:
	super._init(); Maison.charger(); k = lieu; nuit = nuit0; W = D[k][0]; L = D[k][1]; H = D[k][2]; o = Vector3(0, -800, 0); position = o; g.seed = hash(k); blanc = mat("platre", Color(0.90, 0.90, 0.88), 0.35, 0.9)
	env.ambient_light_energy = 0.72; env.ambient_light_color = Color(0.96, 0.95, 0.93); call("_" + k); finir(); sonde(Vector3(0, H / 2, 0), Vector3(W, H, L), Color(0.8, 0.84, 0.9), 0.5)
func interdit(p: Vector3) -> String:   # p : dans la salle
	for z in zones: if z.r.has_point(Vector2(p.x, p.z)): return z.n
	return ""

# ───── les morceaux
func _uni(c: Color, r := 0.6, m := 0.0) -> StandardMaterial3D: return mat("", c, 1, r, m)
func _boite_(sol: Material, mu: Material, plaf: Material, bande = null, bas: Material = null) -> void:
	b(Vector3(0, -0.1, 0), Vector3(W + 0.4, 0.2, L + 0.4), sol, true); b(Vector3(0, H + 0.1, 0), Vector3(W + 0.4, 0.2, L + 0.4), plaf, true)
	for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 + 0.1), H / 2, 0), Vector3(0.2, H, L), mu, true)
	b(Vector3(0, H / 2, -L / 2 - 0.1), Vector3(W + 0.4, H, 0.2), mu, true)
	if bande:
		for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.012), 1.15, 0), Vector3(0.025, 0.22, L), bande)
		b(Vector3(0, 1.15, -L / 2 + 0.012), Vector3(W, 0.22, 0.025), bande)
	if bas:
		for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.008), 0.52, 0), Vector3(0.018, 1.04, L), bas)
		b(Vector3(0, 0.52, -L / 2 + 0.008), Vector3(W, 1.04, 0.018), bas)
	if H < 4.0:   # les rails du faux plafond
		var ra := _uni(Color(0.78, 0.79, 0.80), 0.6); for i in int(W / 1.2): b(Vector3(-W / 2 + 0.6 + i * 1.2, H - 0.004, 0), Vector3(0.03, 0.012, L), ra)
		for i in int(L / 1.2): b(Vector3(0, H - 0.004, -L / 2 + 0.6 + i * 1.2), Vector3(W, 0.012, 0.03), ra)
	for s in [-1.0, 1.0]: b(Vector3(s * (W / 2 - 0.015), 0.06, 0), Vector3(0.03, 0.12, L), _uni(Color(0.16, 0.17, 0.19)))
## la façade vitrée, de x0 à x1, avec la porte en xp ; derrière, la rue
func _vitrine(xp: float, mu: Material, x0: float, x1: float) -> void:
	var z := L / 2 + 0.1; var a := _uni(Color(0.13, 0.14, 0.16), 0.35, 0.7); var h := minf(H, 3.0)
	b(Vector3((-W / 2 + x0) / 2, H / 2, z), Vector3(x0 + W / 2, H, 0.2), mu); b(Vector3((W / 2 + x1) / 2, H / 2, z), Vector3(W / 2 - x1, H, 0.2), mu); if H > h: b(Vector3((x0 + x1) / 2, (H + h) / 2, z), Vector3(x1 - x0, H - h, 0.2), mu)
	mur(Vector3(0, H / 2, z), Vector3(W, H, 0.2)); var v := StandardMaterial3D.new(); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.albedo_color = Color(0.55, 0.68, 0.74, 0.13); v.roughness = 0.04; v.metallic = 0.4; b(Vector3((x0 + x1) / 2, h / 2, z), Vector3(x1 - x0, h, 0.02), v)
	var n := int(round((x1 - x0) / 1.5)); for i in n + 1: b(Vector3(x0 + (x1 - x0) * i / n, h / 2, z), Vector3(0.07, h, 0.12), a)
	for y in [0.04, 2.25, h - 0.04]: b(Vector3((x0 + x1) / 2, y, z), Vector3(x1 - x0, 0.08, 0.12), a)
	for s in [-1.0, 1.0]: b(Vector3(xp + s * 0.12, 1.05, z - 0.09), Vector3(0.03, 0.5, 0.04), _uni(Color(0.8, 0.8, 0.82), 0.2, 0.9))
	b(Vector3(xp, 0.008, L / 2 - 0.9), Vector3(2.4, 0.016, 1.5), _uni(Color(0.09, 0.09, 0.10), 1.0)); b(Vector3(xp, 2.45, L / 2 - 0.06), Vector3(0.62, 0.2, 0.06), lum(Color(0.12, 0.85, 0.35), 1.4)); _dit(Vector3(xp, 2.45, L / 2 - 0.10), "SORTIE", 0.13, Color.WHITE, PI)
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(44, 22); m.mesh = q; var e := StandardMaterial3D.new(); e.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; e.albedo_texture = load("res://assets/tex/rue_%s.webp" % ("nuit" if nuit > 0.5 else "jour")); e.albedo_color = Color.WHITE * 1.3; m.material_override = e; m.position = Vector3(xp, 2.8, z + 9.0); m.rotation.y = PI; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	pts.entree = Vector3(xp, 0, L / 2 - 1.4); pts.sortie = Vector3(xp, 0, L / 2 - 0.6)
func _dalle(p: Vector2, f := 1.5, ray := 6.5, c := Color(0.94, 0.97, 1.0)) -> void: b(Vector3(p.x, H - 0.02, p.y), Vector3(1.2, 0.04, 0.6), lum(c, 2.6)); var l := lampe(Vector3(p.x, H - 0.45, p.y), c, f, ray); l.light_specular = 0.15
func _dit(p: Vector3, x: String, h: float, c: Color, r := 0.0, al := 1) -> void:
	Hud.polices(); var l := Label3D.new(); l.text = x; l.font = Hud.T2; l.font_size = 72; l.pixel_size = h / 72.0; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation.y = r; l.double_sided = false; l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al]; l.shaded = false; add_child(l)
func _plaque(p: Vector3, x: String, r := 0.0, c := Color(0.05, 0.12, 0.30)) -> void: var w := 0.14 + x.length() * 0.088; b(p, Vector3(w, 0.24, 0.03), _uni(c, 0.4), false, r); _dit(p + Basis(Vector3.UP, r) * Vector3(0, 0, 0.02), x, 0.15, Color.WHITE, r)
func _gens(mod: String, p: Vector3, r: float, an: String, role := "", tour := []) -> Dictionary:
	var q := Perso.new(mod); add_child(q); q.equiper(null); q.variante = g.randi() % 3; q.position = p; q.rotation.y = r
	for m: GeometryInstance3D in q.find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d := {"n": q, "p": p, "r": r, "an": an, "mv": 0.0, "role": role, "tour": tour, "i": 0, "att": g.randf() * 3.0, "ph": g.randf() * 6.0}; gens.append(d); return d
## le côté public d'une cloison : soubassement, bande, plinthe, entre les ouvertures
func _lambris(z: float, X: Array, bas: Material, bande: Material) -> void:
	for q in X: var c := Vector3((q[0] + q[1]) / 2.0, 0, z); var w: float = q[1] - q[0]; b(c + Vector3(0, 0.52, 0.066), Vector3(w, 1.04, 0.012), bas); b(c + Vector3(0, 1.15, 0.068), Vector3(w, 0.22, 0.016), bande); b(c + Vector3(0, 0.06, 0.075), Vector3(w, 0.12, 0.03), _uni(Color(0.16, 0.17, 0.19)))
func _affiche(p: Vector3, r: float, w: float, h: float, fond: Color, titre: String, l1 := "", l2 := "", encre := Color.WHITE) -> void:
	var B := Basis(Vector3.UP, r); b(p, Vector3(w + 0.05, h + 0.05, 0.02), _uni(Color(0.12, 0.12, 0.13), 0.4), false, r); b(p + B * Vector3(0, 0, 0.008), Vector3(w, h, 0.018), _uni(fond, 0.5), false, r); b(p + B * Vector3(0, -h * 0.30, 0.012), Vector3(w * 0.8, h * 0.012, 0.014), _uni(encre, 0.6), false, r)
	_dit(p + B * Vector3(0, h * 0.24, 0.022), titre, minf(h * 0.17, w * 1.7 / titre.length()), encre, r); if l1: _dit(p + B * Vector3(0, -h * 0.02, 0.022), l1, minf(h * 0.10, w * 1.7 / l1.length()), Color(encre, 0.9), r)
	if l2: _dit(p + B * Vector3(0, -h * 0.17, 0.022), l2, minf(h * 0.08, w * 1.7 / l2.length()), Color(encre, 0.8), r)
func _horloge(p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var X := B * Basis(Vector3.RIGHT, PI / 2); cyl(p, 0.21, 0.05, _uni(Color(0.10, 0.10, 0.11), 0.4), X); cyl(p + B * Vector3(0, 0, 0.012), 0.185, 0.05, _uni(Color(0.95, 0.95, 0.93), 0.5), X); var h: float = Empire.V().heure
	for q in [[h / 12.0, 0.10, 0.022], [fposmod(h, 1.0), 0.15, 0.014]]: var a: float = q[0] * TAU; b(p + B * Vector3(sin(a) * q[1] / 2, cos(a) * q[1] / 2, 0.042), Vector3(q[2], q[1], 0.006) if absf(cos(a)) > 0.7 else Vector3(q[1], q[2], 0.006), _uni(Color(0.05, 0.05, 0.05)), false, r)
func _extincteur(p: Vector3) -> void: cyl(p + Vector3(0, 0.75, 0), 0.07, 0.42, _uni(Color(0.70, 0.03, 0.03), 0.3)); cyl(p + Vector3(0, 1.0, 0), 0.025, 0.10, _uni(Color(0.08, 0.08, 0.08), 0.4)); b(p + Vector3(0, 1.45, 0), Vector3(0.2, 0.2, 0.05), _uni(Color(0.75, 0.04, 0.04), 0.5))
func _chaises(p: Vector3, n: int, r: float, c: Color) -> Array:   # une rangée de bancs d'attente à deux places
	var B := Basis(Vector3.UP, r); var R := []; var k := (n + 1) / 2
	for i in k:
		var q := p + B * Vector3((i - (k - 1) / 2.0) * 1.20, 0, 0); var m := pose("m:banc_attente", q, r, 1.0, false); m.scale = Vector3(0.80, 1.0, 0.92); Materiel.teindre(m, (c * 2.6).lerp(Color.WHITE, 0.30))
		for s in [-0.29, 0.29]: if R.size() < n: R.append(q + B * Vector3(s, 0, 0.02))
	mur(p + Vector3(0, 0.45, 0), Vector3(k * 1.2, 0.9, 0.5), r); return R
func _guichet(x0: float, x1: float, z: float, face: Material, dessus: Material) -> void:
	var c := Vector3((x0 + x1) / 2, 0, z); b(c + Vector3(0, 0.54, 0), Vector3(x1 - x0, 1.08, 0.6), face); b(c + Vector3(0, 1.10, 0.04), Vector3(x1 - x0 + 0.12, 0.05, 0.78), dessus); b(c + Vector3(0, 0.05, 0.28), Vector3(x1 - x0, 0.10, 0.08), _uni(Color(0.08, 0.08, 0.09))); b(c + Vector3(0, 0.14, 0.315), Vector3(x1 - x0 - 0.2, 0.025, 0.012), lum(Color(0.75, 0.88, 1.0), 1.6)); mur(c + Vector3(0, 1.0, 0), Vector3(x1 - x0, 2.0, 0.6))
func _ecran(p: Vector3, r: float, c := Color(0.30, 0.55, 0.85)) -> void: var B := Basis(Vector3.UP, r); var n := _uni(Color(0.06, 0.06, 0.07), 0.4); b(p + Vector3(0, 0.30, 0), Vector3(0.52, 0.32, 0.03), n, false, r); b(p + B * Vector3(0, 0.30, 0.018), Vector3(0.48, 0.28, 0.006), lum(c, 0.7), false, r); b(p + Vector3(0, 0.07, 0), Vector3(0.05, 0.14, 0.05), n, false, r); b(p + Vector3(0, 0.01, 0), Vector3(0.22, 0.02, 0.16), n, false, r); b(p + B * Vector3(0, 0.012, 0.24), Vector3(0.42, 0.02, 0.14), n, false, r)
func _bureau(p: Vector3, r: float, mod := "", an := "assis", role := "") -> void:   # r : vers qui est assis derrière
	var B := Basis(Vector3.UP, r); var bo := mat("bois_clair", Color(0.86, 0.80, 0.72), 0.7, 0.6); var me := _uni(Color(0.34, 0.36, 0.40), 0.45, 0.6); b(p + Vector3(0, 0.74, 0), Vector3(1.6, 0.04, 0.8), bo, false, r); mur(p + Vector3(0, 0.4, 0), Vector3(1.6, 0.8, 0.8), r)
	for s in [-1.0, 1.0]: b(p + B * Vector3(s * 0.74, 0.36, 0), Vector3(0.05, 0.72, 0.7), me, false, r)
	b(p + B * Vector3(0, 0.45, -0.3), Vector3(1.45, 0.5, 0.03), me, false, r); b(p + B * Vector3(0.5, 0.36, 0.05), Vector3(0.40, 0.60, 0.55), me, false, r); _ecran(p + B * Vector3(-0.2, 0.76, -0.12), r)
	for i in 3: b(p + B * Vector3(0.45 + 0.03 * i, 0.77 + i * 0.012, 0.1 - i * 0.02), Vector3(0.21, 0.01, 0.30), _uni([Color(0.94, 0.94, 0.90), Color(0.80, 0.70, 0.45), Color(0.92, 0.92, 0.90)][i], 0.9), false, r + 0.1 * i)
	cyl(p + B * Vector3(-0.62, 0.81, 0.15), 0.035, 0.09, _uni(Color(0.7, 0.2, 0.15))); var c := p + B * Vector3(0, 0, 0.72)
	var ch := pose("m:chaise_bureau", c + B * Vector3(0, 0, 0.06), r + PI, 0.95, false); if ch: Materiel.teindre(ch, Color(0.55, 0.60, 0.72))
	_telephone(p + B * Vector3(0.22, 0.76, -0.22), r + 0.3); pose("desk_lamp_arm_01", p + B * Vector3(-0.66, 0.76, -0.22), r + 2.4, 0.6, false)
	if mod: _gens(mod, c, r + PI, an, role)
func _plante(p: Vector3) -> void: cyl(p + Vector3(0, 0.17, 0), 0.23, 0.34, _uni(Color(0.20, 0.21, 0.23), 0.5), Basis.IDENTITY, 0.18); var q := pose("m:pachira_aquatica_01", p + Vector3(0, 0.20, 0), g.randf() * TAU, 1.15, false); mur(p + Vector3(0, 0.5, 0), Vector3(0.45, 1.0, 0.45)); q.layers = 2
func _telephone(p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var n := _uni(Color(0.09, 0.09, 0.10), 0.35); var X := B * Basis(Vector3.RIGHT, 0.22); b(p + Vector3(0, 0.03, 0), Vector3(0.18, 0.035, 0.20), n, false, r)
	b(p + B * Vector3(-0.06, 0.062, 0), Vector3(0.045, 0.028, 0.20), n, false, r); b(p + B * Vector3(0.035, 0.052, -0.055), Vector3(0.09, 0.008, 0.05), lum(Color(0.45, 0.62, 0.55), 0.5), false, r)
	for k in 9: b(p + B * Vector3(0.008 + (k % 3) * 0.027, 0.052, 0.0 + (k / 3) * 0.026), Vector3(0.018, 0.010, 0.016), _uni(Color(0.72, 0.73, 0.75), 0.5), false, r)
## ce qui traîne sur un comptoir d'accueil : la vitre et son passe-papiers, les dépliants, les formulaires, les stylos
func _comptoir(x0: float, x1: float, z: float, c: Color) -> void:
	var v := StandardMaterial3D.new(); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.albedo_color = Color(0.72, 0.84, 0.88, 0.12); v.roughness = 0.04; v.metallic = 0.3; var al := _uni(Color(0.62, 0.64, 0.67), 0.3, 0.85); var n := maxi(2, int(round((x1 - x0) / 1.4))); var w := (x1 - x0) / n
	for i in n:
		var x := x0 + (i + 0.5) * w; b(Vector3(x, 1.62, z + 0.24), Vector3(w - 0.05, 0.62, 0.012), v)
		for s in [-1.0, 1.0]: cyl(Vector3(x + s * (w / 2 - 0.03), 1.53, z + 0.24), 0.012, 0.82, al)
		b(Vector3(x, 1.94, z + 0.24), Vector3(w, 0.022, 0.03), al); b(Vector3(x, 1.133, z + 0.30), Vector3(0.40, 0.012, 0.22), al)
	for i in 3:   # le présentoir : trois piles de dépliants
		var q := Vector3(x1 - 0.55 + i * 0.16, 1.125, z + 0.34); b(q + Vector3(0, 0.06, 0.02), Vector3(0.13, 0.12, 0.03), _uni(Color(0.82, 0.86, 0.88), 0.2)); b(q + Vector3(0, 0.12, 0), Vector3(0.105, 0.21, 0.018), _uni([c, Color(0.90, 0.88, 0.82), Color(0.82, 0.45, 0.12)][i], 0.6)); b(q + Vector3(0, 0.185, 0.011), Vector3(0.085, 0.03, 0.002), _uni(Color(0.95, 0.95, 0.95), 0.7))
	for i in 5: b(Vector3(x0 + 0.62 + 0.012 * (i % 3), 1.128 + i * 0.006, z + 0.12), Vector3(0.21, 0.005, 0.30), _uni(Color(0.95, 0.95, 0.93) if i % 2 else Color(0.90, 0.93, 0.97), 0.9), false, 0.06 * (i - 2))
	cyl(Vector3(x0 + 0.36, 1.17, z + 0.20), 0.036, 0.10, _uni(Color(0.12, 0.13, 0.15), 0.4)); for i in 4: cyl(Vector3(x0 + 0.345 + i * 0.011, 1.24, z + 0.20 + 0.008 * (i % 2)), 0.004, 0.12, _uni([Color(0.05, 0.15, 0.6), Color(0.7, 0.05, 0.05), Color(0.05, 0.05, 0.05), Color(0.05, 0.4, 0.15)][i], 0.4), Basis(Vector3.BACK, 0.12 * (i - 1.5)))
	_telephone(Vector3((x0 + x1) / 2 - 0.1, 1.125, z - 0.06), PI)
## la poubelle à pédale et le distributeur de tickets
func _tickets(p: Vector3, c: Color) -> void:
	cyl(p + Vector3(0, 0.02, 0), 0.17, 0.04, _uni(Color(0.2, 0.2, 0.22), 0.4, 0.7)); cyl(p + Vector3(0, 0.55, 0), 0.03, 1.1, _uni(Color(0.6, 0.62, 0.65), 0.3, 0.8)); b(p + Vector3(0, 1.20, 0), Vector3(0.26, 0.34, 0.14), _uni(c, 0.35)); b(p + Vector3(0, 1.26, 0.072), Vector3(0.18, 0.13, 0.006), lum(Color(0.75, 0.90, 1.0), 0.9)); b(p + Vector3(0, 1.10, 0.075), Vector3(0.10, 0.012, 0.012), _uni(Color(0.03, 0.03, 0.03))); b(p + Vector3(0, 1.07, 0.09), Vector3(0.06, 0.06, 0.002), _uni(Color(0.96, 0.96, 0.95), 0.9)); _dit(p + Vector3(0, 1.26, 0.078), "TICKET", 0.05, Color(0.05, 0.15, 0.3)); mur(p + Vector3(0, 0.6, 0), Vector3(0.3, 1.2, 0.3))
func _casiers(p: Vector3, n: int, r: float, c: Color) -> void:
	var B := Basis(Vector3.UP, r); var w := n * 0.52; var k := maxi(1, roundi(w / 2.0))   # de vrais vestiaires en tôle
	for i in k: var m := pose("m:casier", p + B * Vector3((i - (k - 1) / 2.0) * w / k, 0, 0), r, 1.0, false); m.scale = Vector3(w / k / 2.0, 1.0, 1.0); Materiel.teindre(m, c.lerp(Color.WHITE, 0.55))
	mur(p + Vector3(0, 0.95, 0), Vector3(n * 0.52, 1.9, 0.5), r)
func _rayonnage(p: Vector3, l: float, r: float, quoi: String) -> void:
	var B := Basis(Vector3.UP, r); var a := _uni(Color(0.50, 0.52, 0.55), 0.4, 0.7); for s in [-1.0, 1.0]: for d in [-0.2, 0.2]: b(p + B * Vector3(s * l / 2, 1.0, d), Vector3(0.04, 2.0, 0.04), a, false, r)
	for y in 4:
		b(p + B * Vector3(0, 0.25 + y * 0.52, 0), Vector3(l, 0.03, 0.46), a, false, r); var x := -l / 2 + 0.2
		while x < l / 2 - 0.2:
			var w := g.randf_range(0.22, 0.42); var h := g.randf_range(0.16, 0.36); var c: Color = ([Color(0.62, 0.48, 0.32), Color(0.58, 0.44, 0.29), Color(0.70, 0.55, 0.38), Color(0.15, 0.20, 0.32)] if quoi == "scelles" else [Color(0.90, 0.93, 0.94), Color(0.25, 0.60, 0.62), Color(0.85, 0.30, 0.28), Color(0.95, 0.85, 0.40)])[g.randi() % 4]
			b(p + B * Vector3(x + w / 2, 0.27 + y * 0.52 + h / 2, 0), Vector3(w - 0.03, h, 0.34), _uni(c, 0.85), false, r); if g.randf() < 0.6: b(p + B * Vector3(x + w / 2, 0.27 + y * 0.52 + h * 0.5, 0.175), Vector3(w * 0.5, h * 0.35, 0.006), _uni(Color(0.95, 0.94, 0.88) if quoi != "scelles" else Color(0.90, 0.78, 0.15)), false, r)
			x += w + 0.02
	mur(p + Vector3(0, 1.0, 0), Vector3(l, 2.0, 0.48), r)
func _verrou(n: String, p: Vector3, r: float, w: float, h: float, c: Color) -> void:   # une porte fermée, qu'on pourra ouvrir
	var a := Node3D.new(); a.position = p; a.rotation.y = r; add_child(a); var m := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(w, h, 0.07); m.mesh = x; m.material_override = _uni(c, 0.45, 0.3); m.position = Vector3(w / 2, h / 2, 0); a.add_child(m)
	var z := MeshInstance3D.new(); var y := BoxMesh.new(); y.size = Vector3(0.10, 0.16, 0.12); z.mesh = y; z.material_override = _uni(Color(0.75, 0.76, 0.78), 0.3, 0.8); z.position = Vector3(w - 0.12, 1.02, 0); a.add_child(z); verrous[n] = {"n": a, "c": mur(p + Basis(Vector3.UP, r) * Vector3(w / 2, h / 2, 0), Vector3(w, h, 0.1), r), "p": p + Basis(Vector3.UP, r) * Vector3(w / 2, 0, 0), "r": r}
func ouvrir(n: String) -> void:
	var q: Dictionary = verrous[n]; if not q.c: return
	q.c.queue_free(); q.c = null; q.n.rotation.y = q.r - 1.75
func _barreaux(a: Vector2, z: Vector2, h: float) -> void:   # une grille entre deux points
	var m := _uni(Color(0.24, 0.26, 0.30), 0.4, 0.8); var d := z - a; var l := d.length(); d /= l; for i in int(l / 0.12) + 1: var p := a + d * i * 0.12; cyl(Vector3(p.x, h / 2, p.y), 0.014, h, m)
	var c := (a + z) / 2; var r := atan2(-d.y, d.x); for y in [0.06, h * 0.45, h - 0.06]: b(Vector3(c.x, y, c.y), Vector3(l, 0.06, 0.05), m, false, r)
	mur(Vector3(c.x, h / 2, c.y), Vector3(l, h, 0.1), r)
func _lit(p: Vector3, r: float, mod := "", rideau := true) -> void:   # un lit d'hôpital, la tête du côté -Z avant rotation
	var B := Basis(Vector3.UP, r); var a := _uni(Color(0.80, 0.82, 0.84), 0.3, 0.6); var dr := _uni(Color(0.55, 0.80, 0.80), 0.95)
	var li := pose("m:lit_medical", p, r, 1.0, false); li.scale = Vector3(0.80, 0.94, 1.03); mur(p + Vector3(0, 0.5, 0), Vector3(0.95, 1.0, 2.1), r)
	pose("m:perfusion", p + B * Vector3(0.86, 0, -0.80), r + 0.4, 1.0, false); var mt := p + B * Vector3(-0.80, 0, -0.80)   # la potence, le chariot et son moniteur
	b(mt + Vector3(0, 0.50, 0), Vector3(0.44, 0.72, 0.42), _uni(Color(0.86, 0.88, 0.89), 0.4), false, r); for y in 3: b(mt + Vector3(0, 0.27 + y * 0.23, 0) + B * Vector3(0, 0, 0.213), Vector3(0.39, 0.20, 0.012), _uni(Color(0.42, 0.66, 0.74), 0.4), false, r); b(mt + Vector3(0, 0.32 + y * 0.23, 0) + B * Vector3(0, 0, 0.228), Vector3(0.16, 0.014, 0.018), a, false, r)
	for x in [-0.18, 0.18]: for z in [-0.17, 0.17]: cyl(mt + B * Vector3(x, 0.05, z), 0.045, 0.025, _uni(Color(0.1, 0.1, 0.1)), Basis(Vector3.RIGHT, PI / 2))
	pose("m:moniteur", mt + Vector3(0, 0.87, 0), r, 1.0, false)
	if rideau:   # le rideau replié contre le mur, sur sa tringle
		for s in [-1.0, 1.0]:
			cyl(p + B * Vector3(s * 1.30, 2.24, -0.20), 0.012, 2.0, a, B * Basis(Vector3.RIGHT, PI / 2))
			for j in 13: cyl(p + B * Vector3(s * 1.30 + (0.035 if j % 2 else -0.035), 1.24, -1.12 + j * 0.075), 0.052, 1.96, dr, Basis.IDENTITY, 0.044)
	if mod:
		mou(p + B * Vector3(0, 0.76, 0.42), Vector3(0.92, 0.26, 1.16), mat("rideau", Color(0.62, 0.88, 0.98), 1.2, 1.0), r, 0.018); malades.append({"p": p, "r": r}); _gens(mod, p + Vector3(0, 0.60, 0), r + PI, "lie", "malade")

# ───── le commissariat
func _police() -> void:
	var mu := mat("platre", Color(0.80, 0.83, 0.86), 0.35, 0.9); var bl := _uni(Color(0.04, 0.12, 0.36), 0.45); _boite_(mat("carrelage", Color(0.60, 0.62, 0.65), 0.55, 0.35), mu, mat("plafond", Color(0.92, 0.92, 0.90), 0.5, 0.95), bl, _uni(Color(0.30, 0.35, 0.44), 0.5)); _vitrine(0.0, mu, -6.0, 6.0)
	# le hall
	_guichet(-3.4, 3.4, 4.2, mat("bois_clair", Color(0.72, 0.74, 0.78), 0.6, 0.55), _uni(Color(0.12, 0.13, 0.16), 0.25)); for x in [-1.6, 1.6]: _ecran(Vector3(x, 1.12, 4.1), PI)
	b(Vector3(0, 2.55, 2.10), Vector3(5.2, 0.8, 0.06), bl); _dit(Vector3(0, 2.62, 2.14), "POLICE NATIONALE", 0.34, Color.WHITE); _dit(Vector3(0, 2.32, 2.14), "ACCUEIL DU PUBLIC", 0.14, Color(0.75, 0.85, 1.0))
	_gens("Business_Female_01", Vector3(-1.4, 0, 3.4), 0.0, "idle_neutral_01", "vue"); _gens("Police_Male_07", Vector3(1.7, 0, 3.4), 0.0, "work_table", "vue"); pts.accueil = Vector3(-1.4, 0, 5.1)
	_comptoir(-3.4, 3.4, 4.2, bl.albedo_color); _tickets(Vector3(-4.3, 0, 5.2), bl.albedo_color); for s in [-1.0, 1.0]: pose("m:cordon", Vector3(s * 3.3, 0, 7.2), 0.0, 1.0, false)
	for c in [Vector3(-11.75, 2.85, 2.5), Vector3(11.75, 2.85, 9.4)]: pose("m:security_camera_01", c, 0.8 if c.x < 0 else -2.4, 1.0, false)
	var A := _chaises(Vector3(-11.3, 0, 6.2), 5, PI / 2, Color(0.10, 0.20, 0.44)); var i := 0; for m in ["Male_Adult_11", "Female_Adult_08", "Male_Adult_18"]: _gens(m, A[[0, 2, 4][i]], PI / 2, "assis"); i += 1
	pose("m:fontaine", Vector3(11.6, 0, 2.7), -PI / 2); _chaises(Vector3(-5.6, 0, 9.3), 4, PI, Color(0.10, 0.20, 0.44)); _plante(Vector3(-11.2, 0, 9.0)); _plante(Vector3(10.9, 0, 9.0)); b(Vector3(5.6, 0.95, 9.7), Vector3(0.9, 1.9, 0.5), _uni(Color(0.55, 0.05, 0.05), 0.4), true); b(Vector3(5.6, 1.2, 9.44), Vector3(0.7, 1.1, 0.02), lum(Color(0.95, 0.85, 0.75), 0.9))
	# les avis de recherche, à droite
	b(Vector3(11.96, 1.75, 6.0), Vector3(0.05, 1.7, 4.4), mat("liege", Color(0.9, 0.8, 0.66), 0.8, 0.95)); _plaque(Vector3(11.93, 2.78, 6.0), "AVIS DE RECHERCHE", -PI / 2, Color(0.55, 0.05, 0.05))
	for j in 8: var q := Vector3(11.92, 2.15 - (j / 4) * 0.82, 7.65 - (j % 4) * 1.1); b(q, Vector3(0.012, 0.68, 0.50), _uni(Color(0.94, 0.93, 0.88), 0.9)); b(q + Vector3(-0.008, 0.06, 0), Vector3(0.01, 0.36, 0.34), _uni([Color(0.35, 0.38, 0.42), Color(0.42, 0.36, 0.32)][j % 2], 0.9)); b(q + Vector3(-0.014, 0.10, 0), Vector3(0.01, 0.16, 0.12), _uni([Color(0.72, 0.56, 0.46), Color(0.45, 0.31, 0.24), Color(0.80, 0.66, 0.56)][j % 3], 0.9)); b(q + Vector3(-0.013, -0.06, 0), Vector3(0.01, 0.12, 0.26), _uni(Color(0.12, 0.13, 0.16), 0.9)); _dit(q + Vector3(-0.02, 0.29, 0), "RECHERCHÉ", 0.065, Color(0.6, 0.05, 0.05), -PI / 2); _dit(q + Vector3(-0.02, -0.21, 0), ["Vol à main armée", "Trafic", "Évasion", "Braquage"][j % 4], 0.048, Color(0.1, 0.1, 0.1), -PI / 2)
	# la cloison du personnel
	cloison(Vector2(-12, 2), Vector2(12, 2), 0, H, mu, [[4.0, 1.2, 2.2], [15.0, 1.2, 2.2]]); for u in [4.0, 15.0]: huis(Vector2(-12, 2), Vector2(12, 2), u, 1.2, 2.2, Color(0.30, 0.38, 0.50), "", true)
	_lambris(2.0, [[-12.0, -8.6], [-7.4, 2.4], [3.6, 12.0]], _uni(Color(0.30, 0.35, 0.44), 0.5), bl); _horloge(Vector3(-4.2, 2.62, 2.09), 0.0)
	_affiche(Vector3(-10.4, 1.95, 2.08), 0.0, 0.8, 1.1, Color(0.05, 0.14, 0.42), "17", "POLICE SECOURS", "Appel gratuit, jour et nuit"); _affiche(Vector3(-5.6, 1.95, 2.08), 0.0, 0.8, 1.1, Color(0.70, 0.12, 0.08), "ON VOUS ÉCOUTE", "Déposer une plainte", "Demandez à l’accueil"); _affiche(Vector3(5.4, 1.95, 2.08), 0.0, 1.5, 1.0, Color(0.93, 0.93, 0.90), "LIBERTÉ ÉGALITÉ FRATERNITÉ", "Charte de l’accueil du public", "", Color(0.08, 0.12, 0.30)); _affiche(Vector3(7.8, 1.95, 2.08), 0.0, 0.8, 1.1, Color(0.92, 0.70, 0.08), "ATTENTION", "aux pickpockets", "Gardez vos affaires près de vous", Color(0.08, 0.08, 0.08)); _extincteur(Vector3(10.6, 0, 2.18))
	for q in [[10.0, Color(0.03, 0.12, 0.45), Color(0.75, 0.05, 0.08)]]: cyl(Vector3(q[0] - 0.9, 1.1, 2.6), 0.02, 2.2, _uni(Color(0.75, 0.62, 0.25), 0.3, 0.8)); for j in 3: b(Vector3(q[0] - 0.74 + j * 0.12, 1.65, 2.6 + 0.03 * (j % 2)), Vector3(0.13, 0.95, 0.04), _uni([q[1], Color(0.92, 0.92, 0.92), q[2]][j], 0.9))
	_affiche(Vector3(-11.96, 1.95, 7.4), PI / 2, 0.9, 1.2, Color(0.05, 0.14, 0.42), "REJOIGNEZ-NOUS", "La police recrute", "Concours ouvert"); _affiche(Vector3(-11.96, 1.95, 5.2), PI / 2, 0.9, 1.2, Color(0.90, 0.90, 0.88), "VOL À LA TIRE", "Les bons réflexes", "", Color(0.1, 0.1, 0.2)); _plaque(Vector3(-8, 2.42, 2.08), "PERSONNEL"); _plaque(Vector3(3, 2.42, 2.08), "GARDE À VUE", 0.0, Color(0.55, 0.05, 0.05))
	cloison(Vector2(1.4, 2), Vector2(1.4, -10), 0, H, mu)
	# les bureaux
	_bureau(Vector3(-9.6, 0, -1.6), 0.0, "Police_Male_07", "assis", "vue"); _bureau(Vector3(-5.4, 0, -1.6), 0.0, "Business_Female_03", "assis", "vue"); _bureau(Vector3(-1.4, 0, -1.6), 0.0); _bureau(Vector3(-1.4, 0, -5.4), 0.0, "Police_Male_07", "assis", "vue"); _bureau(Vector3(-3.9, 0, -5.4), 0.0)
	for x in 5: b(Vector3(1.0, 0.65, -9.4 + x * 0.52), Vector3(0.6, 1.3, 0.48), _uni(Color(0.42, 0.45, 0.48), 0.45, 0.5)); b(Vector3(0.69, 0.95, -9.4 + x * 0.52), Vector3(0.02, 0.03, 0.16), _uni(Color(0.75, 0.75, 0.76), 0.3, 0.8))
	mur(Vector3(1.0, 0.65, -8.36), Vector3(0.6, 1.3, 2.6)); b(Vector3(-3.0, 1.75, -9.95), Vector3(3.6, 1.5, 0.05), mat("liege", Color(0.9, 0.8, 0.66), 0.8, 0.95)); _dit(Vector3(-3.0, 2.38, -9.91), "AFFAIRE DU GANG DE VALMÈRE", 0.13, Color(0.6, 0.04, 0.04))
	for j in 9: var q := Vector3(-4.4 + (j % 5) * 0.7 + 0.1 * (j / 5), 2.0 - (j / 5) * 0.6, -9.915); b(q, Vector3(0.36, 0.42, 0.01), _uni(Color(0.95, 0.95, 0.92), 0.9)); b(q + Vector3(0, 0.05, 0.008), Vector3(0.28, 0.24, 0.006), _uni([Color(0.30, 0.34, 0.38), Color(0.55, 0.45, 0.35), Color(0.20, 0.25, 0.35)][j % 3], 0.9)); if j % 5 < 4 and j < 8: b(q + Vector3(0.35, 0.18, 0.02), Vector3(0.70, 0.008, 0.004), _uni(Color(0.75, 0.04, 0.04)), false)
	# le bureau vitré du lieutenant Costa
	var vi := StandardMaterial3D.new(); vi.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vi.albedo_color = Color(0.6, 0.72, 0.78, 0.16); vi.roughness = 0.05; vi.metallic = 0.4; var al := _uni(Color(0.16, 0.17, 0.20), 0.4, 0.6)
	b(Vector3(-9.6, 0.5, -5.6), Vector3(4.8, 1.0, 0.08), mu, true); b(Vector3(-9.6, 1.75, -5.6), Vector3(4.8, 1.5, 0.02), vi); b(Vector3(-9.6, 2.9, -5.6), Vector3(4.8, 0.8, 0.08), mu); mur(Vector3(-9.6, 1.6, -5.6), Vector3(4.8, 3.2, 0.1)); for x in 5: b(Vector3(-12 + x * 1.2, 1.75, -5.6), Vector3(0.05, 1.5, 0.07), al)
	b(Vector3(-7.2, H / 2, -6.0), Vector3(0.08, H, 0.8), mu, true); b(Vector3(-7.2, H / 2, -8.9), Vector3(0.08, H, 2.2), mu, true); b(Vector3(-7.2, 2.75, -7.1), Vector3(0.08, 1.1, 1.4), mu); _plaque(Vector3(-7.14, 2.36, -7.1), "LT. COSTA", PI / 2)
	_bureau(Vector3(-9.9, 0, -8.0), PI, "Business_Male_05", "assis", "costa"); pts.costa = Vector3(-9.0, 0, -6.6); _plante(Vector3(-11.4, 0, -9.3)); b(Vector3(-9.9, 1.9, -9.97), Vector3(1.4, 0.9, 0.04), _uni(Color(0.10, 0.12, 0.20))); _dit(Vector3(-9.9, 1.9, -9.94), "BRIGADE CRIMINELLE", 0.12, Color(0.85, 0.75, 0.45))
	# les cellules
	for j in 3:
		var z := 2.0 - j * 2.8; if j > 0: b(Vector3(8.5, H / 2, z), Vector3(7.0, H, 0.14), mu, true)
		_barreaux(Vector2(5.0, z - 0.1), Vector2(5.0, z - 2.7), 2.6); b(Vector3(5.0, (H + 2.6) / 2, z - 1.4), Vector3(0.14, H - 2.6, 2.8), mu); b(Vector3(11.2, 0.42, z - 1.4), Vector3(1.4, 0.10, 2.5), mat("beton", Color(0.7, 0.7, 0.7), 0.5, 0.9), true); mou(Vector3(11.2, 0.52, z - 1.4), Vector3(1.2, 0.12, 2.0), mat("cuir", Color(0.28, 0.40, 0.62), 1.0, 0.6), 0.0, 0.005); b(Vector3(9.2, 0.28, z - 0.5), Vector3(0.42, 0.45, 0.5), _uni(Color(0.75, 0.76, 0.78), 0.25, 0.8)); _dit(Vector3(4.93, 2.72, z - 1.4), "CELLULE %d" % (j + 1), 0.13, Color(0.1, 0.12, 0.2), -PI / 2); _dalle(Vector2(8.4, z - 1.4), 0.8, 4.0, Color(1.0, 0.92, 0.78))
	b(Vector3(8.5, H / 2, -6.4), Vector3(7.0, H, 0.14), mu, true); _gens("Male_Adult_13", Vector3(10.6, 0, 0.6), -PI / 2, "assis", "garde"); _gens("Sports_Male_02", Vector3(6.4, 0, -2.2), -PI / 2, "idle_nervous_01", "garde"); _gens("Male_Adult_08", Vector3(8.0, 0, -5.0), -PI / 2, "idle_look_around_01", "garde"); pts.garde = [Vector3(4.2, 0, 0.6), Vector3(4.2, 0, -2.2), Vector3(4.2, 0, -5.0)]
	# les scellés, au bout du couloir
	cloison(Vector2(5.0, -6.4), Vector2(5.0, -10), 0, H, mu, [[1.8, 1.1, 2.15]]); _verrou("scelles", Vector3(5.0, 0, -7.65), PI / 2, 1.1, 2.15, Color(0.30, 0.34, 0.40)); _plaque(Vector3(4.92, 2.42, -8.2), "SCELLÉS", -PI / 2, Color(0.55, 0.05, 0.05))
	_rayonnage(Vector3(8.6, 0, -9.7), 6.0, 0.0, "scelles"); _rayonnage(Vector3(8.6, 0, -6.76), 5.0, PI, "scelles"); _dalle(Vector2(8.4, -8.2), 0.9, 4.5, Color(1.0, 0.93, 0.80))
	pts.preuves = [Vector3(6.4, 0, -9.0), Vector3(8.6, 0, -9.0), Vector3(10.6, 0, -9.0)]
	for q in [[6.4, "46586a"], [8.6, "8a6a3a"], [10.6, "2c3a2c"]]: b(Vector3(q[0], 0.94, -9.40), Vector3(0.5, 0.26, 0.3), _uni(Color(q[1]), 0.7)); b(Vector3(q[0], 0.94, -9.245), Vector3(0.22, 0.12, 0.01), _uni(Color(0.92, 0.80, 0.12)))
	_gens("Police_Male_02", Vector3(3.2, 0, 0.5), PI, "idle_neutral_01", "ronde", [Vector3(3.2, 0, 1.0), Vector3(3.2, 0, -8.6), Vector3(3.2, 0, -4.0)])
	zones = [{"r": Rect2(-12, -10, 13.4, 11.9), "n": "bureaux"}, {"r": Rect2(1.4, -10, 10.6, 11.9), "n": "garde"}]
	for q in [[-7, 6.5], [0, 6.5], [7, 6.5], [-8.5, -1.5], [-2.5, -1.5], [-9.6, -8], [-2.5, -7], [3.2, -1], [3.2, -7]]: _dalle(Vector2(q[0], q[1]), 1.35, 6.0)

# ───── l'hôpital : l'accueil et l'attente devant, les urgences derrière, la réserve fermée à droite
func _hopital() -> void:
	var mu := mat("platre", Color(0.90, 1.02, 1.10), 0.35, 0.8); var ve := _uni(Color(0.10, 0.48, 0.45), 0.45); _boite_(mat("lino", Color(0.78, 0.86, 0.86), 0.5, 0.35), mu, mat("plafond", Color(0.95, 0.96, 0.96), 0.5, 0.95), ve, _uni(Color(0.62, 0.78, 0.78), 0.5)); _vitrine(0.0, mu, -7.0, 7.0)
	_guichet(-2.8, 2.8, 4.4, mat("bois_clair", Color(0.96, 0.96, 0.94), 0.8, 0.5), ve); _ecran(Vector3(-1.0, 1.12, 4.3), PI); _ecran(Vector3(1.4, 1.12, 4.3), PI); b(Vector3(0, 2.5, 2.10), Vector3(5.6, 0.72, 0.06), ve); _dit(Vector3(0, 2.52, 2.14), "ACCUEIL · URGENCES", 0.32, Color.WHITE); pts.accueil = Vector3(-0.2, 0, 5.3)
	_comptoir(-2.8, 2.8, 4.4, ve.albedo_color); _tickets(Vector3(-3.7, 0, 5.4), ve.albedo_color)
	_gens("Medical_Female_01", Vector3(-0.2, 0, 3.6), 0.0, "idle_neutral_01", "vue"); _gens("Medical_Male_04", Vector3(1.9, 0, 3.6), 0.0, "work_table", "vue")
	var A := _chaises(Vector3(-12.3, 0, 6.0), 6, PI / 2, Color(0.16, 0.52, 0.50)) + _chaises(Vector3(-8.0, 0, 6.6), 4, -PI / 2, Color(0.16, 0.52, 0.50)) + _chaises(Vector3(12.3, 0, 6.0), 6, -PI / 2, Color(0.16, 0.52, 0.50)); var C := [PI / 2, PI / 2, PI / 2, PI / 2, PI / 2, PI / 2, -PI / 2, -PI / 2, -PI / 2, -PI / 2]; var i := 0
	for q in [0, 3, 5, 7, 9, 11, 14]: _gens(["Female_Adult_09", "Male_Adult_14", "Female_Adult_02", "Male_Adult_20", "Female_Adult_15", "Male_Adult_01", "Female_Adult_05"][i], A[q], C[q] if q < C.size() else -PI / 2, "assis"); i += 1
	_plante(Vector3(-12.2, 0, 9.2)); _plante(Vector3(12.2, 0, 9.2)); pose("CoffeeTable_01", Vector3(-10.1, 0, 6.4), PI / 2); b(Vector3(8.6, 0.95, 9.7), Vector3(0.9, 1.9, 0.5), _uni(Color(0.08, 0.30, 0.50), 0.4), true); b(Vector3(8.6, 1.2, 9.44), Vector3(0.7, 1.1, 0.02), lum(Color(0.85, 0.93, 1.0), 0.9))
	_panneau_attente(Vector3(12.92, 2.1, 6.0))
	cloison(Vector2(-13, 2), Vector2(13, 2), 0, H, mu, [[6.0, 1.9, 2.25], [22.0, 1.1, 2.2]]); huis(Vector2(-13, 2), Vector2(13, 2), 6.0, 1.9, 2.25, Color(0.55, 0.74, 0.74), "", true); huis(Vector2(-13, 2), Vector2(13, 2), 22.0, 1.1, 2.2, Color(0.16, 0.44, 0.42), "", true); _lambris(2.0, [[-13.0, -7.95], [-6.05, 8.45], [9.55, 13.0]], _uni(Color(0.62, 0.78, 0.78), 0.5), ve); _horloge(Vector3(-3.6, 2.55, 2.09), 0.0); _extincteur(Vector3(11.8, 0, 2.18))
	_affiche(Vector3(-10.6, 1.95, 2.08), 0.0, 1.1, 1.1, Color(0.06, 0.42, 0.40), "15", "SAMU", "Dites où vous êtes, puis ce qui arrive"); _affiche(Vector3(4.6, 1.95, 2.08), 0.0, 0.8, 1.1, Color(0.95, 0.95, 0.94), "LAVEZ-VOUS LES MAINS", "Trente secondes suffisent", "", Color(0.05, 0.35, 0.45)); _affiche(Vector3(6.4, 1.95, 2.08), 0.0, 0.8, 1.1, Color(0.72, 0.06, 0.08), "DON DU SANG", "Chaque goutte compte", "Mardi et jeudi, 9 h à 18 h")
	_affiche(Vector3(-12.96, 1.95, 7.2), PI / 2, 0.9, 1.2, Color(0.92, 0.94, 0.95), "PATIENCE", "Les cas graves passent avant", "Merci de votre compréhension", Color(0.05, 0.32, 0.32)); _affiche(Vector3(-12.96, 1.95, 4.8), PI / 2, 0.9, 1.2, Color(0.10, 0.30, 0.55), "SILENCE", "Hôpital")
	_plaque(Vector3(-7.0, 2.45, 2.08), "SALLE DE SOINS", 0.0, Color(0.70, 0.05, 0.05)); _plaque(Vector3(9.0, 2.45, 2.08), "PERSONNEL", 0.0, Color(0.10, 0.42, 0.40)); cloison(Vector2(5.4, 2), Vector2(5.4, -10), 0, H, mu)
	b(Vector3(-7.0, 0.012, 0.0), Vector3(0.12, 0.012, 4.0), _uni(Color(0.75, 0.05, 0.05))); b(Vector3(-4.0, 0.012, -2.0), Vector3(17.0, 0.012, 0.12), _uni(Color(0.75, 0.05, 0.05)))
	i = 0; for x in [-11.2, -8.2, -5.2, -2.2, 0.8]: _lit(Vector3(x, 0, -8.7), 0.0, ["Male_Adult_05", "", "Female_Adult_04", "", "Business_Male_02"][i]); i += 1
	for k in 5: _dit(Vector3(-11.2 + k * 3.0, 2.3, -9.95), str(k + 1), 0.34, Color(0.08, 0.40, 0.38))
	pose("m:fontaine", Vector3(6.4, 0, 2.38), 0.0); pose("m:brancard", Vector3(-12.2, 0, -1.6), 0.0); pose("m:brancard", Vector3(11.2, 0, 3.0), PI / 2 + 0.06); pose("m:perfusion", Vector3(12.4, 0, 3.4), 0.5); pts.lit = Vector3(-8.2, 0, -8.7); pts.docteur = Vector3(-7.4, 0, -5.0)
	_gens("Medical_Male_05", Vector3(-8.4, 0, -4.9), PI / 2, "idle_neutral_03", "docteur"); _gens("Medical_Female_03", Vector3(-3.9, 0, -8.4), -PI / 2, "work_mid", "vue"); _gens("Medical_Female_02", Vector3(2.0, 0, -4.0), PI, "idle_neutral_01", "ronde", [Vector3(3.6, 0, -4.4), Vector3(-10.8, 0, -4.2), Vector3(-7.0, 0, -0.6)])
	b(Vector3(-12.6, 0.9, -1.6), Vector3(0.6, 1.8, 2.6), _uni(Color(0.88, 0.90, 0.91), 0.35), true); for y in 4: b(Vector3(-12.28, 0.4 + y * 0.38, -1.6), Vector3(0.02, 0.02, 2.4), ve); b(Vector3(3.6, 0.45, -0.8), Vector3(1.6, 0.9, 0.6), _uni(Color(0.88, 0.90, 0.91), 0.35), true); b(Vector3(3.6, 0.92, -0.8), Vector3(1.7, 0.04, 0.7), _uni(Color(0.70, 0.73, 0.75), 0.25, 0.8)); for x in 5: cyl(Vector3(3.0 + x * 0.28, 1.02, -0.8), 0.04, 0.16, _uni([Color(0.5, 0.2, 0.05), Color(0.9, 0.9, 0.9), Color(0.1, 0.4, 0.6)][x % 3], 0.2))
	# le couloir du personnel et la réserve de médicaments
	cloison(Vector2(5.4, -3.4), Vector2(13, -3.4), 0, H, mu, [[3.0, 1.1, 2.15]]); _verrou("reserve", Vector3(7.85, 0, -3.4), 0.0, 1.1, 2.15, Color(0.16, 0.44, 0.42)); _plaque(Vector3(8.4, 2.42, -3.32), "PHARMACIE", 0.0, Color(0.70, 0.05, 0.05)); _casiers(Vector3(12.7, 0, -0.6), 7, -PI / 2, Color(0.55, 0.70, 0.70)); _gens("Medical_Male_02", Vector3(7.0, 0, 0.6), 0.0, "idle_neutral_01", "ronde", [Vector3(9.0, 0, 0.9), Vector3(11.2, 0, -2.4), Vector3(6.6, 0, -2.2)])
	_rayonnage(Vector3(9.2, 0, -9.7), 6.6, 0.0, "medoc"); _rayonnage(Vector3(12.7, 0, -6.6), 4.6, -PI / 2, "medoc"); _rayonnage(Vector3(5.75, 0, -7.0), 4.4, PI / 2, "medoc"); pts.preuves = [Vector3(7.6, 0, -9.0), Vector3(10.6, 0, -9.0), Vector3(12.0, 0, -6.6)]
	zones = [{"r": Rect2(5.4, -10, 7.6, 11.9), "n": "reserve"}]
	for q in [[-9, 6.5], [0, 6.8], [9, 6.5], [-9.5, -1.5], [-3.5, -1.5], [2, -2.5], [-9.5, -7], [-3.5, -7], [1.5, -7.5], [9.2, -0.6], [9.2, -6.8]]: _dalle(Vector2(q[0], q[1]), 1.45, 6.0, Color(0.92, 0.98, 1.0))
func _panneau_attente(p: Vector3) -> void:
	b(p, Vector3(0.05, 1.0, 1.9), _uni(Color(0.05, 0.05, 0.06), 0.4)); b(p + Vector3(-0.03, 0, 0), Vector3(0.02, 0.92, 1.82), lum(Color(0.03, 0.16, 0.20), 0.8)); _dit(p + Vector3(-0.05, 0.30, 0), "TEMPS D’ATTENTE", 0.15, Color.WHITE, -PI / 2); _dit(p + Vector3(-0.05, -0.08, 0), "%d h %02d" % [3 + int(nuit * 2.0), 40], 0.42, Color(0.4, 1.0, 0.85), -PI / 2)

# ───── la caserne : la grande remise et ses camions, le vestiaire, le bureau de garde
func _caserne() -> void:
	var mu := mat("brique_claire", Color(0.86, 0.82, 0.76), 0.4, 0.9); var ro := _uni(Color(0.60, 0.03, 0.03), 0.4); var bl := mat("platre", Color(0.90, 0.88, 0.84), 0.35, 0.9); _boite_(mat("beton_sol", Color(1.75, 1.72, 1.66), 0.3, 0.42), mu, mat("beton", Color(1.15, 1.15, 1.15), 0.3, 0.95)); _vitrine(9.5, mu, 6.5, 12.5)
	# les portes de la remise, fermées, vues de dedans
	for x in [-10.4, -4.8, 0.8]:
		b(Vector3(x, 2.2, 9.94), Vector3(4.4, 4.4, 0.12), ro); for y in 5: b(Vector3(x, 0.88 * y + 0.88, 9.87), Vector3(4.4, 0.04, 0.03), _uni(Color(0.3, 0.01, 0.01)))
		for u in 4: b(Vector3(x - 1.62 + u * 1.08, 3.05, 9.87), Vector3(0.86, 0.55, 0.04), lum(Color(0.75, 0.85, 1.0) if nuit < 0.5 else Color(0.10, 0.14, 0.24), 1.0))
		for s in [-1.0, 1.0]: b(Vector3(x + s * 2.35, 0.006, 3.4), Vector3(0.14, 0.012, 12.6), _uni(Color(0.90, 0.70, 0.05), 0.9))
	for q in [["pompier", -10.4], ["ambulance", 0.8]]: var a := Auto.new(q[0]); add_child(a); a.position = Vector3(q[1], 0.02, 4.0); a.set_physics_process(false); a.collision_layer = 0; var s: Vector3 = a.t(); mur(Vector3(q[1], s.y / 2, 4.0), s)
	pose("cardboard_box_01", Vector3(-5.6, 0, 1.4), 0.3)
	# les tuyaux enroulés, les échelles, la perche
	for j in 6: var p := Vector3(-13.75, 1.2 + (j / 3) * 0.95, -3.6 + (j % 3) * 1.1); cyl(p, 0.36, 0.14, _uni([Color(0.82, 0.76, 0.58), Color(0.68, 0.10, 0.07)][j % 2], 0.95), Basis(Vector3.FORWARD, PI / 2)); cyl(p + Vector3(0.05, 0, 0), 0.10, 0.12, _uni(Color(0.75, 0.62, 0.25), 0.3, 0.8), Basis(Vector3.FORWARD, PI / 2))
	for s in [-1.0, 1.0]: b(Vector3(-13.8, 3.5 + s * 0.2, 4.0), Vector3(0.06, 0.07, 7.0), _uni(Color(0.80, 0.81, 0.83), 0.3, 0.8))
	for j in 20: b(Vector3(-13.8, 3.5, 0.7 + j * 0.35), Vector3(0.04, 0.4, 0.04), _uni(Color(0.80, 0.81, 0.83), 0.3, 0.8))
	cyl(Vector3(2.6, H / 2, -7.6), 0.05, H, _uni(Color(0.85, 0.68, 0.30), 0.15, 0.95)); mur(Vector3(2.6, H / 2, -7.6), Vector3(0.15, H, 0.15)); cyl(Vector3(2.6, 0.06, -7.6), 0.9, 0.12, _uni(Color(0.10, 0.10, 0.11), 0.9)); cyl(Vector3(2.6, H - 0.01, -7.6), 0.85, 0.04, _uni(Color(0.02, 0.02, 0.02)))
	# le vestiaire ouvert : une niche par pompier, la veste et le casque
	for j in 9:
		var x := -12.6 + j * 1.35; var al := _uni(Color(0.32, 0.34, 0.37), 0.4, 0.6); for s in [-1.0, 1.0]: b(Vector3(x + s * 0.62, 1.0, -9.65), Vector3(0.04, 2.0, 0.6), al)
		b(Vector3(x, 1.98, -9.65), Vector3(1.24, 0.04, 0.6), al); b(Vector3(x, 0.42, -9.62), Vector3(1.2, 0.05, 0.55), mat("bois_clair", Color(0.8, 0.7, 0.55), 0.7))
		if j == 4: continue
		b(Vector3(x, 1.22, -9.72), Vector3(0.62, 0.95, 0.20), _uni(Color(0.05, 0.07, 0.14), 0.95)); for y in [0.95, 1.35]: b(Vector3(x, y, -9.612), Vector3(0.63, 0.07, 0.02), _uni(Color(0.90, 0.88, 0.30), 0.35)); for s in [-1.0, 1.0]: b(Vector3(x + s * 0.38, 1.24, -9.72), Vector3(0.16, 0.80, 0.16), _uni(Color(0.05, 0.07, 0.14), 0.95), false)
		cyl(Vector3(x, 2.09, -9.6), 0.17, 0.18, _uni(Color(0.78, 0.80, 0.82), 0.12, 0.95), Basis.IDENTITY, 0.10); for s in [-0.12, 0.12]: b(Vector3(x + s, 0.16, -9.55), Vector3(0.12, 0.32, 0.30), _uni(Color(0.06, 0.06, 0.06), 0.6))
		_dit(Vector3(x, 0.52, -9.33), ["MOREAU", "DIALLO", "PETIT", "KOVACS", "", "ROCHE", "BENALI", "GARNIER", "LOPEZ"][j], 0.09, Color(0.95, 0.9, 0.75))
	mur(Vector3(-7.2, 1.0, -9.65), Vector3(12.2, 2.0, 0.6)); pts.vestiaire = Vector3(-10.0, 0, -8.7); b(Vector3(-7.2, 0.44, -7.6), Vector3(5.0, 0.07, 0.42), mat("bois_clair", Color(0.8, 0.7, 0.55), 0.7), true); for s in [-1.0, 1.0]: b(Vector3(-7.2 + s * 2.1, 0.21, -7.6), Vector3(0.08, 0.42, 0.36), _uni(Color(0.2, 0.2, 0.22)))
	_dit(Vector3(-7.2, 3.6, -9.95), "COURAGE ET DÉVOUEMENT", 0.55, Color(0.62, 0.05, 0.04))
	# le mur du fond et le long mur : poteaux d'acier, bandeau rouge, hautes fenêtres, photos de la caserne, plan de la ville et horloge
	var acier := _uni(Color(0.22, 0.25, 0.30), 0.45, 0.7); var laiton := _uni(Color(0.75, 0.58, 0.25), 0.3, 0.8)
	for x in [-13.86, -9.3, -4.75, -0.2, 4.8]:
		b(Vector3(x, H / 2, -9.90), Vector3(0.10, H, 0.20), acier)
		for s in [-1.0, 1.0]: b(Vector3(x + s * 0.09, H / 2, -9.90), Vector3(0.02, H, 0.26), acier)
	b(Vector3(-4.5, 2.36, -9.96), Vector3(18.8, 0.36, 0.05), ro); b(Vector3(-4.5, 2.56, -9.95), Vector3(18.8, 0.04, 0.07), laiton); b(Vector3(-4.5, 2.16, -9.95), Vector3(18.8, 0.04, 0.07), laiton); b(Vector3(-4.5, H - 0.25, -9.86), Vector3(18.8, 0.22, 0.24), acier)
	for x in [-11.6, -2.5, 2.3]:
		b(Vector3(x, 4.35, -9.96), Vector3(2.7, 1.0, 0.04), lum(Color(0.75, 0.85, 1.0) if nuit < 0.5 else Color(0.08, 0.11, 0.20), 1.1)); for u in 4: b(Vector3(x - 1.35 + u * 0.9, 4.35, -9.93), Vector3(0.06, 1.06, 0.08), acier)
		for y in [3.84, 4.86]: b(Vector3(x, y, -9.93), Vector3(2.76, 0.06, 0.10), acier)
	for i in 4:
		var x: float = [-3.7, -2.6, -1.5, 1.3][i]; b(Vector3(x, 3.15, -9.96), Vector3(0.86, 0.62, 0.05), mat("bois_fonce", Color(0.5, 0.35, 0.22), 0.8)); b(Vector3(x, 3.15, -9.93), Vector3(0.74, 0.50, 0.01), _uni([Color(0.42, 0.36, 0.28), Color(0.30, 0.27, 0.23), Color(0.38, 0.40, 0.42), Color(0.45, 0.33, 0.26)][i], 0.35)); b(Vector3(x, 2.79, -9.94), Vector3(0.30, 0.06, 0.02), laiton)
		for u in 5: cyl(Vector3(x - 0.26 + u * 0.13, 3.10, -9.92), 0.032, 0.005, _uni(Color(0.75, 0.62, 0.5), 0.6), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(x - 0.26 + u * 0.13, 3.0, -9.92), Vector3(0.09, 0.14, 0.005), _uni(Color(0.10, 0.11, 0.16), 0.6))
	cyl(Vector3(0.45, 3.2, -9.92), 0.34, 0.06, _uni(Color(0.08, 0.08, 0.09), 0.3), Basis(Vector3.RIGHT, PI / 2)); cyl(Vector3(0.45, 3.2, -9.88), 0.30, 0.02, _uni(Color(0.94, 0.94, 0.90), 0.5), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(0.45, 3.29, -9.865), Vector3(0.02, 0.18, 0.01), _uni(Color(0.05, 0.05, 0.05))); b(Vector3(0.54, 3.2, -9.865), Vector3(0.20, 0.015, 0.01), _uni(Color(0.05, 0.05, 0.05)))
	# le bureau de garde
	cloison(Vector2(5.0, 10), Vector2(5.0, -10), 0, H, bl, [[6.6, 1.5, 2.3]]); huis(Vector2(5.0, 10), Vector2(5.0, -10), 6.6, 1.5, 2.3, Color(0.55, 0.06, 0.05), "", true); _plaque(Vector3(5.08, 2.55, 3.4), "REMISE", PI / 2, Color(0.55, 0.04, 0.04)); b(Vector3(9.5, H / 2, -3.0), Vector3(9.0, H, 0.12), bl, true)
	_guichet(8.4, 12.4, 3.4, ro, _uni(Color(0.12, 0.13, 0.16), 0.25)); _ecran(Vector3(11.2, 1.12, 3.3), PI, Color(0.85, 0.40, 0.20)); _gens("Fire_Male_01", Vector3(9.8, 0, 2.5), 0.0, "idle_neutral_01", "chef"); pts.accueil = Vector3(9.8, 0, 4.3); b(Vector3(9.5, 2.75, -2.90), Vector3(5.0, 0.7, 0.06), ro); _dit(Vector3(9.5, 2.76, -2.86), "SALLE DE GARDE", 0.34, Color.WHITE)
	b(Vector3(9.5, 1.5, -2.92), Vector3(3.2, 1.5, 0.05), _uni(Color(0.94, 0.94, 0.92))); _dit(Vector3(9.5, 2.08, -2.88), "INTERVENTIONS", 0.14, Color(0.55, 0.04, 0.04)); for j in 5: _dit(Vector3(8.1, 1.84 - j * 0.2, -2.88), ["Feu de cuisine, Les Acacias", "Malaise, quai du port", "Accident, avenue du Palais", "Chat sur un toit, Les Hauts", "Feu de poubelle, zone industrielle"][j], 0.10, Color(0.12, 0.15, 0.3), 0.0, 0)
	pose("dining_table", Vector3(9.6, 0, -0.8), 0.0, 0.8); _plante(Vector3(13.2, 0, 9.2)); var A := _chaises(Vector3(13.4, 0, 6.6), 4, -PI / 2, Color(0.55, 0.06, 0.05)); _gens("Male_Adult_10", A[1], -PI / 2, "assis")
	_gens("Fire_Male_03", Vector3(-7.4, 0, 1.8), -PI / 2, "work_mid", "vue"); _gens("Fire_Female_01", Vector3(-3.4, 0, -5.4), 0.6, "gestic_talk_angry_01", "vue"); _gens("Fire_Male_02", Vector3(-2.6, 0, -4.4), 0.6 + PI, "idle_neutral_03", "vue"); _gens("Fire_Male_03", Vector3(3.6, 0, 6.0), PI, "idle_neutral_01", "ronde", [Vector3(3.8, 0, 6.6), Vector3(3.6, 0, -3.0), Vector3(-7.4, 0, -3.4)])
	zones = [{"r": Rect2(-14, -10, 18.9, 20.0), "n": "remise"}]
	for q in [[-9, 5], [-9, -3.5], [-2, 5], [-2, -3.5], [9.5, 6.5], [9.5, 0]]: _dalle(Vector2(q[0], q[1]), 2.1, 9.0, Color(1.0, 0.96, 0.88))
	lampe(Vector3(-7.2, 3.2, -7.4), Color(1.0, 0.9, 0.75), 1.3, 6.0)

func _process(dt: float) -> void:
	t += dt
	for q in gens:
		if q.tour:   # il fait sa ronde
			var c: Vector3 = q.tour[q.i]; var d: Vector3 = c - q.p; d.y = 0; q.mv = 0.0
			if q.att > 0:
				q.att -= dt; if q.att <= 0: q.i = (q.i + 1) % q.tour.size()
			elif d.length() < 0.15: q.att = 2.0 + fposmod(q.ph * 7.0 + t, 3.0)
			else: q.r = lerp_angle(q.r, atan2(d.x, d.z), 1.0 - exp(-dt * 6.0)); q.p += d.normalized() * minf(1.25 * dt, d.length()); q.mv = 1.25
		q.n.vivre({"x": q.p.x, "y": q.p.y, "z": q.p.z, "yaw": q.r, "an": "" if q.mv > 0 else q.an, "mv": q.mv}, dt, false)
