class_name Bureaux extends Node
## La visite d'une société : qui est là, qui te voit, les portes à badge.
## Le jour, on entre comme un client : tant qu'on ne touche à rien et qu'on ne va pas où il ne faut pas, ça passe. La nuit, un gardien fait sa ronde avec sa lampe.
const CALME := 0.07            # méfiance qui s'en va, par seconde
const PAS := 1.05              # le gardien, en ronde
const COURSE := 3.7
const PRISE := 1.3             # secondes à portée de main : il te tient
const EQUIPE := ["Business_Female_02", "Business_Male_06", "Business_Female_04", "Business_Male_07", "Business_Male_02", "Female_Adult_13"]
var jv: JeuVille
var gens: Array = []           # {n, p, yaw, role, an, hs, vu, alerte, oreille, ch}
var soupcon := 0.0
var regard := 0.0
var badge := false             # un badge pris sur place : il ouvre toutes les portes de l'étage
var rdv := 0.0                 # le temps pendant lequel on t'attend « au fond »
var ouvert := false            # entré aux heures d'ouverture
var prise := 0.0
var _long := 0.0
var _etapes: Array = []        # le tour du gardien : [longueur au départ, a, b, pause]
var _dit := 0.0

func _init(v: JeuVille) -> void: jv = v
func la(): return jv.piece as Locaux if jv.piece is Locaux else null
func nuit() -> bool: return not ouvert

func entrer(L) -> void:
	gens.clear(); soupcon = 0.0; regard = 0.0; badge = false; rdv = 0.0; prise = 0.0; L.preparer(); ouvert = Acces.ouvert(); var g := RandomNumberGenerator.new(); g.seed = hash("%s %d" % [jv.bat.get("id", 0), jv.V.jour])
	_etapes.clear(); _long = 0.0
	for i in L.ronde.size(): var a: Vector3 = L.ronde[i]; var z: Vector3 = L.ronde[(i + 1) % L.ronde.size()]; var d := a.distance_to(z); _etapes.append([_long, a, z, d]); _long += d + (3.0 if i % 2 == 0 else 0.0)
	if ouvert:
		var P := range(1, L.postes.size()); var K := []; while K.size() < 5: var x: int = P[g.randi() % P.size()]; P.erase(x); K.append(x)
		_quelquun(L, EQUIPE[0], L.postes[0][0], L.postes[0][1], "accueil", "assis")
		for i in 5: _quelquun(L, EQUIPE[1 + i], L.postes[K[i]][0], L.postes[K[i]][1], "employe", "assis")
		_quelquun(L, "Business_Male_03", L.ronde[2], 0.0, "ronde", "")
	else:
		var q := _quelquun(L, ["Security_Male_01", "Security_Female_01"][g.randi() % 2], L.ronde[4], 0.0, "gardien", "")
		_torche(q)
	for q in gens: if q.role in ["ronde", "gardien"]: var e := _etape(); q.p = e[0]; q.yaw = e[1]
	jv.hud.carte(L.S.n, "Ouvert, %d personnes au travail" % gens.size() if ouvert else "Un gardien fait sa ronde", L.S.d)
	if not jv.V.vu.has("bureaux"): jv.V.vu.bureaux = 1; jv.hud.conseil("Les portes à voyant rouge demandent un badge : prends celui du gardien dans son dos, fouille l’accueil, ou force la porte." if nuit() else "Le jour, personne ne dit rien à l’accueil. Mais si on te voit fouiller, ils appellent la police. Un costume aide beaucoup.", 11.0)
	var F: Dictionary = jv.coop._fiche_maison(int(jv.bat.get("id", 0))) if jv.coop.actif() else {}
	for i in F.get("portes", []): L.ouvrir(int(i), true)
	if F.get("hs", false): for q in gens: if q.role == "gardien": _coucher(q)
func _quelquun(L: Maison, m: String, p: Vector3, yaw: float, role: String, an: String) -> Dictionary:
	var n := Perso.new(m); n.equiper(null); L.add_child(n); n.position = p; var q := {"n": n, "p": p, "yaw": yaw, "cap": yaw, "role": role, "an": an, "hs": false, "vu": 0.0, "alerte": false, "oreille": 0.0, "ch": PackedVector2Array(), "tc": 0.0}; gens.append(q); return q
## la lampe du gardien
func _torche(q: Dictionary) -> void:
	var s := SpotLight3D.new(); s.light_color = Color(1.0, 0.95, 0.82); s.light_energy = 15.0; s.spot_range = 13.0; s.spot_angle = 24.0; s.spot_attenuation = 1.1; s.position = Vector3(-0.22, 1.12, 0.35); s.rotation = Vector3(-0.09, PI, 0); s.shadow_enabled = Reglages.v.q > 0; q.n.add_child(s); q.torche = s
	var h := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.022; y.bottom_radius = 0.03; y.height = 0.2; h.mesh = y; h.material_override = Piece.mat("", Color(0.06, 0.06, 0.07), 1, 0.4, 0.5); h.position = Vector3(-0.22, 1.08, 0.36); h.rotation.x = PI / 2; q.n.add_child(h); q.lampe = h; var v := MeshInstance3D.new(); var w := SphereMesh.new(); w.radius = 0.03; w.height = 0.02; v.mesh = w; v.material_override = Piece.lum(Color(1.0, 0.95, 0.8), 14.0); v.position = Vector3(0, 0.1, 0); h.add_child(v)
## où en est le tour, d'après l'heure : le même pour tous ceux qui sont dans l'immeuble
func _etape() -> Array:
	var s := fposmod((float(jv.V.jour) * 24.0 + float(jv.V.heure)) * JeuVille.JOUR / 24.0 * PAS, _long); var e: Array = _etapes[0]
	for z in _etapes: if s >= z[0]: e = z
	var k: float = minf(s - e[0], e[3]); var d: Vector3 = (e[2] - e[1]) / e[3]; return [e[1] + d * k, atan2(d.x, d.z), s - e[0] < e[3]]

# ───── qui te voit
func _regard(q: Dictionary) -> float:   # de 0 à 1
	if q.hs: return 0.0
	var m: Vector3 = jv.j.position - la().o; var d: Vector3 = m - q.p; d.y = 0; var e := d.length(); var loin := (12.0 if q.role == "gardien" else 9.0) * (0.72 if jv.j.bas else 1.0); if e > loin: return 0.0
	var c := Vector3(sin(q.yaw), 0, cos(q.yaw)).dot(d / maxf(e, 0.01)); if c < (0.45 if q.role != "gardien" else 0.62) and e > 1.0: return 0.0
	if not jv.vie._voit(jv.piece.o + q.p + Vector3.UP * (1.2 if q.an == "assis" else 1.62), jv.j.position + Vector3.UP * (0.75 if jv.j.bas else 1.35)): return 0.0
	return clampf(1.25 - e / loin, 0.15, 1.0)
func _interdit(p: Vector3) -> bool: return p.x > Locaux.XD and p.z < Locaux.ZR   # la direction et la salle fermée
func force_soupcon() -> float:   # ce que vaut un regard, par seconde
	var fait: bool = jv.act != null and jv.tenu > 0 and not jv.act.id in ["sortie", "rdv"]; var p: Vector3 = jv.j.position - jv.piece.o
	if nuit(): return 1.15 * Acces.couverture(true)
	if fait: return 0.9 * lerpf(Acces.couverture(false), 1.0, 0.5)
	if _interdit(p): return 0.42 * Acces.couverture(false)
	if jv.j.bas or jv.j.mv > 4.0: return 0.22
	return 0.0 if p.z > Locaux.ZR or rdv > 0 else 0.055 * Acces.couverture(false)
func _repere(q: Dictionary) -> void:
	soupcon = 1.0; q.alerte = true; jv.sons.jouer("sting"); var id := int(jv.bat.get("id", 0))
	if not jv.reveil: jv.reveiller("Le gardien t’a vu ! Il appelle la police" if q.role == "gardien" else "On t’a vu ! Quelqu’un appelle la police"); jv.coop._fiche_maison(id).reveil = true; jv.coop.dit("reveil", [id])
func alarme() -> void:   # tout l'étage est au courant
	soupcon = 1.0
	for q in gens: if not q.hs: q.alerte = true
func pas(dt: float) -> void:
	var L = la(); if L == null: return
	rdv = maxf(0.0, rdv - dt); _dit = maxf(0.0, _dit - dt); var r: float = 0.0; var qui := {}
	for q in gens:
		q.vu = _regard(q); if q.vu > r: r = q.vu; qui = q
		if q.role == "gardien" and not q.hs and not q.alerte: _ecouter(q, dt)
		if q.hs: q.n.vivre({"x": q.p.x, "y": 0.0, "z": q.p.z, "yaw": q.yaw, "an": "lie", "mv": 0.0}, dt, false); continue
		_vivre(q, L, dt); if not is_same(jv.piece, L) or jv.etat == "menu": return   # il vient de t'attraper
	var f := force_soupcon(); regard = lerpf(regard, r if f > 0 else 0.0, 1.0 - exp(-dt * 7.0))
	if jv.reveil: return
	if r > 0 and f > 0: soupcon += r * f * dt
	else: soupcon = maxf(0.0, soupcon - CALME * dt)
	if soupcon >= 1.0 and qui: _repere(qui)
	elif soupcon > 0.5 and _dit <= 0 and qui and qui.role != "gardien": _dit = 12.0; jv.dire("« Je peux vous aider ? »", "aide")
## le gardien entend : il s'arrête et tourne sa lampe vers le bruit
func _ecouter(q: Dictionary, dt: float) -> void:
	var e: float = (jv.j.position - la().o).distance_to(q.p); q.oreille = maxf(0.0, q.oreille - dt)
	if jv.bruit > 20.0 + e * 2.6 and q.oreille <= 0.6:
		if q.oreille <= 0 and not jv.V.vu.has("oreille"): jv.V.vu.oreille = 1; jv.hud.conseil("Le gardien a entendu quelque chose. Marche accroupi et reste loin de sa lampe.", 7.0)
		q.oreille = 3.2
	if q.oreille > 0: soupcon = minf(0.95, soupcon + dt * 0.05)
func _vivre(q: Dictionary, L, dt: float) -> void:
	var m: Vector3 = jv.j.position - L.o; var mv := 0.0; var an: String = q.an; var d: Vector3 = m - q.p; d.y = 0
	if q.alerte:
		if q.role == "gardien":
			q.tc -= dt
			if q.tc <= 0: q.tc = 0.35; q.ch = L.chemin(q.p, m)
			while q.ch.size() and Vector2(q.p.x, q.p.z).distance_to(q.ch[0]) < 0.3: q.ch.remove_at(0)
			var b: Vector3 = Vector3(q.ch[0].x, 0, q.ch[0].y) if q.ch.size() > 1 else m; var v: Vector3 = b - q.p; v.y = 0
			if d.length() > 0.85: mv = COURSE; q.p += v.limit_length(1.0).normalized() * minf(mv * dt, v.length()); q.yaw = lerp_angle(q.yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 9.0))
			else: q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 9.0)); an = "boxe"
			prise = prise + dt if d.length() < 1.25 and jv.j.terre <= 0 else maxf(0.0, prise - dt * 1.5)
			if prise >= PRISE: prise = 0.0; jv.sons.jouer("coup"); jv._arrete(maxi(2, jv.vie.etoiles)); return
		else: an = "phone" if q.vu > 0 or q.role == "accueil" else "panic"; if q.an == "assis": q.an = ""; q.p += Basis(Vector3.UP, q.yaw) * Vector3(0, 0, -0.15)
	elif q.role in ["gardien", "ronde"] and q.oreille <= 0:
		var e := _etape(); var v: Vector3 = e[0] - q.p; mv = minf(v.length() / maxf(dt, 0.001), 2.4); if mv > 0.1: q.p += v.limit_length(2.4 * dt)
		q.yaw = lerp_angle(q.yaw, e[1] if e[2] else e[1] + sin(Time.get_ticks_msec() * 0.0011) * 1.2, 1.0 - exp(-dt * 5.0)); mv = PAS if e[2] and mv < 1.7 else (mv if mv > 1.7 else 0.0)
	elif q.role == "gardien": q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 2.5)); an = ""
	elif soupcon > 0.35 and q.vu > 0: q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 4.0)) if q.an != "assis" else q.cap
	q.n.vivre({"x": q.p.x, "y": 0.0, "z": q.p.z, "yaw": q.yaw, "an": an, "mv": mv}, dt, false)

# ───── ce qu'on peut faire
func actions(p: Vector3, A: Array) -> void:   # p : dans l'étage
	var L = la()
	for i in L.portes.size():
		var d: Dictionary = L.portes[i]; var e: float = Vector2(d.p.x - p.x, d.p.z - p.z).length(); if d.ouverte or e > 1.6: continue
		if badge or int(jv.V.badges) > 0: A.append(JeuVille._a("porte%d" % i, "Passer le badge : %s" % d.n, e - 0.5, 0.5, _ouvrir.bind(i, true)))
		else: A.append(JeuVille._a("porte%d" % i, "Forcer la porte : %s (bruyant)" % d.n, e, 7.0 * Progression.duree_serrure(), _ouvrir.bind(i, false)))
	for q in gens:
		var d: Vector3 = p - q.p; d.y = 0; var e := d.length()
		if q.role == "accueil" and not q.alerte and e < 2.4 and rdv <= 0 and not q.has("dit"): A.append(JeuVille._a("rdv", "« J’ai rendez-vous »", e, 0.8, _rendez_vous.bind(q)))
		if q.role != "gardien" or e > 1.7: continue
		if q.hs:
			if not badge: A.append(JeuVille._a("badge_g", "Prendre son badge", e - 0.8, 0.6, _badge))
		elif q.alerte: A.append(JeuVille._a("sonner", "Assommer le gardien", e - 1.0, 0.8, _assommer.bind(q)))
		elif Vector3(sin(q.yaw), 0, cos(q.yaw)).dot(d / maxf(e, 0.01)) < 0.25:
			if jv.j.bas and not badge: A.append(JeuVille._a("badge_g", "Lui prendre son badge", e - 1.0, 1.0, _badge))
			else: A.append(JeuVille._a("sonner", "Assommer le gardien", e - 1.0, 0.5, _assommer.bind(q)))
func _ouvrir(i: int, avec: bool) -> void:
	var L = la(); L.ouvrir(i); var id := int(jv.bat.get("id", 0))
	if avec and not badge: jv.V.badges = int(jv.V.badges) - 1; badge = true; jv.dire("Badge accepté", "or")
	if avec: jv.sons.jouer("ok")
	else: jv.sons.jouer("verre"); jv.bruit += 30.0 * Progression.bruit(); Progression.gain("serrure")
	if jv.coop.actif(): jv.coop._fiche_maison(id).get_or_add("portes", []).append(i); jv.coop.dit("bureau", [id, "porte", i])
func _badge() -> void: badge = true; jv.sons.jouer("zip"); jv.dire("Un badge. Il ouvre toutes les portes de l’étage", "or")
func _coucher(q: Dictionary) -> void: q.hs = true; q.alerte = false; if q.get("torche"): q.torche.visible = false; q.lampe.visible = false
func _assommer(q: Dictionary) -> void:
	_coucher(q); prise = 0.0; jv.j.boxer(1); jv.sons.jouer("coup"); jv.sons.jouer("aie"); var id := int(jv.bat.get("id", 0)); Empire.stat("coups", 1)
	if jv.reveil and jv.alerte > 0: _taire(); jv.dire("Il n’a pas eu le temps de finir son appel", "or"); jv.coop.dit("bureau", [id, "silence", 0])
	else: jv.dire("Assommé", "or")
	if jv.coop.actif(): jv.coop._fiche_maison(id).hs = true; jv.coop.dit("bureau", [id, "hs", 0])
func _taire() -> void: jv.reveil = false; jv.alerte = -1.0 if not jv.piece.alarme else maxf(jv.alerte, 20.0); soupcon = 0.0; jv.coop._fiche_maison(int(jv.bat.get("id", 0))).reveil = false
func _rendez_vous(q: Dictionary) -> void:
	q.dit = true; var c := Acces.couverture(false)
	if c < 0.7 or randf() < 0.45: rdv = 100.0 if c < 0.7 else 45.0; jv.dire("« Bien sûr, on vous attend au fond. »", "or"); jv.sons.jouer("ok")
	else: soupcon = maxf(soupcon, 0.3); jv.dire("« Je ne trouve pas votre nom… Asseyez-vous. »", "bad")
## ce qu'un ami vient de faire dans le même étage
func recu(quoi: String, i: int) -> void:
	var L = la(); if L == null: return
	match quoi:
		"porte": if i >= 0 and i < L.portes.size(): L.ouvrir(i)
		"hs": for q in gens: if q.role == "gardien": _coucher(q)
		"silence": if jv.reveil: _taire()
