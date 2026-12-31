extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")

static func create_player_combatant(build: Dictionary, coefficients: Dictionary = {}) -> Dictionary:
	var weapon: Dictionary = {}
	for instance in build.get("equipment", []):
		var definition: Dictionary = instance.get("definition", {})
		if definition.get("category", "") == "weapon":
			weapon = definition
			break
	assert(not weapon.is_empty(), "Une arme est requise pour créer le joueur")
	assert(weapon.has("base_damage") and weapon.has("damage_type"), "L’arme doit définir ses dégâts et son type")
	var stats: Dictionary = Equipment.get_loadout_stats(build.get("equipment", []), build.get("base_stats", {}))
	var max_hp: float = Combat.calculate_max_health(stats, coefficients)
	return {
		"id": build.get("id", "player"),
		"name": build.get("name", "Joueur"),
		"side": "player",
		"max_hp": max_hp,
		"hp": max_hp,
		"stats": stats,
		"base_damage": float(weapon["base_damage"]),
		"damage_type": weapon["damage_type"],
	}

static func create_enemy_combatant(definition: Dictionary) -> Dictionary:
	var max_hp: float = float(definition.get("max_hp", 0.0))
	assert(is_finite(max_hp) and max_hp > 0.0, "PV invalides pour l’ennemi : " + str(definition.get("id", "")))
	return {
		"id": definition.get("id", "enemy"),
		"name": definition.get("name", "Ennemi"),
		"side": "enemy",
		"max_hp": max_hp,
		"hp": max_hp,
		"stats": definition.get("stats", {}).duplicate(true),
		"base_damage": float(definition.get("base_damage", 0.0)),
		"damage_type": definition.get("damage_type", "melee"),
	}

static func _perform_attack(attacker: Dictionary, defender: Dictionary, combat_index: int, round_index: int, attack_index: int, options: Dictionary) -> Dictionary:
	var coefficients: Dictionary = options.get("coefficients", {})
	var roll: float = randf()
	if options.has("random"):
		roll = float(options["random"].call())
	assert(is_finite(roll) and roll >= 0.0 and roll < 1.0, "Valeur aléatoire invalide")
	var breakdown: Dictionary = Combat.calculate_damage(float(attacker["base_damage"]), attacker["damage_type"], attacker["stats"], coefficients)
	var critical: bool = roll < float(breakdown["crit_chance"])
	var raw_damage: float = float(breakdown["raw_damage"])
	if critical:
		raw_damage *= float(breakdown["crit_multiplier"])
	var mitigated: float = Combat.apply_mitigation(raw_damage, attacker["damage_type"], defender["stats"], coefficients)
	var amount: int = maxi(1, int(round(mitigated)))
	var hp: float = maxf(0.0, float(defender["hp"]) - float(amount))
	var next_defender: Dictionary = defender.duplicate(true)
	next_defender["hp"] = hp
	var event: Dictionary = {
		"type": "attack",
		"combat_index": combat_index,
		"round": round_index,
		"attack_index": attack_index,
		"attacker_id": attacker["id"],
		"defender_id": defender["id"],
		"raw_damage": raw_damage,
		"amount": amount,
		"critical": critical,
		"defender_hp": hp,
	}
	return {"defender": next_defender, "events": [event]}

static func _perform_turn(attacker: Dictionary, defender: Dictionary, combat_index: int, round_index: int, options: Dictionary) -> Dictionary:
	var attacks: int = int(Stats.get_haste_attack_profile(attacker["stats"])["total_attacks"])
	var events: Array = []
	var current_defender: Dictionary = defender
	for attack_index in range(1, attacks + 1):
		if float(current_defender["hp"]) <= 0.0:
			break
		var result: Dictionary = _perform_attack(attacker, current_defender, combat_index, round_index, attack_index, options)
		current_defender = result["defender"]
		events.append_array(result["events"])
	return {"defender": current_defender, "events": events}

static func _create_result(combat_index: int, status: String, rounds: int, player: Dictionary, enemy: Dictionary, events: Array) -> Dictionary:
	return {
		"combat_index": combat_index,
		"status": status,
		"rounds": rounds,
		"player": player,
		"enemy": enemy,
		"events": events,
	}

static func run_combat(player: Dictionary, enemy: Dictionary, options: Dictionary = {}, combat_index: int = 1) -> Dictionary:
	assert(float(player["hp"]) > 0.0 and float(enemy["hp"]) > 0.0, "Un combat ne peut pas commencer à 0 PV")
	var max_rounds_value: Variant = options.get("max_rounds", 100)
	assert(Types.is_integer(max_rounds_value) and int(max_rounds_value) >= 1, "Le nombre maximum de rounds est invalide")
	var max_rounds: int = int(max_rounds_value)
	var current_player: Dictionary = player.duplicate(true)
	var current_enemy: Dictionary = enemy.duplicate(true)
	var events: Array = []
	for round_index in range(1, max_rounds + 1):
		var player_turn: Dictionary = _perform_turn(current_player, current_enemy, combat_index, round_index, options)
		current_enemy = player_turn["defender"]
		events.append_array(player_turn["events"])
		if float(current_enemy["hp"]) <= 0.0:
			return _create_result(combat_index, "victory", round_index, current_player, current_enemy, events)
		var enemy_turn: Dictionary = _perform_turn(current_enemy, current_player, combat_index, round_index, options)
		current_player = enemy_turn["defender"]
		events.append_array(enemy_turn["events"])
		if float(current_player["hp"]) <= 0.0:
			return _create_result(combat_index, "defeat", round_index, current_player, current_enemy, events)
	if options.get("on_timeout", "error") == "defeat":
		return _create_result(combat_index, "defeat", max_rounds, current_player, current_enemy, events)
	push_error("Combat non terminé après %d rounds" % max_rounds)
	return {}

static func run_encounter(build: Dictionary, encounter: Dictionary, options: Dictionary = {}) -> Dictionary:
	var enemies: Array = encounter.get("enemies", [])
	assert(not enemies.is_empty(), "Une rencontre doit contenir au moins 1 adversaire")
	var healing_value: Variant = options.get("healing_between_combats", 0.0)
	assert(Types.is_number(healing_value) and float(healing_value) >= 0.0, "Soin entre les combats invalide")
	var healing: float = float(healing_value)
	var player: Dictionary = create_player_combatant(build, options.get("coefficients", {}))
	var combats: Array = []
	var events: Array = []
	for index in range(enemies.size()):
		var enemy: Dictionary = create_enemy_combatant(enemies[index])
		var result: Dictionary = run_combat(player, enemy, options, index + 1)
		combats.append(result)
		events.append_array(result["events"])
		player = result["player"].duplicate(true)
		if result["status"] == "defeat":
			return {
				"encounter_id": encounter.get("id", ""),
				"status": "defeat",
				"combats": combats,
				"player": player,
				"events": events,
			}
		if index < enemies.size() - 1 and healing > 0.0:
			player["hp"] = minf(float(player["max_hp"]), float(player["hp"]) + healing)
	return {
		"encounter_id": encounter.get("id", ""),
		"status": "victory",
		"combats": combats,
		"player": player,
		"events": events,
	}
