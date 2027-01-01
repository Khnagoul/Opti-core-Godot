extends RefCounted

const RunScenario = preload("res://scripts/domain/progression/run-scenario.gd")
const Floors = preload("res://scripts/domain/progression/floors.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const RunFloor = preload("res://scripts/domain/progression/run-floor.gd")

static func run(t) -> void:
	var initial: Dictionary = RunScenario.prepare_initial_run()
	var second: Dictionary = RunScenario.prepare_next_run_floor(initial["floor"])
	var third: Dictionary = RunScenario.prepare_next_run_floor(second["floor"])
	t.check(int(initial["floor"]["depth"]) == 1 and int(second["floor"]["depth"]) == 2 and int(third["floor"]["depth"]) == 3, "Préparation des étages 1, 2 et 3")
	t.check(float(second["floor"]["combats"][0]["max_hp"]) > float(initial["floor"]["combats"][0]["max_hp"]), "Premier combat plus difficile à l’étage 2")
	t.check(float(third["floor"]["boss"]["max_hp"]) > float(second["floor"]["boss"]["max_hp"]), "Boss plus difficile à l’étage 3")
	var second_hp: float = float(Floors.create_floor_player_snapshot(second["build"])["max_hp"])
	var third_hp: float = float(Floors.create_floor_player_snapshot(third["build"])["max_hp"])
	t.check(third_hp > second_hp, "PV de référence croissants pendant la run")

	var second_snapshot: Dictionary = Floors.create_floor_player_snapshot(RunScenario.create_run_build(2))
	var third_snapshot: Dictionary = Floors.create_floor_player_snapshot(RunScenario.create_run_build(3))
	t.check(Stats.get_effective_stat(third_snapshot["stats"], "strength") == Stats.get_effective_stat(second_snapshot["stats"], "strength") + 30.0, "Bonus de Force à partir de l’étage 3")
	t.check(Stats.get_effective_stat(third_snapshot["stats"], "stamina") == Stats.get_effective_stat(second_snapshot["stats"], "stamina") + 30.0, "Bonus d’Endurance à partir de l’étage 3")

	var runs: Array = [initial, second, third]
	for index in range(runs.size()):
		var current: Dictionary = runs[index]
		var result: Dictionary = RunFloor.run_floor(current["floor"], current["build"], t.options())
		t.check(result["status"] == "victory" and float(result["player"]["hp"]) > 0.0, "Étage %d victorieux sans soin ni critique" % (index + 1))
