class_name Rivaux extends RefCounted
## Ce que possèdent les bandes rivales : leur argent, leur marchandise, leurs objets de valeur, leurs hommes. Bandes dit ce qu'elles pensent de toi, Rivaux dit ce qu'elles valent.
## Leur repaire (r_loups, r_freres, r_cercle : lieux de Grand) contient exactement ça : ce qu'on y prend, elles ne l'ont plus. Elles se refont heure par heure, jamais d'un coup.
## État commun au gang : Campagne.C.ville.rivaux = {bande: {argent, stock: {drogue: quantité}, objets, force (0 à 100), jour (dernier pillage), revanche (heure de leur réponse), offre (jour où finit leur proposition), guerre, guerre_j}}.
const F := {   # plafond d'argent, d'objets et de marchandise ; ce qu'elles possèdent d'autre ; de quoi elles vivent
	"loups": {"lieu": "r_loups", "argent": 260000.0, "objets": 70000.0, "stock": {"herbe": 26000.0, "ecstasy": 9000.0}, "hommes": 16, "autos": 5, "biens": ["Un entrepôt au bord du canal", "Trois péniches", "Un garage"], "de": "l’herbe et les cachets", "col": "Transports du Canal"},
	"freres": {"lieu": "r_freres", "argent": 420000.0, "objets": 120000.0, "stock": {"herbe": 14000.0, "cocaine": 5200.0}, "hommes": 20, "autos": 6, "biens": ["Une marbrerie", "Deux immeubles à la Cité du Sud", "Un kebab"], "de": "la poudre et les chantiers", "col": "Marbrerie Fratrie & Fils"},
	"cercle": {"lieu": "r_cercle", "argent": 950000.0, "objets": 420000.0, "stock": {"cocaine": 9000.0, "champi": 4000.0}, "hommes": 14, "autos": 7, "biens": ["Un club privé", "Trois étages de bureaux", "Une villa dans Les Hauts", "Un haras"], "de": "la poudre, les paris et les prêts", "col": "Le Cercle, club privé"}}
const REFAIRE := 16.0         # jours pour repartir de rien, si la bande tient tous ses coins
const LOTS := {"herbe": "ballot_h", "ecstasy": "ballot_e", "cocaine": "paquet_c", "champi": "ballot_m"}      # comment la marchandise se présente chez eux
const SEUIL := 0.12           # en dessous de cette part de leur richesse, il n'y a rien à aller chercher

static func neuf() -> Dictionary:
	var r := {}
	for g in F:
		r[g] = {"argent": F[g].argent * 0.7, "stock": {}, "objets": F[g].objets * 0.8, "force": 80.0, "jour": 0, "revanche": 0.0, "offre": 0, "guerre": "", "guerre_j": 0}; for d in F[g].stock: r[g].stock[d] = F[g].stock[d] * 0.7
	return r
static func V() -> Dictionary: return Empire.V()
static func E(g: String) -> Dictionary: return V().rivaux[g]
static func du_lieu(l: String) -> String:
	for g in F: if F[g].lieu == l: return g
	return ""
static func est(l: String) -> bool: return l.begins_with("r_") and du_lieu(l) != ""
static func marchandise(g: String) -> float:
	var s := 0.0; for d in E(g).stock: s += E(g).stock[d] * Empire.DROGUES[d].gros
	return s
static func richesse(g: String) -> float: return float(E(g).argent) + float(E(g).objets) + marchandise(g)
static func plafond(g: String) -> float:
	var s: float = F[g].argent + F[g].objets; for d in F[g].stock: s += F[g].stock[d] * Empire.DROGUES[d].gros
	return s
static func force(g: String) -> float: return float(E(g).force) / 100.0
static func hommes(g: String) -> int: return maxi(3, roundi(F[g].hommes * (0.35 + 0.65 * force(g))))
static func autos(g: String) -> int: return maxi(1, roundi(F[g].autos * (0.3 + 0.7 * force(g))))
static func activite(g: String) -> float: var L: Array = Bandes.GANGS[g].coins; return 0.55 + 0.45 * Bandes.coins(g).size() / maxf(1.0, L.size())      # sans coin de rue, une bande vit de ses vieilles affaires
static func mot(g: String) -> String:
	var x := richesse(g) / plafond(g); return "Les coffres débordent" if x > 0.8 else ("Les affaires tournent" if x > 0.5 else ("Ils se refont doucement" if x > 0.2 else "Ils sont à sec"))
static func vide(g: String) -> bool: return richesse(g) < plafond(g) * SEUIL

# ───── ce qu'il y a dans le repaire le jour où l'on y va : la photo de leurs comptes
static func butin(g: String) -> Dictionary: return {"argent": float(E(g).argent), "objets": float(E(g).objets), "stock": E(g).stock.duplicate()}
## ce qui est parti dans tes sacs n'est plus à eux (res : le butin entier, avant le partage)
static func pille(l: String, res: Dictionary) -> void:
	var g := du_lieu(l); if g == "": return
	var e := E(g); var avant := richesse(g); e.argent = maxf(0.0, float(e.argent) - float(res.cash)); var ob := 0.0
	for k in res.objets:
		var o: Dictionary = Campagne.OBJ[k]; var n: float = res.objets[k]
		if o.has("d"): e.stock[o.d[0]] = maxf(0.0, float(e.stock.get(o.d[0], 0.0)) - n * o.d[1])
		else: ob += n * o.v
	e.objets = maxf(0.0, float(e.objets) - ob); var part := clampf((avant - richesse(g)) / maxf(1.0, avant), 0.0, 1.0); var v := V()
	Bandes.hair(g, 12.0 + 40.0 * part if res.ok else 18.0); v.gangs[g].treve = 0; e.offre = 0
	if part < 0.03: Campagne.garder(); return
	e.jour = int(v.jour); e.force = maxf(8.0, float(e.force) - 12.0 - 45.0 * part); e.revanche = Empire.temps() + randf_range(14.0, 40.0)
	for k in Bandes.GANGS[g].coins: v.points[k].bande = maxf(5.0, float(v.points[k].bande) - 10.0 - 30.0 * part); var q := Territoire.quartier_du_coin(k); if q: Territoire.gagner(q, 4.0 + 10.0 * part)
	for x in F: if x != g: Bandes.hair(x, -6.0)      # les autres ne sont pas mécontents
	var L := F.keys().filter(func(x): return x != g and force(x) > force(g))
	if part > 0.3 and L: e.guerre = L[randi() % L.size()]; e.guerre_j = int(v.jour) + 2 + randi() % 3; Empire.dire(Bandes.GANGS[g].n, "« %s » les sentent faibles et leur prennent des clients. C’est la guerre entre eux pour quelques jours." % Bandes.GANGS[e.guerre].n)
	Empire.dire(Bandes.GANGS[g].n, "Tu leur as pris %d %% de ce qu’ils avaient. Ils perdent des hommes et du terrain, et ils savent que c’est toi." % roundi(part * 100.0), "or"); Campagne.garder()

# ───── heure par heure : elles gagnent, elles se battent, elles répondent
static func heure() -> void:
	var v := V()
	for g in F:
		var e := E(g); var a := activite(g) * (0.6 + 0.4 * force(g)) * (0.6 if e.guerre else 1.0); var h := 1.0 / (24.0 * REFAIRE)
		e.argent = minf(F[g].argent, float(e.argent) + F[g].argent * a * h); e.objets = minf(F[g].objets, float(e.objets) + F[g].objets * a * h * 0.8)
		for d in F[g].stock: e.stock[d] = minf(F[g].stock[d], float(e.stock.get(d, 0.0)) + F[g].stock[d] * a * h * 1.3)
		e.force = minf(100.0, float(e.force) + (0.22 if not e.guerre else -0.12) * a)
		if e.guerre and int(v.jour) >= int(e.guerre_j): Empire.dire(Bandes.GANGS[g].n, "La guerre avec « %s » est finie. Chacun panse ses plaies." % Bandes.GANGS[e.guerre].n); e.guerre = ""
		if float(e.revanche) > 0.0 and Empire.temps() >= float(e.revanche): e.revanche = 0.0; _revanche(g)
## leur réponse : un coin attaqué, un gérant qui ne paie plus, ou une main tendue quand ils n'ont plus les moyens
static func _revanche(g: String) -> void:
	var v := V(); if Bandes.treve(g): return
	if force(g) < 0.40 or randf() < 0.25:
		E(g).offre = int(v.jour) + 2; Empire.dire(Bandes.GANGS[g].n, "%s demande une trêve et propose %s. Réponds avant deux jours, sur l’ordinateur du QG ou au téléphone." % [Bandes.GANGS[g].chef, Campagne.eur(dedommage(g))], "or"); return
	var L := Empire.POINTS.keys().filter(func(k): return v.points[k].equipe > 0)
	if v.attaque == null and L: var S := L.filter(func(k): return Bandes.de(k) == g); if S: L = S
	if v.attaque == null and L: Bandes.attaquer(L[randi() % L.size()], g); return
	for n in v.rackets: if not v.rackets[n].get("garde", false): v.rackets[n].garde = true; v.rackets[n].clan = g; Empire.dire(n.capitalize(), "« %s » se vengent : deux hommes gardent sa porte, il ne te paie plus." % Bandes.GANGS[g].n, "bad"); return
	Bandes.hair(g, 15.0); Empire.dire(Bandes.GANGS[g].n, "Ils ont mis des voitures dans les rues. Elles te cherchent.", "bad")
static func dedommage(g: String) -> float: return roundf(minf(float(E(g).argent) * 0.25, 8000.0 * (1.0 + Progression.palier())) / 100.0) * 100.0
static func offre(g: String) -> bool: return int(E(g).offre) >= int(V().jour) and int(E(g).offre) > 0
static func accepter(g: String, oui: bool) -> bool:
	if not offre(g) or Reseau.role == "invite": return false
	var x := dedommage(g); E(g).offre = 0
	if oui: E(g).argent = maxf(0.0, float(E(g).argent) - x); Empire.sale(x); V().gangs[g].treve = int(V().jour) + Bandes.TREVE + 2; Bandes.hair(g, -35.0)
	if oui and V().attaque != null and V().attaque.g == g: V().attaque = null
	if not oui: Bandes.hair(g, 10.0)
	Campagne.garder(); return true
static func resume(r: Dictionary) -> void:
	for g in F: if offre(g): r.ce_soir.append("« %s » demandent une trêve et proposent %s" % [Bandes.GANGS[g].n, Campagne.eur(dedommage(g))])
