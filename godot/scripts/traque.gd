class_name Traque extends Node3D
## La fuite après un braquage, jouée dans la ville, et ce que la police ajoute aux grosses poursuites : barrages, herses, et les coins où se faire oublier.
## res : le butin en jeu (ce que rend Casse.resultat, avec res.fuite = {n : étoiles, sor}). Semer la police : tout est à toi. Se faire prendre : tout est perdu.
const COINS := {"garage": "Le fond de l’atelier de Mirko", "c_auto": "La cour du carrossier", "c_lavage": "Sous les rouleaux du lavage", "hangar": "Le hangar des quais", "station": "Derrière la station-service", "c_techno": "La cour de l’entrepôt"}
const PRIX := 400.0            # par étoile, pour qu'on ferme le rideau sans poser de question
const TOUS := [26.0, 38.0]     # secondes entre deux barrages
var jv; var res := {}; var A: Array = []          # A : barrages {p, d, a: [autos], h: herse, agents, t}
var _pro := 14.0; var fini := 0.0; var bilan := {}; var _t := 0.0; var creves := 0; var bande := ""      # bande : ce n’est pas la police, c’est elle qui te court après

func _init(j) -> void: jv = j; name = "Traque"
func enjeu() -> float: return res.cash + Casse._cote(res.objets) if res else 0.0
## la voiture attend, la police arrive
func partir(r: Dictionary) -> void:
	res = r; var f: Dictionary = r.fuite; jv.V.fuite = null if Reseau.a_plusieurs() else r.duplicate(true)
	if f.sor != "pied":
		var a: Auto = jv.mienne if is_instance_valid(jv.mienne) and f.sor == "voiture" else null
		if a == null: a = Auto.new(f.m); jv.add_child(a); var p: Array = jv.libre(jv.j.position); a.poser(p[0], p[1]); a.volee = true; jv.laissees.append(a)
		a.relever(); jv.monter(a); a.age = 0.0
	if f.get("aide", 0.0) > 0.0: jv.vie.fuite *= 1.0 - 0.3 * f.aide
	jv.vie.fuite *= float(f.get("dur", 1.0)); bande = Rivaux.du_lieu(str(r.lieu))
	if bande:
		jv.gangs.lancer(bande, 2 + int(f.n) / 3); if f.n >= 4: jv.gangs.lancer(bande, 2)
		jv.hud.carte("La fuite", Campagne.eur(enjeu()), "« %s » te courent après. Sème leurs voitures" % Bandes.GANGS[bande].n); jv.sons.jouer("sting"); jv.garder(); return
	jv.vie.chercher(int(f.n)); jv.hud.carte("La fuite", Campagne.eur(enjeu()), "Sème la police, ou trouve un coin où te cacher"); jv.sons.jouer("sting"); jv.garder()
func pas(dt: float) -> void:
	_t += dt; var E: int = jv.vie.etoiles
	if res and fini <= 0.0 and E == 0 and jv.detenu == null and (bande == "" or not jv.gangs.autos.any(func(q): return q.g == bande) and not jv.vie.gens.any(func(q): return q.has("clan") and q.clan.r == "descente" and q.clan.g == bande and not q.clan.hs and jv.vie.dist(q.n.position) < 70.0)): gagner()
	if fini > 0.0:
		fini -= dt
		if fini <= 0.0 or fini < 9.0 and (jv.auto == null or jv.auto.vit.length() < 3.0):
			if jv.etat in ["pied", "auto"]: fini = 0.0; var b := bilan; bilan = {}; jv.ouvrir("bilan", b)
			else: fini = 0.5
	for q in A.duplicate(): _tenir(q, dt, E)
	if E < 3 or jv.piece or jv.passe >= 0 or jv.vie.en_l_air(): _pro = maxf(_pro, 10.0); return
	_pro -= dt * (1.0 + 0.3 * (E - 3))
	if _pro <= 0.0: _pro = randf_range(TOUS[0], TOUS[1]) if _dresser() else 3.0
func gagner() -> void:
	Antenne.fait("semee")
	var B := Campagne.encaisser(res); B.defis = res.get("defis", []); B.t = res.get("t", 0.0); bilan = B; res = {}; jv.V.fuite = null; fini = 12.0; jv.vie.fuite = Progression.fuite(); jv.hud.carte("Tu les as semés", "Le butin est à toi", ""); jv.sons.jouer("sting"); jv.garder()
## arrêté, ou tombé en route
func perdre(why: String) -> void:
	if res.is_empty(): return
	var r := res; res = {}; r.ok = false; r.cash = 0.0; r.objets = {}; r.etoiles = 0; r.why = why; r.defis = []; Campagne.encaisser(r); jv.V.fuite = null; jv.vie.fuite = Progression.fuite(); jv.dire("Le butin du braquage est perdu", "bad"); jv.garder()
## le jeu a été fermé en pleine fuite : on s'en est tiré, en lâchant un tiers
static func reprendre(V: Dictionary) -> Dictionary:
	var r = V.get("fuite"); V.fuite = null; if not r is Dictionary or not r.has("lieu"): return {}
	r.cash = roundf(r.cash * 0.65); for k in r.objets.keys(): r.objets[k] = int(ceilf(r.objets[k] * 0.65)); if r.objets[k] <= 0: r.objets.erase(k)
	r.notes = ["Tu as semé la police, mais un tiers du butin a fini sur la route."]; var B := Campagne.encaisser(r); B.defis = r.get("defis", []); B.t = r.get("t", 0.0); return B

# ───── les barrages
func _dresser() -> bool:   # deux carrefours plus loin, dans le sens où il va
	var a: Auto = jv.auto; if a == null or a.vit.length() < 7.0 or A.size() >= 2 or not Dehors.dedans(a.position.x, a.position.z): return false
	var f := Pli.dir_plat(a.position, a.avant()); var d := Vector2i(int(signf(f.x)), 0) if absf(f.x) > absf(f.z) else Vector2i(0, int(signf(f.z))); if maxf(absf(f.x), absf(f.z)) < 0.85: return false
	var n := Vie.pres(a.position + a.avant() * 40.0) + d; if not Vie.libre(n, d) or n.y == Ville.RIV and d.y != 0: return false
	var c := Pli.monde((Vie.noeud(n) + Vie.noeud(n + d)) * 0.5); if c.distance_to(a.position) < 95.0 or A.any(func(q): return q.p.distance_to(c) < 60.0): return false
	poser(c, d); Antenne.fait("barrage"); jv.sons.jouer("radio"); jv.dire("Barrage devant ! Tourne avant, ou passe par le trottoir", "bad"); return true
func poser(c: Vector3, d: Vector2i) -> Dictionary:
	var cf := Pli.plat(c); cf.y = 0; var dir := Pli.dir(cf, Vector3(d.x, 0, d.y)); var cote := Vector3(-dir.z, 0, dir.x); var cap := atan2(cote.x, cote.z); var q := {"p": c, "d": dir, "a": [], "t": 0.0, "f": [], "s": 1.0 if randf() < 0.5 else -1.0}
	for e in [-1.0, 1.0]:
		var a := Auto.new("police"); jv.add_child(a); a.poser(c + cote * (e * 2.75) + dir * (0.5 * e), cap + 0.28 * e + (PI if e > 0 else 0.0)); a.sirene = true; a.set_meta("barrage", true); q.a.append(a); q.f.append({"a": a, "agents": 0, "fixe": true})
	q.h = _herse(c - dir * 9.0 + cote * (q.s * 2.6), cap); q.hp = c - dir * 9.0 + cote * (q.s * 2.6); q.c = cote; A.append(q)
	return q
## la herse : un accordéon de métal noir hérissé de pointes, sur une voie
func _herse(p: Vector3, cap: float) -> Node3D:
	var g := Node3D.new(); add_child(g); g.position = p + Vector3.UP * 0.02; g.rotation.y = cap - PI / 2
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.05, 0.05, 0.055); m.roughness = 0.45; m.metallic = 0.7; var ac := StandardMaterial3D.new(); ac.albedo_color = Color(0.62, 0.64, 0.67); ac.metallic = 1.0; ac.roughness = 0.28; var ja := StandardMaterial3D.new(); ja.albedo_color = Color(0.85, 0.62, 0.04); ja.roughness = 0.5
	var L := 4.6; var n := 12; var bar := BoxMesh.new(); bar.size = Vector3(0.52, 0.022, 0.035); bar.material = m; var pic := CylinderMesh.new(); pic.top_radius = 0.001; pic.bottom_radius = 0.011; pic.height = 0.075; pic.radial_segments = 6; pic.rings = 0; pic.material = ac; var axe := CylinderMesh.new(); axe.top_radius = 0.016; axe.bottom_radius = 0.016; axe.height = 0.036; axe.radial_segments = 10; axe.rings = 0; axe.material = ac
	var B: Array = []; var P: Array = []; var X: Array = []
	for i in n:
		var x := -L / 2 + L * (i + 0.5) / n
		for e in [-1.0, 1.0]:
			B.append(Transform3D(Basis(Vector3.UP, e * 0.86), Vector3(x, 0.014 + 0.011 * (e + 1), 0)))
			for k in [-0.2, -0.1, 0.1, 0.2]: var o := Basis(Vector3.UP, e * 0.86) * Vector3(k, 0, 0); P.append(Transform3D(Basis(Vector3.RIGHT, 0.35 * e), Vector3(x, 0.062, 0) + o))
		X.append(Transform3D(Basis(), Vector3(x, 0.03, 0)))
	for z in [[bar, B], [pic, P], [axe, X]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = z[0]; mm.instance_count = z[1].size(); for i in z[1].size(): mm.set_instance_transform(i, z[1][i])
		var w := MultiMeshInstance3D.new(); w.multimesh = mm; w.visibility_range_end = 90.0; g.add_child(w)
	for e in [-1.0, 1.0]: var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.10, 0.07, 0.42); bm.material = ja; b.mesh = bm; b.position = Vector3(e * (L / 2 + 0.05), 0.035, 0); g.add_child(b)
	return g
func _tenir(q: Dictionary, dt: float, E: int) -> void:
	q.t += dt; var e := Vector2(q.p.x - jv.ici().x, q.p.z - jv.ici().z).length()
	if E == 0 and e > 70.0 or e > 260.0 or q.t > 90.0 and e > 90.0: retirer(q); return
	for a in q.a:
		if not is_instance_valid(a): continue
		a.sirene = E > 0; a.gyro(jv.vie.t + (0.2 if a == q.a[0] else 0.0))
		if a.vit.length() > 0.2: a.gaz = 0.0; a.frein = 0.0; a.volant = 0.0; a.frein_main = true; a.conduire(dt)
	if e < 48.0 and E > 0 and not q.get("sortis", false) and jv.vie.agents.size() < 6: q.sortis = true; for f in q.f: if is_instance_valid(f.a) and f.agents < 1: jv.vie._descendre(f)
	if jv.auto and e < 40.0: _rouler_dessus(q, jv.auto)
	for f in jv.vie.flics: if f.a.position.distance_to(q.p) < 22.0 and f.a.vit.length() > 5.0: _rouler_dessus(q, f.a)
func _rouler_dessus(q: Dictionary, a: Auto) -> void:
	if a.modele == "police" and jv.auto != a and randf() < 0.9: return   # ils savent où elle est ; quelquefois, dans l'élan…
	var C: Array = Auto.MOD[a.modele].c; var B := Basis(Vector3.UP, a.cap); var v2 := Vector3(a.vit.x, 0, a.vit.y) * get_process_delta_time()
	for i in C.size():
		var o: Vector3 = a.position + B * C[i] - q.hp; var l: float = absf(o.dot(q.c)); var w: float = o.dot(q.d); var w1: float = w - v2.dot(q.d)
		if l < 2.5 and (absf(w) < 0.32 or signf(w) != signf(w1) and absf(w) < 2.0):
			if a.crever(i): jv.sons.jouer("boum", a.position, -12.0); jv.armes._bouffee(a.position + B * C[i] + Vector3.UP * 0.2, 4, 0.3, 0.4); if a == jv.auto: creves += 1; jv.hud.secousse = 0.8; jv.dire("La herse ! Tes pneus ont lâché", "bad")
func retirer(q: Dictionary) -> void:
	A.erase(q); q.h.queue_free(); for a in q.a: if is_instance_valid(a) and a != jv.auto and not jv.laissees.has(a): a.queue_free()
func autos() -> Array:
	var L := []; for q in A: L.append_array(q.a.filter(func(a): return is_instance_valid(a) and a != jv.auto))
	return L

# ───── se faire oublier
func _ou(k: String) -> Vector3: return jv.ville.lieux[k].porte
func coins() -> Array: return COINS.keys().filter(func(k): return jv.ville.lieux.has(k))
func prix() -> float: return minf(Campagne.C.argent, PRIX * jv.vie.etoiles)
func actions(p: Vector3, L: Array, r: float) -> void:
	if jv.vie.etoiles == 0 or jv.passe >= 0: return
	for k in coins():
		var e: float = _ou(k).distance_to(p); if e > r: continue
		if jv.vie.vus or jv.vie.cache < 1.5: if e < r: L.append(JeuVille._a("cache_non", "Te cacher ici : pas tant qu’ils te voient", e * 0.2, 99.0, func(): pass)); return
		L.append(JeuVille._a("cache", "Te cacher ici, rideau baissé : %s" % Campagne.eur(prix()), e * 0.1, 1.2, func(): cacher(k))); return
func cacher(k: String) -> void:
	Campagne.C.argent -= prix()
	jv.sons.jouer("ferme"); jv.noir(func(): jv.vie.calmer(); for q in A.duplicate(): retirer(q); Empire.avancer(1.0); jv.dire("%s. Une heure plus tard, la rue est vide" % COINS[k], "or"), 0.8)
func reperes() -> Array:   # sur la carte et dans la rue
	var L := []
	if jv.vie.etoiles: for k in coins(): L.append([_ou(k), "◐", Color("7fe0a0"), COINS[k], "cache_" + k])
	for q in A: L.append([q.p, "✕", Color("ff4a3a"), "Barrage", ""])
	return L
func marques() -> Array:   # au-dessus de la rue : le barrage, et le coin le plus proche
	var L := []; var o: Vector3 = jv.ici(); for q in A: if q.p.distance_to(o) < 260.0: L.append([q.p + Vector3.UP * 2.8, "Barrage", Color("ff4a3a")])
	if jv.vie.etoiles and coins(): var C := coins(); C.sort_custom(func(a, b): return _ou(a).distance_to(o) < _ou(b).distance_to(o)); if _ou(C[0]).distance_to(o) < 400.0: L.append([_ou(C[0]) + Vector3.UP * 2.8, "Se cacher  %d m" % int(_ou(C[0]).distance_to(o)), Color("7fe0a0")])
	return L
func objectif() -> Array:
	if res.is_empty(): return []
	return ["En fuite avec %s" % Campagne.eur(enjeu()), ("Ils te voient : casse la ligne, tourne souvent" if jv.vie.vus else "Ils t’ont perdu : reste loin des sirènes") if jv.vie.etoiles else "Tu les as semés"]
