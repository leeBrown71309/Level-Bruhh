## Level definitions, mirroring the reference `LEVEL_DEFS` table.
##
## Only Level 1 ("La Cage de Chargement") is implemented; the surrounding
## framework (level list, narrator events, hints, taunts) is kept generic so
## future levels can be appended here without touching the engine.
##
## A level is a plain [Dictionary]. Geometry uses logical world units; the ground
## band is y 480 -> 540. Each solid is `{ "rect": Rect2, "solid": bool, "visible": bool }`.
class_name Levels


## Returns a fresh copy of every level definition (fresh dicts so per-run mutation is safe).
static func defs() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	list.append(_level_01_loading_cage())
	return list


## Niveau 1 — La Cage de Chargement (nom interne masqué en jeu).
## Thème : l'impatience tue, la patience libère.
static func _level_01_loading_cage() -> Dictionary:
	return {
		"name": "Le Faux Chargement",
		"spawn": Vector2(60, 450),
		"goal": Rect2(895, 450, 30, 30),
		"platforms": [
			{"rect": Rect2(0, 480, 960, 60), "solid": true, "visible": true},
		],
		"cage": {
			"rect": Rect2(340, 250, 260, 230), # visible cage, bottom on the ground (y=480)
			"entry_x": 410.0, # player center crossing this slams the gate shut
			"fill_rate": 1.0 / 5000.0, # bar progress per ms (~5s to 98%, then freezes)
			"bar": Rect2(372, 308, 196, 22),
			"btn_wait": Rect2(372, 352, 98, 40), # correct: silently unlocks the exit
			"btn_skip": Rect2(476, 352, 98, 40), # trap: instant death
		},
		"hint": "La patience récompense… 🐢",
		"hint_threshold": 3,
		"taunt": "Tu as voulu sauter le chargement ? 💀",
		"narrator": {
			"wait": {
				"text": "Sérieux ? Tu cliques « ATTENDRE »… et tu attends vraiment ? 🙄",
				"delay": 1500.0, "dur": 5000.0,
			},
			"idle": {
				"text": "Toujours planté là ? Le sol ne bougera pas, tu sais. 😏",
				"delay": 0.0, "dur": 6000.0,
			},
			"death": {
				"text": "« PASSER ». Audacieux. Stupide, mais audacieux. 💀",
				"delay": 250.0, "dur": 5500.0,
			},
		},
	}
