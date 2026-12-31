extends RefCounted

const Equipment = preload("res://scripts/domain/shared/equipment.gd")

static func create_equipment_instance(definition: Dictionary) -> Dictionary:
	return Equipment.create_equipment_instance(definition)

static func get_equipment_stats(instance: Dictionary) -> Dictionary:
	return Equipment.get_equipment_stats(instance)

static func _available(inventory: Dictionary, id: String) -> int:
	return int(inventory.get(id, 0))

static func _socket_error(equipment: Dictionary, socket_index: Variant) -> String:
	var gems: Array = equipment.get("gems", [])
	if typeof(socket_index) != TYPE_INT or int(socket_index) < 0 or int(socket_index) >= gems.size():
		return "Emplacement de gemme invalide"
	return ""

static func socket_gem(equipment: Dictionary, gem: Dictionary, socket_index: int, inventory: Dictionary) -> Dictionary:
	var error: String = _socket_error(equipment, socket_index)
	if not error.is_empty():
		push_error(error)
		return {}
	if equipment["gems"][socket_index] != null:
		push_error("Emplacement de gemme déjà occupé")
		return {}
	var gem_id: String = str(gem.get("id", ""))
	var available: int = _available(inventory, gem_id)
	if available <= 0:
		push_error("Gemme indisponible : " + str(gem.get("name", gem_id)))
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["gems"][socket_index] = gem.duplicate(true)
	var next_inventory: Dictionary = inventory.duplicate(true)
	next_inventory[gem_id] = available - 1
	return {"equipment": next_equipment, "inventory": next_inventory}

static func unsocket_gem(equipment: Dictionary, socket_index: int, inventory: Dictionary) -> Dictionary:
	var error: String = _socket_error(equipment, socket_index)
	if not error.is_empty():
		push_error(error)
		return {}
	var gem = equipment["gems"][socket_index]
	if gem == null:
		push_error("Emplacement de gemme vide")
		return {}
	var gem_id: String = str(gem.get("id", ""))
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["gems"][socket_index] = null
	var next_inventory: Dictionary = inventory.duplicate(true)
	next_inventory[gem_id] = _available(inventory, gem_id) + 1
	return {"equipment": next_equipment, "inventory": next_inventory}

static func apply_enchantment(equipment: Dictionary, enchantment: Dictionary, inventory: Dictionary) -> Dictionary:
	var target: String = str(enchantment.get("target", "any"))
	var category: String = str(equipment.get("definition", {}).get("category", ""))
	if target != "any" and target != category:
		push_error("Enchantement incompatible avec : " + str(equipment.get("definition", {}).get("name", "")))
		return {}
	if equipment.get("enchantment", null) != null:
		push_error("Objet déjà enchanté")
		return {}
	var enchantment_id: String = str(enchantment.get("id", ""))
	var available: int = _available(inventory, enchantment_id)
	if available <= 0:
		push_error("Enchantement indisponible : " + str(enchantment.get("name", enchantment_id)))
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["enchantment"] = enchantment.duplicate(true)
	var next_inventory: Dictionary = inventory.duplicate(true)
	next_inventory[enchantment_id] = available - 1
	return {"equipment": next_equipment, "inventory": next_inventory}

static func remove_enchantment(equipment: Dictionary, inventory: Dictionary) -> Dictionary:
	var enchantment = equipment.get("enchantment", null)
	if enchantment == null:
		push_error("Aucun enchantement à retirer")
		return {}
	var enchantment_id: String = str(enchantment.get("id", ""))
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["enchantment"] = null
	var next_inventory: Dictionary = inventory.duplicate(true)
	next_inventory[enchantment_id] = _available(inventory, enchantment_id) + 1
	return {"equipment": next_equipment, "inventory": next_inventory}
