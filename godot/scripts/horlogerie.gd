class_name Horlogerie extends Salle
## L'horlogerie de luxe : les montres de Montres.M sous verre, un vendeur, un vigile. Le jour on achète ; la nuit (ou l'arme au poing) on casse les vitrines.
## Ici, le décor et la liste des vitrines ; les gestes sont dans Sorties (_horloger), les pages dans PagesMontres.
const NOMS := [["AU TEMPS PERDU", "1a1714"], ["MAISON VAUCLAIR", "14202e"], ["L’HEURE EXACTE", "24301f"], ["HORLOGERIE DU LAC", "3a1c22"]]
var vitrines: Array = []       # {p : où l'on se tient, c : centre du verre, L : [[clé, objet]], verre, cassee}
var _lots: Array = []
var _v := 0

func _init(o0: Dictionary, nuit0 := 0.0, casse := false) -> void:
	nom = "Aurèle & Fils" if o0.get("lieu", "") == "bijouterie" else Magasin.joli(o0.nom); graine = int(o0.id); cle = "h%d" % graine; super._init("s_montre", nuit0, casse)
func _tirer() -> String: _v += 1; return _lots[(_v - 1) % _lots.size()]
func _horlogerie() -> void:
	_lots = Montres.M.keys(); for i in range(_lots.size() - 1, 0, -1): var j := g.randi() % (i + 1); var x = _lots[i]; _lots[i] = _lots[j]; _lots[j] = x
	H = 3.3; var noyer := mat("bois", Color(0.52, 0.35, 0.24), 0.55, 0.38); var clair := mat("", Color(0.78, 0.75, 0.70), 1, 0.9); var or_ := mat("laiton", Color(0.95, 0.80, 0.50), 0.6, 0.25, 1.0); var noir := mat("", Color(0.05, 0.05, 0.06), 1, 0.35)
	_murs(mat("marbre", Color(0.90, 0.88, 0.85), 0.35, 0.12), clair, null, mat("", Color(0.90, 0.89, 0.86), 1, 0.9))
	b(Vector3(0, 0.012, 0.6), Vector3(1.7, 0.02, 7.4), mat("moquette", Color(0.30, 0.36, 0.44), 0.8, 1.0)); for x in [-0.84, 0.84]: b(Vector3(x, 0.014, 0.6), Vector3(0.05, 0.022, 7.4), or_)
	for s in [-1.0, 1.0]:
		b(Vector3(s * (W / 2 - 0.02), 0.06, 0), Vector3(0.05, 0.12, L), noyer); b(Vector3(s * (W / 2 - 0.10), H - 0.12, 0), Vector3(0.20, 0.05, L), noyer); b(Vector3(s * (W / 2 - 0.10), H - 0.085, 0), Vector3(0.12, 0.02, L - 0.2), lum(Color(1.0, 0.86, 0.66), 2.6))
		b(Vector3(s * (W / 2 - 0.03), 0.62, 0), Vector3(0.06, 1.05, L), noyer); b(Vector3(s * (W / 2 - 0.05), 1.16, 0), Vector3(0.10, 0.03, L), or_)
		for i in 2: _affiche(Vector3(s * (W / 2 - 0.02), 2.02, 1.65 - i * 2.7), -s * PI / 2, or_)
		_affiche(Vector3(s * (W / 2 - 0.02), 2.02, -4.2), -s * PI / 2, or_)
		for i in 3: _niche(Vector3(s * W / 2, 0, 3.0 - i * 2.7), -s * PI / 2, noyer, or_)
		for i in 2: _ilot(Vector3(s * 2.0, 0, 2.3 - i * 2.8), -s * PI / 2, noyer, or_)
	# le comptoir et le mur de la maison
	var z := -L / 2 + 2.0; b(Vector3(0, 0.44, z), Vector3(4.6, 0.88, 0.62), noyer, true); b(Vector3(0, 0.10, z + 0.32), Vector3(4.6, 0.03, 0.02), or_); _verriere(Vector3(-0.9, 0.88, z), 2.6, 0.58, 0.0, 5, or_, Vector3(-0.9, 0, z + 1.0)); b(Vector3(1.45, 0.90, z), Vector3(1.7, 0.04, 0.66), mat("marbre_noir", Color(0.9, 0.9, 0.9), 0.7, 0.1)); mur(Vector3(0, 1.3, z), Vector3(4.6, 2.6, 0.6)); _tiroir(Vector3(1.75, 0.92, z - 0.05))
	b(Vector3(0, H / 2, -L / 2 + 0.05), Vector3(W, H, 0.10), noyer); b(Vector3(0, 2.15, -L / 2 + 0.12), Vector3(4.4, 0.95, 0.05), mat("", Color(0.07, 0.08, 0.10), 1, 0.3)); for y in [1.66, 2.64]: b(Vector3(0, y, -L / 2 + 0.15), Vector3(4.4, 0.015, 0.02), lum(Color(1.0, 0.84, 0.60), 3.0))
	texte(Vector3(0, 2.22, -L / 2 + 0.16), 0.0, nom.to_upper(), 0.26 if nom.length() < 16 else 0.21, Color(1.0, 0.88, 0.62)); texte(Vector3(0, 1.88, -L / 2 + 0.16), 0.0, "HORLOGERS DEPUIS 1887", 0.09, Color(0.85, 0.78, 0.66))
	_pendule(Vector3(-3.4, 0, -L / 2 + 0.36), noyer, or_); b(Vector3(3.5, 1.05, -L / 2 + 0.12), Vector3(0.95, 2.1, 0.06), mat("", Color(0.16, 0.12, 0.10), 1, 0.4))
	for q in [[-2.0, 2.3], [2.0, 2.3], [-2.0, -0.5], [2.0, -0.5]]: _suspension(Vector3(q[0], 2.35, q[1]), Color(1.0, 0.90, 0.74), 1.5, Color(0.10, 0.09, 0.08), 4.5)
	lampe(Vector3(0, 2.9, z - 0.3), Color(1.0, 0.88, 0.70), 1.3, 5.5, true); lampe(Vector3(0, 2.9, 4.4), Color(1.0, 0.92, 0.80), 0.9, 6.0)
	pts.comptoir = Vector3(1.4, 0, z + 1.0); pts.reveil = Vector3(1.4, 0, z + 1.2)
	_personne("Business_Male_02", Vector3(1.0, 0, z - 0.75), 0.0, "", "caisse"); _personne("Security_Male_01", Vector3(-1.5, 0, L / 2 - 1.0), PI * 0.9, "", "vigile"); _personne("Business_Female_03", Vector3(-0.75, 0, 2.5), -PI / 2, "", ""); if graine % 2 == 0: _personne("Male_Adult_18", Vector3(0.7, 0, -0.6), PI / 2, "", "")
## une cage de verre posée sur un meuble, n montres dedans ; p : le dessus du meuble, r : vers qui elles regardent
func _verriere(p: Vector3, l: float, pr: float, r: float, n: int, or_: Material, ou: Vector3) -> void:
	var B := Basis(Vector3.UP, r); b(p + Vector3(0, 0.012, 0), Vector3(l, 0.024, pr), mat("moquette", Color(0.10, 0.12, 0.16), 1.0, 1.0), false, r); var hv := 0.24
	for x in [-1.0, 1.0]: for z in [-1.0, 1.0]: b(p + B * Vector3(x * l / 2, hv / 2, z * pr / 2), Vector3(0.014, hv, 0.014), or_, false, r)
	for z in [-1.0, 1.0]: b(p + B * Vector3(0, hv, z * pr / 2), Vector3(l, 0.014, 0.014), or_, false, r); b(p + B * Vector3(0, hv - 0.012, -z * (pr / 2 - 0.012)), Vector3(l - 0.05, 0.006, 0.010), lum(Color(1.0, 0.93, 0.80), 5.0), false, r)
	for x in [-1.0, 1.0]: b(p + B * Vector3(x * l / 2, hv, 0), Vector3(0.014, 0.014, pr), or_, false, r)
	var A := []; for i in n: A.append([B * Vector3((i - (n - 1) / 2.0) * l / (n + 0.25), 0.026, 0.02) + p, r, false])
	_garnir(p + Vector3(0, hv / 2, 0), Vector3(l, hv, pr), r, A, ou); var q := lampe(p + Vector3(0, 0.22, 0), Color(1.0, 0.94, 0.84), 0.5, 0.9); q.light_specular = 1.0
func _garnir(c: Vector3, t: Vector3, r: float, A: Array, ou: Vector3) -> void:
	var V := {"p": ou, "c": c, "L": [], "cassee": false}; var v := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = t; v.mesh = x; v.material_override = Logis.verre(); v.position = c; v.rotation.y = r; v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(v); V.verre = v
	for a in A: var k := _tirer(); var n := Montres.ecrin(k, 1.35) if a[2] else Montres.couchee(k, 1.5); n.position = a[0]; n.rotation.y = a[1]; add_child(n); V.L.append([k, n])
	vitrines.append(V)
func _ilot(p: Vector3, r: float, bois: Material, or_: Material) -> void:
	b(p + Vector3(0, 0.44, 0), Vector3(1.7, 0.88, 0.62), bois, true, r); b(p + Vector3(0, 0.05, 0), Vector3(1.6, 0.10, 0.54), mat("", Color(0.04, 0.04, 0.05), 1, 0.5), false, r); b(p + Vector3(0, 0.87, 0), Vector3(1.73, 0.02, 0.65), or_, false, r); mur(p + Vector3(0, 0.6, 0), Vector3(1.7, 1.2, 0.62), r)
	_verriere(p + Vector3(0, 0.88, 0), 1.66, 0.58, r, 3, or_, p + Basis(Vector3.UP, r) * Vector3(0, 0, 0.95))
## une niche éclairée dans le mur : la montre dans son écrin
func _niche(p: Vector3, r: float, bois: Material, or_: Material) -> void:
	var B := Basis(Vector3.UP, r); var f := func(q: Vector3, t: Vector3, m: Material) -> void: b(p + B * q, t, m, false, r)
	f.call(Vector3(0, 0.52, 0.17), Vector3(1.25, 1.04, 0.34), bois); f.call(Vector3(0, 1.95, 0.17), Vector3(1.25, 0.60, 0.34), bois); for s in [-1.0, 1.0]: f.call(Vector3(s * 0.56, 1.35, 0.17), Vector3(0.13, 0.62, 0.34), bois)
	f.call(Vector3(0, 1.35, 0.02), Vector3(1.0, 0.62, 0.02), mat("", Color(0.13, 0.15, 0.19), 1, 0.7)); f.call(Vector3(0, 1.635, 0.17), Vector3(0.94, 0.012, 0.03), lum(Color(1.0, 0.92, 0.78), 5.0)); f.call(Vector3(0, 1.047, 0.17), Vector3(1.0, 0.014, 0.34), or_); f.call(Vector3(0, 1.655, 0.345), Vector3(1.02, 0.02, 0.012), or_)
	mur(p + B * Vector3(0, 1.1, 0.17), Vector3(1.25, 2.2, 0.34), r); lampe(p + B * Vector3(0, 1.55, 0.30), Color(1.0, 0.92, 0.80), 0.55, 1.2)
	_garnir(p + B * Vector3(0, 1.35, 0.33), Vector3(1.0, 0.60, 0.012), r, [[p + B * Vector3(0, 1.056, 0.17), r, true]], p + B * Vector3(0, 0, 0.9))
## une grande photo encadrée, éclairée d'en haut, avec le nom de la maison
func _affiche(p: Vector3, r: float, or_: Material) -> void:
	var k := _lots[(_v * 7 + 3) % _lots.size()] as String; _v += 1; var B := Basis(Vector3.UP, r); b(p, Vector3(1.10, 1.40, 0.03), mat("", Color(0.045, 0.055, 0.075), 1, 0.35), false, r)
	for q in [[0.0, 0.70, 1.12, 0.018], [0.0, -0.70, 1.12, 0.018], [-0.55, 0.0, 0.018, 1.40], [0.55, 0.0, 0.018, 1.40]]: b(p + B * Vector3(q[0], q[1], 0.018), Vector3(q[2], q[3], 0.02), or_, false, r)
	var m := MeshInstance3D.new(); var u := QuadMesh.new(); u.size = Vector2(0.96, 0.96); m.mesh = u; var a := StandardMaterial3D.new(); a.albedo_texture = Montres.photo(k); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.material_override = a; m.position = p + B * Vector3(0, 0.12, 0.022); m.rotation.y = r; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	texte(p + B * Vector3(0, -0.52, 0.024), r, str(Montres.M[k][0]).to_upper(), 0.095, Color(1.0, 0.90, 0.70))
func _pendule(p: Vector3, bois: Material, or_: Material) -> void:   # la grande pendule, à l'heure du jeu
	b(p + Vector3(0, 0.22, 0), Vector3(0.52, 0.44, 0.34), bois); b(p + Vector3(0, 1.0, 0), Vector3(0.36, 1.12, 0.26), bois); b(p + Vector3(0, 1.80, 0), Vector3(0.52, 0.52, 0.32), bois); b(p + Vector3(0, 2.09, 0), Vector3(0.58, 0.06, 0.38), bois); mur(p + Vector3(0, 1, 0), Vector3(0.54, 2.1, 0.36))
	b(p + Vector3(0, 1.0, 0.132), Vector3(0.22, 0.92, 0.01), mat("", Color(0.03, 0.03, 0.03), 1, 0.1)); cyl(p + Vector3(0, 0.78, 0.145), 0.075, 0.012, or_, Basis(Vector3.RIGHT, PI / 2)); b(p + Vector3(0, 1.10, 0.145), Vector3(0.010, 0.62, 0.006), or_); cyl(p + Vector3(0, 1.80, 0.165), 0.20, 0.014, or_, Basis(Vector3.RIGHT, PI / 2)); cyl(p + Vector3(0, 1.80, 0.172), 0.18, 0.012, mat("", Color(0.93, 0.90, 0.82), 1, 0.4), Basis(Vector3.RIGHT, PI / 2))
	var h: float = float(Campagne.C.ville.get("heure", 10.0)); for q in [[h / 12.0, 0.10, 0.014], [fposmod(h, 1.0), 0.15, 0.010]]: var a: float = -q[0] * TAU; b(p + Vector3(-sin(a) * q[1] / 2, 1.80 + cos(a) * q[1] / 2, 0.182), Vector3(q[2], q[1], 0.004), mat("", Color(0.05, 0.05, 0.06), 1, 0.4)) if absf(sin(a)) < 0.05 else cyl(p + Vector3(-sin(a) * q[1] / 2, 1.80 + cos(a) * q[1] / 2, 0.182), q[2] / 2, q[1], mat("", Color(0.05, 0.05, 0.06), 1, 0.4), Basis(Vector3.BACK, a))
## le verre éclate, les montres partent
func casser(i: int) -> Array:
	var V: Dictionary = vitrines[i]; if V.cassee: return []
	V.cassee = true; V.verre.visible = false; var r := []; for x in V.L: r.append(x[0]); x[1].queue_free()
	V.L = []; var a := GPUParticles3D.new(); a.one_shot = true; a.amount = 60; a.lifetime = 0.8; a.explosiveness = 0.95; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = V.verre.mesh.size / 2; m.direction = Vector3.UP; m.spread = 70; m.initial_velocity_min = 0.8; m.initial_velocity_max = 2.4; m.angular_velocity_min = -500; m.angular_velocity_max = 500; a.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(0.022, 0.016); var k := StandardMaterial3D.new(); k.albedo_color = Color(0.85, 0.93, 0.98, 0.7); k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; k.metallic_specular = 1.0; k.roughness = 0.05; k.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = k; a.draw_pass_1 = q; a.position = V.c; a.rotation.y = V.verre.rotation.y; add_child(a); a.emitting = true; return r
