# Dernier Acte : cahier des charges

Référence du propriétaire (décembre 2026). Rien n'en est retiré sans son accord. Un point nouveau s'ajoute ici, avec son état.

**États** : ✅ jouable et vérifié · 🟡 en partie (le reste est écrit) · ⬜ à faire · 💡 proposé par Claude, parce que le message était coupé.

Messages coupés à l'envoi : fin de « Braquages », branche « Business, Auto & Logistique », fin de la liste des commerces de blanchiment.

- **Affaires de nuit (fait)** : l'étage d'hôtel au-dessus du casino (huit suites, madame Irène) et le club Le Rubis, moderne et aménageable (5 ambiances, 4 plafonds, 3 sols, 4 équipements) ; Nadia, contact au téléphone ; gestion seulement, portes fermées.
- **Services de la ville (fait)** : commissariat (dossier, lieutenant corrompu, scellés à vider), hôpital (soins, pharmacie, réveil après un coup de trop), caserne (tenue, garde) ; ambulances et pompiers qui circulent, gardes payées en argent propre.
- **La Fosse (fait)** : salle clandestine sous le casino, cage de MMA tachée de sang, combats à mort, paris (vainqueur, combat court), soigneur qui vend des tuyaux, descente de police.
## Règles qui ne changent jamais
- L'argent seul décide des voitures, des vêtements et des biens. Les niveaux ouvrent des accès, des contacts, des capacités et de l'efficacité.
- Un quartier test complet d'abord, l'extension ensuite. Pas de décor vide présenté comme fini.
- La carrière solo et la campagne du gang ne se mélangent jamais.

## 1. Session et sauvegarde
| Point | État |
|---|---|
| Partie locale rejointe par un code, l'hôte calcule tout | ✅ braquages et planque |
| Campagne du gang chez l'hôte : version, date, hôte, état du gang, état de chaque joueur | ✅ |
| Solo et gang séparés, copie datée avant tout remplacement, version la plus récente reconnue | ✅ |
| Fichier à partager, copie reçue par les amis (l'un d'eux peut reprendre la campagne) | ✅ |
| Journal du gang daté | ✅ sur le téléphone et à l’écran titre (`menus.gd` `_journal`) |
| Mode menu (F10) : argent, pouvoirs, armes, voitures, biens, téléportation, heure ; ouvert aux amis, droits donnés par l’hôte | ✅ |
| Briefing, sommeil collectif, débrief de soirée | ✅ |
| Ville à plusieurs (2 ou 3) : rue partagée, voitures, passager, cambriolage et fourgon ensemble, relever un ami, donner de l’argent, tirs visibles | ✅ essayé par robots sur un seul PC ; à essayer sur de vrais PC |
| Jouer à distance, chacun sa box | 🟢 `passage.gd` : un code de 8 lettres, connexion directe entre les deux PC (STUN, rendez-vous chiffré par boîtes publiques), secours UPnP. Essayé entre deux box simulées (`--coop=hote --cas=loin`) ; **pas encore entre deux vraies box**. Limite : deux connexions très fermées (partage 4G) peuvent se refuser, un relais payant serait alors nécessaire |
| L’hôte sauvegarde | 🟢 enregistrement automatique, bouton « Sauvegarder » (menu Échap), copie de secours chez chaque ami |

## 2. Progression
| Point | État |
|---|---|
| Gang : 5 paliers (0, 500, 1 500, 3 500, 7 000) | ✅ |
| Drogue et trafic, 5 niveaux | ✅ |
| Braquages et action, 5 niveaux | ✅ (niveau 5 💡) |
| Business, auto et logistique, 5 niveaux | ✅ 💡 |

## 3. Drogue
| Point | État |
|---|---|
| Trois zones hors de la ville, une par produit | ✅ cours en terre, en gravier ou en béton (`dehors.gd` `COURS`), matériel, lampes, braseros, arbres |
| Qualité et coupe, vente lente ou gros coup | ✅ |
| Points de deal, équipes, stock qui tourne | ✅ |
| Boîtes de nuit et soirées techno : deux boîtes, trois fêtes (hangar, docks, casse), videurs qui surveillent, danse, DJ, table VIP, descente de police | ✅ |
| Bandes rivales, cartel, convois | ✅ trois bandes (Loups, Fratrie, Cercle) visibles sur leurs coins, attaques des tiens, voiture qui te cherche, trêve, rachat ; convoi du cartel à conduire, avec embuscade |
| Appartements de coupe, box | ✅ `immo.gd` : un logement en « atelier de coupe » ou en « cache » (drogue, butin, billets) |

## 4. Braquages
| Point | État |
|---|---|
| Petits commerces, bijouterie, grande banque | ✅ |
| Maisons, villas, appartements de la ville | ✅ cambriolage ; seize plans, dix sortes de pièces (`maison.gd` `PROG`), essai `--essaiville=plans` |
| Fourgons blindés et leurs itinéraires | ✅ tournée de 8 arrêts par semaine, à repérer ; à l’arrêt, bloqué par une voiture ou pneus crevés ; clé, perceuse ou explosif |
| Repérage avant le coup, outils à prévoir | ✅ plan et outils ; on observe le fourgon et les bâtiments depuis le trottoir : occupants, alarme, coffre (`jeu_ville.gd` `reperer`) |
| Otages et pression | ✅ banque (Varga) et tous les petits lieux (`pourparlers.gd`) : dès deux otages tenus, la police encercle au lieu d’entrer ; tension 0 à 100, téléphone (relâcher, promettre, preuve, menacer, médecin, exiger la ruelle libre, piège possible), otage emmené comme bouclier, malaise, blessé, assaut |
| Chaleur par quartier | ✅ 0 à 100 par quartier, retombe de 30 par jour : patrouilles, rondes à pied et contrôles, alarmes plus courtes, grande carte teintée, commissaire à payer (`empire.gd` `chauffer`, `vie.gd` `_ronde`) |
| Dégâts sur le butin, objets traçables | ✅ fourgon : argent brûlé, balise ; bijoux signalés cinq jours, à démonter (`campagne.gd` `tracer`) ; un choc en voiture casse ce qui est fragile |
| Partage entre joueurs | ✅ |
| Petites banques et centrale | ✅ centrale ; quatre petites banques : `faubourg` (vieille caisse d’épargne, sans équipe), `agence` (Crédit Valmère), `boreale` (moderne, électronique), `delorme` (banque privée) |

## 5. Prison
| Point | État |
|---|---|
| Amende ou prison, saisie légère | ✅ |
| Cellule détaillée, bloc, cour, codétenus | ✅ |
| Livraison, coupe, emballage, cachette, revente | ✅ |
| Fouilles, tensions, réputation, avocat à tout moment | ✅ |
| Bâtiment vu de l'extérieur | ✅ `geole.gd` : murs, miradors, projecteurs la nuit, parloir (mandat), colis par-dessus le mur ; on est libéré devant la porte |
| Bruits de clés et de portes | ✅ (`detenu.gd` `_ambiance`) |

## 6. Argent et affaires
| Point | État |
|---|---|
| Argent sale et blanchi, commerces, fisc | ✅ |
| Racket, représailles | ✅ sur la rue d’une bande, elle finit par garder la porte du commerce : à chasser pour qu’il repaie |
| Accès volés, bureaux à cambrioler | ✅ quatre sociétés (Vigie, Cabinet Lormeau, Valcom, Crédit Valmère) dans une soixantaine d’immeubles, un vrai étage ; le jour on entre comme un client (tenue, méfiance, rendez-vous), la nuit alarme et gardien ; portes à badge ; codes d’alarme, dossiers (chantage chaque semaine, représailles), comptes (fisc), fréquences de la police, plans de banque : `acces.gd`, `locaux.gd`, `bureaux.gd` |
| Immobilier, du studio au penthouse : rôles, dettes et saisies, gardien, voisins, partage | ✅ six logements visitables (14 000 € → 1 500 000 €), comptant ou crédit, huissier au 3ᵉ oubli, quatre rôles, travaux, porte blindée, voisins et perquisition, communs au gang. Aucun niveau demandé. Reste : d’autres adresses |

## 7. Ville
| Point | État |
|---|---|
| Grande ville dense, chargée par morceaux | ✅ |
| À pied et en voiture, à la première ou à la troisième personne | ✅ |
| Voler, revendre, acheter des voitures de vraies marques | ✅ |
| Police de 0 à 5 étoiles, semée plus vite avec une voiture puissante | ✅ |
| Taxi, voiture de fonction, radio, files devant les clubs, basses étouffées | ✅ |
| Affichage selon l'image de référence, radar rouge puis bleu et rouge, message passager | ✅ en ville et dans les braquages (cadres communs : `cadre.gd`) |
| Station : essence et lavage | ✅ |
| Restos, kebabs, fast-foods, cafés, coiffeur, salle de sport : de vraies salles où l’on entre, s’assoit, mange, change de tête, s’entraîne ; caisse à braquer ou à forcer la nuit | ✅ `salle.gd`, `sorties.gd` ; bars : `magasin.gd` (bière, billard, fléchettes) ; 88 autres cafés, kebabs, restaurants, coiffeurs et fast-foods dans tous les quartiers (`Salle.ADRESSES`) |
| Terrain de basket (parier contre Malik) et skatepark | ✅ `places.gd`, `sorties.gd` |
| Pharmacies, supérettes | ✅ `magasin.gd` : 177 bars, pharmacies et supérettes où l’on entre, achète, vole à l’étalage, braque la caisse |
| Carrossier (plaques, couleurs), désossage, fourrière | ✅ chez Mirko : plaques signalées et changées, démontage en pièces, moteur préparé, fourrière à payer (`jeu_ville.gd` `_plaques`, `demonter`, `_fourriere`) ; fourrière en 3D (`places.gd`), payer ou reprendre sa voiture la nuit |
| Port : quai, cargo, grues, conteneurs à forcer, gardiens la nuit, départs de marchandise par bateau | ✅ `places.gd`, `sorties.gd` |
| Hangars et friches de la zone industrielle | ✅ `hangar.gd` : cinq métiers (stockage, atelier, grossiste, menuiserie, friche) |
| Lounges VIP | ✅ carrés VIP du Néon et du Velvet (bouteille, ventes en gros), `nuit.gd` |
| Passants : plus nombreux (30 à 60 autour du joueur), certains discutent ou téléphonent ; on peut leur parler, les embrouiller, leur faire les poches, les frapper, les assommer ; selon leur caractère ils fuient, appellent la police ou se battent, et d’autres s’en mêlent | ✅ |
| Première voiture : Renault Twingo 2, offerte, garée devant le studio (devant la planque dans la campagne du gang) | ✅ |
| Voler une voiture : rapide (moins d’une seconde pour une petite voiture) ; le conducteur chassé peut se battre ou appeler la police | ✅ |
| Armes dans la ville à pied : viser, tirer, recharger, braquer un passant ; la police riposte ; depuis une voiture : penché à la fenêtre (arme de poing au volant, toutes les armes en passager), pneus crevés, conducteurs touchés, police et bandes qui tirent en roulant | ✅ `armes_ville.gd`, `portiere.gd` |
| Fumée et gyrophares visibles de loin, caisses qui s'empilent dans la planque | ✅ `signaux.gd` : police devant le lieu braqué, incendies ; planque : marchandises, ballots de drogue, sacs du fourgon (`monde_lieu.gd`) |

## 8. Liens entre les systèmes
| Point | État |
|---|---|
| Livrer un club rapproche d'un contact moins cher | ✅ |
| Un détenu donne un bon plan pour dehors | ✅ |
| Un badge volé coupe une alarme | ✅ bureaux et musée ; retarde celle d’un braquage |

## 9. Finition
| Point | État |
|---|---|
| Flou de mouvement : **éteint par défaut** (demande du propriétaire, il y en avait beaucoup trop), réglable | ✅ |
| Poids de l'arme : inertie, recul, respiration, atterrissage | ✅ |
| Résolution et effets qui s'adaptent tout seuls | ✅ ; à mesurer sur un vrai PC |
| Chargement en avance, aucune saccade | ✅ `avance.gd` : voitures et passants lus et dessinés derrière l’écran de chargement ; à mesurer sur un vrai PC |

## 10. Demandes de fin décembre 2026
| Point | État |
|---|---|
| Début : sortie de prison en musique, sans paroles, jusqu'au studio ; plus de braquage guidé | ✅ `sortie_prison.gd` |
| La planque s'achète (9 000 €) : plus de place pour l'argent, le butin et la drogue, l'équipe, l'établi | ✅ `Empire.acheter_planque` |
| Jouer chacun sur son réseau, l'hôte sauvegarde | ✅ `passage.gd` ; à confirmer avec deux vraies box |
| Toutes les voitures se volent vite, police comprise | ✅ |
| Arme mieux tenue, à deux mains | ✅ |
| Prison agrandie : 84 cellules, 28 détenus, cour, réfectoire, cachot ; on s'y bat | ✅ |
| Téléphone à applications, menus et choix refaits | ✅ `mobile.gd`, `menu_ville.gd` `_face` |
| Combats réalistes : enchaînements, garde, contre, esquive, homme sonné ou à terre ; policiers à la matraque, qui t'attrapent ; curieux qui regardent ou filment | ✅ `coups.gd` |

## Demandes du 27 décembre 2026 (à faire dans cet ordre, à la suite du reste)

1. (Fait) Jeu entre amis : voix de proximité et radio, gestes, nom / logo / tenue du gang, évasion organisée par les amis.
2. (Fait) Planque qui grandit : hommes, labo, garage plein, bureau du patron, trophées.
3. (Fait) **Casino complet** : blackjack, poker, roulette, bar, machines à sous reprises de SpinBet (dépôt `bling-casino`, en lecture seule ; le propriétaire l'a demandé lui-même : seules les images et les règles des machines passent dans ce jeu, rien d'autre n'est mélangé).
4. (Fait) **Relief** : l'extérieur de la ville est trop plat ; montagnes et routes de montagne où rouler.
5. (Fait) **Tuning** : conduire toutes les voitures du jeu, ajouter des motos, tout modifier (peinture, ailerons, pièces, jantes, moteur) sur voitures et motos.
6. (Fait) **Garages et ateliers automobiles** à acheter : ranger ses voitures, les tuner sur place, bien modélisés.
7. (Fait) **Intérieurs au choix** à l’achat d’un logement : 5 ou 6 présélections toutes prêtes par logement (choisir en un clic, pas de réglage long), logements de fou quand on est très riche ; tout façonner à sa façon : seul on décide, à plusieurs le gang choisit ensemble.
8. (Fait, 28 décembre) **Casino plus moderne** : marbre noir, noyer, anneaux et lignes de lumière, verre, moquette bleu nuit, tapis de jeu neufs. **Roulette** : une seule grille sur un tapis uni (l'image couvre toute la table), la roue à côté, l'écran des derniers numéros.
- (Fait, 28 décembre) **Commissariat, hôpital, caserne** où l'on entre ; ambulances et camions de pompiers en ville ; blessé, on se réveille à l'hôpital.
- (Fait, 28 décembre) **Aéroport** : la carte du chapitre 2 de Zombieland, remise en service, sur une île reliée par un pont ; voyageurs, avions, GPS ; artistes sous contrat à aller chercher en voiture pour Le Rubis, têtes d'affiche d'un soir.
- (Fait, 28 décembre) **Golf de Montrevel** : parcours jouable, grand club-house à voler la nuit (gens endormis dans les suites, salle des coffres), parking de voitures de luxe.
- (Fait, 28 décembre) **Voitures qui se cassent peu à peu** : tôle froissée là où ça tape, rayures, vitres, feux, pare-chocs, roues voilées ; jouables longtemps, la fumée seulement à la fin.
- (Fait, 28 décembre) **Montres de luxe** : 25 modèles de 11 marques (Rolex, Audemars Piguet, Patek Philippe, Grand Seiko, Omega, Cartier, Hublot, Breitling, TAG Heuer, Longines, Tissot) ; quatre horlogers et la bijouterie où l'on entre en client ; collection au mur de chaque logement, montre au poignet vue par les amis ; à voler en boutique, dans les villas et au golf, avec l'écrin.
- (Fait, 28 décembre) **Le jeu s'appelle Breakout, Grand Banditisme** : logo du propriétaire (menus, icône, bureau) et installateur Windows.
- (Fait, 28 décembre) **Hélicoptère** : la prison visible du dehors, se poser dans la cour pendant la promenade d'un ami, l'embarquer, semer la police.
- (Fait, 28 décembre) **Roue d'actions** : gestes drôles, doigt et bras d'honneur, danses ridicules, consommer ce qu'on a sur soi ; vue par les amis. Pas de geste mimant l'acte sexuel (refusé par Claude, dit au propriétaire).
- (Fait, 28 décembre) **Magasins de vêtements** : garde-robe pièce par pièce, pour homme et pour femme : costumes, chemises, cravates, t-shirts, débardeurs, shorts, jeans, joggings, casquettes, chaussures. Quatre boutiques et Chez Lison où l'on entre, cabine d'essayage, seize couleurs, motifs, cravates, friperie à moitié prix, garde-robe chez soi.
- (Fait, 28 décembre) **Armureries** : quatre en ville, un armurier à qui l'on parle, les dix armes exposées, accessoires, balles, gilet, fumigènes ; cambriolage la nuit.
- (Fait, 28 décembre) **Rencontres de la nuit** : six adultes sur les trottoirs, de 21 h à 5 h ; on parle, on demande un tuyau, on se met d’accord ou on se fait refuser ; la suite est un écran noir, jamais montrée ; réputation propre à chaque joueur.
- (Fait, 1er janvier 2027 : les cinq actes, 22 missions, trois fins) **Histoire « L'héritage »**, choisie par le propriétaire, à la place de l'ancienne : voir `docs/HISTOIRE.md`. Cinématiques avec des voix jouées, le moins robot possible.
- (Fait, 28 décembre) **Mode menu** : F10 ou menu Échap, pour découvrir le jeu sans passer par l'histoire.
- (Fait, 28 décembre) **Rubis** : nouvelles artistes et deux salons de danse privée, ajoutés par le propriétaire avec ChatGPT.
- (Fait, 29 décembre) **Personnages principaux créés avec Meshy** : Pixel, Fennec, Falco, Vasseur, Keller, Mme Sorel, Sacha, Le Borgne, Lina, Tarek, Nadia, Mme Irène, Sandro, Sélim, Rosa, la capitaine Morel.
- (Fait, 29 décembre) **Physique Jolt** : corps qui tombent vraiment, mobilier de rue qui vole, pare-chocs.
- (Fait, 29 décembre) **Effekseer** : explosions, étincelles, impacts, fumée, feu, nitro, geyser, confettis ; chargés dès le lancement.
- (Fait, 29 décembre) **Passants et policiers variés** : 1 024 personnes différentes (visage, peau, cheveux, habits, taille), policiers de plusieurs sortes ; tous parlent, avec de vraies voix.
- (Fait, 29 décembre) **Trois nouveaux gros coups** : le musée (Galerie Montclar), le yacht (Belle de Mai) et le train postal, placés dans la ville, jouables seul ou à plusieurs.
- (Fait, 29 décembre) **Équilibre de l'argent** : commerces, Rubis, étage du casino et coins de vente rapportent vraiment (une affaire se rembourse en une à deux semaines du jeu). Mesure : `--balance`.
- (Fait, 29 décembre) **Musique des boîtes** : frenchcore, hardtechno et tekno composés pour le jeu (dont Grieg et Beethoven version frenchcore) et techno d'artistes libres au techno ; rap américain (Luce Lutu, CuzOH, Hi-Rez, Kellee Maize) au Rubis, dans les bars et à la radio ; tubes de club et classiques en version house dans les autres boîtes. Les danseurs suivent le rythme du morceau.
- (Fait, 29 décembre) **Personnages et vêtements Meshy** : six têtes de départ, nouvelles pièces au début du jeu et en magasin, public du techno, artistes du Rubis (toutes habillées).
- (Fait, 29 décembre) **Ville pliée** : collines, rues qui tournent, ronds-points décorés.
- (Fait, 29 décembre) **Création du personnage** : homme ou femme, vrais vêtements au choix dès le début (haut, bas, chaussures, chapeau, lunettes) avec leurs couleurs ; ils restent dans la garde-robe. Le reste s'achète en ville.
- (Fait, 29 décembre) **Objets trop simples remplacés** : salle de sport, kebab, cellule, atelier mécanique.
- (Fait, 30 décembre) **Contrôle complet de tout le jeu** (« tu repasses tout point par point ») : vingt lieux à braquer, tous les intérieurs, tous les menus et tous les essais revus ; joueur fou (`--singe`) et visiteur (`--tour`) qui essaient chaque geste.
- (Fait, 30 décembre) **Boutiques de quartier** : seize métiers avec leurs rayons remplis ; église Saint-Aubin refaite.
- (Fait, 30 décembre) **Mode menu façon salon en ligne**, menus et écritures modernisés, vêtements sans trou, gestes visibles partout, bousculades, portières, passants à plusieurs avec un but, voix naturelles.
- (Fait, 31 décembre) **Personne ne reste à moitié sous la carte** après une chute, un choc ou un relevage, seul ou à plusieurs.
- (Fait, 31 décembre) **Production à la main** : graines choisies et plantées pot par pot (cinq herbes, des champignons), cocaïne et ecstasy en trois étapes avec des gestes et des attentes, trois gammes, la qualité vient du geste.
- (Fait, 31 décembre) **Consommer se prépare** : verser, former ses traces, rouler son joint ; champignons avec des visions que seul celui qui mange voit.
- (Fait, 31 décembre) **Livraisons** : on choisit le chargement, la quantité fait le nombre d'arrêts, le GPS les enchaîne ; clients, points de vente, grossistes, puis chauffeurs. Les grossistes ont une demande par jour (mesuré : hangar remboursé en 7,5 jours, siège en 13,5).
- (Fait, 31 décembre) **Quatre paliers de QG** : départ, refait à neuf avec une équipe, grand hangar, siège. Rien de ce qu'on a n'est effacé.
- (Fait, 31 décembre) **Mode menu pour les amis** : chacun a ses options ; ce qui touche la partie demande l'accord de l'hôte.
- (Fait, 31 décembre) **Limite du cartel** : ce qu'il achète par jour est borné et grandit avec le QG ; l'usine à fond se rembourse en 10,7 jours.
- (Fait, 31 décembre) **Une ville qui n'a plus l'air d'un rectangle** : chaque quartier est tourné dans son sens, boulevards en courbe, 23 parcs de plus au bord où la ville s'ouvre sur la campagne.
- (Fait, 31 décembre) **Carte refaite** : neuf quartiers en couleurs avec leur limite, boulevards bien visibles ; au départ seulement tes objectifs et ce qui est à toi, huit boutons pour allumer le reste (choix gardé, valable aussi sur le radar), endroits serrés réunis ; objectifs avec leur distance à côté du radar.
- (Fait, 31 décembre) **Contour de la ville, campagne et montagne** : la ville n'est plus un rectangle, routes de montagne, deux fermes de plus, plantations et dépôts cachés à piller, animaux, chasse et pêche avec revente, pause au golf.
- **V31 (fait)** : voir `V31_SUIVI.md`. Ordinateur du QG, activités, argent visible, banque entre amis, entreprises et employés, grande banque, étage du casino, raffinerie, repaires des bandes, adjoint et alertes, tableau de l’empire, guide.
- **Graphismes (fait, à vérifier sur une vraie carte)** : quatre profils dans un seul script, compteur F3, profil suivant F4 ; fichiers attendus : `GRAPHISMES.md`.
