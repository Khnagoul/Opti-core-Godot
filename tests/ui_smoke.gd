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

func _find_tabs(node: Node) -> TabContainer:
	if node is TabContainer:
		return node
	for child in node.get_children():
		var found: TabContainer = _find_tabs(child)
		if found != null:
			return found
	return null

func _run() -> void:
	var scene: Control = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var tabs: TabContainer = _find_tabs(scene)
	_check(tabs != null and tabs.get_tab_count() == 2 and tabs.get_tab_title(0) == "Combat rapide" and tabs.get_tab_title(1) == "Journal de run", "Les onglets Combat rapide et Journal de run sont présents")
	_check(scene._weapon_option.item_count == 20 and scene._gem_option.item_count == 21, "L’interface expose les 20 armes et 20 gemmes")
	_check(scene._stats_label.text.contains("PV max 60"), "L’interface affiche les 60 PV du build initial")
	_check(scene._stats_label.text.contains("DPS moyen 5.145"), "L’interface affiche le DPS de référence")
	scene._on_run_pressed()
	await process_frame
	_check(not scene._result_label.text.is_empty(), "Le bouton produit un résultat")
	_check(scene._log.get_parsed_text().contains("Combat 1"), "Le journal affiche le premier combat")
	_check(scene._log.get_parsed_text().contains("Joueur test"), "Le journal identifie le joueur")
	scene._weapon_option.select(1)
	scene._on_build_changed(1)
	_check(scene._result_label.text.contains("Build modifié"), "Changer d’arme actualise l’interface")
	_check(scene._gem_option.disabled, "La gemme est désactivée pour une arme sans socket")
	scene._on_run_pressed()
	await process_frame
	_check(not scene._result_label.text.is_empty() and scene._log.get_parsed_text().contains("Combat 1"), "Un combat reste possible sans socket")
	scene.queue_free()
	await process_frame
	if _failures == 0:
		print("OK — test de fumée de l’interface réussi")
		quit(0)
	else:
		printerr("ÉCHEC — %d erreur(s) dans le test de fumée" % _failures)
		quit(1)
