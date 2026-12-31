extends Node
## Les gestes du gros plan (tactile.gd), faits tout seuls : --tactile[=verser,joint] ; sans écran, chaque geste est fait bien puis mal, et la qualité doit s'en ressentir. Avec un écran : --sortie=dossier (images au début, au milieu et à la fin).
const TOUS := ["verser", "remuer", "etaler", "presser", "regler", "trier", "effeuiller", "champi", "pot", "arroser", "joint", "traces"]
var bons := 0; var rates := 0
func _ready() -> void:
	var L := TOUS; var dos := ""; Campagne.essai = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tactile="): L = Array(a.substr(10).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
	var ecran := DisplayServer.get_name() != "headless"; if ecran: DirAccess.make_dir_recursive_absolute(dos if dos else "/tmp/cap")
	for n in L:
		var g: Array = ["effeuiller", {"v": "champi"}] if n == "champi" else [n, {"n": 4} if n == "arroser" else {}]; var Q := []
		for soin: float in ([1.0] if ecran else [1.0, 0.0]):
			var r := {"q": -1.0}; var x := {}; x.merge(g[1]); var T := Tactile.ouvrir(self, {"joint": "Un joint", "traces": "Sur le miroir"}.get(n, "Au travail"), [[g[0], x]], null, func(q): r.q = q, true); T.soin = soin; T.set_process(false); var i := 0; var ph := [0.12, 0.45, 0.80]; var et := -1
			while r.q < 0 and i < 2400:
				if not is_instance_valid(T) or T.fermer_: break
				var a0: float = T.m.av if T.m else 1.0; var e: int = T.m.get("et") if T.m and T.m.get("et") != null else 0; T._process(1.0 / 30.0); i += 1; if i % 400 == 0: await get_tree().process_frame
				if not ecran or not (ph and a0 >= ph[0] or n == "traces" and i in [30, 85, 190, 330, 400] or i > 5 and e != et and et >= 0): et = e; continue
				if ph and a0 >= ph[0]: ph.pop_front()
				et = e; for z in 3: await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [dos, n, i], 0.9)
			Q.append([r.q, i / 30.0]); if is_instance_valid(T): T.fermer()
			await get_tree().process_frame
		var ok: bool = Q[0][0] > 0.6 and (Q.size() == 1 or Q[1][0] < Q[0][0] - 0.06 or n in ["arroser", "traces"]); bons += int(ok); rates += int(not ok); print("%s %s : %s" % ["OK  " if ok else "RATÉ", n, ", ".join(Q.map(func(q): return "%.2f en %.1f s" % q))])
	print("BILAN gestes : %d bons, %d ratés" % [bons, rates]); get_tree().quit(int(rates > 0))
