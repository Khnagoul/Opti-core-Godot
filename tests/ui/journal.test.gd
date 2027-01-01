extends RefCounted

const FloorScenario = preload("res://scripts/domain/progression/floor-scenario.gd")
const RunFloor = preload("res://scripts/domain/progression/run-floor.gd")
const Journal = preload("res://scripts/ui/journal.gd")

static func _opponent(id: String, max_hp: float, base_damage: float) -> Dictionary:
	return {"id": id, "name": id, "max_hp": max_hp, "base_damage": base_damage, "damage_type": "melee", "stats": {}}

static func _floor() -> Dictionary:
	var boss: Dictionary = _opponent("boss", 10.0, 4.0)
	boss["name"] = "Boss"
	boss["round_limit"] = 3
	return {"depth": 1, "combats": [_opponent("combat-1", 10.0, 2.0), _opponent("combat-2", 10.0, 3.0)], "boss": boss}

static func run(t) -> void:
	var floor: Dictionary = _floor()
	var build: Dictionary = FloorScenario.create_base_floor_build()
	var healing_options: Dictionary = t.options()
	healing_options["healing_between_combats"] = 10.0
	var result: Dictionary = RunFloor.run_floor(floor, build, healing_options)
	var frames: Array = Journal.create_journal_frames(result, 10.0)
	t.check(result["status"] == "victory" and frames.size() == 9, "Neuf frames reconstruites")
	var actual_hp: Array = []
	for frame in frames:
		actual_hp.append([float(frame["player_hp"]), float(frame["enemy_hp"])])
	var expected_hp: Array = [[60.0, 5.0], [58.0, 5.0], [58.0, 0.0], [60.0, 5.0], [57.0, 5.0], [57.0, 0.0], [60.0, 5.0], [56.0, 5.0], [56.0, 0.0]]
	t.check(actual_hp == expected_hp, "PV reconstruits après chaque événement avec soins")
	t.check(t.values(frames, "event").size() == 9, "Événements conservés dans les frames")
	var combat_indices: Array = []
	for frame in frames:
		combat_indices.append(int(frame["event"]["combat_index"]))
	t.check(combat_indices == [1, 1, 1, 2, 2, 2, 3, 3, 3], "Index des combats dans le rejeu")
	t.check(float(frames[-1]["player_hp"]) == float(result["player"]["hp"]) and float(frames[-1]["enemy_hp"]) == float(result["combats"][-1]["enemy"]["hp"]), "Derniers PV identiques au résultat")

	var attrition: Dictionary = RunFloor.run_floor(floor, build, t.options())
	t.check(Journal.get_combat_start_player_hp(result, 1, 10.0) == 60.0 and Journal.get_combat_start_player_hp(result, 2, 10.0) == 60.0 and Journal.get_combat_start_player_hp(result, 3, 10.0) == 60.0, "PV de départ avec soins")
	t.check(Journal.get_combat_start_player_hp(attrition, 2, 0.0) == 58.0 and Journal.get_combat_start_player_hp(attrition, 3, 0.0) == 55.0, "PV de départ sans soins")
