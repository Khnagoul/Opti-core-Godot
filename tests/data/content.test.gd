extends RefCounted

const Content = preload("res://data/content.gd")
const Types = preload("res://scripts/domain/shared/types.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const Armors = preload("res://scripts/domain/armors/armors.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")

static func run(t) -> void:
	var weapons: Array = Content.weapons()
	var armors: Array = Content.armors()
	var gems: Array = Content.gems()
	var enchantments: Array = Content.enchantments()
	var all_content: Array = Content.all_content()
	t.check(weapons.size() == 20 and armors.size() == 20 and gems.size() == 20 and enchantments.size() == 20, "20 définitions par domaine")
	t.check(all_content.size() == 80 and Content.content_registry().size() == 80, "80 identifiants uniques")
	var common_valid: bool = true
	for weapon in weapons:
		if weapon["rarity"] == "common" and (float(weapon["base_damage"]) < 1.0 or float(weapon["base_damage"]) > 3.0):
			common_valid = false
	t.check(common_valid, "Dégâts des armes communes entre 1 et 3")
	var core_stats_valid: bool = true
	var metadata_valid: bool = true
	for definition in all_content:
		var bonuses: Array = definition.get("base_stats", []) if definition["kind"] == "equipment" else definition.get("bonuses", [])
		for bonus in bonuses:
			if not Types.CORE_STAT_IDS.has(bonus["stat"]):
				core_stats_valid = false
		if str(definition["id"]).strip_edges().is_empty() or float(definition["price"]) < 0.0 or float(definition["unlock_cost"]) < 0.0 or float(definition["min_floor"]) < 0.0:
			metadata_valid = false
		if not Types.is_integer(definition["storage_size"]) or int(definition["storage_size"]) < 1:
			metadata_valid = false
		if definition["kind"] == "equipment":
			if not Types.is_integer(definition["socket_count"]) or int(definition["socket_count"]) < 0:
				metadata_valid = false
			if definition["category"] == "weapon" and (float(definition["base_damage"]) <= 0.0 or not Types.DAMAGE_TYPES.has(definition["damage_type"])):
				metadata_valid = false
			if definition["category"] == "armor":
				var has_stamina: bool = false
				for bonus in definition["base_stats"]:
					if bonus["stat"] == "stamina" and float(bonus["value"]) > 0.0:
						has_stamina = true
				if not has_stamina:
					metadata_valid = false
	t.check(core_stats_valid, "Uniquement les stats communes dans les contenus")
	t.check(metadata_valid, "Métadonnées, sockets et tailles valides")

	var bonuses: Array = []
	for slot in Armors.ARMOR_SLOTS:
		var candidates: Array = Armors.get_armors_by_slot(armors, slot)
		var best: Dictionary = candidates[0]
		for current in candidates:
			var best_stamina: float = Stats.get_effective_stat(Stats.calculate_stats([best["base_stats"]]), "stamina")
			var current_stamina: float = Stats.get_effective_stat(Stats.calculate_stats([current["base_stats"]]), "stamina")
			if current_stamina > best_stamina:
				best = current
		bonuses.append_array(best["base_stats"])
	for gem in gems:
		bonuses.append_array(gem["bonuses"])
	for enchantment in enchantments:
		bonuses.append_array(enchantment["bonuses"])
	t.check(Combat.calculate_max_health(Stats.calculate_stats([bonuses])) == 10000.0, "Le réservoir de contenus atteint 10 000 PV")

	var slots: Dictionary = {}
	for armor in armors:
		slots[armor["slot"]] = int(slots.get(armor["slot"], 0)) + 1
	t.check(slots.size() == 10, "10 emplacements d’armure représentés")
	for slot in slots:
		t.check(int(slots[slot]) == 2, "Deux variantes pour " + str(slot))
	var expected: Dictionary = {
		"Casque de cuir": 6.0, "Amulette de cuivre": 2.0, "Épaulières de toile": 6.0,
		"Plastron de cuir": 10.0, "Brassards de cuir": 4.0, "Gants de toile": 3.0,
		"Ceinture de toile": 3.0, "Jambières de cuir": 8.0, "Bottes de cuir": 4.0,
		"Anneau de cuivre": 1.0,
	}
	for armor in armors:
		if expected.has(armor["name"]):
			t.check(Armors.get_armor_value(armor) == float(expected[armor["name"]]), "Valeur historique de " + armor["name"])
