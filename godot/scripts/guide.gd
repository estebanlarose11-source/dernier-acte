class_name Guide extends RefCounted
## Le GPS : les étapes choisies sur la carte, le trajet par les rues, et le prochain virage.
var jv: JeuVille
var suite: Array = []                 # les étapes d'après : [position, nom]
var nom := ""                         # où l'on va
var voie := PackedVector2Array()
var reste := 0.0                      # mètres
var virage := {}                      # {d, s: -1 gauche, 0 tout droit, 1 droite, rue}
var _t := 0.0
var _mien = null
func _init(v: JeuVille) -> void: jv = v
func aller(p: Vector3, n := "") -> void: suite = []; _poser(p, n)
func _poser(p: Vector3, n: String) -> void: jv.gps = p; _mien = p; nom = n; calculer()
func ajouter(p: Vector3, n := "") -> void:
	if jv.gps == null: aller(p, n)
	else: suite.append([p, n]); calculer()
func etapes() -> Array: return ([] if jv.gps == null else [[jv.gps, nom if nom else "Repère"]]) + suite
func effacer() -> void: suite = []; jv.gps = null; nom = ""; voie = PackedVector2Array(); virage = {}; reste = 0.0
func oter(i: int) -> void:
	if i > 0: suite.remove_at(i - 1)
	elif suite.is_empty(): effacer()
	else: var q: Array = suite.pop_front(); _poser(q[0], q[1])
func pas(dt: float) -> void:
	if jv.gps == null: if voie.size(): effacer()
	if jv.gps == null: return
	if jv.gps != _mien: _mien = jv.gps; suite = []; nom = ""; _t = 0.0   # un repère venu d’ailleurs que de la carte
	if jv.piece != null: return
	var d := jv.ici(); if Vector2(d.x - jv.gps.x, d.z - jv.gps.z).length() < (16.0 if jv.auto else 9.0): 
		if not jv.livreur.tient(): _arrive()
		else: reste = Vector2(d.x - jv.gps.x, d.z - jv.gps.z).length(); virage = {}; voie = PackedVector2Array([Vector2(d.x, d.z), Vector2(jv.gps.x, jv.gps.z)])      # une livraison : on reste là tant qu'elle n'est pas donnée
		return
	_t -= dt; if _t <= 0: _t = 0.5; calculer()
func _arrive() -> void:
	jv.sons.jouer("ok"); var n := nom
	if suite.is_empty(): effacer(); jv.dire("Tu es arrivé" + (" : " + n if n else ""), "or"); return
	var q: Array = suite.pop_front(); _poser(q[0], q[1]); jv.dire("Étape suivante : " + (nom if nom else "ton repère"), "or")
func calculer() -> void:
	virage = {}; if jv.gps == null: voie = PackedVector2Array(); return
	voie = PlanRues.trajet(jv.ici(), jv.gps); reste = PlanRues.longueur(voie); var s := 0.0
	for i in range(1, voie.size() - 1):
		var a := voie[i] - voie[i - 1]; var b := voie[i + 1] - voie[i]; s += a.length(); if a.length() < 0.5 or b.length() < 0.5 or i == 1 and a.length() < 12.0: continue
		var t := a.angle_to(b); if absf(t) > 0.6: var m := voie[i] + b * minf(1.0, 30.0 / b.length()); virage = {"d": s, "s": 1 if t > 0 else -1, "rue": PlanRues.rue(Vector3(m.x, 0, m.y))}; return
func apres() -> PackedVector2Array:   # le trajet des étapes suivantes, pour la grande carte
	var r := PackedVector2Array(); var p = jv.gps
	for q in suite: r.append_array(PlanRues.trajet(p, q[0])); p = q[0]
	return r
func duree() -> String: var s := reste / (13.0 if jv.auto else 5.0); return "%d s" % (ceili(s / 10.0) * 10) if s < 60 else "%d min" % roundi(s / 60.0)
static func dist(x: float) -> String: return "%d m" % (roundi(x / 10.0) * 10) if x < 1000 else ("%.1f km" % (x / 1000.0)).replace(".", ",")
