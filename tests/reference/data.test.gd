extends RefCounted

static func _load(path: String) -> Variant:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	return JSON.parse_string(file.get_as_text())

static func run(t) -> void:
	var reference: Variant = _load("res://reference/wow/wotlk-classic-gems.json")
	t.check(typeof(reference) == TYPE_DICTIONARY and reference.get("gems", []).size() == 497, "497 gemmes de référence récupérées")
	t.check(int(reference["metadata"]["count"]) == 497, "Compteur de la référence WoW")
	var ids: Dictionary = {}
	for gem in reference["gems"]:
		ids[int(gem["itemId"])] = true
	t.check(ids.size() == 497, "497 identifiants de gemmes uniques")

	var working_gems: Variant = _load("res://reference/data/gems.json")
	var stats: Variant = _load("res://reference/data/stats.json")
	var equipment: Variant = _load("res://reference/data/equipment.json")
	var talents: Variant = _load("res://reference/data/talents.json")
	t.check(typeof(working_gems) == TYPE_DICTIONARY and working_gems.get("gems", []).size() == 20, "20 gemmes de travail récupérées")
	t.check(stats["stats"].size() == 23 and int(stats["metadata"]["count"]) == 23, "23 statistiques de référence")
	t.check(equipment["slots"].size() == 23 and equipment["items"].size() == 46, "23 emplacements et 46 équipements de référence")
	t.check(talents["talents"].is_empty() and int(talents["metadata"]["count"]) == 0, "Base de talents volontairement vide conservée")
