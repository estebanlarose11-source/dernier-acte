class_name Comptes extends RefCounted
## L'argent de chacun et celui du gang. À toi : Campagne.C.argent (billets, sales) et Campagne.C.compte (banque, propre). Au gang : V.caisse.sale (billets) et V.propre (le compte commun, où arrivent les bénéfices).
## Virements, cadeaux (voitures, logements, garages), autorisations et historique. Un cadeau se fait en quatre temps (proposer, accepter, livrer, reçu) : il n'est jamais à deux personnes à la fois, même si la liaison coupe.
const DROITS := [["Dépose seulement", "Il peut mettre de l’argent, pas en prendre."], ["Peut dépenser", "Ses achats pour le gang sont payés par la caisse."], ["Peut dépenser et retirer", "Il peut aussi prendre des billets pour lui."]]
const MAX := 1.0e12
static func K() -> Dictionary:
	var c: Dictionary = Empire.V().get_or_add("caisse", {}); for k in ["sale", "droits", "paie", "hist", "du"]: if not c.has(k): c[k] = neuf()[k]
	return c
static func neuf() -> Dictionary: return {"sale": 0.0, "droits": {}, "paie": false, "hist": [], "du": {}}
static func compte() -> float: return float(Campagne.C.get("compte", 0.0))
static func droit(nom := "") -> int:      # ce que ce joueur a le droit de faire avec la caisse du gang ; celui qui héberge décide
	if nom == "" and Reseau.role != "invite": return 2
	return clampi(int(K().droits.get(Progression.cle(nom if nom else Reseau.mon_nom), 2)), 0, 2)
static func regler_droit(nom: String, n: int) -> void: if Reseau.role != "invite": K().droits[Progression.cle(nom)] = clampi(n, 0, 2); Campagne.garder()

# ───── payer : la caisse du gang d'abord si on l'a choisi (et si on a le droit), puis son argent à soi
static func dabord() -> bool: return bool(Campagne.C.get("caisse_dabord", true)) and droit() > 0
static func a_sale() -> float: return float(Campagne.C.argent) + (float(K().sale) if dabord() else 0.0)
static func a_propre() -> float: return compte() + (float(Empire.V().propre) if dabord() else 0.0)
static func prendre_sale(x: float) -> bool:
	if x < 0 or not is_finite(x) or a_sale() < x: return false
	var g := minf(x, float(K().sale)) if dabord() else 0.0; if g > 0: K().sale = maxf(0.0, float(K().sale) - g); noter_gang("Dépense", -g, false)
	Campagne.C.argent = maxf(0.0, float(Campagne.C.argent) - (x - g)); return true
static func prendre_propre(x: float) -> bool:
	if x < 0 or not is_finite(x) or a_propre() < x: return false
	var g := minf(x, float(Empire.V().propre)) if dabord() else 0.0; Empire.V().propre = maxf(0.0, float(Empire.V().propre) - g); if g >= 1000.0: noter_gang("Dépense", -g, true)
	if x - g > 0: Campagne.C.compte = maxf(0.0, compte() - (x - g)); noter("Achat", "", -(x - g), true)
	return true

## les salaires : la caisse du gang si on l'a demandé et qu'elle a de quoi, sinon comme d'habitude
static func payer_gens(x: float) -> bool:
	if x <= 0: return true
	if K().paie and float(K().sale) >= x: K().sale = float(K().sale) - x; noter_gang("Salaires", -x, false); return true
	return prendre_sale(x)
# ───── les historiques : le mien, et celui du gang (écrit par l'hôte seulement, pour que personne n'efface la ligne d'un autre)
static func noter(quoi: String, qui: String, x: float, p: bool) -> void:
	var L: Array = Campagne.C.get_or_add("releve", []); L.push_front([int(Empire.V().jour), float(Empire.V().heure), quoi, qui, roundf(x), p]); if L.size() > 40: L.resize(40)
static func noter_gang(quoi: String, x: float, p: bool, nom := "") -> void:
	if Reseau.role == "invite": Reseau.gang.envoyer(0, "caisse_note", [quoi, x, p]); return
	var L: Array = K().hist; var q := nom if nom else moi(); if L and L[0][2] == q and L[0][3] == quoi and L[0][5] == p and L[0][0] == int(Empire.V().jour) and quoi == "Dépense": L[0][4] += roundf(x); return
	L.push_front([int(Empire.V().jour), float(Empire.V().heure), q, quoi, roundf(x), p]); if L.size() > 40: L.resize(40)

# ───── la caisse du gang
static func deposer(x: float, p := false) -> bool:
	x = floorf(x); if x < 1 or not is_finite(x) or x > (compte() if p else float(Campagne.C.argent)): return false
	if p: Campagne.C.compte = compte() - x; Empire.V().propre += x
	else: Campagne.C.argent -= x; K().sale = float(K().sale) + x
	noter("Dépôt à la caisse du gang", "", -x, p); noter_gang("Dépôt", x, p); Campagne.garder(); return true
## retirer passe toujours par l'hôte : deux joueurs ne peuvent pas prendre les mêmes billets
static func retirer(x: float, p := false) -> bool:
	x = floorf(x); if x < 1 or not is_finite(x) or droit() < 2 or x > (float(Empire.V().propre) if p else float(K().sale)): return false
	if not p: x = minf(x, floorf(place())); if x < 1: return false
	if Reseau.role == "invite": Reseau.gang.envoyer(0, "caisse_retrait", [x, p]); return true
	_sortir(x, p, ""); if p: Campagne.C.compte = compte() + x
	else: Campagne.C.argent += x
	noter("Retrait de la caisse du gang", "", x, p); Campagne.garder(); return true
static func _sortir(x: float, p: bool, nom: String) -> void:
	if p: Empire.V().propre -= x
	else: K().sale = float(K().sale) - x
	noter_gang("Retrait", -x, p, nom)
static func place() -> float: return maxf(0.0, Campagne.coffre() - float(Campagne.C.argent))

# ───── un virement : débité ici, crédité là-bas ; ce qui ne tient pas dans le coffre de l'ami revient
static func virer(i: int, x: float, p := false) -> bool:
	x = floorf(x); if x < 1 or not is_finite(x) or x > (compte() if p else float(Campagne.C.argent)) or not Reseau.gang.pair_de(i): return false
	if p: Campagne.C.compte = compte() - x
	else: Campagne.C.argent -= x
	noter("Virement", Reseau.nom_de(i), -x, p); Reseau.gang.envoyer(i, "argent", [x, p]); Campagne.garder(); return true
## ce qui rapporte à un propriétaire (loyer, vente) : sur son compte, ou gardé pour lui s'il n'est pas là
static func verser(nom: String, x: float, quoi: String) -> void:
	if x <= 0: return
	if Progression.cle(nom) == Progression.cle(moi()): Campagne.C.compte = compte() + x; noter(quoi, "", x, true); Empire.V().declare += x
	else: K().du[nom] = float(K().du.get(nom, 0.0)) + x
static func moi() -> String: return Reseau.mon_nom if Reseau.role == "invite" and Reseau.mon_nom else Reglages.pseudo()
static func tic() -> void:      # chez l'hôte : chacun touche ce qu'on lui doit dès qu'il est là
	var D: Dictionary = K().du; if D.is_empty(): return
	for q in Reseau.amis.values():
		for n in D.keys(): if Progression.cle(n) == Progression.cle(q.n): Reseau.gang.envoyer(int(q.i), "argent", [D[n], true, "Loyers et ventes"]); D.erase(n)

# ───── à qui est ce logement, ce garage : V.props = {clé: nom} ; personne : au gang
static func proprio(k: String) -> String: return str(Empire.V().get("props", {}).get(k, ""))
static func a_moi(k: String) -> bool: var n := proprio(k); return n == "" or Progression.cle(n) == Progression.cle(moi())
static func perdu(k: String) -> void: Empire.V().get_or_add("props", {}).erase(k)
static func bloque_lieu(k: String) -> String:
	if not a_moi(k): return "C’est à %s" % proprio(k)
	if Immo.BIENS.has(k):
		if not Immo.B(k).a_moi: return "Pas encore acheté"
		if Immo.B(k).don: return "On te l’a prêté à ta sortie"
		if Immo.B(k).dette > 0: return "Finis d’abord de payer le crédit"
		return "" if Immo.vide(k) else "Vide d’abord la cache : rien ne doit se perdre"
	return "" if Garages.a_moi(k) and k != "planque" else "Pas encore acheté"
static func offrables() -> Array: return Immo.BIENS.keys().filter(func(k): return Immo.B(k).a_moi) + Garages.G.keys().filter(func(k): return k != "planque" and Garages.a_moi(k))
static func nom_lieu(k: String) -> String: return Immo.BIENS[k].n if Immo.BIENS.has(k) else Garages.nom(k)
static func bloque_auto(i: int) -> String:
	var q: Dictionary = Empire.V().garage[i]; if q.get("four", false): return "Elle est à la fourrière"
	if q.has("offre"): return "Déjà proposée"
	if is_instance_valid(Reseau.rue) and Reseau.rue: var jv = Reseau.rue.jv; if jv.mienne_i == i and jv.auto and jv.auto == jv.mienne: return "Descends d’abord"
	return ""

# ───── les cadeaux. V.offres = {numéro: {à, sorte, quoi, etat}} chez celui qui donne ; recus = [{…}] chez l'autre, le temps de répondre
static var recus := []
static func proposer(i: int, sorte: String, k: Variant) -> bool:
	if not Reseau.gang.pair_de(i): return false
	var V := Empire.V(); var id_ := "%s%d" % [Progression.cle(moi()).left(8), randi()]; var d := {}
	if sorte == "auto":
		if bloque_auto(int(k)): return false
		_noter_etat(int(k)); V.garage[int(k)].offre = id_; d = V.garage[int(k)].duplicate(true); d.erase("offre")
	else:
		if bloque_lieu(str(k)): return false
		d = {"k": k}
	V.get_or_add("offres", {})[id_] = {"a": Reseau.nom_de(i), "s": sorte, "d": d, "e": "attend"}; Reseau.gang.envoyer(i, "cadeau", [id_, sorte, d]); Campagne.garder(); return true
static func _noter_etat(i: int) -> void: if is_instance_valid(Reseau.rue) and Reseau.rue: var jv = Reseau.rue.jv; if jv.mienne_i == i and is_instance_valid(jv.mienne) and jv.mienne: jv.mienne.noter(jv.V.garage[i])
static func annuler(id_: String) -> void:
	var O: Dictionary = Empire.V().get("offres", {}); if not O.has(id_) or O[id_].e != "attend": return
	for q in Empire.V().garage: if q.get("offre", "") == id_: q.erase("offre")
	for q in Reseau.amis.values(): if q.n == O[id_].a: Reseau.gang.envoyer(int(q.i), "cadeau_fini", [id_])
	O.erase(id_); Campagne.garder()
static func repondre(oui: bool) -> void:
	if recus.is_empty(): return
	var q: Dictionary = recus.pop_front(); Reseau.gang.envoyer(int(q.i), "cadeau_rep", [q.id, oui]); if oui: _dit("Accepté. Les papiers se signent…", "aide")
static func titre(s: String, d: Dictionary) -> String: return (Auto.CAT[d.m][0] if Auto.CAT.has(d.get("m", "")) else "un véhicule") if s == "auto" else nom_lieu(str(d.get("k", "")))
static func _dit(t: String, c: String) -> void: Reseau.mot(t, c)
## les messages, de l'un à l'autre
static func recu(i: int, nom: String, n: String, a: Array) -> void:
	var V := Empire.V(); var O: Dictionary = V.get_or_add("offres", {})
	match n:
		"argent":
			var x := float(a[0]); if not is_finite(x) or x < 1 or x > MAX: return
			x = floorf(x); var p := a.size() > 1 and bool(a[1]); var e := x; if p: Campagne.C.compte = compte() + x
			else: e = minf(x, floorf(place())); Campagne.C.argent += e; if x - e >= 1: Reseau.gang.envoyer(i, "argent_rendu", [x - e])
			if e > 0: noter(str(a[2]).left(40) if a.size() > 2 else "Reçu", nom, e, p)
			_dit("%s : + %s%s" % [str(a[2]).left(40), Campagne.eur(e), " à la banque"] if a.size() > 2 else ("%s t’envoie %s%s" % [nom, Campagne.eur(e), " sur ton compte" if p else ""] if e > 0 else "%s voulait t’envoyer de l’argent : ton coffre est plein" % nom), "ok"); Campagne.garder()
		"argent_rendu": var x := clampf(float(a[0]), 0, MAX); if is_finite(x): Campagne.C.argent += x; noter("Revenu : coffre plein", nom, x, false); _dit("Le coffre de %s est plein : %s te reviennent" % [nom, Campagne.eur(x)], "aide"); Campagne.garder()
		"caisse_note": if Reseau.role == "hote" and is_finite(float(a[1])): noter_gang(str(a[0]).left(30), float(a[1]), bool(a[2]), nom)
		"caisse_retrait":
			if Reseau.role != "hote" or not is_finite(float(a[0])): return
			var x := floorf(float(a[0])); var p := bool(a[1]); if x < 1 or droit(nom) < 2 or x > (float(V.propre) if p else float(K().sale)): Reseau.gang.envoyer(i, "annonce", ["La caisse du gang dit non", "bad"]); return
			_sortir(x, p, nom); Reseau.gang.envoyer(i, "argent", [x, p, "Caisse du gang"])
		"cadeau":
			var d: Dictionary = a[2] if a[2] is Dictionary else {}; if str(a[1]) == "auto" and not Auto.CAT.has(d.get("m", "")) or str(a[1]) == "lieu" and not (Immo.BIENS.has(d.get("k", "")) or Garages.G.has(d.get("k", ""))): return
			recus.append({"i": i, "n": nom, "id": str(a[0]).left(40), "s": str(a[1]), "d": d}); _dit("%s t’offre : %s" % [nom, titre(str(a[1]), d)], "ok")
		"cadeau_fini": recus = recus.filter(func(q): return q.id != str(a[0]))
		"cadeau_rep":      # chez celui qui donne
			var id_ := str(a[0]); if not O.has(id_) or O[id_].a != nom or O[id_].e != "attend": return
			if not bool(a[1]): for q in V.garage: if q.get("offre", "") == id_: q.erase("offre")
			if not bool(a[1]): _dit("%s n’en veut pas" % nom, "aide"); O.erase(id_); return
			var o: Dictionary = O[id_]
			if o.s == "auto":
				var j: int = V.garage.find_custom(func(q): return q.get("offre", "") == id_); if j < 0: O.erase(id_); Reseau.gang.envoyer(i, "annonce", ["Trop tard : il ne l’a plus", "bad"]); return
				if bloque_auto_sauf(j): V.garage[j].erase("offre"); O.erase(id_); Reseau.gang.envoyer(i, "annonce", ["Le cadeau est annulé", "bad"]); return
				_noter_etat(j); o.d = V.garage[j].duplicate(true); o.d.erase("offre"); enlever_auto(j)
			else:
				if bloque_lieu(o.d.k): O.erase(id_); Reseau.gang.envoyer(i, "annonce", ["Le cadeau est annulé : " + bloque_lieu(o.d.k).to_lower(), "bad"]); return
				V.get_or_add("props", {})[o.d.k] = nom
			o.e = "livre"; Campagne.garder(); Reseau.gang.envoyer(i, "cadeau_livre", [id_, o.s, o.d]); _dit("%s est à %s" % [titre(o.s, o.d), nom], "ok")
		"cadeau_livre":      # chez celui qui reçoit : une seule fois, même si le message revient
			var id_ := str(a[0]); var F: Array = V.get_or_add("livres", []); Reseau.gang.envoyer(i, "cadeau_ok", [id_]); if id_ in F: return
			F.append(id_); if F.size() > 60: F.pop_front()
			var d: Dictionary = a[2]; if str(a[1]) == "auto" and Auto.CAT.has(d.get("m", "")):
				d.erase("premiere"); d.ou = ""; for k in Garages.G.keys() + ["planque"]: if d.ou == "" and Garages.a_moi(k) and Garages.libre(k): d.ou = k
				V.garage.append(d); _dit("%s est à toi. Elle t’attend : %s" % [titre("auto", d), Garages.nom(d.ou)], "ok")
			else: _dit("%s est à toi : les loyers et la vente vont sur ton compte" % nom_lieu(str(d.get("k", ""))), "ok")
			Campagne.garder()
		"cadeau_ok": O.erase(str(a[0])); Campagne.garder()
static func bloque_auto_sauf(j: int) -> bool: var id_ = Empire.V().garage[j].offre; Empire.V().garage[j].erase("offre"); var b := bloque_auto(j) != ""; Empire.V().garage[j].offre = id_; return b
## un ami revient après une coupure : on lui renvoie ce qui était en route (il ne le prendra qu'une fois)
static func revenu(i: int, nom: String) -> void:
	var O: Dictionary = Empire.V().get("offres", {}); for id_ in O: if O[id_].a == nom: Reseau.gang.envoyer(i, "cadeau_livre" if O[id_].e == "livre" else "cadeau", [id_, O[id_].s, O[id_].d])
static func enlever_auto(i: int) -> void:
	if is_instance_valid(Reseau.rue) and Reseau.rue: Reseau.rue.jv.enlever_auto(i)
	else:
		var V := Empire.V(); V.garage.remove_at(i); if int(V.auto) == i: V.auto = -1
		elif int(V.auto) > i: V.auto = int(V.auto) - 1
