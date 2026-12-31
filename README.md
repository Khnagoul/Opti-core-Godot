# Opti Core — Godot

Prototype PC de roguelite où chaque run est un problème d’optimisation : équipement, gemmes, enchantements, talents et sorts doivent être combinés avec des ressources limitées.

## Socle technique

- Godot 4.3
- GDScript
- Cible initiale : PC
- Rendu Compatibility, sans cell shading à ce stade

## Parité avec le prototype TypeScript

Tous les éléments existants de [Opti-core](https://github.com/Khnagoul/Opti-core) ont un équivalent Godot :

- types, stats, registre et équipement partagés ;
- domaines des armes et des armures ;
- formules, moteur de rounds, rencontres et scénario de référence ;
- étages, calibration des boss, builds de progression et `runFloor` ;
- sertissage, enchantements, stocks et contenants spécialisés ;
- labels français et version du noyau ;
- **80 contenus** : 20 armes, 20 armures, 20 gemmes et 20 enchantements ;
- 15 suites de tests correspondant aux 15 fichiers de tests TypeScript.

Le document **[Migration TypeScript → Godot](docs/migration-typescript-godot.md)** détaille le mapping des fichiers et toutes les différences d’implémentation.

## Architecture

```text
scenes/          Scènes Godot
data/            Contenus JSON et chargeur de registre
resources/       Ressources partagées
assets/          Assets visuels et audio
scripts/
├── armor/       Labels et réexport des emplacements d’armure
├── domain/
│   ├── shared/      Types, stats, registre et équipement
│   ├── weapons/     Filtres, stats et dégâts des armes
│   ├── armors/      Slots et valeurs des armures
│   ├── combat/      Formules, moteur et scénario
│   ├── progression/ Étages, builds et orchestration des runs
│   ├── equipment/   Gemmes et enchantements
│   └── storage/     Inventaire et contenants
├── game/        Orchestration future des runs
├── ui/          Contrôleurs d’interface
└── version.gd   Nom du noyau
tests/           15 suites GDScript et tests de fumée UI
```

Les règles métier restent séparées de l’affichage. Les identifiants techniques sont stables et en anglais ; les noms affichés et descriptions restent en français.

## Interface jouable

L’écran principal expose les **20 armes** et **20 gemmes**, avec possibilité de retirer la gemme. Les statistiques et le DPS moyen sont recalculés à chaque modification. Le bouton **Lancer la rencontre** enchaîne trois adversaires et affiche le journal des attaques, critiques, PV et du résultat.

L’interface utilise le **premier socket** de l’arme et désactive la gemme si l’arme n’en possède aucun. Les armures, enchantements, contenants et étages sont portés dans les données, les domaines et les tests, mais n’ont pas encore leur interface complète.

Le scénario `lame-rouillee` + `force-endurance` conserve les valeurs TypeScript : **8 Force, 6 Endurance, 60 PV et 5,145 DPS**. Sans critique, les combats durent **3, 4 et 5 rounds**, avec **31 PV** restants.

## Lancer le prototype

Ouvrir `project.godot` avec Godot 4.3, puis appuyer sur **F5** :

```bash
godot --path .
```

## Vérifications

```bash
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/ui_smoke.gd
godot --headless --path . --quit-after 3
```

Résultats de la branche : **307 vérifications dans 15 suites métier**, **9 vérifications d’interface**, et démarrage de la scène principale sans erreur de script.

Le cell shading, les récompenses, la sauvegarde, la méta-progression et la logique des talents/sorts actifs restent à construire. Les effets spéciaux sont portés comme définitions, mais ne sont pas encore appliqués au combat, comme dans le TypeScript.
