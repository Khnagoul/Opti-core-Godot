extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")
const Content = preload("res://data/content.gd")

static func _equipment() -> Dictionary:
	return {
		"id": "sword", "kind": "equipment", "name": "Épée", "description": "Test",
		"rarity": "common", "price": 1, "unlock_cost": 0, "min_floor": 0, "storage_size": 1,
		"category": "weapon", "slot": "main_hand", "base_damage": 10, "damage_type": "melee",
		"base_stats": [Content.bonus("damage_bonus", 10.0)], "socket_count": 2, "effects": [],
	}

static func _gem() -> Dictionary:
	return {
		"id": "ruby", "kind": "gem", "name": "Rubis", "description": "Test", "rarity": "common",
		"price": 1, "unlock_cost": 0, "min_floor": 0, "storage_size": 1, "color": "red",
		"bonuses": [Content.bonus("strength", 6.0)], "effects": [],
	}

static func _enchantment() -> Dictionary:
	return {
		"id": "sharp", "kind": "enchantment", "name": "Affûtage", "description": "Test",
		"rarity": "common", "price": 1, "unlock_cost": 0, "min_floor": 0, "storage_size": 1,
		"target": "weapon", "bonuses": [Content.bonus("damage_bonus", 0.1, "percent")], "effects": [],
	}

static func run(t) -> void:
	var stats: Dictionary = Stats.add_stat_bonuses([
		[Content.bonus("damage_bonus", 10.0)],
		[Content.bonus("damage_bonus", 5.0), Content.bonus("damage_bonus", 0.1, "percent")],
	])
	t.check(stats["damage_bonus"] == {"flat": 15.0, "percent": 0.1}, "Bonus plats et pourcentages additionnés séparément")
	t.check(Stats.get_flat_stat(stats, "damage_bonus") == 15.0, "Valeur plate du bonus")

	var all_stats: Dictionary = Stats.calculate_stats([[Content.bonus("all_stats", 2.0)]])
	t.check(not all_stats.has("all_stats"), "all_stats est consommé")
	for stat in Stats.PRIMARY_STAT_IDS:
		t.check(Stats.get_flat_stat(all_stats, stat) == 2.0, "all_stats appliqué à " + stat)

	var instance: Dictionary = Equipment.create_equipment_instance(_equipment())
	var with_gem: Dictionary = instance.duplicate(true)
	with_gem["gems"] = [_gem(), null]
	var with_enchantment: Dictionary = with_gem.duplicate(true)
	with_enchantment["enchantment"] = _enchantment()
	var equipment_stats: Dictionary = Equipment.get_equipment_stats(with_enchantment)
	t.check(instance["gems"].size() == 2, "Deux sockets créés")
	t.check(equipment_stats["damage_bonus"] == {"flat": 10.0, "percent": 0.1}, "Stats avec gemme et enchantement")
	t.check(Stats.get_flat_stat(equipment_stats, "strength") == 6.0, "Force de la gemme")

	var first_definition: Dictionary = _equipment()
	first_definition["base_stats"] = [Content.bonus("strength", 2.0), Content.bonus("damage_bonus", 0.1, "percent")]
	var second_definition: Dictionary = _equipment()
	second_definition["id"] = "sword-2"
	second_definition["base_stats"] = [Content.bonus("strength", 3.0), Content.bonus("damage_bonus", 0.2, "percent")]
	var first: Dictionary = instance.duplicate(true)
	first["definition"] = first_definition
	first["gems"] = [_gem(), null]
	var second: Dictionary = instance.duplicate(true)
	second["definition"] = second_definition
	var loadout: Dictionary = Equipment.get_loadout_stats([first, second], {"all_stats": {"flat": 1.0, "percent": 0.0}})
	t.check(loadout["strength"] == {"flat": 12.0, "percent": 0.0}, "Cumul de Force entre équipements")
	t.check(loadout["agility"] == {"flat": 1.0, "percent": 0.0}, "all_stats de base sur Agilité")
	t.check(Stats.get_flat_stat(loadout, "damage_bonus") == 0.0, "Part plate des bonus de dégâts")
	t.near(float(loadout["damage_bonus"]["percent"]), 0.3, 0.0001, "Cumul des pourcentages de dégâts")
	t.check(not loadout.has("all_stats"), "all_stats absent du loadout final")

	var identity_definition: Dictionary = {"id": "ruby", "kind": "gem", "name": "Rubis", "storage_size": 1, "bonuses": []}
	var first_identity: Dictionary = Instances.create(identity_definition)
	var second_identity: Dictionary = Instances.create(identity_definition)
	t.check(not str(first_identity.get("instance_id", "")).is_empty() and not str(second_identity.get("instance_id", "")).is_empty() and first_identity["instance_id"] != second_identity["instance_id"], "Identifiants générés uniques pour une même définition")
	t.check(first_identity["id"] == "ruby" and first_identity["storage_size"] == 1 and not identity_definition.has("instance_id"), "Création sans mutation de la définition")
	var explicit_identity: Dictionary = Instances.create(identity_definition, "gem-save-42")
	t.check(explicit_identity["instance_id"] == "gem-save-42", "Identifiant explicite conservé pour la persistance")
	var first_equipment_identity: Dictionary = Equipment.create_equipment_instance(_equipment())
	var second_equipment_identity: Dictionary = Equipment.create_equipment_instance(_equipment())
	t.check(first_equipment_identity["instance_id"] != second_equipment_identity["instance_id"], "Instances d’équipement générées distinctes")
