extends RefCounted

const Floors = preload("res://scripts/domain/progression/floors.gd")
const FloorScenario = preload("res://scripts/domain/progression/floor-scenario.gd")
const RunFloor = preload("res://scripts/domain/progression/run-floor.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")

static func _opponent(id: String, max_hp: float, base_damage: float = 1.0) -> Dictionary:
	return {"id": id, "name": id, "max_hp": max_hp, "base_damage": base_damage, "damage_type": "melee", "stats": {}}

static func _boss(max_hp: float, base_damage: float = 1.0, round_limit: int = 3) -> Dictionary:
	var boss: Dictionary = _opponent("boss", max_hp, base_damage)
	boss["name"] = "Boss"
	boss["round_limit"] = round_limit
	return boss

static func _floor(combats: Array, boss: Variant = null) -> Dictionary:
	return {"depth": 1, "combats": combats, "boss": _boss(5.0) if boss == null else boss}

static func run(t) -> void:
	var base: Dictionary = FloorScenario.create_base_floor_build()
	var combats: Array = []
	for index in range(1, 6):
		combats.append(_opponent("combat-%d" % index, 5.0))
	var floor: Dictionary = _floor(combats, _boss(10.0, 2.0))
	var result: Dictionary = RunFloor.run_floor(floor, base, t.options())
	t.check(result["status"] == "victory" and int(result["depth"]) == 1 and result["combats"].size() == 6, "Cinq combats puis le boss")
	t.check(t.values(result["combats"], "rounds") == [1, 1, 1, 1, 1, 2], "Rounds de la séquence variable")
	var enemy_ids: Array = []
	for combat in result["combats"]:
		enemy_ids.append(combat["enemy"]["id"])
	t.check(enemy_ids == ["combat-1", "combat-2", "combat-3", "combat-4", "combat-5", "boss"], "Ordre des adversaires")
	t.check(float(result["player"]["hp"]) == 58.0, "PV après la séquence variable")
	t.check(t.values(result["events"], "combat_index") == [1, 2, 3, 4, 5, 6, 6, 6], "Index des événements de l’étage")

	var healing_floor: Dictionary = _floor([_opponent("combat-1", 10.0, 2.0), _opponent("combat-2", 10.0, 3.0)], _boss(10.0, 4.0))
	var without_healing: Dictionary = RunFloor.run_floor(healing_floor, base, t.options())
	var healing_options: Dictionary = t.options()
	healing_options["healing_between_combats"] = 10.0
	var with_healing: Dictionary = RunFloor.run_floor(healing_floor, base, healing_options)
	t.check(without_healing["status"] == "victory" and t.combat_player_hp(without_healing["combats"]) == [58.0, 55.0, 51.0], "Attrition sans soins")
	t.check(float(without_healing["player"]["hp"]) == 51.0, "PV finaux sans soins")
	t.check(with_healing["status"] == "victory" and t.combat_player_hp(with_healing["combats"]) == [58.0, 57.0, 56.0], "Attrition avec soins")
	t.check(float(with_healing["player"]["hp"]) == 56.0 and float(with_healing["player"]["hp"]) <= float(with_healing["player"]["max_hp"]), "PV finaux plafonnés avec soins")

	var defeat_floor: Dictionary = _floor([_opponent("combat-1", 5.0), _opponent("combat-2", 10.0, 1000.0), _opponent("combat-3", 5.0)])
	var defeat: Dictionary = RunFloor.run_floor(defeat_floor, base, t.options())
	t.check(defeat["status"] == "defeat" and defeat["combats"].size() == 2, "Séquence arrêtée après défaite")
	t.check(t.values(defeat["combats"], "status") == ["victory", "defeat"] and float(defeat["player"]["hp"]) == 0.0, "Statuts de la défaite d’étage")
	var has_third: bool = false
	for event in defeat["events"]:
		if int(event["combat_index"]) == 3:
			has_third = true
	t.check(not has_third, "Aucun combat suivant après la défaite")

	var timeout_floor: Dictionary = _floor([_opponent("combat-1", 5.0)], _boss(100.0, 1.0, 2))
	var timeout: Dictionary = RunFloor.run_floor(timeout_floor, base, t.options())
	var boss_result: Dictionary = timeout["combats"][-1]
	t.check(timeout["status"] == "defeat" and timeout["combats"].size() == 2, "Échec du boss à sa limite de rounds")
	t.check(boss_result["status"] == "defeat" and int(boss_result["rounds"]) == 2, "Rounds du boss à la limite")
	t.check(float(boss_result["player"]["hp"]) == 58.0 and float(boss_result["enemy"]["hp"]) == 90.0 and float(timeout["player"]["hp"]) == 58.0, "État après échec du boss")

	var optimized: Dictionary = FloorScenario.create_optimized_floor_build()
	var stats_floor: Dictionary = _floor([_opponent("combat-1", 1.0)], _boss(1.0))
	var stats_result: Dictionary = RunFloor.run_floor(stats_floor, optimized, t.options())
	t.check(stats_result["status"] == "victory" and float(stats_result["player"]["max_hp"]) == 170.0 and float(stats_result["player"]["hp"]) == 170.0, "PV du build optimisé dans runFloor")
	t.check(Stats.get_effective_stat(stats_result["player"]["stats"], "strength") == 14.0 and Stats.get_effective_stat(stats_result["player"]["stats"], "stamina") == 28.0, "Stats du build dans runFloor")

	var calibrated: Dictionary = Floors.create_floor(1, optimized)
	var healed_options: Dictionary = t.options()
	healed_options["healing_between_combats"] = 1000.0
	var healed: Dictionary = RunFloor.run_floor(calibrated, optimized, healed_options)
	var attrition: Dictionary = RunFloor.run_floor(calibrated, optimized, t.options())
	t.check(healed["combats"].size() == 4 and attrition["combats"].size() == 4, "Étage calibré avec trois combats et un boss")
	var expected_ids: Array = t.values(calibrated["combats"], "id")
	expected_ids.append(calibrated["boss"]["id"])
	var actual_ids: Array = []
	for combat in healed["combats"]:
		actual_ids.append(combat["enemy"]["id"])
	t.check(actual_ids == expected_ids, "Ordre de l’étage calibré")
	t.check(healed["status"] == "victory" and float(healed["combats"][-1]["enemy"]["hp"]) == 0.0 and int(healed["combats"][-1]["rounds"]) <= int(calibrated["boss"]["round_limit"]), "Boss calibré vaincu avec soins")
	t.check(float(attrition["player"]["hp"]) < float(healed["player"]["hp"]), "Attrition inférieure aux PV avec soins")
