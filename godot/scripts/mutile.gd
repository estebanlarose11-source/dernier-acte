class_name Mutile extends RefCounted
## Les balles laissent leur marque sur les corps (demande du propriétaire) : la tête, le bras ou la jambe touchés disparaissent, le torse garde l'impact.
## Ici : quelle partie est touchée (d'après les vrais os), et ce qui se voit. Ce que ça change dans les règles : Vie._blesser (la ville) et Braquage.touche (les casses).
## Perso.mu garde ce qui manque (un chiffre par partie) ; il part sur le réseau avec la personne. Jamais sur un joueur : lui, on le relève.
const BIT := {"tete": 1, "brasL": 2, "brasR": 4, "jambeL": 8, "jambeR": 16}
## partie : [l'os effacé, l'os qui porte la plaie, rayon de la plaie]
const COUPE := {"tete": ["Head", "Neck", 0.058], "brasL": ["L UpperArm", "L Clavicle", 0.060], "brasR": ["R UpperArm", "R Clavicle", 0.060], "jambeL": ["L Thigh", "Pelvis", 0.088], "jambeR": ["R Thigh", "Pelvis", 0.088]}
const DE := {"tete": "tete", "brasL": "brasL", "avantL": "brasL", "brasR": "brasR", "avantR": "brasR", "cuisseL": "jambeL", "molletL": "jambeL", "cuisseR": "jambeR", "molletR": "jambeR"}
const COUCHE := 1 | 8 | 16      # sans tête ou sans jambe, on ne se relève plus
const TACHES := 24
static var _sang: StandardMaterial3D
static var _tache: ImageTexture
static var _sol: Array = []

static func couche(part: String) -> bool: return BIT.get(part, 0) & COUCHE != 0
## ce que touche la balle : [partie ou « torse », distance], ou [] si elle passe à côté
static func touche(n: Perso, o: Vector3, d: Vector3, loin: float) -> Array:
	var c := n.global_position + n.global_basis.y * 0.95 - o; var l := c.dot(d); if l < -1.5 or (c - d * l).length_squared() > 2.6: return []
	var T := n.sq.global_transform; var r := []; var t := loin; var b := o + d * loin
	for k in Corps.M:
		var part: String = DE.get(k, "torse"); if n.mu & int(BIT.get(part, 0)): continue
		var m: Array = Corps.M[k]; var i := n.sq.find_bone("Bip01 " + String(m[0])); if i < 0: continue
		var p: Vector3 = T * n.sq.get_bone_global_pose(i).origin; var q := p + n.global_basis.y * 0.13
		if m[1]: var z := n.sq.find_bone("Bip01 " + String(m[1])); if z < 0: continue
		if m[1]: q = T * n.sq.get_bone_global_pose(n.sq.find_bone("Bip01 " + String(m[1]))).origin; q += (q - p).normalized() * float(m[7])
		var ray: float = float(m[2]) * 1.2; var x := Geometry3D.get_closest_points_between_segments(o, b, p, q); var e := x[0].distance_squared_to(x[1]); if e > ray * ray: continue
		var g := maxf(0.0, o.distance_to(x[0]) - sqrt(ray * ray - e)); if g < t: t = g; r = [part, g]
	return r
## la balle a touché : la partie disparaît, ou le torse garde une plaie. p : où ; d : d'où vient la balle
static func impact(n: Perso, part: String, p: Vector3, d: Vector3) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree(): return
	if BIT.has(part): couper(n, part, d); return
	var b := -1; var bs := 1e9
	for k in ["Pelvis", "Spine1", "Spine2", "Neck"]: var i := n.sq.find_bone("Bip01 " + k); if i >= 0: var e := (n.sq.global_transform * n.sq.get_bone_global_pose(i).origin).distance_squared_to(p); if e < bs: bs = e; b = i
	_gicler(n, p, d, 10)
	if b >= 0 and int(n.get_meta("plaies", 0)) < 6:
		n.set_meta("plaies", int(n.get_meta("plaies", 0)) + 1); var at := _tenu(n, b); var m := _boule(0.022); at.add_child(m); m.global_transform = Transform3D(_face(d).scaled(Vector3(1, 1, 0.5)), p + d * 0.015)
## une partie en moins. sec : sans giclée (elle manquait déjà quand on a commencé à voir la personne)
static func couper(n: Perso, part: String, d := Vector3.ZERO, sec := false) -> void:
	if n.mu & int(BIT[part]): return
	n.mu |= int(BIT[part]); var q: Array = COUPE[part]; var i := n.sq.find_bone("Bip01 " + String(q[0])); if i < 0: return
	var pa := n.sq.get_bone_parent(i); var p := n.sq.global_transform * n.sq.get_bone_global_pose(i).origin
	if pa >= 0 and part.begins_with("bras"): p = p.lerp(n.sq.global_transform * n.sq.get_bone_global_pose(pa).origin, 0.2)      # la plaie rentre un peu dans l’épaule
	if pa >= 0: var at := _tenu(n, pa); var m := _boule(q[2]); at.add_child(m); m.global_transform = Transform3D(n.global_basis.orthonormalized().scaled(Vector3(1, 0.7, 1)), p)
	tenir(n); if sec or not n.is_inside_tree(): return
	_gicler(n, p, d, 34); _par_terre(n, p)
## ce qu'un ami ou l'hôte a vu : on ne rend jamais une partie perdue
static func poser(n: Perso, mu: int, sec := false) -> void: for k in BIT: if mu & int(BIT[k]): couper(n, k, Vector3.ZERO, sec)
## après chaque pose : les animations et le masque remettent parfois un os à sa taille
static func tenir(n: Perso) -> void:
	for k in BIT: if n.mu & int(BIT[k]): var i := n.sq.find_bone("Bip01 " + String(COUPE[k][0])); if i >= 0: n.sq.set_bone_pose_scale(i, Vector3.ONE * 0.01)
	if n.mu & 1 and n.masque: n.masque.visible = false
	if n.mu & 4 and n.arme: n.arme.visible = false

static func _tenu(n: Perso, os: int) -> BoneAttachment3D: var a := BoneAttachment3D.new(); n.sq.add_child(a); a.bone_name = n.sq.get_bone_name(os); a.global_transform = n.sq.global_transform * n.sq.get_bone_global_pose(os); return a
static func _face(d: Vector3) -> Basis: return Basis.IDENTITY if d.length() < 0.1 else Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT)
static func _mat() -> StandardMaterial3D:
	if _sang == null: _sang = StandardMaterial3D.new(); _sang.albedo_color = Color(0.20, 0.006, 0.008); _sang.roughness = 0.28; _sang.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _sang
static func _boule(r: float) -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 12; s.rings = 6; s.material = _mat(); var m := MeshInstance3D.new(); m.mesh = s; m.layers = 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
## des gouttes, lancées dans le sens de la balle
static func _gicler(n: Perso, p: Vector3, d: Vector3, nb: int) -> void:
	var t := Time.get_ticks_msec(); if t - int(n.get_meta("gicle", -999)) < 30: return   # une gerbe de plombs : une seule giclée
	n.set_meta("gicle", t); var g := CPUParticles3D.new(); var s := SphereMesh.new(); s.radius = 0.011; s.height = 0.022; s.radial_segments = 6; s.rings = 3; s.material = _mat(); g.mesh = s; g.layers = 2; g.amount = nb; g.one_shot = true; g.explosiveness = 0.92; g.lifetime = 0.75; g.local_coords = false
	g.direction = (d + Vector3.UP * 0.5).normalized(); g.spread = 42.0; g.initial_velocity_min = 0.8; g.initial_velocity_max = 3.4; g.gravity = Vector3(0, -9.8, 0); g.scale_amount_min = 0.4; g.scale_amount_max = 1.3; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.get_parent().add_child(g); g.global_position = p; g.emitting = true; g.finished.connect(g.queue_free)
## la tache par terre, sous la plaie : elle s'étale
static func _par_terre(n: Perso, p: Vector3) -> void:
	if _tache == null:
		var im := Image.create(128, 128, true, Image.FORMAT_RGBA8); var b := FastNoiseLite.new(); b.seed = 7; b.frequency = 0.035
		for y in 128: for x in 128: var v := Vector2(x - 63.5, y - 63.5) / 63.5; var k := 1.0 - v.length() - 0.16 + 0.42 * b.get_noise_2d(x, y); im.set_pixel(x, y, Color(0.13, 0.004, 0.006, smoothstep(0.0, 0.10, k) * smoothstep(1.0, 0.86, v.length()) * 0.95))
		im.generate_mipmaps(); _tache = ImageTexture.create_from_image(im)
	_sol = _sol.filter(func(q): return is_instance_valid(q)); while _sol.size() >= TACHES: (_sol.pop_front() as Node).queue_free()
	var e := Decal.new(); e.texture_albedo = _tache; e.size = Vector3(0.3, 0.7, 0.3); e.cull_mask = 1; e.upper_fade = 0.1; e.lower_fade = 0.1; e.distance_fade_enabled = true; e.distance_fade_begin = 35.0; e.distance_fade_length = 10.0
	n.get_parent().add_child(e); e.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU), Vector3(p.x, n.global_position.y, p.z)); _sol.append(e); var f := randf_range(0.9, 1.5); e.create_tween().tween_property(e, "size", Vector3(f, 0.7, f), 3.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
