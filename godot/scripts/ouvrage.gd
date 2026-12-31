class_name Ouvrage extends Node
## Travailler la marchandise : entrer à l'usine, se servir de la petite installation du studio, parler aux employés, entrer au hangar et au siège.
## Les règles sont dans Usine, les décors dans Fabrique et Halle, les gestes à la main dans Atelier (gros plan : Tactile).
var jv: JeuVille
var en = null              # le travail en cours : {w, d}
var _vu := []
var _t := 0.0
func _init(v: JeuVille) -> void: jv = v; name = "Ouvrage"
func fab() -> Fabrique: return jv.piece as Fabrique
func porte(e: float) -> Dictionary:
	if not Usine.a_moi(): return JeuVille._a("usine", "Atelier à vendre : %s" % Campagne.eur(Usine.PRIX), e, 0.35, func(): jv.ouvrir("usine_vente"))
	return JeuVille._a("usine", "Entrer à l’usine", e, 0.4, entrer)
func entrer() -> void:
	var n: int = jv.vie.etoiles; if n and jv.vie.vus: jv.dire("La police te voit : disparais d’abord de sa vue", "bad"); return
	if n: jv.vie.calmer(); Usine.U("usine").odeur = minf(100.0, Usine.U("usine").odeur + 8.0 * n)
	jv.noir(func(): _dedans(); jv.hud.carte("L’usine", "%d employé%s" % [Usine.gens().size(), "s" if Usine.gens().size() > 1 else ""], "La police a perdu ta trace" if n else quartier()))
static func quartier() -> String: var x: float = Usine.U("usine").odeur; return "Personne ne se doute de rien" if x < 25 else ("On sent quelque chose dans la rue" if x < 55 else ("Tout le quartier sait" if x < 80 else "Une descente se prépare"))
func _dedans() -> void: jv.bat = jv.ville.lieux.usine; var X := Usine.U("usine"); var F := Fabrique.new(X); jv._dedans(F, F.pts.entree, PI); _vu = [X.cocaine, X.ecstasy]
func quitter() -> void: arreter(); jv.sortir()
func _process(dt: float) -> void:
	_t -= dt; if _t > 0: return
	_t = 0.5; jv.vie.fuite = Progression.fuite(); if jv.piece is Halle and en == null and jv.etat != "noir": (jv.piece as Halle).montrer(Usine.U((jv.piece as Halle).w))
	var F := fab(); if F == null or jv.etat == "noir": return
	var X := Usine.U("usine"); if not X.a_moi: quitter(); return
	if _vu != [X.cocaine, X.ecstasy] and en == null:   # une machine de plus : on refait la salle sans en sortir
		var p: Vector3 = jv.j.position; var c: float = jv.j.lacet; jv.piece = null; F.queue_free(); _dedans(); jv.j.poser(p, c); return
	F.montrer(X)

# ───── ce qu'on peut faire
func dedans(p: Vector3) -> Array:
	var F := fab(); var q := p - F.o; var L := []
	var A := func(id: String, t: String, e: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, e, dur, f))
	var e := q.distance_to(F.pts.sortie); if e < 1.8: A.call("sortie", "Sortir", e, 0.35, quitter)
	for id in F.gens: var z: float = q.distance_to(F.gens[id].p); if z < 2.0: A.call("employe", "Parler à %s" % Usine.gens().get(id, {}).get("n", "lui"), z * 0.8, 0.25, func(): jv.ouvrir("employe", id))
	e = q.distance_to(F.pts.bureau); if e < 2.6: A.call("bureau", "Le bureau : équipe, travaux, fournitures", e, 0.3, func(): jv.ouvrir("usine"))
	e = q.distance_to(F.pts.reserve); if e < 2.6: A.call("reserve", "La réserve : %d doses" % int(Empire.total(Usine.U("usine").stock)), e, 0.3, func(): jv.ouvrir("reserve_u"))
	if q.x < -2.0 and q.z < 3.6 or q.distance_to(F.pts.herbe) < 1.8: cotes("usine", "herbe", 0.6, A)
	for d in ["cocaine", "ecstasy"]: e = q.distance_to(F.pts[d]); if e < 3.0 or q.x > 4.4 and absf(q.z - F.pts[d].z) < (4.4 if d == "cocaine" else 3.4): cotes("usine", d, minf(e, 1.0), A)
	return L
## le geste utile à cet endroit, un seul à la fois
func cotes(w: String, d: String, e: float, A: Callable) -> void:
	var c := Atelier.cote(w, d); A.call({"semis": "planter", "gamme": "lancer"}.get(c[0], c[0]), c[2], e, c[3], agir.bind(w, c[0], c[1]))
func agir(w: String, quoi: String, k: String) -> void:
	match quoi:
		"semis", "graines": jv.ouvrir(quoi, w)
		"gamme": jv.ouvrir("gamme", {"w": w, "k": k})
		"installer": jv.ouvrir("usine")
		"voir", "fournir": jv.ouvrir("semis" if k == "herbe" else "prod", w)
		_: Atelier.faire(mains(w), w, quoi, k)
func _montrer(w: String) -> void:
	if w == "usine" and fab(): fab().montrer(Usine.U(w))
	elif jv.piece is Halle: (jv.piece as Halle).montrer(Usine.U(w))

# ───── au travail : le corps se place, le gros plan s'ouvre, puis on revient où l'on en était
func mains(w: String) -> Dictionary:
	var page := [jv.menu.id, jv.menu.arg] if jv.etat == "menu" and jv.menu.id == "semis" else []
	return {"n": jv, "sons": jv.sons, "dire": jv.dire, "robot": jv.robot, "soin": soin, "debut": commencer.bind(w), "fin": func(): arreter(); _montrer(w); if page and jv.is_inside_tree(): jv.ouvrir(page[0], page[1])}
var soin := 1.0                # essais : bien ou mal fait
func commencer(d: String, w: String) -> void:
	if jv.etat == "menu": jv.fermer()
	en = {"w": w, "d": d}; var P := jv.piece; var p: Vector3 = jv.j.position; var c: float = jv.j.lacet
	if P is Fabrique and d != "herbe": p = P.o + P.pts[d] + Vector3(2.55 if d == "cocaine" else 2.65, 0, 0); c = PI / 2
	elif P is Halle and d != "herbe": p = P.o + Vector3(4.65 if d == "cocaine" else 5.25, 0, -11.0 if d == "cocaine" else 0.6); c = PI / 2
	elif P is Logis and w == "labo": p = P.o + P.pts.labo + Vector3(0.6 if d != "herbe" else -0.7, 0, -0.1); c = PI
	jv.sorties._fixer(p, c, "coiffe"); jv.sorties.mode = "travail"
func arreter() -> void:
	if en == null: return
	en = null; Tactile.couper(jv); jv.sorties.jauge = null; jv.sorties.mode = ""; var j = jv.j; j.cloue = false; j.an = ""; j.oeil = 0.0; j.hausse = 0.0; j.collision_mask = 17
# ───── les grands ateliers des paliers 3 et 4 (halle.gd)
func porte_halle(k: String, e: float) -> Dictionary:
	var w := k.trim_prefix("p_"); if Usine.a_moi(w): return JeuVille._a("halle", "Entrer : %s" % Usine.NOMS_S[w].to_lower(), e, 0.4, entrer_halle.bind(w))
	return JeuVille._a("halle", "%s à vendre : %s" % ["Grand hangar" if w == "hangar" else "Immeuble et halle", Campagne.eur(Palier.N[3 if w == "hangar" else 4].prix)], e, 0.35, func(): jv.ouvrir("palier"))
func entrer_halle(w: String) -> void:
	if jv.vie.etoiles and jv.vie.vus: jv.dire("La police te voit : disparais d’abord de sa vue", "bad"); return
	if jv.vie.etoiles: jv.vie.calmer()
	jv.noir(func(): jv.bat = jv.ville.lieux[Palier.LIEU[w]]; var H := Halle.new(w); jv._dedans(H, H.pts.entree, PI); jv.hud.carte(Usine.NOMS_S[w], "%d pots, %d lignes" % [Usine.cap(w, "herbe"), int(Usine.GRANDS[w].lignes)], "Ton équipe travaille" if Palier.paye(w) else "L’équipe n’est pas payée"))
func dans_halle(p: Vector3) -> Array:
	var H := jv.piece as Halle; var q := p - H.o; var L := []; var w: String = H.w
	var A := func(id: String, t: String, e: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, e, dur, f))
	var e := q.distance_to(H.pts.sortie); if e < 2.2: A.call("sortie", "Sortir", e, 0.35, quitter)
	e = q.distance_to(H.pts.bureau); if e < 3.4: A.call("bureau", "La direction : ateliers, stocks, chauffeurs", e, 0.3, func(): jv.ouvrir("direction", w))
	e = q.distance_to(H.pts.reserve); if e < 4.0 or q.z < -17.0: A.call("reserve", "La réserve : %d doses" % int(Empire.total(Usine.U(w).stock)), minf(e, 2.0), 0.3, func(): jv.ouvrir("stock_l", w))
	e = q.distance_to(H.pts.quai); if e < 4.0: A.call("quai", "Charger le camion et partir en livraison", e, 0.3, func(): jv.ouvrir("tournee", w))
	if q.x < -2.4 and q.z < 3.0 and q.z > -16.6: cotes(w, "herbe", 0.6, A)
	elif q.x > 2.9 and q.z < 4.4: cotes(w, "cocaine" if q.z < -5.4 else "ecstasy", 0.8, A)
	return L
## au studio : le coin où l'on travaille
func chez_moi(k: String, q: Vector3, S: Logis, A: Callable) -> void:
	var e := q.distance_to(S.pts.labo); if e > 1.5: return
	var X := Usine.U("labo"); if not X.a_moi or X.ou != k: A.call("labo", "Installer de quoi travailler : %s" % Campagne.eur(Usine.LABO), e, 0.5, func(): jv.ouvrir("labo", k)); return
	A.call("labo", "Le coin de travail", e, 0.3, func(): jv.ouvrir("prod", "labo"))
