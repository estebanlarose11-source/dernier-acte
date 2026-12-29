class_name Engins extends Node
## Tous les autres véhicules se conduisent aussi : ceux de l'aéroport (avions, bus, tracteurs à bagages, repousseurs, camions, passerelles, navettes), le tracteur de la ferme, le chariot du port, le petit avion du cartel.
## Garés, ils font partie du décor. Quand on s'approche, le morceau de décor est remplacé par une vraie « Auto », au même endroit. Modèles et places : tools/art/aeroport/engins.gd → data/engins.json.
## Ce qui a été pris revient deux jours plus tard : Empire.V().engins = {numéro: jour}
const RETOUR := 2
const AVIONS := ["petit", "coucou", "turbo", "jet", "avion", "cargo"]
const TOUS := ["bagagiste", "repousseur", "traiteur", "citerne", "bus", "escalier", "navette", "tracteur", "chariot", "petit", "coucou", "turbo", "jet", "avion", "cargo"]
const DROIT := {"jet": PI / 2, "bus": 0.0175}      # modèles rangés de travers : de combien les tourner pour que le nez soit devant (mesuré par --axes)
static var D := {}
static var _fi := {}
static var _orig := {}
var jv: JeuVille
var L: Array = []            # {k, p, cap, n: numéro, d: morceaux du décor, noeud}
var eveil := {}              # numéro -> Auto
var _cache := {}             # numéro -> vrai si le décor est caché
var _sur := 0; var _t := 0.0; var _vu := {}
func _init(v: JeuVille) -> void: jv = v; name = "Engins"
static func lire() -> void: if D.is_empty(): D = JSON.parse_string(FileAccess.get_file_as_string("res://data/engins.json"))
static func est(m: String) -> bool: return m in TOUS
static func fiche(m: String) -> Dictionary:
	if _fi.has(m): return _fi[m]
	lire(); var o := {}
	if D.m.has(m):
		var q: Dictionary = D.m[m]; o = {"t": Vector3(q.t[0], q.t[1], q.t[2]), "c": q.c.map(func(c): return Vector3(c[0], c[1], c[2])), "r": q.r, "caisse": load("res://assets/aeroport/v_%s.res" % m)}
		for i in q.c.size(): o["r%d" % i] = load("res://assets/aeroport/v_%s_r%d.res" % [m, i])
		if DROIT.has(m): o.caisse = _tour(o.caisse, DROIT[m]); var B := Basis(Vector3.UP, DROIT[m]); o.c = o.c.map(func(c): return B * c); if m == "jet": o.t = Vector3(o.t.z, o.t.y, o.t.x)
		if m == "navette": o.caisse = _tour(o.caisse); o.c = o.c.map(func(c): return Vector3(-c.x, c.y, -c.z))   # ce modèle est rangé l'avant derrière
	else:
		var me: Mesh = _tour(Places._chariot()) if m == "chariot" else _tour(Dehors.MES.tracteur, -PI / 2) if m == "tracteur" else Dehors.MES["avion" if m == "coucou" else m]; var b := me.get_aabb(); o = {"t": b.size, "c": [], "r": 0.4, "caisse": me}
	_fi[m] = o; return o
static func _tour(m: Mesh, an := PI) -> ArrayMesh:   # les fourches devant
	var r: ArrayMesh = null
	for i in m.get_surface_count(): var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); s.append_from(m, i, Transform3D(Basis(Vector3.UP, an), Vector3.ZERO)); r = s.commit(r); r.surface_set_material(i, m.surface_get_material(i))
	return r
func _ready() -> void:
	lire(); var i := 0
	for g in D.g: var p := Aeroport.monde(g[1], 0, g[2]); p.y = Aeroport.hauteur(p.x, p.z); L.append({"k": g[0], "p": p, "cap": wrapf(g[3] + (0.0 if g[0] == "navette" else PI) - (PI / 2 if g[0] == "jet" else 0.0), -PI, PI), "n": i, "d": g[4], "noeud": null}); i += 1
	i = 1000; for g in jv.ville.engins: L.append({"k": g[0], "p": g[2], "cap": g[3] + (PI / 2 if g[0] == "tracteur" else 0.0), "n": i, "d": null, "noeud": g[1]}); i += 1
static func pris() -> Dictionary:
	var V: Dictionary = Empire.V(); if not V.get("engins") is Dictionary: V.engins = {}
	return V.engins
static func parti(n: int) -> bool: return int(Empire.V().jour) < int(pris().get(str(n), -99))
func autos() -> Array: return eveil.values().filter(func(a): return is_instance_valid(a) and a != jv.auto and not a.volee)
func pas(dt: float) -> void:
	_t -= dt; if _t > 0: return
	_t = 0.25; if jv.piece or jv.detenu: return
	var p := jv.ici(); var A := jv.aero; var la: Node = A.morceaux.get("objets_ville"); var id := la.get_instance_id() if la else 0
	if id != _sur: _sur = id; for n in _cache.keys(): if n < 1000: _cache.erase(n)   # l'aéroport vient d'être rechargé
	var loin := not Aeroport.dans(p.x, p.z)
	for q in L:
		var n: int = q.n
		if n < 1000 and (loin or A.niv != "ville"):
			if eveil.has(n): _coucher(q)
			continue
		if q.noeud == null and n >= 1000 or q.noeud != null and not is_instance_valid(q.noeud): continue
		var f := fiche(q.k); var e: float = Vector2(p.x - q.p.x, p.z - q.p.z).length(); var r: float = f.t.z * 0.5 + 16.0
		if parti(n):
			if not _cache.has(n) and e < r + 900.0: _cacher(q, true)
			if eveil.has(n) and (not is_instance_valid(eveil[n]) or eveil[n].volee): eveil.erase(n)
			continue
		if _cache.has(n) and not eveil.has(n): _cacher(q, false)
		if eveil.has(n):
			var a = eveil[n]; if not is_instance_valid(a): eveil.erase(n); _cacher(q, false)
			elif a.volee: pass
			elif e > r + 12.0: _coucher(q)
		elif e < r and eveil.size() < 14 and _cacher(q, true):
			var a := Auto.new(q.k); jv.add_child(a); a.poser(q.p + Vector3(0, 0.02, 0), q.cap); a.set_meta("engin", n); eveil[n] = a
func _coucher(q: Dictionary) -> void:
	var a = eveil.get(q.n); eveil.erase(q.n); if is_instance_valid(a) and not a.volee and a != jv.auto: a.queue_free()
	_cacher(q, false)
## montre ou cache le morceau de décor ; faux s'il n'est pas chargé
func _cacher(q: Dictionary, o: bool) -> bool:
	if q.noeud: q.noeud.visible = not o
	elif q.k in AVIONS:
		var av: Node = jv.aero.morceaux.get("avions"); if av == null: return false
		(av.get_child(int(q.d)) as Node3D).visible = not o
	else:
		var ob: Node = jv.aero.morceaux.get("objets_ville"); if ob == null: return false
		for z in q.d:
			var m: MultiMesh = (ob.get_child(int(z[0])) as MultiMeshInstance3D).multimesh; var c := Vector2i(int(z[0]), int(z[1])); if not _orig.has(c): _orig[c] = m.get_instance_transform(c.y)
			var x: Transform3D = _orig[c]; m.set_instance_transform(c.y, Transform3D(x.basis.scaled(Vector3.ONE * 0.0001), x.origin - Vector3(0, 60, 0)) if o else x)
	if o: _cache[q.n] = true
	else: _cache.erase(q.n)
	if q.noeud == null: _murs(q, o)
	return true
func _murs(q: Dictionary, o: bool) -> void:   # et le mur qui l'entourait
	var f := fiche(q.k); var c := Aeroport.local(q.p); var B := Basis(Vector3.UP, q.cap + PI).inverse(); var la: float = (Avion.E[q.k].f.x if q.k in AVIONS else f.t.x) / 2 + 0.35; var lo: float = f.t.z / 2 + 0.4; var n: int = Aeroport.NOMS.find("ville")
	if o:
		var R := []
		for i in [-1, 0, 1]: for j in [-1, 0, 1]:
			var k := Vector3i(floori(c.x / Aeroport.M) + i, floori(c.z / Aeroport.M) + j, n)
			for m in Aeroport._murs.get(k, []).duplicate(): var l: Vector3 = B * (Vector3((m[0] + m[2]) / 2, 0, (m[1] + m[3]) / 2) - Vector3(c.x, 0, c.z)); if absf(l.x) < la and absf(l.z) < lo and m[2] - m[0] < lo * 2.4 and m[3] - m[1] < lo * 2.4: Aeroport._murs[k].erase(m); R.append([k, m]); jv.aero.refaire(k)
		_vu[q.n] = R
	else:
		for z in _vu.get(q.n, []): Aeroport._murs[z[0]].append(z[1]); jv.aero.refaire(z[0])
		_vu.erase(q.n)
func _exit_tree() -> void:   # tout remettre en place pour la partie suivante
	for q in L: if _cache.has(q.n) and q.noeud == null and q.n < 1000: _murs(q, false)
	for c in _orig: var ob: Node = jv.aero.morceaux.get("objets_ville") if is_instance_valid(jv.aero) else null; if ob: ob.get_child(c.x).multimesh.set_instance_transform(c.y, _orig[c])
## on vient de monter dedans pour la première fois
func prendre(a: Auto) -> void:
	if not a.has_meta("engin"): return
	var n: int = a.get_meta("engin"); a.remove_meta("engin"); eveil.erase(n); pris()[str(n)] = int(jv.V.jour) + RETOUR; jv.coop.dit("ciel", ["engin", n])
	if a.vol: jv.vie.chercher(3 if a.modele in ["avion", "cargo", "jet"] else 2); jv.chauffe(8.0); jv.dire("La tour de contrôle a prévenu la police", "bad")
func recu(n: int) -> void:
	pris()[str(n)] = int(jv.V.jour) + RETOUR; _t = 0.0
	if eveil.has(n): var a = eveil[n]; eveil.erase(n); if is_instance_valid(a) and a != jv.auto and not a.volee: a.queue_free()
var _dec := 0.0
func bruit(dt: float) -> void:   # le moteur des avions, et l'aide au pilote
	var b: Auto = null; var m := 900.0
	for a in [jv.auto] + jv.laissees + jv.coop.autos_amis(): if is_instance_valid(a) and a and a.vol.has("ailes") and a.vol.rpm > 0.05: var e: float = a.position.distance_to(jv.ici()); if e < m: m = e; b = a
	jv.sons.boucle("tunnel", (0.16 + 0.5 * b.vol.th) * b.vol.rpm if b else 0.0, b.position if b else jv.ici(), dt); if b and jv.sons.L.has("tunnel"): jv.sons.L.tunnel[0].pitch_scale = 0.7 + 0.6 * b.vol.th + 0.3 * clampf(b.vol.v / 100.0, 0, 1)
	var a: Auto = jv.auto; if a == null or not a.vol.has("ailes"): return
	_dec -= dt; if _dec > 0 or a.vol.pose: return
	if a.vol.get("hors", false): _dec = 9.0; jv.dire("Fin de la carte : l’avion fait demi-tour", "aide")
	elif a.vol.v < Avion.E[a.modele].vs * 0.82: _dec = 5.0; jv.dire("Trop lent, tu décroches ! Baisse le nez et remets les gaz", "bad")
