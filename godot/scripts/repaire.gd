class_name Repaire extends Braquage
## La planque : on s'y promène, on prépare, on vend, on améliore. Personne ne tire ici.
func _nouveau(o: Dictionary) -> void:
	super._nouveau(o); S.lieu = "planque"; S.portes = {}; S.ot = []; S.drills = []; S.crew = []; S.pieces = 0
	var d: Array = Carte.d.points[o.get("ou", "depart")]; S.pl.x = float(d[0]); S.pl.y = 0.0; S.pl.z = float(d[2]); S.pl.yaw = float(d[3]); equipe()
## ceux qu'on a engagés traînent dans la planque ; Pixel est toujours à son poste
func equipe() -> void:
	S.crew = []; _pose_("pixel", "Pixel", "Meshy_Female_Pixel", [-7.55, 0, -2.75, -PI / 2], "table"); var P: Dictionary = Carte.d.points; var i := 0
	for m in ["perceur", "conducteur", "tireur", "guetteur"]:
		var id: String = Campagne.C.equipe[m]; if id == "": continue
		var q: Array = P[{"perceur": "v2", "conducteur": "v4", "tireur": "v3", "guetteur": "v5"}[m]]; _pose_(id, Campagne.GENS[id].n, Campagne.GENS[id].mod, q, ["idle", "phone", "idle"][i % 3]); i += 1
	# deux personnes aux ateliers dès que le labo est aménagé, et Nadia au salon quand le club ou l’étage est à toi
	if Domaine.niv("labo") >= 1: _pose_("chimie", "Sélim", "Meshy_Male_Selim", P.t1, "table"); _pose_("jardin", "Rosa", "Meshy_Female_Rosa", P.t2, "table")
	if Nuits.a_moi("rubis") or Nuits.a_moi("hotel"): _pose_("nadia", "Nadia", "Meshy_Female_Nadia", P.nadia, "phone")
func _pose_(id: String, n: String, mod: String, q: Array, an: String) -> void:
	S.crew.append({"id": id, "n": n, "mod": mod, "mod2": mod, "arme": "", "job": "", "x": float(q[0]), "y": 0.0, "z": float(q[2]), "yaw": float(q[3]), "yaw0": float(q[3]), "hp": 100.0, "moral": 70.0, "fat": 0.0, "st": "ok", "an": an, "mv": 0.0, "cart": null, "port": 0, "hit": 0.0})
func t_(dt: float) -> void: S.t += dt
func eff(_c) -> float: return 1.0
func masquable() -> bool: return false
func masquer(_f: bool) -> void: pass
func appeler() -> bool: return false
func crier() -> int: return 0
func bruit() -> void: pass
func pas(dt: float) -> void:
	S.t += dt
	for c in S.crew: if not c.id in ["pixel", "chimie", "jardin"]: var pres := ecart(c, pl) < 2.6; c.yaw = lerp_angle(c.yaw, atan2(pl.x - c.x, pl.z - c.z) if pres else c.yaw0, minf(1, dt * 4))
func actions() -> Array:
	_r = []; var P: Dictionary = Carte.d.points; var C: Dictionary = Campagne.C
	_a("affaires", P.affaires, "Le tableau des affaires", 0.12, 1.7); _a("plan", P.plan, "Préparer le braquage", 0.12, 2.2); _a("equipe", P.equipe, "Choisir l’équipe", 0.12, 1.9); _a("pixel", P.pixel, "Parler à Pixel", 0.12, 2.0)
	_a("telephone", P.telephone, "Appeler le bijoutier" if Campagne.pieces() else "Téléphoner", 0.12, 1.6); _a("argent", P.argent, "Coffre-fort   %s" % Campagne.gros(C.argent), 0.12, 1.4); _a("bijoux", P.bijoux, "Coffre à bijoux   %d / %d" % [Campagne.pieces(), int(Campagne.val("ecrins"))], 0.12, 1.4)
	_a("etabli", P.etabli, "Outils et sacs", 0.12, 2.0); _a("armes", P.armes, "Arsenal", 0.12, 2.1); _a("penderie", P.penderie, "Tenues, masques et talents" if C.points else "Tenues et masques", 0.12, 1.6); _a("voiture", P.voiture, "La voiture", 0.12, 2.2)
	_a("canape", P.canape, "Dormir jusqu’à %s" % Empire.prochain()[1], 0.12, 1.6)
	_a("ville", [7.0, 0, 5.2], "Sortir en ville", 0.5, 1.7)
	_a("reserve", P.reserve, "La réserve : %d doses" % int(Empire.total(Empire.V().drogue)), 0.12, 1.5)
	for i in Plateau.AU_QG.size(): var q: Array = Plateau.AU_QG[i]; _a("conso_%d" % i, [q[1].x, 0, q[1].z], Plateau.MOTS[q[0]], 0.5, 1.35)
	_atelier(P); if Nuits.a_moi("rubis") or Nuits.a_moi("hotel"): _a("rdv", P.nadia, "Prendre rendez-vous avec Nadia", 0.12, 2.2)
	var m := Campagne.manque() if Reseau.role != "invite" else "C’est l’hôte qui donne le départ"; _a("sortie", P.sortie, "Partir%s : " % (" à %d" % Reseau.nb() if Reseau.nb() > 1 else "") + Campagne.LIEUX[C.cible].n if m == "" else m, 0.9 if m == "" else 0.3, 2.3)
	_r.sort_custom(func(a, b): return a.d < b.d); return _r
## les gestes de l'atelier, chacun devant son poste
func _atelier(P: Dictionary) -> void:
	var w := "qg"; var X := Usine.U(w); var mu := Usine.murs_(w).size(); var se := Usine.secs(w)
	if mu: _a("at_couper", P.herbe, "Couper %d plant%s" % [mu, "s" if mu > 1 else ""], 1.6, 2.4)
	elif se: _a("at_arroser", P.herbe, "Arroser", 1.0, 2.4)
	elif Usine.libres(w) and X.mat.herbe >= 1.0: _a("at_planter", P.herbe, "Planter", 1.2, 2.4)
	else: _a("atelier", P.herbe, "La culture : %d plant%s" % [X.bacs.size(), "s" if X.bacs.size() > 1 else ""], 0.12, 2.4)
	for d in ["cocaine", "ecstasy"]:
		var n: String = Empire.DROGUES[d].n.to_lower(); var l := Usine.lot(w, d)
		if Usine.pret(w, d): _a("at_ranger_" + d, P[d], "Ranger le lot : %d %s" % [int(l.g), Empire.DROGUES[d].u], 0.8, 1.9)
		elif Usine.peut_lancer(w, d) == "": _a("at_lancer_" + d, P[d], "Lancer un lot de " + n, 1.8, 1.9)
		else: _a("atelier", P[d], "%s : %s" % [Empire.DROGUES[d].n, "encore %d h" % ceili(l.reste) if l else "il manque des fournitures"], 0.12, 1.9)
func _geste(id: String) -> void:
	var w := "qg"; var d := id.get_slice("_", 2); var pris := 0.0
	match id.get_slice("_", 1):
		"couper": pris = Usine.recolter(w, 0.75); info("%d g rangés dans la réserve" % int(pris) if pris > 0 else "La réserve est pleine", "ok" if pris > 0 else "bad")
		"arroser": Usine.arroser(w); info("Tout le monde a bu", "ok")
		"planter": info("%d plants en terre" % Usine.planter(w), "ok")
		"lancer": pris = Usine.lancer(w, d, 0.75); info("C’est parti pour %d h" % int(Usine.COTES[d].h) if pris > 0 else Usine.peut_lancer(w, d), "ok" if pris > 0 else "bad")
		"ranger": pris = Usine.ramasser(w, d); info("%d %s dans la réserve" % [int(pris), Empire.DROGUES[d].u] if pris > 0 else "La réserve est pleine", "ok" if pris > 0 else "bad")
func faire(id: String) -> void:
	if id.begins_with("at_"): _geste(id)
	else: E("bureau", id)
func objectifs() -> Array:
	var C: Dictionary = Campagne.C; var r := []; var a := func(t: String, o, sec := false): r.append({"t": t, "ok": bool(o), "sec": sec})
	var e := Conseils.maintenant() if Conseils.actif() else ""; if e: a.call(Conseils.E[e][0], false)
	if C.casses == 0 and C.rates == 0:
		a.call("Regarder le plan au mur et choisir comment entrer", C.vu.has("plan")); a.call("Saluer Pixel, à ses écrans", C.vu.has("pixel"), true); a.call("Partir par le garage", false); return r
	var m := Campagne.manque(); var pi := Campagne.pieces(); var di := Campagne.marchandises()
	if pi and Campagne.vendable("montres"): a.call("Appeler le bijoutier : %d pièce%s à vendre" % [pi, "s" if pi > 1 else ""], false)
	if di: a.call("Vendre les marchandises au téléphone", false, true)
	if C.points: a.call("Placer %d point%s de talent (tableau du plan ou penderie)" % [C.points, "s" if C.points > 1 else ""], false)
	var b := conseil(); if b != "": a.call("Améliorer : " + b, false, pi > 0)
	a.call("Partir : " + Campagne.LIEUX[C.cible].n if m == "" else m, false); return r
static func conseil() -> String:   # l'amélioration la moins chère qu'on peut s'offrir
	var b := ""; var p := 1e12
	for k in Campagne.AM: var q: float = Campagne.prix(k); if q > 0 and q <= Campagne.C.argent and q < p: p = q; b = "%s (%s)" % [Campagne.AM[k].n.to_lower(), Campagne.eur(q)]
	return b
func reperes() -> Array:
	var P: Dictionary = Carte.d.points; var r := []
	for q in [["ville", "Sortir en ville", [7.0, 0, 5.9], 1.9], ["affaires", "Les affaires", [-1.7, 0, -5.6], 3.75], ["reserve", "Réserve", [-19.6, 0, 0], 2.0], ["herbe", "Culture", [-12.3, 0, 2.2], 1.9], ["labo", "Labo", [-16.6, 0, -3.2], 1.9], ["canape", "Dormir", [-8.3, 0, 9.3], 1.3], ["plan", "Le plan", [4.7, 0, -2.95], 3.05], ["equipe", "L’équipe", [3.05, 0, -5.6], 2.95], ["pixel", "Pixel", [-8.4, 0, -3.0], 2.0], ["telephone", "Téléphone", [-0.42, 0, 5.6], 1.3], ["argent", "Argent", [1.68, 0, 11.6], 2.0], ["bijoux", "Bijoux", [3.72, 0, 11.6], 2.0], ["etabli", "Établi", [12.4, 0, -1.4], 1.6], ["armes", "Arsenal", [10.7, 0, -5.7], 2.4], ["penderie", "Penderie", [-4.2, 0, 5.4], 1.5], ["voiture", "Voiture", [9.6, 0, -0.6], 1.7], ["sortie", "Sortir", P.sortie, 2.2]]:
		if q[0] != "sortie" and Vector2(q[2][0] - S.pl.x, q[2][2] - S.pl.z).length() > 7.0: continue   # de près seulement : sinon l’écran se couvre de noms
		r.append([q[2], q[1], "or" if q[0] in ["plan", "sortie"] else "clair", q[3]])
	return r
