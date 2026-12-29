extends Node
## La couleur du cou de chaque tête (data/cous.json), lue sur sa peau entre le menton et le col : --cous. À relancer après un nouveau personnage.
func _ready() -> void:
	var R := {}; for f in DirAccess.get_files_at("res://assets/persos/zones"):
		if not f.ends_with(".png.import"): continue
		var mod := f.trim_suffix(".png.import"); var D := Habits.de(mod); var im: Image = D.tex.get_image(); if im.is_compressed(): im.decompress()
		var zo: Image = (load("res://assets/persos/zones/%s.png" % mod) as Texture2D).get_image(); if zo.is_compressed(): zo.decompress()
		var V: PackedVector3Array = D.A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = D.A[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = D.A[Mesh.ARRAY_INDEX]; var bc := 0.06 if "Female" in mod else 0.0; var L := []
		for t in D.C.size():
			if not D.C[t] in [Habits.COU, Habits.TETE]: continue
			var p := (V[I[t * 3]] + V[I[t * 3 + 1]] + V[I[t * 3 + 2]]) / 3.0; if p.y + bc < 1.50 or p.y + bc > 1.60 or p.z < -0.02: continue
			for q in [Vector3(1, 1, 1), Vector3(4, 1, 1), Vector3(1, 4, 1), Vector3(1, 1, 4)]:
				var u: Vector2 = (U[I[t * 3]] * q.x + U[I[t * 3 + 1]] * q.y + U[I[t * 3 + 2]] * q.z) / (q.x + q.y + q.z); u = u.posmod(1.0); var z := zo.get_pixelv(Vector2i(u * Vector2(zo.get_size() - Vector2i.ONE))); if z.b > 0.6 and z.a > 0.6: L.append(im.get_pixelv(Vector2i(u * Vector2(im.get_size() - Vector2i.ONE))).srgb_to_linear())
		if L.size() < 8: print("COU sans peau : ", mod); continue
		L.sort_custom(func(a, b): return a.get_luminance() < b.get_luminance()); L = L.slice(L.size() * 3 / 10, L.size() * 8 / 10 + 1); var s := Color(0, 0, 0); for c in L: s += c
		R[mod] = [snappedf(s.r / L.size(), 0.0001), snappedf(s.g / L.size(), 0.0001), snappedf(s.b / L.size(), 0.0001)]
	FileAccess.open("res://data/cous.json", FileAccess.WRITE).store_string(JSON.stringify(R, "", true)); print("COUS ", R.size()); get_tree().quit()
