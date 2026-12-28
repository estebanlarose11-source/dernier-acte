class_name Membres extends Bureaux
## Ce qui se passe au clubhouse. Le jour : on entre en visiteur, on parle à l'accueil, au bar, à la boutique ; toucher à quelque chose sous les yeux de quelqu'un, non.
## La nuit : les membres dorment dans leurs suites, un gardien fait sa ronde. Clés du voiturier à la réception : toutes les voitures du parking s'ouvrent. Clé des coffres chez le directeur.
const REFAIT := 6              # jours avant que tout soit remplacé
const VOITURE := 3             # une voiture volée sur le parking est remplacée au bout de trois jours
const JOUR := {"accueil": ["Business_Female_01", "Business_Male_01"], "barman": ["Business_Male_05"], "serveur": ["Business_Female_03"], "vendeur": ["Sports_Male_02"], "membre": ["Business_Male_03", "Business_Female_02", "Male_Adult_08", "Sports_Female_02", "Business_Male_07", "Female_Adult_15", "Sports_Male_03", "Business_Female_04", "Male_Adult_20"]}
static func G() -> Dictionary:
	var V := Empire.V(); if not V.has("golf"): V.golf = {"pris": {}, "fin": 0, "cles": -1, "clef": -1, "ouvert": -1, "partis": {}, "coffres": -1}
	return V.golf
## la voiture de cette place est-elle là ?
static func partie(k) -> bool: return int(G().partis.get(str(k), 0)) > int(Empire.V().jour)
func la(): return jv.piece as Clubhouse if jv.piece is Clubhouse else null
func porte(o: Dictionary, e: float) -> Dictionary:
	if Clubhouse.ouvert(): return JeuVille._a("golf", "Entrer au clubhouse", e, 0.4, jv.noir.bind(jv.entrer_maison.bind(o)))
	if jv.vie.etoiles: return JeuVille._a("golf", "Le clubhouse est fermé. Pas maintenant : la police est dehors", e, 0.3, func(): pass)
	if int(G().ouvert) == nuit_n(): return JeuVille._a("golf", "Retourner dans le clubhouse", e, 0.5, jv.cambrioler.bind(o))
	return JeuVille._a("golf", "Crocheter la porte du clubhouse · alarme, un gardien, des membres qui dorment", e, 6.0 * Progression.duree_serrure() * (1.0 - 0.09 * Campagne.niv("crochets")), func(): G().ouvert = nuit_n(); Progression.gain("serrure"); jv.cambrioler(o))
## le numéro de la nuit : après minuit, c'est encore la même
func nuit_n() -> int: return int(jv.V.jour) - (1 if jv.V.heure < 8.0 else 0)

func entrer(L) -> void:
	var g := G(); gens.clear(); soupcon = 0.0; regard = 0.0; badge = false; rdv = 0.0; prise = 0.0; L.preparer(); ouvert = Clubhouse.ouvert()
	if int(g.fin) <= int(jv.V.jour) and g.pris: g.pris = {}; g.clef = -1; g.cles = -1; g.coffres = -1
	for b in L.butins:
		var r = g.pris.get(str(hash(b.p))); if r == null: continue
		if r is Array: b.obj = {}; for k in r[0]: b.obj[k] = int(r[0][k])
		if r is Array: b.cash = float(r[1])
		else:
			b.pris = true; if b.has("noeud") and is_instance_valid(b.noeud): b.noeud.queue_free()
	if int(g.coffres) >= 0: L.ouvrir_coffres(true)
	var F: Dictionary = jv.coop._fiche_maison(int(jv.bat.get("id", 0))) if jv.coop.actif() else {}
	if F.get("portes", []): L.ouvrir_coffres(true)
	if ouvert:
		var n := {}; for q in L.postes: var M: Array = JOUR[q[0]]; var i := int(n.get(q[0], 0)); n[q[0]] = i + 1; _quelquun(L, M[(i + int(jv.V.jour)) % M.size()], q[1], q[2], q[0], q[3])
	else:
		_etapes.clear(); _long = 0.0
		for i in L.ronde.size(): var a: Vector3 = L.ronde[i]; var z: Vector3 = L.ronde[(i + 1) % L.ronde.size()]; var d := a.distance_to(z); _etapes.append([_long, a, z, d]); _long += d + (4.0 if i % 2 == 0 else 0.0)
		var q := _quelquun(L, ["Security_Male_01", "Security_Female_01"][int(jv.V.jour) % 2], L.ronde[2], 0.0, "gardien", ""); _torche(q); var e := _etape(); q.p = e[0]; q.yaw = e[1]
		if F.get("hs", false): _coucher(q)
	jv.hud.carte("Golf de Montrevel", "Ouvert de 8 h à 20 h" if ouvert else "%d membre%s dorment ici" % [jv.dormeurs.size(), "s" if jv.dormeurs.size() > 1 else ""], "L’accueil à gauche, la boutique à droite, le bar au fond" if ouvert else "Les clés du parking sont derrière la réception, les coffres au bout du couloir de droite")
	if not ouvert and not jv.V.vu.has("golf_n"): jv.V.vu.golf_n = 1; jv.hud.conseil("Marche accroupi : le bruit réveille les membres. Évite la lampe du gardien, ou assomme-le par derrière. Tu peux revenir plusieurs fois dans la nuit si ton sac est plein.", 12.0)
	elif ouvert and not jv.V.vu.has("golf_j"): jv.V.vu.golf_j = 1; jv.hud.conseil("Le jour, visite tranquillement et repère les lieux. Pour jouer, va au départ d’un trou et prends tes clubs. La nuit, tout le monde dort…", 11.0)

func _prive(p: Vector3) -> bool: return p.x < -11.0 and (p.z < Clubhouse.C0 or p.z > Clubhouse.C1) or p.x > 18.0 and p.z > Clubhouse.C1 and p.x < 25.5 or p.x > 22.0 and p.z < Clubhouse.C0
func force_soupcon() -> float:
	if not ouvert: return 1.15 * Acces.couverture(true)
	var fait: bool = jv.act != null and jv.tenu > 0 and (str(jv.act.id).begins_with("butin") or jv.act.id in ["cles", "clef", "coffres"])
	return 0.9 if fait else 0.30 if _prive(jv.j.position - jv.piece.o) else 0.0
func _repere(q: Dictionary) -> void: super._repere(q)
## ce qui a été pris le reste jusqu'au remplacement ; b.obj : ce qui n'a pas tenu dans le sac
func pris(b: Dictionary) -> void:
	var g := G(); if g.pris.is_empty(): g.fin = int(jv.V.jour) + REFAIT
	g.pris[str(hash(b.p))] = 1 if b.pris else [b.obj.duplicate(), b.cash]
func valeur() -> float:   # ce qu'il reste à prendre
	var s := 0.0; var L = la(); if L: for b in L.butins: if not b.get("pris", false): s += b.cash; for k in b.obj: s += Campagne.OBJ[k].v * b.obj[k]
	return s

func actions(p: Vector3, A: Array) -> void:
	var L = la(); var g := G(); var ici := nuit_n()
	var d := func(q: Vector3) -> float: return Vector2(q.x - p.x, q.z - p.z).length()
	if int(g.cles) != ici and d.call(L.pts.cles) < 1.5: A.append(JeuVille._a("cles", "Prendre les clés des voitures du parking", d.call(L.pts.cles) - 0.4, 1.0, _cles))
	if L.fermes():
		if int(g.clef) != ici and d.call(L.pts.clef) < 1.7: A.append(JeuVille._a("clef", "Prendre la clé de la salle des coffres", d.call(L.pts.clef) - 0.5, 1.4, func(): g.clef = nuit_n(); jv.sons.jouer("cles_1"); jv.dire("La clé des coffres. Au bout du couloir, à droite", "or"); jv.garder()))
		if d.call(L.pts.porte_c) < 1.6:
			if int(g.clef) == ici: A.append(JeuVille._a("coffres", "Ouvrir la salle des coffres", d.call(L.pts.porte_c) - 0.3, 1.2, _coffres.bind(false)))
			else: A.append(JeuVille._a("coffres", "Percer la porte des coffres (très bruyant)", d.call(L.pts.porte_c), 20.0 * Progression.duree_serrure(), _coffres.bind(true)))
	for q in gens:
		var e: float = d.call(q.p)
		if q.role == "accueil" and not q.alerte and e < 2.4: A.append(JeuVille._a("golf_accueil", "Parler à l’accueil", e * 0.5, 0.3, func(): jv.ouvrir("golf", "accueil")))
		if q.role == "barman" and not q.alerte and e < 2.9: A.append(JeuVille._a("golf_bar", "Parler au barman", e * 0.5, 0.3, func(): jv.ouvrir("golf", "bar")))
		if q.role == "vendeur" and not q.alerte and e < 2.6: A.append(JeuVille._a("golf_boutique", "Voir les clubs à vendre", e * 0.5, 0.3, func(): jv.ouvrir("golf", "boutique")))
		if q.role != "gardien" or e > 1.7 or q.hs: continue
		if q.alerte or Vector3(sin(q.yaw), 0, cos(q.yaw)).dot((p - q.p) / maxf(e, 0.01)) < 0.25: A.append(JeuVille._a("sonner", "Assommer le gardien", e - 1.0, 0.8 if q.alerte else 0.5, _assommer.bind(q)))
func _cles() -> void: G().cles = nuit_n(); jv.sons.jouer("cles_2"); jv.dire("Les clés du parking : choisis ta voiture", "or"); jv.garder()
func _coffres(force: bool) -> void:
	G().coffres = 1; if G().pris.is_empty(): G().fin = int(jv.V.jour) + REFAIT; G().pris["porte"] = 1
	la().ouvrir_coffres(); jv.sons.jouer("coffre"); Progression.gain("serrure"); if force: jv.bruit += 24.0 * Progression.bruit()
	if jv.coop.actif(): var id := int(jv.bat.id); jv.coop._fiche_maison(id).get_or_add("portes", []).append(0); jv.coop.dit("bureau", [id, "porte", 0])
func recu(quoi: String, i: int) -> void:
	if la() == null: return
	if quoi == "porte": G().coffres = 1; la().ouvrir_coffres()
	else: super.recu(quoi, i)
func objectif() -> Array:
	if ouvert: return [Golf.NOM, "Visite : l’accueil, le bar, la boutique. Repère les lieux pour cette nuit"]
	var g := G(); var L = la(); return [Golf.NOM, "Sors, vite !" if jv.reveil else "Trouve les clés du parking, derrière la réception" if int(g.cles) != nuit_n() else ("Fouille les suites sans bruit. La clé des coffres est chez le directeur" if L.fermes() and int(g.clef) != nuit_n() else "La salle des coffres : au bout du couloir, à droite" if L.fermes() else "Remplis ton sac, puis choisis ta voiture sur le parking")]
