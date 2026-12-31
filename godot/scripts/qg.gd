class_name QG extends Node3D
## Ce qui vit dans le QG : les plants qui poussent, les lots sur les tables, la marchandise sur les étagères, les bijoux sous verre, les liasses, et le grand tableau des affaires.
## Le décor fixe vient de tools/art/lieu_planque.py ; les objets, de Materiel. Refait seulement quand quelque chose change (montrer).
const RANGS := [-18.7, -16.9, -15.1, -10.2]
var decor
var vivants := Node3D.new()
var ecran: SubViewport
var tab: TableauAffaires
var _signe := 0
var _st := 0
var _t := 0.0
var _im := 0
static func _m(c: Color, r := 0.5, m := 0.0, e := 0.0) -> StandardMaterial3D: var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = r; a.metallic = m; a.emission_enabled = e > 0; a.emission = c; a.emission_energy_multiplier = e; return a
func _b(t: Vector3, p: Vector3, m: Material, n: Node3D = self, r := 0.0) -> MeshInstance3D: var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = t; b.material = m; i.mesh = b; i.transform = Transform3D(Basis(Vector3.UP, r), p); i.layers = 2; n.add_child(i); return i
func _cy(ray: float, h: float, p: Vector3, m: Material, n: Node3D = self, haut := -1.0) -> void: var i := MeshInstance3D.new(); var b := CylinderMesh.new(); b.bottom_radius = ray; b.top_radius = ray if haut < 0 else haut; b.height = h; b.radial_segments = 20; b.material = m; i.mesh = b; i.position = p; i.layers = 2; n.add_child(i)
func _lum(p: Vector3, c: Color, f: float, r: float) -> void: var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = f; l.omni_range = r; l.light_specular = 0.3; l.light_volumetric_fog_energy = 1.4; add_child(l)
func _init(d) -> void: decor = d; name = "QG"
func _ready() -> void:
	add_child(vivants); ecran = SubViewport.new(); ecran.size = Vector2i(TableauAffaires.T); ecran.disable_3d = true; ecran.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(ecran); tab = TableauAffaires.new(); ecran.add_child(tab)
	var q := MeshInstance3D.new(); var pm := QuadMesh.new(); pm.size = Vector2(5.72, 2.156); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = ecran.get_texture(); m.albedo_color = Color(1.12, 1.12, 1.12); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; pm.material = m; q.mesh = pm; q.position = Vector3(-1.7, 2.2, -5.87); q.layers = 2; add_child(q)
	for z in [2.4, 3.65, 4.9]: for x in RANGS: _b(Vector3(0.40, 0.02, 1.06), Vector3(x, 2.555, z), _m(Color(1.0, 0.34, 0.80), 0.5, 0, 4.0))
	for x in [-17.8, -10.6]: _lum(Vector3(x, 2.0, 3.6), Color(1.0, 0.36, 0.80), 2.2, 4.6)
	_lum(Vector3(-14.9, 2.0, 3.6), Color(1.0, 0.36, 0.80), 2.0, 3.6); _lum(Vector3(-16.5, 2.2, -3.4), Color(0.86, 0.94, 1.0), 1.4, 4.8)
	# la porte de la chambre forte, grande ouverte
	Materiel.poser(self, "porte_coffre", Vector3(4.15, 0.02, 5.25), PI / 2 - 0.22, 0.96)
	# le salon : un trait de lumière violet, une enseigne
	for p in [Vector3(-8.88, 2.66, 9.1)]: _b(Vector3(0.03, 0.03, 5.6), p, _m(Color(0.62, 0.30, 1.0), 0.5, 0, 5.0))
	_b(Vector3(6.4, 0.03, 0.03), Vector3(-5.7, 2.66, 11.90), _m(Color(0.62, 0.30, 1.0), 0.5, 0, 5.0)); _lum(Vector3(-6.0, 2.4, 10.6), Color(0.66, 0.36, 1.0), 1.3, 4.6); _lum(Vector3(-3.1, 2.0, 10.2), Color(1.0, 0.72, 0.42), 0.9, 2.6)
	for q2 in [["CULTURE", Vector3(-12.3, 2.62, 1.0 - 0.06), PI, Color(1.0, 0.62, 0.90)], ["LABO", Vector3(-12.3, 2.62, -1.0 + 0.06), 0.0, Color(0.72, 0.90, 1.0)], ["CHAMBRE FORTE", Vector3(2.4, 2.66, 5.82), PI, Color(0.95, 0.80, 0.52)], ["PRIVÉ", Vector3(-6.6, 2.72, 5.82), PI, Color(0.80, 0.60, 1.0)]]:
		var l := Label3D.new(); l.text = q2[0]; l.font = Hud.T2; l.font_size = 72; l.pixel_size = 0.0026; l.position = q2[1]; l.rotation.y = q2[2]; l.modulate = q2[3] * 1.4; l.outline_size = 0; add_child(l)
	# le bar du salon : de vraies bouteilles, toutes différentes, des verres, et le tapis
	var S := {}; for y in 3: for i in 17: var j := (i * 7 + y * 5) % 12; var n: String = "bout%d" % j if j < 10 else ("champagne" if j == 10 else "verre_v"); S[n] = S.get(n, []) + [Transform3D(Basis(Vector3.UP, -PI / 2 + 0.12 * ((i * 5) % 3 - 1)), Vector3(-2.54, 1.582 + y * 0.40, 9.10 + i * 0.137))]
	for i in 6: var n: String = ["verre_w", "verre_m", "verre_h"][i % 3]; S[n] = S.get(n, []) + [Transform3D(Basis.IDENTITY, Vector3(-2.62 - 0.12 * (i % 2), 1.10, 9.2 + i * 0.11))]
	S["bout3"] = S.get("bout3", []) + [Transform3D(Basis(Vector3.UP, 0.6), Vector3(-6.3, 0.42, 9.0))]; for n in S: Materiel.semer(self, n, S[n])
	Piece.carpette(self, Vector3(-5.8, 0.016, 9.4), Vector2(4.3, 3.4))
	_rideau(); _labo(); montrer(); for pl in Plateau.AU_QG: Plateau.servir(self, pl[0], pl[1], pl[2], 2)
## le rideau de fer du garage, lame par lame, avec sa barre, sa poignée et son verrou
func _rideau() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3(3.92, 0.098, 0.018); b.material = _m(Color(0.40, 0.42, 0.44), 0.42, 0.55); mm.mesh = b; mm.instance_count = 31
	for i in 31: mm.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(9.6, 0.16 + i * 0.094, 6.03)))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.layers = 2; add_child(n); var no := _m(Color(0.05, 0.05, 0.055), 0.5, 0.4); var fe := _m(Color(0.72, 0.74, 0.76), 0.3, 0.9); var ja := _m(Color(0.86, 0.62, 0.05), 0.5)
	_b(Vector3(3.94, 0.11, 0.05), Vector3(9.6, 0.056, 6.02), no); for i in 13: _b(Vector3(0.15, 0.085, 0.004), Vector3(7.80 + i * 0.30, 0.056, 5.993), ja)
	for x in [8.7, 10.5]: _b(Vector3(0.22, 0.03, 0.05), Vector3(x, 0.52, 5.985), fe)
	_b(Vector3(0.16, 0.09, 0.03), Vector3(9.6, 0.98, 6.0), fe); _b(Vector3(1.1, 0.02, 0.02), Vector3(9.6, 0.98, 6.0), fe)
## le matériel qui ne bouge pas : verrerie, presses, bidons, balances
func _labo() -> void:
	Materiel.poser(self, "labo_kit", Vector3(-18.1, 0.915, -3.30), 0.0); Materiel.poser(self, "labo_kit", Vector3(-10.3, 0.915, -3.32), PI, 0.72)
	for i in 5: Materiel.poser(self, ["fiole", "becher", "eprouvette"][i % 3], Vector3(-18.9 + i * 0.34, 0.92, -5.66), i * 1.1)
	for i in 9: Materiel.poser(self, ["becher", "fiole", "eprouvette"][i % 3], Vector3(-18.9 + i * 0.52, 1.575, -5.78), i * 0.7, 0.9); if i % 2: Materiel.poser(self, "fiole", Vector3(-18.7 + i * 0.5, 1.975, -5.78), i)
	Materiel.poser(self, "presse", Vector3(-14.5, 0.92, -5.62), 0.3)
	var bl := _m(Color(0.10, 0.28, 0.55), 0.45); var bc := _m(Color(0.86, 0.87, 0.88), 0.5); var no := _m(Color(0.05, 0.05, 0.055), 0.5); var fe := _m(Color(0.76, 0.78, 0.80), 0.24, 0.9)
	for i in 4: _cy(0.28, 0.86, Vector3(-19.55, 0.44, -4.6 + i * 0.66), [bl, bc][i % 2]); _cy(0.29, 0.03, Vector3(-19.55, 0.88, -4.6 + i * 0.66), no); _cy(0.05, 0.05, Vector3(-19.45, 0.91, -4.6 + i * 0.66), fe)
	for x in [-16.6, -14.75]: _b(Vector3(0.26, 0.06, 0.24), Vector3(x, 0.945, -3.0), no); _b(Vector3(0.21, 0.012, 0.19), Vector3(x, 0.982, -3.01), fe); _b(Vector3(0.10, 0.03, 0.004), Vector3(x, 0.945, -2.878), _m(Color(0.3, 1.0, 0.45), 0.5, 0, 3.0)); Materiel.poser(self, "coke_tas", Vector3(x, 0.99, -3.01), x, 0.36)
	# le matériel de culture : sacs de terre, arrosoirs, bidons d'engrais
	for i in 3: _b(Vector3(0.62, 0.16, 0.42), Vector3(-13.9, 0.08 + i * 0.16, 5.55), _m(Color(0.14, 0.30, 0.16) if i % 2 else Color(0.20, 0.16, 0.12), 0.8), self, 0.06 * i)
	for i in 3: _cy(0.09, 0.26, Vector3(-11.4 + i * 0.22, 0.13, 5.62), [bl, bc, _m(Color(0.75, 0.42, 0.10), 0.5)][i])
	# la chambre forte : caisses et sacs qui ne servent qu'au décor sont remplacés par le vrai butin (montrer)
	for i in 4: _b(Vector3(0.55, 0.012, 0.5), Vector3(1.0 + i * 0.55, 0.958, 7.55), _m(Color(0.02, 0.02, 0.025), 0.9)); _b(Vector3(0.55, 0.012, 0.5), Vector3(1.0 + i * 0.55, 0.958, 8.85), _m(Color(0.02, 0.02, 0.025), 0.9))
## le palier 2 : le labo et la culture refaits à neuf. Des murs blancs et lisses, des traits de lumière, un sol clair, un plan de travail et deux presses de plus
func _refait() -> void:
	var bl := _m(Color(0.90, 0.91, 0.92), 0.28); var li := _m(Color(0.86, 0.95, 1.0), 0.5, 0, 5.0); var ro := _m(Color(1.0, 0.62, 0.90), 0.5, 0, 4.0); var no := _m(Color(0.06, 0.065, 0.075), 0.3, 0.2); var fe := _m(Color(0.76, 0.78, 0.80), 0.24, 0.9); var V := vivants
	_b(Vector3(10.6, 0.92, 0.03), Vector3(-14.6, 2.62, -5.93), bl, V); _b(Vector3(10.6, 0.03, 0.05), Vector3(-14.6, 2.18, -5.91), li, V)      # le mur du fond du labo
	_b(Vector3(0.03, 0.92, 4.8), Vector3(-19.90, 2.62, -3.5), bl, V); _b(Vector3(0.05, 0.03, 4.8), Vector3(-19.88, 2.18, -3.5), li, V)
	_b(Vector3(0.03, 2.9, 4.8), Vector3(-19.90, 1.55, 3.6), bl, V); _b(Vector3(10.6, 2.9, 0.03), Vector3(-14.6, 1.55, 5.93), bl, V)              # la culture
	for y in [0.14, 2.96]: _b(Vector3(10.5, 0.03, 0.04), Vector3(-14.6, y, 5.905), ro, V); _b(Vector3(0.04, 0.03, 4.7), Vector3(-19.875, y, 3.6), ro, V)
	# un plan de travail de plus contre le mur, avec ses deux presses et sa balance
	_b(Vector3(2.5, 0.05, 0.62), Vector3(-12.55, 0.895, -5.60), no, V); _b(Vector3(2.44, 0.86, 0.58), Vector3(-12.55, 0.44, -5.61), bl, V); for i in 4: _b(Vector3(0.36, 0.02, 0.02), Vector3(-13.46 + i * 0.61, 0.74, -5.31), fe, V)
	for i in 2: Materiel.poser(V, "presse", Vector3(-13.3 + i * 0.85, 0.92, -5.62), 0.15 - 0.3 * i)
	_b(Vector3(0.26, 0.06, 0.24), Vector3(-11.7, 0.95, -5.55), no, V); _b(Vector3(0.21, 0.012, 0.19), Vector3(-11.7, 0.987, -5.56), fe, V); _b(Vector3(0.10, 0.03, 0.004), Vector3(-11.7, 0.95, -5.428), _m(Color(0.3, 1.0, 0.45), 0.5, 0, 3.0), V)
static func place(i: int) -> Vector3: return Vector3(RANGS[i / 4], 0.40, 2.20 + (i % 4) * 0.98) if i < 16 else Vector3(RANGS[i - 16] + 0.02, 0.40, 2.69)      # le palier 2 serre quatre pots de plus
func signe() -> int:
	var X := Usine.U("qg"); var V := Empire.V(); var B: Array = X.bacs.keys().map(func(i): return [i, roundi(X.bacs[i].t * 8), Souches.de(X.bacs[i])]); var S: Array = V.drogue.keys().map(func(d): return [d, ceili(V.drogue[d].g / 40.0)])
	return str([B, S, Palier.niv() >= 2, X.lots.keys(), Usine.cap("qg", "herbe"), Campagne.C.stock, ceili(Campagne.C.argent / 5000.0), V.montres.keys()]).hash()
func montrer() -> void:
	var s := signe(); if s == _signe: return
	_signe = s; for c in vivants.get_children(): c.queue_free()
	var X := Usine.U("qg"); var pots := []; var noir := _m(Color(0.07, 0.07, 0.08), 0.7); var terre := _m(Color(0.13, 0.085, 0.055), 1.0); var P := {"plant_p1": [], "plant_p2": [], "plant_m1": [], "plant_m2": []}
	for i in Usine.cap("qg", "herbe"):
		var p := place(i); var k := str(i)
		if not X.bacs.has(k): _cy(0.15, 0.26, p + Vector3(0, 0.13, 0), noir, vivants, 0.19); _cy(0.175, 0.012, p + Vector3(0, 0.25, 0), terre, vivants); continue
		if Souches.de(X.bacs[k]) == "champi": _cy(0.15, 0.26, p + Vector3(0, 0.13, 0), noir, vivants, 0.19); Plateau.grappe(vivants, p + Vector3(0, 0.255, 0), X.bacs[k].t, i, 0.14); continue
		var t: float = X.bacs[k].t; var pe := t < 0.45; var n: String = ("plant_p%d" if pe else "plant_m%d") % (1 + i % 2); var e := 0.55 + 0.9 * t if pe else 0.62 + 0.48 * t; P[n].append(Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * e), p))
	for n in P: Materiel.semer(vivants, n, P[n])
	if Palier.niv() >= 2: _refait()
	# les lots en cours, sur la grande table
	if Usine.lots_de("qg", "cocaine"): for i in 6: Materiel.poser(vivants, "coke_pain" if i % 3 else "coke_coupe", Vector3(-16.1 + (i % 3) * 0.42, 0.915, -3.35 + (i / 3) * 0.24), 0.1 * i)
	if Usine.lots_de("qg", "ecstasy"):
		var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.use_colors = true; var c := CylinderMesh.new(); c.top_radius = 0.011; c.bottom_radius = 0.011; c.height = 0.007; c.radial_segments = 10; var m := _m(Color.WHITE, 0.6); m.vertex_color_use_as_albedo = true; c.material = m; M.mesh = c; M.instance_count = 260
		for i in 260: M.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(-10.75 + 0.026 * (i % 20) + 0.004 * sin(i * 3.1), 0.93 + 0.007 * (i / 200), -2.98 + 0.024 * (i / 20 % 10)))); M.set_instance_color(i, [Color(0.95, 0.42, 0.66), Color(0.42, 0.72, 0.95), Color(0.98, 0.84, 0.35)][(i * 7 / 5) % 3])
		var q := MultiMeshInstance3D.new(); q.multimesh = M; q.layers = 2; vivants.add_child(q); _b(Vector3(0.58, 0.012, 0.30), Vector3(-10.5, 0.918, -2.87), _m(Color(0.85, 0.86, 0.88), 0.3, 0.8), vivants)
	# la réserve de marchandise : pains, sacs et colis, étage par étage
	var V := Empire.V(); var T := {"beuh_pain": [], "beuh_sac": [], "coke_pain": [], "colis": [], "beuh_sachet": []}; var j := 0; var tot := maxf(1.0, Empire.RESERVE[V.reserve][1]); var L := []
	for d in V.drogue: for i in clampi(ceili(V.drogue[d].g / tot * 60.0), 1, 50): L.append(d)
	for d in L.slice(0, 60):
		var et := j / 12; var co := j % 12; var p := Vector3(-19.64 + 0.24 * (co % 2) - 0.08, 0.165 + et * 0.60, -0.78 + 0.31 * (co / 2)); var r := PI / 2 + 0.12 * sin(j * 2.7); j += 1
		var n: String = {"herbe": ["beuh_sac", "beuh_pain"][j % 2], "cocaine": ["coke_pain", "colis"][j % 2], "ecstasy": "colis"}.get(d, "beuh_sachet"); T[n].append(Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * 0.92), p)); if n == "coke_pain": T[n].append(Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * 0.92), p + Vector3(0, 0.045, 0)))
	for n in T: Materiel.semer(vivants, n, T[n])
	# la chambre forte : bijoux et montres sous verre, bustes, puis les liasses et les sacs sur les étagères
	var B := []; for f in Campagne.C.stock: if Campagne.bijou(f) and f != "lingot": for z in mini(int(Campagne.C.stock[f]), 10): B.append(f)
	for i in mini(B.size(), 40):
		var il := i / 20; var c := i % 20; var o: Node3D = decor.objet("l_" + str(B[i])) if decor.objets.has("l_" + str(B[i])) else null; if o == null: continue
		o.position = Vector3(0.92 + 0.195 * (c % 10), 0.975, (7.55 if il == 0 else 8.85) - 0.14 + 0.27 * (c / 10)); o.rotation.y = PI; o.scale = Vector3.ONE * 1.25; vivants.add_child(o)
	for i in 2: Materiel.poser(vivants, "buste", Vector3(1.05 + i * 1.5, 1.252, 8.85), -0.2 + i * 0.4, 0.95)
	var a: float = Campagne.C.argent; var nb := clampi(ceili(a / 4000.0), 0, 26); var F := {"billets_pile": [], "billets_film": [], "billets_sac": []}
	for i in nb: var n: String = "billets_film" if i % 3 == 2 else "billets_pile"; F[n].append(Transform3D(Basis(Vector3.UP, PI / 2 + 0.1 * sin(i * 5.1)), Vector3(4.66, 0.79 + 0.65 * (i % 2), 7.15 + 0.27 * (i / 2))))
	for i in clampi(int(a / 40000.0), 0, 4): F.billets_sac.append(Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(4.62, 0.10, 7.3 + i * 0.85)))
	for n in F: Materiel.semer(vivants, n, F[n])
	if a > 400000.0: Materiel.poser(vivants, "billets_caisse", Vector3(-0.8, 0, 11.4), 0.2)
	if a > 1000000.0: Materiel.poser(vivants, "billets_tas", Vector3(-0.3, 0, 10.3), 0.6, 1.15)
	for i in mini(6, int(Campagne.C.stock.get("tableau", 0)) + int(Campagne.C.stock.get("divers", 0))): Materiel.poser(vivants, "colis", Vector3(4.65, 2.09, 7.3 + i * 0.5), i)
func _process(dt: float) -> void:
	_im += 1; _t -= dt; if _t > 0: return
	_t = 0.5; montrer(); var s := Affaires.signe(); if s != _st: _st = s; tab.queue_redraw(); ecran.render_target_update_mode = SubViewport.UPDATE_ONCE
