extends RefCounted

const Content = preload("res://data/content.gd")
const Equipment = preload("res://scripts/domain/shared/equipment.gd")
const Instances = preload("res://scripts/domain/shared/instances.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")

const TEST_ENEMY_TARGET_ROUNDS = 3.0

static func create_build(weapon_id: String = "lame-rouillee", gem_id: String = "force-endurance") -> Dictionary:
	var weapon: Dictionary = Content.find_by_id(Content.weapons(), weapon_id)
	assert(not weapon.is_empty(), "Arme introuvable : " + weapon_id)
	var instance: Dictionary = Equipment.create_equipment_instance(weapon)
	if not gem_id.is_empty():
		var gem: Dictionary = Content.find_by_id(Content.gems(), gem_id)
		assert(not gem.is_empty(), "Gemme introuvable : " + gem_id)
		assert(not instance["gems"].is_empty(), "Cette arme n’a aucun emplacement de gemme")
		instance["gems"][0] = Instances.create(gem)
	return {
		"id": "joueur-test",
		"name": "Joueur test",
		"equipment": [instance],
	}

static func create_base_test_build() -> Dictionary:
	return create_build()

static func base_test_dps() -> float:
	var player: Dictionary = CombatEngine.create_player_combatant(create_base_test_build())
	return float(Combat.calculate_damage(float(player["base_damage"]), player["damage_type"], player["stats"])["expected_round_damage"])

static func create_encounter() -> Dictionary:
	var base_dps: float = base_test_dps()
	var profiles: Array = [
		{"id": "rodeur-test", "name": "Rôdeur test", "base_damage": 2.0, "health_multiplier": 1.0},
		{"id": "brane-test", "name": "Brute test", "base_damage": 3.0, "health_multiplier": 1.25},
		{"id": "champion-test", "name": "Champion test", "base_damage": 4.0, "health_multiplier": 1.5},
	]
	var enemies: Array = []
	for profile in profiles:
		enemies.append({
			"id": profile["id"],
			"name": profile["name"],
			"max_hp": float(int(round(base_dps * TEST_ENEMY_TARGET_ROUNDS * float(profile["health_multiplier"])))),
			"stats": {},
			"base_damage": profile["base_damage"],
			"damage_type": "melee",
		})
	return {
		"id": "rencontre-test-1",
		"name": "Rencontre test 1",
		"enemies": enemies,
	}
