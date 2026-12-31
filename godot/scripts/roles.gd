class_name Roles extends RefCounted
## Les rôles dans le gang : chauffeur, chimiste, bras droit. Seul on les a tous un peu ; à deux on en prend deux ; à trois, chacun le sien, et on y est bien meilleur.
## Chaque rôle a sa mission du jour (à soi) et sa part dans les gros coups du gang (V.coup, commun), où tout se fait en même temps.
const R := {
	"chauffeur": {"n": "Chauffeur", "im": "voiture", "coul": "5fb0f0", "d": "Voitures volées plus vite, la police te perd plus facilement, convois plus sûrs.", "part": "Amener une voiture volée sur place"},
	"chimiste": {"n": "Chimiste", "im": "feuille", "coul": "7fd08a", "d": "Des gestes plus faciles, plus de marchandise à chaque lot, une coupe plus rapide.", "part": "Apporter la marchandise"},
	"bras": {"n": "Bras droit", "im": "poing", "coul": "f0705a", "d": "Tu encaisses mieux, tu frappes plus fort, les bandes ont plus vite peur.", "part": "Dégager les hommes qui gardent l’endroit"}}
const MISSIONS := {   # [texte, sources, combien, qualité au moins, prix]
	"chauffeur": [["Vole 2 voitures", ["vol_voiture"], 2, 0.0, 900], ["Revends une voiture volée à Mirko", ["voiture_vendue"], 1, 0.0, 1100], ["Sème la police", ["semer", "fuite"], 1, 0.0, 1400], ["Fais 2 livraisons à tes vendeurs", ["livraison"], 2, 0.0, 800]],
	"chimiste": [["Réussis un très beau travail à la table", ["metier_herbe", "metier_cocaine", "metier_ecstasy"], 1, 0.8, 1000], ["Travaille 3 fois la marchandise", ["metier_herbe", "metier_cocaine", "metier_ecstasy", "coupe"], 3, 0.0, 1200], ["Coupe ou emballe 2 fois", ["coupe", "emballage"], 2, 0.0, 700]],
	"bras": [["Règle son compte à une bande", ["bande"], 1, 0.0, 1500], ["Ouvre 3 serrures ou coffres", ["serrure", "coffre"], 3, 0.0, 900], ["Vide une maison", ["maison"], 1, 0.0, 1000]]}
const COUPS := [   # nom, histoire, lieu, bande qui garde, marchandise
	["Le cargo de minuit", "Un capitaine cherche un gros acheteur. Il veut une voiture pour filer, de la marchandise, et personne autour.", "port", "loups", "cocaine", 40.0],
	["Le partage de la Fratrie", "La Fratrie garde une cargaison à la fourrière. On la reprend, on la remplace, on disparaît.", "fourriere", "freres", "herbe", 250.0],
	["La vente du Cercle", "Madame Sorel a organisé une vente privée au hangar. On prend sa place.", "hangar", "cercle", "ecstasy", 180.0]]

# ───── qui fait quoi
static func nombre() -> int: return maxi(1, Reseau.nb() if Reseau.role == "hote" else (2 if Reseau.a_plusieurs() else 1))
static func combien() -> int: return 3 if not Reseau.a_plusieurs() else (2 if nombre() == 2 and Empire.V().roles.size() < 3 else 1)
static func de(p = "") -> Array:
	var k: String = Progression.de(p); return Empire.V().roles.get(k, R.keys() if not Reseau.a_plusieurs() else [])
static func force(r: String, p = "") -> float: var L := de(p); return 0.0 if not r in L else [1.0, 1.0, 0.65, 0.4][L.size()]
static func choisir(r: String) -> void:
	var L: Array = de().duplicate()
	if r in L: L.erase(r)
	else: L.append(r)
	while L.size() > combien(): L.pop_front()
	Empire.V().roles[Progression.moi()] = L; Campagne.garder()
static func noms(L: Array) -> String: return ", ".join(L.map(func(r): return R[r].n)).to_lower() if L else "aucun rôle"
static func qui(r: String) -> Array:   # les joueurs qui ont ce rôle
	return Empire.V().roles.keys().filter(func(k): return r in Empire.V().roles[k]).map(func(k): return Progression.fiche(k).get("n", k))

# ───── la mission du jour, une par rôle, à soi
static func mission(r: String) -> Dictionary:
	var M: Dictionary = Empire.V().missions; var j := int(Empire.V().jour)
	if not M.has(r) or int(M[r].jour) != j:
		var L: Array = MISSIONS[r]; var i := absi(hash("%s %d %s" % [r, j, Progression.moi()])) % L.size(); M[r] = {"jour": j, "i": i, "fait": 0}
	var q: Array = MISSIONS[r][int(M[r].i)]; return {"t": q[0], "but": q[2], "fait": int(M[r].fait), "prix": roundf(q[4] * (1.0 + 0.6 * Progression.palier()))}
static func compte(source: String, p, q: float) -> void:   # appelé par Progression.gain, chez celui qui a fait le geste
	if Campagne.C.get("ville") == null or not Campagne.C.ville.has("missions") or Progression.de(p) != Progression.moi(): return
	for r in de():
		var m := mission(r); var D: Array = MISSIONS[r][int(Empire.V().missions[r].i)]; if m.fait >= m.but or not source in D[1] or q < D[3]: continue
		Empire.V().missions[r].fait = m.fait + 1; if m.fait + 1 < m.but: continue
		Empire.sale(m.prix); Empire.dire("Mission du %s" % R[r].n.to_lower(), "%s : c’est fait. %s." % [m.t, Campagne.eur(m.prix)]); Progression.gang(12.0)

# ───── le gros coup : trois parts, un seul rendez-vous
static func coup() -> Dictionary: var c = Empire.V().coup; return c if c is Dictionary else {}
static func prix_coup() -> float: return roundf(9000.0 * (1.0 + Progression.palier()) * (1.0 + 0.25 * (nombre() - 1)))
static func attendre() -> int: return maxi(0, int(Empire.V().coup_j) - int(Empire.V().jour))
static func proposer() -> Array: return COUPS[(int(Empire.V().jour) / 2) % COUPS.size()]
static func monter() -> bool:
	if coup() or attendre() > 0: return false
	var C := proposer(); var n := 2 + nombre(); Empire.V().coup = {"i": COUPS.find(C), "n": C[0], "ou": C[2], "g": C[3], "d": C[4], "q": C[5], "fin": Empire.temps() + (8.0 if nombre() > 1 else 14.0), "deb": Empire.temps(), "nb": n, "reste": n, "chauffeur": "", "chimiste": "", "bras": "", "prix": prix_coup()}
	Empire.V().coup_j = int(Empire.V().jour) + 2; Empire.dire(C[0], "Tout le monde a sa part. Rendez-vous sur place, avant que l’heure passe.", "ok"); Campagne.garder(); return true
static func fait(r: String) -> void:
	var c := coup(); if c.is_empty() or c[r] != "": return
	c[r] = Reglages.pseudo(); Empire.dire(c.n, "%s : c’est fait, par %s." % [R[r].part, c[r]], "ok"); Campagne.garder()
	if R.keys().all(func(z): return c[z] != ""): _reussi()
static func un_de_moins() -> void: var c := coup(); if c and c.bras == "": c.reste = maxi(0, int(c.reste) - 1); if c.reste == 0: fait("bras")
static func _reussi() -> void:
	var c := coup(); Empire.V().coup = null; Histoire.H().coups = int(Histoire.H().coups) + 1; Empire.sale(c.prix); Bandes.hair(c.g, 15.0); Progression.gang(120.0); Territoire.gagner(Ville.quartier_de(c.ou), 15.0); Empire.dire(c.n, "Trois parts, un seul coup : %s pour le gang." % Campagne.eur(c.prix), "or"); Campagne.garder()
static func heure() -> void:
	var c := coup(); if c and Empire.temps() > float(c.fin): Empire.V().coup = null; Empire.dire(c.n, "Trop tard. Ils ont levé le camp sans nous.", "bad")
static func resume(r: Dictionary) -> void:
	var c := coup(); if c: r.chaud.append("%s : encore %d h" % [c.n, ceili(float(c.fin) - Empire.temps())])
	for z in de(): var m := mission(z); if m.fait < m.but: r.ce_soir.append("%s : %s" % [R[z].n, Operation.petit(m.t)])
