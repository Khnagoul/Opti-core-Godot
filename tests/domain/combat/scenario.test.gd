extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")
const Scenario = preload("res://scripts/domain/combat/scenario.gd")

static func run(t) -> void:
	var build: Dictionary = Scenario.create_base_test_build()
	var player: Dictionary = CombatEngine.create_player_combatant(build)
	var damage: Dictionary = Combat.calculate_damage(float(player["base_damage"]), player["damage_type"], player["stats"])
	t.check(Stats.get_flat_stat(player["stats"], "strength") == 8.0 and Stats.get_flat_stat(player["stats"], "stamina") == 6.0, "Stats du build de référence")
	t.check(float(player["max_hp"]) == 60.0, "60 PV de référence")
	t.check(float(damage["raw_damage"]) == 5.0 and float(damage["crit_chance"]) == 0.05, "Dégâts et critique de référence")
	t.near(float(damage["crit_multiplier"]), 1.58, 0.0001, "Multiplicateur de référence")
	t.near(float(damage["expected_round_damage"]), 5.145, 0.0001, "DPS de référence")
	t.near(Scenario.base_test_dps(), 5.145, 0.0001, "DPS exposé par le scénario")

	var encounter: Dictionary = Scenario.create_encounter()
	t.check(encounter["enemies"].size() == 3, "Trois ennemis de référence")
	t.check(t.values(encounter["enemies"], "max_hp") == [15.0, 19.0, 23.0], "PV des ennemis calibrés")
	t.check(t.values(encounter["enemies"], "base_damage") == [2.0, 3.0, 4.0], "Dégâts des ennemis calibrés")
	var result: Dictionary = CombatEngine.run_encounter(build, encounter, t.options())
	t.check(result["status"] == "victory" and result["combats"].size() == 3, "Victoire sur les trois combats")
	t.check(t.values(result["combats"], "rounds") == [3, 4, 5], "Rounds de la rencontre de référence")
	t.check(t.combat_player_hp(result["combats"]) == [56.0, 47.0, 31.0], "PV conservés entre les combats")
	t.check(float(result["player"]["hp"]) == 31.0, "31 PV finaux")
	var valid_hp: bool = true
	for event in result["events"]:
		if float(event["defender_hp"]) < 0.0:
			valid_hp = false
	t.check(valid_hp, "Aucun PV négatif dans les événements")

	var healing_options: Dictionary = t.options()
	healing_options["healing_between_combats"] = 10.0
	var healed: Dictionary = CombatEngine.run_encounter(build, encounter, healing_options)
	t.check(t.combat_player_hp(healed["combats"]) == [56.0, 51.0, 44.0], "Soins plafonnés entre les combats")
	t.check(float(healed["player"]["hp"]) == 44.0, "PV finaux avec soins")

	var short_encounter: Dictionary = encounter.duplicate(true)
	short_encounter["enemies"] = encounter["enemies"].slice(0, 2)
	var short_result: Dictionary = CombatEngine.run_encounter(build, short_encounter, t.options())
	t.check(t.values(short_result["combats"], "rounds") == [3, 4] and float(short_result["player"]["hp"]) == 47.0, "Rencontre raccourcie")
	var long_encounter: Dictionary = encounter.duplicate(true)
	long_encounter["enemies"].append(encounter["enemies"][0].duplicate(true))
	var long_result: Dictionary = CombatEngine.run_encounter(build, long_encounter, t.options())
	t.check(t.values(long_result["combats"], "rounds") == [3, 4, 5, 3] and float(long_result["player"]["hp"]) == 27.0, "Rencontre allongée")

	var defeat_encounter: Dictionary = encounter.duplicate(true)
	defeat_encounter["enemies"][1]["base_damage"] = 1000.0
	var defeat: Dictionary = CombatEngine.run_encounter(build, defeat_encounter, t.options())
	t.check(defeat["status"] == "defeat" and defeat["combats"].size() == 2, "Arrêt immédiat après défaite")
	t.check(t.values(defeat["combats"], "status") == ["victory", "defeat"] and float(defeat["player"]["hp"]) == 0.0, "Statuts et PV de la défaite")
	var has_third: bool = false
	for event in defeat["events"]:
		if int(event["combat_index"]) == 3:
			has_third = true
	t.check(not has_third, "Aucun événement après la défaite")
