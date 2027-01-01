extends RefCounted

const Content = preload("res://data/content.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")

static func _create_equipment(definition: Dictionary, gem_ids: Array, enchantment_id: String = "") -> Dictionary:
	if definition.is_empty():
		push_error("Contenu de build introuvable")
		return {}
	var instance: Dictionary = Equipment.create_equipment_instance(definition)
	var gems: Array = []
	for gem_id in gem_ids:
		var gem: Dictionary = Content.find_by_id(Content.gems(), str(gem_id))
		if gem.is_empty():
			push_error("Gemme de build introuvable : " + str(gem_id))
			return {}
		gems.append(Instances.create(gem))
	instance["gems"] = gems
	if not enchantment_id.is_empty():
		var enchantment: Dictionary = Content.find_by_id(Content.enchantments(), enchantment_id)
		if enchantment.is_empty():
			push_error("Enchantement de build introuvable : " + enchantment_id)
			return {}
		instance["enchantment"] = Instances.create(enchantment)
	return instance

static func _create_weapon(id: String, gem_ids: Array, enchantment_id: String = "") -> Dictionary:
	return _create_equipment(Content.find_by_id(Content.weapons(), id), gem_ids, enchantment_id)

static func _create_armor(id: String, gem_ids: Array, enchantment_id: String = "") -> Dictionary:
	return _create_equipment(Content.find_by_id(Content.armors(), id), gem_ids, enchantment_id)

static func _create_optimized_armor() -> Dictionary:
	return _create_armor("plastron-cuir", ["jade-vital"], "protection")

static func create_base_floor_build() -> Dictionary:
	return {"equipment": [_create_weapon("lame-rouillee", ["force-endurance"])]}

static func create_underoptimized_floor_build() -> Dictionary:
	return {
		"equipment": [
			_create_weapon("lame-rouillee", ["attaque-critique"]),
			_create_optimized_armor(),
		],
	}

static func create_optimized_floor_build() -> Dictionary:
	return {
		"equipment": [
			_create_weapon("lame-rouillee", ["attaque-critique", "attaque-critique"], "affutage"),
			_create_optimized_armor(),
		],
	}

static func create_deeper_optimized_floor_build() -> Dictionary:
	return {
		"equipment": [
			_create_weapon("lame-onde", ["saphir-veloce", "saphir-veloce"], "affutage"),
			_create_armor("plastron-cuir", ["jade-vital"], "vitalite"),
			_create_armor("epaulieres-gardien", ["jade-vital"], "protection"),
		],
	}
