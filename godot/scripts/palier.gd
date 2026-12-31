class_name Palier extends RefCounted
## Le QG qui grandit, en quatre paliers payés avec l'argent du gang. Un palier s'AJOUTE : le studio, le QG de départ, l'usine et leurs améliorations restent à toi et continuent de tourner.
## 1 : le QG de départ. 2 : le même, refait à neuf, avec une équipe qui fait les étapes. 3 : un grand hangar en plus. 4 : le siège, un immeuble et sa halle, d'où l'on dirige tout.
## Que des règles, état commun au gang : V.palier {niv, paye}. L'atelier du hangar et du siège passe par Usine (SITES).
const N := {
	1: {"n": "Le QG de départ", "prix": 0, "d": "Quelques plants, une table, une presse. Tout se fait à la main.", "plus": ["4 pots", "Un lot à la fois"]},
	2: {"n": "Le QG refait", "prix": 60000, "d": "Murs propres, lumière, plus de tables et de presses. Rosa et Sélim font les étapes à ta place.", "plus": ["4 pots de plus", "Un lot de plus en même temps", "30 % de plus par lot", "Une équipe qui avance les lots seule"]},
	3: {"n": "Le grand hangar", "prix": 260000, "d": "Un vrai entrepôt en ville, en plus du QG : trois rangées de tables, une serre entière, un quai de chargement.", "plus": ["32 pots", "Trois lots de chaque en même temps", "Matières 40 % moins chères", "Un quai : les tournées partent chargées à fond"]},
	4: {"n": "Le siège", "prix": 950000, "d": "Un immeuble et sa halle. De là-haut, on dirige tout : chaque atelier, chaque stock, chaque point de vente.", "plus": ["48 pots, quatre lots de chaque", "La salle de contrôle", "Des chauffeurs qui livrent sans toi"]}}
const SITE := {3: "hangar", 4: "siege"}
const LIEU := {"hangar": "p_hangar", "siege": "p_siege"}      # leur adresse en ville (« hangar » tout court est la fête du week-end)
const EQUIPE := {"hangar": 1400.0, "siege": 3200.0}      # ce que coûtent leurs équipes, par jour
const ILOTS := {"hangar": [2, 9], "siege": [20, 6]}
static func neuf() -> Dictionary: return {"niv": 1, "paye": {"hangar": 1, "siege": 1}, "auto": 0}
static func P() -> Dictionary: return Empire.V().palier
static func niv() -> int: return clampi(int(P().niv), 1, 4) if Empire.abri() else 0
static func prix() -> float: return float(N[niv() + 1].prix) if niv() in [1, 2, 3] else -1.0
static func manque() -> String:
	if niv() == 0: return "Achète d’abord le QG"
	if niv() >= 4: return "Tu as tout"
	return "" if Empire.peut(prix()) else "Il manque %s" % Campagne.eur(prix() - maxf(Campagne.C.argent, Empire.V().propre))
static func monter() -> bool:
	if niv() == 0 or niv() >= 4 or not Empire.payer(prix(), true): return false
	P().niv = niv() + 1; var n := niv(); if SITE.has(n): Usine.U(SITE[n]).a_moi = true
	Empire.dire(N[n].n, N[n].d); Campagne.garder(); return true
# ───── ce que ça change
static func qg_plus() -> float: return 1.3 if niv() >= 2 else 1.0
static func pots_plus() -> int: return 4 if niv() >= 2 else 0
static func lignes_plus() -> int: return 1 if niv() >= 2 else 0
static func paye(w: String) -> bool: return int(P().paye.get(w, 0)) > 0
static func matin() -> void:
	for w in EQUIPE:
		if not Usine.a_moi(w): continue
		var x := roundf(EQUIPE[w] * Territoire.salaires() * Domaine.salaires()); var ok := Empire.payer(x, false, "sale")
		if not ok: Empire.dire(Usine.NOMS_S[w], "Pas de quoi payer l’équipe ce matin (%s) : plus personne ne travaille là-bas." % Campagne.eur(x), "bad")
		P().paye[w] = int(ok)
## tout déplacer d'un atelier à un autre, par le quai (siège, hangar, usine, QG)
static func transferer(de: String, a: String, d: String, n: float) -> float:
	if de == a or not Usine.a_moi(de) or not Usine.a_moi(a): return 0.0
	var S := Usine.stk(de); if not S.has(d): return 0.0
	var pur: float = S[d].pur; var r := Empire.retirer(S, d, minf(n, Usine.place(a))); if r > 0: Empire.melanger(Usine.stk(a), d, r, pur)
	Campagne.garder(); return r
static func placer(v: Ville) -> void:   # les deux adresses, chacune dans le bâtiment qui lui va le mieux
	for w in ILOTS:
		if v.lieux.has(LIEU[w]): continue
		var c := Ville.centre(ILOTS[w][0], ILOTS[w][1]); var o = null; var m := 1e12
		for z in v.bats:
			if z.genre != "entrepot" or z.get("lieu", "") != "": continue
			var e: float = (z.porte as Vector3).distance_squared_to(c); if e < m: m = e; o = z
		if o: o.lieu = LIEU[w]; v.lieux[LIEU[w]] = o
