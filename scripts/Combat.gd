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

static func shadow_pool_key(gate_i: int) -> String:
	return str(SHADOW_POOL_KEYS[clampi(gate_i, 0, SHADOW_POOL_KEYS.size() - 1)])

static func shadow_pool(gate_i: int) -> Array:
	var k: String = shadow_pool_key(gate_i)
	if SHADOW_NAME_POOLS.has(k):
		var v: Array = SHADOW_NAME_POOLS[k]
		return v
	return ["Shadow"]

static func shadow_origin_name(gate_i: int) -> String:
	return str(SHADOW_ORIGIN_NAMES[clampi(gate_i, 0, SHADOW_ORIGIN_NAMES.size() - 1)])

static func runes_for(id: String) -> Array:
	if RUNES.has(id):
		return RUNES[id]
	return RUNES["ruler"]

static var RUNE_RAR_NAMES: Array = ["RARE", "HEROIC", "LEGENDARY", "TRANSCENDENT"]
static var RUNE_RAR_COLORS: Array = [Color(0.45, 0.78, 1.0), Color(0.45, 0.95, 0.55), Color(0.85, 0.55, 1.0), Color(1.0, 0.85, 0.35)]
static var RUNE_RAR_MULT: Array = [1.0, 1.12, 1.26, 1.42]
static var RUNE_BASE_RAR: Array = [0, 1, 2]

static var SHADOW_QUAL_NAMES: Array = ["Common", "Rare", "Epic", "Legendary"]
static var SHADOW_QUAL_MULT: Array = [1.0, 1.18, 1.4, 1.7]
static var SHADOW_QUAL_COLORS: Array = [Color(0.82, 0.86, 0.92), Color(0.45, 0.78, 1.0), Color(0.82, 0.5, 1.0), Color(1.0, 0.84, 0.35)]

static var SHADOW_PROMOS: Array = ["Common", "Elite", "Knight", "Elite Knight", "General"]
static var SHADOW_PROMO_ATK: Array = [1.0, 1.1, 1.25, 1.45, 1.7]
static var SHADOW_PROMO_SKILLS: Array = ["", "Elite: +10% HP, +10% ATK", "Knight: gains Shadow Guard (a shield that also shields the hunter)", "Elite Knight: Blade Cyclone (strikes splash nearby enemies)", "General: Monarch's General (+10% squad damage)"]

# 5.1: shadow roster - every shadow gets a name that fits the enemy it came from and a grade that scales stats
static var SHADOW_GRADE_NAMES: Array = ["Normal", "Elite", "Knight"]
static var SHADOW_GRADE_MULT: Array = [1.0, 1.15, 1.32]
static var SHADOW_ORIGIN_NAMES: Array = ["Goblin Gate", "Ice Gate", "Fire Gate", "Shadow Gate", "Storm Gate", "Eclipse Gate", "Monarch's Trial", "Sunken Cathedral", "Volcanic Forge", "Frozen Abyss", "Void Spire", "Architect's Labyrinth", "Monarch's Throne"]
static var SHADOW_POOL_KEYS: Array = ["goblin", "ice", "fire", "shadow", "storm", "eclipse", "trial", "cathedral", "forge", "abyss", "spire", "labyrinth", "throne"]
static var SHADOW_NAME_POOLS: Dictionary = {
	"goblin": ["Grik", "Snag", "Mug", "Krag", "Bog", "Drogg", "Skab", "Nub", "Grub", "Yag"],
	"ice": ["Rime", "Floe", "Gelid", "Nival", "Hail", "Sleet", "Glaze", "Bore", "Frost", "Chill"],
	"fire": ["Cinder", "Ember", "Scorch", "Pyre", "Ash", "Sear", "Smolder", "Brand", "Tinder", "Soot"],
	"shadow": ["Shade", "Umbra", "Gloom", "Noct", "Vesper", "Murk", "Dusk", "Ereb", "Vigil", "Lurk"],
	"storm": ["Squall", "Gale", "Tempest", "Flare", "Thunder", "Static", "Gust", "Rumble", "Arc", "Skirl"],
	"eclipse": ["Corona", "Penumbra", "Halo", "Nadir", "Aureole", "Crescent", "Veil", "Sable", "Lune", "Twixt"],
	"trial": ["Aurel", "Reign", "Edict", "Herald", "Gilded", "Vow", "Oath", "Pledge", "Sceptre", "Prime"],
	"cathedral": ["Tide", "Trench", "Marrow", "Relic", "Abbot", "Choir", "Hymn", "Pale", "Nave", "Deep"],
	"forge": ["Anvil", "Bellows", "Slag", "Crucible", "Magma", "Ore", "Flint", "Granite", "Kiln", "Smelt"],
	"abyss": ["Glacier", "Verglas", "Boreal", "Tundra", "Berg", "Shard", "Hoar", "Cairn", "Riven", "Drift"],
	"spire": ["Void", "Null", "Aether", "Nyx", "Onyx", "Quasar", "Vortex", "Prism", "Ether", "Zenith"],
	"labyrinth": ["Maze", "Mason", "Pillar", "Arch", "Vault", "Lintel", "Keystone", "Mortar", "Plan", "Grid"],
	"throne": ["Monarch", "Ruler", "Crown", "Regent", "Decree", "Pinnacle", "Ascend", "Sovereign", "Majesty", "Crest"]
}

static var ARTIFACT_SETS: Array = [
	{"id": "regalia", "name": "Monarch's Regalia", "col": Color(1.0, 0.84, 0.42),
		"pieces": ["Crown of Shadows", "Monarch's Pauldron", "Sovereign Gauntlets", "Eclipse Cuirass", "Regal Greaves", "Nightwalker Boots", "Ring of the Ruler", "Tear of the Monarch"],
		"b2": {"desc": "ATK +8%", "atk": 0.08},
		"b4": {"desc": "Shadow damage +20%, shadow HP +20%", "shadow_dmg": 0.20, "shadow_hp": 0.20},
		"b8": {"desc": "ULT charge +25%, skill stamina cost -10%", "ult_gain": 0.25, "cdr": 0.10}},
	{"id": "vanguard", "name": "Abyssal Vanguard", "col": Color(0.5, 0.85, 1.0),
		"pieces": ["Vanguard Helm", "Abyssal Cuirass", "Dread Pauldrons", "Void Gauntlets", "Warden Greaves", "Abyss Striders", "Sigil of the Deep", "Heart of the Abyss"],
		"b2": {"desc": "HP +10%, damage taken -6%", "hp": 0.10, "dr": 0.06},
		"b4": {"desc": "Crit +6%, crit damage +15%", "crit": 0.06, "critdmg": 0.15},
		"b8": {"desc": "Elemental damage +15%, break damage +25%", "elem": 0.15, "break": 0.25}}
]

static var HUNTERS: Array = [
	# 7.11: full canon hunter roster - rank, role, weapon class, element, support skill, stats and look
	{"id": "yoo_jinho", "name": "Yoo Jinho", "rank": "D", "role": "Tank", "wclass": "dual", "el": "light", "skill": "Shield Wall", "desc": "Heals 18% HP and raises a shield bubble (2.5s, cracks per hit, breaks when spent).", "cd": 26.0, "col": Color(0.45, 0.65, 1.0), "unlock": {"kind": "start", "n": 0},
		"stats": {"hp": 620, "atk": 70, "def": 92, "spd": 78}, "look": {"armor": Color(0.24, 0.34, 0.62), "cape": Color(0.12, 0.18, 0.42), "body": Color(0.72, 0.64, 0.56), "tex_armor": "metal_armor", "tex_cape": "cloth", "height": 1.0, "build": 1.02}},
	{"id": "cha_hae_in", "name": "Cha Hae-In", "rank": "S", "role": "Sword Dancer", "wclass": "longsword", "el": "light", "skill": "Dancing Blade", "desc": "Five golden slashes tear through enemies around you.", "cd": 18.0, "col": Color(1.0, 0.82, 0.5), "unlock": {"kind": "level", "n": 4},
		"stats": {"hp": 980, "atk": 148, "def": 84, "spd": 132}, "look": {"armor": Color(0.82, 0.7, 0.4), "cape": Color(0.5, 0.36, 0.18), "body": Color(0.86, 0.74, 0.66), "tex_armor": "gold_trim", "tex_cape": "cloth_v2", "height": 0.99, "build": 0.96}},
	{"id": "baek_yoonho", "name": "Baek Yoonho", "rank": "S", "role": "Beast King", "wclass": "dagger", "el": "wind", "skill": "Beast Roar", "desc": "A roar stuns and blasts every nearby enemy back.", "cd": 22.0, "col": Color(0.95, 0.85, 0.55), "unlock": {"kind": "clear", "n": 2},
		"stats": {"hp": 1120, "atk": 142, "def": 104, "spd": 110}, "look": {"armor": Color(0.84, 0.78, 0.58), "cape": Color(0.78, 0.72, 0.56), "body": Color(0.8, 0.68, 0.58), "tex_armor": "metal_armor_v2", "tex_cape": "cloth", "height": 1.06, "build": 1.12}},
	{"id": "choi_jong_in", "name": "Choi Jong-In", "rank": "S", "role": "Flame Mage", "wclass": "spear", "el": "fire", "skill": "Flame Barrage", "desc": "Ten fireballs sweep out in a ring around you.", "cd": 20.0, "col": Color(1.0, 0.45, 0.2), "unlock": {"kind": "clear", "n": 4},
		"stats": {"hp": 840, "atk": 168, "def": 68, "spd": 112}, "look": {"armor": Color(0.6, 0.16, 0.1), "cape": Color(0.42, 0.1, 0.06), "body": Color(0.8, 0.66, 0.56), "tex_armor": "arcane_cloth", "tex_cape": "cloth_v2", "height": 1.02, "build": 0.98}},
	{"id": "min_byung_gu", "name": "Min Byung-Gyu", "rank": "S", "role": "Healer", "wclass": "scythe", "el": "water", "skill": "Radiant Mend", "desc": "Restores 28% HP and thaws you from any chill.", "cd": 30.0, "col": Color(0.5, 0.9, 1.0), "unlock": {"kind": "clear", "n": 5},
		"stats": {"hp": 900, "atk": 118, "def": 86, "spd": 104}, "look": {"armor": Color(0.72, 0.9, 1.0), "cape": Color(0.86, 0.92, 0.98), "body": Color(0.84, 0.74, 0.68), "tex_armor": "arcane_cloth", "tex_cape": "cloth", "height": 1.0, "build": 0.98}},
	{"id": "woo_jinchul", "name": "Woo Jin-Chul", "rank": "S", "role": "Iron Wall", "wclass": "longsword", "el": "light", "skill": "Iron Bulwark", "desc": "A wide pulse heals 12% HP, guards you and knocks nearby enemies back.", "cd": 24.0, "col": Color(0.55, 0.78, 1.0), "unlock": {"kind": "clear", "n": 6},
		"stats": {"hp": 1220, "atk": 136, "def": 126, "spd": 96}, "look": {"armor": Color(0.16, 0.18, 0.26), "cape": Color(0.09, 0.1, 0.16), "body": Color(0.74, 0.64, 0.56), "tex_armor": "metal_armor_v2", "tex_cape": "leather_v2", "height": 1.05, "build": 1.1}},
	{"id": "hwang_dongsoo", "name": "Hwang Dongsoo", "rank": "S", "role": "Brawler", "wclass": "dual", "el": "fire", "skill": "Crushing Grip", "desc": "A crushing shockwave hits everything close and drags them in.", "cd": 20.0, "col": Color(1.0, 0.35, 0.25), "unlock": {"kind": "clear", "n": 7},
		"stats": {"hp": 1080, "atk": 158, "def": 92, "spd": 106}, "look": {"armor": Color(0.34, 0.1, 0.09), "cape": Color(0.36, 0.09, 0.08), "body": Color(0.74, 0.6, 0.52), "tex_armor": "crimson_plate", "tex_cape": "leather", "height": 1.08, "build": 1.16}},
	{"id": "goto_ryuji", "name": "Goto Ryuji", "rank": "A", "role": "Blade Master", "wclass": "longsword", "el": "fire", "skill": "Flash Draw", "desc": "One razor draw cuts every enemy in a long line in front of you.", "cd": 19.0, "col": Color(0.95, 0.3, 0.25), "unlock": {"kind": "clear", "n": 8},
		"stats": {"hp": 940, "atk": 150, "def": 84, "spd": 118}, "look": {"armor": Color(0.12, 0.12, 0.16), "cape": Color(0.4, 0.09, 0.09), "body": Color(0.78, 0.66, 0.56), "tex_armor": "leather_v2", "tex_cape": "shadow_silk", "height": 1.02, "build": 1.02}},
	{"id": "kanae_tawata", "name": "Kanae Tawata", "rank": "A", "role": "Iron Fist", "wclass": "dual", "el": "wind", "skill": "Fist Barrage", "desc": "A flurry of wind strikes lashes everything around you.", "cd": 18.0, "col": Color(0.7, 0.9, 1.0), "unlock": {"kind": "clear", "n": 6},
		"stats": {"hp": 880, "atk": 132, "def": 78, "spd": 122}, "look": {"armor": Color(0.78, 0.8, 0.86), "cape": Color(0.3, 0.34, 0.44), "body": Color(0.84, 0.72, 0.64), "tex_armor": "metal_armor", "tex_cape": "cloth_v2", "height": 0.98, "build": 0.96}},
	{"id": "ahn_sangmin", "name": "Ahn Sangmin", "rank": "A", "role": "Scout", "wclass": "dagger", "el": "wind", "skill": "Mark Target", "desc": "Marks the nearest enemies and hits them with a wind cut.", "cd": 21.0, "col": Color(0.4, 0.85, 1.0), "unlock": {"kind": "clear", "n": 3},
		"stats": {"hp": 760, "atk": 112, "def": 72, "spd": 116}, "look": {"armor": Color(0.26, 0.3, 0.38), "cape": Color(0.16, 0.2, 0.28), "body": Color(0.76, 0.66, 0.58), "tex_armor": "leather_v2", "tex_cape": "cloth_v2", "height": 1.0, "build": 0.98}},
	{"id": "thomas_andre", "name": "Thomas Andre", "rank": "S", "role": "Goliath", "wclass": "dual", "el": "wind", "skill": "Goliath Slam", "desc": "Leaps power into the ground: a huge shockwave stuns and scatters enemies.", "cd": 24.0, "col": Color(1.0, 0.82, 0.35), "unlock": {"kind": "clear", "n": 9},
		"stats": {"hp": 1420, "atk": 176, "def": 118, "spd": 88}, "look": {"armor": Color(0.82, 0.64, 0.26), "cape": Color(0.18, 0.16, 0.16), "body": Color(0.86, 0.72, 0.6), "tex_armor": "gold_trim_v2", "tex_cape": "leather_v2", "height": 1.16, "build": 1.26}},
	{"id": "liu_zhigang", "name": "Liu Zhigang", "rank": "S", "role": "Sword Saint", "wclass": "longsword", "el": "light", "skill": "Seven Slash", "desc": "Seven lightning-fast cuts fall on every enemy in range.", "cd": 19.0, "col": Color(0.75, 0.85, 1.0), "unlock": {"kind": "clear", "n": 10},
		"stats": {"hp": 1180, "atk": 182, "def": 102, "spd": 128}, "look": {"armor": Color(0.14, 0.22, 0.44), "cape": Color(0.1, 0.14, 0.28), "body": Color(0.8, 0.68, 0.58), "tex_armor": "metal_armor_v2", "tex_cape": "cloth_v2", "height": 1.06, "build": 1.06}},
	{"id": "go_gunhee", "name": "Go Gunhee", "rank": "S", "role": "Chairman", "wclass": "longsword", "el": "light", "skill": "Final Decree", "desc": "A golden decree blasts and weakens every enemy around you.", "cd": 26.0, "col": Color(0.95, 0.8, 0.4), "unlock": {"kind": "level", "n": 25},
		"stats": {"hp": 1040, "atk": 150, "def": 110, "spd": 92}, "look": {"armor": Color(0.86, 0.84, 0.78), "cape": Color(0.7, 0.68, 0.62), "body": Color(0.8, 0.68, 0.6), "tex_armor": "gold_trim", "tex_cape": "cloth", "height": 1.03, "build": 1.04}},
	{"id": "sung_il_hwan", "name": "Sung Il-Hwan", "rank": "S", "role": "Shadow's Father", "wclass": "dagger", "el": "dark", "skill": "Shadow Step", "desc": "Blinks behind the nearest enemy and cuts with a dark strike.", "cd": 18.0, "col": Color(0.55, 0.65, 0.95), "unlock": {"kind": "level", "n": 30},
		"stats": {"hp": 1100, "atk": 172, "def": 96, "spd": 130}, "look": {"armor": Color(0.08, 0.09, 0.14), "cape": Color(0.05, 0.06, 0.1), "body": Color(0.74, 0.64, 0.56), "tex_armor": "leather_v2", "tex_cape": "shadow_silk", "height": 1.05, "build": 1.06}},
	{"id": "kang_taeshik", "name": "Kang Taeshik", "rank": "B", "role": "Assassin", "wclass": "dagger", "el": "dark", "skill": "Silent Kill", "desc": "A dark backstab: heavy damage to the weakest enemy near you.", "cd": 17.0, "col": Color(0.6, 0.5, 0.9), "unlock": {"kind": "level", "n": 10},
		"stats": {"hp": 720, "atk": 126, "def": 64, "spd": 124}, "look": {"armor": Color(0.1, 0.1, 0.14), "cape": Color(0.34, 0.1, 0.14), "body": Color(0.76, 0.66, 0.58), "tex_armor": "leather_v2", "tex_cape": "cloth_v2", "height": 0.97, "build": 0.94}},
	{"id": "lee_ju_hee", "name": "Lee Ju-Hee", "rank": "B", "role": "Healer", "wclass": "scythe", "el": "water", "skill": "Mend Wounds", "desc": "Restores 20% HP and cleanses chill and burn.", "cd": 27.0, "col": Color(0.85, 0.9, 1.0), "unlock": {"kind": "level", "n": 7},
		"stats": {"hp": 700, "atk": 86, "def": 70, "spd": 100}, "look": {"armor": Color(0.82, 0.88, 0.96), "cape": Color(0.9, 0.92, 0.96), "body": Color(0.86, 0.74, 0.68), "tex_armor": "cloth", "tex_cape": "cloth_v2", "height": 0.97, "build": 0.96}},
	{"id": "song_chi_yul", "name": "Song Chi-Yul", "rank": "C", "role": "Veteran", "wclass": "longsword", "el": "fire", "skill": "Steel Guard", "desc": "Braces you: heals 10% HP and briefly softens incoming damage.", "cd": 25.0, "col": Color(0.85, 0.6, 0.35), "unlock": {"kind": "clear", "n": 1},
		"stats": {"hp": 660, "atk": 84, "def": 82, "spd": 82}, "look": {"armor": Color(0.42, 0.32, 0.2), "cape": Color(0.3, 0.22, 0.14), "body": Color(0.78, 0.66, 0.56), "tex_armor": "metal_armor", "tex_cape": "leather", "height": 1.01, "build": 1.02}},
	{"id": "hwang_dongsuk", "name": "Hwang Dongsuk", "rank": "C", "role": "Brute", "wclass": "dual", "el": "fire", "skill": "Rough Toss", "desc": "A heavy shove knocks the nearest enemies back and stuns them.", "cd": 21.0, "col": Color(0.9, 0.55, 0.3), "unlock": {"kind": "level", "n": 5},
		"stats": {"hp": 760, "atk": 92, "def": 88, "spd": 74}, "look": {"armor": Color(0.3, 0.22, 0.16), "cape": Color(0.24, 0.16, 0.1), "body": Color(0.76, 0.62, 0.52), "tex_armor": "leather", "tex_cape": "hide", "height": 1.04, "build": 1.14}},
	{"id": "jo_gyu_hwan", "name": "Jo Gyu-Hwan", "rank": "C", "role": "Survivor", "wclass": "dagger", "el": "none", "skill": "Second Wind", "desc": "Pushes through: heals 15% HP and steadies your guard.", "cd": 28.0, "col": Color(0.5, 0.75, 0.8), "unlock": {"kind": "clear", "n": 3},
		"stats": {"hp": 680, "atk": 80, "def": 72, "spd": 90}, "look": {"armor": Color(0.2, 0.34, 0.4), "cape": Color(0.14, 0.24, 0.28), "body": Color(0.74, 0.64, 0.56), "tex_armor": "cloth", "tex_cape": "cloth_v2", "height": 1.0, "build": 0.98}},
	{"id": "kim_sangshik", "name": "Kim Sangshik", "rank": "E", "role": "Veteran", "wclass": "dagger", "el": "none", "skill": "Rally Cry", "desc": "A veteran's shout: little heal and a small shockwave.", "cd": 26.0, "col": Color(0.7, 0.66, 0.5), "unlock": {"kind": "level", "n": 2},
		"stats": {"hp": 560, "atk": 66, "def": 62, "spd": 80}, "look": {"armor": Color(0.36, 0.3, 0.2), "cape": Color(0.3, 0.24, 0.16), "body": Color(0.78, 0.66, 0.56), "tex_armor": "leather", "tex_cape": "cloth", "height": 1.0, "build": 1.02}}
]

static var BOSS_SETS: Array = [
	{"id": "chief", "name": "Goblin Chief's Pelt", "col": Color(0.3, 0.9, 0.7), "weapon": "Chief's Cleaver", "armor": "Chief's Pelt"},
	{"id": "warden", "name": "Frost Warden's Plate", "col": Color(0.45, 0.8, 1.0), "weapon": "Frostbite Edge", "armor": "Warden's Rimeplate"},
	{"id": "behemoth", "name": "Flame Behemoth's Core", "col": Color(1.0, 0.55, 0.25), "weapon": "Behemoth Ember", "armor": "Behemoth Hide"},
	{"id": "echo", "name": "Echo's Void Shroud", "col": Color(0.75, 0.45, 1.0), "weapon": "Echo Blade", "armor": "Void Shroud"},
	{"id": "sovereign", "name": "Storm Sovereign's Regalia", "col": Color(1.0, 0.92, 0.5), "weapon": "Storm Spear", "armor": "Sovereign Stormplate"},
	{"id": "monarch", "name": "Eclipse Monarch's Mantle", "col": Color(1.0, 0.35, 0.5), "weapon": "Eclipse Fang", "armor": "Eclipse Mantle"},
	{"id": "emperor", "name": "First Monarch's Crown", "col": Color(1.0, 0.82, 0.35), "weapon": "First Monarch's Wrath", "armor": "Monarch's Aegis"},
	{"id": "cardinal", "name": "Drowned Cardinal's Robes", "col": Color(0.2, 0.78, 0.85), "weapon": "Drowned Scepter", "armor": "Cardinal's Cerement"},
	{"id": "colossus", "name": "Molten Colossus's Bulwark", "col": Color(1.0, 0.42, 0.16), "weapon": "Colossus Hammer", "armor": "Molten Bulwark"},
	{"id": "tyrant", "name": "Winter's Tyrant's Frost", "col": Color(0.55, 0.85, 1.0), "weapon": "Tyrant's Icicle", "armor": "Tyrant's Rimeplate"},
	{"id": "seraph", "name": "Void Seraph's Aegis", "col": Color(0.72, 0.4, 1.0), "weapon": "Seraph's Voidblade", "armor": "Seraph's Aegis"},
	{"id": "architect", "name": "Architect's Blueprint", "col": Color(0.85, 0.85, 0.95), "weapon": "Architect's Ruler", "armor": "Architect's Mantle"},
	{"id": "absolute", "name": "The Absolute's Radiance", "col": Color(1.0, 0.7, 0.3), "weapon": "Absolute Light", "armor": "Absolute Radiance"}
]

static func rune_rarity(base_i: int, saved_rar: int) -> int:
	var base: int = int(RUNE_BASE_RAR[clampi(base_i, 0, RUNE_BASE_RAR.size() - 1)])
	return clampi(max(base, saved_rar), 0, 3)

static func rune_rarity_color(r: int) -> Color:
	return RUNE_RAR_COLORS[clampi(r, 0, 3)]

static func rune_rarity_mult(r: int) -> float:
	return float(RUNE_RAR_MULT[clampi(r, 0, 3)])

static func artifact_set(set_id: String) -> Dictionary:
	for a in ARTIFACT_SETS:
		var d: Dictionary = a
		if str(d["id"]) == set_id:
			return d
	return {}

static func artifact_piece_count() -> int:
	var n: int = 0
	for a in ARTIFACT_SETS:
		n += (a["pieces"] as Array).size()
	return n

static func artifact_name(piece_id: String) -> String:
	for a in ARTIFACT_SETS:
		var d: Dictionary = a
		var sid: String = str(d["id"])
		var pieces: Array = d["pieces"]
		for i in range(pieces.size()):
			if piece_id == "%s_%d" % [sid, i]:
				return str(pieces[i])
	return "Artifact"

static func artifact_set_of(piece_id: String) -> String:
	var parts: String = piece_id
	var i: int = parts.rfind("_")
	if i <= 0:
		return ""
	return parts.substr(0, i)

static func hunter_def(hid: String) -> Dictionary:
	for h in HUNTERS:
		var d: Dictionary = h
		if str(d["id"]) == hid:
			return d
	return {}

static func promo_for_tier(tier: int) -> int:
	if tier >= 13:
		return 4
	if tier >= 10:
		return 3
	if tier >= 7:
		return 2
	if tier >= 4:
		return 1
	return 0

static func promo_name(p: int) -> String:
	return str(SHADOW_PROMOS[clampi(p, 0, SHADOW_PROMOS.size() - 1)])

static func boss_set(i: int) -> Dictionary:
	if BOSS_SETS.is_empty():
		return {}
	return BOSS_SETS[clampi(i, 0, BOSS_SETS.size() - 1)]
