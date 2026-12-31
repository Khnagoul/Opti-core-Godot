extends RefCounted

const Save = preload("res://scripts/domain/save/save.gd")

static func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

static func run(t) -> void:
	var path: String = "user://opti-core-test-meta.json"
	_remove(path)
	var initial: Dictionary = Save.create_meta()
	t.check(int(initial["fragments"]) == 0 and int(initial["best_floor"]) == 0 and int(initial["runs"]) == 0 and int(initial["victories"]) == 0, "Méta-progression initiale à zéro")
	t.check(initial["unlocked"].has("lame-rouillee") and initial["unlocked"].has("force-endurance"), "Contenus gratuits débloqués par défaut")
	t.check(Save.load_meta(path)["unlocked"] == initial["unlocked"], "Chargement par défaut sans fichier")

	var custom: Dictionary = {
		"fragments": 12,
		"best_floor": 3,
		"runs": 4,
		"victories": 2,
		"unlocked": ["lame-rouillee", "unknown", "force-endurance", "lame-rouillee"],
	}
	t.check(Save.save_meta(custom, path), "Sauvegarde JSON écrite")
	var loaded: Dictionary = Save.load_meta(path)
	t.check(int(loaded["fragments"]) == 12 and int(loaded["best_floor"]) == 3 and int(loaded["runs"]) == 4 and int(loaded["victories"]) == 2, "Compteurs rechargés")
	t.check(not loaded["unlocked"].has("unknown"), "Identifiant inconnu filtré au chargement")
	t.check(loaded["unlocked"].count("lame-rouillee") == 1 and loaded["unlocked"].has("force-endurance"), "Déblocages dédupliqués et conservés")

	var negative: Dictionary = custom.duplicate(true)
	negative["fragments"] = -4
	negative["best_floor"] = -2
	Save.save_meta(negative, path)
	loaded = Save.load_meta(path)
	t.check(int(loaded["fragments"]) == 0 and int(loaded["best_floor"]) == 0, "Nombres négatifs normalisés à zéro")

	var legacy: Dictionary = custom.duplicate(true)
	legacy.erase("best_floor")
	legacy["bestFloor"] = 5
	Save.save_meta(legacy, path)
	t.check(int(Save.load_meta(path)["best_floor"]) == 5, "Ancienne clé bestFloor relue")

	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{json invalide")
	file.close()
	loaded = Save.load_meta(path)
	t.check(int(loaded["fragments"]) == 0 and loaded["unlocked"].has("lame-rouillee"), "JSON invalide remplacée par les valeurs par défaut")
	_remove(path)
