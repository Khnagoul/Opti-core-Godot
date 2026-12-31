extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")

const FLOOR_COMBAT_PROFILES = [
	{"target_rounds": 2, "armor": 0.0, "damage_ratio": 0.03},
	{"target_rounds": 3, "armor": 10.0, "damage_ratio": 0.05},
	{"target_rounds": 4, "armor": 20.0, "damage_ratio": 0.08},
]
const FLOOR_COMBAT_COUNT = 3
const DEFAULT_FLOOR_BALANCE = {
	"depth_growth": 1.5,
	"boss_dps_ratio": 1.05,
	"boss_round_limit": 10,
	"boss_armor": 30.0,
	"boss_survival_ratio": 0.95,
}

static func _get_weapon(instances: Array) -> Dictionary:
	for instance in instances:
		var definition: Dictionary = instance.get("definition", {})
		if definition.get("category", "") != "weapon":
			continue
		var base_damage: Variant = definition.get("base_damage", null)
		if Types.is_number(base_damage) and float(base_damage) > 0.0 and not str(definition.get("damage_type", "")).is_empty():
			return definition
		break
	push_error("Une arme valide est requise pour calibrer un étage")
	return {}

static func _get_equipment_bonuses(instance: Dictionary) -> Array:
	var result: Array = []
	result.append_array(instance.get("definition", {}).get("base_stats", []))
	for gem in instance.get("gems", []):
		if gem != null:
			result.append_array(gem.get("bonuses", []))
	var enchantment = instance.get("enchantment", null)
	if enchantment != null:
		result.append_array(enchantment.get("bonuses", []))
	return result

static func create_floor_player_snapshot(build: Dictionary) -> Dictionary:
	var weapon: Dictionary = _get_weapon(build.get("equipment", []))
	if weapon.is_empty():
		return {}
	var sources: Array = [build.get("base_stats", [])]
	for instance in build.get("equipment", []):
		sources.append(_get_equipment_bonuses(instance))
	var stats: Dictionary = Stats.calculate_stats(sources)
	return {
		"stats": stats,
		"max_hp": Combat.calculate_max_health(stats),
		"base_damage": float(weapon["base_damage"]),
		"damage_type": weapon["damage_type"],
	}

static func _balance_error(balance: Dictionary) -> String:
	if not Types.is_number(balance.get("depth_growth", null)) or float(balance["depth_growth"]) <= 1.0:
		return "Croissance des étages invalide"
	if not Types.is_number(balance.get("boss_dps_ratio", null)) or float(balance["boss_dps_ratio"]) <= 1.0:
		return "Marge de DPS du boss invalide"
	if not Types.is_integer(balance.get("boss_round_limit", null)) or int(balance["boss_round_limit"]) < 2:
		return "Limite de rounds du boss invalide"
	if not Types.is_number(balance.get("boss_armor", null)) or float(balance["boss_armor"]) < 0.0:
		return "Armure du boss invalide"
	if not Types.is_number(balance.get("boss_survival_ratio", null)) or float(balance["boss_survival_ratio"]) <= 0.0 or float(balance["boss_survival_ratio"]) >= 1.0:
		return "Marge de survie du boss invalide"
	return ""

static func _profiles_error(profiles: Array) -> String:
	if profiles.is_empty():
		return "Un étage doit contenir au moins 1 combat"
	for profile in profiles:
		if not Types.is_integer(profile.get("target_rounds", null)) or int(profile["target_rounds"]) < 1:
			return "Profil de combat invalide"
		if not Types.is_number(profile.get("armor", null)) or float(profile["armor"]) < 0.0:
			return "Profil de combat invalide"
		if not Types.is_number(profile.get("damage_ratio", null)) or float(profile["damage_ratio"]) <= 0.0:
			return "Profil de combat invalide"
	return ""

static func _create_armor_stats(armor: float) -> Dictionary:
	return {"armor": {"flat": armor, "percent": 0.0}}

static func _calculate_player_dps(player: Dictionary, opponent_stats: Dictionary) -> float:
	var damage: Dictionary = Combat.calculate_damage(float(player["base_damage"]), player["damage_type"], player["stats"])
	var mitigated: float = Combat.apply_mitigation(float(damage["expected_damage"]), player["damage_type"], opponent_stats)
	return mitigated * int(damage["attacks_per_round"])

static func _calculate_opponent_dps(opponent: Dictionary, player_stats: Dictionary) -> float:
	var damage: Dictionary = Combat.calculate_damage(float(opponent["base_damage"]), opponent["damage_type"], opponent["stats"])
	var mitigated: float = Combat.apply_mitigation(float(damage["expected_damage"]), opponent["damage_type"], player_stats)
	return mitigated * int(damage["attacks_per_round"])

static func _calibrate_base_damage(player: Dictionary, opponent_stats: Dictionary, desired_damage_per_round: float) -> float:
	var unit_damage: Dictionary = Combat.calculate_damage(1.0, "melee", opponent_stats)
	var mitigated_unit_damage: float = Combat.apply_mitigation(float(unit_damage["expected_damage"]), "melee", player["stats"])
	mitigated_unit_damage *= int(unit_damage["attacks_per_round"])
	if not is_finite(mitigated_unit_damage) or mitigated_unit_damage <= 0.0:
		push_error("Impossible de calibrer les dégâts de l’adversaire")
		return 0.0
	return desired_damage_per_round / mitigated_unit_damage

static func get_boss_required_dps(boss: Dictionary) -> float:
	if not Types.is_integer(boss.get("round_limit", null)) or int(boss["round_limit"]) < 1:
		push_error("Limite de rounds du boss invalide")
		return 0.0
	if not Types.is_number(boss.get("max_hp", null)) or float(boss["max_hp"]) <= 0.0:
		push_error("PV du boss invalides")
		return 0.0
	return float(boss["max_hp"]) / int(boss["round_limit"])

static func create_floor(depth: int, reference_build: Dictionary, balance: Variant = null, combat_profiles: Variant = null) -> Dictionary:
	if depth < 1:
		push_error("Profondeur d’étage invalide")
		return {}
	var actual_balance: Dictionary = DEFAULT_FLOOR_BALANCE if balance == null else balance
	var profiles: Array = FLOOR_COMBAT_PROFILES if combat_profiles == null else combat_profiles
	var balance_error: String = _balance_error(actual_balance)
	if not balance_error.is_empty():
		push_error(balance_error)
		return {}
	var profiles_error: String = _profiles_error(profiles)
	if not profiles_error.is_empty():
		push_error(profiles_error)
		return {}
	var player: Dictionary = create_floor_player_snapshot(reference_build)
	if player.is_empty():
		return {}
	var difficulty: float = pow(float(actual_balance["depth_growth"]), float(depth - 1))
	var combats: Array = []
	for index in range(profiles.size()):
		var profile: Dictionary = profiles[index]
		var stats: Dictionary = _create_armor_stats(float(profile["armor"]) * difficulty)
		var player_dps: float = _calculate_player_dps(player, stats)
		var desired_damage: float = float(player["max_hp"]) * float(profile["damage_ratio"]) * difficulty
		var base_damage: float = _calibrate_base_damage(player, stats, desired_damage)
		if base_damage <= 0.0:
			return {}
		combats.append({
			"id": "etage-%d-combat-%d" % [depth, index + 1],
			"name": "Étage %d — combat %d" % [depth, index + 1],
			"max_hp": ceil(player_dps * int(profile["target_rounds"]) * difficulty),
			"base_damage": base_damage,
			"damage_type": "melee",
			"stats": stats,
		})
	var boss_stats: Dictionary = _create_armor_stats(float(actual_balance["boss_armor"]))
	var reference_dps: float = _calculate_player_dps(player, boss_stats)
	var required_dps: float = reference_dps / float(actual_balance["boss_dps_ratio"])
	var round_limit: int = int(actual_balance["boss_round_limit"])
	var desired_boss_damage: float = float(player["max_hp"]) * float(actual_balance["boss_survival_ratio"]) / float(round_limit - 1)
	var boss_damage: float = _calibrate_base_damage(player, boss_stats, desired_boss_damage)
	if boss_damage <= 0.0:
		return {}
	var boss: Dictionary = {
		"id": "etage-%d-boss" % depth,
		"name": "Étage %d — boss" % depth,
		"max_hp": ceil(required_dps * round_limit),
		"base_damage": boss_damage,
		"damage_type": "melee",
		"stats": boss_stats,
		"round_limit": round_limit,
	}
	return {"depth": depth, "combats": combats, "boss": boss}

static func descend_floor(current: Dictionary, next_reference_build: Dictionary, balance: Variant = null, combat_profiles: Variant = null) -> Dictionary:
	var current_combats: Array = current.get("combats", [])
	if current_combats.is_empty():
		push_error("Étage courant sans combat")
		return {}
	var next: Dictionary = create_floor(int(current.get("depth", 0)) + 1, next_reference_build, balance, combat_profiles)
	if next.is_empty():
		return {}
	var next_combats: Array = next["combats"]
	var combats_increase: bool = next_combats.size() >= current_combats.size()
	for index in range(next_combats.size()):
		var previous: Dictionary = current_combats[mini(index, current_combats.size() - 1)]
		var combat: Dictionary = next_combats[index]
		if float(combat["max_hp"]) <= float(previous["max_hp"]) or float(combat["base_damage"]) <= float(previous["base_damage"]):
			combats_increase = false
			break
	var boss_increases: bool = float(next["boss"]["max_hp"]) > float(current["boss"]["max_hp"])
	boss_increases = boss_increases and float(next["boss"]["base_damage"]) > float(current["boss"]["base_damage"])
	boss_increases = boss_increases and get_boss_required_dps(next["boss"]) > get_boss_required_dps(current["boss"])
	if not combats_increase or not boss_increases:
		push_error("Le build de référence ne produit pas un étage %d plus difficile" % int(next["depth"]))
		return {}
	return next

static func evaluate_boss_check(build: Dictionary, boss: Dictionary) -> Dictionary:
	var player: Dictionary = create_floor_player_snapshot(build)
	if player.is_empty():
		return {}
	var player_dps: float = _calculate_player_dps(player, boss["stats"])
	if not is_finite(player_dps) or player_dps <= 0.0:
		push_error("DPS du joueur invalide pour évaluer le boss")
		return {}
	var required_dps: float = get_boss_required_dps(boss)
	var rounds_to_kill: int = int(ceil(float(boss["max_hp"]) / player_dps))
	var boss_damage_per_round: float = _calculate_opponent_dps(boss, player["stats"])
	var remaining_hp: float = float(player["max_hp"]) - maxf(0.0, float(rounds_to_kill - 1)) * boss_damage_per_round
	var passes_dps: bool = player_dps >= required_dps and rounds_to_kill <= int(boss["round_limit"])
	var passes_survival: bool = remaining_hp > 0.0
	return {
		"player_dps": player_dps,
		"required_dps": required_dps,
		"dps_ratio": player_dps / required_dps,
		"rounds_to_kill": rounds_to_kill,
		"boss_damage_per_round": boss_damage_per_round,
		"remaining_hp": remaining_hp,
		"passes_dps": passes_dps,
		"passes_survival": passes_survival,
		"passes": passes_dps and passes_survival,
	}
