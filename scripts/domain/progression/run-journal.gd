extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")

const XP_PER_LEVEL = 30
const XP_PER_ENEMY = 10

static func _create_side_stats() -> Dictionary:
	return {
		"attacks": 0,
		"raw_damage": 0.0,
		"applied_damage": 0.0,
		"critical_hits": 0,
		"critical_damage": 0.0,
		"damage_taken": 0.0,
		"damage_reduced": 0.0,
	}

static func _get_side(combat: Dictionary, entity_id: String, player: Dictionary, enemies: Dictionary) -> Dictionary:
	if entity_id == str(combat["player"]["id"]):
		return player
	if entity_id == str(combat["enemy"]["id"]):
		return enemies
	push_error("Combattant %s inconnu dans le combat %d" % [entity_id, int(combat["combat_index"])])
	return {}

static func _aggregate_stats(result: Dictionary) -> Dictionary:
	var player: Dictionary = _create_side_stats()
	var enemies: Dictionary = _create_side_stats()
	var rounds: int = 0
	for combat in result.get("combats", []):
		rounds += int(combat["rounds"])
		for event in combat.get("events", []):
			var attacker: Dictionary = _get_side(combat, str(event["attacker_id"]), player, enemies)
			if attacker.is_empty():
				return {}
			attacker["attacks"] = int(attacker["attacks"]) + 1
			attacker["raw_damage"] = float(attacker["raw_damage"]) + float(event["raw_damage"])
			attacker["applied_damage"] = float(attacker["applied_damage"]) + float(event["amount"])
			if bool(event["critical"]):
				attacker["critical_hits"] = int(attacker["critical_hits"]) + 1
				attacker["critical_damage"] = float(attacker["critical_damage"]) + float(event["amount"])
			var defender: Dictionary = _get_side(combat, str(event["defender_id"]), player, enemies)
			if defender.is_empty():
				return {}
			defender["damage_taken"] = float(defender["damage_taken"]) + float(event["amount"])
			defender["damage_reduced"] = float(defender["damage_reduced"]) + maxf(0.0, float(event["raw_damage"]) - float(event["amount"]))
	return {"player": player, "enemies": enemies, "rounds": rounds}

static func is_boss_timeout(floor: Dictionary, result: Dictionary) -> bool:
	var combats: Array = result.get("combats", [])
	if combats.is_empty() or result.get("status", "") != "defeat":
		return false
	var last_combat: Dictionary = combats[-1]
	return last_combat["enemy"]["id"] == floor["boss"]["id"] \
		and int(last_combat["rounds"]) == int(floor["boss"]["round_limit"]) \
		and float(last_combat["player"]["hp"]) > 0.0 \
		and float(last_combat["enemy"]["hp"]) > 0.0

static func _format_number(value: float) -> String:
	if value == floor(value):
		return str(int(value))
	return str(value)

static func _create_assessment(status: String, boss_timeout: bool, player: Dictionary, rounds: int, player_hp: float, player_max_hp: float) -> Array:
	var notes: Array = []
	if status == "victory":
		notes.append("Victoire arrachée : le build passe, mais la survie reste juste." if player_hp / player_max_hp < 0.35 else "Build validé : les PV et la mitigation ont suffi pour terminer l’étage.")
	elif boss_timeout:
		notes.append("DPS insuffisant : augmente les dégâts, les critiques ou la Hâte avant de retenter le boss.")
	else:
		notes.append("Survie insuffisante : renforce l’Endurance, l’armure ou les soins avant le boss.")
	var bonus_attacks: int = int(player["attacks"]) - rounds
	notes.append("Hâte rentable : %d attaque(s) supplémentaire(s) pendant l’étage." % bonus_attacks if bonus_attacks > 0 else "Hâte non activée : aucun palier franchi pendant cet étage.")
	if int(player["critical_hits"]) == 0:
		notes.append("Aucun critique : la Chance et l’Agilité restent à optimiser.")
	else:
		notes.append("%d critique(s) pour %s dégâts critiques infligés." % [int(player["critical_hits"]), _format_number(float(player["critical_damage"]))])
	if float(player["damage_reduced"]) > 0.0:
		notes.append("Défense utile : %s dégâts réduits grâce à la mitigation." % _format_number(float(player["damage_reduced"])))
	else:
		notes.append("Défense à revoir : aucune réduction de dégâts enregistrée.")
	return notes

static func create_run_journal_page(floor: Dictionary, result: Dictionary, level_before: Variant, xp_before: Variant) -> Dictionary:
	if not Types.is_integer(level_before) or int(level_before) < 1 or not Types.is_integer(xp_before) or int(xp_before) < 0 or int(xp_before) >= XP_PER_LEVEL:
		push_error("Progression de niveau invalide")
		return {}
	var combats: Array = result.get("combats", [])
	var selected_combat: Dictionary = {}
	for index in range(combats.size() - 1, -1, -1):
		if float(combats[index]["enemy"]["hp"]) == 0.0:
			selected_combat = combats[index]
			break
	if selected_combat.is_empty() and not combats.is_empty():
		selected_combat = combats[-1]
	if selected_combat.is_empty():
		push_error("Aucun combat à ajouter au carnet")
		return {}
	var aggregate: Dictionary = _aggregate_stats(result)
	if aggregate.is_empty():
		return {}
	var player: Dictionary = aggregate["player"]
	var rounds: int = int(aggregate["rounds"])
	var boss_timeout: bool = is_boss_timeout(floor, result)
	var victories: int = 0
	for combat in combats:
		if combat["status"] == "victory":
			victories += 1
	var experience_gained: int = victories * XP_PER_ENEMY
	var total_xp: int = int(xp_before) + experience_gained
	var level_after: int = int(level_before) + floori(float(total_xp) / XP_PER_LEVEL)
	var xp_after: int = total_xp % XP_PER_LEVEL
	return {
		"depth": int(floor["depth"]),
		"status": result["status"],
		"boss_timeout": boss_timeout,
		"rounds": rounds,
		"player": player,
		"enemies": aggregate["enemies"],
		"player_hp": float(result["player"]["hp"]),
		"player_max_hp": float(result["player"]["max_hp"]),
		"enemy_id": selected_combat["enemy"]["id"],
		"enemy_name": selected_combat["enemy"]["name"],
		"assessment": _create_assessment(result["status"], boss_timeout, player, rounds, float(result["player"]["hp"]), float(result["player"]["max_hp"])),
		"level_before": int(level_before),
		"xp_before": int(xp_before),
		"level_after": level_after,
		"xp_after": xp_after,
		"experience_gained": experience_gained,
		"leveled_up": level_after > int(level_before),
	}
