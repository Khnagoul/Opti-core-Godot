extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const Content = preload("res://data/content.gd")

static func _stats(bonuses: Array) -> Dictionary:
	return Stats.calculate_stats([bonuses])

static func run(t) -> void:
	var melee: Dictionary = Combat.calculate_damage(10.0, "melee", _stats([Content.bonus("strength", 20.0)]))
	t.check(melee["raw_damage"] == 20.0 and melee["primary_stat_contribution"] == 10.0, "Dégâts de mêlée et contribution de Force")
	t.check(melee["crit_chance"] == 0.05 and melee["crit_multiplier"] == 1.7, "Critique de mêlée")
	t.near(float(melee["expected_damage"]), 20.7, 0.0001, "Dégâts moyens de mêlée")
	t.check(int(melee["attacks_per_round"]) == 1, "Une attaque sans Hâte")
	t.near(float(melee["expected_round_damage"]), 20.7, 0.0001, "Dégâts moyens par round")

	var ranged: Dictionary = Combat.calculate_damage(10.0, "ranged", _stats([Content.bonus("agility", 20.0)]))
	t.check(ranged["raw_damage"] == 20.0, "Agilité appliquée aux dégâts à distance")
	t.near(float(ranged["crit_chance"]), 0.15, 0.0001, "Agilité appliquée à la critique")
	t.check(ranged["crit_multiplier"] == 1.5 and absf(float(ranged["expected_damage"]) - 21.5) < 0.0001, "Dégâts moyens à distance")

	var magic: Dictionary = Combat.calculate_damage(10.0, "magic", _stats([
		Content.bonus("intellect", 20.0), Content.bonus("spell_power", 5.0),
		Content.bonus("spell_power", 0.1, "percent"), Content.bonus("damage_bonus", 2.0),
		Content.bonus("damage_bonus", 0.2, "percent"),
	]))
	t.check(magic["primary_stat_contribution"] == 10.0 and magic["flat_bonus"] == 7.0, "Intelligence et bonus plats magiques")
	t.near(float(magic["percent_bonus"]), 0.3, 0.0001, "Bonus magiques en pourcentage")
	t.near(float(magic["raw_damage"]), 35.1, 0.0001, "Dégâts magiques combinés")

	var haste: Dictionary = Combat.calculate_damage(10.0, "melee", _stats([Content.bonus("strength", 20.0), Content.bonus("haste_rating", 20.0)]))
	t.check(int(haste["attacks_per_round"]) == 2, "Hâte appliquée au nombre d’attaques")
	t.near(float(haste["expected_round_damage"]), 41.4, 0.0001, "DPS multiplié par la Hâte")
	t.check(Combat.calculate_crit_chance(_stats([Content.bonus("agility", 1000.0)])) == 1.0, "Chance de critique plafonnée")

	t.check(Combat.apply_mitigation(20.0, "melee", _stats([Content.bonus("armor", 100.0)])) == 10.0, "Mitigation par armure")
	var penetrated: float = Combat.apply_mitigation(20.0, "melee", _stats([Content.bonus("armor", 100.0), Content.bonus("armor_penetration_rating", 50.0)]))
	t.near(penetrated, 13.333333, 0.0001, "Mitigation après pénétration")
	t.check(Combat.apply_mitigation(20.0, "magic", _stats([Content.bonus("resist_all", 100.0)])) == 10.0, "Mitigation magique")

	var health_cases: Array = [
		[[], 30.0],
		[[Content.bonus("stamina", 5.0)], 55.0],
		[[Content.bonus("stamina", 50.0), Content.bonus("stamina", 1.0, "percent")], 530.0],
		[[Content.bonus("stamina", 495.0)], 8430.0],
		[[Content.bonus("stamina", 1000.0)], 10000.0],
		[[Content.bonus("stamina", 101.0)], 550.0],
		[[Content.bonus("stamina", 2000.0)], 10000.0],
	]
	for test_case in health_cases:
		t.check(Combat.calculate_max_health(_stats(test_case[0])) == float(test_case[1]), "PV pour Endurance %s" % str(test_case[0]))

	var spirit: Dictionary = Combat.calculate_spirit_bonuses(_stats([Content.bonus("spirit", 10.0), Content.bonus("mana_per_5_seconds", 2.0)]))
	t.check(spirit["regeneration"] == 7.0, "Régénération depuis l’Esprit")
	t.near(float(spirit["healing_multiplier"]), 1.1, 0.0001, "Soins depuis l’Esprit")
	t.near(float(spirit["shield_multiplier"]), 1.1, 0.0001, "Boucliers depuis l’Esprit")

	var coefficients: Dictionary = {"damage_per_primary_stat": {"melee": 1.0, "ranged": 0.5, "magic": 0.5}}
	var customized: Dictionary = Combat.calculate_damage(10.0, "melee", _stats([Content.bonus("strength", 20.0)]), coefficients)
	t.check(customized["raw_damage"] == 30.0, "Coefficients de combat remplaçables")
