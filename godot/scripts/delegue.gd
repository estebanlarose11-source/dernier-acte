class_name Delegue extends RefCounted
## Les services du gang : ce que des employés font à ta place pour la drogue, l'argent et les achats. Un service sans personne : c'est toi qui le fais. Chaque personne en plus en fait davantage. Rien n'est bloqué : on peut toujours le faire soi-même.
const S := {   # nom, places, compétence utile, ce qu'ils font, selon combien ils sont
	"adjoint": {"n": "Ton adjoint", "max": 1, "t": "gestion", "d": "Ton bras droit : il surveille tout, t’appelle quand il le faut, règle les petits soucis et part à ta place si on nous attaque.", "par": ["Il veille sur l’empire"]},
	"atelier": {"n": "Les petites mains de l’atelier", "max": 3, "t": "stock", "d": "Au QG et au studio, ils font les gestes de production.", "par": ["Ils arrosent et récoltent", "Ils replantent et avancent les lots", "Ils lancent les lots, tout tourne seul"]},
	"collecte": {"n": "Les collecteurs", "max": 2, "t": "route", "d": "Le soir, ils font le tour des caisses : coins de vente et entreprises.", "par": ["La moitié des caisses chaque soir", "Toutes les caisses chaque soir"]},
	"achats": {"n": "L’intendance", "max": 1, "t": "gestion", "d": "Les matières premières sont commandées avant de manquer.", "par": ["Tous tes ateliers sont fournis"]},
	"gros": {"n": "Les vendeurs en gros", "max": 2, "t": "vente", "d": "Ils placent chez les grossistes ce qui dort dans la réserve du QG.", "par": ["Une partie du surplus", "Tout ce que la ville peut prendre"]},
	"compta": {"n": "La comptabilité", "max": 1, "t": "gestion", "d": "L’argent sale est réparti dans tes entreprises, et le fisc regarde moins.", "par": ["Chaque matin, sans toi"]}}
const GARDE := 400.0      # doses de chaque sorte que les vendeurs laissent au QG
const FOND := 5000.0      # billets que l'intendance et la comptabilité laissent au coffre
static func places(k: String) -> int: return int(S[k].max) if S.has(k) else 99
static func n(k: String) -> int: return Salaries.de(k).size()
static func force(k: String) -> float:
	var x := 0.0; for i in Salaries.de(k): x += minf(1.15, Salaries.eff(i))
	return x / S[k].max
static func fait(k: String) -> String: return S[k].par[mini(n(k), S[k].par.size()) - 1] if n(k) else "Personne : c’est toi qui le fais"
static func ouvert(k: String) -> bool: return Adjoint.assez() or Adjoint.la() if k == "adjoint" else Empire.abri() or k == "atelier"
static func _note(k: String, t: String) -> void: var D: Dictionary = Empire.V().get_or_add("services", {}); D[k] = [int(Empire.V().jour), t]
static func dernier(k: String) -> String: var q = Empire.V().get("services", {}).get(k); return "Jour %d : %s" % [int(q[0]), q[1]] if q else ""
static func heure() -> void:
	if n("atelier"): _atelier()
	if n("collecte") and int(Empire.V().heure) == 20: _collecte()
static func _atelier() -> void:
	var nb := n("atelier"); var tal := 0.6 + 1.4 * force("atelier")
	for w in ["qg", "labo"]:
		if not Usine.a_moi(w) or w == "qg" and Palier.niv() >= 2 and nb < 3: continue
		Usine.arroser(w); Usine.recolter(w, 0.0, "", tal)
		if nb >= 2:
			Usine.planter(w)
			for d in ["cocaine", "ecstasy"]:
				for k in Usine.cles(w, d):
					if Usine.pret(w, k): Usine.ramasser(w, k)
					if Usine.a_la_main(w, k): Usine.avancer(w, k, 0.0, "", tal)
					elif nb >= 3 and Usine.peut_lancer(w, k) == "": Usine.lancer(w, k, 0.0, "", tal, Usine.U(w).get("gamme_" + d, "normale"))
static func _collecte() -> void:
	var V := Empire.V(); var f := clampf(0.5 * n("collecte") * (0.6 + force("collecte")), 0.35, 1.0); var a := 0.0; var b := 0.0; var P := Empire.POINTS.keys().filter(func(k): return V.points[k].caisse >= 50.0); P.sort_custom(func(x, y): return V.points[x].caisse > V.points[y].caisse)
	for k in P.slice(0, ceili(P.size() * f)):
		var x := minf(roundf(V.points[k].caisse), Comptes.place() - a); if x < 1: break
		V.points[k].caisse -= x; V.points[k].passe = Empire.temps(); a += x
	for k in Societes.a_moi(): var c := Societes.C(k); if c.caisse > 0 and Societes.auto(k) < 3: b += Societes.encaisser(k)
	if a > 0: Empire.sale(a)
	if a + b > 0: _note("collecte", "%s ramenés" % Campagne.eur(a + b))
static func matin() -> void:
	if n("achats"): _achats()
	if n("gros"): _gros()
	if n("compta"): _compta()
static func _achats() -> void:      # de quoi faire deux tournées de production partout, sans vider le coffre
	var t := 0.0
	for w in Usine.SITES:
		if not Usine.a_moi(w): continue
		for d in Usine.ORDRE:
			var veut: float = 2.0 * Usine.cap(w, d) * (1 if d == "herbe" else Usine.lignes(w, d)) - float(Usine.U(w).mat[d]); if veut < 1: continue
			var pu: float = Usine.COTES[d].prix * Usine.cher(w) * (1.0 - 0.08 * force("achats")); veut = floorf(minf(veut, maxf(0.0, Comptes.a_sale() - FOND) / pu)); if veut < 1 or not Empire.payer(roundf(veut * pu), false, "sale"): continue
			Usine.U(w).mat[d] = float(Usine.U(w).mat[d]) + veut; t += veut * pu
	if t > 0: _note("achats", "%s de matières commandées" % Campagne.eur(roundf(t)))
static func _gros() -> void:      # la même limite par jour que les tournées des grossistes
	var R: Dictionary = Empire.V().drogue; var reste := maxf(0.0, Tournee.demande() - Tournee.servis()) * clampf(force("gros"), 0.0, 1.0); var x := 0.0; var nb := 0.0
	for d in R.keys():
		var pur: float = R[d].pur; var pu := Empire.detail(d, pur, 0.45) * 0.60; var q := Empire.retirer(R, d, clampf((reste - x) / pu, 0.0, maxf(0.0, R[d].g - GARDE))); x += q * pu; nb += q
	if x < 1: return
	x = roundf(Tournee.vendre_gros(x) * 0.92); Empire.sale(x); _note("gros", "%d doses vendues, %s" % [int(nb), Campagne.eur(x)])
static func _compta() -> void:
	var t := 0.0; for k in Societes.a_moi(): t += Empire.deposer(k, maxf(0.0, Campagne.C.argent - FOND))
	Empire.V().fisc = maxf(0.0, Empire.V().fisc - 2.0 * force("compta")); if t > 0: _note("compta", "%s confiés aux entreprises" % Campagne.eur(t))
