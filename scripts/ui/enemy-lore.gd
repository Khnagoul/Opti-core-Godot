extends RefCounted

const LORE_BY_ROLE = {
	"combat-1": {
		"name": "Slime Grippo",
		"quote": "Je m’appelle Grippo… et je suis déjà en retard pour ma propre mort !",
		"lore": "Les slimes des premières galeries gardent les miettes des anciens explorateurs. Grippo prétend que ce sont des provisions.",
	},
	"combat-2": {
		"name": "Squelette Comptable",
		"quote": "Vos PV sont une erreur de calcul que je vais corriger !",
		"lore": "Les squelettes comptent les dettes des runners. Leur encre invisible apparaît seulement sur les pages de défaite.",
	},
	"combat-3": {
		"name": "Gargouille du Pont",
		"quote": "Je garde ce pont depuis 300 ans… personne ne m’a jamais apporté de café.",
		"lore": "Derrière le pont se trouve la première porte du Core. Les gargouilles ont été créées pour empêcher qu’elle ne s’ouvre trop vite.",
	},
	"boss": {
		"name": "L’Auditeur",
		"quote": "JE VEUX VOIR VOS GEMMES… ET VOS REÇUS !",
		"lore": "L’Auditeur ne cherche pas votre or : il cherche la preuve que votre build est réellement optimisé.",
	},
}

static func get_enemy_lore(enemy_id: String, fallback_name: String) -> Dictionary:
	var exact_roles: Dictionary = {
		"etage-1-combat-1": "combat-1",
		"etage-1-combat-2": "combat-2",
		"etage-1-combat-3": "combat-3",
		"etage-1-boss": "boss",
	}
	if exact_roles.has(enemy_id):
		return LORE_BY_ROLE[exact_roles[enemy_id]].duplicate(true)
	var regex := RegEx.new()
	regex.compile("^etage-\\d+-(combat-[1-3]|boss)$")
	var match: RegExMatch = regex.search(enemy_id)
	if match != null and LORE_BY_ROLE.has(match.get_string(1)):
		return LORE_BY_ROLE[match.get_string(1)].duplicate(true)
	var display_name: String = fallback_name.strip_edges()
	return {
		"name": display_name if not display_name.is_empty() else "Adversaire inconnu",
		"quote": "Une page de plus… et toujours pas de reçu pour cette rencontre !",
		"lore": "Cet adversaire n’a pas encore de fiche dans le carnet. Son histoire reste à découvrir dans les prochains étages.",
	}
