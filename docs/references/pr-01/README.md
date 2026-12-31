# Opti Core

Prototype jouable de roguelite d’optimisation en cell shading. Le joueur prépare un build avec des ressources limitées, lance un combat automatique, choisit ses récompenses et tente de franchir des étages de difficulté croissante.

## Lancer le projet

```bash
npm install
npm run dev
```

Vite affiche ensuite l’adresse locale du jeu. Aucun asset externe n’est nécessaire : l’arène, les personnages, les contours toon et les effets sont générés avec Three.js.

## Boucle de jeu

1. **Optimiser** les trois emplacements d’équipement, les sockets de gemmes et les enchantements.
2. **Dépenser** les points de talents et l’essence, apprendre des sorts et organiser une rotation de trois sorts maximum.
3. **Lancer le combat** : le Core utilise automatiquement le premier sort disponible selon l’ordre de priorité.
4. **Choisir une récompense** après chaque victoire, puis affronter l’étage suivant. Un boss apparaît tous les cinq étages.
5. **Débloquer le Nexus** avec des fragments persistants. Les victoires en rapportent, et une défaite laisse aussi un fragment de consolation.

Les gemmes et enchantements ne produisent leurs bonus que sur les objets équipés. Le marché et les butins sont aléatoires : une optimisation parfaite demande donc d’adapter son build aux ressources effectivement trouvées.

## Progression sauvegardée

Seule la progression permanente du Nexus est sauvegardée dans le `localStorage` du navigateur : fragments, record, statistiques et contenus débloqués. Les runs elles-mêmes ne sont pas sauvegardées.

## Vérifications

```bash
npm test
npm run build
npm audit --audit-level=moderate
```

## Stack

- TypeScript strict
- Vite
- Three.js avec `MeshToonMaterial` et contours inversés
- Vitest pour le moteur de jeu

## Limites du prototype

Un ennemi est affronté par étage et les combats sont automatiques. L’accent est mis sur la préparation du build, les synergies et la progression plutôt que sur le contrôle direct du personnage.
