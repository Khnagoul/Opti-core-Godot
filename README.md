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

## Lancer le prototype

Ouvrir `project.godot` avec Godot 4.3, puis appuyer sur F6 ou F5. La scène initiale affiche seulement l’écran d’initialisation ; la tranche verticale jouable est développée séparément.
