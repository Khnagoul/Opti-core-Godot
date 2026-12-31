# Tech Tree — Opti Core

Arbre des dépendances techniques et fonctionnelles du prototype. Les issues décrivent les fonctionnalités ; les branches et les PR portent leur implémentation.

**État actuel :** le socle, les formules de combat, les modifications d’équipement, le stockage et les labels d’armure sont intégrés dans `main`. Une fonctionnalité intégrée n’est pas nécessairement terminée : son interface, ses effets ou sa boucle complète peuvent rester à construire.

## Socle intégré dans `main`

```mermaid
flowchart TB
    M["main<br/>socle stable et testé"]
    C["Combat<br/>formules et Hâte — #19"]
    E["Équipement<br/>gemmes et enchantements — #16"]
    S["Stockage<br/>contenants et storageSize — #18"]
    A["Labels d’armure — #17"]
    D["80 contenus rééquilibrés — #19"]

    M --> C
    M --> E
    M --> S
    M --> A
    M --> D

    classDef integrated fill:#1d76db,stroke:#333,stroke-width:2px,color:#fff
    class M,C,E,S,A,D integrated
```

- **#19** : types partagés, registre, contenus, formules configurables et paliers de Hâte.
- **#16** : sertissage, retrait des gemmes, application/retrait des enchantements et stocks limités.
- **#18** : contenants spécialisés et capacité calculée avec `storageSize × quantité`.
- **#17** : labels français optionnels des dix emplacements d’armure.

## Arbre fonctionnel et travail restant

| Domaine | Déjà intégré dans `main` | Travail restant | Suivi |
|---|---|---|---|
| Dégâts et stats | Formules pures, critiques, mitigation, PV et Esprit | Équilibrage avec de vrais combats et intégration au moteur | #4 |
| Combat | Formules et attaques de Hâte | Rounds déterministes, ordre des actions, journal et issue victoire/défaite | #6 — branche `vibe/combat-0d0f92` |
| Inventaire | Contenants, ajout/retrait et capacité en emplacements | Interface et persistance entre les étages | #3 — branche `vibe/inventaire-0d0f92` |
| Équipement | Instances, gemmes et enchantements | Interface d’équipement et effets spéciaux en combat | #5, #7, #8 — branche `vibe/equipement-0d0f92` |
| Comparaison | Stats et calculs de base | Comparateur de builds et bonus d’ensemble | #12 |
| Talents et sorts | Arbre cible à 5 branches, sorts actifs et respec documentés | Implémenter les points, prérequis, sorts et l’interface | #9 — voir l’arbre ci-dessous, branche `vibe/talents-sorts-0d0f92` |
| Progression | Aucune boucle de récompenses pour le moment | Loot, étages, économie et méta-progression | #10, #11 |
| Interface | Modules métier séparés de l’UI | Écran de préparation du build | #14 |
| Tests | Vitest et 60 tests sur le socle intégré | Étendre la couverture et réévaluer le périmètre initial | #13 |

## Arbre de talents cible — issue #9

### Règles de progression proposées

- **1 point de talent initial**, puis **1 point tous les 2 combats gagnés**, avec un maximum de **12 points dépensables par run**.
- Chaque rang coûte **1 point**. Les paliers supérieurs demandent le palier précédent dans la même branche.
- Les talents modifient les valeurs produites par l’équipement ; ils n’ajoutent **aucune progression naturelle de dégâts**.
- Le respec se fait entre deux runs et coûte **25 fragments**. Les valeurs chiffrées sont une base de V1 à équilibrage.

```mermaid
flowchart TB
    N["Nexus<br/>Point de départ"]

    subgraph FORCE["Force — mêlée et critiques"]
        F1["F1 — Frappes puissantes<br/>+10 % de dégâts de mêlée / rang<br/>Max 3"]
        F2["F2 — Crits lourds<br/>+10 % de multiplicateur de critique / rang<br/>Max 2"]
        F3["F3 — Percée<br/>+5 de pénétration d’armure / rang<br/>Max 3"]
        F4["F4 — Frappe d’exécution<br/>Sort actif de mêlée<br/>Cooldown : 3 rounds"]
        F1 --> F2 --> F3 --> F4
    end

    subgraph AGILITY["Agilité — distance et vitesse"]
        A1["A1 — Tir précis<br/>+10 % de dégâts à distance / rang<br/>Max 3"]
        A2["A2 — Œil de lynx<br/>+2 % de chance de critique / rang<br/>Max 3"]
        A3["A3 — Cadence<br/>+5 de Hâte / rang<br/>Max 3"]
        A4["A4 — Double tir<br/>Sort actif à distance<br/>Cooldown : 3 rounds"]
        A1 --> A2 --> A3 --> A4
    end

    subgraph ENDURANCE["Endurance — survie"]
        E1["E1 — Robustesse<br/>+5 % de PV max / rang<br/>Max 3"]
        E2["E2 — Peau dure<br/>+10 d’armure / rang<br/>Max 3"]
        E3["E3 — Second souffle<br/>Soin actif, 1 fois par combat"]
        E4["E4 — Bastion<br/>+10 % de mitigation après un critique subi<br/>Max 1"]
        E1 --> E2 --> E3 --> E4
    end

    subgraph INTELLECT["Intelligence — magie"]
        I1["I1 — Canalisation<br/>+10 % de dégâts magiques / rang<br/>Max 3"]
        I2["I2 — Économie d’énergie<br/>-5 % de coût de mana / rang<br/>Max 3"]
        I3["I3 — Pénétration des sorts<br/>+5 de pénétration magique / rang<br/>Max 3"]
        I4["I4 — Nova arcanique<br/>Sort actif de magie<br/>Cooldown : 4 rounds"]
        I1 --> I2 --> I3 --> I4
    end

    subgraph SPIRIT["Esprit — régénération et soutien"]
        S1["S1 — Méditation<br/>+0,5 de régénération / rang<br/>Max 3"]
        S2["S2 — Bénédiction<br/>+10 % de soins et boucliers / rang<br/>Max 3"]
        S3["S3 — Purification<br/>Retire 1 effet négatif tous les 3 rounds<br/>Max 1"]
        S4["S4 — Résurgence<br/>Retour à la vie, 1 fois par run"]
        S1 --> S2 --> S3 --> S4
    end

    subgraph NEXUS["Tronc commun — optimisation"]
        X1["X1 — Nexus polyvalent<br/>+1 à toutes les stats / rang<br/>Max 3<br/>Prérequis : 2 branches au rang 2"]
        X2["X2 — Respec<br/>Réinitialise les talents entre deux runs<br/>Coût : 25 fragments"]
        X3["X3 — Maîtrise<br/>Débloque un second capstone de branche<br/>Prérequis : X2 + 8 points dépensés"]
        X1 --> X2 --> X3
    end

    N --> F1
    N --> A1
    N --> E1
    N --> I1
    N --> S1
    N -.-> X1

    classDef target fill:#0e8a16,stroke:#333,stroke-width:2px,color:#fff
    classDef later fill:#f9d0c4,stroke:#333,stroke-width:1px,color:#000,stroke-dasharray:5 5
    class N,F1,F2,F3,F4,A1,A2,A3,A4,E1,E2,E3,E4,I1,I2,I3,I4,S1,S2,S3,S4 target
    class X1,X2,X3 later
```

### Sorts actifs et rotation

| Sort | Palier requis | Type | Limite | Effet cible |
|---|---|---|---|---|
| Frappe d’exécution | Force F4 | Attaque de mêlée | Cooldown de 3 rounds | 150 % des dégâts de l’arme, +30 % si la cible a moins de 30 % de PV |
| Double tir | Agilité A4 | Attaque à distance | Cooldown de 3 rounds | Deux attaques à 75 % des dégâts chacune |
| Second souffle | Endurance E3 | Soin | 1 fois par combat | Rend 15 % des PV maximum |
| Nova arcanique | Intelligence I4 | Sort de magie | Cooldown de 4 rounds | Inflige 120 % des dégâts magiques |
| Résurgence | Esprit S4 | Résurrection | 1 fois par run | Revient avec 20 % des PV maximum |

La rotation automatique choisit un sort disponible selon la priorité du build : **survie d’abord, puis sort de branche, puis attaque de base**. Les cooldowns sont exprimés en **rounds**, pas en secondes.

### Exemples de synergies recherchées

- **Force F2 + gemme de critique** : augmenter le multiplicateur sans négliger la chance de critique apportée par l’Agilité.
- **Agilité A3 + équipement de Hâte** : franchir plus vite les paliers 20 / 50 / 100 / 200 pour obtenir des attaques supplémentaires.
- **Intelligence I2 + Esprit S1** : allonger la rotation de sorts grâce au coût en mana et à la régénération.
- **Endurance E1 + équipement d’Endurance** : approcher le plafond de 10 000 PV sans jamais le dépasser.

### Idées futures sans issue dédiée

- Gemmes combinables, rares/légendaires et synthèse.
- Enchantements élémentaires, uniques et arbre dédié.
- Monnaie, économie et records de méta-progression.

## Organisation des branches

```mermaid
flowchart LR
    M["main<br/>branche stable"]
    C["vibe/combat-0d0f92<br/>rounds — #6"]
    I["vibe/inventaire-0d0f92<br/>UI et persistance — #3"]
    E["vibe/equipement-0d0f92<br/>UI et effets — #5/#7/#8"]
    T["vibe/talents-sorts-0d0f92<br/>Arbre cible — #9"]

    M --> C
    M --> I
    M --> E
    M --> T
    C --> M
    I --> M
    E --> M
    T --> M

    classDef stable fill:#1d76db,stroke:#333,stroke-width:2px,color:#fff
    classDef todo fill:#0e8a16,stroke:#333,stroke-width:2px,color:#fff
    class M stable
    class C,I,E,T todo
```

- Chaque branche part directement de `main` et sa PR cible `main`.
- **Aucune branche empilée** : une fonctionnalité ne dépend pas de la branche d’une autre fonctionnalité.
- La branche `vibe/talents-sorts-0d0f92` porte la conception de #9 ; les branches de progression et d’UI générale seront créées lorsque leur travail commencera.
- Les issues GitHub restent la source de vérité pour les statuts ; `main` est la source de vérité pour le code intégré.

## Ordre de construction recommandé

1. **#6 — rounds de combat** avec les formules déjà disponibles.
2. **#3 et #5** — inventaire persistant et interface d’équipement, une branche à la fois.
3. **#10 → #11 → #14** — récompenses, étages puis écran de build.
4. **#7/#8 → #9 → #12** — finaliser les effets, talents et comparaison.
5. **#13** en continu — étendre les tests et réévaluer son label initial maintenant que Vitest existe.

## Lecture des statuts

- **Bleu** : intégré dans `main`.
- **Vert** : travail priorisé à venir.
- **Gris** : backlog à prioriser.
- **Saumon pointillé** : idée future sans issue dédiée.

Ce document est un instantané à actualiser lors des prochaines fusions et changements de périmètre.
