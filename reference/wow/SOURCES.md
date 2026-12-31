# Sources WoW — WotLK Classic

## Fichiers

- `wotlk-classic-gems.json` : référence normalisée de 497 gemmes.
- `wotlk-classic-gems.csv` : vue tabulaire de la même référence.

## Sources publiques

- [nexus-devs/wow-classic-items](https://github.com/nexus-devs/wow-classic-items) : catalogue structuré des objets, classes, tooltips, recettes et matériaux. Le dépôt indique une licence MIT.
- [Napalmsteak/WoW-Classic-Item-Caches](https://github.com/Napalmsteak/WoW-Classic-Item-Caches) : cache WotLK utilisé pour isoler la version du jeu et recouper les sources d’obtention.
- [Wowhead — gemmes WotLK](https://www.wowhead.com/wotlk/items/gems) : référence de consultation et URLs des fiches.

La lecture automatisée directe de Wowhead a été refusée par le site. L’extraction utilise donc les jeux de données publics ci-dessus, sans contourner ce blocage.

## Normalisation

La référence contient 497 identifiants uniques : 480 gemmes taillées, 16 gemmes brutes et 1 gemme spéciale. Les stats simples sont structurées ; les effets complexes conservent leur libellé d’origine. Les recettes, matériaux, conditions et sources sont recoupés avec les catalogues publics.

Les données de travail dans `src/data/` sont des sélections dérivées de cette référence. Elles ne constituent pas une copie complète de World of Warcraft et ne sont pas encore le contenu final original d’Opti Core.

World of Warcraft et les noms associés appartiennent à Blizzard Entertainment. Avant une diffusion commerciale ou une redistribution étendue, il faudra vérifier les licences des sources et les droits applicables aux contenus repris.
