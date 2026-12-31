extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")

const DEFAULT_COMBAT_COEFFICIENTS = {
	"damage_per_primary_stat": {"melee": 0.5, "ranged": 0.5, "magic": 0.5},
	"base_crit_chance": 0.05,
	"crit_chance_per_agility": 0.005,
	"crit_chance_per_rating": 0.001,
	"max_crit_chance": 1.0,
	"base_crit_multiplier": 1.5,
	"crit_multiplier_per_strength": 0.01,
	"base_health": 30.0,
	"health_per_stamina": 5.0,
	"high_stamina_threshold": 100.0,
	"high_health_per_stamina": 20.0,
	"max_health": 10000.0,
	"regeneration_per_spirit": 0.5,
	"healing_multiplier_per_spirit": 0.01,
	"shield_multiplier_per_spirit": 0.01,
	"armor_constant": 100.0,
	"resistance_constant": 100.0,
}

static func _coefficients(overrides: Dictionary) -> Dictionary:
	if overrides.is_empty():
		return DEFAULT_COMBAT_COEFFICIENTS
	var result: Dictionary = DEFAULT_COMBAT_COEFFICIENTS.duplicate(true)
	for key in overrides:
		result[key] = overrides[key]
	return result

static func _assert_non_negative(value: float, message: String) -> void:
	assert(is_finite(value) and value >= 0.0, message)

static func _primary_stat(damage_type: String) -> String:
	if damage_type == "melee":
		return "strength"
	return "agility" if damage_type == "ranged" else "intellect"

static func _damage_bonus_stat(damage_type: String) -> String:
	if damage_type == "melee":
		return "melee_damage"
	return "ranged_damage" if damage_type == "ranged" else "spell_power"

static func calculate_crit_chance(stats: Dictionary, coefficients: Dictionary = {}) -> float:
	var c: Dictionary = _coefficients(coefficients)
	var max_chance: float = float(c["max_crit_chance"])
	assert(is_finite(max_chance) and max_chance >= 0.0 and max_chance <= 1.0, "Plafond de critique invalide")
	var chance: float = float(c["base_crit_chance"])
	chance += Stats.get_effective_stat(stats, "agility") * float(c["crit_chance_per_agility"])
	chance += Stats.get_effective_stat(stats, "critical_strike_rating") * float(c["crit_chance_per_rating"])
	_assert_non_negative(chance, "Chance de critique invalide")
	return minf(max_chance, chance)

static func calculate_crit_multiplier(stats: Dictionary, coefficients: Dictionary = {}) -> float:
	var c: Dictionary = _coefficients(coefficients)
	var multiplier: float = float(c["base_crit_multiplier"])
	multiplier += Stats.get_effective_stat(stats, "strength") * float(c["crit_multiplier_per_strength"])
	_assert_non_negative(multiplier, "Multiplicateur de critique invalide")
	return multiplier

static func calculate_damage(base_damage: float, damage_type: String, stats: Dictionary, coefficients: Dictionary = {}) -> Dictionary:
	_assert_non_negative(base_damage, "Dégât de base invalide")
	var c: Dictionary = _coefficients(coefficients)
	var primary_stat: String = _primary_stat(damage_type)
	var primary_contribution: float = Stats.get_effective_stat(stats, primary_stat) * float(c["damage_per_primary_stat"][damage_type])
	var generic_bonus: Dictionary = stats.get("damage_bonus", {"flat": 0.0, "percent": 0.0})
	var type_bonus: Dictionary = stats.get(_damage_bonus_stat(damage_type), {"flat": 0.0, "percent": 0.0})
	var flat_bonus: float = float(generic_bonus.get("flat", 0.0)) + float(type_bonus.get("flat", 0.0))
	var percent_bonus: float = float(generic_bonus.get("percent", 0.0)) + float(type_bonus.get("percent", 0.0))
	var raw_damage: float = (base_damage + primary_contribution + flat_bonus) * (1.0 + percent_bonus)
	_assert_non_negative(raw_damage, "Dégâts calculés invalides")
	var crit_chance: float = calculate_crit_chance(stats, c)
	var crit_multiplier: float = calculate_crit_multiplier(stats, c)
	var expected_damage: float = raw_damage * (1.0 + crit_chance * (crit_multiplier - 1.0))
	var attacks_per_round: int = int(Stats.get_haste_attack_profile(stats)["total_attacks"])
	return {
		"raw_damage": raw_damage,
		"primary_stat_contribution": primary_contribution,
		"flat_bonus": flat_bonus,
		"percent_bonus": percent_bonus,
		"crit_chance": crit_chance,
		"crit_multiplier": crit_multiplier,
		"expected_damage": expected_damage,
		"attacks_per_round": attacks_per_round,
		"expected_round_damage": expected_damage * attacks_per_round,
	}

static func apply_mitigation(damage: float, damage_type: String, stats: Dictionary, coefficients: Dictionary = {}) -> float:
	_assert_non_negative(damage, "Dégâts à mitiger invalides")
	var c: Dictionary = _coefficients(coefficients)
	var defense_stat: String = "resist_all" if damage_type == "magic" else "armor"
	var penetration_stat: String = "spell_penetration" if damage_type == "magic" else "armor_penetration_rating"
	var constant: float = float(c["resistance_constant"] if damage_type == "magic" else c["armor_constant"])
	assert(is_finite(constant) and constant > 0.0, "Constante de mitigation invalide")
	var defense: float = Stats.get_effective_stat(stats, defense_stat)
	var penetration: float = Stats.get_effective_stat(stats, penetration_stat)
	_assert_non_negative(defense, "Défense invalide")
	_assert_non_negative(penetration, "Pénétration invalide")
	var effective_defense: float = maxf(0.0, defense - penetration)
	var reduction: float = effective_defense / (effective_defense + constant)
	return damage * (1.0 - reduction)

static func calculate_max_health(stats: Dictionary, coefficients: Dictionary = {}) -> float:
	var c: Dictionary = _coefficients(coefficients)
	var stamina: float = Stats.get_effective_stat(stats, "stamina")
	_assert_non_negative(stamina, "PV maximum invalides")
	_assert_non_negative(float(c["health_per_stamina"]), "Gain de PV par Endurance invalide")
	_assert_non_negative(float(c["high_stamina_threshold"]), "Seuil d’Endurance invalide")
	_assert_non_negative(float(c["high_health_per_stamina"]), "Gain de PV élevé invalide")
	_assert_non_negative(float(c["max_health"]), "Plafond de PV invalide")
	var low_stamina: float = minf(stamina, float(c["high_stamina_threshold"]))
	var high_stamina: float = maxf(0.0, stamina - float(c["high_stamina_threshold"]))
	var health: float = float(c["base_health"])
	health += low_stamina * float(c["health_per_stamina"])
	health += high_stamina * float(c["high_health_per_stamina"])
	_assert_non_negative(health, "PV calculés invalides")
	return minf(float(c["max_health"]), health)

static func calculate_spirit_bonuses(stats: Dictionary, coefficients: Dictionary = {}) -> Dictionary:
	var c: Dictionary = _coefficients(coefficients)
	var spirit: float = Stats.get_effective_stat(stats, "spirit")
	var regeneration: float = Stats.get_effective_stat(stats, "mana_per_5_seconds") + spirit * float(c["regeneration_per_spirit"])
	var healing_multiplier: float = 1.0 + spirit * float(c["healing_multiplier_per_spirit"])
	var shield_multiplier: float = 1.0 + spirit * float(c["shield_multiplier_per_spirit"])
	_assert_non_negative(regeneration, "Régénération invalide")
	_assert_non_negative(healing_multiplier, "Bonus de soins invalide")
	_assert_non_negative(shield_multiplier, "Bonus de bouclier invalide")
	return {
		"regeneration": regeneration,
		"healing_multiplier": healing_multiplier,
		"shield_multiplier": shield_multiplier,
	}
