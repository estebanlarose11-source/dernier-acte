extends Node3D
## Construit l'aéroport nettoyé et l'enregistre par morceaux (voir nettoyer.py).
const D := "res://assets/aeroport/"
var S := "user://aeroport/"
var tex := {}
var vus := {}
func _ready() -> void:
	if OS.has_environment("SORTIE"): S = OS.get_environment("SORTIE") + "/"
	DirAccess.make_dir_recursive_absolute(S); var M := AeroMonde.new(); add_child(M)
	await M.construire(func(q): print("  ", q); await get_tree().process_frame)
	for n in AeroBati._m:
		var m: Material = AeroBati._m[n]; _matiere(m); if m is BaseMaterial3D and not m.emission_enabled and not (n as String).begins_with("verre"): m.albedo_color = m.albedo_color.darkened(0.42)   # la lumière de la ville est plus forte
		ResourceSaver.save(m, S + "m_%s.res" % n, ResourceSaver.FLAG_COMPRESS); m.take_over_path(D + "m_%s.res" % n)
	var br := AeroMonde.bruit(); ResourceSaver.save(br, S + "bruit.res", ResourceSaver.FLAG_COMPRESS); br.take_over_path(D + "bruit.res")
	var L := {}
	for c in M.get_children():
		var nom := String(c.name)
		if nom in ["Gros", "Details", "Petits", "Objets"]:
			for q in c.get_children(): L["%s_%s" % [nom.to_lower(), q.name]] = [q]
		elif nom in ["Sol", "Peintures", "Avions"]: L[nom.to_lower()] = [c]
		else:
			if not L.has("textes"): L.textes = []
			L.textes.append(c)
	for k in L:
		var R := Node3D.new(); R.name = k
		for q in L[k]:
			if k == "textes": q.reparent(R, false); continue
			for w in q.get_children(): q.remove_child(w); w.owner = null; R.add_child(w)
		_parcourir(R, R); var ps := PackedScene.new(); ps.pack(R); var e := ResourceSaver.save(ps, S + k + ".scn", ResourceSaver.FLAG_COMPRESS)
		print("SORTI ", k, " ", R.get_child_count(), " err ", e, " ", FileAccess.open(S + k + ".scn", FileAccess.READ).get_length() / 1024, " Ko")
	for id in ["aero/valise_rouge", "aero/valises_bleues", "rue/valise", "aero/avion"]:   # à part : les bagages des voyageurs, l'avion qui vole
		var R: Node3D = Cat.inst(id) if id != "aero/avion" else M.avions.filter(func(a): return a.id == "avion")[4].noeud.duplicate(); R.transform = Transform3D(); if R == null: print("SANS ", id); continue
		var j := Node3D.new(); j.name = "X"; j.add_child(R); R.owner = null; R.scene_file_path = ""; _parcourir(j, j); var ps := PackedScene.new(); ps.pack(j); ResourceSaver.save(ps, S + "x_%s.scn" % id.replace("/", "_"), ResourceSaver.FLAG_COMPRESS)
	var N := {}
	for v in M.niveaux: N[v.nom] = {"base": v.base, "carres": v.carres, "zones": v.zones, "murs": v.get_meta("murs")}
	var d := {"niveaux": N, "lampes": M.lampes, "portes": M.portes.map(func(p): return {"r": p.r, "axe": p.axe, "s": p.s, "bas": p.bas.nom, "haut": p.haut.nom, "o": p.get("o", Vector2.ZERO), "u": p.get("u", Vector2.ZERO)}),
		"ascenseurs": M.ascenseurs.map(func(p): return {"nom": p.nom, "x": p.x, "z": p.z, "bas": p.bas.nom, "yb": p.yb, "haut": p.haut.nom, "yh": p.yh, "ry": p.ry}),
		"gens": M.infectes.map(func(p): return [p.x, p.z, p.zone, p.n.nom]), "autos": M.vehicules.map(func(p): return [p.id, p.x, p.z, p.ry + {"+z": 0.0, "-z": PI, "+x": PI / 2, "-x": -PI / 2}.get(AeroVehicule.T.get(p.id, {}).get("a", "+z"), 0.0)]), "assises": M.assises, "avions": M.avions.map(func(p): return [p.id, p.x, p.z, p.ry, p.s, p.g])}
	d.reperes = {}; for k in M.reperes: var p: Dictionary = M.reperes[k]; d.reperes[k] = [p.x, p.y, p.z, p.yaw, p.n.nom]
	var f := FileAccess.open_compressed(S + "aeroport.bin", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_var(d); f.close()
	var t := FileAccess.open(S + "images.txt", FileAccess.WRITE); for k in tex: t.store_line(k + "\t" + tex[k])
	t.close(); print("SORTI images ", tex.size(), " lampes ", M.lampes.size(), " gens ", d.gens.size(), " autos ", d.autos.size()); get_tree().quit()
func _parcourir(n: Node, R: Node) -> void:
	for c in n.get_children(): c.owner = R; _parcourir(c, R)
	if n is GeometryInstance3D and n.material_override: _matiere(n.material_override)
	if n is Label3D: _res(n.font)
	var m: Mesh = null
	if n is MeshInstance3D: m = n.mesh; for i in n.get_surface_override_material_count(): _matiere(n.get_surface_override_material(i))
	if n is MultiMeshInstance3D: m = n.multimesh.mesh
	if m and not vus.has(m): vus[m] = true; for i in m.get_surface_count(): _matiere(m.surface_get_material(i))
func _matiere(m: Material) -> void:
	if m == null or vus.has(m): return
	vus[m] = true
	if m is ShaderMaterial:
		_res(m.shader); for u in m.shader.get_shader_uniform_list(): _res(m.get_shader_parameter(u.name))
	else: for p in m.get_property_list(): if p.type == TYPE_OBJECT and p.name != "next_pass": _res(m.get(p.name))
func _res(x) -> void:
	if not x is Resource: return
	var p: String = x.resource_path
	if p == "" or p.contains("::") or p.begins_with(D): return
	var q := D + p.trim_prefix("res://").trim_prefix("assets/").replace("/", "_"); tex[p] = q; x.take_over_path(q)
