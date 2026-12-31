extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")

const ARMOR_SLOTS = ["head", "neck", "shoulders", "chest", "wrists", "hands", "waist", "legs", "feet", "ring"]

static func get_armors_by_slot(definitions: Array, slot: String) -> Array:
	var result: Array = []
	for definition in definitions:
		if definition.get("category", "") == "armor" and definition.get("slot", "") == slot:
			result.append(definition)
	return result

static func get_armor_value(definition: Dictionary) -> float:
	if definition.get("category", "") != "armor":
		push_error("Définition d’armure invalide : " + str(definition.get("id", "")))
		return 0.0
	var stats: Dictionary = Stats.calculate_stats([definition.get("base_stats", [])])
	return Stats.get_flat_stat(stats, "armor")

static func get_total_armor_value(definitions: Array) -> float:
	var total: float = 0.0
	for definition in definitions:
		total += get_armor_value(definition)
	return total
