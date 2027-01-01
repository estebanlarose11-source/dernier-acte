# L'héritage : toute l'histoire

Choisie par le propriétaire le 1er janvier 2027 (il n'aimait pas l'ancienne, « qui m'a donné ? » ; elle est dans l'historique git, avant ce changement). À garder en tête : **une seule histoire, carrée, chaque personnage a son rôle et ouvre une partie du jeu**. Le business (QG, drogue, revente, quartiers, entreprises) reste libre entre les missions, et sert à se préparer. On peut avancer sans toucher à la drogue.

## Le départ
Aldo, dit « le Vieux », tenait Valmère depuis trente ans. Il est mort deux mois avant ta sortie (huit ans de prison) : les freins, dans les virages du col, la nuit. Le lendemain, quatre personnes se partageaient la ville. Il te laisse une Twingo, un studio payé jusqu'à Noël et des **cassettes**, une ou deux par acte.

## Qui est qui
| Personnage | Rôle dans l'histoire | Ce qu'il ouvre |
|---|---|---|
| Pixel | Ta guide, du début à la fin. N'a jamais menti à Aldo (ou une fois) | Revente, braquages, QG |
| Falco | Chauffeur d'Aldo pendant vingt ans. Malade le soir de l'accident, il s'en veut | Voitures, Mirko |
| Tarek | Vend au coin des Halles. Aldo payait ses cahiers | La vente |
| Le Borgne | Les quais. A perdu son œil pour Aldo en 1994, jamais remercié | Acte 2 : usine, livraisons, port |
| Sacha | Les cités | Acte 3 : quartiers, vendeurs, gros clients |
| Madame Sorel | Les nuits | Acte 4 : boîtes, casino, entreprises |
| Vasseur | Le commissaire, a fermé l'enquête en trois jours | Acte 5 : très gros coups, Banque Centrale |
| Keller, Lina, Fennec | Libres pour l'instant : l'enquêtrice honnête, la journaliste, l'ancien codétenu | à placer |

## Les actes
1. **Le retour (fait)** : a1 Le Café du Marché, a2 Le chauffeur, a3 Le coin des Halles, a4 Le rideau de fer, a5 La recette du Borgne. Fin : le Borgne vient en personne ; il dit qu'il n'a pas touché aux freins, et il ne ment pas.
2. **Les quais (à écrire)** : faire tomber le Borgne. Ton choix de la fin de l'acte 1 (le merci, ou l'ordre) change cette rencontre.
3. Les cités, 4. Les nuits, 5. La ville : à écrire. Le coffre de la Banque Centrale est celui d'Aldo ; dedans, son dernier message. Fin au choix : prendre sa place, ou tout arrêter.

Questions ouvertes, semées dans l'acte 1 : qui a touché aux freins ? Des freins neufs du matin, un bout de **cigare cher** par terre au garage, « pas le genre des Loups ».

## Comment c'est fait
- Scénario : `tools/art/scenes.py` → `godot/data/scenes.json` (`FILM` : la cassette du début ; `S` : scènes ; `M` : missions avec `acte`, `faut` (ce qu'il faut avoir avant, étapes de `conseils.gd`), `ouvre`).
- Une mission commence **en arrivant au rendez-vous** (`Aventure._rendezvous`). Entre deux missions, le panneau en haut à gauche montre ce qu'il manque, puis le rendez-vous (`Conseils.recit`) ; G y mène.
- Nouvelles étapes : `faire` (une étape du guide), `braquer` (un vrai casse depuis le QG), `donner`.
- Les chapitres et rendez-vous d'avant (`histoire.gd`) ne s'ouvrent qu'après l'acte 1 ; celui du Borgne attend l'acte 2.
- **Voix** : `tools/art/voix_actes.py`. Chaque réplique a son indication de jeu (`j`). Répliques courtes, parlées, avec des hésitations. Jamais d'adjectif accordé au joueur (voix d'homme ou de femme).
