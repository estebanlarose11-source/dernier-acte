extends Node
## Captures des intérieurs fabriqués par le jeu : --vueint=cellule,nef,cour,club_neon,club_velvet,techno,villa,maison,appart… --sortie=dossier
const V := {"s_mode": ["s_mode", 0.0, 1.65, 4.9, 0.0, -0.10], "s_mode_g": ["s_mode", 2.4, 1.65, 3.6, 1.15, -0.12], "s_mode_d": ["s_mode", -2.2, 1.65, 3.2, -1.05, -0.12], "s_mode_f": ["s_mode", 0.6, 1.65, -1.4, 0.35, -0.08], "s_mode2": ["s_mode2", 0.0, 1.65, 4.9, 0.0, -0.10], "s_mode2_g": ["s_mode2", 2.4, 1.65, 3.6, 1.15, -0.12], "expo_rubis": ["expo-rubis", 0.0, 1.45, 3.1, 0.0, -0.10], "expo_foule": ["expo-foule", 0.0, 2.2, 3.5, 0.0, -0.32], "expo_agents": ["expo-agents", 0.0, 1.6, 3.4, 0.0, -0.1], "expo_poignet": ["expo-poignet", -0.62, 0.95, 2.75, 0.0, -0.1], "expo_vz": ["expo-va", -1.85, 1.62, 0.95, 0.0, -0.02], "expo_vy": ["expo-vd", -1.85, 1.55, 0.95, 0.0, -0.02], "expo_vx": ["expo-vc", 1.85, 1.62, 0.95, 0.0, -0.02], "expo_vw": ["expo-ve", 1.85, 1.55, 0.95, 0.0, -0.02], "expo_va": ["expo-va", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_vb": ["expo-vb", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_vc": ["expo-vc", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_vd": ["expo-vd", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_ve": ["expo-ve", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_vf": ["expo-vf", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hh3": ["expo-hh3", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hh4": ["expo-hh4", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hf2": ["expo-hf2", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hf3": ["expo-hf3", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hh0": ["expo-hh0", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hh1": ["expo-hh1", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hh2": ["expo-hh2", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hf0": ["expo-hf0", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_hf1": ["expo-hf1", 0.0, 1.25, 2.3, 0.0, -0.10], "expo_mi0": ["expo-mi0", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_mi1": ["expo-mi1", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_mi2": ["expo-mi2", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_mi3": ["expo-mi3", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_mi4": ["expo-mi4", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_mi5": ["expo-mi5", 0.0, 1.45, 1.75, 0.0, -0.10], "expo_ca": ["expo-ca", 0.0, 3.4, 9.5, 0.0, -0.28], "expo_cb": ["expo-cb", 0.0, 1.6, 4.6, 0.0, -0.18], "expo_cc": ["expo-cc", 0.0, 1.6, 4.6, 0.0, -0.18], "expo_cd": ["expo-cd", 0.0, 1.6, 4.6, 0.0, -0.18], "expo_bleu": ["expo-bleu", 0.0, 7.0, 15.5, 0.0, -0.46], "expo_moto": ["expo-moto", 0.0, 2.0, 5.6, 0.0, -0.20], "expo_motog": ["expo-motog", 0.0, 1.5, 4.4, 0.0, -0.14], "expo_tun": ["expo-tun", 0.0, 4.2, 11.5, 0.0, -0.33], "expo_dos": ["expo-dos", 0.0, 4.2, 11.5, 0.0, -0.33], "expo_ail": ["expo-ail", 0.0, 4.2, 11.5, 0.0, -0.33], "expo_ga": ["expo-ga", 0.0, 1.7, 4.6, 0.0, -0.18], "expo_gb": ["expo-gb", 0.0, 1.7, 4.6, 0.0, -0.18], "expo_gc": ["expo-gc", 0.0, 1.7, 4.6, 0.0, -0.18],
	"expo_fx": ["expo-fx", 0.0, 1.8, 4.6, 0.0, -0.16], "expo_fxl": ["expo-fx", 0.0, 3.0, 12.0, 0.0, 0.05],
	"ac_police": ["ac_police", 0.0, 1.65, 7.5, 0.0, -0.05], "ac_hopital": ["ac_hopital", -3.0, 1.65, 7.5, 0.45, -0.05], "ac_hopital2": ["ac_hopital", 6.0, 1.65, 6.5, -0.4, -0.05], "ac_caserne": ["ac_caserne", 4.0, 1.75, 8.6, 0.6, -0.03],
	"s_arme": ["s_arme", 0.0, 1.65, 4.4, 0.0, -0.06], "s_arme_c": ["s_arme", -0.3, 1.62, -1.9, 0.0, -0.18], "s_arme_d": ["s_arme", -2.6, 1.65, 3.2, -0.95, -0.10], "s_arme_g": ["s_arme", 2.6, 1.65, 3.0, 1.0, -0.10], "s_montre_v": ["s_montre", 0.75, 1.55, 2.6, -1.75, -0.55], "s_montre_n": ["s_montre", -2.9, 1.6, 0.3, 1.57, -0.12], "s_montre_c": ["s_montre", 0.6, 1.6, -1.7, 0.1, -0.25], "expo_pro": ["expo-pro", 0.0, 2.7, 7.4, 0.0, -0.42], "expo_vie": ["expo-vie", 0.0, 2.7, 7.4, 0.0, -0.42], "expo_vie2": ["expo-vie", -2.6, 1.5, 4.9, 0.0, -0.32], "expo_vie3": ["expo-vie", 2.6, 1.5, 4.9, 0.0, -0.32], "expo_vie4": ["expo-vie", -2.6, 1.6, 2.0, 0.0, -0.32], "expo_vie5": ["expo-vie", 2.6, 1.6, 2.0, 0.0, -0.32], "expo_vie6": ["expo-vie", -2.6, 1.6, -1.0, 0.0, -0.32], "expo_vie7": ["expo-vie", 2.6, 1.6, -1.0, 0.0, -0.32], "ca_un": ["cage", 0.0, 1.7, 9.8, 0.0, 0.04], "ca_deux": ["cage", -5.4, 1.65, 3.2, -0.72, 0.02], "ca_trois": ["cage", 2.6, 1.7, 4.0, 2.15, -0.02], "ca_quatre": ["cage", -4.0, 1.7, 5.0, -2.05, 0.0], "ca_cinq": ["cage", 2.9, 2.75, -1.2, 0.85, -0.22], "b_loft-2-p": ["b_loft-2", -3.65, 1.45, -1.75, 0.0, -0.72], "b_studio-1-p": ["b_studio-1", -2.0, 1.5, -1.9, 0.1, -0.75], "expo_plat": ["expo-plat", 0.0, 1.55, -0.25, 0.0, -0.95], "expo_heros": ["expo-heros", 0.0, 1.25, 1.75, 0.0, -0.13], "expo_tetes": ["expo-heros", 0.0, 1.62, 0.55, 0.0, 0.0], "expo_impact": ["expo-impact", 0.0, 1.5, 2.3, 0.0, -0.22], "expo_impact2": ["expo-impact", -2.0, 1.55, 1.3, 0.0, -0.10], "expo_corps": ["expo-corps", -1.9, 1.9, 1.9, 0.0, -0.52], "expo_corps_b": ["expo-corps", 2.4, 1.9, 1.9, 0.0, -0.52], "expo_sieges": ["expo-sieges", -2.8, 2.0, 2.6, 0.0, -0.28], "expo_sieges_b": ["expo-sieges", 3.4, 2.4, 3.0, 0.0, -0.28], "expo_engins": ["expo-engins", 0.0, 4.4, 14.5, 0.0, -0.24], "expo_avions": ["expo-avions", 0.0, 24.0, 40.0, 0.0, -0.42], "cas_aile": ["casino", 19.0, 1.8, -5.0, -1.25, -0.06], "cas_aile2": ["casino", 40.5, 1.9, -5.4, 0.95, -0.10], "cas_aile3": ["casino", 30.0, 1.75, -6.8, 0.25, -0.16], "cas_ouvre": ["casino", 4.5, 1.8, -4.4, -1.45, -0.02], "cas_entree": ["casino", 0.0, 1.75, 19.6, 0.0, 0.0], "cas_sous": ["casino", -9.6, 1.7, 9.6, 0.05, -0.05], "cas_borne": ["casino", -15.4, 1.5, 3.6, 1.45, -0.02], "cas_tables": ["casino", 3.9, 1.9, 11.4, -0.75, -0.16], "cas_rou": ["casino", 7.4, 1.75, 2.0, 0.25, -0.5], "cas_poker": ["casino", 10.6, 1.8, -5.6, 0.0, -0.16], "cas_bar": ["casino", -5.0, 1.7, -13.0, 0.65, 0.0], "cas_hall": ["casino", 1.5, 1.8, 9.0, -2.5, -0.02], "cas_caisse": ["casino", -9.0, 1.7, 14.4, 1.25, 0.0],
	"garde1": ["dessous-3", -5.65, 1.5, 6.5, 2.51, -0.05], "garde2": ["dessous-3", -0.95, 1.5, -12.5, 0.62, -0.05], "dess": ["dessous-3", 0.0, 1.65, 7.6, 0.0, -0.04], "dess_h": ["dessous-3", -2.5, 1.7, 8.0, 0.85, -0.12], "dess_h1": ["dessous-1", -2.5, 1.7, 8.0, 0.85, -0.12], "dess_h2": ["dessous-2", -2.5, 1.7, 8.0, 0.85, -0.12], "dess_l": ["dessous-3", -2.6, 1.7, -1.0, 0.75, -0.14], "dess_l1": ["dessous-1", -2.6, 1.7, -1.0, 0.75, -0.14], "dess_t": ["dessous-3", 2.7, 1.75, -0.4, -0.75, -0.08], "dess_b": ["dessous-3", 0.9, 1.7, -13.9, 0.12, -0.06], "dess_bl": ["dessous-3", 0.0, 1.7, -21.8, 2.6, -0.1], "dess_br": ["dessous-3", 1.6, 1.6, -17.6, -1.75, -0.08], "dess_lp": ["dessous-3", 0.2, 1.45, -19.0, 0.5, -0.4], "dess_b1": ["dessous-1", 0.9, 1.7, -13.9, 0.12, -0.06], "dess_b2": ["dessous-2", 0.9, 1.7, -13.9, 0.12, -0.06],
	"park1": ["parking-1-4", 5.2, 1.8, 6.6, 0.72, -0.10], "park2": ["parking-2-8", 5.6, 1.9, 9.2, 0.60, -0.10], "park3": ["parking-3-14", 5.6, 1.9, 13.8, 0.52, -0.08], "park2b": ["parking-2-8", -3.0, 1.8, -3.0, -2.45, -0.08], "park3b": ["parking-3-14", 0.0, 1.8, 6.0, 0.0, -0.08],
	"cellule": ["prison", -1.4, 1.62, -4.45, 0.5, -0.12], "cellule2": ["prison", -5.4, 1.7, -8.0, -2.6, -0.15], "nef": ["prison", 6.8, 1.65, 0.9, 1.45, 0.10], "nef2": ["prison", -31.5, 4.9, -3.2, -1.95, -0.12], "coursive": ["prison", 14.0, 4.8, 3.2, 1.15, -0.12], "escalier": ["prison", 5.5, 1.7, 2.0, -1.25, 0.28], "haut": ["prison", 8.2, 7.9, -0.6, 1.35, -0.28],
	"cour": ["prison", 2.5, 1.7, 42.5, 2.75, 0.02], "cour2": ["prison", -21, 1.7, 79, -0.75, 0.05], "cour3": ["prison", 9.0, 1.7, 60.5, -0.55, 0.02], "cour4": ["prison", -1.5, 1.8, 50.5, 1.05, 0.0], "courhaut": ["prison", 25, 15, 83, 0.72, -0.42], "refec": ["prison", 0.5, 1.75, -44.2, 0.55, -0.1], "trou": ["prison", 1.05, 1.7, -78.4, 0.5, -0.2],
	"ru_salle": ["rubis", 1.2, 1.75, 11.2, 0.0, -0.05], "ru_scene": ["rubis", -3.4, 1.7, 5.6, -0.62, -0.05], "ru_bar": ["rubis", -3.2, 1.7, 7.2, 0.95, -0.08], "ru_alc": ["rubis", 4.6, 1.7, 3.6, -0.95, -0.12], "ru_prive": ["rubis", -6.0, 1.7, 26.2, 0.0, -0.08], "ru_table": ["rubis", -2.6, 1.6, 4.0, 0.5, -0.30],
	"club_neon": ["neon", -3.0, 1.75, 7.0, -0.35, 0.0], "club_velvet": ["velvet", -2.6, 1.75, 6.6, -0.62, -0.04], "club_bar": ["neon", -4.2, 1.7, 5.2, 0.55, -0.05], "club_vip": ["velvet", 4.4, 1.8, 1.8, -0.75, -0.12], "techno_e": ["techno", 1.0, 1.75, 7.6, 3.0, -0.08], "techno_g": ["techno", -1.6, 1.75, 11.2, 2.2, -0.12], "techno": ["techno", 3.0, 1.75, 11.0, 0.2, 0.06],
	"halle": ["halle-hangar", 0.0, 1.75, 18.0, 0.0, -0.06], "halle_h": ["halle-hangar", -4.0, 1.75, 6.0, 0.9, -0.12], "halle_t": ["halle-hangar", 2.0, 1.8, 8.0, -0.8, -0.12], "halle_q": ["halle-hangar", 0.0, 1.8, 4.0, 3.1, -0.05], "siege": ["halle-siege", 0.0, 1.75, 18.0, 0.0, -0.06], "siege_t": ["halle-siege", 2.0, 1.8, 8.0, -0.8, -0.12], "siege_b": ["halle-siege", 2.0, 1.8, 6.0, 3.6, -0.05], "siege_haut": ["halle-siege", 14.0, 6.0, 18.0, 0.7, -0.35],
	"usine": ["usine", 1.4, 1.75, 11.0, 0.12, -0.06], "usine_h": ["usine", -3.3, 1.7, 1.6, 0.62, -0.14], "usine_c": ["usine", 3.0, 1.8, -1.2, -0.75, -0.16], "usine_e": ["usine", 3.2, 1.8, 7.6, -0.95, -0.14], "usine_b": ["usine", -2.6, 1.8, 5.2, 2.5, -0.1], "usine_r": ["usine", 0.6, 1.7, -5.8, 0.0, -0.05], "usine0": ["usine0", 1.4, 1.75, 11.0, -0.35, -0.06], "labo": ["b_studio-0-labo", 1.2, 1.65, 1.6, 0.42, -0.14]}
## les bureaux : vigie_0 à vigie_6 (x, z, cap)
const VM := [[0.25, 0.9, 0.25], [-0.75, 0.85, -0.65], [0.8, -0.1, 2.4], [-0.1, -0.35, -1.2], [0.75, 0.8, 0.75], [-0.6, -0.35, 2.6]]   # vues d'un magasin
const VL := [[0.6, 8.2, 0.15], [1.2, 3.4, 0.75], [-10.2, -8.2, 3.9], [9.8, -3.6, 0.9], [5.2, 1.6, -1.5], [-4.8, 8.4, 1.1], [4.7, 5.0, -2.2]]
const VG := {"hall": [3.6, 1.7, 11.2, 0.45], "salon": [7.6, 1.7, -0.9, 0.75], "bar": [-1.5, 1.7, -2.0, -1.25], "resto": [10.4, 1.7, -1.0, -0.75], "suite": [-15.2, 1.7, 3.0, 2.75], "suite2": [-31.0, 1.7, -11.0, 3.6], "couloir": [-9.5, 1.7, 1.1, 1.57], "coffres": [27.6, 1.7, -1.2, 0.05], "boutique": [17.0, 1.7, 11.0, 0.7], "direction": [19.0, 1.7, 3.0, 3.5], "vestiaire": [28.75, 1.7, 2.8, 3.14], "reception": [-1.5, 1.7, 4.0, 1.25]}   # le clubhouse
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
	for n: String in L:   # maison-7~2 : la pièce n° 2 de la maison 7, vue du coin de la porte
		var sa: String = n.get_slice("-", 0); var v: Array = ["golf", 0, 0, 0, 0, 0] if n.begins_with("gh_") else [n, 1.2, 1.65, Salle.LIEUX[sa].L / 2 - 0.7, 0.12, -0.08] if n.begins_with("a_") else V.get(n, [n, 1.2 if Salle.LIEUX.has(n) else 0.0, 1.65, Salle.LIEUX[n].L / 2 - 0.7, 0.12, -0.08] if Salle.LIEUX.has(n) else (_logis(n) if n.begins_with("b_") else ["_".join(n.split("_").slice(0, 2)), 0.0, 1.65, 0.0, 0.0, -0.1] if n.begins_with("s_") else [n.get_slice("_", 0) if Acces.BOITES.has(n.get_slice("_", 0)) else n.get_slice("~", 0), 0.0, 1.65, 0.0, 0.0, -0.1])); if quoi != v[0]:
			if P: P.queue_free()
			quoi = v[0]
			if quoi.begins_with("expo"): P = Expo.new(quoi)
			elif quoi == "prison": P = Prison.new(); P.montrer({"vrac": {"herbe": {"g": 60.0}}, "doses": {"herbe": {"n": 8}}, "pochons": {"cocaine": {"n": 10}}}); P.television(true)
			elif quoi.begins_with("soc-"):      # soc-c_pain (neuve, avec son équipe) ou soc-c_pain-3 (tout au maximum)
				var ks := quoi.get_slice("-", 1); var nv := int(quoi.get_slice("-", 2)); Empire.V().heure = 14.0; Empire.V().commerces[ks].a_moi = true; Societes.C(ks); for z in Societes.AM: Empire.V().commerces[ks].am[z] = nv
				for i in nv: Salaries.creer("x%s%d" % [ks, i], ks, 0.5, false)
				P = Etablissement.new(ks, nuit)
			elif quoi.begins_with("s_mode"): P = Boutique.new({"nom": ["ATELIER VALMÈRE", "RUE 13"][int(quoi == "s_mode2")], "id": 42 - int(quoi == "s_mode2"), "salle": "s_mode"}, nuit)
			elif quoi.begins_with("s_arme"): P = Armurerie.new({"nom": "AU VIEUX CALIBRE", "id": 41, "salle": "s_arme"}, nuit)
			elif quoi.begins_with("s_montre"): P = Horlogerie.new({"nom": "MAISON VAUCLAIR", "id": 41, "salle": "s_montre"}, nuit)
			elif quoi.begins_with("s_"): var N: Array = Magasin.NOMS[quoi.get_slice("-", 0)]; P = Magasin.new({"nom": N[int(quoi.get_slice("-", 1))][0], "id": 40 + int(quoi.get_slice("-", 1)), "salle": quoi.get_slice("-", 0)}, nuit)
			elif quoi.begins_with("a_"): var ka: String = quoi.get_slice("-", 0); var ia := int(quoi.get_slice("-", 1)); P = Salle.new(ka, nuit, false, {"nom": Salle.ADRESSES[ka][ia][0], "id": 40 + ia})
			elif quoi == "cage": P = Cage.new(); P.ready.connect(func(): P.lutter(Fosse.combat(4)); P.ta = P.c.fin * 0.45)
			elif quoi.begins_with("ac_"): P = Accueil.new(quoi.substr(3), nuit)   # ac_<lieu>
			elif quoi == "casino": P = Casino.new(0.8)
			elif Salle.LIEUX.has(quoi): P = Salle.new(quoi, nuit)
			elif quoi == "rubis":
				Nuits.N("rubis").merge({"a_moi": true, "deco": 2, "secu": 1, "discr": 1}, true); Empire.V().heure = 23.4; for z in 3: Empire.V().jour += 1; for q in Nuits.candidats("rubis"): if Nuits.N("rubis").gens.size() < 7: Nuits.N("rubis").gens[q.id] = q
				P = Nocturne.new("rubis")
			elif quoi in ["neon", "velvet", "techno"]: P = Club.new(quoi)
			elif quoi.begins_with("dessous"): P = _dessous(int(quoi.get_slice("-", 1)))
			elif quoi.begins_with("parking"): P = _parking(int(quoi.get_slice("-", 1)), int(quoi.get_slice("-", 2)))
			elif quoi.begins_with("halle"): P = _halle(quoi.get_slice("-", 1))
			elif quoi.begins_with("usine"): P = Fabrique.new(_usine(quoi == "usine"))
			elif quoi.begins_with("b_"): P = _bien(quoi, nuit)
			elif quoi == "golf": P = Clubhouse.new({"id": 900301, "m": "golf", "genre": "golf", "nom": "golf", "riche": 2}, nuit); P.ouvrir_coffres(true)
			elif Acces.BOITES.has(quoi): P = Locaux.new({"id": 412, "m": "x", "genre": "bureau", "nom": quoi, "boite": quoi}, nuit)
			else: P = Maison.new({"id": int(quoi.get_slice("-", 1)) if quoi.count("-") and not quoi.begins_with("entrepot-") else 412, "m": "x", "genre": quoi.get_slice("-", 0), "nom": quoi}.merged({"sorte": quoi.get_slice("-", 1)} if quoi.begins_with("entrepot-") else {}), nuit)
			add_child(P)
		if P is Prison: P.soleil.light_energy = 2.4 if v[3] > 20 else 0.0; P.env.ambient_light_energy = 0.9 if v[3] > 20 else 0.42; for i in P.portes: P.porte(i, true, 5.0)
		W.environment = P.env; c.position = P.o + Vector3(v[1], v[2], v[3]); c.rotation = Vector3(v[5], v[4], 0)
		if P is Magasin and not P is Boutique: var q: Array = VM[int(n.get_slice("_", 2)) if n.count("_") > 1 else 0]; c.position = P.o + Vector3(q[0] * P.W / 2, 1.65, q[1] * P.L / 2); c.rotation = Vector3(-0.12, q[2], 0)
		if P is Locaux: var q: Array = VL[int(n.get_slice("_", 1)) if "_" in n else 0]; c.position = P.o + Vector3(q[0], 1.65, q[1]); c.rotation = Vector3(-0.1, q[2], 0)
		elif P is Maison:
			if "~" in n and int(n.get_slice("~", 1)) < P.pieces.size():
				var pq: Array = P.pieces[int(n.get_slice("~", 1))]; var R: Rect2 = pq[1]; var gx := R.end.x if pq[2] == 0 else R.position.x; var dx := -1.0 if pq[2] == 0 else 1.0; var v0 := 1.0 if n.ends_with("b") else -1.0
				c.position = P.o + Vector3(gx + dx * 0.25, 1.65, R.get_center().y - v0 * 0.25); c.look_at(P.o + Vector3(gx + dx * R.size.x * 0.62, 1.1, R.get_center().y + v0 * R.size.y * 0.32)); print("PIÈCE ", n, " ", pq[0], " ", R.size, " riche ", P.riche)
			var h: float = 9.0 if P.W < 13 else 14.0
			if not "~" in n: c.position = P.o + Vector3(0, 1.65, P.P / 2 - 0.6); c.rotation = Vector3(-0.05, 0, 0); print("BUTINS ", n, " ", P.butins.map(func(q): return q.n))
			if "--dessus" in OS.get_cmdline_user_args(): c.position = P.o + Vector3(0, 2.62 if false else h, 0.1); c.rotation = Vector3(-PI / 2, 0, 0); c.near = h - 2.5; W.environment.ambient_light_energy = 1.0
		if "--vignettes" in OS.get_cmdline_user_args() and P is Logis: c.fov = P.vue_fov(); c.global_transform = P.vue()
		if P is Clubhouse: var q: Array = VG[n.get_slice("_", 1)]; c.position = P.o + Vector3(q[0], q[1], q[2]); c.rotation = Vector3(-0.10, q[3], 0)
		if "--ouvre" in OS.get_cmdline_user_args(): var D := get_tree().get_nodes_in_group("portes"); for i in D.size(): if i % 2 == 0: D[i].pousser(9.0); D[i].a = 1.1 + 0.25 * (i % 3); D[i].but = Porte.OUVERT; D[i].va = 0.01
		var att := 0.0
		for a in OS.get_cmdline_user_args(): if a.begins_with("--attend="): att = float(a.get_slice("=", 1))
		if att > 0: await get_tree().create_timer(att, true, true).timeout
		for i in 6: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dos, n]); print("CAPTURE ", n, " dessins ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	OS.kill(OS.get_process_id())
## un logement : b_loft-2 (état des travaux), b_loft-1-cache, b_loft-1-atelier, et -s ou -c à la fin pour regarder vers la porte ou vers la cuisine
func _logis(n: String) -> Array:
	var C: Dictionary = Logis.PLANS[n.get_slice("-", 0)]; var q := n.trim_suffix("-s").trim_suffix("-c").trim_suffix("-m")
	if n.ends_with("-m"): return [q, 2.45, 1.55, C.L / 2 - 1.15, PI, 0.0]
	if n.ends_with("-v"): return [q.trim_suffix("-v"), 1.2, 1.6, C.L / 2 - 3.2, PI - 0.25, -0.05]
	if n.ends_with("-s"): return [q, -C.W * 0.10, 1.65, -C.L / 2 + 1.0, PI + 0.25, -0.12]
	if n.ends_with("-c"): return [q, -C.W / 2 + 0.8, 1.65, -C.L / 2 + 1.2, -2.2, -0.12]
	return [q, C.W * 0.10, 1.65, C.L / 2 - 0.9, 0.12, -0.08]
func _bien(n: String, nuit: float) -> Logis:
	for z in Montres.M: Montres.C()[z] = 1
	var S := n.split("-"); if S[-1] == "labo": S = PackedStringArray([S[0], S[1]]); var X := Usine.U("labo"); X.a_moi = true; X.ou = S[0]; X.bacs = {"0": {"t": 0.95, "eau": 1.0, "soin": 1.0}, "1": {"t": 0.6, "eau": 1.0, "soin": 1.0}}; X.lots = {"cocaine": {"g": 9.0, "pur": 0.5, "reste": 1.0}, "ecstasy": {"g": 9.0, "pur": 0.5, "reste": 1.0}}
	if S.size() > 1 and Styles.S.has(S[1]): Immo.B(S[0]).a_moi = true; Styles.poser(S[0], S[1]); Empire.V().garage = [{"m": "aventador", "c": "e0a010", "etat": 1.0}]; return Logis.new(S[0], nuit, Immo.B(S[0]), false)
	var B: Dictionary = Immo.B(S[0]); B.style = ""; B.erase("mil"); B.deco = int(S[1]) if S.size() > 1 else 1; B.role = S[2] if S.size() > 2 and S[2] != "visite" else "logement"; B.a_moi = true
	if S.size() > 2 and S[2] != "visite": B.drogue = {"herbe": {"g": Immo.BIENS[S[0]].doses * 0.4, "pur": 0.8}, "cocaine": {"g": Immo.BIENS[S[0]].doses * 0.3, "pur": 0.7}}; B.cash = Immo.BIENS[S[0]].cash * 0.4; B.butin = {"montre_or": 40}; B.porte = true
	return Logis.new(S[0], nuit, B, "visite" in S)

func _halle(w: String) -> Halle:   # une halle en plein travail
	var X := Usine.U(w); X.a_moi = true; Empire.V().planque = true; Empire.V().palier.niv = 4; X.stock = {"herbe": {"g": 30000.0, "pur": 0.8}, "cocaine": {"g": 18000.0, "pur": 0.8}, "ecstasy": {"g": 24000.0, "pur": 0.8}, "champi": {"g": 8000.0, "pur": 0.7}}
	for i in Usine.cap(w, "herbe"): X.bacs[str(i)] = {"t": 0.25 + 0.75 * fposmod(i * 0.37, 1.0), "eau": 1.0, "soin": 1.0, "v": ["classique", "givree", "champi", "royale"][(i / 8) % 4]}
	for d in ["cocaine", "ecstasy"]: for k in Usine.cles(w, d): X.lots[k] = {"g": 400.0, "pur": 0.7, "reste": 1.0, "etp": 1, "v": "normale"}
	return Halle.new(w)
func _usine(plein: bool) -> Dictionary:
	var X := Usine.U("usine"); X.a_moi = true; if not plein: return X
	X.herbe = 3; X.cocaine = 2; X.ecstasy = 2; X.reserve = 1; X.stock = {"herbe": {"g": 3000.0, "pur": 0.8}, "cocaine": {"g": 2500.0, "pur": 0.8}, "ecstasy": {"g": 2000.0, "pur": 0.8}}; X.lots = {"cocaine": {"g": 80.0, "pur": 0.7, "reste": 1.0}, "ecstasy": {"g": 80.0, "pur": 0.7, "reste": 1.0}}
	for i in 20: X.bacs[str(i)] = {"t": 0.25 + 0.75 * fposmod(i * 0.37, 1.0), "eau": 1.0, "soin": 1.0}
	var n := 0; for d in 4: for q in Usine.candidats(): if n < 5 and not X.gens.has(q.id + str(d)): q.poste = Usine.POSTES.keys()[n % 4]; X.gens[q.id + str(d)] = q; n += 1; break
	return X

func _dessous(n: int) -> Dessous:
	Empire.V().domaine = {"dortoir": n, "labo": n, "bureau": n, "garage": n}; for k in Empire.POINTS: Empire.V().points[k].equipe = n
	Campagne.C.casses = 12; Campagne.C.gagne = 2e6; for k in ["bijouterie", "banque"]: Campagne.C.faits[k] = 1
	Blason.changer("Les Frangins", "crane", "Bordeaux"); return Dessous.new(Empire.V().domaine)
func _parking(n: int, nb: int) -> Parking:
	var P := Parking.new("planque", nb, n); var M := ["twingo2", "e46", "mini", "911", "golf", "mustang", "a110", "720s", "gtr", "aventador", "classeg", "e30", "one", "r34"]; var L := []; var T := ["3f73a0", "14315e", "7d1414", "c79a1c", "3f4a3a", "1a1b1e", "20456b", "b5541c", "8b8f94", "0f3b32", "1a1b1e", "7d1414", "d8d8d6", "14315e"]
	for i in nb: if i % 5 != 4: L.append([{"m": M[i % 14], "c": T[i % 14]}, i])
	P.garnir(L, {"m": ["golf", "e30", "720s"][n - 1], "c": "7d1414"}); P._pont_leve(0.9 if n > 1 else 0.0); return P
## un plateau de photo : motos et voitures transformées côte à côte
class Expo extends Piece:
	func _rayons(a: Auto) -> void:   # la forme d'un engin vue de dessus, pour y asseoir quelqu'un
		var t := a.caisse.mesh.generate_triangle_mesh(); var d: float = {"bagagiste": 1.6, "repousseur": 1.35, "tracteur": 2.2, "chariot": 1.9, "navette": 1.6}[a.modele]
		for x in [0.0, 0.2, 0.33, 0.45, 0.6]:
			var l := "SCRIPT %s x%.2f :" % [a.modele, x]; var z := -a.t().z / 2
			while z < a.t().z / 2:
				var r := t.intersect_ray(Vector3(x, d, z), Vector3.DOWN); l += " %.1f=%s" % [z, "%.2f" % r.position.y if r else "-"]; z += 0.2 if a.modele != "repousseur" else 0.3
			print(l)
	var _tb := []
	func _fx(q: String, p: Vector3, a: float) -> void: await ready; await get_tree().create_timer(0.1).timeout; var m := Effets.jouer(q, self, to_global(p), Vector3.UP, 1.0); await get_tree().create_timer(a).timeout; if is_instance_valid(m): m.set("paused", true)
	func _impacts() -> void:   # ce que les balles laissent : bras, tête, torse, puis deux qui tombent (mutile.gd)
		var L := [["Male_Adult_08", "brasL", ""], ["Police_Male_02", "brasR", ""], ["Female_Adult_15", "torse", ""], ["Male_Adult_20", "tete", ""], ["Male_Adult_05", "jambeR", "lie"], ["Police_Male_07", "tete", "lie"]]
		for i in L.size():
			var n := Perso.new(L[i][0]); n.equiper(null); add_child(n); var e := {"x": -2.5 + i * 1.0, "y": 0.0, "z": 0.0, "yaw": 0.0, "an": "idle", "mv": 0.0}; n.vivre(e, 0.1, false); _im.append([n, e, L[i]])
		set_process(true)
	var _im := []; var _it := 0.0
	func _im_pas(dt: float) -> void:
		if _im.is_empty(): return
		var t0 := _it; _it += dt
		for q in _im:
			var n: Perso = q[0]; if t0 < 0.3 and _it >= 0.3: n.elan = Vector3(0.3, 0.5, -2.2); Mutile.impact(n, q[2][1], n.global_position + Vector3(0.03, 1.2, 0.13), Vector3(0, 0, -1)); if q[2][2]: q[1].an = "lie"
			n.vivre(q[1], dt, false)
	func _chutes() -> void:   # cinq façons de tomber
		for i in 5: var n := Perso.new(["Male_Adult_08", "Female_Adult_15", "Male_Adult_20", "Police_Male_02", "Female_Adult_05"][i]); n.equiper(null); add_child(n); _tb.append(n); n.vivre({"x": -4.0 + i * 2.0, "y": 0.0, "z": -1.0, "yaw": 0.4 * i, "an": "idle", "mv": 0.0}, 0.1, false)
		set_physics_process(true)
	var _tt := 0.0
	func _physics_process(dt: float) -> void:
		if _tb.is_empty(): return
		_tt += dt
		for i in _tb.size():
			var n: Perso = _tb[i]; var t := _tt - 0.4; if t > 0 and n.mou == null: n.elan = [Vector3.ZERO, Vector3(2.5, 1.0, 0), Vector3(-1, 3, -4), Vector3(0, 0.5, 2.5), Vector3(0, 0, -3)][i]
			n.vivre({"x": -4.0 + i * 2.0, "y": 0.0, "z": -1.0, "yaw": 0.4 * i, "an": "lie" if t > 0 else "idle", "mv": 0.0}, dt, false); if n.mou and int(_tt * 60) % 40 == 0: print("SCRIPT VIE ", i, " t%.1f " % _tt, n.mou.bassin().snappedf(0.01), " pose ", n.mou.pose)
	func _init(q: String) -> void:
		super._init(); Maison.charger(); o = Vector3(0, -1000, 0); position = o; b(Vector3(0, -0.05, 0), Vector3(40, 0.1, 40), mat("beton_sol", Color(0.8, 0.8, 0.82), 0.3, 0.5)); b(Vector3(0, 5, -9), Vector3(40, 10, 0.1), mat("", Color(0.32, 0.34, 0.38), 1, 0.9))
		finir(); env.ambient_light_energy = 1.0; for x in [-6.0, 0.0, 6.0]: lampe(Vector3(x, 4.5, 3.5), Color(1, 0.96, 0.9), 3.0, 12.0, x == 0.0); lampe(Vector3(x, 4.0, -4.0), Color(0.85, 0.92, 1), 2.0, 12.0, false)
		var k := q.get_slice("-", 1); var MO := Auto.POSTE.keys()
		if k.begins_with("v") and k.length() == 2:   # la garde-robe portée : a b c hommes, d e f femmes ; tous les hauts, bas et chaussures
			var fe := k[1] in "def"; var n0 := "def".find(k[1]) if fe else "abc".find(k[1]); var t0 := Time.get_ticks_msec(); var X := []; for i in 3: X.append(Habits.TABLES[i].keys().filter(func(w): return Habits.va(i, w, fe)))
			for i in 9:
				var n: int = n0 * 9 + i; var h: String = X[0][n % X[0].size()]; var m := 0; if Habits.opt(0, h, "m"): m = Habits.MOTIFS[(n * 3 + 1) % Habits.MOTIFS.size()][0]
				var co := "#0.0.0.0.5.5~%s.%d.%d~%s.0.0~%s.0.0~%s.%d.0~%s.0.0~%d" % [h, (n * 5 + 1) % 16 if m or n % 3 == 0 else 0, m, X[1][n % X[1].size()], X[2][n % X[2].size()], (Habits.T.keys() + ["", "", ""])[n % 10], n % 16, (Habits.L.keys() + ["", "", ""])[(n * 3) % 7], n % 9]
				var mo: String = Allure.TETES[fe][n % (10 if fe else 12)]; var a := Perso.new(mo); add_child(a); a.femme = fe; a.equiper(null); Tenues.teindre(a, mo, co); a.vivre({"x": (i - 4) * 0.72, "y": 0.0, "z": -0.4, "yaw": 0.0 if not "--dos" in OS.get_cmdline_user_args() else PI, "an": "", "mv": 0.0}, 0.03, false)
				var e := Label3D.new(); e.text = "%s\n%s %s" % [h, X[1][n % X[1].size()], X[2][n % X[2].size()]]; e.font_size = 24; e.pixel_size = 0.004; e.position = Vector3((i - 4) * 0.72, 2.12, -0.4); add_child(e)
			print("HABITS ", k, " ", Time.get_ticks_msec() - t0, " ms")
		elif k.begins_with("h") and k.length() == 3:   # tous les modèles, huit par image : ce qu'on peut découper (habits.gd)
			var L := []; for f in DirAccess.get_files_at("res://assets/persos"): var n := f.trim_suffix(".import"); if n.ends_with(".glb") and not n in L and ("_Male_" in "_" + n) == (k[1] == "h"): L.append(n)
			for i in 9:
				if int(k[2]) * 9 + i >= L.size(): break
				var n: String = L[int(k[2]) * 9 + i].trim_suffix(".glb"); var a := Perso.new(n); add_child(a); a.equiper(null); a.vivre({"x": (i - 4) * 0.72, "y": 0.0, "z": -0.4, "yaw": 0.0, "an": "levemains", "mv": 0.0}, 0.03, false)
				var e := Label3D.new(); e.text = n.replace("_Male", "").replace("Female_", "").replace("_", " "); e.font_size = 26; e.pixel_size = 0.004; e.position = Vector3((i - 4) * 0.72, 2.12, -0.4); add_child(e)
		elif k.begins_with("mi"):   # les gestes de la roue d'actions, quatre par image
			for i in 4:
				var n: String = Mimes.L[int(k[2]) * 4 + i]; var a := Perso.new(["Male_Adult_04", "Female_Adult_13", "Male_Adult_10", "Sports_Male_02"][i % 4]); add_child(a); a.equiper(null); a.set_meta("mime", n); a.set_meta("p", Vector3((i - 1.5) * 1.05, 0, -0.5))
				var e := Label3D.new(); e.text = n; e.font_size = 40; e.pixel_size = 0.004; e.position = a.get_meta("p") + Vector3(0, 2.1, 0); add_child(e)
		elif k == "rubis":   # les artistes du Rubis
			for i in 6:
				var a := Perso.new((["RubisBeach", "Rubis2", "Rubis7"] + ["RubisEster"].filter(func(x): return ResourceLoader.exists("res://assets/persos/%s.glb" % x)))[i % (4 if ResourceLoader.exists("res://assets/persos/RubisEster.glb") else 3)]); add_child(a); a.equiper(null); a.set_meta("p", Vector3((i - 2.5) * 0.85, 0, 0.0)); a.set_meta("mime", "")
		elif k == "poignet":   # la montre au poignet, bras nu puis manche longue
			for i in 6:
				var a := Perso.new(["Male_Adult_13", "Male_Adult_05", "Female_Adult_08"][i % 3]); add_child(a); a.femme = i % 3 == 2; a.equiper(null); Tenues.teindre(a, a.modele, "#0.0.0.0.5.5~%s.0.0~clair.0.0~blanches.0.0~-~-~0" % ["tee", "blanche", "survet"][i / 2]); a.montre("w_daydate_or"); a.set_meta("p", Vector3((i - 2.5) * 0.62, 0, 2.0)); a.set_meta("mime", "")
		elif k.begins_with("moto"):
			var L := MO if k == "moto" else ["naked", "sport"]
			for i in L.size(): var a := Auto.de({"m": L[i], "c": ["46b4e6", "c79a1c", "c0161a", "e2561a", "14315e", "c0161a"][MO.find(L[i])]}); add_child(a); a.poser(Vector3((i % 3 - 1) * 2.5, 0, -2.2 + (i / 3) * 3.3) if k == "moto" else Vector3(i * 2.4 - 1.2, 0, 0.6), 0.9 if k == "moto" or i == 0 else -1.2); a.piloter(["Male_Adult_05", "Female_Adult_13", "Male_Adult_08"][i % 3]) if i != 3 or k != "moto" else null; a.vit = Vector2(sin(a.cap), cos(a.cap)) * 12.0
		elif k in ["ca", "cb", "cc", "cd"]:   # des voitures cognées, de peu à beaucoup
			var M: Array = {"ca": ["golf", "e46", "twingo2", "720s", "duster", "police", "classeg", "911"], "cb": ["twingo2", "e46"], "cc": ["golf", "720s"], "cd": ["police", "mustang"]}[k]
			for i in M.size():
				var a := Auto.de({"m": M[i], "c": ["c0161a", "20456b", "3f73a0", "e2561a", "8b8f94", "f4f1e6", "3f4a3a", "c79a1c"][i]}); add_child(a); a.poser(Vector3((i % 4 - 1.5) * 4.0, 0, -3.4 + (i / 4) * 5.6) if k == "ca" else Vector3(i * 4.6 - 2.3, 0, 0), 0.5 if i % 2 == 0 or k == "ca" else -0.6); var T := a.t()
				var L: Array = [[[0.4, 0.5, 9.0, 9.0]], [[0.3, 0.5, 9.0, 16.0], [0.3, 0.5, 9.0, 14.0]], [[9.0, 0.5, 0.4, 14.0], [9.0, 0.5, 0.4, 15.0]], [[-0.4, 0.5, 9.0, 20.0], [0.3, 0.5, 9.0, 18.0], [9, 0.5, -0.5, 14.0]]][i % 4 if k == "ca" else 1 + i * 2] if k != "cd" else [[0.2, 0.5, 9.0, 22.0], [0.2, 0.5, 9.0, 22.0], [-0.5, 0.5, 9.0, 18.0], [9, 0.5, 0.9, 16.0], [9, 0.5, 0.9, 16.0]]
				for c in L: Tole.choc(a, Vector3(clampf(c[0], -T.x / 2, T.x / 2), c[1], clampf(c[2], -T.z / 2, T.z / 2)), c[3])
				Tole.montrer(a); a._affaisser(); a.eclairer(true); print("CASSE ", M[i], " ", a.casse, " ", Tole.frais({"m": M[i], "etat": 0.8, "casse": a.casse}))
		elif k in ["foule", "agents"]:   # expo_foule : trente passants ; expo_agents : douze policiers
			var td := Time.get_ticks_usec()
			for i in (30 if k == "foule" else 12): var n := Mines.perso(i + (int(OS.get_environment("GR"))), k == "agents"); add_child(n); Mines.habiller(n); for f in 20: n.vivre({"x": (i % 10 - 4.5) * 0.85, "y": 0.0, "z": 0.6 - (i / 10) * 1.7, "yaw": 0.2 if i % 2 else -0.1, "an": "idle", "mv": 0.0}, 0.033, false)
			print("SCRIPT MO ", (Time.get_ticks_usec() - td) / 1000, " ms")
		elif k.begins_with("heros"):   # expo_heros=<modèle> : un personnage dans cinq gestes ; sans nom, tous côte à côte
			var qui := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("--qui="): qui = a.get_slice("=", 1)
			var L := [qui, qui, qui, qui, qui] if not "," in qui else Array(qui.split(","))
			for i in L.size():
				var n := Perso.new(L[i]); n.equiper(null); add_child(n); var an: String = ["idle", "phone", "table", "walk", "assis"][i % 5] if not "," in qui else "idle"
				for f in 30: n.vivre({"x": (i - (L.size() - 1) / 2.0) * 0.95, "y": 0.0, "z": -0.6, "yaw": 0.25 if i % 2 else -0.15, "an": an if an != "walk" else "", "mv": 1.0 if an == "walk" else 0.0}, 0.033, false)
		elif k == "fx":   # --qui=choc,feu : chaque effet à cinq âges (0,05 à 1,6 s), de gauche à droite ; à prendre avec --attend=3
			var qui := "choc"; for a in OS.get_cmdline_user_args(): if a.begins_with("--qui="): qui = a.get_slice("=", 1)
			var Q := qui.split(",");
			for i in Q.size(): for j in 5: _fx(Q[i], Vector3((j - 2) * (1.25 if Q[i] != "explosion" else 9.0), [0.1, 1.2, 2.3][i] if Q[i] != "explosion" else 0.4, 1.2 - i * 0.6 if Q[i] != "explosion" else -5.0), [0.05, 0.15, 0.35, 0.8, 1.7][j] * (1.0 if Q[i] != "explosion" else 1.6))
		elif k == "corps": _chutes()
		elif k == "impact": _impacts()
		elif k == "sieges":
			Dehors.charger(); for i in 5: var a := Auto.new(["bagagiste", "repousseur", "navette", "tracteur", "chariot"][i]); add_child(a); a.poser(Vector3([-5.0, -2.6, -0.4, 2.4, 5.4][i], 0, -1.0 if i != 1 else -4.0), [0.6, 0.6, -0.5, 0.7, -0.7][i]); a.piloter("Male_Adult_08"); if "--rayons" in OS.get_cmdline_user_args(): _rayons(a)
		elif k in ["engins", "avions"]:   # tout ce qui se conduit en plus
			Dehors.charger(); var L := Engins.TOUS.slice(0, 9) if k == "engins" else Engins.AVIONS; var x := -16.0
			for i in L.size(): var a := Auto.new(L[i]); add_child(a); var w: float = a.t().x; x += w / 2; a.poser([Vector3(-4.6, 0, 3), Vector3(-7.4, 0, -3), Vector3(-2.6, 0, -4), Vector3(9, 0, -6), Vector3(2.6, 0, -4), Vector3(-11, 0, -5), Vector3(-1.4, 0, 4), Vector3(1.8, 0, 4), Vector3(4.6, 0, 3.4)][i] if k == "engins" else [Vector3(-14, 0, 2), Vector3(0, 0, 2), Vector3(24, 0, -22), Vector3(-26, 0, -18), Vector3(4, 0, -50), Vector3(-48, 0, -60)][i], 0.45); x += w / 2 + 1.0; print("ENGIN ", L[i], " ", a.t(), " ", a.caisse.mesh.get_aabb())
		elif k == "vie":   # restaurant, sport, prison : tous tournés vers nous (cap 0 = +z)
			var L := ["bistrot", "tolix", "banquette", "siege_barbier", "tapis_course", "banc_muscu", "halteres", "cafetiere", "frigo_boisson", "sac_frappe", "lit_prison", "wc_prison", "babyfoot", "incline", "traction"]
			for i in L.size(): pose("m:" + L[i], Vector3((i % 5 - 2) * 2.3, 0, 2.6 - (i / 5) * 3.0), 0.0, 1.0, false); texte(Vector3((i % 5 - 2) * 2.3, 0.02, 3.6 - (i / 5) * 3.0), 0.0, L[i], 0.2, Color.WHITE); print("VIE ", L[i], " ", Materiel.mesh(L[i]).get_aabb())
			b(Vector3(0, 1.4, 5.6), Vector3(2.4, 0.04, 0.5), mat("bois")); for i in 7: pose("m:" + ["sandwich", "burger", "frites", "beignets", "gateau", "gaufre", "plateau_burger"][i], Vector3(-1.0 + i * 0.33, 1.42, 5.6), 0.0, 1.0, false)
		elif k == "pro":
			var L := ["billard", "jukebox", "flipper", "lit_medical", "brancard", "chaise_bureau", "banc_attente", "fontaine", "perfusion", "moniteur"]
			for i in L.size(): pose("m:" + L[i], Vector3((i % 5 - 2) * 2.7, 0, 1.6 + (i / 5) * 2.6), 0.0, 1.0, false); texte(Vector3((i % 5 - 2) * 2.7, 0.03, 2.9 + (i / 5) * 2.6), 0.0, L[i], 0.2, Color.WHITE); print("SCRIPT VIE ", L[i], " ", Materiel.mesh(L[i]).get_aabb())
		elif k == "plat":
			for i in 3: Plateau.servir(self, ["cocaine", "herbe", "ecstasy"][i], Vector3(-0.5 + i * 0.5, 1.0, -0.6)); b(Vector3(0, 0.97, -0.6), Vector3(1.8, 0.06, 0.7), mat("bois", Color(0.6, 0.45, 0.33), 0.6, 0.4))
		elif k == "bleu":
			var L := Auto.CAT.keys(); for i in L.size(): var a := Auto.de({"m": L[i], "c": "2a5fd0", "tun": {"peint": true, "kit": 2}}); add_child(a); a.poser(Vector3((i % 7 - 3) * 3.6, 0, -6.0 + (i / 7) * 4.4), 0.7)
		else:
			var M := ["golf", "e46", "911", "gtr", "mustang", "twingo2", "720s", "duster"]; var S: int = {"ga": 2, "gb": 2, "gc": 2}.get(k, 8)
			for i in S:
				var T: Array = Tuning.TOUT[[1, 2, 5, 0, 3, 4, 2, 5][i] if not k.begins_with("g") else [[1, 2], [5, 4], [2, 1]]["abc".find(k[1])][i]]; var m: String = M[i] if not k.begins_with("g") else [["e30", "gtr"], ["golf", "classeg"], ["911", "720s"]]["abc".find(k[1])][i]; var t := Tuning.compris(m, T[1]); t.c2 = T[3]
				if k == "ail": t = {"ail": 1 + i % 5, "capot": i % 4, "echap": 1 + i % 4, "kit": i % 4, "deco": i, "c2": "f4f1e6"}
				var a := Auto.de({"m": m, "c": T[2], "tun": t}); add_child(a); a.poser((Vector3((i % 4 - 1.5) * 4.0, 0, -3.4 + (i / 4) * 5.6) if S > 2 else Vector3(i * 4.6 - 2.3, 0, 0)), 0.55 if k != "dos" and k != "ail" and not (S == 2 and i == 1) else PI - 0.6)
	func _process(_d: float) -> void:
		_im_pas(_d)
		for a in get_children():
			if a is Auto: a._tourner()
			elif a is Perso and a.has_meta("p"): var p: Vector3 = a.get_meta("p"); a._m0 = Time.get_ticks_msec() - 820; a.vivre({"x": p.x, "y": 0.0, "z": p.z, "yaw": 0.12, "an": a.get_meta("mime"), "mv": 0.0}, 0.03, false); a._m0 = Time.get_ticks_msec() - 820
