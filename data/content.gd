extends RefCounted

static func bonus(stat: String, value: float, unit: String = "flat") -> Dictionary:
	return {"stat": stat, "value": value, "unit": unit}

static func weapons() -> Array:
	return [
		{
			"id": "lame-rouillee",
			"kind": "equipment",
			"name": "Lame rouillée",
			"description": "Une lame simple pour commencer l’aventure.",
			"rarity": "common",
			"category": "weapon",
			"slot": "main_hand",
			"base_damage": 1.0,
			"damage_type": "melee",
			"base_stats": [bonus("strength", 2.0)],
			"socket_count": 1,
			"effects": [],
			"storage_size": 2,
		},
		{
			"id": "masse-apprenti",
			"kind": "equipment",
			"name": "Masse d’apprenti",
			"description": "Une masse équilibrée pour les premiers combats.",
			"rarity": "common",
			"category": "weapon",
			"slot": "main_hand",
			"base_damage": 2.0,
			"damage_type": "melee",
			"base_stats": [bonus("strength", 2.0)],
			"socket_count": 1,
			"effects": [],
			"storage_size": 2,
		},
		{
			"id": "arc-court",
			"kind": "equipment",
			"name": "Arc court",
			"description": "Un arc souple adapté aux cibles proches.",
			"rarity": "common",
			"category": "weapon",
			"slot": "ranged",
			"base_damage": 2.0,
			"damage_type": "ranged",
			"base_stats": [bonus("agility", 2.0), bonus("ranged_damage", 1.0), bonus("hit_rating", 3.0)],
			"socket_count": 1,
			"effects": [],
			"storage_size": 3,
		},
		{
			"id": "couteau-rapide",
			"kind": "equipment",
			"name": "Couteau rapide",
			"description": "Un couteau léger qui privilégie la vitesse.",
			"rarity": "rare",
			"category": "weapon",
			"slot": "main_hand",
			"base_damage": 3.0,
			"damage_type": "melee",
			"base_stats": [bonus("strength", 2.0), bonus("haste_rating", 10.0)],
			"socket_count": 1,
			"effects": [],
			"storage_size": 2,
		},
	]

static func gems() -> Array:
	return [
		{
			"id": "force-endurance",
			"kind": "gem",
			"name": "Gemme de force et d’endurance",
			"description": "Un bonus équilibré entre force et survie.",
			"rarity": "common",
			"color": "red",
			"bonuses": [bonus("strength", 6.0), bonus("stamina", 6.0)],
			"effects": [],
			"storage_size": 1,
		},
		{
			"id": "agilite-esquive",
			"kind": "gem",
			"name": "Gemme d’agilité et d’esquive",
			"description": "Une gemme pour les builds mobiles.",
			"rarity": "common",
			"color": "red",
			"bonuses": [bonus("agility", 6.0), bonus("dodge_rating", 4.0)],
			"effects": [],
			"storage_size": 1,
		},
		{
			"id": "intelligence-mana",
			"kind": "gem",
			"name": "Gemme d’intelligence et de mana",
			"description": "Elle soutient les sorts et la régénération.",
			"rarity": "common",
			"color": "blue",
			"bonuses": [bonus("intellect", 6.0), bonus("mana_per_5_seconds", 2.0)],
			"effects": [],
			"storage_size": 1,
		},
		{
			"id": "hate-expertise",
			"kind": "gem",
			"name": "Gemme de hâte et d’expertise",
			"description": "Une gemme rapide et précise.",
			"rarity": "rare",
			"color": "yellow",
			"bonuses": [bonus("haste_rating", 8.0), bonus("expertise_rating", 4.0)],
			"effects": [],
			"storage_size": 1,
		},
	]

static func find_by_id(items: Array, id: String) -> Dictionary:
	for item in items:
		if item.get("id", "") == id:
			return item.duplicate(true)
	return {}
