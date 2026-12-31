# Les graphismes de Breakout : profils, audit, fichiers à ajouter

Tout est réglé dans **un seul script** : `godot/scripts/graphismes.gd`. `reglages.gd` ne fait que lui demander.
En jeu : **F3** montre ou cache l'affichage (images par seconde, profil, mémoire vidéo, effets allumés), **F4** passe au profil suivant tout de suite, **Maj + F4** au précédent.

## 1. Les quatre profils

| | Bas | Moyen | Élevé | Ultra |
|---|---|---|---|---|
| Carte visée | GTX 960, 1050 Ti | **GTX 1650 Super (4 Go)** | RTX 2060, 3060 | **RTX 3060 Ti (8 Go)** |
| Image calculée à (puis agrandie, FSR 2) | 77 % | 88 % | 100 % | 100 % |
| Ombres | 2048, 2 zones | 2048, 2 zones, portée 80 % | 4096, 4 zones | 4096, 4 zones, portée 125 %, plus douces |
| Ombres de contact (SSAO) | non | légères, demi-taille | moyennes | hautes, pleine taille |
| Lumière indirecte dans les braquages et au QG | calculée d'avance | calculée d'avance | calculée d'avance | calculée d'avance + SSIL |
| Lumière indirecte en ville | ciel | ciel | ciel | ciel + SSIL |
| Reflets à l'écran (SSR) | non | non | demi-taille | pleine taille |
| Brume en volume | non | intérieurs | intérieurs | intérieurs et ville |
| Anisotrope | 4x | 8x | 16x | 16x |
| Lissage des bords | temporel | temporel | temporel ou MSAA 4x | temporel ou MSAA 4x |
| Rendu des couleurs | AgX | AgX | AgX | **ACES** |

Le moteur est déjà en Forward+ pour les quatre. La « Fluidité automatique » reste : si une image dépasse 15 ms, elle coupe SSIL, puis SSR, puis la brume, puis les ombres de contact, puis baisse les ombres.

Choix faits, et pourquoi :
- **Pas de SDFGI dans les braquages ni au QG** : leur lumière est déjà calculée avec Blender (l'équivalent d'un LightmapGI, et gratuite à l'affichage). Les deux ensemble compteraient la lumière deux fois. **Pas de VoxelGI** : il faut le calculer d'avance pour chaque endroit, impossible pour une ville de cette taille fabriquée au lancement.
- **Temporel par défaut plutôt que MSAA 4x** : MSAA lisse les contours mais pas les feuilles ni les reflets, et coûte plus de mémoire. Les deux sont dans Réglages, Image.

### Ce qui n'a pas pu être vérifié ici
La machine de fabrication n'a **pas de carte graphique** : les images par seconde réelles sont à lire chez le propriétaire avec F3. **SDFGI est retiré** : chez le propriétaire, les façades à l'ombre devenaient toutes noires (même image ici en le forçant avec `--gi`). La ville est éclairée par le ciel, comme avant.

## 2. L'audit

**Bien** : lumière calculée avec sa direction dans les 27 décors de braquage et de QG ; une sonde de reflets par salle ; ce qui est derrière un mur n'est pas dessiné ; versions allégées automatiques (LOD) sur les 252 fichiers 3D ; relief de peau et d'habits sur 98 matières de personnages sur 101.

**Ce qui empêche l'hyper réalisme**, du plus au moins visible :
1. **Sols et façades de la ville sans image de rugosité** (0 sur 754) : tout brille pareil. Images en 512 (424) ou 1024 (216), floues de près.
2. **43 matières d’intérieur sur 63 sans rugosité**, et 26 sans relief ; beaucoup sont en 768.
3. **Une trentaine de matières sans aucune image**, une simple couleur : métal, zinc, or, chrome, acier, velours, carton, caoutchouc…
4. **Aucun ciel photo (HDRI)** : le ciel est dessiné par le jeu, les reflets sur les carrosseries et les vitres sont donc pauvres.
5. **Aucun décalque (Decal)** : pas de taches, de coulures, d'affiches abîmées posées sur les murs.
6. **Meubles** : 4 matières sur 82 ont un relief.
7. **Objets trop lourds : fait.** Douze modèles allégés avec `tools/art/alleger.mjs` (scooter, custom, naked, sport, Twingo, hélicoptère, six montres), les lettres « BANQUE » en relief retirées des immeubles (3 355 triangles chacun).
9. **Fait le 31 décembre, vraies photos (Poly Haven, CC0)** : ciels et nuages photographiés, falaises, sols en 2K avec leur brillance, parquets, briques, plâtre, plafonds, lambris des intérieurs. Les listes A, B et C plus bas ne sont donc plus à fournir (restent, si tu veux aller plus loin : velours, chrome usé, cuir usé, marbre).
8. **Fait le 31 décembre, dessiné ici** : tags, vieilles réclames, affiches déchirées, traces de pneus, coulures sous les fenêtres et les toits, pieds de murs sales, rues d'âges différents, cours en pavés moussus, reflets des réverbères sur la chaussée mouillée, chaussée éclairée la nuit.

## 3. Les fichiers à ajouter

Où les prendre, libres de droits (**CC0**) : **ambientcg.com** et **polyhaven.com**. Prendre la version **2K, JPG ou PNG**, relief au format **« GL » (OpenGL)**, pas « DX ». Garder le nom de la page de chaque fichier, pour les crédits.

### A. En priorité : la ville (6 matières, 3 images chacune)
À poser dans un dossier `a_ajouter/ville/`. Couleur, relief (`_n`), rugosité (`_r`), 2048 × 2048, qui se répètent sans raccord.

| Nom à donner | Ce qu'il faut chercher |
|---|---|
| `s_goudron` | asphalt, goudron usé, sans marquage |
| `s_dalles` | sidewalk, concrete pavement, dalles de trottoir |
| `s_paves` | cobblestone, pavés gris européens |
| `s_quai` | large stone slabs, pierre de quai |
| `s_herbe` | grass, herbe courte |
| `m_roche` | rock, cliff, roche grise |

### B. Les intérieurs (couleur, `_n`, `_r`, en 2K) : dossier `a_ajouter/interieurs/`
- **Il manque relief et rugosité, le mieux est de tout refaire** : `marbre_mur`, `marbre_noir`, `parquet_clair`, `bois_clair`, `lino`, `papier_peint`, `plafond`, `liege`.
- **Il manque le relief** : `marbre`, `granit`, `laiton`.
- **Il manque la rugosité** (fichier `_r` seul, pris avec sa couleur et son relief) : `beton`, `beton_sol`, `brique`, `brique_claire`, `carrelage`, `damier`, `metro`, `tomettes`, `parquet`, `lambris`, `moquette`, `tapis`, `platre`, `pierre`, `metal`, `blinde`, `rideau`, `rideau_fer`.
- **Matières qui n'existent pas encore** : `acier_brosse`, `chrome_use`, `or_brosse`, `zinc`, `velours`, `carton`, `cuir_use`, `plastique_mat`.

Une image `nom_n.webp` ou `nom_r.webp` posée dans `godot/assets/tex/` est prise toute seule dans les lieux de braquage et au QG (après `--import`).

### C. Les ciels (HDRI) : dossier `a_ajouter/ciels/`
Sur Poly Haven, fichiers `.hdr` **2K** (4K inutile : seuls les reflets s'en servent) : `jour_nuages` (partly cloudy), `couchant` (sunset), `couvert` (overcast), `nuit_ville` (urban night street), `parking` (parking garage), `hall` (hotel ou bank lobby).

### D. Les décalques : dossier `a_ajouter/decalques/`
PNG **transparents** 1024 × 1024, avec leur relief `_n` si possible : `tache_huile_1` à `3`, `flaque_1` à `3`, `fissure_1` à `4`, `coulure_1` à `4`, `rouille_1` à `3`, `salissure_bas_mur_1` à `3`, `traces_pneus_1` à `2`, `affiche_dechiree_1` à `4`, `tag_1` à `6`, `impact_beton`, `impact_verre`, `impact_metal`, `impact_bois`.

### E. Les objets 3D (LOD)
**Rien à fabriquer pour les LOD** : Godot les fait tout seul à l'import. Utile seulement si tu en trouves de plus beaux, en `.glb`, 5 000 à 30 000 triangles, images 2K : mobilier de bureau, canapé, lit, cuisine (le point faible n° 6), arbres de rue avec tronc et feuilles séparés.

### Ce que ça pèse
Une matière complète en 2K compressée : environ 11 Mo de mémoire vidéo. Liste A : 65 Mo ; liste B : environ 400 Mo si tout est chargé (jamais le cas : un lieu n'en prend que dix à vingt). Le profil Moyen devra charger la moitié de la taille pour tenir dans 4 Go : à faire quand les fichiers arrivent.

**Étape suivante, une fois les fichiers reçus** : brancher la rugosité dans les dessins du sol et des façades de la ville, les ciels et les décalques. Ce n'est **pas** fait : brancher des choses vides ne servirait à rien.
