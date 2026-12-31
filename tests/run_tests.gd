extends SceneTree

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")
const Scenario = preload("res://scripts/domain/combat/scenario.gd")
const Content = preload("res://data/content.gd")

var _checks: int = 0
var _failures: int = 0

func _initialize() -> void:
	_run_tests()
	if _failures == 0:
		print("OK — %d vérifications GDScript réussies" % _checks)
		quit(0)
	else:
		printerr("ÉCHEC — %d échec(s) sur %d vérifications" % [_failures, _checks])
		quit(1)

func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("PASS — " + message)
	else:
		_failures += 1
		printerr("FAIL — " + message)

func _check_near(actual: float, expected: float, tolerance: float, message: String) -> void:
	_check(absf(actual - expected) <= tolerance, "%s (attendu : %f, obtenu : %f)" % [message, expected, actual])

func _no_crit() -> float:
	return 0.99

func _values(items: Array, key: String) -> Array:
	var values: Array = []
	for item in items:
		values.append(item[key])
	return values

func _combat_player_hp(combats: Array) -> Array:
	var values: Array = []
	for combat in combats:
		values.append(float(combat["player"]["hp"]))
	return values

func _run_tests() -> void:
	var build: Dictionary = Scenario.create_base_test_build()
	var player: Dictionary = CombatEngine.create_player_combatant(build)
	var damage: Dictionary = Combat.calculate_damage(float(player["base_damage"]), player["damage_type"], player["stats"])
	_check_near(Stats.get_flat_stat(player["stats"], "strength"), 8.0, 0.0001, "Force du build de référence")
	_check_near(Stats.get_flat_stat(player["stats"], "stamina"), 6.0, 0.0001, "Endurance du build de référence")
	_check_near(float(player["max_hp"]), 60.0, 0.0001, "PV du build de référence")
	_check_near(float(damage["raw_damage"]), 5.0, 0.0001, "Dégâts bruts de référence")
	_check_near(float(damage["crit_chance"]), 0.05, 0.0001, "Chance de critique de référence")
	_check_near(float(damage["crit_multiplier"]), 1.58, 0.0001, "Multiplicateur de critique de référence")
	_check_near(float(damage["expected_round_damage"]), 5.145, 0.0001, "DPS de référence")
	_check_near(Scenario.base_test_dps(), 5.145, 0.0001, "DPS exposé par le scénario")

	var encounter: Dictionary = Scenario.create_encounter()
	_check(_values(encounter["enemies"], "max_hp") == [15.0, 19.0, 23.0], "PV des trois ennemis calibrés")
	_check(_values(encounter["enemies"], "base_damage") == [2.0, 3.0, 4.0], "Dégâts des trois ennemis calibrés")

	var options: Dictionary = {"random": Callable(self, "_no_crit")}
	var result: Dictionary = CombatEngine.run_encounter(build, encounter, options)
	_check(result["status"] == "victory", "La rencontre de référence est une victoire")
	_check(_values(result["combats"], "rounds") == [3, 4, 5], "Rounds des trois combats")
	_check(_combat_player_hp(result["combats"]) == [56.0, 47.0, 31.0], "PV conservés entre les combats")
	_check_near(float(result["player"]["hp"]), 31.0, 0.0001, "PV finaux de la rencontre")
	var valid_hp: bool = true
	for event in result["events"]:
		if float(event["defender_hp"]) < 0.0:
			valid_hp = false
	_check(valid_hp, "Aucun événement ne descend sous 0 PV")

	var healing_options: Dictionary = options.duplicate()
	healing_options["healing_between_combats"] = 10.0
	var healing_result: Dictionary = CombatEngine.run_encounter(build, encounter, healing_options)
	_check(_combat_player_hp(healing_result["combats"]) == [56.0, 51.0, 44.0], "Soins plafonnés entre les combats")
	_check_near(float(healing_result["player"]["hp"]), 44.0, 0.0001, "PV finaux avec soins")

	var defeat_encounter: Dictionary = encounter.duplicate(true)
	defeat_encounter["enemies"][1]["base_damage"] = 1000.0
	var defeat_result: Dictionary = CombatEngine.run_encounter(build, defeat_encounter, options)
	_check(defeat_result["status"] == "defeat", "Une défaite est correctement retournée")
	_check(defeat_result["combats"].size() == 2, "La rencontre s’arrête après la défaite")
	_check(_values(defeat_result["combats"], "status") == ["victory", "defeat"], "Statuts victoire puis défaite")
	_check_near(float(defeat_result["player"]["hp"]), 0.0, 0.0001, "PV à zéro après la défaite")
	var has_third_combat: bool = false
	for event in defeat_result["events"]:
		if int(event["combat_index"]) == 3:
			has_third_combat = true
	_check(not has_third_combat, "Aucun événement du troisième combat après la défaite")

	var haste_cases: Array = [[0.0, 1], [19.9, 1], [20.0, 2], [50.0, 3], [100.0, 4], [200.0, 5], [500.0, 5]]
	for test_case in haste_cases:
		var haste_stats: Dictionary = {"haste_rating": {"flat": test_case[0], "percent": 0.0}}
		var profile: Dictionary = Stats.get_haste_attack_profile(haste_stats)
		_check(int(profile["total_attacks"]) == int(test_case[1]), "Hâte %s → %d attaque(s)" % [test_case[0], test_case[1]])

	var all_stats: Dictionary = Stats.calculate_stats([[Content.bonus("all_stats", 2.0), Content.bonus("strength", 1.0)]])
	_check_near(Stats.get_flat_stat(all_stats, "strength"), 3.0, 0.0001, "all_stats ajoute aux stats existantes")
	_check_near(Stats.get_flat_stat(all_stats, "stamina"), 2.0, 0.0001, "all_stats ajoute aux autres stats principales")

	var without_gem: Dictionary = CombatEngine.create_player_combatant(Scenario.create_build("lame-rouillee", ""))
	_check_near(float(without_gem["max_hp"]), 30.0, 0.0001, "Build sans gemme")
	_check_near(Stats.get_flat_stat(without_gem["stats"], "strength"), 2.0, 0.0001, "Force sans gemme")
