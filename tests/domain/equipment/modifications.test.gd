extends RefCounted

const Content = preload("res://data/content.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Modifications = preload("res://scripts/domain/equipment/modifications.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")

static func run(t) -> void:
	var weapon: Dictionary = Content.find_by_id(Content.weapons(), "lame-onde")
	var armor: Dictionary = Content.find_by_id(Content.armors(), "plastron-cuir")
	var strength_gem: Dictionary = Content.find_by_id(Content.gems(), "force-endurance")
	var all_stats_gem: Dictionary = Content.find_by_id(Content.gems(), "polyvalente")
	var weapon_enchantment: Dictionary = Content.find_by_id(Content.enchantments(), "affutage")
	var armor_enchantment: Dictionary = Content.find_by_id(Content.enchantments(), "protection")

	var weapon_instance: Dictionary = Equipment.create_equipment_instance(weapon)
	var armor_instance: Dictionary = Equipment.create_equipment_instance(armor)
	var without_socket: Dictionary = Equipment.create_equipment_instance(Content.find_by_id(Content.weapons(), "coutelas-chasse"))
	t.check(weapon_instance["gems"].size() == 2 and armor_instance["gems"].size() == 1 and without_socket["gems"].is_empty(), "Instances créées avec les bons sockets")
	t.check(weapon_instance["enchantment"] == null, "Instance sans enchantement initial")

	var initial: Dictionary = Equipment.create_equipment_instance(weapon)
	var inventory: Dictionary = {strength_gem["id"]: 1}
	var socketed: Dictionary = Modifications.socket_gem(initial, strength_gem, 0, inventory)
	var stats: Dictionary = Equipment.get_equipment_stats(socketed["equipment"])
	t.check(socketed["equipment"]["gems"][0]["id"] == strength_gem["id"] and int(socketed["inventory"][strength_gem["id"]]) == 0, "Gemme sertie et stock consommé")
	t.check(initial["gems"][0] == null and int(inventory[strength_gem["id"]]) == 1, "Sertissage sans mutation initiale")
	t.check(Stats.get_flat_stat(stats, "strength") == 10.0 and Stats.get_flat_stat(stats, "stamina") == 6.0 and Stats.get_flat_stat(stats, "critical_strike_rating") == 5.0, "Stats après sertissage")

	var first: Dictionary = Modifications.socket_gem(initial, all_stats_gem, 0, {all_stats_gem["id"]: 1})
	var second_inventory: Dictionary = first["inventory"].duplicate()
	second_inventory[strength_gem["id"]] = 1
	var second: Dictionary = Modifications.socket_gem(first["equipment"], strength_gem, 1, second_inventory)
	var combined: Dictionary = Equipment.get_equipment_stats(second["equipment"])
	t.check(Stats.get_flat_stat(combined, "strength") == 12.0 and Stats.get_flat_stat(combined, "agility") == 2.0, "Gemmes cumulées avec all_stats")
	t.check(Stats.get_flat_stat(combined, "stamina") == 8.0 and Stats.get_flat_stat(combined, "intellect") == 2.0 and Stats.get_flat_stat(combined, "spirit") == 2.0, "all_stats sur toutes les stats principales")
	t.check(not combined.has("all_stats"), "all_stats consommé après modifications")

	var armor_socketed: Dictionary = Modifications.socket_gem(armor_instance, strength_gem, 0, {strength_gem["id"]: 1})
	var armor_enchanted: Dictionary = Modifications.apply_enchantment(armor_socketed["equipment"], armor_enchantment, {armor_enchantment["id"]: 1})
	var armor_stats: Dictionary = Equipment.get_equipment_stats(armor_enchanted["equipment"])
	t.check(Stats.get_flat_stat(armor_stats, "armor") == 20.0 and Stats.get_flat_stat(armor_stats, "strength") == 6.0 and Stats.get_flat_stat(armor_stats, "stamina") == 14.0, "Gemme et enchantement combinés sur armure")
	t.check(armor_enchanted["equipment"]["enchantment"]["id"] == armor_enchantment["id"], "Enchantement présent sur l’armure")

	var removed_gem: Dictionary = Modifications.unsocket_gem(socketed["equipment"], 0, socketed["inventory"])
	t.check(removed_gem["equipment"]["gems"][0] == null and int(removed_gem["inventory"][strength_gem["id"]]) == 1, "Retrait de gemme et stock restauré")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(removed_gem["equipment"]), "strength") == Stats.get_flat_stat(Equipment.get_equipment_stats(initial), "strength"), "Stats restaurées après retrait")

	var enchant_inventory: Dictionary = {weapon_enchantment["id"]: 1}
	var enchanted: Dictionary = Modifications.apply_enchantment(initial, weapon_enchantment, enchant_inventory)
	t.check(enchanted["equipment"]["enchantment"]["id"] == weapon_enchantment["id"] and int(enchanted["inventory"][weapon_enchantment["id"]]) == 0, "Enchantement appliqué et stock consommé")
	t.check(initial["enchantment"] == null and int(enchant_inventory[weapon_enchantment["id"]]) == 1, "Enchantement sans mutation initiale")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(enchanted["equipment"]), "damage_bonus") == 2.0, "Bonus plat d’enchantement")
	var haste: Dictionary = Content.find_by_id(Content.enchantments(), "hate")
	var haste_result: Dictionary = Modifications.apply_enchantment(initial, haste, {haste["id"]: 1})
	t.check(Equipment.get_equipment_stats(haste_result["equipment"])["haste_rating"] == {"flat": 0.0, "percent": 0.1}, "Bonus d’enchantement en pourcentage")

	var applied_armor: Dictionary = Modifications.apply_enchantment(armor_instance, armor_enchantment, {armor_enchantment["id"]: 1})
	var removed_enchantment: Dictionary = Modifications.remove_enchantment(applied_armor["equipment"], applied_armor["inventory"])
	t.check(removed_enchantment["equipment"]["enchantment"] == null and int(removed_enchantment["inventory"][armor_enchantment["id"]]) == 1, "Enchantement retiré et stock restauré")
	t.check(Stats.get_flat_stat(Equipment.get_equipment_stats(removed_enchantment["equipment"]), "armor") == Stats.get_flat_stat(Equipment.get_equipment_stats(armor_instance), "armor"), "Stats d’armure restaurées")
