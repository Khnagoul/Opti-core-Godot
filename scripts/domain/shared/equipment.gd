extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")

static func create_equipment_instance(definition: Dictionary, instance_id: String = "") -> Dictionary:
	var socket_count: int = int(definition.get("socket_count", 0))
	assert(socket_count >= 0, "Nombre de sockets invalide pour : " + str(definition.get("id", "")))
	var gems: Array = []
	gems.resize(socket_count)
	gems.fill(null)
	return {
		"instance_id": Instances.create_id(definition, instance_id),
		"definition": definition.duplicate(true),
		"gems": gems,
		"enchantment": null,
	}

static func get_equipment_stats(instance: Dictionary) -> Dictionary:
	var definition: Dictionary = instance.get("definition", {})
	var sources: Array = [definition.get("base_stats", [])]
	for gem in instance.get("gems", []):
		if gem != null:
			sources.append(gem.get("bonuses", []))
	var enchantment = instance.get("enchantment", null)
	if enchantment != null:
		sources.append(enchantment.get("bonuses", []))
	return Stats.calculate_stats(sources)

static func get_loadout_stats(instances: Array, base_stats: Dictionary = {}) -> Dictionary:
	var sources: Array = [base_stats]
	for instance in instances:
		sources.append(get_equipment_stats(instance))
	return Stats.merge_stat_values(sources)
