extends RefCounted

# 5.9: THE CLASS TABLE - the one place class numbers live.
# save["class"] holds one of the ids below, or "" (neutral: nothing chosen yet).
# Four hooks read this file and nowhere else:
#   1. player damage out   -> derived_stats()["power"] x damage_out(id)
#   2. shadow count cap    -> shadow_army_cap(): base clamp, then + cap_add, clamped to cap_max
#   3. shadow attack       -> shadow_atk_bonus(): army_bonus() x shadow_atk(id); health side stays army_bonus()
#   4. skill cooldown      -> effective_skill_cd(id): "cd" override or the base x cd_mult
# Every lookup is neutral when the id is "" or unknown, so a player who has not chosen
# plays exactly as in 5.8.

const IDS: Array = ["shadow_monarch", "rulers_vessel", "devourer"]

const TABLE: Dictionary = {
	"shadow_monarch": {
		"name": "SHADOW MONARCH",
		"line": "Your army grows by one and strikes 25 percent harder. Shadow Command is yours to wield. Your own strikes weaken 8 percent.",
		"number": "ARMY 3 / 4 / 5  ·  SHADOW ATK x1.25  ·  OWN DMG x0.92",
		"system_line": "[You are the Shadow Monarch.]",
		"damage_out": 0.92,
		"cap_add": 1, "cap_min": 1, "cap_max": 5,
		"shadow_atk": 1.25, "shadow_hp": 1.0,
		"cd": {"command": 12.0},
		"command_own": true,
		"command_dur_add": 2.0, "command_mult_add": 0.15,
		"commands_focus": true
	},
	"rulers_vessel": {
		"name": "RULER'S VESSEL",
		"line": "Your own strikes land 12 percent harder and Shadow Command returns 20 percent sooner. Your army holds one fewer.",
		"number": "OWN DMG x1.12  ·  CD x0.8  ·  ARMY 1 / 2 / 3",
		"system_line": "[You are the Ruler's Vessel.]",
		"damage_out": 1.12,
		"cap_add": -1, "cap_min": 1, "cap_max": 4,
		"shadow_atk": 1.0, "shadow_hp": 1.0,
		"cd_mult": 0.8,
		"command_own": false,
		"command_dur_add": 0.0, "command_mult_add": 0.0,
		"commands_focus": false
	},
	"devourer": {
		"name": "DEVOURER",
		"line": "Your shadows drink deep: they strike 15 percent harder and stand 15 percent taller, but Shadow Command is slower to return.",
		"number": "SHADOW ATK x1.15  ·  SHADOW HP x1.15  ·  CD x1.25",
		"system_line": "[You are the Devourer.]",
		"damage_out": 1.0,
		"cap_add": 0, "cap_min": 1, "cap_max": 4,
		"shadow_atk": 1.15, "shadow_hp": 1.15,
		"cd_mult": 1.25,
		"command_own": false,
		"command_dur_add": 0.0, "command_mult_add": 0.0,
		"commands_focus": false
	}
}

static func has_id(id: String) -> bool:
	return TABLE.has(id)

static func def(id: String) -> Dictionary:
	if TABLE.has(id):
		return TABLE[id]
	return {}

static func display_name(id: String) -> String:
	var d: Dictionary = def(id)
	if d.is_empty():
		return ""
	return str(d.get("name", ""))

static func damage_out(id: String) -> float:
	return float(def(id).get("damage_out", 1.0))

static func cap(id: String, base: int) -> int:
	var d: Dictionary = def(id)
	if d.is_empty():
		return base
	var v: int = base + int(d.get("cap_add", 0))
	return int(clamp(v, int(d.get("cap_min", 1)), int(d.get("cap_max", base))))

static func shadow_atk(id: String) -> float:
	return float(def(id).get("shadow_atk", 1.0))

static func shadow_hp(id: String) -> float:
	return float(def(id).get("shadow_hp", 1.0))

static func skill_cd(id: String, sid: String, base: float) -> float:
	var d: Dictionary = def(id)
	if d.is_empty():
		return base
	var cds: Variant = d.get("cd", {})
	if typeof(cds) == TYPE_DICTIONARY and (cds as Dictionary).has(sid):
		return float((cds as Dictionary)[sid])
	return base * float(d.get("cd_mult", 1.0))

static func command_own(id: String) -> bool:
	return bool(def(id).get("command_own", false))

static func command_dur_add(id: String) -> float:
	return float(def(id).get("command_dur_add", 0.0))

static func command_mult_add(id: String) -> float:
	return float(def(id).get("command_mult_add", 0.0))

static func commands_focus(id: String) -> bool:
	return bool(def(id).get("commands_focus", false))
