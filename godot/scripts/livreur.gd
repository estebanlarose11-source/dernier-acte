class_name Livreur extends Node
## La livraison dans la rue : les arrêts choisis dans l'ordre du trajet, le GPS qui mène de l'un à l'autre, celui qui attend devant sa porte, et la police. Les règles sont dans tournee.gd.
## La tournée appartient à celui qui livre : à plusieurs, chacun peut avoir la sienne, et les stocks restent communs.
const LOIN := 90.0             # on voit le client à partir de là
const GENS := ["Male_Adult_08", "Female_Adult_08", "Male_Adult_13", "Female_Adult_11", "Male_Adult_17", "Female_Adult_02"]
const GROS := ["Business_Male_03", "Security_Male_01", "Male_Adult_20"]
static var demain := {}        # préparée au QG : elle part dès qu'on est dehors
var jv: JeuVille
var la: Perso = null
var _de := -1
var _t := 0.0
var _vu := false
func _init(v: JeuVille) -> void: jv = v; name = "Livreur"
func oublier() -> void:
	if is_instance_valid(la): la.queue_free()
	la = null; _de = -1; if jv.guide.nom.begins_with("Livraison"): jv.guide.effacer()
## le GPS attend qu'on ait donné la marchandise avant de passer à la suite
func tient() -> bool: return Tournee.en_cours() and jv.guide.nom.begins_with("Livraison")
static func titre() -> String: var r := Tournee.R(); return "Livraison %d / %d" % [int(r.i) + 1, r.A.size()] if r else ""

# ───── partir
func partir(de: String, L: Dictionary, m: String, voiture: bool) -> bool:
	var n := Tournee.arrets(L, m); var A := _arrets(m, n, 700.0 if voiture else 260.0)
	if A.is_empty() or not Tournee.preparer(de, L, m, A, voiture): jv.dire("Impossible de préparer cette livraison", "bad"); return false
	jv.sons.jouer("sac"); jv.hud.carte("Livraison", "%d arrêt%s" % [A.size(), "s" if A.size() > 1 else ""], "%d doses chargées. Suis le GPS, évite la police" % int(Empire.total(Tournee.R().C))); _guider(); return true
## des adresses proches les unes des autres, prises de proche en proche : un trajet, pas un zigzag
func _arrets(m: String, n: int, portee: float) -> Array:
	var i: Vector3 = jv.bat.porte if jv.piece and jv.bat.has("porte") else jv.ici(); var C := []
	if m == "points":
		for k in Empire.POINTS: if jv.V.points[k].equipe > 0: C.append({"p": jv.point(k), "n": Empire.POINTS[k].n, "k": k})
	else:
		for o in jv.ville.bats:
			if o.get("lieu", "") != "" or not o.genre in (["entrepot"] if m == "gros" else ["appart", "maison", "villa"]): continue
			var e: float = o.porte.distance_to(i); if e > 45.0 and e < portee * (2.4 if m == "gros" else 1.0): C.append({"p": o.porte + o.dir * 1.5, "n": ("Un entrepôt, " if m == "gros" else "") + PlanRues.rue(o.porte), "k": ""})
		C.shuffle(); C = C.slice(0, maxi(n * 4, 12))
	var R := []; var p := i
	while R.size() < n and C:
		C.sort_custom(func(a, b): return a.p.distance_squared_to(p) < b.p.distance_squared_to(p)); var q: Dictionary = C.pop_front()
		if m != "points" and R.any(func(z): return z.p.distance_to(q.p) < 30.0): continue
		R.append(q); p = q.p
	return R
func _guider() -> void:
	var r := Tournee.R(); if r.is_empty(): return
	jv.guide.aller(Tournee.lieu(r.A[int(r.i)]), "%s : %s" % [titre(), r.A[int(r.i)].n]); for k in range(int(r.i) + 1, r.A.size()): jv.guide.ajouter(Tournee.lieu(r.A[k]), "Livraison %d / %d" % [k + 1, r.A.size()])

# ───── chaque image
func pas(dt: float) -> void:
	_t -= dt; if _t > 0 or jv.etat == "noir": return
	_t = 0.4
	if demain and jv.detenu == null and jv.etat in ["pied", "auto"]: var q := demain; demain = {}; partir(q.de, q.L, q.m, q.v); return
	var r := Tournee.R(); if r.is_empty(): if la or _de >= 0 or jv.guide.nom.begins_with("Livraison"): oublier()
	if r.is_empty(): return
	if jv.detenu: Tournee.annuler(true); oublier(); return
	if jv.vie.etoiles > 0 and not r.vu: r.vu = true; jv.dire("La police t’a remarqué : plus de prime pour cette livraison", "bad")
	if jv.gps == null and jv.piece == null: _guider()
	var a := Tournee.arret(); if a.is_empty(): return
	var p := Tournee.lieu(a); var e: float = p.distance_to(jv.ici()); var veut: bool = r.m != "points" and jv.piece == null and e < LOIN and jv.vie.etoiles == 0
	if la and (_de != int(r.i) or not veut): la.queue_free(); la = null
	if veut and la == null: _de = int(r.i); var L: Array = GROS if r.m == "gros" else GENS; la = jv._figurant(L[hash(a.n) % L.size()], p, 0.0, "idle_look_around_01")
	if la: var d: Vector3 = jv.ici() - p; if e < 14.0: la.rotation.y = lerp_angle(la.rotation.y, atan2(d.x, d.z), 0.5)
func actions(p: Vector3, L: Array, r := 3.2) -> void:
	var a := Tournee.arret(); if a.is_empty() or jv.piece: return
	var e := Tournee.lieu(a).distance_to(p); if e > (r if a.k == "" else r + 1.6): return
	if jv.vie.etoiles > 0: L.append(JeuVille._a("livrer", "Pas maintenant : sème d’abord la police", e * 0.3, 0.3, func(): jv.sons.jouer("non"))); return
	L.append(JeuVille._a("livrer", "Donner : %s" % ", ".join(a.L.keys().map(func(d): return "%d %s" % [int(a.L[d]), Empire.DROGUES[d].n.to_lower()])), e * 0.3, 1.1, livrer))
func livrer() -> void:
	var a := Tournee.arret(); if a.is_empty(): return
	var p := Tournee.lieu(a); if jv.vie.patrouille(jv.ici(), 45.0): jv.vie.chercher(1); jv.dire("Une patrouille a tout vu !", "bad"); return
	var x := Tournee.livrer(); jv.sons.jouer("billets" if x.x > 0 else "sac"); if jv.auto == null and jv.etat == "pied": jv.geste("donne")
	if jv.vie.temoin(p, 14.0): Empire.chauffer(Ville.quartier(p.x, p.z), 1.6)
	if is_instance_valid(la): var q := la; la = null; _de = -1; jv.get_tree().create_timer(5.0, false).timeout.connect(func(): if is_instance_valid(q): q.queue_free())
	if x.fin:
		jv.guide.effacer(); jv.hud.carte("Livraison finie", ("Prime : %s" % Campagne.eur(x.prime)) if x.prime > 0 else "", "Personne ne t’a remarqué" if x.prime > 0 else "La police t’a remarqué : pas de prime"); jv.sons.jouer("sting")
	else: _guider(); jv.dire("%s. Au suivant : %s" % ["+ %s" % Campagne.eur(x.x) if x.x > 0 else "%d doses au point de vente" % int(x.n), Tournee.arret().n], "or")
	jv.garder()
