extends RefCounted

const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Storage = preload("res://scripts/domain/storage/storage.gd")

static func create_equipment_instance(definition: Dictionary, instance_id: String = "") -> Dictionary:
	return Equipment.create_equipment_instance(definition, instance_id)

static func get_equipment_stats(instance: Dictionary) -> Dictionary:
	return Equipment.get_equipment_stats(instance)

static func _socket_error(equipment: Dictionary, socket_index: Variant) -> String:
	var gems: Array = equipment.get("gems", [])
	if typeof(socket_index) != TYPE_INT or int(socket_index) < 0 or int(socket_index) >= gems.size():
		return "Emplacement de gemme invalide"
	return ""

static func _has_gem_instance(equipment: Dictionary, instance_id: String) -> bool:
	for gem in equipment.get("gems", []):
		if gem != null and str(gem.get("instance_id", "")) == instance_id:
			return true
	return false

static func socket_gem(equipment: Dictionary, storage: Dictionary, instance_id: String, socket_index: int) -> Dictionary:
	var error: String = _socket_error(equipment, socket_index)
	if not error.is_empty():
		push_error(error)
		return {}
	if equipment["gems"][socket_index] != null:
		push_error("Emplacement de gemme déjà occupé")
		return {}
	if storage.get("category", "") != "gem":
		push_error("Le sertissage nécessite un sac de gemmes")
		return {}
	if _has_gem_instance(equipment, instance_id):
		push_error("Instance de gemme déjà sertie : " + instance_id)
		return {}
	var taken: Dictionary = Storage.take_from_storage(storage, instance_id)
	if taken.is_empty():
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["gems"][socket_index] = taken["item"]
	return {"equipment": next_equipment, "storage": taken["storage"]}

static func unsocket_gem(equipment: Dictionary, storage: Dictionary, socket_index: int) -> Dictionary:
	var error: String = _socket_error(equipment, socket_index)
	if not error.is_empty():
		push_error(error)
		return {}
	var gem = equipment["gems"][socket_index]
	if gem == null:
		push_error("Emplacement de gemme vide")
		return {}
	if storage.get("category", "") != "gem":
		push_error("Le retrait nécessite un sac de gemmes")
		return {}
	if str(gem.get("instance_id", "")).is_empty():
		push_error("Instance de gemme invalide")
		return {}
	var next_storage: Dictionary = Storage.add_to_storage(storage, gem)
	if next_storage.is_empty():
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["gems"][socket_index] = null
	return {"equipment": next_equipment, "storage": next_storage}

static func apply_enchantment(equipment: Dictionary, storage: Dictionary, instance_id: String) -> Dictionary:
	if storage.get("category", "") != "enchantment":
		push_error("L’enchantement nécessite une bibliothèque de parchemins")
		return {}
	var enchantment: Dictionary = Storage.find_instance(storage, instance_id)
	if enchantment.is_empty():
		push_error("Enchantement introuvable : " + instance_id)
		return {}
	var target: String = str(enchantment.get("target", "any"))
	var category: String = str(equipment.get("definition", {}).get("category", ""))
	if target != "any" and target != category:
		push_error("Enchantement incompatible avec : " + str(equipment.get("definition", {}).get("name", "")))
		return {}
	if equipment.get("enchantment", null) != null:
		push_error("Objet déjà enchanté")
		return {}
	var taken: Dictionary = Storage.take_from_storage(storage, instance_id)
	if taken.is_empty():
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["enchantment"] = taken["item"]
	return {"equipment": next_equipment, "storage": taken["storage"]}

static func remove_enchantment(equipment: Dictionary, storage: Dictionary) -> Dictionary:
	var enchantment = equipment.get("enchantment", null)
	if enchantment == null:
		push_error("Aucun enchantement à retirer")
		return {}
	if storage.get("category", "") != "enchantment":
		push_error("Le retrait nécessite une bibliothèque de parchemins")
		return {}
	var instance_id: String = str(enchantment.get("instance_id", ""))
	if instance_id.is_empty():
		push_error("Instance d’enchantement invalide")
		return {}
	var next_equipment: Dictionary = equipment.duplicate(true)
	next_equipment["enchantment"] = null
	return {
		"equipment": next_equipment,
		"storage": storage.duplicate(true),
		"destroyed_instance_id": instance_id,
	}
