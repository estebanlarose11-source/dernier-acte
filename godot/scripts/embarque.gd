class_name Embarque
extends Node
## Monter dans un véhicule et en descendre, pour de vrai : on va à la portière, on l'ouvre, on s'assoit, elle se referme. Moins d'une seconde et demie, et la voiture démarre avant que la porte soit fermée.
var jv: JeuVille
var a: Auto
var sens := 0                 # 1 on monte, -1 on descend, 0 rien
var t := 0.0
var cote := 1                 # 1 : portière de gauche, -1 : celle de droite
var apres := Callable()
var _ch := PackedVector3Array()   # le chemin jusqu'à la portière, dans le repère de la voiture
var _lo := 0.0
var _tm := 0.0                # temps de marche
var _k0 := Transform3D.IDENTITY
var _f0 := 72.0
var _y0 := 0.0
var _parti := false           # déjà au volant : la porte se referme
var _vol := 1                 # la place où l'on va : 1 conducteur, -1 passager
const OUVRE := 0.30
const ASSIED := 0.62
const FERME := 0.30
func _init(v: JeuVille) -> void: jv = v; name = "Embarque"
func occupe() -> bool: return sens != 0 and not _parti   # tant que c'est vrai, on ne commande plus ses jambes
func _w() -> float: return Auto.infos(a.modele).get("taille", [a.t().x])[0] / 2.0 if Portes.a(a.modele) else a.t().x / 2.0
func _moto() -> bool: return Auto.POSTE.has(a.modele)
func _B() -> Transform3D: return Transform3D(Basis(Vector3.UP, a.cap), a.position)
static func possible(x: Auto) -> bool: return (Portes.a(x.modele) or Auto.POSTE.has(x.modele)) and not x.renversee and not x.culbute() and not x.en_l_air()
func _debout() -> Vector3:   # où l'on se tient pour ouvrir
	return Vector3(cote * 0.52, 0, float(Auto.POSTE[a.modele].selle.z)) if _moto() else Vector3(cote * (_w() + 0.42), 0, Portes.cadre(a.modele)[1] - 0.16)
func _place() -> Vector3: return Vector3(0, 0, float(Auto.POSTE[a.modele].selle.z) - 0.05) if _moto() else Portes.siege(a.modele, cote)
## monter : place 1 au volant, -1 à côté du conducteur ; f = ce qui se passe une fois assis
func monter(x: Auto, place: int, f: Callable) -> void:
	finir(); a = x; _vol = place; apres = f; var p: Vector3 = _B().affine_inverse() * jv.j.position; cote = 1 if p.x >= 0 else -1
	if place < 0: cote = -1
	elif not _libre(x, cote): cote = -cote
	sens = 1; t = 0; _parti = false; _y0 = jv.j.cap; var d := _debout(); p.y = 0; _ch = PackedVector3Array([p])
	if not _moto():
		var l := _w() + 0.45; var z := a.t().z / 2 + 0.35
		if signf(p.x) != float(cote) and absf(p.x) > 0.3 or absf(p.x) < l - 0.1 and absf(p.z) > z - 0.6:
			var bz: float = z if p.z > 0 else -z
			if signf(p.x) != float(cote): _ch.append(Vector3(p.x if absf(p.x) > l else signf(p.x) * l, 0, bz))
			_ch.append(Vector3(cote * l, 0, bz))
	_ch.append(d); _lo = 0.0
	for i in _ch.size() - 1: _lo += _ch[i].distance_to(_ch[i + 1])
	_tm = clampf(_lo / 4.2, 0.10, 1.1); _camera_part(); jv.armes.ranger()
func descendre(x: Auto, c: int) -> void:   # la voiture est déjà quittée : le corps en sort
	finir(); a = x; cote = c; sens = -1; t = 0; _parti = false; _k0 = jv.camA.global_transform; _f0 = jv.camA.fov; jv.camA.make_current()
func _camera_part() -> void: _k0 = jv.j.cam.global_transform; _f0 = jv.j.cam.fov; jv.camA.global_transform = _k0; jv.camA.fov = _f0; jv.camA.make_current()
func _libre(x: Auto, c: int) -> bool: var B := Transform3D(Basis(Vector3.UP, x.cap), x.position); var o: Vector3 = B * Vector3(0, 1.0, 0); return jv.vie._voit(o, B * Vector3(c * (x.t().x / 2 + 0.7), 1.0, 0))
func finir() -> void:   # tout de suite, quoi qu'il arrive
	if sens == 0: return
	var f := apres; var s := sens; var deja := _parti; sens = 0; _parti = false; apres = Callable()
	if is_instance_valid(a): a.portiere(cote, 0.0)
	if s < 0 or not deja: jv.j.cam.make_current(); jv.sons.cam = jv.j.cam
	if jv.auto != null or jv.passe >= 0: jv.j.corps.visible = false
	if s > 0 and not deja and f.is_valid() and is_instance_valid(a) and jv.etat == "pied": f.call()
func annuler() -> void: apres = Callable(); finir()
func pas(dt: float) -> void:
	if sens == 0: return
	if not is_instance_valid(a) or not a.is_inside_tree(): sens = 0; jv.j.cam.make_current(); jv.sons.cam = jv.j.cam; return
	if not _parti and (jv.etat != "pied" or jv.j.terre > 0): annuler(); return
	if _parti and jv.auto != a and jv.passe < 0: finir(); return
	t += dt * (1.35 if jv.vie.etoiles else 1.0)   # poursuivi, on se dépêche
	if sens > 0: _monte(dt)
	else: _descend(dt)
func _monte(dt: float) -> void:
	var m := _moto(); var ou := 0.0 if m else OUVRE; var u := t - _tm
	if u < 0:   # on marche jusqu'à la portière
		var s := smoothstep(0.0, 1.0, t / _tm) * 0.5 + 0.5 * t / _tm; var l := s * _lo; var p := _ch[0]; var dir := Vector3.ZERO
		for i in _ch.size() - 1:
			var g := _ch[i].distance_to(_ch[i + 1]); if l <= g or i == _ch.size() - 2: p = _ch[i].lerp(_ch[i + 1], clampf(l / maxf(g, 0.001), 0, 1)); dir = _ch[i + 1] - _ch[i]; break
			l -= g
		var yb := a.cap - cote * PI / 2 if _lo - s * _lo < 0.35 or dir.length() < 0.05 else a.cap + atan2(dir.x, dir.z); _y0 = lerp_angle(_y0, yb, 1 - exp(-dt * 13)); _corps(p, _y0, {"an": "idle", "mv": _lo / _tm}, dt); _camera(minf(1, t / 0.6)); return
	if not m and u < ou:   # la main sur la poignée, la porte vient
		if u - dt <= 0:
			jv.sons.jouer("porte", a.position)
			if _vol > 0 and not a.has_meta("vide") and jv.vie.circ.any(func(c): return c.a == a): a.set_meta("vide", 1); jv._chasser(a, -cote)   # le conducteur file de l'autre côté
		var o := smoothstep(0.25, 1.0, u / ou); a.portiere(cote, o); _y0 = lerp_angle(_y0, a.cap - cote * 1.25, 1 - exp(-dt * 13)); _assis(0.0, _debout(), _y0, _main(o), dt); _camera(minf(1, t / 0.6)); return
	var k := clampf((u - ou) / ASSIED, 0, 1)
	if not _parti:
		if not m: a.portiere(cote, 1.0)
		_entre(k, dt); _camera(minf(1, t / 0.6)); if k < 1: return
		_parti = true; var f := apres; apres = Callable(); jv.camL = -cote * 0.72; jv._camD = _dist(); f.call(); jv.camL = -cote * 0.72
		if m or jv.auto != a and jv.passe < 0: sens = 0; _parti = false; return
	var q := (u - ou - ASSIED) / FERME; a.portiere(cote, 1.0 - smoothstep(0.0, 1.0, q))
	if q >= 1: sens = 0; _parti = false; a.portiere(cote, 0.0); jv.j.corps.visible = false; jv.sons.jouer("porte", a.position); return
	_entre(1.0, dt, smoothstep(0.0, 1.0, q) if cote != _vol else 0.0)
func _descend(dt: float) -> void:
	var m := _moto(); var ou := 0.0 if m else 0.22; var fin := ou + 0.60
	if not m and t - dt <= 0: jv.sons.jouer("porte", a.position)
	if t < ou: a.portiere(cote, smoothstep(0.0, 1.0, t / ou)); _entre(1.0, dt); _camera(0.0, true); return
	var k := 1.0 - (t - ou) / 0.60; var w := clampf((t - ou) / 0.55, 0, 1)
	if k > 0: _entre(k, dt); _camera(w, true); return
	var q := (t - fin) / FERME
	if q < 1 and not m: a.portiere(cote, 1.0 - smoothstep(0.0, 1.0, q))
	if not _parti: _parti = true; jv.j.cap = _y0; jv.j.cam.make_current(); jv.sons.cam = jv.j.cam; jv.j._ret = 0.0
	if q >= 1 or m: sens = 0; _parti = false; a.portiere(cote, 0.0); if not m: jv.sons.jouer("porte", a.position)
## assis de 0 (debout dehors) à 1 (au volant)
func _entre(k: float, dt: float, glisse := 0.0) -> void:
	var d := _debout(); var s := _place(); if glisse > 0: s.x = lerpf(s.x, Portes.siege(a.modele, _vol).x, glisse)
	var via := Vector3(lerpf(d.x, s.x, 0.12), 0, s.z - 0.02); var e := smoothstep(0.0, 1.0, k); var p := d.lerp(via, e).lerp(via.lerp(s, e), e)
	_y0 = a.cap - cote * lerpf(1.25, 0.0, smoothstep(0.05, 0.85, k)); _assis(k, p, _y0, {}, dt)
func _main(o: float) -> Dictionary:   # la main suit la poignée quand la porte tourne
	var c := Portes.cadre(a.modele); var h := Portes.poignee(a.modele, cote); var g := Vector3(cote * _w() * 0.88, h.y, c[0]); var v := h - g
	return {"L" if cote > 0 else "R": g + (v.rotated(Vector3.RIGHT, 0.95 * o) if a.modele in Portes.HAUT else v.rotated(Vector3.UP, -1.12 * cote * o)) + Vector3(cote * 0.05, 0, 0)}
func _assis(k: float, p: Vector3, yaw: float, mains: Dictionary, dt: float) -> void:
	var B := _B(); var m := _moto(); var R := Transform3D(Basis(Vector3.UP, yaw), B * p); var Ri := R.affine_inverse(); var h := a.t().y; var P: Dictionary = Auto.POSTE.get(a.modele, {})
	var s0: float = 0.0 if m else clampf(h * 0.24, 0.24, 0.62) + (0.45 if h > 2.0 else 0.0); var bassin: float = (P.selle.y + 0.10) if m else minf(s0 + 0.27, h - 0.72)
	var e := {"an": "embarque", "k": k, "bassin": lerpf(0.96, bassin, smoothstep(0.22, 0.95, k)), "mv": 0.0}
	var D := Transform3D(Basis(Vector3.UP, a.cap - cote * 1.25), _debout()); D.basis = Basis(Vector3.UP, -cote * 1.25); var S := _place(); if k >= 1: S.x = p.x
	for c in ["L", "R"]:
		var x := 1.0 if c == "L" else -1.0; var de: Vector3 = D * Vector3(x * 0.11, 0.09, 0.02 - x * 0.03); var vers: Vector3 = Vector3(x * P.pied.x, P.pied.y, P.pied.z) if m else S + Vector3(x * 0.12, maxf(0.16, s0 - 0.08), 0.56)
		var prem: bool = (c == "R") == (cote > 0); var u := smoothstep(0.0, 1.0, clampf((k - (0.04 if prem else 0.46)) / 0.50, 0, 1)); var y := de.lerp(vers, u); y.y += sin(u * PI) * (0.55 if m and prem else 0.20)
		e["p" + c] = Ri * (B * y)
		var vol: Vector3 = Vector3(x * P.guidon.x, P.guidon.y, P.guidon.z) if m else Vector3(S.x + x * 0.16, s0 + 0.50, Portes.cadre(a.modele)[0] - 0.33)
		var w := smoothstep(0.35, 0.95, k)
		if mains.has(c): e["m" + c] = Ri * (B * mains[c]); e["w" + c] = 1.0
		elif w > 0 and (_vol > 0 or m): e["m" + c] = Ri * (B * vol); e["w" + c] = w
	_corps(p, yaw, e, dt)
func _corps(p: Vector3, yaw: float, e: Dictionary, dt: float) -> void:
	var j: Pieton = jv.j; var q := _B() * p; var bas: bool = e.an != "embarque" or float(e.k) < 0.5; q.y = lerpf(Ville.sol(q.x, q.z), a.position.y, 0.0 if bas else smoothstep(0.5, 1.0, float(e.k)))
	if not _parti and sens > 0: j.position = q; j.y = q.y; j.cap = yaw; j.mv = e.mv
	if j.corps == null: return
	j.corps.visible = true; if j._tete: j._tete = false; j.corps.sq.set_bone_pose_scale(j.corps.os.Head, Vector3.ONE)
	e.merge({"x": q.x, "y": q.y, "z": q.z, "yaw": yaw}); j.corps.vivre(e, dt, false)
func _dist() -> float: return a.t().z * 1.05 + 1.5 - (0.0 if sens > 0 else 0.6)
func _camera(w: float, sort := false) -> void:   # la même place que la caméra de conduite, mais du côté de la porte : on passe de l'une à l'autre sans coupure
	var K: Transform3D; var f := 66.0
	if sort: jv.j.image(0.0001); K = jv.j.cam.global_transform; f = jv.j.cam.fov; jv.j.corps.visible = true
	else:
		var an := a.cap - cote * 0.72 + PI; var c := a.position + Vector3(0, a.t().y * 0.72 + 0.35, 0); var z := c + Vector3(sin(an) * cos(0.16), sin(0.16) + (0.22 if _moto() else 0.12), cos(an) * cos(0.16)) * _dist()
		var q := PhysicsRayQueryParameters3D.create(c, z, 1); var m := a.get_world_3d().direct_space_state.intersect_ray(q); if not m.is_empty(): z = c.lerp(m.position, 0.9)
		z.y = maxf(z.y, Ville.sol(z.x, z.z) + 0.35); K = Transform3D(Basis.IDENTITY, z).looking_at(c + a.avant() * 1.2)
	w = smoothstep(0.0, 1.0, w); jv.camA.global_transform = _k0.interpolate_with(K, w); jv.camA.fov = lerpf(_f0, f, w)
## la portière d'un autre (ami, policier, conducteur) : elle s'ouvre, laisse passer, se referme
static func battre(x: Auto, c := 1, attente := 0.45) -> void:
	if not is_instance_valid(x) or not Portes.a(x.modele) or not x.is_inside_tree() or DisplayServer.get_name() == "headless" or x._po.has(c): return
	var tw := x.create_tween(); tw.tween_method(func(o: float): x.portiere(c, o), 0.01, 1.0, 0.24); tw.tween_interval(attente); tw.tween_method(func(o: float): x.portiere(c, o), 1.0, 0.0, 0.28)
