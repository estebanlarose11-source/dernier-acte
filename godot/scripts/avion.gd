class_name Avion extends RefCounted
## Les avions : une « Auto » comme une autre, avec des ailes. Rouler, décoller, voler, se poser, s'écraser. Où on les trouve : engins.gd.
## Z : pousser les gaz, S : les réduire et freiner (reculer à l'arrêt), Q et D : tourner, Espace : lever le nez, Maj : le baisser.
## vs : vitesse de décollage ; vm : la plus haute ; ac : poussée ; vire : virage ; f : fuselage (largeur, hauteur, longueur) et sa hauteur au-dessus du sol ; h : hélices [place, rayon]
const E := {
	"petit": {"vs": 17.0, "vm": 58.0, "ac": 5.2, "vire": 0.95, "f": Vector3(1.3, 1.5, 7.4), "y": 0.7, "h": [[Vector3(0, 1.25, 4.05), 0.95]]},
	"coucou": {"vs": 15.0, "vm": 50.0, "ac": 4.8, "vire": 1.0, "f": Vector3(1.2, 1.5, 7.0), "y": 0.6, "h": [[Vector3(0, 1.25, 3.72), 0.95]]},
	"turbo": {"vs": 27.0, "vm": 82.0, "ac": 6.0, "vire": 0.72, "f": Vector3(2.8, 2.8, 24.0), "y": 0.9, "h": []},
	"jet": {"vs": 33.0, "vm": 118.0, "ac": 9.0, "vire": 0.80, "f": Vector3(2.4, 2.4, 16.5), "y": 0.8, "h": []},
	"avion": {"vs": 38.0, "vm": 104.0, "ac": 6.4, "vire": 0.55, "f": Vector3(3.8, 4.0, 35.0), "y": 1.6, "h": []},
	"cargo": {"vs": 41.0, "vm": 96.0, "ac": 5.4, "vire": 0.44, "f": Vector3(5.4, 5.4, 42.0), "y": 1.8, "h": []}}
const PLAFOND := 750.0
const BORDS := [-3300.0, 6800.0, -2950.0, 2500.0]     # au-delà, plus de carte : l'avion fait demi-tour tout seul
static func batir(a: Auto) -> void:
	var q: Dictionary = E[a.modele]; a.vol = {"ailes": true, "rpm": 0.0, "pose": true, "bas": false, "h": 0.0, "v": 0.0, "vy": 0.0, "p": 0.0, "r": 0.0, "th": 0.0, "incl": Vector2.ZERO, "helices": [], "feux": []}
	if Heli._disque == null: Heli.modele("noir").free()
	for h in q.h:
		var d := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = h[1]; c.bottom_radius = h[1]; c.height = 0.01; c.radial_segments = 32; c.rings = 1; c.cap_bottom = false; d.mesh = c; d.material_override = Heli._disque; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.position = h[0]; d.rotation.x = PI / 2; d.visible = false; a.caisse.add_child(d)
		var pa := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(h[1] * 2.0, 0.13, 0.05); pa.mesh = b; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.06, 0.06, 0.07); m.roughness = 0.4; pa.material_override = m; pa.position = h[0]; pa.visible = a.modele == "coucou"; a.caisse.add_child(pa); a.vol.helices.append([pa, d])
	var t := a.t(); for z in [[Vector3(t.x * 0.49, t.y * 0.30, 0), Color(1, 0.08, 0.05)], [Vector3(-t.x * 0.49, t.y * 0.30, 0), Color(0.1, 1.0, 0.25)], [Vector3(0, t.y * 0.2, 0), Color(1, 0.1, 0.05)]]: var l := OmniLight3D.new(); l.light_color = z[1]; l.omni_range = 9.0; l.light_energy = 0.0; l.position = z[0]; a.caisse.add_child(l); a.vol.feux.append(l)
static func tourner(a: Auto, dt: float) -> void:
	var v := a.vol; var o: bool = v.get("moteur", false); v.rpm = move_toward(v.rpm, 1.0 if o else 0.0, dt / (1.6 if o else 4.0)); v.t = float(v.get("t", 0.0)) + dt
	for i in v.feux.size(): v.feux[i].light_energy = 0.0 if not o else (1.4 if i < 2 else (3.0 if fmod(v.t, 1.3) < 0.08 else 0.0))
	for h in v.helices: h[0].rotate_z(v.rpm * v.rpm * 34.0 * dt); h[1].visible = v.rpm > 0.4; h[0].visible = v.rpm < 0.9 and (a.modele == "coucou" or v.rpm > 0.02); if h[1].visible: h[1].set_instance_shader_parameter("force", smoothstep(0.4, 0.95, v.rpm))
static func _niveau(p: Vector3) -> float: return maxf(-1.2, Heli.sol(p)) if Dehors.mouille(p.x, p.z) else Heli.sol(p)
static func voler(a: Auto, dt: float) -> void:
	var v := a.vol; var q: Dictionary = E[a.modele]; var vs: float = q.vs; var vm: float = q.vm * (0.7 + 0.3 * a.etat); v.moteur = a.etat > 0.0; var s := _niveau(a.position); v.h = a.position.y - s; var pret: bool = v.rpm > 0.9
	var haut := (1.0 if a.frein_main else 0.0) - (1.0 if v.bas else 0.0); var vol_ := a.volant; var vv: float = v.v
	var hors := a.position.x < BORDS[0] or a.position.x > BORDS[1] or a.position.z < BORDS[2] or a.position.z > BORDS[3]; v.hors = hors
	if v.pose:
		v.th = move_toward(v.th, 1.0 if a.gaz > 0.05 and pret else 0.0, dt * 0.9); var ac: float = v.th * q.ac * (1.0 - pow(clampf(vv / vm, 0, 1), 2.0)); var dur := 0.45 if Aeroport.dans(a.position.x, a.position.z) or Dehors.dedans(a.position.x, a.position.z) or _piste(a.position) or Dehors.route(a.position.x, a.position.z, 9.0) else 2.2
		if a.frein > 0.05: ac = -8.0 if vv > 0.4 else (-1.6 if vv > -4.0 else 0.0)
		vv += ac * dt; if a.gaz <= 0.05 and a.frein <= 0.05: vv = move_toward(vv, 0.0, 1.4 * dt)
		vv = move_toward(vv, 0.0, dur * dt * clampf(absf(vv) / 6.0, 0.0, 1.0)); a.cap += vol_ * clampf(vv / 4.0, -1, 1) * lerpf(0.62, 0.10, clampf(vv / vs, 0, 1)) * dt
		var but := 0.0; if haut > 0 and vv > vs * 0.82: but = 0.17
		v.p = move_toward(v.p, but, dt * 0.28); v.r = lerpf(v.r, 0.0, 1 - exp(-dt * 6)); v.vy = 0.0
		if vv > vs and v.p > 0.06: v.pose = false; v.vy = 1.2; a.position.y += 0.06
	else:
		if hors: var c := atan2(1700.0 - a.position.x, -200.0 - a.position.z); vol_ = clampf(wrapf(c - a.cap, -PI, PI) * 2.0, -1, 1)
		v.th = clampf(v.th + (0.7 if a.gaz > 0.05 else 0.0) * dt - (0.8 if a.frein > 0.05 else 0.0) * dt, 0.0, 1.0); var mou := clampf(vv / vs, 0.25, 1.0)
		if haut != 0.0: v.p = clampf(v.p + haut * 0.62 * mou * dt, -0.75, 0.62)
		else: v.p = lerpf(v.p, 0.0, 1 - exp(-dt * 0.8))
		if vv < vs * 0.80: v.p = maxf(-0.55, v.p - (1.0 - vv / vs) * 1.9 * dt)   # il décroche : le nez tombe
		if a.position.y > s + PLAFOND: v.p = minf(v.p, 0.0)
		v.r = lerpf(v.r, vol_ * lerpf(0.55, 1.02, mou), 1 - exp(-dt * 2.4)); a.cap += v.r * q.vire * lerpf(1.0, 0.62, clampf(vv / vm, 0, 1)) * dt
		vv += (v.th * q.ac * (1.0 - pow(clampf(vv / vm, 0, 1.3), 2.0)) - 5.0 * sin(v.p) - (1.0 - v.th) * vv * 0.030 - (4.0 if a.frein > 0.05 else 0.0) * clampf(vv / vs - 0.7, 0, 1)) * dt; vv = clampf(vv, 4.0, vm * 1.35)
		if a.etat <= 0.0: v.p = maxf(-0.9, v.p - 0.6 * dt); a.cap += 0.8 * dt
		var chute := maxf(0.0, vs * 0.90 - vv) * 0.9; v.vy = lerpf(v.vy, vv * sin(v.p) - chute, 1 - exp(-dt * 3.2))
	v.v = vv; var f := Vector2(sin(a.cap), cos(a.cap)); a.vit = f * vv * cos(v.p); a.regime = v.th; var vy: float = v.vy; var av := a.vit
	if v.pose: a.position.y = lerpf(a.position.y, s, 1 - exp(-dt * 18.0))
	a.velocity = Vector3(a.vit.x, vy, a.vit.y); a.move_and_slide()
	for i in a.get_slide_collision_count():
		var k := a.get_slide_collision(i); var n := k.get_normal(); if n.y > 0.7 and vy > -6.0 and vy <= 0.05: v.vy = 0.0; v.pose = true; continue
		var F := maxf(0.0, -Vector3(av.x, vy, av.y).dot(n)); if F > 1.5: _choc(a, k.get_position(), F)
		v.v *= 0.35 if F > 3.0 else 0.92; break
	if absf(v.v) > 11.0: _ailes(a, q)
	s = _niveau(a.position)
	if not v.pose and a.position.y <= s + 0.03 and vy <= 0.0:
		a.position.y = s; var mou := Dehors.mouille(a.position.x, a.position.z); var dur := maxf(0.0, -vy - 5.0) * 2.0 + maxf(0.0, absf(v.r) - 0.40) * 26.0 + maxf(0.0, -v.p - 0.20) * 40.0
		if dur > 0.0 or mou: _choc(a, a.position, dur + (30.0 if mou and vv > 12.0 else 0.0))
		elif vy < -0.6: a.choc.emit(1.2, null)
		v.pose = true; v.vy = 0.0; v.p = maxf(0.0, v.p)
	elif v.pose and a.position.y < s - 0.05:
		if s - a.position.y > 0.9 and absf(vv) > 18.0: _choc(a, a.position + Vector3(f.x, 0.5, f.y), absf(vv) * 0.5)   # un talus à pleine vitesse
		a.position.y = s
	var pe := 0.0; if v.pose: var l := a.t().z * 0.3; pe = atan2(_niveau(a.position + Vector3(f.x, 0, f.y) * l) - _niveau(a.position - Vector3(f.x, 0, f.y) * l), l * 2.0)
	v.incl = Vector2(-v.p - pe, -v.r); a.y = a.position.y; a.rotation = Vector3(0, a.cap, 0); a.caisse.rotation = Vector3(v.incl.x, 0, v.incl.y)
static func _piste(p: Vector3) -> bool: var s: Array = Dehors.D.sites.piste; return absf(p.x - s[0]) < 265.0 and absf(p.z - s[2]) < 12.0
static func _ailes(a: Auto, q: Dictionary) -> void:   # le bout des ailes contre un mur
	var c := a.position + Vector3(0, q.y + q.f.y * 0.4, 0); var d := a.caisse.global_basis.x * a.t().x * 0.48; var w := a.get_world_3d().direct_space_state
	for s in [-1.0, 1.0]: var m := w.intersect_ray(PhysicsRayQueryParameters3D.create(c, c + d * s, 1)); if not m.is_empty() and absf(m.normal.y) < 0.6: _choc(a, m.position, absf(a.vol.v) * 0.8); a.vol.v *= 0.5; a.cap -= s * 0.12; return
static func _choc(a: Auto, p: Vector3, F: float) -> void:
	if a.vol.get("choc", 0) > Time.get_ticks_msec(): return
	a.vol.choc = Time.get_ticks_msec() + 350; a.etat = maxf(0.0, a.etat - maxf(0.0, F - 2.5) * 0.045); if F > 3.0: a.choc.emit(F * 0.6, null)
	if F > 24.0: a.etat = 0.0
	if a.etat <= 0.0: a.vol.fini = true
static func suivre(a: Auto, p: Vector3, c: float, v: float, dt: float) -> void:   # celui d'un ami
	var q := a.vol; q.h = p.y - _niveau(p); q.pose = q.h < 0.4; q.moteur = not q.pose or v > 0.6; var w := wrapf(c - a.cap, -PI, PI) / maxf(dt, 0.001); var vy := (p.y - a.position.y) / maxf(dt, 0.001); q.v = v; q.p = lerpf(q.p, 0.0 if q.pose else clampf(atan2(vy, maxf(v, 8.0)), -0.7, 0.6), 1 - exp(-dt * 3)); q.r = lerpf(q.r, 0.0 if q.pose else clampf(w * 1.3, -0.95, 0.95), 1 - exp(-dt * 3))
	a.cap = c; a.position = p; a.y = p.y; a.rotation = Vector3(0, c, 0); a.vit = Vector2(sin(c), cos(c)) * v; q.incl = Vector2(-q.p, -q.r); a.caisse.rotation = Vector3(-q.p, 0, -q.r)
static func laisser(a: Auto, dt: float) -> void:
	var v := a.vol; v.moteur = false; a.vit = Vector2.ZERO; a.elan = Vector2.ZERO; v.v = 0.0; v.th = 0.0; v.p = lerpf(v.p, 0.0, 0.1); v.r = lerpf(v.r, 0.0, 0.1); a.caisse.rotation = Vector3(-v.p, 0, -v.r); var s := _niveau(a.position); a.position.y = maxf(s, a.position.y - 6.0 * dt); a.y = a.position.y; v.pose = a.position.y <= s + 0.03
