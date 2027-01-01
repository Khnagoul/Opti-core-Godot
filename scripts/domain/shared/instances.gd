extends RefCounted

static var _next_instance_id: int = 1

static func create_id(definition: Dictionary, requested_id: String = "") -> String:
	if not requested_id.is_empty():
		return requested_id
	var existing_id: String = str(definition.get("instance_id", ""))
	if not existing_id.is_empty():
		return existing_id
	var definition_id: String = str(definition.get("id", "item"))
	var instance_id: String = "%s-%d" % [definition_id, _next_instance_id]
	_next_instance_id += 1
	return instance_id

static func create(definition: Dictionary, requested_id: String = "") -> Dictionary:
	var instance_id: String = create_id(definition, requested_id)
	if instance_id.is_empty():
		push_error("Identifiant d’instance invalide")
		return {}
	var instance: Dictionary = definition.duplicate(true)
	instance["instance_id"] = instance_id
	return instance
