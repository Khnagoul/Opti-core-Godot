extends RefCounted

const Content = preload("res://data/content.gd")
const Types = preload("res://scripts/domain/shared/types.gd")
const Storage = preload("res://scripts/domain/storage/storage.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")
const Weapons = preload("res://scripts/domain/weapons/weapons.gd")
const InventoryTest = preload("res://tests/domain/storage/inventory.test.gd")

static func _item(instance_id: String, category: String, storage_size: int = 1, definition_id: String = "") -> Dictionary:
	var id: String = definition_id if not definition_id.is_empty() else instance_id
	return Instances.create({"id": id, "name": instance_id, "category": category, "storage_size": storage_size}, instance_id)

static func run(t) -> void:
	var definitions: Array = Content.storage_definitions()
	var registry: Dictionary = Content.content_registry()
	t.check(t.values(definitions, "name") == ["Râtelier d’armes", "Coffre d’armures", "Bibliothèque de parchemins", "Sac de gemmes"], "Noms des quatre contenants")
	t.check(t.values(definitions, "category") == Types.STORAGE_CATEGORIES, "Catégories communes des contenants")
	t.check(Content.all_content().size() == 80 and registry.size() == 80, "Contenants hors registre des 80 contenus")
	for definition in definitions:
		var storage: Dictionary = Storage.create_storage(definition)
		t.check(int(storage["capacity"]) == Content.default_storage_capacity() and storage["entries"].is_empty(), "Contenant initialisé : " + definition["id"])
		t.check(Storage.get_used_capacity(storage) == 0.0 and not registry.has(definition["id"]), "Capacité initiale et registre : " + definition["id"])
		var item: Dictionary = _item(str(definition["category"]) + "-instance", str(definition["category"]))
		var stored: Dictionary = Storage.add_to_storage(storage, item)
		t.check(Storage.get_stored_quantity(stored) == 1 and Storage.get_used_capacity(stored) == 1.0, "Catégorie acceptée : " + definition["category"])
		t.check(Storage.add_to_storage(stored, item).is_empty() and Storage.get_stored_quantity(stored) == 1, "Doublon d’instance refusé : " + definition["category"])
		var wrong_category: String = "gem" if definition["category"] != "gem" else "weapon"
		t.check(Storage.add_to_storage(storage, _item("wrong-category", wrong_category)).is_empty(), "Catégorie étrangère refusée : " + definition["category"])

	var weapon: Dictionary = _item("weapon-1", "weapon", 2, "epee")
	var weapon_storage: Dictionary = Storage.create_storage(definitions[0])
	var with_weapon: Dictionary = Storage.add_to_storage(weapon_storage, weapon)
	t.check(Storage.get_stored_quantity(weapon_storage) == 0 and Storage.get_stored_quantity(with_weapon) == 1, "Ajout sans mutation du contenant initial")
	t.check(Storage.get_used_capacity(with_weapon) == 2.0, "Taille de l’arme consommée")

	var small_definition: Dictionary = definitions[0].duplicate(true)
	small_definition["capacity"] = 4
	var full: Dictionary = Storage.add_to_storage(Storage.create_storage(small_definition), weapon)
	full = Storage.add_to_storage(full, _item("weapon-2", "weapon", 2, "epee"))
	t.check(Storage.get_stored_quantity(full) == 2 and Storage.get_used_capacity(full) == 4.0 and Storage.get_remaining_capacity(full) == 0.0 and full["entries"].size() == 2, "Instances distinctes et capacité respectée")
	t.check(Storage.add_to_storage(full, _item("weapon-3", "weapon", 2, "epee")).is_empty() and Storage.get_used_capacity(full) == 4.0, "Dépassement refusé sans mutation")

	var gem_storage: Dictionary = Storage.create_storage(definitions[3])
	var stored_gems: Dictionary = Storage.add_to_storage(gem_storage, _item("gem-1", "gem", 1, "ruby"))
	stored_gems = Storage.add_to_storage(stored_gems, _item("gem-2", "gem", 1, "ruby"))
	stored_gems = Storage.add_to_storage(stored_gems, _item("gem-3", "gem", 1, "ruby"))
	t.check(Storage.get_stored_quantity(stored_gems) == 3 and Storage.get_used_capacity(stored_gems) == 3.0 and Storage.get_remaining_capacity(stored_gems) == 7.0, "Trois gemmes occupent trois places")
	var gem_ids: Array = []
	for entry in stored_gems["entries"]:
		gem_ids.append(entry["item"]["instance_id"])
	t.check(gem_ids == ["gem-1", "gem-2", "gem-3"], "Les gemmes de même définition restent distinctes")
	t.check(Storage.add_to_storage(Storage.create_storage(definitions[3]), _item("gem-quantity", "gem"), 2).is_empty(), "Ajout groupé refusé")
	var removed_gems: Dictionary = Storage.remove_from_storage(stored_gems, "gem-2")
	t.check(Storage.get_stored_quantity(removed_gems) == 2 and Storage.get_used_capacity(removed_gems) == 2.0 and Storage.find_instance(removed_gems, "gem-2").is_empty(), "Retrait de une instance de gemme")
	t.check(Storage.find_instance(removed_gems, "gem-1")["instance_id"] == "gem-1" and Storage.find_instance(removed_gems, "gem-3")["instance_id"] == "gem-3", "Les autres instances sont conservées")
	t.check(Storage.remove_from_storage(removed_gems, "missing").is_empty(), "Retrait d’une instance absente refusé")

	var weapon_sizes_valid: bool = true
	for definition in Content.weapons():
		var expected_size: int = 2 if definition["slot"] == "main_hand" else 3
		if int(definition["storage_size"]) != expected_size:
			weapon_sizes_valid = false
	t.check(weapon_sizes_valid, "Tailles des armes selon leurs emplacements")
	t.check(int(Content.find_by_id(Content.armors(), "plastron-cuir")["storage_size"]) == 3 and int(Content.find_by_id(Content.armors(), "jambieres-cuir")["storage_size"]) == 3, "Tailles des grosses armures")
	t.check(int(Content.find_by_id(Content.armors(), "casque-cuir")["storage_size"]) == 2 and int(Content.find_by_id(Content.armors(), "amulette-cuivre")["storage_size"]) == 1, "Tailles des autres armures")
	var small_content_valid: bool = true
	for definition in Content.gems() + Content.enchantments():
		if int(definition["storage_size"]) != 1:
			small_content_valid = false
	t.check(small_content_valid, "Gemmes et enchantements occupent un emplacement")

	var one_handed: Dictionary = Storage.to_stored_item(Weapons.get_weapons_by_slot(Content.weapons(), "main_hand")[0], "weapon-one")
	var two_handed: Dictionary = Storage.to_stored_item(Weapons.get_weapons_by_slot(Content.weapons(), "two_hand")[0], "weapon-two")
	t.check(one_handed["instance_id"] == "weapon-one" and one_handed["category"] == "weapon" and int(one_handed["storage_size"]) == 2, "Conversion d’une arme à une main en instance stockable")
	t.check(int(two_handed["storage_size"]) == 3, "Taille de l’arme à deux mains conservée")
	t.check(Storage.to_stored_item(Content.gems()[0], "gem-content")["category"] == "gem" and Storage.to_stored_item(Content.enchantments()[0], "enchantment-content")["category"] == "enchantment", "Catégories des objets convertis")

	var mixed_definition: Dictionary = definitions[0].duplicate(true)
	mixed_definition["capacity"] = 7
	var mixed: Dictionary = Storage.add_to_storage(Storage.create_storage(mixed_definition), one_handed)
	mixed = Storage.add_to_storage(mixed, Storage.to_stored_item(Weapons.get_weapons_by_slot(Content.weapons(), "main_hand")[0], "weapon-one-bis"))
	t.check(Storage.get_used_capacity(mixed) == 4.0 and Storage.get_remaining_capacity(mixed) == 3.0 and Storage.get_stored_quantity(mixed) == 2, "Capacité avec deux instances à une main")
	mixed = Storage.add_to_storage(mixed, two_handed)
	t.check(Storage.get_stored_quantity(mixed) == 3 and Storage.get_used_capacity(mixed) == 7.0 and Storage.get_remaining_capacity(mixed) == 0.0, "Capacité combinée atteinte")
	var removed_weapon: Dictionary = Storage.remove_from_storage(mixed, "weapon-two")
	t.check(removed_weapon.is_empty() and Storage.get_used_capacity(mixed) == 7.0 and not Storage.find_instance(mixed, "weapon-two").is_empty(), "Retrait d’arme interdit et capacité conservée")

	var heavy_armor: Dictionary = Storage.to_stored_item(Content.find_by_id(Content.armors(), "plastron-cuir"), "armor-heavy")
	var armor_definition: Dictionary = definitions[1].duplicate(true)
	armor_definition["capacity"] = 3
	var armor_storage: Dictionary = Storage.add_to_storage(Storage.create_storage(armor_definition), heavy_armor)
	t.check(Storage.get_remaining_capacity(armor_storage) == 0.0, "Grosse armure acceptée dans une capacité exacte")
	var big_gem: Dictionary = _item("big-gem", "gem", 2, "grosse-gemme")
	var gem_definition: Dictionary = definitions[3].duplicate(true)
	gem_definition["capacity"] = 4
	var big_gem_storage: Dictionary = Storage.add_to_storage(Storage.create_storage(gem_definition), _item("small-gem-1", "gem"))
	big_gem_storage = Storage.add_to_storage(big_gem_storage, _item("small-gem-2", "gem"))
	big_gem_storage = Storage.add_to_storage(big_gem_storage, big_gem)
	t.check(Storage.get_stored_quantity(big_gem_storage) == 3 and Storage.get_used_capacity(big_gem_storage) == 4.0 and big_gem_storage["entries"].size() == 3, "Grosse gemme et instances distinctes")
	t.check(Storage.get_used_capacity(Storage.remove_from_storage(big_gem_storage, "big-gem")) == 2.0, "Retrait de la grosse gemme")

	var moving_gem: Dictionary = _item("gem-move", "gem", 1, "ruby")
	var move_source: Dictionary = Storage.add_to_storage(Storage.create_storage(definitions[3]), moving_gem)
	var destination_definition: Dictionary = definitions[3].duplicate(true)
	destination_definition["id"] = "sac-gemmes-2"
	var move_destination: Dictionary = Storage.create_storage(destination_definition)
	var moved: Dictionary = Storage.move_to_storage(move_source, move_destination, "gem-move")
	t.check(Storage.get_stored_quantity(moved["source"]) == 0 and Storage.find_instance(moved["destination"], "gem-move")["instance_id"] == "gem-move", "Transfert de la même instance de gemme")
	t.check(Storage.get_used_capacity(moved["source"]) == 0.0 and Storage.get_used_capacity(moved["destination"]) == 1.0, "Capacité transférée atomiquement")

	var full_destination_definition: Dictionary = definitions[3].duplicate(true)
	full_destination_definition["id"] = "sac-gemmes-full"
	full_destination_definition["capacity"] = 1
	var full_destination: Dictionary = Storage.add_to_storage(Storage.create_storage(full_destination_definition), _item("gem-other", "gem"))
	var failed_source: Dictionary = Storage.add_to_storage(Storage.create_storage(definitions[3]), _item("gem-source", "gem"))
	var failed_move: Dictionary = Storage.move_to_storage(failed_source, full_destination, "gem-source")
	t.check(failed_move.is_empty() and not Storage.find_instance(failed_source, "gem-source").is_empty(), "Échec de transfert sans perte à la source")
	t.check(Storage.get_stored_quantity(full_destination) == 1 and Storage.find_instance(full_destination, "gem-other")["instance_id"] == "gem-other", "Échec de transfert sans mutation de la destination")

	var weapon_move_source: Dictionary = Storage.add_to_storage(Storage.create_storage(definitions[0]), _item("weapon-move", "weapon", 2))
	var weapon_destination_definition: Dictionary = definitions[0].duplicate(true)
	weapon_destination_definition["id"] = "ratelier-armes-2"
	var weapon_move: Dictionary = Storage.move_to_storage(weapon_move_source, Storage.create_storage(weapon_destination_definition), "weapon-move")
	t.check(weapon_move.is_empty() and Storage.get_stored_quantity(weapon_move_source) == 1, "Déplacement d’arme interdit")
	var armor_move_source: Dictionary = Storage.add_to_storage(Storage.create_storage(definitions[1]), _item("armor-move", "armor", 2))
	var armor_destination_definition: Dictionary = definitions[1].duplicate(true)
	armor_destination_definition["id"] = "coffre-armures-2"
	var armor_move: Dictionary = Storage.move_to_storage(armor_move_source, Storage.create_storage(armor_destination_definition), "armor-move")
	t.check(armor_move.is_empty() and Storage.get_stored_quantity(armor_move_source) == 1, "Déplacement d’armure interdit")
	t.check(Storage.remove_from_storage(armor_move_source, "armor-move").is_empty() and Storage.get_used_capacity(armor_move_source) == 2.0, "Retrait d’armure interdit et capacité conservée")
	var enchantment_move_source: Dictionary = Storage.add_to_storage(Storage.create_storage(definitions[2]), _item("enchantment-move", "enchantment"))
	var enchantment_destination_definition: Dictionary = definitions[2].duplicate(true)
	enchantment_destination_definition["id"] = "bibliotheque-parchemins-2"
	var enchantment_move: Dictionary = Storage.move_to_storage(enchantment_move_source, Storage.create_storage(enchantment_destination_definition), "enchantment-move")
	t.check(enchantment_move.is_empty() and Storage.get_stored_quantity(enchantment_move_source) == 1, "Déplacement d’enchantement interdit hors destruction")
	InventoryTest.run(t)
