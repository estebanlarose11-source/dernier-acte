class_name Casse extends Braquage
## Un petit braquage (de la laverie à la bijouterie) : clients, patron, caméras, alarme, caisses, vitrines, coffres, sac à remplir, police, fuite.
## Même base que la banque (personnages, tirs, chemins) ; les règles sont ici. Le lieu vient de Carte.d (data/<lieu>.json).
const REG := {
	"laverie": {"n": "Laverie Lavomatique", "s": "Des pièces, du linge et une gérante au téléphone", "pol": 125.0, "force": 2, "vague": 48.0, "gens": [1, 3], "caisse": [160, 380], "arme": "xd", "patron": "La gérante", "pmod": "Female_Adult_04", "vigile": 0, "coffres": [{"cash": [450, 1000], "o": []}]},
	"boulangerie": {"n": "Boulangerie Au Bon Levain", "s": "La fournée du matin, la caisse du soir", "pol": 118.0, "force": 2, "vague": 48.0, "gens": [2, 4], "caisse": [280, 650], "arme": "xd", "patron": "La boulangère", "pmod": "Female_Adult_01", "vigile": 0, "coffres": [{"cash": [550, 1300], "o": []}]},
	"epicerie": {"n": "Épicerie des Halles", "s": "Une caisse, un petit coffre, dix minutes de courage", "pol": 108.0, "force": 2, "vague": 45.0, "gens": [2, 4], "caisse": [420, 980], "arme": "xd", "patron": "Le caissier", "pmod": "Male_Adult_14", "vigile": 0,
		"coffres": [{"cash": [1200, 2600], "o": []}, {"cash": [14000, 26000], "o": [["montre_or", 3], ["pieces_or", 2], ["diamants", 1]]}]},
	"tabac": {"n": "Tabac du Port", "s": "Cartouches, tickets et cigares sous clé", "pol": 105.0, "force": 2, "vague": 45.0, "gens": [2, 4], "caisse": [420, 950], "arme": "xd", "patron": "Le buraliste", "pmod": "Male_Adult_08", "vigile": 0, "coffres": [{"cash": [1300, 2900], "o": [["cigares", 2]]}]},
	"friperie": {"n": "Friperie Deuxième Main", "s": "Un trésor entre deux vieux manteaux", "pol": 112.0, "force": 2, "vague": 45.0, "gens": [2, 4], "caisse": [350, 820], "arme": "xd", "patron": "La vendeuse", "pmod": "Female_Adult_13", "vigile": 0, "coffres": [{"cash": [1400, 3100], "o": [["montre", 1]]}]},
	"station": {"n": "Station Essence de l’Est", "s": "Ouverte toute la nuit, loin de tout", "pol": 138.0, "force": 2, "vague": 42.0, "gens": [1, 4], "caisse": [700, 1600], "arme": "m4a1", "patron": "Le pompiste", "pmod": "Construction_Male_04", "vigile": 0, "coffres": [{"cash": [2300, 4800], "o": []}]},
	"pharmacie": {"n": "Pharmacie Royale", "s": "Des flacons qui valent leur poids en or", "pol": 102.0, "force": 2, "vague": 42.0, "gens": [2, 5], "caisse": [800, 1700], "arme": "m4a1", "patron": "La pharmacienne", "pmod": "Medical_Female_02", "vigile": 0, "coffres": [{"cash": [2500, 5400], "o": []}]},
	"bar": {"n": "Bar Le Zinc", "s": "La recette du samedi soir", "pol": 105.0, "force": 3, "vague": 42.0, "gens": [4, 6], "caisse": [1200, 2600], "arme": "m4a1", "patron": "Le barman", "pmod": "Business_Male_07", "vigile": 0, "coffres": [{"cash": [3900, 7800], "o": [["montre", 2]]}]},
	"caviste": {"n": "Caviste La Cave du Palais", "s": "Trouve les grands crus, oublie le reste", "pol": 98.0, "force": 3, "vague": 40.0, "gens": [2, 4], "caisse": [1500, 3200], "arme": "m4a1", "patron": "Le caviste", "pmod": "Male_Adult_02", "vigile": 0, "coffres": [{"cash": [4800, 9500], "o": [["grand_cru", 3]]}]},
	"telephonie": {"n": "Boutique Phonéo", "s": "Tout est petit, tout est cher", "pol": 92.0, "force": 3, "vague": 40.0, "gens": [3, 6], "caisse": [1800, 3900], "arme": "m4a1", "patron": "Le vendeur", "pmod": "Business_Male_06", "vigile": 1, "coffres": [{"cash": [7500, 15000], "o": [["mobile", 6]]}]},
	"preteur": {"n": "Prêteur Crédit du Pont", "s": "Les trésors de toute une ville, au rabais", "pol": 96.0, "force": 3, "vague": 40.0, "gens": [1, 3], "caisse": [2500, 5500], "arme": "m4a1", "patron": "Le prêteur", "pmod": "Business_Male_02", "vigile": 0, "tireur": 1,
		"coffres": [{"cash": [13000, 25000], "o": [["montre_or", 3], ["bague_saphir", 4], ["pieces_or", 2]]}, {"cash": [36000, 62000], "o": [["lingot", 1], ["diamants", 4]]}]},
	"change": {"n": "Bureau Change Royal", "s": "Vingt pays derrière une vitre", "pol": 88.0, "force": 3, "vague": 38.0, "gens": [2, 4], "caisse": [4500, 9000], "arme": "m4a1", "patron": "Le guichetier", "pmod": "Business_Male_03", "vigile": 1,
		"coffres": [{"cash": [48000, 88000], "o": [["devises", 10], ["pieces_or", 4]]}, {"cash": [75000, 130000], "o": [["lingot", 2], ["pieces_or", 6]]}]},
	"agence": {"n": "Crédit Valmère, agence des Halles", "s": "Une petite banque, mais une banque", "pol": 84.0, "force": 3, "vague": 36.0, "gens": [4, 7], "caisse": [6000, 12000], "arme": "m4a1", "patron": "La directrice", "pmod": "Business_Female_02", "vigile": 1,
		"coffres": [{"cash": [70000, 120000], "o": [["devises", 8], ["pieces_or", 4]]}, {"cash": [90000, 150000], "o": [["lingot", 3], ["diamants", 3]]}, {"cash": [30000, 52000], "o": [["devises", 6]]}]},
	"faubourg": {"n": "Caisse du Faubourg", "s": "Guichet de bois, poêle à charbon, coffre d’avant-guerre", "pol": 104.0, "force": 3, "vague": 42.0, "gens": [4, 6], "caisse": [3200, 6400], "arme": "m4a1", "patron": "Le receveur", "pmod": "Business_Male_07", "vigile": 0,
		"coffres": [{"cash": [26000, 44000], "o": [["pieces_or", 2], ["devises", 4]]}, {"cash": [34000, 58000], "o": [["lingot", 1], ["pieces_or", 4]]}]},
	"boreale": {"n": "Banque Boréale", "s": "Tout est vitré, tout est filmé, tout est électronique", "pol": 78.0, "force": 4, "vague": 34.0, "gens": [5, 8], "caisse": [8000, 15000], "arme": "m4a1", "patron": "La conseillère", "pmod": "Business_Female_03", "vigile": 1,
		"coffres": [{"cash": [95000, 160000], "o": [["devises", 12], ["pieces_or", 4]]}, {"cash": [110000, 180000], "o": [["lingot", 4], ["diamants", 3]]}, {"cash": [50000, 85000], "o": [["devises", 10]]}]},
	"delorme": {"n": "Maison Delorme, banque privée", "s": "Un salon, une cheminée, et la fortune des autres", "pol": 82.0, "force": 4, "vague": 36.0, "gens": [2, 4], "caisse": [9000, 18000], "arme": "m4a1", "patron": "Le banquier", "pmod": "Business_Male_05", "vigile": 1,
		"coffres": [{"cash": [120000, 210000], "o": [["lingot", 5], ["pieces_or", 6]]}, {"cash": [140000, 240000], "o": [["diamants", 8], ["collier_rubis", 3], ["lingot", 3]]}, {"cash": [70000, 120000], "o": [["montre_or", 6], ["bague_emeraude", 5]]}]},
	"bijouterie": {"n": "Aurèle & Fils, joailliers", "s": "Huit vitrines, une chambre forte, un vigile", "pol": 100.0, "force": 3, "vague": 40.0, "gens": [3, 5], "caisse": [1800, 4200], "arme": "m4a1", "patron": "Le joaillier", "pmod": "Business_Male_05", "vigile": 1,
		"coffres": [{"cash": [9000, 18000], "o": [["diamants", 4], ["bague_emeraude", 4]]}, {"cash": [24000, 42000], "o": [["diamants", 8], ["collier_rubis", 4]]}, {"cash": [15000, 30000], "o": [["lingot", 5], ["montre_or", 6]]}, {"cash": [60000, 95000], "o": [["diamants", 12], ["collier_rubis", 6], ["lingot", 2]]}]},
	"galerie": {"n": "Galerie Montclar", "s": "Des siècles d’art, et une seule porte de derrière", "pol": 92.0, "force": 4, "vague": 36.0, "gens": [4, 7], "caisse": [3000, 7000], "arme": "m4a1", "patron": "La conservatrice", "pmod": "Business_Female_02", "vigile": 1,
		"coffres": [{"cash": [16000, 32000], "o": [["pieces_or", 4], ["bague_emeraude", 3]]}, {"cash": [40000, 80000], "o": [["lingot", 2], ["katana", 2], ["diamants", 3]]}, {"cash": [60000, 110000], "o": [["lingot", 3], ["collier_rubis", 4], ["diamants", 4]]}, {"cash": [50000, 90000], "o": [["bronze", 2], ["diamants", 6]]}]},
	"yacht": {"n": "Le yacht Belle de Mai", "s": "Du teck, du champagne, et un coffre derrière le lit", "pol": 100.0, "force": 4, "vague": 38.0, "gens": [3, 5], "caisse": [8000, 16000], "arme": "m4a1", "patron": "Le capitaine", "pmod": "Business_Male_03", "vigile": 1, "tireur": 1,
		"coffres": [{"cash": [150000, 260000], "o": [["lingot", 4], ["diamants", 6]]}, {"cash": [90000, 160000], "o": [["montre_or", 6], ["collier_rubis", 4]]}, {"cash": [110000, 190000], "o": [["diamants", 8], ["devises", 10]]}]},
	"train": {"n": "Le postal de nuit", "s": "Trois wagons, une escorte armée, des lingots jusqu’au plafond", "pol": 84.0, "force": 4, "vague": 34.0, "gens": [2, 4], "caisse": [5000, 11000], "arme": "m4a1", "patron": "Le chef de convoi", "pmod": "Business_Male_07", "vigile": 1, "tireur": 1,
		"coffres": [{"cash": [170000, 290000], "o": [["devises", 14], ["lingot", 4]]}, {"cash": [220000, 380000], "o": [["lingot", 7], ["pieces_or", 8]]}, {"cash": [120000, 210000], "o": [["diamants", 10], ["devises", 8]]}]},
	"casinof": {"n": "Casino du Lac, étage des coffres", "s": "Tout ce que les tables ont avalé, compté, rangé, gardé", "pol": 92.0, "force": 3, "vague": 27.0, "gens": [3, 5], "caisse": [3000, 7000], "arme": "m4a1", "patron": "La secrétaire de direction", "pmod": "Business_Female_02", "vigile": 1, "coffres": []},
	"raffinerie": {"n": "Raffinerie Aurifère", "s": "Des établis, des fours, et de l’or jusqu’au plafond", "pol": 104.0, "force": 3, "vague": 28.0, "gens": [2, 4], "caisse": [2000, 6000], "arme": "m4a1", "patron": "L’hôtesse d’accueil", "pmod": "Business_Female_01", "vigile": 1, "coffres": []},
	"r_loups": {"n": "L’entrepôt des Loups", "s": "Des ballots, des palettes, et des types qui n’aiment pas les visites", "pol": 64.0, "force": 3, "vague": 30.0, "gens": [0, 1], "caisse": [1500, 4000], "arme": "xd", "patron": "Le chef d’équipe", "pmod": "Male_Adult_10", "vigile": 1, "coffres": []},
	"r_freres": {"n": "La marbrerie de la Fratrie", "s": "Du marbre devant, de la poudre derrière", "pol": 60.0, "force": 3, "vague": 28.0, "gens": [1, 2], "caisse": [2000, 5000], "arme": "xd", "patron": "Le cousin au comptoir", "pmod": "Male_Adult_08", "vigile": 1, "coffres": []},
	"r_cercle": {"n": "Le Cercle, club privé", "s": "Ici, on ne crie pas. On règle", "pol": 56.0, "force": 4, "vague": 27.0, "gens": [2, 4], "caisse": [4000, 9000], "arme": "scorpion", "patron": "La maîtresse de maison", "pmod": "Business_Female_02", "vigile": 1, "coffres": []},
	"souveraine": {"n": "Banque Souveraine", "s": "Trois étages, trois salles des coffres, et une somme que personne ne connaît d’avance", "pol": 96.0, "force": 3, "vague": 26.0, "gens": [7, 11], "caisse": [4000, 9000], "arme": "m4a1", "patron": "La chef de caisse", "pmod": "Business_Female_01", "vigile": 0, "coffres": []}}
const T1C := {"jumele": "Coffre à deux clés", "mecanique": "Coffre", "electronique": "Coffre électronique", "annexe": "Coffre annexe"}
const DIM := {1: [0.56, 0.60, 0.50], 2: [0.82, 1.35, 0.62], 3: [1.25, 1.98, 0.78]}
const LIASSES := {"liasse": 0.5, "brique": 5.0}   # l’argent : ce que pèse un paquet, un bloc filmé
static func poids(k: String) -> float: return LIASSES[k] if LIASSES.has(k) else float(Campagne.OBJ[k].p)
## le bon moteur pour ce lieu
static func pour(l: String, x: Dictionary, espace, garde := {}, miroir := false) -> Casse: return Grand.new(x, espace, garde, miroir) if Grand.G.has(l) else Casse.new(x, espace, garde, miroir)
const TAB := {1: [0.055, 0.30], 2: [0.06, 0.42, 0.72, 1.02], 3: [0.08, 0.42, 0.80, 1.18, 1.56]}
var L: Dictionary
var P: Dictionary
var N: Dictionary   # niveaux de la planque
var opt: Dictionary
var vite := 1.0     # vitesse des gestes
var _scan := 0.0
var tens := 0.0       # tension avec la police, au dixième près (S.tens : arrondie, envoyée aux amis)
var _attente := []     # ce que Pixel dira juste après la capitaine

func lieu_n() -> String: return L.n
func niv(k: String) -> float: return float(Campagne.AM[k].lv[int(N.get(k, 0))][1])
func tal(k: String) -> int: return int(pl.get("tal", opt.get("tal", {})).get(k, 0))
func nj() -> int: return int(opt.get("nj", 1))   # combien on était en partant
func rapide() -> float: return (1.4 if opt.man == "eclair" else 1.0) * (1.0 + 0.09 * tal("doigts"))
func serrure() -> float: return Progression.duree_serrure(pl)   # spécialité braquage
func lotk() -> String: return Carte.d.get("deco", {}).get("lot", "produit")
func qui(o: Dictionary) -> String: return "le vigile" if o.key == "vigile" else (L.patron.to_lower() if o.key == "patron" else "avec un serre-câble")
func inter(a: Array) -> int: return int(a[0]) + alea.randi() % (int(a[1]) - int(a[0]) + 1)

var post := {}      # à plusieurs : le temps passé à son poste et ce que chacun a ramassé (postes.gd)
func _reprise(o: Dictionary) -> void: opt = o; L = REG[o.lieu]; P = Carte.d.points; N = o.niv
func _nouveau(o: Dictionary) -> void:
	super._nouveau(o); _reprise(o); S.lieu = o.lieu; S.portes = {}; for k in Carte.d.gates: S.portes[k] = true
	S.crew = []; S.ot = []; S.drills = []; S.pieces = 0; vite = rapide(); S.brou = 0.0; S.charges = []; S.secours = int(niv("trousse"))
	var dep: Array = P[{"client": "entree", "derriere": "arriere", "force": "entree"}[o.arr]]; S.pl.x = float(dep[0]); S.pl.y = 0.0; S.pl.z = float(dep[2]) + (0.0 if o.arr == "derriere" else 2.4); S.pl.yaw = float(dep[3]); S.pl.arm = niv("gilet")
	S.merge({"but": [], "ver": 0, "vit": [], "surs": [], "lots": [], "cams": [], "caisse": 0, "code": -1, "chP": 0, "chC": 0.0, "chO": {}, "camT": 0.0, "camN": 0, "camR": 0.0, "vuT": 0.0, "hacks": [], "sonore": false, "video": false, "blesses_civ": 0, "demande": false, "cri": false, "patrouille": 0, "nV": 0, "porteT": 0.0, "sorT": 0.0, "bruitT": -99.0, "verre": false, "cles": {},
		"retenu": 0.0, "talk": false, "tens": 0, "parole": 0, "route": 0, "imp": [], "routeT": 0.0, "gage": 0.0, "gageN": 0, "lib": 0, "malT": 1e9, "nAp": 0, "negT": 0.0, "sonne": 1e9, "sonneOn": 0.0}, true); tens = 0.0; _attente = []
	for b in Carte.d.butin: S.but.append({"k": b.k, "x": float(b.x), "y": float(b.y), "z": float(b.z), "r": float(b.r), "i": int(b.get("i", 0)), "vit": int(b.get("vit", -1)), "v": 0.0, "s": -1, "p": false})
	for i in Carte.d.vitrines.size(): S.vit.append(0)
	for i in Carte.d.lots.size(): S.lots.append(0)
	for i in Carte.d.cams.size(): S.cams.append(1)
	var riche: float = 1.0 + 0.12 * mini(4, int(o.vigi)) + 0.05 * mini(6, int(o.fait)) + 0.45 * (nj() - 1)
	for i in Carte.d.surs.size():
		var q: Dictionary = Carte.d.surs[i]; var c: Dictionary = L.coffres[i] if i < L.coffres.size() else _en_plus(i - L.coffres.size())
		S.surs.append({"k": int(q.k), "t": q.type, "x": float(q.x), "y": float(q.y), "z": float(q.z), "r": float(q.r), "p": 0.0, "s": 0, "o": c.o, "cash": roundf(inter(c.cash) * (riche if i < L.coffres.size() else 1.0) / 10.0) * 10.0})
	S.cais = roundf(inter(L.caisse) * riche / 5.0) * 5.0
	# les gens : clients, patron, vigile
	var pl_: Array = Carte.d.pnj.duplicate(); var n := mini(pl_.size(), inter(L.gens) + nj() - 1)
	for i in n: var q = pl_.pop_at(alea.randi() % pl_.size()); var hz := alea.randi(); _gens("c", [0, 1, 4, 5, 8, 12][hz % 6] if o.lieu in ["galerie", "yacht", "train", "souveraine", "casinof", "raffinerie"] else hz % 13, float(q[0]), float(q[1]), "", float(q[2]) if q.size() > 2 else 0.0)
	_gens("v" if L.get("tireur", 0) else "c", 0, float(P.caissier[0]), float(P.caissier[2]), "patron"); S.ot[-1].yaw = float(P.caissier[3]); S.ot[-1].mod2 = L.pmod
	if int(L.vigile) or int(o.vigi) >= 3 or nj() >= 3 and Campagne.LIEUX[o.lieu].et >= 2: var g: Array = P.get("garde", [1.6, 0, -1.2, PI]); _gens("v", 13, float(g[0]), float(g[2]), "vigile"); S.ot[-1].yaw = float(g[3])
	# l'équipe attend derrière ; le conducteur reste dans la voiture
	var k := 0
	for m in ["perceur", "tireur"]:
		var id: String = o.equipe.get(m, ""); if id == "": continue
		var g: Dictionary = Campagne.GENS[id]; var a: Array = P.arriere
		S.crew.append({"id": id, "n": g.n, "mod": "f" if "Female" in g.mod else "h", "arme": g.arme, "job": m, "q": Campagne.qualite(id), "x": float(a[0]) + 0.9 - k * 1.8, "y": 0.0, "z": float(a[2]) - 0.3, "yaw": 0.0, "hp": 100.0, "moral": 70.0, "fat": 0.0, "st": "ok", "nd": 0, "an": "idle", "w": 0.0, "cart": null, "tir": 0.0, "mv": 0.0, "port": 0, "hit": 0.0, "sw": 0.0, "but": null, "pt": 0, "wt": 0.0, "bleed": 0.0, "eng": 0, "bb": "", "cof": -1}); k += 1
	if o.arr == "force": S.arrive = 0.4
	Imprevus.disposer(self); Imprevus.tirer(self)

## les coffres qui n’apparaissent qu’à plusieurs (data/coop.json) : le premier s’ouvre avec deux clés tournées en même temps, le second se perce
const PLUS := [{1: [0.8, 1.2, [["montre", 1]]], 2: [0.8, 1.2, [["montre", 1], ["bague", 2]]], 3: [0.8, 1.2, [["montre_or", 1], ["diamants", 1]]], 4: [0.8, 1.2, [["lingot", 1], ["diamants", 4]]]},
	{1: [0.6, 0.9, [["bague", 1]]], 2: [0.6, 0.9, [["montre", 1]]], 3: [0.6, 0.9, [["pieces_or", 1]]], 4: [0.6, 0.9, [["diamants", 3], ["bague_saphir", 2]]]}]
func _en_plus(n: int) -> Dictionary: var l: Dictionary = Campagne.LIEUX[opt.lieu]; var q: Array = PLUS[mini(n, 1)][mini(int(l.et), 4)]; return {"cash": [l.seuils * q[0], l.seuils * q[1]], "o": q[2]}
func _gens(t: String, m: int, x: float, z: float, key: String, y := 0.0) -> void:
	S.ot.append({"id": S.ot.size(), "t": t, "mod": m, "mod2": "", "key": key, "x": x, "y": y, "z": z, "hx": x, "hz": z, "hy": 0.0, "yaw": R(0, 6), "st": "libre", "w": R(2, 9), "hp": 100.0 if t == "v" else 60.0, "an": "idle", "cd": 0.0, "att": false, "go": null, "mv": 0.0, "but": null, "tr": 0.0})

func eff(c) -> float: return float(c.q)
func masquable() -> bool: return S.act == 1 and not S.masque
func avance(d) -> float: return S.surs[d.c].p if d.c >= 0 else 0.0
func appeler() -> bool:   # T : Pixel met les caméras en boucle, ou la capitaine au téléphone quand le lieu est encerclé
	if S.fin != null: return false
	if S.talk: return Pourparlers.telephone(self)
	if S.camT > 0: info("Les caméras sont déjà en boucle", ""); return false
	if S.camR > 0: info("Pixel prépare une autre boucle : encore %d s" % ceili(S.camR), "warn"); return false
	S.camT = niv("cameras") * (1.35 if opt.man == "discret" else 1.0); S.camR = S.camT + 45.0; S.camN += 1; dit("Pixel", ["Les caméras tournent en boucle. Ils regardent un magasin vide.", "Nouvelle boucle. Fais vite, ça ne tiendra pas la nuit."][mini(1, S.camN - 1)]); E("fait", "cam"); return true

# ───── le masque, l'alerte
func masquer(force: bool) -> void:
	if S.masque: return
	S.masque = true; S.tc = S.t; S.act = 2; S.tA = S.t; pl.arme = true; E("masque", force)
	for o in S.ot:
		if o.st in ["libre"]: o.st = "panique"; o.go = null; o.w = R(5, 10) if o.key != "patron" else (9.0 if opt.arr == "client" else 7.0)
		if o.key == "vigile": o.w = 4.5
	if S.crew.size(): S.porteT = 3.5
	if int(N.decodeur) >= 1 and S.caisse == 0: S.hacks.append({"k": "caisse", "t": 9.0, "d": 9.0})
	if opt.man == "discret" and S.camT <= 0: appeler()
	elif not force: dit("Le Metteur en scène", "Bonsoir ! Personne ne bouge, et dans cinq minutes ce n’est plus qu’une anecdote.", 5)
	if force and opt.arr != "force": info("Tu t’es fait repérer", "bad")
func alerte(sonore: bool, why: String) -> void:
	if S.brou > 0 and S.tSiege > 1e8: info("Brouillé : l’appel n’est pas parti", "ok"); return
	if sonore and not S.sonore: S.sonore = true; S.alarme = true; E("alarme")
	if S.tSiege < 1e8:
		if sonore and S.tSiege - S.t > 60 and not S.fait.has("son2"): S.fait.son2 = 1; S.tSiege = maxf(S.t + 40, S.tSiege - 20)
		return
	var d: float = L.pol * (1.0 - 0.09 * mini(4, int(opt.vigi))) * (0.68 if opt.man == "eclair" else 1.0) * (0.88 if opt.arr == "force" else 1.0) * D.press ** -0.4; var r: float = niv("antenne") * (1.5 if opt.man == "discret" else 1.0); var gu: String = opt.equipe.get("guetteur", ""); if gu: d += 20.0 * Campagne.qualite(gu)
	r *= 1.0 - 0.35 * float(opt.get("chaud", 0.0))   # un quartier où la police tourne déjà
	r += Progression.alarme(joueurs()) + (10.0 if opt.get("hack", false) else 0.0) + (12.0 if opt.get("badge", false) else 0.0) + (12.0 if opt.get("rep", false) else 0.0) + float({"complice": 22.0, "tenue": 8.0}.get(opt.get("acc", ""), 0.0))   # spécialité braquage, et la hackeuse, badge trouvé en cambriolant
	S.tSiege = S.t + d + r; S.retenu = S.t + r; info(why, "bad"); dit("Pixel", "L’alerte est partie. Je la retiens autant que je peux.", 4)
func feutre() -> void:   # arme silencieuse : les gens dans la pièce ont peur, la rue n’entend rien
	S.stat.tirs += 1; if not S.masque: masquer(true)
	for o in S.ot: if o.st == "panique" and ecart(o, pl) < 9: o.w += 1.5
func bruit() -> void:
	S.stat.tirs += 1; S.bruitT = S.t; Pourparlers.bouge(self, Pourparlers.TIR)
	if not S.masque: masquer(true)
	for o in S.ot: if o.st in ["panique"] and ecart(o, pl) < 9: o.w += 1.5
	if S.t - S.fait.get("coup", -99.0) > 12: S.fait.coup = S.t; alerte(false, "Les voisins ont entendu un coup de feu")
func siege() -> void:
	if S.siege: return
	S.siege = true; S.fait.sg = S.t; S.vT = S.t + 1.0; E("siege"); if not Pourparlers.ouvrir(self): dit("Pixel", "Ils sont là. Prends ce que tu as et sors.", 4)
func _effet(f: String) -> void:
	if f.begins_with("p_"): Pourparlers.effet(self, f)
	else: super._effet(f)
func _q_dit(q: String, x: String, d: float) -> void: _attente.append([S.t + 4.2, q, x, d])

func crier() -> int:
	var n := 0; S.cri = true
	if not S.masque or pl.down > 0: return 0
	for o in S.ot:
		if o.st in ["panique", "fuite", "bouton", "arme"] and ecart(o, pl) < 13 * (1.0 + 0.12 * tal("voix")) and voit(oeil(pl), oeil(o)):
			if o.st == "arme" and not _tenu(o): continue
			n += 1; o.st = "sol"; o.w = R(45, 80) * (1.5 if opt.man == "menace" else 1.0) * (1.0 + 0.22 * tal("voix")) * float(Donnees.ARMES[pl.get("k", "xd")].get("peur", 1.0))
	return n
## quelqu'un le tient-il en joue, ou au moins à l'œil ?
func _tenu(o: Dictionary) -> bool:
	for p in S.pls: if p.down <= 0 and p.arme and ecart(o, p) < 10 and absf(angle_difference(p.yaw, atan2(o.x - p.x, o.z - p.z))) < 0.75 and voit(oeil(p), oeil(o)): return true
	for c in S.crew: if c.st == "ok" and S.masque and ecart(c, o) < (11.0 if c.job == "tireur" else 5.0) and voit(oeil(c), oeil(o)): return true
	return false
func tuer_otage(o, moi: bool) -> void:   # on ne tue personne : il est blessé, et ça coûte cher
	if o.st == "mort": return
	o.st = "mort"; o.an = "lie"; S.blesses_civ += 1; info("%s est %s. La police ne l’oubliera pas." % ["Le vigile" if o.key == "vigile" else "Quelqu’un", "mort" if int(o.get("mu", 0)) & 1 else "blessé"], "bad"); alerte(true, "Un blessé : quelqu’un a déclenché l’alarme")
	for q in S.ot: if q.st == "sol" and not q.att and h() < 0.4: q.st = "panique"; q.w = 2.0
	S.parole -= 2; Pourparlers.bouge(self, Pourparlers.BLESSE)
func blesser(t: Dictionary, d: float, par) -> void:
	if not est_joueur(t): super.blesser(t, d, par); return
	if t.down > 0 or Triche.protege(t): return
	super.blesser(t, d * (1.0 - 0.07 * int(t.tal.get("sang", 0))), par)
	if t.down > 0:
		var seul := ok().is_empty() and debout().is_empty(); t.down = 6.0 if seul else (22.0 if S.pls.size() < 2 else 30.0)
		if seul and S.secours > 0: S.secours -= 1; t.relevT = 4.0; info("Trousse de secours : tu te relèves" if S.pls.size() < 2 else "Trousse de secours : %s se relève" % t.n, "warn")
func voit(a: Vector3, b: Vector3) -> bool: return super.voit(a, b) and not enfume(a, b)

# ───── ce qu'on a emporté : brouilleur, charge explosive (le fumigène est dans braquage.gd)
func brouiller() -> bool:
	if S.fin != null or pl.conso.brouilleur <= 0 or S.brou > 0: return false
	pl.conso.brouilleur -= 1; S.brou = 40.0; E("fait", "cam"); info("Brouilleur en marche : 40 s sans alerte ni caméra", "ok"); return true
func _charges(dt: float) -> void:
	for q in S.charges:
		q.t -= dt
		if q.t <= 0: var z: Dictionary = S.surs[q.c]; z.cash = roundf(z.cash * 0.9 / 10.0) * 10.0; E("boom", z); _ouvre(q.c); S.brou = 0.0; alerte(true, "L’explosion a réveillé tout le quartier"); for o in S.ot: if o.st == "sol" and not o.att: o.w += 20.0
	S.charges = S.charges.filter(func(q): return q.t > 0)

func _tous_pris(why: String) -> void: finir("arrete", why if S.pls.size() < 2 else "Toute l’équipe a été arrêtée.")
func _gilet() -> float: return niv("gilet")
func _regen(dt: float) -> void: pl.arm = minf(niv("gilet"), pl.arm + 9 * dt); pl.hp = minf(maxf(pl.hp, 55), pl.hp + 3 * dt)
func partir_ami(p: Dictionary) -> void:
	S.chC += p.sacC; for k in p.sacO: S.chO[k] = int(S.chO.get(k, 0)) + p.sacO[k]
	super.partir_ami(p)
func pas(dt: float) -> void:
	if S.fin != null: S.tFin += dt; return
	if S.dlg != null:
		S.dlg.left -= dt
		if S.dlg.left <= 0: choisir(S.dlg.def); return
		if S.pls.size() < 2: dt *= 0.1   # seul, le temps s’étire pendant qu’on répond
	S.t += dt; vite = rapide()
	if S.has("arrive") and S.arrive > 0: S.arrive -= dt; if S.arrive <= 0: masquer(true)
	if _joueurs(dt): return
	S.brou = maxf(0, S.brou - dt); _charges(dt); fumer(dt); S.camT = maxf(0, S.camT - dt); S.camR = maxf(0, S.camR - dt)
	if not S.masque: _discret(dt)
	else: _cameras(dt)
	if S.porteT > 0: S.porteT -= dt; if S.porteT <= 0 and S.portes.get("arriere", false): ouvrir_porte("arriere"); E("porte_l", "arriere"); info("Ton équipe est entrée par la ruelle", "ok")
	if S.courant >= 1: for q in S.hacks: q.t -= dt; if q.t <= 0: _pirate(q.k)
	S.hacks = S.hacks.filter(func(q): return q.t > 0)
	Imprevus.pas(self, dt); Postes.pas(self, dt); _perce(dt)
	if S.t > S.tSiege and not S.siege: siege()
	if S.talk: Pourparlers.pas(self, dt)
	if _attente.size() and S.t > _attente[0][0]: var a: Array = _attente.pop_front(); dit(a[1], a[2], a[3])
	if S.siege and S.t > S.vT: _vague()
	for c in S.crew: pl = proche(c); _membre(c, dt)
	for o in S.ot: pl = proche(o); _personne(o, dt)
	for q in S.pol: pl = proche(q); _flic(q, dt)
	pl = S.pl
	if S.pol.size(): S.pol = S.pol.filter(func(q): return not (q.st == "hors" and q.w <= 0))

func _vue() -> float:
	var z: String = Carte.zone(Vector3(pl.x, pl.y, pl.z)).l; var permis: bool = z in ["magasin", "bijou", "rue", "ruelle"] and not pl.arme; var vu := 0.0
	for o in S.ot:
		if o.st != "libre" or ecart(o, pl) > 9: continue
		if absf(angle_difference(o.yaw, atan2(pl.x - o.x, pl.z - o.z))) < 1.1 and voit(oeil(o), oeil(pl)): vu += (1.0 if o.t == "v" else 0.6) * (1.3 - ecart(o, pl) / 9) * (0.55 if pl.crouch else 1.0)
	if _filme(pl) >= 0 and S.camT <= 0 and S.brou <= 0: vu += 0.35
	return 0.0 if permis else vu
func _discret(dt: float) -> void:
	var vu := 0.0; var qui_ := S.pl as Dictionary
	for p in S.pls: pl = p; var v := _vue(); if v > vu: vu = v; qui_ = p
	pl = qui_; S.vu = vu
	if vu > 0: S.susp = minf(100, S.susp + vu * dt * (70 if pl.arme else 20) * D.aim * (1.0 - 0.16 * tal("ombre")))
	else: S.susp = maxf(0, S.susp - dt * 6)
	pl = S.pl; if S.susp >= 100: masquer(true); alerte(false, "Le bouton d’alarme : la police est prévenue")
func _filme(p: Dictionary) -> int:   # quelle caméra voit ce joueur ?
	for i in S.cams.size():
		if not S.cams[i]: continue
		var c = Carte.d.cams[i]; var v := Vector2(p.x - c.x, p.z - c.z)
		if v.length() < 12 and absf(angle_difference(float(c.r), atan2(v.x, v.y))) < 0.85 and voit(Vector3(c.x + sin(c.r) * 0.25, c.y - 0.1, c.z + cos(c.r) * 0.25), oeil(p)): return i
	return -1
func _cameras(dt: float) -> void:
	_scan -= dt; if _scan > 0: return
	_scan = 0.25; S.film = -1; for p in S.pls: S.film = maxi(S.film, _filme(p))
	if S.film < 0 or S.camT > 0 or S.brou > 0 or S.tSiege < 1e8: S.vuT = maxf(0, S.vuT - 0.1); return
	S.vuT += 0.25
	if S.vuT > 3.5 + 0.8 * tal("ombre") + (2.0 if opt.get("hack", false) else 0.0): S.vuT = 0.0; alerte(false, "La télésurveillance t’a vu masqué")

# ───── les gens
func _personne(o: Dictionary, dt: float) -> void:
	o.mv = 0.0
	match o.st:
		"libre":
			if o.key == "patron": o.an = "idle"; return
			if o.go == null:
				o.an = "idle" if o.t == "v" or o.id % 3 else "phone"; o.w -= dt
				if o.w <= 0:
					o.w = R(6, 16); var q: Array = Carte.d.pnj[alea.randi() % Carte.d.pnj.size()]
					if o.t == "v": o.yaw = float(o.yaw) + R(-0.8, 0.8)
					elif not S.ot.any(func(k): return k.id != o.id and Vector2(k.x - q[0], k.z - q[1]).length() < 1.2): o.go = q
			elif aller(o, float(o.go[0]), float(o.go[2]) if o.go.size() > 2 else 0.0, float(o.go[1]), 1.1, dt): o.go = null; o.yaw = R(0, 6)
		"panique":
			o.an = "panic"
			if o.key == "vigile":
				if _tenu(o) and ecart(o, pl) < 8: o.tr += dt; if o.tr > 2.2: o.st = "sol"; o.w = 60.0; info("Le vigile lève les mains : attache-le", "ok"); return
				o.w -= dt; if o.w <= 0: o.st = "arme"; o.cd = 0.9; info("Le vigile a sorti son arme !", "bad")
				return
			if _tenu(o): return
			o.w -= dt
			if o.w <= 0:
				if o.key == "patron" and L.get("tireur", 0): o.st = "arme"; o.cd = 0.9; info(L.patron + " a sorti une arme !", "bad")
				else: o.st = "bouton" if o.key == "patron" else "fuite"
		"bouton":
			if _tenu(o): o.st = "panique"; o.w = R(4, 7); return
			if S.tSiege < 1e8: o.st = "panique"; o.w = 30.0; return
			if aller(o, float(P.bouton[0]), 0, float(P.bouton[2]), 2.8, dt):
				o.an = "work"; o.tr += dt
				if o.tr > 1.2: o.tr = 0.0; o.st = "panique"; o.w = 40.0; alerte(false, "Le bouton d’alarme : la police est prévenue")
		"fuite":
			o.an = "run"; var s: Array = P.dehors if S.portes.get("arriere", true) or o.z > -6 else P.arriere
			if _tenu(o) and ecart(o, pl) < 6: o.st = "panique"; o.w = 5.0; return
			if aller(o, float(s[0]) + (o.id % 3 - 1) * 1.4, 0, float(s[2]) + (4.0 if s[2] > 0 else -1.0), 3.6, dt, 1.4): o.st = "parti"; Pourparlers.bouge(self, Pourparlers.FUITE); alerte(false, "Un client est sorti : il appelle la police")
		"suit": Pourparlers.suivre(self, o, dt)
		"sort":   # relâché : il sort par la grande porte, les mains en l’air
			o.tr += dt; if aller(o, float(P.dehors[0]) + (o.id % 3 - 1) * 1.2, 0, float(P.dehors[2]) + 4.0, 2.2, dt, 1.4) or o.tr > 25: o.st = "parti"
		"sol":
			o.an = "kneel"
			if o.att: return
			if _tenu(o): return
			o.w -= dt; if o.w <= 0: o.st = "panique"; o.w = R(3, 7)
		"ordre":
			var c: Dictionary = Carte.d.caisses[0]; var av := Vector2(P.caissier[0], P.caissier[2])
			if aller(o, av.x, 0, av.y, 2.2, dt):
				o.yaw = atan2(c.x - o.x, c.z - o.z); o.an = "table"; o.tr += dt
				if o.tr > 1.6: o.tr = 0.0; o.st = "sol"; o.w = 60.0; S.caisse = 1; E("caisse", c); info("La caisse est ouverte", "ok")
		"arme":
			if o.hp < 40: o.st = "sol"; o.w = 90.0; return
			face(o, pl); o.an = "aim"; o.cd -= dt
			if o.cd <= 0 and pl.down <= 0:
				if voit(oeil(o), oeil(pl)):
					o.cd = R(0.5, 1.1); E("tir", {"a": o, "b": pl, "q": "xd"}); alerte(true, "Des coups de feu : l’alarme s’est déclenchée")
					if h() < clampf(0.45 - ecart(o, pl) * 0.02, 0.1, 0.4) * D.aim * (0.65 if pl.mv > 3 else 1.0): blesser(pl, 9 * D.dmg, o)
				else: o.cd = 0.4; vers(o, pl, 2.2, dt, 5)

# ───── l'équipe
func _membre(c: Dictionary, dt: float) -> void:
	c.mv = 0.0; c.hit = maxf(0, c.hit - dt)
	if c.st == "down":
		c.an = "lie"; c.bleed -= dt; if c.bleed <= 0: c.st = "capture"; info(c.n + " a été arrêté.", "bad"); E("perdu", c)
		return
	if c.st != "ok" or Imprevus.fige(c, dt): return
	c.hp = minf(100, c.hp + dt * 1.5)
	if not S.masque or S.portes.get("arriere", false): c.an = "idle"; return
	var bas = a_terre(c)
	if bas == null: for q in S.crew: if q.st == "down": bas = q; break
	if bas != null:
		if vers(c, bas, 4.8, dt, 1.3) and travail(c, 3.2, dt): c.w = 0.0; relever(bas)
		return
	if _combat(c, dt): c.an = "aim"; return
	if c.job == "perceur" and _perceur(c, dt): return
	var m := 2.6 if c.job == "perceur" else 3.4
	if ecart(c, pl) > m + 1.6 or not voit(oeil(c), oeil(pl)) and ecart(c, pl) > 2.2: vers(c, pl, 4.2 if ecart(c, pl) > 7 else 2.6, dt, m)
	else:
		c.an = "aim" if c.job == "tireur" else "idle"; var b = null; var bs := 9.0
		for o in S.ot: if not o.att and not o.st in PARTIS and ecart(o, c) < bs: bs = ecart(o, c); b = o
		if b != null: face(c, b)
func plus_de_poursuivants() -> int: return 0
func tenaces() -> float: return 1.0      # combien de temps il faut rester caché pour les semer (voir Grand)
func acces(i: int) -> bool: return not (S.portes.get("chambre", false) and S.surs[i].x > 0.3)
static func pied(y: float) -> float:   # le sol de l’étage où se trouve cette hauteur
	if not Carte.d.has("etages"): return 0.0
	var g := 0.0; for e in Carte.d.etages: if e <= y + 0.4: g = float(e)
	return g if y > -4.0 else -5.0
func devant(q: Dictionary, d := 0.55) -> Vector3: var k: float = DIM[q.k][2] / 2 + d; return Vector3(q.x + sin(q.r) * k, pied(q.y), q.z + cos(q.r) * k)
func percable(q: Dictionary) -> bool: return q.t == "mecanique" or q.t == "electronique" or q.t == "jumele" and joueurs().size() < 2   # resté seul, on perce le coffre à deux clés
func duree_coffre(q: Dictionary) -> float: return {1: 48.0, 2: 80.0, 3: 125.0}[q.k] * (1.7 if q.t == "electronique" else 1.0)
func _perceur(c: Dictionary, dt: float) -> bool:
	for d in S.drills:
		if d.by == c.id:
			var a := devant(S.surs[d.c], 1.25)
			if d.st == "fini": continue
			if aller(c, a.x + 0.5, a.y, a.z, 3.4, dt, 0.7):
				c.yaw = float(S.surs[d.c].r) + PI; c.an = "work" if d.st == "panne" else "idle"
				if d.st == "panne" and travail(c, 3.0, dt): d.st = "run"; E("repare", d)
			return true
	var b := -1; var bs := 1e9
	for i in S.surs.size():
		var q: Dictionary = S.surs[i]
		if q.s or not percable(q) or not acces(i): continue
		if ecart(q, c) < bs: bs = ecart(q, c); b = i
	if b < 0: return false
	var v := devant(S.surs[b], 1.0)
	if aller(c, v.x, v.y, v.z, 3.8, dt, 0.6):
		c.yaw = float(S.surs[b].r) + PI
		if travail(c, 3.2, dt): _pose(b, c.id)
	return true
func _pose(i: int, qui: String) -> void:
	var q: Dictionary = S.surs[i]; var v := devant(q, 0.62); q.s = 1
	S.drills.append({"id": S.drills.size(), "st": "run", "x": v.x, "y": -0.42 + q.y * 0.9 if q.k == 1 else v.y, "z": v.z, "r": q.r + PI, "c": i, "by": qui, "h": 20.0, "mode": "normal", "port": "", "chk": R(10, 22), "sv": 1.0 if qui != "" else 1.0 / serrure()}); E("pose", S.drills[-1])
func _perce(dt: float) -> void:
	for d in S.drills:
		if d.st != "run": continue
		var q: Dictionary = S.surs[d.c]; var g: float = Campagne.qualite(d.by) if d.by != "" else 0.75
		q.p += dt * niv("outils") * (1.2 if opt.get("mat", false) else 1.0) * g * vite * float(d.get("sv", 1.0)) / duree_coffre(q); d.chk -= dt
		if d.chk <= 0: d.chk = R(16, 30); if h() < 0.34 / g / (1.0 + 0.3 * N.outils): d.st = "panne"; E("panne", d); info("La perceuse s’est bloquée", "bad")
		if q.p >= 1: d.st = "fini"; _ouvre(d.c)
func _ouvre(i: int) -> void:
	var q: Dictionary = S.surs[i]; if q.s == 2: return
	q.s = 2; q.p = 1.0; E("coffre_l", i)
	for d in S.drills: if d.c == i: d.st = "fini"
	var D_: Array = DIM[q.k]; var T: Array = TAB[q.k]; var f := Vector3(sin(q.r), 0, cos(q.r)); var u := Vector3(f.z, 0, -f.x); var L2 := []
	var n := clampi(ceili(q.cash / 9000.0), 1, 8) if q.cash > 6000 else clampi(ceili(q.cash / 1300.0), 1, 4)
	for z in n: L2.append(["liasse", q.cash / n])
	for o in q.o: for z in int(o[1]): L2.append([o[0], 0.0])
	var ne := T.size(); var par := ceili(float(L2.size()) / ne)
	for z in L2.size():
		var et := z / par; var c := z % par; var prof := 0.06 if par > 6 and c % 2 else -0.08
		var p: Vector3 = Vector3(q.x, q.y + T[et] + 0.012, q.z) + u * ((c + 0.5) / par - 0.5) * (D_[0] - 0.2) + f * prof
		S.but.append({"k": L2[z][0], "x": p.x, "y": p.y, "z": p.z, "r": q.r, "i": 0, "vit": -1, "v": L2[z][1], "s": i, "p": false})
	S.ver += 1; dit("Pixel", ["Coffre ouvert. Prends tout ce qui brille.", "C’est ouvert. Prends tout, et on file."][i % 2], 4)
func _pirate(k: String) -> void:
	if k == "chambre": ouvrir_porte("chambre"); E("porte_l", "chambre"); info("La chambre forte est ouverte", "ok")
	elif k == "caisse": S.caisse = 1; E("caisse", Carte.d.caisses[0])
	else: _ouvre(int(k))
func pirater(k: String, t: float) -> void:
	if S.hacks.any(func(q): return q.k == k): return
	var v: float = {4: 2.0, 5: 3.0}.get(int(N.decodeur), 1.0); S.hacks.append({"k": k, "t": t / v / vite, "d": t / v / vite}); dit("Pixel", ["Je suis dedans. Laisse-moi quelques secondes.", "Je m’en occupe d’ici. Continue."][alea.randi() % 2], 3)

# ───── la police
func _vague() -> void:
	S.nV += 1; S.talk = false; S.vague = S.nV; S.vT = S.t + L.vague * (1.0 if S.nV < 3 else 0.75); var viv: int = S.pol.filter(func(q): return q.st != "hors").size(); var np := joueurs().size() - 1; var n := mini(6 + 2 * np - viv, int(L.force) + mini(3, S.nV - 1) + np)
	for i in n:
		var p: Array = P[["police1", "police2", "police3"][(i + S.nV) % (3 if S.nV > 1 else 2)]]; var lourd: bool = S.nV > 2 and i % 3 == 0
		S.pol.append({"id": _id(), "t": "lourd" if lourd else "std", "k": "m4a1" if S.nV > 2 else L.arme, "st": "va", "x": float(p[0]) + (i % 3 - 1) * 0.8, "y": 0.0, "z": float(p[2]) + (i % 2) * 0.8, "yaw": float(p[3]), "hp": 100.0 if lourd else 62.0, "hit": 0.0, "an": "run", "w": R(0, 1.6), "mv": 0.0, "tt": R(0, 0.3), "tg": null, "cd": R(0.8, 1.6), "adv": R(0, 5), "nb": 0, "ac": "", "vx": pl.x, "vz": pl.z, "vt": 0.0})
	E("assaut", S.nV)
func _flic(q: Dictionary, dt: float) -> void:
	q.mv = 0.0; q.hit = maxf(0, q.hit - dt)
	if q.st == "hors": q.w -= dt; return
	if q.st == "poste": q.an = "aim"; return
	if q.w > 0: q.w -= dt; q.an = "aim"; return
	q.tt -= dt
	if q.tt <= 0:
		q.tt = 0.35; q.tg = null; var bs := 26.0
		for t in cibles():
			var e := ecart(t, q); if e < bs and voit(oeil(q), oeil(t)): bs = e; q.tg = t.get("id", "pl")
	q.vt -= dt; if q.vt <= 0: q.vt = R(2.5, 5); q.vx = pl.x + R(-2, 2); q.vy = pl.y; q.vz = pl.z + R(-1.5, 1.5)
	var t = _cible(q.tg)
	if t != null:
		var d := ecart(t, q); face(q, t); q.cd -= dt; q.adv += dt
		if q.cd <= 0:
			var auto: bool = q.k == "m4a1"; q.cd = 0.13 if q.nb > 0 else (R(1.4, 2.5) if auto else R(0.55, 1.1)); q.nb = q.nb - 1 if q.nb > 0 else (2 if auto else 0); E("tir", {"a": q, "b": t, "q": q.k}); var pr: float = clampf(0.40 - d * 0.013, 0.06, 0.36) * D.aim
			if est_joueur(t): pr *= (0.6 if t.mv > 3 else 1.0) * (0.75 if t.crouch else 1.0) * (0.3 if Pourparlers.bouclier(self, t) else 1.0)
			if h() < pr: blesser(t, (8 if auto else 7) * D.dmg, q)
		if d > 6 and fmod(q.adv, 4.5) > 2.4: vers(q, t, 2.2, dt, 5)
		q.an = "aimwalk" if q.mv > 0 else "aim"; if q.mv > 0: face(q, t)
		return
	for o in S.ot: if o.st == "sol" and ecart(o, q) < 1.7 and voit(oeil(q), oeil(o)): o.st = "sort"; o.att = false; o.tr = 0.0; info("La police a libéré un otage", "bad"); break
	var pr_ = a_terre(q); if pr_ != null and ecart(q, pr_) < 1.8: capturer(pr_, "Les menottes, avant même de te relever."); return
	if S.pls.size() > 1 and pr_ != null and ecart(q, pr_) < 9: q.vx = pr_.x; q.vy = pr_.y; q.vz = pr_.z
	aller(q, q.vx, q.get("vy", 0.0), q.vz, 3.0, dt, 1.2); q.an = "aimwalk" if q.mv > 0.1 else "aim"
func toucher_policier(q, d: float, tete: bool, _moi: bool) -> void:   # à terre, blessé : jamais de mort ici
	if q.st == "hors": return
	Pourparlers.rompre(self, "Tu as tiré sur un policier : ils entrent")
	q.hp -= d * (0.55 if q.t == "lourd" and not tete else 1.0); q.hit = 0.3
	if q.hp <= 0: q.st = "hors"; q.w = 14.0; q.an = "lie"; S.blesses += 1; E("policier", q)

# ───── ce que le joueur peut faire
func sac_max() -> float: return niv("sac") * Progression.sac(pl)
func reste() -> float: return sac_max() - pl.sacP
func valeur_sac() -> float: return pl.sacC + _cote(pl.sacO)
static func _cote(o: Dictionary) -> float:
	var s := 0.0
	for k in o: s += o[k] * Campagne.cote(k)
	return s
func nplaces() -> int:
	match opt.sor:
		"voiture": return nj() + int(N.garage)
		"chauffeur": return int(Campagne.GENS[opt.equipe.conducteur].get("sacs", 2)) + int(N.garage) + nj() - 1
	return 0
func sortie() -> Array: return P[{"pied": "sortie_ruelle", "voiture": "sortie_moto", "chauffeur": "sortie_voiture"}[opt.sor]]
func actions() -> Array:
	_r = []
	if pl.down > 0 or S.fin != null: return _r
	var z: String = Carte.zone(Vector3(pl.x, pl.y, pl.z)).l
	if S.portes.get("arriere", false):
		var dedans: bool = pl.z > P.porte[2]; _a("porte:arriere", P.porte, "Ouvrir la porte de la ruelle" if dedans else "Crocheter la serrure", (0.8 if dedans else 6.5 / niv("crochets") * serrure()) / vite, 1.7)
	if S.portes.get("chambre", false):
		if int(N.decodeur) >= 1 and not S.hacks.any(func(q): return q.k == "chambre"): _a("hack:chambre", P.chambre, "Brancher le décodeur sur la chambre forte", 2.0 / vite, 1.9)
		elif int(N.decodeur) < 1: _a("porte:chambre", P.chambre, "Forcer la grille au pied-de-biche (bruyant)", 14.0 / niv("crochets") * serrure() / vite, 1.9)
	var pat = null
	for o in S.ot:
		if o.st in PARTIS: continue
		if o.key == "patron": pat = o
		if S.masque and o.st == "sol" and not o.att: _a("lier:%d" % o.id, [o.x, o.y, o.z], "Attacher " + qui(o), 1.8 / vite, 1.7)
		elif S.siege and o.st == "sol" and o.att and Pourparlers.suivi(self, pl).is_empty(): _a("emmener:%d" % o.id, [o.x, o.y, o.z], "L’emmener devant toi (la police n’osera pas tirer)", 1.0 / vite, 1.7)
		elif o.st == "suit" and o.get("suit", "") == pl.id: _a("lacher:%d" % o.id, [o.x, o.y, o.z], "Le laisser partir", 0.8, 1.7)
	if S.masque and pat != null and pat.st in ["sol", "panique"]:
		var a := [pat.x, pat.y, pat.z]
		if not S.caisse and not pat.att: _a("caisse", a, "« Ouvre la caisse. »", 1.0, 3.2)
		elif not S.demande: _a("code", a, "« Le code du coffre. Maintenant. »", 2.6 / vite, 2.4)
	var c: Dictionary = Carte.d.caisses[0]; var cq := [c.x, c.y - 1.0, c.z]
	if S.caisse == 0 and S.masque: _a("forcer", cq, "Forcer la caisse", 5.0 / niv("crochets") * serrure() / vite, 1.8)
	elif S.caisse == 1: _a("vider", cq, "Prendre l’argent de la caisse (%s)" % Campagne.eur(S.cais), 0.8, 1.9)
	if S.masque: for i in S.surs.size():
		var q: Dictionary = S.surs[i]; var v := devant(q); var qq := [v.x, v.y, v.z]
		if q.s == 2: continue
		if q.t == "jumele" and joueurs().size() > 1:
			var b: Array = Carte.d.surs[i].cle; _a("cle:%da" % i, qq, "Tourner la clé   (à deux, en même temps)", 0.8, 1.6); _a("cle:%db" % i, [b[0], b[1] - 1.0, b[2]], "Tourner la deuxième clé   (à deux, en même temps)", 0.8, 1.6); continue
		if S.code == i: _a("ouvrir:%d" % i, qq, "Composer le code", 2.2 * serrure() / vite, 1.6); continue
		var dc := int(N.decodeur); var libre: bool = not S.hacks.any(func(w): return w.k == str(i))
		if q.t == "annexe":
			if dc >= 3 and libre: _a("hack:%d" % i, qq, "Laisser Pixel ouvrir le coffre annexe", 2.0 / vite, 1.6)
			elif dc < 3: _a("non:3", qq, "Coffre annexe : il faut le décodeur niveau 3", 0.1, 1.5)
		elif q.t == "electronique" and dc >= 2 and libre: _a("hack:%d" % i, qq, "Laisser Pixel ouvrir le coffre", 2.0 / vite, 1.6)
		if percable(q) and q.s == 0 and libre and S.drills.filter(func(d): return d.by == "" and d.st != "fini").size() < int(niv("perceuses")) and not (q.t == "electronique" and dc >= 2): _a("percer:%d" % i, qq, "Poser la perceuse", 3.0 * serrure() / vite, 1.6)
		if q.t == "mecanique" and q.s < 2 and pl.conso.get("explosif", 0) > 0 and not S.charges.any(func(w): return w.c == i): _a("charge:%d" % i, qq, "Poser une charge explosive (bruyant)", 2.0 / vite, 1.75)
	for d in S.drills: if d.st == "panne": _a("rep:%d" % d.id, [d.x, pied(d.y + 0.5), d.z], "Débloquer la perceuse", 2.4 / vite, 1.9)
	if S.sonore and not S.lignes: _a("sirene", P.alarme, "Couper la sirène", 4.0 / vite, 1.8)
	if not S.video: _a("video", P.enregistreur, "Prendre l’enregistreur des caméras", 2.0 / vite, 1.9)
	var rl := reste()
	for i in S.vit.size():
		if S.vit[i]: continue
		var v: Dictionary = Carte.d.vitrines[i]
		if N.get("verre", 0) >= 1 and not S.sonore: _a("couper:%d" % i, [v.x, 0, v.z], "Découper la vitrine sans bruit", 2.8 / niv("verre") / vite, 1.75)
		elif S.masque: _a("casser:%d" % i, [v.x, 0, v.z], "Briser la vitrine (alarme)" if not S.sonore else "Briser la vitrine", 0.35, 1.75)
	var o3 := oeil(pl); var dir := Vector3(sin(pl.yaw), 0, cos(pl.yaw))
	for i in S.but.size():
		var b: Dictionary = S.but[i]
		if b.p or absf(b.x - pl.x) > 1.7 or absf(b.z - pl.z) > 1.7 or absf(b.y - pl.y - 1.1) > 1.9 or b.vit >= 0 and not S.vit[b.vit]: continue
		if not S.masque and b.k != "enregistreur" and z in ["magasin", "bijou"]: continue
		var q := Vector3(b.x - pl.x, 0, b.z - pl.z); if q.length() > 1.55 or q.normalized().dot(dir) < 0.35 and q.length() > 0.5: continue
		var pp := poids(b.k); var nn: String = "Billets" if b.k in LIASSES else Campagne.OBJ[b.k].n; var val: float = b.v if b.k in LIASSES else Campagne.cote(b.k)
		_r.append({"id": "prendre:%d" % i if pp <= rl else "plein", "txt": "%s   %s" % [nn, Campagne.eur(val)] if pp <= rl else "Le sac est plein : va le charger à la sortie", "dur": (0.16 if b.k != "toile" else 2.2) / vite if pp <= rl else 0.6, "x": b.x, "y": b.y, "z": b.z, "d": q.length() + absf(o3.y - 0.5 - b.y) * 0.3 - 0.35, "raf": true})
	if S.masque: for i in S.lots.size():
		if S.lots[i]: continue
		var l: Dictionary = Carte.d.lots[i]; var pp: float = Campagne.OBJ[lotk()].p; _a("lot:%d" % i if pp <= rl else "plein", [l.x, 0, l.z], "Rafler le rayon   %s" % Campagne.eur(Campagne.cote(lotk()) * 2) if pp <= rl else "Le sac est plein : va le charger à la sortie", 0.8 / vite, 1.35)
	Imprevus.actions(self)
	for q in S.crew: if q.st == "down": _a("rea:" + q.id, [q.x, q.y, q.z], "Relever " + q.n, 3.0, 2.2)
	_relevables()
	var so := sortie(); var pl_ := nplaces()
	if S.masque or z == "ruelle":
		if opt.sor != "pied" and pl.sacP > 0 and S.chP < pl_: _a("charger", so, "Charger le sac dans la voiture (%d / %d)" % [S.chP, pl_], 1.0, 2.6)
		else: _a("partir", so, ("Disparaître dans les ruelles" if opt.sor == "pied" else "Démarrer et filer") + ("   %s" % Campagne.eur(valeur_sac() + S.chC + _cote(S.chO)) if valeur_sac() + S.chC > 0 or S.chO else " (les mains vides)"), 1.3, 2.6)
	return _r
func _met(k: String, n := 1) -> void: pl.sacO[k] = int(pl.sacO.get(k, 0)) + n; pl.sacP += Campagne.OBJ[k].p * n
func faire(id: String) -> void:
	var a := id.get_slice(":", 0); var b := id.get_slice(":", 1) if ":" in id else ""; if not a in ["prendre", "lot", "plein", "non"]: E("fait", a)
	match a:
		"porte":
			if b != "arriere" or pl.z <= P.porte[2]: Progression.gain("serrure", pl)
			ouvrir_porte(b); E("porte_l", b); if b == "chambre": alerte(true, "La grille forcée a déclenché l’alarme")
		"hack": pirater(b, 24.0 if b == "chambre" else (30.0 if S.surs[int(b)].t == "electronique" else 40.0))
		"non": info("Améliore le décodeur de Pixel au QG, puis reviens", "warn")
		"lier": var o: Dictionary = S.ot[int(b)]; o.att = true; o.st = "sol"
		"emmener": var o: Dictionary = S.ot[int(b)]; o.st = "suit"; o.suit = pl.id
		"lacher":
			var o: Dictionary = S.ot[int(b)]; Pourparlers.sortir(self, o); if S.talk: S.parole += 1; Pourparlers.bouge(self, Pourparlers.RELACHE); info("Relâché : la tension retombe", "ok")
		"caisse": for o in S.ot: if o.key == "patron": o.st = "ordre"; o.tr = 0.0
		"code":
			S.demande = true; var pr := 0.95 if opt.man == "menace" else (0.4 if opt.man == "discret" else 0.6); var i := -1
			for z in S.surs.size(): if S.surs[z].t == "mecanique" and S.surs[z].s == 0 and i < 0: i = z
			if h() < pr + 0.05 * tal("voix") and i >= 0: S.code = i; info("Il t’a donné le code du coffre", "ok"); dit(L.patron, "D’accord, d’accord ! C’est l’année de naissance de ma fille !", 4)
			else: info("Il ne parlera pas : perce le coffre", "warn"); dit(L.patron, "Je ne le connais pas ! C’est le patron qui l’a, je le jure !", 4)
		"forcer": Progression.gain("serrure", pl); S.caisse = 1; E("caisse", Carte.d.caisses[0]); if S.tSiege > 1e8 and h() < 0.4: alerte(false, "La caisse forcée a envoyé un signal")
		"vider": S.caisse = 2; pl.sacC += S.cais; E("prend", "liasse")
		"ouvrir": Progression.gain("coffre", pl); _ouvre(int(b))
		"percer": Progression.gain("coffre", pl); _pose(int(b), "")
		"charge": pl.conso.explosif -= 1; S.charges.append({"c": int(b), "t": 5.0}); info("Écarte-toi !", "warn")
		"rep": S.drills[int(b)].st = "run"; E("repare", S.drills[int(b)])
		"sirene": S.lignes = true; info("Sirène coupée", "ok"); if S.tSiege > S.t + 5 and not S.siege: S.tSiege += 15
		"video": S.video = true; _met("enregistreur"); for q in S.cams.size(): S.cams[q] = 0; info("Plus d’images : la police cherchera longtemps", "ok"); S.ver += 1
		"couper": Progression.gain("serrure", pl); S.vit[int(b)] = 2; S.ver += 1; info("Vitrine ouverte sans un bruit", "ok")
		"casser": S.vit[int(b)] = 1; S.ver += 1; S.verre = true; E("verre_l", int(b)); alerte(true, "Vitrine brisée : l’alarme hurle")
		"prendre":
			var q: Dictionary = S.but[int(b)]; if q.p: return
			q.p = true; S.ver += 1
			if q.k in LIASSES: pl.sacC += q.v; pl.sacP += poids(q.k)
			else: _met(q.k)
			E("prend", q.k)
		"lot": S.lots[int(b)] = 1; S.ver += 1; _met(lotk(), 2 if reste() >= Campagne.OBJ[lotk()].p * 2 else 1); E("prend", "produit")
		"plein": info("Sac plein : " + ("une seule solution, partir" if opt.sor == "pied" or S.chP >= nplaces() else "charge-le dans la voiture, derrière"), "warn")
		"charger":
			S.chP += 1; S.chC += pl.sacC; for k in pl.sacO: S.chO[k] = int(S.chO.get(k, 0)) + pl.sacO[k]
			pl.sacC = 0.0; pl.sacO = {}; pl.sacP = 0.0; E("sac", S.chP)
		"rea": relever(crew(b))
		"rel": var am := joueur(b); if am and am.down > 0 and not am.pris: relever(am)
		"cle": _cle(b.to_int(), b.right(1))
		"partir": _filer()
		"repondre", "calmer": Imprevus.faire(self, a, b)
const CLE_T := 3.0   # les deux clés à moins de 3 secondes d’écart, par deux personnes
func _cle(i: int, c: String) -> void:
	var q: Dictionary = S.cles.get(i, {}); q[c] = [S.t, pl.id]; S.cles[i] = q; var o = q.get("b" if c == "a" else "a"); E("repare", {"x": pl.x, "y": 1.0, "z": pl.z})
	if o != null and S.t - o[0] < CLE_T and o[1] != pl.id:
		for p in S.pls: if p.id in [o[1], pl.id]: Progression.gain("coffre", p)
		_ouvre(i); return
	info(pl.n + " tourne une clé : tournez l’autre maintenant !", "aide")
func _possible(id: String) -> bool:   # le ramassage va vite : on vérifie seulement la distance et la place
	var a := id.get_slice(":", 0); var i := id.get_slice(":", 1).to_int()
	match a:
		"prendre": if i >= S.but.size() or pl.down > 0: return false
		"lot": if i >= S.lots.size() or pl.down > 0: return false
	if a == "prendre": var q: Dictionary = S.but[i]; return not q.p and Vector2(q.x - pl.x, q.z - pl.z).length() < 3.2 and absf(q.y - pl.y - 1.1) < 2.4 and poids(q.k) <= reste() + 0.001
	if a == "lot": var q: Dictionary = Carte.d.lots[i]; return not S.lots[i] and Vector2(q.x - pl.x, q.z - pl.z).length() < 3.0 and Campagne.OBJ[lotk()].p <= reste() + 0.001
	return super._possible(id)
func _absent(p: Dictionary) -> bool:   # trop loin de la sortie, ou encore derrière le mur
	var so := sortie(); return ecart(p, {"x": so[0], "y": 0.0, "z": so[2]}) > 9 or Carte.zone(Vector3(p.x, p.y, p.z)).l != Carte.zone(Vector3(so[0], 0, so[2])).l
func absents() -> Array: return joueurs().filter(func(p): return not is_same(p, pl) and (p.down > 0 or _absent(p)))
func _filer() -> void:
	if _attendre(absents(), "à la sortie"): return
	var cash: float = S.chC; var ob: Dictionary = S.chO.duplicate()
	for p in joueurs():
		if not is_same(p, pl) and (p.down > 0 or _absent(p)): p.pris = true; p.down = 1.0; continue   # resté sur place
		cash += p.sacC; for k in p.sacO: ob[k] = int(ob.get(k, 0)) + p.sacO[k]
	if cash <= 0 and ob.is_empty(): finir("rate", "Tu es reparti les mains vides."); return
	var notes := []
	if S.siege and opt.get("fuite", false) and S.route != 1:   # la fuite se joue dans la ville (traque.gd)
		var bo2: bool = S.pls.filter(func(p): return Pourparlers.bouclier(self, p)).size() > 0; S.bouclier = bo2; if bo2: notes.append("L’otage est descendu deux rues plus loin, sans une égratignure.")
		if S.route == 2: notes.append("La ruelle libre était un piège.")
		if S.lib: notes.append("%d otage%s relâché%s pendant les pourparlers." % [S.lib, "s" if S.lib > 1 else "", "s" if S.lib > 1 else ""])
		var ne: int = [2, 2, 2, 3, 3, 4][clampi(int(Campagne.LIEUX[S.lieu].et), 0, 5)] + int(S.route == 2) + int(S.blesses_civ > 0) - int(bo2) - int(S.lib > 1) + plus_de_poursuivants()
		S.fuite = {"dur": tenaces(), "n": clampi(ne, 1, 5), "sor": opt.sor, "m": ["logan", "e46", "mustang"][int(N.garage)], "aide": Campagne.qualite(opt.equipe.conducteur) - 1.0 if opt.sor == "chauffeur" and opt.equipe.conducteur else 0.0}
	elif S.siege:   # sans la ville : le conducteur et la voiture comptent : le conducteur et la voiture comptent
		var r: float = {"pied": 0.22, "voiture": 0.34 - 0.13 * N.garage, "chauffeur": 0.26 / Campagne.qualite(opt.equipe.conducteur) - 0.08 * N.garage if opt.equipe.conducteur else 0.3}[opt.sor]
		if S.pol.any(func(q): return q.st == "va" and ecart(q, pl) < 12): r += 0.12
		var bo: bool = S.pls.filter(func(p): return Pourparlers.bouclier(self, p)).size() > 0
		r += 0.4 * (tenaces() - 1.0)
		if S.route == 1: r = 0.03
		elif S.route == 2: r = maxf(r, 0.55)
		elif S.talk: r += 0.10   # la rue est bouclée, personne n’a rien promis
		if bo: r *= 0.5; S.bouclier = true
		if opt.sor == "voiture": r *= Progression.fuite(pl)   # celui qui part au volant
		if h() < r:
			cash = roundf(cash * 0.65); for k in ob.keys(): ob[k] = int(ceilf(ob[k] * 0.65)); if ob[k] <= 0: ob.erase(k)
			notes.append("La police t’a serré de près : un tiers du butin a fini sur la route.")
		else: notes.append("La police avait promis la ruelle libre. Elle a tenu parole." if S.route == 1 else "La police était là. Elle ne t’a pas suivi longtemps.")
		if S.route == 2: notes.append("La ruelle libre était un piège.")
		if bo: notes.append("L’otage est descendu deux rues plus loin, sans une égratignure.")
		if S.lib: notes.append("%d otage%s relâché%s pendant les pourparlers." % [S.lib, "s" if S.lib > 1 else "", "s" if S.lib > 1 else ""])
	S.volant = pl.id; S.butin_final = {"cash": cash, "objets": ob}; S.notes = notes; finir("reussi", {"pied": "Disparu dans les ruelles de Valmère.", "voiture": "Au volant, sans se retourner.", "chauffeur": "Le moteur tournait déjà."}[opt.sor])
func finir(f: String, why: String) -> void:
	if S.fin != null: return
	S.fin = {"f": f, "why": why, "m": 0.0, "libres": 1, "t": S.t}; E("fin", S.fin)
## ce que la planque reçoit
func resultat() -> Dictionary:
	var okk: bool = S.fin.f == "reussi"; var b: Dictionary = S.get("butin_final", {"cash": 0.0, "objets": {}}); var v: float = b.cash + _cote(b.objets); var tous: bool = S.surs.all(func(q): return q.s == 2 or q.t == "annexe"); var propre: bool = S.stat.tirs == 0 and S.blesses_civ == 0
	var e := 0; if okk: e = int(v >= Campagne.LIEUX[S.lieu].seuils) + int(propre) + int(tous)
	return {"lieu": S.lieu, "ok": okk, "arrete": S.fin.f == "arrete", "why": S.fin.why, "cash": b.cash, "objets": b.objets, "etoiles": e, "defis": [[v >= Campagne.LIEUX[S.lieu].seuils, "Sortir avec plus de " + Campagne.eur(Campagne.LIEUX[S.lieu].seuils)], [propre, "Sans un coup de feu, sans un blessé"], [tous, "Tous les coffres ouverts (hors annexe)"]],
		"pris": S.crew.filter(func(c): return c.st in ["down", "capture"]).map(func(c): return c.id), "bruit": S.stat.tirs > 0 or S.blesses_civ > 0 or S.get("bouclier", false), "propre": okk and propre and S.video and not S.siege, "notes": S.get("notes", []) + (["L’enregistreur est avec toi : aucune image de vous."] if okk and S.video else []), "t": S.t}.merged({"fuite": S.fuite} if S.has("fuite") and okk else {})

func objectifs() -> Array:
	var r := []; var a := func(t: String, o, sec := false): r.append({"t": t, "ok": bool(o), "sec": sec})
	if not S.masque:
		if S.portes.get("arriere", false) and opt.arr == "derriere": a.call("Crocheter la porte de derrière", false)
		else: a.call("Repérer les lieux, puis mettre le masque (H)", false)
		a.call("Prendre l’enregistreur des caméras", S.video, true); return r
	var deb: int = S.ot.filter(func(o): return o.st in ["panique", "fuite", "bouton", "arme"]).size()
	a.call("Calmer tout le monde (F pour crier) : %d debout" % deb if deb else "Tout le monde est à terre", deb == 0); a.call("Vider la caisse", S.caisse == 2)
	if S.talk:
		var n := Pourparlers.tenus(self).size(); a.call("Tenir les otages : %d   (sans eux, la police entre)" % n, false)
		if S.gage > 0: a.call("Promesse : encore %d otage%s à relâcher, %d s" % [S.gageN - S.lib, "s" if S.gageN - S.lib > 1 else "", maxi(0, ceili(S.gage - S.t))], false)
	var no: int = S.surs.filter(func(q): return q.s == 2).size(); var nt: int = S.surs.filter(func(q): return q.t != "annexe" or N.decodeur >= 3).size(); a.call("Coffres ouverts : %d / %d" % [no, nt], no >= nt)
	a.call("Prendre l’enregistreur des caméras", S.video, true); var po: Array = Postes.objectif(self); if po: r.push_front({"t": po[0], "ok": po[1], "sec": false})
	var im: Array = Imprevus.objectif(self); if im: r.push_front({"t": im[0], "ok": im[1], "sec": false})
	a.call({"pied": "Filer par la ruelle, derrière", "voiture": "Charger la voiture, derrière, et partir", "chauffeur": "Rejoindre %s, derrière" % (Campagne.GENS[opt.equipe.conducteur].n if opt.equipe.conducteur else "la voiture")}[opt.sor], false); return r
func reperes() -> Array:   # [point, nom, "or" | "rouge" | "clair", hauteur]
	var r := []
	if not S.masque:
		if S.portes.get("arriere", false) and opt.arr == "derriere": r.append([P.porte, "Porte", "or", 1.4])
		return r
	for o in S.ot: if o.st in ["bouton", "fuite", "arme"]: r.append([[o.x, o.y, o.z], {"bouton": "Il va donner l’alerte !", "fuite": "Il s’enfuit", "arme": "Armé"}[o.st], "rouge", 2.0])
	r.append_array(Imprevus.reperes(self)); r.append_array(Postes.reperes(self))
	for i in S.surs.size(): var q: Dictionary = S.surs[i]; if q.s < 2 and (q.t != "annexe" or N.decodeur >= 3): r.append([[q.x, q.y, q.z], T1C[q.t] + (" %d %%" % int(q.p * 100) if q.s == 1 else (" : code connu" if S.code == i else "")), "clair", DIM[q.k][1] + 0.25])
	for i in S.surs.size(): if S.surs[i].t == "jumele" and S.surs[i].s < 2 and joueurs().size() > 1: r.append([Carte.d.surs[i].cle, "Deuxième clé", "clair", 1.5])
	for d in S.drills: if d.st == "panne": r.append([[d.x, pied(d.y + 0.5), d.z], "Bloquée", "rouge", 1.4])
	for c in S.crew: if c.st == "down": r.append([[c.x, c.y, c.z], c.n + " à terre", "rouge", 1.0])
	if S.portes.get("chambre", false): r.append([P.chambre, "Chambre forte", "clair", 1.6])
	r.append([sortie(), "Sortie" if opt.sor == "pied" else "Voiture %d / %d" % [S.chP, nplaces()], "or", 1.6]); return r
