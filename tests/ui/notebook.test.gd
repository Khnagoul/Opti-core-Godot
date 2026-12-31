extends RefCounted

const Notebook = preload("res://scripts/ui/notebook.gd")
const EnemyLore = preload("res://scripts/ui/enemy-lore.gd")

static func _side(attacks: int, raw: float, applied: float, crits: int, crit_damage: float, taken: float, reduced: float) -> Dictionary:
	return {"attacks": attacks, "raw_damage": raw, "applied_damage": applied, "critical_hits": crits, "critical_damage": crit_damage, "damage_taken": taken, "damage_reduced": reduced}

static func _page(overrides: Dictionary = {}) -> Dictionary:
	var page: Dictionary = {
		"depth": 1, "status": "victory", "boss_timeout": false, "rounds": 12,
		"player": _side(12, 80.0, 70.0, 2, 16.0, 20.0, 10.0),
		"enemies": _side(8, 30.0, 20.0, 0, 0.0, 70.0, 10.0),
		"player_hp": 40.0, "player_max_hp": 60.0,
		"enemy_id": "etage-1-boss", "enemy_name": "Étage 1 — boss",
		"assessment": ["Build validé.", "Hâte rentable."],
		"level_before": 1, "xp_before": 10, "level_after": 2, "xp_after": 20,
		"experience_gained": 40, "leveled_up": true,
	}
	for key in overrides:
		page[key] = overrides[key]
	return page

static func run(t) -> void:
	var rendered: String = Notebook.render_notebook_page(_page(), 2, 3)
	t.check(rendered.contains("lvl. 1 → 2") and rendered.contains("exp 10/30 → 20/30") and rendered.contains("+40 EXP"), "Progression affichée dans le carnet")
	t.check(rendered.contains("Niveau supérieur !") and rendered.contains("Bilan des combats") and rendered.contains("Ennemis (cumul)"), "Niveau et bilan affichés")
	t.check(rendered.contains("Ce qui a marché / ce qui coince") and rendered.contains("JE VEUX VOIR VOS GEMMES… ET VOS REÇUS !"), "Assessment et citation du boss")
	t.check(rendered.contains("Page 2 / 3") and not rendered.contains("<svg") and not rendered.contains("<img"), "Pagination et absence de dessin")

	var dynamic_page: Dictionary = _page({"enemy_id": "autre-ennemi", "enemy_name": "<script>alert(\"x\")</script>", "assessment": ["<img src=x onerror=alert(1)>"]})
	var dynamic_rendered: String = Notebook.render_notebook_page(dynamic_page, 1, 1)
	t.check(dynamic_rendered.contains("<script>alert(\"x\")</script>") and dynamic_rendered.contains("<img src=x onerror=alert(1)>"), "Textes dynamiques conservés comme texte brut, sans HTML à exécuter")
	var deeper_lore: Dictionary = EnemyLore.get_enemy_lore("etage-4-combat-2", "Ennemi")
	t.check(deeper_lore["name"] == "Squelette Comptable", "Lore réutilisé par rôle aux étages suivants")
	var fallback: Dictionary = EnemyLore.get_enemy_lore("autre", "  ")
	t.check(fallback["name"] == "Adversaire inconnu" and fallback["quote"].contains("Une page de plus"), "Lore de secours pour un adversaire inconnu")
