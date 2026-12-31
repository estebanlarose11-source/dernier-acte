class_name Rue extends Node3D
## L'extérieur : immeubles, arbres, réverbères, mobilier, voitures garées (assets/decor/rue.glb, tools/art/rue.py). Éclairé par shaders/rue.gdshader, sans lampe en direct.
const W := [16.5, 13.75, 19.25, 11.0, 16.5, 13.75]
var decor: Node3D
var kit := {}
var pleine: ShaderMaterial
var decoupe: ShaderMaterial
var corps := StaticBody3D.new()
var lamp: Array = []
var _s := {}   # nom -> transformations : une seule série par objet
func _init(d: Node3D) -> void: decor = d; name = "Rue"

func _ready() -> void:
	var s: Node3D = load("res://assets/decor/rue.glb").instantiate()
	for c in s.get_children(): if c is MeshInstance3D: kit[str(c.name)] = (c as MeshInstance3D).mesh
	s.free(); pleine = _mat("rue"); decoupe = _mat("rue_d"); corps.collision_layer = 1; add_child(corps)
	if decor.lieu == "banque": _place()
	else: _commerce()
	for m in [pleine, decoupe]:
		var L := PackedVector4Array(lamp); L.resize(16); m.set_shader_parameter("lampes", L); m.set_shader_parameter("nb_lampes", mini(16, lamp.size()))
	for n in _s: _serie(n, _s[n])
func _mat(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n)
	for q in [["pierre", "pierre"], ["brique", "brique"], ["enseignes", "rue_ens"], ["affiches", "affiches"], ["feuille", "rue_feuilles"], ["asphalte", "asphalte"], ["ecorce", "ecorce"]]: m.set_shader_parameter(q[0], load("res://assets/tex/%s.webp" % q[1]))
	if n == "rue": m.set_shader_parameter("salles", load("res://assets/ville/tex/vitrines.webp"))
	if decor.lieu != "banque": m.set_shader_parameter("ombre_h", 15.0)
	return m
func _serie(n: String, T: Array) -> void:
	var me: Mesh = kit[n]; var arbre := n.begins_with("arbre")
	if T.size() == 1 or n.begins_with("imm"):   # les immeubles restent à part : ceux qu'on ne voit pas ne sont pas dessinés
		for t in T: var i := MeshInstance3D.new(); i.mesh = me; i.transform = t; _regle(i, me); add_child(i)
		return
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me; m.instance_count = T.size()
	for k in T.size(): m.set_instance_transform(k, T[k])
	var i := MultiMeshInstance3D.new(); i.multimesh = m; _regle(i, me); if arbre: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(i)
func _regle(i: GeometryInstance3D, me: Mesh) -> void:
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; i.layers = 1
	for k in me.get_surface_count(): me.surface_set_material(k, decoupe if me.surface_get_material(k) == decoupe or "rue_d" in str(me.surface_get_material(k).resource_name) else pleine)
func met(n: String, x: float, z: float, r := 0.0, e := 1.0, y := 0.0) -> void:
	if not _s.has(n): _s[n] = []
	_s[n].append(Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * e), Vector3(x, y, z)))
func solide(x: float, z: float, lx: float, h: float, lz: float, r := 0.0) -> void:
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(lx, h, lz); c.shape = b; c.transform = Transform3D(Basis(Vector3.UP, r), Vector3(x, h / 2, z)); corps.add_child(c)
func immeuble(k: int, x: float, z: float, r: float, larg := 0.0, bas := true) -> void:
	var t := Transform3D(Basis(Vector3.UP, r) * Basis.from_scale(Vector3(larg / W[k] if larg > 0 else 1.0, 1, 1)), Vector3(x, 0, z))
	for n in (["imm%d_bas" % k, "imm%d_haut" % k] if bas else ["imm%d_haut" % k]): if not _s.has(n): _s[n] = []
	if bas: _s["imm%d_bas" % k].append(t)
	_s["imm%d_haut" % k].append(t)
## une rangée d'immeubles collés, de a à b le long de la rue
func rangee(suite: Array, a: float, fixe: float, r: float) -> void:
	for k in suite:
		var l: float = W[k]
		if absf(sin(r)) < 0.5: immeuble(k, a + l / 2, fixe, r)
		else: immeuble(k, fixe, a + l / 2, r)
		a += l
func reverbere(x: float, z: float, pose := true) -> void:
	if pose: met("lampadaire", x, z); solide(x, z, 0.3, 3.5, 0.3)
	lamp.append(Vector4(x, 3.5, z, 1.5))
func arbre(x: float, z: float, i: int) -> void: met("arbre%d" % (i % 2), x, z, i * 2.4, 0.92 + 0.05 * (i % 4)); met("grille_arbre", x, z); solide(x, z, 0.42, 3.0, 0.42)
func voiture(n: String, x: float, z: float, r: float) -> void:
	if not decor.objets.has(n): decor._modeles([n])
	var w := voiture_posee(decor, n, Transform3D(Basis(Vector3.UP, r), Vector3(x, 0, z))); add_child(w); var t: Vector3 = w.get_meta("t"); solide(x, z, t.x, t.y, t.z, r)
	for m: GeometryInstance3D in w.find_children("*", "GeometryInstance3D", true, false): m.visibility_range_end = 75.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var o := _ombre(t); o.position.y = 0.02; w.add_child(o)
static func voiture_posee(d: Node3D, n: String, t: Transform3D) -> Node3D:   # au sol et centrée, quel que soit le modèle
	var o: Node3D = d.objet(n); var bb := AABB(); var un := true
	for m: MeshInstance3D in o.get_children(): var a := m.transform * m.mesh.get_aabb(); bb = a if un else bb.merge(a); un = false
	var w := Node3D.new(); o.position = -Vector3(bb.get_center().x, bb.position.y, bb.get_center().z); w.add_child(o); w.transform = t; w.set_meta("t", bb.size); return w
static func _ombre(t: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(t.x + 0.9, t.z + 0.9); var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0, 0, 0, 0.75); a.albedo_texture = Monde.point(); a.render_priority = -1; q.material = a; m.mesh = q; m.layers = 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
## les anciens volumes, invisibles, arrêtent toujours le soleil comme dans la lumière calculée
func _ombres(L: Array) -> void:
	for q in L: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(q[2] - q[0], q[4], q[3] - q[1]); m.mesh = b; m.position = Vector3((q[0] + q[2]) / 2.0, q[4] / 2.0, (q[1] + q[3]) / 2.0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(m)

func _place() -> void:   # la place devant la Banque Centrale
	_ombres([[-60, 58, -34, 70, 22], [-32, 60, -12, 72, 28], [-10, 62, 14, 74, 19], [16, 60, 38, 72, 31], [40, 58, 60, 70, 24], [-60, 20, -44, 56, 20], [44, 20, 60, 56, 23], [-98, 58, -64, 72, 25], [64, 58, 96, 72, 28]])
	rangee([5, 2, 0, 1, 4, 3, 2, 0], -62.0, 57.7, PI); rangee([0, 3, 1, 4, 2], -18.0, -43.7, PI / 2); rangee([2, 4, 0, 3, 1], -18.0, 43.7, -PI / 2)
	for x in [-21.0, -9.5, 9.5, 21.0]: for z in [25.6, 54.0]: reverbere(x, z, false); solide(x, z, 0.36, 3.5, 0.36)
	for x in [-36.0, 36.0]: for z in [25.6, 54.0]: reverbere(x, z)
	var i := 0
	for x in [-31, -26.5, -15.5, 15.5, 26.5, 31]: arbre(x, 25.4, i); i += 1
	for x in [-39.5, -30.5, -25.5, -15.5, -3.5, 3.5, 15.5, 25.5, 30.5, 39.5]: arbre(x, 56.5, i); i += 1
	# le terre-plein : bouche de métro, kiosque, colonne d'affiches, bancs
	met("terre_plein", 0, 45); solide(0, 45, 27, 0.12, 6.4)
	for x in [-11.5, -4.0, 4.0, 11.5]: arbre(x, 45.6, i); i += 1
	met("kiosque", 7.6, 45.2, PI, 1, 0.12); solide(7.6, 45.2, 3.1, 2.6, 2.4); met("morris", -7.8, 44.4, 0.6, 1, 0.12); solide(-7.8, 44.4, 1.3, 4, 1.3); met("metro", 0, 45.2, PI, 1, 0.12); solide(0, 45.2, 3.0, 1.1, 5.2)
	for x in [-10.0, 10.2]: met("banc", x, 43.2, PI, 1, 0.12); solide(x, 43.2, 1.8, 0.6, 0.5)
	for x in range(-12, 13, 3): met("potelet", x, 42.1, 0, 1, 0.12)
	for x in [-18.0, 18.0]: met("corbeille", x, 25.3); solide(x, 25.3, 0.56, 1.1, 0.56); met("banc", x * 1.3, 24.9, 0); solide(x * 1.3, 24.9, 1.8, 0.6, 0.5)
	for q in [[-8.6, 26.2, 0.0], [8.6, 26.2, 0.0], [-8.6, 55.9, PI], [8.6, 55.9, PI]]: met("feu", q[0], q[1], q[2]); solide(q[0], q[1], 0.2, 3, 0.2)
	for q in [["citadine", -37.5], ["familiale", -31], ["compacte", -25.4], ["monospace", -19.2], ["berline", -12.8], ["taxi", 12.6], ["compacte", 18.6], ["citadine", 24.6], ["familiale", 31], ["monospace", 37.6]]: voiture(q[0], q[1], 53.2, PI / 2)
	# personne ne quitte la place à pied
	for q in [[0, 57.9, 120, 0.4], [-43.9, 30, 0.4, 100], [43.9, 30, 0.4, 100], [-34, 19.8, 20, 0.4], [34, 19.8, 20, 0.4]]: solide(q[0], q[1], q[2], 6, q[3])

func _commerce() -> void:
	var L: String = decor.lieu; var g := absi(hash(L)); var suites := [[0, 5, 2, 1, 4, 3], [4, 1, 0, 3, 2, 5], [2, 3, 5, 0, 1, 4]]
	rangee(suites[g % 3], -46.0, 14.9, PI)
	var ou: String = Carte.d.get("deco", {}).get("rue", "")   # la gare et le quai du port : rien de notre côté de la rue
	if ou == "" and L != "station":
		var w := 0.0
		for b in Carte.d.boxes: if b.t == "mur" and b.z1 > -0.7 and b.z1 < 0.6 and b.y0 <= 0.01 and absf(b.x0) < 12 and absf(b.x1) < 12: w = maxf(w, maxf(absf(b.x0), absf(b.x1)))
		w = float(Carte.d.get("deco", {}).get("w", w))
		var k: int = 3 if w < 6.2 else (1 if w < 7.6 else 0); if L not in ["galerie", "souveraine", "raffinerie"]: immeuble(k, 0, 0.27, 0, 2 * w, false)
		for s in [-1.0, 1.0]: var a: int = [5, 0, 1, 4][(g + int(s)) % 4]; var c: int = [2, 4, 0][(g / 7 + int(s)) % 3]; immeuble(a, s * (w + W[a] / 2), 0.24, 0, 0, false); immeuble(c, s * (w + W[a] + W[c] / 2), 0.24, 0, 0, true)
	if L == "station": rangee(suites[(g + 1) % 3], -46.0, Carte.d.bornes[1] + 1.6, 0.0)   # derrière la station : la ville, pas deux murs de brique
	if ou != "gare": for x in [-10.0, 10.0]: reverbere(x, 3.7, false)
	for x in [-19.0, 0.0, 19.0]: reverbere(x, 12.3)
	met("sol_rue", -41, 7.5); met("sol_rue", 41, 7.5)
	for i in 6: arbre([-23.0, -13.5, -6.0, 6.0, 13.5, 23.0][i], 12.4, i + g % 3)
	var V := ["citadine", "familiale", "compacte", "monospace", "berline", "taxi"]; var n := 0
	for x in [-21.5, -15.4, -9.2, 9.4, 15.6, 21.8]:
		if (g / (n + 3)) % 4: voiture(V[(g + n * 5) % 6], x, 10.35, PI / 2)
		n += 1
	var vo := 0
	for x in Carte.d.get("voisins", []): met("bout%d" % ([0, 3, 1, 6, 2, 5, 8, 4, 7][(g + vo * 2) % 9]), x, 0.31); vo += 1   # les magasins d’à côté
	if ou != "": return
	met("corbeille", 8.8, 3.6); solide(8.8, 3.6, 0.56, 1.1, 0.56); met("panneau_p", -8.4, 3.75); solide(-8.4, 3.75, 0.5, 2.5, 0.16)
