class_name Defis extends Node3D
## Les défis : courses en ville (contre des pilotes, ou contre tes amis), et à plusieurs le plus beau vol, la cavale, les autos tamponneuses, le plus gros gain. Chacun mise, le premier prend tout.
## Se lance au téléphone (« Défis »). Celui qui propose tient les comptes : il compte les réponses, donne le départ et annonce le résultat. V.palmares : pseudo -> victoires.
const T := {
	"course": {"n": "Course en ville", "d": "Dix portes dans les rues. Le premier arrivé gagne.", "t": 420.0, "u": "porte %d"},
	"vol": {"n": "Le plus beau vol", "d": "Six minutes pour voler la voiture la plus chère.", "t": 360.0, "u": "%d €"},
	"cavale": {"n": "La cavale", "d": "Trois étoiles d’un coup. Le dernier en liberté gagne.", "t": 300.0, "u": "%d s"},
	"tampon": {"n": "Autos tamponneuses", "d": "Quatre minutes pour cogner les voitures des autres. Le plus fort total gagne.", "t": 240.0, "u": "%d points"},
	"fric": {"n": "Le plus gros gain", "d": "Huit minutes : celui qui rapporte le plus d’argent sale gagne.", "t": 480.0, "u": "%d €"}}
const MISES := [0, 500, 2000, 10000]
const PILOTES := ["Vito", "La Comète", "Sanchez"]
const NP := 10
const AMI := 30.0                  # secondes pour répondre
var jv; var D := {}                # le défi : {k, mise, g (graine), qui: {numéro: {n, v, fin}}, chef, st: "attend" | "va", t, compte}
var inv := {}                      # une invitation reçue : {i, k, mise, g, t}
var P: Array = []; var ip := 0; var gr: Node3D; var rivaux: Array = []; var ec: Control; var _dit := 9; var _env := 0.0; var _a0 := 0.0; var _der := 0.0
func _init(j) -> void: jv = j; name = "Defis"
func moi() -> int: return Reseau.moi_i if jv.coop.actif() else 0
func en_cours() -> bool: return not D.is_empty()
func va() -> bool: return en_cours() and D.st == "va"
static func palmares() -> Dictionary:
	var V := Empire.V(); if not V.has("palmares"): V.palmares = {}
	return V.palmares
static func gagne(n: String) -> void: var p := palmares(); p[n] = int(p.get(n, 0)) + 1
static func classement() -> Array: var p := palmares(); var L := p.keys(); L.sort_custom(func(a, b): return p[a] > p[b]); return L.map(func(k): return [k, int(p[k])])
func empeche(k: String, mise: int) -> String:
	if en_cours() or jv.montee.en_cours() or jv.aventure.en_cours(): return "Finis d’abord ce que tu fais"
	if k != "course" and not jv.coop.actif(): return "Il faut un ami dans la partie"
	if Campagne.C.argent < mise: return "Pas assez pour miser"
	if jv.vie.etoiles > 0: return "Sème d’abord la police"
	if k == "course" and (jv.auto == null or jv.auto.vol): return "Prends d’abord une voiture"
	return ""
# ───── proposer, répondre, partir
func proposer(k: String, mise: int) -> void:
	if not T.has(k) or empeche(k, mise) != "": return
	D = {"k": k, "mise": mise, "g": randi() % 100000, "chef": moi(), "st": "attend", "t": 0.0, "compte": 0.0, "qui": {moi(): {"n": Reglages.pseudo(), "v": 0.0, "fin": false}}, "p": jv.ici()}
	if jv.coop.actif() and not jv.coop.A.is_empty(): jv.coop.dit("defi", ["prop", k, mise, D.g, D.p]); jv.dire("Défi proposé à tes amis : %s" % T[k].n, "or")
	else: _partir()
func repondre(oui: bool) -> bool:
	if inv.is_empty(): return false
	var q := inv; inv = {}
	if oui and Campagne.C.argent < q.mise: jv.dire("Tu n’as pas de quoi miser", "bad"); oui = false
	if oui and q.k == "course" and jv.auto == null: jv.dire("Il te faut une voiture pour la course", "bad"); inv = q; return true
	jv.coop.dit("defi", ["oui" if oui else "non"]); if oui: D = {"k": q.k, "mise": q.mise, "g": q.g, "chef": q.i, "st": "attend", "t": 0.0, "compte": 0.0, "qui": {}, "p": q.p}; jv.dire("Défi accepté : attends le départ", "or")
	return true
func recu(i: int, a: Array) -> void:
	if a.is_empty(): return
	var n: String = jv.coop.nom(i)
	match str(a[0]):
		"prop":
			if a.size() < 5 or not T.has(str(a[1])) or not int(a[2]) in MISES or en_cours() or not a[4] is Vector3: return
			inv = {"i": i, "k": str(a[1]), "mise": int(a[2]), "g": int(a[3]), "t": AMI, "p": a[4]}; jv.sons.jouer("sting")
		"oui": if en_cours() and D.chef == moi() and D.st == "attend": D.qui[i] = {"n": n, "v": 0.0, "fin": false}; jv.dire("%s relève le défi" % n, "ok"); if D.qui.size() > jv.coop.A.size(): _partir()
		"non": if en_cours() and D.chef == moi(): jv.dire("%s passe son tour" % n, "")
		"va": if en_cours() and D.chef == i and D.st == "attend" and a.size() > 1 and a[1] is Dictionary and a[1].has(moi()): D.qui = a[1]; _partir()
		"pt": if va() and D.qui.has(i) and a.size() > 2: D.qui[i].v = float(a[1]); D.qui[i].fin = bool(a[2])
		"res": if va() and D.chef == i and a.size() > 1: _resultat(int(a[1]))
		"annule": if en_cours() and D.chef == i: _vider(); jv.dire("Le défi est annulé", "bad")
func annuler() -> void: if en_cours() and D.chef == moi() and jv.coop.actif(): jv.coop.dit("defi", ["annule"])
func _partir() -> void:
	if D.chef == moi() and jv.coop.actif() and D.qui.size() > 1: jv.coop.dit("defi", ["va", D.qui])
	D.st = "va"; D.t = 0.0; D.compte = 4.6; _dit = 9; _env = 0.0; _der = 0.0; Campagne.C.argent -= D.mise; _a0 = Campagne.C.argent; ip = 0
	ec = Control.new(); ec.set_anchors_preset(Control.PRESET_FULL_RECT); ec.mouse_filter = Control.MOUSE_FILTER_IGNORE; ec.draw.connect(_dessine); jv.hud.add_child(ec)
	if D.k == "course": _tracer(); if D.qui.size() < 2: _rivaux()
	if D.k == "cavale": jv.vie.chercher(3)
# ───── la course : dix portes, de carrefour en carrefour
func _tracer() -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(D.g); var n: Vector2i = jv.vie.pres(D.p); var d := Vector2i(1, 0); P = [n]; var ds := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for i in NP:
		var L: Array = ds.filter(func(q): return q != -d and Vie.libre(n, q) and not (n + q) in P); if L.is_empty(): L = ds.filter(func(q): return Vie.libre(n, q))
		if L.is_empty(): break
		d = d if d in L and g.randf() < 0.45 else L[g.randi() % L.size()]; n += d; P.append(n)
	P.pop_front(); gr = Node3D.new(); add_child(gr); var de: Vector3 = D.p
	for i in P.size():
		var c := Vie.carref(P[i]); var s := Vie.carref(P[i + 1]) - c if i + 1 < P.size() else c - de; var t := s.cross(Vector3.UP).normalized() * 5.2; de = c
		for z in [-1.0, 1.0]:
			var m := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.16; y.bottom_radius = 0.16; y.height = 5.0; m.mesh = y; var x := StandardMaterial3D.new(); x.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; x.albedo_color = Hud.OR; m.material_override = x; m.position = c + t * z + Vector3(0, 2.5, 0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_meta("i", i); gr.add_child(m)
	jv.guide.aller(Vie.carref(P[0]), "Porte 1")
func _rivaux() -> void:
	var c: Array = ["e46", "golf", "mustang"].filter(func(m): return Auto.CAT.has(m)); var f: Vector3 = jv.auto.avant(); var r := Vector3(f.z, 0, -f.x)
	for i in PILOTES.size():
		var a := Auto.new(c[i % c.size()], Color(["b02020", "e0b020", "2060b0"][i])); jv.vie.add_child(a); a.poser(jv.auto.position - f * (6.5 * (i + 1)) + r * (1.6 if i % 2 else -1.6), jv.auto.cap); a.volee = true
		D.qui[-1 - i] = {"n": PILOTES[i], "v": 0.0, "fin": false}; rivaux.append({"a": a, "rec": 0.0, "bloc": 0.0, "agents": 9, "ip": 0, "f": 0.80 + 0.07 * i, "i": -1 - i})
func _au_but(p: Vector3, i: int) -> bool: var c := Vie.carref(P[i]); return Vector2(p.x - c.x, p.z - c.z).length() < (15.0 if Pli.ronds.has(P[i]) else 10.0)
func _piloter(dt: float) -> void:
	for q in rivaux:
		if q.ip >= P.size(): q.a.gaz = 0.0; q.a.frein = 1.0; q.a.conduire(dt); continue
		if _au_but(q.a.position, q.ip): q.ip += 1; D.qui[q.i].v = float(q.ip); if q.ip >= P.size(): D.qui[q.i].fin = true; D.qui[q.i].v = 1000.0 - D.t; continue
		var b := Vie.carref(P[q.ip]); var d: Vector3 = b - q.a.position; d.y = 0; var s: Vector3 = (Vie.carref(P[q.ip + 1]) - b).normalized() if q.ip + 1 < P.size() else d.normalized(); var vire: bool = s.dot(d.normalized()) < 0.5
		var v := lerpf(9.0, 27.0, clampf((d.length() - 8.0) / 40.0, 0.0, 1.0)) if vire else 27.0; var av: int = q.ip - ip; v *= q.f * (0.86 if av > 1 else 1.12 if av < -1 else 1.0)      # ni trop loin devant, ni largués
		if q.a.renversee: q.a.chassis().remettre()
		jv.vie._conduire_flic(q, dt, jv.vie._chemin(q.a, b), v); q.co = q.get("co", 0.0) + dt; var o: Vector3 = q.get("la", Vector3(9999, 0, 0))
		if q.a.position.distance_to(o) > 7.0: q.la = q.a.position; q.co = 0.0
		elif q.co > 4.0: q.co = 0.0; q.a.poser(Vie.carref(P[maxi(0, q.ip - 1)]) + Vector3(randf_range(-2, 2) + (11.0 if Pli.ronds.has(P[maxi(0, q.ip - 1)]) else 0.0), 0.02, randf_range(-2, 2)), atan2(d.x, d.z))      # coincé : il repart de la porte d'avant
# ───── pendant
func pas(dt: float) -> void:
	if inv: inv.t -= dt; if inv.t <= 0.0: inv = {}
	if not en_cours(): return
	D.t += dt
	if D.st == "attend":
		if D.chef == moi() and D.t > AMI + 1.0:
			if D.qui.size() > 1: _partir()
			else: annuler(); _vider(); jv.dire("Personne n’a répondu au défi", "bad")
		elif D.t > AMI * 2.0: _vider()
		return
	if ec: ec.queue_redraw()
	if D.compte > 0.0:
		D.compte -= dt; D.t = 0.0; var c := ceili(D.compte - 0.6); if D.k == "course" and jv.auto: jv.auto.vit = Vector2.ZERO
		for q in rivaux: q.a.vit = Vector2.ZERO; q.a._assiette(dt)
		if c != _dit and c >= 0: _dit = c; jv.sons.jouer("clic" if c > 0 else "ok")
		return
	var m: Dictionary = D.qui[moi()]; if not m.fin: _marquer(m)
	if D.k == "course": _piloter(dt)
	_env -= dt; if _env <= 0.0 and jv.coop.actif(): _env = 0.7; jv.coop.dit("defi", ["pt", m.v, m.fin])
	if D.chef != moi():
		if D.t > T[D.k].t + 15.0: _vider()
	elif D.t > T[D.k].t or D.qui.values().all(func(q): return q.fin) or D.k == "course" and D.qui.values().any(func(q): return q.fin) and m.fin or D.k == "course" and D.qui.values().filter(func(q): return q.fin).size() >= maxi(1, D.qui.size() - 1): _juger()
func _marquer(m: Dictionary) -> void:
	match D.k:
		"course":
			if jv.auto and _au_but(jv.auto.position, ip):
				for q in gr.get_children(): if q.get_meta("i") == ip: q.material_override.albedo_color = Color(0.2, 1.0, 0.4)
				ip += 1; m.v = float(ip); jv.sons.jouer("clic"); if ip >= P.size(): m.fin = true; m.v = 1000.0 - D.t; return
				jv.guide.aller(Vie.carref(P[ip]), "Porte %d" % (ip + 1))
		"vol": if jv.auto and jv.auto.volee and jv.auto.age < D.t + 1.0: m.v = maxf(m.v, float(Auto.CAT[jv.auto.modele][1]) * jv.auto.etat)
		"cavale": m.v = D.t; if jv.vie.etoiles < 3 and D.t < 5.0: jv.vie.chercher(3)
		"fric": m.v = maxf(m.v, Campagne.C.argent - _a0)
	if D.k == "cavale" and (jv.detenu or jv.V.sante <= 0 or jv.etat == "noir" or jv.vie.etoiles == 0): m.fin = true
func cogne(f: float, quoi: Object) -> void:   # autos tamponneuses : un choc sur la voiture d'un ami
	if va() and D.k == "tampon" and D.compte <= 0.0 and quoi is Auto and D.t - _der > 0.5: if jv.coop.F.values().any(func(e): return e.n == quoi and e.i >= 0): _der = D.t; D.qui[moi()].v += roundf(f * 10.0)
func _juger() -> void:
	var g := moi(); for i in D.qui: if D.qui[i].v > D.qui[g].v: g = i
	if jv.coop.actif(): jv.coop.dit("defi", ["res", g])
	_resultat(g)
func _resultat(g: int) -> void:
	if not D.qui.has(g): _vider(); return
	var q: Dictionary = D.qui[g]; var pot: float = float(D.mise) * D.qui.size(); var u: String = T[D.k].u % int(q.v) if D.k != "course" else Montee.chrono(1000.0 - q.v) if q.fin else "en tête"
	if g == moi():
		Campagne.C.argent += pot; gagne(Reglages.pseudo()); jv.sons.jouer("sting"); jv.hud.carte("Gagné", T[D.k].n, "%s   +%s" % [u, Campagne.eur(pot)] if pot > 0 else u); Progression.gain("montee", "", 0.8)
	else: jv.sons.jouer("non"); jv.hud.carte("Perdu", "%s gagne" % q.n, "%s. Tu perds %s" % [u, Campagne.eur(D.mise)] if D.mise else u)
	jv.garder(); _vider()
func _vider() -> void:
	var L := rivaux; rivaux = []; for q in L: if is_instance_valid(q.a): get_tree().create_timer(8.0).timeout.connect(func(): if is_instance_valid(q.a) and q.a != jv.auto: q.a.queue_free())
	D = {}; P = []; if ec: ec.queue_free(); ec = null
	if gr: gr.queue_free(); gr = null
func abandonner() -> void:
	if not en_cours(): return
	if jv.coop.actif() and D.qui.has(moi()): jv.coop.dit("defi", ["pt", -1.0, true])
	annuler(); _vider(); jv.dire("Défi abandonné : la mise est perdue", "bad")
func _unhandled_input(e: InputEvent) -> void:
	if inv and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_F1, KEY_F2]: repondre(e.physical_keycode == KEY_F1); get_viewport().set_input_as_handled()
func _dessine() -> void:
	if not va() or ec == null: return
	var W := ec.size.x
	if D.compte > 0.0: var k := ceili(D.compte - 0.6); var s := str(k) if k > 0 else "Partez !"; ec.draw_string_outline(Hud.T1, Vector2(0, 420), s, HORIZONTAL_ALIGNMENT_CENTER, W, 150, 14, Color(0, 0, 0, 0.7)); ec.draw_string(Hud.T1, Vector2(0, 420), s, HORIZONTAL_ALIGNMENT_CENTER, W, 150, Hud.OR)
	var L: Array = D.qui.keys(); L.sort_custom(func(a, b): return D.qui[a].v > D.qui[b].v); var R := Rect2(W / 2 - 230, 104, 460, 58 + 30 * L.size()); ec.draw_style_box(Menus.carte(Color(0.02, 0.024, 0.031, 0.86), Color(1, 1, 1, 0.10), 10, 10), R)
	ec.draw_string(Hud.T2, Vector2(R.position.x + 20, 140), T[D.k].n, HORIZONTAL_ALIGNMENT_LEFT, 300, 24, Hud.OR); ec.draw_string(Hud.T1, Vector2(R.position.x, 140), Montee.chrono(D.t if D.k == "course" else maxf(0.0, T[D.k].t - D.t)), HORIZONTAL_ALIGNMENT_RIGHT, 440, 28, Hud.IVOIRE)
	for i in L.size():
		var q: Dictionary = D.qui[L[i]]; var y := 172 + 30 * i; var co := Hud.OR if L[i] == moi() else Hud.IVOIRE; ec.draw_string(Hud.T3, Vector2(R.position.x + 20, y), "%d.  %s" % [i + 1, q.n], HORIZONTAL_ALIGNMENT_LEFT, 260, 21, co)
		ec.draw_string(Hud.T2, Vector2(R.position.x, y), ("arrivé" if q.fin else "%d / %d" % [int(q.v), P.size()]) if D.k == "course" else T[D.k].u % int(maxf(0.0, q.v)), HORIZONTAL_ALIGNMENT_RIGHT, 440, 21, co)
