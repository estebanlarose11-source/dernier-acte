class_name SortiePrison extends CanvasLayer
## Le début d'une carrière : la porte de la prison, la Twingo, la route jusqu'à Valmère, et le studio. Au volant, la première cassette de son père (textes et voix : scenes.py, FILM). Une touche la passe.
const MARCHE := 1.25
const MINI := [6.5, 5.0, 4.5, 5.0, 7.5, 6.0, 5.0, 5.5, 5.0, 5.5, 6.0]      # ce que dure chaque plan au moins ; avec une phrase, le temps de la dire
var jv: JeuVille; var cam := Camera3D.new(); var moi: Perso; var a: Auto
var F: Array = Cinema.J().film; var n_ := -1; var duree := 5.0; var muet := false; var nom := Label.new(); var mots := Label.new()      # n_ : où l’on en est dans F ; plan : ce qu’on voit
var plan := -1; var x := 0.0; var t := 0.0
var adire := []; var pret := false; var _att := 0.0; var _bon := 0; var _im := 0      # comme dans cinema.gd : la voix attend l’image
var voile := ColorRect.new(); var bandes := []; var passer := Label.new(); var titre := Label.new()
var p0 := Vector3.ZERO; var c0 := 0.0          # la place de la Twingo devant le studio
var mp := Vector3.ZERO; var mc := 0.0; var mv := 0.0     # celui qui marche
var R: Array = []; var ri := 0.0                 # la route suivie, et où l'on en est (en mètres)
var _f := false

func _init(v: JeuVille) -> void: jv = v; layer = 4
func _ready() -> void:
	Hud.polices(); jv.etat = "noir"; jv.hud.affiche = false; jv.j.corps.visible = false; cam.far = 6500; cam.near = 0.1; add_child(cam); cam.make_current()
	var h := Tenues.de({"tenue": "rue", "masque": "cagoules", "g": 0}, Reseau.moi_i, Reglages.v.get("femme", false), Allure.moi()); moi = Perso.new(h[0]); Tenues.teindre(moi, h[0], h[1]); moi.equiper(null); jv.add_child(moi)
	a = jv.mienne; if a: p0 = a.position; c0 = a.cap
	voile.color = Color.BLACK; voile.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(voile)
	for i in 2: var b := ColorRect.new(); b.color = Color.BLACK; add_child(b); bandes.append(b)
	for q in [[passer, 22, Hud.T2, "Espace : passer"], [titre, 120, Hud.T1, ""], [nom, 24, Hud.T4, ""], [mots, 31, Hud.T3, ""]]:
		var l: Label = q[0]; l.text = q[3]; l.add_theme_font_override("font", q[2]); l.add_theme_font_size_override("font_size", q[1]); l.add_theme_color_override("font_color", Color(1, 0.96, 0.88)); add_child(l); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.modulate.a = 0.0
	var lo := TextureRect.new(); lo.texture = load("res://assets/ui/logo.webp"); lo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; lo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; lo.set_anchors_preset(Control.PRESET_CENTER); lo.offset_left = -330; lo.offset_right = 330; lo.offset_top = -330; lo.offset_bottom = 330; lo.mouse_filter = Control.MOUSE_FILTER_IGNORE; titre.add_child(lo)
	for l in [nom, mots]: l.modulate.a = 1.0; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85)); l.add_theme_constant_override("outline_size", 7)
	nom.add_theme_color_override("font_color", Hud.OR)
	for c in get_children(): if c is Control: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jv.sons.musique("planque"); _suivant()
func _unhandled_input(e: InputEvent) -> void:
	if t > 0.6 and ((e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed) or (e is InputEventJoypadButton and e.pressed)): get_viewport().set_input_as_handled(); finir()
func _process(dt: float) -> void:
	if _f: return
	var boite := jv.get_parent(); if boite and boite.get_parent() and boite.get_parent().get("occupe") == true: return   # le carton de chargement est encore là
	if not pret:
		_att += dt; _bon = _bon + 1 if dt < 0.06 else 0; avancer(0.0); voile.color.a = 1.0; nom.visible = false; mots.visible = false
		if _att > 0.3 and _bon >= 5 or _att > 4.0: pret = true
		return
	_im += 1; t += minf(dt, 0.05); x += minf(dt, 0.25 if adire.is_empty() else 0.05); avancer(minf(dt, 0.05))
	if adire and not _f and (x > (0.9 if n_ == 0 else 0.15) and _im > 2 and dt < 0.06 or x > 1.5): jv.sons.dire(adire[0], adire[1]); adire = []      # le plan est chargé et visible : on parle
## aller tout de suite à un plan (captures)
func montrer(n: int, x0: float) -> void:
	n_ = n - 1; muet = true; _suivant(); while x < x0: x += 0.033; avancer(0.033)
func avancer(dt: float) -> void:
	if x >= duree:
		if n_ + 1 >= F.size(): finir(); return
		_suivant()
	var fin_: bool = n_ == F.size() - 1; var e: float = x / duree; call("_p%d" % plan, e, dt)
	if moi.visible: moi.vivre({"x": mp.x, "y": mp.y, "z": mp.z, "yaw": mc, "an": "walk" if mv > 0.1 else "idle", "mv": mv}, dt, false)
	if jv.piece == null: jv.vie.moi = cam.global_position; jv.vie.auto = a; if plan in [4, 5, 6]: jv.vie.pas(dt)
	var s: float = duree; var fondu := 1.6 if plan == 0 else 0.45
	voile.color.a = maxf(1.0 - x / fondu, 0.0 if fin_ else 1.0 - (s - x) / 0.45); jv.sons._process(0.0)
	var v := get_viewport().get_visible_rect().size; var h := v.y * 0.105; if fin_: h *= 1.0 - smoothstep(0.72, 1.0, e)
	bandes[0].size = Vector2(v.x, h); bandes[1].position = Vector2(0, v.y - h); bandes[1].size = Vector2(v.x, h); passer.position = Vector2(v.x - 260, 14); passer.modulate.a = 0.55 if t > 1.5 else 0.0
	nom.size = Vector2(v.x, 30); nom.position = Vector2(0, v.y - h - 122); mots.size = Vector2(minf(1100, v.x * 0.8), 80); mots.position = Vector2((v.x - mots.size.x) / 2, v.y - h - 92); nom.visible = mots.text != "" and x < duree - 0.35; mots.visible = nom.visible
	titre.size = Vector2(v.x, 160); titre.position = Vector2(0, v.y * 0.5 - 90); titre.modulate.a = smoothstep(0.8, 2.0, x) * (1.0 - smoothstep(4.6, 5.8, x)) if plan == 4 else 0.0
func _suivant() -> void:
	n_ += 1; var q: Array = F[n_]; plan = q[0]; x = 0.0; mv = 0.0; nom.text = {"Aldo": "Ton père"}.get(q[1], q[1]); mots.text = q[2]; var son := 0.0; jv.sons.voix.stop()
	if q[2] != "" and not muet: if n_ == 3: jv.sons.jouer("clic")
	adire = []; _im = 0
	if q[2] != "" and not muet: adire = [q[1], q[2]]; son = jv.sons.longueur(q[1], q[2]) + (0.9 if n_ == 0 else 0.15)
	duree = maxf(MINI[plan], son + 0.7 if son > 0.0 else 1.2 + q[2].length() * 0.06)
	call("_d%d" % plan); if jv.piece == null: jv.ville.autour(cam.global_position)
func _oeil(p: Vector3, vers: Vector3, f := 50.0) -> void: cam.fov = f; if p.distance_to(vers) > 0.1: cam.look_at_from_position(p, vers)
func _g(q: Vector3) -> Vector3: var p := jv.geole.monde(q); return p
func _pied(dt: float, v := MARCHE) -> void: mv = v; mp += Vector3(sin(mc), 0, cos(mc)) * v * dt; if jv.piece == null: mp.y = Ville.sol(mp.x, mp.z)
func _debout(p: Vector3, vers: Vector3) -> void: mp = p; mp.y = Ville.sol(p.x, p.z); mc = atan2(vers.x - p.x, vers.z - p.z); moi.visible = true
const PZ := Geole.Z
# 0 : la grande porte de la prison, il sort, tout petit
func _d0() -> void: _debout(_g(Vector3(-5.2, 0, PZ + 4.1)), _g(Vector3(-5.2, 0, PZ + 30))); if a: a.poser(_sol(_g(Vector3(-1.5, 0, PZ + 19.0))), jv.geole.rotation.y + PI / 2)
func _p0(e: float, dt: float) -> void: _pied(dt if x > 1.4 else 0.0, MARCHE if x > 1.4 else 0.0); _oeil(_g(Vector3(lerpf(-19, -14.5, e), lerpf(6.2, 3.4, e), PZ + lerpf(26, 21, e))), _g(Vector3(-3.0, 3.6, PZ + 2)), 52)
# 1 : de face, il marche vers la liberté
func _d1() -> void: _debout(_g(Vector3(-5.2, 0, PZ + 8.5)), _g(Vector3(-3.4, 0, PZ + 18)))
func _p1(_e: float, dt: float) -> void: _pied(dt); var f := Vector3(sin(mc), 0, cos(mc)); _oeil(mp + f * 2.3 + Vector3(f.z, 0, -f.x) * 0.55 + Vector3.UP * 1.5, mp + Vector3.UP * 1.52, 42)
# 2 : la Twingo l'attend sur le parking
func _d2() -> void: _debout(_g(Vector3(-3.4, 0, PZ + 8.0)), _g(Vector3(-0.6, 0, PZ + 17.0)))
func _p2(e: float, dt: float) -> void: _pied(dt); _oeil(_g(Vector3(lerpf(4.6, 3.6, e), 1.25, PZ + lerpf(23.4, 22.8, e))), _g(Vector3(-1.7, 1.15, PZ + 15.5)), 50)
# 3 : la route de campagne
func _route(n: String, de: float) -> void: R = Dehors.D.routes[n].p.duplicate(); R.reverse(); ri = de
func _sur_route(d: float) -> Array:
	var s := d
	for i in R.size() - 1:
		var A := Vector3(R[i][0], R[i][1], R[i][2]); var B := Vector3(R[i + 1][0], R[i + 1][1], R[i + 1][2]); var l := A.distance_to(B)
		if s <= l: var f := (B - A) / l; var p := A + f * s + Vector3(-f.z, 0, f.x).normalized() * 1.9; return [_sol(p), atan2(f.x, f.z), f]
		s -= l
	return [_sol(Vector3(R[-1][0], R[-1][1], R[-1][2])), 0.0, Vector3.FORWARD]
func _sol(p: Vector3) -> Vector3: p.y = Ville.sol(p.x, p.z) + 0.02; return p
func _rouler(v: float, dt: float) -> void:
	ri += v * dt; if a == null: return
	var q := _sur_route(ri); a.suivre(q[0], lerp_angle(a.cap, q[1], minf(1.0, dt * 5.0)) if dt > 0 and x > 0.1 else q[1], v, dt)
func _d3() -> void: moi.visible = false; _route("ouest", 300.0); _rouler(0.0, 0.0)
func _p3(e: float, dt: float) -> void:
	_rouler(24.0, dt); var q := _sur_route(360.0); var f: Vector3 = q[2]; var c: Vector3 = q[0] + Vector3(f.z, 0, -f.x) * 9.5; c.y = maxf(c.y, Ville.sol(c.x, c.z)) + 1.5; _oeil(c, (a.position if a else q[0]) + Vector3.UP * 0.9, lerpf(38, 46, e))
# 8 : on roule à côté de la Twingo
func _deja() -> void: moi.visible = false; if R.is_empty(): _d3(); ri = 420.0 # une image prise toute seule : la voiture roule déjà
func _d8() -> void: _deja()
func _flanc() -> Array: var f := Vector3(sin(a.cap), 0, cos(a.cap)) if a else Vector3.BACK; return [a.position if a else _sur_route(ri)[0], f, Vector3(f.z, 0, -f.x)]
func _haut(p: Vector3, h: float) -> Vector3: p.y = maxf(p.y, Ville.sol(p.x, p.z) + h); return p
func _p8(e: float, dt: float) -> void: _rouler(21.0, dt); var q := _flanc(); _oeil(_haut(q[0] + q[2] * lerpf(4.4, 3.5, e) + q[1] * lerpf(2.4, 0.6, e) + Vector3.UP * 1.25, 0.7), q[0] + Vector3.UP * 0.95, 40)
# 9 : devant, le pare-brise
func _d9() -> void: _deja()
func _p9(e: float, dt: float) -> void: _rouler(21.0, dt); var q := _flanc(); _oeil(_haut(q[0] + q[1] * lerpf(8.5, 5.6, e) + q[2] * 1.7 + Vector3.UP * 1.35, 0.6), q[0] + Vector3.UP * 1.0, 34)
# 10 : de haut, toute petite dans le paysage
func _d10() -> void: _deja()
func _p10(e: float, dt: float) -> void: _rouler(21.0, dt); var q := _flanc(); _oeil(_haut(q[0] - q[1] * lerpf(16, 26, e) + q[2] * lerpf(9, 15, e) + Vector3.UP * lerpf(7, 15, e), 3.0), q[0] + q[1] * 14.0, 50)
# 4 : la ville au bout de la route, et le titre
func _d4() -> void:
	_route("ouest", 0.0); var l := 0.0; for i in R.size() - 1: l += Vector3(R[i][0], R[i][1], R[i][2]).distance_to(Vector3(R[i + 1][0], R[i + 1][1], R[i + 1][2]))
	ri = l - 170.0; _rouler(0.0, 0.0)
func _p4(e: float, dt: float) -> void: _rouler(22.0, dt); var q := _sur_route(ri); var f: Vector3 = q[2]; _oeil(q[0] - f * lerpf(9, 26, e) + Vector3.UP * lerpf(2.6, 17.0, smoothstep(0, 1, e)), q[0] + f * 60.0 + Vector3.UP * lerpf(4, 20, e), 58)
# 5 : la rue du studio
func _d5() -> void: ri = 62.0; _p5(0.0, 0.0)
func _p5(_e: float, dt: float) -> void:
	if a == null: return
	ri = maxf(0.0, ri - dt * clampf(ri * 0.55, 1.2, 13.0)); var f := Vector3(sin(c0), 0, cos(c0)); var g := (jv.ville.lieux.b_studio.porte as Vector3) - p0; g -= f * g.dot(f); g = g.normalized()
	a.suivre(_sol(p0 - f * ri - g * 2.4 * smoothstep(3.0, 14.0, ri)), c0, clampf(ri * 0.55, 0.0, 13.0), dt); _oeil(p0 + f * 9.0 + g * 1.6 + Vector3.UP * 1.45, a.position + Vector3.UP * 1.0, 44)
# 6 : la porte
func _d6() -> void:
	if a: a.poser(p0, c0)
	var o: Dictionary = jv.ville.lieux.b_studio; _debout(o.porte + o.dir * 3.0 + Vector3(o.dir.z, 0, -o.dir.x) * 4.2, o.porte)
func _p6(e: float, dt: float) -> void: var o: Dictionary = jv.ville.lieux.b_studio; _pied(dt if mp.distance_to(o.porte) > 1.1 else 0.0, MARCHE if mp.distance_to(o.porte) > 1.1 else 0.0); _oeil(_sol(o.porte + o.dir * 2.5 + Vector3(-o.dir.z, 0, o.dir.x) * lerpf(6.4, 5.2, e)) + Vector3.UP * 1.55, o.porte + o.dir * 0.9 + Vector3.UP * lerpf(2.6, 1.5, smoothstep(0, 1, e)), 54)
# 7 : chez soi, puis dans les yeux du joueur
func _d7() -> void: _chez(); var L := jv.piece; mp = L.o + Vector3(0, 0, (L as Logis).L / 2 - 0.55); mc = PI
func _p7(e: float, dt: float) -> void:
	var L := jv.piece as Logis; var but: float = L.o.z + L.pts.entree.z; var m := mp.z > but; _pied(dt if m else 0.0, 0.9 if m else 0.0); jv.j.lacet = PI; jv.j.image(0.0); cam.make_current(); jv.j.corps.visible = false
	var A := Transform3D(Basis.IDENTITY, L.o + Vector3(-L.W / 2 + 0.7, 1.9, -L.L / 2 + 1.0)).looking_at(L.o + Vector3(0.4, 1.0, L.L / 2 - 1.4)); var k := smoothstep(0.55, 1.0, e); cam.global_transform = A.interpolate_with(jv.j.cam.global_transform, k); cam.fov = lerpf(64, jv.j.cam.fov, k); if k > 0.85 and not jv.j.tiers: moi.visible = false

func _chez() -> void:
	moi.visible = true
	if a: a.poser(p0, c0)
	if jv.piece == null: jv.foyer._dedans("b_studio", false)
func finir() -> void:
	if _f: return
	_f = true; _chez(); moi.queue_free(); jv.j.poser(jv.piece.o + (jv.piece as Logis).pts.entree, PI); jv.vie.auto = null; jv.j.corps.visible = true; jv.j.cam.make_current(); jv.hud.affiche = true; jv.etat = "pied"; jv.capturer(true); jv._bienvenue(); queue_free()
