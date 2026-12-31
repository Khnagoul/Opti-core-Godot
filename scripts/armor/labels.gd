extends RefCounted

const ARMOR_SLOT_LABELS = {
	"head": "Casque",
	"neck": "Amulette",
	"shoulders": "Épaulières",
	"chest": "Plastron",
	"wrists": "Brassards",
	"hands": "Gants",
	"waist": "Ceinture",
	"legs": "Jambières",
	"feet": "Bottes",
	"ring": "Anneau",
}

static func get_armor_slot_label(slot: String) -> String:
	return str(ARMOR_SLOT_LABELS.get(slot, ""))
