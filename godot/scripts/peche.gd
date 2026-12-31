class_name Peche extends Node3D
## Pêcher : sur les quais du fleuve, au milieu de la ville, ou au bord de n'importe quelle eau de la campagne.
## On garde le clic appuyé pour lancer, on attend que le bouchon plonge, on ferre d'un clic, puis on mouline (clic appuyé) sans casser la ligne. Échap : ranger.
const P := {   # nom, [kilos], prix au kilo, chances le jour, la nuit, force
	"p_gardon": {"n": "Gardon", "kg": [0.1, 0.6], "prix": 8.0, "j": 30.0, "nu": 12.0, "f": 0.35}, "p_perche": {"n": "Perche", "kg": [0.2, 1.4], "prix": 11.0, "j": 24.0, "nu": 10.0, "f": 0.45},
	"p_truite": {"n": "Truite", "kg": [0.3, 2.2], "prix": 14.0, "j": 10.0, "nu": 8.0, "f": 0.6}, "p_carpe": {"n": "Carpe", "kg": [2.0, 13.0], "prix": 3.0, "j": 14.0, "nu": 14.0, "f": 0.7},
	"p_brochet": {"n": "Brochet", "kg": [1.5, 9.0], "prix": 7.0, "j": 9.0, "nu": 7.0, "f": 0.85}, "p_silure": {"n": "Silure", "kg": [12.0, 38.0], "prix": 1.8, "j": 2.0, "nu": 11.0, "f": 1.0}}
const BONNE := 280.0           # la bonne canne
const ZR := Ville.OZ + Ville.RIV * Ville.PZ + Ville.PZ / 2    # le milieu du fleuve, à plat
const BORD := 21.4             # du milieu au mur du quai
const EAU := -3.4
const SPOTS := [[7.5, -1], [10.5, 1], [13.5, -1], [16.5, 1], [19.5, -1]]      # où une canne est posée : colonne de la ville, côté du quai
const CHEZ := 2                # celui de Lucette
var jv: JeuVille
var etat := ""                 # "", pret, lance, vol, attend, touche, combat, prise
var force := 0.0
var tension := 0.0
var dist := 0.0
var q := {}                    # ce qui mord : {k, kg, t : jusqu'à quand il tire, tire}
var clic := false              # essais : le bouton tenu par le robot
var mot := ""
var _tm := 0.0
var _t := 0.0
var _mou := 0.0
var _avant := false
var _gu := Vector3.ZERO        # la gueule du poisson pris
var _b := Vector3.ZERO         # le bouchon
var _va := Vector3.ZERO
var _vb := Vector3.ZERO
var _bo: MeshInstance3D
var _li: MeshInstance3D
var _po: MeshInstance3D
var ec: Control
static var M := {}

func _init(v: JeuVille) -> void: jv = v; name = "Peche"
func _ready() -> void: _decor()
static func modele(n: String) -> Mesh:
	if M.is_empty():
		var s: Node = load("res://assets/ville/peche.glb").instantiate(); for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): M[str(m.name)] = m.mesh
		s.free()
	return M[n]
static func spot(i: int) -> Array:   # [où l'on se tient, vers l'eau]
	var s: Array = SPOTS[i]; var f := Vector3(Ville.OX + s[0] * Ville.PX, 0, ZR + s[1] * 23.6); var p := Pli.monde(f); p.y = Ville.sol(p.x, p.z); return [p, Pli.dir(f, Vector3(0, 0, -s[1]))]
static func marchande() -> Array: var s: Array = SPOTS[CHEZ]; var f := Vector3(Ville.OX + s[0] * Ville.PX + 5.0, 0, ZR + s[1] * 22.9); var p := Pli.monde(f); p.y = Ville.sol(p.x, p.z); var d := Pli.dir(f, Vector3(0, 0, s[1])); return [p, atan2(d.x, d.z)]
func _decor() -> void:   # une vieille canne contre le parapet, un seau ; et l'étal de Lucette
	var bois := StandardMaterial3D.new(); bois.albedo_texture = load("res://assets/tex/bois.webp"); bois.albedo_color = Color(0.62, 0.45, 0.30); bois.uv1_triplanar = true; bois.uv1_world_triplanar = true; bois.roughness = 0.8; var bleu := Piece.mat("", Color(0.10, 0.28, 0.42), 1, 0.7); var blanc := Piece.mat("", Color(0.86, 0.87, 0.85), 1, 0.7); var glace := Piece.mat("", Color(0.78, 0.88, 0.94), 1, 0.15); var fer := Piece.mat("", Color(0.45, 0.47, 0.49), 1, 0.4, 0.8)
	for i in SPOTS.size():
		var S := spot(i); var d: Vector3 = S[1]; var o := Node3D.new(); add_child(o); o.transform = Transform3D(Basis(Vector3.UP.cross(d), Vector3.UP, d), S[0] + Vector3(0, 0.0, 0)); var c := MeshInstance3D.new(); c.mesh = modele("canne"); c.transform = Transform3D(Basis(Vector3.RIGHT, -0.62), Vector3(0.9, 0.30, 0.10)); c.visibility_range_end = 90.0; o.add_child(c)
		var u := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.17; cy.bottom_radius = 0.13; cy.height = 0.30; cy.material = fer; u.mesh = cy; u.position = Vector3(1.4, 0.15, 0.35); u.visibility_range_end = 90.0; o.add_child(u)
		if i != CHEZ: continue
		var E := Node3D.new(); add_child(E); var m := marchande(); var g := Vector3(sin(m[1]), 0, cos(m[1])); E.transform = Transform3D(Basis(Vector3.UP, m[1]), m[0] + g * 0.85)
		var L := Places.Lot.new(); L.b(Vector3(0, 0.45, 0), Vector3(2.6, 0.80, 0.70), bois); L.b(Vector3(0, 0.90, 0), Vector3(2.8, 0.10, 0.90), blanc); L.b(Vector3(0, 0.965, 0), Vector3(2.6, 0.05, 0.74), glace); for x in [-1.35, 1.35]: for z in [-1.0, 0.40]: L.b(Vector3(x, 1.2, z), Vector3(0.05, 2.4, 0.05), fer)
		for k in 9: L.b(Vector3(-1.28 + k * 0.32, 2.42, -0.30), Vector3(0.32, 0.03, 1.7), bleu if k % 2 == 0 else blanc, Basis(Vector3.RIGHT, 0.10)); L.b(Vector3(-1.28 + k * 0.32, 2.24, 0.55), Vector3(0.32, 0.22, 0.02), bleu if k % 2 == 0 else blanc)
		var e := MeshInstance3D.new(); e.mesh = L.mesh(); e.visibility_range_end = 260.0; E.add_child(e); jv.ville.mur(E.position + Vector3.UP * 0.6, Vector3(2.8, 1.2, 0.9), m[1]); var K := ["p_perche", "p_gardon", "p_truite", "p_brochet", "p_carpe", "p_gardon", "p_perche"]
		for k in K.size(): var f := Gibier.corps(K[k]); var z: float = [0.42, 0.34, 0.45, 0.62, 0.50, 0.36, 0.40][k]; f.transform = Transform3D((Basis(Vector3.UP, 0.25 * sin(k * 2.0)) * Basis(Vector3.BACK, PI / 2)).scaled(Vector3.ONE * z), Vector3(-1.08 + k * 0.36, 1.02, 0.02)); f.visibility_range_end = 60.0; E.add_child(f)
func en_cours() -> bool: return etat != ""
static func eau(p: Vector3) -> bool:   # de l'eau à cet endroit du monde ?
	var f := Pli.plat(p); if absf(f.z - ZR) < BORD and Dehors.dedans(p.x, p.z):
		for i in Ville.PONTS: if absf(f.x - Ville.OX - i * Ville.PX) < 9.6: return false
		return true
	return Dehors.mouille(p.x, p.z)
func canne() -> int: return int(Nature.N(jv.V).canne)
func actions(p: Vector3, A: Array) -> void:
	if en_cours() or jv.vie.etoiles or jv.auto: return
	for i in SPOTS.size(): var e: float = spot(i)[0].distance_to(p); if e < 3.0: A.append(JeuVille._a("peche", "Pêcher" if canne() else "Prendre la canne et pêcher", 0.4 + e * 0.3, 0.3, commencer)); return
	if canne() == 0: return
	var f := jv.j.avant(); if eau(p + f * 7.0) and not eau(p): A.append(JeuVille._a("peche", "Pêcher ici", 1.6, 0.4, commencer))
func commencer() -> void:
	if en_cours(): return
	jv.sorties._fixer(jv.j.position, jv.j.lacet, "peche"); etat = "pret"; force = 0.0; _avant = true
	ec = Control.new(); ec.set_anchors_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; ec.draw.connect(_dessine); jv.hud.add_child(ec)
	_bo = MeshInstance3D.new(); _bo.mesh = modele("bouchon"); _bo.scale = Vector3.ONE * 1.8; add_child(_bo); _li = MeshInstance3D.new(); _li.mesh = ImmediateMesh.new(); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.92, 0.94, 0.95, 0.55); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _li.material_override = m; add_child(_li)
	if not jv.V.vu.has("peche"): jv.V.vu.peche = 1; jv.hud.conseil("Garde le clic appuyé pour lancer loin, relâche. Quand le bouchon plonge, clique tout de suite. Ensuite, mouline en gardant le clic, et lâche quand la ligne devient rouge.", 14.0)
func finir() -> void:
	if not en_cours(): return
	etat = ""; ec.queue_free(); ec = null; for o in [_bo, _li, _po]: if o: o.queue_free()
	_bo = null; _li = null; _po = null; var j = jv.j; if j.an == "peche": j.an = ""; j.cloue = false; j.lev = 0.0; j.collision_mask = 17
func _dit(t: String, c := "") -> void: mot = t; _tm = 2.6; if c: jv.dire(t, c)
func _clic() -> bool: return clic or not jv.robot and jv.etat == "pied" and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.4)
func bout() -> Vector3: var o = jv.j.corps._objets.get("peche"); return o.global_transform * Vector3(0, 0, 2.6) if o and o.visible else jv.j.position + Vector3.UP * 2.2 + jv.j.avant() * 2.0

# ───── à chaque image
func pas(dt: float) -> void:
	if not en_cours(): return
	if jv.piece != null or jv.auto != null or jv.vie.etoiles or jv.j.terre > 0 or jv.j.an != "peche": finir(); return
	var c := _clic(); var neuf := c and not _avant; var lache := _avant and not c; _avant = c; _t -= dt; _tm = maxf(0.0, _tm - dt); var j = jv.j; ec.queue_redraw()
	match etat:
		"pret":
			j.lev = lerpf(j.lev, 0.0, 1 - exp(-dt * 6)); if neuf: etat = "lance"; force = 0.0
		"lance":
			force = minf(1.0, force + dt / 1.1); j.lev = -force; if lache: _lancer()
		"vol":
			j.lev = lerpf(j.lev, 0.35, 1 - exp(-dt * 14)); _vb.y -= 9.8 * dt; _b += _vb * dt
			if _b.y <= EAU and eau(_b): _b.y = EAU; etat = "attend"; jv.sons.jouer("eau", _b, -4.0); _t = _attente()
			elif _b.y < Ville.sol(_b.x, _b.z) - 0.1 and not eau(_b) or _b.y < EAU - 1.0: etat = "pret"; _dit("Raté : vise l’eau")
		"attend":
			j.lev = lerpf(j.lev, 0.0, 1 - exp(-dt * 3)); if neuf: etat = "pret"; _dit("Tu remontes la ligne")
			elif _t <= 0: q = tirage(); etat = "touche"; _t = 1.15; jv.sons.jouer("clic", _b, 6.0)
		"touche":
			if neuf: etat = "combat"; dist = _plat(_b).distance_to(_plat(j.position)); tension = 0.35; _mou = 0.0; q.t = 1.0; q.tire = true; _dit("Ferré ! Mouline")
			elif _t <= 0: etat = "attend"; _t = _attente() * 0.7; _dit("Trop tard, il est parti")
		"combat": _combat(dt, c)
		"prise":
			if _po:      # pendu au bout de la ligne, la tête en haut, il gigote
				var l: float = _po.get_meta("l"); var B := Basis(Vector3.UP, j.lacet + PI / 2 + 0.35 * sin(_t * 5.0)) * Basis(Vector3.FORWARD, 0.10 * sin(_t * 9.0)) * Basis(Vector3.RIGHT, -PI / 2)
				_gu = j.position + j.avant() * (1.05 + 0.2 * l) + Vector3.UP * (1.72 + 0.12 * l); _po.global_transform = Transform3D(B.scaled(Vector3.ONE * l), _gu - Vector3.UP * 0.45 * l)
			if _t <= 0 or neuf and _t < 2.0:
				if _po: _po.queue_free(); _po = null
				etat = "pret"
	_montrer()
func _plat(p: Vector3) -> Vector2: return Vector2(p.x, p.z)
func _lancer() -> void:
	var j = jv.j; var f: Vector3 = j.avant(); var d := 5.0 + 19.0 * force; _b = bout(); _va = _b; var h := maxf(0.6, _b.y - EAU); var vy := 3.0 + 3.5 * force; var t := (vy + sqrt(vy * vy + 2 * 9.8 * h)) / 9.8; _vb = f * maxf(1.0, d - 2.0) / t + Vector3.UP * vy; etat = "vol"; jv.sons.jouer("zip", null, -6.0)
func _attente() -> float: var h: float = jv.V.heure; return randf_range(3.5, 12.0) * (0.55 if h > 5 and h < 9 or h > 18 and h < 22 else 1.0)
func tirage() -> Dictionary:
	var nuit: bool = jv.V.heure >= 21.5 or jv.V.heure < 5.5; var loin := _plat(_b).distance_to(_plat(jv.j.position)); var T := 0.0; var W := {}
	for k in P: var w: float = P[k].nu if nuit else P[k].j; w *= clampf((loin - 5.0) / 10.0, 0.15, 1.4) if P[k].f > 0.65 else 1.0; W[k] = w; T += w
	var x := randf() * T; var r := "p_gardon"; for k in W: x -= W[k]; if x <= 0: r = k; break
	var a := pow(randf(), 1.8); return {"k": r, "kg": snappedf(lerpf(P[r].kg[0], P[r].kg[1], a), 0.1), "t": 0.0, "tire": false}
func _combat(dt: float, c: bool) -> void:
	var K: Dictionary = P[q.k]; var f: float = K.f * (0.75 + 0.5 * inverse_lerp(K.kg[0], K.kg[1], q.kg)); var s := 0.62 if canne() >= 2 else 1.0; q.t -= dt
	if q.t <= 0: q.tire = not q.tire; q.t = randf_range(0.7, 1.7) if q.tire else randf_range(1.0, 2.4)
	if c: tension += (0.16 + (0.95 * f if q.tire else 0.06)) * s * dt; dist -= (2.6 - 1.7 * f * float(q.tire)) * dt
	else: tension -= (0.62 - 0.30 * f * float(q.tire)) * dt; dist += (2.2 * f if q.tire else 0.0) * dt
	tension = clampf(tension, 0.0, 1.1); _mou = _mou + dt if tension <= 0.02 else 0.0; jv.j.lev = lerpf(jv.j.lev, 0.25 + tension * 0.55, 1 - exp(-dt * 6))
	var d := _plat(_b) - _plat(jv.j.position); var u := d.normalized().rotated(sin(Time.get_ticks_msec() * 0.0011) * 0.012 * (1.0 + float(q.tire))); var z := _plat(jv.j.position) + u * maxf(1.0, dist); var n := Vector3(z.x, EAU, z.y); if eau(n): _b = n
	elif dist > 6.0: dist = minf(dist, d.length())
	if tension >= 1.0: _dit("La ligne a cassé ! C’était %s" % ("un gros" if q.kg > 5 else "un petit"), "bad"); jv.sons.jouer("non"); etat = "pret"
	elif _mou > 1.6: _dit("Trop de mou : il s’est décroché", "bad"); etat = "pret"
	elif dist > 42.0: _dit("Il a pris toute la ligne", "bad"); etat = "pret"
	elif dist < 3.2: _attrape()
func _attrape() -> void:
	etat = "prise"; _t = 3.2; var K: Dictionary = P[q.k]; var g: Nature = jv.nature; var rec := Nature.note(jv.V, q.k, q.kg); Empire.stat("nature", 1); jv.sons.jouer("ok")
	_po = Gibier.corps(q.k); add_child(_po); _po.set_meta("l", clampf(pow(q.kg / 8.0, 1.0 / 3.0), 0.18, 1.7))
	if Nature.kilos(jv.V.prises) + q.kg > g.gibier.porte_max(): _dit("%s, %s ! Trop lourd à porter : tu le remets à l’eau" % [K.n, Nature.kg(q.kg)], "aide"); return
	jv.V.prises.append([q.k, q.kg]); _dit("%s, %s%s" % [K.n, Nature.kg(q.kg), " : ton record !" if rec else ""], "or"); jv.garder()
func _montrer() -> void:
	var a := bout(); var vu := etat in ["vol", "attend", "touche", "combat"]; _bo.visible = true; var p := _b
	if etat == "prise" and _po: p = _gu + Vector3.UP * 0.32
	elif not vu: p = a - Vector3.UP * 0.55
	elif etat == "attend": p.y = EAU + 0.02 + 0.025 * sin(Time.get_ticks_msec() * 0.003) - (0.05 if _t < 1.6 and int(_t * 7.0) % 3 == 0 else 0.0)
	elif etat == "touche": p.y = EAU - 0.22 - 0.06 * sin(Time.get_ticks_msec() * 0.03)
	elif etat == "combat": p.y = EAU - 0.12
	_bo.global_position = p; var m: ImmediateMesh = _li.mesh; m.clear_surfaces(); m.surface_begin(Mesh.PRIMITIVE_LINE_STRIP); var mou := 0.0 if etat == "combat" else 0.9 if vu else 0.0
	for i in 13: var x := i / 12.0; m.surface_add_vertex(a.lerp(p + Vector3.UP * 0.1, x) - Vector3.UP * sin(x * PI) * mou)
	if etat == "prise" and _po: m.surface_add_vertex(_gu)
	m.surface_end()
func _dessine() -> void:
	if not en_cours(): return
	var W := ec.size.x; var H := ec.size.y; var T1: Font = Hud.T1; var T2: Font = Hud.T2; var w := 560.0; var X := W / 2 - w / 2; var Y := H - 118.0; ec.draw_style_box(Menus.carte(Color(0.03, 0.07, 0.10, 0.88), Color(1, 1, 1, 0.10), 10, 10), Rect2(X - 24, Y - 62, w + 48, 140))
	var tx := func(f: Font, y: float, t: String, z: int, c: Color, al := 0) -> void: ec.draw_string(f, Vector2(X, y), t, [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al], w, z, c)
	var kg := Nature.kilos(jv.V.prises); tx.call(T1, Y - 18, {"pret": "Pêche", "lance": "Lance !", "vol": "", "attend": "Ça mord ?", "touche": "Clique !", "combat": "Il tire !" if q.get("tire", false) else "Il fatigue", "prise": mot.get_slice(" : ton", 0).left(26)}[etat], 32, Color("ff7a55") if etat == "touche" else Hud.IVOIRE)
	tx.call(T2, Y - 18, "à %d m" % int(dist) if etat == "combat" else "%d prise%s, %s" % [jv.V.prises.size(), "s" if jv.V.prises.size() > 1 else "", Nature.kg(kg)] if jv.V.prises else "", 22, Color(Hud.IVOIRE, 0.75), 2)
	ec.draw_rect(Rect2(X, Y, w, 26), Color(0, 0, 0, 0.6)); var v := tension if etat == "combat" else force if etat == "lance" else 0.0; ec.draw_rect(Rect2(X, Y, w * minf(1.0, v), 26), Color("5ab8d8").lerp(Color("e5482f"), smoothstep(0.55, 0.9, v)) if etat == "combat" else Hud.OR)
	if etat == "combat": ec.draw_rect(Rect2(X + w * 0.85, Y, w * 0.15, 26), Color(0.9, 0.2, 0.12, 0.28))
	tx.call(T2, Y + 60, {"pret": "Clic appuyé : lancer     Échap : ranger la canne", "lance": "Relâche pour lancer", "vol": "", "attend": "Attends que le bouchon plonge     Clic : remonter", "touche": "Clic : ferrer", "combat": "Clic appuyé : mouliner     Lâche quand c’est rouge", "prise": "Clic : continuer"}[etat], 21, Hud.IVOIRE, 1)
	if _tm > 0 and etat != "prise": ec.draw_string(T1, Vector2(0, H * 0.30), mot, HORIZONTAL_ALIGNMENT_CENTER, W, 36, Color(Hud.IVOIRE, minf(1, _tm)))
