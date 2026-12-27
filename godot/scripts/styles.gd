class_name Styles extends RefCounted
## Les intérieurs tout faits des logements : six par logement, choisis en un clic, plus quelques retouches pour ceux qui veulent. Rien ici ne se voit : les matières sont lues par Logis, les grosses pièces (aquarium, piste…) sont dans Ecrin.
## L'état est dans Immo.B(logement) : « style », « mil » (ce qui trône au milieu), « ret » (les retouches), « vote » (à plusieurs, on choisit ensemble).
## Une matière : [texture, couleur, échelle, rugosité, métal]
const S := {
	"signature": {"n": "Signature", "d": "Le meilleur de ce que ce logement sait être, sans rien changer à son âme.", "part": 0.20},
	"cosy": {"n": "Nordique", "d": "Bois clair, laine, plantes. On y dort bien.", "part": 0.10, "mur": ["platre", "f1ece2", 0.3, 0.85], "sol": ["parquet_clair", "fbf0dc", 0.45, 0.45], "bois": ["bois_clair", "f2dcb8", 0.6, 0.5], "facade": ["", "efece4", 1, 0.4], "plan": ["bois_clair", "e0bd90", 0.5, 0.4], "tissu": ["rideau", "e8dece", 0.8, 1.0], "cuir": ["rideau", "cfc5b4", 0.7, 1.0], "acc": ["", "26262a", 1, 0.4], "lum": "ffdcb2", "tapis": "efe8da", "fond": "lattes", "plantes": 4},
	"boheme": {"n": "Bohème", "d": "Terre cuite, velours, des plantes partout et des tapis les uns sur les autres.", "part": 0.12, "mur": ["platre", "cf9672", 0.35, 0.9], "sol": ["tomettes", "e0b090", 0.45, 0.6], "bois": ["bois", "8f5e38", 0.6, 0.5], "facade": ["", "3d5747", 1, 0.45], "plan": ["bois", "b07a48", 0.5, 0.4], "tissu": ["rideau", "b8512e", 0.8, 1.0], "cuir": ["rideau", "9a4a26", 0.6, 0.9], "acc": ["laiton", "f2cc80", 0.6, 0.34, 0.65], "lum": "ffc88e", "tapis": "ffffff", "motif": true, "plantes": 7},
	"gamer": {"n": "Néon", "d": "Noir mat, bandes lumineuses, grand écran et musique. La nuit ne finit jamais.", "part": 0.16, "mur": ["platre", "23252f", 0.35, 0.8], "sol": ["beton_sol", "3a3c46", 0.35, 0.22], "bois": ["", "17181d", 1, 0.4], "facade": ["", "121318", 1, 0.25], "plan": ["marbre_noir", "d0d0dc", 0.5, 0.15], "tissu": ["rideau", "1c1c26", 0.8, 1.0], "cuir": ["cuir", "20212a", 0.9, 0.45], "acc": ["", "c8ccd6", 1, 0.25, 0.9], "lum": "c2b0ff", "tapis": "2c2c3a", "led": ["ff2aa8", "22c8ff"], "fond": "neon", "plantes": 1},
	"indus": {"n": "Atelier", "d": "Brique, acier noir et cuir usé. Ça sent le café et l’huile de moteur.", "part": 0.12, "mur": ["brique", "efd8cc", 0.42, 0.9], "sol": ["beton_sol", "c2c0bc", 0.3, 0.4], "bois": ["bois", "7a5234", 0.6, 0.5], "facade": ["", "1b1c1f", 1, 0.4], "plan": ["bois", "8c6040", 0.5, 0.4], "tissu": ["rideau", "48484c", 0.8, 1.0], "cuir": ["cuir", "74401f", 0.9, 0.45], "acc": ["", "1a1a1c", 1, 0.45, 0.4], "lum": "ffc98a", "tapis": "9a948c", "fond": "etageres", "plantes": 2},
	"jap": {"n": "Maison de thé", "d": "Panneaux de papier, bois sombre, table basse. Personne ne parle fort ici.", "part": 0.16, "mur": ["platre", "efe6d2", 0.35, 0.9], "sol": ["parquet_clair", "d8bd92", 0.45, 0.5], "bois": ["bois", "5f4029", 0.6, 0.5], "facade": ["bois_clair", "d8b98c", 0.5, 0.5], "plan": ["marbre_noir", "c8c8c8", 0.5, 0.25], "tissu": ["rideau", "f0e8d8", 0.8, 1.0], "cuir": ["rideau", "7d8570", 0.7, 1.0], "acc": ["", "20180f", 1, 0.5], "lum": "ffd9a4", "tapis": "c9b58c", "fond": "papier", "plantes": 2},
	"noir": {"n": "Noir profond", "d": "Marbre noir, laiton et lumière cachée. Discret comme une menace.", "part": 0.24, "mur": ["platre", "34363b", 0.3, 0.75], "sol": ["marbre_noir", "b4b4bc", 0.35, 0.12], "bois": ["bois", "3a281c", 0.6, 0.35], "facade": ["", "0e0f11", 1, 0.16], "plan": ["marbre_noir", "e0e0e0", 0.5, 0.12], "tissu": ["rideau", "30323a", 0.8, 1.0], "cuir": ["cuir", "26231f", 0.9, 0.4], "acc": ["laiton", "f2cc80", 0.6, 0.3, 0.65], "lum": "ffcc98", "tapis": "55555c", "led": ["ffa860", "ffa860"], "fond": "marbre", "plantes": 1},
	"chic": {"n": "Grand hôtel", "d": "Velours vert, moulures, damier et dorures. On s’attend à voir passer un maître d’hôtel.", "part": 0.28, "mur": ["platre", "2f5446", 0.35, 0.8], "sol": ["damier", "e8e4da", 0.5, 0.2], "bois": ["boiserie", "7a4c30", 0.5, 0.35], "facade": ["", "17382d", 1, 0.3], "plan": ["marbre", "f0ece4", 0.5, 0.14], "tissu": ["rideau", "6a1622", 0.8, 0.9], "cuir": ["rideau", "1f5a48", 0.7, 0.75], "acc": ["laiton", "f6cf80", 0.6, 0.28, 0.65], "lum": "ffce9a", "tapis": "ffffff", "motif": true, "fond": "miroirs", "plantes": 2, "moulures": true},
	"or": {"n": "Tout en or", "d": "Du marbre, du doré, encore du doré. Aucun goût, énormément de moyens.", "part": 0.42, "mur": ["marbre_mur", "f6eee0", 0.35, 0.25], "sol": ["marbre", "f4ead8", 0.35, 0.10], "bois": ["laiton", "f6d080", 0.5, 0.32, 0.55], "facade": ["laiton", "f2ca78", 0.4, 0.34, 0.5], "plan": ["marbre_noir", "f0f0f0", 0.5, 0.12], "tissu": ["rideau", "8a1220", 0.8, 0.8], "cuir": ["", "f2e8d4", 1, 0.45], "acc": ["laiton", "ffd986", 0.6, 0.26, 0.6], "lum": "ffdca0", "tapis": "e8c0a0", "led": ["ffc050", "ffc050"], "fond": "or", "plantes": 1, "moulures": true, "mil": "statue"},
	"jungle": {"n": "Jungle", "d": "Un mur de feuilles, un bassin, des arbres. Dehors c’est la ville, ici c’est l’Amazonie.", "part": 0.28, "mur": ["platre", "4a6350", 0.35, 0.9], "sol": ["parquet_clair", "c8a67c", 0.45, 0.45], "bois": ["bois_clair", "b98f62", 0.6, 0.5], "facade": ["", "263d30", 1, 0.45], "plan": ["bois_clair", "c89c6a", 0.5, 0.4], "tissu": ["rideau", "5c7a50", 0.8, 1.0], "cuir": ["rideau", "cdbf9c", 0.7, 1.0], "acc": ["laiton", "e2bd74", 0.6, 0.34, 0.65], "lum": "ffe4b8", "tapis": "b8a884", "fond": "vegetal", "plantes": 9, "mil": "jungle"},
	"aqua": {"n": "Fond de mer", "d": "Un aquarium de quatre mètres au milieu du salon, et la lumière bleue qui danse sur les murs.", "part": 0.40, "mur": ["platre", "2a5468", 0.3, 0.7], "sol": ["marbre", "dce8ec", 0.35, 0.10], "bois": ["bois", "4c5a60", 0.6, 0.4], "facade": ["", "0f2a38", 1, 0.2], "plan": ["marbre", "e8f0f2", 0.5, 0.12], "tissu": ["rideau", "3f7f96", 0.8, 0.9], "cuir": ["", "dfe9ec", 1, 0.5], "acc": ["", "d4dce0", 1, 0.2, 0.95], "lum": "cfe6ff", "tapis": "7fa6b4", "led": ["28b0ff", "28f0e0"], "fond": "marbre", "plantes": 2, "mil": "aqua"},
	"expo": {"n": "Salle d’exposition", "d": "Ta plus belle voiture garée dans le salon, sous les projecteurs.", "part": 0.38, "mur": ["platre", "4a4d52", 0.3, 0.7], "sol": ["beton_sol", "b0b2b6", 0.25, 0.14], "bois": ["", "1c1d20", 1, 0.35], "facade": ["", "16171a", 1, 0.2], "plan": ["marbre_noir", "e0e0e0", 0.5, 0.12], "tissu": ["rideau", "3a3c42", 0.8, 1.0], "cuir": ["cuir", "9a1512", 0.9, 0.38], "acc": ["", "d0d4d8", 1, 0.18, 0.95], "lum": "fff0dc", "tapis": "3c3d42", "led": ["e8f2ff", "ff3020"], "fond": "lattes", "plantes": 1, "mil": "auto"},
	"boite": {"n": "Boîte privée", "d": "Une piste lumineuse, des platines, une boule à facettes. Le voisin du dessous a déménagé.", "part": 0.38, "mur": ["platre", "231b32", 0.35, 0.75], "sol": ["marbre_noir", "9a94b0", 0.35, 0.12], "bois": ["", "15121d", 1, 0.3], "facade": ["", "120f1a", 1, 0.2], "plan": ["marbre_noir", "d8d0f0", 0.5, 0.12], "tissu": ["rideau", "3a1c5c", 0.8, 0.9], "cuir": ["cuir", "45195e", 0.9, 0.4], "acc": ["", "d8d4e4", 1, 0.16, 0.95], "lum": "d6b8ff", "tapis": "2e2440", "led": ["ff1f9a", "6a34ff"], "fond": "neon", "plantes": 0, "mil": "piste"},
	"casino": {"n": "Petit casino", "d": "Tes machines à sous, ta table, ton tapis rouge. Et la maison gagne toujours : c’est toi, la maison.", "part": 0.38, "mur": ["platre", "6a1620", 0.35, 0.8], "sol": ["moquette", "8a1a24", 0.5, 1.0], "bois": ["boiserie", "6e4028", 0.5, 0.35], "facade": ["", "2a120e", 1, 0.3], "plan": ["marbre_noir", "f0e4e0", 0.5, 0.12], "tissu": ["rideau", "7a1018", 0.8, 0.9], "cuir": ["cuir", "4a1512", 0.9, 0.4], "acc": ["laiton", "f6cf80", 0.6, 0.28, 0.65], "lum": "ffc890", "tapis": "ffffff", "motif": true, "led": ["ffb040", "ff4050"], "fond": "miroirs", "plantes": 1, "moulures": true, "mil": "casino"}}
## les six de chaque logement, du plus simple au plus fou
const CHOIX := {"b_studio": ["cosy", "boheme", "indus", "gamer", "jap", "signature"], "b_deux": ["cosy", "boheme", "jap", "gamer", "signature", "noir"], "b_loft": ["cosy", "gamer", "signature", "jungle", "expo", "boite"],
	"b_bourg": ["boheme", "signature", "noir", "chic", "casino", "or"], "b_villa": ["cosy", "signature", "jungle", "expo", "aqua", "or"], "b_pent": ["signature", "noir", "aqua", "expo", "boite", "or"]}
## ce qu'on met au milieu des grandes pièces
const MIL := {"": ["Rien, de la place", 0], "sport": ["Sac de frappe et haltères", 2500], "billard": ["Un billard", 6000], "bar": ["Un bar et ses bouteilles", 9000], "statue": ["Un cheval en or", 25000], "jungle": ["Un jardin et son bassin", 18000], "jacuzzi": ["Un jacuzzi", 22000], "casino": ["Deux machines à sous et une table", 40000], "piste": ["Une piste de danse", 45000], "auto": ["Ta plus belle voiture", 35000], "aqua": ["Un aquarium géant", 60000]}
const DEF := {"b_loft": "sport", "b_villa": "billard", "b_pent": "billard"}   # au milieu, quand le style ne dit rien
## les retouches : ce qu'on change d'un clic, sans refaire le reste
const RET := {
	"mur": ["Les murs", [["Blanc", ["platre", "f0eee8", 0.3, 0.85]], ["Sable", ["platre", "d8c09a", 0.35, 0.9]], ["Bleu nuit", ["platre", "223650", 0.35, 0.8]], ["Vert sapin", ["platre", "28483a", 0.35, 0.8]], ["Bordeaux", ["platre", "641a26", 0.35, 0.8]], ["Brique", ["brique", "f0dcd0", 0.42, 0.9]], ["Noir", ["platre", "26272b", 0.3, 0.75]]]],
	"sol": ["Le sol", [["Parquet clair", ["parquet_clair", "fbf0dc", 0.45, 0.4]], ["Parquet foncé", ["parquet", "8a6446", 0.45, 0.35]], ["Marbre blanc", ["marbre", "f0ece6", 0.35, 0.12]], ["Marbre noir", ["marbre_noir", "b8b8c0", 0.35, 0.12]], ["Damier", ["damier", "ece8e0", 0.5, 0.2]], ["Béton ciré", ["beton_sol", "b8b8ba", 0.28, 0.2]], ["Moquette rouge", ["moquette", "8a1a24", 0.5, 1.0]]]],
	"cuir": ["Le canapé", [["Cuir noir", ["cuir", "24221f", 0.9, 0.4]], ["Cuir fauve", ["cuir", "8a4a22", 0.9, 0.42]], ["Blanc", ["", "eee8dc", 1, 0.5]], ["Velours vert", ["rideau", "1f5a48", 0.7, 0.75]], ["Velours bleu", ["rideau", "24427e", 0.7, 0.75]], ["Rouge", ["cuir", "9a1512", 0.9, 0.38]], ["Rose", ["rideau", "d07a94", 0.7, 0.8]]]],
	"lum": ["La lumière", [["Chaude", "ffc890"], ["Douce", "ffe2c0"], ["Blanche", "f4f4ff"], ["Bleue", "7ab4ff"], ["Rose", "ff80c0"], ["Violette", "b080ff"], ["Rouge", "ff5a48"]]]}
const PRET := 0.01             # une retouche, en part du prix du logement
const ATTENTE := 45.0          # à plusieurs : sans un « non » au bout de ce temps, c'est oui

static func de(k: String) -> String: var s: String = str(Immo.B(k).get("style", "")); return s if S.has(s) else ""
static func nom(k: String) -> String: return S[de(k)].n if de(k) else Immo.DECO[Immo.deco(k)][0]
static func prix(k: String, s: String) -> float: return roundf(Immo.BIENS[k].prix * S[s].part) if s else 0.0
static func milieu(k: String, b: Dictionary = {}) -> String:   # ce qui trône au milieu, si la pièce est assez grande
	if Logis.PLANS[k].W < 9: return ""
	if b.is_empty(): b = Immo.B(k)
	var m = b.get("mil", null); if m != null and MIL.has(str(m)): return str(m)
	var s := str(b.get("style", "")); return S[s].get("mil", DEF.get(k, "")) if S.has(s) else (DEF.get(k, "") if int(b.get("deco", 0)) else "")
static func prix_mil(m: String) -> float: return float(MIL[m][1])
static func retouche(k: String, q: String) -> int: return int((Immo.B(k).get("ret", {}) as Dictionary).get(q, -1))
static func prix_ret(k: String) -> float: return maxf(120.0, roundf(Immo.BIENS[k].prix * PRET))
static func poser(k: String, s: String) -> void: var b := Immo.B(k); b.style = s; b.deco = 2 if s else 0; b.erase("mil"); b.ret = {}
static func refaire(k: String, s: String) -> bool:
	if not Immo.B(k).a_moi or not S.has(s) or s == de(k) or not Empire.payer(prix(k, s), true): return false
	poser(k, s); Campagne.garder(); return true
static func placer(k: String, m: String) -> bool:
	if not Immo.B(k).a_moi or not MIL.has(m) or m == milieu(k) or Logis.PLANS[k].W < 9 or not Empire.payer(prix_mil(m), true): return false
	Immo.B(k).mil = m; Campagne.garder(); return true
static func retoucher(k: String, q: String, i: int) -> bool:
	if not Immo.B(k).a_moi or not RET.has(q) or i < 0 or i >= RET[q][1].size() or retouche(k, q) == i or not Empire.payer(prix_ret(k), true): return false
	var b := Immo.B(k); if not b.get("ret") is Dictionary: b.ret = {}
	b.ret[q] = i; if b.deco < 1: b.deco = 1
	Campagne.garder(); return true

# ───── à plusieurs, on choisit ensemble : l'un propose, les autres disent oui ou non
static func vote(k: String) -> Dictionary: var x = Immo.B(k).get("vote"); return x if x is Dictionary else {}
static func proposer(k: String, quoi: String, s: String, qui: int, n: int, nom_: String) -> bool:
	if vote(k) or Immo.B(k).a_moi == (quoi in ["achat", "credit"]) or not Empire.peut(cout(k, quoi, s)): return false
	Immo.B(k).vote = {"quoi": quoi, "s": s, "par": qui, "nom": nom_, "n": n, "v": {str(qui): 1}}; return true
static func cout(k: String, quoi: String, s: String) -> float: return prix_mil(s) if quoi == "mil" else (prix(k, s) if quoi == "style" else (Immo.apport(k, s) if quoi == "credit" else BIEN_(k) + prix(k, s)))
static func BIEN_(k: String) -> float: return float(Immo.BIENS[k].prix)
static func voter(k: String, qui: int, oui: bool) -> void: var x := vote(k); if x: x.v[str(qui)] = 1 if oui else -1
## 1 : c'est oui, -1 : c'est non, 0 : on attend encore
static func compte(x: Dictionary, t: float) -> int:
	var o: int = x.v.values().count(1); var non: int = x.v.size() - o
	var n := maxi(1, int(x.n)); if o * 2 > n: return 1
	if non * 2 >= n: return -1
	return (1 if o > non else -1) if t > ATTENTE or o + non >= n else 0
static func conclure(k: String, oui: bool) -> bool: var x := vote(k); Immo.B(k).erase("vote"); return oui and x and (refaire(k, x.s) if x.quoi == "style" else (placer(k, x.s) if x.quoi == "mil" else Immo.acheter(k, x.quoi == "credit", x.s)))
static func intitule(x: Dictionary) -> String:
	if x.quoi in ["achat", "credit"]: return "d’acheter ce logement, intérieur « %s »" % (S[x.s].n if S.has(x.s) else "dans son jus")
	return "l’intérieur « %s »" % S[x.s].n if x.quoi == "style" and S.has(x.s) else str(MIL.get(x.s, ["autre chose"])[0]).to_lower()
