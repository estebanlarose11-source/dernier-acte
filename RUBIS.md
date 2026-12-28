# Le Rubis

Les artistes recrutées apparaissent sur la scène pendant les heures d’ouverture. La distribution suit le planning de l’établissement. Les couleurs changent selon la place de chaque artiste sur scène. Le recrutement et les sauvegardes restent inchangés.

Depuis l’entrée, longer le mur de gauche pour rejoindre Grenat (250 €) ou Saphir (400 €). Une danseuse disponible quitte la scène pour un spectacle privé et y revient à la sortie. Chaque réservation est débitée une fois. Le tarif est défini dans `Nocturne.TARIFS`.

## Modèles et crédits

- [Beach Girl Bikni lowpoly](https://sketchfab.com/3d-models/beach-girl-bikni-lowpoly-c0346dbddc964be1ad15c62a388e363c) par [00amza](https://sketchfab.com/00amza), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Pose de référence adaptée, nouvelle pondération sur le squelette du jeu, textures réduites, teintes et chorégraphies du jeu. La licence de l’original reste applicable.
- Rubis2 et Rubis7 reprennent les têtes et le squelette des personnages Microsoft Rocketbox Female Adult 08 et 13 du jeu, selon les conditions de la [bibliothèque Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox). Corps issu de [MakeHuman](https://github.com/makehumancommunity/makehuman) (base.obj et caucasian-female-young.target, CC0), adapté au squelette du jeu avec des textures de scène originales.
- [Ester Guud 001](https://sketchfab.com/3d-models/ester-guud-001-9f15064042314ec6935be67a559959e6) par [Robynzone.Josue](https://sketchfab.com/Robynzone.Josue.Lopeztello), licence Sketchfab Standard : dans le jeu fabriqué seulement, jamais dans le dépôt. Refaire : `python3 -I tools/art/invitee.py ester.glb godot/assets/persos/Rubis2.glb godot/assets/persos/RubisEster.glb Ester .20 .55 1.0 1.467 1.60`, puis import.

## Ressources locales

Les modèles complémentaires autorisés sont chargés à partir de godot/assets/persos. Ils doivent avoir le squelette du jeu et être importés avant l’export Windows. Garder les modèles à licence Standard dans la copie privée du projet.
