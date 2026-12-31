class_name Gangs extends Node3D
## Les bandes rivales dans la rue : elles tiennent leurs coins, attaquent les tiens, te cherchent en voiture, gardent des commerces. Et le convoi du cartel.
## Un homme d'une bande est un passant de Vie avec la clé « clan » : {g: bande, r: rôle, k: coin ou commerce, i, arme, post: où il se tient, hs: hors de combat, cle}.
## Rôles : coin (il tient un coin), attaque (il vient prendre le tien), porte (il garde un commerce), descente (il te cherche). Règles et nombres : Bandes.
const VUE := 95.0
const ID := 8000000            # numéros fixes : à plusieurs, personne n'apparaît deux fois
const ROLES := ["coin", "attaque", "porte", "descente", "op", "site", "alerte"]
const SEMER := 200.0           # une voiture de la bande te perd à cette distance
const DUREE := 5.0             # heures pour livrer le cartel
const MOTS := {
	"post": ["« T’as rien à faire ici. »", "« Avance. »", "« C’est chez nous, ici. »", "« Qu’est-ce que tu regardes ? »"],
	"attaque": ["« Dégagez, c’est à nous ! »", "« Fini de vendre ici ! »", "« Il est là ! »"],
	"descente": ["« C’est lui ! »", "« Tu croyais qu’on t’oublierait ? »", "« Cette fois, tu vas payer ! »"],
	"site": ["« Propriété privée ! »", "« Qui t’a dit de venir ici ? »", "« Lâche ça ! »"],
	"alerte": ["« Qui t’a appelé, toi ? »", "« C’est à nous, maintenant ! »", "« Rentre chez toi ! »"],
	"porte": ["« Le magasin est sous protection. »", "« Il ne te doit plus rien. »"],
	"clients": ["« Tu vends chez nous, là ? »", "« Encore un client et on te sort. »"]}
var jv: JeuVille
var vie: Vie
var autos: Array = []          # leurs voitures : comme celles de la police, plus {g, n: hommes à bord, but, t, loin}
var van: Auto                  # le chargement du cartel
var depart := Vector3.ZERO
var _hs := {}                  # clés de ceux qui ont eu leur compte
var _t := 0.0
var _prochaine := 90.0         # secondes avant qu'une bande en colère pense à toi
var _ventes := {}
var _vol := 0.0
var _rdv: Array = []           # les hommes du cartel qui attendent
var _num := 0

func _init(v: JeuVille) -> void: jv = v; vie = v.vie; name = "Gangs"
func V() -> Dictionary: return jv.V
func voitures() -> Array: return autos.map(func(f): return f.a) + ([van] if est_van() else [])
func est_van() -> bool: return is_instance_valid(van) and van != null and not van.is_queued_for_deletion()

# ───── un homme d'une bande
static var _tissu := {}
static func de_id(id: int) -> String: return Bandes.GANGS.keys()[(id / 1000) % 10 % Bandes.GANGS.size()] if id >= ID and id < ID + 70000 else ""
static func _id(r: String, g: String, x: int) -> int: return ID + ROLES.find(r) * 10000 + Bandes.GANGS.keys().find(g) * 1000 + x % 1000
## le brassard à la couleur de la bande
static func brassard(n: Perso, g: String) -> void:
	if g == "" or n.has_meta("clan"): return
	n.set_meta("clan", g); if not _tissu.has(g): var m := StandardMaterial3D.new(); m.albedo_color = Color(Bandes.GANGS[g].coul); m.roughness = 0.9; m.emission_enabled = true; m.emission = Color(Bandes.GANGS[g].coul); m.emission_energy_multiplier = 0.12; _tissu[g] = m
	for c in ["L", "R"]:
		var b := BoneAttachment3D.new(); n.sq.add_child(b); b.bone_name = "Bip01 %s UpperArm" % c; var x := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.074; y.bottom_radius = 0.070; y.height = 0.085; y.radial_segments = 14; y.rings = 1; x.mesh = y; x.material_override = _tissu[g]; x.position.x = 0.15; x.rotation.z = PI / 2; x.layers = 2; b.add_child(x)
func habiller(q: Dictionary) -> void:   # aussi quand un ami nous le passe
	brassard(q.n, q.clan.g); if q.clan.arme and q.n.gk == "": q.n.armer(vie.decor, "xd")
func _homme(r: String, g: String, k: String, i: int, id: int, p: Vector3, post: Vector3, cle: String, arme: bool) -> Dictionary:
	var M: Array = Bandes.GANGS[g].mods; var chef := i == 0 and not vie.gens.any(func(z): return z.mod == M[0])   # un seul chef à la fois
	var m: String = M[0] if chef else M[1 + i % 3]; var n := Perso.new(m); n.set_meta("mod", m); n.variante = i % 3; n.equiper(null); vie.add_child(n); n.position = Vector3(p.x, Ville.sol(p.x, p.z), p.z)
	var q := {"n": n, "b": Ville.case(p), "k": i % 4, "s": 1, "v": 1.3, "terre": 0.0, "fuit": 0.0, "yaw": atan2(post.x - p.x, post.z - p.z) if r != "coin" else 0.0, "dec": 0.3, "id": id, "mod": m, "cran": 0.95, "clan": {"g": g, "r": r, "k": k, "i": i, "arme": arme, "post": post, "hs": false, "cle": cle}}
	habiller(q); vie.gens.append(q); return q
func _la(id: int) -> bool: return vie.gens.any(func(q): return q.id == id) or vie.fant.any(func(q): return q.id == id)
func miens(r: String, k: String) -> Array: return vie.gens.filter(func(q): return q.has("clan") and q.clan.r == r and q.clan.k == k and not q.clan.hs)
func debout(r: String, k: String, base: int) -> int:   # chez moi, et chez les amis
	return miens(r, k).size() + vie.fant.filter(func(q): return q.id >= base and q.id < base + 10 and q.terre <= 0 and q.an != "lie").size()
func colere(r: String, k: String) -> void:
	var b := false
	for q in miens(r, k): if q.get("rage", 0.0) <= 0: jv.bagarre.enrager(q); if not b and MOTS.has(r): b = true; jv.bagarre.bulle(q, MOTS[r].pick_random())
func bouger(q: Dictionary, p: Vector3, an: String, mv: float, dt: float) -> void:
	q.n.vivre({"x": p.x, "y": lerpf(q.n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": an, "mv": mv, "arme": "xd" if q.clan.arme and an == "aim" else "", "pit": 0.0}, dt, false)

# ───── appelé par Vie pour chaque homme ; vrai : on s'est occupé de lui
func vivre(q: Dictionary, dt: float) -> bool:
	var c: Dictionary = q.clan
	if q.terre > 0 or q.get("pv", 100.0) <= 0:
		if not c.hs: perdu(q)
		return false
	if c.hs:
		q.rage = 0.0; if q.fuit <= 0: q.fuit = 12.0
		return false
	if q.get("mains", 0.0) > 0: q.mains = 0.0
	var p: Vector3 = q.n.position; var moi := vie.moi; var e := vie.dist(p); var libre_: bool = jv.piece == null and jv.etat != "noir"
	if vie.etoiles >= 3 and vie.vus and e < 40: perdu(q); jv.bagarre.fuir(q); return false   # la police arrive en force : chacun pour soi
	if q.fuit > 0: q.fuit = 0.0; if vie.arme and e < 30.0 or q.get("pv", 100.0) < 100: colere(c.r, c.k)   # un coup de feu ne les fait pas partir
	if q.get("rage", 0.0) > 0:
		if e < 30.0 and libre_: q.rage = maxf(q.rage, 8.0)
		if c.arme: return _tirer(q, dt)
		if vie.auto == null: return jv.bagarre.vivre(q, dt)
	if q.get("choc", 0.0) > 0 or q.get("stop", 0.0) > 0: return jv.bagarre.vivre(q, dt)
	var but: Vector3 = c.post; var att: bool = c.r in ["attaque", "descente"]
	if att:
		var voit: bool = libre_ and jv.j.terre <= 0 and e < (40.0 if c.r == "descente" else 22.0)
		if voit and e < 15.0 and (vie.auto == null or c.arme): colere(c.r, c.k)
		if voit: but = moi
		elif c.r == "descente" and est_van(): but = van.position + Vector3(1.7, 0, 0)
	elif libre_ and vie.auto == null and e < 8.0 and not Bandes.treve(c.g):
		if (Bandes.etat(c.g).haine >= Bandes.ARMES or c.r == "alerte") and vie._voit(p + Vector3.UP * 1.6, moi + Vector3.UP * 1.3): colere(c.r, c.k)
		elif not q.has("vu_moi"): q.vu_moi = true; if int(c.i) == 0: jv.bagarre.bulle(q, MOTS[c.r if c.r in ["porte", "site"] else "post"].pick_random())
	var d := Vector3(but.x - p.x, 0, but.z - p.z); var l := d.length(); var mv := 0.0; var an := ""
	if l > (1.2 if att else 0.35):
		mv = 4.2 if att and l > 6.0 else 1.5; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 7)); var z := jv.bagarre._glisse(p, d / l * minf(l, mv * dt))
		if z == p: z = jv.bagarre._glisse(p, Vector3(d.z, 0, -d.x) / l * mv * dt * (1.0 if int(c.i) % 2 else -1.0)); if z == p: mv = 0.0
		p = z
	else:
		var y: float = atan2(moi.x - p.x, moi.z - p.z) if e < 7.0 else [0.25, -0.4, 0.9, -0.9][int(c.i) % 4]; q.yaw = lerp_angle(q.yaw, y, 1 - exp(-dt * 4)); an = "phone" if int(c.i) == 2 and e > 7.0 else ""
	bouger(q, p, an, mv, dt); return true
## armé : il garde ses distances et tire
func _tirer(q: Dictionary, dt: float) -> bool:
	var p: Vector3 = q.n.position; var moi := vie.moi; var d := Vector3(moi.x - p.x, 0, moi.z - p.z); var e: float = d.length(); q.rage -= dt; q.cd = q.get("cd", 1.2) - dt; q.choc = maxf(0.0, q.get("choc", 0.0) - dt * 3.2)
	if e > 45.0 or jv.piece: q.rage = 0.0; return true
	q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 8)); var voit := vie._voit(p + Vector3.UP * 1.5, moi + Vector3.UP * 1.2); var mv := 0.0
	if not voit or e > 15.0: mv = 3.6; p = jv.bagarre._glisse(p, d / e * mv * dt)
	elif q.cd <= 0 and q.choc <= 0: q.cd = randf_range(1.1, 2.1); _balle(q.n, e, 0.46)
	bouger(q, p, "aim" if voit and mv == 0 else "", mv, dt); return true
func _balle(n: Perso, e: float, juste: float) -> void:
	var a := vie.auto; var ok := randf() < clampf(juste - e * 0.012 - vie.allure * 0.05, 0.06, 0.5); vie.effrayer(n.position, 40.0)
	if a:
		jv.armes.riposte(n, a.position + Vector3.UP * 0.8, ok)
		if ok and jv.auto == a: _tole(a)
	elif jv.j.terre <= 0: vie.evt.emit("tir", {"n": n, "ok": ok})
func _tole(a: Auto) -> void: a.etat = maxf(0.0, a.etat - 0.030); jv.sons.jouer("tole", a.position, -6.0); jv.hud.secousse = maxf(jv.hud.secousse, 0.25); if randf() < 0.25: jv.blesser(4.0)

## il a eu son compte : assommé, tué, ou il a filé
func percee(a: Auto, touche: bool, hs: bool) -> bool:   # une balle dans leur voiture
	for f in autos:
		if f.a != a: continue
		f.tire = true
		if touche: f.n -= 1; jv.sons.jouer("aie", a.position)
		if hs: a.etat = minf(a.etat, 0.29)
		if f.n <= 0: _laisser(f); _fini(f, "Plus personne au volant"); Progression.gain("bande", "", 0.5)
		return true
	return false
func perdu(q: Dictionary) -> void:
	var c: Dictionary = q.clan; c.hs = true; _hs[c.cle] = true; jv.coop.dit("clan_hs", [c.cle]); var base := int(q.id) - int(c.i)
	for z in vie.gens: if z.has("clan") and z.clan.r == c.r and z.clan.k == c.k and not z.clan.hs and z.get("rage", 0.0) <= 0: jv.bagarre.enrager(z)
	match c.r:
		"coin": Bandes.un_de_moins(c.k); if debout("coin", c.k, base) == 0: Bandes.chasser(c.k); jv.sons.jouer("sting")
		"attaque":
			if V().attaque == null or V().attaque.k != c.k: return
			V().attaque.reste = int(V().attaque.reste) - 1; if V().attaque.reste <= 0: Bandes.repousser(); jv.sons.jouer("ok")
		"op": Roles.un_de_moins(); jv.sons.jouer("ok")
		"alerte": Alertes.un_de_moins(); jv.sons.jouer("ok")
		"porte": Bandes.hair(c.g, 3.0); if debout("porte", c.k, base) == 0: Bandes.liberer(c.k)
		"descente": if miens("descente", c.k).is_empty() and not autos.any(func(f): return f.g == c.g and f.n > 0): _calmes(c.g, 18.0); Progression.gain("bande", "", 0.6); jv.dire("« %s » ont leur compte. Pour l’instant" % Bandes.GANGS[c.g].n, "or")
func _calmes(g: String, x: float) -> void: Bandes.hair(g, -x); _prochaine = maxf(_prochaine, 240.0); jv.garder()

# ───── ceux qu'on doit voir ici
func _peupler() -> void:
	var p := jv.ici(); var v := V(); var jour := int(v.jour); var n := 0
	for k in Empire.POINTS:
		n += 1; var o := jv.point(k); if o.distance_to(p) > VUE: continue
		if Bandes.tient(k):
			var g := Bandes.de(k)
			for i in Bandes.combien(k):
				var id := _id("coin", g, n * 10 + i); var cle := "%d-%d" % [id, jour]; if _hs.has(cle) or _la(id): continue
				var ou := o + Vector3(-1.4 + i * 1.35, 0, 0.4 * (i % 2)); _homme("coin", g, k, i, id, ou, ou, cle, Bandes.arme(g, i))
		if v.attaque != null and v.attaque.k == k:
			var a: Dictionary = v.attaque; a.fin = maxf(a.fin, Empire.temps() + 0.4)   # quelqu'un est là : c'est ici que ça se règle
			for i in int(a.n):
				var id := _id("attaque", a.g, n * 10 + i); var cle := "%d-%.2f" % [id, float(a.deb)]
				if _hs.has(cle) or _la(id) or miens("attaque", k).size() >= int(a.reste): continue
				var s := 1.0 if i % 2 else -1.0; _homme("attaque", a.g, k, i, id, o + Vector3(s * (17.0 + i * 1.5), 0, 0.5 * i), o + Vector3(-1.2 + i * 1.1, 0, 0.6), cle, Bandes.arme(a.g, i))
	jv.crise.hommes(p); var co := Roles.coup()
	if co and co.bras == "" and jv.ville.lieux.has(co.ou):
		var o: Vector3 = jv.place_de(co.ou)[0]
		if o.distance_to(p) < VUE:
			for i in int(co.nb):
				var id := _id("op", co.g, i); var cle := "%d-%.2f" % [id, float(co.deb)]; if _hs.has(cle) or _la(id) or miens("op", co.ou).size() >= int(co.reste): continue
				var ou := o + Vector3(-3.0 + i * 1.7, 0, 1.2 * (i % 2)); _homme("op", co.g, co.ou, i, id, ou, ou, cle, i == 0 and Progression.palier() >= 2)
	n = 0
	for m in v.rackets:
		n += 1; var r: Dictionary = v.rackets[m]; if not r.get("garde", false): continue
		var o := Vector3(r.x, 0, r.z); if o.distance_to(p) > VUE: continue
		for i in 2:
			var id := _id("porte", r.clan, (absi(hash(m)) % 99) * 10 + i); var cle := "%d-%d" % [id, jour]; if _hs.has(cle) or _la(id): continue
			var de: Vector3 = o - _porte_de(o); de.y = 0; var f := de.normalized() if de.length() > 0.2 else Vector3(0, 0, 1); var ou := _porte_de(o) + f * 1.3 + Vector3(f.z, 0, -f.x) * (1.1 - 2.2 * i); _homme("porte", r.clan, m, i, id, ou, ou, cle, Bandes.arme(r.clan, i))
func _porte_de(p: Vector3) -> Vector3: var L := jv._portes(p); return L[0].porte if L else p

# ───── parler, et ce qu'on peut faire
func actions(p: Vector3, L: Array) -> void:
	var q := _proche(p); if q.is_empty() or jv.armes.vise(): return
	var c: Dictionary = q.clan; if c.r in ["coin", "porte"]: L.append(JeuVille._a("clan", "Parler à %s" % (Bandes.GANGS[c.g].chef if int(c.i) == 0 and c.r == "coin" else "l’homme de « %s »" % Bandes.GANGS[c.g].n), 0.3, 0.3, func(): jv.ouvrir("clan", {"g": c.g, "k": c.k, "r": c.r})))
func _proche(p: Vector3) -> Dictionary:
	var b := {}; var m := 2.6; for q in vie.gens: if q.has("clan") and not q.clan.hs and q.terre <= 0 and q.get("rage", 0.0) <= 0: var e: float = q.n.position.distance_to(p); if e < m: m = e; b = q
	return b
func longue() -> bool: return jv.armes.sortie and not jv.armes.arme() in Campagne.POCHE
func intimider(k: String) -> int:
	var x := Bandes.intimider(k, longue()); if x == 0: colere("coin", k)
	if x == 1: for q in miens("coin", k): q.clan.hs = true; _hs[q.clan.cle] = true; q.fuit = 16.0
	return x
func partir(k: String) -> void:   # payés pour s'en aller, sans rancune
	for q in miens("coin", k): q.clan.hs = true; _hs[q.clan.cle] = true; q.fuit = 16.0
func vendu(k: String) -> void:   # tu vends sur leur coin
	if not Bandes.tient(k) or Bandes.treve(Bandes.de(k)): return
	_ventes[k] = int(_ventes.get(k, 0)) + 1; Bandes.hair(Bandes.de(k), 2.0); var L := miens("coin", k); if L.is_empty(): return
	if _ventes[k] in [2, 4]: jv.bagarre.bulle(L[0], MOTS.clients[0 if _ventes[k] == 2 else 1])
	if _ventes[k] >= 5: _ventes[k] = 0; colere("coin", k)

# ───── ils te cherchent en voiture
func lancer(g: String, n: int, but := "joueur") -> void:
	var a := Auto.new(Bandes.GANGS[g].autos[randi() % 2], Color("141518")); vie.add_child(a); a.lisse = 1.15; var f := {"a": a, "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0, "g": g, "n": n, "but": but, "t": 0.0, "loin": 0.0, "cd": 2.0, "k": "d%d" % Vie.neuf()}; autos.append(f); vie._placer(f)
	jv.sons.jouer("sting"); jv.dire("Une voiture de « %s » te suit !" % Bandes.GANGS[g].n, "bad")
func _descendre(f: Dictionary) -> void:
	var a: Auto = f.a; var B := Basis(Vector3.UP, a.cap)
	for i in f.n:
		_num += 1; var p := a.position + B * Vector3((a.t().x / 2 + 0.6) * (1 if i % 2 else -1), 0, 0.5 - 1.3 * (i / 2)); _homme("descente", f.g, f.k, i, _id("descente", f.g, Reseau.moi_i * 300 + _num % 300), p, vie.moi, "%s-%d" % [f.k, i], Bandes.arme(f.g, i) or f.but == "van" and i == 0)
	f.n = 0; jv.sons.jouer("porte", a.position); colere("descente", f.k)
func _laisser(f: Dictionary) -> void:   # vide, elle est à qui la prend
	autos.erase(f); f.a.volee = true; f.a.gaz = 0.0; f.a.vit = Vector2.ZERO; f.a.reparent(jv); jv.laissees.append(f.a)
func _rouler(f: Dictionary, dt: float) -> void:
	var a: Auto = f.a; var cible := vie.moi; var e := vie.dist(a.position); f.t += dt; f.cd -= dt; var voit := e < 60 and vie._voit(a.position + Vector3.UP * 1.4, cible + Vector3.UP * 1.3); var au: Auto = vie.auto; f.loin = f.loin + dt if e > SEMER or jv.piece else 0.0
	if a.etat < 0.3:
		if e < 45: _descendre(f); _laisser(f)
		else: autos.erase(f); a.queue_free(); _fini(f, "Leur voiture est hors d’usage")
		return
	if f.loin > 6.0 or f.t > 130.0 or vie.etoiles >= 3: autos.erase(f); a.queue_free(); _fini(f, "Tu as semé « %s »" % Bandes.GANGS[f.g].n); return
	var arret: bool = au == null or au.vit.length() < 1.5; var vm := 27.0
	# elle n'avance plus vers quelqu'un qui ne bouge pas : loin, elle revient par une autre rue ; tout près, ils finissent à pied
	if not arret or voit or e < f.get("mieux", 1e9) - 5.0: f.mieux = e; f.rien = 0.0
	else: f.rien = f.get("rien", 0.0) + dt
	if f.rien > 6.0 and jv.piece == null:
		if e < 45.0: _descendre(f); _laisser(f); return
		vie._placer(f); f.rien = 0.0
	if voit and arret and e < 16.0: vm = 0.0
	elif voit and au and e < 14.0: vm = maxf(9.0, au.vit.length() + 3.5)
	vie._conduire_flic(f, dt, cible if voit and e < 48 else vie._chemin(a, cible), vm)
	if vm == 0.0 and a.vit.length() < 1.5: _descendre(f); _laisser(f); return
	if voit and au and e < 26.0 and f.cd <= 0 and (Bandes.etat(f.g).haine >= Bandes.ARMES or f.but == "van" or f.get("tire", false)):
		f.cd = randf_range(1.0, 2.0); var ok := randf() < clampf(0.5 - e * 0.012, 0.1, 0.45); jv.portiere.tire_sur_toi(f, ok)
func _fini(f: Dictionary, mot: String) -> void: _calmes(f.g, 8.0); jv.dire(mot, "or")

# ───── le convoi du cartel : un Duster chargé, un rendez-vous dans la zone industrielle, et des gens que ça intéresse
func charger(d: String, q: float) -> bool:
	if not Progression.acces("cartel") or not Empire.charger_convoi(d, q): return false
	var L := jv.ville.places.filter(func(x): return Ville.ilot(x[0], x[1]) == "I" and Vector2(x[0] - jv.ville.lieux.planque.porte.x, x[1] - jv.ville.lieux.planque.porte.z).length() > 480.0); var o: Array = L.pick_random()
	V().convoi.merge({"par": Progression.moi(), "ou": [o[0], o[1], o[2]], "limite": Empire.temps() + DUREE}); _van(); jv.gps = van.position; jv.garder(); return true
func a_moi_convoi() -> bool: return V().convoi != null and V().convoi.get("par", "") == Progression.moi() and V().convoi.has("ou")
func rdv() -> Vector3: var o: Array = V().convoi.ou; return Vector3(o[0], Ville.sol(o[0], o[1]) + 0.02, o[1])
func _van() -> void:
	var p := jv.libre(jv.ville.lieux.planque.porte); van = Auto.new("duster", Color("33383b")); jv.add_child(van); van.poser(p[0], p[1]); van.volee = true; van.age = -1e6; depart = van.position; _vol = 0.0
func annuler() -> void:   # la marchandise rentre, le cartel n'aime pas attendre
	Empire.rendre_convoi(); V().cartel = maxf(0, V().cartel - 8.0); _oter_van(); jv.garder()
func _oter_van() -> void:
	if not est_van(): return
	if jv.auto == van: jv._descendre()
	van.queue_free(); van = null
func echec(mot: String) -> void:
	if V().convoi == null: return
	Empire.finir_convoi(false); jv.dire(mot, "bad"); jv.sons.jouer("sting"); if est_van(): if jv.auto == van: jv._descendre()
	if est_van(): van.modele = "duster"; jv.laissees.append(van); van.age = 0.0; van = null
func saisie(ou: Vector3) -> void: if a_moi_convoi() and est_van() and van.position.distance_to(ou) < 150.0: Empire.finir_convoi(false); _oter_van(); jv.dire("Le chargement du cartel est saisi", "bad")
func au_volant(a: Auto, L: Array) -> void:
	if est_van() and a == van and a_moi_convoi() and a.position.distance_to(rdv()) < 15.0: L.append(JeuVille._a("cartel", "Remettre la marchandise : %s" % Campagne.eur(V().convoi.prix), 0.0, 1.6, livrer))
func au_coup(p: Vector3, a: Auto, L: Array) -> void:   # sa part du gros coup, sur place
	var c := Roles.coup(); if c.is_empty() or not jv.ville.lieux.has(c.ou): return
	var e: float = p.distance_to(jv.place_de(c.ou)[0])
	if a and e < 22.0 and c.chauffeur == "" and a.volee and a != jv.mienne: L.append(JeuVille._a("part_auto", "Laisser cette voiture pour le coup", 0.0, 1.0, _part_auto.bind(a)))
	if a == null and e < 7.0 and c.chimiste == "": var g: float = V().sac.get(c.d, {"g": 0.0}).g; L.append(JeuVille._a("part_doses", "Remettre %d %s de %s" % [int(c.q), Empire.DROGUES[c.d].u, Empire.DROGUES[c.d].n.to_lower()] if g >= c.q else "Il faut %d %s de %s (tu en as %d)" % [int(c.q), Empire.DROGUES[c.d].u, Empire.DROGUES[c.d].n.to_lower(), int(g)], e * 0.3, 1.0, _part_doses))
func _part_auto(a: Auto) -> void:
	if vie.etoiles: jv.dire("Pas avec la police derrière toi", "bad"); return
	if jv.auto == a: jv._descendre()
	jv.laissees.erase(a); a.queue_free(); jv.sons.jouer("ok"); Roles.fait("chauffeur"); jv.garder()
func _part_doses() -> void:
	var c := Roles.coup(); if V().sac.get(c.d, {"g": 0.0}).g < c.q: jv.sons.jouer("non"); return
	Empire.retirer(V().sac, c.d, c.q); jv.sons.jouer("sac"); Roles.fait("chimiste"); jv.garder()
func livrer() -> void:
	if vie.etoiles or autos: jv.dire("« Tu nous amènes du monde ? Débarrasse-t’en d’abord. »", "bad"); return
	var x := Empire.finir_convoi(true); jv._descendre(); van.queue_free(); van = null; jv.gps = null; jv.sons.jouer("billets"); jv.hud.carte("Livré", "Le cartel paie %s" % Campagne.eur(x), "Confiance : %d sur 100" % int(V().cartel)); jv.garder()
func _convoi(dt: float) -> void:
	if not a_moi_convoi():
		if est_van(): _oter_van()
		return
	if not est_van(): _van()
	var c: Dictionary = V().convoi
	if van.etat <= 0.03: echec("Le chargement a brûlé avec le moteur. Le cartel est furieux"); return
	if Empire.temps() > float(c.limite): jv.dire("Le cartel n’a pas attendu. La marchandise rentre au QG", "bad"); annuler(); return
	if jv.auto == van and c.embuscade and van.position.distance_to(depart) > 220.0:
		c.embuscade = false; var g := "loups"; for k in Bandes.GANGS: if not Bandes.treve(k) and Bandes.etat(k).haine > Bandes.etat(g).haine: g = k
		lancer(g, 3, "van"); if c.prix > 60000.0: lancer(g, 2, "van")
		jv.hud.conseil("Ils veulent le chargement. Sème-les, ou arrête-toi et règle ça. Si la voiture casse, tout est perdu.", 9.0)
	if jv.auto != van and vie.gens.any(func(q): return q.has("clan") and q.clan.r == "descente" and not q.clan.hs and q.n.position.distance_to(van.position) < 3.2):
		_vol += dt
		if _vol > 6.0: echec("Ils sont repartis avec le chargement")
	else: _vol = maxf(0.0, _vol - dt)
func _attendre() -> void:   # ceux du cartel, au rendez-vous
	var la: bool = a_moi_convoi() and rdv().distance_to(jv.ici()) < 110.0
	if not la: for q in _rdv: if is_instance_valid(q): q.queue_free()
	if not la: _rdv = []; return
	if _rdv: return
	var o: Array = V().convoi.ou; var B := Basis(Vector3.UP, o[2]); var a := Auto.new("classeg", Color("0c0d10")); jv.add_child(a); a.poser(rdv(), o[2]); a.eclairer(true); _rdv.append(a)
	for i in 3: var p := rdv() + B * Vector3([-1.9, 1.9, 0.3][i], 0, [0.8, -0.3, 3.1][i]); _rdv.append(jv._figurant(["Business_Male_03", "Security_Male_01", "Business_Male_06"][i], p, o[2] + [0.2, -0.3, 0.0][i], ["idle_neutral_01", "idle_look_around_01", "cell_phone_talk_01"][i]))

# ───── chaque image
func pas(dt: float) -> void:
	for f in autos.duplicate(): _rouler(f, dt)
	_convoi(dt); if jv.piece or jv.detenu: return
	_t -= dt; if _t <= 0: _t = 0.7; _peupler(); _attendre()
	if vie.etoiles or jv.robot or autos or V().convoi != null or not Dehors.dedans(jv.ici().x, jv.ici().z): return
	_prochaine -= dt; if _prochaine > 0: return
	_prochaine = randf_range(60.0, 130.0); chercher()
func chercher() -> bool:   # la bande la plus fâchée se décide, ou pas
	var g := ""; for k in Bandes.GANGS: if Bandes.etat(k).haine >= Bandes.CHERCHE and not Bandes.treve(k) and (g == "" or Bandes.etat(k).haine > Bandes.etat(g).haine): g = k
	if g == "" or randf() > Bandes.etat(g).haine / 140.0: return false
	lancer(g, 2 + int(Bandes.etat(g).haine > 75)); return true
func reperes() -> Array:   # [où, texte, couleur, sur la carte]
	var L := jv.recit.reperes(); L.append_array(jv.crise.reperes()); var v := V()
	if v.attaque != null: L.append([jv.point(v.attaque.k), "%s attaqué, encore %d" % [Empire.POINTS[v.attaque.k].n, int(v.attaque.reste)], Color("ff4a3a"), "!"])
	var co := Roles.coup(); if co and jv.ville.lieux.has(co.ou): L.append([jv.place_de(co.ou)[0] + Vector3.UP * 2.4, "%s, encore %d h" % [co.n, ceili(float(co.fin) - Empire.temps())], Color("ffb23a"), "!"])
	if a_moi_convoi():
		if est_van() and jv.auto != van: L.append([van.position + Vector3.UP * 1.8, "Le chargement du cartel", Hud.OR, "C"])
		L.append([rdv() + Vector3.UP * 2.4, "Rendez-vous du cartel", Color("e8c060"), "R"])
	for n in v.rackets: if v.rackets[n].get("garde", false): L.append([Vector3(v.rackets[n].x, 2.4, v.rackets[n].z), n.capitalize() + ", protégé", Color(Bandes.GANGS[v.rackets[n].clan].coul), "!"])
	return L
func objectif() -> String:
	var v := V(); if autos: return "Une voiture te suit : sème-la, ou arrête-toi et bats-toi"
	if vie.gens.any(func(q): return q.has("clan") and q.get("rage", 0.0) > 0): return "Bats-toi, ou cours : ils finissent par lâcher"
	if v.attaque != null: return "Va défendre %s : encore %d homme%s" % [Empire.POINTS[v.attaque.k].n, int(v.attaque.reste), "s" if v.attaque.reste > 1 else ""]
	var co := Roles.coup(); if co: for r in Roles.R: if co[r] == "" and (r in Roles.de() or not Reseau.a_plusieurs()): return "%s : %s" % [co.n, (Roles.R[r].part as String).to_lower() + (" (%d %s de %s)" % [int(co.q), Empire.DROGUES[co.d].u, Empire.DROGUES[co.d].n.to_lower()] if r == "chimiste" else "")]
	if a_moi_convoi(): return "Conduis le chargement au rendez-vous du cartel" if jv.auto == van else "Monte dans le Duster chargé, devant le QG"
	return ""
