extends Node
## Ce que rapporte chaque affaire, tenue sérieusement pendant dix jours : --balance. Une ligne : coût, gain net par jour, jours pour la rembourser, euros par vraie minute.
const J := 10
func neuf(argent := 5e6) -> void: Campagne.C = Campagne.neuve(); Campagne.C.niv.coffre = 6; Campagne.C.xp = 7000.0; Campagne.C.argent = argent; Empire.V().premiere = true; seed(11)
func ligne(n: String, cout: float, gain: float) -> void:
	var m: float = JeuVille.JOUR / 60.0; print("BALANCE %-34s coûte %11s   par jour %10s   remboursé en %6s j   %9s / min" % [n, Campagne.gros(cout), Campagne.gros(gain), "%.1f" % (cout / gain) if gain > 0 else "jamais", Campagne.gros(gain / m)])
func _ready() -> void:
	Campagne.essai = true; var E := Empire; print("BALANCE une journée du jeu = %.0f vraies minutes" % (JeuVille.JOUR / 60.0))
	for k in E.POINTS:   # le coin tenu, avec un chef et de la bonne marchandise, payée au prix de gros
		neuf(); var V := E.V(); var p: Dictionary = V.points[k]; p.a_moi = true; p.equipe = 3; p.bande = 0.0; p.clients = 0.9; var a0: float = Campagne.C.argent; var s := 0.0
		for j in J * 2:
			for d in E.DROGUES: if p.stock.get(d, {"g": 0.0}).g < 400: E.melanger(p.stock, d, 300, 0.88); s -= 300 * E.DROGUES[d].gros
			E.avancer(12.0); s += p.caisse; p.caisse = 0.0
		for d in p.stock: s += p.stock[d].g * E.DROGUES[d].gros
		ligne("Coin : " + E.POINTS[k].n, 37500, (s + Campagne.C.argent - a0) / J)
	for k in E.CLUBS:
		neuf(); var V := E.V(); V.clubs[k].contact = true; V.clubs[k].rep = 60.0; var s := 0.0
		for j in J:
			for d in E.CLUBS[k].gout: E.melanger(V.clubs[k].stock, d, 150, 0.82); s -= 150 * E.DROGUES[d].gros
			E.avancer(24.0); s += V.clubs[k].caisse; V.clubs[k].caisse = 0.0
		for d in V.clubs[k].stock: s += V.clubs[k].stock[d].g * E.DROGUES[d].gros
		ligne("Boîte : " + E.CLUBS[k].n, E.CLUBS[k].contact, s / J)
	for k in E.COMMERCES:
		for n in [0, 3]:
			neuf(9e7); var V := E.V(); V.commerces[k].a_moi = true; V.commerces[k].niv = n; var p0: float = V.propre; var a := 0.0
			for j in J * 4: a += E.deposer(k, 9e9); E.avancer(6.0)
			var c: float = E.COMMERCES[k].prix; for i in n: c += E.COMMERCES[k].prix * E.AMELIO[i + 1][1]
			ligne("Commerce : %s %s" % [E.COMMERCES[k].n, "à fond" if n else ""], c, E.benefice(k)); print("BALANCE      blanchit %s par jour" % Campagne.gros((V.propre - p0) / J))
	for k in Nuits.L:
		for n in [0, 2]:
			neuf(); var X := Nuits.N(k); X.a_moi = true; X.deco = n; X.secu = n; X.discr = n; X.part = 0.4; var c: float = Nuits.prix(k)
			for q in ["deco", "secu", "discr"]: for i in n + 1: c += Nuits.AM[q][2][i]
			for i in Nuits.PLACES[n]: X.gens["t%d" % i] = {"id": "t%d" % i, "n": "T%d" % i, "age": 28, "mod": "Female_Adult_05", "tal": 1 + (1 if n else 0), "moral": 75.0, "gagne": 0.0, "repos": 0, "suite": 0, "mot": "", "jour": 1}
			var s := 0.0; for j in J: E.avancer(24.0); s += X.caisse; X.caisse = 0.0; X.affaire = null; for i in X.gens: X.gens[i].suite = 0; X.gens[i].moral = 75.0
			ligne("Nuit : %s %s" % [Nuits.L[k].n, "à fond" if n else ""], c, s / J)
	for n in [1, 3]:   # l'usine : matières payées, tout vendu au prix de gros
		neuf(); var X := Usine.U("usine"); X.a_moi = true; var c: float = Usine.PRIX; X.reserve = n - 1; X.filtre = n - 1; c += Usine.RESERVE.slice(1, n).reduce(func(a, q): return a + q[0], 0) + Usine.FILTRE.slice(1, n).reduce(func(a, q): return a + q[0], 0)
		for d in Usine.ORDRE: X[d] = n; for i in n: c += Usine.COTES[d].niv[i]
		for i in 4: X.gens["e%d" % i] = {"id": "e%d" % i, "n": "E%d" % i, "mod": "Male_Adult_02", "coul": "", "poste": Usine.POSTES.keys()[i], "tal": n, "paye": 120.0 * n, "moral": 80.0, "trait": "droit", "retards": 0, "jour": 1, "mem": ""}
		var a0: float = Campagne.C.argent; var s := 0.0
		E.V().planque = true; E.V().palier.niv = 1 if n == 1 else 2; var vend := 0.0      # deux débouchés, bornés par jour : le cartel puis les grossistes
		for j in J:
			for h in 6:
				for d in Usine.ORDRE: X.mat[d] = 5000.0 if X.stock.get(d, {"g": 0.0}).g < 3000.0 else 0.0
				var m0: Dictionary = X.mat.duplicate(); E.avancer(4.0); for d in Usine.ORDRE: s -= (m0[d] - X.mat[d]) * Usine.COTES[d].prix
			X.affaire = null; E.V().drogue = X.stock.duplicate(true)
			for d in ["ecstasy", "herbe", "cocaine"]:
				if not X.stock.has(d): continue
				var q := minf(X.stock[d].g, E.cartel_prend(d)); if q < E.DROGUES[d].caisse: continue
				var x := E.offre_cartel(d, q); E._cartel_compte(x); E.retirer(X.stock, d, q); s += x; vend += x
			var L := {}; var y := 0.0; for d in ["cocaine", "ecstasy", "herbe"]: if X.stock.has(d): L[d] = minf(minf(X.stock[d].g, 300.0 * 3.0), Tournee.prenable(L, d, "gros")); y += L[d] * E.detail(d, X.stock[d].pur, 0.45) * 0.66; E.retirer(X.stock, d, L[d])
			y = Tournee.vendre_gros(y); s += y; vend += y; E.V().drogue = {}
		for d in X.stock: if Usine.COTES.has(d): s += X.stock[d].g * Usine.COTES[d].prix / (34.0 if d == "herbe" else 1.0)
		print("BALANCE   usine : vendu %d € par jour" % int(vend / J))
		ligne("Usine %s" % ("à fond" if n > 1 else "au début"), c, (s + Campagne.C.argent - a0) / J)
	for w in ["hangar", "siege"]:   # les grands paliers, seuls : matières et équipe payées, vendu aux grossistes de la ville (hangar : tes tournées ; siège : la flotte, payée elle aussi)
		neuf(); E.V().planque = true; E.V().palier.niv = 4 if w == "siege" else 3; var X := Usine.U(w); X.a_moi = true; var c: float = Palier.N[E.V().palier.niv].prix; var s := 0.0
		if w == "siege": E.V().palier.auto = 3; c += Tournee.CHAUFFEURS.reduce(func(a, q): return a + q[0], 0)
		var a0: float = Campagne.C.argent
		for j in J:
			for h in 6:
				for d in Usine.ORDRE: X.mat[d] = 50000.0 if E.V()[w].stock.get(d, {"g": 0.0}).g < 6000.0 else 0.0
				var m0: Dictionary = X.mat.duplicate(); E.avancer(4.0); for d in Usine.ORDRE: s -= (m0[d] - X.mat[d]) * Usine.COTES[d].prix * Usine.cher(w)
			if w == "hangar":   # trois tournées de grossistes par jour
				for i in 3:
					var L := {}; for d in ["cocaine", "ecstasy", "herbe"]: if X.stock.has(d): L[d] = minf(minf(X.stock[d].g, 750.0), Tournee.prenable(L, d, "gros"))
					var x := 0.0; for d in L: x += L[d] * E.detail(d, X.stock[d].pur, 0.45) * 0.66; E.retirer(X.stock, d, L[d]); pass
					s += Tournee.vendre_gros(x)
		for d in X.stock: if Usine.COTES.has(d): s += X.stock[d].g * Usine.COTES[d].prix * Usine.cher(w) / (34.0 if d == "herbe" else 1.0)      # ce qui reste vaut au moins sa matière
		print("BALANCE   %s : vendu %d, reste %d doses" % [w, int(E.V().livre.gros), int(E.total(X.stock))])
		ligne("Palier : %s" % w, c, (s + Campagne.C.argent - a0) / J)
	print("BALANCE fini"); get_tree().quit()
