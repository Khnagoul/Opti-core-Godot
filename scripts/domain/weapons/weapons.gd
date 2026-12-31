extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")

static func get_weapons_by_slot(definitions: Array, slot: String) -> Array:
	var result: Array = []
	for definition in definitions:
		if definition.get("category", "") == "weapon" and definition.get("slot", "") == slot:
			result.append(definition)
	return result

static func get_weapon_stats(definition: Dictionary) -> Dictionary:
	if definition.get("category", "") != "weapon":
		push_error("Définition d’arme invalide : " + str(definition.get("id", "")))
		return {}
	return Stats.calculate_stats([definition.get("base_stats", [])])

static func get_weapon_damage(definition: Dictionary, stats: Dictionary) -> Dictionary:
	return Combat.calculate_damage(float(definition.get("base_damage", 0.0)), str(definition.get("damage_type", "melee")), stats)
