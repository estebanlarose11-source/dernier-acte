class_name Souches extends RefCounted
## Ce qu'on choisit avant de produire : la graine de chaque pot, la gamme de chaque lot, et les étapes d'un lot. Que des nombres, tous en tête ; tout est inventé, il n'y a aucune recette.
## Rien n'est gratuit : ce qui donne beaucoup se vend moins cher, ce qui se vend cher pousse lentement, a soif ou demande du métier.
const H := {   # nom, prix, heures, rendement, qualité en plus ou en moins, soif, niveau de métier demandé, produit, ce qu'il faut savoir
	"classique": ["Classique", 45.0, 8.0, 1.0, 0.0, 1.0, 1, "herbe", "La plante de tous les débuts : rien à redire, rien d’exceptionnel."],
	"geante": ["Géante des Marais", 40.0, 9.0, 1.65, -0.14, 1.2, 1, "herbe", "Énorme récolte, mais plus légère : elle se vend moins cher."],
	"eclair": ["Éclair", 60.0, 5.0, 0.75, -0.03, 1.0, 1, "herbe", "Prête en cinq heures. Petite récolte."],
	"givree": ["Givrée", 95.0, 10.0, 0.68, 0.20, 1.1, 2, "herbe", "Peu de fleurs, mais très fortes : les beaux quartiers se l’arrachent."],
	"royale": ["Royale noire", 160.0, 13.0, 0.85, 0.30, 1.5, 3, "herbe", "La meilleure. Longue, fragile, toujours soif."],
	"champi": ["Champignons", 70.0, 6.0, 0.60, 0.05, 1.3, 1, "champi", "Des pieds de champignons. À vendre, ou à manger : tu verras des choses."]}
const GAMMES := {   # nom, quantité, qualité, durée, niveau de métier, ce qu'il faut savoir
	"cocaine": {"normale": ["Courante", 1.0, 0.0, 1.0, 1, "L’équilibre."], "rue": ["Pour la rue", 1.4, -0.15, 0.8, 1, "Beaucoup de doses, vite, mais les clients exigeants râlent."], "nacre": ["Nacrée", 0.70, 0.18, 1.5, 2, "Peu de doses, hors de prix. Elle demande du temps."]},
	"ecstasy": {"normale": ["Courante", 1.0, 0.0, 1.0, 1, "L’équilibre."], "volume": ["Grande série", 1.45, -0.15, 0.8, 1, "Pour les grosses soirées : beaucoup de cachets, assez faibles."], "diamant": ["Diamant", 0.65, 0.20, 1.5, 2, "Une petite série très forte, pour les clubs chics."]}}
## un lot, étape par étape : [nom, les gestes à la main (tactile.gd), heures d'attente après, ce qui se passe pendant ce temps]
const ETAPES := {
	"cocaine": [["Préparer la base", ["verser", "remuer"], 1.0, "Ça repose"], ["Étaler sur les plaques", ["etaler"], 2.0, "Ça sèche"], ["Presser et emballer", ["presser"], 0.0, ""]],
	"ecstasy": [["Remplir la machine", ["verser", "remuer"], 1.0, "Ça se mélange"], ["Régler la machine", ["regler"], 1.0, "La machine tourne"], ["Trier les cachets", ["trier"], 0.0, ""]]}
const NB := 3                  # étapes par lot
const OUBLI := 8               # heures avant qu'un lot laissé en plan s'abîme
const COUPE := ["effeuiller", "verser"]     # les gestes de la récolte
static func ouverte(v: String, m: int) -> bool: return H.has(v) and m >= int(H[v][6])
static func mat(v: String) -> String: return "herbe" if v == "classique" else "g_" + v     # où sont rangées les graines dans Usine.U(w).mat ; les plants d'avant sont des « classiques »
static func de(b: Dictionary) -> String: var v: String = b.get("v", "classique"); return v if H.has(v) else "classique"
static func produit(v: String) -> String: return H[v][7]
static func gamme(d: String, v: String) -> Array: return GAMMES[d].get(v, GAMMES[d].normale)
## deux barres faciles à comparer dans les menus : la récolte et la qualité, de 0 à 1
static func barres(v: String) -> Array: return [clampf(H[v][3] / 1.65, 0.05, 1.0), clampf(0.45 + H[v][4] * 1.8, 0.05, 1.0), clampf(1.0 - (H[v][2] - 4.0) / 10.0, 0.05, 1.0)]
