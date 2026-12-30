class_name Causerie extends Node
## Parler à quelqu'un : la caméra vient sur lui, il se tourne vers toi et parle avec les mains ; tes réponses sont à l'écran pendant ce temps.
## Lancée par MenuVille._face dès qu'une personne est devant toi. L'affichage est dans `montrer` ; le personnage dans Perso.cause.
const LOIN := 3.6              # au-delà, personne n'est « en face »
var jv: JeuVille
var chose: Node3D               # pas une personne mais un objet (une voiture) : la caméra vient en tourner autour
var n: Perso                   # celui à qui on parle
var t := 0.0
var _yaw := 0.0
var _cote := 1.0
var _k0 := Transform3D.IDENTITY
var _fov0 := 72.0
var _corps := true
var lum := OmniLight3D.new()
var _plan := 0
var _tp := 0.0
var _seul := false
var _rot := 0.0
var _clip := ""
func _init(v: JeuVille) -> void: jv = v; name = "Causerie"; lum.top_level = true; lum.omni_range = 3.2; lum.light_energy = 0.0; lum.shadow_enabled = false; add_child(lum)
func active() -> bool: return regarde() or n != null and is_instance_valid(n) and n.is_inside_tree()
func regarde() -> bool: return chose != null and is_instance_valid(chose) and chose.is_inside_tree()
static func devant(jv_: JeuVille) -> Perso:   # la personne la plus en face
	var b: Perso = null; var bd := 1e9; var o: Vector3 = jv_.j.position; var f: Vector3 = jv_.j.avant()
	for p: Perso in jv_.get_tree().get_nodes_in_group("perso"):
		if p == jv_.j.corps or not p.is_visible_in_tree() or p.etat == "lie": continue
		var d: Vector3 = p.global_position - o; if absf(d.y) > 1.2: continue
		d.y = 0; var l: float = d.length(); if l > LOIN or l < 0.2: continue
		var e: float = l * (1.6 - d.normalized().dot(f)); if e < bd: bd = e; b = p
	return b
func commencer() -> void:
	if active() or jv.auto or jv.passe >= 0: return
	n = devant(jv); if n == null: return
	_seul = n.ap.callback_mode_process != AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; _rot = n.rotation.y; _clip = n.ap.current_animation; if _seul: n.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL   # il vivait sa vie tout seul
	t = 0.0; _plan = 0; _tp = 0.0; _yaw = n.global_rotation.y; _k0 = jv.j.cam.global_transform; _fov0 = jv.j.cam.fov; _corps = jv.j.corps.visible if jv.j.corps else false; var d: Vector3 = n.global_position - jv.j.position; jv.j.lacet = atan2(d.x, d.z); jv.j.cap = jv.j.lacet
	var r := Vector3(-d.z, 0, d.x).normalized(); _cote = 1.0; var q := PhysicsRayQueryParameters3D.create(tete(), tete() - d.normalized() * 1.5 + r * 1.0, 1 | 64); if n.get_world_3d().direct_space_state.intersect_ray(q): _cote = -1.0
func observer(o: Node3D) -> void:
	if active() or jv.passe >= 0 or o == null: return
	chose = o; t = 0.0; _k0 = jv.j.cam.global_transform; _fov0 = jv.j.cam.fov; _corps = jv.j.corps.visible if jv.j.corps else false; var d: Vector3 = jv.j.position - o.global_position; var f := o.global_basis.z; if f.dot(d) < 0: f = -f
	_yaw = atan2(f.x, f.z); _haut = 0.30; var mieux := -9.0   # du côté de l'allée, devant ou derrière ; ailleurs si une voiture voisine la cache
	for ht in [0.30, 0.52, 0.80]:
		for i in 24: var a := atan2(f.x, f.z) + i * TAU / 24; var no := 9.0; for e in [-0.5, -0.25, 0.0, 0.25, 0.5]: no = minf(no, _degage(a + e, ht)); no -= absf(wrapf(a - atan2(f.x, f.z), -PI, PI)) * 0.10 + (ht - 0.30) * 0.7; if no > mieux: mieux = no; _yaw = a; _haut = ht
func finir() -> void:
	if chose:
		if regarde(): jv.j.revenir(_k0, _fov0)
		if jv.j.corps: jv.j.corps.visible = _corps
		chose = null; return
	if n == null: return
	if active() and _seul:
		n.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE; n.rotation.y = _rot; n.etat = ""; n._fondu = 0.0; if _clip: n.ap.play(_clip); n.ap.speed_scale = 1.0
	if active(): n.cause = {}; jv.j.revenir(_k0, _fov0)
	if jv.j.corps: jv.j.corps.visible = _corps
	n = null; lum.light_energy = 0.0
func suite() -> void: _tp = 0.0; _plan += 1   # une nouvelle réplique : la caméra change un peu de place
func tete() -> Vector3: return (n.sq.global_transform * n.sq.get_bone_global_pose(n.os.Head)).origin + Vector3.UP * 0.06
var _haut := 0.30
func _place(a: float) -> Vector3: return Vector3(sin(a), _haut, cos(a)) * 4.7
## de 0 (caché) à 1 (bien dégagé) : ce qu'on voit de la voiture depuis cet angle
func _degage(a: float, ht: float) -> float:
	var o := chose.global_position + Vector3.UP * 0.62; var c := o + Vector3(sin(a), ht, cos(a)) * 4.7; var e := chose.get_world_3d().direct_space_state; var non: Array[RID] = []; if chose is CollisionObject3D: non.append(chose.get_rid())
	var h := e.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 0.4, c, 17, non)); var s := PhysicsShapeQueryParameters3D.new(); var b := SphereShape3D.new(); b.radius = 0.55; s.shape = b; s.transform.origin = c; s.collision_mask = 16; s.exclude = non
	return (1.0 if h.is_empty() else (h.position as Vector3).distance_to(o) / 5.6) - (0.4 if e.intersect_shape(s, 1).size() else 0.0)
func _tourner(dt: float) -> void:
	t += dt; var o := chose.global_position + Vector3.UP * 0.62; var a := _yaw + sin(t * 0.16) * 0.55; var c := o + _place(a); var h := chose.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.2, c + Vector3.UP * 0.4, 1)); if h: c = (o + Vector3.UP * 1.2).lerp(h.position, 0.9)
	var K := Transform3D(Basis.IDENTITY, c).looking_at(o); K.basis = Basis(Vector3.UP, 0.10) * K.basis; var w := smoothstep(0.0, 1.0, clampf(t / 0.7, 0, 1)); jv.j.cam.global_transform = _k0.interpolate_with(K, w) if w < 1.0 else K; jv.j.cam.fov = lerpf(_fov0, 46.0, w)
	if jv.j.corps: jv.j.corps.visible = false
func pas(dt: float, fige: bool) -> void:
	if chose: if regarde(): _tourner(dt); return
	if chose: chose = null; return
	if not active(): n = null; return
	t += dt; _tp += dt; var moi: Vector3 = jv.j.position; var d: Vector3 = moi - n.global_position; d.y = 0; _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1 - exp(-dt * 5.0)); var parle: bool = jv.sons.parle > 0.05 or _tp < _lit
	n.cause = {"yaw": _yaw - (n.get_parent() as Node3D).global_rotation.y if n.get_parent() is Node3D else _yaw, "an": "parle" if parle else "ecoute", "vers": moi + Vector3.UP * 1.6}; if fige or _seul: n.vivre(n.vu.duplicate() if n.vu else {"x": n.position.x, "y": n.position.y, "z": n.position.z, "yaw": _yaw, "an": "idle", "mv": 0.0}, dt, false)
	if jv.j.corps: jv.j.corps.visible = false
	var f := d.normalized() if d.length() > 0.1 else Vector3(sin(_yaw), 0, cos(_yaw)); var r := Vector3(f.z, 0, -f.x) * _cote; var te := tete(); var P: Array = [[1.30, 0.52, 0.02, 36.0], [0.98, 0.34, -0.03, 34.0], [1.75, 0.80, 0.08, 38.0]][_plan % 3]; var u := 1.0 - exp(-_tp * 0.35)
	var c: Vector3 = te + f * (P[0] - 0.14 * u) + r * (P[1] + 0.05 * u) + Vector3.UP * P[2]; var q := PhysicsRayQueryParameters3D.create(te, c, 1 | 64); var h := n.get_world_3d().direct_space_state.intersect_ray(q); if h: c = te.lerp(h.position, 0.85)
	var K := Transform3D(Basis.IDENTITY, c).looking_at(te + Vector3.DOWN * 0.07); K.basis = Basis(Vector3.UP, 0.20) * K.basis; var w := smoothstep(0.0, 1.0, clampf(t / 0.55, 0, 1)); jv.j.cam.global_transform = _k0.interpolate_with(K, w) if w < 1.0 else K; jv.j.cam.fov = lerpf(_fov0, P[3] - 1.5 * u, w)
	var v: float = jv.ville.nuit if jv.piece == null else 0.8; lum.global_position = te + f * 1.5 - r * 1.1 + Vector3.UP * 0.5; lum.light_color = Color(1.0, 0.88, 0.74); lum.light_energy = lerpf(0.0, 0.05 + 0.17 * v, w)
var _lit := 0.0

# ───── à l'écran
static func _degrade(a: Vector2, b: Vector2, c0: Color, c1: Color) -> GradientTexture2D:
	var g := Gradient.new(); g.set_color(0, c0); g.set_color(1, c1); var x := GradientTexture2D.new(); x.gradient = g; x.width = 128; x.height = 128; x.fill_from = a; x.fill_to = b; return x
## L : [[réponse, détail, geste, possible, danger], …] ; rend les boutons
func montrer(m: MenuVille, qui: String, sous: String, dit: String, L: Array, barre: float, c: Color, neuf: bool) -> Array:
	var B := []; var R := m.racine; var H := 74.0
	for i in 2:   # les bandes de cinéma
		var z := ColorRect.new(); z.color = Color.BLACK; z.mouse_filter = Control.MOUSE_FILTER_IGNORE; R.add_child(z); z.anchor_right = 1; z.anchor_top = i; z.anchor_bottom = i; z.offset_top = -H if i else 0.0; z.offset_bottom = 0.0 if i else H
		if neuf: z.pivot_offset = Vector2(0, H if i else 0.0); z.scale.y = 0.0; z.create_tween().tween_property(z, "scale:y", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for q in [[0.0, 0.62, 1.0, 1.0, Vector2(0, 0), Vector2(0, 1), Color(0, 0, 0, 0), Color(0, 0, 0, 0.78)], [0.52, 0.0, 1.0, 1.0, Vector2(0, 0), Vector2(1, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.62)]]:
		var z := TextureRect.new(); z.texture = _degrade(q[4], q[5], q[6], q[7]); z.stretch_mode = TextureRect.STRETCH_SCALE; z.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; z.mouse_filter = Control.MOUSE_FILTER_IGNORE; R.add_child(z); R.move_child(z, 0); z.anchor_left = q[0]; z.anchor_top = q[1]; z.anchor_right = q[2]; z.anchor_bottom = q[3]
	# ce qu'il dit
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; R.add_child(v); v.anchor_top = 1; v.anchor_bottom = 1; v.anchor_right = 0.60; v.offset_left = 84; v.offset_bottom = -H - 34; v.offset_top = -H - 34; v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); v.add_child(h); m._txt(h, qui.to_upper(), 40, Hud.T1, c); if sous: var s := m._txt(h, sous, 19, null, Color(Hud.IVOIRE, 0.62)); s.size_flags_vertical = Control.SIZE_SHRINK_END; s.add_theme_constant_override("line_spacing", 0)
	var txt := dit.replace("« ", "").replace(" »", "").replace("«", "").replace("»", ""); if "«" in dit: m._entendre(dit)
	var l := m._txt(v, txt, 31, Hud.T3, Color.WHITE, 40); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); l.add_theme_constant_override("shadow_offset_y", 2); l.add_theme_constant_override("shadow_outline_size", 6)
	_lit = maxf(jv.sons.parle, 0.6 + txt.length() * 0.045); if neuf or txt != _txt: l.visible_ratio = 0.0; l.create_tween().tween_property(l, "visible_ratio", 1.0, _lit * 0.85); _txt = txt; suite()
	if barre >= 0: var j := Control.new(); j.custom_minimum_size = Vector2(260, 12); v.add_child(j); for q in [[Color(1, 1, 1, 0.16), 260.0], [c, 260.0 * clampf(barre, 0, 1)]]: var z := ColorRect.new(); z.color = q[0]; z.position.y = 8; z.size = Vector2(q[1], 4); j.add_child(z)
	# les chiffres utiles, dans un coin
	var I: Array = m.infos.duplicate(); I.append(["En poche", Campagne.gros(Campagne.C.argent if not jv.detenu else jv.detenu.T.P.argent)]); var ho := HBoxContainer.new(); ho.add_theme_constant_override("separation", 34); ho.alignment = BoxContainer.ALIGNMENT_END; R.add_child(ho); ho.anchor_right = 1; ho.offset_left = 60; ho.offset_right = -60; ho.offset_top = 12; ho.offset_bottom = 62
	for q in I: var b := VBoxContainer.new(); b.add_theme_constant_override("separation", -5); ho.add_child(b); m._txt(b, q[0], 15, null, Color(Hud.IVOIRE, 0.55)); m._txt(b, str(q[1]), 24, Hud.T2, Hud.ROUGE if q.size() > 2 and q[2] else Hud.IVOIRE)
	# tes réponses
	var g := VBoxContainer.new(); g.add_theme_constant_override("separation", 7); R.add_child(g); g.anchor_left = 1; g.anchor_right = 1; g.anchor_top = 1; g.anchor_bottom = 1; g.offset_left = -590; g.offset_right = -64; g.offset_top = -H - 34; g.offset_bottom = -H - 34; g.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for i in L.size():
		var q: Array = L[i]; var dg: bool = q.size() > 4 and q[4]; var ok: bool = q[3] if q.size() > 3 else true; var b := Button.new(); b.disabled = not ok; b.custom_minimum_size = Vector2(526, 58 if q[1] else 46); b.add_theme_stylebox_override("normal", _ligne(Color(0.03, 0.03, 0.035, 0.62), Color(1, 1, 1, 0.0))); b.add_theme_stylebox_override("hover", _ligne(Color(1, 1, 1, 0.17), Hud.ROUGE if dg else Hud.OR)); b.add_theme_stylebox_override("focus", _ligne(Color(1, 1, 1, 0.12), Hud.ROUGE if dg else Hud.OR)); b.add_theme_stylebox_override("pressed", _ligne(Color(Hud.OR, 0.45), Hud.OR)); b.add_theme_stylebox_override("disabled", _ligne(Color(0.03, 0.03, 0.035, 0.40), Color(1, 1, 1, 0.0))); g.add_child(b)
		var x := HBoxContainer.new(); x.add_theme_constant_override("separation", 16); x.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(x); x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); x.offset_left = 18; x.offset_right = -16; x.modulate.a = 1.0 if ok else 0.38
		var k := m._txt(x, str(i + 1), 18, Hud.T2, Color(Hud.IVOIRE, 0.9)); k.custom_minimum_size = Vector2(26, 26); k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; k.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var ks := StyleBoxFlat.new(); ks.bg_color = Color(1, 1, 1, 0.10); ks.border_color = Color(1, 1, 1, 0.45); ks.set_border_width_all(1); ks.set_corner_radius_all(5); k.add_theme_stylebox_override("normal", ks)
		var y := VBoxContainer.new(); y.add_theme_constant_override("separation", -4); y.alignment = BoxContainer.ALIGNMENT_CENTER; x.add_child(y); m._txt(y, q[0], 23, Hud.T2, Hud.ROUGE.lightened(0.25) if dg else Hud.IVOIRE); if q[1]: m._txt(y, q[1], 17, null, Color(Hud.IVOIRE, 0.62))
		b.mouse_entered.connect(func(): if not b.disabled: b.create_tween().tween_property(x, "offset_left", 28.0, 0.12)); b.mouse_exited.connect(func(): b.create_tween().tween_property(x, "offset_left", 18.0, 0.12))
		b.pressed.connect(func(): jv.sons.jouer("clic"); q[2].call()); B.append(b)
		if neuf: b.modulate.a = 0.0; var tw := b.create_tween(); tw.tween_interval(0.30 + 0.06 * i); tw.tween_property(b, "modulate:a", 1.0, 0.18)
	if m.fermable: var a := m._txt(R, "Échap  s’en aller", 16, null, Color(Hud.IVOIRE, 0.5)); a.anchor_left = 1; a.anchor_right = 1; a.anchor_top = 1; a.anchor_bottom = 1; a.offset_left = -260; a.offset_right = -64; a.offset_top = -48; a.offset_bottom = -20; a.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return B
var _txt := ""
static func _ligne(c: Color, bord: Color) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(4); s.border_width_left = 4; s.border_color = bord; return s
