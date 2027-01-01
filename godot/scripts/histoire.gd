class_name Histoire extends RefCounted
## Ta montée en cinq chapitres (ouverte après l'acte 1 ; l'histoire elle-même est dans missions.gd), les gens qui se souviennent, et l'enquêtrice Keller qui monte son dossier. Que des règles ; ce qui se voit est dans recit.gd.
## État commun : V.histoire {ch, choix, fini}, V.memoire {personne: {x: -100 à 100, souv: [phrases]}}, V.rencontre {id, jour} (quelqu'un t'attend), V.recents {id: jour}, V.enquete {x, notes}.
const CH := [   # titre, où l'on en est, objectifs [texte, règle, combien], la scène de fin
	{"n": "La petite équipe", "d": "Tu sors de prison, tu n’as rien. Il faut un toit, un peu d’argent et un premier coin de rue.", "but": [["Gagne 6 000 € en tout", "gagne", 6000], ["Réussis un braquage", "braquages", 1], ["Tiens un coin de vente, ou installe ton coin de travail", "coin", 1]], "scene": "ch0"},
	{"n": "Le réseau", "d": "On commence à dire ton nom. Il te faut une usine, des hommes et une rue à toi.", "but": [["Achète l’usine", "usine", 1], ["Tiens 2 coins de vente", "points", 2], ["Prends un quartier", "quartiers", 1], ["Réussis un gros coup du gang", "coups", 1]], "scene": "ch1"},
	{"n": "L’organisation", "d": "Les autres bandes te regardent. La police aussi.", "but": [["Prends 3 quartiers", "quartiers", 3], ["Achète un commerce", "commerces", 1], ["Gagne la confiance du cartel : 15 sur 100", "cartel", 15], ["Fais travailler 3 employés à l’usine", "employes", 3]], "scene": "ch2"},
	{"n": "Le cartel", "d": "Tu n’es plus une bande. Tu es ce que les bandes craignent.", "but": [["Prends 6 quartiers", "quartiers", 6], ["Gagne 400 000 € en tout", "gagne", 400000], ["Braque une petite banque", "agences", 1], ["Réussis 3 gros coups du gang", "coups", 3]], "scene": "ch3"},
	{"n": "Le dernier acte", "d": "Toute la ville, et le coffre que personne n’a jamais ouvert.", "but": [["Prends les 9 quartiers", "quartiers", 9], ["Braque la Banque Centrale", "centrale", 1]], "scene": "ch4"}]
const GENS := {   # nom, métier, tête
	"sacha": ["Sacha", "Chef de la Fratrie", "Meshy_Male_Sacha"], "vasseur": ["Vasseur", "Commissaire", "Meshy_Male_Vasseur"], "sorel": ["Madame Sorel", "Le Cercle", "Meshy_Female_Sorel"], "keller": ["Keller", "Enquêtrice", "Meshy_Female_Keller"],
	"borgne": ["Le Borgne", "Chef des Loups", "Meshy_Male_Borgne"], "fennec": ["Fennec", "Ton ancien codétenu", "Meshy_Male_Fennec"], "lina": ["Lina", "Journaliste", "Meshy_Female_Lina"], "tarek": ["Tarek", "Vendeur au coin", "Meshy_Male_Tarek"], "falco": ["Falco", "Ton chauffeur", "Meshy_Male_Falco"], "pixel": ["Pixel", "Informaticienne", "Meshy_Female_Pixel"]}
## [qui, ce qu'il dit, réponses [texte, dessous, clé]]
const SCENES := {
	"ch0": ["sacha", "« Alors c’est toi qui fais parler. La Fratrie tient la Rive sud depuis dix ans. On peut s’entendre… ou pas. »", [["On s’entend. Chacun sa rue", "Trêve durable, un peu d’argent chaque matin", "a"], ["Dix ans, ça suffit", "Il ne l’oubliera pas. La Rive sud s’ouvre", "b"]]],
	"ch1": ["vasseur", "« J’ai fermé les yeux longtemps. Maintenant tu es gros, et mes yeux coûtent plus cher. »", [["Une enveloppe chaque matin", "L’enquête avance beaucoup moins vite", "a"], ["Souris, tu es filmé", "Ses services presque gratuits, mais il te hait", "b"]]],
	"ch2": ["sorel", "« Vous avez du talent, et aucun goût. Je vous propose le mien : nous deux, les beaux quartiers, les nuits. »", [["Associés", "Paix avec le Cercle, les boîtes rapportent plus", "a"], ["Je prends tout", "La guerre, et ses quartiers à portée", "b"]]],
	"ch3": ["keller", "« J’ai tout. Les noms, les dates, l’usine. Donne-moi une raison de ne pas m’en servir. »", [["Voilà 60 000 raisons", "Le dossier brûle, elle te ménage", "a"], ["Je te donne Vasseur", "Le dossier brûle, le commissaire tombe", "b"]]],
	"ch4": ["fennec", "« Tu te rappelles la cellule ? Tu disais : un dernier coup, et on disparaît. Le bateau est au port. Alors ? »", [["On disparaît", "La fin de l’histoire. Tu pourras continuer à jouer", "a"], ["La ville est à moi, je reste", "Tes quartiers rapportent le double", "b"]]],
	"borgne": ["borgne", "« Tu m’as pris ma rue. J’ai plus rien. Alors je viens te voir en face. »", [["Travaille pour moi", "Un gardien pour l’usine. Il a de la mémoire", "a"], ["Tiens, et quitte la ville", "2 000 €", "b"], ["Regarde bien ma rue", "Il reviendra, et pas seul", "c"]]],
	"fennec": ["fennec", "« Je suis sorti hier. J’ai nulle part où dormir. Toi, tu t’es débrouillé… »", [["Voilà de quoi tenir", "500 €", "a"], ["Débrouille-toi", "Il s’en souviendra", "b"]]],
	"fennec2": ["fennec", "« T’as pas oublié les gars de dedans. Moi non plus. Tiens, c’est ta part. »", [["Content de te voir debout", "Il te doit bien ça", "a"]]],
	"fennec3": ["fennec", "« J’ai parlé, oui. T’avais qu’à m’ouvrir ta porte. »", [["On efface tout. Prends ça", "800 €", "a"], ["Tu vas le regretter", "Un ennemi de plus", "b"]]],
	"tarek": ["tarek", "« La caisse… J’ai pris dedans. Ma mère est à l’hôpital. J’allais le remettre. »", [["Garde-le. Soigne-la", "Les vendeurs parlent entre eux", "a"], ["Tu me le rends demain", "800 €, et rien de plus", "b"], ["C’est fini pour toi", "Un vendeur de moins", "c"]]],
	"lina": ["lina", "« J’écris sur la ville. Sur toi, surtout. Mon rédacteur veut des photos. Moi, je préfère une histoire. »", [["Je te raconte la mienne", "On te respecte plus, l’enquête aussi avance", "a"], ["Écris sur Vasseur", "L’enquête regarde ailleurs", "b"], ["Range ce carnet", "Elle publiera quand même", "c"]]],
	"vasseur2": ["vasseur", "« Ma fille se marie. Tu vois où je veux en venir. »", [["Mes félicitations", "Un beau cadeau", "a"], ["Ça ne me regarde pas", "Il va se venger", "b"]]],
	"keller2": ["keller", "« Je passais. Belle voiture. Beau quartier. On se reverra. »", [["Vous prendrez un café ?", "Elle déteste qu’on soit poli", "a"], ["Vous n’avez rien", "Elle note", "b"]]]}

static func neuf() -> Dictionary: return {"ch": 0, "choix": {}, "fini": false, "coups": 0, "mis": {}, "dit": {}, "fin": "", "encours": {}}
static func H() -> Dictionary: return Empire.V().histoire
static func a(ch: int, c: String) -> bool: return H().choix.get(str(ch), "") == c
static func chapitre() -> Dictionary: return CH[mini(int(H().ch), CH.size() - 1)]
static func mesure(q: String) -> float:
	var v := Empire.V(); var C: Dictionary = Campagne.C
	match q:
		"gagne": return float(C.gagne)
		"braquages": return float(C.casses)
		"coin": return 1.0 if v.labo.a_moi or Empire.POINTS.keys().any(func(k): return v.points[k].equipe > 0) else 0.0
		"usine": return 1.0 if Usine.a_moi() else 0.0
		"points": return float(Empire.POINTS.keys().filter(func(k): return v.points[k].equipe > 0).size())
		"quartiers": return float(Territoire.nb())
		"coups": return float(H().coups)
		"commerces": return float(Empire.a_moi())
		"cartel": return float(v.cartel)
		"employes": return float(Usine.gens().size())
		"agences": return float(["agence", "faubourg", "boreale", "delorme"].filter(func(k): return C.faits.get(k, 0) > 0).size())
		"centrale": return float(C.faits.get("banque", 0))
	return 0.0
static func buts() -> Array: return chapitre().but.map(func(b): return [b[0], minf(mesure(b[1]), b[2]), float(b[2])])
static func pret() -> bool: return not H().fini and buts().all(func(b): return b[1] >= b[2])

# ───── la mémoire des gens
static func souvenir(k: String) -> Dictionary: return Empire.V().memoire.get(k, {"x": 0.0, "souv": []})
static func retenir(k: String, x: float, mot: String) -> void:
	var m: Dictionary = souvenir(k).duplicate(true); m.x = clampf(m.x + x, -100.0, 100.0); m.souv.push_front([int(Empire.V().jour), mot]); m.souv.resize(mini(6, m.souv.size())); Empire.V().memoire[k] = m
static func avis(k: String) -> String: var x: float = souvenir(k).x; return "Te doit beaucoup" if x > 45 else ("T’aime bien" if x > 12 else ("Neutre" if x > -12 else ("T’en veut" if x > -45 else "Veut ta chute")))

# ───── qui vient te voir
static func attend() -> Dictionary: var r = Empire.V().rencontre; return r if r is Dictionary else {}
static func possible(id: String) -> bool:
	var v := Empire.V(); if int(v.recents.get(id, -9)) + 6 > int(v.jour): return false
	match id:
		"borgne": return Missions.acte() > 2 and not v.recents.has("borgne") and v.points.canal.equipe > 0 and Bandes.etat("loups").haine > 15
		"fennec": return not v.recents.has("fennec") and v.jour >= 2
		"fennec2": return souvenir("fennec").x > 12 and v.jour >= int(v.recents.get("fennec", 99)) + 4 and not v.recents.has("fennec2")
		"fennec3": return souvenir("fennec").x < -12 and v.jour >= int(v.recents.get("fennec", 99)) + 3 and not v.recents.has("fennec3")
		"tarek": return Empire.POINTS.keys().any(func(k): return v.points[k].equipe > 0)
		"lina": return Territoire.nb() > 0 and not v.recents.has("lina")
		"vasseur2": return Progression.acces("commissaire") and not a(3, "b")
		"keller2": return v.enquete.x > 25
	return false
static func appeler(id: String) -> void:
	Empire.V().rencontre = {"id": id, "jour": int(Empire.V().jour)}; var G: Array = GENS[SCENES[id][0]]; Empire.dire(G[0], "%s veut te voir. Il y a un point sur ta carte." % G[1] if not id.begins_with("ch") else "%s t’attend. Ce que tu diras comptera." % G[1], "ok")
static func matin() -> void:
	var v := Empire.V(); var e: Dictionary = v.enquete; var plein: bool = e.x >= 100.0; e.x = maxf(0.0, e.x - 1.5 - (2.0 if a(1, "a") else 0.0))
	if a(0, "a"): Bandes.etat("freres").treve = int(v.jour) + 1; Empire.sale(-minf(300.0 * (1 + Progression.palier()), Campagne.C.argent))
	if a(1, "a"): Empire.sale(-minf(350.0 * (1 + Progression.palier()), Campagne.C.argent))
	if a(2, "a"): Bandes.etat("cercle").treve = int(v.jour) + 1
	if plein: v.mandat = int(v.jour); Empire.dire("Un mandat d’arrêt", "Keller a son dossier complet. La police te cherche partout aujourd’hui.", "bad")
	elif e.x >= 70.0 and randf() < 0.30: perquisition()
	if attend() and int(attend().jour) + 3 < int(v.jour) and not (attend().id as String).begins_with("ch"): var G: String = SCENES[attend().id][0]; retenir(G, -10.0, "Il n’est jamais venu au rendez-vous"); v.recents[attend().id] = int(v.jour); v.rencontre = null
	if not Missions.en_acte() and attend().is_empty() and not pret() and randf() < 0.40:
		var L := SCENES.keys().filter(func(k): return not k.begins_with("ch") and possible(k)); if L: appeler(L.pick_random())
static func heure() -> void:
	if not Missions.en_acte() and pret() and attend().is_empty(): appeler(chapitre().scene)
static func perquisition() -> void:
	var v := Empire.V(); if Usine.a_moi() and randf() < 0.6: Usine.descente(); return
	var n := 0.0; for d in v.drogue.keys(): n += Empire.retirer(v.drogue, d, v.drogue[d].g * 0.35)
	if n > 0: Empire.dire("Perquisition", "Keller est passée avec dix hommes : %d doses saisies." % int(n), "bad")

# ───── répondre
static func repondre(c: String) -> String:   # renvoie ce que l'autre dit en partant ; vide : pas possible
	var v := Empire.V(); var id: String = attend().get("id", ""); if id == "": return ""
	var qui: String = SCENES[id][0]; var r := ""
	match id + c:
		"ch0a": retenir(qui, 30.0, "On a partagé la ville, d’homme à homme"); Bandes.etat("freres").haine = 0.0; r = "Parole donnée. Ne me fais pas regretter."
		"ch0b": retenir(qui, -40.0, "Il m’a craché au visage devant mes hommes"); Bandes.hair("freres", 40.0); Territoire.gagner("Rive sud", 25.0); r = "Tu viens de choisir ton enterrement."
		"ch1a": retenir(qui, 20.0, "Il paie à l’heure. Un homme sérieux"); r = "Tu vois, on est entre gens raisonnables."
		"ch1b": retenir(qui, -50.0, "Il me tient par une vidéo"); Empire.dossier(15.0, "Vasseur a glissé un tuyau à Keller"); r = "… Tu me le paieras. Un jour, tu me le paieras."
		"ch2a": retenir(qui, 35.0, "Un associé qui sait se tenir"); Bandes.etat("cercle").haine = 0.0; r = "Alors à ce soir. Et changez de chemise."
		"ch2b": retenir(qui, -45.0, "Il a refusé ma main"); Bandes.hair("cercle", 45.0); for q in ["Les Hauts", "Centre d’affaires"]: Territoire.gagner(q, 30.0)
		"ch3a":
			if not Empire.payer(60000.0, false, "sale"): return ""
			retenir(qui, 10.0, "J’ai pris son argent. J’en dors mal"); v.enquete = {"x": 0.0, "notes": []}; r = "Je ne t’ai jamais vu. Et tu ne m’as jamais vue."
		"ch3b": retenir(qui, 5.0, "Il m’a donné un commissaire"); retenir("vasseur", -50.0, "Il m’a vendu"); v.enquete = {"x": 0.0, "notes": []}; r = "Un commissaire contre un voyou. Bon échange. Pour l’instant."
		"ch4a": H().fini = true; r = "Alors viens. Et ne regarde pas en arrière."
		"ch4b": H().fini = true; r = "Je savais que tu dirais ça. Bonne chance, patron."
		"borgnea": retenir(qui, 20.0, "Il m’a pris ma rue, puis il m’a donné du travail"); Usine.gens()["borgne"] = {"n": "Le Borgne", "mod": "Meshy_Male_Borgne", "coul": "", "poste": "garde", "tal": 3, "paye": 260.0, "trait": "ambitieux", "moral": 60.0, "jour": int(v.jour), "retards": 0, "mem": "« Avant, c’était moi le chef. »", "id": "borgne"} if Usine.a_moi() else {}; r = "Travailler pour toi… On aura tout vu."
		"borgneb":
			if not Empire.payer(2000.0, false, "sale"): return ""
			retenir(qui, 5.0, "Il m’a payé le train"); Bandes.hair("loups", -30.0); r = "Tu n’entendras plus parler de moi."
		"borgnec": retenir(qui, -50.0, "Il s’est moqué de moi dans ma propre rue"); Bandes.hair("loups", 40.0); r = "Je l’ai bien regardée. Je reviens la chercher."
		"fenneca":
			if not Empire.payer(500.0, false, "sale"): return ""
			retenir(qui, 40.0, "Il m’a aidé quand je n’avais rien"); r = "Je te le rendrai. Tu verras."
		"fennecb": retenir(qui, -35.0, "Il m’a laissé dormir dehors"); r = "D’accord. Je m’en souviendrai."
		"fennec2a": retenir(qui, 10.0, "On est quittes, et on est amis"); var x := 2500.0 * (1 + Progression.palier()); Empire.sale(x); r = "%s. C’est peu, à côté d’un lit." % Campagne.eur(x)
		"fennec3a":
			if not Empire.payer(800.0, false, "sale"): return ""
			retenir(qui, 40.0, "Il s’est rattrapé"); Empire.dossier(-10.0); r = "J’irai dire que je me suis trompé."
		"fennec3b": retenir(qui, -30.0, "Il m’a menacé"); Empire.dossier(12.0, "Fennec a parlé"); r = "C’est toi qui vas regretter."
		"tareka": retenir(qui, 30.0, "Il a payé pour ma mère"); for k in Empire.POINTS: v.points[k].clients = minf(1.0, v.points[k].clients + 0.12)
		"tarekb": retenir(qui, -5.0, "Il compte chaque billet"); Empire.sale(800.0); r = "Demain. Promis."
		"tarekc": retenir(qui, -40.0, "Il m’a jeté à la rue"); Empire.dossier(8.0, "Tarek a témoigné"); var L := Empire.POINTS.keys().filter(func(k): return v.points[k].equipe > 0); if L: v.points[L[0]].equipe -= 1; v.points[L[0]].a_moi = v.points[L[0]].equipe > 0
		"linaa": retenir(qui, 25.0, "Il m’a raconté la prison"); for q in Territoire.Q: Territoire.gagner(q, 6.0)
		"linab": retenir(qui, 10.0, "Il m’a donné un commissaire en première page"); retenir("vasseur", -25.0, "Il m’a mis dans le journal"); Empire.dossier(-15.0); r = "Un commissaire ? Voilà qui se vend."
		"linac": retenir(qui, -30.0, "Il a voulu me faire taire"); Empire.dossier(14.0, "Un article de Lina"); r = "Vous savez que ça me donne juste envie d’écrire ?"
		"vasseur2a":
			if not Empire.payer(cadeau(), false, "sale"): return ""
			retenir(qui, 15.0, "Il n’a pas oublié ma fille"); Empire.dossier(-12.0); for q in v.chaleur: v.chaleur[q] = maxf(0.0, v.chaleur[q] - 25.0)
		"vasseur2b": retenir(qui, -25.0, "Même pas un mot pour ma fille"); Empire.dossier(10.0, "Vasseur ne te couvre plus"); r = "Bien. Très bien."
		"keller2a": retenir(qui, 5.0, "Poli. Donc coupable"); Empire.dossier(-3.0); r = "Sans sucre. Et je vous surveille."
		"keller2b": retenir(qui, -5.0, "Sûr de lui. Ça se paie"); Empire.dossier(5.0, "Il m’a défiée dans la rue"); r = "Pas encore."
	if r == "": r = {"tarek": "Merci, patron. Merci.", "lina": "C’est mieux que des photos.", "sorel": "Quel dommage. Vous auriez été élégant.", "vasseur": "Elle sera ravie."}.get(qui, "On se reverra.")
	v.rencontre = null; v.recents[id] = int(v.jour)
	if id.begins_with("ch"):
		H().choix[str(id.trim_prefix("ch"))] = c; if H().ch < CH.size() - 1: H().ch = int(H().ch) + 1
		Progression.gang(100.0)
	Campagne.garder(); return r
static func cadeau() -> float: return 1500.0 * (1 + Progression.palier())
static func silence() -> float: return 0.25 if a(1, "b") else (2.0 if a(3, "b") else 1.0)      # ce que coûte le commissaire

# ───── l'enquête
const PESE := {"vol_voiture": 0.3, "maison": 0.8, "fourgon": 7.0, "fuite": 1.2, "bande": 0.7, "cartel": 1.5, "vip": 0.5, "taule": 0.0}
static func compte(source: String) -> void: if PESE.has(source) and Campagne.C.get("ville") is Dictionary and Campagne.C.ville.has("enquete"): Empire.dossier(PESE[source])
static func stade() -> String: var x: float = Empire.V().enquete.x; return "Elle ne connaît pas ton nom" if x < 20 else ("Elle a une photo de toi" if x < 45 else ("Elle interroge tes hommes" if x < 70 else ("Elle prépare une perquisition" if x < 100 else "Elle a son mandat")))
static func temoin() -> float: return roundf((900.0 + 60.0 * Empire.V().enquete.x) * (1 + Progression.palier()) / 100.0) * 100.0
static func faux_temoin() -> bool:
	if int(Empire.V().temoin_j) == int(Empire.V().jour) or not Empire.payer(temoin(), false, "sale"): return false
	Empire.V().temoin_j = int(Empire.V().jour); Empire.dossier(-16.0); Campagne.garder(); return true
static func resume(r: Dictionary) -> void:
	if attend(): r.ce_soir.push_front("%s t’attend" % GENS[SCENES[attend().id][0]][0])
	if Empire.V().enquete.x >= 45: r.chaud.append("Keller : %s" % stade().to_lower())
