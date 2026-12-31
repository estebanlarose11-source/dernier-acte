class_name Sorties extends Node3D
## Ce qu'on fait dehors quand on ne braque pas : manger, se faire une tête, s'entraîner, parier au basket, fouiner sur le port, sortir sa voiture de la fourrière.
## Les salles sont dans Salle, le port et le terrain dans Places, les pages dans MenuVille. Règles et petits jeux ici.
const CARTES := {   # type -> [plat, prix, santé, heures sans fatigue]
	"kebab": [["Kebab complet", 8, 35, 5.0], ["Assiette mixte", 14, 55, 7.0], ["Barquette de frites", 4, 15, 2.0]],
	"burger": [["Menu Royal", 11, 45, 6.0], ["Menu Géant", 15, 60, 8.0], ["Milkshake", 5, 15, 2.0]],
	"cafe": [["Expresso", 2, 5, 2.0], ["Croque-monsieur", 8, 30, 4.0], ["Blanquette du jour", 12, 50, 7.0]],
	"resto": [["Entrecôte et son vin", 45, 80, 10.0], ["Homard", 78, 100, 14.0], ["Tarte maison", 12, 25, 3.0]]}
const EMPORTER := 9.0          # un casse-croûte à garder sur soi (touche H)
const POCHE := 3
const COUPE := 60.0
const TETES := {false: ["Male_Adult_18", "Male_Adult_04", "Male_Adult_13", "Male_Adult_10", "Male_Adult_05", "Male_Adult_08", "Male_Adult_01", "Male_Adult_20"], true: ["Female_Adult_13", "Female_Adult_09", "Female_Adult_04", "Female_Adult_01", "Female_Adult_08", "Female_Adult_11", "Female_Adult_15", "Female_Adult_05"]}
const SEANCE := 20.0
const FORCE_MAX := 10.0
const TOURNEE := 120.0
const MISES := [20.0, 100.0, 500.0]
const PARTIES := 3             # par jour
const MANIFESTE := 400.0
const CARGO := 2               # voitures embarquées par jour
const ARRIVAGES := [["Des cartons de téléphones", {"mobile": 5, "tablette": 2}], ["Du matériel informatique", {"ordinateur": 2, "casque": 4}], ["Des consoles", {"console": 4, "casque": 2}], ["Des cigarettes de contrebande", {"cartouche": 14}], ["Du vin et du champagne", {"champagne": 6, "whisky": 5}], ["Des baskets de collection", {"baskets": 7}], ["De la maroquinerie", {"sac_luxe": 3, "blouson": 3}], ["Du parfum", {"parfum": 8}]]
const BIERE := 4.0
const SOIN := 25.0
const TROUSSE := 60.0
const TROUSSES := 2
const VITAMINES := 15.0
const SANDWICH := 6.0
const TICKET := 5.0
const RECEL := 0.75            # ce que paie le type du fond, sur le prix d'Odette
var jv: JeuVille
var ivre := 0.0                # verres dans le sang ; un de moins par minute et demie
var soupcon := 0.0             # voler dans les rayons
var regard := 0.0
var _dard: MeshInstance3D
var _queue: MeshInstance3D
var _plantes: Array = []
var mode := ""                 # assis, banc, tapis, sac, coupe, vol, basket
var jauge = null               # {a, v, z, t} : l'aiguille à arrêter
var fin := 0.0                 # compte à rebours du geste en cours
var _plat = null
var _place = null              # la chaise prise
var _i := 0                    # la machine choisie
var _n := 0                    # répétitions qui restent
var _pts := 0.0
var _tot := 0
var _lev := 0.0
var _mise := 0.0
var _adv := 0
var _balle: MeshInstance3D
var _vol := {}                 # le tir en l'air : {t, a, b, ok}
var _tp := 0.0
var _malik: MeshInstance3D

func _init(v: JeuVille) -> void: jv = v; name = "Sorties"
func V() -> Dictionary: return jv.V
func salle() -> Salle: return jv.piece as Salle
static func juste(j: Dictionary) -> float: return clampf(1.0 - maxf(0, absf(j.a - j.z) - 0.04) / 0.26, 0.0, 1.0)

# ───── ce que ça change
## bien nourri : on récupère plus vite et on court plus longtemps
func repu() -> bool: return Empire.temps() < float(V().repas)
func souffle() -> float: return (1.0 + 0.05 * float(V().cardio)) * (1.25 if repu() else 1.0) * (1.15 if Empire.temps() < float(V().repos) else 1.0)
func poing() -> float: return Conso.force() + (0.08 if Societes.a("c_sport") else 0.0) + 0.18 * Roles.force("bras") +  0.06 * float(V().force) + 0.08 * ivre
func gagner(k: String, x: float) -> void:
	if int(V().sport[k]) == int(V().jour): jv.dire("Tu as déjà travaillé ça aujourd’hui : le corps a besoin de repos", "aide"); return
	V().sport[k] = int(V().jour); var a := int(V()[k]); V()[k] = minf(FORCE_MAX, float(V()[k]) + x); var b := int(V()[k]); jv.sons.jouer("ok")
	if b > a: jv.hud.carte("Force %d" % b if k == "force" else "Souffle %d" % b, "La Forge", "Tes coups font %d %% de dégâts en plus" % int(6 * b) if k == "force" else "Tu cours %d %% plus longtemps" % int(5 * b))
	else: jv.dire("Bonne séance. Encore un effort et tu passes un cap" if V()[k] < FORCE_MAX else "Tu es au sommet de ta forme", "or")
	jv.garder()

# ───── entrer
static func ouvert(k: String, h: float) -> bool: var S: Dictionary = Salle.LIEUX[k]; return h >= S.de and h < S.a or S.a > 24 and h < S.a - 24
func ferme(k: String) -> bool: return not ouvert(k, V().heure)
func brule(k: String) -> bool: return V().jour < float(V().vides.get("caisse_" + k, 0))   # on vient d'y vider la caisse
func porte(k: String, e: float) -> Dictionary:
	var ch: Dictionary = Campagne.C.get("charge", {}); if ch.get("k", "") == k and ch.etat == "chargee": return JeuVille._a("range", "Ranger la marchandise en réserve", e, 3.0, _ranger_soc.bind(k))
	var S: Dictionary = Salle.LIEUX[k]; var moi: bool = V().commerces.has(k) and V().commerces[k].a_moi
	if not ferme(k): return JeuVille._a(k, "Entrer : " + S.n + (" (à toi)" if moi else ""), e, 0.35, entrer.bind(k, false))
	if moi: return JeuVille._a(k, "Fermé : voir tes comptes", e, 0.3, func(): jv.ouvrir("commerce", k))
	return JeuVille._a("maison", "%s : fermé jusqu’à %d h. Forcer la porte" % [S.n, S.de], e, 5.0 * Progression.duree_serrure() * (1.0 - 0.09 * Campagne.niv("crochets")), entrer.bind(k, true))
func entrer(k: String, casse: bool) -> void:
	if jv.vie.etoiles and (jv.vie.vus or k != "c_salon"): jv.dire("Pas avec la police aux trousses", "bad"); return
	if brule(k): jv.dire("« Toi ? Dehors, ou j’appelle la police ! »" if not casse else "Ils ont changé les serrures depuis ta visite", "bad"); return
	jv.noir(func(): _entree(k, casse))
func _entree(k: String, casse: bool) -> void:
	jv.bat = jv.ville.lieux[k]; var S := Salle.new(k, jv.ville.nuit, casse); jv._dedans(S, S.pts.entree, PI); jv.hud.carte(S.LIEUX[k].n, "", "")
	if casse: jv.dire("Personne. La caisse est derrière le comptoir", "aide"); if randf() < 0.45: jv.alerte = 14.0; jv.dire("Une alarme ! Elle sonnera dans 14 secondes", "bad")
func quitter() -> void: lever(); jv.sortir()
# ───── les entreprises du gang : entrer, servir, prendre la caisse, parler à un employé, rapporter la marchandise
func entrer_soc(k: String) -> void:
	if jv.vie.etoiles and jv.vie.vus: jv.dire("Pas avec la police aux trousses", "bad"); return
	jv.noir(func(): jv.bat = jv.ville.lieux[k]; var S: Etablissement = Etablissement.new(k, jv.ville.nuit); jv._dedans(S, S.pts.entree, PI); jv.hud.carte(S.nom, "", ""))
func _etabli(S: Etablissement, q: Vector3, A: Callable) -> void:
	var c: Dictionary = Societes.C(S.soc); var ouvre := func(): jv.ouvrir("commerce", S.soc)
	var e := _pres(q, S.pts.bureau)
	if not c.a_moi and minf(e, _pres(q, S.pts.comptoir)) < 1.7: A.call("bureau", "Parler affaires avec le patron", 0.5, 0.3, ouvre)
	if not c.a_moi: return
	if e < 1.5: A.call("bureau", "Gérer l’entreprise", e, 0.3, ouvre)
	var ch: Dictionary = Campagne.C.get("charge", {}); if ch.get("k", "") == S.soc and ch.etat == "chargee": A.call("range", "Ranger la marchandise en réserve", 0.2, 3.0, _ranger_soc.bind(S.soc))
	e = _pres(q, S.pts.comptoir + Vector3(0, 0, -1.8)); var f := _pres(q, S.pts.comptoir)
	if minf(e, f) < 1.3:
		if c.caisse >= 1 and Societes.auto(S.soc) < 3: A.call("caisse", "Prendre la recette : %s" % Campagne.eur(c.caisse), 0.6, 1.0, func(): var x := Societes.encaisser(S.soc); jv.sons.jouer("billets"); jv.geste("paie"); jv.dire("%s portés à la banque" % Campagne.eur(x), "or"))
		elif c.aide <= 1.0 and Empire.ouvert(S.soc): A.call("sert", "Servir les clients", 0.7, 6.0, func(): Societes.aider(S.soc); jv.sons.jouer("ok"); jv.dire("Pour quelques heures, la boutique tourne grâce à toi", "or"))
	for p in S.equipe: e = _pres(q, p.p); if e < 1.2: A.call("gens_" + str(p.id), "Parler à %s" % p.nom, e + 0.3, 0.3, func(): PagesSoc.qui = p.id; jv.ouvrir("commerce", S.soc))
func aller_charger(k: String) -> void:
	Campagne.C.charge = {"k": k, "etat": "chercher"}; jv.fermer(); jv.guide.aller(jv.ville.lieux.port.porte, "La marchandise, au port"); jv.dire("Va la chercher au port : 24 % moins cher que livrée", "aide"); Campagne.garder()
func charger_soc() -> void:
	var ch: Dictionary = Campagne.C.charge; var p := Societes.prix_stock(ch.k, false); if p < 1: Campagne.C.charge = {}; jv.dire("La réserve est déjà pleine", "aide"); return
	if not Empire.payer(p): jv.dire("Pas assez d’argent : il faut %s" % Campagne.eur(p), "bad"); return
	Societes._dep(ch.k, p); ch.etat = "chargee"; ch.q = Societes.manque(ch.k); jv.sons.jouer("zip"); jv.guide.aller(jv.ville.lieux[ch.k].porte, Empire.COMMERCES[ch.k].n); jv.dire("Chargé. Rapporte tout à l’entreprise", "or"); Campagne.garder()
func _ranger_soc(k: String) -> void:
	var ch: Dictionary = Campagne.C.charge; Campagne.C.charge = {}; Societes.C(k).stock = minf(Societes.reserve(k), Societes.C(k).stock + float(ch.q)); jv.sons.jouer("ok"); jv.dire("La réserve est pleine", "or"); Campagne.garder()

# ───── ce qu'on peut faire dans une salle
func dedans(p: Vector3) -> Array:
	var S := salle(); var q := p - S.o; var L := []; var A := func(id: String, t: String, d: float, dur: float, f: Callable) -> void: L.append(JeuVille._a(id, t, d, dur, f))
	if mode: return gestes()
	var e := q.distance_to(S.pts.sortie); if e < 1.7: A.call("sortie", "Sortir", e, 0.35, quitter)
	if S is Etablissement: _etabli(S, q, A); return L
	if S is Horlogerie: _horloger(S, q, A); return L
	if S is Armurerie: _armurier(S, q, A); return L
	if S.ferme:
		if S.pts.has("caisse") and _pres(q, S.pts.caisse) < 1.9 and not brule(S.cle): A.call("tiroir", "Forcer la caisse", 0.5, 4.5 * Progression.duree_serrure(), _forcer)
		if S is Magasin: _rayons(S, q, A)
		return L
	if S.pts.has("bureau") and q.distance_to(S.pts.bureau) < 1.5 and Empire.COMMERCES.has(S.k): A.call("bureau", "Entrer dans le bureau" if V().commerces[S.k].a_moi else "Parler affaires avec le patron", 0.4, 0.3, func(): jv.ouvrir("commerce", S.k))
	if S.peur: return L
	if S is Magasin: _magasin(S, q, A); return L
	e = q.distance_to(S.pts.comptoir)
	match S.type:
		"coiffeur": if e < 2.6: A.call("comptoir", "S’asseoir dans le fauteuil", e, 0.4, asseoir_coupe)
		"sport":
			var paye: bool = int(V().sport.jour) == int(V().jour)
			if e < 1.8: A.call("comptoir", "La séance est payée. Au travail !" if paye else "Payer la séance : %s" % Campagne.eur(SEANCE), e, 0.3, payer_seance)
			for i in 2: if q.distance_to(S.couche(i) + Vector3(0.1, 0, 0)) < 1.4: A.call("banc%d" % i, "Développé couché" if paye else "Paie d’abord la séance à l’accueil", 0.6, 0.4, _machine.bind("banc", i))
			for i in 2: if q.distance_to(S.pts.halt[i]) < 1.3: A.call("halt%d" % i, ["Soulever les haltères", "Haltères : les épaules"][i] if paye else "Paie d’abord la séance à l’accueil", 0.5, 0.4, _machine.bind(["curls", "epaules"][i], i))
			for i in [0, 2]: if q.distance_to(S.pts.tapis[i]) < 1.4: A.call("tapis%d" % i, "Courir sur le tapis" if paye else "Paie d’abord la séance à l’accueil", 0.6, 0.4, _machine.bind("tapis", i))
			for i in 2: if q.distance_to(S.pts.sacs[i]) < 1.5: A.call("sac%d" % i, "Travailler au sac" if paye else "Paie d’abord la séance à l’accueil", 0.6, 0.4, _machine.bind("sac", i))
		_: if e < 2.1: A.call("comptoir", "Commander", e, 0.3, func(): jv.ouvrir("manger"))
	return L
static func _pres(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func gestes() -> Array:
	if mode == "travail": return []
	if jauge: return [JeuVille._a("jauge", {"banc": "Pousser", "curls": "Monter les haltères", "epaules": "Pousser vers le haut", "tapis": "Garder le rythme", "sac": "Frapper", "basket": "Tirer", "flech": "Lancer", "billard": "Jouer le coup"}.get(mode, "Maintenant"), 0.0, 0.0, valider)]
	if mode == "assis": return [JeuVille._a("lever", "Se lever", 0.0, 0.3, lever)]
	return []
func _fixer(p: Vector3, cap: float, an := "", oeil := 0.0) -> void:
	var j = jv.j; jv.armes.ranger(); j.poser(p, cap); j.cloue = true; j.an = an; j.oeil = oeil; j.collision_mask = 0; j.bas = false; j.lev = 0.0; j.hausse = 0.0
func lever() -> void:
	if mode == "travail": jv.ouvrage.arreter(); return
	var j = jv.j; var m := mode; mode = ""; jauge = null; _plat = null; if not j.cloue: return
	j.cloue = false; j.an = ""; j.oeil = 0.0; j.hausse = 0.0; j.collision_mask = 17; if m in ["flech", "billard"]: _ranger_jeux()
	var S := salle()
	if jv.piece is Logis: j.poser(jv.piece.o + jv.piece.pts.debout, j.lacet)
	if S == null: return
	var p = j.position - S.o; p.y = 0.0
	match m:
		"assis": if _place: _place.pris = false; p.x -= signf(p.x if absf(p.x) > 0.1 else 1.0) * 0.85; if absf(p.x) > S.W / 2 - 0.5: p.x = 0.0
		"banc": S.reposer(_i); p = S.couche(_i) + Vector3(0.45, 0, 0)
		"tapis": p = S.pts.tapis[_i] + Vector3(0, -0.2, 1.4)
		"coupe": p = S.pts.reveil
		"flech", "billard": p = S.pts[m]
	j.poser(S.o + p, j.lacet)

# ───── manger
func commander(i: int, emporter := false) -> bool:
	var S := salle(); if emporter:
		if int(V().encas) >= POCHE or not Empire.payer(EMPORTER, false, "sale"): return false
		V().encas = int(V().encas) + 1; jv.garder(); return true
	var P: Array = CARTES[S.type][i]; var x := 0.0 if V().commerces.has(S.k) and V().commerces[S.k].a_moi else float(P[1])
	if x > 0 and not Empire.payer(x, false, "sale"): return false
	var L := S.places.filter(func(q): return not q.pris); jv.fermer(); if L.is_empty(): _manger(P); return true
	var p = jv.j.position - S.o; L.sort_custom(func(a, b): return a.p.distance_to(p) < b.p.distance_to(p)); _place = L[0]; _place.pris = true; _fixer(S.o + _place.p, _place.r, "assis", 1.22); mode = "assis"; _plat = P; fin = 9.6; jv.j.pitch = -0.25; _bouchees = 1; jv.geste(manche(P[0])[0], manche(P[0])[1]); jv.dire("%s. Bon appétit" % P[0], "aide"); return true
## ce qu'on a dans les mains selon le plat
const PLATS := {"Kebab": ["mange", "sandwich"], "Assiette": ["mange", "sandwich"], "Barquette": ["mange", "frites"], "Menu": ["mange", "burger"], "Milkshake": ["trinque", "cafe"], "Expresso": ["trinque", "cafe"], "Croque": ["mange", "sandwich"], "Tarte": ["mange", "gateau"], "Homard": ["trinque", "verre"], "Entrecôte": ["trinque", "verre"], "Casse": ["mange", "sandwich"], "Chez": ["mange", "sandwich"], "Café": ["trinque", "cafe"], "Bière": ["boit", ""], "Beignet": ["mange", "beignets"], "Gaufre": ["mange", "gaufre"], "Gâteau": ["mange", "gateau"]}
static func manche(n: String) -> Array:
	for k in PLATS: if n.begins_with(k): return PLATS[k]
	return ["mange", "sandwich"]
var _bouchees := 0
func _manger(P: Array) -> void:
	if mode != "assis": var M := manche(P[0]); jv.geste(M[0], M[1])
	V().sante = minf(100.0, V().sante + P[2]); V().repas = minf(Empire.temps() + 16.0, maxf(Empire.temps(), float(V().repas)) + P[3]); jv.sons.jouer("ok"); jv.dire("+ %d santé. Tu tiendras mieux à la course pendant %d h" % [int(P[2]), roundi(float(V().repas) - Empire.temps())], "or"); Empire.stat("repas", 1); jv.garder()
func encas() -> void:   # touche H
	if int(V().trousse) > 0 and V().sante < 60.0: V().trousse = int(V().trousse) - 1; V().sante = minf(100.0, V().sante + 70.0); jv.geste("bande"); jv.dire("Bandages et désinfectant : + 70 santé", "or"); jv.garder(); return
	if int(V().encas) <= 0: jv.dire("Rien à manger sur toi. Les restaurants vendent à emporter", "aide"); return
	V().encas = int(V().encas) - 1; _manger(["Casse-croûte", 9, 35, 3.0])
## au café, on paie à boire à tout le monde et quelqu'un parle
func tournee() -> bool:
	if int(V().tournee) == int(V().jour) or not Empire.payer(TOURNEE, false, "sale"): return false
	V().tournee = int(V().jour); jv.fermer(); var F := jv.fourgon; var L := range(F.A.size()).filter(func(i): return not F.A[i].k in F.V().vus)
	if L and randf() < 0.5: var k: String = F.A[L.pick_random()].k; F.V().vus.append(k); jv.gps = jv.ville.lieux[k].porte if jv.ville.lieux.has(k) else null; jv.hud.carte("Un tuyau", "« Le fourgon blindé s’arrête là, tous les matins »", CarteVille.nom(k)); return true
	var M := jv.ville.bats.filter(func(o): return o.genre in ["villa", "maison"] and jv._cambriolable(o) and not jv.vide(o) and not jv.repere(o)); if M.is_empty(): return true
	var o: Dictionary = M.pick_random(); for i in 6: var z: Dictionary = M.pick_random(); if z.genre == "villa": o = z
	jv.reperer(o); jv.gps = o.porte; jv.dire("« Une belle maison, et le propriétaire parle trop. » L’adresse est sur ton radar", "or"); return true

# ───── bars, pharmacies, supérettes
## l'horloger : regarder, acheter, ou casser le verre
func _horloger(S: Horlogerie, q: Vector3, A: Callable) -> void:
	var libre := S.ferme or S.peur
	if libre and S.pts.has("caisse") and _pres(q, S.pts.caisse) < 1.9 and not S.get_meta("caisse", false): A.call("tiroir", "Forcer la caisse", 0.6, 3.5 * Progression.duree_serrure(), func(): S.set_meta("caisse", true); _forcer())
	if not libre: var e := _pres(q, S.pts.comptoir); if e < 1.7: A.call("comptoir", "Parler à l’horloger", e, 0.3, func(): jv.ouvrir("horloger"))
	for i in S.vitrines.size():
		var v: Dictionary = S.vitrines[i]; if v.cassee: continue
		var e := _pres(q, v.c); var dev: float = _pres(q, v.p); if minf(e, dev) > 1.15: continue
		if libre: A.call("vit%d" % i, "Casser la vitrine", dev * 0.6, 1.1, casser_vitrine.bind(i)); continue
		var k: String = v.L[0][0]; var d := 9.0; for x in v.L: var a: float = _pres(q, x[1].position) + 0.6 * (1.0 - jv.j.avant().dot((x[1].position - q).normalized())); if a < d: d = a; k = x[0]
		A.call("vit%d" % i, "Regarder : %s, %s" % [Montres.nom(k), Campagne.eur(Montres.prix(k))], dev * 0.6, 0.3, func(): jv.ouvrir("montre", k))
## l'armurier : lui parler, regarder une arme, ou la nuit décrocher ce qui n'est pas derrière le verre blindé
func _armurier(S: Armurerie, q: Vector3, A: Callable) -> void:
	if S.ferme and S.pts.has("caisse") and _pres(q, S.pts.caisse) < 1.9 and not S.get_meta("caisse", false): A.call("tiroir", "Forcer la caisse", 0.6, 3.5 * Progression.duree_serrure(), func(): S.set_meta("caisse", true); _forcer())
	if not S.ferme: var e := _pres(q, S.pts.comptoir); if e < 1.8: A.call("comptoir", "Parler à %s" % S.qui, e * 0.5, 0.3, func(): jv.ouvrir("armurier"))
	for i in S.expo.size():
		var x: Dictionary = S.expo[i]; if x.has("pris"): continue
		var d := _pres(q, x.p) + (0.0 if S.ferme else 0.25); if d > (1.3 if x.verre or S.ferme else 0.0): continue
		var r := d + 0.8 * (1.0 - jv.j.avant().dot((x.c - q - Vector3.UP * 1.6).normalized()))
		if not S.ferme: A.call("arme%d" % i, "Regarder : %s, %s" % [Donnees.ARMES[x.k].n, "déjà à toi" if x.k in Campagne.C.armes else Campagne.eur(Campagne.ARSENAL[x.k][0])], r, 0.3, func(): jv.ouvrir("arme_v", x.k))
		elif Campagne.ARSENAL[x.k][0] < Armurerie.BLINDE: A.call("arme%d" % i, "Prendre : " + Donnees.ARMES[x.k].n, r, 1.6, voler_arme.bind(i))
func voler_arme(i: int) -> void:
	var S: Armurerie = jv.piece; var k := S.decrocher(i); jv.sons.jouer("verre"); V().vides["caisse_" + S.cle] = V().jour + Armurerie.REVENIR
	if not k in Campagne.C.armes: Campagne.C.armes.append(k); Campagne.prendre(k); jv.dire("%s : à toi" % Donnees.ARMES[k].n, "or")
	else: Campagne.C.argent += minf(Campagne.ARSENAL[k][0] * 0.25 + 60.0, maxf(0.0, Campagne.coffre() - Campagne.C.argent)); jv.dire("Tu l’avais déjà : revendue en pièces", "or")
	if not S.has_meta("gagne"): S.set_meta("gagne", true); Progression.gain("maison", "", 1.0); jv.chauffe_en(jv.bat.porte, 12.0)
	jv.armes.neuves(); jv.garder()
func braquer_horloger() -> void:
	var S: Horlogerie = jv.piece; jv.fermer(); S.peur = true; V().vides["caisse_" + S.cle] = V().jour + 4; jv.sons.jouer("sting"); jv.dire("« Prenez tout ! » L’alarme part : la police arrive dans 25 secondes", "bad"); jv.alerte = 25.0; jv.garder()
func casser_vitrine(i: int) -> void:
	var S: Horlogerie = jv.piece; var L := S.casser(i); if L.is_empty(): return
	jv.sons.jouer("verre"); V().vides["caisse_" + S.cle] = V().jour + 4; var B: Dictionary = V().get_or_add("butin", {}); var mots := []; if B.is_empty(): V().butin_chaud = {}
	for k in L: if jv.poids() + Campagne.OBJ[k].p <= jv.sac_max(): B[k] = int(B.get(k, 0)) + 1; V().butin_chaud[k] = int(V().butin_chaud.get(k, 0)) + 1; mots.append(Montres.nom(k))
	if not S.has_meta("gagne"): S.set_meta("gagne", true); Progression.gain("maison", "", 1.0); jv.chauffe_en(jv.bat.porte, 10.0)
	jv.dire(", ".join(mots) if mots else "Sac plein", "or" if mots else "bad"); jv.garder()
func porte_magasin(o: Dictionary, e: float) -> Dictionary:
	var S: Dictionary = Salle.LIEUX[o.salle]; var n := "Aurèle & Fils, côté boutique" if o.get("lieu", "") == "bijouterie" else Magasin.joli(o.nom)
	if ouvert(o.salle, V().heure): return JeuVille._a("magasin", "Entrer : " + n, e, 0.35, entrer_magasin.bind(o, false))
	return JeuVille._a("maison", "%s : fermé jusqu’à %d h. Forcer la porte" % [n, S.de], e, 5.0 * Progression.duree_serrure() * (1.0 - 0.09 * Campagne.niv("crochets")), entrer_magasin.bind(o, true))
func entrer_magasin(o: Dictionary, casse: bool) -> void:
	if jv.vie.etoiles and (jv.vie.vus or o.salle != "a_salon"): jv.dire("Pas avec la police aux trousses", "bad"); return
	if casse and o.salle == "s_arme" and brule("a%d" % o.id): jv.dire("Le rideau de fer est baissé depuis ta visite", "bad"); return
	if brule("s%d" % o.id): jv.dire("« Toi ? Dehors, ou j’appelle la police ! »" if not casse else "Ils ont changé les serrures depuis ta visite", "bad"); return
	jv.noir(func(): _entree_magasin(o, casse))
func _entree_magasin(o: Dictionary, casse: bool) -> void:
	jv.bat = o; soupcon = 0.0; regard = 0.0; var S: Salle = Boutique.new(o, jv.ville.nuit, casse) if o.salle == "s_mode" else Horlogerie.new(o, jv.ville.nuit, casse) if o.salle == "s_montre" else Armurerie.new(o, jv.ville.nuit, casse) if o.salle == "s_arme" else Magasin.new(o, jv.ville.nuit, casse) if o.salle.begins_with("s_") else Salle.new(o.salle, jv.ville.nuit, casse, o); var R: bool = S is Magasin and S.rayons; jv._dedans(S, S.pts.entree, PI); jv.hud.carte(S.nom, "", "")
	if S is Armurerie:
		if casse: jv.dire("Décroche ce que tu peux et file : l’alarme est reliée au commissariat", "aide"); jv.alerte = 18.0
		return
	if S is Horlogerie:
		if casse: jv.dire("Le rideau est levé. Casse les vitrines et file : l’alarme est reliée au commissariat", "aide"); jv.alerte = 20.0
		return
	if casse: jv.dire("Personne. Sers-toi dans les rayons, et vide la caisse" if R else "Personne. La caisse est derrière le comptoir", "aide")
	if casse and randf() < 0.6: jv.alerte = 24.0; jv.dire("Une alarme ! Elle sonnera dans 24 secondes", "bad")
	if not casse and R and not V().vu.has("rayons"): V().vu.rayons = 1; jv.hud.conseil("Tu peux glisser des choses dans ton sac. Fais-le quand personne ne te regarde : le vendeur tourne la tête, le vigile fait le tour.", 9.0)
func _magasin(S: Magasin, q: Vector3, A: Callable) -> void:
	var e := q.distance_to(S.pts.comptoir); if e < 1.6: A.call("comptoir", {"s_bar": "Commander", "s_pharma": "Parler au pharmacien", "s_market": "Passer à la caisse", "s_mode": "Parler à Lison" if S.nom == "Chez Lison" else "Parler au vendeur"}[S.k], e, 0.3, func(): jv.ouvrir("comptoir"))
	if S is Boutique and not S.ferme:
		e = _pres(q, S.pts.cabine); if e < 1.6: A.call("cabine", "Entrer dans une cabine d’essayage", e, 0.3, func(): jv.ouvrir("cabine"))
		for c in S.coins: e = _pres(q, c.p); if e < 1.0: A.call("coin_" + c.r, "Essayer : %s" % c.n, e * 0.8, 0.3, func(): jv.ouvrir("cabine", c.r))
	if S.k == "s_bar":
		e = _pres(q, S.pts.flech); if e < 1.4: A.call("flech", "Jouer aux fléchettes contre Momo" if reste_defis("flech") else "Momo : « Demain, champion »", e, 0.3, func(): if reste_defis("flech"): jv.ouvrir("defi", "flech"))
		e = _pres(q, S.pts.billard); if e < 1.3: A.call("billard", "Jouer au billard contre René" if reste_defis("billard") else "René : « J’ai mal au dos. Demain »", e, 0.3, func(): if reste_defis("billard"): jv.ouvrir("defi", "billard"))
		if S.pts.has("receleur"): e = _pres(q, S.pts.receleur); if e < 1.4: A.call("receleur", "Parler au type du fond", e, 0.3, func(): jv.ouvrir("receleur"))
	_rayons(S, q, A)
## ce qui reste dans un rayon : la journée du dernier vol et combien on en a pris, pour tout le gang
func reste(S: Magasin, i: int) -> int: var x := int(V().rayons.get("%s_%d" % [S.cle, i], 0)); return Magasin.STOCK - (x % 10 if x / 10 == int(V().jour) else 0)
func _rayons(S: Magasin, q: Vector3, A: Callable) -> void:
	for i in S.rayons.size():
		var R: Dictionary = S.rayons[i]; var e := _pres(q, R.p); if e < 1.35 and reste(S, i) > 0: A.call("rayon%d" % i, ("Rafler : %s × %d" % [R.n, reste(S, i)]) if S.ferme else "Glisser dans ton sac : %s" % R.n, e, 2.0 if S.ferme else 1.3, voler.bind(i))
	if S.ferme and S.pts.has("armoire") and _pres(q, S.pts.armoire) < 1.3 and not brule(S.cle + "a"): A.call("armoire", "Crocheter l’armoire fermée", 0.2, 6.0 * Progression.duree_serrure(), _armoire)
func voler(i: int) -> void:
	var S: Magasin = jv.piece; var R: Dictionary = S.rayons[i]; var n := reste(S, i); if n <= 0: return
	var p := _prendre(R.obj, n if S.ferme else 1); if p == 0: return
	for k in V().rayons.keys(): if int(V().rayons[k]) / 10 != int(V().jour): V().rayons.erase(k)
	V().rayons["%s_%d" % [S.cle, i]] = int(V().jour) * 10 + Magasin.STOCK - n + p; jv.sons.jouer("sac"); jv.dire("%s%s" % [R.n, " × %d" % p if p > 1 else ""], "or"); Empire.stat("rayons", p); jv.garder()
func _prendre(obj: String, n: int) -> int:   # combien sont entrés dans le sac
	if obj == "":
		var c := mini(n, POCHE - int(V().encas)); V().encas = int(V().encas) + maxi(0, c); if c <= 0: jv.dire("Tes poches sont pleines de sandwichs. Touche H pour en manger un", "aide")
		return maxi(0, c)
	var B: Dictionary = V().get_or_add("butin", {}); var p := 0
	for z in n: if jv.poids() + Campagne.OBJ[obj].p <= jv.sac_max(): B[obj] = int(B.get(obj, 0)) + 1; p += 1
	if p == 0: jv.dire("Ton sac est plein : rapporte le butin au QG", "bad")
	return p
func _armoire() -> void:
	var S := salle(); var n := _prendre("medicament", 14); if n == 0: return
	V().vides["caisse_" + S.cle + "a"] = V().jour + 3; jv.sons.jouer("sac"); jv.dire("Boîtes de pharmacie × %d. Odette les reprend" % n, "or"); Progression.gain("serrure"); if int(V().trousse) < TROUSSES: V().trousse = int(V().trousse) + 1; jv.dire("Et une trousse de soins (touche H)", "or")
	jv.garder()
func _surveiller(dt: float) -> void:
	var S: Magasin = jv.piece; if S.peur or S.rayons.is_empty(): soupcon = 0.0; regard = 0.0; return
	var r := 0.0; var m: Vector3 = jv.j.position - S.o
	for q in S.gens:
		if not q.role in ["caisse", "vigile"]: continue
		var d: Vector3 = m - q.p; d.y = 0; var e := d.length(); if e > 10.0 or Vector3(sin(q.r), 0, cos(q.r)).dot(d / maxf(e, 0.01)) < (0.35 if e > 1.2 else -0.4): continue
		if jv.vie._voit(S.o + q.p + Vector3.UP * 1.62, jv.j.position + Vector3.UP * (0.8 if jv.j.bas else 1.4)): r = maxf(r, clampf(1.3 - e / 12.0, 0.3, 1.0))
	regard = lerpf(regard, r, 1.0 - exp(-dt * 8.0)); var fait: bool = jv.act != null and jv.tenu > 0 and str(jv.act.id).begins_with("rayon") and jv.etat == "pied"
	if r > 0 and fait: soupcon += 1.5 * r * dt
	elif r > 0 and jv.j.bas: soupcon += 0.10 * r * dt
	else: soupcon = maxf(0.0, soupcon - 0.10 * dt)
	if soupcon >= 1.0: _pris(S)
func _pris(S: Magasin) -> void:
	S.peur = true; soupcon = 0.0; regard = 0.0; V().vides["caisse_" + S.cle] = V().jour + 1; jv.sons.jouer("sting"); jv.vie.chercher(1); jv.dire("« Au voleur ! » On t’a vu. Sors, vite", "bad"); jv.garder()

func avaler(n: String, s: float, h: float, prix: float) -> bool:
	if not Empire.payer(prix, false, "sale"): return false
	_manger([n, prix, s, h]); return true
func boire() -> bool:
	if ivre >= 3.0 or not Empire.payer(BIERE, false, "sale"): return false
	ivre += 1.0; jv.geste("trinque"); jv.dire(["Ça réchauffe", "Tu te sens plus fort", "Le sol bouge un peu"][clampi(int(ivre) - 1, 0, 2)], "aide"); return true
func soigner() -> bool:
	if V().sante >= 100.0 or not Empire.payer(SOIN, false, "sale"): return false
	V().sante = minf(100.0, V().sante + 60.0); jv.geste("bande"); jv.garder(); return true
func trousse() -> bool:
	if int(V().trousse) >= TROUSSES or not Empire.payer(TROUSSE, false, "sale"): return false
	V().trousse = int(V().trousse) + 1; jv.garder(); return true
func vitamines() -> bool:
	if not Empire.payer(VITAMINES, false, "sale"): return false
	V().repos = maxf(float(V().repos), Empire.temps() + 8.0); jv.sons.jouer("ok"); jv.garder(); return true
func sandwich() -> bool:
	if int(V().encas) >= POCHE or not Empire.payer(SANDWICH, false, "sale"): return false
	V().encas = int(V().encas) + 1; jv.garder(); return true
func tickets() -> int: return 5 - (int(V().tickets[1]) if int(V().tickets[0]) == int(V().jour) else 0)
func gratter() -> float:   # -1 : pas de ticket
	if tickets() <= 0 or not Empire.payer(TICKET, false, "sale"): return -1.0
	V().tickets = [int(V().jour), 5 - tickets() + 1]; var x := randf(); var g := 500.0 if x < 0.003 else (50.0 if x < 0.02 else (10.0 if x < 0.12 else (5.0 if x < 0.28 else 0.0)))
	if g > 0: Empire.sale(g); jv.sons.jouer("billets")
	else: jv.sons.jouer("clic")
	jv.garder(); return g
func prix_receleur(k: String) -> float: return roundf(Campagne.cote(k) * RECEL)
func receler() -> float:
	var B: Dictionary = V().get("butin", {}); var t := 0.0; for k in B: t += prix_receleur(k) * B[k]
	V().butin = {}; Empire.sale(t); Empire.stat("recel", t); jv.garder(); return t

# ───── les fléchettes de Momo, le billard de René
func reste_defis(m: String) -> int: var D: Array = V().defis.get(m, [0, 0]); return PARTIES - (int(D[1]) if int(D[0]) == int(V().jour) else 0)
func defier(m: String, mise: float) -> bool:
	if reste_defis(m) <= 0 or Campagne.C.argent < mise: return false
	var S: Magasin = jv.piece; Campagne.C.argent -= mise; V().defis[m] = [int(V().jour), PARTIES - reste_defis(m) + 1]; _mise = mise; _pts = 0.0; jv.fermer(); mode = m
	if m == "flech": _tot = 3; _adv = [45, 60, 70, 80, 95, 110].pick_random(); _fixer(S.o + S.pts.flech, PI / 2, "", 1.62); jv.j.recul = 1.7; jv.dire("Momo a fait %d. À toi" % _adv, "aide")
	else: _tot = 4; _adv = [1, 2, 2, 3].pick_random(); S._ranger(); jv.dire("René en a rentré %d sur 4. À toi" % _adv, "aide")
	_n = _tot; _suivant(); return true
func _suivant() -> void:
	if mode == "billard": _placer()
	_aiguille()
func _lancer(x: float) -> void:
	_n -= 1; var S: Magasin = jv.piece; var pt := 50 if x > 0.93 else (int(lerpf(20, 40, (x - 0.6) / 0.33)) if x > 0.6 else (int(lerpf(3, 18, x / 0.6)) if x > 0.12 else 0)); _pts += pt; var ec := 0.0 if pt == 50 else lerpf(0.34, 0.05, x); var an := randf() * TAU
	if _dard == null: _dard = _flechette()
	var d := _dard; _dard = null; _plantes.append(d); jv.j.boxer(1); fin = 1.3; var a: Vector3 = S.o + S.pts.flech + Vector3(0.35, 1.68, 0.12); var z: Vector3 = S.o + S.pts.cible + Vector3(-0.05, sin(an) * ec, cos(an) * ec); d.position = a; var t := create_tween()
	t.tween_method(func(k: float): d.position = a.lerp(z, k) + Vector3.UP * sin(k * PI) * 0.10, 0.0, 1.0, 0.28); t.tween_callback(func(): jv.sons.jouer("clic"); jv.dire("%d points. Total : %d" % [pt, int(_pts)] if pt else "Dans le mur", "or" if pt >= 20 else "aide"))
func _flechette() -> MeshInstance3D:
	var L := Places.Lot.new(); var B := Basis(Vector3.BACK, PI / 2); L.cyl(Vector3(0.03, 0, 0), 0.004, 0.08, Piece.mat("", Color(0.8, 0.8, 0.82), 1, 0.2, 0.9), B); L.cyl(Vector3(-0.03, 0, 0), 0.008, 0.06, Piece.mat("laiton", Color(0.95, 0.8, 0.5), 1, 0.3, 1.0), B); for r in [Vector3(0.05, 0.035, 0.002), Vector3(0.05, 0.002, 0.035)]: L.b(Vector3(-0.09, 0, 0), r, Piece.mat("", Color(0.85, 0.08, 0.06), 1, 0.6))
	var m := MeshInstance3D.new(); m.mesh = L.mesh(); add_child(m); return m
## le billard : on se place derrière la blanche, face à une bille et à son trou
var _tir := {}
func _placer() -> void:
	var S: Magasin = jv.piece; var w: Vector3 = S.billes[0].position; var L := range(1, S.billes.size()).filter(func(i): return S.billes[i].visible); var top := -9.0; _tir = {}
	for i in L:
		for q in Magasin.trous():
			var c: Vector3 = S.billes[i].position; var t: Vector3 = S.tapis + q + Vector3(0, 0.027, 0); var d := (t - c).normalized(); var f := c - d * 0.06; var a := (f - w).normalized().dot(d) - 0.25 * c.distance_to(t); if a > top: top = a; _tir = {"i": i, "f": f, "t": t, "d": (f - w).normalized()}
	var d: Vector3 = _tir.d; var p: Vector3 = w; while absf(p.x - S.tapis.x) < 1.18 and absf(p.z - S.tapis.z) < 1.76: p -= d * 0.03
	p.y = 0.0; _fixer(S.o + p, atan2(d.x, d.z), "table", 1.62); jv.j.recul = 1.0; jv.j.pitch = -0.46
	for q in S.gens: if q.role == "rene" and Vector2(q.p.x - p.x, q.p.z - p.z).length() < 1.3: q.p.x = 2.0 * S.tapis.x - q.p.x; q.r = -q.r   # René fait le tour pour laisser la place
	if _queue == null: var L2 := Places.Lot.new(); L2.cyl(Vector3.ZERO, 0.015, 1.42, Piece.mat("bois", Color(0.75, 0.55, 0.34), 1.0, 0.3), Basis(Vector3.RIGHT, PI / 2)); _queue = MeshInstance3D.new(); _queue.mesh = L2.mesh(); add_child(_queue)
	_viser_queue(0.0)
func _viser_queue(k: float) -> void: var S: Magasin = jv.piece; var d: Vector3 = _tir.d; var w: Vector3 = _tir.get_or_add("w", S.billes[0].position); _queue.global_transform = Transform3D(Basis.looking_at(-d, Vector3.UP) * Basis(Vector3.RIGHT, -0.10), S.o + w - d * (0.82 - k) + Vector3.UP * 0.09)
func _coup(x: float) -> void:
	_n -= 1; var S: Magasin = jv.piece; var ok := x > 0.70 or x > 0.42 and randf() < 0.45; if ok: _pts += 1
	var w: MeshInstance3D = S.billes[0]; var c: MeshInstance3D = S.billes[_tir.i]; var Z := func(v: Vector3) -> Vector3: return Vector3(S.tapis.x + clampf(v.x - S.tapis.x, -0.56, 0.56), S.tapis.y + 0.027, S.tapis.z + clampf(v.z - S.tapis.z, -1.13, 1.13))
	var t := create_tween(); fin = 2.2; t.tween_method(_viser_queue, 0.0, -0.10, 0.18); t.tween_method(_viser_queue, -0.10, 0.10, 0.07); t.tween_callback(func(): jv.sons.jouer("clic")); t.tween_property(w, "position", _tir.f, 0.10 + w.position.distance_to(_tir.f) * 0.18); t.tween_callback(func(): jv.sons.jouer("clic"))
	var but: Vector3 = _tir.t if ok else Z.call(c.position + (_tir.t - c.position).rotated(Vector3.UP, 0.35 * (1 if randf() < 0.5 else -1)) * 0.9); t.tween_property(c, "position", but, 0.30 + c.position.distance_to(but) * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(w, "position", Z.call(_tir.f + _tir.d.rotated(Vector3.UP, 0.7) * 0.32), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(_apres_coup.bind(ok, c))
func _apres_coup(ok: bool, c: Variant) -> void:
	if ok and is_instance_valid(c): c.visible = false
	jv.sons.jouer("ok" if ok else "clic"); jv.dire("Rentrée ! %d" % int(_pts) if ok else "Raté", "or" if ok else "bad")
func _ranger_jeux() -> void:
	for d in _plantes: d.queue_free()
	_plantes.clear(); if _queue: _queue.queue_free(); _queue = null
func _fin_defi() -> void:
	var m := mode; lever(); var x := int(_pts)
	if x > _adv: Empire.sale(_mise * 2); jv.sons.jouer("billets"); jv.hud.carte("%d à %d" % [x, _adv], "Gagné", "+ %s" % Campagne.eur(_mise)); Empire.stat(m, 1)
	elif x == _adv: Empire.sale(_mise); jv.hud.carte("%d partout" % x, "Match nul", "Chacun reprend sa mise")
	else: jv.hud.carte("%d à %d" % [x, _adv], "Perdu", "− %s" % Campagne.eur(_mise))
	jv.garder()

# ───── la caisse
func braquer_caisse() -> void:
	var S := salle(); jv.fermer(); S.peur = true; mode = "vol"; fin = 4.0; jv.j.cloue = true; jv.sons.jouer("aie"); jv.dire("« Prenez tout, ne me faites pas de mal ! »", "bad")
func _butin_caisse(k: float) -> void:
	var S := salle(); var C: Array = S.LIEUX[S.k].caisse; var x := roundf(randf_range(C[0], C[1]) * k); Empire.sale(x); V().vides["caisse_" + S.cle] = V().jour + 3; jv.sons.jouer("caisse"); jv.sons.jouer("billets"); jv.dire("+ %s dans la caisse" % Campagne.eur(x), "or"); jv.chauffe_en(jv.bat.porte, 8.0); Empire.stat("caisses", 1); jv.garder()
func _forcer() -> void: _butin_caisse(0.45); Progression.gain("serrure")

# ───── le coiffeur
func asseoir_coupe() -> void:
	var S := salle(); var p: Vector3 = S.pts.fauteuils[1]; _fixer(S.o + p + Vector3(0.02, 0, 0), -PI / 2, "assis_bas", 1.22); jv.j.lacet = PI / 2 + 0.35; jv.j.recul = 1.5; mode = "coupe"; jv.ouvrir("salon")
func essayer(m: String) -> void: jv.j.habiller(m, Allure.code())
func prix_coupe() -> float: return 0.0 if V().commerces.c_salon.a_moi else COUPE
func coiffer(m: String) -> bool:
	if prix_coupe() > 0 and not Empire.payer(prix_coupe(), false, "sale"): return false
	V().look = m; if "rue" in Campagne.C.tenues: Campagne.habiller("tenue", "rue")
	for k in V().clubs: V().clubs[k].grille = 0
	var q := Ville.quartier(jv.bat.porte.x, jv.bat.porte.z); V().chaleur[q] = maxf(0.0, Empire.chaleur(q) - 15.0); if jv.vie.etoiles and jv.vie.etoiles <= 2: jv.vie.calmer(); jv.dire("La police cherche quelqu’un qui n’existe plus", "or")
	jv.fermer(); lever(); Antenne.connu(-0.6 * Antenne.renom()); jv.dire("Nouvelle tête : les videurs et les patrouilles ne te reconnaissent plus", "or"); jv.garder(); return true

# ───── la salle de sport
func payer_seance() -> void:
	if int(V().sport.jour) == int(V().jour): return
	if not Empire.payer(SEANCE, false, "sale"): jv.dire("Il te faut %s" % Campagne.eur(SEANCE), "bad"); return
	V().sport.jour = int(V().jour); jv.sons.jouer("billets"); jv.dire("« Banc et sac pour la force, tapis pour le souffle. Au travail ! »", "or")
var _bon := true
func _machine(m: String, i: int) -> void:
	if int(V().sport.jour) != int(V().jour): jv.dire("Paie d’abord la séance à l’accueil : %s" % Campagne.eur(SEANCE), "aide"); return
	var S := salle(); _i = i; _pts = 0.0; _tot = {"banc": 6, "tapis": 5, "sac": 9, "curls": 8, "epaules": 6}[m]; _n = _tot; mode = m
	match m:
		"banc": _fixer(S.o + S.couche(i), PI / 2, "developpe", 1.35); jv.j.hausse = 0.42; jv.j.pitch = 0.0; jv.j.lacet = PI / 2 + (2.2 if jv.j.tiers else 0.0)
		"tapis": _fixer(S.o + S.pts.tapis[i], PI, "tapis", 1.85)
		"curls", "epaules": _fixer(S.o + S.pts.halt[i], PI if i == 0 else 0.0, m); jv.j.pitch = 0.0; jv.sons.jouer("clic")
		"sac": _fixer(S.o + S.pts.sacs[i] + Vector3(0, 0, 0.74), PI); jv.j.garde = 60.0
	jv.dire("Appuie sur E quand l’aiguille passe dans le vert", "aide"); _aiguille()
func _aiguille() -> void:
	var k := 1.0 - float(_n) / maxf(1, _tot); jauge = {"a": 0.0, "v": {"banc": 0.75, "curls": 0.85, "epaules": 0.75, "tapis": 0.85, "sac": 1.35, "basket": 0.95, "flech": 1.05, "billard": 0.90}[mode] * Conso.jeux() * (1.0 + 0.16 * ivre) + 0.45 * k, "z": randf_range(0.35, 0.78), "t": "%d / %d" % [_tot - _n + 1, _tot]}
func valider() -> void:
	if mode == "travail": jv.ouvrage.valider(); return
	var x := juste(jauge); jauge = null; jv.relache = false
	if mode == "basket": _tirer(x); return
	if mode == "flech": _lancer(x); return
	if mode == "billard": _coup(x); return
	_pts += x; _n -= 1; jv.sons.jouer("coup" if mode == "sac" else ("ok" if x > 0.6 else "clic"), null, -4)
	match mode:
		"banc", "curls", "epaules": _lev = 1.0; _bon = x > 0.45; fin = 1.55
		"tapis": fin = 1.1
		"sac": jv.j.boxer(_n % 2); jv.j.garde = 60.0; salle().sacs[_i].choc = 0.4 + 0.6 * x; fin = 0.42
func _bilan() -> void:
	var m := mode; var x := _pts / maxf(1, _tot); lever(); jv.j.garde = 0.0; jv.dire("Séance %s" % ("parfaite" if x > 0.85 else ("solide" if x > 0.55 else "mollassonne")), "aide"); gagner("cardio" if m == "tapis" else "force", 0.35 + 0.65 * x)

# ───── le basket : cinq tirs contre Malik
func _defier() -> void: if parties() > 0: jv.ouvrir("basket")
func parties() -> int: return PARTIES - (int(V().basket[1]) if int(V().basket[0]) == int(V().jour) else 0)
func jouer(mise: float) -> bool:
	if parties() <= 0 or Campagne.C.argent < mise: return false
	Campagne.C.argent -= mise; V().basket = [int(V().jour), PARTIES - parties() + 1]; _mise = mise; _adv = [1, 2, 2, 3, 3, 4].pick_random(); _pts = 0.0; _tot = 5; _n = 5; jv.fermer(); var B: Dictionary = jv.ville.basket; _fixer(B.tir, B.cap); mode = "basket"; jv.j.pitch = 0.10; _boule(); jv.dire("Malik en a mis %d sur 5. À toi" % _adv, "aide"); _aiguille(); return true
static func ballon() -> MeshInstance3D: var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.12; s.height = 0.24; s.radial_segments = 20; s.rings = 10; m.mesh = s; m.material_override = Piece.mat("", Color(0.86, 0.34, 0.09), 1.0, 0.7); m.top_level = true; return m
func _boule() -> void: if _balle == null: _balle = ballon(); add_child(_balle)
func _tirer(x: float) -> void:
	var B: Dictionary = jv.ville.basket; var ok := x > 0.72 or x > 0.45 and randf() < 0.45; _n -= 1; if ok: _pts += 1
	_vol = {"t": 0.0, "a": jv.j.position + Vector3(-0.3, 2.15, 0), "b": B.panier + (Vector3.ZERO if ok else Vector3(randf_range(-0.05, 0.15), 0.08, 0.30 * (1 if randf() < 0.5 else -1))), "ok": ok}; jv.j.an = "tir"; fin = 1.9
func _fin_basket() -> void:
	lever(); jv.j.cloue = false; jv.j.an = ""; jv.j.collision_mask = 17; mode = ""; _balle.queue_free(); _balle = null; var x := int(_pts)
	if x > _adv: Empire.sale(_mise * 2); jv.sons.jouer("billets"); jv.hud.carte("%d à %d" % [x, _adv], "Gagné", "+ %s" % Campagne.eur(_mise)); Empire.stat("basket", 1)
	elif x == _adv: Empire.sale(_mise); jv.hud.carte("%d partout" % x, "Match nul", "Chacun reprend sa mise")
	else: jv.hud.carte("%d à %d" % [x, _adv], "Perdu", "− %s" % Campagne.eur(_mise))
	jv.garder()

# ───── dehors : le terrain, le port, la fourrière
func dehors(p: Vector3, L: Array) -> void:
	var v := jv.ville; if v.basket and p.distance_to(v.basket.tir) < 3.0: L.append(JeuVille._a("basket", "Défier Malik aux tirs" if parties() > 0 else "Malik : « Reviens demain »", p.distance_to(v.basket.tir) * 0.6, 0.3, _defier))
	if not au_port(p): return
	for c in v.conteneurs: if c.p.distance_to(p) < 2.1: L.append(JeuVille._a("cont%d" % c.i, _txt_cont(c.i), c.p.distance_to(p), 0.3 if vide(c.i) else 6.0 * Progression.duree_serrure(), forcer.bind(c)))
static func au_port(p: Vector3) -> bool: var a := Ville.centre(Places.PORT[0].x, 11); var b := Ville.centre(Places.PORT[-1].x, 11); return p.x > a.x - 42 and p.x < b.x + 42 and p.z > a.z - 31 and p.z < a.z + 31
func vide(i: int) -> bool: return V().jour < float(V().vides.get("cont%d" % i, 0))
## ce qu'il y a dedans aujourd'hui : le même pour tout le gang
func contenu(i: int) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = hash("%d port %d" % [i, int(V().jour)]); var x := g.randf(); if x < 0.38: return ["Vide", {}]
	if x > 0.94: return ["Un colis bien caché", {"drogue": 60}]
	return ARRIVAGES[g.randi() % ARRIVAGES.size()]
static func valeur(c: Array) -> float:
	var s := 0.0; for k in c[1]: s += 3000.0 if k == "drogue" else float(Campagne.OBJ[k].v) * c[1][k]
	return s
func _txt_cont(i: int) -> String:
	if vide(i): return "Déjà ouvert"
	return "Forcer le conteneur" + (" : " + str(contenu(i)[0]).to_lower() if int(V().manifeste) == int(V().jour) else "")
func forcer(c: Dictionary) -> void:
	if vide(c.i): return
	var Q := contenu(c.i); jv.sons.jouer("tole"); for q in jv.vie.gens: if q.has("poste") and q.poste.r == "garde" and q.n.position.distance_to(c.p) < 24.0: q.poste.va = c.p
	if jv.ville.nuit < 0.5 and jv.vie.temoin(jv.j.position, 30.0): jv.vie.chercher(1); jv.dire("Un docker t’a vu et prévient la police", "bad")
	if Q[1].is_empty(): V().vides["cont%d" % c.i] = V().jour + 1; jv.dire("Vide. Rien que de la poussière", "aide"); return
	if Q[1].has("drogue"): Empire.melanger(V().sac, "cocaine", 60.0, 0.86); V().vides["cont%d" % c.i] = V().jour + 2; jv.dire("Derrière la cloison : 60 g de cocaïne pure", "or"); jv.garder(); return
	var B: Dictionary = V().get_or_add("butin", {}); var mots := []; var plein := false
	for k in Q[1]:
		var n := 0
		for z in Q[1][k]:
			if jv.poids() + Campagne.OBJ[k].p > jv.sac_max(): plein = true; break
			B[k] = int(B.get(k, 0)) + 1; n += 1
		if n: mots.append("%s × %d" % [Campagne.OBJ[k].n, n])
	if mots.is_empty(): jv.dire("Ton sac est plein : rapporte le butin au QG", "bad"); return
	V().vides["cont%d" % c.i] = V().jour + 2; jv.sons.jouer("sac"); jv.dire(", ".join(mots) + (". Le reste ne rentre pas" if plein else ""), "or"); Progression.gain("serrure"); jv.chauffe(4.0); Empire.stat("conteneurs", 1); jv.garder()
## Basile, le docker qui sait lire les bordereaux
func manifeste() -> bool:
	if int(V().manifeste) == int(V().jour) or not Empire.payer(MANIFESTE, false, "sale"): return false
	V().manifeste = int(V().jour); viser_mieux(); jv.garder(); return true
func viser_mieux() -> void:
	var L := jv.ville.conteneurs.filter(func(c): return not vide(c.i)); if L.is_empty(): return
	L.sort_custom(func(a, b): return valeur(contenu(a.i)) > valeur(contenu(b.i))); jv.gps = L[0].p
func meilleurs() -> Array:   # les trois plus beaux du jour
	var L := jv.ville.conteneurs.filter(func(c): return not vide(c.i)); L.sort_custom(func(a, b): return valeur(contenu(a.i)) > valeur(contenu(b.i))); return L.slice(0, 3)
func cales() -> int: return CARGO - (int(V().cargo[1]) if int(V().cargo[0]) == int(V().jour) else 0)
func prix_cargo(a: Auto) -> float: return roundf(jv.prix_volee(a) * 1.35 / 10.0) * 10.0
func au_volant(a: Auto, L: Array) -> void:
	if a == jv.mienne or not a.volee or not au_port(a.position) or a.position.distance_to(jv.ville.lieux.port.porte) > 24.0: return
	L.append(JeuVille._a("cargo", "Embarquer la voiture sur le cargo : %s" % Campagne.eur(prix_cargo(a)) if cales() > 0 else "Le cargo est plein jusqu’à demain", 0.0, 1.2, embarquer))
func embarquer() -> void:
	var a := jv.auto; if a == null or cales() <= 0: return
	if jv.vie.etoiles: jv.dire("Basile : « Pas avec la police derrière toi ! »", "bad"); return
	var x := prix_cargo(a); var n: String = Auto.CAT[a.modele][0]; if not jv._ceder(a, x): return
	V().cargo = [int(V().jour), CARGO - cales() + 1]; jv.sons.jouer("billets"); jv.dire("%s part pour l’étranger : %s" % [n, Campagne.eur(x)], "or"); jv.garder()
## la fourrière : payer aux heures d'ouverture, ou forcer le portail la nuit
func bureau_ouvert() -> bool: return V().heure >= 8.0 and V().heure < 19.0
func a_sortir() -> Array: return range(V().garage.size()).filter(func(i): return V().garage[i].get("four", false))
func porte_four(e: float) -> Dictionary:
	if bureau_ouvert(): return JeuVille._a("fourriere", "Le guichet de la fourrière", e, 0.3, func(): jv.ouvrir("fourriere"))
	return JeuVille._a("maison", "Forcer le portail et reprendre ta voiture" if a_sortir() else "Fourrière municipale, fermée. Aucune voiture à toi", e, 7.0 * Progression.duree_serrure() if a_sortir() else 0.3, reprendre)
func reprendre() -> void:
	var L := a_sortir(); if L.is_empty(): return
	V().garage[L[0]].four = false; V().garage[L[0]].connue = true; jv.sortir_auto(L[0], "fourriere", false); jv.sons.jouer("tole"); jv.vie.chercher(2); jv.chauffe(8.0); jv.dire("Elle est à toi, elle est dehors. Roule !", "bad"); Empire.stat("fourriere", 1); jv.garder()

# ───── ceux qui font vivre le port et le terrain
const POSTES := [   # rôle, modèle, trajet ou place ; les numéros servent aussi à ne pas les faire naître deux fois à plusieurs
	["garde", "Security_Male_01", 0], ["garde", "Security_Female_01", 1], ["garde", "Security_Male_01", 2],
	["docker", "Construction_Male_02", 0], ["docker", "Construction_Male_04", 1], ["docker", "Construction_Female_01", 2], ["docker", "Construction_Male_07", 3],
	["skate", "Male_Adult_17", 0], ["skate", "Female_Adult_13", 1], ["skate", "Male_Adult_18", 2], ["malik", "Male_Adult_13", 0], ["public", "Female_Adult_09", 0], ["public", "Male_Adult_04", 1]]
func _trajet(r: String, i: int) -> Array:
	var f := func(c: int, x: float, z: float) -> Vector3: return Ville.dans(Places.PORT[c].x, 11, Vector3(x, 0.13, z))
	if r == "garde": return [[f.call(0, 34, -19), f.call(0, -34, -19), f.call(0, -34, 18.5), f.call(0, 4, 18.5), f.call(0, 6, -4)], [f.call(1, -34, 18.5), f.call(1, 32, 18.5), f.call(1, 32, -19), f.call(1, 0, -19), f.call(1, 5, -4)], [f.call(3, 34, 18.5), f.call(3, 5, 18.5), f.call(3, 5, -19), f.call(3, 34, -19)]][i]
	if r == "docker": return [[f.call(2, 6, 18), f.call(2, 6, -4), f.call(2, 22, -7)], [f.call(1, 30, -20), f.call(1, 4, -20), f.call(1, 5, 4)], [f.call(2, -20, -20), f.call(2, 26, -20)], [f.call(3, 0, -20), f.call(3, 5, 8)]][i]
	return []
func _ouverts(r: String) -> bool: var h: float = V().heure; return {"garde": h >= 21.5 or h < 5.5, "docker": h >= 6.0 and h < 20.0}.get(r, h >= 9.0 and h < 22.0)
func _peupler() -> void:
	var v := jv.ville; var p := jv.ici(); var port := au_port(p) or p.distance_to(v.lieux.port.porte) < 100.0; var parc: bool = v.basket and p.distance_to(v.skate) < 75.0; if not port and not parc: return
	for n in POSTES.size():
		var P: Array = POSTES[n]; var id := 9000000 + n; var du_port: bool = P[0] in ["garde", "docker"]; if (port if du_port else parc) != true or not _ouverts(P[0]) or int(V().jour) == int(_absents.get(id, 0)): continue
		if jv.vie.gens.any(func(q): return q.id == id) or jv.vie.fant.any(func(q): return q.id == id): continue
		var T := _trajet(P[0], P[2]); var ou: Vector3 = T[0] if T else (v.skate if P[0] == "skate" else v.basket.tir + (Vector3(-0.6, 0, 2.2) if P[0] == "malik" else Vector3(3.0 + P[2] * 1.3, 0, 6.2)))
		if T: var loin := T.map(func(q): return q.distance_to(p)); if loin[0] < 18.0: ou = T[loin.find(loin.max())]
		if ou.distance_to(p) > 100.0: continue
		var c := Perso.new(P[1]); c.set_meta("mod", P[1]); c.equiper(null); jv.vie.add_child(c); c.position = ou
		jv.vie.gens.append({"n": c, "b": Ville.case(ou), "k": n % 4, "s": 1, "v": 1.2, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.3, "id": id, "mod": P[1], "poste": {"r": P[0], "i": P[2], "k": T.find(ou) + 1 if T else 0, "att": 0.0, "vu": 0.0, "va": null}})
var _absents := {}             # assommés : ils ne reviennent que le lendemain
## appelé par Vie : faire vivre quelqu'un qui a un poste
func poste(q: Dictionary, dt: float) -> bool:
	var P: Dictionary = q.poste; var n: Perso = q.n; var p := n.position; var an := ""; var mv := 0.0; var ph := Time.get_ticks_msec() * 0.001
	if q.fuit > 0 or not _ouverts(P.r): _nu(n); return false
	match P.r:
		"garde", "docker":
			var T := _trajet(P.r, P.i); var but: Vector3 = P.va if P.va is Vector3 else T[int(P.k) % T.size()]; var d := Vector3(but.x - p.x, 0, but.z - p.z); P.att = maxf(0, P.att - dt)
			if P.att > 0: an = "phone" if P.r == "docker" and P.i % 2 else ""; q.yaw += sin(ph * 0.9 + P.i) * dt * 0.7
			elif d.length() < (2.6 if P.va is Vector3 else 0.7): P.att = 5.0 if P.r == "docker" or P.va is Vector3 else 1.6; P.k = int(P.k) + (0 if P.va is Vector3 else 1); P.va = null
			else:
				mv = 2.4 if P.va is Vector3 else 1.25; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 5)); var z := jv.bagarre._glisse(p, d.normalized() * mv * dt)
				if z == p: P.att = 0.6; P.k = int(P.k) + 1; P.va = null
				p = z
			if P.r == "garde": _lampe(n); _guetter(q, dt)
		"skate":
			var a: float = ph * (1.25 + 0.1 * P.i) + P.i * 2.1; var g := Places.glisse(a, 7.4 - 0.4 * P.i, -2.8 + P.i * 2.8); p = jv.ville.skate + (jv.ville.basket.b as Basis) * g[0] + Vector3(0, 0.08, 0); q.yaw = (jv.ville.basket.b as Basis).get_euler().y; _planche(n); n.vivre({"x": p.x, "y": p.y, "z": p.z, "yaw": 0.0, "an": "skate", "mv": 0.0}, dt, false); n.rotation.z = g[1]; return true
		"malik": q.yaw = -PI / 2; an = "dribble"
		"public": q.yaw = -PI * 0.75; an = "talk" if P.i == 0 else "ecoute"
	n.vivre({"x": p.x, "y": lerpf(n.position.y, Ville.sol(p.x, p.z), 0.3), "z": p.z, "yaw": q.yaw, "an": an, "mv": mv}, dt, false); return true
func _nu(n: Perso) -> void: n.rotation.z = 0.0; for k in ["planche", "torche"]: var x := n.get_node_or_null(k); if x: x.visible = false
func _planche(n: Perso) -> void:
	var x: Node3D = n.get_node_or_null("planche"); if x: x.visible = true; return
	var L := Places.Lot.new(); var b := Piece.mat("bois", Color(0.75, 0.42, 0.25), 1.0); var r := Piece.mat("", Color(0.92, 0.90, 0.84), 1, 0.5); L.b(Vector3(0, -0.02, 0), Vector3(0.62, 0.018, 0.20), b); for s in [-1.0, 1.0]: L.b(Vector3(s * 0.36, 0.005, 0), Vector3(0.14, 0.018, 0.19), b, Basis(Vector3.BACK, s * 0.4)); for z in [-0.07, 0.07]: L.cyl(Vector3(s * 0.22, -0.06, z), 0.028, 0.035, r, Basis(Vector3.RIGHT, PI / 2))
	var m := MeshInstance3D.new(); m.name = "planche"; m.mesh = L.mesh(); n.add_child(m)
func _lampe(n: Perso) -> void:
	var x: Node3D = n.get_node_or_null("torche"); if x: x.visible = true; return
	var l := SpotLight3D.new(); l.name = "torche"; l.position = Vector3(-0.2, 1.25, 0.35); l.rotation = Vector3(-0.18, PI, 0); l.light_color = Color(1.0, 0.95, 0.82); l.light_energy = 26.0; l.spot_range = 24.0; l.spot_angle = 24.0; l.shadow_enabled = false; n.add_child(l); var m := MeshInstance3D.new(); var s := CylinderMesh.new(); s.top_radius = 0.025; s.bottom_radius = 0.018; s.height = 0.18; m.mesh = s; m.rotation.x = PI / 2; m.material_override = Piece.lum(Color(1, 0.95, 0.82), 2.5); l.add_child(m)
## le gardien voit devant lui, moins loin si tu es accroupi ; il lui faut une seconde pour comprendre
func _guetter(q: Dictionary, dt: float) -> void:
	var P: Dictionary = q.poste; var moi := jv.ici(); var p: Vector3 = q.n.position; var e := jv.vie.dist(p); var o := 0.0
	if jv.vie.etoiles == 0 and au_port(moi) and jv.piece == null and e < (8.0 if jv.j.bas and jv.auto == null else 17.0): var d := (moi - p).normalized(); if e < 1.6 or Vector3(sin(q.yaw), 0, cos(q.yaw)).dot(d) > 0.55 and jv.vie._voit(p + Vector3.UP * 1.6, moi + Vector3.UP * (0.8 if jv.j.bas else 1.4)): o = 1.0
	P.vu = clampf(P.vu + dt * (o * (1.5 if e < 8.0 else 0.9) - 0.35 * (1.0 - o)), 0, 1.2)
	if o > 0 and P.vu > 0.25: q.yaw = lerp_angle(q.yaw, atan2(moi.x - p.x, moi.z - p.z), 1 - exp(-dt * 6)); if not P.has("dit"): P.dit = 1; jv.bagarre.bulle(q, "« Il y a quelqu’un ? »")
	if P.vu <= 0: P.erase("dit")
	if P.vu >= 1.0: P.vu = 0.0; jv.bagarre.bulle(q, "« Arrêtez ! J’appelle la police ! »"); jv.vie.chercher(2); jv.dire("Un gardien du port t’a vu", "bad")
func vu() -> float:
	var m := jv.geole.soupcon; for q in jv.vie.gens: if q.has("poste"): m = maxf(m, q.poste.vu)
	return m

# ───── chaque image
func pas(dt: float) -> void:
	var j = jv.j; j.forme = souffle(); if repu() and jv.etat == "pied" and V().sante < 100.0: V().sante = minf(100.0, V().sante + dt * 0.9)
	if jv.piece == null:
		_tp -= dt; if _tp <= 0: _tp = 0.7; _peupler(); for q in jv.vie.gens: if q.has("poste") and q.has("sonne"): _absents[q.id] = int(V().jour)
		_dribble()
	if jv.piece is Salle and jv.alerte > 0: jv.alerte -= dt; if jv.alerte <= 0: jv.alerte = -1.0; jv.vie.chercher(1); jv.dire("L’alarme sonne : sors de là", "bad")
	ivre = maxf(0.0, ivre - dt / 90.0); j.roulis = sin(Time.get_ticks_msec() * 0.0011) * 0.022 * ivre; if jv.piece is Magasin and not jv.piece.ferme: _surveiller(dt)
	if mode == "" or jv.etat != "pied": return
	if j.terre > 0 or jv.piece == null and mode != "basket": lever(); j.cloue = false; j.an = ""; j.collision_mask = 17; mode = ""; return
	if jauge: jauge.a += dt * jauge.v; if jauge.a > 1.0 or jauge.a < 0.0: jauge.v = -jauge.v; jauge.a = clampf(jauge.a, 0, 1)
	if mode in ["banc", "curls", "epaules"]:
		_lev = maxf(0, _lev - dt / 1.5); j.lev = Detenu.effort(1.0 - _lev, _bon) if _lev > 0 else 0.0; if mode == "banc": salle().lever(_i, j.lev)
	if mode == "basket": _suivre(dt)
	if mode == "assis" and _plat and _bouchees > 0 and fin < 4.8 and j.fg.is_empty(): _bouchees -= 1; j.fait(manche(_plat[0])[0], manche(_plat[0])[1])   # une deuxième bouchée
	if fin <= 0: return
	fin -= dt; if fin > 0: return
	match mode:
		"assis": if _plat: _manger(_plat); _plat = null
		"vol": mode = ""; j.cloue = false; _butin_caisse(1.0); jv.vie.chercher(2); jv.dire("Quelqu’un a appuyé sur l’alarme : file !", "bad")
		"flech", "billard":
			if _n > 0: _suivant()
			else: _fin_defi()
		"basket":
			if _n > 0: j.an = ""; _aiguille()
			else: _fin_basket()
		"banc", "tapis", "sac", "curls", "epaules":
			if _n > 0: _aiguille()
			else: _bilan()
func _suivre(dt: float) -> void:
	if _balle == null: return
	if _vol.is_empty(): _balle.global_position = jv.j.position + Vector3(-0.32, 1.35, 0); return
	_vol.t += dt; var x: float = _vol.t / 0.95; var a: Vector3 = _vol.a; var b: Vector3 = _vol.b
	if x < 1.0: _balle.global_position = a.lerp(b, x) + Vector3.UP * sin(x * PI) * 1.5; _balle.rotation.z += dt * 9.0; return
	if not _vol.has("son"): _vol.son = 1; jv.sons.jouer("ok" if _vol.ok else "tole", b, 0 if _vol.ok else -10); jv.dire("Panier ! %d" % int(_pts) if _vol.ok else "Raté", "or" if _vol.ok else "bad")
	var z: float = _vol.t - 0.95; var h := b.y - 0.12; var y := maxf(0.12, h - 4.9 * z * z) if z < 0.77 else 0.12 + absf(sin((z - 0.77) * 5.0)) * 0.7; _balle.global_position = Vector3(b.x + (0.0 if _vol.ok else z * 1.4), y + 0.13, b.z + (0.0 if _vol.ok else signf(b.z - jv.ville.basket.panier.z) * z * 1.1)); if fin <= 0.1: _vol = {}
func _dribble() -> void:   # le ballon de Malik
	var m = null; for q in jv.vie.gens: if q.has("poste") and q.poste.r == "malik" and q.terre <= 0 and q.fuit <= 0 and q.get("rage", 0.0) <= 0 and q.get("stop", 0.0) <= 0: m = q
	if m == null: if _malik: _malik.queue_free(); _malik = null
	if m == null: return
	if _malik == null: _malik = ballon(); add_child(_malik)
	var n: Perso = m.n; _malik.global_position = n.position + n.global_basis * Vector3(-0.32, 0.12 + absf(sin(Time.get_ticks_msec() * 0.0058)) * 0.72, 0.42)
