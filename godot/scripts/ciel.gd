class_name Ciel extends Node
## Les hélicoptères de la ville : où ils attendent, les prendre, l'acheter, la gendarmerie qui poursuit dans les airs, la cour de la prison et les évasions. La façon de voler est dans heli.gd.
## État dans Empire.V().helis : {pris: {lieu: jour du retour}, mien: null ou {p, cap, etat}, fuite: null ou le contrat d'évasion}
const PRIX := 1900000.0
const RETOUR := 2          # jours avant qu'un hélicoptère volé soit remplacé
const OU := {"samu": ["Hôpital Saint-Aubin", "Celui du SAMU, sur le toit. L’escalier de secours est à gauche de l’entrée.", "samu"], "golf": ["Golf de Montrevel", "Celui du président du club, sur la pelouse.", "noir"], "aero": ["Aéroport, petits avions", "Celui de la gendarmerie de l’air. Surveillé.", "gendarme"], "vente": ["Aéroport, petits avions", "Un appareil noir et or, à vendre.", "noir"]}
const PAIE := 85000.0
const GENS := [["Le Grec", "Male_Adult_10"], ["Monsieur Paul", "Male_Adult_18"], ["Dragan", "Male_Adult_04"], ["Falco", "Meshy_Male_Falco"], ["L’Ancien", "Male_Adult_11"]]
var jv: JeuVille
var A := {}                 # lieu -> Auto
var mien: Auto
var bleu: Auto              # la gendarmerie
var _vu := false; var _der := Vector3.ZERO; var _tir := 3.0; var _attente := 0.0; var _lum: SpotLight3D
var _mirador := 0.0; var _cour := false
var _t := 0.0
var copie: Node3D           # vu depuis la cour, quand on est détenu
var _copie_i := -1; var _cy := 60.0
var evade: Perso            # l'homme du contrat, qui court vers nous
var _ligne := 0.0
func _init(v: JeuVille) -> void: jv = v; name = "Ciel"
static func E() -> Dictionary:
	var V: Dictionary = Empire.V(); if not V.get("helis") is Dictionary: V.helis = {}
	V.helis.merge({"pris": {}, "mien": null, "fuite": null}); return V.helis
static func ou(k: String) -> Array:   # [place, cap]
	match k:
		"samu": return [Services.centre("hopital") + Vector3(-20, 19.42, -9), 0.6]
		"golf": return _plat("golf", Golf.centre(), 46.0, 120.0)
		"aero": var p := Aeroport.monde(612, 0, -322); return [Vector3(p.x, Aeroport.hauteur(p.x, p.z), p.z), 0.4]
	var q := Aeroport.monde(590, 0, -350); return [Vector3(q.x, Aeroport.hauteur(q.x, q.z), q.z), 0.4]
static var _pl := {}
## la place la plus plate autour d'un point : sans arbre, sans pente, sans eau
static func _plat(k: String, c: Vector3, r0: float, r1: float) -> Array:
	if _pl.has(k): return _pl[k]
	var b := [c, 0.0]; var m := 1e9; var r := r0
	while r < r1:
		for i in 28:
			var a := i * TAU / 28; var p := c + Vector3(sin(a), 0, cos(a)) * r; var y := Dehors.terrain(p.x, p.z); var e := r * 0.004
			if Golf.eau(p.x, p.z) or Golf.sorte(p.x, p.z) > Golf.ALLEE or Dehors.route(p.x, p.z, 14.0): continue
			for q in 12: var u := p + Vector3(sin(q * TAU / 12), 0, cos(q * TAU / 12)) * (3.5 if q % 2 else 7.5); e += absf(Dehors.terrain(u.x, u.z) - y); if Dehors.tronc(u.x, u.z, 3.5) != Vector2.ZERO or Golf.sorte(u.x, u.z) > Golf.ALLEE: e += 50.0
			if e < m: m = e; b = [Vector3(p.x, y, p.z), a]
		r += 8.0
	_pl[k] = b; return b
static func la(k: String) -> bool:   # est-il à sa place aujourd'hui ?
	if k == "vente": return E().mien == null
	return int(Empire.V().jour) >= int(E().pris.get(k, -99))
func autos() -> Array: return (A.values() + [mien]).filter(func(a): return is_instance_valid(a) and a != jv.auto)
func a_envoyer() -> Array: return ([bleu] if is_instance_valid(bleu) else []) + ([mien] if is_instance_valid(mien) and mien != jv.auto else [])
func _poser(robe: String, p: Vector3, cap: float) -> Auto:
	var a := Auto.new("helico", null if robe == "samu" else Color(Heli.ROBES[robe])); jv.add_child(a); a.poser(p, cap); a.vol.pose = true; return a
func _peupler() -> void:
	for k in OU:
		var q := ou(k); var d := jv.vie.dist(q[0]); var a: Auto = A.get(k) if is_instance_valid(A.get(k)) else null
		if a == jv.auto and a: continue
		if a == null and d < 1100.0 and la(k): A[k] = _poser(OU[k][2], q[0], q[1]); A[k].set_meta("heli", k)
		elif a and (d > 1250.0 or not la(k)): a.queue_free(); A.erase(k)
	var m = E().mien
	if m != null and not is_instance_valid(mien): mien = _poser("noir", Vector3(m.p[0], m.p[1], m.p[2]), m.cap); mien.etat = float(m.etat); mien.volee = true
func voler_un(a: Auto) -> void:   # on vient d'en prendre un qui n'est pas à nous
	if not a.has_meta("heli"): return
	var k: String = a.get_meta("heli"); a.remove_meta("heli"); A.erase(k); E().pris[k] = int(jv.V.jour) + RETOUR; jv.coop.dit("ciel", ["pris", k]); jv.laissees.erase(a); jv.laissees.append(a)
	jv.vie.chercher(3 if k == "aero" else 2); jv.chauffe(6.0)
func acheter() -> bool:
	if E().mien != null or not Empire.payer(PRIX, false): return false
	var q := ou("vente"); if is_instance_valid(A.get("vente")): A.vente.queue_free()
	A.erase("vente"); E().mien = {"p": [q[0].x, q[0].y, q[0].z], "cap": q[1], "etat": 1.0}; _peupler(); jv.hud.carte("À toi", "L’hélicoptère noir et or", "Il t’attend où tu le poses. Le téléphone te dit où"); jv.sons.jouer("billets"); jv.garder(); return true
func recu(_i: int, a: Array) -> void:
	if a.size() > 1 and a[0] == "engin": jv.engins.recu(int(a[1])); return
	if a.size() > 1 and a[0] == "pris" and OU.has(str(a[1])): E().pris[str(a[1])] = int(jv.V.jour) + RETOUR

func pas(dt: float) -> void:
	if jv.detenu: _dedans(dt); return
	if copie: copie = null; _copie_i = -1
	if jv.piece: jv.sons.boucle("helico", 0.0, null, dt); return
	_t -= dt; if _t <= 0: _t = 0.7; _peupler()
	for a in autos(): Heli.laisser(a, dt)
	for a in jv.laissees: if is_instance_valid(a) and a.vol and a != jv.auto: Heli.laisser(a, dt)
	var v: Auto = jv.auto if jv.auto and jv.auto.vol else null
	if v: _pilote(v, dt)
	elif _cour: _cour = false
	_gendarmes(dt); _contrat(v, dt); _bruit(dt); jv.engins.bruit(dt)
func _bruit(dt: float) -> void:
	var b: Auto = null; var m := 420.0
	for a in [jv.auto, bleu] + autos() + jv.laissees + jv.coop.autos_amis(): if is_instance_valid(a) and a and a.vol and not a.vol.has("ailes") and a.vol.rpm > 0.05: var e: float = a.position.distance_to(jv.ici()); if e < m: m = e; b = a
	jv.sons.boucle("helico", 0.55 * b.vol.rpm * (1.0 if b != jv.auto else 0.7) if b else 0.0, b.position if b else jv.ici(), dt); if b and jv.sons.L.has("helico"): jv.sons.L.helico[0].pitch_scale = lerpf(0.5, 1.0, b.vol.rpm)
	if b and b.vol.rpm > 0.8 and m < 60.0:   # la poussière que soulèvent les pales
		var h: float = b.position.y - Ville.sol(b.position.x, b.position.z)
		if h < 7.0: for i in 2: var a := randf() * TAU; var d := Vector3(sin(a), 0, cos(a)); jv.armes.fumee.add(b.position - Vector3(0, h - 0.15, 0) + d * randf_range(2.0, 5.0), d * randf_range(5.0, 9.0) + Vector3(0, randf_range(0.2, 1.0), 0), randf_range(0.5, 1.0), randf_range(0.25, 0.6), Color(0.62, 0.58, 0.50, 0.16))
func _pilote(a: Auto, dt: float) -> void:
	if not jv.robot: a.vol.bas = Touches.tient(KEY_SHIFT) or Touches.tient(KEY_CTRL) or Input.is_joy_button_pressed(0, JOY_BUTTON_B)
	if a == mien: var p := a.position; E().mien = {"p": [p.x, p.y if a.vol.pose else Heli.sol(p), p.z], "cap": a.cap, "etat": a.etat}
	if a.etat < 0.35 and (randf() < 0.5): jv.armes.fumee.add(a.position + Vector3(0, 3.0, 0) - a.avant() * 1.2, Vector3(randf_range(-0.5, 0.5), 1.5, randf_range(-0.5, 0.5)), 1.2, randf_range(0.4, 0.9), Color(0.08, 0.08, 0.08, 0.4))
	if a.etat <= 0.0 and (a.vol.h < 1.5 or a.vol.get("fini", false)): _ecraser(a); return
	_miradors(a, dt)
func _ecraser(a: Auto) -> void:
	var p := a.position + Vector3.UP; jv.fourgon.boum_vu(p); jv.coop.dit("boum", [p]); jv.sons.jouer("boum", null, 3); jv.hud.secousse = 1.0; jv._descendre(); jv.laissees.erase(a)
	if a == mien: mien = null; E().mien = null; jv.dire("Ton hélicoptère est en miettes", "bad")
	a.queue_free(); if E().fuite != null and E().fuite.etat == "bord": E().fuite = null; jv.dire("Le contrat est tombé avec l’hélicoptère", "bad")
	jv.blesser(400.0)
## posé trop haut pour descendre à pied ?
func peut_descendre(a: Auto) -> bool:
	if not a.vol.pose: jv.dire("Pose-toi d’abord", "aide"); return false
	if a.vol.has("ailes"):
		if absf(a.vol.v) > 3.0: jv.dire("Freine d’abord avec S", "aide"); return false
		return true
	if a.position.y - Ville.sol(a.position.x, a.position.z) > 1.2: jv.dire("Pas ici : tu es sur un toit", "aide"); return false
	return true

# ───── la prison vue du ciel
static func dans_cour(g: Geole, p: Vector3) -> bool: var q: Vector3 = Basis(Vector3.UP, PI / 2) * (p - g.o); return absf(q.x) < Geole.X and absf(q.z) < Geole.Z
func _miradors(a: Auto, dt: float) -> void:
	var h: float = a.position.y - jv.geole.o.y; if not dans_cour(jv.geole, a.position) or h > 55.0: _mirador = 0.0; _cour = false; return
	if _mirador == 0.0: jv.vie.chercher(3); jv.sons.jouer("sting"); jv.dire("« Hélicoptère au-dessus de la cour ! » Les miradors tirent, fais vite", "bad")
	_mirador += dt; if fmod(_mirador, 1.5) < dt: jv.sons.jouer("tir_sniper", a.position + Vector3(20, 0, 0)); if randf() < 0.5: a.etat = maxf(0.05, a.etat - 0.035); jv.hud.secousse = 0.35; jv.sons.jouer("tole", null, -4)
	if a.vol.pose and h < 2.0 and not _cour:
		_cour = true
		if not Complice.promenade(): jv.dire("La cour est vide : la promenade, c’est 9 h à 11 h 30 et 14 h à 18 h", "aide")
		elif jv.complice.dedans(): jv.hud.carte("Dans la cour", "Il court vers toi", "Tiens bon. Décolle dès qu’il est à bord")
## chez le détenu : l'hélicoptère de l'ami descend dans la cour
func _dedans(dt: float) -> void:
	var P: Prison = jv.detenu.P; var q := {}
	for i in jv.coop.A: var f: Dictionary = jv.coop.F.get(jv.coop.A[i].auto, {}); if f and f.auto and is_instance_valid(f.n) and f.n.vol and dans_cour(jv.geole, f.n.position) and f.n.position.y - jv.geole.o.y < 60.0: q = f; _copie_i = i
	if q.is_empty():
		if copie: _cy += dt * 12.0; copie.position.y = _cy; if _cy > 60.0: copie.queue_free(); copie = null; _copie_i = -1
		jv.sons.boucle("helico", 0.0, null, dt); return
	if copie == null:
		copie = Heli.modele(q.n.vol.robe); P.add_child(copie); _cy = 60.0
		if jv.detenu.en_cour(): jv.hud.carte("Un hélicoptère !", "%s vient te chercher" % jv.coop.nom(_copie_i), "Cours vers le terrain de foot")
		else: jv.hud.carte("Un hélicoptère !", "%s est au-dessus de la cour" % jv.coop.nom(_copie_i), "Sors dans la cour, vite" if jv.detenu.T.cour_ouverte() else "Mais la cour est fermée à cette heure")
	_cy = lerpf(_cy, maxf(0.0, q.n.position.y - jv.geole.o.y - 0.1), 1 - exp(-dt * 4.0)); copie.position = Vector3(12.0, _cy, 70.5); copie.rotation = Vector3(q.n.caisse.rotation.x, q.n.cap, q.n.caisse.rotation.z)
	Heli.pales(copie.find_child("rotor", true, false), copie.find_child("anti", true, false), copie.find_child("disque", true, false), 1.0, dt); jv.sons.boucle("helico", 0.6, P.o + copie.position, dt)
	if _cy < 8.0:
		for i in 2: var a := randf() * TAU; var d := Vector3(sin(a), 0, cos(a)); jv.armes.fumee.add(P.o + Vector3(12, 0.15, 70.5) + d * randf_range(2.0, 5.0), d * randf_range(5.0, 9.0) + Vector3(0, 0.5, 0), 0.8, randf_range(0.25, 0.6), Color(0.62, 0.58, 0.50, 0.16))
		for g in jv.detenu.gars.values():
			var e := Vector2(g.x - 12.0, g.z - 70.5); if e.length() > 7.5: continue
			e = e.normalized() if e.length() > 0.1 else Vector2(0, -1)
			g.x += e.x * dt * 4.0; g.z += e.y * dt * 4.0; g.yaw = atan2(-e.x, -e.y)
func actions_dedans(q: Vector3, L: Array) -> void:
	if copie and _cy < 1.6 and Vector2(q.x - 12.0, q.z - 70.5).length() < 4.6: L.append(JeuVille._a("heli", "Monter dans l’hélicoptère !", -2.0, 0.5, embarquer))
func embarquer() -> void:
	var i := _copie_i; if i < 0 or jv.coop.auto_de(i) == null: return
	var V: Dictionary = jv.V; Empire.sale(V.prison.argent); V.casier = int(V.casier) + 1; V.prison = null; jv.coop.envoyer(i, "ciel", ["bord"])
	jv.noir(func(): jv.detenu.queue_free(); jv.detenu = null; copie = null; jv._dehors(jv.geole.porte()); jv.habit(); jv.vie.chercher(4); jv.embarquer(i); jv.hud.carte("Évadé par les airs", "Merci %s" % jv.coop.nom(i), "Maintenant, il faut les semer"); Progression.gain("fuite", "", 1.0); jv.garder(), 0.4)

# ───── la gendarmerie de l'air
func _cible() -> bool: return jv.vie.etoiles >= 4 or jv.vie.etoiles >= 2 and jv.auto != null and not jv.auto.vol.is_empty() and jv.auto.vol.h > 6.0
func _gendarmes(dt: float) -> void:
	_vu = false; var moi := jv.ici()
	if not is_instance_valid(bleu):
		if jv.passe >= 0 or not _cible(): _attente = 0.0; return
		_attente += dt; if _attente < 7.0: return
		var a := randf() * TAU; var p := moi + Vector3(sin(a), 0, cos(a)) * 380.0; bleu = Auto.new("helico", Color(Heli.ROBES.gendarme)); jv.add_child(bleu); bleu.collision_layer = 0; bleu.poser(Vector3(p.x, maxf(moi.y, Heli.sol(p)) + 70.0, p.z), a + PI); bleu.vol.lance = true; bleu.vol.rpm = 1.0; _der = moi; _tir = 4.0; _attente = 0.0
		_lum = SpotLight3D.new(); _lum.light_color = Color(0.92, 0.96, 1.0); _lum.spot_range = 190.0; _lum.spot_angle = 5.0; _lum.light_energy = 0.0; _lum.position = Vector3(0, 0.3, 2.6); bleu.add_child(_lum)
		jv.sons.jouer("radio"); jv.dire("L’hélicoptère de la gendarmerie arrive. Vole bas, derrière les immeubles ou la montagne", "bad"); return
	var e := bleu.position.distance_to(moi); var fini := jv.vie.etoiles == 0 or jv.passe >= 0
	if fini:   # il rentre
		bleu.vol.fin = float(bleu.vol.get("fin", 0.0)) + dt; _aller(bleu.position + bleu.avant() * 200.0 + Vector3.UP * 30.0, dt); _lum.light_energy = 0.0; if bleu.vol.fin > 9.0: bleu.queue_free(); bleu = null
		return
	bleu.vol.fin = 0.0; _vu = e < 260.0 and jv.vie._voit(bleu.position + Vector3(0, 0.6, 0) + bleu.avant() * 3.0, moi + Vector3.UP * 1.6); if _vu: _der = moi
	var r := bleu.position - _der; r.y = 0; r = r.normalized() * 48.0 if r.length() > 1.0 else Vector3(48, 0, 0); var h: float = maxf(_der.y + 16.0, Heli.sol(_der) + (46.0 if Dehors.dedans(_der.x, _der.z) else 26.0)); _aller(Vector3(_der.x + r.x, h, _der.z + r.z), dt)
	_lum.light_energy = 60.0 * jv.ville.nuit; if _lum.light_energy > 1.0 and _lum.global_position.distance_to(_der) > 2.0: _lum.look_at(_der, Vector3.UP)
	if _vu and jv.vie.etoiles >= 4 and e < 150.0 and jv.auto:
		_tir -= dt; if _tir <= 0:
			_tir = randf_range(1.8, 3.0); jv.sons.jouer("tir_sniper", bleu.position)
			if randf() < clampf(0.62 - jv.auto.vit.length() * 0.010, 0.12, 0.55): jv.auto.etat = maxf(0.06, jv.auto.etat - 0.05); jv.sons.jouer("tole", null, -3); jv.hud.secousse = 0.4
func _aller(b: Vector3, dt: float) -> void:
	var d := b - bleu.position; var v: float = bleu.vol.get("v", 20.0); var pl := Vector2(d.x, d.z); var vm := clampf(pl.length() * 0.5, 0.0, 39.0); v = move_toward(v, vm, dt * 9.0); bleu.vol.v = v
	var regard := atan2(d.x, d.z) if pl.length() > 25.0 else atan2(_der.x - bleu.position.x, _der.z - bleu.position.z); var c := bleu.cap + clampf(wrapf(regard - bleu.cap, -PI, PI), -0.9 * dt, 0.9 * dt); var u := pl.normalized() * v * dt; var p := bleu.position + Vector3(u.x, clampf(d.y, -9.0 * dt, 11.0 * dt), u.y); p.y = maxf(p.y, Heli.sol(p) + 14.0)
	Heli.suivre(bleu, p, wrapf(c, -PI, PI), v, dt)
func voit() -> bool: return _vu and is_instance_valid(bleu)

# ───── le contrat : faire sortir quelqu'un qui paie bien
static func rdv() -> Vector3: var s: Array = Dehors.D.sites.piste; return Vector3(s[0], s[1], s[2])
func prendre() -> bool:
	if E().fuite != null: return false
	var q: Array = GENS[randi() % GENS.size()]; E().fuite = {"n": q[0], "m": q[1], "etat": "dedans", "jour": int(jv.V.jour)}; jv.garder(); return true
func _contrat(a: Auto, dt: float) -> void:
	var f = E().fuite
	if f == null or a == null or f.etat == "dedans" and not (_cour and a.vol.pose and Complice.promenade()):
		if evade: evade.queue_free(); evade = null
		return
	if f.etat == "dedans":
		var g := jv.geole; var but: Vector3 = Basis(Vector3.UP, PI / 2) * (a.position - g.o)
		if evade == null: evade = Perso.new(f.m); evade.equiper(null); jv.add_child(evade); var s := signf(but.x) if but.x != 0 else 1.0; evade.position = g.monde(Vector3(s * 8.4, 0, clampf(but.z - 12.0, 2.0, 40.0))); jv.dire("%s court vers toi ! Ne décolle pas" % f.n, "or")
		var d := a.position - evade.position; d.y = 0
		if d.length() < 1.9: evade.queue_free(); evade = null; f.etat = "bord"; Antenne.fait("evasion"); jv.sons.jouer("porte"); jv.vie.chercher(4); jv.guide.aller(rdv(), "La piste : dépose %s" % f.n); jv.hud.carte("À bord", f.n, "Sème-les, puis dépose-le sur la piste, à la campagne"); jv.garder(); return
		d = d.normalized(); var p := evade.position + d * 5.2 * dt; evade.vivre({"x": p.x, "y": g.o.y, "z": p.z, "yaw": atan2(d.x, d.z), "an": "", "mv": 5.2}, dt, false); evade.position = Vector3(p.x, g.o.y, p.z); return
	if a.vol.pose and Vector2(a.position.x - rdv().x, a.position.z - rdv().z).length() < 70.0:
		if jv.vie.etoiles > 0:
			if _ligne <= 0.0: _ligne = 8.0; jv.dire("Pas avec la police derrière ! Sème-la d’abord", "bad")
		else: E().fuite = null; Empire.sale(PAIE); Progression.gain("fuite", "", 1.0); jv.sons.jouer("billets"); jv.hud.carte("Livré", "%s est libre" % f.n, "Il te devait %s : c’est payé" % Campagne.eur(PAIE)); jv.gps = null; jv.garder()
	_ligne -= dt
func ligne() -> String:   # ce qu'il y a à faire, pour le panneau « Activité »
	var f = E().fuite; if f == null: return ""
	return "Dépose %s sur la piste" % f.n if f.etat == "bord" else "Fais sortir %s : pose un hélicoptère dans la cour de la prison, pendant la promenade" % f.n

# ───── à pied
func porte_toit() -> Vector3: return Services.centre("hopital") + Vector3(-29.0, 0.13, 3.0)
func actions(p: Vector3, L: Array) -> void:
	var d := porte_toit().distance_to(p)
	if d < 2.2:
		if la("samu"): L.append(JeuVille._a("toit", "Monter sur le toit et prendre l’hélicoptère", d, 1.6, _prendre_toit))
		else: L.append(JeuVille._a("toit", "Le toit est vide : il sera remplacé dans %d j" % maxi(1, int(E().pris.samu) - int(jv.V.jour)), d, 0.3, func(): jv.dire("Essaie le golf ou l’aéroport", "aide")))
	if E().mien == null: var e: float = ou("vente")[0].distance_to(p); if e < 7.0: L.append(JeuVille._a("heli_achat", "Acheter l’hélicoptère : %s" % Campagne.eur(PRIX), e - 5.0, 0.8, func(): if not acheter(): jv.dire("Il te faut %s" % Campagne.eur(PRIX), "bad")))
func _prendre_toit() -> void:
	_peupler(); var a: Auto = A.get("samu"); if a: jv.noir(func(): jv.monter(a))
func reperes() -> Array:
	var L := []; for k in ["samu", "golf", "aero"]: if la(k): L.append([ou(k)[0], "h", Color("7fd0ff"), "Hélicoptère, " + OU[k][0], "h_" + k])
	var pe := Aeroport.monde(692, 0, -365); L.append([pe, "✈", Color("7fd0ff"), "Petits avions à prendre", "h_petits"]); var ta := Aeroport.monde(19, 0, -393); L.append([ta, "✈", Color("7fd0ff"), "Avions de ligne à prendre", "h_ligne"])
	if E().mien != null: L.append([Vector3(E().mien.p[0], 0, E().mien.p[2]), "h", Color("e0b040"), "Ton hélicoptère", "h_mien"])
	return L
