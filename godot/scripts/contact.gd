class_name Contact extends Node
## On ne passe plus à travers les gens : on se touche, on se pousse, on se bouscule. Vaut partout où il y a du monde à pied (rue, prison, boîtes, magasins, QG).
## Chacun prend sa part du choc : un homme debout recule et chancelle, quelqu'un d'assis ou au travail ne bouge pas et c'est toi qui contournes.
## Les gens s'écartent aussi les uns des autres, et font un pas de côté quand tu arrives sur eux.
const R := 0.50                # à cette distance, les épaules se touchent
const COGNE := 2.4             # en marchant vite ; au-dessus, l'autre chancelle et le dit
const TOMBE := 5.2             # lancé en pleine course, un léger peut tomber
const ANCRES := ["assis", "assis_bas", "assis_sol", "developpe", "traction", "pompes", "kneel", "work", "table", "embarque", "lie", "coiffe", "curls", "epaules"]
var jv: JeuVille
var _dit := 0.0
var _p := Vector3.ZERO
var nb := 0                    # combien de chocs (essais)
func _init(j: JeuVille) -> void: jv = j; name = "Contact"
func pas(dt: float) -> void:
	_dit = maxf(0.0, _dit - dt); _entre_eux(dt); var j: Pieton = jv.j
	if jv.etat != "pied" or j.cloue or j.terre > 0 or jv.emb.occupe() or jv.passe >= 0: _p = j.position; return
	var v := (j.position - _p) / maxf(dt, 0.001); v.y = 0.0; _p = j.position; if v.length() > 9.0: v = Vector3.ZERO
	var fiche := _fiches()
	for n: Perso in get_tree().get_nodes_in_group("perso"):
		if n == j.corps: continue
		var d := n.global_position - j.position; if absf(d.x) > 0.6 or absf(d.z) > 0.6 or absf(d.y) > 1.1 or not n.is_visible_in_tree() or n.etat == "lie" or n.mou: continue
		d.y = 0.0; var l := d.length(); if l >= R: continue
		var u := d / l if l > 0.02 else j.avant(); var f: Dictionary = fiche.get(n, {}); var ancre: bool = n.etat in ANCRES or f.is_empty(); var fort := v.dot(u); var trop := R - l
		j.position -= u * trop * (1.0 if ancre else 0.35); _p = j.position
		if not ancre: _deplacer(n, f, u * trop * 0.65)
		if fort < 0.6: continue
		n.bousculer(u, clampf(fort / 5.0, 0.12, 1.0)); j.velocity *= 0.55 if fort > COGNE else 0.85
		if fort > COGNE and n.get_meta("cogne", 0.0) < Time.get_ticks_msec() * 0.001:
			n.set_meta("cogne", Time.get_ticks_msec() * 0.001 + 2.5); nb += 1; jv.sons.jouer("coup", j.position, -13.0); jv.hud.secousse = maxf(jv.hud.secousse, 0.10 + 0.03 * fort); j.encaisse(0, -1.0, 0.25); _reagir(n, f, u, fort)
## qui tient la place de chacun : la rue (vie.gd), la prison (detenu.gd)
func _fiches() -> Dictionary:
	var F := {}
	if jv.detenu:
		for q in jv.detenu.gars.values(): F[q.n] = q
		for q in jv.detenu.gardes: F[q.n] = q
	elif jv.piece == null:
		for q in jv.vie.gens: F[q.n] = q
		for q in jv.vie.agents: F[q.n] = q
	return F
func _deplacer(n: Perso, f: Dictionary, e: Vector3) -> void:
	if f.is_empty(): return
	var S := n.get_world_3d().direct_space_state; var o := n.global_position + Vector3.UP * 0.8
	if e.length() > 0.004 and S.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + e.normalized() * (0.28 + e.length()), 1)): return   # il est contre un mur
	if jv.detenu: f.x += e.x; f.z += e.z
	n.position += e
func _reagir(n: Perso, f: Dictionary, u: Vector3, x: float) -> void:
	if f.is_empty() or f.get("rage", 0.0) > 0: return
	if jv.detenu:
		if f.has("cles") or f.has("zone"): jv.detenu.T.P.soupcon = minf(100.0, jv.detenu.T.P.soupcon + 3.0); _mot(func(): jv.detenu.bulle(f, ["« Recule. »", "« Pas de contact avec le personnel ! »", "« Encore une fois et c’est le cachot. »"].pick_random())); return
		f.nerf = f.get("nerf", 0.0) + 1.0; var h: String = Taule.GARS.filter(func(q): return q[0] == f.nom)[0][4]; jv.detenu.T.P.tension = minf(100.0, jv.detenu.T.P.tension + 1.5)
		if f.nerf >= {"caïd": 2.0, "nerveux": 3.0}.get(h, 5.0) and x > 3.0: f.nerf = 0.0; jv.detenu.rixe.enrager(f); return
		_mot(func(): jv.detenu.bulle(f, ["« Oh, regarde où tu marches ! »", "« Doucement ! »", "« T’as un problème ? »", "« Pousse-toi. »", "« Refais ça, pour voir. »"].pick_random())); return
	if f.has("f"): return   # un policier qui te court après
	if f.has("ronde"): _mot(func(): jv.bagarre.dire(f, "choc")); return
	if f.has("clan"): _mot(func(): jv.bagarre.dire(f, "choc")); return
	f.choc = 0.8; f.stop = 1.2
	if x > TOMBE and randf() < 0.35: f.terre = 2.2; n.elan = u * 2.2; _mot(func(): jv.bagarre.dire(f, "choc")); return
	if Bagarre.courage(f) > 0.80 and x > 3.6: jv.bagarre.enrager(f)
	else: _mot(func(): jv.bagarre.dire(f, "choc"))
func _mot(f: Callable) -> void: if _dit <= 0.0: _dit = 2.0; f.call()
## entre eux aussi : personne ne marche dans personne
var _i := 0
func _entre_eux(dt: float) -> void:
	if jv.piece and jv.detenu == null: return
	var L: Array = []; var ici: Vector3 = jv.ici() if jv.detenu == null else jv.j.position
	for q in (jv.detenu.gars.values() + jv.detenu.gardes if jv.detenu else jv.vie.gens):
		if q.n.visible and absf(q.n.global_position.x - ici.x) < 22 and absf(q.n.global_position.z - ici.z) < 22 and not q.n.etat in ANCRES and q.get("terre", 0.0) <= 0: L.append(q)
	if L.size() < 2: return
	_i = (_i + 1) % 2; var k := minf(1.0, dt * 14.0)
	for a in range(_i, L.size(), 2):
		var A: Perso = L[a].n; var pa := A.global_position
		for b in L.size():
			if a == b: continue
			var d: Vector3 = L[b].n.global_position - pa; if absf(d.x) > 0.6 or absf(d.z) > 0.6 or absf(d.y) > 1.0: continue
			d.y = 0.0; var l := d.length(); if l > 0.52: continue
			var u := d / l if l > 0.02 else Vector3(1, 0, 0).rotated(Vector3.UP, a); var c := Vector3(-u.z, 0, u.x) * 0.35      # un peu de côté, pour ne pas rester nez à nez
			_deplacer(L[b].n, L[b], (u + c) * (0.52 - l) * 0.5 * k); _deplacer(A, L[a], -(u + c) * (0.52 - l) * 0.5 * k); break
## quelqu'un qui marche droit sur toi fait un pas de côté : vers où glisser
func ecart(p: Vector3, d: Vector3) -> Vector3:
	if jv.etat != "pied": return Vector3.ZERO
	var r: Vector3 = jv.j.position - p; r.y = 0.0; var l := r.length(); if l > 1.9 or l < 0.05 or r.dot(d) < 0.3 * l: return Vector3.ZERO
	var c := Vector3(-d.z, 0, d.x); return c * (-1.0 if r.dot(c) > 0 else 1.0) * (1.0 - l / 1.9) * 1.3
