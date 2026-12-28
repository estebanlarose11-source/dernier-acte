class_name Nuit extends Node
## Ce qu'on fait dans une boîte ou une fête : vendre à ceux qui en veulent sans que les videurs voient, boire, danser, payer le DJ, ouvrir une table VIP. Et les descentes de police dans les fêtes.
## Le décor et les gens sont dans club.gd, les prix et les goûts dans empire.gd.
const VU := 0.42               # ce que coûte une vente sous les yeux d'un videur (1 = dehors)
const CACHE := 0.05            # et à l'abri des regards
const CALME := 0.022           # ce que la méfiance perd par seconde
const DJ := 150.0
const DUREE_DJ := 40.0
const BOUTEILLE := {"neon": 400.0, "velvet": 900.0}
const SORTIE := 22.0           # secondes pour filer quand la police arrive
const VERRE := 15.0
var jv: JeuVille
var mefiance := 0.0
var regard := 0.0              # de 0 à 1 : un videur te voit
var danse := false
var vip := 0                   # ventes possibles à la table VIP
var _vip := 0.0
var _dj := 0.0
var _arrive := 9.0
var _rep := 0.0
var descente := -1.0           # secondes avant qu'elle commence ; ensuite, `file` compte
var file := -1.0
func _init(v: JeuVille) -> void: jv = v; name = "Nuit"
func C() -> Club: return jv.piece as Club

# ───── où l'on sort ce soir
func porte(k: String) -> Dictionary:   # neon, velvet, techno
	if k != "techno": return jv.ville.lieux.get(k, {})
	var T: Dictionary = Empire.techno().T; if T.has("lieu"): return jv.ville.lieux[T.lieu]
	if T.site == "port": return jv.ville.lieux.port
	var s: Array = Dehors.D.sites.casse; var z: float = s[2] + 9.0; return {"id": 900030, "porte": Vector3(s[0], Dehors.terrain(s[0], z), z), "dir": Vector3(0, 0, 1), "nom": T.n}
func ouvert(k: String) -> bool: return Empire.techno().ouvert if k == "techno" else Empire.club_ouvert()
func site() -> String: var T: Dictionary = Empire.techno().T; return T.get("lieu", T.get("site", "hangar"))
func soirees() -> Array: return ["neon", "velvet", "techno"].filter(func(k): return ouvert(k) and not porte(k).is_empty())
func action_porte(p: Vector3, L: Array) -> void:   # la fête du soir, là où elle est
	if not ouvert("techno"): return
	var e: float = porte("techno").porte.distance_to(p); if e < 4.0: L.push_front(JeuVille._a("techno", "Entrer dans la soirée : %s" % Empire.techno().T.n, minf(e, 0.2), 0.4, entrer.bind("techno")))
func entrer(k: String) -> void:
	var V: Dictionary = jv.V; var tech := k == "techno"
	if not ouvert(k): jv.dire("La prochaine soirée est annoncée au Comptoir, le week-end" if tech else "C’est fermé. Ouvre à 23 h", "aide"); return
	if jv.vie.etoiles: jv.dire("Pas avec la police aux trousses", "bad"); return
	if tech:
		if not Progression.acces("techno"): jv.dire(Progression.manque("techno"), "bad"); return
		if int(V.techno.get("grille", 0)) == int(V.jour): jv.dire("« Toi, tu ne rentres plus ce soir. »", "bad"); return
	else:
		if V.clubs[k].grille > 0 and not V.clubs[k].contact: jv.dire("Le videur te reconnaît : « Pas toi. Pas ce soir. »", "bad"); return
		if not Empire.payer(Empire.CLUBS[k].entree, false, "sale"): jv.dire("Tu n’as pas de quoi payer l’entrée", "bad"); return
	var T: Dictionary = Empire.techno().T; var r: float = (T.fouille if tech else Empire.CLUBS[k].videur) * Progression.risque() * (0.0 if not tech and V.clubs[k].contact else 1.0)
	if Empire.total(V.sac) > 5 and randf() < r:
		var n := int(Empire.total(V.sac) * 0.5); for d in V.sac.keys(): Empire.retirer(V.sac, d, V.sac[d].g * 0.5)
		jv.dire("Fouillé à l’entrée : %d doses confisquées" % n, "bad"); if not tech: V.clubs[k].grille = 12
		return
	jv.noir(func(): dedans(k))
func dedans(k: String) -> void:
	var tech := k == "techno"; jv.bat = porte(k); var c := Club.new(k, site()); mefiance = 0.0; regard = 0.0; danse = false; vip = 0; _vip = 0.0; _dj = 0.0; file = -1.0; descente = -1.0
	if tech and randf() < Empire.techno().T.fouille * 1.4 * Progression.risque(): descente = randf_range(70.0, 190.0)
	jv._dedans(c, c.pts.entree, PI); jv.hud.carte(Empire.techno().T.n if tech else Empire.CLUBS[k].n, "Un losange : quelqu’un cherche quelque chose", ""); if not jv.V.vu.get("nuit", 0): jv.V.vu.nuit = 1; jv.hud.conseil("Vends à ceux qui ont un losange, dans le dos des videurs. Boire un verre ou danser fait retomber la méfiance.", 9.0)

# ───── ce qu'on peut faire
func actions(p: Vector3) -> Array:
	var L := []; var c := C(); var q := p - c.o; var a := func(id: String, t: String, ou: Vector3, r: float, dur: float, f: Callable): var e := Vector2(q.x - ou.x, q.z - ou.z).length(); if e < r: L.append(JeuVille._a(id, t, e * 0.6, dur, f))
	a.call("sortie", "Sortir", c.pts.sortie, 2.0, 0.4 if file < 0 else 0.0, sortir); if c.tech: a.call("issue", "Filer par la porte de secours", c.pts.issue, 1.8, 0.4 if file < 0 else 0.0, sortir)
	if file >= 0: return L
	if danse: return L + [JeuVille._a("arreter", "Arrêter de danser", 9.0, 0.0, danser.bind(false))]
	a.call("bar", "Parler au barman" if not c.tech else "Boire un verre : %s" % Campagne.eur(VERRE), c.pts.bar, 2.6, 0.25, barman)
	if _dj <= 0: a.call("dj", "Glisser %s au DJ" % Campagne.eur(DJ), c.pts.dj, 2.4, 0.5, payer_dj)
	if not c.tech:
		if vip == 0: a.call("bouteille", "Offrir une bouteille au carré VIP : %s" % Campagne.eur(BOUTEILLE[c.genre]), c.pts.vip, 3.2, 0.6, bouteille)
		elif vip > 0 and _vip <= 0: a.call("vip", "Vendre à la table VIP", c.pts.vip + Vector3(2.2, 0, 0), 3.6, 0.9, vendre.bind({"role": "vip"}))
	for f in c.foule:
		if f.veut and Vector2(f.p.x - q.x, f.p.z - q.z).length() < 1.8: L.append(JeuVille._a("fete%d" % c.foule.find(f), "Proposer discrètement", f.p.distance_to(q) * 0.7, 0.7, vendre.bind(f)))
	if Vector2(q.x - c.pj.x, q.z - c.pj.z).length() < c.rp + 0.5: L.append(JeuVille._a("danser", "Danser", 5.0, 0.0, danser.bind(true)))
	return L
func danser(o: bool) -> void: danse = o; jv.j.an = "danse" if o else ""
func boire() -> bool:
	if not Empire.payer(VERRE, false, "sale"): return false
	mefiance = maxf(0.0, mefiance - 0.35); jv.V.sante = minf(100.0, jv.V.sante + 4.0); jv.sons.jouer("verre"); return true
func barman() -> void:
	if C().tech: jv.dire("« Tiens. Et bouge un peu, on dirait un flic. »" if boire() else "Tu n’as pas de quoi payer", "aide")
	else: jv.ouvrir("club", C().genre)
func payer_dj() -> void:
	if not Empire.payer(DJ, false, "sale"): jv.dire("Tu n’as pas de quoi payer", "bad"); return
	_dj = 150.0; C().monter(DUREE_DJ); jv.sons.jouer("sting"); jv.dire("Le DJ lâche tout. Pendant quarante secondes, personne ne te regarde", "or"); for f in C().foule: if f.role == "danse" and randf() < 0.35: f.veut = true
func bouteille() -> void:
	if not Progression.acces("club"): jv.dire(Progression.manque("club"), "bad"); return
	if not Empire.payer(BOUTEILLE[C().genre], false, "sale"): jv.dire("Tu n’as pas de quoi payer", "bad"); return
	vip = 3; jv.sons.jouer("verre"); jv.V.clubs[C().genre].rep = clampf(jv.V.clubs[C().genre].rep + 6.0, 0, 100); jv.dire("« Assieds-toi. On parle affaires ? »", "or")
func vendre(f: Dictionary) -> void:
	var c := C(); var V: Dictionary = jv.V; var T: Dictionary = Empire.techno().T if c.tech else Empire.CLUBS[c.genre]; var carre: bool = f.role == "vip"
	var L: Array = V.sac.keys().filter(func(d): return V.sac[d].g >= 1 and T.gout.get(d, 0) >= 3); f.veut = false
	if L.is_empty(): jv.dire("« T’as rien de festif ? Alors laisse-moi danser. »"); return
	L.sort_custom(func(a, b): return T.gout[a] > T.gout[b]); var d: String = L[0]; var n: int = randi_range(2, 4) * (6 if carre else 1); var r := Empire.vente(d, V.sac, T.get("pur", 0.4), T.get("prix", 1.25) * (1.15 if c.fete > 0 else 1.0), n, "", "techno" if c.tech else "club"); if not r.ok: return
	jv.sons.jouer("billets"); jv.dire("+ %s   « %s »" % [Campagne.eur(r.prix), "Reste dans le coin." if not r.embrouille else r.mot], "or"); if carre: vip -= 1; _vip = 25.0; if vip == 0: vip = -1
	if c.tech: V.techno.rep = clampf(float(V.techno.rep) + 1.0, 0, 100)
	else: V.clubs[c.genre].rep = clampf(V.clubs[c.genre].rep + 1.5, 0, 100)
	if carre: return   # au carré, les videurs regardent ailleurs
	mefiance += (VU * maxf(regard, 0.4) if regard > 0.25 else CACHE) * Progression.risque() * (0.35 if c.fete > 0 else 1.0)
	if mefiance >= 1.0: dehors("Un videur t’a vu. Dehors !")
func dehors(mot: String) -> void:
	jv.dire(mot, "bad"); if C().tech: jv.V.techno.grille = int(jv.V.jour)
	else: jv.V.clubs[C().genre].grille = 24
	sortir()
func sortir() -> void:
	var f := file >= 0; file = -1.0; danser(false); jv.sortir()
	if f: jv.dire("Dehors, avec la foule. Ne traîne pas ici", "or"); jv.vie.chercher(1)

# ───── les videurs, la méfiance, la descente
func _regard() -> float:
	var c := C(); var p: Vector3 = jv.j.position - c.o; var m := 0.0
	for e in c.foule:
		if e.role not in ["videur", "ronde"] or not e.n.visible: continue
		var d := Vector2(p.x - e.p.x, p.z - e.p.z); var l := d.length(); if l > 9.0: continue
		var y: float = e.n.rotation.y; var vu := d.normalized().dot(Vector2(sin(y), cos(y))) if l > 0.6 else 1.0; if vu < 0.45: continue
		var masque := 0.0   # la foule entre lui et toi te cache un peu
		for z in c.foule: if not is_same(z, e) and masque < 0.6: var w := Vector2(z.p.x - e.p.x, z.p.z - e.p.z); var k := w.dot(d) / maxf(0.1, l); if k > 0.5 and k < l - 0.5 and absf(w.x * d.y - w.y * d.x) / maxf(0.1, l) < 0.35: masque += 0.2
		m = maxf(m, clampf(1.25 - l / 9.0, 0, 1) * smoothstep(0.45, 0.75, vu) * (1.0 - masque))
	return m * (0.4 if c.fete > 0 else 1.0)
func pas(dt: float) -> void:
	if not jv.piece is Club or jv.piece is Nocturne or jv.piece is Cage: return
	var c := C(); _vip -= dt; _dj -= dt; _arrive -= dt; regard = lerpf(regard, _regard(), 1 - exp(-dt * 6)); mefiance = maxf(0.0, mefiance - CALME * dt * (3.0 if danse else 1.0))
	if danse and jv.j.bouge.length() > 0.3: danser(false)
	if danse and jv.V.has("clubs") and not c.tech: _rep += dt; if _rep > 10.0: _rep = 0.0; jv.V.clubs[c.genre].rep = clampf(jv.V.clubs[c.genre].rep + 0.3, 0, 100)
	var m: AudioStreamPlayer = jv.sons.M[jv.sons.mi]; if m.playing and jv.sons.mus in ["club", "techno"]: var b := (m.get_playback_position() + AudioServer.get_time_since_last_mix()) * c.bpm / 60.0; var ec := fposmod(b - c.temps + 64.0, 128.0) - 64.0; c.temps += ec if absf(ec) > 1.0 else ec * minf(1.0, dt * 3.0)
	if _arrive <= 0: _arrive = randf_range(8.0, 15.0) / (2.0 if c.fete > 0 else 1.0); var L := c.foule.filter(func(f): return f.role in ["danse", "table", "bar"] and not f.veut); if L and c.foule.filter(func(f): return f.veut).size() < 12: L.pick_random().veut = true
	if file < 0 and c.tech and not Empire.techno().ouvert or not c.tech and not Empire.club_ouvert(): jv.dire("La salle se vide. On ferme", "aide"); sortir(); return
	if descente > 0: descente -= dt; if descente <= 0: lancer_descente()
	if file >= 0:
		file -= dt; if file < 0: danser(false); jv.dire("La police bloque les sorties", "bad"); jv._arrete(2)
func lancer_descente() -> void: descente = -1.0; file = SORTIE; danser(false); C().evacuer(); jv.sons.jouer("sting"); jv.hud.carte("Descente !", "La police arrive : sors avec la foule", "")
func musique() -> String: return "" if file >= 0 else ("techno" if C().tech else "club")
func objectif() -> Array:
	var c := C(); var T: String = Empire.techno().T.n if c.tech else Empire.CLUBS[c.genre].n
	if file >= 0: return [T, "La police ! Cours vers une sortie : %d s" % ceili(file)]
	if mefiance > 0.6: return [T, "Les videurs se méfient. Danse ou bois un verre avant de vendre encore"]
	if jv.V.sac.keys().any(func(d): return (Empire.techno().T if c.tech else Empire.CLUBS[c.genre]).gout.get(d, 0) >= 3 and jv.V.sac[d].g >= 1): return [T, "Vends à ceux qui ont un losange, dans le dos des videurs"]
	return [T, "Rien à vendre ce soir. Danse, bois un verre, ou reviens avec de la marchandise"]
func reperes() -> Array:   # [où, texte, couleur]
	var c := C(); var L := []; var p: Vector3 = jv.j.position - c.o
	if file >= 0: L.append([c.o + c.pts.sortie + Vector3.UP * 2.4, "Sortie", Color("6dff9a")]); if c.tech: L.append([c.o + c.pts.issue + Vector3.UP * 2.4, "Sortie de secours", Color("6dff9a")])
	if file >= 0: return L
	for f in c.foule:
		var e: float = f.p.distance_to(p); if f.veut and e < 13.0: L.append([c.o + f.p + Vector3.UP * 2.05, "", Hud.OR])
		elif f.role in ["videur", "ronde"] and e < 11.0: L.append([c.o + f.p + Vector3.UP * 2.1, "Videur" if e < 6.0 else "", Color("ff5a45")])
	return L
