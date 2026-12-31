extends RefCounted

const Floors = preload("res://scripts/domain/progression/floors.gd")
const FloorScenario = preload("res://scripts/domain/progression/floor-scenario.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const Content = preload("res://data/content.gd")

static func _extended_profiles() -> Array:
	var profiles: Array = Floors.FLOOR_COMBAT_PROFILES.duplicate(true)
	profiles.append({"target_rounds": 5, "armor": 30.0, "damage_ratio": 0.11})
	profiles.append({"target_rounds": 6, "armor": 40.0, "damage_ratio": 0.14})
	return profiles

static func run(t) -> void:
	var optimized: Dictionary = FloorScenario.create_optimized_floor_build()
	var deeper: Dictionary = FloorScenario.create_deeper_optimized_floor_build()
	var floor: Dictionary = Floors.create_floor(1, optimized)
	t.check(Floors.FLOOR_COMBAT_COUNT == 3 and int(floor["depth"]) == 1 and floor["combats"].size() == 3, "Étage de trois combats")
	t.check(t.values(floor["combats"], "id") == ["etage-1-combat-1", "etage-1-combat-2", "etage-1-combat-3"], "Identifiants des combats")
	t.check(floor["boss"]["id"] == "etage-1-boss" and int(floor["boss"]["round_limit"]) == 10, "Boss et limite de rounds")

	var extended: Dictionary = Floors.create_floor(1, optimized, Floors.DEFAULT_FLOOR_BALANCE, _extended_profiles())
	t.check(extended["combats"].size() == 5, "Profils personnalisés à cinq combats")
	t.check(t.values(extended["combats"], "id") == ["etage-1-combat-1", "etage-1-combat-2", "etage-1-combat-3", "etage-1-combat-4", "etage-1-combat-5"], "Identifiants des cinq combats")
	for index in [3, 4]:
		t.check(float(extended["combats"][index]["max_hp"]) > float(extended["combats"][index - 1]["max_hp"]), "PV croissants du combat %d" % (index + 1))
		t.check(float(extended["combats"][index]["base_damage"]) > float(extended["combats"][index - 1]["base_damage"]), "Dégâts croissants du combat %d" % (index + 1))

	t.check(t.values(floor["combats"], "max_hp") == [21.0, 29.0, 35.0], "PV calibrés de l’étage 1")
	for index in range(1, floor["combats"].size()):
		t.check(float(floor["combats"][index]["max_hp"]) > float(floor["combats"][index - 1]["max_hp"]), "Difficulté en PV du combat %d" % (index + 1))
		t.check(float(floor["combats"][index]["base_damage"]) > float(floor["combats"][index - 1]["base_damage"]), "Difficulté en dégâts du combat %d" % (index + 1))
		t.check(Stats.get_effective_stat(floor["combats"][index]["stats"], "armor") > Stats.get_effective_stat(floor["combats"][index - 1]["stats"], "armor"), "Armure croissante du combat %d" % (index + 1))

	var second: Dictionary = Floors.descend_floor(floor, deeper)
	t.check(int(second["depth"]) == 2 and t.values(second["combats"], "max_hp") == [50.0, 65.0, 77.0], "Descente vers l’étage 2")
	for index in range(Floors.FLOOR_COMBAT_COUNT):
		t.check(float(second["combats"][index]["max_hp"]) > float(floor["combats"][index]["max_hp"]) and float(second["combats"][index]["base_damage"]) > float(floor["combats"][index]["base_damage"]), "Combat %d plus difficile à l’étage 2" % (index + 1))
	t.check(float(second["boss"]["max_hp"]) > float(floor["boss"]["max_hp"]) and float(second["boss"]["base_damage"]) > float(floor["boss"]["base_damage"]), "Boss plus difficile à l’étage 2")
	t.check(Floors.get_boss_required_dps(second["boss"]) > Floors.get_boss_required_dps(floor["boss"]), "DPS requis plus élevé à l’étage 2")

	var extended_second: Dictionary = Floors.descend_floor(floor, deeper, Floors.DEFAULT_FLOOR_BALANCE, _extended_profiles())
	t.check(extended_second["combats"].size() == 5, "Ajout de combats en descendant")
	for index in range(extended_second["combats"].size()):
		var previous: Dictionary = floor["combats"][mini(index, floor["combats"].size() - 1)]
		t.check(float(extended_second["combats"][index]["max_hp"]) > float(previous["max_hp"]) and float(extended_second["combats"][index]["base_damage"]) > float(previous["base_damage"]), "Combat étendu %d plus difficile" % (index + 1))
	var stronger: Dictionary = deeper.duplicate(true)
	stronger["base_stats"] = [Content.bonus("strength", 100.0), Content.bonus("stamina", 100.0)]
	var stronger_floor: Dictionary = Floors.descend_floor(extended_second, stronger, Floors.DEFAULT_FLOOR_BALANCE, _extended_profiles())
	t.check(stronger_floor["combats"].size() == 5, "Conservation de cinq combats avec un build plus fort")

	var snapshot: Dictionary = Floors.create_floor_player_snapshot(optimized)
	var damage: Dictionary = Combat.calculate_damage(float(snapshot["base_damage"]), snapshot["damage_type"], snapshot["stats"])
	t.check(Stats.get_effective_stat(snapshot["stats"], "strength") == 14.0 and Stats.get_effective_stat(snapshot["stats"], "stamina") == 28.0, "Stats du build optimisé")
	t.check(Stats.get_effective_stat(snapshot["stats"], "armor") == 20.0 and float(snapshot["max_hp"]) == 170.0, "Armure et PV du build optimisé")
	t.check(float(damage["raw_damage"]) == 10.0, "Dégâts bruts du build optimisé")
	t.near(float(damage["expected_round_damage"]), 10.3968, 0.0001, "DPS brut du build optimisé")

	var check: Dictionary = Floors.evaluate_boss_check(optimized, floor["boss"])
	t.check(float(floor["boss"]["max_hp"]) == 77.0, "77 PV pour le boss de l’étage 1")
	t.near(float(check["required_dps"]), 7.7, 0.0001, "DPS requis du boss 1")
	t.near(float(check["player_dps"]), 7.997538, 0.0001, "DPS du build contre le boss 1")
	t.check(float(check["dps_ratio"]) > 1.03 and float(check["dps_ratio"]) < 1.06, "Marge de DPS d’environ 5 %")
	t.check(int(check["rounds_to_kill"]) == 10, "Rounds nécessaires contre le boss 1")
	t.near(float(check["remaining_hp"]), 8.5, 0.0001, "PV restants contre le boss 1")
	t.check(bool(check["passes_dps"]) and bool(check["passes_survival"]) and bool(check["passes"]), "Build optimisé validé contre le boss 1")

	var base_check: Dictionary = Floors.evaluate_boss_check(FloorScenario.create_base_floor_build(), floor["boss"])
	var under_check: Dictionary = Floors.evaluate_boss_check(FloorScenario.create_underoptimized_floor_build(), floor["boss"])
	t.check(not bool(base_check["passes_dps"]) and not bool(base_check["passes_survival"]) and not bool(base_check["passes"]), "Build de base refusé par le boss")
	t.check(float(base_check["dps_ratio"]) < 1.0 and int(base_check["rounds_to_kill"]) > int(floor["boss"]["round_limit"]), "DPS insuffisant du build de base")
	t.check(not bool(under_check["passes_dps"]) and not bool(under_check["passes"]) and float(under_check["dps_ratio"]) < 1.0, "Build insuffisamment optimisé refusé")

	var deeper_snapshot: Dictionary = Floors.create_floor_player_snapshot(deeper)
	var deeper_check: Dictionary = Floors.evaluate_boss_check(deeper, second["boss"])
	var previous_check: Dictionary = Floors.evaluate_boss_check(optimized, second["boss"])
	t.check(float(deeper_snapshot["max_hp"]) == 445.0 and Stats.get_effective_stat(deeper_snapshot["stats"], "armor") == 50.0, "PV et armure du build approfondi")
	t.check(Stats.get_effective_stat(deeper_snapshot["stats"], "haste_rating") == 24.0, "Hâte du build approfondi")
	t.check(float(second["boss"]["max_hp"]) == 121.0, "121 PV pour le boss de l’étage 2")
	t.near(float(deeper_check["required_dps"]), 12.1, 0.0001, "DPS requis du boss 2")
	t.check(float(deeper_check["dps_ratio"]) > 1.03 and float(deeper_check["dps_ratio"]) < 1.06 and int(deeper_check["rounds_to_kill"]) == 10, "Marge et rounds contre le boss 2")
	t.near(float(deeper_check["remaining_hp"]), 22.25, 0.0001, "PV restants contre le boss 2")
	t.check(bool(deeper_check["passes"]) and not bool(previous_check["passes"]), "Nouveau build requis pour le boss 2")
