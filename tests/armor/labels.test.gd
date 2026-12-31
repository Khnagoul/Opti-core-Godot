extends RefCounted

const Armors = preload("res://scripts/domain/armors/armors.gd")
const Labels = preload("res://scripts/armor/labels.gd")

static func run(t) -> void:
	var label_slots: Array = Labels.ARMOR_SLOT_LABELS.keys()
	label_slots.sort()
	var armor_slots: Array = Armors.ARMOR_SLOTS.duplicate()
	armor_slots.sort()
	t.check(label_slots == armor_slots, "Les labels couvrent exactement les slots canoniques")
	var actual: Array = []
	for slot in Armors.ARMOR_SLOTS:
		actual.append(Labels.get_armor_slot_label(slot))
	t.check(actual == ["Casque", "Amulette", "Épaulières", "Plastron", "Brassards", "Gants", "Ceinture", "Jambières", "Bottes", "Anneau"], "Labels français dans l’ordre canonique")
	t.check(Labels.get_armor_slot_label("head") == "Casque" and Labels.get_armor_slot_label("ring") == "Anneau", "Labels retrouvés par identifiant")
