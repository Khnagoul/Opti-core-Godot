extends SceneTree

var _failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS — " + message)
	else:
		_failures += 1
		printerr("FAIL — " + message)

func _finish_replay(panel: Control) -> void:
	panel._timer.stop()
	var guard: int = 0
	while not panel.replay_finished and guard < 1000:
		panel.show_next_frame()
		guard += 1

func _run() -> void:
	var panel: Control = load("res://scripts/ui/run-journal.gd").new()
	root.add_child(panel)
	await process_frame
	panel.run_demo()
	_check(not panel.result.is_empty() and not panel.frames.is_empty(), "La run produit un résultat et des frames")
	panel.toggle_pause()
	_check(panel.paused and panel._timer.is_stopped(), "Pause du rejeu")
	panel.toggle_pause()
	_check(not panel.paused, "Reprise du rejeu")
	_finish_replay(panel)
	_check(panel.replay_finished, "Rejeu terminé")
	_check(panel.healing == 0.0 and panel.result["status"] == "victory" and float(panel.result["player"]["hp"]) > 0.0, "Premier étage victorieux sans soin ni critique")
	panel.close_floor()
	_check(panel.pages.size() == 1 and panel.page_recorded, "Étage clos dans le carnet")
	_check(panel.level == 2 and panel.xp == 20 and int(panel.pages[0]["experience_gained"]) == 40, "Victoire : niveau 2, 20 EXP et 40 EXP gagnés")
	_check(panel._notebook.text.contains("JE VEUX VOIR VOS GEMMES… ET VOS REÇUS !") and panel._notebook.text.contains("Victoire"), "Citation de L’Auditeur et bilan de victoire")
	_check(panel._notebook.text.contains("Page 1 / 1") and panel._notebook.text.contains("Bilan des combats"), "Pagination et bilan dans le carnet")
	_check(not panel._next_floor_button.disabled, "Étage suivant débloqué sans soin")

	panel.go_to_next_floor()
	panel._timer.stop()
	_check(int(panel.floor["depth"]) == 2 and not panel.result.is_empty(), "Étage 2 préparé et simulé")
	_finish_replay(panel)
	_check(panel.healing == 0.0 and panel.result["status"] == "victory" and float(panel.result["player"]["hp"]) > 0.0, "Étage 2 victorieux sans soin ni critique")
	panel.close_floor()
	_check(panel.pages.size() == 2 and panel.page_recorded, "Deuxième étage ajouté au carnet")
	_check(not panel._next_floor_button.disabled, "Étage 3 débloqué sans soin")

	panel.go_to_next_floor()
	panel._timer.stop()
	_check(int(panel.floor["depth"]) == 3 and not panel.result.is_empty(), "Étage 3 préparé et simulé")
	_finish_replay(panel)
	_check(panel.healing == 0.0 and panel.result["status"] == "victory" and float(panel.result["player"]["hp"]) > 0.0, "Étage 3 victorieux sans soin ni critique")

	panel.start_new_run()
	panel._timer.stop()
	_check(panel.pages.is_empty() and panel.level == 1 and panel.xp == 10, "Nouvelle run réinitialisée")
	_check(panel.healing == 0.0 and panel.result["status"] == "victory", "Nouvelle run encore victorieuse avec zéro soin")
	panel.queue_free()
	await process_frame
	if _failures == 0:
		print("OK — parcours complet du journal de run sans soin obligatoire réussi")
		quit(0)
	else:
		printerr("ÉCHEC — %d erreur(s) dans le journal de run" % _failures)
		quit(1)
