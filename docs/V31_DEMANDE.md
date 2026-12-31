# V31 : le texte du propriétaire, mot pour mot

Le suivi (fait, en cours, reste) est dans `V31_SUIVI.md`.

```text
BREAKOUT – GRAND BANDITISME
MISE À JOUR V31 – ORGANISATION CRIMINELLE, PROGRESSION ET LIBERTÉ

Je veux que tu travailles sur la prochaine grosse mise à jour de mon jeu BREAKOUT – Grand Banditisme, actuellement en V30, développé sous Godot 4.8 pour PC Windows.

Lis l'intégralité de mes demandes avant de commencer.

Je veux que cette mise à jour améliore considérablement la progression, l'organisation des activités, le multijoueur, l'immersion et la gestion de notre empire criminel.

IMPORTANT

- Conserve toutes les fonctionnalités existantes.
- Analyse le projet actuel avant de modifier les systèmes.
- Réutilise les systèmes existants lorsqu'ils fonctionnent déjà.
- Ne casse pas les anciennes sauvegardes.
- Toutes les nouveautés doivent fonctionner en solo et en coopération à 2 ou 3 joueurs.
- Le jeu doit rester compatible avec une GTX 960 ou 1050 Ti et 8 Go de RAM.
- Aucun serveur payant.
- Aucun blocage par niveau pour les voitures, vêtements, armes et logements.
- Aucun flou de mouvement.
- Aucun contenu sexuel.
- Aucun système vide, décoratif sans utilité ou bâclé.
- Les fonctionnalités doivent être réellement jouables et reliées entre elles.
- Toute l'interface doit être en français.
- Les activités criminelles restent des mécaniques fictives de jeu.

==================================================
1. REFONTE COMPLÈTE DU QG ET DU SYSTÈME DE MISSIONS
==================================================

C'est probablement la modification la plus importante de cette mise à jour.

Actuellement, il y a énormément de choses à faire dans le jeu, mais le joueur peut rapidement être perdu.

On prend une voiture, on roule dans la ville et on ne sait plus forcément quoi faire, où aller, comment commencer une activité ou comment progresser.

Je veux donc centraliser les activités dans le QG et mieux accompagner le joueur.

1.1 – ORDINATEUR PORTABLE DU QG

Ajouter un véritable ordinateur portable interactif posé sur un bureau dans le QG.

Lorsqu'on interagit avec celui-ci, une interface moderne, propre, agréable et immersive s'ouvre.

Cet ordinateur devient le centre de gestion de notre organisation.

Il doit permettre de consulter toutes les activités disponibles dans le jeu, anciennes comme nouvelles.

Prévoir plusieurs catégories :

- Tableau de bord général
- Missions principales
- Missions secondaires
- Petits braquages
- Grands braquages
- Cambriolages
- Activités automobiles
- Trafic et production
- Livraisons
- Organisations rivales
- Conquête des territoires
- Entreprises légales
- Entreprises illégales
- Gestion des employés
- Gestion des propriétés
- Gestion du QG
- Finances
- Stocks
- Événements et urgences

Chaque catégorie doit être claire et correctement organisée.

Ajouter des icônes, des images, des descriptions et des indicateurs de progression.

Éviter les énormes listes de texte difficiles à comprendre.

1.2 – FICHE DÉTAILLÉE DE CHAQUE ACTIVITÉ

Quand on sélectionne une activité, afficher une fiche complète avec :

- Nom de l'activité
- Image ou aperçu du lieu
- Description
- Localisation
- Difficulté
- Gains potentiels
- Nombre de joueurs conseillé
- Possibilité de jouer seul
- Matériel nécessaire
- Coût éventuel
- Conditions d'accès
- Préparations nécessaires
- Progression des préparations
- Risques
- Récompenses
- Bouton pour commencer
- Bouton pour abandonner si déjà commencée

Lorsqu'une activité est indisponible, expliquer clairement pourquoi et comment la rendre disponible.

1.3 – SYSTÈME DE MISSION ACTIVE

Lorsqu'on sélectionne une activité et qu'on clique sur COMMENCER, cette activité devient notre mission active.

Une seule grande activité principale doit être active à la fois pour le groupe, afin d'éviter de perdre le joueur.

Une fois la mission commencée :

- Un objectif apparaît à l'écran.
- Un point GPS apparaît automatiquement.
- Un itinéraire est indiqué sur la carte.
- La destination est clairement identifiable.
- Les différentes étapes sont expliquées.
- Les objectifs terminés sont automatiquement validés.
- L'objectif suivant apparaît automatiquement.
- La progression est visible en permanence de manière discrète.

Exemple :

BRAQUAGE DU CASINO

Étape 1/5 – Préparer l'opération au QG
Étape 2/5 – Récupérer le matériel de mission
Étape 3/5 – Rejoindre le casino
Étape 4/5 – Récupérer le butin
Étape 5/5 – Terminer la fuite et sécuriser le butin

Le joueur doit toujours comprendre ce qu'il doit faire.

Il doit également pouvoir ouvrir son téléphone pour retrouver les informations de la mission en cours.

1.4 – ABANDON D'UNE MISSION

Le joueur doit pouvoir abandonner une activité à tout moment depuis son téléphone ou l'ordinateur du QG.

Afficher un message de confirmation :

« Abandonner cette activité ? Toutes les préparations et la progression liées à cette opération seront perdues. »

Lorsqu'on abandonne :

- Supprimer les objectifs de cette mission.
- Supprimer les repères GPS correspondants.
- Réinitialiser les préparations spécifiques.
- Supprimer les objets temporaires de mission.
- Réinitialiser les étapes de l'opération.
- Permettre de recommencer l'activité depuis le début.

Ne jamais supprimer les propriétés, véhicules, équipements permanents ou la progression générale du joueur.

Faire la différence entre abandon volontaire et fermeture normale du jeu.

Une sauvegarde normale doit permettre de conserver la progression d'une mission lorsque cela est techniquement possible.

1.5 – MISSIONS PARTAGÉES EN MULTIJOUEUR

Quand on joue à plusieurs, toute l'équipe doit participer à la même activité.

Lorsqu'une mission est lancée depuis le QG, les autres joueurs reçoivent une notification.

Tous les participants doivent avoir :

- La même mission.
- Les mêmes objectifs principaux.
- La même progression globale.
- Les mêmes informations importantes.
- Les mêmes destinations de mission.

Chaque joueur peut contribuer à la progression.

Si le joueur 1 termine une préparation, elle est validée pour toute l'équipe.

Si le joueur 2 récupère un objet de mission, il est comptabilisé pour toute l'équipe.

Si le joueur 3 accomplit un objectif, la mission progresse pour tout le monde.

Les joueurs doivent pouvoir se répartir les tâches et agir simultanément.

Éviter les validations en double et les duplications de récompenses.

Prévoir également :

- L'arrivée d'un joueur pendant une mission.
- La reconnexion d'un joueur.
- Le départ d'un participant.
- Un système de confirmation pour abandonner une mission collective.
- La synchronisation du butin.
- La synchronisation des préparations.
- La synchronisation des objectifs.

1.6 – CONSERVER LA LIBERTÉ DU MONDE OUVERT

Même avec ce système, le joueur doit rester libre.

Il doit pouvoir :

- Se promener.
- Acheter une voiture.
- Gérer ses entreprises.
- Acheter des vêtements.
- Modifier ses véhicules.
- Rentrer chez lui.
- Participer aux activités libres.
- Consulter ses finances.
- Gérer ses employés.

Il ne faut pas enfermer le joueur dans un couloir de mission.

Le système doit le guider sans lui retirer sa liberté.

Les entreprises et les employés continuent de fonctionner pendant les missions.

==================================================
2. NOUVEAUX GROS BRAQUAGES
==================================================

Tous les nouveaux braquages doivent être intégrés à l'ordinateur du QG, avec une préparation, une progression, des objectifs, des récompenses et une possibilité de les rejouer.

2.1 – IMMENSE BANQUE À BUTIN VARIABLE

Créer une nouvelle banque extrêmement grande, prestigieuse et difficile à braquer.

Elle doit être différente de la Banque Centrale déjà présente dans le jeu.

Je veux un bâtiment impressionnant avec :

- Une grande façade.
- Un immense hall.
- Des clients.
- Des employés.
- Des bureaux.
- Plusieurs étages.
- Des zones réservées.
- Plusieurs salles de coffres.
- De grandes réserves d'argent.
- Des systèmes de sécurité fictifs.
- Des animations et une ambiance crédibles.

La particularité principale de cette banque est le montant du butin disponible.

À chaque nouvelle opération, la somme totale disponible change.

Exemples de valeurs à équilibrer :

- 750 000 €
- 1 500 000 €
- 3 000 000 €
- 5 000 000 €
- 8 000 000 €
- 12 000 000 €

Lorsque le joueur entre normalement dans la banque, avant même de mettre sa cagoule ou de commencer le braquage, afficher discrètement le montant total disponible pour cette opération.

Exemple :

BUTIN TOTAL DISPONIBLE
4 850 000 €

Cette somme doit rester identique pendant toute l'opération et être synchronisée entre les joueurs.

Le joueur ne pourra quasiment jamais récupérer l'intégralité de cette somme.

Le véritable intérêt est de devoir choisir entre partir rapidement avec une petite partie du butin ou rester plus longtemps pour essayer de gagner beaucoup plus.

Plus le braquage dure :

- Plus la pression policière augmente.
- Plus les renforts deviennent importants.
- Plus la fuite devient difficile.
- Plus la situation devient dangereuse.
- Plus le risque de perdre le butin augmente.

Le joueur doit pouvoir décider lui-même du moment où il souhaite partir.

Éviter un chronomètre qui provoque automatiquement l'échec après une durée précise.

Un excellent joueur ou une équipe très organisée doit pouvoir tenter de récupérer une très grande partie du butin, avec une difficulté exceptionnelle mais raisonnable.

Afficher pendant le braquage :

- Butin total initial.
- Butin récupéré.
- Butin restant.
- Capacité des sacs.
- Temps écoulé.
- Pression policière.
- État des coéquipiers.

Le système doit être équilibré en solo, à deux et à trois.

2.2 – BRAQUAGE DU CASINO

Je veux pouvoir braquer le casino déjà existant.

Il faut modifier son organisation intérieure en conservant toutes ses activités actuelles.

Nouvelle organisation du bâtiment :

NIVEAU -1
La Fosse, combats clandestins et paris.

REZ-DE-CHAUSSÉE
Salle principale du casino, machines à sous, blackjack, roulette, poker, accueil et autres activités.

ÉTAGE 1
Nouvel étage entièrement consacré à la gestion financière et aux salles des coffres du casino.

ÉTAGE 2 ET SUPÉRIEURS
Hôtel, appartements, suites et chambres déjà existantes.

Le nouvel étage doit comprendre :

- Des bureaux.
- Des employés.
- Des salles de comptage.
- Des réserves de jetons.
- Des réserves d'argent.
- Plusieurs coffres.
- Une grande salle des coffres.
- Des documents interactifs.
- Des objets de mission.
- Des zones sécurisées fictives.
- Une décoration cohérente avec le casino.

Le braquage doit obligatoirement pouvoir être préparé depuis le QG.

Intégrer des préparations variées et des mécaniques de jeu comme :

- Chercher des documents de mission.
- Résoudre des énigmes pour découvrir des codes fictifs.
- Trouver des éléments nécessaires à l'opération.
- Utiliser les perceuses déjà présentes dans le jeu.
- Utiliser les mini-jeux de décodeur existants.
- Choisir une équipe.
- Choisir une approche parmi plusieurs possibilités scénarisées.

Les codes, documents et contenus des coffres doivent changer entre les différentes parties.

Le casino doit rester accessible normalement lorsqu'aucun braquage n'est en cours.

Les activités de jeu, l'hôtel et La Fosse doivent continuer de fonctionner.

2.3 – GRAND DÉPÔT D'OR ET RAFFINERIE

Créer un grand établissement spécialisé dans le travail de l'or, idéalement dans une zone industrielle de Valmère.

Je veux un véritable lieu vivant avec des employés qui travaillent et des ateliers crédibles.

Prévoir :

- Une réception.
- Des bureaux.
- Des ateliers d'orfèvrerie.
- Des employés en tenue de travail.
- Des machines industrielles animées.
- Des espaces de fabrication de bijoux.
- Des lingots.
- Des pièces d'or.
- Des bijoux précieux.
- Des réserves.
- Une immense salle de stockage.
- Des coffres.

Les employés doivent avoir des animations donnant l'impression qu'ils travaillent réellement l'or.

Le joueur peut préparer le braquage de cet établissement depuis son QG.

Le butin comprend plusieurs catégories :

- Lingots d'or.
- Bijoux.
- Montres.
- Pièces de collection.
- Objets précieux.
- Matières premières fictives.

L'or possède un poids important.

Les sacs ont une capacité limitée et le joueur doit choisir les objets qu'il souhaite emporter.

Après le braquage, le joueur peut :

- Revendre son butin.
- Conserver son or.
- Stocker ses lingots au QG.
- Exposer certains objets précieux.
- Attendre une évolution de la valeur de l'or.

Les quantités et la valeur du stock peuvent varier entre les opérations.

2.4 – BRAQUAGE DES ORGANISATIONS CRIMINELLES RIVALES

Les organisations rivales doivent elles aussi posséder une véritable économie et des stocks physiques.

Cela concerne notamment :

- Les Loups du Canal.
- La Fratrie.
- Le Cercle.
- Les autres organisations présentes dans le jeu.

Chaque organisation possède selon sa puissance :

- Des réserves d'argent.
- Des stocks de marchandises.
- Des locaux.
- Des entrepôts.
- Des véhicules.
- Des employés.
- Des lieux de production fictifs.
- Des propriétés.
- Des points de vente.
- Des objets de valeur.

Dans leurs bâtiments, on doit voir des personnages travailler, discuter, transporter des cartons ou gérer leurs marchandises.

Depuis l'ordinateur du QG, on peut sélectionner une opération contre une organisation rivale.

Le contenu de leurs stocks doit dépendre de leur activité et de leur richesse actuelle.

Si on récupère une partie de leurs ressources, cela doit avoir de vraies conséquences dans le jeu.

Exemples :

- Diminution de leur richesse.
- Baisse temporaire de leur influence.
- Perte de certaines ressources.
- Tensions entre les organisations.
- Tentative de représailles.
- Demande de trêve.
- Modification de la guerre des territoires.

Les organisations doivent pouvoir se reconstruire progressivement.

Il ne faut pas que leurs stocks réapparaissent instantanément après une opération.

==================================================
3. PARTAGE D'ARGENT ET DE PROPRIÉTÉS EN MULTIJOUEUR
==================================================

3.1 – VIREMENTS BANCAIRES ENTRE JOUEURS

Ajouter une véritable application bancaire dans le téléphone ou améliorer celle qui existe déjà.

Le joueur doit pouvoir sélectionner un autre joueur de sa partie et lui envoyer de l'argent.

Prévoir :

- Sélection du joueur.
- Affichage du solde disponible.
- Saisie libre du montant.
- Confirmation du virement.
- Notification de réception.
- Historique des transactions.
- Actualisation immédiate des soldes.

Le joueur doit pouvoir donner 100 €, 10 000 €, 100 000 € ou plusieurs millions s'il possède réellement cet argent.

Conserver la distinction entre argent propre et argent sale.

Empêcher les montants négatifs, les duplications et les transferts impossibles.

3.2 – OFFRIR DES VÉHICULES

Permettre à un joueur d'offrir une voiture, une moto ou un autre véhicule personnel à un ami.

Le véhicule doit conserver :

- Sa marque.
- Son modèle.
- Sa couleur.
- Ses modifications.
- Ses améliorations.
- Son état.
- Sa valeur.
- Ses personnalisations.

L'ancien propriétaire perd le véhicule et le nouveau le récupère dans son garage.

Le destinataire doit accepter le cadeau.

3.3 – OFFRIR DES MAISONS ET DES PROPRIÉTÉS

Depuis le téléphone, permettre de transférer une propriété à un autre joueur.

Cela concerne :

- Les appartements.
- Les maisons.
- Les villas.
- Les penthouses.
- Les garages.
- Les propriétés compatibles.

Le joueur doit pouvoir acheter une maison et l'offrir ensuite à un ami.

Conserver les améliorations et la décoration lorsque cela est possible.

Prévoir une confirmation des deux joueurs.

Vérifier que le transfert ne supprime pas accidentellement des véhicules, des objets personnels ou des stocks appartenant à l'ancien propriétaire.

3.4 – FINANCES COMMUNES DU GANG

Ajouter également un compte commun au gang.

Chaque joueur peut y déposer volontairement de l'argent.

Cet argent peut servir à :

- Améliorer le QG.
- Acheter du matériel collectif.
- Financer des opérations.
- Acheter des entreprises communes.
- Payer les employés.
- Acheter des véhicules collectifs.

Prévoir des permissions de gestion et un historique des dépenses.

Les finances personnelles doivent rester séparées des finances collectives.

==================================================
4. ACHAT ET GESTION DE VÉRITABLES ENTREPRISES LÉGALES
==================================================

Actuellement, nous possédons déjà certaines activités commerciales et illégales.

Je veux développer beaucoup plus fortement la partie entrepreneur du jeu.

Le joueur doit pouvoir devenir un véritable chef d'entreprise en parallèle de sa vie criminelle.

4.1 – ENTREPRISES À ACHETER

Ajouter ou approfondir les entreprises suivantes en réutilisant les bâtiments déjà présents lorsque c'est possible :

- Station-service.
- Restaurant.
- Garage automobile.
- Concession automobile.
- Entreprise de transport.
- Entreprise de déménagement.
- Station de lavage.
- Salle de sport.
- Salon de coiffure.
- Boulangerie.
- Supermarché.
- Boutique de vêtements.
- Magasin de téléphones.
- Entrepôt logistique.
- Hôtel.
- Bar.
- Boîte de nuit.
- Société immobilière.
- Entreprise de location de véhicules.
- Casino, si compatible avec la progression.

Chaque entreprise possède :

- Un prix d'achat.
- Une valeur de revente.
- Des revenus.
- Des dépenses.
- Des salariés.
- Des salaires.
- Des améliorations.
- Une fréquentation.
- Une rentabilité.
- Une réputation.
- Des événements occasionnels.

Toutes les entreprises doivent être accessibles financièrement sans blocage artificiel par niveau pour les biens concernés par mes règles initiales.

4.2 – AMÉLIORATION DES ENTREPRISES

Le joueur peut investir progressivement pour améliorer chaque entreprise.

Exemples :

- Agrandir les locaux.
- Moderniser les équipements.
- Améliorer la décoration.
- Recruter davantage de personnel.
- Acheter des véhicules professionnels.
- Augmenter la capacité de stockage.
- Améliorer les conditions de travail.
- Engager un responsable.
- Développer une nouvelle succursale.

Les améliorations doivent avoir un impact visible sur le bâtiment lorsque c'est possible.

Une petite entreprise doit pouvoir devenir une grande entreprise rentable après plusieurs investissements.

4.3 – ARGENT PROPRE ET ARGENT SALE

Conserver le système existant d'argent propre et d'argent sale.

Développer la mécanique fictive de blanchiment déjà présente dans BREAKOUT.

Lorsque le joueur possède une entreprise compatible, il peut utiliser une interface de gestion abstraite pour convertir progressivement une partie de son argent sale en argent propre.

Chaque entreprise possède une capacité de traitement définie par les règles du jeu.

Afficher notamment :

- Argent propre disponible.
- Argent sale disponible.
- Montant en cours de traitement.
- Temps restant.
- Capacité de l'entreprise.
- Niveau de surveillance fiscale.
- Historique des opérations.

Conserver un risque économique et judiciaire dans le jeu.

Cette fonctionnalité doit rester une simulation abstraite avec des statistiques fictives, sans reproduire de véritables procédés financiers illégaux.

Je veux que l'acquisition d'entreprises légales devienne un véritable objectif de progression lorsque le joueur commence à accumuler beaucoup d'argent.

==================================================
5. AUTOMATISATION PROGRESSIVE DES ACTIVITÉS
==================================================

C'est l'un des systèmes les plus importants pour rendre la progression addictive et satisfaisante.

Je veux que le joueur commence en faisant beaucoup de choses lui-même.

Puis, progressivement, il gagne suffisamment d'argent pour recruter des employés et déléguer son travail.

5.1 – DÉBUT DE PARTIE

Au début, le joueur ne possède pratiquement rien.

Il doit personnellement participer aux différentes étapes des activités déjà présentes dans le jeu.

Il doit gérer ses stocks, réaliser les interactions de production existantes, récupérer les marchandises, effectuer les déplacements et réaliser ses ventes.

Il comprend ainsi le fonctionnement de chaque activité.

Les interactions doivent rester intéressantes et éviter les clics répétitifs inutiles.

5.2 – PREMIERS EMPLOYÉS

Lorsque le joueur embauche son premier employé, une partie du travail est automatiquement réalisée.

Lorsqu'il embauche un deuxième employé, une autre partie du travail peut être déléguée.

Plus il recrute et investit, moins il est obligé de réaliser lui-même les tâches répétitives.

Exemple de progression à adapter :

0 employé
Le joueur réalise toutes les tâches.

1 employé
Une partie de l'activité est automatisée.

2 employés
Plusieurs tâches sont prises en charge.

3 employés
La majorité du fonctionnement quotidien est automatisée.

4 employés
Le joueur intervient principalement dans les décisions importantes.

5 employés et un responsable
L'entreprise peut fonctionner de manière autonome selon ses ressources disponibles.

Ces chiffres sont des exemples à équilibrer selon chaque activité.

5.3 – AUTOMATISATION COMPLÈTE

À terme, le joueur doit pouvoir déléguer :

- Les interactions répétitives de production.
- La gestion des stocks.
- Les déplacements professionnels.
- Les livraisons.
- Les ventes.
- La gestion des salariés.
- Les tâches quotidiennes.
- La gestion opérationnelle d'une entreprise.

Cela concerne les activités légales et les systèmes criminels fictifs déjà présents.

Une activité automatisée doit continuer de fonctionner pendant que le joueur :

- Réalise un braquage.
- Se promène en ville.
- Conduit.
- Achète des véhicules.
- Joue au casino.
- Gère une autre entreprise.
- Réalise une mission principale.
- Joue avec ses amis.

Le joueur doit toujours pouvoir reprendre manuellement une activité s'il en a envie.

5.4 – GESTION DES EMPLOYÉS

Chaque employé possède une fiche avec :

- Prénom et nom.
- Photo ou portrait.
- Poste.
- Salaire.
- Expérience.
- Compétences.
- Efficacité.
- Loyauté.
- Ancienneté.
- Activité actuelle.
- Lieu de travail.

Permettre de :

- Recruter.
- Licencier.
- Promouvoir.
- Augmenter le salaire.
- Changer le poste.
- Affecter à une entreprise.
- Affecter à une tâche.
- Nommer responsable.

Les employés doivent progresser avec le temps.

Un employé expérimenté doit être plus intéressant qu'une nouvelle recrue dans son domaine.

5.5 – EMPLOYÉS VISIBLES DANS LES ENTREPRISES

Lorsqu'on visite une entreprise, on doit voir les employés présents et occupés.

Ils doivent utiliser des animations adaptées :

- Marcher.
- Discuter.
- Travailler.
- Utiliser des machines.
- Déplacer des cartons.
- Gérer un bureau.
- Accueillir les clients.
- Conduire un véhicule professionnel lorsque nécessaire.

Lorsqu'on est loin, remplacer leur simulation physique par une simulation économique simplifiée.

Il ne faut surtout pas simuler physiquement plusieurs centaines de personnages en permanence.

5.6 – REVENUS ET RENTABILITÉ

Depuis le téléphone et l'ordinateur du QG, afficher pour chaque activité :

- Revenus du jour.
- Dépenses.
- Salaires.
- Bénéfice net.
- Valeur des stocks.
- Production actuelle.
- Capacité maximale.
- Rentabilité.
- Nombre d'employés.
- Niveau d'automatisation.
- Problèmes éventuels.

Ajouter également un résumé global de toutes les entreprises.

Je veux ressentir la satisfaction de voir mon organisation gagner de plus en plus d'argent pendant que je joue.

Les revenus automatiques doivent être équilibrés pour éviter de devenir milliardaire trop rapidement.

==================================================
6. ARGENT PHYSIQUEMENT VISIBLE DANS LE QG
==================================================

Actuellement, lorsqu'on arrive dans le QG, il y a déjà beaucoup de billets visibles alors qu'on est encore pauvre.

Je veux absolument corriger ce problème.

6.1 – APPARITION PROGRESSIVE DES BILLETS

Le QG doit refléter notre véritable richesse.

Lorsqu'on possède très peu d'argent, les tables, les étagères et les coffres doivent être presque vides.

Plus notre richesse augmente, plus des liasses, des sacs et des piles de billets apparaissent.

Exemple visuel à équilibrer :

0 à 5 000 €
Aucun billet décoratif ou presque.

5 000 à 20 000 €
Quelques liasses sur un bureau.

20 000 à 50 000 €
Quelques piles de billets.

50 000 à 100 000 €
Plusieurs liasses dans les coffres.

100 000 à 500 000 €
Des sacs d'argent et des étagères partiellement remplies.

500 000 à 1 000 000 €
De grandes piles de billets.

1 000 000 à 5 000 000 €
Plusieurs coffres et tables remplis.

5 000 000 à 20 000 000 €
Des palettes de billets et de grosses réserves.

20 000 000 € et plus
Une véritable salle des richesses impressionnante.

Utiliser en priorité l'argent liquide réellement stocké dans le QG pour déterminer l'affichage.

Lorsque le joueur dépense ou retire son argent, les billets doivent progressivement disparaître.

Les modèles visuels ne doivent pas créer une deuxième réserve d'argent récupérable gratuitement.

6.2 – AUTRES RICHESSES VISIBLES

Ajouter également des emplacements pour exposer :

- Les lingots d'or.
- Les bijoux.
- Les montres.
- Les diamants.
- Les objets rares.
- Les œuvres d'art.
- Les sacs de butin.
- Les collections du joueur.

Le QG doit évoluer visuellement en fonction de notre réussite.

En coopération, les richesses communes doivent être identiques pour tous les joueurs.

6.3 – OPTIMISATION

Ne pas créer des centaines de milliers de billets individuels.

Utiliser des modèles regroupés, des piles préfabriquées, des textures et des niveaux de détail.

L'objectif est d'obtenir une impression de richesse gigantesque avec un impact minimal sur les performances.

==================================================
7. SYSTÈME D'ADJOINT ET DE BRAS DROIT
==================================================

Lorsque notre organisation devient suffisamment importante, je veux pouvoir nommer un véritable adjoint.

Il devient notre principal interlocuteur pour la gestion de l'empire.

7.1 – RÔLE DE L'ADJOINT

L'adjoint peut :

- Superviser les entreprises.
- Informer le joueur des problèmes.
- Présenter les résultats financiers.
- Signaler les événements importants.
- Gérer certaines décisions automatiques.
- Proposer des investissements.
- Signaler les tensions avec les rivaux.
- Superviser les responsables.
- Présenter de nouvelles opportunités.
- Donner des missions de gestion.

Il doit être possible de le rencontrer physiquement au QG.

Il doit également apparaître dans les contacts du téléphone.

7.2 – APPELS ET MESSAGES DYNAMIQUES

L'adjoint doit pouvoir nous appeler ou nous envoyer des messages en fonction de ce qui se passe réellement dans notre partie.

Exemples de dialogues :

« Patron, on a un problème au port. Il faudrait que tu viennes voir ça. »

« Les Loups du Canal commencent à s'intéresser à notre territoire. »

« On vient de terminer une grosse journée. Les affaires ont rapporté 185 000 €. »

« Le garage tourne à pleine capacité. On pourrait envisager un agrandissement. »

« J'ai besoin de ton accord pour recruter deux personnes supplémentaires. »

« Une de nos entreprises vient d'être attaquée. Tu veux intervenir personnellement ou me laisser gérer ? »

Les messages doivent correspondre à de véritables événements du jeu.

Éviter les notifications répétitives ou inutiles.

==================================================
8. ÉVÉNEMENTS DYNAMIQUES ET DÉFENSE DE L'EMPIRE
==================================================

Une fois que le joueur a terminé l'histoire principale et automatisé une grande partie de ses activités, je ne veux pas qu'il s'ennuie.

Il doit continuer à avoir des choses intéressantes à faire.

8.1 – ATTAQUES DES ORGANISATIONS RIVALES

Les organisations rivales peuvent occasionnellement tenter de s'en prendre à nos intérêts.

Exemples d'événements :

- Tentative de prise de contrôle d'un territoire.
- Attaque d'un entrepôt.
- Vol d'une partie d'un stock.
- Menace contre une entreprise.
- Tentative de récupération d'un point de vente.
- Attaque contre un garage.
- Problème dans une boîte de nuit.
- Prise d'otages au Rubis.
- Disparition d'un employé.
- Conflit entre deux équipes.
- Tentative de rachat hostile.
- Dégradation d'une propriété.
- Crise importante dans une entreprise.
- Intervention policière scénarisée.

Ces événements doivent être liés à la situation réelle du joueur et aux relations avec les autres organisations.

8.2 – CHOIX DU JOUEUR

Lorsqu'un événement se déclenche, le joueur reçoit un appel ou une notification.

Exemple :

ALERTE ORGANISATION

Entreprise concernée : Le Rubis
Événement : Prise d'otages
Niveau de menace : Élevé
Organisation concernée : Les Loups du Canal
Temps disponible : 8 minutes
Conséquences possibles : Fermeture temporaire et perte de revenus

Choix disponibles :

- Intervenir personnellement.
- Intervenir avec ses amis.
- Envoyer son adjoint.
- Envoyer une équipe de PNJ.
- Négocier lorsque l'événement le permet.
- Ignorer l'événement.

Chaque décision doit avoir des conséquences différentes.

Si on intervient personnellement, une véritable mission commence avec des objectifs et un lieu précis.

Si on délègue, le résultat dépend des caractéristiques de l'équipe, de l'adjoint et des améliorations de l'entreprise.

8.3 – CONSÉQUENCES

Les conséquences possibles comprennent :

- Perte temporaire de revenus.
- Perte d'une partie des stocks.
- Réparations nécessaires.
- Fermeture temporaire.
- Baisse de réputation.
- Perte d'influence.
- Perte temporaire d'un territoire.
- Augmentation des tensions.
- Nouvelle mission de récupération.
- Amélioration du respect si l'intervention réussit.

Il ne faut pas détruire plusieurs dizaines d'heures de progression à cause d'un événement aléatoire.

Les pertes importantes doivent rester récupérables.

8.4 – FRÉQUENCE ET ÉQUILIBRAGE

Je ne veux pas recevoir un appel toutes les deux minutes.

Les événements doivent être suffisamment espacés.

Prévoir :

- Une fréquence configurable.
- Un délai entre deux événements importants.
- Une protection pendant certaines missions principales.
- Une protection pendant les cinématiques.
- Une protection pendant les gros braquages.
- Une limite d'événements simultanés.
- Une possibilité de délégation automatique.
- Une option pour réduire ou désactiver les événements dynamiques.

La difficulté et la fréquence peuvent évoluer selon :

- La richesse du joueur.
- Le nombre d'entreprises.
- Les territoires contrôlés.
- Les ennemis.
- Les relations diplomatiques.
- La réputation.
- La puissance de l'organisation.

Un joueur débutant ne doit pas être constamment attaqué.

Un joueur très puissant doit avoir des responsabilités importantes sans être dérangé en permanence.

==================================================
9. TABLEAU DE BORD GLOBAL DE L'EMPIRE
==================================================

Je veux une interface permettant de comprendre toute notre progression en quelques secondes.

Depuis le PC du QG et une version simplifiée sur le téléphone, afficher :

FINANCES

- Argent liquide.
- Argent bancaire.
- Argent sale.
- Argent propre.
- Argent collectif.
- Fortune totale.
- Revenus journaliers.
- Dépenses journalières.
- Bénéfice net.

ORGANISATION

- Nombre d'employés.
- Nombre de responsables.
- Nombre d'entreprises.
- Nombre de propriétés.
- Nombre de véhicules.
- Nombre de territoires.
- Niveau d'automatisation.
- Relations avec les organisations rivales.

ACTIVITÉS

- Mission active.
- Préparations en cours.
- Activités disponibles.
- Stocks disponibles.
- Entreprises en difficulté.
- Urgences.
- Opportunités.

PROGRESSION

- Niveau du gang.
- Spécialités.
- Valeur des propriétés.
- Valeur des véhicules.
- Valeur des entreprises.
- Valeur des collections.
- Historique de la fortune.
- Historique des bénéfices.

Ajouter des graphiques simples, des indicateurs de progression et des comparaisons entre les journées.

Je veux pouvoir regarder mon tableau de bord et ressentir que mon empire grandit réellement.

==================================================
10. AMÉLIORATION DU GUIDE ET DE L'EXPLICATION DU JEU
==================================================

Le jeu commence avec 300 €, une Renault Twingo 2 et un studio.

Le premier grand objectif reste l'achat du QG à 9 000 €.

Avant même de posséder le QG, le joueur doit pouvoir consulter une version simplifiée des activités disponibles depuis son téléphone.

Sinon, il risque de ne pas savoir comment gagner ses premiers 9 000 €.

Ajouter un accompagnement progressif.

Exemple :

- Découvrir son studio.
- Découvrir son téléphone.
- Récupérer sa voiture.
- Choisir une première activité.
- Comprendre comment gagner de l'argent.
- Comprendre comment revendre son butin.
- Comprendre la différence entre argent propre et argent sale.
- Économiser pour acheter le QG.
- Acheter le QG.
- Découvrir l'ordinateur portable.
- Lancer sa première véritable opération.
- Recruter son premier employé.
- Acheter sa première entreprise.
- Automatiser sa première activité.

Chaque nouvelle fonctionnalité importante doit être expliquée lors de sa première utilisation.

Prévoir un bouton d'aide dans chaque interface complexe.

Le guide doit pouvoir être désactivé et réactivé à tout moment.

Ne jamais obliger le joueur à suivre un long tutoriel s'il connaît déjà le jeu.

==================================================
11. PROGRESSION GÉNÉRALE RECHERCHÉE
==================================================

Voici l'expérience que je veux que le joueur ressente.

DÉBUT DE PARTIE

- On possède 300 €.
- On habite dans un petit studio.
- On conduit une Twingo.
- On travaille personnellement.
- On réalise de petites activités.
- On économise pour son QG.
- Chaque centaine d'euros compte.

DÉVELOPPEMENT

- On achète son QG.
- On commence les gros braquages.
- On améliore son matériel.
- On recrute ses premiers employés.
- On achète ses premières entreprises.
- On commence à automatiser certaines activités.
- On gagne plusieurs milliers d'euros.

MILIEU DE PARTIE

- On possède plusieurs propriétés.
- On dirige plusieurs équipes.
- On contrôle des territoires.
- On possède des entreprises légales et illégales.
- On réalise des opérations importantes.
- On gagne de l'argent pendant qu'on joue.
- On devient progressivement millionnaire.

FIN DE PARTIE

- On dirige une véritable organisation.
- On possède une grande fortune.
- On possède de nombreuses entreprises.
- On dispose d'un adjoint.
- On peut automatiser presque toutes les activités répétitives.
- On possède des véhicules et des propriétés exceptionnelles.
- Le QG est rempli de richesses.
- On prend des décisions importantes.
- On doit défendre notre empire.
- On peut continuer à réaliser des braquages personnellement pour le plaisir.

APRÈS LA FIN DE L'HISTOIRE

- Le monde continue de vivre.
- Les organisations rivales évoluent.
- Les entreprises continuent de fonctionner.
- Les événements dynamiques continuent.
- De nouvelles opportunités apparaissent.
- On peut continuer à investir.
- On peut développer sa fortune.
- On peut jouer avec ses amis librement.
- On peut continuer sa sauvegarde sans limite artificielle.

L'objectif est que le joueur ait toujours envie de faire une dernière mission, d'acheter une nouvelle entreprise, d'embaucher une nouvelle personne ou d'atteindre un nouveau montant de richesse.

==================================================
12. EXIGENCES TECHNIQUES ET SAUVEGARDES
==================================================

Le jeu est développé sous Godot 4.8.

Je veux une architecture propre et évolutive.

Avant de créer de nouveaux scripts, vérifie les systèmes déjà présents dans le projet pour éviter les doublons.

Prévoir une gestion centralisée et cohérente pour :

- Les missions.
- Les objectifs.
- Les préparations.
- Les événements.
- Les entreprises.
- Les employés.
- Les propriétés.
- L'économie.
- Les stocks.
- Les finances.
- Les notifications.
- Les organisations rivales.
- Les données multijoueurs.
- Les sauvegardes.

Toutes les données importantes doivent être sauvegardées.

Prévoir une migration compatible avec les anciennes sauvegardes V30.

En multijoueur, l'hôte doit faire autorité sur les données économiques, les transferts, les validations de missions et les récompenses.

Éviter les duplications d'argent, de véhicules, d'objets et de propriétés.

Les joueurs qui rejoignent une partie doivent recevoir l'état actuel du monde partagé.

Optimiser les performances :

- Simulation simplifiée des entreprises éloignées.
- Chargement progressif des intérieurs.
- Personnages physiques uniquement lorsque nécessaire.
- Réutilisation des modèles.
- Niveaux de détail adaptés.
- Regroupement des objets décoratifs.
- Limitation des calculs inutiles.
- Synchronisation réseau uniquement des informations nécessaires.

Ne pas transformer le jeu en une simulation trop lourde pour les petites configurations.

==================================================
13. ORDRE DE DÉVELOPPEMENT SOUHAITÉ
==================================================

Je veux que tu réalises cette mise à jour progressivement dans cet ordre logique :

PHASE 1
Analyse du projet actuel, des scripts, des sauvegardes et du multijoueur.

PHASE 2
Ordinateur du QG, catalogue des activités et système centralisé de missions.

PHASE 3
Objectifs, GPS, abandon des missions, guide et synchronisation multijoueur.

PHASE 4
Argent visible dans le QG et évolution visuelle des richesses.

PHASE 5
Application bancaire, virements, cadeaux, véhicules et propriétés entre joueurs.

PHASE 6
Entreprises légales, gestion financière et amélioration des systèmes économiques existants.

PHASE 7
Employés, délégation, responsables et automatisation progressive.

PHASE 8
Nouvelle immense banque à butin variable.

PHASE 9
Nouvel étage du casino et braquage complet.

PHASE 10
Dépôt d'or et ateliers d'orfèvrerie.

PHASE 11
Opérations contre les organisations rivales et économie des gangs.

PHASE 12
Adjoint, appels, événements dynamiques et défense de l'empire.

PHASE 13
Tableau de bord global, équilibrage, optimisation et tests complets.

==================================================
14. CONSIGNES FINALES
==================================================

Je veux que tu prennes en compte l'intégralité de ce document, jusqu'au point 14 inclus.

Ne saute aucune fonctionnalité sans me l'indiquer.

Si tu as accès aux fichiers du projet, analyse-les et commence réellement l'intégration.

Je ne veux pas seulement une liste d'idées ou une explication théorique.

Je veux des modifications concrètes du jeu.

Si le travail est trop important pour être terminé en une seule réponse, travaille par phases et conserve un document de suivi dans le projet indiquant :

- Les fonctionnalités terminées.
- Les fonctionnalités en cours.
- Les fonctionnalités restantes.
- Les fichiers modifiés.
- Les problèmes rencontrés.
- Les tests réalisés.
- Les éléments qui restent à vérifier.

Ne prétends jamais qu'une fonctionnalité est terminée si elle ne fonctionne pas réellement.

Ne supprime pas des fonctionnalités existantes pour simplifier le travail.

Ne remplace pas mes systèmes complets par des versions simplifiées.

Ne crée pas de faux boutons, de menus sans fonctionnement ou de bâtiments impossibles à utiliser.

Vérifie les erreurs Godot, les références de scènes, les signaux, les sauvegardes, les transitions et la compatibilité multijoueur.

L'objectif final est de faire de BREAKOUT une véritable simulation de progression dans le grand banditisme français.

Je veux que le joueur commence avec presque rien et puisse terminer à la tête d'un immense empire criminel et commercial.

Je veux qu'il ressente constamment son évolution, aussi bien visuellement que financièrement et dans sa manière de jouer.

Au début, il travaille pour gagner de l'argent.

À la fin, il possède une organisation qui travaille pour lui.

Mais il doit toujours conserver la liberté de retourner lui-même sur le terrain.
```
