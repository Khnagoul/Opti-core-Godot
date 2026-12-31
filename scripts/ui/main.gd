extends Control

const Content = preload("res://data/content.gd")
const Stats = preload("res://scripts/domain/shared/stats.gd")
const Combat = preload("res://scripts/domain/combat/combat.gd")
const CombatEngine = preload("res://scripts/domain/combat/engine.gd")
const Scenario = preload("res://scripts/domain/combat/scenario.gd")
const RunJournalPanel = preload("res://scripts/ui/run-journal.gd")

var _weapon_option: OptionButton
var _gem_option: OptionButton
var _stats_label: Label
var _result_label: Label
var _log: RichTextLabel

func _ready() -> void:
	_build_interface()
	_refresh_build()

func _make_label(text: String, font_size: int = 16) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("111827")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var title := _make_label("OPTI // CORE — Tranche verticale", 28)
	title.add_theme_color_override("font_color", Color("8ecae6"))
	layout.add_child(title)
	layout.add_child(_make_label("Choisis une arme et une gemme, compare les stats, puis lance la rencontre automatique."))
	layout.add_child(_make_label("80 contenus chargés : 20 armes, 20 armures, 20 gemmes et 20 enchantements."))

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(tabs)
	var quick_scroll := ScrollContainer.new()
	quick_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quick_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_child(quick_scroll)
	tabs.set_tab_title(0, "Combat rapide")
	var quick_layout := VBoxContainer.new()
	quick_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quick_layout.add_theme_constant_override("separation", 12)
	quick_scroll.add_child(quick_layout)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	quick_layout.add_child(grid)

	grid.add_child(_make_label("Arme"))
	_weapon_option = OptionButton.new()
	_weapon_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_weapon_option)
	for weapon in Content.weapons():
		var index: int = _weapon_option.item_count
		_weapon_option.add_item(str(weapon["name"]))
		_weapon_option.set_item_metadata(index, str(weapon["id"]))

	grid.add_child(_make_label("Gemme"))
	_gem_option = OptionButton.new()
	_gem_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_gem_option)
	_gem_option.add_item("Aucune gemme")
	_gem_option.set_item_metadata(0, "")
	for gem in Content.gems():
		var index: int = _gem_option.item_count
		_gem_option.add_item(str(gem["name"]))
		_gem_option.set_item_metadata(index, str(gem["id"]))
	_gem_option.select(1)

	_weapon_option.item_selected.connect(_on_build_changed)
	_gem_option.item_selected.connect(_on_build_changed)

	_stats_label = _make_label("", 17)
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_label.add_theme_color_override("font_color", Color("ffd166"))
	quick_layout.add_child(_stats_label)

	var run_button := Button.new()
	run_button.text = "Lancer la rencontre"
	run_button.custom_minimum_size = Vector2(0, 44)
	run_button.pressed.connect(_on_run_pressed)
	quick_layout.add_child(run_button)

	_result_label = _make_label("Prêt.", 20)
	quick_layout.add_child(_result_label)

	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.selection_enabled = true
	_log.custom_minimum_size = Vector2(0, 300)
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 14)
	quick_layout.add_child(_log)

	var footer := _make_label("Tous les domaines sont chargés — l’interface rapide utilise le premier socket.", 13)
	footer.add_theme_color_override("font_color", Color("9ca3af"))
	quick_layout.add_child(footer)

	var journal_panel := RunJournalPanel.new()
	journal_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_child(journal_panel)
	tabs.set_tab_title(1, "Journal de run")
	var arena_button := Button.new()
	arena_button.text = "Ouvrir l’arène cell shading"
	arena_button.pressed.connect(_open_arena)
	layout.add_child(arena_button)

func _open_arena() -> void:
	get_tree().change_scene_to_file("res://scenes/arena.tscn")

func _selected_id(option: OptionButton) -> String:
	if option.selected < 0:
		return ""
	return str(option.get_item_metadata(option.selected))

func _selected_weapon() -> Dictionary:
	return Content.find_by_id(Content.weapons(), _selected_id(_weapon_option))

func _current_build() -> Dictionary:
	var weapon_id: String = _selected_id(_weapon_option)
	var gem_id: String = _selected_id(_gem_option)
	if int(_selected_weapon().get("socket_count", 0)) == 0:
		gem_id = ""
	return Scenario.create_build(weapon_id, gem_id)

func _refresh_build() -> void:
	_gem_option.disabled = int(_selected_weapon().get("socket_count", 0)) == 0
	var build: Dictionary = _current_build()
	var player: Dictionary = CombatEngine.create_player_combatant(build)
	var damage: Dictionary = Combat.calculate_damage(float(player["base_damage"]), player["damage_type"], player["stats"])
	var haste: Dictionary = Stats.get_haste_attack_profile(player["stats"])
	_stats_label.text = "Force %d  •  Agilité %d  •  Endurance %d  •  Intelligence %d  •  Esprit %d\nPV max %d  •  DPS moyen %.3f  •  Attaques/round %d  •  Hâte %.1f" % [
		int(Stats.get_flat_stat(player["stats"], "strength")),
		int(Stats.get_flat_stat(player["stats"], "agility")),
		int(Stats.get_flat_stat(player["stats"], "stamina")),
		int(Stats.get_flat_stat(player["stats"], "intellect")),
		int(Stats.get_flat_stat(player["stats"], "spirit")),
		int(round(float(player["max_hp"]))),
		float(damage["expected_round_damage"]),
		int(haste["total_attacks"]),
		float(haste["effective_haste"]),
	]

func _on_build_changed(_index: int) -> void:
	_refresh_build()
	_result_label.text = "Build modifié — prêt à combattre."
	_result_label.add_theme_color_override("font_color", Color("e5e7eb"))
	_log.clear()

func _on_run_pressed() -> void:
	var build: Dictionary = _current_build()
	var encounter: Dictionary = Scenario.create_encounter()
	var random := RandomNumberGenerator.new()
	random.randomize()
	var result: Dictionary = CombatEngine.run_encounter(build, encounter, {"random": Callable(random, "randf")})
	_render_result(build, result)

func _combatant_name(id: String, combat: Dictionary) -> String:
	if id == str(combat["player"]["id"]):
		return str(combat["player"]["name"])
	if id == str(combat["enemy"]["id"]):
		return str(combat["enemy"]["name"])
	return id

func _combatant_max_hp(id: String, combat: Dictionary) -> float:
	if id == str(combat["player"]["id"]):
		return float(combat["player"]["max_hp"])
	return float(combat["enemy"]["max_hp"])

func _render_result(build: Dictionary, result: Dictionary) -> void:
	var equipment: Dictionary = build["equipment"][0]
	var gems: Array = equipment.get("gems", [])
	var gem = gems[0] if not gems.is_empty() else null
	var gem_name: String = "Aucune" if gem == null else str(gem["name"])
	_log.clear()
	_log.append_text("[b]Build[/b]  %s  +  %s\n" % [equipment["definition"]["name"], gem_name])
	for combat in result["combats"]:
		_log.append_text("\n[color=#8ecae6][b]Combat %d — %s[/b][/color]\n" % [int(combat["combat_index"]), combat["enemy"]["name"]])
		for event in combat["events"]:
			var attacker_id: String = str(event["attacker_id"])
			var defender_id: String = str(event["defender_id"])
			var critical_text: String = " (critique)" if bool(event["critical"]) else ""
			_log.append_text("R%d · A%d  %s → %s : %d dégâts%s — PV %d/%d\n" % [
				int(event["round"]),
				int(event["attack_index"]),
				_combatant_name(attacker_id, combat),
				_combatant_name(defender_id, combat),
				int(event["amount"]),
				critical_text,
				int(round(float(event["defender_hp"]))),
				int(round(_combatant_max_hp(defender_id, combat))),
			])
	var victory: bool = result["status"] == "victory"
	_result_label.text = "Victoire — PV restants : %d/%d" % [int(round(float(result["player"]["hp"]))), int(round(float(result["player"]["max_hp"])))] if victory else "Défaite — le run s’arrête ici."
	_result_label.add_theme_color_override("font_color", Color("70e000") if victory else Color("ff5d5d"))
	_log.append_text("\n[b]%s[/b]\n" % ("Rencontre terminée : victoire." if victory else "Rencontre terminée : défaite."))
