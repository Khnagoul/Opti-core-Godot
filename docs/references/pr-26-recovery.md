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

## Équilibrage sans soin obligatoire

La démo TypeScript source perd le premier étage avec `0` soin et sans critique. Cette parité initiale a été vérifiée avant l’adaptation Godot.

Pour rendre la validation fonctionnelle accessible, `run-scenario.gd` applique maintenant une calibration propre au Journal de run : facteur `0,25` sur les ratios de dégâts et ratio de DPS du boss porté à `1,15`. Avec `0` soin et une valeur aléatoire de `0,99` qui désactive les critiques, les étages 1, 2 et 3 se terminent par une victoire avec des PV restants. Les soins restent optionnels pour faciliter les étages suivants.

Cette adaptation ne change ni le moteur de combat commun, ni le Combat rapide, ni les définitions de contenu. L’équilibrage du scénario Godot diverge donc volontairement de la démo TypeScript sur ce point.

## Vérifications de cette branche

- Source TypeScript à `2afd1b1` : **105 tests sur 19 fichiers**, build Vite réussi avec 24 modules.
- **347 vérifications GDScript dans 19 suites**.
- **10 contrôles** de l’interface avec ses deux onglets.
- **18 contrôles** du parcours complet du journal, dont les victoires des étages 1, 2 et 3 sans soin.
- Import editor et démarrage headless de la scène principale réussis.
