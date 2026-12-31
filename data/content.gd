extends RefCounted

const Registry = preload("res://scripts/domain/shared/registry.gd")

static var _cache: Dictionary = {}

static func bonus(stat: String, value: float, unit: String = "flat") -> Dictionary:
	return {"stat": stat, "value": value, "unit": unit}

static func _load(relative_path: String) -> Variant:
	var path: String = "res://data/" + relative_path
	if _cache.has(path):
		return _cache[path].duplicate(true)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Donnée illisible : " + path)
		return null
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null:
		push_error("JSON invalide : " + path)
		return null
	_cache[path] = parsed
	return parsed.duplicate(true)

static func weapons() -> Array:
	var value: Variant = _load("weapons.json")
	return value if typeof(value) == TYPE_ARRAY else []

static func armors() -> Array:
	var value: Variant = _load("armors.json")
	return value if typeof(value) == TYPE_ARRAY else []

static func gems() -> Array:
	var value: Variant = _load("gems.json")
	return value if typeof(value) == TYPE_ARRAY else []

static func enchantments() -> Array:
	var value: Variant = _load("enchantments.json")
	return value if typeof(value) == TYPE_ARRAY else []

static func all_content() -> Array:
	return weapons() + armors() + gems() + enchantments()

static func content_registry() -> Dictionary:
	return Registry.create_content_registry(all_content())

static func storage_definitions() -> Array:
	var value: Variant = _load("storages.json")
	if typeof(value) != TYPE_DICTIONARY:
		return []
	return value.get("definitions", [])

static func default_storage_capacity() -> int:
	var value: Variant = _load("storages.json")
	if typeof(value) != TYPE_DICTIONARY:
		return 0
	return int(value.get("default_capacity", 0))

static func find_by_id(items: Array, id: String) -> Dictionary:
	for item in items:
		if item.get("id", "") == id:
			return item.duplicate(true)
	return {}
