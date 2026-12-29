class_name Auto extends CharacterBody3D
## Une voiture : le modèle (assets/ville/autos), la conduite, les chocs. Avant vers +z.
## nom, prix neuf, vitesse de pointe km/h, 0 à 100 en s, tenue de route, serrure (0 à 4), rareté (poids dans la rue ; 0 = jamais), quartiers riches
const CAT := {
	"twingo2": ["Renault Twingo 2", 3000, 165, 12.6, 0.86, 0, 5, 0], "twingo": ["Renault Twingo", 2200, 151, 14.0, 0.80, 0, 10, 0], "clio": ["Renault Clio", 2600, 170, 12.0, 0.84, 0, 10, 0], "205": ["Peugeot 205", 3400, 172, 11.0, 0.88, 0, 8, 0], "logan": ["Dacia Logan", 5200, 165, 13.0, 0.80, 0, 8, 0],
	"golf": ["Volkswagen Golf II", 5600, 180, 10.5, 0.86, 0, 8, 0], "500": ["Fiat 500", 9500, 110, 26.0, 0.85, 0, 3, 0], "e46": ["BMW Série 3", 8200, 220, 8.4, 0.90, 1, 7, 0], "mini": ["Mini Cooper S", 12500, 222, 7.4, 0.96, 1, 5, 0], "duster": ["Dacia Duster", 14500, 175, 11.0, 0.84, 1, 8, 0],
	"208": ["Peugeot 208", 17500, 208, 8.3, 0.92, 1, 9, 0], "206": ["Peugeot 206 Rallye", 24000, 212, 6.6, 1.04, 1, 2, 0], "model3": ["Tesla Model 3", 38000, 225, 5.3, 0.95, 2, 4, 1], "evoque": ["Range Rover Evoque", 41000, 217, 7.6, 0.90, 2, 3, 1], "gta": ["Alpine GTA Turbo", 48000, 250, 6.3, 0.98, 2, 1, 1],
	"e30": ["BMW M3 E30", 64000, 241, 6.5, 1.02, 2, 1, 1], "classeg": ["Mercedes Classe G", 92000, 210, 5.8, 0.82, 3, 2, 1], "a110": ["Alpine A110 Berlinette", 98000, 215, 6.4, 1.04, 2, 0.6, 1], "mustang": ["Ford Mustang GT500", 105000, 290, 3.6, 0.95, 3, 1, 1], "911": ["Porsche 911 S", 125000, 230, 6.0, 1.05, 3, 0.8, 1],
	"r34": ["Nissan Skyline GT-R", 150000, 268, 4.7, 1.10, 3, 0.4, 1], "gtr": ["Nissan GT-R", 118000, 315, 2.9, 1.14, 3, 0.6, 1], "720s": ["McLaren 720S", 270000, 341, 2.9, 1.18, 4, 0.25, 1], "aventador": ["Lamborghini Aventador SV", 430000, 350, 2.8, 1.16, 4, 0.22, 1], "one": ["Koenigsegg One:1", 2800000, 440, 2.6, 1.25, 4, 0.05, 1],
	"police": ["Voiture de police", 30000, 238, 6.2, 1.02, 9, 0, 0], "taxi": ["Taxi", 9000, 190, 9.5, 0.86, 1, 0, 0], "ambulance": ["Ambulance", 22000, 165, 11.0, 0.78, 2, 0, 0], "pompier": ["Camion de pompiers", 38000, 128, 19.0, 0.72, 2, 0, 0], "voiturette": ["Voiturette de golf", 4800, 38, 14.0, 0.92, 0, 0, 0], "fourgon": ["Fourgon blindé", 60000, 120, 22.0, 0.70, 9, 0, 0], "helico": ["Hélicoptère EC135", 1900000, 254, 6.0, 1.0, 3, 0, 1],
	"scooter": ["Vespa ancienne", 1900, 92, 17.0, 0.82, 0, 4, 0], "cafe": ["Café Racer 750", 7200, 176, 5.6, 0.94, 0, 1.6, 0], "cross": ["KTM 450 Enduro", 8900, 148, 5.0, 0.96, 0, 1.6, 0], "naked": ["Yamaha MT-09", 9800, 220, 3.4, 1.02, 1, 1.8, 0],
	"bagagiste": ["Tracteur à bagages", 9000, 42, 13.0, 0.86, 1, 0, 0], "repousseur": ["Repousseur d’avion", 46000, 34, 16.0, 0.74, 1, 0, 0], "traiteur": ["Camion traiteur", 27000, 96, 20.0, 0.70, 1, 0, 0], "citerne": ["Camion-citerne", 68000, 92, 26.0, 0.62, 1, 0, 0], "bus": ["Autobus", 52000, 104, 21.0, 0.68, 1, 0, 0],
	"escalier": ["Passerelle mobile", 18000, 34, 15.0, 0.72, 1, 0, 0], "navette": ["Navette du terminal", 5200, 36, 12.0, 0.90, 0, 0, 0], "tracteur": ["Tracteur agricole", 14000, 48, 17.0, 0.80, 0, 0, 0], "chariot": ["Chariot élévateur", 11000, 27, 9.0, 0.88, 0, 0, 0],
	"petit": ["Petit avion de tourisme", 160000, 230, 9.0, 1.0, 1, 0, 1], "coucou": ["Avion de brousse", 90000, 205, 9.0, 1.0, 1, 0, 0], "turbo": ["Avion à hélices", 2400000, 480, 12.0, 1.0, 2, 0, 1], "jet": ["Jet privé", 7500000, 870, 9.0, 1.0, 2, 0, 1], "avion": ["Avion de ligne", 38000000, 840, 14.0, 1.0, 2, 0, 1], "cargo": ["Avion-cargo", 52000000, 780, 17.0, 1.0, 2, 0, 1],
	"custom": ["Harley Knucklehead", 24000, 165, 7.2, 0.84, 1, 0.7, 1], "sport": ["Ducati Panigale V4", 29000, 305, 2.9, 1.10, 2, 0.5, 1]}
## les motos : où l'on s'assoit, où sont les mains (à gauche ; l'écart de la droite) et les pieds, et combien le buste penche
const POSTE := {"scooter": {"selle": Vector3(0, 0.80, -0.26), "guidon": Vector3(0.27, 0.93, 0.21), "pied": Vector3(0.12, 0.33, 0.12), "dos": 0.04}, "cafe": {"selle": Vector3(0, 0.84, -0.34), "guidon": Vector3(0.33, 1.12, 0.31), "pied": Vector3(0.21, 0.36, -0.16), "dos": 0.30},
	"naked": {"selle": Vector3(0, 0.84, -0.27), "guidon": Vector3(0.31, 1.11, 0.29), "pied": Vector3(0.18, 0.40, -0.28), "dos": 0.26}, "cross": {"selle": Vector3(0, 0.98, -0.22), "guidon": Vector3(0.36, 1.18, 0.14), "pied": Vector3(0.20, 0.40, -0.16), "dos": 0.10, "dx": 0.02},
	"custom": {"selle": Vector3(0.04, 0.82, -0.27), "guidon": Vector3(0.41, 1.01, 0.20), "pied": Vector3(0.24, 0.30, 0.22), "dos": 0.0, "dx": 0.05}, "sport": {"selle": Vector3(0, 0.80, -0.26), "guidon": Vector3(0.30, 0.91, 0.42), "pied": Vector3(0.16, 0.47, -0.32), "dos": 0.62}}
const SIEGES := {   # les engins ouverts : on voit celui qui conduit
	"voiturette": {"selle": Vector3(0.27, 0.74, -0.22), "guidon": Vector3(0.15, 0.94, 0.38), "pied": Vector3(0.11, 0.34, 0.42), "dos": 0.02, "dx": 0.27, "px": 0.27},
	"navette": {"selle": Vector3(0.30, 0.80, -0.25), "guidon": Vector3(0.15, 1.08, 0.36), "pied": Vector3(0.11, 0.24, 0.40), "dos": 0.02, "dx": 0.30, "px": 0.30},
	"bagagiste": {"selle": Vector3(0.40, 0.72, -0.30), "guidon": Vector3(0.14, 1.17, 0.10), "pied": Vector3(0.09, 0.61, 0.20), "dos": 0.02, "dx": 0.36, "px": 0.42},
	"repousseur": {"selle": Vector3(0.45, 0.60, 2.38), "guidon": Vector3(0.15, 0.96, 2.82), "pied": Vector3(0.11, 0.21, 2.86), "dos": 0.02, "dx": 0.45, "px": 0.45},
	"tracteur": {"selle": Vector3(0.0, 1.62, -0.62), "guidon": Vector3(0.17, 1.98, 0.02), "pied": Vector3(0.20, 1.27, 0.0), "dos": 0.02, "dx": 0.0, "px": 0.0},
	"chariot": {"selle": Vector3(0.0, 1.12, -0.32), "guidon": Vector3(0.14, 1.42, 0.12), "pied": Vector3(0.14, 0.93, 0.22), "dos": 0.02, "dx": 0.0, "px": 0.0}}
const TEINTES := ["d8d8d6", "1a1b1e", "8b8f94", "3c4046", "7d1414", "14315e", "20456b", "3f4a3a", "a89c84", "5b1f28", "c9c4b6", "0f3b32", "b5541c", "c79a1c"]
const SECOURS := ["police", "ambulance", "pompier"]
const LIVREE := ["police", "taxi", "ambulance", "pompier", "fourgon", "206", "a110"]   # celles-là gardent leurs couleurs
static var MOD := {}     # modèle -> {caisse, r0…r3, c: centres, t: taille, r: rayon}
var modele := ""
var num := 0                 # son numéro pour tous les joueurs d'une partie
var coul := Color.BLACK
var repeinte := false
var cap := 0.0
var vit := Vector2.ZERO      # dans le plan, repère du monde
var y := 0.0
var gaz := 0.0
var frein := 0.0
var volant := 0.0
var frein_main := false
var braq := 0.0
var etat := 1.0              # 1 neuve, 0 épave
var phares := false
var moteur := false
var caisse: MeshInstance3D
var roues: Array = []
var toit := Vector2.ZERO     # roulis, tangage
var pneus := 0               # pneus crevés, un bit par roue
var _pench := Vector2.ZERO   # la caisse s'affaisse du côté du pneu crevé
var _tire := 0.0             # et la voiture tire de ce côté
var roule := 0.0
var glisse := 0.0
var regime := 0.0
var volee := false
var connue := false            # ses plaques sont signalées à la police
var age := 0.0                 # depuis combien de temps elle est volée
var tun := {}                  # le tuning (voir Tuning) et ce qu'il change à la conduite
var kv := 1.0; var ka := 1.0; var kf := 1.0; var kh := 1.0; var kd := 1.0
var nmax := 0.0                # nitro : bouteilles, réserve de 0 à 1, bouton
var nos := 1.0
var pousse := false
var extra: Node3D              # les pièces ajoutées
var sorties: Array = []        # où sortent les flammes
var _fl: Array = []
var haut := 0.0                # la caisse rabaissée ou levée
var kroue := 1.0
var pilote: Perso              # moto : celui qui est dessus
var prep := 0                  # moteur préparé : +6 % par niveau
var a_moi := -1              # numéro dans le garage du joueur
var coffre := {}
var sirene := false
var _ouvrants := {}          # fourgon : portes arrière et argent
var _gy: Array = []
var _ha: Array = []            # l’éclat bleu, visible de loin
var _ph: SpotLight3D
static var mouille := 0.0      # la route sous la pluie : 0 sèche, 1 trempée
var renversee := false       # sur le toit ou sur le flanc : il faut la remettre sur ses roues
var assise := 0.0            # hauteur de la caisse au repos (tuning)
var _ch: Chassis             # sa physique (chassis.gd), créée la première fois qu'elle bouge
static var pousses: Array = []      # les voitures vides qu'un choc fait encore bouger
var _guide := -9
func chassis() -> Chassis:
	if _ch == null: _ch = Chassis.new(self)
	return _ch
func culbute() -> bool: return _ch != null and _ch.corps != null
func axe(i: int) -> float: return MOD[modele].c[i].y - (0.05 if pneus & 1 << i else 0.0)
func retombe(f: float) -> void:   # retour au sol après un saut
	if f > 4.0: choc.emit(minf(f * 0.75, 12.0), null); etat = maxf(minf(etat, Tole.PLANCHER), etat - maxf(0.0, f - 6.0) * 0.006)
var lisse := 1.0             # bonus de tenue (police)
signal choc(force: float, quoi: Object)
var casse := Tole.neuf()     # tôle, vitres, feux, pare-chocs (tole.gd)
var _vrille := 0.0           # un choc de travers fait pivoter la voiture

static func vmax(m: String) -> float: return 13.0 + CAT[m][2] * 0.118    # m/s dans le jeu
static func accel(m: String) -> float: return clampf(52.0 / CAT[m][3], 2.4, 15.0) if CAT[m][3] > 3.4 else clampf(30.0 / CAT[m][3] + 5.5, 2.4, 17.0)
static func puissance(m: String) -> float: return clampf((CAT[m][2] - 110.0) / 260.0 * 0.6 + (12.0 - CAT[m][3]) / 9.5 * 0.4, 0.03, 1.0)
static func modeles(m: String) -> Dictionary:
	if MOD.has(m): return MOD[m]
	if m == "helico": MOD[m] = Heli.fiche(); return MOD[m]
	if Engins.est(m): MOD[m] = Engins.fiche(m); return MOD[m]
	var s: Node3D = load("res://assets/ville/autos/%s.glb" % m).instantiate(); var J := infos(m); var o := {"t": Vector3(J.taille[0], J.taille[1], J.taille[2]), "c": J.centres.map(func(q): return Vector3(q[0], q[1], q[2])), "r": J.rayon}; var b := Color(J.peinture[0], J.peinture[1], J.peinture[2])
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var me := n.mesh
		for k in me.get_surface_count():
			var nom := str(me.surface_get_material(k).resource_name).get_slice(".", 0); var a := ShaderMaterial.new(); a.shader = load("res://shaders/auto.gdshader"); a.set_shader_parameter("base", Vector3(b.r, b.g, b.b)); a.set_shader_parameter("imagee", nom != "plat"); a.set_shader_parameter("decoupe", J.jantes != ""); a.set_shader_parameter("tout", m == "duster"); a.set_shader_parameter("taille", o.t); if Portes.a(m): Portes.regler(a, m)
			if nom != "plat": a.set_shader_parameter("image", load("res://assets/ville/autos/%s.webp" % nom))
			me.surface_set_material(k, a)
		o[str(n.name)] = me; o[str(n.name) + "_p"] = n.position
	s.free()
	if J.jantes != "":   # les roues viennent d'un autre modèle, mises à la taille
		var q := modeles(J.jantes); for i in 4: o["r%d" % i] = q["r%d" % i]
		o.k = J.rayon / q.r
	MOD[m] = o; return o
static var _inf := {}
static func infos(m: String) -> Dictionary:
	if m == "helico" or Engins.est(m): return {"peinture": [0.93, 0.94, 0.95], "jantes": ""}
	if _inf.is_empty(): _inf = JSON.parse_string(FileAccess.get_file_as_string("res://data/ville_autos.json"))
	return _inf[m]
static func au_hasard(riche: bool, g: RandomNumberGenerator) -> String:
	var s := 0.0; for k in CAT: s += CAT[k][6] * (4.0 if riche and CAT[k][7] else 1.0) * (0.3 if riche and not CAT[k][7] else 1.0) * (0.35 if not riche and CAT[k][7] else 1.0)
	var x := g.randf() * s
	for k in CAT: x -= CAT[k][6] * (4.0 if riche and CAT[k][7] else 1.0) * (0.3 if riche and not CAT[k][7] else 1.0) * (0.35 if not riche and CAT[k][7] else 1.0); if x <= 0 and CAT[k][6] > 0: return k
	return "clio"

var pretee := false       # prêtée pour une garde : ce n'est pas un vol
var essence := randf_range(0.35, 1.0)     # le réservoir, de 0 à 1 : un plein fait environ 45 km
var plaque := new_plaque()
static func new_plaque() -> String: return "%s%s-%03d-%s%s" % [_L(), _L(), randi() % 1000, _L(), _L()]
static func _L() -> String: return "ABCDEFGHJKLMNPQRSTVWXYZ"[randi() % 23]
func rapport() -> String:   # la vitesse engagée, affichée au compteur
	var v := vit.dot(Vector2(sin(cap), cos(cap))); return "R" if v < -0.4 else ("N" if v < 0.4 else "D%d" % clampi(1 + int(vit.length() / vmax(modele) * 6.0), 1, 6))
func _init(m: String, c = null) -> void:
	modele = m; collision_layer = 16; collision_mask = 17; motion_mode = MOTION_MODE_FLOATING; var M := modeles(m); repeinte = c != null and not m in LIVREE and not Engins.est(m); coul = c if repeinte else Color(infos(m).peinture[0], infos(m).peinture[1], infos(m).peinture[2])
	var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(M.t.x * 0.9, minf(M.t.y, 1.6) - 0.35, M.t.z * 0.97) if m != "helico" else Vector3(2.4, 3.4, 7.4); s.shape = b; s.position.y = 0.35 + b.size.y / 2 if m != "helico" else 1.72; if Avion.E.has(m): b.size = Avion.E[m].f; s.position.y = Avion.E[m].y + b.size.y / 2
	add_child(s); kroue = M.get("k", 1.0)
	caisse = MeshInstance3D.new(); caisse.mesh = M.caisse; add_child(caisse); caisse.visibility_range_end = 420.0
	for i in M.c.size() if Engins.est(m) else 4: if M.has("r%d" % i): var r := MeshInstance3D.new(); r.mesh = M["r%d" % i]; r.position = M.c[i]; r.scale = Vector3.ONE * M.get("k", 1.0); r.visibility_range_end = 140.0; (caisse if POSTE.has(m) else self).add_child(r); roues.append(r)
	for k in ["porte_g", "porte_d", "butin"]: if M.has(k): var r := MeshInstance3D.new(); r.name = k; r.mesh = M[k]; r.position = M[k + "_p"]; r.visibility_range_end = 200.0; r.visible = k != "butin"; caisse.add_child(r); _ouvrants[k] = r
	repeindre(coul, repeinte); if m == "helico": Heli.batir(self)
	if Avion.E.has(m): caisse.visibility_range_end = 2600.0; Avion.batir(self)
	if m in SECOURS: for x in [-0.32, 0.32] if m != "pompier" else [-0.75, 0.75]: var l := OmniLight3D.new(); l.light_color = Color(0.12, 0.3, 1.0); l.omni_range = 16; l.light_energy = 0; l.position = Vector3(x, M.t.y - 0.1, {"ambulance": 0.9, "pompier": 3.1}.get(m, 0.0)); add_child(l); _gy.append(l); var h := Signaux.halo(5.0); h.position = l.position; h.visible = false; add_child(h); _ha.append(h)
## une voiture du garage, telle qu'on l'a transformée
static func de(q: Dictionary) -> Auto: var a := Auto.new(q.m, Color(q.c)); a.etat = q.get("etat", 1.0); a.salir(float(q.get("crasse", 0.0))); a.connue = q.get("connue", false); a.prep = int(q.get("prep", 0)); a.tuner(q.get("tun", {}), q.c); a.abimer(q.get("casse")); return a
func noter(q: Dictionary) -> void: q.etat = etat; q.crasse = crasse; q.casse = casse.duplicate(true)      # ce que le garage retient d'elle
func abimer(x: Variant) -> void:
	if vol: return
	casse = Tole.sain(x); _affaisser(); if not Tole.intacte(casse) or caisse.has_node("traverse0") or caisse.has_node("traverse1") or x != null: Tole.montrer(self)
func tuner(q: Dictionary, c = null) -> void:
	tun = q.duplicate(); if c != null and (not modele in LIVREE or tun.get("peint", false)): repeindre(Color(c))
	if tun or extra: Tuning.poser(self)
func coucher() -> void: _pench = Vector2(1.15, 0.0); _assiette(0.02)
## renversée par une voiture : elle décolle, tournoie, glisse et reste couchée jusqu'à ce qu'on la relève
var jet := Vector3.ZERO
var vire := Vector3.ZERO
var saut := 0.0
func culbuter(v: Vector2, force: float) -> void:
	jet = Vector3(v.x, clampf(force * 0.24, 0.8, 5.5), v.y); vire = Vector3(randf_range(-1, 1), randf_range(-1, 1), signf(randf() - 0.5) * 1.4) * clampf(force * 0.42, 1.0, 7.0); vit = Vector2.ZERO; elan = Vector2.ZERO; collision_layer = 0; etat = maxf(0.05, etat - force * 0.012)
func en_l_air() -> bool: return jet != Vector3.ZERO
func relever() -> void:
	if est_moto() and (_pench.x != 0.0 or en_l_air()): jet = Vector3.ZERO; saut = 0.0; collision_layer = 16; caisse.position.y = 0.0; _affaisser(); _assiette(0.02)
func _voltiger(dt: float) -> void:
	jet.y -= 15.0 * dt; var p := position; var d := Vector3(jet.x, 0, jet.z) * dt; var haut := Vector3.UP * 0.6
	var m := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + haut, p + haut + d + d.normalized() * 0.7, 17, [get_rid()]))
	if not m.is_empty(): var n := Vector3(m.normal.x, 0, m.normal.z).normalized(); var z := Vector3(jet.x, 0, jet.z).bounce(n) * 0.35; jet.x = z.x; jet.z = z.z; d = Vector3.ZERO
	position += d; y = Ville.sol(position.x, position.z); position.y = y; saut += jet.y * dt; caisse.rotation += vire * dt
	if saut <= 0.0:
		saut = 0.0; jet.y = -jet.y * 0.28 if jet.y < -2.5 else 0.0; var f := exp(-dt * 3.4); jet.x *= f; jet.z *= f; var but := (1.42 if wrapf(caisse.rotation.z, -PI, PI) >= 0 else -1.42); vire *= exp(-dt * 7.0); caisse.rotation = Vector3(lerp_angle(caisse.rotation.x, 0.0, 1 - exp(-dt * 9)), lerp_angle(caisse.rotation.y, 0.0, 1 - exp(-dt * 3)), lerp_angle(caisse.rotation.z, but, 1 - exp(-dt * 9)))
		if Vector2(jet.x, jet.z).length() < 0.35 and jet.y == 0.0 and absf(wrapf(caisse.rotation.z - but, -PI, PI)) < 0.06: jet = Vector3.ZERO; collision_layer = 16; _pench = Vector2(but, 0.0); caisse.rotation = Vector3(0, 0, but)
	caisse.position.y = saut + 0.12 * absf(sin(caisse.rotation.z))
func est_moto() -> bool: return POSTE.has(modele)
func ouverte() -> bool: return est_moto() or SIEGES.has(modele)
## force de la voiture telle qu'elle est, pour semer la police
func force() -> float: return clampf(puissance(modele) * kv * ka * (1.0 + 0.05 * prep), 0.03, 1.4)
## quelqu'un s'assoit sur la moto (ou en descend : "")
func piloter(m: String, code := "") -> void:
	if not ouverte(): return
	if pilote: pilote.queue_free(); pilote = null
	if m == "": return
	pilote = Perso.new(m); pilote.femme = "Female" in m; caisse.add_child(pilote); pilote.equiper(null); if code: Tenues.teindre(pilote, m, code)
	if est_moto(): pilote.casque(coul)
var vol := {}                  # hélicoptère : pales, montée, posé ou non (heli.gd)
var passager: Perso
func derriere(m: String, code := "") -> void:   # un ami monte à l'arrière
	if passager: passager.queue_free(); passager = null
	if m == "" or not est_moto(): return
	passager = Perso.new(m); passager.femme = "Female" in m; caisse.add_child(passager); passager.equiper(null); if code: Tenues.teindre(passager, m, code)
	passager.casque(Color("2a2c32"))
func _process(dt: float) -> void:
	if vol: Heli.tourner(self, dt); return
	if en_l_air(): _voltiger(dt)
	if passager and is_visible_in_tree():
		var P: Dictionary = POSTE[modele].duplicate(); P.selle += Vector3(0, 0.07, -0.34); P.guidon = Vector3(0.17, P.selle.y + 0.16, P.selle.z + 0.40); P.pied += Vector3(0.03, 0.02, -0.16); P.dos = 0.10; passager.conduire(P, maxf(2.0, vit.length()), 0.0, dt)
	if pilote and is_visible_in_tree():
		var v := get_viewport().get_camera_3d(); if v and v.global_position.distance_squared_to(global_position) > 9000.0: pilote.visible = false; return
		pilote.visible = true; pilote.conduire(POSTE.get(modele, SIEGES.get(modele, SIEGES.voiturette)), vit.length(), braq, dt)
	if pousse or not _fl.is_empty() or not _jet.is_empty(): _flammes()
	if _fr0 > 0.0 or _frot: _frotter(dt)
## le flanc qui racle un mur ou une autre voiture : gerbe d'étincelles tant que ça frotte
var _frot: Node3D; var _fr0 := 0.0; var _frp := Vector3.ZERO
func _frotter(dt: float) -> void:
	_fr0 -= dt
	if _fr0 <= 0.0: Effets.finir(_frot); _frot = null; return
	if not is_instance_valid(_frot): _frot = Effets.boucle("frotte", self)
	if _frot: _frot.global_transform = Transform3D(Effets._vers(Vector3(-vit.x, 1.5, -vit.y)), _frp)
var _jet := []
func _flammes() -> void:
	if Effets.la():
		var oui := pousse and nos > 0.0; if oui == not _jet.is_empty(): return
		if oui: for p in (sorties if sorties else [Vector3(t().x * 0.28, 0.30, -t().z / 2)]): _jet.append(Effets.boucle("nitro", caisse, p, Vector3(0, 0.12, -1)))
		else: for m in _jet: Effets.finir(m)
		if not oui: _jet.clear()
		return
	if _fl.is_empty():
		for p in (sorties if sorties else [Vector3(t().x * 0.28, 0.30, -t().z / 2)]):
			var m := CylinderMesh.new(); m.top_radius = 0.0; m.bottom_radius = 0.045; m.height = 0.55; m.radial_segments = 10; var x := StandardMaterial3D.new(); x.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; x.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; x.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; x.albedo_color = Color(0.35, 0.55, 1.0, 0.8); m.material = x
			var n := MeshInstance3D.new(); n.mesh = m; n.rotation.x = -PI / 2; n.position = p + Vector3(0, 0, -0.27); caisse.add_child(n); _fl.append(n)
	for n in _fl: n.visible = pousse and nos > 0.0; n.scale = Vector3(1, randf_range(0.6, 1.25), 1)
func repeindre(c: Color, o := true) -> void:
	coul = c; repeinte = o; var l := c.srgb_to_linear(); for m in [caisse] + roues: (m as MeshInstance3D).set_instance_shader_parameter("peinture", Vector4(l.r, l.g, l.b, 1.0 if o and m == caisse else 0.0))
var _po := {}                  # portières ouvertes (portes.gd)
func portiere(cote: int, o: float) -> void: if Portes.a(modele): Portes.ouvrir(self, cote, o)
func portes(o: float) -> void: _ouvrants.porte_g.rotation.y = -1.95 * smoothstep(0, 1, o); _ouvrants.porte_d.rotation.y = 1.95 * smoothstep(0, 1, o)
func butin(o: bool) -> void:
	_ouvrants.butin.visible = o; if o and not _ouvrants.has("lampe"): var l := OmniLight3D.new(); l.position = Vector3(0, 2.4, -1.6); l.omni_range = 5.0; l.light_energy = 1.6; l.light_color = Color(1, 0.96, 0.88); caisse.add_child(l); _ouvrants.lampe = l
func t() -> Vector3: return MOD[modele].t
func avant() -> Vector3: return Vector3(sin(cap), 0, cos(cap))
func creves() -> int: return (pneus & 1) + (pneus >> 1 & 1) + (pneus >> 2 & 1) + (pneus >> 3 & 1)
func crever(i: int) -> bool:   # faux si c'est déjà fait, ou si les pneus sont blindés
	if pneus & 1 << i or modele == "fourgon" or i >= roues.size(): return false
	pneus |= 1 << i; _affaisser(); return true
func reparer() -> void: etat = 1.0; pneus = 0; abimer({})
func _affaisser() -> void:
	_pench = Vector2.ZERO; _tire = 0.0; var C: Array = MOD[modele].c
	for i in C.size(): if pneus & 1 << i: _pench += Vector2(-0.012 * signf(C[i].x), 0.012 * signf(C[i].z)); _tire += 0.09 * signf(C[i].x)
	for i in C.size(): if int(casse.r) & 1 << i: _tire += 0.035 * signf(C[i].x)
	for i in roues.size(): roues[i].position = C[i] - Vector3(0, 0.05 if pneus & 1 << i else 0.0, 0)
func kmh() -> float: return absf(vol.v) / Avion.E[modele].vm * CAT[modele][2] if vol.has("ailes") else vit.length() / vmax(modele) * CAT[modele][2]
func poser(p: Vector3, c: float) -> void: position = p; y = p.y; cap = c; rotation = Vector3(0, c, 0); vit = Vector2.ZERO; renversee = false; if _ch: _ch.raz()
func eclairer(o: bool) -> void:
	if o == phares: return
	phares = o; _feux()
var _fr := false
func _feux() -> void: caisse.set_instance_shader_parameter("feux", Vector2(1.0 if phares else 0.0, 1.0 if _fr else 0.0))
## la crasse, de 0 à 1 : elle vient en roulant (vite dans la terre ou sous la pluie), elle part au lavage
var crasse := 0.0
var _crasse := 0.0
func salir(x: float) -> void: crasse = clampf(x, 0.0, 1.0); _crasse = crasse; caisse.set_instance_shader_parameter("sale", crasse)
func _encrasser(m: float, terre: bool) -> void:
	crasse = minf(1.0, crasse + m / (1400.0 if terre else lerpf(30000.0, 9000.0, clampf(mouille, 0.0, 1.0)))); if crasse - _crasse > 0.015: salir(crasse)
func grands_phares(o: bool) -> void:   # une vraie lampe, seulement pour la voiture qu'on conduit
	if o and not _ph: _ph = SpotLight3D.new(); _ph.light_color = Color(1.0, 0.94, 0.82); _ph.spot_range = 55; _ph.spot_angle = 34; _ph.light_energy = 9.0; _ph.spot_attenuation = 0.7; _ph.position = Vector3(0, 0.75, t().z / 2 + 0.1); _ph.rotation = Vector3(-0.06, PI, 0); add_child(_ph)
	if _ph: _ph.visible = o
## une image de conduite ; suppose gaz, frein, volant et frein_main réglés
func conduire(dt: float) -> void:
	if vol: Heli.voler(self, dt); return
	if culbute(): _ch.culbute(dt); return
	if renversee: vit = Vector2.ZERO; return
	var CH: Chassis = null if est_moto() else chassis()
	var f := Vector2(sin(cap), cos(cap)); var r := Vector2(f.y, -f.x); var vf := vit.dot(f); var vl := vit.dot(r); var C: Array = CAT[modele]; var vm := vmax(modele) * (0.70 + 0.30 * etat) * (1.0 + 0.06 * prep) * kv * (1.0 - 0.17 * creves()); var ac := accel(modele) * (0.65 + 0.35 * etat) * (1.0 + 0.08 * prep) * ka
	if self == Bazar.auto: vm *= Bazar.turbo(); ac *= Bazar.turbo()
	pousse = pousse and nmax > 0.0 and nos > 0.0 and gaz > 0.0; nos = maxf(0.0, nos - dt / (1.6 + 1.1 * nmax)) if pousse else minf(1.0, nos + dt / 28.0); if pousse: vm *= 1.10 + 0.04 * nmax; ac *= 1.35 + 0.20 * nmax
	var mou := 1.0; if not Dehors.dedans(position.x, position.z): var q := Dehors.route(position.x, position.z, 6.0); mou = 1.0 if q or Aeroport.dans(position.x, position.z) else (0.95 if modele == "tracteur" else 0.72 if modele in ["duster", "classeg", "evoque"] or haut > 0 else (0.86 if modele in ["cross", "voiturette"] else 0.5))
	_encrasser(vit.length() * dt, mou < 1.0)
	essence = maxf(0, essence - vit.length() * dt / 45000.0 * (1.0 + gaz)); if etat <= 0.02 or essence <= 0 or etat < 0.16 and sin(roule * 0.7) + sin(roule * 0.31) > 1.1: gaz = 0   # à bout, il tousse
	var a := gaz * ac * (1.0 - pow(clampf(vf / vm, 0, 1), 1.7)) * (0.55 + 0.45 * mou)
	if frein > 0: a = -frein * 13.0 * kf if vf > 0.6 else (-frein * ac * 0.55 if vf > -7.0 else 0.0)
	a -= signf(vf) * (0.35 + 0.0016 * vf * vf + (1.0 - mou) * absf(vf) * 0.16); if frein_main: a -= signf(vf) * 5.0
	if gaz <= 0 and frein <= 0 and absf(vf) < 0.5: a = -vf / dt * 0.2
	if gaz > 0 or absf(vf) > 0.6: a += 4.6 * sin(rotation.x)   # la pente freine en montée, pousse en descente
	if CH and CH.en_l_air(): a = 0.0
	vf += a * dt; var adh: float = C[4] * mou ** 0.5 * lisse * kh * (1.0 - 0.24 * mouille) * (1.0 - 0.12 * creves()); var bm := lerpf(0.62, 0.075, clampf(absf(vf) / 38.0, 0, 1) ** 0.6) * (1.25 if frein_main else 1.0); braq = lerpf(braq, clampf(volant + _tire, -1.2, 1.2) * bm, 1 - exp(-dt * 9.0))
	if CH:
		var R := CH.rouler(vf, vl, a, braq, adh, puissance(modele) * 1.15, frein_main, dt); var sol := not CH.en_l_air(); cap += (R[2] + _vrille) * dt; _vrille *= exp(-dt * 4.0); glisse = R[3]; roule += R[0] * dt; regime = clampf(absf(R[0]) / vm, 0, 1)
		if sol: f = Vector2(sin(cap), cos(cap)); r = Vector2(f.y, -f.x)
		vit = f * R[0] + r * R[1]; var fr := frein > 0 or frein_main; if fr != _fr: _fr = fr; _feux()
	else:
		var emp: float = t().z * 0.6; var w := vf / emp * tan(braq); var wmax := 15.5 * adh / maxf(3.0, absf(vf)); var trop := maxf(0.0, absf(w) - wmax); w = clampf(w, -wmax * (1.45 if frein_main else 1.0), wmax * (1.45 if frein_main else 1.0)); cap += (w + _vrille) * dt; _vrille *= exp(-dt * 5.0)
		vl *= exp(-dt * (1.5 if frein_main else 7.5 * adh)); glisse = clampf(absf(vl) / 6.0 + (trop * 0.25 if absf(vf) > 9 else 0.0), 0, 1)
		vit = f * vf + r * vl; roule += vf * dt; regime = clampf(absf(vf) / vm, 0, 1)
		toit = toit.lerp(Vector2(clampf(w * vf * 0.0055, -0.07, 0.07) if not est_moto() else clampf(-atan(w * vf / 9.0), -0.78, 0.78), clampf(-a * 0.0035, -0.035, 0.045)), 1 - exp(-dt * 6)); var fr := frein > 0 or frein_main; if fr != _fr: _fr = fr; _feux()
	var avv := vit; velocity = Vector3(vit.x, 0, vit.y); position.y = y
	if avv.length() > 2.5 and not est_moto():   # une moto sur la route ne pèse rien : on l'envoie voler
		var mo := move_and_collide(velocity * dt, true, 0.05)
		if mo and mo.get_collider() is Auto and (mo.get_collider() as Auto).est_moto():
			var z: Auto = mo.get_collider(); var F0 := avv.length(); z.culbuter(avv * 0.85 + Vector2(-avv.y, avv.x).normalized() * randf_range(-2.0, 2.0), F0); vit *= 0.94; avv = vit; velocity = Vector3(vit.x, 0, vit.y); cogner(mo.get_position(), F0 * 0.45); choc.emit(minf(F0 * 0.5, 7.0), z)
	move_and_slide()
	if get_slide_collision_count():
		var q := get_slide_collision(0); var n := Vector2(q.get_normal().x, q.get_normal().z); var F := maxf(0, -avv.dot(n)); var le := avv + n * F; vit = le * (1.0 - minf(0.25, F * 0.012)) + n * minf(F * 0.18, 3.0); var ou := q.get_position()
		if F > 1.5 and not est_moto(): var bras := Vector2(ou.x - position.x, ou.z - position.z); _vrille = clampf(_vrille - (bras.x * n.y - bras.y * n.x) * F * 0.045, -1.7, 1.7)
		if q.get_collider() is Auto:   # chacune repart selon son poids
			var o: Auto = q.get_collider(); var F2 := maxf(0.0, -(avv - o.vit).dot(n)); var ko := Chassis.masse(o.modele) / (Chassis.masse(o.modele) + Chassis.masse(modele)); vit = avv * (1.0 - minf(0.12, F2 * 0.006)) + n * F2 * 1.15 * ko; Chassis.heurt(self, o, n, ou, F2); o.cogner(ou, F2 * 0.8); F = F2 * minf(1.0, ko * 1.7)
		if CH and absf((vit - avv).dot(Vector2(avant().z, -avant().x))) > Chassis.RENVERSE and F > Chassis.RENVERSE: var z := Vector2(avv.x, avv.y) * 0.55 + n * 2.0; cogner(ou, F); choc.emit(F, q.get_collider()); CH.basculer(Vector3(z.x, 2.6, z.y), F); return
		if le.length() > 6.0 and not est_moto() and absf(q.get_normal().y) < 0.5: _fr0 = 0.12; _frp = Vector3(ou.x, position.y + clampf(ou.y - position.y, 0.35, 0.75), ou.z)
		cogner(ou, F); if F > 3.0: choc.emit(F, q.get_collider())
	if not Dehors.dedans(position.x, position.z):
		var tr := Dehors.tronc(position.x, position.z, 1.0); if tr != Vector2.ZERO: position.x += tr.x; position.z += tr.y; var n := tr.normalized(); var F := maxf(0, -vit.dot(n)); vit += n * F * 1.2; cogner(position + Vector3(-n.x, 0.6, -n.y) * t().z * 0.5, F); if F > 3.0: choc.emit(F, null)
	_assiette(dt)
## un choc de F m/s à l'endroit p : la tôle d'abord, le moteur ensuite
func cogner(p: Vector3, F: float) -> void:
	if vol or self == Bazar.auto and Bazar.a("solide"): return
	if F <= 2.5: return
	var bas := 0.0 if etat <= Tole.PLANCHER and F > 12.0 else minf(etat, Tole.PLANCHER); etat = maxf(bas, etat - maxf(0.0, F - 6.0) * Tole.PERTE * kd); if est_moto(): return
	var r := Tole.choc(self, (Transform3D(Basis(Vector3.UP, cap), position).affine_inverse() * p) if not is_inside_tree() else to_local(p), F); toit.y += clampf(F * 0.004, 0.0, 0.07); Tole.montrer(self); if "roue" in r: _affaisser()
	for q in 2: if "parechoc%d" % q in r: Tole.tomber(self, q)
	if Tole.montre.is_valid(): Tole.montre.call(self, r, p, F)
var elan := Vector2.ZERO
func pousser(v: Vector2) -> void:
	elan += v; if not self in pousses: pousses.append(self)
var _vy := 0.0; var _bas := 0.0
func _assiette(dt: float) -> void:   # hauteur, pente et roues
	if _ch and not est_moto(): _ch.porter(dt); return
	var h := t().z * 0.32; var l := t().x * 0.4; var f := avant(); var r := Vector3(f.z, 0, -f.x); var a := Ville.sol(position.x + f.x * h, position.z + f.z * h); var b := Ville.sol(position.x - f.x * h, position.z - f.z * h); var c := Ville.sol(position.x + r.x * l, position.z + r.z * l); var d := Ville.sol(position.x - r.x * l, position.z - r.z * l)
	var bas_ := maxf((a + b) / 2, minf(a, b)); var vs := clampf((bas_ - _bas) / maxf(dt, 0.004), -14.0, 14.0); _bas = bas_
	if est_moto() and (y > bas_ + 0.05 and _vy != 0.0 or vs < _vy - 0.6 and _vy > -2.0 and vit.length() > 9.0 and absf(vs) < 13.0):   # une bosse prise vite : les roues quittent la route
		_vy -= 9.81 * dt; y += _vy * dt
		if y <= bas_: retombe(-_vy * 0.8); y = bas_; _vy = 0.0
	else: y = lerpf(y, bas_, 1 - exp(-dt * 16)); _vy = clampf(lerpf(_vy, vs, 1 - exp(-dt * 12)), -6.0, 9.0)
	position.y = y; rotation = Vector3(-atan2(a - b, h * 2) * 1.0, cap, 0); var ro := atan2(c - d, l * 2)
	rotation.x = lerp_angle(rotation.x, -atan2(a - b, h * 2), 1.0); caisse.rotation = Vector3(toit.y + _pench.y, 0, toit.x + ro + _pench.x); _tourner()
func _tourner() -> void:
	for i in roues.size(): var ry: float = MOD[modele].r; var s := kroue; roues[i].basis = (Basis(Vector3.BACK, 0.13 * signf(roues[i].position.x) if int(casse.r) & 1 << i else 0.0) * Basis(Vector3.UP, braq if i < (2 if roues.size() > 2 else 1) else 0.0) * Basis(Vector3.RIGHT, fposmod(roule / maxf(0.2, ry), TAU))).scaled(Vector3.ONE * s)
func suivre(p: Vector3, c: float, v: float, dt: float) -> void:   # posée par la circulation, sans calcul de choc
	if vol: Heli.suivre(self, p, c, v, dt); return
	if en_l_air() or culbute(): return
	_guide = Engine.get_process_frames(); var av := (v - vit.length()) / maxf(dt, 0.004); _pi = lerpf(_pi, clampf(av * 0.0045, -0.05, 0.035), 1 - exp(-dt * 6)); _rl = lerpf(_rl, clampf(wrapf(c - cap, -PI, PI) / maxf(dt, 0.004) * v * 0.006, -0.07, 0.07), 1 - exp(-dt * 5))
	braq = lerpf(braq, clampf(wrapf(c - cap, -PI, PI) / maxf(dt, 0.001) * 0.35, -0.5, 0.5), 0.2); cap = c; position = p + Vector3(elan.x, 0, elan.y) * 0.0; y = p.y; rotation = Vector3(0, c, 0); vit = Vector2(sin(c), cos(c)) * v; roule += v * dt; _tourner(); toit.x = lerpf(toit.x, clampf(-braq * v * 0.12, -0.6, 0.6), 0.15) if est_moto() else toit.x; caisse.rotation = Vector3(_pench.y - (0.0 if est_moto() else _pi), 0, _pench.x + (toit.x if est_moto() else _rl))
var _pi := 0.0; var _rl := 0.0      # la caisse d'une voiture de la circulation plonge au freinage et penche en virage
func laisser(dt: float) -> void:   # garée ou abandonnée : ne bouge que si on la pousse
	if vol: Heli.laisser(self, dt); return
	if en_l_air(): return
	if culbute(): _ch.culbute(dt); return
	if renversee: vit = Vector2.ZERO; elan = Vector2.ZERO; return
	if elan.length() > 0.3 or vit.length() > 0.2: vit += elan; elan = Vector2.ZERO; gaz = 0; frein = 0; frein_main = true; volant = 0; conduire(dt)
func gyro(s: float) -> void:
	for i in _gy.size(): _gy[i].light_energy = (5.0 if fposmod(s * 2.4 + i * 0.5, 1.0) < 0.5 else 0.0) if sirene else 0.0; _ha[i].visible = _gy[i].light_energy > 0.0
## ce que Mirko donne pour cette voiture
func prix(q := 0.32) -> float: return roundf(CAT[modele][1] * q * (0.35 + 0.65 * etat) / 10.0) * 10.0
