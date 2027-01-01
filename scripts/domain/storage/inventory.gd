extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")
const Storage = preload("res://scripts/domain/storage/storage.gd")
const Modifications = preload("res://scripts/domain/equipment/modifications.gd")

const STORAGE_CATEGORIES = Types.STORAGE_CATEGORIES

static func _error(message: String) -> Dictionary:
	push_error(message)
	return {}

static func _register_instance(instance: Dictionary, location: String, locations: Dictionary, errors: Array) -> void:
	var instance_id: String = str(instance.get("instance_id", ""))
	if instance_id.is_empty():
		errors.append("Instance sans identifiant : " + location)
		return
	if locations.has(instance_id):
		errors.append("Identifiant dupliqué %s : %s et %s" % [instance_id, locations[instance_id], location])
		return
	locations[instance_id] = location

static func _collect_instances(inventory: Dictionary, errors: Array) -> Dictionary:
	var locations: Dictionary = {}
	var storages: Dictionary = inventory.get("storages", {})
	for category in STORAGE_CATEGORIES:
		if not storages.has(category):
			continue
		for entry in storages[category].get("entries", []):
			_register_instance(entry.get("item", {}), "storage:" + category, locations, errors)
	for equipment in inventory.get("equipment", []):
		var equipment_id: String = str(equipment.get("instance_id", ""))
		var location: String = "equipment:" + equipment_id
		_register_instance(equipment, location, locations, errors)
		for gem in equipment.get("gems", []):
			if gem != null:
				_register_instance(gem, location + ":gem", locations, errors)
		var enchantment = equipment.get("enchantment", null)
		if enchantment != null:
			_register_instance(enchantment, location + ":enchantment", locations, errors)
	return locations

static func validate(inventory: Dictionary) -> Array:
	var errors: Array = []
	var storages: Dictionary = inventory.get("storages", {})
	for category in storages.keys():
		if not category in STORAGE_CATEGORIES:
			errors.append("Catégorie de contenant inconnue : " + str(category))
	for category in STORAGE_CATEGORIES:
		if not storages.has(category):
			errors.append("Contenant manquant : " + category)
			continue
		var storage: Dictionary = storages[category]
		if str(storage.get("category", "")) != category:
			errors.append("Catégorie incorrecte pour le contenant : " + category)
		if Storage.get_used_capacity(storage) > float(storage.get("capacity", 0)):
			errors.append("Capacité dépassée pour le contenant : " + category)
		for entry in storage.get("entries", []):
			if int(entry.get("quantity", 0)) != 1:
				errors.append("Quantité groupée interdite dans : " + category)
			if str(entry.get("item", {}).get("category", "")) != category:
				errors.append("Instance dans un mauvais contenant : " + category)
	_collect_instances(inventory, errors)
	return errors

static func create(definitions: Array, equipment: Array = []) -> Dictionary:
	var storages: Dictionary = {}
	for definition in definitions:
		var storage: Dictionary = Storage.create_storage(definition)
		if storage.is_empty():
			return {}
		var category: String = str(storage.get("category", ""))
		if not category in STORAGE_CATEGORIES:
			return _error("Catégorie de contenant invalide : " + category)
		if storages.has(category):
			return _error("Contenant dupliqué pour la catégorie : " + category)
		storages[category] = storage
	var inventory: Dictionary = {"storages": storages, "equipment": equipment.duplicate(true)}
	var errors: Array = validate(inventory)
	if not errors.is_empty():
		for error in errors:
			push_error(error)
		return {}
	return inventory

static func _validated(inventory: Dictionary) -> Dictionary:
	var errors: Array = validate(inventory)
	if not errors.is_empty():
		for error in errors:
			push_error(error)
		return {}
	return {"inventory": inventory}

static func get_storage(inventory: Dictionary, category: String) -> Dictionary:
	var storage = inventory.get("storages", {}).get(category, {})
	return storage.duplicate(true) if not storage.is_empty() else {}

static func get_equipment(inventory: Dictionary, instance_id: String) -> Dictionary:
	for equipment in inventory.get("equipment", []):
		if str(equipment.get("instance_id", "")) == instance_id:
			return equipment.duplicate(true)
	return {}

static func find_location(inventory: Dictionary, instance_id: String) -> String:
	var errors: Array = []
	var locations: Dictionary = _collect_instances(inventory, errors)
	return str(locations.get(instance_id, ""))

static func add_item(inventory: Dictionary, item: Dictionary) -> Dictionary:
	var instance: Dictionary = item.duplicate(true)
	if str(instance.get("instance_id", "")).is_empty():
		instance = Instances.create(instance)
	if instance.get("category", "").is_empty() and instance.get("kind", "") in ["gem", "enchantment"]:
		instance["category"] = instance["kind"]
	var instance_id: String = str(instance.get("instance_id", ""))
	if instance_id.is_empty():
		return _error("Identifiant d’instance invalide")
	if not find_location(inventory, instance_id).is_empty():
		return _error("Instance déjà présente dans l’inventaire : " + instance_id)
	var category: String = str(instance.get("category", ""))
	if not inventory.get("storages", {}).has(category):
		return _error("Aucun contenant pour la catégorie : " + category)
	var next_storage: Dictionary = Storage.add_to_storage(inventory["storages"][category], instance)
	if next_storage.is_empty():
		return {}
	var next: Dictionary = inventory.duplicate(true)
	next["storages"][category] = next_storage
	return _validated(next)

static func _complete_transfer(inventory: Dictionary, equipment_id: String, category: String, transfer: Dictionary) -> Dictionary:
	var next: Dictionary = inventory.duplicate(true)
	var equipment_list: Array = next.get("equipment", [])
	var found: bool = false
	for index in range(equipment_list.size()):
		if str(equipment_list[index].get("instance_id", "")) == equipment_id:
			equipment_list[index] = transfer["equipment"]
			found = true
			break
	if not found:
		return _error("Équipement introuvable : " + equipment_id)
	if not next.get("storages", {}).has(category):
		return _error("Contenant manquant pour le transfert : " + category)
	next["equipment"] = equipment_list
	next["storages"][category] = transfer["storage"]
	return _validated(next)

static func socket_gem(inventory: Dictionary, equipment_id: String, gem_instance_id: String, socket_index: int) -> Dictionary:
	var equipment: Dictionary = get_equipment(inventory, equipment_id)
	if equipment.is_empty():
		return _error("Équipement introuvable : " + equipment_id)
	var transfer: Dictionary = Modifications.socket_gem(equipment, get_storage(inventory, "gem"), gem_instance_id, socket_index)
	if transfer.is_empty():
		return {}
	return _complete_transfer(inventory, equipment_id, "gem", transfer)

static func unsocket_gem(inventory: Dictionary, equipment_id: String, socket_index: int) -> Dictionary:
	var equipment: Dictionary = get_equipment(inventory, equipment_id)
	if equipment.is_empty():
		return _error("Équipement introuvable : " + equipment_id)
	var transfer: Dictionary = Modifications.unsocket_gem(equipment, get_storage(inventory, "gem"), socket_index)
	if transfer.is_empty():
		return {}
	return _complete_transfer(inventory, equipment_id, "gem", transfer)

static func apply_enchantment(inventory: Dictionary, equipment_id: String, enchantment_instance_id: String) -> Dictionary:
	var equipment: Dictionary = get_equipment(inventory, equipment_id)
	if equipment.is_empty():
		return _error("Équipement introuvable : " + equipment_id)
	var transfer: Dictionary = Modifications.apply_enchantment(equipment, get_storage(inventory, "enchantment"), enchantment_instance_id)
	if transfer.is_empty():
		return {}
	return _complete_transfer(inventory, equipment_id, "enchantment", transfer)

static func remove_enchantment(inventory: Dictionary, equipment_id: String) -> Dictionary:
	var equipment: Dictionary = get_equipment(inventory, equipment_id)
	if equipment.is_empty():
		return _error("Équipement introuvable : " + equipment_id)
	var transfer: Dictionary = Modifications.remove_enchantment(equipment, get_storage(inventory, "enchantment"))
	if transfer.is_empty():
		return {}
	var result: Dictionary = _complete_transfer(inventory, equipment_id, "enchantment", transfer)
	if result.is_empty():
		return {}
	result["destroyed_instance_id"] = transfer["destroyed_instance_id"]
	return result
