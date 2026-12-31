# V31 : suivi de la grosse mise à jour

Demande complète, mot pour mot : `V31_DEMANDE.md`. On avance dans l'ordre des phases du propriétaire (point 13). On n'écrit « fait » ici que si c'est jouable et testé, seul et à plusieurs.

| Phase | Contenu (points de la demande) | État |
|---|---|---|
| 1 | Analyse du projet, des parties enregistrées, du jeu à plusieurs | fait |
| 2 | Ordinateur du QG, catalogue des activités, fiches, missions centralisées (1.1, 1.2, 1.3) | fait |
| 3 | Objectifs, GPS, abandon, missions partagées, liberté (1.3 à 1.6) | fait ; le guide (point 10) reste à compléter |
| 4 | Argent visible au QG, richesses exposées (6.1 à 6.3) | fait |
| 5 | Virements, véhicules et logements offerts, compte du gang (3.1 à 3.4) | fait |
| 6 | Entreprises légales, améliorations, argent propre et sale (4.1 à 4.3) | fait |
| 7 | Employés, responsables, automatisation, rentabilité (5.1 à 5.6) | fait |
| 8 | Immense banque à butin variable (2.1) | à faire |
| 9 | Étage des coffres du casino et son braquage (2.2) | à faire |
| 10 | Dépôt d'or et raffinerie (2.3) | à faire |
| 11 | Braquage des bandes rivales et leur économie (2.4) | à faire |
| 12 | Adjoint, appels, événements, défense de l'empire (7, 8) | à faire |
| 13 | Tableau de bord de l'empire, équilibrage, optimisation, tests (9, 11, 12) | à faire |

## Fichiers
- Phases 2 et 3 : `operation.gd` (l'activité du gang, étapes, votes), `catalogue.gd` (les fiches), `meneur.gd` (dans la rue), `pages_ordi.gd` (l'ordinateur), `personnel.gd`.
- Phase 4 : `tresor.gd` (billets, lingots, bijoux, œuvres, selon ce qu'on possède vraiment).
- Phase 5 : `comptes.gd` (règles), `pages_comptes.gd` (l'application Banque, au téléphone et à l'ordinateur).
- Phases 6 et 7 : `societes.gd` (dix-neuf entreprises : clients, réputation, marchandise, caisse, soucis, améliorations), `salaries.gd` (les fiches des employés), `delegue.gd` (cinq services qui travaillent à ta place), `etablissement.gd` (les intérieurs, avec les vrais employés), `pages_soc.gd` (les menus, partout les mêmes), gestes dans `sorties.gd`.

## Choix faits
- Acheter une entreprise ne demande que de l'argent, aucun niveau. Y passer de l'argent sale demande toujours le palier « Réseau installé ».
- Une vieille partie garde ses commerces : ils reçoivent une équipe et un responsable, donc ils continuent de tourner tout seuls.
- Le Rubis, les boîtes de nuit, le casino, l'usine et les coins de vente gardent leurs propres règles : ils ne sont pas refaits en « entreprise ».
- Le temps ne passe pas quand le jeu est fermé : les entreprises ne gagnent rien pendant ce temps.

## Problèmes rencontrés et réglés
- À deux, un ami pouvait prendre la même place de parking que l'hôte à l'arrivée.
- Chasse, pêche : le poisson pendait à côté du fil ; le champ caché avait l'air gris de loin.

## Tests
- `--essaiville=entreprises,banque,activites,campagne,chasse,peche` ; à deux : `--cas=ville --suite=16` (chasse), `17` (activités), `18` (banque), `19` (entreprises).
- `--balance` : chaque entreprise se rembourse en 9 à 15 jours du jeu.

## Reste à vérifier
- À trois joueurs pour de vrai (les essais automatiques sont à deux).
- Sur une vraie GTX 960 / 1050 Ti : aucune carte graphique sur la machine qui fait les essais.
