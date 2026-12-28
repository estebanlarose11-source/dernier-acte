class_name Soir extends Node
## Ce qu'on fait à l'étage du casino et au Rubis : entrer, sortir, parler à l'équipe, vider le coffre, raccompagner un client. Règles : nuits.gd, décor : nocturne.gd.
var jv: JeuVille
func _init(v: JeuVille) -> void: jv = v; name = "Soir"
func S() -> Nocturne: return jv.piece as Nocturne
func _ready() -> void: Nuits.placer(jv.ville)
func porte(e: float) -> Dictionary:
	if not Nuits.a_moi("rubis"): return JeuVille._a("rubis", "Club à vendre : %s" % Campagne.eur(Nuits.prix("rubis")), e, 0.35, func(): jv.ouvrir("nuit_vente", "rubis"))
	return JeuVille._a("rubis", "Entrer au Rubis", e, 0.4, entrer.bind("rubis"))
func ascenseur(e: float) -> Dictionary:
	if not Nuits.a_moi("hotel"): return JeuVille._a("etage", "Le dernier étage est à vendre : %s" % Campagne.eur(Nuits.L.hotel.prix), e, 0.35, func(): jv.ouvrir("nuit_vente", "hotel"))
	return JeuVille._a("etage", "Monter à l’étage", e, 0.4, entrer.bind("hotel"))
func entrer(k: String) -> void:
	if jv.vie.etoiles: jv.dire("Pas avec la police aux trousses", "bad"); return
	jv.noir(func(): _entree(k))
func _entree(k: String) -> void:
	if jv.piece: jv.jetons.lever(); jv.piece.queue_free(); jv.piece = null
	jv.bat = jv.ville.lieux["casino" if k == "hotel" else "rubis"]; var n := Nocturne.new(k); jv._dedans(n, n.pts.entree, PI); var X := Nuits.N(k)
	jv.hud.carte(Nuits.L[k].n, ("%d ce soir" % Nuits.ce_soir(k).size()) if Nuits.ouvert(k) else ("Fermé par la police" if int(X.ferme) > int(jv.V.jour) else "Ouvre à %d h" % int(Nuits.L[k].de)), Nuits.ambiance(k))
	if not jv.V.vu.has("nuits"): jv.V.vu.nuits = 1; jv.hud.conseil("Parle à %s pour accueillir du monde, régler ta part et améliorer la maison. Une part trop grosse, et tout le monde s’en va." % Nuits.L[k].gerant, 10.0)
func rebatir() -> void:   # après un changement de décor : la même salle, refaite autour de toi
	if not jv.piece is Nocturne: return
	var k := S().k; var p: Vector3 = jv.j.position - S().o; S().queue_free(); jv.piece = null; var y: float = jv.j.lacet; jv._dedans(Nocturne.new(k), p, y)
func sortir() -> void:
	if S().k == "hotel" and Sorties.ouvert("casino", jv.V.heure) and not jv.jetons.interdit(): jv.noir(func(): S().queue_free(); jv.piece = null; jv.jetons._entree(); jv.j.poser(jv.piece.o + jv.piece.pts.ascenseur + Vector3(0, 0, 1.2), 0.0)); return
	jv.sortir()
func actions(p: Vector3) -> Array:
	var c := S(); var k := c.k; var q := p - c.o; var L := []; var a := func(id: String, t: String, ou: Vector3, r: float, dur: float, f: Callable): var e := Vector2(q.x - ou.x, q.z - ou.z).length(); if e < r: L.append(JeuVille._a(id, t, e, dur, f))
	if k == "rubis":
		if c.salon_prive >= 0:
			var retour: Vector3 = Nocturne.CENTRES[c.salon_prive] + Vector3(0, 0, 3.68)
			a.call("retour_rubis", "Retourner au Rubis", retour, 1.65, 0.3, _retour)
			return L
		if Nuits.ouvert(k):
			for i in 2:
				var titre := "Danse privée · %s · %s" % [Nocturne.TITRES[i], Campagne.eur(Nocturne.TARIFS[i])]
				if c.disponible().is_empty(): titre = "Aucune danseuse disponible"
				a.call("salon_%d" % i, titre, Nocturne.PRIVEE[i], 1.6, 0.6, _reserver.bind(i, c))
	a.call("sortie", "Reprendre l’ascenseur" if k == "hotel" else "Sortir", c.pts.sortie, 1.9, 0.4, sortir); a.call("gerant", "Parler à " + Nuits.L[k].gerant, c.pts.gerant, 2.0, 0.25, func(): jv.ouvrir("nuits", k))
	var X := Nuits.N(k); a.call("coffre", "Vider le coffre : %s" % Campagne.eur(X.caisse) if X.caisse >= 1 else "Le coffre est vide", c.pts.coffre, 1.6, 0.8, vider)
	if Nuits.ouvert(k): a.call("bar", "Prendre un verre", c.pts.bar, 2.2, 0.3, verre)
	if c.client != null: a.call("client", "S’occuper du client", c.client.p, 2.2, 0.2, func(): jv.ouvrir("nuit_client", k))
	for id in c.equipe: var e: Dictionary = c.equipe[id]; if e.libre and not e.has("va"): a.call("gens_" + str(id), "Parler à " + Nuits.gens(k)[id].n, e.p, 1.9, 0.2, func(): jv.ouvrir("nuit_gens", [k, id])) if Nuits.gens(k).has(id) else null
	return L
func _reserver(i: int, c: Nocturne) -> void:
	if not is_instance_valid(c) or jv.piece != c or c.k != "rubis" or c.salon_prive >= 0: return
	if not Nuits.ouvert("rubis") or jv.j.position.distance_to(c.o + Nocturne.PRIVEE[i]) > 2.5: return
	var e := c.disponible()
	if e.is_empty():
		jv.dire("Aucune danseuse disponible", "aide")
		return
	if not Empire.payer(Nocturne.TARIFS[i], false, "sale"):
		jv.dire("Tu n’as pas assez d’argent", "bad")
		return
	c.salon_prive = i
	c.invite = e
	c.retour = e.p
	e.libre = false
	var centre: Vector3 = Nocturne.CENTRES[i]
	c.deplacer_artiste(e, centre + Vector3(0, 0.3, -1.35), 0.0)
	jv.j.poser(c.o + centre + Vector3(0, 0, 1.4), PI)
	jv.sons.jouer("porte")

func _retour() -> void:
	var c := S()
	if not c or c.salon_prive < 0: return
	var i := c.salon_prive
	if not c.invite.is_empty():
		c.invite.libre = true
		c.deplacer_artiste(c.invite, c.retour, c.invite.yaw)
	c.invite = {}
	c.salon_prive = -1
	jv.j.poser(c.o + Nocturne.PRIVEE[i] + Vector3(0, 0, -1.85), PI)
	jv.sons.jouer("porte")

func vider() -> void:
	var x := Nuits.vider(S().k); if x >= 1: jv.sons.jouer("billets"); jv.dire("+ %s" % Campagne.eur(x), "or")
	else: jv.dire("Rien à prendre pour l’instant" if Nuits.N(S().k).caisse < 1 else "Plus de place dans ton coffre-fort", "aide")
func verre() -> void: jv.sons.jouer("verre"); jv.sorties.ivre += 1.0; jv.V.sante = minf(100.0, jv.V.sante + 6.0); jv.dire("La maison régale, patron", "or")
func objectif() -> Array:
	var c := S(); var k := c.k; var X := Nuits.N(k); var n := Nuits.gens(k).size()
	if c.salon_prive >= 0: return [Nocturne.TITRES[c.salon_prive], "Rejoins la porte pour retourner au Rubis"]
	return [Nuits.L[k].n, "Un client fait des histoires : va le voir" if c.client != null else ("Parle à %s : il te faut du monde" % Nuits.L[k].gerant if n == 0 else ("%s dans le coffre" % Campagne.eur(X.caisse) if X.caisse >= 1 else ("Tout le monde est au travail" if Nuits.ouvert(k) else "Ouvre à %d h" % int(Nuits.L[k].de))))]
func reperes() -> Array:
	var c := S(); var L := []
	if c.salon_prive >= 0: return [[c.o + Nocturne.CENTRES[c.salon_prive] + Vector3(0, 2, 3.6), "Retour", Color.WHITE]]
	if c.k == "rubis" and Nuits.ouvert(c.k):
		for i in 2: L.append([c.o + Nocturne.PRIVEE[i] + Vector3.UP * 2.9, Nocturne.TITRES[i], Color.WHITE])
	if c.client != null: L.append([c.o + c.client.p + Vector3.UP * 2.1, "", Hud.ROUGE.lightened(0.3)])
	return L
