# Bases de données d’Opti Core

Ces fichiers JSON sont les bases de travail du prototype. Ils sont volontairement séparés du code de rendu et peuvent être importés avec le support JSON déjà activé dans `tsconfig.json`.

| Fichier | Contenu | État |
| --- | --- | --- |
| `gems.json` | 20 gemmes de travail issues de WotLK Classic | Sélection initiale, pas le contenu final original |
| `stats.json` | 23 statistiques distinctes trouvées dans les 497 gemmes de référence | Extrait structuré |
| `equipment.json` | 23 emplacements et 46 équipements, avec un maximum de 2 pièces par emplacement | Échantillon, pas le catalogue complet |
| `talents.json` | 0 talent et une liste de champs à définir | En attente de ta réflexion |

## Gemmes

`gems.json` contient une sélection de 20 fiches pour commencer à comparer des builds. La référence complète de 497 gemmes est conservée dans `../../reference/wow/wotlk-classic-gems.json`, avec une version CSV.

Chaque fiche contient notamment :

- `itemId`, `name`, `slug`, `quality`, `itemLevel` et `phase` ;
- `color`, `kind` et `socket.matches` ;
- `stats`, avec une valeur et une unité `flat` ou `percent` ;
- `effects`, `requirements` et `notes` pour les cas complexes ;
- `crafting`, `acquisition` et `url`.

Les noms et les effets de la référence WoW sont en anglais. Les statistiques de travail ont aussi un `nameFr` dans `stats.json`.

## Statistiques

`stats.json` est dérivé exclusivement des stats structurées des 497 gemmes. Pour chaque stat, on trouve son identifiant stable, son nom WoW, son nom français, sa catégorie, ses unités, son nombre d’occurrences et des exemples de gemmes.

Les effets spéciaux comme les réductions de durée de contrôle ou les chances de proc ne sont pas transformés en fausses stats : ils restent dans les fiches de gemmes.

## Équipements

`equipment.json` contient deux tableaux :

- `slots` : les 23 emplacements trouvés dans les données WotLK, avec leur nombre de pièces de référence et les identifiants sélectionnés ;
- `items` : 46 fiches, avec au maximum deux pièces par emplacement, en privilégiant les phases 1 et 3.

Les fiches peuvent contenir `armor`, `block`, `weapon`, `stats`, `sockets`, `socketBonus`, `durability`, `classes`, `requirements`, `crafting` et `acquisition`. Les effets complexes et les lignes non reconnues sont conservés dans `effects` et `unparsedTooltipLines` au lieu d’être supprimés ou inventés. Les lignes de sets sont notamment à structurer plus tard.

## Talents

`talents.json` ne contient aucun talent pour le moment. `fieldsToDefine` liste les informations à décider ensemble : identifiant, nom, arbre, palier, rang maximum, prérequis, effets, coût de ressource et conditions de déblocage.

## Référence et limites

Les sources et la méthode d’extraction sont documentées dans `../../reference/wow/SOURCES.md`. Ces bases sont des données de travail pour le prototype, pas une reproduction complète de World of Warcraft.
