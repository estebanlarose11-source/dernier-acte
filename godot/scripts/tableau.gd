class_name Tableau extends RefCounted
## Le tableau de bord de l'empire : ce que tout vaut, ce qui rentre, ce qui sort, jour après jour. Que des chiffres pris dans la partie, rien d'inventé.
## V.bilans : un relevé chaque matin, trente au plus : {j, f: fortune, l: argent (liquide et banque), r: rentrées, s: sorties, b: bénéfice}. Écrit par l'hôte.
const MAX := 30
static func V() -> Dictionary: return Empire.V()
static func jours() -> Array: return V().get("bilans", [])
static func autos() -> float: return V().garage.reduce(func(a, q): return a + (Auto.CAT[q.m][1] * 0.6 * clampf(float(q.get("etat", 1.0)), 0.3, 1.0) if Auto.CAT.has(q.m) else 0.0) + Tuning.valeur(q), 0.0)
static func biens() -> float: return Immo.BIENS.keys().filter(func(k): return Immo.B(k).a_moi).reduce(func(a, k): return a + maxf(0.0, Immo.valeur(k)), 0.0) + Garages.G.keys().filter(func(k): return Garages.a_moi(k)).reduce(func(a, k): return a + float(Garages.G[k].prix), 0.0) + (Empire.PLANQUE if V().planque else 0.0)
static func societes() -> float: return Societes.a_moi().reduce(func(a, k): return a + Societes.valeur(k), 0.0)
static func maisons() -> float: return Nuits.L.keys().filter(func(k): return Nuits.a_moi(k)).reduce(func(a, k): return a + float(Nuits.prix(k)) * 0.8, 0.0) + (Usine.PRIX * 0.8 if Usine.a_moi() else 0.0) + range(2, Palier.niv() + 1).reduce(func(a, i): return a + Palier.N[i].prix * 0.8, 0.0)
static func collections() -> float: return Montres.valeur() + Campagne.valeur()
static func stocks() -> float:
	var s := 0.0; for w in Usine.SITES: if Usine.a_moi(w): var R := Usine.stk(w); for d in R: s += float(R[d].g) * Empire.DROGUES[d].gros
	return s
static func liquide() -> float: return float(Campagne.C.argent) + float(Comptes.K().sale)
static func banque() -> float: return Comptes.compte() + float(V().propre)
static func parts() -> Array: return [["Argent liquide", liquide(), "ffd25a"], ["Argent en banque", banque(), "7fd08a"], ["Entreprises", societes(), "5fa8d8"], ["Logements, garages, QG", biens(), "c98f5a"], ["Club, usine, hangars", maisons(), "e0607a"], ["Véhicules", autos(), "a97be0"], ["Marchandise", stocks(), "9ab85a"], ["Bijoux, montres, or", collections(), "e6c98a"]]
static func fortune() -> float: return parts().reduce(func(a, q): return a + float(q[1]), 0.0)
static func matin() -> void:
	var J: Array = V().get_or_add("bilans", []); var l := liquide() + banque(); var g := float(Campagne.C.gagne) + float(V().declare); var f := fortune(); var a: Dictionary = J[-1] if J else {}
	if a and int(a.j) == int(V().jour): return
	var r := maxf(0.0, g - float(a.get("g", g))); J.append({"j": int(V().jour), "f": roundf(f), "l": roundf(l), "g": g, "r": roundf(r), "s": roundf(maxf(0.0, r - (l - float(a.get("l", l))))), "b": roundf(f - float(a.get("f", f)))}); while J.size() > MAX: J.pop_front()
static func hier() -> Dictionary: return jours()[-1] if jours() else {}
## ce qui sort chaque jour quoi qu'il arrive : tous les salaires
static func salaires() -> float: return Personnel.tous().reduce(func(a, q): return a + float(q.paie), 0.0)
static func responsables() -> int: return Salaries.L().values().filter(func(q): return q.resp).size() + int(Adjoint.la())
## de 0 à 1 : la part du travail qui se fait sans toi
static func automatique() -> float:
	var n := 0.0; var t := 0.0
	for k in Societes.a_moi(): t += 1.0; n += Societes.auto(k) / 4.0
	for w in Delegue.S: if Delegue.ouvert(w): t += 0.6; n += 0.6 * minf(1.0, float(Delegue.n(w)) / Delegue.S[w].max)
	for k in Empire.POINTS: if V().points[k].equipe > 0: t += 0.5; n += 0.5 * minf(1.0, V().points[k].equipe / 3.0)
	return n / t if t > 0 else 0.0
static func vehicules() -> int: return V().garage.size()
static func proprietes() -> int: return Immo.BIENS.keys().filter(func(k): return Immo.B(k).a_moi).size() + Garages.G.keys().filter(func(k): return Garages.a_moi(k)).size() + int(V().planque)
