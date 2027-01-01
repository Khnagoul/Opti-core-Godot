# Architecture d’Opti Core

## Principe

`main` est la branche stable qui contient le socle, les formules de combat, les modifications d’équipement, le stockage et les labels d’armure. Chaque nouvelle fonctionnalité utilise **une branche directe de `main`**, avec une PR qui cible `main`. Les branches ne sont pas empilées.

Une issue suit un système, un module isole son domaine et une PR livre un incrément cohérent avec ses tests. Une PR n’est ouverte que lorsque des commits sont prêts à être relus et testés.

## Structure

```text
src/
├── armor/
│   └── labels.ts
├── data/
│   ├── weapons.ts
│   ├── armors.ts
│   ├── gems.ts
│   ├── enchantments.ts
│   ├── storages.ts
│   └── index.ts
├── domain/
│   ├── combat/
│   │   ├── combat.ts
│   │   ├── engine.ts
│   │   └── scenario.ts
│   ├── progression/
│   │   ├── floors.ts
│   │   ├── floor-scenario.ts
│   │   ├── run-floor.ts
│   │   ├── run-journal.ts
│   │   └── run-scenario.ts
│   ├── shared/
│   │   ├── types.ts
│   │   ├── stats.ts
│   │   ├── registry.ts
│   │   └── equipment.ts
│   ├── weapons/
│   ├── armors/
│   ├── equipment/
│   └── storage/
├── game/
├── ui/
│   ├── journal.ts
│   ├── notebook.ts
│   └── enemy-lore.ts
├── main.ts
└── style.css
```

| Module | Responsabilité |
|---|---|
| `domain/shared` | Types, bonus `flat`/`percent`, calcul des stats, registre et instances d’équipement |
| `domain/combat` | Formules pures, résolution des rounds, rencontres et scénarios test |
| `domain/progression` | Structure des étages, difficulté croissante, calibration des boss, orchestration `runFloor`, bilan de run et scénarios de démo |
| `domain/weapons` | Recherche et calcul des armes |
| `domain/armors` | Emplacements canoniques et valeur d’armure |
| `domain/equipment` | Sertissage, retrait des gemmes, enchantements et stocks |
| `domain/storage` | Contenants spécialisés et capacité en emplacements |
| `armor` | Labels français optionnels des emplacements |
| `game` | Orchestration future des runs |
| `ui` | Rejeu du journal, reconstruction des PV, carnet textuel et lore séparés du moteur |

Les modules métier sont en TypeScript pur, sans Three.js ni DOM. Les identifiants techniques sont stables et en anglais ; les noms affichés et descriptions restent en français.

`src/ui/journal.ts` est également pur : il reconstruit les PV du joueur et de l’ennemi après chaque événement, y compris les soins entre les combats. `src/domain/progression/run-journal.ts` transforme un `FloorRunResult` en page de carnet : totaux des deux côtés, rounds, PV finaux, évaluation du build et progression EXP. `src/domain/progression/run-scenario.ts` isole les builds de référence et la préparation des étages successifs utilisés par la démo.

`src/ui/notebook.ts` rend une page HTML en échappant les textes dynamiques. `src/ui/enemy-lore.ts` contient uniquement des noms, citations et textes de lore remplaçables ; aucun portrait, dessin ou SVG n’est créé pour le moment. `src/main.ts` isole le DOM, les contrôles, la conservation des pages pendant la run et le minuteur de rejeu. Pour du direct interactif, une petite API de simulation pas à pas restera nécessaire ; la démonstration actuelle rejoue le résultat complet de `runFloor`.

## Modèle commun

`src/domain/shared/types.ts` définit :

- les équipements, gemmes et enchantements ;
- les bonus avec une unité `flat` ou `percent` ;
- les effets spéciaux distincts des stats ;
- les raretés, couleurs et catégories de stockage ;
- les métadonnées de prix, déblocage, étage minimum et `storageSize` ;
- `DamageType` (`melee`, `ranged`, `magic`) et `WeaponDefinition` avec `baseDamage` obligatoire.

`CORE_STAT_IDS` est la référence pour les nouveaux contenus. `LEGACY_STAT_IDS` est réservé aux migrations, dont `attack_power` qui n’est plus utilisé dans les contenus ou les calculs.

Les bonus génériques utilisent `damage_bonus`. Les bonus spécifiques utilisent `melee_damage`, `ranged_damage` et `spell_power`. `getEffectiveStat` applique les pourcentages au score plat.

`src/domain/shared/registry.ts` valide les identifiants uniques, les sockets, les `baseDamage`/`damageType` des armes et la `storageSize` entière positive de chaque contenu.

## Combat

`src/domain/combat/combat.ts` centralise les formules avec `DEFAULT_COMBAT_COEFFICIENTS` remplaçable :

- 0,5 dégât par point de Force en mêlée, d’Agilité à distance et d’Intelligence en magie ;
- critique basée sur l’Agilité et le multiplicateur basé sur la Force ;
- `min(10 000, 30 + min(Endurance, 100) × 5 + max(0, Endurance - 100) × 20)` PV ;
- régénération, soins et boucliers augmentés par l’Esprit ;
- mitigation `défense / (défense + K)`, avec `K = 100` et pénétration soustraite avant calcul.

`calculateDamage` expose les dégâts bruts, la critique moyenne et les dégâts moyens par round. **Aucune progression naturelle n’est appliquée** : seuls l’équipement et l’optimisation modifient les valeurs.

`getHasteAttackProfile` calcule la Hâte effective avec `score plat × (1 + bonus %)`. Les paliers **20 / 50 / 100 / 200** accordent chacun une attaque bonus par round, avec un maximum de **+4 attaques**.

`engine.ts` utilise ces formules sans les dupliquer. `getLoadoutStats` fusionne les stats de base et celles de toutes les instances d’équipement ; la première arme détermine les dégâts de base et leur type. `runCombat` alterne joueur puis ennemi, arrête les actions dès qu’un combattant atteint 0 PV et retourne des événements immuables. Les dégâts mitigés sont arrondis avec un minimum de 1. Le RNG et les coefficients sont injectables.

`runEncounter` parcourt une liste non vide d’ennemis combattus séquentiellement, jamais simultanément : chaque combat ne contient que le joueur et son adversaire actif, et le suivant attend la mort du précédent. Le nombre de combats est variable ; le scénario de référence en contient trois. Le moteur conserve les PV du joueur et s’arrête sur une défaite. `scenario.ts` calibre trois ennemis hors `CONTENT_REGISTRY` à partir du DPS moyen de `lame-rouillee` avec `force-endurance` : 5,145 DPS et 15/19/23 PV. L’interface d’animation consommera les événements ultérieurement ; elle ne fait pas partie du moteur pur.

## Étages

`domain/progression/floors.ts` reste un module pur séparé du moteur de rounds. `createFloor` produit les combats définis par ses profils puis un boss à partir d’un build optimisé de référence. Trois profils sont fournis par défaut, avec des cibles de 2/3/4 rounds, mais une liste personnalisée de taille variable peut être injectée. `descendFloor` accepte l’ajout de combats, refuse leur retrait et vérifie que les PV et dégâts des combats, ainsi que les PV, dégâts et DPS requis du boss, augmentent strictement. Les combats ajoutés sont comparés au dernier combat de l’étage précédent.

Le boss utilise `DEFAULT_FLOOR_BALANCE` : ratio DPS de référence/requis de **1,05**, limite de **10 rounds**, armure de **30** et objectif de **95 % des PV du joueur absorbés** avant sa mort. `getBossRequiredDps` expose `PV / roundLimit`. `evaluateBossCheck` calcule le DPS moyen après mitigation, les rounds nécessaires et les PV restants ; il exige à la fois le DPS et la survie, en évaluant le boss isolément.

`run-floor.ts` assure l’adaptation au moteur et l’enchaînement des combats puis du boss, avec conservation des PV, soins optionnels et défaite structurée à la limite du boss. Contrairement au stat check isolé, il conserve l’attrition des combats précédents. Le résultat et les `AttackEvent` sont publiés sans DOM ni Three.js ; l’interface reste un module séparé, tout comme les récompenses et le record persistant.

### Carnet de run

La démo conserve en mémoire une page par étage clos. Une page est créée seulement après la fin du rejeu ; la rejouer ne la duplique pas. Les pages restent disponibles pendant toute la run et la navigation précédente/suivante ne relance pas les combats. Une nouvelle run efface volontairement cet état, tandis que l’étage suivant conserve les pages et la progression.

La démo commence à `level = 1` et `xp = 10`. `XP_PER_ENEMY = 10` et `XP_PER_LEVEL = 30` : les victoires de l’étage 1 donnent 40 EXP et produisent `lvl. 1 → 2`, `exp 10/30 → 20/30`. Le carnet affiche aussi les attaques, dégâts bruts/appliqués, critiques, dégâts subis/réduits et un bilan texte pour le joueur et les ennemis. Les citations et le lore sont des contenus texte dans `src/ui/enemy-lore.ts` ; les portraits et dessins sont explicitement hors du périmètre actuel.

## Contenus

| Domaine | Quantité | Emplacement |
|---|---:|---|
| Armes | 20 | `src/data/weapons.ts` |
| Armures | 20 | `src/data/armors.ts` |
| Gemmes | 20 | `src/data/gems.ts` |
| Enchantements | 20 | `src/data/enchantments.ts` |

Le registre `CONTENT_REGISTRY` contient **80 identifiants uniques**. Les armes communes ont une `baseDamage` entre 1 et 3. Les armures portent de l’armure et de l’Endurance. Les contenants de `src/data/storages.ts` sont exportés séparément et n’entrent pas dans ce registre.

## Branches de travail

| Branche | Périmètre | Issues |
|---|---|---|
| `vibe/combat-0d0f92` | Moteur de rencontres fusionné via #22 | #6 |
| `vibe/etages-0d0f92` | Structure des étages fusionnée via #23 | #11 |
| `vibe/runfloor-0d0f92` | Orchestrateur `runFloor` fusionné via #25 | #6, #11 |
| `vibe/ui-journal-0d0f92` | Rejeu du journal, carnet textuel de run et navigation entre étages | #6, #11 |
| `vibe/inventaire-0d0f92` | Interface et persistance de l’inventaire | #3 |
| `vibe/equipement-0d0f92` | Interface d’équipement et effets en combat | #5, #7, #8 |

Les branches de talents et d’UI générale seront créées lorsque leur travail commencera. Les issues GitHub suivent les statuts fonctionnels ; `main` suit le code intégré.

## Vérification

```bash
npm test
npm run build
```

Le workflow `.github/workflows/ci.yml` reproduit ces validations avec Node.js 22 sur chaque PR vers `main` et sur chaque push dans `main`, après `npm ci`.

Les **105 tests sur 19 fichiers** couvrent les formules, les paliers et plafonds, l’agrégation des stats, les modifications d’équipement, le stockage, les labels, les 80 contenus, le moteur de rounds et la progression. Les scénarios vérifient les ennemis à 0 PV, la conservation des PV du joueur, les critiques reproductibles, l’arrêt sur défaite, les rencontres de 2 à 4 adversaires, un étage à 5 combats, l’orchestrateur `runFloor`, la limite de rounds du boss, l’attrition, les stat checks des boss, la reconstruction des PV pendant le rejeu, l’EXP et les totaux du carnet, la progression des étages de démo et l’échappement du HTML. Le réservoir optimisé de contenus permet notamment d’atteindre le plafond de 10 000 PV.
