class_name Signaux extends Node3D
## Ce qui se voit de loin : la police devant un lieu qu'on vient de braquer, un incendie quelque part en ville, une guerre de bandes.
## Une colonne de fumée le jour, des éclats bleus la nuit. L'état est dans Empire.V().scenes = [{k, x, z, fin, nom}] (heures de jeu), commun au gang.
const DUREE := {"braquage": 5.0, "feu": 3.5}
const LOIN := 1500.0
const TOUS := 5.0            # heures entre deux incendies, au moins
static var _sh: Shader
static var _rond: ImageTexture
var jv: JeuVille
var actifs := {}             # clé -> {n: nœud, autos, lueurs, s}
var _t := 0.0
var t := 0.0
var g := RandomNumberGenerator.new()

func _init(v: JeuVille) -> void: jv = v; name = "Signaux"; g.randomize()
static func maintenant() -> float: var V := Empire.V(); return V.jour * 24.0 + V.heure
static func ajouter(k: String, p: Vector3, nom: String) -> void:
	var V := Empire.V(); V.scenes = V.scenes.filter(func(s): return s.fin > maintenant() and Vector2(s.x - p.x, s.z - p.z).length() > 12.0); V.scenes.append({"k": k, "x": snappedf(p.x, 0.1), "z": snappedf(p.z, 0.1), "fin": snappedf(maintenant() + DUREE[k], 0.01), "nom": nom}); while V.scenes.size() > 4: V.scenes.pop_front()
## un incendie sur un toit au hasard, assez loin du joueur
func incendier() -> Dictionary:
	var L: Array = jv.ville.bats.filter(func(o): return o.genre in ["entrepot", "appart"] and o.get("lieu", "") == "" and o.t.y > 6.0 and absf(o.p.x) < Ville.HX and o.p.z < Ville.ZS and o.p.z > Ville.OZ); if L.is_empty(): return {}
	for i in 12: var o: Dictionary = L[g.randi() % L.size()]; var d: float = o.p.distance_to(jv.ici()); if d > 160.0 and d < 900.0: ajouter("feu", o.porte + o.dir * 5.0, "Incendie, %s" % Ville.quartier(o.p.x, o.p.z)); return o
	return {}
func scene_vue(p: Vector3, r := 1e9) -> Dictionary:   # la plus proche
	var b := {}; for s in jv.V.scenes: var d := Vector2(s.x - p.x, s.z - p.z).length(); if d < r and s.fin > maintenant(): r = d; b = s
	return b
func pas(dt: float) -> void:
	t += dt; _t -= dt; visible = jv.piece == null
	if _t <= 0.0:
		_t = 1.0; var m := maintenant()
		if Reseau.role != "invite":
			if jv.V.scene != "": var k: String = jv.V.scene; jv.V.scene = ""; if jv.ville.lieux.has(k): var o: Dictionary = jv.ville.lieux[k]; ajouter("braquage", o.porte + o.dir * 5.0, "Police : %s" % CarteVille.nom(k))
			if m > float(jv.V.feu): var premier := float(jv.V.feu) <= 0.0; jv.V.feu = m + TOUS + g.randf() * 7.0; if not premier: incendier()
			if jv.V.scenes.any(func(s): return s.fin <= m): jv.V.scenes = jv.V.scenes.filter(func(s): return s.fin > m)
		var K := {}; for s in jv.V.scenes: K["%s%s%s" % [s.k, s.x, s.z]] = s
		for k in actifs.keys(): if not K.has(k): actifs[k].n.queue_free(); actifs.erase(k)
		for k in K: if not actifs.has(k): actifs[k] = _monter(K[k])
	if not visible: return
	for k in actifs:
		var a: Dictionary = actifs[k]; var d: float = a.n.position.distance_to(jv.ici()); var pres := d < 260.0
		if pres and a.autos.is_empty(): _garnir(a)
		elif d > 340.0 and a.autos: for x in a.autos: x.queue_free()
		if d > 340.0: a.autos = []
		for i in a.lueurs.size(): var q: Array = a.lueurs[i]; var u := fposmod(t * 1.15 + i * 0.5, 1.0); var f := maxf(0, 1 - absf(u - 0.10) * 12) + maxf(0, 1 - absf(u - 0.27) * 12); q[0].visible = f > 0.02; q[0].material_override.albedo_color = Color(0.16, 0.36, 1.0, clampf(f, 0, 1) * lerpf(0.45, 1.0, jv.ville.nuit)); q[1].visible = pres; q[1].light_energy = f * lerpf(1.5, 7.0, jv.ville.nuit)
		for x in a.autos: if x is Auto: x.sirene = true; x.gyro(t)
	# une arme en main devant un cordon de police, ça ne pardonne pas
	if jv.etat == "pied" and jv.armes.sortie and jv.vie.etoiles == 0: var s := scene_vue(jv.ici(), 24.0); if s and s.k == "braquage": jv.vie.chercher(2); jv.dire("Une arme devant le cordon de police !", "bad")
## vers la rue, en partant du mur : (0, 0, 1) sur une façade sud
static func sens(s: Dictionary) -> Vector3:
	if not Dehors.dedans(s.x, s.z): return Vector3(0, 0, 1)
	var q := Pli.plat(Vector3(s.x, 0, s.z)); q.y = 0; var c := q - Ville._c(Ville.col(q.x), Ville.rang(q.z)); return Pli.dir(q, Vector3(signf(c.x), 0, 0) if absf(c.x) - Ville.BX > absf(c.z) - Ville.BZ else Vector3(0, 0, signf(c.z)))
## les flammes aux fenêtres du haut
func _flammes(n: Node3D) -> void:
	var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; a.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; a.vertex_color_use_as_albedo = true; a.albedo_texture = _rond
	var q := QuadMesh.new(); q.size = Vector2(1.3, 1.9); q.material = a; var gr := Gradient.new(); gr.offsets = [0.0, 0.25, 0.65, 1.0]; gr.colors = [Color(1.0, 0.75, 0.30, 0.0), Color(1.0, 0.55, 0.14, 0.95), Color(0.85, 0.18, 0.03, 0.6), Color(0.2, 0.05, 0.02, 0.0)]
	if Effets.la(): for i in 3: Effets.boucle("feu", n, Vector3(-3.2 + i * 3.2, 7.9 + 0.5 * (i % 2), -4.6), Vector3(0, 1, 0.12), 1.7)
	for i in 0 if Effets.la() else 3:
		var p := CPUParticles3D.new(); p.amount = 34; p.lifetime = 0.95; p.preprocess = 1.0; p.mesh = q; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.55, 0.5, 0.15); p.direction = Vector3(0, 1, 0.25); p.spread = 12.0; p.gravity = Vector3(0, 2.5, 0); p.initial_velocity_min = 1.0; p.initial_velocity_max = 2.4; p.scale_amount_min = 0.6; p.scale_amount_max = 1.3; p.color_ramp = gr; p.visibility_range_end = 220.0
		p.position = Vector3(-3.2 + i * 3.2, 8.6 + 0.5 * (i % 2), -4.7); n.add_child(p)
	var l := OmniLight3D.new(); l.position = Vector3(0, 9.0, -3.4); l.light_color = Color(1.0, 0.45, 0.12); l.omni_range = 13.0; l.light_energy = 3.0; n.add_child(l)
func _monter(s: Dictionary) -> Dictionary:
	var n := Node3D.new(); var y := Dehors.sol(s.x, s.z) if not Dehors.dedans(s.x, s.z) else Ville.sol(s.x, s.z); n.position = Vector3(s.x, y, s.z); var se := sens(s); n.rotation.y = atan2(se.x, se.z); add_child(n); var L := []
	if _sh == null: _sh = load("res://shaders/colonne_fumee.gdshader")
	var f := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(60, 130) if s.k == "feu" else Vector2(26, 60); q.center_offset = Vector3(0, q.size.y / 2, 0); f.mesh = q; f.custom_aabb = AABB(Vector3(-40, 0, -40), Vector3(80, 140, 80)); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.visibility_range_end = LOIN
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("force", 1.0 if s.k == "feu" else 0.5); m.set_shader_parameter("teinte", Color(0.09, 0.09, 0.10) if s.k == "feu" else Color(0.32, 0.33, 0.35)); if s.k != "feu": m.set_shader_parameter("braise", Color.BLACK)
	f.material_override = m; f.position = Vector3(0, 0.2 if s.k != "feu" else 9.0, -7.0 if s.k == "feu" else 0.0); n.add_child(f)
	for i in 2:
		var l := halo(15.0); l.position = Vector3(-4.0 + i * 8.0, 4.5, 0); n.add_child(l)
		var o := OmniLight3D.new(); o.position = Vector3(-4.0 + i * 8.0, 3.0, 0); o.light_color = Color(0.1, 0.25, 1.0); o.omni_range = 30.0; o.light_energy = 0.0; n.add_child(o); L.append([l, o])
	if s.k == "feu": _flammes(n)
	return {"n": n, "autos": [], "lueurs": L, "s": s}
## un éclat bleu, toujours face à la caméra, qui traverse la brume
static func halo(z: float) -> MeshInstance3D:
	if _rond == null: var im := Image.create(64, 64, false, Image.FORMAT_RGBA8); _peindre(im); _rond = ImageTexture.create_from_image(im)
	var l := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(z, z); l.mesh = q; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.visibility_range_end = LOIN
	var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; a.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; a.albedo_texture = _rond; a.albedo_color = Color(0.16, 0.36, 1.0, 0.8); a.disable_fog = true; l.material_override = a; return l
static func _peindre(im: Image) -> void:
	for x in 64: for y in 64: var d := Vector2(x - 31.5, y - 31.5).length() / 31.5; var a := pow(clampf(1.0 - d, 0, 1), 2.6); im.set_pixel(x, y, Color(1, 1, 1, a))
## de près : les voitures, le ruban et ceux qui gardent
func _garnir(a: Dictionary) -> void:
	var s: Dictionary = a.s; var p: Vector3 = a.n.position; var B: Basis = a.n.basis; var ry: float = a.n.rotation.y; var L := ["police", "police"] if s.k == "braquage" else ["pompier", "ambulance"]
	for k in jv.vie.garees.keys():   # la place est dégagée pour les secours
		var g0 = jv.vie.garees[k]; if is_instance_valid(g0) and g0 != jv.auto and not g0.volee and g0.position.distance_to(p) < 13.0: jv.vie.garees.erase(k); jv.vie.parties[k] = true; g0.queue_free()
	var ec := 6.4 if s.k == "feu" else 4.4
	for i in 2: var x := Auto.new(L[i]); add_child(x); x.poser(p + B * Vector3(-ec + i * 2 * ec, 0.02, 0.6 * i), ry + PI / 2 + 0.35 * (1 if i else -1)); a.autos.append(x)
	var r := StandardMaterial3D.new(); r.albedo_texture = load("res://assets/tex/danger.webp"); r.uv1_scale = Vector3(6, 1, 1); r.roughness = 0.8; var fe := StandardMaterial3D.new(); fe.albedo_color = Color(0.9, 0.35, 0.08); fe.roughness = 0.6
	for i in 5:
		var c := MeshInstance3D.new(); var k := CylinderMesh.new(); k.top_radius = 0.03; k.bottom_radius = 0.17; k.height = 0.62; k.radial_segments = 10; c.mesh = k; c.material_override = fe; add_child(c); c.position = p + B * Vector3(-6.0 + i * 3.0, 0.31, 3.2); a.autos.append(c)
		if i < 4: var b := MeshInstance3D.new(); var z := BoxMesh.new(); z.size = Vector3(3.0, 0.07, 0.01); b.mesh = z; b.material_override = r; add_child(b); b.rotation.y = ry; b.position = p + B * Vector3(-4.5 + i * 3.0, 0.58, 3.2); a.autos.append(b)
	for i in 2:
		var bq: bool = s.k == "braquage"; var h := Mines.perso(int(absf(s.x) + i * 37) % Mines.AGENTS, true) if bq else Perso.new(["Fire_Male_01", "Fire_Male_03"][i]); add_child(h)
		if bq: Mines.habiller(h)
		else: h.equiper(null)
		h.position = p + B * Vector3(-1.4 + i * 2.6, 0, 2.2); h.rotation.y = ry + 0.5 - i * 1.0; h.ap.play(["idle_look_around_01", "cell_phone_talk_01"][i]); a.autos.append(h)
