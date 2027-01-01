extends SceneTree

const TestContext = preload("res://tests/test_context.gd")
const ReferenceDataTest = preload("res://tests/reference/data.test.gd")
const SaveTest = preload("res://tests/domain/save/save.test.gd")

func _initialize() -> void:
	var context = TestContext.new()
	ReferenceDataTest.run(context)
	SaveTest.run(context)
	if context.failures == 0:
		print("OK — %d vérifications GDScript réussies dans 2 suites d’archive" % context.checks)
		quit(0)
	else:
		printerr("ÉCHEC — %d échec(s) sur %d vérifications" % [context.failures, context.checks])
		quit(1)
