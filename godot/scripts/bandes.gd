class_name Bandes extends RefCounted
## Les bandes rivales : qui tient quel coin, ce qu'elles pensent de toi (la haine, de 0 à 100), les trêves, les attaques de tes coins, les commerces qu'elles protègent.
## Que des règles et des nombres ; ce qui se voit dans la rue est dans gangs.gd. État commun au gang : Campagne.C.ville.gangs et .attaque.
const GANGS := {
	"loups": {"n": "Les Loups du Canal", "chef": "Le Borgne", "coul": "3fae5a", "mods": ["Meshy_Male_Borgne", "Male_Adult_13", "Sports_Male_02", "Male_Adult_10"], "autos": ["e46", "golf"], "coins": ["canal", "halles"], "arme": 0.0},
	"freres": {"n": "La Fratrie", "chef": "Sacha", "coul": "e08a2a", "mods": ["Meshy_Male_Sacha", "Male_Adult_08", "Male_Adult_02", "Male_Adult_20"], "autos": ["208", "mini"], "coins": ["gare", "sud", "acacias"], "arme": 0.10},
	"cercle": {"n": "Le Cercle", "chef": "Madame Sorel", "coul": "9a6af0", "mods": ["Meshy_Female_Sorel", "Business_Male_02", "Business_Male_05", "Business_Male_02"], "autos": ["classeg", "evoque"], "coins": ["affaires", "hauts"], "arme": 0.35}}
const TENU := 50.0             # au-dessus, la bande est sur le coin
const LIBRE := 30.0            # ce qu'il lui reste quand on l'en a chassée
const OUBLI := 0.15            # haine perdue par heure
const TREVE := 3               # jours
const DELAI := 2.0             # heures pour venir défendre un coin
const CHERCHE := 45.0          # à partir de cette haine, ils viennent te trouver
const ARMES := 60.0            # et à partir de celle-ci, ils sortent les armes
const VOISIN := 420.0          # un commerce à moins de tant de mètres d'un coin est sur leur territoire

static func neuf() -> Dictionary:
	var r := {}
	for g in GANGS: r[g] = {"haine": 0.0, "treve": 0, "dit": 0}
	return r
static func V() -> Dictionary: return Empire.V()
static func etat(g: String) -> Dictionary: return V().gangs[g]
static func de(k: String) -> String:   # la bande d'un coin de vente
	for g in GANGS: if k in GANGS[g].coins: return g
	return ""
static func tient(k: String) -> bool: return de(k) != "" and V().points[k].equipe < 1 and V().points[k].bande > TENU
static func coins(g: String) -> Array: return GANGS[g].coins.filter(func(k): return tient(k))
static func treve(g: String) -> bool: return int(etat(g).treve) >= int(V().jour)
static func hair(g: String, x: float) -> void: if g: etat(g).haine = clampf(float(etat(g).haine) + x, 0, 100)
static func humeur(g: String) -> String:
	var h: float = etat(g).haine; return "Trêve jusqu’à %s" % Empire.jour_nom(int(etat(g).treve)) if treve(g) else ("Ils veulent ta peau" if h >= ARMES else ("Ils te cherchent" if h >= CHERCHE else ("Ils t’ont à l’œil" if h > 15 else "Ils ne te connaissent pas")))
static func combien(k: String) -> int: var b: float = V().points[k].bande; return maxi(1, 2 + int(b > 65) + int(b > 85) - int(Rivaux.force(de(k)) < 0.45))      # une bande qu’on vient de piller n’a plus assez de monde
static func arme(g: String, i: int) -> bool: return etat(g).haine + GANGS[g].arme * 100.0 >= ARMES + 12.0 * i   # le chef d'abord

# ───── parler
static func prix_treve(g: String) -> float: return roundf(700.0 * (1.0 + Progression.palier()) * (1.0 + etat(g).haine / 50.0) / 50.0) * 50.0
static func faire_treve(g: String) -> bool:
	if treve(g) or not Empire.payer(prix_treve(g), false, "sale") and not Empire.payer(prix_treve(g)): return false
	etat(g).treve = int(V().jour) + TREVE; hair(g, -25.0); if V().attaque != null and V().attaque.g == g: V().attaque = null
	Campagne.garder(); return true
static func prix_coin(k: String) -> float:
	var d := 0.0
	for x in Empire.POINTS[k].gout: d += Empire.POINTS[k].gout[x] * Empire.DROGUES[x].prix
	return roundf(d * 9.0 * (0.5 + V().points[k].bande / 100.0) / 100.0) * 100.0
static func racheter(k: String) -> bool:
	if not tient(k) or not Empire.payer(prix_coin(k), false, "sale"): return false
	V().points[k].bande = LIBRE - 10.0; hair(de(k), -5.0); Campagne.garder(); return true
static func chance_peur(g: String, longue: bool) -> float: return clampf(0.22 + 0.10 * Progression.palier() + (0.18 if longue else 0.0) - etat(g).haine / 250.0 + 0.15 * Roles.force("bras") - GANGS[g].arme * 0.4, 0.05, 0.85)
static func intimider(k: String, longue: bool) -> int:   # 1 : ils partent ; 0 : ils se battent ; -1 : déjà fait aujourd'hui
	var g := de(k); if int(etat(g).dit) == int(V().jour): return -1
	etat(g).dit = int(V().jour); hair(g, 6.0); if randf() > chance_peur(g, longue): return 0
	V().points[k].bande = LIBRE; Progression.gain("bande", "", 0.2); Campagne.garder(); return 1

# ───── prendre un coin, défendre les siens
static func un_de_moins(k: String) -> void: V().points[k].bande = maxf(LIBRE, V().points[k].bande - 14.0); hair(de(k), 3.0)
static func chasser(k: String) -> void:   # plus personne debout
	V().points[k].bande = minf(V().points[k].bande, LIBRE); hair(de(k), 20.0); Territoire.gagner(Territoire.quartier_du_coin(k), 12.0); Progression.gain("bande", "", 0.7); Empire.dire(Empire.POINTS[k].n, "%s ont lâché le coin. Mets-y tes hommes avant qu’ils reviennent." % GANGS[de(k)].n); Campagne.garder()
static func attaquer(k: String, qui := "") -> void:
	var g := qui if qui else de(k); var h: float = etat(g).haine; var n := 2 + int(h > 40) + int(h > 75); V().attaque = {"k": k, "g": g, "fin": Empire.temps() + DELAI, "deb": Empire.temps(), "reste": n, "n": n}
	Empire.dire("On nous attaque !", "%s : %d hommes de « %s ». Tu as deux heures pour venir, sinon tes vendeurs se débrouillent." % [Empire.POINTS[k].n, n, GANGS[g].n], "bad")
static func repousser() -> void:
	var a: Dictionary = V().attaque; V().attaque = null; Territoire.apres(a, true); var p: Dictionary = V().points[a.k]; p.bande = maxf(0, p.bande - 35.0); p.clients = minf(1.0, p.clients + 0.08); hair(a.g, -12.0); Progression.gain("bande", "", 0.8)
	Empire.dire(Empire.POINTS[a.k].n, "Attaque repoussée. Le quartier sait maintenant à qui est ce coin."); Campagne.garder()
static func tenir(a: Dictionary) -> float: return clampf(0.10 + 0.20 * V().points[a.k].equipe + 0.08 * Progression.palier() - 0.10 * (int(a.reste) - 2), 0.05, 0.9)
static func _seuls() -> void:   # personne n'est venu : tes hommes se débrouillent
	var a: Dictionary = V().attaque; V().attaque = null; var p: Dictionary = V().points[a.k]; var n: String = Empire.POINTS[a.k].n
	if not a.has("prise") and randf() < tenir(a): p.bande = maxf(0, p.bande - 10.0); hair(a.g, -6.0); Empire.dire(n, "Tes hommes ont tenu tout seuls. Ils comptent sur toi la prochaine fois."); return
	Territoire.apres(a, false); var x := roundf(p.caisse); p.caisse = 0.0; for d in p.stock.keys(): Empire.retirer(p.stock, d, p.stock[d].g * 0.6)
	p.bande = clampf(p.bande + 28.0, 0, 100); p.clients *= 0.7; if p.bande > 80: p.equipe = maxi(0, p.equipe - 1); p.a_moi = p.equipe > 0
	Empire.dire(n, "« %s » ont tout pris : %s et plus de la moitié du stock." % [GANGS[a.g].n, Campagne.eur(x)], "bad")
static func heure() -> void:
	var v := V(); for g in GANGS: hair(g, -OUBLI)
	if v.convoi != null and v.convoi.has("limite") and Empire.temps() > float(v.convoi.limite) + 1.0: Empire.rendre_convoi()   # celui qui le conduisait n'est plus là : la marchandise rentre
	if v.attaque != null:
		if v.points[v.attaque.k].equipe < 1: v.attaque = null
		elif Empire.temps() >= float(v.attaque.fin): _seuls()
		return
	for k in Empire.POINTS:
		var g := de(k); if g == "" or v.points[k].equipe < 1 or treve(g) or v.jour <= 2: continue
		if randf() < 0.006 + etat(g).haine * 0.0005 + v.points[k].bande * 0.0001: attaquer(k); return

# ───── les commerces qu'ils protègent
static func territoire(p: Vector3) -> String:
	var b := ""; var m := VOISIN
	for k in Empire.POINTS: var c: Array = Empire.POINTS[k].c; var q := Ville.centre(c[0], c[1]); var e := Vector2(q.x - p.x, q.z - p.z).length(); if e < m and tient(k): m = e; b = k
	return de(b) if b else ""
static func racket(n: String, p: Vector3) -> void:   # tu viens de faire payer ce gérant : à qui est la rue ?
	var g := territoire(p); if g == "" or not V().rackets.has(n): return
	var r: Dictionary = V().rackets[n]; r.x = p.x; r.z = p.z; r.clan = g; if not treve(g): hair(g, 8.0)
static func proteger(n: String) -> bool:   # le matin : la bande du coin a-t-elle pris le gérant sous son aile ?
	var r: Dictionary = V().rackets[n]; var g: String = r.get("clan", ""); if r.get("garde", false): return true
	if g == "" or treve(g) or etat(g).haine < 12.0 or randf() > 0.10 + etat(g).haine / 300.0: return false
	r.garde = true; Empire.dire(n.capitalize(), "Il ne paie plus : deux hommes de « %s » gardent sa porte. Va leur parler." % GANGS[g].n, "bad"); return true
static func liberer(n: String) -> void:
	var r: Dictionary = V().rackets.get(n, {}); if not r: return
	r.garde = false; r.peur = minf(100, r.peur + 25.0); hair(r.clan, 8.0); Progression.gain("bande", "", 0.4); Empire.dire(n.capitalize(), "Plus personne devant sa porte. Le gérant recommence à payer."); Campagne.garder()

static func resume(r: Dictionary) -> void:   # pour le briefing
	var v := V(); if v.attaque != null: r.chaud.push_front("%s est attaqué par « %s »" % [Empire.POINTS[v.attaque.k].n, GANGS[v.attaque.g].n])
	for g in GANGS: if etat(g).haine >= CHERCHE and not treve(g): r.chaud.append("« %s » te cherchent" % GANGS[g].n)
	for n in v.rackets: if v.rackets[n].get("garde", false): r.manque.append("%s ne paie plus : il est protégé" % n.capitalize())
	if v.convoi != null: r.ce_soir.append("Livrer le cartel : %s" % Campagne.eur(v.convoi.prix))
