extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Floors = preload("res://scripts/domain/progression/floors.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")

static func _create_player(build: Dictionary) -> Dictionary:
	var snapshot: Dictionary = Floors.create_floor_player_snapshot(build)
	if snapshot.is_empty():
		return {}
	return {
		"id": "player",
		"name": "Joueur",
		"side": "player",
		"max_hp": snapshot["max_hp"],
		"hp": snapshot["max_hp"],
		"stats": snapshot["stats"],
		"base_damage": snapshot["base_damage"],
		"damage_type": snapshot["damage_type"],
	}

static func _to_enemy_definition(opponent: Dictionary) -> Dictionary:
	return {
		"id": opponent.get("id", ""),
		"name": opponent.get("name", ""),
		"max_hp": opponent.get("max_hp", 0.0),
		"base_damage": opponent.get("base_damage", 0.0),
		"damage_type": opponent.get("damage_type", "melee"),
		"stats": opponent.get("stats", {}).duplicate(true),
	}

static func _create_result(depth: int, status: String, combats: Array, player: Dictionary, events: Array) -> Dictionary:
	return {
		"depth": depth,
		"status": status,
		"combats": combats,
		"player": player,
		"events": events,
	}

static func run_floor(floor: Dictionary, build: Dictionary, options: Dictionary = {}) -> Dictionary:
	if not Types.is_integer(floor.get("depth", null)) or int(floor["depth"]) < 1:
		push_error("Profondeur d’étage invalide")
		return {}
	if floor.get("combats", []).is_empty():
		push_error("Un étage doit contenir au moins 1 combat")
		return {}
	var healing: Variant = options.get("healing_between_combats", 0.0)
	if not Types.is_number(healing) or float(healing) < 0.0:
		push_error("Soin entre les combats invalide")
		return {}
	var max_rounds: Variant = options.get("max_rounds", 100)
	if not Types.is_integer(max_rounds) or int(max_rounds) < 1:
		push_error("Le nombre maximum de rounds est invalide")
		return {}
	if not Types.is_integer(floor.get("boss", {}).get("round_limit", null)) or int(floor["boss"]["round_limit"]) < 1:
		push_error("Limite de rounds du boss invalide")
		return {}
	var player: Dictionary = _create_player(build)
	if player.is_empty():
		return {}
	var opponents: Array = floor["combats"].duplicate()
	opponents.append(floor["boss"])
	var combats: Array = []
	var events: Array = []
	for index in range(opponents.size()):
		var is_boss: bool = index == opponents.size() - 1
		var enemy: Dictionary = CombatEngine.create_enemy_combatant(_to_enemy_definition(opponents[index]))
		var combat_options: Dictionary = options.duplicate()
		combat_options["max_rounds"] = int(floor["boss"]["round_limit"]) if is_boss else int(max_rounds)
		combat_options["on_timeout"] = "defeat" if is_boss else "error"
		var result: Dictionary = CombatEngine.run_combat(player, enemy, combat_options, index + 1)
		if result.is_empty():
			return {}
		combats.append(result)
		events.append_array(result["events"])
		player = result["player"].duplicate(true)
		if result["status"] == "defeat":
			return _create_result(int(floor["depth"]), "defeat", combats, player, events)
		if index < opponents.size() - 1 and float(healing) > 0.0:
			player["hp"] = minf(float(player["max_hp"]), float(player["hp"]) + float(healing))
	return _create_result(int(floor["depth"]), "victory", combats, player, events)
