extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")

static func validate_definition(definition: Dictionary, registry: Dictionary) -> String:
	var id: String = str(definition.get("id", "")).strip_edges()
	if id.is_empty():
		return "Identifiant de contenu vide"
	if registry.has(id):
		return "Identifiant de contenu dupliqué : " + id
	if definition.get("kind", "") == "equipment":
		var socket_count: Variant = definition.get("socket_count", null)
		if not Types.is_integer(socket_count) or int(socket_count) < 0:
			return "Nombre de sockets invalide pour : " + id
		if definition.get("category", "") == "weapon":
			var base_damage: Variant = definition.get("base_damage", null)
			if not Types.is_number(base_damage) or float(base_damage) <= 0.0:
				return "Dégât de base invalide pour : " + id
			if not Types.DAMAGE_TYPES.has(definition.get("damage_type", "")):
				return "Type de dégât invalide pour : " + id
	var storage_size: Variant = definition.get("storage_size", null)
	if not Types.is_integer(storage_size) or int(storage_size) <= 0:
		return "Taille de stockage invalide pour : " + id
	return ""

static func create_content_registry(definitions: Array) -> Dictionary:
	var registry: Dictionary = {}
	for definition in definitions:
		var error: String = validate_definition(definition, registry)
		if not error.is_empty():
			push_error(error)
			return {}
		registry[str(definition["id"])] = definition
	return registry

static func get_content_definition(registry: Dictionary, id: String) -> Dictionary:
	if not registry.has(id):
		push_error("Contenu inconnu : " + id)
		return {}
	return registry[id]
