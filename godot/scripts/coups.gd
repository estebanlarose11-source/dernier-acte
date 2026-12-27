class_name Coups
## Se battre, partout pareil (rue, bandes, prison, policiers) : les coups, la garde, l'esquive, l'équilibre. Que des règles ; Perso montre, Bagarre / Rixe / Vie appellent.
## q = celui qui se bat. Clés : cd (avant son prochain coup), frappe (coup en cours, secondes restantes), geste, main, choc, ou, sens, etourdi, pare_t, tombe, secoue.
enum { DIRECT, CROCHET, UPPERCUT, PIED, MATRAQUE }
## [durée, quand il touche (0 à 1), portée, force, recul, où (0 tête, 1 ventre), déséquilibre sur 100]
const G := [[0.34, 0.42, 1.80, 0.85, 1.2, 0, 17], [0.44, 0.45, 1.70, 1.15, 1.7, 0, 33], [0.50, 0.48, 1.62, 1.40, 1.4, 0, 46], [0.58, 0.45, 2.05, 1.05, 3.4, 1, 40], [0.60, 0.48, 1.95, 1.20, 1.5, 0, 30]]
const SUITE := [DIRECT, DIRECT, CROCHET, UPPERCUT]   # ton enchaînement, si tu cliques sans t'arrêter
const CONTRE := 0.24           # lever la garde au dernier moment : il s'ouvre
const ESQUIVE := 0.32          # secondes pendant lesquelles un pas de côté évite tout
const OUVERT := 1.4            # un homme sonné encaisse plus

## de 0 (début du geste) à 1 (fin) : jusqu'où le bras est parti. Négatif : il arme son coup.
static func ext(ph: float, touche := 0.45) -> float:
	if ph <= 0 or ph >= 1: return 0.0
	if ph < touche * 0.5: return -0.30 * sin(ph / (touche * 0.5) * PI / 2)
	if ph < touche: return lerpf(-0.30, 1.0, smoothstep(0, 1, (ph - touche * 0.5) / (touche * 0.5)))
	return 1.0 - smoothstep(0, 1, clampf((ph - touche - 0.08) / (0.92 - touche), 0, 1))
static func phase(q: Dictionary) -> float: return clampf(1.0 - float(q.get("frappe", 0.0)) / _duree(q), 0, 1) if q.get("frappe", 0.0) > 0 else 0.0
static func _duree(q: Dictionary) -> float: return G[int(q.get("geste", 0))][0] * 1.35   # les autres frappent un peu plus lentement que toi : on voit venir

# ───── ton coup part
## les façons de se défendre de celui d'en face, au moment où ton coup part. cran : 0 à 1
static func anticiper(q: Dictionary, cran: float) -> void:
	if q.get("rage", 0.0) <= 0 or q.get("frappe", 0.0) > 0 or q.get("etourdi", 0.0) > 0 or q.get("choc", 0.0) > 0.35 or q.get("tombe", 0.0) > 0: return
	if randf() < 0.10 + 0.28 * cran: q.pare_t = 0.42
## il reçoit : rend par combien multiplier les dégâts
static func recoit(q: Dictionary, g: int, main: int, dir: Vector3) -> float:
	var C: Array = G[g]; var pare: bool = q.get("pare_t", 0.0) > 0.0 and g != PIED; q.ou = C[5]; q.sens = 1.0 if main == 0 else -1.0; q.erase("esq")
	q.recul = dir * float(C[4]) * (0.5 if pare else 1.0); q.choc = 0.4 if pare else 1.0; if pare: return 0.25
	var k := OUVERT if q.get("etourdi", 0.0) > 0 else 1.0; if g != DIRECT or k > 1: q.frappe = 0.0   # un gros coup coupe le sien
	if g == PIED and k > 1: q.tombe = 2.6; q.etourdi = 0.0; q.secoue = 0.0; q.frappe = 0.0; return k
	q.secoue = q.get("secoue", 0.0) + C[6]; if q.secoue >= 100.0: q.secoue = 0.0; q.etourdi = 1.5; q.frappe = 0.0
	return k

# ───── celui d'en face réfléchit
## d : vers sa cible. seul : personne d'autre n'est en train de la frapper (on ne se jette pas tous en même temps).
## Rend {v : son déplacement (m), mv : vitesse des jambes, an, touche : son coup porte maintenant}
static func penser(q: Dictionary, d: Vector3, dt: float, seul := true, gestes: Array = [DIRECT, DIRECT, CROCHET, UPPERCUT, PIED], vite := 1.0) -> Dictionary:
	var r := {"v": Vector3.ZERO, "mv": 0.0, "an": "boxe", "touche": false}; var e := d.length(); var f := d / maxf(e, 0.01); var lat := Vector3(f.z, 0, -f.x)
	for k in ["pare_t", "etourdi"]: q[k] = maxf(0.0, q.get(k, 0.0) - dt)
	q.secoue = maxf(0.0, q.get("secoue", 0.0) - dt * 9.0); if q.choc > 0 and q.has("recul"): r.v = q.recul * dt * q.choc
	if q.get("tombe", 0.0) > 0: q.tombe -= dt; q.cd = maxf(q.cd, 0.7); r.an = "lie"; return r
	if q.etourdi > 0: q.cd = maxf(q.cd, 0.35); return r
	if q.get("frappe", 0.0) > 0:
		var a := phase(q); q.frappe -= dt; var C: Array = G[int(q.geste)]; if a < C[1] and e > 1.05: r.v += f * minf(1.5 * dt, e - 1.05)
		if not q.get("porte", true) and phase(q) >= C[1] or q.frappe <= 0 and not q.get("porte", true): q.porte = true; r.touche = e < C[2]
		return r
	if q.choc > 0.3: return r
	var pret: bool = q.cd < 0.3 and seul; var veut := 1.12 if pret else 1.75
	if e > 3.0: r.mv = 4.3; r.v += f * minf(4.3 * dt, e - veut); return r
	if e > veut + 0.08: r.mv = 2.4 if pret or e > 2.3 else 1.1; r.v += f * minf(r.mv * dt, e - veut)
	elif e < veut - 0.30: r.mv = 0.9; r.v -= f * 0.9 * dt
	if not pret:   # il tourne autour de toi et cherche l'ouverture
		q.tourne_t = q.get("tourne_t", 0.0) - dt; if q.tourne_t <= 0: q.tourne_t = randf_range(0.8, 2.2); q.tourne = [-1.0, 1.0, 1.0, -1.0, 0.0].pick_random()
		r.v += lat * float(q.get("tourne", 0.0)) * 0.8 * dt; if q.get("tourne", 0.0) != 0: r.mv = maxf(r.mv, 0.8)
	if not seul: q.cd = maxf(q.cd, 0.25)
	elif q.cd <= 0 and e < 1.5:
		q.geste = gestes.pick_random(); if q.geste == PIED and e < 1.0: q.geste = CROCHET
		q.main = 1 if q.geste == MATRAQUE else 1 - int(q.get("main", 0)); q.porte = false; q.frappe = _duree(q); var n: int = q.get("suite", 0); q.suite = n - 1 if n > 0 else [0, 0, 1, 1, 2].pick_random(); q.cd = q.frappe + (0.06 if q.suite > 0 else randf_range(0.7, 1.5) * vite)
	return r
## ce qu'il faut à Perso pour le montrer
static func pose(q: Dictionary, e: Dictionary) -> Dictionary: e.merge({"coup": phase(q), "geste": int(q.get("geste", 0)), "main": int(q.get("main", 0)), "choc": q.get("choc", 0.0), "ou": q.get("ou", 0), "sens": q.get("sens", 1.0), "pare": 1.0 if q.get("pare_t", 0.0) > 0 else 0.0, "sonne": clampf(q.get("etourdi", 0.0) * 2.0, 0, 1)}, true); return e

# ───── son coup arrive sur toi
static func toi(jv: JeuVille, q: Dictionary, x: float) -> void:
	var j: Pieton = jv.j; if j.terre > 0: return
	if j.esq > 0: jv.sons.jouer("sac", j.position, -8.0); j.elan = 1.0; return   # évité : ton prochain coup part plus fort
	var g := int(q.get("geste", 0)); var C: Array = G[g]; x *= C[3]
	if jv.parade():
		if j.pare_t < CONTRE and g != PIED: q.etourdi = 1.3; q.frappe = 0.0; q.choc = 0.6; j.elan = 1.0; jv.sons.jouer("coup", j.position, -6.0); jv.hud.secousse = maxf(jv.hud.secousse, 0.12); jv.dire("Contre !", "or"); return
		x *= 0.45 if g == PIED else 0.2; j.secoue += 6.0
	else: j.secoue += C[6]
	x = minf(x, 13.9); j.encaisse(C[5], 1.0 if int(q.get("main", 0)) == 0 else -1.0, 0.35 if jv.parade() else 1.0); jv.blesser(x)
	if j.secoue > 125.0 and jv.V.sante > 0: j.secoue = 0.0; j.terre = 1.7
