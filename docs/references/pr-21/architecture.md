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
│   │   └── combat.ts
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
└── ui/
```

| Module | Responsabilité |
|---|---|
| `domain/shared` | Types, bonus `flat`/`percent`, calcul des stats, registre et instances d’équipement |
| `domain/combat` | Formules pures de dégâts, critique, mitigation, PV et Esprit |
| `domain/weapons` | Recherche et calcul des armes |
| `domain/armors` | Emplacements canoniques et valeur d’armure |
| `domain/equipment` | Sertissage, retrait des gemmes, enchantements et stocks |
| `domain/storage` | Contenants spécialisés et capacité en emplacements |
| `armor` | Labels français optionnels des emplacements |
| `game` | Orchestration future des runs |
| `ui` | Interfaces futures, séparées du moteur |

Les modules métier sont en TypeScript pur, sans Three.js ni DOM. Les identifiants techniques sont stables et en anglais ; les noms affichés et descriptions restent en français.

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
- `min(10 000, 100 + Endurance effective × 20)` PV ;
- régénération, soins et boucliers augmentés par l’Esprit ;
- mitigation `défense / (défense + K)`, avec `K = 100` et pénétration soustraite avant calcul.

`calculateDamage` expose les dégâts bruts, la critique moyenne et les dégâts moyens par round. **Aucune progression naturelle n’est appliquée** : seuls l’équipement et l’optimisation modifient les valeurs.

`getHasteAttackProfile` calcule la Hâte effective avec `score plat × (1 + bonus %)`. Les paliers **20 / 50 / 100 / 200** accordent chacun une attaque bonus par round, avec un maximum de **+4 attaques**.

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
| `vibe/combat-0d0f92` | Rounds déterministes et journal | #6 |
| `vibe/inventaire-0d0f92` | Interface et persistance de l’inventaire | #3 |
| `vibe/equipement-0d0f92` | Interface d’équipement et effets en combat | #5, #7, #8 |
| `vibe/talents-sorts-0d0f92` | Arbre de talents, sorts actifs et respec | #9 |

Les branches de progression et d’UI générale seront créées lorsque leur travail commencera. Les issues GitHub suivent les statuts fonctionnels ; `main` suit le code intégré.

## Vérification

```bash
npm test
npm run build
```

Les tests couvrent les formules, les paliers et plafonds, les modifications d’équipement, le stockage, les labels et les 80 contenus. Le réservoir optimisé de contenus permet notamment d’atteindre le plafond de 10 000 PV.
