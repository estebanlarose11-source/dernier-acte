# L'héritage : toute l'histoire

Choisie par le propriétaire le 1er janvier 2027 (il n'aimait pas l'ancienne, « qui m'a donné ? » ; elle est dans l'historique git, avant ce changement). À garder en tête : **une seule histoire, carrée, chaque personnage a son rôle et ouvre une partie du jeu**. Le business (QG, drogue, revente, quartiers, entreprises) reste libre entre les missions, et sert à se préparer. On peut avancer sans toucher à la drogue.

## Le départ
Aldo, dit « le Vieux », tenait Valmère depuis trente ans. Il est mort deux mois avant ta sortie (huit ans de prison) : les freins, dans les virages du col, la nuit. Le lendemain, quatre personnes se partageaient la ville. Il te laisse une Twingo, un studio payé jusqu'à Noël et des **cassettes**, une ou deux par acte.

## La vérité (à ne jamais contredire)
Aldo voulait échanger ses papiers (trente ans de Vasseur, et trente ans de lui) contre ta sortie de prison. Il avait rendez-vous avec **Keller**, au sommet du col, à trois heures du matin.
- **Pixel** a fixé ce rendez-vous au téléphone. Aldo lui avait dit de prendre une cabine ; il pleuvait, elle a appelé du QG, et elle lui a menti. C'est son seul mensonge, celui dont elle plaisante dans l'acte 1.
- **Vasseur** écoutait la ligne. Il a coupé lui-même les freins neufs, le soir, au garage, un cigare à la bouche.
- Minuit et demi : il dîne chez **Madame Sorel** et dit : « avant le jour, Hélène, vous serez riche ». Elle compose quatre chiffres du numéro d'Aldo, raccroche, puis appelle Sacha.
- Deux heures : **Sacha** appelle **le Borgne** (« le Vieux est mort, viens, on partage »). Il n'a pas prévenu Aldo : Vasseur tenait son petit frère Ilan en prison.
- Le Borgne croit à une blague, raccroche et se rendort. Trois heures dix : l'accident.

**Un seul a coupé les freins. Les trois autres se sont tus.** Aldo leur a pardonné d'avance (« c'est moi qui leur ai appris »). Chaque acte mène au suivant par un coup de téléphone.

## Qui est qui
| Personnage | Rôle dans l'histoire | Ce qu'il ouvre |
|---|---|---|
| Pixel | Ta guide, du début à la fin. Son mensonge a coûté la vie à Aldo | Revente, braquages, QG |
| Falco | Chauffeur d'Aldo. Malade ce soir-là, il s'en veut ; le rapport prouve que les freins étaient bons | Voitures, Mirko |
| Tarek | Vend au coin des Halles. Tu sauves sa mère (acte 3) | La vente |
| Le Borgne | Les quais. A perdu son œil pour Aldo en 1994, jamais remercié | Acte 2 |
| Sacha | Les cités. Sorti d'une cave à douze ans par Aldo | Acte 3 |
| Madame Sorel | Les nuits. Hélène ; elle et Aldo devaient partir en bateau | Acte 4 |
| Vasseur | Le commissaire, bientôt préfet. Le cigare, c'est lui | Acte 5 |
| Keller | L'enquêtrice honnête. Attendait Aldo en haut du col | Actes 3 et 5 |
| Fennec | Ton compagnon de cellule, payé en cigarettes pour t'écouter | Acte 5 |
| Lina | La journaliste à qui l'on coupe ses articles | Acte 5 |

## Les actes (tous faits)
1. **Le retour** : a1 Le Café du Marché, a2 Le chauffeur, a3 Le coin des Halles, a4 Le rideau de fer, a5 La recette du Borgne.
2. **Les quais** : b1 Le carton d'invitation (le registre du port, les cigares), b2 Le camion blanc, b3 L'entrepôt (vrai casse : `r_loups` ; la cassette jamais ouverte), b4 L'enterrement (le « merci » d'Aldo). Choix : le Borgne reste, ou prend le train.
3. **Les cités** : c1 Le roi des cités (l'hôpital), c2 Le cahier du prêteur (casse : `preteur` ; brûler ou garder), c3 Le petit frère (première rencontre avec Keller), c4 Le troisième virage. Choix : partager avec Sacha, ou reprendre les rues.
4. **Les nuits** : d1 Tenue correcte exigée (Vasseur et son cigare), d2 Les carnets, d3 Le coffre du commissaire (casse : `delorme` ; la voix de Pixel), d4 Minuit et demi. Choix : Madame Sorel témoigne, ou s'en va.
5. **La ville** : e1 Celui d'à côté, e2 La Porsche noire (le vrai rapport), e3 La petite clef plate (rendue à la sortie de prison, dans ta poche depuis le premier jour), e4 Le coffre quatre-vingt-quatorze (casse : `banque` ; la dernière cassette), e5 L'aube.

**Fins** : Le fauteuil (prendre sa place), Dimanche (tout donner à Keller et partir), et La table, seulement si le Borgne, Sacha et Madame Sorel sont tous restés (`tous`).

**Cassettes** : le film du début, a3, b4 (pour le Borgne), c4 (par Sacha), d4 (par Madame Sorel), e4 (le coffre).

**Rythme** : certaines missions demandent une notoriété (`nom1` à `nom4` dans `conseils.gd` : 500, 1 500, 3 500, 7 000), un braquage réussi ou une entreprise. On peut finir l'histoire sans toucher à la drogue.

**Ce que les choix changent** : `Missions.decider` et `finir` (mémoire des gens, paix ou haine des bandes, influence des quartiers, `V.histoire.choix` lu par `Histoire.a`) ; qui apparaît dans les scènes : `Cinema.vrai`.

## Comment c'est fait
- Scénario : `tools/art/scenes.py` → `godot/data/scenes.json` (`FILM` : la cassette du début ; `S` : scènes ; `M` : missions avec `acte`, `faut` (ce qu'il faut avoir avant, étapes de `conseils.gd`), `ouvre`).
- Une mission commence **en arrivant au rendez-vous** (`Aventure._rendezvous`). Entre deux missions, le panneau en haut à gauche montre ce qu'il manque, puis le rendez-vous (`Conseils.recit`) ; G y mène.
- Nouvelles étapes : `faire` (une étape du guide), `braquer` (un vrai casse depuis le QG), `donner`.
- Les anciens chapitres sont retirés. Les visites de `histoire.gd` (Fennec, Tarek, Lina, Vasseur, Keller) commencent après l'acte 1 ; avoir aidé Fennec change sa scène de l'acte 5.
- Une étape peut finir par le nom de la voiture suivie (`suivre`). Une filature se fait entre deux lieux proches (350 m à vol d'oiseau), sinon elle dure plus de deux minutes.
- Essais : `--essaiville=acte2` à `acte5` (première réponse), `acte2b` à `acte5b` (deuxième).
- **Voix** : `tools/art/voix_actes.py`. Chaque réplique a son indication de jeu (`j`). Répliques courtes, parlées, avec des hésitations. Jamais d'adjectif accordé au joueur (voix d'homme ou de femme).
