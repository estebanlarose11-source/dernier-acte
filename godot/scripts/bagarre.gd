class_name Bagarre extends Node3D
## Les passants : leur parler, les embrouiller, leur faire les poches, les frapper. Chacun a son caractère : certains fuient, d'autres crient, d'autres se battent.
## Vie fait marcher tout le monde ; ici on ne s'occupe que de ceux avec qui il se passe quelque chose (clés « rage », « sonne », « appel » du passant).
const PORTEE := 1.55           # ce qu'un poing atteint
const FORCE := 26.0            # un coup de poing, sur 100
const PHRASES := {
	"bonjour": ["« Bonjour. »", "« Vous cherchez votre chemin ? »", "« Belle journée, non ? »", "« J’ai pas une minute, désolé. »", "« Il paraît que ça cambriole dans le coin… »", "« Vous êtes d’ici ? »", "« Le Néon ouvre à 23 h, si vous cherchez à sortir. »", "« Y a encore eu du grabuge cette nuit. »"],
	"bonsoir": ["« Bonsoir. »", "« Faut pas traîner ici à cette heure. »", "« T’as du feu ? »", "« Rentrez bien. »"],
	"rale": ["« Eh ! Ça va pas ? »", "« Tu me parles comme ça, toi ? »", "« Dégage, sérieux. »", "« C’est quoi ton problème ? »"],
	"rage": ["« Viens là, toi ! »", "« Tu l’as cherché ! »", "« Je vais t’en coller une ! »", "« Allez, on règle ça ! »"],
	"peur": ["« Laissez-moi tranquille ! »", "« Au secours ! »", "« J’appelle la police ! »", "« Ne me frappez pas ! »"],
	"poche": ["« Eh ! Mon portefeuille ! »", "« Au voleur ! »", "« Ta main, là, elle fait quoi ? »"],
	"choc": ["« Regarde où tu vas ! »", "« Aïe ! Doucement ! »"],
	"renfort": ["« Lâche-le ! »", "« Eh, toi ! Laisse-le ! »"],
	"fini": ["« C’est bon, c’est bon… »", "« Stop, j’arrête ! »", "« T’es malade ! »"]}
var jv: JeuVille
var vie: Vie
var cote := 0                  # la main du prochain coup
var _cd := 0.0
var _parle := {}               # à qui on vient de parler
var _parleT := 0.0

func _init(v: JeuVille) -> void: jv = v; vie = v.vie; name = "Bagarre"
func libre() -> bool: return jv.piece == null and jv.auto == null and jv.detenu == null and jv.etat == "pied" and jv.j.terre <= 0 and not jv.armes.sortie
## le courage d'un passant, toujours le même pour lui : au-dessus de 0,62 il rend les coups
static func courage(q: Dictionary) -> float: return q.get_or_add("cran", fposmod(hash(q.id) * 0.000137, 1.0))
func dire(q: Dictionary, k: String) -> void: bulle(q, PHRASES[k].pick_random())
func bulle(q: Dictionary, x: String, qui := "") -> void:
	var l: Label3D = q.n.get_node_or_null("bulle")
	if l == null:
		l = Label3D.new(); l.name = "bulle"; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.font = Hud.T2; l.font_size = 40; l.pixel_size = 0.0036; l.outline_size = 12; l.outline_modulate = Color(0, 0, 0, 0.8); l.position.y = 2.02; l.no_depth_test = true; l.render_priority = 5; l.outline_render_priority = 4; q.n.add_child(l)
	l.text = x; l.visible = true; q.bulle = maxf(3.2, jv.sons.parler(x, qui, q.n.position + Vector3.UP * 1.6, Causeur.femme(q), Causeur.graine(q)) + 0.3)

# ───── ce qu'on peut faire avec la personne d'en face
func proche(r := 2.0) -> Dictionary:
	var b := {}; var m := r; var p = jv.j.position; var f = jv.j.avant()
	for q in vie.gens:
		if q.has("ronde") or not q.n.visible or q.has("clan") and q.terre <= 0: continue
		var d: Vector3 = q.n.position - p; d.y = 0; var e: float = d.length(); if e < m and (e < 0.6 or f.dot(d / e) > 0.35): m = e; b = q
	return b
func actions(L: Array) -> void:
	if not libre(): return
	var q := proche(); if q.is_empty() or q.get("rage", 0.0) > 0: return
	var e: float = vie.dist(q.n.position)
	if q.terre > 0:
		if not q.get("vide", false) and q.has("sonne"): L.append(JeuVille._a("poches", "Fouiller ses poches", e, 0.9, vider.bind(q, true)))
		return
	if q.fuit > 0: return
	var de: Vector3 = (jv.j.position - q.n.position).normalized(); var dos := Vector3(sin(q.yaw), 0, cos(q.yaw)).dot(de) < 0.1
	if dos and not q.get("vide", false): L.append(JeuVille._a("pick", "Lui faire les poches" + ("" if jv.j.bas else " (accroupi, c’est plus sûr)"), e, 1.1, poches.bind(q)))
	elif is_same(q, _parle) and _parleT > 0: L.append(JeuVille._a("embrouille", "L’embrouiller", e, 0.25, embrouiller.bind(q)))
	else: L.append(JeuVille._a("parler", "Lui parler", e, 0.2, parler.bind(q)))
func parler(q: Dictionary) -> void:
	_parle = q; _parleT = 9.0; q.stop = 5.0; dire(q, "bonjour" if vie.v.nuit < 0.6 else "bonsoir")
	if randf() < 0.16 and not q.has("tuyau"):   # quelqu'un de bavard : il raconte une maison du coin
		q.tuyau = true; var p = jv.j.position; var b = null; var m := 90.0
		for o in vie.v.bats: if jv._cambriolable(o) and o.genre in ["appart", "maison", "villa"] and not jv.vide(o) and not jv.repere(o): var d: float = o.porte.distance_to(p); if d < m: m = d; b = o
		if b: bulle(q, "« Les voisins d’à côté sont partis, je crois… »"); jv.reperer(b)
func embrouiller(q: Dictionary) -> void:
	_parleT = 0.0; var c := courage(q); if c > 0.5: enrager(q); return
	if c > 0.25: dire(q, "rale"); q.stop = 1.5; q.cran = c + 0.2
	else: fuir(q)
## faire les poches : dans le dos et accroupi, presque sûr ; sinon il sent la main
func chance(q: Dictionary) -> float: return clampf((0.90 if jv.j.bas else 0.62) - 0.10 * float(q.get("stop", 0.0) > 0) + 0.05 * Progression.palier(), 0.1, 0.97)
func poches(q: Dictionary) -> void:
	if randf() < chance(q): vider(q, false); return
	dire(q, "poche"); reagir(q)
func vider(q: Dictionary, _ko: bool) -> void:
	q.vide = true; jv.sons.jouer("zip"); var chic: bool = "Business" in str(q.get("mod", "")); var x := float(randi_range(40, 260) if chic else randi_range(10, 110)); Empire.sale(x); var mots := [Campagne.eur(x)]; var B: Dictionary = jv.V.get_or_add("butin", {})
	for z in [["mobile", 0.45], ["montre", 0.16 if chic else 0.04], ["bague", 0.03]]:
		if randf() < z[1] and jv.poids() + float(Campagne.OBJ[z[0]].p) <= jv.sac_max(): B[z[0]] = int(B.get(z[0], 0)) + 1; mots.append(Campagne.OBJ[z[0]].n.to_lower())
	jv.dire("+ " + ", ".join(mots), "or"); Empire.stat("passants", 1)

# ───── se battre
func reagir(q: Dictionary) -> void:   # on vient de lui faire du mal
	q.stop = 0.0; q.erase("pose")
	if courage(q) > 0.45: enrager(q)
	else: fuir(q); q.appel = 5.0
func enrager(q: Dictionary) -> void:
	q.erase("pose"); q.fuit = 0.0; q.stop = 0.0; q.rage = 24.0; q.cd = randf_range(0.6, 1.1); dire(q, "rage"); vie.controle = {} if vie.controle.get("q") == q else vie.controle
	if not jv.V.vu.has("bagarre"): jv.V.vu.bagarre = 1; jv.hud.conseil("Il veut se battre. Clic gauche : enchaîner. Maj + clic : coup de pied. Clic droit : la garde (au dernier moment, tu le contres). Espace : esquiver.", 12.0)
func fuir(q: Dictionary) -> void: q.erase("pose"); q.rage = 0.0; q.stop = 0.0; q.fuit = 11.0; dire(q, "peur")
## ton coup : la personne devant toi. Cliquer sans s'arrêter enchaîne (direct, direct, crochet, uppercut) ; Maj + clic : coup de pied, il tombe s'il est sonné
var _n := 0                    # où on en est de l'enchaînement
var _nT := 0.0
var _file: Array = []          # les coups partis qui n'ont pas encore touché
func lancer() -> Array:        # [geste, main, force] ; partagé avec la prison
	var g: int = Coups.PIED if Touches.tient(KEY_SHIFT) and jv.j.souffle > 0.15 or pied_ else Coups.SUITE[_n % 4]; _n = 0 if _nT <= 0 or g == Coups.PIED else _n; if _nT <= 0 and g != Coups.PIED: g = Coups.SUITE[0]
	_n += int(g != Coups.PIED); _nT = 0.95; cote = 1 - cote; if g == Coups.PIED: cote = 1
	var k := 1.0 if jv.j.souffle > 0.08 else 0.6; jv.j.souffle = maxf(0, jv.j.souffle - [0.03, 0.045, 0.055, 0.08][g]); jv.j.boxer(cote, g); if jv.j.elan > 0: k *= 1.35; jv.j.elan = 0.0
	return [g, cote, k * Coups.G[g][3] * randf_range(0.88, 1.15) * jv.sorties.poing()]
var pied_ := false             # pour les essais
func plus_tard(g: int, f: Callable) -> void: _file.append([Coups.G[g][0] * Coups.G[g][1], f])
func frapper() -> bool:
	if jv.detenu: return jv.detenu.rixe.frapper()
	if not libre() or _cd > 0 or jv.parade() or jv.j.esq > 0: return false
	var c := lancer(); _cd = Coups.G[c[0]][0] + 0.05; var p = jv.j.position; var f = jv.j.avant(); var b := {}; var m: float = Coups.G[c[0]][2] + 0.1
	for q in vie.gens + vie.agents + vie.fant:
		if q.get("terre", 0.0) > 0 or q.get("tombe", 0.0) > 0 or not q.n.visible: continue
		var d: Vector3 = q.n.position - p; d.y = 0; var e: float = d.length(); if e < m and (e < 0.5 or f.dot(d / e) > 0.45): m = e; b = q
	if b.is_empty(): jv.sons.jouer("sac", null, -16.0); return false
	Coups.anticiper(b, 0.6 if vie.agents.has(b) else courage(b)); plus_tard(c[0], _porter.bind(b, c)); return true
func _porter(b: Dictionary, c: Array) -> void:
	if not is_instance_valid(b.get("n")) or b.get("terre", 0.0) > 0 or vie.dist(b.n.position) > Coups.G[c[0]][2] + 0.7: return
	var x: float = FORCE * c[2] * (1.0 + 0.06 * Progression.palier())
	if b.has("fant"): jv.sons.jouer("coup", b.n.position); jv.coop.envoyer(b.i, "poing", [b.id, x])   # il vit chez un ami
	else: encaisser(b, x, c[0], c[1])
func encaisser(q: Dictionary, x: float, g := 0, main := 0) -> void:
	q.erase("pose"); var p: Vector3 = q.n.position; var de = p - jv.j.position; de.y = 0; var k := Coups.recoit(q, g, main, de.normalized()); q.pv = q.get("pv", 100.0) - x * k; bruit(p, k, g)
	if vie.agents.has(q) or q.has("ronde"):
		vie.chercher(3); q.cd = maxf(q.get("cd", 1.0), 0.6); var K := {}; for z in ["pv", "choc", "ou", "sens", "recul", "secoue", "etourdi", "tombe"]: if q.has(z): K[z] = q[z]
		if q.has("ronde"): vie._renfort(q); q = vie.agents[-1]; q.merge(K, true)
		q.corps = 14.0; vie.prise = maxf(0.0, vie.prise - 0.45)   # tu te débats : sa prise lâche
		for z in vie.agents: if vie.dist(z.n.position) < 9.0: z.corps = maxf(z.get("corps", 0.0), 8.0)
		if not jv.V.vu.has("matraque"): jv.V.vu.matraque = 1; jv.hud.conseil("Ils sortent les matraques. Garde levée au dernier moment, tu les contres ; Espace pour esquiver. À terre, ils te menottent.", 10.0)
		if q.pv <= 0: vie.agents.erase(q); vie.tombes.append(q); q.f.hs = q.f.get("hs", 0) + 1; vie.chercher(4); jv.sons.jouer("aie", p)
		return
	Empire.stat("coups", 1)
	if q.pv <= 0:
		q.sonne = true; q.rage = 0.0; q.terre = 40.0; q.pv = 60.0; jv.sons.jouer("aie", p); jv.dire("Assommé", "or"); if not jv.V.vu.has("sonne"): jv.V.vu.sonne = 1; jv.hud.conseil("Il est sonné. Maintiens E près de lui pour fouiller ses poches.", 7.0)
	elif q.get("rage", 0.0) > 0:
		if q.pv < 34.0 and courage(q) < 0.85: q.rage = 0.0; q.fuit = 12.0; dire(q, "fini")
	else: reagir(q)
	# la rue regarde : les uns s'écartent, un ou deux s'en mêlent, quelqu'un appelle
	for z in vie.gens:
		if is_same(z, q) or z.terre > 0 or z.has("ronde") or z.get("rage", 0.0) > 0: continue
		var e: float = z.n.position.distance_to(p); if e > 13.0: continue
		if z.has("clan"): continue   # les siens décident eux-mêmes (Gangs)
		if e < 9.0 and courage(z) > 0.86 and not z.has("mele"): z.mele = true; enrager(z); dire(z, "renfort")
		elif z.fuit <= 0 and not z.has("vu_coup") and e > 3.0 and randf() < 0.45: z.vu_coup = true; z.erase("pose"); z.stop = randf_range(6.0, 11.0); z.filme = hash(z.id) % 3 > 0   # il s'arrête et regarde ; certains filment
		elif z.fuit <= 0 and not z.has("vu_coup"): z.vu_coup = true; z.erase("pose"); z.fuit = 6.0; if randf() < 0.22: z.appel = 4.0
	if vie.patrouille(p, 30.0) or vie.gens.any(func(z): return z.has("ronde") and z.n.position.distance_to(p) < 24.0): vie.chercher(1)

func bruit(p: Vector3, k: float, g: int) -> void:   # un coup dans la garde claque moins qu'un coup au visage
	jv.sons.jouer("coup", p, -9.0 if k < 1 else (0.0 if g == 0 else 3.0)); jv.hud.secousse = maxf(jv.hud.secousse, 0.06 if k < 1 else (0.14 if g == 0 else 0.26)); if k >= 1 and g > 0: jv.armes._bouffee(p + Vector3.UP * (1.1 if g == Coups.PIED else 1.55), 2, 0.16, 0.25)
func pas_coups(dt: float) -> void:   # les tiens, partout (la prison aussi)
	_nT = maxf(0, _nT - dt); for z in _file.duplicate(): z[0] -= dt; if z[0] <= 0: _file.erase(z); z[1].call()
## personne d'autre n'est en train de te frapper
func seul(q: Dictionary) -> bool:
	for z in vie.gens + vie.agents: if not is_same(z, q) and z.get("frappe", 0.0) > 0 and vie.dist(z.n.position) < 3.0: return false
	return true
## celui dont on montre la vie en haut de l'écran
func adversaire() -> Dictionary:
	var b := {}; var m := 6.0
	for q in vie.gens + vie.agents: if (q.get("rage", 0.0) > 0 or q.get("corps", 0.0) > 0) and q.get("terre", 0.0) <= 0: var e: float = vie.dist(q.n.position); if e < m: m = e; b = q
	return b
func pas(dt: float) -> void:
	pas_coups(dt)
	_cd = maxf(0, _cd - dt); _parleT = maxf(0, _parleT - dt)
	for q in vie.gens:
		if q.has("bulle"): q.bulle -= dt; if q.bulle <= 0: q.erase("bulle"); var l = q.n.get_node_or_null("bulle"); if l: l.visible = false
		if q.has("appel") and q.fuit <= 0 and q.terre <= 0: _appeler(q, dt)
	# rentrer dans quelqu'un en courant
	if libre() and jv.j.mv > 4.4:
		for q in vie.gens: if q.terre <= 0 and not q.has("ronde") and not q.has("bouscule") and vie.dist(q.n.position) < 0.7: q.bouscule = true; q.choc = 0.8; q.recul = jv.j.avant() * 1.8; if courage(q) > 0.80: enrager(q) 
	for q in vie.gens: if q.has("bouscule") and not q.has("dit"): q.dit = true; if q.get("rage", 0.0) <= 0: dire(q, "choc"); q.stop = 1.2
## il s'est mis à l'abri et téléphone : si on ne l'en empêche pas, la police vient
func _appeler(q: Dictionary, dt: float) -> void:
	var e := vie.dist(q.n.position); if vie.etoiles: q.erase("appel"); return
	q.stop = maxf(q.get("stop", 0.0), 0.3); q.tel_ = true; q.appel -= dt
	if e < 2.6: q.erase("appel"); q.erase("tel_"); fuir(q); return
	if q.appel <= 0: q.erase("appel"); q.erase("tel_"); if e < 95.0: vie.chercher(1); jv.dire("Quelqu’un a appelé la police", "bad")
## appelé par Vie pour chaque passant ; vrai : on s'est occupé de lui
func vivre(q: Dictionary, dt: float) -> bool:
	q.choc = maxf(0.0, q.get("choc", 0.0) - dt * 3.2); q.stop = maxf(0.0, q.get("stop", 0.0) - dt); var rage: float = q.get("rage", 0.0); if rage <= 0 and q.stop <= 0 and q.choc <= 0 and not q.has("pose"): return false
	if q.fuit > 0 and q.choc <= 0: return false
	var n: Perso = q.n; var p := n.position; var moi := vie.moi; var d := Vector3(moi.x - p.x, 0, moi.z - p.z); var e: float = d.length(); var an := ""; var mv := 0.0
	if rage <= 0 and q.choc > 0 and q.has("recul"): p = _glisse(p, q.recul * dt * q.choc)
	if rage > 0:
		q.rage = rage - dt; q.cd = q.get("cd", 1.0) - dt; q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 9)); an = "boxe"
		if jv.armes.sortie and jv.armes.vise() and e < 14.0 or vie.etoiles >= 3:
			if q.has("clan"): jv.gangs.perdu(q)
			q.rage = 0.0; fuir(q); return true
		if q.rage <= 0 or e > (30.0 if q.has("clan") else 17.0) or jv.piece or vie.auto and e > 6.0: q.rage = 0.0; q.fuit = 0.0; dire(q, "rale"); return true
		var r := Coups.penser(q, d, dt, seul(q)); p = _glisse(p, r.v); mv = r.mv; an = r.an
		if r.touche and vie.auto == null: Coups.toi(jv, q, randf_range(7.5, 11.5))
	elif q.has("pose") and q.stop <= 0 and q.choc <= 0: an = q.pose; q.yaw = q.pose_yaw
	else:
		q.yaw = lerp_angle(q.yaw, atan2(d.x, d.z), 1 - exp(-dt * 6)) if e < 5.0 or q.get("vu_coup", false) and e < 16.0 else q.yaw; an = "phone" if q.has("tel_") else ("filme" if q.get("filme", false) and q.stop > 0 else "")
	n.vivre(Coups.pose(q, {"x": p.x, "y": lerpf(n.position.y, Aerogare.y(q, p), 0.3), "z": p.z, "yaw": q.yaw, "an": an, "mv": mv}), dt, e > 45.0); return true
func _glisse(p: Vector3, v: Vector3) -> Vector3:   # avancer sans traverser les murs
	var c := p + Vector3.UP * 0.7; var l := v.length(); if l < 1e-4: return p
	return p + v if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + v / l * (l + 0.35), 1)).is_empty() else p
