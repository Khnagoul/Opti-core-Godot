extends RefCounted

var checks: int = 0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL — " + message)

func near(actual: float, expected: float, tolerance: float, message: String) -> void:
	check(absf(actual - expected) <= tolerance, "%s (attendu : %f, obtenu : %f)" % [message, expected, actual])

func values(items: Array, key: String) -> Array:
	var result: Array = []
	for item in items:
		result.append(item[key])
	return result

func combat_player_hp(combats: Array) -> Array:
	var result: Array = []
	for combat in combats:
		result.append(float(combat["player"]["hp"]))
	return result

func no_crit() -> float:
	return 0.99

func crit() -> float:
	return 0.0

func options() -> Dictionary:
	return {"random": Callable(self, "no_crit")}

func crit_options() -> Dictionary:
	return {"random": Callable(self, "crit")}
