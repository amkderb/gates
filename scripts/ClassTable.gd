extends RefCounted

# 6.7: THE CLASS TABLE - the one place class numbers live, now with three stages per job.
# save["class"] holds one of the job ids below, or "" (neutral: nothing chosen yet).
# save["bonus_points"] is one point per enemy killed; it chooses the job stage:
#   stage 0 (base)   : bonus points 0 .. 59
#   stage 1 (second) : bonus points 60 .. 149
#   stage 2 (final)  : bonus points 150 and up
# (ClassTable.STAGE_KILLS). A save that chose a job before 6.7 keeps it, and its stage
# comes from the kills on record.
#
# Every lookup is neutral when the id is "" or unknown, so a player who has not chosen
# plays exactly as before.

const IDS: Array = ["shadow_monarch", "rulers_vessel", "devourer"]
const STAGE_COUNT: int = 3
const STAGE_KILLS: Array = [60, 150]

const CLASSES: Dictionary = {
	"shadow_monarch": {
		"path": "SHADOW MONARCH",
		"stages": [
			{
				"name": "NECROMANCER",
				"line": "Your shadow army grows by one and strikes 25 percent harder. Shadow Command is yours on a 12 second cooldown. Your own strikes weaken 8 percent.",
				"number": "ARMY +1 TO 5  ·  SHADOW ATK x1.25  ·  COMMAND 12s  ·  OWN DMG x0.92",
				"system_line": "[You are the Necromancer.]",
				"damage_out": 0.92,
				"cap_add": 1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.25, "shadow_hp": 1.0,
				"cd": {"command": 12.0},
				"command_own": true,
				"command_dur_add": 2.0, "command_mult_add": 0.15,
				"commands_focus": true,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "NECROMANCER KING",
				"line": "Two more shadows answer your call and strike 40 percent harder. Shadow Command returns on a 10 second cooldown.",
				"number": "ARMY +2 TO 6  ·  SHADOW ATK x1.40  ·  COMMAND 10s",
				"system_line": "[Your job has advanced. You are the Necromancer King.]",
				"damage_out": 1.0,
				"cap_add": 2, "cap_min": 1, "cap_max": 6,
				"shadow_atk": 1.40, "shadow_hp": 1.0,
				"cd": {"command": 10.0},
				"command_own": true,
				"command_dur_add": 2.0, "command_mult_add": 0.15,
				"commands_focus": true,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "SHADOW MONARCH",
				"line": "Three more shadows rise at your command and strike 60 percent harder. Shadow Command returns on an 8 second cooldown.",
				"number": "ARMY +3 TO 7  ·  SHADOW ATK x1.60  ·  COMMAND 8s",
				"system_line": "[Your job has advanced. You are the Shadow Monarch.]",
				"damage_out": 1.0,
				"cap_add": 3, "cap_min": 1, "cap_max": 7,
				"shadow_atk": 1.60, "shadow_hp": 1.0,
				"cd": {"command": 8.0},
				"command_own": true,
				"command_dur_add": 2.0, "command_mult_add": 0.15,
				"commands_focus": true,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			}
		]
	},
	"rulers_vessel": {
		"path": "RULER'S VESSEL",
		"stages": [
			{
				"name": "FRAGMENT OF BRILLIANT LIGHT",
				"line": "A fragment of a Ruler's light settles in you: your skills land 12 percent harder and cool 15 percent sooner, and every kill refunds 0.6 seconds of cooldown. Your army holds one fewer.",
				"number": "SKILL DMG x1.12  ·  CD x0.85  ·  ARMY -1  ·  KILL REFUND 0.6s",
				"system_line": "[A Fragment of Brilliant Light answers you.]",
				"damage_out": 1.0,
				"cap_add": -1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"cd_mult": 0.85,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.12, "weapon_dmg": 1.0,
				"cd_refund": 0.6,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "RULER'S VESSEL",
				"line": "The light takes hold: your skills land 24 percent harder, your weapon 10 percent harder, cooldowns run 25 percent shorter and every kill refunds 0.9 seconds. Your army holds one fewer.",
				"number": "SKILL DMG x1.24  ·  WEAPON DMG x1.10  ·  CD x0.75  ·  ARMY -1  ·  KILL REFUND 0.9s",
				"system_line": "[You are a Ruler's Vessel.]",
				"damage_out": 1.0,
				"cap_add": -1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"cd_mult": 0.75,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.24, "weapon_dmg": 1.10,
				"cd_refund": 0.9,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "RULER",
				"line": "The Ruler's power is yours: your skills land 38 percent harder, your weapon 20 percent harder, cooldowns run 35 percent shorter and every kill refunds 1.2 seconds. Your army holds two fewer.",
				"number": "SKILL DMG x1.38  ·  WEAPON DMG x1.20  ·  CD x0.65  ·  ARMY -2  ·  KILL REFUND 1.2s",
				"system_line": "[You are a Ruler.]",
				"damage_out": 1.0,
				"cap_add": -2, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"cd_mult": 0.65,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.38, "weapon_dmg": 1.20,
				"cd_refund": 1.2,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			}
		]
	},
	"devourer": {
		"path": "DEVOURER",
		"stages": [
			{
				"name": "BEAST",
				"line": "Every kill feeds you: each one adds 2 percent damage, up to 30 stacks. One hit breaks the stack.",
				"number": "KILL STACK +2%  ·  MAX 30  ·  CLEARED ON HIT",
				"system_line": "[The beast wakes in you.]",
				"damage_out": 1.0,
				"cap_add": 0, "cap_min": 1, "cap_max": 4,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.02, "kill_stack_cap": 30, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "BEAST KING",
				"line": "Every kill feeds you harder: each one adds 3 percent damage, up to 45 stacks. One hit breaks the stack.",
				"number": "KILL STACK +3%  ·  MAX 45  ·  CLEARED ON HIT",
				"system_line": "[Your job has advanced. You are the Beast King.]",
				"damage_out": 1.0,
				"cap_add": 0, "cap_min": 1, "cap_max": 4,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.03, "kill_stack_cap": 45, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "BEAST MONARCH",
				"line": "Every kill adds 4 percent damage, up to 60 stacks. A hit only halves the stack instead of breaking it.",
				"number": "KILL STACK +4%  ·  MAX 60  ·  HALVED ON HIT",
				"system_line": "[Your job has advanced. You are the Beast Monarch.]",
				"damage_out": 1.0,
				"cap_add": 0, "cap_min": 1, "cap_max": 4,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.04, "kill_stack_cap": 60, "kill_stack_halve": true,
				"second_charge": false, "shadow_rise_hp": 1.0
			}
		]
	}
}

static func has_id(id: String) -> bool:
	return CLASSES.has(id)

static func stages(id: String) -> Array:
	if not CLASSES.has(id):
		return []
	return (CLASSES[id] as Dictionary).get("stages", [])

static func def(id: String, stage: int = 0) -> Dictionary:
	if not CLASSES.has(id):
		return {}
	var arr: Array = stages(id)
	if arr.is_empty():
		return {}
	return arr[clampi(stage, 0, arr.size() - 1)] as Dictionary

static func path_name(id: String) -> String:
	if CLASSES.has(id):
		return str((CLASSES[id] as Dictionary).get("path", ""))
	return ""

static func stage_for(id: String, bp: int) -> int:
	if not CLASSES.has(id):
		return 0
	var s: int = 0
	for i in range(STAGE_KILLS.size()):
		if bp >= int(STAGE_KILLS[i]):
			s = i + 1
	return clampi(s, 0, STAGE_COUNT - 1)

static func stage_name(id: String, stage: int = 0) -> String:
	var d: Dictionary = def(id, stage)
	if d.is_empty():
		return ""
	return str(d.get("name", ""))

static func display_name(id: String, stage: int = 0) -> String:
	return stage_name(id, stage)

static func next_stage_at(stage: int) -> int:
	if stage >= 0 and stage < STAGE_KILLS.size():
		return int(STAGE_KILLS[stage])
	return 0

static func kills_to_next(id: String, bp: int) -> int:
	if not CLASSES.has(id):
		return 0
	var s: int = stage_for(id, bp)
	var nxt: int = next_stage_at(s)
	if nxt <= 0:
		return 0
	return max(0, nxt - bp)

static func damage_out(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("damage_out", 1.0))

static func cap(id: String, base: int, stage: int = 0) -> int:
	var d: Dictionary = def(id, stage)
	if d.is_empty():
		return base
	var v: int = base + int(d.get("cap_add", 0))
	return int(clamp(v, int(d.get("cap_min", 1)), int(d.get("cap_max", base))))

static func shadow_atk(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("shadow_atk", 1.0))

static func shadow_hp(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("shadow_hp", 1.0))

static func skill_cd(id: String, sid: String, base: float, stage: int = 0) -> float:
	var d: Dictionary = def(id, stage)
	if d.is_empty():
		return base
	var cds: Variant = d.get("cd", {})
	if typeof(cds) == TYPE_DICTIONARY and (cds as Dictionary).has(sid):
		return float((cds as Dictionary)[sid])
	return base * float(d.get("cd_mult", 1.0))

static func command_own(id: String, stage: int = 0) -> bool:
	return bool(def(id, stage).get("command_own", false))

static func command_dur_add(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("command_dur_add", 0.0))

static func command_mult_add(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("command_mult_add", 0.0))

static func commands_focus(id: String, stage: int = 0) -> bool:
	return bool(def(id, stage).get("commands_focus", false))

static func skill_dmg(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("skill_dmg", 1.0))

static func weapon_dmg(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("weapon_dmg", 1.0))

static func cd_refund(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("cd_refund", 0.0))

static func kill_stack_pct(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("kill_stack_pct", 0.0))

static func kill_stack_cap(id: String, stage: int = 0) -> int:
	return int(def(id, stage).get("kill_stack_cap", 0))

static func kill_stack_halve(id: String, stage: int = 0) -> bool:
	return bool(def(id, stage).get("kill_stack_halve", false))

static func second_charge(id: String, stage: int = 0) -> bool:
	return bool(def(id, stage).get("second_charge", false))

static func shadow_rise_hp(id: String, stage: int = 0) -> float:
	return float(def(id, stage).get("shadow_rise_hp", 1.0))

static func stage_table_text() -> String:
	# boot self-test: each job chain and the stage it lands on at 0 / 60 / 150 bonus points
	var out: Array = []
	for id in IDS:
		var names: Array = []
		for s in range(STAGE_COUNT):
			names.append(stage_name(str(id), s))
		out.append("%s[%s]@0/60/150=%d%d%d" % [str(id), ">".join(names), stage_for(str(id), 0), stage_for(str(id), 60), stage_for(str(id), 150)])
	return " | ".join(out)
