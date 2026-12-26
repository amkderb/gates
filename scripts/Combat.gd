extends RefCounted

# 4.0: elements, weapon classes, skill runes, shadow archetypes.
# Original data only (no copied assets).

static var ELEMENTS: Array = ["none", "fire", "water", "wind", "light", "dark"]
static var ELEMENT_COLORS: Dictionary = {
	"none": Color(0.75, 0.9, 1.0),
	"fire": Color(1.0, 0.45, 0.2),
	"water": Color(0.3, 0.65, 1.0),
	"wind": Color(0.45, 0.95, 0.6),
	"light": Color(1.0, 0.92, 0.6),
	"dark": Color(0.62, 0.35, 0.95)
}
static var ELEMENT_NAMES: Dictionary = {"none": "NONE", "fire": "FIRE", "water": "WATER", "wind": "WIND", "light": "LIGHT", "dark": "DARK"}
static var WEAK_TO: Dictionary = {"fire": "water", "water": "wind", "wind": "fire", "light": "dark", "dark": "light", "none": ""}
static var RESISTS: Dictionary = {"fire": "wind", "water": "fire", "wind": "water", "light": "light", "dark": "dark", "none": ""}
static var GATE_ELEMENTS: Array = ["none", "fire", "water", "wind", "dark", "light", "fire", "water", "wind", "dark", "light", "dark", "light"]

static var WEAPON_IDS: Array = ["dagger", "longsword", "dual", "scythe", "spear"]
static var WEAPONS: Dictionary = {
	"dagger": {"name": "Dagger", "element": "dark", "mult": 1.0, "reach": 3.0, "arc": -0.25, "cd": 0.3, "combo": [1.0, 1.05, 1.5], "skill": "SHADOW FANG"},
	"longsword": {"name": "Longsword", "element": "light", "mult": 1.35, "reach": 3.6, "arc": -0.4, "cd": 0.42, "combo": [1.0, 1.1, 1.75], "skill": "RADIANT CLEAVE"},
	"dual": {"name": "Dual Blades", "element": "fire", "mult": 0.82, "reach": 2.9, "arc": -0.2, "cd": 0.22, "combo": [0.8, 0.85, 0.95, 1.15, 1.6], "skill": "CROSS SLASH"},
	"scythe": {"name": "Scythe", "element": "wind", "mult": 1.5, "reach": 3.9, "arc": -0.62, "cd": 0.5, "combo": [1.0, 1.2, 1.9], "skill": "GRIM REAP"},
	"spear": {"name": "Spear", "element": "water", "mult": 1.25, "reach": 4.5, "arc": 0.62, "cd": 0.36, "combo": [0.95, 1.05, 1.6], "skill": "TIDAL IMPALE"}
}

static var RUNES: Dictionary = {
	"ruler": [
		{"name": "Sovereign Light", "el": "light", "fx": "knock"},
		{"name": "Cinder Domain", "el": "fire", "fx": "burn"},
		{"name": "Abyssal Fear", "el": "dark", "fx": "fear"}
	],
	"stealth": [
		{"name": "Wind Veil", "el": "wind", "fx": "speed"},
		{"name": "Umbral Edge", "el": "dark", "fx": "crit"},
		{"name": "Tidal Shroud", "el": "water", "fx": "chill"}
	],
	"dash": [
		{"name": "Gale Step", "el": "wind", "fx": "air"},
		{"name": "Ember Rush", "el": "fire", "fx": "burn"},
		{"name": "Dusk Strike", "el": "dark", "fx": "stun"}
	],
	"bloodlust": [
		{"name": "Dread Roar", "el": "dark", "fx": "fear"},
		{"name": "Blazing Roar", "el": "fire", "fx": "burn"},
		{"name": "Dawn Roar", "el": "light", "fx": "heal"}
	],
	"rush": [
		{"name": "Tidal Volley", "el": "water", "fx": "chill"},
		{"name": "Cinder Volley", "el": "fire", "fx": "burn"},
		{"name": "Gale Volley", "el": "wind", "fx": "multi"}
	],
	"domain": [
		{"name": "Abyssal Domain", "el": "dark", "fx": "stun"},
		{"name": "Frozen Domain", "el": "water", "fx": "chill"},
		{"name": "Pyre Domain", "el": "fire", "fx": "burn"}
	],
	"command": [
		{"name": "Aegis Order", "el": "light", "fx": "shield"},
		{"name": "Pyre Order", "el": "fire", "fx": "burn"},
		{"name": "Dread Order", "el": "dark", "fx": "knockdown"}
	],
	"frost": [
		{"name": "Glacier Nova", "el": "water", "fx": "chill"},
		{"name": "Gale Nova", "el": "wind", "fx": "knock"},
		{"name": "Solar Nova", "el": "light", "fx": "burn"}
	]
}

static var SHADOW_CLASSES: Array = ["knight", "assassin", "ranger", "mage", "mage", "knight"]
static var SHADOW_CLASS_INFO: Dictionary = {
	"knight": {"name": "Knight", "shield": 0.55, "range": 2.0, "delay": 0.95},
	"assassin": {"name": "Assassin", "shield": 0.0, "range": 2.0, "delay": 0.7},
	"ranger": {"name": "Ranger", "shield": 0.0, "range": 5.6, "delay": 1.35},
	"mage": {"name": "Mage", "shield": 0.0, "range": 7.4, "delay": 2.1}
}

static func element_name(e: String) -> String:
	return str(ELEMENT_NAMES.get(e, "NONE"))

static func element_color(e: String) -> Color:
	var c: Color = ELEMENT_COLORS.get(e, Color(0.75, 0.9, 1.0))
	return c

static func gate_element(i: int) -> String:
	return str(GATE_ELEMENTS[clampi(i, 0, GATE_ELEMENTS.size() - 1)])

static func weak_of(e: String) -> String:
	return str(WEAK_TO.get(e, ""))

static func resist_of(e: String) -> String:
	return str(RESISTS.get(e, ""))

static func mult_for(attack_el: String, enemy_el: String) -> float:
	if attack_el == "" or attack_el == "none" or enemy_el == "none":
		return 1.0
	if weak_of(enemy_el) == attack_el:
		return 1.35
	if resist_of(enemy_el) == attack_el:
		return 0.72
	return 1.0

static func weapon(id: String) -> Dictionary:
	if WEAPONS.has(id):
		return WEAPONS[id]
	return WEAPONS["dagger"]

static func shadow_class(gate_i: int) -> String:
	return str(SHADOW_CLASSES[clampi(gate_i, 0, SHADOW_CLASSES.size() - 1)])

static func runes_for(id: String) -> Array:
	if RUNES.has(id):
		return RUNES[id]
	return RUNES["ruler"]
