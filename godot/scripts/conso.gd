class_name Conso extends Node
## Consommer ce qu'on a sur soi : ça coûte de la santé et ça change quelque chose pendant un moment. Trop d'un coup : malaise. Tous les nombres sont en tête.
## Les effets sont gardés d'un lieu à l'autre (statiques) : ce qu'on prend en ville agit encore pendant le braquage.
const P := {   # nom, geste, durée du geste, santé perdue, durée de l'effet (s), charge sur le corps, effet dit simplement
	"herbe": ["Fumer un joint", "fume", 6.0, 5.0, 170.0, 0.6, "Concentré : tu vises bien mieux, les petits jeux ralentissent. Tu cours un peu moins vite."],
	"cocaine": ["Une trace", "sniffe", 3.6, 14.0, 80.0, 1.3, "Tu cours plus vite, plus longtemps, tu frappes et tu agis plus vite. Après, tu redescends."],
	"ecstasy": ["Avaler un cachet", "avale", 2.3, 10.0, 130.0, 1.1, "Tout devient rosé. Les coups font moins mal et les gens t’aiment bien."],
	"champi": ["Manger des champignons", "avale", 2.3, 6.0, 150.0, 0.8, "Les couleurs tournent, les murs respirent. Tu encaisses un peu mieux, mais tu vises mal. Toi seul le vois."],
	"tabac": ["Fumer une cigarette", "fume", 6.0, 2.0, 60.0, 0.1, "Un peu plus calme : tu vises un peu mieux."],
	"alcool": ["Boire", "boit", 3.4, 2.0, 0.0, 0.35, "Tes coups font plus mal, mais tu marches moins droit."]}
const OBJETS := {"cartouche": "tabac", "cartouche_b": "tabac", "cigares": "tabac", "bouteille": "alcool", "champagne": "alcool", "whisky": "alcool", "grand_cru": "alcool", "medicament": "soin"}
const MAIN := {"cocaine": ["traces", "Le miroir", 4.0], "herbe": ["joint", "Rouler", 1.0]}      # ce qu'on prépare soi-même en gros plan : [geste (manips.gd), titre, doses au plus]
const MONTEE := 14.0           # les champignons montent en autant de secondes, et redescendent de même
const DESCENTE := 45.0         # après la cocaïne
const MALAISE := 3.0           # au-delà de cette charge
const OUBLI := 110.0           # secondes pour que le corps oublie une unité
static var E := {}             # effet -> secondes qui restent
static var charge := 0.0
static var mal := 0.0          # le malaise, en secondes
var jv: JeuVille
var filtre := Filtre.new()
var en := {}                   # le geste en cours : {k, t, d}
var _bouffee := 0.0

func _init(v: JeuVille) -> void: jv = v; add_child(filtre)

# ───── ce que ça change, demandé par le reste du jeu
static func a(k: String) -> bool: return E.get(k, 0.0) > 0.0
static func vitesse() -> float: return (1.2 if a("cocaine") else 1.0) * (0.95 if a("herbe") else 1.0) * (0.9 if a("descente") else 1.0) * (0.7 if mal > 0 else 1.0)
static func souffle() -> float: return (2.2 if a("cocaine") else 1.0) * (0.85 if a("herbe") else 1.0) * (0.7 if a("descente") else 1.0)
static func calme() -> float: return (0.6 if a("herbe") else 1.0) * (0.88 if a("tabac") else 1.0) * (1.15 if a("descente") else 1.0) * (1.0 + 0.45 * vision())      # dispersion des tirs : plus petit = plus précis
static func vif() -> float: return 1.25 if a("cocaine") else (0.9 if a("descente") else 1.0)       # gestes, rechargement
static func force() -> float: return 1.15 if a("cocaine") else 1.0
static func dur() -> float: return 0.72 if a("ecstasy") else (0.88 if a("champi") else 1.0)                                    # coups et balles reçus
static var _vis := 0.0
static func vision() -> float: return _vis      # la force des visions, de 0 à 1 : elle monte et redescend doucement
static func jeux() -> float: return 0.72 if a("herbe") else 1.0                                     # vitesse des aiguilles
static func temps(dt: float) -> void:
	for k in E.keys():
		E[k] -= dt; if E[k] > 0: continue
		E.erase(k); if k == "cocaine": E.descente = DESCENTE
	_vis = move_toward(_vis, clampf(E.get("champi", 0.0) / MONTEE, 0.0, 1.0), dt / MONTEE); charge = maxf(0.0, charge - dt / OUBLI); mal = maxf(0.0, mal - dt)
static func oublier() -> void: E = {}; charge = 0.0; mal = 0.0; _vis = 0.0

# ───── ce que j'ai sur moi : [clé, produit, nom, combien, d'où ça vient]
func poche() -> Array:
	var V := jv.V; var L := []
	for q in [[V.sac, ""], [V.drogue if chez_moi() else {}, " (chez toi)"]]: for d in Empire.DROGUES: if q[0].has(d) and q[0][d].g >= 1.0: L.append([d, d, Empire.DROGUES[d].n + q[1], "%d %s, %s" % [int(q[0][d].g), Empire.DROGUES[d].u, Empire.qualite(q[0][d].pur)], q[0]])
	for q in [[V.get("butin", {}), ""], [Campagne.C.stock if chez_moi() else {}, " (chez toi)"]]: for k in OBJETS: if int(q[0].get(k, 0)) > 0: L.append([k, OBJETS[k], Campagne.OBJ[k].n + q[1], "× %d" % int(q[0][k]), q[0]])
	return L
func chez_moi() -> bool: return jv.piece is Logis and not jv.V.prison
func libre() -> bool: return en.is_empty() and jv.etat in ["pied", "menu"] and jv.auto == null and jv.passe < 0 and jv.j.terre <= 0 and jv.j.an == "" and not jv.j.cloue and not jv.a_terre and jv.sorties.mode == "" and not Tactile.ouvert(jv)
func prendre(q: Array) -> bool:
	if not libre(): jv.dire("Pas maintenant", "aide"); return false
	var D: Dictionary = q[4]; var pur := 0.5; if MAIN.has(q[1]) and q[1] in Empire.DROGUES: return _de_sa_poche(q)
	if q[1] in Empire.DROGUES: pur = D[q[0]].pur; Empire.retirer(D, q[0], 1.0)
	else: D[q[0]] = int(D[q[0]]) - 1; if D[q[0]] <= 0: D.erase(q[0])
	if q[1] == "soin": jv.V.sante = minf(100.0, jv.V.sante + 30.0); jv.armes.ranger(); jv.j.fait("bande"); jv.dire("Un médicament : + 30 santé", "or"); jv.garder(); return true
	jv.armes.ranger(); jv.j.an = P[q[1]][1]; en = {"k": q[1], "t": 0.0, "d": P[q[1]][2], "pur": pur, "n": q[0]}; return true
## la drogue de son sac : on sort de quoi faire, on prépare, on prend ; ce qui n'a pas servi retourne au sac
func _de_sa_poche(q: Array) -> bool:
	var D: Dictionary = q[4]; var k: String = q[0]; var pur: float = D[k].pur; var mx := minf(MAIN[q[1]][2], floorf(D[k].g)); if mx < 1.0: return false
	if jv.etat == "menu": jv.fermer()
	Empire.retirer(D, k, mx); return preparer(mains(), q[1], mx, func(dose: float, soin: float, reste: float):
		if reste > 0.01: Empire.melanger(D, k, reste, pur)
		jouer(q[1], k, pur, dose, soin))
func mains() -> Dictionary: return {"n": jv, "sons": jv.sons, "dire": jv.dire, "robot": jv.robot, "debut": func(_d): jv.armes.ranger(); jv.j.bouge = Vector2.ZERO; jv.j.cloue = true, "fin": func(): jv.j.cloue = false}
func jouer(k: String, n: String, pur: float, dose := 1.0, soin := 0.7) -> void:
	if dose <= 0.0: return
	jv.armes.ranger(); jv.j.an = P[k][1]; en = {"k": k, "t": 0.0, "d": P[k][2], "pur": pur, "n": n, "dose": dose, "soin": soin}
## le gros plan avant de prendre. f(doses prises, soin de 0 à 1, doses qui restent) est toujours appelé une seule fois, même si on range tout ou si la police arrive
static func preparer(M: Dictionary, k: String, mx: float, f: Callable) -> bool:
	if not MAIN.has(k): f.call(1.0, 0.7, 0.0); return true
	if Tactile.ouvert(M.n): return false
	var X := {"max": mx}; var fait := [false]; if M.has("debut"): M.debut.call(k)
	var t := Tactile.ouvrir(M.n, MAIN[k][1], [[MAIN[k][0], X]], M.get("sons"), func(q: float): fait[0] = true; var pris: float = X.get("pris", 1.0); f.call(minf(pris, mx) if pris > 0.05 else 0.0, q, clampf(X.get("reste", 0.0), 0.0, mx)), M.get("robot", false))
	t.clos.connect(func():
		if not fait[0]: f.call(0.0, 0.0, mx)
		if M.has("fin"): M.fin.call(), CONNECT_ONE_SHOT); return true
## ce qui est posé sur la table, à prendre d'un geste (plateau.gd)
func sur_table(L: Array) -> void:
	if jv.piece == null or jv.detenu or not libre(): return
	for n: Plateau in jv.get_tree().get_nodes_in_group("plateau"):
		if not jv.piece.is_ancestor_of(n) or n.reste() == 0: continue
		var d: Vector3 = n.global_position - jv.j.position; var e := Vector2(d.x, d.z).length(); if e < 1.45 and absf(d.y - 0.6) < 0.9: L.append(JeuVille._a("prise", Plateau.MOTS[n.k], e * 0.8, 0.2, servir.bind(n)))
func servir(n: Plateau) -> void:
	if not libre(): return
	preparer(mains(), n.k, 2.0, func(dose: float, soin: float, _r: float):
		if dose > 0.0 and is_instance_valid(n): n.prendre(); jouer(n.k, n.k, 0.75, dose, soin))
## au QG : l'effet tout de suite, sans la ville autour. Rend ce qu'il faut dire
static func sur_place(k: String, dose := 1.0, soin := 0.7) -> String:
	var X: Array = P[k]; var V := Empire.V(); V.sante = maxf(1.0, float(V.get("sante", 100.0)) - X[3] * dose); charge += X[5] * 1.2 * pow(dose, 0.7); E[k] = minf(X[4] * 1.6, E.get(k, 0.0) + X[4] * 1.1 * _duree(k, dose, soin)); if k == "cocaine": E.erase("descente")
	Empire.stat("consomme", 1); if charge >= MALAISE: mal = 14.0; charge = 1.6; E.erase("cocaine"); V.sante = maxf(1.0, V.sante - 25.0); return "Trop d’un coup : malaise"
	return {"herbe": "Tu respires. Tout ralentit un peu", "cocaine": "Le cœur s’emballe : tu te sens très rapide", "ecstasy": "Le monde devient rosé", "champi": "Ça va monter doucement…"}[k] + "  (- %d santé)" % int(X[3] * dose)
## bien roulé, un joint dure plus longtemps ; une grosse trace aussi, mais pas en proportion
static func _duree(k: String, dose: float, soin: float) -> float: return (0.6 + 0.55 * soin if k == "herbe" else 1.0) * (0.45 + 0.55 * dose if dose < 1.0 else 1.0 + 0.35 * (dose - 1.0))
func _effet() -> void:
	var k: String = en.k; var X: Array = P[k]; var pur: float = en.pur; var dose: float = en.get("dose", 1.0); jv.V.sante = maxf(1.0, jv.V.sante - X[3] * dose); charge += X[5] * pow(dose, 0.7) * (0.6 + 0.8 * pur if k in Empire.DROGUES else 1.0)
	if k == "alcool": jv.sorties.ivre = minf(4.0, jv.sorties.ivre + 1.0)
	else: E[k] = minf(X[4] * 1.6, E.get(k, 0.0) + X[4] * (0.65 + 0.6 * pur if k in Empire.DROGUES else 1.0) * _duree(k, dose, en.get("soin", 0.7))); if k == "cocaine": E.erase("descente")
	Empire.stat("consomme", 1); jv.dire({"herbe": "Tu respires. Tout ralentit un peu", "cocaine": "Le cœur s’emballe : tu te sens très rapide", "ecstasy": "Le monde devient rosé", "champi": "Ça va monter doucement…", "tabac": "Ça calme les nerfs", "alcool": "Ça réchauffe"}[k] + ("  (- %d santé)" % int(X[3] * dose)), "or")
	if charge >= MALAISE: mal = 14.0; charge = 1.6; E.erase("cocaine"); jv.dire("Trop d’un coup : malaise", "bad"); jv.j.terre = 5.0; jv.hud.secousse = 0.8; jv.V.sante = maxf(1.0, jv.V.sante - 25.0)
	elif charge > MALAISE * 0.7: jv.dire("Ton corps dit stop. Encore un et tu tombes", "bad")
	jv.garder()
func pas(dt: float) -> void:
	temps(dt); var j: Pieton = jv.j; j.stim = vitesse(); j.air = souffle(); filtre.montrer(dt)
	var f: float = Reglages.v.fov - 6.0 + 9.0 * filtre.v.vif + j.zoom; if absf(j.cam.fov - f) > 0.05: j.cam.fov = lerpf(j.cam.fov, f, 1 - exp(-dt * (9 if j.zoom != 0.0 else 3)))
	if en.is_empty(): return
	if j.terre > 0 or jv.auto or j.an != P[en.k][1]:
		if j.an == P[en.k][1]: j.an = ""
		en = {}; return
	en.t += dt; _bouffee -= dt
	if j.an == "fume" and _bouffee <= 0 and Gestes.souffle("fume", en.t): _bouffee = 0.07; fumer(j.position + Vector3(0, 1.58, 0) + Vector3(sin(j.cap), 0, cos(j.cap)) * 0.17, Vector3(sin(j.cap), 0, cos(j.cap)))
	if en.t >= en.d: j.an = ""; _effet(); en = {}
func fumer(p: Vector3, d: Vector3) -> void: jv.armes.fumee.add(p, d * 0.45 + Vector3(randf_range(-0.08, 0.08), 0.22, randf_range(-0.08, 0.08)), 1.7, 0.05, Color(0.86, 0.87, 0.88, 0.30), -0.10, 0.42)

## la couleur de l'écran
class Filtre extends CanvasLayer:
	var r := ColorRect.new(); var v := {"rose": 0.0, "doux": 0.0, "vif": 0.0, "mal": 0.0, "trip": 0.0}; var t := 0.0
	func _init() -> void:
		layer = 0; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.visible = false; r.set_anchors_preset(Control.PRESET_FULL_RECT); var m := ShaderMaterial.new(); m.shader = load("res://shaders/effets.gdshader"); r.material = m; add_child(r)
	func montrer(dt: float) -> void:
		t += dt; var but := {"rose": clampf(Conso.E.get("ecstasy", 0.0) / 12.0, 0, 1) * 0.62, "doux": clampf(Conso.E.get("herbe", 0.0) / 12.0, 0, 1) * 0.75, "vif": clampf(Conso.E.get("cocaine", 0.0) / 6.0, 0, 1), "mal": clampf(Conso.mal / 5.0, 0, 1), "trip": Conso.vision() * (0.5 if Reglages.v.get("visions_douces", false) else 1.0)}; var s := 0.0
		for k in v: v[k] = move_toward(v[k], but[k], dt * 0.7); s += v[k]
		r.visible = s > 0.01; if not r.visible: return
		for k in v: r.material.set_shader_parameter(k, v[k])
		r.material.set_shader_parameter("t", t)
