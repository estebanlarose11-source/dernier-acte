class_name Cage extends Club
## La Fosse : une cave de béton sous le casino, une cage à huit côtés, la foule autour, le bookmaker, le soigneur. Le décor et les gens ; les règles sont dans fosse.gd, les gestes dans arene.gd.
const R := 4.3                 # du centre de la cage à un poteau
const Y0 := 0.95               # hauteur du plancher
const PC := Vector3(0, 0, -3.4)
var c := {}                    # le combat en cours
var ta := -99.0                # secondes depuis le gong (négatif : on parie)
var hommes: Array = []         # les deux combattants
var porteurs: Array = []
var ecrans: Array = []         # étiquettes des panneaux
var goutte: MultiMesh
var taches: MultiMeshInstance3D
var mare: MeshInstance3D
var gicle: GPUParticles3D
var spots: Array = []
var _vuE := 0                  # coups déjà vus
var _nT := 0
var chaud := 0.0               # la foule
var brut: Callable             # appelé à chaque coup (sons)

func _init() -> void: super._init("fosse")
func _boite() -> void:
	W = 24.0; L = 27.0; H = 5.4; pj = PC; env.tonemap_exposure = 1.5; env.ambient_light_energy = 0.75; env.ambient_light_color = Color(0.72, 0.76, 0.86); env.fog_density = 0.010; env.fog_light_color = Color(0.10, 0.10, 0.11); env.background_color = Color(0.01, 0.01, 0.012)
	var be := mat("beton", Color(0.50, 0.50, 0.52), 0.25); var so := mat("beton_sol", Color(0.40, 0.40, 0.42), 0.25, 0.5); var br := mat("brique", Color(0.40, 0.34, 0.32), 0.4); var fer := mat("metal", Color(0.24, 0.24, 0.26), 0.5, 0.55, 0.6); var rou := mat("metal", Color(0.42, 0.24, 0.15), 0.6, 0.8, 0.3); var ro := lum(Color(1.0, 0.10, 0.06), 3.4)
	pts = {"entree": Vector3(0, 0, L / 2 - 2.0), "sortie": Vector3(0, 0, L / 2 - 0.8), "book": Vector3(-7.6, 0, 7.6), "soin": Vector3(8.2, 0, 5.4), "bar": Vector3(7.4, 0, 10.2), "issue": Vector3(-W / 2 + 0.8, 0, -10.4), "vip": Vector3(9, 0, -4), "vestiaire": Vector3(0, 0, 99), "dj": Vector3(0, 0, 99)}
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), so); b(Vector3(0, H + 0.05, 0), Vector3(W, 0.1, L), be)
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: b(Vector3(q[0], H / 2, q[1]), Vector3(q[2], H, q[3]), be if q[2] > 1 else br, true)
	for z in [-9.6, -3.4, 2.8, 9.0]: b(Vector3(0, H - 0.22, z), Vector3(W, 0.44, 0.40), be); for s in [-1.0, 1.0]: b(Vector3(s * 9.3, H / 2, z), Vector3(0.55, H, 0.55), be, true); b(Vector3(s * 9.3, 0.9, z), Vector3(0.57, 0.12, 0.57), mat("", Color(0.78, 0.60, 0.06), 1, 0.7)); b(Vector3(s * 9.3, 0.6, z), Vector3(0.57, 0.12, 0.57), mat("", Color(0.78, 0.60, 0.06), 1, 0.7))
	for q in [[-10.8, 4.9, 0.16], [-10.4, 5.05, 0.09], [10.9, 4.8, 0.20], [10.4, 5.05, 0.08]]: cyl(Vector3(q[0], q[1], 0), q[2], L, rou if q[2] > 0.1 else fer, Basis(Vector3.RIGHT, PI / 2)); for i in 6: cyl(Vector3(q[0], q[1], -11.0 + i * 4.4), q[2] + 0.03, 0.12, fer, Basis(Vector3.RIGHT, PI / 2))
	b(Vector3(0, 4.62, 6.0), Vector3(W, 0.5, 0.7), mat("metal", Color(0.55, 0.56, 0.58), 0.5, 0.4, 0.7))   # la gaine d'air
	# l'escalier par où l'on descend, la porte de secours
	b(Vector3(0, 1.15, L / 2 - 0.13), Vector3(1.5, 2.3, 0.08), fer); b(Vector3(0, 2.55, L / 2 - 0.14), Vector3(1.1, 0.26, 0.05), ro); for i in 3: b(Vector3(0, 0.08 + i * 0.16, L / 2 - 1.5 + i * 0.32), Vector3(2.0, 0.16, 0.34), be)
	b(Vector3(-W / 2 + 0.13, 1.1, -10.4), Vector3(0.06, 2.2, 1.2), mat("", Color(0.10, 0.30, 0.16), 1, 0.5, 0.3)); b(Vector3(-W / 2 + 0.15, 2.5, -10.4), Vector3(0.05, 0.24, 0.8), lum(Color(0.1, 1.0, 0.35), 2.2))
	texte(Vector3(0, 3.95, -L / 2 + 0.14), 0.0, "LA FOSSE", 1.25, Color(1.0, 0.16, 0.10)); texte(Vector3(0, 3.12, -L / 2 + 0.14), 0.0, "UN SEUL RESSORT", 0.36, Color(0.92, 0.90, 0.86))
	_octogone(fer)
	# les gradins : des planches sur des échafaudages, de chaque côté
	var bo := mat("bois", Color(0.55, 0.42, 0.30), 0.6)
	for s in [-1.0, 1.0]:
		for i in 3: b(Vector3(s * (7.3 + i * 0.95), 0.34 + i * 0.40, -3.4), Vector3(0.62, 0.06, 7.6), bo); b(Vector3(s * (7.3 + i * 0.95), 0.17 + i * 0.20, -3.4), Vector3(0.05, 0.34 + i * 0.4, 7.4), fer); for z in [-6.9, -4.6, -2.2, 0.1]: cyl(Vector3(s * (7.05 + i * 0.95), 0.17 + i * 0.20, z), 0.025, 0.34 + i * 0.40, fer)
		mur(Vector3(s * 8.3, 0.7, -3.4), Vector3(2.7, 1.4, 7.6))
	# le bookmaker : un guichet grillagé, l'ardoise lumineuse, les billets
	b(Vector3(-9.0, 0.52, 7.6), Vector3(0.7, 1.04, 3.2), fer, true); b(Vector3(-9.0, 1.06, 7.6), Vector3(0.85, 0.05, 3.3), bo); b(Vector3(-8.75, 1.75, 7.6), Vector3(0.02, 1.3, 3.2), Prison.grillage()); for z in [6.0, 9.2]: b(Vector3(-8.75, 1.7, z), Vector3(0.07, 1.4, 0.07), fer)
	b(Vector3(-8.75, 2.42, 7.6), Vector3(0.09, 0.07, 3.3), fer); mur(Vector3(-10.4, 1.2, 7.6), Vector3(2.6, 2.4, 3.2)); var bi := mat("", Color(0.42, 0.52, 0.40), 1, 0.9); for i in 9: b(Vector3(-9.12 + 0.18 * (i % 2), 1.10 + 0.025 * (i % 3), 6.5 + (i / 2) * 0.24), Vector3(0.09, 0.05 + 0.05 * (i % 3), 0.17), bi)
	b(Vector3(-9.0, 1.20, 8.6), Vector3(0.36, 0.24, 0.30), mat("", Color(0.12, 0.12, 0.13), 1, 0.4)); _panneau(Vector3(-8.62, 3.45, 7.6), PI / 2, 4.2)
	_panneau(Vector3(8.92, 3.45, 2.8), -PI / 2, 4.2)
	# le coin du soigneur : une table, des bandages, un seau
	b(Vector3(9.3, 0.42, 5.4), Vector3(0.9, 0.84, 1.9), mat("", Color(0.30, 0.34, 0.36), 1, 0.5, 0.4), true); b(Vector3(9.3, 0.88, 5.4), Vector3(0.92, 0.08, 1.95), mat("cuir", Color(0.16, 0.30, 0.34), 1.2, 0.6)); for i in 4: cyl(Vector3(9.15 + 0.13 * (i % 2), 0.96, 4.7 + i * 0.12), 0.035, 0.07, mat("", Color(0.86, 0.83, 0.76), 1, 0.95))
	b(Vector3(9.3, 0.935, 5.9), Vector3(0.5, 0.02, 0.5), mat("", Color(0.42, 0.06, 0.05), 1, 0.95)); cyl(Vector3(8.4, 0.17, 6.5), 0.13, 0.34, mat("", Color(0.55, 0.56, 0.58), 1, 0.35, 0.7), Basis.IDENTITY, 0.17); cyl(Vector3(8.4, 0.31, 6.5), 0.145, 0.02, mat("", Color(0.32, 0.03, 0.03), 1, 0.1))
	# la buvette : des fûts, une planche, des glacières
	b(Vector3(8.6, 1.02, 10.2), Vector3(0.8, 0.07, 3.0), bo); for z in [9.1, 10.2, 11.3]: cyl(Vector3(8.6, 0.48, z), 0.30, 0.96, rou); mur(Vector3(8.6, 0.6, 10.2), Vector3(0.8, 1.2, 3.0)); for i in 12: cyl(Vector3(8.45 + 0.14 * (i % 3), 1.18, 9.0 + (i / 3) * 0.5), 0.032, 0.24, mat("", Color(0.12, 0.28, 0.12) if i % 4 else Color(0.4, 0.2, 0.06), 1, 0.08))
	for q in [Vector3(-3.4, 0, 6.4), Vector3(3.2, 0, 6.8)]: cyl(q + Vector3(0, 0.45, 0), 0.30, 0.9, rou); cyl(q + Vector3(0, 0.92, 0), 0.34, 0.04, bo); mur(q + Vector3.UP * 0.5, Vector3(0.6, 1.0, 0.6)); cyl(q + Vector3(0.1, 1.04, 0.05), 0.032, 0.22, mat("", Color(0.12, 0.28, 0.12), 1, 0.08))
	for i in 5: b(Vector3(-10.9 + (i % 2) * 0.75, 0.28 + 0.56 * (i / 2 % 2), 11.8 - (i / 2) * 0.7), Vector3(0.7, 0.55, 0.6), mat("bois", Color(0.6, 0.47, 0.32), 0.7), true)

func _pt(i: int, r := R) -> Vector3: var a := (i + 0.5) * TAU / 8; return PC + Vector3(sin(a) * r, 0, cos(a) * r)
func _octogone(fer: Material) -> void:
	var noir2 := mat("", Color(0.035, 0.035, 0.04), 1, 0.7); var pad := [mat("cuir", Color(0.75, 0.06, 0.05), 1.2, 0.5), mat("cuir", Color(0.05, 0.16, 0.62), 1.2, 0.5), mat("cuir", Color(0.09, 0.09, 0.10), 1.2, 0.5)]
	for q in [[noir2, R + 0.55, Y0 - 0.03], [_toile_(), R, Y0]]:   # l'estrade, puis la toile
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in 8:
			var A0 := _pt(i, q[1]); var B0 := _pt(i + 1, q[1]); for p in [PC, B0, A0]: st.set_normal(Vector3.UP); st.set_uv(Vector2(p.x - PC.x, p.z - PC.z) / (2.0 * R) + Vector2(0.5, 0.5)); st.set_tangent(Plane(1, 0, 0, 1)); st.add_vertex(p + Vector3(0, q[2], 0))
		var so := MeshInstance3D.new(); so.mesh = st.commit(); so.material_override = q[0]; add_child(so)
	for i in 8:
		var a := _pt(i, R + 0.55); var z := _pt(i + 1, R + 0.55); var m := (a + z) / 2; var r := (i + 1) * TAU / 8; var l := a.distance_to(z); b(m + Vector3(0, (Y0 - 0.03) / 2, 0), Vector3(l, Y0 - 0.03, 0.05), noir2, false, r); b(m + Vector3(0, Y0 - 0.10, 0) + (m - PC).normalized() * 0.03, Vector3(l, 0.03, 0.02), lum(Color(1.0, 0.12, 0.07), 2.6), false, r)
		var a2 := _pt(i); var z2 := _pt(i + 1); var m2 := (a2 + z2) / 2; var l2 := a2.distance_to(z2); b(m2 + Vector3(0, Y0 + 1.0, 0), Vector3(l2, 1.75, 0.012), Prison.grillage(), false, r); var pd: Material = pad[0] if i in [1, 2] else (pad[1] if i in [5, 6] else pad[2])
		b(m2 + Vector3(0, Y0 + 1.92, 0), Vector3(l2, 0.13, 0.13), pd, false, r); b(m2 + Vector3(0, Y0 + 0.10, 0), Vector3(l2, 0.12, 0.10), pd, false, r); cyl(a2 + Vector3(0, Y0 + 1.0, 0), 0.095, 2.0, pad[0] if i in [2, 3] else (pad[1] if i in [5, 6, 7] and i != 5 else pad[2])); cyl(a2 + Vector3(0, Y0 + 2.03, 0), 0.10, 0.06, fer)
		mur(m2 + Vector3(0, 1.5, 0) + (m2 - PC).normalized() * 0.3, Vector3(l2 + 0.4, 3.0, 0.7), r)
	texte(PC + Vector3(0, 0.44, (R + 0.55) * cos(PI / 8) + 0.04), 0.0, "LA FOSSE", 0.62, Color(0.95, 0.12, 0.08))
	# la porte de la cage, côté nord, et ses marches
	var n := PC + Vector3(0, 0, -(R + 0.55) * cos(PI / 8)); for i in 3: b(n + Vector3(0, 0.15 + i * 0.28, -0.75 + i * 0.28), Vector3(1.4, 0.28, 0.30), fer)
	mur(n + Vector3(0, 0.5, -0.5), Vector3(1.4, 1.0, 1.1)); for s in [-1.0, 1.0]: b(PC + Vector3(s * 0.62, Y0 + 1.0, -R * cos(PI / 8) - 0.02), Vector3(0.06, 1.8, 0.06), fer)
	# le pont de lumière au-dessus
	for s in [-1.0, 1.0]: _pont(PC.z + s * 2.6, H - 0.75, 8.4); b(Vector3(s * 4.0, H - 0.75, PC.z), Vector3(0.2, 0.2, 5.4), chrome)
	for q in [Vector3(-2.6, 0, -1.6), Vector3(2.6, 0, -1.6), Vector3(-2.6, 0, 1.6), Vector3(2.6, 0, 1.6), Vector3(0, 0, 0)]: cyl(PC + q + Vector3(0, H - 1.0, 0), 0.34, 0.26, noir, Basis.IDENTITY, 0.12); cyl(PC + q + Vector3(0, H - 1.14, 0), 0.30, 0.02, lum(Color(1.0, 0.96, 0.88), 6.0))
## la toile : claire, usée, avec le nom au milieu et de vieilles taches brunes qui ne partent plus
static var _t0: StandardMaterial3D
static func _toile_() -> StandardMaterial3D:
	if _t0: return _t0
	var N := 512; var im := Image.create(N, N, true, Image.FORMAT_RGB8); var ge := RandomNumberGenerator.new(); ge.seed = 9; var br := FastNoiseLite.new(); br.seed = 4; br.frequency = 0.012; br.fractal_octaves = 5; var ta := []
	for i in 34: var r: float = pow(ge.randf(), 2.2) * 44.0 + 4.0; ta.append([Vector2(ge.randf_range(0.18, 0.82), ge.randf_range(0.18, 0.82)) * N, r, ge.randf_range(0.35, 0.85)])
	for y in N: for x in N:
		var u := Vector2(x, y); var d := (u - Vector2(N, N) / 2).length() / (N / 2.0); var co := Color(0.47, 0.455, 0.425) * (0.90 + 0.16 * br.get_noise_2d(x, y)); var bruit := br.get_noise_2d(x * 3.0 + 900, y * 3.0)
		if absf(d - 0.36) < 0.008 or d < 0.355 and d > 0.30 and absf(bruit) < 0.5 and false: co = Color(0.5, 0.06, 0.05)
		if absf(d - 0.88) < 0.006: co = co.lerp(Color(0.12, 0.12, 0.13), 0.8)
		var k := 0.0; for q in ta: var e: float = u.distance_to(q[0]) / q[1] + bruit * 0.9; if e < 1.0: k = maxf(k, q[2] * smoothstep(1.0, 0.72, e) * (0.72 + 0.28 * smoothstep(0.3, 0.95, e)))
		co = co.lerp(Color(0.20, 0.045, 0.030), k * 0.88); im.set_pixel(x, y, Color(co.r, co.g, co.b))
	im.generate_mipmaps(); var m := StandardMaterial3D.new(); m.albedo_texture = ImageTexture.create_from_image(im); m.roughness = 0.82; _t0 = m; return m
## une éclaboussure : une goutte, des bras, des petites autour. Quatre dessins dans la même image
static var _e0: Texture2D
static func eclat() -> Texture2D:
	if _e0: return _e0
	var N := 256; var im := Image.create(N, N, true, Image.FORMAT_RGBA8); im.fill(Color(0.5, 0.5, 0.5, 0)); var ge := RandomNumberGenerator.new(); ge.seed = 21; var B := []
	for k in 4:
		var c0 := Vector2(64 + 128 * (k % 2), 64 + 128 * (k / 2)); B.append([c0, 15.0 + k * 3.0])
		for i in 9: var an := ge.randf() * TAU; var l := ge.randf_range(14, 50); for j in 5: B.append([c0 + Vector2(cos(an), sin(an)) * l * (j + 1) / 5.0, lerpf(8.0, 2.0, j / 4.0) * ge.randf_range(0.6, 1.1)])
		for i in 14: B.append([c0 + Vector2.from_angle(ge.randf() * TAU) * ge.randf_range(24, 58), ge.randf_range(0.8, 3.2)])
	for q in B: for y in range(int(q[0].y - q[1]) - 1, int(q[0].y + q[1]) + 2): for x in range(int(q[0].x - q[1]) - 1, int(q[0].x + q[1]) + 2):
		if x < 0 or y < 0 or x >= N or y >= N: continue
		var a := clampf(q[1] + 0.5 - Vector2(x, y).distance_to(q[0]), 0, 1); if a > im.get_pixel(x, y).a: im.set_pixel(x, y, Color(1, 1, 1, a))
	im.generate_mipmaps(); _e0 = ImageTexture.create_from_image(im); return _e0
static func _rouge(tex: Texture2D) -> ShaderMaterial:
	var s := Shader.new(); s.code = "shader_type spatial; render_mode blend_mix, depth_draw_never, shadows_disabled; uniform sampler2D tex; varying vec4 d; void vertex(){ d = INSTANCE_CUSTOM; } void fragment(){ vec2 u = UV * 0.5 + d.xy; float a = texture(tex, u).a; ALBEDO = mix(vec3(0.105, 0.002, 0.002), vec3(0.040, 0.004, 0.003), d.z); ROUGHNESS = mix(0.12, 0.6, d.z); SPECULAR = 0.6; ALPHA = a * d.w; }"
	var m := ShaderMaterial.new(); m.shader = s; m.set_shader_parameter("tex", tex); return m
func _panneau(p: Vector3, r: float, l: float) -> void:   # les cotes en lettres de lumière
	var B := Basis(Vector3.UP, r); b(p, Vector3(l, 1.7, 0.10), mat("", Color(0.02, 0.02, 0.024), 1, 0.3), false, r); for y in [-0.86, 0.86]: b(p + Vector3(0, y, 0), Vector3(l + 0.06, 0.05, 0.13), chrome, false, r)
	for q in [["ROUGE", Vector2(-l / 2 + 0.16, 0.36), Color(1.0, 0.22, 0.14), 0, 0.27], ["BLEU", Vector2(-l / 2 + 0.16, -0.06), Color(0.35, 0.62, 1.0), 0, 0.27], ["", Vector2(l / 2 - 0.16, 0.36), Color(1.0, 0.80, 0.30), 2, 0.34], ["", Vector2(l / 2 - 0.16, -0.06), Color(1.0, 0.80, 0.30), 2, 0.34], ["", Vector2(0, -0.54), Color(0.92, 0.90, 0.84), 1, 0.27]]:
		var t0 := Label3D.new(); t0.text = q[0]; t0.font = Hud.T2; t0.font_size = 96; t0.pixel_size = q[4] / 96.0; t0.modulate = q[2] * 1.5; t0.outline_size = 0; t0.horizontal_alignment = q[3]; t0.position = p + B * Vector3(q[1].x, q[1].y, 0.07); t0.rotation.y = r; t0.shaded = false; add_child(t0); ecrans.append(t0)

func _lumieres() -> void:
	for q in [Vector3(-2.6, 0, -1.6), Vector3(2.6, 0, -1.6), Vector3(-2.6, 0, 1.6), Vector3(2.6, 0, 1.6)]:
		var l := SpotLight3D.new(); l.light_color = Color(1.0, 0.96, 0.88); l.light_energy = 11.0; l.spot_range = 7.5; l.spot_angle = 46; l.spot_angle_attenuation = 0.7; l.position = PC + q + Vector3(0, H - 1.16, 0); l.rotation.x = -PI / 2; l.shadow_enabled = q.x * q.z > 0 and Reglages.v.q > 0; add_child(l); spots.append(l)
	for q in [Vector3(-6.6, 0, -8.6), Vector3(6.6, 0, -8.6), Vector3(-6.4, 0, 2.2), Vector3(6.4, 0, 2.2)]: lampe(q + Vector3(0, 3.6, 0), Color(1.0, 0.34, 0.22), 2.6, 8.5).light_specular = 0.1
	for q in [[pts.book + Vector3(-0.5, 2.8, 0), Color(1.0, 0.82, 0.56), 3.4], [pts.soin + Vector3(0.2, 2.7, 0), Color(0.82, 0.95, 1.0), 3.0], [pts.bar + Vector3(0.3, 2.7, 0), Color(1.0, 0.76, 0.48), 2.8], [Vector3(0, 3.4, 10.2), Color(1.0, 0.80, 0.60), 3.0], [Vector3(0, 3.2, 4.2), Color(1.0, 0.86, 0.72), 2.6]]: lampe(q[0], q[1], q[2], 8.0).light_specular = 0.15; b(q[0] + Vector3(0, 0.25, 0), Vector3(0.1, 0.05, 1.2), lum(q[1], 3.0)); 

# ───── les gens
func _ready() -> void:
	Danse.preparer(self)
	for s in [-1.0, 1.0]: for i in 3: for k in ([-6.2, -4.7, -3.0, -1.4, -0.2] if Reglages.v.q > 0 else [-5.6, -3.0, -0.8]): if g.randf() < 0.80: _spectateur(Vector3(s * (7.3 + i * 0.95), 0.37 + i * 0.40, k + g.randf_range(-0.25, 0.25)))
	for k in (16 if Reglages.v.q > 0 else 7): var a := -1.35 + 2.7 * k / (15.0 if Reglages.v.q > 0 else 6.0); if absf(a) > 0.16: _spectateur(PC + Vector3(sin(a), 0, cos(a)) * (5.75 + 0.5 * (k % 2)))
	_personne("Business_Male_02", Vector3(-10.1, 0, 7.6), PI / 2, "book", ""); _personne("Business_Male_03", Vector3(-7.0, 0, 9.9), PI / 2 + 0.5, "videur", ""); _personne("Business_Male_06", Vector3(1.8, 0, L / 2 - 1.1), PI, "videur", ""); _personne("Male_Adult_05", Vector3(9.0, 0, 6.8), -PI / 2 - 0.4, "soin", ""); _personne("Male_Adult_04", Vector3(9.6, 0, 10.2), -PI / 2, "barman", "")
	for q in [[Vector3(-3.0, 0, 7.1), 2.8], [Vector3(-4.1, 0, 6.2), 1.4], [Vector3(3.9, 0, 6.5), -1.2]]: _personne(_mod(), q[0], q[1], "table", "verre")
	# le sang
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var pl := PlaneMesh.new(); pl.size = Vector2.ONE; mm.mesh = pl; mm.instance_count = 170; mm.visible_instance_count = 0; goutte = mm; taches = MultiMeshInstance3D.new(); taches.multimesh = mm; taches.material_override = _rouge(eclat()); taches.custom_aabb = AABB(PC - Vector3(6, 1, 6), Vector3(12, 4, 12)); add_child(taches)
	var me := MultiMesh.new(); me.transform_format = MultiMesh.TRANSFORM_3D; me.use_custom_data = true; me.mesh = pl; me.instance_count = 1; me.set_instance_transform(0, Transform3D.IDENTITY); me.set_instance_custom_data(0, Color(0, 0, 0.15, 0.96)); var mi := MultiMeshInstance3D.new(); mi.multimesh = me; mi.material_override = _rouge(_mare()); mare = MeshInstance3D.new(); mare.add_child(mi); add_child(mare); mare.visible = false
	gicle = GPUParticles3D.new(); gicle.one_shot = true; gicle.emitting = false; gicle.amount = 26; gicle.lifetime = 0.7; gicle.explosiveness = 1.0; var pm := ParticleProcessMaterial.new(); pm.direction = Vector3(0, 0.35, 1); pm.spread = 28; pm.initial_velocity_min = 1.2; pm.initial_velocity_max = 3.8; pm.gravity = Vector3(0, -9.8, 0); pm.scale_min = 0.4; pm.scale_max = 1.4; gicle.process_material = pm; var sp := SphereMesh.new(); sp.radius = 0.011; sp.height = 0.030; sp.radial_segments = 6; sp.rings = 3; sp.material = mat("", Color(0.36, 0.01, 0.01), 1, 0.15); gicle.draw_pass_1 = sp; add_child(gicle)
static func _mare() -> Texture2D:   # une flaque au bord irrégulier, dans le premier quart de l'image
	var im := Image.create(256, 256, true, Image.FORMAT_RGBA8); im.fill(Color(1, 1, 1, 0)); var br := FastNoiseLite.new(); br.frequency = 0.7
	for y in 128: for x in 128: var u := Vector2(x - 64, y - 64); var r := 46.0 + 14.0 * br.get_noise_2d(cos(u.angle()) * 2, sin(u.angle()) * 2); im.set_pixel(x, y, Color(1, 1, 1, clampf((r - u.length()) / 2.0, 0, 1)))
	im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func _spectateur(p: Vector3) -> void: var d := PC - p; _personne(_mod(), p, atan2(d.x, d.z), "public", ""); foule[-1].y = p.y

## un nouveau combat : les deux hommes entrent
func lutter(c0: Dictionary) -> void:
	c = c0; for h in hommes: h.queue_free()
	hommes.clear(); for z in porteurs: z.queue_free()
	porteurs.clear(); _vuE = 0; mare.visible = false
	var Z: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones.json"))
	for i in 2: var q := Perso.new(c.L[i].mod); add_child(q); q.equiper(null); hommes.append(q); _couleurs(q, c.L[i].mod, Color("8a1a12") if i == 0 else Color("1a357e"), Z)
	# les traces des combats d'avant restent sur la toile
	var ge := RandomNumberGenerator.new(); ge.seed = c.n; _nT = 0; for i in 46: var r := sqrt(ge.randf()) * R * 0.80; var a := ge.randf() * TAU; _tache(Vector3(sin(a) * r, 0, cos(a) * r), ge.randf_range(0.18, 0.75), 0.55 + 0.4 * ge.randf(), ge)
	for i in 2: ecrans[i].text = c.L[i].n; ecrans[5 + i].text = c.L[i].n; for k in [2, 7]: ecrans[k + i].text = "%.2f" % c.cotes[i]
func _couleurs(n: Node3D, mod: String, co: Color, Z: Dictionary) -> void:   # chacun la couleur de son coin
	if not Z.has(mod): return
	var x0 := co.srgb_to_linear()
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null: continue
		for q in m.mesh.get_surface_count():
			var a := m.get_active_material(q) as BaseMaterial3D; if a == null: continue
			var x := ShaderMaterial.new(); x.shader = load("res://assets/teinte.gdshader"); x.set_shader_parameter("tex", a.albedo_texture); x.set_shader_parameter("nor", a.normal_texture); x.set_shader_parameter("zones", load("res://assets/persos/zones/%s.png" % mod)); x.set_shader_parameter("coupe", 0.5 if a.transparency else 0.0)
			for z in ["haut", "bas"]: var k0: Array = Z[mod][z]; x.set_shader_parameter("m_" + z, Vector3(k0[0], k0[1], k0[2])); var f := 1.0 if z == "haut" else 0.35; x.set_shader_parameter(z, Vector4(x0.r * f, x0.g * f, x0.b * f, 1.0))
			m.set_surface_override_material(q, x)
func _tache(p: Vector3, tt: float, vieux: float, ge: RandomNumberGenerator) -> void:
	if _nT >= goutte.instance_count or Vector2(p.x, p.z).length() > R * 0.90: return
	goutte.set_instance_transform(_nT, Transform3D(Basis(Vector3.UP, ge.randf() * TAU).scaled(Vector3(tt, 1, tt)), PC + Vector3(p.x, Y0 + 0.004 + _nT * 0.00004, p.z))); var k := ge.randi() % 4; goutte.set_instance_custom_data(_nT, Color(0.5 * (k % 2), 0.5 * (k / 2), vieux, 0.92 - 0.35 * vieux)); _nT += 1; goutte.visible_instance_count = _nT
func pv(i: int) -> float: return 100.0 if ta < 0 or c.is_empty() else float(Fosse.etat(c, ta).q[i].pv)
## la scène à l'instant ta
func montrer(dt: float) -> void:
	if c.is_empty(): return
	var E := Fosse.etat(c, maxf(ta, 0.0)); var ge := RandomNumberGenerator.new()
	var neuf := 0; for e in c.E: if e[0] <= ta: neuf += 1
	while _vuE < neuf:   # un coup vient de porter
		var e: Array = c.E[_vuE]; _vuE += 1; var v: Dictionary = E.q[1 - e[1]]; var frais: bool = ta - e[0] < 0.25; ge.seed = hash([c.n, _vuE])
		if not e[5] and e[2] > 0: var de: Vector2 = -Vector2(sin(v.yaw), cos(v.yaw)); for i in (3 if e[2] > 1 else 2): var z: Vector2 = v.p + de.rotated(ge.randf_range(-0.9, 0.9)) * ge.randf_range(0.1, 1.2); _tache(Vector3(z.x, 0, z.y), ge.randf_range(0.14, 0.50), 0.0, ge)
		if frais:
			chaud = minf(1.0, chaud + (0.12 if e[5] else 0.30 + 0.5 * float(e[6]))); if not e[5] and e[2] > 0: gicle.position = PC + Vector3(v.p.x, Y0 + 1.55, v.p.y); gicle.rotation.y = v.yaw + PI + (0.7 if e[3] == 0 else -0.7); gicle.restart()
			if brut.is_valid(): brut.call(PC + Vector3(v.p.x, Y0 + 1.4, v.p.y), e)
	var ap: float = ta - c.fin
	for i in 2:
		var h: Perso = hommes[i]; var q: Dictionary = E.q[i]; var p := PC + Vector3(q.p.x, Y0, q.p.y); var an := "boxe"; var mv := 0.7 if ta > 0 and ta < c.fin and E.sol < 0 else 0.0; var yaw: float = q.yaw
		if ta < 0: an = "boxe" if ta > -8.0 or fposmod(t * 0.13 + i * 0.5, 1.0) < 0.55 else "idle"
		if E.sol == i: an = "lie"
		elif ap > 1.4: an = "idle"; yaw = lerp_angle(yaw, 0.0, smoothstep(1.4, 2.4, ap)); 
		if E.sol == i and ap > 6.0: p = _sortie(p, ap - 6.0)   # on le traîne dehors
		h.vivre(Coups.pose(q.k, {"x": p.x, "y": p.y, "z": p.z, "yaw": yaw, "an": an, "mv": mv}), dt, false)
		if ap > 1.6 and E.sol != i: for s in [["L", 1.0], ["R", -1.0]]: h.bras(s[0], Vector3(s[1] * (0.34 + 0.05 * sin(t * 7.0)), 1.92 + 0.06 * sin(t * 7.0), 0.10), Vector3(s[1], -0.4, 0))
	if ap > 0: var q: Dictionary = E.q[1 - c.g]; mare.visible = true; var r := 1.75 * smoothstep(0.2, 9.0, ap) + 0.05; var de := -Vector2(sin(q.yaw), cos(q.yaw)) * 1.45; mare.transform = Transform3D(Basis.from_scale(Vector3(r, 1, r)), PC + Vector3(q.p.x + de.x, Y0 + 0.013, q.p.y + de.y))
	_porter(E, ap, dt); _affiche(ap)
func _sortie(p: Vector3, x: float) -> Vector3:
	var a := PC + Vector3(0, Y0, -R * 0.80); var z := PC + Vector3(0, 0.0, -R - 2.2); var l := p.distance_to(a) / 1.1; return p.lerp(a, clampf(x / l, 0, 1)) if x < l else a.lerp(z, clampf((x - l) / 2.6, 0, 1))
func _porter(E: Dictionary, ap: float, dt: float) -> void:
	if ap < 3.0: return
	if porteurs.is_empty(): for i in 2: var q := Perso.new(["Male_Adult_02", "Male_Adult_01"][i]); add_child(q); q.equiper(null); porteurs.append(q)
	var v: Dictionary = E.q[1 - c.g]; var pv0 := PC + Vector3(v.p.x, Y0, v.p.y); var b0 := _sortie(pv0, maxf(0.0, ap - 6.0)); var avant := PC + Vector3(0, Y0, -R * 0.80)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; var de := Vector3(sin(v.yaw), 0, cos(v.yaw)); var place := b0 - de * (0.9 if i == 0 else -0.1) + Vector3(de.z, 0, -de.x) * 0.55 * s; var p := (avant + Vector3(s * 0.4, 0, 0)).lerp(place, smoothstep(3.0, 5.6, ap)); var d := pv0 - p if ap < 6.0 else avant - pv0; var bouge: bool = ap < 5.6 or ap > 6.0 and b0.y > 0.05
		porteurs[i].vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": atan2(d.x, d.z), "an": "idle" if bouge else "crouch", "mv": 1.1 if bouge else 0.0}, dt, false)
func _affiche(ap: float) -> void:
	var s := "FAITES VOS JEUX   %d" % ceili(-ta) if ta < 0 else ("%d %%   ·   %d %%" % [roundi(pv(0)), roundi(pv(1))] if ap < 0 else "VAINQUEUR : %s" % ["ROUGE", "BLEU"][c.g]); for k in [4, 9]: ecrans[k].text = s
func _process(dt: float) -> void:
	t += dt; temps += dt * bpm / 60.0; chaud = maxf(0.0, chaud - dt * 0.42); montrer(dt)
	for l in spots: l.light_energy = 11.0 * (1.0 if ta > -4.0 else 0.72)
	for e in foule: _vivre(e, dt)
func _vivre(e: Dictionary, dt: float) -> void:
	if e.role != "public" or fuite: super._vivre(e, dt); return
	var q: Perso = e.n; e.t -= dt; var fort: bool = chaud > 0.30 or not c.is_empty() and ta > c.fin and ta < c.fin + 7.0
	var veut := "cheer_01" if fort and e.dec == 0.0 or fort and e.t < 1.0 else ("nuit_poings" if ta > 0 and e.dec > 0 else ("gestic_talk_angry_01" if ta > 0 else "idle_neutral_01"))
	if e.get("fait", "") != veut and e.t <= 0: e.fait = veut; e.t = g.randf_range(0.8, 2.4); q.jouer(veut); q.ap.seek(g.randf() * 1.5, true)
	e.p.y = e.y
