class_name Antenne extends Node
## Ce que la ville dit de toi : le flash de Radio Valmère (en voiture, dans les bars, à la télé chez soi), la radio de la police quand on passe près d'elle, les passants qui te reconnaissent.
## Toutes les phrases sont enregistrées (tools/art/voix.py lit CASSE, SUITE, FAIT, ENTRE, POSTE et GENS). V.renom : 0 à 100, ce qu'on connaît de ton visage ; V.flash : les dernières nouvelles [clé, heure].
const CASSE := {
	"laverie": "Un braquage dans une laverie automatique cette fois. Les voleurs sont repartis avec des pièces, et du linge propre.",
	"boulangerie": "La boulangerie Au Bon Levain a été braquée. Le pain, lui, est sorti à l’heure.",
	"epicerie": "L’épicerie des Halles a été braquée. Le gérant promet de rouvrir dès demain.",
	"tabac": "Le tabac du Port a été braqué. Il ne reste plus une cartouche, et plus un billet.",
	"friperie": "Une friperie braquée en plein centre. La police cherche des suspects très bien habillés.",
	"station": "La station-service de l’Est a été attaquée. Les pompes marchent toujours, la caisse, beaucoup moins.",
	"pharmacie": "La pharmacie Royale a été braquée. Le personnel est choqué, mais indemne.",
	"bar": "Le Zinc a été braqué à l’heure de l’apéritif. Les habitués ont demandé qu’on leur rende au moins leur verre.",
	"caviste": "La Cave du Palais a été braquée. Les voleurs connaissaient les bonnes années.",
	"telephonie": "Une boutique de téléphones a été vidée. Si on vous propose un appareil neuf à moitié prix, méfiez-vous.",
	"preteur": "Le Crédit du Pont a été braqué. Un prêteur sur gages qui ne prêtera plus rien ce mois-ci.",
	"faubourg": "La Caisse du Faubourg a été braquée. C’est la première banque touchée par cette équipe, selon la police.",
	"change": "Le bureau de change Royal a été attaqué. Plusieurs monnaies manquent à l’appel.",
	"agence": "L’agence des Halles du Crédit Valmère a été braquée. Les clients sont sains et saufs.",
	"boreale": "La Banque Boréale a été attaquée. Son directeur parle d’une équipe très bien renseignée.",
	"delorme": "La maison Delorme a été braquée. Une banque si discrète que peu de gens savaient qu’elle existait.",
	"bijouterie": "Aurèle et Fils, le plus grand joaillier de la ville, a été braqué. Les vitrines sont vides.",
	"banque": "La Banque Centrale de Valmère a été braquée. Vous avez bien entendu. La Banque Centrale.",
	"casinof": "Cette nuit, les coffres du Casino du Lac ont été vidés. Les tables tournent toujours, mais la direction a changé de couleur.",
	"r_loups": "Coups de feu au bord du canal cette nuit. Les voisins n’ont rien vu, et l’entreprise de transport ne porte pas plainte.",
	"r_freres": "Règlement de comptes dans une marbrerie de la Rive sud ? Les propriétaires parlent d’un accident de scie.",
	"r_cercle": "Un club très privé du Centre d’affaires est fermé pour travaux. Trois vitres et deux portes, d’après nos informations.",
	"raffinerie": "La raffinerie Aurifère a été braquée. Combien d’or a disparu ? La réponse change selon la personne qu’on interroge.",
	"souveraine": "La Banque Souveraine a été attaquée. La direction refuse de dire combien il manque, et cela inquiète tout le monde.",
	"galerie": "Des tableaux ont disparu du musée Montclar. Les gardiens n’ont rien vu, les murs, eux, sont nus.",
	"yacht": "Le yacht Belle de Mai a été pillé dans le port. Le propriétaire a perdu ses bijoux, et le sourire.",
	"train": "Le train postal de nuit a été attaqué. Le courrier aura du retard."}
const SUITE := {
	"propre": ["Pas un coup de feu, pas un blessé. La police parle de professionnels.", "Personne n’a rien entendu. Le commissaire Vasseur, lui, n’a rien voulu dire."],
	"bruit": ["Des coups de feu ont été entendus dans tout le quartier. La mairie demande des renforts.", "Des témoins parlent d’une scène de guerre. La police montre les dents."],
	"serie": ["C’est encore la même équipe, d’après l’enquêtrice Keller.", "Toute la ville se pose la même question. Qui sont-ils, et où frapperont-ils ensuite ?", "Certains les détestent. D’autres, au comptoir, commencent à leur payer un verre."]}
const FAIT := {
	"semee": "Une course-poursuite a traversé la ville. La police a perdu la trace des fuyards.",
	"barrage": "Des barrages ont été dressés en ville. Au moins un n’a servi à rien.",
	"evasion": "Un hélicoptère s’est posé dans la cour de la prison. Il est reparti avec un détenu de plus.",
	"arrete": "Un suspect a été arrêté cette nuit. Reste à savoir combien de temps il restera dedans.",
	"fourgon": "Un fourgon blindé de la société Valgarde a été attaqué en pleine rue.",
	"bandes": "Des coups de feu entre bandes rivales. Les habitants ferment leurs volets de plus en plus tôt.",
	"f_bateau": "Un bateau a quitté le port à l’aube, sans déclarer ses passagers. La police arrive trop tard.",
	"f_ville": "Le commissaire Vasseur annonce que la criminalité baisse. Personne, au micro, n’a osé rire.",
	"f_verite": "Le commissaire Vasseur a été arrêté. Une page disparue depuis huit ans a tout changé.",
	"f_livrer": "Deux arrestations dans l’affaire de la Centrale. Quelqu’un a parlé, dit-on. Quelqu’un de l’équipe."}
const ENTRE := ["Radio Valmère. Il fait beau, il fait chaud, et vous êtes encore dans les bouchons.", "Le casino du Lac annonce un gros gain. Le gagnant, lui, annonce qu’il va rejouer.", "La mairie rappelle que les poubelles ne sont pas des quilles. Merci aux conducteurs.",
	"Le refuge du sommet est ouvert. Prenez un pull, et des freins en bon état.", "Une Twingo a été vue à cent soixante sur la corniche. Nous avons vérifié deux fois.", "Offre d’emploi. La société Valgarde recrute des convoyeurs. Souvent.",
	"Le club de golf déplore la perte d’une voiturette. Elle a été retrouvée dans l’étang.", "Et maintenant, de la musique. Ça ne résout rien, mais ça passe le temps."]
const CIEL := {"pluie": "Il pleut sur Valmère. La route glisse, levez le pied.", "orage": "Orage sur toute la ville. Si vous n’avez rien à voler dehors, restez chez vous.", "brouillard": "Brouillard épais ce matin. On ne voit pas le bout de sa rue."}
const POSTE := {
	"calme": ["Central à toutes les unités. Rien à signaler, restez en maraude.", "Ici patrouille douze. On prend un café, on repart.", "Un vol de voiture signalé dans le centre. Encore un.", "Contrôle terminé, papiers en règle. On le laisse filer.", "Quelqu’un a vu mon carnet de contraventions ?"],
	"connu": ["À toutes les unités. On cherche l’équipe des braquages. Ouvrez l’œil.", "Keller veut un rapport sur chaque suspect. Chaque suspect, elle a dit.", "Le portrait est affiché au poste. Il est assez ressemblant."],
	"vu": ["Suspect en vue. Je répète, suspect en vue.", "Il accélère ! Je le suis, envoyez du monde !", "Coupez-lui la route au prochain carrefour !"],
	"perdu": ["Je l’ai perdu. Quelqu’un a un visuel ?", "Bouclez le secteur. Il n’est pas loin.", "On fouille les ruelles. Restez discrets."],
	"barrage": ["Barrage en place. Herse déployée, on attend."],
	"planque": ["Vérifiez les garages et les hangars. Ils ont l’habitude de s’y cacher."]}
const GENS := {
	"murmure": ["Attends… C’est pas lui, là, de la télé ?", "Ne te retourne pas. Je crois que c’est lui.", "Je l’ai vu sur l’affiche. Je te jure."],
	"admire": ["Hé ! La bijouterie, c’était vous ? Chapeau !", "Respect. Vraiment.", "Moi je dis rien. J’ai rien vu. Bravo."],
	"peur": ["Prenez mon sac ! Ne me faites pas de mal !", "Oh non. Pas vous. Pas ici."],
	"appelle": ["Allô, la police ? Il est devant moi. Oui, lui."]}
const TOUS := [75.0, 130.0]      # secondes entre deux mots de la radio, sans rien de neuf
var jv; var voix := ""; var reste := 0.0; var _t := 14.0; var _p := 6.0; var _g := 9.0; var _file: Array = []; var _su := 0.0; var _ap = null; var _ta := 0.0; var _ciel := ""
func _init(j) -> void: jv = j; name = "Antenne"; _su = Empire.temps() - 30.0

# ───── ce qui arrive
static func fait(k: String) -> void:
	var V := Empire.V(); if not V.has("flash"): V.flash = []
	V.flash.push_front([k, Empire.temps()]); if V.flash.size() > 5: V.flash.resize(5)
static func casse(l: String, res: Dictionary, rang: int) -> void:   # un braquage réussi
	fait("c_" + l); fait("s_" + ("bruit" if res.get("bruit", false) else "propre")); if int(Campagne.C.casses) % 3 == 0: fait("s_serie")
	connu(3.0 + 3.0 * rang + (5.0 if res.get("bruit", false) else 0.0) + (6.0 if res.get("video", false) else 0.0))
static func connu(x: float) -> void: var V := Empire.V(); V.renom = clampf(float(V.get("renom", 0.0)) + x, 0.0, 100.0)
static func renom() -> float: return float(Empire.V().get("renom", 0.0))
static func matin() -> void: connu(-5.0)   # on oublie vite
static func texte(k: String) -> String:
	if k.begins_with("c_"): return CASSE.get(k.substr(2), "")
	if k.begins_with("s_"): var L: Array = SUITE[k.substr(2)]; return L[absi(hash(int(Empire.temps() / 6.0))) % L.size()]
	return FAIT.get(k, "")
## où l'on entend la radio ou la télé : 0 nulle part, 1 un poste de radio, 2 une télé
func poste() -> int:
	if jv.etat == "noir" or jv.detenu and not jv.detenu.tele: return 0
	if jv.detenu: return 2
	if jv.auto: return 1 if jv.radio > 0 and not jv.auto.est_moto() else 0
	if jv.piece is Logis and not jv.piece.visite: return 2
	return 1 if jv.piece is Salle and not jv.piece.ferme or jv.piece is Magasin and not jv.piece.ferme and jv.piece.k in ["s_bar", "s_market"] else 0
func pas(dt: float) -> void:
	reste = maxf(0.0, reste - dt); if reste <= 0.0: voix = ""
	var P := poste(); if P: _t -= dt
	if P and _t <= 0.0 and reste <= 0.0 and jv.sons.voix.playing == false: _parler(P)
	if P == 0 and voix != "": jv.sons.voix.stop(); voix = ""; reste = 0.0; _file.clear()
	if jv.piece == null and not jv.detenu and jv.etat != "menu": _police(dt); _gens(dt)
func _parler(P: int) -> void:
	if _file.is_empty():
		var N: Array = jv.V.get("flash", []).filter(func(q): return q[1] > _su); var x: Array = []
		for q in N.slice(0, 3): if texte(q[0]) != "": x.push_front(texte(q[0]))
		_su = Empire.temps(); var c: String = jv.meteo.genre() if jv.meteo else ""
		if x.is_empty() and CIEL.has(c) and c != _ciel: x = [CIEL[c]]
		elif x.is_empty(): x = [ENTRE.pick_random()]
		_ciel = c; _file = x; jv.sons.jouer("radio")
	var t: String = _file.pop_front(); voix = t; reste = maxf(jv.sons.dire("Antenne", t) + 0.4, 3.0); _t = reste + (0.3 if _file else randf_range(TOUS[0], TOUS[1]))
	jv.hud.antenne = [("Journal télévisé" if P == 2 else "Radio Valmère"), t, reste]

# ───── la radio de la police : près de ses voitures, ou dedans
func _police(dt: float) -> void:
	_p -= dt; if _p > 0.0 or jv.sons.cri.playing: return
	var dedans: bool = jv.auto != null and jv.auto.modele == "police"; var a = null; var m := 26.0
	if not dedans:
		for q in jv.vie.circ + jv.vie.flics + jv.traque.autos().map(func(x): return {"a": x}): if q.a.modele == "police": var e: float = jv.vie.dist(q.a.position); if e < m: m = e; a = q.a
		for k in jv.vie.garees: var g = jv.vie.garees[k]; if is_instance_valid(g) and g.modele == "police": var e: float = jv.vie.dist(g.position); if e < m: m = e; a = g
	if a == null and not dedans: _p = 1.5; return
	var E: int = jv.vie.etoiles; var k := "calme"
	if E > 0: k = "vu" if jv.vie.vus else ("barrage" if jv.traque.A and randf() < 0.4 else "planque" if randf() < 0.2 else "perdu")
	elif renom() > 30.0 and randf() < 0.45: k = "connu"
	var x: String = POSTE[k].pick_random(); jv.sons.jouer("radio", null if dedans else a.position, -8.0); var d: float = jv.sons.dire("Central", x, null if dedans else a.position + Vector3.UP * 1.3)
	jv.hud.antenne = ["Radio de la police", x, maxf(d, 3.0)]; _p = maxf(d, 3.0) + (randf_range(6.0, 11.0) if E else randf_range(14.0, 26.0))

# ───── on te reconnaît
func _gens(dt: float) -> void:
	if _ap != null:   # quelqu'un appelle : si tu restes là, ils arrivent
		_ta -= dt; if not is_instance_valid(_ap.n) or _ap.terre > 0 or _ap.fuit > 0 and _ta > 4.0: _ap = null; jv.dire("L’appel est coupé", "or")
		elif _ta <= 0.0: _ap = null; if jv.vie.etoiles == 0: jv.vie.chercher(1 + int(renom() > 75.0)); jv.dire("Un passant t’a reconnu et a prévenu la police", "bad")
		return
	_g -= dt; if _g > 0.0 or jv.auto or jv.vie.etoiles or renom() < 25.0: return
	_g = randf_range(9.0, 20.0) * (1.6 - renom() / 100.0); if randf() > renom() / 90.0 * (0.45 if jv.ville.nuit > 0.7 else 1.0): return
	var L: Array = jv.vie.gens.filter(func(q): return q.n.visible and q.terre <= 0 and q.fuit <= 0 and not q.has("clan") and not q.has("ronde") and not q.has("agent") and jv.vie.dist(q.n.position) < 7.5); if L.is_empty(): _g = 3.0; return
	reagir(L.pick_random())
func reagir(q: Dictionary, k := "") -> void:
	if k == "": var r := randf(); k = "murmure" if r < 0.42 else "admire" if r < 0.68 else "peur" if r < 0.82 else "appelle"
	jv.causeur.dire(q, GENS[k].pick_random())
	if k == "peur": q.fuit = 6.0
	elif k == "appelle": _ap = q; _ta = 9.0; jv.dire("Quelqu’un t’a reconnu et appelle la police : fais-le taire, ou file", "bad")
