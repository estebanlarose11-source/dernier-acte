# Demande du propriétaire : les graphismes à fond (31 décembre, à faire à la suite de la V31)

« Audite tout mon projet Godot pour pousser les graphismes à fond sans rien laisser au hasard :
1. Crée un script unique de profils graphiques (Bas, Moyen, Élevé, Ultra) avec :
   - Moyen calibré pour une GTX 1650 Super (4 Go VRAM) (ombres 2048, SSAO léger, LightmapGI ou GI économe, fluide à 1080p).
   - Ultra calibré pour une RTX 3060 Ti (8 Go VRAM) (Forward+, ombres 4096, SDFGI/VoxelGI, SSR, SSIL, Volumetric Fog, MSAA 4x ou TAA, anisotrope 16x, Tonemapper ACES).
2. Vérifie mes matériaux, lumières et scènes actuelles, et liste-moi exactement quels assets je dois ajouter de mon côté (textures PBR / Normal / Roughness, HDRI, decals, LOD) pour un rendu hyper réaliste.
3. Ajoute un petit overlay de debug (FPS + profil actif) pour que je puisse tester en direct. »

| Point | État |
|---|---|
| 1. Profils graphiques | fait : `scripts/graphismes.gd` ; vitesse réelle et SDFGI à vérifier sur une vraie carte graphique |
| 2. Audit et liste des fichiers à fournir | fait : `docs/GRAPHISMES.md` |
| 3. Affichage FPS + profil | fait : F3, F4 |
