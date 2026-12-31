extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")
const Scenario = preload("res://scripts/domain/combat/scenario.gd")
const Content = preload("res://data/content.gd")

static func _player(overrides: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {
		"id": "player", "name": "Joueur", "side": "player", "max_hp": 100.0, "hp": 100.0,
		"stats": {}, "base_damage": 5.0, "damage_type": "melee",
	}
	for key in overrides:
		result[key] = overrides[key]
	return result

static func _enemy(overrides: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {
		"id": "enemy", "name": "Ennemi", "side": "enemy", "max_hp": 20.0, "hp": 20.0,
		"stats": {}, "base_damage": 3.0, "damage_type": "melee",
	}
	for key in overrides:
		result[key] = overrides[key]
	return result

static func run(t) -> void:
	var initial_player: Dictionary = _player()
	var initial_enemy: Dictionary = _enemy()
	var result: Dictionary = CombatEngine.run_combat(initial_player, initial_enemy, t.options())
	t.check(result["status"] == "victory" and int(result["rounds"]) == 4, "Le joueur joue en premier et gagne au round 4")
	t.check(float(result["enemy"]["hp"]) == 0.0 and float(result["player"]["hp"]) == 91.0, "PV finaux du combat simple")
	t.check(t.values(result["events"], "attacker_id") == ["player", "enemy", "player", "enemy", "player", "enemy", "player"], "Ordre des attaquants")
	t.check(t.values(result["events"], "round") == [1, 1, 2, 2, 3, 3, 4], "Ordre des rounds")
	t.check(float(initial_player["hp"]) == 100.0 and float(initial_enemy["hp"]) == 20.0, "Les combattants initiaux ne sont pas mutés")

	var critical: Dictionary = CombatEngine.run_combat(_player(), _enemy({"max_hp": 8.0, "hp": 8.0}), t.crit_options())
	t.check(critical["events"].size() == 1, "Une seule attaque critique létale")
	var critical_event: Dictionary = critical["events"][0]
	t.check(bool(critical_event["critical"]) and float(critical_event["raw_damage"]) == 7.5 and int(critical_event["amount"]) == 8 and float(critical_event["defender_hp"]) == 0.0, "Critique reproductible avant arrondi")

	var haste_stats: Dictionary = Stats.calculate_stats([[Content.bonus("haste_rating", 20.0)]])
	var haste_result: Dictionary = CombatEngine.run_combat(_player({"stats": haste_stats}), _enemy({"max_hp": 10.0, "hp": 10.0}), t.options())
	t.check(int(haste_result["rounds"]) == 1 and haste_result["events"].size() == 2, "Deuxième attaque dès 20 Hâte")
	t.check(t.values(haste_result["events"], "attack_index") == [1, 2], "Index des attaques de Hâte")

	var defeat: Dictionary = CombatEngine.run_combat(_player({"max_hp": 10.0, "hp": 10.0, "base_damage": 1.0}), _enemy({"max_hp": 100.0, "hp": 100.0, "base_damage": 20.0}), t.options())
	t.check(defeat["status"] == "defeat" and int(defeat["rounds"]) == 1, "Défaite lorsque les PV atteignent zéro")
	t.check(float(defeat["player"]["hp"]) == 0.0 and float(defeat["enemy"]["hp"]) == 99.0 and defeat["events"].size() == 2, "État final de la défaite")

	var armor_stats: Dictionary = Stats.calculate_stats([[Content.bonus("armor", 100.0)]])
	var mitigated: Dictionary = CombatEngine.run_combat(_player({"stats": armor_stats, "base_damage": 1.0}), _enemy({"max_hp": 2.0, "hp": 2.0, "base_damage": 20.0}), t.options())
	var enemy_attack: Dictionary = {}
	for event in mitigated["events"]:
		if event["attacker_id"] == "enemy":
			enemy_attack = event
			break
	t.check(float(enemy_attack["raw_damage"]) == 20.0 and int(enemy_attack["amount"]) == 10, "Attaque ennemie mitigée")
	t.check(float(mitigated["player"]["hp"]) == 90.0, "PV après mitigation")

	var timeout_options: Dictionary = t.options()
	timeout_options["max_rounds"] = 1
	timeout_options["on_timeout"] = "defeat"
	var timeout: Dictionary = CombatEngine.run_combat(_player({"base_damage": 1.0}), _enemy({"max_hp": 100.0, "hp": 100.0, "base_damage": 1.0}), timeout_options)
	t.check(timeout["status"] == "defeat" and int(timeout["rounds"]) == 1, "Dépassement de rounds transformé en défaite")
	t.check(float(timeout["player"]["hp"]) == 99.0 and float(timeout["enemy"]["hp"]) == 99.0 and timeout["events"].size() == 2, "État structuré après timeout")

	var base: Dictionary = Scenario.create_base_test_build()
	var weapon: Dictionary = base["equipment"][0].duplicate(true)
	weapon["enchantment"] = Content.find_by_id(Content.enchantments(), "affutage")
	var armor: Dictionary = Equipment.create_equipment_instance(Content.find_by_id(Content.armors(), "plastron-cuir"))
	armor["enchantment"] = Content.find_by_id(Content.enchantments(), "protection")
	var full_build: Dictionary = base.duplicate(true)
	full_build["equipment"] = [weapon, armor]
	var combatant: Dictionary = CombatEngine.create_player_combatant(full_build)
	t.check(Stats.get_flat_stat(combatant["stats"], "strength") == 8.0, "Force de tout le build")
	t.check(Stats.get_flat_stat(combatant["stats"], "stamina") == 14.0, "Endurance de tout le build")
	t.check(Stats.get_flat_stat(combatant["stats"], "armor") == 20.0, "Armure de tout le build")
	t.check(Stats.get_flat_stat(combatant["stats"], "damage_bonus") == 2.0, "Bonus de tout le build")
	t.check(float(combatant["max_hp"]) == 100.0 and float(combatant["hp"]) == 100.0, "PV de tout le build")
