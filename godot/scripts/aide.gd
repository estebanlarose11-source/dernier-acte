class_name Aide extends RefCounted
## L'aide des écrans : la première fois qu'on ouvre une page importante, une carte explique à quoi elle sert ; ensuite un bouton « ? » la montre à la demande.
## Ce qu'on a déjà lu est gardé par joueur, sur son PC (Reglages.v.aides). Guide coupé : plus rien ne s'ouvre tout seul, le bouton « ? » reste.
## Une page ajoutée : une entrée dans A, sous le nom de la page (menu_ville.gd, bureau.gd), de l'application (« t_… ») ou du rayon de l'ordinateur (« o_… »).
const A := {   # titre, puis les phrases
	"t_activites": ["Toutes tes activités", ["Tout ce qu’on peut faire est ici, du cambriolage au casino. Pas besoin du QG pour commencer.", "Choisis-en une : la fiche dit ce qu’il faut, ce que ça rapporte et ce que tu risques. Le GPS t’y mène."]],
	"t_butin": ["Revendre", ["Ce que tu voles ne vaut rien tant qu’il n’est pas vendu.", "Odette prend les objets, monsieur Anselme les bijoux. Les prix bougent : garder peut rapporter plus."]],
	"t_banque": ["Propre ou sale", ["Voler et vendre donne de l’argent sale. Il paie presque tout : armes, matériel, hommes, voitures.", "Trop d’argent sale attire le fisc. Tes entreprises le rendent propre, et leur propre recette l’est déjà.", "Ici tu déposes, tu envoies à un ami, tu alimentes la caisse du gang."]],
	"t_soc": ["Tes entreprises", ["Une entreprise a besoin de trois choses : des employés, de la marchandise, des clients contents.", "Au début tu vides la caisse et tu commandes toi-même. Avec un responsable, elle tourne seule.", "Un point rouge : quelque chose ne va pas, ouvre la fiche."]],
	"t_livrer": ["Les livraisons", ["Tu charges, tu roules d’arrêt en arrêt, tu es payé à chaque arrêt.", "Plus tu charges, plus il y a d’arrêts. Si la police te prend, tout ce qui reste est perdu."]],
	"t_gang": ["Le gang", ["Les paliers du gang ouvrent des contacts et des lieux. Les spécialités sont à toi seul.", "L’argent seul décide des voitures, des armes, des tenues et des logements."]],
	"t_empire": ["Mon empire", ["La fortune, c’est tout ce que tu possèdes : argent, marchandise, voitures, murs, entreprises.", "Un relevé est pris chaque matin : tu vois si tu montes ou si tu descends."]],
	"t_adjoint": ["Ton adjoint", ["Il surveille tes affaires et te prévient. Tu réponds d’accord ou non : rien ne se fait sans toi.", "En cas d’alerte, tu peux y aller toi-même, l’envoyer, négocier, ou laisser faire. Tu perds une part, jamais tout.", "Trop d’alertes ? Règle-les ici, jusqu’à aucune."]],
	"t_roles": ["Les missions du jour", ["Chacun son rôle : fais ce qui t’est demandé, la prime tombe toute seule."]],
	"t_immo": ["L’immobilier", ["Un logement sert à dormir, ranger, se cacher ou gagner un loyer. Tu peux le visiter avant d’acheter."]],
	"commerce": ["Cette entreprise", ["Des employés, de la marchandise, une bonne réputation : voilà ce qui remplit la caisse.", "Vide la caisse toi-même, ou nomme un responsable et elle tourne seule.", "Les travaux coûtent cher et rapportent longtemps."]],
	"usine": ["L’usine", ["Quatre ateliers : pousser, préparer, couper, emballer. Tu peux tout faire à la main ou payer des gens.", "Un employé mal payé travaille mal, puis te trahit."]],
	"prod": ["L’atelier", ["Chaque produit se fait par étapes, à la main. Plus tu es soigneux, meilleure est la qualité, et plus il se vend cher.", "Ce qui est fini part dans la réserve."]],
	"tournee": ["Préparer une tournée", ["Choisis ce que tu charges et dans quelle voiture. Chaque arrêt ne prend que sa part.", "Le GPS te mène d’un arrêt à l’autre."]],
	"point": ["Un coin de vente", ["Vends toi-même, ou mets une équipe : elle vend pour toi, tant que tu la ravitailles.", "Vider la caisse trop tard, c’est la perdre : une bande ou la police passe avant toi."]],
	"nuits": ["Gérer une salle", ["Une salle vit de ses artistes, de son décor et de sa discrétion. La caisse se remplit la nuit.", "Trop d’attention, et la police descend."]],
	"garage": ["Le garage de Mirko", ["Amène une voiture volée devant l’atelier : il paie selon le modèle et son état."]],
	"tuning": ["Transformer ta voiture", ["Essaie tout avant de payer : le prix ne part qu’à la fin.", "Le moteur et les freins changent vraiment la conduite."]],
	"clan": ["Une bande rivale", ["Leur haine monte quand tu les attaques. Payer une trêve l’arrête quelques jours.", "Leurs coins, leur argent et leur marchandise peuvent devenir les tiens."]],
	"bien": ["Ce logement", ["Acheté, tu y dors, tu y ranges et tu le décores. Loué, il rapporte chaque jour."]],
	"direction": ["Agrandir l’organisation", ["Rien n’est effacé quand tu passes un palier : tu gardes tout, et tu as plus de place."]],
	"plan": ["Préparer un coup", ["Trois choix : comment on arrive, comment on procède, comment on repart. Chacun change le coup.", "Le butin affiché est une fourchette : on ne sait jamais avant d’ouvrir."]],
	"equipe": ["Ton équipe", ["Plus ils sont chers, meilleurs ils sont. Ils prennent une part du butin, seulement si ça marche."]],
	"affaires": ["Le tableau des affaires", ["Tout ce que le gang peut acheter pour grandir, avec ce que ça rapporte."]],
	"etabli": ["L’établi", ["Une arme s’améliore pièce par pièce : viseur, chargeur, silencieux. Chaque pièce reste sur l’arme."]],
	"talents": ["Tes spécialités", ["Trois branches, cinq niveaux. Les points viennent avec l’expérience, et sont à toi seul."]],
	"o_empire": ["Mon empire", ["La fortune, c’est tout ce que tu possèdes. Le graphique montre ce que tu as gagné chaque jour.", "Un chiffre rouge n’est pas grave un jour ; plusieurs de suite, quelque chose coûte trop cher."]],
	"o_adjoint": ["Ton adjoint", ["Il faut trois affaires qui tournent et un employé à nommer.", "Il prévient, il propose, il peut partir à ta place. C’est toujours toi qui décides."]],
	"o_employes": ["Tes employés", ["Chacun a ses qualités : mets-le là où il est bon.", "Un responsable par endroit, et l’endroit tourne seul. Une prime ou un jour de repos remonte le moral."]],
	"o_legales": ["Les entreprises", ["La fiche dit ce que ça coûte, ce que ça rapporte et en combien de jours c’est remboursé."]],
	"o_rivales": ["Les bandes rivales", ["Elles gagnent, dépensent et se vengent comme toi. Ce que tu vois ici est ce qu’elles ont vraiment.", "Vider leur repaire les affaiblit pour longtemps."]],
	"o_grands": ["Les grands braquages", ["Chaque gros coup se prépare : repérer, trouver un accès, réunir le matériel.", "Dedans, plus tu restes, plus ça monte. Personne ne prend tout : c’est toi qui décides quand partir."]],
	"o_finances": ["Les finances", ["Le sale paie la rue, le propre paie les murs. Les entreprises font passer de l’un à l’autre, un peu chaque jour."]]}
static var ouverte := ""      # la page dont l'aide est montrée en ce moment
static func L() -> Dictionary:
	if not Reglages.v.get("aides") is Dictionary: Reglages.v.aides = {}
	return Reglages.v.aides
static func a(k: String) -> bool: return A.has(k)
static func neuve(k: String) -> bool: return a(k) and Conseils.actif() and not L().has(k)
static func montree(k: String) -> bool: return a(k) and (ouverte == k or neuve(k))
static func lue(k: String) -> void:
	if ouverte == k: ouverte = ""
	if a(k) and not L().has(k): L()[k] = 1; Reglages.garder()
static func tout_revoir() -> void: Reglages.v.aides = {}; Reglages.garder()
## le bouton « ? » : montre ou cache la carte
static func bouton(p: Node, k: String, refaire: Callable, z := 30.0) -> Button:
	if not a(k): return null
	var b := Button.new(); b.text = "?"; b.tooltip_text = "À quoi ça sert"; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(z, z) * 1.5; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; b.add_theme_font_override("font", Hud.T1); b.add_theme_font_size_override("font_size", int(z))
	for q in [["normal", 0.12], ["hover", 0.24], ["pressed", 0.32]]: b.add_theme_stylebox_override(q[0], Mobile.st(Color(1, 1, 1, q[1]), int(z)))
	p.add_child(b); b.pressed.connect(func():
		if montree(k): lue(k)
		else: ouverte = k
		refaire.call()); return b
## la carte elle-même, en haut de la page ; larg : la place pour le texte
static func carte(p: Node, k: String, larg: float, refaire: Callable, z := 21) -> bool:
	if not montree(k): return false
	var f := PanelContainer.new(); var s := Mobile.st(Color("16283a"), 10, 18, 13); s.border_width_left = 4; s.border_color = Color("7fc4ff"); f.add_theme_stylebox_override("panel", s); p.add_child(f); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); f.add_child(v)
	_mot(v, A[k][0], z + 5, Hud.T2, Color("9fd4ff"), larg); for t in A[k][1]: _mot(v, t, z, Hud.T3, Color(1, 1, 1, 0.92), larg)
	var b := Button.new(); b.text = "J’ai compris"; b.name = "aide_ok"; b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.add_theme_font_override("font", Hud.T2); b.add_theme_font_size_override("font_size", z); for q in [["normal", 0.14], ["hover", 0.26], ["pressed", 0.34], ["focus", 0.0]]: b.add_theme_stylebox_override(q[0], Mobile.st(Color(1, 1, 1, q[1]), 8, 16, 6))
	v.add_child(b); b.pressed.connect(func(): lue(k); refaire.call()); return true
static func _mot(p: Node, t: String, z: int, f: Font, c: Color, w: float) -> void:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w; p.add_child(l)
