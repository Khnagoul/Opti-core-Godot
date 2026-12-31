# Opti Core — Godot

Prototype PC de roguelite où chaque run est un problème d’optimisation : équipement, gemmes, enchantements, talents et sorts doivent être combinés avec des ressources limitées.

## Socle technique

- Godot 4.3
- GDScript
- Cible initiale : PC
- Rendu Compatibility, sans cell shading à ce stade

## Architecture

L’architecture fonctionnelle du prototype [TypeScript](https://github.com/Khnagoul/Opti-core) est conservée. Les règles métier restent séparées de l’affichage et de l’orchestration Godot.

```text
scenes/          Scènes Godot
data/            Définitions des contenus
resources/       Ressources partagées
assets/          Assets visuels et audio
scripts/
├── domain/
│   ├── shared/      Stats, types et équipement
│   ├── combat/      Formules et moteur de rounds
│   ├── progression/ Étages et orchestration des runs
│   ├── equipment/   Gemmes et enchantements
│   └── storage/     Inventaire et contenants
├── game/        Orchestration des runs
└── ui/          Contrôleurs d’interface
tests/           Tests GDScript
```

Les identifiants techniques restent stables et en anglais. Les noms affichés et les descriptions restent en français.

## Tranche verticale jouable

L’écran principal permet de choisir parmi **4 armes** et **4 gemmes**, ou de retirer la gemme. Les statistiques et le DPS moyen sont recalculés à chaque modification. Le bouton **Lancer la rencontre** enchaîne trois adversaires et affiche le journal détaillé des attaques, des critiques, des PV et du résultat.

Le scénario de référence reprend la version TypeScript : `lame-rouillee` avec `force-endurance` produit **8 Force, 6 Endurance, 60 PV et 5,145 DPS moyen**. Sans critique, les trois combats durent **3, 4 et 5 rounds**, avec **31 PV** restants.

Cette tranche ne contient pas encore de cell shading, de talents, de sorts, de récompenses, de progression persistante ou de sauvegarde.

## Lancer le prototype

Ouvrir `project.godot` avec Godot 4.3, puis appuyer sur **F5**. Il est aussi possible de lancer le projet en ligne de commande :

```bash
godot --path .
```

## Vérifications

```bash
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/ui_smoke.gd
godot --headless --path . --quit-after 3
```

Les tests métier vérifient les formules, la Hâte, les ennemis calibrés, la conservation des PV, les soins et l’arrêt sur défaite. Le test de fumée ouvre la scène principale et déclenche un combat depuis son contrôleur.
