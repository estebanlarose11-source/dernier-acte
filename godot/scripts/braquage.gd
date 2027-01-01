class_name Braquage extends RefCounted
## Toute la logique du braquage : actes, équipe, perceuses, otages, police, négociation, fins. Aucun affichage ici.
## S = l'état complet (nombres et textes seulement : il s'enregistre tel quel). Les événements partent par `evt`.
signal evt(nom: String, d: Variant)
const S_ := -5.0
const QUAI := {"x": 12.2, "y": S_, "z": -12.6}
const IN := {"hall": {"x": 0.0, "y": 0.0, "z": 38.0, "n": "l’entrée"}, "nordA": {"x": -8.0, "y": 0.0, "z": -27.0, "n": "la porte des archives"}, "nordB": {"x": 19.0, "y": 0.0, "z": -27.0, "n": "la porte des vestiaires"}, "etageA": {"x": -21.5, "y": 4.6, "z": -18.5, "n": "les fenêtres ouest"}, "etageB": {"x": 22.5, "y": 4.6, "z": -17.0, "n": "le toit, côté directeur"}, "quai": {"x": 12.0, "y": S_, "z": -41.0, "n": "le quai"}}
const PARTIS := ["parti", "mort"]
var S: Dictionary
var k := 1.0
var D: Dictionary
var alea := RandomNumberGenerator.new()
var espace: PhysicsDirectSpaceState3D
var pl: Dictionary      # le joueur dont on s’occupe : celui de cet écran, sauf pendant « avec » (S.pls : tous les joueurs)
var miroir := false     # chez un invité : tout est calculé par l’hôte
var marge := 0.0        # portée en plus pour un invité (le temps que son geste arrive)
var dest = null         # événement destiné à un seul joueur
signal net(n: String, d: Variant, p: Variant)
var coffres: Array
var places: Array = []
var calme := 0.0
var camp := false   # braquage lancé depuis la planque
var _rq := PhysicsRayQueryParameters3D.new()

func _init(opt: Dictionary, esp: PhysicsDirectSpaceState3D, garde := {}, mir := false) -> void:
	miroir = mir
	espace = esp; coffres = Carte.coffres; k = 2.0 if opt.get("court", false) else 1.0; D = Donnees.DIFF[opt.get("diff", "normal")]
	if opt.has("graine"): alea.seed = opt.graine
	else: alea.randomize()
	for q in 2:
		for i in 4:
			for j in 4: places.append(Vector2((3.2 if q else -7.4) + i * 1.35, 8.1 + j * 1.25))
	if garde.is_empty(): _nouveau(opt)
	else: S = garde; _reprise(opt)
	if not miroir: S.pls = [S.pl]; completer(S.pl, 0, Reglages.pseudo(), S.opt.get("tal", {}), Campagne.C.conso)
	pl = S.pl; camp = S.opt.get("camp", false)
	if camp and garde.is_empty(): _campagne()
	for g in S.portes: Carte.porte(g, S.portes[g])

func _nouveau(opt: Dictionary) -> void:
	S = {"v": 1, "opt": opt, "t": 0.0, "act": 1, "tA": 0.0, "portes": {"coffre": true, "tunnel": true, "quai": true}, "masque": false, "alarme": false, "siege": false, "tSiege": 1e9, "tEnd": 1e9, "tFinal": 1e9, "tc": 0.0, "fin": null, "tFin": 0.0,
		"conf": 30.0, "peur": 50.0, "press": 0.0, "susp": 0.0, "vu": 0.0, "badge": false, "ecm": 2, "pieces": 10, "bidons": 12, "eau": false, "rails": false, "occulte": false, "courant": 1.0, "curT": 0.0, "lignes": false, "phones": false, "videos": false, "poste": false,
		"drills": [], "cof": [], "ouverts": 0, "porte": 0.0, "sacs": [], "quai": [], "prio": "proche", "mode": "normal", "barr": {}, "faille": "", "tunnel": 0.0, "eauT": 0.0, "eauE": 0, "delais": 0, "prom": [], "promOk": 0, "promKo": 0, "helico": false, "negT": 0.0, "negB": 0.0, "sonne": 0.0, "sonneOn": 0.0, "nAppels": 0,
		"morts": {"otages": 0, "police": 0, "equipe": 0}, "blesses": 0, "vague": 0, "wa": -1, "vT": 1e9, "vOn": 0.0, "pol": [], "deh": [], "rip": 0.0, "pid": 1, "sniper": 0.0, "reb": 120.0, "libT": 0.0, "exit": "", "ch": [], "chT": 0.0, "rappel": false, "dlg": null, "q": [], "fait": {}, "encre": null, "desobOr": 0.0, "mens": 0.0, "brouT": 0.0, "soinT": 0.0, "aide": null, "mal": -1, "coin": null, "final": false, "abandon": false, "pot": false,
		"stat": {"tirs": 0, "liberes": 0, "sacsMoi": 0, "reanim": 0}, "crew": [], "ot": [],
		"pl": {"x": -3.5, "y": 0.0, "z": 16.0, "yaw": PI, "hp": 100.0, "arm": 100.0, "down": 0.0, "sac": 0.0, "regen": 0.0, "mv": 0.0, "crouch": false, "arme": false, "an": ""}}
	for c in coffres: S.cof.append({"s": 0, "p": 0.0, "reste": 0, "v": 1.0})
	var st := {"marteau": [-5, 12.2], "enclume": [-7.3, 11], "velours": [4.8, 14.5], "ferraille": [7.5, 11.4], "tenor": [3, 4], "pixel": [12, 13], "machiniste": [-3, 12.6], "balcon": [12, 17]}
	for c in Donnees.CREW:
		S.crew.append({"id": c.id, "n": c.n, "mod": c.mod, "arme": c.arme, "job": c.job, "x": float(st[c.id][0]), "y": 0.0, "z": float(st[c.id][1]), "yaw": R(0, 6), "hp": 100.0, "moral": float(c.moral), "fat": 0.0, "st": "ok", "nd": 0, "an": "idle", "w": 0.0, "cart": null, "tir": 0.0, "mv": 0.0, "port": 0, "hit": 0.0, "sw": 0.0, "but": null, "pt": 0, "wt": 0.0, "bleed": 0.0, "eng": 0, "bb": ""})
	var civ := [[-9, 7], [-3, 14.5], [2.6, 13], [6, 16], [9, 13], [-11, 15], [-6, 3], [0, 3], [5.5, 3], [11, 8], [-18, 8.8], [-17, 13], [-19, 16.6], [-7.4, 9], [7.7, 9.2], [2, 6], [-8.5, -7], [-4.5, -7], [4.5, -7], [8.5, -7], [-10, -15], [6, -16], [-20, -10, 4.6], [-10, -15, 4.6], [0, -10, 4.6], [18, -15.9, 4.6]]
	var vig := [[-1.8, 17.6], [2.5, 1.9], [11.8, 6], [20.3, 11.8], [-3, -2.6], [12, 3]]
	for i in 32:
		var v := i >= 26; var q: Array = vig[i - 26] if v else civ[i]; var y := float(q[2]) if q.size() > 2 else 0.0
		S.ot.append({"id": i, "t": "v" if v else "c", "mod": 13 + i % 2 if v else i % 13, "key": {25: "directeur", 9: "medecin", 3: "fille"}.get(i, ""), "x": float(q[0]), "y": y, "z": float(q[1]), "hx": float(q[0]), "hz": float(q[1]), "hy": y, "yaw": R(0, 6), "st": "libre", "w": R(2, 9 if v else 14), "hp": 100.0 if v else 60.0, "an": "idle", "cd": 0.0, "att": false, "go": null, "mv": 0.0, "but": null})
	for i in 2 + int(opt.get("nj", 1)): _ajoute_perceuse(-2.0 + i * 1.1)   # à plusieurs, une perceuse de plus par joueur

# ───── la banque préparée à la planque : le plan, les spécialistes engagés, et Pixel qui travaille à distance
func niv_(c: String) -> int: return int(S.opt.niv.get(c, 0))
func val_(c: String) -> float: return float(Campagne.AM[c].lv[niv_(c)][1])
func spe(m: String) -> float: var i: String = S.opt.equipe.get(m, "") if camp else ""; return Campagne.qualite(i) if i else 1.0
func _campagne() -> void:
	var o: Dictionary = S.opt; var px := crew("pixel"); px.st = "distance"; px.y = 0.0; S.loin = {"l": 0.0, "e": 0.0, "c": 0.0}
	pl.arm = maxf(60, val_("gilet")); S.vit = (1.2 if o.man == "force" else 1.0) * (1 + 0.15 * (val_("outils") - 1)) * (0.9 + 0.12 * spe("perceur")) * (1.15 if o.get("mat", false) else 1.0)
	for m in o.equipe:
		var i: String = o.equipe[m]; if i == "" or m == "guetteur": continue
		var g: Dictionary = Campagne.GENS[i]; var c := crew(i)
		if c.is_empty():   # un nouveau venu rejoint la Troupe
			c = crew("machiniste").duplicate(true); c.id = i; c.n = g.n; c.mod = "f" if "Female" in g.mod else "h"; c.mod2 = g.mod; c.arme = g.arme; c.job = {"perceur": "percer", "conducteur": "logistique", "tireur": "guet"}[m]; c.x += 1.6; c.z += 1.4; S.crew.append(c)
		c.moral = 90.0; c.hpm = 100.0 * clampf(Campagne.qualite(i), 0.9, 1.9); c.hp = c.hpm
	match o.arr:
		"client": S.fait.calme_ = 1.0
		"techniciens": S.fait.brouil = 1.0; S.ecm = 1; S.fait.ronde = 1.0
		"quai": _ajoute_perceuse(); S.rails = true; pl.x = QUAI.x - 2.0; pl.y = S_; pl.z = QUAI.z + 2.5; pl.yaw = 0.0
	if o.man == "discret": S.conf = 50.0
	match o.sor:
		"tunnel": S.tunnel = 0.5
		"fourgons": S.eau = true; S.rails = true
		"helico": S.helico = true
func _distance(dt: float) -> void:   # Pixel, depuis la planque : lignes, encre, et plus tard des coffres
	var q: Dictionary = S.loin; var n := niv_("decodeur"); var v := dt * k * (0.8 + 0.25 * n)
	if S.masque and not S.lignes:
		q.l += v
		if q.l > 25: S.lignes = true; dit("Pixel", "Lignes coupées, caméras à nous. Personne ne sait rien, pour l’instant.")
	if S.encre != null and S.cof[S.encre.i].s == 3:
		q.e += v
		if q.e > 40: var i: int = S.encre.i; q.e = 0.0; S.encre = null; ouvrir(i); dit("Pixel", "Encre neutralisée. Les billets sont propres. Enfin, presque.")
	if S.porte >= 1 and n >= 4 and S.act < 5:
		q.c += dt * k
		if q.c > (100 if n == 4 else 65):
			q.c = 0.0
			for t in ["r", "s", "o"]:
				var l := range(coffres.size()).filter(func(i): return coffres[i].k == t and S.cof[i].s == 0 and not perceuse_sur(i))
				if l.size(): ouvrir(l[alea.randi() % l.size()]); info("Pixel a ouvert un coffre à distance", "ok"); break
# ───── à plusieurs : les joueurs de la partie
func _reprise(_o: Dictionary) -> void: pass
static func completer(p: Dictionary, i: int, nom: String, tal: Dictionary, conso: Dictionary) -> Dictionary:
	p.id = "pl%d" % i if i else "pl"; p.i = i; p.n = nom; p.tal = tal; p.conso = conso
	p.merge({"sacP": 0.0, "sacC": 0.0, "sacO": {}, "relevT": 0.0, "pris": false, "k": "p38", "pit": 0.0, "vise": false, "work": false, "sac": 0.0}); return p
func arriver(i: int, nom: String, tal: Dictionary, conso: Dictionary) -> Dictionary:   # un ami entre dans la partie, à côté de l’hôte
	var h0: Dictionary = S.pl; var a: float = h0.yaw + (2.4 if i == 1 else -2.4); var x: float = h0.x; var z: float = h0.z
	for r: float in [1.3, 0.9, 0.5]: if mur(oeil(h0), Vector3(sin(a), 0, cos(a)), r + 0.35, 3).is_empty(): x += sin(a) * r; z += cos(a) * r; break
	var p := {"x": x, "y": h0.y, "z": z, "yaw": h0.yaw, "hp": 100.0, "arm": h0.arm, "down": 0.0, "regen": 0.0, "mv": 0.0, "crouch": false, "arme": bool(S.masque), "an": ""}
	S.pls.append(completer(p, i, nom, tal, conso)); return p
func partir_ami(p: Dictionary) -> void:   # il s’en va : ce qu’il portait reste dans la partie
	if p.sac > 0: avec(p, func(): lacher(0, 0))
	S.pls.erase(p); if joueurs().is_empty() and S.fin == null: _tous_pris("Il ne reste personne.")
func avec(p: Dictionary, f: Callable): var a := pl; pl = p; var r = f.call(); pl = a; return r
func joueur(id: String) -> Dictionary:
	for p in S.pls: if p.id == id: return p
	return {}
func est_joueur(t: Dictionary) -> bool: return t.has("conso")
func joueurs() -> Array: return S.pls.filter(func(p): return not p.pris)
func debout() -> Array: return S.pls.filter(func(p): return p.down <= 0)
func proche(o) -> Dictionary:   # le joueur debout le plus près
	if S.pls.size() == 1: return S.pl
	var b: Dictionary = S.pl; var bs := 1e9
	for p in S.pls: var e := ecart(p, o) + (500.0 if p.down > 0 else 0.0); if e < bs: bs = e; b = p
	return b
func a_terre(o):   # le joueur à relever le plus près, ou null
	var b = null; var bs := 1e9
	for p in S.pls: if p.down > 0 and not p.pris and ecart(p, o) < bs: bs = ecart(p, o); b = p
	return b
func _tous_pris(_why: String) -> void: finir("carnage" if S.press >= 100 and S.morts.otages + S.morts.police >= 2 else "echec", "Le Metteur en scène a été pris. Sans lui, la Troupe se rend." if S.pls.size() < 2 else "Toute l’équipe a été prise. Sans vous, la Troupe se rend.")
func capturer(p: Dictionary, why: String) -> void:
	if p.pris: return
	p.pris = true; p.down = 1.0; if joueurs().is_empty(): _tous_pris(why)
	else: info(p.n + " a été arrêté", "bad")
func _gilet() -> float: return maxf(60, val_("gilet")) if camp else 100.0
func _regen(dt: float) -> void:
	pl.arm = minf(_gilet(), pl.arm + 14 * dt)
	if pl.hp < 50: pl.hp = minf(50, pl.hp + 3 * dt)
func _joueurs(dt: float) -> bool:   # blessures et repos de chacun ; vrai si tout est fini
	for p in S.pls:
		if p.pris: continue
		pl = p
		if p.down > 0:
			p.down -= dt
			if p.relevT > 0: p.relevT -= dt; if p.relevT <= 0: p.down = 0.0; p.hp = 60.0; p.arm = _gilet() * 0.5; E("fait", "rea"); E("debout"); continue
			if p.down <= 0: capturer(p, "À terre, sans personne pour te relever.")
		else:
			p.regen -= dt; if p.regen <= 0: _regen(dt)
	pl = S.pl
	if S.pls.size() > 1 and ok().is_empty() and debout().is_empty(): for p in S.pls: if p.relevT <= 0: p.down = minf(p.down, 5.0)
	return S.fin != null
## un invité demande un geste : on vérifie qu’il est bien possible
func demander_geste(p: Dictionary, id: String) -> bool:
	return avec(p, func():
		marge = 1.2; var bon := _possible(id); marge = 0.0
		if bon: faire(id)
		return bon)
func _possible(id: String) -> bool: return actions().any(func(a): return a.id == id)
func loin_de(q: Dictionary, r: float) -> Array: return joueurs().filter(func(p): return not is_same(p, pl) and (ecart(p, q) > r or p.down > 0))
func _attendre(l: Array, ou: String) -> bool:   # on ne part pas sans prévenir ; un deuxième appui laisse les absents sur place
	if l.is_empty() or S.t - S.fait.get("quitte", -99.0) < 12: return false
	S.fait.quitte = S.t; info("%s n’est pas %s. Appuie encore pour partir sans attendre." % [" et ".join(l.map(func(p): return p.n)), ou], "warn"); return true

const PERDUES := ["echec", "carnage", "arrete", "rate"]   # arrete, rate : abandonné depuis le menu pause, masqué ou non
func resultat() -> Dictionary:   # ce que la planque reçoit au retour de la banque
	var f: Dictionary = S.fin; var bon: bool = not f.f in PERDUES; var m: float = f.m * 1e6 if bon else 0.0; var ob := {}; var pr := Campagne.cote("lingot")
	var or_: float = S.ch.filter(func(x): return x >= 1.9).size() * 2e6; var n := mini(int(minf(or_, m) / pr), maxi(0, int((Campagne.val("ecrins") - Campagne.pieces()) / 0.45)))
	if n > 0: ob.lingot = n; m -= n * pr
	var morts: int = S.morts.otages + S.morts.police + S.morts.equipe; var pris: Array = S.crew.filter(func(c): return c.st in ["capture", "mort", "down"]).map(func(c): return c.id); var seuil: float = Campagne.LIEUX.banque.seuils; var riche: bool = bon and f.m * 1e6 >= seuil
	var part := Campagne.part()
	return {"lieu": "banque", "ok": bon, "arrete": not bon and f.f != "rate", "why": f.why, "cash": m, "objets": ob, "part": part, "etoiles": (int(riche) + int(morts == 0) + int(pris.is_empty())) if bon else 0, "defis": [[riche, "Sortir avec plus de " + Campagne.gros(seuil)], [bon and morts == 0, "Aucun mort, d’aucun côté"], [bon and pris.is_empty(), "Toute la Troupe rentre"]],
		"pris": pris.filter(func(i): return Campagne.GENS.has(i) and S.opt.equipe.values().has(i)), "bruit": morts > 0, "propre": f.f == "jackpot", "notes": ["%s : %s" % [Donnees.FINS[f.f].n, f.why] if Donnees.FINS.has(f.f) else f.why], "t": S.t}

# ───── ce que les petits lieux redéfinissent (casse.gd, repaire.gd)
func masquable() -> bool: return S.act == 1 and not S.masque
func reperes() -> Array: return []

# ───── petits outils
func R(a: float, b: float) -> float: return a + alea.randf() * (b - a)
func h() -> float: return alea.randf()
const PERSO := ["aie", "debout", "prend", "fait"]
func E(n: String, d: Variant = null) -> void:
	var p = dest if dest != null else (pl if n in PERSO else null)
	if p == null or is_same(p, S.pl): evt.emit(n, d)
	if not miroir and S.has("pls") and S.pls.size() > 1: net.emit(n, d, p)
func dit(qui: String, txt: String, t := 5.0) -> void: E("dit", {"who": qui, "txt": txt, "t": t})
func info(txt: String, cl := "") -> void:   # un refus ne regarde que celui qui a essayé
	var a = dest; if cl == "warn" and dest == null: dest = pl
	E("info", {"txt": txt, "cl": cl}); dest = a
func j(cle: String, v: float) -> void:
	S[cle] = clampf(S[cle] + v, 0, 100)
	if absf(v) >= 2: E("jauge", {"k": cle, "v": v})
func press(v: float) -> void: j("press", v * D.press if v > 0 else v)
func ecart(a, b) -> float: return Vector2(a.x - b.x, a.z - b.z).length() + absf(a.y - b.y) * 2.0
func oeil(a) -> Vector3: return Vector3(a.x, a.y + (1.0 if a.an == "crouch" or a.get("crouch", false) else 1.5), a.z)
func voit(a: Vector3, b: Vector3) -> bool:
	_rq.from = a; _rq.to = b; _rq.collision_mask = 1
	return espace.intersect_ray(_rq).is_empty()
## fumigènes : un nuage de 12 s ; personne ne voit au travers
func fumiger(lacet: float) -> bool:
	if S.fin != null or pl.conso.get("fumigene", 0) <= 0: return false
	pl.conso.fumigene -= 1; var d := Vector3(sin(lacet), 0, cos(lacet)); var m := mur(oeil(pl), d, 6.0); var l: float = 6.0 if m.is_empty() else maxf(0.5, oeil(pl).distance_to(m.position) - 0.5)
	if not S.has("fum"): S.fum = []
	S.fum.append({"x": pl.x + d.x * l, "y": pl.y, "z": pl.z + d.z * l, "t": 12.0}); E("fumigene", S.fum[-1]); return true
func fumer(dt: float) -> void:
	if not S.has("fum"): return
	for f in S.fum: f.t -= dt
	S.fum = S.fum.filter(func(f): return f.t > 0)
func enfume(a: Vector3, b: Vector3) -> bool:
	for f in S.get("fum", []): if f.t < 11.4 and Geometry3D.get_closest_point_to_segment(Vector3(f.x, f.y + 1.3, f.z), a, b).distance_to(Vector3(f.x, f.y + 1.3, f.z)) < 2.4: return true
	return false
func mur(o: Vector3, d: Vector3, m: float, masque := 1) -> Dictionary:
	_rq.from = o; _rq.to = o + d * m; _rq.collision_mask = masque
	return espace.intersect_ray(_rq)
func crew(id: String) -> Dictionary:
	for c in S.crew: if c.id == id: return c
	return {}
func ok() -> Array: return S.crew.filter(func(c): return c.st == "ok")
func au_poste(p: String) -> int:
	var n := 0
	for c in S.crew: if (c.st == "ok" or c.st == "distance") and c.job == p: n += 1
	return n
func eff(c) -> float: return (1.0 if c.job in Donnees.SPEC.get(c.id, [c.job]) else 0.6) * (0.75 if c.fat > 60 else 1.0) * (0.7 if c.moral < 30 else 1.0)
func moral(v: float, id := "") -> void:
	for c in S.crew: if c.st == "ok" and (id == "" or c.id == id): c.moral = clampf(c.moral + v, 0, 100)
func tenus() -> int: return S.ot.filter(func(o): return o.st in ["sol", "marche", "malade"]).size()
func fois(n: String) -> bool:
	if S.fait.has(n): return false
	S.fait[n] = maxf(1.0, S.t); return true
func somme(a: Array) -> float:
	var s := 0.0
	for x in a: s += x
	return roundf(s * 10.0) / 10.0

func demander(id: String, x := {}) -> void:
	if S.dlg != null: S.q.append([id, x]); return
	var d: Dictionary = Donnees.DLG[id]
	S.dlg = {"id": id, "who": x.get("who", d.who), "txt": x.get("txt", d.txt), "o": x.get("o", d.o), "left": float(d.t), "max": float(d.t), "def": d.def}
	E("dlg", S.dlg)

# ───── déplacements
func marcher(a: Dictionary, x: float, y: float, z: float, v: float, dt: float, stop := 0.35) -> bool:
	var cle := "%.1f|%.1f|%d" % [x, z, 2 if y > 2 else (0 if y < -2 else 1)]
	if a.get("dk", "") != cle:
		a.dk = cle; a.pa = Carte.chemin(Vector3(a.x, a.y, a.z), Vector3(x, y, z)); a.pi = 1
		if a.pa.is_empty(): return true
	var pa: PackedVector2Array = a.get("pa", PackedVector2Array())
	if pa.is_empty(): return true
	var reste := v * dt
	while reste > 0:
		if a.pi >= pa.size(): a.pa = PackedVector2Array(); a.dk = ""; return true
		var n := pa[a.pi]; var d := Vector2(n.x - a.x, n.y - a.z); var l := d.length()
		if l < 0.02: a.pi += 1; continue
		if a.pi == pa.size() - 1 and l < stop: a.pa = PackedVector2Array(); a.dk = ""; return true
		var m := minf(l, reste); a.x += d.x / l * m; a.z += d.y / l * m; reste -= m; a.yaw = atan2(d.x, d.y)
		if m >= l - 1e-6: a.pi += 1
	var gy := Carte.sol(a.x, a.z, a.y, 0.8)
	if gy > -90: a.y += clampf(gy - a.y, -8 * dt, 8 * dt)
	a.mv = v; return false
func aller(a: Dictionary, x: float, y: float, z: float, v: float, dt: float, stop := 0.5) -> bool:
	if Vector2(a.x - x, a.z - z).length() < stop and absf(a.y - y) < 1.4: return true
	var r := marcher(a, x, y, z, v, dt, stop * 0.8); a.an = "run" if v > 2.6 else "walk"; return r
func vers(a: Dictionary, b: Dictionary, v: float, dt: float, stop := 0.5) -> bool: return aller(a, b.x, b.y, b.z, v, dt, stop)
func face(a: Dictionary, b) -> void: a.yaw = atan2(b.x - a.x, b.z - a.z)

# ───── coffres et perceuses (c : -1 aucune, -2 porte blindée, -3 mur du tunnel, sinon n° de coffre)
func _ajoute_perceuse(x := 1.3) -> void: S.drills.append({"id": S.drills.size(), "st": "stock", "x": x, "y": S_, "z": 1.2, "r": 0.0, "c": -1, "h": 0.0, "chk": 0.0, "by": "", "port": "", "tun": "", "but": -1, "mode": S.mode if S.drills.size() else "normal"})
func perceuse_sur(i: int) -> bool:
	for d in S.drills: if d.c == i: return true
	return false
func perceuse_libre() -> Dictionary:
	var b := {}; var bs := 1e9
	for d in S.drills:
		if d.st in ["stock", "fini"] and d.by == "":
			var e := ecart(d, pl)
			if e < bs: bs = e; b = d
	return b
func suivant(de) -> int:
	var b := -1; var bs := 1e9
	for i in coffres.size():
		if S.cof[i].s or perceuse_sur(i): continue
		var c = coffres[i]; var s := Vector2(c.fx - de.x, c.fz - de.z).length()
		if S.prio == "or": s += -500.0 if c.k == "o" else 0.0
		elif c.k == "o": s += 60
		if S.prio == "std" and c.k != "s": s += 200
		if s < bs: bs = s; b = i
	return b
func poser(d: Dictionary, i: int) -> void:
	d.by = ""; d.port = ""; d.tun = ""; d.c = i
	if i == -2: d.x = -3.05; d.z = 5.0; d.r = -PI / 2
	elif i == -3: d.x = 8.0; d.z = 9.3; d.r = 0.0
	else:
		var c = coffres[i]; d.x = c.x + sin(c.r) * 1.02; d.z = c.z + cos(c.r) * 1.02; d.r = c.r + PI; S.cof[i].s = 1
	d.y = S_; d.st = "run"; d.h = minf(d.h, 40); d.chk = 30.0; E("pose", d)
func duree(d) -> float: return (180.0 if S.badge else 240.0) if d.c == -2 else (180.0 if d.c == -3 else float(Donnees.KIND[coffres[d.c].k].t))
func avance(d) -> float: return S.porte if d.c == -2 else (S.tunnel if d.c == -3 else (S.cof[d.c].p if d.c >= 0 else 0.0))
func ouvrir(i: int) -> void:
	var c = S.cof[i]; c.s = 2; c.reste = int(Donnees.KIND[coffres[i].k].sacs); S.ouverts += 1; E("coffre", i)
func ouvrir_porte(n: String) -> void: S.portes[n] = false; Carte.porte(n, false)
func _perceuses(dt: float) -> void:
	var loge := au_poste("logistique") > 0; var run := 0
	for d in S.drills:
		var m = Donnees.MODES[d.mode]
		if d.st == "run":
			run += 1
			if S.courant < 1 and run > 2 and d.c != -2: d.st = "coupure"; continue
			var p: float = avance(d) + dt * k * m.v * float(S.get("vit", 1.0)) / duree(d); d.h += m.h * dt * k * (0.7 if S.eau else 1.0)
			if m.p and S.siege: S.press = clampf(S.press + m.p * dt * k / 60 * D.press, 0, 100)
			if d.c == -2: S.porte = p
			elif d.c == -3: S.tunnel = p
			else: S.cof[d.c].p = p
			if p >= 1:
				d.st = "fini"
				if d.c == -2: S.porte = 1.0; ouvrir_porte("coffre"); E("porte"); dit("Marteau", "La porte est ouverte. Mesdames, messieurs… cent quatre millions.", 6)
				elif d.c == -3: S.tunnel = 1.0; ouvrir_porte("tunnel"); E("tunnel"); dit("Enclume", "Le mur est tombé. Le tunnel est à nous.")
				else: ouvrir(d.c)
				d.c = -1; continue
			if d.h >= 100: d.st = "casse"; d.h = 100.0; E("panne", d); dit("Marteau" if S.crew[0].st == "ok" else "Pixel", "Foret cassé ! Il faut une pièce."); continue
			if d.h >= 90 and d.mode != "force": d.st = "chaud"; continue
			d.chk -= dt * k
			if d.chk <= 0:
				d.chk = 30.0
				if h() < (0.05 if d.h < 60 else 0.2) * (0.7 if loge else 1.0) * (1.0 if au_poste("percer") else 2.0) * (clampf(1.35 - spe("perceur") * 0.4, 0.5, 1.1) if camp else 1.0): d.st = "panne"; E("panne", d)
		else:
			d.h = maxf(0, d.h - 2 * dt * k)
			if d.st == "chaud" and d.h < 45: d.st = "run"
			if d.st == "coupure" and (S.courant >= 1 or run < 2): d.st = "run"
func t_reparer(d) -> float: return (20.0 if S.pieces > 0 else 45.0) / k * (1.5 if d.st == "casse" else 1.0)
func reparer(d) -> void:
	if S.pieces > 0: S.pieces -= 1
	d.st = "run"; d.h = minf(d.h, 50); d.chk = 30.0; d.by = ""; E("repare", d)
func refroidir(d) -> void:
	S.bidons -= 1; d.h = maxf(0, d.h - 50)
	if d.st == "chaud": d.st = "run"
	E("eau", d)
func travail(c, dur: float, dt: float, an := "work") -> bool:
	c.an = an; c.w += dt * eff(c) * k
	if c.w >= dur * k: c.w = 0.0; return true
	return false

# ───── les postes
func _job(c, dt: float) -> void:
	match c.job:
		"percer": _percer(c, dt)
		"logistique": _transporter(c, dt)
		"otages": _garder(c, dt)
		"guet": _guet(c, dt)
		"barricader": _barricader(c, dt)
		"tunnel": _tunnel(c, dt)
		"negocier":
			if not S.masque: _ronde(c, dt, [[3, 4], [-3, 4]])
			elif aller(c, 10.8, 0, 1.4, 2.4, dt): c.an = "phone" if S.siege else "idle"
		"hack": _hack(c, dt)
		"repos":
			if aller(c, 1, S_, 7.4, 1.6, dt, 1.4): c.an = "crouch"
func _percer(c, dt: float) -> void:
	if S.act < 3:
		if aller(c, -1.0 if c.id == "marteau" else 1.0, S_, 3, 3.4 if S.masque else 1.4, dt): c.an = "idle"
		return
	var d = null
	for q in S.drills: if q.by == c.id: d = q; break
	if d == null:
		var bs := 0.0
		for q in S.drills:
			if q.by != "": continue
			var u := 0.0
			if q.st in ["panne", "casse"]: u = 300
			elif q.st in ["fini", "stock"]: u = (0.0 if perceuse_sur(-2) else 200.0) if S.porte < 1 else (250.0 if suivant(q) >= 0 else 0.0)
			elif (q.st == "chaud" or (q.st == "run" and q.h > 72 and (1 - avance(q)) * duree(q) * Donnees.MODES[q.mode].h > 100 - q.h)) and S.bidons > 0: u = 150
			if u > 0 and u - ecart(c, q) > bs: bs = u - ecart(c, q); d = q
		if d != null: d.by = c.id; c.w = 0.0
	if d == null:
		var l: Array = S.drills.filter(func(q): return q.st == "run"); l.sort_custom(func(a, b): return ecart(a, c) < ecart(b, c))
		var pr = l[mini(1 if c.id == "enclume" else 0, l.size() - 1)] if l.size() else null
		if pr != null and ecart(pr, c) > 3.4: aller(c, pr.x + 1.2 * sin(pr.r + 2.3), S_, pr.z + 1.2 * cos(pr.r + 2.3), 1.8, dt, 1.4)
		else:
			c.an = "idle"
			if pr != null: face(c, pr)
		return
	if d.st in ["stock", "fini"]:
		if S.porte < 1 and perceuse_sur(-2): d.by = ""; d.port = ""; return
		if d.port == "":
			if vers(c, d, 3.2, dt, 1.4) and travail(c, 3.0 / k, dt): d.port = c.id
			return
		var i: int = -2 if S.porte < 1 else d.but
		if i >= 0 and (S.cof[i].s or perceuse_sur(i)): i = -1
		if i == -1: i = suivant(d); d.but = i
		if i == -1: d.by = ""; d.port = ""; return
		var a := aller(c, -2.4, S_, 5, 1.9, dt, 0.7) if i == -2 else aller(c, coffres[i].fx, S_, coffres[i].fz, 1.9, dt, 0.7)
		_porter(c, d)
		if a and travail(c, 6.0 / k, dt): d.but = -1; poser(d, i)
	elif d.st in ["panne", "casse"]:
		if vers(c, d, 3.4, dt, 1.4):
			face(c, d)
			if travail(c, t_reparer(d), dt): reparer(d)
	elif S.bidons > 0 and d.h > 50:
		if vers(c, d, 3.2, dt, 1.4):
			face(c, d)
			if travail(c, 3.0 / k, dt): refroidir(d); d.by = ""
	else: d.by = ""
func _porter(c, d) -> void: d.x = c.x + sin(c.yaw) * 0.7; d.z = c.z + cos(c.yaw) * 0.7; d.y = c.y; d.r = c.yaw; c.port = 1
func valeur(i: int) -> float: return float(Donnees.KIND[coffres[i].k].v) * S.cof[i].v
func _transporter(c, dt: float) -> void:
	if S.act < 3:
		if aller(c, 5, S_, -6, 3.2 if S.masque else 1.4, dt): c.an = "idle"
		return
	if c.cart == null: c.cart = {"s": [], "m": "va", "but": null}
	var K = c.cart; var sp := 1.5 if S.rails else 1.0
	if K.m == "livre" or K.s.size() >= 6:
		K.m = "livre"
		if vers(c, QUAI, 1.35 * sp, dt, 1):
			c.an = "work"; c.w += dt * k * eff(c)
			if c.w > 1.5:
				c.w = 0.0
				if K.s.size(): var v = K.s.pop_back(); S.quai.append(v); E("sac", v)
				if K.s.is_empty(): K.m = "va"; K.but = null
		else: c.an = "push"
		return
	if K.but != null:
		var b = K.but
		if (b.c >= 0 and S.cof[b.c].reste <= 0) or (b.c < 0 and not S.sacs.any(func(s): return s.id == b.s)): K.but = null
	if K.but == null:
		var bs := 1e9; var b = null; var pris := {}
		for q in S.crew: if q.id != c.id and q.cart != null and q.cart.but != null and q.cart.but.c >= 0: pris[q.cart.but.c] = 1
		for s in S.sacs:
			var e := ecart(s, c)
			if s.y < -3 and e < bs: bs = e; b = {"c": -1, "s": s.id, "x": s.x, "z": s.z}
		for i in S.cof.size():
			var q = S.cof[i]
			if q.s == 2 and q.reste > 0 and not pris.has(i):
				var o = coffres[i]; var e: float = Vector2(o.fx - c.x, o.fz - c.z).length() - q.reste * 2.0
				if e < bs: bs = e; b = {"c": i, "s": -1, "x": o.fx, "z": o.fz}
		K.but = b
		if b == null:
			if K.s.size(): K.m = "livre"
			else:
				aller(c, -5.5, S_, 1.0 if S.porte >= 1 else 3.0, 1.9 * sp, dt)
				if S.porte < 1: c.an = "idle"
			return
	var t = K.but
	if aller(c, t.x, S_, t.z, 1.9 * sp, dt, 0.9):
		c.an = "work"; c.w += dt * k * eff(c)
		if c.w > 3:
			c.w = 0.0
			if t.c >= 0:
				if S.cof[t.c].reste > 0: S.cof[t.c].reste -= 1; K.s.append(valeur(t.c)); E("vide", t.c)
			else:
				for i in S.sacs.size(): if S.sacs[i].id == t.s: K.s.append(S.sacs[i].v); S.sacs.remove_at(i); break
				K.but = null
	else: c.an = "push"
func _garder(c, dt: float) -> void:
	if not S.masque: _ronde(c, dt, [[-4, 5], [4, 5], [10, 11], [-10, 11]]); return
	var mal := func(o): return (o.t == "v" and not o.att and not o.st in PARTIS) or o.st in ["panique", "fuite", "arme"]
	var t = S.ot[c.but] if c.but != null else null
	if t != null and not mal.call(t): t = null
	if t == null:
		var bs := 1e9
		for o in S.ot:
			if mal.call(o) and not S.crew.any(func(q): return q.id != c.id and q.but == o.id):
				var e: float = ecart(o, c) - (8.0 if o.t == "v" else 0.0)
				if e < bs: bs = e; t = o
		c.but = t.id if t != null else null; c.w = 0.0
	if t != null:
		if vers(c, t, 3.9, dt, 1.5 if t.t == "v" else 4.0):
			face(c, t); c.an = "aim"
			if t.t == "v":
				t.st = "sol"
				if travail(c, 4.0 / k, dt, "aim"): attacher(t)
			else: ordonner(t)
		return
	if c.id == "velours": S.conf = clampf(S.conf + 0.7 * dt * k / 60, 0, 100)
	if c.id == "ferraille": S.peur = clampf(S.peur + dt * k / 60, 0, 100)
	_ronde(c, dt, [[-9.2, 7.4], [-1.8, 7], [-2, 13.5], [-9, 13.4]] if c.id == "velours" else [[2, 13.6], [8.8, 13.4], [8.8, 7.2], [2, 6.9]])
	if c.mv == 0: c.an = "aim"
func _ronde(c, dt: float, pts: Array) -> void:
	if c.wt > 0: c.wt -= dt; c.an = "idle"; return
	var p = pts[int(c.pt) % pts.size()]
	if aller(c, p[0], 0, p[1], 1.3, dt): c.pt += 1; c.wt = R(3, 8)
func _guet(c, dt: float) -> void:
	if not S.masque: _ronde(c, dt, [[12, 17], [-12, 17]]); return
	var p := [[-8, 4.6, -2.4], [8, 4.6, -2.4], [0, 4.6, -2.4]] if S.siege else [[-12.3, 0, 17.5], [12.3, 0, 17.5]]
	var q = p[int(c.pt) % p.size()]
	if aller(c, q[0], q[1], q[2], 2.8, dt):
		c.an = "aim"; c.yaw = 0.0; c.wt += dt
		if c.wt > 25: c.wt = 0.0; c.pt += 1
func _barricader(c, dt: float) -> void:
	var t := ""
	for b in Donnees.BARR: if S.barr.get(b, 0.0) <= 0 and not S.crew.any(func(q): return q.id != c.id and q.bb == b): t = b; break
	c.bb = t
	if t == "" or not S.masque:
		if aller(c, 10, 0, 2, 2, dt): c.an = "idle"
		return
	var b = Donnees.BARR[t]
	if aller(c, b[0], b[1], b[2] + (-0.9 if b[2] > 0 else 0.9), 3.2, dt) and travail(c, 20.0 / k, dt): S.barr[t] = 100.0; E("barr", t); info("Accès barricadé : " + IN[t].n, "ok")
func _tunnel(c, dt: float) -> void:
	if S.tunnel >= 1 or S.act < 3: c.job = "percer"; return
	var d = null
	for q in S.drills: if q.c == -3: d = q
	if d != null:
		if d.st in ["panne", "casse"]:
			if vers(c, d, 3.4, dt, 1.4) and travail(c, t_reparer(d), dt): reparer(d)
		elif aller(c, 9, S_, 7.6, 2, dt): c.an = "idle"
		return
	var bs := 1e9
	for q in S.drills:
		if q.tun == c.id: d = q; break
		if q.st in ["stock", "fini"] and q.by == "" and ecart(q, c) < bs: bs = ecart(q, c); d = q
	if d == null:
		if aller(c, 7, S_, 6, 2, dt): c.an = "idle"
		return
	d.tun = c.id; d.by = c.id
	if d.port == "":
		if vers(c, d, 3.2, dt, 1.4): d.port = c.id
		return
	var a := aller(c, 8, S_, 8.2, 1.9, dt, 0.7); _porter(c, d)
	if a and travail(c, 6.0 / k, dt): poser(d, -3)
func _hack(c, dt: float) -> void:
	if not S.masque and not S.poste: _ronde(c, dt, [[12, 13], [12, 9]]); return
	if S.encre != null and S.cof[S.encre.i].s == 3:
		var o = coffres[S.encre.i]
		if aller(c, o.fx, S_, o.fz, 3.6, dt) and travail(c, 40.0 / k, dt): var i: int = S.encre.i; S.encre = null; ouvrir(i); dit("Pixel", "Encre neutralisée. Les billets sont propres. Enfin, presque.")
		return
	if aller(c, 20.6, 0, 11, 2.8, dt):
		c.an = "table"; c.yaw = PI / 2
		if not S.lignes and S.masque and travail(c, 25.0 / k, dt, "table"): S.lignes = true; dit("Pixel", "Lignes coupées, caméras à nous. Personne ne sait rien, pour l’instant.")
func attacher(o) -> void: o.att = true; o.st = "marche"; E("attache", o)
func ordonner(o) -> void:
	if o.st in ["sol", "marche", "parti", "mort", "malade"]: return
	if o.t == "v" and not o.att: o.st = "sol"; o.w = 12.0
	else: o.st = "marche"

# ───── otages et vigiles
func _otage(o, dt: float) -> void:
	o.mv = 0.0
	match o.st:
		"parti", "mort": return
		"libre":
			o.w -= dt
			if o.w <= 0 and o.go == null:
				var r := 9.0 if o.t == "v" else 4.0; var g := {"x": o.hx + R(-r, r), "y": o.y, "z": o.hz + R(-r, r)}; o.w = R(4, 16)
				if Carte.zone(Vector3(g.x, g.y, g.z)).n == Carte.zone(Vector3(o.hx, o.hy, o.hz)).n: o.go = g
			if o.go != null:
				if vers(o, o.go, 1.15, dt): o.go = null; o.an = "idle"
			else: o.an = "idle"
		"panique":
			o.w -= dt; o.an = "panic"
			if o.w <= 0:
				if o.t == "v": o.st = "arme"; o.cd = 2.0
				else: o.st = "fuite" if h() < (0.5 if o.y > 2 else 0.25) else "sol2"
		"sol2": o.an = "kneel"
		"fuite":
			if S.barr.get("hall", 0.0) > 0 and o.z > 16 and absf(o.x) < 4: o.st = "sol2"; return
			if aller(o, 0, 0, 30, 3.6, dt, 1):
				o.st = "parti"; press(2 if S.siege else 4); info("Un otage s’est enfui !", "bad")
				if not S.siege and not S.lignes: alarme()
			o.an = "run"
		"marche":
			var s: Vector2 = places[o.id % 32]
			if aller(o, s.x, 0, s.y, 2.1, dt, 0.3): o.st = "sol"; o.yaw = R(-0.4, 0.4)
		"malade": o.an = "lie"
		"arme":
			o.an = "aim"; o.tt = o.get("tt", 0.0) - dt
			if o.tt <= 0:
				o.tt = 0.3; o.tg = null; var bs := 22.0
				for t in cibles():
					if ecart(t, o) < bs and voit(oeil(o), oeil(t)): bs = ecart(t, o); o.tg = t.get("id", "pl")
			var t = _cible(o.get("tg"))
			if t == null:
				o.w -= dt
				if o.w < -14 and fois("al%d" % o.id): alarme(); press(5); info("Un vigile a donné l’alerte", "bad")
				return
			face(o, t); o.cd -= dt
			if o.cd <= 0:
				o.cd = R(1.1, 2.2); E("tir", {"a": o, "b": t, "q": "xd"})
				if h() < 0.3 * D.aim: blesser(t, 9 * D.dmg, o)
		"sol":
			o.an = "kneel"
			if o.t == "v" and not o.att:
				o.w -= dt
				if o.w < 0: o.st = "arme"; o.w = 0.0; o.cd = 1.5
func cibles() -> Array:
	var r := ok()
	r.append_array(debout()); return r
func _cible(id):
	if id == null: return null
	if id is String and id.begins_with("pl"): var p := joueur(id); if p: return p if p.down <= 0 else null
	var c := crew(str(id)); return c if c and c.st == "ok" else null
func blesser(t: Dictionary, d: float, par) -> void:
	if est_joueur(t):
		if t.down > 0 or Triche.protege(t): return
		t.regen = 6.0; var a: float = minf(t.arm, d * 0.75); t.arm -= a; t.hp -= d - a; dest = t; E("aie", {"d": d, "by": par}); dest = null
		if t.hp <= 0:
			t.hp = 0.0; t.down = 30.0
			if t.sac > 0: avec(t, func(): lacher(0, 0))
			E("ko", t.id); dit("Radio", "Le Metteur en scène est à terre ! Que quelqu’un aille le chercher !" if S.pls.size() < 2 else t.n + " est à terre ! Que quelqu’un aille le relever !")
		return
	if t.st != "ok": return
	t.hp -= d * 0.5; t.hit = 0.4
	if t.hp <= 0:
		t.st = "down"; t.nd += 1; t.bleed = 60.0; t.an = "lie"; _liberer_perceuses(t.id); _vider_chariot(t); E("down", t); dit(t.n, "Je suis touché ! Je tiens, mais pas longtemps !"); moral(-5)
func _liberer_perceuses(id: String) -> void:
	for q in S.drills:
		if q.by == id:
			if q.port != "" and not q.st in ["run", "chaud", "panne", "casse", "coupure"]: q.st = "fini"
			q.by = ""; q.port = ""; q.tun = ""
func _vider_chariot(t) -> void:
	if t.cart == null: return
	for v in t.cart.s: S.sacs.append({"id": _id(), "v": v, "x": t.x + R(-0.8, 0.8), "y": t.y, "z": t.z + R(-0.8, 0.8)})
	t.cart = null
func _id() -> int: S.pid += 1; return S.pid
func toucher_policier(q, d: float, tete: bool, moi: bool) -> void:
	if q.st == "hors": return
	q.hp -= d * (0.55 if q.t == "lourd" and not tete else 1.0); q.hit = 0.3
	if q.hp > 0: return
	q.st = "hors"; q.w = 6.0; q.an = "lie"; E("policier", q)
	if tete and moi: S.morts.police += 1; press(25); j("peur", 15); moral(-10); moral(-8, "velours"); S.negB = S.t + 240 / k; info("Un policier est mort. La négociation est coupée.", "bad")
	else: S.blesses += 1; press(0.5)
func tuer_otage(o, moi: bool) -> void:
	if o.st == "mort": return
	o.st = "mort"; o.an = "lie"; S.morts.otages += 1; j("conf", -40); j("peur", 40); press(30); moral(-20); info("Un otage est mort. La fin parfaite n’est plus possible.", "bad")
	if moi: dit("Velours", "Qu’est-ce que tu as fait ? On avait dit : personne !", 6)
func alarme() -> void:
	if S.alarme: return
	S.alarme = true
	if not S.siege: S.tSiege = minf(S.tSiege, S.t + (360 + _retard()) / k)
	E("alarme")

# ───── police
func _vague() -> void:
	S.vague += 1; S.vOn = 90 / k; var cal: bool = S.press < 40; var n: int = 4 + mini(3, S.vague) if cal else [6, 10, 14][mini(2, S.vague - 1)]; n = roundi(n * (1 + 0.3 * (joueurs().size() - 1)))
	var ac: Array = [["hall"], ["hall", "nordA", "nordB"], ["hall", "nordA", "nordB", "etageA", "etageB", "quai"]][mini(2, S.vague - 1)].duplicate()
	if S.faille != "": ac.push_front(S.faille); S.barr[S.faille] = 0.0; S.faille = ""
	for i in n:
		var a: String = ac[i % ac.size()]; var e = IN[a]; var lourd: bool = S.vague >= 2 and i % 4 == 1
		S.pol.append({"id": _id(), "t": "lourd" if lourd else "agent", "ac": a, "x": e.x + R(-2, 2), "y": e.y, "z": e.z + R(-1.5, 1.5), "yaw": 0.0, "hp": 130.0 if lourd else 90.0, "st": "attend", "w": int(i / ac.size()) * 3.5 + R(0, 1.5), "cd": R(1, 2), "but": "otages" if i % 2 else "coffre", "an": "idle", "mv": 0.0, "hit": 0.0, "tt": 0.0, "tg": null, "adv": 0.0, "nb": 0, "lib": 0.0, "passe": false})
	E("assaut", S.vague); dit("Commissaire Varga", Donnees.RECO[S.vague % Donnees.RECO.size()] if cal and S.vague > 1 else ["", "Première équipe, vous entrez. Doucement.", "Boucliers devant. On reprend le hall.", "Toutes les équipes. Toit, étage, quai. Maintenant."][mini(3, S.vague)])
func _policier(q, dt: float) -> void:
	q.mv = 0.0; q.hit = maxf(0, q.hit - dt)
	if q.st == "hors": q.w -= dt; return
	if q.st == "attend":
		q.w -= dt
		if q.w <= 0: q.st = "va"
		return
	if S.barr.get(q.ac, 0.0) > 0 and not q.passe:
		var b = Donnees.BARR[q.ac]; var e = IN[q.ac]; var sg := signf(e.z - b[2]) if e.z != b[2] else 1.0
		if q.ac.begins_with("etage") or aller(q, b[0] + (int(q.id) % 5 - 2) * 0.6, e.y, b[2] + sg * 1.6, 3.1, dt, 1.2):
			q.an = "work"; var n := maxi(1, S.pol.filter(func(p): return p.ac == q.ac and p.st == "va").size()); S.barr[q.ac] -= dt * k * 2.2 / n
			if S.barr[q.ac] <= 0: S.barr[q.ac] = 0.0; E("barrKo", q.ac); info("Barricade détruite : " + IN[q.ac].n, "bad")
		return
	q.passe = true
	if q.ac == "quai" and S.portes.quai:
		if aller(q, 12, S_, -24, 3, dt, 1.4):
			q.w += dt; q.an = "work"
			if q.w > 25 / k: ouvrir_porte("quai"); E("quai")
		return
	if S.vOn <= 0 and not S.final:
		if vers(q, IN[q.ac], 3.4, dt, 2): q.st = "parti"
		return
	q.tt -= dt
	if q.tt <= 0:
		q.tt = 0.35; q.tg = null; var bs := 27.0
		for t in cibles():
			var e := ecart(t, q)
			if e < bs and voit(oeil(q), oeil(t)): bs = e; q.tg = t.get("id", "pl")
	var t = _cible(q.tg)
	if t != null:
		var d := ecart(t, q); face(q, t); q.cd -= dt; q.adv += dt
		if q.cd <= 0:
			q.cd = 0.13 if q.nb > 0 else R(1.3, 2.4); q.nb = q.nb - 1 if q.nb > 0 else 3; E("tir", {"a": q, "b": t, "q": "m4a1"}); var pr: float = clampf(0.42 - d * 0.012, 0.06, 0.4) * D.aim
			if est_joueur(t): pr *= (0.6 if t.mv > 3 else 1.0) * (0.75 if t.crouch else 1.0)
			if h() < pr: blesser(t, 8 * D.dmg, q)
		if d > 8 and fmod(q.adv, 5) > 2.6: vers(q, t, 2.2, dt, 6)
		q.an = "aimwalk" if q.mv > 0 else "aim"
		if q.mv > 0: face(q, t)
		return
	var bx: float; var by := 0.0; var bz: float
	if q.but == "otages": bx = -5.4 if int(q.id) % 2 else 5.2; bz = 7.2
	else: by = S_; bx = -8.0 - int(q.id) % 5 if S.porte >= 1 else 3.0; bz = 1.0 if S.porte >= 1 else 5.0
	if aller(q, bx, by, bz, 2.9, dt, 1.6):
		q.an = "aim"; q.lib += dt * k
		if q.lib > 10 and S.t > S.libT:
			q.lib = 0.0; S.libT = S.t + 14 / k
			if q.but == "otages":
				var l: Array = S.ot.filter(func(o): return o.st in ["sol", "sol2"]).slice(0, 2)
				if l.size():
					S.stat.liberes += l.size(); info("La police libère des otages !", "bad")
					for o in l: o.st = "fuite"
			else:
				for d in S.drills: if d.st == "run" and ecart(d, q) < 14: d.st = "panne"; E("panne", d); info("La police a coupé une perceuse", "bad"); break
	else: q.an = "run"

# ───── le cordon : les policiers postés dehors, derrière leurs voitures. Ils ne tirent que si on leur tire dessus.
const POSTES := [[-10.2, 34.9], [-7.6, 35.2], [-1.0, 35.7], [1.6, 35.8], [8.3, 35.0], [11.0, 34.4], [18.4, 36.6], [-16.0, 36.6]]
func _cordon() -> void:
	if Carte.lieu != "banque": return
	S.deh = []
	for i in POSTES.size(): _agent(i, true)
func _agent(i: int, la: bool) -> void:
	var p: Array = POSTES[i]; S.deh.append({"id": _id(), "p": i, "k": "m4a1" if i % 3 == 0 else ("xd" if i % 3 == 1 else "scorpion"), "st": "vise" if la else "arrive", "x": float(p[0]) if la else signf(p[0]) * 27.0, "y": 0.0, "z": float(p[1]) if la else 41.0, "yaw": PI, "hp": 80.0, "w": R(1, 6), "cd": 1.0, "nb": 0, "an": "aim", "mv": 0.0, "hit": 0.0, "pit": 0.0})
## une balle est partie vers la place : tout le monde se couvre et riposte, et Varga coupe la négociation
func vers_dehors(_p := Vector3.ZERO) -> void:
	if not S.siege or Carte.lieu != "banque" or S.get("deh", []).is_empty(): return
	if S.rip <= 0:
		press(5); j("conf", -5); j("peur", 6); S.negB = maxf(S.negB, S.t + 80 / k); E("dehors", {"x": 0.0, "y": 1.6, "z": 34.0})
		for q in S.deh: if q.st == "vise": q.st = "abri"; q.w = R(0.5, 2.4)
		if S.t > S.fait.get("vd", -99.0): S.fait.vd = S.t + 70 / k; dit("Commissaire Varga", Donnees.RIPOSTE[int(S.fait.get("vn", 0)) % 2], 5); S.fait.vn = int(S.fait.get("vn", 0)) + 1
	S.rip = 11.0
func _touche_dehors(q, d: float, tete: bool) -> void:
	if q.st == "hors": return
	q.hp -= d; q.hit = 0.3
	if q.hp > 0: q.st = "abri"; q.w = R(2, 4); return
	q.st = "hors"; q.w = 30 / k; q.an = "lie"; q.mv = 0.0; E("policier", q)
	if tete: S.morts.police += 1; press(22); j("peur", 12); moral(-8); S.negB = maxf(S.negB, S.t + 240 / k); info("Un policier est mort. La négociation est coupée.", "bad")
	else: S.blesses += 1; press(4); info("Un policier est blessé devant la banque : Pression en hausse", "bad")
func _dehors(dt: float) -> void:
	if S.get("deh", []).is_empty(): return
	S.rip = maxf(0.0, S.rip - dt); var feu := 0
	for q in debout(): if q.z > 21.2 and q.y > -1: vers_dehors(); break   # sorti sur la place, masqué : ils tirent
	for q in S.deh: if q.nb > 0: feu += 1
	for q in S.deh:
		q.hit = maxf(0, q.hit - dt); q.w -= dt; q.mv = 0.0
		match q.st:
			"hors":
				if q.w <= 0: q.st = "parti"
			"arrive":   # la relève rejoint son poste en courant, courbée derrière les voitures
				var p: Array = POSTES[q.p]; var v := Vector2(p[0] - q.x, p[1] - q.z); var l := v.length(); var a := minf(l, 3.6 * dt)
				if l < 0.1: q.st = "abri"; q.w = R(1, 3)
				else: q.x += v.x / l * a; q.z += v.y / l * a; q.yaw = atan2(v.x, v.y); q.mv = 3.6; q.an = "run"
			"abri":
				q.an = "crouch"; q.yaw = PI
				if q.w <= 0: q.st = "vise"; q.w = R(1.6, 3.0) if S.rip > 0 else R(4, 11); q.cd = R(0.35, 0.8); q.nb = 0
			"vise":
				q.an = "aim"; q.yaw = PI + sin(S.t * 0.4 + q.id) * 0.12
				if S.rip > 0 and not S.occulte:
					var t = null; var bs := 48.0
					for z in cibles(): if absf(z.y) < 1 and z.z > -1 and ecart(z, q) < bs and voit(oeil(q), oeil(z)): bs = ecart(z, q); t = z
					if t != null:
						face(q, t); q.cd -= dt
						if q.cd <= 0 and (q.nb > 0 or feu < 3):
							if q.nb <= 0: q.nb = 4; feu += 1
							q.nb -= 1; q.cd = 0.14 if q.nb > 0 else R(0.9, 1.6); E("tir", {"a": q, "b": t, "q": q.k}); var pr: float = clampf(0.30 - bs * 0.006, 0.05, 0.25) * D.aim
							if est_joueur(t): pr *= (0.6 if t.mv > 3 else 1.0) * (0.7 if t.crouch else 1.0)
							if h() < pr: blesser(t, 7 * D.dmg, q)
				if q.w <= 0: q.st = "abri"; q.nb = 0; q.w = R(0.8, 2.2) if S.rip > 0 else R(1.5, 4)
	for q in S.deh: if q.st == "parti": S.deh.erase(q); _agent(q.p, false); break

# ───── la Troupe
func _combat(c, dt: float) -> bool:
	c.tir -= dt
	if c.tir > 0: return c.eng > 0
	c.tir = 0.3; var b = null; var bs := 38.0 if c.job == "guet" else 22.0
	for q in S.pol:
		if q.st == "va" and ecart(q, c) < bs and voit(oeil(c), oeil(q)): bs = ecart(q, c); b = q
	if b == null:
		for o in S.ot: if o.st == "arme" and ecart(o, c) < 14 and voit(oeil(c), oeil(o)): o.st = "sol"; o.w = 15.0; E("cri", c)
		c.eng = 0; return false
	c.eng = 1; face(c, b); c.tir = R(0.28, 0.5); E("tir", {"a": c, "b": b, "q": c.arme})
	if h() < (0.5 if c.job == "guet" else 0.3) * eff(c): toucher_policier(b, 17, false, false)
	return bs < 15 or c.job == "guet"
func _equipier(c, dt: float) -> void:
	c.mv = 0.0; c.port = 0; c.hit = maxf(0, c.hit - dt)
	if c.st == "down":
		c.an = "lie"; c.bleed -= dt
		var pris: bool = S.pol.any(func(q): return q.st == "va" and ecart(q, c) < 2.4) and not cibles().any(func(t): return ecart(t, c) < 7)
		if c.bleed <= 0 or pris:
			if c.nd >= 3 and not pris: c.st = "mort"; S.morts.equipe += 1; moral(-25); info(c.n + " est mort.", "bad")
			else: c.st = "capture"; info(c.n + " a été capturé.", "bad"); moral(-12)
			E("perdu", c)
		return
	if c.st != "ok": return
	c.hp = minf(c.get("hpm", 100.0), c.hp + dt * 1.2)
	if S.masque:
		if c.job == "repos": c.fat = maxf(0, c.fat - 10 * dt * k / 60); c.moral = clampf(c.moral + 1.5 * dt * k / 60, 0, 100)
		else: c.fat = minf(100, c.fat + (2.25 if c.job == "percer" else 1.5) * dt * k / 60)
	if c.sw > 0: c.sw -= dt; c.an = "idle"; return
	# le plus proche lâche tout pour relever le Metteur en scène
	var bl = a_terre(c)
	if bl != null and c.id != "tenor":
		var pr = null; var dm := 1e9
		for q in ok(): if q.id != "tenor" and ecart(q, bl) + absf(q.y - bl.y) * 4 < dm: dm = ecart(q, bl) + absf(q.y - bl.y) * 4; pr = q
		if pr != null and pr.id == c.id:
			if vers(c, bl, 4.8, dt, 1.3) and travail(c, 4, dt): relever(bl)
			return
	if S.masque and _combat(c, dt): c.an = "aim"; return
	if c.id != "tenor":
		var dn = bl
		if dn == null: for q in S.crew: if q.st == "down": dn = q; break
		if dn != null:
			var m = null; var bs := 1e9
			for q in ok(): if q.id != "tenor" and ecart(q, dn) < bs: bs = ecart(q, dn); m = q
			if m != null and m.id == c.id:
				if vers(c, dn, 4.4, dt, 1.3) and travail(c, 5, dt): relever(dn)
				return
	if S.aide != null and S.aide.id == c.id:
		var o = S.ot[S.aide.o]
		if vers(c, o, 3.8, dt, 1.2):
			c.an = "work"; S.aide.t -= dt * k
			if S.aide.t <= 0: S.aide = null; o.st = "marche"; o.att = true; j("conf", 15); dit("Velours", "Il respire. Il me tient la main. C’est bon.")
		return
	if S.rappel and S.exit != "":
		var e = Donnees.EXITS[S.exit]; var i: int = S.crew.find(c); var sg := 1.0 if e.z > 0 else -1.0
		if aller(c, e.x + (i % 3 - 1) * 1.1, e.y, e.z - sg * 1.3 - int(i / 3) * sg * 0.9, 3.9, dt): c.an = "aim"
		return
	if c.moral < 30 and fois("desob" + c.id): dit(c.n, "J’en peux plus. Fais-le toi-même."); c.job = "repos"; return
	_job(c, dt)
func relever(t: Dictionary) -> void:
	S.stat.reanim += 1
	if est_joueur(t): t.down = 0.0; t.hp = 60.0; t.arm = 30.0; t.regen = 6.0; dest = t; E("debout"); dest = null
	else: t.st = "ok"; t.hp = 60.0; t.an = "idle"; t.w = 0.0
func lacher(yaw: float, d: float) -> void:
	var v: float = pl.sac; pl.sac = 0.0; var s := {"id": _id(), "v": v, "x": pl.x, "y": pl.y, "z": pl.z}
	if d > 0:
		var dir := Vector3(sin(yaw), 0, cos(yaw)); var dd := 1.2 if v >= 1.9 else d; var t := mur(Vector3(pl.x, pl.y + 1.1, pl.z), dir, dd + 0.3); var m := dd if t.is_empty() else maxf(0.3, Vector3(pl.x, pl.y + 1.1, pl.z).distance_to(t.position) - 0.35)
		s.x += dir.x * m; s.z += dir.z * m; s.y = Carte.sol(s.x, s.z, pl.y + 0.5)
	if absf(s.y - S_) < 1 and s.x > 7.5 and s.x < 17 and s.z > -20.5 and s.z < -11: S.quai.append(v); S.stat.sacsMoi += 1; E("sac", v)
	else: S.sacs.append(s)
	E("jet", s)

# ───── actes
func acte(n: int) -> void:
	if S.act >= n: return
	S.act = n; S.tA = S.t; E("acte", n)
func _retard() -> float: return 0.0 if not camp else val_("antenne") + (120.0 if S.opt.man == "culot" else 0.0)
func masquer(force: bool) -> void:
	if S.masque: return
	S.masque = true; S.tc = S.t; S.tSiege = S.t + (660 + _retard()) / k; S.tEnd = S.t + (1860 + _retard()) / k; acte(2); E("masque", force)
	for o in S.ot:
		if o.st == "libre": o.st = "panique"; o.w = R(2.5, 9) + (14.0 if o.t == "v" else 0.0); o.go = null
	for c in S.crew: c.dk = ""; c.but = null
	if force or not S.poste:
		press(25 if force else 8)
		if S.fait.has("brouil"): S.brouT = S.t + 90 / k
		else: alarme()
	if camp and S.opt.man == "force": press(15)
	dit("Le Ténor", "Le rideau se lève plus tôt que prévu. À terre, tout le monde !" if force else "Mesdames, messieurs, ceci est un braquage. Asseyez-vous, tout se passera bien.", 6)
func siege() -> void:
	if S.siege: return
	S.siege = true; _cordon(); S.fait.sg = S.t; S.vT = S.t + 100 / k; S.sonne = S.t + 25 / k; S.negT = 0.0; press(12); E("siege"); acte(4); dit("Le Balcon", "Des gyrophares, beaucoup de gyrophares. Ils bouclent tout le quartier.", 6)
func dernier_acte() -> void:
	if S.act >= 5: return
	acte(5); S.tFinal = S.t + 540 / k; dit("Le Ténor", "Dernier acte. On remballe. Dis-nous par où on sort.", 6)
func delai(x := 0.0) -> void:
	if S.delais >= 3: dit("Commissaire Varga", "Plus de délai. Mais je note l’effort."); return
	S.delais += 1; var v := (120 + x) / k; S.tEnd += v; S.tFinal += v; S.vT += 60 / k; info("+2 minutes gagnées (%d / 3)" % S.delais, "ok")
func liberer(n: int) -> void:
	var l: Array = S.ot.filter(func(o): return o.st in ["sol", "marche", "sol2"] and o.key == ""); l.append_array(S.ot.filter(func(o): return o.st == "sol" and o.key != "")); l = l.slice(0, n)
	for o in l: o.st = "parti"
	S.stat.liberes += l.size(); E("libere", l.size())
func choisir(i: int) -> void:
	var d = S.dlg
	if d == null: return
	S.dlg = null; E("dlg", null)
	if i >= 0 and i < d.o.size(): _effet(d.o[i][2])
	if S.dlg == null and S.q.size(): var q = S.q.pop_front(); demander(q[0], q[1])
func _effet(f: String) -> void:
	match f:
		"rondeBluff":
			if h() < 0.6: dit("Un vigile", "Mmh. Ascenseur en panne, encore… Allez-y, mais faites vite.")
			else: S.susp = minf(95, S.susp + 45); dit("Un vigile", "Je vais appeler le chef pour vérifier."); press(3)
		"rondeIsoler": S.ot[27].st = "sol"; S.ot[27].att = true; S.susp = maxf(0, S.susp - 10); dit("Ferraille", "Il dort dans le placard. Il ronfle, même.")
		"rondeFrapper": S.ot[27].st = "sol"; S.ot[27].att = true; j("peur", 15); moral(-8, "velours"); S.susp = minf(95, S.susp + 25)
		"portEcm": S.ecm = maxi(0, S.ecm - 1); E("ecm")
		"portPieces": S.pieces = maxi(0, S.pieces - 4)
		"malSoin": S.aide = {"id": "velours" if crew("velours").st == "ok" else (ok()[0].id if ok().size() else ""), "o": S.mal, "t": 60.0}
		"malLibre": S.ot[S.mal].st = "parti"; press(-10); moral(3); j("conf", 5)
		"malRien":
			moral(-6, "velours")
			if h() < 0.4: tuer_otage(S.ot[S.mal], false)
			else: S.ot[S.mal].st = "marche"; j("conf", -8)
		"dirFouille": j("conf", -10); S.phones = true
		"dirPublic":
			press(-5)
			if not S.siege: S.tSiege -= 60 / k
			dit("Le Ténor", "Bonsoir à tous. Personne ne sera blessé. L’argent est assuré, vos vies non.", 6)
		"curGroupe": press(5); S.courant = 1.0; E("courant", 1.0)
		"curBatt": S.courant = 0.5; S.curT = S.t + 180 / k; E("courant", 0.5)
		"encOuvre": var i: int = S.encre.i; S.cof[i].v = 0.5; S.encre = null; ouvrir(i); E("encre", i)
		"orOui": moral(8, "enclume"); S.prio = "or"
		"orNon":
			moral(-12, "enclume")
			if h() < 0.5: S.desobOr = S.t + 90 / k
		"ultOui": liberer(5); press(-18); moral(-3)
		"ultNego":
			if h() < 0.5 - S.promKo * 0.25 + (0.1 if au_poste("negocier") else -0.2): liberer(3); press(-14); dit("Commissaire Varga", "Trois. Et vous me rappelez.")
			else: press(12); dit("Commissaire Varga", "J’ai dit cinq.")
		"ultNon": press(15)
		"medDem": j("peur", 5); dit("Ferraille", "Joli stéthoscope. Assieds-toi avec les autres, docteur.")
		"medRien":
			if h() < 0.75: S.faille = ["nordA", "nordB", "hall"][alea.randi() % 3]
			else: j("conf", 5)
		"eauPompe": S.eauT = S.t + 120 / k
		"eauLaisse":
			for i in int((S.quai.size() + S.ch.size()) * 0.3): (S.quai if S.quai.size() else S.ch).pop_back()
		"coinSauve": S.coin.t = 90.0
		"coinPart": crew(S.coin.id).st = "capture"; S.coin = null; S.abandon = true; moral(-40)
		"finRend": finir("echec", "La Troupe s’est rendue.")
		"finRefus":
			if S.morts.otages + S.morts.police >= 2: finir("carnage", "Assaut général après une reddition refusée.")
			else: finir("echec", "Le hall est repris en quarante secondes. Personne n’a tiré le premier.")
		"barPaye": S.ch.sort(); S.ch = S.ch.slice(ceili(S.ch.size() * 0.2)); S.pot = true; bilan()
		"barForce":
			if h() >= (0.25 + 0.25 * spe("conducteur") if camp else 0.5):
				S.ch = S.ch.slice(ceili(S.ch.size() * 0.3)); var l := ok()
				if l.size(): l[alea.randi() % l.size()].st = "capture"; S.abandon = true
			bilan()
		"promTenir": liberer(3); S.promOk += 1; press(-6); moral(6, "tenor"); dit("Commissaire Varga", "Vous avez une parole. C’est rare, dans votre métier.")
		"promRompre": S.promKo += 1; press(12); moral(-15, "tenor"); dit("Le Ténor", "C’est ma voix qu’ils entendent. Pas la tienne.")
		"telOtages":
			var o: bool = h() < 0.8 - S.promKo * 0.25; liberer(2); j("conf", 8); j("peur", -5); press(-8)
			if o: delai()
			else: dit("Commissaire Varga", "Merci pour eux. Mais l’heure ne change pas.")
		"telPreuve":
			if h() < 0.6 - S.promKo * 0.25 + (0.15 if S.conf > 50 else 0.0): press(-4); delai(30.0 if au_poste("negocier") and au_poste("otages") else 0.0)
			else: press(3); dit("Commissaire Varga", "Une voix qui tremble, ça ne prouve rien.")
		"telPromesse":
			if h() < 0.9 - S.promKo * 0.25: delai(); S.prom.append(S.t + 270 / k); info("Promesse faite : 3 otages dans quelques minutes", "warn")
			else: dit("Commissaire Varga", "Vos promesses, je les ai déjà entendues.")
		"telMentir":
			press(-5)
			if h() < (0.25 if au_poste("guet") else 0.35): S.mens = S.t + 45 / k
		"telHelico": S.helico = true; press(6); dit("Commissaire Varga", "Un hélicoptère. Rien que ça. Vingt-cinq sacs, pas un de plus, et vous dégagez.")
func appeler() -> bool:
	if not S.siege or S.dlg != null or S.final: return false
	if S.t < S.negB: info("Varga ne répond plus pour l’instant", "bad"); return false
	if not au_poste("negocier") and ecart(pl, {"x": 0, "y": 0, "z": 11.6}) > 5: info("Personne ne négocie : va au téléphone de la fontaine, dans le hall", "warn"); return false
	if S.t < S.negT: info("Laisse passer un peu de temps avant de rappeler", "warn"); return false
	S.negT = S.t + 150 / k; S.sonne = S.t + R(200, 260) / k; S.sonneOn = 0.0; var o := []
	if S.promOk >= 2 and S.press < 60 and not S.helico: o.append(["Exiger un hélicoptère", "Ouvre une sortie, 25 sacs", "telHelico"])
	if tenus() >= 4: o.append(["Libérer 2 otages", "Pression −8, souvent 2 min", "telOtages"])
	if S.delais < 3 and tenus() > 0: o.append(["Donner une preuve de vie", "60 %, peut gagner 2 min", "telPreuve"])
	if tenus() >= 3 and S.prom.is_empty(): o.append(["Promettre 3 otages", "2 min tout de suite, promesse à tenir", "telPromesse"])
	o.append(["Mentir", "Pression −5, ou +20 si découvert", "telMentir"])
	demander("tel", {"txt": Donnees.VARGA[mini(S.nAppels, Donnees.VARGA.size() - 1)], "o": o.slice(0, 4)}); S.nAppels += 1; return true

# ───── fins
func finir(f: String, pourquoi: String) -> void:
	if S.fin != null: return
	var perdu := f in PERDUES; S.fin = {"f": f, "why": pourquoi, "m": 0.0 if perdu else somme(S.ch), "libres": 0 if perdu else 1 + ok().size(), "t": S.t}; E("fin", S.fin)
func bilan() -> void:
	var m := somme(S.ch); var cap: int = S.crew.filter(func(c): return c.st == "capture").size(); var mort: int = S.morts.otages + S.morts.police + S.morts.equipe
	if m < 5: finir("echec", "Moins de 5 millions dehors : la Troupe est retrouvée en trois jours.")
	elif m >= 85 and mort == 0 and cap <= 1: finir("jackpot", "Le plan a tenu.")
	elif m >= 85: finir("sali", "Tout l’argent, mais du sang." if mort else "Tout l’argent, mais trop d’absents.")
	elif S.pot: finir("potdevin", "Un barrage acheté au prix fort.")
	elif S.abandon or cap: finir("desnotres", "La Troupe a laissé quelqu’un derrière elle.")
	else: finir("compromis", "Une partie du butin est restée dans la banque.")
func sortie_bloquee(e: String) -> String:
	match e:
		"tunnel": return "" if S.tunnel >= 1 else "Mur pas encore percé"
		"fourgons": return "" if ok().size() >= 2 else "Il faut 2 équipiers valides"
		"otages": return "" if S.conf >= 60 and tenus() >= 8 else "Confiance 60 et 8 otages"
	return "" if S.helico else "Pas d’hélicoptère négocié"
func choisir_sortie(e: String) -> bool:
	if sortie_bloquee(e) != "" or S.act < 3: return false
	if S.exit != "" and S.exit != e: S.quai.append_array(S.ch); S.ch = []
	dernier_acte(); S.exit = e; S.chT = 0.0
	if e == "fourgons": S.quai.sort(); S.quai.reverse(); S.ch = S.quai.slice(0, 50); S.quai = S.quai.slice(50)
	if e == "tunnel" and S.eauE == 0: S.eauE = 1
	E("sortie", e); return true
func priorite(m: String) -> void: S.prio = m
func rappeler() -> void: S.rappel = true; E("rappel")
func regime(m: String) -> void:
	S.mode = m
	for d in S.drills: d.mode = m
func poste(id: String, p: String) -> void:
	var c := crew(id)
	if c.is_empty() or c.st != "ok" or c.job == p: return
	_liberer_perceuses(id); _vider_chariot(c); c.job = p; c.sw = 4.0; c.w = 0.0; c.pt = 0; c.but = null; c.bb = ""; c.dk = ""; E("ordre", {"c": c.n, "j": p})

# ───── une image
func pas(dt: float) -> void:
	if S.fin != null: S.tFin += dt; return
	if S.dlg != null:
		S.dlg.left -= dt
		if S.dlg.left <= 0: choisir(S.dlg.def); return
		if S.pls.size() < 2: dt *= 0.1   # seul, le temps s’étire pendant qu’on répond
	S.t += dt; var m := dt * k / 60.0
	if _joueurs(dt): return
	if S.act == 1: _discret(dt)
	if S.brouT > 0 and S.t > S.brouT:
		S.brouT = 0.0
		if not S.lignes: alarme()
	if S.masque and not S.siege and S.t > S.tSiege: siege()
	if S.act == 2:
		var libres: int = S.ot.filter(func(o): return o.st in ["panique", "fuite", "arme", "sol2"] or (o.t == "v" and not o.att and not o.st in PARTIS)).size()
		if (libres == 0 and S.lignes) or S.t - S.tA > 300 / k: acte(3); dit("Marteau", "La lance thermique est en place. On attaque la porte blindée.")
	if S.masque: _ambiance(m, dt)
	_perceuses(dt)
	if S.act >= 3: _butin()
	if camp: _distance(dt)
	if S.siege: _siege(dt)
	if S.act == 5:
		if S.t > S.tFinal - 60 / k and fois("derniere"): info("Dernière minute avant l’assaut final !", "bad"); E("alerte")
		if S.t > S.tFinal: finir("carnage" if S.morts.otages + S.morts.police >= 2 else "echec", "Trop tard : toutes les sorties sont bloquées."); return
		_exfiltration(dt)
	if S.fin != null: return
	for c in S.crew:
		if S.coin != null and S.coin.id == c.id: c.an = "work"; c.mv = 0.0
		else: _equipier(c, dt)
	for o in S.ot: _otage(o, dt)
	for q in S.pol: _policier(q, dt)
	_dehors(dt)
	if S.pol.size(): S.pol = S.pol.filter(func(q): return q.st != "parti" and not (q.st == "hors" and q.w <= 0))
func _ambiance(m: float, dt: float) -> void:
	var a: float = S.t - S.tc
	if a > 70 / k and fois("malaise") and not S.ot[27].st in PARTIS: S.mal = 27; S.ot[27].st = "malade"; demander("malaise")
	if a > 170 / k and not S.phones and fois("direct"): demander("direct")
	S.peur += (50 - S.peur) * m * 0.06
	if S.siege: S.press = clampf(S.press + m * D.press * (1.5 if au_poste("negocier") else 3.2), 0, 100)
	S.reb -= dt * k
	if S.reb <= 0:
		S.reb = 120.0; var n: int = S.ot.filter(func(o): return o.t == "v" and not o.att and o.st in ["sol", "marche"]).size(); var r: float = 0.3 - S.conf / 400 + 0.1 * n + (0.2 if S.peur < 25 or S.peur > 85 else 0.0) + (0.0 if au_poste("otages") else 0.25); var l: Array = S.ot.filter(func(o): return o.st == "sol" and not o.att)
		if l.size() and h() < r:
			for i in 1 + alea.randi() % 3: l[alea.randi() % l.size()].st = "fuite"
			E("reb"); info("Des otages tentent de fuir ! Crie-leur de se coucher (F)", "bad")
	if S.conf < 15 and h() < m * 0.4:
		for d in S.drills: if d.st == "run": d.st = "panne"; info("Sabotage : un otage a débranché une perceuse", "bad"); E("panne", d); break
func _butin() -> void:
	if S.ouverts >= 8 and not S.fait.has("encre"):
		for d in S.drills: if d.c >= 0 and S.cof[d.c].p < 0.8: S.fait.encre = S.t; S.encre = {"i": d.c, "w": 1}; break
	if S.encre != null and S.encre.w and S.cof[S.encre.i].p > 0.82:
		S.encre.w = 0
		for d in S.drills: if d.c == S.encre.i: d.st = "fini"; d.c = -1
		S.cof[S.encre.i].s = 3; demander("encre")
	if S.ouverts >= 14 and S.prio != "or" and not S.fait.has("or"):
		var vu := false
		for i in coffres.size(): if coffres[i].k == "o" and S.cof[i].s: vu = true
		if not vu and fois("or"): demander("or")
	if S.desobOr > 0 and S.t > S.desobOr: S.desobOr = 0.0; S.prio = "or"; dit("Enclume", "Désolé. Moi je vais à l’or.")
func _siege(dt: float) -> void:
	var a: float = S.t - S.fait.sg
	if a > 330 / k and fois("courant"): demander("courant")
	if a > 520 / k and fois("ultim"): demander("ultimatum")
	if a > 760 / k and fois("medecin"): demander("medecin")
	if S.curT > 0 and S.t > S.curT: S.curT = 0.0; S.courant = 1.0; E("courant", 1.0)
	if S.vOn > 0:
		S.vOn -= dt
		if S.vOn <= 0 and not S.final: S.vOn = 0.0; S.vT = S.t + 150 / k; E("repit"); press(-5); info("Ils se replient. Répit de %d s" % (150 / k), "ok")
	elif S.t > S.vT: _vague()
	elif au_poste("guet") and au_poste("hack") and S.vT - S.t < 45 / k and S.wa != S.vague: S.wa = S.vague; dit("Le Balcon", "Ils se mettent en place. Assaut dans %d secondes." % (45 / k)); E("alerte")
	if S.sonneOn <= 0 and S.t > S.sonne and S.t > S.negB: S.sonneOn = S.t + 45; E("sonne")
	if S.sonneOn > 0 and S.t > S.sonneOn: S.sonneOn = 0.0; S.sonne = S.t + 180 / k; press(3); info("Tu n’as pas répondu à Varga : Pression +3", "bad")
	if S.prom.size() and S.t > S.prom[0] and S.dlg == null: S.prom.pop_front(); demander("tel", {"txt": "L’heure de votre promesse, c’est maintenant. Trois otages.", "o": [["Tenir la promesse", "3 otages libérés, Varga te croit", "promTenir"], ["Rompre la promesse", "Pression +12, Le Ténor furieux", "promRompre"]]})
	if S.mens > 0 and S.t > S.mens: S.mens = 0.0; press(20); info("Le mensonge est découvert : Pression +20", "bad")
	if S.press < 70 or S.occulte: S.sniper = 0.0
	else:
		var v = null; var e := Vector3.ZERO
		for p in debout(): if v == null and p.z > -1 and p.y > -1 and p.y < 3: e = Vector3(-9 if p.x > 0 else 9, 7.5, 47); if voit(e, oeil(p)): v = p
		if v != null:
			S.sniper += dt
			if S.sniper > 2.4:
				S.sniper = -2.0; E("tir", {"a": {"x": e.x, "y": e.y - 1.4, "z": e.z, "yaw": PI, "an": ""}, "b": v, "q": "sniper"})
				if v.mv < 3.4 or h() < 0.35: blesser(v, 48 * D.dmg, {"x": e.x, "y": e.y, "z": e.z})
		else: S.sniper = maxf(0, S.sniper - dt)
	if S.t > S.tEnd: dernier_acte()
	if S.press >= 100 and fois("final"): S.final = true; S.q = []; S.dlg = null; demander("fin")
func _exfiltration(dt: float) -> void:
	if S.exit != "":
		var e = Donnees.EXITS[S.exit]
		if S.eauE == 1 and S.ch.size() > 6: S.eauE = 2; demander("eau")
		if e.rate and S.t > S.eauT:
			S.chT += dt * k * maxi(1, ok().size()) / 6.0 * (0.8 + 0.25 * spe("conducteur") if camp else 1.0)
			while S.chT > e.rate and S.quai.size() and S.ch.size() < e.cap: S.chT -= e.rate; var b: float = S.quai.max(); S.quai.erase(b); S.ch.append(b); E("charge")
			S.chT = minf(S.chT, e.rate)
		elif S.exit == "fourgons":
			while S.quai.size() and S.ch.size() < 50: S.ch.append(S.quai.pop_back())
	if S.t - S.tA > 100 / k and ok().size() > 2 and fois("coince"): S.coin = {"id": "pixel" if crew("pixel").st == "ok" else ok()[0].id, "t": 0.0}; demander("coince")
	if S.coin != null and S.coin.t > 0:
		S.coin.t -= dt * k
		if S.coin.t <= 0: S.coin = null; dit("Pixel", "Merci. Je vous revaudrai ça. Allez, on sort !"); moral(6)
func _vue() -> float:   # à quel point ce joueur se fait remarquer
	var z: String = Carte.zone(Vector3(pl.x, pl.y, pl.z)).n; var permis: bool = z in ["Hall", "Salon privé", "Escalier d’honneur", "Parvis"] and not pl.arme; var vu := 0.0
	for o in S.ot:
		if o.st != "libre": continue
		var d := ecart(o, pl)
		if d > (13 if o.t == "v" else 7): continue
		if absf(angle_difference(o.yaw, atan2(pl.x - o.x, pl.z - o.z))) < 1 and voit(oeil(o), oeil(pl)): vu += (1.0 if o.t == "v" else 0.45) * (1.4 - d / 13) * (0.6 if pl.crouch else 1.0)
	return 0.0 if permis else vu
func _discret(dt: float) -> void:
	var vu := 0.0; var ar := false
	for p in S.pls: pl = p; var v := _vue(); vu = maxf(vu, v); ar = ar or p.arme and v > 0
	pl = S.pl; S.vu = vu
	if vu > 0: S.susp += vu * dt * 17 * D.aim * (1.0 - 0.1 * niv_("cameras") if camp else 1.0)
	else: S.susp = maxf(0, S.susp - dt * 5)
	if ar: S.susp += dt * 60
	if S.susp >= 100: S.susp = 100.0; info("Repéré ! L’entrée est ratée.", "bad"); masquer(true); return
	if S.t > 75 / k and fois("ronde"): demander("ronde")
	if S.t > 160 / k and fois("portique"): demander("portique")
	if S.t > (420 if camp and S.opt.arr == "client" else 300) / k: info("Trop long : un vigile a donné l’alerte.", "bad"); masquer(true)

# ───── ce que le joueur peut faire, là où il est
var _r: Array
func _a(id: String, q, txt: String, dur: float, portee := 2.3) -> void:
	var d := Vector2(q[0] - pl.x, q[2] - pl.z).length()
	if absf(q[1] - pl.y) < 1.8 and d < portee + marge: _r.append({"id": id, "txt": txt, "dur": dur / (k if dur > 5 else 1.0), "x": float(q[0]), "y": q[1] + 1.0, "z": float(q[2]), "d": d})
func actions() -> Array:
	_r = []
	if pl.down > 0 or S.fin != null: return _r
	var P := Donnees.POINTS
	if not S.badge and S.porte < 1: _a("badge", P.badge, "Voler le badge du directeur", 5)
	if not S.poste: _a("poste", P.poste, "Prendre le poste de sécurité", 6)
	if S.act == 1 and not S.fait.has("brouil") and S.ecm > 0: _a("brouil", P.elec, "Poser le brouilleur sur l’alarme", 5)
	if S.drills.size() < 3 + int(S.opt.get("nj", 1)): _a("volet", P.volet, "Faire entrer une autre perceuse par le quai", 7)
	if S.masque:
		if not S.eau: _a("eau", P.eau, "Brancher l’eau du circuit incendie (chaleur −30 %)", 10)
		if not S.rails: _a("rails", P.rails, "Poser les rails du chariot (+50 % de vitesse)", 12, 2.6)
		if not S.occulte: _a("occulte", P.occulte, "Occulter la façade (plus de snipers)", 12, 3)
		if not S.lignes: _a("lignes", P.poste, "Couper les lignes", 6)
		for b in Donnees.BARR: if S.barr.get(b, 0.0) <= 0: _a("barr:" + b, Donnees.BARR[b], "Barricader " + IN[b].n, 20, 2.6)
		for o in S.ot:
			if o.st in PARTIS: continue
			if o.t == "v" and not o.att: _a("att:%d" % o.id, [o.x, o.y, o.z], "Désarmer et attacher le vigile", 2.5, 2.1)
			elif o.st == "sol" and S.soinT <= S.t: _a("soin", [o.x, o.y, o.z], "Donner de l’eau aux otages (Confiance +10)", 5, 1.7)
	if S.siege: _a("tel", P.tel, "Appeler la commissaire", 0.4)
	var libre := not perceuse_libre().is_empty()
	if S.act >= 3 and libre:
		if S.porte < 1 and not perceuse_sur(-2): _a("pose:-2", P.porteC, "Installer la lance thermique sur la porte", 6)
		if S.tunnel < 1 and not perceuse_sur(-3): _a("pose:-3", P.tunnelMur, "Percer le mur du tunnel", 8)
	for d in S.drills:
		var q := [d.x, d.y, d.z]
		if d.st in ["panne", "casse"]: _a("rep:%d" % d.id, q, ("Changer le foret" if d.st == "casse" else "Réparer la perceuse") + (" (1 pièce)" if S.pieces else " (sans pièce)"), t_reparer(d) * 0.8 * k, 2.4)
		elif d.st in ["run", "chaud"]:
			if d.h > 45 and S.bidons: _a("cool:%d" % d.id, q, "Refroidir (%d bidons)" % S.bidons, 2.5, 2.4)
			else: _a("mode:%d" % d.id, q, "Régime : %s → %s" % [Donnees.MODES[d.mode].n, Donnees.MODES[_apres(d.mode)].n], 0.3, 2.2)
	if S.porte >= 1 and pl.y < -3 and pl.sac <= 0:
		for i in coffres.size():
			var c = coffres[i]; var q = S.cof[i]
			if absf(c.fx - pl.x) > 2.4 or absf(c.fz - pl.z) > 2.4: continue
			if q.s == 2 and q.reste: _a("sac:%d" % i, [c.fx, S_, c.fz], "Prendre un sac (%s%s M€)" % ["or, " if valeur(i) >= 1.9 else "", str(valeur(i)).replace(".0", "").replace(".", ",")], 1.6, 1.9)
			elif not q.s and libre and not perceuse_sur(i): _a("pose:%d" % i, [c.fx, S_, c.fz], "Installer une perceuse : " + Donnees.KIND[c.k].n.to_lower(), 6, 1.5)
	if pl.sac <= 0:
		for s in S.sacs: _a("ram:%d" % s.id, [s.x, s.y, s.z], "Ramasser le sac", 0.6, 1.9)
	for c in S.crew: if c.st == "down": _a("rea:" + c.id, [c.x, c.y, c.z], "Relever " + c.n, 4, 2.2)
	_relevables()
	if S.act == 5:
		if S.exit != "": var e = Donnees.EXITS[S.exit]; _a("partir", [e.x, e.y, e.z], "PARTIR avec %d sacs" % S.ch.size(), 3, 4)
		if not S.videos: _a("videos", P.videos, "Effacer les vidéos (Pression −10)", 8)
	_r.sort_custom(func(a, b): return a.d < b.d); return _r
func _relevables() -> void: for p in S.pls: if p.down > 0 and not p.pris and not is_same(p, pl): _a("rel:" + p.id, [p.x, p.y, p.z], "Relever " + p.n, 3.0, 2.2)
func _apres(m: String) -> String: return {"doux": "normal", "normal": "force", "force": "doux"}[m]
func faire(id: String) -> void:
	var a := id.get_slice(":", 0); var b := id.get_slice(":", 1) if ":" in id else ""; E("fait", a)
	match a:
		"badge": S.badge = true; info("Badge du directeur : porte blindée −60 s", "ok")
		"poste":
			S.poste = true; S.susp = maxf(0, S.susp - 40); info("Poste de sécurité pris : les caméras ne te voient plus", "ok"); if S.act == 1: dit("Le Ténor", "Le poste est à nous. À ton signal, on met les masques.")
			if not S.ot[29].att: S.ot[29].att = true; S.ot[29].st = "marche" if S.masque else "sol"
		"brouil": S.ecm -= 1; S.fait.brouil = 1; E("ecm"); info("Brouilleur posé : l’alarme attendra", "ok")
		"volet": _ajoute_perceuse(); info("Une perceuse de plus à l’intérieur", "ok")
		"eau": S.eau = true; info("Circuit incendie branché : chaleur −30 %", "ok")
		"rails": S.rails = true; info("Rails posés : chariot plus rapide", "ok")
		"occulte": S.occulte = true; E("occulte"); info("Façade occultée : les snipers ne voient plus rien", "ok")
		"lignes": S.lignes = true; info("Lignes coupées", "ok")
		"tel": appeler()
		"barr": S.barr[b] = 100.0; E("barr", b)
		"pose": var d := perceuse_libre(); if d: poser(d, int(b))
		"rep": reparer(S.drills[int(b)])
		"cool": if S.bidons: refroidir(S.drills[int(b)])
		"mode": S.drills[int(b)].mode = _apres(S.drills[int(b)].mode)
		"sac": if S.cof[int(b)].reste > 0: S.cof[int(b)].reste -= 1; pl.sac = valeur(int(b)); E("vide", int(b))
		"ram":
			for i in S.sacs.size(): if S.sacs[i].id == int(b): pl.sac = S.sacs[i].v; S.sacs.remove_at(i); break
		"att": attacher(S.ot[int(b)])
		"soin": S.soinT = S.t + 110 / k; j("conf", 10); j("peur", -10); moral(3)
		"rea": if crew(b).st == "down": relever(crew(b))
		"rel": var am := joueur(b); if am and am.down > 0 and not am.pris: relever(am)
		"videos": S.videos = true; press(-10)
		"partir": _partir()
func _partir() -> void:
	var e = Donnees.EXITS[S.exit]; if _attendre(loin_de({"x": e.x, "y": e.y, "z": e.z}, 14), "à la sortie"): return
	for c in S.crew: if c.st == "down" or (c.st == "ok" and ecart(c, e) > 34 and not S.rappel): c.st = "capture"; S.abandon = true
	if S.coin != null: crew(S.coin.id).st = "capture"; S.abandon = true
	if S.exit == "fourgons" and S.press > 55: demander("tel", {"who": "Le Machiniste", "txt": "Barrage au bout de la rue. Le capitaine veut parler… argent.", "o": [["Payer", "20 % du butin", "barPaye"], ["Forcer le passage", ("%d" % int(25 + 25 * spe("conducteur")) if camp else "50") + " % : tout, ou un équipier et des sacs perdus", "barForce"]]}); return
	if S.exit == "helico" and S.press > 60: S.ch = S.ch.slice(8)
	bilan()
func crier() -> int:
	var n := 0
	if not S.masque or pl.down > 0: return 0
	for o in S.ot:
		if o.st in ["panique", "fuite", "sol2", "arme"] and ecart(o, pl) < 13 and voit(oeil(pl), oeil(o)):
			n += 1
			if o.t == "v": o.st = "sol"; o.w = 14.0
			else: o.st = "marche"
	if n: S.peur = clampf(S.peur + 1, 0, 100)
	return n
## ce que touche vraiment la balle sur le corps qu’on voit (Monde.viser) ; vide quand il n’y a pas d’image
var viseur := Callable()
## tir du joueur : renvoie { t: distance, mur: résultat du rayon ou {}, qui: touché ou null, tete, part }
func tirer(o: Vector3, d: Vector3, degats: float, loin := 70.0) -> Dictionary:
	var m := mur(o, d, loin); var best := loin if m.is_empty() else o.distance_to(m.position); var qui = null; var tete := false; var typ := ""; var part := ""
	const H := [[1.62, 0.15, true], [1.25, 0.27, false], [0.85, 0.25, false], [0.4, 0.2, false]]
	const L := [[1.05, 0.16, true], [0.65, 0.3, false], [0.25, 0.3, false]]
	for g in [["p", S.pol], ["o", S.ot], ["d", S.get("deh", [])]]:
		for a in g[1]:
			if a.st in ["parti", "mort", "hors"]: continue
			for z in (L if a.st in ["sol", "sol2", "malade", "abri"] else H):
				var v := Vector3(a.x - o.x, a.y + z[0] - o.y, a.z - o.z); var b := v.dot(d)
				if b < 0 or b > best: continue
				if v.length_squared() - b * b < z[1] * z[1]: best = b; qui = a; tete = z[2]; typ = g[0]; part = "tete" if tete else "torse"
			var fin: Array = viseur.call(g[0], a, o, d, best) if viseur.is_valid() else []
			if fin: best = fin[1]; qui = a; typ = g[0]; part = fin[0]; tete = part == "tete"; break
	if qui != null and not miroir: touche(typ, qui, degats, tete, part if viseur.is_valid() else "")
	if not miroir and o.z < 21 and o.z + d.z * best > 22: vers_dehors(o + d * best)
	return {"t": best, "mur": m if qui == null else {}, "qui": qui, "tete": tete, "typ": typ, "part": part}
func touche(typ: String, qui: Dictionary, degats: float, tete: bool, part := "") -> void:
	if Mutile.BIT.has(part):   # une partie du corps en moins : sans tête ou sans jambe il tombe, sans la main qui tient l’arme aussi
		qui.mu = int(qui.get("mu", 0)) | int(Mutile.BIT[part]); if Mutile.couche(part) or part == "brasR" and (typ != "o" or qui.st == "arme"): degats = 999.0
	if typ == "p":
		if qui.st == "attend": qui.st = "va"
		toucher_policier(qui, degats * (3.0 if tete else 1.0), tete, true)
	elif typ == "d": _touche_dehors(qui, degats * (3.0 if tete else 1.0), tete)
	elif typ == "o":
		qui.hp -= degats * (3.0 if tete else 1.0)
		if qui.st == "arme" and not tete:
			if qui.hp < 40: qui.st = "sol"; qui.w = 60.0; j("peur", 5); j("conf", -6)
		elif qui.hp <= 0: tuer_otage(qui, true)
func feutre() -> void: S.stat.tirs += 1; if S.act == 1: masquer(true)   # arme silencieuse : on ne l’entend pas dehors
func bruit() -> void:
	S.stat.tirs += 1
	if S.act == 1: masquer(true); return
	if S.t - calme > 8 and S.pol.is_empty(): calme = S.t; j("peur", 8); j("conf", -3); press(2)
	for o in S.ot: if o.st == "fuite" and ecart(o, pl) < 18: o.st = "marche"
func objectifs() -> Array:
	var r := []; var a := func(t: String, o, sec := false): r.append({"t": t, "ok": bool(o), "sec": sec})
	match int(S.act):
		1: a.call("Prendre le poste de sécurité (est du hall)", S.poste); a.call("Mettre les masques (H) quand tout est prêt", false); a.call("Badge du directeur, à l’étage", S.badge, true); a.call("Brouilleur dans le local technique", S.fait.has("brouil"), true); a.call("4e perceuse par le quai, au sous-sol", S.drills.size() > 3, true)
		2:
			var vg: int = S.ot.filter(func(o): return o.t == "v" and (o.att or o.st in PARTIS)).size()
			a.call("Regrouper les otages : %d / %d (F pour crier)" % [S.ot.filter(func(o): return o.st == "sol").size(), S.ot.filter(func(o): return not o.st in PARTIS).size()], false); a.call("Attacher les vigiles : %d / 6" % vg, vg >= 6); a.call("Couper les lignes (poste de sécurité)", S.lignes); a.call("Occulter la façade", S.occulte, true)
		3, 4:
			if S.porte < 1: a.call("Porte blindée : %d %%" % int(S.porte * 100), false)
			else: a.call("Coffres ouverts : %d / 60" % S.ouverts, S.ouverts >= 60); a.call("Sacs au quai : %d (%s M€)" % [S.quai.size(), nb(somme(S.quai))], false)
			if S.act == 4: a.call("REPOUSSER L’ASSAUT" if S.vOn > 0 else "Tenir : négocie avec Varga (T)", false)
			a.call("Eau du circuit incendie (local technique)", S.eau, true); a.call("Rails du chariot (couloir du quai)", S.rails, true); a.call("Ouvrir le tunnel (ordre dans le plan)", S.tunnel >= 1, true)
			if S.act == 4: a.call("Barricades : %d / 6" % S.barr.values().filter(func(v): return v > 0).size(), false, true)
		5:
			if S.exit == "": a.call("Choisir la sortie dans le plan (Tab)", false)
			else: a.call("Chargement : %d / %d sacs (%s M€)" % [S.ch.size(), Donnees.EXITS[S.exit].cap, nb(somme(S.ch))], S.quai.is_empty() or S.ch.size() >= Donnees.EXITS[S.exit].cap); a.call("Rappeler la Troupe (Tab)", S.rappel); a.call("Rejoindre : " + Donnees.EXITS[S.exit].n, false)
			a.call("Effacer les vidéos (poste de sécurité)", S.videos, true)
	return r
static func nb(x: float) -> String: return str(snappedf(x, 0.1)).trim_suffix(".0").replace(".", ",")
