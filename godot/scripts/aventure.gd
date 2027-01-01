class_name Aventure extends Node3D
## L’histoire jouée dans la rue : la mission en cours, pas à pas. Le scénario est dans data/scenes.json, ce que les choix changent dans missions.gd, les scènes dans cinema.gd.
## La mission en cours est gardée (V.histoire.encours) : on la retrouve après avoir fermé le jeu, ou après un braquage.
const PRES := 13.0             # filature : plus près que ça, elle te remarque
const LOIN := 105.0            # plus loin, tu la perds
var jv; var M := {}; var i := -1; var cine: Cinema; var t := 0.0
var but := Vector3.ZERO; var r := 6.0; var mot := ""; var nom := ""
var c := {}; var route: Array = []; var fin := {}; var gene := 0.0; var perdu := 0.0; var arrivee := false      # la voiture suivie
var cle := ""; var parties := false; var gang := ""                # les hommes à battre, la voiture qui te poursuit
var prise: Auto = null; var alerte := 0.0; var rejoue := false

func _init(j) -> void: jv = j; name = "Aventure"
func H() -> Dictionary: return Missions.H()
func en_cours() -> bool: return not M.is_empty()
func pas_() -> Array: return M.pas[i] if M and i >= 0 and i < M.pas.size() else ["", ""]
## pourquoi on ne peut pas la lancer maintenant (vide : on peut)
func empeche() -> String:
	if Reseau.role == "invite": return "C’est l’hôte qui mène l’histoire"
	if jv.detenu: return "Pas depuis une cellule"
	if jv.vie.etoiles: return "Sème d’abord la police"
	if jv.traque.res: return "Mets d’abord ton butin à l’abri"
	if Operation.en_cours() and Operation.histoire() == "": return "Finis d’abord « %s », ou abandonne-la" % Operation.fiche().n
	return ""
func lancer(id: String) -> bool:
	if empeche() != "" or not Missions.ouverte(id): return false
	if M: _nettoyer()
	M = Missions.de(id); i = -1; rejoue = Missions.faite(id); H().encours = {"id": id, "i": 0, "n": int(Campagne.C.faits.get("banque", 0))}; if Operation.histoire() != id: Empire.V().op = null; Operation.commencer("h_" + id)
	jv.hud.carte("Mode histoire", M.n, M.d); jv.sons.jouer("sting"); if Reseau.a_plusieurs(): jv.coop.dit("annonce", ["%s lance « %s »" % [Reglages.pseudo(), M.n], "ok"])
	aller_a(0); Campagne.garder(); return true
func reprendre() -> void:   # au retour en ville
	var e = H().get("encours"); if not e is Dictionary or e.is_empty() or Reseau.role == "invite": return
	var m := Missions.de(e.id); if m.is_empty(): H().encours = {}; return
	M = m; rejoue = Missions.faite(M.id); aller_a(_retour(int(e.i)))
## d'où l'on repart quand ça rate : la voiture volée n'est plus là, la police ne court plus
func _retour(k: int) -> int:
	k = clampi(k, 0, M.pas.size() - 1); if not M.pas[k][0] in ["livrer", "police", "poursuivis"]: return k
	for q in range(k, -1, -1): if M.pas[q][0] in ["voler", "prendre", "chrono"]: return q
	return k
func abandonner() -> void:
	_nettoyer(); H().encours = {}; M = {}; i = -1; jv.guide.effacer(); if Operation.histoire(): Empire.V().op = null
	Campagne.garder()
func rater(why: String) -> void:
	if M.is_empty(): return
	var id: String = M.id; Operation.ratee(id); var k := _retour(i); _nettoyer(); M = {}; i = -1; H().encours = {}; jv.sons.jouer("non"); jv.guide.effacer()
	if jv.etat in ["pied", "auto"]: jv.ouvrir("ratee", {"id": id, "i": k, "why": why})
	else: jv.dire("%s. Tu peux relancer la mission depuis le téléphone" % why, "bad")
func recommencer(id: String, k: int) -> void:
	if not lancer(id): return
	if k > 0: _nettoyer(); aller_a(k)
func _nettoyer() -> void:
	if c.has("a") and is_instance_valid(c.a) and c.a and c.a != jv.auto: jv.vie.circ.erase(c); c.a.queue_free()
	c = {}; if is_instance_valid(prise) and prise and prise != jv.auto: jv.laissees.erase(prise); prise.queue_free()
	prise = null; for q in jv.vie.gens.duplicate(): if q.has("clan") and q.clan.k == "histoire": jv.vie._ranger(q)
	cle = ""; parties = false; but = Vector3.ZERO; mot = ""; nom = ""; alerte = 0.0

## on arrive au rendez-vous : la mission commence toute seule
var _tr := 0.0
var _dit := ""
func _rendezvous(dt: float) -> void:
	_tr -= dt; if _tr > 0.0: return
	_tr = 0.4; var s := Missions.suivante(); var k := Missions.depart(s); if k == "" or jv.robot or Reseau.role == "invite" or not jv.etat in ["pied", "auto"] or jv.piece or not Missions.ouverte(s.id): return
	var q := Cinema.ou(jv, k); var e := Vector2(jv.ici().x - q[0].x - q[1].x * 1.6, jv.ici().z - q[0].z - q[1].z * 1.6).length()
	if e > (13.0 if jv.auto else 6.0): _dit = ""; return
	if jv.auto and jv.auto.vit.length() > 2.0: return
	var non := empeche(); if non == "": lancer(s.id)
	elif _dit != non: _dit = non; jv.dire(non, "aide")
## l'endroit du rendez-vous, ou null : pour la carte, le GPS et le repère dans la rue
func rendezvous() -> Variant:
	var s := Missions.suivante(); var k := Missions.depart(s); if M or k == "" or Reseau.role == "invite" or not Missions.ouverte(s.id): return null
	var q := Cinema.ou(jv, k); return q[0] + q[1] * 1.6

# ───── les étapes
func aller_a(k: int) -> void:
	i = k; t = 0.0; but = Vector3.ZERO; mot = ""; alerte = 0.0; cle = ""; parties = false
	if i >= M.pas.size(): _accomplie(); return
	if H().get("encours", {}) is Dictionary and H().encours: H().encours.i = i
	var p := pas_(); match p[0]:
		"cine": _scene(p[1])
		"aller", "deposer", "livrer": _vers(p[1]); mot = p[2]
		"prendre": _vers(p[1]); mot = p[2]
		"police": mot = p[2]; jv.vie.chercher(int(p[1])); jv.dire(mot, "bad")
		"battre": _vers(p[3]); mot = p[4]; gang = p[1]; cle = "histoire"
		"suivre": mot = p[5]; _filature(p)
		"poursuivis": mot = p[3]; gang = p[1]; jv.gangs.lancer(gang, int(p[2])); cle = jv.gangs.autos[-1].k; jv.gangs.autos[-1].tire = true
		"chrono": _vers(p[2]); mot = p[3]; t = maxf(p[1], jv.ici().distance_to(but) / 9.0 + 45.0); jv.sons.jouer("sting")
		"voler":
			var q: Array = jv.libre(jv.place_de(p[3])[0]); prise = Auto.new(p[1], Color(p[2])) if p[2] else Auto.new(p[1]); jv.add_child(prise); prise.poser(q[0], q[1]); prise.age = -1e6; jv.laissees.append(prise); but = q[0]; r = 0.0; mot = p[4]; nom = Auto.CAT[p[1]][0]; jv.guide.aller(but, nom)
		"banque": mot = p[1]; Campagne.C.cible = "banque"
		"braquer":      # un vrai braquage, lancé du QG : on compte à partir d'ici, même si l'on quitte la ville
			_vers("planque"); mot = p[2]; Campagne.C.cible = p[1]; var e = H().encours; if e and int(e.get("bi", -1)) != i: e.bi = i; e.b = int(Campagne.C.faits.get(p[1], 0))
		"faire":        # une étape du guide : on la fait comme on veut
			if p.size() > 3 and Missions.choix(M.id) != p[3] or Conseils.faite(p[1]) and not rejoue: suite(); return
			if rejoue: suite(); return
			mot = p[2]; var o = Conseils.lieu(jv, p[1]); if o != null: but = o; r = 0.0; nom = Conseils.E[p[1]][0]; jv.guide.aller(but, nom)
		"donner":
			if (p.size() < 4 or Missions.choix(M.id) == p[3]) and not rejoue: Empire.melanger(Empire.V().sac, p[1], float(p[2]), 0.6); jv.dire("%d g dans ton sac" % int(p[2]), "or")
			suite()
		"choix", "fins": suite()
func suite() -> void: aller_a(i + 1)
func _vers(k: String) -> void:
	var q := Cinema.ou(jv, k); but = q[0] + q[1] * 1.6; but.y = Ville.sol(but.x, but.z); r = 15.0 if k in ["geole", "sommet"] else 6.0
	nom = {"geole": "La prison", "sommet": "Le sommet", "chez": "Chez toi"}.get(k, CarteVille.nom(k)); jv.guide.aller(but + q[1] * 4.0, nom)
func _scene(id: String) -> void:
	if jv.piece: jv._dehors(jv.bat)   # une scène se joue dehors
	var suivant: Array = M.pas[i + 1] if i + 1 < M.pas.size() else ["", ""]; jv.guide.effacer(); if jv.menu.id: jv.fermer()
	cine = Cinema.new(jv, id, _finie)
	if suivant[0] == "choix":
		cine.choisir(M.choix.map(func(q): return [q[0], q[1], q[2], Missions.prix(q) <= 0.0 or Empire.peut(Missions.prix(q))]), func(x): _decide(x))
	elif suivant[0] == "fins": cine.choisir(Missions.fins().map(func(f): return [f[1], f[2], f[0]]), func(x): _denouement(x))
	jv.add_child(cine); if Reseau.a_plusieurs(): jv.coop.dit("cine", [id, jv.j.corps.modele, str(jv.j.corps.get_meta("coul", "")), Reglages.pseudo(), Reglages.v.get("femme", false)])      # les amis qui sont dans la rue la voient aussi
func _finie() -> void:   # la scène est jouée ; si un choix l'a close, c'est lui qui enchaîne
	if M.is_empty(): cine = null; return
	var p: Array = M.pas[i + 1] if i + 1 < M.pas.size() else ["", ""]; cine = null; if not p[0] in ["choix", "fins"]: suite()
func _decide(x: String) -> void: cine = null; Missions.decider(M.id, x); aller_a(i + 2)
func _denouement(k: String) -> void:
	var f: Array = Missions.fins().filter(func(q): return q[0] == k)[0]; cine = Cinema.new(jv, "f_" + k, func():
		cine = null; Missions.conclure(k); aller_a(M.pas.size()); jv.hud.carte("Fin : " + f[4], "Breakout", f[5]); jv.sons.jouer("sting"))
	jv.add_child(cine)
func _accomplie() -> void:
	var m := M; _nettoyer(); M = {}; i = -1; H().encours = {}; var x := Missions.finir(m.id); Operation.histoire_finie(m.id); jv.guide.effacer()
	if jv.auto == null and not rejoue and int(m.acte) != Missions.acte(): jv.ouvrir("acte", int(m.acte)); jv.sons.jouer("sting"); jv.garder(); return
	jv.hud.carte("Mission accomplie", m.n, "+ %s" % Campagne.eur(x) if x > 0 else "Elle compte dans la suite de l’histoire" if not rejoue else "Déjà jouée : l’histoire ne change pas"); jv.sons.jouer("sting"); jv.garder()
	var s := Missions.suivante(); if s and not rejoue: jv.dire("La suite : %s" % Conseils.fiche(Conseils.maintenant())[0].to_lower() if Conseils.maintenant() else "La suite : %s" % s.n, "or")

func pas(dt: float) -> void:
	if M.is_empty(): _rendezvous(dt)
	if M.is_empty() or is_instance_valid(cine) and cine: return
	if pas_()[0] in ["faire", "braquer"] and (jv.detenu or jv.menu.id == "arrete"): return      # la prison n'efface pas ce qu'on prépare
	if jv.detenu or jv.menu.id == "arrete": rater("La police t’a eu"); return
	var o: Vector3 = jv.ici(); var e := Vector2(o.x - but.x, o.z - but.z).length(); var dehors: bool = jv.piece == null; var lent: bool = jv.auto == null or jv.auto.vit.length() < 2.0; var au: Auto = jv.auto
	match pas_()[0]:
		"aller": if dehors and lent and e < r + (7.0 if au else 0.0) and jv.vie.etoiles == 0 and jv.etat in ["pied", "auto"]: suite()
		"deposer": if dehors and lent and e < 13.0 and jv.vie.etoiles == 0: suite()
		"livrer":
			if not is_instance_valid(prise) or prise == null or prise.etat < 0.04: rater("La voiture est perdue"); return
			if au == prise and lent and e < 14.0 and jv.vie.etoiles == 0: jv._descendre(); jv.laissees.erase(prise); prise.queue_free(); prise = null; suite()
		"police": if jv.vie.etoiles == 0: jv.dire("Tu les as semés", "or"); suite()
		"battre":
			if not parties:
				if dehors and e < 75.0: parties = true; _poster(int(pas_()[2]))
			elif e > 170.0:
				parties = false; for q in _hommes(true): jv.vie._ranger(q)
			elif _hommes(false).is_empty(): jv.dire("Il n’en reste plus un debout", "or"); suite()
			elif e < 9.0 and alerte == 0.0: alerte = 1.0; jv.gangs.colere("descente", cle)
		"suivre": _suivre(dt)
		"poursuivis":
			t += dt; if t > 1.0 and not jv.gangs.autos.any(func(f): return f.k == cle) and jv.gangs.miens("descente", cle).is_empty(): suite()
		"chrono":
			t -= dt
			if dehors and e < 14.0 and lent: suite()
			elif t <= 0.0: rater("Trop tard")
		"voler":
			if not is_instance_valid(prise) or prise == null: rater("La voiture est perdue"); return
			but = prise.position; if au == prise: suite()
		"banque": if int(Campagne.C.faits.get("banque", 0)) > int(H().encours.get("n", 0)): suite()
		"braquer": if int(Campagne.C.faits.get(pas_()[1], 0)) > int(H().encours.get("b", 0)) and not jv.traque.res and jv.vie.etoiles == 0: suite()
		"faire":
			t += dt; if t > 0.5: t = 0.0; if Conseils.faite(pas_()[1]) and dehors and jv.etat in ["pied", "auto"] and jv.vie.etoiles == 0: suite()
func _hommes(tous: bool) -> Array: return jv.vie.gens.filter(func(q): return q.has("clan") and q.clan.k == "histoire" and (tous or not q.clan.hs))
func _poster(n: int) -> void:
	var q := Cinema.ou(jv, pas_()[3]); var s := Vector3(q[1].z, 0, -q[1].x)
	for k in n: jv.gangs._homme("descente", gang, "histoire", k, jv.gangs._id("descente", gang, Reseau.moi_i * 300 + 200 + k), but + s * (2.4 * (k - (n - 1) / 2.0)) + q[1] * (0.6 * (k % 2)), but, "histoire-%d" % k, false)

# ───── suivre une voiture de loin
func _filature(p: Array) -> void:
	var a: Dictionary = jv.fourgon.arret_de(p[3]); fin = jv.fourgon.arret_de(p[4]); route = []; arrivee = false; gene = 0.0; perdu = 0.0
	for q in jv.vie.circ.duplicate(): if q.a.position.distance_to(a.p) < 16.0: jv.vie._oter(q)
	var v := Auto.new(p[1], Color(p[2])); jv.vie.add_child(v); v.poser(a.p + Vector3(a.d.x, 0.02, a.d.y) * 9.0, atan2(a.d.x, a.d.y)); v.eclairer(jv.ville.nuit > 0.4)
	c = {"a": v, "n": a.n, "d": a.d, "v": 0.0, "vm": 12.0, "suite": Vector2i.ZERO, "arret": 0.0, "peur": 0.0, "plan": self}; jv.vie.circ.append(c); nom = p[6] if p.size() > 6 else "La voiture suivie"
func tourner() -> Vector2i:
	if route.is_empty(): route = Fourgon.chemin(c.n, c.d, fin)
	return route.pop_front()
func limite(reste: float) -> float:
	if t < 3.0 or jv.auto == null and t < 30.0: return 0.0   # le temps de remonter en voiture
	if c.n != fin.n or c.d != fin.d: return 99.0
	var q: float = reste - float(fin.r); if q < 0.8: arrivee = true; return 0.0
	return maxf(0.8, q * 0.55)
func _suivre(dt: float) -> void:
	t += dt; if not is_instance_valid(c.get("a")) or c.a == null or not jv.vie.circ.has(c): rater("Tu l’as perdue"); return
	c.arret = 0.0; but = c.a.position; var e: float = jv.vie.dist(but); if c.peur > 0.0: rater("Elle t’a vu : la filature est finie"); return
	if t < 7.0 or jv.auto == null and t < 30.0: return
	if e < PRES and not arrivee and c.v > 2.0: gene += dt
	else: gene = maxf(0.0, gene - dt * 0.5)
	perdu = perdu + dt if e > LOIN else maxf(0.0, perdu - dt * 2.0)
	if gene > 4.0: rater("Trop près : elle t’a remarqué"); return
	if perdu > 9.0: rater("Tu l’as perdue"); return
	if arrivee and e < LOIN + 25.0: jv.vie.circ.erase(c); c.a.queue_free(); c = {}; suite()

func actions(p: Vector3, L: Array) -> void:
	if M.is_empty() or jv.piece or jv.auto: return
	if pas_()[0] == "prendre" and but.distance_to(p) < 3.2: L.append(JeuVille._a("histoire", pas_()[3], but.distance_to(p) * 0.1, float(pas_()[4]), func(): jv.sons.jouer("zip"); jv.dire("Tu l’as trouvée", "or"); suite()))
func objectif() -> Array:
	if M.is_empty() or cine: return []
	var x := mot; match pas_()[0]:
		"suivre": var e: float = jv.vie.dist(but) if but else 0.0; x = "Vite, monte en voiture : il va partir" if jv.auto == null and t < 30.0 else "Trop près ! Ralentis" if gene > 0.5 else ("Tu la perds ! Accélère" if perdu > 0.5 else mot + "  (%d m)" % int(e))
		"chrono": x = "%s : %d s" % [mot, ceili(t)]
		"livrer": if jv.auto != prise: x = "Remonte dans la voiture"
		"faire": var z := Conseils.etat(pas_()[1]); if z[1] > 1: x = "%s (%d sur %d)" % [mot, int(z[0]), int(z[1])]
		"braquer": var non := Catalogue.ferme("b_" + pas_()[1]); if non and int(Campagne.C.faits.get(pas_()[1], 0)) <= int(H().encours.get("b", 0)): x = "%s. %s" % non
		"battre": if parties: x = "%s : encore %d" % [mot, _hommes(false).size()]
	if jv.vie.etoiles and pas_()[0] in ["aller", "deposer", "livrer"]: x = "Sème la police avant d’y aller"
	return [M.n, x]
func marques() -> Array:
	if M.is_empty():
		var z = rendezvous(); if z == null or jv.piece or jv.detenu: return []
		var d: float = jv.ici().distance_to(z); var s := Missions.suivante(); return [[z + Vector3.UP * (Ville.sol(z.x, z.z) - z.y + 2.6), "%s  %d m" % [s.n, int(d)] if d > 12.0 else s.n, Color("ffd76a")]]
	if cine or but == Vector3.ZERO or jv.piece: return []
	var e: float = jv.ici().distance_to(but); return [[but + Vector3.UP * 2.7, "%s  %d m" % [nom, int(e)] if e > 12.0 else nom, Color("ffd76a")]]
func reperes() -> Array:
	if M.is_empty(): var z = rendezvous(); return [] if z == null else [[z, "★", Color("ffd76a"), Missions.suivante().n, "histoire"]]
	return [] if but == Vector3.ZERO else [[but, "★", Color("ffd76a"), M.n, "histoire"]]
