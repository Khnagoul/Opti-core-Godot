# Tech Tree — équipement et contenants

Document de conception propre au projet Godot. Il complète les Tech Trees de référence des PR TypeScript sans modifier leurs copies sources.

## Règles fonctionnelles confirmées

Les armes, armures, gemmes et enchantements ne sont pas quatre variantes d’un même objet générique. Chaque exemplaire doit être suivi comme une **instance distincte**, avec son propre état et son propre système, même lorsque deux exemplaires partagent la même définition.

| Élément | Occupation d’espace | Déplacement et retrait | Contenant spécialisé |
|---|---|---|---|
| **Arme** | Occupe sa `storage_size` | Ne peut pas être déplacée | `ratelier-armes` |
| **Armure** | Occupe sa `storage_size` | Ne peut pas être déplacée | `coffre-armures` |
| **Gemme** | Occupe sa `storage_size` | Peut être retirée **sans être détruite** ; la même instance doit pouvoir être récupérée et réutilisée | `sac-gemmes` |
| **Enchantement** | Occupe sa `storage_size` | Peut être retiré, mais **l’instance est détruite** par le retrait et ne retourne pas dans son contenant | `bibliotheque-parchemins` |

Ces règles sont des critères d’acceptation pour la future interface d’équipement. Un retrait de gemme ne doit ni la dupliquer ni la perdre. Un retrait d’enchantement doit être présenté comme une action destructive.

## Contenants déjà définis

Le socle Godot contient déjà quatre définitions de contenants dans `data/storages.json`, avec une capacité initiale de **10** chacune.

| Contenant | Catégorie acceptée | Taille actuellement définie |
|---|---|---|
| Râtelier d’armes — `ratelier-armes` | `weapon` | 2 pour une arme à une main, 3 pour une arme à deux mains |
| Coffre d’armures — `coffre-armures` | `armor` | De 1 à 3 selon l’armure |
| Sac de gemmes — `sac-gemmes` | `gem` | 1 pour les 20 gemmes actuelles |
| Bibliothèque de parchemins — `bibliotheque-parchemins` | `enchantment` | 1 pour les 20 enchantements actuels |

La capacité utilisée d’un contenant est calculée avec `storage_size × quantité`. Les gemmes et les enchantements prennent donc bien de la place, comme les armes et les armures. Le refus d’une catégorie étrangère et le refus d’un dépassement de capacité doivent être conservés.

## Liaison équipement ↔ contenants à implémenter

Cette section décrit la **cible proposée**, pas un comportement déjà terminé.

1. **Instance unique** : chaque exemplaire possède un identifiant d’instance distinct de l’identifiant de sa définition. Le stockage ne doit pas confondre deux exemplaires sous une simple quantité groupée.
2. **Entrée dans un contenant** : une instance ne peut rejoindre que son contenant spécialisé, si sa catégorie et la capacité restante le permettent.
3. **Armes et armures** : aucun déplacement libre ne doit être proposé. Leur présence et leur `storage_size` doivent rester comptabilisées selon leur état de stockage ou d’équipement.
4. **Sertissage d’une gemme** : la même instance quitte le sac de gemmes et occupe un socket. La capacité du sac et le socket doivent être mis à jour dans une seule opération.
5. **Retrait d’une gemme** : la même instance retourne au sac de gemmes si la capacité le permet. Elle n’est ni détruite ni recréée.
6. **Application d’un enchantement** : l’instance quitte la bibliothèque de parchemins et occupe l’emplacement d’enchantement de l’équipement compatible.
7. **Retrait d’un enchantement** : l’emplacement de l’équipement est libéré, mais l’instance est détruite. Elle ne retourne pas à la bibliothèque et ne rend pas de place dans celle-ci.
8. **Atomicité** : un transfert entre équipement et contenant ne doit jamais dupliquer ou perdre une instance, même lorsque la capacité est insuffisante.

L’état « stocké » et l’état « installé sur un équipement » devront rester explicites afin de savoir où la place de l’instance est comptabilisée.

## Écarts du code actuel à corriger

| État actuel | Écart avec les règles confirmées |
|---|---|
| `Storage.add_to_storage` groupe les entrées par identifiant de définition et quantité | Ne suffit pas à suivre chaque exemplaire comme une instance distincte |
| `socket_gem`, `unsocket_gem` et `apply_enchantment` utilisent un dictionnaire d’inventaire générique | Les transferts ne sont pas encore reliés aux quatre contenants spécialisés |
| `remove_enchantment` augmente le stock de l’enchantement retiré | Contredit la destruction obligatoire ; le stock ne doit pas être restauré |
| Aucun écran ne présente les quatre contenants et leurs jauges de capacité | L’interface d’équipement et de stockage reste à construire |

Ces constats décrivent le socle actuel ; ils ne remettent pas en cause les règles fonctionnelles ci-dessus.

## Ordre de construction proposé

1. **Domaine des instances** : identifiants uniques, destruction des enchantements et tests de non-duplication.
2. **Liaison aux contenants** : transferts atomiques, catégories spécialisées et capacité pour les quatre familles.
3. **Interface d’équipement** : armes, armures, gemmes et enchantements, avec interdiction de déplacement et confirmation avant destruction.
4. **Interface des contenants** : capacité utilisée et restante pour chaque famille.
5. **Persistance** : conservation des instances et de leurs états entre les étages.

## Critères de validation de la future implémentation

- Deux exemplaires de la même définition restent distinguables.
- Une arme ou une armure ne peut pas être déplacée par l’interface ou le domaine.
- Chaque famille occupe la place définie par sa `storage_size` dans le contenant approprié.
- Un contenant refuse une catégorie étrangère ou un dépassement de capacité.
- Le retrait d’une gemme restitue la même instance, une seule fois.
- Le retrait d’un enchantement le détruit et n’augmente jamais son stock.
- Aucun transfert échoué ne modifie l’équipement, le contenant ou les instances.
