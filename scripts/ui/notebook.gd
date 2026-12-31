extends RefCounted

const Types = preload("res://scripts/domain/shared/types.gd")
const RunJournal = preload("res://scripts/domain/progression/run-journal.gd")
const EnemyLore = preload("res://scripts/ui/enemy-lore.gd")

static func _format_number(value: float) -> String:
	if value == floor(value):
		return str(int(value))
	return "%.2f" % value

static func _status_label(page: Dictionary) -> String:
	if page["status"] == "victory":
		return "Victoire"
	return "Défaite — limite de rounds du boss" if bool(page["boss_timeout"]) else "Défaite — joueur à 0 PV"

static func _side_row(label: String, stats: Dictionary) -> String:
	return "%s | %s | %s | %s | %s | %s | %s | %s" % [
		label,
		_format_number(float(stats["attacks"])),
		_format_number(float(stats["raw_damage"])),
		_format_number(float(stats["applied_damage"])),
		_format_number(float(stats["critical_hits"])),
		_format_number(float(stats["critical_damage"])),
		_format_number(float(stats["damage_taken"])),
		_format_number(float(stats["damage_reduced"])),
	]

static func render_notebook_page(page: Dictionary, page_number: Variant, total_pages: Variant) -> String:
	if not Types.is_integer(page_number) or not Types.is_integer(total_pages) or int(page_number) < 1 or int(total_pages) < 1 or int(page_number) > int(total_pages):
		push_error("Pagination du carnet invalide")
		return ""
	var lore: Dictionary = EnemyLore.get_enemy_lore(str(page["enemy_id"]), str(page["enemy_name"]))
	var lines: Array = [
		"CARNET DE RUN · ÉTAGE " + _format_number(float(page["depth"])),
		str(lore["name"]),
		str(page["enemy_name"]),
		"Personnage — lvl. %s → %s" % [_format_number(float(page["level_before"])), _format_number(float(page["level_after"]))],
		"exp %s/%d → %s/%d" % [_format_number(float(page["xp_before"])), RunJournal.XP_PER_LEVEL, _format_number(float(page["xp_after"])), RunJournal.XP_PER_LEVEL],
		"+%s EXP" % _format_number(float(page["experience_gained"])),
	]
	if bool(page["leveled_up"]):
		lines.append("Niveau supérieur !")
	lines.append_array([
		"",
		"Résultat : " + _status_label(page),
		"Rounds : " + _format_number(float(page["rounds"])),
		"PV finaux : %s / %s" % [_format_number(float(page["player_hp"])), _format_number(float(page["player_max_hp"]))],
		"",
		"Bilan des combats",
		"Côté | Attaques | Bruts | Appliqués | Critiques | Dégâts crit. | Subis | Réduits",
		_side_row("Joueur", page["player"]),
		_side_row("Ennemis (cumul)", page["enemies"]),
		"",
		"Ce qui a marché / ce qui coince",
	])
	for note in page.get("assessment", []):
		lines.append("- " + str(note))
	lines.append_array([
		"",
		"Parole de l’adversaire",
		"« " + str(lore["quote"]) + " »",
		str(lore["lore"]),
		"",
		"Page %d / %d" % [int(page_number), int(total_pages)],
	])
	return "\n".join(lines)
