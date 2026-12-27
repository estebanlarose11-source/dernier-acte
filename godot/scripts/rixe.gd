class_name Rixe extends RefCounted
## Se battre en prison : tes poings, ceux des détenus, le cercle qui se forme autour, les surveillants qui arrivent, l'infirmerie ou le cachot.
## Detenu fait vivre tout le monde ; ici on ne s'occupe que de ceux qui se battent, qui sont à terre ou qui accourent.
const PORTEE := 1.55
const FORCE := 24.0            # ton coup de poing
const SIFFLET := 7.0           # secondes avant que le bruit alerte un surveillant qui n'a rien vu
const CACHOT := 6.0            # heures de cachot pour une bagarre vue jusqu'au bout
const MOTS := {
	"rage": ["« Viens, viens ! »", "« Tu vas regretter. »", "« Ici, c’est chez moi. »", "« Allez, montre ! »"],
	"peur": ["« Ça va, ça va ! »", "« Surveillant ! »", "« J’ai rien fait, moi ! »"],
	"fini": ["« C’est bon… t’as gagné. »", "« Arrête, arrête ! »"],
	"cercle": ["« Allez ! Allez ! »", "« Dans les côtes ! »", "« Oh oh oh ! »", "« Reste debout ! »", "« Ils arrivent, faites vite ! »"],
	"garde": ["« On se sépare ! »", "« Contre le mur, tout de suite ! »", "« Ça suffit ! »"]}
var D: Detenu
var jv: JeuVille
var cote := 0
var _cd := 0.0
var _der := 99.0               # secondes depuis ton dernier coup
var bruit := 0.0               # depuis combien de temps ça cogne
var alerte := false            # les surveillants arrivent
var duel := {}                 # une bagarre entre deux détenus, de temps en temps
var _duelT := 70.0
var _cri := 0.0

func _init(d: Detenu) -> void: D = d; jv = d.jv
func libre() -> bool: return jv.etat == "pied" and jv.j.terre <= 0 and D.jauge == null and jv.j.an == ""
func libre_menu() -> bool: return D.T.P.cachot <= 0 and not en_cours()
func en_cours() -> bool: return D.gars.values().any(func(q): return q.get("rage", 0.0) > 0) or D.gardes.any(func(q): return q.get("rage", 0.0) > 0)
func adversaire() -> Dictionary:   # celui qu'on montre en haut de l'écran
	var b := {}; var m := 9.0
	for q in D.gars.values() + D.gardes: if q.get("rage", 0.0) > 0 and not q.has("contre"): var e: float = D.lieu(q).distance_to(D.moi()); if e < m: m = e; b = q
	return b

# ───── tes coups
func frapper() -> bool:
	if not libre() or _cd > 0 or jv.parade() or jv.j.esq > 0: return false
	var c: Array = jv.bagarre.lancer(); _cd = Coups.G[c[0]][0] + 0.05; var p := D.moi(); var f: Vector3 = jv.j.avant(); var b := {}; var m: float = Coups.G[c[0]][2] + 0.1
	for q in D.gars.values() + D.gardes:
		if q.get("sol", 0.0) > 0 or q.get("tombe", 0.0) > 0 or not q.n.visible or absf(q.y - p.y) > 1.0 or D.hs(q): continue
		var d := D.lieu(q) - p; d.y = 0; var e := d.length(); if e < m and (e < 0.5 or f.dot(d / e) > 0.45): m = e; b = q
	if b.is_empty(): jv.sons.jouer("sac", null, -16.0); return false
	_der = 0.0; Coups.anticiper(b, D.T.cran(b.nom) if b.has("nom") else 0.7); jv.bagarre.plus_tard(c[0], func(): if is_instance_valid(b.n) and b.get("sol", 0.0) <= 0 and D.lieu(b).distance_to(D.moi()) < Coups.G[c[0]][2] + 0.7: encaisser(b, FORCE * c[2], D.moi(), null, c[0], c[1])); return true
func encaisser(q: Dictionary, x: float, de: Vector3, contre = null, g := 0, main := 0) -> void:
	var r := D.lieu(q) - de; r.y = 0; var k := Coups.recoit(q, g, main, r.normalized()); q.pv = q.get("pv", D.T.coriace(q.nom) if q.has("nom") else 190.0) - x * k; q.erase("poste")
	if contre != null: jv.sons.jouer("coup", q.n.global_position, -4.0)
	else: jv.bagarre.bruit(q.n.global_position, k, g); Empire.stat("coups", 1)
	if q.pv <= 0: tomber(q, contre); return
	if q.get("rage", 0.0) > 0:
		if q.has("nom") and q.pv < 24.0 and D.T.cran(q.nom) < 0.95 and contre == null: ceder(q)
		return
	if contre != null: return
	if not q.has("nom"): enrager(q); alerter(); return   # un surveillant
	if D.T.cran(q.nom) > 0.4: enrager(q)
	else: D.bulle(q, MOTS.peur.pick_random()); q.fuit = 9.0; q.t = 0.0; D.T.P.gars[q.nom].humeur = maxf(0, D.T.P.gars[q.nom].humeur - 0.3)
	if not jv.V.vu.has("rixe"): jv.V.vu.rixe = 1; jv.hud.conseil("Clic gauche : enchaîner. Maj + clic : coup de pied. Clic droit : la garde. Espace : esquiver. Finis vite et éloigne-toi : si les surveillants te prennent, c’est le cachot.", 10.0)
func provoquer(nom: String) -> void:
	var q: Dictionary = D.gars[nom]; enrager(q); q.cd = 1.2
	if D.lieu(q).distance_to(D.moi()) > 6.0 or absf(q.y - D.moi().y) > 1.0: var p := D.moi() + jv.j.avant() * 1.9; q.x = p.x; q.y = p.y; q.z = p.z; q.yaw = jv.j.lacet + PI
	for k in D.gars:   # un caïd ne vient jamais seul
		if k != nom and D.T.gars(nom)[4] == "caïd" and D.libre(D.gars[k]) and D.T.cran(k) > 0.45 and D.lieu(D.gars[k]).distance_to(D.lieu(q)) < 6.0 and randf() < 0.4: enrager(D.gars[k]); break
func enrager(q: Dictionary) -> void:
	q.erase("poste"); q.erase("contre"); q.rage = 40.0; q.fuit = 0.0; q.cd = randf_range(0.5, 1.0); q.pv = q.get("pv", D.T.coriace(q.nom) if q.has("nom") else 190.0); D.bulle(q, MOTS["rage" if q.has("nom") else "garde"].pick_random())
func ceder(q: Dictionary) -> void:
	q.rage = 0.0; q.fuit = 8.0; q.t = 0.0; D.bulle(q, MOTS.fini.pick_random()); D.T.P.rep = minf(100, D.T.P.rep + 4); D.T.P.coups += 1; jv.dire("%s laisse tomber. Ta réputation monte" % q.nom, "or")
func tomber(q: Dictionary, contre = null) -> void:
	q.rage = 0.0; q.frappe = 0.0; q.sol = 45.0; q.pv = 100.0; jv.sons.jouer("aie", q.n.global_position)
	if not q.has("nom"): q.sol = 20.0; q.pv = 190.0; D.T.P.reste += 1; D.T.P.soupcon = 100.0; jv.dire("Tu as mis un surveillant à terre : un jour de plus, et les autres arrivent", "bad"); alerter(); return
	if contre == null:
		D.T.bagarre(q.nom, true); jv.dire("%s est au tapis" % q.nom, "or")
		if not jv.V.vu.has("fouille_t"): jv.V.vu.fouille_t = 1; jv.hud.conseil("Il ne bouge plus : maintiens E près de lui pour vider ses poches, puis disparais avant les surveillants.", 8.0)
	else: D.T.P.gars[q.nom].ko = 8.0; contre.rage = 0.0; contre.erase("contre"); duel = {}

# ───── les surveillants
func alerter() -> void:
	if alerte: return
	alerte = true; jv.sons.jouer("sonnerie"); jv.dire("Les surveillants arrivent !", "bad"); var z := Prison.zone(D.moi())
	if not D.gardes.any(func(q): return Prison.zone(D.lieu(q)) == z and q.get("sol", 0.0) <= 0):   # personne ici : deux arrivent par la porte
		var k := 0
		for q in D.gardes: if k < 2 and q.get("sol", 0.0) <= 0: var p: Vector3 = {"cour": D.P.pts.retour, "refec": D.P.pts.refec_sortie, "nef": D.P.pts.brac}.get(z, D.P.pts.brac); q.x = p.x + k * 0.8; q.y = 0.0; q.z = p.z; k += 1
func _vu(p: Vector3) -> bool: return D.gardes.any(func(q): return q.get("sol", 0.0) <= 0 and D.lieu(q).distance_to(p) < 16.0 and absf(q.y - p.y) < 1.5)
func attraper(q: Dictionary) -> void:
	alerte = false; bruit = 0.0; var f := int(D.T.P.fautes); D.bulle(q, MOTS.garde.pick_random()); for g in D.gars.values(): if g.get("rage", 0.0) > 0: g.rage = 0.0; g.fuit = 6.0; g.t = 0.0
	for g in D.gardes: g.rage = 0.0
	if f == 0 and D.T.P.soupcon < 60 and not D.gars.values().any(func(g): return g.get("sol", 0.0) > 0): D.T.P.fautes = 1; D.T.P.soupcon = minf(100, D.T.P.soupcon + 15); jv.dire("Séparés. « La prochaine fois, c’est le cachot. »", "bad"); return
	au_trou(CACHOT)
func au_trou(h: float, jours := 0) -> void:
	alerte = false; bruit = 0.0; for g in D.gars.values() + D.gardes: g.rage = 0.0; g.sol = 0.0 if g.has("nom") == false else g.get("sol", 0.0)
	var n := Taule.nb(D.T.P.poche); D.T.P.poche = {}; D.T.punir(h, jours); jv.sons.jouer("barr"); jv.noir(func(): jv.V.sante = maxf(jv.V.sante, 35.0); jv.j.poser(D.P.o + D.P.pts.cachot, PI); jv.hud.carte("Au cachot", "%d heures" % int(h), "Ils t’ont pris %d pochons" % n if n else "Seul, et du béton"); jv.garder())
## plus de santé : l'infirmerie si c'est un détenu, le cachot si c'est un surveillant
func perdu() -> void:
	var L: Array = D.gars.values().filter(func(q): return q.get("rage", 0.0) > 0); var par_garde: bool = D.gardes.any(func(q): return q.get("rage", 0.0) > 0); alerte = false; bruit = 0.0
	jv.V.sante = 1.0; jv.j.terre = 4.0; Empire.stat("terre", 1)
	if par_garde or L.is_empty(): au_trou(12.0, 1); return
	var x: float = D.T.P.argent; D.T.bagarre(L[0].nom, false); x -= D.T.P.argent; for q in L: q.rage = 0.0; q.fuit = 5.0
	jv.noir(func(): jv.V.sante = 55.0; jv.j.poser(D.P.o + D.P.pts.arrivee, PI); jv.hud.carte("Au tapis", "Tu te réveilles dans ta cellule", "%s s’est servi : %s" % [L[0].nom, Campagne.eur(x)]); jv.garder(), 0.8)

# ───── chaque image
func pas(dt: float) -> void:
	jv.bagarre.pas_coups(dt)
	_cd = maxf(0, _cd - dt); _der += dt; var p := D.moi(); var bat := en_cours()
	if bat and _der < 30.0 or duel:
		bruit += dt * (2.2 if _vu(p) else 1.0); if bruit > SIFFLET and not alerte: alerter()
		_cri -= dt; if _cri <= 0: _cri = randf_range(1.6, 3.2); var L: Array = D.gars.values().filter(func(q): return q.has("cercle")); if L: D.bulle(L.pick_random(), MOTS.cercle.pick_random())
	else: bruit = maxf(0, bruit - dt)
	if alerte and not bat and duel.is_empty() and _der > 11.0: alerte = false; bruit = 0.0; jv.dire("Ils n’ont rien vu. Personne ne parlera", "or")
	_duels(dt)
	# le cercle : ceux qui sont tout près s'arrêtent et regardent
	var c = _centre(); for q in D.gars.values():
		if c == null or not D.libre(q) or D.lieu(q).distance_to(c) > 10.0 or absf(q.y - c.y) > 1.0: q.erase("cercle"); continue
		if not q.has("cercle") and D.gars.values().filter(func(z): return z.has("cercle")).size() < 9: q.cercle = true; q.erase("poste")
	if c != null: jv.sons.boucle("foule", 0.45, null, dt)
func _centre():
	if duel: return (D.lieu(duel.a) + D.lieu(duel.b)) / 2
	var a := adversaire(); return null if a.is_empty() else (D.lieu(a) + D.moi()) / 2
## deux détenus se tapent dessus, loin de toi ou sous ton nez
func _duels(dt: float) -> void:
	if duel: if D.hs(duel.a) or D.hs(duel.b) or duel.a.get("rage", 0.0) <= 0 or duel.b.get("rage", 0.0) <= 0: for q in [duel.a, duel.b]: if q.has("contre"): q.erase("contre"); q.rage = 0.0
	if duel and not duel.a.has("contre"): duel = {}
	_duelT -= dt; if _duelT > 0: return
	_duelT = randf_range(90, 190); if duel or en_cours() or D.T.moment() == "nuit" or D.T.P.cachot > 0: return
	var z := Prison.zone(D.moi()); var L: Array = D.gars.values().filter(func(q): return D.libre(q) and Prison.zone(D.lieu(q)) == z and absf(q.y - D.moi().y) < 1.0 and D.T.cran(q.nom) > 0.4); L.shuffle()
	for a in L: for b in L: if not is_same(a, b) and D.lieu(a).distance_to(D.lieu(b)) < 7.0: lancer_duel(a, b); return
func lancer_duel(a: Dictionary, b: Dictionary) -> void: enrager(a); enrager(b); a.contre = b; b.contre = a; duel = {"a": a, "b": b}; bruit = 0.0
## vrai : on s'est occupé de lui
func vivre(q: Dictionary, dt: float) -> bool:
	q.choc = maxf(0.0, q.get("choc", 0.0) - dt * 3.2); q.fuit = maxf(0.0, q.get("fuit", 0.0) - dt); var garde: bool = not q.has("nom")
	if q.get("sol", 0.0) > 0:
		q.sol -= dt; if q.sol <= 0 and not garde: D.recoucher(q)   # des amis le ramènent dans sa cellule
		q.n.vivre({"x": q.x, "y": q.y, "z": q.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false); return true
	var rage: float = q.get("rage", 0.0); var p := D.lieu(q); var moi := D.moi()
	if garde and alerte and rage <= 0 and Prison.zone(p) == Prison.zone(moi):   # il accourt, matraque en main
		var but: Vector3 = moi if _der < 12.0 or duel.is_empty() else (_centre() if _centre() != null else moi); var d := but - p; d.y = 0; var l := d.length(); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 8)); var mv := 0.0
		if absf(moi.y - q.y) > 1.0 and l < 9.0: q.y = moi.y   # par l'escalier
		if l > 1.35: mv = 4.6; p = D.glisser(q, d / l * mv * dt)
		elif duel and _der > 12.0: for z in [duel.a, duel.b]: z.rage = 0.0; z.erase("contre"); z.fuit = 5.0; z.t = 0.0; duel = {}; alerte = false; bruit = 0.0; D.bulle(q, MOTS.garde.pick_random())
		elif _der < 1.4: enrager(q); q.rage = 8.0; q.cd = 0.3
		elif _der < 12.0: attraper(q); return true
		_poser(q, p, dt, "", mv); return true
	if rage <= 0:
		if q.choc > 0 and q.has("recul"): p = D.glisser(q, q.recul * dt * q.choc); _poser(q, p, dt, "", 0.0); return true
		if q.has("cercle"):
			var c = _centre(); if c == null: return false
			var d: Vector3 = c - p; d.y = 0; var l: float = d.length(); q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 7)); var mv := 0.0; if l > 3.6: mv = 2.6; p = D.glisser(q, d / l * mv * dt)
			elif l < 2.5: p = D.glisser(q, -d / l * 1.6 * dt)
			_poser(q, p, dt, ("talk" if hash(q.nom) % 3 else "tir") if mv == 0 else "", mv); return true
		return false
	q.rage = rage - dt; q.cd = q.get("cd", 1.0) - dt; var cible: Vector3 = D.lieu(q.contre) if q.has("contre") else moi; var d := cible - p; d.y = 0; var e := d.length(); var an := "boxe"; var mv := 0.0
	q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 9))
	if not q.has("contre") and (e > 14.0 or absf(moi.y - q.y) > 1.2 or Prison.zone(moi) != Prison.zone(p) or not D.T.ouvertes() and absf(moi.z) > 4.1 and not garde): q.rage = 0.0; if not garde: D.T.P.rep = maxf(0, D.T.P.rep - 5); jv.dire("Tu as reculé : ça se sait vite, ici", "bad")
	var libre_ := true; if not q.has("contre"): for z in D.gars.values() + D.gardes: if not is_same(z, q) and not z.has("contre") and z.get("frappe", 0.0) > 0 and z.get("rage", 0.0) > 0: libre_ = false
	var r := Coups.penser(q, d, dt, libre_, [Coups.MATRAQUE] if garde else [Coups.DIRECT, Coups.DIRECT, Coups.CROCHET, Coups.CROCHET, Coups.UPPERCUT, Coups.PIED], 1.2 if garde else 1.0); p = D.glisser(q, r.v); mv = r.mv; an = r.an
	if r.touche:
		var x := randf_range(10.5, 11.5) if garde else randf_range(6.5, 10.0) * (1.25 if D.T.gars(q.nom)[4] == "caïd" else 1.0)
		if q.has("contre"): Coups.anticiper(q.contre, D.T.cran(q.contre.nom)); encaisser(q.contre, x * 1.6 * Coups.G[q.geste][3], p, q, q.geste, q.main)
		else: Coups.toi(jv, q, x)
	_poser(q, p, dt, an, mv); return true
func _poser(q: Dictionary, p: Vector3, dt: float, an: String, mv: float) -> void:
	q.x = p.x; q.z = p.z; q.n.vivre(Coups.pose(q, {"x": q.x, "y": q.y, "z": q.z, "yaw": q.yaw, "an": an, "mv": mv}), dt, false)
