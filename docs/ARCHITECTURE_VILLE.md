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
| `salle.gd` | restos, café, barbier, salle de sport (base `piece.gd`) ; miroirs `_glace` : une seconde caméra, éteinte quand on ne voit pas la glace |
| `magasin.gd` | bars, pharmacies, supérettes (base `salle.gd`) : rayons, comptoir, alarme, rayon vidé partagé avec le gang (`V.rayons`) |
| `hangar.gd` | intérieur des hangars, appelé par `maison.gd` ; le métier vient du numéro du bâtiment |
| `geole.gd` | la prison vue de dehors, posée dans la campagne (`D.sites.prison`), sa route, ses projecteurs |
| `signaux.gd` | ce qui se voit de loin : `V.scenes` (police, incendie), partagé avec le gang ; `Empire.V().scene` est posé au retour d’un braquage bruyant |
| `avance.gd` | lit et dessine d’avance voitures et personnages pendant le chargement de la ville |
| `cadre.gd` | cadres et jauges communs aux écrans de la ville et des braquages |
| `places.gd` | décor du port, de la fourrière, du basket et du skatepark |
| `sorties.gd` | règles : repas, coupe, sport, basket, conteneurs, cargo, fourrière ; gens à poste fixe (`poste` dans `vie.gens`) |
| `immo.gd` | règles des logements (achat, crédit, huissier, rôles, cache, voisins, perquisition) ; état `V().biens`, commun au gang ; `placer` choisit le bâtiment libre le plus proche de l’îlot |
| `logis.gd` | l’intérieur d’un logement (base `piece.gd`) : `PLANS`, trois états de travaux, cache qui se remplit ; photos de Valmère aux fenêtres (`assets/tex/ville_*`, `toits_*`, `jardin_*`) |
| `foyer.gd` | ce qu’on y fait : visiter, entrer, dormir, manger, s’asseoir ; refait la pièce quand un menu ou un ami change quelque chose |
| `auto.gd`, `pieton.gd` | conduire, marcher |
| `bagarre.gd` | ce qui se passe avec un passant : parler, embrouiller, poches, coups, colère, appel à la police (appelé par `vie.gd` `_marcher`) |
| `bandes.gd` | règles des bandes rivales : qui tient quel coin, haine, trêve, attaques, commerces protégés (`ville.gangs`, `ville.attaque`) |
| `gangs.gd` | les bandes dans la rue : un homme est un passant de `vie.gens` avec la clé `clan` (numéro fixe `ID…`, brassard de couleur) ; voitures qui te cherchent ; Duster du cartel (`van`, `V.convoi`) |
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
| Ville, police, prison, maisons, affaires, menus | `--essaiville[=rue,police,prison,maison,affaires,pages,armes,fourgon,chaleur,reperage,mecano,passants,sorties,port]` | 0 raté |
| Sauvegardes | `--sauvegarde` | 0 raté |
| Progression, économie | `--progression`, `--empire` | 0 ratée |
| À plusieurs | `--coop=hote --nb=3 --lieu=bijouterie` et `--coop=invite` | 0 raté de chaque côté |
| Ville à plusieurs | `--coop=hote\|invite --cas=ville` puis `--suite=1` (images : `--suite=image`) | 0 raté de chaque côté |
| Viseurs | `--mires` | 0 à revoir |
| Toute la boucle | `--parcours` | 0 mauvais |

## La ville à plusieurs
- **Chacun fait vivre ce qui est près de lui.** Un passant, une voiture ou un policier appartient au joueur le plus proche, qui le calcule ; les autres en voient une copie
  (`vie.fant`, `ville_reseau.gd` `F`). Il change de main quand un ami devient plus proche. Joueurs : 20 envois par seconde ; rue : 10.
- **L'état du gang est chez l'hôte** (`gang_reseau.gd`) : l'invité envoie des différences (+50, −300), jamais une valeur entière, pour que deux gestes simultanés comptent tous les deux.
  L'argent de poche reste à chacun ; stocks, points de deal, commerces et compte propre sont communs. L'hôte seul fait avancer l'heure.
- **Le fourgon** a un seul chef (le plus proche) ; il passe en entier à un autre (`confier` / `prendre_main`).
- **La police** : chacun a ses étoiles ; le passager prend celles du conducteur. Tirer sur un passant d'un ami met la police sur le tireur.
- Message d'un joueur à l'autre : `jv.coop.dit("nom", [...])` (tous) ou `envoyer(i, …)`, reçu dans `VilleReseau.recu`.

## Boîtes et fêtes

- `club.gd` : la salle (`neon`, `velvet`, `techno` au hangar, aux docks ou à la casse). Chaque personne de `foule` a un rôle (danse, table, bar, vip, videur, ronde…).
- `danse.gd` : danses calculées une fois, jouées au tempo de la musique ; `Nuit.pas` recale `Club.temps` sur la musique.
- `nuit.gd` : entrée et fouille, vente, méfiance des videurs (nombres en tête), verre, DJ, table VIP, descente de police. `Nuit.porte(k)` donne la porte de la soirée du jour.
- À plusieurs, chacun a sa propre foule ; l'argent et la réputation suivent les règles du gang.

## Tirer depuis une voiture

- `portiere.gd` : sortir l'arme par la fenêtre, viser (la caméra ne tourne plus avec la voiture quand on vise), tirer, recharger. `percher` penche un personnage à une fenêtre : toi, un ami, un policier, une bande.
- `Vie.tirer(..., sauf)` ignore la voiture d'où l'on tire, puis envoie « perce ». `VilleReseau.percer` décide : ma voiture (`Vie.percer`) ou celle d'un ami (message « perce »). On n'abîme jamais la voiture d'un ami.
- Deux pneus crevés ou un moteur touché : la voiture de police est en panne (`panne`), ses agents descendent. Un conducteur ordinaire s'enfuit et laisse sa voiture.
- La police tire en roulant à partir de trois étoiles (« tir_auto »), dès deux si ton arme est sortie. Pour le passager, la police et les étoiles sont celles du conducteur.

## Bureaux et accès volés

- `Ville._societes` donne une société à chaque immeuble de bureaux (`o.boite`) et pose sa plaque. `Acces.BOITES` : ce qu'elle cache (`vol`).
- `Locaux` hérite de `Maison` : l'alarme, le butin et la visite à plusieurs sont les mêmes. Il ajoute les portes à badge (`portes`, `ouvrir`) et une grille (`preparer`, `chemin`) pour que le gardien contourne les tables.
- `Bureaux` : le tour du gardien se calcule d'après l'heure (`_etape`), donc il est au même endroit chez tous. `force_soupcon` : ce que vaut un regard, selon le lieu, le geste et la tenue. Messages à plusieurs : « bureau » (porte, hs, silence) et « reveil ».
- `Empire.V().acces` et `.chantages` sont communs au gang. `Acces.matin` : les paiements, puis les représailles (police ou bande).

## La ville pliée (`pli.gd`)

Les rues tournent et montent, mais les règles continuent de compter sur un plan carré : 26 × 20 pâtés de maisons de 84 × 62 m. `tools/art/pli.py` calcule une fois un décalage (jusqu'à 44 m) et une hauteur (jusqu'à 18 m, pente de 11 % au plus) pour chaque point, et leur inverse. `Pli.monde` et `Pli.plat` passent d'un plan à l'autre.

- Rien ne bouge aux bords de la ville, sur les quais ni au port : les routes de campagne se raccordent toutes seules.
- Les grands lieux d'un seul tenant (gare, hôpital, casino, usines, parcs) sont posés d'un bloc et à plat (`Ville.rigide`).
- La circulation raisonne à plat (carrefour, direction, distance restante) et se place dans le monde ; les 11 ronds-points se prennent dans le sens contraire des aiguilles (`Vie._anneau`), sans feux. La police et les gangs les contournent (`Pli.contourner`).
- La forme vient surtout de `TOURS` (dans `pli.py`) : huit grands tourbillons doux, un par morceau de ville, réglés par recherche pour tourner jusqu'à 20° sans écraser les pâtés de maisons. Le bord du plan ne bouge pas : la campagne s'y raccorde.
- Une vieille partie se rouvre bien : position gardée refusée si elle tombe dans une maison (`Ville.dans_un_mur`), adresses du racket relues.
- À plusieurs, rien ne passe sur le réseau pour ça : chacun a le même fichier `data/pli.bin`.

## Ateliers, livraisons, visions et mode menu à plusieurs

- **Commun au gang** (`GangReseau.PARTAGE`, envoyé par différences, l'hôte fond tout) : `qg`, `labo`, `usine`, `hangar`, `siege` (pots, lots, matières, stocks), `palier`, `livre`. Un geste se joue chez celui qui le fait ; seul son résultat (qualité, quantité) change la partie. Le temps des pots et des lots n'avance que chez l'hôte (`Empire.avancer`).
- **À chacun** : la livraison en cours (`V.route`), le sac, ce qu'on a pris (`Conso.E`) et les visions. Rien de tout cela ne part sur le réseau ; les amis voient seulement le geste.
- `reste` (attente d'un lot) est une valeur absolue (`ABSOLU`) : on la remplace, on ne l'additionne pas.
- **Si deux amis touchent la même chose** : semer, lancer et ramasser vérifient l'état au moment où le geste finit. La matière d'un pot est prise à ce moment-là, pas au début.
- **Mode menu** : l'ami envoie un ordre, l'hôte vérifie le droit (`Triche.demande`) et répond. « Invincible » d'un ami est annoncé à l'hôte (`Reseau.sauf`), car c'est lui qui calcule les casses.
- Essai : `--cas=ville --suite=15`.

## Entreprises, comptes, activités (V31)
- `V.commerces[k]` (entreprise), `V.salaries` (les gens), `V.services` (derniers passages des services), `V.caisse` (argent du gang), `V.props` (à qui est chaque bien), `V.op` (activité en cours) sont communs au gang : ils passent par `GangReseau.PARTAGE`. L'hôte seul fait passer les heures ; un ami agit chez lui et envoie la différence.
- `Campagne.C.argent`, `compte`, `releve`, `charge` (marchandise qu'on transporte) sont à chacun.
- Une clé ajoutée à une entreprise ou une fiche : dans `Societes.neuf()` ou `Salaries.fiche()` ; si elle ne s'additionne pas (jour, loyauté…), l'ajouter à `GangReseau.ABSOLU`.
