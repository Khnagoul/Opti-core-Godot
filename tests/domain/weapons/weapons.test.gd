extends RefCounted

const Content = preload("res://data/content.gd")
const Weapons = preload("res://scripts/domain/weapons/weapons.gd")

static func run(t) -> void:
	var definitions: Array = Content.weapons()
	t.check(definitions.size() == 20, "20 armes chargées")
	t.check(Weapons.get_weapons_by_slot(definitions, "main_hand").size() == 10, "10 armes à une main")
	t.check(Weapons.get_weapons_by_slot(definitions, "two_hand").size() == 6, "6 armes à deux mains")
	t.check(Weapons.get_weapons_by_slot(definitions, "ranged").size() == 4, "4 armes à distance")
	var first: Dictionary = definitions[0]
	var last: Dictionary = definitions[19]
	var first_stats: Dictionary = Weapons.get_weapon_stats(first)
	var last_stats: Dictionary = Weapons.get_weapon_stats(last)
	t.check(float(first["base_damage"]) == 1.0 and first["damage_type"] == "melee", "Première arme conforme")
	t.check(Weapons.get_weapon_damage(first, first_stats)["raw_damage"] == 2.0, "Dégâts de la première arme")
	t.check(float(last["base_damage"]) == 14.0 and Weapons.get_weapon_damage(last, last_stats)["raw_damage"] == 21.0, "Dégâts de la dernière arme")
	t.check(Content.find_by_id(definitions, "baton-ancien")["damage_type"] == "magic", "Arme magique distinguée")
	t.check(Content.find_by_id(definitions, "arc-court")["damage_type"] == "ranged", "Arme à distance distinguée")
