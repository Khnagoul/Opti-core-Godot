extends RefCounted

const FloorScenario = preload("res://scripts/domain/progression/floor-scenario.gd")
const RunFloor = preload("res://scripts/domain/progression/run-floor.gd")
const RunJournal = preload("res://scripts/domain/progression/run-journal.gd")
const Content = preload("res://data/content.gd")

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
	var xp_floor: Dictionary = _floor([_opponent("combat-1", 1.0), _opponent("combat-2", 1.0), _opponent("combat-3", 1.0)], _boss(1.0))
	var xp_result: Dictionary = RunFloor.run_floor(xp_floor, base, t.options())
	var xp_page: Dictionary = RunJournal.create_run_journal_page(xp_floor, xp_result, 1, 10)
	t.check(xp_result["status"] == "victory", "Run de progression victorieuse")
	t.check(int(xp_page["level_before"]) == 1 and int(xp_page["xp_before"]) == 10, "Progression initiale du carnet")
	t.check(int(xp_page["level_after"]) == 2 and int(xp_page["xp_after"]) == 20, "Montée de niveau et EXP restantes")
	t.check(int(xp_page["experience_gained"]) == 40 and bool(xp_page["leveled_up"]), "40 EXP gagnés et niveau supérieur")
	t.check(int(xp_page["rounds"]) == 4, "Rounds agrégés dans le carnet")

	var aggregate_floor: Dictionary = _floor([_opponent("combat-1", 10.0, 2.0), _opponent("combat-2", 10.0, 3.0)], _boss(10.0, 4.0))
	var aggregate_result: Dictionary = RunFloor.run_floor(aggregate_floor, base, t.options())
	var aggregate_page: Dictionary = RunJournal.create_run_journal_page(aggregate_floor, aggregate_result, 1, 10)
	var player: Dictionary = aggregate_page["player"]
	var enemies: Dictionary = aggregate_page["enemies"]
	t.check(float(aggregate_result["player"]["hp"]) == 51.0 and int(aggregate_page["rounds"]) == 6, "Attrition et rounds du bilan")
	t.check(int(player["attacks"]) == 6 and float(player["raw_damage"]) == 30.0 and float(player["applied_damage"]) == 30.0, "Attaques et dégâts du joueur")
	t.check(int(player["critical_hits"]) == 0 and float(player["critical_damage"]) == 0.0 and float(player["damage_taken"]) == 9.0 and float(player["damage_reduced"]) == 0.0, "Critiques et dégâts subis du joueur")
	t.check(int(enemies["attacks"]) == 3 and float(enemies["raw_damage"]) == 9.0 and float(enemies["applied_damage"]) == 9.0 and float(enemies["damage_taken"]) == 30.0, "Statistiques cumulées des ennemis")

	var haste_build: Dictionary = base.duplicate(true)
	haste_build["base_stats"] = [Content.bonus("haste_rating", 20.0)]
	var timeout_floor: Dictionary = _floor([_opponent("combat-1", 5.0)], _boss(100.0, 0.0, 1))
	var timeout_result: Dictionary = RunFloor.run_floor(timeout_floor, haste_build, t.crit_options())
	var timeout_page: Dictionary = RunJournal.create_run_journal_page(timeout_floor, timeout_result, 1, 10)
	var timeout_player: Dictionary = timeout_page["player"]
	t.check(timeout_result["status"] == "defeat" and float(timeout_result["combats"][0]["enemy"]["hp"]) == 0.0 and float(timeout_result["combats"][1]["enemy"]["hp"]) == 84.0, "Timeout du boss après un premier combat gagné")
	t.check(int(timeout_player["attacks"]) == 3 and int(timeout_page["rounds"]) == 2, "Attaques de Hâte comptabilisées")
	t.check(int(timeout_player["critical_hits"]) == 3 and float(timeout_player["critical_damage"]) == 24.0 and int(timeout_player["attacks"]) - int(timeout_page["rounds"]) == 1, "Critiques et attaque bonus")
	t.check(bool(timeout_page["boss_timeout"]) and float(timeout_page["enemies"]["damage_taken"]) == 24.0 and float(timeout_player["damage_taken"]) == 1.0, "Timeout et dégâts des deux côtés")

	var defeat_floor: Dictionary = _floor([_opponent("combat-1", 5.0), _opponent("combat-2", 10.0, 1000.0), _opponent("combat-3", 5.0)])
	var defeat_result: Dictionary = RunFloor.run_floor(defeat_floor, base, t.options())
	var defeat_page: Dictionary = RunJournal.create_run_journal_page(defeat_floor, defeat_result, 1, 10)
	t.check(defeat_result["status"] == "defeat" and defeat_result["combats"].size() == 2, "Défaite avant le troisième combat")
	t.check(defeat_page["status"] == "defeat" and not bool(defeat_page["boss_timeout"]) and defeat_page["enemy_id"] == "combat-1", "Dernier ennemi vaincu sélectionné")
	t.check(int(defeat_page["xp_after"]) == 20, "EXP conservée après une défaite")
	var has_survival_note: bool = false
	for note in defeat_page["assessment"]:
		if str(note).contains("Survie insuffisante"):
			has_survival_note = true
	t.check(has_survival_note, "Conseil de survie dans le bilan")
