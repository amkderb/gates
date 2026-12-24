extends RefCounted

const PATH := "user://gates_save.json"
const VERSION := "1.0"

static func default_data() -> Dictionary:
	return {
		"v": 1,
		"version": VERSION,
		"level": 1,
		"xp": 0,
		"gold": 0,
		"stat_points": 0,
		"str": 5,
		"agi": 5,
		"vit": 5,
		"int": 5,
		"clears": [0, 0, 0, 0],
		"bosses": 0,
		"gear": {"weapon": {}, "armor": {}, "accessory": {}},
		"inventory": [],
		"shadows": [],
		"streak": 0,
		"last_daily": "",
		"quest_date": "",
		"quest_done": false,
		"eggs": {},
		"counters": {},
		"total_kills": 0,
		"total_gold_earned": 0
	}

static func load_data() -> Dictionary:
	var d: Dictionary = default_data()
	if FileAccess.file_exists(PATH):
		var f: FileAccess = FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var txt: String = f.get_as_text()
			f.close()
			var parsed: Variant = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY:
				var pd: Dictionary = parsed
				for k in pd.keys():
					d[k] = pd[k]
	return d

static func save_data(d: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))
		f.close()
