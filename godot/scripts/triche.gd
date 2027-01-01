class_name Triche extends RefCounted
## Le « mode menu » : tout ce qui permet de découvrir le jeu sans passer par l'histoire. Ouvert à tout le monde à plusieurs : ce qui ne touche que moi est libre, le reste appartient à l'hôte, qui peut en donner le droit (GENRE, accord, demande). L'écran est dans PanneauHote (F10).
## Les pouvoirs durent jusqu'à ce qu'on ferme le jeu ; l'argent, les armes et les biens restent dans la partie.
static var invincible := false
static var paix := false       # la police ne cherche jamais
static var balles := false     # chargeur sans fin
static var vite := false       # courir deux fois plus vite, sans fatigue
const SANS := ["taxi", "ambulance", "pompier", "voiturette", "helico"]
const POUVOIRS := [["invincible", "Invincible"], ["paix", "Jamais recherché"], ["balles", "Balles sans fin"], ["vite", "Courir très vite"]]
const ENDROITS := [["planque", "Le QG"], ["casino", "Le casino"], ["armurerie", "Une armurerie"], ["vetements", "Un magasin de vêtements"], ["concession", "La concession auto"], ["rubis", "Le Rubis"], ["trottoir", "Les rencontres de nuit"], ["neon", "La boîte Néon"], ["golf", "Le golf"], ["aeroport", "L’aéroport"], ["prison", "Devant la prison"], ["hopital", "L’hôpital"], ["police", "Le commissariat"], ["sommet", "Le sommet de la montagne"], ["n_chasse", "Le camp de chasse"], ["n_mas", "Une ferme"], ["n_herbe1", "Une plantation cachée"], ["n_depot1", "Un entrepôt caché"], ["n_epave", "L’avion tombé"], ["quai", "Le quai, pour pêcher"], ["port", "Le port"], ["bijouterie", "La bijouterie"], ["banque", "La grande banque"], ["souveraine", "La Banque Souveraine"], ["raffinerie", "La raffinerie d’or"], ["r_loups", "Chez les Loups du Canal"], ["r_freres", "Chez la Fratrie"], ["r_cercle", "Chez le Cercle"], ["galerie", "Le musée"], ["yacht", "Le yacht"], ["train", "La gare et le postal"], ["p_hangar", "Le grand hangar"], ["p_siege", "Le siège"], ["arret", "Mon prochain arrêt de livraison"], ["gps", "Mon repère sur la carte"]]
## Une ligne : [ce qu'on lit, ce qu'on fait, l'explication en bas]. « page:x » ouvre une page, « o:x » est un interrupteur (Bazar.O), « c:x » un réglage à crans (Bazar.C), « pouvoir:x » un pouvoir, « - » un titre.
const P := {
	"Mode menu": [["Pour moi", "-"], ["Moi", "page:Moi"], ["Armes", "page:Armes"], ["Véhicules", "page:Véhicules"], ["Aller à", "page:Aller à"], ["La police", "page:La police"], ["Mes amis", "page:Mes amis"], ["Pour toute la partie", "-"], ["Production et QG", "page:Production et QG"], ["La ville", "page:La ville"], ["Modes de jeu", "page:Modes de jeu"], ["Argent", "page:Argent"], ["Mes biens", "page:Mes biens"], ["Gang et histoire", "page:Gang et histoire"], ["Le menu", "-"], ["Couleur du menu", "couleur"], ["Tout remettre normal", "normal", "Coupe tous les pouvoirs et tous les effets."]],
	"Production et QG": [["Atelier", "-"], ["Graines et fournitures partout", "fournitures", "Toutes les graines et la matière, dans chaque atelier à toi."], ["Tout est mûr, tout est prêt", "murir", "Chaque pot et chaque lot est fini : il n’y a plus qu’à récolter."], ["Faire tourner 6 heures", "tourner", "Les ateliers seulement, sans toucher à l’horloge."], ["Remplir les stocks", "stock"], ["Le QG", "-"], ["Palier suivant", "palier", "Le QG refait, puis le grand hangar, puis le siège. Rien de ce que tu as n’est perdu."], ["Tous les paliers", "paliers"], ["Une flotte de chauffeurs", "flotte", "Ils remplissent tes points de vente chaque matin."], ["L’usine, tout installée", "usine"]],
	"Moi": [["Invincible", "pouvoir:invincible"], ["Santé et gilet à fond", "soin"], ["Courir très vite", "pouvoir:vite", "Deux fois plus vite, sans fatigue."], ["Super saut", "o:saut", "Espace pour sauter par-dessus les voitures."], ["Voler", "o:vole", "Avance en regardant où tu veux aller. Maj : plus vite."], ["Ma taille", "c:taille"], ["Semer des billets", "o:sillage"], ["Me catapulter", "fusee"], ["Remplir mon sac", "sac", "Un peu de tout, champignons compris."], ["Visions", "visions", "Comme avec des champignons, sans rien manger. Toi seul les vois."], ["Visions douces", "douces", "Deux fois moins fortes, si l’écran te gêne."], ["Tous les vêtements", "habits"], ["Tenues et masques de braquage", "tenues"], ["Toutes les montres", "montres"]],
	"Armes": [["Toutes les armes", "armes"], ["Accessoires au maximum", "mods"], ["Le plein de balles", "balles_"], ["Balles sans fin", "pouvoir:balles"], ["Balles explosives", "o:explose"], ["Le fusil tire des voitures", "o:canon", "Oui, de vraies voitures."], ["Balles coup de poing", "o:poing", "Les gens s’envolent."], ["Fumigènes, brouilleurs, charges", "conso"]],
	"Véhicules": [["Réparer ma voiture", "reparer"], ["Moteur", "c:turbo"], ["Nitro sans fin", "o:nitro"], ["Indestructible", "o:solide"], ["Sauter avec Espace", "o:bond"], ["Peinture arc-en-ciel", "o:arc"], ["Toutes les voitures à moi", "autos"], ["Faire venir une voiture", "page:Voitures"], ["Faire venir une moto", "page:Motos"], ["Avions et hélicoptère", "page:Dans les airs"], ["Bus, engins, secours", "page:Engins"]],
	"La ville": [["Le ciel", "c:ciel"], ["L’heure", "page:L’heure"], ["Vitesse du jeu", "c:temps", "Seulement quand tu joues seul."], ["Gravité de la lune", "o:lune", "Pour toi, les voitures et tes amis."], ["Toute la ville danse", "o:danse"], ["Quelle danse", "c:danses"], ["Taille des gens", "c:gens"], ["Il pleut des billets", "o:fric", "Et ils sont vrais : 150 € par seconde."], ["Il pleut des voitures", "o:autos"], ["Tout le monde t’en veut", "o:colere"], ["Une alerte tout de suite", "alerte", "L’empire est attaqué : il faut déjà tenir quelque chose."], ["Un adjoint tout de suite", "adjoint"], ["Tout faire sauter autour de moi", "boum"]],
	"La police": [["Jamais recherché", "pouvoir:paix"], ["Étoiles", "etoiles"], ["Semer la police", "semer", "Ceux qui te cherchent, toi."], ["Oublier la chaleur et le casier", "chaleur", "Pour tout le gang."], ["Aller en prison", "prison"], ["Sortir de prison", "libre"]],
	"L’heure": [["Arrêter l’horloge", "o:fige"], ["Matin, 8 h", "heure:8"], ["Midi", "heure:12"], ["Soir, 19 h", "heure:19"], ["Nuit, 23 h", "heure:23"], ["Avancer de 6 heures", "avance"]],
	"Argent": [["+ 10 000 €", "argent:10000"], ["+ 100 000 €", "argent:100000"], ["+ 1 million", "argent:1000000"], ["+ 100 millions", "argent:100000000"], ["+ 1 million d’argent propre", "propre:1000000"], ["Remettre à zéro", "zero"]],
	"Mes biens": [["Acheter le QG", "planque"], ["QG et matériel au maximum", "materiel"], ["Tous les logements", "logements"], ["Tous les garages", "garages"], ["Tous les commerces", "commerces"], ["Hôtel du casino et Rubis", "nuits"], ["L’usine, tout installée", "usine"]],
	"Gang et histoire": [["+ 500 d’expérience", "xp:500"], ["Dernier palier : tout est ouvert", "xp:99999"], ["Toutes les spécialités au maximum", "special"], ["+ 20 points de talent", "talents"], ["Histoire : chapitre suivant", "chapitre"], ["Copier la campagne à partager", "export"], ["Faire une copie de secours", "copie"]],
	"Modes de jeu": [], "Droits de mes amis": [], "Mes amis": [], "Aller à": [], "Voitures": [], "Motos": [], "Dans les airs": [], "Engins": []}
# ───── à plusieurs : qui a le droit de quoi. L'hôte vérifie toujours lui-même, un ami ne fait que demander.
const DROITS := ["Fermé", "Pour lui seulement", "Tout, comme moi"]
const CHEZ_LUI := ["argent", "zero", "talents", "boum"]            # permis par l'hôte, mais c'est à celui qui demande que ça arrive
const LIBRE := ["page", "couleur", "rien", "normal", "pouvoir", "soin", "armes", "mods", "balles_", "conso", "tenues", "habits", "autos", "reparer", "auto", "aller", "fusee", "etoiles", "semer", "prison", "libre", "sac", "visions", "douces", "-"]
const SEUL := ["export", "copie", "droit", "ami"]                  # jamais prêté
const HOTE := ["propre", "planque", "materiel", "logements", "garages", "commerces", "nuits", "usine", "montres", "stock", "xp", "special", "chapitre", "chaleur", "heure", "avance", "alerte", "adjoint", "folie", "fournitures", "murir", "tourner", "palier", "paliers", "flotte"]
static var pour := 0          # hôte : le numéro de l'ami pour qui on agit en ce moment
## « moi » (libre), « permis » (accord de l'hôte, puis chez soi), « hote » (accord, puis chez l'hôte), « seul » (jamais) ; vide : inconnu
static func genre(ordre: String) -> String:
	var k := ordre.get_slice(":", 0); var x := ordre.get_slice(":", 1) if ":" in ordre else ""
	if k == "o": return "" if not Bazar.O.has(x) else ("hote" if Bazar.O[x][1] or x == "fige" else "moi")
	if k == "c": return "" if not Bazar.C.has(x) else ("hote" if Bazar.C[x][2] else "moi")
	if k == "ami" and ordre.get_slice(":", 2) in ["voir", "auto"]: return "moi"
	return "moi" if k in LIBRE else ("permis" if k in CHEZ_LUI else ("seul" if k in SEUL else ("hote" if k in HOTE else "")))
static func permis(ordre: String) -> bool: return Reseau.role != "invite" or genre(ordre) == "moi" or Reseau.droit >= 2 and genre(ordre) != "seul"
## chez l'hôte : un ami demande quelque chose. Rend [ce qu'il lit, l'ordre à faire chez lui ou ""]
static func demande(i: int, ordre: String) -> Array:
	var g := genre(ordre); if Reseau.droit_de(i) < 2 or not g in ["hote", "permis"] or ordre.length() > 40: return ["L’hôte ne t’a pas donné ce droit.", ""]
	if g == "permis": return ["", ordre]
	pour = i; var r := faire(ordre, PanneauHote.ville()); pour = 0
	if r == "Seulement en ville : sors du QG.": r = "L’hôte doit être en ville pour ça."
	else: Reseau.mot("%s : %s" % [Reseau.nom_de(i), nom(ordre)], "ok")
	return [r, ""]
static func nom(ordre: String) -> String:
	for p in P: for l in P[p]: if l[1] == ordre: return l[0]
	var k := ordre.get_slice(":", 0); var x := ordre.get_slice(":", 1); return Bazar.C[x][0] if k == "c" and Bazar.C.has(x) else (Folies.T[x][0] if k == "folie" and Folies.T.has(x) else "mode menu")
static func liste(p: String, jv: JeuVille = null) -> Array:
	match p:
		"Mode menu" when Reseau.role == "hote": return P[p] + [["Droits de mes amis", "page:Droits de mes amis", "Ce que chacun a le droit de faire avec ce menu."]]
		"Droits de mes amis":
			var L := Reseau.amis.values().map(func(a): return [str(a.n), "droit:%d" % a.i, "Fermé : pas de menu. Pour lui seulement : ses pouvoirs, ses armes, ses voitures. Tout : aussi l’argent, la ville et les biens du gang."])
			return L + [["Ceux qui arriveront", "droit:0", "Ce qu’un ami peut faire en arrivant."]]
		"Aller à": return ENDROITS.map(func(q): return [q[1], "aller:" + q[0]])
		"Voitures": return modeles().filter(func(k): return not Auto.POSTE.has(k)).map(_vient)
		"Motos": return modeles().filter(func(k): return Auto.POSTE.has(k)).map(_vient)
		"Dans les airs": return [["Hélicoptère", "auto:helico"]] + Engins.TOUS.filter(func(k): return k in Engins.AVIONS).map(_vient)
		"Engins": return ["ambulance", "pompier", "taxi"].map(_vient) + Engins.TOUS.filter(func(k): return not k in Engins.AVIONS).map(_vient)
		"Modes de jeu":
			var R := Folies.records(); var r := Folies.T.keys().map(func(k): return [Folies.T[k][0], "folie:" + k, Folies.T[k][1] + (" Record : %d %s." % [int(R[k]), Folies.T[k][3]] if R.has(k) else "")])
			if jv and jv.bazar.folies.k: r.push_front(["Arrêter le mode en cours", "folie:"])
			return r
		"Mes amis":
			if jv == null or not jv.coop.actif() or jv.coop.A.is_empty(): return [["Personne avec toi pour l’instant", "rien", "Invite tes amis depuis le menu principal : tu pourras les faire venir, sauter, voler…"]]
			var L := []; for i in jv.coop.A: L.append([jv.coop.nom(i), "page:ami %d" % i])
			return L
	if p.begins_with("ami ") and Reseau.role == "invite": var i := p.get_slice(" ", 1); return [["Aller le voir", "ami:%s:voir" % i], ["Lui offrir une voiture", "ami:%s:auto" % i]]
	if p.begins_with("ami "): var i := p.get_slice(" ", 1); return [["Le faire venir ici", "ami:%s:viens" % i], ["Aller le voir", "ami:%s:voir" % i], ["Le soigner", "ami:%s:soin" % i], ["Lui offrir une voiture", "ami:%s:auto" % i], ["Lui donner toutes les armes", "ami:%s:armes" % i], ["Le rendre invincible", "ami:%s:invincible:1" % i], ["Plus invincible", "ami:%s:invincible:0" % i], ["Super saut", "ami:%s:saut:1" % i], ["Plus de super saut", "ami:%s:saut:0" % i], ["Il court très vite", "ami:%s:vite:1" % i], ["Il court normalement", "ami:%s:vite:0" % i], ["Le catapulter", "ami:%s:fusee" % i, "Il décolle. Il ne se fera pas mal."]]
	return P.get(p, [])
static func _vient(k: String) -> Array: return [Auto.CAT[k][0], "auto:" + k]
## tout ce qui a deux états ou des crans se lit ici : null si la ligne est un simple bouton
static func etat(ordre: String, jv: JeuVille) -> Variant:
	var k := ordre.get_slice(":", 0); var x := ordre.get_slice(":", 1)
	match k:
		"pouvoir": return pouvoir(x)
		"o": return Bazar.a(x)
		"c": return Bazar.C[x][1][Bazar.c(x)]
		"droit": return DROITS[Reseau.droit_de(int(x))]
		"visions": return Conso.a("champi")
		"douces": return bool(Reglages.v.get("visions_douces", false))
		"etoiles": return "★".repeat(jv.vie.etoiles) if jv and jv.vie.etoiles else "aucune"
	return null
static func modeles() -> Array: var K := Auto.CAT.keys().filter(func(k): return Auto.CAT[k][5] < 9 and not k in SANS and not Engins.est(k)); K.sort_custom(func(a, b): return Auto.CAT[a][1] > Auto.CAT[b][1]); return K
static func pouvoir(k: String) -> bool: return {"invincible": invincible, "paix": paix, "balles": balles, "vite": vite}[k]
static func basculer(k: String) -> void:
	match k:
		"invincible": invincible = not invincible
		"paix": paix = not paix
		"balles": balles = not balles
		"vite": vite = not vite

static func faire(ordre: String, jv: JeuVille, accord := false) -> String:   # accord : l'hôte vient de dire oui
	if Reseau.role == "invite" and not accord and genre(ordre) != "moi":
		if not permis(ordre): return "Réservé à l’hôte : il peut te donner le droit dans son mode menu, « Droits de mes amis »." if genre(ordre) != "seul" else "Seul l’hôte peut faire ça."
		Reseau.gang.envoyer(0, "menu", [ordre]); return "Demandé à l’hôte…"
	var k := ordre.get_slice(":", 0); var x := ordre.get_slice(":", 1) if ":" in ordre else ""; var V := Empire.V(); var C: Dictionary = Campagne.C; var r := "Fait."
	match k:
		"o", "c", "normal", "fusee", "boum", "folie", "ami", "etoiles":
			if jv == null: return "Seulement en ville : sors du QG."
			return _bazar(k, x, ordre, jv)
		"rien", "-": return ""
		"droit":
			var i := int(x); var y := ordre.get_slice(":", 2) if ordre.count(":") > 1 else "+"; Reseau.donner_droit(i, posmod(Reseau.droit_de(i) + (-1 if y == "-" else 1), 3)); return ""
		"sac": for d in Empire.DROGUES: Empire.melanger(V.sac, d, {"herbe": 40.0, "cocaine": 15.0, "ecstasy": 20.0}.get(d, 10.0), 0.75)
		"visions":
			if Conso.a("champi"): Conso.E.erase("champi"); r = "Tu redescends."
			else: Conso.E.champi = 120.0; r = "Regarde les murs…"
		"douces": Reglages.v.visions_douces = not bool(Reglages.v.get("visions_douces", false)); Reglages.garder(); return ""
		"semer": if jv: jv.vie.calmer(); r = "Plus personne ne te cherche."
		"fournitures":
			for w in Usine.SITES:
				if not Usine.a_moi(w): continue
				var M: Dictionary = Usine.U(w).mat; for z in Souches.H: M[Souches.mat(z)] = maxf(40.0, float(M.get(Souches.mat(z), 0.0)))
				for z in ["cocaine", "ecstasy"]: M[z] = maxf(20.0 if w == "labo" else 2000.0, float(M.get(z, 0.0)))
			r = "Il y a de quoi faire partout."
		"murir":
			for w in Usine.SITES: for b in Usine.bacs(w).values(): b.t = 1.0; b.eau = 1.0
			for w in Usine.SITES: for l in Usine.U(w).lots.values(): l.etp = Souches.NB; l.reste = 0.0; l.att = 0
			r = "Va récolter."
		"tourner": for i in 6: Usine.heure()
		"palier", "paliers":
			V.planque = true; if k == "palier" and Palier.niv() >= 4: return "Tu as déjà tout."
			Palier.P().niv = 4 if k == "paliers" else Palier.niv() + 1; for n in Palier.SITE: if Palier.niv() >= n: Usine.U(Palier.SITE[n]).a_moi = true
			r = Palier.N[Palier.niv()].n + " : c’est à toi."
		"flotte": Palier.P().auto = 3; r = "Ils partent demain matin."
		"argent": C.argent += float(x); r = "Tu as " + Campagne.gros(C.argent)
		"propre": V.propre += float(x); r = "Argent propre : " + Campagne.gros(V.propre)
		"zero": C.argent = 0.0; V.propre = 0.0; r = "Plus un sou."
		"pouvoir":
			basculer(x); if x == "paix" and paix and jv: jv.vie.calmer()
			r = "Activé jusqu’à la fermeture du jeu." if pouvoir(x) else "Coupé."
		"armes":
			for a in Campagne.ARSENAL: if not a in C.armes: C.armes.append(a)
			if C.prises.size() < 2: C.prises = ["m4a1", "spas12"]
			_armes(jv); r = "Toutes les armes sont à toi. Touches 1, 2 et 3 dans la rue ; on choisit lesquelles chez l’armurier ou au QG."
		"mods":
			for a in C.armes: C.mods[a] = 3
			_armes(jv)
		"balles_": V.mun = {}; _armes(jv)
		"conso": for q in Campagne.CONSO: C.conso[q] = Campagne.CONSO[q].max
		"soin":
			V.sante = 100.0; V.gilet = 100.0; if jv and jv.a_terre: jv.relever("Le mode menu"); V.sante = 100.0
		"tenues":
			for t in Tenues.TENUES: if not t in C.tenues: C.tenues.append(t)
			for t in Tenues.MASQUES: if not t in C.masques: C.masques.append(t)
		"autos":
			var A: Array = V.garage.map(func(q): return q.m); var n := 0
			for m in modeles(): if not m in A: V.garage.append({"m": m, "c": Auto.TEINTES[randi() % Auto.TEINTES.size()], "etat": 1.0, "ou": Garages.ou_libre()}); n += 1
			r = "%d véhicules de plus. Téléphone, « Garage » : choisis celui qui t’attend." % n if n else "Tu les as déjà tous."
		"reparer":
			if jv == null: return "Seulement en ville."
			var a: Auto = jv.auto if jv.auto else (jv.mienne if is_instance_valid(jv.mienne) else null); if a == null: return "Monte dans une voiture d’abord."
			a.reparer(); a.etat = 1.0; r = "Comme neuve."
		"auto": return _venir(x, jv)
		"planque": V.planque = true; r = "Le QG est à toi : P sur la carte."
		"materiel":
			V.planque = true; for q in Campagne.AM: C.niv[q] = Campagne.AM[q].lv.size() - 1
			for q in Domaine.S: V.domaine[q] = 3
			V.reserve = Empire.RESERVE.size() - 1
		"logements":
			for q in Immo.BIENS: if not Immo.B(q).a_moi: Immo.B(q).a_moi = true; Immo.B(q).achat_j = int(V.jour); Styles.poser(q, Styles.CHOIX[q][-1])
			r = "Six logements, avec leur plus bel intérieur. Les adresses sont sur la carte."
		"garages": for q in Garages.G: V.garages[q] = true
		"commerces": for q in Empire.COMMERCES: V.commerces[q].a_moi = true
		"nuits": for q in Nuits.L: Nuits.N(q).a_moi = true
		"usine":
			var U := Usine.U("usine"); U.a_moi = true; U.merge({"herbe": 3, "cocaine": 3, "ecstasy": 3}, true)
			U.reserve = Usine.RESERVE.size() - 1; U.filtre = Usine.FILTRE.size() - 1
		"montres": for q in Montres.M: Montres.C()[q] = maxi(1, int(Montres.C().get(q, 0)))
		"habits": for i in Habits.TABLES.size(): for q in Habits.TABLES[i]: Habits.a_moi()["%s_%s" % [Habits.SORTES[i], q]] = 1
		"stock":
			for d in Empire.DROGUES: Empire.melanger(V.drogue, d, clampf(Empire.place() - Empire.total(V.drogue), 0, 400), 0.8)
			for p in Empire.POINTS: if V.points[p].equipe: for d in Empire.POINTS[p].gout: Empire.melanger(V.points[p].stock, d, 200, 0.75)
		"xp": Progression.gang(minf(float(x), maxf(500.0, 7000.0 - float(C.xp)))); r = "Palier : %s" % Progression.titre()
		"special":
			for b in Progression.BRANCHES: Progression.perso(b, 1500.0, Reseau.nom_de(pour) if pour else "")
			for b in ["m_herbe", "m_cocaine", "m_ecstasy"]: Progression.perso(b, 1500.0, Reseau.nom_de(pour) if pour else "")
		"talents": C.points += 20; r = "%d points à placer, page Réputation du QG." % int(C.points)
		"chapitre":
			var s := Missions.suivante(); var H := Histoire.H()
			if s: for q in s.get("choix", []).slice(0, 1): Missions.decider(s.id, q[2])
			if s: Missions.finir(s.id); r = "Mission passée : " + s.n
			elif int(H.ch) + 1 < Histoire.CH.size(): H.ch = int(H.ch) + 1; r = "Chapitre : " + Histoire.chapitre().n
			else: H.fini = true; r = "L’histoire est terminée."
		"chaleur":
			if jv: jv.vie.calmer()
			V.etoiles = 0; V.casier = 0; V.fisc = 0.0; V.chaleur = {}; C.vigi = {}; for p in V.points.values(): p.chaud = 0.0
		"prison":
			if V.prison: return "Tu y es déjà."
			PanneauHote.montrer(false)
			if jv: jv.aller_en_prison(2)
			else: V.prison = Taule.neuve(5); Reseau.main.aller("ville", "ville", {})
		"libre":
			if not V.prison: return "Tu es déjà dehors."
			PanneauHote.montrer(false)
			if jv and jv.detenu: jv.liberer(false)
			else: V.prison = null
		"heure": V.heure = clampf(float(x), 0.0, 23.9); r = "Il est %s h." % x; if jv and jv.piece == null: jv.ville.regler_heure(V.heure)
		"alerte":
			if Alertes.E(): return "Il y en a déjà une : " + Alertes.T[Alertes.E().t][0]
			var g := Alertes.qui(); if g == "": g = Bandes.GANGS.keys()[randi() % 3]
			var L := []; for t in Alertes.T: for q in Alertes.cibles(t): L.append([t, q])
			if L.is_empty(): return "Rien à attaquer pour l’instant : achète une entreprise."
			var c: Array = L[randi() % L.size()]; Alertes.lancer(c[0], c[1], g); r = Alertes.T[c[0]][0]
		"adjoint":
			if Adjoint.la(): return "Tu en as déjà un."
			Salaries.creer("v_adj%d" % int(V.jour), "adjoint", 0.6, false); r = Adjoint.nom() + " est ton bras droit."
		"avance": Empire.avancer(6.0, true); r = Empire.jour_nom().capitalize() + ", %d h" % int(V.heure); if jv and jv.piece == null: jv.ville.regler_heure(V.heure)
		"aller": return _aller(x, jv)
		"export": var p = Sauvegarde.exporter(); return p if p else "Pas encore de campagne du gang."
		"copie": Campagne.garder(); var solo: bool = Sauvegarde.slot == "solo"; var c = Sauvegarde.copier("campagne.dat" if solo else "gang.dat", "solo" if solo else "gang"); return c if c else "Rien à copier."
		_: return "?"
	Campagne.garder(); return r
static func _bazar(k: String, x: String, ordre: String, jv: JeuVille) -> String:
	var B := jv.bazar; var y := ordre.get_slice(":", 2) if ordre.count(":") > 1 else ""
	match k:
		"o": B.basculer(x); return "Activé." if Bazar.a(x) else "Coupé."
		"c":
			var n: int = Bazar.C[x][1].size(); B.tourner(x, posmod(Bazar.c(x) + (-1 if y == "-" else 1), n)); if x == "temps" and Reseau.a_plusieurs(): return "Pas à plusieurs : le temps est le même pour tous."
			return ""
		"etoiles":
			var n := posmod(jv.vie.etoiles + (-1 if x == "-" else 1), 6); if paix and n: return "Coupe d’abord « Jamais recherché »."
			jv.vie.calmer(); if n: jv.vie.chercher(n)
			return ""
		"normal": invincible = false; paix = false; balles = false; vite = false; B.normal(); return "Tout est redevenu normal."
		"fusee":
			var e := _dehors(jv); if e: return e
			B.fusee(); return "Accroche-toi !"
		"boum":
			var e := _dehors(jv); if e: return e
			for i in 5: var a := i * TAU / 5; B.boum(jv.ici() + Vector3(cos(a), 0, sin(a)) * 9.0)
			return "Boum."
		"folie":
			if x == "": B.folies.finir(true); jv.coop.dit("bazar", ["arret", "", 0]); return "Mode arrêté."
			var e := B.folies.empeche(x); if e: return e
			if pour == 0: PanneauHote.montrer(false)
			return B.folies.lancer(x)
		"ami":
			var i := int(x); if not jv.coop.A.has(i): return "Il est parti."
			var n := jv.coop.nom(i); var q: Dictionary = jv.coop.A[i]
			match y:
				"viens": B.a_un_ami(i, "viens", jv.ici()); return n + " arrive."
				"voir":
					var e := _dehors(jv); if e or q.dans != -1: return e if e else n + " est à l’intérieur."
					if jv.auto: jv._descendre()
					jv.poser(q.p + Vector3(1.2, 0, 0), jv.j.lacet); return "Te voilà."
				"auto":
					if q.dans != -1: return n + " est à l’intérieur."
					var a := Auto.new(modeles()[randi() % 8]); jv.add_child(a); a.poser(q.p + Vector3(3.5, 0, 0), 0.0); jv.laissees.append(a); return "%s pour %s." % [Auto.CAT[a.modele][0], n]
				_: B.a_un_ami(i, y, int(ordre.get_slice(":", 3)) if ordre.count(":") > 2 else 0); return "C’est fait pour %s." % n
	return "?"
## qui ne craint rien pendant un casse : l'hôte le lit pour chacun
static func protege(t: Dictionary) -> bool: var i := int(str(t.get("id", "pl")).trim_prefix("pl")); return invincible if i == 0 else Reseau.sauf.get(i, false)
static func _armes(jv: JeuVille) -> void: if jv: jv.armes.neuves()
static func _dehors(jv: JeuVille) -> String: return "Seulement en ville : sors du QG." if jv == null else ("Sors de prison d’abord." if jv.detenu else ("Sors du bâtiment d’abord." if jv.piece else ""))
static func _venir(m: String, jv: JeuVille) -> String:
	var e := _dehors(jv); if e: return e
	if jv.auto: jv._descendre()
	if m in Engins.AVIONS:   # un avion ne tient pas dans une rue : on part au bout de la piste, à côté de lui
		var s: Array = Dehors.D.sites.piste; var q := Vector3(s[0] - 215.0, 0, s[2]); q.y = Ville.sol(q.x, q.z); for v in jv.laissees.duplicate(): if v.modele in Engins.AVIONS and v.position.distance_to(q) < 60.0: jv.laissees.erase(v); v.queue_free()
		var w := Auto.new(m); jv.add_child(w); w.poser(q, PI / 2); w.volee = true; jv.laissees.append(w); jv.poser(q + Vector3(w.t().z * 0.32, 0, w.t().x * 0.5 + 2.5), PI); return "%s, prêt au bout de la piste. Touche F pour monter, plein gaz pour décoller." % Auto.CAT[m][0]
	var f: Vector3 = jv.j.avant(); var p: Vector3 = jv.j.position + f * (9.0 if m == "helico" or m in ["bus", "citerne", "escalier", "navette", "traiteur", "repousseur", "pompier"] else 5.0); p.y = Ville.sol(p.x, p.z); var c: float = jv.j.lacet + PI / 2; var a: Auto
	if m == "helico": a = jv.ciel._poser("noir", p, c)
	else: a = Auto.new(m, Color(Auto.TEINTES[randi() % Auto.TEINTES.size()])); jv.add_child(a); a.poser(p, c)
	a.volee = true; jv.laissees.append(a); return "%s, juste devant toi. Touche F pour monter." % Auto.CAT[m][0]
## où tombe-t-on ? [place, direction], ou rien
static func ou(k: String, jv: JeuVille) -> Array:
	var L: Dictionary = jv.ville.lieux; var t: String = {"armurerie": "s_arme", "vetements": "s_mode"}.get(k, "")
	if t:
		var b = null; for o in jv.ville.magasins: if o.salle == t and (b == null or o.porte.distance_to(jv.ici()) < b.porte.distance_to(jv.ici())): b = o
		return [] if b == null else [b.porte + b.dir * 1.6, b.dir]
	match k:
		"gps": return [] if jv.gps == null else [jv.gps as Vector3, Vector3.BACK]
		"trottoir": return [Trottoir.place("lea") + Vector3(0, 0, 2.0), Vector3.BACK]
		"arret": return [] if not Tournee.en_cours() else [Tournee.lieu(Tournee.arret()) + Vector3(2.0, 0, 2.0), Vector3.BACK]
		"sommet": var P: Array = Dehors.D.routes.sommet.p; var q: Array = P[-3]; return [Vector3(q[0], 0, q[2]), Vector3.BACK]
		"aeroport": var p := Aeroport.monde(612, 0, -322); return [p, Vector3.BACK]
		"prison": var q: Dictionary = jv.geole.porte(); return [q.porte + q.dir * 3.0, q.dir]
	if k.begins_with("n_"): return [Terroir.la(k.trim_prefix("n_"), 4, 12), Vector3.BACK]
	if k == "quai": var q := Peche.spot(Peche.CHEZ); return [q[0], -q[1]]
	if L.has(k): return [L[k].porte + L[k].dir * 1.8, L[k].dir]
	for s in jv.ville.services: if str(s.get("lieu", "")) == k: return [s.porte + s.dir * 1.8, s.dir]
	return []
static func _aller(k: String, jv: JeuVille) -> String:
	var e := _dehors(jv); if e: return e
	var q := ou(k, jv); if q.is_empty(): return "Pose d’abord un repère sur la carte (M)." if k == "gps" else "Pas de livraison en cours." if k == "arret" else "Endroit introuvable."
	if jv.auto: jv._descendre()
	PanneauHote.montrer(false); jv.poser(q[0], atan2(-q[1].x, -q[1].z)); return "Te voilà."
