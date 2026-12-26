class_name HudVille extends Control
## L'écran quand on joue dehors, en boîte, chez les gens et en prison.
var jv: JeuVille
var infos: Array = []
var carton := {"t": 0.0}
var aide := {"t": 0.0}
var secousse := 0.0
var etoile := 0.0
var affiche := true
var noir := ColorRect.new()
var mini: CarteVille
var t := 0.0
func _init(v: JeuVille) -> void: jv = v
func _ready() -> void:
	Hud.polices(); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; mini = CarteVille.new(jv); add_child(mini); mini.anchor_top = 1; mini.anchor_bottom = 1; mini.offset_left = 40; mini.offset_top = -270; mini.offset_right = 360; mini.offset_bottom = -40
	var c := CanvasLayer.new(); c.layer = 7; add_child(c); noir.color = Color(0.01, 0.012, 0.02); noir.modulate.a = 0; noir.mouse_filter = MOUSE_FILTER_IGNORE; c.add_child(noir); noir.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func voile(a: float, d: float) -> void: var w := create_tween(); w.tween_property(noir, "modulate:a", a, d); await w.finished
func info(x: String, c := "") -> void:
	if infos and infos[-1].x == x: infos[-1].l = 5.0; return
	infos.append({"x": x, "c": c, "l": 6.0}); if infos.size() > 5: infos.pop_front()
func carte(h: String, n: String, s: String) -> void: carton = {"h": h, "n": n, "s": s, "t": 5.0}
func conseil(x: String, d := 8.0) -> void: aide = {"x": x, "t": d}
func _process(dt: float) -> void:
	t += dt; secousse = maxf(0, secousse - dt * 2); etoile = maxf(0, etoile - dt); carton.t = maxf(0, carton.t - dt); aide.t = maxf(0, aide.t - dt); for i in infos: i.l -= dt
	infos = infos.filter(func(i): return i.l > 0); var m = jv.etat != "menu" and affiche; visible = m; mini.visible = m and jv.piece == null; queue_redraw()
func _tx(f: Font, x: float, y: float, s: String, z: int, c := Hud.IVOIRE, al := 0, w := -1.0) -> float:
	var l := f.get_string_size(s, 0, -1, z).x; if w > 0 and l > w: z = int(z * w / l); l = w
	var p := Vector2(x - (l / 2 if al == 1 else (l if al == 2 else 0.0)), y); draw_string_outline(f, p, s, 0, -1, z, 7, Color(0, 0, 0, 0.55 * c.a)); draw_string(f, p, s, 0, -1, z, c); return l
func _barre(x: float, y: float, w: float, h: float, a: float, c: Color) -> void: draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.55)); draw_rect(Rect2(x, y, w * clampf(a, 0, 1), h), c)
func _draw() -> void:
	if not affiche: return
	var W := size.x; var H := size.y; var M := 44.0; var T1 := Hud.T1; var T2 := Hud.T2; var T3 := Hud.T3; var V = jv.V
	var y := 84.0; _tx(T1, W - M, y, Campagne.gros(V.prison.argent if V.prison else Campagne.C.argent), 54, Hud.OR, 2); y += 30
	if not V.prison and V.propre > 0: _tx(T3, W - M, y, "Propre : %s" % Campagne.gros(V.propre), 21, Color("a8d8a0"), 2); y += 28
	_tx(T2, W - M, y, "%s, %s" % [Empire.jour_nom().capitalize(), jv.heure_txt()], 23, Hud.IVOIRE, 2); y += 30
	if jv.vie.etoiles and jv.piece == null:
		for i in 5: _etoile(Vector2(W - M - 16 - i * 38, y + 12), 16.0, (Color("ff5a45") if fposmod(t * 3, 1) < 0.5 or not jv.vie.vus else Color("4a7dff")) if i < jv.vie.etoiles else Color(1, 1, 1, 0.16))
		y += 48; if not jv.vie.vus: _tx(T3, W - M, y, "Ils te cherchent encore", 19, Hud.IVOIRE, 2); _barre(W - M - 190, y + 8, 190, 5, 1.0 - jv.vie.cache / jv.vie.temps_fuite(), Hud.IVOIRE)
	if jv.piece == null: _tx(T3, 44, H - 284, jv.ville.quartier(jv.ici().x, jv.ici().z), 22, Hud.IVOIRE)
	# ce qu'on porte
	var x := 380.0 if jv.piece == null else 44.0; var yb := H - 44.0
	if V.prison: _prison(W, H)
	else:
		for d in V.sac: _tx(T3, x, yb, "%s : %d %s, %s" % [Empire.DROGUES[d].n, int(V.sac[d].g), Empire.DROGUES[d].u, Empire.qualite(V.sac[d].pur)], 21, Color(Empire.DROGUES[d].coul)); yb -= 27
		var po = jv.poids(); if po > 0 or jv.piece is Maison: _barre(x, yb - 12, 220, 7, po / jv.sac_max(), Hud.ROUGE if po > jv.sac_max() - 0.5 else Hud.IVOIRE); _tx(T3, x, yb - 20, "Sac  %.1f / %d kg" % [po, int(jv.sac_max())], 20); yb -= 50
	if jv.piece is Maison:
		_tx(T2, W / 2, 62, "Bruit", 20, Hud.IVOIRE, 1); _barre(W / 2 - 150, 74, 300, 9, jv.bruit / 60.0, Hud.ROUGE if jv.bruit > 42 else Hud.OR)
		if jv.alerte > 0: _tx(T1, W / 2, 142, "%d s" % ceili(jv.alerte), 50, Hud.ROUGE.lightened(0.2), 1); _tx(T3, W / 2, 168, "avant l’appel à la police" if jv.reveil else "avant l’alarme", 20, Hud.IVOIRE, 1)
		elif jv.alerte == -2.0: _tx(T1, W / 2, 142, "La police est en route : sors", 42, Hud.ROUGE.lightened(0.2), 1)
	if jv.auto: var a = jv.auto; _tx(T1, W - M, H - 74, "%d" % int(a.kmh()), 84, Hud.IVOIRE, 2); _tx(T3, W - M, H - 46, "km/h", 22, Hud.IVOIRE, 2); _tx(T3, W - M - 170, H - 46, Auto.CAT[a.modele][0], 22, Hud.OR, 2); _barre(W - M - 330, H - 34, 330, 5, a.etat, Hud.ROUGE if a.etat < 0.35 else Hud.OR)
	if jv.vie.prise > 0 and jv.piece == null: _tx(T1, W / 2, H * 0.36, "Ils vont t’arrêter", 46, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 170, H * 0.36 + 18, 340, 9, jv.vie.prise, Hud.ROUGE)
	# l'action sous la main, et la voiture
	var yy := H * 0.70
	if jv.act: var tx: String = jv.act.t; _touche(W / 2, yy, "E", tx, jv.tenu / jv.act.dur if jv.act.dur > 0 else 0.0); yy += 56
	if jv.auto == null and jv.piece == null and is_instance_valid(jv.cible) and jv.cible and jv.cible.modele != "police": _touche(W / 2, yy, "F", ("Monter : " if jv.a_soi(jv.cible) else "Voler : ") + Auto.CAT[jv.cible.modele][0], jv.vole / jv.duree_serrure(jv.cible) if jv.vole > 0 else 0.0)
	y = 150.0; for i in infos: _tx(T2, 44, y, i.x, 25, Color({"or": Hud.OR, "bad": Hud.ROUGE.lightened(0.3), "aide": Color("a9d2ff")}.get(i.c, Hud.IVOIRE), clampf(i.l, 0, 1)), 0, W * 0.55); y += 34
	if carton.t > 0: var a := clampf(minf(carton.t, 5.0 - carton.t) * 2, 0, 1); _tx(T4_(), W / 2, H * 0.24, carton.h, 32, Color(Hud.OR, a), 1); _tx(T1, W / 2, H * 0.24 + 66, carton.n, 70, Color(Hud.IVOIRE, a), 1, W * 0.8); _tx(T3, W / 2, H * 0.24 + 104, carton.s, 25, Color(Hud.IVOIRE, a * 0.9), 1, W * 0.8)
	if aide.t > 0: var a := clampf(aide.t * 2, 0, 1); var l := minf(W * 0.7, T3.get_string_size(aide.x, 0, -1, 25).x + 60); draw_rect(Rect2(W / 2 - l / 2, H - 128, l, 50), Color(0.02, 0.03, 0.06, 0.8 * a)); _tx(T3, W / 2, H - 95, aide.x, 25, Color(Hud.IVOIRE, a), 1, l - 40)
	if jv.gps != null and jv.piece == null: _repere(jv.gps, "%d m" % int(jv.ici().distance_to(jv.gps)), Hud.OR); if jv.ici().distance_to(jv.gps) < 12: jv.gps = null
	if jv.piece == null: for k in jv.ville.lieux: if CarteVille.ICONES.has(k): var p: Vector3 = jv.ville.lieux[k].porte; if p.distance_to(jv.ici()) < 70: _repere(p + Vector3.UP * 2.6, CarteVille.nom(k), Color(CarteVille.ICONES[k][1]))
	if jv.piece == null: for k in Empire.POINTS: if jv.point(k).distance_to(jv.ici()) < 70: _repere(jv.point(k) + Vector3.UP * 2.3, Empire.POINTS[k].n, Color("8fd06a"))
	if jv.detenu: for q in jv.detenu.reperes(): _repere(q[0], q[1], q[2])
func T4_() -> Font: return Hud.T4
func _touche(x: float, y: float, k: String, tx: String, a: float) -> void:
	var l := Hud.T2.get_string_size(tx, 0, -1, 27).x + 74; draw_rect(Rect2(x - l / 2, y - 24, l, 46), Color(0.02, 0.03, 0.06, 0.82)); if a > 0: draw_rect(Rect2(x - l / 2, y - 24, l * clampf(a, 0, 1), 46), Color(Hud.OR, 0.45))
	draw_rect(Rect2(x - l / 2 + 8, y - 16, 32, 30), Hud.IVOIRE); draw_string(Hud.T2, Vector2(x - l / 2 + 8, y + 8), k, HORIZONTAL_ALIGNMENT_CENTER, 32, 24, Color("10131f")); draw_string(Hud.T2, Vector2(x - l / 2 + 52, y + 8), tx, 0, -1, 27, Hud.IVOIRE)
func _repere(p: Vector3, tx: String, c: Color) -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null or cam.is_position_behind(p): return
	var q := cam.unproject_position(p); if q.x < 0 or q.y < 0 or q.x > size.x or q.y > size.y: return
	draw_colored_polygon(PackedVector2Array([q + Vector2(0, -7), q + Vector2(7, 0), q + Vector2(0, 7), q + Vector2(-7, 0)]), c); _tx(Hud.T2, q.x, q.y - 14, tx, 20, c.lerp(Color.WHITE, 0.4), 1)
func _etoile(c: Vector2, r: float, col: Color) -> void:
	var P := PackedVector2Array(); for i in 10: var a := -PI / 2 + i * PI / 5; P.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(P, col)
func _prison(W: float, H: float) -> void:
	var P: Dictionary = jv.V.prison; var T = jv.detenu.T; _tx(Hud.T2, 44, 62, "%d jour%s à faire" % [P.reste, "s" if P.reste > 1 else ""], 27, Hud.OR); _tx(Hud.T3, 44, 92, "Au cachot encore %d h" % ceili(P.cachot) if P.cachot > 0 else Taule.MOMENTS[T.moment()], 21)
	var y := H - 150.0; for q in [["Soupçons", P.soupcon, Hud.ROUGE], ["Tension", P.tension, Color("f0a050")], ["Réputation", P.rep, Hud.OR]]: _tx(Hud.T3, 44, y, q[0], 20); _barre(150, y - 10, 170, 8, q[1] / 100.0, q[2]); y += 28
	_tx(Hud.T3, 44, y + 6, "Sur toi : %d / %d pochons" % [Taule.nb(P.poche), Taule.POCHE], 21); if P.alerte > 0: _tx(Hud.T1, W / 2, 100, "Fouille ! Cache tout", 54, Hud.ROUGE.lightened(0.2), 1); _barre(W / 2 - 200, 116, 400, 9, P.alerte / 0.42, Hud.ROUGE)
	_tx(Hud.T3, W - 44, H - 44, "T : appeler l’avocat (%s)" % Campagne.eur(Empire.honoraires()), 21, Color(Hud.IVOIRE, 0.85), 2); if jv.detenu.jauge != null: jv.detenu.dessiner(self, W, H)
