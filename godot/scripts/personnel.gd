class_name Personnel extends RefCounted
## Tous ceux qui travaillent pour le gang, où qu'ils soient : une seule liste {n, role, paie, x (expérience, 0 à 1), sous}. Lue par l'ordinateur du QG.
static func tous() -> Array:
	var V := Empire.V(); var L := []; var k := Territoire.salaires() * Domaine.salaires(); var G := Usine.gens()
	for i in G: L.append({"n": str(G[i].get("n", i)), "role": "À l’usine", "paie": roundf(G[i].paye * k), "x": clampf(float(G[i].get("q", 0.5)), 0, 1)})
	for p in Empire.POINTS: var e := int(V.points[p].equipe); if e > 0: L.append({"n": Empire.POINTS[p].n, "role": Empire.EQUIPES[e][0], "paie": roundf(Empire.EQUIPES[e][2] * k), "x": e / 3.0})
	for w in Palier.EQUIPE: if Usine.a_moi(w): L.append({"n": "L’équipe : " + Usine.NOMS_S[w].to_lower(), "role": "Tout l’atelier", "paie": roundf(Palier.EQUIPE[w] * k)})
	for i in Salaries.L(): var q: Dictionary = Salaries.L()[i]; L.append({"n": q.n, "role": "%s, %s" % [Salaries.nom_lieu(q.ou), (Salaries.POSTES[q.t][0] as String).to_lower()], "paie": q.sal * (1.0 if q.ou else 0.5), "x": q.x, "fiche": i})
	for n in Nuits.L: if Nuits.a_moi(n): for q in Nuits.gens(n).values(): L.append({"n": str(q.get("n", "")), "role": Nuits.L[n].n, "paie": 0.0, "sous": "%d %%" % roundi(Nuits.N(n).part * 100), "x": clampf(float(q.get("tal", 1)) / 3.0, 0, 1)})
	for i in Campagne.engages(): L.append({"n": Campagne.GENS[i].n, "role": "%s, %d galon%s" % [Campagne.METIERS[Campagne.GENS[i].m][0], Campagne.grade(i), "s" if Campagne.grade(i) > 1 else ""], "paie": 0.0, "sous": "%d %%" % Campagne.GENS[i].part, "x": Campagne.grade(i) / 5.0})
	return L
