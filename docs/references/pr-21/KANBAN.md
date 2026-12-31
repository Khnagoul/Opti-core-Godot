# Kanban — Opti Core

Le suivi des tâches repose sur les **issues GitHub** et leurs labels `status/*`. Ce fichier est un instantané : **les issues restent la source de vérité pour les statuts**, et `main` pour le code intégré.

## Colonnes

| Colonne | Label | Signification |
|---|---|---|
| ⚪ Backlog | `status/backlog` | Idées et fonctionnalités à trier/prioriser |
| 🔵 À faire | `status/todo` | Priorisé, prêt à être pris en travail |
| 🟡 En cours | `status/in-progress` | Travail en cours |
| 🟠 Review | `status/review` | Terminé côté dev, en test/validation |
| 🟢 Terminé | `status/done` | Validé et fusionné ; fermer l’issue |

Labels de type en complément : `feature`, `ui`, `tech`, `bug`, `equilibrage`.

## Organisation des branches

`main` est la branche stable. Les nouvelles branches partent directement de `main` et leurs PR ciblen `main`, sans empilement.

| Branche | Périmètre | Issues |
|---|---|---|
| `vibe/combat-0d0f92` | Rounds déterministes et journal de combat | #6 |
| `vibe/inventaire-0d0f92` | Interface et persistance de l’inventaire | #3 |
| `vibe/equipement-0d0f92` | Interface d’équipement et effets en combat | #5, #7, #8 |
| `vibe/talents-sorts-0d0f92` | Arbre de talents, sorts actifs et respec | #9 |

Les branches de progression et d’UI générale seront créées lorsque leur travail commencera. Une PR est ouverte uniquement lorsqu’elle contient des commits prêts à être relus et testés.

## 📋 Backlog (`status/backlog`)

- [ ] [#7 — Premier set de gemmes (force/défense)](https://github.com/Khnagoul/Opti-core/issues/7)
- [ ] [#8 — Système d'enchantements basiques](https://github.com/Khnagoul/Opti-core/issues/8)
- [ ] [#9 — Arbre de talents + sorts actifs](https://github.com/Khnagoul/Opti-core/issues/9)
- [ ] [#10 — Récompenses de fin de combat & loot](https://github.com/Khnagoul/Opti-core/issues/10)
- [ ] [#11 — Progression d'étages & difficulté croissante](https://github.com/Khnagoul/Opti-core/issues/11)
- [ ] [#12 — Système de comparaison de stuff](https://github.com/Khnagoul/Opti-core/issues/12)
- [ ] [#14 — Écran de préparation de build avant le run](https://github.com/Khnagoul/Opti-core/issues/14)

## 📝 À faire (`status/todo`)

- [ ] [#3 — Système de base d'inventaire](https://github.com/Khnagoul/Opti-core/issues/3)
- [ ] [#4 — Équation de dégâts simple](https://github.com/Khnagoul/Opti-core/issues/4)
- [ ] [#5 — Interface d'équipement (arme/armure)](https://github.com/Khnagoul/Opti-core/issues/5)
- [ ] [#6 — Boucle de combat automatique](https://github.com/Khnagoul/Opti-core/issues/6)
- [ ] [#13 — Setup tests unitaires (Vitest) sur les calculs](https://github.com/Khnagoul/Opti-core/issues/13)

## 🚧 En cours (`status/in-progress`)

- _Aucun label `status/in-progress` pour le moment._

## 👀 Review / Test (`status/review`)

- _Aucun label `status/review` pour le moment._

## ✅ Terminé (`status/done`)

- _Aucune issue fermée pour le moment._

## Synchronisation avec le code intégré

- **#3** : le domaine du stockage et `storageSize` sont dans `main` ; l’interface et la persistance restent à faire.
- **#4** : les formules configurables sont dans `main` ; elles restent à équilibrer et à brancher au moteur de #6.
- **#6** : les formules et la Hâte sont prêtes ; la boucle complète de rounds reste à construire.
- **#7/#8** : les contenus et modifications de base sont dans `main` ; les interfaces et effets en combat restent à faire.
- **#9** : l’arbre cible à cinq branches est documenté dans `TECH_TREE.md` ; les points, sorts et l’interface restent à implémenter.
- **#13** : Vitest et les tests existent déjà dans `main` ; le label et le périmètre initial sont à réévaluer.
- **#20** : la structure a été simplifiée autour de `main` ; l’issue peut être fermée après validation de cette organisation.
