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

func _count_meshes(node: Node) -> int:
	var count: int = 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _run() -> void:
	var scene: Node3D = load("res://scenes/arena.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	_check(scene._crystals.size() == 9, "Neuf cristaux animés")
	_check(scene._hero != null and scene._enemy != null, "Héros et ennemi présents")
	_check(_count_meshes(scene) >= 20, "Structure 3D complète")
	_check(load("res://assets/shaders/toon.gdshader") != null and load("res://assets/shaders/outline.gdshader") != null, "Shaders toon et contours chargés")
	scene.queue_free()
	await process_frame
	if _failures == 0:
		print("OK — structure de l’arène validée")
		quit(0)
	else:
		printerr("ÉCHEC — %d erreur(s) dans l’arène" % _failures)
		quit(1)
