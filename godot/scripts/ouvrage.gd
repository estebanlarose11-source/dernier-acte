class_name Ouvrage extends Node
## Travailler la marchandise : entrer à l'usine, se servir de la petite installation du studio, faire les trois gestes (l'aiguille dans le vert), parler aux employés.
## Les règles sont dans Usine, le décor dans Fabrique.
var jv: JeuVille
var en = null              # le travail en cours : {w, d, i, s, fait}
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
	_t = 0.5; jv.vie.fuite = Progression.fuite(); var F := fab(); if F == null or jv.etat == "noir": return
	var X := Usine.U("usine"); if not X.a_moi: quitter(); return
	if _vu != [X.cocaine, X.ecstasy] and en == null:   # une machine de plus : on refait la salle sans en sortir
		var p: Vector3 = jv.j.position; var c: float = jv.j.lacet; jv.piece = null; F.queue_free(); _dedans(); jv.j.poser(p, c); return
	F.montrer(X)

# ───── ce qu'on peut faire
func dedans(p: Vector3) -> Array:
	if en: return jv.sorties.gestes()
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
	var X := Usine.U(w)
	if d == "herbe":
		var m := Usine.murs_(w).size()
		if m: A.call("couper", "Couper %d plant%s" % [m, "s" if m > 1 else ""], e, 0.35, commencer.bind(w, d))
		elif Usine.secs(w): A.call("arroser", "Arroser (%d ont soif)" % Usine.secs(w), e, 1.4, arroser.bind(w))
		elif Usine.libres(w) and X.mat.herbe >= 1: A.call("planter", "Planter (%d places)" % Usine.libres(w), e, 1.4, planter.bind(w))
		elif Usine.libres(w): A.call("fournir", "Commander des plants", e, 0.3, func(): jv.ouvrir("fournir", w))
		else: A.call("pousse", "Ça pousse : encore %s" % _duree(X.bacs.values().map(func(b): return (1.0 - b.t) * Usine.COTES.herbe.h).max()), e, 0.3, func(): jv.ouvrir("fournir", w))
		return
	if Usine.cap(w, d) <= 0: A.call("installer", "Installer : %s" % Campagne.eur(Usine.prix_niv(d)), e, 0.4, func(): jv.ouvrir("usine")); return
	if Usine.pret(w, d): A.call("ramasser", "Ranger le lot : %d %s" % [int(Usine.lot(w, d).g), Empire.DROGUES[d].u], e, 0.8, ramasser.bind(w, d)); return
	if Usine.lot(w, d): A.call("attend", ("Ça sèche : encore %s" if d == "cocaine" else "La machine tourne : encore %s") % _duree(Usine.lot(w, d).reste), e, 0.3, func(): jv.ouvrir("fournir", w)); return
	if X.mat[d] >= 1.0: A.call("lancer", "Préparer un lot : %s" % Empire.DROGUES[d].n.to_lower(), e, 0.35, commencer.bind(w, d))
	else: A.call("fournir", "Commander de quoi travailler", e, 0.3, func(): jv.ouvrir("fournir", w))
static func _duree(h) -> String: var m := int(ceilf(maxf(0.0, float(h)) * 60.0)); return "%d h %02d" % [m / 60, m % 60] if m >= 60 else "%d min" % maxi(1, m)
func planter(w: String) -> void: var n := Usine.planter(w); jv.sons.jouer("sac"); jv.dire("%d plant%s en terre. Pense à les arroser" % [n, "s" if n > 1 else ""], "ok"); _montrer(w)
func arroser(w: String) -> void: Usine.arroser(w); jv.sons.jouer("ok"); jv.dire("Tout est arrosé", "ok"); _montrer(w)
func ramasser(w: String, d: String) -> void:
	var n := Usine.ramasser(w, d); jv.sons.jouer("sac" if n > 0 else "non"); jv.dire("%d %s en réserve" % [int(n), Empire.DROGUES[d].u] if n > 0 else "La réserve est pleine : vide-la d’abord", "or" if n > 0 else "bad"); _montrer(w)
func _montrer(w: String) -> void: if w == "usine" and fab(): fab().montrer(Usine.U(w))

# ───── les trois gestes
func commencer(w: String, d: String) -> void:
	if jv.etat == "menu": jv.fermer()
	if d == "herbe" and Usine.place(w) < 5.0: jv.dire("La réserve est pleine : vide-la d’abord", "bad"); return
	if d != "herbe" and Usine.peut_lancer(w, d) != "": jv.dire(Usine.peut_lancer(w, d), "bad"); return
	en = {"w": w, "d": d, "i": 0, "s": 0.0}; var F := fab(); var p: Vector3 = jv.j.position; var c: float = jv.j.lacet
	if F and d != "herbe": p = F.o + F.pts[d] + Vector3(2.55 if d == "cocaine" else 2.65, 0, 0); c = PI / 2
	elif jv.piece is Logis: p = jv.piece.o + jv.piece.pts.labo + Vector3(0.6 if d != "herbe" else -0.7, 0, -0.1); c = PI
	jv.sorties._fixer(p, c, "coiffe"); jv.sorties.mode = "travail"; jv.dire("Appuie sur E quand l’aiguille passe dans le vert. Plus c’est propre, plus ça se vend cher", "aide"); _etape()
func _etape() -> void:
	var E: Array = Usine.COTES[en.d].etapes; jv.sorties.jauge = {"a": 0.0, "v": (0.85 + 0.22 * en.i) * Usine.aisance(en.d) * Conso.jeux(), "z": randf_range(0.32, 0.80), "t": "%s   %d / %d" % [E[en.i], en.i + 1, E.size()]}
func mot() -> String: return Usine.COTES[en.d].etapes[en.i] if en else "Maintenant"
func valider() -> void:
	var x := Sorties.juste(jv.sorties.jauge); jv.sorties.jauge = null; jv.relache = false; en.s += x; en.i += 1; jv.sons.jouer("ok" if x > 0.6 else "clic", null, -4)
	if en.i < Usine.COTES[en.d].etapes.size(): _etape(); return
	var w: String = en.w; var d: String = en.d; var q: float = en.s / 3.0; var n := Usine.recolter(w, q) if d == "herbe" else Usine.lancer(w, d, q); arreter()
	var a := Usine.metier(d); Progression.gain("metier_" + d, "", q); if d == "herbe": Progression.gain("emballage", "", q)
	var t: String = "Un travail d’orfèvre" if q > 0.85 else ("Du bon travail" if q > 0.6 else ("Ça ira" if q > 0.35 else "Du travail de cochon"))
	jv.dire("%s : %d %s" % [t, int(n), Empire.DROGUES[d].u + (" en réserve" if d == "herbe" else " en route, prêt dans %s" % _duree(Usine.COTES[d].h))], "or" if q > 0.6 else ""); _montrer(w)
	if Usine.metier(d) > a: jv.hud.carte("Tu progresses", "%s, niveau %d" % [Usine.COTES[d].n, Usine.metier(d)], "Des gestes plus lents à rater, une marchandise meilleure")
func arreter() -> void:
	if en == null: return
	en = null; jv.sorties.jauge = null; jv.sorties.mode = ""; var j = jv.j; j.cloue = false; j.an = ""; j.oeil = 0.0; j.hausse = 0.0; j.collision_mask = 17
## au studio : le coin où l'on travaille
func chez_moi(k: String, q: Vector3, S: Logis, A: Callable) -> void:
	var e := q.distance_to(S.pts.labo); if e > 1.5: return
	var X := Usine.U("labo"); if not X.a_moi or X.ou != k: A.call("labo", "Installer de quoi travailler : %s" % Campagne.eur(Usine.LABO), e, 0.5, func(): jv.ouvrir("labo", k)); return
	A.call("labo", "Le coin de travail", e, 0.3, func(): jv.ouvrir("labo", k))
