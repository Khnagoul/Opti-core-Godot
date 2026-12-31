extends RefCounted

const CORE_STAT_IDS = [
	"strength", "agility", "stamina", "intellect", "spirit", "all_stats", "armor",
	"damage_bonus", "spell_power", "melee_damage", "ranged_damage",
	"critical_strike_rating", "haste_rating", "hit_rating", "expertise_rating",
	"armor_penetration_rating", "spell_penetration", "defense_rating", "dodge_rating",
	"parry_rating", "resilience_rating", "shield_block_value", "resist_all", "mana",
	"mana_per_5_seconds",
]
const LEGACY_STAT_IDS = [
	"attack_power", "attack", "defense", "maxHp", "crit", "haste", "power", "block",
	"shield_block_rating",
]
const STAT_IDS = [
	"strength", "agility", "stamina", "intellect", "spirit", "all_stats", "armor",
	"damage_bonus", "spell_power", "melee_damage", "ranged_damage",
	"critical_strike_rating", "haste_rating", "hit_rating", "expertise_rating",
	"armor_penetration_rating", "spell_penetration", "defense_rating", "dodge_rating",
	"parry_rating", "resilience_rating", "shield_block_value", "resist_all", "mana",
	"mana_per_5_seconds", "attack_power", "attack", "defense", "maxHp", "crit", "haste",
	"power", "block", "shield_block_rating",
]
const RARITIES = ["common", "rare", "epic", "mythic"]
const DAMAGE_TYPES = ["melee", "ranged", "magic"]
const EQUIPMENT_CATEGORIES = ["weapon", "armor", "focus"]
const GEM_COLORS = ["red", "blue", "yellow", "green", "purple", "orange", "meta", "prismatic"]
const STORAGE_CATEGORIES = ["weapon", "armor", "enchantment", "gem"]

static func is_integer(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	var number: float = float(value)
	return is_finite(number) and number == floor(number)

static func is_number(value: Variant) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return is_finite(float(value))
