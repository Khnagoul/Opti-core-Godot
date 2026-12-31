extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Content = preload("res://data/content.gd")

const STORAGE_PATH = "user://opti-core-meta-v1.json"

static func create_meta() -> Dictionary:
	var unlocked: Array = []
	for definition in Content.all_content():
		if int(definition.get("unlock_cost", 0)) == 0:
			unlocked.append(str(definition["id"]))
	return {
		"fragments": 0,
		"best_floor": 0,
		"runs": 0,
		"victories": 0,
		"unlocked": unlocked,
	}

static func _safe_number(value: Variant) -> int:
	if not Types.is_number(value) or float(value) < 0.0:
		return 0
	return floori(float(value))

static func load_meta(path: String = STORAGE_PATH) -> Dictionary:
	var base: Dictionary = create_meta()
	if not FileAccess.file_exists(path):
		return base
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return base
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return base
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return base
	var registry: Dictionary = Content.content_registry()
	var unlocked: Array = base["unlocked"].duplicate()
	var saved_unlocked: Variant = parsed.get("unlocked", [])
	if typeof(saved_unlocked) == TYPE_ARRAY:
		for id in saved_unlocked:
			if typeof(id) == TYPE_STRING and registry.has(id) and not unlocked.has(id):
				unlocked.append(id)
	return {
		"fragments": _safe_number(parsed.get("fragments", 0)),
		"best_floor": _safe_number(parsed.get("best_floor", parsed.get("bestFloor", 0))),
		"runs": _safe_number(parsed.get("runs", 0)),
		"victories": _safe_number(parsed.get("victories", 0)),
		"unlocked": unlocked,
	}

static func save_meta(meta: Dictionary, path: String = STORAGE_PATH) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Impossible d’ouvrir la sauvegarde : " + path)
		return false
	file.store_string(JSON.stringify(meta))
	return true
