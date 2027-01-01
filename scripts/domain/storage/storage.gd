extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")

const STORAGE_CATEGORIES = Types.STORAGE_CATEGORIES

static func to_stored_item(definition: Dictionary, instance_id: String = "") -> Dictionary:
	var category: String = ""
	if definition.get("kind", "") in ["gem", "enchantment"]:
		category = str(definition["kind"])
	elif definition.get("category", "") == "focus":
		push_error("Catégorie de stockage absente pour : " + str(definition.get("id", "")))
		return {}
	else:
		category = str(definition.get("category", ""))
	var instance: Dictionary = Instances.create(definition, instance_id)
	if instance.is_empty():
		return {}
	instance["category"] = category
	return instance

static func create_storage(definition: Dictionary) -> Dictionary:
	var capacity: Variant = definition.get("capacity", null)
	if not Types.is_integer(capacity) or int(capacity) < 0:
		push_error("Capacité de contenant invalide")
		return {}
	var storage: Dictionary = definition.duplicate(true)
	storage["capacity"] = int(capacity)
	storage["entries"] = []
	return storage

static func get_stored_quantity(storage: Dictionary) -> int:
	var total: int = 0
	for entry in storage.get("entries", []):
		total += int(entry.get("quantity", 0))
	return total

static func get_used_capacity(storage: Dictionary) -> float:
	var total: float = 0.0
	for entry in storage.get("entries", []):
		total += float(entry["item"].get("storage_size", 0)) * int(entry.get("quantity", 0))
	return total

static func get_remaining_capacity(storage: Dictionary) -> float:
	return float(storage.get("capacity", 0)) - get_used_capacity(storage)

static func find_instance(storage: Dictionary, instance_id: String) -> Dictionary:
	for entry in storage.get("entries", []):
		if str(entry["item"].get("instance_id", "")) == instance_id:
			return entry["item"].duplicate(true)
	return {}

static func add_to_storage(storage: Dictionary, item: Dictionary, quantity: Variant = 1) -> Dictionary:
	if not Types.is_integer(quantity) or int(quantity) != 1:
		push_error("Les instances sont stockées une par une")
		return {}
	var storage_size: Variant = item.get("storage_size", null)
	if not Types.is_integer(storage_size) or int(storage_size) <= 0:
		push_error("Taille de stockage invalide")
		return {}
	if item.get("category", "") != storage.get("category", ""):
		push_error("Catégorie refusée : " + str(item.get("category", "")))
		return {}
	if get_remaining_capacity(storage) < float(storage_size):
		push_error("Capacité maximale atteinte")
		return {}
	var instance: Dictionary = item.duplicate(true)
	if str(instance.get("instance_id", "")).is_empty():
		instance = Instances.create(instance)
	var instance_id: String = str(instance.get("instance_id", ""))
	if instance_id.is_empty():
		push_error("Identifiant d’instance invalide")
		return {}
	instance["instance_id"] = instance_id
	if not find_instance(storage, instance_id).is_empty():
		push_error("Instance déjà présente dans le contenant : " + instance_id)
		return {}
	var next: Dictionary = storage.duplicate(true)
	next["entries"].append({"item": instance, "quantity": 1})
	return next

static func take_from_storage(storage: Dictionary, instance_id: String) -> Dictionary:
	var entries: Array = storage.get("entries", [])
	for index in range(entries.size()):
		if str(entries[index]["item"].get("instance_id", "")) != instance_id:
			continue
		var category: String = str(entries[index]["item"].get("category", ""))
		if category in ["weapon", "armor"]:
			push_error("Retrait et déplacement interdits pour la catégorie : " + category)
			return {}
		var next: Dictionary = storage.duplicate(true)
		var item: Dictionary = next["entries"][index]["item"].duplicate(true)
		next["entries"].remove_at(index)
		return {"storage": next, "item": item}
	push_error("Instance absente du contenant : " + instance_id)
	return {}

static func remove_from_storage(storage: Dictionary, instance_id: String) -> Dictionary:
	var taken: Dictionary = take_from_storage(storage, instance_id)
	return taken.get("storage", {})

static func move_to_storage(source: Dictionary, destination: Dictionary, instance_id: String) -> Dictionary:
	var item: Dictionary = find_instance(source, instance_id)
	if item.is_empty():
		return {}
	if str(source.get("id", "")) == str(destination.get("id", "")):
		push_error("Le contenant source et la destination sont identiques")
		return {}
	if item.get("category", "") != "gem":
		push_error("Déplacement interdit pour la catégorie : " + str(item.get("category", "")))
		return {}
	var taken: Dictionary = take_from_storage(source, instance_id)
	if taken.is_empty():
		return {}
	var added: Dictionary = add_to_storage(destination, taken["item"])
	if added.is_empty():
		push_error("Transfert annulé sans modifier le contenant source")
		return {}
	return {"source": taken["storage"], "destination": added}
