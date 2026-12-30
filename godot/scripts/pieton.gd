class_name Pieton extends CharacterBody3D
## Toi, à pied : dans la ville, dans une maison, en boîte ou en prison. Vue de derrière ou par les yeux (V).
var corps: Perso
var cam := Camera3D.new()
var lacet := 0.0
var pitch := -0.08
var tiers := true
var bouge := Vector2.ZERO
var court := false
var bas := false            # accroupi : plus lent, plus discret
var sol: Callable           # (x, y, z) -> hauteur du sol
var y := 0.0
var vy := 0.0
var mv := 0.0
var cap := 0.0              # où regarde le corps
var terre := 0.0            # par terre, en secondes
var an := ""                # animation imposée (téléphone, table…)
var recul := 3.0
var roulis := 0.0              # quand on a bu, l'image penche un peu
var arme := ""             # l’arme à la main, "" si elle est rangée (voir ArmesVille)
var vise := false
var joue := false           # l’arme est levée
var sens := 1.0             # souris plus lente quand on vise
var decor: Node             # qui fabrique l’arme tenue
var stim := 1.0              # ce qu’on a pris : vitesse et souffle (voir Conso)
var air := 1.0
var geste_t := 0.0
var charge := 1.0           # vitesse quand le sac est plein
var haut := 1.62
var souffle := 1.0          # l’endurance : courir la vide, marcher la remplit
var _creve := false
var _tete := false
static var g := 12.0             # la chute ; la lune du mode menu la change
static var taille := 1.0
var vole := false                # mode menu : on vole vers où l'on regarde
var _sol := 0.0
var _vz := 0.0
func au_sol() -> bool: return y - _sol < 0.12 and vy >= 0.0
var _pas := 0.0
var _mod := ""
var forme := 1.0            # le souffle dure plus longtemps : entraînement, bon repas
var cloue := false          # occupé sur place (une machine, une chaise)
var toit := INF             # hauteur du plafond (dans le monde) : la caméra reste dessous
var hausse := 0.0           # sur un banc, un tapis : au-dessus du sol
var oeil := 0.0             # hauteur des yeux imposée (assis, couché)
var lev := 0.0              # la barre, de 0 à 1
var pare := false           # les bras devant le visage
var garde := 0.0            # les poings restent levés un moment après un coup
var _coup := 0.0
var _main := 0
var geste := 0                  # quel coup (voir Coups)
var pare_t := 0.0               # depuis quand la garde est levée
var esq := 0.0                  # un pas de côté : rien ne te touche
var _repos := 0.0
var _pas_cote := Vector3.ZERO
var secoue := 0.0               # ton équilibre : trop de coups d'affilée et tu tombes
var elan := 0.0                 # après une esquive ou un contre : ton prochain coup fait plus mal
var _choc := 0.0
var _ou := 0
var _sens := 1.0
signal pied(court: bool)
signal bruit(n: String)
# ───── le geste en cours (gestes.gd) : il n'empêche pas de marcher, sauf ceux qui demandent de rester sur place
var fg := {}                    # {k, t, w, d, ce, but, quand, apres}
var zoom := 0.0                 # ce que le geste ajoute à l'ouverture de l'image (Conso l'applique)
var _bt := -1.0
## faire un geste : ce = l'objet pris ou donné, but = où est la chose (monde), apres = à faire au moment où la main y est (quand, en secondes)
func fait(k: String, ce := "", but = null, apres := Callable(), quand := 0.0) -> void:
	_finir_geste(); fg = {"k": k, "t": 0.0, "w": 0.0, "d": Gestes.duree(k), "ce": ce, "but": but, "apres": apres, "quand": quand, "tenu": 0.0}; _bt = -1.0
## garder un geste tant que la touche est tenue : à rappeler à chaque image
func tient(k: String, ce := "") -> void:
	if fg.is_empty() or fg.k != k: fait(k, ce); fg.d = 1e9
	fg.tenu = 0.12
## la caméra revient d'ailleurs (une conversation) sans saut
var _de := Transform3D.IDENTITY
var _ret := 0.0
func revenir(k: Transform3D, _f := 72.0) -> void: _de = cam.global_transform; _ret = 0.45
func occupe() -> bool: return not fg.is_empty() and (fg.apres as Callable).is_valid()
func _finir_geste() -> void:
	if fg.is_empty(): return
	var f: Callable = fg.apres; fg = {}; if f.is_valid(): f.call()
func _gestes(dt: float) -> void:
	if fg.is_empty(): return
	fg.t += dt; if terre > 0 or an != "" and not an.begins_with("assis"): fg = {}; return
	if fg.d > 1e8:
		fg.tenu -= dt; fg.w = move_toward(fg.w, 1.0 if fg.tenu > 0 else 0.0, dt * 5.0)
		if fg.w <= 0.0 and fg.tenu <= 0: fg = {}; return
	else: fg.w = Gestes.poids(fg.k, fg.t, fg.d)
	if (fg.apres as Callable).is_valid() and fg.t >= fg.quand: var f: Callable = fg.apres; fg.apres = Callable(); f.call()
	if not fg.is_empty() and fg.t >= fg.d: fg = {}
func _bruits(k: String, t: float) -> void:
	var q: Dictionary = Gestes.G[k]; var u := fmod(t, q.d); if u < _bt: _bt = -1.0
	for z in q.get("sons", []): if z[0] > _bt and z[0] <= u: bruit.emit(z[1])
	_bt = u
func boxer(m: int, g := 0) -> void: garde = 2.6; geste = g; _coup = Coups.G[g][0]; _main = m
func encaisse(ou: int, sens: float, x: float) -> void: _choc = x; _ou = ou; _sens = sens; garde = maxf(garde, 2.0)
## un pas vif de côté ou en arrière
func esquiver() -> bool:
	if _repos > 0 or terre > 0 or an != "" or cloue or souffle < 0.12: return false
	var f := avant(); var r := Vector3(-f.z, 0, f.x); _pas_cote = (f * bouge.y + r * bouge.x).normalized() if bouge != Vector2.ZERO else -f; esq = Coups.ESQUIVE; _repos = 0.75; souffle = maxf(0, souffle - 0.10); garde = maxf(garde, 1.6); return true

func _init() -> void:
	collision_layer = 32; collision_mask = 17; motion_mode = MOTION_MODE_FLOATING; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.3; s.height = 1.2; c.shape = s; c.position.y = 1.05; add_child(c)
	add_child(cam); cam.top_level = true; cam.near = 0.06; cam.far = 6500; cam.fov = 72
func habiller(mod: String, coul := "") -> void:
	if _mod == mod + coul: return
	_mod = mod + coul; if corps: corps.queue_free()
	corps = Perso.new(mod); corps.top_level = true; add_child(corps); corps.femme = "Female" in mod; corps.equiper(null); Tenues.teindre(corps, mod, coul); corps.set_meta("coul", coul); montrer(Montres.portee())
func montrer(k: String) -> void:
	if corps: corps.montre(k)
func poser(p: Vector3, c := 0.0) -> void:
	position = p; y = p.y; vy = 0; velocity = Vector3.ZERO; lacet = c; cap = c; mv = 0; pitch = -0.08; if corps: corps.position = p; corps.rotation.y = c
func regarder(rel: Vector2) -> void:
	var k: float = 0.0021 * Reglages.v.souris * (sens * Reglages.v.souris_vise if arme and vise else (sens if arme else 1.0)); if Reglages.v.inverse: rel.y = -rel.y
	lacet = wrapf(lacet - rel.x * k, -PI, PI); pitch = clampf(pitch - rel.y * k, -1.3, 1.1)
func avant() -> Vector3: return Vector3(sin(lacet), 0, cos(lacet))
func bouger(dt: float) -> void:
	terre = maxf(0, terre - dt); var v := bouge.limit_length(1) if terre <= 0 and an == "" and not cloue else Vector2.ZERO; if souffle <= 0.01: _creve = true
	elif souffle > 0.3: _creve = false
	var fonce := court and not bas and not vise and not pare and v.y > -0.2 and v != Vector2.ZERO and not _creve; souffle = clampf(souffle + ((0.0 if Triche.vite else -dt / (15.0 * forme * air)) if fonce else dt / (7.0 if mv < 0.5 else 11.0)), 0, 1); var vm := (1.7 if bas or vise or pare else (5.7 if fonce else 3.1)) * charge * stim * (2.2 if Triche.vite and fonce else 1.0); var f := avant(); var r := Vector3(-f.z, 0, f.x)
	_repos = maxf(0, _repos - dt); if esq > 0: esq -= dt; velocity = _pas_cote * 6.2 * (0.4 + esq / Coups.ESQUIVE)
	if vole:
		var l := Vector3(0, sin(pitch), 0) + f * cos(pitch); velocity = velocity.lerp((l * v.y + r * v.x) * (26.0 if court else 11.0), 1 - exp(-dt * 5)); _vz = lerpf(_vz, l.y * v.y * (26.0 if court else 11.0), 1 - exp(-dt * 5)); y += _vz * dt
	else: velocity = velocity.lerp((f * v.y + r * v.x) * vm * (0.5 + 0.5 * taille), 1 - exp(-dt * (11.0 if au_sol() else 2.5)))
	velocity.y = 0; position.y = y; move_and_slide()
	var s: float = sol.call(position.x, y, position.z) if sol.is_valid() else 0.0
	_sol = s
	if vole: vy = 0; y = maxf(s, y)
	elif s < y - 0.7 or vy < 0.0 or vy > 0.0 and s < y - 0.05:
		vy += g * dt; y = maxf(s, y - vy * dt)
		if y <= s and vy > 0.0: vy = 0.0
	else: vy = 0; y += (s - y) * minf(1, dt * 16)
	position.y = y; mv = Vector2(velocity.x, velocity.z).length(); _pas += mv * dt; if _pas > (2.2 if court else 1.5): _pas = 0; if not bas: pied.emit(court)
	if cloue: pass   # assis ou sur une machine : seule la tête tourne
	elif libre: pass   # il fait le pitre : la caméra tourne autour, pas lui
	elif not tiers or an != "" or joue or garde > 0: cap = lerp_angle(cap, lacet, 1 - exp(-dt * 14))
	elif mv > 0.35: cap = lerp_angle(cap, atan2(velocity.x, velocity.z), 1 - exp(-dt * 12))
var libre := false
func image(dt: float) -> void:
	geste_t = geste_t + dt if an in Perso.GESTES else 0.0; _gestes(dt); var gk: String = an if Gestes.G.has(an) else (fg.k if fg else ""); var gt: float = geste_t if gk == an else fg.get("t", 0.0); var gw: float = 0.0 if gk == "" else (Gestes.poids(gk, fmod(gt, Gestes.duree(gk)), Gestes.duree(gk)) if gk == an else float(fg.w)); if gk: _bruits(gk, gt)
	var a := "lie" if terre > 0 else (an if an else ("crouch" if bas and mv < 0.2 else "idle"))
	_choc = maxf(0, _choc - dt * 3.4); secoue = maxf(0, secoue - dt * 14.0); elan = maxf(0, elan - dt); pare_t = pare_t + dt if pare else 0.0
	garde = maxf(0.2 if pare else 0.0, garde - dt); _coup = maxf(0, _coup - dt); var boxe := garde > 0 and terre <= 0 and an == "" and arme == ""; if boxe: a = "boxe"
	if corps:
		corps.visible = tiers or boxe or an in ["traction", "pompes", "developpe", "curls", "epaules"] or an in Perso.GESTES or gk != ""; if corps.visible and not tiers or _tete: _tete = corps.visible and not tiers; corps.sq.set_bone_pose_scale(corps.os.Head, Vector3.ONE * (0.01 if _tete else 1.0))
		if arme: corps.armer(decor, arme)
		if joue and arme and terre <= 0 and an == "" and not (bas and mv < 0.2): a = "aim"
		var av := Vector3.ZERO if tiers else avant() * -0.10   # par les yeux : le corps un peu en arrière, sans tête, on voit ses poings
		if corps.visible or corps.mou: corps.vivre({"x": position.x + av.x, "y": y + hausse + (0.0 if tiers else 0.02), "z": position.z + av.z, "yaw": cap, "an": "" if a == "tapis" else a, "mv": 3.4 if an == "tapis" else mv, "lev": lev, "geste_t": geste_t, "arme": arme, "pit": pitch, "coup": 1.0 - _coup / Coups.G[geste][0] if _coup > 0 else 0.0, "geste": geste, "main": _main, "pare": 1.0 if pare else 0.0, "choc": _choc, "ou": _ou, "sens": _sens, "sonne": 0.0, "fait": {} if gk == an or fg.is_empty() else {"k": fg.k, "t": fg.t, "w": fg.w, "ce": fg.ce, "but": corps.to_local(fg.but) if fg.but != null else null}, "yeux": not tiers}, dt, false)
	haut += ((0.4 if terre > 0 else (oeil if oeil > 0 else (1.15 if bas else 1.62))) - haut) * minf(1, dt * 9); var o := position + Vector3(0, haut * taille, 0); var b := Basis(Vector3.UP, lacet + PI) * Basis(Vector3.RIGHT, pitch) * Basis.from_euler(Vector3(_choc * (0.05 if _ou == 0 else -0.05), _choc * _sens * 0.03, _choc * _sens * 0.045))
	if not tiers and corps and an in ["developpe", "curls", "epaules"]:   # à la muscu, les yeux suivent l'effort
		var pe: float = clampf(pitch, -0.5, 0.5) + (lerpf(-0.98, -0.42, lev) if an == "curls" else lerpf(-0.10, 0.78, lev) if an == "epaules" else 1.12 - 0.10 * lev)
		if an == "developpe": o = (corps.sq.global_transform * corps.sq.get_bone_global_pose(corps.os.Head)).origin + Vector3(0, 0.10, 0) + Vector3(sin(cap), 0, cos(cap)) * 0.02
		elif an == "curls": o += Vector3(sin(cap) * 0.05, 0.05, cos(cap) * 0.05)
		else: o -= Vector3(sin(cap), -0.2, cos(cap)) * 0.13
		b = Basis(Vector3.UP, lacet + PI) * Basis(Vector3.RIGHT, clampf(pe, -1.3, 1.45))
	zoom = 0.0; var orb := 0.0; var re := recul * taille; var cot := 0.42
	if gk:   # la caméra accompagne le geste : par les yeux elle est la tête, de dos elle vient le regarder faire
		var G: Array = Gestes.camera(gk, fmod(gt, Gestes.duree(gk)))
		if tiers: var kk := gw * (1.0 if G[5] > 0 else 0.35); orb = float(G[5]) * gw; re = lerpf(recul, 1.75, kk); cot = lerpf(0.42, 0.0, kk); zoom = -20.0 * kk; o.y -= 0.34 * kk; b = Basis(Vector3.UP, lacet + PI + orb) * Basis(Vector3.RIGHT, lerpf(pitch, -0.10, gw * (1.0 if G[5] > 0 else 0.0)))
		else:
			var ps: float = pitch + G[1] if Gestes.G[gk].get("souple", false) else lerpf(pitch, G[1] + pitch * 0.25, gw); if Gestes.G[gk].get("souple", false): ps = lerpf(pitch, ps, gw)
			b = Basis(Vector3.UP, lacet + PI + G[2] * gw) * Basis(Vector3.RIGHT, clampf(ps, -1.35, 1.15)) * Basis(Vector3.BACK, G[3] * gw); o += Basis(Vector3.UP, lacet) * (G[0] as Vector3) * gw; zoom = G[4] * gw
	if tiers:
		var e := o + b * Vector3(cot, 0.18, 0); var z := e + b * Vector3(0, 0.05, re); var q := PhysicsRayQueryParameters3D.create(o, z, 17); var m := get_world_3d().direct_space_state.intersect_ray(q) if is_inside_tree() else {}; o = z if m.is_empty() else o.lerp(m.position, 0.9)
		if sol.is_valid(): o.y = maxf(o.y, sol.call(o.x, y, o.z) + 0.25)
	if o.y > toit - 0.24: o.y = toit - 0.24
	cam.global_transform = Transform3D(b * Basis(Vector3.BACK, roulis) if roulis else b, o)
	if _ret > 0.0: _ret -= dt; cam.global_transform = _de.interpolate_with(cam.global_transform, smoothstep(0.0, 1.0, 1.0 - maxf(0, _ret) / 0.45))
