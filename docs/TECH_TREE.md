# Tech Tree — équipement et contenants

Document de conception et de suivi d’implémentation propre au projet Godot. Il complète les Tech Trees de référence des PR TypeScript sans modifier leurs copies sources.

## Règles fonctionnelles confirmées

Les armes, armures, gemmes et enchantements ne sont pas quatre variantes d’un même objet générique. Chaque exemplaire est suivi comme une **instance distincte**, avec son propre état et son propre système, même lorsque deux exemplaires partagent la même définition.

| Élément | Occupation d’espace | Déplacement et retrait | Contenant spécialisé |
|---|---|---|---|
| **Arme** | Occupe sa `storage_size` | Retrait et déplacement interdits dans le domaine de stockage | `ratelier-armes` |
| **Armure** | Occupe sa `storage_size` | Retrait et déplacement interdits dans le domaine de stockage | `coffre-armures` |
| **Gemme** | Occupe sa `storage_size` | Retrait sans destruction ; la même instance retourne au sac et peut être réutilisée | `sac-gemmes` |
| **Enchantement** | Occupe sa `storage_size` | Retrait destructeur ; l’instance ne retourne pas dans la bibliothèque | `bibliotheque-parchemins` |

Un retrait de gemme ne doit ni la dupliquer ni la perdre. Un retrait d’enchantement est une action destructive et devra demander une confirmation dans l’interface.

## Contenants et capacité

Les quatre contenants sont définis dans `data/storages.json`, avec une capacité initiale de **10** chacun.

| Contenant | Catégorie acceptée | Taille actuellement définie |
|---|---|---|
| Râtelier d’armes — `ratelier-armes` | `weapon` | 2 pour une arme à une main, 3 pour une arme à deux mains |
| Coffre d’armures — `coffre-armures` | `armor` | De 1 à 3 selon l’armure |
| Sac de gemmes — `sac-gemmes` | `gem` | 1 pour les 20 gemmes actuelles |
| Bibliothèque de parchemins — `bibliotheque-parchemins` | `enchantment` | 1 pour les 20 enchantements actuels |

`Storage.get_used_capacity` additionne la `storage_size` de chaque entrée. Les ajouts groupés sont refusés : chaque entrée représente une instance avec une quantité de 1. Les catégories étrangères, les doublons d’`instance_id` et les dépassements de capacité sont refusés sans modifier le contenant initial.

## Domaine implémenté

- `scripts/domain/shared/instances.gd` génère des identifiants uniques et conserve les identifiants explicites destinés à une future persistance.
- `Equipment.create_equipment_instance` expose un `instance_id`. Les builds de combat et d’étage créent aussi des instances pour leurs gemmes et enchantements, sans changer les calculs de stats.
- `Storage.add_to_storage` stocke une entrée par instance au lieu de grouper les définitions par quantité.
- `Storage.take_from_storage` et `Storage.remove_from_storage` refusent les armes et armures, ce qui empêche de contourner l’interdiction de déplacement.
- `Storage.move_to_storage` transfère atomiquement une gemme entre deux sacs. Les autres catégories sont refusées et une destination pleine laisse la source inchangée.
- `Modifications.socket_gem` retire la même instance du sac pour l’installer dans un socket.
- `Modifications.unsocket_gem` restitue cette instance au sac sans la recréer. Si le sac est plein, la gemme reste sertie.
- `Modifications.apply_enchantment` transfère l’instance depuis la bibliothèque vers un équipement compatible.
- `Modifications.remove_enchantment` libère l’équipement, retourne `destroyed_instance_id` et laisse la bibliothèque inchangée : aucun stock ni aucune capacité n’est restauré.
- `Inventory.create` réunit les quatre contenants et les équipements dans un état de run commun.
- `Inventory.validate` contrôle les catégories, les quantités, les capacités et l’unicité des identifiants dans les contenants, les équipements, les sockets et les enchantements.
- `Inventory.add_item` route chaque instance vers son contenant et refuse un doublon dans tout l’inventaire.
- `Inventory.socket_gem`, `unsocket_gem`, `apply_enchantment` et `remove_enchantment` coordonnent l’équipement et le contenant concerné, puis valident le nouvel état complet.
- `Inventory.find_location` indique si une instance est stockée, équipée, sertie ou enchantée.

Les opérations dupliquent les états au lieu de modifier leurs entrées. Un échec de validation ou de capacité ne perd donc aucun objet.

## Travail restant

| Domaine | Reste à construire |
|---|---|
| Interface d’équipement | Sélecteurs, sockets, interdiction de déplacement dans l’UI et confirmation avant destruction |
| Interface des contenants | Quatre vues avec capacité utilisée et restante |
| Inventaire agrégé | Brancher l’interface sur `Inventory` et conserver la validation globale dans tous les parcours UI |
| Persistance | Sérialisation des `instance_id` et des états stocké/équipé entre les étages |

Le domaine ne prétend pas encore fournir ces interfaces ni une sauvegarde complète. Les identifiants explicites sont prévus pour permettre cette persistance sans régénérer l’identité des objets.

## Vérifications du domaine

- **371 vérifications GDScript dans 15 suites** avec `tests/run_tests.gd`.
- `tests/domain/shared/equipment.test.gd` couvre l’unicité et les identifiants explicites.
- `tests/domain/storage/storage.test.gd` couvre les instances distinctes, les capacités, les catégories, les doublons, l’immobilité et l’atomicité des transferts.
- `tests/domain/storage/inventory.test.gd` couvre la coordination des quatre contenants, la localisation et l’unicité globale, les transferts agrégés et les échecs sans mutation.
- `tests/domain/equipment/modifications.test.gd` couvre le sertissage, la restitution de la même gemme, un sac plein, les incompatibilités et la destruction des enchantements.
- Les suites de combat, d’équipement et de progression existantes restent incluses dans les 371 contrôles.
- **9 contrôles** du smoke test de l’interface et démarrage headless de la scène principale réussis.
