class_name Trottoir extends Node
## Les rencontres de la nuit : des adultes qui travaillent pour eux-mêmes, sur quelques trottoirs. On parle, on se met d'accord ou pas.
## La suite n'est jamais montrée ni jouée : l'écran passe au noir, on revient après. Chacun peut refuser. Menu : MenuVille._trottoir.
## Ce qu'ils pensent de toi, V.trottoir : {clé: {x: -100 à 100, vu: jour, fois}}. Propre à chaque joueur.
const GENS := {   # nom, âge, modèle, îlot (colonne, rang), décalage sur le trottoir, caractère
	"lea": ["Léa", 29, "Female_Adult_04", [22, 11], -14.0, "« Bonsoir toi. Tu cherches ton chemin, ou de la compagnie ? »"],
	"sonia": ["Sonia", 36, "Business_Female_02", [23, 12], 12.0, "« Je te préviens, je n’ai pas toute la nuit. Dis-moi. »"],
	"dany": ["Dany", 31, "Male_Adult_05", [21, 12], -10.0, "« Salut. T’as pas l’air d’ici. Qu’est-ce que je peux faire pour toi ? »"],
	"carla": ["Carla", 42, "Business_Female_04", [22, 13], 14.0, "« Vingt ans que je connais cette rue. On ne me la fait pas, à moi. »"],
	"nina": ["Nina", 33, "Female_Adult_09", [8, 12], 8.0, "« Fais doucement, il y a du monde qui regarde. »"],
	"marco": ["Marco", 38, "Male_Adult_13", [9, 9], -12.0, "« Bonne soirée ? Moi, elle commence. »"]}
const PRIX := {"moment": 90.0, "nuit": 350.0, "parler": 40.0}
const HEURES := [21.0, 5.0]
const LOIN := 110.0
var jv: JeuVille
var la := {}                   # clé -> Perso
var _t := 0.0
var de := -1.0                 # pour les essais : le tirage au sort imposé

func _init(v: JeuVille) -> void: jv = v; name = "Trottoir"
func S() -> Dictionary: return jv.V.get_or_add("trottoir", {})
func avis(k: String) -> Dictionary: return S().get_or_add(k, {"x": 0.0, "vu": -1, "fois": 0})
func sort() -> float: return de if de >= 0 else randf()
static func ouvert(h: float) -> bool: return h >= HEURES[0] or h < HEURES[1]
func soiree() -> int: return int(jv.V.jour) - (1 if jv.V.heure < 12.0 else 0)   # après minuit, c'est encore le même soir
static func place(k: String) -> Vector3:
	var g: Array = GENS[k]; var c := Ville.centre(g[3][0], g[3][1]); var p := c + Vector3(g[4], 0, Ville.BZ + 2.2); p.y = Ville.sol(p.x, p.z); return p
## avec la police dans la rue ou une arme à la main, plus personne n'attend dehors
func calme() -> bool: return jv.vie.etoiles == 0 and not jv.armes.sortie
func pas(dt: float) -> void:
	_t -= dt; if _t > 0 or jv.etat in ["noir", "menu"]: return
	_t = 0.4; var i := jv.ici(); var ok := ouvert(jv.V.heure) and jv.piece == null and jv.detenu == null
	for k in GENS:
		var p := place(k); var e := p.distance_to(i); var voulu: bool = ok and e < LOIN and not (not calme() and e < 45.0)
		if voulu and not la.has(k):
			var n := jv._figurant(GENS[k][2], p, 0.0, "idle_look_around_01"); la[k] = n; var l := OmniLight3D.new(); l.position = Vector3(0.5, 2.7, 1.3); l.light_color = Color(1.0, 0.72, 0.55); l.light_energy = 1.6; l.omni_range = 5.0; l.light_specular = 0.0; l.shadow_enabled = false; n.add_child(l)   # la lueur d'un réverbère : on la voit de l'autre côté de la rue
		elif not voulu and la.has(k): la[k].queue_free(); la.erase(k)
		if la.has(k): var d := i - p; la[k].rotation.y = lerp_angle(la[k].rotation.y, atan2(d.x, d.z) if e < 9.0 else 0.0, 0.5)
func actions(p: Vector3, L: Array, r := 3.0) -> void:
	for k in la:
		var e: float = la[k].position.distance_to(p)
		if e < r: L.append(JeuVille._a("trottoir", ("Baisser la vitre : %s" if jv.auto else "Parler à %s") % GENS[k][0], e * 0.4, 0.3, func(): jv.ouvrir("trottoir", {"k": k})))

# ───── ce qu'on se dit
## pourquoi la réponse est non ; "" : d'accord
func refus(k: String) -> String:
	var a := avis(k)
	if a.x <= -20: return "« Non. Pas toi. Tu t’es mal conduit, et ici tout se sait. »"
	if jv.vie.etoiles > 0: return "« Avec la police derrière toi ? Va-t’en. »"
	if jv.V.sante < 35.0: return "« Tu saignes ! Va à l’hôpital, pas ici. »"
	if int(a.vu) == soiree(): return "« Pas deux fois le même soir. Repasse demain. »"
	return ""
func prix(q: String, k: String) -> float: return roundf(PRIX[q] * (0.85 if avis(k).x >= 40 else 1.0) / 5.0) * 5.0
func note(k: String, x: float) -> void:
	var a := avis(k); a.x = clampf(a.x + x, -100.0, 100.0)
	if x <= -20: for z in GENS: if z != k: avis(z).x = clampf(avis(z).x - 8.0, -100.0, 100.0)   # ça se raconte
## parler contre un billet : un tuyau s'il en reste, sinon où est la police
func causer(k: String) -> String:
	if avis(k).x <= -20: return refus(k)
	if not Empire.payer(prix("parler", k), false, "sale"): return "« Reviens avec de quoi. »"
	note(k, 4.0); jv.sons.jouer("billets"); var x := "" if sort() < 0.5 else Empire.tuyau(GENS[k][0]); jv.garder()
	return Empire.TUYAUX[x] if x else police()
func police() -> String:
	var h := Empire.chaleur(Ville.quartier(jv.ici().x, jv.ici().z)); if jv.vie.patrouille(jv.ici(), 90.0): return "« Ne te retourne pas : il y a une patrouille juste là. »"
	return "« Ça tourne beaucoup ce soir. Ils cherchent quelqu’un, et je crois que c’est toi. »" if h > 45 else ("« Deux passages depuis minuit. Reste discret. »" if h > 15 else "« Rien à signaler. La police n’est pas venue de la nuit. »")
func marchander(k: String) -> String: note(k, -6.0); return "« Mon prix, c’est mon prix. »"
func insulter(k: String) -> void:
	note(k, -30.0); jv.fermer(); jv.dire("%s : « Dégage. Et ne reviens pas. »" % GENS[k][0], "bad"); jv.garder()

# ───── l'écran passe au noir, et on revient après
func partir(k: String, q: String) -> void:
	if refus(k): jv.sons.jouer("non"); return
	if not Empire.payer(prix(q, k), false, "sale"): jv.sons.jouer("non"); return
	jv.sons.jouer("billets"); jv.fermer(); jv.noir(_apres.bind(k, q), 1.1)
func _apres(k: String, q: String) -> void:
	var a := avis(k); a.vu = soiree(); a.fois += 1; note(k, 10.0); jv.sons.jouer("porte")
	var h: float = 1.0 if q == "moment" else fposmod(7.0 - jv.V.heure, 24.0); var saute := Empire.avancer(h); jv.ville.regler_heure(jv.V.heure)
	jv.V.sante = minf(100.0, jv.V.sante + (20.0 if q == "moment" else 60.0)); if la.has(k): la[k].queue_free(); la.erase(k)
	_t = 6.0; jv.hud.carte("Le lendemain matin" if q == "nuit" and saute else "Plus tard", "", "%s est reparti%s de son côté" % [GENS[k][0], "" if GENS[k][2].begins_with("Male") else "e"])
	var s := sort(); var argent: float = Campagne.C.argent
	if s < 0.08 and argent > 200.0 and a.x < 30.0: var x := roundf(minf(argent * 0.08, 400.0)); Campagne.C.argent -= x; jv.dire("Quelqu’un t’a fait les poches dans le couloir : %s de moins" % Campagne.eur(x), "bad")
	elif s < 0.18 and q == "moment": var x := minf(150.0, Campagne.C.argent); Campagne.C.argent -= x; jv.chauffe(4.0); jv.dire("Un contrôle de police à la sortie : %s d’amende" % Campagne.eur(x), "bad")
	else: jv.dire(["%s : « Prends soin de toi. »", "%s : « Fais attention dehors. »", "%s : « Bonne route. »"].pick_random() % GENS[k][0], "or")
	jv.garder()
