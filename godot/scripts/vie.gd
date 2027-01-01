class_name Vie extends Node3D
## La rue : circulation, voitures garées, passants, et la police quand elle te cherche. Tout vit autour du joueur et disparaît au loin.
signal evt(n: String, d: Variant)      # "renverse", "repere", "perdu", "arrete", "sirene", "tir", "atterre"
const VOIE := 1.95                     # écart à l'axe de la rue, à droite
const GENS := ["Female_Adult_01", "Male_Adult_05", "Female_Adult_04", "Male_Adult_13", "Business_Male_02", "Female_Adult_08", "Male_Adult_01", "Business_Female_03", "Female_Adult_11", "Male_Adult_18", "Male_Adult_08", "Female_Adult_15",
	"Male_Adult_02", "Female_Adult_02", "Male_Adult_10", "Female_Adult_05", "Male_Adult_14", "Business_Female_01", "Male_Adult_20", "Female_Adult_09", "Business_Male_05", "Construction_Male_04", "Sports_Male_02", "Delivery_Male_01", "Sports_Female_02", "Medical_Female_02"]
var v: Ville
var moi := Vector3.ZERO                # où est le joueur
var auto: Auto                         # la voiture qu'il conduit, ou null
var circ: Array = []                   # {a, n: carrefour visé, d: direction, v, pts, arret}
var garees := {}                       # numéro de place -> voiture
var parties := {}                      # places vidées (voiture volée)
var gens: Array = []                   # {n: Perso, b: îlot, k: coin visé, s: sens, v, terre, fuit}
var flics: Array = []                  # {a, but, bloc, perdu, agents}
var agents: Array = []                 # à pied : {n, x, z, y, yaw, mv}
var etoiles := 0
var vus := false                       # la police te voit en ce moment
var cache := 0.0                       # depuis combien de temps elle t'a perdu
var prise := 0.0                       # 0 à 1 : l'arrestation en cours
var der := Vector3.ZERO                # dernier endroit où elle t'a vu
var arme := false                      # le joueur a une arme à la main
var allure := 0.0                      # à quelle vitesse il bouge
var bagarre: Bagarre                   # ceux avec qui il se passe quelque chose
var gardes: Array = []                 # convoyeurs du fourgon (tenus par Fourgon)
var obst: Array = []                   # voitures arrêtées par le joueur, à contourner ou à attendre
var tombes: Array = []                 # agents à terre
var chaud := 0.0                       # de 0 à 1 : ce que la police surveille ce quartier
var porte := false                     # le joueur a sur lui de quoi se faire embarquer
var tues := 0                          # depuis le début de la poursuite
var fuite := 1.0                       # bonus de spécialité
var dens := 1.0
var t := 0.0
var g := RandomNumberGenerator.new()
var decor: Node                        # qui fabrique les armes tenues
var fant: Array = []                   # à plusieurs : les passants et policiers que font vivre les amis (VilleReseau)
var fant_autos := 0                    # combien de leurs voitures roulent autour de moi
var fant_gens := 0
var amis: Array = []                   # où sont les amis
var autrui := -1                       # la faute revient à cet ami : c'est lui que la police cherche
static var _num := 0
static func neuf() -> int: _num += 1; return (Reseau.moi_i + 1) * 2000000 + _num % 2000000
func _sous_les_yeux(p: Vector3, r: float) -> bool: return amis.any(func(a): return Vector2(a.x - p.x, a.z - p.z).length() < r)
var _t := 0.0
var _parc: Array = []
var _pool: Array = []

func _init(ville: Ville) -> void: v = ville; g.randomize(); name = "Vie"
static func noeud(n: Vector2i) -> Vector3: return Vector3(Ville.OX + n.x * Ville.PX, 0, Ville.OZ + n.y * Ville.PZ)      # à plat (voir Pli)
static func carref(n: Vector2i) -> Vector3: return Pli.monde(noeud(n))
## un point de la voie de droite, r mètres avant le carrefour n quand on y va par d
static func voie(n: Vector2i, d: Vector2i, r: float) -> Vector3: return Pli.monde(noeud(n) - Vector3(d.x, 0, d.y) * r + droite(d) * VOIE)
static func cap_voie(n: Vector2i, d: Vector2i, r: float) -> float: var u := Pli.dir(noeud(n) - Vector3(d.x, 0, d.y) * r, Vector3(d.x, 0, d.y)); return atan2(u.x, u.z)
static func libre(a: Vector2i, d: Vector2i) -> bool:   # peut-on rouler de a vers a + d ?
	var b := a + d; if b.x < 0 or b.y < 0 or b.x > Ville.NX or b.y > Ville.NZ: return false
	var u := a.min(b); if Ville.vide(u.x, u.y) and (Ville.vide(u.x, u.y - 1) if d.x else Ville.vide(u.x - 1, u.y)): return false      # pas de rue en pleine campagne
	return a.x in Ville.PONTS if d.y != 0 and mini(a.y, b.y) == Ville.RIV else true
static func pres(p: Vector3) -> Vector2i:
	p = Pli.plat(p); var n := Vector2i(clampi(roundi((p.x - Ville.OX) / Ville.PX), 0, Ville.NX), clampi(roundi((p.z - Ville.OZ) / Ville.PZ), 0, Ville.NZ)); if Ville.carrefour(n): return n
	var b := n; var m := 1e9      # le carrefour de la ville le plus proche
	for j in Ville.NZ + 1: for i in Ville.NX + 1: var d := Vector2((i - n.x) * Ville.PX, (j - n.y) * Ville.PZ).length_squared(); if d < m and Ville.carrefour(Vector2i(i, j)): m = d; b = Vector2i(i, j)
	return b
static func droite(d: Vector2i) -> Vector3: return Vector3(-d.y, 0, d.x)
func _nb(q: Array) -> int: return int(q[clampi(Reglages.v.q, 0, 2)] * dens * (0.45 if v.heure < 6.0 else 1.0))
func dist(p: Vector3) -> float: return Vector2(p.x - moi.x, p.z - moi.z).length()

var _agarer := false
func pas(dt: float) -> void:
	t += dt; _t -= dt
	if _t <= 0: _t = 0.35; _peupler(); _agarer = true
	elif _agarer: _agarer = false; _garer()      # jamais les deux dans la même image
	circ = circ.filter(func(c): return is_instance_valid(c.a)); gens = gens.filter(func(q): return is_instance_valid(q.n))   # ce qu’un autre a déjà retiré de la rue
	for c in circ.duplicate(): _rouler(c, dt)
	v.temps_feux(t); if auto: _faucher(); v.bouscule.heurter(auto)
	for q in gens.duplicate(): _marcher(q, dt)
	_police(dt)
	if controle and (auto or etoiles or not gens.has(controle.q)):
		var file: bool = auto != null and etoiles == 0; controle = {}; if file: evt.emit("fuit", null)

# ───── circulation
func _peupler() -> void:
	if gare and Aeroport.dans(moi.x, moi.z):
		for c in circ: c.a.queue_free()
		circ.clear(); gare.peupler(self); return
	if not Dehors.dedans(moi.x, moi.z):
		for c in circ: c.a.queue_free()
		for q in gens.duplicate(): if not (q.has("clan") and q.clan.r == "site"): _ranger(q)   # les hommes qui gardent un endroit caché restent
		circ.clear(); return
	if circ.size() + fant_autos < _nb([9, 14, 18]): _naitre(g.randf_range(95, 190) if circ.size() > 5 else g.randf_range(45, 170))
	var j := _nb([30, 44, 60]); if v.heure > 22.5 or v.heure < 6.5: j = int(j * 0.7)
	var de := gens.size(); for i in (8 if t > 3 else 60): if gens.size() + fant_gens < j and (t <= 3 or gens.size() < de + 2): _passant()      # deux arrivées à la fois au plus : habiller quelqu’un prend du temps
	if chaud >= 0.45 and etoiles == 0 and gens.filter(func(q): return q.has("ronde")).size() < (4 if chaud > 0.75 else 2): _ronde()
func _naitre(loin: float) -> void:
	var a := g.randf() * TAU; var p := moi + Vector3(sin(a), 0, cos(a)) * loin; var n := pres(p); var D := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(d): return libre(n, d)); if D.is_empty(): return
	var d: Vector2i = D[g.randi() % D.size()]; var L := Ville.PX if d.x else Ville.PZ; var ra := g.randf_range(18, L - 20); var q := voie(n + d, d, ra)
	if dist(q) < 40 or _sous_les_yeux(q, 38.0) or circ.any(func(c): return c.a.position.distance_to(q) < 14) or flics.any(func(c): return c.a.position.distance_to(q) < 14): return
	var riche := Ville.ilot(q.x, q.z) in ["V", "T"]; var urg := g.randf() < 0.055; var m: String = (["ambulance", "ambulance", "pompier"][g.randi() % 3]) if urg else "bus" if g.randf() < 0.05 else "taxi" if g.randf() < 0.10 else "police" if g.randf() < 0.07 + 0.25 * chaud else Auto.au_hasard(riche, g); var au := Auto.new(m, Color(Auto.TEINTES[g.randi() % Auto.TEINTES.size()])); add_child(au); if au.est_moto(): au.piloter(PILOTES[g.randi() % PILOTES.size()])
	au.poser(q + Vector3(0, 0.02, 0), cap_voie(n + d, d, ra)); au.eclairer(v.nuit > 0.4)
	circ.append({"a": au, "n": n + d, "d": d, "v": 7.0, "vm": g.randf_range(8.5, 12.0), "suite": Vector2i.ZERO, "arret": 0.0, "peur": 0.0}); if urg and g.randf() < 0.45: au.sirene = true; circ[-1].urg = true; circ[-1].vm = 13.0
func _oter(c: Dictionary) -> void: circ.erase(c); c.a.queue_free()
## feux invisibles : un axe passe, puis l'autre, décalés d'un carrefour à l'autre
func feu(n: Vector2i, d: Vector2i) -> bool: var k := fposmod(t + (n.x * 5 + n.y * 7) % 18, 18.0); return k < 8.0 if d.x != 0 else (k > 9.0 and k < 17.0)
func _rouler(c: Dictionary, dt: float) -> void:
	if c.get("pris", 0.0) > 0.0: c.pris -= dt; c.a.suivre(c.a.position, c.a.cap, 0.0, dt); return
	var a: Auto = c.a; var e := dist(a.position); if e > 250 or a.volee: circ.erase(c); if not a.volee: a.queue_free()
	if not circ.has(c): return
	if a.culbute() or a.renversee: a.laisser(dt); c.v = 0.0; c.arret += dt; if c.arret > 40.0 and e > 45.0 or e > 160.0: _oter(c)
	if a.culbute() or a.renversee: return
	if a.elan.length() > 1.4: c.derape = true; c.peur = 8.0
	if c.get("derape", false): a.laisser(dt); c.v = 0.0; if a.vit.length() < 0.5: c.erase("derape"); a.vit = Vector2.ZERO
	if c.get("derape", false): return
	var pf := Pli.plat(a.position); pf.y = 0; var but := noeud(c.n); var d := Vector3(c.d.x, 0, c.d.y); var reste: float = (but - pf).dot(d); var vv: float = c.vm * (1.35 if c.peur > 0 else 1.0); c.peur = maxf(0, c.peur - dt)
	if c.suite == Vector2i.ZERO and c.has("plan"): c.suite = c.plan.tourner()
	if c.suite == Vector2i.ZERO:
		var D := [c.d, c.d, Vector2i(c.d.y, -c.d.x), Vector2i(-c.d.y, c.d.x)].filter(func(q): return libre(c.n, q)); c.suite = D[g.randi() % D.size()] if D.size() else -c.d
	var tourne: bool = c.suite != c.d; if reste < 24 and tourne: vv = minf(vv, 5.2)
	var anneau = _anneau(c, a, reste); if anneau is Vector3: vv = minf(vv, 6.4)
	elif Pli.ronds.has(c.n):
		if reste < 26: vv = minf(vv, 5.6)
		if reste < 14 and reste > 7.0 and circ.any(func(o): return o != c and o.get("tour", false) and o.a.position.distance_to(a.position + a.avant() * 5.0 - Vector3(-a.avant().z, 0, a.avant().x) * 4.0) < 9.5): vv = 0.0      # priorité à l'anneau
	elif reste > 7.0 and reste < 20.0 and not feu(c.n, c.d) and c.peur <= 0: vv = clampf((reste - 8.5) * 0.9, 0, vv)
	if c.has("plan"): vv = minf(vv, c.plan.limite(reste))
	if not Pli.ronds.has(c.n) and reste < (5.8 if tourne else 0.0): c.d = c.suite; c.n += c.d; c.suite = Vector2i.ZERO; d = Vector3(c.d.x, 0, c.d.y); but = noeud(c.n)
	# ce qu'il y a devant
	var f := a.avant(); var L := 4.0 + a.vit.length() * 1.1
	for o in circ: if o != c and e < 160: vv = _devant(a, f, o.a.position, o.a.avant(), L, vv)
	if a.sirene: a.gyro(t); c.peur = maxf(c.peur, 1.0) if c.has("urg") else c.peur
	else:
		for o in circ: if o.a.sirene and o != c and o.a.position.distance_to(a.position) < 30: vv = minf(vv, 3.0)
	if auto and auto.sirene and auto.position.distance_to(a.position) < 32: vv = minf(vv, 2.5)
	for o in flics: if o.a.sirene and o.a.position.distance_to(a.position) < 34: vv = minf(vv, 3.0)
	if e < 120: for o in obst: if o != a: vv = _devant(a, f, o.position, o.avant() if o is Auto and o.vit.length() > 1.0 else f, L, vv)
	if auto: vv = _devant(a, f, auto.position, f if c.has("plan") else auto.avant(), L, vv)
	elif e < 14: vv = _devant(a, f, moi, f, L, vv, 1.3)
	if e < 45: for q in gens: if q.terre <= 0: vv = _devant(a, f, q.n.position, f, L, vv, 1.1)
	if vv < 0.3 and c.arret < 40: c.arret += dt
	else: c.arret = 0.0
	if c.arret > 9 and e > 60: _oter(c); return
	if c.arret > 3 and c.arret - dt <= 3 and auto and e < 16: evt.emit("klaxon", a.position)
	c.v = move_toward(c.v, vv, dt * (3.4 if vv > c.v else 9.0))
	# viser un point devant, sur sa voie
	var base := but - d * ((but - pf).dot(d)); var ligne := base + droite(c.d) * VOIE; var cible: Vector3 = anneau if anneau is Vector3 else Pli.monde(ligne + d * clampf(3.5 + c.v * 0.45, 4, 8)); var veut := atan2(cible.x - a.position.x, cible.z - a.position.z)
	var cap := a.cap + clampf(wrapf(veut - a.cap, -PI, PI), -dt * (0.25 + c.v * 0.30), dt * (0.25 + c.v * 0.30)); var p = a.position + Vector3(sin(cap), 0, cos(cap)) * c.v * dt + Vector3(a.elan.x, 0, a.elan.y) * dt; a.elan *= exp(-dt * 3)
	if a.elan.length() > 2.5: c.peur = 8.0
	p.y = Ville.sol(p.x, p.z) + 0.02; a.suivre(p, wrapf(cap, -PI, PI), c.v, dt); a.eclairer(v.nuit > 0.4)
## dans un rond-point : tourner autour de l'îlot dans le sens contraire des aiguilles, puis sortir. Rend le point à viser, ou null hors de l'anneau.
func _anneau(c: Dictionary, a: Auto, reste: float) -> Variant:
	if not Pli.ronds.has(c.n) or not c.get("tour", false) and reste > 9.5: c.tour = false; return null
	var o: Vector3 = Pli.ronds[c.n]; var p := a.position - o; var an := atan2(p.z, p.x); c.tour = true; if c.suite == Vector2i.ZERO: return null
	var s := voie(c.n + c.suite, c.suite, (Ville.PX if c.suite.x else Ville.PZ) - 11.0) - o; var reste_a := fposmod(an - atan2(s.z, s.x) + 0.35, TAU) - 0.35      # l'angle qu'il reste à parcourir
	if reste_a < 0.42 or reste_a > TAU - 0.9 and c.get("fait", 0.0) > 0.3: c.d = c.suite; c.n += c.d; c.suite = Vector2i.ZERO; c.tour = false; c.erase("fait"); return s + o
	c.fait = c.get("fait", 0.0) + 0.016; var q := an - minf(0.62, reste_a); return Vector3(o.x + cos(q) * Pli.ANNEAU, 0, o.z + sin(q) * Pli.ANNEAU)
func _devant(a: Auto, f: Vector3, p: Vector3, fo: Vector3, L: float, vv: float, large := 1.7) -> float:
	var r := p - a.position; r.y = 0; var z := r.dot(f); if z < 0.5 or z > L + 5.0 or f.dot(fo) < -0.5: return vv
	return minf(vv, maxf(0.0, (z - 6.0) * 0.9)) if absf(r.x * f.z - r.z * f.x) < large else vv

# ───── voitures garées : toujours les mêmes à la même place, le même jour
var _sv: Array = []
func _garer() -> void:
	if _parc.size() != v.places.size(): _parc = v.places
	var mx := _nb([14, 22, 30]); var ca_ := Ville.case(moi); var cx := ca_.x; var cz := ca_.y
	for k in garees.keys():
		var a = garees[k]; if not is_instance_valid(a) or a.volee: parties[k] = true; garees.erase(k); evt.emit("place", k); continue
		if dist(a.position) > 135: a.queue_free(); garees.erase(k)
	for i in range(_parc.size() - 1, -1, -1) if _sv.is_empty() else _sv:   # les véhicules de secours, toujours à leur place
		var q: Array = _parc[i]; if q.size() < 5: continue
		if not _sv.has(i): _sv.append(i)
		if garees.has(i) or parties.has(i) and q.size() < 6 or dist(Vector3(q[0], 0, q[1])) > 125.0: continue
		if q.size() > 5 and Membres.partie(q[5]): continue
		var a := Auto.new(q[4]); add_child(a); if q.size() > 5: a.set_meta("golf", q[5])
		a.poser(Vector3(q[0], Ville.sol(q[0], q[1]) + 0.02, q[1]), q[2]); garees[i] = a
	if garees.size() >= mx: return
	var n := 0
	for i in _parc.size():
		var q: Array = _parc[i]; if absi(q[3].x - cx) > 1 or absi(q[3].y - cz) > 1 or garees.has(i) or parties.has(i): continue
		var h := hash("%d-%d" % [i, v.jour]); if q.size() > 4 or h % 100 > (38 if q[0] < 2700 else 72) or dist(Vector3(q[0], 0, q[1])) > 105: continue
		if dist(Vector3(q[0], 0, q[1])) < 22 and t > 3.0 and n == 0 and garees.size() > 4: continue   # pas sous les yeux du joueur
		var r := RandomNumberGenerator.new(); r.seed = h; var a := Auto.new(Auto.au_hasard(Ville.ilot(q[0], q[1]) in ["V", "T"], r), Color(Auto.TEINTES[r.randi() % Auto.TEINTES.size()])); add_child(a); a.poser(Vector3(q[0], Ville.sol(q[0], q[1]) + 0.02, q[1]), q[2]); garees[i] = a; n += 1
		if n >= (3 if t > 3.0 else 40) or garees.size() >= mx: return
const PILOTES := ["Male_Adult_05", "Male_Adult_08", "Male_Adult_11", "Female_Adult_13"]
func autos() -> Array: return garees.values().filter(func(a): return is_instance_valid(a)) + circ.map(func(c): return c.a)

# ───── passants : ils font le tour de leur pâté de maisons
var _tour := -1
func _nouveau() -> int:   # jamais deux fois la même personne avant d'avoir fait le tour
	if _tour < 0: _tour = g.randi() % Mines.PRETS
	_tour = (_tour + 37) % Mines.PRETS; return _tour
func _quelqu_un() -> Perso:
	var n: Perso = _pool.pop_at(g.randi() % _pool.size()) if _pool.size() > 24 else null
	if not n: n = Mines.perso(_nouveau()); add_child(n); Mines.habiller(n)
	n.scale = Vector3.ONE; return n
## certains ne marchent pas : ils téléphonent, attendent, ou discutent à deux ou trois
func _pose(q: Dictionary) -> void:
	var p: Vector3 = q.n.position; var x := g.randf(); var c := g.randf() * TAU; q.pose_yaw = c; q.yaw = c
	if x < 0.35: q.pose = "phone"; return
	if x < 0.5: q.pose = "idle"; return
	q.pose = "talk"; var C := {"m": [q], "dit": 0, "t": 3.0}; q.gr = C
	for i in (1 if g.randf() < 0.65 else 2):
		var a := c + (0.0 if i == 0 else 0.9); var z := p + Vector3(sin(a), 0, cos(a)) * 1.05; if not _voit(p + Vector3.UP, z + Vector3.UP): continue
		var n := _quelqu_un(); n.visible = true; n.position = Vector3(z.x, Ville.sol(z.x, z.z), z.z); var r := q.duplicate(); r.n = n; r.id = neuf(); r.mod = n.get_meta("mod"); r.pose = "ecoute" if i == 0 else "idle"; r.pose_yaw = a + PI; r.yaw = a + PI; C.m.append(r); gens.append(r)
static func _coinp(b: Vector2i, k: int) -> Vector3: return Ville._c(b.x, b.y) + Vector3([1, 1, -1, -1][k % 4] * 34.4, 0.13, [1, -1, -1, 1][k % 4] * 23.3)      # à plat
static func _vers_coin(p: Vector3, z: Vector3) -> Vector3:      # le long du trottoir, qui tourne : on vise quelques mètres devant
	var a := Pli.plat(p); a.y = z.y; return Pli.monde(z if a.distance_to(z) < 9.0 else a + (z - a).normalized() * 8.0) if a.distance_to(z) < 95.0 else Pli.monde(z)
func _coin(b: Vector2i, k: int) -> Vector3: return Pli.monde(_coinp(b, k))
func _passant() -> void:
	var b := Ville.case(moi) + Vector2i(g.randi_range(-1, 1), g.randi_range(-1, 1)); if Ville.vide(b.x, b.y) or b.y == Ville.RIV: return
	var k := g.randi() % 4; var s := 1 if g.randf() < 0.5 else -1; var p := Pli.monde(_coinp(b, k).lerp(_coinp(b, k + s + 4), g.randf())); var e := dist(p); if e < (26.0 if t > 3 else 4.0) or e > (62.0 if g.randf() < 0.75 else 90.0): return   # surtout là où le joueur les voit
	if _sous_les_yeux(p, 24.0) or gens.any(func(q): return q.n.position.distance_to(p) < 1.6): return
	if g.randf() < 0.8 and not _voit(p + Vector3.UP * 1.6, moi + Vector3.UP * 1.6): return   # quatre sur cinq dans une rue que le joueur a sous les yeux
	var n := _quelqu_un()
	n.visible = true; n.position = p; gens.append({"n": n, "b": b, "k": (k + s + 4) % 4, "s": s, "v": g.randf_range(1.05, 1.5), "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": g.randf_range(-0.6, 0.6), "id": neuf(), "mod": n.get_meta("mod")})
	var x := g.randf()
	if x < 0.24 and _installer(gens[-1]): return
	if x < 0.2: _pose(gens[-1])
	elif x < 0.52: _a_plusieurs(gens[-1], 1 if x < 0.44 else 2)
	elif x < 0.62: gens[-1].air = "phone"
	elif x < 0.67: gens[-1].air = "fume"
## des amis, un couple, des collègues : ils marchent côte à côte et se parlent
func _a_plusieurs(q: Dictionary, nb: int) -> void:
	var C := {"m": [q], "dit": 0, "t": 2.0}; q.gr = C; q.v = g.randf_range(1.0, 1.25)
	for i in nb:
		var n := _quelqu_un(); n.visible = true; n.position = q.n.position + Vector3(0.7 * (i + 1), 0, 0.2); var r := q.duplicate(); r.n = n; r.id = neuf(); r.mod = n.get_meta("mod"); r.avec = q; r.cote = 0.72 * (1 if i == 0 else -1); C.m.append(r); gens.append(r)
## qui parle dans le groupe, et qui regarde qui
func _converse(q: Dictionary, dt: float) -> Array:      # [pose, regard]
	if not q.has("gr"): return ["", null]   # il finit le chemin sans rien dire
	var C: Dictionary = q.gr; C.m = C.m.filter(func(z): return is_instance_valid(z.n) and z.get("gr") == C and gens.has(z)) if g.randf() < 0.02 else C.m; var n: int = C.m.size(); if n < 2: q.erase("gr"); return ["", null]
	C.t -= dt / n; if C.t <= 0: C.t = g.randf_range(2.4, 6.5); C.dit = (int(C.dit) + 1 + g.randi() % (n - 1)) % n
	var o: Dictionary = C.m[int(C.dit) % n]; var moi_ := is_same(o, q); if moi_: o = C.m[(int(C.dit) + 1) % n]
	if not is_instance_valid(o.n): return ["", null]
	return ["parle" if moi_ else "", o.n.position + Vector3.UP * 1.58]
var _portes_mag := {}
## une course à faire : s'arrêter devant une vitrine, ou entrer dans un magasin
func _course(q: Dictionary, dt: float) -> bool:
	if q.has("siege"): return _assis(q, dt)
	if q.has("vit"):
		var z: Dictionary = q.vit; var p: Vector3 = q.n.position; var d: Vector3 = z.p - p; d.y = 0; z.t -= dt; if z.t < 0: q.erase("vit"); return false
		if d.length() > 0.5 and not z.la:
			var u := d.normalized(); q.yaw = lerp_angle(q.yaw, atan2(u.x, u.z), 1 - exp(-dt * 6)); p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * 1.2 * dt; q.n.vivre({"x": p.x, "y": lerpf(p.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": "", "mv": 1.2}, dt, dist(p) > 45); return true
		if not z.la: z.la = true; z.t = g.randf_range(4.0, 11.0)
		if z.entre: _ranger(q); return true
		q.yaw = lerp_angle(q.yaw, atan2(-z.d.x, -z.d.z), 1 - exp(-dt * 5)); q.n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": "", "mv": 0.0, "vers": z.p - z.d * 2.0 + Vector3.UP * (1.2 + 0.4 * sin(z.t * 0.7))}, dt, dist(p) > 45); return true
	q.env = q.get("env", g.randf_range(3, 30)) - dt; if q.env > 0 or q.has("gr") and not is_same(q.gr.m[0], q): return false      # à plusieurs, c'est le premier qui décide
	q.env = 4.0; if v.heure < 7.5 or v.heure > 22.0: q.env = 30.0; return false
	if not q.has("gr") and g.randf() < 0.45 and _chercher_siege(q): q.env = g.randf_range(40, 90); return true
	if _portes_mag.is_empty():   # toutes les portes de magasin, rangées par pâté de maisons
		for o in v.lieux.values() + v.bats.filter(func(b): return b.genre == "boutique"): if o.has("porte") and o.has("dir"): var c0 := Ville.case(o.porte); if not _portes_mag.has(c0): _portes_mag[c0] = []
		for o in v.lieux.values() + v.bats.filter(func(b): return b.genre == "boutique"): if o.has("porte") and o.has("dir"): _portes_mag[Ville.case(o.porte)].append(o)
	var ici: Array = _portes_mag.get(q.b, []); var d0 := g.randi() % maxi(ici.size(), 1)
	for i in ici.size():
		var o: Dictionary = ici[(i + d0) % ici.size()]; if Vector2(o.porte.x - q.n.position.x, o.porte.z - q.n.position.z).length() > 14.0 or Ville.case(o.porte) != q.b: continue
		q.env = g.randf_range(25, 70); var en: bool = not q.has("gr") and g.randf() < 0.5 and dist(q.n.position) > 6.0; var c := Vector3(-o.dir.z, 0, o.dir.x) * (0.0 if en else g.randf_range(1.2, 2.2) * (1 if g.randf() < 0.5 else -1)); q.vit = {"p": o.porte + o.dir * (0.3 if en else 1.1) + c, "d": o.dir, "t": 30.0, "entre": en, "la": false}; return true
	return false
## un banc, une terrasse : on s'assoit un moment, on regarde passer les gens ou on discute avec celui d'en face
const SIEGES := {"banc": [-0.42, 0.42], "bistrot": [0.0], "plastic_monobloc_chair_01": [0.0]}
const ASSIS := 9               # pas plus à la fois
func _place(o: Dictionary, x: float) -> Vector3: return (o.T as Transform3D) * (Vector3(x, 0, 0.04) / (o.T as Transform3D).basis.get_scale().x)
func _siege(p: Vector3, r: float) -> Dictionary:      # une place libre par ici
	if brume < 0.9 or gens.filter(func(z): return z.has("siege")).size() >= ASSIS: return {}
	for o in v.bouscule.autour(p):
		if not SIEGES.has(o.k) or o.r != null or absf(o.T.origin.y - p.y) > 1.5 or o.T.origin.distance_to(p) > r: continue
		for x in SIEGES[o.k]:
			if not gens.any(func(z): return z.has("siege") and is_same(z.siege.o, o) and z.siege.x == x): return {"o": o, "x": x, "k": 0.0, "t": g.randf_range(20.0, 75.0), "la": false, "max": 25.0}
	return {}
func _chercher_siege(q: Dictionary) -> bool:
	var S := _siege(q.n.position, 13.0); if S.is_empty(): return false
	q.siege = S; return true
func _assis(q: Dictionary, dt: float) -> bool:
	var S: Dictionary = q.siege; var o: Dictionary = S.o; var n: Perso = q.n; var p := n.position; var P := _place(o, S.x); var f: Vector3 = (o.T as Transform3D).basis.z.normalized(); var dv := P + f * 0.52; if o.k != "banc": S.cote = S.get("cote", signf((p - P).dot(Vector3(f.z, 0, -f.x)) + 0.001)); dv = P + Vector3(f.z, 0, -f.x) * 0.50 * S.cote + f * 0.04
	var loin := dist(p) > 45
	if o.r != null and S.k <= 0.0: q.erase("siege"); return false      # quelqu'un a renversé la chaise
	if not S.la:
		var d := dv - p; d.y = 0; S.max -= dt; if S.max < 0: q.erase("siege"); return false
		if d.length() > 0.14:
			var u := d.normalized(); q.yaw = lerp_angle(q.yaw, atan2(u.x, u.z), 1 - exp(-dt * 7)); p += u * minf(1.15 * dt, d.length()); n.vivre({"x": p.x, "y": lerpf(p.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": "", "mv": 1.15}, dt, loin); return true
		S.la = true
	var yf := atan2(f.x, f.z); q.yaw = lerp_angle(q.yaw, yf, 1 - exp(-dt * 7)); S.t -= dt; var part: bool = S.t <= 0 or o.r != null
	if part:
		S.k = maxf(0.0, S.k - dt / 0.8)
		if S.k <= 0.0: q.erase("siege"); return false
	elif absf(wrapf(q.yaw - yf, -PI, PI)) < 0.35: S.k = minf(1.0, S.k + dt / 0.8)
	var k := smoothstep(0.0, 1.0, S.k); p = dv.lerp(P, k); p.y = lerpf(Ville.sol(p.x, p.z), P.y, k); var X := {"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": "" if S.k < 0.25 or part and S.k < 0.6 else ("assis_bas" if o.k == "banc" else "assis"), "mv": 0.0}
	var a = q.get("face"); if a != null and is_instance_valid(a) and a.visible and a.position.distance_to(P) < 2.0: X.vers = a.position + Vector3.UP * 1.2
	elif dist(p) < 5.0 and auto == null and q.id % 3: X.vers = moi + Vector3.UP * 1.6
	n.vivre(X, dt, loin); return true
## il est déjà installé quand on arrive ; en terrasse, souvent avec quelqu'un en face
func _installer(q: Dictionary) -> bool:
	var S := _siege(q.n.position, 30.0); if S.is_empty() or v.heure < 8.0 or v.heure > 22.5: return false
	var P := _place(S.o, S.x); if dist(P) < (22.0 if t > 3 else 4.0) or _sous_les_yeux(P, 24.0): return false
	S.la = true; S.k = 1.0; q.siege = S; q.n.position = P; q.b = Ville.case(P); var f: Vector3 = S.o.T.basis.z; q.yaw = atan2(f.x, f.z)
	if S.o.k == "banc" or g.randf() < 0.3: return true
	for o in v.bouscule.autour(P):
		if o.k == S.o.k and not is_same(o, S.o) and o.r == null and o.T.origin.distance_to(P) < 1.5 and o.T.basis.z.dot(f) < 0 and not gens.any(func(z): return z.has("siege") and is_same(z.siege.o, o)):
			var n := _quelqu_un(); n.visible = true; var r := q.duplicate(); r.n = n; r.id = neuf(); r.mod = n.get_meta("mod"); r.siege = {"o": o, "x": 0.0, "k": 1.0, "t": S.t, "la": true, "max": 25.0}; n.position = _place(o, 0.0); r.yaw = q.yaw + PI; r.face = q.n; q.face = n; gens.append(r); break
	return true
## deux agents à pied, dans un quartier chaud
func _ronde() -> void:
	var a := gens.size(); for i in 10: if gens.size() == a: _passant()
	if gens.size() == a: return
	var q: Dictionary = gens[a]; var p: Vector3 = q.n.position; var o := {}; for k in ["b", "k", "s", "terre", "fuit", "yaw"]: o[k] = q[k]      # le chemin d'un passant, rien de ses habitudes (banc, téléphone, amis)
	while gens.size() > a: _ranger(gens[-1])
	for i in 2:
		var n := Mines.perso(g.randi() % Mines.AGENTS, true); add_child(n); Mines.habiller(n); n.position = p + Vector3(0.45 - i * 0.9, 0, 0.45 - i * 0.9); var r := o.duplicate(); r.n = n; r.v = 1.25; r.dec = 0.45 - i * 0.9; r.ronde = true; r.id = neuf(); gens.append(r)
var contact: Contact
var gare: Aerogare                     # les voyageurs de l’aéroport
var gangs: Gangs                       # les bandes rivales
var sorties: Sorties                   # ceux du port et du terrain de basket
var controle := {}                     # {q, t} : un agent te demande de t'arrêter
func _surveiller(q: Dictionary, dt: float) -> bool:   # vrai : il s'occupe du joueur
	if etoiles or not porte or auto or q.has("vu"): return false
	var p: Vector3 = q.n.position; var e := dist(p)
	if controle.is_empty():
		if e < 8.5 and _voit(p + Vector3.UP * 1.6, moi + Vector3.UP * 1.3): q.yeux = q.get("yeux", 0.0) + dt; if q.yeux > 1.3: controle = {"q": q, "t": 0.0, "o": moi}; evt.emit("controle", p)
		return false
	if controle.q != q: return false
	controle.t += dt; q.yaw = lerp_angle(q.yaw, atan2(moi.x - p.x, moi.z - p.z), 1 - exp(-dt * 8)); var vm := 1.9 if e > 1.7 and controle.t > 0.8 else 0.0; p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * vm * dt; q.n.vivre({"x": p.x, "y": lerpf(q.n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": "", "mv": vm}, dt, false)
	if moi.distance_to(controle.o) > 5.0 or controle.t > 12.0: controle = {}; q.vu = true; evt.emit("fuit", null)
	elif e < 1.9 and controle.t > 3.0:
		controle = {}; evt.emit("fouille", null)
		for r in gens.filter(func(x): return x.has("ronde")): r.vu = true
	return true
func _ranger(q: Dictionary) -> void:
	if q.has("ronde") or q.has("poste") or q.has("clan"): gens.erase(q); q.n.queue_free(); return
	gens.erase(q); var bu = q.n.get_node_or_null("bulle"); if bu: bu.visible = false
	var va = q.n.get_node_or_null("valise"); if va: va.queue_free()
	if q.has("agent") or q.n.mu or q.n.has_meta("plaies"): q.n.queue_free(); return   # blessé par balle : il ne resservira pas
	q.n.relever(false); q.n.chute = 0.0; q.n.visible = false; _pool.append(q.n)
## ta voiture dans quelqu'un : tout doucement elle le pousse, plus vite elle le fauche. Vaut pour tout le monde dans la rue
func _faucher() -> void:
	var vs := auto.vit.length(); if vs < 0.7 or auto.vol and auto.vol.h > 1.2: return
	for c in circ.duplicate():   # une moto en circulation : elle vole, son pilote aussi
		if c.a.en_l_air(): circ.erase(c); var pil: bool = c.a.pilote != null; c.a.piloter(""); evt.emit("couchee", c.a); if pil: var n := _quelqu_un(); n.visible = true; n.position = c.a.position; var q := {"n": n, "b": Ville.case(n.position), "k": 0, "s": 1, "v": 1.2, "terre": 0.0, "fuit": 0.0, "yaw": c.a.cap, "dec": 0.0, "id": neuf(), "mod": n.get_meta("mod")}; gens.append(q); _projeter(q, auto.vit, vs)
	var f := auto.avant(); var T := auto.t()
	for q in gens + agents + gardes + fant:
		if q.has("jet") or q.get("ecrase", 0.0) > t or not is_instance_valid(q.n) or not q.n.visible: continue
		var r: Vector3 = q.n.position - auto.position; if absf(r.y) > 1.6: continue
		var z := r.dot(f); var l := r.x * f.z - r.z * f.x; if absf(z) > T.z / 2 + 0.38 or absf(l) > T.x / 2 + 0.28: continue
		var sol: bool = q.get("terre", 0.0) > 0
		if vs < 2.4 and not sol: var p2: Vector3 = q.n.position + Vector3(f.z, 0, -f.x) * (signf(l) if l != 0 else 1.0) * 0.10 + Vector3(auto.vit.x, 0, auto.vit.y) * 0.03; q.n.position = p2; continue
		q.ecrase = t + 1.2
		if q.has("fant"): evt.emit("fant", [q, 160.0]); evt.emit("renverse", {"v": vs, "p": q.n.position}); continue
		if sol: auto.toit.y += 0.05; auto.toit.x += 0.04 * signf(l); evt.emit("roule_dessus", q.n.position); continue
		auto.vit *= 0.96; if vs > 9.0: auto.cogner(q.n.position + Vector3.UP * 0.6, minf(6.5, vs * 0.28))
		if q.has("garde") or agents.has(q): _blesser(q, 400.0); evt.emit("renverse", {"v": vs, "p": q.n.position}); continue
		_projeter(q, auto.vit, vs); evt.emit("renverse", {"v": vs, "p": q.n.position})
func _projeter(q: Dictionary, vv: Vector2, vs: float) -> void:
	var cote := Vector2(-vv.y, vv.x).normalized() * g.randf_range(-0.22, 0.22) * vs; q.jet = Vector3(vv.x * 0.78 + cote.x, clampf(vs * 0.27, 1.2, 6.5), vv.y * 0.78 + cote.y); q.vire = Vector2(g.randf_range(-1, 1) * clampf(vs * 0.35, 0.5, 6.0), g.randf_range(-1, 1) * clampf(vs * 0.5, 0.5, 8.0)); q.saut = 0.35; q.mains = 0.0; q.rage = 0.0; q.erase("pose"); q.terre = clampf(vs * 2.6, 8.0, 60.0); q.n.relever(false)
	if q.n.tomber(q.jet, q.vire.y * 0.4): q.n.mou.libre = true
	else: q.n.chute = 1.0
	if q.has("clan"): q.clan.hs = true if vs > 9.0 else q.clan.hs
	var va = q.n.get_node_or_null("valise"); if va: va.queue_free()
func _retomber(q: Dictionary, dt: float) -> void:
	if q.n.mou:   # le vrai corps vole et roule tout seul : la place du passant le suit
		var b: Vector3 = q.n.mou.bassin(); var i: bool = q.n.mou.pose; q.saut = maxf(0.0, b.y - Aerogare.y(q, b) - 0.9) if not i else 0.0; q.n.vivre({"x": b.x if not i else q.n.position.x, "y": Aerogare.y(q, b), "z": b.z if not i else q.n.position.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false)
		if q.n.mou.pose: q.erase("jet"); q.erase("vire"); q.erase("saut")
		return
	var n: Perso = q.n; var p := n.position; q.jet.y -= 15.0 * dt; var d := Vector3(q.jet.x, 0, q.jet.z) * dt; var h := Vector3.UP * 0.7
	if d.length() > 0.001:
		var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + h, p + h + d + d.normalized() * 0.35, 1))
		if not m.is_empty(): var z: Vector3 = Vector3(q.jet.x, 0, q.jet.z).bounce(Vector3(m.normal.x, 0, m.normal.z).normalized()) * 0.3; q.jet.x = z.x; q.jet.z = z.z; d = Vector3.ZERO
	p += d; q.saut += q.jet.y * dt; q.yaw += q.vire.y * dt; var pose := false
	if q.saut <= 0.0: q.saut = 0.0; q.jet.y = -q.jet.y * 0.22 if q.jet.y < -3.0 else 0.0; var k := exp(-dt * 4.2); q.jet.x *= k; q.jet.z *= k; q.vire *= exp(-dt * 6.0); pose = Vector2(q.jet.x, q.jet.z).length() < 0.4 and q.jet.y == 0.0
	n.vivre({"x": p.x, "y": Aerogare.y(q, p) + q.saut, "z": p.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false); n.chute = 1.0; n.rotation.x = 0.0 if pose else (n.rotation.x + q.vire.x * dt if q.saut > 0.05 else lerp_angle(n.rotation.x, 0.0, 1 - exp(-dt * 12)))
	if pose: q.erase("jet"); q.erase("vire"); q.erase("saut"); n.rotation.x = 0.0
func _marcher(q: Dictionary, dt: float) -> void:
	var n: Perso = q.n; var e := dist(n.position); if e > 105: n.rotation.x = 0.0; _ranger(q); return
	if q.has("jet"): _retomber(q, dt); return
	var p := n.position
	if Bazar.a("danse") and q.fuit <= 0 and q.terre <= 0 and q.get("rage", 0.0) <= 0: n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": q.yaw, "an": Bazar.danse(q), "mv": 0.0, "geste_t": t + float(q.get("id", 0) % 7) * 0.4}, dt, e > 45); return
	if q.has("ronde"):
		if etoiles: _renfort(q); return
		if _surveiller(q, dt): return
		q.fuit = 0.0
	if q.has("clan") and gangs and gangs.vivre(q, dt): return
	if q.terre <= 0 and q.get("mains", 0.0) <= 0 and bagarre and bagarre.vivre(q, dt): return
	if q.has("poste") and q.terre <= 0 and q.get("mains", 0.0) <= 0 and sorties and sorties.poste(q, dt): return
	if q.get("mains", 0.0) > 0:   # braqué : il ne bouge plus, les mains en l'air
		q.mains -= dt; var ve := atan2(moi.x - p.x, moi.z - p.z); q.yaw = lerp_angle(q.yaw, ve, 1 - exp(-dt * 8)); n.vivre({"x": p.x, "y": Aerogare.y(q, p), "z": p.z, "yaw": q.yaw, "an": "panic", "mv": 0.0}, dt, false); if q.mains <= 0: q.fuit = 14.0
		return
	if q.terre > 0:
		q.terre -= dt; if n.mu & Mutile.COUCHE: q.terre = maxf(q.terre, 75.0); q.secouru = true   # aucune ambulance n’y peut rien
		if q.terre <= 0: q.erase("sonne")
		n.vivre({"x": p.x, "y": Aerogare.y(q, p), "z": p.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false); if q.terre <= 0: q.fuit = 12.0
		return
	if q.has("aero"): gare.vivre(q, dt); return
	if q.has("avec"):
		var a: Dictionary = q.avec; if not is_instance_valid(a.n) or not gens.has(a) or a.terre > 0 or a.fuit > 0 or a.get("rage", 0.0) > 0 or a.has("pose"): q.erase("avec"); q.erase("gr"); q.fuit = maxf(q.fuit, a.fuit if a.fuit > 0 else 0.0); return
		if q.fuit > 0: q.erase("avec"); q.erase("gr"); return
		q.b = a.b; q.k = a.k; q.s = a.s; var fa := Vector3(sin(a.yaw), 0, cos(a.yaw)); var but_: Vector3 = a.n.position + Vector3(-fa.z, 0, fa.x) * q.cote + fa * 0.10; var da := but_ - p; da.y = 0; var la := da.length(); var va := clampf(la * 2.2, 0.0, 2.4) if la > 0.08 else 0.0; if a.get("stop", 0.0) > 0 and la < 0.4: va = 0.0
		if la > 0.02: p += da / la * minf(va * dt, la)
		q.yaw = lerp_angle(q.yaw, a.yaw if la < 0.9 else atan2(da.x, da.z), 1 - exp(-dt * 5)); var K := _converse(q, dt); var vv: float = a.v if va > 0.3 else 0.0
		n.vivre({"x": p.x, "y": lerpf(n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": K[0], "mv": vv, "vers": K[1]}, dt, e > 45); return
	if q.fuit <= 0 and _course(q, dt): return
	if q.fuit > 0: q.erase("vit"); q.erase("siege")
	var but := _vers_coin(n.position, _coinp(q.b, q.k) + Vector3(q.dec, 0, q.dec)); var vm: float = q.v
	if q.fuit > 0: q.fuit -= dt; vm = 4.4
	var d := Vector3(but.x - p.x, 0, but.z - p.z); if d.length() < 0.7: q.k = (q.k + q.s + 4) % 4; return
	d = d.normalized(); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 6)); vm = lerpf(minf(q.get("va", vm), float(n.vu.get("mv", vm)) + 0.25), vm, 1 - exp(-dt * 4.0)); q.va = vm; p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * vm * dt   # il prend de l'élan, il ne part pas d'un coup
	if e < 2.2 and gare: p += contact.ecart(p, d) * dt * vm if contact else Vector3.ZERO
	if auto and e < 9 and auto.vit.length() > 3.0:
		var r := p - auto.position; var f := auto.avant(); var z := r.dot(f); var l := r.x * f.z - r.z * f.x
		if z * signf(auto.vit.dot(Vector2(f.x, f.z))) > 0 and absf(l) < 2.4: p += Vector3(f.z, 0, -f.x) * signf(l) * dt * 4.0
	var loin := e > 45; var saute := 3 if loin else (2 if e > 24 else 1)   # au loin, les gestes sont calculés moins souvent
	if saute > 1 and (Engine.get_process_frames() + q.id) % saute: n.position = Vector3(p.x, n.position.y, p.z); return
	var X := {"x": p.x, "y": lerpf(n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": q.get("air", "") if q.fuit <= 0 else "", "mv": vm}
	if q.has("gr") and q.fuit <= 0 and e < 45: var K := _converse(q, dt); X.an = K[0]; X.vers = K[1]
	elif e < 4.5 and auto == null and q.fuit <= 0 and q.id % 3: X.vers = moi + Vector3.UP * 1.6      # un coup d'œil en te croisant
	n.vivre(X, dt * saute, loin)
## une ronde qui te cherche devient une vraie poursuite à pied
func _renfort(q: Dictionary) -> void:
	gens.erase(q); q.n.armer(decor, "xd"); agents.append({"n": q.n, "yaw": q.yaw, "f": {"agents": 1, "hs": 0}, "bloc": 0.0, "der": q.n.position, "sens": 1.0})
func effrayer(p: Vector3, r: float) -> void: for q in gens: if q.n.position.distance_to(p) < r and q.get("rage", 0.0) <= 0: q.fuit = maxf(q.fuit, 7.0); q.erase("pose")
## quelqu'un a-t-il vu ? (passant debout, à portée, sans mur entre)
func temoin(p: Vector3, r := 26.0) -> bool:
	for q in gens: if q.terre <= 0 and q.n.position.distance_to(p) < r * (0.6 if v.nuit > 0.7 else 1.0) and _voit(q.n.position + Vector3.UP * 1.6, p + Vector3.UP * 1.2): return true
	return false
func _voit(a: Vector3, b: Vector3) -> bool: var q := PhysicsRayQueryParameters3D.create(a, b, 65); return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

# ───── police
var gibier: Gibier
var brume := 1.0                 # ce que la pluie et le brouillard laissent voir à la police
func chercher(n: int) -> void:   # au moins n étoiles
	if autrui >= 0: evt.emit("autrui", [autrui, n]); return
	if Triche.paix: return
	if n > etoiles: evt.emit("repere", n)
	if n > etoiles and n < 3 and chaud > 0.75: n += 1   # ici, ils ne prennent plus de gants
	etoiles = clampi(maxi(etoiles, n), 0, 5); cache = 0.0; der = moi
func calmer() -> void:
	etoiles = 0; prise = 0; vus = false; cache = 0
	for f in flics: f.a.queue_free()
	for q in agents + tombes: q.n.queue_free()
	flics.clear(); agents.clear(); tombes.clear(); tues = 0
func temps_fuite() -> float: return (13.0 + 6.0 * etoiles) * (1.0 + 0.5 * chaud) * fuite * Acces.fuite() * (1.0 - 0.5 * (auto.force() if auto else 0.0))
var oeil_ciel := Callable()      # l’hélicoptère de la gendarmerie te voit-il ?
func en_l_air() -> bool: return auto != null and not auto.vol.is_empty() and auto.vol.h > 4.0
func _police(dt: float) -> void:
	for f in flics: f.a.sirene = etoiles > 0; f.a.gyro(t)
	for q in tombes.duplicate():
		if dist(q.n.position) > 90: tombes.erase(q); q.n.queue_free()
		else: var z: Vector3 = q.n.position; q.n.vivre({"x": z.x, "y": Ville.sol(z.x, z.z), "z": z.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false)
	for f in flics.duplicate(): if (f.get("hs", 0) >= 2 or f.get("panne", false)) and dist(f.a.position) > 100: flics.erase(f); f.a.queue_free()
	if etoiles == 0:
		for f in flics.duplicate():
			if dist(f.a.position) > 120: f.a.queue_free(); flics.erase(f)
			elif f.get("hs", 0) < 2 and not f.get("panne", false): _conduire_flic(f, dt, f.a.position + f.a.avant() * 60.0, 7.0)
		for q in agents: q.n.queue_free()
		agents.clear(); return
	var nb := [0, 1, 2, 3, 4, 5][etoiles] as int; if flics.filter(func(f): return f.get("hs", 0) < 2 and not f.get("panne", false)).size() < nb and flics.size() < 9: _arriver()
	vus = false; var oeil := moi + Vector3.UP * 1.3; var porte := 58.0 * brume * (0.75 if v.nuit > 0.7 and not (auto and auto.phares) else 1.0)
	for f in flics:
		if f.get("hs", 0) >= 2 or f.get("panne", false):   # plus personne dans cette voiture, ou elle ne roule plus
			if f.a.vit.length() > 0.6: f.a.gaz = 0.0; f.a.frein = 0.0; f.a.volant = 0.0; f.a.frein_main = true; f.a.conduire(dt)
			else:
				f.a.vit = Vector2.ZERO
				if not f.has("sortis") and dist(f.a.position) < 45.0 and f.get("hs", 0) < 2: f.sortis = true; for i in 2 - int(f.get("hs", 0)): _descendre(f)
			continue
		var a: Auto = f.a; var e := dist(a.position); var voit := e < porte and moi.y - a.position.y < 32.0 and _voit(a.position + Vector3.UP * 1.5, oeil); if voit: vus = true; der = moi
		var but := der if voit and e < 48 else _chemin(a, der); var vm := 30.0 + etoiles * 2.0
		if voit and not auto and e < (24.0 if arme else 13.0): vm = 0.0
		elif voit and auto and e < 12: vm = maxf(8.0, auto.vit.length() + 4.0)
		_conduire_flic(f, dt, but, vm)
		if voit and e < (30.0 if arme else 17.0) and (not auto or auto.vit.length() < 2.0) and f.agents < 2 and agents.size() < 6: _descendre(f)
		# en poursuite, à partir de trois étoiles, le passager tire par la fenêtre
		if voit and auto and e < 32.0 and auto.vit.length() > 2.0 and (etoiles >= 3 or etoiles == 2 and arme) and f.get("hs", 0) + f.agents < 2:
			f.cd = f.get("cd", 1.6) - dt; if f.cd <= 0: f.cd = g.randf_range(1.6, 3.0) / (1.0 + 0.15 * (etoiles - 3)); evt.emit("tir_auto", {"f": f, "ok": g.randf() < clampf(0.48 - e * 0.012, 0.08, 0.42)})
		if e > 210: f.perdu += dt
		else: f.perdu = 0.0
		# elle ne se rapproche plus (elle tourne en rond, ou elle est coincée au loin) : une autre prend sa place
		if e < f.get("mieux", 1e9) - 5.0 or voit or e < 55.0: f.mieux = e; f.rien = 0.0
		else: f.rien = f.get("rien", 0.0) + dt
		if f.perdu > 4.0 or f.rien > 5.0: _placer(f)
	for q in agents.duplicate(): _courir(q, dt)
	if oeil_ciel.is_valid() and oeil_ciel.call(): vus = true; der = moi
	if vus: cache = 0.0
	else: cache += dt
	if cache > temps_fuite(): var n := etoiles; calmer(); evt.emit("perdu", n); return
	var tient := not en_l_air() and agents.any(func(q): return dist(q.n.position) < 2.6 and q.get("tombe", 0.0) <= 0 and q.get("etourdi", 0.0) <= 0 and (q.get("corps", 0.0) <= 0 or bagarre and bagarre.jv.j.terre > 0)) and not arme and (not auto or auto.vit.length() < 2.5); prise = clampf(prise + (dt / 1.7 if tient else -dt * 0.6), 0, 1); if prise >= 1.0: prise = 0.0; evt.emit("arrete", etoiles)
func _arriver() -> void:
	var a := Auto.new("police"); add_child(a); a.lisse = 1.25; var f := {"a": a, "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; flics.append(f); _placer(f); evt.emit("sirene", a.position)
func _placer(f: Dictionary) -> void:   # au bout d'une rue, hors de vue
	f.perdu = 0.0; f.agents = 0; f.mieux = 1e9; f.rien = 0.0
	if not Dehors.dedans(moi.x, moi.z):
		var ang := g.randf() * TAU; for i in 12: var p := moi + Vector3(sin(ang + i), 0, cos(ang + i)) * 130.0; var r := Dehors.route(p.x, p.z, 60.0); if r: f.a.poser(Vector3(p.x, r[1], p.z), r[4]); return
		f.a.poser(moi + Vector3(130, 0, 0), 0); return
	for i in 24:
		var an := g.randf() * TAU; var n := pres(moi + Vector3(sin(an), 0, cos(an)) * g.randf_range(110, 165)); var p := carref(n); if dist(p) < 80 or flics.any(func(o): return o != f and o.a.position.distance_to(p) < 12): continue
		if i < 16 and dist(p) < 140 and _voit(p + Vector3.UP * 1.5, moi + Vector3.UP * 1.5): continue
		f.a.poser(p + Vector3(0, 0.02, 0), atan2(moi.x - p.x, moi.z - p.z)); return
## de carrefour en carrefour vers le but
func _chemin(a: Auto, but: Vector3) -> Vector3:
	if not Dehors.dedans(a.position.x, a.position.z) or not Dehors.dedans(but.x, but.z):
		return but
	var p := Pli.plat(a.position); p.y = 0; var vrai := but; but = Pli.plat(but); but.y = 0; var u := absf(fposmod(p.x - Ville.OX + 42.0, 84.0) - 42.0); var w := absf(fposmod(p.z - Ville.OZ + 31.0, 62.0) - 31.0); var n := pres(a.position); var c := noeud(n); var ici := u < 9.0 and w < 9.0
	if not ici and (u < 9.0 or w < 9.0):   # au milieu d'une rue : vers le bout le plus proche du but
		var d := Vector2i(0, 1) if u < w else Vector2i(1, 0); var A := Vector2i(n.x, int(floor((p.z - Ville.OZ) / 62.0))) if u < w else Vector2i(int(floor((p.x - Ville.OX) / 84.0)), n.y); var B := A + d; var ca := noeud(A); var cb := noeud(B); var lb := but - ca
		if (absf(but.x - ca.x) if u < w else absf(but.z - ca.z)) < 9.0 and (lb.z if u < w else lb.x) > 0 and (lb.z if u < w else lb.x) < (62.0 if u < w else 84.0): return vrai if p.distance_to(but) < 14.0 else _pas_vers(p, but, u < w, n, A)
		var sa := ca.distance_to(but) + ca.distance_to(p); var sb := cb.distance_to(but) + cb.distance_to(p); return _pas_vers(p, (cb if sb < sa else ca) if libre(A, d) else ca, u < w, n, A)
	if not ici: return Pli.monde(c)
	var m := 1e9; var r := but
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if not libre(n, d): continue
		var q := noeud(n + d); var e := absf(q.x - but.x) + absf(q.z - but.z) - Pli.dir_plat(a.position, a.avant()).dot((q - p).normalized()) * 14.0; if e < m: m = e; r = q
	return Pli.monde(c + (r - c).normalized() * 30.0) if c.distance_to(but) > 30 else vrai
## 27 mètres plus loin dans la rue, qui tourne, vers son bout z
func _pas_vers(p: Vector3, z: Vector3, debout: bool, n: Vector2i, A: Vector2i) -> Vector3:
	var q := p; if debout: q.x = noeud(n).x
	else: q.z = noeud(A).z
	return Pli.monde(q.move_toward(Vector3(q.x, 0, z.z) if debout else Vector3(z.x, 0, q.z), 27.0))
func _conduire_flic(f: Dictionary, dt: float, but: Vector3, vm: float) -> void:
	if f.a.culbute() or f.a.renversee:
		f.a.conduire(dt); if f.a.renversee: panne(f.a)
		return
	var a: Auto = f.a; but = Pli.contourner(a.position, but); var d := but - a.position; d.y = 0; var ec := wrapf(atan2(d.x, d.z) - a.cap, -PI, PI); var s := a.vit.length(); var vir := absf(ec); a.frein_main = false
	if f.rec > 0: f.rec -= dt; a.gaz = 0; a.frein = 1.0; a.volant = -signf(ec); a.conduire(dt); return
	var veut := minf(vm, lerpf(vm, 7.5, clampf(vir / 0.9, 0, 1))); if d.length() < 30 and vm > 12 and dist(but) > 20: veut = minf(veut, maxf(7.2, d.length() * 0.72))
	a.volant = clampf(ec * 2.2, -1, 1); a.gaz = clampf((veut - s) * 0.5, 0, 1); a.frein = clampf((s - veut) * 0.25, 0, 1) if s > veut + 1.0 else 0.0; if vm <= 0.1: a.frein = 1.0 if s > 0.4 else 0.0; a.gaz = 0.0
	a.eclairer(v.nuit > 0.4); a.conduire(dt); f.bloc = f.bloc + dt if s < 0.8 and vm > 3 else 0.0; if f.bloc > 1.1: f.bloc = 0.0; f.rec = 1.1
func _descendre(f: Dictionary) -> void:
	f.agents += 1; var n := Mines.perso(g.randi() % Mines.AGENTS, true) if etoiles < 4 else Perso.new(["Police_Male_02", "Police_Female_01"][g.randi() % 2])   # quatre étoiles : les unités lourdes
	add_child(n); if etoiles < 4: Mines.habiller(n)
	else: n.equiper(null)
	var a: Auto = f.a; var p := a.position + Basis(Vector3.UP, a.cap) * Vector3(1.5 * (1 if f.agents == 1 else -1), 0, 0.4); n.position = p; n.armer(decor, "xd"); Embarque.battre(a, 1 if f.agents == 1 else -1, 0.7); agents.append({"n": n, "yaw": a.cap, "f": f, "bloc": 0.0, "der": p, "sens": 1.0})
func _courir(q: Dictionary, dt: float) -> void:
	var n: Perso = q.n; var p := n.position; var e := dist(p)
	if e > 75 or auto and not q.f.has("fixe") and auto.vit.length() > 6.0 and e > 9: q.f.agents = maxi(0, q.f.agents - 1); n.queue_free(); agents.erase(q); return
	q.choc = maxf(0.0, q.get("choc", 0.0) - dt * 3.2); q.corps = maxf(0.0, q.get("corps", 0.0) - dt); var pres_ := vus and not arme and not auto and e < 9.0 and bagarre
	if not pres_ or bagarre.jv.piece: q.corps = 0.0
	elif allure > 2.6 and e < 3.4 and etoiles >= 2 and bagarre.jv.j.terre <= 0: q.corps = maxf(q.corps, 2.5)   # tu cours sous son nez : un coup de matraque pour t'arrêter
	if q.corps > 0 or q.get("tombe", 0.0) > 0 or q.get("etourdi", 0.0) > 0 or q.choc > 0.3: _corps_a_corps(q, dt); return
	var but := moi if vus else der; var d := Vector3(but.x - p.x, 0, but.z - p.z); var l := d.length(); var veut := atan2(d.x, d.z)
	var vm := 0.0 if l < 1.3 else (5.0 if l > 3 else 3.6); q.bloc -= dt
	# face à une arme, ou à quelqu'un de très recherché qui court : ils gardent leurs distances et tirent. Immobile et désarmé, on se fait seulement arrêter.
	var an := ""; q.cd = q.get("cd", g.randf_range(0.7, 1.4));
	if vus and (not auto or arme) and (arme or etoiles >= 4 and allure > 1.0) and e < 32.0 and _voit(p + Vector3.UP * 1.5, moi + Vector3.UP * 1.2):
		an = "aim"; q.cd -= dt; if e < 13.0 or q.cd < 0.45: vm = 0.0
		if q.cd <= 0: q.cd = g.randf_range(0.9, 1.9); evt.emit("tir", {"n": n, "ok": g.randf() < clampf(0.66 - e * 0.013 - allure * 0.05, 0.10, 0.6)})
	if vm > 0:   # contourner : le premier passage libre, d'abord du côté déjà choisi
		var E := get_world_3d().direct_space_state; var libre_ := false; var c := p + Vector3.UP * 0.7
		for k in ([0.0, 0.6, 1.2, 1.75, 2.3, -0.6, -1.2, -1.75] if q.bloc <= 0 else [0.9, 0.45, 1.35, 1.8, 2.3]):
			var h: float = veut + k * q.sens; var o := c + Vector3(sin(h), 0, cos(h)) * minf(1.1, l); if not E.intersect_ray(PhysicsRayQueryParameters3D.create(c, o, 17)).is_empty(): continue
			if k < 0: q.sens = -q.sens
			if absf(k) > 0.5 and q.bloc <= 0: q.bloc = 0.7
			veut = h; libre_ = true; break
		q.yaw = lerp_angle(q.yaw, veut, 1 - exp(-dt * 12)); if libre_: p += Vector3(sin(veut), 0, cos(veut)) * vm * dt
	else: q.yaw = lerp_angle(q.yaw, veut, 1 - exp(-dt * 7))
	var tient := an == "" and vus and not arme and l < 1.9 and not auto   # il t'attrape par les épaules
	n.vivre({"x": p.x, "y": lerpf(p.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": "saisie" if tient else an, "mv": vm, "arme": "" if tient or an == "" and e < 6.0 and not arme else "xd", "pit": 0.0}, dt, false)
## l'agent range son pistolet et sort la matraque : il cogne, il tourne autour de toi, et te passe les menottes si tu tombes
func _corps_a_corps(q: Dictionary, dt: float) -> void:
	var n: Perso = q.n; var p := n.position; var d := Vector3(moi.x - p.x, 0, moi.z - p.z); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 10)); q.cd = q.get("cd", 0.8) - dt
	var r := Coups.penser(q, d, dt, bagarre.seul(q), [Coups.MATRAQUE, Coups.MATRAQUE, Coups.MATRAQUE, Coups.PIED], 1.1); p = bagarre._glisse(p, r.v)
	if r.touche: Coups.toi(bagarre.jv, q, g.randf_range(9.0, 11.5))
	n.vivre(Coups.pose(q, {"x": p.x, "y": lerpf(n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": r.an, "mv": r.mv, "arme": "", "pit": 0.0}), dt, false)

# ───── les balles du joueur
## le long d'un tir : la première chose touchée. {t: distance, n: normale du mur, qui: passant ou agent, part: ce qui est touché (mutile.gd), tete, tole: une voiture}
func tirer(o: Vector3, d: Vector3, dmg: float, sauf: Auto = null) -> Dictionary:   # sauf : la voiture d'où l'on tire
	var r := {"t": 160.0, "n": Vector3.ZERO, "qui": null, "tete": false, "part": "", "tole": false}; var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 160.0, 17, [sauf.get_rid()] if sauf else []))
	if not m.is_empty(): r.t = o.distance_to(m.position); r.n = m.normal; r.tole = m.collider is Auto
	elif d.y < -0.001: var y := Ville.sol(o.x, o.z); var t0 := (y - o.y) / d.y; if t0 < r.t: r.t = t0; r.n = Vector3.UP
	for q in agents + gens + gardes + fant:
		if q.get("terre", 0.0) > 0 or not q.n.visible: continue
		var p: Vector3 = q.n.position; var a := _sphere(o, d, p + Vector3.UP * 1.63, 0.17); var b := _corps(o, d, p); var k := a if a < b else b; var part := "tete" if a <= b else "torse"; var fin := Mutile.touche(q.n, o, d, r.t); if fin: part = fin[0]; k = fin[1]
		if k < r.t: r.t = k; r.qui = q; r.part = part; r.tete = part == "tete"; r.n = Vector3.ZERO; r.tole = false
	var be: Dictionary = gibier.touche(o, d, r.t) if gibier else {}   # une bête sur le trajet
	if be: r.t = be.t; r.tete = be.tete; r.n = Vector3.ZERO; r.tole = false; r.qui = be.q; gibier.blesser(be.q, dmg * (3.0 if be.tete else 1.0) * (1.0 if r.t < 45 else 0.7), o)
	elif r.qui:
		Mutile.impact(r.qui.n, r.part, o + d * float(r.t), d); r.qui.n.elan = d * 2.4 + Vector3.UP * 0.5; _blesser(r.qui, dmg * (2.6 if r.tete else 1.0) * (1.0 if r.t < 40 else 0.8), r.part)
		if r.qui.get("pv", 100.0) > 0: r.qui.n.elan = Vector3.ZERO
	elif r.tole:
		var a: Auto = m.collider; evt.emit("perce", [a, a.to_local(m.position), dmg])
		if a.modele == "police": chercher(3)
		if a.modele == "fourgon": evt.emit("blinde", m.position)
	v.bouscule.balle(o, d, r.t)
	return r
## une voiture de police trop cabossée s'arrête là
func panne(a: Auto) -> void:
	for f in flics: if f.a == a and not f.get("panne", false): f.panne = true; evt.emit("panne", a)
## une balle dans une voiture. l : où, dans son repère. Une roue se crève, une vitre laisse passer la balle, le moteur souffre plus que le reste.
func percer(a: Auto, l: Vector3, dmg: float) -> void:
	if a.vol: a.etat = maxf(0.0, a.etat - dmg / 900.0); return
	var T := a.t(); var C: Array = Auto.MOD[a.modele].c; var roue := false; var dedans := l.y > T.y * 0.62 and absf(l.z) < T.z * 0.34 and g.randf() < dmg / 90.0
	for i in C.size(): if not roue and l.y < 0.72 and absf(l.z - C[i].z) < 0.46 and l.x * C[i].x > 0: roue = true; if a.crever(i): evt.emit("pneu", a)
	a.etat = maxf(0.0, a.etat - dmg / 1100.0 * a.kd * (0.5 if a.modele == "fourgon" else (2.4 if l.z > T.z * 0.22 else 1.4)))
	var hs := a.etat < 0.35 or a.creves() >= 2
	for f in flics:
		if f.a != a: continue
		if dedans and f.get("hs", 0) + f.agents < 2: f.hs = f.get("hs", 0) + 1; tues += 1; chercher(5 if tues > 3 else 4); evt.emit("atterre", {"p": a.position, "flic": true})
		if hs and not f.get("panne", false): f.panne = true; evt.emit("panne", a)
		return
	if gangs and gangs.percee(a, dedans, hs): return
	for c in circ:
		if c.a != a: continue
		c.peur = 9.0; if a.creves(): c.vm = minf(c.vm, 6.0)
		if a.modele == "police": circ.erase(c); a.lisse = 1.25; flics.append({"a": a, "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}); chercher(3); return   # la patrouille te prend en chasse
		if (hs or dedans) and not c.has("plan"): evt.emit("fuyard", a)
		return
static func _sphere(o: Vector3, d: Vector3, c: Vector3, ray: float) -> float:
	var l := c - o; var t0 := l.dot(d); if t0 < 0: return 1e9
	var e := l.length_squared() - t0 * t0; return 1e9 if e > ray * ray else t0 - sqrt(ray * ray - e)
static func _corps(o: Vector3, d: Vector3, p: Vector3) -> float:   # un cylindre debout, des chevilles aux épaules
	var a := d.x * d.x + d.z * d.z; if a < 1e-6: return 1e9
	var x := o.x - p.x; var z := o.z - p.z; var b := x * d.x + z * d.z; var q := b * b - a * (x * x + z * z - 0.0784); if q < 0: return 1e9
	var k := (-b - sqrt(q)) / a; var y := o.y + d.y * k - p.y; return k if k > 0 and y > 0.1 and y < 1.5 else 1e9
func _blesser(q: Dictionary, x: float, part := "") -> void:
	if q.has("fant"): evt.emit("fant", [q, x, part]); return   # il vit chez un ami : c'est à lui de le dire
	if q.has("ronde"): chercher(3); _renfort(q); q = agents[-1]
	var flic := agents.has(q); if Mutile.couche(part) or part == "brasR" and (flic or q.has("garde")): x = maxf(x, q.get("pv", 100.0))   # sans tête ou sans jambe il tombe ; sans la main qui tient l’arme, un homme armé aussi
	q.pv = q.get("pv", 100.0) - x
	if q.has("garde"): evt.emit("garde", q); return
	if q.pv > 0:
		if flic: q.cd = maxf(q.get("cd", 1.0), 0.8); chercher(3)
		else: q.fuit = 14.0; q.mains = 0.0; chercher(2)
		return
	tues += 1; evt.emit("atterre", {"p": q.n.position, "flic": flic})
	if flic: agents.erase(q); tombes.append(q); q.f.hs = q.f.get("hs", 0) + 1; chercher(5 if tues > 3 else 4)
	else: q.terre = 200.0; q.mains = 0.0; chercher(3 if tues < 3 else 4)
## la rue réagit à un coup de feu ; bruit : 0 silencieux, 3 très fort
func coup_de_feu(p: Vector3, bruit: int) -> void:
	if gibier and bruit > 0: gibier.bruit(p, 90.0 * bruit)
	effrayer(p, [9.0, 45.0, 60.0, 75.0][clampi(bruit, 0, 3)]); for c in circ: if c.a.position.distance_to(p) < 40 and bruit > 0: c.peur = 8.0
	if bruit > 0 and etoiles < 2 and (temoin(p, 55.0) or patrouille(p, 90.0) or Dehors.dedans(p.x, p.z) and g.randf() < 0.18): chercher(2)   # à la campagne, si personne ne voit, personne n'appelle
	elif bruit > 0 and etoiles: der = moi; cache = minf(cache, 2.0)
## une voiture de police qui passe dans le coin, et qui voit
func patrouille(p: Vector3, r: float) -> bool: return circ.any(func(c): return c.a.modele == "police" and c.a.position.distance_to(p) < r and _voit(c.a.position + Vector3.UP * 1.5, p + Vector3.UP * 1.3))
## le passant au bout du canon
func vise_par(o: Vector3, d: Vector3, r := 6.0) -> Dictionary:
	var b := {}; var m := r
	for q in gens + gardes: if q.terre <= 0 and q.n.visible and not q.has("ronde"): var c: Vector3 = q.n.position + Vector3.UP * 1.2; var l := (c - o).dot(d); if l > 0.3 and l < m + 3.0 and moi.distance_to(q.n.position) < m and (o + d * l).distance_to(c) < 0.65: m = moi.distance_to(q.n.position); b = q
	return b
