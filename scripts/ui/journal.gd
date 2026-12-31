extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")

static func _get_combat(result: Dictionary, combat_index: int) -> Dictionary:
	for combat in result.get("combats", []):
		if int(combat["combat_index"]) == combat_index:
			return combat
	push_error("Combat %d introuvable dans le résultat" % combat_index)
	return {}

static func get_combat_start_player_hp(result: Dictionary, combat_index: Variant, healing_between_combats: Variant) -> float:
	var combats: Array = result.get("combats", [])
	if not Types.is_integer(combat_index) or int(combat_index) < 1 or int(combat_index) > combats.size():
		push_error("Index de combat invalide")
		return -1.0
	if not Types.is_number(healing_between_combats) or float(healing_between_combats) < 0.0:
		push_error("Soin entre les combats invalide")
		return -1.0
	if int(combat_index) == 1:
		return float(result["player"]["max_hp"])
	var previous: Dictionary = combats[int(combat_index) - 2]
	return minf(float(result["player"]["max_hp"]), float(previous["player"]["hp"]) + float(healing_between_combats))

static func create_journal_frames(result: Dictionary, healing_between_combats: Variant = 0.0) -> Array:
	if not Types.is_number(healing_between_combats) or float(healing_between_combats) < 0.0:
		push_error("Soin entre les combats invalide")
		return []
	var current_combat_index: int = 0
	var player_hp: float = 0.0
	var enemy_hp: float = 0.0
	var frames: Array = []
	for event in result.get("events", []):
		if int(event["combat_index"]) != current_combat_index:
			current_combat_index = int(event["combat_index"])
			player_hp = get_combat_start_player_hp(result, current_combat_index, healing_between_combats)
			var initial_combat: Dictionary = _get_combat(result, current_combat_index)
			if initial_combat.is_empty() or player_hp < 0.0:
				return []
			enemy_hp = float(initial_combat["enemy"]["max_hp"])
		var combat: Dictionary = _get_combat(result, current_combat_index)
		if combat.is_empty():
			return []
		if str(event["defender_id"]) == str(combat["player"]["id"]):
			player_hp = float(event["defender_hp"])
		elif str(event["defender_id"]) == str(combat["enemy"]["id"]):
			enemy_hp = float(event["defender_hp"])
		else:
			push_error("Défenseur %s inconnu dans le combat %d" % [event["defender_id"], current_combat_index])
			return []
		frames.append({
			"event": event,
			"combat": combat,
			"player_hp": player_hp,
			"enemy_hp": enemy_hp,
		})
	return frames
