extends RefCounted

const PRIMARY_STAT_IDS = ["strength", "agility", "stamina", "intellect", "spirit"]
const HASTE_ATTACK_THRESHOLDS = [20.0, 50.0, 100.0, 200.0]
const MAX_HASTE_BONUS_ATTACKS = 4

static func add_stat_bonuses(sources: Array) -> Dictionary:
	var total: Dictionary = {}
	for source in sources:
		for bonus in source:
			var stat: String = bonus.get("stat", "")
			assert(not stat.is_empty(), "Une stat doit avoir un identifiant")
			var current: Dictionary = total.get(stat, {"flat": 0.0, "percent": 0.0})
			var value: float = float(bonus.get("value", 0.0))
			var is_flat: bool = bonus.get("unit", "flat") == "flat"
			total[stat] = {
				"flat": float(current["flat"]) + (value if is_flat else 0.0),
				"percent": float(current["percent"]) + (0.0 if is_flat else value),
			}
	return total

static func apply_all_stats(stats: Dictionary) -> Dictionary:
	var result: Dictionary = stats.duplicate(true)
	var all_stats: Dictionary = result.get("all_stats", {})
	if all_stats.is_empty() or (float(all_stats.get("flat", 0.0)) == 0.0 and float(all_stats.get("percent", 0.0)) == 0.0):
		return result
	result.erase("all_stats")
	for stat in PRIMARY_STAT_IDS:
		var current: Dictionary = result.get(stat, {"flat": 0.0, "percent": 0.0})
		result[stat] = {
			"flat": float(current["flat"]) + float(all_stats.get("flat", 0.0)),
			"percent": float(current["percent"]) + float(all_stats.get("percent", 0.0)),
		}
	return result

static func calculate_stats(sources: Array) -> Dictionary:
	return apply_all_stats(add_stat_bonuses(sources))

static func merge_stat_values(sources: Array) -> Dictionary:
	var total: Dictionary = {}
	for source in sources:
		for stat in source:
			var value: Dictionary = source[stat]
			var current: Dictionary = total.get(stat, {"flat": 0.0, "percent": 0.0})
			total[stat] = {
				"flat": float(current["flat"]) + float(value.get("flat", 0.0)),
				"percent": float(current["percent"]) + float(value.get("percent", 0.0)),
			}
	return apply_all_stats(total)

static func get_flat_stat(stats: Dictionary, stat: String) -> float:
	var value: Dictionary = stats.get(stat, {})
	return float(value.get("flat", 0.0))

static func get_effective_stat(stats: Dictionary, stat: String) -> float:
	var value: Dictionary = stats.get(stat, {"flat": 0.0, "percent": 0.0})
	return float(value.get("flat", 0.0)) * (1.0 + float(value.get("percent", 0.0)))

static func get_haste_attack_profile(stats: Dictionary, base_attacks: int = 1) -> Dictionary:
	assert(base_attacks >= 1, "Le nombre d’attaques de base doit être positif")
	var effective_haste: float = get_effective_stat(stats, "haste_rating")
	assert(is_finite(effective_haste) and effective_haste >= 0.0, "Score de hâte invalide")
	var bonus_attacks: int = 0
	var next_threshold = null
	for threshold in HASTE_ATTACK_THRESHOLDS:
		if effective_haste >= float(threshold):
			bonus_attacks += 1
		elif next_threshold == null:
			next_threshold = threshold
	return {
		"effective_haste": effective_haste,
		"base_attacks": base_attacks,
		"bonus_attacks": mini(bonus_attacks, MAX_HASTE_BONUS_ATTACKS),
		"total_attacks": base_attacks + mini(bonus_attacks, MAX_HASTE_BONUS_ATTACKS),
		"next_threshold": next_threshold,
	}
