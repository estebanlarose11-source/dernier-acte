extends Node
## Captures des intérieurs fabriqués par le jeu : --vueint=cellule,nef,cour,club_neon,club_velvet,techno,villa,maison,appart… --sortie=dossier
const V := {"cellule": ["prison", -1.4, 1.62, -4.45, 0.5, -0.12], "cellule2": ["prison", -5.4, 1.7, -8.0, -2.6, -0.15], "nef": ["prison", 6.8, 1.65, 0.9, 1.45, 0.10], "nef2": ["prison", -31.5, 4.9, -3.2, -1.95, -0.12], "coursive": ["prison", 14.0, 4.8, 3.2, 1.15, -0.12], "escalier": ["prison", 5.5, 1.7, 2.0, -1.25, 0.28], "haut": ["prison", 8.2, 7.9, -0.6, 1.35, -0.28],
	"cour": ["prison", 2.5, 1.7, 42.5, 2.75, 0.02], "cour2": ["prison", -21, 1.7, 79, -0.75, 0.05], "cour3": ["prison", 9.0, 1.7, 60.5, -0.55, 0.02], "cour4": ["prison", -1.5, 1.8, 50.5, 1.05, 0.0], "courhaut": ["prison", 25, 15, 83, 0.72, -0.42], "refec": ["prison", 0.5, 1.75, -44.2, 0.55, -0.1], "trou": ["prison", 1.05, 1.7, -78.4, 0.5, -0.2],
	"club_neon": ["neon", 5.0, 1.75, 10.5, 0.35, 0.0], "club_velvet": ["velvet", -4.0, 1.7, 8.5, -0.3, 0.0], "techno": ["techno", 3.0, 1.75, 11.0, 0.2, 0.06],
	"usine": ["usine", 1.4, 1.75, 11.0, 0.12, -0.06], "usine_h": ["usine", -2.9, 1.8, 2.6, 0.75, -0.12], "usine_c": ["usine", 3.0, 1.8, -1.2, -0.75, -0.16], "usine_e": ["usine", 3.2, 1.8, 7.6, -0.95, -0.14], "usine_b": ["usine", -2.6, 1.8, 5.2, 2.5, -0.1], "usine_r": ["usine", 0.6, 1.7, -5.8, 0.0, -0.05], "usine0": ["usine0", 1.4, 1.75, 11.0, -0.35, -0.06], "labo": ["b_studio-0-labo", 1.2, 1.65, 1.6, 0.42, -0.14]}
## les bureaux : vigie_0 à vigie_6 (x, z, cap)
const VM := [[0.25, 0.9, 0.25], [-0.75, 0.85, -0.65], [0.8, -0.1, 2.4], [-0.1, -0.35, -1.2], [0.75, 0.8, 0.75], [-0.6, -0.35, 2.6]]   # vues d'un magasin
const VL := [[0.6, 8.2, 0.15], [1.2, 3.4, 0.75], [-10.2, -8.2, 3.9], [9.8, -3.6, 0.9], [5.2, 1.6, -1.5], [-4.8, 8.4, 1.1], [4.7, 5.0, -2.2]]
var main: Node
func _init(m: Node) -> void: main = m
func _ready() -> void:
	main.c.visible = false
	var L := []; var dos := "/tmp/cap"; var nuit := 0.9
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--vueint="): L = Array(a.substr(9).split(","))
		if a.begins_with("--sortie="): dos = a.substr(9)
		if a == "--jour": nuit = 0.0
	DirAccess.make_dir_recursive_absolute(dos); var W := WorldEnvironment.new(); add_child(W); var c := Camera3D.new(); c.fov = 78; add_child(c); c.make_current(); var P: Node3D; var quoi := ""
	for n: String in L:
		var sa: String = n.get_slice("-", 0); var v: Array = [n, 1.2, 1.65, Salle.LIEUX[sa].L / 2 - 0.7, 0.12, -0.08] if n.begins_with("a_") else V.get(n, [n, 1.2 if Salle.LIEUX.has(n) else 0.0, 1.65, Salle.LIEUX[n].L / 2 - 0.7, 0.12, -0.08] if Salle.LIEUX.has(n) else (_logis(n) if n.begins_with("b_") else ["_".join(n.split("_").slice(0, 2)), 0.0, 1.65, 0.0, 0.0, -0.1] if n.begins_with("s_") else [n.get_slice("_", 0) if Acces.BOITES.has(n.get_slice("_", 0)) else n, 0.0, 1.65, 0.0, 0.0, -0.1])); if quoi != v[0]:
			if P: P.queue_free()
			quoi = v[0]
			if quoi == "prison": P = Prison.new(); P.montrer({"vrac": {"herbe": {"g": 60.0}}, "doses": {"herbe": {"n": 8}}, "pochons": {"cocaine": {"n": 10}}}); P.television(true)
			elif quoi.begins_with("s_"): var N: Array = Magasin.NOMS[quoi.get_slice("-", 0)]; P = Magasin.new({"nom": N[int(quoi.get_slice("-", 1))][0], "id": 40 + int(quoi.get_slice("-", 1)), "salle": quoi.get_slice("-", 0)}, nuit)
			elif quoi.begins_with("a_"): var ka: String = quoi.get_slice("-", 0); var ia := int(quoi.get_slice("-", 1)); P = Salle.new(ka, nuit, false, {"nom": Salle.ADRESSES[ka][ia][0], "id": 40 + ia})
			elif Salle.LIEUX.has(quoi): P = Salle.new(quoi, nuit)
			elif quoi in ["neon", "velvet", "techno"]: P = Club.new(quoi)
			elif quoi.begins_with("usine"): P = Fabrique.new(_usine(quoi == "usine"))
			elif quoi.begins_with("b_"): P = _bien(quoi, nuit)
			elif Acces.BOITES.has(quoi): P = Locaux.new({"id": 412, "m": "x", "genre": "bureau", "nom": quoi, "boite": quoi}, nuit)
			else: P = Maison.new({"id": int(quoi.get_slice("-", 1)) if quoi.count("-") and not quoi.begins_with("entrepot-") else 412, "m": "x", "genre": quoi.get_slice("-", 0), "nom": quoi}.merged({"sorte": quoi.get_slice("-", 1)} if quoi.begins_with("entrepot-") else {}), nuit)
			add_child(P)
		if P is Prison: P.soleil.light_energy = 2.4 if v[3] > 20 else 0.0; P.env.ambient_light_energy = 0.9 if v[3] > 20 else 0.42; for i in P.portes: P.porte(i, true, 5.0)
		W.environment = P.env; c.position = P.o + Vector3(v[1], v[2], v[3]); c.rotation = Vector3(v[5], v[4], 0)
		if P is Magasin: var q: Array = VM[int(n.get_slice("_", 2)) if n.count("_") > 1 else 0]; c.position = P.o + Vector3(q[0] * P.W / 2, 1.65, q[1] * P.L / 2); c.rotation = Vector3(-0.12, q[2], 0)
		if P is Locaux: var q: Array = VL[int(n.get_slice("_", 1)) if "_" in n else 0]; c.position = P.o + Vector3(q[0], 1.65, q[1]); c.rotation = Vector3(-0.1, q[2], 0)
		elif P is Maison:
			var h: float = 9.0 if P.W < 13 else 14.0; c.position = P.o + Vector3(0, 1.65, P.P / 2 - 0.6); c.rotation = Vector3(-0.05, 0, 0); print("BUTINS ", n, " ", P.butins.map(func(q): return q.n))
			if "--dessus" in OS.get_cmdline_user_args(): c.position = P.o + Vector3(0, 2.62 if false else h, 0.1); c.rotation = Vector3(-PI / 2, 0, 0); c.near = h - 2.5; W.environment.ambient_light_energy = 1.0
		for i in 6: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("CAPTURE ", n, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
## un logement : b_loft-2 (état des travaux), b_loft-1-cache, b_loft-1-atelier, et -s ou -c à la fin pour regarder vers la porte ou vers la cuisine
func _logis(n: String) -> Array:
	var C: Dictionary = Logis.PLANS[n.get_slice("-", 0)]; var q := n.trim_suffix("-s").trim_suffix("-c")
	if n.ends_with("-s"): return [q, -C.W * 0.10, 1.65, -C.L / 2 + 1.0, PI + 0.25, -0.12]
	if n.ends_with("-c"): return [q, -C.W / 2 + 0.8, 1.65, -C.L / 2 + 1.2, -2.2, -0.12]
	return [q, C.W * 0.10, 1.65, C.L / 2 - 0.9, 0.12, -0.08]
func _bien(n: String, nuit: float) -> Logis:
	var S := n.split("-"); if S[-1] == "labo": S = PackedStringArray([S[0], S[1]]); var X := Usine.U("labo"); X.a_moi = true; X.ou = S[0]; X.bacs = {"0": {"t": 0.95, "eau": 1.0, "soin": 1.0}, "1": {"t": 0.6, "eau": 1.0, "soin": 1.0}}; X.lots = {"cocaine": {"g": 9.0, "pur": 0.5, "reste": 1.0}, "ecstasy": {"g": 9.0, "pur": 0.5, "reste": 1.0}}
	var B: Dictionary = Immo.B(S[0]); B.deco = int(S[1]) if S.size() > 1 else 1; B.role = S[2] if S.size() > 2 and S[2] != "visite" else "logement"; B.a_moi = true
	if S.size() > 2 and S[2] != "visite": B.drogue = {"herbe": {"g": Immo.BIENS[S[0]].doses * 0.4, "pur": 0.8}, "cocaine": {"g": Immo.BIENS[S[0]].doses * 0.3, "pur": 0.7}}; B.cash = Immo.BIENS[S[0]].cash * 0.4; B.butin = {"montre_or": 40}; B.porte = true
	return Logis.new(S[0], nuit, B, "visite" in S)

func _usine(plein: bool) -> Dictionary:
	var X := Usine.U("usine"); X.a_moi = true; if not plein: return X
	X.herbe = 3; X.cocaine = 2; X.ecstasy = 2; X.reserve = 1; X.stock = {"herbe": {"g": 3000.0, "pur": 0.8}, "cocaine": {"g": 2500.0, "pur": 0.8}, "ecstasy": {"g": 2000.0, "pur": 0.8}}; X.lots = {"cocaine": {"g": 80.0, "pur": 0.7, "reste": 1.0}, "ecstasy": {"g": 80.0, "pur": 0.7, "reste": 1.0}}
	for i in 20: X.bacs[str(i)] = {"t": 0.25 + 0.75 * fposmod(i * 0.37, 1.0), "eau": 1.0, "soin": 1.0}
	var n := 0; for d in 4: for q in Usine.candidats(): if n < 5 and not X.gens.has(q.id + str(d)): q.poste = Usine.POSTES.keys()[n % 4]; X.gens[q.id + str(d)] = q; n += 1; break
	return X
