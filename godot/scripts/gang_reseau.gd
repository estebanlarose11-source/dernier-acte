class_name GangReseau extends Node
## Ce que tout le gang partage pendant une partie à plusieurs : l'heure, les stocks, les coins de vente, les commerces, la chaleur des quartiers…
## L'hôte tient les comptes. Un ami change les choses chez lui tout de suite, envoie la différence (« 800 € de moins dans cette caisse ») et l'hôte l'applique :
## deux amis peuvent agir en même temps sans s'effacer l'un l'autre. Ce nœud est toujours là ; les messages de la rue passent par lui jusqu'à VilleReseau.
const PARTAGE := ["flash", "renom", "palmares", "propre", "declare", "fisc", "luxe", "drogue", "reserve", "points", "clubs", "nuits", "techno", "commerces", "biens", "montres", "rackets", "vides", "rayons", "scenes", "rep", "cartel", "gangs", "rivaux", "alerte", "alertes", "adj", "bilans", "attaque", "convoi", "commande", "fourn", "nadir", "tuyaux", "vip", "fourgon", "chaleur", "arrose", "dab", "sacs_planque", "reperes", "acces", "chantages", "usine", "labo", "qg", "hangar", "siege", "palier", "livre", "voies", "fait", "enquete", "territoire", "roles", "coup", "coup_j", "histoire", "memoire", "rencontre", "recents", "temoin_j", "fouille_j", "mandat", "blason", "domaine", "garages", "trouves", "op", "ops", "gros", "vitrine", "caisse", "props", "salaries", "services"]
const ABSOLU := {"part": 1, "ferme": 1, "repos": 1, "jour": 1, "der": 1, "libre": 1, "arrose": 1, "fin": 1, "vides": 1, "rayons": 1, "nadir": 1, "garde_j": 1, "apero_j": 1, "achat_j": 1, "treve": 1, "dit": 1, "coup_j": 1, "cartel_j": 1, "recents": 1, "temoin_j": 1, "fouille_j": 1, "mandat": 1, "ch": 1, "etp": 1, "reste": 1, "qz": 1, "att": 1, "mal": 1, "paye": 1, "eau": 1, "op": 1, "gros": 1, "vitrine": 1, "hist": 1, "services": 1, "ops": 1, "jd": 1, "loy": 1, "alerte": 1, "alertes": 1, "adj": 1, "bilans": 1, "revanche": 1, "offre": 1, "guerre": 1, "guerre_j": 1}      # des dates : on les remplace, on ne les additionne pas
var ref := {}              # ami : l'état du gang tel qu'on l'a envoyé ou reçu la dernière fois
var attente: Array = []    # ami : [numéro, différences] pas encore confirmées
var num := 0
var _lu := {}              # hôte : pair -> dernier numéro appliqué
var _t := 0.0
var _th := 0.0
var _hash := 0

func _ready() -> void: name = "Gang"; process_mode = PROCESS_MODE_ALWAYS; Empire.nouvelle.connect(func(t: String, x: String, g: String): if Empire.tourne and Reseau.role == "hote": for p in Reseau.amis: nouvelle.rpc_id(p, t, x, g))
var _sauf := false          # invité : ce que l'hôte sait de mon invincibilité
func vider() -> void: _sauf = false; ref = {}; attente = []; num = 0; _lu = {}; _hash = 0
func photo() -> Dictionary:
	var V := Empire.V(); var r := {}
	for k in PARTAGE: if V.has(k): r[k] = V[k].duplicate(true) if V[k] is Dictionary or V[k] is Array else V[k]
	return r
static func ecart(a: Dictionary, b: Dictionary, ch := [], R := []) -> Array:
	for k in b:
		var c := ch + [k]; var y = b[k]
		if not a.has(k): R.append([c, "=" if ABSOLU.has(k) or ABSOLU.has(ch[0] if ch else "") else "n", y]); continue
		var x = a[k]
		if x is Dictionary and y is Dictionary: ecart(x, y, c, R)
		elif (x is int or x is float) and (y is int or y is float):
			if x != y: R.append([c, "=", y] if ABSOLU.has(k) or ABSOLU.has(ch[0] if ch else "") else [c, "+", y - x])
		elif typeof(x) != typeof(y) or x != y: R.append([c, "=", y])
	for k in a: if not b.has(k): R.append([ch + [k], "-", null])
	return R
## recopier b dans a sans changer les objets de a : une page ouverte garde les siens
static func fondre(a: Dictionary, b: Dictionary) -> void:
	for k in a.keys(): if not b.has(k): a.erase(k)
	for k in b:
		if a.get(k) is Dictionary and b[k] is Dictionary: fondre(a[k], b[k])
		else: a[k] = b[k]
static func appliquer(V: Dictionary, R: Array) -> void:
	for q in R:
		if not q is Array or q.size() != 3 or not q[0] is Array or q[0].is_empty() or q[0].size() > 8 or not q[0][0] in PARTAGE: continue
		var c: Array = q[0]; var d = V
		for i in c.size() - 1:
			d = d.get(c[i]) if d is Dictionary else null
			if d == null: break
		if not d is Dictionary: continue
		var k = c[-1]
		match q[1]:
			"-": d.erase(k)
			"n":   # une chose nouvelle : si un autre ami l'a créée au même instant, on ajoute au lieu d'effacer la sienne
				var x = d.get(k); var y = q[2]
				if x is Dictionary and y is Dictionary and x.has("g") and y.has("g"): Empire.melanger(d, k, float(y.g), float(y.get("pur", 0.5)))
				elif c.size() > 1 and (x is int or x is float) and (y is int or y is float): d[k] = x + y
				else: d[k] = y.duplicate(true) if y is Dictionary or y is Array else y
			"+":
				var x = d.get(k, 0); if not (x is int or x is float) or not (q[2] is int or q[2] is float): continue
				d[k] = maxf(0, x + q[2]) if x >= 0 and not (x is int and q[2] is int) else (maxi(0, x + q[2]) if x is int and q[2] is int and x >= 0 else x + q[2])
			"=": if c.size() > 1 or not d.has(k) or d[k] == null or q[2] == null or typeof(d[k]) == typeof(q[2]): d[k] = q[2].duplicate(true) if q[2] is Dictionary or q[2] is Array else q[2]

func _process(dt: float) -> void:
	if Reseau.role == "": if ref or _lu: vider()
	if not Reseau.a_plusieurs(): return
	_retours(); _t += dt; _th += dt; var hote: bool = Reseau.role == "hote"
	if hote and not dehors(0) and not Reseau._sim() and Reseau.amis.values().any(func(a): return a.lieu == "ville"): Empire.avancer(dt * 24.0 / JeuVille.JOUR)   # l'hôte est dans la planque, ses amis sont dehors : le temps passe quand même
	if _t < 0.25: return
	_t = 0.0
	if not hote: pousser(); if _sauf != Triche.invincible: _sauf = Triche.invincible; envoyer(0, "sauf", [_sauf])
	if not hote: return
	Tresor.exposer(); Comptes.tic(); var S := photo(); var h := S.hash(); var V := Empire.V()
	for p in Reseau.amis:
		var a: Dictionary = Reseau.amis[p]; var n: int = _lu.get(p, 0)
		if h != _hash or a.get("gang_n", -1) != n: a.gang_n = n; etat.rpc_id(p, S, n, V.jour, V.heure)
		elif _th > 1.0: horloge.rpc_id(p, V.jour, V.heure)
	_hash = h; if _th > 1.0: _th = 0.0
var _la := {}
func _retours() -> void:      # quelqu'un vient d'arriver : ce qui était en route vers lui repart
	for q in Reseau.amis.values(): if not _la.has(q.n) and pair_de(int(q.i)): _la[q.n] = 1; Comptes.revenu(int(q.i), str(q.n))
	for n in _la.keys(): if not Reseau.amis.values().any(func(q): return q.n == n): _la.erase(n)
func dehors(i: int) -> bool: return is_instance_valid(Reseau.rue) if i == Reseau.moi_i else Reseau.amis.values().any(func(a): return a.i == i and a.lieu == "ville")
func pousser() -> void:
	if ref.is_empty(): return
	var S := photo(); var R := ecart(ref, S); if R.is_empty(): return
	num += 1; attente.append([num, R]); ref = S; change.rpc_id(1, num, R)
@rpc("authority", "reliable") func etat(S: Dictionary, n: int, j: int, h: float) -> void:
	pousser(); attente = attente.filter(func(q): return q[0] > n); var V := Empire.V()
	var P := {}; for k in PARTAGE: if V.has(k): P[k] = V[k]
	fondre(P, S); for k in PARTAGE:
		if P.has(k): V[k] = P[k]
		else: V.erase(k)
	for q in attente: appliquer(V, q[1])
	V.jour = j; V.heure = h; ref = photo()
@rpc("authority", "reliable") func horloge(j: int, h: float) -> void: var V := Empire.V(); if V.jour != j or absf(V.heure - h) > 0.04: V.jour = j; V.heure = h
@rpc("authority", "reliable") func nouvelle(t: String, x: String, g: String) -> void: Empire.nouvelle.emit(t, x, g)
@rpc("any_peer", "reliable") func change(n: int, R: Array) -> void:
	var p := multiplayer.get_remote_sender_id(); if Reseau.role != "hote" or not Reseau.amis.has(p) or R.size() > 400: return
	appliquer(Empire.V(), R); _lu[p] = n
## l'expérience et les statistiques d'un ami comptent dans la campagne de l'hôte
@rpc("any_peer", "reliable") func gagne(s: String, q: float) -> void: var p := multiplayer.get_remote_sender_id(); if Reseau.role == "hote" and Reseau.amis.has(p) and Progression.SOURCES.has(s): Progression.gain(s, Reseau.amis[p], clampf(q, 0, 1))
@rpc("any_peer", "reliable") func compte(k: String, x: float) -> void: var p := multiplayer.get_remote_sender_id(); if Reseau.role == "hote" and Reseau.amis.has(p) and k.length() < 16: Empire.stat(k, x, Reseau.amis[p])

# ───── d'un joueur à un autre, par son numéro (0 : l'hôte)
func pair_de(i: int) -> int:
	for p in Reseau.amis: if Reseau.amis[p].i == i: return int(Reseau.amis[p].get("p", p))
	return 0
func _qui() -> Dictionary:   # l'ami qui vient d'envoyer un message
	var s := multiplayer.get_remote_sender_id()
	for p in Reseau.amis: if int(Reseau.amis[p].get("p", p)) == s: return Reseau.amis[p]
	return {}
func envoyer(i: int, n: String, a: Array) -> void: var p := pair_de(i); if p: message.rpc_id(p, n, a)
func a_tous(n: String, a: Array) -> void: for q in Reseau.amis.values(): envoyer(q.i, n, a)
@rpc("any_peer", "reliable") func message(n: String, a: Array) -> void:
	var q := _qui(); if q.is_empty(): return
	if n == "annonce": Reseau.mot(str(a[0]), str(a[1])); return
	if n == "menu" and Reseau.role == "hote": var r := Triche.demande(int(q.i), str(a[0])); envoyer(int(q.i), "menu_r", r); return      # le mode menu d'un ami : c'est l'hôte qui décide
	if n == "menu_r": if int(q.i) == 0: PanneauHote.reponse(str(a[0]), str(a[1])); return
	if n == "sauf": if Reseau.role == "hote": Reseau.sauf[int(q.i)] = bool(a[0]) and Reseau.droit_de(int(q.i)) > 0; return
	if n in ["argent", "argent_rendu", "caisse_note", "caisse_retrait", "cadeau", "cadeau_fini", "cadeau_rep", "cadeau_livre", "cadeau_ok"]: Comptes.recu(int(q.i), str(q.n), n, a); return
	if is_instance_valid(Reseau.rue): Reseau.rue.recu(int(q.i), n, a)
@rpc("any_peer", "unreliable_ordered", "call_remote", 3) func moi_ici(a: PackedFloat32Array) -> void:
	var q := _qui(); if q.is_empty(): return
	q.lieu = "ville"; if is_instance_valid(Reseau.rue): Reseau.rue.ami_ici(int(q.i), a)
@rpc("any_peer", "unreliable_ordered", "call_remote", 4) func ma_rue(a: PackedFloat32Array) -> void: var q := _qui(); if q and is_instance_valid(Reseau.rue): Reseau.rue.rue_de(int(q.i), a)
@rpc("any_peer", "unreliable_ordered", "call_remote", 5) func fourgon(d: Dictionary) -> void: var q := _qui(); if q and is_instance_valid(Reseau.rue): Reseau.rue.jv.fourgon.recopier(int(q.i), d)
## donner de l'argent à un ami
func donner(i: int, x: float) -> bool: return Comptes.virer(i, x)
