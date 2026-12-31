class_name Manips extends Node3D
## Les gestes du gros plan (tactile.gd). Chacun : un décor, un outil qui suit la main, une façon de bien faire. q : le soin, de 0 à 1 ; av : où l'on en est ; fini : passer à la suite.
## Tout est inventé pour le jeu : des tas, des pots, des machines. Aucune recette.
var T: Tactile
var X := {}                    # réglages donnés par celui qui demande
var nom := ""
var av := 0.0
var q := 1.0
var fini := false
var barre := true
var sens := 1.0
var depart := Vector2.ZERO
var bord := Rect2(-0.26, -0.17, 0.52, 0.34)
var oeil := Vector3(0, 0.40, 0.33)
var cible := Vector3(0, 0, 0.015)
var ouverture := 40.0
var _g := RandomNumberGenerator.new()
var _a := 0.0                  # le temps du robot
var _ts := 0.0                 # le dernier bruit
static func creer(n: String, x: Dictionary) -> Manips:
	var m: Manips = {"verser": Verser, "remuer": Remuer, "etaler": Etaler, "presser": Presser, "regler": Regler, "trier": Trier, "effeuiller": Effeuiller, "pot": Pot, "arroser": Arroser, "joint": Joint, "traces": Traces}[n].new(); m.X = x; m._g.randomize(); return m
func batir() -> void: pass
func pas(_dt: float, _v: Vector2) -> void: pass
func auto(_dt: float) -> void: pass          # le robot des essais
func aide() -> String: return ""
func touches() -> String: return "Souris : bouger la main     Clic gauche : agir     Échap : arrêter"
func valider() -> void: pass
func echap() -> bool: return false           # vrai : le geste s'en occupe
# ───── petites pièces
func _s(n: String, v := -6.0, chaque := 0.12) -> void: var h := Time.get_ticks_msec() / 1000.0; if h - _ts > chaque: _ts = h; T.son(n, v)
static func mt(c: Color, r := 0.6, m := 0.0, a := 1.0) -> StandardMaterial3D: return Plateau._m(c, r, m, a)
static func tex(t: String, c: Color, e: float, r := 0.8, m := 0.0) -> Material: return Piece.mat(t, c, e, r, m)
func i(me: Mesh, p: Vector3, ma: Material, b := Basis.IDENTITY, ou: Node3D = null) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = me; n.material_override = ma; n.transform = Transform3D(b, p); (ou if ou else self).add_child(n); return n
func bx(p: Vector3, t: Vector3, ma: Material, ou: Node3D = null, b := Basis.IDENTITY) -> MeshInstance3D: var m := BoxMesh.new(); m.size = t; return i(m, p, ma, b, ou)
func cy(p: Vector3, r: float, h: float, ma: Material, ou: Node3D = null, b := Basis.IDENTITY, r2 := -1.0) -> MeshInstance3D: var m := CylinderMesh.new(); m.bottom_radius = r; m.top_radius = r if r2 < 0 else r2; m.height = h; m.radial_segments = 40; m.rings = 1; return i(m, p, ma, b, ou)
func to(p: Vector3, a: float, b: float, ma: Material, ou: Node3D = null, bas := Basis.IDENTITY) -> MeshInstance3D: var m := TorusMesh.new(); m.inner_radius = a; m.outer_radius = b; m.rings = 48; m.ring_segments = 14; return i(m, p, ma, bas, ou)
func plan(inox := true) -> void:
	bx(Vector3(0, -0.012, 0), Vector3(1.7, 0.024, 1.2), tex("", Color(0.60, 0.62, 0.64), 11.0, 0.55, 0.55) if inox else tex("bois", Color(0.72, 0.58, 0.46), 3.2, 0.62))
func gant(ou: Node3D, p: Vector3, b := Basis.IDENTITY) -> Node3D:   # une main gantée, simple, autour de l'outil
	var n := Node3D.new(); n.transform = Transform3D(b, p); ou.add_child(n); var ma := mt(Color(0.10, 0.13, 0.19), 0.45); var pa := CapsuleMesh.new(); pa.radius = 0.017; pa.height = 0.052; i(pa, Vector3(0.010, 0.012, 0.030), ma, Basis.from_euler(Vector3(1.25, 0, 0.15)), n)
	for k in 4: var d := CapsuleMesh.new(); d.radius = 0.0052; d.height = 0.034; i(d, Vector3(-0.008 + k * 0.0098, 0.004 - 0.002 * absf(k - 1.5), 0.004), ma, Basis.from_euler(Vector3(0.95, 0, -0.10 + 0.07 * k)), n)
	var po := CapsuleMesh.new(); po.radius = 0.0060; po.height = 0.034; i(po, Vector3(-0.014, 0.002, 0.022), ma, Basis.from_euler(Vector3(1.1, 0.75, 0)), n); var br := CapsuleMesh.new(); br.radius = 0.020; br.height = 0.20; i(br, Vector3(0.022, 0.034, 0.135), mt(Color(0.13, 0.13, 0.15), 0.95), Basis.from_euler(Vector3(1.30, 0.10, 0)), n); return n

## des grains qui tombent (que pour l'œil)
class Chute extends MultiMeshInstance3D:
	var P := []; var N := 90; var k := 0
	func _init(c: Color, r := 0.0011) -> void:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 6; s.rings = 3; m.mesh = s; m.instance_count = N; multimesh = m; material_override = Manips.mt(c, 0.9); for x in N: P.append([Vector3(0, -9, 0), Vector3.ZERO, 0.0]); m.set_instance_transform(x, Transform3D(Basis.IDENTITY, Vector3(0, -9, 0)))
	func tombe(p: Vector3, bas: float, n := 3) -> void: for x in n: P[k] = [p + Vector3(randf_range(-0.004, 0.004), 0, randf_range(-0.004, 0.004)), Vector3(randf_range(-0.03, 0.03), -0.25, randf_range(-0.03, 0.03)), bas]; k = (k + 1) % N
	func _process(dt: float) -> void:
		for x in N: var q: Array = P[x]; if q[0].y > -8: q[1].y -= 6.0 * dt; q[0] += q[1] * dt; if q[0].y < q[2]: q[0].y = -9.0
		for x in N: multimesh.set_instance_transform(x, Transform3D(Basis.IDENTITY, P[x][0]))

# ───── verser jusqu'au trait
class Verser extends Manips:
	var bol := Vector2(0.03, -0.01); var R := 0.062; var niv := 0.0; var but := 0.7; var perdu := 0.0; var outil := Node3D.new(); var ni: MeshInstance3D; var ch: Chute; var pen := 0.0; var _calme := 0.0
	func batir() -> void:
		nom = X.get("nom", "Verser"); depart = Vector2(-0.13, 0.05); plan(); var c: Color = X.get("coul", Color(0.93, 0.93, 0.90)); but = _g.randf_range(0.60, 0.84); var ve := mt(Color(0.72, 0.82, 0.86), 0.04, 0.0, 0.24); ve.cull_mode = BaseMaterial3D.CULL_DISABLED; ve.metallic_specular = 0.9
		cy(Vector3(bol.x, 0.045, bol.y), R, 0.09, ve, null, Basis.IDENTITY, R * 1.12).mesh.cap_top = false; to(Vector3(bol.x, 0.090, bol.y), R * 1.08, R * 1.16, ve); cy(Vector3(bol.x, 0.003, bol.y), R, 0.005, mt(Color(0.62, 0.70, 0.74), 0.1, 0.0, 0.6))
		ni = cy(Vector3(bol.x, 0.004, bol.y), R * 0.97, 0.001, tex("", c, 1.0, 0.95)); var tr := to(Vector3(bol.x, 0.006 + 0.082 * but, bol.y), R * 1.09, R * 1.125, _neon(Color(0.35, 0.95, 0.45)))
		tr.name = "Trait"; add_child(outil); var sa := mt(Color(0.90, 0.88, 0.82), 0.7); bx(Vector3(0.0, 0.03, 0), Vector3(0.050, 0.095, 0.034), sa, outil); bx(Vector3(0, 0.035, 0.0175), Vector3(0.036, 0.040, 0.001), mt(Color(c).darkened(0.35), 0.8), outil); cy(Vector3(-0.004, 0.088, 0), 0.013, 0.028, sa, outil, Basis.IDENTITY, 0.009); gant(outil, Vector3(0.012, 0.03, 0.026)); ch = Chute.new(c); add_child(ch)
	func _neon(c: Color) -> Material: var a := mt(c, 0.4); a.emission_enabled = true; a.emission = c; a.emission_energy_multiplier = 1.3; return a
	func pas(dt: float, _v: Vector2) -> void:
		pen = move_toward(pen, 1.0 if T.tenu else 0.0, dt * 3.5); outil.position = Vector3(T.cu.x + 0.05, 0.155, T.cu.y); outil.rotation.z = lerpf(0.15, 2.15, pen)
		var bec := outil.transform * Vector3(-0.004, 0.104, 0); var d := Vector2(bec.x, bec.z).distance_to(bol)
		if pen > 0.55 and not fini:
			var f := (pen - 0.55) / 0.45 * dt * 0.21; ch.tombe(bec, 0.006 + 0.082 * niv if d < R else 0.0, 3); _s("sac", -16, 0.5); _calme = 0.0
			if d < R: niv += f
			else: perdu += f
		elif niv > 0.08: _calme += dt; if _calme > 1.1: valider()
		if niv > 1.08: valider()
		ni.position.y = 0.004 + 0.041 * minf(niv, 1.05); (ni.mesh as CylinderMesh).height = maxf(0.001, 0.082 * minf(niv, 1.05)); av = clampf(niv / but, 0, 1)
	func valider() -> void: if niv > 0.05 and not fini: q = clampf(1.12 - absf(niv - but) * 3.2 - perdu * 2.0, 0.05, 1.0); fini = true
	func aide() -> String: return "Au-dessus du bol, garde le clic pour verser. Arrête-toi au trait vert." if niv < but - 0.05 else ("Là, c’est bon : lâche !" if niv < but + 0.06 else "Trop plein…")
	func auto(_dt: float) -> void: T.cu = bol + Vector2(0.03, 0.0); T.tenu = niv < but - 0.045 if T.soin > 0.5 else niv < but + 0.3

# ───── tourner dans le bol, sans s'arrêter ni aller trop vite
class Remuer extends Manips:
	const TOURS := 7.0
	var c := Vector2(0, 0.0); var R := 0.088; var outil := Node3D.new(); var fo: MeshInstance3D; var tour := 0.0; var bon := 0.0; var tot := 0.0; var _ang := 0.0; var vit := 0.0
	func batir() -> void:
		nom = X.get("nom", "Mélanger"); oeil = Vector3(0, 0.36, 0.27); cible = Vector3(0, 0.02, 0.005); depart = Vector2(0.05, 0); bord = Rect2(-0.10, -0.10, 0.20, 0.20); plan(); var ino := mt(Color(0.74, 0.76, 0.78), 0.22, 0.95); ino.cull_mode = BaseMaterial3D.CULL_DISABLED
		cy(Vector3(0, 0.030, 0), R * 0.72, 0.058, ino, null, Basis.IDENTITY, R * 1.06).mesh.cap_top = false; to(Vector3(0, 0.059, 0), R * 1.04, R * 1.12, ino)
		var sh := ShaderMaterial.new(); sh.shader = load("res://shaders/melange.gdshader"); sh.set_shader_parameter("a", X.get("coul", Color(0.93, 0.93, 0.90))); sh.set_shader_parameter("b", X.get("coul2", Color(0.66, 0.60, 0.50))); fo = cy(Vector3(0, 0.040, 0), R * 0.93, 0.004, sh)
		add_child(outil); cy(Vector3(0, 0.075, 0), 0.0045, 0.17, tex("bois", Color(0.85, 0.68, 0.48), 6.0), outil); var s := SphereMesh.new(); s.radius = 0.015; s.height = 0.012; i(s, Vector3(0, -0.004, 0), tex("bois", Color(0.85, 0.68, 0.48), 6.0), Basis.IDENTITY, outil); gant(outil, Vector3(0.0, 0.115, 0.012))
	func pas(dt: float, _v: Vector2) -> void:
		var p := T.cu; if p.length() > R * 0.80: p = p.normalized() * R * 0.80; T.cu = p
		outil.position = Vector3(p.x, 0.045, p.y); outil.rotation = Vector3(-p.y * 3.0 + 0.2, 0, -p.x * 3.0); var a := p.angle(); var d := wrapf(a - _ang, -PI, PI); _ang = a; if p.length() < 0.012: d = 0.0
		vit = lerpf(vit, absf(d) / maxf(dt, 0.001), 1 - exp(-dt * 6)); if T.tenu and not fini: tour += absf(d) / TAU; tot += dt; bon += dt * float(vit > 3.2 and vit < 11.5); fo.rotation.y -= d * 0.7; if absf(d) > 0.02: _s("sac", -20, 0.45)
		av = clampf(tour / TOURS, 0, 1); (fo.material_override as ShaderMaterial).set_shader_parameter("mele", av)
		if av >= 1.0 and not fini: q = clampf(0.10 + 1.05 * bon / maxf(0.1, tot), 0, 1); fini = true
	func aide() -> String: return "Garde le clic et tourne dans le bol, à un rythme régulier." if not T.tenu else ("Doucement, ça éclabousse" if vit > 11.5 else ("Plus vite, ça accroche" if vit < 3.2 else "Parfait, continue comme ça"))
	func auto(dt: float) -> void: _a += dt * (6.5 if T.soin > 0.5 else 19.0); T.cu = Vector2(cos(_a), sin(_a)) * 0.055; T.tenu = true

# ───── étaler sur la plaque, partout, en couche régulière
class Etaler extends Manips:
	var po: Poudre; var outil := Node3D.new(); var _tv := 0.0; var couv := 0.0; var deb := 0.0
	func batir() -> void:
		nom = X.get("nom", "Étaler"); depart = Vector2(-0.13, 0); bord = Rect2(-0.15, -0.09, 0.30, 0.18); plan(); var fe := mt(Color(0.42, 0.44, 0.46), 0.35, 0.9); bx(Vector3(0, 0.003, 0), Vector3(0.325, 0.006, 0.212), fe)
		for s in [-1.0, 1.0]: bx(Vector3(s * 0.161, 0.010, 0), Vector3(0.005, 0.018, 0.212), fe); bx(Vector3(0, 0.010, s * 0.105), Vector3(0.325, 0.018, 0.005), fe)
		var c: Color = X.get("coul", Color(0.93, 0.93, 0.90)); po = Poudre.new(Vector2(0.31, 0.19375), c, c.darkened(0.22), 0.6); po.position.y = 0.0062; add_child(po); po.talus = 0.0065
		for k in 80: po.verser(Vector2(-0.080 + _g.randf_range(-0.035, 0.035), _g.randf_range(-0.055, 0.055)), 0.17, 0.014)
		for k in 24: po._z = Rect2i(0, 0, Poudre.NX, Poudre.NZ); po.pas()
		add_child(outil); bx(Vector3(0, 0.020, 0), Vector3(0.003, 0.040, 0.092), mt(Color(0.80, 0.82, 0.84), 0.2, 0.95), outil); bx(Vector3(0, 0.044, 0), Vector3(0.014, 0.018, 0.096), mt(Color(0.55, 0.12, 0.08), 0.5), outil); gant(outil, Vector3(0, 0.060, 0.010))
	func pas(dt: float, v: Vector2) -> void:
		deb += dt; var bas := 1.0 if T.tenu else 0.0; outil.position = Vector3(T.cu.x, lerpf(0.026, 0.0085, bas), T.cu.y); outil.rotation.z = clampf(-v.x * 14.0, -0.35, 0.35)
		if T.tenu and v.length() > 0.00005: _racler(T.cu - v, v)
		po.pas(); _tv -= dt; if _tv > 0: return
		_tv = 0.15; var n := 0; var bon := 0
		for z in 10: for x in 16: var h := po.haut(Vector2(-0.143 + x * 0.0190, -0.083 + z * 0.0184)); n += int(h > 0.0006); bon += int(h > 0.0006 and h < 0.0034)
		couv = n / 160.0; av = clampf(couv / 0.88, 0, 1); q = clampf(bon / 160.0 * 1.12, 0.05, 1.0); if av >= 1.0 and (bon > 134 or deb > 24.0) and not fini: fini = true
	func _racler(p: Vector2, v: Vector2) -> void:   # la raclette ne descend pas jusqu'au métal : elle laisse une couche et emporte le surplus
		var pa := maxi(1, ceili(absf(v.x) / po.c)); for k in pa:
			var x := p.x + v.x * (k + 1.0) / pa; var i0 := po.case_(Vector2(x, 0)).x; var de := 1 if v.x >= 0 else -1; var a := po.case_(Vector2(0, p.y - 0.046)).y; var b := po.case_(Vector2(0, p.y + 0.046)).y; if absf(v.x) < 0.00002: return
			for j in range(a, b + 1):
				var tr := 0.0; var c1 := j * Poudre.NX + clampi(i0 + de * 2, 0, Poudre.NX - 1)
				for y in range(-3, 2): var c0 := j * Poudre.NX + clampi(i0 + de * y, 0, Poudre.NX - 1); var t0 := maxf(0.0, po.H[c0] - 0.0013) if c0 != c1 else 0.0; po.H[c0] -= t0; tr += t0
				var co := 0.10 if j > 1 and j < Poudre.NZ - 2 else 0.0; po.H[c1] += tr * (1.0 - 2.0 * co); if co > 0: po.H[c1 + Poudre.NX * 2] += tr * co; po.H[c1 - Poudre.NX * 2] += tr * co
		po._sale(p, 0.05); po._sale(p + v, 0.05); _s("sac", -18, 0.4)
	func valider() -> void: if couv > 0.45: fini = true
	func aide() -> String: return "Garde le clic et tire la pâte de gauche à droite : toute la plaque, sans trou." if av < 0.8 else "Lisse encore un peu. E pour t’arrêter là."
	func auto(dt: float) -> void: _a += dt; T.tenu = true; var x := fposmod(_a * 0.45, 2.0); T.cu = Vector2(lerpf(-0.15, 0.15, x if x < 1 else 2 - x), [-0.05, 0.05, 0.0][int(_a * 0.225) % 3]); if _a > (22.0 if T.soin > 0.5 else 3.6): valider()

# ───── la presse : descendre le levier et tenir la pression dans le vert, trois pains
class Presser extends Manips:
	var lev := Node3D.new(); var pl: MeshInstance3D; var ai := Node3D.new(); var pr := 0.0; var tient := 0.0; var trop := 0.0; var n := 0; var bras := 0.0; var pains := []; var _s0 := 0.0; var but := 0.7
	const N := 3
	func batir() -> void:
		nom = X.get("nom", "Presser"); oeil = Vector3(0.05, 0.30, 0.52); cible = Vector3(0.02, 0.09, 0); ouverture = 38; bord = Rect2(-0.2, -0.2, 0.4, 0.4); depart = Vector2(0, -0.16); plan(); var ro := tex("peinture_usee", Color(0.66, 0.13, 0.09), 4.0); var fe := mt(Color(0.75, 0.77, 0.79), 0.25, 0.95)
		for s in [-1.0, 1.0]: bx(Vector3(s * 0.085, 0.11, 0), Vector3(0.022, 0.22, 0.035), ro)
		bx(Vector3(0, 0.226, 0), Vector3(0.20, 0.022, 0.04), ro); bx(Vector3(0, 0.012, 0), Vector3(0.20, 0.024, 0.11), ro); bx(Vector3(0, 0.027, 0), Vector3(0.13, 0.008, 0.09), fe); cy(Vector3(0, 0.20, 0), 0.014, 0.07, fe); pl = bx(Vector3(0, 0.15, 0), Vector3(0.098, 0.012, 0.070), fe); cy(Vector3(0, 0.045, 0), 0.008, 0.09, fe, pl)
		add_child(lev); lev.position = Vector3(0.10, 0.20, 0.02); cy(Vector3(0.075, 0, 0), 0.007, 0.15, fe, lev, Basis(Vector3.BACK, PI / 2)); var s := SphereMesh.new(); s.radius = 0.015; s.height = 0.03; i(s, Vector3(0.155, 0, 0), mt(Color(0.06, 0.06, 0.06), 0.4), Basis.IDENTITY, lev); gant(lev, Vector3(0.150, 0.012, 0.006))
		var ca := Node3D.new(); add_child(ca); ca.position = Vector3(-0.17, 0.12, 0.03); ca.rotation.y = 0.25; cy(Vector3.ZERO, 0.055, 0.012, mt(Color(0.08, 0.08, 0.09), 0.4), ca, Basis(Vector3.RIGHT, PI / 2)); cy(Vector3(0, 0, 0.0065), 0.050, 0.001, mt(Color(0.94, 0.94, 0.90), 0.6), ca, Basis(Vector3.RIGHT, PI / 2)); cy(Vector3(0, -0.085, 0), 0.008, 0.075, fe, ca)
		for k in 15: var a := lerpf(2.4, -2.4, k / 14.0); var v := k / 14.0; bx(Vector3(sin(-a) * 0.041, cos(a) * 0.041, 0.0075), Vector3(0.0062, 0.010, 0.001), mt(Color(0.12, 0.68, 0.25) if absf(v - but) < 0.105 else (Color(0.80, 0.12, 0.08) if v > but else Color(0.45, 0.45, 0.45)), 0.5), ca, Basis(Vector3.BACK, a))
		ca.add_child(ai); ai.position.z = 0.009; bx(Vector3(0, 0.017, 0), Vector3(0.003, 0.040, 0.001), mt(Color(0.75, 0.08, 0.05), 0.4), ai); for k in N: _pain()
	func _pain() -> void: var p := bx(Vector3(0, 0.0, 0), Vector3(0.090, 0.040, 0.062), tex("", X.get("coul", Color(0.93, 0.93, 0.90)), 1.0, 0.95)); pains.append(p); _ranger()
	func _ranger() -> void: for k in pains.size(): pains[k].position = Vector3(0, 0.051, 0) if k == n else (Vector3(0.20 + 0.0 * k, 0.012 + 0.024 * k, -0.10) if k < n else Vector3(-0.20, 0.022 + 0.041 * (pains.size() - 1 - k), -0.12)); pains[k].scale.y = 0.58 if k < n else 1.0
	func pas(dt: float, _v: Vector2) -> void:
		var but_b := clampf((T.cu.y + 0.16) / 0.30, 0, 1) if T.tenu else 0.0; if not T.tenu: T.cu.y = move_toward(T.cu.y, -0.16, dt * 0.7)
		bras = move_toward(bras, but_b, dt * 1.6); pr = lerpf(pr, bras, 1 - exp(-dt * 3.0)); lev.rotation.z = lerpf(0.55, -0.75, bras); ai.rotation.z = lerpf(2.4, -2.4, pr) + 0.03 * sin(T._t * 40) * pr; pl.position.y = 0.150 - 0.095 * minf(1.0, pr * 1.7)
		if n < N and pr > 0.45: pains[n].scale.y = lerpf(1.0, 0.58, clampf((pr - 0.45) / 0.25, 0, 1)); pains[n].position.y = 0.031 + 0.020 * pains[n].scale.y; pl.position.y = 0.031 + 0.040 * pains[n].scale.y + 0.006
		if fini or n >= N: return
		if absf(pr - but) < 0.105: tient += dt; _s("crochet", -20, 0.5)
		elif pr > but + 0.105: trop += dt
		av = (n + clampf(tient / 1.2, 0, 1)) / N
		if tient > 1.2: _s0 += clampf(1.05 - trop * 1.1, 0.1, 1.0); T.son("meca", -8); n += 1; tient = 0.0; trop = 0.0; T.tenu = false; bras = 0.0; _ranger(); if n >= N: q = _s0 / N; fini = true
	func aide() -> String: return "Garde le clic et descends la souris pour appuyer sur le levier. L’aiguille doit rester dans le vert." if pr < but - 0.1 else ("Tiens bon…" if pr < but + 0.105 else "Trop fort ! Remonte un peu")
	func auto(dt: float) -> void: _a += dt; T.tenu = bras > 0.05 or pr < 0.1; T.cu.y = (0.70 if T.soin > 0.5 or fmod(_a, 3.0) > 1.6 else 1.0) * 0.30 - 0.16

# ───── la machine : trois molettes à mettre au point, l'une après l'autre
class Regler extends Manips:
	const N := 3
	var mo := []; var vu := []; var val := [0.1, 0.9, 0.2]; var but := []; var k := 0; var tient := 0.0; var temps := 0.0; var ro_: MeshInstance3D
	func batir() -> void:
		nom = X.get("nom", "Régler la machine"); oeil = Vector3(0, 0.36, 0.40); cible = Vector3(0, 0.04, -0.01); sens = 1.0; plan(); var ve := tex("peinture_usee", Color(0.24, 0.46, 0.43), 3.0); bx(Vector3(0, 0.035, -0.02), Vector3(0.46, 0.07, 0.22), ve); var fe := mt(Color(0.72, 0.74, 0.76), 0.25, 0.95); for s in [-0.215, 0.215]: for z in [-0.115, 0.075]: cy(Vector3(s, 0.071, z), 0.005, 0.004, fe)
		for x in N:
			but.append(_g.randf_range(0.25, 0.8)); if absf(but[x] - val[x]) < 0.25: but[x] = 0.5
			var p := Vector3(-0.145 + x * 0.145, 0.0705, 0.032); var m := Node3D.new(); add_child(m); m.position = p; cy(Vector3(0, 0.012, 0), 0.030, 0.024, mt(Color(0.07, 0.07, 0.08), 0.4), m, Basis.IDENTITY, 0.026); bx(Vector3(0, 0.0245, -0.014), Vector3(0.004, 0.002, 0.020), mt(Color(0.95, 0.93, 0.85), 0.5), m); mo.append(m)
			var c := Vector3(p.x, 0.071, -0.070); bx(c, Vector3(0.118, 0.003, 0.054), mt(Color(0.93, 0.92, 0.86), 0.6)); bx(c + Vector3((but[x] - 0.5) * 0.10, 0.0020, 0), Vector3(0.016, 0.001, 0.050), mt(Color(0.16, 0.70, 0.28), 0.5)); for z in 11: bx(c + Vector3(-0.05 + z * 0.01, 0.0020, 0.020), Vector3(0.0008, 0.0008, 0.009), mt(Color(0.15, 0.15, 0.15)))
			vu.append(bx(c, Vector3(0.0022, 0.003, 0.050), mt(Color(0.80, 0.08, 0.05), 0.4)))
		ro_ = to(Vector3.ZERO, 0.034, 0.037, Verser.new()._neon(Color(1.0, 0.72, 0.25)))
	func pas(dt: float, v: Vector2) -> void:
		temps += dt
		for x in N: var d := 0.02 * sin(T._t * (3.1 + x)) if x == k else 0.0; mo[x].rotation.y = lerpf(2.4, -2.4, val[x]); vu[x].position.x = -0.145 + x * 0.145 + (clampf(val[x] + d, 0, 1) - 0.5) * 0.10; vu[x].position.y = 0.0745
		if k >= N: return
		ro_.position = mo[k].position + Vector3(0, 0.003, 0); if T.tenu: val[k] = clampf(val[k] + v.x * 3.2, 0, 1); if absf(v.x) > 0.0006: _s("crochet", -14, 0.10)
		if absf(val[k] - but[k]) < 0.055 and not T.tenu or absf(val[k] - but[k]) < 0.02: tient += dt
		else: tient = 0.0
		av = (k + clampf(tient / 0.6, 0, 1)) / N; if tient > 0.6: q -= absf(val[k] - but[k]) * 3.0 / N; k += 1; tient = 0.0; T.son("clic", -4); if k >= N: q = clampf(q + 0.04 - maxf(0.0, temps - 14.0) * 0.03, 0.15, 1.0); fini = true
	func aide() -> String: return "Garde le clic et bouge la souris à gauche ou à droite : l’aiguille rouge sur le vert, puis lâche."
	func auto(dt: float) -> void: if k < N: var d: float = but[k] - val[k] + (0.0 if T.soin > 0.5 else 0.045); T.tenu = absf(d) > 0.01; T.cu.x += clampf(d / 3.2, -0.3 * dt, 0.3 * dt); if absf(T.cu.x) > 0.24: T.cu.x = 0.0

# ───── trier : enlever les cachets cassés, laisser les bons
class Trier extends Manips:
	const NB_ := 34
	var P := []; var main_: int = -1; var outil := Node3D.new(); var temps := 0.0; var err := 0; var mauvais := 0; var bac := Vector2(0.205, 0.05)
	func batir() -> void:
		nom = X.get("nom", "Trier"); depart = Vector2(0, 0.10); plan(); bx(Vector3(-0.045, 0.002, 0), Vector3(0.33, 0.004, 0.24), mt(Color(0.16, 0.18, 0.20), 0.6)); for s in [-1.0, 1.0]: bx(Vector3(-0.045 + s * 0.165, 0.007, 0), Vector3(0.004, 0.012, 0.24), mt(Color(0.7, 0.72, 0.74), 0.3, 0.9)); bx(Vector3(-0.045, 0.007, s * 0.12), Vector3(0.334, 0.012, 0.004), mt(Color(0.7, 0.72, 0.74), 0.3, 0.9))
		var ba := mt(Color(0.62, 0.14, 0.10), 0.5); ba.cull_mode = BaseMaterial3D.CULL_DISABLED; cy(Vector3(bac.x, 0.018, bac.y), 0.034, 0.036, ba, null, Basis.IDENTITY, 0.044).mesh.cap_top = false
		var c: Color = [Color(0.90, 0.36, 0.58), Color(0.36, 0.66, 0.90), Color(0.94, 0.76, 0.26)][_g.randi() % 3]
		for k in NB_:
			var x := k % 7; var z := k / 7; var p := Vector2(-0.175 + x * 0.043 + _g.randf_range(-0.010, 0.010), -0.088 + z * 0.043 + _g.randf_range(-0.010, 0.010)); var ko := k in [3, 8, 12, 19, 22, 27, 31] or _g.randf() < 0.05; var n := Node3D.new(); add_child(n); n.position = Vector3(p.x, 0.0042, p.y); n.rotation.y = _g.randf() * TAU
			if ko: for s in [-1.0, 1.0]: var me := cy(Vector3(s * 0.0045, 0.004, s * 0.002), 0.0092, 0.008, mt(c.darkened(0.45), 0.9), n, Basis.from_euler(Vector3(0.12 * s, 0, 0.25 * s))); me.mesh.radial_segments = 5
			else: i(Plateau.cachet(), Vector3.ZERO, mt(c, 0.5), Basis.from_scale(Vector3.ONE * 2.7), n)
			P.append({"n": n, "ko": ko, "la": true, "p": p}); mauvais += int(ko)
		add_child(outil); var fe := mt(Color(0.80, 0.82, 0.84), 0.2, 0.95); for s in [-1.0, 1.0]: bx(Vector3(s * 0.004, 0.034, 0.020), Vector3(0.0022, 0.0022, 0.078), fe, outil, Basis.from_euler(Vector3(1.0, 0, 0)))
		gant(outil, Vector3(0, 0.052, 0.036))
	func pas(dt: float, _v: Vector2) -> void:
		temps += dt; outil.position = Vector3(T.cu.x, 0.004 if T.tenu else 0.016, T.cu.y)
		if T.clic and main_ < 0:
			var m := 0.017; for k in P.size(): if P[k].la and P[k].p.distance_to(T.cu) < m: m = P[k].p.distance_to(T.cu); main_ = k
		if main_ >= 0:
			var x: Dictionary = P[main_]; x.p = T.cu; x.n.position = Vector3(T.cu.x, 0.022 if T.tenu else 0.0042, T.cu.y)
			if not T.tenu: if T.cu.distance_to(bac) < 0.050: x.la = false; x.n.visible = false; T.son("cachets", -10); if not x.ko: err += 1
			if not T.tenu: main_ = -1
		var r := P.filter(func(y): return y.ko and y.la).size(); av = 1.0 - float(r) / mauvais; if r == 0 and not fini: valider()
	func valider() -> void:
		if fini or main_ >= 0: return
		var r := P.filter(func(y): return y.ko and y.la).size(); q = clampf(1.05 - 0.13 * r - 0.10 * err - maxf(0.0, temps - 22.0) * 0.02, 0.05, 1.0); fini = true
	func aide() -> String: return "Attrape les cachets cassés et jette-les dans le bac rouge. Laisse les bons."
	func touches() -> String: return "Garder le clic : tenir     Lâcher : poser     E : ça ira comme ça     Échap : arrêter"
	func auto(dt: float) -> void:
		_a += dt; if main_ >= 0: T.cu = T.cu.move_toward(bac, dt * 1.2); T.tenu = T.cu.distance_to(bac) >= 0.01; return
		var L: Array = P.filter(func(y): return y.ko and y.la); if L.is_empty() or T.soin < 0.5 and L.size() < 6: valider(); return
		T.tenu = false; T.cu = T.cu.move_toward(L[0].p, dt * 1.2); if T.cu.distance_to(L[0].p) < 0.002: T.tenu = true; T.clic = true

# ───── effeuiller : enlever les feuilles, sans toucher aux têtes
class Effeuiller extends Manips:
	var F := []; var tetes := []; var outil := Node3D.new(); var la := []; var ko := 0; var temps := 0.0; var ferme := 0.0
	func batir() -> void:
		nom = X.get("nom", "Effeuiller"); oeil = Vector3(0, 0.37, 0.27); cible = Vector3(0, 0, 0.012); depart = Vector2(0.12, 0.08); plan(false); bx(Vector3(0, 0.001, 0), Vector3(0.44, 0.002, 0.29), mt(Color(0.86, 0.83, 0.74), 0.95)); var ti := mt(Color(0.34, 0.42, 0.18), 0.9); cy(Vector3(0, 0.012, 0.0), 0.0034, 0.34, ti, null, Basis(Vector3.BACK, PI / 2), 0.0022).visible = X.get("v", "") != "champi"
		if X.get("v", "") == "champi": _champi(); _ciseaux(); return
		for k in 7:
			var x := -0.150 + k * 0.047; var s := 1.0 if k % 2 else -1.0; var p := Vector2(x, s * 0.030 if k < 6 else 0.0); cy(Vector3(x - 0.005, 0.012, p.y / 2), 0.0016, 0.034, ti, null, Basis(Vector3.RIGHT, PI / 2)); tetes.append(p); var h := 3 if k < 6 else 5
			for y in h: var m := Plateau._tete((k + y) % 3); i(m, Vector3(p.x + _g.randf_range(-0.005, 0.005) + (0.012 * y - 0.02 if k == 6 else 0.0), 0.016 + 0.003 * y, p.y + s * (y * 0.007 - 0.006)), Plateau._herbe(), Basis.from_euler(Vector3(_g.randf(), _g.randf() * TAU, _g.randf())).scaled(Vector3.ONE * _g.randf_range(1.05, 1.35)))
			for z in 3: var a := (0.7 + z * 0.72) * s + _g.randf_range(-0.15, 0.15); _feuille(p, Vector2(cos(a), sin(a)), _g.randf_range(0.040, 0.054))
		_ciseaux()
	func _champi() -> void:   # une grappe : on coupe les pieds
		for k in 16: var p := Vector2(-0.15 + (k % 8) * 0.043, (-0.045 if k < 8 else 0.045) + _g.randf_range(-0.01, 0.01)); tetes.append(p + Vector2(0, -0.022)); var n := Node3D.new(); add_child(n); n.position = Vector3(p.x, 0.012, p.y); cy(Vector3.ZERO, 0.0055, 0.045, mt(Color(0.90, 0.86, 0.76), 0.9), n, Basis(Vector3.RIGHT, PI / 2), 0.0040); var s := SphereMesh.new(); s.radius = 0.0145; s.height = 0.022; s.is_hemisphere = true; s.height = 0.013; i(s, Vector3(0, 0, -0.021), mt(Color(0.62, 0.38, 0.20), 0.55), Basis(Vector3.RIGHT, -PI / 2), n); var f := Node3D.new(); add_child(f); f.position = Vector3(p.x, 0.010, p.y + 0.026); cy(Vector3.ZERO, 0.0085, 0.012, mt(Color(0.24, 0.16, 0.10), 1.0), f, Basis(Vector3.RIGHT, PI / 2)); F.append({"n": f, "p": p + Vector2(0, 0.026), "la": true, "v": Vector3.ZERO})
	func _feuille(p: Vector2, d: Vector2, l: float) -> void:
		var n := Node3D.new(); add_child(n); n.position = Vector3(p.x, 0.013, p.y); n.rotation.y = -d.angle(); var ma := mt(Color(0.22, 0.44, 0.14).lerp(Color(0.40, 0.52, 0.18), _g.randf()), 0.75); ma.cull_mode = BaseMaterial3D.CULL_DISABLED
		for k in 5: var a := (k - 2) * 0.42; i(_foliole(l * (1.0 - 0.17 * absf(k - 2))), Vector3(l * 0.42, 0.0006 * k, 0), ma, Basis(Vector3.UP, a), n)
		cy(Vector3(l * 0.2, 0, 0), 0.0008, l * 0.45, ma, n, Basis(Vector3.BACK, PI / 2)); F.append({"n": n, "p": p + d * l * 0.42, "la": true, "v": Vector3.ZERO})
	static func _foliole(l: float) -> Mesh:
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var P := []; for k in 9: var u := k / 8.0; var w := l * 0.105 * sin(PI * pow(u, 0.75)) * (1.0 if k % 2 else 0.8); P.append([Vector3(u * l, 0.004 * sin(u * 2.5), -w), Vector3(u * l, 0.004 * sin(u * 2.5) - w * 0.25, 0), Vector3(u * l, 0.004 * sin(u * 2.5), w)])
		for k in 8: for c in 2: for v in [P[k][c], P[k + 1][c], P[k + 1][c + 1], P[k][c], P[k + 1][c + 1], P[k][c + 1]]: s.add_vertex(v)
		s.generate_normals(); return s.commit()
	func _ciseaux() -> void:
		add_child(outil); var fe := mt(Color(0.80, 0.82, 0.84), 0.2, 0.95)
		for s in [-1.0, 1.0]: var n := Node3D.new(); outil.add_child(n); la.append(n); bx(Vector3(-0.004, 0, -0.014), Vector3(0.0045, 0.0016, 0.052), fe, n); bx(Vector3(0, 0, 0.028), Vector3(0.006, 0.004, 0.040), mt(Color(0.75, 0.20, 0.08), 0.5), n); to(Vector3(0, 0, 0.052), 0.008, 0.012, mt(Color(0.75, 0.20, 0.08), 0.5), n)
		gant(outil, Vector3(0, 0.012, 0.050))
	func pas(dt: float, _v: Vector2) -> void:
		temps += dt; ferme = move_toward(ferme, 1.0 if T.tenu else 0.0, dt * 9.0); for k in 2: la[k].rotation.y = (k * 2 - 1) * lerpf(0.30, 0.02, ferme)
		outil.position = Vector3(T.cu.x, 0.020, T.cu.y + 0.018)
		if T.clic:
			var b := -1; var m := 0.019; for k in F.size(): if F[k].la and F[k].p.distance_to(T.cu) < m: m = F[k].p.distance_to(T.cu); b = k
			if b >= 0: F[b].la = false; F[b].v = Vector3(_g.randf_range(-0.2, 0.2), 0.35, 0.25); T.son("clic", -8)
			else: for p in tetes: if p.distance_to(T.cu) < 0.015: ko += 1; T.son("non", -12); break
		for f in F: if not f.la and f.n.visible: f.v.y -= 2.2 * dt; f.n.position += f.v * dt; f.n.rotation.x += dt * 4; f.n.visible = f.n.position.z < 0.30 and f.n.position.y > -0.05
		var r := F.filter(func(y): return y.la).size(); av = 1.0 - float(r) / F.size(); if r == 0 and not fini: valider()
	func valider() -> void: if not fini and av > 0.3: var r := F.filter(func(y): return y.la).size(); q = clampf(1.05 - 0.8 * r / F.size() - 0.09 * ko - maxf(0.0, temps - 25.0) * 0.015, 0.05, 1.0); fini = true
	func aide() -> String: return "Coupe tous les pieds, un par un. Pas les chapeaux !" if X.get("v", "") == "champi" else "Clique sur les feuilles pour les couper. Évite les têtes."
	func touches() -> String: return "Clic : couper     E : ça ira comme ça     Échap : arrêter"
	func auto(dt: float) -> void:
		var L: Array = F.filter(func(y): return y.la); T.tenu = false; if L.is_empty() or T.soin < 0.5 and av > 0.5: valider(); return
		T.cu = T.cu.move_toward(L[0].p, dt * 1.6); if T.cu.distance_to(L[0].p) < 0.002: T.tenu = true; T.clic = true

# ───── un pot : creuser, poser la graine, recouvrir, arroser
class Pot extends Manips:
	const R := 0.105
	var te: Poudre; var gr: MeshInstance3D; var pelle := Node3D.new(); var bro := Node3D.new(); var et := 0; var trou := Vector2(0, 0); var n := 0.0; var eau := 0.0; var ch: Chute; var pen := 0.0; var _tv := 0.0; var _cal := 0.0; var gx := 0.0; var mou_ := Color(0.23, 0.145, 0.09)
	func batir() -> void:
		nom = X.get("nom", "Planter"); oeil = Vector3(0, 0.42, 0.27); cible = Vector3(0, 0.06, 0.0); bord = Rect2(-0.15, -0.13, 0.30, 0.26); depart = Vector2(0.09, 0.06); plan(false); var po := mt(Color(0.62, 0.30, 0.18), 0.9); po.cull_mode = BaseMaterial3D.CULL_DISABLED; if X.get("bac", false): po.albedo_color = Color(0.09, 0.09, 0.10)
		cy(Vector3(0, 0.05, 0), R * 0.82, 0.10, po, null, Basis.IDENTITY, R * 1.03).mesh.cap_top = false; to(Vector3(0, 0.100, 0), R * 1.0, R * 1.10, po); te = Poudre.new(Vector2(0.36, 0.225), mou_, mou_.darkened(0.45), 1.6); add_child(te); te.position.y = 0.052
		te.talus = 0.0036; te.remplir(0.035, R * 0.99); for k in 40: var a := _g.randf() * TAU; te.modeler(Vector2(cos(a), sin(a)) * _g.randf_range(0, 0.09), 0.014, _g.randf_range(-0.003, 0.004), 0.030, 0.040)
		var s := SphereMesh.new(); s.radius = 0.0052; s.height = 0.0085; gr = i(s, Vector3(0, -1, 0), mt(Color(0.62, 0.52, 0.36) if X.get("v", "") != "champi" else Color(0.92, 0.90, 0.84), 0.5)); var bo := mt(Color(0.90, 0.88, 0.80), 0.8); var sac := Node3D.new(); add_child(sac); sac.position = Vector3(-0.19, 0, 0.03); sac.rotation.y = 0.3; bx(Vector3(0, 0.003, 0), Vector3(0.062, 0.006, 0.082), bo, sac); bx(Vector3(0, 0.0065, 0.008), Vector3(0.050, 0.001, 0.044), mt(X.get("coul", Color(0.35, 0.60, 0.25)), 0.7), sac)
		add_child(pelle); var fe := mt(Color(0.70, 0.72, 0.74), 0.3, 0.9); var l := SphereMesh.new(); l.radius = 0.016; l.height = 0.009; i(l, Vector3(0, 0.004, -0.010), fe, Basis.from_scale(Vector3(1, 1, 1.7)), pelle); cy(Vector3(0, 0.022, 0.028), 0.004, 0.05, fe, pelle, Basis.from_euler(Vector3(1.0, 0, 0))); cy(Vector3(0, 0.046, 0.064), 0.0085, 0.055, tex("bois", Color(0.85, 0.66, 0.45), 6.0), pelle, Basis.from_euler(Vector3(1.0, 0, 0))); gant(pelle, Vector3(0, 0.052, 0.062))
		add_child(bro); bro.visible = false; var ve := mt(Color(0.20, 0.42, 0.62), 0.4, 0.2); cy(Vector3(0.05, 0.02, 0), 0.030, 0.06, ve, bro); cy(Vector3(-0.005, 0.030, 0), 0.0055, 0.085, ve, bro, Basis(Vector3.BACK, 0.95)); cy(Vector3(-0.042, 0.057, 0), 0.014, 0.010, ve, bro, Basis(Vector3.BACK, 0.95), 0.008); gant(bro, Vector3(0.09, 0.03, 0.01)); ch = Chute.new(Color(0.62, 0.80, 0.95), 0.0014); add_child(ch)
	func pas(dt: float, v: Vector2) -> void:
		var p := T.cu; var y := 0.045 + te.haut(p.limit_length(R * 0.9)); pelle.visible = et in [0, 2]; bro.visible = et == 3; pelle.position = Vector3(p.x, y + (0.0 if T.tenu else 0.018), p.y); pelle.rotation.y = clampf(v.x * 20, -0.4, 0.4)
		match et:
			0:
				if T.tenu and p.length() < R * 0.8 and v.length() > 0.0002: te.modeler(p, 0.021, -minf(v.length() * 0.22, 0.0022), 0.010, 0.05); te.modeler(p + Vector2(0.030, 0.0).rotated(_g.randf() * TAU), 0.012, 0.0004, 0.01, 0.046); _s("sac", -15, 0.4)
				_tv -= dt; if _tv <= 0: _tv = 0.12; var m := 1.0; for a in 5: for b in 5: var c := Vector2(a - 2, b - 2) * 0.022; var h := te.haut(c); if c.length() < R * 0.7 and h < m: m = h; trou = c
				n = clampf((0.036 - te.haut(trou)) / 0.017, 0, 1); av = 0.30 * n; if n >= 0.98: et = 1; T.son("clic", -8)
			1:
				gr.position = Vector3(p.x, y + 0.035 + 0.002 * sin(T._t * 4), p.y); if T.clic: gx = p.distance_to(trou); if gx < 0.034: et = 2; q -= clampf(gx - 0.012, 0, 0.02) * 8.0; gr.position = Vector3(p.x, y + 0.003, p.y); trou = p; T.son("cachets", -14)
				elif T.clic: T.son("non", -12)
				av = 0.34
			2:
				if T.tenu and v.length() > 0.0002: te.modeler(p, 0.026, minf(v.length() * 0.24, 0.0024), 0.010, 0.0345); _s("sac", -15, 0.4)
				n = clampf((te.haut(trou) - 0.016) / 0.0165, 0, 1); gr.visible = te.haut(trou) + 0.045 < gr.position.y + 0.004; av = 0.36 + 0.28 * n; if n >= 0.97: et = 3; T.son("clic", -8)
			3: _eau(dt, p)
		te.pas()
	func _eau(dt: float, p: Vector2) -> void:
		pen = move_toward(pen, 1.0 if T.tenu else 0.0, dt * 4); bro.position = Vector3(p.x + 0.042, 0.155, p.y); bro.rotation.z = 0.65 * pen
		if pen > 0.7:
			var b := bro.transform * Vector3(-0.047, 0.062, 0); ch.tombe(b, 0.075, 5); _cal = 0.0; _s("eau", -14, 0.9); eau += dt * 0.42 * float(Vector2(b.x, b.z).length() < R)
		elif eau > 0.15: _cal += dt; if _cal > 0.9: valider()
		var ma: ShaderMaterial = te.material_override; ma.set_shader_parameter("teinte", mou_.lerp(Color(0.075, 0.045, 0.03), clampf(eau, 0, 1))); av = 0.65 + 0.35 * clampf(eau, 0, 1); if eau > 1.35: valider()
	func valider() -> void: if et == 3 and eau > 0.15 and not fini: q = clampf(q - absf(eau - 1.0) * 0.9 + 0.08, 0.1, 1.0); fini = true
	func aide() -> String: return ["Garde le clic et gratte au milieu du pot : il faut un petit trou.", "Lâche la graine dans le trou : un clic au bon endroit.", "Garde le clic et ramène la terre par-dessus.", "Garde le clic pour arroser." + ("" if eau < 0.8 else ("  C’est bon, arrête !" if eau < 1.15 else "  Tu la noies !"))][et]
	func auto(dt: float) -> void:
		_a += dt * 7.0
		match et:
			0, 2: T.tenu = true; T.cu = trou * float(et == 2) + Vector2(cos(_a), sin(_a * 1.3)) * 0.016
			1: T.cu = T.cu.move_toward(trou, dt); T.clic = T.cu.distance_to(trou) < 0.004; T.tenu = false
			3: T.cu = Vector2(0.0, 0.0); T.tenu = eau < (0.95 if T.soin > 0.5 else 1.4)

# ───── arroser plusieurs pots d'un coup d'œil : juste ce qu'il faut dans chacun
class Arroser extends Manips:
	var P := []; var bro := Node3D.new(); var ch: Chute; var pen := 0.0
	func batir() -> void:
		nom = X.get("nom", "Arroser"); var n: int = clampi(X.get("n", 4), 1, 8); oeil = Vector3(0, 0.62, 0.52); cible = Vector3(0, 0.04, 0); bord = Rect2(-0.30, -0.20, 0.60, 0.36); depart = Vector2(0.28, 0.14); sens = 1.35; plan(false)
		for k in n: var l := mini(4, n - (k / 4) * 4); var p := Vector2((k % 4 - (l - 1) / 2.0) * 0.135, (k / 4) * 0.15 - (0.075 if n > 4 else 0.0)); var o := Node3D.new(); add_child(o); o.position = Vector3(p.x, 0, p.y); cy(Vector3(0, 0.038, 0), 0.040, 0.076, mt(Color(0.09, 0.09, 0.10), 0.7), o, Basis.IDENTITY, 0.052); var te := cy(Vector3(0, 0.0765, 0), 0.048, 0.002, mt(Color(0.30, 0.20, 0.13), 1.0), o); var pl := MeshInstance3D.new(); pl.mesh = Materiel.mesh("plant_p%d" % (1 + k % 2)); var h := pl.mesh.get_aabb().size.y; pl.scale = Vector3.ONE * (0.12 / maxf(0.05, h)); pl.position.y = 0.03; pl.rotation = Vector3(0.12, k * 1.7, 0.18); o.add_child(pl); P.append({"p": p, "x": 0.0, "te": te, "pl": pl})
		add_child(bro); var ve := mt(Color(0.20, 0.42, 0.62), 0.4, 0.2); cy(Vector3(0.06, 0.02, 0), 0.036, 0.07, ve, bro); cy(Vector3(-0.005, 0.036, 0), 0.0065, 0.10, ve, bro, Basis(Vector3.BACK, 0.95)); cy(Vector3(-0.050, 0.068, 0), 0.017, 0.012, ve, bro, Basis(Vector3.BACK, 0.95), 0.010); gant(bro, Vector3(0.10, 0.03, 0.01)); ch = Chute.new(Color(0.62, 0.80, 0.95), 0.0016); add_child(ch)
	func pas(dt: float, _v: Vector2) -> void:
		pen = move_toward(pen, 1.0 if T.tenu else 0.0, dt * 4); bro.position = Vector3(T.cu.x + 0.05, 0.215, T.cu.y); bro.rotation.z = 0.65 * pen
		if pen > 0.7: var b := bro.transform * Vector3(-0.055, 0.074, 0); ch.tombe(b, 0.078, 5); _s("eau", -14, 0.9); for x in P: if Vector2(b.x, b.z).distance_to(x.p) < 0.055: x.x += dt * 1.1
		var bon := 0; for x in P: var e := clampf(x.x, 0, 1); (x.te.material_override as StandardMaterial3D).albedo_color = Color(0.30, 0.20, 0.13).lerp(Color(0.08, 0.05, 0.035), e); x.pl.rotation.x = lerpf(0.12, 0.0, e); x.pl.rotation.z = lerpf(0.18, 0.0, e); bon += int(x.x >= 0.8)
		av = P.reduce(func(s, x): return s + minf(1.0, x.x / 0.8), 0.0) / P.size(); if bon == P.size() and not T.tenu and not fini: q = clampf(1.05 - P.reduce(func(s, x): return s + maxf(0.0, x.x - 1.35), 0.0) / P.size(), 0.3, 1.0); fini = true
	func aide() -> String: return "Garde le clic au-dessus de chaque pot jusqu’à ce que la terre soit bien sombre, puis lâche."
	func auto(dt: float) -> void:
		for x in P: if x.x < 0.9: T.cu = T.cu.move_toward(x.p, dt * 1.4); T.tenu = T.cu.distance_to(x.p) < 0.01; return
		T.tenu = false

# ───── rouler un joint : effriter, répartir, rouler, coller
class Joint extends Manips:
	const NBR := 24
	const LG := 0.150; const LA := 0.075
	var et := 0; var B := []; var pap: MeshInstance3D; var he: MultiMeshInstance3D; var mou: Node3D; var cap_: Node3D; var tour := 0.0; var _ang := 0.0; var roule := 0.0; var brus := 0.0; var col := 0.0; var fil := Node3D.new(); var ecart := 1.0; var gr := []; var ma_h: Material; var _r0 := -1.0; var mains := Node3D.new(); var joint_: Node3D; var _fl := 0.0; var gm: Node3D
	func batir() -> void:
		nom = "Rouler"; oeil = Vector3(0, 0.31, 0.235); cible = Vector3(0, 0, 0.012); ouverture = 38; depart = Vector2(0.03, 0); plan(false); bx(Vector3(0, 0.002, 0.0), Vector3(0.36, 0.004, 0.21), tex("cuir", Color(0.62, 0.42, 0.28), 5.0, 0.7)); for k in NBR: B.append(0.0)
		var ac := mt(Color(0.62, 0.64, 0.66), 0.25, 0.95); mou = Node3D.new(); add_child(mou); mou.position = Vector3(0, 0.004, 0); cy(Vector3(0, 0.014, 0), 0.048, 0.028, ac, mou); cy(Vector3(0, 0.0285, 0), 0.043, 0.001, mt(Color(0.18, 0.22, 0.08), 1.0), mou); cap_ = Node3D.new(); mou.add_child(cap_); cap_.position.y = 0.030; cy(Vector3(0, 0.010, 0), 0.049, 0.018, ac, cap_); to(Vector3(0, 0.019, 0), 0.034, 0.038, mt(Color(0.42, 0.44, 0.46), 0.3, 0.9), cap_); for k in 24: bx(Vector3(cos(k * TAU / 24) * 0.049, 0.010, sin(k * TAU / 24) * 0.049), Vector3(0.002, 0.016, 0.002), mt(Color(0.42, 0.44, 0.46), 0.3, 0.9), cap_, Basis(Vector3.UP, -k * TAU / 24))
		gm = gant(cap_, Vector3(0, 0.030, 0.012))
		pap = MeshInstance3D.new(); var mp := mt(Color(0.95, 0.93, 0.87), 0.95); mp.cull_mode = BaseMaterial3D.CULL_DISABLED; pap.material_override = mp; add_child(pap); pap.position = Vector3(0, 0.0045, 0); pap.visible = false; ma_h = Plateau._herbe()
		he = MultiMeshInstance3D.new(); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = Plateau._tete(1); m.instance_count = 420; he.multimesh = m; he.material_override = ma_h; add_child(he); he.visible = false; for k in 420: gr.append([_g.randf(), _g.randf_range(-1, 1), _g.randf(), _g.randf() * TAU, _g.randf_range(0.14, 0.30)])
		add_child(fil); fil.visible = false; cy(Vector3.ZERO, 0.0050, 0.022, mt(Color(0.80, 0.66, 0.42), 0.9), fil, Basis(Vector3.BACK, PI / 2)); add_child(mains); mains.visible = false; gant(mains, Vector3(-0.045, 0.012, 0.030), Basis(Vector3.UP, 0.3)); gant(mains, Vector3(0.045, 0.012, 0.030), Basis(Vector3.UP, -0.3))
	func pas(dt: float, v: Vector2) -> void:
		var p := T.cu
		match et:
			0:
				var a := p.angle(); var d := wrapf(a - _ang, -PI, PI) if p.length() > 0.012 else 0.0; _ang = a; T.cu = p.limit_length(0.075); if T.tenu: tour += absf(d) / TAU; cap_.rotation.y -= d; if absf(d) > 0.03: _s("crochet", -16, 0.16)
				av = clampf(tour / 4.0, 0, 1) * 0.25; if tour >= 4.0: et = 1; gm.visible = false; mou.position = Vector3(-0.20, 0.004, -0.09); mou.scale = Vector3.ONE * 0.85; pap.visible = true; he.visible = true; fil.visible = true; mains.visible = true; T.son("sac", -10); for k in NBR: B[k] = 3.4 * exp(-pow((k - 7.5) / 2.6, 2)) + 1.6 * exp(-pow((k - 16.0) / 1.8, 2)); _dessin()
			1:
				if T.tenu and absf(v.x) > 0.00003: _etale(p, v)
				var s := 0.0; for x in B: s += x
				var mo := s / NBR; ecart = 0.0; for x in B: ecart += absf(x - mo) / mo / NBR
				av = 0.25 + 0.25 * clampf((1.0 - ecart) / 0.82, 0, 1); if ecart < 0.17: valider()
				mains.position = Vector3(p.x, 0.012 if T.tenu else 0.022, p.y)
			2:
				if T.tenu: var w := absf(v.y); roule = clampf(roule + w * 1.25, 0, 1); _fl = lerpf(_fl, w / maxf(dt, 0.001), 1 - exp(-dt * 8)); if _fl > 0.85: brus += dt
				if T.tenu and absf(v.y) > 0.0004: _s("sac", -20, 0.3)
				mains.position = Vector3(0, 0.014, 0.012 * sin(p.y * 40)); pap.position.z = 0.010 * sin(p.y * 40); he.position.z = pap.position.z; fil.position.z = pap.position.z; av = 0.50 + 0.30 * roule; _dessin(); if roule >= 1.0: et = 3; T.cu = Vector2(-0.10, 0.02); T.son("clic", -8)
			3:
				if T.tenu and v.x > 0 and absf(p.x - (-0.075 + 0.15 * col)) < 0.045: col = clampf(col + v.x / 0.15, 0, 1); _s("sac", -22, 0.4)
				elif T.tenu and v.x > 0.0004 and col < 0.05: T.cu.x = -0.085
				mains.position = Vector3(-0.075 + 0.15 * col + 0.03, 0.016, 0.012); av = 0.80 + 0.20 * col; if col >= 0.98 and not fini: q = clampf(1.0 - ecart * 0.9 - brus * 0.35, 0.1, 1.0); fini = true; _fait()
	func _etale(p: Vector2, v: Vector2) -> void:
		var k := int((p.x + LG / 2) / LG * NBR); var d := 1 if v.x > 0 else -1
		for w in range(-1, 2):
			var a := k + w; if a < 0 or a >= NBR: continue
			var b := clampi(a + d, 0, NBR - 1); var x: float = maxf(0.0, B[a] - B[b] * 0.55) * clampf(absf(v.x) * 42.0, 0, 0.5); B[a] -= x; B[b] += x
		_dessin(); _s("sac", -20, 0.3)
	func _dessin() -> void:   # le papier se referme autour de l'herbe
		if absf(_r0 - roule) > 0.004: _r0 = roule; pap.mesh = _feuille(roule)
		var r := _ray(roule); var tot := 0.0; for x in B: tot += x
		for k in 420:
			var g: Array = gr[k]; var c := (g[0] * tot) as float; var n := 0; while n < NBR - 1 and c > B[n]: c -= B[n]; n += 1
			var x := -LG / 2 + 0.012 + (n + c / maxf(0.001, B[n])) / NBR * (LG - 0.016); var h: float = B[n]; var plat := Vector3(x, 0.0012 + 0.0042 * g[2] * sqrt(h) * (1.0 - absf(g[1]) * 0.7), g[1] * 0.012 * (0.6 + 0.35 * h)); var ro := Vector3(x, r + (g[2] - 0.5) * r * 1.2 * (1 - absf(g[1])), g[1] * r * 0.72)
			he.multimesh.set_instance_transform(k, Transform3D(Basis(Vector3(0.6, 0.8, 0).normalized(), g[3]).scaled(Vector3.ONE * g[4] * lerpf(1.0, 0.75, roule)), plat.lerp(ro, smoothstep(0.15, 0.85, roule))))
		fil.position.x = -LG / 2 + 0.008; fil.position.y = 0.0045 + lerpf(0.0052, r, roule)
	static func _ray(u: float) -> float: return lerpf(0.030, 0.0060, smoothstep(0.0, 1.0, u))
	static func _feuille(u: float) -> Mesh:
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 40; var P := []; var r := _ray(u); var arc := smoothstep(0.0, 0.55, u)
		for k in N + 1: var w := (k / float(N) - 0.42) * LA; var a := w / r; var rr := r * (1.0 + 0.012 * maxf(0.0, absf(a) - PI)); P.append(Vector2(w, 0.25 * w * w * 4.0).lerp(Vector2(sin(a) * rr, r - cos(a) * rr), arc) if absf(a) < TAU else Vector2(sin(a) * rr, r - cos(a) * rr))
		for k in N: for x in 6: var x0 := -LG / 2 + x * LG / 6; var x1 := x0 + LG / 6; for v in [[x0, k], [x1, k], [x1, k + 1], [x0, k], [x1, k + 1], [x0, k + 1]]: s.set_smooth_group(0); s.add_vertex(Vector3(v[0], maxf(0.0002, P[v[1]].y), P[v[1]].x))
		s.generate_normals(); return s.commit()
	func _fait() -> void: mains.visible = false; T.son("ok", -8)
	func valider() -> void: if et == 1 and ecart < 0.75: et = 2; T.cu = Vector2.ZERO; mains.visible = true; T.son("clic", -8)
	func aide() -> String: return ["Garde le clic et tourne le moulin.", "Garde le clic et va de gauche à droite : répartis bien l’herbe sur la feuille." + ("  E : ça ira" if ecart < 0.75 else ""), "Garde le clic, monte et descends doucement : la feuille s’enroule." if _fl < 0.85 or not T.tenu else "Doucement, tu vas la déchirer", "Garde le clic et passe une fois de gauche à droite pour coller."][et]
	func auto(dt: float) -> void:
		_a += dt; T.tenu = true
		match et:
			0: T.cu = Vector2(cos(_a * 9), sin(_a * 9)) * 0.05
			1: var g := 0.0; var s := 0.0; for x in B: s += x
			2: T.cu.y = 0.05 * sin(_a * (7.0 if T.soin > 0.5 else 26.0))
			3: T.cu.x = T.cu.x + dt * 0.22 if T.cu.x < 0.1 else -0.1
		if et == 1:   # du bin le plus plein vers le plus vide
			var a := 0; var b := 0; for k in NBR: if B[k] > B[a]: a = k
			for k in NBR: if B[k] < B[b]: b = k
			var d := signf(b - a); T.cu = Vector2(-LG / 2 + (a + 0.5) / NBR * LG - d * 0.006, 0); _etale(T.cu + Vector2(d * 0.006, 0), Vector2(d * 0.010, 0)); if T.soin < 0.5 and ecart < 0.7: valider()

# ───── la poudre : on en verse, on fait ses traces comme on veut, puis on se penche
class Traces extends Manips:
	const DOSE := 0.075         # somme des hauteurs d'une trace ordinaire
	var po: Poudre; var et := 0; var poc := Node3D.new(); var car := Node3D.new(); var bil := Node3D.new(); var mi: MeshInstance3D; var verse := 0.0; var maxi_ := 4.0; var ang := 0.0; var L := []; var _tl := 0.0; var pris := 0.0; var pen := 0.0; var ch: Chute; var MIR := Vector2(0.30, 0.1875); var ou := 0.0; var _cal := 0.0; var _nez := 0.0; var g1: Node3D; var g2: Node3D
	func batir() -> void:
		nom = X.get("nom", "Ouvrir le pochon"); oeil = Vector3(0, 0.30, 0.235); cible = Vector3(0.0, 0, 0.012); ouverture = 40; depart = Vector2(0.07, 0.02); bord = Rect2(-0.17, -0.11, 0.34, 0.22); sens = 0.62; maxi_ = clampf(X.get("max", 4.0), 1.0, 6.0); barre = false; plan(false)
		mi = bx(Vector3(0, 0.003, 0), Vector3(0.312, 0.006, 0.20), mt(Color(0.05, 0.05, 0.055), 0.35)); bx(Vector3(0, 0.0063, 0), Vector3(0.300, 0.001, 0.188), mt(Color(0.24, 0.28, 0.32), 0.12, 0.35)); po = Poudre.new(MIR); po.material_override.set_shader_parameter("echelle", 1.5); po.position.y = 0.0069; add_child(po)
		add_child(poc); var pl := mt(Color(0.86, 0.90, 0.94), 0.12, 0.0, 0.34); pl.cull_mode = BaseMaterial3D.CULL_DISABLED; bx(Vector3(0, 0.022, 0), Vector3(0.038, 0.046, 0.009), pl, poc); i(Plateau.tas(), Vector3(0, 0.002, 0), mt(Color(0.95, 0.95, 0.93), 0.95), Basis.from_scale(Vector3(0.017, 0.026, 0.0045)), poc); bx(Vector3(0, 0.0455, 0), Vector3(0.039, 0.003, 0.0098), mt(Color(0.25, 0.55, 0.85), 0.4), poc); g1 = gant(poc, Vector3(0.010, 0.020, 0.012))
		add_child(car); bx(Vector3(0, 0.0215, 0), Vector3(0.0009, 0.043, 0.0685), mt(Color(0.08, 0.10, 0.16), 0.3), car); bx(Vector3(0.0006, 0.026, 0.018), Vector3(0.0004, 0.009, 0.011), mt(Color(0.85, 0.70, 0.35), 0.3, 0.9), car); bx(Vector3(-0.0006, 0.030, 0), Vector3(0.0003, 0.007, 0.0685), mt(Color(0.75, 0.62, 0.25), 0.4), car); g2 = gant(car, Vector3(0.0, 0.046, 0.016)); car.visible = false
		add_child(bil); cy(Vector3(0, 0.040, 0), 0.0042, 0.078, mt(Color(0.62, 0.70, 0.55), 0.9), bil); cy(Vector3(0, 0.0005, 0), 0.0030, 0.0012, mt(Color(0.08, 0.09, 0.07), 1.0), bil); bil.visible = false; ch = Chute.new(Color(0.95, 0.95, 0.93), 0.0007); add_child(ch)
	func doses() -> float: return po.masse() / DOSE
	func pas(dt: float, v: Vector2) -> void:
		var p := T.cu; _tl -= dt
		match et:
			0:   # ouvrir : tirer la languette d'un coup sec vers la droite
				poc.position = Vector3(0.0, 0.050, 0.03); if T.tenu: ou = clampf(ou + maxf(0.0, v.x) * 14.0, 0, 1); (poc.get_child(2) as MeshInstance3D).position.x = 0.026 * ou; (poc.get_child(2) as MeshInstance3D).scale.x = 1.0 - 0.75 * ou; if ou >= 1.0: et = 1; nom = "Verser"; T.son("sac", -8); T.cu = Vector2(0.03, 0)
			1:
				pen = move_toward(pen, 1.0 if T.tenu else 0.0, dt * 4); poc.position = Vector3(p.x, 0.052, p.y); poc.rotation.x = 0.0; poc.rotation.z = 2.3 * pen; var b := poc.transform * Vector3(0, 0.046, 0)
				if pen > 0.6 and verse < maxi_: var x := dt * 1.15 * (pen - 0.5) * 2; verse += x; po.verser(Vector2(b.x, b.z), x * DOSE, 0.004); ch.tombe(b, 0.007, 2); _s("renifle_court", -30, 0.6)
			2:
				ang += T.roue * 0.26; car.rotation.y = -ang; car.position = Vector3(p.x, 0.0072 if T.tenu else 0.0165, p.y); car.rotation.z = clampf(-v.x * 30.0, -0.30, 0.30) if T.tenu else 0.12
				if T.tenu and v.length() > 0.00004: var g := po.pousser(p - v, v, Vector2(sin(-ang), cos(ang)), 0.0335); if g > 0.002: _s("crochet", -24, 0.16)
				if _tl <= 0: _tl = 0.3; L = lignes()
			3:
				bil.position = Vector3(p.x, 0.0085 + (0.0 if T.tenu else 0.012), p.y); bil.rotation = Vector3(0.55, 0, 0.25)
				if T.tenu: var g := po.aspirer(p, 0.0068, 1.0 - exp(-dt * 26.0)) / DOSE; pris += g; _nez = maxf(0.0, _nez - dt) if g < 0.002 else 0.3; if g > 0.002: _s("renifle", -6, 1.1)
				if _tl <= 0: _tl = 0.4; L = lignes(); if doses() < 0.06 and pris > 0: valider()
		po.pas()
	## ce qui ressemble à une trace : assez de poudre, et bien plus longue que large
	func lignes() -> Array: return po.tas().filter(func(t): return t.m > DOSE * 0.18 and t.l > t.e * 2.0)
	func valider() -> void:
		match et:
			1: if verse > 0.12: et = 2; nom = "Faire ses traces"; g1.visible = false; poc.position = Vector3(-0.185, 0.0, -0.05); poc.rotation = Vector3(-PI / 2 + 0.2, 0.4, 0); car.visible = true; T.cu = Vector2(0.10, 0.0); T.son("carte", -8)
			2: et = 3; nom = "Se pencher"; g2.visible = false; car.position = Vector3(0.19, 0.0005, 0.06); car.rotation = Vector3(0, 0.4, PI / 2); bil.visible = true; T.son("billets", -12); L = lignes()
			3: if not fini: q = clampf(pris / 1.5, 0, 1); X.pris = pris; X.reste = maxf(0.0, maxi_ - verse) + doses(); fini = true
	func echap() -> bool:   # en pleine prise, Échap s'arrête là et garde ce qui est déjà pris
		if pris <= 0.05: return false
		valider(); return true
	func aide() -> String:
		var n := L.size()
		return ["Garde le clic et tire vers la droite pour ouvrir.", "Garde le clic pour verser où tu veux : %s.   E quand tu en as assez" % _qte(verse), "Garde le clic et pousse la poudre avec la carte. %s   E quand c’est prêt" % ("%d trace%s" % [n, "s" if n > 1 else ""] if n else "Un tas, pour l’instant."), "Garde le clic et suis la trace. %s prise%s.   E pour t’arrêter" % [_qte(pris), "" if pris < 2 else "s"]][et]
	static func _qte(x: float) -> String: return "un peu" if x < 0.35 else ("une demi-dose" if x < 0.75 else "%s dose%s" % [("%.1f" % x).trim_suffix(".0").replace(".", ","), "s" if x >= 2 else ""])
	func touches() -> String: return "Clic gauche : agir     Molette : tourner la carte     E : passer à la suite     Échap : %s" % ("arrêter là" if pris > 0.05 else "ranger")
	func auto(dt: float) -> void:
		_a += dt; T.tenu = true
		match et:
			0: T.cu.x = T.cu.x + dt * 0.4 if T.cu.x < 0.15 else -0.1
			1: T.cu = Vector2(0.036 + 0.035 * sin(_a * 5), 0.02 * cos(_a * 3)); if verse >= minf(maxi_, 2.0): T.tenu = false; valider()
			2:   # pousser depuis la gauche, puis depuis la droite, sur deux colonnes
				var c := int(_a / 0.9) % 4; var u := fmod(_a, 0.9) / 0.9; var cx: float = [-0.035, -0.035, 0.035, 0.035][c]; var s := 1.0 if c % 2 == 0 else -1.0; T.cu = Vector2(cx - s * lerpf(0.034, 0.006, u), 0.0); T.tenu = u > 0.05; if _a > 9.0: _a = 0; valider()
			3:
				var K := po.tas(0.0004); if K.is_empty() or _a > 14.0: valider(); return
				var t: Dictionary = K[0]; T.cu = t.p + t.d * t.l * 0.55 * sin(_a * 5.0)
