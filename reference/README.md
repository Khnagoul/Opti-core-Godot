# Bases de référence récupérées

Ces fichiers proviennent de l’ancienne PR TypeScript #2, fermée sans fusion. Ils sont conservés pour la conception future et **ne sont pas chargés par `data/content.gd`**.

## `wow/`

- `wotlk-classic-gems.json` : référence normalisée de **497 gemmes**.
- `wotlk-classic-gems.csv` : vue tabulaire de la même référence.
- `SOURCES.md` : sources publiques, méthode de normalisation et avertissements de licence.

## `data/`

- `gems.json` : sélection de **20 gemmes de travail**.
- `stats.json` : **23 statistiques** extraites de la référence.
- `equipment.json` : **23 emplacements et 46 équipements**.
- `talents.json` : base volontairement vide et champs à définir.
- `README.md` : description des schémas et limites.

Ces données utilisent leurs propres schémas et noms de clés. Elles ne doivent pas être mélangées avec les 80 définitions originales d’Opti Core sans une étape explicite de mapping et de validation. World of Warcraft et les noms associés appartiennent à Blizzard Entertainment ; les licences et droits de redistribution doivent être vérifiés avant une diffusion commerciale ou étendue.
