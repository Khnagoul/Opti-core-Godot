extends RefCounted

const Content = preload("res://data/content.gd")
const Types = preload("res://scripts/domain/shared/types.gd")
const Storage = preload("res://scripts/domain/storage/storage.gd")
const Weapons = preload("res://scripts/domain/weapons/weapons.gd")

static func run(t) -> void:
	var definitions: Array = Content.storage_definitions()
	var registry: Dictionary = Content.content_registry()
	t.check(t.values(definitions, "name") == ["Râtelier d’armes", "Coffre d’armures", "Bibliothèque de parchemins", "Sac de gemmes"], "Noms des quatre contenants")
	t.check(t.values(definitions, "category") == Types.STORAGE_CATEGORIES, "Catégories communes des contenants")
	t.check(Content.all_content().size() == 80 and registry.size() == 80, "Contenants hors registre des 80 contenus")
	for definition in definitions:
		var storage: Dictionary = Storage.create_storage(definition)
		t.check(int(storage["capacity"]) == Content.default_storage_capacity() and storage["entries"].is_empty(), "Contenant initialisé : " + definition["id"])
		t.check(Storage.get_used_capacity(storage) == 0.0 and not registry.has(definition["id"]), "Capacité initiale et registre : " + definition["id"])
		var item: Dictionary = {"id": definition["id"] + "-item", "name": "Objet de test", "category": definition["category"], "storage_size": 1}
		var stored: Dictionary = Storage.add_to_storage(storage, item)
		t.check(Storage.get_stored_quantity(stored) == 1 and Storage.get_used_capacity(stored) == 1.0, "Catégorie acceptée : " + definition["category"])

	var weapon: Dictionary = {"id": "epee", "name": "Épée", "category": "weapon", "storage_size": 2}
	var gem: Dictionary = {"id": "ruby", "name": "Rubis", "category": "gem", "storage_size": 1}
	var weapon_storage: Dictionary = Storage.create_storage(definitions[0])
	var with_weapon: Dictionary = Storage.add_to_storage(weapon_storage, weapon)
	t.check(Storage.get_stored_quantity(weapon_storage) == 0 and Storage.get_stored_quantity(with_weapon) == 1, "Ajout sans mutation du contenant initial")
	t.check(Storage.get_used_capacity(with_weapon) == 2.0, "Taille de l’arme consommée")

	var small_definition: Dictionary = definitions[0].duplicate(true)
	small_definition["capacity"] = 4
	var full: Dictionary = Storage.add_to_storage(Storage.create_storage(small_definition), weapon, 2)
	t.check(Storage.get_stored_quantity(full) == 2 and Storage.get_used_capacity(full) == 4.0 and Storage.get_remaining_capacity(full) == 0.0, "Capacité en emplacements respectée")

	var gem_storage: Dictionary = Storage.create_storage(definitions[3])
	var stored_gems: Dictionary = Storage.add_to_storage(gem_storage, gem, 3)
	t.check(Storage.get_stored_quantity(stored_gems) == 3 and Storage.get_used_capacity(stored_gems) == 3.0 and Storage.get_remaining_capacity(stored_gems) == 7.0, "Ajout de plusieurs gemmes")
	var removed_gems: Dictionary = Storage.remove_from_storage(stored_gems, gem["id"], 2)
	t.check(Storage.get_stored_quantity(removed_gems) == 1 and Storage.get_used_capacity(removed_gems) == 1.0 and Storage.get_remaining_capacity(removed_gems) == 9.0, "Retrait partiel de gemmes")
	t.check(Storage.remove_from_storage(removed_gems, gem["id"])["entries"].is_empty(), "Retrait complet de l’entrée")

	var weapon_sizes_valid: bool = true
	for definition in Content.weapons():
		var expected_size: int = 2 if definition["slot"] == "main_hand" else 3
		if int(definition["storage_size"]) != expected_size:
			weapon_sizes_valid = false
	t.check(weapon_sizes_valid, "Tailles des armes selon leurs emplacements")
	t.check(int(Content.find_by_id(Content.armors(), "plastron-cuir")["storage_size"]) == 3 and int(Content.find_by_id(Content.armors(), "jambieres-cuir")["storage_size"]) == 3, "Tailles des grosses armures")
	t.check(int(Content.find_by_id(Content.armors(), "casque-cuir")["storage_size"]) == 2 and int(Content.find_by_id(Content.armors(), "amulette-cuivre")["storage_size"]) == 1, "Tailles des autres armures")
	var small_content_valid: bool = true
	for definition in Content.gems() + Content.enchantments():
		if int(definition["storage_size"]) != 1:
			small_content_valid = false
	t.check(small_content_valid, "Gemmes et enchantements occupent un emplacement")

	var one_handed: Dictionary = Storage.to_stored_item(Weapons.get_weapons_by_slot(Content.weapons(), "main_hand")[0])
	var two_handed: Dictionary = Storage.to_stored_item(Weapons.get_weapons_by_slot(Content.weapons(), "two_hand")[0])
	t.check(one_handed == {"id": "lame-rouillee", "name": "Lame rouillée", "category": "weapon", "storage_size": 2}, "Conversion d’une arme en objet stockable")
	t.check(Storage.to_stored_item(Content.gems()[0])["category"] == "gem" and Storage.to_stored_item(Content.enchantments()[0])["category"] == "enchantment", "Catégories des objets convertis")

	var mixed_definition: Dictionary = definitions[0].duplicate(true)
	mixed_definition["capacity"] = 7
	var mixed: Dictionary = Storage.add_to_storage(Storage.create_storage(mixed_definition), one_handed, 2)
	t.check(Storage.get_used_capacity(mixed) == 4.0 and Storage.get_remaining_capacity(mixed) == 3.0, "Capacité avec armes à une main")
	mixed = Storage.add_to_storage(mixed, two_handed)
	t.check(Storage.get_stored_quantity(mixed) == 3 and Storage.get_used_capacity(mixed) == 7.0 and Storage.get_remaining_capacity(mixed) == 0.0, "Capacité combinée atteinte")
	mixed = Storage.remove_from_storage(mixed, two_handed["id"])
	t.check(Storage.get_used_capacity(mixed) == 4.0 and Storage.get_remaining_capacity(mixed) == 3.0, "Emplacements libérés au retrait")

	var heavy_armor: Dictionary = Storage.to_stored_item(Content.find_by_id(Content.armors(), "plastron-cuir"))
	var armor_definition: Dictionary = definitions[1].duplicate(true)
	armor_definition["capacity"] = 3
	var armor_storage: Dictionary = Storage.add_to_storage(Storage.create_storage(armor_definition), heavy_armor)
	t.check(Storage.get_remaining_capacity(armor_storage) == 0.0, "Grosse armure acceptée dans une capacité exacte")
	var big_gem: Dictionary = gem.duplicate(true)
	big_gem["id"] = "grosse-gemme"
	big_gem["storage_size"] = 2
	var gem_definition: Dictionary = definitions[3].duplicate(true)
	gem_definition["capacity"] = 4
	var big_gem_storage: Dictionary = Storage.add_to_storage(Storage.create_storage(gem_definition), gem, 2)
	big_gem_storage = Storage.add_to_storage(big_gem_storage, big_gem)
	t.check(Storage.get_stored_quantity(big_gem_storage) == 3 and Storage.get_used_capacity(big_gem_storage) == 4.0, "Grosse gemme de deux emplacements")
	t.check(Storage.get_used_capacity(Storage.remove_from_storage(big_gem_storage, big_gem["id"])) == 2.0, "Retrait de la grosse gemme")
