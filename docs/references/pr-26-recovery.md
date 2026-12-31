# Port de la PR TypeScript #26

Source : [Khnagoul/Opti-core#26](https://github.com/Khnagoul/Opti-core/pull/26), branche `vibe/ui-journal-0d0f92`, commit `2afd1b188b1a87911743fe7ef7ee3741223fa3b7`.

## Éléments portés

- `scripts/domain/progression/run-scenario.gd` : préparation et enchaînement des étages.
- `scripts/domain/progression/run-journal.gd` : journal chronologique, clôture des étages, EXP, niveaux et navigation.
- `scripts/ui/journal.gd` : rejeu temporisé avec pause, reprise et replay.
- `scripts/ui/notebook.gd` : pages de carnet, bilans, évaluations et citations.
- `scripts/ui/enemy-lore.gd` : citations et lore des ennemis et boss.
- `scripts/ui/run-journal.gd` : panneau complet et minuteur de 0,6 seconde.
- `scripts/ui/main.gd` : onglets **Combat rapide** et **Journal de run**.
- `docs/references/pr-26/` : README et architecture sources, copiés octet par octet.

Le rendu HTML du carnet est remplacé par du texte Godot natif. Les autres différences de nommage, de callbacks et de gestion d’erreur sont documentées dans `docs/migration-typescript-godot.md`.

Cette branche ne contient ni l’arène et la sauvegarde des anciennes PR #1/#2, ni les documents des PR #21/#24.

## Parité numérique vérifiée

Sans soins et sans critique, TypeScript et Godot produisent la même défaite au boss du premier étage : trois victoires puis défaite, 30 EXP gagnées, niveau 2 avec 10 EXP et dernier ennemi vaincu `etage-1-combat-3`.

Avec 1000 soins entre les combats : victoire, 40 EXP gagnées, niveau 2 avec 20 EXP, citation de L’Auditeur, étage suivant débloqué et nouvelle run réinitialisée.

## Vérifications de cette branche

- Source TypeScript à `2afd1b1` : **105 tests sur 19 fichiers**, build Vite réussi avec 24 modules.
- **344 vérifications GDScript dans 19 suites**.
- **10 contrôles** de l’interface avec ses deux onglets.
- **17 contrôles** du parcours complet du journal de run.
- Import editor et démarrage headless de la scène principale réussis.
