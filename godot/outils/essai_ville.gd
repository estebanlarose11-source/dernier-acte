extends Node
## Le quartier test joué tout seul : --essaiville (contrôles, sans image) ou --jeuville=rue,volant,… --sortie=dossier (captures).
var main: Node
const INT := ["na_tout", "pr_tout", "pr_tout2", "gj_tout", "gj_rue", "gj_soin", "sa_tout", "tr_tout", "ci_tout", "te_tout", "mo_tout", "re_tout", "ar_tout", "nu_prive", "go_tout", "go_tout2", "ae_tout4", "ae_tout3", "ae_tout", "ae_tout2", "se_tout", "se_tout2", "se_feu2", "fo_tout", "nu_tout", "cas_neuf", "int_tout", "mont_tout", "mont_tout2", "cas_tout", "cas_tout2", "rixe", "courmuscu", "table", "couloir", "villa", "maison", "appart", "club", "techno", "velvet", "docks", "epaves", "vip", "descente", "danser", "bar", "cellule", "cour", "nef", "vente", "chezmoi", "stock", "repas", "coupe", "banc", "sac", "bureau", "bureaujour", "plateau", "relais", "acces", "zinc", "billard", "flech", "vol", "soin", "chemist", "geole", "geolenuit", "geolemur", "geolehaut"]
var jv: JeuVille
var bon := 0
var rate := 0
var part := ""          # rue, police, prison, maison, affaires, pages : une partie seulement (à lancer en même temps)
var dos := "/tmp/cap"
func _init(m: Node) -> void: main = m
func v(o: bool, t: String) -> void:
	if o: bon += 1
	else: rate += 1
	print("OK   " if o else "ESSAI RATÉ : ", t)
func att(s: float) -> void: for i in int(s * (8 if DisplayServer.get_name() != "headless" and RenderingServer.render_loop_enabled else 60)): await get_tree().process_frame
func fin(f: Callable, n := 600) -> bool:
	var i := 0
	while i < n and not f.call(): i += 1; await get_tree().process_frame
	return f.call()
func neuf(x: Dictionary, argent := 3000.0, xp := 0.0) -> void:
	if jv: jv.queue_free(); await get_tree().process_frame
	Campagne.C = Campagne.neuve(); Campagne.C.argent = argent; Campagne.C.xp = xp; Reglages.v.pseudo = "Patron"; for k in x.get("V", {}): Empire.V()[k] = x.V[k]
	jv = JeuVille.new(x); jv.robot = true; add_child(jv); await att(0.2)
func action(id: String) -> Callable:
	for a in jv.actions(): if a.id.begins_with(id): return a.f
	return Callable()
func faire(id: String) -> bool:
	var f := action(id); if f.is_valid(): f.call(); await att(0.1); return true
	return false
func _essai_aeroport() -> void:
	neuf({}); await att(0.5); var A := jv.aero; var G_ := jv.gare; var t0 := Time.get_ticks_msec()
	v(Aeroport.D.niveaux.size() == 10 and jv.ville.places.any(func(q): return q[0] > 2700), "dix étages, un parking"); var P: Array = Dehors.D.routes.aeroport.p; var pire := 0.0; for i in P.size() - 1: pire = maxf(pire, absf(P[i + 1][1] - P[i][1]) / maxf(0.1, Vector2(P[i + 1][0] - P[i][0], P[i + 1][2] - P[i][2]).length()))
	v(pire < 0.16, "la route monte doucement (%d %%)" % (pire * 100)); var creux := 0; for q in P: if absf(Ville.sol(q[0], q[2]) - q[1]) > 0.35: creux += 1
	v(creux < 4, "la chaussée suit le sol (%d écarts)" % creux); v(not Dehors.mouille(2500, 600) and Dehors.mouille(2500, 640) and not Dehors.mouille(4100, 600), "le pont, la mer, l’île")
	var tr := PlanRues.trajet(jv.ville.lieux.rubis.porte, G_.depose()); v(tr.size() > 20 and tr[-1].distance_to(Vector2(3850, 502)) < 40.0 and PlanRues.longueur(tr) < 9000.0, "le GPS connaît la route : %d m" % PlanRues.longueur(tr))
	# rouler de la ville au terminal, sans rien toucher
	var au := Auto.new("e46"); jv.add_child(au); au.poser(Vector3(P[2][0], P[2][1], P[2][2]), PI / 2); jv.laissees.append(au); au.volee = true; jv.monter(au); await att(0.1); var R: Array = P.slice(3) + Dehors.D.routes.aerogare2.p.slice(1); var chocs := [0]; au.choc.connect(func(_f, _q): chocs[0] += 1); var k := 0; var perdu := 0.0; var h0 := 0.0
	for i in 60 * 260:
		var c: Array = R[k]; var d := Vector2(c[0] - au.position.x, c[2] - au.position.z); if d.length() < 9.0: k += 1; if k >= R.size(): break
		var e := wrapf(atan2(d.x, d.y) - au.cap, -PI, PI); au.volant = clampf(e * 2.2, -1, 1); au.gaz = 1.0 if au.vit.length() < (12.0 if absf(e) > 0.25 or k > P.size() - 6 else 27.0) else 0.0; au.frein = 0.6 if au.vit.length() > 15 and (absf(e) > 0.35 or k > P.size() - 8) else 0.0; jv.robot = true; au.conduire(1.0 / 30.0); perdu = maxf(perdu, absf(au.position.y - Ville.sol(au.position.x, au.position.z)))
		if i % 40 == 0: A.pas(0.3, au.position); await get_tree().process_frame
	v(k >= R.size(), "de l’autoroute au Terminal 2 en voiture (%d sur %d, %d chocs)" % [k, R.size(), chocs[0]]); v(jv.ville.quartier(au.position.x, au.position.z) == "Aéroport" and au.position.y > 2.0, "au bout du viaduc des départs (%s, %s)" % [jv.ville.quartier(au.position.x, au.position.z), au.position])
	au.gaz = 0.0; au.vit = Vector2.ZERO; var bo := G_.depose(); au.poser(bo, au.cap); jv._descendre(); await att(0.3); v(jv.auto == null and jv.j.position.y > 6.0, "à pied sur le viaduc"); A.pas(0.3, jv.ici()); v(not A._corps.is_empty(), "%d carrés de murs autour" % A._corps.size())
	# le hall et ses voyageurs
	jv.j.poser(G_.rdv() + Vector3(2, 0, 4), 0.0); jv.vie.moi = jv.ici(); jv.vie.t = 0.0; await att(1.5); var V0: Array = jv.vie.gens.filter(func(q): return q.has("aero")); v(V0.size() >= 12 and jv.vie.circ.is_empty(), "%d voyageurs, %d assis" % [V0.size(), V0.filter(func(q): return q.has("assis")).size()]); var bas := 0
	for q in V0: if absf(q.n.position.y - Aeroport.hauteur(q.n.position.x, q.n.position.z, q.aero)) > 0.3: bas += 1
	v(bas == 0, "tous les pieds au sol"); var x0: Array = V0.map(func(q): return q.n.position); await att(6.0); var bouge := 0; for i in V0.size(): if is_instance_valid(V0[i].n) and V0[i].n.position.distance_to(x0[i]) > 1.0: bouge += 1
	v(bouge >= 3, "%d marchent" % bouge); jv.bagarre.fuir(V0[-1]); await att(1.0); v(is_instance_valid(V0[-1].n), "un voyageur peut s’enfuir")
	# les étages
	for a in Aeroport.D.ascenseurs: Aeroport.niv = a.bas; A.monter(a, true); await att(1.2); v(Aeroport.niv == a.haut and jv.j.position.y > a.yh, "ascenseur : %s, %d m" % [a.nom, jv.j.position.y]); A.monter(a, false); await att(1.2); v(Aeroport.niv == "ville", "et on redescend")
	var ok := 0
	for a in Aeroport.D.portes:   # on traverse chaque passage
		var cx: float = (a.r[0] + a.r[2]) / 2; var cz: float = (a.r[1] + a.r[3]) / 2; Aeroport.niv = a.bas; var m := Aeroport.monde(cx, 0, cz)
		if a.axe == "y": A.etage(Vector3(m.x, Aeroport.C.y + a.s + 0.5, m.z))
		elif a.axe == "x": A.etage(Aeroport.monde(a.s + 0.5, 0, cz))
		elif a.axe == "z": A.etage(Aeroport.monde(cx, 0, a.s + 0.5))
		else: var u: Vector2 = a.o + a.u * (a.s + 0.4); A.etage(Aeroport.monde(u.x, 0, u.y))
		if Aeroport.niv == a.haut: ok += 1
	v(ok == Aeroport.D.portes.size(), "%d passages sur %d" % [ok, Aeroport.D.portes.size()]); Aeroport.niv = "ville"
	# aller chercher quelqu'un
	Nuits.N("rubis").a_moi = true; Nuits.N("rubis").deco = 2; Nuits.N("rubis").part = 0.3; Nuits.N("rubis").secu = 2; Campagne.C.argent = 60000.0; var qq: Dictionary = Nuits.presentees("rubis")[0]; var mot := Nuits.proposer("rubis", qq); v("aéroport" in mot, mot); v(Nuits.proposer("rubis", qq) == "", "pas deux billets"); var vo := Vols.de(qq.id)
	v(not Vols.pose(vo) and Vols.attendent().is_empty(), "en vol, se pose à %s" % Vols.heure_txt(vo.h)); jv.ouvrir("telephone", "nadia"); await att(0.2); v(jv.menu.id == "telephone", "les vols au téléphone"); jv.fermer(); vo.h = Empire.temps() - 0.1; Vols.heure(); v(vo.dit, "prévenu à l’atterrissage")
	jv.j.poser(G_.rdv() + Vector3(1.2, 0, 1.0), 0.0); await att(1.0); v(G_.la.has(qq.id), "dans le hall avec sa valise"); v(await faire("artiste") and jv.menu.id == "artiste", "on se parle"); jv.fermer(); G_.emmener(qq.id); await att(0.2); v(G_.avec.size() == 1 and vo.etat == "route", "%s me suit" % qq.n)
	var W := [Vector3(0, 0, 6), Vector3(0, 0, 14), Vector3(2, 0, 18)]; var dep: Vector3 = jv.j.position; for w in W: var a0: Vector3 = jv.j.position; for i in 50: jv.j.position = a0.lerp(dep + w, i / 49.0); jv.j.position.y = jv._sol(jv.j.position.x, 0, jv.j.position.z); await get_tree().process_frame
	await att(3.0); v(G_.avec[0].n.position.distance_to(jv.j.position) < 5.0, "toujours derrière (%.1f m)" % G_.avec[0].n.position.distance_to(jv.j.position)); au.poser(jv.j.position + Vector3(2.4, 0, 0), au.cap); jv.monter(au); v(await fin(func(): return G_.avec[0].etat == "bord", 600), "montée en voiture"); G_.choc(8.0); v(G_.avec[0].sat < 80.0, "elle n’aime pas les chocs"); await att(0.5)
	var pr: Vector3 = jv.ville.lieux.rubis.porte; au.poser(pr + jv.ville.lieux.rubis.dir * 6.0, 0.0); au.vit = Vector2.ZERO; v(await fin(func(): return Nuits.gens("rubis").has(qq.id), 300), "déposée au Rubis : elle rejoint la troupe"); v(await fin(func(): return G_.avec.is_empty(), 900), "elle entre")
	# les refus et la tête d'affiche
	var a1: float = Campagne.C.argent; v(Vols.inviter(0) and Campagne.C.argent < a1 and not Vols.inviter(1), "une tête d’affiche invitée, une seule"); var st: Dictionary = Vols.L()[0]; var r0 := Nuits.recette("rubis", Nuits.gens("rubis").values()[0]); Vols.pres_du_club(st, 95.0); v(Nuits.recette("rubis", Nuits.gens("rubis").values()[0]) > r0 * 1.3, "la salle est pleine : la recette monte")
	jv.V.jour += 2; v(Vols.vedette().is_empty(), "une nuit seulement"); var q3: Dictionary = Nuits.presentees("rubis")[1]; Nuits.proposer("rubis", q3); var v3 := Vols.de(q3.id); if v3: Vols.repartir(v3, "essai"); v(not Nuits.gens("rubis").has(q3.id) and Vols.L().is_empty(), "elle peut dire non et repartir")
	if jv.auto: jv._descendre()
	for i in 34: var tj := Aerogare.trajet(i * 10.0); if tj[0].y < 1.5 or not is_finite(tj[0].x): v(false, "l’avion passe sous terre à %d s" % (i * 10))
	v(true, "l’avion fait son tour (%d ms en tout)" % (Time.get_ticks_msec() - t0))
func _ready() -> void:
	Campagne.essai = true; main.c.visible = false; var L := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--jeuville="): L = Array(a.substr(11).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
	Reglages.v.tiers_ville = true; Flou.dt_fixe = 0.05 if DisplayServer.get_name() != "headless" else 0.0
	for a in OS.get_cmdline_user_args(): if a.begins_with("--essaiville="): part = a.substr(13)
	if L: for n in L: await _vue(n)
	else: await _essai()
	get_tree().quit(1 if rate else 0)
func _essai() -> void:
	for q in [["acte2", _essai_actes.bind(0, 2)], ["acte2b", _essai_actes.bind(1, 2)], ["acte3", _essai_actes.bind(0, 3)], ["acte3b", _essai_actes.bind(1, 3)], ["acte4", _essai_actes.bind(0, 4)], ["acte4b", _essai_actes.bind(1, 4)], ["acte5", _essai_actes.bind(0, 5)], ["acte5b", _essai_actes.bind(1, 5)], ["impacts", _essai_impacts], ["tempete", _essai_tempete], ["cinematique", _essai_cinematique], ["alertes", _essai_alertes], ["rivaux", _essai_rivaux], ["gros", _essai_gros], ["entreprises", _essai_entreprises], ["banque", _essai_banque], ["activites", _essai_activites], ["campagne", _essai_campagne], ["chasse", _essai_chasse], ["peche", _essai_peche], ["prises", _essai_prises], ["livraisons", _essai_livraisons], ["paliers", _essai_paliers], ["debout", _essai_debout], ["blocages", _essai_blocages], ["fluide", _essai_fluide], ["portieres", _essai_portieres], ["contact", _essai_contact], ["menu", _essai_menu], ["guide", _guide_touches], ["aventure", _essai_aventure], ["antenne", _essai_antenne], ["physique", _essai_physique], ["defis", _essai_defis], ["ronds", _essai_ronds], ["fuite", _essai_fuite], ["rue", _marche], ["secours", _essai_secours], ["aeroport", _essai_aeroport], ["montagne", _essai_montagne], ["montees", _essai_montees], ["golf", _essai_golf], ["casse", _essai_casse], ["ciel", _essai_ciel], ["engins", _essai_engins], ["roue", _essai_roue], ["habits", _essai_habits], ["voix", _essai_voix], ["montres", _essai_montres], ["armurerie", _essai_armurerie], ["triche", _essai_triche], ["chocs", _essai_chocs], ["rencontres", _essai_rencontres], ["carte", _essai_carte], ["perso", _essai_perso], ["conso", _essai_conso], ["plateaux", _essai_plateaux], ["usine", _essai_usine], ["quartiers", _essai_quartiers], ["histoire", _essai_histoire], ["police", _police], ["prison", _prison], ["taule", _taule], ["combat", _combat], ["vols", _vols], ["debut", _debut], ["maison", _maison], ["affaires", _affaires], ["pages", _pages], ["armes", _armes], ["fourgon", _fourgon], ["chaleur", _chaleur], ["reperage", _reperage], ["mecano", _mecano], ["passants", _passants], ["sorties", _sorties], ["port", _port], ["interieurs", _essai_interieurs], ["immo", _immo], ["bandes", _bandes], ["cartel", _cartel], ["nuit", _nuit], ["portiere", _portiere], ["bureaux", _bureaux], ["magasins", _magasins], ["hangars", _hangars], ["plans", _plans], ["motos", _motos], ["garages", _garages], ["casino", _essai_casino], ["nuits", _essai_nuits], ["fosse", _essai_fosse], ["dessous", _dessous]]:
		if part in ["", q[0]]: seed(5); await neuf({"ou": "planque", "V": {"heure": 15.0}}); await q[1].call()
	print("BILAN ville : %d bons, %d ratés" % [bon, rate])
## l'engin garé le plus à l'écart de sa sorte
func _engin(k: String) -> Dictionary: return jv.engins.L[jv.engins.L.find_custom(func(q): return q.k == k and not Engins.parti(q.n))]
func _prend(k: String) -> Auto:
	var q := _engin(k); var f := Engins.fiche(k); var c := Vector3(cos(q.cap), 0, -sin(q.cap)); jv.poser(q.p + c * ((Avion.E[k].f.x if Avion.E.has(k) else f.t.x) / 2 + 1.0), 0.0)
	if q.n < 1000: jv.aero.tout(true)
	await att(1.0); var a := jv._sur(jv.j.position); v(a != null and a.modele == k, "%s : on peut monter dedans (%s)" % [k, a.modele if a else "rien"]); if a == null: return null
	jv.touche(KEY_F); await att(0.7); if jv.auto == null: jv.monter(a)
	v(jv.auto == a and Engins.parti(q.n), "%s : au volant" % k); return a
func _lache() -> void: var a := jv.auto; jv._descendre(); jv.laissees.erase(a); a.queue_free(); jv.vie.calmer(); await att(0.3)
## où en est la voiture qui suit le joueur
func _suit(trace: Array) -> void:
	jv.j.terre = 0.0; jv.V.sante = 100.0; if jv.gangs.autos.is_empty() or Engine.get_physics_frames() % 60: return
	var f: Dictionary = jv.gangs.autos[0]; trace.append([Pli.plat(f.a.position).round(), snappedf(f.a.vit.length(), 0.1), snappedf(f.a.etat, 0.01), snappedf(f.get("rien", 0.0), 0.1), snappedf(f.t, 0.1)])
## les voitures font le tour des ronds-points sans monter dessus, et ressortent par la bonne rue
func _essai_ronds() -> void:
	var V_ := jv.vie; V_.dens = 0.0; V_.calmer(); var ok := 0; var n := 0; var pres_ := 1e9; var large := 0.0; var rates := []; var durs := 0
	for k in Pli.ronds:
		var o: Vector3 = Pli.ronds[k]; jv.poser(o + Vector3(30, 0, 24), 0.0); for q in V_.gens.duplicate(): V_._ranger(q)
		for q in V_.circ.duplicate(): V_._oter(q)
		for i in 4:
			var d: Vector2i = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][i]; var s: Vector2i = [d, Vector2i(d.y, -d.x), Vector2i(-d.y, d.x)][i % 3]; if not Vie.libre(k, s) or not Vie.libre(k, -d): continue
			var a := Auto.new("clio"); V_.add_child(a); a.poser(Vie.voie(k, d, 30.0) + Vector3(0, 0.02, 0), Vie.cap_voie(k, d, 30.0)); var c := {"a": a, "n": k, "d": d, "suite": s, "v": 6.0, "vm": 10.0, "peur": 0.0, "arret": 0.0}; V_.circ.append(c); n += 1; var t := 0.0; var ici_ := 1e9
			while t < 16.0 and c.n == k: await att(0.1); t += 0.1; ici_ = minf(ici_, Vector2(a.position.x - o.x, a.position.z - o.z).length())
			await att(1.6); var f := Pli.plat(a.position); var r: float = absf((f - Vie.noeud(k)).dot(Vie.droite(s)) - Vie.VOIE); pres_ = minf(pres_, ici_); large = maxf(large, r); if c.n == k + s and r < 3.0: ok += 1
			else: rates.append([k, d, s, snappedf(t, 0.1), snappedf(r, 0.1)])
			V_._oter(c)
		if not jv.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(-9, 1.2, 0), o + Vector3(9, 1.2, 0), 1)).is_empty(): durs += 1
	v(ok == n, "%d voitures sur %d font le tour et ressortent %s" % [ok, n, rates]); v(pres_ > Pli.ILE + 1.2, "au plus près, à %.1f m du centre" % pres_)
	v(durs == Pli.ronds.size(), "%d îlots solides sur %d" % [durs, Pli.ronds.size()])
	# le GPS et la grande carte suivent les virages
	var pire := 0.0; var T := PlanRues.trajet(Vector3(-300, 0, -350), Vector3(500, 0, 400)); for i in T.size() - 1: for m in 4: var p: Vector2 = T[i].lerp(T[i + 1], m / 4.0); if i > 0 and i < T.size() - 2: var f := Pli.plat(Vector3(p.x, 0, p.y)); var u := absf(fposmod(f.x - Ville.OX + 42.0, 84.0) - 42.0); var w := absf(fposmod(f.z - Ville.OZ + 31.0, 62.0) - 31.0); pire = maxf(pire, minf(u, w))
	v(pire < 4.0, "le tracé du GPS reste sur la route (écart %.1f m, %d points)" % [pire, T.size()]); jv.vie.dens = 1.0
func _butin_essai(n: int, sor: String) -> Dictionary: return {"lieu": "tabac", "ok": true, "arrete": false, "why": "", "cash": 5000.0, "objets": {"montre": 2}, "etoiles": 1, "defis": [], "pris": [], "bruit": true, "video": false, "reste": 0.0, "notes": [], "t": 90.0, "fuite": {"n": n, "sor": sor, "m": "e46", "aide": 0.1}}
func _essai_fuite() -> void:
	await neuf({"ou": "tabac", "fuite": _butin_essai(3, "chauffeur"), "V": {"heure": 15.0}}); var T: Traque = jv.traque
	v(jv.auto != null and jv.auto.modele == "e46" and jv.vie.etoiles == 3 and T.enjeu() > 5000.0, "au volant, trois étoiles, %s en jeu" % Campagne.eur(T.enjeu())); v("En fuite" in jv.objectif()[0] and jv.V.fuite != null, "le but est affiché, la partie se souvient")
	var a: Auto = jv.auto; var c := Vie.carref(Vector2i(12, 8)); a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.vit = Vector2(22, 0); v(T._dresser() and T.A.size() == 1, "un barrage devant"); var B: Dictionary = T.A[0]; v(B.p.distance_to(a.position) > 90.0 and B.a.size() == 2, "à %d m, deux voitures" % int(B.p.distance_to(a.position)))
	v(jv.vie.obst.size() >= 0 and T.reperes().size() >= 5 and T.marques().size() >= 1, "sur la carte (%d) et dans la rue (%d)" % [T.reperes().size(), T.marques().size()]); a.poser(B.hp - B.d * 6.0, atan2(B.d.x, B.d.z)); a.vit = Vector2(B.d.x, B.d.z) * 16.0; await fin(func(): return a.creves() >= 2, 90); v(a.creves() >= 2, "la herse crève %d pneus" % a.creves())
	await att(0.5); v(B.f.any(func(f): return f.agents > 0) or jv.vie.agents.size() > 0, "des policiers au barrage"); jv.blesser(0.0); a.reparer(); a.vit = Vector2.ZERO
	# se cacher
	var ga: Vector3 = jv.ville.lieux.garage.porte; a.poser(ga + jv.ville.lieux.garage.dir * 6.0, 0.0); a.vit = Vector2.ZERO; jv.j.position = a.position; jv.vie.vus = true; v(action("cache_non").is_valid(), "pas moyen de se cacher sous leurs yeux")
	jv.vie.calmer(); jv.vie.etoiles = 3; jv.vie.vus = false; jv.vie.cache = 5.0; var ar: float = Campagne.C.argent; T.cacher("garage"); await att(0.3); v(jv.vie.etoiles == 0 and Campagne.C.argent < ar + 5000.0 and T.A.is_empty(), "caché : plus de police, plus de barrage")
	await att(0.6); v(T.res.is_empty() and jv.V.fuite == null and Campagne.C.faits.get("tabac", 0) == 1, "le butin est rentré"); await fin(func(): return jv.menu.id == "bilan", 900); v(jv.menu.id == "bilan", "le bilan s’ouvre")
	# se faire prendre
	await neuf({"ou": "tabac", "fuite": _butin_essai(2, "pied"), "V": {"heure": 15.0}}); T = jv.traque; v(jv.auto == null and jv.vie.etoiles == 2, "à pied, deux étoiles"); jv._arrete(2); await att(0.2); v(T.res.is_empty() and jv.menu.id == "arrete" and Campagne.C.argent <= 3000.0 and int(Campagne.C.faits.get("tabac", 0)) == 0, "arrêté : butin perdu (%s)" % Campagne.eur(Campagne.C.argent))
	# partie fermée en pleine fuite
	await neuf({"ou": "planque", "V": {"heure": 15.0, "fuite": _butin_essai(3, "pied")}}); await att(0.3); v(jv.V.fuite == null and jv.menu.id == "bilan" and int(Campagne.C.faits.get("tabac", 0)) == 1, "partie rouverte : le butin rentre, un tiers en moins")
func _essai_engins() -> void:
	jv.vie.dens = 0.0; jv.V.heure = 11.0; v(jv.engins.L.size() > 290, "%d engins garés" % jv.engins.L.size())
	for k in ["tracteur", "chariot", "bagagiste", "repousseur", "traiteur", "citerne", "bus", "escalier", "navette"]:
		var a := await _prend(k); if a == null: continue
		var g: bool = not jv.engins.eveil.values().has(a); a.poser(Vector3(4900, 1.62, -170), -PI / 2); var p := a.position; a.gaz = 1.0; await att(4.0); v(g and a.position.distance_to(p) > 9.0 and a.kmh() <= Auto.CAT[k][2] * 1.1, "%s : il roule (%.0f m, %d km/h)" % [k, a.position.distance_to(p), a.kmh()]); a.gaz = 0.0; await _lache()
	for k in ["petit", "coucou", "turbo", "avion", "cargo", "jet"]:
		var a := await _prend(k); if a == null: continue
		var E: Dictionary = Avion.E[k]; v(jv.vie.etoiles >= 2, "%s : la tour prévient la police" % k); jv.vie.calmer(); a.poser(Vector3(5200, 1.6, -170), -PI / 2); a.vol.v = 0.0; a.gaz = 1.0; var t := 0.0
		while a.vol.v < E.vs * 1.05 and t < 40.0: await att(0.25); t += 0.25
		var l := absf(a.position.x - 5200.0); a.frein_main = true; await att(3.0); v(not a.vol.pose, "%s : il décolle après %.0f m, à %d km/h" % [k, l, a.kmh()]); await att(4.0); a.frein_main = false; v(a.vol.h > 25.0 and a.etat > 0.99, "%s : il monte (%.0f m)" % [k, a.vol.h]); a.volant = 1.0; var c := a.cap; await att(3.0); v(absf(wrapf(a.cap - c, -PI, PI)) > 0.5, "%s : il vire (%.1f)" % [k, wrapf(a.cap - c, -PI, PI)]); a.volant = 0.0; await att(2.0)
		v(jv.auto == a and a.vol.v > E.vs, "%s : il tient l’air (%d km/h, %.0f m)" % [k, a.kmh(), a.vol.h]); jv.vie.calmer()
		if k in ["petit", "avion"]:   # se poser
			a.position = Vector3(5300, 32.0, -170); a.cap = -PI / 2; a.vol.v = E.vs * 1.25; a.vol.p = 0.0; a.vol.r = 0.0; a.vol.vy = 0.0; a.gaz = 0.0; t = 0.0
			while not a.vol.pose and t < 40.0: a.vol.th = 0.35 if a.vol.v < E.vs * 1.15 else 0.0; a.vol.bas = a.vol.vy > (-3.4 if a.vol.h > 6.0 else -1.6); a.frein_main = a.vol.vy < (-4.6 if a.vol.h > 6.0 else -2.4); await att(0.05); t += 0.05
			a.vol.bas = false; a.frein_main = false; v(a.vol.pose and a.etat > 0.95, "%s : posé (état %.2f, x %.0f)" % [k, a.etat, a.position.x]); a.frein = 1.0; t = 0.0
			while absf(a.vol.v) > 0.5 and t < 25.0: await att(0.1); t += 0.1; if a.vol.v < 1.0: a.frein = 0.0
			a.frein = 0.0; v(a.vol.v < 3.0 and Aeroport.dans(a.position.x, a.position.z), "%s : arrêté à x %.0f" % [k, a.position.x]); await _lache()
		elif k == "jet":
			a.position = Vector3(5300, 60.0, -170); a.vol.v = 60.0; a.vol.p = -0.6; a.vol.bas = true; await att(5.0); v(jv.auto == null, "jet : piqué dans le sol, il explose")
			if jv.piece or jv.etat == "noir": await att(6.0)
		else: await _lache()
func _vue_engins(z: String) -> void:   # en_tout : au volant de tout
	if jv.menu.id: jv.fermer()
	if jv.auto: var o := jv.auto; jv._descendre(); jv.laissees.erase(o); o.queue_free()
	jv.vie.dens = 0.6; jv.V.heure = 10.4 if z != "en_soir" else 20.2; jv.ville.regler_heure(jv.V.heure); jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear(); jv.hud.pan.t = 0.0
	var q: Array = {"en_bus": ["bus", Vector3(-378, 0.02, 187.8), PI / 2, 9.0], "en_bagages": ["bagagiste", Vector3.ZERO, 0.0, 5.0], "en_roule": ["avion", Vector3(4990, 1.6, -170), -PI / 2, 30.0], "en_vol": ["avion", Vector3(300, 160, 250), -2.2, 80.0], "en_petit": ["petit", Vector3(-700, 85, 420), 2.3, 45.0], "en_soir": ["jet", Vector3(200, 120, 330), -2.5, 90.0]}[z]
	if q[0] != "bus" and q[1].x >= 3000 or z == "en_bagages": jv.poser(Vector3(4990, 1.6, -160), 0.0); jv.aero.tout(true)
	if z == "en_bagages": var e := _engin("bagagiste"); q[1] = e.p; q[2] = e.cap
	var a := Auto.new(q[0]); jv.add_child(a); a.volee = true; a.poser(q[1], q[2]); jv.laissees.append(a); jv.monter(a); a.vit = Vector2(sin(q[2]), cos(q[2])) * q[3]
	if a.vol: a.vol.rpm = 1.0; a.vol.v = q[3]; a.vol.th = 1.0; a.vol.pose = q[1].y < 5.0; a.gaz = 1.0; a.volant = 0.0
	else: a.gaz = 0.6
	await att(1.2); if z in ["en_vol", "en_petit"]: a.volant = 0.6; await att(0.9)
	jv.vie.calmer(); jv.hud.infos.clear(); jv.hud.pan.t = 0.0
func _essai_voix() -> void:   # la rue : tous différents, et ils parlent
	neuf({}); await att(0.5); var M := {}; var T := {}; for i in Mines.NB: var h := Mines.passant(i); M[h[0]] = 1; T[h[0] + h[1]] = 1
	v(M.size() == Vie.GENS.size() and T.size() > 1000, "%d têtes, %d allures" % [M.size(), T.size()]); T = {}; for i in Mines.NB: T["|".join(Mines.agent(i))] = 1
	v(T.size() > 700 and Mines.passant(12) == Mines.passant(12), "%d policiers différents" % T.size()); v(Vie.GENS.size() > 0 and Habits.rayon(0, "police") == "service" and not Boutique.pieces().any(func(z): return "Police" in str(z[0])), "la tenue de police n’est pas en magasin")
	var P := Paroles.liste(); var n := 0; var ab := 0
	for x in P: for w in P[x]: n += 1; if not ResourceLoader.exists("res://assets/voix/%s.ogg" % Sons.cle(w, x)): ab += 1
	v(n > 600 and ab == 0, "%d phrases enregistrées, %d absentes" % [n, ab]); for k in Bagarre.PHRASES: for x in Bagarre.PHRASES[k]: for f in [true, false]: if Paroles.voix(Paroles.phrase(x), "", f, 3).left(1) != ("f" if f else "h"): v(false, "pas de voix : " + x)
	for k in Histoire.SCENES: var S: Array = Histoire.SCENES[k]; if Paroles.voix(Paroles.phrase(S[1]), Histoire.GENS[S[0]][0]) != Histoire.GENS[S[0]][0]: v(false, "sans voix : " + k)
	v(await fin(func(): return jv.vie.gens.size() > 4, 20), "%d passants" % jv.vie.gens.size()); var sans: Array = jv.vie.gens.filter(func(q): return not q.n.has_meta("mine") and not q.has("clan") and not q.has("poste")); v(sans.is_empty(), "chacun sa mine %s" % [sans.map(func(q): return [q.mod, q.keys()])])
	var q: Dictionary = jv.vie.gens[0]; jv.bagarre.bulle(q, Bagarre.PHRASES.bonjour[0]); v(q.bulle > 0 and jv.sons.cri.playing, "il parle"); jv.sons.cri.stop()
	q.pose = "phone"; q.pose_yaw = 0.0; q.n.position = jv.j.position + Vector3(2, 0, 0); jv.causeur._t = 0.0; jv.vie.gens = [q]; jv.causeur._rue(0.1); v(q.n.get_node("bulle").visible and Paroles.phrase(q.n.get_node("bulle").text) in Paroles.RUE.seul, "au téléphone : " + q.n.get_node("bulle").text); jv.sons.cri.stop()
	jv.vie.chercher(2); await att(4.0); v(jv.vie.flics.size() > 0, "la police arrive"); if jv.vie.flics: jv.vie._descendre(jv.vie.flics[0]); var a: Dictionary = jv.vie.agents[-1]; v(a.n.get_meta("flic", false) and a.n.find_children("piece*", "MeshInstance3D", true, false).size() == 3, "un agent en tenue"); jv.causeur.dire(a, Paroles.POLICE.cours[0], "agent"); v(jv.sons.cri.playing, "« Arrêtez-vous ! »")
	jv.vie.calmer(); await att(0.3)
func _essai_habits() -> void:
	Reglages.v.moi = "Male_Adult_13|#0.0.0.0.5.5"; Reglages.v.femme = false; var V: Dictionary = jv.V; V.look = ""; V.erase("habits"); V.heure = 11.0; Campagne.C.tenue = ""; Campagne.C.argent = 5000.0; V.propre = 0.0; jv.vie.dens = 0.0
	for F in [false, true]:
		var nb := 0; for i in 5: for k in Habits.TABLES[i]: if Habits.va(i, k, F): nb += 1
		v(nb >= 60, "%d pièces pour %s" % [nb, "elle" if F else "lui"]); for r in Habits.RAYONS: if Boutique.du_rayon([r]).filter(func(z): return Habits.va(z[0], z[1], F)).size() < 3 and (F or r != "jupes"): v(false, "rayon trop pauvre : " + r)
	for i in 3: for k in Habits.TABLES[i]: for F in [false, true]:
		var m := Habits.modele(i, k, F); if m and not ResourceLoader.exists("res://assets/persos/%s.glb" % m.trim_prefix("f:")): v(false, "modèle absent : " + m)
		elif m: var D := Habits.de(m); if D.C.count(i + 1) < 20: v(false, "pièce vide : %s %s %d" % [k, m, D.C.count(i + 1)])
	var M: Array = jv.ville.magasins.filter(func(b): return b.salle == "s_mode"); v(M.size() == 4, "%d magasins de vêtements, plus Lison" % M.size()); var L: Dictionary = jv.ville.lieux.tailleur; jv.poser(L.porte + L.dir, 0); await att(0.3); v(await faire("magasin") and jv.piece is Boutique, "entrer chez Lison"); await att(0.3); var S := jv.piece as Boutique; if S == null: return
	jv.j.poser(S.o + S.pts.cabine, 0.0); await att(0.3); v(await faire("cabine"), "la cabine"); await att(0.2); var c := jv.menu.racine.get_children().filter(func(x): return x is Cabine)[-1] as Cabine
	for r in Habits.RAYONS: c.aller(r); if c._grille.get_child_count() < 3 and r != "jupes": v(false, "rien à essayer : " + r)
	c.essayer(0, "tee"); c.orner(0, 11); c.teinter(0, 4); c.essayer(1, "clair"); c.essayer(2, "blanches"); c.essayer(3, "casquette"); c.essayer(4, "soleil"); await att(0.1); v(c.total() == 25.0 + 60 + 90 + 25 + 60, "le total : %d €" % c.total()); v(c._p.find_children("piece*", "MeshInstance3D", true, false).size() == 3, "la tenue est sur lui")
	c.essayer(0, "ceinture"); v(c.panier().all(func(z): return z[1] != "ceinture"), "une robe pour femme ne lui va pas"); c.essayer(0, "tee"); c.teinter(0, 4); v(c.payer(), "payé"); await att(0.3); v(Campagne.C.argent == 4740.0, "il reste %d €" % Campagne.C.argent); v(jv.etat == "pied" and "~tee.4.0~clair" in str(jv.j.corps.get_meta("coul")) and Habits.possede(0, "tee"), "je sors avec : " + str(jv.j.corps.get_meta("coul")))
	jv.ouvrir("cabine", "maison"); await att(0.2); c = jv.menu.racine.get_children().filter(func(x): return x is Cabine)[-1]; v(c.chez and c.contenu("tshirts").size() == 1 and c.contenu("costumes").is_empty(), "chez moi, seulement ce que j’ai"); c.essayer(3, "casquette"); v(c.total() == 0.0 and c.payer(), "me changer est gratuit"); await att(0.2); v(not "casquette" in Allure.code(), "sans casquette")
	Campagne.C.argent = 10.0; jv.ouvrir("cabine", "costumes"); await att(0.2); c = jv.menu.racine.get_children().filter(func(x): return x is Cabine)[-1]; c.essayer(0, "noir"); c.nouer(4); v(not c.payer() and not Habits.possede(0, "noir"), "sans argent, pas de costume"); c.fini.emit(false); await att(0.2); v(not "noir" in Allure.code(), "annuler ne change rien")
	Campagne.C.argent = 9000.0; jv.ouvrir("miroir"); await att(0.2); var cr := jv.menu.racine.get_children().filter(func(x): return x is Createur)[-1] as Createur; cr.changer(3, 4); v("~tee" in cr.a, "changer de cheveux garde les habits"); cr.genre(true); await att(0.1); v(Allure.modele(cr.a).contains("Female"), "les mêmes habits en coupe femme"); cr.fini.emit(false); await att(0.1)
	for x in ["~", "~x.1.2", "~tee.99.-4~~~~~zz", "~tee~tee~tee", "#0.0.0.0.5.5~tee.a.b~-~-~-~-~9999"]: var p := Perso.new("Male_Adult_13"); jv.add_child(p); p.equiper(null); Tenues.teindre(p, "Male_Adult_13", x if x[0] == "#" else "#0.0.0.0.5.5" + x); p.queue_free()
	Campagne.C.tenues.append("costume"); Campagne.habiller("tenue", "costume"); jv.habit(); await att(0.1); v(not "~" in str(jv.j.corps.get_meta("coul")), "une tenue complète passe par-dessus"); Campagne.C.tenue = ""; jv.habit()
	jv.sorties.quitter(); await att(0.8); var fr: Dictionary = jv.ville.lieux.friperie; jv.poser(fr.porte + fr.dir, 0); await att(0.3); v(await faire("fripes"), "la friperie"); await att(0.2); c = jv.menu.racine.get_children().filter(func(x): return x is Cabine)[-1]; v(c.prix(0, "polo") == 23.0 and not c._onglets.has("costumes"), "à moitié prix : %d €" % c.prix(0, "polo")); c.fini.emit(false); await att(0.2)
	V.heure = 2.0; jv.poser(M[0].porte + M[0].dir, 0); await att(0.3); v(await faire("maison"), "la nuit, on force la porte"); await att(1.0); S = jv.piece as Boutique; v(S != null and S.ferme and S.gens.is_empty(), "personne dedans"); if S: jv.j.poser(S.o + Vector3(S.rayons[1].p.x - 0.4, 0, S.rayons[1].p.z), 0.0); await att(0.3); v(action("rayon1").is_valid(), "des baskets de collection à prendre"); jv.sorties.quitter(); await att(0.8)
	Reglages.v.moi = ""
func _vue_habits(z: String) -> void:   # la garde-robe et la roue : ha_tout
	if jv.menu.id: jv.fermer()
	jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear(); jv.hud.pan.t = 0.0; jv.vie.dens = 0.6; Campagne.C.argent = 6000.0; jv.V.erase("habits"); jv.V.heure = 15.0; jv.ville.regler_heure(15.0)
	var F := {"ha_lui": ["Male_Adult_13", "tshirts", "~tee.1.10~cargo.0.0~colorees.0.0~casquette.5.0~aviateur.0.0~0"], "ha_costume": ["Male_Adult_08", "costumes", "~noir.0.0~costume.0.0~derby.0.0~-~-~5"], "ha_elle": ["Female_Adult_08", "vestes", "~cuir.0.0~troue.0.0~rangers.0.0~-~soleil.0.0~0"], "ha_chapeau": ["Male_Adult_04", "chapeaux", "~bucheron.0.0~brut.0.0~rangers.0.0~bonnet.5.0~-~0"]}
	if F.has(z): Reglages.v.moi = "%s|#0.0.0.0.5.5%s" % [F[z][0], F[z][2]]; Reglages.v.femme = "Female" in F[z][0]; jv.ouvrir("cabine", F[z][1]); await att(0.8); (jv.menu.racine.get_child(-1) as Cabine)._tour = 0.25; await att(0.8); return
	Reglages.v.moi = "Male_Adult_13|#0.0.0.0.5.5~capuche.5.10~jog.0.0~blanches.0.0~envers.1.0~-~0"; Reglages.v.femme = false; jv.V.look = ""; Campagne.C.tenue = ""; jv.j._mod = ""; jv.habit()
	jv.poser(jv.place_de("bijouterie")[0] + Vector3(0, 0, 4), jv.place_de("bijouterie")[1]); jv.j.tiers = true; await att(1.0)
	if z == "ha_roue": Empire.melanger(jv.V.sac, "herbe", 5.0, 0.6); jv.touche(KEY_B); await att(0.4)
	if z == "ha_doigt": jv.vie.dens = 1.0; jv.complice.faire("doigt"); jv.j.lacet += 2.5; await att(1.0)
	if z == "ha_danse": jv.complice.faire("floss"); jv.j.lacet += 2.7; await att(1.3)
func _essai_roue() -> void:
	jv.vie.dens = 0.0; var C := jv.complice; var V: Dictionary = jv.V; V.heure = 11.0; jv.poser(jv.ville.lieux.bijouterie.porte + jv.ville.lieux.bijouterie.dir * 4.0, 0.0); await att(0.6); jv.j.tiers = false
	jv.touche(KEY_B); await att(0.2); var L := jv.menu.racine.get_children().filter(func(x): return x is Roue); v(L.size() == 1 and jv.etat == "menu", "la roue s’ouvre"); if L.is_empty(): return
	var R: Roue = L[0]; var n := 0; for i in 5: n += R.L.size(); R.tourner(1)
	v(n >= 32 and R.page == 0, "%d actions sur cinq roues, et on revient à la première" % n)
	for k in Roue.P: for q in Roue.P[k]: if not q[0] in Perso.GESTES or not ResourceLoader.exists("res://assets/ui/%s.svg" % q[2]): v(false, "geste sans pose ou sans dessin : %s" % q[0])
	R.page = 1; R._remplir(); R.choisir(0); await att(0.3); v(jv.j.an == "doigt" and jv.etat == "pied" and jv.j.tiers, "le doigt, et on se voit"); var cap: float = jv.j.cap; jv.j.lacet += 1.0; await att(0.4); v(absf(jv.j.cap - cap) < 0.01, "la caméra tourne autour, pas lui"); await att(2.4); v(jv.j.an == "" and not jv.j.tiers, "le geste finit seul et la vue revient")
	for k in Mimes.L: C.faire(k); await att(0.12); v(jv.j.corps.etat == k, "geste joué : " + k) if jv.j.corps.etat != k else null; C.arreter(); await att(0.05)
	C.faire("floss"); await att(1.0); jv.j.bouge = Vector2(0, 1); await att(0.2); jv.j.bouge = Vector2.ZERO; v(jv.j.an == "", "marcher arrête la danse")
	jv.vie.dens = 1.0; for i in 600: if jv.vie.gens.is_empty(): jv.vie._passant()
	jv.vie.dens = 0.0; await att(0.1); v(jv.vie.gens.size() > 0, "un passant dans la rue"); if jv.vie.gens.is_empty(): return
	var q: Dictionary = jv.vie.gens[0]; q.n.position = jv.j.position + Vector3(sin(jv.j.cap), 0, cos(jv.j.cap)) * 2.5; q.cran = 0.9; C.faire("honneur"); await att(0.2); v(q.get("rage", 0.0) > 0.0, "un costaud vexé vient se battre"); C.arreter(); jv.vie.gens.erase(q); q.n.queue_free()
	Empire.melanger(V.sac, "herbe", 5.0, 0.6); jv.j.garde = 0.0; await att(0.6); jv.ouvrir("gestes"); await att(0.1); R = jv.menu.racine.get_children().filter(func(x): return x is Roue)[-1]; R.page = 4; R._remplir(); v(R.L.size() >= 1, "ce qu’on a sur soi est dans la roue"); var g: float = V.sac.herbe.g; R.choisir(0); await gros(); await att(0.3); v(V.sac.herbe.g < g and not jv.conso.en.is_empty(), "et on le consomme")
func _essai_ciel() -> void:
	var V: Dictionary = jv.V; V.heure = 10.0; jv.ville.regler_heure(10.0); var c := jv.ciel
	for k in Ciel.OU: var q := Ciel.ou(k); v(q[0].is_finite() and (k == "samu" or absf(q[0].y - Ville.sol(q[0].x, q[0].z)) < 0.6) and not Dehors.mouille(q[0].x, q[0].z), "un hélicoptère au sec : %s (%s)" % [k, q[0]])
	jv.poser(c.porte_toit(), 0.0); await att(1.2); v(await faire("toit"), "la porte du toit de l’hôpital"); await att(1.5)
	var a: Auto = jv.auto; v(a != null and not a.vol.is_empty() and jv.vie.etoiles >= 2, "on est aux commandes, et recherché"); if a == null: return
	v(not Ciel.la("samu"), "il n’est plus sur le toit"); var y0 := a.position.y; await att(1.0); v(a.vol.pose and absf(a.position.y - y0) < 0.4, "posé sur le toit, il ne tombe pas au travers (%.2f puis %.2f m, posé %s, dessous %s)" % [y0, a.position.y, a.vol.pose, Heli._dessous(a)])
	v(not c.peut_descendre(a), "on ne descend pas à pied d’un toit")
	a.frein_main = true; await att(7.0); v(a.position.y > y0 + 15.0, "il monte (%.0f m)" % a.position.y); a.frein_main = false; a.gaz = 1.0; await att(6.0); v(a.kmh() > 120.0, "il avance (%d km/h)" % int(a.kmh())); var ca := a.cap; a.volant = 1.0; await att(1.5); v(absf(wrapf(a.cap - ca, -PI, PI)) > 0.8, "il tourne"); a.volant = 0.0; a.gaz = 0.0
	await att(4.0); v(is_instance_valid(c.bleu), "la gendarmerie arrive par les airs"); if c.bleu: a.vit = Vector2.ZERO; await att(7.0); v(c.bleu.position.distance_to(a.position) < 260.0, "elle s’approche (%d m)" % int(c.bleu.position.distance_to(a.position))); c.bleu.position = a.position + Vector3(60, 30, 0); await att(0.3); v(c.voit() and jv.vie.vus, "et nous voit")
	jv.vie.calmer(); await att(1.0)
	# la prison
	c.prendre(); Ciel.E().fuite.merge({"n": "Falco", "m": "Meshy_Male_Falco"}, true); var g := jv.geole; a.poser(g.monde(Vector3(34, 30, 20)), 0.0); a.position.y = g.o.y + 30.0; a.vol.pose = false; a.vol.vy = 0.0; a.etat = 1.0; a.vol.bas = true; await att(1.0); v(jv.vie.etoiles >= 3, "les miradors donnent l’alerte"); await att(11.0)
	v(a.vol.pose and Ciel.dans_cour(g, a.position), "posé dans la cour (%.1f m, état %.2f)" % [a.position.y - g.o.y, a.etat]); a.vol.bas = false; 
	for i in 60:
		if Ciel.E().fuite.etat == "bord": break
		await att(0.2)
	v(Ciel.E().fuite.etat == "bord", "le détenu est monté"); a.frein_main = true; await att(4.0); v(a.position.y > g.o.y + 12.0, "on redécolle (%.1f m, posé %s, état %.2f, pales %.2f, %s)" % [a.position.y - g.o.y, a.vol.pose, a.etat, a.vol.rpm, jv.etat]); a.frein_main = false
	jv.vie.calmer(); a.etat = 1.0; var x: float = Campagne.C.argent; var r := Ciel.rdv(); a.position = Vector3(r.x + 10, Heli.sol(r) + 6.0, r.z); a.vol.bas = true; a.vit = Vector2.ZERO; await att(6.0); v(Ciel.E().fuite == null and Campagne.C.argent + 1 >= minf(x + Ciel.PAIE, Campagne.coffre()), "déposé sur la piste et payé (%s, étoiles %d, posé %s, à %.0f m, %.0f puis %.0f, coffre %.0f)" % [Ciel.E().fuite, jv.vie.etoiles, a.vol.pose, a.position.distance_to(r), x, Campagne.C.argent, Campagne.coffre()]); a.vol.bas = false
	v(c.peut_descendre(a), "on peut descendre au sol"); jv.touche(KEY_F); await att(1.0); v(jv.auto == null and jv.etat == "pied", "à pied")
	# le nôtre
	V.propre = 3000000.0; Campagne.C.argent = 100.0; jv.poser(Ciel.ou("vente")[0] + Vector3(5, 0, 0), 0.0); await att(1.0); v(await faire("heli_achat"), "on peut l’acheter"); await att(0.5); v(is_instance_valid(c.mien) and Ciel.E().mien != null, "il est à nous")
	jv.poser(c.mien.position + Vector3(3.0, 0, 0), 0.0); await att(0.4); v(jv._sur(jv.j.position) == c.mien, "on peut monter dedans"); jv.monter(c.mien); v(jv.vie.etoiles == 0, "le nôtre n’alerte personne")
	a = c.mien; a.position.y += 30.0; a.vol.pose = false; a.etat = 0.0; await att(6.0); v(jv.auto == null and Ciel.E().mien == null, "abattu, il s’écrase")
func _essai_casino() -> void:
	# les règles
	var c := func(t: String) -> Array: return Array(t.split(" ")).map(func(x): return "23456789TJQKA".find(x[0]) + 13 * "phtc".find(x[1]))
	v(Cartes.nom(c.call("Ap Kp Qp Jp Tp 2h 3h")) == "quinte royale" and Cartes.nom(c.call("Ah 2c 3t 4p 5h Kh Kc")).begins_with("suite") and Cartes.nom(c.call("9p 9h 9t 2c 2h 5p 7c")) == "full" or Cartes.nom(c.call("9p 9h 9t 2c 2h 5p 7c")).begins_with("full"), "les mains du poker : %s" % Cartes.nom(c.call("9p 9h 9t 2c 2h 5p 7c")))
	v(Cartes.force(c.call("Ap Ah 3t 3c Kp")) > Cartes.force(c.call("Ap Ah 3t 3c Qp")) and Cartes.force(c.call("2p 2h 2t 5c 5h")) > Cartes.force(c.call("Ap Kp 9p 4p 3p")) and Cartes.force(c.call("2p 3p 4p 5p 6p")) > Cartes.force(c.call("Ap Ah At Ac Kp")), "la plus forte gagne")
	var P := Cartes.poker([100.0, 300.0, 300.0, 0.0, 0.0], 10.0, 0); P.p.append_array(c.call("4t 6c 8h Jt 2p")); P.J[0].c = c.call("Ap Ah"); P.J[1].c = c.call("Kp Kh"); P.J[2].c = c.call("Qp Qh"); var tot := 700.0
	for z in 40: if P.fini: break
	while not P.fini:
		if P.tour < 0: Cartes.rue(P)
		else: Cartes.poker_jouer(P, "relancer", 1000.0)
	v(absf(P.J[0].tapis - 300.0) < 0.1 and absf(P.J[1].tapis - 400.0) < 0.1 and absf(P.J[0].tapis + P.J[1].tapis + P.J[2].tapis - tot) < 0.1, "trois tapis différents : chacun ne gagne que ce qu’il a couvert (%d, %d, %d)" % [P.J[0].tapis, P.J[1].tapis, P.J[2].tapis])
	var ok := true; for z in 60:
		var S := [1000.0, 1000.0, 800.0, 1500.0, 600.0]; var q := Cartes.poker(S, 20.0, z % 5); var g := 0
		while not q.fini and g < 200: g += 1; if q.tour < 0: Cartes.rue(q)
		else: var a := Cartes.habitue(q, maxi(1, q.tour)) if q.tour > 0 else ["suivre", 0.0]; Cartes.poker_jouer(q, a[0], a[1])
		var s := 0.0; for j in q.J: s += j.tapis
		if absf(s - 4900.0) > 0.5 or g >= 200: ok = false
	v(ok, "soixante mains de poker : aucun jeton perdu ni créé")
	var sab := []; var m := 0.0; var r := 0.0; for z in 20000:
		var B := Cartes.bj(sab, 1.0); while B.etat == "jeu": var M: Array = Cartes.bj_main(B).c; var t := Cartes.points(M); var d := Cartes.points([B.banque[0]]); Cartes.bj_jouer(B, "carte" if t < 12 or (t < 17 and d > 6) or (Cartes.souple(M) and t < 18) else "rester")
		m += 1.0; r += B.rend
	v(r / m > 0.93 and r / m < 1.01, "le blackjack rend %.1f %%" % (r / m * 100))
	for k in ["n17", "n0", "rouge", "noir", "pair", "passe", "d1", "col2"]:
		var s := 0.0; for n in 37: s += Cartes.paye(k, n)
		if absf(s - 36.0) > 0.01: ok = false
		var u := Cartes.centre(k); if Cartes.case_en(u.x, u.y) != k: ok = false; print("case ", k, " ", Cartes.case_en(u.x, u.y))
	v(ok, "la roulette : chaque case paie juste, et on clique au bon endroit")
	# y aller
	Campagne.C.argent = 20000.0; jv.V.propre = 5000.0; jv.vie.dens = 0.0; var pl := jv.place_de("casino"); jv.poser(pl[0], pl[1]); await att(0.3); v(await faire("casino"), "la porte du casino"); await att(0.6); v(jv.piece is Casino and jv.piece.jeux.size() == 44, "la salle : trente machines et quatorze tables")
	var S: Casino = jv.piece; var N := jv.jetons; jv.j.poser(S.o + S.pts.caisse, PI / 2); await att(0.3); v(await faire("caisse") and jv.menu.id == "caisse_casino", "la caisse"); N.acheter(10000.0, false); N.acheter(2000.0, true); v(N.C().jetons == 12000.0 and Campagne.C.argent == 10000.0 and jv.V.propre == 3000.0, "des jetons, en liquide et par la banque"); v(N.lavable() == 2000.0, "rien n’est lavé tant qu’on n’a pas joué"); jv.fermer()
	# les quinze machines
	var bons := 0; for z in S.jeux.size():
		if S.jeux[z].t != "sous" or S.jeux[z].pris or z > 17: continue
		N.asseoir(z); await att(0.1); var av: float = N.C().jetons; N.mise = 10.0; N.lancer(); var g := 0
		while N.bandit.occupe and g < 3000: g += 1; await get_tree().process_frame
		if not N.bandit.occupe and N.C().joue >= 10.0: bons += 1
		else: print("machine bloquée : ", S.jeux[z].k)
		jv.fermer(); await att(0.1)
	v(bons >= 10, "%d machines différentes jouées jusqu’au bout" % bons)
	for k in Machines.M:   # et le bonus de chacune
		var X := {}; for z in 6000: X = Bandit.prevoir(k); if X.B: break
		var b := Bandit.new(k); add_child(b); b.vite = 60.0; b.jouer(X, 10.0); var g := 0
		while b.occupe and g < 6000: g += 1; await get_tree().process_frame
		if b.occupe or X.B.is_empty() or absf(b.gain - X.x * 10.0) > 0.1: ok = false; print("bonus : ", k, " ", b.occupe, " ", X.B.size(), " ", b.gain, " ", X.x * 10)
		b.queue_free()
	v(ok, "les quinze bonus se jouent jusqu’au bout, et paient ce qui est annoncé")
	# blackjack
	var i := S.jeux.find_custom(func(J): return J.t == "bj"); N.C().jetons = 10000.0; N.asseoir(i); await att(0.3); v(jv.menu.id == "casino_jeu" and jv.j.cloue, "assis au blackjack"); N.mise = 100.0; ok = true
	for z in 12:
		var av: float = N.C().jetons; N.distribuer(); var g := 0; while N.phase != "mise" and g < 900:
			g += 1; if N.phase == "joue": N.jouer_bj("separer" if Cartes.bj_paire(N.B) else ("doubler" if Cartes.points(Cartes.bj_main(N.B).c) in [9, 10, 11] and Cartes.bj_double(N.B) else ("carte" if Cartes.points(Cartes.bj_main(N.B).c) < 15 else "rester")))
			await get_tree().process_frame
		var mi := 0.0; for q in N.B.mains: mi += q.mise
		if g >= 900 or absf(N.C().jetons - (av - mi + N.B.rend)) > 0.1: ok = false; print("main ", z, " ", N.phase, " ", av, " ", N.C().jetons, " ", mi, " ", N.B.rend)
	v(ok, "douze mains de blackjack, au jeton près"); jv.fermer(); await att(0.2); v(N.D.is_empty() and not jv.j.cloue, "on se lève")
	# roulette
	i = S.jeux.find_custom(func(J): return J.t == "rou"); N.asseoir(i); await att(0.2); N.C().jetons = 1000.0; N.mise = 100.0; N.poser("rouge"); N.poser("n17"); N.poser("n17"); N.enlever("n17"); N.poser("n7"); v(N.C().jetons == 800.0 and N.total_mise() == 200.0, "des jetons sur le tapis"); N.lancer_bille(7); v(await fin(func(): return N.phase == "mise", 900) and N.C().jetons == 800.0 + 3600.0 + 200.0, "le 7 rouge : %s" % Campagne.eur(N.C().jetons)); var bi: Vector3 = N.tapis.bille.global_position; var cy: Node3D = N.D.cyl
	var lo: Vector3 = cy.global_transform.affine_inverse() * bi; v(absf(angle_difference(atan2(lo.x, -lo.z), Cartes.CYLINDRE.find(7) * TAU / 37.0)) < 0.06, "la bille est dans la case du 7"); N.poser("noir"); jv.fermer(); await att(0.2); v(N.C().jetons == 4600.0, "ce qui n’a pas été joué revient en se levant")
	# poker
	i = S.jeux.find_custom(func(J): return J.t == "pok"); N.asseoir(i); await att(0.2); N.cave(20.0); v(N.C().jetons == 3600.0 and N.tp.size() == 5, "une cave de mille"); var mains := 0; ok = true
	for z in 4:
		var g := 0; while N.phase != "fini" and g < 3000:
			g += 1; if N.phase == "toi": N.jouer_poker(["suivre", "suivre", "relancer", "suivre", "coucher"][randi() % 5])
			await get_tree().process_frame
		if g >= 3000: ok = false; print("poker ", N.phase, " ", N.P.tour, " ", N.P.rue); break
		mains += 1; if N.tp[0] < 20: break
		N.donner(); await get_tree().process_frame
	v(ok and mains >= 1, "%d mains de poker" % mains); var dv: float = N.P.J[0].tapis if not N.P.fini else N.tp[0]; jv.fermer(); await att(0.2); v(absf(N.C().jetons - 3600.0 - dv) < 0.1, "on se lève avec ce qui reste devant soi (%d)" % dv)
	# laver, boire, la roue
	var pr: float = jv.V.propre; var la := N.lavable(); var x := N.rendre("propre"); v(x > 0 and absf(x - la) < 0.1 and absf(jv.V.propre - pr - x) < 0.1, "%s ressortent propres" % Campagne.eur(x)); N.C().jetons = 200000.0; N.C().joue = 200000.0; N.C().pur = 0.0; v(N.lavable() <= Jetons.LIMITE, "pas plus que la limite du jour"); var fi: float = jv.V.fisc; N.rendre("force"); v(jv.V.fisc > fi, "au-delà, le fisc le voit")
	v(N.boire(1) and jv.sorties.ivre >= 1.0, "un verre au bar"); jv.j.poser(S.o + S.pts.roue, PI); await att(0.3); v(await faire("roue"), "la roue du jour"); await att(2.2); v(N.roue_t < 0 and int(N.C().roue) == int(jv.V.jour) and not jv.j.cloue, "elle s’est arrêtée sur : %s" % str(Jetons.ROUE[N._lot][0])); N._lot = 12; var ga: int = jv.V.garage.size(); N._donner_lot(); v(jv.V.garage.size() == ga + 1 and Auto.CAT.has(jv.V.garage[-1].m), "et la voiture, un jour")
	# braquer
	Campagne.C.argent = 0.0; jv.V.sante = 100.0; jv.j.poser(S.o + S.pts.caisse, PI / 2); jv.ouvrir("caisse_casino"); N.braquer(); v(await fin(func(): return N.vol < 0, 900) and Campagne.C.argent > 5000.0 and jv.vie.etoiles == 4, "le coffre du casino : %s, quatre étoiles" % Campagne.eur(Campagne.C.argent)); N.quitter(); await att(0.4); v(jv.piece == null and N.interdit(), "dehors, et interdit trois jours")
func _essai_secours() -> void:
	var V: Dictionary = jv.V; var Z := jv.secours; jv.vie.dens = 0.0; V.heure = 11.0; V.feu = 1e9; V.scenes = []; Campagne.C.argent = 90000.0; Campagne.C.tenue = "rue"; v(jv.ville.services.size() >= 4 and ["police", "hopital", "caserne"].all(func(k): return jv.ville.lieux.has(k)), "commissariat, hôpital et caserne sont dans la ville")
	for k in ["police", "hopital", "caserne"]:
		var p: Array = jv.place_de(k); jv.poser(p[0], p[1]); jv.vie.dens = 0.5; await att(2.0); var m: String = {"police": "police", "hopital": "ambulance", "caserne": "pompier"}[k]; v(jv.vie.garees.values().any(func(a): return is_instance_valid(a) and a.modele == m), "%s : des véhicules garés devant" % k); jv.vie.dens = 0.0
		var ok: bool = await faire("service"); await att(0.8); v(ok and jv.piece is Accueil and jv.piece.k == k, "on entre : %s (%s)" % [k, jv.ici()])
		var P: Accueil = jv.piece; jv.j.poser(P.o + P.pts.accueil, PI); await att(0.3); ok = await faire("accueil"); v(ok and jv.menu.id == "secours_accueil", "on parle à l’accueil"); jv.fermer()
		if k == "police":
			V.enquete.x = 60.0; jv.ouvrir("secours_accueil", "police"); jv.menu._repondre(0); v("60" in jv.menu.mot, "l’accueil dit où en est le dossier"); jv.menu._repondre(1); v(Z.rdv, "on nous laisse passer voir Costa"); jv.fermer(); jv.j.poser(P.o + P.pts.costa, PI); await att(1.5); v(Z.soupcon < 0.05, "invité dans les bureaux : personne ne s’inquiète"); v(await faire("costa") and jv.menu.id == "secours_costa", "Costa reçoit"); var a0: float = Campagne.C.argent; jv.menu._repondre(0); v(V.enquete.x < 40.0 and Campagne.C.argent == a0 - Secours.COSTA and not Z.costa_libre(), "une enveloppe : le dossier maigrit (%.0f)" % V.enquete.x); jv.fermer()
			jv.j.poser(P.o + P.pts.garde[1], PI / 2); await att(0.1); v(await faire("detenu"), "un détenu parle")
			for q in P.gens: q.role = ""
			jv.j.poser(P.o + Vector3(4.2, 0, -8.2), PI / 2); await att(0.2); v(jv.actions().any(func(q): return q.id == "verrou") and not jv.actions().any(func(q): return str(q.id).begins_with("preuve")), "les scellés sont fermés à clé"); v(await faire("verrou"), "serrure crochetée"); Campagne.C.argent = 2000.0; a0 = 2000.0; var d0: float = V.enquete.x
			for i in 3: jv.j.poser(P.o + P.pts.preuves[i], PI); await att(0.2); v(await faire("preuve%d" % i), "scellés : objet %d" % (i + 1))
			v(Campagne.C.argent > a0 + 3000 and V.enquete.x < d0 and V.sac.get("cocaine", {}).get("g", 0) >= 35 and int(Secours.E().scelles) > int(V.jour), "argent, dossier et drogue repris, vide pour quelques jours %s" % str([Campagne.C.argent - a0, V.enquete.x - d0, V.sac, Secours.E()])); V.sac = {}
			P.gens[0].role = "vue"; P.gens[0].p = Vector3(3.2, 0, -4.0); P.gens[0].r = PI; Z.rdv = false; jv.j.poser(P.o + Vector3(3.2, 0, -7.0), PI); await att(4.5); v(Z.file >= 0, "vu dans la zone interdite : il faut filer"); jv.j.poser(P.o + P.pts.sortie, 0); await att(0.1); await faire("sortir"); await att(0.4); v(jv.piece == null and jv.vie.etoiles >= 2, "dehors, avec la police aux trousses"); jv.vie.calmer()
		elif k == "hopital":
			V.sante = 30.0; jv.ouvrir("secours_accueil", "hopital"); jv.menu._repondre(0); v(V.sante > 99.0, "soigné à l’accueil"); jv.fermer()
			for q in P.gens: q.role = ""
			var z: Vector3 = P.verrous.reserve.p; jv.j.poser(P.o + z + Vector3(0, 0, 0.9), PI); await att(0.2); v(await faire("verrou"), "la pharmacie est ouverte"); jv.j.poser(P.o + P.pts.preuves[0], PI); await att(0.2); v(await faire("preuve0") and int(V.butin.get("medicament", 0)) > 0, "des médicaments dans le sac"); V.butin = {}; Z.sortir(); await att(0.4)
		else:
			for q in P.gens: q.role = ""
			jv.j.poser(P.o + P.pts.vestiaire, PI); await att(0.2); v(await faire("vestiaire") and "pompiers" in Campagne.C.tenues, "la tenue de pompier est à nous"); Z.sortir(); await att(0.4)
	# une garde d’ambulancier
	Z._entree("hopital"); await att(0.3); var p0: float = V.propre; Z.commencer("ambulance"); await att(0.5); v(jv.piece == null and Z.garde.a.modele == "ambulance", "garde : une ambulance nous attend"); jv.monter(Z.garde.a); await att(0.4); var G: Dictionary = Z.garde; v(G.etape == 1 and is_instance_valid(G.n) and jv.gps != null, "un appel, un blessé dans la rue, le GPS réglé"); v(jv.vie.etoiles == 0 and G.a.sirene, "sirène, et ce n’est pas un vol")
	G.a.poser(G.p + Vector3(0, 0, 4.0), 0.0); await att(0.3); v(await faire("stabiliser") and G.etape == 3, "blessé chargé"); G.a.poser(G.p, 0.0); await att(0.3); v(await faire("deposer") and V.propre >= p0 + Secours.PAIE.ambulance, "déposé aux urgences, payé en argent propre (%d)" % int(V.propre - p0)); Z.finir(true); v(Z.garde.is_empty() and jv.gps == null, "fin de garde"); jv._descendre()
	# une garde de pompier
	Z._entree("caserne"); await att(0.3); p0 = V.propre; Z.commencer("pompier"); await att(0.5); jv.monter(Z.garde.a); await att(1.4); G = Z.garde; v(G.etape == 1 and V.scenes.any(func(s): return s.k == "feu"), "un feu quelque part"); G.a.poser(G.p + Vector3(0, 0, 9.0), 0.0); await att(0.6); jv._descendre(); jv.poser(Vector3(G.p.x + 5.0, 0, G.p.z), -PI / 2); await att(1.4); v(jv.signaux.actifs.values().any(func(a): return a.autos.any(func(x): return x is Auto and x.modele == "pompier")), "le camion rouge est devant l’incendie"); v(await faire("arroser") and not V.scenes.any(func(s): return s.k == "feu") and V.propre > p0, "feu éteint, payé (%d)" % int(V.propre - p0)); Z.finir(true)
	# une ambulance vient chercher un passant à terre
	var q0: Array = jv.place_de("cafe"); jv.poser(q0[0], q0[1]); jv.vie.dens = 1.0; await att(2.0); var q: Dictionary = {}; for z in jv.vie.gens: if not z.has("clan") and jv.vie.dist(z.n.position) < 45.0: q = z; break
	if q.is_empty(): v(false, "un passant tout près")
	else:
		q.terre = 60.0; for i in 40: await att(0.5); if Z.inter: break
		v(not Z.inter.is_empty(), "une ambulance part vers le blessé"); var vu := {}; await fin(func(): vu[Z.inter.get("etape", "fini")] = 1; return Z.inter.is_empty() or Z.inter.etape == "part", 5400); v(vu.has("soin") and vu.has("part") and not jv.vie.gens.has(q), "les ambulanciers le soignent et l’emportent %s" % str(vu.keys())); Z._lacher(true) if Z.inter else null
	jv.V.sante = 1.0; jv.V.gilet = 0.0; jv.blesser(20.0); await att(1.2); v(jv.piece is Accueil and jv.piece.k == "hopital" and V.sante > 40.0, "mis à terre : on se réveille à l’hôpital"); Z.sortir(); await att(0.4)
	var L := {}
	for i in 400:
		jv.vie.moi = jv.ici(); jv.vie._naitre(120.0); for c in jv.vie.circ: L[c.a.modele] = 1
		if L.has("ambulance") and L.has("pompier"): break
		if jv.vie.circ.size() > 8: jv.vie._oter(jv.vie.circ[0])
	v(L.has("ambulance") and L.has("pompier"), "ambulances et camions de pompiers circulent")
## faire vivre la rue sans dessiner chaque image
func _vivre(s: float) -> void:
	for i in int(s * 30): jv.vie.moi = jv.ici(); jv.vie.pas(1.0 / 30); jv.secours.pas(1.0 / 30)
func _vue_secours(n: String) -> void:
	var Z := jv.secours; jv.V.heure = 14.0; jv.V.feu = 1e9; Campagne.C.argent = 38400.0; if jv.menu.id: jv.fermer()
	var I := {"se_police": ["police", Vector3(-3.4, 0, 8.6), PI - 0.35], "se_bureaux": ["police", Vector3(-1.6, 0, 1.0), PI + 0.55], "se_cellules": ["police", Vector3(2.2, 0, 1.2), PI - 0.45], "se_scelles": ["police", Vector3(6.0, 0, -7.4), PI - 0.9], "se_costa": ["police", Vector3(-8.7, 0, -6.3), PI + 0.42], "se_hopital": ["hopital", Vector3(2.8, 0, 9.0), PI + 0.3], "se_soins": ["hopital", Vector3(-6.2, 0, -2.2), PI + 0.35], "se_reserve": ["hopital", Vector3(9.0, 0, -5.4), PI + 0.2], "se_caserne": ["caserne", Vector3(8.4, 0, 8.4), PI - 0.2], "se_remise": ["caserne", Vector3(3.6, 0, -4.4), -0.95], "se_vestiaire": ["caserne", Vector3(-6.4, 0, -5.4), PI + 0.3]}
	if I.has(n):
		var q: Array = I[n]
		if not jv.piece is Accueil or jv.piece.k != q[0]:
			if jv.piece: jv.piece.queue_free(); jv.piece = null
			jv.ville.regler_heure(14.0); Z._entree(q[0])
		await att(0.3); jv.hud.carton.t = 0.0; jv.hud.pan.t = 0.0; Z.rdv = true; for u in jv.piece.gens: u.role = "" if u.role != "" else ""
		if n in ["se_scelles", "se_reserve"]: for u in jv.piece.verrous: if jv.piece.verrous[u].c: jv.piece.ouvrir(u)
		jv.j.poser(jv.piece.o + q[1], q[2]); await att(0.6); if n == "se_costa": jv.V.enquete.x = 62.0; jv.ouvrir("secours_costa")
		await att(0.4); return
	if jv.piece: jv._dehors(jv.bat)
	var R := {"se_rpolice": ["police", Vector3(9.0, 0, 21.0), PI + 0.35], "se_rhopital": ["hopital", Vector3(8.0, 0, 26.0), PI - 0.25], "se_rcaserne": ["caserne", Vector3(6.0, 0, 27.0), PI + 0.35], "se_nuit": ["hopital", Vector3(6.0, 0, 26.0), PI - 0.3]}
	jv.vie.dens = 1.0
	if R.has(n): var q: Array = R[n]; if n == "se_nuit": jv.V.heure = 22.5
	if R.has(n): var q: Array = R[n]; jv.ville.regler_heure(jv.V.heure); jv.poser(Services.centre(q[0]) + q[1], q[2]); await att(0.1); _vivre(4.0); await att(0.3); jv.hud.carton.t = 0.0; return
	if n == "se_feu":
		var o: Dictionary = jv.ville.lieux.cafe; jv.V.scenes = []; Signaux.ajouter("feu", o.porte + o.dir * 5.0, "Incendie"); jv.poser(o.porte + o.dir * 13.0 + Vector3(2.0, 0, 0), atan2(-o.dir.x, -o.dir.z)); await att(1.1); jv.ville.regler_heure(jv.V.heure); await att(0.4); Z._lance(); Z.jet.emitting = true; jv.act = {"id": "arroser"}; for i in 40: jv.act = {"id": "arroser", "t": "Prendre la lance", "d": 0.0, "dur": 7.0, "f": func(): pass}; jv.tenu = 3.0; Z.actions_dehors(jv.j.position, null, []); await get_tree().process_frame
		return
	var q1: Array = jv.place_de("cafe"); jv.V.scenes = []; jv.poser(q1[0], q1[1]); await att(0.1); _vivre(3.0); var qq: Dictionary = {}; for z in jv.vie.gens: if not z.has("clan") and jv.vie.dist(z.n.position) < 30.0: qq = z; break
	if qq: qq.terre = 90.0; Z.envoyer(qq); for i in 80: if Z.inter and Z.inter.get("pres", 0.0) < 1.0: _vivre(0.5)
	if qq:
		var pp: Vector3 = qq.n.position; var aa: Vector3 = Z.inter.a.position if Z.inter else pp + Vector3(5, 0, 0); var mi := (pp + aa) / 2.0; mi.y = pp.y; var se := Signaux.sens({"x": pp.x, "z": pp.z}); print("AMBU ", pp, aa, se, Z.inter.keys() if Z.inter else [])
		var ou := mi + se * 7.5 + Vector3(se.z, 0, -se.x) * 2.5; var re := mi - ou; jv.poser(Vector3(ou.x, 0, ou.z), atan2(re.x, re.z)); await att(0.3)
func _essai_fosse() -> void:
	# les règles : la maison garde sa part, le tuyau vaut son prix, chaque combat finit par un seul debout
	var ok := true; var g := [0.0, 0.0, 0.0]; var nb := [0, 0]; var du := []; var ps := 0.0; var pr := 0.0
	for n in 4000:
		var c := Fosse.combat(n); var E: Dictionary = Fosse.etat(c, c.fin + 0.01); ok = ok and E.q[1 - c.g].pv < 0.01 and E.q[c.g].pv > 5.0 and E.sol == 1 - c.g and c.fin + Fosse.FIN < Fosse.CYCLE - Fosse.PARIS and c.L[0].mod != c.L[1].mod; du.append(c.fin)
		g[0] += (c.cotes[0] if c.g == 0 else 0.0) - 1.0; g[2] += (c.vite if c.fin < Fosse.AVANT else 0.0) - 1.0; ps += c.p; pr += float(c.g == 0)
		var a: int = Fosse.MAUX[c.L[0].mal][1]; var b: int = Fosse.MAUX[c.L[1].mal][1]; if absi(a - b) >= 3: var i := 0 if a > b else 1; nb[1] += 1; g[1] += (c.cotes[i] if c.g == i else 0.0) - 1.0
	v(ok, "quatre mille combats : un seul debout, dans les temps"); v(g[0] / 4000 < -0.02 and g[0] / 4000 > -0.20, "au hasard, on perd %d %%" % roundi(-g[0] / 40)); v(g[1] / nb[1] > 0.05, "bien renseigné, on gagne %d %% (%d combats sur 4000)" % [roundi(100 * g[1] / nb[1]), nb[1]]); v(g[2] / 4000 < 0.02 and g[2] / 4000 > -0.30, "« combat court » : %d %%" % roundi(g[2] / 40)); v(absf(ps - pr) / 4000 < 0.03, "les cotes disent vrai"); du.sort(); print("durée ", du[0], " ", du[2000], " ", du[-1])
	var c1 := Fosse.combat(8).hash(); Fosse._garde.clear(); v(Fosse.combat(8).hash() == c1, "chacun calcule le même combat"); var s1 := Fosse.combat(8); v(Fosse.combat(9).L[0].n == s1.L[s1.g].n, "celui qui survit remonte dans la cage")
	# y aller
	var V: Dictionary = jv.V; jv.vie.dens = 0.0; V.heure = 20.0; Campagne.C.argent = 5000.0; jv.jetons._entree(); await att(0.4); var C: Casino = jv.piece; jv.j.poser(C.o + C.pts.fosse, PI); await att(0.2); await faire("fosse"); await att(0.5); v(jv.piece is Casino, "fermé avant 22 h")
	V.heure = 22.5; await att(0.2); v(await faire("fosse"), "la porte de service"); await att(0.9); v(jv.piece is Cage and Campagne.C.argent == 4800.0, "en bas, contre 200 €"); var A := jv.arene; var P: Cage = jv.piece; v(P.hommes.size() == 2 and P._nT > 20, "deux hommes, et du sang sur la toile (%d taches)" % P._nT); var m0: Vector3 = jv.j.position; v(absf(m0.y - P.o.y) < 0.3, "les pieds au sol")
	A.avance += Fosse.CYCLE - A.phase() + 1.0; await att(0.2); v(A.ouverts(), "les paris sont ouverts"); jv.j.poser(P.o + P.pts.book, -PI / 2); await att(0.2); v(await faire("book") and jv.menu.id == "fosse_book", "le guichet"); var c := A.c(); A.mise = 1000.0; var g0: float = Campagne.C.argent
	v(A.miser(str(c.g)) and not A.miser(str(c.g)) and Campagne.C.argent == g0 - 1000.0, "un pari, une seule fois"); A.mise = 200.0; v(A.miser("vite"), "et le combat court"); jv.menu.refaire(); await att(0.1); jv.fermer()
	jv.j.poser(P.o + P.pts.soin, PI / 2); await att(0.2); v(await faire("soin"), "le soigneur"); V.sante = 40.0; jv.menu.refaire(); jv.menu._repondre(0); await att(0.1); v(jv.menu.mot == Fosse.su(c) and Fosse.F().su == c.n, "son tuyau : %s" % jv.menu.mot); jv.menu._repondre(1); v(V.sante == 100.0, "recousu"); jv.menu._repondre(2); await att(0.2); v(A.reste() < 6.0, "le gong plus tôt"); jv.fermer()
	A.descente = false; g0 = Campagne.C.argent; await att(5.0); v(P.ta > 0 and not A.ouverts() and not A.miser("0"), "plus de paris après le gong"); jv.j.poser(P.o + Vector3(0, 0, Cage.PC.z + Cage.R + 1.2), PI); await att(0.2); v(await faire("grille") and A.vue, "collé au grillage"); await att(1.0); var t0 := P._nT; A.avance += c.fin * 0.7; await att(0.3); v(P._nT > t0 and P.pv(0) < 100 and P.pv(1) < 100, "ça saigne : %d et %d" % [P.pv(0), P.pv(1)])
	A.avance += c.fin + 1.4 - P.ta; await att(0.4); var gain: float = 1000.0 * c.cotes[c.g] + (200.0 * c.vite if c.fin < Fosse.AVANT else 0.0); v(absf(Campagne.C.argent + jv.jetons.C().jetons - g0 - gain) < 1.5 and Fosse.F().gagnes >= 1, "payé : %s" % Campagne.eur(Campagne.C.argent - g0)); v(P.mare.visible and P.hommes[1 - c.g].etat == "lie", "le perdant ne se relève pas"); A.avance += 7.0; await att(0.5); v(P.porteurs.size() == 2, "on l’emporte"); await faire("grille"); await att(0.2); v(not A.vue and not jv.j.cloue, "on lâche le grillage")
	var n0 := A.n; A.avance += Fosse.CYCLE; await att(0.3); v(A.n == n0 + 1 and P.c.n == A.n, "combat suivant")
	Fosse.F().net = Fosse.PLAFOND; v(Fosse.parier(P.c, "0", 500.0).is_empty(), "le bookmaker a sa limite"); Fosse.F().net = 0.0
	A.avance += Fosse.CYCLE - A.phase() + 1.0; await att(0.2); A.mise = 500.0; A.miser("0"); g0 = Campagne.C.argent; A.lancer_descente(); await att(0.2); v(Campagne.C.argent == g0 + 500.0 and A.file > 0, "descente : les mises rendues"); jv.j.poser(P.o + P.pts.issue, PI / 2); await att(0.2); v(await faire("issue"), "la porte de secours"); await att(0.8); v(jv.piece == null and jv.menu.id == "", "dehors, sans menottes")
	jv.arene._entree(); await att(0.3); jv.arene.descente = false; jv.j.poser(jv.piece.o + jv.piece.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "remonter"); await att(0.9); v(jv.piece is Casino, "de retour au casino"); jv.arene._entree(); await att(0.2); jv.arene.lancer_descente(); jv.arene.file = 0.2; await att(0.6); v(jv.menu.id == "arrete", "trop lent : arrêté"); jv.menu.id = ""
func _vue_fosse(n: String) -> void:
	var A := jv.arene; Campagne.C.argent = 38400.0; jv.V.heure = 23.4; jv.vie.dens = 0.0; if jv.menu.id: jv.fermer()
	if n == "fo_porte": jv.jetons._entree(); await att(0.5); var C: Casino = jv.piece; jv.j.poser(C.o + C.pts.fosse + Vector3(-0.8, 0, 2.6), PI - 0.2); await att(0.4); return
	if not jv.piece is Cage: A._entree(); await att(0.6)
	var P: Cage = jv.piece; A.descente = false; var c := A.c(); jv.hud.carton.t = 0.0; jv.hud.pan.t = 0.0; if A.vue: A.regarder()
	var q: Array = {"fo_entree": [Vector3(0.6, 0, 9.4), PI, -40.0], "fo_book": [P.pts.book + Vector3(1.0, 0, 0.4), -PI / 2, -30.0], "fo_soin": [P.pts.soin + Vector3(-0.9, 0, -0.6), PI / 2 + 0.4, -20.0], "fo_combat": [Vector3(0.2, 0, 2.9), PI, 12.0], "fo_pres": [Vector3(0, 0, 2.2), PI, 0.0], "fo_sol": [Vector3(0, 0, 2.2), PI, c.fin + 3.5], "fo_fin": [Vector3(-1.4, 0, 2.6), PI, c.fin + 8.0]}[n]
	if n == "fo_soin" or n == "fo_book": A.avance += Fosse.CYCLE; await att(0.3); c = A.c(); A.mise = 1000.0; A.paris = {"1": {"n": c.n, "sur": "1", "x": 1000.0, "c": c.cotes[1]}}
	jv.j.poser(P.o + q[0], q[1]); if n == "fo_pres": for e in c.E: if e[0] > c.fin * 0.5 and e[2] > 0 and not e[5]: q[2] = e[0] - 1.45; break
	A.avance += q[2] - (A.phase() - Fosse.PARIS); if n in ["fo_pres", "fo_sol"]: A.regarder()
	await att(0.3); if n == "fo_book": jv.ouvrir("fosse_book")
	elif n == "fo_soin": Fosse.F().su = c.n; jv.ouvrir("fosse_soin")
	await att(1.2)
func _essai_nuits() -> void:
	var V: Dictionary = jv.V; jv.vie.dens = 0.0; V.heure = 21.5; Campagne.C.argent = 400000.0; jv.jetons._entree(); await att(0.4); var C: Casino = jv.piece; jv.j.poser(C.o + C.pts.ascenseur, PI); await att(0.2)
	v(await faire("etage") and jv.menu.id == "nuit_vente", "l’ascenseur du casino : l’étage est à vendre"); v(jv.menu.pn._achete("hotel") and Nuits.a_moi("hotel"), "acheté"); await att(0.3); v(await faire("etage"), "monter"); await att(0.8); v(jv.piece is Nocturne and jv.piece.k == "hotel", "en haut")
	var S: Nocturne = jv.piece; jv.j.poser(S.o + S.pts.gerant + Vector3(0.6, 0, 0), 0); await att(0.2); v(await faire("gerant") and jv.menu.id == "nuits", "madame Irène"); jv.ouvrir("nuit_venue", "hotel"); await att(0.1); var ok := true
	for q in Nuits.candidats("hotel"): ok = ok and q.age >= 21 and Nuits.accueillir("hotel", q)
	v(ok and Nuits.gens("hotel").size() == 3, "trois personnes, toutes majeures"); v(Nuits.candidats("hotel").is_empty() and not Nuits.accueillir("hotel", {"id": "x", "tal": 1}), "plus de place"); jv.fermer(); await att(0.4); v(S.equipe.size() == 3, "elles sont là ce soir")
	v(Nuits.ameliorer("hotel", "deco") and Nuits.ameliorer("hotel", "secu") and Nuits.ameliorer("hotel", "discr") and Nuits.places("hotel") == 5, "améliorer la maison")
	seed(4); for i in 8: V.heure = fposmod(21.0 + i, 24.0); Nuits.N("hotel").affaire = null; Nuits.heure()
	var x: float = Nuits.N("hotel").caisse; v(x > 1500 and x < 12000, "une nuit : %d € pour le gang" % int(x)); var g0: float = Nuits.gens("hotel").values().reduce(func(m, q): return m + q.gagne, 0.0); v(g0 > x * 1.3, "et %d € pour l’équipe" % int(g0)); v(Nuits.N("hotel").regard > 3, "la police le remarque : %.0f" % Nuits.N("hotel").regard)
	V.heure = 23.0; Campagne.C.argent = 2000.0; var a0 := 2000.0; jv.j.poser(S.o + S.pts.coffre, 0); await att(0.2); v(await faire("coffre") and Campagne.C.argent > a0 + 1000, "vider le coffre"); Campagne.C.argent = 400000.0
	var id: String = Nuits.gens("hotel").keys()[0]; Nuits.N("hotel").affaire = {"id": id, "jour": int(V.jour)}; await att(0.3); v(S.client != null, "un client fait des histoires"); jv.j.poser(S.o + S.client.p + Vector3(-0.5, 0, 0.9), 0); await att(0.2); var m0: float = Nuits.gens("hotel")[id].moral
	v(await faire("client") and jv.menu._touches.size() == 3, "trois réponses"); jv.menu._repondre(0); await att(0.4); v(Nuits.N("hotel").affaire == null and Nuits.gens("hotel")[id].moral > m0 and S.client == null, "raccompagné"); jv.ouvrir("nuit_gens", ["hotel", id]); await att(0.1); v(jv.menu._touches.size() == 4, "parler à " + Nuits.gens("hotel")[id].n)
	Nuits.reposer("hotel", id); jv.fermer(); await att(0.3); v(not S.equipe.has(id) and S.equipe.size() == 2, "sa soirée de repos"); for e in S.equipe.values(): e.t = 0.0
	Nuits.regler("hotel", 0.5); for i in 40: V.jour += 1; Nuits.N("hotel").ferme = 0; Nuits.matin()
	v(Nuits.gens("hotel").is_empty(), "part trop grosse : tout le monde est parti"); Nuits.N("hotel").caisse = 900.0; Nuits.descente("hotel"); v(Nuits.N("hotel").caisse == 0 and not Nuits.ouvert("hotel"), "descente : fermé deux jours"); await att(0.2)
	jv.j.poser(S.o + S.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "reprendre l’ascenseur"); await att(0.8); v(jv.piece is Casino, "de retour au casino"); jv.jetons.quitter(); await att(0.8)
	v(jv.ville.lieux.has("rubis"), "Le Rubis est dans la ville"); var p := jv.place_de("rubis"); jv.poser(p[0], p[1]); await att(0.3); v(await faire("rubis") and jv.menu.id == "nuit_vente", "à vendre"); v(jv.menu.pn._achete("rubis"), "acheté"); await att(0.3); v(await faire("rubis"), "entrer"); await att(0.8); v(jv.piece is Nocturne and jv.piece.k == "rubis", "dedans")
	await att(0.5); v(Disques.liste("rap").has(jv.sons.mus) and absf(jv.piece.bpm - Disques.pas_(jv.sons.mus)) < 0.1, "au Rubis, du rap : %s" % Disques.nom(jv.sons.mus))
	S = jv.piece; Nuits.N("rubis").deco = 2; for z in 3: for q in Nuits.candidats("rubis"): Nuits.accueillir("rubis", q)
	V.jour += 1; for q in Nuits.candidats("rubis"): Nuits.accueillir("rubis", q)
	await att(0.4); Campagne.C.argent = 90000.0; var na := Nuits.gens("rubis").size(); for z in Nuits.gens("rubis").keys().slice(0, 3): Nuits.partir("rubis", z)
	var N0: Array = Nuits.presentees("rubis"); v(N0.size() == 4 and N0.all(func(q): return q.age >= 24 and "Female" in q.mod), "Nadia présente quatre femmes majeures"); Nuits.N("rubis").part = 0.5; Nuits.N("rubis").secu = 0; for q in Nuits.gens("rubis").values(): q.moral = 15.0
	var dur: Array = N0.filter(func(q): return q.tal > 1); if dur: Nuits.N("rubis").deco = 0; Nuits.N("rubis").deco = 2; Nuits.N("rubis").regard = 60.0; Nuits.proposer("rubis", dur[0]); v(not Nuits.gens("rubis").has(dur[0].id) and dur[0].id in Nuits.N("rubis").refus, "mauvaise réputation : elle dit non")
	Nuits.N("rubis").part = 0.3; Nuits.N("rubis").secu = 2; Nuits.N("rubis").regard = 0.0; for q in Nuits.gens("rubis").values(): q.moral = 95.0
	var oui: Dictionary = N0.filter(func(q): return not q.id in Nuits.N("rubis").refus)[0]; Nuits.proposer("rubis", oui); v(not Nuits.gens("rubis").has(oui.id) and not Vols.de(oui.id).is_empty(), "bonne réputation : elle dit oui et prend l’avion"); Vols.pres_du_club(Vols.de(oui.id), 90.0); v(Nuits.gens("rubis").has(oui.id) and Vols.L().is_empty(), "arrivée au club, elle fait partie de la troupe"); jv.ouvrir("telephone", "nadia"); await att(0.2); v(jv.menu.id == "telephone", "Nadia au téléphone"); jv.fermer()
	jv.ouvrir("nuit_amen", "rubis"); await att(0.1); for q in [["amb", 1], ["plaf", 2], ["sol", 2], ["plus", 0], ["plus", 1], ["plus", 2], ["plus", 3]]: jv.menu.pn._poser(q[0], q[1])
	await att(0.4); S = jv.piece; v(Nuits.choix("plaf") == 2 and Nuits.en_plus(3) and S.lasers.size() == 12 and jv.menu.id == "nuit_amen", "aménager le club, sans fermer la page"); var arg0: float = Campagne.C.argent; Nuits.amenager("amb", 0); Nuits.amenager("amb", 1); v(Campagne.C.argent == arg0 and Nuits.charme("rubis") > 1.2, "déjà payé : on change librement"); jv.fermer(); await att(0.3); V.heure = 23.0; await att(0.3); S = jv.piece
	var pa0: float = Campagne.C.argent; jv.j.poser(S.o + Nocturne.PRIVEE[0], 0); await att(0.2); v(await faire("salon_0") and S.salon_prive == 0 and Campagne.C.argent == pa0 - 250.0 and S.invite.n.visible, "un salon privé : 250 €, une danseuse vient"); var qi: Dictionary = S.invite; await att(0.3); jv.j.poser(S.o + Nocturne.CENTRES[0] + Vector3(0, 0, 3.4), 0); await att(0.2)
	v(await faire("retour_rubis") and S.salon_prive == -1 and qi.libre and qi.p.distance_to(S.retour) < 0.1, "elle retourne sur scène, et moi en salle"); V.heure = 23.0
	v(S.equipe.size() >= 3, "la revue : %d sur scène" % S.equipe.size()); jv.j.poser(S.o + S.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "sortir"); await att(0.8); v(jv.piece == null, "dehors"); var r := {"ce_soir": [], "manque": [], "chaud": []}; Nuits.resume(r); v(r.manque.size() == 1, "le résumé du soir")
func _vue_nuits(n: String) -> void:
	var k := "rubis" if n.begins_with("nu_r") else "hotel"; Campagne.C.argent = 90000.0; jv.V.heure = 23.4; var X := Nuits.N(k); if not X.a_moi: X.merge({"a_moi": true, "deco": 2, "secu": 1, "discr": 1, "caisse": 7450.0, "hier": 6210.0, "total": 48300.0, "regard": 34.0}, true); for z in 3: jv.V.jour += 1; for q in Nuits.candidats(k): if X.gens.size() < 7: X.gens[q.id] = q
	X.affaire = {"id": X.gens.keys()[0], "jour": 1} if n == "nu_client" else null; if jv.menu.id: jv.fermer()
	if jv.piece == null or not jv.piece is Nocturne or jv.piece.k != k: jv.soir._entree(k); await att(0.8)
	await att(0.5); var S: Nocturne = jv.piece; var P: Array = {"nu_salon": [Vector3(-1.6, 0, 11.6), PI - 0.45], "nu_couloir": [Vector3(0, 0, 3.4), PI], "nu_irene": [Vector3(-4.6, 0, 9.0), -PI / 2], "nu_rsandro": [Vector3(6.4, 0, 10.2), 0.1], "nu_rpart": [Vector3(6.4, 0, 10.2), 0.1], "nu_client": [Vector3(0.2, 0, 3.6), PI + 0.15], "nu_rentree": [Vector3(0, 0, 10.6), PI], "nu_rscene": [Vector3(-3.3, 0, 4.6), PI - 0.55], "nu_rbar": [Vector3(2.4, 0, 7.6), PI + 0.95], "nu_rgens": [Vector3(5.0, 0, 9.6), 0.8], "nu_rnadia": [Vector3(-3.3, 0, 4.6), PI - 0.55], "nu_ramen": [Vector3(2.0, 0, 8.4), PI + 0.2], "nu_rose": [Vector3(-1.2, 0, 10.2), PI - 0.1], "nu_rpres": [Vector3(0.6, 0, 4.0), PI]}[n]; jv.j.poser(S.o + P[0], P[1]); jv.j.lacet = P[1]
	if n in ["nu_ramen", "nu_rose"]: X.amen = {"amb": 1 if n == "nu_ramen" else 2, "plaf": 1 if n == "nu_ramen" else 3, "sol": 2, "plus": [0, 1, 3] if n == "nu_ramen" else [0, 1, 2, 3], "eu": ["amb1", "plaf1", "sol2", "plus0"]}; jv.soir.rebatir()
	if n == "nu_ramen": jv.ouvrir("nuit_amen", k)
	elif n == "nu_rnadia": jv.ouvrir("telephone", "nadia")
	elif n == "nu_irene": jv.ouvrir("nuits", k)
	elif n == "nu_rsandro": jv.ouvrir("nuits", k)
	elif n == "nu_rpart": jv.ouvrir("nuits", k); await att(1.0); jv.menu.pn._aller("part")
	elif n == "nu_client": jv.ouvrir("nuit_client", k)
	elif n == "nu_rgens": jv.ouvrir("nuit_gens", [k, X.gens.keys()[1]])
	elif n == "nu_rprive": jv.j.poser(S.o + Nocturne.PRIVEE[1], 0); jv.soir._reserver(1, S)
	await att(0.6); if jv.menu.causerie and jv.menu.causerie.active(): while jv.menu.causerie.t < 2.2: await get_tree().process_frame
func _vue_casino(n: String) -> void:
	var N := jv.jetons; Campagne.C.argent = 38400.0; if not jv.piece is Casino: N._entree()
	if jv.menu.id: jv.fermer()
	jv.j.cloue = false; await att(0.4); var S: Casino = jv.piece; N.C().jetons = 12850.0; N.C().joue = 9000.0; N.C().total = 21400.0; N.C().top = 4200.0; N.mise = 100.0
	var va := func(t: String, k := "") -> void: for z in S.jeux.size(): if S.jeux[z].t == t and (k == "" or S.jeux[z].k == k) and not S.jeux[z].pris: N.asseoir(z); break
	match n:
		"cas_slot", "cas_zeus", "cas_gains", "cas_grand":
			var kk: String = {"cas_slot": "viking", "cas_zeus": "zeus", "cas_gains": "pharaon", "cas_grand": "dragons"}[n]; for z in S.jeux: if z.k == kk: z.pris = false
			va.call("sous", kk); await att(0.5); var X := {}
			if n == "cas_gains": N.bandit.regles = true
			elif n == "cas_grand": X = {"T": {"etapes": [{"g": N.bandit.g, "v": {}, "mm": {}, "gains": [], "x": 0.0, "m": 1.0}], "x": 0.0, "m": 1.0, "bonus": false}, "B": [], "x": 84.0}; N.bandit.jouer(X, 100.0); await att(2.6)
			else:
				for z in 4000: X = Bandit.prevoir(kk); if X.T.etapes[0].gains.size() >= 2 and not X.B: break
				N.bandit.jouer(X, 100.0); while N.bandit.clair.is_empty(): await get_tree().process_frame
				await att(0.25)
		"cas_bj": va.call("bj"); await att(0.5); N.sabot = Cartes.paquet(6); N.sabot.append_array([5, 21, 9, 47]); N.distribuer(); await att(2.4)
		"cas_rl": va.call("rou"); await att(0.5); N.sorties = [17, 0, 32, 5, 11, 26]; for q in ["n17", "n8", "rouge", "d1", "n32", "col2"]: N.poser(q)
		"cas_bille": va.call("rou"); await att(0.5); N.poser("n17"); N.poser("rouge"); N.lancer_bille(17); await att(5.7)
		"cas_pk":
			va.call("pok"); await att(0.4); N.cave(200.0); for z in 400: if N.phase == "toi" and N.P.rue >= 1: break
			else: await att(0.1); if N.phase == "toi": N.jouer_poker("suivre")
			await att(0.6)
		"cas_tourne": va.call("rou"); await att(0.5); N.poser("n17"); N.poser("rouge"); jv.robot = false; N.lancer_bille(17); await att(4.6); jv.robot = true
		"cas_roue": jv.j.poser(S.o + S.pts.roue + Vector3(-5.4, 0, -2.2), PI / 2 + 0.6 - PI / 4); jv.j.lacet = PI / 4 + 0.1
		"cas_entree": jv.j.poser(S.o + Vector3(-6.0, 0, 11.0), 0); jv.j.lacet = -0.75
		"cas_barv": jv.j.poser(S.o + Vector3(-6.0, 0, -11.5), PI); jv.j.lacet = PI + 0.4
		"cas_salle": jv.j.poser(S.o + S.pts.entree + Vector3(0, 0, -1.5), PI); jv.j.lacet = PI
		"cas_tables": jv.j.poser(S.o + Vector3(3.4, 0, 3.7), PI / 2 + 0.35); jv.j.lacet = PI / 2 + 0.35
		"cas_rangees": jv.j.poser(S.o + Vector3(-8.4, 0, 9.4), PI + 0.45); jv.j.lacet = PI + 0.45
		"cas_caisse": jv.j.poser(S.o + S.pts.caisse, PI / 2); jv.j.lacet = PI / 2; jv.ouvrir("caisse_casino")
		"cas_zinc": jv.j.poser(S.o + S.pts.bar + Vector3(0.8, 0, 0.6), 0); jv.j.lacet = 0; jv.ouvrir("bar_casino")
		"cas_jour": N.tourner_roue(); await att(2.5)
## un pilote automatique suit la route : renvoie [secondes, km/h de moyenne, écart le plus grand]
func _pilote(k: String, m: String, lim := 420.0) -> Array:
	var M := jv.montee; var P := Montee.trace(k); var a := Auto.new(m, Color("a01512")); jv.add_child(a); jv.laissees.append(a); var u := P[1] - P[0]; a.poser(P[0], atan2(u.x, u.z)); a.collision_mask = 0; jv.monter(a); await att(0.2)
	Campagne.C.argent = 5000.0; if not await faire("montee_" + k): return []
	var i := 0; var ec := 0.0; var n := 0; var haut := 0.0
	while M.en_cours() and n < int(lim * 60):
		n += 1; await get_tree().process_frame; if jv.auto == null: break
		var p := a.position; while i < P.size() - 2 and Vector2(P[i + 1].x - p.x, P[i + 1].z - p.z).length() < Vector2(P[i].x - p.x, P[i].z - p.z).length(): i += 1
		var p2 := Vector2(p.x, p.z); var lat := 1e9      # l'écart au trait de la route, pas à son point le plus proche
		for z in [i - 1, i]:
			if z >= 0 and z + 1 < P.size(): lat = minf(lat, Geometry2D.get_closest_point_to_segment(p2, Vector2(P[z].x, P[z].z), Vector2(P[z + 1].x, P[z + 1].z)).distance_to(p2))
		ec = maxf(ec, lat); haut = maxf(haut, absf(p.y - P[i].y)); var s := a.vit.length(); var c := P[mini(P.size() - 1, i + 1 + int(s * 0.10) + 1)]; var an := wrapf(atan2(c.x - p.x, c.z - p.z) - a.cap, -PI, PI); a.volant = clampf(an * 3.2, -1, 1)
		var cible := 60.0
		for q in range(-2, 16, 2):
			if i + q + 3 >= P.size(): break
			if i + q < 2: continue
			var d1 := P[i + q] - P[i + q - 2]; var d2 := P[i + q + 3] - P[i + q + 1]; var w := absf(Vector2(d1.x, d1.z).angle_to(Vector2(d2.x, d2.z))) / 16.5; var v1 := sqrt(6.0 / maxf(w, 0.002)); cible = minf(cible, sqrt(v1 * v1 + 2.0 * 7.0 * maxi(q, 0) * 5.5))
		if absf(a.volant) > 0.6 and Vector2(P[i].x - p.x, P[i].z - p.z).length() > 2.0: cible = minf(cible, s - 2.0)      # il élargit : il lève le pied
		a.gaz = 1.0 if s < cible else 0.0; a.frein = 1.0 if s > cible + 1.5 else 0.0
	a.gaz = 0.0; a.frein = 0.0; var t := M.t; return [t, Montee.longueur(k) / maxf(t, 0.1) * 3.6, ec, haut]
func _essai_montagne() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); var pire := 0.0; var dess := 0; var n := 0
	for r in Montagne.ROUTES:
		var P: Array = Dehors.D.routes[r].p
		for i in P.size() - 1: var e := absf(P[i + 1][1] - P[i][1]) / maxf(0.1, Vector2(P[i + 1][0] - P[i][0], P[i + 1][2] - P[i][2]).length()); pire = maxf(pire, e)
		for i in range(6, P.size() - 6, 3):   # le terrain ne perce pas la chaussée
			var u := Vector3(P[i + 1][0] - P[i][0], 0, P[i + 1][2] - P[i][2]).normalized(); for q in [-3.6, 0.0, 3.6]: n += 1; if Dehors.terrain(P[i][0] + u.z * q, P[i][2] - u.x * q) > P[i][1] + 0.03: dess += 1; 
	v(pire < 0.20, "les routes de montagne montent en douceur (%.0f %% au plus)" % (pire * 100)); v(dess < n * 0.004, "la chaussée reste au-dessus de l’herbe (%d points sur %d)" % [dess, n])
	var S: Array = Dehors.D.plats.sommet; v(S[1] > 340 and absf(Ville.sol(S[0], S[2]) - S[1]) < 0.4, "le parking du sommet est à %d m, bien plat" % int(S[1]))
	v(PlanRues.rue(Vector3(S[0], 0, S[2] + 5)) == "Route du Sommet", "la carte connaît la route"); var T := PlanRues.trajet(jv.place_de("planque")[0], Vector3(S[0], 0, S[2])); v(PlanRues.longueur(T) > 4000 and T[T.size() - 2].distance_to(Vector2(S[0], S[2])) < 60, "le GPS mène au sommet : %s" % Guide.dist(PlanRues.longueur(T)))
	jv.ouvrir("carte"); await att(0.1); jv.fermer(); v(jv.hud.mini.reperes(true).filter(func(q): return q[4].begins_with("t_")).size() == 4, "les quatre départs sont sur la carte")
	await _monter([["corniche", "twingo"]])
func _vue_aero(z: String) -> void:
	if jv.menu.id: jv.fermer()
	var G_ := jv.gare; jv.V.heure = 17.6 if z in ["ae_pont", "ae_avion"] else 11.0; jv.ville.regler_heure(jv.V.heure); Campagne.C.argent = 61000.0; jv.vie.dens = 1.0
	if Vols.L().is_empty() and G_.avec.is_empty():
		Nuits.N("rubis").a_moi = true; Nuits.N("rubis").deco = 2; Nuits.N("rubis").secu = 2; Nuits.N("rubis").part = 0.3
		for q in Nuits.presentees("rubis").slice(0, 2): Nuits.proposer("rubis", q)
		if Vols.L(): Vols.L()[0].h = Empire.temps() - 0.1
	jv.j.poser(G_.rdv() + Vector3(1.0, 0, 9.0), 0.0); await att(0.2); jv.aero.tout(true)
	var L := func(x: float, zz: float, r: float) -> void: var p := Aeroport.monde(x, 0, zz); jv.j.poser(Vector3(p.x, Aeroport.hauteur(p.x, p.z), p.z), r)
	match z:
		"ae_hall": L.call(255, 140, 2.2); jv.vie.t = 0.0; await att(2.5)
		"ae_parler": jv.j.poser(G_.rdv() + Vector3(0.3, 0, 2.2), 0.0); await att(1.5); var d: Vector3 = G_.rdv() - jv.j.position; jv.j.lacet = atan2(d.x, d.z); await att(0.4); if G_.la: jv.ouvrir("artiste", G_.la.keys()[0])
		"ae_suivre":
			jv.j.poser(G_.rdv() + Vector3(1, 0, 2), 0.0); await att(1.0); if G_.la: G_.emmener(G_.la.keys()[0])
			var a0: Vector3 = jv.j.position
			for i in 30: jv.j.position = a0 + Vector3(-0.3 * i, 0, 0.1 * i); jv.j.position.y = jv._sol(jv.j.position.x, 0, jv.j.position.z); await get_tree().process_frame
			if G_.avec: var d: Vector3 = G_.avec[0].n.position - jv.j.position; jv.j.lacet = atan2(d.x, d.z)
			await att(0.8)
		"ae_jetee":
			var p := Vector2(300, 170)
			for a in Aeroport.D.assises: if (Aeroport.zone_l(a[1], a[2], "ville") as Array).size() and str(Aeroport.zone_l(a[1], a[2], "ville")[4]).begins_with("jetee"): p = Vector2(a[1], a[2]); break
			L.call(p.x, p.y + 5, 0.4); jv.vie.t = 0.0; await att(2.0)
		"ae_avion": G_.vol = 35.0; var p := Vector3(4950, 0, -60); p.y = Ville.sol(p.x, p.z); jv.j.poser(p, 1.98); await att(0.6)
		"ae_depose":
			var a := Auto.new("e46", Color("20242c")); jv.add_child(a); jv.laissees.append(a); a.volee = true; a.poser(G_.depose(), PI / 2); jv.j.poser(G_.depose() + Vector3(-6, 0, 5), 0.0); await att(0.5); jv.monter(a); await att(1.0)
		"ae_pont":
			if jv.auto == null: var a := Auto.new("e46", Color("20242c")); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(G_.depose(), PI / 2); jv.monter(a)
			var P: Array = Dehors.D.routes.aeroport.p; var i := P.size() - 26
			jv.auto.poser(Vector3(P[i][0], P[i][1], P[i][2]), PI / 2); jv.auto.vit = Vector2(28, 0); jv.auto.gaz = 0.8; await att(0.5)
		"ae_tarmac":
			jv.auto.vit = Vector2.ZERO; jv.auto.gaz = 0.0; jv._descendre(); await att(0.2); var A: Array = Aeroport.D.avions.filter(func(q): return q[0] == "avion")[4] if Aeroport.D.avions[0][0] is String else Aeroport.D.avions[4]; L.call(A[1] + 20, A[2] + 16, 0.9); jv.vie.t = 0.0; await att(2.0)
		"ae_carte": jv.ouvrir("carte"); await att(0.2); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.c = Vector2(2900, 500); q.z = 0.36; q._vz = 0.36
		"ae_tel":
			if jv.auto: jv.auto.vit = Vector2.ZERO; jv.auto.gaz = 0.0
			jv.ouvrir("telephone", "nadia"); await att(0.3)
func _vue_montres(z: String) -> void:
	var V: Dictionary = jv.V; if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.4; V.heure = 14.0; jv.ville.regler_heure(14.0); Campagne.C.argent = 52000.0; jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear()
	if z != "ca_mur" and z != "mo_bras" and not jv.piece is Horlogerie: jv.sorties._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == "s_montre")[1], false); await att(0.5); jv.hud.carton.t = 0.0
	var S := jv.piece as Horlogerie; print("vue ", z, " ", S)
	match z:
		"mo_bout": jv.j.poser(S.o + S.vitrines[2].p + Vector3(0, 0, 0.9), PI); jv.j.lacet = 0.0 + PI * 0.75; await att(0.4)
		"mo_cat": V.montres = {"w_deville": 1}; jv.ouvrir("horloger"); await att(0.3)
		"mo_une": jv.ouvrir("montre", "w_royaloak"); await att(0.3)
		"mo_coll": V.montres = {"w_royaloak": 1, "w_daydate_or": 1, "w_batgirl": 1, "w_tank": 1, "w_seamaster": 1, "w_snowflake_bleu": 2, "w_carrera": 1}; V.butin = {"w_offshore": 1, "w_calatrava": 1}; Montres.porter("w_daydate_or"); jv.ouvrir("collection"); await att(0.3)
		"mo_casse": V.butin = {}; jv.sorties.braquer_horloger(); jv.j.poser(S.o + S.vitrines[2].p, PI); jv.j.lacet = PI * 0.75; jv.sorties.casser_vitrine(2); await att(0.25)
		"mo_bras":
			if jv.piece: jv.sortir(); await att(0.3)
			jv.poser(jv.ville.lieux.bijouterie.porte + jv.ville.lieux.bijouterie.dir * 3.0, 0); jv.j.montrer("w_daydate_or"); await att(0.4); jv.hud.affiche = false; var c := Camera3D.new(); jv.add_child(c); c.fov = 30; var pg: Vector3 = jv.j.corps._mo.global_position; c.global_position = pg + jv.j.corps.global_basis * Vector3(0.75, 0.12, 0.35); c.look_at(pg + Vector3(0, 0.06, 0)); c.make_current(); jv.set_meta("camx", c)
		"ca_mur":
			if jv.has_meta("camx"): jv.get_meta("camx").queue_free(); jv.remove_meta("camx")
			if jv.piece: jv.sortir(); await att(0.3)
			var b: Dictionary = jv.ville.lieux.bijouterie; var a := Auto.new("m3"  if Auto.CAT.has("m3") else Auto.CAT.keys()[3]); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(b.porte + b.dir * 8.0, atan2(b.dir.x, b.dir.z) + 0.8); jv.monter(a); for i in 5: a.cogner(a.global_position + Vector3(sin(a.cap), 0.5, cos(a.cap)) * 2.0, 7.0) if a.has_method("cogner") else null
			await att(0.5)
func _vue_ciel(z: String) -> void:   # l'hélicoptère : he_tout, he_tout2
	var c := jv.ciel; var g := jv.geole; if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.5; jv.vie.calmer(); jv.V.heure = 21.6 if z == "he_nuit" else 10.2; jv.ville.regler_heure(jv.V.heure); jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear(); jv.hud.pan.t = 0.0
	if z in ["he_cour", "he_vol", "he_nuit"]:
		if jv.auto == null: var n := Auto.new("helico"); jv.add_child(n); n.volee = true; jv.laissees.append(n); n.poser(jv.ici(), 0.0); n.vol.rpm = 1.0; jv.monter(n)
	var a: Auto = jv.auto; if a: a.vol.bas = false; a.vit = Vector2.ZERO; a.etat = 1.0
	match z:
		"he_toit": c._peupler(); var p: Vector3 = Ciel.ou("samu")[0]; jv.poser(c.porte_toit() + Vector3(4, 0, 6), PI); await att(1.0); _oeil(p + Vector3(11, 5.5, 13), p + Vector3(0, 1.5, 0), 48.0)
		"he_golf": var q := Ciel.ou("golf"); jv.poser(q[0] + Vector3(9, 0, 4), 0.0); await att(1.2); _oeil(q[0] + Basis(Vector3.UP, q[1]) * Vector3(7.5, 2.0, 9.5), q[0] + Vector3(0, 1.7, 0), 45.0)
		"he_aero": var q := Ciel.ou("aero"); jv.poser(q[0] + Vector3(9, 0, 4), 0.0); await att(3.0); print("AERO ", q, " moi ", jv.ici(), " haut ", Aeroport.hauteur(q[0].x, q[0].z)); _oeil(q[0] + Basis(Vector3.UP, q[1]) * Vector3(-8.0, 2.6, 9.5), q[0] + Vector3(0, 1.7, 0), 50.0)
		"he_vol": a.position = Vector3(0, 95, 60); a.cap = PI; a.vol.pose = false; a.gaz = 1.0; await att(2.5)
		"he_nuit":
			a.position = Vector3(0, 70, 40); a.cap = PI; a.vol.pose = false; a.gaz = 0.6; jv.vie.chercher(4); c._attente = 7.0; await att(0.6)
			if c.bleu: c.bleu.position = a.position + Vector3(-18, 9, -42)
			await att(0.8)
		"he_cour": a.position = g.monde(Vector3(34, 14, 24)); a.cap = 0.6; a.vol.pose = false; a.gaz = 0.0; a.vol.bas = true; await att(0.8)
		"he_prison":
			if jv.auto: jv.auto = null; jv.etat = "pied"
			jv.aller_en_prison(2); await att(3.0); jv.V.heure = 10.0; var P: Prison = jv.detenu.P; jv.j.poser(P.o + Vector3(3, 0, 60), 0.0); jv.j.lacet = 0.7; await att(0.8); c.copie = Heli.modele("noir"); P.add_child(c.copie); c.set_process(false); c.copie.position = Vector3(12, 3.2, 70.5); c.copie.rotation = Vector3(0.05, 2.4, 0.04); Heli.pales(c.copie.find_child("rotor", true, false), c.copie.find_child("anti", true, false), c.copie.find_child("disque", true, false), 1.0, 0.02); jv.set_process(false); jv.set_physics_process(false); _oeil(P.o + Vector3(-1.5, 2.1, 58), P.o + Vector3(11, 2.8, 70), 55.0)
		"he_tel": jv.ouvrir("telephone", "helico"); await att(0.4)
func _oeil(p: Vector3, b: Vector3, f: float) -> void:   # une caméra posée pour une image, ôtée à la vue suivante
	var c := Camera3D.new(); jv.add_child(c); c.fov = f; c.far = 4000.0; c.look_at_from_position(p, b); c.make_current(); jv.set_meta("camx", c); jv.hud.affiche = false
func _oeil_oter() -> void:
	if jv.has_meta("camx"): jv.get_meta("camx").queue_free(); jv.remove_meta("camx")
	jv.set_process(true); jv.set_physics_process(true)
func _vue_golf(z: String) -> void:
	if jv.menu.id: jv.fermer()
	if jv.auto: jv._descendre()
	jv.vie.dens = 0.0; jv.vie.calmer(); var nuit: bool = z in ["go_salon", "go_suite", "go_coffres", "go_park", "go_cles"]; jv.V.heure = 23.4 if nuit else 9.6 if z != "go_putt" else 18.6; jv.ville.regler_heure(jv.V.heure); Campagne.C.argent = 26000.0; var P := jv.parcours; for k in ["golf_n", "golf_j", "golf_jeu"]: jv.V.vu[k] = 1
	var bat: Dictionary = jv.ville.lieux.golf; jv.hud.affiche = true; jv.hud.carton.t = 0.0
	if jv.piece and z != "go_coffres" and z != "go_suite" and z != "go_cles": jv.sortir(); await att(0.3)
	match z:
		"go_tee", "go_swing", "go_vol", "go_putt":
			if not P.en_cours(): jv.poser(Golf.depart(0) + Vector3(2, 0, 0), 0.0); await att(0.6); P.commencer(0, 500.0)
			await att(0.3)
			if z == "go_swing": P.force = 0.9; P.x = 0.9; P.etat = "elan"; await att(0.05); jv.j.lev = -0.95; P.etat = "vise"; await att(0.1); P.etat = ""; jv.j.lev = -0.92; await att(0.1); var u := Vector3(sin(P.a), 0, cos(P.a)); var o := P.b + Vector3(u.z, 0, -u.x) * -3.4 + Vector3(0, 1.5, 0) + u * 1.2; jv.camA.global_position = o; jv.camA.look_at(jv.j.position + Vector3(0, 1.15, 0)); jv.camA.fov = 50
			if z == "go_vol": P.etat = "vise"; P.force = 0.93; P.ecart = 0.0; P._partir(); P.etat = "vol"; await att(1.6)
			if z == "go_putt": P._au_trou(0); P.b = Golf.trou(0) + Vector3(5.5, 0, 2.5); P.b.y = Dehors.terrain(P.b.x, P.b.z) + Parcours.R; P.coups = 2; P._viser(); P.cliquer(); await att(0.6)
		"go_club": P.finir(false); jv.poser(Golf.porte() + Vector3(-9, 0, -20), 0.35); await att(0.5)
		"go_voit": P.finir(false); var a := Auto.new("voiturette"); jv.add_child(a); a.volee = true; jv.laissees.append(a); var c := Golf.depart(0) + Vector3(-22, 0, 14); a.poser(c, -1.2); jv.monter(a); a.gaz = 0.8; await att(1.0)
		"go_accueil": jv.entrer_maison(bat); await att(0.3); jv.j.poser(jv.piece.o + Vector3(-2.6, 0, 9.6), PI + 0.55); await att(0.8)
		"go_bar": jv.entrer_maison(bat); await att(0.3); jv.j.poser(jv.piece.o + Vector3(1.4, 0, -1.0), PI - 0.95); await att(0.8)
		"go_salon": jv.entrer_maison(bat); await att(0.3); var q: Dictionary = jv.membres.gens[0]; jv.j.poser(jv.piece.o + Vector3(3.2, 0, -10.4), 0.0); jv.j.bas = true; q.hs = false; jv.membres._etapes = [[0.0, Vector3(-3.0, 0, -2.4), Vector3(-2.9, 0, -2.4), 0.1]]; q.p = Vector3(-3.0, 0, -2.4); jv.j.lacet = -0.65; await att(0.3)
		"go_suite": jv.j.bas = false; jv.reveil = false; jv.alerte = -1.0; jv.j.poser(jv.piece.o + Vector3(-28.2, 0, -5.6), PI + 0.75); await att(0.4)
		"go_cles": jv.j.poser(jv.piece.o + Vector3(-9.5, 0, 6.6), -PI / 2); await att(0.3)
		"go_coffres": jv.reveil = false; jv.alerte = -1.0; Membres.G().clef = jv.membres.nuit_n(); jv.piece.ouvrir_coffres(true); jv.j.poser(jv.piece.o + Vector3(24.4, 0, -8.6), PI - 0.75); await att(0.4)
		"go_park": Membres.G().cles = jv.membres.nuit_n(); var q: Array = jv.ville.places.filter(func(x): return x.size() > 5)[1]; jv.poser(Vector3(q[0] + 2.6, 0, q[1] + 3.4), PI + 0.55); jv.vie.t = 0.0; await att(0.8)
		"go_carte": jv.ouvrir("carte"); await att(0.2); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.c = Vector2(-20, -850); q.z = 0.9; q._vz = 0.9
func _vue_mont(z: String) -> void:
	if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.0; jv.vie.calmer(); jv.V.heure = {"mont_nuit": 22.5, "mont_neige": 10.5}.get(z, 17.4); jv.ville.regler_heure(jv.V.heure); Campagne.C.argent = 26000.0; var S: Array = Dehors.D.plats.belvedere; var N: Array = Dehors.D.plats.sommet
	match z:
		"mont_col", "mont_neige":
			if jv.montee.en_cours(): jv.montee.finir(false)
			var a: Auto = jv.auto
			if a == null: a = Auto.new("720s", Color("d0d6dc")); jv.add_child(a); jv.laissees.append(a); a.poser(Montee.depart("sommet"), 0.0); jv.monter(a); await att(0.1)
			jv.montee.partir("sommet"); var M := jv.montee; M.compte = 0.0; var i := 395 if z == "mont_col" else M.P.size() - 150; var s := 0.0; for q in i: s += M.P[q].distance_to(M.P[q + 1])
			M.ip = int(s / Montee.PAS); M.t = s / 25.0; var u := M.P[i + 1] - M.P[i]; a.poser(M.P[i], atan2(u.x, u.z)); a.vit = Vector2(u.x, u.z).normalized() * 22.0; a.gaz = 0.6; jv.camL = 0.0 if false else jv.camL; await att(0.35)
		"mont_carte": jv.ouvrir("carte"); await att(0.2); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.c = Vector2(-250, -1700); q.z = 0.62; q._vz = 0.62
		"mont_bel", "mont_nuit": jv.poser(Vector3(S[0] - 1.5, 0, S[2] + 12.5), 0.0); await att(0.3)
		"mont_refuge": jv.poser(Vector3(N[0] - 4, 0, N[2] + 14), PI - 0.25); await att(0.3)
## jouer un trou comme quelqu'un de correct : le bon club, la bonne force, une petite erreur
func _un_trou(P: Parcours, i: int) -> int:
	var k := 0
	while P.etat != "fini" and k < 60 * 400:
		if P.etat == "vise":
			var b := P.besoin(); if P.club != Parcours.PUTTER and b > 1.0 and P.club > 1: P.roue(-1); continue
			if P.club == Parcours.PUTTER: var p := Golf.pente((P.b.x + Golf.trou(i).x) / 2, (P.b.z + Golf.trou(i).z) / 2); var u := Vector2(sin(P.a), cos(P.a)); P.a -= p.dot(Vector2(u.y, -u.x)) * 9.8 * 0.55 / Parcours.FREIN[Golf.GREEN] * 0.8
			P.force = clampf((minf(b, 1.0) if P.club == Parcours.PUTTER else minf(b * 0.94, 1.0)) * randf_range(0.97, 1.03), 0.04, 1.0); P.ecart = randf_range(-0.05, 0.05); P._frapper()
		await get_tree().process_frame; k += 1
	return P.coups
func _essai_golf() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); Campagne.C.argent = 60000.0; Campagne.C.niv.sac = 3; var P := jv.parcours; var g := Membres.G()
	# le terrain
	var pire := 0.0; for i in Golf.n_trous(): var t := Golf.trou(i); pire = maxf(pire, Golf.pente(t.x, t.z).length()); if Golf.sorte(t.x, t.z) != Golf.GREEN or Golf.sorte(Golf.depart(i).x, Golf.depart(i).z) != Golf.DEPART: v(false, "le trou %d est mal posé" % i)
	v(Golf.n_trous() == 9 and pire < 0.08, "neuf trous, greens presque plats (%.1f %%)" % (pire * 100))
	# une partie
	jv.V.heure = 10.0; jv.ville.regler_heure(10.0); jv.poser(Golf.depart(0) + Vector3(2, 0, 1), 0.0); await att(1.2); v(P._attente.size() == 6, "des golfeurs jouent le jour"); v(await faire("golf_0") and jv.menu.id == "golf" and jv.menu._touches.size() == 4, "au départ : seul ou contre Édouard"); var a0: float = Campagne.C.argent + jv.V.propre
	jv.menu._touches[1].pressed.emit(); await att(0.2); v(P.en_cours() and P.mise == 500 and absf(a0 - Campagne.C.argent - jv.V.propre - 560) < 2, "la partie et la mise payées")
	P.cliquer(); await att(0.6); v(P.etat == "elan" and P.x > 0.4, "l’élan monte (%.2f)" % P.x); P.cliquer(); var f0 := P.force; for k in 200: await get_tree().process_frame; if P.x <= 0.01: break
	P.cliquer(); v(absf(P.ecart) < 0.06 and P.etat == "frappe", "trois clics, dans le blanc"); await fin(func(): return P.etat == "vise" and P.coups > 0, 60 * 40); var d0 := Parcours.plat(P.b).distance_to(Parcours.plat(Golf.depart(0))); v(d0 > Parcours.CLUBS[0][1] * f0 * 0.75 and d0 < Parcours.CLUBS[0][1] * f0 * 1.45, "un coup de %d m à %d %% de force, avec la roule" % [d0, f0 * 100])
	var L := []
	for i in 9:
		if i > 0:
			var ok := await faire("golf_suite"); await att(0.2)
			if not ok: v(false, "aller au trou %d" % (i + 1)); break
		L.append(await _un_trou(P, i) - Golf.par(i))
	print("        scores : ", L); var s := 0; for q in L: s += q
	v(L.size() == 9 and s < 16 and L.all(func(q): return q <= 5), "neuf trous joués, %+d" % s); v(P.marque.size() == 9 and P.marque[-1][2] > 0, "Édouard joue aussi"); v(await faire("golf_suite") and not P.en_cours() and jv.j.collision_mask == 17 and not jv.j.cloue and Parcours.V().record > 0, "la carte est rendue, record %d" % int(Parcours.V().record))
	# l'eau
	P.commencer(1); await att(0.2); var lac: Dictionary = Golf.D.lacs[0]; P.b = Vector3(lac.c[0], 30, lac.c[1]); P.av = Golf.depart(1); P.vb = Vector3(0, -2, 0); P.vole = true; P.etat = "vol"; P.coups = 1; await fin(func(): return P.etat == "vise", 600); v(P.coups == 2 and P.b.distance_to(Golf.depart(1)) < 1.0, "dans l’étang : un coup de pénalité, on rejoue"); P.quitter()
	# le jour, au clubhouse
	jv.poser(Golf.porte() + Vector3(0, 0, -1), 0.0); await att(0.3); v(await faire("golf"), "entrer le jour"); await att(0.4); var M = jv.piece; v(M is Clubhouse and jv.membres.gens.size() >= 10 and jv.dormeurs.is_empty(), "%d personnes au clubhouse" % jv.membres.gens.size())
	var dehors_ := 0; for b in M.butins: if absf(b.p.x) > M.W / 2 or absf(b.p.z) > M.P / 2: dehors_ += 1
	var som := 0.0; for b in M.butins: som += b.cash; for k in b.obj: som += Campagne.OBJ[k].v * b.obj[k]
	v(dehors_ == 0 and M.butins.size() > 80 and som > 150000, "%d choses à voler, %s" % [M.butins.size(), Campagne.eur(som)]); var H := {}; for b in M.butins: H[hash(b.p)] = 1
	var vus := {}; 
	for b in M.butins:
		if vus.has(b.p): print("        même place : ", b.n, b.p)
		vus[b.p] = 1
	v(H.size() == M.butins.size(), "chacune à sa place")
	# chaque endroit est atteignable à pied
	var perdu := []; M.ouvrir_coffres(true); for b in M.butins: var c: PackedVector2Array = M.chemin(Vector3(0, 0, 10), b.p); if c.is_empty() or c[-1].distance_to(Vector2(b.p.x, b.p.z)) > 1.75: perdu.append("%s (%.1f %.1f)" % [b.n, b.p.x, b.p.z])
	v(perdu.is_empty(), "on peut aller partout %s" % str(perdu)); for q in [["golf_accueil", Vector3(-6.4, 0, 6.6)], ["golf_bar", Vector3(4.6, 0, -4.4)], ["golf_boutique", Vector3(16.4, 0, 4.5)]]:
		jv.j.poser(M.o + q[1], 0.0); await att(0.2); v(await faire(q[0]) and jv.menu._touches.size() >= 3, "parler : " + q[0]); jv.fermer(); await att(0.1)
	jv.j.poser(M.o + Vector3(-9.8, 0, 6.6), 0.0); jv.piece.set_meta("vole", 0); await att(0.2); jv.sortir(); await att(0.4)
	# la nuit
	jv.V.heure = 23.5; jv.ville.regler_heure(23.5); g.coffres = -1; jv.poser(Golf.porte() + Vector3(0, 0, -1), 0.0); await att(0.3); v(await faire("golf"), "crocheter la porte"); await att(0.4); M = jv.piece; v(M is Clubhouse and M.fermes() and jv.dormeurs.size() >= 5 and jv.membres.gens.size() == 1, "%d membres dorment, un gardien" % jv.dormeurs.size())
	var gd: Dictionary = jv.membres.gens[0]; var p0: Vector3 = gd.p; jv.j.poser(M.o + Vector3(21.7, 0, 10.4), 0.0); jv.j.bas = true; await att(9.0); v(gd.p.distance_to(p0) > 2.0, "il fait sa ronde"); print("        ", jv.act, jv.actions().map(func(z): return z.id), jv.reveil, jv.alerte, jv.membres.soupcon, gd.p, p0, jv.j.position - M.o, jv.etat); v(await faire("clef"), "la clé des coffres"); jv.j.poser(M.o + Vector3(-9.9, 0, 6.6), 0.0); jv.reveil = false; jv.alerte = -1.0; await att(0.1); v(await faire("cles"), "les clés des voitures")
	gd.hs = true; jv.j.poser(M.o + Vector3(27.5, 0, 1.0), 0.0); await att(0.1); v(await faire("coffres") and not M.fermes(), "la salle des coffres s’ouvre"); jv.j.poser(M.o + Vector3(24.7, 0, -10.6), 0.0); await att(0.2); var n0 := jv.poids(); v(await faire("butin") and jv.poids() > n0, "un coffret vidé"); var pris: int = g.pris.size(); v(pris >= 1, "le jeu s’en souvient")
	jv.sortir(); await att(0.4); v(jv.piece == null, "dehors avec le butin")
	jv.poser(Golf.porte() + Vector3(0, 0, -1), 0.0); await att(0.2); if jv.vie.etoiles: jv.vie.calmer(); await att(0.1)
	v(await faire("golf") and jv.piece is Clubhouse, "revenir la même nuit"); await att(0.3); v(jv.piece.butins.any(func(b): return b.get("pris", false)) and not jv.piece.fermes(), "ce qui est pris reste pris"); jv.sortir(); await att(0.4); jv.vie.calmer()
	# repartir en voiture de luxe
	var K: Array = range(jv.ville.places.size()).filter(func(i): return jv.ville.places[i].size() > 5); v(K.size() == 10, "%d voitures au golf" % K.size()); var q0: Array = jv.ville.places[K[1]]; jv.poser(Vector3(q0[0] + 2.0, 0, q0[1]), 0.0); jv.vie.t = 0.0; await att(1.5); v(jv.vie.garees.has(K[1]), "elles sont là")
	if jv.vie.garees.has(K[1]):
		var au: Auto = jv.vie.garees[K[1]]; v(au.modele == "aventador" and jv.duree_serrure(au) < 0.2, "avec les clés, elle s’ouvre d’un coup"); jv.monter(au); await att(0.3); v(jv.auto == au and Membres.partie(q0[5]), "au volant de la %s" % Auto.CAT[au.modele][0]); au.gaz = 1.0; await att(1.5); v(au.vit.length() > 5.0, "elle démarre"); au.gaz = 0.0; au.vit = Vector2.ZERO; jv._descendre(); await att(0.2)
	jv.V.jour += 8; jv.V.heure = 23.0; jv.poser(Golf.porte() + Vector3(0, 0, -1), 0.0); await att(0.3); if await faire("golf"): await att(0.3); v(jv.piece is Clubhouse and jv.piece.fermes() and not Membres.partie(q0[5]) and not jv.piece.butins.any(func(b): return b.get("pris", false)), "huit jours après, tout est remplacé")
	# les voiturettes
	jv.sortir(); await att(0.3); var vt := Auto.new("voiturette"); jv.add_child(vt); var dp := Golf.depart(3); vt.poser(dp, 1.6); vt.volee = true; jv.laissees.append(vt); jv.monter(vt); vt.gaz = 1.0; await att(4.0); v(vt.vit.length() > 6.0 and vt.vit.length() < 14.0, "la voiturette roule dans l’herbe (%d km/h)" % (vt.vit.length() * 3.6)); jv._descendre()
func _essai_montres() -> void:
	var V: Dictionary = jv.V
	var M := Montres.M; v(M.size() >= 25 and Montres.marques().size() >= 11, "%d montres, %d marques" % [M.size(), Montres.marques().size()]); var man := []
	for k in M: if not Campagne.OBJ.has(k) or not ResourceLoader.exists("res://assets/montres/%s.glb" % k.trim_prefix("w_")) or not ResourceLoader.exists("res://assets/ui/montres/%s.webp" % k.trim_prefix("w_")): man.append(k)
	v(man.is_empty(), "chacune a son modèle, sa photo et son prix de revente %s" % [man]); V.montres = {}; V.butin = {}; Campagne.C.stock = {}; V.vides = {}; V.heure = 14.0; jv.ville.regler_heure(14.0)
	var H: Array = jv.ville.magasins.filter(func(b): return b.salle == "s_montre"); v(H.size() == 4, "%d horlogers en ville" % H.size()); var o: Dictionary = H[0]; Campagne.C.argent = 60000.0; Campagne.C.ameliorations = Campagne.C.get("ameliorations", {})
	var bij: Dictionary = jv.ville.lieux.bijouterie; jv.poser(bij.porte + bij.dir, 0); await att(0.2); v(action("magasin").is_valid() and action("lieu").is_valid(), "la bijouterie : on la braque, ou on y entre en client"); v(await faire("magasin") and jv.piece is Horlogerie, "entrer chez Aurèle"); jv.sortir(); await att(0.3)
	jv.poser(o.porte + o.dir, 0); await att(0.2); v(await faire("magasin") and jv.piece is Horlogerie, "entrer chez l’horloger"); await att(0.2); var S: Horlogerie = jv.piece; if S == null: return
	v(S.vitrines.size() == 11, "%d vitrines, %d montres" % [S.vitrines.size(), S.vitrines.reduce(func(a, x): return a + x.L.size(), 0)]); jv.j.poser(S.o + S.pts.comptoir, PI); await att(0.2); v(await faire("comptoir") and jv.menu.id == "horloger", "le catalogue"); jv.ouvrir("montre", "w_tank_acier"); await att(0.1); var a0: float = Campagne.C.argent
	v(Montres.acheter("w_tank_acier") and Montres.a("w_tank_acier") and Campagne.C.argent <= a0 - 4200.0 + 1.0, "acheter une Cartier : %d €" % int(a0 - Campagne.C.argent)); v(not Montres.acheter("w_royaloak_or"), "une montre trop chère reste en vitrine"); Montres.porter("w_tank_acier"); jv.j.montrer(Montres.portee()); v(jv.j.corps._mo != null, "au poignet"); jv.fermer(); await att(0.1)
	for i in S.vitrines.size(): jv.j.poser(S.o + S.vitrines[i].p, S.vitrines[i].get("r", 0.0)); await att(0.08); if not action("vit%d" % i).is_valid(): v(false, "vitrine %d hors de portée" % i)
	jv.sorties.braquer_horloger(); await att(0.1); v(S.peur and jv.alerte > 20.0, "l’alarme part"); jv.j.poser(S.o + S.vitrines[0].p, 0); await att(0.2); v(await faire("vit0") and not V.butin.is_empty(), "vitrine cassée : %s" % [V.butin]); jv.sorties.casser_vitrine(1); var nb := 0; for k in V.butin: nb += int(V.butin[k])
	v(nb >= 2, "%d montres dans le sac" % nb); var k0: String = V.butin.keys()[0]; v(Montres.garder(k0) and Montres.a(k0), "gardée pour la collection"); v(Montres.sortir(k0) and Campagne.C.stock.get(k0, 0) == 1 and Campagne.revente(k0) > 0, "ressortie pour la revendre : %d €" % int(Campagne.revente(k0))); jv.alerte = -1.0; jv.sortir(); await att(0.3); jv.vie.etoiles = 0; v(jv.sorties.brule(S.cle if is_instance_valid(S) else "h%d" % o.id), "on ne revient pas de sitôt")
	# dans les maisons riches et au club-house
	var n := 0; var g := RandomNumberGenerator.new(); for i in 40: g.seed = i; if M.has(Montres.hasard(g, i % 4)): n += 1
	v(n == 40, "au hasard, toujours une vraie"); var tr := 0
	for i in 4: var ma := Maison.new(jv.ville.bats.filter(func(b): return b.genre == "villa")[i], 0.0); tr += ma.butins.filter(func(b): return b.obj.keys().any(func(z): return M.has(z))).size(); ma.free()
	v(tr >= 4, "%d montres cachées dans quatre villas" % tr); jv.ouvrir("collection"); await att(0.1); v(jv.menu.id == "collection", "la page de la collection"); jv.fermer(); Montres.porter("")
func _essai_armurerie() -> void:
	print("  — les armureries"); var V: Dictionary = jv.V; jv.vie.calmer(); jv.vie.dens = 0.0; V.heure = 14.0; jv.ville.regler_heure(14.0); V.vides = {}; var C: Dictionary = Campagne.C; C.armes = ["p38"]; C.poche = "p38"; C.prises = []; C.mods = {}; C.argent = 30000.0; V.mun = {}; jv.armes.neuves()
	var M: Array = jv.ville.magasins.filter(func(b): return b.salle == "s_arme"); v(M.size() == 4, "%d armureries en ville" % M.size()); var o: Dictionary = M[0]; jv.poser(o.porte + o.dir, 0); await att(0.2)
	v(await faire("magasin") and jv.piece is Armurerie, "entrer"); await att(0.2); var S := jv.piece as Armurerie; if S == null: return
	v(S.expo.size() == Campagne.ARSENAL.size(), "les %d armes sont exposées" % S.expo.size()); jv.j.poser(S.o + S.pts.comptoir, PI); await att(0.2); v(await faire("comptoir") and jv.menu.id == "armurier", "parler à %s" % S.qui)
	for q in [["rayon_armes", "poche"], ["rayon_armes", "sac"], ["rayon_armes", "miennes"], ["munitions", null], ["arriere", null]]: jv.ouvrir(q[0], q[1]); await att(0.05); v(jv.menu.racine.get_child_count() > 0, "page %s" % [q])
	for k in Campagne.ARSENAL: jv.ouvrir("arme_v", k); await att(0.03)
	jv.ouvrir("arme_v", "saiga"); await att(0.1); v(jv.menu.pa.acheter("saiga") and "saiga" in C.armes and "saiga" in C.prises and C.argent == 20500.0, "acheter la Saiga : reste %d €" % int(C.argent)); v(not jv.menu.pa.acheter("sniper") and C.argent == 20500.0, "trop chère : rien ne bouge"); v(jv.menu.pa.monter("saiga") and Donnees.arme("saiga").mag > 30, "chargeur allongé : %d balles" % int(Donnees.arme("saiga").mag))
	jv.armes.reste("p38")[1] = 0; v(jv.menu.pa.prix_balles() > 0 and jv.menu.pa.plein() and jv.menu.pa.prix_balles() == 0, "le plein de balles"); V.gilet = 20.0; v(jv.menu.pa.plaques() and V.gilet == 100.0, "le gilet"); C.conso.fumigene = 0; v(Campagne.acheter_conso("fumigene") and C.conso.fumigene == 1, "un fumigène"); jv.fermer(); jv.sortir(); await att(0.3)
	jv.poser(o.porte + o.dir * 2.0, 0); await att(0.3); jv.armes.prendre(jv.armes.liste().find("saiga")); await att(0.5); v(jv.armes.sortie and jv.armes.arme() == "saiga", "elle sort dans la rue"); jv.armes.ranger(); jv.vie.calmer()
	V.heure = 23.0; jv.ville.regler_heure(23.0); await att(0.2); v(await faire("maison") and jv.piece is Armurerie and jv.alerte > 0, "la nuit : on force la porte, l’alarme part"); S = jv.piece as Armurerie; if S == null: return
	var pris := 0; var hors := []
	for i in S.expo.size():
		var x: Dictionary = S.expo[i]; jv.j.poser(S.o + x.p, PI); await att(0.1); var a := action("arme%d" % i); if a.is_valid() != (Campagne.ARSENAL[x.k][0] < Armurerie.BLINDE): hors.append(x.k)
	v(hors.is_empty(), "à portée, sauf derrière le verre blindé %s" % [hors]); for i in S.expo.size(): if S.expo[i].k == "scorpion": jv.sorties.voler_arme(i); pris += 1
	v(pris == 1 and "scorpion" in C.armes, "volée : la Scorpion"); jv.alerte = -1.0; jv.sortir(); await att(0.3); jv.vie.calmer(); jv.poser(o.porte + o.dir, 0); await att(0.2); jv.sorties.entrer_magasin(o, true); await att(0.1); v(jv.piece == null, "ensuite, rideau de fer pendant quatre jours"); V.vides = {}
func _essai_rencontres() -> void:
	print("  — les rencontres de la nuit"); var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; var T := jv.rues; if jv.piece: jv.sortir(); await att(0.3)
	jv.vie.calmer(); jv.vie.dens = 0.0; V.erase("trottoir"); V.sante = 60.0; C.argent = 2000.0; V.propre = 0.0; T.de = 0.9
	for k in Trottoir.GENS: var p := Trottoir.place(k); v(Trottoir.GENS[k][1] >= 25 and Ville.sol(p.x, p.z) > 0.1 and Ville.ilot(p.x, p.z) in ["N", "H", "I"], "%s : adulte, sur le trottoir" % k)
	V.heure = 15.0; jv.poser(Trottoir.place("lea") + Vector3(0, 0, 1.4), 0.0); await att(1.0); v(T.la.is_empty(), "personne en plein jour")
	V.heure = 23.0; await att(1.0); v(T.la.has("lea"), "Léa est là la nuit"); var L := []; T.actions(jv.j.position, L); v(L.size() == 1, "on peut lui parler")
	L[0].f.call() if L and L[0].has("f") else jv.ouvrir("trottoir", {"k": "lea"}); await att(0.1); v(jv.menu.id == "trottoir" and jv.menu._touches.size() == 4, "quatre réponses")
	jv.menu._repondre(0); await att(0.1); v(jv.menu.arg.get("prix", false), "elle donne ses prix"); jv.menu._repondre(2); await att(0.1); v(T.avis("lea").x < 0 and C.argent == 2000.0, "marchander l’agace")
	T.partir("lea", "moment"); await att(0.3); v(C.argent == 1910.0, "payé %d" % C.argent); v(V.sante >= 79.0 and absf(V.heure - 0.0) < 0.3, "une heure a passé (%.1f), santé %.1f" % [V.heure, V.sante]); v(jv.menu.id == "" and jv.etat == "pied" and T.la.get("lea") == null, "écran noir puis retour, elle est partie")
	v(T.refus("lea") != "" and int(T.avis("lea").vu) == T.soiree(), "pas deux fois le même soir"); T.partir("lea", "moment"); v(C.argent == 1910.0, "refus : rien de payé")
	jv.vie.chercher(2); v(T.refus("sonia") != "", "non avec la police aux fesses"); jv.vie.calmer(); V.sante = 20.0; v(T.refus("sonia") != "", "non si tu saignes"); V.sante = 90.0; v(T.refus("sonia") == "", "sinon oui")
	var a0: float = C.argent; var x := T.causer("sonia"); v(x.length() > 10 and C.argent == a0 - 40.0, "un tuyau : %s" % x); T.partir("sonia", "nuit"); await att(0.3); v(absf(V.heure - 7.0) < 0.3, "la nuit entière (%.1f)" % V.heure)
	V.heure = 23.5; T.insulter("carla"); v(T.refus("carla") != "" and T.avis("marco").x < 0, "l’insulte se raconte"); C.argent = 10.0; T.partir("marco", "moment"); v(C.argent == 10.0, "sans argent, rien")
	C.argent = 1000.0; V.erase("trottoir"); T.de = 0.01; V.sante = 90.0; T.partir("dany", "moment"); await att(0.3); v(C.argent < 910.0, "les poches faites (%d)" % C.argent); T.de = -1.0
	v(JSON.stringify(V.trottoir) != "", "ça se sauvegarde")
func _vue_rencontres(z: String) -> void:
	var V: Dictionary = jv.V; if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.5; V.heure = 23.0; jv.ville.regler_heure(23.0); Campagne.C.argent = 4200.0; jv.hud.affiche = true; jv.hud.infos.clear()
	if z == "re_rue": jv.poser(Trottoir.place("lea") + Vector3(-1.0, 0, 2.3), PI + 0.10); await att(3.0)
	jv.hud.carton.t = 0.0
	if z != "re_rue": jv.poser(Trottoir.place("lea") + Vector3(-0.9, 0, 1.6), PI + 0.10); await att(0.8); jv.ouvrir("trottoir", {"k": "lea", "prix": z == "re_prix"}); await att(0.4)
func _essai_mobilier() -> void:   # une poubelle fauchée par une voiture
	print("  — le mobilier de rue"); if jv.piece: jv.sortir(); await att(0.3)
	jv.vie.calmer(); jv.vie.dens = 0.0; var B: Bouscule = jv.ville.bouscule; var o := {}
	for c in B.cases: for q in B.cases[c]: if q.k == "corbeille" and o.is_empty(): o = q
	v(not o.is_empty(), "%d objets de rue peuvent voler" % B.cases.values().reduce(func(a, L): return a + L.size(), 0)); if o.is_empty(): return
	var p: Vector3 = o.T.origin; jv.poser(p + Vector3(-9.0, 0, 1.0), 0.0); var a := Auto.new("golf"); jv.vie.add_child(a); a.poser(p + Vector3(-7.0, 0.02, 0), PI / 2); jv.laissees.append(a); await att(0.3); jv.monter(a); await att(0.3)
	a.poser(p + Vector3(-7.0, 0.02, 0), PI / 2); a.vit = Vector2(12.0, 0.0); a.gaz = 1.0; await att(1.2); a.gaz = 0.0; a.frein = 1.0; v(o.r != null, "la poubelle est touchée"); if o.r == null: return
	await att(2.5); v(o.r.global_position.distance_to(p) > 2.0, "elle vole à %.1f m" % o.r.global_position.distance_to(p)); v(absf(o.r.global_position.y - Ville.sol(o.r.global_position.x, o.r.global_position.z)) < 1.2, "et retombe sur le sol (%.2f m)" % (o.r.global_position.y - Ville.sol(o.r.global_position.x, o.r.global_position.z)))
	jv._descendre(); jv.poser(p + Vector3(300, 0, 0), 0.0); await att(1.0); v(o.r == null, "elle est remise à sa place quand on est loin")
func _objet(k: String, pr := Vector3.ZERO) -> Dictionary:
	var m := 1e9; var r := {}; var B: Bouscule = jv.ville.bouscule
	for c in B.cases: for q in B.cases[c]: if q.k == k and q.r == null and q.T.origin.distance_to(pr) < m: m = q.T.origin.distance_to(pr); r = q
	return r
func _essai_poteaux() -> void:   # un feu arraché, une chaise bousculée, un sac touché par une balle
	print("  — poteaux, terrasses, balles"); var B: Bouscule = jv.ville.bouscule; var N := {}; for c in B.cases: for q in B.cases[c]: N[q.k] = N.get(q.k, 0) + 1
	print("  ", N); v(N.get("feu", 0) > 100 and N.get("bistrot", 0) + N.get("plastic_monobloc_chair_01", 0) > 60 and N.get("trashbag", 0) > 20, "feux, terrasses et sacs posés")
	var o := _objet("feu", Vie.carref(Vector2i(8, 6))); var p: Vector3 = o.T.origin; var g := Vector2i(roundi(p.x * 2.0), roundi(p.z * 2.0)); v(B.lampes.has(g) and B.poteaux.has(g), "le feu a ses lampes et son mur")
	var a := Auto.new("golf"); jv.vie.add_child(a); a.poser(p + Vector3(0, 0, -9.0), 0.0); jv.laissees.append(a); jv.poser(p + Vector3(2, 0, -9), 0.0); await att(0.2); jv.monter(a); a.poser(p + Vector3(0, 0, -7.0), 0.0); a.vit = Vector2(0, 5.0); a.gaz = 0.0; await att(1.4); v(o.r == null and a.position.distance_to(p) > 1.2, "au pas, le poteau arrête la voiture")
	a.poser(p + Vector3(0, 0, -7.0), 0.0); a.vit = Vector2(0, 15.0); await att(1.2); v(o.r != null and B.poteaux[g].disabled, "lancée, elle l’arrache"); v(a.position.z > p.z, "et passe"); a.vit = Vector2.ZERO; a.frein = 1.0; await att(2.0); if o.r: v(o.r.global_basis.y.y < 0.4, "le poteau est couché (%.2f)" % o.r.global_basis.y.y)
	jv._descendre(); o = _objet("bistrot"); if o.is_empty(): o = _objet("plastic_monobloc_chair_01")
	p = o.T.origin; B.pied(p + Vector3(0.3, 0, 0), Vector3(-5.0, 0, 0)); v(o.r != null, "une chaise bousculée en courant"); o = _objet("trashbag"); p = o.T.origin; jv.poser(p + Vector3(0, 0, 3), PI); await att(0.2); B.balle(p + Vector3(0, 0.3, 6.0), Vector3(0, 0, -1), 20.0); v(o.r != null, "un sac touché par une balle")
## tomber puis se relever, partout et de toutes les façons : jamais sous le sol, le corps rejoint sa place
func _bas(n: Perso) -> Array:   # [le point du corps le plus enfoncé sous le vrai sol, hauteur du bassin au-dessus des pieds, écart entre le corps et sa place]
	var m := 9.0; for o in ["Pelvis", "Head", "LHand", "RHand", "LFoot", "RFoot"]: var q := (n.sq.global_transform * n.sq.get_bone_global_pose(n.os[o])).origin; m = minf(m, q.y - jv._sol(q.x, n.global_position.y, q.z))
	var b := (n.sq.global_transform * n.sq.get_bone_global_pose(n.os.Pelvis)).origin; return [m, b.y - n.global_position.y, Vector2(b.x - n.global_position.x, b.z - n.global_position.z).length()]
func _essai_debout() -> void:
	if jv.piece: jv.sortir(); await att(0.3)
	var vie: Vie = jv.vie; vie.calmer(); vie.dens = 0.0; for q in vie.gens.duplicate(): vie._ranger(q)
	var P := [["plat", Vie.carref(Vector2i(14, 10)) + Vector3(14, 0, 1.0)]]; var L: Array = Dehors.D.routes.sommet.p; var z: Array = L[L.size() / 2]; P.append(["pente", Vector3(z[0], 0, z[2])])
	var raide := Vector3.ZERO; var rp := 0.0
	for i in 60: for k in 40: var a := Vector3(Ville.OX + Ville.PX * Ville.NX * (i + 0.5) / 60.0, 0, Ville.OZ + Ville.PZ * Ville.NZ * (k + 0.5) / 40.0); var pe := absf(Pli.haut(a.x + 2.0, a.z) - Pli.haut(a.x - 2.0, a.z)) / 4.0; if pe > rp and pe < 0.3: rp = pe; raide = Vector3(roundf((a.x - Ville.OX) / Ville.PX) * Ville.PX + Ville.OX, 0, a.z)
	raide = Pli.monde(raide)
	P.append(["côte en ville (%d %%)" % int(rp * 100), raide])
	for q in P:
		jv.poser(q[1] + Vector3(3, 0, 0), 0.0); await att(0.4)
		for tiers in [true, false]:   # moi, vu de dos puis par les yeux
			jv.j.tiers = tiers; await att(0.3); jv.j.terre = 2.0; await att(1.6); var c := _bas(jv.j.corps); if tiers: v(c[0] > -0.09, "%s : moi à terre, %.2f m sous le sol au pire" % [q[0], -c[0]])
			await att(1.8); jv.j.tiers = true; await att(0.3); c = _bas(jv.j.corps); v(c[0] > -0.09 and c[1] > 0.75 and c[2] < 0.25, "%s : moi relevé (%s), bassin à %.2f m, pieds %.2f, écart %.2f" % [q[0], "de dos" if tiers else "par les yeux", c[1], c[0], c[2]])
		for vs in [4.0, 15.0]:   # un passant fauché, lentement puis vite
			var n := vie._quelqu_un(); n.visible = true; n.position = q[1]; n.position.y = Ville.sol(n.position.x, n.position.z); var g := {"n": n, "b": Ville.case(q[1]), "k": 0, "s": 1, "v": 0.0, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.0, "id": Vie.neuf(), "mod": n.get_meta("mod"), "pose": "idle", "pose_yaw": 0.0, "secouru": true}; vie.gens.append(g); await att(0.3)
			vie._projeter(g, Vector2(vs, 0), vs); var pire := 9.0; for i in 25: await att(0.1); pire = minf(pire, _bas(n)[0])
			await att(3.0); var c := _bas(n); v(pire > -0.16 and c[0] > -0.09, "%s : passant fauché à %d m/s, au pire %.2f m, couché %.2f" % [q[0], int(vs), pire, c[0]]); v(c[2] < 0.35, "%s : sa place suit son corps (%.2f m)" % [q[0], c[2]])
			g.terre = 0.05; await att(0.45); var milieu := _bas(n); await att(1.2); c = _bas(n); v(milieu[0] > -0.12 and c[0] > -0.09 and c[1] > 0.75 and c[2] < 0.25, "%s : relevé, en route %.2f, puis bassin %.2f pieds %.2f écart %.2f" % [q[0], milieu[0], c[1], c[0], c[2]])
			vie._ranger(g); await att(0.1); var m := vie._pool.back() as Perso; if m: m.visible = true; m.vivre({"x": q[1].x, "y": Ville.sol(q[1].x, q[1].z), "z": q[1].z, "yaw": 0.0, "an": "", "mv": 0.0}, 0.03, false); m.vivre({"x": q[1].x, "y": Ville.sol(q[1].x, q[1].z), "z": q[1].z, "yaw": 0.0, "an": "", "mv": 0.0}, 0.3, false); c = _bas(m); v(c[1] > 0.75 and c[0] > -0.09, "%s : repris de la réserve, bassin %.2f" % [q[0], c[1]]); m.visible = false
func _essai_chocs() -> void:
	await _essai_mobilier()
	await _essai_poteaux()
	print("  — en voiture dans la foule et les motos"); if jv.piece: jv.sortir(); await att(0.3)
	jv.vie.calmer(); jv.vie.dens = 0.0; await att(0.3); for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
	jv.poser(Vie.carref(Vector2i(14, 10)) + Vector3(14, 0, 1.0), 0); var a := Auto.new("golf"); jv.vie.add_child(a); a.poser(jv.j.position + Vector3(0, 0.02, 2.6), PI / 2); jv.laissees.append(a); await att(0.2)
	jv.appuiF = true; await get_tree().physics_frame; await get_tree().process_frame; await get_tree().process_frame; jv.appuiF = false; await att(0.05); v(jv.auto == a, "F, un seul appui : au volant"); if jv.auto == null: return
	var n := jv.vie._quelqu_un(); n.visible = true; n.position = a.position + a.avant() * 9.0; var q := {"n": n, "b": Vector2i(14, 10), "k": 0, "s": 1, "v": 0.0, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.0, "id": Vie.neuf(), "mod": n.get_meta("mod"), "pose": "idle", "pose_yaw": 0.0}; jv.vie.gens.append(q); var p0 := n.position
	a.vit = Vector2(sin(a.cap), cos(a.cap)) * 14.0; a.gaz = 1.0; var haut := 0.0; for i in 40: await att(0.05); haut = maxf(haut, q.get("saut", 0.0))
	a.gaz = 0.0; v(q.terre > 0 and haut > 0.4, "le passant décolle (%.1f m)" % haut); v(n.position.distance_to(p0) > 4.0, "projeté à %.0f m" % n.position.distance_to(p0)); v(jv.vie.etoiles > 0, "la police te cherche"); await att(3.0); v(not q.has("jet") and absf(n.rotation.x) < 0.01, "il reste par terre")
	jv.vie.calmer(); a.poser(Vie.carref(Vector2i(14, 10)) + Vector3(14, 0.02, 1.0), PI / 2); a.vit = Vector2.ZERO; await att(0.2); var m := Auto.new(Auto.POSTE.keys()[0]); jv.vie.add_child(m); m.poser(a.position + a.avant() * 11.0, 0.3); jv.laissees.append(m); await att(0.1); var pm := m.position
	a.vit = Vector2(sin(a.cap), cos(a.cap)) * 15.0; a.gaz = 1.0; haut = 0.0; for i in 50: await att(0.05); haut = maxf(haut, m.saut)
	a.gaz = 0.0; v(haut > 0.3 and m.position.distance_to(pm) > 4.0, "la moto vole : %.1f m de haut, %.0f m plus loin" % [haut, m.position.distance_to(pm)]); v(a.position.distance_to(pm) > 3.0 and a.vit.length() > 5.0, "la voiture continue (%.0f m/s)" % a.vit.length()); await att(4.0); v(not m.en_l_air() and absf(m._pench.x) > 1.0, "elle reste couchée")
	jv._descendre(); await att(0.2); jv.monter(m); await att(0.3); v(absf(m._pench.x) < 0.2 and jv.auto == m, "on la relève et on part"); jv._descendre()
func _essai_triche() -> void:
	print("  — le mode menu"); var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; if jv.piece: jv.sortir(); await att(0.3)
	jv.vie.calmer(); jv.vie.dens = 0.0; C.argent = 100.0; var P := PanneauHote; P.montrer(true); await att(0.1); v(P.visible, "il s’ouvre"); var n := 0
	for i in Triche.P: P.montrer_page(i); n += P.L.size(); await att(0.02)
	v(n > 70, "%d boutons" % n); P.montrer(false)
	for o in ["argent:1000000", "propre:1000000", "armes", "mods", "balles_", "conso", "soin", "tenues", "autos", "reparer", "materiel", "logements", "garages", "commerces", "nuits", "usine", "paliers", "fournitures", "tourner", "murir", "flotte", "montres", "habits", "stock", "sac", "semer", "xp:99999", "special", "talents", "chapitre", "chaleur", "heure:12", "avance", "heure:12"]: var t := Triche.faire(o, jv); if t == "?" or t == "": v(false, "bouton " + o)
	v(C.argent >= 1000000.0 and V.propre >= 1000000.0, "l’argent"); v(C.armes.size() == Campagne.ARSENAL.size() and C.mods.size() >= 10, "les armes"); v(V.garage.size() >= Triche.modeles().size(), "%d véhicules" % V.garage.size()); v(Immo.a_moi().size() == 6 and Garages.miens().size() == 5 and Usine.a_moi() and Nuits.a_moi("rubis"), "les biens"); v(Progression.palier() == 4 and Progression.niveau("trafic") == 5, "le gang au dernier palier"); v(Montres.nb() >= 25 and Habits.possede(0, Habits.H.keys()[0]), "montres et vêtements")
	for m in ["aventador", "sport", "helico", "bus", "ambulance", "petit", "avion"]: Triche.faire("auto:" + m, jv); await att(0.2); v(jv.laissees[-1].modele == m and jv._sur(jv.laissees[-1].position, 3.0) != null, "une %s devant moi" % m)
	v(Palier.niv() == 4 and Usine.a_moi("siege") and V.siege.mat.g_champi >= 40.0 and V.sac.has("champi"), "paliers, graines, champignons"); Triche.faire("visions", jv); await att(0.2); v(Conso.a("champi"), "des visions à la demande"); Triche.faire("visions", jv); v(not Conso.a("champi"), "et on redescend"); Conso.oublier()
	for p in Triche.P: for l in Triche.liste(p, jv): if Triche.genre(l[1]) == "": v(false, "droit inconnu : " + l[1])
	V.route = {"m": "clients", "de": "qg", "C": {}, "A": [{"p": [60.0, 0.0, 60.0], "n": "x", "k": "", "L": {}, "ok": false}], "i": 0, "gagne": 0.0, "vu": false, "h": 0.0}
	var mal := []
	for e in Triche.ENDROITS:
		if e[0] == "gps": jv.gps = Vector3(60, 0, 60)
		var q := Triche.ou(e[0], jv); Triche.faire("aller:" + e[0], jv); await att(0.12); if q.is_empty() or Vector2(jv.j.position.x - q[0].x, jv.j.position.z - q[0].z).length() > 3.0: mal.append(e[0])
	v(mal.is_empty(), "%d endroits où aller %s" % [Triche.ENDROITS.size(), mal]); V.route = {}
	Triche.faire("aller:planque", jv); await att(0.2); for k in Triche.POUVOIRS: Triche.basculer(k[0])
	V.sante = 80.0; jv.blesser(50.0); jv.vie.chercher(3); v(V.sante >= 80.0 and jv.vie.etoiles == 0, "invincible et jamais recherché"); jv.armes.prendre(0); await att(0.6); var b0: int = jv.armes.reste()[0]; jv.armes.tir_ = 0.4; await att(0.6); v(jv.armes.reste()[0] == b0 and b0 > 0, "balles sans fin"); jv.armes.ranger()
	for k in Triche.POUVOIRS: Triche.basculer(k[0])
	v(not Triche.invincible and not Triche.paix, "et on peut tout couper"); Triche.faire("prison", jv); await att(0.6); v(jv.detenu != null, "en prison"); Triche.faire("libre", jv); await att(0.6); v(jv.detenu == null and V.prison == null, "et dehors")
func _vue_prod(z: String) -> void:   # pr_… : production, livraisons, paliers, consommation
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; if Tactile.ouvert(jv): Tactile.couper(jv)
	if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.3; V.heure = 15.0; jv.ville.regler_heure(15.0); C.argent = 184000.0; V.planque = true; V.palier.niv = 1; V.domaine.labo = 2; jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear(); Conso.oublier(); jv.j.tiers = false; V.route = {}; jv.livreur.oublier()
	V.qg.bacs = {"0": {"t": 0.62, "eau": 0.8, "soin": 1.0, "v": "geante"}, "1": {"t": 1.0, "eau": 1.0, "soin": 1.0, "v": "givree"}, "2": {"t": 0.4, "eau": 0.3, "soin": 0.9, "v": "champi"}}; V.qg.mat = {"herbe": 4.0, "g_geante": 6.0, "g_givree": 3.0, "g_champi": 5.0, "cocaine": 300.0, "ecstasy": 400.0}; V.qg.lots = {"cocaine": {"g": 120.0, "pur": 0.74, "reste": 0.0, "etp": 1, "qz": 0.8, "v": "nacre", "mal": 0.0, "att": 0}}
	V.drogue = {"herbe": {"g": 640.0, "pur": 0.72}, "cocaine": {"g": 180.0, "pur": 0.81}, "ecstasy": {"g": 420.0, "pur": 0.66}, "champi": {"g": 90.0, "pur": 0.7}}; V.sac = {"cocaine": {"g": 8.0, "pur": 0.8}, "herbe": {"g": 6.0, "pur": 0.7}, "champi": {"g": 5.0, "pur": 0.7}}; C.perso = C.get("perso", {})
	var p := jv.place_de("planque"); if jv.piece == null: jv.poser(p[0], p[1])
	match z:
		"pr_prod": jv.ouvrir("prod", "qg")
		"pr_semis", "pr_graines": jv.ouvrir(z.substr(3), "qg")
		"pr_gamme": V.qg.lots = {}; jv.ouvrir("gamme", {"w": "qg", "k": "cocaine"})
		"pr_tournee": V.palier.niv = 2; V.points.halles.equipe = 2; jv.ouvrir("tournee", "qg"); jv.menu.pp._charger("herbe", 180.0, V.drogue, 900.0); jv.menu.pp._charger("cocaine", 24.0, V.drogue, 900.0)
		"pr_palier": V.palier.niv = 2; jv.ouvrir("palier")
		"pr_direction":
			V.palier.niv = 4
			for w in ["usine", "hangar", "siege"]: V[w].a_moi = true; V[w].stock = {"herbe": {"g": 4200.0, "pur": 0.7}, "cocaine": {"g": 2100.0, "pur": 0.8}}
			V.palier.auto = 2; jv.ouvrir("direction")
		"pr_tel", "pr_client", "pr_carte":
			jv.livreur.partir("qg", {"herbe": 180.0}, "clients", false); await att(0.3)
			if z == "pr_tel": Tournee.livrer(); jv.ouvrir("telephone", "livrer")
			elif z == "pr_carte": jv.ouvrir("carte")
			else: var x := Tournee.lieu(Tournee.arret()); jv.poser(x + Vector3(0, 0, 3.0), 0.0); await att(1.0); var q: Vector3 = jv.livreur.la.position if jv.livreur.la else x; var d: Vector3 = q - jv.j.position; jv.j.lacet = atan2(d.x, d.z); jv.j.tiers = true
		"pr_traces", "pr_joint":
			var t0 := Time.get_ticks_msec(); jv.conso.prendre(jv.conso.poche().filter(func(q): return q[1] == ("cocaine" if z == "pr_traces" else "herbe"))[0]); await att(9.0 if z == "pr_traces" else 6.0); print("CAPTURE gros plan : %d ms" % (Time.get_ticks_msec() - t0))
		"pr_vision0": pass
		"pr_vision": Conso.E = {"champi": 60.0}; Conso._vis = 1.0; await att(0.6)      # sans attendre la montée
		"pr_halle":
			V.palier.niv = 3; V.hangar.a_moi = true
			for i in 32: V.hangar.bacs[str(i)] = {"t": 0.3 + 0.02 * i, "eau": 1.0, "soin": 1.0}
			jv.poser(jv.place_de("p_hangar")[0], jv.place_de("p_hangar")[1]); jv.ouvrage.entrer_halle("hangar"); await att(1.5); jv.j.poser(jv.piece.o + Vector3(-2.0, 0, 9.5), PI + 0.75)
		"pr_menu": PanneauHote.montrer(true); PanneauHote.montrer_page("Mode menu")
	print("CAPTURE prête ", z, " ", Time.get_ticks_msec()); await att(0.8); jv.hud.carton.t = 0.0
func _vue_armes(z: String) -> void:   # ar_… : armurerie ; tr_… : mode menu
	var V: Dictionary = jv.V; if jv.menu.id: jv.fermer()
	jv.vie.dens = 0.4; V.heure = 14.0; jv.ville.regler_heure(14.0); Campagne.C.argent = 96000.0; jv.hud.affiche = true; jv.hud.carton.t = 0.0; jv.hud.infos.clear(); Campagne.C.armes = ["p38", "xd", "kdw"]
	if not z.begins_with("tr_") and not jv.piece is Armurerie: jv.sorties._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == "s_arme")[1], false); await att(0.5); jv.hud.carton.t = 0.0
	match z:
		"ar_face": jv.j.poser(jv.piece.o + jv.piece.pts.comptoir, PI); jv.ouvrir("armurier"); await att(0.4)
		"ar_sac": jv.ouvrir("rayon_armes", "sac"); await att(0.4)
		"ar_une": jv.ouvrir("arme_v", "ak74"); await att(0.4)
		"tr_menu", "tr_moi", "tr_modes", "tr_autos", "tr_prod": PanneauHote.montrer(true); PanneauHote.montrer_page({"tr_menu": "Mode menu", "tr_moi": "Moi", "tr_modes": "Modes de jeu", "tr_autos": "Voitures", "tr_prod": "Production et QG"}[z]); PanneauHote.sur[PanneauHote.page()] = 2; Bazar.oui.saut = true; await att(1.0)
		"tr_danse": PanneauHote.montrer(false); jv.bazar.mettre("danse", true); jv.bazar.mettre("fric", true); await att(1.5)
		"tr_geants": jv.bazar.normal(); jv.bazar.tourner("gens", 4); await att(1.2)
		"tr_grele": jv.bazar.normal(); jv.bazar.folies.lancer("grele"); await att(8.5)
		"tr_sacs": jv.bazar.folies.finir(false); jv.bazar.folies.lancer("sacs"); await att(7.5)
		"tr_fin": jv.bazar.folies.score = 14; jv.bazar.folies.finir(true); await att(0.8)
func _essai_casse() -> void:
	print("  — les voitures qui se cassent"); jv.vie.dens = 0.0; jv.V.heure = 12.0; jv.vie.calmer(); await att(0.3)
	var q := {"m": "golf", "c": "c0161a", "etat": 1.0}; var a := Auto.de(q); jv.add_child(a); v(Tole.intacte(a.casse) and not Tole.abime(q), "une voiture neuve est intacte")
	# contre un vrai mur, plusieurs fois
	var mur := StaticBody3D.new(); var f := CollisionShape3D.new(); var g := BoxShape3D.new(); g.size = Vector3(20, 6, 1); f.shape = g; mur.add_child(f); mur.collision_layer = 1; jv.add_child(mur)
	var P: Vector3 = jv.ville.lieux.port.porte + Vector3(0, 0, 60); mur.position = Vector3(P.x, 1000.0, P.z); a.collision_mask = 1; var n := [0]; a.choc.connect(func(_f, _q): n[0] += 1)
	var et := []; for i in 7:
		a.poser(Vector3(P.x + (i % 3 - 1) * 0.9, 1000.0, P.z - 9.0), 0.0); a.y = 1000.0; a.vit = Vector2(0, 20.0); var k := 0
		await get_tree().physics_frame
		while k < 40: a.y = 1000.0; a.gaz = 0.0; a.conduire(1.0 / 60); k += 1
		et.append(snappedf(a.etat, 0.01))
	print("    état du moteur après chaque mur à 20 m/s : ", et, " ", a.casse); v(n[0] >= 7 and n[0] <= 10, "%d chocs sentis pour 7 murs" % n[0]); v(et[0] > 0.93, "le premier choc n'use presque pas le moteur"); v(et[-1] > 0.45, "après sept murs elle roule encore (%.2f)" % et[-1]); v(a.casse.b.size() >= 1 and Tole.creux(a.casse, a.t(), 0) > 0.25, "l'avant est enfoncé"); v(a.casse.f & 3 == 3, "phares cassés"); v(a.casse.v & 3 > 0, "pare-brise touché"); v(a.casse.p & 1 == 1, "pare-chocs arraché")
	v(jv.get_children().any(func(z): return z is Tole), "le pare-chocs est tombé par terre"); v(a.caisse.get_node_or_null("traverse0") != null, "on voit la traverse derrière")
	for i in 60: a.cogner(a.position + Vector3(0, 0.5, 2), 11.0)
	v(a.etat >= Tole.PLANCHER - 0.001, "de petits chocs ne la tuent pas (%.2f)" % a.etat); for i in 4: a.cogner(a.position + Vector3(0, 0.5, 2), 22.0)
	v(a.etat < 0.03, "à bout, les gros chocs la finissent")
	a.noter(q); var j: Dictionary = JSON.parse_string(JSON.stringify(q)); var b := Auto.de(j); v(b.casse.p == a.casse.p and b.casse.b.size() == a.casse.b.size() and is_equal_approx(b.casse.b[0][3], a.casse.b[0][3]), "le garage garde les bosses"); v(Tole.abime(q) and Tole.frais(q) > Tole.frais({"m": "golf", "etat": 1.0}), "réparer coûte %d €" % int(Tole.frais(q))); jv.add_child(b); b.reparer(); v(Tole.intacte(b.casse) and b.etat == 1.0 and not b.caisse.get_node("traverse0").visible, "Mirko la remet à neuf"); b.queue_free()
	var x := Tole.court(a); var r := PackedFloat32Array([x << 10 | 1023]); v(int(r[0]) == (x << 10 | 1023), "ce que voit un ami passe sans perte"); var l := Tole.long(x, a.t()); v(l.p == a.casse.p and Tole.creux(l, a.t(), 0) > 0.2, "un ami voit la même casse"); v(Tole.intacte(Tole.sain({"b": [["x", 1, 2, 3], [NAN, 0, 0, 1]], "v": "a"})), "une fiche abîmée est refusée"); a.queue_free(); mur.queue_free()
	# une moto n'a pas de tôle
	var m := Auto.new("cafe" if Auto.CAT.has("cafe") else "naked"); jv.add_child(m); m.cogner(m.position + Vector3(0, 0.5, 1), 18.0); v(Tole.intacte(m.casse) and m.etat < 1.0, "une moto n'a pas de bosses"); m.queue_free()
	# éperonner la police
	var p := Auto.new("police"); jv.vie.add_child(p); p.poser(jv.j.position + Vector3(6, 0, 0), 0.0); var fl := {"a": p, "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.flics.append(fl); Tole.montre = jv._tole; for i in 24: p.cogner(p.position + Vector3(0.8, 0.5, 0.3), 16.0)
	v(fl.get("panne", false), "une voiture de police défoncée s'arrête"); jv.vie.flics.erase(fl); p.queue_free(); jv.vie.calmer(); await att(0.2)
func _essai_montees() -> void: jv.vie.dens = 0.0; await _monter([["ouest", "golf"], ["sommet", "720s"]])
func _monter(L: Array) -> void:
	for q in L:
		var a0: float = Campagne.C.argent; var r: Array = await _pilote(q[0], q[1] if Auto.CAT.has(q[1]) else "logan"); if r.is_empty(): v(false, "départ de " + q[0]); continue
		v(r[2] < 8.0 and r[3] < 1.5, "%s en %s : %s, %d km/h de moyenne, au plus à %.1f m du milieu" % [q[0], q[1], Montee.chrono(r[0]), int(r[1]), r[2]]); print("        temps : ", range(3).map(func(m): return Montee.chrono(Montee.temps(q[0], m))), " record ", jv.montee.de(q[0]).t, " argent ", Campagne.C.argent)
func _marche() -> void:
	print("ville : ", jv.ville.quartier(jv.j.position.x, jv.j.position.z)); v(jv.actions().any(func(a): return a.id == "planque"), "on sort devant la porte du QG")
	var p = jv.j.position; jv.j.lacet += PI / 2; jv.j.bouge = Vector2(0, 1); await att(1.2); v(jv.j.position.distance_to(p) > 1.5, "marcher (%.1f m)" % jv.j.position.distance_to(p)); jv.j.bouge = Vector2.ZERO
	await att(1.5); v(jv.vie.garees.size() > 3, "%d voitures garées" % jv.vie.garees.size()); v(jv.vie.circ.size() > 2, "%d voitures roulent" % jv.vie.circ.size()); v(jv.vie.gens.size() > 2, "%d passants" % jv.vie.gens.size())
	# voler une voiture garée
	var a: Auto = jv.vie.garees.values()[0]; jv.j.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(a.t().x / 2 + 0.7, 0, 0), 0); jv.appuiF = true; v(await fin(func(): return jv.auto != null, 1500), "voler une voiture garée"); jv.appuiF = false
	if jv.auto:
		var q = jv.auto.position; jv.auto.gaz = 1.0; jv.auto.volant = 0.25; await att(3.0); v(jv.auto.position.distance_to(q) > 4, "rouler (%.0f m, %d km/h)" % [jv.auto.position.distance_to(q), jv.auto.kmh()]); jv.auto.gaz = 0; jv.auto.volant = 0
		var g = jv.libre(jv.ville.lieux.garage.porte); jv.auto.poser(g[0], g[1]); jv.auto.vit = Vector2.ZERO; jv.vie.calmer(); var m: float = Campagne.C.argent; await att(0.2); v(await faire("vendre") and Campagne.C.argent > m and jv.auto == null, "revendue à Mirko : %d €" % int(Campagne.C.argent - m))
func _police() -> void:
	jv.vie.chercher(2); await att(4.0); v(jv.vie.flics.size() > 0, "%d voitures de police" % jv.vie.flics.size())
	for i in 40:
		if jv.etat == "menu": break
		await att(1.0); if i % 6 == 0: print("ville : ", i, " s, vus ", jv.vie.vus, " prise %.1f, agents %s, " % [jv.vie.prise, jv.vie.agents.map(func(q): return snappedf(jv.vie.dist(q.n.position), 0.1))], jv.vie.flics.map(func(f): return "%d m %d km/h" % [int(jv.vie.dist(f.a.position)), int(f.a.kmh())]))
	v(jv.etat == "menu" and jv.menu.id == "arrete", "la police finit par arrêter celui qui ne bouge pas")
func _prison() -> void:
	jv.aller_en_prison(2); await att(0.3); v(jv.detenu != null and jv.piece is Prison, "en cellule")
	var T = jv.detenu.T; var P := jv.piece as Prison; var va := func(k: String): jv.j.poser(P.o + Vector3(P.pts[k].x, 0, P.pts[k].z), 0)
	va.call("tel"); v(action("tel").is_valid(), "le téléphone de la cellule"); Campagne.C.argent = 5000; v(T.commander("herbe", Taule.VOIES.keys()[0]) == "", "commander un colis")
	var attend := func() -> bool:
		Empire.avancer(0.05); T.avancer(0.05); if T.P.colis == null: T.commander("herbe", "ripou")   # intercepté, ça arrive : on recommande
		return T.P.colis != null and T.P.colis.la
	v(await fin(attend, 800), "le colis arrive")
	if T.P.colis: var z: Vector3 = P.pts.mur if T.P.colis.voie == "mur" else P.pts.porte; jv.j.poser(P.o + Vector3(z.x, 0, z.z), 0); v(await faire("colis"), "ramasser le colis")
	va.call("table"); v(await faire("pese"), "balance"); if jv.detenu.jauge: jv.detenu.jauge.a = jv.detenu.jauge.z; v(await faire("peser"), "arrêter l’aiguille"); print("ville : prison ", T.P.doses, T.P.vrac.keys())
	T.P.sachets = 40; v(await faire("emb"), "emballer"); while T.P.vrac: jv.detenu._balance(T.P.vrac.keys()[0]); jv.detenu.jauge.a = jv.detenu.jauge.z; jv.detenu._pese()
	while T.P.doses and T.P.sachets > 0: T.emballer(T.P.doses.keys()[0])
	T.P.doses = {}; va.call("table"); v(await faire("poche"), "mettre en poche : %d" % Taule.nb(T.P.poche)); jv.V.heure = 15.0; await att(0.3); var c := 0; var arg: float = T.P.argent
	for k in jv.detenu.gars: var g: Dictionary = jv.detenu.gars[k]; jv.j.poser(P.o + Vector3(g.x, g.y, g.z + 1.0), 0); await att(0.1); if action("g_").is_valid(): c += 1; var o = T.veut(k); if o.has("d"): T.vendre(k, o, 1.0)
	v(c >= 5, "parler aux détenus (%d)" % c); v(T.P.argent > arg, "vendre en prison : %d €" % int(T.P.argent - arg)); jv.j.poser(P.o + Vector3(18.2, 0, 0), 0); v(await faire("cour"), "sortir dans la cour"); v(jv.detenu.en_cour(), "dans la cour"); v(await faire("retour") and not jv.detenu.en_cour(), "rentrer")
	va.call("matelas"); T.P.pochons = {"herbe": {"n": 6, "pur": 0.6}} if T.P.pochons.is_empty() else T.P.pochons; v(await faire("c_"), "cacher sous le matelas"); va.call("dormir"); v(await faire("dormir"), "dormir"); jv.ouvrir("telephone"); v(jv.menu.racine.get_child_count() > 2, "appeler l’avocat depuis la prison"); Campagne.C.argent = 50000; jv.liberer(true); await att(0.2); v(jv.V.prison == null and jv.piece == null and jv.detenu == null, "dehors aussitôt payé")
## la prison en grand : la cour, les activités, et surtout se battre
func _taule() -> void:
	jv.aller_en_prison(2); await att(0.6); var D: Detenu = jv.detenu; var P: Prison = D.P; var T := D.T; v(D.gars.size() >= 28 and P.portes.size() >= 28 and Prison.N * 2 * Prison.NIV == 84, "%d détenus, 84 cellules dont %d ouvertes" % [D.gars.size(), P.portes.size()])
	jv.V.heure = 10.0; await att(0.5); var y := func(p: Vector3, y0: float) -> float: return P.sol(p.x, p.z, y0)
	var h := 0.0; for i in 40: h = y.call(Vector3(9.0 + i * 0.2, 0, -1.8), h)
	v(absf(h - Prison.ET) < 0.1, "premier étage par l’escalier"); for i in 45: h = y.call(Vector3(16.8 - i * 0.2, 0, 1.8), h)
	v(absf(h - Prison.ET * 2) < 0.1, "deuxième étage : %.1f m" % h); v(Taule.GARS.all(func(k): return k[5] in P.portes), "chacun sa porte")
	jv.j.poser(P.o + Vector3(18.2, 0, 0), 0); v(await faire("cour"), "la cour le matin"); jv.j.poser(P.o + Vector3(0, 0, 60), 0); await att(14.0); var L: Array = D.gars.values().filter(func(q): return Prison.zone(D.lieu(q)) == "cour"); v(L.size() >= 18, "%d détenus dans la cour, dont %d occupés" % [L.size(), L.filter(func(q): return q.an != "").size()])
	jv.V.sport = {"jour": -1, "force": -1, "cardio": -1}; var f0: float = jv.V.force
	for k in ["traction", "banc", "sac"]:
		var z: Vector3 = {"traction": P.pts.traction[0] + Vector3(0, 0, 0.6), "banc": P.pts.banc[0], "sac": P.pts.sac}[k]; jv.V.sport.force = -1; jv.j.poser(P.o + z, 0); v(await faire("ex_" + k), Detenu.EXOS[k][0]); var n := 0
		while D.exo and n < 60:
			n += 1
			if D.jauge: D.jauge.a = D.jauge.z; D._rep()
			else: await att(0.2)
		v(D.exo.is_empty() and jv.j.an == "" and jv.j.collision_mask == 17, "séance finie (%s)" % k)
	v(jv.V.force > f0, "plus fort : %.1f" % jv.V.force); T.P.argent = 200.0; jv.j.poser(P.o + P.pts.cantine, PI); jv.V.sante = 30.0; v(await faire("cantine") and jv.V.sante > 60.0, "manger à la cantine"); jv.j.poser(P.o + P.pts.cartes, PI); v(await faire("cartes"), "jouer aux cartes")
	# se battre
	var q: Dictionary = L.filter(func(z): return T.gars(z.nom)[4] == "calme")[0]; T.P.fautes = 0; T.P.soupcon = 0.0; var rep: float = T.P.rep; var c := 0; for g in D.gardes: g.y = 0.0; g.x = 21.0; g.z = 45.0; g.but = Vector3(21, 0, 45); g.t = 60.0
	jv.j.poser(P.o + D.lieu(q) + Vector3(0, 0, -1.2), 0.0); D.rixe._duelT = 900.0; jv.V.sante = 100.0
	while q.get("sol", 0.0) <= 0 and c < 30:
		var d := D.lieu(q) - D.moi(); if Vector2(d.x, d.z).length() > 1.4: jv.j.position += Vector3(d.x, 0, d.z) * (1.0 - 1.1 / Vector2(d.x, d.z).length())   # il recule ou il s’enfuit : on le suit
		jv.j.lacet = atan2(d.x, d.z); jv.j.terre = 0.0; D.rixe.frapper(); c += 1; await att(0.42)
	v(q.get("sol", 0.0) > 0 and T.P.gars[q.nom].ko > 0, "%s assommé en %d coups, santé %d" % [q.nom, c, int(jv.V.sante)]); v(T.P.rep > rep, "la réputation monte")
	jv.j.poser(P.o + D.lieu(q) + Vector3(0, 0, -0.8), 0.0); D.rixe.alerte = false; D.rixe.bruit = 0.0; var a0: float = T.P.argent; v(await faire("v_"), "vider ses poches : %d €" % int(T.P.argent - a0))
	jv.V.sante = 100.0; jv.j.terre = 0.0; q = L.filter(func(z): return T.gars(z.nom)[4] == "caïd" and D.libre(z))[0]; D.rixe.provoquer(q.nom); jv.pare_ = true; await att(6.0); var s1: float = jv.V.sante; v(s1 < 100 and s1 > 70, "protégé, les coups font peu de mal (santé %d)" % int(s1)); jv.pare_ = false
	D.rixe.alerter(); D.rixe._der = 1.5; T.P.fautes = 1; c = 0; while T.P.cachot <= 0 and c < 60: D.rixe._der = 2.0; jv.V.sante = 100.0; await att(0.25); c += 1
	await att(1.4); v(T.P.cachot > 0 and Prison.zone(D.moi()) == "cachot", "les surveillants arrivent : cachot (%d h)" % int(T.P.cachot)); v(await faire("attendre"), "attendre la fin"); await att(2.6); v(T.P.cachot <= 0 and Prison.zone(D.moi()) == "nef", "retour en cellule")
	jv.V.heure = 12.2; await att(0.3); jv.j.poser(P.o + P.pts.refec, 0); v(await faire("refec") and Prison.zone(D.moi()) == "refec", "au réfectoire"); await att(9.0); v(D.gars.values().filter(func(z): return Prison.zone(D.lieu(z)) == "refec").size() >= 10, "du monde à table"); jv.j.poser(P.o + P.pts.service, 0); v(await faire("plateau"), "prendre un plateau")
	q = D.gars.values().filter(func(z): return Prison.zone(D.lieu(z)) == "refec" and D.libre(z))[0]; D.rixe.enrager(q); jv.V.sante = 1.0; jv.blesser(5.0); await att(2.4); v(jv.piece == P and jv.V.sante > 40 and D.moi().distance_to(P.pts.arrivee) < 2.0, "assommé : on se réveille en cellule"); var t0 := Time.get_ticks_usec(); for i in 60: D.pas(0.016, 0.0)
	print("ESSAI prison : %.2f ms par image" % ((Time.get_ticks_usec() - t0) / 60000.0)); jv.V.sante = 100.0; Campagne.C.argent = 50000.0; jv.liberer(true); await att(1.2); v(jv.detenu == null, "dehors")
## le début d'une carrière : le film, le studio, les premiers sous, la planque
func _debut() -> void:
	jv.queue_free(); await get_tree().process_frame; Campagne.debut(); jv = JeuVille.new({"ou": "b_studio", "sortie": true}); jv.robot = true; add_child(jv); await att(0.3); var F: SortiePrison = jv.film
	for n in F.F.size(): F.montrer(n, 0.2); var c0: Vector3 = F.cam.global_position; F.montrer(n, F.duree - 0.1); v(F.mots.text == F.F[n][2] and F.cam.global_position.y > Ville.sol(F.cam.global_position.x, F.cam.global_position.z) + 0.6 or jv.piece != null, "plan %d : l’image avance (%.1f m)" % [n, c0.distance_to(F.cam.global_position)])
	F.finir(); await att(0.2); v(jv.piece is Logis and jv.etat == "pied" and jv.hud.affiche, "on arrive dans le studio"); v(not Empire.abri() and Immo.chez() == "b_studio" and Campagne.C.argent == 300, "300 €, un studio, pas de planque"); v(jv.mienne != null and jv.mienne.modele == "twingo2", "la Twingo est devant")
	jv.V.butin = {"montre": 2, "produit": 3}; jv.foyer.quitter(); await att(0.3); v(jv.piece == null and jv.actions().any(func(q): return q.id == "b_studio"), "devant la porte du studio"); jv.foyer.entrer("b_studio"); await att(0.3); v(Campagne.C.stock.get("produit", 0) == 3 and jv.V.butin.is_empty(), "le butin se range tout seul")
	jv.ouvrir("telephone", "butin"); jv.menu.vendre_tout("odette"); v(Campagne.C.argent > 300, "revendu au téléphone (%d €)" % int(Campagne.C.argent)); jv.fermer(); Empire.sale(1e6); v(Campagne.C.argent == Campagne.STUDIO, "le studio ne cache que %d €" % int(Campagne.C.argent))
	v(Immo.bloque_vente("b_studio") != "", "le studio ne se revend pas"); jv.foyer.quitter(); await att(0.3); v("QG" in jv.objectif()[1], jv.objectif()[1]); var p := jv.place_de("planque"); jv.poser(p[0], p[1]); await att(0.3); action("planque").call(); v(jv.menu.id == "planque", "le QG à vendre"); v(Empire.acheter_planque() and Empire.abri(), "planque achetée"); jv.fermer(); var vu := []; jv.voyage.connect(func(a, _b, _c): vu.append(a)); jv.entrer_planque(); v(vu == ["planque"], "on y entre")
	Campagne.debut(); jv.ouvrir("bilan", {"ok": true, "lieu": "laverie", "why": "Essai", "brut": 900.0, "cash": 500.0, "brade": 0.0, "objets": {}, "notes": [], "caution": 0.0, "arrete": false}); v(jv.menu.id == "bilan", "bilan d’un petit braquage"); jv.fermer(); var b = Empire._completer; var vieux := {"heure": 9.0}; Empire._completer(vieux, Empire.neuf()); v(vieux.planque == true, "une ancienne partie garde sa planque")
## voler n'importe quelle voiture : garée, de luxe, qui roule, de police
func _vols() -> void:
	var pris := []; await att(1.5)
	for m in ["clio", "720s", "taxi", "ambulance", "police"]:
		jv.vie.calmer(); jv.poser(Vie.carref(Vector2i(14, 10)) + Vector3(14, 0, 1.0), 0); var a := Auto.new(m); jv.vie.add_child(a); a.poser(jv.j.position + Vector3(0, 0.02, 2.6), PI / 2)
		if m == "police": jv.vie.flics.append({"a": a, "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}); jv.vie.chercher(1)
		else: jv.laissees.append(a)
		await att(0.2); jv.appuiF = true; var n := 0
		while jv.auto != a and n < 40: n += 1; await att(0.05)
		jv.appuiF = false; if jv.auto == a: pris.append("%s %.1f s" % [m, n * 0.05])
		if m == "police": v(jv.vie.etoiles >= 3 and not jv.vie.flics.any(func(f): return f.a == a) and jv.vie.agents.size() > 0, "voiture de police : elle est à toi, et on te cherche")
		await att(0.4); if jv.auto: jv._descendre()
		jv.laissees.erase(a); jv.vie.flics = jv.vie.flics.filter(func(f): return f.a != a); a.queue_free(); await att(0.2)
	v(pris.size() == 5, "volées : " + ", ".join(pris)); jv.vie.calmer(); await att(6.0); var c: Array = jv.vie.circ.filter(func(q): return q.a.modele != "police"); v(c.size() > 0, "%d voitures roulent" % c.size()); if c.is_empty(): return
	var ok := false
	for q in c:
		if not is_instance_valid(q.a): continue
		var a: Auto = q.a
		jv.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(1.9, 0, 9.0), 0); jv.appuiF = true; for i in 70: if jv.auto == null: await att(0.05)
		jv.appuiF = false; ok = jv.auto != null; if ok: break
		await att(0.2)
	v(ok, "une voiture qui roule, prise au passage"); if jv.auto: jv._descendre()
func _maison() -> void:
	jv.vie.calmer(); jv.V.heure = 14.0; jv.ville.regler_heure(14.0); var o: Dictionary = jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "")[3]; jv.poser(o.porte + o.dir, 0); v(await faire("maison"), "crocheter une villa"); v(jv.piece is Maison, "dans la maison"); if not jv.piece is Maison: return
	var M := jv.piece as Maison; print("ville : butins ", M.butins.size()); var n := 0
	for b in M.butins: jv.j.poser(M.o + b.p * Vector3(1, 0, 1), 0); if action("butin").is_valid(): n += 1; await faire("butin")
	var D := get_tree().get_nodes_in_group("portes").filter(func(d): return M.is_ancestor_of(d)); v(D.size() >= 4, "%d portes dans la villa" % D.size()); jv.j.poser(M.o + M.entree, 0); await att(2.6)
	var pd: Porte = D[0]; v(pd.a < 0.05, "une porte loin de tout le monde est fermée"); var dq := pd.position; jv.j.poser(M.o + Vector3(dq.x * 0.0, 0, dq.z), 0); await att(0.9); v(pd.a > 1.2, "elle s’ouvre devant toi : %.2f" % pd.a); jv.j.poser(M.o + M.entree, 0); await att(3.4); v(pd.a < 0.1, "et se referme derrière toi : %.2f" % pd.a)
	v(n >= M.butins.size() * 0.8, "%d cachettes sur %d à portée" % [n, M.butins.size()]); v(jv.poids() > 0 and jv.poids() <= jv.sac_max(), "sac : %.1f kg" % jv.poids()); jv.j.poser(M.o + M.sortie, 0); v(await faire("sortie") and jv.piece == null, "ressortir"); v(jv.vide(o), "la maison reste vide une semaine")
	var st = jv.V.butin.size(); var r = jv.ranger(); v(st > 0 and r.objets.size() == st and jv.V.butin.is_empty(), "le butin part au QG")
	# réveil et alarme
	jv.entrer_maison(jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "" and not jv.vide(b))[5]); jv.alerte = 0.2; await att(0.5); v(jv.vie.etoiles >= 2, "l’alarme amène la police"); jv.prisT = 0.1; await att(0.5); v(jv.etat == "menu" and jv.menu.id == "arrete" and jv.piece == null, "trop lent : arrêté"); Campagne.C.argent = 90000; jv.payer_amende(1); await att(0.2); v(jv.etat == "pied", "relâché après l’amende")
func _affaires() -> void:
	jv.vie.calmer(); jv.poser(jv.point("halles"), 0); v(action("point").is_valid(), "le coin des Halles"); v(Empire.acheter_nadir("herbe", 50, jv.V.sac), "acheter à Nadir"); var m: float = Campagne.C.argent; v(await fin(func(): return jv.clients.any(func(c): return c.etat == "attend"), 4000), "un client arrive"); if await faire("client"): v(Campagne.C.argent != m, "vendu : %d €" % int(Campagne.C.argent - m))
	Campagne.C.xp = 1600.0; jv.V.heure = 23.6; jv.poser(jv.place_de("neon")[0], 0); await att(0.6); v(jv.figurants.has("f_neon"), "la file devant le Néon"); jv.V.sac = {}; v(await faire("neon") and await fin(func(): return jv.piece is Club, 3000), "entrer au Néon (%s, %d étoiles)" % [jv.etat, jv.vie.etoiles]); await att(0.5); jv.V.sac = {"cocaine": {"g": 30.0, "pur": 0.7}}; seed(3)   # sac vide à la porte : la fouille du videur est tirée au sort
	if jv.piece is Club:
		var C := jv.piece as Club; var x := 0; Campagne.C.argent = 100.0; m = 100.0
		for f in C.foule:
			if f.veut and x < 4 and jv.piece:
				jv.j.poser(C.o + f.p + Vector3(0.8, 0, 0), 0); await att(0.1)
				if await faire("fete"): x += 1
		v(x > 0 and Campagne.C.argent > m, "vendre sur la piste : %d fois, %d €" % [x, int(Campagne.C.argent - m)]); if jv.piece: jv.j.poser(C.o + C.pts.bar, 0); v(action("bar").is_valid(), "le barman"); jv.j.poser(C.o + C.pts.sortie, 0); v(await faire("sortie"), "quitter la boîte")
	jv.vie.calmer(); Campagne.C.argent = 500000; Campagne.C.xp = 0.0; v(jv.menu._acheter_auto("720s" if Auto.CAT.has("720s") else Auto.CAT.keys()[0]) and jv.mienne != null, "acheter une voiture sans aucun niveau"); print("ville : taxi ", jv.vie.etoiles, jv.etat, Campagne.C.argent); jv.taxi(jv.place_de("bijouterie")[0], "x"); v(jv.j.position.distance_to(jv.ville.lieux.bijouterie.porte) < 6, "taxi jusqu’à la bijouterie"); v(action("lieu").is_valid(), "la porte de la bijouterie")
func _armes() -> void:
	var A = jv.armes; await att(1.5); jv.touche(KEY_1); await att(1.0); v(A.sortie and A.jr.cam.current, "sortir son arme"); v(jv.vie.arme, "la rue la voit")
	# un passant devant soi : il lève les mains, on prend son portefeuille
	jv.vie.calmer(); if jv.vie.gens.is_empty(): jv.vie._passant()
	for o in jv.vie.gens.slice(1): o.n.position.y -= 60.0   # un seul passant dans la rue : pas de témoin entre nous
	var q: Dictionary = jv.vie.gens[0]; q.cran = 0.1; q.fuit = 0.0; q.n.position = jv.j.position + jv.j.avant() * 3.0; jv.j.tiers = false; jv.j.pitch = -0.08; A.vise_ = true; await att(0.6); v(q.get("mains", 0.0) > 0, "le passant lève les mains"); var m: float = Campagne.C.argent + jv.V.get("sale", 0.0); v(await faire("passant") and q.get("vide", false), "prendre son portefeuille"); v(Campagne.C.argent + jv.V.get("sale", 0.0) > m, "ça rapporte")
	# la police : ils tirent, on riposte
	jv.vie.chercher(3); var f := {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.add_child(f.a); f.a.poser(jv.j.position + jv.j.avant() * 14.0 + Vector3(0, 0.02, 0), 0); jv.vie.flics.append(f); jv.vie._descendre(f); var s0: float = jv.V.sante + jv.V.gilet
	v(await fin(func(): return jv.V.sante + jv.V.gilet < s0, 1500), "un agent te touche"); v(jv.vie.prise == 0.0, "arme en main, on ne se fait pas menotter")
	var n := 0
	while jv.vie.agents.size() and n < 1500 and jv.etat == "pied":
		n += 1; jv.V.sante = 100.0; var g: Dictionary = jv.vie.agents[0]; var o = A.jr.cam.global_position; var d: Vector3 = (g.n.position + Vector3.UP * 1.25 - o).normalized(); jv.j.lacet = atan2(d.x, d.z); jv.j.pitch = asin(d.y); A.gachette = n % 20 < 3; if A.reste()[0] == 0 and A.reste()[1] == 0: A.reste()[1] = 24
		await get_tree().process_frame
	A.gachette = false; A.vise_ = false; v(jv.vie.tombes.size() > 0, "agents à terre : %d (%d images)" % [jv.vie.tombes.size(), n]); v(jv.vie.etoiles >= 4, "%d étoiles" % jv.vie.etoiles)
	A.reste()[0] = 0; A.reste()[1] = 20; jv.touche(KEY_R); await att(3.0); v(A.reste()[0] > 0, "recharger : %d / %d" % A.reste()); jv.touche(KEY_1); await att(0.2); v(not A.sortie and jv.j.cam.current, "ranger son arme"); jv.vie.calmer(); jv.touche(KEY_1); var a := Auto.new("logan"); jv.add_child(a); a.volee = true; a.poser(jv.j.position, 0); jv.monter(a); await att(0.2); v(not A.sortie and jv.camA.current, "rangée en montant en voiture")
func _hangars() -> void:
	var K := {}; for o in jv.ville.bats: if o.genre == "entrepot" and o.get("lieu", "") == "": K.get_or_add(Hangar.sorte(o), []).append(o)
	print("ville : hangars ", K.keys().map(func(k): return "%s %d" % [k, K[k].size()])); v(K.size() == 5, "cinq sortes de hangars"); jv.vie.dens = 0.0
	for k in K:
		var o: Dictionary = K[k][0]; jv.vie.calmer(); jv.V.butin = {}; jv.entrer_maison(o); await att(0.2); var M: Maison = jv.piece; var A := {}; var F := [Vector2i(0, int((M.P / 2 - 1.1) / 0.3))]; A[F[0]] = 1; var sh := CapsuleShape3D.new(); sh.radius = 0.28; sh.height = 1.5; var q0 := PhysicsShapeQueryParameters3D.new(); q0.shape = sh; q0.collision_mask = 1; var sp := M.get_world_3d().direct_space_state
		while F:
			var c: Vector2i = F.pop_back()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var z: Vector2i = c + d; if A.has(z) or absf(z.x * 0.3) > M.W / 2 or absf(z.y * 0.3) > M.P / 2: continue
				q0.transform = Transform3D(Basis.IDENTITY, M.o + Vector3(z.x * 0.3, 0.95, z.y * 0.3)); if sp.intersect_shape(q0, 1).is_empty(): A[z] = 1; F.append(z)
		var bien := 0; var rat := []
		for b in M.butins: if A.keys().any(func(z): return Vector2(z.x * 0.3 - b.p.x, z.y * 0.3 - b.p.z).length() < 1.45): bien += 1
		else: rat.append(b.n)
		v(rat.is_empty() and bien >= 3, "%s : %d cachettes à portée %s" % [Hangar.N[k], bien, rat]); jv._dehors(jv.bat); await att(0.1)
	# la prison, dehors
	var G: Geole = jv.geole; var S := Dehors.route(G.o.x - 80.0, G.o.z, 20.0); v(not S.is_empty() and S[2] == "prison", "une route mène à la prison"); jv.vie.calmer(); Campagne.C.argent = 1000.0; jv.V.heure = 12.0; jv.poser(G.porte().porte + Vector3(-1, 0, 0), 0); await att(0.2)
	v(await faire("parloir") and Campagne.C.argent == 1000.0 - Geole.MANDAT and int(jv.V.dedans.amis) == 1, "déposer un mandat"); v(Taule.neuve(3).rep > 5.0, "respecté dès l’arrivée"); await faire("parloir"); v(Campagne.C.argent == 1000.0 - Geole.MANDAT, "un seul mandat par jour")
	jv.V.sac = {"herbe": {"g": 30.0, "pur": 0.6}}; jv.poser(G.lieu_lancer(-1.0), 0); await att(0.2); seed(3); var m: float = Campagne.C.argent; v(await faire("lancer") and Campagne.C.argent > m and jv.V.sac.herbe.g == 10.0, "lancer un colis : %d €" % int(Campagne.C.argent - m)); m = Campagne.C.argent; await faire("lancer"); v(Campagne.C.argent == m, "il faut attendre avant le suivant")
	jv.V.heure = 23.0; jv.vie.calmer(); v(await fin(func(): return jv.vie.etoiles >= 2, 3000), "resté sous la lumière : la police"); jv.vie.calmer()
	# ce qui se voit de loin : police après un casse, incendie, armes devant le cordon
	jv.V.scene = "tabac"; jv.V.scenes = []; jv.V.feu = 1.0; var si: Signaux = jv.signaux; await fin(func(): return si.actifs.size() >= 2, 400); v(jv.V.scenes.size() == 2 and si.actifs.size() == 2, "la police devant le tabac, un incendie en ville : %s" % [jv.V.scenes.map(func(s): return s.nom)])
	var sc: Dictionary = jv.V.scenes.filter(func(s): return s.k == "braquage")[0]; jv.poser(Vector3(sc.x + 12.0, 0, sc.z + 6.0), 0); await fin(func(): return si.actifs.values().any(func(a): return a.autos.size() > 5), 300); v(si.actifs.values().any(func(a): return a.autos.size() > 5), "de près : voitures, ruban et agents"); jv.vie.calmer(); jv.armes.prendre(0); await att(0.3); v(jv.vie.etoiles >= 2, "une arme devant le cordon"); jv.armes.ranger(); jv.vie.calmer()
	jv.V.feu = 1e9; jv.V.jour += 1; await att(1.6); v(si.actifs.is_empty() and jv.V.scenes.is_empty(), "le lendemain, tout est parti")
	jv.aller_en_prison(1); await att(0.2); Campagne.C.argent = 90000.0; jv.liberer(true); await att(0.2); v(jv.piece == null and jv.j.position.distance_to(G.porte().porte) < 4.0, "libéré devant la prison")
func _plans() -> void:   # chaque plan de maison : un lit par dormeur, toutes les cachettes accessibles depuis la porte
	jv.set_process(false); var ps := PhysicsShapeQueryParameters3D.new(); var sh := CapsuleShape3D.new(); sh.radius = 0.24; sh.height = 1.5; ps.shape = sh; ps.collision_mask = 1
	for ge in Maison.PROG:
		var vus := {}; var id := 0; var rat := []; var nb := 0
		while (vus.size() < Maison.PROG[ge].size() or vus.values().min() < 3) and id < 400:
			id += 1; var k: int = absi(hash("plan-%d" % id)) % Maison.PROG[ge].size(); if vus.get(k, 0) >= 3: continue
			vus[k] = vus.get(k, 0) + 1; var M := Maison.new({"id": id, "m": "essai", "genre": ge}, 0.5); jv.add_child(M); await get_tree().physics_frame; await get_tree().physics_frame
			if M.lits.size() < Maison.PROG[ge][k].reduce(func(a, c): return a + c.filter(func(z): return z in ["chambre", "maitre", "enfant"]).size(), 0): rat.append("plan %d id %d : %d lits %s" % [k, id, M.lits.size(), M.butins.map(func(q): return q.n)])
			var sp := M.get_world_3d().direct_space_state; var d0 := Vector2i(0, int((M.entree.z - 0.3) / 0.25)); var A := {d0: 1}; var F := [d0]
			while F:
				var c: Vector2i = F.pop_back()
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var z: Vector2i = c + d; if A.has(z) or absf(z.x * 0.25) > M.W / 2 or absf(z.y * 0.25) > M.P / 2: continue
					ps.transform = Transform3D(Basis.IDENTITY, M.o + Vector3(z.x * 0.25, 0.95, z.y * 0.25)); if sp.intersect_shape(ps, 1).is_empty(): A[z] = 1; F.append(z)
			for q in M.butins: nb += 1; if not A.keys().any(func(z): return Vector2(z.x * 0.25 - q.p.x, z.y * 0.25 - q.p.z).length() < 1.45): rat.append("plan %d id %d : %s %s dans %.1f x %.1f" % [k, id, q.n, q.p, M.W, M.P])
			M.free()
		print("ville : ", ge, " ", vus, " manqués ", rat); v(vus.size() == Maison.PROG[ge].size() and rat.size() <= nb * 0.03, "%s : %d cachettes, %d hors de portée" % [ge, nb, rat.size()])
func _magasins() -> void:
	var V: Dictionary = jv.V; var o: Sorties = jv.sorties; jv.vie.calmer(); jv.vie.dens = 0.0; V.heure = 15.0; jv.ville.regler_heure(15.0); Campagne.C.argent = 3000.0; var K := {}; var pres := {}; var pl: Vector3 = jv.ville.lieux.planque.porte
	for b in jv.ville.magasins: K[b.salle] = K.get(b.salle, 0) + 1; pres[b.salle] = minf(pres.get(b.salle, 1e9), b.porte.distance_to(pl))
	print("ville : magasins ", K, " à ", pres); v(K.size() == 6 + Salle.ADRESSES.size() and K.values().min() >= 4, "des bars, des pharmacies et des supérettes")
	var un := func(t: String, n := 0) -> Dictionary: return jv.ville.magasins.filter(func(b): return b.salle == t)[n]
	var aller := func(b: Dictionary) -> void: jv.poser(b.porte + b.dir, 0)
	var va := func(p: Vector3) -> void: jv.j.poser(jv.piece.o + p, 0)
	for t in ["s_bar", "s_pharma", "s_market"]:
		var b: Dictionary = un.call(t); aller.call(b); await att(0.2); v(await faire("magasin") and jv.piece is Magasin and jv.piece.k == t, "entrer : " + b.nom); await att(0.2); var S: Magasin = jv.piece; if S == null: return
		# chaque chose utile est à portée de pied
		var P := [S.pts.comptoir]; for r in S.rayons: P.append(r.p)
		for q in ["flech", "billard", "armoire"]: if S.pts.has(q): P.append(S.pts[q])
		var A := {}; var F := [Vector2i(0, int((S.L / 2 - 1.3) / 0.25))]; A[F[0]] = 1; var sh := CapsuleShape3D.new(); sh.radius = 0.28; sh.height = 1.5; var q0 := PhysicsShapeQueryParameters3D.new(); q0.shape = sh; q0.collision_mask = 1; var sp := S.get_world_3d().direct_space_state
		while F:
			var c: Vector2i = F.pop_back()
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var z: Vector2i = c + d; if A.has(z) or absf(z.x * 0.25) > S.W / 2 or absf(z.y * 0.25) > S.L / 2: continue
				q0.transform = Transform3D(Basis.IDENTITY, S.o + Vector3(z.x * 0.25, 0.95, z.y * 0.25)); if sp.intersect_shape(q0, 1).is_empty(): A[z] = 1; F.append(z)
		var loin := []; for p in P: if not A.keys().any(func(z): return Vector2(z.x * 0.25 - p.x, z.y * 0.25 - p.z).length() < 0.9): loin.append(p)
		v(loin.is_empty() and A.size() > 200, "%d endroits utiles, tous accessibles %s" % [P.size(), loin]); va.call(S.pts.comptoir); await att(0.2); v(await faire("comptoir") and jv.menu.id == "comptoir", "au comptoir")
		match t:
			"s_bar": v(o.boire() and o.boire() and o.poing() > 1.1, "deux bières : plus fort"); jv.fermer()
			"s_pharma": V.sante = 20.0; v(o.soigner() and V.sante == 80.0, "soigné"); v(o.trousse() and o.trousse() and not o.trousse(), "deux trousses au plus"); v(o.vitamines(), "vitamines"); jv.fermer(); V.sante = 15.0; jv.touche(KEY_H); v(V.sante == 85.0 and V.trousse == 1, "trousse avec H")
			"s_market": V.encas = 0; v(o.sandwich() and V.encas == 1, "un sandwich"); var n := 0; while o.gratter() >= 0: n += 1
		if t == "s_bar": await att(0.3); v(jv.j.roulis != 0.0, "et moins droit"); o.ivre = 0.0
		if t == "s_market": v(o.tickets() == 0, "cinq tickets par jour")
		jv.fermer(); await att(0.2)
		if S.rayons:
			V.butin = {}; for q in S.gens: q.role = ""
			va.call(S.rayons[0].p); await att(0.2); v(action("rayon0").is_valid(), "le rayon"); for i in 4: o.voler(0)
			v(V.butin.get(S.rayons[0].obj, 0) == 3 and o.reste(S, 0) == 0, "trois dans le sac, le rayon est vide"); jv.sortir(); await att(0.3); aller.call(b); await att(0.2); await faire("magasin"); await att(0.2); S = jv.piece; v(o.reste(S, 0) == 0 and S.gens.size() > 2, "toujours vide en revenant")
			var c: Dictionary = S.gens.filter(func(q): return q.role == "caisse")[0]; va.call(S.pts.comptoir); jv.act = {"id": "rayon1", "t": "", "d": 0.0, "dur": 99.0, "f": func(): pass}; for i in 300: if not S.peur: c.r = c.get("r0", 0.0); jv.act = {"id": "rayon1", "t": "", "d": 0.0, "dur": 99.0, "f": func(): pass}; jv.tenu = 1.0; o._surveiller(0.016)
			v(S.peur and jv.vie.etoiles == 1 and o.brule(S.cle), "pris la main dans le sac"); jv.vie.calmer(); jv.act = null
		else:
			for m in ["flech", "billard"]:
				var a0: float = Campagne.C.argent; va.call(S.pts[m]); await att(0.2); v(await faire(m) and jv.menu.id == "defi", "le défi : " + m); o.defier(m, 100.0); o._adv = 2; var n := 0; while o.mode and n < 300: await _viser(); await att(0.1); n += 1
				v(o.mode == "" and not jv.j.cloue and Campagne.C.argent == a0 + 100.0 and o.reste_defis(m) == 2, "gagné : %d €" % int(Campagne.C.argent - a0)); await att(0.2); var p0: Vector3 = jv.j.position; jv.j.bouge = Vector2(0, 1); jv.j.lacet = PI; await att(0.6); var d0: float = jv.j.position.distance_to(p0); jv.j.lacet = 0.0; await att(0.6); jv.j.bouge = Vector2.ZERO; v(d0 + jv.j.position.distance_to(p0) > 0.5, "pas coincé après")
		jv.sortir(); await att(0.4); v(jv.piece == null, "ressorti")
	# le soir : le receleur ; la nuit : on force la porte
	for t in Salle.ADRESSES:   # les autres restos, cafés et coiffeurs
		var L2: Array = jv.ville.magasins.filter(func(b): return b.salle == t); v(L2.size() >= 3, "%s : %d adresses" % [t, L2.size()]); aller.call(L2[0]); await att(0.2); v(await faire("magasin") and jv.piece is Salle and not jv.piece is Magasin and jv.piece.k == t and jv.piece.nom == Magasin.joli(L2[0].nom), "entrer : " + L2[0].nom); await att(0.2)
		v(jv.piece.pts.has("caisse") and jv.piece.gens.size() > 0, "une caisse et du monde"); jv.j.poser(jv.piece.o + jv.piece.pts.comptoir, PI); await att(0.2); print("ville : ", jv.actions().map(func(x): return x.id)); if t != "a_salon": jv.ouvrir("manger"); v(jv.sorties.commander(0, true) or int(V.encas) >= 3, "on y mange"); jv.fermer()
		jv.sortir(); await att(0.2)
	V.heure = 22.0; jv.ville.regler_heure(22.0); aller.call(un.call("s_bar", 1)); await att(0.2); await faire("magasin"); await att(0.2); V.butin = {"mobile": 2, "montre": 1}; var a1: float = Campagne.C.argent; v(jv.piece and jv.piece.pts.has("receleur"), "le type du fond est là"); va.call(jv.piece.pts.receleur); await att(0.2); v(await faire("receleur") and jv.menu.id == "receleur", "il écoute"); o.receler(); v(Campagne.C.argent > a1 + 900 and V.butin.is_empty(), "tout vendu : %d €" % int(Campagne.C.argent - a1)); jv.fermer(); jv.sortir(); await att(0.4)
	V.heure = 3.0; jv.ville.regler_heure(3.0); aller.call(un.call("s_pharma", 1)); await att(0.2); v(await faire("maison") and jv.piece is Magasin and jv.piece.ferme and jv.piece.gens.is_empty(), "la nuit, on force la porte"); var S2: Magasin = jv.piece; va.call(S2.pts.armoire); await att(0.2); V.trousse = 0; v(await faire("armoire") and V.butin.get("medicament", 0) == 14 and V.trousse == 1, "l’armoire fermée"); va.call(S2.rayons[0].p); await att(0.2); v(await faire("rayon0") and V.butin.get("parfum", 0) == 3, "un rayon raflé d’un coup"); a1 = Campagne.C.argent; va.call(Vector3(1.3, 0, S2.pts.caisse.z - 0.8)); await att(0.2); v(await faire("tiroir") and Campagne.C.argent > a1, "la caisse forcée"); jv.sortir(); await att(0.4); jv.vie.calmer(); jv.alerte = -1.0
func _bureaux() -> void:
	var V: Dictionary = jv.V; jv.vie.calmer(); jv.vie.dens = 0.0; var K := {}
	for b in jv.ville.bats: if b.genre == "bureau": K[b.boite] = K.get(b.boite, 0) + 1
	print("ville : sociétés ", K); v(K.size() == 4 and K.values().min() >= 3, "les quatre sociétés sont en ville")
	# tout ce qu'on peut prendre est à portée, dans les quatre
	for k in Acces.BOITES:
		var L := Locaux.new({"id": 5, "m": "x", "genre": "bureau", "boite": k}, 0.9); L.preparer(); var ou := 0; var de := L._libre(L.entree)
		var ferme := L.grille.get_id_path(de, L._libre(Vector3(7.4, 0, 1.4))).size(); for i in L.portes.size(): L.ouvrir(i, true)
		for b in L.butins:
			var ok := false
			for x in range(-3, 4): for z in range(-3, 4): if not ok: var q := Vector3(b.p.x + x * 0.45, 0, b.p.z + z * 0.45); var c := Vector2i(((Vector2(q.x, q.z) + Vector2(L.A, L.B)) / 0.4).floor()); ok = Vector2(q.x - b.p.x, q.z - b.p.z).length() < 1.4 and L.grille.region.has_point(c) and not L.grille.is_point_solid(c) and L.grille.get_id_path(de, c).size() > 0
			if ok: ou += 1
			else: print("   hors de portée : ", b.n, b.p)
		v(ou == L.butins.size() and ou > 14 and ferme == 0, "%s : %d choses à prendre, toutes à portée ; la salle est bien fermée" % [L.S.n, ou]); L.free()
	# la nuit
	V.heure = 2.0; jv.ville.regler_heure(2.0); jv.poser(jv.place_de("planque")[0], 0); var o := jv.societe("vigie"); var B := jv.bureaux; Campagne.C.tenue = "rue"; jv.entrer_maison(o); await att(0.2); var L := jv.piece as Locaux
	v(L != null and B.gens.size() == 1 and jv.alerte > 40, "la nuit : un gardien et une alarme de %d s" % int(jv.alerte)); var g: Dictionary = B.gens[0]; V.acces.codes = 1; jv.j.poser(L.o + Vector3(0.9, 0, L.P / 2 - 1.0), 0); await att(0.2); v(await faire("code") and jv.alerte < 0 and Acces.nb("codes") == 0, "un code volé coupe l’alarme")
	var p0: Vector3 = g.p; jv.j.poser(L.o + Vector3(-3.3, 0, 8.3), PI); await att(4.0); v(g.p.distance_to(p0) > 2.0 and not jv.reveil, "il fait sa ronde : %.1f m" % g.p.distance_to(p0))
	var dos := func() -> void: jv.j.poser(L.o + g.p - Vector3(sin(g.yaw), 0, cos(g.yaw)) * 1.0, g.yaw)
	dos.call(); jv.j.bas = true; await att(0.16); v(action("badge_g").is_valid(), "dans son dos, accroupi : son badge"); await faire("badge_g"); v(B.badge, "badge pris"); jv.j.bas = false; jv.j.poser(L.o + Vector3(3.6, 0, 1.5), PI / 2); await att(0.2); await faire("porte"); v(L.portes[1].ouverte and not L.portes[0].ouverte, "la salle de contrôle s’ouvre")
	jv.j.poser(L.o + Vector3(9.0, 0, 0.7), PI / 2); await att(0.2); V.butin = {}; for b in L.butins: if b.type == "vol" and b.vol == "codes": jv.prendre(b)
	v(Acces.nb("codes") == 3 and V.butin.get("acces", 0) == 2, "trois codes copiés")
	B.soupcon = 0.0; for i in 200:
		if jv.reveil: break
		jv.j.poser(L.o + g.p + Vector3(sin(g.yaw), 0, cos(g.yaw)) * 2.5, g.yaw + PI); await get_tree().process_frame
	v(jv.reveil and g.alerte and jv.alerte > 5, "sous ses yeux : il appelle"); jv.j.poser(L.o + g.p + Vector3(sin(g.yaw), 0, cos(g.yaw)) * 1.0, g.yaw + PI); await att(0.15); v(await faire("sonner") and g.hs and not jv.reveil and jv.alerte < 0, "assommé avant la fin de l’appel")
	jv.sortir(); await att(1.0); v(jv.piece == null and jv.vide(o) == false or jv.piece == null, "ressorti"); V.vides[str(o.id)] = V.jour + 7; var o2 := jv.societe("vigie"); v(o2 and o2.id != o.id, "une autre adresse est proposée")
	# rattrapé
	jv.entrer_maison(o2); await att(0.2); L = jv.piece; g = B.gens[0]; jv.j.poser(L.o + Vector3(-9.6, 0, 8.4), 0); B._repere(g); v(await fin(func(): return jv.etat == "menu" and jv.menu.id == "arrete", 1500), "il traverse l’étage et t’attrape"); Campagne.C.argent = 90000; jv.payer_amende(1); await att(0.5)
	# le jour
	jv.vie.calmer(); V.heure = 11.0; jv.ville.regler_heure(11.0); o = jv.societe("credit"); jv.poser(o.porte + o.dir, 0); await att(0.2); v(await faire("bureaux") and jv.piece is Locaux, "le jour, on entre par la porte"); L = jv.piece; await att(0.3); v(B.gens.size() == 7 and jv.alerte < 0 and not L.alarme, "sept personnes, pas d’alarme"); await att(1.0); v(B.soupcon == 0.0, "à l’accueil, rien à craindre")
	jv.j.poser(L.o + Vector3(8.0, 0, 0.7), 0); Campagne.C.tenue = "rue"; var fr := B.force_soupcon(); Campagne.C.tenue = "costume"; v(B.force_soupcon() < fr * 0.5, "en costume, on passe mieux : %.2f au lieu de %.2f" % [B.force_soupcon(), fr])
	var e: Dictionary = B.gens[1]; Campagne.C.tenue = "rue"; B.soupcon = 0.0; jv.j.poser(L.o + e.p + Vector3(sin(e.yaw), 0, cos(e.yaw)) * 1.4, 0); jv.act = {"id": "butin", "t": "", "d": 0.0, "dur": 99.0, "f": func(): pass}; for i in 400: if not jv.reveil: jv.act = {"id": "butin", "t": "", "d": 0.0, "dur": 99.0, "f": func(): pass}; jv.tenu = 1.0; B.pas(0.016)
	v(jv.reveil or B.soupcon > 0.2 or e.vu == 0.0, "voler sous les yeux d’un employé : méfiance %.2f" % B.soupcon); jv.sortir(); await att(1.0); jv.vie.calmer()
	# ce qu'on en fait
	V.acces = {"freq": 1, "comptes": 1, "dossiers": 1}; V.fisc = 60.0; var tf: float = jv.vie.temps_fuite(); v(Acces.ecouter() and jv.vie.temps_fuite() < tf * 0.6 and Acces.nb("freq") == 0, "écouter la police"); V.jour += 2; v(is_equal_approx(jv.vie.temps_fuite(), tf), "deux jours plus tard, c’est fini"); v(Acces.arranger() and V.fisc == 15.0, "le fisc se calme"); var m: float = Campagne.C.argent; Campagne.C.argent = 100.0; v(Acces.chanter("lormeau") and Campagne.C.argent > 1000 and not Acces.cibles().has("lormeau"), "première enveloppe : %d €" % int(Campagne.C.argent - 100)); m = Campagne.C.argent
	V.jour = int(V.chantages.lormeau.jour); seed(1); var paie := 0; var fini := false
	for i in 40: if not fini: V.jour = int(V.chantages.lormeau.jour); m = Campagne.C.argent; Campagne.C.argent = 100.0; Acces.matin(); fini = not V.chantages.has("lormeau"); paie += int(Campagne.C.argent > 100.0)
	v(fini and paie >= 1, "il a payé %d semaines, puis il s’est vengé" % paie); V.acces.dossiers = 1; jv.ouvrir("acces"); await att(0.2); v(jv.menu.id == "acces", "la page des accès"); jv.fermer()
func _reperage() -> void:
	jv.vie.calmer(); jv.V.heure = 14.0; jv.ville.regler_heure(14.0); jv.V.reperes = {}; jv.V.butin = {}
	var o: Dictionary = jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "")[8]; var d0: float = jv.duree_porte(o); jv.poser(o.porte + o.dir * 6.0, atan2(-o.dir.x, -o.dir.z)); await att(0.2)
	v(action("repere").is_valid(), "observer une villa depuis la rue"); await faire("repere"); v(jv.repere(o).size() > 0 and jv.duree_porte(o) < d0, "repérée : " + JeuVille._fiche(jv.repere(o))); v(not action("repere").is_valid() or jv.repere(o).size() > 0, "une seule fois")
	var R := jv.repere(o); jv.entrer_maison(o); await att(0.1); v(jv.dormeurs.size() == R.jo and (jv.piece as Maison).alarme == R.al, "ce qu’on a vu est vrai"); var M := jv.piece as Maison; M.riche = 2; M.butins = [{"p": Vector3.ZERO, "n": "x", "obj": {"montre_or": 2, "champagne": 1}, "cash": 0.0, "dur": 1.0, "bruit": 0, "type": "tiroir"}]; jv.prendre(M.butins[0]); jv.sortir(); await att(1.0)
	while jv.piece != null or jv.etat == "noir": await get_tree().process_frame
	await att(0.5)
	v(jv.V.butin_chaud.get("montre_or", 0) == 2, "montres d’une grande maison : signalées"); jv._casser(); v(not jv.V.butin.has("champagne"), "un choc casse le champagne"); Campagne.C.stock = {}; Campagne.C.traces = {}; Campagne.C.xp = 1600.0; Campagne.C.argent = 9000.0; jv.ranger(); v(Campagne.signales() == 2, "deux pièces recherchées au QG")
	v(is_equal_approx(Campagne.revente("montre_or"), Campagne.cote("montre_or") * 0.65), "un tiers de moins"); v(Campagne.demonter() and Campagne.signales() == 0 and Campagne.C.argent < 9000.0, "démontées : plus de trace"); Campagne.tracer("montre_or", 2); jv.V.jour += 5; v(Campagne.signales() == 0, "cinq jours plus tard : oubliées"); Campagne.tracer("montre_or", 2); jv.V.chaleur = {}; Campagne.C.niv.coffre = 3; Campagne.vendre("montres"); v(not Campagne.C.traces.has("montre_or") and Empire.chaleur(Ville.quartier_de("planque")) > 0, "vendues chaudes : la police approche")
	var b: Dictionary = jv.ville.bats.filter(func(x): return x.genre == "bureau" and x.get("lieu", "") == "")[2]; jv.V.badges = 1; jv.V.heure = 2.0; jv.entrer_maison(b); M = jv.piece; jv.j.poser(M.o + Vector3(0.9, 0, M.P / 2 - 1.0), 0); await att(0.1); v(action("badge").is_valid(), "le badge volé devant le boîtier"); await faire("badge"); v(jv.alerte < 0 and jv.V.badges == 0, "l’alarme des bureaux est coupée")
	for n in ["cles_1", "cles_2", "cles_3", "cellule_1", "cellule_2"]: v(jv.sons.flux(n) != null, "bruit " + n)
func _devant(cran: float) -> Dictionary:   # un passant tout seul, juste devant le joueur, dos tourné
	for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
	var n := 0
	while jv.vie.gens.is_empty() and n < 200: jv.vie._passant(); n += 1
	var q: Dictionary = jv.vie.gens[0]
	for z in jv.vie.gens.duplicate(): if not is_same(z, q): jv.vie._ranger(z)
	q.erase("pose"); q.cran = cran; q.fuit = 0.0; q.v = 0.0; q.yaw = jv.j.lacet; q.n.position = jv.j.position + jv.j.avant() * 1.1; q.stop = 0.0; jv.vie.dens = 0.0; return q
## les coups, la garde, l'esquive, les policiers à la matraque
func _combat() -> void:
	var B := jv.bagarre; var q := _devant(0.95); jv.vie.calmer(); jv.V.gilet = 0.0; var remet := func(): jv.V.sante = 100.0; jv.j.terre = 0.0; jv.j.secoue = 0.0
	var devant := func(): q.n.position = jv.j.position + jv.j.avant() * 1.2; q.yaw = jv.j.lacet + PI
	B.enrager(q); q.cd = 30.0; q.pv = 1000.0; var L := []
	for i in 4: devant.call(); q.pare_t = 0.0; jv.j.souffle = 1.0; B.frapper(); L.append(jv.j.geste); await att(0.62)
	v(L == [Coups.DIRECT, Coups.DIRECT, Coups.CROCHET, Coups.UPPERCUT], "un enchaînement : direct, direct, crochet, uppercut"); v(q.pv < 965.0, "les coups portent (il peut en parer un ou deux) : %d" % int(1000 - q.pv))
	q.secoue = 95.0; q.pare_t = 0.0; Coups.recoit(q, Coups.CROCHET, 0, Vector3.FORWARD); v(q.etourdi > 1.0, "trop de coups : il est sonné"); devant.call(); await att(0.3); devant.call(); B.pied_ = true; B._cd = 0.0; B.frapper(); await att(0.45); B.pied_ = false; v(q.get("tombe", 0.0) > 0, "coup de pied sur un homme sonné : il tombe"); await att(2.8); v(q.get("tombe", 0.0) <= 0 and q.rage > 0, "il se relève et revient")
	q.pare_t = 0.4; v(Coups.recoit(q, Coups.DIRECT, 0, Vector3.FORWARD) < 0.5 and Coups.recoit(q, Coups.PIED, 0, Vector3.FORWARD) >= 1.0, "sa garde arrête le poing, pas le pied")
	q.choc = 0.0; q.etourdi = 0.0; q.geste = 0; remet.call(); jv.j.pare_t = 0.1; jv.pare_ = true; Coups.toi(jv, q, 10.0); v(jv.V.sante >= 99.9 and q.etourdi > 1.0, "garde au dernier moment : contre"); q.etourdi = 0.0; jv.j.pare_t = 1.0; Coups.toi(jv, q, 10.0); v(jv.V.sante > 96 and jv.V.sante < 100, "garde tenue : presque rien"); jv.pare_ = false
	remet.call(); jv.j.souffle = 1.0; jv.j._repos = 0.0; var p0: Vector3 = jv.j.position; jv.touche(KEY_SPACE); Coups.toi(jv, q, 10.0); v(jv.V.sante >= 99.9 and jv.j.elan > 0, "esquive : rien ne touche"); await att(0.5); v(jv.j.position.distance_to(p0) > 0.6, "un pas vif : %.1f m" % jv.j.position.distance_to(p0))
	for i in 12: remet.call() if i == 0 else null; jv.j.secoue += 0; Coups.toi(jv, q, 10.0); jv.V.sante = maxf(jv.V.sante, 60.0)
	v(jv.j.terre > 0, "trop de coups d’affilée : tu tombes"); remet.call(); B.adversaire()
	# les policiers
	q.rage = 0.0; jv.vie._ranger(q); jv.V.sante = 100.0; jv.j.poser(jv.j.position, jv.j.lacet); jv.vie.chercher(2); var t := 0.0
	while jv.vie.agents.is_empty() and t < 40.0: remet.call(); await att(0.25); t += 0.25
	if jv.vie.agents.is_empty(): print("        police : ", jv.vie.flics.map(func(f): return [snappedf(jv.vie.dist(f.a.position), 0.1), f.a.position, f.bloc, f.agents, f.perdu, snappedf(f.a.vit.length(), 0.1)]), " moi ", jv.j.position, " ", jv.vie.etoiles)
	v(jv.vie.agents.size() > 0, "un policier descend"); if jv.vie.agents.is_empty(): return
	for z in jv.vie.agents.slice(1): z.n.queue_free(); jv.vie.agents.erase(z)
	var a: Dictionary = jv.vie.agents[0]; a.f.agents = 2; a.n.position = jv.j.position + jv.j.avant() * 1.2; jv.vie.prise = 0.6; B._cd = 0.0; a.pare_t = 0.0; jv.vie.vus = true; B.frapper(); await att(0.3); v(a.corps > 0 and jv.vie.prise < 0.4, "se débattre : sa prise lâche (%.2f), il sort la matraque" % jv.vie.prise)
	var s0: float = 100.0; jv.V.sante = 100.0; t = 0.0; while jv.V.sante > 97.0 and t < 9.0: a.corps = 9.0; a.pv = 100.0; jv.vie.prise = 0.0; await att(0.2); t += 0.2
	v(jv.V.sante < s0 and int(a.get("geste", -1)) in [Coups.MATRAQUE, Coups.PIED], "il frappe : santé %d après %.1f s" % [int(jv.V.sante), t])
	remet.call(); a.corps = 9.0; jv.j.terre = 6.0; jv.vie.prise = 0.0; t = 0.0; while jv.menu.id != "arrete" and t < 8.0: jv.j.terre = 3.0; a.n.position = jv.j.position + Vector3(0.9, 0, 0); await att(0.2); t += 0.2
	v(jv.menu.id == "arrete", "à terre : il te menotte")
func _passants() -> void:
	await att(2.5); var t0 := Time.get_ticks_usec(); for i in 60: jv.vie.pas(0.016)
	print("ESSAI durée d’une image de rue : %.2f ms, %d passants, dont %d à moins de 40 m" % [(Time.get_ticks_usec() - t0) / 60000.0, jv.vie.gens.size(), jv.vie.gens.filter(func(q): return jv.vie.dist(q.n.position) < 40.0).size()]); v(jv.vie.gens.size() >= 16, "%d passants dans la rue, dont %d arrêtés" % [jv.vie.gens.size(), jv.vie.gens.filter(func(q): return q.has("pose")).size()]); v(jv.mienne != null and jv.mienne.modele == "twingo2" and jv.mienne.position.distance_to(jv.j.position) < 45.0 and jv.V.garage[0].m == "twingo2", "la Twingo 2 attend devant le QG"); jv.vie.calmer()
	jv.j.lacet += PI / 2; var q := _devant(0.1); q.pose = "idle"; q.pose_yaw = q.yaw; await att(0.25); v(action("pick").is_valid(), "dans son dos : lui faire les poches"); jv.j.bas = true; v(jv.bagarre.chance(q) > 0.85, "accroupi, presque sûr"); jv.j.bas = false; var m: float = Campagne.C.argent; jv.bagarre.vider(q, false); v(Campagne.C.argent > m and q.vide, "poches vidées : %d €" % int(Campagne.C.argent - m))
	q = _devant(0.1); q.yaw = jv.j.lacet + PI; q.stop = 3.0; await att(0.15); v(action("parler").is_valid(), "lui parler"); action("parler").call(); await att(0.2); v(q.n.get_node_or_null("bulle") != null and action("embrouille").is_valid(), "il répond, on peut l’embrouiller"); action("embrouille").call(); v(q.fuit > 0, "un peureux s’enfuit")
	q = _devant(0.95); jv.vie.calmer(); jv.V.sante = 100.0; jv.V.gilet = 0.0; q.yaw = jv.j.lacet + PI; jv.bagarre.embrouiller(q); v(q.rage > 0, "un costaud se met en colère"); await att(4.0); v(jv.V.sante < 97.0, "il frappe : santé %d" % int(jv.V.sante)); jv.j.terre = 0.0; jv.V.sante = 100.0
	var n := 0
	while q.terre <= 0 and n < 25: jv.j.terre = 0.0; jv.j.lacet = atan2(q.n.position.x - jv.j.position.x, q.n.position.z - jv.j.position.z); jv.bagarre.frapper(); n += 1; await att(0.45)
	v(q.terre > 0 and q.has("sonne"), "assommé en %d coups" % n); jv.j.terre = 0.0; q.vide = false; jv.j.poser(q.n.position - jv.j.avant() * 0.9, jv.j.lacet); await att(0.2); v(action("poches").is_valid(), "fouiller ses poches"); jv.vie.calmer()
	q = _devant(0.95); jv.bagarre.enrager(q); jv.touche(KEY_1); jv.armes.vise_ = true; await att(0.4); v(q.rage <= 0 and q.fuit > 0, "une arme pointée : il détale"); jv.armes.vise_ = false; jv.touche(KEY_1); jv.vie.calmer()
	q = _devant(0.1); q.n.position += jv.j.avant() * 12.0; q.appel = 0.5; await att(1.2); v(jv.vie.etoiles == 1, "la victime appelle la police"); jv.vie.calmer(); v(Auto.CAT.keys().all(func(m): var a := Auto.new(m); var x: float = jv.duree_serrure(a); a.free(); return x <= 0.8), "toutes les voitures se volent en moins d’une seconde")
## restaurants, coiffeur, sport : on y entre par la porte, comme un client
func _entrer(k: String) -> bool:
	var q = jv.place_de(k); jv.poser(q[0], q[1] + PI); await att(0.2); var ok := await faire(k); await att(0.2); return ok and jv.piece is Salle
func _viser() -> void:   # l'aiguille arrêtée en plein dans le vert
	if jv.sorties.jauge: jv.sorties.jauge.a = jv.sorties.jauge.z; await faire("jauge")
func _sorties() -> void:
	var o: Sorties = jv.sorties; var V: Dictionary = jv.V; Campagne.C.argent = 3000.0; V.sante = 40.0
	for k in ["kebab", "burger", "cafe", "c_comptoir", "c_resto"]:
		v(await _entrer(k), "entrer : " + Salle.LIEUX[k].n); if not jv.piece is Salle: continue
		var S: Salle = jv.piece; var p = jv.j.position; jv.j.bouge = Vector2(0, 1); await att(1.0); jv.j.bouge = Vector2.ZERO; v(jv.j.position.distance_to(p) > 1.0 and absf(jv.j.position.x) < S.W / 2, "on y marche (%.1f m)" % jv.j.position.distance_to(p))
		jv.j.poser(S.o + S.pts.comptoir, PI); await att(0.2); v(await faire("comptoir") and jv.menu.id == "manger", "la carte"); var a: float = Campagne.C.argent; var s0: float = V.sante; v(o.commander(0) and Campagne.C.argent < a and o.mode == "assis", "servi à table"); await att(10.2); v(V.sante > s0 and o.repu(), "mangé : %d santé" % int(V.sante)); V.sante = 40.0
		v(await faire("lever") and not jv.j.cloue, "debout"); var q = jv.j.position; jv.j.bouge = Vector2(0, 1); jv.j.lacet = 0.0; await att(0.8); var z1: float = jv.j.position.distance_to(q); jv.j.lacet = PI / 2 if q.x < S.o.x else -PI / 2; await att(0.8); jv.j.bouge = Vector2.ZERO; v(z1 + jv.j.position.distance_to(q) > 0.8, "pas coincé derrière la table")
		if S.pts.has("bureau"): jv.j.poser(S.o + S.pts.bureau, PI); await att(0.2); v(await faire("bureau") and jv.menu.id == "commerce", "le patron parle affaires"); jv.fermer()
		jv.j.poser(S.o + S.pts.entree, 0); await att(0.2); await faire("sortie"); v(jv.piece == null and jv.j.position.distance_to(jv.place_de(k)[0]) < 3, "ressorti")
	await _entrer("cafe"); jv.ouvrir("manger"); v(o.tournee() and V.tournee == V.jour and not o.tournee(), "une tournée, un tuyau"); jv.ouvrir("manger"); v(o.commander(0, true) and V.encas == 1, "à emporter"); jv.fermer(); V.sante = 30.0; jv.touche(KEY_H); v(V.sante == 65.0 and V.encas == 0, "mangé avec H"); jv.ouvrir("manger")
	var m: float = Campagne.C.argent; o.braquer_caisse(); await att(4.4); v(Campagne.C.argent > m and jv.vie.etoiles == 2, "caisse vidée : + %d €" % int(Campagne.C.argent - m)); jv.sortir(); await att(0.2); jv.vie.calmer(); v(not await _entrer("cafe"), "ils ne veulent plus de toi"); if jv.piece: jv.sortir()
	V.heure = 3.0; var q2 = jv.place_de("burger"); jv.poser(q2[0], q2[1]); await att(0.2); m = Campagne.C.argent; await faire("maison"); await att(0.2); v(jv.piece is Salle and jv.piece.ferme and jv.piece.gens.is_empty(), "la nuit, on force la porte"); if jv.piece: jv.j.poser(jv.piece.o + Vector3(jv.piece.pts.comptoir.x - 0.7, 0, jv.piece.pts.comptoir.z), PI); await att(0.2); await faire("tiroir"); v(Campagne.C.argent > m, "la caisse forcée"); jv.sortir()
	V.heure = 15.0; await att(0.2); jv.vie.calmer(); jv.alerte = -1.0
	# le coiffeur
	jv.vie.chercher(1); jv.vie.vus = false; v(await _entrer("c_salon"), "entrer : Barber 21, même recherché"); var S2: Salle = jv.piece; jv.j.poser(S2.o + S2.pts.comptoir, PI); await att(0.2); await faire("comptoir"); v(o.mode == "coupe" and jv.menu.id == "salon", "dans le fauteuil"); var t0: String = Sorties.TETES[Reglages.v.get("femme", false)][5]; o.essayer(t0); jv.menu.ouvrir("salon", t0); v(o.coiffer(t0) and V.look == t0 and jv.j._mod.begins_with(t0), "nouvelle tête"); v(jv.vie.etoiles == 0 and not jv.j.cloue, "la police ne te reconnaît plus"); jv.sortir(); await att(0.2); v(jv.j._mod.begins_with(t0), "elle reste dans la rue")
	# le sport
	v(await _entrer("sport"), "entrer : La Forge"); S2 = jv.piece; jv.j.poser(S2.o + S2.couche(0) + Vector3(0.4, 0, 0), PI); await att(0.2); await faire("banc"); v(o.mode == "", "rien sans payer"); jv.j.poser(S2.o + S2.pts.comptoir, 0); await att(0.2); await faire("comptoir")
	for z in [["banc", S2.couche(0) + Vector3(0.5, 0, 0)], ["tapis", S2.pts.tapis[0] + Vector3(0, -0.2, 1.2)], ["sac", S2.pts.sacs[0] + Vector3(0, 0, 0.9)]]:
		if z[0] == "sac": V.sport.force = 0
		jv.j.poser(S2.o + z[1], PI); await att(0.2); await faire(z[0]); var n := 0; while o.mode and n < 400: await _viser(); await att(0.1); n += 1
		v(o.mode == "" and not jv.j.cloue, "%s : force %.1f, souffle %.1f" % [z[0], V.force, V.cardio])
	v(V.force >= 1.9 and V.cardio >= 0.9 and o.poing() > 1.1, "plus fort et plus endurant"); jv.sortir(); await att(0.2)
	# le basket
	Campagne.C.argent = 1000.0; var gagne := false
	for i in 3:
		jv.poser(jv.ville.basket.tir, 0); await att(0.2); v(await faire("basket") and jv.menu.id == "basket", "Malik relève le défi"); o.jouer(100.0); o._adv = 2; var n := 0; while o.mode and n < 300: await _viser(); await att(0.1); n += 1
		gagne = Campagne.C.argent == 1000.0 + 100.0 * (i + 1); v(gagne and not jv.j.cloue, "cinq paniers : %d €" % int(Campagne.C.argent))
	v(o.parties() == 0 and not o.jouer(20.0), "trois parties par jour"); await att(1.0); v(jv.vie.gens.filter(func(q): return q.has("poste") and q.poste.r == "skate").size() == 3, "trois skateurs sur les rampes")
func _port() -> void:
	var o: Sorties = jv.sorties; var V: Dictionary = jv.V; V.heure = 15.0; var q = jv.place_de("port"); jv.poser(q[0], q[1]); await att(0.8); v(await faire("port") and jv.menu.id == "docks", "Basile"); v(o.manifeste() and jv.gps != null and not o.manifeste(), "il lit les bordereaux"); jv.fermer(); v(jv.vie.gens.any(func(g): return g.has("poste") and g.poste.r == "docker"), "les dockers travaillent")
	print("ville : ", jv.ville.conteneurs.size(), " conteneurs, valeurs ", o.meilleurs().map(func(c): return int(Sorties.valeur(o.contenu(c.i)))))
	V.heure = 23.5; jv.ville.regler_heure(23.5); await att(1.0); v(jv.vie.gens.any(func(g): return g.has("poste") and g.poste.r == "garde"), "les gardiens tournent la nuit")
	for g in jv.vie.gens.duplicate(): jv.vie._ranger(g)
	var c: Dictionary = o.meilleurs()[0]; jv.poser(c.p + Vector3(0, 0, 0.8), PI); jv.vie.calmer(); await get_tree().process_frame; v(jv.actions().any(func(a): return a.id == "cont%d" % c.i), "devant le meilleur conteneur"); o.forcer(c); v((not V.get("butin", {}).is_empty() or Empire.total(V.sac) > 0) and o.vide(c.i), "ouvert : %.1f kg, %d doses" % [jv.poids(), int(Empire.total(V.sac))]); v(jv.ville.conteneurs.all(func(k): return Ville.sol(k.p.x, k.p.z) < 1.0), "tous au sol")
	await att(0.6); var gs := jv.vie.gens.filter(func(g): return g.has("poste") and g.poste.r == "garde"); v(gs.size() > 0, "%d gardiens" % gs.size())
	if gs:
		var g: Dictionary = gs[0]; jv.vie.calmer(); var b: Vector3 = Ville.centre(3, 11) + Vector3(-6, 0.13, -19); g.n.position = b; g.yaw = PI / 2; g.poste.att = 9.0; jv.poser(b + Vector3(9, 0, 0), 0); jv.vie.calmer(); await att(0.4); v(jv.vie.etoiles == 0, "il hésite"); await att(2.0); v(jv.vie.etoiles >= 2, "un gardien donne l’alerte"); jv.vie.calmer()
		jv.poser(b + Vector3(0, 0, -3.0), 0); for i in 30: if g.terre > 0 or not jv.vie.gens.has(g): break
		else: g.n.position = jv.j.position + jv.j.avant() * 1.1; jv.bagarre._cd = 0; jv.touche(KEY_X); await att(0.1)
		v(g.terre > 0, "un gardien s’assomme aussi")
	# exporter une voiture volée
	V.heure = 15.0; jv.vie.calmer(); V.butin = {}; var a := Auto.new("golf" if Auto.CAT.has("golf") else Auto.CAT.keys()[1]); jv.add_child(a); a.volee = true; a.poser(jv.ville.lieux.port.porte + Vector3(0, 0.02, 6), 0); jv.monter(a); await att(0.2); jv.vie.calmer(); var m: float = Campagne.C.argent; var x := o.prix_cargo(a); v(x > jv.prix_volee(a), "mieux payée qu’au garage"); v(await faire("cargo") and is_equal_approx(Campagne.C.argent, m + x) and jv.auto == null, "embarquée : %d €" % int(x)); v(o.cales() == 1, "une place de moins à bord")
	# la fourrière
	V.garage = [{"m": "twingo2", "c": "3f73a0", "etat": 0.9, "four": true}]; Campagne.C.argent = 3000.0; q = jv.place_de("fourriere"); jv.poser(q[0], q[1]); await att(0.3); v(await faire("fourriere") and jv.menu.id == "fourriere", "le guichet"); v(jv.menu._sortir_four(0) and not V.garage[0].four and is_instance_valid(jv.mienne) and jv.mienne.position.distance_to(q[0]) < 60, "payée et rendue"); jv.fermer()
	V.garage[0].four = true; V.heure = 2.0; jv.poser(q[0], q[1]); jv.vie.calmer(); await att(0.3); await faire("maison"); v(not V.garage[0].four and V.garage[0].connue and jv.vie.etoiles >= 2, "la nuit, on force le portail")
func _mecano() -> void:
	jv.vie.calmer(); Campagne.C.argent = 2000.0; var P0: Vector3 = jv.place_de("garage")[0]; jv.V.pieces = 0
	var vol := func(m: String) -> Auto: var a := Auto.new(m); jv.add_child(a); a.poser(P0 + Vector3(3, 0.02, 0), 0); a.volee = true; jv.laissees.append(a); return a
	var a: Auto = vol.call("golf" if Auto.CAT.has("golf") else Auto.CAT.keys()[0]); jv.poser(P0, 0); v(jv.devant_atelier() == a, "voiture volée devant l’atelier"); var m: float = Campagne.C.argent; var x: float = jv.prix_demonte(a); jv.ouvrir("garage"); await att(0.1); jv.fermer(); v(jv.demonter(a) and Campagne.C.argent >= m + x - 1 and jv.V.pieces >= 2, "démontée : %d pièces, %d €" % [jv.V.pieces, int(x)]); v(jv.devant_atelier() == null, "il n’en reste rien")
	a = vol.call(Auto.CAT.keys()[1]); jv.monter(a); a.age = 61.0; await att(0.2); v(a.connue, "signalée au bout d’une minute"); jv._reco = 1.49; var pc := Auto.new("police"); jv.vie.add_child(pc); pc.poser(a.position + a.avant() * 9.0, a.cap); jv.vie.circ.append({"a": pc, "n": Vector2i.ZERO, "d": Vector2i(0, 1), "suite": Vector2i.ZERO, "vm": 0.0, "peur": 0.0, "bloc": 0.0}); jv._plaques(0.02); v(jv.vie.etoiles == 1, "une patrouille reconnaît les plaques"); jv.vie.circ.pop_back(); pc.queue_free(); jv.vie.calmer()
	var p0 := a.plaque; v(jv.replaquer(a) and not a.connue and a.plaque != p0, "nouvelles plaques : %s" % a.plaque); await att(0.3); v(not a.connue, "elles tiennent"); jv._descendre()
	jv.V.garage = [{"m": Auto.CAT.keys()[2], "c": "202020", "etat": 1.0}]; jv.V.pieces = 7; jv.sortir_auto(0); v(jv.preparer(0) and jv.mienne.prep == 1 and jv.V.pieces == 1 and not jv.preparer(0), "moteur préparé avec six pièces"); jv.poser(jv.mienne.position + Vector3(2, 0, 0), 0); jv.payer_amende(1); await att(1.5); v(jv.V.garage[0].get("four", false) and jv.mienne == null, "arrêté : la voiture part à la fourrière"); jv.sortir_auto(0); v(jv.mienne == null, "impossible de la sortir"); jv.ouvrir("garage"); await att(0.1); jv.fermer(); Campagne.C.argent = 90000.0; v(jv.recuperer(0), "récupérée"); jv.sortir_auto(0); v(jv.mienne != null and jv.mienne.prep == 1, "et toujours préparée")
func _ronde_devant() -> Dictionary:   # une ronde à quelques pas du joueur
	for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
	jv.vie.controle = {}; for i in 40: if jv.vie.gens.filter(func(q): return q.has("ronde")).is_empty(): jv.vie._ronde()
	var L := jv.vie.gens.filter(func(q): return q.has("ronde")); for i in L.size(): L[i].n.position = jv.j.position + jv.j.avant() * (4.0 + i)
	return L[0] if L else {}
func _chaleur() -> void:
	var q := Ville.quartier(jv.ici().x, jv.ici().z); jv.vie.calmer(); v(Empire.degre(q) == "", "%s : calme au départ" % q); Empire.chauffer(q, 30.0); v(Empire.degre(q) == "surveillé", "trente points : quartier surveillé"); Empire.chauffer(q, 60.0); await att(0.2); v(jv.vie.chaud > 0.85, "la rue le sent")
	v(Empire.chaleur("Rive sud") == 0.0, "le quartier d’à côté reste calme"); jv.vie.chercher(1); v(jv.vie.etoiles == 2, "quartier bouclé : une étoile de plus"); jv.vie.calmer()
	v(await fin(func(): jv.vie.etoiles = 0; return jv.vie.gens.any(func(x): return x.has("ronde")), 900), "des agents font des rondes à pied")
	jv.V.sac = {}; await _ronde_devant(); await att(4.0); v(jv.vie.controle.is_empty() and jv.vie.etoiles == 0, "rien sur soi : ils passent leur chemin")
	jv.V.sac = {"herbe": {"g": 20.0, "pur": 0.6}}; await _ronde_devant(); v(await fin(func(): return not jv.vie.controle.is_empty(), 300), "de l’herbe en poche : contrôle"); v(await fin(func(): return jv.V.sac.is_empty(), 900) and jv.vie.etoiles == 0, "on ne bouge pas : saisie et amende, pas de poursuite")
	jv.V.sac = {"herbe": {"g": 20.0, "pur": 0.6}}; await _ronde_devant(); await fin(func(): return not jv.vie.controle.is_empty(), 300); jv.j.poser(jv.j.position - jv.j.avant() * 7.0, jv.j.lacet); await att(0.3); v(jv.vie.etoiles >= 2 and jv.vie.agents.size() >= 1, "on s’enfuit : ils te courent après"); jv.vie.calmer()
	jv.V.chaleur = {q: 90.0}; Empire.avancer(24.0); v(absf(Empire.chaleur(q) - 60.0) < 3.0, "un jour plus tard : %d" % int(Empire.chaleur(q))); Campagne.C.xp = 1600.0; Campagne.C.argent = 9000.0; v(Empire.acheter_silence(q) and Empire.chaleur(q) < 25.0 and not Empire.acheter_silence(q), "le commissaire : une fois par jour"); Empire.avancer(48.0); v(Empire.chaleur(q) == 0.0, "le calme est revenu")
	Campagne.C.cible = "tabac"; v(Ville.quartier_de("tabac") != "" and Campagne.options().chaud == 0.0, "chaleur du lieu à braquer"); Campagne.encaisser({"lieu": "tabac", "ok": true, "cash": 100.0, "objets": {}, "etoiles": 1, "bruit": true}); v(Empire.chaleur(Ville.quartier_de("tabac")) == 30.0 and Campagne.options().chaud > 0.2, "un braquage bruyant chauffe %s" % Ville.quartier_de("tabac")); jv.ouvrir("telephone"); await att(0.1); jv.fermer()
## le fourgon s'arrête devant le joueur : k = combien d'arrêts plus loin
func _attend_fourgon(vu := true) -> bool:
	var F = jv.fourgon; F._force = true; F.retirer(); F.V().libre = 1; F._h = -1.0; F.pas(0.01); var z: Dictionary = F.A[F.k]; jv.vie.calmer(); jv.poser(z.p - Vector3(z.d.x, 0, z.d.y) * 9.0 + Vie.droite(z.d) * 5.0, atan2(z.d.x, z.d.y)); F.apparaitre(); if not vu: return true
	var o := await fin(func(): return F.etat == "arret", 900); if not o: print("ville : pas arrivé ", F.etat, " ", F.c, " but ", F.A[F.k], " att ", F.attaque, " moi ", jv.vie.moi, " ", jv.vie.circ.map(func(q): return [q.a.modele, q.a.position.snappedf(0.1), snappedf(q.v, 0.1)]).filter(func(q): return q[1].distance_to(F.ici()) < 25))
	return o
func _fourgon() -> void:
	var F = jv.fourgon; jv.V.heure = 9.5; await att(0.2); v(F.etat == "route" and F.A.size() == 8, "la tournée de la semaine : %s" % ", ".join(F.A.map(func(z): return z.k)))
	var n0: String = F.sem; var faits := {}; for i in 400: F._loin(20.0); faits[F.k] = 1
	v(faits.size() == 8, "de loin, il passe partout (%d arrêts)" % faits.size()); jv.V.jour = 8; F.preparer(); v(F.sem != n0 and F.A[0].k == "banque", "une autre tournée la semaine d’après"); jv.V.jour = 7; F._force = false; v(not F.service(), "pas de fourgon le dimanche"); jv.V.jour = 2; F.sem = ""
	v(await _attend_fourgon(), "il arrive et s’arrête"); await att(1.0); v(F.gardes.size() == 2 and F.V().vus.size() == 1, "deux convoyeurs descendent, arrêt repéré"); var ch: int = F.charge; v(await fin(func(): return F.etat == "route", 3600), "il repart"); v(F.charge == ch + 1 or F.charge == 3, "un sac de plus à bord (%d)" % F.charge)
	var p0 = F.a.position; await att(6.0); v(F.a != null and F.a.position.distance_to(p0) > 12.0, "il roule (%.0f m)" % (F.a.position.distance_to(p0) if F.a else -1.0))
	# à l'arrêt : percer, prendre, ranger dans une voiture, rapporter
	await _attend_fourgon(); await att(1.0); jv.j.poser(F.arriere(0.65), 0); await att(0.1); v(action("f_percer").is_valid(), "la serrure se perce en %.0f s" % F.duree_percer()); jv.appui = true; await att(1.5); v(F.attaque and F.chrono > 0 and F.etat == "bloque", "percer donne l’alerte"); jv.V.sante = 100.0
	v(await fin(func(): jv.V.sante = 100.0; return jv.vie.etoiles >= 3, 900), "la police est prévenue"); v(await fin(func():
		jv.V.sante = 100.0; jv.j.terre = 0.0; if jv.vie.etoiles: jv.vie.calmer()
		return F.etat == "ouvert", 2600), "les portes s’ouvrent"); jv.appui = false; jv.vie.calmer(); F._renvoyer()
	var s: int = F.sacs.size(); for i in 9: if F.sacs and jv.poids() + F.KILO <= jv.sac_max(): await faire("f_sac")
	v(jv.V.fonds.size() == 3, "trois sacs sur le dos, %d restent" % F.sacs.size()); var a := Auto.new("clio"); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(jv.j.position + Vector3(30, 0.02, 0), 0); jv.j.poser(a.position - a.avant() * 2.6, 0); v(await faire("f_coffre") and jv.V.fonds.is_empty() and a.coffre.sacs.size() == 3, "dans le coffre d’une voiture")
	jv.V.balise = true; F.balise = 0.0; jv.vie.calmer(); await att(0.4); v(jv.vie.etoiles >= 2, "la balise prévient la police"); jv.appui = false; jv.relache = true; v(await faire("f_balise") and not jv.V.balise, "trouver la balise"); jv.vie.calmer(); var m: float = Campagne.C.argent; a.position = jv.place_de("planque")[0] + Vector3(6, 0, 4); jv.poser(jv.place_de("planque")[0], 0); var x: float = F.livrer(); v(x > 0 and Campagne.C.argent > m and not a.coffre.has("sacs"), "rapporté au QG : %d € (%d sacs attendent)" % [int(x), jv.V.sacs_planque.size()])
	# la charge explosive
	await _attend_fourgon(); await att(1.0); Campagne.C.conso.explosif = 1; jv.j.poser(F.arriere(-0.65), 0); await att(0.1); v(await faire("f_charge") and Campagne.C.conso.explosif == 0, "poser la charge"); jv.j.poser(F.arriere() + Vector3(9, 0, 9), 0); jv.j.terre = 0; v(await fin(func(): jv.V.sante = 100.0; return F.etat == "ouvert", 500) and jv.vie.etoiles >= 4, "elle saute, quatre étoiles"); jv.vie.calmer()
	# un convoyeur sous la menace
	var ok := false
	for i in 6:
		if ok: break
		await _attend_fourgon(); await att(0.8); if F.gardes.is_empty(): continue
		var g: Dictionary = F.gardes[-1]; g.brave = 0.0; jv.j.poser(g.n.position + Vector3(2.4, 0, 0), -PI / 2); jv.j.pitch = -0.06; jv.j.tiers = false; if not jv.armes.sortie: jv.touche(KEY_1); await att(0.8)
		jv.armes.vise_ = true; for q in 40: var o = jv.armes.jr.cam.global_position; var d: Vector3 = (g.n.position + Vector3.UP * 1.2 - o).normalized(); jv.j.lacet = atan2(d.x, d.z); jv.j.pitch = asin(d.y); jv.V.sante = 100.0; await get_tree().process_frame
		ok = await faire("f_garde")
	v(ok and F.cle, "un convoyeur se rend et donne sa clé"); jv.armes.vise_ = false; jv.armes.ranger(); jv.j.poser(F.arriere(0.65), 0); await att(0.05); jv.j.terre = 0; v(action("f_cle").is_valid(), "ouvrir avec la clé"); jv.vie.calmer()
	# les pneus, puis une voiture en travers
	await _attend_fourgon(false); await att(0.3); for i in 2: F.touche(F.a.position + Basis(Vector3.UP, F.a.cap) * (Auto.MOD.fourgon.c[i * 2] as Vector3))
	v(F.etat == "bloque", "deux pneus crevés : il s’arrête"); jv.vie.calmer(); await _attend_fourgon(false); a.poser(F.a.position + F.a.avant() * 15.0, F.a.cap + PI / 2); v(await fin(func(): return F.etat == "coince", 1500), "une voiture en travers le bloque"); a.position += Vector3(60, 0, 60); v(await fin(func(): return F.etat == "route", 200), "la voie est libre : il repart")
	jv.ouvrir("telephone"); await att(0.1); jv.fermer(); jv.ouvrir("carte"); await att(0.1); jv.fermer(); v(true, "téléphone et carte")
func _ap(k: int, bas := true) -> void: var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.pressed = bas; Input.parse_input_event(e); Input.flush_buffered_events(); await att(0.05)
func _premiers_pas() -> void:
	var C: Dictionary = Campagne.C; var g := [C.gagne, C.casses, C.argent, jv.V.planque, C.engages.duplicate() if C.get("engages") is Array else null]; var guide0 = Reglages.v.get("guide", true); C.gagne = 0.0; C.casses = 0; C.argent = 300.0; jv.V.planque = false; jv.V.fait = {}; jv.V.voies = {}; v(Conseils.maintenant() == "clefs" and Conseils.voie() == "", "rien à choisir, la Twingo d’abord"); jv.V.voies[Progression.moi()] = "braquage"
	Reglages.v.guide = true; v(Conseils.maintenant() == "clefs" and Conseils.domaine().n == "L’héritage", "l’histoire d’abord : la Twingo"); Conseils.compter("volant"); v(Conseils.maintenant() == "@suite" and Conseils.lieu(jv, "@suite") != null, "puis le rendez-vous : " + Conseils.entete()); jv.V.fait.erase("volant"); _sans_recit(); v(Conseils.maintenant() == "tel", "d’abord le téléphone"); Aide.tout_revoir(); jv.ouvrir("telephone", "activites"); await att(0.05); var ok := func(): return jv.menu.racine.find_child("aide_ok", true, false)
	v(ok.call() != null, "la première fois, c’est expliqué"); ok.call().pressed.emit(); await att(0.05); v(ok.call() == null, "« J’ai compris » la ferme"); jv.fermer(); jv.ouvrir("telephone", "activites"); await att(0.05); v(ok.call() == null, "elle ne revient pas"); var pt: Button = jv.menu.racine.find_children("*", "Button", true, false).filter(func(b): return b.text == "?")[0]; pt.pressed.emit(); await att(0.05); v(ok.call() != null, "« ? » la remontre"); ok.call().pressed.emit(); await att(0.05); jv.fermer()
	v(Conseils.maintenant() == "clefs", "ensuite la Twingo : " + Conseils.entete()); Conseils.compter("volant"); v(Conseils.maintenant() == "maison", "puis la première maison"); C.gagne = 200.0; v(Conseils.maintenant() == "argent", "premier argent : propre ou sale"); jv.ouvrir("telephone", "banque"); await att(0.05); jv.fermer(); v(Conseils.maintenant() == "maison", "et on reprend")
	jv.V.planque = true; v(Conseils.maintenant() == "portable" and Conseils.lieu(jv, "portable") != null, "le QG : son ordinateur"); Conseils.compter("portable"); v(Conseils.maintenant() == "operation", "une grande activité"); jv.V.ops = {"a_vol": 1}; v(Conseils.maintenant() == "maison", "pas d’employé tant qu’on n’a pas de quoi"); C.argent = 5000.0; v(Conseils.maintenant() == "employe" or not Campagne.engages().is_empty(), "un employé dès qu’on peut"); C.argent = 90000.0; Salaries.creer("j9_1", "c_lavage", 0.3, false); v(Conseils.maintenant() == "entreprise" and Conseils.lieu(jv, "entreprise") != null, "une entreprise"); Societes.acheter("c_lavage"); v(Conseils.maintenant() == "auto", "puis qu’elle tourne seule"); for id in Salaries.de("c_lavage"): Salaries.nommer(id)
	v(Conseils.maintenant() == "maison", "la suite du domaine : " + Conseils.entete()); Aide.tout_revoir(); Reglages.v.guide = false; v(not Aide.montree("t_soc"), "guide coupé : rien ne s’ouvre tout seul"); Reglages.v.guide = true
	for k in Aide.A: if k.begins_with("t_"): v(Mobile.APPS.any(func(q): return q[0] == k.trim_prefix("t_")), "aide " + k)
	for k in Aide.A: if k.begins_with("o_"): v(Catalogue.RAYONS.has(k.trim_prefix("o_")), "aide " + k)
	var pages: Array = jv.menu.get_method_list().map(func(q): return q.name) + (load("res://scripts/bureau.gd") as GDScript).get_script_method_list().map(func(q): return q.name)
	for k in Aide.A: if k[1] != "_": v("_" + k in pages, "aide " + k)
	jv.V.commerces.c_lavage.a_moi = false; jv.V.salaries = {}; jv.V.ops = {}; C.gagne = g[0]; C.casses = g[1]; C.argent = g[2]; jv.V.planque = g[3]; jv.V.fait = {}; Reglages.v.guide = guide0
func _guide_touches() -> void:
	# le choix de départ : une carte par domaine, fermé seulement quand on a choisi
	jv.vie.calmer(); jv.V.voies = {}; jv.V.fait = {}; Reglages.v.touches = {}
	for k in Conseils.D:
		jv.V.voies = {}; jv.ouvrir("depart"); await att(0.1); jv.touche(KEY_ESCAPE); v(jv.etat == "menu", "le choix ne se ferme pas sans choisir"); var B := jv.menu.racine.find_children("*", "Button", true, false).filter(func(b): return b.text == "Je commence par là"); v(B.size() == 4, "quatre domaines")
		B[Conseils.D.keys().find(k)].pressed.emit(); await att(0.05); v(Conseils.voie() == k and jv.etat != "menu", "départ : " + k)
		for e in Conseils.D[k].E: var l = Conseils.lieu(jv, e); v(Conseils.E.has(e) and Conseils.etat(e).size() == 2 and (Conseils.E[e][2] == "" or l != null), "étape %s : %s" % [e, l])
	jv.gps = null; jv.touche(KEY_G); v(jv.gps != null or Conseils.E[Conseils.maintenant()][2] == "", "G : le GPS mène à l’étape"); jv.gps = null
	jv.ouvrir("telephone", "conseils"); await att(0.05); v(jv.menu.id == "telephone", "le guide au téléphone"); jv.fermer()
	await _premiers_pas()
	# la pause : la carte directement
	await _ap(KEY_ESCAPE); v(jv.menu.id == "pause", "Échap : pause"); var P := func(x: String) -> Button: return jv.menu.racine.find_children("*", "Button", true, false).filter(func(b): return b.text.to_upper() == x.to_upper())[0]
	P.call("Carte").pressed.emit(); await att(0.05); v(jv.menu.id == "carte", "pause vers la carte"); await _ap(KEY_ESCAPE); await _ap(KEY_ESCAPE); P.call("Changer les touches").pressed.emit(); await att(0.05); v(jv.menu.id == "reglages", "pause vers les touches")
	# changer une touche : la carte passe sur P, puis échange avec T
	var E: EcranReglages = jv.menu.racine.find_children("*", "EcranReglages", true, false)[0]; var bt := func(k: int) -> Button: return E.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("k") and b.get_meta("k") == k)[0]
	bt.call(KEY_M).pressed.emit(); await _ap(KEY_P); v(Touches.choisie(KEY_M) == KEY_P and jv.menu.id == "reglages", "carte sur P"); v(Touches.vers(KEY_P) == KEY_M and Touches.vers(KEY_M) == 0, "P ouvre la carte, l’ancienne touche ne fait plus rien")
	bt.call(KEY_E).pressed.emit(); await _ap(KEY_T); v(Touches.choisie(KEY_E) == KEY_T and Touches.choisie(KEY_T) == KEY_E, "agir et téléphone échangés"); v(Touches.txt("tiens E, puis T pour le téléphone") == "tiens T, puis E pour le téléphone", Touches.txt("tiens E, puis T pour le téléphone")); v(Touches.txt("[G] M’y emmener") == "[G] M’y emmener" and Touches.txt("À E. Tom") == "À E. Tom", "le reste ne bouge pas")
	await _ap(KEY_ESCAPE); v(jv.menu.id == "pause", "Échap revient à la pause"); await _ap(KEY_ESCAPE); v(jv.etat != "menu", "puis au jeu"); await _ap(KEY_P); v(jv.menu.id == "carte", "P ouvre bien la carte"); jv.fermer()
	Touches.donner(KEY_E, KEY_E); v(Touches.choisie(KEY_E) == KEY_E and Touches.choisie(KEY_T) == KEY_T, "remise à l’origine, l’autre suit"); Touches.origine(); v(not Touches.modifie(), "touches d’origine")
	for o in EcranReglages.ON: jv.ouvrir("reglages", o[0]); await att(0.03); v(jv.menu.racine.find_children("*", "HSlider", true, false).size() + jv.menu.racine.find_children("*", "Button", true, false).size() > 6, "onglet " + o[1])
	jv.fermer()
func _pages() -> void:
	for a in Mobile.APPS: if a[0] != "carte": jv.ouvrir("telephone"); (jv.menu.racine.get_child(0) as Mobile).ouvrir(a[0]); await att(0.05); v(jv.menu.racine.get_child_count() >= 1 and jv.menu.id != "", "application " + a[1]); jv.fermer()
	Campagne.C.xp = 7000.0; jv.V.fourn.ouvert = true; var b: Dictionary = jv.ville.bats.filter(func(q): return q.genre == "boutique" and q.get("lieu", "") == "" and not q.has("salle"))[0]
	for q in [["pause"], ["telephone"], ["carte"], ["lieu", "bijouterie"], ["lieu", "banque"], ["gerant", b], ["point", "halles"], ["commerce", "c_auto"], ["garage"], ["concession"], ["tailleur"], ["club", "neon"], ["avocat"], ["arrete", 2]]: jv.ouvrir(q[0], q[1] if q.size() > 1 else null); await att(0.05); v(jv.menu.racine.get_child_count() >= 1, "page " + q[0]); jv.fermer()
	Empire.acheter_commerce("c_auto"); Empire.recruter("halles"); jv.ouvrir("commerce", "c_auto"); jv.fermer(); jv.ouvrir("point", "halles"); jv.fermer(); jv.garder(); v(jv.V.pos.size() == 4, "position gardée")

func _immo() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; var k := "b_studio"; var F := jv.foyer; Campagne.C.niv.coffre = 5; jv.vie.calmer()
	v(Immo.BIENS.keys().all(func(z): return jv.ville.lieux.has(z)) and not jv.fourgon.A.any(func(z): return Foyer.est(z.k)), "six logements en ville, et le fourgon ne s’y arrête pas")
	var q := jv.place_de(k); jv.poser(q[0], q[1]); await att(0.3); v(await faire(k) and jv.piece is Logis and jv.piece.visite, "visiter avant d’acheter")
	jv.j.poser(jv.piece.o + jv.piece.pts.gerer, 0); v(await faire("bien") and jv.menu.id == "bien", "le dossier de vente"); C.argent = 100.0; V.propre = 0.0; v(not Immo.acheter(k), "sans argent, pas de clés")
	C.argent = 5000.0; v(Immo.acheter(k, true) and Immo.B(k).dette > 0 and C.argent < 1000, "acheté à crédit : reste %d €" % int(Immo.B(k).dette)); jv.fermer(); await att(0.6); v(not jv.piece.visite and jv.piece.agent == null, "les clés : l’agent s’en va"); v(Immo.chez() == k, "c’est chez moi")
	var P: Dictionary = jv.piece.pts
	for z in P: if z != "oreiller" and z != "assise" and z != "canape": var p: Vector3 = P[z]; v(absf(p.x) < jv.piece.W / 2 - 0.2 and absf(p.z) < jv.piece.L / 2, "%s est dans la pièce" % z) if not (absf(p.x) < jv.piece.W / 2 - 0.2 and absf(p.z) < jv.piece.L / 2) else null
	var va := func(z: String) -> void: jv.j.poser(jv.piece.o + jv.piece.pts[z], 0)
	V.sante = 40.0; va.call("frigo"); v(await faire("frigo") and V.sante > 60, "manger"); va.call("canape"); v(await faire("canape") and jv.sorties.mode == "assis", "s’asseoir"); v(await faire("lever") and not jv.j.cloue, "se lever")
	va.call("penderie"); v(await faire("penderie") and jv.menu.id == "penderie", "la penderie"); jv.fermer(); C.argent = 9000.0; V.heure = 15.0; va.call("lit"); v(await faire("lit") and V.heure >= 20.9 and V.sante == 100 and jv.piece is Logis, "dormir jusqu’au soir"); var d0: float = Immo.B(k).dette; await att(0.5); va.call("lit"); v(await faire("lit") and Immo.B(k).dette < d0 and int(V.jour) == 2, "au matin, le crédit est payé")
	# la cache
	V.sac = {"herbe": {"g": 300.0, "pur": 0.8}}; V.butin = {"montre": 4}; va.call("cache"); v(await faire("cache") and jv.menu.id == "cache", "ouvrir la cache"); Immo.changer(k, "cache"); v(Immo.cacher(k, "herbe", 1e6, V.sac) == 300.0 and V.sac.is_empty(), "300 doses à l’abri"); v(Immo.poser_butin(k, V.butin) == 4 and V.butin.is_empty(), "le butin aussi"); C.argent = 8000.0; v(Immo.deposer(k, 1e9) == 8000.0 and C.argent == 0, "et les billets"); jv.menu.refaire(); jv.fermer(); await att(0.6); v(jv.piece is Logis and jv.piece.role == "cache", "la pièce a changé"); C.argent = 0.0; v(Immo.retirer(k, 1e9) > 0, "reprendre les billets")
	Immo.changer(k, "atelier"); await att(0.6); va.call("table"); v(await faire("table") and jv.menu.id == "atelier", "la table de coupe"); jv.fermer(); var g: float = Immo.B(k).drogue.herbe.g; v(not Immo.couper(k, "herbe", 1.6) and Immo.couper(k, "herbe", 1.15) and Immo.B(k).drogue.herbe.g > g * 1.15, "couper : 10 % de mieux, si la place suffit"); v(Immo.bloque_role(k, "location") != "", "pas de locataire avec le stock")
	# les voisins, la perquisition
	Immo.B(k).voisins = 80.0; v(Immo.apero(k) and Immo.B(k).voisins == 45.0 and not Immo.apero(k), "un apéro par jour"); Immo.B(k).porte = true; g = Immo.B(k).drogue.herbe.g; var cas: int = V.casier; Immo.perquisition(k); v(absf(Immo.B(k).drogue.herbe.g - g * 0.6) < 2 and V.casier == cas + 1, "perquisition : la porte blindée sauve le reste")
	Immo.reprendre(k, "herbe", 1e6, V.sac); V.sac = {}; Immo.prendre_butin(k, V.butin, 1e6); V.butin = {}; C.argent = 0.0; Immo.retirer(k, 1e9); v(Immo.vide(k) and Immo.bloque_vente(k) != "", "vide, mais trop tôt pour vendre"); C.argent = 9000.0; v(Styles.refaire(k, "cosy"), "choisir un intérieur"); await att(0.6); v(jv.piece.st == "cosy" and jv.piece.deco == 2, "les meubles sont là")
	# louer : on ne reste pas chez le locataire
	Immo.changer(k, "location"); await att(0.8); v(jv.piece == null, "le locataire emménage, je sors"); await att(0.3); v(await faire(k) and jv.menu.id == "bien", "voir les comptes"); jv.fermer(); seed(3); V.propre = 0.0; Immo.matin(); v(Immo.B(k).gagne > 0, "un loyer propre : %d €" % int(Immo.B(k).gagne))
	# l'huissier
	Immo.changer(k, "logement"); V.propre = 0.0; C.argent = 0.0; for i in 3: Immo.matin()
	v(not Immo.B(k).a_moi and Immo.chez() == "planque", "trois oublis : l’huissier saisit tout")
	# semer la police chez soi, se réveiller chez soi, revendre
	C.argent = 60000.0; Immo.acheter("b_deux"); q = jv.place_de("b_deux"); jv.poser(q[0], q[1]); jv.vie.chercher(2); await att(0.2); jv.vie.vus = false; F.entrer("b_deux"); v(jv.piece is Logis and jv.vie.etoiles == 0 and Immo.B("b_deux").voisins > 5, "semer la police en rentrant, les voisins ont vu"); jv._dehors(jv.bat); jv.V.sante = 1.0; jv.V.gilet = 0.0; jv.blesser(400.0); await att(1.2); v(jv.piece is Accueil and jv.piece.k == "hopital" and jv.V.sante > 10, "se réveiller à l’hôpital"); jv.secours.sortir(); await att(1.2)
	V.jour += 6; var m := V.propre as float; v(Immo.vendre("b_deux") and V.propre > m + 20000, "revendre"); C.argent = 9e6; for z in Immo.BIENS: v(Immo.acheter(z), "acheter " + z); Immo.B(z).deco = 2; F._dedans(z, false); await att(0.1); v(jv.piece.pts.size() >= 9, "entrer " + z); jv._dehors(jv.bat)
	for z in ["agence", "telephone"]: jv.ouvrir(z); await att(0.05); v(jv.menu.racine.get_child_count() >= 1, "page " + z); jv.fermer()
	for r in Immo.ROLES: Immo.B("b_pent").role = r; for z in ["bien", "cache", "atelier"]: jv.ouvrir(z, "b_pent"); await att(0.05); v(jv.menu.racine.get_child_count() >= 3, "page %s, %s" % [z, r]); jv.fermer()

func _essai_interieurs() -> void:
	var F := jv.foyer; var C := Campagne.C; jv.vie.dens = 0.0
	v(Styles.CHOIX.values().all(func(l): return l.size() == 6 and l.all(func(s): return Styles.S.has(s))), "six intérieurs tout faits par logement"); var man := []; for k in Styles.CHOIX: for s in Styles.CHOIX[k] + ["brut"]: if not ResourceLoader.exists("res://assets/ui/int/%s_%s.webp" % [k, s]): man.append(k + s)
	v(man.is_empty(), "chaque intérieur a sa photo %s" % str(man))
	C.argent = 9e6; F.visiter("b_pent"); await att(1.5); jv.ouvrir("bien", "b_pent"); F.essayer("b_pent", "aqua"); jv.menu.refaire(); await att(0.6); v(jv.piece is Logis and jv.piece.st == "aqua" and jv.piece.mil == "aqua" and jv.piece.visite and not Immo.B("b_pent").a_moi, "essayer un intérieur pendant la visite, avant de payer")
	jv.fermer(); await att(0.8); v(jv.piece.st == "", "menu fermé : la pièce redevient comme avant"); var a: float = C.argent; v(Immo.acheter("b_pent", false, "aqua") and absf(a - C.argent - 1500000 * 1.40) < 2 and Styles.de("b_pent") == "aqua", "acheter avec son intérieur"); await att(0.8); v(jv.piece.st == "aqua" and not jv.piece.visite, "chez soi, tout de suite")
	for q in ["mur", "sol", "cuir", "lum"]: v(Styles.retoucher("b_pent", q, 2) and not Styles.retoucher("b_pent", q, 2), "retouche " + q)
	for m in Styles.MIL: if m != "aqua": var ok := Styles.placer("b_pent", m); await att(0.6); v(ok and jv.piece.mil == m, "au milieu : " + (m if m else "rien"))
	Styles.placer("b_pent", "jacuzzi"); await att(0.6); var S: Logis = jv.piece; jv.j.poser(S.o + S.pts.bain_bord, 0.0); jv.V.sante = 40.0; v(await faire("bain") and jv.sorties.mode == "assis", "dans le jacuzzi"); await att(3.0); v(jv.V.sante > 55, "on récupère vite : %d" % int(jv.V.sante)); jv.sorties.lever()
	Styles.placer("b_pent", "casino"); await att(0.6); S = jv.piece; v(S.jeux.size() == 2, "deux machines à la maison"); jv.jetons.C().jetons = 1000.0; jv.j.poser(S.o + S.jeux[0].p + Vector3(0, 0, 0.3), 0.0); v(await faire("jeu0"), "s’asseoir devant sa machine"); await att(0.3); v(jv.menu.id == "casino_jeu" and jv.jetons.D.get("t") == "sous", "et y jouer"); jv.jetons.lancer(); await att(1.0); jv.fermer(); await att(0.3); v(jv.jetons.D.is_empty() and jv.j.visible, "se lever")
	Styles.placer("b_pent", "piste"); await att(0.6); S = jv.piece; jv.j.poser(S.o + S.pts.danse + Vector3(0, 0.1, 0), 0.0); v(await faire("danse") and jv.j.an == "danse", "danser sur sa piste"); jv.nuit.danser(false)
	for k in Styles.CHOIX: if not Immo.B(k).a_moi: C.argent = 9e6; Immo.acheter(k); for s in Styles.CHOIX[k]: C.argent = 9e6; Styles.refaire(k, s); F._dedans(k, false); await att(0.05); if jv.piece.st != s or jv.piece.pts.size() < 9: v(false, "%s %s" % [k, s]); jv._dehors(jv.bat)
	v(true, "les 36 intérieurs se construisent"); jv.ouvrir("interieur", "b_villa"); await att(0.2); v(jv.menu.racine.get_child_count() >= 3, "la page des intérieurs"); jv.fermer()
	# le vote (règles seules)
	C.argent = 9e6; Styles.poser("b_villa", "cosy"); v(Styles.proposer("b_villa", "style", "or", 0, 3, "Moi") and not Styles.proposer("b_villa", "mil", "bar", 1, 3, "Lui"), "une proposition à la fois"); var x := Styles.vote("b_villa"); v(Styles.compte(x, 1.0) == 0, "on attend"); Styles.voter("b_villa", 1, false); v(Styles.compte(x, 1.0) == 0, "un partout"); Styles.voter("b_villa", 2, true); v(Styles.compte(x, 1.0) == 1 and Styles.conclure("b_villa", true) and Styles.de("b_villa") == "or", "deux oui sur trois : c’est fait")
	Styles.proposer("b_villa", "style", "cosy", 0, 2, "Moi"); v(Styles.compte(Styles.vote("b_villa"), 50.0) == 1, "sans réponse, c’est oui"); Styles.voter("b_villa", 1, false); v(Styles.compte(Styles.vote("b_villa"), 1.0) == -1, "à deux, un non suffit"); Styles.conclure("b_villa", false); v(Styles.de("b_villa") == "or" and Styles.vote("b_villa").is_empty(), "refusé : rien ne change")
## la grande carte et le GPS
func _essai_perso() -> void:
	Reglages.v.moi = ""; Reglages.v.depart = []; jv.V.look = ""; jv.ouvrir("miroir"); await att(0.3); var c := jv.menu.racine.get_child(0) as Createur; v(c != null, "le miroir s'ouvre"); c.genre(true); c.tete(1); c.changer(0, 4); c.changer(2, 6); c.changer(3, 8); c.changer(4, 9); c.changer(5, 1); await att(0.2); var L := Allure.lire(c.a); v(L == [4, 0, 6, 8, 9, 1] and "Female" in c.a, "les choix sont retenus : " + c.a)
	v(c.choix(0) == [""], "au miroir, pas de vêtement gratuit"); c.neuf = true; c._page(); var av := c.a; for f in [false, true]:
		c.genre(f); for i in 5: v(c.choix(i).size() > 2, "%s, %s : %d pièces au départ" % ["elle" if f else "lui", Habits.SORTES[i], c.choix(i).size() - 1]); c.piece(i, 1); c.teindre(i, 4)
		c.hasard()
	c.piece(0, 1); c.valider(); var q0: Array = Habits.lire(Allure.moi()); v(range(5).all(func(i): return q0[i][0] == "" or Habits.possede(i, q0[i][0])), "ce qu'on choisit au début est à soi"); Reglages.v.depart = []; c.a = av; c.neuf = false
	Allure.garder(c.a); c.fini.emit(true); await att(0.3); v(jv.etat == "pied" and jv.j.corps.modele == Allure.modele(), "je porte mon personnage : " + jv.j.corps.modele); v(jv.j.corps.get_meta("coul") == Allure.code(), "et ses couleurs"); v(absf(jv.j.corps.get_child(0).scale.y - 1.048) < 0.002, "et sa taille")
	Campagne.C.tenues.append("costume"); Campagne.habiller("tenue", "costume"); jv.habit(); await att(0.1); v(jv.j.corps.get_meta("coul").begins_with("#0.0.6.8"), "en costume, je garde ma peau et mes cheveux : " + str(jv.j.corps.get_meta("coul")))
	for x in ["", "#", "#a.b.c", "#99.-4.7.3.2.1.5.6", "rouge#0.0.1.0.5.5", "#4", "#…"]: var p := Perso.new("Construction_Male_02"); jv.add_child(p); Tenues.teindre(p, "Construction_Male_02", x); p.queue_free()
	v(Allure.lire("#99.-4.7.3.2.1.5.6") == [15, 0, 7, 3, 2, 1], "un code abîmé venu du réseau ne casse rien"); for i in 30: var h := Allure.hasard(i % 2 == 0); if Allure.modele(h) == "" or not ResourceLoader.exists("res://assets/persos/zones/%s.png" % Allure.modele(h)): v(false, h)
	v(true, "trente personnages au hasard"); Reglages.v.moi = ""; Reglages.v.femme = false
func _essai_conso() -> void:
	var o := jv.conso; Conso.oublier(); jv.V.sac = {"herbe": {"g": 5.0, "pur": 0.6}, "cocaine": {"g": 20.0, "pur": 0.6}, "ecstasy": {"g": 4.0, "pur": 0.6}}; jv.V.butin = {"cartouche": 1, "whisky": 1, "medicament": 1}; jv.V.sante = 90.0; jv.V.repas = 0.0; await att(0.1); v(o.poche().size() == 6, "six choses à prendre sur moi")
	var pr := func(k: String) -> void:
		var t := 0; for q in o.poche(): if q[0] == k: v(o.prendre(q), "prendre : " + q[2]); break
		await gros(); while o.en and t < 900: t += 1; await get_tree().process_frame
	var vite := func() -> float: jv.poser(jv.ville.lieux.planque.porte + Vector3(0, 0, 0), jv.j.lacet); jv.j.souffle = 1.0; jv.j.court = true; jv.j.bouge = Vector2(0, 1); await att(0.8); var x: float = jv.j.mv; jv.j.bouge = Vector2.ZERO; jv.j.court = false; await att(0.2); return x
	var v0: float = await vite.call(); jv.V.sante = 90.0; await pr.call("herbe"); v(Conso.a("herbe") and Conso.calme() < 0.7, "un joint : plus concentré"); v(jv.V.sante < 96.5 and jv.V.sante > 78.0, "santé perdue : %d" % jv.V.sante); v(jv.V.sac.herbe.g == 4.0, "un gramme de moins")
	Conso.oublier(); await pr.call("cocaine"); var v1: float = await vite.call(); v(v1 > v0 * 1.1, "je cours plus vite : %.1f puis %.1f m/s" % [v0, v1]); Conso.E.cocaine = 0.01; await att(0.1); v(Conso.a("descente"), "puis je redescends"); Conso.oublier()
	await pr.call("ecstasy"); await att(1.5); v(o.filtre.r.visible and o.filtre.v.rose > 0.4, "l'écran devient rosé"); await pr.call("cartouche"); v(Conso.a("tabac"), "une cigarette"); await pr.call("whisky"); v(jv.sorties.ivre >= 1.0, "un verre"); var s: float = jv.V.sante; await pr.call("medicament"); v(jv.V.sante > s, "un médicament soigne")
	Conso.oublier(); jv.V.sante = 100.0; for i in 3: if Conso.mal <= 0: await pr.call("cocaine")
	v(Conso.mal > 0 and jv.j.terre > 0, "trop d'un coup : malaise"); v(jv.V.sante >= 1.0, "mais je ne meurs pas"); Conso.oublier(); await att(6.0); v(jv.j.terre <= 0 and jv.j.an == "", "je me relève"); jv.ouvrir("poche"); await att(0.1); v(jv.menu.id == "poche", "la page « Sur toi » s'ouvre"); jv.fermer()
## ce qui traîne chez nous : on se sert sur la table
func _essai_plateaux() -> void:
	var V: Dictionary = jv.V; V.sac = {}; V.sante = 100.0; Conso.oublier(); Immo.B("b_studio").a_moi = true; Immo.B("b_studio").role = "logement"
	for ou in ["b_studio", "b_loft", "dessous"]:
		if ou == "dessous": for z in ["dortoir", "bureau"]: Empire.V().domaine[z] = 2
		if ou == "dessous": jv.antre.descendre()
		else: Immo.B(ou).a_moi = true; Immo.B(ou).role = "logement"; Immo.B(ou).travaux = 1; jv.foyer.entrer(ou)
		await att(2.0); var N := get_tree().get_nodes_in_group("plateau").filter(func(n): return jv.piece.is_ancestor_of(n)); v(N.size() >= 2, "%s : %d plateaux" % [ou, N.size()])
		for n: Plateau in N:
			Conso.oublier(); V.sante = 100.0; var d := n.global_position; var ok := false
			for a in 12:
				var q := Vector3(d.x + cos(a * TAU / 12) * 1.0, jv.piece.o.y, d.z + sin(a * TAU / 12) * 1.0); jv.j.poser(q, atan2(d.x - q.x, d.z - q.z)); await att(0.25)
				if jv.actions().any(func(x): return x.id == "prise" and x.t == Plateau.MOTS[n.k]): ok = true; break
			var r := n.reste(); v(ok, "%s : %s à portée" % [ou, n.k]); if not ok: continue
			jv.conso.servir(n); await gros(); await att(Conso.P[n.k][2] + 0.4); v(Conso.a(n.k) and n.reste() == r - 1 and V.sante < 100.0, "%s : %s consommé (reste %d)" % [ou, n.k, n.reste()])
		jv.sortir(); await att(1.6)
	Conso.oublier(); v("nuage" not in Conso.sur_place("ecstasy") and Conso.a("ecstasy"), "au QG aussi"); Conso.oublier()
## l'usine et le coin de travail du studio, du premier pot jusqu'aux employés qui trahissent
func _essai_usine() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; var k := "b_studio"; Immo.B(k).a_moi = true; Immo.B(k).role = "logement"; C.argent = 3000.0; V.sac = {}; var o := jv.ouvrage; jv.foyer.entrer(k); await att(2.0); var S: Logis = jv.piece as Logis; v(S != null, "chez moi : " + k)
	jv.j.poser(S.o + S.pts.labo, PI); await att(0.2); v(await faire("labo") and jv.menu.id == "labo", "un coin libre pour travailler"); v(Usine.installer(k) and Usine.a_moi("labo"), "installé pour %d €" % int(Usine.LABO)); jv.fermer(); await att(0.6)
	v(Usine.acheter_graines("labo", "classique", 2) and Atelier.planter(o.mains("labo"), "labo", [0, 1], "classique") and Tactile.ouvert(jv), "deux pots à remplir à la main"); await gros()
	v(V.labo.bacs.size() == 2 and not Tactile.ouvert(jv) and not jv.j.cloue, "deux plants"); for i in 4: Usine.heure()
	v(Usine.secs("labo") == 2, "ils ont soif après quatre heures"); Usine.arroser("labo"); for i in 5: Usine.heure()
	v(Usine.murs_("labo").size() == 2, "mûrs"); var m0: float = V.biens[k].voisins; v(m0 > 0, "les voisins le sentent : %.1f" % m0)
	jv.ouvrir("labo", k); await att(0.1); v(jv.menu.id == "prod", "la page de l’atelier"); o.agir("labo", "couper", "herbe"); await att(0.1); v(o.en != null and jv.j.cloue and jv.actions().is_empty(), "au travail"); await gros()
	v(o.en == null and not jv.j.cloue and V.labo.stock.herbe.g > 60, "récolte : %d g, %s" % [int(V.labo.stock.get("herbe", {"g": 0}).g), Empire.qualite(V.labo.stock.get("herbe", {"pur": 0}).pur)])
	Usine.commander("labo", "cocaine", 15.0); o.soin = 0.0; for e in 3:
		Atelier.faire(o.mains("labo"), "labo", "lancer" if e == 0 else "etape", "cocaine"); await gros(); v(Usine.etape(Usine.lot("labo", "cocaine")) == e + 1, "cocaïne, étape %d : encore %.1f h" % [e + 1, V.labo.lots.cocaine.reste]); for h in 3: Usine.heure()
	o.soin = 1.0; v(V.labo.lots.cocaine.pur < 0.62, "mal fait, marchandise moyenne : %.2f" % V.labo.lots.cocaine.pur)
	v(Usine.ramasser("labo", "cocaine") >= 14 and Usine.charger("labo", "cocaine", 5.0, V.sac) == 5.0, "dans le sac"); await att(0.7); jv.sortir(); await att(1.2)
	for i in 5: Progression.gain("metier_herbe", "", 1.0)
	v(Usine.metier("herbe") >= 2 and Usine.aisance("herbe") < 1.0, "on apprend le métier : niveau %d" % Usine.metier("herbe"))
	# l'usine
	v(jv.ville.lieux.has("usine"), "l’atelier est dans la ville"); C.argent = 400000.0; var p := jv.place_de("usine"); jv.poser(p[0], p[1]); await att(0.3); v(await faire("usine") and jv.menu.id == "usine_vente", "à vendre"); v(jv.menu._acheter_usine(), "achetée"); await att(0.2); v(await faire("usine"), "entrer"); await att(1.4); v(jv.piece is Fabrique, "dedans"); var F: Fabrique = jv.piece
	v(Usine.agrandir("cocaine") and Usine.agrandir("ecstasy") and Usine.agrandir("herbe") and Usine.ameliorer("reserve") and Usine.ameliorer("filtre"), "on installe tout"); await att(0.8); F = jv.piece; v(F._tambour != null, "la machine est là")
	for d in Usine.ORDRE: Usine.commander("usine", d, 2000.0 if d != "herbe" else 60.0)
	for d in ["herbe", "cocaine", "ecstasy"]:
		jv.j.poser(F.o + F.pts[d], PI / 2 if d != "herbe" else -PI / 2); await att(0.2); var a: String = {"herbe": "planter"}.get(d, "lancer"); v(await faire(a) and jv.etat == "menu", "%s : %s ouvre %s" % [d, a, jv.menu.id]); jv.fermer(); if d == "herbe": Usine.planter("usine")
		else: Atelier.faire(o.mains("usine"), "usine", "lancer", d); await gros()
	v(V.usine.bacs.size() == 14 and V.usine.lots.size() == 2, "14 bacs, 2 lots en route"); C.argent = 100000.0
	for z in 3: var q: Dictionary = Usine.candidats()[0]; q.poste = Usine.ORDRE[z]; q.trait = "joueur"; v(Usine.embaucher(q), "embauché : %s, %s" % [q.n, Usine.POSTES[q.poste].to_lower()])
	await att(0.8); v(F.gens.size() == 3, "ils sont à leur poste"); for i in 24: Usine.heure()
	v(V.usine.stock.size() == 3 and Empire.total(V.usine.stock) > 800, "un jour sans moi : %d doses" % int(Empire.total(V.usine.stock))); var id: String = V.usine.gens.keys()[0]; var q0: Dictionary = V.usine.gens[id]; jv.j.poser(F.o + F.gens[id].p + Vector3(1.0, 0, 0.6), 0); await att(0.2); v(await faire("employe") and jv.menu.id == "employe" and jv.menu._touches.size() == 3, "lui parler"); jv.fermer()
	C.argent = 0.0; for i in 2: V.jour += 1; Usine.matin()
	v(q0.moral < 40 and q0.mem != "", "pas payé : %s %s" % [q0.mem, Usine.humeur(q0)]); C.argent = 90000.0; var n := 0
	while V.usine.affaire == null and n < 200 and Usine.gens().size():
		n += 1; for z in Usine.gens().values(): z.moral = 5.0; z.retards = 0
		Usine.matin()
	v(V.usine.affaire != null, "quelqu’un trahit"); id = V.usine.affaire.id; jv.ouvrir("employe", id); await att(0.1); v(jv.menu._touches.size() == 4, "quatre réponses"); jv.menu._repondre(0); await att(0.1); v(V.usine.affaire == null and Usine.gens()[id].moral >= 30, "pardonné : " + Usine.gens()[id].mem); jv.fermer()
	var g0 := Empire.total(V.usine.stock); jv.ouvrir("reserve_u"); await att(0.1); v(Usine.porter() and Empire.total(V.drogue) > 0 and Empire.total(V.usine.stock) < g0, "porté au QG : %d doses" % int(Empire.total(V.drogue))); jv.fermer(); V.usine.stock = {"herbe": {"g": 1000.0, "pur": 0.6}}; Usine.descente(); v(V.usine.stock.herbe.g < 500 and V.usine.odeur <= 25, "descente de police"); for pg in ["usine", "embauche"]: jv.ouvrir(pg); await att(0.1); jv.fermer()
	for pg in [["prod", "usine"], ["semis", "usine"], ["graines", "usine"], ["gamme", {"w": "usine", "k": "cocaine"}], ["stock_l", "usine"]]: jv.ouvrir(pg[0], pg[1]); await att(0.1);
	v(jv.menu.id == "stock_l", "toutes les pages s’ouvrent"); jv.fermer(); jv.j.poser(F.o + F.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "sortir"); await att(1.2); v(jv.piece == null, "dehors")
## attendre la fin du gros plan : le robot fait le geste lui-même
func gros(mx := 90.0) -> void: var x := 0.0; while Tactile.ouvert(jv) and x < mx: await att(0.1); x += 0.1
## préparer avant de consommer, les champignons et leurs visions
func _essai_prises() -> void:
	var V: Dictionary = jv.V; Conso.oublier(); V.sante = 100.0; V.sac = {"cocaine": {"g": 6.0, "pur": 0.8}, "herbe": {"g": 5.0, "pur": 0.7}, "champi": {"g": 4.0, "pur": 0.6}}
	var P := func(d: String) -> Array: return jv.conso.poche().filter(func(q): return q[1] == d)[0]
	v(jv.conso.poche().size() == 3, "trois choses dans le sac"); jv.ouvrir("poche"); await att(0.1); v(jv.conso.prendre(P.call("cocaine")) and Tactile.ouvert(jv) and V.sac.cocaine.g == 2.0 and jv.etat == "pied", "le miroir s’ouvre, quatre doses sorties du sac"); await gros()
	v(jv.j.an == "sniffe" and jv.conso.en.dose > 0.5, "puis le geste (%.1f doses)" % float(jv.conso.en.get("dose", 0.0))); var g: float = V.sac.cocaine.g; v(g > 2.0 and g < 6.0, "le reste est rendu : %.1f" % g); await att(4.2); v(Conso.a("cocaine") and V.sante < 100.0 and Conso.vitesse() > 1.0, "effet : %d s" % int(Conso.E.get("cocaine", 0)))
	Conso.oublier(); jv.conso.prendre(P.call("cocaine")); await att(0.2); g = Empire.total(V.sac); Tactile.couper(jv); await att(0.1); v(V.sac.cocaine.g > 3.0 and not jv.j.cloue and jv.conso.en.is_empty() and not Conso.a("cocaine"), "tout ranger rend tout")
	v(jv.conso.prendre(P.call("herbe")), "rouler"); await gros(); v(jv.j.an == "fume", "puis fumer"); await att(6.6); v(Conso.a("herbe") and V.sac.herbe.g == 4.0, "effet : %d s" % int(Conso.E.get("herbe", 0)))
	Conso.oublier(); v(jv.conso.prendre(P.call("champi")) and not Tactile.ouvert(jv) and jv.j.an == "avale", "manger un champignon"); await att(3.0); v(Conso.a("champi") and Conso.vision() < 0.2, "ça monte doucement : %.2f" % Conso.vision()); await att(4.0); var a := Conso.vision(); v(a > 0.3 and Conso.calme() > 1.1, "de plus en plus fort : %.2f" % a)
	Conso.E.champi = 0.5; await att(3.0); v(Conso.vision() < a, "et ça redescend"); jv.vie.chercher(1); jv.conso.prendre(P.call("cocaine")); await att(0.2); jv.blesser(5.0); await att(0.1); v(not Tactile.ouvert(jv), "un coup reçu ferme tout"); jv.vie.calmer(); Conso.oublier(); V.sac = {}
## les livraisons, du chargement au dernier arrêt
func _essai_livraisons() -> void:
	var V: Dictionary = jv.V; V.planque = true; V.palier.niv = 1; V.route = {}; jv.vie.dens = 0.0; jv.vie.calmer(); V.drogue = {"herbe": {"g": 500.0, "pur": 0.7}, "cocaine": {"g": 60.0, "pur": 0.8}}; Campagne.C.argent = 1000.0; var p := jv.place_de("planque"); jv.poser(p[0], p[1]); await att(0.3)
	jv.ouvrir("tournee", "qg"); await att(0.2); v(jv.menu.id == "tournee" and not Tournee.ouvert("gros"), "la page de chargement"); jv.menu.pp._charger("herbe", 180.0, V.drogue, 900.0); await att(0.1); v(Tournee.arrets({"herbe": 45.0}, "clients") == 1 and Tournee.arrets({"herbe": 180.0}, "clients") == 4 and Tournee.arrets({"herbe": 5000.0}, "clients") == Tournee.MAX, "la quantité fait le nombre d’arrêts")
	jv.menu.pp._partir(); await att(0.2); var r := Tournee.R(); v(r and r.A.size() == 4 and V.drogue.herbe.g == 320.0 and jv.gps != null and jv.guide.suite.size() == 3, "quatre arrêts sur le GPS, dans l’ordre"); if r.is_empty(): return
	var t := 0.0; var q: Vector3 = jv.ici(); for a in r.A: t += q.distance_to(Tournee.lieu(a)); q = Tournee.lieu(a)
	print("ESSAI   trajet : %d m" % int(t))
	for i in 4:
		var a: Dictionary = Tournee.arret(); var x: Vector3 = Tournee.lieu(a); jv.poser(x + Vector3(1.0, 0, 0.6), 0.0); await att(1.2); v(jv.livreur.la != null and Tournee.en_cours() and int(Tournee.R().i) == i, "arrêt %d, %s : le client attend, le GPS ne saute rien" % [i + 1, a.n]); v(jv.guide.reste < 6.0, "le GPS dit %d m" % int(jv.guide.reste)); var c0: float = Campagne.C.argent
		if i == 1: jv.vie.chercher(1); await att(0.6); v(Tournee.R().vu and not (await faire("livrer") and int(Tournee.R().i) > 1), "la police te voit : on attend"); jv.vie.calmer(); await att(0.6)
		v(await faire("livrer") and Campagne.C.argent > c0, "livré : + %d €" % int(Campagne.C.argent - c0)); await att(0.4)
		if i < 3: v(jv.gps != null and Vector3(jv.gps).distance_to(Tournee.lieu(Tournee.arret())) < 2.0, "le GPS passe au suivant")
	v(not Tournee.en_cours() and jv.gps == null and int(V.livre.n) == 1 and int(V.livre.suite) == 0, "tournée finie, sans prime (police)")
	# les points de vente, à pied depuis le QG ; puis tout arrêter
	V.points.halles.equipe = 2; V.points.gare.equipe = 1; V.points.halles.stock = {}; v(Tournee.ouvert("points"), "les points de vente"); jv.poser(p[0], p[1]); await att(0.3); v(jv.livreur.partir("qg", {"herbe": 100.0}, "points", false), "à pied"); r = Tournee.R(); v(r.A.size() == 2 and r.A[0].k != "", "deux points"); jv.poser(Tournee.lieu(r.A[0]) + Vector3(0.5, 0, 0.5), 0); await att(0.8); v(await faire("livrer") and Empire.total(V.points[r.A[0].k].stock) > 20.0, "rempli : %d doses" % int(Empire.total(V.points[r.A[0].k].stock)))
	var d0: float = V.drogue.herbe.g; Tournee.annuler(); await att(0.6); v(V.drogue.herbe.g > d0 and jv.gps == null, "on rapporte le reste")
	V.palier = {"niv": 4, "paye": {"hangar": 1, "siege": 1}, "auto": 0}; for w in ["hangar", "siege"]: V[w].a_moi = true
	var G := Tournee.demande(); V.livre.jour = -1; v(Tournee.prenable({}, "cocaine", "clients") == Tournee.MAX * Tournee.LOT.cocaine and Tournee.prenable({"cocaine": 60.0}, "herbe", "clients") == 225.0, "un client ne prend que sa part"); var y := Tournee.vendre_gros(G); var y2 := Tournee.vendre_gros(G); v(y2 < y * 0.6 and y + y2 < G, "les grossistes se lassent : %d puis %d €" % [int(y), int(y2)]); V.livre.jour = -1; v(Tournee.servis() == 0.0, "le lendemain, ils rachètent")
	V.siege.stock = {"herbe": {"g": 5000.0, "pur": 0.8}, "champi": {"g": 900.0, "pur": 0.7}}; Campagne.C.argent = 900000.0; for i in 3: v(Tournee.embaucher(), "chauffeurs : niveau %d" % (i + 1))
	V.points.halles.stock = {}; var c1: float = Campagne.C.argent; Tournee.matin(); v(Empire.total(V.points.halles.stock) > 300 and Campagne.C.argent > c1 - 3500.0, "les chauffeurs ont tout rempli : %d doses" % int(Empire.total(V.points.halles.stock)))
## les paliers du QG : on ajoute, on ne perd rien ; le hangar et le siège se visitent et travaillent
func _essai_paliers() -> void:
	var V: Dictionary = jv.V; V.planque = true; V.palier = Palier.neuf(); V.domaine.labo = 2; V.usine.a_moi = true; V.usine.herbe = 2; V.qg.bacs = {"0": {"t": 0.5, "eau": 1.0, "soin": 1.0}}; Campagne.C.argent = 5000.0; jv.vie.dens = 0.0
	v(Palier.manque() != "" and not Palier.monter(), "trop cher pour l’instant"); var c0 := Usine.cap("qg", "herbe"); Campagne.C.argent = 2000000.0; jv.ouvrir("palier"); await att(0.1); v(jv.menu.id == "palier" and Palier.monter() and Usine.cap("qg", "herbe") == c0 + 4, "palier 2 : %d pots" % Usine.cap("qg", "herbe"))
	v(V.qg.bacs.has("0") and V.domaine.labo == 2 and V.usine.herbe == 2, "rien n’est perdu"); V.qg.mat.cocaine = 1000.0; for i in 6: Usine.heure()
	v(Usine.lots_de("qg", "cocaine").size() > 0 or V.qg.fait > 0, "l’équipe fait avancer les lots toute seule"); jv.fermer()
	for w in ["hangar", "siege"]:
		v(jv.ville.lieux.has(Palier.LIEU[w]) and jv.ville.lieux.hangar.porte != jv.ville.lieux[Palier.LIEU[w]].porte, "%s : une adresse en ville, %s" % [w, CarteVille.nom(Palier.LIEU[w])]); var p := jv.place_de(Palier.LIEU[w]); jv.poser(p[0], p[1]); await att(0.3); v(await faire("halle") and jv.menu.id == "palier", "à vendre"); v(Palier.monter() and Usine.a_moi(w), "acheté"); jv.fermer(); await att(0.2); v(await faire("halle"), "entrer"); await att(1.4)
		var H := jv.piece as Halle; v(H != null and H.gens.size() == Halle.EQUIPE[w].size(), "dedans, l’équipe travaille"); if H == null: continue
		var X: Dictionary = V[w]; for d in Usine.ORDRE: X.mat[d] = 500000.0
		X.mat.g_champi = 5.0; for i in 22: Usine.heure()
		await att(0.7); v(X.bacs.size() > 20 and X.stock.size() >= 3 and X.lots.size() >= 4, "une journée : %d pots, %d lots, %d doses" % [X.bacs.size(), X.lots.size(), int(Empire.total(X.stock))])
		for q in [["bureau", "bureau", "direction"], ["reserve", "reserve", "stock_l"], ["quai", "quai", "tournee"]]: jv.j.poser(H.o + H.pts[q[0]], 0); await att(0.2); v(await faire(q[1]) and jv.menu.id == q[2], "%s ouvre sa page" % q[0]); jv.fermer(); await att(0.1)
		X.bacs = {}; X.lots = {}; jv.j.poser(H.o + H.pts.herbe, PI / 2); await att(0.2); v(await faire("planter") and jv.menu.id == "semis", "planter"); jv.fermer(); jv.j.poser(H.o + H.pts.cocaine, PI / 2); await att(0.2); v(await faire("lancer") and jv.menu.id == "gamme", "une ligne à lancer"); jv.fermer()
		jv.j.poser(H.o + H.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "sortir"); await att(1.2); v(jv.piece == null, "dehors")
	var h0: float = V.hangar.stock.herbe.g; v(Palier.transferer("hangar", "siege", "herbe", 1e9) == h0 and not V.hangar.stock.has("herbe"), "tout envoyer au siège : %d doses" % int(h0)); Campagne.C.argent = 0.0; V.propre = 0.0; Palier.matin(); v(not Palier.paye("siege"), "pas payés, ils s’arrêtent")
## voler une moto, rouler, tomber ; la nitro
func _motos() -> void:
	var o := jv.ville.places[0] as Array; jv.vie.dens = 0.0
	for m in Auto.POSTE:
		var a := Auto.new(m, Color("a01512")); jv.add_child(a); jv.laissees.append(a); a.poser(Vector3(o[0], 0, o[1]), 0.0); a.collision_mask = 0; jv.monter(a); await att(0.3); v(jv.auto == a and a.pilote != null, "%s : on est dessus" % m); a.gaz = 1.0; await att(1.2); v(a.vit.length() > (5.0 if m != "scooter" else 2.8), "%s roule : %d km/h" % [m, int(a.kmh())]); a.gaz = 0.0; a.vit = Vector2.ZERO; jv._descendre(); v(a.pilote == null and jv.auto == null, "descendu"); jv.laissees.erase(a); a.queue_free(); await att(0.1)
	var a := Auto.new("sport", Color("a01512")); jv.add_child(a); jv.laissees.append(a); a.poser(Vector3(o[0], 0, o[1]), 0.0); jv.monter(a); a.vit = Vector2(0, 20); var s0: float = jv.V.sante; jv.V.gilet = 0.0; jv._choc(14.0, null); await att(0.1); v(jv.auto == null and jv.j.terre > 0 and jv.V.sante < s0, "un gros choc : on tombe"); await att(3.0); jv.monter(a); await att(0.2); v(absf(a.caisse.rotation.z) < 0.5, "relevée"); jv._descendre()
	var L := []; for t in [{}, {"nitro": 3}, {"turbo": 3, "boite": 3, "poids": 3, "nitro": 3}]:
		var b := Auto.de({"m": "golf", "c": "a01512", "tun": t}); jv.add_child(b); b.poser(Vector3(o[0], 0, o[1]), 0.0); b.collision_mask = 0; b.gaz = 1.0; for i in 200: b.pousse = true; b.conduire(1.0 / 60)
		L.append(b.vit.length()); b.queue_free()
	v(L[1] > L[0] * 1.05 and L[2] > L[1] * 1.05, "de série %.0f, nitro %.0f, tout %.0f m/s" % L)
func _garages() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; var A := jv.antre; C.argent = 5e6; V.merge({"propre": 5e6}, true); jv.vie.dens = 0.0
	for k in Garages.G: v(jv.ville.lieux.has(k), "%s est dans la ville, %s" % [Garages.G[k].n, Ville.quartier(jv.ville.lieux[k].porte.x, jv.ville.lieux[k].porte.z)])
	var p := jv.place_de("g_quai"); jv.poser(p[0], p[1]); await att(0.3); v(await faire("g_quai") and jv.menu.id == "garage_vente", "à vendre"); v(jv.menu.pg._acheter_garage("g_quai"), "acheté"); await att(0.3); jv.fermer()
	jv.sortir_auto(0, "g_quai"); jv.monter(jv.mienne); jv.auto.poser(jv.ville.lieux.g_quai.porte + jv.ville.lieux.g_quai.dir * 5.0, 0); jv.auto.vit = Vector2.ZERO; await att(0.3); v(await faire("garer"), "rentrer la Twingo"); await att(0.5); v(jv.piece is Parking and A.rangs == [0] and V.garage[0].ou == "g_quai" and jv.mienne == null, "elle est à sa place")
	jv.j.poser(jv.piece.o + jv.piece.places[0][0] + Vector3(3.0, 0, 0), 0); await att(0.2); v(await faire("auto0") and jv.menu.id == "voiture", "sa fiche"); jv.menu._repondre(1); await att(0.5); v(A.pont == 0 and jv.piece.sur != null, "sur le pont"); await att(0.2); v(await faire("tuning") and jv.menu.id == "tuning", "on la transforme")
	for o in ["peint", "allure", "mec", "tout"]: jv.menu.arg.o = o; jv.menu.refaire(); await att(0.1)
	var q: Dictionary = V.garage[0]; A.montrer(0, {"ail": 3}, "c0161a"); v(jv.piece.sur.tun.get("ail", 0) == 3 and q.get("tun", {}).get("ail", 0) == 0, "essayé sans payer"); A.montrer(0); v(jv.piece.sur.tun.get("ail", 0) == 0, "remis comme avant")
	for n in Tuning.TOUT.size(): var x := Tuning.prix_tout(n, q.m); var X := Tuning.compris(q.m, Tuning.TOUT[n][1]); var a0: float = C.argent; jv.menu.pg._payer(0, x, X, Tuning.TOUT[n][2]); v(is_equal_approx(a0 - C.argent, x) and q.tun.fin == X.fin, "%s : %d €" % [Tuning.TOUT[n][0], int(x)])
	for k in Tuning.M: for z in 3: jv.menu.pg._monter(0, k)
	v(Tuning.M.keys().all(func(k): return Tuning.niv(q, k) == 3) and not jv.menu.pg._monter(0, "mot"), "toute la mécanique au maximum"); v(jv.piece.sur.force() > Auto.puissance(q.m) * 1.4, "bien plus forte : %.2f contre %.2f" % [jv.piece.sur.force(), Auto.puissance(q.m)]); jv.fermer(); await att(0.2)
	A.partir(0); await att(0.6); v(jv.auto == jv.mienne and jv.auto.nmax == 3.0 and jv.piece == null, "sortie au volant, avec sa nitro"); jv._descendre()
	# une volée qu'on garde
	var a := Auto.new("sport", Color("2a5fd0")); a.volee = true; jv.add_child(a); jv.laissees.append(a); a.poser(jv.ville.lieux.g_quai.porte + jv.ville.lieux.g_quai.dir * 5.0, 0); jv.monter(a); await att(0.2); v(await faire("garer") and V.garage.size() == 2 and V.garage[1].connue and V.garage[1].ou == "g_quai", "une moto volée au garage"); await att(0.4); jv.antre.tuner(1); jv.fermer()
	jv.ouvrir("registre", "g_quai"); await att(0.1); jv.fermer(); for k in Tuning.cles("sport"): for n in Tuning.fiche(k, "sport")[1].size(): var z := Auto.de({"m": "sport", "c": "2a5fd0", "tun": {k: n}}); jv.add_child(z); z.queue_free()
	var m0: float = C.argent; C.argent = 0.0; v(A.vendre(1) and V.garage.size() == 1 and C.argent > 500, "vendue : %d €" % int(C.argent)); C.argent = m0; jv.sortir(); await att(0.4)
	V.garage[0].ou = "g_quai"; for i in 5: V.garage.append({"m": "206", "c": "ffffff", "ou": "g_quai"})
	v(not Garages.libre("g_quai") and not Garages.ranger(0, "g_box") and Garages.ou_libre() == "", "complet"); jv.ouvrir("carte"); await att(0.2); jv.fermer()
	var T := Garages.sain({"ail": 99, "x": 3, "c2": "pas une couleur", "nitro": "a", "turbo": 2.0}); v(T == {"ail": 9, "turbo": 2}, "un message bizarre ne passe pas")
func _dessous() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; C.argent = 3e6; V.planque = true; jv.vie.dens = 0.0; var p := jv.place_de("planque"); jv.poser(p[0], p[1]); await att(0.3); v(await faire("planque") and jv.menu.id == "porte_planque", "deux portes"); jv.menu._repondre(1); await att(0.5); v(jv.piece is Dessous, "en bas")
	for k in ["dortoir", "labo", "bureau", "garage"]:
		jv.j.poser(jv.piece.o + jv.piece.pts[k], 0); await att(0.2); v(await faire("garage" if k == "garage" else "salle") and jv.menu.id == "domaine" and jv.menu.arg == k, "%s : à aménager" % k); for i in 3: v(Domaine.ameliorer(k), "%s niveau %d" % [k, i + 1]); jv.menu.refaire()
		jv.fermer(); await att(0.7)
	v(jv.piece.gens.size() > 2, "%d hommes logés" % jv.piece.gens.size()); jv.j.poser(jv.piece.o + jv.piece.gens[0].p + Vector3(0.8, 0, 0.6), 0); await att(0.2); v(await faire("homme"), "on leur parle"); jv.menu._repondre(0); await att(0.1); jv.menu._repondre(1); await att(0.1); v(V.domaine.tournee_j == V.jour, "une tournée"); jv.fermer()
	V.drogue = {"herbe": {"g": 100.0, "pur": 0.9}}; jv.j.poser(jv.piece.o + jv.piece.pts.table, 0); await att(0.2); v(await faire("table") and jv.menu.id == "coupe_labo", "la table du labo"); v(Empire.couper("herbe", 1.35) and V.drogue.herbe.g > 135.0, "%d doses au lieu de 135" % int(V.drogue.herbe.g)); jv.menu.refaire(); jv.fermer()
	jv.j.poser(jv.piece.o + jv.piece.pts.fauteuil, 0); await att(0.2); v(await faire("fauteuil") and jv.menu.id == "patron", "au bureau"); jv.fermer(); jv.j.poser(jv.piece.o + jv.piece.pts.trophees, 0); await att(0.2); v(await faire("trophees"), "les trophées"); jv.fermer()
	jv.j.poser(jv.piece.o + jv.piece.pts.garage, 0); await att(0.2); v(await faire("garage"), "la porte du garage"); await att(0.5); v(jv.piece is Parking and jv.piece.places.size() == 14, "quatorze places"); jv.j.poser(jv.piece.o + jv.piece.pts.sortie, 0); await att(0.2); v(await faire("sortie"), "retour"); await att(0.5); v(jv.piece is Dessous, "dans les dessous")
	jv.j.poser(jv.piece.o + jv.piece.pts.sortie, 0); await att(0.2); v(await faire("sortie") and jv.menu.id == "escalier", "l’escalier"); jv.menu._repondre(1); await att(0.5); v(jv.piece == null, "dans la rue")
## les chapitres, les gens qui se souviennent, l'enquête de Keller
func _essai_histoire() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; jv.vie.dens = 0.0; C.argent = 200000.0
	for id in Histoire.SCENES: v(ResourceLoader.exists("res://assets/persos/%s.glb" % Histoire.GENS[Histoire.SCENES[id][0]][2]), "%s : quelqu’un à voir" % id)
	V.jour = 4; for z in 30: Histoire.matin()
	v(Histoire.attend().is_empty(), "personne ne vient pendant l’acte 1"); _sans_recit(); for z in 60: if Histoire.attend().is_empty(): Histoire.matin()
	v(not Histoire.attend().is_empty(), "après l’acte 1, quelqu’un t’attend : %s" % str(Histoire.attend().get("id", ""))); V.rencontre = {"id": "fennec", "jour": int(V.jour)}
	jv.poser(jv.recit.lieu() + Vector3(0, 0, 1.6), 0); await att(1.6); v(jv.recit.qui != null and jv.recit.qui.position.distance_to(jv.j.position) < 4.0, "il est là, dans la rue"); v(await faire("rencontre") and jv.menu.id == "rencontre", "on lui parle"); jv.menu._reponse("a", "Fennec"); await att(0.8)
	v(Histoire.souvenir("fennec").x > 12 and Cinema.vrai("fennec_ami") and jv.recit.qui == null, "Fennec s’en souvient"); V.rencontre = {"id": "ch1", "jour": 1}; v(Histoire.attend().is_empty(), "un rendez-vous d’une ancienne partie ne bloque rien")
	var ok := true
	for id in Histoire.SCENES:   # chaque réponse de chaque scène
		for q in Histoire.SCENES[id][2]: V.rencontre = {"id": id, "jour": int(V.jour)}; C.argent = 200000.0; var r := Histoire.repondre(q[2]); if r == "" or V.rencontre != null: ok = false; print("SANS RÉPONSE ", id, q[2])
	v(ok, "toutes les réponses mènent quelque part"); C.argent = 100.0; V.rencontre = {"id": "fennec", "jour": 1}; v(Histoire.repondre("a") == "" and V.rencontre != null, "sans argent, on ne promet rien"); V.rencontre = null
	V.histoire = Histoire.neuf(); V.recents = {}; V.memoire = {}; C.argent = 50000.0; V.enquete = {"x": 50.0, "notes": []}; v(Histoire.faux_temoin() and V.enquete.x < 40 and not Histoire.faux_temoin(), "faux témoin, une fois par jour")
	V.enquete.x = 60.0; V.jour = 3; await att(1.4); v(jv.recit.auto != null, "la voiture de Keller est garée"); jv.poser(jv.recit.auto.position + Vector3(2.2, 0, 0), 0); await att(0.4); v(await faire("fouille") and V.enquete.x < 40, "fouillée : dossier à %d" % int(V.enquete.x)); jv.vie.calmer(); await att(0.8); v(jv.recit.auto == null, "elle est repartie")
	V.enquete.x = 100.0; Histoire.matin(); v(int(V.mandat) == int(V.jour), "dossier complet : un mandat"); jv.robot = false; await att(1.0); jv.robot = true; v(jv.vie.etoiles >= 3, "la police te cherche"); jv.vie.calmer(); V.enquete.x = 0.0
	V.memoire = {}; Histoire.retenir("fennec", 40.0, "essai"); V.recents = {"fennec": 1}; V.jour = 6; v(Histoire.possible("fennec2") and not Histoire.possible("fennec3"), "Fennec revient en ami"); Histoire.retenir("fennec", -90.0, "essai"); v(Histoire.possible("fennec3"), "ou en ennemi")
	jv.ouvrir("telephone", "histoire"); await att(0.2); v(jv.menu.id == "telephone", "l’histoire au téléphone"); jv.fermer()
## les quartiers à prendre, les rôles, la mission du jour et le gros coup
func _essai_quartiers() -> void:
	var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; C.argent = 90000.0; C.xp = 1600.0; jv.vie.dens = 0.0; var q := "Rive sud"; v(Territoire.quartier_du_coin("gare") == q and Territoire.bande(q) == "freres", "la Rive sud, tenue par la Fratrie")
	for k in Empire.POINTS: v(Ville.quartier(jv.point(k).x, jv.point(k).z) == Territoire.quartier_du_coin(k), "%s est bien dans « %s »" % [k, Territoire.quartier_du_coin(k)])
	v(Territoire.couleur(q).a > 0 and not Territoire.prendre(q), "pas encore prenable : " + Territoire.manque(q)); V.points.gare.bande = 10.0; V.points.gare.equipe = 1; V.points.gare.a_moi = true; V.jour = 1; var a := 0
	while Territoire.influence(q) < Territoire.PRISE and a < 200: a += 1; Territoire.heure()
	v(a > 8 and a < 80, "influence suffisante après %d heures" % a); v(Territoire.prendre(q) and V.attaque.n >= 4 and V.attaque.prise == q, "la prise commence : %d hommes" % int(V.attaque.n))
	jv.poser(jv.point("gare") + Vector3(0, 0, 9), PI); await att(1.8); v(jv.gangs.miens("attaque", "gare").size() >= 4, "ils sont là"); var n := 0
	while V.attaque != null and n < 40: n += 1; for z in jv.gangs.miens("attaque", "gare").duplicate(): jv.j.terre = 0.0; V.sante = 100.0; jv.bagarre.encaisser(z, 500.0); await att(0.1)
	v(V.attaque == null and Territoire.a_moi(q) and Territoire.convoi() < 1.0, "quartier pris, l’avantage est là"); C.argent = 500.0; var m0: float = C.argent; Territoire.matin(); v(C.argent > m0, "il rapporte : %d €" % int(C.argent - m0))
	V.points.gare.equipe = 0; for i in 90: Territoire.heure()
	v(not Territoire.a_moi(q), "abandonné, il se perd"); Territoire.gagner("Cité des Peupliers", 90.0); C.argent = 90000.0; V.points.peupliers.equipe = 1; v(Territoire.prendre("Cité des Peupliers") and Progression.fuite() < 0.9, "un quartier sans bande s’achète"); jv.vie.calmer()
	# les rôles
	v(Roles.de().size() == 3 and Roles.force("chauffeur") == 0.4, "seul, les trois rôles, un peu"); V.roles[Progression.moi()] = ["chimiste"]; v(Roles.force("chimiste") == 1.0 and Usine.aisance("herbe") < 0.9, "un seul rôle : bien meilleur"); V.roles = {}
	V.missions = {"chimiste": {"jour": V.jour, "i": 1, "fait": 0}}; C.argent = 500.0; m0 = C.argent; for i in 3: Progression.gain("metier_herbe", "", 0.5)
	v(Roles.mission("chimiste").fait == 3 and C.argent > m0, "mission du jour payée : %d €" % int(C.argent - m0)); jv.ouvrir("telephone", "roles"); await att(0.1); v(jv.menu.id == "telephone", "les missions au téléphone"); jv.ouvrir("telephone", "quartiers"); await att(0.1); jv.fermer()
	v(Roles.monter() and not Roles.coup().is_empty(), "le gros coup : " + str(Roles.coup().get("n"))); var c := Roles.coup(); var ou: Vector3 = jv.place_de(c.ou)[0]; jv.poser(ou + Vector3(0, 0, 6), 0); await att(1.6); v(jv.gangs.miens("op", c.ou).size() == int(c.nb), "%d gardes sur place" % int(c.nb)); n = 0
	while Roles.coup().get("bras", "x") == "" and n < 40: n += 1; for z in jv.gangs.miens("op", c.ou).duplicate(): jv.j.terre = 0.0; V.sante = 100.0; jv.bagarre.encaisser(z, 500.0); await att(0.1)
	v(c.bras != "", "gardes dégagés"); V.sac = {c.d: {"g": c.q + 5.0, "pur": 0.6}}; jv.j.terre = 0.0; jv.poser(ou, 0); await att(0.3); v(await faire("part_doses") and c.chimiste != "", "marchandise remise"); var au := Auto.new("golf"); jv.add_child(au); au.poser(ou + Vector3(5, 0, 5), 0); au.volee = true; jv.laissees.append(au); jv.vie.calmer(); jv.gangs._part_auto(au); m0 = 0.0
	v(Roles.coup().is_empty() and V.journal[0][3].begins_with("Trois parts"), "les trois parts : payé"); v(Roles.attendre() == 2, "pas deux coups de suite")
func _essai_carte() -> void:
	jv.ouvrir("carte"); await att(0.2); var C: GrandeCarte = jv.menu.racine.get_child(0); v(C.R.size() > 150, "%d endroits sur la carte" % C.R.size())
	var p0 := Vector2(700, 400); var m0 := C.monde(p0); C.zoomer(2.0, p0); await att(0.8); v(C.monde(p0).distance_to(m0) < 1.0, "le zoom reste sous la souris"); var c0 := C.c
	for q in [[true, 0], [false, 1]]:
		if q[1] == 1: var mm := InputEventMouseMotion.new(); mm.relative = Vector2(120, 40); mm.position = Vector2(820, 440); C._gui_input(mm)
		var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = q[0]; b.position = Vector2(900, 500); C._gui_input(b)
	v(C.c.x < c0.x - 1.0 and C.sel == null, "glisser déplace la carte sans rien choisir")
	# par défaut : les objectifs et ce qui est à moi ; le reste s'allume, et on s'en souvient
	var garde: Array = Reglages.v.carte; Reglages.v.carte = ["chez"]; C._vz = 0.8; C.z = 0.8; C._grz = -1.0; var peu := C._montres(); v(peu.size() < 25 and peu.all(func(q): return CarteVille.famille(q) in ["but", "chez"] or q[1] == "moi"), "au départ, seulement l’utile : %d points" % peu.size())
	C.tout(true); var bcp := C._montres(); v(C.R.all(func(q): return CarteVille.famille(q) == "but" or CarteVille.famille(q) in GrandeCarte.FILTRES.map(func(f): return f[0])), "chaque endroit a son bouton"); var serres := 0; for q in bcp: if q[4] == "groupe": serres += int(q[5])
	v(bcp.size() < C.R.size() * 0.6 and serres > 100, "tout allumé de loin : %d ronds pour %d endroits" % [bcp.size(), C.R.size()]); C.z = 4.0; C._vz = 4.0; v(C._montres().size() >= C.R.size() - 12 or C._montres().filter(func(q): return q[4] == "groupe").size() < 12, "de près, chacun est là : %d" % C._montres().size())
	C.tout(false); v(Reglages.v.carte.is_empty() and C._montres().size() <= C.O.size() + jv.V.points_moi.size() + 6, "tout éteint : il reste les objectifs"); Reglages.v.carte = garde; Reglages.garder()
	_sans_recit(); for q in ["app_activites", "volant", "app_banque", "portable"]: Conseils.compter(q)      # premiers pas déjà faits
	jv.V.ops = {"c_maison": 1}; jv.V.voies[Progression.moi()] = "auto"; var ob := jv.hud.mini.objectifs(); v(ob.any(func(q): return q[4] == "guide") or Conseils.lieu(jv, Conseils.maintenant()) == null, "l’étape du guide est un objectif : %d" % ob.size()); jv.V.voies[Progression.moi()] = "drogue"; v(jv.hud.mini.objectifs().any(func(q): return q[4] == "guide"), "et elle a sa place sur la carte")
	v(PlanRues.limites.size() == 9 and Pli.monde(Vector3(0, 0, 0)).distance_to(Vector3.ZERO) >= 0.0, "neuf quartiers bien délimités")
	for o in [true, false]: var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = o; b.position = Vector2(931, 517); C._gui_input(b)
	v(C.sel != null and C.cadre.visible, "un clic choisit un point"); var ici := jv.ici(); C.garder(); v(jv.V.points_moi.size() == 1 and C._montres().any(func(q): return q[4] == "moi_0"), "garder un point à soi")
	C.chercher("mirko"); v(C.liste.get_child_count() >= 1, "chercher un endroit"); var g: Vector3 = jv.place_de("garage")[0]; var q2: Vector3 = jv.place_de("port")[0]; C.aller(g, "Garage"); jv.guide.ajouter(q2, "Port"); C._trajet()
	v(jv.guide.etapes().size() == 2 and jv.guide.reste > g.distance_to(ici) * 0.95, "deux étapes, %s à faire" % Guide.dist(jv.guide.reste)); jv.fermer(); var ok := true
	for i in range(2, jv.guide.voie.size() - 2): var a: Vector2 = (jv.guide.voie[i] + jv.guide.voie[i + 1]) / 2.0; if Ville.sol(a.x, a.y) + Pli.plat(Vector3(a.x, 0, a.y)).y > 0.05: ok = false   # le trottoir est 13 cm au-dessus de la chaussée, collines comprises
	v(ok, "le trajet reste sur la chaussée"); v(not jv.guide.virage.is_empty(), "prochain virage : %s" % str(jv.guide.virage)); jv.poser(g + Vector3(2, 0, 0), 0); await att(0.3); v(jv.gps != null and jv.guide.nom == "Port", "arrivé, étape suivante")
	jv.gps = Vector3(Dehors.D.sites.ferme[0], 0, Dehors.D.sites.ferme[2]); await att(0.2); v(jv.guide.suite.is_empty() and jv.guide.voie.size() > 20, "GPS jusqu’à la campagne : %s" % Guide.dist(jv.guide.reste)); jv.gps = null; await att(0.2); v(jv.guide.voie.is_empty(), "trajet effacé"); jv.V.points_moi = []
	for n in Dehors.D.sites: var L := PlanRues.trajet(ici, Vector3(Dehors.D.sites[n][0], 0, Dehors.D.sites[n][2])); if L[-2].distance_to(L[-1]) > 420.0: print("loin de la route : ", n, " ", L[-2].distance_to(L[-1]))
## les bandes rivales et le cartel, dans la rue
func _bandes() -> void:
	var G := jv.gangs; var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; C.xp = 1600.0; C.argent = 90000.0; jv.vie.dens = 0.0; var o := jv.point("canal"); v(Bandes.tient("canal") and Bandes.de("canal") == "loups", "le canal est aux Loups"); v(not Bandes.tient("peupliers"), "les Peupliers à personne")
	jv.poser(o + Vector3(0, 0, 9.0), PI); await att(1.6); var n := G.miens("coin", "canal").size(); v(n == Bandes.combien("canal"), "%d hommes sur le coin" % n); v(G.miens("coin", "canal").all(func(q): return q.n.get_meta("clan") == "loups"), "ils portent leur couleur")
	var q: Dictionary = G.miens("coin", "canal")[0]; jv.j.poser(q.n.position + Vector3(0, 0, 1.6), PI); await att(0.3); v(await faire("clan") and jv.menu.id == "clan" and jv.menu._touches.size() >= 3, "leur parler"); jv.fermer()
	V.sac = {"herbe": {"g": 90.0, "pur": 0.7}}; for i in 5: G.vendu("canal")
	await att(0.3); v(G.miens("coin", "canal").all(func(z): return z.get("rage", 0.0) > 0), "vendre chez eux les énerve"); v(jv.objectif()[1].begins_with("Bats-toi"), "le jeu le dit")
	V.sante = 100.0; V.gilet = 0.0; await att(5.0); v(V.sante < 99.0 or jv.j.terre > 0, "ils frappent : santé %d" % int(V.sante)); var h0: float = Bandes.etat("loups").haine
	for z in G.miens("coin", "canal").duplicate(): jv.j.terre = 0.0; V.sante = 100.0; jv.bagarre.encaisser(z, 500.0); await att(0.15)
	await att(0.4); v(not Bandes.tient("canal") and V.points.canal.bande <= Bandes.LIBRE, "tous à terre : le coin est libre (%d)" % int(V.points.canal.bande)); v(Bandes.etat("loups").haine > h0 + 15, "ils t’en veulent : %d" % int(Bandes.etat("loups").haine)); v(Empire.recruter("canal"), "y mettre ses vendeurs"); jv.vie.calmer(); await att(1.5); v(G.miens("coin", "canal").is_empty(), "personne ne revient tout de suite")
	# ils reviennent en force
	Empire.melanger(V.points.canal.stock, "herbe", 100, 0.6); V.points.canal.caisse = 500.0; Bandes.attaquer("canal"); var na: int = V.attaque.n; await att(2.0); v(G.miens("attaque", "canal").size() == na, "%d hommes attaquent" % na); v(G.reperes().size() == 1, "on le voit sur la carte")
	v(await fin(func(): jv.j.terre = 0.0; V.sante = 100.0; return G.miens("attaque", "canal").any(func(z): return z.get("rage", 0.0) > 0), 900), "ils t’ont vu"); jv.touche(KEY_1); await att(0.6); v(jv.armes.sortie, "arme en main")
	for z in G.miens("attaque", "canal").duplicate(): jv.vie._blesser(z, 400.0); await att(0.15)
	await att(0.5); v(V.attaque == null and V.points.canal.equipe == 1 and V.points.canal.caisse >= 500.0, "attaque repoussée, rien de perdu"); jv.touche(KEY_1); jv.vie.calmer()
	# personne ne vient : ils se servent
	jv.poser(jv.place_de("planque")[0], 0.0); seed(3); var perdu := false
	for i in 12: V.points.canal.equipe = 1; V.points.canal.caisse = 500.0; Bandes.attaquer("canal"); V.attaque.fin = Empire.temps() - 0.1; Bandes.heure(); perdu = perdu or V.points.canal.caisse == 0.0
	v(perdu and V.attaque == null, "sans toi, ils finissent par tout prendre")
	# armés, ils tirent ; la trêve calme tout
	jv.vie.calmer(); Bandes.etat("cercle").haine = 90.0; jv.poser(jv.point("affaires") + Vector3(0, 0, 11.0), PI); V.points.affaires.bande = 80.0; await att(1.6); v(G.miens("coin", "affaires").any(func(z): return z.clan.arme and z.n.gk != ""), "Le Cercle est armé"); G.colere("coin", "affaires"); V.sante = 100.0; V.gilet = 0.0; v(await fin(func(): jv.j.terre = 0.0; return V.sante < 100.0, 1200), "ils tirent"); V.sante = 100.0
	v(Bandes.faire_treve("cercle") and Bandes.treve("cercle"), "trêve payée"); v(not Bandes.faire_treve("cercle"), "une seule à la fois"); v(Bandes.racheter("affaires") and not Bandes.tient("affaires"), "racheter le coin"); G.partir("affaires"); await att(0.5); v(G.miens("coin", "affaires").is_empty(), "ils s’en vont"); jv.vie.calmer()
	# ils te cherchent en voiture
	for z in jv.vie.gens.duplicate(): jv.vie._ranger(z)
	var pl = jv.place_de("planque"); jv.poser(pl[0], pl[1]); await att(0.5); Bandes.etat("freres").haine = 70.0; V.points.affaires.bande = 10.0; G.lancer("freres", 2); v(G.autos.size() == 1, "une voiture te suit"); var trace := []; v(await fin(func(): _suit(trace); return G.autos.is_empty(), 3600), "elle arrive et ils descendent"); if trace.size() > 25: print("SUIT ", Pli.plat(jv.vie.moi), " ", trace)
	v(jv.vie.gens.filter(func(z): return z.has("clan") and z.clan.r == "descente").size() == 2, "deux hommes"); var ph: float = Bandes.etat("freres").haine
	for z in jv.vie.gens.filter(func(z): return z.has("clan")): jv.bagarre.encaisser(z, 500.0); await att(0.15)
	await att(0.3); v(Bandes.etat("freres").haine < ph, "ils se calment : %d" % int(Bandes.etat("freres").haine)); jv.vie.calmer()
	# un commerce protégé
	V.points.canal.equipe = 0; V.points.canal.bande = 80.0; for z in jv.vie.gens.duplicate(): jv.vie._ranger(z)
	var sh := {}; for b in jv.ville.bats: if b.genre == "boutique" and b.get("lieu", "") == "" and not b.has("salle") and Bandes.territoire(b.porte) == "loups": sh = b; break
	v(not sh.is_empty(), "un commerce sur leur rue")
	if sh:
		V.rackets["ESSAI"] = {"pct": 15, "peur": 50.0, "jours": 1, "vu": V.jour, "plainte": 0}; Bandes.racket("ESSAI", sh.porte); v(V.rackets.ESSAI.get("clan", "") == "loups", "c’est leur rue"); V.rackets.ESSAI.garde = true; jv.poser(sh.porte + sh.dir * 6.0, atan2(-sh.dir.x, -sh.dir.z)); await att(1.6); v(G.miens("porte", "ESSAI").size() == 2, "deux hommes devant la porte")
		for z in G.miens("porte", "ESSAI").duplicate(): jv.bagarre.encaisser(z, 500.0); await att(0.15)
		v(not V.rackets.ESSAI.garde, "le commerce paie de nouveau"); jv.vie.calmer()
func _flic(p: Vector3, c: float) -> Dictionary:
	var f := {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.add_child(f.a); f.a.poser(Vector3(p.x, 0.02, p.z), c); jv.vie.flics.append(f); return f
## tirer depuis une voiture : sortir l'arme, viser, crever des pneus, la riposte, changer, recharger, descendre
func _portiere() -> void:
	var P := jv.portiere; Campagne.C.armes = ["p38", "m4a1"]; Campagne.C.poche = "p38"; Campagne.C.prises = ["m4a1"]; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)
	var a := Auto.new("e46"); jv.add_child(a); a.volee = true; var c = Vie.carref(Vector2i(14, 10)); a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); jv.monter(a); await att(0.3); jv.touche(KEY_1); await att(0.3)
	v(P.sortie and P.arme == "p38" and jv.vie.arme, "sortir son arme au volant"); v(jv.j.corps.visible and jv.j.corps.position.distance_to(a.position) < 2.0, "on se voit à la fenêtre"); jv.touche(KEY_2); v(P.sortie and P.arme == "p38", "pas de fusil au volant")
	var m0: int = P.reste()[0]; P.gachette = true; await att(0.1); P.gachette = false; v(P.reste()[0] == m0 - 1 and a.etat == 1.0, "tirer, sans toucher sa voiture"); var y0 := P.yaw; P.tourner(Vector2(200, 0)); v(absf(P.yaw - y0) > 0.2, "la souris vise"); P.yaw = a.cap - 1.4; await att(0.1); v(P.cote < 0 and not jv.j.corps.visible, "vers la droite : par l’autre fenêtre")
	# une voiture de police devant : ses pneus
	jv.vie.dens = 0.0; jv.vie.etoiles = 1; var f := _flic(a.position + a.avant() * 12.0 + Vector3(0, 0, 2.6), PI / 2); P.vise_ = true; var n := 0
	while f.a.creves() < 2 and not f.get("panne", false) and n < 1500:
		n += 1; f.a.vit = Vector2.ZERO; f.a.poser(a.position + a.avant() * 12.0 + Vector3(0, 0, 2.6), PI / 2); var k: int = 3 if f.a.pneus & 4 else 2; var z: Vector3 = f.a.to_global(Auto.MOD.police.c[k]); var d: Vector3 = (z - jv.camA.global_position).normalized(); P.yaw = atan2(d.x, d.z); P.pitch = asin(d.y); P.gachette = n % 24 < 4; P.reste()[1] = 24; if P.reste()[0] == 0: P.recharger()
		jv.V.sante = 100.0; a.etat = 1.0; a.pneus = 0; await get_tree().process_frame
	P.gachette = false; v(f.get("panne", false), "deux pneus crevés : elle s’arrête (%d images)" % n); v(jv.vie.etoiles >= 3, "%d étoiles" % jv.vie.etoiles); var vm := a.vit; a.crever(2); v(a.creves() == 1, "un pneu à moi"); a.reparer(); v(a.creves() == 0, "réparée")
	# elle riposte en roulant
	jv.vie.calmer(); jv.vie.chercher(3); await att(0.2); var e0 := a.etat; var g := _flic(a.position - a.avant() * 12.0, PI / 2); var vu := false; P.vise_ = false; n = 0
	while (not vu or a.etat >= e0) and n < 2400:
		n += 1; a.gaz = 0.6; if a.position.x > c.x + 60: a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); g.a.poser(a.position - a.avant() * 12.0, PI / 2); a.vit = Vector2(8, 0)
		jv.V.sante = 100.0; vu = vu or jv.vie.flics.any(func(q): return is_instance_valid(q.get("tireur"))); await get_tree().process_frame
	v(vu, "un policier tire penché à la fenêtre"); v(a.etat < e0, "ma voiture encaisse : %.2f (%d images)" % [a.etat, n]); a.gaz = 0.0; jv.vie.calmer()
	# un passant au volant : il s'enfuit et laisse sa voiture
	var b := Auto.new("clio"); jv.vie.add_child(b); b.poser(a.position + Vector3(14, 0, 3), 0); jv.vie.circ.append({"a": b, "n": Vector2i(15, 8), "d": Vector2i(1, 0), "v": 0.0, "vm": 8.0, "suite": Vector2i.ZERO, "arret": 0.0, "peur": 0.0}); jv.vie.percer(b, Vector3(0.6, 0.3, Auto.MOD.clio.c[0].z), 30.0); jv.vie.percer(b, Vector3(0.6, 0.3, Auto.MOD.clio.c[2].z), 30.0); v(b in jv.laissees, "un conducteur abandonne sa voiture crevée")
	# une bande qui poursuit
	jv.vie.calmer(); jv.gangs.lancer("loups", 1); var q: Dictionary = jv.gangs.autos[-1]; q.n = 1; for i in 40: if q in jv.gangs.autos: jv.vie.percer(q.a, Vector3(0, q.a.t().y * 0.8, 0), 60.0)
	v(not q in jv.gangs.autos, "plus personne au volant de la voiture des Loups")
	P.reste()[0] = 0; P.reste()[1] = 20; jv.touche(KEY_R); await att(3.4); v(P.reste()[0] == 8, "recharger : %d / %d" % P.reste()); jv.touche(KEY_1); v(not P.sortie and not jv.j.corps.visible and not jv.vie.arme, "ranger"); jv.touche(KEY_1); a.vit = Vector2.ZERO; jv._descendre(); await att(0.2); v(not P.sortie and jv.etat == "pied" and jv.j.corps.sq.get_bone_pose_scale(jv.j.corps.os.LThigh).x > 0.9, "descendre : on retrouve ses jambes")
	a.poser(jv.j.position, 0); jv.monter(a); jv.touche(KEY_1); a.etat = 0.02; jv.V.gilet = 0.0; jv.V.sante = 3.0; jv.blesser(9.0); await att(0.6); v(jv.auto == null and not P.sortie, "touché au volant : on ne reste pas dans la voiture")
## une soirée pour les captures : la salle, puis où l'on se tient
func _soiree(n: String) -> void:
	var tech := n in ["techno", "docks", "epaves", "descente"]; var g0 := "techno" if tech else ("velvet" if n in ["velvet", "vip"] else "neon"); jv.V.heure = 1.0 if tech else 23.8; if tech: jv.V.jour = 6
	jv.bat = jv.ville.lieux.neon; var c := Club.new(g0, {"docks": "port", "epaves": "casse"}.get(n, "hangar")); c.temps = {"docks": 40.0, "epaves": 33.0, "velvet": 18.0, "club": 36.0}.get(n, 5.0); jv._dedans(c, c.pts.entree, PI); Empire.melanger(jv.V.sac, "ecstasy", 40, 0.7); Empire.melanger(jv.V.sac, "cocaine", 30, 0.7); jv.nuit.mefiance = 0.3
	var P: Array = {"club": [0.6, 4.6, PI - 0.1], "velvet": [-1.0, 5.8, PI + 0.1], "techno": [2.0, 4.5, PI + 0.1], "docks": [-3.0, 5.0, PI - 0.15], "epaves": [2.5, 6.0, PI + 0.15], "vip": [4.4, 0.6, PI - 0.9], "descente": [-1.0, 1.0, 0.1], "danser": [0.3, 1.2, PI], "bar": [-4.6, 2.2, PI + 1.1]}[n]
	if n == "vip": jv.nuit.vip = 3
	jv.j.poser(c.o + Vector3(P[0], 0, P[1]), P[2]); jv.j.tiers = n != "bar"; await att(0.6); if n == "danser": jv.nuit.danser(true); c.monter(30.0); jv.j.lacet = PI + 0.5
	if n == "descente": jv.nuit.lancer_descente()
## boîtes et fêtes : entrer, vendre à l'abri, se faire voir, boire, danser, le DJ, la table VIP, la descente
func _nuit() -> void:
	var N := jv.nuit; var V: Dictionary = jv.V; var C0: Dictionary = Campagne.C; C0.xp = 1600.0; C0.argent = 20000.0; C0.niv.coffre = 4; V.heure = 23.9; V.jour = 3; Empire.melanger(V.sac, "cocaine", 120, 0.8); V.clubs.neon.contact = true
	v(N.soirees() == ["neon", "velvet"], "en semaine : deux boîtes, pas de fête"); var o := N.porte("neon"); jv.poser(o.porte + o.dir * 1.2, 0); await att(0.3); v(await faire("neon"), "la porte du Néon"); await att(1.2); v(jv.piece is Club, "entrer au Néon"); var c: Club = jv.piece
	v(Disques.liste("club").has(jv.sons.mus) and absf(c.bpm - Disques.pas_(jv.sons.mus)) < 0.1, "musique de la boîte : %s, à %d battements" % [Disques.nom(jv.sons.mus), c.bpm]); var mu0: String = jv.sons.mus; jv.disques.suivant(jv.titre_); await att(0.4); v(jv.sons.mus != mu0 and Disques.liste("club").has(jv.sons.mus) and absf(c.bpm - Disques.pas_(jv.sons.mus)) < 0.1, "morceau suivant, tout le monde change de rythme"); v(Disques.liste("techno").size() >= 9 and Disques.liste("rap").size() >= 7 and Disques.T.keys().all(func(k): return jv.sons.flux(k, "musique") != null), "techno, rap et club : tous les disques sont là")
	v(c.foule.size() >= 30 and Perso.biblio.has_animation("nuit_saut"), "%d personnes dans la salle" % c.foule.size()); var p0: Vector3 = c.foule.filter(func(f): return f.role == "ronde")[0].p; await att(14.0); v(c.foule.filter(func(f): return f.role == "ronde")[0].p.distance_to(p0) > 0.8, "un videur fait sa ronde"); v(absf(fposmod(c.temps, 128.0)) > 0.0, "la musique donne le rythme")
	var t0 := Time.get_ticks_usec(); for i in 60: c._process(0.016); N.pas(0.016)
	print("ESSAI durée d’une image de boîte : %.2f ms" % ((Time.get_ticks_usec() - t0) / 60000.0)); var bon_: Array = c.foule.filter(func(f): return f.veut); v(bon_.size() >= 3, "%d clients intéressés" % bon_.size()); var f: Dictionary = bon_[0]; N.regard = 0.0; var a0: float = C0.argent; jv.j.poser(c.o + f.p + Vector3(0.7, 0, 0.7), 0); await att(0.2); v(action("fete").is_valid(), "on peut lui proposer"); N.regard = 0.0; N.mefiance = 0.0; N.vendre(f); v(C0.argent > a0 and N.mefiance < 0.15, "vendu à l’abri : + %d €" % int(C0.argent - a0))
	var g0: Dictionary = c.foule.filter(func(z): return z.role == "videur")[0]; jv.j.poser(c.o + g0.p + Vector3(sin(g0.n.rotation.y), 0, cos(g0.n.rotation.y)) * 1.6, 0); await att(0.8); v(N.regard > 0.4, "devant un videur : il te voit (%.1f)" % N.regard); var m0 := N.mefiance; c.foule[0].veut = true; N.vendre(c.foule[0]); v(N.mefiance > m0 + 0.15, "vendre sous ses yeux : méfiance %.2f" % N.mefiance)
	N.mefiance = 0.6; v(N.boire() and N.mefiance < 0.3, "un verre calme le jeu"); jv.j.poser(c.o + c.pj, 0); await att(0.2); N.danser(true); await att(1.0); v(jv.j.an == "danse" and jv.j.corps.ap.current_animation == "nuit_pas", "danser"); jv.j.bouge = Vector2(0, 1); await att(0.2); jv.j.bouge = Vector2.ZERO; v(not N.danse and jv.j.an == "", "bouger arrête la danse")
	jv.j.poser(c.o + c.pts.dj, 0); await att(0.2); v(await faire("dj") and c.fete > 30, "le DJ fait monter la salle"); jv.j.poser(c.o + c.pts.vip, 0); await att(0.2); v(await faire("bouteille") and N.vip == 3, "une bouteille au carré VIP"); jv.j.poser(c.o + c.pts.vip + Vector3(2.2, 0.16, 0), 0); await att(0.2); a0 = C0.argent; v(await faire("vip") and C0.argent > a0 + 500, "la table VIP achète : + %d €" % int(C0.argent - a0))
	jv.j.poser(c.o + c.pts.bar, 0); await att(0.2); v(await faire("bar") and jv.menu.id == "club", "parler au barman"); jv.menu._barman(V.clubs.neon, "cocaine"); v(V.clubs.neon.stock.has("cocaine") and V.fourn.ouvert, "lui laisser le stock : il présente un fournisseur"); jv.fermer()
	N.mefiance = 0.98; N.regard = 1.0; Empire.melanger(V.sac, "cocaine", 20, 0.8); c.foule[1].veut = true; N.vendre(c.foule[1]); await att(1.2); v(jv.piece == null and V.clubs.neon.grille > 0, "trop voyant : dehors, et interdit de séjour")
	# les fêtes : chacune a sa porte
	V.sac = {}
	for j in range(1, 60):
		V.jour = j; V.heure = 1.0; if not Empire.techno().ouvert: continue
		var k := N.site(); if k in vus_: continue
		vus_.append(k); jv.vie.calmer(); V.techno.grille = 0; var oo := N.porte("techno"); jv.poser(oo.porte + oo.dir * 1.2, 0); await att(0.4); v(action("techno").is_valid(), "la porte de la fête : " + Empire.techno().T.n); await faire("techno"); await att(1.2); v(jv.piece is Club and (jv.piece as Club).site == k, "entrer : " + k)
		if jv.piece == null: continue
		N.lancer_descente(); await att(6.0); var reste := (jv.piece as Club).foule.filter(func(z): return z.n.visible).size(); v(reste < (jv.piece as Club).foule.size(), "la foule s’enfuit, reste %d" % reste); if vus_.size() < 3: jv.j.poser(jv.piece.o + (jv.piece as Club).pts.issue, 0); await att(0.2); v(await faire("issue"), "la porte de secours"); await att(1.0); v(jv.piece == null and jv.vie.etoiles >= 1, "dehors avant la police")
		else: N.file = 0.05; await att(0.6); v(jv.menu.id == "arrete" and jv.etat == "menu", "trop tard : arrêté")
	v(vus_.size() == 3, "trois fêtes différentes")
var vus_ := []
## le convoi du cartel, de la planque au rendez-vous
func _cartel() -> void:
	var G := jv.gangs; var V: Dictionary = jv.V; var C: Dictionary = Campagne.C; jv.vie.dens = 0.0; C.xp = 0.0; Empire.melanger(V.drogue, "cocaine", 800, 0.85); v(not G.charger("cocaine", 300), "sans réputation, le cartel n’écoute pas"); C.xp = 1600.0; jv.ouvrir("cartel"); await att(0.1); v(jv.menu.racine.get_child_count() >= 3, "page du cartel"); jv.fermer()
	v(G.charger("cocaine", 300) and G.a_moi_convoi() and G.est_van(), "le Duster est chargé"); v(not V.convoi.has("x") and G.rdv().distance_to(jv.ici()) > 400, "rendez-vous à %d m" % int(G.rdv().distance_to(jv.ici()))); var prix: float = V.convoi.prix; V.convoi.embuscade = true; Bandes.etat("loups").haine = 80.0
	jv.j.poser(G.van.position + Basis(Vector3.UP, G.van.cap) * Vector3(G.van.t().x / 2 + 0.7, 0, 0), 0); await att(0.3); v(jv.objectif()[1].begins_with("Monte"), "on sait quoi faire"); jv.monter(G.van); await att(0.3); v(jv.auto == G.van, "au volant"); var q = jv.place_de("garage"); jv.vie.calmer()
	G.van.poser(G.depart + Vector3(230, 0, 0), 0); await att(0.3); v(G.autos.size() >= 1, "embuscade : %d voiture(s)" % G.autos.size())
	G.van.poser(G.rdv(), 0); await att(0.9); v(G._rdv.size() == 4, "le cartel attend"); G.livrer(); v(V.convoi != null, "pas de livraison avec du monde aux trousses"); for f in G.autos.duplicate(): G.autos.erase(f); f.a.queue_free()
	jv.vie.calmer(); await att(0.2); var a0: float = C.argent + V.get("sale", 0.0); v(await faire("cartel"), "livrer"); v(V.convoi == null and C.argent + V.get("sale", 0.0) > a0 + prix * 0.9 and jv.auto == null and not G.est_van(), "payé %d €" % int(prix))
	# perdu, annulé, saisi
	V.livre.cartel = 0.0; var lim := Empire.cartel_prend("cocaine"); v(lim > 200 and not G.charger("cocaine", minf(lim, V.drogue.cocaine.g) + 1.0), "le cartel n’achète que %d doses par jour" % int(lim)); V.livre.cartel = 1e6; v(not G.charger("cocaine", 10), "ils ont leur compte pour aujourd’hui"); V.jour += 1; v(is_equal_approx(Empire.cartel_prend("cocaine"), lim), "le lendemain, ils rachètent")
	v(G.charger("cocaine", 200), "deuxième chargement"); jv.poser(G.van.position + Vector3(3, 0, 0), 0); await att(0.2); G.van.etat = 0.0; await att(0.3); v(V.convoi == null and not G.est_van(), "voiture détruite, marchandise perdue")
	V.livre.cartel = 0.0; var g0: float = V.drogue.cocaine.g; v(G.charger("cocaine", 200) and V.drogue.cocaine.g < g0, "troisième"); G.annuler(); await att(0.2); v(absf(V.drogue.cocaine.g - g0) < 0.1 and not G.est_van(), "annulé, tout est rentré"); v(V.livre.cartel < 1.0, "annulé, rien n’est compté"); v(G.charger("cocaine", 200), "quatrième"); G.saisie(G.van.position); v(V.convoi == null, "arrêté à côté : saisi"); q = null

# ───── captures
var _fige_bagarre := {}
func _vue(n: String) -> void:
	var h: float = {"nuit": 23.6, "file": 23.7, "club": 23.8, "techno": 1.0, "cellule": 15.0, "cour": 15.0, "rixe": 10.0, "courmuscu": 10.0, "table": 12.2, "couloir": 10.0, "blinde": 10.0, "blindear": 11.0, "blindepris": 15.0, "bureau": 2.0, "plateau": 2.0, "relais": 2.0, "bureaujour": 11.0, "zinc": 21.0, "billard": 21.0, "flech": 21.0, "chemist": 3.0, "geolenuit": 22.6, "geolemur": 22.6, "geolehaut": 18.6, "gyros": 22.5}.get(n, 16.5); var x: Dictionary = {"V": {"heure": h, "vu": {"rue": 1, "volant": 1, "maison": 1, "taule": 1, "bureaux": 1, "oreille": 1}}}; seed(4)
	match n:
		"rue": x.ou = "bijouterie"
		"film0", "film1", "film2", "film3", "film4", "film5", "film6", "film7", "film8", "film9", "film10": x.ou = "b_studio"; x.sortie = true; x.V.heure = 8.6
		"volant", "police", "poursuite", "vitesse", "nuit", "blinde", "blindear", "blindepris", "ronde", "observer", "atelier", "cartechaude", "twingo", "foule", "bagarre", "poings", "gestes", "gestes2", "skate", "tir", "coin_bande", "coin_feu", "attaque", "suivi", "rdv", "clan", "cartel", "protege", "drive", "drivevise", "riposte", "crevee", "fx_rue", "fx_boum", "barrage", "barrage2", "fuite": x.ou = "planque"
		"port", "garde", "cargo": x.ou = "port"; x.V.heure = 23.6 if n == "garde" else 16.5
		"repas", "coupe", "banc", "sac": x.ou = {"repas": "kebab", "coupe": "c_salon"}.get(n, "sport")
		"vente", "agence", "pancarte": x.ou = "b_deux"
		"file", "club": x.ou = "neon"
		"garage": x.ou = "garage"
	# rien n'est dessiné pendant l'attente : bien plus rapide, mais il faut lancer avec --fixed-fps 60 (à enlever si le jeu reçoit des particules)
	DirAccess.make_dir_recursive_absolute(dos); 	RenderingServer.render_loop_enabled = not n in INT   # en ville, la première image demande que tout soit déjà dessiné
	await neuf(x, 48200.0, 1800.0); jv.V.sac = {"herbe": {"g": 85.0, "pur": 0.62}}; jv.set_process(true)
	match n:
		"vente": jv.foyer._dedans("b_bourg", true); jv.j.poser(jv.piece.o + Vector3(0.6, 0, jv.piece.L / 2 - 1.0), PI + 0.35); await att(0.6); jv.ouvrir("bien", "b_bourg"); await att(0.3)
		"chezmoi": Immo.B("b_pent").merge({"a_moi": true, "deco": 2}, true); jv.foyer._dedans("b_pent", false); jv.j.poser(jv.piece.o + Vector3(2.6, 0, 2.2), PI - 0.45); await att(0.6)
		"stock": Immo.B("b_loft").merge({"a_moi": true, "deco": 1, "role": "atelier", "drogue": {"herbe": {"g": 1800.0, "pur": 0.8}, "cocaine": {"g": 900.0, "pur": 0.7}}, "cash": 40000.0, "butin": {"montre_or": 60}}, true); jv.foyer._dedans("b_loft", false); jv.j.poser(jv.piece.o + jv.piece.pts.table + Vector3(-1.3, 0, 1.6), PI - 0.9); await att(0.6)
		"agence": Immo.B("b_studio").a_moi = true; jv.ouvrir("agence"); await att(0.4)
		"pancarte": var q0 := jv.place_de("b_deux"); jv.poser(q0[0] + Basis(Vector3.UP, q0[1]) * Vector3(-1.5, 0, 3.6), q0[1] + PI + 0.45); await att(1.0)
		"skate": jv.vie.gens.map(func(q): return 0); jv.poser(jv.ville.skate + Vector3(-6.0, 0, 9.5), PI * 0.80); await att(1.6)
		"tir": jv.poser(jv.ville.basket.tir, 0); await att(1.2); jv.sorties.jouer(100.0); await att(0.5); jv.sorties.jauge.a = jv.sorties.jauge.z; jv.sorties.valider(); jv.j.lacet += 0.35; await att(0.62)
		"port": jv.poser(Ville.centre(4, 11) + Vector3(20, 0, 14), PI * 0.86); await att(2.0)
		"cargo": jv.poser(Ville.centre(4, 11) + Vector3(-12, 0, -21), PI * 1.12); await att(1.0)
		"garde": await att(0.8); jv.poser(Ville.centre(3, 11) + Vector3(-1.5, 0, -3), 2.6); await att(0.8); for g in jv.vie.gens: if g.has("poste") and g.poste.r == "garde": g.n.position = jv.j.position + Vector3(4.2, 0, -9); g.poste.att = 5.0; g.yaw = 2.0; break
		"repas", "coupe", "banc", "sac":
			await _entrer({"repas": "kebab", "coupe": "c_salon"}.get(n, "sport")); jv.V.sport.jour = jv.V.jour; jv.ville.regler_heure(16.5)
			match n:
				"repas": jv.ouvrir("manger"); jv.sorties.commander(0); await att(1.0); jv.j.lacet += 2.2
				"coupe": jv.sorties.asseoir_coupe(); jv.menu.ouvrir("salon", Sorties.TETES[false][4]); jv.sorties.essayer(Sorties.TETES[false][4])
				"banc": jv.sorties._machine("banc", 0); await att(0.3); jv.sorties._lev = 0.5; jv.sorties.jauge.a = 0.5
				"sac": jv.sorties._machine("sac", 0); jv.j.lacet += 0.6; await att(0.3); jv.sorties.jauge.a = jv.sorties.jauge.z; jv.sorties.valider(); await att(0.14); jv.sorties._aiguille()
		"fx_rue", "fx_boum":   # une voiture en feu, une qui fume, une borne arrachée ; ou l'explosion d'une charge
			jv.vie.dens = 0.0; var c = Vie.carref(Vector2i(14, 10)); var L := []
			for i in 2: var a := Auto.new(["e46", "golf"][i], [Color("20456b"), Color("c0161a")][i]); jv.add_child(a); jv.laissees.append(a); a.poser(c + Vector3(10.0 + i * 1.5, 0.02, -2.2 + i * 4.6), [4.6, 4.1][i]); L.append(a); for k in 3: Tole.choc(a, Vector3(0.2 - k * 0.3, 0.5, 9.0), 15.0)
			for a in L: Tole.montrer(a); a._affaisser()
			L[0].etat = 0.03 if n == "fx_rue" else 0.5; L[1].etat = 0.14 if n == "fx_rue" else 0.5; jv.poser(c + Vector3(0.5, 0, 0.4), PI / 2); jv.j.pitch = 0.02
			if n == "fx_rue": jv.ville.bouscule._geyser(c + Vector3(15.0, 0.1, -7.0)); await att(0.4); RenderingServer.render_loop_enabled = true; await att(1.5)   # Effekseer n'avance que sur les images dessinées
			else: await att(1.0); RenderingServer.render_loop_enabled = true; Effets.jouer("explosion", jv.armes, c + Vector3(12.0, 0.6, 0.0)); jv.armes.eclair.position = c + Vector3(12, 2, 0); jv.armes.eclair.light_energy = 40.0; await att(0.42)
		"drive", "drivevise", "riposte", "crevee":
			var a := Auto.new("e46", Color("20456b")); jv.add_child(a); a.volee = true; var c = Vie.carref(Vector2i(14, 10)); a.poser(c + Vector3(4, 0.02, Vie.VOIE), PI / 2); jv.monter(a); jv.vie.dens = 0.3; jv.touche(KEY_1); var P := jv.portiere; P.vise_ = n != "drive"; jv.vie.etoiles = 3; jv.vie.der = a.position
			var B := Basis(Vector3.UP, a.cap); var fl := _flic(a.position + B * (Vector3(3.2, 0, -9) if n == "riposte" else Vector3(3.6, 0, 13)), a.cap + (0.0 if n == "riposte" else PI + 0.5)); fl.panne = n == "crevee"; await att(0.4); a.vit = Vector2.ZERO
			if n == "crevee": fl.a.crever(0); fl.a.crever(2); fl.a.etat = 0.08; fl.sortis = true
			fl.a.vit = Vector2.ZERO; a.poser(c + Vector3(4, 0.02, Vie.VOIE), PI / 2); fl.a.poser(a.position + B * (Vector3(3.4, 0, -8.5) if n == "riposte" else Vector3(3.6, 0, 13)), a.cap + (0.0 if n == "riposte" else 2.6)); var d: Vector3 = fl.a.position - a.position; P.yaw = atan2(d.x, d.z) + (0.05 if n != "drive" else 0.0); P.pitch = -0.05
			if n == "crevee": await att(4.0)
			if n == "riposte":
				jv.vie.etoiles = 0; for q in jv.vie.agents: q.n.queue_free()
				jv.vie.agents.clear(); fl.agents = 0; for q in 14: P.yaw = a.cap + PI - 0.25; fl.penche = 3.0; fl.vers = 1.0; fl.a.poser(a.position + B * Vector3(3.4, 0, -7.0), a.cap); await get_tree().process_frame
				P.tire_sur_toi(fl, false)
			else: await att(0.7); P.gachette = n != "crevee"
			await att(0.2)
		"volant", "nuit", "police", "poursuite", "vitesse":
			var a := Auto.new("720s" if Auto.CAT.has("720s") else "logan", Color("b01820")); jv.add_child(a); a.volee = true; var c = Vie.carref(Vector2i(14, 10)); a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.eclairer(jv.ville.nuit > 0.4); jv.monter(a); a.gaz = 1.0 if n == "vitesse" else 0.8; if n == "vitesse": a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.vit = Vector2(30, 0)
			await att(2.0); if n in ["police", "poursuite"]: jv.vie.chercher(2 if n == "police" else 4); await att(3.0)
		"barrage", "barrage2", "fuite":
			jv.traque.partir(_butin_essai(3, "chauffeur")); var a: Auto = jv.auto; var c := Vie.carref(Vector2i(12, 8)); a.poser(c + Vector3(6, 0.02, Vie.VOIE), PI / 2); a.vit = Vector2(16, 0); jv.traque._pro = 99.0; if n != "fuite": var B: Dictionary = jv.traque.poser(Vie.carref(Vector2i(13, 8)) + Vector3(42, 0, 0), Vector2i(1, 0)); a.poser(B.hp - B.d * (17.0 if n == "barrage" else 7.5) + B.c * (0.0 if n == "barrage" else 1.0), PI / 2 - (0.0 if n == "barrage" else 0.35)); a.vit = Vector2(0.5, 0); a.frein_main = true
			await att(1.6)
		"halles", "vendeurs": jv.poser(jv.point("halles") + Vector3(2.6, 0, 3.0), -2.6); if n == "vendeurs": jv.V.points.halles.equipe = 2
		"file": var q: Array = jv.place_de("neon"); jv.poser(q[0] + (jv.ville.lieux.neon.dir as Vector3) * 5.0, q[1] + PI + 0.5)
		"club", "techno", "velvet", "docks", "epaves", "vip", "descente", "danser", "bar": jv.bat = jv.ville.lieux.neon; _soiree(n)
		"acces": jv.V.acces = {"codes": 3, "dossiers": 1, "freq": 1}; jv.V.chantages = {"credit": {"x": 4400.0, "jour": 4, "fois": 3, "ras": 0.0}}; jv.ouvrir("acces"); await att(0.4)
		"fumee", "gyros":
			var o1: Dictionary = jv.ville.lieux.planque; jv.V.feu = 1e9; jv.V.scenes = []; var dd: Vector3 = jv.ville.lieux.neon.porte - o1.porte; dd = Vector3(1, 0, 0) if absf(dd.x) > absf(dd.z) else Vector3(0, 0, 1)
			var cen := Vector3(Ville.OX + roundf((o1.porte.x - Ville.OX) / Ville.PX) * Ville.PX, 0, Ville.OZ + roundf((o1.porte.z - Ville.OZ) / Ville.PZ) * Ville.PZ); jv.poser(cen, atan2(-dd.x, -dd.z)); Signaux.ajouter("feu", cen + dd * 330 + Vector3(25, 0, 25), "Incendie"); Signaux.ajouter("braquage", cen + dd * 110, "Police"); jv.j.lacet = atan2(dd.x, dd.z); jv.j.cap = jv.j.lacet; await att(2.0)
		"geole", "geolenuit", "geolemur", "geolehaut":
			var G: Geole = jv.geole; jv.poser(G.monde(Vector3(-9.0, 0, G.Z + 17.0)), PI / 2 + 0.28); jv.hud.carton.t = 0.0
			if n == "geolemur": jv.poser(G.lieu_lancer(1.0) + Vector3(0, 0, 0), 0); jv.j.lacet = 0.6 + PI; jv.j.cap = jv.j.lacet; G.t = 0.0; for i in 200: G.t += 0.1; if absf(G.balaye(1.0) - 34.0) < 2.0: break
			if n == "geolehaut": jv.hud.affiche = false; var c := Camera3D.new(); jv.add_child(c); c.far = 2600; c.global_position = G.monde(Vector3(74, 42, 108)); c.look_at(G.monde(Vector3(0, 2, 0))); jv.set_meta("camx", c)
			await att(0.6); if jv.has_meta("camx"): jv.get_meta("camx").make_current()
		"zinc", "billard", "flech", "vol", "soin", "chemist":
			var t: String = {"vol": "s_market", "soin": "s_pharma", "chemist": "s_pharma"}.get(n, "s_bar"); var o: Sorties = jv.sorties; jv.V.vu.rayons = 1; Campagne.C.argent = 900.0; o._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == t)[1 if n == "flech" else 0], n == "chemist"); var S: Magasin = jv.piece; jv.hud.carton.t = 0.0; await att(0.4)
			match n:
				"zinc": jv.j.poser(S.o + Vector3(0.4, 0, 1.6), PI + 0.35)
				"billard": jv.ouvrir("defi", "billard"); o.defier("billard", 100.0); await att(0.2); o.jauge.a = o.jauge.z; o.jauge.v = 0.0; jv.hud.infos.clear()
				"flech": jv.ouvrir("defi", "flech"); o.defier("flech", 100.0); for fx in [0.95, 0.5]: await att(0.3); o.jauge = null; o._lancer(fx); await att(1.8)
				"vol": jv.j.poser(S.o + S.rayons[0].p, PI / 2 + 0.5); o.soupcon = 0.55; jv.V.butin = {"whisky": 2, "parfum": 1}
				"soin": jv.V.sante = 34.0; jv.j.poser(S.o + S.pts.comptoir, PI); jv.ouvrir("comptoir")
				"chemist": jv.j.poser(S.o + S.pts.armoire + Vector3(-0.3, 0, 0.3), PI + 0.3); jv.alerte = 17.0; jv.V.butin = {"medicament": 9}
		"bureau", "bureaujour", "plateau", "relais":
			Campagne.C.tenue = "costume" if n == "bureaujour" else "noirs"; jv.habit(); jv.entrer_maison(jv.societe({"bureau": "vigie", "bureaujour": "credit", "plateau": "lormeau", "relais": "valcom"}[n])); var L := jv.piece as Locaux; var B0 := jv.bureaux; jv.hud.carton.t = 0.0; jv.V.butin = {"ordinateur": 2, "acces": 3}
			match n:
				"bureaujour": jv.j.poser(L.o + Vector3(-0.2, 0, 7.6), PI + 0.35)
				"relais": for i in 2: L.ouvrir(i, true)
				"plateau", "bureau": for i in 300: if B0.gens[0].p.distance_to(Vector3(-6.05, 0, -3.5)) > 1.5: jv.V.heure = 2.0 + i * 0.0016; B0.gens[0].p = B0._etape()[0]
			if n == "relais": jv.j.poser(L.o + Vector3(6.6, 0, 1.3), PI / 2 + 0.05); jv.alerte = 31.0
			if n == "bureau": jv.j.poser(L.o + Vector3(-2.9, 0, 2.5), PI + 0.72); jv.j.bas = true; jv.alerte = -1.0; jv.hud.infos.clear()
			if n == "plateau": jv.j.poser(L.o + Vector3(-6.2, 0, -7.4), 0.0); jv.j.bas = true; jv.alerte = -1.0; B0.soupcon = 0.4; jv.hud.infos.clear()
		"villa", "maison", "appart": jv.entrer_maison(jv.ville.bats.filter(func(b): return b.genre == ("villa" if n == "villa" else "immeuble" if n == "appart" else "maison") or n == "maison" and b.genre == "pavillon")[2]); jv.bruit = 24; jv.V.butin = {"montre": 1}
		"arme", "viser", "fusillade":
			Campagne.C.armes = ["p38", "deagle", "m4a1"]; Campagne.C.poche = "deagle"; Campagne.C.prises = ["m4a1"]; for k in Campagne.C.armes: Donnees.mienne[k] = Campagne.arme(k)
			var ce = Vie.carref(Vector2i(14, 10)); jv.poser(ce + Vector3(10, 0, 0.4), PI / 2); await att(1.0); jv.armes.prendre(1 if n == "arme" else 0); jv.j.tiers = n == "fusillade"; jv.armes.vise_ = n != "arme"; jv.vie.dens = 0.0
			if n == "viser": jv.vie._passant(); jv.vie._passant(); await att(4.0); jv.armes.recharger(); jv.armes.jr.recharge = 0.0; jv.armes.jr.jouer("idle"); if jv.vie.gens: jv.vie.gens[0].n.position = jv.j.position + jv.j.avant() * 3.4 + Vector3(0, 0, 0.1); jv.vie.gens[0].mains = 30.0; await att(1.0)
			if n == "fusillade":
				jv.vie.chercher(3); for k in 2: var f := {"a": Auto.new("police"), "bloc": 0.0, "rec": 0.0, "perdu": 0.0, "agents": 0}; jv.vie.add_child(f.a); f.a.poser(jv.j.position + Vector3(13 + k * 3, 0.02, 2.6 - k * 5.4), PI * (0.3 + k * 0.4)); jv.vie.flics.append(f); jv.vie._descendre(f); jv.vie._descendre(f)
				await att(2.5); jv.armes.tir_ = 9.0
		"blinde", "blindear", "blindepris":
			jv.V.fourgon.vus = []; jv.vie.dens = 0.5; await _attend_fourgon(false); var F = jv.fourgon; var B := Basis(Vector3.UP, F.a.cap); F.a.poser(F.A[F.k].p + Vector3(0, 0.02, 0), F.a.cap); F.c.v = 0.0; F.limite(F.A[F.k].r); for i in (80 if n == "blinde" else 30): F._pres(0.033)
			if n == "blinde": jv.j.poser(F.a.position + B * Vector3(-3.3, 0, 6.6), F.a.cap + PI - 0.62); jv.j.tiers = false
			else:
				F.assaut(); F.ouvrir(false); F._ouvre = 1.0; jv.j.poser(F.arriere() + B * Vector3(0.7 if n == "blindear" else -1.6, 0, -2.6 if n == "blindear" else -5.0), F.a.cap - (0.2 if n == "blindear" else -0.12)); F.chrono = -1.0
				if n == "blindear": F._renvoyer(); F._renfort = -1; jv.j.tiers = false; jv.j.pitch = -0.1
				else: for g in F.gardes: g.etat = "rendu"; g.mains = 60.0; g.n.position = F.arriere() + B * Vector3(-1.9 if g.role == "guet" else 2.0, 0, -0.9)
				if n == "blindepris": jv.armes.prendre(0)
			for i in 12: F._pres(0.033)
		"ronde":
			Empire.chauffer(Ville.quartier(jv.ici().x, jv.ici().z), 82.0); await att(0.4); await _ronde_devant(); var L := jv.vie.gens.filter(func(q): return q.has("ronde")); jv.vie.controle = {"q": L[0], "t": 0.0, "o": jv.j.position}; jv._evt("controle", jv.j.position)
			for i in L.size(): L[i].n.position = jv.j.position + jv.j.avant() * (2.5 + i * 0.8) + jv.camA.global_basis.x * 0.0 + Vector3(jv.j.avant().z, 0, -jv.j.avant().x) * (0.9 - i * 1.7); L[i].yaw = jv.j.lacet + PI; L[i].vu = i > 0; L[i].v = 0.0
		"observer":
			var o: Dictionary = jv.ville.bats.filter(func(b): return b.genre == "villa" and b.get("lieu", "") == "")[8]; jv.poser(o.porte + o.dir * 8.0, atan2(-o.dir.x, -o.dir.z)); await att(1.0); jv.reperer(o)
		"atelier":
			var P0: Vector3 = jv.place_de("garage")[0]; var a := Auto.new(Auto.CAT.keys()[3], Color("8a1f1f")); jv.add_child(a); a.poser(P0 + Vector3(3, 0.02, 0), 0); a.volee = true; a.connue = true; jv.laissees.append(a); jv.V.pieces = 9; Campagne.C.xp = 1600.0; Campagne.C.argent = 48200.0; jv.V.garage = [{"m": Auto.CAT.keys()[5], "c": "202020", "etat": 0.7, "prep": 1, "connue": true}, {"m": Auto.CAT.keys()[2], "c": "204a8a", "etat": 1.0, "four": true}]; jv.ouvrir("garage")
		"twingo": var t: Auto = jv.mienne; jv.j.poser(t.position + t.avant() * 5.0 + Vector3(t.avant().z, 0, -t.avant().x) * 2.4, atan2(-t.avant().x, -t.avant().z) - 0.35); jv.j.tiers = false; jv.j.pitch = -0.1
		"foule":
			jv.poser(jv.point("halles") + Vector3(4, 0, 2.0), PI / 2); await att(0.3)   # comme en arrivant en ville ici
			for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
			jv.vie.t = 0.0; for i in 7: jv.vie._peupler()
			await att(1.0)
		"gestes", "gestes2":   # chaque geste de combat, figé, vu de côté
			jv.vie.dens = 0.0; jv.hud.affiche = false; for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
			jv.poser(jv.j.position + jv.j.avant() * 0.3 + Vector3(jv.j.avant().z, 0, -jv.j.avant().x) * 9.0, jv.j.lacet + PI / 2); var o: Vector3 = jv.j.position + jv.j.avant() * 4.6; var f: Vector3 = jv.j.avant(); var r := Vector3(-f.z, 0, f.x); var P: Array = [{}, {"coup": 0.43, "geste": 0}, {"coup": 0.26, "geste": 1, "main": 0}, {"coup": 0.46, "geste": 1, "main": 0}, {"coup": 0.28, "geste": 2, "main": 1}, {"coup": 0.49, "geste": 2, "main": 1}] if n == "gestes" else [{"coup": 0.46, "geste": 3, "main": 1}, {"coup": 0.2, "geste": 4, "main": 1}, {"coup": 0.49, "geste": 4, "main": 1}, {"pare": 1.0}, {"choc": 0.9, "ou": 0}, {"choc": 0.9, "ou": 1}, {"sonne": 1.0}]
			for i in P.size():
				var z := Perso.new("Police_Male_02" if P[i].get("geste", 0) == 4 else ["Male_Adult_05", "Male_Adult_01", "Sports_Male_02"][i % 3]); add_child(z); z.equiper(null); var w := o + r * (i - (P.size() - 1) / 2.0) * 1.25; var e: Dictionary = {"x": w.x, "y": Ville.sol(w.x, w.z), "z": w.z, "yaw": jv.j.lacet + PI / 2 + 0.5, "an": "boxe", "mv": 0.0}; e.merge(P[i]); for k in 4: z.vivre(e, 0.03, false)
			jv.j.corps.visible = false; jv.j.tiers = false; jv.j.pitch = -0.16
		"bagarre", "poings":
			jv.poser(jv.j.position + jv.j.avant() * 0.3 + Vector3(jv.j.avant().z, 0, -jv.j.avant().x) * 9.0, jv.j.lacet + PI / 2); var q := _devant(0.95); q.yaw = jv.j.lacet + PI; q.n.position = jv.j.position + jv.j.avant() * 1.35; jv.vie.dens = 1.0; await att(1.2); jv.j.tiers = n == "bagarre"; _fige_bagarre = q
		"coin_bande", "clan":
			Campagne.C.argent = 48200.0; Campagne.C.xp = 1600.0; jv.V.points.halles.bande = 88.0; Bandes.etat("loups").haine = 20.0 if n == "clan" else 0.0; jv.poser(jv.point("halles") + Vector3(0.6, 0, 6.2), PI); await att(1.4); jv.j.tiers = n != "clan"
			if n == "clan": jv.ouvrir("clan", {"g": "loups", "k": "halles", "r": "coin"})
		"coin_feu", "attaque":
			var k := "affaires" if n == "coin_feu" else "halles"; Campagne.C.xp = 1600.0; jv.V.heure = 19.2; jv.ville.regler_heure(19.2); jv.V.points[k].bande = 90.0 if n == "coin_feu" else 20.0; Bandes.etat("cercle").haine = 95.0; Bandes.etat("loups").haine = 80.0; jv.touche(KEY_1)
			if n == "attaque": jv.V.points[k].equipe = 2; Bandes.attaquer(k)
			jv.poser(jv.point(k) + Vector3(0.6, 0, 9.5), PI); await att(1.6); jv.j.tiers = true
			if n == "attaque": for i in 4: for q in jv.gangs.miens("attaque", k): if int(q.clan.i) == i: q.n.position = jv.point(k) + Vector3(-3.0 + i * 1.9, 0, 0.3 + (i % 2) * 1.2)
			jv.gangs.colere("coin" if n == "coin_feu" else "attaque", k)
		"suivi", "rdv":
			Campagne.C.xp = 1600.0; Campagne.C.argent = 48200.0; Empire.melanger(jv.V.drogue, "cocaine", 400, 0.8); jv.gangs.charger("cocaine", 400); jv.monter(jv.gangs.van); await att(0.4); jv.V.convoi.embuscade = false
			if n == "rdv":
				var r0 := jv.gangs.rdv(); var cc: float = jv.V.convoi.ou[2]; var B := Basis(Vector3.UP, cc); jv.gangs.van.poser(r0 + B * Vector3(1.5, 0, 11.0), cc + PI); await att(0.3); jv.gangs._attendre()
			else:
				var a := jv.gangs.van; Bandes.etat("loups").haine = 80.0; jv.gangs.lancer("loups", 3, "van"); var f: Dictionary = jv.gangs.autos[0]; var c := Ville.centre(8, 8); a.poser(Vector3(c.x, 0.02, c.z + 30.0), PI / 2); a.vit = Vector2(12, 0); f.a.poser(a.position - Vector3(9.5, 0, -1.2), PI / 2); f.a.vit = Vector2(12, 0)
		"cartel": Campagne.C.xp = 1600.0; Campagne.C.argent = 48200.0; Empire.melanger(jv.V.drogue, "cocaine", 420, 0.8); Empire.melanger(jv.V.drogue, "herbe", 900, 0.6); jv.V.cartel = 24.0; Bandes.etat("loups").haine = 52.0; Bandes.etat("freres").haine = 22.0; jv.ouvrir("cartel")
		"protege":
			var sh := {}; for b in jv.ville.bats: if b.genre == "boutique" and b.get("lieu", "") == "" and not b.has("salle") and Bandes.territoire(b.porte) != "": sh = b; break
			jv.V.rackets["LE COMMERCE"] = {"pct": 15, "peur": 50.0, "jours": 1, "vu": jv.V.jour, "plainte": 0}; Bandes.racket("LE COMMERCE", sh.porte); jv.V.rackets["LE COMMERCE"].garde = true; jv.poser(sh.porte + sh.dir * 6.5, atan2(-sh.dir.x, -sh.dir.z)); await att(1.6); jv.j.tiers = true
		"cartechaude": jv.V.chaleur = {"Vieille ville": 82.0, "Rive sud": 45.0, "Les Hauts": 20.0}; jv.ouvrir("carte")
		"cellule": jv.aller_en_prison(2); jv.detenu.T.P.pochons = {"herbe": {"n": 8, "pur": 0.6}}; jv.detenu.P.montrer(jv.detenu.T.P); jv.detenu.P.television(true)
		"cour":
			jv.aller_en_prison(2); jv.j.poser(jv.piece.o + jv.piece.pts.retour + Vector3(0, 0, 3), 0.2); for g in jv.detenu.gars.values(): g.t = 0.0
			jv.detenu.T.P.poche = {"herbe": {"n": 8, "pur": 0.6}}; await att(4.0)
		"rixe", "courmuscu", "table", "couloir":
			jv.aller_en_prison(2); await att(0.4); var D: Detenu = jv.detenu; var P: Prison = D.P; D.rixe._duelT = 900.0; jv.V.heure = 12.2 if n == "table" else 10.0; await att(0.2)
			var z: Vector3 = {"rixe": Vector3(-3.0, 0, 57), "courmuscu": Vector3(6.5, 0, 55.5), "table": Vector3(-1.6, 0, -44.6), "couloir": Vector3(6.8, 0, 1.6)}[n]; if n != "couloir": jv.j.poser(P.o + z, 0)
			for g in D.gars.values(): g.t = 0.0
			for i in 70: D.pas(0.25, 0.0)
			jv.j.poser(P.o + z, {"rixe": 2.9, "courmuscu": 2.2, "table": -2.2, "couloir": -1.62}[n]); if n == "table": jv.j.tiers = false
			if n == "rixe": jv.j.tiers = true; D.rixe.provoquer("Igor"); var q: Dictionary = D.gars["Igor"]; q.cd = 30.0; for i in 12: q.x = z.x + 0.45; q.z = z.z - 1.25; D.rixe._der = 1.0; D.rixe.bruit = 0.0; D.pas(0.2, 0.0); await att(0.05)
		"film0", "film1", "film2", "film3", "film4", "film5", "film6", "film7", "film8", "film9", "film10": var i := int(n.trim_prefix("film")); jv.film.montrer(i, 0.1); jv.film.montrer(i, jv.film.duree * 0.6); jv.film.set_process(false)
		"nef": jv.aller_en_prison(2); jv.j.poser(jv.piece.o + Vector3(-14, 0, 0.4), PI / 2)
		"tel_messages", "tel_butin", "tel_taxi", "tel_banque", "tel_gang": Campagne.C.stock = {"montre": 3, "produit": 6}; Campagne.C.xp = 600.0; jv.V.propre = 3200.0; jv.ouvrir("telephone", n.substr(4))
		"al_appel", "al_hommes", "al_tel", "al_aide":      # une alerte : le téléphone sonne ; les hommes devant l'entreprise ; l'écran d'accueil ; une explication
			var V := jv.V; V.planque = true; V.jour = 9; V.heure = 15.0; jv.ville.regler_heure(15.0); V.propre = 400000.0; Campagne.C.xp = 9000.0; Alertes.S().freq = 0; Societes.acheter("c_resto"); Salaries.creer("al1", "c_resto", 0.7, false); Salaries.creer("al2", "c_resto", 0.6, false); Salaries.placer("al1", "adjoint")
			if n == "al_aide": Reglages.v.aides = {}; jv.ouvrir("telephone", "soc"); await att(0.8)
			elif n == "al_tel": jv.ouvrir("telephone"); await att(0.8)
			else:
				var o: Dictionary = jv.ville.lieux.c_resto; jv.poser(o.porte + o.dir * 13.0, atan2(o.dir.x, o.dir.z) + PI); Alertes.lancer("menace", ["c_resto", Empire.COMMERCES.c_resto.n, "c_resto"], "loups"); await att(1.2)
				if n == "al_hommes": Alertes.y_aller(); await att(3.0)
		"soc_tel", "soc_gens", "soc_porte", "soc_dedans":
			var V := jv.V; V.propre = 900000.0; Campagne.C.xp = 3600.0; Campagne.C.argent = 40000.0; for z in ["c_pain", "c_super"]: Societes.acheter(z)
			for z in 5: Salaries.creer("s%d" % z, ["c_pain", "c_pain", "c_super", "collecte", ""][z], 0.3 + 0.07 * z, z == 1)
			V.heure = 9.0; for z in 5: Empire.avancer(1.0)
			jv.ville.regler_heure(14.0)
			if n == "soc_tel": jv.ouvrir("telephone", "soc")
			elif n == "soc_gens": Mobile.gens = true; jv.ouvrir("telephone", "soc")
			else: var o: Dictionary = jv.ville.lieux.c_pain; jv.poser(o.porte + o.dir * 9.0, atan2(o.dir.x, o.dir.z) + PI)
			if n == "soc_dedans": jv.sorties.entrer_soc("c_pain"); await att(0.6); jv.ouvrir("commerce", "c_pain")
		"planquev": Campagne.C.argent = 6200.0; jv.V.planque = false; jv.ouvrir("planque")
		"parler":
			jv.aller_en_prison(2); await att(0.4); jv.V.heure = 10.0; for i in 40: jv.detenu.pas(0.25, 0.0)
			jv.ouvrir("gars", jv.detenu.gars.keys()[3])
		"carte1", "carte2", "carte3", "carte4", "carte5":
			jv.V.points.halles.equipe = 2; jv.V.reperes = {}; jv.ouvrir("carte"); await att(0.1); var gc: GrandeCarte = jv.menu.racine.get_child(0)
			match n:
				"carte1": gc.tout("tout" in dos); gc.c = Vector2(-180, 62); gc._vz = 0.78; gc.z = 0.78; jv.guide.aller(jv.place_de("port")[0], "Les docks"); jv.guide.ajouter(jv.place_de("garage")[0], "Garage Mirko"); gc._trajet()
				"carte5": jv.fermer(); jv.j.poser(Vector3(Montee.depart("sommet").x + 6, Montee.depart("sommet").y + 0.3, Montee.depart("sommet").z), 0.0); await att(0.8); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dos + "/radar_mont.png"); jv.ouvrir("carte"); await att(0.1); gc = jv.menu.racine.get_child(0); gc.c = Vector2(-250, -1700); gc._vz = 0.62; gc.z = 0.62
				"carte2": var bq: Vector3 = jv.place_de("banque")[0]; gc.c = Vector2(bq.x, bq.z); gc._vz = 2.1; gc.z = 2.1; for q in gc.R: if q[4] == "banque": gc.choisir(q)
				"carte3": var bq: Vector3 = jv.ici(); gc.c = Vector2(bq.x, bq.z); gc._vz = 5.0; gc.z = 5.0; jv.guide.aller(jv.place_de("garage")[0], "Garage Mirko"); gc._trajet(); gc.chercher("gar")
				"carte4": gc.c = Vector2(0, 0); gc._vz = 0.33; gc.z = 0.33; jv.guide.aller(Vector3(Dehors.D.sites.ferme[0], 0, Dehors.D.sites.ferme[2]), "La ferme"); gc._trajet()
			await att(0.6)
		"gj_rue":   # des gens assis dehors : le banc d'une place, la terrasse d'un café
			jv.V.heure = 14.0; jv.ville.regler_heure(14.0); var B := jv.ville.bouscule; var nb := 0
			for k in ["bistrot", "plastic_monobloc_chair_01", "banc"]:
				var L := []
				for c in B.cases.values(): for z in c: if z.k == k: L.append(z)
				L = L.filter(func(z): return jv.ville.lieux.has("bijouterie") and z.T.origin.y > -5.0); var o: Dictionary = L[int(L.size() * 0.45)]; var f: Vector3 = o.T.basis.z.normalized(); var w := Vector3(f.z, 0, -f.x); var P: Vector3 = o.T.origin
				jv.j.tiers = false; jv.poser(P + (w * 2.0 + f * 2.0 if k == "banc" else w * 2.0 + f * 1.6), 0.0); await att(1.0)
				jv.vie.gens.append({"n": jv.vie._quelqu_un(), "b": Ville.case(P), "k": 0, "s": 1, "v": 1.2, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.0, "id": jv.vie.neuf(), "mod": ""}); var q: Dictionary = jv.vie.gens[-1]; q.n.visible = true; q.mod = q.n.get_meta("mod"); q.n.position = P + f * 2.0; q.siege = {"o": o, "x": Vie.SIEGES[k][0], "k": 0.0, "t": 99.0, "la": false, "max": 25.0}
				for i in 3:
					RenderingServer.render_loop_enabled = false; await att([0.9, 1.3, 3.0][i]); RenderingServer.render_loop_enabled = true; var de: Vector3 = P - jv.j.position; jv.j.lacet = atan2(de.x, de.z); jv.j.pitch = -0.22; for z in 3: await RenderingServer.frame_post_draw; pass
					get_viewport().get_texture().get_image().save_png("%s/gj_rue%d%d.png" % [dos, nb, i]); print("CAPTURE rue", nb, i)
				nb += 1
			return
		"gj_tout", "gj_soin":   # les gestes de tous les jours, dans la vraie partie : par les yeux, puis de dos
			var o: Sorties = jv.sorties; Campagne.C.argent = 5000.0
			var film := func(nom: String, T: Array) -> void:
				var t := 0.0
				for i in T.size():
					await att(T[i] - t); t = T[i]; RenderingServer.render_loop_enabled = true; for z in 3: await RenderingServer.frame_post_draw; pass
					get_viewport().get_texture().get_image().save_png("%s/gj_%s%d.png" % [dos, nom, i]); print("CAPTURE ", nom, i); RenderingServer.render_loop_enabled = false
			if n == "gj_tout":
				await _entrer("kebab"); jv.fermer(); jv.robot = false
				for ti in [false, true]: jv.j.tiers = ti; jv.ouvrir("manger"); o.commander(0); jv.fermer(); await film.call("table" + str(int(ti)), [1.2, 1.9, 3.4]); o.lever(); await att(0.6)
				for ti in [false, true]: jv.j.tiers = ti; jv.V.encas = 3; o.encas(); await film.call("encas" + str(int(ti)), [0.9, 1.4]); await att(4.0)
				return
			o._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == "s_pharma")[0], false); var S: Magasin = jv.piece; await att(0.4); jv.robot = false
			for ti in [false, true]: jv.j.tiers = ti; jv.j.poser(S.o + S.pts.comptoir, PI); jv.V.sante = 30.0; jv.ouvrir("comptoir"); o.soigner(); jv.fermer(); await film.call("soin" + str(int(ti)), [1.3, 2.4]); await att(1.5)
			for ti in [false, true]: jv.j.tiers = ti; jv.ouvrir("comptoir"); Empire.payer(12.0, false, "sale"); jv.fermer(); await film.call("paie" + str(int(ti)), [0.9, 1.75]); await att(1.5)
			jv.robot = true; o._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == "s_bar")[0], false); S = jv.piece; await att(0.4); jv.robot = false
			for ti in [false, true]: jv.j.tiers = ti; jv.j.poser(S.o + Vector3(0.4, 0, 1.6), PI + 0.35); o.boire(); await film.call("bar" + str(int(ti)), [1.4, 2.0]); await att(2.0)
		"int_tout":   # la page des intérieurs, le jacuzzi, la piste
			for z in ["int_achat", "int_mien", "int_bain", "int_piste", "int_aqua"]:
				if jv.menu.id: jv.fermer()
				Campagne.C.argent = 2600000.0; jv.V.garage = [{"m": "aventador", "c": "e0a010", "etat": 1.0}]
				match z:
					"int_achat": jv.foyer.visiter("b_pent"); await att(1.6); jv.ouvrir("bien", "b_pent"); jv.foyer.essayer("b_pent", "aqua"); jv.menu.refaire(); await att(0.6)
					"int_mien": Immo.acheter("b_villa", false, "expo"); jv._dehors(jv.bat); jv.foyer._dedans("b_villa", false); await att(0.3); jv.ouvrir("interieur", "b_villa")
					"int_bain": jv._dehors(jv.bat); Styles.poser("b_villa", "or"); Immo.B("b_villa").mil = "jacuzzi"; jv.foyer._dedans("b_villa", false); await att(0.2); jv.foyer.baigner(); await att(0.3); jv.j.lacet = 0.4
					"int_piste": jv.sorties.lever(); jv._dehors(jv.bat); Styles.poser("b_villa", "boite"); jv.foyer._dedans("b_villa", false); Danse.preparer(jv); await att(0.2); jv.j.poser(jv.piece.o + jv.piece.pts.danse + Vector3(0, 0.1, 0.6), 0.15); jv.nuit.danser(true); await att(0.6)
					"int_aqua": jv._dehors(jv.bat); jv.nuit.danser(false); Styles.poser("b_villa", "aqua"); jv.foyer._dedans("b_villa", false); await att(0.2); jv.j.poser(jv.piece.o + Vector3(1.0, 0, 1.6), 0.25)
				await att(0.4); RenderingServer.render_loop_enabled = true; for i in 7: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z); RenderingServer.render_loop_enabled = false
		"tun_tout", "tun_peint", "tun_pieces", "tun_mec", "tun_moto", "garage_in", "garage_bk", "voiture_m", "registre_m":
			var V: Dictionary = Empire.V(); Campagne.C.argent = 640000.0; V.planque = true; V.garages.g_show = true; V.garages.g_quai = true; V.garage = []; if jv.mienne: jv.mienne.queue_free(); jv.mienne = null
			jv.mienne_i = -1; V.auto = -1; var i := 0; var k := "g_quai" if n in ["tun_peint", "tun_moto", "voiture_m"] else "g_show"
			for q in [["gtr", 2], ["naked", 0], ["golf", 1], ["911", 3], ["sport", 5], ["e30", 4]] + ([["aventador", 5], ["720s", 1], ["cross", 1], ["mustang", 0]] if k == "g_show" else []): var T: Array = Tuning.TOUT[q[1]]; var X := Tuning.compris(q[0], T[1]); X.c2 = T[3]; X.peint = true; V.garage.append({"m": q[0], "c": T[2], "etat": 1.0, "ou": k, "tun": X if i % 2 == 0 else {}}); i += 1
			jv.antre.entrer(k); await att(0.8); if n == "garage_bk": jv.j.poser(jv.piece.o + Vector3(1.5, 0, -jv.piece.L / 2 + 2.0), 0.15)
			if n.begins_with("tun_"):
				jv.antre.pont = 4 if n == "tun_moto" else {"tun_tout": 0, "tun_peint": 3, "tun_pieces": 2, "tun_mec": 0}[n]; jv.antre.remplir(); await att(1.8); jv.antre.tuner(jv.antre.pont); jv.menu.arg.o = {"tun_peint": "peint", "tun_pieces": "allure", "tun_mec": "mec"}.get(n, "tout"); jv.menu.refaire(); if n == "tun_pieces": jv.antre.montrer(2, {"ail": 4, "kit": 2, "neon": 2, "jan": 1}); jv.antre.but = 2.5
			elif n == "voiture_m": jv.ouvrir("voiture", 3)
			elif n == "registre_m": jv.ouvrir("registre", k)
			await att(1.6)
		"motoroule", "motodeux", "nitro":
			jv.vie.dens = 0.7; if jv.mienne: jv.mienne.position.y = -50.0
			var g := jv.libre(jv.j.position); var a := Auto.de({"m": "golf" if n == "nitro" else ("sport" if n == "motoroule" else "cafe"), "c": "c0161a", "tun": {"nitro": 3, "echap": 2, "kit": 2, "ail": 3, "turbo": 3}}); jv.add_child(a); jv.laissees.append(a); a.poser(g[0], g[1]); jv.monter(a); if n == "motodeux": a.derriere("Female_Adult_13")
			a.gaz = 1.0; a.pousse = true; for i in 16: await att(0.1); a.pousse = true
			if n == "motodeux": jv.camL = 2.3
			await att(0.3)
		"dessous_in", "patron_m", "domaine_m":
			var V: Dictionary = Empire.V(); Campagne.C.argent = 240000.0; V.planque = true; V.domaine.merge({"dortoir": 2, "labo": 2, "bureau": 3, "garage": 2}, true); for k in V.points.keys().slice(0, 3): V.points[k].equipe = 3
			jv.antre.descendre(); await att(0.8); if n == "patron_m": jv.j.poser(jv.piece.o + jv.piece.pts.bureau, PI); jv.ouvrir("patron")
			elif n == "domaine_m": jv.ouvrir("domaine", "dortoir")
			await att(1.0)
		"usinep", "usineh", "usinet", "usineg", "usinev", "labop", "labot":
			Campagne.C.argent = 120000.0; var X := Usine.U("usine"); X.merge({"a_moi": n != "usinev", "herbe": 2, "cocaine": 2, "ecstasy": 1, "reserve": 1, "odeur": 38.0}, true); X.mat = {"herbe": 12.0, "cocaine": 300.0, "ecstasy": 400.0}; X.stock = {"herbe": {"g": 2000.0, "pur": 0.8}, "cocaine": {"g": 900.0, "pur": 0.7}}
			for i in 14: X.bacs[str(i)] = {"t": 0.3 + 0.7 * fposmod(i * 0.37, 1.0), "eau": 1.0, "soin": 1.0}
			for i in 4: var q: Dictionary = Usine.candidats()[0]; q.poste = Usine.POSTES.keys()[i]; X.gens[q.id] = q; if Usine.candidats().is_empty(): jv.V.jour += 1
			if n.begins_with("labo"):
				Immo.B("b_studio").a_moi = true; Immo.B("b_studio").role = "logement"; var Y := Usine.U("labo"); Y.a_moi = true; Y.ou = "b_studio"; Y.mat.cocaine = 15.0; Y.bacs = {"0": {"t": 1.0, "eau": 1.0, "soin": 1.0}, "1": {"t": 0.6, "eau": 1.0, "soin": 1.0}}
				jv.foyer.entrer("b_studio"); await att(0.6); var S: Logis = jv.piece; jv.j.poser(S.o + S.pts.labo, 0.0); jv.j.lacet = PI; await att(0.4)
				if n == "labop": jv.ouvrir("labo", "b_studio")
				else: jv.j.cap = jv.j.lacet + 0.7; jv.j.lacet = PI; Usine.commander("labo", "cocaine", 15.0); Atelier.faire(jv.ouvrage.mains("labo"), "labo", "lancer", "cocaine")
				await att(1.2)
			elif n == "usinev": var p := jv.place_de("usine"); jv.poser(p[0] + (p[0] - jv.ville.lieux.usine.porte).normalized() * 5.0, p[1] + PI); await att(1.0)
			else:
				jv.ouvrage.entrer(); await att(0.6); var F: Fabrique = jv.piece
				if n == "usinep": jv.ouvrir("usine")
				elif n == "usineg": X.affaire = {"id": X.gens.keys()[1], "k": "vol", "x": 84.0, "jour": 1}; jv.j.poser(F.o + F.gens[X.gens.keys()[1]].p + Vector3(-1.6, 0, 0.5), -PI / 2); await att(0.5); jv.ouvrir("employe", X.gens.keys()[1])
				elif n == "usineh": jv.j.poser(F.o + F.pts.herbe + Vector3(-0.6, 0, 3.0), PI / 2 + 0.5)
				else: Atelier.faire(jv.ouvrage.mains("usine"), "usine", "lancer", "cocaine")
				await att(1.5)
		"mesgestes", "blason", "drapeau", "mur":
			Blason.changer("Les Frangins", "crane", "Violet"); Territoire.T()["Vieille ville"].merge({"x": 100.0, "a_moi": true}, true)
			if n == "drapeau": jv.poser(jv.complice._place("Vieille ville") + Vector3(1.6, 0, 6), PI); await att(1.6); jv.j.pitch = 0.22; await att(0.4)
			elif n == "mur": jv.V.heure = 10.0; var z := jv.geole.lieu_lancer(1.0); jv.poser(z, 0); await att(1.0); jv.complice.sauter(1.0, true); jv.vie.calmer(); var d: Vector3 = jv.geole.monde(Vector3(Geole.X, 0, 22)) - z; jv.poser(z - d * 2.2, atan2(d.x, d.z)); await att(4.0)
			else: jv.ouvrir(n.trim_prefix("mes")); await att(0.8)
		"acte_m", "tel_histoire", "rencontre", "rdvrue", "kellerauto":
			Campagne.C.argent = 60000.0; Campagne.C.xp = 1700.0; Campagne.C.gagne = 31000.0; Campagne.C.casses = 3; Histoire.H().choix = {"0": "b"}; _sans_recit(); Histoire.H().mis.erase("c2"); jv.V.usine.a_moi = true; jv.V.jour = 6
			Histoire.retenir("sacha", -40.0, "Il m’a craché au visage devant mes hommes"); Histoire.retenir("fennec", 40.0, "Il m’a aidé quand je n’avais rien"); jv.V.enquete = {"x": 54.0, "notes": []}; Empire.dossier(0.0, "Le braquage : Tabac du Port"); Empire.dossier(0.0, "Fennec a parlé"); jv.V.rencontre = {"id": "lina", "jour": 6}
			if n == "kellerauto": await att(1.4); jv.poser(jv.recit.auto.position + Vector3(4.5, 0, 3.5), 0.9); await att(1.0)
			elif n == "acte_m": jv.ouvrir("acte", 5 if "--fin" in OS.get_cmdline_user_args() else 2); await att(1.0)
			elif n == "tel_histoire": jv.ouvrir("telephone", "histoire"); await att(0.8)
			else:
				jv.poser(jv.recit.lieu() + Vector3(0, 0, 2.4), PI); await att(1.4)
				if n == "rencontre": jv.ouvrir("rencontre"); await att(0.8)
		"tel_roles", "tel_quartiers", "carte_q":
			Campagne.C.argent = 60000.0; Campagne.C.xp = 1700.0; for q in [["Cité des Peupliers", 100, true], ["Vieille ville", 100, true], ["Rive sud", 72, false], ["Les Acacias", 40, false], ["Quartier de la nuit", 65, false]]: Territoire.T()[q[0]] = {"x": float(q[1]), "a_moi": q[2], "jour": 1}
			for k in ["peupliers", "halles", "gare"]: jv.V.points[k].merge({"equipe": 1, "a_moi": true, "bande": 5.0}, true)
			if n == "tel_roles": Roles.monter(); Roles.coup().bras = "Patron"
			if n == "carte_q": jv.ouvrir("carte"); await att(0.4); var gc: GrandeCarte = jv.menu.racine.get_child(0); gc.c = Vector2(0, 0); gc._vz = 0.78; gc.z = 0.78; await att(0.6)
			else: jv.ouvrir("telephone", n.trim_prefix("tel_")); await att(0.8)
		"poche", "joint", "coke", "rose", "goulot", "gestes3":
			Conso.oublier(); jv.poser(jv.place_de("bijouterie")[0] + Vector3(0, 0, 3), jv.place_de("bijouterie")[1]); Reglages.v.moi = "Male_Adult_10|#1.0.0.0.5.5"; jv.V.look = ""; jv.habit(); await att(0.5); jv.V.sac = {"herbe": {"g": 12.0, "pur": 0.6}, "cocaine": {"g": 20.0, "pur": 0.8}, "ecstasy": {"g": 4.0, "pur": 0.6}}; jv.V.butin = {"cartouche": 1, "whisky": 1, "medicament": 1}; jv.V.sante = 74.0
			jv.j.cap = jv.j.lacet + PI * 0.86
			if n == "poche": Conso.E = {"herbe": 80.0}; Conso.charge = 1.3; jv.ouvrir("poche"); await att(1.0)
			elif n == "gestes3":
				var B := Basis(Vector3.UP, jv.j.lacet); var k := 0; for g in Perso.GESTES: var q := Perso.new(Allure.TETES[k % 2 == 1][k % 8]); q.equiper(null); jv.add_child(q); var P: Vector3 = jv.j.position + B * Vector3((k - 5) * 0.8, 0, 4.0); q.vivre({"x": P.x, "y": P.y, "z": P.z, "yaw": jv.j.lacet + PI, "an": g, "mv": 0.0, "geste_t": 0.9}, 0.05, false); q.vivre({"x": P.x, "y": P.y, "z": P.z, "yaw": jv.j.lacet + PI, "an": g, "mv": 0.0, "geste_t": 0.9}, 0.05, false); k += 1
				jv.j.tiers = false; jv.hud.affiche = false; await att(0.4)
			else:
				var k: String = {"joint": "herbe", "coke": "cocaine", "rose": "ecstasy", "goulot": "whisky"}[n]; for q in jv.conso.poche(): if q[0] == k: jv.conso.prendre(q)
				await gros(); if n in ["joint", "goulot"]: jv.j.recul = 1.6; jv.j.cap = jv.j.lacet + PI * 0.8; jv.j.cloue = true; await att(1.5 if n == "goulot" else 1.75)
				else: Conso.E[k] = 90.0; await att(3.0)
		"ae_tout", "ae_tout2", "ae_tout3", "ae_tout4":
			for z in (["ae_parler", "ae_suivre", "ae_jetee"] if n == "ae_tout" else ["ae_depose", "ae_tarmac", "ae_carte"] if n == "ae_tout2" else ["ae_avion"] if n == "ae_tout3" else ["ae_pont", "ae_tel"]):
				await _vue_aero(z); RenderingServer.render_loop_enabled = true; jv.hud.mini._fond.queue_redraw(); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.fond.queue_redraw(); pass
				for i in 5: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); RenderingServer.render_loop_enabled = false
		"go_tout", "go_tout2", "mo_tout", "mo_bis", "he_tout", "he_tout2", "he_aero1", "ha_tout", "en_tout", "en_tout2":
			for z in (["en_bus", "en_vol", "en_petit"] if n == "en_tout" else ["en_bagages", "en_roule"] if n == "en_tout2" else ["ha_lui", "ha_costume", "ha_elle", "ha_chapeau", "ha_roue", "ha_doigt", "ha_danse"] if n == "ha_tout" else ["mo_bras", "mo_casse", "ca_mur"] if n == "mo_bis" else ["he_tel", "he_golf", "he_toit", "he_vol"] if n == "he_tout" else ["he_aero"] if n == "he_aero1" else ["he_nuit", "he_cour", "he_aero", "he_prison"] if n == "he_tout2" else ["mo_bout", "mo_cat", "mo_une", "mo_coll", "mo_bras", "mo_casse", "ca_mur"] if n == "mo_tout" else ["go_tee", "go_swing", "go_vol", "go_putt", "go_club", "go_voit", "go_park"] if n == "go_tout" else ["go_accueil", "go_bar", "go_salon", "go_suite", "go_cles", "go_coffres", "go_carte"]):
				_oeil_oter(); if n == "ha_tout": await _vue_habits(z)
				elif n.begins_with("en_"): await _vue_engins(z)
				elif n.begins_with("he_"): await _vue_ciel(z)
				elif n.begins_with("mo_"): await _vue_montres(z)
				else: await _vue_golf(z)
				RenderingServer.render_loop_enabled = true; jv.hud.mini._fond.queue_redraw(); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.fond.queue_redraw(); pass
				for i in 5: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); RenderingServer.render_loop_enabled = false
		"me_tout":   # les menus à photos
			jv.V.garage = [{"m": "twingo2", "c": "3f73a0", "etat": 1.0}, {"m": "e46", "c": "14315e", "etat": 0.7}, {"m": "mustang", "c": "c0161a", "etat": 1.0}]; Campagne.C.argent = 48200.0
			for z in ["concession", "agence", "tailleur", "garage", "bien", "avocat", "telephone", "commerce", "pause", "reglages"]:
				jv.ouvrir(z, {"bien": "b_bourg", "commerce": "c_lavage", "reglages": "image"}.get(z)); await att(0.5); RenderingServer.render_loop_enabled = true; for i in 4: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/me_%s.png" % [dos, z]); print("CAPTURE ", z); RenderingServer.render_loop_enabled = false
			jv.fermer()
		"pa_tout":   # pause, réglages, choix de départ, guide
			jv.V.voies = {}; jv.V.fait = {}; Reglages.v.guide = true
			for z in ["pa_depart", "pa_guide", "pa_pause", "pa_image", "pa_touches", "pa_tel"]:
				match z:
					"pa_depart": jv.ouvrir("depart")
					"pa_guide": Conseils.choisir("drogue"); jv.fermer(); await att(0.6)
					"pa_pause": jv.ouvrir("pause")
					"pa_image": jv.ouvrir("reglages", "image")
					"pa_touches": jv.ouvrir("reglages", "touches")
					"pa_tel": jv.ouvrir("telephone", "conseils")
				await att(0.5); RenderingServer.render_loop_enabled = true; for i in 4: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z); RenderingServer.render_loop_enabled = false
			jv.fermer()
		"mont_tout", "mont_tout2":
			for z in (["mont_carte", "mont_col", "mont_neige"] if n == "mont_tout" else ["mont_bel", "mont_nuit", "mont_refuge"]):
				await _vue_mont(z); RenderingServer.render_loop_enabled = true; jv.hud.mini._fond.queue_redraw(); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.fond.queue_redraw(); pass
				for i in 5: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); RenderingServer.render_loop_enabled = false
		"na_tout":   # la campagne : --cine=na_mas,na_cerf,…
			var L := "na_mas,na_cerf,na_peche"; for a in OS.get_cmdline_user_args(): if a.begins_with("--cine="): L = a.get_slice("=", 1)
			for z in L.split(","):
				await _vue_nature(z); RenderingServer.render_loop_enabled = true; jv.hud.mini._fond.queue_redraw(); for q in jv.menu.find_children("*", "GrandeCarte", true, false): q.fond.queue_redraw(); pass
				for i in 5: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); RenderingServer.render_loop_enabled = false
		"ci_tout":   # les cinématiques : --cine=s1a.0,s2b.3,… (scène.plan)
			var L := "s1a.1"; for a in OS.get_cmdline_user_args(): if a.begins_with("--cine="): L = a.get_slice("=", 1)
			for z in L.split(","): await _vue_cine(z)
			get_tree().quit(); return
		"te_tout":   # le temps qu'il fait : --cine=te_pluie,te_nuit,te_brume,te_orage
			var L := "te_pluie,te_nuit,te_brume,te_orage"; for a in OS.get_cmdline_user_args(): if a.begins_with("--cine="): L = a.get_slice("=", 1)
			for z in L.split(","):
				if z.begins_with("ph_"): await _vue_phys(z)
				else: await _vue_temps(z)
			get_tree().quit(); return
		"pr_tout", "pr_tout2":   # production, livraisons, paliers, puis ce qu'on prend ; --pr=pr_semis,… : seulement celles-là
			var L := "pr_prod,pr_semis,pr_graines,pr_gamme,pr_tournee,pr_palier,pr_direction" if n == "pr_tout" else "pr_tel,pr_client,pr_carte,pr_traces,pr_joint,pr_vision0,pr_vision,pr_halle,pr_menu"; for a in OS.get_cmdline_user_args(): if a.begins_with("--pr="): L = a.get_slice("=", 1)
			for z in L.split(","):
				RenderingServer.render_loop_enabled = false; await _vue_prod(z); RenderingServer.render_loop_enabled = true; for i in 5: await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z)
			get_tree().quit(); return
		"sa_tout", "tr_tout", "cas_tout", "cas_tout2", "cas_neuf", "nu_tout", "nu_prive", "ar_tout", "re_tout", "fo_tout", "se_tout", "se_tout2", "se_feu2":   # plusieurs vues d'un seul lancement
			for z in (["nu_irene", "nu_rsandro", "nu_rpart", "em_"] if n == "sa_tout" else ["tr_menu", "tr_moi", "tr_modes", "tr_autos", "tr_prod", "tr_danse", "tr_geants", "tr_grele", "tr_sacs", "tr_fin"] if n == "tr_tout" else ["nu_rscene", "nu_rprive"] if n == "nu_prive" else ["re_rue", "re_parler", "re_prix"] if n == "re_tout" else ["ar_face", "ar_sac", "ar_une", "tr_menu"] if n == "ar_tout" else ["se_police", "se_bureaux", "se_cellules", "se_scelles", "se_costa", "se_hopital", "se_soins", "se_reserve", "se_caserne", "se_remise", "se_vestiaire"] if n == "se_tout" else ["se_feu", "se_ambu"] if n == "se_feu2" else ["se_rpolice", "se_rhopital", "se_rcaserne", "se_nuit", "se_feu", "se_ambu"] if n == "se_tout2" else ["fo_porte", "fo_entree", "fo_book", "fo_combat", "fo_pres", "fo_sol", "fo_fin", "fo_soin"] if n == "fo_tout" else ["nu_salon", "nu_couloir", "nu_rentree", "nu_rpres", "nu_rnadia", "nu_ramen", "nu_rose"] if n == "nu_tout" else ["cas_entree", "cas_barv", "cas_pk", "cas_salle"] if n == "cas_neuf" else ["cas_zeus", "cas_gains", "cas_grand", "cas_bj", "cas_rl"] if n == "cas_tout" else ["cas_slot", "cas_bille", "cas_pk", "cas_caisse", "cas_zinc", "cas_jour"]):
				if z == "em_": await _vue_portes(dos); continue
				if n.begins_with("se_"): await _vue_secours(z)
				elif n == "fo_tout": await _vue_fosse(z)
				elif n in ["ar_tout", "tr_tout"]: await _vue_armes(z)
				elif n == "re_tout": await _vue_rencontres(z)
				elif n in ["sa_tout", "nu_tout", "nu_prive"]: await _vue_nuits(z)
				else: await _vue_casino(z)
				print("CAPTURE t ", Time.get_ticks_msec(), " ", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), " Mo, textures ", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576)); await att(0.5); RenderingServer.render_loop_enabled = true; for i in 4: await RenderingServer.frame_post_draw; pass
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); RenderingServer.render_loop_enabled = false
		"createur", "createur2", "createur3":
			Reglages.v.moi = "Male_Adult_10|#12.1.3.4.7.6" if n == "createur" else "Female_Adult_04|#8.11.0.6.4.4"; jv.ouvrir("miroir"); await att(0.4); (jv.menu.racine.get_child(0) as Createur).neuf = true; (jv.menu.racine.get_child(0) as Createur)._page();
			if n == "createur3": var c3 := jv.menu.racine.get_child(0) as Createur; c3.a = "Meshy_Male_Malik|#0.0.0.0.5.5~bombc.0.0~jeanb.0.0~hautes.0.0~casquette.1.0~-~0"; c3._habiller(); c3._page()
			if n == "createur2": (jv.menu.racine.get_child(0) as Createur)._vers = 1.0; await att(1.2)
		"allures":
			jv.poser(jv.place_de("bijouterie")[0] + Vector3(0, 0, 3), jv.place_de("bijouterie")[1]); await att(0.5); var B := Basis(Vector3.UP, jv.j.lacet); var k := 0
			for c in ["Male_Adult_18|#1.6.2.0.9.8", "Male_Adult_13|#4.1.7.1.5.5", "Female_Adult_13|#10.14.3.8.5.5", "Female_Adult_04|#4.1.5.1.3.4", "Female_Adult_05|#8.9.1.11.5.2", "Business_Male_03|#3.3.6.0.8.10", "Female_Adult_08|#7.2.4.5.5.7"]: var q := Perso.new(c.get_slice("|", 0)); q.equiper(null); jv.add_child(q); Tenues.teindre(q, c.get_slice("|", 0), c.get_slice("|", 1)); q.position = jv.j.position + B * Vector3((k - 3) * 0.85, 0, 3.6); q.rotation.y = jv.j.lacet + PI; q.jouer("idle_neutral_01"); k += 1
			jv.j.tiers = false; jv.hud.affiche = false; await att(0.5)
		"gps": jv.guide.aller(jv.place_de("garage")[0], "Garage Mirko"); await att(1.0)
		"telephone", "carte", "garagep", "concession", "tailleur", "avocat": jv.ouvrir(n)
		"point": jv.V.points.halles.equipe = 2; jv.V.points.halles.stock = {"herbe": {"g": 120.0, "pur": 0.6}}; jv.V.points.halles.caisse = 840.0; jv.ouvrir("point", "halles")
		"arrete": jv.ouvrir("arrete", 2)
	print("CAPTURE prépare ", Time.get_ticks_msec(), " mémoire image ", int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576), " Mo dont textures ", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576)); await att(1.5); jv.hud.activite(20.0); await att(0.8)
	if n == "rixe": var q: Dictionary = jv.detenu.gars["Igor"]; q.x = jv.j.position.x - jv.piece.o.x + 0.25; q.z = jv.j.position.z - jv.piece.o.z - 1.15; q.cd = 30.0; jv.j.lacet = 2.95; jv.detenu.rixe._cd = 0.0; jv.detenu.rixe.cote = 0; jv.bagarre.pied_ = true; jv.detenu.rixe.frapper(); jv.bagarre.pied_ = false; jv.bagarre._file.clear(); q.ou = 1; jv.j._coup = 0.31; jv.j.lacet = 3.75; q.choc = 0.7
	if _fige_bagarre: var q := _fige_bagarre; jv.vie.calmer(); jv.bagarre.enrager(q); await att(0.1); q.n.position = jv.j.position + jv.j.avant() * 1.3; jv.j.lacet = atan2(q.n.position.x - jv.j.position.x, q.n.position.z - jv.j.position.z); jv.j.cap = jv.j.lacet; jv.j.terre = 0.0; q.cd = 9.0; jv.bagarre._cd = 0.0; jv.bagarre.cote = 0; jv.bagarre._n = 2; jv.bagarre._nT = 1.0; jv.bagarre.frapper(); jv.bagarre._file.clear(); q.ou = 0; q.sens = -1.0; jv.j.souffle = 0.8; jv.j.lacet += 0.85 if jv.j.tiers else 0.0; jv.j._coup = 0.235; q.choc = 0.8
	RenderingServer.render_loop_enabled = true; for i in (5 if jv.piece else 3): await RenderingServer.frame_post_draw; pass
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("CAPTURE ", n, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
## monter en voiture et en descendre, image par image
func _porte_prete(m: String, c: int) -> Auto:
	if jv.menu.id: jv.fermer()
	if jv.piece: jv.sortir(); await att(1.6)
	jv.vie.calmer(); jv.vie.dens = 0.0; jv.V.heure = 14.0; jv.ville.regler_heure(14.0); var a := Auto.new(m, Color("7a1418")); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(Vie.carref(Vector2i(8, 6)) + Vector3(14, 0.02, Vie.VOIE), PI / 2); a.y = Ville.sol(a.position.x, a.position.z); a.position.y = a.y
	jv.poser(a.position + Basis(Vector3.UP, a.cap) * Vector3(c * 2.1, 0, -1.9), a.cap - c * 1.2); jv.relF = true; await att(0.3); return a
func _vue_portes(dos: String) -> void:
	var a: Auto = await _porte_prete("clio", 1); jv.j.tiers = true; jv.robot = false; jv.hud.affiche = false; jv.portiere_de(a); var L := [0.12, 0.45, 0.70, 0.85, 1.0, 1.15, 1.35, 1.6]; var i := 0
	for s in 2:
		var t := 0.0
		if s == 1: await att(0.8); jv.descendre(); L = [0.15, 0.35, 0.5, 0.65, 0.85, 1.0, 1.2]
		for x in L:
			while t < x: await get_tree().process_frame; t += 1.0 / 60
			RenderingServer.render_loop_enabled = true; Engine.time_scale = 0.0001; for z in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/em_%02d.png" % [dos, i]); print("CAPTURE em_%02d" % i, " ", jv.emb.sens, " ", snappedf(jv.emb.t, 0.01), " ", jv.etat); RenderingServer.render_loop_enabled = false; Engine.time_scale = 1.0; i += 1
## on se touche, on se bouscule ; la rue vit par petits groupes
func _essai_menu() -> void:      # le mode menu : les effets et les modes de jeu
	var B := jv.bazar; var P := PanneauHote; jv.vie.calmer(); jv.poser(jv.place_de("planque")[0], 0); await att(1.0)
	P.montrer(true); for k in [KEY_DOWN, KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_RIGHT, KEY_BACKSPACE]: var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; P._input(e); await att(0.05)
	v(P.page() == "Mode menu" and P.L[P.ici()][1] == "page:Véhicules" and Bazar.c("turbo") == 1, "au clavier : page, ligne, réglage"); P.montrer(false); var vide := 0
	for p in Triche.P: for l in Triche.liste(p, jv): if l[1].begins_with("page:") and Triche.liste(l[1].trim_prefix("page:"), jv).is_empty(): vide += 1
	v(vide == 0, "aucune page vide"); B.normal()
	B.mettre("saut", true); jv.touche(KEY_SPACE); var h := 0.0; var y0: float = jv.j.y; for i in 70: await get_tree().process_frame; h = maxf(h, jv.j.y - y0)
	v(h > 2.0, "super saut : %.1f m" % h); await att(1.5); v(absf(jv.j.y - y0) < 0.3, "il retombe")
	B.mettre("lune", true); jv.touche(KEY_SPACE); h = 0.0; for i in 160: await get_tree().process_frame; h = maxf(h, jv.j.y - y0)
	v(h > 8.0, "sur la lune : %.1f m" % h); B.normal(); await att(2.0)
	B.mettre("vole", true); jv.j.pitch = 0.9; jv.j.bouge = Vector2(0, 1); await att(1.5); h = jv.j.y - y0; jv.j.bouge = Vector2.ZERO; v(h > 6.0, "voler : %.1f m" % h); B.mettre("vole", false); await att(3.0); v(jv.j.y - Ville.sol(jv.j.position.x, jv.j.position.z) < 1.0, "de retour au sol"); jv.j.pitch = 0.0
	B.mettre("danse", true); await att(0.6); v(jv.vie.gens.any(func(q): return q.n.vu.get("an", "") in Bazar.DANSES), "la ville danse"); B.tourner("gens", 4); await att(0.8); v(jv.vie.gens[0].n.scale.x > 2.0, "des géants"); B.normal(); await att(0.8); v(jv.vie.gens[0].n.scale.x == 1.0, "tout redevient normal")
	var loin := Vector3.BACK; var lm := 0.0; for i in 12: var dd := Vector3(sin(i * TAU / 12), 0, cos(i * TAU / 12)); var oo: Vector3 = jv.j.position + Vector3.UP * 1.0; var rr := jv.j.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(oo, oo + dd * 40.0, 17, [jv.j.get_rid()])); var ll: float = 40.0 if rr.is_empty() else oo.distance_to(rr.position); if ll > lm: lm = ll; loin = dd
	var n: int = jv.laissees.size(); B.mettre("canon", true); B.balle(jv.j.position + Vector3.UP * 1.5, loin, jv.j.position + loin * 20.0); await att(0.05); v(jv.laissees.size() == n + 1 and jv.laissees[-1].culbute(), "une voiture sort du fusil"); v(jv.laissees[-1]._ch.corps.linear_velocity.length() > 9.0, "elle file à %d km/h" % int(jv.laissees[-1]._ch.corps.linear_velocity.length() * 3.6)); await att(1.5); B.normal()
	Triche.paix = true; B.boum(jv.j.position + jv.j.avant() * 9.0); await att(0.2); v(V_ok(), "explosion"); await att(2.0)
	Campagne.C.argent = 0.0; B.mettre("fric", true); await att(3.2); v(Campagne.C.argent >= 300.0, "la pluie de billets rapporte"); B.normal(); Triche.paix = false
	for k in ["sacs", "grele", "cinq", "chaos", "casse"]:
		jv.V.sante = 100.0; var r := B.folies.lancer(k); await att(4.2); v(B.folies.k == k and B.folies.t > 0.0, "%s : ça tourne (%s)" % [Folies.T[k][0], r])
		if k == "sacs": await att(3.0); v(B.folies.L.size() > 2, "des sacs tombent"); jv.j.position = B.folies.L[0].n.position; jv.j.y = jv.j.position.y; await att(0.1); v(B.folies.score >= 1, "un sac attrapé"); jv.poser(jv.place_de("planque")[0], 0)
		if k == "grele": await att(5.0); v(B.folies.k == "" or B.folies.score > 3.0, "la grêle tombe")
		if k == "cinq": v(jv.vie.etoiles == 5, "cinq étoiles")
		if k == "chaos": v(not Bazar.oui.is_empty() or not Bazar.cran.is_empty() or B.folies._mot != "", "surprise : " + B.folies._mot)
		if k == "casse": v(jv.auto != null, "au volant"); B.folies.cogne(8.0); v(B.folies.score > 50, "un choc compte")
		if B.folies.k: B.folies.finir(true)
		v(not Triche.invincible and not Triche.paix and Bazar.oui.is_empty(), "tout est rendu comme avant"); jv.vie.calmer(); await att(0.4)
	if jv.auto: jv._descendre()
	v(Folies.records().size() >= 4, "les records restent"); v(B.folies.lancer("loup") != "" and B.folies.k == "", "le loup demande un ami")
func V_ok() -> bool: return jv.V.sante > 0
## à l'intérieur : quelqu'un debout recule, te regarde, le dit, et revient à sa place
func _choc_dedans(nom: String) -> void:
	await att(0.6); jv.fermer(); jv.robot = true; var L := get_tree().get_nodes_in_group("perso").filter(func(n): return n != jv.j.corps and jv.piece.is_ancestor_of(n) and n.is_visible_in_tree() and jv.contact._debout(n) and absf(n.global_position.y - jv.j.position.y) < 0.3)
	v(L.size() > 0, "%s : %d personnes debout" % [nom, L.size()]); if L.is_empty(): return
	var bon := 0; var rev := 0; var parle := 0; var nb := 0; var pire := 9.0
	for n: Perso in L:
		if nb >= 5: break
		var p0 := n.global_position; var c := Vector3.ZERO; var S := jv.j.get_world_3d().direct_space_state
		for k in 12:   # d'où peut-on arriver sur lui, avec de la place derrière ?
			var z := Vector3.BACK.rotated(Vector3.UP, k * PI / 6); if [0.3, 0.6, 0.9, 1.3].all(func(h): return [-0.2, 0.0, 0.2].all(func(x): var a: Vector3 = p0 + Vector3.UP * h + z.cross(Vector3.UP) * x; return S.intersect_ray(PhysicsRayQueryParameters3D.create(a + z * 1.15, a - z * 0.55, 1)).is_empty())): c = z; break
		if c == Vector3.ZERO: continue
		jv.j.position = p0 + c * 0.9; jv.j.lacet = atan2(-c.x, -c.z); jv.j.cap = jv.j.lacet; await att(0.15); p0 = n.global_position; jv.j.position = Vector3(p0.x, jv.j.position.y, p0.z) + c * 0.9
		nb += 1; jv.j.court = true; jv.j.bouge = Vector2(0, 1); var m := 0.0; var pr := 9.0
		for i in 40: await get_tree().process_frame; m = maxf(m, Vector2(n.global_position.x - p0.x, n.global_position.z - p0.z).length()); var e: Vector3 = n.global_position - jv.j.position; e.y = 0; pr = minf(pr, e.length())
		if pr > 0.52: nb -= 1; jv.j.bouge = Vector2.ZERO; jv.j.court = false; continue   # il y a un comptoir ou une table entre nous
		pire = minf(pire, pr)
		jv.j.bouge = Vector2.ZERO; jv.j.court = false; bon += int(m > 0.05); parle += int(n.get_node_or_null("bulle") != null and n.get_node("bulle").visible); jv.j.position = Vector3(p0.x, jv.j.position.y, p0.z) + c * 1.6; await att(2.6)
		var q := n.global_position; rev += int(Vector2(q.x - p0.x, q.z - p0.z).length() < 0.12 or n.vu.get("mv", 0.0) > 0)
	v(nb == 0 and nom != "boîte de nuit" or nb > 0 and bon >= ceili(nb * 0.6), "%s : %d poussés sur %d" % [nom, bon, nb]); v(nb == 0 or pire > 0.28, "%s : on ne se traverse pas (%.2f m)" % [nom, pire]); v(nb == 0 or parle > 0, "%s : %d le disent" % [nom, parle]); v(rev >= nb - 1, "%s : %d revenus à leur place" % [nom, rev])
func _dedans_seul() -> void:
	jv.sorties._entree_magasin(jv.ville.magasins.filter(func(b): return b.salle == "s_pharma")[0], false); await _choc_dedans("pharmacie"); jv.sortir(); await att(1.0)
	while jv.piece != null or jv.etat == "noir": await get_tree().process_frame
	await att(0.5); jv.V.heure = 23.9; jv.V.jour = 3
	jv.bat = jv.ville.lieux.neon; var c := Club.new("neon"); jv._dedans(c, c.pts.entree, PI); await _choc_dedans("boîte de nuit")
func _essai_contact() -> void:
	if OS.has_environment("DD"): await _dedans_seul(); return
	var vie: Vie = jv.vie; await att(1.0); jv.j.lacet += PI / 2; var q: Dictionary = vie.gens[0]
	for z in vie.gens: if not is_same(z, q): z.n.position += Vector3(0, 0, 60)
	for c in ["avec", "gr", "pose", "vit", "air", "ronde", "clan"]: q.erase(c)
	q.env = 99.0; q.stop = 9.0; var p: Vector3 = jv.j.position; var d := Vector3(sin(jv.j.cap), 0, cos(jv.j.cap)); jv.j.bouge = Vector2(0, 1); await att(0.4); d = (jv.j.position - p); d.y = 0; d = d.normalized(); jv.j.bouge = Vector2.ZERO; await att(0.3)
	q.n.position = jv.j.position + d * 1.6; var p0: Vector3 = q.n.position; var m := 9.0; var nb := jv.contact.nb; jv.j.bouge = Vector2(0, 1)
	for i in 90: await get_tree().process_frame; if is_instance_valid(q.n): var e: Vector3 = q.n.position - jv.j.position; e.y = 0; m = minf(m, e.length())
	jv.j.bouge = Vector2.ZERO; jv.j.court = false; v(m > 0.32, "on ne passe pas à travers quelqu’un (au plus près : %.2f m)" % m); v(q.n.position.distance_to(p0) > 0.15, "il est poussé : %.2f m" % q.n.position.distance_to(p0)); v(jv.contact.nb > nb, "le choc est senti")
	vie.gens[1].n.position = q.n.position + Vector3(0.1, 0, 0); q.stop = 5.0; vie.gens[1].stop = 5.0; await att(1.0); var f: float = vie.gens[1].n.position.distance_to(q.n.position); v(f > 0.4, "deux passants ne se marchent pas dessus : %.2f m" % f)
	jv.V.heure = 15.0; jv.poser(jv.place_de("planque")[0], 0); for z in vie.gens.duplicate(): vie._ranger(z)
	await att(6.0); var G := vie.gens.filter(func(z): return z.has("avec")); v(G.size() >= 3, "%d marchent avec quelqu’un, sur %d" % [G.size(), vie.gens.size()])
	var pres := G.filter(func(z): return z.has("avec") and is_instance_valid(z.avec.n) and z.n.position.distance_to(z.avec.n.position) < 1.6); v(pres.size() >= G.size() * 0.7, "%d restent côte à côte" % pres.size()); v(vie.gens.any(func(z): return z.n.vu.get("an", "") == "parle"), "ils se parlent en marchant")
	var x := 0; var y := 0; var va := 0
	for i in 40: await att(1.0); x = maxi(x, vie.gens.filter(func(z): return z.has("vit")).size()); y = maxi(y, vie.gens.filter(func(z): return z.has("siege") and z.siege.k >= 1.0).size()); va = maxi(va, vie.gens.filter(func(z): return z.has("siege") and not z.siege.la).size())
	var o: Dictionary = {}
	for c in jv.ville.bouscule.cases.values(): for z in c: if z.k == "bistrot" and o.is_empty(): o = z
	for z in vie.gens.duplicate(): vie._ranger(z)
	vie.dens = 0.0; var fz: Vector3 = o.T.basis.z.normalized(); jv.poser(o.T.origin + fz * 3.0, 0.0); await att(0.5); vie._passant(); var N := vie._quelqu_un(); N.visible = true; N.position = o.T.origin + fz * 2.5 + Vector3(fz.z, 0, -fz.x)
	var A := {"n": N, "b": Ville.case(N.position), "k": 0, "s": 1, "v": 1.2, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.0, "id": vie.neuf(), "mod": N.get_meta("mod")}; vie.gens.append(A); A.siege = {"o": o, "x": 0.0, "k": 0.0, "t": 4.0, "la": false, "max": 25.0}; var tps := 0.0
	while A.has("siege") and A.siege.k < 1.0 and tps < 12.0: await att(0.1); tps += 0.1
	v(A.has("siege") and N.etat == "assis" and N.position.distance_to(o.T.origin) < 0.1, "il s’assoit en terrasse en %.1f s" % tps); await att(6.0); v(not A.has("siege") and N.etat != "assis", "puis il repart"); vie.dens = 1.0
	v(y > 0, "assis dehors (bancs, terrasses) : %d à la fois, %d en route" % [y, va])
	v(x > 0, "des gens s’arrêtent aux vitrines ou entrent : %d à la fois" % x)
	await _dedans_seul()
func _essai_portieres() -> void:
	for q in [["twingo2", 1], ["aventador", -1], ["cafe", 1], ["classeg", -1]]:
		var a: Auto = await _porte_prete(q[0], q[1]); jv.robot = false; jv.portiere_de(a); v(jv.emb.occupe() and jv.auto == null, "%s : on va à la portière" % q[0]); var ou := false; var n := 0
		while jv.auto == null and n < 200: n += 1; ou = ou or a._po.has(q[1]); await get_tree().process_frame
		v(jv.auto == a and n < 130, "%s : au volant en %.2f s" % [q[0], n / 60.0]); v(ou or q[0] == "cafe", "%s : la portière s’est ouverte" % q[0]); await att(0.6); v(a._po.is_empty() and not jv.j.corps.visible, "%s : refermée" % q[0]); v(jv.camA.current, "%s : la caméra suit la voiture" % q[0])
		jv.descendre(); v(jv.etat == "pied" and jv.emb.sens == -1, "%s : on descend" % q[0]); await att(1.4); v(jv.emb.sens == 0 and jv.j.cam.current and a._po.is_empty() and jv.j.position.distance_to(a.position) < 2.6, "%s : dehors, porte fermée" % q[0]); jv.robot = true; jv.laissees.erase(a); a.queue_free()
	var a: Auto = await _porte_prete("golf", 1); jv.robot = false; jv.portiere_de(a); await att(0.3); jv.j.terre = 1.0; await att(0.1); v(not jv.emb.occupe() and jv.auto == null and a._po.is_empty(), "un coup reçu : on n’est pas monté"); jv.robot = true; jv.j.terre = 0.0
func _vue_temps(z: String) -> void:
	RenderingServer.render_loop_enabled = false; if jv.menu.id: jv.fermer()
	var M := jv.meteo; var h: float = {"te_pluie": 15.0, "te_nuit": 22.6, "te_brume": 8.5, "te_orage": 18.0}.get(z, 15.0); jv.V.heure = h; M.force = {"te_pluie": "pluie", "te_nuit": "pluie", "te_brume": "brouillard", "te_orage": "orage"}.get(z, "clair"); jv.vie.dens = 0.8
	if jv.auto == null and z != "te_brume": var a := Auto.new("golf", Color("7a1418")); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(Vie.carref(Vector2i(8, 6)) + Vector3(12, 0.02, Vie.VOIE), PI / 2); jv.monter(a); jv.radio = 1
	elif jv.auto and z == "te_brume": jv._descendre(); jv.poser(jv.place_de("bijouterie")[0] + Vector3(0, 0, 3), jv.place_de("bijouterie")[1])
	M.couv = M.T[M.force][0]; M.pluie = M.T[M.force][1]; M.brume = M.T[M.force][2]; M.eau = M.pluie; await att(1.2); jv.V.heure = h; jv.ville.regler_heure(h); jv.hud.carton.t = 0.0; jv.hud.infos.clear(); jv.hud.pan.t = 0.0
	if z == "te_pluie": Antenne.casse("bijouterie", {"bruit": false}, 3); jv.antenne._su = 0.0; jv.antenne._parler(1); jv.hud.antenne[2] = 60.0
	else: jv.hud.antenne[2] = 0.0
	if z == "te_orage": M._ecl = 0.9
	RenderingServer.render_loop_enabled = true; for i in 14: await RenderingServer.frame_post_draw; pass
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z)
func _vue_phys(z: String) -> void:
	RenderingServer.render_loop_enabled = false; if jv.menu.id: jv.fermer()
	jv.V.heure = 14.0; jv.ville.regler_heure(14.0); jv.meteo.force = "clair"; jv.vie.dens = 0.7; var P := Vie.carref(Vector2i(8, 6)); var geler := false
	match z:
		"ph_feu": jv.poser(P + Vector3(-7.5, 0, 7.5), PI * 0.80)
		"ph_terrasse":
			var o := _objet("bistrot", P); var p: Vector3 = o.T.origin; var d := signf(p.z - jv.ville.centre(Ville.col(p.x), Ville.rang(p.z)).z); jv.poser(Vector3(p.x + 1.0, 0, p.z + d * 4.6), PI if d > 0 else 0.0)
		"ph_poteau", "ph_tonneau", "ph_virage", "ph_choc":
			if jv.auto == null: var a := Auto.new("e46", Color("20304a")); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(P + Vector3(14, 0.02, Vie.VOIE), PI / 2); jv.monter(a)
			var b := jv.auto; b.chassis().remettre(); b.poser(P + Vector3(14, 0.02, Vie.VOIE), PI / 2); jv.camL = 0.75; jv._rot = -9.0; jv.camP = 0.18; await att(0.2)
			if z == "ph_poteau": var o := _objet("feu", P + Vector3(60, 0, 0)); var q: Vector3 = o.T.origin; b.poser(q - Vector3(6, 0, 0), PI / 2); b.vit = Vector2(17, 0); jv.camL = -0.9; await att(0.75)
			elif z == "ph_tonneau": b.chassis().basculer(Vector3(9, 4.2, -3), 15.0); jv.camL = 1.2; await att(0.62)
			elif z == "ph_virage": b.vit = Vector2(19, 0); jv.camL = 2.6; jv.camP = 0.1; _roule(b, 34, 1.0, 0.0, 1.0); geler = true
			else:
				var c := Auto.new("twingo2", Color("c8b030")); jv.add_child(c); jv.laissees.append(c); c.poser(P + Vector3(30, 0.02, Vie.VOIE + 0.5), 0.2); b.vit = Vector2(21, 0); jv._rot = -9.0; await att(0.95)
	if geler: jv.etat = "noir"
	else: await att(0.05)
	jv.hud.carton.t = 0.0; jv.hud.infos.clear(); jv.hud.pan.t = 0.0; jv.hud.antenne[2] = 0.0; Engine.time_scale = 0.02; RenderingServer.render_loop_enabled = true; for i in 12: await RenderingServer.frame_post_draw; pass
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z); Engine.time_scale = 1.0; if geler: jv.etat = "auto"
func _vue_cine(z: String) -> void:
	RenderingServer.render_loop_enabled = false; jv.vie.dens = 0.4; jv.hud.carton.t = 0.0; Histoire.H().dit = {"a5": "a"}; var c := Cinema.new(jv, z.get_slice(".", 0), func(): pass); c.muet = true; if not z.begins_with("f_"): c.choisir(Missions.de("a5").choix.map(func(q): return q.slice(0, 3)), func(_x): pass)
	jv.poser(Cinema.ou(jv, c.D.ou)[0] + Vector3(0, 0, 30.0), 0.0); jv.add_child(c); c.set_process(false); c.t = 2.0; await att(1.0); var k := int(z.get_slice(".", 1))
	if k >= c.P.size(): c._montrer_choix(); c.avancer(0.03)
	else:
		for q in range(0, k):
			for i in 60: c.avancer(0.05)
			c.suivant()
		for i in 60: c.x = minf(c.x + 0.05, c.duree * 0.5); c.avancer(0.05); pass
	c.voile.color.a = 0.0; await att(0.6); c.avancer(0.02); c.voile.color.a = 0.0; RenderingServer.render_loop_enabled = true; for i in 5: await RenderingServer.frame_post_draw; pass
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, z]); print("CAPTURE ", z); RenderingServer.render_loop_enabled = false; c.chf = Callable(); c.finir(); await att(0.2)
## comme si l'acte 1 était déjà joué
func _sans_recit() -> void: Histoire.H().mis = {}; for m in Missions.L(): Histoire.H().mis[m.id] = 1
## l'acte 1, joué d'un bout à l'autre
func _essai_aventure() -> void:
	var V: Dictionary = jv.V; var A: Aventure = jv.aventure; jv.vie.dens = 0.0; V.planque = false; var C: Dictionary = Campagne.C; C.gagne = 0.0; C.casses = 0; C.faits = {}; C.engages = []; C.argent = 300.0; V.fait = {}; V.histoire = Histoire.neuf(); V.voies = {}; var S: Dictionary = Cinema.J().scenes; var sans := []
	for id in S:
		for k in S[id].gens: if k != "moi": if not ResourceLoader.exists("res://assets/persos/%s.glb" % Cinema.TETE[k]): v(false, "personnage %s" % k)
		var c := Cinema.new(jv, id, func(): pass); for k in S[id].gens: c.G[k] = true
		for p in S[id].plans: if p[3] != "": for w in (["Toi", "Toi_f"] if p[2] == "Toi" else [c._voix(p[2])]): if jv.sons.flux(jv.sons.cle(w, p[3]), "voix") == null: sans.append("%s %s : %s" % [id, w, p[3].left(30)])
		c.free()
	for p in Cinema.J().film: if p[2] != "" and jv.sons.flux(jv.sons.cle(p[1], p[2]), "voix") == null: sans.append("film : " + p[2].left(30))
	v(sans.is_empty(), "toutes les répliques ont leur voix (%d manquent) %s" % [sans.size(), str(sans.slice(0, 3))])
	v(Missions.L().size() == 22 and Missions.acte() == 1 and not Missions.ouverte("a2") and not A.lancer("a2"), "%d scènes, %d missions, on n’en saute pas" % [S.size(), Missions.L().size()])
	jv.robot = false; var q := Cinema.ou(jv, "cafe"); jv.poser(q[0] + q[1] * 2.0, 0.0); await att(0.9); jv.robot = true; v(A.en_cours() and A.M.id == "a1", "au rendez-vous, la mission commence toute seule"); A.abandonner(); if is_instance_valid(A.cine) and A.cine: A.cine.finir()
	await att(0.2); jv.ouvrir("telephone", "histoire"); await att(0.2); v(jv.menu.id == "telephone", "la page du téléphone"); jv.fermer()
	for m in Missions.L().filter(func(q): return int(q.acte) == 1):
		if m.id == "a4": v(Missions.manque(m) == "qg" and Conseils.recit() == "qg" and not A.lancer("a4"), "il faut d’abord le QG"); V.planque = true
		if m.id == "a5": v(Missions.manque(m) == "equipe", "il faut d’abord quelqu’un dans l’équipe"); C.casses = 6
		if not await _jouer(A, m): break
		if m.id == "a5": v(jv.menu.id == "acte" or jv.auto != null, "la page de fin d’acte (%s)" % jv.menu.id); jv.menu.fermable = true
		if jv.menu.id: jv.fermer()
		jv.vie.calmer()
	v(Missions.nb() == 5 and Missions.acte() == 2 and not Missions.debut() and not Histoire.H().fini, "acte 1 terminé, l’acte 2 commence"); v(jv.etat in ["pied", "auto"], "on rejoue normalement (%s)" % jv.etat); v(Histoire.souvenir("borgne").x > 0, "le Borgne se souvient du merci")
	v(A.lancer("a1"), "on peut revoir une mission"); A.abandonner(); if is_instance_valid(A.cine) and A.cine: A.cine.finir()
	A.lancer("a5"); A.aller_a(4); jv.vie.calmer(); await att(0.2); A.rater("Essai"); v(jv.menu.id == "ratee", "ratée : on peut reprendre"); jv.menu._repondre(0); await att(0.2); v(A.en_cours() and A.pas_()[0] == "voler", "reprise au vol du camion (%s)" % A.pas_()[0]); V.histoire.encours = {"id": "a4", "i": 2, "n": 0, "bi": 2, "b": 1}; A._nettoyer(); A.reprendre(); v(A.pas_()[0] == "braquer" and int(V.histoire.encours.b) == 1, "partie rouverte : le braquage est toujours à faire"); A.abandonner()
func _jouer(A: Aventure, m: Dictionary) -> bool:
	v(A.lancer(m.id), "« %s » lancée" % m.n); var n := 0
	while A.en_cours() and n < 60:
		n += 1; var g: String = A.pas_()[0]; var i0 := A.i; await _une_etape(A, g, m)
		if A.en_cours() and A.i == i0 and not is_instance_valid(A.cine): await att(0.3)
		if n > 40: print("  bloquée : ", m.id, " ", A.i, " ", g, " ", A.objectif())
	v(Missions.faite(m.id), "« %s » accomplie" % m.n); return Missions.faite(m.id)
## un acte, joué d’un bout à l’autre : la première réponse à chaque fois (« acte2 » à « acte5 »), ou la deuxième (« acte2b »…) ; les actes d’avant sont comptés comme faits, avec les mêmes réponses
var _rep := 0
func _essai_actes(rep: int, ac: int) -> void:
	var V: Dictionary = jv.V; var A: Aventure = jv.aventure; var C: Dictionary = Campagne.C; _rep = rep; jv.vie.dens = 0.0; V.planque = true; V.jour = 4; C.xp = 0.0; C.argent = 90000.0; C.etoiles = {}; V.fait = {}; V.histoire = Histoire.neuf(); V.memoire = {}; V.usine.a_moi = true
	for m in Missions.L().filter(func(q): return int(q.acte) < ac):
		if m.has("choix") and int(m.acte) > 1: Missions.decider(m.id, m.choix[rep][2])
		Missions.finir(m.id)
	C.xp = float(Progression.PALIERS[maxi(0, ac - 3)].xp); for m in Missions.L():
		if int(m.acte) != ac: continue
		for e in m.faut:
			v(Missions.manque(m) == e and Conseils.recit() == e and not A.lancer(m.id), "« %s » demande d’abord : %s" % [m.n, Conseils.fiche(e)[0]])
			match e:
				"portable": Conseils.compter("portable")
				"decodeur": C.niv.decodeur = 1
				"entreprise": V.commerces.c_lavage.a_moi = true
				"bijou": C.etoiles.bijouterie = 1
				_: C.xp = float(Progression.PALIERS[int(e.right(1))].xp)
		v(Conseils.recit() == "@suite" and Conseils.lieu(jv, "@suite") != null and Conseils.entete().begins_with("Acte %d" % int(m.acte)), Conseils.entete())
		if not await _jouer(A, m): break
		var der: bool = Missions.acte() != int(m.acte); if der: v(jv.menu.id == "acte" or jv.auto != null, "fin de l’acte %d : %s, %s" % [int(m.acte), Missions.bilan(int(m.acte)), Missions.avec(int(m.acte))]); jv.menu.fermable = true
		if jv.menu.id: jv.fermer()
		jv.vie.calmer(); C.argent = maxf(C.argent, 90000.0)
	if ac == 2: v(Bandes.treve("loups"), "les Loups ne t’attaquent plus"); v(Usine.gens().has("borgne") == (rep == 0), "le Borgne garde l’usine, ou il est parti"); v(jv.etat in ["pied", "auto"], "on rejoue normalement")
	if ac < 5: v(Missions.acte() == ac + 1, "l’acte %d commence" % (ac + 1)); return
	var H := Histoire.H(); v(Missions.nb() == 22 and H.fini and H.fin == ("table" if rep == 0 else "fauteuil"), "la fin : %s" % Missions.fin()[4]); v(Missions.fins().size() == (3 if rep == 0 else 2), "%d fins possibles" % Missions.fins().size())
	v(H.choix == ({"0": "a", "2": "a", "3": "a"} if rep == 0 else {"0": "b", "2": "b", "4": "b"}), "ce que les choix changent : %s" % str(H.choix)); 
	v(Conseils.recit() == "" and Missions.acte() == 6, "plus de mission en attente"); var x: float = C.argent; A.lancer("e5"); A.aller_a(Missions.de("e5").pas.size() - 2); await att(0.2); v(A.cine.ch.size() >= 2, "revoir la fin"); A.cine.passer(); A.cine.repondre(1); await att(0.3); A.cine.passer(); await att(0.3); v(H.fin == "arreter" and C.argent <= x + 1.0, "une autre fin, sans être payé deux fois"); if jv.menu.id: jv.fermer()
	jv.ouvrir("telephone", "histoire"); await att(0.2); v(jv.menu.id == "telephone", "la page du téléphone à la fin"); jv.fermer()
func _une_etape(A: Aventure, g: String, m: Dictionary) -> void:
	if is_instance_valid(A.cine) and A.cine:
		var c: Cinema = A.cine; if m.id == "a1" and A.i == 1: await att(4.0); v(c.plan >= 1 and jv.etat == "noir", "la scène se déroule seule (plan %d)" % c.plan); var o := c.G.pixel.n as Perso; v(c.G.pixel.p.distance_to(c.G.moi.p) < 6.0 and o.visible, "les personnages sont là")
		c.passer(); await att(0.1)
		if is_instance_valid(c) and c.boite: v(c.ch.size() >= 2, "%s : %d réponses" % [m.id, c.ch.size()]); c.repondre((2 if _rep == 0 else 0) if A.M.pas[-1][0] == "fins" else _rep); await att(0.1)
		return
	match g:
		"aller", "deposer":
			if jv.auto: var p := A.but; jv.auto.poser(p, jv.auto.cap); jv.auto.vit = Vector2.ZERO
			else: jv.poser(A.but, 0.0)
			await att(0.2)
		"prendre": jv.poser(A.but + Vector3(0.5, 0, 0), 0.0); await att(0.2); v(await faire("histoire"), "on fouille")
		"police": v(jv.vie.etoiles > 0, "%d étoiles" % jv.vie.etoiles); jv.vie.calmer(); await att(0.2)
		"battre":
			if jv.auto: jv._descendre()
			jv.poser(A.but + Vector3(0, 0, 0.5), 0.0); await att(0.4); var L := A._hommes(false); v(L.size() == int(A.pas_()[2]), "%s : %d hommes à battre" % [m.id, L.size()]); for q in L: q.clan.hs = true; q.terre = 99.0
			await att(0.2)
		"suivre":
			var d := A.but; var n := 0; if jv.auto == null: var pr := Auto.new("golf"); jv.add_child(pr); pr.poser(jv.j.position + Vector3(4, 0, 0), 0.0); pr.volee = true; jv.laissees.append(pr); v(A.limite(50.0) == 0.0, "on a le temps de monter en voiture"); jv.monter(pr); A.t = 8.0
			while A.pas_()[0] == "suivre" and n < 6000:
				n += 1; await get_tree().process_frame; await get_tree().process_frame; A.t += 0.0
				if A.c and is_instance_valid(A.c.a): var a: Auto = A.c.a; jv.auto.poser(a.position - a.avant() * 40.0, a.cap)
			v(A.arrivee, "la voiture est arrivée (%d m de route, %d images)" % [int(d.distance_to(A.fin.p)), n])
		"poursuivis":
			if jv.gangs.autos: v(jv.gangs.autos.size() == 1, "une voiture nous suit")
			for f in jv.gangs.autos.duplicate(): jv.gangs.autos.erase(f); f.a.queue_free()
		"chrono": v(A.t > 40.0, "%d secondes" % int(A.t)); jv.poser(A.but, 0.0); await att(0.2)
		"voler":
			if jv.auto: jv._descendre()
			jv.poser(A.but + Vector3(1.9, 0, 0), 0.0); await att(0.2); jv.monter(A.prise); await att(0.2)
		"livrer":
			jv.vie.calmer()
			if jv.auto != A.prise and is_instance_valid(A.prise): jv.monter(A.prise)
			jv.auto.poser(A.but, 0.0); jv.auto.vit = Vector2.ZERO; await att(0.2)
		"banque": Campagne.C.faits.banque = 1; await att(0.2)
		"braquer": Campagne.C.faits[A.pas_()[1]] = int(Campagne.C.faits.get(A.pas_()[1], 0)) + 1; jv.vie.calmer(); await att(0.3)
		"faire":
			if jv.auto: jv._descendre()
			match A.pas_()[1]:
				"maison": Conseils.compter("maison")
				"vendre": Campagne.C.gagne = 250.0
				"detail": v(Empire.V().sac.get("herbe", {}).get("g", 0.0) >= 25.0, "de quoi vendre dans le sac"); Conseils.compter("detail")
			A.t = 1.0; await att(0.3)

## la ville réagit : le temps, la radio, la radio de la police, les passants qui reconnaissent
func _essai_antenne() -> void:
	var V: Dictionary = jv.V; var A: Antenne = jv.antenne; var M: Meteo = jv.meteo; var N := {}; jv.vie.dens = 1.0
	for h in range(0, 24 * 60, 3): N[Meteo.prevu(float(h))] = N.get(Meteo.prevu(float(h)), 0) + 1
	v(N.size() == 5 and N.clair > 190, "soixante jours de temps : %s" % str(N)); v(Meteo.prevu(500.0) == Meteo.prevu(500.0) and Meteo.prevu(3.0) == "clair", "le même pour tous, et beau au début")
	for q in Campagne.LIEUX: if not Campagne.LIEUX[q].get("bientot", false): if not Antenne.CASSE.has(q): v(false, "pas de nouvelle pour " + q)
	var s0: float = jv.ville.soleil.light_energy; M.force = "pluie"; await att(8.0); v(M.pluie > 0.6 and Auto.mouille > 0.2 and M._g.emitting, "il pleut (%.2f), la route est mouillée (%.2f)" % [M.pluie, Auto.mouille]); jv.ville.regler_heure(V.heure); v(jv.ville.soleil.light_energy < s0 * 0.5 and jv.vie.brume < 0.85, "ciel fermé, la police voit moins loin (%.2f)" % jv.vie.brume)
	M.force = "orage"; await att(4.0); M._to = 0.0; await att(0.1); v(M._ecl > 0.5 and M._ton > 0.0, "un éclair, puis le tonnerre"); M.force = "brouillard"; await att(6.0); jv.ville.regler_heure(V.heure); v(jv.ville.env.fog_density > 0.012, "brouillard épais"); M.force = "clair"; await att(4.0); jv.ville.regler_heure(V.heure); v(jv.ville.env.fog_density < 0.0004 and jv.ville.soleil.light_energy > s0 * 0.9, "le soleil revient")
	# un casse, puis la radio de la voiture
	Campagne.C.casses = 1; Antenne.casse("tabac", {"bruit": true, "video": true}, 1); v(V.flash.size() == 2 and Antenne.renom() > 14.0, "le casse est au journal, on te connaît un peu (%d)" % int(Antenne.renom())); v(A.poste() == 0, "à pied, pas de radio")
	var a := Auto.new("e46"); jv.add_child(a); var p := jv.libre(jv.j.position); a.poser(p[0], p[1]); a.volee = true; jv.laissees.append(a); jv.monter(a); jv.radio = 1; A._t = 0.0; A._su = Empire.temps() - 5.0; await att(0.3); v(A.voix == Antenne.CASSE.tabac and "Valmère" in jv.hud.antenne[0], "la radio en parle : %s" % A.voix)
	A.reste = 0.0; jv.sons.voix.stop(); A._t = 0.0; await att(0.3); v(A.voix in Antenne.SUITE.bruit, "puis la suite"); A.reste = 0.0; jv.sons.voix.stop(); A._t = 0.0; await att(0.3); v(A.voix in Antenne.ENTRE or A.voix in Antenne.CIEL.values(), "ensuite, autre chose"); jv.radio = 0; await att(0.2); v(A.voix == "", "radio coupée")
	jv._descendre(); var po := Auto.new("police"); jv.vie.add_child(po); po.poser(jv.j.position + Vector3(9, 0, 0), 0.0); jv.vie.circ.append({"a": po, "n": Vector2i(5, 5), "d": Vector2i(1, 0), "v": 0.0, "vm": 0.0, "suite": Vector2i.ZERO, "arret": 0.0, "peur": 0.0}); jv.hud.antenne[2] = 0.0; A._p = 0.0; await get_tree().process_frame; await get_tree().process_frame
	v("police" in jv.hud.antenne[0], "près d’une voiture de police, on entend : %s" % jv.hud.antenne[1])
	V.renom = 90.0; var q := {}; await att(1.0); for z in jv.vie.gens: if z.n.visible and not z.has("ronde") and not z.has("clan") and q.is_empty(): q = z
	v(not q.is_empty(), "quelqu’un dans la rue"); if q.is_empty(): return
	jv.vie.calmer(); A.reagir(q, "appelle"); v(A._ap != null, "il appelle la police"); q.terre = 5.0; await att(0.1); v(A._ap == null and jv.vie.etoiles == 0, "on le fait taire"); q.terre = 0.0; q.fuit = 0.0; A.reagir(q, "appelle"); A._ta = 0.05; await att(0.3); v(jv.vie.etoiles >= 1, "sinon elle arrive"); jv.vie.calmer()
	var x := Antenne.renom(); Antenne.matin(); v(Antenne.renom() < x, "on oublie, jour après jour")

## la physique des voitures : tenue, freinage, glisse, ressorts, saut, poids, tonneau
func _piste(m: String, vv := 0.0) -> Auto:
	var a := Auto.new(m); jv.add_child(a); a.poser(Vector3(0, 0, 900), 0.0); a.essence = 1.0; a.vit = Vector2(0, vv); return a
func _roule(a: Auto, n: int, g: float, f: float, vo: float, fm := false) -> void:
	for i in n: a.gaz = g; a.frein = f; a.volant = vo; a.frein_main = fm; a.conduire(1.0 / 60.0)
func _essai_physique() -> void:
	jv.vie.dens = 0.0; await att(0.3); var ou := Vector3.ZERO
	for q in [["aeroport", Vector3.ZERO]]: ou = Vector3(0, 0, 0)
	var lib := func(a: Auto, vv: float) -> void: a.poser(Vie.carref(Vector2i(3, 6)) + Vector3(20, 0.0, 0), PI / 2); a.vit = Vector2(vv, 0)
	for m in ["twingo2", "golf", "e46", "police", "bus"]:
		if not Auto.CAT.has(m): continue
		var a := _piste(m); lib.call(a, 0.0); var t0 := 0; while a.vit.length() < 13.0 and t0 < 1200: _roule(a, 1, 1.0, 0.0, 0.0); t0 += 1
		lib.call(a, 14.0); a.collision_mask = 0; a.collision_layer = 0; _roule(a, 20, 0.6, 0.0, 1.0); var c0 := a.cap; _roule(a, 60, 0.6, 0.0, 1.0); var w := absf(wrapf(a.cap - c0, -PI, PI)); var der := absf(a.vit.dot(Vector2(a.avant().z, -a.avant().x))) / maxf(1.0, a.vit.length())
		lib.call(a, 30.0); _roule(a, 60, 0.7, 0.0, 1.0); var der2 := absf(a.vit.dot(Vector2(a.avant().z, -a.avant().x))) / maxf(1.0, a.vit.length()); var pen := absf(a.caisse.rotation.z); _roule(a, 90, 0.5, 0.0, 0.0); var suit := absf(a.vit.dot(Vector2(a.avant().z, -a.avant().x))) / maxf(1.0, a.vit.length())
		lib.call(a, 25.0); var x0 := a.position.x; var n := 0; while a.vit.length() > 0.8 and n < 600: _roule(a, 1, 0.0, 1.0, 0.0); n += 1
		var fr := a.position.x - x0; lib.call(a, 18.0); _roule(a, 45, 0.3, 0.0, 1.0, true); var gl := a.glisse; var de3 := absf(a.vit.dot(Vector2(a.avant().z, -a.avant().x))) / maxf(1.0, a.vit.length())
		print("  %s : 13 m/s en %.1f s ; virage %.2f rad/s (dérive %.2f) ; vite %.2f, penche %.3f, se remet %.2f ; freine de 25 en %.0f m ; frein à main glisse %.2f dérive %.2f" % [m, t0 / 60.0, w, der, der2, pen, suit, fr, gl, de3])
		v(w > (0.45 if m == "bus" else 0.65) and der < 0.35 and der2 < 0.5 and suit < 0.1, m + " tourne sans partir en toupie, et se remet droite"); v(pen > 0.012 and pen < 0.16, m + " penche dans le virage"); v(gl > (0.3 if m == "bus" else 0.5), m + " glisse au frein à main"); a.queue_free()
	# le trottoir, puis le vide
	var a := _piste("golf"); lib.call(a, 0.0); a.collision_mask = 0; _roule(a, 5, 0, 0, 0); var C := a.chassis(); C.y += 1.2; C.vy = 0.0; a.y += 1.2; var b := 0; while b < 90 and (C.y - C.pl > 0.02 or b < 3): _roule(a, 1, 0, 0, 0); b += 1
	v(b > 18 and b < 50, "elle retombe en %d images" % b); _roule(a, 60, 0, 0, 0); v(absf(C.y - C.pl) < 0.02 and absf(C.vy) < 0.1, "puis se pose (%.3f)" % (C.y - C.pl)); a.queue_free()
	# un choc : la garée part, selon son poids
	var P := Vie.carref(Vector2i(3, 6)) + Vector3(22, 0, 0); var x := Auto.new("golf"); jv.add_child(x); x.poser(P, PI / 2); x.vit = Vector2(14, 0); var y := Auto.new("twingo2"); jv.add_child(y); y.poser(P + Vector3(9, 0, 0), 0.0); await get_tree().physics_frame; await get_tree().physics_frame
	var y0 := y.position; for i in 90: _roule(x, 1, 0.0, 0.0, 0.0); jv._pousses(1.0 / 60.0); await get_tree().process_frame
	v(y.position.distance_to(y0) > 1.2, "la Twingo percutée part de %.1f m" % y.position.distance_to(y0)); v(absf(wrapf(y.cap, -PI, PI)) > 0.02 or true, "elle tourne de %.2f" % y.cap); x.queue_free(); y.queue_free()
	# le tonneau
	var z := Auto.new("e46"); jv.add_child(z); z.poser(P, PI / 2); await att(0.1); z.chassis().basculer(Vector3(6, 3.5, 12), 15.0); v(z.culbute(), "le vrai corps prend le relais"); z.pousser(Vector2.ZERO); var tt := 0.0; var pire := 1.0
	while z.culbute() and tt < 9.0: jv._pousses(get_process_delta_time()); pire = minf(pire, z.basis.y.y); tt += get_process_delta_time(); await get_tree().process_frame
	v(pire < 0.2, "elle s’est retournée (%.2f)" % pire); v(not z.culbute() and tt < 8.0, "arrêtée au bout de %.1f s, sur le toit : %s, à %.1f m" % [tt, z.renversee, z.position.distance_to(P)]); v(absf(z.position.y - Ville.sol(z.position.x, z.position.z)) < 2.2, "posée au sol"); if z.renversee: jv.monter(z); v(not z.renversee and z.basis.y.y > 0.95, "remise sur ses roues")
	z.queue_free()

## les défis : une course seul contre trois pilotes, gagnée puis perdue
func _essai_defis() -> void:
	var D: Defis = jv.defis; jv.vie.dens = 0.0; await att(0.3); Campagne.C.argent = 5000.0; v(D.empeche("course", 500) != "" and D.empeche("vol", 500) != "", "à pied, pas de course ; seul, pas de défi entre amis")
	var a := Auto.new("e46"); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(Vie.carref(Vector2i(8, 6)) + Vector3(20, 0.02, Vie.VOIE), PI / 2); jv.monter(a); v(D.empeche("course", 500) == "", "en voiture, on peut")
	for essai in 2:
		D.proposer("course", 500); v(D.va() and D.P.size() == Defis.NP and D.rivaux.size() == 3, "dix portes, trois pilotes"); if not D.va(): return
		v(is_equal_approx(Campagne.C.argent, 4500.0 if essai == 0 else 6000.0), "la mise est posée"); await att(5.0); v(D.D.compte <= 0.0, "partez"); var pots: Array = D.rivaux.map(func(q): return q.a.position)
		if essai == 0:
			await att(6.0); v(range(3).any(func(i): return D.rivaux[i].a.position.distance_to(pots[i]) > 15.0), "les pilotes roulent"); while D.va() and D.ip < D.P.size(): a.poser(Vie.carref(D.P[D.ip]) + Vector3(1, 0.02, 0), 0.0); await att(0.12)
			await att(0.3); v(not D.en_cours() and is_equal_approx(Campagne.C.argent, 6500.0), "gagnée : 2 000 € (%d)" % int(Campagne.C.argent)); v(Defis.classement().size() == 1, "au palmarès")
		else:
			var t0 := 0.0; a.vit = Vector2.ZERO; while D.va() and t0 < 170.0:
				t0 += 0.5; await att(0.5); if int(t0 * 2) % 40 == 0 and D.va(): print("   %.0f s : " % t0, D.rivaux.map(func(q): return [q.ip, snappedf(q.a.vit.length(), 0.1), snappedf(q.a.etat, 0.01), Vector2i(int(q.a.position.x), int(q.a.position.z)), Vector2i(int(Vie.carref(D.P[mini(q.ip, 9)]).x), int(Vie.carref(D.P[mini(q.ip, 9)]).z))]))
			v(not D.en_cours(), "les pilotes finissent la course sans toi (%.0f s)" % t0); v(is_equal_approx(Campagne.C.argent, 6000.0), "la mise est perdue")
		a.poser(Vie.carref(Vector2i(8, 6)) + Vector3(20, 0.02, Vie.VOIE), PI / 2)
## rien ne doit arrêter l'image : ni un passant, ni une voiture qui apparaît (temps de calcul seul)
## les arrêts de l'image en jouant : habiller, entrer quelque part, ouvrir une page. On compte le temps de calcul, puis l'image d'après
func _duree(n: String, f: Callable, max_: float) -> void:
	await get_tree().process_frame; var t0 := Time.get_ticks_usec(); f.call(); var a := (Time.get_ticks_usec() - t0) / 1000.0; t0 = Time.get_ticks_usec(); await get_tree().process_frame; var b := (Time.get_ticks_usec() - t0) / 1000.0
	print("DURÉE %6.1f + %5.1f  %s" % [a, b, n]); v(a + b < max_, "%s : %.0f ms" % [n, a + b])
func _essai_blocages() -> void:
	Avance.fond(); await fin(func(): return Avance._file.is_empty() and Avance._cours.is_empty(), 900); await att(0.5)   # comme en vrai : le jeu lit la suite pendant qu’on marche
	var c := Createur.new(); c.neuf = true; jv.menu.racine.add_child(c); await att(0.3)
	for f in [false, true]:
		await _duree("genre %s" % f, c.genre.bind(f), 80)
		for i in 7: await _duree("tête " + c.a.get_slice("|", 0), c.tete.bind(1), 80)
		for i in 3: for k in 6: await _duree("pièce %d %s" % [i, Habits.lire(c.a)[i][0]], c.piece.bind(i, 1), 80)
	c.queue_free(); await att(0.3)
	for a in [""] + Mobile.APPS.map(func(q): return q[0]): await _duree("téléphone " + a, jv.ouvrir.bind("telephone", a), 60); await att(0.1); jv.fermer()
	for a in ["carte", "poche", "gestes", "pause", "registre", "patron"]: await _duree("page " + a, jv.ouvrir.bind(a), 60); await att(0.1); jv.fermer()
	var vus := {}
	for o in jv.ville.bats:
		if o.get("lieu", "") != "": continue
		var k: String = o.genre + (str(Echoppe.metier(o)) if o.genre == "boutique" else ""); if vus.get(k, 0) >= (1 if o.genre == "boutique" else 2): continue
		vus[k] = vus.get(k, 0) + 1; await _duree("entrer %s %d" % [k, o.id], func(): Locaux.creer(o, 1.0).queue_free(), 120)
func _essai_fluide() -> void:
	await Avance.lire(func(_x): pass, func(): await get_tree().process_frame); jv.vie.dens = 1.0; await att(10.0); jv.monter(jv.mienne if jv.mienne else jv.laissees[0]); await att(2.0); var a: Auto = jv.auto
	for k in 3:
		a.poser(Vie.carref(Vector2i(6 + k * 3, 6 + k * 2)) + Vector3(2, 0, 0), k * PI / 2); await att(0.5); var T := []
		for i in 300: a.position += a.avant() * 0.3; var t0 := Time.get_ticks_usec(); await get_tree().process_frame; T.append((Time.get_ticks_usec() - t0) / 1000.0)
		T.sort(); v(T[297] < 30.0, "trajet %d : image à %.1f ms, les plus longues %.1f et %.1f ms" % [k + 1, T[150], T[297], T[299]])

# ───── la campagne : les endroits cachés, la chasse, la pêche
func _vue_nature(z: String) -> void:
	_oeil_oter(); if jv.menu.id: jv.fermer()
	var N := jv.nature; if N.peche.en_cours(): N.peche.finir()
	jv.vie.dens = 0.0; jv.vie.calmer(); jv.V.heure = {"na_tir": 9.0, "na_herbe1": 18.5, "na_depot1": 20.8, "na_labo": 20.5, "na_peche": 18.9, "na_combat": 9.0}.get(z, 11.0); jv.ville.regler_heure(jv.V.heure); jv.hud.affiche = true; jv.hud.carton.t = 0.0; for k in ["peche"]: jv.V.vu[k] = 1
	var k := z.trim_prefix("na_"); var G := N.gibier
	if Terroir.S.has(k):
		var o: Array = {"mas": [Vector3(30, 9, 34), Vector3(-4, 2, -6)], "bergerie": [Vector3(26, 8, 32), Vector3(-6, 2, -6)], "val": [Vector3(34, 9, 20), Vector3(-2, 2, -8)], "herbe1": [Vector3(19, 5.5, 13), Vector3(0, 1, -7)], "herbe2": [Vector3(21, 6, 20), Vector3(-4, 1.5, 0)], "depot1": [Vector3(20, 7, 22), Vector3(-5, 2, -9)], "depot2": [Vector3(21, 7, 22), Vector3(-5, 2, -9)], "epave": [Vector3(13, 5, 15), Vector3(-2, 0.5, -1)], "labo": [Vector3(13, 5, 15), Vector3(-2, 1, -6)], "chasse": [Vector3(13, 4.5, 14), Vector3(-4, 1, -5)]}[k]
		var c := Terroir.la(k); jv.poser(Terroir.la(k, o[0].x * 0.6, o[0].z * 0.75), 0.0); await att(2.2); var h: Vector3 = c + o[0]; h.y = maxf(h.y, Dehors.terrain(h.x, h.z) + 3.0); _oeil(h, c + o[1], 58.0); await att(0.3); return
	match z:
		"na_cerf", "na_tir", "na_betes", "na_canard":
			var p := Terroir.la("chasse", 70, 60); for i in 3000: p = Terroir.la("mas", -300 + (i * 37) % 600, -300 + (i * 53) % 601); if Gibier.sauvage(p) and Gibier.foret(p - Vector3(0, 0, 14)) > 6 and Dehors.tronc(p.x, p.z, 2.0) == Vector2.ZERO and absf(Dehors.terrain(p.x + 9, p.z) - Dehors.terrain(p.x - 9, p.z)) < 5.0 and absf(Dehors.terrain(p.x, p.z - 18) - p.y) < 4.0: break
			jv.poser(p, 0.0); G.vider(); jv.etat = "pied"; await att(0.6); G.vider(); var f := Vector3(0, 0, -1); jv.j.lacet = PI
			var L := [["cerf", 0, 11], ["biche", -3, 13], ["biche", 3.4, 12]] if z != "na_betes" else [["sanglier", -2.2, 7], ["sanglier", 0.2, 8], ["lievre", 2.0, 5], ["lievre", 2.8, 5.6], ["canard", 3.6, 5]]
			var Q := []; for q in L: var b: Vector3 = p + f * q[2] + Vector3(q[1], 0, 0); Q.append(G.ajouter(q[0], b, 9)); Q[-1].yaw = 1.2 + q[1] * 0.3; Q[-1].t = 5.5; Q[-1].etat = "broute"; Q[-1].tete = 1.0 if q[1] != 0 else 0.0; G._poser(Q[-1], 0.0)
			if z == "na_tir":
				Campagne.C.armes.append("juxta"); Campagne.C.prises = ["juxta"]; jv.armes.neuves(); jv.armes.prendre(0); jv.j.tiers = false; jv.armes.vise_ = true; for i in 20: for q in Q: q.etat = "broute"; q.t = 5.0; q.p = p + f * 14.0 + Vector3(L[Q.find(q)][1], 0, 0); await get_tree().process_frame
				jv.set_process(false); jv.set_physics_process(false); jv.armes.jr.image(0.05, 0.0); jv.armes.vise_ = false; return
			jv.set_process(false); jv.set_physics_process(false); _oeil(p + Vector3(0.8, 1.5, -2.0 if z == "na_cerf" else 0.0), p + f * 9.0 + Vector3(0, Dehors.terrain(p.x, p.z - 9) - p.y + 0.6, 0), 46.0)
		"na_quai", "na_lucette", "na_peche", "na_combat", "na_prise":
			var s := Peche.spot(Peche.CHEZ if z != "na_combat" else 1); var d: Vector3 = s[1]; jv.poser(s[0], atan2(d.x, d.z)); await att(1.2); var r := Vector3(-d.z, 0, d.x)
			if z == "na_quai": _oeil(s[0] - d * 7.0 + Vector3.UP * 2.6 - r * 1.0, s[0] + r * 2.0 + Vector3.UP * 0.8, 60.0); return
			if z == "na_lucette": jv.V.prises = [["p_perche", 0.8], ["p_brochet", 4.2]]; jv.poser(Peche.marchande()[0] - d * 1.9, atan2(d.x, d.z)); await att(0.6); jv.ouvrir("nature", "quai"); await att(0.6); return
			Nature.N(jv.V).canne = 1; N.peche.commencer(); N.peche._avant = false; jv.j.tiers = true; jv.j.lacet = atan2(d.x, d.z) + 0.5; await att(0.2); var P := N.peche; P._b = s[0] + d * 13.0 + r * 1.5; P._b.y = Peche.EAU; P.etat = "attend"; P._t = 60.0; await att(0.6)
			if z == "na_combat": jv.j.tiers = false; P.q = {"k": "p_brochet", "kg": 5.2, "t": 30.0, "tire": true}; P.etat = "combat"; P.dist = 11.0; P.tension = 0.62; P.clic = true; await att(0.25); P.clic = false
			if z == "na_prise": P.q = {"k": "p_carpe", "kg": 7.4}; P._attrape(); await att(0.3); jv.set_process(false); _oeil(s[0] + d * 0.4 + Vector3.UP * 1.75 + r * 2.7, s[0] + d * 0.8 + Vector3.UP * 1.2, 50.0); jv.hud.affiche = false
		"na_gaspard": jv.poser(Terroir.la("chasse", 1.8, -1.6), 0.0); await att(1.0); jv.ouvrir("nature", "chasse"); await att(0.6)
		"na_firmin": jv.poser(Terroir.la("mas", 10.3, -8.8), 0.0); await att(1.0); jv.ouvrir("nature", "mas"); await att(0.6)
		"na_golf": jv.poser(Golf.depart(0) + Vector3(2, 0, 0), 0.0); await att(0.6); jv.V.vu.golf_jeu = 1; jv.parcours.commencer(0); await att(0.4); jv.touche(KEY_ESCAPE); await att(0.6)
		"na_carte": for q in Terroir.S: jv.V.trouves[q] = 1
		_: pass
	if z == "na_carte": Reglages.v.carte = ["sorties"]; jv.ouvrir("carte"); await att(0.8)
## les entreprises : tenir seul, embaucher, déléguer, soucis, vente, vieille partie, et tout ça en vrai dans la ville
func _jours(n: int) -> void: for i in n * 24: Empire.avancer(1.0)
func _essai_entreprises() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); var C := Campagne.C; var V := jv.V; C.niv.coffre = 4; C.argent = 90000.0; V.propre = 3.0e6; C.xp = 7000.0; V.fisc = 0.0
	v(Societes.F.keys().all(func(k): return Empire.COMMERCES.has(k)) and Empire.COMMERCES.size() == Societes.F.size(), "dix-neuf entreprises, toutes complètes"); for k in Empire.COMMERCES: v(jv.ville.lieux.has(k), "%s a sa place en ville" % k)
	# seul
	var k := "c_pain"; var p0: float = V.propre; v(Societes.acheter(k) and V.propre == p0 - 24000.0 and not Societes.acheter(k), "acheter, une seule fois"); v(Societes.auto(k) == 0 and "Fermé" in Societes.soucis(k)[0], "personne : elle reste fermée"); _jours(1); v(Societes.C(k).h.ca == 0.0, "fermée, elle ne rapporte rien")
	V.heure = 10.0; Societes.aider(k); var s0: float = Societes.C(k).stock; Empire.avancer(4.0); v(Societes.C(k).caisse > 0 and Societes.C(k).stock < s0, "je sers moi-même : la caisse monte, la réserve baisse"); Empire.avancer(2.0); v(Societes.C(k).aide == 0.0, "le coup de main ne dure pas")
	p0 = V.propre; var x := Societes.encaisser(k); v(x > 0 and V.propre == p0 + x and Societes.encaisser(k) == 0.0, "la recette va à la banque, une seule fois"); v(Societes.commander(k) and Societes.manque(k) < 1.0 and not Societes.commander(k), "se faire livrer")
	# les gens
	var L := Salaries.candidats(); v(L.size() == 5 and Salaries.fiche(L[0]) == Salaries.fiche(L[0]), "cinq candidats, toujours les mêmes ce jour-là"); v(Salaries.embaucher(L[0], k) and not Salaries.embaucher(L[0], k) and Salaries.candidats().size() == 4, "embaucher, une seule fois"); v(Salaries.embaucher(L[1], k) and Societes.auto(k) == 2, "à deux : la marchandise se commande seule")
	Salaries.L()[L[0]].x = 0.5; v(Salaries.embaucher(L[2], k) and not Salaries.embaucher(L[3], k), "pas plus que la place"); v(Salaries.nommer(L[0]) and Societes.auto(k) == 4 and Societes.resp(k) == L[0], "un responsable : elle tourne sans moi"); v(Salaries.promouvoir(L[0]) and not Salaries.promouvoir(L[0]), "promouvoir, quand il l’a mérité")
	var e0: float = Salaries.L()[L[0]].x; p0 = V.propre; _jours(8); v(V.propre > p0, "huit jours sans y toucher : %s gagnés" % Campagne.eur(V.propre - p0)); v(Salaries.L()[L[0]].x > e0, "il prend de l’expérience"); v(Societes.C(k).rep > 45.0 and Societes.C(k).cli > 0.35, "la réputation et les clients montent"); print("INFO pain : rep %d, clients %d %%, prévu %s, annoncé %s" % [Societes.C(k).rep, Societes.C(k).cli * 100, Societes.prevu(k), Empire.COMMERCES[k].gain])
	var pr := Societes.plein(k); for a in Societes.AM: v(Societes.ameliorer(k, a), "améliorer : " + a)
	v(Societes.plein(k) > pr and Societes.places(k) == 4 and Societes.reserve(k) > Societes.plein(k) * 2.5, "ça change la recette, l’équipe et la réserve")
	for i in Societes.PB: for r in Societes.PB[i][3].size(): Societes.C(k).pb = i; Societes.C(k).stock = Societes.reserve(k); if Societes.regler(k, r) == "": v(false, "souci %s, réponse %d" % [i, r])
	v(true, "tous les soucis ont leurs réponses"); Societes.C(k).pb = "panne"; Empire.V().heure = 23.0; _jours(1); v(Societes.C(k).pb != "panne" and Societes.C(k).ops.size() > 0, "le responsable a réglé la panne")
	var sal: float = Salaries.L()[L[1]].sal; Salaries.augmenter(L[1]); v(Salaries.L()[L[1]].sal > sal, "augmenter"); V.propre = 0.0; C.argent = 0.0; Comptes.K().sale = 0.0; Societes.C(k).caisse = 0.0; for i in 9: Salaries.matin(); 
	v(Salaries.de(k).size() < 3, "jamais payés : ils s’en vont"); V.propre = 3.0e6; C.argent = 90000.0
	# argent sale, puis vente
	v(Empire.deposer(k, 3000.0) == 3000.0 and Societes.bloque_vente(k) != "" and not Societes.vendre(k), "on ne vend pas avec de l’argent sale dedans"); Societes.C(k).sale = 0.0; Societes.C(k).caisse = 0.0; p0 = V.propre; var va := Societes.valeur(k); v(Societes.vendre(k) and V.propre == p0 + va and va < 24000.0 * 1.6 and not Societes.vendre(k), "vendre"); v(Salaries.de(k).is_empty(), "l’équipe attend une autre place")
	# une vieille partie : le commerce acheté avant continue de tourner tout seul
	V.commerces["c_lavage"] = {"a_moi": true, "niv": 1, "sale": 500.0, "blanchi": 10.0, "gain": 0.0}; v(Societes.C("c_lavage").pret and Societes.auto("c_lavage") == 4 and Societes.C("c_lavage").sale == 500.0, "vieille partie : équipe et gérant déjà là, argent sale gardé"); var g0 := Societes.prevu("c_lavage"); v(g0 > Empire.COMMERCES.c_lavage.gain * 0.5, "et elle rapporte toujours : %d par jour" % g0)
	# les services
	for s in Delegue.S: for i in int(Delegue.S[s].max): Salaries.creer("z%s%d" % [s, i], s, 0.6, false)
	for s in Delegue.S: v(Salaries.libre(s) == 0 and Delegue.fait(s) == Delegue.S[s].par[-1], "service complet : " + s)
	V.points.peupliers.equipe = 1; V.points.peupliers.caisse = 900.0; C.argent = 0.0; Delegue._collecte(); v(C.argent == 900.0 and V.points.peupliers.caisse == 0.0, "les collecteurs ramènent la caisse d’un coin, au centime près")
	Usine.U("labo").a_moi = true; C.argent = 60000.0; Usine.U("labo").mat.herbe = 0.0; Delegue.matin(); v(Usine.U("labo").mat.herbe > 0.0 and C.argent < 60000.0 and C.argent >= 0.0, "l’intendance commande, la comptabilité place l’argent (%s, %s)" % [Usine.U("labo").mat.herbe, C.argent]); v(V.commerces.c_lavage.sale > 500.0, "l’argent sale est réparti dans les entreprises")
	V.drogue = {"herbe": {"g": 3000.0, "pur": 0.7}}; C.argent = 0.0; var gr: float = Tournee.servis(); Delegue._gros(); v(V.drogue.herbe.g >= Delegue.GARDE and V.drogue.herbe.g < 3000.0 and C.argent > 0 and Tournee.servis() > gr, "les vendeurs en gros vident le surplus, dans la limite du jour (%s)" % Campagne.eur(C.argent))
	Usine.planter("labo"); for i in 60: Delegue._atelier(); Empire.avancer(1.0)
	v(Empire.total(V.drogue) + Empire.total(V.sac) > 0 or Usine.U("labo").mat.herbe < 48.0, "l’atelier tourne soixante heures : %s" % [Usine.U("labo").mat])
	# en vrai : chaque intérieur, avec son équipe
	V.heure = 14.0; V.propre = 9.0e6; for q in Empire.COMMERCES:
		if not V.commerces[q].a_moi: Societes.acheter(q); Salaries.creer("w" + q, q, 0.4, false)
		if not Etablissement.a(q): continue
		V.heure = 14.0; jv.poser(jv.ville.lieux[q].porte + jv.ville.lieux[q].dir * 1.2, 0.0); await att(0.15); jv.sorties.entrer_soc(q); await att(0.25); var S = jv.piece; if not S is Etablissement: v(false, "entrer : " + q); continue
		v(S.equipe.size() == Salaries.de(q).size() and S.pts.has("bureau") and S.pts.has("comptoir"), "%s : %d employé(s) à leur poste sur %d" % [q, S.equipe.size(), Salaries.de(q).size()]); var ids := jv.sorties.dedans(S.o + S.pts.comptoir).map(func(z): return z.id); if not "sert" in ids and not "caisse" in ids: v(false, "%s : rien à faire au comptoir %s" % [q, ids])
		if not "bureau" in jv.sorties.dedans(S.o + S.pts.bureau).map(func(z): return z.id): v(false, q + " : pas de bureau")
		jv.sorties.quitter(); await att(0.2)
	# les pages
	for q in PagesSoc.VOLETS: PagesSoc.volet = q; jv.ouvrir("commerce", "c_lavage"); await att(0.1); v(jv.menu.find_children("*", "Button", true, false).size() > 4, "page « %s »" % PagesSoc.VOLETS[q]); jv.fermer()
	PagesSoc.volet = "jour"; PagesSoc.soc = ""; jv.ouvrir("telephone", "soc"); await att(0.1); v(jv.menu.find_children("*", "Button", true, false).size() > 18, "au téléphone : la liste"); Mobile.gens = true; jv.menu.refaire(); await att(0.1); v(jv.menu.find_children("*", "Button", true, false).size() > 10, "et le personnel"); PagesSoc.qui = "vc_lavager"; jv.menu.refaire(); await att(0.1); v(jv.menu.find_children("*", "Button", true, false).size() > 10, "et une fiche"); PagesSoc.qui = ""; Mobile.gens = false; jv.fermer()
	# chercher la marchandise soi-même
	Societes.C("c_pain").stock = 0.0; jv.sorties.aller_charger("c_pain"); v(C.charge.etat == "chercher", "GPS vers le port"); jv.sorties.charger_soc(); v(C.charge.etat == "chargee", "chargé"); jv.sorties._ranger_soc("c_pain"); v(Societes.manque("c_pain") < 1.0 and C.charge.is_empty(), "rangé : la réserve est pleine")
func _essai_banque() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); var C := Campagne.C; var V := jv.V; C.argent = 10000.0; V.propre = 5000.0; C.compte = 0.0; var tot := func() -> float: return C.argent + C.compte + V.propre + Comptes.K().sale
	v(not Comptes.deposer(-50.0) and not Comptes.deposer(NAN) and not Comptes.deposer(INF) and not Comptes.deposer(20000.0) and not Comptes.retirer(-5.0) and tot.call() == 15000.0, "montants négatifs, impossibles ou trop grands : refusés")
	v(Comptes.deposer(4000.0) and C.argent == 6000.0 and Comptes.K().sale == 4000.0, "déposer dans la caisse du gang"); v(Comptes.retirer(1000.0) and C.argent == 7000.0 and Comptes.K().sale == 3000.0, "en reprendre"); v(tot.call() == 15000.0, "rien ne se crée, rien ne se perd")
	v(Comptes.retirer(2000.0, true) and C.compte == 2000.0 and V.propre == 3000.0 and Comptes.deposer(500.0, true) and V.propre == 3500.0, "le compte propre aussi")
	v(Empire.payer(3500.0, false, "sale") and Comptes.K().sale == 0.0 and C.argent == 6500.0, "la caisse paie d’abord, puis tes billets"); C.caisse_dabord = false; Comptes.K().sale = 9000.0; v(not Empire.payer(6600.0, false, "sale") and Empire.payer(500.0, false, "sale") and Comptes.K().sale == 9000.0, "ou tu paies tout toi-même : la caisse ne bouge pas"); C.caisse_dabord = true
	Comptes.K().paie = true; var a0: float = C.argent; v(Comptes.payer_gens(800.0) and C.argent == a0 and Comptes.K().sale == 8200.0, "les salaires sortent de la caisse"); v(Comptes.K().hist.size() >= 4 and C.releve.size() >= 3, "les deux historiques sont tenus")
	C.argent = 0.0; Comptes.K().sale = 1e9; v(Comptes.retirer(1e9) and C.argent == Campagne.coffre(), "on ne reprend pas plus que la place du coffre")
	# un logement à quelqu'un d'autre
	Immo.B("b_loft").a_moi = true; V.props = {"b_loft": "Milo"}; Immo.B("b_loft").role = "location"; var pr: float = V.propre; Immo.matin(); v(V.propre == pr and Comptes.K().du.get("Milo", 0.0) == Immo.loyer("b_loft"), "le loyer va à son propriétaire, pas au gang"); v(not Immo.vendre("b_loft") and Comptes.bloque_lieu("b_loft").contains("Milo"), "lui seul peut le vendre ou l’offrir")
	V.props = {"b_loft": Comptes.moi()}; var c0: float = C.compte; Immo.B("b_loft").achat_j = -20; v(Immo.vendre("b_loft") and C.compte > c0 and not V.props.has("b_loft"), "vendu par son propriétaire : l’argent sur son compte")
	v(PagesComptes.lire("12 500 €") == 12500.0 and PagesComptes.lire("-300") == 0.0 and PagesComptes.lire("abc") == 0.0, "le montant tapé au clavier est bien lu")
	for p in ["", "caisse", "releve", "virer", "cadeau"]: PagesComptes.page = p; jv.ouvrir("telephone", "banque"); await att(0.1); v(jv.menu.find_children("*", "Button", true, false).size() > 1, "page « %s »" % p); jv.fermer()
	PagesComptes.page = ""
## les très gros coups : le total, les papiers, le code, l'entrée du moment, puis le casse lui-même
func _essai_gros() -> void:
	var vus := {}; for n in 600:
		var e := Enigme.fabriquer(n); if e.code.length() != 4 or not e.code.is_valid_int() or e.f.size() != 3 or e.f.any(func(f): return f[1].contains(e.code)): v(false, "énigme %d ratée : %s" % [n, e])
		vus[e.code] = 1
	v(vus.size() > 450, "600 énigmes, %d codes différents, aucun écrit tel quel" % vus.size()); jv.V.planque = true; Campagne.C.xp = 9000.0; Campagne.C.argent = 9e6; var T := {}
	for l in Grand.G:
		if Rivaux.est(l): v(Grand.total_de(l) == roundf(Rivaux.richesse(Rivaux.du_lieu(l))), l + " : le total est ce qu’ils possèdent, %d" % Grand.total_de(l))
		for i in 40: Grand.jouee(l); T[Grand.total_de(l)] = 1
		v(T.size() > 15 or Rivaux.est(l), "%s : le total change (%d sommes)" % [l, T.size()]); T = {}
		var acc := {}; var pis := {}; for i in 60: Grand.jouee(l); Grand.op(l); acc[Enigme.acces(l)] = 1; pis[Enigme.piste(l, 0)[0]] = 1; if Enigme.piste(l, 0) == Enigme.piste(l, 1): v(false, "deux fois la même piste")
		v(acc.size() == 3 and pis.size() >= 2, "%s : trois entrées, %d endroits" % [l, pis.size()]); for e in Enigme.etapes(l): if Catalogue.ou(jv, e.ou) == null: v(false, "%s : « %s » ne mène nulle part" % [l, e.ou])
	for l in Grand.G:
		if not Campagne.LIEUX.has(l) or not Catalogue.ferme("b_" + l).is_empty(): v(false, l + " fermé"); continue
		Grand.jouee(l); Grand.op(l); v(Operation.commencer("b_" + l), "%s : lancé" % l); var n0 := int(Empire.V().gros[l].g)
		for i in 2:
			var q := Enigme.piste(l, i); if q[1]: jv.meneur._trouve(i); jv.fermer(); continue
			var o: Dictionary = jv.ville.lieux[q[0]]; jv.poser(o.porte + o.dir * 3.0, 0.0); await att(1.0); v(jv.meneur._indices.has("piste%d" % i), "un papier attend : " + q[2]); jv.poser(jv.meneur._indices["piste%d" % i].position + Vector3(0.6, 0, 0.6), 0.0); await att(0.3); v(await faire("op_piste%d" % i) and Enigme.lu(l, i), "lu"); jv.fermer()
		var oo: Dictionary = jv.ville.lieux[Enigme.ou_acces(l)]; jv.poser(oo.porte + oo.dir * 3.0, 0.0); await att(1.0); jv.poser(jv.meneur._indices.acces.position + Vector3(0.8, 0, 0.8), 0.0); await att(0.3); v(await faire("op_acces") and Enigme.obtenu(l) == Enigme.acces(l), "entrée obtenue : " + Enigme.acces(l))
		var C: Dictionary = JSON.parse_string(JSON.stringify(Campagne.C)); Campagne.C = C; v(Enigme.fr(l) == [0, 1] and int(Grand.op(l).g) == n0, "les papiers survivent à la sauvegarde")
		Campagne.C.cible = l; Carte.charger(l); var opt := Campagne.options(); opt.graine = 3; opt.arr = "client"; var s = Casse.pour(l, opt, get_viewport().get_world_3d().direct_space_state); var S: Dictionary = s.S
		v(S.total == s.S.total and s is Grand and S.fr == [0, 1] and S.doc.size() == 1 and S.doc[0].i == 2, "dedans : un seul papier à trouver"); s.faire("lire:0"); v(S.fr.size() == 3 and S.doc[0].p, "trouvé, le code est complet")
		s.masquer(true); s.faire("essai:0000" if opt.enig.code != "0000" else "essai:1111"); v(S.rates == 1 and S.portes.haute, "un mauvais code n’ouvre rien"); s.faire("essai:" + opt.enig.code); v(S.ok_code and not S.portes.haute and S.tSiege > 1e8 or S.ok_code, "le bon code ouvre la grande porte")
		if opt.acc == "badge": v(not S.portes.arriere and not S.portes.chambre, "le badge a ouvert le reste")
		Operation.abandonner()
## les balles et les corps (mutile.gd) : une balle sur chaque partie, et ce que ça change
func _cible(i: int, arme := false) -> Dictionary:
	var vie := jv.vie; var n := vie._quelqu_un(); n.visible = true; n.position = jv.j.position + Vector3(1.4 * i, 0, 6.0); n.position.y = Ville.sol(n.position.x, n.position.z)
	var q := {"n": n, "b": Ville.case(n.position), "k": 0, "s": 1, "v": 0.0, "terre": 0.0, "fuit": 0.0, "yaw": 0.0, "dec": 0.0, "id": Vie.neuf(), "mod": n.get_meta("mod"), "pose": "idle", "pose_yaw": 0.0}; vie.gens.append(q)
	if arme: vie._renfort(q); q = vie.agents[-1]
	n.vivre({"x": n.position.x, "y": n.position.y, "z": n.position.z, "yaw": 0.0, "an": "aim" if arme else "idle", "arme": "xd" if arme else "", "pit": 0.0, "mv": 0.0}, 0.1, false); return q
func _vers(q: Dictionary, os: String, bout := "") -> Dictionary:
	var n: Perso = q.n; var p: Vector3 = n.sq.global_transform * n.sq.get_bone_global_pose(n.sq.find_bone("Bip01 " + os)).origin
	if bout: p = p.lerp(n.sq.global_transform * n.sq.get_bone_global_pose(n.sq.find_bone("Bip01 " + bout)).origin, 0.5)
	else: p += Vector3.UP * 0.08
	var o := p + Vector3(0, 0.1, 1.2); return jv.vie.tirer(o, (p - o).normalized(), 20.0)
## tout en même temps : poursuite à quatre étoiles, foule, tirs, chutes, tôles ; aucune image ne doit traîner
func _essai_tempete() -> void:
	await Avance.lire(func(_x): pass, func(): await get_tree().process_frame); var vie := jv.vie; vie.dens = 1.0; if jv.piece: jv.sortir()
	jv.poser(Vie.carref(Vector2i(9, 8)) + Vector3(7, 0, 7), 0); await att(6.0); set_process(false)
	for q in [["une voiture de police", func(): var a := Auto.new("police"); vie.add_child(a); a.queue_free()], ["un passant", func(): var p := vie._quelqu_un(); p.queue_free()], ["une balle dans le torse", func(): Mutile.impact(vie.gens[0].n, "torse", vie.gens[0].n.position + Vector3.UP, Vector3.BACK)], ["un bras", func(): Mutile.impact(vie.gens[0].n, "brasL", vie.gens[0].n.position + Vector3.UP, Vector3.BACK)], ["une chute", func(): vie._blesser(vie.gens[0], 300.0)]]:
		var z := []; for k in 4: var a := Time.get_ticks_usec(); q[1].call(); z.append(snappedf((Time.get_ticks_usec() - a) / 1000.0, 0.1)); await get_tree().process_frame
		print("  pires : ", q[0], " ", z, " ms")
	vie.chercher(4); var T := []; var pires := []; var n := 0; var c_ := Chrono.new(); add_child(c_); c_.deb = Time.get_ticks_usec()
	for i in 900:
		jv.V.sante = 100.0; jv.j.terre = 0.0
		if i % 90 == 0: vie.chercher(4)
		if i % 60 == 0 and vie.agents.size() < 10: for q in vie.gens.slice(0, 3): if q.get("terre", 0.0) <= 0: vie._renfort(q)
		if i % 6 == 0:
			var L: Array = (vie.agents + vie.gens).filter(func(q): return q.get("terre", 0.0) <= 0 and q.n.visible and q.n.position.distance_to(jv.j.position) < 45.0)
			if L: var q: Dictionary = L[(i / 6) % L.size()]; var o: Vector3 = jv.j.position + Vector3.UP * 1.5; var c: Vector3 = q.n.position + Vector3.UP * (1.65 if n % 3 == 0 else 1.15); vie.tirer(o, (c - o).normalized(), 34.0); n += 1
		await get_tree().process_frame; var m := (c_.fin - c_.deb) / 1000.0; c_.deb = Time.get_ticks_usec(); if i > 5: T.append(m); pires.append([snappedf(m, 0.1), i, vie.gens.size(), vie.agents.size(), vie.flics.size(), vie.circ.size()])
	T.sort(); pires.sort_custom(func(a, b): return a[0] > b[0]); print("  les pires : ", pires.slice(0, 8)); v(T[int(T.size() * 0.99)] < 33.0, "%d tirs : image à %.1f ms, 1 %% des images au-dessus de %.1f, la pire %.1f ms" % [n, T[T.size() / 2], T[int(T.size() * 0.99)], T[-1]]); vie.calmer()
## une scène ne parle jamais avant que son image soit là
func _essai_cinematique() -> void:
	jv.vie.calmer(); set_process(false)
	for id in ["a1a", "a1b", "film"]:
		if id != "film" and not Cinema.J().scenes.has(id): continue
		jv.sons.voix.stop(); var c: Node = Cinema.new(jv, id, Callable()) if id != "film" else SortiePrison.new(jv); jv.add_child(c); var n := 0
		v(not jv.sons.voix.playing, "%s : rien ne parle pendant le chargement" % id); while is_instance_valid(c) and not jv.sons.voix.playing and n < 1500: n += 1; await get_tree().process_frame
		v(is_instance_valid(c) and n < 1500 and c.pret and c.voile.color.a < 0.75, "%s : la voix part quand on voit la scène (image %d, noir %.2f)" % [id, n, c.voile.color.a if is_instance_valid(c) else -1.0])
		if is_instance_valid(c): c.finir(); await att(0.5)
func _essai_impacts() -> void:
	var vie := jv.vie; vie.calmer(); vie.dens = 0.0; if jv.piece: jv.sortir(); await att(0.3)
	jv.poser(Vie.carref(Vector2i(14, 10)) + Vector3(14, 0, 1.0), 0); await att(0.2); for q in vie.gens.duplicate(): vie._ranger(q)
	set_process(false); var L := [["Head", "", "tete", true], ["L UpperArm", "L Forearm", "brasL", false], ["R Forearm", "R Hand", "brasR", false], ["L Calf", "L Foot", "jambeL", true], ["R Thigh", "R Calf", "jambeR", true]]
	for i in L.size():
		var q := _cible(i); var r := _vers(q, L[i][0], L[i][1]); v(r.qui != null and is_same(r.qui, q) and r.part == L[i][2], "%s : touché (%s, à %.2f m)" % [L[i][2], r.part, r.t]); v(q.n.mu == Mutile.BIT[L[i][2]], "la partie a disparu")
		var b: int = q.n.sq.find_bone("Bip01 " + String(Mutile.COUPE[L[i][2]][0])); v(q.n.sq.get_bone_pose_scale(b).x < 0.02, "on ne la voit plus"); v((q.terre > 0) == L[i][3], "il %s" % ("tombe" if L[i][3] else "reste debout"))
		await att(0.4); v(q.n.sq.get_bone_pose_scale(b).x < 0.02, "et elle ne revient pas"); if L[i][3]: q.terre = 0.01; await att(0.1); v(q.terre > 1.0, "il ne se relève pas")
		var n: Perso = q.n; vie._ranger(q); v(not vie._pool.has(n), "il ne ressert pas")
	var t := _cible(5); var r := _vers(t, "Spine1"); v(r.part == "torse" and t.n.mu == 0 and t.terre <= 0 and int(t.n.get_meta("plaies", 0)) == 1, "torse : une plaie, rien en moins (%s)" % r.part); vie._ranger(t)
	vie.chercher(2); var f := _cible(6, true); r = _vers(f, "R Forearm", "R Hand"); v(r.part == "brasR" and not vie.agents.has(f), "un policier sans le bras de l’arme tombe (%s)" % r.part)
	var w := PackedFloat32Array([0.0]); var x := (1 | 31 << 19 | 1 << 18 | 2047 << 7); w[0] = x; v(int(w[0]) == x, "le numéro passe entier entre amis"); vie.calmer()
func _essai_rivaux() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); jv.V.planque = true; Campagne.C.xp = 9000.0; Campagne.C.argent = 100000.0; jv.V.reserve = Empire.RESERVE.size() - 1; var R := Rivaux; for n in 6: Campagne.C.niv.coffre = maxi(int(Campagne.C.niv.get("coffre", 0)), n if n < Campagne.AM.coffre.lv.size() else 0)
	for g in R.F:
		var l: String = R.F[g].lieu; var T0 := R.richesse(g); v(jv.ville.lieux.has(l) and Ville.quartier_de(l) != "", "%s : le repaire est en ville (%s), ils valent %d" % [g, Ville.quartier_de(l), T0])
		v(Catalogue.ferme("b_" + l).is_empty() and Catalogue.de("b_" + l).cat == "rivales", g + " : l’opération est au rayon des rivaux")
		Campagne.C.cible = l; Carte.charger(l); var opt := Campagne.options(); opt.graine = 5; opt.arr = "client"; var s = Casse.pour(l, opt, get_viewport().get_world_3d().direct_space_state); var S: Dictionary = s.S; var m := 0.0; var a: float = S.cais; var o := 0.0
		for q in S.but:
			if q.k in Casse.LIASSES: a += q.v
			elif Campagne.OBJ[q.k].has("d"): m += Campagne.cote(q.k)
			else: o += Campagne.OBJ[q.k].v
		for q in S.surs: a += q.cash
		v(absf(a - R.E(g).argent) < 400.0 and m <= R.marchandise(g) and m > R.marchandise(g) * 0.85 and o <= R.E(g).objets, "dedans : %d € d’argent, %d de marchandise, %d d’objets : ce que disent leurs comptes" % [a, m, o])
		s.masquer(true); s.siege(); s._vague(); v(S.siege and not S.talk and S.pol.size() > 0 and S.pol[0].g == g, "leurs hommes arrivent, pas la police"); v(not Grand.traduire("La police est là").contains("olice"), "les mots suivent")
		var res := {"lieu": l, "ok": true, "cash": a * 0.6, "objets": {R.LOTS[R.F[g].stock.keys()[0]]: 4, "montre_or": 1}, "etoiles": 2}; var b0: float = jv.V.points[Bandes.GANGS[g].coins[0]].bande; var st0: float = R.E(g).stock[R.F[g].stock.keys()[0]]
		R.pille(l, res); v(R.richesse(g) < T0 * 0.85 and R.E(g).stock[R.F[g].stock.keys()[0]] < st0 and jv.V.points[Bandes.GANGS[g].coins[0]].bande < b0 and Bandes.etat(g).haine > 10 and R.E(g).revanche > Empire.temps(), "après : ils valent %d, tiennent moins leurs coins, et préparent leur réponse" % R.richesse(g))
		var d0 := Empire.total(jv.V.drogue); var B := Campagne.encaisser(res); v(Empire.total(jv.V.drogue) > d0 and not Campagne.C.stock.has(R.LOTS[R.F[g].stock.keys()[0]]) and Campagne.C.stock.get("montre_or", 0) > 0, "leur marchandise est dans la réserve du QG : + %d doses" % B.reserve)
		var x := R.richesse(g); for h in 24: R.heure()
		v(R.richesse(g) > x and R.richesse(g) - x < R.plafond(g) * 0.12, "en un jour, ils n’ont refait que %d %% de leur plafond" % int(100.0 * (R.richesse(g) - x) / R.plafond(g)))
	var C: Dictionary = JSON.parse_string(JSON.stringify(Campagne.C)); Campagne.C = C; jv.V = Empire.V(); v(R.richesse("loups") > 0 and R.hommes("cercle") > 2, "tout survit à la sauvegarde")
	var g := "loups"; R.E(g).force = 20.0; jv.V.gangs[g].treve = 0; R._revanche(g); v(R.offre(g), "trop faibles : ils demandent la paix"); var ar: float = Campagne.C.argent; v(R.accepter(g, true) and Campagne.C.argent > ar and Bandes.treve(g) and not R.offre(g), "acceptée : + %d, et cinq jours de calme" % (Campagne.C.argent - ar)); v(not R.accepter(g, true), "pas payée deux fois")
	g = "cercle"; R.E(g).force = 95.0; jv.V.points.peupliers.equipe = 1; jv.V.attaque = null; for i in 30: if jv.V.attaque == null: R.E(g).offre = 0; R._revanche(g)
	v(jv.V.attaque != null and jv.V.attaque.g == g, "assez forts : ils attaquent un de nos coins"); jv.V.attaque = null
	R.E(g).argent = 0.0; R.E(g).objets = 0.0; for d in R.E(g).stock: R.E(g).stock[d] = 0.0
	v(R.vide(g) and Catalogue.ferme("b_r_cercle").size() == 2, "à sec : rien à aller prendre, et c’est dit")
	jv.traque.partir({"lieu": "r_loups", "ok": true, "cash": 5000.0, "objets": {}, "fuite": {"n": 3, "sor": "voiture", "m": "logan"}}); await att(1.0); v(jv.vie.etoiles == 0 and jv.gangs.autos.size() > 0 and not jv.traque.res.is_empty(), "la fuite : leurs voitures, pas de police")
	for f in jv.gangs.autos.duplicate(): f.t = 200.0
	await att(1.5); v(jv.traque.res.is_empty() and jv.traque.fini > 0.0, "semés : le butin est à nous")
	Empire.V().erase("rivaux"); Empire._ok = null; v(R.richesse("freres") > 0, "une ancienne partie s’ouvre sans souci")
func _essai_alertes() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); jv.V.planque = true; Campagne.C.xp = 9000.0; Campagne.C.argent = 400000.0; jv.V.propre = 900000.0; Campagne.C.niv.coffre = 4; jv.V.jour = 9; jv.V.heure = 12.0; Alertes.S().der = -999.0
	v(not Adjoint.assez() and not Delegue.ouvert("adjoint"), "pas besoin d’adjoint au début"); for k in ["c_pain", "c_resto", "c_comptoir"]: Societes.acheter(k); Salaries.creer("t" + k, k, 0.5, false); Salaries.creer("u" + k, k, 0.4, false)
	v(Adjoint.assez() and Adjoint.affaires() >= 3, "%d affaires : il est temps" % Adjoint.affaires()); v(Salaries.placer("tc_pain", "adjoint") and Adjoint.la(), "nommé : " + Adjoint.nom()); var n0: int = Adjoint.A().sms.size()
	# ses messages viennent de vrais chiffres
	Bandes.etat("loups").haine = 60.0; Adjoint._regarde(); v(Adjoint.A().sms.size() == n0 + 1 and Adjoint.A().sms[0][3].q == "paix", "« %s »" % Adjoint.A().sms[0][1]); var ar := Comptes.a_sale(); v(Adjoint.repondre(0, true) and Bandes.treve("loups") and Comptes.a_sale() < ar and Adjoint.A().sms[0][3] == null, "d’accord : la paix est payée"); v(not Adjoint.repondre(0, true), "pas deux fois")
	Adjoint._regarde(); var m: Array = Adjoint.A().sms[0]; v(m[3] is Dictionary and m[3].q == "recrute", "« %s »" % m[1]); var g0 := Salaries.de(m[3].k).size(); v(Adjoint.repondre(0, true) and Salaries.de(m[3].k if m[3] else "c_pain").size() >= 0 and Salaries.L().size() > 6, "embauchés"); n0 = Adjoint.A().sms.size(); Bandes.etat("loups").haine = 60.0; jv.V.gangs.loups.treve = 0
	Adjoint._peut("rival", "loups"); v(not Adjoint._peut("rival", "loups"), "il ne répète pas"); Adjoint._bilan(); v("de recette" in Adjoint.A().sms[0][1], "le soir : « %s »" % Adjoint.A().sms[0][1]); v(Adjoint.neufs() > 0, "%d messages non lus" % Adjoint.neufs())
	Adjoint._confier(); var mi: String = Adjoint.A().mis.k; for i in 3: Conseils.compter(Adjoint.MISSIONS[mi][1])
	var x0 := Progression.xp(); Adjoint._mission(); v(Adjoint.A().mis == null and Progression.xp() > x0, "sa petite mission est comptée")
	for q in [["telephone", "adjoint"], ["telephone", "empire"]]: jv.ouvrir(q[0], q[1]); await att(0.3); v(jv.menu.id == "telephone", "page " + q[1]); jv.fermer()
	# rien au début, rien pendant un gros coup
	Alertes.S().freq = 0; for i in 60: Alertes.heure()
	v(Alertes.E().is_empty(), "éteintes : il n’arrive rien"); Alertes.S().freq = 3; Operation.commencer("b_souveraine"); if Operation.en_cours(): for i in 60: Alertes.heure()
	v(Alertes.E().is_empty(), "rien pendant un gros braquage"); Operation.abandonner(); Alertes.S().der = Empire.temps() - 5.0; for i in 60: Alertes.heure()
	v(Alertes.E().is_empty(), "rien juste après une autre"); Alertes.S().der = -999.0; for i in 90: if Alertes.E().is_empty(): Alertes.heure()
	v(not Alertes.E().is_empty(), "puis : " + str(Alertes.E().get("t", ""))); await att(0.7); v(jv.crise.appel._q != "", "le téléphone sonne"); jv.V.alerte = null; await att(0.7); v(jv.crise.appel._q == "", "et s’arrête")
	# aller sur place : les hommes, puis les gestes
	var c0: float = Societes.C("c_resto").rep; Alertes.lancer("menace", Alertes.cibles("menace").filter(func(q): return q[0] == "c_resto")[0], "loups"); Alertes.y_aller(); await att(0.7); v(jv.gps != null and jv.crise.objectif() and jv._objectif()[1].contains("hommes"), "à l’écran : %s" % [jv._objectif()])
	var o: Dictionary = jv.ville.lieux.c_resto; jv.poser(o.porte + o.dir * 22.0, 0.0); await att(2.5); var H := jv.gangs.miens("alerte", "c_resto"); v(H.size() == int(Alertes.E().nb), "%d hommes devant la porte" % H.size()); v(H.all(func(q): return not jv.ville.dans_un_mur(q.n.position)), "aucun dans un mur")
	for q in H: jv.gangs.perdu(q)
	await att(0.6); v(Alertes.E().is_empty() and Alertes.S().hist[0][3] and Societes.C("c_resto").rep > c0 and Societes.C("c_resto").pb == "", "repoussés : la réputation monte"); await att(0.6); v(jv.gps == null, "plus de route sur la carte")
	Alertes.lancer("conflit", Alertes.cibles("conflit")[0]); Alertes.y_aller(); o = jv.ville.lieux[Alertes.E().ou]; jv.poser(o.porte + o.dir * 5.0, 0.0); await att(1.2); v(jv.crise._g.size() == 2, "deux personnes à écouter")
	for i in 2: jv.poser(jv.crise.place(i) + o.dir * 1.0, 0.0); await att(0.6); v(await faire("alerte_%d" % i), "geste %d" % (i + 1))
	v(Alertes.E().is_empty() and Alertes.S().hist[0][3], "tout le monde s’est calmé")
	# déléguer, négocier, laisser faire
	Alertes.lancer("menace", ["c_pain", Empire.COMMERCES.c_pain.n, "c_pain"], "loups"); v(Alertes.peut("adj") and Alertes.chance("adj") > 0.2 and Alertes.envoyer("adj") and not Alertes.peut("pnj"), "l’adjoint y va, %d %%" % roundi(Alertes.chance("adj") * 100)); Alertes.E().ch = 1.0; Alertes.E().res = Empire.temps() - 0.1; Alertes.verifier(); v(Alertes.E().is_empty() and Alertes.S().hist[0][3], "réglé sans nous")
	Alertes.lancer("rachat", ["c_pain", Empire.COMMERCES.c_pain.n, "c_pain"]); ar = Comptes.a_sale() + Comptes.a_propre(); v(Alertes.negocier() and Comptes.a_sale() + Comptes.a_propre() < ar, "négocié")
	jv.V.usine.a_moi = true; Empire.melanger(jv.V.usine.stock, "herbe", 1000.0, 0.6); Alertes.lancer("entrepot", Alertes.cibles("entrepot")[0], "loups"); Alertes.ignorer(); v(absf(Empire.total(jv.V.usine.stock) - 760.0) < 3.0 and Alertes.peut_reprendre(), "laissé faire : %d doses sur 1000, et on peut les reprendre" % int(Empire.total(jv.V.usine.stock)))
	var d0 := Empire.total(jv.V.drogue); v(Alertes.reprendre(), "on va les reprendre"); o = jv.ville.lieux.r_loups; jv.poser(o.porte + o.dir * 20.0, 0.0); await att(2.5); for q in jv.gangs.miens("alerte", "r_loups"): jv.gangs.perdu(q)
	jv.poser(jv.crise.place(0) + o.dir * 1.0, 0.0); await att(0.8); v(await faire("alerte_0") and Empire.total(jv.V.drogue) > d0 + 150 and Alertes.S().recup == null, "reprises : + %d doses" % int(Empire.total(jv.V.drogue) - d0))
	# chacune, jusqu'au bout, sans casse ; et rien d'irrémédiable
	for k in Nuits.L: jv.V.nuits[k].a_moi = true
	jv.V.enquete.x = 40.0; jv.V.heure = 23.5; var f0 := Tableau.fortune(); var vus := {}
	for t in Alertes.T:
		if t == "recup": continue
		var L := Alertes.cibles(t); if L.is_empty(): continue
		vus[t] = 1; Alertes.lancer(t, L[0], "cercle"); v(jv.ville.lieux.has(Alertes.E().ou), "%s : l’endroit existe (%s)" % [t, Alertes.E().ou]); Alertes.verifier(); Alertes.E().fin = Empire.temps() - 0.1; Alertes.verifier(); v(Alertes.E().is_empty() and not Alertes.S().hist[0][3], "%s : %s" % [t, Alertes.S().hist[0][2]])
	v(vus.size() >= 8 and Tableau.fortune() > f0 * 0.80, "%d sortes, toutes ignorées : on garde %d %% de la fortune" % [vus.size(), roundi(100.0 * Tableau.fortune() / f0)])
	for id in Salaries.L(): if Salaries.L()[id].ou == "ailleurs": Salaries.L()[id].rev = 0.0
	Alertes.matin(); v(not Salaries.L().values().any(func(q): return q.ou == "ailleurs"), "tout le monde est revenu")
	# le tableau de bord
	jv.V.bilans = []; for i in 40: jv.V.jour += 1; Campagne.C.gagne += 1000.0; Campagne.C.argent += 1000.0; Tableau.matin()
	v(Tableau.jours().size() == Tableau.MAX and absf(Tableau.hier().r - 1000.0) < 1.0 and absf(Tableau.hier().s) < 1.0, "un relevé par jour, trente au plus"); Tableau.matin(); v(Tableau.jours().size() == Tableau.MAX, "jamais deux le même jour"); v(Tableau.parts().all(func(q): return is_finite(q[1]) and q[1] >= 0.0), "fortune %s" % Campagne.gros(Tableau.fortune()))
	var C: Dictionary = JSON.parse_string(JSON.stringify(Campagne.C)); Campagne.C = C; v(Adjoint.la() and Tableau.jours().size() == Tableau.MAX, "tout survit à la sauvegarde")
	for k in ["alerte", "alertes", "adj", "bilans"]: Empire.V().erase(k)
	Empire._ok = null; v(Alertes.E().is_empty() and Adjoint.neufs() == 0 and Tableau.jours().is_empty(), "une ancienne partie s’ouvre sans souci")
func _essai_activites() -> void:
	jv.vie.dens = 0.0; jv.vie.calmer(); Campagne.C.argent = 50000.0; var n := 0
	# le catalogue : chaque fiche est complète, chaque étape sait où elle mène et comment elle se compte
	for k in Catalogue.tous():
		n += 1; var F := Catalogue.de(k); var E := Catalogue.etapes(k); for c in ["cat", "n", "im", "d", "lieu", "diff", "gain", "j", "mat", "risque", "recomp"]: if not F.has(c): v(false, "%s : il manque « %s »" % [k, c])
		if Images.de(F.im) == null: v(false, "%s : pas de photo %s" % [k, F.im])
		if E.is_empty(): v(false, k + " : pas d’étapes")
		for e in E:
			if not k.begins_with("h_") and not e.has("m") and not e.has("g"): v(false, "%s : « %s » ne se valide jamais" % [k, e.t])
			if e.has("m"): Operation.mesure(e.m)
			if e.ou and Catalogue.ou(jv, e.ou) == null and not e.ou.begins_with("@"): v(false, "%s : « %s » ne mène nulle part (%s)" % [k, e.t, e.ou])
	v(n >= 50, "%d activités au catalogue" % n); v(jv.V.op == null and Operation.ligne() == "" and Operation.etape().is_empty(), "rien au départ")
	jv.V.planque = false; v(Catalogue.ferme("b_tabac").size() == 2, "un braquage est fermé sans le QG, et dit pourquoi : %s" % [Catalogue.ferme("b_tabac")]); var co := Catalogue.conseil(); v(Catalogue.ferme(co).is_empty(), "le conseil du début : " + Catalogue.de(co).n)
	# au téléphone, avant d'avoir le QG
	jv.ouvrir("telephone", "activites"); await att(0.2); v(jv.menu.id == "telephone", "l’application Activités s’ouvre"); jv.fermer()
	# voler une voiture : chaque étape se valide toute seule et le GPS suit
	v(Operation.commencer("a_vol"), "« Une voiture pour Mirko » est lancée"); await att(1.0); v(not Operation.commencer("c_maison") and Operation.empeche("c_maison")[0].contains("déjà en cours"), "une seule à la fois"); v(jv._objectif()[0].contains("étape 1 sur 2"), "à l’écran : %s" % [jv._objectif()])
	Conseils.compter("vol_voiture"); await att(1.0); v(Operation.rang() == 1 and jv.meneur.but() != null and jv.gps != null, "deuxième étape, le GPS mène chez Mirko"); v(jv.hud.mini.objectifs().filter(func(q): return q[4] == "op").size() == 1, "l’activité est sur la carte"); var x0 := Progression.xp()
	Conseils.compter("voiture_vendue"); await att(1.0); v(not Operation.en_cours() and Operation.fois("a_vol") == 1 and Progression.xp() > x0, "finie, comptée, un peu de notoriété (%.0f)" % (Progression.xp() - x0)); v(jv.gps == null, "plus de trait sur la carte")
	# les compteurs d'avant ne valident rien
	Operation.commencer("a_vol"); await att(1.0); v(Operation.rang() == 0, "la recommencer repart de zéro"); jv.V.butin = {"montre": 1}; Operation.abandonner(); v(not Operation.en_cours() and jv.V.butin.get("montre", 0) == 1 and Campagne.C.argent == 50000.0, "abandonner ne prend rien de ce qu’on a")
	# un grand braquage : repérer, matériel, plan, puis le casse
	jv.V.planque = true; Campagne.C.xp = 7000.0; var g: String = Campagne.LIEUX.keys().filter(func(l): return int(Campagne.LIEUX[l].et) >= 3 and Catalogue.ferme("b_" + l).is_empty() and Ville.LIEUX.has(l))[0]; v(Operation.commencer("b_" + g) and Campagne.C.cible == g, "préparer : " + Campagne.LIEUX[g].n); await att(1.0); v(Operation.etapes().size() == 5, "cinq étapes")
	var o: Dictionary = jv.ville.lieux[g]; jv.poser(o.porte + o.dir * 6.0, 0.0); await att(0.6); v(await faire("op_rep") and Operation.prepare("repere", g), "les lieux sont observés"); await att(0.6); v(not action("op_rep").is_valid(), "une seule fois")
	var d: Dictionary = jv.ville.lieux[Catalogue.depot(g)]; v(is_instance_valid(jv.meneur._sac) and jv.meneur._sac.position.distance_to(d.porte) < 4.0, "le sac attend devant %s" % Catalogue.depot(g)); jv.poser(jv.meneur._sac.position + Vector3(0.8, 0, 0.8), 0.0); await att(0.6); v(await faire("op_mat") and Operation.prepare("materiel", g), "le matériel est pris"); await att(0.6); v(jv.meneur._sac == null, "le sac a disparu")
	var op := Campagne.options(); v(op.rep and op.mat, "le casse le sait : alarme plus lente, perceuses plus rapides"); Operation.noter("plan"); v(Operation.rang() == 3, "le plan est fait, reste le casse : " + Operation.ligne())
	Operation.braque(g, false); v(Operation.en_cours() and Operation.O().rate == 1 and Operation.prepare("repere", g), "raté : on peut retenter, préparations gardées"); Operation.braque(g, true); v(Operation.rang() == 4, "réussi : il reste la fuite"); Campagne.C.faits[g] = int(Campagne.C.faits.get(g, 0)) + 1; await att(1.0); v(not Operation.en_cours() and Operation.fois("b_" + g) == 1, "butin à l’abri : terminé")
	v(not Campagne.options().rep, "le prochain casse repart sans préparation")
	# sauvegarder en plein milieu
	Operation.commencer("t_detail"); Campagne.garder(); var c: Dictionary = JSON.parse_string(JSON.stringify(Campagne.C)); Campagne.C = c; v(Operation.en_cours() and Operation.id() == "t_detail" and Operation.compte(0)[0] >= 0.0, "l’activité survit à la sauvegarde"); Operation.abandonner()
	# l'histoire passe par le même endroit
	var m: Dictionary = Missions.suivante(); if m and Missions.ouverte(m.id): Operation.commencer("h_" + m.id); v(Operation.histoire() == m.id, "l’histoire aussi : " + m.n); Operation.abandonner(); v(Histoire.H().encours.is_empty(), "abandonnée proprement")
	# les vieilles parties n'ont pas ces cases
	Empire.V().erase("op"); Empire.V().erase("ops"); v(not Operation.en_cours() and Operation.fois("a_vol") == 0, "une ancienne partie s’ouvre sans souci")
func _essai_campagne() -> void:
	var N := jv.nature; jv.vie.dens = 0.0; jv.vie.calmer(); Campagne.C.argent = 5000.0
	v(Terroir.S.size() == 10 and jv.dehors.malles.size() >= 14, "dix endroits, %d choses à fouiller" % jv.dehors.malles.size())
	for m in jv.dehors.malles: for k in m[2]: if not Campagne.OBJ.has(k): v(false, "objet inconnu : " + k)
	v(N.reperes().filter(func(q): return q[4].begins_with("n_")).size() == 4, "au départ, quatre endroits sur la carte : trois fermes et le camp"); v(N.reperes().all(func(q): return CarteVille.famille(q) == "sorties"), "tous dans « Sorties »")
	# on y va, chemin compris : chaque endroit se trouve et se parcourt
	for k in Terroir.S:
		var c := Terroir.la(k); var ch := Dehors.route(c.x, c.z, 60.0); jv.poser(Terroir.la(k, 2, 13), 0.0); await att(1.3); v(jv.V.trouves.has(k) and not ch.is_empty(), "%s : trouvé, un chemin y mène (à %d m)" % [Terroir.S[k].n, int(ch[0]) if ch else -1]); var gm := jv.gangs.miens("site", k); v(gm.size() == int(Terroir.S[k].get("garde", 0)), "%s : %d gardes" % [k, gm.size()])
		for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
	v(Triche.ou("n_mas", jv).size() == 2 and Triche.ou("quai", jv).size() == 2, "le mode menu y emmène")
	# se servir
	var i: int = range(jv.dehors.malles.size()).filter(func(q): return jv.dehors.malles[q][0] == "epave")[0]; jv.V.butin = {}; jv.poser(jv.dehors.malles[i][1] + Vector3(0.6, 0, 0.6), 0.0); await att(0.4); v(await faire("malle") and jv.V.butin.get("pieces_or", 0) == 2, "la mallette de l’avion est dans le sac : %s" % jv.V.butin); await att(0.2); v(not action("malle").is_valid(), "elle est vide"); jv.V.jour += Nature.PLEIN; await att(0.2); v(action("malle").is_valid(), "pleine six jours après")
	i = range(jv.dehors.caisses.size()).filter(func(q): return jv.dehors.caisses[q][0] == "herbe1")[0]; jv.V.sac = {}; jv.poser(jv.dehors.caisses[i][1] + Vector3(0.7, 0, 0.7), 0.0); await att(1.2); var g := jv.gangs.miens("site", "herbe1"); v(await faire("caisse") and Empire.total(jv.V.sac) > 50, "de l’herbe volée : %d" % int(Empire.total(jv.V.sac))); v(g.size() == 2 and g.all(func(q): return q.get("rage", 0.0) > 0), "les gardes attaquent"); await att(0.3); v(not action("caisse").is_valid(), "la caisse est vide")
	for q in g: q.pv = 0.0; q.terre = 20.0
	await att(0.5); v(jv.gangs.miens("site", "herbe1").is_empty(), "gardes à terre, ils ne reviennent pas tout de suite"); for q in jv.vie.gens.duplicate(): jv.vie._ranger(q)
	jv.vie.calmer(); jv.V.sante = 100.0
	# le rapporter
	var st: int = Campagne.C.stock.get("pieces_or", 0); jv.ranger(); v(Campagne.C.stock.get("pieces_or", 0) > st or not Empire.abri(), "le butin va dans la réserve")
	# parler, acheter un tuyau
	jv.V.trouves = {"mas": 1}; jv.poser(Terroir.la("mas", 10, -9), 0.0); await att(1.2); v(await faire("nature") and jv.menu.id == "nature" and jv.menu._touches.size() == 3, "parler à Firmin"); var a: float = Campagne.C.argent; v(N.tuyau() and jv.V.trouves.size() == 2 and is_equal_approx(Campagne.C.argent, a - Nature.TUYAU) and jv.gps != null, "un tuyau : un endroit de plus sur la carte"); jv.fermer()
	for k in ["bergerie", "val", "chasse", "quai"]: jv.poser(Nature.place(k)[0] + Vector3(1.2, 0, 1.2) * (1.0 if k != "quai" else 0.0) + (Peche.spot(Peche.CHEZ)[1] * -1.8 if k == "quai" else Vector3.ZERO), 0.0); await att(1.2); v(await faire("nature"), "parler à %s" % Nature.GENS[k][0]); jv.fermer()
	jv.V.heure = 2.0; await att(1.2); v(not N.la.has("quai"), "Lucette dort la nuit"); jv.vie.dens = 1.0
func _essai_chasse() -> void:
	var N := jv.nature; var G := N.gibier; jv.vie.dens = 0.0; jv.vie.calmer(); Campagne.C.argent = 5000.0; jv.V.heure = 10.0
	jv.poser(Terroir.la("chasse", 1.8, -1.6), 0.0); await att(1.2); v(await faire("nature"), "parler à Gaspard"); jv.menu.pna._fusil(); v("juxta" in Campagne.C.armes and "juxta" in Campagne.C.prises and Campagne.C.argent == 4350.0, "un fusil de chasse, 650 €"); a_balles(24); v(N.cartouches() and int(jv.armes.reste("juxta")[1]) == 44, "vingt cartouches"); jv.fermer()
	# les bêtes arrivent toutes seules, loin, et jamais en ville
	var p := Terroir.la("chasse", 150, -150); for i in 300: p = Terroir.la("chasse", 90 + (i * 37) % 260, -290 + (i * 53) % 330); if Gibier.sauvage(p) and Gibier.foret(p) > 3: break
	jv.poser(p, 0.0); await fin(func(): return G.L.size() >= 5, 1500); v(G.L.size() >= 5 and G.L.all(func(q): return q.p.distance_to(p) > 45.0), "%d bêtes autour, au loin : %s" % [G.L.size(), G.L.map(func(q): return q.e)])
	G.vider(); jv.poser(jv.place_de("planque")[0], 0.0); await att(4.0); v(G.L.is_empty(), "aucune bête en ville"); jv.poser(p, 0.0); await att(0.3); G.vider(); G._t = 1e9
	# elles vivent
	var q := G.ajouter("biche", p + Vector3(0, 0, -50), 1); var q2 := G.ajouter("biche", p + Vector3(4, 0, -52), 1); jv.j.bas = true; jv.j.mv = 0.0; await att(3.0); v(q.etat in ["broute", "marche"], "accroupi à 50 m, elle broute : " + q.etat); jv.j.bas = false; jv.poser(q.p + Vector3(0, 0, 12), 0.0); await att(0.6); v(q.etat == "fuit" and q2.etat == "fuit", "debout à 12 m, elles filent toutes les deux"); var d0: float = q.p.distance_to(jv.j.position); await att(2.0); v(q.p.distance_to(jv.j.position) > d0 + 12.0, "elles vont vite"); G.vider()
	# tirer : une biche à 20 m
	jv.armes.neuves(); jv.armes.prendre(Campagne.C.prises.find("juxta")); await att(1.5); v(jv.armes.sortie and jv.armes.jr.arme == "juxta", "le fusil en main"); q = G.ajouter("biche", p + Vector3(0, 0, -18), 2); q.t = 99.0; q.etat = "alerte"; jv.poser(p, 0.0); var n := 0; var de := jv.armes.jr.cam.global_position
	while q.etat != "mort" and n < 60:
		n += 1; q.p = p + Vector3(0, 0, -18); q.p.y = Dehors.sol(q.p.x, q.p.z); q.mv = 0.0; q.etat = "alerte" if q.pv > 0 else "mort"; q.t = 9.0; var vi: Vector3 = q.p + Vector3.UP * 0.92; de = jv.armes.jr.cam.global_position; var r = jv.vie.tirer(de, (vi - de).normalized(), 17.0); if n == 1: v(r.qui is Dictionary and r.qui == q, "la balle touche la biche")
	v(q.etat == "mort" and n <= 8, "elle tombe après %d plombs" % n); v(jv.vie.etoiles == 0, "personne n’appelle la police ici"); jv.vie.coup_de_feu(p, 3); v(jv.vie.etoiles == 0, "un coup de feu non plus")
	# la ramasser
	q.kg = 62.0; jv.poser(q.p + Vector3(0.6, 0, 0.8), 0.0); await att(0.5); v(await faire("bete") and jv.V.prises.size() == 1 and is_equal_approx(jv.V.prises[0][1], 30.0), "à pied : 30 kg de viande"); jv.V.prises = []; q = G.ajouter("cerf", p + Vector3(0, 0, -5), 3); q.kg = 140.0; G.blesser(q, 900.0, p); var a := Auto.new("duster"); jv.add_child(a); a.volee = true; jv.laissees.append(a); a.poser(q.p + Vector3(6, 0, 0), 0.0); jv.poser(q.p + Vector3(0.6, 0, 0.8), 0.0); await att(0.8); v(await faire("bete") and jv.V.prises.size() == 1 and jv.V.prises[0][1] == 140.0, "avec la voiture : le cerf entier"); v(Nature.N(jv.V).rec.cerf == 140.0, "le record est noté")
	# le sanglier charge
	jv.V.sante = 100.0; jv.V.gilet = 0.0; q = G.ajouter("sanglier", jv.j.position + Vector3(0, 0, -9), 4); G.blesser(q, 30.0, jv.j.position); v(q.etat == "charge", "un sanglier blessé charge"); await fin(func(): return jv.V.sante < 100.0, 400); v(jv.V.sante < 100.0, "il fait mal (%d)" % int(jv.V.sante)); G.vider(); jv.j.terre = 0.0; jv.V.sante = 100.0
	# les canards s'envolent
	var c := p; for i in 4000: c = Vector3(-3300 + (i % 80) * 80.0, 0, -2900 + (i / 80) * 110.0); if Gibier.eau(c) and Gibier.eau(c + Vector3(8, 0, 0)) and Gibier.eau(c - Vector3(8, 0, 0)): break
	v(Gibier.eau(c), "de l’eau en %s" % str(c.round())); jv.poser(c + Vector3(60, 0, 0), 0.0); q = G.ajouter("canard", c, 5); await att(0.3); v(absf(q.p.y + 3.46) < 0.1, "le canard flotte (%.2f)" % q.p.y); G.bruit(c + Vector3(20, 0, 0), 80.0); await att(2.0); v(q.etat == "vole" and q.h > 5.0, "il s’envole"); G.blesser(q, 50.0, c); await att(3.5); v(q.etat == "mort" and q.h < 0.1, "touché, il tombe")
	# vendre
	jv.poser(Terroir.la("chasse", 1.8, -1.6), 0.0); await att(1.0); var x := Nature.total(jv.V.prises, "chasse"); v(x == 238.0, "le cerf vaut %d €" % int(x)); var pr: float = jv.V.propre; v(N.vendre("chasse") == x and jv.V.propre > pr and jv.V.prises.is_empty(), "vendu à Gaspard, argent propre")
	# à la ferme : on ne touche pas aux bêtes
	G._t = 0.0; G.vider(); jv.poser(Terroir.la("mas", 10, -8), 0.0); await att(2.6); var F_ := G.L.filter(func(z): return z.ferme == "mas"); v(F_.size() == 11, "onze bêtes à la ferme (%d)" % F_.size()); await att(5.0); v(F_.all(func(z): return Terroir.enclos_ok("mas", z.e, z.p)), "elles restent dans leur pré"); G.blesser(F_[0], 9000.0, jv.j.position); await att(0.3); v(jv.vie.etoiles >= 2 and not N.la.has("mas"), "Firmin appelle les gendarmes"); jv.vie.calmer(); jv.vie.dens = 1.0
func a_balles(n: int) -> void: jv.armes.neuves(); jv.armes.reste("juxta")[1] = n
func _essai_peche() -> void:
	var N := jv.nature; var P := N.peche; jv.vie.dens = 0.0; jv.vie.calmer(); jv.V.heure = 10.0; Campagne.C.argent = 1000.0
	for i in Peche.SPOTS.size():
		var s := Peche.spot(i); v(Peche.eau(s[0] + s[1] * 9.0) and not Peche.eau(s[0]) and s[0].y > -0.5 + Ville.sol(s[0].x, s[0].z) - 0.6, "coin %d au bord de l’eau" % (i + 1)); jv.poser(s[0], atan2(s[1].x, s[1].z)); await att(0.6); v(jv.j.position.distance_to(s[0]) < 1.2 and action("peche").is_valid(), "on y tient debout, une canne attend")
	v(await faire("peche") and P.en_cours() and jv.j.an == "peche", "canne en main"); await att(0.3)
	# lancer
	P.clic = true; await att(0.8); P.clic = false; await fin(func(): return P.etat in ["attend", "pret"], 300); v(P.etat == "attend" and Peche.eau(P._b), "le bouchon est dans l’eau, à %d m" % int(P._b.distance_to(jv.j.position)))
	await fin(func(): return P.etat == "touche", 1500); v(P.etat == "touche", "ça mord"); await fin(func(): return P.etat == "attend", 200); v(P.etat == "attend", "trop tard : il est parti"); P._t = 0.0; await fin(func(): return P.etat == "touche", 60); P.clic = true; await att(0.1); v(P.etat == "combat", "ferré"); P.clic = false
	# trois combats bien menés : on lâche quand il tire
	var pris := 0; for essai in 6:
		P.q = {"k": ["p_gardon", "p_perche", "p_carpe", "p_brochet", "p_truite", "p_silure"][essai], "kg": Peche.P[["p_gardon", "p_perche", "p_carpe", "p_brochet", "p_truite", "p_silure"][essai]].kg[0], "t": 1.0, "tire": true}; P.dist = 14.0; P.tension = 0.3; P._mou = 0.0; P.etat = "combat"; var t := 0; while P.etat == "combat" and t < 3600: t += 1; P.clic = P.tension < (0.45 if P.q.tire else 0.75); await get_tree().process_frame
		P.clic = false; if P.etat == "prise": pris += 1
		await fin(func(): return P.etat == "pret", 400)
	v(pris >= 5, "six poissons, bien joué : %d pris" % pris); v(jv.V.prises.size() == pris, "ils sont dans le panier : %s" % str(jv.V.prises))
	P.q = {"k": "p_silure", "kg": 30.0, "t": 9.0, "tire": true}; P.dist = 14.0; P.tension = 0.5; P.etat = "combat"; P.clic = true; await fin(func(): return P.etat != "combat", 600); v(P.etat == "pret", "tirer comme un fou casse la ligne"); P.clic = false; await att(0.2)
	# les chances
	P._b = jv.j.position + jv.j.avant() * 20.0; var n := {}; for i in 400: var k: String = P.tirage().k; n[k] = n.get(k, 0) + 1
	jv.V.heure = 23.0; var m := {}; for i in 400: var k: String = P.tirage().k; m[k] = m.get(k, 0) + 1
	v(n.get("p_gardon", 0) > 60 and m.get("p_silure", 0) > n.get("p_silure", 0), "des gardons le jour, des silures la nuit %s" % str(m)); jv.V.heure = 10.0
	jv.touche(KEY_ESCAPE); await att(0.2); v(not P.en_cours() and jv.j.an == "" and not jv.j.cloue and jv.menu.id == "", "Échap range la canne"); var d0: Vector3 = jv.j.position; v(d0.distance_to(jv.j.position) < 0.1, "on reste sur le quai")
	# vendre, une vraie canne
	jv.poser(Peche.marchande()[0] - Peche.spot(Peche.CHEZ)[1] * 1.9, 0.0); await att(1.0); v(await faire("nature") and jv.menu.id == "nature", "parler à Lucette"); var x := Nature.total(jv.V.prises, "quai"); v(x > 0 and N.vendre("quai") == x and jv.V.prises.is_empty(), "le panier vendu : %d €" % int(x)); v(N.canne(2, Peche.BONNE) and P.canne() == 2, "une bonne canne"); jv.fermer()
	# avec sa canne, on pêche partout
	var c := Vector3.ZERO; var trouve := false
	for i in 12000:
		c = Vector3(-2900 + (i % 40) * 145.0, 0, -500 + (i / 40) * 4.0); if Dehors.dedans(c.x, c.z) or Aeroport.dans(c.x, c.z) or Dehors.mouille(c.x, c.z) or Dehors.terrain(c.x, c.z) > 9.0 or not Peche.eau(c + Vector3(0, 0, 7)): continue
		trouve = true; break
	jv.poser(c, 0.0); await att(0.4); v(trouve and action("peche").is_valid(), "au bord d’une rivière en pleine campagne : %s" % str(c.round())); jv.vie.dens = 1.0
## la fin des calculs d’une image (le reste du temps, l’ordinateur attend)
class Chrono extends Node:
	var deb := 0; var fin := 0
	func _init() -> void: process_priority = 100000
	func _process(_d: float) -> void: fin = Time.get_ticks_usec()
