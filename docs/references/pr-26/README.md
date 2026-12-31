# Opti Core

Prototype de roguelite en cell shading où chaque run est un problème d’optimisation : équipement, gemmes, enchantements, talents et sorts doivent être combinés avec des ressources limitées pour survivre à des étages de difficulté croissante.

## Stack

- TypeScript
- Vite
- Three.js
- Vitest

## Commandes

```bash
npm install
npm run dev
npm test
npm run build
```

La CI GitHub Actions (`.github/workflows/ci.yml`) exécute `npm ci`, `npm test` et `npm run build` sur chaque PR ciblant `main`, puis sur chaque push dans `main`.

## Objectif du prototype

Construire une boucle jouable complète : préparer son build, lancer un combat automatique, obtenir des récompenses selon le résultat, débloquer de nouvelles possibilités et repousser son record d’étage.

## Architecture

Le socle commun est défini dans `src/domain/shared` : types d’équipements, gemmes et enchantements, bonus `flat` ou `percent`, calcul des stats et registre avec identifiants uniques. Le dossier `src/data` contient **20 armes, 20 armures, 20 gemmes et 20 enchantements**, soit 80 définitions uniques.

Les modifications d’équipement sont isolées dans `src/domain/equipment`, tandis que les emplacements d’armure et le stockage restent des modules séparés. La [structure du projet](docs/architecture.md) détaille ces responsabilités.

## Combat et stats dérivées

Le module pur `src/domain/combat/combat.ts` centralise les formules avec des coefficients remplaçables dans `DEFAULT_COMBAT_COEFFICIENTS` :

- mêlée : `baseDamage + Force × 0,5` ; distance : `baseDamage + Agilité × 0,5` ; magie : `baseDamage + Intelligence × 0,5` ;
- bonus génériques `damage_bonus` et bonus du type (`melee_damage`, `ranged_damage` ou `spell_power`) en valeur plate et en pourcentage ;
- critique : 5 % de base, +0,5 % par Agilité et +0,1 % par point de `critical_strike_rating` ; multiplicateur de ×1,5, +1 % par Force ;
- PV : `min(10 000, 30 + min(Endurance, 100) × 5 + max(0, Endurance - 100) × 20)` ;
- Esprit : +0,5 régénération par point, +1 % de soins et +1 % de bouclier par point, en plus de `mana_per_5_seconds` ;
- mitigation : `défense / (défense + K)`, avec `K = 100` et pénétration soustraite avant le calcul.

`calculateDamage` expose les dégâts bruts, la critique moyenne et les dégâts moyens par round en tenant compte des attaques accordées par la Hâte. `applyMitigation`, `calculateMaxHealth` et `calculateSpiritBonuses` sont des fonctions pures séparées. **Aucune progression naturelle n’est appliquée** : seuls les équipements et leurs optimisations modifient ces valeurs.

Les 20 armes possèdent maintenant `baseDamage` et `damageType`. Les armures portent de l’armure et de l’Endurance, et les bonus des 80 contenus ont été migrés : `attack_power` est conservé uniquement comme ID legacy et n’est plus utilisé.

## Hâte et attaques par round

La stat `haste_rating` utilise une Hâte effective calculée avec `score plat × (1 + bonus %)`. Dans le combat au tour par tour, chaque palier franchi accorde une attaque supplémentaire par round :

| Hâte effective | Attaques bonus | Total avec une attaque de base |
|---:|---:|---:|
| 0 à <20 | +0 | 1 |
| 20 à <50 | +1 | 2 |
| 50 à <100 | +2 | 3 |
| 100 à <200 | +3 | 4 |
| 200 ou plus | +4 | 5 |

Le bonus est plafonné à **+4 attaques** à partir de 200. `getHasteAttackProfile` expose la Hâte effective, les attaques de base, bonus et totales, ainsi que le prochain palier pour l’interface.

## Moteur de rounds et rencontres

`src/domain/combat/engine.ts` résout les combats sans DOM ni Three.js. `createPlayerCombatant` additionne les stats de base, les équipements, les gemmes et les enchantements avec `getLoadoutStats`. La première arme du build fournit `baseDamage` et `damageType` ; tous les équipements contribuent à leurs stats. Des bonus externes, comme de futurs talents, peuvent être fournis dans `baseStats`.

`runCombat` fait jouer le joueur en premier, applique les attaques de Hâte, les critiques et la mitigation, puis fait jouer l’ennemi si celui-ci est encore vivant. Chaque attaque arrondit ses dégâts mitigés avec `max(1, Math.round(dégâts))`. Le combat s’arrête immédiatement à **0 PV**, avec une limite de 100 rounds par défaut. Les états sont immuables et chaque attaque produit un événement ordonné contenant le round, le combat, l’attaque, les dégâts et les PV restants. Le générateur aléatoire est injectable pour reproduire les critiques.

`runEncounter` accepte une **liste non vide d’adversaires, combattus un par un** : le suivant ne commence qu’après la mort du précédent, et un seul ennemi participe à chaque combat. Le scénario de référence en utilise trois, mais le moteur accepte aussi les rencontres plus courtes ou plus longues. Les PV du joueur sont conservés entre les combats, avec un soin optionnel plafonné aux PV maximum, et une défaite arrête immédiatement la rencontre.

`src/domain/combat/scenario.ts` définit un build test avec `lame-rouillee` et une gemme `force-endurance` : 8 Force, 6 Endurance, **60 PV** et **5,145 dégâts moyens par round**. Les trois ennemis test ont ainsi **15, 19 et 23 PV**, calculés depuis ce DPS pour viser trois rounds. Sans critique, les arrondis produisent réellement **3, 4 et 5 rounds**, et le joueur passe de **60 à 56, 47 puis 31 PV**. Ces adversaires restent hors des 80 contenus du registre. Les événements alimentent le rejeu et le carnet de l’interface ; les effets spéciaux non statistiques ne sont pas encore implémentés.

## Étages et stat check du boss

`src/domain/progression/floors.ts` définit un étage comme **3 combats suivis d’un boss par défaut**. `createFloor` accepte aussi des profils personnalisés avec un nombre variable de combats. Les profils par défaut ont des cibles de 2, 3 puis 4 rounds, avec des PV, dégâts et armures strictement croissants. La profondeur applique une croissance de ×1,5 aux combats normaux. `descendFloor` permet d’ajouter des combats, mais refuse d’en retirer ou de générer un étage dont les combats et le boss ne sont pas strictement plus difficiles. Un test couvre notamment un étage à **5 combats**.

Le boss est calibré à partir d’un build optimisé de référence : sa limite est de 10 rounds, son DPS requis est `PV / 10`, et le DPS moyen du build après mitigation doit lui laisser environ **5 % de marge**. La calibration vise également **5 % de PV restants** après les attaques moyennes du boss. `evaluateBossCheck` expose le DPS possible, le DPS requis, leur ratio, les rounds nécessaires, les PV restants et les validations de DPS et de survie.

Sur l’étage 1 test, le boss a **77 PV** et exige **7,7 DPS** : le build optimisé atteint **7,998 DPS** (+3,9 % arrondi) et termine avec **8,5 PV sur 170**. Les builds de base et insuffisamment optimisés échouent. À l’étage 2, le boss exige **12,1 DPS** : le nouveau build optimisé passe de justesse avec **22,25 PV sur 445**, tandis que le build de l’étage 1 échoue. Ces calculs utilisent les dégâts moyens, critiques et Hâte incluses, et évaluent le boss isolément sans simuler l’attrition des combats précédents.

### Orchestrateur d’étage

`src/domain/progression/run-floor.ts` réutilise le snapshot complet du build et enchaîne `floor.combats`, puis `floor.boss`, via `runCombat`. Il conserve les PV du joueur, applique les soins optionnels entre les combats, arrête la séquence sur défaite et transforme le dépassement du `roundLimit` du boss en défaite structurée. `FloorRunResult` expose la profondeur, le statut, les combats, l’état final du joueur et tous les événements.

Contrairement à `evaluateBossCheck`, `runFloor` conserve l’attrition des combats précédents : l’équilibrage d’un étage complet doit donc tenir compte des PV déjà perdus avant le boss.

### Rejeu et carnet de run dans l’interface

`npm run dev` lance une démonstration HTML/TypeScript qui exécute `runFloor` puis rejoue son journal. Le champ de soins accepte `0` pour conserver l’attrition ou `1000` pour restaurer les PV entre les combats et observer une victoire de démonstration. L’écran propose le lancement, la pause, la reprise et le rejeu, avec les PV et les actions chronologiques.

Après la fin du rejeu, **Clore dans le carnet** ajoute une page texte pour l’étage. Le carnet conserve les pages pendant toute la run et permet de les feuilleter avec **Page précédente / Page suivante**. **Étage suivant** devient disponible après une victoire close ; **Nouvelle run** réinitialise les pages, le niveau et l’EXP. La progression de démonstration commence au niveau 1 avec 10/30 EXP : chaque ennemi vaincu donne 10 EXP et chaque niveau demande 30 EXP. Ainsi, les quatre victoires de l’étage 1 font passer de `lvl. 1 → 2` et de `exp 10/30 → 20/30`.

Chaque page contient les PV finaux, les rounds, les attaques, les dégâts bruts et appliqués, les critiques, les dégâts subis et réduits pour le joueur et les ennemis, ainsi qu’un bilan d’optimisation et une citation de lore. Conformément au choix actuel du prototype, il n’y a **aucun portrait, dessin ou SVG** : les noms, citations et lore sont des contenus texte remplaçables dans `src/ui/enemy-lore.ts`.

`src/domain/progression/run-journal.ts` agrège les événements et calcule la progression sans DOM. `src/domain/progression/run-scenario.ts` prépare les builds et étages successifs de la démo. `src/ui/journal.ts` reconstruit les PV après chaque `AttackEvent`, tandis que `src/ui/notebook.ts` produit le HTML échappé du carnet. `src/main.ts` gère le DOM, les contrôles et le minuteur. Cette interface rejoue toujours le résultat complet ; une **petite API de simulation pas à pas** reste à ajouter pour du direct interactif. Aucun Three.js n’est utilisé dans cette démonstration.

## Modifications d’équipement

Le module pur `src/domain/equipment/modifications.ts` réutilise les `EquipmentInstance` et les contenus de `src/data`. Il permet de sertir ou retirer des gemmes sur les armes et armures, d’appliquer ou retirer un enchantement compatible et de gérer des stocks limités. Chaque opération retourne une nouvelle instance sans muter la précédente.

Le calcul des bonus reste centralisé dans `src/domain/shared/equipment.ts`, y compris `all_stats` et les unités `flat` ou `percent`. Les effets spéciaux restent des définitions de contenu et ne sont pas encore appliqués au combat. L’interface graphique et l’inventaire général restent des modules séparés.

## Stockage spécialisé

Le module pur `src/domain/storage/storage.ts` réutilise `StorageCategory` et `STORAGE_CATEGORIES` depuis `src/domain/shared/types`. Les quatre contenants sont définis dans `src/data/storages.ts` et exportés par `src/data/index.ts`, sans entrer dans `ALL_CONTENT` ni `CONTENT_REGISTRY` : le **Râtelier d’armes**, le **Coffre d’armures**, la **Bibliothèque de parchemins** et le **Sac de gemmes**.

Chaque contenant accepte uniquement sa catégorie et possède une capacité initiale de **10 emplacements**, modifiable dans les définitions. Chaque contenu possède une `storageSize` entière positive : les armes à une main occupent 2 emplacements, les armes à deux mains et à distance 3, les plastrons et jambières 3, les casques et épaulières 2, les autres armures 1, et les gemmes comme les enchantements 1 par défaut. `toStoredItem` convertit ces définitions en objets stockables.

L’ajout consomme **taille × quantité** emplacements et le retrait les libère. Les fonctions refusent tout dépassement et toute taille invalide. Une gemme exceptionnelle peut ainsi occuper 2 emplacements, sans qu’aucune ne soit encore ajoutée aux contenus de base. L’interface et la persistance entre les étages restent à implémenter dans le suivi de l’issue #3.
