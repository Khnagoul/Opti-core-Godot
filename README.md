# Opti Core — Godot

Prototype PC de roguelite où chaque run est un problème d’optimisation : équipement, gemmes, enchantements, talents et sorts doivent être combinés avec des ressources limitées.

## Socle technique

- Godot 4.3 et GDScript
- Cible PC
- Rendu Compatibility
- Arène 3D avec shaders cell shading et contours

## Contenu porté

Le projet contient le socle de [Opti-core](https://github.com/Khnagoul/Opti-core) et les compléments utiles de ses PR :

- types, stats, registre, équipement, armes et armures ;
- combat, rencontres, étages, boss et `runFloor` ;
- sertissage, enchantements, stocks et contenants ;
- **80 contenus originaux** : 20 armes, 20 armures, 20 gemmes et 20 enchantements ;
- **PR #26** : rejeu des événements, carnet de run, bilans, citations, lore, EXP et navigation entre étages ;
- **PR #21 et #24** : documents de conception des talents/sorts, de l’affichage, de l’API pas à pas, de la Fatigue et de la Folie ;
- ancienne **PR #1** : arène cell shading et module de méta-sauvegarde ;
- ancienne **PR #2** : référence de **497 gemmes** et bases de travail associées, conservées hors du registre principal.

L’inventaire précis des récupérations et des éléments écartés est dans **[docs/references/README.md](docs/references/README.md)**. Les différences d’implémentation sont dans **[docs/migration-typescript-godot.md](docs/migration-typescript-godot.md)**.

## Interfaces jouables

### Onglet « Combat rapide »

- sélection des **20 armes et 20 gemmes**, ou aucune gemme ;
- stats et DPS recalculés à chaque modification ;
- rencontre automatique de trois adversaires avec journal et résultat ;
- premier socket utilisé et gemme désactivée si l’arme n’en possède aucun.

### Onglet « Journal de run »

- préparation d’étages successifs avec `runFloor` ;
- réglage des soins entre les combats ;
- rejeu image par image avec **Pause**, **Reprendre** et **Rejouer** ;
- barres de PV et journal chronologique des actions ;
- bouton **Clore dans le carnet** après le rejeu ;
- pages de carnet avec bilan d’optimisation, EXP, niveau, citation et lore ;
- navigation précédent/suivant, **Étage suivant** après une victoire et **Nouvelle run**.

Le carnet est persistant **pendant la run en mémoire**, comme dans la PR #26. Il n’est pas encore sauvegardé sur disque.

### Arène cell shading

Le bouton **« Ouvrir l’arène cell shading »** affiche une scène 3D séparée avec héros, ennemi, cristaux animés, éclairage, shaders toon et contours inversés. C’est une référence visuelle inspirée de l’ancienne PR #1, pas encore une animation synchronisée avec les événements de combat.

## Sauvegarde et références

- `scripts/domain/save/save.gd` fournit une méta-sauvegarde JSON dans `user://opti-core-meta-v1.json`, avec compteurs, déblocages filtrés et reprise de l’ancienne clé `bestFloor`. Ce module est testé mais pas encore branché à l’interface.
- `reference/wow/` et `reference/data/` conservent les bases de l’ancienne PR #2 sans les mélanger aux 80 contenus originaux. Leurs licences doivent être revérifiées avant redistribution commerciale ou étendue.

## Lancer le prototype

Ouvrir `project.godot` avec Godot 4.3, puis appuyer sur **F5** :

```bash
godot --path .
```

## Vérifications

```bash
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/ui_smoke.gd
godot --headless --path . --script res://tests/ui/run-journal.smoke.gd
godot --headless --path . --script res://tests/arena_smoke.gd
godot --headless --path . --quit-after 3
```

Résultats de la branche :

- **361 vérifications dans 21 suites métier et de référence** ;
- **10 contrôles** de l’interface rapide ;
- **17 contrôles** du parcours complet du journal de run ;
- **4 contrôles** de structure de l’arène et de ses shaders ;
- scène principale démarrée sans erreur de script.

Le renderer **dummy** de Godot headless émet des avertissements `mesh_get_surface_count` pour tout mesh 3D, y compris une boîte minimale. Le smoke test de l’arène valide donc les scripts et la structure, pas le rendu visuel final.

Restent notamment à construire : interfaces complètes d’équipement/inventaire, récompenses et loot, logique des talents/sorts, API interactive pas à pas, application des effets spéciaux et persistance disque du carnet.
