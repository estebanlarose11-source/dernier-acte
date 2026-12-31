extends Node
## La campagne : l'argent, ce qu'on a volé, la planque et ses améliorations, l'équipe, le plan choisi, les lieux déjà braqués.
## C = tout l'état (nombres, textes, listes) ; il est enregistré tel quel dans user://campagne.dat.
const F := "user://campagne.dat"
signal change

# ───── ce qui se vole : nom, famille, prix de base du receleur, place dans le sac
const OBJ := {
	"bague": {"n": "Bague", "f": "bagues", "v": 320, "p": 0.25}, "bague_saphir": {"n": "Bague saphir", "f": "bagues", "v": 900, "p": 0.25}, "bague_emeraude": {"n": "Bague émeraude", "f": "bagues", "v": 1100, "p": 0.25},
	"collier": {"n": "Collier de perles", "f": "colliers", "v": 1600, "p": 0.5}, "collier_rubis": {"n": "Collier de rubis", "f": "colliers", "v": 4200, "p": 0.5},
	"montre": {"n": "Montre acier", "f": "montres", "v": 1200, "p": 0.25}, "montre_or": {"n": "Montre en or", "f": "montres", "v": 3600, "p": 0.25},
	"w_trace": {"n": "Tissot T-Race", "f": "montres", "v": 370, "p": 0.25}, "w_presence": {"n": "Longines Présence", "f": "montres", "v": 900, "p": 0.25}, "w_pilote": {"n": "Rolex Cuir et trois poussoirs", "f": "montres", "v": 2140, "p": 0.25}, "w_deville": {"n": "Omega De Ville", "f": "montres", "v": 2530, "p": 0.25}, "w_carrera": {"n": "TAG Heuer Carrera Chrono", "f": "montres", "v": 2970, "p": 0.25}, "w_snowflake": {"n": "Grand Seiko Snowflake", "f": "montres", "v": 3630, "p": 0.25}, "w_seamaster": {"n": "Omega Seamaster", "f": "montres", "v": 3790, "p": 0.25}, "w_snowflake_bleu": {"n": "Grand Seiko Nuit de neige", "f": "montres", "v": 4070, "p": 0.25}, "w_tank_acier": {"n": "Cartier Tank acier", "f": "montres", "v": 2310, "p": 0.25}, "w_tank": {"n": "Cartier Tank or", "f": "montres", "v": 7040, "p": 0.25}, "w_breitling": {"n": "Breitling Chronographe", "f": "montres", "v": 4890, "p": 0.25}, "w_deepsea": {"n": "Rolex Deepsea", "f": "montres", "v": 7970, "p": 0.25}, "w_batgirl": {"n": "Rolex GMT-Master II « Batgirl »", "f": "montres", "v": 10890, "p": 0.25}, "w_calatrava": {"n": "Patek Philippe Calatrava", "f": "montres", "v": 17600, "p": 0.25}, "w_hublot": {"n": "Hublot Big Bang or", "f": "montres", "v": 19800, "p": 0.25}, "w_calatrava_or": {"n": "Patek Philippe Calatrava or jaune", "f": "montres", "v": 21170, "p": 0.25}, "w_offshore_acier": {"n": "Audemars Piguet Royal Oak Offshore", "f": "montres", "v": 22550, "p": 0.25}, "w_daydate": {"n": "Rolex Day-Date", "f": "montres", "v": 23100, "p": 0.25}, "w_royaloak": {"n": "Audemars Piguet Royal Oak", "f": "montres", "v": 25300, "p": 0.25}, "w_submariner": {"n": "Rolex Submariner diamants", "f": "montres", "v": 26400, "p": 0.25}, "w_royaloak_b": {"n": "Audemars Piguet Royal Oak, écrin laqué", "f": "montres", "v": 28600, "p": 0.25}, "w_daydate_or": {"n": "Rolex Day-Date or jaune", "f": "montres", "v": 30800, "p": 0.25}, "w_aquanaut": {"n": "Patek Philippe Aquanaut", "f": "montres", "v": 37400, "p": 0.25}, "w_offshore": {"n": "Audemars Piguet Royal Oak Offshore or rose", "f": "montres", "v": 42900, "p": 0.25}, "w_royaloak_or": {"n": "Audemars Piguet Royal Oak or rose", "f": "montres", "v": 50600, "p": 0.25},   # les montres de marque : voir Montres
	"diamants": {"n": "Diamants bruts", "f": "diamants", "v": 7500, "p": 0.25}, "lingot": {"n": "Lingot d’or", "f": "lingots", "v": 38000, "p": 2.0},
	"pieces_or": {"n": "Pièces d’or", "f": "lingots", "v": 5200, "p": 0.5}, "devises": {"n": "Liasse de devises", "f": "devises", "v": 1700, "p": 0.3},
	"produit": {"n": "Carton d’épicerie", "f": "divers", "v": 38, "p": 1.5}, "medicament": {"n": "Boîtes de pharmacie", "f": "divers", "v": 46, "p": 0.25},
	"cartouche": {"n": "Cartouche de cigarettes", "f": "divers", "v": 55, "p": 0.5}, "cartouche_b": {"n": "Cartouche de cigarettes", "f": "divers", "v": 55, "p": 0.5}, "cigares": {"n": "Coffret de cigares", "f": "divers", "v": 210, "p": 0.5}, "grattage": {"n": "Tickets à gratter", "f": "divers", "v": 190, "p": 0.5},
	"monnaie": {"n": "Sac de pièces", "f": "divers", "v": 150, "p": 2.0}, "bidon": {"n": "Bidon", "f": "divers", "v": 30, "p": 1.5}, "outillage": {"n": "Outillage de pro", "f": "divers", "v": 130, "p": 2.0}, "petrin": {"n": "Pétrin", "f": "divers", "v": 260, "p": 4.0}, "gateau": {"n": "Pièce montée", "f": "divers", "v": 42, "p": 1.0}, "guitare": {"n": "Guitare de collection", "f": "divers", "v": 950, "p": 3.0}, "toile": {"n": "Tableau de maître", "f": "divers", "v": 16000, "p": 5.0},
	"buste": {"n": "Buste en marbre", "f": "divers", "v": 24000, "p": 5.0}, "vase": {"n": "Vase antique", "f": "divers", "v": 14000, "p": 2.0}, "bronze": {"n": "Cheval en bronze", "f": "divers", "v": 19000, "p": 3.0}, "elephant": {"n": "Éléphant sculpté", "f": "divers", "v": 3800, "p": 1.0},
	"baleine": {"n": "Baleine en bronze", "f": "divers", "v": 32000, "p": 6.0}, "laiton_v": {"n": "Vase en laiton", "f": "divers", "v": 2600, "p": 1.0}, "katana": {"n": "Katana ancien", "f": "divers", "v": 12500, "p": 1.5},
	"sac_postal": {"n": "Sac de courrier", "f": "divers", "v": 650, "p": 2.5}, "recommande": {"n": "Colis recommandé", "f": "divers", "v": 900, "p": 1.0}, "sac_billets": {"n": "Sac de billets de la poste", "f": "devises", "v": 14000, "p": 3.0},
	# la marchandise des bandes : « d » = quelle drogue, combien. Elle ne se revend pas au téléphone, elle va dans la réserve du QG
	"ballot_h": {"n": "Ballot d’herbe", "f": "produit", "v": 2300, "p": 1.0, "d": ["herbe", 500.0]}, "paquet_c": {"n": "Paquet de poudre", "f": "produit", "v": 7750, "p": 0.5, "d": ["cocaine", 250.0]}, "ballot_e": {"n": "Bidon de cachets", "f": "produit", "v": 3120, "p": 0.6, "d": ["ecstasy", 600.0]}, "ballot_m": {"n": "Caisse de champignons", "f": "produit", "v": 2400, "p": 0.8, "d": ["champi", 400.0]},
	"lingotin": {"n": "Petit lingot", "f": "lingots", "v": 9500, "p": 0.5}, "grenaille": {"n": "Pot de grenaille d’or", "f": "lingots", "v": 6500, "p": 1.0}, "piece_rare": {"n": "Pièce de collection", "f": "lingots", "v": 12500, "p": 0.1}, "jetons": {"n": "Valise de plaques du casino", "f": "devises", "v": 6000, "p": 1.0},
	"clubs": {"n": "Clubs de golf de luxe", "f": "divers", "v": 1900, "p": 3.0}, "trophee": {"n": "Trophée en argent", "f": "divers", "v": 2600, "p": 1.5},
	"bouteille": {"n": "Vin fin", "f": "cave", "v": 24, "p": 0.5}, "champagne": {"n": "Champagne", "f": "cave", "v": 45, "p": 0.5}, "whisky": {"n": "Whisky", "f": "cave", "v": 78, "p": 0.5}, "grand_cru": {"n": "Grand cru", "f": "cave", "v": 460, "p": 0.5},
	"baskets": {"n": "Baskets de collection", "f": "mode", "v": 75, "p": 0.75}, "blouson": {"n": "Blouson en cuir", "f": "mode", "v": 140, "p": 1.0}, "sac_luxe": {"n": "Sac de créateur", "f": "mode", "v": 210, "p": 0.75}, "parfum": {"n": "Parfum", "f": "mode", "v": 72, "p": 0.25},
	"mobile": {"n": "Téléphone", "f": "tech", "v": 340, "p": 0.2}, "tablette": {"n": "Tablette", "f": "tech", "v": 430, "p": 0.4}, "ordinateur": {"n": "Ordinateur portable", "f": "tech", "v": 790, "p": 0.8}, "casque": {"n": "Casque audio", "f": "tech", "v": 110, "p": 0.3}, "console": {"n": "Console de jeux", "f": "tech", "v": 260, "p": 1.0}, "acces": {"n": "Lot d’accès volés", "f": "tech", "v": 620, "p": 0.1}, "photo": {"n": "Appareil photo", "f": "tech", "v": 520, "p": 0.6},
	"terminal": {"n": "Terminal de paiement", "f": "tech", "v": 90, "p": 0.5}, "enregistreur": {"n": "Enregistreur vidéo", "f": "tech", "v": 140, "p": 1.0}}
const FAM := {"bagues": "Bagues", "colliers": "Colliers", "montres": "Montres", "diamants": "Diamants", "lingots": "Or", "devises": "Devises", "tech": "High-tech", "mode": "Mode et luxe", "cave": "Vins et alcools", "divers": "Marchandises"}
const BIJOUX := ["bagues", "colliers", "montres", "diamants", "lingots"]      # dans le coffre à bijoux
const ACHETEURS := {"anselme": ["bagues", "colliers", "montres", "diamants", "lingots", "devises"], "odette": ["tech", "mode", "cave", "divers"]}

# ───── la planque : chaque poste et ses niveaux [prix, valeur, ce que ça change]
const AM := {
	"coffre": {"n": "Coffre-fort", "d": "La moitié de ce qui dépasse sa capacité disparaît : des billets sous un matelas, ça ne reste pas.", "lv": [[0, 15000, "15 000 €"], [3000, 60000, "60 000 €"], [20000, 220000, "220 000 €"], [90000, 800000, "800 000 €"], [380000, 4000000, "4 millions"], [2000000, 25000000, "25 millions"], [12000000, 120000000, "120 millions"]]},
	"ecrins": {"n": "Coffre à bijoux", "d": "Bijoux, montres, diamants et pièces d’or attendent ici le coup de fil au bijoutier.", "lv": [[0, 12, "12 pièces"], [5000, 40, "40 pièces"], [45000, 90, "90 pièces"], [280000, 180, "180 pièces"], [1500000, 400, "400 pièces"]]},
	"cameras": {"n": "Ordinateurs", "d": "Pixel met les caméras en boucle depuis le QG.", "lv": [[0, 30, "Caméras coupées 30 s"], [1400, 55, "Caméras coupées 55 s"], [9000, 90, "Caméras coupées 1 min 30"], [50000, 140, "Caméras coupées 2 min 20"], [280000, 220, "Caméras coupées 3 min 40"], [1800000, 420, "Caméras coupées 7 min"]]},
	"antenne": {"n": "Antenne et brouilleur", "d": "Quand quelqu’un donne l’alerte, Pixel retient l’appel à la police.", "lv": [[0, 10, "Alerte retardée 10 s"], [1800, 28, "Alerte retardée 28 s"], [12000, 50, "Alerte retardée 50 s"], [70000, 85, "Alerte retardée 1 min 25"], [380000, 130, "Alerte retardée 2 min 10"], [2400000, 210, "Alerte retardée 3 min 30"]]},
	"decodeur": {"n": "Décodeur", "d": "Pixel ouvre à distance les serrures et les coffres que la perceuse ne peut pas toucher.", "lv": [[0, 0, "Aucun code"], [4500, 1, "Caisses et serrures électriques"], [30000, 2, "Coffres électroniques"], [160000, 3, "Coffres annexes, même dans les lieux déjà braqués"], [900000, 4, "Deux fois plus vite, et des coffres de la banque"], [5000000, 5, "Trois fois plus vite"]]},
	"outils": {"n": "Perceuse", "d": "Le temps passé devant un coffre, c’est le temps que met la police à arriver.", "lv": [[0, 1.0, "Perceuse de bricolage"], [1600, 1.3, "Foret au carbure : +30 %"], [8000, 1.65, "Perceuse à percussion : +65 %"], [36000, 2.1, "Perceuse magnétique : 2 fois plus vite"], [150000, 2.7, "Couronne diamant : 2,7 fois plus vite"], [700000, 3.6, "Lance thermique : 3,6 fois plus vite"], [3200000, 5.0, "Découpe plasma : 5 fois plus vite"]]},
	"perceuses": {"n": "Nombre de perceuses", "d": "Percer plusieurs coffres à la fois.", "lv": [[0, 1, "Une seule"], [26000, 2, "Deux en même temps"], [320000, 3, "Trois en même temps"]]},
	"crochets": {"n": "Crochetage", "d": "Portes de derrière, tiroirs-caisses et grilles.", "lv": [[0, 1.0, "Pied-de-biche"], [700, 1.5, "Jeu de crochets : +50 %"], [5500, 2.2, "Pistolet de serrurier : 2 fois plus vite"], [42000, 3.5, "Crochetage électrique : 3,5 fois plus vite"], [300000, 6.0, "Passe universel : 6 fois plus vite"]]},
	"verre": {"n": "Coupe-verre", "d": "Une vitrine brisée réveille tout le quartier. Une vitrine découpée, personne.", "lv": [[0, 0.0, "Aucun : il faut briser les vitrines"], [11000, 1.0, "Coupe-verre : aucune alarme"], [80000, 1.8, "Ventouse et diamant : presque 2 fois plus vite"], [480000, 3.5, "Laser : 3,5 fois plus vite"]]},
	"sac": {"n": "Sac", "d": "Plus de place, plus de butin à chaque voyage.", "lv": [[0, 12, "Sac de sport : 12 kg"], [1000, 17, "Grand sac : 17 kg"], [6500, 24, "Sac renforcé : 24 kg"], [38000, 34, "Sac de déménageur : 34 kg"], [210000, 48, "Sac de l’armée : 48 kg"], [1300000, 70, "Harnais double : 70 kg"]]},
	"gilet": {"n": "Protection", "d": "Ce que tu portes sous ta tenue.", "lv": [[0, 20, "Blouson épais"], [2600, 45, "Gilet léger"], [18000, 75, "Gilet pare-balles"], [130000, 115, "Plaques en céramique"], [850000, 170, "Protection complète"]]},
	"trousse": {"n": "Trousse de secours", "d": "Pour se relever seul quand personne ne peut t’aider.", "lv": [[0, 0, "Pansements"], [3500, 1, "Une seconde chance par casse"], [60000, 2, "Deux secondes chances"]]},
	"garage": {"n": "Voiture", "d": "Le coffre de la voiture et ses chances de semer la police.", "lv": [[0, 0, "Berline d’occasion"], [11000, 1, "Pick-up : +1 sac, plus robuste"], [140000, 2, "Coupé sport : +2 sacs, presque insemable"]]},
	"salle": {"n": "Salle d’entraînement", "d": "Toute l’équipe devient meilleure, chacun dans son métier.", "lv": [[0, 0.0, "Trois haltères"], [6000, 0.08, "Équipe +8 %"], [48000, 0.17, "Équipe +17 %"], [280000, 0.28, "Équipe +28 %"], [1600000, 0.42, "Équipe +42 %"]]},
	"contacts": {"n": "Carnet d’adresses", "d": "De meilleurs acheteurs pour tout ce que tu voles.", "lv": [[0, 0.0, "Prix de base"], [5000, 0.08, "Reventes +8 %"], [32000, 0.16, "Reventes +16 %"], [170000, 0.25, "Reventes +25 %"], [900000, 0.36, "Reventes +36 %"], [4000000, 0.5, "Reventes +50 %"]]}}

# ───── les armes : [prix, palier : toujours 0, seul l'argent décide]. Une de poche, deux longues au plus.
const ARSENAL := {"p38": [0, 0], "juxta": [650, 0], "xd": [900, 0], "kdw": [3800, 0], "saiga": [9500, 0], "deagle": [15000, 0], "scorpion": [24000, 0], "spas12": [42000, 0], "ak74": [80000, 0], "m4a1": [130000, 0], "sniper": [280000, 0]}
const POCHE := ["p38", "xd", "deagle"]
const MODS := [["D’origine", 0.0], ["Chargeur allongé", 0.45], ["Compensateur", 0.8], ["Mécanisme de compétition", 1.6]]   # niveaux : [nom, prix en part du prix de l'arme]
# ───── ce qu'on emporte et qui se consomme
const CONSO := {
	"fumigene": {"n": "Fumigène", "prix": 220, "max": 3, "rang": 0, "d": "X : un nuage de fumée. La police ne te voit plus pendant 12 s."},
	"brouilleur": {"n": "Brouilleur portable", "prix": 550, "max": 2, "rang": 0, "d": "B : pendant 40 s, aucune alerte ne part et les caméras ne voient rien."},
	"explosif": {"n": "Charge explosive", "prix": 1400, "max": 2, "rang": 0, "d": "Devant un coffre mécanique : il s’ouvre en 5 s. Tout le quartier l’entend."}}

# ───── la notoriété du gang : cinq paliers (voir progression.gd). Elle ouvre des lieux et des contacts, jamais un achat.
const RANGS := [["Petite frappe", 0], ["Équipe de rue", 500], ["Réseau installé", 1500], ["Organisation", 3500], ["Gros bonnet", 7000]]
const ANCIENS := [0, 50, 130, 240, 390, 570, 790, 1050, 1350, 1700]   # les dix rangs d'avant, et le palier qui les remplace
const DEVIENT := [0, 0, 0, 1, 1, 2, 2, 3, 3, 4]
## tes talents : deux points à chaque palier du gang, un à chaque nouveau lieu réussi
const TALENTS := {
	"doigts": {"n": "Doigts agiles", "d": "Tous tes gestes vont plus vite", "v": "+%d %% de vitesse", "p": 9},
	"voix": {"n": "Autorité", "d": "On t’entend de plus loin et on t’obéit plus longtemps", "v": "+%d %% de peur", "p": 22},
	"ombre": {"n": "Discrétion", "d": "On te remarque moins, les caméras aussi", "v": "−%d %% de soupçon", "p": 16},
	"sang": {"n": "Sang-froid", "d": "Ton arme bouge moins et tu encaisses mieux", "v": "−%d %% de recul", "p": 14},
	"force": {"n": "Condition physique", "d": "Tu cours plus vite, même chargé, et ton sac pèse moins", "v": "+%d %% de vitesse", "p": 5},
	"bagout": {"n": "Bagout", "d": "Tu vends plus cher et ton équipe demande moins", "v": "+%d %% aux reventes", "p": 5}}

# ───── l'équipe : part du butin, avance à payer à chaque casse, qualité, rang où on les rencontre
const GENS := {
	"ferraille": {"n": "Ferraille", "m": "perceur", "rang": 0, "part": 6, "avance": 100, "q": 0.75, "mod": "Male_Adult_08", "arme": "xd", "d": "Lent, mais il ne coûte presque rien."},
	"goujon": {"n": "Goujon", "m": "perceur", "rang": 1, "part": 8, "avance": 700, "q": 1.0, "mod": "Female_Adult_01", "arme": "xd", "d": "Ancienne mécano. Régulière, sans surprise."},
	"enclume": {"n": "Enclume", "m": "perceur", "rang": 2, "part": 11, "avance": 2800, "q": 1.35, "mod": "Male_Adult_17", "arme": "saiga", "d": "Vingt ans de serrures. Sa perceuse tombe rarement en panne."},
	"dynamo": {"n": "Dynamo", "m": "perceur", "rang": 3, "part": 14, "avance": 9000, "q": 1.7, "mod": "Female_Adult_11", "arme": "scorpion", "d": "Ingénieure. Elle écoute l’acier avant de percer."},
	"marteau": {"n": "Marteau", "m": "perceur", "rang": 3, "part": 18, "avance": 24000, "q": 2.1, "mod": "Male_Adult_20", "arme": "spas12", "d": "Le meilleur. Deux fois plus vite, presque jamais de panne."},
	"bitume": {"n": "Bitume", "m": "conducteur", "rang": 0, "part": 5, "avance": 100, "q": 0.75, "mod": "Male_Adult_02", "arme": "xd", "sacs": 2, "d": "Ancien livreur. 2 sacs dans la voiture."},
	"virage": {"n": "Virage", "m": "conducteur", "rang": 1, "part": 7, "avance": 700, "q": 1.0, "mod": "Male_Adult_05", "arme": "xd", "sacs": 2, "d": "Chauffeur de taxi. 2 sacs, et tous les sens interdits."},
	"machiniste": {"n": "Le Machiniste", "m": "conducteur", "rang": 2, "part": 10, "avance": 2800, "q": 1.35, "mod": "Male_Adult_01", "arme": "xd", "sacs": 3, "d": "Connaît chaque ruelle de Valmère. 3 sacs."},
	"turbine": {"n": "Turbine", "m": "conducteur", "rang": 3, "part": 13, "avance": 9000, "q": 1.7, "mod": "Female_Adult_13", "arme": "xd", "sacs": 4, "d": "Courses de rue, zéro accident. 4 sacs."},
	"mistral": {"n": "Mistral", "m": "conducteur", "rang": 3, "part": 17, "avance": 24000, "q": 2.1, "mod": "Female_Adult_05", "arme": "xd", "sacs": 5, "d": "Pilote de rallye. Personne ne l’a jamais rattrapée. 5 sacs."},
	"meche": {"n": "Mèche", "m": "tireur", "rang": 0, "part": 5, "avance": 100, "q": 0.7, "mod": "Female_Adult_08", "arme": "xd", "d": "Débutante. Elle fait surtout peur aux clients."},
	"cran": {"n": "Cran", "m": "tireur", "rang": 1, "part": 7, "avance": 700, "q": 0.9, "mod": "Male_Adult_11", "arme": "kdw", "d": "Videur de boîte de nuit. On l’écoute."},
	"rempart": {"n": "Rempart", "m": "tireur", "rang": 2, "part": 10, "avance": 2800, "q": 1.15, "mod": "Business_Male_03", "arme": "ak74", "d": "Ancien garde du corps. Il encaisse et il couvre."},
	"vipere": {"n": "Vipère", "m": "tireur", "rang": 3, "part": 13, "avance": 9000, "q": 1.4, "mod": "Business_Female_04", "arme": "scorpion", "d": "Rapide, froide, précise. Elle vise toujours les jambes."},
	"balcon": {"n": "Le Balcon", "m": "tireur", "rang": 3, "part": 17, "avance": 24000, "q": 1.75, "mod": "Female_Adult_15", "arme": "m4a1", "d": "Tireuse d’élite. La police recule quand elle est là."},
	"moineau": {"n": "Moineau", "m": "guetteur", "rang": 0, "part": 3, "avance": 80, "q": 0.6, "mod": "Male_Adult_14", "arme": "", "d": "Un gamin du quartier. La police perd 12 s."},
	"jumelle": {"n": "Jumelle", "m": "guetteur", "rang": 1, "part": 5, "avance": 900, "q": 1.1, "mod": "Female_Adult_02", "arme": "", "d": "Rien ne lui échappe. La police perd 22 s."},
	"radar": {"n": "Radar", "m": "guetteur", "rang": 2, "part": 7, "avance": 5000, "q": 1.7, "mod": "Business_Male_06", "arme": "", "d": "Il écoute leur fréquence. La police perd 34 s."},
	"chouette": {"n": "La Chouette", "m": "guetteur", "rang": 3, "part": 10, "avance": 18000, "q": 2.5, "mod": "Business_Female_02", "arme": "", "d": "Ancienne de la maison. La police perd 50 s."}}
const METIERS := {"perceur": ["Perceur", "Perce les coffres pendant que tu t’occupes du reste"], "conducteur": ["Conducteur", "T’attend moteur tournant et sème la police"], "tireur": ["Tireur", "Tient les gens et te couvre contre la police"], "guetteur": ["Guetteur", "Surveille la rue et envoie la police au mauvais endroit"]}

# ───── les lieux
const LIEUX := {
	"laverie": {"n": "Laverie Lavomatique", "et": 1, "rang": 0, "but": "700 à 2 500 €", "prep": 0, "equipe": 0, "x": 0.16, "y": 0.27, "d": "Des machines à pièces, une gérante qui lit son magazine, un petit coffre dans l’arrière-boutique. Parfait pour se refaire la main.", "seuils": 1500},
	"boulangerie": {"n": "Boulangerie Au Bon Levain", "et": 1, "rang": 0, "but": "1 000 à 3 000 €", "prep": 0, "equipe": 0, "x": 0.375, "y": 0.13, "d": "La caisse est pleine le matin. L’odeur est bonne, le butin est maigre.", "seuils": 1900},
	"epicerie": {"n": "Épicerie des Halles", "et": 1, "rang": 0, "but": "2 000 à 15 000 €", "prep": 0, "equipe": 0, "x": 0.155, "y": 0.43, "d": "Un comptoir, une caisse, un petit coffre dans la réserve, et un coffre annexe que personne n’a jamais ouvert.", "seuils": 3500},
	"tabac": {"n": "Tabac du Port", "et": 1, "rang": 0, "but": "2 000 à 7 000 €", "prep": 0, "equipe": 0, "x": 0.17, "y": 0.86, "d": "Cartouches, tickets à gratter, cigares sous vitrine. Tout tient dans un sac.", "seuils": 4500},
	"friperie": {"n": "Friperie Deuxième Main", "et": 2, "rang": 0, "but": "2 500 à 9 000 €", "prep": 0, "equipe": 0, "x": 0.395, "y": 0.31, "d": "Des sacs de créateur entre deux vieux manteaux. Il faut savoir quoi prendre.", "seuils": 5000},
	"station": {"n": "Station Essence de l’Est", "et": 2, "rang": 0, "but": "4 000 à 12 000 €", "prep": 0, "equipe": 0, "x": 0.90, "y": 0.58, "d": "Ouverte toute la nuit, loin de tout. Loin du commissariat aussi.", "seuils": 6500},
	"pharmacie": {"n": "Pharmacie Royale", "et": 2, "rang": 0, "but": "4 000 à 14 000 €", "prep": 0, "equipe": 0, "x": 0.60, "y": 0.16, "d": "Parfums, boîtes chères et petite vitrine fermée. Le bouton d’alarme est juste sous le comptoir.", "seuils": 8000},
	"bar": {"n": "Bar Le Zinc", "et": 2, "rang": 1, "but": "6 000 à 18 000 €", "prep": 0, "equipe": 0, "x": 0.39, "y": 0.86, "d": "Une recette de samedi soir, un patron costaud, des clients qui n’ont pas envie de se coucher.", "seuils": 10500},
	"caviste": {"n": "Caviste La Cave du Palais", "et": 3, "rang": 1, "but": "9 000 à 30 000 €", "prep": 0, "equipe": 0, "x": 0.60, "y": 0.34, "d": "Quelques bouteilles valent plus que ta voiture. Cherche les grands crus.", "seuils": 16000},
	"telephonie": {"n": "Boutique Phonéo", "et": 3, "rang": 1, "but": "15 000 à 55 000 €", "prep": 500, "equipe": 0, "x": 0.61, "y": 0.86, "d": "Tout est petit, tout est cher. Un vigile à l’entrée et la police à deux rues.", "seuils": 30000},
	"preteur": {"n": "Prêteur Crédit du Pont", "et": 3, "rang": 2, "but": "120 000 à 330 000 €", "prep": 2500, "equipe": 1, "x": 0.615, "y": 0.69, "d": "Les trésors de toute une ville, au rabais. Le patron est armé et il n’aime pas perdre.", "seuils": 60000},
	"faubourg": {"n": "Caisse du Faubourg", "et": 3, "rang": 1, "but": "70 000 à 200 000 €", "prep": 1500, "equipe": 0, "x": 0.39, "y": 0.69, "d": "Une vieille caisse d’épargne : guichet de bois, poêle, pas de vigile. Le bon endroit pour apprendre à tenir des otages.", "seuils": 45000},
	"change": {"n": "Bureau Change Royal", "et": 4, "rang": 2, "but": "200 000 à 580 000 €", "prep": 9000, "equipe": 1, "x": 0.84, "y": 0.21, "d": "Des devises de vingt pays derrière une vitre. Le gros coffre est électronique.", "seuils": 130000},
	"agence": {"n": "Crédit Valmère, agence des Halles", "et": 4, "rang": 2, "but": "250 000 à 750 000 €", "prep": 12000, "equipe": 1, "x": 0.39, "y": 0.45, "d": "Deux guichets vitrés, un vigile, une vraie salle des coffres. La répétition générale avant la grande banque.", "seuils": 180000},
	"boreale": {"n": "Banque Boréale", "et": 4, "rang": 2, "but": "350 000 à 900 000 €", "prep": 16000, "equipe": 1, "x": 0.39, "y": 0.57, "d": "La banque neuve : tout est vitré, filmé et électronique. Sans un bon décodeur, amène un perceur patient.", "seuils": 280000},
	"delorme": {"n": "Maison Delorme, banque privée", "et": 4, "rang": 3, "but": "600 000 € à 1,5 million", "prep": 26000, "equipe": 1, "x": 0.62, "y": 0.5, "d": "Un salon, une cheminée, des tableaux, et la fortune de gens qui n’en parlent jamais.", "seuils": 600000},
	"bijouterie": {"n": "Aurèle & Fils, joailliers", "et": 4, "rang": 3, "but": "80 000 € à 1,4 million", "prep": 20000, "equipe": 1, "x": 0.84, "y": 0.39, "d": "Huit vitrines, un vigile armé, une chambre forte. C’est ici qu’on devient quelqu’un.", "seuils": 260000},
	"banque": {"n": "Banque Centrale de Valmère", "et": 5, "rang": 4, "but": "jusqu’à 104 millions", "prep": 250000, "equipe": 3, "x": 0.84, "y": 0.77, "d": "Là où tout a commencé, et là où tout a mal fini. Cette fois, tu y retournes avec ton équipe.", "seuils": 40000000},
	"galerie": {"n": "Galerie Montclar, le musée", "et": 4, "rang": 3, "but": "700 000 € à 1,6 million", "prep": 38000, "equipe": 1, "x": 0.17, "y": 0.10, "d": "Des toiles de maître, des bronzes, une réserve blindée. Un tableau pèse lourd : viens à plusieurs, ou choisis bien.", "seuils": 900000},
	"yacht": {"n": "Le yacht Belle de Mai", "et": 4, "rang": 3, "but": "500 000 € à 1,6 million", "prep": 55000, "equipe": 1, "x": 0.17, "y": 0.70, "d": "Vingt-cinq mètres de luxe amarrés au port. Le propriétaire dort à terre, son coffre dort à bord.", "seuils": 750000},
	"train": {"n": "Le postal de nuit", "et": 5, "rang": 3, "but": "1,2 à 2,8 millions", "prep": 90000, "equipe": 2, "x": 0.155, "y": 0.57, "d": "Le train des valeurs s’arrête quelques minutes en gare. Le wagon-poste, l’escorte, puis le wagon blindé et ses lingots.", "seuils": 1700000},
	"casinof": {"n": "L’étage des coffres du casino", "et": 5, "rang": 3, "but": "600 000 € à 6 millions", "prep": 90000, "equipe": 1, "x": 0.62, "y": 0.62, "d": "Au-dessus des tables, là où tout l’argent monte. Bureaux, comptage, réserve de plaques, et la grande salle des coffres.", "seuils": 900000},
	"raffinerie": {"n": "Raffinerie Aurifère", "et": 5, "rang": 3, "but": "700 000 € à 7 millions", "prep": 80000, "equipe": 1, "x": 0.18, "y": 0.72, "d": "De l’or qui fond, des orfèvres au travail, et une réserve immense au fond. L’or pèse lourd : on ne prend pas tout.", "seuils": 900000},
	"souveraine": {"n": "Banque Souveraine", "et": 5, "rang": 3, "but": "750 000 € à 12 millions", "prep": 120000, "equipe": 1, "x": 0.53, "y": 0.44, "d": "Trois étages, trois salles des coffres, et jamais la même somme deux fois. Personne n’a jamais réussi à tout prendre.", "seuils": 1200000},
	# les repaires des bandes : dedans, il y a ce qu'elles possèdent vraiment ce jour-là (Rivaux)
	"r_loups": {"n": "L’entrepôt des Loups du Canal", "et": 3, "rang": 1, "but": "selon leurs réserves", "prep": 9000, "equipe": 1, "x": 0.30, "y": 0.70, "d": "Des rayonnages jusqu’au plafond, des ballots, et un coffre derrière la grille. Ici, personne n’appellera la police : ils appelleront les leurs.", "seuils": 90000},
	"r_freres": {"n": "La marbrerie de la Fratrie", "et": 4, "rang": 2, "but": "selon leurs réserves", "prep": 16000, "equipe": 1, "x": 0.68, "y": 0.70, "d": "On y scie vraiment du marbre. Derrière, on y emballe autre chose. Vingt hommes qui portent le même nom.", "seuils": 150000},
	"r_cercle": {"n": "Le club privé du Cercle", "et": 5, "rang": 3, "but": "selon leurs réserves", "prep": 45000, "equipe": 1, "x": 0.88, "y": 0.52, "d": "Des tapis épais, des tables de jeu, des gens très polis. Leur réserve vaut une petite banque, et ils n’oublient rien.", "seuils": 350000}}
## les trois décisions, trois choix chacune
const PLAN := {
	"petit": {
		"arr": {"client": ["En client", "Par la grande porte, visage découvert. Tu repères tout avant de mettre le masque."], "derriere": ["Par la ruelle", "Tu crochètes la porte de derrière. Personne ne te voit entrer, le coffre est juste à côté."], "force": ["En force", "Masqué dès la rue. Tout le monde a peur, mais l’alerte part plus vite."]},
		"man": {"discret": ["Discret", "Pixel coupe les caméras et l’alerte est retenue plus longtemps. Il ne faut pas tirer."], "menace": ["Menaçant", "Le patron obéit : il ouvre la caisse et donne le code presque à coup sûr."], "eclair": ["Éclair", "Tout va 40 % plus vite. La police aussi."]},
		"sor": {"pied": ["À pied", "Par les ruelles, avec un seul sac. Dur à suivre."], "voiture": ["Ta voiture", "Garée derrière : 2 sacs. C’est toi qui conduis."], "chauffeur": ["Le conducteur", "Moteur tournant : beaucoup plus de sacs. Il faut l’avoir engagé."]}},
	"banque": {
		"arr": {"client": ["En clients", "Par le hall, comme tout le monde. Le plus de temps pour repérer."], "techniciens": ["En techniciens", "Le brouilleur est déjà posé et les vigiles vous croient de la maintenance."], "quai": ["Par le quai", "La quatrième perceuse est déjà dedans, et les rails du chariot aussi."]},
		"man": {"discret": ["En finesse", "Confiance +20 : les otages restent calmes."], "culot": ["Au culot", "La police met 2 minutes de plus à comprendre."], "force": ["En force", "Perceuses 20 % plus rapides, mais Pression +15."]},
		"sor": {"tunnel": ["Le tunnel", "Le mur est déjà creusé à moitié."], "fourgons": ["Les fourgons", "Le quai est prêt : l’eau et les rails sont posés."], "helico": ["L’hélicoptère", "Payé d’avance : il attend votre signal."]}}}
const ORDRE := {"petit": {"arr": "Comment on arrive", "man": "Comment on procède", "sor": "Comment on repart"}, "banque": {"arr": "Comment on arrive", "man": "Comment on procède", "sor": "Comment on repart"}}

var C: Dictionary
var essai := false   # essais automatiques : rien n'est enregistré
signal rang_gagne(n: int)
func _ready() -> void: C = neuve(); charger()
func neuve() -> Dictionary:
	var ni := {}; var co := {}; var ta := {}
	for k in AM: ni[k] = 0
	for f in FAM: co[f] = 1.0
	for k in TALENTS: ta[k] = 0
	return {"v": 1, "argent": 300, "stock": {}, "traces": {}, "niv": ni, "armes": ["p38"], "prises": [], "poche": "p38", "mods": {}, "conso": {"fumigene": 0, "brouilleur": 0, "explosif": 0},
		"xp": 0.0, "points": 0, "talents": ta, "exp": {}, "tenues": Tenues.DEBUT.duplicate(), "masques": Tenues.MDEBUT.duplicate(), "tenue": "", "masque": "", "der": ["", ""], "prologue": 0,
		"cible": "laverie", "plan": {"petit": {"arr": "client", "man": "menace", "sor": "pied"}, "banque": {"arr": "client", "man": "discret", "sor": "tunnel"}}, "equipe": {"perceur": "", "conducteur": "", "tireur": "", "guetteur": ""}, "prison": {}, "faits": {}, "vigi": {}, "etoiles": {}, "records": {},
		"cours": co, "nego": false, "jour": 1, "gagne": 0.0, "casses": 0, "rates": 0, "vu": {}, "ville": {}, "perso": {}, "hote_n": ""}
func charger() -> void:
	if not FileAccess.file_exists(F): return
	var f := FileAccess.open(F, FileAccess.READ); var d = f.get_var() if f else null
	if d is Dictionary and d.get("v", 0) == 1: C = reprendre(d)
static func _fond(a: Dictionary, b: Dictionary) -> Dictionary:   # complète une sauvegarde avec ce qui manque
	for k in b:
		if not a.has(k): a[k] = b[k]
		elif a[k] is Dictionary and b[k] is Dictionary and k in ["niv", "cours", "talents", "equipe", "conso"]: _fond(a[k], b[k])
	return a
func reprendre(d: Dictionary) -> Dictionary:
	var vieux: bool = not d.has("xp"); var n := _fond(d.duplicate(true), neuve())
	if vieux:   # partie d'avant la réputation : le rang correspond à ce qui a été fait
		n.prologue = 1; n.poche = "xd" if "xd" in n.armes else "p38"; var ar := clampi(1 + n.faits.size() * 2 + n.casses / 3, 0, 9); n.xp = float(ANCIENS[ar]); n.points = ar + n.faits.size()
		if n.niv.outils >= 2: n.niv.verre = 1
	if not d.has("perso"): n.xp = maxf(convertir(n.xp), 500.0 if n.casses > 0 else 0.0)   # et le bijoutier répond encore
	for k in n.niv.keys(): if AM.has(k): n.niv[k] = clampi(int(n.niv[k]), 0, AM[k].lv.size() - 1)
	n.stock = n.stock.duplicate(); for k in n.stock.keys(): if not OBJ.has(k): n.stock.erase(k)
	for m in n.equipe: if n.equipe[m] != "" and not GENS.has(n.equipe[m]): n.equipe[m] = ""
	return n
func garder() -> void:
	change.emit()
	Sauvegarde.garder()
func commencee() -> bool: return C.casses > 0 or C.rates > 0 or C.vu.size() > 0 or C.prologue > 0
## une carrière qui a déjà sa planque : la campagne du gang, les essais
func lancer() -> void: C.prologue = 1; C.points += 1; garder()
## le vrai début : on sort de prison avec un studio, une Twingo et 300 €. La planque s'achète plus tard.
func debut() -> void:
	C = neuve(); C.prologue = 1; C.points = 1; C.ville = Empire.neuf(); var V: Dictionary = C.ville; V.planque = false; V.heure = 8.6; V.chez = "b_studio"; V.biens.b_studio.a_moi = true; V.biens.b_studio.don = true; garder()
const STUDIO := 10000.0        # ce qu'on peut cacher sous le matelas, tant qu'on n'a pas la planque
func coffre() -> float: return val("coffre") if Empire.abri() else minf(val("coffre"), STUDIO)
func recommencer() -> void: C = neuve(); garder()

# ───── réputation, talents, expérience de l'équipe
static func rang_de(x: float) -> int:
	var r := 0
	for i in RANGS.size(): if x >= RANGS[i][1]: r = i
	return r
static func convertir(x: float) -> float:   # une réputation d'avant les paliers : on garde tous les accès déjà gagnés
	var r := 0
	for i in ANCIENS.size(): if x >= ANCIENS[i]: r = i
	var p: int = DEVIENT[r]; var debut := DEVIENT.find(p); var fin := DEVIENT.rfind(p); if p + 1 >= RANGS.size(): return float(RANGS[p][1])
	return RANGS[p][1] + (RANGS[p + 1][1] - RANGS[p][1]) * clampf((x - ANCIENS[debut]) / float(ANCIENS[fin + 1] - ANCIENS[debut]), 0, 0.95)
func rang() -> int: return rang_de(C.xp)
func palier() -> int: return maxi(rang(), Progression.palier())   # chez un ami, ses contacts servent aussi
func progres() -> float:   # avancement vers le rang suivant, de 0 à 1
	var r := rang(); return 1.0 if r + 1 >= RANGS.size() else (C.xp - RANGS[r][1]) / float(RANGS[r + 1][1] - RANGS[r][1])
func gagner(x: float) -> int:   # renvoie le nombre de rangs gagnés
	var a := rang(); C.xp += x; var n := rang() - a; C.points += n * 2
	if n > 0: rang_gagne.emit(rang())
	return n
func tal(k: String) -> int: return int(C.talents.get(k, 0))
func apprendre(k: String) -> bool:
	if C.points < 1 or tal(k) >= 4: return false
	C.points -= 1; C.talents[k] = tal(k) + 1; garder(); return true
func grade(id: String) -> int: return mini(5, int(C.exp.get(id, 0)))   # 0 à 5 galons
func qualite(id: String) -> float: return GENS[id].q * (1.0 + 0.07 * grade(id)) * (1.0 + val("salle")) if GENS.has(id) else 1.0
func prix_formation(id: String) -> float: return roundf((200.0 + GENS[id].avance * 1.6) * (1 + grade(id)) / 50.0) * 50.0 if grade(id) < 5 else -1.0
func former(id: String) -> bool:
	var p := prix_formation(id); if p < 0 or C.argent < p: return false
	C.argent -= p; C.exp[id] = grade(id) + 1; garder(); return true

# ───── armes et consommables
func mod(a: String) -> int: return int(C.mods.get(a, 0))
func prix_mod(a: String) -> float: return -1.0 if mod(a) >= 3 or a == "juxta" else roundf(maxf(600.0, ARSENAL[a][0]) * MODS[mod(a) + 1][1] / 50.0) * 50.0
func modifier(a: String) -> bool:
	var p := prix_mod(a); if p < 0 or C.argent < p: return false
	C.argent -= p; C.mods[a] = mod(a) + 1; garder(); return true
## l'arme telle qu'on la porte : chargeur, dispersion, recul et dégâts changent avec ses accessoires et ton sang-froid
func arme(a: String) -> Dictionary:
	var A: Dictionary = Donnees.ARMES[a].duplicate(); var m := mod(a)
	if m >= 1: A.mag = int(ceilf(A.mag * 1.35)); A.res = int(A.res * 1.25)
	if m >= 2: A.rec *= 0.72; A.spr *= 0.8
	if m >= 3: A.dmg *= 1.2; A.rel *= 0.85
	A.rec *= 1.0 - 0.14 * tal("sang"); A.spr *= 1.0 - 0.08 * tal("sang"); return A
func acheter_conso(k: String) -> bool:
	if C.conso[k] >= CONSO[k].max or C.argent < CONSO[k].prix: return false
	C.argent -= CONSO[k].prix; C.conso[k] += 1; garder(); return true

## tenues et masques : on achète une fois, on choisit autant qu'on veut
func habiller(q: String, k: String) -> bool:
	var L: Array = C[q + "s"]; var T: Dictionary = (Tenues.TENUES if q == "tenue" else Tenues.MASQUES)[k]
	if not k in L:
		if C.argent < T.prix: return false
		C.argent -= T.prix; L.append(k)
	C[q] = k; garder(); return true
## ce qu'un rang ouvre : lieux, gens, armes, objets
static func ouvre(r: int) -> Array:
	var o: Array = Progression.PALIERS[r].ouvre.duplicate()
	for k in LIEUX: if LIEUX[k].rang == r and r > 0 and not LIEUX[k].get("bientot", false): o.append(LIEUX[k].n)
	for k in GENS: if GENS[k].rang == r: o.append("%s (%s)" % [GENS[k].n, METIERS[GENS[k].m][0].to_lower()])
	return o

# ───── petits outils
static func eur(x: float) -> String:
	var n := int(absf(roundf(x))); var s := str(n); var r := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: r += " "
		r += s[i]
	return ("−" if x < 0 and n else "") + r + " €"
static func gros(x: float) -> String:   # montant court : 12 500 €, 1,25 M€
	return "%s M€" % str(snappedf(x / 1e6, 0.01)).trim_suffix(".0").replace(".", ",") if absf(x) >= 1e6 else eur(x)
func niv(k: String) -> int: return int(C.niv[k])
func val(k: String) -> float: return float(AM[k].lv[niv(k)][1])
func prix(k: String) -> float: return float(AM[k].lv[niv(k) + 1][0]) if niv(k) + 1 < AM[k].lv.size() else -1.0
func ameliorer(k: String) -> bool:
	var p := prix(k)
	if p < 0 or not Empire.payer(p, false, "sale"): return false
	C.niv[k] += 1; garder(); return true
func acheter(a: String) -> bool:
	if a in C.armes or C.argent < ARSENAL[a][0]: return false
	C.argent -= ARSENAL[a][0]; C.armes.append(a); if a in POCHE: C.poche = a
	else: prendre(a)
	garder(); return true
func prendre(a: String) -> void:   # deux armes longues au plus, et une de poche
	if a in POCHE: C.poche = a
	elif a in C.prises: C.prises.erase(a)
	else: C.prises.push_front(a); C.prises.resize(mini(2, C.prises.size()))
	garder()
static func bijou(k: String) -> bool: return OBJ[k].f in BIJOUX
func pieces() -> int:
	var n := 0
	for k in C.stock: if bijou(k): n += int(C.stock[k])
	return n
func cote(k: String) -> float: return float(OBJ[k].v) if OBJ[k].has("d") else OBJ[k].v * C.cours[OBJ[k].f] * (1.0 + val("contacts") + 0.05 * tal("bagout") + (0.10 if OBJ[k].f in BIJOUX and "acheteur" in Empire.V().tuyaux else 0.0))
func valeur(f := "") -> float:   # ce que rapporterait la vente d'une famille (ou de tout)
	var s := 0.0
	for k in C.stock: if f == "" or OBJ[k].f == f: s += C.stock[k] * revente(k)
	return s
func combien(f: String) -> int:
	var n := 0
	for k in C.stock: if OBJ[k].f == f: n += int(C.stock[k])
	return n
func marchandises() -> int:
	var n := 0
	for f in ACHETEURS.odette: n += combien(f)
	return n
func place() -> float: return maxf(0, coffre() - C.argent)

## vendre une famille : l'argent entre dans le coffre, jamais plus que sa capacité (on garde le reste des pièces)
## ce qui vient d'une bijouterie ou d'une grande maison est signalé : numéros gravés, photos. 35 % de moins tant que ça chauffe.
const TRACE_JOURS := 5
const DECOTE := 0.35
func tracer(k: String, n: int) -> void:
	if n > 0 and bijou(k): C.traces[k] = [recherches(k) + n, int(Empire.V().jour) + TRACE_JOURS]
func recherches(k: String) -> int:   # combien, dans la réserve, sont encore cherchés par la police
	var t = C.traces.get(k); return mini(int(t[0]), int(C.stock.get(k, 0))) if t and Empire.V().jour < int(t[1]) else 0
func signales() -> int:
	var n := 0
	for k in C.traces: n += recherches(k)
	return n
func revente(k: String) -> float: return (1.10 if k in ["mobile", "tablette"] and Societes.a("c_tel") else 1.0) * cote(k) * (1.0 - DECOTE * recherches(k) / maxf(1.0, C.stock.get(k, 0)))
func prix_demonter() -> float:
	var s := 0.0
	for k in C.traces: s += recherches(k) * cote(k)
	return roundf(s * 0.12)
func demonter() -> bool:   # l'atelier d'Anselme : pierres desserties, or fondu, numéros effacés
	var x := prix_demonter(); if signales() == 0 or C.argent < x: return false
	C.argent -= x; C.traces = {}; garder(); return true
func vendable(f: String) -> bool: return not f in BIJOUX or palier() >= Progression.ACCES.receleur   # le receleur ne parle pas aux inconnus
func vendre(f: String) -> Dictionary:
	var t := 0.0; var n := 0; if not vendable(f): return {"n": 0, "t": 0.0, "reste": combien(f)}
	for k in C.stock.keys():
		if OBJ[k].f != f: continue
		var ch := recherches(k); var c := revente(k); var peut := mini(int(C.stock[k]), int(floorf((place() - t) / c)) if c > 0 else 0)
		if peut <= 0: continue
		t += peut * c; n += peut; C.stock[k] -= peut
		if ch:
			Empire.chauffer(Ville.quartier_de("planque"), minf(12.0, 2.0 * mini(ch, peut)))   # un numéro finit toujours par ressortir
			C.traces[k][0] = mini(ch, int(C.stock[k])); if C.traces[k][0] <= 0: C.traces.erase(k)
		if C.stock[k] <= 0: C.stock.erase(k)
	t = roundf(t); C.argent += t; C.gagne += t; garder(); return {"n": n, "t": t, "reste": combien(f)}
func negocier(qui: String) -> bool:   # une seule tentative par coup de fil : +12 % ou −8 %
	if C.nego: return false
	C.nego = true; var ok := randf() < 0.5 + 0.08 * tal("bagout")
	for f in ACHETEURS[qui]: C.cours[f] = clampf(C.cours[f] * (1.12 if ok else 0.92), 0.6, 1.6)
	garder(); return ok

# ───── l'équipe
func membre(m: String) -> Dictionary: var id: String = C.equipe[m]; return GENS[id] if id else {}
func engages() -> Array: return C.equipe.values().filter(func(i): return i != "")
func dispo(id: String) -> bool: return palier() >= GENS[id].rang
func engager(id: String) -> void:
	var m: String = GENS[id].m; C.equipe[m] = "" if C.equipe[m] == id else id
	if m == "conducteur" and C.equipe[m] == "" and C.plan.petit.sor == "chauffeur": C.plan.petit.sor = "voiture"
	garder()
func part() -> int:
	var n := 0
	for i in engages(): n += int(GENS[i].part)
	return mini(60, 30 + n / 2) if C.cible == "banque" else n   # à la banque, toute la Troupe a sa part
func avance() -> float:
	var n: float = LIEUX[C.cible].get("prep", 0)
	for i in engages(): n += roundf(GENS[i].avance * (1.0 - 0.06 * tal("bagout")))
	return n
func caution(id: String) -> float: return GENS[id].avance * 3.0 + 800.0
func liberer(id: String) -> bool:
	if C.argent < caution(id): return false
	C.argent -= caution(id); C.prison.erase(id); garder(); return true

# ───── le plan
func genre(l := "") -> String: return "banque" if (l if l else C.cible) == "banque" else "petit"
func choix(k: String) -> String: return C.plan[genre()][k]
func choisir(k: String, v: String) -> bool:
	if k == "sor" and v == "chauffeur" and C.equipe.conducteur == "": return false
	C.plan[genre()][k] = v; garder(); return true
func vigi(l: String) -> int: return int(C.vigi.get(l, 0))
func manque() -> String:   # pourquoi on ne peut pas partir
	var l: Dictionary = LIEUX[C.cible]
	if l.get("bientot", false): return "Ce lieu n’est pas encore prêt"
	if rang() < l.rang: return "Palier %d du gang nécessaire : « %s »" % [l.rang + 1, RANGS[l.rang][0]]
	var n := engages().filter(func(i): return GENS[i].m != "guetteur").size()
	if n < l.equipe: return "Il faut engager %s" % ("au moins un équipier" if l.equipe == 1 else "un perceur, un conducteur et un tireur")
	if C.cible == "banque" and int(C.etoiles.get("bijouterie", 0)) < 1: return "Réussis d’abord la bijouterie"
	if C.argent < avance(): return "Il manque %s pour préparer le coup" % eur(avance() - C.argent)
	return ""
func partir() -> void:
	C.argent -= avance(); garder()   # le badge volé sert une fois, voir options()
## tout ce que le casse doit savoir de la planque
func options() -> Dictionary:
	var p: Dictionary = C.plan[genre()]
	return {"riv": Rivaux.butin(Rivaux.du_lieu(C.cible)) if Rivaux.est(C.cible) else {}, "gros": Grand.total_de(C.cible), "enig": Enigme.de(C.cible) if Grand.G.has(C.cible) else {}, "fr": Enigme.fr(C.cible).duplicate(), "acc": Enigme.obtenu(C.cible), "tour": int(C.casses), "lieu": C.cible, "arr": p.arr, "man": p.man, "sor": p.sor, "equipe": C.equipe.duplicate(), "niv": C.niv.duplicate(), "tal": C.talents.duplicate(), "vigi": vigi(C.cible), "fait": int(C.faits.get(C.cible, 0)), "diff": Reglages.v.diff, "court": false, "hack": Progression.acces("hacker"), "badge": Empire.V().badges > 0, "chaud": Empire.chaleur(Ville.quartier_de(C.cible)) / 100.0, "look": Tenues.tirer(C), "rep": Operation.prepare("repere", C.cible), "mat": Operation.prepare("materiel", C.cible), "imp": int(C.casses) > 0}

# ───── retour de braquage
## res = {lieu, ok, cash, objets:{k:n}, etoiles, pris:[ids], bruit, video, reste}
func encaisser(res: Dictionary) -> Dictionary:
	if Reseau.role != "invite" and Ville.quartier_de(res.lieu): Empire.chauffer(Ville.quartier_de(res.lieu), 12.0 if res.get("propre", false) else (30.0 if res.get("bruit", false) else 20.0))
	var B := {"lieu": res.lieu, "ok": res.ok, "why": res.get("why", ""), "brut": 0.0, "part": 0, "cash": 0.0, "objets": {}, "perdu": 0.0, "brade": 0.0, "caution": 0.0, "etoiles": int(res.get("etoiles", 0)), "nouv": 0, "bonus": 0.0, "pris": res.get("pris", []), "notes": res.get("notes", []), "xp": 0.0, "rangs": 0, "points": 0, "promus": []}
	var l: String = res.lieu; C.jour += 1; C.nego = false; if not res.get("propre", false) and Ville.LIEUX.has(l) and Reseau.role != "invite": Empire.V().scene = l   # la police reste devant quelques heures (Signaux)
	for f in C.cours: C.cours[f] = clampf(C.cours[f] + randf_range(-0.16, 0.16) + (1.0 - C.cours[f]) * 0.35, 0.72, 1.35)
	for id in C.prison.keys(): C.prison[id] -= 1; if C.prison[id] <= 0: C.prison.erase(id)
	for id in B.pris: C.prison[id] = 3; for m in C.equipe: if C.equipe[m] == id: C.equipe[m] = ""
	if C.equipe.conducteur == "" and C.plan.petit.sor == "chauffeur": C.plan.petit.sor = "voiture"
	for k in C.vigi: if k != l: C.vigi[k] = maxi(0, C.vigi[k] - 1)
	B.arrete = res.get("arrete", true)
	if not res.ok and not B.arrete: garder(); return B
	Grand.jouee(l)      # réussi ou pris : la prochaine fois, ce sera une autre somme et un autre code
	if not res.ok:
		B.caution = roundf(clampf(C.argent * 0.12, minf(C.argent, 150), 400000)); C.argent -= B.caution; C.rates += 1; C.vigi[l] = mini(4, vigi(l) + 1); garder(); return B
	var p := part() if not res.has("part") else int(res.part); B.part = p; var g := 1.0 - p / 100.0; B.brut = res.cash
	for k in res.objets: B.brut += res.objets[k] * cote(k)
	var cash := roundf(res.cash * g); B.cash = cash; var e := int(C.etoiles.get(l, 0))
	if B.etoiles > e: B.nouv = B.etoiles - e; C.etoiles[l] = B.etoiles; B.bonus = roundf(B.nouv * LIEUX[l].seuils * 0.15); cash += B.bonus
	var dedans := minf(cash, place()); var trop := cash - dedans; B.brade = trop - roundf(trop * 0.5); C.argent += cash - B.brade; C.gagne += cash - B.brade
	var libre := int(val("ecrins")) - pieces(); var L: Array = res.objets.keys(); L.sort_custom(func(a, b): return OBJ[a].v > OBJ[b].v); B.trop = 0
	B.reserve = 0.0
	for k in L.duplicate():
		if not OBJ[k].has("d"): continue
		L.erase(k); var q: float = float(res.objets[k]) * OBJ[k].d[1] * g; var pl: float = maxf(0.0, Empire.RESERVE[Empire.V().reserve][1] - Empire.total(Empire.V().drogue)); var mis := minf(q, pl)      # ce qui ne rentre pas dans la réserve part à moitié prix, tout de suite
		Empire.melanger(Empire.V().drogue, OBJ[k].d[0], mis, 0.55); B.reserve += mis; B.objets[k] = int(res.objets[k]); var x := roundf((q - mis) * Empire.DROGUES[OBJ[k].d[0]].gros * 0.5); x = minf(x, place()); C.argent += x; C.gagne += x
	for k in L:
		var n := int(res.objets[k]); var garde := n - int(floorf(n * p / 100.0 + randf())) if p else n
		if bijou(k):
			var peut := mini(garde, maxi(0, libre)); B.trop += garde - peut; B.perdu += (garde - peut) * cote(k); garde = peut; libre -= peut
		if garde > 0: C.stock[k] = int(C.stock.get(k, 0)) + garde; B.objets[k] = garde; if l in ["bijouterie", "banque", "galerie", "yacht", "preteur", "agence", "boreale", "delorme", "souveraine", "casinof", "raffinerie"]: tracer(k, garde)
	var nf := int(C.faits.get(l, 0)); var r0 := rang(); if nf == 0: C.points += 1; B.points = 1
	if Reseau.role != "invite": B.xp = Progression.gang(Progression.braquage(LIEUX[l].rang, B.etoiles, nf == 0)); B.rangs = rang() - r0; B.points += B.rangs * 2   # chez un ami, c'est son gang qui monte
	if not res.get("ami", false): for id in engages(): if not id in B.pris and grade(id) < 5 and randf() < 0.45: C.exp[id] = grade(id) + 1; B.promus.append(id)
	Empire.dossier(2.0 + 3.0 * LIEUX[l].rang, "Le braquage : " + str(LIEUX[l].n)); C.faits[l] = nf + 1; C.casses += 1; if res.has("meilleur") and res.meilleur is String and not res.get("ami", false): Defis.gagne(res.meilleur)
	Antenne.casse(l, res, int(LIEUX[l].rang)); C.records[l] = maxf(C.records.get(l, 0.0), B.brut); C.vigi[l] = mini(4, vigi(l) + (0 if res.get("propre", false) else (2 if res.get("bruit", false) else 1)))
	garder(); return B
