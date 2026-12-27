class_name Detenu extends Node3D
## Jouer en prison : la cellule et ses cachettes, le colis, la balance, les sachets, les ventes de cellule en cellule et dans la cour, les fouilles.
## Règles dans Taule, décor dans Prison.
var jv: JeuVille
var P: Prison
var T: Taule
var gars := {}                  # nom -> {n: Perso, but, yaw, ch}
var gardes: Array = []
var jauge = null                # la pesée en cours : {d, a, v, z}
var tele := false
var colis: MeshInstance3D
var racket := {}
var der_moment := ""
var _t := 0.0
func _init(v: JeuVille, p: Prison) -> void: jv = v; P = p
func _ready() -> void:
	P.claque.connect(_claque); T = Taule.new(jv.V.prison); T.qui = Progression.moi(); T.evt.connect(_evt); P.montrer(T.P); position = Vector3.ZERO
	for q in Taule.GARS: var n := Perso.new(q[1]); n.equiper(null); P.add_child(n); var c := Prison.centre(q[5]); gars[q[0]] = {"n": n, "x": c.x, "y": c.y, "z": c.z, "yaw": randf() * TAU, "but": c, "t": randf() * 6.0, "c": q[5], "an": ""}
	for i in 3: var n := Perso.new(["Security_Male_01", "Security_Female_01", "Security_Male_01"][i]); n.equiper(null); P.add_child(n); var z: Vector3 = [Vector3(-12, 0, 0), Vector3(14, 0, 1.4), Vector3(12, 0, 44)][i]; gardes.append({"n": n, "x": z.x, "y": 0.0, "z": z.z, "yaw": 0.0, "but": z, "t": 0.0, "cour": i == 2})
	if not jv.V.vu.has("taule"): jv.V.vu.taule = 1; jv.hud.conseil("Décroche le téléphone mural pour commander un colis. T : l’avocat, à tout moment.", 12.0)
func moi() -> Vector3: return jv.j.position - P.o
func en_cour() -> bool: return moi().z > 30
var _bruits := 12.0
func _claque(ou: Vector3) -> void:   # les portes roulent l'une après l'autre, au bout du couloir
	if ou.distance_to(jv.j.position) < 26: get_tree().create_timer(randf() * 0.7).timeout.connect(func(): if is_instance_valid(jv): jv.sons.jouer("cellule", ou, -5.0, 0.12))
func _ambiance(dt: float) -> void:
	_bruits -= dt; if _bruits <= 0 and not en_cour(): _bruits = randf_range(14, 34); jv.sons.jouer("cellule", jv.j.position + Vector3(-22 if moi().x > 0 else 22, 2, 0), -10.0, 0.2)
	for q in gardes:
		if q.cour != en_cour(): continue
		q.cles = q.get("cles", 2.0) - dt; if q.cles <= 0: q.cles = randf_range(3.5, 8.0); jv.sons.jouer("cles", q.n.global_position + Vector3.UP, -3.0, 0.12)
	jv.sons.boucle("foule", 0.0 if der_moment == "nuit" else (0.10 if en_cour() else 0.055), null, dt)
func pas(dt: float, dh: float) -> void:
	_ambiance(dt)
	T.avancer(dh); _t += dt; var o := T.ouvertes(); for i in P.portes: P.porte(i, o, dt)
	var m := T.moment(); if m != der_moment:
		if der_moment != "": jv.sons.jouer("sonnerie"); jv.sons.jouer("barr"); jv.dire(Taule.MOMENTS[m], "aide")
		der_moment = m
		if m == "nuit" and moi().distance_to(P.pts.arrivee) > 3.0: jv.noir(func(): jv.j.poser(P.o + P.pts.arrivee, PI)); jv.dire("Un surveillant te raccompagne en cellule", "aide")
	if en_cour() and not T.cour_ouverte(): jv.noir(func(): jv.j.poser(P.o + Vector3(17.5, 0, 0), -PI / 2)); jv.dire("Fin de la promenade", "aide")
	jv.monde.environment = jv.ville.env if en_cour() else P.env; P.soleil.light_energy = 2.2 if en_cour() else 0.0; P.env.ambient_light_energy = 0.85 if en_cour() else (0.42 if m != "nuit" else 0.22)
	for k in gars: _vivre(gars[k], dt, false, k)
	for q in gardes: _vivre(q, dt, true, "")
	if jauge: jauge.a += dt * jauge.v; if jauge.a > 1.0 or jauge.a < 0.0: jauge.v = -jauge.v; jauge.a = clampf(jauge.a, 0, 1)
	if T.finie(): jv.liberer(false); return
	var r := T.racket(); if r: racket = r; jv.ouvrir("caid", r)
func _vivre(q: Dictionary, dt: float, garde: bool, nom: String) -> void:
	q.t -= dt; var cour := T.cour_ouverte()
	if garde and q.t <= 0: q.t = randf_range(5, 12); q.but = Vector3(randf_range(-12, 12), 0, randf_range(42, 60)) if q.cour else Vector3(randf_range(-18, 7), 0, randf_range(-0.9, 1.6))
	elif not garde and q.t <= 0:
		q.t = randf_range(8, 22); var dehors: bool = cour and q.c % 3 != 0; var haut: bool = q.c >= 20
		if dehors:
			q.but = Vector3(randf_range(-13, 13), 0, randf_range(43, 65))
			if q.z < 30: q.x = q.but.x; q.z = 41.5; q.y = 0.0
		elif q.z > 30 or not T.ouvertes(): var c := Prison.centre(q.c); q.x = c.x; q.y = c.y; q.z = c.z; q.but = c
		elif haut: var s := Prison.seuil(q.c); q.but = s if randf() < 0.6 else Prison.centre(q.c)
		else: q.but = Vector3(Prison.seuil(q.c).x + randf_range(-0.2, 0.2), 0, signf(Prison.seuil(q.c).z) * randf_range(1.6, 2.4)) if randf() < 0.65 else Prison.centre(q.c)
	var p := Vector3(q.x, q.y, q.z); var b: Vector3 = q.but
	# passer par la porte de sa cellule
	if not garde and q.z < 30 and signf(p.z) == signf(b.z) and (absf(p.z) > 4.05) != (absf(b.z) > 4.05): var s := Prison.seuil(q.c); if absf(p.x - s.x) > 0.25: b = Vector3(s.x, p.y, p.z)
	var d := b - p; d.y = 0; var l := d.length(); var mv := 0.0; var pres := Vector3(q.x, q.y, q.z).distance_to(moi()) < 2.0
	if l > 0.25 and not pres: mv = 1.15; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 6)); p += d / l * mv * dt; q.x = p.x; q.z = p.z
	elif pres: q.yaw = lerp_angle(q.yaw, atan2(moi().x - q.x, moi().z - q.z), 1 - exp(-dt * 5))
	var loin := Vector2(q.x - moi().x, q.z - moi().z).length(); q.n.visible = loin < 45 or en_cour() == (q.z > 30); if not q.n.visible: return
	var an = "lie" if nom and T.P.gars[nom].ko > 0 else ("" if garde or pres or mv > 0 else ["", "talk", "phone"][(hash(nom) + int(_t / 14.0)) % 3]); q.n.vivre({"x": q.x, "y": q.y, "z": q.z, "yaw": q.yaw, "an": "" if an == "phone" and not nom in ["Doc"] else an, "mv": mv}, dt, loin > 22)

# ───── gestes
func actions(p: Vector3) -> Array:
	var L := []; var q := p - P.o; var D: Dictionary = T.P; var A = JeuVille._a
	if jauge: return [A.call("peser", "Arrêter l’aiguille", 0.0, 0.0, _pese)]
	var ici := func(k: String, r := 1.25) -> float: var z: Vector3 = P.pts[k]; var e := Vector2(z.x - q.x, z.z - q.z).length() + absf(z.y - q.y - 1.0) * 0.12; return e if e < r and absf(q.y) < 1.5 else 99.0
	var e: float = ici.call("table", 1.35)
	if e < 99:
		var pese = D.vrac.keys(); var dose = D.doses.keys()
		if D.colis != null and D.colis.la and D.colis.voie != "mur": pass
		if dose and D.sachets > 0: L.append(A.call("emb", "Emballer %s (%d sachets)" % [Empire.DROGUES[dose[0]].n.to_lower(), D.sachets], e, 1.6 * T.duree(), _emballer.bind(dose[0])))
		elif dose: L.append(A.call("sach", "Plus de sachets : en racheter 20 pour 15 €", e, 0.5, func(): jv.dire("20 sachets" if T.acheter_sachets() else "Il te faut 15 €", "aide")))
		elif pese: L.append(A.call("pese", "Peser %s : encore %d" % [Empire.DROGUES[pese[0]].n.to_lower(), int(D.vrac[pese[0]].g)], e, 0.3, _balance.bind(pese[0])))
		elif Taule.nb(D.pochons): L.append(A.call("poche", "Mettre dans tes poches (%d prêts)" % Taule.nb(D.pochons), e, 0.5, func(): var n := T.empocher(); jv.dire("%d pochons sur toi" % n, "or"); P.montrer(T.P)))
	for c in Taule.CACHETTES:
		e = ici.call(c, 1.4); if e > 90: continue
		var n: int = Taule.nb(D.caches[c]); if Taule.nb(D.pochons) + Taule.nb(D.poche) > 0 and n < Taule.CACHETTES[c].max: L.append(A.call("c_" + c, "Cacher %s (%d / %d)" % [Taule.CACHETTES[c].n.to_lower(), n, Taule.CACHETTES[c].max], e, Taule.CACHETTES[c].dur, func(): T.vider_poche(); T.cacher(c); jv.sons.jouer("zip"); P.montrer(T.P)))
		elif n: L.append(A.call("s_" + c, "Reprendre %d pochons" % n, e, Taule.CACHETTES[c].dur * 0.6, func(): T.sortir(c); T.empocher(); jv.sons.jouer("sac"); P.montrer(T.P)))
	e = ici.call("tel"); if e < 99: L.append(A.call("tel", "Téléphoner", e, 0.3, func(): jv.ouvrir("colis")))
	e = ici.call("tele", 1.6); if e < 99: L.append(A.call("tele", "Éteindre la télé" if tele else "Allumer la télé", e + 0.5, 0.2, func(): tele = not tele; P.television(tele)))
	e = ici.call("dormir", 1.5); if e < 99: L.append(A.call("dormir", "Dormir jusqu’à %s" % ("7 h" if jv.V.heure < 6.5 or jv.V.heure > 17 else "la promenade, 14 h" if jv.V.heure < 13.5 else "demain, 7 h"), e + 0.35, 1.0, _dormir))
	e = ici.call("lavabo"); if e < 99 and not L: L.append(A.call("lav", "Se passer de l’eau sur le visage", e, 0.6, func(): jv.sons.jouer("eau"); T.P.tension = maxf(0, T.P.tension - 2)))
	if D.colis != null and D.colis.la: var z: Vector3 = P.pts.mur if D.colis.voie == "mur" else P.pts.porte; if Vector2(z.x - q.x, z.z - q.z).length() < 1.5: L.append(A.call("colis", "Ramasser le colis", 0.0, 0.8, func(): T.ouvrir_colis(); jv.sons.jouer("sac"); jv.dire("Pose-toi à la table pour le peser", "or"); P.montrer(T.P)))
	if absf(q.x - 18.4) < 1.6 and absf(q.z) < 2.6 and q.y < 1 and q.z > -30: L.append(A.call("cour", "Sortir dans la cour" if T.cour_ouverte() else "La cour ouvre de 14 h à 17 h", 0.4, 0.5, _cour))
	if en_cour() and q.distance_to(P.pts.retour) < 2.2: L.append(A.call("retour", "Rentrer", 0.4, 0.4, func(): jv.noir(func(): jv.j.poser(P.o + Vector3(17.5, 0, 0), -PI / 2))))
	for k in gars: var g: Dictionary = gars[k]; var d := Vector3(g.x, g.y, g.z).distance_to(q); if d < 2.0 and T.P.gars[k].ko <= 0: L.append(A.call("g_" + k, "Parler à " + k, d * 0.6, 0.25, func(): jv.ouvrir("gars", k)))
	return L
func _cour() -> void:
	if not T.cour_ouverte(): return
	var r := T.palper(); if r.pris: jv.dire("Palpation à la porte : %d pochons saisis" % r.pris, "bad")
	jv.noir(func(): jv.j.poser(P.o + P.pts.retour + Vector3(0, 0, 1.2), 0.0))
func _dormir() -> void:
	var a: float = [7.0, 14.0][int(jv.V.heure >= 6.5 and jv.V.heure < 13.5)]; var d := fposmod(a - jv.V.heure, 24.0); jv.noir(func(): _passer(d), 0.6)
func _passer(d: float) -> void:
	# par petits bouts : le colis, la fouille, les coins dehors, tout avance
	while d > 0 and jv.detenu: var x := minf(d, 0.25); d -= x; Empire.avancer(x); T.avancer(x)
	if T.moment() != der_moment: der_moment = T.moment()
	P.montrer(T.P); jv.garder()
func _balance(d: String) -> void: jauge = {"d": d, "a": 0.0, "v": 0.85 + 0.25 * randf(), "z": randf_range(0.35, 0.72)}
func _pese() -> void:
	var j: Dictionary = jauge; jauge = null; var e := absf(j.a - j.z); var juste := clampf(1.0 - maxf(0, e - 0.03) / 0.3, 0.1, 1.0); var n := T.peser(j.d, juste); jv.sons.jouer("ok" if juste > 0.8 else "clic"); jv.dire("%d doses, %s" % [n, "au milligramme" if juste > 0.92 else ("correct" if juste > 0.6 else "à peu près")], "or" if juste > 0.6 else "bad"); P.montrer(T.P)
func _emballer(d: String) -> void: var n := T.emballer(d); jv.sons.jouer("zip"); jv.dire("%d pochons prêts" % n, "or"); P.montrer(T.P)
func dessiner(h: HudVille, W: float, H: float) -> void:
	var x := W / 2 - 220; var y := H * 0.58; draw_jauge(h, x, y)
func draw_jauge(h: HudVille, x: float, y: float) -> void:
	h._tx(Hud.T2, x + 220, y - 18, "Arrête l’aiguille dans le vert", 24, Hud.IVOIRE, 1); h.draw_rect(Rect2(x, y, 440, 26), Color(0, 0, 0, 0.7)); h.draw_rect(Rect2(x + (jauge.z - 0.13) * 440, y, 0.26 * 440, 26), Color(0.8, 0.7, 0.2, 0.5)); h.draw_rect(Rect2(x + (jauge.z - 0.04) * 440, y, 0.08 * 440, 26), Color(0.3, 0.85, 0.4, 0.85)); h.draw_rect(Rect2(x + jauge.a * 440 - 2, y - 6, 4, 38), Color.WHITE)
func reperes() -> Array:
	var L := []; var D: Dictionary = T.P; if D.colis != null and D.colis.la: L.append([P.o + (P.pts.mur if D.colis.voie == "mur" else P.pts.porte) + Vector3.UP * 0.4, "Colis", Hud.OR])
	for k in gars: var g: Dictionary = gars[k]; var p := P.o + Vector3(g.x, g.y + 2.0, g.z); if p.distance_to(jv.j.position) < 9 and absf(g.y - moi().y) < 2 and (absf(g.z) < 4.1 or g.z > 30 or absf(g.x - moi().x) < 2.2): L.append([p, k, Color("a9d2ff") if D.gars[k].ko <= 0 else Color(1, 1, 1, 0.4)])
	if absf(moi().x - Prison.centre(4).x) > 3 and not en_cour(): L.append([P.o + Prison.seuil(4) + Vector3.UP * 2.3, "Ta cellule", Hud.OR]); L.append([P.o + Vector3(18.8, 1.8, 0), "La cour", Color("8fd06a")])
	return L
func _evt(n: String, d: Variant) -> void:
	match n:
		"info": jv.dire(d[0], d[1])
		"colis":
			if colis: colis.queue_free(); colis = null
			if d: colis = MeshInstance3D.new(); colis.mesh = Maison.mesh("cardboard_box_01"); colis.scale = Vector3.ONE * 0.55; colis.position = P.pts.mur if d.voie == "mur" else P.pts.porte + Vector3(0.1, -0.1, -0.35); P.add_child(colis)
		"fouille": jv.sons.jouer("sting"); jv.sons.jouer("barr"); jv.dire("Fouille de l’étage ! Cache tout avant qu’ils arrivent", "bad")
		"fouillee": jv.sons.jouer("coffre"); jv.dire("Fouille : rien trouvé" if d.pris == 0 and d.vrac <= 0 else "Fouille : %d pochons saisis, un jour de plus%s" % [d.pris, ", et six heures de cachot" if T.P.cachot > 0 else ""], "aide" if d.pris == 0 and d.vrac <= 0 else "bad"); P.montrer(T.P)
