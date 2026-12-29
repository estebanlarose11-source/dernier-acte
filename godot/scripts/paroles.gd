class_name Paroles extends RefCounted
## Ce que disent les gens de la ville, avec leur voix. Les phrases entre « » de tous les menus et des passants sont enregistrées par tools/art/voix.py (liste : tools/art/paroles.py) ;
## data/paroles.json dit quelles voix existent pour chaque phrase : un nom (« Sacha »), ou des voix de passants f1 à f3 (elles) et h1 à h4 (eux).
const RUE := {
	"seul": ["Allô ? Oui, je suis dans la rue, là. Je te rappelle.", "Non mais attends, il a dit quoi exactement ?", "J’arrive dans dix minutes. Un quart d’heure, max.", "Oui maman. Oui, j’ai mangé.", "Tu l’as vu le match hier soir ?", "Je te jure, il m’a regardé, et il est parti avec ma voiture !", "Le loyer a encore augmenté. Je ne sais plus comment faire.", "On se retrouve au casino ? D’accord, mais je ne joue pas."],
	"duo": [["T’as entendu ? Ils ont encore braqué une bijouterie.", "Dans ce quartier ? Je n’y crois pas."], ["Mon voisin s’est acheté une montre à trente mille euros.", "Avec son salaire de livreur ? Bien sûr."], ["Tu viens samedi ? Il y a un combat, il paraît.", "Quel combat ? Je n’ai rien entendu, moi."], ["La police est partout en ce moment.", "Il serait temps. Ils ont volé trois voitures dans ma rue."], ["J’ai tout perdu au casino. Tout.", "Je te l’avais dit. C’est toujours la maison qui gagne."], ["Tu connais quelqu’un qui vend un appartement ?", "Avec vue sur le lac ? Faut braquer une banque."], ["Le club a changé de patron, non ?", "Oui. Et maintenant, tout le monde paie."], ["Ils disent que la banque est imprenable.", "Ils disent toujours ça, avant."]],
	"arme": ["Il a une arme !", "Oh mon Dieu, il est armé !", "Couchez-vous !", "Courez ! Courez !", "Appelez la police, vite !"],
	"tir": ["Ça tire ! Ça tire !", "Ne me tirez pas dessus !", "Mettez-vous à l’abri !"],
	"auto": ["Tu ne peux pas faire attention ?", "Espèce de chauffard !", "Hé ! Il y a des gens, ici !", "J’ai noté ta plaque !"],
	"vol": ["Hé ! C’est ma voiture !", "Arrêtez-le, il vole une voiture !"]}
const POLICE := {
	"cours": ["Arrêtez-vous ! Police !", "Il s’enfuit, il s’enfuit !", "Pas un geste ! À terre !", "Je le vois ! Il est là !", "Coupez-lui la route !"],
	"auto": ["Ici la police. Arrêtez votre véhicule.", "Garez-vous sur le côté, immédiatement !", "Dernier avertissement : arrêtez-vous !"],
	"feu": ["Il est armé ! Mettez-vous à couvert !", "Lâchez votre arme !", "On nous tire dessus, demandons des renforts !"],
	"pris": ["C’est fini pour vous. Les mains dans le dos.", "Vous avez le droit de garder le silence. Profitez-en."],
	"perdu": ["On l’a perdu. Restez dans le secteur.", "Il ne peut pas être loin. Cherchez partout."]}
static var _j := {}
static func liste() -> Dictionary:
	if _j.is_empty(): _j = JSON.parse_string(FileAccess.get_file_as_string("res://data/paroles.json")) if FileAccess.file_exists("res://data/paroles.json") else {"": []}
	return _j
## la phrase dite dans un texte affiché : ce qui est entre « », ou le texte entier
static func phrase(t: String) -> String: return (t.get_slice("«", 1).get_slice("»", 0) if "«" in t else t).strip_edges()
## la voix qui convient : celle de la personne si elle est enregistrée, sinon une voix du bon sexe, toujours la même pour le même passant
static func voix(x: String, qui := "", femme = null, graine := 0) -> String:
	var L: Array = liste().get(x, []); if L.is_empty(): return ""
	for v in L: if v == qui: return v
	var anon := func(v): return v.length() == 2 and v[1].is_valid_int()
	if qui != "" and L.any(anon): L = L.filter(anon)
	var B := L.filter(func(v): return femme == null or not (v.length() == 2 and v[1].is_valid_int()) or v[0] == ("f" if femme else "h"))
	return "" if B.is_empty() else B[absi(graine) % B.size()]
## elle ou lui, d'après le prénom ; null si on ne sait pas
static func femme(qui: String) -> Variant:
	if qui in Usine.NOMS[true] or qui in Nuits.PRENOMS[true] or qui in ["Léa", "Sonia", "Carla", "Nina"]: return true
	if qui in Usine.NOMS[false] or qui in Nuits.PRENOMS[false] or qui in ["Dany", "Marco"]: return false
	return null
