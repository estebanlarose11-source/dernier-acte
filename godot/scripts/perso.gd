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
	modele = m; charger(); add_to_group("marcheurs")
	var s: Node3D = scene(modele).instantiate(); add_child(s)
	sq = s.find_children("*", "Skeleton3D", true, false)[0]; sq.name = "S"
	for n in ["Head", "Pelvis"]: os[n] = sq.find_bone("Bip01 " + n)
	for c in ["L", "R"]:
		for n in ["UpperArm", "Forearm", "Hand", "Thigh", "Calf", "Foot"]: os[c + n] = sq.find_bone("Bip01 %s %s" % [c, n])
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
	"juxta": [true, Vector3.ZERO, Vector3(0, -0.050, -0.260), Vector3(0, -0.025, 0.080), 1, Vector3(-0.15, 1.46, 0.50)], "spas12": [true, Vector3(0.02, 0.32, 0.19), Vector3(0, -0.092, -0.350), Vector3(0, -0.060, -0.020), 1, Vector3(-0.15, 1.46, 0.55)], "sniper": [true, Vector3.ZERO, Vector3(0, 0.045, -0.140), Vector3(0, 0.022, 0.075), 1, Vector3(-0.15, 1.37, 0.42)]}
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

## la montre au poignet gauche, par-dessus la manche
var _mo: BoneAttachment3D
func montre(k: String) -> void:
	if _mo: _mo.queue_free(); _mo = null
	if not Montres.M.has(k): return
	var z := k.trim_suffix("_b"); if k == "w_batgirl": z = "w_deepsea"   # celles vendues dans leur écrin : le modèle nu
	_mo = BoneAttachment3D.new(); sq.add_child(_mo); _mo.bone_name = "Bip01 L Hand"; var o := Montres.objet(z, 1.25, 30.0); var u := 100.0 if sq.get_bone_global_rest(sq.find_bone("Bip01 L Hand")).origin.length() > 5.0 else 1.0   # ce squelette compte en centimètres
	o.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2).scaled(Vector3.ONE * 1.08 * u), Vector3(-0.002, 0.0, 0.0) * u); _mo.add_child(o)
func equiper(decor: Node, k := "", m := "") -> Perso:
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; cadence = randf_range(0.92, 1.08)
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
## le pied à plat par terre, talon levé de x
func a_plat(c: String, x := 0.0) -> void:
	var i: int = os[c + "Foot"]; var t := (sq.global_transform.affine_inverse() * global_transform).basis.orthonormalized(); var g := (Basis(t.x.normalized(), x) * sq.get_bone_global_rest(i).basis.orthonormalized()).get_rotation_quaternion(); var p := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(i, (p.inverse() * g).normalized())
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
var matraque: MeshInstance3D
var _appui := 0.0
## faire pivoter un os autour d'un axe du personnage (x : sa droite vers sa gauche, y : la verticale, z : devant lui)
func plier(nom: String, axe: Vector3, a: float) -> void:
	var i := sq.find_bone(nom); if i < 0 or absf(a) < 0.001: return
	var x := ((sq.global_transform.affine_inverse() * global_transform).basis * axe).normalized(); var g := sq.get_bone_global_pose(i).basis.get_rotation_quaternion(); var p := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(i, (p.inverse() * Quaternion(x, a) * g).normalized())
static func _courbe(a: Vector3, b: Vector3, c: Vector3, x: float) -> Vector3: return a + (a - b) * -x * 0.6 if x < 0 else a.lerp(b, x).lerp(b.lerp(c, x), x)
## se battre : appuis, hanches, épaules qui tournent avec le coup, tête qui part quand on en prend un (voir Coups)
func _boxer(e: Dictionary, m: Node3D, mv: float) -> void:
	var g := int(e.get("geste", 0)); var main := int(e.get("main", 0)); var x := Coups.ext(e.get("coup", 0.0), Coups.G[g][1]); var pa: float = e.get("pare", 0.0); var so: float = e.get("sonne", 0.0); var ch: float = e.get("choc", 0.0); var ou := int(e.get("ou", 0)); var se: float = e.get("sens", 1.0); var av := maxf(x, 0.0); var t := Time.get_ticks_msec() * 0.001 + variante * 1.7
	var bp: Node3D = sq.get_parent(); var pied := g == Coups.PIED and x != 0.0; var c := 1.0 if main == 0 else -1.0
	bp.position.y *= 0.945 - 0.03 * pa - 0.05 * ch * ou + 0.008 * sin(t * 5.2); m.position.z = (0.20 if not pied else 0.06) * av - 0.10 * ch
	if so > 0: m.rotation.z = sin(t * 3.1) * 0.10 * so; m.position.x = sin(t * 2.3) * 0.07 * so
	else: m.rotation.z = 0.0; m.position.x = 0.0
	# le buste avant les bras : l'épaule accompagne le poing
	plier("Bip01 Spine", Vector3.RIGHT, 0.10 + 0.10 * pa + 0.30 * so + (-0.42 * av if pied else 0.16 * av) + ch * (0.62 if ou == 1 else -0.26)); _profil(-0.30 + (0.0 if pied else (-0.42 * c if c > 0 else 0.72) * x) + (0.34 * se * ch if ou == 0 else 0.0))
	if mv < 1.2:   # campé sur ses jambes, le pied gauche devant, à petits pas
		_appui += get_process_delta_time() * (3.0 + 6.0 * minf(mv, 1.0)) if mv > 0.1 else 0.0
		for s in [["L", 1.0, 0.24, 0.0], ["R", -1.0, -0.22, PI]]:
			var l := maxf(0, sin(_appui + s[3])) * (0.05 if mv > 0.1 else 0.0); var z := Vector3(s[1] * (0.15 + 0.03 * cos(_appui + s[3])), 0.09 + l, s[2]); if pied and s[1] == c: z = _courbe(z, Vector3(s[1] * 0.13, 0.80, 0.22), Vector3(s[1] * 0.02, 0.98, 0.86), x)
			ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", z, Vector3(s[1] * 0.35, 0.3, 1))
	poings(true)
	for s in [["L", 1.0, 0.05], ["R", -1.0, -0.02]]:
		var bas := 0.34 * so + 0.05 * sin(t * 5.2 + s[1]) * (1.0 - pa) * 0.3; var z := Vector3(s[1] * (0.15 - 0.03 * pa), 1.40 + 0.13 * pa - bas, 0.29 + s[2] - 0.06 * pa); var po := Vector3(s[1] * 0.7, -1, -0.1)
		if s[1] == c and x != 0.0 and not pied:
			match g:
				Coups.CROCHET: z = _courbe(z, Vector3(s[1] * 0.62, 1.50, 0.34), Vector3(-s[1] * 0.08, 1.54, 0.56), x); po = Vector3(s[1], 0.15 * av - 0.4 * (1 - av), -0.2)
				Coups.UPPERCUT: z = _courbe(z, Vector3(s[1] * 0.20, 0.92, 0.34), Vector3(0.0, 1.58, 0.52), x); po = Vector3(s[1] * 0.4, -1, -0.5)
				Coups.MATRAQUE: z = _courbe(z, Vector3(s[1] * 0.36, 2.00, 0.10), Vector3(s[1] * 0.04, 1.42, 0.62), x) if x > 0 else z.lerp(Vector3(s[1] * 0.34, 1.86, 0.0), -x / 0.3); po = Vector3(s[1], -0.2, -0.3)
				_: z = _courbe(z, z.lerp(Vector3(0.0, 1.52, 0.70), 0.5), Vector3(-s[1] * 0.02, 1.53, 0.70), x)
		bras(s[0], z, po)
	if g == Coups.MATRAQUE:
		if matraque == null: var k := CylinderMesh.new(); k.top_radius = 0.016; k.bottom_radius = 0.019; k.height = 0.56; k.radial_segments = 10; var ma := StandardMaterial3D.new(); ma.albedo_color = Color("15161a"); ma.roughness = 0.45; k.material = ma; matraque = MeshInstance3D.new(); matraque.mesh = k; add_child(matraque)
		var T := global_transform.affine_inverse() * sq.global_transform; var ma_ := T * sq.get_bone_global_pose(os.RHand).origin; var co := T * sq.get_bone_global_pose(os.RForearm).origin; var av_ := (ma_ - co).normalized(); var h := (av_ + Vector3(0, 1.0 - 1.3 * av, 0.35 * av)).normalized(); var la := h.cross(Vector3.RIGHT).normalized(); matraque.transform = Transform3D(Basis(h.cross(la), h, la).orthonormalized(), ma_ + av_ * 0.07 + h * 0.19)
	# la tête encaisse
	if ch > 0.0 and ou == 0: plier("Bip01 Neck", Vector3.RIGHT, -0.55 * ch); plier("Bip01 Neck", Vector3.UP, 0.75 * se * ch)
	if so > 0: plier("Bip01 Neck", Vector3.RIGHT, 0.35 * so)
	elif pa > 0: plier("Bip01 Neck", Vector3.RIGHT, 0.22 * pa)
## le buste se tourne de profil, la tête reste droite
func _profil(a: float) -> void:
	var i := sq.find_bone("Bip01 Spine1"); var h := sq.find_bone("Bip01 Neck"); if i < 0 or h < 0: return
	var up := ((sq.global_transform.affine_inverse() * global_transform).basis * Vector3.UP).normalized()
	for q in [[i, a], [h, -a]]: var g := sq.get_bone_global_pose(q[0]).basis.get_rotation_quaternion(); var p := sq.get_bone_global_pose(sq.get_bone_parent(q[0])).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(q[0], (p.inverse() * Quaternion(up, q[1]) * g).normalized())
const POING := 1.45
const GESTES := ["fume", "sniffe", "boit", "avale", "salue", "levemains", "serre", "donne", "pouce", "croise", "assis_sol", "golf", "putt"] + Mimes.L + Gestes.L + ["peche"]   # gestes qu'un ami voit aussi (l'ordre compte : il part sur le réseau)
var _m0 := 0                   # début du geste en cours
## la barre va d'une main à l'autre, où qu'elles soient
func _barre(n: String) -> void:
	var o := objet(n); var g := Gestes._prise(self, "L").origin; var d := Gestes._prise(self, "R").origin; var x := (g - d).normalized(); var z := x.cross(Vector3.UP).normalized(); o.visible = true; o.transform = Transform3D(Basis(x, z.cross(x), z), (g + d) / 2)
var _objets := {}              # joint, bouteille : fabriqués la première fois
const CLIPS := {"danse": "nuit_pas", "work": "work_mid", "table": "work_table", "phone": "cell_phone_talk_01", "crouch": "crouch_idle", "panic": "idle_nervous_01", "talk": "gestic_talk_angry_01", "ecoute": "gestic_listen_nervous_01"}
var ombre := true
func _ombre(o: bool) -> void:   # une ombre portée du soleil coûte un deuxième dessin du personnage : seulement là où le soleil arrive
	ombre = o; for m: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
var mu := 0                              # ce que les balles lui ont enlevé (mutile.gd)
var mou: Corps                           # le corps qui tombe (corps.gd)
var elan := Vector3.ZERO                 # d'où vient le coup, posé par les règles juste avant la chute
var _leve := 0.0
var _pli := {}
## tomber tout de suite avec cet élan ; faux s'il y a déjà trop de corps à la fois
func tomber(v: Vector3, vire := 0.0) -> bool:
	if mou: return true
	if not is_inside_tree() or not is_visible_in_tree() or chute > 0.05: return false
	mou = Corps.de(self, v, vire); if mou: ap.stop(true); _leve = 0.0
	return mou != null
func relever(doux := true) -> void:
	if mou == null:
		if not doux and _leve > 0.0: _leve = 0.0; _repos()   # rangé pendant qu'il se relevait
		return
	if doux: _leve = 0.75; _pli = {}; for i in sq.get_bone_count(): _pli[i] = sq.get_bone_pose_rotation(i)
	if doux: _pli.p = sq.global_transform * sq.get_bone_global_pose(os.Pelvis)
	mou._rendre(); mou.queue_free(); mou = null; elan = Vector3.ZERO; chute = 0.0; _repos()
## le bassin revient à sa place dans le squelette : la chute l'a déplacé, et aucune animation ne le remet (sinon le corps reste à moitié sous le sol)
func _repos() -> void: fige = 0; _fondu = 0.0; _pi = {}; _pente.L = 0.0; _pente.R = 0.0; sq.set_bone_pose_position(os.Pelvis, sq.get_bone_rest(os.Pelvis).origin); rotation.x = 0.0; rotation.z = 0.0
var cause := {}                        # on lui parle : {yaw, an} (causerie.gd)
func _enter_tree() -> void: add_to_group("perso")
# ───── la marche : le bas du corps va où l'on va, le buste reste où l'on regarde, et un pied posé ne glisse pas
const ALLURES := ["walk_neutral_01", "walk_fast_01", "run_neutral_01"]
const PLANTE := 0.032       # à moins de ça du sol, le pied porte
var _al := {}               # {p, lac, v, dir, rec, acc, lac_v} : ce que fait le corps d'une image à l'autre
var _pi := {}               # par pied : {n, o, lev, bas}
var _pres := false          # assez près de la caméra pour qu'on voie ses pieds
func _allure(e: Dictionary, dt: float) -> void:
	var p := Vector3(e.x, e.y, e.z); var c := get_viewport().get_camera_3d() if is_inside_tree() else null; _pres = c != null and c.global_position.distance_squared_to(global_position) < 200.0
	if _al.is_empty() or dt <= 0.0 or (p - _al.p).length() > 0.9: _al = {"p": p, "lac": float(e.yaw), "v": Vector3.ZERO, "dir": 0.0, "rec": false, "acc": 0.0, "tour": 0.0, "vit": 0.0}; _pi = {}; return
	var v: Vector3 = (p - _al.p) / dt; v.y = 0.0; _al.p = p; var k := 1.0 - exp(-dt * 9.0); _al.v = (_al.v as Vector3).lerp(v, k); var l: Vector3 = Basis(Vector3.UP, float(e.yaw)).inverse() * (_al.v as Vector3); var vit := l.length()
	var t := clampf(wrapf(float(e.yaw) - _al.lac, -PI, PI) / dt, -7, 7); _al.lac = float(e.yaw); _al.tour = lerpf(_al.tour, t, k); _al.acc = lerpf(_al.acc, clampf((vit - _al.vit) / dt, -9, 9), 1.0 - exp(-dt * 6.0)); _al.vit = vit
	var d := 0.0
	if vit > 0.35 and e.mv > 0.2:
		d = atan2(l.x, l.z); _al.rec = absf(d) > (1.75 if _al.rec else 2.05)
		if _al.rec: d = wrapf(d + PI, -PI, PI)
		d = clampf(d, -1.35, 1.35)
	else: _al.rec = false
	_al.dir = lerpf(_al.dir, d, 1.0 - exp(-dt * 8.0))
## après l'animation : les hanches tournent, le buste compense, on se penche dans le virage et en partant
func _demarche(e: Dictionary, dt: float) -> void:
	if _al.is_empty(): return
	var m: Node3D = get_child(0); var d: float = _al.dir if absf(_al.dir) > 0.02 else 0.0; m.rotation.y = d
	if d != 0.0: plier("Bip01 Spine1", Vector3.UP, -d * 0.55); plier("Bip01 Spine2", Vector3.UP, -d * 0.40)   # les cuisses tiennent à « Spine » : ne jamais le tourner ici
	var x := clampf(float(e.mv) / 3.0, 0.0, 1.2); m.rotation.z = clampf(-_al.tour * x * 0.030, -0.13, 0.13); plier("Bip01 Spine1", Vector3.RIGHT, clampf(_al.acc * 0.018, -0.10, 0.12) + (0.05 if e.mv > 2.8 else 0.0))
	if _pres and not e.get("yeux", false): _pieds(e, dt)
	elif _pi: _pi = {}
## la hauteur du sol sous un point (x, y du corps, z), donnée par la ville ou le lieu : les pieds suivent la pente et les marches
static var terrain := Callable()
var _pente := {"L": 0.0, "R": 0.0}
func _pieds(e: Dictionary, dt: float) -> void:
	var pente := terrain.is_valid() and is_inside_tree()
	if pente and absf(float(terrain.call(global_position.x, global_position.y, global_position.z)) - global_position.y) > 0.17: pente = false; _pente.L = 0.0; _pente.R = 0.0      # sur une estrade, un lit, une caisse…
	if pente: (get_child(0) as Node3D).position.y += minf(0.0, minf(_pente.L, _pente.R))   # un pied plus bas que l'autre : le bassin descend
	var T := sq.global_transform; var bouge: bool = e.mv > 0.2; var inv := global_transform.affine_inverse(); var autre := {"L": "R", "R": "L"}
	for c in ["L", "R"]:
		var g := T * sq.get_bone_global_pose(os[c + "Foot"]); var n := g.origin; var h := (inv * n).y
		if not _pi.has(c): _pi[c] = {"n": n, "o": Vector3.ZERO, "lev": 1.0, "bas": h}; continue
		var q: Dictionary = _pi[c]; q.bas = minf(lerpf(q.bas, 0.12, dt * 0.05), h); var de: Vector3 = n - q.n; de.y = 0.0; q.n = n
		if de.length() > 0.5: q.o = Vector3.ZERO; continue
		var leve := 0.0
		if bouge:
			q.lev = 1.0
			if h < q.bas + PLANTE: q.o = ((q.o as Vector3) - de).limit_length(0.20)
			else: q.o = (q.o as Vector3) * exp(-dt * 13.0)
		elif q.lev < 1.0:   # un petit pas sur place pour se remettre d'aplomb
			var a: float = q.lev; q.lev = minf(1.0, a + dt / 0.30); q.o = ((q.o as Vector3) - de * (1.0 - q.lev)) * ((1.0 - smoothstep(0, 1, q.lev)) / maxf(1.0 - smoothstep(0, 1, a), 0.001)); leve = sin(q.lev * PI) * 0.065
		else:
			q.o = ((q.o as Vector3) - de).limit_length(0.34)
			if (q.o as Vector3).length() > 0.15 and _pi.has(autre[c]) and _pi[autre[c]].lev >= 1.0: q.lev = 0.0
		if pente:
			var gp := global_position; var av := global_basis.z.normalized() * 0.17; var de_ := clampf(maxf(float(terrain.call(n.x + q.o.x, gp.y, n.z + q.o.z)), float(terrain.call(n.x + q.o.x + av.x, gp.y, n.z + q.o.z + av.z))) - gp.y, -0.20, 0.26)   # le talon et la pointe : le plus haut des deux
			if de_ > 0.0: de_ = maxf(0.0, de_ - maxf(0.0, h - q.bas) * 0.9)   # déjà en l'air : inutile de le lever deux fois
			_pente[c] = lerpf(_pente[c], de_, 1.0 - exp(-dt * (34.0 if de_ > _pente[c] else 12.0))); leve += _pente[c]
		if (q.o as Vector3).length_squared() < 0.00006 and absf(leve) < 0.004: continue
		var ge := (T * sq.get_bone_global_pose(os[c + "Calf"])).origin; var ha := (T * sq.get_bone_global_pose(os[c + "Thigh"])).origin; var pole := inv.basis * (ge - (ha + n) / 2.0); if pole.length() < 0.02: pole = Vector3(0, 0, 1)
		ik(c + "Thigh", c + "Calf", c + "Foot", inv * (n + (q.o as Vector3) + Vector3(0, leve, 0)), pole + Vector3(0, 0, 0.05))
		var i: int = os[c + "Foot"]; var pr := sq.get_bone_global_pose(sq.get_bone_parent(i)).basis.get_rotation_quaternion(); sq.set_bone_pose_rotation(i, (pr.inverse() * (T.basis.orthonormalized().inverse() * g.basis.orthonormalized()).get_rotation_quaternion()).normalized())
var _av := {}
var _fondu := 0.0
var _fd := 0.24
const SECS := ["lie", "boxe", "embarque", "aim", "aimwalk"]        # celles-là ont déjà leur propre mouvement
const LENTES := ["assis", "assis_bas", "developpe", "pompes", "kneel", "traction", "assis_sol"]
## on lui rentre dedans : le buste part, les bras s'écartent, il se rattrape
var _cg := 0.0
var _cd := Vector3.ZERO
func bousculer(d: Vector3, x: float) -> void: if x > _cg: _cg = x; _cd = d
func _chanceler(dt: float) -> void:
	if _cg <= 0.01 or etat in ["lie", "boxe"]: _cg = 0.0; return
	var l := (global_transform.basis.orthonormalized().inverse() * _cd).normalized(); var x := _cg; _cg = maxf(0.0, _cg - dt * (0.6 + _cg * 1.6))
	plier("Bip01 Spine1", Vector3(l.z, 0, -l.x), 0.55 * x); plier("Bip01 Neck", Vector3(l.z, 0, -l.x), -0.25 * x); plier("Bip01 Spine1", Vector3.UP, 0.35 * x * signf(l.x + 0.01))
	if x > 0.35: var w := smoothstep(0.35, 0.8, x); plier("Bip01 L UpperArm", Vector3.BACK, 0.7 * w); plier("Bip01 R UpperArm", Vector3.BACK, -0.7 * w)
## où il regarde (e.vers : un point du monde) : la tête d'abord, un peu la nuque, jamais plus loin que l'épaule
var _rx := 0.0
var _ry := 0.0
var attire = null              # quelqu'un vient de le bousculer : il tourne la tête vers ce point du monde
func _regarder(e: Dictionary, dt: float) -> void:
	var x := 0.0; var y := 0.0; if attire != null: e = {"vers": attire}
	if e.get("vers") != null and not etat in ["lie", "boxe", "developpe", "pompes"]:
		var d: Vector3 = to_local(e.vers) - Vector3(0, 1.58 if not etat.begins_with("assis") else 1.15, 0); y = atan2(d.x, d.z); x = -atan2(d.y, Vector2(d.x, d.z).length())
		if absf(y) > 2.0: y = 0.0; x = 0.0
		y = clampf(y, -1.05, 1.05); x = clampf(x, -0.5, 0.55)
	var k := 1.0 - exp(-dt * 5.5); _rx = lerpf(_rx, x, k); _ry = lerpf(_ry, y, k); if absf(_rx) + absf(_ry) < 0.004: return
	plier("Bip01 Neck", Vector3.UP, _ry * 0.40); plier("Bip01 Head", Vector3.UP, _ry * 0.55); plier("Bip01 Neck", Vector3.RIGHT, _rx * 0.35); plier("Bip01 Head", Vector3.RIGHT, _rx * 0.55)
func vivre(e: Dictionary, dt: float, loin: bool) -> void:
	if int(e.get("mu", 0)) & ~mu: Mutile.poser(self, int(e.mu), etat == "")
	_vit(e, dt, loin)
	if mu: Mutile.tenir(self)
func _vit(e: Dictionary, dt: float, loin: bool) -> void:
	if cause and not e.an in ["lie", "assis", "assis_bas", "kneel"]: e = e.duplicate(); e.an = cause.an; e.yaw = cause.yaw; e.mv = 0.0; e.vers = cause.get("vers")
	elif cause and e.an in ["assis", "assis_bas"]: e = e.duplicate(); e.vers = cause.get("vers")   # assis : il tourne la tête vers toi
	if e.an == "lie" and mou == null and not loin and not etat in ["", "lie"]:
		if elan == Vector3.ZERO: elan = -Vector3(sin(e.yaw), 0, cos(e.yaw)) * randf_range(0.6, 1.5) + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))
		tomber(elan)
	if e.an == "lie": elan = Vector3.ZERO
	if mou and (e.an != "lie" or not is_visible_in_tree()): relever(is_visible_in_tree())
	if mou:
		vu = e; etat = "lie"; chute = 0.0; get_child(0).rotation.x = 0.0; get_child(0).position.y = 0.0; rotation.x = 0.0; position = Vector3(e.x, e.y, e.z); if arme: arme.visible = false
		mou.suivre(global_position, dt); return
	# d'une pose à l'autre sans saut : on part de la pose d'avant et on glisse vers la nouvelle
	var nu: String = e.an if e.an else "idle"
	if not loin and nu != etat and etat != "" and _leve <= 0.0 and not nu in SECS and not etat in SECS and is_visible_in_tree():
		_av = {"o": (get_child(0) as Node3D).transform}
		for i in sq.get_bone_count(): _av[i] = sq.get_bone_pose_rotation(i)
		_av.p = sq.get_bone_pose_position(os.Pelvis); _av.b = (sq.get_parent() as Node3D).position if sq.get_parent() != get_child(0) else Vector3.ZERO
		_fd = 0.42 if nu in LENTES or etat in LENTES else 0.24; _fondu = _fd
	if _leve > 0.0: sq.set_bone_pose_position(os.Pelvis, sq.get_bone_rest(os.Pelvis).origin)   # l'image d'avant l'avait mélangé
	_vivre(e, dt, loin)
	if not loin: _regarder(e, dt); _chanceler(dt)
	if _fondu > 0.0:
		_fondu -= dt; var k := smoothstep(0.0, 1.0, 1.0 - _fondu / _fd)
		if k < 1.0 and not loin and _av.size() == sq.get_bone_count() + 3:
			fige = 0
			for i in sq.get_bone_count(): if i != os.Head or not (masque and masque.visible): sq.set_bone_pose_rotation(i, (_av[i] as Quaternion).slerp(sq.get_bone_pose_rotation(i), k))
			sq.set_bone_pose_position(os.Pelvis, (_av.p as Vector3).lerp(sq.get_bone_pose_position(os.Pelvis), k)); var m0: Node3D = get_child(0); m0.transform = (_av.o as Transform3D).interpolate_with(m0.transform, k)
			if sq.get_parent() != m0: (sq.get_parent() as Node3D).position = (_av.b as Vector3).lerp((sq.get_parent() as Node3D).position, k)
	if not loin and e.get("fait", {}): var fa: Dictionary = e.fait; Gestes.faire(self, fa.k, fa.t, fa.w, e.get("yeux", false), fa.get("ce", ""), fa.get("but"))
	if _leve > 0.0:   # il se relève : du sol à debout, sans saut
		_leve -= dt; fige = 0; var k := smoothstep(0.0, 1.0, 1.0 - _leve / 0.75); var g := sq.global_transform.affine_inverse() * (_pli.p as Transform3D); var pa := sq.get_bone_parent(os.Pelvis); var l := (sq.get_bone_global_pose(pa).affine_inverse() if pa >= 0 else Transform3D.IDENTITY) * g
		for i in sq.get_bone_count(): if i != os.Pelvis: sq.set_bone_pose_rotation(i, (_pli[i] as Quaternion).slerp(sq.get_bone_pose_rotation(i), k))
		sq.set_bone_pose_position(os.Pelvis, l.origin.lerp(sq.get_bone_pose_position(os.Pelvis), k)); sq.set_bone_pose_rotation(os.Pelvis, l.basis.get_rotation_quaternion().slerp(sq.get_bone_pose_rotation(os.Pelvis), k))
		var ba := 0.0; for i: int in [os.LFoot, os.RFoot, os.LCalf, os.RCalf, os.LHand, os.RHand]: ba = minf(ba, (sq.global_transform * sq.get_bone_global_pose(i).origin).y - e.y)
		if ba < -0.02: (get_child(0) as Node3D).position.y -= ba + 0.02   # jamais une jambe dans le sol pendant qu'il se redresse
func _vivre(e: Dictionary, dt: float, loin: bool) -> void:
	vu = e
	var o: bool = not loin and e.y > -1.0 and (Carte.lieu != "banque" or e.z > 2.0); if o != ombre: _ombre(o)
	var a: String = e.an if e.an else "idle"; var couche := a in ["lie", "developpe"]; position = Vector3(e.x, e.y, e.z)
	rotation.y = lerp_angle(rotation.y, e.yaw, minf(1, dt * 9)) if fige else float(e.yaw)
	chute = clampf(chute + (dt * 2 if couche else -dt * 2.5), 0, 1); var f := smoothstep(0, 1, chute); var m: Node3D = get_child(0); m.rotation.x = -f * PI / 2 - (0.30 * float(e.get("choc", 0.0)) if a != "boxe" else 0.0); m.position.y = f * 0.16; if m.position.z != 0.0: m.position.z = 0.0
	if arme: arme.visible = e.get("arme", "") != "" and a in ["aim", "aimwalk", "run", "walk", "idle", "crouch"] and not couche and not e.get("fait", {})
	if masque and masque.visible != e.get("masque", false):   # la tête du modèle est repliée sous la capuche
		masque.visible = e.get("masque", false); sq.set_bone_pose_scale(os.Head, Vector3.ONE * (0.01 if masque.visible else 1.0))
	if etat == a and fige > (40 if couche else 14) and a in ["kneel", "lie", "panic"] and not e.mv: return
	if etat == "boxe" and a != "boxe": m.rotation.z = 0.0; m.position.x = 0.0
	if etat != a: etat = a; fige = 0; _m0 = Time.get_ticks_msec()
	if not a in ["boxe", "traction", "golf", "putt", "peche"] and not (arme and arme.visible and not loin): poings(false)
	fige += 1; var mv: float = e.mv; var c := "idle_neutral_01"; var k := cadence
	for q in _objets: _objets[q].visible = false
	if matraque: matraque.visible = a == "boxe" and int(e.get("geste", 0)) == Coups.MATRAQUE
	if a == "run" or (mv > 2.8 and a != "push"): c = "run_neutral_01"; k = maxf(mv, 2.2) / 3.1
	elif mv > 0.2: c = "walk_fast_01" if mv > 1.7 else "walk_neutral_01"; k = mv / (1.5 if mv > 1.7 else 1.01)
	else: c = ["idle_neutral_01", "idle_neutral_03", "idle_look_around_01"][variante] if a == "idle" else CLIPS.get(a, "idle_neutral_01")
	var marche: bool = not loin and a in ["idle", "run", "walk", "aim", "aimwalk", "talk", "phone", "ecoute", "crouch"]; if marche: _allure(e, dt)
	elif _al: _al = {}; _pi = {}; m.rotation.y = 0.0; m.rotation.z = 0.0
	if ap.current_animation != c:
		var ph := ap.current_animation_position / maxf(ap.current_animation_length, 0.01) if ap.current_animation in ALLURES else -1.0; ap.play(c)
		if mv <= 0.2: ap.seek(randf() * ap.current_animation_length)
		elif ph >= 0.0: ap.seek(ph * ap.current_animation_length)   # de la marche à la course : le même pied continue
		else: ap.seek(0.42 * ap.current_animation_length)   # il part d'un pas, pas du milieu d'un écart
	if a == "danse": k = 2.1
	if marche and mv > 0.2 and _al.get("rec", false): k = -k
	ap.speed_scale = k; ap.advance(dt)
	if loin: return
	if marche: _demarche(e, dt)
	if a == "kneel":
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.47 / 0.96
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.10, 0.10, -0.36), Vector3(s[1] * 0.1, -0.4, 1)); bras(s[0], Vector3(s[1] * 0.10, 1.17, -0.07), Vector3(s[1], 0.2, 0.15))
	elif a == "embarque":   # monter en voiture ou en descendre (embarque.gd donne la place des pieds et des mains)
		var bp: Node3D = sq.get_parent(); var ke: float = e.k; bp.position.y *= float(e.bassin) / 0.96; var pe := sin(clampf(ke * 1.15, 0, 1) * PI)
		plier("Bip01 Spine", Vector3.RIGHT, 0.42 * pe - 0.16 * smoothstep(0.7, 1.0, ke)); plier("Bip01 Neck", Vector3.RIGHT, 0.30 * pe)
		for s in [["L", 1.0], ["R", -1.0]]:
			ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", e["p" + s[0]], Vector3(s[1] * 0.15, 0.6, 1))
			var re := Vector3(s[1] * 0.24, float(e.bassin) - 0.04, 0.12); bras(s[0], re.lerp(e["m" + s[0]], e["w" + s[0]]) if e.has("m" + s[0]) else re, Vector3(s[1], -0.6, -0.4))
	elif a in ["assis", "assis_bas"]:   # sur une chaise, les mains sur la table ou sur les genoux
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.57; var ta := a == "assis"
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.13, 0.09, 0.42), Vector3(s[1] * 0.12, 0.5, 1)); bras(s[0], Vector3(s[1] * 0.17, 0.79, 0.36) if ta else Vector3(s[1] * 0.17, 0.60, 0.30), Vector3(s[1], -0.5, -0.5))
	elif a == "developpe":   # couché sur le banc, la barre monte et descend (« lev » de 0 à 1)
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.26, -0.33, -0.42), Vector3(s[1] * 0.3, 1, 0.6)); saisir(s[0], Vector3(s[1] * 0.36, lerpf(0.36, 0.72, e.get("lev", 0.0)), -1.38), Vector3(s[1] * -0.08, 0.80, -0.60), Vector3(0, 0.60, 0.80), Vector3(s[1], -0.8, 0))
		poings(true); _barre("barre")
	elif a in ["curls", "epaules"]:   # les haltères : « lev » de 0 à 1, « lev2 » pour la main gauche quand on alterne
		var lv: float = e.get("lev", 0.0); var ef := maxf(lv, float(e.get("lev2", lv))); plier("Bip01 Spine", Vector3.RIGHT, -0.05 * sin(ef * PI)); plier("Bip01 Neck", Vector3.RIGHT, 0.10 - 0.10 * ef)
		for s in [["L", 1.0], ["R", -1.0]]:
			var u: float = e.get("lev2", lv) if s[0] == "L" else lv
			if a == "curls": var an := lerpf(-1.42, 1.02, u); var dd := Vector3(0, sin(an), cos(an)); saisir(s[0], Vector3(s[1] * 0.235, 1.13 + 0.03 * u, 0.045 + 0.02 * u) + dd * 0.335, dd, Vector3(0, cos(an), -sin(an)), Vector3(s[1] * 0.25, -0.9, -0.5))
			else: saisir(s[0], Vector3(s[1] * lerpf(0.29, 0.17, u), lerpf(1.46, 1.94, u), lerpf(0.18, 0.27, u)), Vector3(0, 0.9, -0.35), Vector3(0, 0.35, 0.9), Vector3(s[1], -0.7, 0.1))
		poings(true)
		for hh in ["L", "R"]: var hal := objet("haltere" + ("" if hh == "R" else "_g")); hal.visible = true; hal.transform = Gestes._prise(self, hh)
	elif a == "dribble": var h := absf(sin(Time.get_ticks_msec() * 0.0058)); bras("R", Vector3(-0.30, 0.84 + 0.18 * h, 0.40), Vector3(-1, 0, -0.5))
	elif a == "traction":   # suspendu à la barre, à 2,25 m ; « lev » de 0 à 1 : le menton passe au-dessus
		var y: float = 2.23 - (0.10 + 0.42 * float(e.get("lev", 0.0))); m.position.y = 2.23 - y; for s in [["L", 1.0], ["R", -1.0]]: bras(s[0], Vector3(s[1] * 0.30, y, 0.04), Vector3(s[1], -0.6, -0.4)); ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.08, 0.20, -0.30), Vector3(s[1] * 0.1, 0, 1))
		poings(true)
	elif a == "pompes":   # à plat ventre, les bras tendus puis pliés
		var y: float = lerpf(0.50, 0.20, float(e.get("lev", 0.0))); m.rotation.x = PI / 2 - y * 0.42; m.position.y = y - 0.02; m.position.z = -0.7; for s in [["L", 1.0], ["R", -1.0]]: bras(s[0], Vector3(s[1] * 0.27, 0.05, 0.68), Vector3(s[1], 1.0, -0.6))
	elif a == "saisie": for s in [["L", 1.0], ["R", -1.0]]: bras(s[0], Vector3(s[1] * 0.17, 1.34, 0.58), Vector3(s[1], -0.7, 0))
	elif a == "filme": bras("R", Vector3(-0.05, 1.48, 0.40), Vector3(-1, -0.6, 0)); bras("L", Vector3(0.10, 1.40, 0.36), Vector3(1, -0.6, 0))
	elif a == "parle":   # il parle calmement : une main accompagne les mots, la tête suit
		var s := Time.get_ticks_msec() * 0.001 + variante * 1.7; var w := smoothstep(0.0, 0.45, (Time.get_ticks_msec() - _m0) * 0.001); var oo := 0.5 + 0.5 * sin(s * 1.9) * sin(s * 0.83 + 1.0)
		plier("Bip01 Neck", Vector3.RIGHT, w * (0.05 * sin(s * 3.1) + 0.03)); plier("Bip01 Neck", Vector3.UP, w * 0.07 * sin(s * 0.9)); plier("Bip01 Spine", Vector3.RIGHT, 0.04 * w)
		bras("R", Vector3(-0.25, 0.90, 0.10).lerp(Vector3(-0.21 - 0.09 * oo, 1.12 + 0.07 * sin(s * 2.6) + 0.05 * oo, 0.33 + 0.05 * sin(s * 1.7)), w), Vector3(-1, -0.8, -0.3))
		if sin(s * 0.6) > 0.1: bras("L", Vector3(0.25, 0.90, 0.10).lerp(Vector3(0.23 + 0.05 * oo, 1.08 + 0.06 * sin(s * 2.1 + 1.2), 0.31), w * smoothstep(0.1, 0.45, sin(s * 0.6))), Vector3(1, -0.8, -0.3))
	elif a == "phone" and mv > 0.2: bras("R", Vector3(-0.10, 1.60, 0.10), Vector3(-1, -0.7, 0.1)); plier("Bip01 Neck", Vector3.BACK, -0.10)   # au téléphone en marchant
	elif a == "tir": bras("R", Vector3(-0.10, 1.95, 0.26), Vector3(-1, 0.2, 0)); bras("L", Vector3(0.12, 1.88, 0.24), Vector3(1, 0.2, 0))
	elif a == "skate":   # de profil sur la planche, genoux pliés, bras écartés
		var bp: Node3D = sq.get_parent(); bp.position.y *= 0.86; var x := sin(Time.get_ticks_msec() * 0.003 + variante) * 0.06
		for s in [["L", 1.0], ["R", -1.0]]: ik(s[0] + "Thigh", s[0] + "Calf", s[0] + "Foot", Vector3(s[1] * 0.27, 0.09, 0.0), Vector3(s[1] * 0.6, 0.4, 1)); bras(s[0], Vector3(s[1] * 0.58, 1.10 + x * s[1], 0.10), Vector3(0, -1, -0.3))
	elif a == "coiffe": var x := sin(Time.get_ticks_msec() * 0.006) * 0.03; bras("R", Vector3(-0.10, 1.32 + x, 0.42), Vector3(-1, -0.5, 0)); bras("L", Vector3(0.12, 1.30, 0.42), Vector3(1, -0.5, 0))
	elif a in GESTES: _geste(a)
	elif a == "panic": bras("L", Vector3(0.27, 1.78, 0.16), Vector3(1, -0.4, 0)); bras("R", Vector3(-0.27, 1.78, 0.16), Vector3(-1, -0.4, 0))
	elif a == "boxe":   # les poings levés ; « coup » de 0 à 1 : le bras se tend
		_boxer(e, m, mv)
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

# ───── les gestes de tous les jours : fumer, boire, saluer, serrer la main, s'asseoir par terre
func _geste(a: String) -> void:
	var s := Time.get_ticks_msec() * 0.001; 
	if Gestes.G.has(a): var gt := float(vu.get("geste_t", (Time.get_ticks_msec() - _m0) * 0.001)); var du := Gestes.duree(a); Gestes.faire(self, a, fmod(gt, du) if gt < 600.0 else 0.0, 1.0 if Gestes.G[a].has("boucle") else Gestes.poids(a, fmod(gt, du), du), vu.get("yeux", false), vu.get("ce", "")); return
	if a in Mimes.L: Mimes.faire(self, a, (Time.get_ticks_msec() - _m0) * 0.001); return
	match a:
		"salue": bras("R", Vector3(-0.44 + 0.10 * sin(s * 9.0), 1.80, 0.14), Vector3(-1, -0.5, -0.2))
		"levemains": for c in [["L", 1.0], ["R", -1.0]]: bras(c[0], Vector3(c[1] * 0.30, 1.86, 0.10), Vector3(c[1], -0.4, 0))
		"serre": bras("R", Vector3(-0.04, 1.14 + 0.035 * sin(s * 11.0), 0.50), Vector3(-1, -0.8, -0.3))
		"pouce": bras("R", Vector3(-0.22, 1.34, 0.42), Vector3(-1, -0.9, -0.2)); poings(true)
		"croise": saisir("L", Vector3(-0.17, 1.20, 0.19), Vector3(-1, 0.25, -0.35), Vector3(-0.25, 0.1, -1), Vector3(0.7, -1, 0.05)); saisir("R", Vector3(0.15, 1.16, 0.15), Vector3(1, 0.05, -0.30), Vector3(0.2, 0.1, -1), Vector3(-0.7, -1, 0.05))
		"assis_sol":
			var bp: Node3D = sq.get_parent(); bp.position.y *= 0.17
			for c in [["L", 1.0], ["R", -1.0]]: ik(c[0] + "Thigh", c[0] + "Calf", c[0] + "Foot", Vector3(c[1] * 0.17, 0.09, 0.62), Vector3(c[1] * 0.2, 1, 0.3)); bras(c[0], Vector3(c[1] * 0.21, 0.50, 0.42), Vector3(c[1], -0.3, -0.4))
		"golf", "putt": _swing(a == "putt")
		"peche": _pecher()
## la canne à pêche dans les deux mains : « lev » de -1 (armée derrière l'épaule) à 0 (posée devant) puis 1 (relevée, ça tire)
func _pecher() -> void:
	if not _objets.has("peche"): var n := Node3D.new(); add_child(n); var i := MeshInstance3D.new(); i.mesh = Peche.modele("canne"); n.add_child(i); _objets.peche = n
	var l := clampf(float(vu.get("lev", 0.0)), -1, 1); var p := 0.42 + (l * 0.85 if l > 0 else -l * 2.0); var o: Node3D = _objets.peche; o.visible = true; var H := Vector3(-0.10, 1.06, 0.36).lerp(Vector3(-0.20, 1.50, 0.10), clampf(-l, 0, 1)) + Vector3(0, 0.10, -0.06) * maxf(l, 0); var d := Vector3(0.05, sin(p), cos(p)).normalized()
	var x := Vector3.UP.cross(d) if absf(d.y) < 0.98 else Vector3.RIGHT; x = x.normalized(); o.basis = Basis(x, d.cross(x), d); o.position = H
	poings(true); bras("R", H + d * 0.02, Vector3(-1, -0.8, -0.2)); bras("L", H + d * 0.24 + Vector3(0.03, -0.02, 0), Vector3(1, -0.8, -0.2))
## l'élan du golfeur : « lev » de -1 (club en haut, derrière) à 0 (la balle) puis 1 (fin du geste, club par-dessus l'épaule gauche)
func _swing(putt: bool) -> void:
	if not _objets.has("golf"):
		for q in ["golf", "putt"]:
			var o := Node3D.new(); add_child(o); _objets[q] = o; var L := Places.Lot.new(); var ac := Piece.mat("", Color(0.78, 0.79, 0.82), 1, 0.2, 0.9); var no := Piece.mat("", Color(0.04, 0.04, 0.045), 1, 0.6); var lg := 0.80 if q == "putt" else 0.97
			L.cyl(Vector3(0, -lg / 2, 0), 0.007, lg, ac, Basis.IDENTITY, 0.006, 8); L.cyl(Vector3(0, 0.02, 0), 0.014, 0.30, no, Basis.IDENTITY, 0.012, 10); L.b(Vector3(0.0, -lg, 0.035), Vector3(0.028 if q == "putt" else 0.06, 0.03 if q == "putt" else 0.045, 0.12 if q == "putt" else 0.10), ac if q == "putt" else no); var i := MeshInstance3D.new(); i.mesh = L.mesh(); o.add_child(i)
	var l := clampf(float(vu.get("lev", 0.0)), -1, 1); var th := l * (0.55 if putt else 2.35 if l < 0 else 2.5); var ph := th if putt else th * 1.45; var o: Node3D = _objets["putt" if putt else "golf"]; o.visible = true; var bp: Node3D = sq.get_parent(); bp.position.y *= 0.955; bp.position.z -= 0.13
	for c in [["L", 1.0], ["R", -1.0]]: ik(c[0] + "Thigh", c[0] + "Calf", c[0] + "Foot", Vector3(c[1] * (0.17 if putt else 0.23), 0.09 + (0.05 * maxf(l, 0) if c[0] == "R" else 0.0), 0.0), Vector3(c[1] * 0.15, 0.2, 1)); a_plat(c[0], 0.45 * maxf(l, 0) if c[0] == "R" and not putt else 0.0)
	plier("Bip01 Spine", Vector3.RIGHT, 0.42 if putt else 0.30); if not putt: plier("Bip01 Spine1", Vector3.UP, th * 0.36); plier("Bip01 Head", Vector3.UP, -th * 0.18)
	var bas := Vector3(0, -0.93, 0.37).normalized(); var ep := Vector3(0, 1.36, 0.16); var H := ep + (bas * cos(th) + Vector3.RIGHT * sin(th)) * (0.56 if putt else 0.58); var sol := (Vector3(0, 0.03, 0.50 if putt else 0.70) - (ep + bas * 0.57)).normalized(); var d := (sol * cos(ph) + Vector3.RIGHT * sin(ph)).normalized()
	var ct := -d; var cx := ct.cross(Vector3(0, 0, 1) if absf(ct.z) < 0.95 else Vector3.UP).normalized(); o.basis = Basis(cx, ct, cx.cross(ct)); o.position = H
	poings(true); bras("L", H - d * 0.05 + Vector3(0.015, 0, 0), Vector3(1, -0.8, -0.3)); bras("R", H + d * 0.05 - Vector3(0.015, 0, 0), Vector3(-1, -0.8, -0.3))
## l'objet tenu dans la main (gestes.gd), fabriqué la première fois
func objet(n: String) -> Node3D:
	if not _objets.has(n):
		var o := Gestes.objet(n); if o == null: return null
		add_child(o); _objets[n] = o
	return _objets[n]

# ───── à moto : assis sur la selle, les mains au guidon, les pieds sur les cale-pieds
var _pied := 0.0
func conduire(P: Dictionary, v: float, braq: float, dt: float) -> void:
	ap.play("idle_neutral_01"); ap.advance(dt); var bp: Node3D = sq.get_parent(); var T := global_transform.affine_inverse() * sq.global_transform; var s: Vector3 = P.selle
	bp.position += s + Vector3(0, 0.10, 0) - T * sq.get_bone_global_pose(os.Pelvis).origin; var vite := clampf(v / 30.0, 0, 1); var dos: float = P.dos + 0.16 * vite
	plier("Bip01 Spine", Vector3.RIGHT, 0.06 + dos * 0.75); plier("Bip01 Spine1", Vector3.RIGHT, dos * 0.35); plier("Bip01 Neck", Vector3.RIGHT, -dos * 0.55); plier("Bip01 Head", Vector3.RIGHT, -dos * 0.35); plier("Bip01 Neck", Vector3.UP, braq * 0.6)
	_pied = move_toward(_pied, 1.0 if v < 1.2 else 0.0, dt * 3.5); var g: Vector3 = P.guidon; var pi: Vector3 = P.pied; var dx: float = P.get("dx", 0.0); var px: float = P.get("px", 0.0); if px: _pied = 0.0
	for c in [["L", 1.0], ["R", -1.0]]:
		var bas := Vector3(c[1] * 0.34, 0.08, s.z + 0.30); var z := Vector3(c[1] * pi.x + px, pi.y + 0.07, pi.z).lerp(bas, smoothstep(0, 1, _pied) if c[1] > 0 else 0.0); ik(c[0] + "Thigh", c[0] + "Calf", c[0] + "Foot", z, Vector3(c[1] * 0.45 + px, 0.5, 1.0))
	poings(true, 0.85, 0.7)
	for c in [["L", 1.0], ["R", -1.0]]: var q := Vector3(c[1] * g.x + dx, g.y, g.z); q = Basis(Vector3.UP, braq * 0.5) * (q - Vector3(0, 0, g.z)) + Vector3(0, 0, g.z); saisir(c[0], q, Vector3(c[1] * -0.05, -0.25, 1), Vector3(0, -1, -0.25), Vector3(c[1] * 0.8, -0.35, -0.5))
## le casque intégral : une coque et sa visière
static var _casq: ArrayMesh
func casque(c: Color) -> void:
	if _casq == null:
		var S := [SurfaceTool.new(), SurfaceTool.new()]; for x in S: x.begin(Mesh.PRIMITIVE_TRIANGLES)
		var pt := func(u: float, v: float, vis: bool) -> Vector3:
			var n := Vector3(sin(u) * cos(v), sin(v), cos(u) * cos(v)); var r := Vector3(0.122, 0.143, 0.141); var p := n * r; if n.z > 0: p.z += 0.020 * n.z * n.z * (1.4 if v < -0.15 else 1.0)
			return p * (0.985 if vis else 1.0)
		for i in 56: for j in 30:
			var u := (float(i) / 56 - 0.5) * TAU; var v := -1.02 + (PI / 2 + 1.02) * float(j) / 30; var du := TAU / 56; var dv := (PI / 2 + 1.02) / 30; var um := u + du / 2; var vm := v + dv / 2; var vi := absf(um) < 1.35 and vm > -0.22 and vm < 0.62 - 0.14 * absf(um); var s: SurfaceTool = S[1 if vi else 0]
			for q in [[0, 0], [0, 1], [1, 0], [1, 0], [0, 1], [1, 1]]: s.set_smooth_group(0); s.add_vertex(pt.call(u + du * q[0], v + dv * q[1], vi))
		_casq = ArrayMesh.new(); for x in S: x.index(); x.generate_normals(); x.commit(_casq)
	var b := BoneAttachment3D.new(); sq.add_child(b); b.bone_name = "Bip01 Head"; var o := MeshInstance3D.new(); o.mesh = _casq; b.add_child(o); o.layers = 2
	var m := StandardMaterial3D.new(); m.albedo_color = c.lerp(Color("15161a"), 0.35); m.roughness = 0.18; m.clearcoat_enabled = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; o.set_surface_override_material(0, m)
	var w := StandardMaterial3D.new(); w.albedo_color = Color(0.02, 0.02, 0.025); w.roughness = 0.04; w.metallic = 0.5; w.cull_mode = BaseMaterial3D.CULL_DISABLED; o.set_surface_override_material(1, w)
	var t := Transform3D.IDENTITY; var n: Node = sq
	while n != self: t = (n as Node3D).transform * t; n = n.get_parent()
	var g := t * sq.get_bone_global_rest(os.Head); o.transform = g.affine_inverse() * Transform3D(Basis.IDENTITY, g.origin + Vector3(0, 0.085, 0.028))
