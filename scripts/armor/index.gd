extends RefCounted

const Labels = preload("res://scripts/armor/labels.gd")
const ARMOR_SLOT_LABELS = Labels.ARMOR_SLOT_LABELS

static func get_armor_slot_label(slot: String) -> String:
	return Labels.get_armor_slot_label(slot)
