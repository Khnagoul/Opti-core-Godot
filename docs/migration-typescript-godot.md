# Migration d’Opti-core TypeScript vers Godot

## Périmètre

La première vague de migration porte le commit `3e5f778` de [Khnagoul/Opti-core](https://github.com/Khnagoul/Opti-core), contenant 40 fichiers TypeScript. Chaque fichier source de ce socle a un équivalent dans ce projet : domaines, données, point d’entrée, feuille de style, version et 15 fichiers de tests.

Un second volet récupère les PR ouvertes #21, #24 et #26, ainsi que les éléments utiles des anciennes PR fermées #1 et #2. Leur inventaire et les choix d’inclusion sont documentés dans **[docs/references/README.md](references/README.md)**. Les fonctionnalités seulement proposées dans ces documents ne sont pas présentées comme implémentées.

## Correspondance des fichiers

| TypeScript | Godot | Adaptation |
|---|---|---|
| `src/domain/shared/types.ts` | `scripts/domain/shared/types.gd` | Constantes conservées ; interfaces et alias remplacés par des dictionnaires |
| `src/domain/shared/stats.ts` | `scripts/domain/shared/stats.gd` | Mêmes calculs ; arguments variadiques regroupés dans des `Array` |
| `src/domain/shared/registry.ts` | `scripts/domain/shared/registry.gd` | `Map` remplacée par un `Dictionary` ; validation non fatale ajoutée |
| `src/domain/shared/equipment.ts` | `scripts/domain/shared/equipment.gd` | Mêmes instances et agrégations de stats |
| `src/domain/weapons/weapons.ts` | `scripts/domain/weapons/weapons.gd` | Mêmes filtres, stats et dégâts |
| `src/domain/armors/armors.ts` | `scripts/domain/armors/armors.gd` | Mêmes slots et valeurs d’armure |
| `src/domain/combat/combat.ts` | `scripts/domain/combat/combat.gd` | Mêmes formules et coefficients |
| `src/domain/combat/engine.ts` | `scripts/domain/combat/engine.gd` | Mêmes rounds, événements, rencontres et options |
| `src/domain/combat/scenario.ts` | `scripts/domain/combat/scenario.gd` | Mêmes builds et ennemis ; constantes exposées via des fonctions |
| `src/domain/progression/floors.ts` | `scripts/domain/progression/floors.gd` | Mêmes calibration, descente et stat checks |
| `src/domain/progression/floor-scenario.ts` | `scripts/domain/progression/floor-scenario.gd` | Mêmes quatre builds de référence |
| `src/domain/progression/run-floor.ts` | `scripts/domain/progression/run-floor.gd` | Même orchestration avec attrition et soins |
| `src/domain/equipment/modifications.ts` | `scripts/domain/equipment/modifications.gd` | Mêmes sertissages, retraits, enchantements et stocks |
| `src/domain/storage/storage.ts` | `scripts/domain/storage/storage.gd` | Mêmes contenants, quantités et capacités |
| `src/armor/labels.ts` | `scripts/armor/labels.gd` | Mêmes labels français |
| `src/armor/index.ts` | `scripts/armor/index.gd` | Réexport remplacé par un préchargement et une fonction wrapper |
| `src/version.ts` | `scripts/version.gd` | `CORE_NAME` conservé |
| `src/main.ts` | `scripts/ui/main.gd`, `scenes/main.tscn` | Point d’entrée HTML remplacé par une scène et un contrôleur Godot |
| `src/style.css` | `scripts/ui/main.gd`, `scenes/main.tscn` | Styles remplacés par des couleurs, conteneurs et constantes de thème Godot |
| `index.html` | `project.godot`, `scenes/main.tscn` | Racine DOM remplacée par la scène principale Godot |
| `src/**/*.test.ts` | `tests/**/*.test.gd` | Mêmes 15 emplacements de suites ; Vitest remplacé par un lanceur GDScript |

### Données

| TypeScript | Godot |
|---|---|
| `src/data/weapons.ts` | `data/weapons.json` — 20 armes |
| `src/data/armors.ts` | `data/armors.json` — 20 armures |
| `src/data/gems.ts` | `data/gems.json` — 20 gemmes |
| `src/data/enchantments.ts` | `data/enchantments.json` — 20 enchantements |
| `src/data/storages.ts` | `data/storages.json` — 4 contenants et capacité par défaut |
| `src/data/index.ts` | `data/content.gd` — chargement, cache, registre et recherche par ID |

Les JSON ont été générés depuis les définitions TypeScript puis comparés profondément à celles-ci. Ils sont versionnés dans le dépôt ; il n’existe pas encore de synchronisation automatique continue avec le dépôt TypeScript.

## Différences précises

### 1. Types et structure des données

TypeScript utilise des `interface`, des alias, des unions et `readonly`. GDScript ne possède pas ces constructions équivalentes ici. Les définitions et états sont donc des `Dictionary` et des `Array` avec des clés texte.

Conséquence : une partie des garanties de compilation TypeScript devient une validation à l’exécution. Le registre valide notamment les identifiants, sockets, dégâts, types de dégâts et tailles de stockage.

### 2. Nommage

- Les identifiants de contenu et les IDs de stats sont inchangés.
- Les clés et fonctions Python/GDScript utilisent `snake_case` : `baseDamage` devient `base_damage`, `socketCount` devient `socket_count`, `runFloor` devient `run_floor`.
- Les noms de fichiers métier sont conservés autant que possible, avec `.gd` à la place de `.ts`.
- Les noms affichés et descriptions françaises sont inchangés.

### 3. Données JSON et nombres

Godot lit les nombres JSON comme des valeurs numériques flottantes. `Types.is_integer` vérifie donc qu’un nombre est mathématiquement entier avant les conversions en `int`. Cela conserve les validations de `socketCount`, `storageSize`, capacités, quantités et limites de rounds.

### 4. Immutabilité

`readonly` TypeScript est une garantie de compilation, pas un gel profond des objets. Les dictionnaires GDScript restent modifiables. Les opérations de sertissage, d’enchantement, de stockage et de combat utilisent `duplicate(true)` pour retourner de nouveaux états sans modifier les entrées.

L’identité d’objet n’est donc pas conservée comme dans certains tests TypeScript `toBe` : les tests Godot comparent les identifiants et les valeurs.

### 5. Aléatoire et callbacks

Les fonctions TypeScript `random: () => number` sont remplacées par des `Callable` GDScript. L’interface utilise `RandomNumberGenerator.randf` ; les tests injectent des `Callable` retournant `0,99` ou `0,0` pour reproduire l’absence ou la présence de critique.

### 6. Gestion des erreurs

TypeScript utilise des exceptions `Error` attrapables. GDScript n’a pas de mécanisme d’exception équivalent dans ce projet.

| Modules | Adaptation |
|---|---|
| `shared/stats`, `shared/equipment`, `combat/combat`, `combat/engine`, `combat/scenario` | `assert` pour les entrées de programmation invalides |
| `combat/engine`, timeout en mode `error` | `push_error` puis retour d’un dictionnaire vide |
| `shared/registry` | `validate_definition` pour tester sans erreur fatale ; création avec `push_error` et retour vide si invalide |
| `weapons`, `armors` | `push_error` et valeur neutre |
| `equipment/modifications`, `storage`, `progression` | `push_error` et retour vide ou valeur neutre |

Les tests reprennent les comportements valides et les validations non fatales. Les tests TypeScript qui attendent précisément une exception attrapable ne sont pas traduits ligne par ligne.

### 7. Paramètres optionnels et exports

Les paramètres optionnels utilisent les valeurs par défaut GDScript. Dans `floors.gd`, `null` représente un argument omis afin de distinguer cette situation d’un tableau vide explicitement invalide.

Les imports/exports ES sont remplacés par `preload`. Les réexports TypeScript deviennent des constantes ou des fonctions wrapper.

### 8. Interface

L’interface initiale TypeScript ne contenait qu’un écran d’initialisation. Godot propose maintenant deux onglets et une arène séparée :

- **Combat rapide** : les **20 armes** et **20 gemmes** sont sélectionnables, avec stats, DPS et rencontre automatique. Seule la première gemme socketée est exposée et la sélection est désactivée pour les armes sans socket.
- **Journal de run** : port de la PR #26 avec soins configurables, pause, reprise, rejeu, barres de PV, journal chronologique, clôture d’étage, pages de carnet, citations, lore, EXP, navigation et nouvelle run. Le carnet reste en mémoire pendant la run, comme dans la PR source.
- **Arène cell shading** : les `MeshToonMaterial` et la gradient map Three.js sont remplacés par des shaders spatiaux `diffuse_toon`/`specular_toon` ; les contours BackSide deviennent une seconde coque avec `cull_front` et expansion des normales. Cette arène est une référence visuelle, pas encore une animation synchronisée avec le combat.

Les armures, enchantements et contenants restent disponibles dans les données, domaines et tests, mais n’ont pas encore leur interface complète. Le rendu HTML du carnet est remplacé par du texte Godot brut, ce qui supprime le besoin d’échappement HTML.

### 9. Tests

Les 15 fichiers `*.test.ts` du socle ont chacun une suite `*.test.gd`. Les quatre suites de la PR #26, une suite de sauvegarde et une suite des bases de référence ont été ajoutées. `tests/run_tests.gd` exécute maintenant **21 suites** avec `tests/test_context.gd`.

Le nombre de contrôles n’est pas identique au nombre de tests Vitest : les boucles et assertions sont regroupées différemment, et les tests d’exceptions ne sont pas reproduits littéralement. La suite Godot effectue **361 vérifications dans 21 suites**. Les smoke tests ajoutent **10 contrôles** pour l’interface rapide, **17** pour le parcours complet du journal et **4** pour la structure de l’arène. Le renderer dummy headless émet des avertissements de mesh même pour une boîte minimale ; le rendu visuel réel reste à contrôler dans Godot avec un affichage.

## Parité numérique vérifiée

| Scénario | TypeScript | Godot |
|---|---:|---:|
| Build `lame-rouillee` + `force-endurance` | 8 Force, 6 Endurance, 60 PV, 5,145 DPS | Identique |
| Rencontre sans critique | Rounds 3/4/5, 31 PV finaux | Identique |
| Étage 1 optimisé | Combats 21/29/35 PV, boss 77 PV | Identique |
| Boss 1 | 7,997538 DPS, 8,5 PV restants | Identique |
| Étage 2 | Combats 50/65/77 PV, boss 121 PV | Identique |
| Boss 2 | 22,25 PV restants avec le nouveau build | Identique |
| Armures | 20 pièces, 10 slots, total 405 | Identique |

## Fonctionnalités encore absentes ou partielles

- Les effets spéciaux sont présents comme **définitions de contenu**, mais ne sont pas appliqués par le combat.
- Les récompenses, le loot et la logique des talents/sorts actifs restent à construire ; les documents des PR #21/#24 sont des conceptions, pas des implémentations.
- Le module de méta-sauvegarde adapte le `localStorage` de l’ancienne PR #1 vers `user://opti-core-meta-v1.json`, avec les IDs du registre actuel et la compatibilité `bestFloor`. Il est testé mais pas encore branché à l’interface.
- Le carnet de la PR #26 reste en mémoire pendant la run ; sa persistance disque n’est pas encore implémentée.
- L’API interactive pas à pas, la Fatigue et la Folie restent des pistes documentées.
- Les bases de l’ancienne PR #2 sont conservées dans `reference/`, sans mapping automatique vers le registre principal et avec un avertissement de licence.

Pour le détail des sources et des exclusions, voir **[docs/references/README.md](references/README.md)**.
