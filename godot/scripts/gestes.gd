class_name Gestes extends RefCounted
## Tous les gestes de tous les jours, vus par les yeux comme de dos : les deux mains, l'objet tenu, la caméra qui accompagne.
## Un geste = une entrée de G. Les mains : [seconde, où (repère du personnage : x sa gauche, y le haut, z devant), vers où partent les doigts, vers où est le pouce, comment elles serrent].
## cam : [seconde, décalage de la tête, hauteur du regard, côté, penché, zoom] ; obj : [objet, main, de, à, décalage, tourné, taille] ; sons : [seconde, nom] ; dos : [seconde, buste, tête]
## Lancer : Pieton.fait("prend") (sans s'arrêter) ou j.an = "sniffe" (sur place). Nouveau geste : l'ajouter ici, puis `--vueint=expo_gestes`.
const OUVERT := 0
const POING := 1
const PINCE := 2
const VERRE := 3
const INDEX := 4
const PLAT := 5
const DOIGTS := [[0.15, 0.18, 0.18, 0.20, 0.25], [0.45, 1.45, 1.45, 1.45, 1.45], [0.35, 0.62, 0.70, 0.95, 1.10], [0.20, 0.80, 0.85, 0.90, 0.95], [0.60, 0.05, 1.35, 1.40, 1.40], [0.0, 0.04, 0.04, 0.04, 0.06]]
const X := Vector3(1, 0, 0); const Y := Vector3(0, 1, 0); const Z := Vector3(0, 0, 1)
const PD := Vector3(-0.24, 0.94, 0.14)     # la poche droite, la gauche
const PG := Vector3(0.24, 0.94, 0.14)
const G := {
	"sniffe": {"levre": ["paille", "RL", "nez", [[0.6, 1.0, 1.95, 2.25]]], "d": 3.6, "stop": true, "orbite": 2.2,
		"L": [[0.0, PG, -X, Z, PLAT], [0.55, Vector3(0.10, 1.24, 0.37), Vector3(-1, 0, 0.15), Z, PLAT], [2.05, Vector3(0.10, 1.26, 0.35), Vector3(-1, 0, 0.15), Z, PLAT], [2.7, Vector3(0.24, 1.02, 0.28), Vector3(-1, 0, 0.4), Z, PLAT], [3.6, PG, -X, Z, PLAT]],
		"R": [[0.0, PD, Z, Y, PINCE], [0.35, PD, Z, Y, PINCE], [1.0, Vector3(-0.03, 1.40, 0.33), Vector3(0.75, 0.35, 0.5), Vector3(-0.2, 0.75, -0.6), PINCE], [1.25, Vector3(-0.02, 1.375, 0.33), Vector3(0.75, 0.35, 0.5), Vector3(-0.2, 0.75, -0.6), PINCE], [1.95, Vector3(0.08, 1.375, 0.33), Vector3(0.75, 0.35, 0.5), Vector3(-0.2, 0.75, -0.6), PINCE], [2.35, Vector3(-0.12, 1.36, 0.36), Vector3(0.75, 0.35, 0.5), Vector3(-0.2, 0.75, -0.6), PINCE], [2.7, Vector3(-0.01, 1.535, 0.24), Vector3(0.95, 0.25, 0.1), Vector3(0, 0.6, 0.8), INDEX], [3.05, Vector3(-0.045, 1.53, 0.24), Vector3(0.95, 0.25, 0.1), Vector3(0, 0.6, 0.8), INDEX], [3.6, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.6, Vector3(0, -0.03, 0.03), -0.62, 0.05, 0.0, -4.0], [1.2, Vector3(0, -0.10, 0.07), -0.80, 0.08, 0.03, -9.0], [1.95, Vector3(0, -0.10, 0.07), -0.80, -0.08, 0.05, -10.0], [2.25, Vector3(0, 0.03, -0.05), 0.42, 0.0, -0.05, 9.0], [2.75, Vector3(0, 0.0, -0.02), 0.12, 0.05, 0.03, 5.0], [3.6, Vector3.ZERO, 0.0, 0.0, 0.0, 3.0]],
		"obj": [["miroir", "L", 0.15, 3.1, Vector3(0.02, 0, 0.022), Vector3.ZERO, [[0, 1.0]]], ["trace", "L", 0.15, 3.1, Vector3(0.02, 0, 0.027), Vector3.ZERO, [[0, 1.0], [1.25, 1.0], [1.95, 0.02]]], ["paille", "r", 0.6, 2.5, Vector3(0.0, 0.028, 0.0), Vector3.ZERO, [[0, 1.0]]]],
		"sons": [[0.2, "zip"], [1.25, "renifle"], [2.65, "renifle_court"]], "dos": [[0, 0, 0], [0.6, 0.10, 0.25], [1.95, 0.22, 0.30], [2.3, -0.12, -0.35], [3.0, 0.0, 0.0]]},
	"fume": {"levre": ["joint", "R", "bas", [[0.1, 0.55, 2.3, 2.7], [3.7, 4.1, 4.9, 5.25]]], "d": 6.0, "lent": true, "orbite": 2.2,
		"R": [[0.0, PD, Z, Y, PINCE], [0.55, Vector3(-0.045, 1.545, 0.205), Vector3(0.55, 0.8, 0.12), Vector3(-0.8, 0.55, 0), PINCE], [2.3, Vector3(-0.045, 1.545, 0.205), Vector3(0.55, 0.8, 0.12), Vector3(-0.8, 0.55, 0), PINCE], [2.75, Vector3(-0.20, 1.30, 0.36), Vector3(0.45, 0.75, 0.5), Vector3(-0.8, 0.55, 0), PINCE], [3.7, Vector3(-0.20, 1.29, 0.36), Vector3(0.45, 0.75, 0.5), Vector3(-0.8, 0.55, 0), PINCE], [4.1, Vector3(-0.045, 1.545, 0.205), Vector3(0.55, 0.8, 0.12), Vector3(-0.8, 0.55, 0), PINCE], [4.9, Vector3(-0.045, 1.545, 0.205), Vector3(0.55, 0.8, 0.12), Vector3(-0.8, 0.55, 0), PINCE], [5.3, Vector3(-0.24, 1.22, 0.34), Vector3(0.45, 0.6, 0.6), Vector3(-0.8, 0.55, 0), PINCE], [6.0, PD, Z, Y, OUVERT]],
		"L": [[0.0, PG, Z, Y, POING], [0.35, PG, Z, Y, POING], [0.85, Vector3(0.075, 1.475, 0.31), Vector3(-0.7, 0.1, 0.6), Y, POING], [1.65, Vector3(0.075, 1.475, 0.31), Vector3(-0.7, 0.1, 0.6), Y, POING], [2.2, PG, Z, Y, POING]], "Lfin": 2.2,
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.7, Vector3(0, -0.01, 0), -0.34, 0.03, 0.02, -4.0], [1.6, Vector3(0, 0, 0), -0.24, 0.02, 0.02, -6.0], [2.6, Vector3(0, 0.012, -0.02), 0.16, 0.0, -0.02, 0.0], [3.6, Vector3(0, 0, 0), 0.02, 0.0, 0.0, 0.0], [4.3, Vector3(0, 0, 0), -0.10, 0.02, 0.02, -3.0], [5.3, Vector3(0, 0.012, -0.02), 0.18, 0.0, -0.02, 0.0], [6.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["joint", "r", 0.25, 5.7, Vector3(0.022, 0.012, 0.030), Vector3(PI / 2, 0, 0), [[0, 1.0]]], ["briquet", "L", 0.4, 2.0, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, [[0, 1.0]]], ["flamme", "L", 0.95, 1.6, Vector3(0.0, 0.072, 0.0), Vector3.ZERO, [[0.95, 0.4], [1.05, 1.0]]]],
		"braise": [[1.0, 2.2], [4.1, 4.9]], "fumee": [[2.45, 3.5], [5.0, 5.9]],
		"sons": [[0.95, "briquet"], [1.3, "inspire"], [2.4, "souffle"], [4.15, "inspire"], [5.0, "souffle"]], "dos": [[0, 0, 0], [0.9, 0.04, 0.16], [2.6, -0.05, -0.18], [3.6, 0, 0], [5.2, -0.05, -0.18], [6.0, 0, 0]]},
	"boit": {"levre": ["bouteille", "R", "haut", [[1.05, 1.45, 2.45, 2.8]]], "d": 3.4, "lent": true, "orbite": 2.2,
		"R": [[0.0, PD, Z, Y, VERRE], [0.55, Vector3(-0.12, 1.28, 0.36), Vector3(0.25, 0, 1), Y, VERRE], [1.05, Vector3(-0.12, 1.29, 0.36), Vector3(0.25, 0, 1), Y, VERRE], [1.45, Vector3(-0.035, 1.605, 0.335), Vector3(0.1, 0.97, -0.10), Vector3(0.08, 0.05, -1), VERRE], [2.45, Vector3(-0.03, 1.68, 0.315), Vector3(0.1, 0.80, -0.60), Vector3(0.08, -0.60, -0.80), VERRE], [2.85, Vector3(-0.18, 1.22, 0.34), Vector3(0.2, 0, 1), Y, VERRE], [3.4, PD, Z, Y, VERRE]],
		"L": [[0.0, PG, Z, Y, OUVERT], [0.55, Vector3(-0.09, 1.475, 0.36), Vector3(-0.9, 0.1, 0.3), Y, PINCE], [0.95, Vector3(-0.07, 1.485, 0.35), Vector3(-0.6, 0.1, 0.7), Y, PINCE], [1.35, Vector3(0.24, 1.05, 0.25), Z, Y, OUVERT]], "Lfin": 1.35,
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.6, Vector3(0, -0.01, 0), -0.42, -0.06, 0.0, -3.0], [1.05, Vector3(0, -0.01, 0), -0.38, -0.05, 0.0, -3.0], [1.6, Vector3(0, 0.0, -0.03), 0.22, 0.0, 0.0, 0.0], [2.45, Vector3(0, 0.01, -0.06), 0.50, 0.0, 0.03, 2.0], [2.9, Vector3(0, -0.02, 0.02), -0.12, 0.0, 0.0, 0.0], [3.4, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["bouteille", "R", 0.2, 3.2, Vector3(0.0, -0.11, 0.0), Vector3.ZERO, [[0, 1.0]]]],
		"sons": [[0.7, "bouchon"], [1.6, "avale"], [1.95, "avale"], [2.3, "avale"]], "dos": [[0, 0, 0], [0.8, 0.04, 0.12], [1.6, -0.04, -0.20], [2.45, -0.10, -0.42], [3.0, 0, 0]]},
	"trinque": {"levre": ["chose", "R", "bord", [[0.5, 0.95, 1.9, 2.25]]], "d": 2.8, "lent": true, "orbite": 2.0,
		"R": [[0.0, Vector3(-0.18, 1.06, 0.42), Vector3(0.2, 0, 1), Y, VERRE], [0.5, Vector3(-0.10, 1.34, 0.42), Vector3(0.2, 0, 1), Y, VERRE], [0.95, Vector3(-0.035, 1.53, 0.275), Vector3(0.15, 0.45, 0.88), Vector3(0.08, 0.88, -0.45), VERRE], [1.9, Vector3(-0.03, 1.575, 0.265), Vector3(0.1, 0.92, 0.38), Vector3(0.08, 0.38, -0.92), VERRE], [2.3, Vector3(-0.18, 1.12, 0.42), Vector3(0.2, 0, 1), Y, VERRE], [2.8, Vector3(-0.22, 1.0, 0.36), Vector3(0.2, 0, 1), Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.01, 0), -0.34, 0.0, 0.0, -2.0], [1.0, Vector3(0, 0.0, -0.02), 0.05, 0.0, 0.0, 0.0], [1.9, Vector3(0, 0.01, -0.05), 0.42, 0.0, 0.03, 2.0], [2.3, Vector3(0, -0.01, 0), -0.2, 0.0, 0.0, 0.0], [2.8, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["chose", "R", 0.0, 2.6, Vector3(0.0, -0.045, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[1.05, "avale"], [1.5, "avale"], [2.35, "verre_pose"]], "dos": [[0, 0, 0], [1.0, -0.02, -0.12], [1.9, -0.08, -0.38], [2.5, 0, 0]]},
	"mange": {"levre": ["manger", "RL", "coeur", [[0.6, 0.95, 1.2, 1.5], [2.1, 2.4, 2.65, 2.95], [3.45, 3.75, 3.85, 4.2]]], "d": 4.6, "lent": true, "orbite": 2.2,
		"R": [[0.0, PD, Z, Y, VERRE], [0.55, Vector3(-0.062, 1.33, 0.36), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [0.95, Vector3(-0.062, 1.495, 0.262), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [1.2, Vector3(-0.062, 1.495, 0.262), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [1.5, Vector3(-0.062, 1.36, 0.36), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [2.1, Vector3(-0.062, 1.36, 0.36), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [2.4, Vector3(-0.055, 1.495, 0.25), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [2.65, Vector3(-0.055, 1.495, 0.25), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [2.95, Vector3(-0.055, 1.37, 0.35), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), VERRE], [3.5, Vector3(-0.045, 1.37, 0.35), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), PINCE], [3.8, Vector3(-0.03, 1.51, 0.22), Vector3(0.25, 0.35, 0.9), Vector3(0.1, 0.9, -0.35), PINCE], [4.6, PD, Z, Y, OUVERT]], "miroir": true,
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.6, Vector3(0, -0.01, 0), -0.44, 0.0, 0.0, -3.0], [1.05, Vector3(0, -0.03, 0.03), -0.26, 0.0, 0.0, -5.0], [1.5, Vector3(0, 0.0, 0), -0.34, 0.03, 0.02, -2.0], [1.8, Vector3(0, -0.008, 0), -0.36, 0.0, -0.01, -2.0], [2.1, Vector3(0, 0.0, 0), -0.34, 0.0, 0.01, -2.0], [2.5, Vector3(0, -0.03, 0.03), -0.26, 0.0, 0.0, -5.0], [3.0, Vector3(0, 0.0, 0), -0.32, -0.03, -0.02, -2.0], [3.8, Vector3(0, -0.02, 0.02), -0.16, 0.0, 0.0, -3.0], [4.6, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["manger", "M", 0.2, 3.85, Vector3(0.0, -0.045, 0.0), Vector3.ZERO, [[0, 1.0], [1.1, 1.0], [1.14, 0.84], [2.5, 0.84], [2.54, 0.62], [3.7, 0.62], [3.8, 0.35]]]], "sons": [[1.1, "croque"], [2.5, "croque"], [3.8, "avale"]], "dos": [[0, 0, 0], [0.6, 0.05, 0.12], [1.05, 0.12, 0.10], [1.5, 0.04, 0.05], [1.65, 0.04, 0.10], [1.8, 0.04, 0.05], [1.95, 0.04, 0.10], [2.1, 0.04, 0.05], [2.5, 0.12, 0.10], [3.0, 0.04, 0.05], [3.2, 0.04, 0.10], [3.4, 0.04, 0.05], [4.4, 0, 0]]},
	"avale": {"levre": ["cachet", "R", "coeur", [[0.75, 1.12, 1.35, 1.6]]], "d": 2.3, "orbite": 2.0,
		"L": [[0.0, PG, -X, Z, VERRE], [0.45, Vector3(0.08, 1.27, 0.36), Vector3(-1, 0, 0.25), Z, VERRE], [0.9, Vector3(0.09, 1.27, 0.36), Vector3(-1, 0, 0.25), Z, VERRE], [1.5, PG, -X, Z, VERRE]], "Lfin": 1.5,
		"R": [[0.0, PD, Z, Y, PINCE], [0.45, Vector3(0.0, 1.38, 0.35), Vector3(0.6, -0.55, 0.45), Vector3(-0.2, 0.6, 0.6), PINCE], [0.7, Vector3(0.02, 1.35, 0.35), Vector3(0.6, -0.55, 0.45), Vector3(-0.2, 0.6, 0.6), PINCE], [1.15, Vector3(-0.045, 1.535, 0.215), Vector3(0.6, 0.55, -0.5), Vector3(-0.5, 0.7, 0.2), PINCE], [1.35, Vector3(-0.03, 1.545, 0.205), Vector3(0.6, 0.55, -0.5), Vector3(-0.5, 0.7, 0.2), OUVERT], [2.3, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.02, 0.02), -0.60, 0.0, 0.0, -6.0], [0.8, Vector3(0, -0.02, 0.02), -0.60, 0.0, 0.0, -7.0], [1.3, Vector3(0, 0.01, -0.03), 0.10, 0.0, 0.0, 0.0], [1.6, Vector3(0, 0.02, -0.05), 0.48, 0.0, 0.02, 2.0], [2.3, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["boite", "L", 0.12, 1.4, Vector3(0.03, 0, 0.03), Vector3(PI / 2, 0, 0), [[0, 1.0]]], ["cachet", "r", 0.6, 1.3, Vector3(0.004, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.3, "cachets"], [1.6, "avale"]], "dos": [[0, 0, 0], [0.5, 0.05, 0.2], [1.6, -0.08, -0.4], [2.2, 0, 0]]},
	"bande": {"tours": [0.75, 2.35], "d": 3.0, "stop": true, "orbite": 1.6,
		"L": [[0.0, PG, Z, Y, OUVERT], [0.5, Vector3(0.03, 1.22, 0.44), Vector3(-0.9, 0.2, 0.35), Vector3(0.1, 0.9, 0.2), POING], [2.5, Vector3(0.03, 1.23, 0.44), Vector3(-0.9, 0.2, 0.35), Vector3(0.1, 0.9, 0.2), POING], [3.0, PG, Z, Y, OUVERT]],
		"R": [[0.0, PD, Z, Y, VERRE], [0.55, Vector3(0.12, 1.30, 0.32), Vector3(0.6, -0.6, 0.5), Vector3(-0.4, 0.4, 0.8), VERRE], [0.8, Vector3(0.14, 1.12, 0.38), Vector3(0.6, 0.2, 0.7), Vector3(-0.4, 0.8, 0.0), VERRE], [1.05, Vector3(0.13, 1.30, 0.42), Vector3(0.6, -0.6, 0.5), Vector3(-0.4, 0.4, 0.8), VERRE], [1.3, Vector3(0.12, 1.12, 0.36), Vector3(0.6, 0.2, 0.7), Vector3(-0.4, 0.8, 0.0), VERRE], [1.55, Vector3(0.11, 1.31, 0.42), Vector3(0.6, -0.6, 0.5), Vector3(-0.4, 0.4, 0.8), VERRE], [1.8, Vector3(0.10, 1.13, 0.36), Vector3(0.6, 0.2, 0.7), Vector3(-0.4, 0.8, 0.0), VERRE], [2.2, Vector3(0.02, 1.30, 0.36), Vector3(0.6, -0.6, 0.5), Vector3(-0.4, 0.4, 0.8), PINCE], [3.0, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.6, Vector3(0, -0.02, 0.0), -0.62, 0.10, 0.0, -4.0], [1.2, Vector3(0, -0.02, 0.0), -0.66, 0.12, 0.03, -6.0], [2.3, Vector3(0, -0.02, 0.0), -0.60, 0.10, -0.02, -6.0], [3.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["rouleau", "R", 0.2, 2.6, Vector3(0.05, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.2, "zip"], [0.8, "sac"], [2.2, "zip"]], "dos": [[0, 0, 0], [0.6, 0.06, 0.28], [2.4, 0.06, 0.28], [3.0, 0, 0]]},
	"prend": {"d": 0.95, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, OUVERT], [0.30, Vector3(-0.1, 1.21, 0.6), Vector3(0.1, -0.25, 1), Vector3(-0.2, 0.9, 0.2), OUVERT], [0.42, Vector3(-0.1, 1.18, 0.6), Vector3(0.1, -0.25, 1), Vector3(-0.2, 0.9, 0.2), VERRE], [0.68, Vector3(-0.12, 1.33, 0.34), Vector3(0.6, 0, 0.6), Y, VERRE], [0.95, PD, Z, Y, VERRE]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.36, Vector3(0, -0.05, 0.07), -0.32, 0.0, 0.015, -3.0], [0.65, Vector3(0, -0.02, 0.02), -0.27, 0.0, -0.01, 0.0], [0.95, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true,
		"obj": [["chose", "R", 0.42, 0.86, Vector3(0.03, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "dos": [[0, 0, 0], [0.36, 0.16, 0.0], [0.95, 0, 0]]},
	"ramasse": {"d": 1.35, "stop": true, "orbite": 0.0, "plie": [[0.0, 0.0], [0.5, 0.42], [0.72, 0.42], [1.25, 0.0]],
		"R": [[0.0, PD, Z, Y, OUVERT], [0.5, Vector3(-0.12, 0.62, 0.52), Vector3(0.1, -0.9, 0.4), Vector3(0, 0.3, 0.9), OUVERT], [0.66, Vector3(-0.12, 0.56, 0.52), Vector3(0.1, -0.9, 0.4), Vector3(0, 0.3, 0.9), VERRE], [1.05, Vector3(-0.12, 1.16, 0.36), Vector3(0.6, 0, 0.6), Y, VERRE], [1.35, PD, Z, Y, VERRE]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.52, 0.12), -0.72, 0.0, 0.03, 0.0], [0.72, Vector3(0, -0.52, 0.12), -0.72, 0.0, 0.03, -3.0], [1.35, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["chose", "R", 0.66, 1.25, Vector3(0.03, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.6, "zip"]], "dos": [[0, 0, 0], [0.5, 0.55, 0.1], [0.72, 0.55, 0.1], [1.3, 0, 0]]},
	"pose": {"d": 0.95, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, VERRE], [0.25, Vector3(-0.13, 1.31, 0.34), Vector3(0.6, 0, 0.6), Y, VERRE], [0.52, Vector3(-0.1, 1.16, 0.6), Vector3(0.1, -0.25, 1), Vector3(-0.2, 0.9, 0.2), VERRE], [0.62, Vector3(-0.1, 1.18, 0.58), Vector3(0.1, -0.25, 1), Vector3(-0.2, 0.9, 0.2), OUVERT], [0.95, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.54, Vector3(0, -0.05, 0.06), -0.34, 0.0, -0.015, -3.0], [0.95, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true,
		"obj": [["chose", "R", 0.10, 0.60, Vector3(0.03, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.55, "sac"]], "dos": [[0, 0, 0], [0.54, 0.16, 0.0], [0.95, 0, 0]]},
	"pousse": {"d": 0.75, "orbite": 0.0,
		"R": [[0.0, Vector3(-0.22, 1.02, 0.22), Vector3(0.1, 0.8, 0.6), Vector3(1, 0, 0), PLAT], [0.24, Vector3(-0.12, 1.18, 0.56), Vector3(0.05, 1, 0.1), Vector3(1, -0.05, 0), PLAT], [0.48, Vector3(-0.08, 1.17, 0.72), Vector3(0.05, 1, 0.1), Vector3(1, -0.05, 0), PLAT], [0.75, Vector3(-0.22, 1.02, 0.22), Vector3(0.1, 0.4, 0.9), Vector3(1, 0, 0), OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.24, Vector3(0, -0.01, 0.0), 0.0, 0.03, 0.0, 0.0], [0.5, Vector3(0, -0.02, 0.10), 0.0, 0.0, 0.02, 3.0], [0.75, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "dos": [[0, 0, 0], [0.48, 0.12, -0.05], [0.75, 0, 0]]},
	"poignee": {"d": 0.7, "orbite": 0.0,
		"L": [[0.0, PG, Z, Y, OUVERT], [0.22, Vector3(0.1, 1.06, 0.52), Vector3(-0.35, 0, 1), Vector3(-0.1, 1, 0), OUVERT], [0.32, Vector3(0.1, 1.06, 0.52), Vector3(-0.35, 0, 1), Vector3(-0.1, 1, 0), POING], [0.55, Vector3(0.26, 1.07, 0.34), Vector3(-0.35, 0, 1), Vector3(-0.1, 1, 0), POING], [0.7, PG, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.3, Vector3(0, -0.05, 0.05), -0.4, 0.10, 0.02, -2.0], [0.7, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "dos": [[0, 0, 0], [0.3, 0.14, 0.1], [0.7, 0, 0]]},
	"crochete": {"d": 1.6, "boucle": 0.0, "stop": true, "orbite": 1.25, "plie": [[0.0, 0.10], [1.6, 0.10]],
		"L": [[0.0, Vector3(0.055, 1.185, 0.45), Vector3(-0.55, 0.1, 0.8), Vector3(-0.4, 0.8, 0.3), PINCE], [0.8, Vector3(0.05, 1.175, 0.45), Vector3(-0.55, 0.1, 0.8), Vector3(-0.35, 0.8, 0.35), PINCE], [1.6, Vector3(0.055, 1.185, 0.45), Vector3(-0.55, 0.1, 0.8), Vector3(-0.4, 0.8, 0.3), PINCE]],
		"R": [[0.0, Vector3(-0.045, 1.21, 0.43), Vector3(0.45, 0, 0.9), Vector3(0.1, 1, 0.1), PINCE], [0.25, Vector3(-0.045, 1.225, 0.45), Vector3(0.45, -0.1, 0.9), Vector3(0.25, 1, 0.1), PINCE], [0.5, Vector3(-0.045, 1.205, 0.44), Vector3(0.45, 0, 0.9), Vector3(-0.05, 1, 0.1), PINCE], [0.85, Vector3(-0.05, 1.22, 0.455), Vector3(0.45, -0.1, 0.9), Vector3(0.3, 1, 0.1), PINCE], [1.15, Vector3(-0.045, 1.2, 0.435), Vector3(0.45, 0, 0.9), Vector3(0.0, 1, 0.1), PINCE], [1.6, Vector3(-0.045, 1.21, 0.43), Vector3(0.45, 0, 0.9), Vector3(0.1, 1, 0.1), PINCE]],
		"cam": [[0.0, Vector3(0, -0.12, 0.06), -0.6, 0.0, 0.0, -10.0], [0.5, Vector3(0.008, -0.125, 0.065), -0.61, 0.015, 0.012, -11.0], [1.1, Vector3(-0.006, -0.12, 0.06), -0.595, -0.012, -0.01, -10.5], [1.6, Vector3(0, -0.12, 0.06), -0.6, 0.0, 0.0, -10.0]],
		"obj": [["crochet", "r", -1, 99, Vector3(0.030, 0.0, 0.0), Vector3(0, 0, -PI / 2), [[0, 1.0]]], ["tendeur", "l", -1, 99, Vector3(0.030, 0.0, 0.0), Vector3(0, 0, -PI / 2), [[0, 1.0]]]], "sons": [[0.25, "crochet"], [0.85, "crochet"], [1.3, "crochet"]], "dos": [[0, 0.14, 0.25], [1.6, 0.14, 0.25]]},
	"perce": {"d": 0.5, "boucle": 0.0, "stop": true, "orbite": 1.25, "tremble": 0.006, "plie": [[0.0, 0.12], [0.5, 0.12]],
		"R": [[0.0, Vector3(-0.085, 1.12, 0.34), Vector3(0.35, 0.25, 0.9), Vector3(-0.1, 0.95, 0.05), POING], [0.25, Vector3(-0.085, 1.122, 0.345), Vector3(0.35, 0.25, 0.9), Vector3(-0.1, 0.95, 0.05), POING], [0.5, Vector3(-0.085, 1.12, 0.34), Vector3(0.35, 0.25, 0.9), Vector3(-0.1, 0.95, 0.05), POING]],
		"L": [[0.0, Vector3(-0.005, 1.10, 0.47), Vector3(-0.6, 0.1, 0.8), Vector3(0.75, 0.35, 0.55), VERRE], [0.5, Vector3(-0.005, 1.10, 0.47), Vector3(-0.6, 0.1, 0.8), Vector3(0.75, 0.35, 0.55), VERRE]],
		"cam": [[0.0, Vector3(0, -0.10, 0.02), -0.56, 0.0, 0.0, -5.0], [0.25, Vector3(0.004, -0.103, 0.02), -0.555, 0.0, 0.004, -5.0], [0.5, Vector3(0, -0.10, 0.02), -0.56, 0.0, 0.0, -5.0]],
		"obj": [["perceuse", "R", -1, 99, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "son": "perceuse", "dos": [[0, 0.20, 0.15], [0.5, 0.20, 0.15]]},
	"fouille": {"d": 1.4, "boucle": 0.0, "stop": true, "orbite": 1.1,
		"R": [[0.0, Vector3(-0.12, 1.1, 0.5), Vector3(0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), OUVERT], [0.35, Vector3(-0.04, 1.04, 0.55), Vector3(0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), VERRE], [0.7, Vector3(-0.17, 1.14, 0.46), Vector3(0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), OUVERT], [1.05, Vector3(-0.1, 1.03, 0.54), Vector3(0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), VERRE], [1.4, Vector3(-0.12, 1.1, 0.5), Vector3(0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), OUVERT]],
		"L": [[0.0, Vector3(0.1, 1.04, 0.52), Vector3(-0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), VERRE], [0.35, Vector3(0.16, 1.13, 0.46), Vector3(-0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), OUVERT], [0.7, Vector3(0.05, 1.04, 0.55), Vector3(-0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), VERRE], [1.05, Vector3(0.14, 1.12, 0.48), Vector3(-0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), OUVERT], [1.4, Vector3(0.1, 1.04, 0.52), Vector3(-0.1, -0.5, 0.85), Vector3(0, 0.8, 0.5), VERRE]],
		"cam": [[0.0, Vector3(0, -0.10, 0.06), -0.7, 0.0, 0.0, -3.0], [0.35, Vector3(-0.02, -0.12, 0.08), -0.74, -0.06, 0.02, -3.0], [1.05, Vector3(0.02, -0.12, 0.08), -0.74, 0.06, -0.02, -3.0], [1.4, Vector3(0, -0.10, 0.06), -0.7, 0.0, 0.0, -3.0]], "sons": [[0.1, "fouille"], [0.8, "fouille"]], "dos": [[0, 0.30, 0.18], [1.4, 0.30, 0.18]]},
	"tape": {"d": 1.2, "boucle": 0.0, "stop": true, "orbite": 1.1,
		"R": [[0.0, Vector3(-0.05, 1.30, 0.44), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.12, Vector3(-0.045, 1.31, 0.485), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.24, Vector3(-0.02, 1.29, 0.44), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.42, Vector3(-0.01, 1.27, 0.485), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.56, Vector3(-0.05, 1.28, 0.44), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.72, Vector3(-0.07, 1.25, 0.485), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [0.86, Vector3(-0.03, 1.28, 0.44), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [1.02, Vector3(-0.03, 1.33, 0.485), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX], [1.2, Vector3(-0.05, 1.30, 0.44), Vector3(0.12, 0.2, 1), Vector3(0.9, 0.3, 0), INDEX]],
		"cam": [[0.0, Vector3(0, -0.04, 0.06), -0.30, 0.0, 0.0, -8.0], [0.6, Vector3(0, -0.045, 0.063), -0.32, 0.01, 0.005, -8.5], [1.2, Vector3(0, -0.04, 0.06), -0.30, 0.0, 0.0, -8.0]], "sons": [[0.12, "touche"], [0.42, "touche"], [0.72, "touche"], [1.02, "touche"]], "dos": [[0, 0.06, 0.12], [1.2, 0.06, 0.12]]},
	"appuie": {"d": 0.8, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, INDEX], [0.3, Vector3(-0.08, 1.29, 0.5), Vector3(0.12, 0.15, 1), Vector3(0.9, 0.3, 0), INDEX], [0.42, Vector3(-0.07, 1.295, 0.57), Vector3(0.12, 0.15, 1), Vector3(0.9, 0.3, 0), INDEX], [0.8, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.42, Vector3(0, -0.02, 0.05), -0.2, 0.0, 0.0, -4.0], [0.8, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "sons": [[0.42, "clic"]], "dos": [[0, 0, 0], [0.42, 0.07, 0.05], [0.8, 0, 0]]},
	"badge": {"d": 1.0, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, PINCE], [0.32, Vector3(-0.09, 1.26, 0.44), Vector3(0.25, 0.3, 0.9), Vector3(0.7, 0.7, 0), PINCE], [0.5, Vector3(-0.08, 1.27, 0.56), Vector3(0.25, 0.3, 0.9), Vector3(0.7, 0.7, 0), PINCE], [0.68, Vector3(-0.08, 1.27, 0.55), Vector3(0.25, 0.3, 0.9), Vector3(0.7, 0.7, 0), PINCE], [1.0, PD, Z, Y, PINCE]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.02, 0.05), -0.26, 0.0, 0.01, -5.0], [1.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "obj": [["carte", "r", 0.12, 0.92, Vector3(0.034, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.55, "clic"]], "dos": [[0, 0, 0], [0.5, 0.07, 0.05], [1.0, 0, 0]]},
	"clef": {"d": 1.1, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, PINCE], [0.32, Vector3(-0.07, 1.16, 0.46), Vector3(0.1, 0, 1), Vector3(0.1, 1, 0), PINCE], [0.48, Vector3(-0.07, 1.16, 0.52), Vector3(0.1, 0, 1), Vector3(0.1, 1, 0), PINCE], [0.72, Vector3(-0.07, 1.16, 0.52), Vector3(0.1, 0, 1), Vector3(1, 0.1, 0), PINCE], [1.1, PD, Z, Y, PINCE]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.06, 0.05), -0.42, 0.0, 0.0, -5.0], [0.75, Vector3(0, -0.06, 0.05), -0.42, 0.0, 0.04, -5.0], [1.1, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "obj": [["cle", "r", 0.12, 1.0, Vector3(0.012, 0.0, 0.0), Vector3(0, 0, -PI / 2), [[0, 1.0]]]], "sons": [[0.2, "cles"], [0.6, "serrure"]], "dos": [[0, 0, 0], [0.5, 0.12, 0.12], [1.1, 0, 0]]},
	"donne": {"d": 1.3, "orbite": 0.9,
		"R": [[0.0, PD, Z, Y, PINCE], [0.35, Vector3(-0.12, 1.25, 0.36), Vector3(0.3, 0.1, 1), Vector3(0.5, 0.8, 0), PINCE], [0.62, Vector3(-0.09, 1.28, 0.62), Vector3(0.2, 0.05, 1), Vector3(0.5, 0.8, 0), PINCE], [0.88, Vector3(-0.09, 1.28, 0.62), Vector3(0.2, 0.05, 1), Vector3(0.5, 0.8, 0), OUVERT], [1.3, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.4, Vector3(0, -0.01, 0.0), -0.36, 0.0, 0.0, -2.0], [0.7, Vector3(0, -0.01, 0.05), -0.26, 0.0, 0.01, -3.0], [1.3, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "souple": true, "obj": [["chose", "r", 0.12, 0.86, Vector3(0.045, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.4, "billets"]], "dos": [[0, 0, 0], [0.62, 0.10, 0.0], [1.3, 0, 0]]},
	"paie": {"d": 2.2, "orbite": 1.2,
		"L": [[0.0, PG, Z, Y, PINCE], [0.4, Vector3(0.055, 1.27, 0.37), Vector3(-0.75, 0.15, 0.65), Vector3(-0.2, 0.9, -0.2), PINCE], [1.35, Vector3(0.055, 1.27, 0.37), Vector3(-0.75, 0.15, 0.65), Vector3(-0.2, 0.9, -0.2), PINCE], [1.8, PG, Z, Y, PINCE]], "Lfin": 1.8,
		"R": [[0.0, PD, Z, Y, PINCE], [0.45, Vector3(0.005, 1.31, 0.38), Vector3(0.7, -0.2, 0.6), Vector3(-0.1, 0.9, 0.3), PINCE], [0.62, Vector3(-0.1, 1.29, 0.41), Vector3(0.7, -0.2, 0.6), Vector3(-0.1, 0.9, 0.3), PINCE], [0.78, Vector3(0.005, 1.31, 0.38), Vector3(0.7, -0.2, 0.6), Vector3(-0.1, 0.9, 0.3), PINCE], [0.95, Vector3(-0.1, 1.29, 0.41), Vector3(0.7, -0.2, 0.6), Vector3(-0.1, 0.9, 0.3), PINCE], [1.1, Vector3(0.005, 1.31, 0.38), Vector3(0.7, -0.2, 0.6), Vector3(-0.1, 0.9, 0.3), PINCE], [1.55, Vector3(-0.09, 1.25, 0.62), Vector3(0.2, 0.05, 1), Vector3(0.5, 0.8, 0), PINCE], [1.78, Vector3(-0.09, 1.25, 0.62), Vector3(0.2, 0.05, 1), Vector3(0.5, 0.8, 0), OUVERT], [2.2, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.45, Vector3(0, -0.02, 0.0), -0.5, 0.0, 0.0, -5.0], [1.1, Vector3(0, -0.02, 0.0), -0.5, 0.02, 0.01, -6.0], [1.6, Vector3(0, -0.01, 0.04), -0.14, 0.0, 0.0, -2.0], [2.2, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]],
		"obj": [["liasse", "l", 0.15, 1.7, Vector3(0.050, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]], ["billet", "r", 0.5, 1.74, Vector3(0.052, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.45, "billets"], [1.1, "billets"]], "dos": [[0, 0, 0], [0.5, 0.05, 0.25], [1.1, 0.05, 0.25], [1.6, 0.08, 0], [2.2, 0, 0]]},
	"telephone": {"d": 1.0, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, VERRE], [0.45, Vector3(-0.07, 1.36, 0.36), Vector3(0.55, 0.75, 0.25), Vector3(-0.6, 0.6, 0), VERRE], [1.0, Vector3(-0.07, 1.36, 0.36), Vector3(0.55, 0.75, 0.25), Vector3(-0.6, 0.6, 0), VERRE]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, -0.01, 0.0), -0.30, 0.0, 0.0, -4.0], [1.0, Vector3(0, -0.01, 0.0), -0.30, 0.0, 0.0, -4.0]], "obj": [["portable", "R", 0.15, 9.0, Vector3(0.03, 0.0, -0.03), Vector3(0, 0, -0.75), [[0, 1.0]]]], "dos": [[0, 0, 0], [0.5, 0.03, 0.2], [1.0, 0.03, 0.2]]},
	"casse": {"d": 0.8, "stop": true, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, POING], [0.28, Vector3(-0.30, 1.66, 0.12), Vector3(0.3, 0.8, 0.3), Vector3(0.1, 0.3, -1), POING], [0.42, Vector3(-0.05, 1.16, 0.62), Vector3(0.5, -0.4, 0.8), Vector3(0.1, 0.8, 0.6), POING], [0.8, PD, Z, Y, POING]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.28, Vector3(0, 0.02, -0.04), 0.06, -0.04, -0.03, 2.0], [0.44, Vector3(0, -0.07, 0.10), -0.24, 0.05, 0.05, -4.0], [0.8, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "obj": [["marteau", "R", 0.08, 0.75, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "dos": [[0, 0, 0], [0.28, -0.10, 0.0], [0.42, 0.25, 0.0], [0.8, 0, 0]]},
	"arrose": {"d": 2.0, "stop": true, "orbite": 1.1,
		"R": [[0.0, PD, Z, Y, POING], [0.4, Vector3(-0.13, 1.10, 0.48), Vector3(0.4, 0, 0.9), Vector3(0, 1, 0), POING], [0.8, Vector3(-0.16, 1.14, 0.52), Vector3(0.4, -0.45, 0.8), Vector3(0, 0.9, 0.5), POING], [1.2, Vector3(0.02, 1.14, 0.54), Vector3(0.4, -0.45, 0.8), Vector3(0, 0.9, 0.5), POING], [1.6, Vector3(-0.14, 1.12, 0.50), Vector3(0.4, -0.45, 0.8), Vector3(0, 0.9, 0.5), POING], [2.0, PD, Z, Y, POING]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.6, Vector3(0, -0.04, 0.03), -0.42, 0.04, 0.0, -2.0], [1.2, Vector3(0, -0.04, 0.03), -0.44, -0.06, 0.0, -2.0], [2.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "obj": [["arrosoir", "R", 0.1, 1.9, Vector3(0.0, -0.13, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.8, "eau"]], "dos": [[0, 0, 0], [0.6, 0.14, 0.1], [1.6, 0.14, 0.1], [2.0, 0, 0]]},
	"habille": {"d": 1.6, "orbite": 2.4, "miroir": true,
		"R": [[0.0, Vector3(-0.16, 1.05, 0.26), Vector3(0.5, 0.6, 0.3), Vector3(-0.4, 0.8, 0.2), PINCE], [0.45, Vector3(-0.09, 1.40, 0.19), Vector3(0.7, 0.5, -0.2), Vector3(-0.5, 0.8, 0.2), PINCE], [0.8, Vector3(-0.11, 1.43, 0.20), Vector3(0.7, 0.5, -0.2), Vector3(-0.5, 0.8, 0.2), PINCE], [1.15, Vector3(-0.09, 1.16, 0.22), Vector3(0.7, 0.1, -0.2), Vector3(-0.1, 0.9, 0.2), PINCE], [1.6, Vector3(-0.22, 0.98, 0.16), Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.5, Vector3(0, 0, 0), -0.55, 0.0, 0.0, 0.0], [1.1, Vector3(0, 0, 0), -0.70, 0.0, 0.0, 0.0], [1.6, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "sons": [[0.4, "zip"]], "dos": [[0, 0, 0], [0.8, -0.03, 0.2], [1.6, 0, 0]]},
	"lance": {"d": 0.95, "stop": true, "orbite": 0.0,
		"R": [[0.0, PD, Z, Y, VERRE], [0.38, Vector3(-0.34, 1.72, -0.10), Vector3(0.1, 0.9, -0.3), Vector3(0.6, 0.2, 0.5), VERRE], [0.56, Vector3(-0.12, 1.72, 0.56), Vector3(0.1, 0.3, 1), Vector3(0.6, 0.8, 0), OUVERT], [0.95, PD, Z, Y, OUVERT]],
		"cam": [[0.0, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0], [0.38, Vector3(0, 0.0, -0.05), 0.12, -0.08, -0.04, 2.0], [0.56, Vector3(0, -0.03, 0.08), -0.05, 0.06, 0.04, 4.0], [0.95, Vector3.ZERO, 0.0, 0.0, 0.0, 0.0]], "obj": [["chose", "R", 0.08, 0.54, Vector3(0.03, 0.0, 0.0), Vector3.ZERO, [[0, 1.0]]]], "sons": [[0.45, "coup"]], "dos": [[0, 0, 0], [0.38, -0.14, -0.05], [0.56, 0.18, 0.0], [0.95, 0, 0]]}}
const L := ["trinque", "mange", "bande", "prend", "ramasse", "pose", "pousse", "poignee", "crochete", "perce", "fouille", "tape", "appuie", "badge", "clef", "paie", "telephone", "casse", "arrose", "habille", "lance"]   # ceux qui n'étaient pas déjà dans Perso.GESTES ; l'ordre compte, il part sur le réseau

const QUAND := {"prend": 0.40, "ramasse": 0.64, "pose": 0.55, "pousse": 0.34, "appuie": 0.40, "badge": 0.55, "clef": 0.70, "casse": 0.42, "paie": 1.6, "lance": 0.55, "arrose": 1.0}   # au bout de combien de temps la chose se fait vraiment
static func duree(k: String) -> float: return G[k].d
## la place dans une liste de clés : [clé d'avant, clé d'après, 0 à 1]
static func _cle(K: Array, t: float) -> Array:
	if t <= K[0][0]: return [K[0], K[0], 0.0]
	for i in range(1, K.size()): if t < K[i][0]: return [K[i - 1], K[i], smoothstep(0.0, 1.0, (t - K[i - 1][0]) / (K[i][0] - K[i - 1][0]))]
	return [K[-1], K[-1], 0.0]
static func _val(K: Array, t: float) -> float: var q := _cle(K, t); return lerpf(q[0][1], q[1][1], q[2])
## combien le geste est là : il arrive et repart en douceur
static func poids(k: String, t: float, fin: float) -> float: return smoothstep(0.0, 0.22, t) * (1.0 - smoothstep(fin - 0.24, fin, t))
## la caméra : [décalage, hauteur du regard, côté, penché, zoom, orbite]
static func camera(k: String, t: float) -> Array:
	var q: Dictionary = G[k]; var c := _cle(q.cam, t); var a: Array = c[0]; var b: Array = c[1]; var x: float = c[2]; var o: Vector3 = (a[1] as Vector3).lerp(b[1], x); if q.has("tremble"): o += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * float(q.tremble)
	return [o, lerpf(a[2], b[2], x), lerpf(a[3], b[3], x), lerpf(a[4], b[4], x), lerpf(a[5], b[5], x), float(q.get("orbite", 0.0))]
static func _doigts(p: Perso, c: String, a: int, b: int, x: float, w: float) -> void:
	for d in 5: for n in ["", "1", "2"]:
		var i := p.sq.find_bone("Bip01 %s Finger%d%s" % [c, d, n]); if i < 0: continue
		p.sq.set_bone_pose_rotation(i, p.sq.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.BACK, lerpf(DOIGTS[a][d], DOIGTS[b][d], x) * w))
	p._ferme = true
static func _nom(k: String, o: String, ce: String) -> String:
	var n: String = ce if o in ["chose", "manger"] else o; return n if n else ("sandwich" if o == "manger" else ("verre" if k == "trinque" else ""))
static func _porte(m: String, mains: Dictionary) -> Transform3D: return mains[m] if m != "M" else Transform3D((mains.R as Transform3D).basis, ((mains.R as Transform3D).origin + (mains.L as Transform3D).origin) / 2.0) if mains.has("L") else mains.R
## la bouche de ce visage, dans le repère de l'os de la tête : sous le bout du nez, à la surface
static var _bouches := {}
static func bouche(p: Perso) -> Vector3:
	if not _bouches.has(p.modele):
		var D := Habits.de(p.modele); var V: PackedVector3Array = D.A[Mesh.ARRAY_VERTEX]; var nez := Vector3(0, 0, -9); var L := Habits._tri(D, Habits.TETE)
		for i in L: if absf(V[i].x) < 0.015 and V[i].z > nez.z: nez = V[i]
		var b := Vector3(0, nez.y - 0.042, nez.z - 0.05); for i in L: if absf(V[i].x) < 0.02 and absf(V[i].y - b.y) < 0.010: b.z = maxf(b.z, V[i].z)
		var sk: Skin = D.skin; for i in sk.get_bind_count(): if sk.get_bind_name(i) == "Bip01 Head": b = sk.get_bind_pose(i) * b
		_bouches[p.modele] = b
	var T := p.global_transform.affine_inverse() * p.sq.global_transform * p.sq.get_bone_global_pose(p.os.Head); return T.origin + T.basis.orthonormalized() * (_bouches[p.modele] as Vector3) * 0.01   # les os comptent en centimètres
static func _aux_levres(p: Perso, q: Dictionary, t: float, ce: String, mains: Dictionary, yeux := false) -> Vector3:
	var w := 0.0; for f in q.levre[3]: w = maxf(w, smoothstep(f[0], f[1], t) * (1.0 - smoothstep(f[2], f[3], t)))
	if w <= 0.0: return Vector3.ZERO
	var o: Array = q.obj.filter(func(x): return x[0] == q.levre[0])[0]; if not (mains.has(o[1]) or o[1] == "M" and mains.has("R")): return Vector3.ZERO
	var i: Node3D = p.objet(_nom("trinque" if o[0] == "chose" else "", o[0], ce)); if i == null: return Vector3.ZERO
	if not i.has_meta("boite"):
		var B := AABB(); var un := true; for c in i.get_children(): if c is MeshInstance3D and c.mesh: var x: AABB = c.transform * c.mesh.get_aabb(); B = x if un else B.merge(x); un = false
		i.set_meta("boite", B)
	var B: AABB = i.get_meta("boite"); var M := _porte(o[1], mains) * Transform3D(Basis.from_euler(o[5]), o[4]); var a := bouche(p); var m := B.get_center()
	if yeux:   # par ses yeux : juste sous l'image, assez loin pour que les mains ne bouchent pas la vue
		var k := p.get_viewport().get_camera_3d() if p.is_inside_tree() else null; if k == null: return Vector3.ZERO
		var T := p.global_transform.affine_inverse() * k.global_transform; var d := -T.basis.z; d.y = 0.0; a = T.origin + d.normalized() * 0.22 + Vector3(0, -0.21, 0)
	var ici: Vector3
	match q.levre[2]:
		"haut": ici = M * Vector3(m.x, B.end.y, m.z)
		"bas": ici = M * Vector3(m.x, B.position.y + 0.006, m.z)
		"nez": ici = M * Vector3(m.x, B.end.y, m.z); a += Vector3(0, 0.030, 0.004)
		"bord": var c := M * Vector3(m.x, B.end.y, m.z); var y := M.basis.y.normalized(); var d := a - c; d -= y * d.dot(y); ici = c + d.normalized() * minf(B.size.x, B.size.z) * 0.46
		_: var c := M * m; ici = c + (a - c).normalized() * minf(0.045, B.size.length() * 0.22)
	return (a - ici) * w
## pose le personnage. t : secondes depuis le début ; w : présence ; yeux : vu par ses yeux (les mains restent un peu plus loin du visage) ; ce : l'objet pris, donné ou mangé ; but : où est la chose à prendre
static func faire(p: Perso, k: String, t: float, w := 1.0, yeux := false, ce := "", but = null) -> void:
	var q: Dictionary = G[k]; if q.has("boucle"): t = fmod(t, q.d)
	var B: Node3D = p.sq.get_parent()
	if q.has("plie"):
		var f := _val(q.plie, t) * w; B.position.y -= f; for c in [["L", 1.0], ["R", -1.0]]: p.ik(c[0] + "Thigh", c[0] + "Calf", c[0] + "Foot", Vector3(c[1] * 0.13, 0.09, 0.05 * c[1] + 0.02), Vector3(c[1] * 0.25, 0.35, 1)); p.a_plat(c[0], 0.0)
	if q.has("dos"): var d := _cle(q.dos, t); p.plier("Bip01 Spine", Vector3.RIGHT, lerpf(d[0][1], d[1][1], d[2]) * w * (0.45 if yeux else 1.0)); p.plier("Bip01 Neck", Vector3.RIGHT, lerpf(d[0][2], d[1][2], d[2]) * w)
	var dy := minf(0.0, (p.global_transform.affine_inverse() * p.sq.global_transform * p.sq.get_bone_global_pose(p.os.Head)).origin.y - 1.50 + (_val(q.plie, t) * w if q.has("plie") else 0.0)); if dy > -0.16: dy = 0.0
	var mains := {}; var P0 := {}; var vers := Vector3.ZERO
	for passe in 2:   # la seconde fois : ce qu'on boit, mange ou fume va jusqu'aux lèvres, quel que soit le visage
		if passe:
			if not q.has("levre"): break
			vers = _aux_levres(p, q, t, ce, mains, yeux); if vers.length() < 0.004: break
		for c in ["R", "L"]:
			var s := 1.0; var K = q.get(c); if K == null and q.get("miroir", false): K = q.R if c == "L" else null; s = -1.0
			if K == null: continue
			var wc: float = w * (1.0 - smoothstep(q[c + "fin"] - 0.25, q[c + "fin"], t) if q.has(c + "fin") else 1.0); if wc <= 0.001: continue
			var z := _cle(K, t); var a: Array = z[0]; var b: Array = z[1]; var x: float = z[2]; var v: Vector3 = (a[1] as Vector3).lerp(b[1], x); var d: Vector3 = (a[2] as Vector3).normalized().slerp((b[2] as Vector3).normalized(), x); var h: Vector3 = (a[3] as Vector3).normalized().slerp((b[3] as Vector3).normalized(), x)
			if s < 0: v.x = -v.x; d.x = -d.x; h.x = -h.x
			if but != null and c == "R" and k in ["prend", "pose", "ramasse"]: v = v.lerp(but, smoothstep(0.15, 0.36, t / float(q.d)) - smoothstep(0.46, 0.66, t / float(q.d)))
			v.y += dy
			if yeux and v.z < 0.36 and v.y > 1.3: v += Vector3(0, -0.055, 0.115) * smoothstep(0.36, 0.20, v.z)
			if q.has("plie") and k != "ramasse": v.y -= _val(q.plie, t) * w
			if passe and not c in q.levre[1]: continue
			if passe: v += vers
			else: P0[c] = []; for n in ["UpperArm", "Forearm", "Hand"]: P0[c].append(p.sq.get_bone_pose_rotation(p.os[c + n]))
			var O: Array = P0[c]
			var paume := h.cross(d) if c == "R" else d.cross(h); p.saisir(c, v, d, paume, Vector3(1.0 if c == "L" else -1.0, -0.85, -0.15))
			if wc < 1.0: for i in 3: var n: int = p.os[c + ["UpperArm", "Forearm", "Hand"][i]]; p.sq.set_bone_pose_rotation(n, (O[i] as Quaternion).slerp(p.sq.get_bone_pose_rotation(n), wc))
			_doigts(p, c, a[4], b[4], x, wc)
			mains[c] = _prise(p, c); mains[c.to_lower()] = Transform3D((mains[c] as Transform3D).basis, _bout(p, c))
	if q.has("tours"): Pansement.poser(p, "L", clampf((t - q.tours[0]) / (q.tours[1] - q.tours[0]), 0.0, 1.0))
	var bon := {}
	for o in q.get("obj", []):
		if t < o[2] or t > o[3] or w < 0.3: continue
		var n := _nom(k, o[0], ce); if n == "" or not (mains.has(o[1]) or o[1] == "M" and mains.has("R")): continue
		var M := _porte(o[1], mains)
		var i: Node3D = p.objet(n); if i == null: continue
		bon[n] = true; i.visible = true; var e := _val(o[6], t); i.transform = M * Transform3D(Basis.from_euler(o[5]).scaled(Vector3(e, 1, 1) if n == "trace" else Vector3.ONE * e), o[4])
	for n in p._objets: if not bon.has(n) and p._objets[n].has_meta("geste"): p._objets[n].visible = false
	if q.has("braise") and p._objets.has("joint"):
		var br := 7.0 if q.braise.any(func(z): return t > z[0] and t < z[1]) else 1.2
		(p._objets.joint.get_child(1) as MeshInstance3D).material_override.emission_energy_multiplier = br
## le creux de la main, tel qu'il est vraiment : x vers les doigts, y vers le pouce
static func _prise(p: Perso, c: String) -> Transform3D:
	var T := p.global_transform.affine_inverse() * p.sq.global_transform * p.sq.get_bone_global_pose(p.os[c + "Hand"]); var x := T.basis.x.normalized(); var y := T.basis.y.normalized(); var h := (y.cross(-x) if c == "R" else x.cross(-y)).normalized(); return Transform3D(Basis(x, h, x.cross(h)), T.origin + x * 0.078 + y * 0.032)
## entre le pouce et l'index
static func _bout(p: Perso, c: String) -> Vector3:
	var T := p.global_transform.affine_inverse() * p.sq.global_transform; var v := Vector3.ZERO; var n := 0
	for d in ["0", "1"]:
		for b in [["2", 0.020], ["1", 0.036], ["", 0.06]]:
			var i := p.sq.find_bone("Bip01 %s Finger%s%s" % [c, d, b[0]]); if i < 0: continue
			var g := T * p.sq.get_bone_global_pose(i); v += g.origin + g.basis.x.normalized() * float(b[1]); n += 1; break
	return v / maxi(1, n)
static func souffle(k: String, t: float) -> bool: return G[k].has("fumee") and G[k].fumee.any(func(z): return t > z[0] and t < z[1])

# ───── le geste qui va avec une action (jeu_ville.gd `_agir`) : [pendant qu'on tient la touche, au moment où c'est fait, objet]
static func pour(id: String, mot: String, dur: float) -> Array:
	var m := mot.to_lower(); var a := func(L: Array) -> bool: return L.any(func(x): return m.begins_with(x))
	if a.call(["percer", "forcer la caisse", "découper"]): return ["perce", "", ""]
	if a.call(["crocheter", "forcer", "neutraliser", "pirater", "couper", "démonter", "saboter"]): return ["crochete", "", ""]
	if a.call(["fouiller", "vider", "lui faire les poches", "chercher", "trier"]): return ["fouille", "prend", "liasse"]
	if a.call(["passer le badge"]): return ["", "badge", ""]
	if a.call(["taper", "composer"]): return ["tape" if dur > 0.5 else "", "appuie", ""]
	if a.call(["ouvrir avec la clé", "ouvrir la salle", "fermer à clé"]): return ["", "clef", ""]
	if a.call(["casser", "briser"]): return ["", "casse", ""]
	if a.call(["arroser"]): return ["", "arrose", ""]
	if a.call(["lancer"]): return ["", "lance", "colis"]
	if a.call(["prendre", "ramasser", "voler", "décrocher", "récupérer", "embarquer", "cueillir"]): return ["", "prend", "liasse" if "argent" in m or "billet" in m or "portefeuille" in m else ("cle" if "clé" in m else ("sac" if "sac" in m else "paquet"))]
	if a.call(["poser", "déposer", "ranger", "remettre", "charger", "mettre", "cacher", "planter"]): return ["", "pose", "sac" if "sac" in m or "caisse" in m else "paquet"]
	if a.call(["sonner", "appeler l’ascenseur", "appuyer", "allumer", "éteindre", "lancer la"]) or id == "ascenseur": return ["", "appuie", ""]
	if a.call(["payer"]): return ["", "paie", ""]
	if a.call(["entrer", "sortir", "ouvrir", "rentrer", "descendre", "monter", "retourner", "passer", "braquer"]) and dur < 3.0: return ["", "pousse", ""]
	return ["", "", ""]

## pendant un casse (jeu.gd) : le geste d'après l'identifiant de l'action [pendant qu'on tient, une fois fait, objet]
static func casse(id: String, mot: String, dur: float) -> Array:
	var k := "at" if id.begins_with("at_") else id.get_slice(":", 0); var m := mot.to_lower()
	if Carte.lieu == "planque" and k != "at": return ["", "pousse", ""] if k in ["ville", "sortie"] else ["", "", ""]   # au QG, on ouvre un tableau ou un menu
	match k:
		"prendre": return ["", "prend", "liasse" if m.begins_with("billets") else "paquet"]
		"vider": return ["", "prend", "liasse"]
		"lot": return ["fouille", "prend", "paquet"]
		"video", "badge", "mun": return ["fouille", "prend", "paquet"]
		"sac", "ram": return ["", "ramasse", "sac"]
		"casser": return ["", "casse", ""]
		"cle": return ["", "clef", ""]
		"ouvrir", "hack", "brouil", "poste": return ["tape", "appuie", ""]
		"percer", "charge", "pose", "couper": return ["perce", "", ""]
		"forcer", "rep", "sirene", "lignes", "cool", "eau", "rails": return ["crochete", "", ""]
		"mode": return ["", "appuie", ""]
		"tel": return ["", "telephone", ""]
		"rea", "rel": return ["bande", "", ""]
		"lier", "att", "soin": return ["fouille", "", ""]
		"porte": return ["crochete", "", ""] if dur > 1.2 else ["", "pousse", ""]
		"at": return {"at_couper": ["crochete", "prend", "paquet"], "at_arroser": ["arrose", "", ""], "at_planter": ["fouille", "pose", "paquet"], "at_ranger": ["fouille", "prend", "paquet"], "at_lancer": ["tape", "appuie", ""]}.get("_".join(id.split("_").slice(0, 2)), ["", "", ""])
		"caisse", "code", "plein", "non", "partir", "emmener", "lacher": return ["", "", ""]   # on parle, l'arme reste levée
	return ["fouille" if dur > 1.0 else "", "" if dur > 1.0 else "pousse", ""]

# ───── les objets tenus
static func _tex(n: String, e := Vector3.ONE) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/%s.webp" % n); m.uv1_scale = e; m.roughness = 0.92; m.cull_mode = BaseMaterial3D.CULL_DISABLED; return m
## un billet, un peu bombé quand il est seul
static func _billet(bombe: float) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); const N := 10; var n := N if bombe else 1
	for i in n:
		for q in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]:
			var u := float(i + q[0]) / n; s.set_uv(Vector2(u, 1.0 - q[1])); s.set_normal(Vector3(sin((u - 0.5) * bombe * 60.0), 0, 1).normalized()); s.add_vertex(Vector3((u - 0.5) * 0.140, (q[1] - 0.5) * 0.068, bombe * (1.0 - pow(2.0 * u - 1.0, 2)) + bombe * 0.25 * sin(u * TAU)))
	return s.commit()
static func _m(c: Color, r := 0.6, m := 0.0, a := 1.0) -> StandardMaterial3D: return Plateau._m(c, r, m, a)
static func objet(n: String) -> Node3D:
	var o := Node3D.new(); o.set_meta("geste", true)
	var cyl := func(r0: float, r1: float, h: float, p: Vector3, m: Material, b := Basis.IDENTITY, cote := 14) -> MeshInstance3D: var c := CylinderMesh.new(); c.bottom_radius = r0; c.top_radius = r1; c.height = h; c.radial_segments = cote; c.rings = 1; var i := MeshInstance3D.new(); i.mesh = c; i.material_override = m; i.transform = Transform3D(b, p); o.add_child(i); return i
	var bo := func(t: Vector3, p: Vector3, m: Material, b := Basis.IDENTITY) -> MeshInstance3D: var c := BoxMesh.new(); c.size = t; var i := MeshInstance3D.new(); i.mesh = c; i.material_override = m; i.transform = Transform3D(b, p); o.add_child(i); return i
	var modele := func(x: String, e: float, b := Basis.IDENTITY, p := Vector3.ZERO) -> void: var i := MeshInstance3D.new(); i.mesh = Materiel.mesh(x); i.transform = Transform3D(b.scaled(Vector3.ONE * e), p); o.add_child(i)
	var couche := Basis(Vector3.BACK, PI / 2); var acier := _m(Color(0.75, 0.76, 0.78), 0.25, 0.95); var noir := _m(Color(0.05, 0.05, 0.055), 0.5)
	match n:
		"miroir": bo.call(Vector3(0.155, 0.082, 0.006), Vector3.ZERO, noir); bo.call(Vector3(0.148, 0.075, 0.002), Vector3(0, 0, 0.0035), _m(Color(0.30, 0.33, 0.37), 0.04, 0.9))
		"trace": var i := MeshInstance3D.new(); i.mesh = Plateau._trace(0.10, 3); i.material_override = _m(Color(0.95, 0.95, 0.93), 0.95); i.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO); i.scale = Vector3(1.0, 1.6, 1.6); o.add_child(i)
		"paille": cyl.call(0.0042, 0.0042, 0.125, Vector3(0, 0, 0), _m(Color("8fae8a"), 0.85)); cyl.call(0.0046, 0.0046, 0.02, Vector3(0, 0.01, 0), _m(Color("c9c08a"), 0.85))
		"joint": cyl.call(0.0030, 0.0046, 0.078, Vector3.ZERO, _m(Color("ece6d6"), 0.9)); var b := _m(Color("ff6a20")); b.emission_enabled = true; b.emission = Color("ff5512"); cyl.call(0.0048, 0.0044, 0.006, Vector3(0, 0.041, 0), b)
		"briquet": bo.call(Vector3(0.024, 0.058, 0.012), Vector3.ZERO, _m(Color("b3202a"), 0.3)); bo.call(Vector3(0.022, 0.014, 0.011), Vector3(0, 0.036, 0), acier)
		"flamme":
			for z in [[0.0055, 0.026, Color(1.0, 0.62, 0.18), 5.0], [0.003, 0.015, Color(1.0, 0.92, 0.7), 8.0]]: var m := _m(z[2], 1.0, 0.0, 0.8); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; cyl.call(z[0], 0.0004, z[1], Vector3(0, z[1] / 2 - 0.004, 0), m)
			var l := OmniLight3D.new(); l.light_color = Color(1, 0.65, 0.3); l.omni_range = 1.6; l.light_energy = 0.7; o.add_child(l)
		"bouteille": modele.call("bout3", 1.0)
		"verre": modele.call("verre_w", 1.0); cyl.call(0.036, 0.040, 0.045, Vector3(0, 0.032, 0), _m(Color(0.62, 0.32, 0.08), 0.1, 0.0, 0.75))
		"eau": modele.call("verre_w", 1.0); cyl.call(0.036, 0.040, 0.055, Vector3(0, 0.037, 0), _m(Color(0.78, 0.88, 0.92), 0.05, 0.0, 0.35))
		"cafe": cyl.call(0.030, 0.040, 0.095, Vector3(0, 0.045, 0), _m(Color("efe9dd"), 0.8)); cyl.call(0.0385, 0.0415, 0.035, Vector3(0, 0.05, 0), _m(Color("7a5233"), 0.9)); cyl.call(0.041, 0.041, 0.008, Vector3(0, 0.096, 0), _m(Color("2b2b2e"), 0.5))
		"sandwich": modele.call("sandwich", 1.15, Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, PI / 2), Vector3(0, 0.03, 0))
		"burger", "gateau", "beignets", "gaufre", "frites": modele.call(n, 0.95, Basis.IDENTITY, Vector3(0, -0.01, 0))
		"boite": cyl.call(0.016, 0.016, 0.052, Vector3.ZERO, _m(Color(0.85, 0.42, 0.08), 0.2, 0.0, 0.85)); cyl.call(0.0175, 0.0175, 0.012, Vector3(0, 0.030, 0), _m(Color("f1f1ee"), 0.5)); cyl.call(0.0163, 0.0163, 0.026, Vector3(0, -0.004, 0), _m(Color("f4f3ec"), 0.8))
		"cachet": var i := MeshInstance3D.new(); i.mesh = Plateau.cachet(); i.material_override = _m(Color("e986a8"), 0.7); i.scale = Vector3.ONE * 1.3; o.add_child(i)
		"rouleau": cyl.call(0.024, 0.024, 0.055, Vector3.ZERO, _m(Color("f1efe8"), 0.95))
		"liasse":
			bo.call(Vector3(0.1385, 0.0655, 0.0125), Vector3.ZERO, _tex("billet_tranche", Vector3(3, 2, 1))); for z in [[0.0064, 0.0], [-0.0064, PI]]: var i := MeshInstance3D.new(); i.mesh = _billet(0.0); i.material_override = _tex("billet"); i.transform = Transform3D(Basis(Vector3.UP, z[1]), Vector3(0, 0, z[0])); o.add_child(i)
			bo.call(Vector3(0.024, 0.0685, 0.0142), Vector3.ZERO, _m(Color("d9c9a0"), 0.9))
		"billet": var i := MeshInstance3D.new(); i.mesh = _billet(0.014); i.material_override = _tex("billet"); o.add_child(i)
		"carte": bo.call(Vector3(0.086, 0.054, 0.0016), Vector3.ZERO, _m(Color("dfe3e8"), 0.35)); bo.call(Vector3(0.086, 0.014, 0.0019), Vector3(0, 0.016, 0), _m(Color("1f4f8f"), 0.35)); bo.call(Vector3(0.020, 0.024, 0.0019), Vector3(-0.026, -0.010, 0), _m(Color("8a6f5e"), 0.5))
		"cle": cyl.call(0.013, 0.013, 0.003, Vector3(0, -0.012, 0), acier, Basis(Vector3.RIGHT, PI / 2), 20); bo.call(Vector3(0.006, 0.045, 0.0022), Vector3(0, 0.020, 0), acier); for i in 3: bo.call(Vector3(0.004, 0.004, 0.0022), Vector3(0.0045, 0.022 + i * 0.008, 0), acier)
		"crochet": cyl.call(0.0045, 0.0045, 0.05, Vector3(0, -0.045, 0), noir); bo.call(Vector3(0.0022, 0.085, 0.0014), Vector3(0, 0.02, 0), acier); bo.call(Vector3(0.006, 0.0022, 0.0014), Vector3(0.002, 0.062, 0), acier)
		"tendeur": bo.call(Vector3(0.0035, 0.075, 0.0016), Vector3(0, 0.005, 0), acier); bo.call(Vector3(0.018, 0.0035, 0.0016), Vector3(-0.008, 0.042, 0), acier)
		"perceuse":
			var ja := _m(Color("d8a010"), 0.45); bo.call(Vector3(0.042, 0.115, 0.036), Vector3(0, -0.01, 0), noir); bo.call(Vector3(0.082, 0.052, 0.066), Vector3(0.006, -0.090, 0), noir); cyl.call(0.031, 0.031, 0.13, Vector3(0.025, 0.075, 0), ja, couche); cyl.call(0.022, 0.030, 0.03, Vector3(0.105, 0.075, 0), noir, couche); cyl.call(0.014, 0.017, 0.035, Vector3(0.135, 0.075, 0), acier, couche); cyl.call(0.0030, 0.0030, 0.085, Vector3(0.19, 0.075, 0), acier, couche); cyl.call(0.029, 0.031, 0.02, Vector3(-0.048, 0.075, 0), noir, couche); bo.call(Vector3(0.014, 0.022, 0.012), Vector3(0.026, 0.030, 0), _m(Color("b3202a"), 0.4))
		"marteau": cyl.call(0.013, 0.011, 0.27, Vector3(0, 0.05, 0), _m(Color("8c6239"), 0.75)); bo.call(Vector3(0.10, 0.030, 0.028), Vector3(0.008, 0.185, 0), acier); cyl.call(0.018, 0.018, 0.024, Vector3(0.062, 0.185, 0), acier, couche)
		"portable": bo.call(Vector3(0.074, 0.152, 0.008), Vector3(0, 0.03, 0), noir); var e := _m(Color("20344f"), 0.15); e.emission_enabled = true; e.emission = Color("5f8fd0"); e.emission_energy_multiplier = 0.7; bo.call(Vector3(0.068, 0.143, 0.001), Vector3(0, 0.03, -0.0045), e)
		"arrosoir":
			var ve := _m(Color("2f6d4a"), 0.4); cyl.call(0.075, 0.070, 0.15, Vector3(0.03, -0.02, 0), ve); cyl.call(0.010, 0.013, 0.22, Vector3(0.17, 0.01, 0), ve, Basis(Vector3.BACK, -0.85)); cyl.call(0.014, 0.030, 0.03, Vector3(0.255, 0.085, 0), ve, Basis(Vector3.BACK, -0.85)); bo.call(Vector3(0.10, 0.012, 0.018), Vector3(0.0, 0.13, 0), ve); bo.call(Vector3(0.012, 0.08, 0.018), Vector3(-0.045, 0.09, 0), ve); bo.call(Vector3(0.012, 0.08, 0.018), Vector3(0.05, 0.09, 0), ve)
		"paquet": bo.call(Vector3(0.10, 0.060, 0.05), Vector3.ZERO, _m(Color("8a6a45"), 0.9)); bo.call(Vector3(0.102, 0.016, 0.052), Vector3.ZERO, _m(Color("c2a77a"), 0.5))
		"sac": bo.call(Vector3(0.20, 0.17, 0.10), Vector3(0, -0.12, 0), _m(Color("23262b"), 0.9)); bo.call(Vector3(0.10, 0.014, 0.02), Vector3(0, -0.012, 0), noir)
		"colis": modele.call("colis", 0.8)
		"haltere", "haltere_g":   # 14 kilos : poignée moletée, têtes en caoutchouc
			var ca := _m(Color("17181b"), 0.72); cyl.call(0.0145, 0.0145, 0.135, Vector3.ZERO, acier, Basis.IDENTITY, 18)
			for s in [-1.0, 1.0]: cyl.call(0.050, 0.062, 0.012, Vector3(0, s * 0.073, 0), ca, Basis(Vector3.RIGHT, 0.0 if s > 0 else PI), 24); cyl.call(0.062, 0.062, 0.052, Vector3(0, s * 0.105, 0), ca, Basis.IDENTITY, 24); cyl.call(0.062, 0.050, 0.012, Vector3(0, s * 0.137, 0), ca, Basis(Vector3.RIGHT, 0.0 if s > 0 else PI), 24); cyl.call(0.030, 0.030, 0.002, Vector3(0, s * 0.1435, 0), acier, Basis.IDENTITY, 20)
		"barre":   # deux mètres, 60 kilos
			var ca := _m(Color("15161a"), 0.6); cyl.call(0.014, 0.014, 1.32, Vector3.ZERO, acier, couche, 18)
			for s in [-1.0, 1.0]:
				cyl.call(0.025, 0.025, 0.40, Vector3(s * 0.86, 0, 0), acier, couche, 20); cyl.call(0.035, 0.035, 0.03, Vector3(s * 0.665, 0, 0), acier, couche, 20)
				for q in [[0.705, 0.225, 0.045], [0.755, 0.225, 0.045], [0.80, 0.16, 0.035]]: cyl.call(q[1], q[1], q[2], Vector3(s * q[0], 0, 0), ca, couche, 36); cyl.call(q[1] * 0.80, q[1] * 0.80, q[2] + 0.004, Vector3(s * q[0], 0, 0), _m(Color("26282d"), 0.75), couche, 36); cyl.call(0.05, 0.05, q[2] + 0.008, Vector3(s * q[0], 0, 0), acier, couche, 20)
				cyl.call(0.036, 0.036, 0.03, Vector3(s * 0.835, 0, 0), _m(Color("b3202a"), 0.4), couche, 20)
		_:
			if not Materiel.a(n): o.free(); return null
			modele.call(n, 1.0)
	for x: Node in o.get_children(): if x is GeometryInstance3D: x.layers = 2; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o
