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
				"line": "Your shadow army grows by one and strikes 25 percent harder. Shadow Command is yours and costs 24 stamina. Your own strikes weaken 8 percent.",
				"number": "ARMY +1 TO 5  ·  SHADOW ATK x1.25  ·  COMMAND STAMINA 24  ·  OWN DMG x0.92",
				"system_line": "[You are the Necromancer.]",
				"damage_out": 0.92,
				"cap_add": 1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.25, "shadow_hp": 1.0,
				"command_stamina": 24.0,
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
				"line": "Two more shadows answer your call and strike 40 percent harder. Shadow Command costs 20 stamina.",
				"number": "ARMY +2 TO 6  ·  SHADOW ATK x1.40  ·  COMMAND STAMINA 20",
				"system_line": "[Your job has advanced. You are the Necromancer King.]",
				"damage_out": 1.0,
				"cap_add": 2, "cap_min": 1, "cap_max": 6,
				"shadow_atk": 1.40, "shadow_hp": 1.0,
				"command_stamina": 20.0,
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
				"line": "Three more shadows rise at your command and strike 60 percent harder. Shadow Command costs 16 stamina, and summoned shadows rise at 50 percent health instead of full.",
				"number": "ARMY +3 TO 7  ·  SHADOW ATK x1.60  ·  COMMAND STAMINA 16  ·  SHADOWS RISE AT 50% HP",
				"system_line": "[Your job has advanced. You are the Shadow Monarch.]",
				"damage_out": 1.0,
				"cap_add": 3, "cap_min": 1, "cap_max": 7,
				"shadow_atk": 1.60, "shadow_hp": 1.0,
				"command_stamina": 16.0,
				"command_own": true,
				"command_dur_add": 2.0, "command_mult_add": 0.15,
				"commands_focus": true,
				"skill_dmg": 1.0, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 0.5
			}
		]
	},
	"rulers_vessel": {
		"path": "RULER'S VESSEL",
		"stages": [
			{
				"name": "ACOLYTE",
				"line": "The light answers you: your skills land 20 percent harder and cost 15 percent less stamina. Your shadow army holds one fewer.",
				"number": "SKILL DMG x1.20  ·  STAMINA COST x0.85  ·  ARMY -1",
				"system_line": "[You are an Acolyte.]",
				"damage_out": 1.0,
				"cap_add": -1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"stamina_mult": 0.85,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.20, "weapon_dmg": 1.0,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "ENVOY",
				"line": "Your skills land 35 percent harder, your weapon 10 percent harder, and your skills cost 25 percent less stamina. Your army holds one fewer.",
				"number": "SKILL DMG x1.35  ·  WEAPON DMG x1.10  ·  STAMINA COST x0.75  ·  ARMY -1",
				"system_line": "[You are an Envoy.]",
				"damage_out": 1.0,
				"cap_add": -1, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"stamina_mult": 0.75,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.35, "weapon_dmg": 1.10,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": false, "shadow_rise_hp": 1.0
			},
			{
				"name": "RULER'S VESSEL",
				"line": "Your skills land 55 percent harder, your weapon 20 percent harder, your skills cost 35 percent less stamina, and your first skill costs half stamina (two uses for one). Your army holds two fewer.",
				"number": "SKILL DMG x1.55  ·  WEAPON DMG x1.20  ·  STAMINA COST x0.65  ·  ARMY -2  ·  FIRST SKILL HALF STAMINA",
				"system_line": "[You are a Ruler's Vessel.]",
				"damage_out": 1.0,
				"cap_add": -2, "cap_min": 1, "cap_max": 5,
				"shadow_atk": 1.0, "shadow_hp": 1.0,
				"stamina_mult": 0.65,
				"command_own": false,
				"command_dur_add": 0.0, "command_mult_add": 0.0,
				"commands_focus": false,
				"skill_dmg": 1.55, "weapon_dmg": 1.20,
				"cd_refund": 0.0,
				"kill_stack_pct": 0.0, "kill_stack_cap": 0, "kill_stack_halve": false,
				"second_charge": true, "shadow_rise_hp": 1.0
			}
		]
	},
	"devourer": {
		"path": "DEVOURER",
		"stages": [
			{
				"name": "STARVED",
				"line": "The hunger wakes: every kill adds 2 percent damage, up to 30 stacks. One hit breaks the stack.",
				"number": "KILL STACK +2%  ·  MAX 30  ·  CLEARED ON HIT",
				"system_line": "[The hunger takes hold: you are Starved.]",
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
				"name": "DEVOURER",
				"line": "Every kill feeds you harder: each one adds 3 percent damage, up to 45 stacks. One hit breaks the stack.",
				"number": "KILL STACK +3%  ·  MAX 45  ·  CLEARED ON HIT",
				"system_line": "[You are the Devourer.]",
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
				"name": "MONARCH OF FANGS",
				"line": "Every kill adds 4 percent damage, up to 60 stacks. A hit only halves the stack instead of breaking it.",
				"number": "KILL STACK +4%  ·  MAX 60  ·  HALVED ON HIT",
				"system_line": "[You are the Monarch of Fangs.]",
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

static func stamina_cost(id: String, sid: String, base_cost: float, stage: int = 0) -> float:
	# 7.1: per-skill cooldowns are replaced by stamina costs; the class stage shortens them
	var d: Dictionary = def(id, stage)
	if d.is_empty():
		return base_cost
	var cs: Variant = d.get("command_stamina", 0.0)
	if sid == "command" and float(cs) > 0.0:
		return float(cs)
	return base_cost * float(d.get("stamina_mult", 1.0))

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
