class_name Folies extends Node
## Les modes de jeu du mode menu : courts, idiots, avec un record à battre. À plusieurs, tout le monde joue en même temps et on compare à la fin.
const T := {   # nom, règle, durée (0 : jusqu'à la chute), unité
	"sacs": ["Sacs tombés du ciel", "Attrape le plus de sacs. Super saut offert.", 75.0, "sacs"],
	"grele": ["Grêle de voitures", "Des voitures tombent là où il y a un rond rouge. Tiens le plus longtemps possible.", 0.0, "s"],
	"cinq": ["Cinq étoiles", "Toute la police est après toi. Combien de temps tu tiens ?", 0.0, "s"],
	"casse": ["Tout casser", "Au volant : plus tu cognes fort, plus tu marques.", 60.0, "points"],
	"chaos": ["Le grand chaos", "Toutes les 12 secondes, il se passe n’importe quoi.", 150.0, "surprises"],
	"loup": ["Le loup", "Entre amis : touche quelqu’un pour lui passer le loup. Le loup perd du temps.", 120.0, "s"]}
var b: Bazar
var jv: JeuVille
var k := ""
var t := 0.0
var compte := 0.0
var score := 0.0
var fin := {}                    # {texte, t} : le résultat à l'écran
var tab := {}                    # joueur -> score, à la fin
var L := []                      # sacs ou ronds rouges
var loup := -1
var _imm := 0.0
var _n := 0.0
var _mot := ""
var _tm := 0.0
var _garde := {}
var ec: Control
func _init(x: Bazar) -> void: b = x; jv = x.jv; name = "Folies"
func _ready() -> void:
	var c := CanvasLayer.new(); c.layer = 6; add_child(c); ec = Control.new(); ec.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(ec); ec.draw.connect(_dessine)
static func records() -> Dictionary: return Empire.V().get_or_add("folies", {})
func empeche(q: String) -> String:
	if not T.has(q): return "?"
	if jv.piece or jv.detenu: return "Sors d’abord dans la rue."
	if jv.etat == "passager" or jv.passe >= 0: return "Descends d’abord de la voiture."
	if q == "loup" and not (jv.coop.actif() and jv.coop.dehors().size() > 0): return "Il faut au moins un ami dehors avec toi."
	return ""
func lancer(q: String, dire := true) -> String:
	var e := empeche(q); if e: return e
	if k: finir(false)
	k = q; t = 0.0; compte = 3.6; score = 0.0; fin = {}; tab = {}; _n = 0.0; _mot = ""; loup = -1; _garde = {"inv": Triche.invincible, "paix": Triche.paix, "oui": Bazar.oui.duplicate(), "cran": Bazar.cran.duplicate()}
	Triche.paix = q != "cinq"; if q != "cinq": jv.vie.calmer()
	if q in ["sacs", "grele", "loup"]: Bazar.oui.saut = true; if jv.auto: jv._descendre()
	if q in ["sacs", "loup", "casse", "chaos"]: Triche.invincible = true
	else: Triche.invincible = false; jv.V.sante = 100.0; jv.V.gilet = 100.0
	if q == "casse" and jv.auto == null: var z := b._voiture(jv.j.position + jv.j.avant() * 4.0); z.position.y = Ville.sol(z.position.x, z.position.z); z.y = z.position.y; b._mes.erase(z); jv.monter(z)
	if q == "casse": Bazar.oui.solide = true; Bazar.oui.nitro = true
	b._regler(); if dire: jv.coop.dit("bazar", ["folie", q, 0])
	return T[q][0] + " : c’est parti !"
func pas(dt: float) -> void:
	if fin: fin.t -= dt; if fin.t <= 0: fin = {}
	if k == "": ec.queue_redraw(); return
	ec.queue_redraw(); _tm = maxf(0.0, _tm - dt)
	if jv.piece or jv.detenu: finir(true); return
	if compte > 0.0:
		var a := ceili(compte - 0.6); compte -= dt; if ceili(compte - 0.6) != a: jv.sons.jouer("clic")
		if compte <= 0.0: _depart()
		return
	t += dt; call("_" + k, dt); if k and T[k][2] > 0.0 and t >= T[k][2]: finir(true)
func _depart() -> void:
	match k:
		"cinq": Triche.paix = false; jv.vie.chercher(5)
		"loup": if Reseau.role != "invite": var A: Array = jv.coop.A.keys(); A.append(0); loup_est(A.pick_random()); jv.coop.dit("bazar", ["loup", "", loup])
func _ou(r0: float, r1: float) -> Vector3:   # une place dans la rue, pas dans un mur
	for i in 24:
		var a := randf() * TAU; var r := randf_range(r0, r1); var p := jv.ici() + Vector3(cos(a) * r, 0, sin(a) * r); p.y = Ville.sol(p.x, p.z)
		var S := jv.j.get_world_3d().direct_space_state; var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 30.0, p + Vector3.UP * 0.4, 1); if S.intersect_ray(q).is_empty(): return p
	return jv.ici() + jv.j.avant() * r0
# ── les sacs
static var _sm: Mesh
static func mesh_sac() -> Mesh:
	if _sm == null: var c := CapsuleMesh.new(); c.radius = 0.27; c.height = 0.95; var m := StandardMaterial3D.new(); m.albedo_color = Color("3b3f2f"); m.roughness = 0.95; c.material = m; _sm = Dehors.MES.sac if Dehors.MES.get("sac") is Mesh else c
	return _sm
func _sacs(dt: float) -> void:
	_n -= dt
	if L.size() < 9 and _n <= 0.0: _n = 0.5; var p := _ou(6.0, 34.0); var m := MeshInstance3D.new(); m.mesh = mesh_sac(); jv.add_child(m); m.position = p + Vector3.UP * 16.0; var lu := _halo(Color(1.0, 0.75, 0.25)); m.add_child(lu); L.append({"n": m, "p": p, "vy": 0.0, "t": 14.0})
	for q in L.duplicate():
		q.vy += 9.0 * dt; q.n.position.y = maxf(q.p.y + 0.35, q.n.position.y - q.vy * dt); q.n.rotation.y += dt * 1.6; q.t -= dt
		if q.n.position.distance_to(jv.ici() + Vector3.UP * 0.7) < (1.5 if jv.auto == null else 2.6): score += 1; jv.sons.jouer("caisse"); for i in 5: b._billet(q.n.position + Vector3.UP * 0.6)
		elif q.t > 0.0: continue
		q.n.queue_free(); L.erase(q)
func _halo(c: Color) -> MeshInstance3D:   # une colonne de lumière, pour voir de loin
	var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.10; y.bottom_radius = 0.22; y.height = 9.0; y.cap_top = false; y.cap_bottom = false; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.albedo_color = Color(c, 0.22); s.cull_mode = BaseMaterial3D.CULL_DISABLED; y.material = s; m.mesh = y; m.position.y = 4.4; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
# ── la grêle
func _grele(dt: float) -> void:
	score = t; _n -= dt
	if _n <= 0.0:
		_n = maxf(0.38, 1.5 - t * 0.022); var p: Vector3 = jv.ici() + jv.j.velocity * 0.9 if randf() < 0.5 else _ou(1.5, 11.0); p.y = Ville.sol(p.x, p.z); var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 2.1; y.bottom_radius = 2.1; y.height = 0.02; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_color = Color(1, 0.12, 0.08, 0.45); y.material = s; m.mesh = y; jv.add_child(m); m.position = p + Vector3.UP * 0.06; L.append({"n": m, "p": p, "t": 1.7, "a": null})
	for q in L.duplicate():
		q.t -= dt; q.n.scale = Vector3(1, 1, 1) * (0.6 + 0.4 * clampf(1.7 - q.t, 0, 1)); if q.a == null and q.t < 1.0: q.a = b.tomber(q.p, 21.0); b._mes.erase(q.a); b._mes.append(q.a)
		if q.t <= -0.15:
			q.n.queue_free(); L.erase(q); jv.sons.jouer("boum", q.p, -6.0); Effets.jouer("fumee", jv, q.p); jv.hud.secousse = maxf(jv.hud.secousse, 0.5)
			var d: Vector3 = jv.j.position - q.p; if Vector2(d.x, d.z).length() < 2.2 and d.y < 2.0: jv.j.terre = 1.6; finir(true); return
# ── cinq étoiles
func _cinq(_dt: float) -> void:
	score = t; if jv.vie.etoiles < 5 and jv.vie.etoiles > 0: jv.vie.chercher(5)
	if jv.a_terre or jv.V.sante <= 2.0 or t > 3.0 and jv.vie.etoiles == 0: finir(true)
# ── tout casser
func cogne(F: float) -> void: if k == "casse" and compte <= 0.0: var x := roundf(F * F * 1.5); score += x; _mot = "+ %d" % int(x); _tm = 0.8
func _casse(_dt: float) -> void:
	if jv.auto and jv.auto.renversee: jv.auto.chassis().remettre()
# ── le chaos
const SURPRISES := [["Toute la ville danse", "o", "danse"], ["Gravité de la lune", "o", "lune"], ["Il pleut des billets", "o", "fric"], ["Il pleut des voitures", "o", "autos"], ["Super saut", "o", "saut"], ["Tout le monde t’en veut", "o", "colere"], ["Balles explosives", "o", "explose"], ["Le fusil tire des voitures", "o", "canon"], ["Des géants partout", "c", "gens", 4], ["Tout petits, tout petits", "c", "gens", 0], ["Tu es un géant", "c", "taille", 4], ["Tu es minuscule", "c", "taille", 0], ["Orage", "c", "ciel", 4], ["Purée de pois", "c", "ciel", 5], ["Moteur fois trois", "c", "turbo", 3], ["Décollage !", "f", ""], ["Trois étoiles", "p", ""]]
func _chaos(dt: float) -> void:
	_n -= dt; if _n > 0.0: return
	_n = 12.0; score += 1; Bazar.oui = {}; Bazar.cran = {}; Triche.paix = true; jv.vie.calmer(); _faire(SURPRISES.pick_random()); if randf() < 0.4: _faire(SURPRISES.pick_random())
	b._regler(); jv.sons.jouer("ok")
func _faire(q: Array) -> void:
	_mot = q[0] if _tm < 11.0 or _mot == q[0] else _mot + " + " + q[0]; _tm = 12.0
	match q[1]:
		"o": Bazar.oui[q[2]] = true
		"c": Bazar.cran[q[2]] = q[3]
		"f":
			if jv.auto and not jv.auto.est_moto() and not jv.auto.vol: jv.auto.chassis().vy = 14.0
			else: b.fusee()
		"p": Triche.paix = false; jv.vie.chercher(3)
# ── le loup
func loup_est(i: int) -> void: loup = i; _imm = 2.5; _mot = "C’est toi le loup !" if i == _moi() else "%s est le loup" % jv.coop.nom(i); _tm = 2.5; jv.sons.jouer("ok")
func _moi() -> int: return Reseau.moi_i if jv.coop.actif() else 0
func _loup(dt: float) -> void:
	_imm = maxf(0.0, _imm - dt); if loup != _moi(): score += dt
	if Reseau.role == "invite" or _imm > 0.0: return
	var P := {0: jv.ici()}; for q in jv.coop.A: if jv.coop.A[q].dans == -1: P[q] = jv.coop.A[q].p
	if not P.has(loup): return
	for q in P: if q != loup and (P[q] as Vector3).distance_to(P[loup]) < 1.8: loup_est(q); jv.coop.dit("bazar", ["loup", "", q]); return
# ── la fin
func finir(bilan: bool) -> void:
	if k == "": return
	var q := k; k = ""; for z in L: if is_instance_valid(z.n): z.n.queue_free()
	L.clear(); Triche.invincible = _garde.inv; Triche.paix = _garde.paix; Bazar.oui = _garde.oui; Bazar.cran = _garde.cran; b._regler(); if q in ["cinq", "chaos"]: jv.vie.calmer()
	if not bilan: return
	var s := int(score); var R := records(); var mieux: bool = s > int(R.get(q, 0)); if mieux: R[q] = s
	var gain := float({"sacs": 400, "grele": 120, "cinq": 150, "casse": 2, "chaos": 300, "loup": 60}[q]) * s; gain = minf(gain, 20000.0); Campagne.C.argent += gain; tab[_moi()] = s; fin = {"q": q, "s": s, "mieux": mieux, "gain": gain, "t": 9.0}; jv.sons.jouer("ok"); Effets.jouer("confettis", jv, jv.ici() + Vector3.UP * 1.5)
	jv.coop.dit("folie", [q, s])
func score_de(i: int, x: Array) -> void: if x.size() > 1 and T.has(str(x[0])): tab[i] = clampi(int(x[1]), 0, 9999999); if fin: fin.t = 9.0
func _dessine() -> void:
	var W := ec.size.x
	if fin:
		var z: Array = T[fin.q]; var y := 250.0; _centre(z[0].to_upper(), y, 34, Color(1, 1, 1, 0.8)); _centre("%d %s" % [fin.s, z[3]], y + 92, 92, Hud.OR); _centre(("Nouveau record !   " if fin.mieux else "Record : %d   " % int(records().get(fin.q, 0))) + "+ " + Campagne.eur(fin.gain), y + 134, 26, Color.WHITE)
		if tab.size() > 1: var Q := tab.keys(); Q.sort_custom(func(m, n): return tab[m] > tab[n]); for i in Q.size(): _centre("%d.  %s   %d" % [i + 1, "Toi" if Q[i] == _moi() else jv.coop.nom(Q[i]), tab[Q[i]]], y + 182 + 34 * i, 26, Hud.OR if Q[i] == _moi() else Color.WHITE)
		return
	if k == "": return
	var N: Array = T[k]
	if compte > 0.0: var n := ceili(compte - 0.6); _centre(N[0].to_upper(), 300, 60, Color.WHITE); _centre(N[1], 344, 26, Color(1, 1, 1, 0.85)); _centre(str(n) if n > 0 else "C’EST PARTI", 500, 130, Hud.OR); return
	var s := "%d" % int(score); ec.draw_string_outline(Hud.T1, Vector2(0, 92), s, HORIZONTAL_ALIGNMENT_CENTER, W, 76, 10, Color(0, 0, 0, 0.45)); _centre(s, 92, 76, Hud.OR); _centre(N[3], 118, 20, Color(1, 1, 1, 0.8))
	if N[2] > 0.0: var r := clampf(1.0 - t / N[2], 0, 1); ec.draw_rect(Rect2(W / 2 - 130, 130, 260, 5), Color(0, 0, 0, 0.45)); ec.draw_rect(Rect2(W / 2 - 130, 130, 260 * r, 5), Hud.ROUGE if r < 0.15 else Color.WHITE)
	if _tm > 0.0 and _mot: _centre(_mot, 190, 44, Color(1, 1, 1, clampf(_tm * 3.0, 0, 1)))
	if k == "loup" and loup == _moi(): ec.draw_rect(Rect2(Vector2.ZERO, ec.size), Color(0.9, 0.1, 0.05, 0.10))
func _centre(s: String, y: float, z: int, c: Color) -> void: ec.draw_string_outline(Hud.T1, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, ec.size.x, z, 6, Color(0, 0, 0, 0.55 * c.a)); ec.draw_string(Hud.T1, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, ec.size.x, z, c)
