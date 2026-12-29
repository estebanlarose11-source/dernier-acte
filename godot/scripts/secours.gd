class_name Secours extends Node3D
## Le commissariat, l'hôpital et la caserne : ce qu'on y fait, les gardes d'ambulancier et de pompier, et l'ambulance qui vient ramasser un blessé dans la rue.
## Décor : accueil.gd (dedans), services.gd (dehors). Pages : pages_secours.gd. État gardé : Empire.V().secours.
const SOIN := 180.0            # se faire soigner à l'accueil
const COSTA := 4000.0          # le prix du lieutenant
const COSTA_J := 2             # jours entre deux services
const ALLEGE := 25.0           # points de dossier en moins
const FUITE := 14.0            # secondes pour sortir quand on t'a vu
const PAIE := {"ambulance": 260.0, "pompier": 380.0}
const PRIME := 220.0           # au plus, si l'on fait vite
const AIDE := 150.0            # un passant qui donne un coup de main aux pompiers
const REFAIRE := 4             # jours avant que les scellés et la réserve se remplissent
const NOMS := {"ambulance": "l’ambulance", "pompier": "le camion"}
var jv: JeuVille
var soupcon := 0.0
var regard := 0.0
var rdv := false               # on t'a laissé passer pour voir Costa
var file := -1.0
var garde := {}                # la garde en cours : {k, etape, p, t, a, n, faits, gain}
var inter := {}                # une ambulance qui vient chercher un blessé : {a, q, etape, t, eq}
var jet: CPUParticles3D
var _t := 0.0
var _lampe := 0.0
var g := RandomNumberGenerator.new()

func _init(v: JeuVille) -> void: jv = v; name = "Secours"; g.randomize()
static func E() -> Dictionary: return Empire.V().get_or_add("secours", {"costa": 0, "scelles": 0, "reserve": 0, "tenue": 0, "banni": 0, "gardes": 0, "sauves": 0, "feux": 0})
func S() -> Accueil: return jv.piece as Accueil

# ───── entrer, sortir
func porte(k: String, o: Dictionary, e: float) -> Dictionary:
	var n: String = {"police": "Entrer au commissariat", "hopital": "Entrer aux urgences" if o.has("urgences") else "Entrer à l’hôpital", "caserne": "Entrer à la caserne"}[k]
	return JeuVille._a("service", n, e, 0.4, entrer.bind(k))
func entrer(k: String) -> void:
	if k == "police" and jv.vie.etoiles: jv.dire("On te cherche. Entrer là-dedans maintenant, ce serait te livrer", "bad"); return
	if k != "police" and int(E().banni) >= int(jv.V.jour): jv.dire("Ils se souviennent de toi. Reviens demain", "bad"); return
	jv.noir(_entree.bind(k))
func _entree(k: String) -> void:
	jv.armes.ranger(); jv.bat = jv.ville.lieux[k]; var P := Accueil.new(k, jv.ville.nuit); jv._dedans(P, P.pts.entree, PI); soupcon = 0.0; regard = 0.0; rdv = false; file = -1.0
	jv.hud.carte(Services.S[k].n, {"police": "Souris, tu es filmé", "hopital": "On soigne d’abord, on demande après", "caserne": "Toujours prêts"}[k], "")
	if not jv.V.vu.has("s_" + k): jv.V.vu["s_" + k] = 1; jv.hud.conseil({"police": "L’accueil te dit où en est ton dossier. Le lieutenant Costa peut l’alléger, contre une enveloppe. Les scellés sont au bout du couloir des cellules : n’y va pas sous leurs yeux.", "hopital": "On te soigne à l’accueil. Tu peux aussi faire une garde d’ambulancier, payée proprement. La pharmacie, à droite, est fermée à clé.", "caserne": "Le chef Vasseur cherche des volontaires : une garde de pompier est payée proprement. Le vestiaire est au fond de la remise."}[k], 13.0)
func sortir() -> void:
	var f := file >= 0; var k := S().k if S() else ""; jv.sortir(); file = -1.0; if f: jv.vie.chercher(3 if k == "police" else 1)
func reveil(x: float) -> void:   # un coup de trop : on se réveille ici
	if jv.piece: jv.piece.queue_free(); jv.piece = null
	_entree("hopital"); var P := S(); jv.j.poser(P.o + P.pts.lit + Vector3(1.4, 0, 0.6), PI); jv.j.terre = 0.0; jv.hud.carte("Hôpital Saint-Aubin", Empire.jour_nom().capitalize() + ", " + jv.heure_txt(), "Une ambulance t’a ramassé. Soins : %s. Ce que tu portais a disparu." % Campagne.eur(x))

# ───── ce qu'on peut faire
func actions(p: Vector3) -> Array:
	var P := S(); var q := p - P.o; var L := []; var e := E(); var d := func(a: Vector3) -> float: return Vector2(a.x - q.x, a.z - q.z).length()
	if d.call(P.pts.sortie) < 1.5: L.append(JeuVille._a("sortir", "Sortir", d.call(P.pts.sortie) * 0.5, 0.35, sortir))
	if file >= 0: return L
	if d.call(P.pts.accueil) < 1.9: L.append(JeuVille._a("accueil", {"police": "Parler à l’accueil", "hopital": "Parler à l’infirmière d’accueil", "caserne": "Parler au chef Vasseur"}[P.k], d.call(P.pts.accueil), 0.3, func(): jv.ouvrir("secours_accueil", P.k)))
	match P.k:
		"police":
			if d.call(P.pts.costa) < 1.7: L.append(JeuVille._a("costa", "Parler au lieutenant Costa", d.call(P.pts.costa), 0.3, func(): jv.ouvrir("secours_costa")))
			for i in 3: if d.call(P.pts.garde[i]) < 1.1: L.append(JeuVille._a("detenu", "Parler au détenu", d.call(P.pts.garde[i]), 0.3, _detenu.bind(i)))
			_reserve("scelles", "Crocheter les scellés", L, d)
		"hopital":
			if d.call(P.pts.docteur) < 1.8: L.append(JeuVille._a("docteur", "Parler au docteur Amrani", d.call(P.pts.docteur), 0.3, func(): jv.ouvrir("secours_accueil", "docteur")))
			_reserve("reserve", "Crocheter la pharmacie", L, d)
		"caserne":
			if d.call(P.pts.vestiaire) < 1.7 and not "pompiers" in Campagne.C.tenues: L.append(JeuVille._a("vestiaire", "Prendre une tenue de pompier", d.call(P.pts.vestiaire), 4.0, voler_tenue))
	return L
func _reserve(n: String, t: String, L: Array, d: Callable) -> void:
	var P := S(); var z: Dictionary = P.verrous[n]
	if z.c: if d.call(z.p) < 1.4: L.append(JeuVille._a("verrou", t, d.call(z.p), 3.2, _ouvrir.bind(n)))
	if z.c: return
	if int(E()[n]) >= int(jv.V.jour): return
	for i in P.pts.preuves.size():
		var c: Vector3 = P.pts.preuves[i]; if d.call(c) > 1.2 or pris.has(i): continue
		L.append(JeuVille._a("preuve%d" % i, (["Prendre l’argent des scellés", "Brûler ton dossier papier", "Reprendre la drogue saisie"] if n == "scelles" else ["Prendre des médicaments", "Prendre des trousses de soins", "Prendre des médicaments"])[i], d.call(c), 2.2, prendre.bind(n, i)))
var pris := {}
func _ouvrir(n: String) -> void:
	S().ouvrir(n); pris = {}; jv.sons.jouer("serrure"); Progression.gain("serrure"); jv.dire("Vidé il y a peu : reviens dans quelques jours" if int(E()[n]) >= int(jv.V.jour) else "Ouvert. Fais vite", "aide" if int(E()[n]) >= int(jv.V.jour) else "or")
func prendre(n: String, i: int) -> void:
	pris[i] = 1; jv.sons.jouer("sac")
	if n == "scelles":
		if i == 0: var x := roundf(randf_range(3200, 6400) / 100.0) * 100.0; Empire.sale(x); jv.dire("%s en billets sous scellés" % Campagne.eur(x), "or")
		elif i == 1: Empire.dossier(-35.0, "Une partie du dossier a disparu des scellés"); jv.dire("Ton dossier part en fumée. L’enquête recule", "or")
		else: Empire.melanger(jv.V.sac, "cocaine", 35.0, 0.7); jv.dire("35 g de cocaïne, saisis la semaine dernière", "or")
	elif i == 1: jv.V.trousse = Sorties.TROUSSES; jv.dire("Tes poches sont pleines de trousses de soins (touche H)", "or")
	else: var m: int = jv.sorties._prendre("medicament", 10); if m: jv.dire("Boîtes de médicaments × %d. Odette les reprend" % m, "or")
	if pris.size() >= 3: E()[n] = int(jv.V.jour) + REFAIRE
	jv.garder()
func voler_tenue() -> void:
	if "pompiers" in Campagne.C.tenues: return
	Campagne.C.tenues.append("pompiers"); jv.sons.jouer("zip"); jv.dire("Une tenue complète de pompier. Elle est dans ta penderie", "or"); jv.garder()
func _detenu(i: int) -> void: jv.dire(["« J’ai rien dit sur toi. Mais Costa, au fond, il aime les enveloppes. »", "« Ils gardent tout dans la salle du bout : l’argent, la came, les dossiers. »", "« Sors-moi de là et je te… non ? Bon. »"][i], "aide")

# ───── les services qu'on demande
func peut_soin() -> bool: return jv.V.sante < 99.0
func soigner() -> bool:
	if not peut_soin() or not Empire.payer(SOIN, false, ""): return false
	jv.V.sante = 100.0; jv.sons.jouer("billets"); jv.garder(); return true
func costa_libre() -> bool: return int(jv.V.jour) >= int(E().costa)
func corrompre() -> bool:
	if not costa_libre() or not Empire.payer(COSTA, false, "sale"): return false
	E().costa = int(jv.V.jour) + COSTA_J; Empire.dossier(-ALLEGE, "Des pièces du dossier se sont perdues"); jv.sons.jouer("billets"); jv.garder(); return true

# ───── ne pas se faire voir là où l'on n'a rien à faire
func couverture() -> float:
	var t_: String = Campagne.C.tenue; if S().k == "hopital" and t_ == "secours" or S().k == "caserne" and t_ == "pompiers": return 0.0
	return clampf(Acces.couverture(false), 0.3, 1.25)
func _surveiller(dt: float) -> void:
	var P := S(); var m: Vector3 = jv.j.position - P.o; var z := P.interdit(m); if rdv and z == "bureaux": z = ""
	if P.k == "caserne" and garde: z = ""
	var r := 0.0
	if z: for q in P.gens:
		if not q.role in ["vue", "ronde", "chef", "costa", "docteur"]: continue
		var d: Vector3 = m - q.p; d.y = 0; var e := d.length(); if e > 9.5 or Vector3(sin(q.r), 0, cos(q.r)).dot(d / maxf(e, 0.01)) < (0.35 if e > 1.2 else -0.5): continue
		if jv.vie._voit(P.o + q.p + Vector3.UP * 1.62, jv.j.position + Vector3.UP * (0.8 if jv.j.bas else 1.4)): r = maxf(r, clampf(1.25 - e / 11.0, 0.3, 1.0))
	r *= couverture(); regard = lerpf(regard, r, 1.0 - exp(-dt * 8.0)); var fait: bool = jv.act != null and jv.tenu > 0 and (str(jv.act.id).begins_with("preuve") or jv.act.id in ["verrou", "vestiaire"])
	soupcon = soupcon + r * dt * (0.95 if fait else 0.30) if r > 0.02 else maxf(0.0, soupcon - 0.09 * dt)
	if soupcon >= 1.0: _vu()
func _vu() -> void:
	var P := S(); soupcon = 0.0; regard = 0.0; jv.sons.jouer("sting")
	if P.k == "police": file = FUITE; jv.dire("« Hé ! Qu’est-ce que tu fais là, toi ? » Sors, vite !", "bad"); Empire.dossier(4.0, "Vu dans une zone interdite du commissariat")
	else: file = FUITE; E().banni = int(jv.V.jour); jv.dire("« Vous n’avez rien à faire ici ! J’appelle la police ! »", "bad")
	for q in P.gens: if q.role in ["vue", "ronde"]: q.tour = []; q.an = "gestic_talk_angry_01"; q.mv = 0.0

# ───── à chaque image
func pas(dt: float) -> void:
	_t += dt
	if jv.piece is Accueil:
		if file >= 0:
			file -= dt; if file <= 0: file = -1.0; if S().k == "police": jv._arrete(2)
			elif S(): jv.vie.chercher(1); jv.sortir()
			return
		_surveiller(dt)
	if garde: _garder(dt)
	if jv.piece == null: _intervenir(dt)
	if jet: jet.emitting = jv.act != null and jv.act.id == "arroser" and jv.tenu > 0

# ───── une garde : ambulancier ou pompier, payée en argent propre
func commencer(k: String) -> void:   # k : "ambulance" ou "pompier"
	finir(false); garde = {"k": k, "etape": 0, "p": Vector3.ZERO, "t": 0.0, "a": null, "n": null, "faits": 0, "gain": 0.0, "der": Vector3.ZERO}
	jv.fermer(); jv.noir(func():
		var o: Dictionary = jv.bat; jv._dehors(o); _vehicule(k); jv.hud.carte("De garde", "Ambulancier" if k == "ambulance" else "Sapeur-pompier volontaire", "Monte dans %s, devant" % NOMS[k]))
func _vehicule(k: String) -> void:   # le véhicule qu'on te confie : à sa place devant le bâtiment
	var s := "hopital" if k == "ambulance" else "caserne"; var z: Array = Services.S[s].v[0]; var p := Services.dans(s, Vector3(z[1], 0.15, z[2])); var C := Services.centre(s)
	for i in jv.vie.garees.keys(): var x = jv.vie.garees[i]; if is_instance_valid(x) and x.position.distance_to(p) < 4.0: x.queue_free(); jv.vie.garees.erase(i); jv.vie.parties[i] = true; jv.coop.dit("place", [i])
	var a := Auto.new(k); jv.add_child(a); a.poser(p, z[3]); a.essence = 1.0; a.pretee = true; jv.laissees.append(a); garde.a = a
func _appel() -> void:   # le prochain appel, à quelques rues
	var p: Vector3 = jv.ici(); var G := garde
	if G.k == "pompier":
		var L: Array = jv.ville.bats.filter(func(o): return o.genre in ["entrepot", "appart"] and o.get("lieu", "") == "" and o.t.y > 6.0 and absf(o.p.x) < Ville.HX and o.p.z < Ville.ZS and o.p.z > Ville.OZ and o.p.distance_to(p) > 180.0 and o.p.distance_to(p) < 620.0); if L.is_empty(): return
		var o: Dictionary = L[g.randi() % L.size()]; G.p = o.porte + o.dir * 5.0; Signaux.ajouter("feu", G.p, "Incendie, %s" % Ville.quartier(o.p.x, o.p.z)); jv.dire("Radio : feu d’immeuble, %s" % PlanRues.rue(o.porte), "or")
	else:
		var b: Array = []; for i in 60: var q: Array = jv.ville.places[g.randi() % jv.ville.places.size()]; var e := Vector2(q[0] - p.x, q[1] - p.z).length(); if q.size() < 5 and e > 180.0 and e < 620.0: b = q; break
		if b.is_empty(): return
		var bp := Pli.plat(Vector3(b[0], 0, b[1])); bp.y = 0; var cp := Ville._c(b[3].x, b[3].y); G.p = Vector3(b[0], 0, b[1]) + Pli.dir(bp, Vector3(0, 0, signf(cp.z - bp.z)) if absf(bp.z - cp.z) > 24.0 else Vector3(signf(cp.x - bp.x), 0, 0)) * 2.6; G.p.y = Ville.sol(G.p.x, G.p.z); _blesse(G.p); jv.dire("Radio : %s, %s" % [["un malaise", "une chute", "un homme blessé", "une personne inconsciente"][g.randi() % 4], PlanRues.rue(G.p)], "or")
	G.etape = 1; G.t = 34.0 + p.distance_to(G.p) * 0.15; G.tm = G.t; G.der = p; jv.sons.jouer("radio"); jv.gps = G.p
func _blesse(p: Vector3) -> void:
	if garde.n and is_instance_valid(garde.n): garde.n.queue_free()
	var n := Perso.new(Vie.GENS[g.randi() % Vie.GENS.size()]); add_child(n); n.equiper(null); n.position = p; garde.n = n; garde.yaw = g.randf() * TAU
func _garder(dt: float) -> void:
	var G := garde; var a = G.a; if not is_instance_valid(a): finir(true); return
	if jv.vie.etoiles: jv.dire("La police te cherche : ta garde est finie", "bad"); finir(true); return
	a.volee = false
	if G.etape == 0:
		if jv.auto == a: _appel()
		return
	if jv.piece: return
	if G.n and is_instance_valid(G.n): G.n.vivre({"x": G.p.x, "y": G.p.y, "z": G.p.z, "yaw": G.get("yaw", 0.0), "an": "lie", "mv": 0.0}, dt, false)
	if G.etape == 4: G.t -= dt; if G.t <= 0: _appel(); return
	if G.etape == 4: return
	a.sirene = jv.auto == a or G.k == "pompier" and a.position.distance_to(G.p) < 60.0; if a.sirene: a.gyro(_t)
	G.t -= dt; if a.position.distance_to(jv.ici()) > 220.0: jv.dire("Tu as abandonné %s : ta garde est finie" % NOMS[G.k], "bad"); finir(true); return
	if G.t <= -25.0: jv.dire("Trop tard. Une autre équipe a pris l’appel", "bad"); if G.k == "pompier": eteindre(G.p)
	if G.t <= -25.0: G.etape = 4; G.t = 5.0; jv.gps = null; if G.n and is_instance_valid(G.n): G.n.queue_free(); G.n = null
func actions_dehors(p: Vector3, a: Auto, L: Array) -> void:
	var G := garde
	if G and G.k == "ambulance" and is_instance_valid(G.a):
		if G.etape == 2 and G.a.position.distance_to(p) < 7.0 and G.a.position.distance_to(G.p) < 26.0 and a == G.a: L.append(JeuVille._a("charger", "Charger le blessé", 0.05, 2.6, _charger))
		elif G.etape == 1 and a == null and G.p.distance_to(p) < 2.4: L.append(JeuVille._a("stabiliser", "Soigner le blessé", 0.05, 3.0, _stabiliser))
		elif G.etape == 1 and a == G.a and G.p.distance_to(p) < 9.0: L.append(JeuVille._a("stabiliser", "Soigner et charger le blessé", 0.05, 4.2, _charger))
		elif G.etape == 3 and a == G.a and p.distance_to(G.p) < 16.0: L.append(JeuVille._a("deposer", "Déposer le blessé aux urgences", 0.05, 1.8, _deposer))
	if a == null:
		var s: Dictionary = jv.signaux.scene_vue(p, 17.0); if s and s.k == "feu": L.append(JeuVille._a("arroser", "Prendre la lance", 0.1, 7.0, _arroser.bind(s)))
		if L.any(func(q): return q.id == "arroser") and jet == null: _lance()
		if jet: var v := jv.j.avant(); jet.global_position = p + Vector3(0, 1.25, 0) + v * 0.7; if s: var u := (Vector3(s.x, p.y + 9.0, s.z) + _mur(s) * 5.0 - jet.global_position); jet.direction = u.normalized()
func _mur(s: Dictionary) -> Vector3: return -Signaux.sens(s)
func _stabiliser() -> void: garde.etape = 2; jv.sons.jouer("zip"); jv.dire("Il respire. Remonte dans l’ambulance, à côté, pour le charger", "aide")
func _charger() -> void:
	var G := garde; if G.n and is_instance_valid(G.n): G.n.queue_free()
	G.n = null; G.etape = 3; G.p = jv.ville.services.filter(func(o): return o.has("urgences"))[0].porte + Vector3(0, 0, 6.0); G.t = maxf(G.t, 0.0) + 24.0 + jv.ici().distance_to(G.p) * 0.13; G.tm = G.t; jv.gps = G.p; jv.sons.jouer("porte"); jv.dire("Aux urgences, vite !", "or")
func _deposer() -> void: E().sauves += 1; _regler("Blessé remis aux médecins")
func _arroser(s: Dictionary) -> void:
	var G := garde; var p := Vector3(s.x, 0, s.z); eteindre(p); E().feux += 1; if jet: jet.emitting = false
	if G and G.k == "pompier" and G.etape == 1 and Vector2(G.p.x - p.x, G.p.z - p.z).length() < 10.0: _regler("Feu éteint"); return
	Empire.propre(AIDE); Empire.dossier(-2.0); jv.sons.jouer("ok"); jv.dire("Le feu est éteint. Les pompiers te remercient : %s" % Campagne.eur(AIDE), "or"); jv.garder()
func eteindre(p: Vector3) -> void: jv.V.scenes = jv.V.scenes.filter(func(s): return s.k != "feu" or Vector2(s.x - p.x, s.z - p.z).length() > 10.0)
func _regler(t: String) -> void:
	var G := garde; var x := roundf((PAIE[G.k] + PRIME * clampf(G.t / maxf(1.0, G.tm) * 1.6, 0, 1)) / 10.0) * 10.0; Empire.propre(x); G.gain += x; G.faits += 1; E().gardes += 1; G.etape = 4; G.t = 6.0; jv.gps = null; jv.sons.jouer("billets"); jv.hud.carte(t, "+ %s" % Campagne.eur(x), "Argent propre. Le prochain appel arrive" ); Empire.dossier(-1.0); Progression.gain("recette", "", 0.15); jv.garder()
func finir(dit: bool) -> void:
	if not garde: return
	var G := garde; garde = {}; jv.gps = null; if G.n and is_instance_valid(G.n): G.n.queue_free()
	if G.k == "pompier" and G.etape == 1: eteindre(G.p)
	if is_instance_valid(G.a) and G.a: G.a.sirene = false; G.a.gyro(_t); G.a.pretee = false; if G.a != jv.auto and G.a.position.distance_to(jv.ici()) > 60.0: jv.laissees.erase(G.a); G.a.queue_free()
	if dit and G.faits: jv.hud.carte("Fin de garde", "%d intervention%s" % [G.faits, "s" if G.faits > 1 else ""], "Gagné : %s" % Campagne.eur(G.gain))
func _lance() -> void:
	jet = CPUParticles3D.new(); add_child(jet); jet.emitting = false; jet.amount = 260; jet.lifetime = 1.1; jet.local_coords = false; jet.spread = 2.2; jet.initial_velocity_min = 16.0; jet.initial_velocity_max = 18.0; jet.gravity = Vector3(0, -7.0, 0); jet.scale_amount_min = 0.5; jet.scale_amount_max = 1.6
	var m := SphereMesh.new(); m.radius = 0.05; m.height = 0.1; m.radial_segments = 5; m.rings = 3; var a := StandardMaterial3D.new(); a.albedo_color = Color(0.82, 0.90, 0.96, 0.55); a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.roughness = 0.1; m.material = a; jet.mesh = m
func objectif() -> Array:
	var P := S()
	if P: return [Services.S[P.k].n, "Sors, vite : %d s" % ceili(file)] if file >= 0 else [Services.S[P.k].n, {"police": "L’accueil est en face. Costa est au fond des bureaux, les scellés au bout des cellules", "hopital": "L’accueil est en face, les médecins au fond à gauche", "caserne": "Le chef Vasseur est derrière le comptoir"}[P.k]]
	if not garde: return []
	var G := garde; var r := "" if G.etape in [0, 4] else (" (%d s)" % ceili(G.t) if G.t > 0 else " (en retard)"); var n := "Ambulancier" if G.k == "ambulance" else "Pompier"
	if G.etape > 0 and jv.auto != G.a and not (G.k == "pompier" and jv.ici().distance_to(G.p) < 30.0) and not (G.etape == 1 and jv.ici().distance_to(G.p) < 14.0): return [n, "Remonte dans %s" % NOMS[G.k] + r]
	return [n, ["Monte dans %s, devant" % NOMS[G.k], "Va au feu, descends et prends la lance" if G.k == "pompier" else "Rejoins le blessé et arrête-toi à côté", "Charge le blessé dans l’ambulance", "Aux urgences de l’hôpital", "Attends le prochain appel"][G.etape] + r]
func reperes() -> Array:
	var L := []; if not garde or jv.piece: return L
	if garde.etape == 1 or garde.etape == 3: L.append([garde.p + Vector3.UP * 2.4, "Incendie" if garde.k == "pompier" else ("Urgences" if garde.etape == 3 else "Blessé"), Color("ff8a5a")])
	if is_instance_valid(garde.a) and jv.auto != garde.a: L.append([garde.a.position + Vector3.UP * 3.4, NOMS[garde.k].trim_prefix("l’").trim_prefix("le ").capitalize(), Color("7fd0ff")])
	return L

# ───── une ambulance vient chercher ceux qui restent à terre
func _intervenir(dt: float) -> void:
	if inter: _soigner(dt); return
	if _t < 6.0: return
	var V := jv.vie; for q in V.gens + V.tombes:
		if q.has("secouru") or not q.n.visible: continue
		var mort: bool = V.tombes.has(q); if not mort and q.get("terre", 0.0) <= 0: continue
		q.au_sol = q.get("au_sol", 0.0) + dt; if q.au_sol < 5.0 or V.dist(q.n.position) > 70.0 or not Dehors.dedans(q.n.position.x, q.n.position.z): continue
		envoyer(q); return
func envoyer(q: Dictionary) -> bool:
	var V := jv.vie; var p: Vector3 = q.n.position; var b = null; var m := 1e9; var n := Vie.pres(p)
	for x in range(-2, 3): for z in range(-2, 3):
		var c := n + Vector2i(x, z); if c.x < 0 or c.y < 0 or c.x > Ville.NX or c.y > Ville.NZ: continue
		var w := Vie.carref(c); var e := w.distance_to(p); if e < 95.0 or V.dist(w) < 80.0 or V._sous_les_yeux(w, 120.0): continue
		if e < m and V.circ.all(func(o): return o.a.position.distance_to(w) > 12.0): m = e; b = w
	if b == null: return false
	q.secouru = true; if q.has("terre"): q.terre = maxf(q.terre, 75.0)
	var a := Auto.new("ambulance"); add_child(a); var d: Vector3 = (p - b); a.poser(b + Vector3(0, 0.02, 0), atan2(signf(d.x), 0.0) if absf(d.x) > absf(d.z) else atan2(0.0, signf(d.z))); a.lisse = 1.25; a.sirene = true; inter = {"a": a, "q": q, "etape": "route", "t": 0.0, "eq": [], "bloc": 0.0, "rec": 0.0, "der": b, "fuite": b}; return true
func _soigner(dt: float) -> void:
	var I := inter; var a: Auto = I.a; var V := jv.vie; I.t += dt; a.gyro(_t); var q: Dictionary = I.q; var ici: Vector3 = q.n.position if is_instance_valid(q.n) else I.der
	if a.volee or a == jv.auto: _lacher(false); return
	if I.etape in ["route", "arret", "soin"] and not (V.gens + V.tombes + V.agents).any(func(z): return is_same(z, q)): _lacher(false); return   # parti, ou rangé : son corps sert déjà à quelqu’un d’autre
	match I.etape:
		"route":
			if q.has("terre"): q.terre = maxf(q.terre, 30.0)
			var e: float = a.position.distance_to(ici); I.der = ici
			if e < 9.5 or e < 17.0 and a.vit.length() < 1.0: I.etape = "arret"; I.t = 0.0
			elif I.t > 90.0 or not is_instance_valid(q.n): _lacher(true)
			elif I.t > 32.0 and not I.has("saut") and e > 60.0 and not V._sous_les_yeux(a.position, 60.0): I.saut = true; _rapprocher(I, ici)   # coincée dans les bouchons, loin des regards
			else: V._conduire_flic(I, dt, V._chemin(a, ici) if e > 30.0 else ici, 13.0 if e > 32.0 else 6.5)
		"arret":
			V._conduire_flic(I, dt, ici, 0.0)
			if a.vit.length() < 0.5: I.etape = "soin"; I.t = 0.0; for s in [-1.0, 1.0]: var n := Perso.new(["Medical_Male_02", "Medical_Female_03"][0 if s < 0 else 1]); add_child(n); n.equiper(null); n.position = a.position + Basis(Vector3.UP, a.cap) * Vector3(s * 1.5, 0, 1.2); I.eq.append({"n": n, "yaw": a.cap})
		"soin":
			a.vit = Vector2.ZERO; if q.has("terre"): q.terre = maxf(q.terre, 12.0)
			var arrives := 0
			for i in 2: var but: Vector3 = ici + Vector3(0.55 if i else -0.55, 0, 0.45); if _marche(I.eq[i], but, 3.2, dt, ici): arrives += 1
			if arrives == 2: I.pres = I.get("pres", 0.0) + dt
			if I.get("pres", 0.0) > 6.0 or I.t > 26.0: _emporter(); I.etape = "retour"; I.t = 0.0
		"retour":
			var ok := 0; for i in 2: if _marche(I.eq[i], a.position + Basis(Vector3.UP, a.cap) * Vector3(1.5 if i else -1.5, 0, 1.0), 2.6, dt, a.position, false): ok += 1
			if ok == 2 or I.t > 14.0: for z in I.eq: z.n.queue_free()
			if ok == 2 or I.t > 14.0: I.eq = []; I.etape = "part"; I.t = 0.0; jv.sons.jouer("porte", a.position)
		"part":
			var h := Services.centre("hopital"); V._conduire_flic(I, dt, V._chemin(a, h), 12.0); if V.dist(a.position) > 130.0 or I.t > 40.0 and not V._sous_les_yeux(a.position, 60.0) or I.t > 90.0: _lacher(true)
func _rapprocher(I: Dictionary, p: Vector3) -> void:
	var n := Vie.pres(p); var m := 1e9; var b = null; var V := jv.vie
	for x in range(-1, 2): for z in range(-1, 2):
		var c := n + Vector2i(x, z); if c.x < 0 or c.y < 0 or c.x > Ville.NX or c.y > Ville.NZ: continue
		var w := Vie.carref(c); var e := w.distance_to(p); if e < 30.0 or e > m or V._sous_les_yeux(w, 70.0) or not V.circ.all(func(o): return o.a == I.a or o.a.position.distance_to(w) > 9.0): continue
		m = e; b = w
	if b != null: var d: Vector3 = p - b; I.a.poser(b + Vector3(0, 0.02, 0), atan2(signf(d.x), 0.0) if absf(d.x) > absf(d.z) else atan2(0.0, signf(d.z))); I.bloc = 0.0; I.rec = 0.0
func _marche(z: Dictionary, but: Vector3, v: float, dt: float, regard_: Vector3, genou := true) -> bool:
	var n: Perso = z.n; var d := but - n.position; d.y = 0; var fini := d.length() < 0.35; var vers := regard_ - n.position
	if not fini: n.position += d.normalized() * minf(v * dt, d.length())
	z.yaw = lerp_angle(z.yaw, atan2(vers.x, vers.z) if fini else atan2(d.x, d.z), 1 - exp(-dt * 9)); var p := n.position; n.vivre({"x": p.x, "y": Ville.sol(p.x, p.z), "z": p.z, "yaw": z.yaw, "an": "kneel" if fini and genou else "", "mv": 0.0 if fini else v}, dt, false); return fini
func _emporter() -> void:
	var q: Dictionary = inter.q; var V := jv.vie; if is_instance_valid(q.n): inter.der = q.n.position; q.n.queue_free()
	V.gens.erase(q); V.tombes.erase(q); V.agents.erase(q); if V.controle and V.controle.get("q") == q: V.controle = {}
func _lacher(ote: bool) -> void:
	var I := inter; inter = {}; for z in I.eq: if is_instance_valid(z.n): z.n.queue_free()
	if ote and is_instance_valid(I.a): I.a.queue_free()
	elif is_instance_valid(I.a) and not jv.laissees.has(I.a) and I.a != jv.auto: jv.laissees.append(I.a)
func sirene(a: Auto) -> void: a.sirene = not a.sirene; a.gyro(_t); jv.dire("Sirène" if a.sirene else "Sirène coupée", "aide")
func autos() -> Array: return [inter.a] if inter and is_instance_valid(inter.a) else []
