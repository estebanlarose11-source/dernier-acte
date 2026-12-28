class_name Casino extends Salle
const INVITEE := preload("res://scripts/invitee_meshy.gd")
const DISTRIBUTION := preload("res://scripts/distribution_nuit.gd")
var _invites_meshy := DISTRIBUTION.disponibles()
## Le Casino du Lac : ce qui se voit et où sont les choses. Trente machines à sous (les quinze de Machines, deux fois), deux blackjacks, deux roulettes, un salon de poker, la caisse, le bar, la roue du jour et sa voiture.
## Les règles sont dans Machines et Cartes ; les gestes et l'argent dans Jetons ; ce qu'on voit pendant qu'on joue dans Bandit (machines) et Tapis (tables).
## L'entrée est au sud. À gauche la caisse puis les machines, à droite les tables, au fond le bar et le poker.
const VOITURE := "aventador"
var jeux: Array = []           # {t: sous / bj / rou / pok, k, p: où l'on s'assoit, r: vers où l'on regarde, c: le centre du jeu, ecran, pris}
var roue: MeshInstance3D
var plateau: Node3D            # la voiture à gagner, sur son plateau qui tourne
var or_m: Material
var bois_m: Material
var cuir_m: Material
var croupiers := {}            # numéro du jeu : son croupier
var habitues: Array = []       # les quatre du poker
static var _me := {}
static func image(n: String) -> Texture2D: return load("res://assets/casino/%s.webp" % n)

func _init(nuit0 := 0.0) -> void: super._init("casino", nuit0)
func _facade() -> void: pass
func _casino() -> void:
	H = 5.6; or_m = mat("laiton", Color(1.0, 0.90, 0.72), 0.8, 0.24, 0.72); bois_m = mat("", Color(0.030, 0.034, 0.042), 1, 0.16, 0.25); cuir_m = mat("cuir", Color(0.13, 0.16, 0.22), 1.4, 0.45)   # champagne, laque noire, cuir bleu nuit
	env.ambient_light_energy = 1.2; env.ambient_light_color = Color(0.90, 0.90, 1.0); env.background_color = Color(0.008, 0.010, 0.016); env.glow_intensity = 0.55
	pts = {"entree": Vector3(0, 0, L / 2 - 2.2), "sortie": Vector3(0, 0, L / 2 - 0.9), "caisse": Vector3(-12.6, 0, 16.0), "bar": Vector3(-9.5, 0, -17.6), "roue": Vector3(12.6, 0, 18.6), "voiture": Vector3(11.0, 0, 13.6), "ascenseur": Vector3(0, 0, -L / 2 + 1.2), "fosse": Vector3(9.0, 0, -L / 2 + 1.1)}
	_coque(); _ascenseur(); _service(); _entree(); _bornes(); _tables(); _aile(); _bar(); _gens()

func _ascenseur() -> void:   # au bout de l'allée : l'étage de l'hôtel
	var z := -L / 2; var ac := mat("", Color(0.42, 0.40, 0.38), 1, 0.22, 0.95); b(Vector3(0, 1.75, z + 0.16), Vector3(3.6, 3.5, 0.16), _mn()); b(Vector3(0, 1.30, z + 0.26), Vector3(2.1, 2.6, 0.06), or_m); for s in [-1.0, 1.0]: b(Vector3(s * 0.46, 1.22, z + 0.30), Vector3(0.90, 2.40, 0.04), ac); b(Vector3(s * 1.76, 1.75, z + 0.25), Vector3(0.04, 3.4, 0.04), lum(CHAUD, 3.0))
	b(Vector3(1.36, 1.2, z + 0.26), Vector3(0.12, 0.22, 0.04), or_m); texte(Vector3(0, 2.92, z + 0.26), 0.0, "HÔTEL  ▴  8", 0.30, Color(1.0, 0.88, 0.68)); lampe(Vector3(0, 3.0, z + 2.0), Color(1.0, 0.86, 0.68), 2.0, 5.0)

func _service() -> void:   # la porte dont personne ne parle : elle descend à la Fosse
	var z := -L / 2; b(Vector3(9.0, 1.10, z + 0.17), Vector3(1.30, 2.24, 0.08), _mn()); b(Vector3(9.0, 1.06, z + 0.22), Vector3(1.04, 2.08, 0.06), mat("metal", Color(0.24, 0.25, 0.28), 0.5, 0.5, 0.6)); b(Vector3(9.40, 1.04, z + 0.27), Vector3(0.05, 0.16, 0.05), or_m)
	texte(Vector3(9.0, 1.66, z + 0.26), 0.0, "LOCAL TECHNIQUE", 0.11, Color(0.86, 0.84, 0.80)); b(Vector3(9.0, 2.34, z + 0.20), Vector3(0.5, 0.05, 0.05), lum(Color(1.0, 0.10, 0.06), 3.0)); lampe(Vector3(9.0, 2.5, z + 1.2), Color(1.0, 0.30, 0.20), 1.2, 3.5)

# ───── une salle d'aujourd'hui : laque noire, lattes de noyer, marbre noir, lignes et anneaux de lumière
const CHAUD := Color(1.0, 0.80, 0.56)
const BLEU := Color(0.22, 0.62, 1.0)
const VIOLET := Color(0.62, 0.32, 1.0)
func _coque() -> void:
	var sol := StandardMaterial3D.new(); sol.albedo_texture = image("moquette"); sol.uv1_triplanar = true; sol.uv1_world_triplanar = true; sol.uv1_scale = Vector3.ONE * 0.46; sol.roughness = 0.95; sol.albedo_color = Color(0.86, 0.86, 0.90)
	var ma := mat("marbre", Color(0.80, 0.83, 0.88), 0.35, 0.10); var mn := _mn(); var mur_ := mat("", Color(0.055, 0.072, 0.100), 1, 0.5); var noir := mat("", Color(0.022, 0.026, 0.034), 1, 0.7); var noyer := mat("bois", Color(0.78, 0.66, 0.52), 0.5, 0.45); var li := lum(CHAUD, 2.6)
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), sol); b(Vector3(0, 0.004, 2.0), Vector3(4.2, 0.012, L - 4.0), ma); b(Vector3(0, 0.004, L / 2 - 5.2), Vector3(W, 0.012, 10.4), ma)
	for s in [-1.0, 1.0]: b(Vector3(s * 2.19, 0.006, 2.0), Vector3(0.18, 0.014, L - 4.0), mn); b(Vector3(s * 2.08, 0.008, 2.0), Vector3(0.025, 0.016, L - 4.0), li)
	b(Vector3(0, 0.006, L / 2 - 10.5), Vector3(W, 0.014, 0.22), mn); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), noir)
	var xa := W / 2 + AILE / 2; var za := (-L / 2 + SUD) / 2; var la := L / 2 + SUD   # l'aile de l'est : son milieu et sa longueur
	b(Vector3(xa, -0.05, za), Vector3(AILE, 0.1, la), sol); b(Vector3(xa, H + 0.05, za), Vector3(AILE, 0.1, la), noir)
	for q in [[xa, -L / 2 - 0.1, AILE, 0.2], [xa, SUD + 0.1, AILE, 0.2], [W / 2 + AILE + 0.1, za, 0.2, la], [0, -L / 2 - 0.1, W, 0.2], [0, L / 2 + 0.1, W, 0.2], [-W / 2 - 0.1, 0, 0.2, L], [W / 2 + 0.1, (L / 2 + SUD) / 2, 0.2, L / 2 - SUD]]:
		var fin: bool = q[2] < 1; var pl := func(y: float, h: float, e: float, m: Material) -> void: b(Vector3(q[0], y, q[1]), Vector3(q[2] + (e if fin else 0.0), h, q[3] + (0.0 if fin else e)), m)
		mur(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3])); pl.call(H / 2, H, 0.0, mur_); pl.call(0.08, 0.16, 0.16, mn); pl.call(0.175, 0.02, 0.10, li); pl.call(4.12, 0.24, 0.30, bois_m); pl.call(4.255, 0.03, 0.16, li); pl.call(3.99, 0.02, 0.26, or_m)
		# lattes de noyer, coupées par des panneaux lisses cernés de lumière
		var n := int((q[3] if fin else q[2]) / 0.13)
		for i in n:
			var u: float = -(q[3] if fin else q[2]) / 2 + (i + 0.5) * 0.13; if fposmod(u + 2.45, 7.4) < 1.9: continue
			var d: float = signf(-(q[0] if fin else q[1])) * 0.115; b(Vector3(q[0] + d, 2.07, q[1] + u) if fin else Vector3(q[0] + u, 2.07, q[1] + d), Vector3(0.05, 3.76, 0.075) if fin else Vector3(0.075, 3.76, 0.05), noyer)
	# le plafond à caissons de noyer, un petit spot dans chacun
	var cais := mat("bois", Color(0.40, 0.33, 0.28), 0.5, 0.5); var spot := lum(Color(1.0, 0.90, 0.74), 5.0)
	for x0 in [[-W / 2, W / 2, -L / 2, L / 2], [W / 2, W / 2 + AILE, -L / 2, SUD]]:
		var nx := int((x0[1] - x0[0]) / 3.0); var nz := int((x0[3] - x0[2]) / 3.7); var px: float = (x0[1] - x0[0]) / nx; var pz: float = (x0[3] - x0[2]) / nz
		for i in nx + 1: b(Vector3(x0[0] + i * px, H - 0.13, (x0[2] + x0[3]) / 2), Vector3(0.24, 0.26, x0[3] - x0[2]), cais)
		for j in nz + 1: b(Vector3((x0[0] + x0[1]) / 2, H - 0.12, x0[2] + j * pz), Vector3(x0[1] - x0[0], 0.24, 0.22), cais)
		for i in nx: for j in nz: var c := Vector3(x0[0] + (i + 0.5) * px, H - 0.02, x0[2] + (j + 0.5) * pz); cyl(c, 0.10, 0.04, or_m); cyl(c - Vector3(0, 0.02, 0), 0.075, 0.02, spot)
	for x in [-9.7, 9.7]: b(Vector3(x, H - 0.10, 0), Vector3(0.40, 0.2, L), bois_m); b(Vector3(x, H - 0.205, 0), Vector3(0.05, 0.02, L - 1.0), lum(CHAUD, 3.2))
	for z in [11.4, 3.7, -3.7, -11.4]: _lustre(Vector3(0, H, z)); lampe(Vector3(0, 3.6, z), Color(1.0, 0.88, 0.74), 3.6, 9.5, z > 0 and z < 5)
	for x in [-3.3, 3.3]: for z in [-14.8, -7.4, 0.0, 7.4, 14.8]: _colonne(Vector3(x, 0, z), mn)
	for q in [[Vector3(-13.6, 4.4, 4.4), BLEU], [Vector3(-13.6, 4.4, -4.6), VIOLET], [Vector3(-7.0, 4.4, -0.2), BLEU]]: _anneau(Vector3(q[0].x, H - 0.30, q[0].z), 1.5, 0.045, lum(q[1], 3.4)); lampe(q[0], (q[1] as Color).lerp(Color.WHITE, 0.35), 2.8, 8.5)
	for x in [-14.0, 14.0]: lampe(Vector3(x, 4.2, 17.0), Color(1.0, 0.90, 0.76), 3.4, 9.0)
	for q in [Vector3(6.6, 3.5, 7.4), Vector3(13.4, 3.5, 7.4), Vector3(6.6, 3.5, 0.0), Vector3(13.4, 3.5, 0.0), Vector3(10.6, 3.5, -9.6)]: _abatjour(q)
	# au-dessus des machines : leurs affiches sur de grands écrans ; en face, des anneaux de lumière sur marbre noir
	var K: Array = Machines.M.keys()
	for i in 5: _affiche(K[(i * 4 + 1) % K.size()], Vector3(-W / 2 + 0.24, 3.28, 8.0 - i * 3.7), PI / 2)
	for z in [-9.0, -1.6, 5.8]:
		b(Vector3(W / 2 + AILE - 0.10, 2.2, z), Vector3(0.10, 3.0, 1.84), mn); var B := Basis(Vector3.FORWARD, PI / 2)
		for q in [[0.62, CHAUD, 0.0], [0.40, BLEU if z < 0 else VIOLET, 0.12], [0.20, CHAUD, -0.06]]: _anneau(Vector3(W / 2 + AILE - 0.19, 2.35 + q[2], z + q[2]), q[0], 0.014, lum(q[1], 3.0), B)
func _mn() -> Material: return mat("marbre_noir", Color(0.40, 0.44, 0.52), 0.4, 0.08)
func _anneau(c: Vector3, r: float, e: float, m: Material, B := Basis.IDENTITY) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var t := TorusMesh.new(); t.inner_radius = r - e; t.outer_radius = r + e; t.rings = 48; t.ring_segments = 6; (lots[m] as SurfaceTool).append_from(t, 0, Transform3D(B, c))
func _affiche(k: String, p: Vector3, r: float) -> void:   # un grand écran mural
	var X := Transform3D(Basis(Vector3.UP, r), p); _plaque(X, Vector3(0, 0, -0.03), Vector3(1.14, 1.36, 0.06), bois_m); _plaque(X, Vector3(0, -0.70, -0.01), Vector3(1.14, 0.015, 0.05), lum(Color(Machines.M[k].co), 2.6)); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.04, 1.26); m.mesh = q; m.material_override = _aff(k); m.transform = X * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.004)); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
func _colonne(p: Vector3, m: Material) -> void:   # un pilier carré de marbre noir, une ligne de lumière sur chaque face
	b(p + Vector3(0, H / 2, 0), Vector3(0.54, H, 0.54), m); b(p + Vector3(0, 0.10, 0), Vector3(0.62, 0.20, 0.62), or_m); b(p + Vector3(0, H - 0.10, 0), Vector3(0.62, 0.20, 0.62), or_m); mur(p + Vector3(0, H / 2, 0), Vector3(0.62, H, 0.62))
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]: b(p + d * 0.271 + Vector3(0, H / 2, 0), Vector3(0.03 if d.x == 0 else 0.008, H - 0.8, 0.03 if d.z == 0 else 0.008), lum(CHAUD, 2.8))
func _lustre(p: Vector3) -> void:   # trois anneaux de lumière décalés, tenus par des fils
	var v := lum(Color(1.0, 0.88, 0.70), 4.2)
	for q in [[1.15, -0.95, 0.0, 0.0, 0.06], [0.80, -1.35, 0.25, 0.10, -0.10], [0.48, -1.75, -0.12, -0.12, 0.14]]:
		var B := Basis(Vector3.RIGHT, q[4]); var c := p + Vector3(q[2], q[1], q[3]); _anneau(c, q[0], 0.020, v, B); _anneau(c + Vector3(0, 0.03, 0), q[0], 0.026, or_m, B)
		for i in 3: var a: float = i * TAU / 3 + q[0]; var d := c + B * Vector3(cos(a) * q[0], 0, sin(a) * q[0]); cyl(Vector3(d.x, (d.y + H) / 2, d.z), 0.004, H - d.y, bois_m)
func _abatjour(p: Vector3) -> void:   # une longue barre de lumière au-dessus de chaque table
	for s in [-0.8, 0.8]: cyl(p + Vector3(s, (H - p.y - 0.6) / 2, 0), 0.005, H - p.y + 0.6, bois_m)
	b(p + Vector3(0, -0.60, 0), Vector3(2.0, 0.07, 0.12), bois_m); b(p + Vector3(0, -0.57, 0), Vector3(2.02, 0.012, 0.135), or_m); b(p + Vector3(0, -0.64, 0), Vector3(1.94, 0.02, 0.08), lum(Color(1.0, 0.92, 0.80), 4.0)); var l := lampe(p + Vector3(0, -0.95, 0), Color(1.0, 0.94, 0.84), 2.5, 5.2); l.light_specular = 0.05

# ───── l'entrée : la porte, la caisse et ses barreaux, la roue du jour, la voiture
func _entree() -> void:
	var z := L / 2; for s in [-1.0, 1.0]: b(Vector3(s * 0.72, 1.35, z - 0.02), Vector3(1.40, 2.7, 0.08), or_m); b(Vector3(s * 0.72, 1.40, z - 0.05), Vector3(1.14, 2.3, 0.06), mat("", Color(0.05, 0.06, 0.09), 1, 0.05, 0.3)); cyl(Vector3(s * 0.16, 1.2, z - 0.13), 0.02, 0.9, or_m)
	b(Vector3(0, 2.86, z - 0.04), Vector3(3.3, 0.30, 0.16), or_m); texte(Vector3(0, 3.42, z - 0.08), PI, "LE CASINO DU LAC", 0.62, Color(1.0, 0.88, 0.68))
	for s in [-1.0, 1.0]: pose("modern_arm_chair_01", Vector3(s * 5.4, 0, z - 1.0), PI, 1.0); pose("modern_arm_chair_01", Vector3(s * 7.4, 0, z - 1.0), PI, 1.0); cyl(Vector3(s * 6.4, 0.20, z - 0.9), 0.03, 0.40, or_m); cyl(Vector3(s * 6.4, 0.42, z - 0.9), 0.26, 0.03, _mn()); cyl(Vector3(s * 6.4, 0.01, z - 0.9), 0.18, 0.02, or_m); _plante(Vector3(s * 3.4, 0, z - 0.9))
	# la caisse
	var x := -13.6; b(Vector3(x, 0.55, 16.0), Vector3(0.62, 1.10, 7.0), bois_m, true); b(Vector3(x, 1.12, 16.0), Vector3(0.86, 0.06, 7.1), _mn()); b(Vector3(x, 2.72, 16.0), Vector3(0.40, 0.46, 7.1), bois_m); b(Vector3(x, 2.97, 16.0), Vector3(0.52, 0.06, 7.2), or_m); mur(Vector3(x, 2.0, 16.0), Vector3(0.3, 2.4, 7.0))
	var ve := _vitre_basse()
	for i in 3: b(Vector3(x, 1.92, 13.67 + i * 2.333), Vector3(0.02, 1.14, 2.25), ve); b(Vector3(x + 0.32, 0.55, 13.67 + i * 2.333), Vector3(0.012, 0.03, 2.0), lum(CHAUD, 2.8))
	for i in 4: b(Vector3(x, 1.82, 12.5 + i * 2.333), Vector3(0.05, 1.36, 0.05), or_m)
	for q in [12.5, 19.5]: b(Vector3(x, H / 2, q), Vector3(0.7, H, 0.3), bois_m, true); b(Vector3(-15.8, H / 2, q), Vector3(4.4, H, 0.2), bois_m, true)
	texte(Vector3(x + 0.23, 2.72, 16.0), PI / 2, "CAISSE", 0.36, Color(1.0, 0.88, 0.68)); poser("lieux", "coffre3", Vector3(-W / 2 + 0.62, 0, 14.0), PI / 2); poser("lieux", "coffre3_porte", Vector3(-W / 2 + 0.62, 0, 14.0), PI / 2)
	for i in 4: for k in 9: _pile(Vector3(-W / 2 + 0.35, 1.06 + 0.0, 16.4 + i * 0.5 + (k % 3) * 0.13), 6 + (i * 5 + k * 3) % 9, (i + k) % 6) if k < 3 else null
	b(Vector3(-W / 2 + 0.36, 0.53, 17.4), Vector3(0.6, 1.04, 2.8), bois_m, true); lampe(Vector3(-15.9, 3.0, 16.0), Color(1.0, 0.90, 0.72), 2.4, 5.0)
	# la roue du jour
	var R: Vector3 = pts.roue; R.z = z - 0.32; roue = MeshInstance3D.new(); var d := QuadMesh.new(); d.size = Vector2(2.5, 2.5); roue.mesh = d; var a := StandardMaterial3D.new(); a.albedo_texture = image("roue"); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.roughness = 0.35; a.emission_enabled = true; a.emission_texture = a.albedo_texture; a.emission_energy_multiplier = 0.35; roue.material_override = a
	roue.position = Vector3(R.x, 2.15, R.z); roue.rotation.y = PI; add_child(roue); cyl(Vector3(R.x, 2.15, R.z + 0.08), 1.32, 0.10, or_m, Basis(Vector3.RIGHT, PI / 2)); cyl(Vector3(R.x, 3.50, R.z - 0.04), 0.10, 0.05, mat("", Color(0.75, 0.10, 0.10), 1, 0.3), Basis(Vector3.RIGHT, PI / 2)); b(Vector3(R.x, 3.40, R.z - 0.05), Vector3(0.05, 0.22, 0.03), mat("", Color(0.75, 0.10, 0.10), 1, 0.3))
	b(Vector3(R.x, 0.42, R.z), Vector3(1.6, 0.84, 0.5), bois_m, true); b(Vector3(R.x, 0.86, R.z), Vector3(1.7, 0.05, 0.6), or_m); texte(Vector3(R.x, 3.86, z - 0.14), PI, "LA ROUE DU JOUR", 0.34, Color(1.0, 0.88, 0.68))
	# la voiture à gagner
	var V: Vector3 = pts.voiture; cyl(V + Vector3(0, 0.12, 0), 3.0, 0.24, _mn()); cyl(V + Vector3(0, 0.245, 0), 3.02, 0.03, or_m); cyl(V + Vector3(0, 0.02, 0), 3.08, 0.04, lum(Color(1.0, 0.72, 0.36), 2.6)); mur(V + Vector3(0, 0.6, 0), Vector3(4.6, 1.2, 4.6))
	plateau = Node3D.new(); plateau.position = V + Vector3(0, 0.262, 0); add_child(plateau)
	for i in 14: var an := i * TAU / 14; var q := V + Vector3(cos(an), 0, sin(an)) * 3.7; cyl(q + Vector3(0, 0.45, 0), 0.03, 0.9, or_m); cyl(q + Vector3(0, 0.93, 0), 0.05, 0.06, or_m); cyl(q + Vector3(0, 0.02, 0), 0.14, 0.04, or_m); var q2 := V + Vector3(cos(an + TAU / 28), 0, sin(an + TAU / 28)) * 3.62; b(q2 + Vector3(0, 0.74, 0), Vector3(0.05, 0.05, TAU * 3.7 / 14 - 0.05), mat("", Color(0.05, 0.08, 0.15), 1, 0.9), false, -(an + TAU / 28))
	for q in [Vector3(2.6, 4.6, 2.0), Vector3(-2.6, 4.6, 1.2)]: var l := SpotLight3D.new(); l.position = V + q; l.spot_range = 9; l.spot_angle = 34; l.light_energy = 9.0; l.light_color = Color(1.0, 0.95, 0.86); add_child(l); l.look_at_from_position(V + q, V + Vector3.UP * 0.5)
func _plante(p: Vector3) -> void: 
	b(p + Vector3(0, 0.21, 0), Vector3(1.0, 0.42, 0.34), bois_m, true); b(p + Vector3(0, 0.425, 0), Vector3(1.02, 0.014, 0.36), or_m); b(p + Vector3(0, 0.03, 0), Vector3(1.02, 0.014, 0.36), lum(CHAUD, 2.6)); for i in 3: pose("potted_plant_04", p + Vector3(-0.26 + i * 0.26, 0.40, 0), i * 1.4, 2.6 + 0.4 * (i % 2), false)

# ───── les jetons : une pile
const JETONS := [Color(0.88, 0.86, 0.80), Color(0.72, 0.08, 0.10), Color(0.08, 0.34, 0.72), Color(0.06, 0.44, 0.24), Color(0.07, 0.07, 0.09), Color(0.42, 0.14, 0.60)]
static func jeton_mat(c: int) -> StandardMaterial3D:
	if not _me.has(c): var a := StandardMaterial3D.new(); a.albedo_color = JETONS[c]; a.roughness = 0.45; _me[c] = a
	return _me[c]
func _pile(p: Vector3, n: int, c: int) -> void: for i in n: cyl(p + Vector3(0, 0.004 + i * 0.0085, 0), 0.0215, 0.0072, jeton_mat(c) if i % 5 != 4 else jeton_mat(0))

# ───── les machines à sous
const PROFIL := [Vector2(-0.34, 0.0), Vector2(0.26, 0.0), Vector2(0.27, 0.60), Vector2(0.42, 0.74), Vector2(0.42, 0.80), Vector2(0.16, 0.90), Vector2(0.10, 1.53), Vector2(0.17, 1.57), Vector2(0.17, 2.42), Vector2(0.06, 2.50), Vector2(-0.34, 2.50)]   # vu de côté : (avant, hauteur)
static func _borne() -> ArrayMesh:
	if _me.has("borne"): return _me.borne
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P := PackedVector2Array(PROFIL); var l := 0.42; var T := Geometry2D.triangulate_polygon(P)
	for i in P.size():
		var u := P[i]; var v := P[(i + 1) % P.size()]; var n := Vector3(0, -(v.x - u.x), v.y - u.y).normalized(); if n.length() < 0.5: continue
		for q in [[-l, u], [l, u], [l, v], [-l, u], [l, v], [-l, v]]: s.set_normal(n); s.add_vertex(Vector3(q[0], q[1].y, q[1].x))
	for sx in [-1.0, 1.0]:
		for i in range(0, T.size(), 3):
			for k in ([0, 1, 2] if sx > 0 else [0, 2, 1]): var q := P[T[i + k]]; s.set_normal(Vector3(sx, 0, 0)); s.add_vertex(Vector3(sx * l, q.y, q.x))
	_me.borne = s.commit(); return _me.borne
static func ecran_mat(k: String) -> ShaderMaterial:
	if not _me.has(k): var a := ShaderMaterial.new(); a.shader = load("res://shaders/ecran_sous.gdshader"); a.set_shader_parameter("planche", image(k)); a.set_shader_parameter("fond", image(k + "_fond")); a.set_shader_parameter("n", float(Machines.M[k].w.size())); var c := Color(Machines.M[k].co); a.set_shader_parameter("teinte", Vector3(c.r, c.g, c.b)); _me[k] = a
	return _me[k]
func _bornes() -> void:
	var K := Machines.M.keys(); var n := 0; var P := []
	for i in 8: P.append([Vector3(-W / 2 + 0.36, 0, 7.6 - i * 2.0), PI / 2])
	for i in 5: P.append([Vector3(-12.55, 0, 5.6 - i * 2.2), -PI / 2]); P.append([Vector3(-11.85, 0, 5.6 - i * 2.2), PI / 2])
	for i in 6: P.append([Vector3(-6.95, 0, 6.7 - i * 2.2), -PI / 2]); P.append([Vector3(-6.25, 0, 6.7 - i * 2.2), PI / 2])
	for q in P: _une(K[(n * 7) % 15] if n < 15 else K[(n * 7 + 4) % 15], q[0], q[1]); n += 1
	for x in [-12.2, -6.6]:   # l'estrade et l'enseigne lumineuse de chaque rangée
		var l := 10.4 if x < -10 else 12.6; var z := 1.2; b(Vector3(x, 0.03, z), Vector3(1.7, 0.06, l), _mn()); b(Vector3(x, 2.62, z), Vector3(0.5, 0.16, l), bois_m); b(Vector3(x, 2.74, z), Vector3(0.16, 0.10, l - 0.2), lum(BLEU if x < -10 else VIOLET, 2.6))
func _une(k: String, p: Vector3, r: float) -> void:
	var B := Basis(Vector3.UP, r); var X := Transform3D(B, p); var co := Color(Machines.M[k].co); var corps_ := mat("", Color(0.055, 0.05, 0.06), 1, 0.22, 0.5); if not lots.has(corps_): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[corps_] = s
	(lots[corps_] as SurfaceTool).append_from(_borne(), 0, X); mur(p + Vector3(0, 1.25, 0) + B * Vector3(0, 0, -0.02), Vector3(0.84, 2.5, 0.72), r); var li := lum(co, 2.6)
	for s in [-1.0, 1.0]:   # filets de lumière et joncs dorés
		_plaque(X, Vector3(s * 0.405, 1.99, 0.176), Vector3(0.022, 0.84, 0.014), li); _plaque(X, Vector3(s * 0.405, 1.215, 0.135), Vector3(0.022, 0.62, 0.014), li, -0.095); _plaque(X, Vector3(s * 0.405, 0.32, 0.268), Vector3(0.022, 0.56, 0.014), li)
	_plaque(X, Vector3(0, 0.77, 0.424), Vector3(0.84, 0.05, 0.012), or_m); _plaque(X, Vector3(0, 1.55, 0.14), Vector3(0.84, 0.035, 0.08), or_m); _plaque(X, Vector3(0, 0.34, 0.268), Vector3(0.62, 0.42, 0.01), li); _plaque(X, Vector3(0, 0.34, 0.272), Vector3(0.60, 0.40, 0.012), bois_m); _plaque(X, Vector3(0, 0.03, 0.27), Vector3(0.84, 0.06, 0.02), or_m)
	for i in 5: _plaque(X, Vector3(-0.30 + i * 0.105, 0.852, 0.31), Vector3(0.078, 0.022, 0.05), lum([Color(1.0, 0.9, 0.7), Color(1.0, 0.35, 0.25), Color(1.0, 0.75, 0.2)][i % 3], 1.2), 0.367)
	cyl(X * Vector3(0.29, 0.856, 0.30), 0.062, 0.03, or_m, B * Basis(Vector3.RIGHT, 0.367)); cyl(X * Vector3(0.29, 0.868, 0.304), 0.050, 0.03, li, B * Basis(Vector3.RIGHT, 0.367))
	var af := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.75, 0.80); af.mesh = q
	af.material_override = _aff(k); af.transform = X * Transform3D(Basis.IDENTITY, Vector3(0, 1.99, 0.178)); add_child(af)
	var ec := MeshInstance3D.new(); var q2 := QuadMesh.new(); q2.size = Vector2(0.76, 0.57); ec.mesh = q2; ec.material_override = ecran_mat(k); ec.transform = X * Transform3D(Basis(Vector3.RIGHT, -0.095), Vector3(0, 1.215, 0.139)); add_child(ec); ec.set_instance_shader_parameter("ph", fposmod(jeux.size() * 0.37, 5.0))
	for m in [af, ec]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var si := p + B * Vector3(0, 0, 0.98); _tabouret(si, 0.46); jeux.append({"t": "sous", "k": k, "p": si, "r": r + PI, "c": X * Vector3(0, 1.215, 0.14), "ecran": ec, "pris": false, "f": B * Vector3(0, 0, 1)})
static func _aff(k: String) -> StandardMaterial3D:   # l'affiche d'une machine, éclairée de l'intérieur
	var ka := k + "a"; if not _me.has(ka): var a := StandardMaterial3D.new(); a.albedo_color = Color.BLACK; a.emission_enabled = true; a.emission = Color.BLACK; a.emission_texture = image(k + "_aff"); a.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; a.emission_energy_multiplier = 1.25; a.uv1_scale = Vector3(1, 0.80, 1); a.uv1_offset = Vector3(0, 0.04, 0); a.roughness = 0.2; _me[ka] = a
	return _me[ka]
func _plaque(X: Transform3D, c: Vector3, t: Vector3, m: Material, inc := 0.0) -> void:
	if not lots.has(m): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); lots[m] = s
	var x := BoxMesh.new(); x.size = t; (lots[m] as SurfaceTool).append_from(x, 0, X * Transform3D(Basis(Vector3.RIGHT, inc), c))
func _tabouret(p: Vector3, h: float) -> void: cyl(p + Vector3(0, h - 0.03, 0), 0.20, 0.09, cuir_m, Basis.IDENTITY, 0.19); cyl(p + Vector3(0, h - 0.08, 0), 0.205, 0.03, or_m); cyl(p + Vector3(0, h / 2, 0), 0.03, h, or_m); cyl(p + Vector3(0, 0.02, 0), 0.21, 0.04, or_m, Basis.IDENTITY, 0.19); mur(p + Vector3(0, h / 2, 0), Vector3(0.3, h, 0.3))

# ───── les tables : un contour, son tapis, son bourrelet de cuir et son jupon de bois
const Y := 0.80
func _contour(P: PackedVector2Array, c: Vector3, tex: String, R: Rect2) -> void:   # R : la part du monde (autour de c) que couvre l'image du tapis
	var m := MeshInstance3D.new(); var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var T := Geometry2D.triangulate_polygon(P)
	for i in range(0, T.size(), 3): for k in [0, 1, 2]: var q := P[T[i + k]]; s.set_normal(Vector3.UP); s.set_uv((q - R.position) / R.size); s.add_vertex(Vector3(q.x, 0, q.y))
	m.mesh = s.commit(); var a := StandardMaterial3D.new(); a.albedo_texture = image(tex); a.roughness = 0.95; a.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = a; m.position = c + Vector3(0, Y, 0); add_child(m)
	for i in P.size():
		var u := P[i]; var v := P[(i + 1) % P.size()]; var d := v - u; var l := d.length(); var r := atan2(d.x, d.y); var mi := (u + v) / 2; var ce := c + Vector3(mi.x, 0, mi.y); var n := Vector2(d.y, -d.x).normalized(); if n.dot(mi) < 0: n = -n
		var bo := Basis(Vector3.UP, r) * Basis(Vector3.RIGHT, PI / 2); cyl(ce + Vector3(n.x * 0.05, Y + 0.012, n.y * 0.05), 0.062, l + 0.05, cuir_m, bo); b(ce + Vector3(n.x * 0.03, Y - 0.10, n.y * 0.03), Vector3(0.05, 0.16, l + 0.05), bois_m, false, r); b(ce + Vector3(n.x * 0.035, Y - 0.17, n.y * 0.035), Vector3(0.06, 0.012, l + 0.05), or_m, false, r); b(ce + Vector3(n.x * 0.03, Y - 0.19, n.y * 0.03), Vector3(0.03, 0.02, l + 0.03), lum(CHAUD, 2.4), false, r)
func _pied(c: Vector3, t: Vector2) -> void:
	b(c + Vector3(0, 0.36, 0), Vector3(t.x, 0.68, t.y), bois_m); b(c + Vector3(0, 0.05, 0), Vector3(t.x + 0.12, 0.10, t.y + 0.12), or_m); mur(c + Vector3(0, 0.42, 0), Vector3(t.x + 0.7, 0.84, t.y + 0.35))
func _tables() -> void:
	for x in [6.6, 13.4]: _blackjack(Vector3(x, 0, 7.4), 7.4 if x < 10 else 7.4)
	for x in [6.6, 13.4]: _roulette(Vector3(x, 0, 0.0))
	_salon(Vector3(10.6, 0, -9.6))
func _blackjack(c: Vector3, _z: float) -> void:
	var P := PackedVector2Array([Vector2(-1.10, -0.42), Vector2(1.10, -0.42)]); for i in 19: var a := i * PI / 18; P.append(Vector2(cos(a) * 1.10, -0.10 + sin(a) * 0.86))
	_contour(P, c, "tapis_bj", Rect2(-1.10, -0.46, 2.2, 1.24)); _pied(c + Vector3(0, 0, 0.1), Vector2(1.0, 0.5)); var y := Vector3(0, Y, 0)
	b(c + y + Vector3(0, 0.02, -0.31), Vector3(0.78, 0.04, 0.16), or_m); for i in 6: for k in 2: _pile(c + y + Vector3(-0.30 + i * 0.12, 0.03, -0.35 + k * 0.07), 8 + (i * 3 + k) % 6, i)
	b(c + y + Vector3(-0.78, 0.07, -0.22), Vector3(0.14, 0.13, 0.30), mat("", Color(0.05, 0.05, 0.06), 1, 0.2, 0.3), false, 0.4); b(c + y + Vector3(0.80, 0.04, -0.24), Vector3(0.12, 0.07, 0.18), mat("", Color(0.05, 0.05, 0.06), 1, 0.2, 0.3), false, -0.3)
	var n := jeux.size(); jeux.append({"t": "bj", "k": "", "p": c + Vector3(0, 0, 1.22), "r": PI, "c": c + y, "pris": false})
	for a in [-0.60, -0.30, 0.0, 0.30, 0.60]: _tabouret(c + Vector3(sin(a) * 1.75, 0, -0.52 + cos(a) * 1.75), 0.48)
	croupiers[n] = _personne("Business_Male_01" if c.x < 10 else "Business_Female_01", c + Vector3(0, 0, -0.86), 0.0, "table", "croupier"); _client_en(c + Vector3(sin(-0.6) * 1.75, 0, -0.52 + cos(0.6) * 1.75), PI - 0.6); if c.x > 10: _client_en(c + Vector3(sin(0.6) * 1.75, 0, -0.52 + cos(0.6) * 1.75), PI + 0.6)
## une pièce tournée : le profil (rayon, hauteur) fait un tour complet
static func tournage(P: Array, n := 72) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in P.size() - 1:
		var u: Vector2 = P[i]; var v: Vector2 = P[i + 1]; var no := Vector2(-(v.y - u.y), v.x - u.x).normalized() * (-1.0 if v.x < u.x else 1.0); if is_equal_approx(u.x, v.x): no = Vector2(1, 0)
		for k in n:
			var a := k * TAU / n; var z := (k + 1) * TAU / n
			for q in [[u, a], [v, a], [v, z], [u, a], [v, z], [u, z]]: s.set_normal(Vector3(cos(q[1]) * no.x, no.y, sin(q[1]) * no.x)); s.add_vertex(Vector3(cos(q[1]) * q[0].x, q[0].y, sin(q[1]) * q[0].x))
	return s.commit()
func _piece(m: Mesh, p: Vector3, ma: Material, sur: Node3D = null) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m; i.material_override = ma; i.position = p; (sur if sur else self).add_child(i); return i
func _roulette(c: Vector3) -> void:   # un tapis uni avec UNE grille à droite, la cuvette à gauche
	var P := PackedVector2Array(); var co := 0.16; for q in [[1.60 - co, 0.50 - co, 0.0], [-1.72 + co, 0.50 - co, PI / 2], [-1.72 + co, -0.64 + co, PI], [1.60 - co, -0.64 + co, PI * 1.5]]: for i in 7: var a: float = q[2] + i * PI / 12; P.append(Vector2(q[0] + cos(a) * co, q[1] + sin(a) * co))
	_contour(P, c, "tapis_roulette", Rect2(-1.72, -0.64, 3.32, 1.14)); _pied(c + Vector3(-0.06, 0, -0.07), Vector2(2.2, 0.62)); var w := c + Vector3(-1.10, Y, -0.07)
	# la cuvette : laque noire, piste polie, cylindre au milieu (Tapis le fait tourner et y pose la bille)
	if not _me.has("cuv"): _me.cuv = tournage([Vector2(0.505, 0.0), Vector2(0.505, 0.125), Vector2(0.485, 0.150), Vector2(0.455, 0.152)]); _me.piste = tournage([Vector2(0.455, 0.152), Vector2(0.435, 0.138), Vector2(0.395, 0.128), Vector2(0.350, 0.100), Vector2(0.342, 0.080)]); _me.cone = tournage([Vector2(0.156, 0.002), Vector2(0.10, 0.022), Vector2(0.055, 0.050), Vector2(0.03, 0.062)])
	_piece(_me.cuv, w, bois_m); var pi_ := mat("", Color(0.15, 0.075, 0.042), 1, 0.12, 0.1); (pi_ as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED; _piece(_me.piste, w, pi_)
	_anneau(w + Vector3(0, 0.150, 0), 0.470, 0.006, or_m); _anneau(w + Vector3(0, 0.104, 0), 0.347, 0.005, or_m); _anneau(w + Vector3(0, 0.03, 0), 0.508, 0.006, lum(CHAUD, 2.4))
	for i in 8: var a := (i + 0.5) * TAU / 8; b(w + Vector3(cos(a) * 0.374, 0.120, sin(a) * 0.374), Vector3(0.034, 0.008, 0.010) if i % 2 else Vector3(0.010, 0.008, 0.034), or_m, false, -a)
	var cy := Node3D.new(); cy.position = w + Vector3(0, 0.106, 0); add_child(cy); var qm := QuadMesh.new(); qm.size = Vector2(0.68, 0.68); var a := StandardMaterial3D.new(); a.albedo_texture = image("cylindre"); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; a.roughness = 0.22; a.metallic = 0.1; a.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; _piece(qm, Vector3.ZERO, a, cy).rotation.x = -PI / 2
	if not _me.has("sep"):   # les 37 séparations entre les cases
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var x := BoxMesh.new(); x.size = Vector3(0.003, 0.014, 0.066); for i in 37: var an := (i + 0.5) * TAU / 37; s.append_from(x, 0, Transform3D(Basis(Vector3.UP, -an), Vector3(sin(an) * 0.190, 0.007, -cos(an) * 0.190)))
		_me.sep = s.commit()
	_piece(_me.sep, Vector3.ZERO, or_m, cy); _piece(_me.cone, Vector3.ZERO, bois_m, cy)
	for q in [[0.030, 0.018, 0.075], [0.012, 0.012, 0.110], [0.022, 0.004, 0.140]]: var x := CylinderMesh.new(); x.bottom_radius = q[0]; x.top_radius = q[1]; x.height = 0.045; _piece(x, Vector3(0, q[2], 0), or_m, cy)
	for i in 4: var x := BoxMesh.new(); x.size = Vector3(0.075, 0.009, 0.009); var m := _piece(x, Vector3(cos(i * PI / 2) * 0.042, 0.108, -sin(i * PI / 2) * 0.042), or_m, cy); m.rotation.y = i * PI / 2
	tourne.append(cy); for i in 6: _pile(c + Vector3(0.62 + (i % 3) * 0.06, Y, -0.55 + (i / 3) * 0.06), 10 + i * 2 % 7, i)
	var n := jeux.size(); jeux.append({"t": "rou", "k": "", "p": c + Vector3(0.30, 0, 1.10), "r": PI, "c": c + Vector3(0, Y, 0), "cyl": cy, "pris": false}); _tableau(n, c + Vector3(-1.10, 0, -0.98))
	croupiers[n] = _personne("Business_Female_01" if c.x < 10 else "Business_Male_01", c + Vector3(0.1, 0, -1.10), 0.0, "table", "croupier"); _personne(_client(), c + Vector3(1.40, 0, 0.98), PI + 0.5, "ecoute"); _personne(_client(), c + Vector3(-0.72, 0, 1.06), PI - 0.2, "")
	if c.x > 10: _personne(_client(), c + Vector3(2.08, 0, -0.1), -PI / 2, "ecoute")
## l'écran des derniers numéros, derrière la cuvette
var tableaux := {}             # numéro du jeu : [les numéros, les étiquettes]
func _tableau(n: int, p: Vector3) -> void:
	b(p + Vector3(0, 0.03, 0), Vector3(0.44, 0.05, 0.34), bois_m, true); b(p + Vector3(0, 0.70, -0.03), Vector3(0.07, 1.36, 0.05), bois_m); b(p + Vector3(0, 1.80, 0), Vector3(0.50, 0.98, 0.05), bois_m); for s in [-1.0, 1.0]: b(p + Vector3(s * 0.252, 1.80, 0.02), Vector3(0.008, 0.98, 0.02), lum(CHAUD, 2.8))
	var T := []; for i in 10: var l := Label3D.new(); l.font = Hud.T2; l.font_size = 72; l.pixel_size = 0.0017 if i else 0.0034; l.outline_size = 0; l.shaded = false; l.double_sided = false; l.position = p + (Vector3(0, 2.09, 0.03) if i == 0 else Vector3(-0.14 + (i - 1) % 3 * 0.14, 1.83 - (i - 1) / 3 * 0.15, 0.03)); add_child(l); T.append(l)
	var N := []; for i in 10: N.append(g.randi() % 37)
	tableaux[n] = [N, T]; numeros(n)
func numeros(n: int, neuf := -1) -> void:
	var q: Array = tableaux[n]; if neuf >= 0: q[0].push_front(neuf); q[0].resize(10)
	for i in 10: var x: int = q[0][i]; q[1][i].text = str(x); q[1][i].modulate = Color(0.25, 0.95, 0.60) if x == 0 else (Color(1.0, 0.30, 0.36) if x in Cartes.ROUGES else Color(0.92, 0.94, 0.98))
func _salon(c: Vector3) -> void:   # le poker : une estrade, une balustrade, un tapis à part
	b(c + Vector3(0, 0.012, 0), Vector3(8.4, 0.02, 7.0), mat("moquette", Color(0.20, 0.15, 0.38), 0.9))
	for s in [-1.0, 1.0]: _balustre(c + Vector3(s * 4.2, 0, -3.5), c + Vector3(s * 4.2, 0, 3.5))
	_balustre(c + Vector3(-4.2, 0, 3.5), c + Vector3(-1.3, 0, 3.5)); _balustre(c + Vector3(1.3, 0, 3.5), c + Vector3(4.2, 0, 3.5)); _balustre(c + Vector3(-4.2, 0, -3.5), c + Vector3(4.2, 0, -3.5))
	_poker(c, Cartes.HABITUES, 0)
	for x in [-3.6, 3.6]: _plante(c + Vector3(x, 0, -3.1)); 
## une table de poker : quatre joueurs assis, le croupier, et ta chaise
func _poker(c: Vector3, qui: Array, i0: int) -> void:
	var P := PackedVector2Array(); for i in 32: var a := i * TAU / 32; var v := Vector2(cos(a), sin(a)); P.append(Vector2(signf(v.x) * pow(absf(v.x), 0.72) * 1.30, signf(v.y) * pow(absf(v.y), 0.72) * 0.72))
	_contour(P, c, "tapis_poker", Rect2(-1.30, -0.70, 2.6, 1.4)); _pied(c, Vector2(1.3, 0.5)); var n := jeux.size(); jeux.append({"t": "pok", "k": "", "p": c + Vector3(0, 0, 1.22), "r": PI, "c": c + Vector3(0, Y, 0), "pris": false, "qui": qui})
	croupiers[n] = _personne("Business_Male_01" if i0 % 2 == 0 else "Business_Female_01", c + Vector3(0, 0, -1.0), 0.0, "table", "croupier"); _chaise(c + Vector3(0, 0, 1.20), PI)
	for i in 4:
		var q: Array = PLACES[i]; var p := c + Vector3(q[0], 0, q[1]); _chaise(p, q[2]); if Reglages.v.q > 0 or i0 < 3 or i % 2: habitues.append(_personne(qui[i][1], p, q[2], "assis", "habitue"))
		if i0: for k in 3: _pile(c + Vector3(q[0] * 0.62 + k * 0.05, Y, q[1] * 0.60), 4 + (i * 5 + k * 3 + i0) % 9, (i + k + i0) % 6)

# ───── l'aile de l'est : le grand salon de poker, deux blackjacks et une roulette de plus, un coin feutré
const AILE := 24.0             # largeur
const SUD := 10.0              # jusqu'où elle va vers l'entrée
func _aile() -> void:
	var x0 := W / 2; var mn := _mn(); var noyer := mat("bois", Color(0.78, 0.66, 0.52), 0.5, 0.45)
	# l'ouverture : une poutre de marbre noir portée par des piliers
	b(Vector3(x0 + 0.05, H - 0.65, (SUD - L / 2) / 2), Vector3(0.5, 1.3, SUD + L / 2), mn); b(Vector3(x0 - 0.21, H - 1.29, (SUD - L / 2) / 2), Vector3(0.03, 0.03, SUD + L / 2), lum(CHAUD, 2.8)); for z in [-21.7, -13.9, -6.4, 1.6, 9.7]: _colonne(Vector3(x0 + 0.05, 0, z), mn)
	texte(Vector3(x0 - 0.22, H - 0.68, -2.4), -PI / 2, "LE GRAND SALON", 0.62, Color(1.0, 0.88, 0.68)); b(Vector3(x0 + AILE / 2, 0.004, -5.0), Vector3(AILE, 0.012, 3.0), mat("marbre", Color(0.80, 0.83, 0.88), 0.35, 0.10)); for s in [-1.0, 1.0]: b(Vector3(x0 + AILE / 2, 0.006, -5.0 + s * 1.5), Vector3(AILE, 0.014, 0.14), mn)
	var n := 1; for z in [-10.6, -17.2]: for x in [22.6, 30.0, 37.4]:
		var c := Vector3(x, 0, z); b(c + Vector3(0, 0.008, 0), Vector3(6.2, 0.014, 5.6), mat("moquette", Color(0.24, 0.18, 0.44), 0.9)); for s in [-1.0, 1.0]: b(c + Vector3(s * 3.1, 0.010, 0), Vector3(0.05, 0.02, 5.6), or_m); b(c + Vector3(0, 0.010, s * 2.8), Vector3(6.2, 0.02, 0.05), or_m)
		_poker(c, Cartes.AUTRES[(n - 1) % Cartes.AUTRES.size()], n); _abatjour(c + Vector3(0, 3.5, 0)); n += 1
	for x in [22.6, 37.4]: _blackjack(Vector3(x, 0, 1.0), 0.0); _abatjour(Vector3(x, 3.5, 1.0))
	_roulette(Vector3(30.0, 0, 1.4)); _abatjour(Vector3(30.0, 3.5, 1.4))
	for x in [26.0, 34.0]: _lustre(Vector3(x, H, -5.0)); lampe(Vector3(x, 3.6, -5.0), Color(1.0, 0.88, 0.74), 3.2, 9.0)
	# le coin feutré : des canapés capitonnés, du champagne
	for i in 3:
		var c := Vector3(23.0 + i * 7.0, 0, SUD - 0.75); var q := pose("m:chester", c, PI); Materiel.teindre(q, [Color(0.75, 0.95, 1.6), Color(1.5, 0.9, 0.6), Color(0.75, 0.95, 1.6)][i] * 1.4); var t0 := pose("m:coffee_table_round_01", c - Vector3(0, 0, 1.35), i, 0.75, false); Materiel.teindre(t0, Color(0.4, 0.4, 0.45)); mur(c + Vector3(0, 0.3, -1.35), Vector3(0.7, 0.6, 0.7))
		Materiel.semer(self, "verre_c", [Transform3D(Basis.IDENTITY, c + Vector3(0.2, 0.37, -1.3)), Transform3D(Basis.IDENTITY, c + Vector3(-0.15, 0.37, -1.5))]); Materiel.semer(self, "champagne", [Transform3D(Basis.IDENTITY, c + Vector3(0.0, 0.37, -1.25))])
		for s in ([-1.0, 1.0] if i != 1 else [1.0]): _personne(_client(), c + Vector3(s * 0.52, 0.0, -0.10), PI, "assis_bas")
		lampe(c + Vector3(0, 2.6, -1.4), Color(1.0, 0.80, 0.58), 2.2, 5.0)
	for q in [Vector3(19.4, 0, SUD - 0.6), Vector3(26.5, 0, SUD - 0.6), Vector3(33.5, 0, SUD - 0.6), Vector3(41.0, 0, SUD - 0.6), Vector3(41.3, 0, -5.0)]: _plante(q)
	texte(Vector3(x0 + AILE - 0.12, 4.3, -13.8), -PI / 2, "POKER", 0.55, Color(1.0, 0.88, 0.68)); _personne("Security_Male_01", Vector3(x0 + 1.2, 0, -2.6), PI / 2, "", "vigile")
	var r := ReflectionProbe.new(); r.size = Vector3(AILE + 0.6, H + 0.6, SUD + L / 2 + 0.6); r.position = Vector3(x0 + AILE / 2, H / 2, (SUD - L / 2) / 2); r.interior = true; r.box_projection = true; r.update_mode = ReflectionProbe.UPDATE_ONCE; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = Color(1.0, 0.96, 0.90); r.ambient_color_energy = 0.75; add_child(r)
const PLACES := [[-1.62, 0.42, PI / 2 + 0.25], [-1.28, -0.92, 0.75], [1.28, -0.92, -0.75], [1.62, 0.42, -PI / 2 - 0.25]]
static func _vitre_basse() -> StandardMaterial3D:
	if not _me.has("verre"): var v := StandardMaterial3D.new(); v.albedo_color = Color(0.55, 0.75, 0.90, 0.13); v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; v.roughness = 0.04; v.metallic_specular = 0.9; _me.verre = v
	return _me.verre
func _balustre(p: Vector3, q: Vector3) -> void:   # un garde-corps de verre, un filet de lumière au pied
	var m := (p + q) / 2; var l := p.distance_to(q); var x := absf(q.x - p.x) > 0.1; var t := func(y: float, h: float, e: float, ma: Material) -> void: b(m + Vector3(0, y, 0), Vector3(l, h, e) if x else Vector3(e, h, l), ma)
	t.call(0.50, 0.86, 0.016, _vitre_basse()); t.call(0.95, 0.045, 0.05, or_m); t.call(0.05, 0.07, 0.06, bois_m); t.call(0.092, 0.014, 0.03, lum(VIOLET, 2.6)); mur(m + Vector3(0, 0.55, 0), Vector3(l, 1.1, 0.12) if x else Vector3(0.12, 1.1, l))
func _client_en(p: Vector3, r: float) -> void: _personne(_client(), p, r, "assis")

# ───── le bar
func _bar() -> void:
	var z := -L / 2; var x0 := -9.5; var l := 12.0; var mn := _mn()
	b(Vector3(x0, 0.54, z + 2.6), Vector3(l, 1.08, 0.60), bois_m, true); b(Vector3(x0, 1.11, z + 2.62), Vector3(l + 0.2, 0.06, 0.84), mn); b(Vector3(x0, 1.05, z + 3.0), Vector3(l, 0.03, 0.02), lum(Color(1.0, 0.62, 0.28), 2.6)); cyl(Vector3(x0, 0.20, z + 3.12), 0.025, l, or_m, Basis(Vector3.FORWARD, PI / 2))
	for i in 13: b(Vector3(x0 - l / 2 + i * l / 12, 0.54, z + 2.92), Vector3(0.08, 1.0, 0.04), or_m)
	b(Vector3(x0, 1.9, z + 0.06), Vector3(l, 3.0, 0.04), mat("", Color(0.030, 0.045, 0.070), 1, 0.10, 0.5)); b(Vector3(x0, 0.5, z + 0.35), Vector3(l, 1.0, 0.5), bois_m); b(Vector3(x0, 1.02, z + 0.35), Vector3(l, 0.05, 0.56), mn)
	var R := [] 
	for y in 4:
		b(Vector3(x0, 1.42 + y * 0.52, z + 0.24), Vector3(l - 0.3, 0.03, 0.32), or_m); b(Vector3(x0, 1.40 + y * 0.52, z + 0.10), Vector3(l - 0.3, 0.02, 0.03), lum(Color(1.0, 0.70, 0.36), 3.2))
		for i in int((l - 0.6) / 0.115):
			if (i * 7 + y * 5) % 17 == 0: continue
			var co: Color = [Color(0.36, 0.16, 0.04), Color(0.05, 0.16, 0.07), Color(0.66, 0.68, 0.64), Color(0.45, 0.05, 0.05), Color(0.08, 0.12, 0.30), Color(0.55, 0.33, 0.06)][(i * 3 / 4 + y * 2) % 6]; var h := 0.28 + 0.05 * float((i / 3 + y) % 3) / 2; R.append([Transform3D(Basis.from_scale(Vector3(h, h, h)), Vector3(x0 - l / 2 + 0.35 + i * 0.115, 1.435 + y * 0.52, z + 0.24)), g.randi() % 64, co])
	var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_custom_data = true; u.use_colors = true; u.mesh = Magasin._bouteille(); u.instance_count = R.size()
	for i in R.size(): u.set_instance_transform(i, R[i][0]); u.set_instance_custom_data(i, Color(R[i][1] % 8, R[i][1] / 8, 0, 0)); u.set_instance_color(i, R[i][2])
	var n := MultiMeshInstance3D.new(); n.multimesh = u; n.material_override = Magasin._sh(Magasin.FIOLE, "produits"); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
	for i in 8: _tabouret(Vector3(x0 - 4.9 + i * 1.4, 0, z + 3.7), 0.78)
	for i in 4: var x := x0 - 4.5 + i * 3.0; cyl(Vector3(x, 3.6, z + 2.7), 0.010, H - 3.2, or_m); cyl(Vector3(x, 2.62, z + 2.7), 0.16, 0.24, or_m, Basis.IDENTITY, 0.05); cyl(Vector3(x, 2.50, z + 2.7), 0.10, 0.04, lum(Color(1.0, 0.80, 0.50), 4.0)); lampe(Vector3(x, 2.2, z + 2.9), Color(1.0, 0.76, 0.48), 1.7, 4.0)
	texte(Vector3(x0, 4.35, z + 0.10), 0, "LE BAR DU LAC", 0.62, Color(1.0, 0.88, 0.68))
	for i in 3:   # des fauteuils autour de tables basses
		var c := Vector3(-15.0 + i * 5.2, 0, -12.2); for s in [-1.0, 1.0]: pose("modern_arm_chair_01", c + Vector3(s * 1.05, 0, 0), -s * PI / 2, 1.0)
		cyl(c + Vector3(0, 0.46, 0), 0.42, 0.04, mn); cyl(c + Vector3(0, 0.23, 0), 0.03, 0.46, or_m); cyl(c + Vector3(0, 0.02, 0), 0.26, 0.04, or_m); cyl(c + Vector3(0, 0.53, 0), 0.05, 0.10, lum(Color(1.0, 0.62, 0.30), 3.0)); mur(c + Vector3(0, 0.3, 0), Vector3(0.7, 0.6, 0.7))
		if i != 1: _personne(_client(), c + Vector3(-1.0, -0.02, 0), PI / 2, "assis_bas"); _personne(_client(), c + Vector3(1.0, -0.02, 0), -PI / 2, "assis_bas")
	for q in [Vector3(-2.6, 0, z + 0.7), Vector3(3.6, 0, z + 0.7), Vector3(W / 2 - 1.0, 0, z + 0.8)]: _plante(q)

# ───── les gens
var marche: Array = []         # ceux qui se promènent : {q, a, t}
const TOURS := [Vector3(0.6, 0, 9.0), Vector3(-9.4, 0, 9.4), Vector3(-9.4, 0, -6.6), Vector3(-0.8, 0, -8.0), Vector3(3.9, 0, 3.8), Vector3(16.6, 0, 3.8), Vector3(-9.4, 0, 1.0), Vector3(0.9, 0, 0.6), Vector3(-1.0, 0, -13.2), Vector3(-15.2, 0, 9.4), Vector3(-15.0, 0, 0.0), Vector3(3.9, 0, -4.0), Vector3(16.6, 0, -4.6), Vector3(26.3, 0, -5.0), Vector3(40.0, 0, -5.0), Vector3(26.3, 0, 4.6), Vector3(33.7, 0, -13.9)]
const VOISINS := [[0, 1, 2 + 2, 7], [0, 6, 9], [6, 3], [2, 8, 7, 11], [0, 5, 7, 11], [4], [1, 2], [0, 3, 4], [3], [1, 10], [9], [3, 4, 12], [11, 13], [12, 14, 15], [13], [13, 12], [13]]
func _gens() -> void:
	for q in [Vector3(1.9, 0, L / 2 - 1.2), Vector3(-1.9, 0, L / 2 - 1.2)]: _personne("Security_Male_01", q, PI, "", "vigile")
	_personne("Security_Male_01", Vector3(10.4, 0, -L / 2 + 0.95), 0.1, "", "vigile")
	_personne("Business_Female_01", Vector3(-14.5, 0, 14.9), PI / 2, "", "caissier"); _personne("Business_Male_03", Vector3(-14.5, 0, 17.2), PI / 2, "table", "caissier2")
	_personne("Business_Male_01", Vector3(-10.4, 0, -L / 2 + 1.55), 0.0, "table", "barman"); _personne("Female_Adult_05", Vector3(-6.4, 0, -L / 2 + 1.55), 0.0, "", "barmaid")
	for i in [2, 5]:
		var place_bar := Vector3(-9.5 - 4.9 + i * 1.4 + 0.7, 0, -L / 2 + 3.6)
		var modele_bar := DISTRIBUTION.casino(_client(), 1 if i == 2 else 2, _invites_meshy)
		if modele_bar in _invites_meshy:
			var invitee := INVITEE.new(modele_bar)
			add_child(invitee)
			invitee.position = place_bar
			invitee.rotation.y = PI
		else:
			_personne(modele_bar, place_bar, PI, "ecoute")
	var J := range(jeux.size()).filter(func(i): return jeux[i].t == "sous"); var n := 0
	for i in J: if (i * 7) % 30 in [1, 6, 10, 17, 21, 25, 28]: jeux[i].pris = true; _personne(_client(), jeux[i].p, jeux[i].r, "assis"); n += 1
	for i in (9 if Reglages.v.q > 0 else 4): var d := i * 5 % TOURS.size(); var q := _personne(_client() if i else "Business_Male_06", TOURS[d], 0.0, "", "va"); marche.append({"q": q, "i": d, "a": d, "t": g.randf() * 5.0})
func _ready() -> void:
	var M := Auto.new(VOITURE, Color("d8a93a")); plateau.add_child(M); M.position = Vector3.ZERO; M.set_process(false); M.set_physics_process(false)
var _lance := 0.0              # vitesse de la roue du jour
func _process(dt: float) -> void:
	super._process(dt); plateau.rotation.y += dt * 0.25
	for m in marche:
		var q: Dictionary = m.q; m.t -= dt; if peur or m.t > 0: q.mv = 0.0; continue
		var v: Vector3 = TOURS[m.a] - q.p; v.y = 0
		if v.length() < 0.3:
			m.i = m.a; m.a = VOISINS[m.i][g.randi() % VOISINS[m.i].size()]; if g.randf() < 0.45: m.t = g.randf_range(2.0, 9.0)
		else: v = v.normalized(); q.p += v * 1.15 * dt; q.r = lerp_angle(q.r, atan2(v.x, v.z), 1 - exp(-dt * 6)); q.mv = 1.15; q.n.position = q.p; q.n.rotation.y = q.r
