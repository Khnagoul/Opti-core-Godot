extends RefCounted

const Stats = preload("res://scripts/domain/shared/stats.gd")
const Content = preload("res://data/content.gd")

static func _stats(flat: float, percent: float = 0.0) -> Dictionary:
	return Stats.calculate_stats([
		[Content.bonus("haste_rating", flat)],
		[Content.bonus("haste_rating", percent, "percent")],
	])

static func run(t) -> void:
	t.check(Stats.HASTE_ATTACK_THRESHOLDS == [20.0, 50.0, 100.0, 200.0], "Quatre paliers de Hâte")
	t.check(Stats.MAX_HASTE_BONUS_ATTACKS == 4, "Maximum de quatre attaques bonus")
	var cases: Array = [
		{"haste": 0.0, "bonus": 0, "total": 1, "next": 20.0},
		{"haste": 19.99, "bonus": 0, "total": 1, "next": 20.0},
		{"haste": 20.0, "bonus": 1, "total": 2, "next": 50.0},
		{"haste": 49.99, "bonus": 1, "total": 2, "next": 50.0},
		{"haste": 50.0, "bonus": 2, "total": 3, "next": 100.0},
		{"haste": 99.99, "bonus": 2, "total": 3, "next": 100.0},
		{"haste": 100.0, "bonus": 3, "total": 4, "next": 200.0},
		{"haste": 199.99, "bonus": 3, "total": 4, "next": 200.0},
		{"haste": 200.0, "bonus": 4, "total": 5, "next": null},
		{"haste": 500.0, "bonus": 4, "total": 5, "next": null},
	]
	for test_case in cases:
		var profile: Dictionary = Stats.get_haste_attack_profile(_stats(float(test_case["haste"])))
		t.check(float(profile["effective_haste"]) == float(test_case["haste"]), "Hâte effective %s" % test_case["haste"])
		t.check(int(profile["bonus_attacks"]) == int(test_case["bonus"]) and int(profile["total_attacks"]) == int(test_case["total"]), "Attaques à Hâte %s" % test_case["haste"])
		t.check(profile["next_threshold"] == test_case["next"], "Prochain palier à Hâte %s" % test_case["haste"])
	var percent_profile: Dictionary = Stats.get_haste_attack_profile(_stats(50.0, 1.0))
	t.check(float(percent_profile["effective_haste"]) == 100.0 and int(percent_profile["total_attacks"]) == 4, "Pourcentage appliqué avant les paliers")
	t.check(percent_profile["next_threshold"] == 200.0, "Prochain palier après bonus de pourcentage")
	var custom_profile: Dictionary = Stats.get_haste_attack_profile(_stats(200.0), 2)
	t.check(int(custom_profile["base_attacks"]) == 2 and int(custom_profile["bonus_attacks"]) == 4 and int(custom_profile["total_attacks"]) == 6, "Nombre d’attaques de base personnalisé")
	t.check(custom_profile["next_threshold"] == null, "Aucun palier après le plafond")
