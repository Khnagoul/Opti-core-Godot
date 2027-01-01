extends RefCounted

const Content = preload("res://data/content.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Modifications = preload("res://scripts/domain/equipment/modifications.gd")
const Storage = preload("res://scripts/domain/storage/storage.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")

static func _storage(definition: Dictionary, items: Array) -> Dictionary:
	var storage: Dictionary = Storage.create_storage(definition)
	for item in items:
		storage = Storage.add_to_storage(storage, item)
	return storage

static func run(t) -> void:
	var weapon: Dictionary = Content.find_by_id(Content.weapons(), "lame-onde")
	var armor: Dictionary = Content.find_by_id(Content.armors(), "plastron-cuir")
	var strength_gem: Dictionary = Content.find_by_id(Content.gems(), "force-endurance")
	var all_stats_gem: Dictionary = Content.find_by_id(Content.gems(), "polyvalente")
	var weapon_enchantment: Dictionary = Content.find_by_id(Content.enchantments(), "affutage")
	var armor_enchantment: Dictionary = Content.find_by_id(Content.enchantments(), "protection")
	var storage_definitions: Array = Content.storage_definitions()
	var gem_definition: Dictionary = storage_definitions[3]
	var enchantment_definition: Dictionary = storage_definitions[2]

	var weapon_instance: Dictionary = Equipment.create_equipment_instance(weapon, "weapon-instance")
	var second_weapon_instance: Dictionary = Equipment.create_equipment_instance(weapon, "weapon-instance-2")
	var armor_instance: Dictionary = Equipment.create_equipment_instance(armor, "armor-instance")
	var without_socket: Dictionary = Equipment.create_equipment_instance(Content.find_by_id(Content.weapons(), "coutelas-chasse"), "weapon-without-socket")
	t.check(weapon_instance["gems"].size() == 2 and armor_instance["gems"].size() == 1 and without_socket["gems"].is_empty(), "Instances créées avec les bons sockets")
	t.check(weapon_instance["enchantment"] == null, "Instance sans enchantement initial")
	t.check(weapon_instance["instance_id"] == "weapon-instance" and second_weapon_instance["instance_id"] == "weapon-instance-2" and weapon_instance["instance_id"] != second_weapon_instance["instance_id"], "Identifiants d’équipement distincts")

	var initial: Dictionary = Equipment.create_equipment_instance(weapon, "weapon-initial")
	var gem_storage: Dictionary = _storage(gem_definition, [Storage.to_stored_item(strength_gem, "gem-strength-1")])
	var socketed: Dictionary = Modifications.socket_gem(initial, gem_storage, "gem-strength-1", 0)
	var stats: Dictionary = Equipment.get_equipment_stats(socketed["equipment"])
	t.check(socketed["equipment"]["gems"][0]["instance_id"] == "gem-strength-1" and Storage.get_stored_quantity(socketed["storage"]) == 0, "Même instance sertie et retirée du sac")
	t.check(initial["gems"][0] == null and Storage.get_stored_quantity(gem_storage) == 1, "Sertissage sans mutation initiale")
	t.check(Stats.get_flat_stat(stats, "strength") == 10.0 and Stats.get_flat_stat(stats, "stamina") == 6.0 and Stats.get_flat_stat(stats, "critical_strike_rating") == 5.0, "Stats après sertissage")

	var combined_storage: Dictionary = _storage(gem_definition, [Storage.to_stored_item(all_stats_gem, "gem-all-stats"), Storage.to_stored_item(strength_gem, "gem-strength-2")])
	var first: Dictionary = Modifications.socket_gem(initial, combined_storage, "gem-all-stats", 0)
	var second: Dictionary = Modifications.socket_gem(first["equipment"], first["storage"], "gem-strength-2", 1)
	var combined: Dictionary = Equipment.get_equipment_stats(second["equipment"])
	t.check(Stats.get_flat_stat(combined, "strength") == 12.0 and Stats.get_flat_stat(combined, "agility") == 2.0, "Gemmes cumulées avec all_stats")
	t.check(Stats.get_flat_stat(combined, "stamina") == 8.0 and Stats.get_flat_stat(combined, "intellect") == 2.0 and Stats.get_flat_stat(combined, "spirit") == 2.0, "all_stats sur toutes les stats principales")
	t.check(not combined.has("all_stats"), "all_stats consommé après modifications")

	var armor_gem_storage: Dictionary = _storage(gem_definition, [Storage.to_stored_item(strength_gem, "gem-armor")])
	var armor_socketed: Dictionary = Modifications.socket_gem(armor_instance, armor_gem_storage, "gem-armor", 0)
	var armor_enchantment_storage: Dictionary = _storage(enchantment_definition, [Storage.to_stored_item(armor_enchantment, "enchantment-armor")])
	var armor_enchanted: Dictionary = Modifications.apply_enchantment(armor_socketed["equipment"], armor_enchantment_storage, "enchantment-armor")
	var armor_stats: Dictionary = Equipment.get_equipment_stats(armor_enchanted["equipment"])
	t.check(Stats.get_flat_stat(armor_stats, "armor") == 20.0 and Stats.get_flat_stat(armor_stats, "strength") == 6.0 and Stats.get_flat_stat(armor_stats, "stamina") == 14.0, "Gemme et enchantement combinés sur armure")
	t.check(armor_enchanted["equipment"]["enchantment"]["instance_id"] == "enchantment-armor" and Storage.get_stored_quantity(armor_enchanted["storage"]) == 0, "Instance d’enchantement transférée depuis la bibliothèque")

	var removed_gem: Dictionary = Modifications.unsocket_gem(socketed["equipment"], socketed["storage"], 0)
	t.check(removed_gem["equipment"]["gems"][0] == null and Storage.get_stored_quantity(removed_gem["storage"]) == 1 and Storage.find_instance(removed_gem["storage"], "gem-strength-1")["instance_id"] == "gem-strength-1", "Retrait de la même gemme sans destruction")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(removed_gem["equipment"]), "strength") == Stats.get_flat_stat(Equipment.get_equipment_stats(initial), "strength"), "Stats restaurées après retrait")

	var full_gem_definition: Dictionary = gem_definition.duplicate(true)
	full_gem_definition["capacity"] = 1
	var full_gem_storage: Dictionary = _storage(full_gem_definition, [Storage.to_stored_item(all_stats_gem, "gem-full")])
	var failed_unsocket: Dictionary = Modifications.unsocket_gem(socketed["equipment"], full_gem_storage, 0)
	t.check(failed_unsocket.is_empty() and socketed["equipment"]["gems"][0] != null, "Sac plein : la gemme reste sertie")
	t.check(Storage.get_stored_quantity(full_gem_storage) == 1 and not Storage.find_instance(full_gem_storage, "gem-full").is_empty(), "Sac plein inchangé après échec")

	var enchant_storage: Dictionary = _storage(enchantment_definition, [Storage.to_stored_item(weapon_enchantment, "enchantment-weapon")])
	var enchanted: Dictionary = Modifications.apply_enchantment(initial, enchant_storage, "enchantment-weapon")
	t.check(enchanted["equipment"]["enchantment"]["instance_id"] == "enchantment-weapon" and Storage.get_stored_quantity(enchanted["storage"]) == 0, "Enchantement appliqué et instance consommée")
	t.check(initial["enchantment"] == null and Storage.get_stored_quantity(enchant_storage) == 1, "Enchantement sans mutation initiale")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(enchanted["equipment"]), "damage_bonus") == 2.0, "Bonus plat d’enchantement")
	var haste: Dictionary = Content.find_by_id(Content.enchantments(), "hate")
	var haste_storage: Dictionary = _storage(enchantment_definition, [Storage.to_stored_item(haste, "enchantment-haste")])
	var haste_result: Dictionary = Modifications.apply_enchantment(initial, haste_storage, "enchantment-haste")
	t.check(Equipment.get_equipment_stats(haste_result["equipment"])["haste_rating"] == {"flat": 0.0, "percent": 0.1}, "Bonus d’enchantement en pourcentage")

	var storage_with_other: Dictionary = Storage.add_to_storage(armor_enchanted["storage"], Storage.to_stored_item(weapon_enchantment, "enchantment-other"))
	var removed_enchantment: Dictionary = Modifications.remove_enchantment(armor_enchanted["equipment"], storage_with_other)
	t.check(removed_enchantment["equipment"]["enchantment"] == null and removed_enchantment["destroyed_instance_id"] == "enchantment-armor", "Instance d’enchantement détruite au retrait")
	t.check(Storage.find_instance(removed_enchantment["storage"], "enchantment-armor").is_empty() and Storage.find_instance(removed_enchantment["storage"], "enchantment-other")["instance_id"] == "enchantment-other" and Storage.get_stored_quantity(removed_enchantment["storage"]) == 1, "Destruction sans retour ni restitution de capacité")
	t.check(armor_enchanted["equipment"]["enchantment"] != null and Storage.get_stored_quantity(storage_with_other) == 1, "Retrait sans mutation des états initiaux")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(removed_enchantment["equipment"]), "armor") == Stats.get_flat_stat(Equipment.get_equipment_stats(armor_instance), "armor"), "Stats d’armure restaurées")

	var incompatible_storage: Dictionary = _storage(enchantment_definition, [Storage.to_stored_item(weapon_enchantment, "enchantment-incompatible")])
	var incompatible: Dictionary = Modifications.apply_enchantment(armor_instance, incompatible_storage, "enchantment-incompatible")
	t.check(incompatible.is_empty() and Storage.get_stored_quantity(incompatible_storage) == 1 and armor_instance["enchantment"] == null, "Enchantement incompatible refusé sans transfert")
	var second_enchantment_storage: Dictionary = _storage(enchantment_definition, [Storage.to_stored_item(armor_enchantment, "enchantment-second")])
	var already_enchanted: Dictionary = Modifications.apply_enchantment(armor_enchanted["equipment"], second_enchantment_storage, "enchantment-second")
	t.check(already_enchanted.is_empty() and Storage.get_stored_quantity(second_enchantment_storage) == 1, "Second enchantement refusé sans consommation")
	var wrong_storage: Dictionary = Modifications.socket_gem(initial, enchant_storage, "enchantment-weapon", 0)
	t.check(wrong_storage.is_empty() and Storage.get_stored_quantity(enchant_storage) == 1, "Mauvais contenant refusé pour une gemme")
	var invalid_socket: Dictionary = Modifications.socket_gem(initial, gem_storage, "gem-strength-1", 99)
	t.check(invalid_socket.is_empty() and Storage.get_stored_quantity(gem_storage) == 1, "Socket invalide refusé sans retrait du sac")
	var duplicate_storage: Dictionary = _storage(gem_definition, [Storage.to_stored_item(strength_gem, "gem-strength-1")])
	var duplicate_socket: Dictionary = Modifications.socket_gem(socketed["equipment"], duplicate_storage, "gem-strength-1", 1)
	t.check(duplicate_socket.is_empty() and Storage.get_stored_quantity(duplicate_storage) == 1, "Même instance de gemme sertie deux fois refusée")
