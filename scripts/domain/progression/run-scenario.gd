extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const Content = preload("res://data/content.gd")
const FloorScenario = preload("res://scripts/domain/progression/floor-scenario.gd")
const Floors = preload("res://scripts/domain/progression/floors.gd")

const RUN_DAMAGE_FACTOR = 0.25
const RUN_BOSS_DPS_RATIO = 1.15

static func _floor_balance() -> Dictionary:
	var balance: Dictionary = Floors.DEFAULT_FLOOR_BALANCE.duplicate(true)
	balance["boss_dps_ratio"] = RUN_BOSS_DPS_RATIO
	balance["boss_survival_ratio"] = float(balance["boss_survival_ratio"]) * RUN_DAMAGE_FACTOR
	return balance

static func _combat_profiles() -> Array:
	var profiles: Array = Floors.FLOOR_COMBAT_PROFILES.duplicate(true)
	for profile in profiles:
		profile["damage_ratio"] = float(profile["damage_ratio"]) * RUN_DAMAGE_FACTOR
	return profiles

static func create_run_build(depth: Variant) -> Dictionary:
	if not Types.is_integer(depth) or int(depth) < 1:
		push_error("Profondeur de run invalide")
		return {}
	var current_depth: int = int(depth)
	if current_depth == 1:
		return FloorScenario.create_optimized_floor_build()
	var build: Dictionary = FloorScenario.create_deeper_optimized_floor_build()
	if current_depth == 2:
		return build
	var bonus: int = (current_depth - 2) * 30
	var base_stats: Array = build.get("base_stats", []).duplicate(true)
	base_stats.append(Content.bonus("strength", float(bonus)))
	base_stats.append(Content.bonus("stamina", float(bonus)))
	build["base_stats"] = base_stats
	return build

static func prepare_initial_run() -> Dictionary:
	var build: Dictionary = create_run_build(1)
	var floor: Dictionary = Floors.create_floor(1, build, _floor_balance(), _combat_profiles())
	if build.is_empty() or floor.is_empty():
		return {}
	return {"build": build, "floor": floor}

static func prepare_next_run_floor(current: Dictionary) -> Dictionary:
	var build: Dictionary = create_run_build(int(current.get("depth", 0)) + 1)
	var floor: Dictionary = Floors.descend_floor(current, build, _floor_balance(), _combat_profiles())
	if build.is_empty() or floor.is_empty():
		return {}
	return {"build": build, "floor": floor}
