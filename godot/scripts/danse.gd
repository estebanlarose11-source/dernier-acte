class_name Danse extends RefCounted
## Les gestes de la nuit, calculés une fois pour toutes puis joués comme n'importe quelle animation : danser (sept façons), écouter un verre à la main, mixer, être assis dans un canapé.
## Une animation dure 8 temps de musique et 8 secondes : la jouer à la vitesse bpm / 60 la cale sur la musique.
const TEMPS := 8
const PAS := 6                 # images par temps
const NOMS := ["pas", "poings", "hanches", "rave", "bras", "saut", "tranquille", "verre", "dj", "canape", "canape2"]
const DANSES := ["pas", "poings", "hanches", "rave", "bras", "tranquille"]

static func preparer(ici: Node) -> void:
	Perso.charger(); if Perso.biblio.has_animation("nuit_pas"): return
	var q := Perso.new("Male_Adult_05"); ici.add_child(q); q.equiper(null); q.visible = false
	for n in NOMS: Perso.biblio.add_animation("nuit_" + n, _cuire(q, n))
	q.queue_free()
static func _cuire(q: Perso, n: String) -> Animation:
	var a := Animation.new(); a.length = TEMPS; a.loop_mode = Animation.LOOP_LINEAR; var sq := q.sq; var os := []; var N := TEMPS * PAS
	for i in sq.get_bone_count(): if not "Finger" in sq.get_bone_name(i) and not "Nub" in sq.get_bone_name(i) and sq.get_bone_name(i).begins_with("Bip01 "): os.append(i)
	for i in os: a.track_set_path(a.add_track(Animation.TYPE_ROTATION_3D), NodePath("S:" + sq.get_bone_name(i)))
	var pr := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pr, NodePath("."))
	for k in N + 1:
		_poser(q, n, float(k % N) / PAS)
		for i in os.size(): a.rotation_track_insert_key(i, float(k) / PAS, sq.get_bone_pose_rotation(os[i]))
		a.position_track_insert_key(pr, float(k) / PAS, (sq.get_parent() as Node3D).position)
	return a
static func _os(q: Perso, n: String) -> int: return q.sq.find_bone("Bip01 " + n)
## tourner un os dans le repère du personnage (x : sa gauche, y : le haut, z : devant lui)
static func _tour(q: Perso, n: String, v: Vector3) -> void:
	var i := _os(q, n); if i < 0 or v == Vector3.ZERO: return
	var t := (q.sq.global_transform.affine_inverse() * q.global_transform).basis.get_rotation_quaternion(); var r := t * Quaternion.from_euler(v) * t.inverse(); var g := q.sq.get_bone_global_pose(i).basis.get_rotation_quaternion(); var pa := q.sq.get_bone_parent(i); var p := q.sq.get_bone_global_pose(pa).basis.get_rotation_quaternion() if pa >= 0 else Quaternion.IDENTITY
	q.sq.set_bone_pose_rotation(i, (p.inverse() * r * g).normalized())
## la pose au temps b (0 à 8)
static func _poser(q: Perso, n: String, b: float) -> void:
	q.ap.play("idle_neutral_01"); q.ap.seek(0.0, true); q.ap.advance(0); var bp: Node3D = q.sq.get_parent(); var y0 := bp.position.y
	var s := sin(b * PI); var c := cos(b * PI); var s2 := sin(b * PI / 2.0); var coup := absf(cos(b * PI)) ** 1.5; var haut := absf(s)   # coup : 1 sur le temps
	var d := Vector3.ZERO; var bassin := Vector3.ZERO; var dos := Vector3.ZERO; var tete := Vector3(0.16 * coup, 0, 0); var pg := Vector3(0.15, 0.09, 0.02); var pd := Vector3(-0.15, 0.09, 0.02); var mg := Vector3(0.24, 1.05, 0.26); var md := Vector3(-0.24, 1.05, 0.26); var genou := 0.05 + 0.05 * coup
	match n:
		"pas":     # un pas à droite, un pas à gauche
			var x := s2; d.x = 0.16 * x; genou = 0.05 + 0.06 * coup; pg = Vector3(0.14 + 0.24 * clampf(x, 0, 1) + 0.06 * x, 0.09 + 0.08 * maxf(0, sin(b * PI)) * float(fposmod(b, 4.0) < 2.0), 0.02); pd = Vector3(-0.14 + 0.24 * clampf(x, -1, 0) + 0.06 * x, 0.09 + 0.08 * maxf(0, sin(b * PI)) * float(fposmod(b, 4.0) >= 2.0), 0.02)
			bassin = Vector3(0, 0.22 * x, -0.06 * x); dos = Vector3(0.08, -0.30 * x, 0.08 * x); mg = Vector3(0.27 + d.x, 1.08 + 0.10 * s, 0.24 + 0.12 * s2); md = Vector3(-0.27 + d.x, 1.08 - 0.10 * s, 0.24 - 0.12 * s2)
		"poings":  # un poing en l'air sur chaque temps
			var u := fposmod(b, 8.0) < 4.0; genou = 0.04 + 0.08 * coup; var h := 1.72 + 0.20 * haut; dos = Vector3(0.06 * coup, 0.12 * (1 if u else -1), 0.05 * s2); md = Vector3(-0.24, h, 0.20 + 0.10 * coup) if u else Vector3(-0.25, 1.12, 0.26); mg = Vector3(0.25, 1.12 + 0.04 * s, 0.26) if u else Vector3(0.24, h, 0.20 + 0.10 * coup); tete.x = 0.20 * coup - 0.12
		"hanches":
			d.x = 0.07 * s; bassin = Vector3(0, 0.18 * s2, 0.20 * s); dos = Vector3(0.0, -0.25 * s2, -0.20 * s); genou = 0.07 + 0.02 * coup; mg = Vector3(0.30, 1.22 + 0.16 * s2, 0.20); md = Vector3(-0.30, 1.22 - 0.16 * s2, 0.20); tete = Vector3(0.05, 0.15 * s2, 0.10 * s)
		"rave":    # genoux levés, bras qui poussent
			var l := maxf(0, sin(b * PI)); var r := maxf(0, -sin(b * PI)); genou = 0.07 + 0.05 * coup; pg = Vector3(0.13, 0.09 + 0.30 * l, 0.02 + 0.16 * l); pd = Vector3(-0.13, 0.09 + 0.30 * r, 0.02 + 0.16 * r); dos = Vector3(0.14, 0.18 * s, 0); mg = Vector3(0.20, 1.26 - 0.10 * l, 0.28 + 0.16 * r); md = Vector3(-0.20, 1.26 - 0.10 * r, 0.28 + 0.16 * l); d.x = 0.05 * s
		"bras":    # les deux bras en l'air, qui vont et viennent
			d.x = 0.06 * s2; genou = 0.04 + 0.05 * coup; dos = Vector3(-0.04, 0.10 * s2, -0.10 * s2); mg = Vector3(0.22 + 0.16 * s2, 1.88 + 0.05 * c, 0.10); md = Vector3(-0.22 + 0.16 * s2, 1.88 - 0.05 * c, 0.10); tete = Vector3(-0.20 + 0.10 * coup, 0, -0.06 * s2)
		"saut":
			var h := haut; d.y = 0.17 * h; genou = 0.13 * (1.0 - h); pg.y += 0.17 * h; pd.y += 0.17 * h; mg = Vector3(0.26, 1.78 + 0.22 * h, 0.14); md = Vector3(-0.26, 1.78 + 0.22 * h, 0.14); tete.x = -0.15 + 0.2 * coup
		"tranquille":
			d.x = 0.04 * s2; genou = 0.03 + 0.03 * coup; bassin = Vector3(0, 0.08 * s2, 0.05 * s2); dos = Vector3(0.03, -0.1 * s2, -0.05 * s2); mg = Vector3(0.24, 0.98 + 0.03 * coup, 0.22); md = Vector3(-0.24, 0.98 + 0.03 * coup, 0.22)
		"verre":   # un verre à la main droite, l'autre bras le long du corps
			d.x = 0.03 * s2; genou = 0.015 + 0.015 * coup; bassin = Vector3(0, 0.05 * s2, 0.04 * s2); dos = Vector3(0, -0.06 * s2, -0.04 * s2); mg = Vector3(0.25, 0.82, 0.06); var bo := smoothstep(4.5, 5.2, b) * (1.0 - smoothstep(6.4, 7.2, b)); md = Vector3(-0.22, 1.14, 0.30).lerp(Vector3(-0.09, 1.50, 0.22), bo); tete.x = 0.05 * coup - 0.18 * bo
		"dj":      # une main sur la platine, l'autre au casque ou en l'air
			genou = 0.03 + 0.04 * coup; dos = Vector3(0.12, 0.10 * s2, 0); mg = Vector3(0.24, 1.08, 0.44 + 0.02 * s); md = Vector3(-0.26 + 0.05 * s, 1.08, 0.44) if b < 4.0 else Vector3(-0.24, 1.78 + 0.14 * haut, 0.20); tete.x = 0.24 * coup
		"canape", "canape2":
			d.y = -0.47; dos = Vector3(-0.10, 0.10 * s2 * 0.4, 0); tete = Vector3(0.04 * coup, 0.35 * sin(b * PI / 4.0) * (1 if n == "canape" else -1), 0); pg = Vector3(0.14, 0.09, 0.46); pd = Vector3(-0.14, 0.09, 0.44); genou = 0.0; mg = Vector3(0.20, 0.62, 0.30); md = Vector3(-0.20, 0.62, 0.30) if n == "canape" else Vector3(-0.22, 1.02, 0.30)
	bp.position = Vector3(d.x, y0 + d.y - genou, 0)
	_tour(q, "Pelvis", bassin); _tour(q, "Spine", dos * 0.4); _tour(q, "Spine1", dos * 0.6); _tour(q, "Head", tete)
	for z in [["L", pg, 1.0], ["R", pd, -1.0]]: q.ik(z[0] + "Thigh", z[0] + "Calf", z[0] + "Foot", z[1], Vector3(z[2] * 0.15, 0.35, 1))
	for z in [["L", mg, 1.0], ["R", md, -1.0]]:
		var h: float = z[1].y; q.bras(z[0], z[1] - Vector3(0, genou * 0.5, 0), Vector3(z[2], -0.9 if h < 1.5 else 0.1, -0.35))
static func jouer(q: Perso, n: String, bpm: float) -> void: q.jouer("nuit_" + n, bpm / 60.0)
static var _v: ArrayMesh
## un verre dans la main droite, droit quand il la tient devant lui
static func verre(q: Perso, c: Color) -> void:
	var a := BoneAttachment3D.new(); q.sq.add_child(a); a.bone_name = "Bip01 R Hand"; var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.036; y.bottom_radius = 0.028; y.height = 0.12; y.radial_segments = 20; y.rings = 1; m.mesh = y; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(c.darkened(0.15), 0.88); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.roughness = 0.06; m.material_override = mt; a.add_child(m)
	mt.albedo_color = Color(c, 0.72); var ve := Materiel.mesh("verre_h" if q.variante % 2 else "verre_w"); if ve: y.height = 0.07; y.top_radius = 0.026 if q.variante % 2 else 0.040; y.bottom_radius = y.top_radius * 0.94; var w := MeshInstance3D.new(); w.mesh = ve; w.position = Vector3(0, -0.045, 0); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(w)
	q.ap.advance(0); var t := Transform3D.IDENTITY; var n: Node = q.sq
	while n != q: t = (n as Node3D).transform * t; n = n.get_parent()
	var g := t * q.sq.get_bone_global_pose(_os(q, "R Hand")); m.transform = g.affine_inverse() * Transform3D(Basis.IDENTITY, g.origin + Vector3(0.02, 0.03, 0.09))
