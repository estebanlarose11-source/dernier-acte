class_name Atelier extends RefCounted
## Travailler la marchandise à la main, de la même façon partout : studio, usine, QG, hangar, siège. Dit quoi faire, ouvre le gros plan (tactile.gd), puis rend compte aux règles (usine.gd).
## M, celui qui demande : {n: le nœud qui porte le gros plan, sons, dire: Callable(texte, couleur), debut: Callable(marchandise), fin: Callable(), semis: Callable(atelier), fournir: Callable(atelier), robot}
## Le geste est toujours joué chez celui qui le fait ; seul le résultat change l'état du gang (gang_reseau.gd envoie la différence à l'hôte).
const ARROSER_MAX := 6         # pots montrés dans le gros plan ; le geste vaut pour tous
const COUL := {"cocaine": Color(0.93, 0.93, 0.90), "ecstasy": Color(0.92, 0.55, 0.70)}
static func duree(h) -> String: var m := int(ceilf(maxf(0.0, float(h)) * 60.0)); return "%d h %02d" % [m / 60, m % 60] if m >= 60 else "%d min" % maxi(1, m)
static func mention(q: float) -> String: return "Un travail d’orfèvre" if q > 0.85 else ("Du bon travail" if q > 0.6 else ("Ça ira" if q > 0.35 else "Du travail de cochon"))
## ce qu'il y a de plus utile à faire : [quoi, clé, ce qu'on lit, durée d'appui]
static func cote(w: String, d: String) -> Array:
	if d == "herbe":
		var m := Usine.murs_(w).size(); var X := Usine.U(w)
		if m: return ["couper", d, "Couper %d plant%s" % [m, "s" if m > 1 else ""], 0.35]
		if Usine.secs(w): return ["arroser", d, "Arroser (%d ont soif)" % Usine.secs(w), 0.35]
		if Usine.libres(w): return ["semis", d, "Planter : %d pot%s vide%s" % [Usine.libres(w), "s" if Usine.libres(w) > 1 else "", "s" if Usine.libres(w) > 1 else ""], 0.3] if Usine.en_stock(w) else ["graines", d, "Acheter des graines", 0.3]
		return ["voir", d, "Ça pousse : encore %s" % duree(X.bacs.values().map(func(b): return Usine.pousse(b)).min()) if X.bacs else "La culture", 0.3]
	var a := Usine.a_faire(w, d); var k: String = a[1]; var l := Usine.lot(w, k)
	match a[0]:
		"installer": return ["installer", d, "Installer : %s" % Campagne.eur(Usine.prix_niv(d)), 0.4]
		"ranger": return ["ranger", k, "Ranger le lot : %d %s" % [int(l.g), Empire.DROGUES[d].u], 0.8]
		"etape": return ["etape", k, "%s   (%s)" % [Souches.ETAPES[d][Usine.etape(l)][0], _nieme(w, k)], 0.35]
		"lancer": return ["gamme", k, "Commencer un lot : %s" % Empire.DROGUES[d].n.to_lower(), 0.35]
		"attend": return ["voir", k, "%s : encore %s" % [Souches.ETAPES[d][clampi(Usine.etape(l) - 1, 0, 1)][3], duree(l.reste)], 0.3]
	return ["fournir", d, "Commander de quoi travailler", 0.3]
static func _nieme(w: String, k: String) -> String: return "étape %d sur %d" % [Usine.etape(Usine.lot(w, k)) + 1, Souches.NB]

# ───── les gestes
static func ouvert(M: Dictionary) -> bool: return Tactile.ouvert(M.n)
static func _gros(M: Dictionary, t: String, G: Array, d: String, f: Callable) -> Tactile:
	if ouvert(M): return null
	if M.has("debut"): M.debut.call(d)
	var x := Tactile.ouvrir(M.n, t, G, M.get("sons"), f, M.get("robot", false)); x.soin = M.get("soin", 1.0); x.clos.connect(func(): if M.has("fin"): M.fin.call(), CONNECT_ONE_SHOT); return x
static func _dire(M: Dictionary, t: String, c := "") -> void: if M.has("dire"): M.dire.call(t, c)
static func _appris(M: Dictionary, d: String, q: float) -> void:
	var a := Usine.metier(d); Progression.gain("metier_" + d, "", q); if Usine.metier(d) > a: _dire(M, "Tu progresses : %s, niveau %d" % [Usine.COTES[d].n.to_lower(), Usine.metier(d)], "or")
static func faire(M: Dictionary, w: String, quoi: String, k: String, v := "") -> bool:
	var d := Usine.sorte(k)
	match quoi:
		"couper":
			if Usine.place(w) < 5.0: _dire(M, "La réserve est pleine : vide-la d’abord", "bad"); return false
			var ch := Usine.murs_(w).all(func(i): return Souches.produit(Souches.de(Usine.bacs(w)[i])) == "champi")
			return _gros(M, "La récolte", [["effeuiller", {"v": "champi" if ch else "", "nom": "Couper les pieds" if ch else "Effeuiller"}], ["verser", {"nom": "Peser", "coul": Color(0.80, 0.70, 0.52) if ch else Color(0.42, 0.52, 0.24)}]], "herbe", func(q: float):
				var n := Usine.recolter(w, q); _appris(M, "herbe", q); Progression.gain("emballage", "", q); _dire(M, "%s : %d doses en réserve" % [mention(q), int(n)], "or" if q > 0.6 else "")) != null
		"arroser":
			return _gros(M, "La culture", [["arroser", {"n": clampi(Usine.secs(w), 1, ARROSER_MAX)}]], "herbe", func(q: float): Usine.arroser(w); Campagne.garder(); _dire(M, "Tout est arrosé", "ok")) != null
		"lancer":
			var non := Usine.peut_lancer(w, k); if non: _dire(M, non, "bad"); return false
			return _gros(M, Souches.ETAPES[d][0][0], _gestes(d, 0), d, func(q: float):
				if Usine.lancer(w, k, q, "", -1.0, v) <= 0: _dire(M, Usine.peut_lancer(w, k), "bad"); return
				_appris(M, d, q); _suite(M, w, k, q)) != null
		"etape":
			if not Usine.a_la_main(w, k): return false
			var n := Usine.etape(Usine.lot(w, k))
			return _gros(M, Souches.ETAPES[d][n][0], _gestes(d, n), d, func(q: float):
				if not Usine.avancer(w, k, q): return      # un ami vient de le faire
				_appris(M, d, q); _suite(M, w, k, q)) != null
		"ranger":
			var n := Usine.ramasser(w, k); if M.get("sons"): M.sons.jouer("sac" if n > 0 else "non")
			_dire(M, "%d %s en réserve" % [int(n), Empire.DROGUES[d].u] if n > 0 else "La réserve est pleine : vide-la d’abord", "or" if n > 0 else "bad"); return n > 0
	return false
static func _gestes(d: String, n: int) -> Array: return Souches.ETAPES[d][n][1].map(func(g): return [g, {"coul": COUL[d]}])
static func _suite(M: Dictionary, w: String, k: String, q: float) -> void:
	var l := Usine.lot(w, k); if l.is_empty(): return
	_dire(M, "%s. %s" % [mention(q), "Le lot est prêt : range-le" if Usine.pret(w, k) else "%s : reviens dans %s" % [Souches.ETAPES[Usine.sorte(k)][Usine.etape(l) - 1][3], duree(l.reste)]], "or" if q > 0.6 else "")
## planter à la main, pot après pot : chaque graine est en terre dès que son geste est fini, même si on s'arrête avant la fin
static func planter(M: Dictionary, w: String, pots: Array, v: String) -> bool:
	var P := pots.filter(func(i): return not Usine.bacs(w).has(str(i))).slice(0, Usine.graines(w, v)); if P.is_empty(): return false
	var G := P.map(func(i): return ["pot", {"v": v if v == "champi" else "", "nom": "Pot %d : %s" % [int(i) + 1, Souches.H[v][0]], "coul": Color(Empire.DROGUES[Souches.produit(v)].coul)}])
	var x := _gros(M, "La culture", G, "herbe", func(q: float): _dire(M, "%d plant%s en terre. %s" % [P.size(), "s" if P.size() > 1 else "", mention(q)], "or" if q > 0.6 else "ok")); if x == null: return false
	x.chaque = func(i: int, q: float): if Usine.semer(w, P[i], v, 0.55 + 0.45 * q): _appris(M, "herbe", q * 0.4)
	return true
