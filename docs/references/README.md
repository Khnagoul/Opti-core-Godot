# Récupération des PR et branches TypeScript

Cette section inventorie les éléments récupérés depuis [Khnagoul/Opti-core](https://github.com/Khnagoul/Opti-core), au-delà du `main` déjà porté dans la PR Godot #1.

| Source | État au moment de l’audit | Éléments récupérés | Traitement dans Godot |
|---|---|---|---|
| [PR #21 — arbre de talents cible](https://github.com/Khnagoul/Opti-core/pull/21), commit `1b4cf1b` | Ouverte, draft, documentation | `KANBAN.md`, `TECH_TREE.md`, `docs/architecture.md` | Copiés dans `docs/references/pr-21/`. Les cinq branches de talents, sorts, coûts et respec restent une **conception**, pas une logique implémentée. |
| [PR #24 — runFloor et affichage](https://github.com/Khnagoul/Opti-core/pull/24), commit `dd40c31` | Ouverte, draft, documentation, CI verte | `TECH_TREE.md` | Copié dans `docs/references/pr-24/`. L’API pas à pas, la Fatigue et la Folie restent des pistes documentées. |
| [PR #26 — rejeu et carnet textuel](https://github.com/Khnagoul/Opti-core/pull/26), commit `2afd1b1` | Ouverte, draft, CI verte, 105 tests | Domaines `run-journal` et `run-scenario`, UI `journal`, `notebook`, `enemy-lore`, contrôles, documentation | Portée dans `scripts/domain/progression/`, `scripts/ui/` et le second onglet **Journal de run**. Les documents sources sont dans `docs/references/pr-26/`. |
| [PR #1 — ancien prototype jouable](https://github.com/Khnagoul/Opti-core/pull/1), commit `0f43f08` | Fermée sans fusion | Arène Three.js cell shading, sauvegarde de méta-progression, documentation | Une arène Godot avec shaders toon/contours et un module de sauvegarde ont été créés. Les anciens `engine`, `content`, `types`, `main` et `style` sont **écartés car remplacés** par l’architecture actuelle. |
| [PR #2 — bases de données](https://github.com/Khnagoul/Opti-core/pull/2), commit `028ebd1` | Fermée sans fusion | Référence de 497 gemmes, CSV, sources, 20 gemmes de travail, 23 stats, 23 slots, 46 équipements et talents vides | Copiés dans `reference/wow/` et `reference/data/`. Ces données ne sont **pas injectées** dans le registre des 80 contenus. |

Les branches `vibe/inventaire-0d0f92` et `vibe/equipement-0d0f92` ne présentent **aucun diff de contenu** avec le `main` audité : il n’y avait rien de supplémentaire à porter. Les autres branches fusionnées sont déjà couvertes par le port initial.

## Vérifications des sources

- PR #26 rejouée localement : **105 tests réussis sur 19 fichiers**, build TypeScript/Vite réussi.
- Les résultats du premier étage sans soins sont identiques dans les deux moteurs : défaite au boss, 30 EXP, niveau 2 avec 10 EXP et dernier ennemi vaincu `etage-1-combat-3`.
- Avec 1000 soins entre les combats : victoire, 40 EXP, niveau 2 avec 20 EXP et citation de L’Auditeur.

## Limites des références

Les documents des PR ouvertes décrivent parfois des fonctionnalités **proposées**, pas implémentées. Les anciennes bases WoW ne sont pas le contenu final original d’Opti Core. Leur licence et leurs droits de redistribution doivent être revérifiés avant toute diffusion commerciale ou redistribution étendue, comme le précise `reference/wow/SOURCES.md`.
