class_name Causeur extends Node
## La rue parle : les passants au téléphone, ceux qui discutent à deux, les gens qui ont peur, les policiers qui te poursuivent. Une seule voix à la fois.
var jv: JeuVille
var _t := 3.0
var _fl := 1.5
var _suite: Array = []          # [dans combien de temps, qui, phrase] : la réponse de l'autre
var _etoiles := 0
func _init(j: JeuVille) -> void: jv = j; name = "Causeur"
static func femme(q: Dictionary) -> bool: return "Female" in str(q.n.modele)
static func graine(q: Dictionary) -> int: return int(q.n.get_meta("mine", 0)) if q.n.has_meta("mine") else absi(hash(q.get("id", 0)))
## quelqu'un dit quelque chose : les mots au-dessus de sa tête, et sa voix
func dire(q: Dictionary, x: String, qui := "") -> float:
	if not is_instance_valid(q.n) or not q.n.visible: return 0.0
	jv.bagarre.bulle(q, "« %s »" % x, qui); return q.get("bulle", 0.0)
func pas(dt: float) -> void:
	for q in jv.vie.agents: if q.has("bulle"): q.bulle -= dt; if q.bulle <= 0: q.erase("bulle"); var l = q.n.get_node_or_null("bulle"); if l: l.visible = false
	if _suite: _suite[0] -= dt; if _suite[0] <= 0: var s := _suite; _suite = []; if is_instance_valid(s[1].n) and s[1].has("pose"): dire(s[1], s[2])
	if jv.piece or jv.detenu or jv.etat == "menu": return
	if jv.vie.etoiles > 0: _police(dt)
	elif _etoiles == 0: _rue(dt)
	_etoiles = jv.vie.etoiles
func _rue(dt: float) -> void:
	_t -= dt; if _t > 0 or _suite or jv.auto and jv.auto.vit.length() > 4.0: return
	_t = randf_range(5.0, 11.0); var L := jv.vie.gens.filter(func(q): return q.has("pose") and q.n.visible and q.terre <= 0 and q.fuit <= 0 and not q.has("clan") and jv.vie.dist(q.n.position) < 13.0); if L.is_empty(): return
	var q: Dictionary = L.pick_random()
	if q.pose == "phone": dire(q, Paroles.RUE.seul.pick_random()); return
	var D := L.filter(func(z): return z.pose in ["talk", "ecoute"] and not is_same(z, q) and z.n.position.distance_to(q.n.position) < 1.8); if D.is_empty() or not q.pose in ["talk", "ecoute"]: return
	var P: Array = Paroles.RUE.duo.pick_random(); _suite = [dire(q, P[0]) + 0.25, D[0], P[1]]
func _police(dt: float) -> void:
	_fl -= dt; if _fl > 0 or not jv.vie.vus: return
	_fl = randf_range(4.5, 9.0); var A := jv.vie.agents.filter(func(q): return q.get("tombe", 0.0) <= 0 and jv.vie.dist(q.n.position) < 32.0)
	if jv.auto and jv.auto.vit.length() > 3.0:
		var F := jv.vie.flics.filter(func(f): return jv.vie.dist(f.a.position) < 40.0 and f.get("hs", 0) < 2); if F: jv.sons.parler(Paroles.POLICE.auto.pick_random(), "haut", F[0].a.position + Vector3.UP * 1.5)
	elif A: var q: Dictionary = A.pick_random(); dire(q, Paroles.POLICE["feu" if jv.vie.arme else "cours"].pick_random(), "agente" if femme(q) else "agent")
## les gens autour de p voient une arme, entendent un tir, se font frôler, se font voler leur voiture
func crier(k: String, p: Vector3, r := 16.0) -> void:
	var L := jv.vie.gens.filter(func(q): return q.n.visible and q.terre <= 0 and not q.has("clan") and not q.has("ronde") and q.n.position.distance_to(p) < r); if L: dire(L.pick_random(), Paroles.RUE[k].pick_random())
