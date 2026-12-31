extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")

const STORAGE_CATEGORIES = Types.STORAGE_CATEGORIES

static func to_stored_item(definition: Dictionary) -> Dictionary:
	var category: String = ""
	if definition.get("kind", "") in ["gem", "enchantment"]:
		category = str(definition["kind"])
	elif definition.get("category", "") == "focus":
		push_error("Catégorie de stockage absente pour : " + str(definition.get("id", "")))
		return {}
	else:
		category = str(definition.get("category", ""))
	return {
		"id": definition.get("id", ""),
		"name": definition.get("name", ""),
		"category": category,
		"storage_size": int(definition.get("storage_size", 0)),
	}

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

static func add_to_storage(storage: Dictionary, item: Dictionary, quantity: Variant = 1) -> Dictionary:
	if not Types.is_integer(quantity) or int(quantity) <= 0:
		push_error("La quantité doit être un entier positif")
		return {}
	var storage_size: Variant = item.get("storage_size", null)
	if not Types.is_integer(storage_size) or int(storage_size) <= 0:
		push_error("Taille de stockage invalide")
		return {}
	if item.get("category", "") != storage.get("category", ""):
		push_error("Catégorie refusée : " + str(item.get("category", "")))
		return {}
	var amount: int = int(quantity)
	if get_remaining_capacity(storage) < float(storage_size) * amount:
		push_error("Capacité maximale atteinte")
		return {}
	var next: Dictionary = storage.duplicate(true)
	var entries: Array = next.get("entries", [])
	for entry in entries:
		if entry["item"].get("id", "") == item.get("id", ""):
			entry["quantity"] = int(entry["quantity"]) + amount
			next["entries"] = entries
			return next
	entries.append({"item": item.duplicate(true), "quantity": amount})
	next["entries"] = entries
	return next

static func remove_from_storage(storage: Dictionary, item_id: String, quantity: Variant = 1) -> Dictionary:
	if not Types.is_integer(quantity) or int(quantity) <= 0:
		push_error("La quantité doit être un entier positif")
		return {}
	var amount: int = int(quantity)
	var entries: Array = storage.get("entries", [])
	var found: bool = false
	for entry in entries:
		if entry["item"].get("id", "") == item_id:
			found = true
			if int(entry["quantity"]) < amount:
				push_error("Quantité insuffisante")
				return {}
			break
	if not found:
		push_error("Objet absent du contenant")
		return {}
	var next: Dictionary = storage.duplicate(true)
	var next_entries: Array = []
	for entry in next["entries"]:
		if entry["item"].get("id", "") != item_id:
			next_entries.append(entry)
		elif int(entry["quantity"]) > amount:
			entry["quantity"] = int(entry["quantity"]) - amount
			next_entries.append(entry)
	next["entries"] = next_entries
	return next
