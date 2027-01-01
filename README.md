# Opti Core — Godot

Prototype PC de roguelite où chaque run est un problème d’optimisation : équipement, gemmes, enchantements, talents et sorts doivent être combinés avec des ressources limitées.

## Socle technique

- Godot 4.3 et GDScript
- Cible PC
- Rendu Compatibility

## Contenu porté

Le projet contient le socle de [Opti-core](https://github.com/Khnagoul/Opti-core) et le port de sa PR #26 :

- types, stats, registre, équipement, armes et armures ;
- combat, rencontres, étages, boss et `runFloor` ;
- sertissage, enchantements, stocks et contenants ;
- **80 contenus originaux** : 20 armes, 20 armures, 20 gemmes et 20 enchantements ;
- **PR #26** : rejeu des événements, carnet de run, bilans, citations, lore, EXP et navigation entre étages.

L’inventaire de ce port est dans **[docs/references/pr-26-recovery.md](docs/references/pr-26-recovery.md)**. Les différences d’implémentation sont dans **[docs/migration-typescript-godot.md](docs/migration-typescript-godot.md)**.

## Interfaces jouables

### Onglet « Combat rapide »

- sélection des **20 armes et 20 gemmes**, ou aucune gemme ;
- stats et DPS recalculés à chaque modification ;
- rencontre automatique de trois adversaires avec journal et résultat ;
- premier socket utilisé et gemme désactivée si l’arme n’en possède aucun.

### Onglet « Journal de run »

- préparation d’étages successifs avec `runFloor` ;
- soins optionnels : les trois premiers étages sont franchissables avec `0` soin ;
- rejeu image par image avec **Pause**, **Reprendre** et **Rejouer** ;
- barres de PV et journal chronologique des actions ;
- bouton **Clore dans le carnet** après le rejeu ;
- pages de carnet avec bilan d’optimisation, EXP, niveau, citation et lore ;
- navigation précédent/suivant, **Étage suivant** après une victoire et **Nouvelle run**.

Le carnet est persistant **pendant la run en mémoire**, comme dans la PR #26. Il n’est pas encore sauvegardé sur disque.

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
godot --headless --path . --quit-after 3
```

Résultats de la branche :

- **347 vérifications dans 19 suites métier** ;
- **10 contrôles** de l’interface avec ses deux onglets ;
- **18 contrôles** du parcours complet du journal de run sans soin obligatoire ;
- scène principale démarrée sans erreur de script.

Restent notamment à construire : interfaces complètes d’équipement/inventaire, récompenses et loot, logique des talents/sorts, API interactive pas à pas, application des effets spéciaux et persistance disque du carnet.
