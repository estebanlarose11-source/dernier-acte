class_name Heli extends RefCounted
## L'hélicoptère : le modèle (assets/ville/helico) et la façon dont il vole. C'est une « Auto » comme une autre (modèle « helico ») : on y monte, un ami le voit et peut monter avec nous.
## Vole : Z et S pour avancer et reculer, Q et D pour tourner, Espace pour monter, Maj ou Ctrl pour descendre. Où on les trouve et ce qu'on en fait : ciel.gd.
const MONTE := 10.0        # m/s
const DESCEND := 8.0
const PLAFOND := 260.0     # au-dessus du sol
const LANCE := 3.2         # secondes pour lancer les pales
const ROBES := {"samu": "ecf0f2", "gendarme": "182c5c", "noir": "141518"}
const T := Vector3(2.2, 3.4, 9.6)
static var _mats := {}
static var _disque: ShaderMaterial

static func fiche() -> Dictionary:   # ce que Auto.modeles renvoie pour lui
	return {"t": T, "c": [], "r": 0.3, "caisse": ArrayMesh.new()}
static func robe(c: Color, repeint: bool) -> String:
	if not repeint: return "samu"
	var r := "samu"; var m := 9.0; for k in ROBES: var q := Color(ROBES[k]); var e := absf(q.r - c.r) + absf(q.g - c.g) + absf(q.b - c.b); if e < m: m = e; r = k
	return r
static func modele(k: String) -> Node3D:   # nu, sans conduite : pour la prison et les images
	var n: Node3D = load("res://assets/ville/helico/ec135.glb").instantiate()
	for i: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		i.visibility_range_end = 1500.0
		for s in i.mesh.get_surface_count():
			var m: Material = i.mesh.surface_get_material(s); var nom := str(m.resource_name)
			if "Glass" in nom: i.set_surface_override_material(s, _vitre())
			elif "Outer" in nom or "Back" in nom: i.set_surface_override_material(s, _peinture(m, k, "corps" if "Outer" in nom else "queue"))
	var d := MeshInstance3D.new(); d.name = "disque"; var c := CylinderMesh.new(); c.top_radius = 5.6; c.bottom_radius = 5.6; c.height = 0.01; c.radial_segments = 48; c.rings = 1; c.cap_bottom = false; d.mesh = c; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _disque == null: _disque = ShaderMaterial.new(); var s := Shader.new(); s.code = "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled; instance uniform float force = 0.0; varying vec2 q; void vertex(){ q = VERTEX.xz / 5.6; } void fragment(){ float r = length(q); float a = atan(q.y, q.x); float v = 0.5 + 0.5 * sin(a * 4.0 + TIME * 23.0); ALBEDO = vec3(0.05); ALPHA = force * smoothstep(1.0, 0.985, r) * smoothstep(0.06, 0.16, r) * (0.17 + 0.20 * pow(v, 6.0) + 0.22 * smoothstep(0.955, 0.975, r)); }"; _disque.shader = s
	d.material_override = _disque; var ro: Node3D = n.find_child("rotor", true, false); d.position = ro.position + Vector3(0, 0.12, 0); ro.get_parent().add_child(d)
	return n
static func _vitre() -> Material:
	if not _mats.has("vitre"): var m := StandardMaterial3D.new(); m.albedo_color = Color(0.10, 0.15, 0.18, 0.42); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic = 0.4; m.roughness = 0.05; m.cull_mode = BaseMaterial3D.CULL_DISABLED; _mats.vitre = m
	return _mats.vitre
static func _peinture(m: Material, k: String, q: String) -> Material:
	if not _mats.has(k + q): var x: StandardMaterial3D = m.duplicate(); x.albedo_texture = load("res://assets/ville/helico/%s_%s.webp" % [k, q]); x.roughness = 0.42 if k != "noir" else 0.25; _mats[k + q] = x
	return _mats[k + q]
static func batir(a: Auto) -> void:
	var n := modele(robe(a.coul, a.repeinte)); a.caisse.add_child(n); a.vol = {"n": n, "rotor": n.find_child("rotor", true, false), "anti": n.find_child("anti", true, false), "disque": n.find_child("disque", true, false), "rpm": 0.0, "vy": 0.0, "pose": true, "bas": false, "robe": robe(a.coul, a.repeinte), "yaw": 0.0, "incl": Vector2.ZERO, "h": 0.0}
	var l := OmniLight3D.new(); l.light_color = Color(1, 0.1, 0.05); l.omni_range = 7.0; l.light_energy = 0.0; l.position = Vector3(0, 0.2, 0); n.add_child(l); a.vol.feu = l
static func tourner(a: Auto, dt: float) -> void:   # les pales, chez tout le monde
	if a.vol.has("ailes"): Avion.tourner(a, dt); return
	var v := a.vol; var lance: bool = v.get("moteur", false); v.rpm = move_toward(v.rpm, 1.0 if lance else 0.0, dt / (LANCE if lance else 7.0)); pales(v.rotor, v.anti, v.disque, v.rpm, dt)
	v.t = float(v.get("t", 0.0)) + dt; v.feu.light_energy = 2.5 if lance and fmod(v.t, 1.2) < 0.09 else 0.0
static func pales(r: Node3D, a: Node3D, d: MeshInstance3D, rpm: float, dt: float) -> void:
	r.rotate_y(rpm * rpm * 26.0 * dt); a.rotate_x(rpm * 34.0 * dt); d.visible = rpm > 0.45; if d.visible: d.set_instance_shader_parameter("force", smoothstep(0.45, 0.95, rpm))
	r.visible = rpm < 0.92
static func sol(p: Vector3) -> float: return Ville.sol(p.x, p.z)
## une image de vol ; lit gaz, frein, volant, frein_main (monter) et vol.bas (descendre)
static func voler(a: Auto, dt: float) -> void:
	if a.vol.has("ailes"): Avion.voler(a, dt); return
	var v := a.vol; v.moteur = a.etat > 0.0; var f := Vector2(sin(a.cap), cos(a.cap)); var r := Vector2(f.y, -f.x); var vf := a.vit.dot(f); var vl := a.vit.dot(r); var s := sol(a.position); v.h = a.position.y - s
	var vm := Auto.vmax("helico") * (0.65 + 0.35 * a.etat); var pret: bool = v.rpm > 0.93; var haut := (1.0 if a.frein_main else 0.0) - (1.0 if v.bas else 0.0)
	if a.etat <= 0.0:   # touché à mort : il part en vrille
		v.vy = maxf(v.vy - 9.0 * dt, -26.0); a.cap += 4.2 * dt; v.incl = v.incl.lerp(Vector2(0.5, 0.35), dt)
	elif v.pose:
		vf *= exp(-dt * 4.0); vl *= exp(-dt * 6.0); v.yaw = 0.0; v.vy = 0.0; if haut > 0.0 and pret: v.pose = false; v.vy = 1.0
	else:
		var but := haut * (MONTE if haut > 0 else DESCEND); if haut < 0: but = -minf(DESCEND, 1.6 + maxf(0.0, v.h) * 0.45)   # il se pose en douceur
		if v.h > PLAFOND: but = minf(but, -1.5)
		v.vy = lerpf(v.vy, but, 1 - exp(-dt * 2.2)); var p := a.gaz - 0.55 * a.frein; vf += (p * 11.0) * dt; vf *= exp(-dt * (0.26 if absf(p) > 0.05 else 0.75)); vf = clampf(vf, -vm * 0.4, vm); vl *= exp(-dt * 1.3)
		v.yaw = lerpf(v.yaw, a.volant * lerpf(1.35, 0.85, clampf(vf / vm, 0, 1)), 1 - exp(-dt * 4.0)); a.cap += v.yaw * dt
		v.incl = (v.incl as Vector2).lerp(Vector2(p * 0.20 + vf / vm * 0.10, -v.yaw * clampf(vf / vm, -0.3, 1) * 0.42), 1 - exp(-dt * 2.6))
	f = Vector2(sin(a.cap), cos(a.cap)); r = Vector2(f.y, -f.x); a.vit = f * vf + r * vl; a.regime = v.rpm; var av := a.vit; var vy: float = v.vy; a.velocity = Vector3(a.vit.x, vy, a.vit.y); a.move_and_slide()
	for i in a.get_slide_collision_count():
		var q := a.get_slide_collision(i); var n := q.get_normal()
		if n.y > 0.7:   # un toit, une plateforme
			if vy < -5.5: _heurt(a, q.get_position(), -vy)
			if vy <= 0.05: v.vy = 0.0; v.pose = true
		else:
			var n2 := Vector2(n.x, n.z).normalized(); var F := maxf(0, -av.dot(n2)); a.vit = (av + n2 * F) * 0.7 + n2 * minf(3.0, F * 0.35); if n.y < -0.5: v.vy = minf(v.vy, -1.0)
			if F > 2.0: _heurt(a, q.get_position(), F)
			break
	s = sol(a.position)
	if a.position.y <= s + 0.02:
		if vy < -5.5 or av.length() > 14.0 and not v.pose: _heurt(a, a.position, maxf(-vy, av.length() * 0.6))
		a.position.y = maxf(s, a.position.y)
		if vy <= 0.05: v.vy = 0.0; v.pose = true
	elif v.pose and a.get_slide_collision_count() == 0 and a.position.y > s + 0.6: v.pose = _dessous(a)
	if v.pose: v.incl = (v.incl as Vector2).lerp(Vector2.ZERO, 1 - exp(-dt * 5.0))
	a.y = a.position.y; a.rotation = Vector3(0, a.cap, 0); a.caisse.rotation = Vector3(v.incl.x, 0, v.incl.y)
static func _dessous(a: Auto) -> bool: var q := PhysicsRayQueryParameters3D.create(a.position + Vector3.UP, a.position - Vector3(0, 0.5, 0), 1); return not a.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
static func _heurt(a: Auto, p: Vector3, F: float) -> void:
	if a.vol.get("choc", 0) > Time.get_ticks_msec(): return
	a.vol.choc = Time.get_ticks_msec() + 350; a.etat = maxf(0.0, a.etat - maxf(0.0, F - 2.0) * 0.035); if F > 3.0: a.choc.emit(F * 0.6, null)
	if a.etat <= 0.0 and a.vol.pose: a.vol.pose = false
## celui d'un ami, ou de la gendarmerie : posé par le réseau ou par ciel.gd
static func suivre(a: Auto, p: Vector3, c: float, v: float, dt: float) -> void:
	if a.vol.has("ailes"): Avion.suivre(a, p, c, v, dt); return
	var q := a.vol; q.h = p.y - sol(p); q.moteur = q.h > 0.4 or v > 0.6 or q.get("lance", false); q.pose = q.h < 0.3; var w := wrapf(c - a.cap, -PI, PI) / maxf(dt, 0.001); a.cap = c; a.position = p; a.y = p.y; a.rotation = Vector3(0, c, 0); a.vit = Vector2(sin(c), cos(c)) * v
	q.incl = (q.incl as Vector2).lerp(Vector2(clampf(v / 42.0, -0.4, 1) * 0.24, clampf(-w * v * 0.008, -0.35, 0.35)) if not q.pose else Vector2.ZERO, 1 - exp(-dt * 2.5)); a.caisse.rotation = Vector3(q.incl.x, 0, q.incl.y)
static func laisser(a: Auto, dt: float) -> void:   # sans personne : il retombe doucement et les pales s'arrêtent
	if a.vol.has("ailes"): Avion.laisser(a, dt); return
	a.vol.moteur = false; a.vit = Vector2.ZERO; a.elan = Vector2.ZERO; a.vol.incl = (a.vol.incl as Vector2).lerp(Vector2.ZERO, 0.1); a.caisse.rotation = Vector3(a.vol.incl.x, 0, a.vol.incl.y)
	if not a.vol.pose: a.position.y = maxf(sol(a.position), a.position.y - 3.0 * dt); a.y = a.position.y; a.vol.pose = a.position.y <= sol(a.position) + 0.02 or _dessous(a)
