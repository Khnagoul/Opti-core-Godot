extends RefCounted

const Version = preload("res://scripts/version.gd")

static func run(t) -> void:
	t.check(Version.CORE_NAME == "Opti Core", "Le noyau expose son nom")
