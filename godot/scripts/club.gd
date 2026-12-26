class_name Club extends Piece
## Une boîte de nuit (neon, velvet) ou une soirée techno : salle, piste, bar, carré VIP, cabine, foule, lumières qui suivent la musique.
var genre := "neon"
var tech := false
var W := 22.0
var L := 26.0
var pts := {}
var foule: Array = []
var dalles: Array = []
var rayons: Array = []
var piste: OmniLight3D
var t := 0.0
var bpm := 122.0
const COUL := {"neon": [Color(1.0, 0.12, 0.62), Color(0.10, 0.75, 1.0)], "velvet": [Color(0.85, 0.10, 0.20), Color(1.0, 0.62, 0.22)], "techno": [Color(0.35, 1.0, 0.45), Color(0.65, 0.35, 1.0)]}
const GENS := ["Female_Adult_01", "Male_Adult_05", "Female_Adult_04", "Male_Adult_13", "Female_Adult_08", "Sports_Male_02", "Female_Adult_11", "Male_Adult_01", "Female_Adult_15", "Male_Adult_18", "Business_Female_03", "Male_Adult_04", "Female_Adult_09", "Business_Male_02", "Female_Adult_13", "Male_Adult_10"]
func _init(g0: String, n := 18) -> void:
	super._init(); Maison.charger(); genre = g0; tech = g0 == "techno"; bpm = 138.0 if tech else 122.0; o = Vector3(0, -600, 0); position = o; g.seed = hash(g0); env.ambient_light_energy = 1.1 if g0 != "techno" else 0.9; env.ambient_light_color = COUL[genre][0].lerp(Color(0.55, 0.5, 0.7), 0.6); env.fog_enabled = true; env.fog_density = 0.012; env.fog_light_color = COUL[genre][1] * 0.12; env.glow_intensity = 0.7
	if tech: W = 26.0; L = 34.0
	var h := 7.0 if tech else 4.2; var mm := mat("beton", Color(0.42, 0.42, 0.46), 0.25) if tech else (mat("brique", Color(0.32, 0.28, 0.32), 0.4) if genre == "neon" else mat("boiserie", Color(0.34, 0.16, 0.16), 0.4, 0.4)); var noir := mat("", Color(0.035, 0.035, 0.04), 1, 0.35); var lat := mat("laiton", Color(0.9, 0.75, 0.5), 0.6, 0.25, 1.0)
	b(Vector3(0, -0.05, 0), Vector3(W, 0.1, L), mat("beton_sol", Color(0.62, 0.62, 0.66), 0.3, 0.35) if tech else mat("beton_sol", Color(0.34, 0.32, 0.38), 0.3, 0.14)); b(Vector3(0, h + 0.05, 0), Vector3(W, 0.1, L), noir)
	for q in [[0, -L / 2, W, 0.2], [0, L / 2, W, 0.2], [-W / 2, 0, 0.2, L], [W / 2, 0, 0.2, L]]: b(Vector3(q[0], h / 2, q[1]), Vector3(q[2], h, q[3]), mm, true)
	pts = {"entree": Vector3(0, 0, L / 2 - 1.6), "sortie": Vector3(0, 0, L / 2 - 0.6), "bar": Vector3(-W / 2 + 2.4, 0, 2.0), "vip": Vector3(W / 2 - 3.2, 0, -3.5), "dj": Vector3(0, 1.0, -L / 2 + 2.0)}
	b(Vector3(0, 1.1, L / 2 - 0.13), Vector3(1.8, 2.2, 0.06), mat("", Color(0.12, 0.12, 0.13), 1, 0.4, 0.5)); b(Vector3(0, 2.45, L / 2 - 0.15), Vector3(0.8, 0.24, 0.05), lum(Color(0.1, 1.0, 0.35), 2.0))
	# la cabine et le mur de son
	b(Vector3(0, 0.45, -L / 2 + 2.0), Vector3(6.0 if tech else 4.0, 0.9, 3.2), noir, true); b(Vector3(0, 1.45, -L / 2 + 3.2), Vector3(3.0, 1.0, 0.7), noir, true); for i in 3: b(Vector3(-0.8 + i * 0.8, 1.98, -L / 2 + 3.2), Vector3(0.5, 0.06, 0.4), mat("", Color(0.2, 0.2, 0.22), 1, 0.3, 0.6)); cyl(Vector3(-0.8 + i * 0.8, 2.02, -L / 2 + 3.2), 0.14, 0.02, lum(COUL[genre][i % 2], 2.5))
	for s in [-1.0, 1.0]: for i in (4 if tech else 2): for k in (2 if tech else 1): var c := Vector3(s * (4.2 + k * 1.3 if tech else 3.0), 0.62 + i * 1.22, -L / 2 + 1.1); b(c, Vector3(1.2, 1.2, 1.0), noir, i < 2); cyl(c + Vector3(0, -0.15, 0.51), 0.40, 0.04, mat("", Color(0.09, 0.09, 0.1), 1, 0.6), Basis(Vector3.RIGHT, PI / 2)); cyl(c + Vector3(0, 0.40, 0.51), 0.12, 0.04, mat("", Color(0.4, 0.4, 0.42), 1, 0.3, 0.8), Basis(Vector3.RIGHT, PI / 2))
	# le bar
	if true:
		var x := -W / 2 + 1.7; var bo := mat("bois", Color(0.32, 0.22, 0.16), 0.6) if not tech else mat("wooden" if false else "bois", Color(0.6, 0.52, 0.4), 0.6); b(Vector3(x, 0.55, 2.0), Vector3(0.7, 1.1, 8.0), bo, true); b(Vector3(x, 1.12, 2.0), Vector3(0.86, 0.05, 8.2), lat if not tech else noir); b(Vector3(x + 0.36, 0.2, 2.0), Vector3(0.02, 0.05, 7.9), lum(COUL[genre][0], 3.0)); mur(Vector3(-W / 2 + 0.7, 1, 2.0), Vector3(1.2, 2, 8.2))
		for y in 3: b(Vector3(-W / 2 + 0.28, 1.3 + y * 0.55, 2.0), Vector3(0.3, 0.04, 7.0), lum(COUL[genre][1] * 0.8, 1.2)); for k in 22: cyl(Vector3(-W / 2 + 0.28, 1.45 + y * 0.55, -1.3 + k * 0.31), 0.04, 0.26, mat("", [Color(0.4, 0.15, 0.05), Color(0.1, 0.35, 0.2), Color(0.75, 0.72, 0.6), Color(0.15, 0.2, 0.5)][(k * 3 + y) % 4], 1, 0.08), Basis.IDENTITY, 0.02)
		for k in 6: cyl(Vector3(x + 0.95, 0.72, -1.2 + k * 1.3), 0.19, 0.08, mat("cuir", Color(0.3, 0.08, 0.1), 1.0)); cyl(Vector3(x + 0.95, 0.36, -1.2 + k * 1.3), 0.03, 0.7, lat); cyl(Vector3(x + 0.95, 0.02, -1.2 + k * 1.3), 0.2, 0.03, lat)
	# le carré VIP, un peu plus haut, derrière un cordon
	b(Vector3(W / 2 - 2.6, 0.08, -4.0), Vector3(5.0, 0.16, 8.0), mat("tapis", Color(0.7, 0.35, 0.35), 0.4) if not tech else noir)
	for i in 3: pose("sofa_03" if not tech else "wooden_crate_01", Vector3(W / 2 - 0.9, 0.16, -6.6 + i * 2.7), -PI / 2, 0.8 if not tech else 1.6); pose("modern_coffee_table_01", Vector3(W / 2 - 2.3, 0.16, -6.6 + i * 2.7), 0, 0.9, false); cyl(Vector3(W / 2 - 2.3, 0.68, -6.6 + i * 2.7), 0.06, 0.28, lum(COUL[genre][1], 1.2), Basis.IDENTITY, 0.03)
	for i in 5: cyl(Vector3(W / 2 - 5.0, 0.5, -7.6 + i * 1.6), 0.03, 1.0, lat); cyl(Vector3(W / 2 - 5.0, 1.02, -7.6 + i * 1.6), 0.06, 0.06, lat); if i < 3: b(Vector3(W / 2 - 5.0, 0.86, -6.8 + i * 1.6), Vector3(0.05, 0.05, 1.5), mat("", Color(0.45, 0.03, 0.06), 1, 0.9))
	texte(Vector3(W / 2 - 0.12, 2.8, -4.0), -PI / 2, "VIP", 0.7, COUL[genre][1]); lampe(Vector3(W / 2 - 2.5, 2.8, -4.0), COUL[genre][1], 1.6, 6.0); lampe(Vector3(-W / 2 + 2.2, 2.7, 2.0), COUL[genre][0].lerp(Color.WHITE, 0.4), 1.8, 7.0); lampe(Vector3(0, 2.8, L / 2 - 2.5), Color(1, 0.7, 0.5), 0.9, 5.0)
	if tech: for q in [[1, 1.6, 7.0], [1, 1.6, 13.4], [-1, 1.6, 12.0]]: pose("conteneur%d" % (int(q[2]) % 4), Vector3(q[0] * (W / 2 - q[1]), 0, q[2]))
	for i in 4: b(Vector3(0, h - 0.5, -8.0 + i * 4.5), Vector3(W * 0.8, 0.09, 0.09), mat("", Color(0.3, 0.3, 0.32), 1, 0.4, 0.8))
	# la piste : des dalles qui s'allument, des projecteurs qui balaient
	for i in 6: for k in 6: var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.16, 0.04, 1.16); m.mesh = bm; var a := StandardMaterial3D.new(); a.albedo_color = Color(0.02, 0.02, 0.025); a.roughness = 0.15; a.emission_enabled = true; a.emission = COUL[genre][(i + k) % 2]; m.material_override = a; m.position = Vector3(-3.0 + i * 1.2, 0.02, -4.5 + k * 1.2); if not tech: add_child(m); dalles.append(a)
	for i in (6 if Reglages.v.q > 0 else 3): var l := SpotLight3D.new(); l.light_color = COUL[genre][i % 2]; l.light_energy = 14.0; l.spot_range = 14; l.spot_angle = 16; l.position = Vector3(-6 + i * 2.4, h - 0.4, -4.0 + (i % 3) * 3.0); l.light_volumetric_fog_energy = 2.0; add_child(l); rayons.append(l); var fa := MeshInstance3D.new(); var co := CylinderMesh.new(); co.top_radius = 0.05; co.bottom_radius = 1.6; co.height = h; co.cap_top = false; co.cap_bottom = false; fa.mesh = co; var af := ShaderMaterial.new(); af.shader = _faisceau(); fa.material_override = af; fa.rotation.x = PI / 2; fa.position.z = -h / 2; l.add_child(fa)
	if not tech:   # la boule à facettes
		var bo := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 0.38; sp.height = 0.76; sp.radial_segments = 24; sp.rings = 12; bo.mesh = sp; var am := StandardMaterial3D.new(); am.metallic = 1.0; am.roughness = 0.08; am.albedo_color = Color(0.9, 0.9, 0.95); bo.material_override = am; bo.position = Vector3(0, h - 0.8, -1.5); add_child(bo)
	# néons au mur et lampes de couleur : on voit la salle, les visages, le chemin
	for q in [-1.0, 1.0]:
		var c0: Color = COUL[genre][0 if q < 0 else 1]; b(Vector3(q * (W / 2 - 0.12), h - 0.55, 0), Vector3(0.05, 0.07, L - 0.6), lum(c0, 3.2)); if tech or q > 0: b(Vector3(q * (W / 2 - 0.12), 0.12, 0), Vector3(0.05, 0.05, L - 0.6), lum(c0, 2.0))
		for k in 3: lampe(Vector3(q * (W / 2 - 1.6), h - 0.9, -L / 2 + 4.0 + k * (L - 8.0) / 2.0), c0, 6.5 if tech else 5.0, 13.0 if tech else 11.0).light_specular = 0.08
	b(Vector3(0, h - 0.55, -L / 2 + 0.12), Vector3(W - 0.6, 0.07, 0.05), lum(COUL[genre][0], 3.2)); b(Vector3(0, h - 0.55, L / 2 - 0.12), Vector3(W - 0.6, 0.07, 0.05), lum(COUL[genre][1], 2.4))
	lampe(Vector3(0, h - 0.8, 7.0), COUL[genre][1].lerp(Color.WHITE, 0.45), 4.5, 12.0).light_specular = 0.05; piste = lampe(Vector3(0, h - 1.2, -1.5), COUL[genre][0], 5.0, 11.0); piste.light_specular = 0.1
	finir()
	for i in n: _personne(GENS[(i * 5 + g.randi() % 3) % GENS.size()], Vector3(g.randf_range(-4.5, 4.5), 0, g.randf_range(-6.0, 3.0)), g.randf() * TAU, true)
	for q in [["Business_Male_03", pts.vip + Vector3(-2.6, 0, 2.6), -PI / 2, "vigile"], ["Security_Male_01", Vector3(1.6, 0, L / 2 - 1.2), PI, "vigile"], ["Female_Adult_05", Vector3(-W / 2 + 0.95, 0, 1.4), PI / 2, "barman"], ["Male_Adult_11" if tech else "Female_Adult_02", Vector3(0, 0.9, -L / 2 + 2.3), 0.0, "dj"], ["Business_Female_04", pts.vip + Vector3(0.7, 0.16, -1.4), -PI / 2, "vip"], ["Business_Male_07", pts.vip + Vector3(0.6, 0.16, 1.0), -PI / 2, "vip"]]: _personne(q[0], q[1], q[2], false, q[3])
func _personne(mod: String, p: Vector3, r: float, danse: bool, role := "") -> void:
	var q := Perso.new(mod); add_child(q); q.position = p; q.rotation.y = r; var a = "cheer_01" if danse and g.randf() < 0.45 else ("gestic_talk_angry_01" if danse and g.randf() < 0.3 else ("work_table" if role == "dj" else ["idle_neutral_01", "idle_neutral_03", "gestic_listen_nervous_01"][g.randi() % 3])); q.ap.play(a); q.ap.seek(g.randf() * 6.0); q.ap.speed_scale = g.randf_range(1.15, 1.45) if danse else 1.0
	for m: GeometryInstance3D in q.find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	foule.append({"n": q, "p": p, "r": r, "danse": danse, "role": role, "dec": g.randf(), "achete": false, "mod": mod})
## un faisceau de lumière dans la fumée : net près du projecteur, il se perd vers le bas et sur les bords
static var _f: Shader
static func _faisceau() -> Shader:
	if _f == null: _f = Shader.new(); _f.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled; instance uniform vec4 teinte : source_color = vec4(1.0); void fragment(){ float b = pow(abs(dot(normalize(NORMAL), VIEW)), 2.2); float h = clamp(1.0 - UV.y * 2.0, 0.0, 1.0); ALBEDO = teinte.rgb; ALPHA = b * mix(0.02, 0.22, h * h) * teinte.a; }"
	return _f
func _process(dt: float) -> void:
	t += dt; var bat := t * bpm / 60.0; var tap := exp(-fposmod(bat, 1.0) * 4.0); var C: Array = COUL[genre]; piste.light_color = C[int(bat) % 2]; piste.light_energy = 3.5 + 4.5 * tap
	for i in dalles.size(): dalles[i].emission = C[(i / 6 + i % 6 + int(bat)) % 2]; dalles[i].emission_energy_multiplier = (1.4 if (i * 7 + int(bat) * 5) % 4 == 0 else 0.15) * (0.5 + tap)
	for i in rayons.size(): var l: SpotLight3D = rayons[i]; l.rotation = Vector3(-PI / 2 + sin(bat * 0.35 + i * 1.7) * 0.6, 0, 0) + Vector3(0, cos(bat * 0.22 + i) * 1.2, 0); l.light_energy = 16.0 * (0.35 + tap) if not tech else (30.0 if fposmod(bat * 2.0 + i * 0.5, 4.0) < 0.5 else 5.0 * tap); l.light_color = C[(i + int(bat / 8.0)) % 2]; (l.get_child(0) as MeshInstance3D).set_instance_shader_parameter("teinte", Color(l.light_color, clampf(l.light_energy / 14.0, 0, 1.4)))
	for q in foule: if q.danse: var s: float = fposmod(bat + q.dec * 0.12, 1.0); q.n.position.y = absf(sin(s * PI)) * 0.055; q.n.rotation.y = q.r + sin((bat + q.dec * 4.0) * PI * 0.5) * 0.35
