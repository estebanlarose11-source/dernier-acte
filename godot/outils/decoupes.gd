extends Node
## Les découpes des vêtements, calculées d'avance (data/decoupes.bin) : en jeu, changer de tenue ne fige plus l'image.
## À relancer après un nouveau personnage ou de nouvelles zones : godot --headless --path godot -- --decoupes
## --decoupes=empreinte : une ligne par tenue, pour comparer avant et après un changement de habits.gd
func _ready() -> void:
	await get_tree().process_frame
	if "--decoupes=empreinte" in OS.get_cmdline_user_args(): _empreinte()
	else: _fabriquer()
	get_tree().quit()
func _fabriquer() -> void:
	var R := {}; var t := Time.get_ticks_msec(); Habits.calcul = true
	for f in ResourceLoader.list_directory("res://assets/persos/zones/"):
		if not f.ends_with(".png"): continue
		var mod := f.trim_suffix(".png"); if not ResourceLoader.exists("res://assets/persos/%s.glb" % mod): continue
		var D := Habits.de(mod); R[mod] = [D.A[Mesh.ARRAY_VERTEX].size(), D.C, Habits.touche(D)]
	var x := FileAccess.open("res://data/decoupes.bin", FileAccess.WRITE); x.store_buffer(var_to_bytes(R).compress(FileAccess.COMPRESSION_GZIP)); x.close()
	print("DÉCOUPES : %d modèles, %d ko, %d ms" % [R.size(), FileAccess.get_file_as_bytes("res://data/decoupes.bin").size() / 1024, Time.get_ticks_msec() - t])
func _empreinte() -> void:
	seed(11); var T0 := Time.get_ticks_msec()
	for i in 120:
		var F := i % 2 == 1; var te: String = Allure.TETES[F].pick_random(); var M := [te, te, te, te]
		for k in 3:
			var L: Array = Habits.TABLES[k].keys().filter(func(c): return Habits.va(k, c, F)); if randf() < 0.85: M[k + 1] = Habits.modele(k, L.pick_random(), F)
		var R := Habits.mailles(M[0], M[1], M[2], M[3], i % 5 == 0, i % 3 == 0); var s := ""
		for m: ArrayMesh in R:
			for q in m.get_surface_count():
				var A := m.surface_get_arrays(q); var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var K: PackedColorArray = A[Mesh.ARRAY_COLOR]; var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV2]; var n := Vector4.ZERO; var p := Vector3.ZERO; var u := Vector2.ZERO
				for j in I: n += Vector4(K[j].r, K[j].g, K[j].b, K[j].a); p += V[j]; u += U[j]
				s += " %d:%.0f/%.0f/%.0f/%.0f:%.0f:%.0f" % [I.size(), n.x, n.y, n.z, n.w, p.y, u.y]
			s += " |"
		print("TENUE ", M, s)
	print("TEMPS %d ms" % (Time.get_ticks_msec() - T0))
