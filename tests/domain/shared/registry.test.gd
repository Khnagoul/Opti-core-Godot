extends RefCounted

const Registry = preload("res://scripts/domain/shared/registry.gd")

static func _gem(id: String) -> Dictionary:
	return {
		"id": id, "kind": "gem", "name": id, "description": "Test", "rarity": "common",
		"price": 1, "unlock_cost": 0, "min_floor": 0, "storage_size": 1,
		"color": "red", "bonuses": [], "effects": [],
	}

static func _equipment(id: String, socket_count: Variant = 1) -> Dictionary:
	return {
		"id": id, "kind": "equipment", "name": id, "description": "Test", "rarity": "common",
		"price": 1, "unlock_cost": 0, "min_floor": 0, "storage_size": 1,
		"category": "weapon", "slot": "main_hand", "base_damage": 10,
		"damage_type": "melee", "base_stats": [], "socket_count": socket_count, "effects": [],
	}

static func run(t) -> void:
	var gem: Dictionary = _gem("ruby")
	var equipment: Dictionary = _equipment("sword")
	var registry: Dictionary = Registry.create_content_registry([gem, equipment])
	t.check(registry.size() == 2, "Registre de deux contenus")
	t.check(Registry.get_content_definition(registry, "ruby")["id"] == "ruby", "Contenu retrouvé par ID")
	t.check(Registry.validate_definition(gem, registry).contains("dupliqué"), "Identifiant dupliqué refusé")
	t.check(Registry.validate_definition(_gem(""), {}).contains("vide"), "Identifiant vide refusé")
	t.check(not registry.has("missing"), "Contenu inconnu absent du registre")
	t.check(Registry.validate_definition(_equipment("sword", -1), {}).contains("sockets invalide"), "Sockets invalides refusés")
	var invalid_damage: Dictionary = _equipment("sword")
	invalid_damage["base_damage"] = 0
	t.check(Registry.validate_definition(invalid_damage, {}).contains("Dégât de base invalide"), "Dégâts de base invalides refusés")
	var invalid_type: Dictionary = _equipment("sword")
	invalid_type.erase("damage_type")
	t.check(Registry.validate_definition(invalid_type, {}).contains("Type de dégât invalide"), "Type de dégât invalide refusé")
	var invalid_size: Dictionary = _gem("ruby")
	invalid_size["storage_size"] = 0
	t.check(Registry.validate_definition(invalid_size, {}).contains("Taille de stockage invalide"), "Taille nulle refusée")
	invalid_size["storage_size"] = 1.5
	t.check(Registry.validate_definition(invalid_size, {}).contains("Taille de stockage invalide"), "Taille fractionnaire refusée")
