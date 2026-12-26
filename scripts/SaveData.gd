extends RefCounted

const PATH := "user://gates_save.json"
const VERSION := "4.0"
const BACKUP_PATH := "user://gates_save_backup.json"
const TMP_PATH := "user://gates_save.tmp"

static func default_settings() -> Dictionary:
	return {
		"quality": "MEDIUM",
		"glow": true,
		"shadows": false,
		"particles": true,
		"res_scale": 85,
		"camera": "third",
		"fov": 62,
		"sfx": true,
		"sfx_vol": 80,
		"music_vol": 45,
		"fp_view": true,
		"shake": true,
		"dmg_numbers": true,
		"auto_quality": true,
		"haptics": true,
		"fps_cap": 60,
		"lang": "en",
		"text_size": "normal",
		"contrast": "off",
		"reduce_motion": false,
		"captions": false,
		"screen_reader": false,
		"btn_size": 100,
		"btn_opacity": 100,
		"left_handed": false,
		"hold_attack": false
	}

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
		"pt_atk": 0,
		"pt_def": 0,
		"pt_hp": 0,
		"pt_crit": 0,
		"loadout": ["dagger", "longsword"],
		"weapon_idx": 0,
		"weapon_copies": {"dagger": 1, "longsword": 1},
		"skill_runes": {},
		"skill_rune_rar": {},
		"artifacts": {},
		"shades": 0,
		"traces": 0,
		"abyssal": 0,
		"army_lv": 0,
		"shadow_leader": -1,
		"hunters": ["yoo_jinho"],
		"hunter_team": ["yoo_jinho", "", ""],
		"hunter_mode": "",
		"milestones": {},
		"perfect_dash": 0,
		"clears": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"bosses": 0,
		"gear": {"weapon": {}, "armor": {}, "accessory": {}},
		"inventory": [],
		"shadows": [],
		"skill_lv": {},
		"skill_seen": {},
		"squad_lv": 0,
		"shadow_train": 0,
		"rank_seen": "E",
		"achievements": {},
		"streak": 0,
		"last_daily": "",
		"login_streak": 0,
		"login_last": "",
		"quest_date": "",
		"quest_done": false,
		"quest_claimed": false,
		"quests": {},
		"difficulty": 0,
		"endless": false,
		"boss_rush": false,
		"ng_plus": 0,
		"ending_seen": false,
		"challenge": {"daily_key": "", "daily_best": 0, "daily_done": false, "weekly_key": "", "weekly_best": 0, "weekly_done": false},
		"endless_best": 0,
		"tower_floor": 1,
		"tower_best": 0,
		"tower_claimed": 0,
		"tower_cleared": false,
		"story_read": {},
		"story_claimed": {},
		"tut_done": false,
		"tut2": {"combat": false, "hub": false, "done": false, "skipped": false},
		"backup_date": "",
		"best_combo": 0,
		"counters": {},
		"total_kills": 0,
		"total_gold_earned": 0,
		"play_sec": 0.0,
		"deaths": 0,
		"hub_last": 0.0,
		"idle_bank": 0.0,
		"activity_claimed_once": false,
		"m4": {},
		"settings": default_settings()
	}

static func load_data() -> Dictionary:
	var d: Dictionary = default_data()
	# Try the real save, then an interrupted write, then the backup.
	# A file that is not a valid save must never wipe a player's progress.
	var loaded: Dictionary = {}
	for p in [PATH, TMP_PATH, BACKUP_PATH]:
		loaded = _read_dict(p)
		if not loaded.is_empty():
			break
	if not loaded.is_empty():
		for k in loaded.keys():
			d[k] = loaded[k]
	var defs: Dictionary = default_settings()
	if typeof(d.get("settings")) != TYPE_DICTIONARY:
		d["settings"] = defs
	else:
		var st: Dictionary = d["settings"]
		for k in defs.keys():
			if not st.has(k):
				st[k] = defs[k]
		d["settings"] = st
	d.erase("eggs")
	d["version"] = VERSION
	return d

static func _read_dict(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var pd: Dictionary = parsed
	# Every real save has these two; anything else is truncated or foreign.
	if not pd.has("level") or not pd.has("gold"):
		return {}
	return pd

static func save_data(d: Dictionary) -> void:
	# Write to a temp file, prove it parses, then swap it in.
	# Overwriting the live save directly loses everything if the app is killed mid-write.
	var f: FileAccess = FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(d))
	f.flush()
	f.close()
	if _read_dict(TMP_PATH).is_empty():
		return
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)
	DirAccess.rename_absolute(TMP_PATH, PATH)

static func write_backup(d: Dictionary) -> bool:
	var f: FileAccess = FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	return true

static func has_backup() -> bool:
	return FileAccess.file_exists(BACKUP_PATH)

static func read_backup() -> Dictionary:
	if not FileAccess.file_exists(BACKUP_PATH):
		return {}
	var f: FileAccess = FileAccess.open(BACKUP_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		var d: Dictionary = parsed
		if d.has("level") and d.has("gold"):
			return d
	return {}
