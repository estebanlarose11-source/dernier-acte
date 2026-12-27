# Architecture : ville, prison, sauvegarde, réseau

## Hypothèses
- Godot 4.8, GDScript. Minimum GTX 960 / 1050 Ti, 8 Go, disque dur ; maximum RTX 3060.
- 1 à 3 joueurs, un PC chacun, même box. L'hôte fait autorité.
- Mesures de fluidité : la machine de travail n'a pas de carte graphique. Les nombres doivent être confirmés sur un vrai PC.

## États du jeu
`main.gd` affiche un seul monde : `titre`, `planque`, `casse`, `banque` ou `ville`. La prison et les intérieurs sont des sous-états de `JeuVille`.
Les règles (`empire.gd`, `progression.gd`, `taule.gd`, `casse.gd`, `braquage.gd`) n'affichent rien : elles se testent sans image.

| Fichier | Rôle |
|---|---|
| `ville.gd`, `dehors.gd` | la ville par morceaux, la campagne |
| `jeu_ville.gd` | ce que le joueur fait dans la ville |
| `vie.gd` | circulation, passants, police |
| `auto.gd`, `pieton.gd` | conduire, marcher |
| `bagarre.gd` | ce qui se passe avec un passant : parler, embrouiller, poches, coups, colère, appel à la police (appelé par `vie.gd` `_marcher`) |
| `fourgon.gd` | le fourgon blindé : tournée de la semaine, arrêts, convoyeurs, attaque, sacs, balise. Loin du joueur il avance sans être dessiné ; près, c’est une voiture de `vie.circ` avec la clé `plan`. Modèle : `tools/art/fourgon.py` |
| `armes_ville.gd` | armes à la main dans la rue (les mains viennent de `joueur.gd`) ; ce que touchent les balles : `vie.gd` `tirer` |
| `detenu.gd`, `prison.gd`, `taule.gd` | jouer en prison, bâtiment, règles |
| `hud_ville.gd`, `carte_ville.gd`, `menu_ville.gd` | affichage, radar et carte, menus |
| `sauvegarde.gd`, `panneau_hote.gd` | parties enregistrées, réglages de l'hôte |
| `flou.gd` | flou de mouvement |

## Données
- `campagne.dat` : carrière solo, un dictionnaire `Campagne.C` (`v` = version).
- `gang.dat` : `{meta: {version, id, updatedAt, hostId, host, n}, gangState, playersState: {pseudo: {etat, t}}, journal: [[date, texte]]}`.
- `gang_moi.dat` : ma part chez un ami. `gang_copie.dat` : la campagne de l'hôte, reçue. `copies/` : copies datées, 12 par sorte.
- Un fichier s'écrit à côté puis remplace l'ancien. Un fichier abîmé ou d'une version plus récente est écarté.
- Entre la part gardée par l'hôte et celle de l'ami, la plus récente gagne. Cela suppose des horloges à peu près justes.

## Réseau
- Tout passe par `reseau.gd` : gestes vers l'hôte (`agir`), état vers les amis. Aucun autre fichier ne connaît le transport.
- Un relais à distance ne changerait que l'ouverture et la connexion (`ouvrir`, `rejoindre`).
- Reste à faire : l'état de la ville (voitures, police, points de deal) par le même chemin.

## Contrôles de chaque étape
| Étape | Commande (après `godot --headless --path godot --`) | Réussi si |
|---|---|---|
| Ville, police, prison, maisons, affaires, menus | `--essaiville[=rue,police,prison,maison,affaires,pages,armes]` | 0 raté |
| Sauvegardes | `--sauvegarde` | 0 raté |
| Progression, économie | `--progression`, `--empire` | 0 ratée |
| À plusieurs | `--coop=hote --nb=3 --lieu=bijouterie` et `--coop=invite` | 0 raté de chaque côté |
| Viseurs | `--mires` | 0 à revoir |
| Toute la boucle | `--parcours` | 0 mauvais |
