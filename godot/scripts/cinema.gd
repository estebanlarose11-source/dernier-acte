class_name Cinema extends CanvasLayer
## Une scène parlée du mode histoire, tournée dans la ville : décors réels, vrais personnages, voix, bandes noires. Le scénario est dans data/scenes.json (tools/art/scenes.py).
## Entrée ou clic : phrase suivante. Espace : passer la scène. À la fin, choix() si la mission demande de décider.
const TETE := {"pixel": "Meshy_Female_Pixel", "falco": "Meshy_Male_Falco", "fennec": "Meshy_Male_Fennec", "vasseur": "Meshy_Male_Vasseur", "keller": "Meshy_Female_Keller", "sorel": "Meshy_Female_Sorel", "lina": "Meshy_Female_Lina", "loup": "Male_Adult_10", "tarek": "Meshy_Male_Tarek", "borgne": "Meshy_Male_Borgne", "sacha": "Meshy_Male_Sacha", "comptable": "Business_Male_02"}
const DIT := {"moi": "Toi", "pixel": "Pixel", "falco": "Falco", "fennec": "Fennec", "vasseur": "Vasseur", "keller": "Keller", "sorel": "Madame Sorel", "lina": "Lina", "tarek": "Tarek", "borgne": "Le Borgne", "loup": "Un Loup", "sacha": "Sacha", "comptable": "Le comptable"}      # qui parle → son nom à l’écran
static var _j := {}
static func J() -> Dictionary:
	if _j.is_empty(): _j = JSON.parse_string(FileAccess.get_file_as_string("res://data/scenes.json"))
	return _j
var jv; var D: Dictionary; var apres: Callable; var cam := Camera3D.new()
var O := Vector3.ZERO; var B := Basis.IDENTITY          # le repère de la scène : x le long de la façade, z vers la rue
var G := {}                    # clé -> {n: Perso, p, yaw, va, an}
var A: Array = []; var lum := OmniLight3D.new(); var lum2 := OmniLight3D.new()
var plan := -1; var x := 0.0; var duree := 3.0; var t := 0.0; var fini := false; var P: Array = []
var bandes: Array = []; var voile := ColorRect.new(); var nom_ := Label.new(); var mots := Label.new(); var aide := Label.new(); var boite: VBoxContainer
var invite := []      # chez un ami : [modèle, couleur, nom, femme] de celui qui mène l’histoire
var adire := []; var pret := false; var _att := 0.0; var _bon := 0      # la phrase à dire dès que l’image est là ; la scène est-elle chargée et fluide
var h0 := 0.0; var ch: Array = []; var chf: Callable; var cote := 1.0; var muet := false; var c0 := Transform3D.IDENTITY

func _init(j, id: String, f: Callable) -> void: jv = j; D = J().scenes[id]; apres = f; layer = 4; name = "Cinema"
static func ou(jv_, k: String) -> Array:   # [où, vers où regarde la façade]
	match k:
		"chez": k = "planque" if Empire.abri() else Immo.chez()
		"geole": var g: Dictionary = jv_.geole.porte(); return [g.porte, g.dir]
		"sommet": var s: Array = Dehors.D.plats.sommet; return [Vector3(s[0], s[1], s[2] + 20.0), Vector3(0, 0, 1)]
	var o: Dictionary = jv_.ville.lieux[k]; return [o.porte, o.dir]
func w(px: float, z: float, h := 0.0) -> Vector3: var q := O + B * Vector3(px, 0, z); q.y = Ville.sol(q.x, q.z) + h; return q
static func vrai(si: String) -> bool:   # ce que tu as décidé avant change la scène
	match si:
		"merci": return Missions.choix("a5") != "b"
		"defi": return Missions.choix("a5") == "b"
		"brule": return Missions.choix("c2") != "b"
		"garde": return Missions.choix("c2") == "b"
		"borgne_la": return Missions.choix("b4") != "b"
		"borgne_part": return Missions.choix("b4") == "b"
		"sacha_la": return Missions.choix("c4") != "b"
		"sacha_part": return Missions.choix("c4") == "b"
		"sorel_la": return Missions.choix("d4") != "b"
		"sorel_part": return Missions.choix("d4") == "b"
		"fennec_ami": return Histoire.souvenir("fennec").x > 12
		"fennec_non": return Histoire.souvenir("fennec").x <= 12
		"tous": return vrai("borgne_la") and vrai("sacha_la") and vrai("sorel_la")
	return true
func _ready() -> void:
	Hud.polices(); var q := ou(jv, D.ou); O = q[0]; B = Basis(Vector3(q[1].z, 0, -q[1].x), Vector3.UP, q[1])
	jv.etat = "noir"; jv.hud.affiche = false; jv.j.corps.visible = false; jv.act = null; h0 = jv.V.heure; if not Reseau.a_plusieurs(): jv.ville.regler_heure(D.get("h", h0))
	cam.near = 0.08; cam.far = 6500; add_child(cam); cam.make_current(); jv.sons.cam = cam; jv.sons.musique(D.get("mus", "infiltration"))
	for k in D.gens:
		var g: Array = D.gens[k]; if g.size() > 3 and not vrai(g[3]): continue
		var n: Perso
		if k == "moi":
			var mo: String = invite[0] if invite else jv.j.corps.modele; n = Perso.new(mo); Tenues.teindre(n, mo, invite[1] if invite else str(jv.j.corps.get_meta("coul", "")))
		else: n = Perso.new(TETE[k])
		if k in D.get("habits", {}): Tenues.teindre(n, TETE[k], D.habits[k])      # une tenue pour cette scène seulement
		n.equiper(null); jv.add_child(n); G[k] = {"n": n, "p": w(g[0], g[1]), "yaw": 0.0, "va": null, "an": "", "mv": 0.0}
	for k in G: var c = D.gens[k][2]; G[k].yaw = _vers(G[k].p, G[c].p) if c is String and G.has(c) else atan2(B.z.x, B.z.z) + deg_to_rad(float(c) if not c is String else 0.0); G[k].face = c if c is String and G.has(c) else ""
	for a in D.get("autos", []): var v := Auto.new(a[0], Color(a[4])) if a[4] else Auto.new(a[0]); jv.add_child(v); var p := w(a[1], a[2], 0.02); _degager(p, 4.5); v.poser(p, atan2(B.z.x, B.z.z) + deg_to_rad(a[3])); v.eclairer(jv.ville.nuit > 0.4); A.append(v); if a[0] == "police": v.sirene = true
	for l in [lum, lum2]: l.omni_range = 7.0; l.shadow_enabled = false; l.light_specular = 0.3; add_child(l)
	for k in G: _degager(G[k].p, 2.0)
	jv.vie.moi = O; if jv.piece == null: jv.ville.autour(O)
	for i in 2: var b := ColorRect.new(); b.color = Color.BLACK; add_child(b); bandes.append(b)
	voile.color = Color.BLACK; voile.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(voile)
	for q2 in [[nom_, 24, Hud.T4, Hud.OR], [mots, 31, Hud.T3, Color(1, 0.98, 0.93)], [aide, 19, Hud.T3, Color(1, 1, 1, 0.5)]]:
		var l: Label = q2[0]; l.add_theme_font_override("font", q2[2]); l.add_theme_font_size_override("font_size", q2[1]); l.add_theme_color_override("font_color", q2[3]); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85)); l.add_theme_constant_override("outline_size", 7); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; add_child(l)
	aide.text = "Entrée : suite   ·   Espace : passer"
	for c in get_children(): if c is Control: c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	P = D.plans.filter(func(z): return z.size() < 5 or vrai(z[4].get("si", ""))); suivant()
## personne d'autre dans le champ : les passants et les voitures garées juste là s'en vont
var _caches: Array = []
func _champ() -> void:      # un passant qui arrive entre la caméra et les acteurs ne se voit pas
	for q in jv.vie.gens:
		if not is_instance_valid(q.n): continue
		var p: Vector3 = q.n.position; var loin := p.distance_to(cam.global_position) > 3.5
		if loin: for k in G: if p.distance_to(G[k].p) < 5.0: loin = false; break
		if not loin and q.n.visible:
			q.n.visible = false; if not _caches.has(q.n): _caches.append(q.n)
		elif loin and _caches.has(q.n): q.n.visible = true; _caches.erase(q.n)
func _degager(p: Vector3, r: float) -> void:
	for q in jv.vie.gens.duplicate(): if q.n.position.distance_to(p) < r + 1.5 and not q.has("clan"): jv.vie._ranger(q)
	for k in jv.vie.garees.keys(): var a = jv.vie.garees[k]; if is_instance_valid(a) and a.position.distance_to(p) < r + 1.0: a.queue_free(); jv.vie.garees.erase(k); jv.vie.parties[k] = true
static func _vers(a: Vector3, b: Vector3) -> float: return atan2(b.x - a.x, b.z - a.z)
func suivant() -> void:
	plan += 1; x = 0.0
	if plan >= P.size():
		if chf.is_valid(): _montrer_choix()
		else: finir()
		return
	var q: Array = P[plan]; var o: Dictionary = q[4] if q.size() > 4 else {}; var son := 0.0
	nom_.text = {"Aldo": "Ton père"}.get(q[2], q[2]) if q[2] != "Toi" else (invite[2] if invite else Reglages.pseudo()); mots.text = q[3]; nom_.visible = q[3] != ""; jv.sons.voix.stop()
	adire = []
	if q[3] != "" and not muet: adire = [_voix(q[2]), q[3]]; son = jv.sons.longueur(adire[0], adire[1])
	duree = o.get("d", maxf(son + 0.55, 1.6 + q[3].length() * 0.055) if q[3] != "" else 2.5)
	for k in G:
		G[k].an = ""
		if plan > 0 and G[k].va != null: G[k].p = G[k].va; G[k].va = null
	for k in o.get("an", {}): if G.has(k): G[k].an = o.an[k]
	for k in o.get("va", {}): if G.has(k): G[k].va = w(o.va[k][0], o.va[k][1])
	cote = -cote; c0 = _cadre(q[0], q[1], 0.0)[0]
func _voix(q: String) -> String:   # au téléphone ou en face, ce n'est pas le même enregistrement
	if q == "Toi": return "Toi_f" if (invite[3] if invite else Reglages.v.get("femme", false)) else "Toi"
	if q == "Pixel" and G.has("pixel"): return "Pixel_la"
	return "Lina_tel" if q == "Lina" and not G.has("lina") else q
func parle() -> String:
	if plan >= P.size() or P[plan][3] == "" or x > duree - 0.5: return ""
	for k in DIT: if DIT[k] == P[plan][2] and G.has(k): return k
	return ""
func _process(dt: float) -> void:
	if fini: return
	var m = jv.get_parent().get_parent() if jv.get_parent() else null; if m and m.get("occupe") == true: return
	if not pret:      # derrière le noir, tout se charge et se dessine une fois ; la voix et l’image partent ensemble, quand l’ordinateur suit
		_att += dt; _bon = _bon + 1 if dt < 0.06 else 0; avancer(0.0); voile.color.a = 1.0; nom_.modulate.a = 0.0; mots.modulate.a = 0.0
		if _att > 0.3 and _bon >= 5 or _att > 4.0: pret = true; x = -0.45; nom_.modulate.a = 1.0; mots.modulate.a = 1.0
		return
	t += minf(dt, 0.05); x += minf(dt, 0.25 if adire.is_empty() else 0.05); avancer(minf(dt, 0.05))      # une fois la phrase lancée, l’image suit le temps de la voix
	if adire and x >= 0.0: jv.sons.dire(adire[0], adire[1]); adire = []
	if x >= duree and boite == null: suivant()
func avancer(dt: float) -> void:
	var k_ := parle()
	for k in G:
		var g: Dictionary = G[k]; var an: String = g.an; g.mv = 0.0
		if g.va != null:
			var d: Vector3 = g.va - g.p; d.y = 0; var l := d.length()
			if l > 0.06: g.mv = 1.35; g.p += d / l * minf(l, 1.35 * dt); g.p.y = Ville.sol(g.p.x, g.p.z); g.yaw = lerp_angle(g.yaw, atan2(d.x, d.z), minf(1, dt * 6))
			else: g.va = null
		elif g.face != "": g.yaw = lerp_angle(g.yaw, _vers(g.p, G[g.face].p), minf(1, dt * 3.5))
		if an == "" and g.mv == 0.0: an = "parle" if k == k_ else "idle"
		g.n.vivre({"x": g.p.x, "y": g.p.y, "z": g.p.z, "yaw": g.yaw, "an": "walk" if g.mv > 0 else an, "mv": g.mv}, dt, false)
	for a in A: a.gyro(t)
	jv.vie.moi = O; jv.vie.auto = null; jv.vie.pas(dt); _champ()
	if plan < P.size(): var c := _cadre(P[plan][0], P[plan][1], maxf(0.0, x) / duree); cam.global_transform = c[0]; cam.fov = c[1]; nom_.visible = x >= 0.0 and mots.text != ""; mots.visible = x >= 0.0
	var f := cam.global_basis; var nu: float = jv.ville.nuit; lum.position = cam.global_position + f.x * 1.1 + f.y * 0.5; lum.light_color = Color(1, 0.86, 0.68); lum.light_energy = lerpf(0.6, 1.5, nu); lum2.position = cam.global_position - f.x * 1.6 - f.z * 3.4 + Vector3.UP * 0.6; lum2.light_color = Color(0.55, 0.72, 1.0); lum2.light_energy = 0.9 * nu
	var v := get_viewport().get_visible_rect().size; var h := v.y * 0.115; var s := duree; var ferme := plan >= P.size() - 1 and not chf.is_valid()
	bandes[0].size = Vector2(v.x, h); bandes[1].position = Vector2(0, v.y - h); bandes[1].size = Vector2(v.x, h)
	voile.color.a = maxf(1.0 - t / 0.9, clampf(1.0 - (s - x) / 0.5, 0, 1) if ferme else 0.0)
	nom_.size = Vector2(v.x, 30); nom_.position = Vector2(0, v.y - h - 116); mots.size = Vector2(minf(1100, v.x * 0.8), 80); mots.position = Vector2((v.x - mots.size.x) / 2, v.y - h - 84); aide.size = Vector2(420, 26); aide.position = Vector2(v.x - 430, h - 36); aide.modulate.a = 0.0 if boite else clampf(t - 1.0, 0, 1)

# ───── les cadres
func _tete(k: String) -> Vector3: var g: Dictionary = G[k]; var i: int = g.n.sq.find_bone("Bip01 Head"); return (g.n.sq.global_transform * g.n.sq.get_bone_global_pose(i)).origin + Vector3.UP * 0.05 if i >= 0 and g.n.is_inside_tree() else g.p + Vector3.UP * 1.62
func _autre(k: String) -> String:
	if G[k].face != "": return G[k].face
	for z in G: if z != k and G[z].face == k: return z
	return ""
func _cadre(c: String, k: String, e: float) -> Array:   # [place de la caméra, ouverture]
	if not G.has(k): k = G.keys()[0]
	var g: Dictionary = G[k]; var u := smoothstep(0.0, 1.0, e); var y: float = g.p.y; var f := Vector3(sin(g.yaw), 0, cos(g.yaw)); var r := Vector3(f.z, 0, -f.x); var a := _autre(k); if a != "": var d: Vector3 = G[a].p - g.p; d.y = 0; if d.length() > 0.2: f = d.normalized(); r = Vector3(f.z, 0, -f.x)
	if r.dot(B.z) < 0: r = -r     # toujours du côté de la rue
	var te: Vector3 = Vector3(g.p.x, y + 1.60, g.p.z); if c in ["gros", "epaule", "face", "bas"] and x > 0.15: te = Vector3(g.p.x, _tete(k).y, g.p.z)
	var p := te; var v := te; var o := 40.0
	match c:
		"gros": p = te + f * (0.98 - 0.10 * u) + r * 0.42 + Vector3.UP * 0.02; v = te + Vector3.DOWN * 0.03; o = 37.0
		"face": p = te + f * (1.75 - 0.2 * u) + r * 0.55; v = te + Vector3.DOWN * 0.10; o = 40.0
		"bas": p = te + f * (1.9 - 0.25 * u) + r * 0.9 + Vector3.DOWN * 0.85; v = te + Vector3.DOWN * 0.12; o = 44.0
		"epaule":
			var q: Vector3 = G[a].p if a != "" else g.p + f * 1.7; p = Vector3(q.x, y, q.z) + f * 0.62 + r * (0.46 + 0.05 * u) + Vector3.UP * 1.66; v = te + Vector3.DOWN * 0.10 + r * 0.05; o = 36.0
		"large": var q: Vector3 = G[a].p if a != "" else g.p + f; var m: Vector3 = (g.p + q) / 2; var l: float = maxf(g.p.distance_to(q), 1.8); p = m + r * (l * 0.9 + 1.7) + f * lerpf(-0.45, 0.35, u) + Vector3.UP * 1.45; v = m + Vector3.UP * 1.25; o = 46.0
		"dos": p = te - f * (2.3 + 0.5 * u) + r * 0.6 + Vector3.UP * 0.18; v = te + f * 8.0 + Vector3.DOWN * 0.3; o = 52.0
		"loin": var q: Vector3 = G[a].p if a != "" else g.p; var m: Vector3 = (g.p + q) / 2; p = m + B.z * 13.0 + B.x * lerpf(3.0, 1.4, u) + Vector3.UP * 1.6; v = m + Vector3.UP * 1.25; o = 13.0
		"groupe": p = g.p + B.z * lerpf(3.9, 3.3, u) + B.x * lerpf(-1.7, -0.9, u) + Vector3.UP * 1.75; v = g.p + Vector3.UP * 1.15; o = 62.0      # tout le monde, depuis le trottoir : rien ne passe devant
		"haut": p = g.p + B.z * lerpf(9.5, 6.4, u) + B.x * lerpf(5.4, 3.2, u) + Vector3.UP * lerpf(6.2, 2.5, u); v = g.p + Vector3.UP * 1.25; o = 48.0
	if p.distance_to(v) < 0.05: p += B.z
	if cam.attributes == null: var at := CameraAttributesPractical.new(); at.dof_blur_near_distance = 1.5; at.dof_blur_near_transition = 0.5; at.dof_blur_amount = 0.09; cam.attributes = at
	(cam.attributes as CameraAttributesPractical).dof_blur_near_enabled = c == "epaule"      # comme au cinéma : l’épaule au premier plan est floue, le visage reste net
	if is_inside_tree():   # un poteau, un arbre, un mur : on s'approche
		var z := PhysicsRayQueryParameters3D.create(v, p, 1 | 64); z.hit_back_faces = false; var hit := cam.get_world_3d().direct_space_state.intersect_ray(z); if hit and not c in ["dos"]: p = v.lerp(p, maxf(0.35, v.distance_to(hit.position) / v.distance_to(p) * 0.9))
	p.y = maxf(p.y, Ville.sol(p.x, p.z) + 0.25); return [Transform3D(Basis.IDENTITY, p).looking_at(v), o]

# ───── les réponses
func choisir(L: Array, f: Callable) -> void: ch = L; chf = f
func _montrer_choix() -> void:
	if boite: return
	plan = P.size() - 1; x = 0.0; duree = 1e9; nom_.visible = false; mots.text = ""; aide.modulate.a = 0.0; boite = VBoxContainer.new(); boite.add_theme_constant_override("separation", 10); add_child(boite); var th := Theme.new(); Menus.styles(th); boite.theme = th
	for i in ch.size():
		var b := Button.new(); b.text = "%d    %s\n        %s" % [i + 1, ch[i][0], ch[i][1]]; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(700, 74); b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", 23); b.disabled = ch[i].size() > 3 and not ch[i][3]; boite.add_child(b); b.pressed.connect(func(): repondre(i))
	var v := get_viewport().get_visible_rect().size; boite.position = Vector2((v.x - 700) / 2, v.y * 0.86 - 84.0 * ch.size()); if DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func repondre(i: int) -> void:
	if i >= ch.size() or ch[i].size() > 3 and not ch[i][3]: return
	var f := chf; chf = Callable(); jv.sons.jouer("ok"); finir(); f.call(ch[i][2])
func _input(e: InputEvent) -> void:
	if fini or not (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) or not e.pressed or e is InputEventKey and e.echo: return
	if boite:
		if e is InputEventKey and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_6: get_viewport().set_input_as_handled(); repondre(e.physical_keycode - KEY_1)
		return
	get_viewport().set_input_as_handled(); if t < 0.7: return
	if e is InputEventKey and e.physical_keycode in [KEY_SPACE, KEY_ESCAPE] or e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B: passer()
	else: suivant()
func passer() -> void:
	plan = P.size() - 1; jv.sons.voix.stop(); if chf.is_valid(): _montrer_choix()
	else: finir()
## chez un ami : s'il est libre dans la rue, il regarde la même scène
static func chez_ami(jv_, a: Array) -> bool:
	if a.size() < 5 or not J().scenes.has(str(a[0])) or not jv_.etat in ["pied", "auto"] or jv_.piece or jv_.detenu or jv_.vie.etoiles or jv_.menu.id != "": return false
	if not str(a[1]).is_valid_identifier() or not ResourceLoader.exists("res://assets/persos/%s.glb" % a[1]): return false
	var c := Cinema.new(jv_, str(a[0]), Callable()); c.invite = [str(a[1]), str(a[2]), str(a[3]).left(24), bool(a[4])]; jv_.add_child(c); return true
func finir() -> void:
	if fini: return
	fini = true; jv.sons.voix.stop()
	for k in G: G[k].n.queue_free()
	for n in _caches: if is_instance_valid(n): n.visible = true
	for a in A: a.queue_free()
	jv.j.corps.visible = true; jv.hud.affiche = true; jv.ville.regler_heure(jv.V.heure); jv.etat = jv._debout(); var ca: Camera3D = jv.camA if jv.auto else jv.j.cam; ca.make_current(); jv.sons.cam = ca; jv.capturer(true); jv.relache = false; if jv.piece == null: jv.ville.autour(jv.ici())
	queue_free(); if apres.is_valid(): apres.call()
