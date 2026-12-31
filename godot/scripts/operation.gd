class_name Operation extends RefCounted
## L'activité choisie par le groupe : une seule à la fois, étape par étape. Le catalogue est dans catalogue.gd, ce qui se passe dans la rue dans meneur.gd, les écrans dans pages_ordi.gd et mobile.gd.
## État commun au gang : V.op = {id, par, j, deb: {étape: compteur au départ}, ok: {étape: qui}, rate, stop} ; V.ops = {id: combien de fois réussie}.
## Une étape se valide toute seule, quand le compteur du jeu a avancé (mesure) ou quand quelqu'un du groupe a fait le geste (noter). Rien n'est payé ici : le jeu paie déjà chaque geste, une seule fois.
const PRIME := 14.0           # notoriété du gang par point de difficulté, quand toute l'activité est finie
const CONFIRME := "Abandonner cette activité ? Toutes les préparations et la progression liées à cette opération seront perdues."
static func O() -> Dictionary: var o = Empire.V().get("op"); return o if o is Dictionary and Catalogue.de(str(o.get("id", ""))) else {}
static func en_cours() -> bool: return not O().is_empty()
static func id() -> String: return str(O().get("id", ""))
static func fiche() -> Dictionary: return Catalogue.de(id()) if en_cours() else {}
static func etapes() -> Array: return Catalogue.etapes(id()) if en_cours() else []
static func fois(k: String) -> int: return int(Empire.V().get("ops", {}).get(k, 0))

# ───── où en est-on
static func histoire(k := "") -> String: var q := k if k else id(); return q.trim_prefix("h_") if q.begins_with("h_") else ""
static func faite(i: int) -> bool:
	var h := histoire()
	if h: var e = Histoire.H().get("encours"); return O().ok.has("fin") or e is Dictionary and int(e.get("i", 0)) > i
	return O().ok.has(str(i))
static func rang() -> int:      # l'étape en cours ; autant que d'étapes : tout est fait
	var L := etapes(); for i in L.size(): if not faite(i): return i
	return L.size()
static func etape() -> Dictionary: var L := etapes(); var i := rang(); return L[i] if i < L.size() else {}
static func compte(i: int) -> Array:   # [fait, à faire]
	var e: Dictionary = etapes()[i]; var n: float = e.get("n", 1); if faite(i): return [n, n]
	return [0.0, n] if not e.has("m") else [clampf(mesure(e.m) - float(O().deb.get(str(i), 0.0)), 0.0, n), n]
static func titre() -> String: return "%s  ·  étape %d sur %d" % [fiche().n, mini(rang() + 1, etapes().size()), etapes().size()] if en_cours() else ""
static func ligne() -> String:
	var e := etape(); if e.is_empty(): return ""
	var c := compte(rang()); return e.t + (" (%s sur %s)" % ([Campagne.eur(c[0]), Campagne.eur(c[1])] if c[1] >= 1000 else [int(c[0]), int(c[1])]) if c[1] > 1 else "")
static func avance() -> float: var n := etapes().size(); return float(rang()) / n if n else 0.0
## les compteurs du jeu : un mot, ou « mot:détail »
static func mesure(m: String) -> float:
	var V := Empire.V(); var a := m.get_slice(":", 0); var b := m.get_slice(":", 1) if ":" in m else ""
	match a:
		"fois": var s := 0.0; for k in b.split(","): s += Conseils.fois(k); return s
		"casse": return float(Campagne.C.faits.get(b, 0))
		"gagne": return float(Campagne.C.gagne)
		"livre": return float(V.livre.n)
		"plants":
			var n := 0.0; for w in ["qg", "usine", "labo", "hangar", "siege"]: n += V[w].bacs.size() if V.has(w) and V[w].has("bacs") else 0
			return n
		"tenus": return float(Empire.tenus())
		"quartiers": return float(Territoire.nb())
		"commerces": return float(Empire.a_moi())
		"biens": return float(Immo.BIENS.keys().filter(func(k): return Immo.B(k).a_moi).size())
		"garages": return float(Garages.G.keys().filter(func(k): return Garages.a_moi(k)).size())
		"autos": return float(V.garage.size())
		"trouves": return float(V.trouves.size())
		"coups": return float(Histoire.H().get("coups", 0))
		"palier": return float(Palier.niv())
		"usine": return float(Usine.a_moi())
		"club": return float(Nuits.a_moi(b))
		"arts": return float(Nuits.gens("rubis").size() + Vols.L().size())
		"planque": return float(V.planque)
	return 0.0

static func petit(t: String) -> String: return t.left(1).to_lower() + t.substr(1)
# ───── commencer, noter, finir
## pourquoi on ne peut pas commencer : [raison, comment y remédier], ou [] quand tout est bon
static func empeche(k: String) -> Array:
	if en_cours() and id() != k: return ["« %s » est déjà en cours" % fiche().n, "Une seule grande activité à la fois pour le groupe. Finis-la, ou abandonne-la."]
	if en_cours(): return ["Déjà en cours", "Suis le point sur la carte."]
	if Empire.V().prison != null: return ["Tu es en prison", "Attends la sortie, paie l’avocat ou évade-toi."]
	return Catalogue.ferme(k)
static func commencer(k: String) -> bool:
	if empeche(k): return false
	var V := Empire.V(); var L := Catalogue.etapes(k); var o := {"id": k, "par": Reglages.pseudo(), "j": int(V.jour), "deb": {}, "ok": {}, "rate": 0, "stop": null}
	for i in L.size(): if L[i].has("m"): o.deb[str(i)] = 0.0 if L[i].get("abs", false) else mesure(L[i].m)
	if k.begins_with("b_") and Grand.G.has(k.trim_prefix("b_")): Grand.op(k.trim_prefix("b_"))
	V.op = o; var l: String = Catalogue.de(k).get("lieu", ""); if k.begins_with("b_"): l = k.trim_prefix("b_"); if Reseau.role != "invite": Campagne.C.cible = l
	if histoire(k): Histoire.H().encours = {"id": histoire(k), "i": 0, "n": int(Campagne.C.faits.get("banque", 0))}
	Empire.dire(Catalogue.de(k).n, "%s lance l’activité. Première étape : %s." % [o.par, petit(L[0].t)], "or"); Campagne.garder(); return true
## quelqu'un du groupe a fait le geste « k » (plan, repérer, matériel)
static func noter(k: String, qui := "") -> bool:
	if not en_cours() or histoire(): return false
	var L := etapes(); for i in L.size():
		if L[i].get("g", "") == k and not O().ok.has(str(i)): O().ok[str(i)] = qui if qui else Reglages.pseudo(); Campagne.garder(); return true
	return false
## le braquage prévu est joué : réussi, il ne reste que la fuite ; raté, on peut retenter
static func braque(l: String, ok: bool) -> void:
	if id() != "b_" + l: return
	if ok: noter("butin")
	else: O().rate = int(O().rate) + 1; Campagne.garder()
static func prepare(k: String, lieu := "") -> bool:   # une préparation faite pour ce lieu
	if not en_cours() or lieu and id() != "b_" + lieu: return false
	var L := etapes(); for i in L.size(): if L[i].get("g", "") == k and O().ok.has(str(i)): return true
	return false
## appelé deux fois par seconde chez l'hôte ; rend « etape » ou « fini » quand quelque chose a changé
static func avancer() -> String:
	if not en_cours() or Reseau.role == "invite": return ""
	var h := histoire(); if h:
		return _finir() if O().ok.has("fin") else ""       # ratée : on la relance quand on veut, le bouton reste là
	var L := etapes(); var o := O(); var r := ""; if L.is_empty(): Empire.V().op = null; return ""
	for i in L.size():
		if o.ok.has(str(i)) or not L[i].has("m"): continue
		if L[i].get("suite", false) and not range(i).all(func(z): return o.ok.has(str(z))): continue
		if mesure(L[i].m) - float(o.deb.get(str(i), 0.0)) >= float(L[i].get("n", 1)): o.ok[str(i)] = str(o.par) if not Reseau.a_plusieurs() else "l’équipe"; r = "etape"
	if o.ok.has(str(L.size() - 1)) and L[-1].get("tout", true) or range(L.size()).all(func(i): return o.ok.has(str(i))): return _finir()
	if r: Campagne.garder()
	return r
static func _finir() -> String:
	var k := id(); var F := fiche(); var V := Empire.V(); V.op = null; var S: Dictionary = V.get_or_add("ops", {}); S[k] = int(S.get(k, 0)) + 1
	var x := PRIME * float(F.diff) * (1.0 if S[k] == 1 else 0.4); Progression.gang(x); Empire.dire(F.n, "Activité terminée. Le gang gagne en notoriété : + %d." % int(x), "or"); Campagne.garder(); return "fini"
static func histoire_finie(k: String) -> void: if histoire() == k: O().ok.fin = 1; avancer()
static func ratee(k: String) -> void: if histoire() == k: O().rate = int(O().rate) + 1
## on lâche : les préparations et les étapes repartent de zéro. Ce qu'on possède ne bouge pas
static func abandonner() -> void:
	if not en_cours(): return
	var n: String = fiche().n; if histoire(): Histoire.H().encours = {}
	Empire.V().op = null; Empire.dire(n, "Activité abandonnée. Tu peux la recommencer depuis le début quand tu veux.", "aide"); Campagne.garder()

# ───── à plusieurs, on n'abandonne pas tout seul : V.op.stop = {par, nom, v: {joueur: oui ou non}}
static func demander_arret() -> bool:   # vrai : c'est abandonné tout de suite
	if not en_cours(): return false
	if not Reseau.a_plusieurs() or Reseau.nb() < 2 and Reseau.role == "hote": abandonner(); return true
	O().stop = {"par": Reseau.moi_i, "nom": Reglages.pseudo(), "v": {str(Reseau.moi_i): true}, "t": Empire.temps()}; return false
static func arret() -> Dictionary: var s = O().get("stop"); return s if s is Dictionary else {}
static func voter(oui: bool) -> void: var s := arret(); if s: s.v[str(Reseau.moi_i)] = oui
## chez l'hôte : 1 on arrête, -1 on continue, 0 on attend encore. n : combien de joueurs, t : secondes écoulées
static func depouiller(n: int, t: float) -> int:
	var s := arret(); if s.is_empty(): return 0
	if s.v.values().has(false): O().stop = null; return -1
	if s.v.size() >= n or t > 30.0: abandonner(); return 1
	return 0
