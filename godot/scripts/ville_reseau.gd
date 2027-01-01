class_name VilleReseau extends Node3D
## Les amis dans la ville. Chacun fait vivre les passants et les voitures les plus proches de lui et les montre aux autres ; quand un ami s'en approche davantage,
## ils passent chez lui (« donne ») : on n'agit donc jamais que sur des gens qui sont à soi, et toutes les règles de la rue marchent à plusieurs.
## Chacun a sa propre police ; en voiture ensemble, c'est celle du conducteur. Les messages passent par GangReseau (toujours là).
const MODS := Vie.GENS + ["Meshy_Male_Borgne", "Meshy_Male_Sacha", "Meshy_Female_Sorel", "Meshy_Male_Falco", "Police_Male_02", "Police_Female_01", "Police_Male_07", "Security_Male_01", "Security_Female_01", "Construction_Male_02", "Construction_Male_04", "Construction_Female_01", "Construction_Male_07"]
const AN := ["", "lie", "panic", "phone", "idle", "talk", "ecoute", "boxe", "aim", "crouch", "assis", "assis_bas", "developpe", "tapis", "dribble", "tir", "skate", "filme", "saisie", "curls", "epaules", "parle", "fume", "floss", "poule", "robot", "twist", "cosaque", "papi", "guitare"]
const VU := 165.0              # jusqu'où on montre ses voitures à un ami
const VUG := 80.0              # et ses passants
const OUBLI := 1.4             # secondes sans nouvelles avant d'effacer quelqu'un
const L := 11                  # nombres par voiture ou personne envoyée
var jv: JeuVille
var vie: Vie
var A := {}                    # numéro du joueur -> {p, yaw, mv, pit, f, dans, etoiles, arme, bord, coup, main, age, corps, nom, auto (numéro de sa voiture)}
var F := {}                    # numéro -> ce qu'un ami nous montre : {n: Auto ou Perso, id, auto: oui/non, i, p, cap, v, age, an, mv…}
var maisons := {}              # bâtiment -> {jour, pris: {objet: reste}, coupee, reveil}
var tirs := 0                   # coups de feu d'amis vus
var essais := {}               # outils/essai_coop.gd : à quelle étape en est chacun
var suivi := -1                # l'ami que le trajet de la carte suit
var _t := 0.0
var _tr := 0.0
var _td := 0.0
var _tenue := ""

func _init(v: JeuVille) -> void: jv = v; vie = v.vie; name = "Amis"
func actif() -> bool: return Reseau.a_plusieurs()
func ami(i: int) -> Dictionary:
	for a in Reseau.amis.values(): if a.i == i: return a
	return {}
func nom(i: int) -> String: return str(ami(i).get("n", "Ton ami"))
func dit(n: String, a: Array) -> void: if actif(): Reseau.gang.a_tous(n, a)
func envoyer(i: int, n: String, a: Array) -> void: Reseau.gang.envoyer(i, n, a)
## où l'on est : -1 la rue, sinon le numéro de l'intérieur
func dans() -> int: return -1 if jv.piece == null else (900010 if jv.detenu else (900041 + int(jv.piece.k == "rubis") if jv.piece is Nocturne else 900043 if jv.piece is Cage else 900001 + ["neon", "velvet"].find(jv.piece.genre) if jv.piece is Club else jv.antre.ids() if jv.piece is Dessous or jv.piece is Parking else int(jv.bat.get("id", 900020))))
func dehors() -> Array: return A.values().filter(func(a): return a.dans == -1)
func pietons() -> Array: return A.values().filter(func(a): return a.dans == -1 and a.corps != null and a.corps.visible).map(func(a): return a.corps)   # les voitures les évitent
func autos_amis() -> Array: return F.values().filter(func(e): return e.auto and is_instance_valid(e.n)).map(func(e): return e.n)

# ───── chaque image
func pas(dt: float) -> void:
	if not actif() and A.is_empty() and F.is_empty(): return
	for i in A.keys():
		A[i].age += dt; if A[i].age > 3.0 or ami(i).is_empty(): _partir(i)
	_t += dt; _tr += dt; _td += dt
	if actif():
		if _t >= 0.045: _t = 0.0; _moi()
		if _tr >= 0.1 and jv.piece == null: _tr = 0.0; _rue()
		if _td >= 0.2 and jv.piece == null: _td = 0.0; _donner()
	var ga := 0; var gg := 0; vie.fant = []
	for id in F.keys():
		var e: Dictionary = F[id]; e.age += dt; if e.age > OUBLI or not is_instance_valid(e.n): _oter(id); continue
		if e.auto:
			_auto(e, dt); if vie.dist(e.p) < 120.0 and not e.garee: ga += 1
		else:
			_gens(e, dt); vie.fant.append(e); if vie.dist(e.p) < 70.0: gg += 1
	vie.fant_autos = ga; vie.fant_gens = gg; vie.amis = dehors().map(func(a): return a.p)
	for i in A: _corps(i, A[i], dt)
	if jv.auto and jv.auto.est_moto(): _derriere(jv.auto, Reseau.moi_i)
	if suivi >= 0 and jv.gps != null and A.has(suivi) and A[suivi].dans == -1: jv.gps = A[suivi].p
	elif jv.gps == null: suivi = -1
func _partir(i: int) -> void:
	var a: Dictionary = A[i]; A.erase(i); if a.corps: a.corps.queue_free()
	a.nom.queue_free(); if jv.passe == i: jv.debarquer("%s est parti" % nom(i))
	if ami(i).has("lieu") and ami(i).lieu == "ville": ami(i).lieu = "planque"
func _oter(id: int) -> void:
	var e: Dictionary = F[id]; F.erase(id); if not is_instance_valid(e.n): return
	if e.auto or not str(e.mod) in Vie.GENS or e.n.get_meta("flic", false) or e.n.has_meta("clan") or e.n.mu or e.n.has_meta("plaies"): e.n.queue_free()
	else: e.n.relever(false); e.n.chute = 0.0; e.n.visible = false; vie._pool.append(e.n)

# ───── envoyer : où je suis, 20 fois par seconde
func _moi() -> void:
	var j: Pieton = jv.j; var p = jv.ici(); if jv.auto == null and jv.passe < 0: p.y = j.y
	var f := int(j.bas) | int(j.joue) << 1 | int(j.garde > 0) << 2 | int(j.terre > 0) << 3 | int(jv.auto != null) << 4 | int(jv.a_terre) << 5 | (Perso.GESTES.find(j.an) + 1) << 8
	var r := PackedFloat32Array([p.x, p.y, p.z, jv.portiere.yaw if jv.portiere.sortie else (jv.auto.cap if jv.auto else j.cap), j.mv if jv.auto == null and jv.passe < 0 else 0.0, jv.portiere.pitch if jv.portiere.sortie else j.pitch, f, dans(), vie.etoiles, Donnees.ARMES.keys().find(j.arme) + 1 if j.arme else 0, jv.passe, j._coup, j._main | j.geste << 1 | int(j.pare) << 4])
	if jv.auto: r.append_array(_ligne_auto(jv.auto, 0))
	for a in Reseau.amis.values(): var q = Reseau.gang.pair_de(a.i); if q: Reseau.gang.moi_ici.rpc_id(q, r)
	var te: String = j._mod + "|" + str(j.corps.get_meta("coul", "")) + "|" + Montres.portee(); if _tenue != te: _tenue = te; dit("tenue", [j.corps.modele, j.corps.get_meta("coul", ""), Montres.portee()]); _parc = 0
	var h := [jv.V.garage, jv.mienne_i].hash(); if h != _parc: _parc = h; dit("parc", [jv.V.garage.slice(0, 40).map(func(q): return {"m": q.m, "c": q.c, "ou": q.get("ou", ""), "tun": q.get("tun", {}), "prep": q.get("prep", 0)}), jv.mienne_i])
var _parc := 0
func _celui(a: Array) -> Perso:   # celui qu'un ami me confie : la même tête, les mêmes habits
	var m := int(a[4]) if a.size() > 5 else -1; if m >= 0 and m < Mines.NB: var x := Mines.perso(m, bool(a[5])); vie.add_child(x); Mines.habiller(x); return x
	var p := Perso.new(a[1]); p.set_meta("mod", a[1]); p.equiper(null); vie.add_child(p); return p
static func _teinte(c: Color) -> int: return c.to_rgba32() >> 8
func _ligne_auto(a: Auto, garee: int) -> PackedFloat32Array:
	if a.num == 0: a.num = vie.neuf()
	return PackedFloat32Array([1, a.num, Auto.CAT.keys().find(a.modele), _teinte(a.coul) if a.repeinte else -1, a.position.x, a.position.y, a.position.z, a.cap, a.vit.x, a.vit.y, a.pneus << 5 | int(a.etat < 0.35) << 9 | Tole.court(a) << 10 | int(a.phares) | int(a.sirene) << 1 | int(a.volee) << 2 | garee << 3 | int(a == jv.mienne) << 4])
func _ligne_gens(q: Dictionary, id: int) -> PackedFloat32Array:
	var n: Perso = q.n; var e: Dictionary = n.vu; var y: float = q.get("yaw", n.rotation.y)
	return PackedFloat32Array([2, id, MODS.find(n.modele), n.variante | int(n.gk != "") << 2 | int(e.get("main", 0)) << 3 | int(e.get("geste", 0)) << 4 | (int(n.get_meta("mine", -1)) + 1) << 7 | int(n.get_meta("flic", false)) << 18 | n.mu << 19, n.position.x, n.position.y, n.position.z, y, e.get("mv", 0.0), maxi(0, AN.find(str(e.get("an", "")))), e.get("coup", 0.0)])
## et ce qui vit autour de moi, 10 fois par seconde, à ceux qui peuvent le voir
func _rue() -> void:
	var D := A.keys().filter(func(i): return A[i].dans == -1 and vie.dist(A[i].p) < 420.0); if D.is_empty(): return
	var C := []; var P := []
	for c in vie.circ: if not c.has("plan"): C.append([c.a.position, _ligne_auto(c.a, 0)])
	for f in vie.flics: C.append([f.a.position, _ligne_auto(f.a, 0)])
	for a in jv.gangs.voitures(): C.append([a.position, _ligne_auto(a, 0)])
	for a in jv.ciel.a_envoyer(): C.append([a.position, _ligne_auto(a, int(a != jv.ciel.bleu))])
	for a in jv.traque.autos(): C.append([a.position, _ligne_auto(a, 0)])
	for a in jv.secours.autos(): C.append([a.position, _ligne_auto(a, 0)])
	for a in jv.laissees + [jv.mienne]: if is_instance_valid(a) and a and a != jv.auto: C.append([a.position, _ligne_auto(a, 1)])
	for q in vie.gens + vie.agents + vie.tombes + jv.clients + jv.gare.avec:   # avec : l'artiste qui me suit depuis l'aéroport
		if not q.has("id"): q.id = vie.neuf()
		if q.n.visible and q.n.modele in MODS: P.append([q.n.position, _ligne_gens(q, q.id)])
	for i in D:
		var m: Vector3 = A[i].p; var r := PackedFloat32Array(); var q = Reseau.gang.pair_de(i); if q == 0: continue
		for z in [[C, VU], [P, VUG]]:
			for x in z[0]:
				if Vector2(x[0].x - m.x, x[0].z - m.z).length() > z[1]: continue
				r.append_array(x[1]); if r.size() >= L * 26: Reseau.gang.ma_rue.rpc_id(q, r); r = PackedFloat32Array()
		if r.size(): Reseau.gang.ma_rue.rpc_id(q, r)

# ───── recevoir
func ami_ici(i: int, r: PackedFloat32Array) -> void:
	if r.size() < 13: return
	if not A.has(i):
		var l := Label3D.new(); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = true; l.pixel_size = 0.0011; l.font = Hud.T2; l.font_size = 30; l.outline_size = 9; l.outline_modulate = Color(0, 0, 0, 0.7); l.render_priority = 5; l.outline_render_priority = 4; l.layers = 2; add_child(l)
		A[i] = {"i": i, "p": Vector3(r[0], r[1], r[2]), "yaw": r[3], "corps": null, "nom": l, "auto": 0, "tenue": [], "pos": Vector3(r[0], r[1], r[2])}; _tenue = ""
		for id in maisons: if maisons[id].jour == int(jv.V.jour): envoyer(i, "maison", [id, maisons[id]])
	var a: Dictionary = A[i]; a.merge({"p": Vector3(r[0], r[1], r[2]), "yaw": r[3], "mv": r[4], "pit": r[5], "f": int(r[6]), "dans": int(r[7]), "etoiles": int(r[8]), "arme": Donnees.ARMES.keys()[int(r[9]) - 1] if r[9] > 0 and r[9] <= Donnees.ARMES.size() else "", "bord": int(r[10]), "coup": r[11], "main": int(r[12]), "age": 0.0}, true)
	var av: int = a.auto; a.auto = 0; if r.size() >= 13 + L: a.auto = int(r[14]); _recevoir(i, r, 13)
	if (av > 0) != (a.auto > 0):
		var pa := auto_de(i)
		if pa == null and F.has(av) and F[av].auto and is_instance_valid(F[av].n): pa = F[av].n
		if pa and pa.vit.length() < 2.0: Embarque.battre(pa, 1, 0.35)   # il ouvre sa portière
func rue_de(i: int, r: PackedFloat32Array) -> void: for k in range(0, r.size() - L + 1, L): _recevoir(i, r, k)
func _recevoir(i: int, r: PackedFloat32Array, k: int) -> void:
	var id := int(r[k + 1]); var p := Vector3(r[k + 4], r[k + 5], r[k + 6]); if not p.is_finite() or _a_moi(id): return
	var e: Dictionary = F.get(id, {})
	if r[k] == 1.0:
		if e.is_empty():
			var m := int(r[k + 2]); if m < 0 or m >= Auto.CAT.size(): return
			var a := Auto.new(Auto.CAT.keys()[m], Color.hex(int(r[k + 3]) << 8 | 255) if r[k + 3] >= 0 else null); a.num = id; vie.add_child(a); a.poser(p, r[k + 7]); e = {"n": a, "id": id, "auto": true}; F[id] = e
		var f := int(r[k + 10]); e.merge({"i": i, "p": p, "cap": r[k + 7], "v": Vector2(r[k + 8], r[k + 9]), "age": 0.0, "f": f, "garee": f & 8 > 0, "a_lui": f & 16 > 0}, true); e.n.volee = f & 4 > 0
		if e.n.pneus != (f >> 5 & 15): e.n.pneus = f >> 5 & 15; e.n._affaisser()
		e.n.etat = 0.3 if f & 512 else 1.0; if f >> 10 != e.get("tole", 0): e.tole = f >> 10; e.n.abimer(Tole.long(f >> 10, e.n.t()))
	else:
		if e.is_empty():
			var m := int(r[k + 2]); if m < 0 or m >= MODS.size(): return
			var mi := (int(r[k + 3]) >> 7 & 2047) - 1; var fl := int(r[k + 3]) >> 18 & 1 > 0; var n: Perso = null; for z in vie._pool: if z.modele == MODS[m] and z.get_meta("mine", -1) == mi and n == null and not fl: n = z
			if n: vie._pool.erase(n)
			elif mi >= 0 and mi < Mines.NB: n = Mines.perso(mi, fl); vie.add_child(n); Mines.habiller(n)
			else: n = Perso.new(MODS[m]); n.set_meta("mod", MODS[m]); n.equiper(null); vie.add_child(n)
			n.variante = int(r[k + 3]) & 3; if int(r[k + 3]) & 4: n.armer(vie.decor, "xd")
			Gangs.brassard(n, Gangs.de_id(id)); n.visible = true; n.position = p; e = {"n": n, "id": id, "auto": false, "mod": MODS[m], "yaw": r[k + 7], "fant": true, "terre": 0.0, "flic": fl or "Police" in MODS[m]}; F[id] = e
		var an: String = AN[clampi(int(r[k + 9]), 0, AN.size() - 1)]; e.merge({"i": i, "p": p, "cap": r[k + 7], "mv": r[k + 8], "an": an, "coup": r[k + 10], "main": int(r[k + 3]) >> 3 & 1, "geste": int(r[k + 3]) >> 4 & 7, "mu": int(r[k + 3]) >> 19 & 31, "age": 0.0, "terre": 1.0 if an == "lie" else 0.0}, true)
func _a_moi(id: int) -> bool:   # un message en retard sur ce qui vient de passer chez moi
	if jv.auto and jv.auto.num == id: return true
	return vie.gens.any(func(q): return q.id == id) or vie.circ.any(func(c): return c.a.num == id) or jv.laissees.any(func(a): return is_instance_valid(a) and a.num == id)
func _auto(e: Dictionary, dt: float) -> void:
	var a: Auto = e.n; var v := Vector3(e.v.x, 0, e.v.y); if e.age < 0.4: e.p += v * dt
	var p := a.position + v * dt; p = e.p if p.distance_to(e.p) > 9.0 else p.lerp(e.p, 1 - exp(-dt * 9.0)); var c := lerp_angle(a.cap, e.cap, 1 - exp(-dt * 10.0)); a.suivre(p, wrapf(c, -PI, PI), v.dot(Vector3(sin(c), 0, cos(c))), dt)
	_habiller(e, a); a.eclairer(e.f & 1 > 0); a.sirene = e.f & 2 > 0; if a.modele in Auto.SECOURS: a.gyro(vie.t)
## la voiture d'un ami, avec son tuning ; sur une moto, celui qui la conduit
func _habiller(e: Dictionary, a: Auto) -> void:
	var ami_: Dictionary = A.get(e.i, {}); if ami_ and e.get("a_lui", false) and not e.has("tune"):
		var P: Array = ami_.get("parc", []); var i := int(ami_.get("auto_i", -1)); if i >= 0 and i < P.size() and P[i].m == a.modele: e.tune = true; a.prep = P[i].prep; a.tuner(P[i].tun, P[i].c)
	if not a.ouverte(): return
	var q := ""; var c := ""
	if ami_ and ami_.auto == e.id: var T: Array = ami_.tenue if ami_.tenue else ["Male_Adult_05", ""]; q = T[0]; c = T[1]
	elif not e.garee and e.v.length() > 0.5: q = Vie.PILOTES[int(e.id) % Vie.PILOTES.size()]
	elif not e.garee and a.pilote: return
	if q + c != e.get("pil", ""): e.pil = q + c; a.piloter(q, c)
	_derriere(a, e.i if ami_ and ami_.auto == e.id else -9)
## qui est assis derrière le conducteur i : un ami, ou moi
func _derriere(a: Auto, i: int) -> void:
	var t := ["", ""]; if i >= 0 and jv.passe == i: t = [jv.j.corps.modele, str(jv.j.corps.get_meta("coul", ""))]
	else: for k in A: if i >= 0 and A[k].bord == i: t = A[k].tenue if A[k].tenue else ["Male_Adult_05", ""]; break
	if a.get_meta("der", "") != t[0] + t[1]: a.set_meta("der", t[0] + t[1]); a.derriere(t[0], t[1])
func _gens(e: Dictionary, dt: float) -> void:
	var n: Perso = e.n; var d := Vector3(sin(e.cap), 0, cos(e.cap)) * float(e.mv); if e.age < 0.35: e.p += d * dt
	var p := n.position + d * dt; p = e.p if p.distance_to(e.p) > 5.0 else p.lerp(e.p, 1 - exp(-dt * 9.0)); e.yaw = lerp_angle(e.yaw, e.cap, 1 - exp(-dt * 10.0)); var l := vie.dist(p); var s := 3 if l > 45 else (2 if l > 24 else 1)
	if (Engine.get_process_frames() + e.id) % s and n.mou == null: n.position = p; return
	p.y = maxf(p.y, Aerogare.y(e, p))   # entre deux envois il avance tout droit : la rue, elle, monte
	if n.mou: s = 1
	n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": e.yaw, "an": e.an, "mv": e.mv, "arme": n.gk, "pit": 0.0, "coup": e.coup, "main": e.main, "geste": e.get("geste", 0), "mu": e.get("mu", 0)}, dt * s, l > 45)
## l'ami lui-même : son corps, son nom, et ses étoiles
func _corps(i: int, a: Dictionary, dt: float) -> void:
	var la: bool = a.dans == dans(); var pied: bool = a.f & 16 == 0 and a.bord < 0
	if a.corps == null:
		var f: bool = ami(i).get("f", false); var h: Array = a.tenue if a.tenue else ["Female_Adult_13" if f else "Male_Adult_05", ""]; a.corps = Perso.new(h[0]); a.corps.femme = "Female" in h[0]; a.corps.equiper(null); add_child(a.corps); Tenues.teindre(a.corps, h[0], h[1]); a.corps.montre(str(h[2]) if h.size() > 2 else ""); a.pos = a.p
	var c: Perso = a.corps; c.visible = la and pied; a.nom.visible = la and a.bord < 0 and jv.passe != i
	var d := Vector3(sin(a.yaw), 0, cos(a.yaw)) * float(a.mv); if a.age < 0.3 and pied: a.p += d * dt
	a.pos = a.p if a.pos.distance_to(a.p) > 4.0 else (a.pos + d * dt).lerp(a.p, 1 - exp(-dt * 12.0)); var o: Vector3 = a.pos; if la and pied: o.y = maxf(o.y, jv._sol(o.x, o.y, o.z))   # jamais sous la rue, même en côte
	if not pied: var n := auto_de(a.bord if a.bord >= 0 else i); if n: o = n.position
	a.nom.position = o + Vector3.UP * (2.12 if pied and a.f & 40 == 0 else (1.0 if pied else 2.3)); a.nom.modulate = Color(1, 0.3, 0.2) if a.f & 32 else Reseau.COUL[i]; a.nom.text = nom(i) + ("\nà terre" if a.f & 32 else ("\n" + "★".repeat(a.etoiles) if a.etoiles else ""))
	var au: Auto = auto_de(a.bord if a.bord >= 0 else i) if la and not pied and a.arme else null
	if au:   # penché à la fenêtre, l'arme à la main
		var g := 1.0 if a.bord < 0 else -1.0; var y: float = lerp_angle(c.rotation.y, a.yaw, 1 - exp(-dt * 14.0)); var rel := wrapf(a.yaw - au.cap, -PI, PI); c.visible = a.bord >= 0 or not (rel < -0.45 and rel > -2.7)
		if c.visible: c.armer(jv.armes, a.arme); Portiere.percher(c, au, g, 0 if a.bord < 0 else _place(i, a.bord), a.yaw, a.pit, dt, a.arme); a.perche = true
		return
	if a.get("perche", false): a.perche = false; Portiere.rentrer(c)
	if not c.visible: return
	var an: String = Perso.GESTES[mini(a.f >> 8, Perso.GESTES.size()) - 1] if a.f >> 8 and a.f & 8 == 0 else "lie" if a.f & 8 else ("boxe" if a.f & 4 else ("aim" if a.f & 2 else ("crouch" if a.f & 1 and a.mv < 0.2 else ""))); if a.arme: c.armer(jv.armes, a.arme)
	c.vivre({"x": o.x, "y": o.y, "z": o.z, "yaw": lerp_angle(c.rotation.y, a.yaw, 1 - exp(-dt * 14.0)), "an": an, "mv": a.mv if a.mv > 0.15 else 0.0, "arme": a.arme, "pit": a.pit, "coup": clampf(1.0 - a.coup / Coups.G[int(a.main) >> 1 & 7][0], 0, 1) if a.coup > 0 else 0.0, "main": int(a.main) & 1, "geste": int(a.main) >> 1 & 7, "pare": float(int(a.main) >> 4 & 1), "lev": jv.parcours.amis[i].lev if jv.parcours.amis.has(i) else 0.0}, dt, false)
func _place(i: int, bord: int) -> int:   # deux passagers : le premier devant, l'autre derrière
	var n := 0
	for k in A: if k < i and A[k].bord == bord: n += 1
	return mini(n + (1 if jv.passe == bord and Reseau.moi_i < i else 0), 1)
## une balle dans une voiture : la mienne, ou celle qu'un ami fait vivre. On n'abîme pas la voiture d'un ami.
func percer(a: Auto, l: Vector3, dmg: float) -> void:
	for id in F:
		if not is_same(F[id].n, a): continue
		var i: int = F[id].i; if F[id].a_lui or A.has(i) and A[i].auto == id: return
		envoyer(i, "perce", [id, l, dmg]); if a.modele != "police": vie.chercher(1)
		return
	vie.percer(a, l, dmg)
func _perce(i: int, id: int, l: Vector3, dmg: float) -> void:
	for a in vie.autos() + vie.flics.map(func(f): return f.a) + jv.gangs.voitures() + jv.laissees:
		if is_instance_valid(a) and a.num == id: var z := vie.autrui; vie.autrui = i; vie.percer(a, l, dmg); vie.autrui = z; return
## la voiture que conduit un ami, si on la voit
func auto_de(i: int) -> Auto:
	if i == Reseau.moi_i: return jv.auto
	if not A.has(i) or A[i].auto == 0: return null
	var e: Dictionary = F.get(A[i].auto, {}); return e.n if e and is_instance_valid(e.n) else null
## l'ami au volant près de qui on peut monter
func a_bord(p: Vector3) -> int:
	for i in A:
		if A[i].f & 16 == 0 or A[i].dans != -1: continue
		var a := auto_de(i); if a == null or a.vit.length() > 4.0: continue
		var q := p - a.position; var f := a.avant(); if Vector2(maxf(0, absf(q.dot(f)) - a.t().z / 2), maxf(0, absf(q.x * f.z - q.z * f.x) - a.t().x / 2)).length() < 2.2: return i
	return -1
func proprietaire(a: Auto) -> int:   # la voiture personnelle d'un ami, garée
	for e in F.values(): if e.auto and is_same(e.n, a) and e.a_lui: return e.i
	return -1

# ───── à qui sont les gens : au plus proche
## ce qu'on peut envoyer d'une fiche : ni objet, ni une autre personne (deux passants qui marchent ensemble se tiennent l'un l'autre : l'envoi ne finissait jamais)
func _sans_lien(q: Dictionary) -> Dictionary:
	var d := {}
	for k in q: if not k in ["avec", "gr"] and _envoyable(q[k], 0): d[k] = q[k]
	return d
func _envoyable(v: Variant, prof: int) -> bool:
	if v is Object or v is Callable or v is Signal or prof > 4: return false
	if v is Array: return v.all(func(x): return _envoyable(x, prof + 1))
	return not v is Dictionary or v.values().all(func(x): return _envoyable(x, prof + 1))
func _donner() -> void:
	var D := dehors(); if D.is_empty(): return
	var mieux := func(p: Vector3, loin: float, marge: float) -> int:
		var m := vie.dist(p) - marge; var r := -1
		for a in D: var e := Vector2(a.p.x - p.x, a.p.z - p.z).length(); if e < loin and e < m: m = e; r = a.i
		return r
	for q in vie.gens.duplicate():
		if q.get("rage", 0.0) > 0 or q.get("mains", 0.0) > 0 or q.has("appel") or vie.controle.get("q") == q or not q.n.modele in MODS: continue
		var i: int = mieux.call(q.n.position, 24.0, 4.0); if i < 0: continue
		vie.gens.erase(q); var d := _sans_lien(q)
		envoyer(i, "gens", [q.id, q.n.modele, q.n.position, d, q.n.get_meta("mine", -1), q.n.get_meta("flic", false), q.n.mu]); F[q.id] = {"n": q.n, "id": q.id, "auto": false, "mod": q.n.modele, "yaw": q.yaw, "cap": q.yaw, "p": q.n.position, "mv": q.n.vu.get("mv", 0.0), "an": str(q.n.vu.get("an", "")), "coup": 0.0, "main": 0, "i": i, "age": 0.0, "fant": true, "terre": q.terre, "flic": q.has("ronde")}
	for c in vie.circ.duplicate():
		if c.has("plan") or c.a.volee: continue
		var i: int = mieux.call(c.a.position, 34.0, 5.0); if i < 0: continue
		vie.circ.erase(c); _ceder(i, "circ", c.a, _sans_lien(c))
	for a in jv.laissees.duplicate():
		if not is_instance_valid(a) or a == jv.auto or a.vit.length() > 1.0: continue
		var i: int = mieux.call(a.position, 4.0, 0.6); if i < 0: continue
		jv.laissees.erase(a); if a.get_parent() != vie: a.reparent(vie)
		_ceder(i, "laissee", a, {})
func _ceder(i: int, n: String, a: Auto, d: Dictionary) -> void:
	if a.num == 0: a.num = vie.neuf()
	envoyer(i, n, [a.num, fiche(a), d]); F[a.num] = {"n": a, "id": a.num, "auto": true, "i": i, "p": a.position, "cap": a.cap, "v": a.vit, "age": 0.0, "f": int(a.phares), "garee": n == "laissee", "a_lui": false}
static func fiche(a: Auto) -> Dictionary: return {"m": a.modele, "c": a.coul if a.repeinte else null, "p": a.position, "cap": a.cap, "vit": a.vit, "etat": a.etat, "volee": a.volee, "connue": a.connue, "age": a.age, "essence": a.essence, "plaque": a.plaque, "coffre": a.coffre, "prep": a.prep, "pneus": a.pneus, "tun": a.tun, "casse": a.casse, "crasse": a.crasse}
func _auto_recue(id: int, f: Dictionary) -> Auto:
	if not Auto.CAT.has(f.get("m", "")): return null
	var a: Auto = null; if F.has(id): var e: Dictionary = F[id]; F.erase(id); if is_instance_valid(e.n): a = e.n
	if a == null: a = Auto.new(f.m, f.c); a.num = id; vie.add_child(a); a.poser(f.p, f.cap)
	a.vit = f.vit; a.etat = f.etat; a.volee = f.volee; a.connue = f.connue; a.age = f.age; a.essence = f.essence; a.plaque = f.plaque; a.coffre = f.coffre; a.prep = f.prep; a.pneus = int(f.get("pneus", 0)); var T := Garages.sain(f.get("tun", {})); if T: a.tuner(T, f.c)
	a.salir(float(f.get("crasse", 0.0))); a.abimer(f.get("casse")); if a.est_moto() and a.vit.length() > 1.0: a.piloter(Vie.PILOTES[id % Vie.PILOTES.size()])
	return a

# ───── les messages
func recu(i: int, n: String, a: Array) -> void:
	match n:
		"balle": jv.parcours.vue(i, a)
		"cine": if i == 0: Cinema.chez_ami(jv, a)
		"parc": if A.has(i) and a[0] is Array: A[i].parc = Garages.recu(a[0]); A[i].auto_i = int(a[1]); for e in F.values(): e.erase("tune")
		"tenue": if A.has(i) and str(a[0]).is_valid_identifier() and ResourceLoader.exists("res://assets/persos/%s.glb" % a[0]): A[i].tenue = [str(a[0]), str(a[1]), str(a[2]) if a.size() > 2 else ""]; if A[i].corps: A[i].corps.queue_free(); A[i].corps = null
		"gens":
			if _a_moi(int(a[0])): return
			var q: Dictionary = a[3]; var id := int(a[0]); if not a[1] in MODS: return
			var p: Perso = null; if F.has(id): p = F[id].n; F.erase(id)
			if not is_instance_valid(p) or p == null: p = _celui(a); p.position = a[2]
			if a.size() > 6: Mutile.poser(p, int(a[6]), true)
			q.n = p; q.id = id; p.visible = true; vie.gens.append(q); if q.has("clan"): jv.gangs.habiller(q)
		"circ": if not _a_moi(int(a[0])): var c: Dictionary = a[2]; c.a = _auto_recue(int(a[0]), a[1]); if c.a: vie.circ.append(c)
		"laissee": if not _a_moi(int(a[0])): var z := _auto_recue(int(a[0]), a[1]); if z: jv.laissees.append(z)
		"defi": jv.defis.recu(i, a)
		"bazar": jv.bazar.recu(i, a)
		"folie": jv.bazar.folies.score_de(i, a)
		"depart": jv.montee.invite(str(a[0]), nom(i))
		"golf":
			var t := clampi(int(a[0]), 0, Golf.n_trous() - 1); var c := clampi(int(a[1]), 0, 30); jv.dire("%s joue au golf, trou %d" % [nom(i), t + 1] if c == 0 else "%s, trou %d : %s (%d)" % [nom(i), t + 1, Parcours.nom_score(c, Golf.par(t)), c], "aide" if c == 0 else "or")
		"montee": if Montee.E.has(str(a[0])): jv.dire("%s : %s à « %s »" % [nom(i), Montee.chrono(clampf(float(a[1]), 1.0, 3599.0)), Montee.E[str(a[0])].n], "or")
		"repere": if a[0] is Vector3 and a[0].is_finite(): jv.guide.aller(a[0], str(a[1]).left(60)); jv.dire("%s te montre un endroit : %s" % [nom(i), str(a[1]).left(60)], "or")
		"main", "don", "mur": jv.complice.recu(i, n, a)
		"ciel":
			if str(a[0]) == "bord": jv.sons.jouer("porte"); jv.hud.carte("À bord", nom(i), "Décolle, et sème-les !")
			else: jv.ciel.recu(i, a)
		"bete": jv.nature.gibier.recu(i, a)
		"clan_hs": jv.gangs._hs[str(a[0])] = true
		"poing": for q in vie.gens: if q.id == int(a[0]) and A.has(i): jv.bagarre.encaisser(q, clampf(float(a[1]), 0, 200)); break
		"place":
			var k := int(a[0]); vie.parties[k] = true; if jv.ville.places[k].size() > 5: Membres.G().partis[str(jv.ville.places[k][5])] = int(jv.V.jour) + Membres.VOITURE
			if vie.garees.has(k): var g = vie.garees[k]; vie.garees.erase(k); if is_instance_valid(g) and g != jv.auto and not g.volee: g.queue_free()
		"tir": _tir(i, a)
		"perce": if a[1] is Vector3: _perce(i, int(a[0]), a[1], clampf(float(a[2]), 0, 400))
		"touche": _touche(i, int(a[0]), clampf(float(a[1]), 0, 400), str(a[2]) if a.size() > 2 else "")
		"cherche": if jv.piece == null and jv.detenu == null and jv.passe < 0: vie.chercher(clampi(int(a[0]), 1, 5))
		"releve": jv.relever(nom(i))
		"maison": maisons[int(a[0])] = a[1]
		"pris": _pris(int(a[0]), int(a[1]), a[2])
		"coupee": _fiche_maison(int(a[0])).coupee = true; if jv.piece is Maison and dans() == int(a[0]): jv.alerte = -1.0; jv.piece.alarme = false; jv.dire("%s a coupé l’alarme" % nom(i), "or")
		"bureau":
			var f := _fiche_maison(int(a[0])); match str(a[1]):
				"porte": f.get_or_add("portes", []).append(clampi(int(a[2]), 0, 9))
				"hs": f.hs = true
				"silence": f.reveil = false
			if dans() == int(a[0]): (jv.membres if jv.piece is Clubhouse else jv.bureaux).recu(str(a[1]), int(a[2]))
		"reveil": _fiche_maison(int(a[0])).reveil = true; if jv.piece is Maison and dans() == int(a[0]) and not jv.reveil: jv.reveiller()
		"fourgon": jv.fourgon.demande(i, str(a[0]), a[1])
		"fourgon_a_toi": jv.fourgon.prendre_main(a[0])
		"sac": jv.fourgon.sac_recu(float(a[0]), bool(a[1]))
		"boum": jv.fourgon.boum_vu(a[0])
		"essai": essais[i] = int(a[0])
func _tir(i: int, a: Array) -> void:
	if not A.has(i) or A[i].dans != dans() or not Donnees.ARMES.has(a[0]): return
	tirs += 1; var o: Vector3 = a[1]; jv.armes._eclat(o, (a[2][0] - o) if a[2] else Vector3.ZERO); for z in a[2].slice(0, 4): jv.armes.trace(o, z)
	jv.sons.jouer("tir_" + str(a[0]), o); vie.effrayer(o, 45.0)
func _touche(i: int, id: int, x: float, part := "") -> void:   # un ami a tiré sur quelqu'un qui est encore chez moi : la police le cherche lui, pas moi
	for q in vie.agents + vie.gens + jv.fourgon.gardes:
		if q.get("id", 0) != id: continue
		if Mutile.BIT.has(part): Mutile.couper(q.n, part)
		var z := vie.autrui; vie.autrui = i; vie._blesser(q, x, part); vie.autrui = z; return
func toucher(q: Dictionary, x: float, part := "") -> void: envoyer(q.i, "touche", [q.id, x, part]); vie.chercher(3 if q.get("flic", false) or q.has("garde") else 2)

# ───── cambrioler ensemble : ce que l'un prend n'est plus là pour l'autre
func _fiche_maison(id: int) -> Dictionary:
	if not maisons.has(id) or maisons[id].jour != int(jv.V.jour): maisons[id] = {"jour": int(jv.V.jour), "pris": {}, "coupee": false, "reveil": false}
	return maisons[id]
func habitee(id: int) -> bool: return A.values().any(func(a): return a.dans == id)
func prendre(b: Dictionary) -> void:
	if not actif(): return
	var h := hash(b.p); var r: Array = [b.pris, b.obj, b.cash]; _fiche_maison(int(jv.bat.id)).pris[h] = r; dit("pris", [int(jv.bat.id), h, r])
func _pris(id: int, h: int, r: Array) -> void:
	_fiche_maison(id).pris[h] = r; if jv.piece is Maison and dans() == id: _appliquer(jv.piece)
func _appliquer(M: Maison) -> void:
	var P: Dictionary = _fiche_maison(int(jv.bat.id)).pris
	for b in M.butins: var r = P.get(hash(b.p)); if r is Array: b.pris = r[0]; b.obj = r[1]; b.cash = r[2]; if b.pris and b.has("noeud") and is_instance_valid(b.noeud): b.noeud.queue_free()
func entrer(M: Maison) -> void:   # un ami est peut-être déjà passé
	if not actif(): return
	_appliquer(M); if _fiche_maison(int(jv.bat.id)).coupee: M.alarme = false; jv.alerte = -1.0

# ───── ce qu'on peut faire pour un ami
func actions(R: Array, p: Vector3) -> void:
	for i in A:
		var a: Dictionary = A[i]; if a.dans != dans() or a.f & 32 == 0: continue
		var e: float = p.distance_to(a.p); if e < 2.3: R.append(JeuVille._a("relever%d" % i, "Relever %s" % nom(i), e * 0.1, 2.5, func(): envoyer(i, "releve", []); jv.sons.jouer("zip"); jv.dire("%s est debout" % nom(i), "or")))
## quelqu'un peut-il encore venir me relever ?
func secours() -> bool: return actif() and A.values().any(func(a): return a.dans == dans() and a.f & 32 == 0 and a.p.distance_to(jv.ici()) < 160.0)
