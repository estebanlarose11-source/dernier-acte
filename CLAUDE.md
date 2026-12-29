# Breakout, Grand Banditisme (anciennement Dernier Acte) : consignes du projet

Jeu de braquage en 3D (Godot 4.8, GDScript), **sans rapport avec le casino SpinBet** : ne jamais mélanger les deux projets. Seule exception, demandée par le propriétaire : les images et les règles des machines à sous de SpinBet servent au casino de la ville (dépôt lu, jamais modifié).
Répondre au propriétaire en français simple et court, tutoiement, sans mots techniques, avec des **captures du jeu**.

## Ce que le propriétaire veut (sa direction, à garder en tête)

- **La boucle** : voler → stocker → revendre → améliorer la planque → braquer plus gros. « Un peu comme un clicker, mais en allant
  braquer en FPS ou à la troisième personne » : la *progression* d'un clicker, jamais de clics répétés.
- **La planque** : une pièce où l'on marche avant chaque braquage. Tableau du plan (3 décisions × 3 choix : comment on arrive, comment on
  procède, comment on repart), tableau de l'équipe (perceurs, conducteurs, tireurs : plus chers = meilleurs, ils prennent une part du butin),
  l'informaticienne **Pixel qui pirate tout à distance depuis la planque**, améliorable.
- **On peut voler de tout, et tout se revend** : coffre-fort à argent (capacité à agrandir), coffre à bijoux à part (lingots, montres, diamants),
  téléphone « appeler le bijoutier ». L'argent sert à **tout améliorer dans la planque**.
- **Un lieu déjà braqué se refait plus tard** en prenant les coffres annexes que seul un meilleur décodeur ouvre.
- **À long terme** : une grande carte où *tout* se braque, du plus simple (petits commerces, seul : la caisse, le coffre derrière, on file)
  au plus dur (bijouteries, banques, avec une vraie équipe). Les lieux « Bientôt » de `Campagne.LIEUX` sont les prochains.
- Armes réelles seulement. Vraie qualité visuelle. Configuration minimum GTX 960 / 1050 Ti, 8 Go, disque dur ; maximum RTX 3060.

### Nouvelle direction (décembre 2026) : un jeu « vraiment très évolutif »

- **Au moins une bonne dizaine de petits commerces** à braquer au début (tabac, épicerie, station-service…), chacun avec son décor, son butin.
- **Les tenues et les masques changent à chaque braquage** : combinaisons, costume-cravate, survêtement, ouvriers… masques drôles (animaux,
  clowns) ou sérieux (cagoule, porcelaine). « Plein de styles différents ». On en achète d'autres dans la planque.
- **Les armes s'achètent** : on commence avec une arme médiocre, les bonnes coûtent cher et s'améliorent.
- **Le début (nouvelle demande, remplace l'ancien braquage guidé, supprimé)** : une cinématique sans paroles, en musique, où l'on sort de prison et où l'on rentre au
  **studio** (`sortie_prison.gd`, 8 plans, Espace la passe). On a 300 €, la Twingo et un lit : on vole, on revend au téléphone, et on **achète la planque** (9 000 €,
  `Empire.PLANQUE`, `Empire.abri()`) pour avoir la place, l'équipe et l'établi. Au studio : 10 000 €, 30 kg de butin, 150 doses. Dans la campagne du gang, la planque est
  déjà là : elle sert de salon. La grande banque reste le grand but.
- **Tout s'améliore, à fond** : équipes plus fortes, perceuses plus rapides, coffres, sacs, voiture, planque, le joueur lui-même.

### Progression, ville et drogue (décembre 2026)

- **Deux niveaux** (`scripts/progression.gd`, autoload `Progression`, tous les nombres en tête) : le **gang** (5 paliers, 0 / 500 / 1 500 / 3 500 / 7 000 XP, `Campagne.C.xp`)
  ouvre des accès (`ACCES`) ; les **spécialités** (3 branches × 5 niveaux, par pseudo, `Campagne.C.perso`) donnent des bonus. **L'argent seul décide des voitures,
  tenues et armes : jamais de niveau dessus.** Tout gain passe par `Progression.gain("source", joueur, qualité)`, tout bonus par une fonction de ce fichier.
  À plusieurs, c'est la sauvegarde de l'hôte qui compte ; l'invité lit `Progression.recu`.
- Branche « Conduite et fuite » et niveau 5 des braquages : **proposés par Claude** (le message du propriétaire était coupé), à changer s'il le demande.
- `scripts/empire.gd` (autoload `Empire`) : drogue, points de deal, clubs, techno, commerces, fisc, racket, cartel, justice, contrats VIP, briefing, débrief, sommeil.
  Que des règles, état dans `Campagne.C.ville`. `taule.gd` : règles de la prison ; `prison.gd`, `club.gd`, `maison.gd` (base `piece.gd`) : intérieurs fabriqués par le jeu.
- `ville.gd`, `dehors.gd`, `auto.gd` : la grande ville, la campagne, les voitures. **Demande du propriétaire : d'abord un quartier test complet, ensuite seulement étendre.**
- Rejoindre une partie : un **code** de 8 lettres par Internet, de 4 lettres sur la même box (`Reseau.coder` / `decoder`). Soirée : briefing à l'arrivée des amis, canapé (tout le monde
  doit s'allonger), « Finir la soirée » dans le menu Échap.
- Essais : `--progression`, `--empire`, `--coop=hote|invite --cas=soiree` ; images : `--vueville=…`, `--vueint=cellule,nef,cour,club_neon,techno,villa`.

- **Référence complète** : `docs/CAHIER_DES_CHARGES.md` (état de chaque point, à tenir à jour) et `docs/ARCHITECTURE_VILLE.md`.
- `scripts/sauvegarde.gd` (autoload `Sauvegarde`) : carrière solo et campagne du gang **séparées**. Ne jamais écrire un fichier de partie ailleurs. Essai : `--sauvegarde`.
- F10 : **mode menu** demandé par le propriétaire (« pour tricher ») : `triche.gd` (ce que fait chaque bouton, pouvoirs, téléportation), `panneau_hote.gd` (l’écran), aussi dans le menu Échap. Nouveau bien ou nouveau lieu : l’y ajouter. Essai : `--essaiville=triche`. `flou.gd` : flou de mouvement, posé par `Reglages.flouter`, **éteint par défaut : le propriétaire n’en veut pas, l’image doit rester nette**. L'arme est portée par des ressorts (`joueur.gd` `_ressorts`) : après un changement, `--mires`.
- **Première voiture : la Renault Twingo 2** (demande du propriétaire), offerte et garée devant la planque (`jeu_ville.gd` `_ma_voiture`, `V.premiere`). Modèle fait maison : `python3 -W ignore tools/art/twingo2.py`.
- `salle.gd` (restos, café, barbier, sport ; `ADRESSES` : les 88 autres, posées par `ville.gd` `_nommer`, images `--vueint=a_resto-1`), `places.gd` (port, fourrière, basket, skatepark), `sorties.gd` (leurs règles). Images : `--vueint=kebab,burger,cafe,c_resto,c_salon,sport`.
- `immo.gd` (règles), `logis.gd` (décor), `foyer.gd` (gestes) : les six logements à acheter, commun au gang dans `Campagne.C.ville.biens`. Images : `--vueint=b_loft-2,b_pent-1-s,b_deux-1-cache-c` (logement, travaux 0 à 2, rôle ou `visite`, `-s` vers la porte, `-c` vers la cuisine). Nouveau logement : `Immo.BIENS`, `Logis.PLANS` et `CarteVille.ICONES`.
- **Combats** : `coups.gd` (toutes les règles : cinq coups, garde, contre, esquive, équilibre, sonné, à terre), montré par `perso.gd` `_boxer`, appelé par `bagarre.gd` (rue), `rixe.gd` (prison)
  et `vie.gd` `_corps_a_corps` (policiers à la matraque). Clic : enchaîner ; Maj + clic : pied ; clic droit : garde ; Espace : esquive. Essai : `--essaiville=combat,taule` ; images : `--jeuville=gestes` ou `gestes2,bagarre,rixe`.
- **Téléphone** : `mobile.gd` (une application = une entrée de `APPS` et une fonction `_nom`), ouvert par `ouvrir("telephone", "butin")`. **Parler à quelqu'un** : `menu_ville.gd` `_face` (réponses numérotées, touches 1 à 6).
  Cadres et boutons de tous les menus : `Menus.carte` et `Menus.styles`. Images : `--jeuville=telephone,tel_butin,tel_gang,parler,planquev` ; film du début : `film0` à `film7`.
- `prison.gd` (84 cellules, réfectoire, cour, cachot), `rixe.gd` : essais `--essaiville=taule,vols,debut` ; images `rixe,courmuscu,table,couloir`.
- `bagarre.gd` : les passants (parler, embrouiller, faire les poches, frapper au clic ou X, ils rendent les coups ou appellent la police). Le caractère d’un passant : `Bagarre.courage`. Voler une voiture doit rester **rapide** (demande du propriétaire : `duree_serrure`).
- `acces.gd` (règles des accès volés et du chantage), `locaux.gd` (l’étage d’une société, une `Maison` : toujours passer par `Locaux.creer`), `bureaux.gd` (gardien, employés, méfiance, badges). Écrans : `tools/art/textures_bureaux.py`. Images : `--vueint=vigie_0,lormeau_1,credit_3 [--jour]`, `--jeuville=bureau,bureaujour,plateau,relais,acces` ; essais : `--essaiville=bureaux`, à plusieurs `--cas=ville --suite=4`.
- **Voitures et motos** : `auto.gd` (conduite ; `CAT` : la liste, `POSTE` : les motos), `tuning.gd` (toutes les pièces, les prix, six réalisations toutes faites ; les choix sont dans `V.garage[i].tun`), `garages.gd` (règles), `parking.gd` (décor du garage, pont à ciseaux),
  `domaine.gd` (règles des dessous de la planque), `dessous.gd` (décor), `antre.gd` (gestes), `pages_garage.gd` (menus). Maj au volant : nitro. À plusieurs, le tuning d’un ami arrive par `parc` (`ville_reseau.gd`). Nouvelle moto : `tools/art/motos.py` puis `profils.py` ; couleur d’origine mal reconnue : `repeint.py` ; auteurs dans `assets/ville/credits_*.json` puis `tools/credits.py`.
  Essais : `--essaiville=motos,garages,dessous` (un à la fois), `--cas=ville --suite=6` ; images : `--jeuville=tun_tout,tun_peint,tun_pieces,tun_mec,tun_moto,garage_in,garage_bk,voiture_m,registre_m,motoroule,motodeux,nitro,dessous_in,patron_m,domaine_m`, `--vueint=expo_moto,expo_tun,expo_bleu,park2,dess_h`.
- `magasin.gd` (bars, pharmacies, supérettes), `hangar.gd` (intérieur des hangars), `geole.gd` (la prison vue de dehors), `signaux.gd` (fumée et police visibles de loin), `avance.gd` (chargement en avance), `cadre.gd` (cadres des écrans). Images : `--jeuville=zinc,billard,flech,vol,soin,chemist,geole,geolenuit,geolemur,geolehaut,fumee,gyros` (une vue par lancement), `--vueint=entrepot-atelier`, `--scenes=reserve` ; essais : `--essaiville=magasins,hangars,plans`. Sols des lieux de campagne : `Dehors.COURS` (12 au plus).
- `portiere.gd` : tirer depuis une voiture (touche 1 au volant ou en passager), tireurs d’en face, fumée. Ce qu’une balle fait à une voiture : `Vie.percer` (pneus, vitres, moteur) ; pneus dans `Auto` (`crever`, `reparer`). Images : `--jeuville=drive,drivevise,riposte,crevee` ; essais : `--essaiville=portiere`, à plusieurs `--cas=ville --suite=3`.
- `club.gd` (décor et gens), `danse.gd` (danses fabriquées, `nuit_…`), `nuit.gd` (règles) : boîtes et fêtes. Un client intéressé porte un losange (`veut`) ; vendre sous les yeux d’un videur fait monter `mefiance`. Images : `--jeuville=club,velvet,techno,docks,epaves,vip,descente,danser,bar` ; essai : `--essaiville=nuit`.
- `bandes.gd` (règles) et `gangs.gd` (la rue) : trois bandes rivales et le convoi du cartel. Un homme d’une bande = passant avec `clan`. Images : `--jeuville=coin_bande,clan,coin_feu,attaque,protege,suivi,rdv,cartel` ; à plusieurs : `--cas=ville --suite=2`.
- **Intérieurs des logements** (« qu’on mette pas 6 ans à modifier notre appart ») : `styles.gd` (règles : 14 intérieurs, `CHOIX` six par logement, `MIL` pièce maîtresse, `RET` retouches, vote de l’équipe), `ecrin.gd` (décor : aquarium, jacuzzi, piste, casino, voiture exposée, plantes…), page `_interieur` de `menu_ville.gd`, vote affiché par `foyer.gd` (F1 oui, F2 non). Un intérieur ajouté : refaire sa photo dans `assets/ui/int/` (`--vueint=b_loft-cosy --vignettes`, réduite à 480×270). Images : `--vueint=b_pent-aqua`, `--jeuville=int_tout` ; essais : `--essaiville=interieurs`, à plusieurs `--cas=ville --suite=7`.
- **Casino** : `casino.gd` (décor), `jetons.gd` (gestes, tables), `machines.gd` (règles des machines), `bandit.gd`, `tapis.gd`, `cartes.gd`, `pages_casino.gd` ; `tools/art/casino.py`. Les machines du salon d’un logement passent par le même code (`Jetons.K`). Essai : `--essaiville=casino` ; images : `--jeuville=cas_tout,cas_tout2,cas_neuf`. Style **moderne** voulu par le propriétaire (noir, noyer, lumière ; pas de rouge et or). Tapis seuls : `python3 tools/art/casino.py tables` ; celui de la roulette couvre TOUTE la table, ses cases sont lues par `Jetons._survol`.
- **Affaires de nuit** : `nuits.gd` (règles de l'étage du casino et du Rubis : équipe, part, descente, `AMEN` aménagement du club, Nadia au téléphone), `nocturne.gd` (décor), `soir.gd` (gestes), `pages_nuits.gd` (menus). De la **gestion seulement** : tout le monde est majeur, vient par choix et peut refuser ou partir ; rien de sexuel n'est montré (portes fermées, tenues de scène à paillettes). Essai : `--essaiville=nuits`, à plusieurs `--cas=ville --suite=8` ; images : `--jeuville=nu_tout`.
- **La Fosse** (sous le casino, 22 h à 4 h) : `fosse.gd` (règles : combattants, cotes, déroulé coup par coup, paris ; tout se calcule d'après l'heure et le numéro du combat, donc rien à envoyer à plusieurs), `cage.gd` (décor, sang), `arene.gd` (gestes, caméra au grillage, descente), `pages_fosse.gd`. Essai : `--essaiville=fosse`, à plusieurs `--cas=ville --suite=9` ; images : `--jeuville=fo_tout`.
- **Commissariat, hôpital, caserne** : `services.gd` (les trois îlots vus de la rue, leurs véhicules garés), `accueil.gd` (intérieurs, zones réservées), `secours.gd` (gestes, se faire voir, scellés, gardes d'ambulancier et de pompier, ambulance qui ramasse un blessé, réveil à l'hôpital), `pages_secours.gd`. Ambulances et camions dans la circulation : `vie.gd` `_naitre`. Touche K au volant : sirène. Essai : `--essaiville=secours` ; images : `--jeuville=se_tout,se_tout2` (un à la fois).
- **Aéroport** (demande du propriétaire : celui de Zombieland, chapitre 2, copié **sans toucher au jeu de zombies**) : `aeroport.gd` (place, étages, murs, chargement par morceaux), `aerogare.gd` (voyageurs, avion qui se pose et redécolle, artistes à aller chercher), `vols.gd` (règles : vols, tête d'affiche, qualité du trajet). Fabriqué par `tools/art/aeroport/` : `nettoyer.py` (sur une copie), `sortir.gd`, `ranger.py`, `plan.gd`. Les personnes qu'on va chercher sont des **artistes majeurs sous contrat** (papiers et billet de retour à eux, libres de refuser) : jamais de trafic ni de prostitution venue de l'étranger. Essai : `--essaiville=aeroport`, à plusieurs `--cas=ville --suite=10` ; images : `--jeuville=ae_tout,ae_tout2,ae_tout3` (une à la fois, 11 Go).
- **Montagne** : `montagne.gd` (relief, routes, refuge, sommet), `montee.gd` (montées chronométrées), `tools/art/montagne.py`, `sapin.py`. Essais : `--essaiville=montagne,montees` ; images : `--jeuville=mont_tout,mont_tout2`, caméra libre `--vueville=x/y/z/lacet/pitch --heure=11`.
- **Carte et GPS** : `plan_rues.gd` (dessin) (le porter par un `Node2D`, jamais un `Control` : Godot 4.8 cache un `Control` dont le cadre sort de l’écran), `guide.gd` (itinéraire), `grande_carte.gd`. **Personnage** : `allure.gd`, `createur.gd`, `conso.gd`. **Usine** : `usine.gd` (règles), `fabrique.gd`, `ouvrage.gd`. **Gang** : `territoire.gd`, `roles.gd`, `blason.gd`, `complice.gd`, `voix.gd` (touches J, B, N). **Histoire** : `histoire.gd` (règles), `recit.gd`.
- **Nom et logo** (demande du propriétaire) : le jeu s'appelle **Breakout** (« Grand Banditisme »). Logo : `tools/art/logo/breakout.jpg` → `python3 tools/art/logo/logo.py` (menus, icône, installateur). Le dossier des sauvegardes garde l'ancien nom (`custom_user_dir_name`) : ne pas y toucher. Installateur Windows : `sh tools/installateur/fabriquer.sh`.
- **Golf** : `golf.gd` (terrain), `parcours.gd` (jouer), `clubhouse.gd` (décor), `membres.gd` (gestes, dormeurs), `pages_golf.gd` ; `tools/art/golf.py`. Essai : `--essaiville=golf` ; images : `--jeuville=go_tout,go_tout2` (une à la fois).
- **Tôle froissée** : `tole.gd` (creux, vitres, feux, pare-chocs, `montrer`), `shaders/auto.gdshader` ; un mur n'enlève presque rien avant les gros chocs, la fumée seulement à la fin. Essai : `--essaiville=casse` ; images : `--vueint=expo_ca,expo_cb,expo_cc,expo_cd`.
- **Montres de luxe** : `montres.gd` (liste `M`, collection dans `ville.montres`, montre au poignet), `horlogerie.gd` (boutique, vitrines à casser), `pages_montres.gd` ; vitrine chez soi : `logis.gd` `exposer`. Nouvelle montre : `tools/art/montres.py`, `montres_images.py`, `montres_photos.py`, puis `Montres.M` et `Campagne.OBJ` (même clé `w_…`). Essai : `--essaiville=montres` ; images : `--vueint=s_montre,s_montre_v,b_studio-1-m`, `--jeuville=mo_tout`.
- **Armureries** : `armurerie.gd` (décor, `NOMS`, `QUI`), `pages_armes.gd` (parler, choisir, accessoires, balles, gilet) ; gestes dans `sorties.gd` `_armurier`. Essai : `--essaiville=armurerie` ; images : `--vueint=s_arme,s_arme_c,s_arme_d,s_arme_g`, `--jeuville=ar_tout`.
- **Ajouts du propriétaire faits avec ChatGPT** (28 décembre) : `RUBIS.md`, `distribution_nuit.gd`, `invitee_meshy.gd`, salons privés de `nocturne.gd`. Les modèles `RubisMeshy…` cités ne sont pas dans le dépôt : sans eux, les figurants habituels prennent leur place.
- **Vêtements pièce par pièce** : `habits.gd` (catalogue `H`, `B`, `C`, `T`, `L`, découpe des personnages, suite `~haut.couleur.motif~bas~pieds~chapeau~lunettes~cravate` du code de tenue), `assets/habit.gdshader`, `cabine.gd` (essayage, garde-robe), `boutique.gd` (magasin où l'on entre). Limites des pièces : `git checkout godot/assets/persos/zones` puis `python3 tools/art/zones_fines.py` ; chapeaux : `tools/art/chapeaux.py`. Essai : `--essaiville=habits` ; images : `--vueint=expo_va` à `expo_vf` (toutes les pièces portées), `expo_poignet`, `s_mode,s_mode2`, `--jeuville=ha_tout`.
- **Rencontres de la nuit** : `trottoir.gd` (règles : `GENS` tous majeurs, prix, refus, tuyaux, réputation dans `V.trottoir`), page `_trottoir` de `menu_ville.gd`, de 21 h à 5 h. La suite n'est **jamais montrée** : fondu au noir, aucun geste ni mime. Essai : `--essaiville=rencontres` ; images : `--jeuville=re_tout`.
- **Hélicoptère et évasion** : `heli.gd` (modèle), `ciel.gd` (où le trouver, voler, police, se poser dans la cour de la prison). Essai : `--essaiville=ciel`, à plusieurs `--cas=ville --suite=11` ; images : `--jeuville=he_tout,he_tout2`. **Roue d'actions** (touche B) : `roue.gd` (les pages `P`), `mimes.gd` (gestes et danses) ; aucun geste sexuel. Essai : `--essaiville=roue`.
- **Personnages principaux (Meshy)** (demande du propriétaire : « essentiellement les personnes principales ») : `Meshy_Male_…` et `Meshy_Female_…` dans `assets/persos/` (le mot Female compte : zones, tenues). Chaîne : créer sur Meshy (aperçu 20 + couleurs 10 crédits, pose en A), `tools/art/meshy_alleger.py` (15 000 triangles, couleurs recuites), `tools/art/meshy_perso.py` (posé sur le squelette commun : toutes nos animations marchent), `--import`, `python3 tools/imports.py`, `--import`. Qui est qui : `histoire.gd` `GENS`, `bandes.gd` `mods[0]` (le chef), `nuits.gd` `gmod`, `repaire.gd`, `ciel.gd`. Images : `--vueint=expo_heros,expo_tetes --qui=Meshy_Male_Falco,…`.
- **Physique (moteur Jolt)** : `corps.gd` (un corps qui tombe, articulé, 6 à la fois ; `Perso.tomber`, `relever`), `bouscule.gd` (poubelles, bancs, bidons, bornes qui volent ; remis en place quand on est loin), `tole.gd` (pare-chocs tombés). Que pour l’œil : rien ne part sur le réseau. Essai : `--essaiville=chocs` ; images : `--vueint=expo_corps`.
- **Effets (Effekseer)** : `effets.gd` (`jouer`, `boucle`, `finir`, `preparer` : tous chargés au lancement), fichiers fabriqués par `python3 tools/art/effets.py <dossier>` (exporteur `tools/effets/Prog.cs`) puis `--import`. L'installateur emporte `libeffekseer…dll`. Images : `--vueint=expo_fx,expo_fxl`, `--jeuville=fx_rue,fx_boum`.
- **Meubles mous et façades** : `Piece.mou(…)` (coussin, matelas), `Piece.plafonnier` ; `piece()` dans `shaders/ville.gdshaderinc` dessine les pièces derrière les vitres des immeubles. Intérieurs des services : `--vueint=ac_police,ac_hopital,ac_caserne`, clubs `club_bar,club_vip`. Menu pause en plein casse : `--scenes=tabac_pause`.
- **Voitures réparées à la main** (à relancer si `ville_autos.py` les refait) : `mustang.py [mustang|model3]`, `vitres_autos.py` (205, 206), `lisser_205.py` ; jantes prises ailleurs : `jantes` dans `ville_autos.json`. Pompiers français : `pompiers_fr.py` (une fois, sur les images d'origine). Meshy, gros cheveux : `meshy_perso.py … droit`.
- **Portes** : `porte.gd` ; dans un intérieur, `Piece.huis(…)` met cadre et battant (deux au-delà de 1,3 m) dans l’ouverture d’une `cloison`.
- **Tous les véhicules se conduisent** : `engins.gd` (bus, tracteurs, chariots…), `avion.gd`, sièges à l’air libre dans `Auto.SIEGES`. Images : `--vueint=expo_sieges,expo_engins,expo_avions` ; essai : `--essaiville=engins`.
- **Gens de la rue** : `mines.gd` (un numéro = une personne : modèle, peau, cheveux, habits, taille ; seul ce numéro part sur le réseau), `causeur.gd` et `paroles.gd` (ce qu'ils disent ; voix : `tools/art/voix.py` et `tools/art/paroles.py`). Images : `--vueint=expo_foule,expo_agents` ; essai : `--essaiville=voix`, à plusieurs `--cas=ville --suite=12`.
- **Musée, yacht, train** : `lieu_galerie.py`, `lieu_yacht.py`, `lieu_train.py` (étagères et meubles creux par `creux`, sinon l'ombre les noircit ; passages d'au moins 1,2 m, sol à y = 0 pour marcher) ; objets d'art : lot `musee` de `ville_modeles.json`, `ART` dans `monde_lieu.gd` ; en ville : `ville.gd` lettres M et G, `places.gd` `_yacht`, `voie`, `pancarte`. Coffres en plus à plusieurs : `python3 tools/art/coffres_coop.py <lieu>`. Caméra libre dans un casse : `--scenes=galerie_libre0,galerie_libre1 --vu=x/z/lacet/pitch,…`.
- **Équilibre de l'argent** : `--balance` (ce que rapporte chaque affaire par jour, `outils/balance.gd`) et `--braqueur=carriere` (une partie entière au braquage). Viser un remboursement en 7 à 20 jours du jeu.
- **QG** : `qg.gd` (décor), `affaires.gd` (tableau des business) ; images `--scenes=pl_…`. Guide du jeu : `conseils.gd` ; touches : `touches.gd` ; pause et réglages : `ecran_pause.gd`, `ecran_reglages.gd`. Photos des menus : `outils/photos.gd`, `tools/art/photos.py`. Essais : `--essaiville=guide,plateaux`.
- Images : toujours par `outils/godot.sh` (Vulkan). Sans lui, Godot passe en OpenGL et les couleurs sont fausses.
- Jouer en ville : `--essaiville[=rue,police,prison,maison,affaires,pages,armes,fourgon,chaleur,reperage,mecano,passants,sorties,port,immo,bandes,cartel]` ; images : `--jeuville=police,poursuite,viser,fusillade,vitesse,club,cellule,blinde,blindear,blindepris,ronde,cartechaude,observer,atelier,twingo,foule,bagarre,poings,skate,tir,port,garde,cargo,repas,coupe,banc,sac,vente,chezmoi,stock,agence,pancarte --sortie=/tmp/cap`.

**Fait** : douze petits lieux + quatre petites banques (`agence`, `faubourg`, `boreale`, `delorme`) + bijouterie, `tenues.gd` (14 tenues, 9 familles de masques), dix armes, talents, conseils de la
première banque (`jeu.gd` : `GUIDE`), penderie et page Réputation dans la planque.

### Jouer à 2 ou 3 (décembre 2026)

- Demande du propriétaire : « jouer à 3… je ramène 2 joueurs sur une session locale, et il y a beaucoup plus de choses à braquer ». Chacun sur son
  PC, même box ou même Wi-Fi. `scripts/reseau.gd` (autoload `Reseau`, ports 47664 et 47665) : **l'hôte calcule toute la partie**, les invités ont un miroir
  (`Casse/Braquage.new(opt, espace, etat, true)`, `s.miroir`), envoient leur position, leurs tirs et leurs gestes, et recopient l'état.
- **La planque sert de salon** : l'hôte ouvre sa partie, les amis arrivent, l'hôte choisit le coup et donne le départ. On peut rejoindre en plein casse.
- **Tout geste du joueur passe par `Reseau.agir(s, "nom", [arguments])`** (liste `GESTES`), jamais `s.nom()` depuis `jeu.gd` / `menus.gd` : sinon il ne marche
  pas chez les invités. Dans les règles : `pl` = celui qui agit, `S.pls` = tous, `avec(p, …)`, `joueurs()`, `est_joueur(t)`. Ce qui est propre à un joueur va dans `pl`.
- Une clé de `S` qui change à chaque image et ne sert qu'aux règles va dans `Reseau.TUS` ou `MUETS`, sinon elle part sur le réseau pour rien.
- À plusieurs : ni pause ni ralenti ; coffres en plus (`data/coop.json`, `tools/art/coffres_coop.py` : à 2 le **coffre à deux clés** `jumele`, à 3 un coffre de plus
  à percer), plus d'argent, de clients et de police ; butin en parts égales (`Reseau.partager`), chacun garde sa carrière. Arrêté = pas de part.
- **Changer `Reseau.VERSION`** quand les règles ou les lieux changent : deux versions différentes ne peuvent pas jouer ensemble.
- **La ville à plusieurs** (demande du propriétaire) : `ville_reseau.gd` (la rue partagée) et `gang_reseau.gd` (comptes du gang), expliqués dans `docs/ARCHITECTURE_VILLE.md`.
  Un geste nouveau en ville qui touche un passant, une voiture ou le fourgon doit marcher sur ceux d'un ami (`vie.fant`, `fourgon._ailleurs`). Essai : `--cas=ville`, puis `--cas=ville --suite=1`.
- **Chacun chez soi** (demande du propriétaire) : `passage.gd`, un code de 8 lettres qui marche partout ; la même box garde le code de 4 lettres sans Internet (`Reglages.v.internet`). L'hôte garde la campagne : `Reseau.sauver`. Essai avec de faux serveurs : `--cas=loin --stun=… --boites=…`.
- Essais : `--coop=hote --nb=3 --lieu=bijouterie` et `--coop=invite` (plusieurs copies sur le même PC ; `--lieu=banque`, `--cas=ami`, `--cas=hote`) ;
  `--valeurs` : ce qu'il y a à voler à 1, 2 et 3 ; `--scenes=tabac_cooptrio,tabac_coopcle,tabac_coopclef,tabac_cooppercer` : captures.

## Où est quoi (`godot/`)

- `scripts/tenues.gd` : tenues et masques. Nouveau masque : `tools/art/masques.py` ; nouveau personnage : `tools/art/persos.py` ; combinaison
  repeinte : `tools/art/variantes.py`. Une arme venue du jeu de zombies passe d'abord par `KHR_mesh_quantization` → nombres normaux
  (`tools/dequantifier.mjs`), sinon Godot la refuse. Après un `--import`, `python3 tools/imports.py` puis `--import` (textures compressées).
- Petits commerces : `tools/art/lieu_commerce.py` (une fonction par lieu, `REG` des dimensions en tête).

- `scripts/campagne.gd` (autoload `Campagne`) : argent, stock, améliorations (`AM`), équipe (`GENS`), lieux (`LIEUX`), plan (`PLAN`), sauvegarde.
- `scripts/braquage.gd` : la banque en cinq actes ; `casse.gd` : règles des petits lieux ; `pourparlers.gd` : otages et négociation des petits lieux (capitaine Morel, touche T ; nombres en tête ; essai `--otages`, à plusieurs `--lieu=faubourg --cas=otages`, images `--scenes=faubourg_mots,faubourg_otage,boreale_dehors`) ; `repaire.gd` : la planque. Aucun affichage dedans.
- `scripts/monde.gd` / `monde_lieu.gd` : ce qui se voit ; `decor.gd`, `carte.gd` : décor, lumières, murs, chemins ; `bureau.gd` : menus de la planque.
- Un lieu = `data/<lieu>.json` + `assets/decor/<lieu>*`, fabriqués par `tools/art/lieu_<lieu>.py`.
  Refaire : `python3 -W ignore tools/art/lieux.py <lieu> 2048 32`, `sh tools/lieu.sh <lieu>`, puis `godot --headless --path godot --import`.
- **Nouveau lieu** : son `lieu_<nom>.py`, une entrée dans `Campagne.LIEUX` (sans `bientot`) et dans `Casse.REG`.

## Vérifier (après toute modification)

- `sh godot/outils/verif.sh` : syntaxe ; `python3 tools/sinon.py` : `else` mal rattachés.
- `godot --headless --path godot -- --braqueur=epicerie --n=9` (tous les lieux ; `--niv=1 --equipe=1` ; `carriere --graine=0`) : un robot joue les casses.
- `godot --headless --path godot -- --robot=bon --n=2 [--camp=quai,force,fourgons,4,2]` : la banque ; `--parcours` : toute la boucle au clavier ; `--essai` : menus ; `--chemins` : déplacements.
- `sh godot/outils/godot.sh 960x540 -- --scenes=planque,plan,tabac_rue,laverie_equipe --sortie=/tmp/cap` : captures (2 à la fois au plus, 4 Go chacune).
- Autres contrôles sans image : `--siege` (policiers dehors, 12 points), `--murs=banque` ou `--murs=tabac,bar…` (objets et murs qu'on traverse), `--mires` (viseur de chaque arme à l'arrêt, en marchant, en tirant), `--mesure` (temps de calcul). Avec image : `--poids` (ce qui pèse dans l'image), `--ouverture=2,7,12 --sortie=/tmp/film`.
- **Décor de la banque**, dans l'ordre : `tools/art/decor.py` (Blender), `sans_immeubles.py`, `decoupe.py` (morceaux + maquette des ombres `ombres`). **Rues** : `rue.py` → `assets/decor/rue.glb`, posées par `scripts/rue.gd`. `police_fr.py` : voiture de police française. `secours.py` : textes français des uniformes (une seule fois, sur les images d'origine).
- **Fluidité** : `reglages.gd` coupe tout seul les effets puis baisse la résolution interne (jamais sous 67 %, sinon l’image est floue) quand une image dépasse 15 ms (réglage « Fluidité automatique ») ; `decor.gd` `_caches()` : ce qui est derrière un mur n'est pas dessiné ; seuls les personnages au soleil ont une ombre portée. Ne pas multiplier les morceaux du décor : chaque morceau coûte un dessin par matière.
- **Meubles et colonnes solides** : `SOLIDES` / `CHAISES` dans `carte.gd`. Nouvel objet au sol : l'y ajouter, puis `--murs`.
- **Ouverture de la banque** : `scripts/ouverture.gd` (3 plans, une touche la passe ; pas en coop ni dans les essais).
- Nouvelles répliques : `python3 tools/art/voix.py` puis `--import`. Voix : Supertonic 3 (modèles dans `tools/voix/modeles/`, hors du dépôt), chaque phrase est réécoutée par Parakeet et refaite si elle est mal dite (`--controle`).
- Nouvel objet 3D : licence vérifiée, puis `python3 tools/credits.py`.
- **Mettre le jeu en ligne** (demande du propriétaire : « un dossier téléchargement avec le .exe directement », comme ZMBDLND) : `sh tools/installateur/fabriquer.sh` (25 min de compression),
  `cp dist/Breakout-Installation.exe telechargement/`, commit, push. Le fichier passe par **Git LFS** (`.gitattributes`). Lien direct :
  https://github.com/estebanlarose11-source/dernier-acte/raw/claude/affectionate-ritchie-6bog1o/telechargement/Breakout-Installation.exe . Ne pas le refaire à chaque petite modification :
  chaque version compte dans la place et le trafic gratuits de GitHub.
