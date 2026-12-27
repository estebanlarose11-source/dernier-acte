class_name Perso extends Node3D
## Un personnage Rocketbox avec les animations de data/anims.json
static var biblio: AnimationLibrary
var sq: Skeleton3D
var ap: AnimationPlayer

static func charger() -> void:
	if biblio: return
	biblio = AnimationLibrary.new(); var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/anims.json"))
	for n in J:
		var c: Dictionary = J[n]; var a := Animation.new(); a.length = c.dur; a.loop_mode = Animation.LOOP_LINEAR
		var q := Marshalls.base64_to_raw(c.q); var N := int(c.n)
		for b in c.bones.size():
			var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, NodePath("S:" + str(c.bones[b])))
			for i in N:
				var o: int = (b * N + i) * 8
				a.rotation_track_insert_key(t, c.dur * i / (N - 1), Quaternion(q.decode_s16(o), q.decode_s16(o + 2), q.decode_s16(o + 4), q.decode_s16(o + 6)).normalized())
		var p := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(p, NodePath("."))
		for i in N: a.position_track_insert_key(p, c.dur * i / (N - 1), Vector3(0, c.p[i * 3 + 1], 0))
		biblio.add_animation(n, a)

static var _sc := {}
static func scene(m: String) -> PackedScene:   # gardée en mémoire : sans ça, le disque est relu à chaque passant
	if not _sc.has(m): _sc[m] = load("res://assets/persos/%s.glb" % m)
	return _sc[m]
var modele := ""
var vu := {}                   # la dernière pose : ce qu'un ami doit voir chez lui
func _init(m: String) -> void:
	modele = m; charger()
	var s: Node3D = scene(modele).instantiate(); add_child(s)
	sq = s.find_children("*", "Skeleton3D", true, false)[0]; sq.name = "S"
	for mi: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): mi.layers = 2
	ap = AnimationPlayer.new(); add_child(ap); ap.root_node = ap.get_path_to(sq.get_parent()) if false else NodePath("../" + str(get_path_to(sq.get_parent())))
	ap.add_animation_library("", biblio); ap.playback_default_blend_time = 0.22

func jouer(n: String, v := 1.0) -> void:
	if ap.current_animation != n: ap.play(n)
	ap.speed_scale = v

# ───── tenue du braquage : arme en main, masque, poses (cinématique inverse)
## chaque arme : [longue ?, décalage du modèle, poignée, où va la main gauche, comment (0 : par-dessus la droite, 1 : sous le fût, 2 : poignée avant), l'arme quand on vise]
const PRISES := {
	"p38": [false, Vector3.ZERO, Vector3(0, -0.013, -0.063), Vector3.ZERO, 0, Vector3(-0.04, 1.50, 0.56)], "xd": [false, Vector3.ZERO, Vector3(0, -0.050, -0.057), Vector3.ZERO, 0, Vector3(-0.04, 1.51, 0.56)], "deagle": [false, Vector3.ZERO, Vector3(0, -0.026, -0.067), Vector3.ZERO, 0, Vector3(-0.04, 1.50, 0.56)],
	"kdw": [true, Vector3.ZERO, Vector3(0, 0.055, -0.070), Vector3(0, 0.088, 0.115), 1, Vector3(-0.13, 1.35, 0.36)], "scorpion": [true, Vector3.ZERO, Vector3(0, -0.055, -0.030), Vector3(0, 0.020, 0.200), 1, Vector3(-0.15, 1.42, 0.34)],
	"m4a1": [true, Vector3.ZERO, Vector3(0, -0.055, -0.163), Vector3(0, 0.018, 0.120), 1, Vector3(-0.15, 1.44, 0.45)], "ak74": [true, Vector3.ZERO, Vector3(0, -0.095, -0.165), Vector3(0, -0.042, 0.110), 1, Vector3(-0.15, 1.48, 0.45)], "saiga": [true, Vector3.ZERO, Vector3(0, 0.0, -0.113), Vector3(0, 0.018, 0.096), 2, Vector3(-0.15, 1.40, 0.36)],
	"spas12": [true, Vector3(0.02, 0.32, 0.19), Vector3(0, -0.092, -0.350), Vector3(0, -0.060, -0.020), 1, Vector3(-0.15, 1.46, 0.55)], "sniper": [true, Vector3.ZERO, Vector3(0, 0.045, -0.140), Vector3(0, 0.022, 0.075), 1, Vector3(-0.15, 1.37, 0.42)]}
var femme := false
var variante := 0
var arme: Node3D
var gk := ""
var masque: Node3D
var bouclier: Node3D
var os := {}
var chute := 0.0
var fige := 0
var etat := ""
var cadence := 1.0
var pas_t := 0.0
var _z := -1.0

func equiper(decor: Node, k := "", m := "") -> Perso:
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; cadence = randf_range(0.92, 1.08)
	for n in ["Head", "Pelvis"]: os[n] = sq.find_bone("Bip01 " + n)
	for c in ["L", "R"]:
		for n in ["UpperArm", "Forearm", "Hand", "Thigh", "Calf", "Foot"]: os[c + n] = sq.find_bone("Bip01 %s %s" % [c, n])
	ap.play("idle_neutral_01"); ap.advance(0)
	if k: armer(decor, k)
	if m:
		var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = "Bip01 Head"
		masque = Node3D.new(); b.add_child(masque); masque.add_child(decor.objet(m.trim_prefix("+"))); if m[0] == "+": masque.add_child(decor.objet("capuche"))
		var t := Transform3D.IDENTITY; var n: Node = sq
		while n != self: t = (n as Node3D).transform * t; n = n.get_parent()
		var g := t * sq.get_bone_global_pose(os.Head); masque.transform = g.affine_inverse() * Transform3D(Basis.IDENTITY, g.origin + (Vector3(0, 0.078, 0.062) if femme else Vector3(0, 0.085, 0.062))); masque.transform = Transform3D(Basis.from_scale(Vector3.ONE * 100.0)) * masque.transform; masque.visible = false
	return self

func armer(decor: Node, k: String) -> void:
	if gk == k: return
	if arme: arme.queue_free()
	gk = k; arme = Node3D.new(); add_child(arme); var o: Node3D = decor.objet("arme_" + k); o.position = PRISES[k][1]; if k == "spas12": o.transform = Transform3D(Basis(Vector3.RIGHT, -0.155), Vector3.ZERO) * o.transform   # ce modèle penche du nez
	arme.add_child(o); arme.visible = false

## articulation à deux os : amène c sur la cible (repère du personnage), coude vers pole
func ik(A: String, B: String, C: String, cible: Vector3, pole: Vector3) -> void:
	var t := (sq.global_transform.affine_inverse() * global_transform); var T := t * cible; var P := (t.basis * pole).normalized(); var a: int = os[A]; var b: int = os[B]; var c: int = os[C]
	var pa := sq.get_bone_global_pose(a).origin; var pb := sq.get_bone_global_pose(b).origin; var pc := sq.get_bone_global_pose(c).origin
	var l1 := pa.distance_to(pb); var l2 := pb.distance_to(pc); var d := T - pa; var L := clampf(d.length(), (l1 + l2) * 0.1, (l1 + l2) * 0.995); d = d.normalized()
	var x := (l1 * l1 - l2 * l2 + L * L) / (2 * L); var hh := sqrt(maxf(0, l1 * l1 - x * x)); P = (P - d * P.dot(d)).normalized(); var E := pa + d * x + P * hh; var G := pa + d * L
	_tourne(a, pb - pa, E - pa); pb = sq.get_bone_global_pose(b).origin; pc = sq.get_bone_global_pose(c).origin; _tourne(b, pc - pb, G - pb)
func _tourne(i: int, de: Vector3, a: Vector3) -> void:
	var q := Quaternion(de.normalized(), a.normalized()); var g := sq.get_bone_global_pose(i).basis.get_rotation_quaternion(); var p := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.get_rotation_quaternion()
	sq.set_bone_pose_rotation(i, (p.inverse() * q * g).normalized())
func bras(c: String, v: Vector3, pole: Vector3) -> void: ik(c + "UpperArm", c + "Forearm", c + "Hand", v, pole)

## poser une main sur quelque chose : v = le milieu de ce qu'on serre, doigts = vers où ils partent, paume = vers où elle regarde
func saisir(c: String, v: Vector3, doigts: Vector3, paume: Vector3, pole: Vector3, dos := 0.032) -> void:
	var x := doigts.normalized(); var y := (paume - x * paume.dot(x)).normalized(); bras(c, v - x * 0.078 - y * dos, pole)
	var t := (sq.global_transform.affine_inverse() * global_transform).basis.orthonormalized(); var i: int = os[c + "Hand"]; var p := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(i, (p.inverse() * (t * Basis(x, y, x.cross(y))).get_rotation_quaternion()).normalized())
## fermer les mains : chaque doigt se replie, le pouce par-dessus ; « index » : le droit reste tendu vers la détente
var _ferme := false
func poings(oui: bool, serre := 1.0, index := 1.0) -> void:
	if not oui and not _ferme: return
	_ferme = oui
	for c in ["L", "R"]: for d in 5: for x in ["", "1", "2"]:
		var i := sq.find_bone("Bip01 %s Finger%d%s" % [c, d, x]); if i < 0: continue
		var r := sq.get_bone_rest(i).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(i, r * Quaternion(Vector3.BACK, POING * serre * (0.35 if d == 0 else (index if d == 1 and c == "R" else 1.0))) if oui else r)
## le buste se tourne de profil, la tête reste droite
func _profil(a: float) -> void:
	var i := sq.find_bone("Bip01 Spine1"); var h := sq.find_bone("Bip01 Neck"); if i < 0 or h < 0: return
	var up := ((sq.global_transform.affine_inverse() * global_transform).basis * Vector3.UP).normalized()
	for q in [[i, a], [h, -a]]: var g := sq.get_bone_global_pose(q[0]).basis.get_rotation_quaternion(); var p := sq.get_bone_global_pose(sq.get_bone_parent(q[0])).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(q[0], (p.inverse() * Quaternion(up, q[1]) * g).normalized())
const POING := 1.45
const CLIPS := {"danse": "nuit_pas", "work": "work_mid", "table": "work_table", "phone": "cell_phone_talk_01", "crouch": "crouch_idle", "panic": "idle_nervous_01", "talk": "gestic_talk_angry_01", "ecoute": "gestic_listen_nervous_01"}
var ombre := true
func _ombre(o: bool) -> void:   # une ombre portée du soleil coûte un deuxième dessin du personnage : seulement là où le soleil arrive
	ombre = o; for m: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func vivre(e: Dictionary, dt: float, loin: bool) -> void:
	vu = e
	var o: bool = not loin and e.y > -1.0 and (Carte.lieu != "banque" or e.z > 2.0); if o != ombre: _ombre(o)
	var a: String = e.an if e.an else "idle"; var couche := a in ["lie", "developpe"]; position = Vector3(e.x, e.y, e.z)
	rotation.y = lerp_angle(rotation.y, e.yaw, minf(1, dt * 9)) if fige else float(e.yaw)
	chute = clampf(chute + (dt * 2 if couche else -dt * 2.5), 0, 1); var f := smoothstep(0, 1, chute); var m: Node3D = get_child(0); m.rotation.x = -f * PI / 2 - 0.30 * float(e.get("choc", 0.0)); m.position.y = f * 0.16; if m.position.z != 0.0: m.position.z = 0.0
	if arme: arme.visible = e.get("arme", "") != "" and a in ["aim", "aimwalk", "run", "walk", "idle", "crouch"] and not couche
	if masque and masque.visible != e.get("masque", false):   # la tête du modèle est repliée sous la capuche
		masque.visible = e.get("masque", false); sq.set_bone_pose_scale(os.Head, Vector3.ONE * (0.01 if masque.visible else 1.0))
	if etat == a and fige > (40 if couche else 14) and a in ["kneel", "lie", "panic"] and not e.mv: return
	if etat != a: etat = a; fige = 0
	if not a in ["boxe", "traction"] and not (arme and arme.visible and not loin): poings(false)
	fige += 1; var mv: float = e.mv; var c := "idle_neutral_01"; var k := cadence
	if a == "run" or (mv > 2.8 and a != "push"): c = "run_neutral_01"; k = maxf(mv, 2.2) / 2.89
	elif mv > 0.2: c = "walk_fast_01" if mv > 1.7 else "walk_neutral_01"; k = mv / (1.5 if mv > 1.7 else 1.01)
	else: c = ["idle_neutral_01", "idle_neutral_03", "idle_look_around_01"][variante] if a == "idle" else CLIPS.get(a, "idle_neutral_01")
	if ap.current_animation != c:
		ap.play(c)
		if mv <= 0.2: ap.seek(randf() * ap.current_animation_length)
	if a == "danse": k = 2.1
	ap.speed_scale = k; ap.advance(dt)
	if loin: return
	if a == "kneel":
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.47 / 0.96
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.10, 0.10, -0.36), Vector3(s[1] * 0.1, -0.4, 1)); bras(s[0], Vector3(s[1] * 0.10, 1.17, -0.07), Vector3(s[1], 0.2, 0.15))
	elif a in ["assis", "assis_bas"]:   # sur une chaise, les mains sur la table ou sur les genoux
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.57; var ta := a == "assis"
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.13, 0.09, 0.42), Vector3(s[1] * 0.12, 0.5, 1)); bras(s[0], Vector3(s[1] * 0.17, 0.79, 0.36) if ta else Vector3(s[1] * 0.17, 0.60, 0.30), Vector3(s[1], -0.5, -0.5))
	elif a == "developpe":   # couché sur le banc, la barre monte et descend (« lev » de 0 à 1)
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.26, -0.33, -0.42), Vector3(s[1] * 0.3, 1, 0.6)); bras(s[0], Vector3(s[1] * 0.36, lerpf(0.36, 0.72, e.get("lev", 0.0)), -1.38), Vector3(s[1], -0.8, 0))
	elif a == "dribble": var h := absf(sin(Time.get_ticks_msec() * 0.0058)); bras("R", Vector3(-0.30, 0.84 + 0.18 * h, 0.40), Vector3(-1, 0, -0.5))
	elif a == "traction":   # suspendu à la barre, à 2,25 m ; « lev » de 0 à 1 : le menton passe au-dessus
		var y: float = 2.23 - (0.10 + 0.42 * float(e.get("lev", 0.0))); m.position.y = 2.23 - y; for s in [["L", 1.0], ["R", -1.0]]: bras(s[0], Vector3(s[1] * 0.30, y, 0.04), Vector3(s[1], -0.6, -0.4)); ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.08, 0.20, -0.30), Vector3(s[1] * 0.1, 0, 1))
		poings(true)
	elif a == "pompes":   # à plat ventre, les bras tendus puis pliés
		var y: float = lerpf(0.50, 0.20, float(e.get("lev", 0.0))); m.rotation.x = PI / 2 - y * 0.42; m.position.y = y - 0.02; m.position.z = -0.7; for s in [["L", 1.0], ["R", -1.0]]: bras(s[0], Vector3(s[1] * 0.27, 0.05, 0.68), Vector3(s[1], 1.0, -0.6))
	elif a == "tir": bras("R", Vector3(-0.10, 1.95, 0.26), Vector3(-1, 0.2, 0)); bras("L", Vector3(0.12, 1.88, 0.24), Vector3(1, 0.2, 0))
	elif a == "skate":   # de profil sur la planche, genoux pliés, bras écartés
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.86; var x := sin(Time.get_ticks_msec() * 0.003 + variante) * 0.06
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.27, 0.09, 0.0), Vector3(s[1] * 0.6, 0.4, 1)); bras(s[0], Vector3(s[1] * 0.58, 1.10 + x * s[1], 0.10), Vector3(0, -1, -0.3))
	elif a == "coiffe": var x := sin(Time.get_ticks_msec() * 0.006) * 0.03; bras("R", Vector3(-0.10, 1.32 + x, 0.42), Vector3(-1, -0.5, 0)); bras("L", Vector3(0.12, 1.30, 0.42), Vector3(1, -0.5, 0))
	elif a == "panic": bras("L", Vector3(0.27, 1.78, 0.16), Vector3(1, -0.4, 0)); bras("R", Vector3(-0.27, 1.78, 0.16), Vector3(-1, -0.4, 0))
	elif a == "boxe":   # les poings levés ; « coup » de 0 à 1 : le bras se tend
		var x: float = e.get("coup", 0.0)
		var pa: float = e.get("pare", 0.0); poings(true)
		for s in [["L", 1.0, 0], ["R", -1.0, 1]]: var y: float = x if int(e.get("main", 0)) == s[2] else 0.0; bras(s[0], Vector3(s[1] * lerpf(0.15, 0.02, y), lerpf(1.40 + 0.12 * pa, 1.50, y), lerpf(0.30 - 0.06 * pa, 0.66, y)), Vector3(s[1] * 0.7, -1, -0.1))
	elif arme and arme.visible:
		var g: Array = PRISES[gk]; var bas := not a in ["aim", "aimwalk"]; var lg: bool = g[0]; var p: float = 0.0 if bas else e.get("pit", 0.0)
		if bas:   # l'arme basse, tenue à deux mains devant soi
			var cr := 0.35 if a == "crouch" else 0.0; arme.basis = Basis(Vector3.UP, 0.62 if lg else 0.18) * Basis(Vector3.RIGHT, 0.55 if lg else 0.80); arme.position = (Vector3(-0.17, 1.10 - cr, 0.20) if lg else Vector3(-0.05, 1.02 - cr, 0.30)) - arme.basis * (g[2] as Vector3)
		else:   # en joue : la crosse à l'épaule, l'arme pivote autour d'elle
			if lg: _profil(-0.42)
			var ep := Vector3(-0.15, 1.42, 0.02); arme.basis = Basis(Vector3.RIGHT, -p); arme.position = ep + arme.basis * (g[5] - ep)
		var B := arme.basis; poings(true, 0.80, 0.45); saisir("R", arme.transform * g[2], B * Vector3(0.22, -0.22, 1), B * Vector3(1, 0, -0.22), Vector3(-1, -0.9, -0.2))
		match int(g[4]):
			0: saisir("L", arme.transform * (g[2] + Vector3(0.006, -0.012, 0.022)), B * Vector3(-0.55, -0.30, 1), B * Vector3(-1, 0, -0.55), Vector3(0.8, -1, 0), 0.045)
			1: saisir("L", arme.transform * g[3], B * Vector3(-0.85, 0.05, 0.60), B * Vector3(-0.25, 1, 0), Vector3(0.8, -1, 0))
			2: saisir("L", arme.transform * g[3], B * Vector3(-0.45, 0.0, 1), B * Vector3(-1, 0, -0.45), Vector3(0.8, -1, 0))
	elif a == "push" or e.get("port", 0): bras("L", Vector3(0.24, 1.02, 0.42), Vector3(1, -0.6, -0.3)); bras("R", Vector3(-0.24, 1.02, 0.42), Vector3(-1, -0.6, -0.3))
