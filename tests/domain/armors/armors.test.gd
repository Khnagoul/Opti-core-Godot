extends RefCounted

const Content = preload("res://data/content.gd")
const Armors = preload("res://scripts/domain/armors/armors.gd")

static func run(t) -> void:
	var definitions: Array = Content.armors()
	t.check(Armors.ARMOR_SLOTS.size() == 10, "10 emplacements d’armure")
	for slot in Armors.ARMOR_SLOTS:
		t.check(Armors.get_armors_by_slot(definitions, slot).size() == 2, "Deux armures pour " + slot)
	t.check(Armors.get_armor_value(definitions[0]) == 6.0, "Valeur du casque de cuir")
	t.check(Armors.get_armor_value(definitions[7]) == 70.0, "Valeur de l’égide prisme")
	t.check(Armors.get_total_armor_value(definitions) == 405.0, "Valeur totale des 20 armures")
