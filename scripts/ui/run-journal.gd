extends Control

const RunScenario = preload("res://scripts/domain/progression/run-scenario.gd")
const RunFloor = preload("res://scripts/domain/progression/run-floor.gd")
const RunJournal = preload("res://scripts/domain/progression/run-journal.gd")
const Journal = preload("res://scripts/ui/journal.gd")
const Notebook = preload("res://scripts/ui/notebook.gd")

var floor: Dictionary = {}
var run_build: Dictionary = {}
var result: Dictionary = {}
var frames: Array = []
var frame_index: int = 0
var healing: float = 0.0
var current_combat_index: int = 0
var player_hp: float = 0.0
var enemy_hp: float = 0.0
var pages: Array = []
var page_index: int = 0
var level: int = 1
var xp: int = 10
var page_recorded: bool = false
var replay_finished: bool = false
var paused: bool = false

var _timer: Timer
var _healing_input: SpinBox
var _run_button: Button
var _toggle_button: Button
var _replay_button: Button
var _close_floor_button: Button
var _next_floor_button: Button
var _previous_page_button: Button
var _next_page_button: Button
var _status: Label
var _run_progress: Label
var _player_name: Label
var _enemy_name: Label
var _player_hp_bar: ProgressBar
var _enemy_hp_bar: ProgressBar
var _player_hp_label: Label
var _enemy_hp_label: Label
var _journal: RichTextLabel
var _page_label: Label
var _notebook: RichTextLabel

func _ready() -> void:
	_build_interface()
	_timer = Timer.new()
	_timer.wait_time = 0.6
	_timer.timeout.connect(show_next_frame)
	add_child(_timer)
	update_notebook()
	update_run_progress()
	update_hp()
	_refresh_controls()

func _label(text: String, font_size: int = 15) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	return button

func _build_interface() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	margin.add_child(layout)
	layout.add_child(_label("Journal de run", 24))
	layout.add_child(_label("Rejeu de runFloor et carnet textuel persistant pendant la run."))

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	layout.add_child(controls)
	controls.add_child(_label("Soins optionnels"))
	_healing_input = SpinBox.new()
	_healing_input.min_value = 0
	_healing_input.max_value = 100000
	_healing_input.step = 1
	_healing_input.value = 0
	controls.add_child(_healing_input)
	_run_button = _button("Lancer l’étage", run_demo)
	controls.add_child(_run_button)
	_toggle_button = _button("Pause", toggle_pause)
	controls.add_child(_toggle_button)
	_replay_button = _button("Rejouer", replay)
	controls.add_child(_replay_button)
	_close_floor_button = _button("Clore dans le carnet", close_floor)
	controls.add_child(_close_floor_button)
	_next_floor_button = _button("Étage suivant", go_to_next_floor)
	controls.add_child(_next_floor_button)
	controls.add_child(_button("Nouvelle run", start_new_run))
	layout.add_child(_label("Les trois premiers étages sont franchissables avec 0 soin. Les soins restent optionnels et restaurent les PV entre les combats.", 12))

	_run_progress = _label("")
	layout.add_child(_run_progress)
	_status = _label("Lance l’étage sans soin, ou ajoute des soins pour faciliter la survie.")
	layout.add_child(_status)

	var combatants := HBoxContainer.new()
	combatants.add_theme_constant_override("separation", 24)
	layout.add_child(combatants)
	var player_box := VBoxContainer.new()
	combatants.add_child(player_box)
	_player_name = _label("Joueur", 18)
	player_box.add_child(_player_name)
	_player_hp_bar = ProgressBar.new()
	_player_hp_bar.show_percentage = false
	_player_hp_bar.custom_minimum_size = Vector2(280, 18)
	player_box.add_child(_player_hp_bar)
	_player_hp_label = _label("—")
	player_box.add_child(_player_hp_label)
	var enemy_box := VBoxContainer.new()
	combatants.add_child(enemy_box)
	_enemy_name = _label("Ennemi", 18)
	enemy_box.add_child(_enemy_name)
	_enemy_hp_bar = ProgressBar.new()
	_enemy_hp_bar.show_percentage = false
	_enemy_hp_bar.custom_minimum_size = Vector2(280, 18)
	enemy_box.add_child(_enemy_hp_bar)
	_enemy_hp_label = _label("—")
	enemy_box.add_child(_enemy_hp_label)

	layout.add_child(_label("Journal des actions", 18))
	_journal = RichTextLabel.new()
	_journal.bbcode_enabled = false
	_journal.scroll_following = true
	_journal.selection_enabled = true
	_journal.custom_minimum_size = Vector2(0, 130)
	_journal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(_journal)

	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 12)
	layout.add_child(toolbar)
	_previous_page_button = _button("Page précédente", func(): show_page(page_index - 1))
	toolbar.add_child(_previous_page_button)
	_page_label = _label("Aucune page")
	_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar.add_child(_page_label)
	_next_page_button = _button("Page suivante", func(): show_page(page_index + 1))
	toolbar.add_child(_next_page_button)
	_notebook = RichTextLabel.new()
	_notebook.bbcode_enabled = false
	_notebook.selection_enabled = true
	_notebook.custom_minimum_size = Vector2(0, 190)
	_notebook.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(_notebook)

func _format_number(value: float) -> String:
	if value == floor(value):
		return str(int(value))
	return "%.2f" % value

func _set_status(text: String, outcome: String = "") -> void:
	_status.text = text
	var color := Color("e5e7eb")
	if outcome == "victory":
		color = Color("70e000")
	elif outcome == "defeat":
		color = Color("ff5d5d")
	_status.add_theme_color_override("font_color", color)

func _refresh_controls() -> void:
	var has_result: bool = not result.is_empty()
	var replaying: bool = not _timer.is_stopped()
	_run_button.disabled = page_recorded or replaying
	_toggle_button.disabled = not has_result or replay_finished or frames.is_empty()
	_toggle_button.text = "Reprendre" if paused else "Pause"
	_replay_button.disabled = not has_result or replaying
	_close_floor_button.disabled = not has_result or not replay_finished or page_recorded
	_next_floor_button.disabled = not page_recorded or result.get("status", "") != "victory" or not replay_finished or replaying

func update_run_progress() -> void:
	_run_progress.text = "Niveau %d · EXP %d/%d · Étage %d · %d page(s) au carnet" % [level, xp, RunJournal.XP_PER_LEVEL, int(floor.get("depth", 1)), pages.size()]

func update_notebook() -> void:
	var has_pages: bool = not pages.is_empty()
	_previous_page_button.disabled = not has_pages or page_index <= 0
	_next_page_button.disabled = not has_pages or page_index >= pages.size() - 1
	_page_label.text = "Page %d / %d" % [page_index + 1, pages.size()] if has_pages else "Aucune page"
	_notebook.text = Notebook.render_notebook_page(pages[page_index], page_index + 1, pages.size()) if has_pages else ""

func update_hp() -> void:
	if result.is_empty():
		_player_name.text = "Joueur"
		_enemy_name.text = "Ennemi"
		_player_hp_bar.value = 0
		_enemy_hp_bar.value = 0
		_player_hp_label.text = "—"
		_enemy_hp_label.text = "—"
		return
	var combat: Dictionary = {}
	for candidate in result.get("combats", []):
		if int(candidate["combat_index"]) == current_combat_index:
			combat = candidate
			break
	if combat.is_empty() and not result["combats"].is_empty():
		combat = result["combats"][0]
	if combat.is_empty():
		return
	_player_name.text = str(combat["player"]["name"])
	_enemy_name.text = str(combat["enemy"]["name"])
	_player_hp_bar.max_value = float(combat["player"]["max_hp"])
	_player_hp_bar.value = player_hp
	_enemy_hp_bar.max_value = float(combat["enemy"]["max_hp"])
	_enemy_hp_bar.value = enemy_hp
	_player_hp_label.text = "%s / %s PV" % [_format_number(player_hp), _format_number(float(combat["player"]["max_hp"]))]
	_enemy_hp_label.text = "%s / %s PV" % [_format_number(enemy_hp), _format_number(float(combat["enemy"]["max_hp"]))]

func _append_journal_frame(frame: Dictionary) -> void:
	var event: Dictionary = frame["event"]
	var critical: String = " · CRITIQUE" if bool(event["critical"]) else ""
	_journal.add_text("C%d · R%d · A%d · %s → %s · brut %s / appliqué %s%s · PV défenseur %s\n" % [
		int(event["combat_index"]), int(event["round"]), int(event["attack_index"]),
		event["attacker_id"], event["defender_id"],
		_format_number(float(event["raw_damage"])), _format_number(float(event["amount"])),
		critical, _format_number(float(event["defender_hp"])),
	])

func finish_replay() -> void:
	_timer.stop()
	replay_finished = true
	paused = false
	_refresh_controls()
	if result.is_empty():
		return
	if result["status"] == "victory":
		_set_status("Victoire — tu peux maintenant clore l’étage dans le carnet.", "victory")
		return
	var boss_timeout: bool = RunJournal.is_boss_timeout(floor, result)
	_set_status("Défaite — limite de rounds du boss atteinte. Tu peux clore le bilan." if boss_timeout else "Défaite — le joueur est à 0 PV. Tu peux clore le bilan.", "defeat")

func show_next_frame() -> void:
	if result.is_empty():
		_timer.stop()
		_refresh_controls()
		return
	if frame_index >= frames.size():
		finish_replay()
		return
	var frame: Dictionary = frames[frame_index]
	var event: Dictionary = frame["event"]
	current_combat_index = int(event["combat_index"])
	player_hp = float(frame["player_hp"])
	enemy_hp = float(frame["enemy_hp"])
	update_hp()
	_append_journal_frame(frame)
	frame_index += 1
	_set_status("Combat %d/%d · round %d · %s → %s" % [current_combat_index, result["combats"].size(), int(event["round"]), event["attacker_id"], event["defender_id"]])
	if frame_index >= frames.size():
		finish_replay()

func start_timer() -> void:
	if result.is_empty() or frames.is_empty() or frame_index >= frames.size():
		_refresh_controls()
		return
	_timer.start()
	paused = false
	replay_finished = false
	_refresh_controls()
	show_next_frame()

func reset_replay() -> void:
	_timer.stop()
	frame_index = 0
	replay_finished = false
	paused = false
	_journal.clear()
	if result.is_empty():
		update_hp()
		_refresh_controls()
		return
	current_combat_index = int(result["combats"][0]["combat_index"])
	player_hp = Journal.get_combat_start_player_hp(result, current_combat_index, healing)
	enemy_hp = float(result["combats"][0]["enemy"]["max_hp"])
	update_hp()
	_set_status("Prêt à rejouer %d événements." % frames.size())
	_refresh_controls()

func _no_crit() -> float:
	return 0.99

func run_demo() -> void:
	if page_recorded:
		return
	var selected_healing: float = float(_healing_input.value)
	if not is_finite(selected_healing) or selected_healing < 0.0:
		_set_status("Le nombre de soins doit être un nombre positif ou nul.")
		return
	_timer.stop()
	healing = selected_healing
	if floor.is_empty() or run_build.is_empty():
		var initial: Dictionary = RunScenario.prepare_initial_run()
		if initial.is_empty():
			_set_status("Impossible de préparer la run.", "defeat")
			return
		floor = initial["floor"]
		run_build = initial["build"]
	result = RunFloor.run_floor(floor, run_build, {"random": Callable(self, "_no_crit"), "healing_between_combats": healing})
	if result.is_empty():
		_set_status("Impossible de simuler l’étage.", "defeat")
		return
	frames = Journal.create_journal_frames(result, healing)
	update_run_progress()
	reset_replay()
	start_timer()

func toggle_pause() -> void:
	if not _timer.is_stopped():
		_timer.stop()
		paused = true
		_refresh_controls()
		_set_status("Rejeu en pause.")
		return
	if not result.is_empty() and not replay_finished:
		start_timer()

func replay() -> void:
	if result.is_empty():
		return
	reset_replay()
	start_timer()

func close_floor() -> void:
	if floor.is_empty() or result.is_empty() or not replay_finished or page_recorded:
		return
	var page: Dictionary = RunJournal.create_run_journal_page(floor, result, level, xp)
	if page.is_empty():
		_set_status("Impossible de clore cet étage.", "defeat")
		return
	pages.append(page)
	level = int(page["level_after"])
	xp = int(page["xp_after"])
	page_index = pages.size() - 1
	page_recorded = true
	update_notebook()
	update_run_progress()
	_refresh_controls()
	_set_status("Étage %d ajouté au carnet. %d EXP gagnés." % [int(page["depth"]), int(page["experience_gained"])], page["status"])

func go_to_next_floor() -> void:
	if floor.is_empty() or not page_recorded or result.get("status", "") != "victory" or not replay_finished:
		return
	var next: Dictionary = RunScenario.prepare_next_run_floor(floor)
	if next.is_empty():
		_set_status("Impossible de préparer l’étage suivant.", "defeat")
		return
	floor = next["floor"]
	run_build = next["build"]
	result = {}
	frames = []
	frame_index = 0
	page_recorded = false
	replay_finished = false
	paused = false
	_journal.clear()
	update_hp()
	update_run_progress()
	_refresh_controls()
	run_demo()

func start_new_run() -> void:
	_timer.stop()
	floor = {}
	run_build = {}
	result = {}
	frames = []
	frame_index = 0
	pages = []
	page_index = 0
	level = 1
	xp = 10
	page_recorded = false
	replay_finished = false
	paused = false
	current_combat_index = 0
	player_hp = 0.0
	enemy_hp = 0.0
	_journal.clear()
	update_notebook()
	update_hp()
	update_run_progress()
	_refresh_controls()
	run_demo()

func show_page(index: int) -> void:
	if index < 0 or index >= pages.size():
		return
	page_index = index
	update_notebook()
