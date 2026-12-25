extends Node3D

const SaveData = preload("res://scripts/SaveData.gd")
const Lang = preload("res://scripts/Lang.gd")
const Models = preload("res://scripts/Models.gd")
const Fx = preload("res://scripts/Fx.gd")
const UIScript = preload("res://scripts/UI.gd")
const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")
const ShadowScript = preload("res://scripts/Shadow.gd")
const ProjectileScript = preload("res://scripts/Projectile.gd")
const PickupScript = preload("res://scripts/Pickup.gd")
const AudioScript = preload("res://scripts/Audio.gd")

const SKILL_IDS: Array = ["ruler", "stealth", "dash", "bloodlust", "rush", "domain", "command"]
const SKILL_INFO: Dictionary = {
	"ruler": {"name": "Ruler's Hand", "short": "HAND", "cd": 12.0, "desc": "Pulls nearby enemies toward you and deals damage. Bigger reach and damage each level."},
	"stealth": {"name": "Stealth", "short": "VEIL", "cd": 18.0, "desc": "Vanish; enemies lose track of you. Longer each level."},
	"dash": {"name": "Dash", "short": "DASH", "cd": 6.0, "desc": "Blink forward, untouchable, cutting enemies in the path. Longer and stronger each level."},
	"bloodlust": {"name": "Bloodlust", "short": "RAGE", "cd": 16.0, "desc": "Enemies flee in fear, slow down and take bonus damage. Longer and stronger each level."},
	"rush": {"name": "Dagger Rush", "short": "RUSH", "cd": 10.0, "desc": "Hurl a fan of flying daggers. More daggers and damage each level."},
	"domain": {"name": "Monarch's Domain", "short": "DOMAIN", "cd": 25.0, "desc": "A dark field that slows and burns enemies inside. Wider and stronger each level."},
	"command": {"name": "Shadow Command", "short": "ORDER", "cd": 18.0, "desc": "Command every shadow to strike: they leap onto enemies, hit harder and move faster for a few seconds. Also staggers enemies near you."}
}
# 3.3: progressive skill unlocking - the order skills open up in, and what opens each one
const SKILL_UNLOCK_ORDER: Array = ["ruler", "dash", "stealth", "bloodlust", "rush", "domain", "command"]
const SKILL_UNLOCK_INFO: Dictionary = {
	"ruler": {"kind": "start", "n": 0, "text": "Unlocked from the start", "short": "START"},
	"dash": {"kind": "level", "n": 3, "text": "Reach level 3", "short": "LV 3"},
	"stealth": {"kind": "clear", "n": 0, "text": "Clear the E-rank gate", "short": "E GATE"},
	"bloodlust": {"kind": "level", "n": 6, "text": "Reach level 6", "short": "LV 6"},
	"rush": {"kind": "clear", "n": 1, "text": "Clear the D-rank gate", "short": "D GATE"},
	"domain": {"kind": "clear", "n": 2, "text": "Clear the C-rank gate", "short": "C GATE"},
	"command": {"kind": "clear", "n": 3, "text": "Clear the B-rank gate", "short": "B GATE"}
}
const RARITY_NAMES: Array = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
const RARITY_SETS: Array = ["IRON", "STEEL", "ARCANE", "DRAGON", "MONARCH"]
const SKILL_LV_MAX: int = 5
const NG_PLUS_MAX: int = 9
const ULT_MAX: float = 100.0
const CH_DAILY_GOLD: int = 120
const CH_DAILY_XP: int = 90
const CH_WEEKLY_GOLD: int = 400
const CH_WEEKLY_XP: int = 300
const BLITZ_LIMIT: int = 120
const CH_MODS: Array = [
	{"id": "glass", "name": "GLASS CANNON", "desc": "you have 30% less health", "php": 0.7},
	{"id": "swarm", "name": "SWARM", "desc": "+1 enemy in every wave", "swarm": 1},
	{"id": "frenzy", "name": "FRENZY", "desc": "enemies move +18% faster", "espd": 1.18},
	{"id": "brutal", "name": "BRUTAL", "desc": "enemies hit 25% harder", "eatk": 1.25},
	{"id": "iron", "name": "IRON HIDE", "desc": "enemies have 30% more health", "ehp": 1.3},
	{"id": "fury", "name": "HUNTER'S FURY", "desc": "you deal 30% more damage", "patk": 1.3},
	{"id": "swift", "name": "SWIFT", "desc": "skill cooldowns 25% faster", "cd": 0.75},
	{"id": "rich", "name": "GOLD RUSH", "desc": "gold rewards +70%", "gold": 1.7},
	{"id": "tank", "name": "STONE SKIN", "desc": "you take 20% less damage", "def": 0.2}
]
const INV_MAX: int = 30
const RANKS: Array = ["E", "D", "C", "B", "A", "S"]
const DAILY_REWARD_GOLD: int = 90
const DAILY_REWARD_XP: int = 50
const LOGIN_GOLD_BASE: int = 25
const LOGIN_XP_BASE: int = 12
const ENDLESS_CURSES: Array = [
	{"id": "fragile", "name": "FRAGILE", "desc": "you take +20% damage"},
	{"id": "swarm", "name": "SWARM", "desc": "+1 enemy in every wave"},
	{"id": "frenzy", "name": "FRENZY", "desc": "enemies move +18% faster"},
	{"id": "onslaught", "name": "ONSLAUGHT", "desc": "boss skills cool down 20% faster"},
	{"id": "leech", "name": "LEECH", "desc": "floor-clear healing is halved"}
]
const TOWER_MAX: int = 50
const TOWER_STEP: int = 5
const GATE_LEVEL_REQS: Array = [0, 3, 7, 12, 16, 21, 26, 30, 34, 38, 43, 48, 54]
const DIFFICULTIES: Array = [
	{"name": "NORMAL", "hp": 1.35, "atk": 1.35, "reward": 1.0},
	{"name": "HARD", "hp": 2.0, "atk": 1.8, "reward": 1.4},
	{"name": "NIGHTMARE", "hp": 2.9, "atk": 2.4, "reward": 1.9}
]

const QUEST_POOL2: Array = [
	{"id": "kills", "ev": "kills", "need": 10, "text": "Defeat 10 enemies"},
	{"id": "crit", "ev": "crit", "need": 5, "text": "Land 5 critical hits"},
	{"id": "skills", "ev": "skill_use", "need": 5, "text": "Use 5 skills"},
	{"id": "dodge", "ev": "dodge", "need": 4, "text": "Dodge 4 times"}
]
const QUEST_POOL3: Array = [
	{"id": "arise", "ev": "arise", "need": 1, "text": "Extract a shadow from a boss"},
	{"id": "gold_day", "ev": "gold_day", "need": 120, "text": "Earn 120 gold in gates"},
	{"id": "combo_best", "ev": "combo_best", "need": 12, "text": "Reach a 12-hit combo"},
	{"id": "upgrade", "ev": "upgrade_any", "need": 1, "text": "Upgrade a skill, shadow or squad"}
]

const ACHIEVEMENTS: Array = [
	{"id": "first_blood", "name": "First Blood", "desc": "Defeat your first enemy.", "ev": "kills", "n": 1, "gold": 25},
	{"id": "centurion", "name": "Centurion", "desc": "Defeat 100 enemies.", "ev": "kills", "n": 100, "gold": 100},
	{"id": "clear_e", "name": "Goblin Slayer", "desc": "Clear the E-rank gate.", "ev": "clear_g0", "n": 1, "gold": 40},
	{"id": "clear_d", "name": "Icebreaker", "desc": "Clear the D-rank gate.", "ev": "clear_g1", "n": 1, "gold": 60},
	{"id": "clear_c", "name": "Firewalker", "desc": "Clear the C-rank gate.", "ev": "clear_g2", "n": 1, "gold": 80},
	{"id": "clear_b", "name": "Shadowfall", "desc": "Clear the B-rank gate.", "ev": "clear_g3", "n": 1, "gold": 100},
	{"id": "clear_a", "name": "Stormbringer", "desc": "Clear the A-rank gate.", "ev": "clear_g4", "n": 1, "gold": 130},
	{"id": "clear_s", "name": "Eclipse", "desc": "Clear the S-rank gate.", "ev": "clear_g5", "n": 1, "gold": 160},
	{"id": "first_shadow", "name": "Arise", "desc": "Extract your first shadow.", "ev": "arise", "n": 1, "gold": 40},
	{"id": "squad", "name": "Squad Leader", "desc": "Extract 3 shadows.", "ev": "arise", "n": 3, "gold": 80},
	{"id": "level5", "name": "Rising Hunter", "desc": "Reach level 5.", "ev": "level", "n": 5, "gold": 50},
	{"id": "level10", "name": "Elite Hunter", "desc": "Reach level 10.", "ev": "level", "n": 10, "gold": 120},
	{"id": "rank_d", "name": "D-Rank Hunter", "desc": "Reach hunter rank D.", "ev": "rank", "n": 1, "gold": 50},
	{"id": "rank_b", "name": "B-Rank Hunter", "desc": "Reach hunter rank B.", "ev": "rank", "n": 3, "gold": 100},
	{"id": "rank_s", "name": "S-Rank Hunter", "desc": "Reach hunter rank S.", "ev": "rank", "n": 5, "gold": 300},
	{"id": "rich", "name": "Gilded", "desc": "Earn 500 gold in total.", "ev": "gold", "n": 500, "gold": 50},
	{"id": "combo25", "name": "Unbroken Chain", "desc": "Reach a 25-hit combo.", "ev": "combo_best", "n": 25, "gold": 80},
	{"id": "skill_master", "name": "Skill Master", "desc": "Upgrade a skill 3 times.", "ev": "upgrade_skill", "n": 3, "gold": 80},
	{"id": "full_kit", "name": "Full Kit", "desc": "Equip a weapon, armor and accessory.", "ev": "gear_full", "n": 1, "gold": 60},
	{"id": "streak3", "name": "Regular", "desc": "Claim the daily reward 3 days running.", "ev": "streak", "n": 3, "gold": 80},
	{"id": "daily3", "name": "Routine", "desc": "Claim 3 daily rewards.", "ev": "daily_claim", "n": 3, "gold": 60},
	{"id": "endless3", "name": "Deep Diver", "desc": "Reach endless floor 3.", "ev": "endless_floor", "n": 3, "gold": 80},
	{"id": "nightmare", "name": "Fearless", "desc": "Clear a gate on Nightmare difficulty.", "ev": "nightmare_clear", "n": 1, "gold": 100},
	{"id": "ng_clear", "name": "New Game Plus", "desc": "Clear a gate in New Game+.", "ev": "ng_clear", "n": 1, "gold": 150},
	{"id": "ending", "name": "The Monarch", "desc": "Reach the ending of the story.", "ev": "ending", "n": 1, "gold": 200},
	{"id": "trial", "name": "The First Monarch", "desc": "Clear the Monarch's Trial.", "ev": "clear_g6", "n": 1, "gold": 250},
	{"id": "ult", "name": "Wrath Unbound", "desc": "Unleash Monarch's Wrath 3 times.", "ev": "ult_use", "n": 3, "gold": 100},
	{"id": "forge", "name": "Master Smith", "desc": "Forge gear 3 times.", "ev": "forge", "n": 3, "gold": 80},
	{"id": "daily_ch", "name": "Challenger", "desc": "Clear the daily challenge.", "ev": "daily_clear", "n": 1, "gold": 100},
	{"id": "weekly_ch", "name": "Weekly Legend", "desc": "Clear the weekly challenge.", "ev": "weekly_clear", "n": 1, "gold": 150},
	{"id": "evolve", "name": "Shadow Ascendant", "desc": "Evolve a shadow.", "ev": "evolve", "n": 1, "gold": 100},
	{"id": "evo_max", "name": "Perfected Shadow", "desc": "Raise a shadow to its final form.", "ev": "evo_max", "n": 1, "gold": 150},
	{"id": "evo3", "name": "Legion of Ascendants", "desc": "Evolve shadows 3 times.", "ev": "evolve", "n": 3, "gold": 180},
	{"id": "elite_hunter", "name": "Giant Slayer", "desc": "Defeat 25 elite enemies.", "ev": "elite_kill", "n": 25, "gold": 120},
	{"id": "login7", "name": "Seven Days", "desc": "Keep a 7-day login streak.", "ev": "login_streak", "n": 7, "gold": 150},
	{"id": "login30", "name": "Unbroken Month", "desc": "Keep a 30-day login streak.", "ev": "login_streak", "n": 30, "gold": 400},
	{"id": "phantom", "name": "Shadow Stalker", "desc": "Defeat 10 shadow assassins.", "ev": "assassin_kill", "n": 10, "gold": 120},
	{"id": "endless5", "name": "Abyss Walker", "desc": "Reach endless floor 5.", "ev": "endless_floor", "n": 5, "gold": 100},
	{"id": "level20", "name": "Master Hunter", "desc": "Reach level 20.", "ev": "level", "n": 20, "gold": 250},
	{"id": "kills500", "name": "Monster Slayer", "desc": "Defeat 500 enemies.", "ev": "kills", "n": 500, "gold": 200},
	{"id": "blitz", "name": "Blitz Runner", "desc": "Clear the Blitz challenge.", "ev": "blitz_clear", "n": 1, "gold": 120},
	{"id": "nohit", "name": "Untouchable", "desc": "Clear the No-Hit challenge.", "ev": "nohit_clear", "n": 1, "gold": 150},
	{"id": "wraith_hunter", "name": "Storm Breaker", "desc": "Defeat 10 storm wraiths.", "ev": "wraith_kill", "n": 10, "gold": 120},
	{"id": "clear_ss", "name": "Cathedral Breaker", "desc": "Clear the Sunken Cathedral.", "ev": "clear_g7", "n": 1, "gold": 200},
	{"id": "clear_ex", "name": "Throne Claimed", "desc": "Clear the Monarch's Throne.", "ev": "clear_g12", "n": 1, "gold": 500},
	{"id": "tower10", "name": "Tower Climber", "desc": "Clear Trial Tower floor 10.", "ev": "tower_floor", "n": 10, "gold": 150},
	{"id": "tower25", "name": "Spire Ascendant", "desc": "Clear Trial Tower floor 25.", "ev": "tower_floor", "n": 25, "gold": 300},
	{"id": "tower50", "name": "Tower Conqueror", "desc": "Clear Trial Tower floor 50.", "ev": "tower_floor", "n": 50, "gold": 600},
	{"id": "knight10", "name": "Armor Breaker", "desc": "Defeat 10 gate knights.", "ev": "knight_kill", "n": 10, "gold": 120},
	{"id": "story10", "name": "Reader of the System", "desc": "Read 10 story chapters.", "ev": "story_read", "n": 10, "gold": 150},
	{"id": "story20", "name": "The Whole Story", "desc": "Read all 20 story chapters.", "ev": "story_read", "n": 20, "gold": 400}
]

const STORY_CHAPTERS: Array = [
	{"n": 1, "title": "The Awakening", "ev": "", "req": 0, "hint": "",
		"text": "The world cracked open on an ordinary night. A blue window hung in the air, the voice of the System, and the Gates began to spill out monsters that no blade should cut. You were chosen - not to hide from them, but to stand in front of them. Every hunter starts at rank E. Every monarch starts as a hunter."},
	{"n": 2, "title": "Gate of the Goblins", "ev": "clear_g0", "req": 1, "hint": "Clear the E-rank gate.",
		"text": "The goblins fell before the first System notification finished blinking. In the dust of their chief, the System showed you the word you had never seen before: ARISE. A shadow rose where the goblin fell, and it looked at you waiting for an order."},
	{"n": 3, "title": "Frost and Iron", "ev": "clear_g1", "req": 1, "hint": "Clear the D-rank gate.",
		"text": "Ice gates do not forgive slow feet. The Frost Warden shattered, and behind it stood the truth of the System: the shadow soldiers keep the look of the gate they came from, and they are not tools. They are your army."},
	{"n": 4, "title": "The Burning Deep", "ev": "clear_g2", "req": 1, "hint": "Clear the C-rank gate.",
		"text": "Fire remembers everything. The Behemoth fell and the ash drifted for hours. The System logged another title: Monarch's Domain, a field of your own law where enemies slow to a crawl. The Gates are no longer just gates - they are territory."},
	{"n": 5, "title": "Echo of the Monarch", "ev": "clear_g3", "req": 1, "hint": "Clear the B-rank gate.",
		"text": "The Shadow Monarch's Echo waited in the dark and wore your face in every moment that slowed. It called it a test; the System called it a warning. Something older than the Gates knows your name."},
	{"n": 6, "title": "Storm Sovereign", "ev": "clear_g4", "req": 1, "hint": "Clear the A-rank gate.",
		"text": "Thunder answered every step. The Sovereign spoke one sentence before it fell: the Eclipse is not a gate, it is a door. On the other side, the System has been waiting for its next monarch."},
	{"n": 7, "title": "The Eclipse Throne", "ev": "clear_g5", "req": 1, "hint": "Clear the S-rank gate.",
		"text": "The Eclipse Monarch falls, and for the first time the blue windows go quiet. Then one last message: THE SYSTEM ACKNOWLEDGES ITS MONARCH. The Gates still open, the shadows still answer, and your name is written in the dark. This is where the first story ends - New Game+ is unlocked, and the next Gate is already forming."},
	{"n": 8, "title": "The First Monarch", "ev": "clear_g6", "req": 1, "hint": "Clear the Monarch's Trial.",
		"text": "Beyond the Eclipse, the first throne waited. The First Monarch fell in a storm of gold and shadow, and the System wrote one last line: the throne was never empty, only waiting. Your army stands in the dark, your name sits at the head of the table, and the Gates answer when you call. The story goes on as long as you do."},
	{"n": 9, "title": "The Shadow Legion", "ev": "elite_kill", "req": 5, "hint": "Bring down 5 elite enemies.",
		"text": "The gates learned to send more than goblins. Gold-crowned elites walk the waves now, stronger and crueler than their kin, and each one falls only to a hunter who has learned to read the fight. The System logs a new title: the Shadow Legion grows behind you, one risen soul at a time. No gate is a training ground anymore. Every one of them is a war you are winning."},
	{"n": 10, "title": "The Endless Descent", "ev": "endless_floor", "req": 5, "hint": "Reach floor 5 of Endless Mode.",
		"text": "The gates stopped ending. Past the last floor of the Endless mode a stair opened that only goes down, each floor colder and crueler than the one before, with no boss waiting at the bottom and no dawn to reach. You climbed five floors and the blue windows counted every step. The System logs one quiet line: the abyss has started counting you back."},
	{"n": 11, "title": "Eye of the Storm", "ev": "wraith_kill", "req": 5, "hint": "Defeat 5 storm wraiths.",
		"text": "The deeper gates started sending something new: storm wraiths, thin and pale as torn lightning, that hover out of reach and hurl bolts before a hunter can close the gap. Five of them broke apart on your blade, and each one left the same crackling whisper in the air: the storm has noticed you, and it is coming down to meet you."},
	{"n": 12, "title": "The Sunken Cathedral", "ev": "clear_g7", "req": 1, "hint": "Clear the Sunken Cathedral.",
		"text": "Below the tide line a cathedral had grown out of the dark, columns of coral and a bell that never rang. The Drowned Cardinal sang its last verse and the water went still. The gates are not only on land now. They are everywhere the dark can reach, and they are getting louder."},
	{"n": 13, "title": "The Volcanic Forge", "ev": "clear_g8", "req": 1, "hint": "Clear the Volcanic Forge.",
		"text": "The forge had been lit for a thousand years and nobody had ever put the fire out. The Molten Colossus fell into its own furnace, and the shadows behind you walked out glowing. Every gate you clear adds a rank to the army, and the army is starting to look like a kingdom."},
	{"n": 14, "title": "The Frozen Abyss", "ev": "clear_g9", "req": 1, "hint": "Clear the Frozen Abyss.",
		"text": "Cold that bites through armor, a tyrant on a throne of ice, and the whole abyss holding its breath while you climb. When the Winter's Tyrant shattered, the System printed one line in gold: the Monarchs have started to watch your name."},
	{"n": 15, "title": "The Void Spire", "ev": "clear_g10", "req": 1, "hint": "Clear the Void Spire.",
		"text": "The spire had no top and no bottom. The Void Seraph came down through seven rings of light and kept coming. You cut it out of the air, and in the silence the blue windows flickered, like something very old had just turned its head toward you."},
	{"n": 16, "title": "The Architect's Labyrinth", "ev": "clear_g11", "req": 1, "hint": "Clear the Architect's Labyrinth.",
		"text": "The Architect built this System, brick by brick, to find a successor. It measured your shadow, your patience and your hunger, then it conceded. The labyrinth opens its doors by itself now, and the rulers above the gates are running out of walls to hide behind."},
	{"n": 17, "title": "The Throne of the Absolute", "ev": "clear_g12", "req": 1, "hint": "Clear the Monarch's Throne.",
		"text": "The last throne in the last room was never empty, only waiting. The Absolute Being falls, the System goes quiet for a heartbeat, then speaks one last time: the gates answer to you now. Every shadow you raised stands behind your chair, and the story goes on as long as you do."},
	{"n": 18, "title": "The Trial Tower", "ev": "tower_floor", "req": 10, "hint": "Clear 10 floors of the Trial Tower.",
		"text": "The Tower has fifty floors and no map. Each floor is a test and each fifth floor is a warden. You have cleared ten of them. The Tower does not applaud. It only opens the next door and waits to see how far you can really go."}
]

var GATES: Array = [
	{"name": "E-RANK GOBLIN GATE", "rank": "E", "boss": "Goblin Chief", "boss_kind": "chief",
		"accent": Color(0.3, 0.9, 0.7), "floor": Color(0.07, 0.11, 0.09),
		"enemy_skin": Color(0.28, 0.55, 0.3), "enemy_robe": Color(0.3, 0.25, 0.5), "fog": Color(0.04, 0.1, 0.08),
		"waves": [[3, 0], [2, 1], [3, 1], [2, 2], [3, 1], [4, 2], [3, 2]], "reward_gold": 40, "reward_xp": 50},
	{"name": "D-RANK ICE GATE", "rank": "D", "boss": "Frost Warden", "boss_kind": "warden",
		"accent": Color(0.45, 0.8, 1.0), "floor": Color(0.08, 0.1, 0.14),
		"enemy_skin": Color(0.35, 0.5, 0.6), "enemy_robe": Color(0.25, 0.4, 0.65), "fog": Color(0.04, 0.07, 0.11),
		"waves": [[4, 1], [3, 1], [3, 2], [2, 2], [4, 2], [3, 2], [4, 2], [3, 3]], "reward_gold": 60, "reward_xp": 80},
	{"name": "C-RANK FIRE GATE", "rank": "C", "boss": "Flame Behemoth", "boss_kind": "behemoth",
		"accent": Color(1.0, 0.55, 0.25), "floor": Color(0.12, 0.08, 0.07),
		"enemy_skin": Color(0.55, 0.32, 0.2), "enemy_robe": Color(0.6, 0.25, 0.15), "fog": Color(0.12, 0.05, 0.03),
		"waves": [[4, 1], [3, 2], [3, 2], [2, 3], [4, 2], [3, 2], [4, 3], [3, 3]], "reward_gold": 85, "reward_xp": 110},
	{"name": "B-RANK SHADOW GATE", "rank": "B", "boss": "Shadow Monarch's Echo", "boss_kind": "echo",
		"accent": Color(0.75, 0.45, 1.0), "floor": Color(0.08, 0.06, 0.12),
		"enemy_skin": Color(0.3, 0.25, 0.45), "enemy_robe": Color(0.35, 0.2, 0.5), "fog": Color(0.06, 0.03, 0.1),
		"waves": [[4, 2], [3, 2], [3, 3], [3, 2], [4, 3], [3, 3], [4, 3], [4, 3, 1]], "reward_gold": 120, "reward_xp": 150},
	{"name": "A-RANK STORM GATE", "rank": "A", "boss": "Storm Sovereign", "boss_kind": "sovereign",
		"accent": Color(1.0, 0.92, 0.5), "floor": Color(0.09, 0.09, 0.12),
		"enemy_skin": Color(0.42, 0.45, 0.56), "enemy_robe": Color(0.55, 0.48, 0.22), "fog": Color(0.07, 0.07, 0.09),
		"waves": [[5, 2], [4, 2], [3, 3], [4, 3], [5, 2], [4, 3], [5, 3], [4, 3, 1]], "reward_gold": 160, "reward_xp": 200},
	{"name": "S-RANK ECLIPSE GATE", "rank": "S", "boss": "Eclipse Monarch", "boss_kind": "monarch",
		"accent": Color(1.0, 0.35, 0.5), "floor": Color(0.1, 0.05, 0.08),
		"enemy_skin": Color(0.4, 0.22, 0.3), "enemy_robe": Color(0.42, 0.14, 0.24), "fog": Color(0.09, 0.03, 0.06),
		"waves": [[5, 3], [4, 3], [4, 4], [5, 3], [5, 4], [5, 3], [5, 4], [5, 3, 1, 1]], "reward_gold": 220, "reward_xp": 280},
	{"name": "S+ MONARCH'S TRIAL", "rank": "S+", "boss": "The First Monarch", "boss_kind": "emperor",
		"accent": Color(1.0, 0.82, 0.35), "floor": Color(0.11, 0.09, 0.05),
		"enemy_skin": Color(0.6, 0.48, 0.26), "enemy_robe": Color(0.52, 0.34, 0.12), "fog": Color(0.09, 0.06, 0.02),
		"waves": [[5, 2, 2, 0], [4, 3, 2, 0], [4, 2, 2, 2], [3, 3, 2, 2], [5, 3, 2, 0], [4, 3, 2, 2], [5, 3, 2, 2], [5, 4, 2, 2], [5, 3, 3, 2]], "reward_gold": 300, "reward_xp": 380},
	{"name": "SS-RANK SUNKEN CATHEDRAL", "rank": "SS", "boss": "Drowned Cardinal", "boss_kind": "cardinal",
		"accent": Color(0.2, 0.78, 0.85), "floor": Color(0.04, 0.07, 0.09),
		"enemy_skin": Color(0.24, 0.44, 0.5), "enemy_robe": Color(0.14, 0.34, 0.42), "fog": Color(0.02, 0.05, 0.07),
		"waves": [[5, 2, 1], [4, 3, 1], [4, 2, 2, 1], [5, 3, 1], [4, 3, 2], [5, 2, 2, 2], [4, 4, 2], [5, 3, 2, 2]], "reward_gold": 420, "reward_xp": 520},
	{"name": "SS-RANK VOLCANIC FORGE", "rank": "SS", "boss": "Molten Colossus", "boss_kind": "colossus",
		"accent": Color(1.0, 0.42, 0.16), "floor": Color(0.12, 0.05, 0.03),
		"enemy_skin": Color(0.55, 0.26, 0.14), "enemy_robe": Color(0.62, 0.2, 0.08), "fog": Color(0.1, 0.03, 0.01),
		"waves": [[5, 2, 1], [4, 3, 1], [5, 2, 2, 1], [4, 3, 2], [5, 3, 1], [4, 4, 2], [5, 3, 2, 1], [5, 3, 2, 2], [4, 4, 2, 2]], "reward_gold": 480, "reward_xp": 600},
	{"name": "SS+ FROZEN ABYSS", "rank": "SS+", "boss": "Winter's Tyrant", "boss_kind": "tyrant",
		"accent": Color(0.55, 0.85, 1.0), "floor": Color(0.05, 0.07, 0.1),
		"enemy_skin": Color(0.4, 0.52, 0.62), "enemy_robe": Color(0.3, 0.45, 0.68), "fog": Color(0.03, 0.05, 0.08),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2, 1], [5, 3, 2], [4, 4, 1], [5, 3, 2, 1], [5, 4, 2], [4, 4, 2, 1], [5, 4, 2, 2]], "reward_gold": 540, "reward_xp": 690},
	{"name": "SSS-RANK VOID SPIRE", "rank": "SSS", "boss": "Void Seraph", "boss_kind": "seraph",
		"accent": Color(0.72, 0.4, 1.0), "floor": Color(0.07, 0.04, 0.11),
		"enemy_skin": Color(0.36, 0.28, 0.52), "enemy_robe": Color(0.3, 0.16, 0.52), "fog": Color(0.05, 0.02, 0.09),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2, 1], [5, 3, 2], [5, 4, 1], [4, 4, 2, 1], [5, 3, 2, 2], [5, 4, 2], [5, 4, 2, 2], [4, 5, 2, 2]], "reward_gold": 620, "reward_xp": 800},
	{"name": "SSS+ ARCHITECT'S LABYRINTH", "rank": "SSS+", "boss": "The Architect", "boss_kind": "architect",
		"accent": Color(0.85, 0.85, 0.95), "floor": Color(0.08, 0.08, 0.1),
		"enemy_skin": Color(0.5, 0.5, 0.56), "enemy_robe": Color(0.38, 0.38, 0.46), "fog": Color(0.05, 0.05, 0.07),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2, 1], [5, 3, 2], [5, 4, 1], [5, 4, 2, 1], [4, 4, 2, 2], [5, 4, 2], [5, 4, 2, 2], [5, 5, 2, 2]], "reward_gold": 720, "reward_xp": 930},
	{"name": "EX-RANK MONARCH'S THRONE", "rank": "EX", "boss": "The Absolute Being", "boss_kind": "absolute",
		"accent": Color(1.0, 0.7, 0.3), "floor": Color(0.1, 0.07, 0.03),
		"enemy_skin": Color(0.56, 0.46, 0.3), "enemy_robe": Color(0.5, 0.34, 0.16), "fog": Color(0.08, 0.05, 0.02),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2, 1], [5, 3, 2], [5, 4, 1], [5, 4, 2, 1], [4, 4, 2, 2], [5, 4, 2], [5, 4, 2, 2], [5, 5, 2, 2], [5, 4, 3, 2], [5, 5, 3, 2]], "reward_gold": 900, "reward_xp": 1200}
]

var save: Dictionary = {}
var state: String = "boot"
var selected_gate: int = 0
var test_mode: bool = false
var world: Node3D = null
var player = null
var camera: Camera3D = null
var dir_light: DirectionalLight3D = null
var env_node: WorldEnvironment = null
var ui = null
var enemies: Array = []
var shadows: Array = []
var projectiles: Array = []
var pickups: Array = []
var gate: Dictionary = {}
var wave_idx: int = 0
var wave_active: bool = false
var wave_delay: float = 0.0
var boss = null
var boss_spawned: bool = false
var gate_cleared: bool = false
var arise_pending: bool = false
var arise_timer: float = 0.0
var arise_pos: Vector3 = Vector3.ZERO
var result_pending: bool = false
var cam_shake: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var clock_t: float = 0.0
var perf_acc: float = 0.0
var perf_frames: int = 0
var perf_downgraded: bool = false
var skill_cds: Dictionary = {}
var joy_vec: Vector2 = Vector2.ZERO
var hub_model: Dictionary = {}
var domain_node: Node3D = null
var domain_timer: float = 0.0
var domain_tick: float = 0.0
var base_time_scale: float = 1.0
var prune_t: float = 0.0
var kill_marked: bool = false
var attack_marked: bool = false
var move_marked: bool = false
var last_boss_name: String = "Boss Shadow"
var last_boss_gate: int = 0
var sid_counter: int = 1
var temp_queue: Array = []
var temp_shadows: Array = []
var temp_ready_marked: bool = false
var audio = null
var fp_model: Dictionary = {}
var combo_hits: int = 0
var combo_timer: float = 0.0
var domain_radius: float = 7.0
var endless: bool = false
var endless_floor: int = 1
var boss_intro_t: float = 0.0
var tutorial_active: bool = false
var tutorial_step: int = -1
var fov_punch: float = 0.0
var boss_rush: bool = false
var endless_curse: Dictionary = {}
var hazards: Array = []
var hazard_t: float = 0.0
var hazard_marked: bool = false
var ending_pending: bool = false
var ult_charge: float = 0.0
var ult_ready_marked: bool = false
var challenge_mode: String = ""
var challenge_mods: Array = []
var challenge_failed_done: bool = false
var nohit_broken: bool = false
var run_kills: int = 0
var run_start_ms: int = 0
var run_best_combo: int = 0
var ult_cut_t: float = 0.0
var arise_cine_t: float = 0.0
var arise_cine_name: String = ""
var hub_portals: Array = []
var hub_near: int = -1
var hub_move: Vector2 = Vector2.ZERO
var hub_walk_marked: bool = false
var hub_locked_marked: int = -1
var cam_yaw: float = 0.0
var cam_pitch: float = 0.30
var cam_dist: float = 5.2
var look_marked: bool = false
var hub_cam_yaw: float = 0.0
var hub_rot_marked: bool = false
var hub_npcs: Array = []
var hub_fx_nodes: Array = []
var hub_near_npc: int = -1
var hub_talk_cd: float = 0.0
var hub_say_count: Dictionary = {}
var arise_cine_pos: Vector3 = Vector3.ZERO
var arise_cine_dur: float = 2.6
var arise_cine_active: bool = false
var arise_cine_nodes: Array = []
var arise_cine_soldier = null
var arise_cine_step: int = 0
var ult_cut_dur: float = 1.25
# 3.2: 3D ultimate sequence + skill wind-up state
var ult_seq_active: bool = false
var ult_seq_step: int = 0
var ult_seq_timer: float = 0.0
var ult_seq_center: Vector3 = Vector3.ZERO
var ult_seq_points: Array = []
var ult_seq_target = null
var ult_phase: int = 0
var ult_fin_timer: float = 0.0
var ult_strike_done: bool = false
var ult_dmg_slash: float = 0.0
var ult_dmg_final: float = 0.0
var pending_skill_id: String = ""
var pending_skill_t: float = 0.0
var hub_sel_label: Label3D = null
# 3.3: counter QTE, shadow focus, hit-stop state, portal shader
var qte_active: bool = false
var qte_t: float = 0.0
var qte_dur: float = 0.0
var qte_target = null
var qte_kind: String = ""
var qte_cd: float = 0.0
var qte_pos: Vector2 = Vector2(640, 462)
var shadow_focus = null
var shadow_focus_t: float = 0.0
var hitstop_until: int = 0
var portal_shader: Shader = null
# 3.4: trial tower + story campaign
var tower: bool = false
var tower_cur: int = 1
const ULT_SLASH_GAP: float = 0.145
const IDLE_CAP_SEC: float = 259200.0
const IDLE_GOLD_HR: float = 20.0
const IDLE_XP_HR: float = 10.0
const IDLE_BASE_GOLD: int = 25
const IDLE_BASE_XP: int = 10

const STORY_AR: Array = [
	{"title": "الصحوة", "hint": "",
		"text": "انشق العالم في ليلة عادية. نافذة زرقاء معلقة في الهواء، صوت النظام، والبوابات تفيض بمسوخ لا ينبغي لأي نصل أن يقطعها. اخترت أنت - لا لتختبئ منها، بل لتقف أمامها. كل صياد يبدأ رتبة E. وكل ملك يبدأ صياداً."},
	{"title": "بوابة الغوبلن", "hint": "نظّف بوابة رتبة E.",
		"text": "سقط الغوبلن قبل أن ينتهي وميض أول إشعار من النظام. وفي غبار زعيمهم أراك النظام كلمة لم ترها قبلاً: انهض. نهض ظل من حيث سقط الغوبلن، ونظر إليك ينتظر أمراً."},
	{"title": "الصقيع والحديد", "hint": "نظّف بوابة رتبة D.",
		"text": "بوابات الجليد لا تسامح الأقدام البطيئة. تحطم حارس الصقيع، وخلفه وقفت حقيقة النظام: جنود الظلال يحتفظون بهيئة البوابة التي جاؤوا منها، وهم ليسوا أدوات. هم جيشك."},
	{"title": "الأعماق المحترقة", "hint": "نظّف بوابة رتبة C.",
		"text": "النار تتذكر كل شيء. سقط الوحش ودار الرماد ساعات. سجّل النظام لقباً آخر: سيادة الملك، حقل من قانونك أنت تبطؤ فيه الأعداء حتى الزحف. البوابات لم تعد مجرد بوابات - صارت أرضاً لك."},
	{"title": "صدى الملك", "hint": "نظّف بوابة رتبة B.",
		"text": "كان صدى ملك الظلال ينتظر في العتمة ويحمل وجهك في كل لحظة تتباطأ. سمّاها اختباراً؛ وسمّاها النظام تحذيراً. شيء أقدم من البوابات يعرف اسمك."},
	{"title": "سيّد العاصفة", "hint": "نظّف بوابة رتبة A.",
		"text": "الرعد أجاب كل خطوة. قال السيّد جملة واحدة قبل أن يسقط: الكسوف ليس بوابة، بل باب. وعلى الجانب الآخر كان النظام ينتظر ملكه القادم."},
	{"title": "عرش الكسوف", "hint": "نظّف بوابة رتبة S.",
		"text": "يسقط ملك الكسوف، ولأول مرة تصمت النوافذ الزرقاء. ثم رسالة أخيرة: النظام يعترف بملكه. البوابات ما زالت تفتح، والظلال ما زالت تجيب، واسمك مكتوب في العتمة. هنا تنتهي القصة الأولى - يُفتح نيو جيم+، والبوابة التالية تتشكل بالفعل."},
	{"title": "الملك الأول", "hint": "أكمل محاكمة الملك.",
		"text": "خلف الكسوف كان العرش الأول ينتظر. سقط الملك الأول في عاصفة من ذهب وظل، وكتب النظام سطراً أخيراً: العرش لم يكن فارغاً، كان ينتظر فقط. جيشك واقف في العتمة، واسمك على رأس الطاولة، والبوابات تجيب حين تنادي. والقصة تستمر ما دمت أنت مستمراً."},
	{"title": "فيلق الظلال", "hint": "أسقط 5 من أعداء النخبة.",
		"text": "تعلّمت البوابات أن ترسل أكثر من الغوبلن. أعداء نخبة بتاج ذهبي يمشون في الموجات الآن، أقوى وأقسى من بني جنسهم، ولا يسقطون إلا على صياد تعلّم قراءة القتال. يسجّل النظام لقباً جديداً: فيلق الظلال يكبر خلفك، روحاً تلو الأخرى. لم تعد بوابة تدريباً. كل بوابة حرب تكسبها."},

	{"title": "الهبوط اللانهائي", "hint": "اصل إلى الطابق 5 في الوضع اللانهائي.",
		"text": "توقفت البوابات عن الانتهاء. بعد آخر طابق في الوضع اللانهائي انفتح درج لا ينزل إلا للأسفل، كل طابق أبرد وأقسى من الذي قبله، ولا زعيم ينتظر في القاع ولا فجر يُبلغ. صعدت خمسة طوابق والنوافذ الزرقاء عدّت كل خطوة. يسجّل النظام سطراً هادئاً واحداً: الهاوية بدأت تعدّك أنت أيضاً."},

	{"title": "عين العاصفة", "hint": "اهزم 5 من أشباح العاصفة.",
		"text": "بدأت البوابات الأعمق ترسل شيئاً جديداً: أشباح العاصفة، نحيلة وشاحبة كبرق ممزق، تحوم بعيداً عن متناول اليد وتقذف الصواعق قبل أن يلحق بها الصياد. خمسة منها تحطمت على نصلك، وكل واحد ترك نفس الهمسة المتشنجة في الهواء: العاصفة لاحظتك، وهي نازلة لتلتقي بك."},
	{"title": "الكاتدرائية الغارقة", "hint": "نظّف الكاتدرائية الغارقة.",
		"text": "تحت خط المد نبتت كاتدرائية من العتمة، أعمدة من مرجان وجرس لم يرن قط. غنّى الكاردينال الغريق آخر بيت، وسكن الماء. البوابات لم تعد على البر فقط، صارت في كل مكان يصل إليه الظلام، وصوتها يعلو أكثر."},
	{"title": "مصنع البركان", "hint": "نظّف مصنع البركان.",
		"text": "كان المصنع مشتعلاً منذ ألف عام ولم يطفئه أحد. سقط العملاق المنصهر في فرنه، وخرجت الظلال من خلفك متوهجة. كل بوابة تنطفئ تضيف رتبة إلى جيشك، والجيش بدأ يشبه مملكة."},
	{"title": "الهاوية المتجمدة", "hint": "نظّف الهاوية المتجمدة.",
		"text": "برد يقطع العتاد، وطاغية على عرش من جليد، والهاوية كلها تحبس أنفاسها وأنت تصعد. حين تحطم طاغية الشتاء كتب النظام سطراً ذهبياً واحداً: الملوك بدؤوا يراقبون اسمك."},
	{"title": "برج الفراغ", "hint": "نظّف برج الفراغ.",
		"text": "لم يكن للبرج قمة ولا قاع. نزل السيراف الفراغي عبر سبع حلقات من النور ولم يتوقف. قطعته في الهواء، وفي الصمت رمشت النوافذ الزرقاء، كأن شيئاً قديماً جداً أدار رأسه نحوك."},
	{"title": "متاهة المعماري", "hint": "نظّف متاهة المعماري.",
		"text": "بنى المعماري هذا النظام، طوبة طوبة، ليجد وريثاً. قاس ظلك وصبرك وجوعك، ثم أقرّ. المتاهة تفتح أبوابها بنفسها الآن، والحكّام فوق البوابات بدؤوا يفقدون الجدران التي يختبئون خلفها."},
	{"title": "عرش المطلق", "hint": "نظّف عرش الملك.",
		"text": "آخر عرش في آخر غرفة لم يكن فارغاً قط، كان ينتظر فقط. يسقط الكائن المطلق، ويصمت النظام لدفقة قلب، ثم يقول مرة أخيرة: البوابات تجيبك أنت الآن. كل ظل أقمته واقف خلف كرسيك، والقصة تستمر ما دمت أنت مستمراً."},
	{"title": "برج المحاكمة", "hint": "أكمل 10 طوابق من برج المحاكمة.",
		"text": "في البرج خمسون طابقاً ولا خريطة له. كل طابق اختبار وكل خامس طابق حارس. أكملت عشرة منها. البرج لا يصفق، فقط يفتح الباب التالي وينتظر ليرى إلى أين تصل حقاً."}
]

const STORY_CAMPAIGN: Array = [
	{"n": 1, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE WORLD'S WEAKEST HUNTER", "ev": "clear_g0", "need": 1,
		"mission": "Clear the E-rank goblin gate",
		"sys": "[ SYSTEM ]  Daily quest will begin. Refusing a quest carries a penalty.",
		"lines": [
			["NARRATOR", "Sung Jinwoo, rank E. The weakest hunter alive. What he earns in a week barely covers his mother's hospital room."],
			["JINWOO", "I'll take the raid. Somebody has to pay the bills."],
			["JINAH", "You're going to get hurt again. You always come back bleeding."],
			["JINWOO", "Bleeding is fine. As long as I come back."],
			["NARRATOR", "He walks into the gate with a broken dagger and no illusions. The monsters are faster, stronger, and there are more of them every year."],
			["JINWOO", "If I can't be strong, I'll be the one who survives."],
			["SYSTEM", "Gate clear. The weak do not become strong by wishing. Keep going."]
		], "gold": 45, "xp": 35},
	{"n": 2, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE DOUBLE DUNGEON", "ev": "clear_g1", "need": 1,
		"mission": "Clear the D-rank ice gate",
		"sys": "[ SYSTEM ]  Warning: an unregistered dungeon has been detected beneath the gate.",
		"lines": [
			["NARRATOR", "A D-rank gate hides a second dungeon behind a wall no map showed. The crew finds a temple, a statue of a god, and a stone tablet of commands."],
			["DONGSHUK", "Worship the god. Kneel. Let the E-rank waste go first - if something comes out, it comes out on him."],
			["SANGSHIK", "It's moving. Jinwoo, get back!"],
			["JINWOO", "Everyone stay behind the pillars. Don't move until it stops."],
			["NARRATOR", "The crew leaves him behind. The statue raises its sword. Jinwoo's heart stops in the dark."],
			["SYSTEM", "You have met the qualifications for a Player. Do you accept?"],
			["JINWOO", "If it means I get to stand up again... yes. I accept."]
		], "gold": 55, "xp": 45},
	{"n": 3, "arc": "PART I - THE WEAKEST HUNTER", "title": "REAWAKENING", "ev": "level", "need": 3,
		"mission": "Reach level 3",
		"sys": "[ SYSTEM ]  Daily quest: Strength Training for the Body. Failure: penalty zone.",
		"lines": [
			["NARRATOR", "He wakes in a hospital bed with a blue window floating over his chest and a body that obeys him differently now."],
			["SYSTEM", "Player Sung Jinwoo. Level 1. Complete the daily quest or enter the penalty zone."],
			["JINWOO", "Twenty push-ups, twenty sit-ups, twenty squats, a run. Every day. Fine. I can do that."],
			["NARRATOR", "The penalty zone takes everyone who skips. Four hours in a red desert with giant centipedes. He never skips twice."],
			["JINWOO", "Every day I get a little stronger. That's the first fair thing this world has given me."],
			["SYSTEM", "Level up. Stats increased. You are no longer what you were."]
		], "gold": 60, "xp": 50},
	{"n": 4, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE E-RANK THAT ISN'T", "ev": "kills", "need": 60,
		"mission": "Defeat 60 enemies",
		"sys": "[ SYSTEM ]  Hunter re-evaluation request approved.",
		"lines": [
			["NARRATOR", "The Association runs its tests again. The machine reads him, blinks, and reads him again."],
			["WOO JINCHUL", "An E-rank cleared a C-rank gate alone? Chairman, something is wrong with this man's measurements."],
			["GO GUNHEE", "Nothing is wrong with the measurements. The machine only reads what he lets it see."],
			["JINWOO", "I just do what the window says."],
			["GO GUNHEE", "Then keep doing it, hunter. The gates are opening faster than our S-ranks can close them."],
			["SYSTEM", "Title earned: the one who returns. The System is watching your growth."]
		], "gold": 65, "xp": 55},
	{"n": 5, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE JOB CHANGE QUEST", "ev": "arise", "need": 1,
		"mission": "Extract a shadow from a fallen boss",
		"sys": "[ SYSTEM ]  Job change quest started. Failure: death.",
		"lines": [
			["NARRATOR", "An instant dungeon with red torches and a knight in blood-red armor waiting at the end of the hall."],
			["IGIRS", "Kneel before the throne, or be cut down where you stand."],
			["JINWOO", "I've knelt enough for one lifetime."],
			["NARRATOR", "The Blood-Red Commander falls. For the first time the blue window offers something no hunter has seen."],
			["SYSTEM", "ARISE. Extract the fallen as a shadow soldier."],
			["JINWOO", "Get up. You belong to me now."],
			["IGIRS", "...I answer the call, my king."],
			["SYSTEM", "You have inherited the throne of shadows. The class: Necromancer - the Shadow Monarch."]
		], "gold": 80, "xp": 65},
	{"n": 6, "arc": "PART I - THE WEAKEST HUNTER", "title": "STRIKE SQUAD", "ev": "arise", "need": 3,
		"mission": "Extract 3 shadows",
		"sys": "[ SYSTEM ]  Shadow soldiers grow stronger with every fall you witness.",
		"lines": [
			["NARRATOR", "Yoo Jinho, heir of Yoojin Construction, offers Jinwoo a deal: funding for a strike squad of his own."],
			["JINHO", "I don't want money. I want to build a guild from the ground up. You lead, I handle everything else."],
			["JINWOO", "Then rule one: your job is to stay alive. Mine is everything else."],
			["JINHO", "Deal. And I'm calling the shadows 'our staff'."],
			["NARRATOR", "The shadows walk behind him now - soldiers with red eyes, waiting for an order."],
			["JINWOO", "Alright. Let's see how many gates it takes before the System runs out of stairs."]
		], "gold": 85, "xp": 70},
	{"n": 7, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE RED GATE", "ev": "clear_g2", "need": 1,
		"mission": "Clear the C-rank fire gate",
		"sys": "[ SYSTEM ]  Red gate detected. No exit until the boss is defeated.",
		"lines": [
			["NARRATOR", "The gate turns red and seals behind them. A blizzard, white trees, and ice elves that have never seen a hunter before."],
			["JINHO", "The exit is gone! We're stuck inside!"],
			["JINWOO", "Stay behind the shadows. Keep the group together."],
			["BARUKA", "Fresh meat walks into the snow and asks for a way out."],
			["NARRATOR", "The Ice Elf Lord moves faster than anything Jinwoo has fought. It takes every shadow, every skill, and one last blade."],
			["BARUKA", "Who... are you?"],
			["JINWOO", "ARISE. You'll answer that question yourself."],
			["SYSTEM", "Gate clear. Three shadows now command your vanguard."]
		], "gold": 95, "xp": 80},
	{"n": 8, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE HUNTER'S GUILD", "ev": "clear_g3", "need": 1,
		"mission": "Clear the B-rank shadow gate",
		"sys": "[ SYSTEM ]  S-rank re-evaluation complete.",
		"lines": [
			["NARRATOR", "The Hunters Guild sends an invitation. Choi Jong-In, master of the guild, meets him in a glass tower."],
			["CHOI JONG-IN", "S-rank, measured. I don't care how it happened - I care about what you do with it."],
			["CHA HAE-IN", "Something about his smell. Wait - his mana. It's cold, like standing in a shadow."],
			["JINWOO", "I'm not looking for a guild. I'm looking for gates."],
			["CHOI JONG-IN", "Then come to Jeju Island when the call goes out. The ants there have killed S-ranks before."],
			["SYSTEM", "Reminder: every shadow you raise is an S-rank that cannot die twice."]
		], "gold": 105, "xp": 90},
	{"n": 9, "arc": "PART I - THE WEAKEST HUNTER", "title": "THE SHADOW MONARCH", "ev": "shadow_evo", "need": 1,
		"mission": "Evolve a shadow soldier",
		"sys": "[ SYSTEM ]  The title 'Shadow Monarch' has been recorded in the System.",
		"lines": [
			["NARRATOR", "The shadows begin to change. Igris lays down his red blade and lifts it again, crowned in gold."],
			["IGIRS", "I will be your sword and your shield, my king."],
			["JINWOO", "You already are. All of you have been, since the first gate."],
			["NARRATOR", "The System draws a throne somewhere deep in the dark, and for the first time it does not look empty."],
			["SYSTEM", "Your shadows can ascend. Every fall becomes a soldier; every soldier becomes a legend."],
			["JINWOO", "Then we hold the gates, and we go deeper."]
		], "gold": 110, "xp": 95},
	{"n": 10, "arc": "PART II - JEJU ISLAND", "title": "JEJU ISLAND", "ev": "clear_g4", "need": 1,
		"mission": "Clear the A-rank storm gate",
		"sys": "[ SYSTEM ]  Emergency raid: fourth Jeju Island operation authorised.",
		"lines": [
			["NARRATOR", "The fourth Jeju raid. Korea's S-ranks and Japan's S-ranks land together on an island that ants have owned for years."],
			["BAEK YOONHO", "They hit harder than the brief said. Everyone watch your spacing!"],
			["GOTO RYUJI", "We kill the queen and leave. No sentiment."],
			["MIN BYUNG-GU", "I can heal one at a time. There are too many of them!"],
			["NARRATOR", "The queen ant falls. The island goes quiet for one breath. Then the ground shakes."],
			["SYSTEM", "Warning: an S-rank entity has evolved beyond the island's limits."]
		], "gold": 130, "xp": 115},
	{"n": 11, "arc": "PART II - JEJU ISLAND", "title": "THE ANT KING", "ev": "clear_g5", "need": 1,
		"mission": "Clear the S-rank eclipse gate",
		"sys": "[ SYSTEM ]  ARISE is available. This target is worthy of a general.",
		"lines": [
			["NARRATOR", "The Ant King tears through the S-ranks like paper. One shadow soldier runs to meet him and buys the hunters ten seconds."],
			["BAEK YOONHO", "It's over. Everyone run - that's not an ant any more, that's a king!"],
			["JINWOO", "No one is running. Shadows, on me."],
			["BERU", "How... can a human be this strong?"],
			["JINWOO", "Because I keep standing back up. ARISE."],
			["BERU", "I answer the monarch of shadows."],
			["SYSTEM", "Swarm of the ants cleared. Jeju Island is yours."]
		], "gold": 150, "xp": 130},
	{"n": 12, "arc": "PART II - JEJU ISLAND", "title": "THE SHADOW ARMY", "ev": "rank", "need": 6,
		"mission": "Reach S-rank",
		"sys": "[ SYSTEM ]  Shadow army roster: Igris, Beru, Tusk, Iron, Greed, Kaisel.",
		"lines": [
			["NARRATOR", "The world starts to notice. Hunters whisper the same phrase: the monarch of shadows does not need a guild."],
			["GO GUNHEE", "You saved every hunter on that island. The Association owes you more than a rank."],
			["JINWOO", "Give me the gates instead. All of them."],
			["NARRATOR", "An army of shadows stands behind him: a blood-red knight, an ant king, a bear, a high orc shaman, a wyvern, an ice elf."],
			["JINWOO", "Every gate I close, you get another soldier. Let's see what happens when the gates fight back."]
		], "gold": 170, "xp": 140},
	{"n": 13, "arc": "PART III - THE MONARCHS' WAR", "title": "THE ARCHITECT", "ev": "clear_g6", "need": 1,
		"mission": "Clear the Monarch's Trial",
		"sys": "[ SYSTEM ]  The Architect is not a monster. It is a builder, and it built you.",
		"lines": [
			["ARCHITECT", "The System was never a gift. It was a door built to find the next Shadow Monarch."],
			["JINWOO", "You built all of this? The quests, the penalty zone, the throne?"],
			["ARCHITECT", "The Absolute Being made the Monarchs and the Rulers. The Rulers killed him. The war never ended. It only moved to Earth."],
			["JINWOO", "Then I'm not a hunter in your game. I'm the piece you built to end it."],
			["ARCHITECT", "You are the only piece that can. The throne is waiting."],
			["SYSTEM", "Hidden quest unlocked: the Monarchs are coming to Earth."]
		], "gold": 200, "xp": 170},
	{"n": 14, "arc": "PART III - THE MONARCHS' WAR", "title": "THE FROST MONARCH", "ev": "clear_g7", "need": 1,
		"mission": "Clear the Sunken Cathedral",
		"sys": "[ SYSTEM ]  Warning: Frost Monarch has entered the world.",
		"lines": [
			["NARRATOR", "The sky over Seoul freezes in the middle of the afternoon. Frost covers the glass of every tower at once."],
			["LEGIA", "Where is the Shadow Monarch? I have come to put a lid on that coffin."],
			["BAEK YOONHO", "He'll bury you where you stand. White Tiger, don't fall back!"],
			["JINWOO", "You came for me. Leave the hunters out of it."],
			["LEGIA", "You wear a borrowed throne. Ashborn's power does not belong to a human."],
			["JINWOO", "It belongs to whoever keeps standing. ARISE."],
			["SYSTEM", "Frost Monarch driven off. The other Monarchs observed."]
		], "gold": 230, "xp": 190},
	{"n": 15, "arc": "PART III - THE MONARCHS' WAR", "title": "THE BEAST AND THE PLAGUE", "ev": "clear_g8", "need": 1,
		"mission": "Clear the Volcanic Forge",
		"sys": "[ SYSTEM ]  Multiple Monarchs detected on the surface.",
		"lines": [
			["NARRATOR", "The Beast Monarch comes for the hunters, and the Plague Monarch comes for the cities. They arrive on the same night."],
			["RAKAN", "Where is the one who keeps raising the dead? I want the throne, not the world."],
			["CHOI JONG-IN", "Hunters Guild on the west line. We hold until the shadows arrive."],
			["JINWOO", "Beru, take the Hunters Guild. Igris, with me. Every shadow fights tonight."],
			["QUEREHSHA", "Fight a plague with a sword, little king?"],
			["JINWOO", "I fight plague with an army. You're outnumbered."],
			["SYSTEM", "Two Monarchs repelled. The Dragon Emperor has been seen above the clouds."]
		], "gold": 250, "xp": 210},
	{"n": 16, "arc": "PART III - THE MONARCHS' WAR", "title": "THE DRAGON EMPEROR", "ev": "clear_g9", "need": 1,
		"mission": "Clear the Frozen Abyss",
		"sys": "[ SYSTEM ]  Threat level: Antares, King of Destruction.",
		"lines": [
			["NARRATOR", "Antares, the Dragon Emperor, does not descend out of anger. He descends out of duty: to burn the world the Rulers built."],
			["IL-HWAN", "Jinwoo. I spent years in the gates so I could tell you this: he is not like the others. He is what destroyed everything the first time."],
			["JINWOO", "Then we do it again, and this time I finish it."],
			["ANTARES", "You carry the Shadow Monarch's crown and pretend to be human. Kneel and I will make your end quick."],
			["JINWOO", "I've already died once. It didn't take."],
			["SYSTEM", "The Dragon Emperor has marked the earth. Prepare for the last battle."]
		], "gold": 280, "xp": 240},
	{"n": 17, "arc": "PART III - THE MONARCHS' WAR", "title": "ASHBORN'S THRONE", "ev": "clear_g10", "need": 1,
		"mission": "Clear the Void Spire",
		"sys": "[ SYSTEM ]  Successor confirmed. The throne of shadows is yours in full.",
		"lines": [
			["ASHBORN", "I am Ashborn, the Shadow Monarch. I waited a long time for someone who would not break."],
			["JINWOO", "You chose me from the beginning. The System, the quests, all of it."],
			["ASHBORN", "The Rulers need a king of shadows who still remembers what it is to be weak. Take the throne - all of it, not a shadow of it."],
			["NARRATOR", "The crown settles. Every shadow in the world bows at once, and Jinwoo feels the whole dark answer his name."],
			["JINWOO", "I accept. Now watch what I do with it."],
			["SYSTEM", "Full authority granted: Shadow Monarch."]
		], "gold": 310, "xp": 270},
	{"n": 18, "arc": "PART III - THE MONARCHS' WAR", "title": "THE ABSOLUTE BEING", "ev": "clear_g11", "need": 1,
		"mission": "Clear the Architect's Labyrinth",
		"sys": "[ SYSTEM ]  Archives opened: the war of Rulers and Monarchs.",
		"lines": [
			["NARRATOR", "The Architect's labyrinth opens its last doors. The truth is written on the walls in a dead language."],
			["ARCHITECT", "The Absolute Being made the Rulers to watch the worlds, and the Monarchs to consume them. Then the Rulers killed him and called it justice."],
			["JINWOO", "So both sides are liars, and the worlds pay for it."],
			["ARCHITECT", "That is what a throne is for, Shadow Monarch. Someone has to end it."],
			["JINWOO", "Then the war ends with me. No more gates in anyone's sky."],
			["SYSTEM", "The final gate has formed. The Dragon Emperor is waiting."]
		], "gold": 340, "xp": 300},
	{"n": 19, "arc": "PART III - THE MONARCHS' WAR", "title": "THE LAST BATTLE", "ev": "clear_g12", "need": 1,
		"mission": "Clear the Monarch's Throne",
		"sys": "[ SYSTEM ]  The Cup of Reincarnation can be used once. Choose the price.",
		"lines": [
			["NARRATOR", "Seoul burns under a dragon's wings. Jinwoo fights Antares in the sky while every shadow holds the line below."],
			["ANTARES", "You would throw the whole world away to undo one war?"],
			["JINWOO", "I would give up everything I have to keep one person from losing someone tonight."],
			["NARRATOR", "The Dragon Emperor falls. Jinwoo holds the Cup of Reincarnation in both hands."],
			["ASHBORN", "You know what it costs. The gates, the System, all of your power - gone."],
			["JINWOO", "I was the weakest hunter alive once. I can be nobody again, if nobody has to die."],
			["SYSTEM", "Rewriting the world..."],
			["SYSTEM", "The Gates never existed."]
		], "gold": 400, "xp": 360},
	{"n": 20, "arc": "EPILOGUE", "title": "NEW DAWN", "ev": "tower_floor", "need": 10,
		"mission": "Clear 10 floors of the Trial Tower",
		"sys": "[ SYSTEM ]  No quests remain. The System is silent.",
		"lines": [
			["NARRATOR", "A morning with no blue windows. No gates, no hunters, no monsters. Jinah runs to school. His mother is awake at the kitchen table."],
			["JINWOO", "I'll walk you to the bus stop."],
			["JINAH", "You never walk me anywhere. What did you do, hit your head?"],
			["JINWOO", "Something like that. I had a bad day. It's better now."],
			["NARRATOR", "Somewhere in the dark, a throne sits empty and every shadow is at rest. At night he checks the sky out of habit. It is only sky."],
			["SYSTEM", "...Solo Leveling. The story is yours now."]
		], "gold": 450, "xp": 400}
]

func story_read_map() -> Dictionary:
	if typeof(save.get("story_read")) != TYPE_DICTIONARY:
		save["story_read"] = {}
	return save["story_read"]

func story_value(ev: String) -> int:
	if ev == "level":
		return int(save.get("level", 1))
	if ev == "rank":
		return rank_index(rank_letter()) + 1
	if ev == "shadow_evo":
		return evolved_count()
	if ev == "story_read":
		return (story_read_map() as Dictionary).size()
	var c2: Dictionary = save.get("counters", {})
	return int(c2.get(ev, 0))

func story_chapter_unlocked(ch: Dictionary) -> bool:
	var ev: String = str(ch.get("ev", ""))
	if ev == "":
		return true
	return story_value(ev) >= int(ch.get("need", 1))

func story_mission_progress(ch: Dictionary) -> int:
	var ev: String = str(ch.get("ev", ""))
	if ev == "":
		return 0
	return mini(story_value(ev), int(ch.get("need", 1)))

func story_chapter_read(n: int) -> bool:
	return bool((story_read_map() as Dictionary).get(str(n), false))

func story_read_count() -> int:
	return (story_read_map() as Dictionary).size()

func story_chapter_ready(n: int) -> bool:
	for ch in STORY_CAMPAIGN:
		if int(ch["n"]) == n:
			return story_chapter_unlocked(ch)
	return false

func finish_story_read(n: int) -> bool:
	var rd: Dictionary = story_read_map()
	if bool(rd.get(str(n), false)):
		return false
	rd[str(n)] = true
	var ch: Dictionary = {}
	for c in STORY_CAMPAIGN:
		if int(c["n"]) == n:
			ch = c
			break
	if ch.is_empty():
		return false
	var g: int = int(ch.get("gold", 0))
	var xp: int = int(ch.get("xp", 0))
	save["gold"] = int(save["gold"]) + g
	save["total_gold_earned"] = int(save["total_gold_earned"]) + g
	set_event_value("gold", int(save["total_gold_earned"]))
	var lvls: int = add_xp(xp)
	set_event_value("story_read", (rd as Dictionary).size())
	SaveData.save_data(save)
	if ui != null:
		ui.toast("STORY %d READ  +%d GOLD  +%d EXP" % [n, g, xp], Color(1.0, 0.84, 0.45))
	if audio != null:
		audio.play("quest", 0.95, 0.7)
	print("[GATES] STORY_READ %d lvls=%d" % [n, lvls])
	return true

func _ready() -> void:
	rng.randomize()
	save = SaveData.load_data()
	if typeof(save.get("settings")) == TYPE_DICTIONARY:
		Lang.set_lang(str((save["settings"] as Dictionary).get("lang", "en")))
	if typeof(save.get("challenge")) != TYPE_DICTIONARY:
		save["challenge"] = {}
	selected_gate = int(clamp(int(save.get("selected_gate", 0)), 0, GATES.size() - 1))
	save["selected_gate"] = selected_gate
	if typeof(save["counters"]) != TYPE_DICTIONARY:
		save["counters"] = {}
	save.erase("eggs")
	if typeof(save["gear"]) != TYPE_DICTIONARY:
		save["gear"] = {"weapon": {}, "armor": {}, "accessory": {}}
	for _slot in ["weapon", "armor", "accessory"]:
		if not save["gear"].has(_slot) or typeof(save["gear"][_slot]) != TYPE_DICTIONARY:
			save["gear"][_slot] = {}
	if typeof(save["clears"]) != TYPE_ARRAY:
		save["clears"] = []
	while (save["clears"] as Array).size() < GATES.size():
		save["clears"].append(0)
	if not gate_unlocked(selected_gate):
		selected_gate = 0
		save["selected_gate"] = 0
	if typeof(save["shadows"]) != TYPE_ARRAY:
		save["shadows"] = []
	if typeof(save["inventory"]) != TYPE_ARRAY:
		save["inventory"] = []
	if typeof(save["skill_lv"]) != TYPE_DICTIONARY:
		save["skill_lv"] = {}
	if typeof(save.get("skill_seen")) != TYPE_DICTIONARY:
		save["skill_seen"] = {}
	var seen0: Dictionary = save["skill_seen"]
	for id in SKILL_UNLOCK_ORDER:
		if skill_unlocked(id):
			seen0[id] = true
	if typeof(save["achievements"]) != TYPE_DICTIONARY:
		save["achievements"] = {}
	if typeof(save["quests"]) != TYPE_DICTIONARY:
		save["quests"] = {}
	var dfv: Variant = save.get("difficulty", 0)
	if typeof(dfv) != TYPE_INT and typeof(dfv) != TYPE_FLOAT:
		dfv = 0
	save["difficulty"] = int(clamp(int(dfv), 0, DIFFICULTIES.size() - 1))
	if typeof(save.get("endless", false)) != TYPE_BOOL:
		save["endless"] = false
	if typeof(save.get("boss_rush", false)) != TYPE_BOOL:
		save["boss_rush"] = false
	if typeof(save.get("tut_done", false)) != TYPE_BOOL:
		save["tut_done"] = false
	var ebv: Variant = save.get("endless_best", 0)
	if typeof(ebv) != TYPE_INT and typeof(ebv) != TYPE_FLOAT:
		save["endless_best"] = 0
	var sq_t: int = typeof(save.get("squad_lv", 0))
	if sq_t != TYPE_FLOAT and sq_t != TYPE_INT:
		save["squad_lv"] = 0
	if str(save.get("rank_seen", "")) == "":
		save["rank_seen"] = "E"
	if typeof(save.get("best_combo", 0)) != TYPE_FLOAT and typeof(save.get("best_combo", 0)) != TYPE_INT:
		save["best_combo"] = 0
	var st0: Dictionary = settings()
	if not bool(st0.get("sfx", true)) and not bool(st0.get("sfx_off_migrated", false)):
		st0["sfx_vol"] = 0
		st0["sfx_off_migrated"] = true
	var model_name: String = OS.get_model_name().to_lower()
	test_mode = model_name.begins_with("sdk_gphone") or model_name.find("emulator") >= 0 or OS.has_environment("GATES_TEST") or DisplayServer.get_name() == "headless"
	_build_base()
	apply_graphics()
	audio = AudioScript.new()
	add_child(audio)
	audio.setup(self)
	apply_audio()
	audio.play_music()
	ui = UIScript.new()
	add_child(ui)
	ui.setup(self)
	print("[GATES] AUDIO ok")
	print("[GATES] BOOT v%s test_mode=%s" % [SaveData.VERSION, str(test_mode)])
	show_menu()

func _build_base() -> void:
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	env_node = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.018, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.52, 0.7)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.03, 0.05, 0.09)
	env.fog_density = 0.012
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	if test_mode:
		env.glow_enabled = false
		env.fog_enabled = false
	env_node.environment = env
	add_child(env_node)
	dir_light = DirectionalLight3D.new()
	dir_light.rotation_degrees = Vector3(-52, -35, 0)
	dir_light.light_color = Color(0.75, 0.85, 1.0)
	dir_light.light_energy = 0.85
	dir_light.shadow_enabled = not test_mode
	add_child(dir_light)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.1
	camera.far = 140.0
	camera.position = Vector3(0, 5.6, 12.0)
	add_child(camera)
	camera.current = true
	fp_model = Models.build_fp_blade(Color(0.35, 0.9, 1.0))
	camera.add_child(fp_model["root"])
	(fp_model["root"] as Node3D).visible = false
	if test_mode:
		get_viewport().scaling_3d_scale = 0.6

func _clear_world() -> void:
	for c in world.get_children():
		c.queue_free()
	enemies.clear()
	shadows.clear()
	projectiles.clear()
	pickups.clear()
	player = null
	boss = null
	hub_model = {}
	hub_npcs = []
	hub_fx_nodes = []
	domain_node = null
	temp_queue.clear()
	temp_shadows.clear()
	temp_ready_marked = false
	hazards.clear()
	hazard_t = 0.0
	hazard_marked = false
	ult_seq_active = false
	ult_seq_step = 0
	ult_seq_timer = 0.0
	ult_phase = 0
	ult_strike_done = false
	ult_seq_target = null
	ult_seq_points = []
	pending_skill_id = ""
	pending_skill_t = 0.0
	hub_sel_label = null
	qte_active = false
	qte_t = 0.0
	qte_dur = 0.0
	qte_target = null
	qte_kind = ""
	qte_cd = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0

func _build_arena(accent: Color, floor_col: Color, fog_col: Color, weather: String = "") -> void:
	if env_node != null and env_node.environment != null:
		env_node.environment.ambient_light_energy = 0.6
		env_node.environment.fog_density = 0.012
	if dir_light != null:
		dir_light.light_energy = 0.85
		dir_light.rotation_degrees = Vector3(-52, -35, 0)
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 15.0
	cyl.bottom_radius = 15.0
	cyl.height = 0.4
	cyl.radial_segments = 36
	floor_mesh.mesh = cyl
	var fc: Color = Color(min(1.0, floor_col.r * 1.35 + 0.02), min(1.0, floor_col.g * 1.35 + 0.02), min(1.0, floor_col.b * 1.35 + 0.02))
	floor_mesh.material_override = Models.mat_tex(fc, "ground", 0.5, 0.62, 0.15)
	floor_mesh.position = Vector3(0, -0.2, 0)
	world.add_child(floor_mesh)
	for rr in [3.6, 7.5, 11.5]:
		var ring: MeshInstance3D = MeshInstance3D.new()
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = float(rr) - 0.07
		tm.outer_radius = float(rr) + 0.07
		tm.rings = 40
		tm.ring_segments = 4
		ring.mesh = tm
		ring.material_override = Models.mat(accent, accent, 1.5, 0.3, 0.0, 0.85, true)
		ring.position = Vector3(0, 0.02, 0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(ring)
	var pillar_mat: StandardMaterial3D = Models.mat_tex(Color(0.085, 0.11, 0.16), "stone", 0.55, 0.72, 0.22)
	var glow_mat: StandardMaterial3D = Models.mat(accent, accent, 1.8, 0.3, 0.0, 0.95, true)
	for i in range(14):
		var ang: float = float(i) / 14.0 * TAU
		var px: float = cos(ang) * 15.6
		var pz: float = sin(ang) * 15.6
		if absf(px) < 3.0 and pz < -13.0:
			continue
		Models.add_box(world, Vector3(1.2, 5.0, 1.2), pillar_mat, Vector3(px, 2.5, pz))
		Models.add_box(world, Vector3(0.16, 3.6, 0.16), glow_mat, Vector3(px * 0.94, 2.4, pz * 0.94))
	var portal_node: Node3D = Node3D.new()
	portal_node.position = Vector3(0, 3.6, -14.0)
	world.add_child(portal_node)
	var ring_mesh: MeshInstance3D = Models.add_torus(portal_node, 2.5, 3.2, glow_mat, Vector3.ZERO)
	ring_mesh.rotation_degrees = Vector3(90, 0, 0)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: StandardMaterial3D = Models.mat(Color(accent.r, accent.g, accent.b, 0.28), accent, 1.2, 0.3, 0.0, 0.28, true)
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var disc: MeshInstance3D = Models.add_cyl(portal_node, 2.45, 2.45, 0.12, pm, Vector3.ZERO)
	disc.rotation_degrees = Vector3(90, 0, 0)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l1: OmniLight3D = OmniLight3D.new()
	l1.position = Vector3(0, 4.0, -11.0)
	l1.light_color = accent
	l1.light_energy = 1.4
	l1.omni_range = 16.0
	world.add_child(l1)
	if not test_mode:
		var l2: OmniLight3D = OmniLight3D.new()
		l2.position = Vector3(-9, 3.0, 6)
		l2.light_color = accent
		l2.light_energy = 0.8
		l2.omni_range = 14.0
		world.add_child(l2)
	for i in range(8):
		var ca: float = float(i) / 8.0 * TAU + 0.4
		var cr: float = 9.0 + float(i % 3) * 1.8
		var cr_mesh: MeshInstance3D = Models.add_sphere(world, 0.35 + 0.1 * float(i % 2), glow_mat, Vector3(cos(ca) * cr, 2.2 + float(i % 3) * 0.7, sin(ca) * cr))
		cr_mesh.scale = Vector3(0.7, 1.6, 0.7)
		cr_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# floor sigil: two steady accent rings at the center
	var sig: StandardMaterial3D = Models.mat(Color(accent.r, accent.g, accent.b, 0.35), accent, 0.9, 0.4, 0.0, 0.4, true)
	for sr in [2.1, 2.7]:
		var sm: MeshInstance3D = Models.add_torus(world, float(sr) - 0.05, float(sr) + 0.05, sig, Vector3(0, 0.015, 0))
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# four obelisk pylons on the diagonals
	for k in range(4):
		var ka: float = float(k) / 4.0 * TAU + PI * 0.25
		var kp: Vector3 = Vector3(cos(ka) * 6.2, 0, sin(ka) * 6.2)
		Models.add_box(world, Vector3(0.5, 1.7, 0.5), pillar_mat, kp + Vector3(0, 0.85, 0))
		Models.add_box(world, Vector3(0.16, 1.2, 0.16), glow_mat, kp + Vector3(0, 1.0, 0))
	if not test_mode:
		var p: CPUParticles3D = CPUParticles3D.new()
		p.amount = 26
		p.lifetime = 6.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(12, 3.0, 12)
		p.direction = Vector3(0, 1, 0)
		p.spread = 40.0
		p.gravity = Vector3(0, 0.25, 0)
		p.initial_velocity_min = 0.2
		p.initial_velocity_max = 0.7
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.0
		p.mesh = Fx._particle_mesh(Color(accent.r, accent.g, accent.b, 0.7), 0.14)
		p.position = Vector3(0, 2.5, 0)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(p)
		p.emitting = true
	if env_node != null and env_node.environment != null:
		env_node.environment.fog_light_color = fog_col
	_weather_spawn(weather)

func _weather_spawn(weather: String) -> void:
	if test_mode or weather == "":
		return
	var p: CPUParticles3D = CPUParticles3D.new()
	p.amount = 40
	p.lifetime = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(15, 0.4, 15)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if weather == "snow":
		p.direction = Vector3(0.2, -1, 0.1)
		p.spread = 12.0
		p.gravity = Vector3(0, -0.5, 0)
		p.initial_velocity_min = 1.4
		p.initial_velocity_max = 2.4
		p.scale_amount_min = 0.35
		p.scale_amount_max = 0.8
		p.mesh = Fx._particle_mesh(Color(0.8, 0.92, 1.0, 0.7), 0.14)
		p.position = Vector3(0, 8.0, 0)
	elif weather == "embers":
		p.amount = 36
		p.lifetime = 5.0
		p.direction = Vector3(0, 1, 0)
		p.spread = 30.0
		p.gravity = Vector3(0.3, 0.9, 0)
		p.initial_velocity_min = 0.6
		p.initial_velocity_max = 1.6
		p.scale_amount_min = 0.3
		p.scale_amount_max = 0.7
		p.mesh = Fx._particle_mesh(Color(1.0, 0.55, 0.25, 0.8), 0.12)
		p.position = Vector3(0, 1.0, 0)
	elif weather == "ash":
		p.amount = 34
		p.lifetime = 8.0
		p.direction = Vector3(0.3, -1, 0.2)
		p.spread = 16.0
		p.gravity = Vector3(0, -0.3, 0)
		p.initial_velocity_min = 0.9
		p.initial_velocity_max = 1.6
		p.scale_amount_min = 0.3
		p.scale_amount_max = 0.7
		p.mesh = Fx._particle_mesh(Color(0.8, 0.5, 0.62, 0.6), 0.12)
		p.position = Vector3(0, 8.0, 0)
	else:
		p.amount = 30
		p.lifetime = 8.0
		p.direction = Vector3(0.2, 1, 0.1)
		p.spread = 40.0
		p.gravity = Vector3(0, 0.2, 0)
		p.initial_velocity_min = 0.3
		p.initial_velocity_max = 0.9
		p.scale_amount_min = 0.3
		p.scale_amount_max = 0.8
		p.mesh = Fx._particle_mesh(Color(1.0, 0.88, 0.55, 0.6), 0.12)
		p.position = Vector3(0, 2.0, 0)
	world.add_child(p)
	p.emitting = true

func _weather_for(g: int) -> String:
	if g == 1:
		return "snow"
	if g == 2:
		return "embers"
	if g == 4:
		return "motes"
	if g == 5:
		return "ash"
	return "motes"

func _roll_curse(floor_n: int) -> void:
	if ENDLESS_CURSES.is_empty():
		return
	endless_curse = (ENDLESS_CURSES[rng.randi_range(0, ENDLESS_CURSES.size() - 1)] as Dictionary).duplicate()
	gate["curse"] = str(endless_curse.get("id", ""))
	bump_event("curse")
	print("[GATES] CURSE %s" % str(endless_curse.get("id", "")))

func endless_curse_id() -> String:
	if not endless:
		return ""
	return str(endless_curse.get("id", ""))

func _spawn_hazards() -> void:
	if test_mode:
		return
	hazard_t = 0.0
	hazard_marked = false
	var kind: String = ""
	var col: Color = Color(0.4, 0.85, 1.0)
	if selected_gate == 1:
		kind = "frost"
		col = Color(0.55, 0.85, 1.0)
	elif selected_gate == 2:
		kind = "lava"
		col = Color(1.0, 0.45, 0.2)
	if kind == "":
		return
	var spots: Array = [Vector3(-6.0, 0, -3.0), Vector3(6.5, 0, 4.0)]
	for sp in spots:
		var pos: Vector3 = sp
		var root: Node3D = Node3D.new()
		root.position = Vector3(pos.x, 0.05, pos.z)
		world.add_child(root)
		var dm: StandardMaterial3D = Models.mat(Color(col.r, col.g, col.b, 0.22), col, 0.8, 0.4, 0.0, 0.24, true)
		var disc: MeshInstance3D = Models.add_cyl(root, 2.4, 2.4, 0.05, dm, Vector3.ZERO)
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rm: StandardMaterial3D = Models.mat(col, col, 1.2, 0.3, 0.0, 0.6, true)
		var ring: MeshInstance3D = Models.add_torus(root, 2.3, 2.45, rm, Vector3.ZERO)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hazards.append({"node": root, "pos": Vector3(pos.x, 0.0, pos.z), "radius": 2.4, "kind": kind, "col": col})

func _update_hazards(delta: float) -> void:
	if hazards.is_empty() or player == null:
		return
	for h in hazards:
		var hd: Dictionary = h
		var nd: Node3D = hd["node"]
		if nd != null and is_instance_valid(nd):
			nd.rotation.y += delta * 0.35
	hazard_t -= delta
	if hazard_t > 0.0:
		return
	hazard_t = 0.85
	for h in hazards:
		var hd2: Dictionary = h
		var hp: Vector3 = hd2["pos"]
		var d: float = Vector2(player.global_position.x - hp.x, player.global_position.z - hp.z).length()
		if d <= float(hd2["radius"]):
			if str(hd2["kind"]) == "lava":
				if player.take_damage(5.0 + float(selected_gate) * 1.5, hp):
					if not hazard_marked:
						hazard_marked = true
						print("[GATES] HAZARD")
			else:
				player.chill_t = max(player.chill_t, 0.5)

func toggle_boss_rush() -> void:
	save["boss_rush"] = not bool(save.get("boss_rush", false))
	if bool(save["boss_rush"]) and bool(save.get("endless", false)):
		save["endless"] = false
		endless = false
	boss_rush = bool(save["boss_rush"])
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_menu()
		ui.toast("BOSS RUSH %s" % ("ON" if boss_rush else "OFF"), Color(1.0, 0.75, 0.5))
	print("[GATES] BOSS_RUSH_MODE %s" % ("on" if boss_rush else "off"))

func _portal_shader() -> Shader:
	if portal_shader == null:
		portal_shader = Shader.new()
		portal_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never;\nuniform vec4 tint : source_color = vec4(0.35, 0.85, 1.0, 1.0);\nuniform float t = 0.0;\nuniform float power = 1.0;\nvoid fragment() {\n\tvec2 uv = UV * 2.0 - 1.0;\n\tfloat r = length(uv);\n\tfloat ang = atan(uv.y, uv.x);\n\tfloat sw1 = sin(ang * 3.0 + r * 9.0 - t * 2.6) * 0.5 + 0.5;\n\tfloat sw2 = sin(ang * 5.0 - r * 14.0 + t * 1.9) * 0.5 + 0.5;\n\tfloat ring = smoothstep(1.0, 0.72, r) * smoothstep(0.02, 0.22, r);\n\tfloat core = smoothstep(0.38, 0.0, r);\n\tfloat a = ring * (0.28 + 0.55 * sw1 * (0.4 + 0.6 * sw2)) + core * (0.45 + 0.35 * sin(t * 3.1));\n\tALBEDO = mix(tint.rgb * 0.45, tint.rgb, sw1);\n\tEMISSION = tint.rgb * (0.55 + 1.7 * a);\n\tALPHA = clamp(a * power, 0.0, 1.0);\n}\n"
	return portal_shader

func _build_hub_world() -> void:
	_clear_world()
	_build_arena(Color(0.34, 0.86, 1.0), Color(0.035, 0.048, 0.075), Color(0.015, 0.03, 0.055))
	# cleaner hub lighting: brighter even fill, softer fog, the two lamps pulled over the plaza
	if env_node != null and env_node.environment != null:
		env_node.environment.ambient_light_energy = 0.78
		env_node.environment.fog_density = 0.007
	if dir_light != null:
		dir_light.light_energy = 1.05
		dir_light.rotation_degrees = Vector3(-56, -30, 0)
	var ols: Array = []
	for c in world.get_children():
		if c is OmniLight3D:
			ols.append(c)
	if ols.size() >= 1:
		(ols[0] as OmniLight3D).position = Vector3(0.0, 5.4, -2.8)
		(ols[0] as OmniLight3D).light_color = Color(0.55, 0.84, 1.0)
		(ols[0] as OmniLight3D).light_energy = 1.45
		(ols[0] as OmniLight3D).omni_range = 21.0
	if ols.size() >= 2:
		(ols[1] as OmniLight3D).position = Vector3(0.0, 4.4, 4.6)
		(ols[1] as OmniLight3D).light_color = Color(0.78, 0.86, 1.0)
		(ols[1] as OmniLight3D).light_energy = 0.75
		(ols[1] as OmniLight3D).omni_range = 15.0
	var stone: StandardMaterial3D = Models.mat_tex(Color(0.135, 0.16, 0.215), "stone", 0.35, 0.6, 0.22)
	var stone_d: StandardMaterial3D = Models.mat_tex(Color(0.08, 0.098, 0.135), "stone", 0.5, 0.66, 0.22)
	var cyan_glow: StandardMaterial3D = Models.mat(Color(0.42, 0.9, 1.0), Color(0.42, 0.9, 1.0), 1.8, 0.3, 0.0, 0.95, true)
	var gold_m: StandardMaterial3D = Models.mat(Color(1.0, 0.82, 0.42), Color(1.0, 0.82, 0.42), 1.2, 0.3, 0.6)
	# stone plaza disc over the arena floor
	var plaza: MeshInstance3D = MeshInstance3D.new()
	var pcyl: CylinderMesh = CylinderMesh.new()
	pcyl.top_radius = 8.4
	pcyl.bottom_radius = 8.4
	pcyl.height = 0.12
	pcyl.radial_segments = 40
	plaza.mesh = pcyl
	plaza.material_override = stone
	plaza.position = Vector3(0, 0.02, 0)
	world.add_child(plaza)
	var edge: MeshInstance3D = Models.add_torus(world, 8.35, 8.62, stone_d, Vector3(0, 0.08, 0))
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for rr in [8.0, 5.6, 3.4]:
		var rg: MeshInstance3D = Models.add_torus(world, float(rr) - 0.025, float(rr) + 0.025, cyan_glow, Vector3(0, 0.09, 0))
		rg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# columns around the plaza
	for i in range(8):
		var ang: float = float(i) / 8.0 * TAU + PI * 0.125
		var cx: float = cos(ang) * 7.6
		var cz: float = sin(ang) * 7.6
		if cz > 4.4:
			continue
		Models.add_cyl(world, 0.34, 0.4, 4.4, stone, Vector3(cx, 2.3, cz))
		Models.add_box(world, Vector3(1.0, 0.26, 1.0), stone_d, Vector3(cx, 4.6, cz))
		Models.add_box(world, Vector3(1.1, 0.2, 1.1), stone_d, Vector3(cx, 0.2, cz))
		Models.add_box(world, Vector3(0.07, 3.6, 0.07), cyan_glow, Vector3(cx * 0.985, 2.4, cz * 0.985 - 0.36))
	# central dais where the hunter stands
	var dais: MeshInstance3D = Models.add_cyl(world, 2.3, 2.5, 0.16, stone_d, Vector3(0, 0.1, 1.2))
	dais.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dr: MeshInstance3D = Models.add_torus(world, 2.2, 2.36, cyan_glow, Vector3(0, 0.2, 1.2))
	dr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var dgem: MeshInstance3D = Models.add_torus(world, 1.1, 1.2, gold_m, Vector3(0, 0.19, 1.2))
	dgem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# gate portal row along the back wall
	hub_portals = []
	hub_fx_nodes = []
	var ring_n: int = GATES.size()
	for gi in range(ring_n):
		var gc: Color = GATES[gi]["accent"]
		var px: float = 0.0
		var pz: float = -5.6
		if gi < 7:
			px = lerpf(-5.0, 5.0, float(gi) / 6.0)
			pz = -5.6
		else:
			px = lerpf(-4.4, 4.4, float(gi - 7) / float(max(ring_n - 8, 1)))
			pz = -8.7
		var ppos: Vector3 = Vector3(px, 1.75, pz)
		hub_portals.append(ppos)
		Models.add_box(world, Vector3(0.34, 3.4, 0.5), stone, Vector3(px - 1.25, 1.7, pz - 0.02))
		Models.add_box(world, Vector3(0.34, 3.4, 0.5), stone, Vector3(px + 1.25, 1.7, pz - 0.02))
		Models.add_box(world, Vector3(2.9, 0.42, 0.6), stone_d, Vector3(px, 3.55, pz - 0.02))
		Models.add_box(world, Vector3(0.2, 0.2, 0.2), gold_m, Vector3(px, 3.55, pz + 0.32))
		# 3.3: portal visuals upgrade - glow strips, frame ring, swirling shader disc, orbiting runes, embers
		var leg_g: StandardMaterial3D = Models.mat(gc, gc, 1.6, 0.3, 0.0, 0.85, true)
		for lx in [-1.0, 1.0]:
			var strip: MeshInstance3D = Models.add_box(world, Vector3(0.05, 2.5, 0.05), leg_g, Vector3(px + 1.06 * float(lx), 1.85, pz + 0.26))
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var gm: StandardMaterial3D = Models.mat(gc, gc, 1.8, 0.3, 0.0, 0.95, true)
		var gr: MeshInstance3D = Models.add_torus(world, 0.98, 1.18, gm, ppos)
		gr.rotation_degrees = Vector3(90, 0, 0)
		gr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.shader = _portal_shader()
		sm.set_shader_parameter("tint", gc)
		sm.set_shader_parameter("t", float(gi) * 0.7)
		sm.set_shader_parameter("power", 1.0)
		var gd: MeshInstance3D = Models.add_cyl(world, 1.04, 1.04, 0.05, sm, ppos)
		gd.rotation_degrees = Vector3(90, 0, 0)
		gd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pivot: Node3D = Node3D.new()
		pivot.position = ppos
		world.add_child(pivot)
		var rune_m: StandardMaterial3D = Models.mat(gc.lerp(Color(1, 1, 1), 0.4), gc, 2.4, 0.2, 0.0, 1.0, true)
		for k in range(4):
			var ra: float = float(k) / 4.0 * TAU
			var rune: MeshInstance3D = Models.add_box(pivot, Vector3(0.12, 0.22, 0.05), rune_m, Vector3(cos(ra) * 1.42, sin(ra) * 1.42, 0.06))
			rune.rotation_degrees = Vector3(0, 0, rad_to_deg(ra) + 45.0)
			rune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not test_mode:
			var motes: CPUParticles3D = CPUParticles3D.new()
			motes.amount = 8
			motes.lifetime = 2.6
			motes.preprocess = 1.2
			motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			motes.emission_box_extents = Vector3(0.75, 0.05, 0.2)
			motes.direction = Vector3(0, 1, 0)
			motes.spread = 14.0
			motes.gravity = Vector3(0, 0.5, 0)
			motes.initial_velocity_min = 0.5
			motes.initial_velocity_max = 1.3
			motes.scale_amount_min = 0.4
			motes.scale_amount_max = 1.0
			motes.mesh = Fx._particle_mesh(Color(gc.r, gc.g, gc.b, 0.8), 0.13)
			motes.position = Vector3(px, 0.45, pz + 0.3)
			motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			world.add_child(motes)
			motes.emitting = true
		# one compact rank badge centered over each arch (fits inside the 1.67 m spacing)
		var badge: Dictionary = Models.make_pill(world, str(GATES[gi]["rank"]) + " RANK", Vector3(px, 4.06, pz + 0.02), 0.0046, gc.lerp(Color(1, 1, 1), 0.35))
		hub_fx_nodes.append({"idx": gi, "ring": gr, "disc": gd, "badge": badge, "mat": sm, "pivot": pivot, "base_col": gc})
	# single selected-gate title above its arch (one label at a time, so nothing overlaps)
	hub_sel_label = Label3D.new()
	hub_sel_label.text = ""
	hub_sel_label.pixel_size = 0.0050
	hub_sel_label.font_size = 48
	hub_sel_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hub_sel_label.no_depth_test = true
	hub_sel_label.outline_size = 10
	hub_sel_label.outline_modulate = Color(0.01, 0.02, 0.04, 0.95)
	hub_sel_label.render_priority = 4
	hub_sel_label.position = Vector3(0, 4.66, -5.5)
	world.add_child(hub_sel_label)
	# banners out at the plaza corners so they frame the view instead of covering the arches
	var banner_pos: Array = [Vector3(-7.0, 0.0, -4.2), Vector3(7.0, 0.0, -4.2), Vector3(-7.0, 0.0, 2.6), Vector3(7.0, 0.0, 2.6)]
	for bi in range(banner_pos.size()):
		var bp: Vector3 = banner_pos[bi]
		var bx: float = bp.x
		var bz: float = bp.z
		Models.add_cyl(world, 0.07, 0.09, 5.6, stone_d, Vector3(bx, 2.8, bz))
		Models.add_box(world, Vector3(0.06, 0.06, 1.1), stone_d, Vector3(bx, 5.4, bz + 0.5))
		var ban: StandardMaterial3D = Models.mat_tex(Color(0.075, 0.12, 0.27), "cloth", 1.2, 0.9, 0.0, 0.35, Color(0.2, 0.42, 0.75))
		Models.add_box(world, Vector3(0.8, 2.1, 0.05), ban, Vector3(bx, 4.3, bz + 0.95))
		Models.add_box(world, Vector3(0.86, 0.08, 0.08), gold_m, Vector3(bx, 5.38, bz + 0.95))
		var em: MeshInstance3D = Models.add_torus(world, 0.16, 0.24, cyan_glow, Vector3(bx, 4.5, bz + 0.99))
		em.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# floating System screen above the portal row
	var scr: Label3D = Models.make_label(world, "SYSTEM  //  HUNTER'S PLAZA", Vector3(0, 5.7, -5.4), 0.0085, Color(0.62, 0.92, 1.0))
	scr.name = "SystemScreen"
	var scr2: Label3D = Models.make_label(world, "SYSTEM ONLINE  ·  %d GATES" % ring_n, Vector3(0, 5.25, -5.4), 0.0052, Color(0.5, 0.76, 0.95))
	scr2.name = "SystemScreen2"
	_spawn_hub_npcs()
	hub_model = Models.build_hunter()
	world.add_child(hub_model["root"])
	hub_model["root"].position = Vector3(0, 0.18, 1.2)
	hub_model["root"].rotation.y = PI
	if not fp_model.is_empty() and fp_model.has("root") and is_instance_valid(fp_model["root"]):
		(fp_model["root"] as Node3D).visible = false

func _spawn_hub_npcs() -> void:
	hub_npcs = []
	hub_near_npc = -1
	# each NPC has their own spot at the plaza edge / by a pillar, well apart from the rest
	var defs: Array = [
		{"id": "keeper", "name": "BAEK", "role": "Gate Keeper", "kind": "keeper", "pos": Vector3(-6.2, 0.0, -2.6), "ry": 1.0,
			"lines": ["The gates are stable tonight, Hunter.", "Walk to a portal and it will answer you.", "Clear the waves, fell the boss, then ARISE.", "Harder gates open as your level rises."]},
		{"id": "staff", "name": "HANA", "role": "Guild Staff", "kind": "staff", "pos": Vector3(6.2, 0.0, -2.4), "ry": -1.0,
			"lines": ["Your gear is logged. Sell what you outgrow.", "The forge makes a blade stronger for gold.", "Gold, EXP and shadows are all in your Codex."]},
		{"id": "envoy", "name": "ENVOY", "role": "Daily Quests", "kind": "envoy", "pos": Vector3(3.2, 0.0, -3.5), "ry": -0.5,
			"lines": ["Three objectives a day. Clear them all.", "The Activity Hub pays you for time away.", "Quests wait in the QUESTS panel."]},
		{"id": "hunter_a", "name": "WOO", "role": "C-Rank Hunter", "kind": "hunter_a", "pos": Vector3(-5.5, 0.0, 2.8), "ry": 0.6,
			"lines": ["Did you see the new hunter's shadow? It's huge.", "Those ice gates don't forgive slow feet.", "They say the Monarch's Trial opens at rank S."]},
		{"id": "hunter_b", "name": "CHAE", "role": "B-Rank Hunter", "kind": "hunter_b", "pos": Vector3(5.5, 0.0, 2.8), "ry": -0.6,
			"lines": ["The boss hits harder at half health. Watch for it.", "Dodge is the only thing that saves you.", "Buy a skill level before the next raid."]},
		{"id": "hunter_c", "name": "MIN", "role": "D-Rank Hunter", "kind": "hunter_c", "pos": Vector3(-3.2, 0.0, -3.5), "ry": 0.5,
			"lines": ["First gate's the goblins. Good luck out there.", "I keep dying at the boss. Any tips?", "The plaza looks better with the banners up."]}
	]
	for d0 in defs:
		var m: Dictionary = Models.build_npc(str(d0["kind"]))
		var root: Node3D = m["root"]
		world.add_child(root)
		root.position = Vector3(d0["pos"])
		root.rotation.y = float(d0["ry"])
		# name pill: hidden until the hunter is within 3 m (see _animate_hub)
		var pill: Dictionary = Models.make_pill(root, str(d0["name"]), Vector3(0, 2.16, 0), 0.0052, Color(0.9, 0.97, 1.0))
		(pill["root"] as Node3D).visible = false
		var bubble: Label3D = Models.make_label(root, "", Vector3(0, 2.62, 0), 0.0048, Color(1.0, 0.9, 0.6))
		bubble.visible = false
		var mark: MeshInstance3D = null
		if str(d0["id"]) == "envoy":
			var gm: StandardMaterial3D = Models.mat(Color(1.0, 0.84, 0.45), Color(1.0, 0.84, 0.45), 2.4, 0.3, 0.0, 1.0, true)
			mark = Models.add_box(root, Vector3(0.16, 0.16, 0.16), gm, Vector3(0, 2.4, 0))
			mark.rotation_degrees = Vector3(0, 45, 45)
		hub_npcs.append({"id": str(d0["id"]), "name": str(d0["name"]), "role": str(d0["role"]), "root": root, "model": m, "lines": d0["lines"], "pos": root.position, "ry": float(d0["ry"]), "bubble": bubble, "bubble_t": 0.0, "pill": pill, "mark": mark, "phase": float(hub_npcs.size()) * 1.7})

func _say_npc(i: int) -> void:
	if i < 0 or i >= hub_npcs.size():
		return
	for j in range(hub_npcs.size()):
		var b0: Label3D = hub_npcs[j]["bubble"]
		if b0 != null and j != i:
			b0.visible = false
	var np: Dictionary = hub_npcs[i]
	var lines: Array = np["lines"]
	var key: String = str(np["id"])
	var n: int = int(hub_say_count.get(key, 0))
	var line: String = str(lines[n % lines.size()]) if lines.size() > 0 else ""
	hub_say_count[key] = n + 1
	hub_talk_cd = 1.6
	var bubble: Label3D = np["bubble"]
	if bubble != null:
		bubble.text = line
		bubble.visible = true
	np["bubble_t"] = 4.5
	if ui != null and ui.has_method("hub_say"):
		ui.hub_say(str(np["name"]), str(np["role"]), line)
	print("[GATES] NPC_TALK %s" % key)

func set_hub_move(v: Vector2) -> void:
	hub_move = v.limit_length(1.0)

func _update_hub_walk(delta: float) -> void:
	if hub_model.is_empty() or not hub_model.has("root") or hub_portals.is_empty():
		return
	var root: Node3D = hub_model["root"]
	if hub_move.length() > 0.12:
		if not hub_walk_marked:
			hub_walk_marked = true
			print("[GATES] HUB_WALK")
		var spd: float = 3.8
		root.position.x = clamp(root.position.x + hub_move.x * spd * delta, -4.8, 4.8)
		root.position.z = clamp(root.position.z + hub_move.y * spd * delta, -7.9, 3.0)
		root.rotation.y = lerp_angle(root.rotation.y, atan2(hub_move.x, hub_move.y) + PI, clamp(12.0 * delta, 0.0, 1.0))
	var best: int = -1
	var best_d: float = 1.9
	for i in range(hub_portals.size()):
		var p: Vector3 = hub_portals[i]
		var dd: float = Vector2(root.position.x - p.x, root.position.z - p.z).length()
		if dd < best_d:
			best_d = dd
			best = i
	if best != hub_near:
		hub_near = best
		if best >= 0:
			if gate_unlocked(best):
				selected_gate = best
				save["selected_gate"] = best
				if ui != null:
					ui.refresh_menu()
				print("[GATES] PORTAL %d" % best)
			elif hub_locked_marked != best:
				hub_locked_marked = best
				if ui != null:
					ui.toast("LOCKED - %s" % gate_lock_reason(best), Color(1.0, 0.72, 0.45))
				print("[GATES] GATE_LOCKED %d" % best)
	if hub_talk_cd > 0.0:
		hub_talk_cd = max(0.0, hub_talk_cd - delta)
	var near_npc: int = -1
	var near_d: float = 2.35
	for i in range(hub_npcs.size()):
		var np_root: Node3D = hub_npcs[i]["root"]
		var d2: float = Vector2(root.position.x - np_root.position.x, root.position.z - np_root.position.z).length()
		if d2 < near_d:
			near_d = d2
			near_npc = i
	if near_npc != hub_near_npc:
		hub_near_npc = near_npc
		if near_npc >= 0 and hub_talk_cd <= 0.0:
			_say_npc(near_npc)

func show_menu() -> void:
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	hub_near = -1
	hub_move = Vector2.ZERO
	hub_locked_marked = -1
	ult_cut_t = 0.0
	ult_seq_active = false
	pending_skill_id = ""
	pending_skill_t = 0.0
	cancel_qte()
	qte_cd = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0
	hitstop_until = 0
	arise_cine_t = 0.0
	arise_cine_active = false
	_cleanup_arise_cine()
	cam_yaw = 0.0
	cam_pitch = 0.30
	activity_touch()
	_build_hub_world()
	ensure_daily()
	ensure_login_streak()
	ui.show_menu()
	SaveData.save_data(save)
	print("[GATES] MENU")

func start_gate(idx: int) -> void:
	perf_acc = 0.0
	perf_frames = 0
	perf_downgraded = false
	if state == "gate":
		return
	if not tower and idx >= 0 and idx < GATES.size() and not gate_unlocked(idx):
		idx = 0
	selected_gate = int(clamp(idx, 0, GATES.size() - 1))
	save["selected_gate"] = selected_gate
	endless = bool(save.get("endless", false))
	boss_rush = bool(save.get("boss_rush", false)) and not endless
	if challenge_mode != "":
		endless = false
		boss_rush = false
	endless_curse = {}
	if tower:
		endless = false
		boss_rush = false
		gate = (GATES[selected_gate] as Dictionary).duplicate(true)
		gate["tower"] = true
		gate["waves"] = _tower_waves(tower_cur)
		gate["reward_gold"] = 14 + tower_cur * 6
		gate["reward_xp"] = 8 + tower_cur * 4
		if tower_cur % 5 == 0:
			gate["boss"] = "%s of Floor %d" % [str(gate["boss"]), tower_cur]
		endless_floor = 0
	elif endless:
		gate = (GATES[selected_gate] as Dictionary).duplicate(true)
		gate["endless"] = true
		endless_floor = 1
		gate["waves"] = _endless_waves(endless_floor)
		_roll_curse(endless_floor)
	elif boss_rush:
		gate = (GATES[selected_gate] as Dictionary).duplicate(true)
		gate["boss_rush"] = true
		gate["waves"] = []
		endless_floor = 0
	else:
		gate = GATES[selected_gate]
		if challenge_mode != "":
			gate = (GATES[selected_gate] as Dictionary).duplicate(true)
			gate["waves"] = challenge_waves(gate)
		endless_floor = 0
	get_tree().paused = false
	_clear_world()
	state = "gate"
	_build_arena(gate["accent"], gate["floor"], gate["fog"], _weather_for(selected_gate))
	_spawn_hazards()
	player = PlayerScript.new()
	world.add_child(player)
	player.setup(self)
	player.global_position = Vector3(0, 0, 5.0)
	ui.show_hud()
	wave_idx = 0
	wave_active = false
	wave_delay = 1.0
	boss = null
	boss_spawned = false
	gate_cleared = false
	arise_pending = false
	arise_timer = 0.0
	result_pending = false
	qte_active = false
	qte_t = 0.0
	qte_target = null
	qte_kind = ""
	qte_cd = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0
	hitstop_until = 0
	cam_shake = 0.0
	domain_node = null
	domain_timer = 0.0
	skill_cds = {}
	for id in SKILL_IDS:
		skill_cds[id] = 0.0
	kill_marked = false
	attack_marked = false
	move_marked = false
	temp_queue.clear()
	temp_shadows.clear()
	temp_ready_marked = false
	prune_t = 1.0
	joy_vec = Vector2.ZERO
	combo_hits = 0
	combo_timer = 0.0
	boss_intro_t = 0.0
	ult_charge = 0.0
	ult_ready_marked = false
	run_kills = 0
	run_best_combo = 0
	run_start_ms = Time.get_ticks_msec()
	apply_player_stats(true)
	_spawn_active_shadows_at_start()
	apply_camera_mode()
	if audio != null:
		audio.play("skill", 0.7, 0.6)
	SaveData.save_data(save)
	if selected_gate == 6 and not tower:
		bump_event("trial_enter")
	if tower:
		print("[GATES] TOWER_START %d" % tower_cur)
	if challenge_mode != "":
		print("[GATES] CHALLENGE %s gate=%d mods=%d" % [challenge_mode, selected_gate, challenge_mods.size()])
	print("[GATES] GATE_START %d %s" % [selected_gate, str(gate["name"])])
	if endless:
		print("[GATES] ENDLESS %d" % endless_floor)
		if not endless_curse.is_empty():
			if ui != null:
				ui.toast("CURSE: %s - %s" % [str(endless_curse.get("name", "")), str(endless_curse.get("desc", ""))], Color(1.0, 0.6, 0.45))
	if boss_rush:
		print("[GATES] BOSS_RUSH")
	if not bool(save.get("tut_done", false)):
		tutorial_active = true
		tutorial_step = -1
		_show_tutorial()
	else:
		tutorial_active = false
		if ui != null and ui.has_method("set_tutorial"):
			ui.set_tutorial("")

func _spawn_active_shadows_at_start() -> void:
	var actives: Array = _active_shadow_records()
	if actives.is_empty() or player == null:
		return
	var offs: Array = [Vector3(-2.4, 0, 0), Vector3(2.4, 0, 0), Vector3(0, 0, -2.4)]
	for i in range(min(actives.size(), 3)):
		spawn_shadow_node(actives[i], player.global_position + offs[i], false)

func apply_player_stats(heal: bool) -> void:
	if player == null:
		return
	var st: Dictionary = derived_stats()
	player.apply_stats(float(st["max_hp"]), float(st["atk"]), float(st["crit"]), float(st["speed"]), float(st["defense"]), heal)

func item_set(it: Dictionary) -> String:
	if it == null or it.is_empty():
		return ""
	return str(RARITY_SETS[clamp(int(it.get("rarity", 0)), 0, 4)])

func active_set() -> String:
	var first: String = ""
	for slot in ["weapon", "armor", "accessory"]:
		var it: Dictionary = save["gear"].get(slot, {})
		if it == null or it.is_empty():
			return ""
		var sname: String = item_set(it)
		if first == "":
			first = sname
		elif sname != first:
			return ""
	return first

func derived_stats() -> Dictionary:
	var s: Dictionary = save
	var ghp: float = 0.0
	var gatk: float = 0.0
	var gdef: float = 0.0
	var gcrit: float = 0.0
	for slot in ["weapon", "armor", "accessory"]:
		var it: Dictionary = save["gear"].get(slot, {})
		if it != null and it.size() > 0:
			ghp += float(it.get("hp", 0.0))
			gatk += float(it.get("atk", 0.0))
			gdef += float(it.get("def", 0.0))
			gcrit += float(it.get("crit", 0.0))
	var vit: float = float(save["vit"])
	var strv: float = float(save["str"])
	var agi: float = float(save["agi"])
	var def_raw: float = vit * 1.2 + gdef
	var set_mult: float = 1.12 if active_set() != "" else 1.0
	var hp_v: float = (100.0 + vit * 12.0 + ghp) * set_mult * challenge_php()
	var atk_v: float = (14.0 + strv * 3.0 + gatk) * set_mult * challenge_patk()
	var def_v: float = def_raw / (def_raw + 60.0)
	var cdef: float = challenge_dr()
	if cdef > 0.0:
		def_v = 1.0 - (1.0 - def_v) * (1.0 - cdef)
	return {
		"max_hp": hp_v,
		"atk": atk_v,
		"crit": 0.08 + agi * 0.004 + gcrit,
		"speed": 6.3 + agi * 0.05,
		"defense": def_v,
		"power": 1.0 + float(save["int"]) * 0.03
	}

func xp_needed(lv: int) -> int:
	# 3.4: steeper curve past level 5 so the climb takes many runs
	var base: int = 60 + (lv - 1) * 40
	if lv > 5:
		var d: int = lv - 5
		base += d * d * 8 + d * 20
	return base

func add_xp(amount: int) -> int:
	var ups: int = 0
	save["xp"] = int(save["xp"]) + amount
	while int(save["xp"]) >= xp_needed(int(save["level"])):
		save["xp"] = int(save["xp"]) - xp_needed(int(save["level"]))
		save["level"] = int(save["level"]) + 1
		save["stat_points"] = int(save["stat_points"]) + 1
		ups += 1
		print("[GATES] LEVELUP %d" % int(save["level"]))
		set_event_value("level_up", int(save["level"]))
	if ups > 0:
		apply_player_stats(true)
		punch_fov(1.8)
		if audio != null:
			audio.play("levelup", 1.0, 0.72)
		if ui != null:
			ui.banner("LEVEL UP - LEVEL %d" % int(save["level"]), Color(1.0, 0.85, 0.4), 1.8)
			if ui.has_method("show_levelup"):
				ui.show_levelup(int(save["level"]))
		_check_skill_unlocks(true)
	return ups

func punch_fov(amount: float) -> void:
	if test_mode:
		return
	if not bool(settings().get("shake", true)):
		return
	fov_punch = clamp(max(fov_punch, amount), 0.0, 5.0)

func cam_relative(v: Vector2) -> Vector2:
	if state != "gate":
		return v
	var c: float = cos(cam_yaw)
	var s: float = sin(cam_yaw)
	return Vector2(c * v.x + s * v.y, -s * v.x + c * v.y)

func get_move_input() -> Vector2:
	if player == null or not player.alive:
		return Vector2.ZERO
	if boss_intro_t > 0.0 or state != "gate" or arise_cine_active:
		return Vector2.ZERO
	if joy_vec.length() < 0.08:
		var kx: float = 0.0
		var kz: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			kx -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			kx += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			kz -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			kz += 1.0
		if kx != 0.0 or kz != 0.0:
			return cam_relative(Vector2(kx, kz).normalized())
		return Vector2.ZERO
	return cam_relative(joy_vec)

func set_joy(v: Vector2) -> void:
	joy_vec = v.limit_length(1.0)

func add_camera_look(dx: float, dy: float) -> void:
	if state != "gate":
		return
	cam_yaw = wrapf(cam_yaw - dx * 0.0065, -PI, PI)
	cam_pitch = clamp(cam_pitch + dy * 0.004, 0.02, 1.0)
	if not look_marked and absf(dx) > 0.5:
		look_marked = true
		print("[GATES] CAM_LOOK")

func add_hub_rot(dx: float) -> void:
	hub_cam_yaw = wrapf(hub_cam_yaw + dx * 0.01, -PI, PI)
	if not hub_rot_marked and absf(dx) > 0.5:
		hub_rot_marked = true
		print("[GATES] HUB_ROTATE")

func hub_tap_rotate() -> void:
	hub_cam_yaw = wrapf(hub_cam_yaw + PI * 0.25, -PI, PI)
	if not hub_rot_marked:
		hub_rot_marked = true
	print("[GATES] HUB_ROTATE")

func difficulty_index() -> int:
	return int(clamp(int(save.get("difficulty", 0)), 0, DIFFICULTIES.size() - 1))

func difficulty_name() -> String:
	return str(DIFFICULTIES[difficulty_index()]["name"])

func difficulty_hp_mult() -> float:
	return float(DIFFICULTIES[difficulty_index()]["hp"]) * ng_plus_hp_mult()

func difficulty_atk_mult() -> float:
	return float(DIFFICULTIES[difficulty_index()]["atk"]) * ng_plus_atk_mult()

func difficulty_reward_mult() -> float:
	return float(DIFFICULTIES[difficulty_index()]["reward"]) * ng_plus_reward_mult()

func ng_plus() -> int:
	return int(clamp(int(save.get("ng_plus", 0)), 0, NG_PLUS_MAX))

func ng_plus_unlocked() -> bool:
	var cl: Array = save.get("clears", [])
	if cl.size() <= 5:
		return false
	return int(cl[5]) > 0

func gate_level_req(i: int) -> int:
	if i < 0 or i >= GATE_LEVEL_REQS.size():
		return 0
	return int(GATE_LEVEL_REQS[i])

func gate_unlocked(i: int) -> bool:
	if i <= 0:
		return true
	if i >= GATES.size():
		return false
	var cl: Array = save.get("clears", [])
	if i == 6:
		if cl.size() <= 5 or int(cl[5]) <= 0:
			return false
	elif i > 0 and cl.size() > i - 1 and int(cl[i - 1]) <= 0:
		return false
	return int(save["level"]) >= gate_level_req(i)

func gate_lock_reason(i: int) -> String:
	if i <= 0:
		return ""
	if i >= GATES.size():
		return ""
	var cl: Array = save.get("clears", [])
	if i == 6 and (cl.size() <= 5 or int(cl[5]) <= 0):
		return "Clear the S-rank gate to unlock the Trial."
	if i > 0 and cl.size() > i - 1 and int(cl[i - 1]) <= 0:
		return "Clear the previous gate first."
	if int(save["level"]) < gate_level_req(i):
		return "Reach level %d." % gate_level_req(i)
	return ""

func ng_plus_hp_mult() -> float:
	return 1.0 + 0.35 * float(ng_plus())

func ng_plus_atk_mult() -> float:
	return 1.0 + 0.25 * float(ng_plus())

func ng_plus_reward_mult() -> float:
	return 1.0 + 0.30 * float(ng_plus())

func cycle_ng_plus() -> void:
	if not ng_plus_unlocked():
		if ui != null:
			ui.toast("CLEAR THE S-RANK GATE TO UNLOCK NEW GAME+", Color(1.0, 0.7, 0.45))
		return
	save["ng_plus"] = (ng_plus() + 1) % (NG_PLUS_MAX + 1)
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_menu()
		if ng_plus() > 0:
			ui.toast("NEW GAME+ %d  -  ENEMIES +%d%% HP" % [ng_plus(), int(round((ng_plus_hp_mult() - 1.0) * 100.0))], Color(1.0, 0.86, 0.45))
		else:
			ui.toast("NEW GAME+ OFF", Color(0.72, 0.96, 1.0))
	print("[GATES] NG_PLUS %d" % ng_plus())

func _ch_key(kind: String) -> String:
	if kind == "daily":
		return Time.get_date_string_from_system()
	return "w%d" % int(Time.get_unix_time_from_system() / 604800.0)

func challenge_def(kind: String) -> Dictionary:
	var key: String = _ch_key(kind)
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = int(hash("%s:%s" % [kind, key]))
	var max_gate: int = GATES.size() - 1
	var gi: int = r.randi_range(0, max_gate - 1)
	if kind == "blitz":
		return {"kind": kind, "key": key, "gate": gi, "mods": [{"name": "2 MINUTE LIMIT"}]}
	if kind == "nohit":
		return {"kind": kind, "key": key, "gate": gi, "mods": [{"name": "ONE HIT FAILS"}]}
	var nmods: int = 2 if kind == "daily" else 3
	var pool: Array = CH_MODS.duplicate()
	var mods: Array = []
	for i in range(nmods):
		var k: int = r.randi_range(0, pool.size() - 1)
		mods.append(pool[k])
		pool.remove_at(k)
	return {"kind": kind, "key": key, "gate": gi, "mods": mods}

func challenge_best(kind: String) -> int:
	var c: Variant = save.get("challenge", {})
	if typeof(c) != TYPE_DICTIONARY:
		return 0
	if str((c as Dictionary).get(kind + "_key", "")) != _ch_key(kind):
		return 0
	return int((c as Dictionary).get(kind + "_best", 0))

func challenge_done(kind: String) -> bool:
	var c: Variant = save.get("challenge", {})
	if typeof(c) != TYPE_DICTIONARY:
		return false
	return str((c as Dictionary).get(kind + "_key", "")) == _ch_key(kind) and bool((c as Dictionary).get(kind + "_done", false))

func challenge_mod_val(key: String, base: float) -> float:
	var out: float = base
	for m in challenge_mods:
		if (m as Dictionary).has(key):
			out *= float(m[key])
	return out

func challenge_php() -> float:
	return challenge_mod_val("php", 1.0)

func challenge_patk() -> float:
	return challenge_mod_val("patk", 1.0)

func challenge_dr() -> float:
	return 1.0 - challenge_mod_val("def", 1.0)

func challenge_ehp() -> float:
	return challenge_mod_val("ehp", 1.0)

func challenge_eatk() -> float:
	return challenge_mod_val("eatk", 1.0)

func challenge_espd() -> float:
	return challenge_mod_val("espd", 1.0)

func challenge_cd() -> float:
	return challenge_mod_val("cd", 1.0)

func challenge_gold() -> float:
	return challenge_mod_val("gold", 1.0)

func challenge_waves(g: Dictionary) -> Array:
	var swarm: int = 0
	for m in challenge_mods:
		if (m as Dictionary).has("swarm"):
			swarm += int(m["swarm"])
	var out: Array = []
	for w in (g["waves"] as Array):
		var row: Array = [int(w[0]) + swarm]
		for i in range(1, w.size()):
			row.append(int(w[i]))
		out.append(row)
	return out

func challenge_btn_text(kind: String) -> String:
	var base: String = "DAILY CHALLENGE" if kind == "daily" else ("WEEKLY CHALLENGE" if kind == "weekly" else ("BLITZ CHALLENGE" if kind == "blitz" else "NO-HIT CHALLENGE"))
	if challenge_done(kind):
		return base + " - CLEARED"
	return base

func challenge_line(kind: String) -> String:
	var d: Dictionary = challenge_def(kind)
	var mods: Array = []
	for m in d["mods"]:
		mods.append(Lang.t(str((m as Dictionary)["name"])))
	var head: String = "DAILY" if kind == "daily" else ("WEEKLY" if kind == "weekly" else ("BLITZ" if kind == "blitz" else "NO-HIT"))
	return "%s: %s  |  %s  |  best %d%s" % [head, Lang.t(str(GATES[int(d["gate"])]["name"])), ", ".join(mods), challenge_best(kind), "  [CLEARED]" if challenge_done(kind) else ""]

func start_challenge(kind: String) -> void:
	if state != "menu":
		return
	var d: Dictionary = challenge_def(kind)
	challenge_mode = kind
	challenge_mods = (d["mods"] as Array).duplicate(true)
	challenge_failed_done = false
	nohit_broken = false
	var names: Array = []
	for m in challenge_mods:
		names.append(Lang.t(str((m as Dictionary)["name"])))
	bump_event(kind + "_challenge")
	start_gate(int(d["gate"]))
	if ui != null:
		ui.toast("%s CHALLENGE: %s - %s" % [kind.to_upper(), str(GATES[selected_gate]["name"]), ", ".join(names)], Color(1.0, 0.85, 0.45))

func _challenge_complete() -> String:
	var kind: String = challenge_mode
	if kind == "":
		return ""
	if kind == "nohit" and nohit_broken:
		_challenge_fail()
		return "NO-HIT FAILED - the hunter was hit"
	var c: Variant = save.get("challenge", {})
	if typeof(c) != TYPE_DICTIONARY:
		c = {}
	var cd: Dictionary = c
	var key: String = _ch_key(kind)
	if str(cd.get(kind + "_key", "")) != key:
		cd[kind + "_key"] = key
		cd[kind + "_best"] = 0
		cd[kind + "_done"] = false
	var secs: int = int(max(0, (Time.get_ticks_msec() - run_start_ms) / 1000))
	var score: int = run_kills * 10 + run_best_combo * 8 + max(0, 420 - secs)
	var first: bool = not bool(cd.get(kind + "_done", false))
	if score > int(cd.get(kind + "_best", 0)):
		cd[kind + "_best"] = score
	cd[kind + "_done"] = true
	save["challenge"] = cd
	var line: String = "%s CHALLENGE CLEARED  score %d  best %d" % [kind.to_upper(), score, int(cd.get(kind + "_best", 0))]
	if first:
		var bg: int = CH_DAILY_GOLD if kind == "daily" else CH_WEEKLY_GOLD
		var bx: int = CH_DAILY_XP if kind == "daily" else CH_WEEKLY_XP
		save["gold"] = int(save["gold"]) + bg
		save["total_gold_earned"] = int(save["total_gold_earned"]) + bg
		add_xp(bx)
		bump_event(kind + "_clear")
		line += "\n+%d gold  +%d EXP" % [bg, bx]
	SaveData.save_data(save)
	print("[GATES] CHALLENGE_DONE %s score=%d best=%d first=%s" % [kind, score, int(cd.get(kind + "_best", 0)), str(first)])
	return line

func _challenge_fail() -> void:
	var kind: String = challenge_mode
	if kind == "":
		return
	if challenge_failed_done:
		return
	challenge_failed_done = true
	var c: Variant = save.get("challenge", {})
	if typeof(c) != TYPE_DICTIONARY:
		c = {}
	var cd: Dictionary = c
	var key: String = _ch_key(kind)
	if str(cd.get(kind + "_key", "")) != key:
		cd[kind + "_key"] = key
		cd[kind + "_best"] = 0
		cd[kind + "_done"] = false
	var secs: int = int(max(0, (Time.get_ticks_msec() - run_start_ms) / 1000))
	var score: int = run_kills * 10 + run_best_combo * 8 + max(0, 420 - secs)
	if score > int(cd.get(kind + "_best", 0)):
		cd[kind + "_best"] = score
	save["challenge"] = cd
	SaveData.save_data(save)
	print("[GATES] CHALLENGE_FAIL %s score=%d" % [kind, score])

func shadow_evo(rec: Dictionary) -> int:
	return int(clamp(int(rec.get("evo", 0)), 0, 2))

func evolve_req_tier(rec: Dictionary) -> int:
	return 4 if shadow_evo(rec) == 0 else 7

func evolve_cost(rec: Dictionary) -> int:
	var e: int = shadow_evo(rec)
	if e >= 2:
		return 0
	return 300 if e == 0 else 700

func can_evolve(idx: int) -> bool:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return false
	var rec: Dictionary = arr[idx]
	if shadow_evo(rec) >= 2:
		return false
	if int(rec.get("tier", 1)) < evolve_req_tier(rec):
		return false
	return int(save["gold"]) >= evolve_cost(rec)

func evolve_btn_text(idx: int) -> String:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return "EVOLVE SELECTED"
	var rec: Dictionary = arr[idx]
	if shadow_evo(rec) >= 2:
		return "EVOLVED TO MAX"
	if int(rec.get("tier", 1)) < evolve_req_tier(rec):
		return "EVOLVE: TIER %d REQUIRED" % evolve_req_tier(rec)
	return "EVOLVE  (%dg)" % evolve_cost(rec)

func evolve_shadow_idx(idx: int) -> bool:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return false
	var rec: Dictionary = arr[idx]
	var e: int = shadow_evo(rec)
	if e >= 2:
		if ui != null:
			ui.toast("Fully evolved", Color(1.0, 0.85, 0.45))
		return false
	var req: int = evolve_req_tier(rec)
	if int(rec.get("tier", 1)) < req:
		if ui != null:
			ui.toast("Need tier %d to evolve" % req, Color(1.0, 0.7, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var cost: int = evolve_cost(rec)
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold to evolve" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	rec["evo"] = e + 1
	rec["atk"] = roundf(float(rec.get("atk", 10.0)) * 1.5)
	bump_event("evolve")
	if e + 1 >= 2:
		bump_event("evo_max")
	SaveData.save_data(save)
	if world != null:
		for s in shadows:
			if is_instance_valid(s) and not s.is_temp and int(s.sid) == int(rec.get("sid", -1)):
				Fx.ring_pulse(world, s.global_position, Color(1.0, 0.84, 0.45), 3.2, 0.55)
				Fx.pillar_burst(world, s.global_position, Color(1.0, 0.84, 0.45), 1.2, 5.5, 0.8)
	if ui != null:
		ui.toast("%s evolved to %s" % [str(rec.get("name", "Shadow")), "ASCENDANT" if e + 1 >= 2 else "ELITE"], Color(1.0, 0.86, 0.45))
		ui.refresh_menu()
		ui.refresh_panels()
	if audio != null:
		audio.play("levelup", 0.85, 0.85)
	print("[GATES] SHADOW_EVO %d %d" % [idx, e + 1])
	return true

func evolved_count() -> int:
	var n: int = 0
	for rec in save["shadows"]:
		if shadow_evo(rec) > 0:
			n += 1
	return n

func toggle_language() -> void:
	var cur: String = str(settings().get("lang", "en"))
	set_language("en" if cur == "ar" else "ar")

func set_language(l: String) -> void:
	var st: Dictionary = settings()
	var v: String = "ar" if str(l) == "ar" else "en"
	st["lang"] = v
	Lang.set_lang(v)
	if v == "ar":
		bump_event("lang_ar")
	SaveData.save_data(save)
	print("[GATES] LANG %s" % v)
	if ui != null:
		ui.apply_language()

func cycle_difficulty() -> void:
	var n: int = DIFFICULTIES.size()
	save["difficulty"] = (difficulty_index() + 1) % n
	bump_event("difficulty_change")
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_menu()
		ui.toast("DIFFICULTY: %s" % difficulty_name(), Color(1.0, 0.86, 0.45))
	print("[GATES] DIFFICULTY %s" % difficulty_name())

func toggle_endless() -> void:
	save["endless"] = not bool(save.get("endless", false))
	endless = bool(save["endless"])
	if endless:
		save["boss_rush"] = false
		boss_rush = false
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_menu()
		ui.toast("ENDLESS MODE %s" % ("ON" if endless else "OFF"), Color(0.72, 0.96, 1.0))
	print("[GATES] ENDLESS_MODE %s" % ("on" if endless else "off"))

func endless_scale() -> float:
	if tower:
		return 1.0 + 0.15 * float(max(tower_cur - 1, 0))
	if not endless:
		return 1.0
	return 1.0 + 0.16 * float(max(endless_floor - 1, 0))

func _tower_waves(floor_n: int) -> Array:
	var f: int = max(floor_n, 1)
	var m1: int = min(3 + int(f / 4), 8)
	var r1: int = min(1 + int(f / 8), 4)
	var m2: int = min(2 + int(f / 3), 7)
	var b1: int = min(1 + int(f / 12), 3)
	var waves: Array = [[m1, r1], [m2, r1, b1]]
	if f >= 12:
		waves.append([m1, min(r1 + 1, 4), b1, 1])
	return waves

func tower_next_milestone() -> int:
	var done: int = int(save.get("tower_claimed", 0))
	return done + TOWER_STEP

func start_tower() -> void:
	if state != "menu":
		return
	var fl: int = int(clamp(int(save.get("tower_floor", 1)), 1, TOWER_MAX))
	var tgi: int = int(clamp(int((fl - 1) / 10), 0, 4))
	if not gate_unlocked(tgi):
		if ui != null:
			ui.toast("CLEAR THE E-RANK GATE TO OPEN THE TRIAL TOWER", Color(1.0, 0.72, 0.45))
		return
	tower = true
	tower_cur = fl
	start_gate(tgi)
	if ui != null:
		ui.toast("TRIAL TOWER - FLOOR %d" % fl, Color(0.72, 0.95, 1.0))

func _finish_tower() -> void:
	if not tower:
		return
	tower = false
	bump_event("tower_run")
	SaveData.save_data(save)
	print("[GATES] TOWER_END next=%d best=%d" % [int(save.get("tower_floor", 1)), int(save.get("tower_best", 0))])

func _tower_floor_clear() -> void:
	if state != "gate" or player == null:
		return
	var floor_n: int = max(tower_cur, 1)
	var dr: float = difficulty_reward_mult()
	var gold_gain: int = int(round(float(gate["reward_gold"]) * dr))
	var xp_gain: int = int(round(float(gate["reward_xp"]) * dr))
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	ensure_daily()
	set_event_value("gold", int(save["total_gold_earned"]))
	_quest_add("gold_day", gold_gain)
	_quest_add("gate_clear", 1)
	if int(save.get("tower_best", 0)) < floor_n:
		save["tower_best"] = floor_n
	var next_floor: int = min(floor_n + 1, TOWER_MAX)
	if int(save.get("tower_floor", 1)) < next_floor:
		save["tower_floor"] = next_floor
	set_event_value("tower_floor", floor_n)
	var milestone_line: String = ""
	var claimed_m: int = int(save.get("tower_claimed", 0))
	var stage_m: int = int(floor_n / TOWER_STEP) * TOWER_STEP
	if stage_m > claimed_m:
		save["tower_claimed"] = stage_m
		var bonus_gold: int = 40 + stage_m * 8
		save["gold"] = int(save["gold"]) + bonus_gold
		save["total_gold_earned"] = int(save["total_gold_earned"]) + bonus_gold
		set_event_value("gold", int(save["total_gold_earned"]))
		milestone_line = "  +%dg MILESTONE" % bonus_gold
		if stage_m % 10 == 0:
			save["stat_points"] = int(save["stat_points"]) + 1
			milestone_line += "  +1 STAT"
		bump_event("tower_milestone")
		print("[GATES] TOWER_MILESTONE %d" % stage_m)
	var lvls: int = add_xp(xp_gain)
	if audio != null:
		audio.play("clear", 1.0 + float(floor_n) * 0.01, 0.8)
	if ui != null:
		ui.banner("TOWER FLOOR %d CLEARED%s" % [floor_n, milestone_line], Color(1.0, 0.86, 0.45), 2.0)
	print("[GATES] TOWER_FLOOR %d lvls=%d" % [floor_n, lvls])
	if floor_n >= TOWER_MAX:
		save["tower_floor"] = TOWER_MAX
		SaveData.save_data(save)
		if ui != null:
			ui.banner("TOWER CONQUERED", Color(1.0, 0.86, 0.45), 3.0)
		_to_hub_common()
		return
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for pr in projectiles:
		if is_instance_valid(pr):
			pr.queue_free()
	projectiles.clear()
	boss = null
	boss_spawned = false
	gate_cleared = false
	result_pending = false
	arise_pending = false
	boss_intro_t = 0.0
	wave_active = false
	wave_delay = 1.9
	wave_idx = 0
	tower_cur = floor_n + 1
	gate["waves"] = _tower_waves(tower_cur)
	gate["reward_gold"] = 14 + tower_cur * 6
	gate["reward_xp"] = 8 + tower_cur * 4
	if tower_cur % 5 == 0:
		gate["boss"] = "%s of Floor %d" % [str(GATES[selected_gate]["boss"]), tower_cur]
	if player != null and player.alive:
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.12)
	SaveData.save_data(save)
	print("[GATES] TOWER_NEXT %d" % tower_cur)


func _endless_waves(floor_n: int) -> Array:
	var f: int = max(floor_n, 1)
	var m1: int = 3 + f
	var r1: int = int(f / 3)
	if f % 2 == 0:
		r1 += 1
	var m2: int = 2 + f
	var r2: int = int((f + 1) / 3)
	return [[m1, r1], [m2, r2]]

func tutorial_text(step: int) -> String:
	if step == 0:
		return "Drag the left side to move"
	if step == 1:
		return "Tap ATTACK to strike - chain three hits"
	if step == 2:
		return "Tap DODGE to slip through an attack (i-frames)"
	if step == 3:
		return "Tap a skill in the bottom row when its cooldown is ready"
	return ""

func _show_tutorial() -> void:
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial(tutorial_text(tutorial_step))
	bump_event("tutorial_step")
	print("[GATES] TUTORIAL %d" % tutorial_step)

func _tutorial_update() -> void:
	if not tutorial_active or state != "gate":
		return
	var c: Dictionary = save["counters"]
	var step: int = 0
	if move_marked:
		step = 1
	if attack_marked:
		step = 2
	if attack_marked and int(c.get("dodge", 0)) > 0:
		step = 3
	if step >= 3 and int(c.get("skill_use", 0)) > 0:
		tutorial_active = false
		tutorial_step = 4
		save["tut_done"] = true
		if ui != null and ui.has_method("set_tutorial"):
			ui.set_tutorial("")
		if ui != null:
			ui.toast("Lesson complete - the gate is yours", Color(1.0, 0.86, 0.45))
		print("[GATES] TUTORIAL_DONE")
		SaveData.save_data(save)
		return
	if step != tutorial_step:
		tutorial_step = step
		_show_tutorial()

func rank_letter() -> String:
	var lv: int = int(save["level"])
	var clears: int = 0
	for c in save["clears"]:
		clears += int(c)
	var pts: int = lv * 3 + clears * 4
	if pts >= 120:
		return "S"
	if pts >= 80:
		return "A"
	if pts >= 50:
		return "B"
	if pts >= 28:
		return "C"
	if pts >= 12:
		return "D"
	return "E"

func skill_short(id: String) -> String:
	if SKILL_INFO.has(id):
		return str(SKILL_INFO[id]["short"])
	return id

func rarity_color(r: int) -> Color:
	if r <= 0:
		return Color(0.8, 0.84, 0.88)
	if r == 1:
		return Color(0.4, 0.9, 0.5)
	if r == 2:
		return Color(0.4, 0.7, 1.0)
	if r == 3:
		return Color(0.75, 0.45, 1.0)
	return Color(1.0, 0.82, 0.3)

func _roll_gear(min_rarity: int) -> Dictionary:
	var roll: float = rng.randf()
	var rarity: int = 0
	if min_rarity <= 0:
		if roll < 0.5:
			rarity = 0
		elif roll < 0.8:
			rarity = 1
		elif roll < 0.94:
			rarity = 2
		elif roll < 0.99:
			rarity = 3
		else:
			rarity = 4
	else:
		if roll < 0.55:
			rarity = min_rarity
		elif roll < 0.85:
			rarity = min_rarity + 1
		elif roll < 0.97:
			rarity = min_rarity + 2
		else:
			rarity = min_rarity + 3
	rarity = clamp(rarity, 0, 4)
	var slots: Array = ["weapon", "armor", "accessory"]
	var slot: String = str(slots[rng.randi_range(0, 2)])
	var names: Array = []
	if slot == "weapon":
		names = ["Iron Blade", "Hunter Edge", "Shadow Fang", "Moonlight Blade", "Monarch's Judgment"]
	elif slot == "armor":
		names = ["Leather Vest", "Chain Guard", "Night Armor", "Dragonhide", "Monarch's Mantle"]
	else:
		names = ["Copper Ring", "Agate Charm", "Ghost Pendant", "Star Earring", "Monarch's Seal"]
	var lvl: float = float(save["level"])
	var item: Dictionary = {"slot": slot, "rarity": rarity, "name": str(names[rarity]), "atk": 0.0, "def": 0.0, "hp": 0.0, "crit": 0.0}
	if slot == "weapon":
		item["atk"] = roundf((3.0 + lvl * 0.8) * (1.0 + float(rarity) * 0.5))
	elif slot == "armor":
		item["def"] = roundf((2.0 + lvl * 0.5) * (1.0 + float(rarity) * 0.5))
		item["hp"] = roundf((15.0 + lvl * 2.0) * (1.0 + float(rarity) * 0.4))
	else:
		item["crit"] = 0.02 + float(rarity) * 0.015
		item["atk"] = roundf(1.0 + float(rarity) * 1.5)
	return item

func _gear_score(it: Dictionary) -> float:
	return float(it.get("atk", 0.0)) * 2.0 + float(it.get("def", 0.0)) * 2.0 + float(it.get("hp", 0.0)) * 0.5 + float(it.get("crit", 0.0)) * 120.0

func _inv_add(item: Dictionary) -> void:
	if item.is_empty():
		return
	var inv: Array = save["inventory"]
	if inv.size() >= INV_MAX:
		var sold: int = (int(item.get("rarity", 0)) + 1) * 18
		save["gold"] = int(save["gold"]) + sold
		save["total_gold_earned"] = int(save["total_gold_earned"]) + sold
		bump_event("sell_gear")
		if ui != null:
			ui.toast("Bag full: sold %s (+%d gold)" % [str(item["name"]), sold], Color(0.8, 0.85, 0.9))
	else:
		inv.append(item)

func _apply_gear(item: Dictionary) -> void:
	if item.is_empty():
		return
	var slot: String = str(item.get("slot", "weapon"))
	var cur: Dictionary = save["gear"].get(slot, {})
	if cur == null:
		cur = {}
	if cur.is_empty() or _gear_score(item) > _gear_score(cur):
		if not cur.is_empty():
			_inv_add(cur)
		save["gear"][slot] = item
		bump_event("gear_equip")
		if active_set() != "":
			bump_event("set_bonus")
		if ui != null:
			ui.toast("%s equipped: %s" % [slot.to_upper(), str(item["name"])], rarity_color(int(item["rarity"])))
		print("[GATES] LOOT %s %s" % [slot, str(item["name"])])
	else:
		_inv_add(item)
		if ui != null:
			ui.toast("Stored: %s" % str(item["name"]), rarity_color(int(item["rarity"])))
	apply_player_stats(false)

func equip_inventory(i: int) -> bool:
	var inv: Array = save["inventory"]
	if i < 0 or i >= inv.size():
		return false
	var item: Dictionary = inv[i]
	var slot: String = str(item.get("slot", "weapon"))
	var cur: Dictionary = save["gear"].get(slot, {})
	inv.remove_at(i)
	save["gear"][slot] = item
	if cur != null and not cur.is_empty():
		inv.append(cur)
	bump_event("gear_equip")
	if active_set() != "":
		bump_event("set_bonus")
	apply_player_stats(false)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Equipped %s" % str(item["name"]), rarity_color(int(item["rarity"])))
		ui.refresh_menu()
	print("[GATES] EQUIP %s %s" % [slot, str(item["name"])])
	return true

func item_name(it: Dictionary) -> String:
	var plus: int = int(it.get("plus", 0))
	var base: String = Lang.t(str(it.get("name", "?")))
	if plus > 0:
		return "%s +%d" % [base, plus]
	return base

func forge_cost(it: Dictionary) -> int:
	var plus: int = int(it.get("plus", 0))
	if plus >= 5:
		return 0
	return 70 * (plus + 1) * (int(it.get("rarity", 0)) + 1)

func forge_item(it: Dictionary) -> bool:
	if it == null or it.is_empty():
		return false
	var plus: int = int(it.get("plus", 0))
	if plus >= 5:
		if ui != null:
			ui.toast("Already forged to +5", Color(1.0, 0.85, 0.45))
		return false
	var cost: int = forge_cost(it)
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold to forge" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	it["plus"] = plus + 1
	it["atk"] = roundf(float(it.get("atk", 0.0)) * 1.10)
	it["def"] = roundf(float(it.get("def", 0.0)) * 1.10)
	it["hp"] = roundf(float(it.get("hp", 0.0)) * 1.10)
	if float(it.get("crit", 0.0)) > 0.0:
		it["crit"] = float(it["crit"]) * 1.10
	bump_event("forge")
	bump_event("upgrade_any")
	apply_player_stats(false)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("%s forged to +%d" % [item_name(it), int(it["plus"])], Color(1.0, 0.86, 0.45))
		ui.refresh_menu()
		ui.refresh_panels()
	if audio != null:
		audio.play("levelup", 0.95, 0.7)
	print("[GATES] FORGE %s +%d" % [str(it.get("name", "?")), int(it["plus"])])
	return true

func sell_inventory(i: int) -> int:
	var inv: Array = save["inventory"]
	if i < 0 or i >= inv.size():
		return 0
	var item: Dictionary = inv[i]
	var sold: int = (int(item.get("rarity", 0)) + 1) * 18
	inv.remove_at(i)
	save["gold"] = int(save["gold"]) + sold
	save["total_gold_earned"] = int(save["total_gold_earned"]) + sold
	bump_event("sell_gear")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Sold %s (+%d gold)" % [str(item["name"]), sold], Color(0.8, 0.85, 0.9))
	print("[GATES] SELL %s +%d" % [str(item["name"]), sold])
	return sold

func sell_commons() -> int:
	var inv: Array = save["inventory"]
	var keep: Array = []
	var total: int = 0
	var n: int = 0
	for it in inv:
		if int(it.get("rarity", 0)) == 0:
			total += 18
			n += 1
		else:
			keep.append(it)
	if n <= 0:
		if ui != null:
			ui.toast("No common gear to sell", Color(0.8, 0.85, 0.9))
		return 0
	save["inventory"] = keep
	save["gold"] = int(save["gold"]) + total
	save["total_gold_earned"] = int(save["total_gold_earned"]) + total
	bump_event("sell_gear", n)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Sold %d common items (+%d gold)" % [n, total], Color(0.8, 0.85, 0.9))
	print("[GATES] SELL_COMMONS %d %d" % [n, total])
	return total

func _spawn_pickup(kind: String, value: int, gear_item: Dictionary, pos: Vector3) -> void:
	var pk = PickupScript.new()
	world.add_child(pk)
	pk.setup(self, kind, value, gear_item, pos)
	pickups.append(pk)

func collect_pickup(pk) -> void:
	if state != "gate" or pk == null:
		return
	if pk.kind == "xp":
		add_xp(int(pk.value))
		bump_event("xp")
		if audio != null:
			audio.play("pickup", 1.1, 0.5)
	elif pk.kind == "gold":
		save["gold"] = int(save["gold"]) + int(pk.value)
		save["total_gold_earned"] = int(save["total_gold_earned"]) + int(pk.value)
		set_event_value("gold", int(save["total_gold_earned"]))
		_quest_add("gold_day", int(pk.value))
		Fx.damage_number(world, pk.global_position + Vector3(0, 0.9, 0), "+%d GOLD" % int(pk.value), Color(1.0, 0.85, 0.35), false)
		if audio != null:
			audio.play("gold", 1.0, 0.5)
	else:
		_apply_gear(pk.gear_item)
		if audio != null:
			audio.play("pickup", 1.35, 0.6)

# ---------------- Waves & enemies ----------------

func wave_total() -> int:
	if gate.has("waves"):
		return (gate["waves"] as Array).size()
	return 0

func _spawn_wave() -> void:
	wave_active = true
	var w: Array = (gate["waves"] as Array)[wave_idx]
	var melee_n: int = int(w[0])
	var ranged_n: int = int(w[1])
	var brute_n: int = int(w[2]) if w.size() > 2 else 0
	var caster_n: int = int(w[3]) if w.size() > 3 else 0
	if endless_curse_id() == "swarm":
		melee_n += 1
	var assassin_n: int = 0
	if test_mode:
		if wave_idx == 0 and melee_n >= 1:
			assassin_n = 1
	elif not boss_rush and not endless:
		if selected_gate >= 3:
			assassin_n = 1 + int((selected_gate - 3) / 2)
	if endless and endless_floor >= 4:
		assassin_n += 1
	if challenge_mode != "":
		assassin_n += 1
	if assassin_n > 0:
		assassin_n = min(assassin_n, max(0, melee_n - 1))
		melee_n -= assassin_n
	var wraith_n: int = 0
	if test_mode:
		wraith_n = 1 if wave_idx == 1 else 0
	elif not boss_rush and not endless:
		if selected_gate >= 4:
			wraith_n = 1
		if selected_gate >= 6:
			wraith_n = 2
	if endless and endless_floor >= 6:
		wraith_n += 1
	if challenge_mode != "":
		wraith_n += 1
	# 3.4: gate knights, specters, seers and summoners join the deeper gates and the tower
	var knight_n: int = 0
	var specter_n: int = 0
	var seer_n: int = 0
	var summoner_n: int = 0
	if test_mode:
		knight_n = 1 if wave_idx == 2 else 0
	elif not boss_rush and not endless and not tower:
		if selected_gate >= 7:
			knight_n = 1
		if selected_gate >= 8:
			specter_n = 1
		if selected_gate >= 9:
			seer_n = 1
		if selected_gate >= 10:
			summoner_n = 1
		if selected_gate >= 11:
			knight_n = 2
		if selected_gate >= 12:
			specter_n = 2
	if tower:
		if tower_cur >= 4:
			knight_n = 1
		if tower_cur >= 8:
			specter_n = 1
		if tower_cur >= 12:
			seer_n = 1
		if tower_cur >= 16:
			summoner_n = 1
		if tower_cur >= 24:
			knight_n = 2
		if tower_cur >= 30:
			specter_n = 2
			seer_n = 2
	var kinds: Array = []
	for i in range(brute_n):
		kinds.append("brute")
	for i in range(knight_n):
		kinds.append("knight")
	for i in range(assassin_n):
		kinds.append("assassin")
	for i in range(specter_n):
		kinds.append("specter")
	for i in range(melee_n):
		kinds.append("melee")
	for i in range(seer_n):
		kinds.append("seer")
	for i in range(caster_n):
		kinds.append("caster")
	for i in range(ranged_n):
		kinds.append("ranged")
	for i in range(summoner_n):
		kinds.append("summoner")
	for i in range(wraith_n):
		kinds.append("wraith")
	var count: int = kinds.size()
	var offset: float = rng.randf() * TAU
	for i in range(count):
		var kind: String = str(kinds[i])
		var ang: float = offset + float(i) / float(max(count, 1)) * TAU
		var rad: float = 7.5 + rng.randf_range(0.0, 2.5)
		var elite_p: float = 0.14 + float(selected_gate) * 0.015
		if endless:
			elite_p += 0.03 * float(endless_floor - 1)
		if tower:
			elite_p += 0.012 * float(tower_cur - 1)
		if challenge_mode != "":
			elite_p += 0.04
		var is_elite: bool = false
		if i > 0 or wave_idx > 0:
			is_elite = rng.randf() < min(0.32, elite_p)
		if test_mode and wave_idx == 1 and i == count - 1:
			is_elite = true
		if kind == "assassin":
			print("[GATES] ASSASSIN")
		if kind == "wraith":
			print("[GATES] WRAITH")
		if kind == "knight":
			print("[GATES] KNIGHT")
		if kind == "specter":
			print("[GATES] SPECTER")
		if kind == "seer":
			print("[GATES] SEER")
		if kind == "summoner":
			print("[GATES] SUMMONER")
		if is_elite:
			print("[GATES] ELITE")
		_spawn_enemy(kind, Vector3(cos(ang) * rad, 0, sin(ang) * rad - 1.0), false, is_elite)
	ui.banner("WAVE %d" % (wave_idx + 1), Color(0.65, 0.95, 1.0), 1.4)
	print("[GATES] WAVE %d" % (wave_idx + 1))

func _spawn_enemy(kind: String, pos: Vector3, is_boss: bool, elite: bool = false) -> Node3D:
	if is_boss:
		kind = "boss"
		elite = false
	var e = EnemyScript.new()
	world.add_child(e)
	e.setup(self, kind, selected_gate, is_boss)
	if elite and e.has_method("make_elite"):
		e.make_elite()
		Fx.ring_pulse(world, pos, Color(1.0, 0.82, 0.32), 2.4, 0.4)
	e.global_position = Vector3(pos.x, 0.0, pos.z)
	e.rotation.y = rng.randf() * TAU
	enemies.append(e)
	if is_boss:
		boss = e
		boss_intro_t = 0.45 if test_mode else 1.7
		bump_event("boss_intro")
		ui.banner("BOSS - %s" % (Lang.t(str(gate["boss"])) if Lang.is_ar() else str(gate["boss"]).to_upper()), Color(1.0, 0.45, 0.35), 2.2)
		Fx.ring_pulse(world, pos, gate["accent"], 9.0, 0.9)
		if not test_mode:
			Fx.ring_pulse(world, pos, Color(1.0, 0.62, 0.35), 5.5, 0.55)
		if audio != null:
			audio.play("boss", 1.0, 0.9)
		print("[GATES] BOSS_INTRO")
		print("[GATES] BOSS")
	return e

func get_enemy_target(e) -> Node3D:
	var best: Node3D = null
	var best_d: float = 9999.0
	if player != null and player.alive and player.stealth_t <= 0.0:
		var d: float = e.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = player
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			var d2: float = e.global_position.distance_to(s.global_position)
			if d2 < best_d:
				best_d = d2
				best = s
	return best

func get_shadow_target(s):
	if s == null or player == null:
		return null
	var ppos: Vector3 = player.global_position
	var best = null
	var best_score: float = 9999.0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var dx: float = e.global_position.x - ppos.x
		var dz: float = e.global_position.z - ppos.z
		var dp: float = Vector2(dx, dz).length()
		# leash: the squad never chases an enemy far from the hunter
		if dp > 13.5:
			continue
		var ds: float = s.global_position.distance_to(e.global_position)
		var sc: float = ds
		if shadow_focus != null and is_instance_valid(shadow_focus) and e == shadow_focus:
			sc -= 4.0
		if e.boss:
			sc -= 1.6
		elif bool(e.get("is_elite")):
			sc -= 1.0
		if dp < 3.2:
			# guard: anything close to the hunter gets answered first
			sc -= 2.6
		var claimed: int = 0
		for o in shadows:
			if o != s and is_instance_valid(o) and o.alive and not o.rising and o.target == e:
				claimed += 1
		if claimed > 0 and not e.boss:
			sc += 1.7 * float(claimed)
		if sc < best_score:
			best_score = sc
			best = e
	return best

func shadow_slot_pos(s) -> Vector3:
	# formation slot behind the hunter (left, right, rear)
	if player == null or not is_instance_valid(player):
		return s.global_position
	var ry: float = player.rotation.y
	var fwd: Vector3 = Vector3(sin(ry), 0.0, cos(ry))
	var right: Vector3 = Vector3(cos(ry), 0.0, -sin(ry))
	var offs: Array = [Vector2(-1.9, -1.7), Vector2(1.9, -1.7), Vector2(0.0, -2.6)]
	var si: int = int(s.slot_idx)
	if si < 0:
		si = abs(si) % 3
	si = clampi(si, 0, 2)
	var o: Vector2 = offs[si]
	var sp: Vector3 = player.global_position + right * o.x + fwd * o.y
	sp.y = 0.0
	if Vector2(sp.x, sp.z).length() > 14.0:
		var n: Vector3 = Vector3(sp.x, 0.0, sp.z).normalized() * 14.0
		sp = Vector3(n.x, 0.0, n.z)
	return sp

func enemy_melee_hit(e, reach: float, atk_v: float) -> void:
	if player != null and player.alive:
		if e.global_position.distance_to(player.global_position) <= reach:
			player.take_damage(atk_v, e.global_position)
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			if e.global_position.distance_to(s.global_position) <= reach:
				s.take_damage(atk_v * 0.8, e.global_position)

func do_boss_slam(e, radius: float, dmg: float) -> void:
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.4, 0.25), radius * 1.25, 0.55)
	Fx.ground_crack(world, e.global_position, Color(1.0, 0.5, 0.3), radius * 1.05, 0.7)
	punch_fov(2.6)
	cam_shake = max(cam_shake, 0.9)
	hitstop(0.05)
	if player != null and player.alive:
		if e.global_position.distance_to(player.global_position) <= radius:
			player.take_damage(dmg, e.global_position)
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			if e.global_position.distance_to(s.global_position) <= radius:
				s.take_damage(dmg * 0.8, e.global_position)

func damage_enemy(e, dmg: float, crit: bool, from_pos: Vector3, source: String, bonus: bool) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	var final_dmg: float = dmg
	if bonus and e.fear_t > 0.0:
		final_dmg *= 1.25 + 0.05 * float(skill_level("bloodlust") - 1)
	if source == "player" or source == "skill":
		_add_ult(1.5 if crit else 0.8)
	e.take_damage(final_dmg, crit, from_pos, source)

func _add_ult(amount: float) -> void:
	if state != "gate":
		return
	ult_charge = min(ULT_MAX, ult_charge + amount)
	if ult_charge >= ULT_MAX and not ult_ready_marked:
		ult_ready_marked = true
		print("[GATES] ULT_READY")

func on_enemy_hit(e, dmg: float, crit: bool, source: String) -> void:
	if e == null or not is_instance_valid(e) or not e.model.has("height"):
		return
	var pos: Vector3 = e.global_position + Vector3(0, float(e.model["height"]) * 0.72, 0)
	if crit:
		Fx.damage_number(world, pos, "%d!" % int(round(dmg)), Color(1.0, 0.85, 0.3), true)
		bump_event("crit")
		punch_fov(0.7)
		Fx.ring_pulse(world, e.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.86, 0.4), 1.9, 0.22)
	else:
		Fx.damage_number(world, pos, str(int(round(dmg))), Color(1, 1, 1), false)
	if not test_mode:
		Fx.burst(world, e.global_position + Vector3(0, 1.0, 0), Color(0.6, 0.9, 1.0, 1.0), 5, 1.5, 4.0, 1.6, 0.3, -4.0)
		var sdir: Vector3 = Vector3(0, 1, 0)
		if player != null and is_instance_valid(player):
			sdir = e.global_position - player.global_position
		Fx.spark_burst(world, e.global_position + Vector3(0, 1.1, 0), Color(1.0, 0.86, 0.42) if crit else Color(0.7, 0.95, 1.0), sdir, 14 if crit else 7, 1.25 if crit else 0.9)
	if audio != null:
		audio.play("crit" if crit else "hit", rng.randf_range(1.08, 1.2) if crit else rng.randf_range(0.92, 1.08), 0.7)
	if state == "gate":
		combo_hits += 1
		combo_timer = 2.4
		if combo_hits > int(save.get("best_combo", 0)):
			save["best_combo"] = combo_hits
		if combo_hits > run_best_combo:
			run_best_combo = combo_hits
		set_event_value("combo_best", combo_hits)
		_quest_max("combo_best", combo_hits)
		for th in [5, 10, 25, 50, 100]:
			if combo_hits == int(th):
				print("[GATES] COMBO %d" % int(th))
				if audio != null:
					audio.play("combo", 1.0 + float(th) * 0.004, 0.8)
				if int(th) >= 25 and ui != null:
					ui.toast("COMBO x%d!" % int(th), Color(1.0, 0.88, 0.45))
					punch_fov(1.2)
	cam_shake = max(cam_shake, 0.16)
	hitstop(0.045 if crit else 0.022)

func on_enemy_died(e, source: String) -> void:
	if state != "gate":
		return
	if not e.boss:
		hitstop(0.05)
	run_kills += 1
	save["total_kills"] = int(save["total_kills"]) + 1
	bump_event("kills")
	if source == "shadow":
		bump_event("shadow_kill")
	Fx.burst(world, e.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.5, 0.2, 1.0), 14, 2.0, 6.0, 2.4, 0.55, -3.0)
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.6, 0.3), 3.0, 0.4)
	if audio != null:
		audio.play("kill", 0.6 if e.boss else rng.randf_range(0.92, 1.1), 0.75)
	if not e.boss:
		if not kill_marked:
			kill_marked = true
			print("[GATES] KILL")
		var pos: Vector3 = e.global_position
		if bool(e.get("is_elite")):
			bump_event("elite_kill")
			_spawn_pickup("gold", 18 + selected_gate * 8, {}, pos + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
			_spawn_pickup("xp", 20 + selected_gate * 8, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
			Fx.burst(world, pos + Vector3(0, 1.2, 0), Color(1.0, 0.82, 0.32, 1.0), 20, 2.2, 6.0, 2.6, 0.6, -3.0)
			print("[GATES] ELITE_KILL")
		_spawn_pickup("xp", 10 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
		if rng.randf() < 0.85:
			_spawn_pickup("gold", 4 + selected_gate * 3 + rng.randi_range(0, 4), {}, pos + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5)))
		if rng.randf() < 0.16:
			_spawn_pickup("gear", 0, _roll_gear(0), pos)
		if str(e.kind) == "brute":
			bump_event("brute_kill")
			temp_queue.append({"kind": "melee", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "caster":
			bump_event("caster_kill")
			temp_queue.append({"kind": "ranged", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "assassin":
			bump_event("assassin_kill")
			_spawn_pickup("gold", 10 + selected_gate * 5, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
			temp_queue.append({"kind": "melee", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "wraith":
			bump_event("wraith_kill")
			_spawn_pickup("gold", 14 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
		elif str(e.kind) == "knight":
			bump_event("knight_kill")
			_spawn_pickup("gold", 16 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
			temp_queue.append({"kind": "brute", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "specter":
			bump_event("specter_kill")
			_spawn_pickup("gold", 12 + selected_gate * 5, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
			temp_queue.append({"kind": "assassin", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "seer":
			bump_event("seer_kill")
			temp_queue.append({"kind": "caster", "pos": Vector3(pos.x, 0.0, pos.z)})
		elif str(e.kind) == "summoner":
			bump_event("summoner_kill")
			temp_queue.append({"kind": "ranged", "pos": Vector3(pos.x, 0.0, pos.z)})
		else:
			temp_queue.append({"kind": str(e.kind), "pos": Vector3(pos.x, 0.0, pos.z)})
		_add_ult(3.0)
		if temp_queue.size() > 6:
			temp_queue.pop_front()
		if not temp_ready_marked:
			temp_ready_marked = true
			print("[GATES] TEMP_READY")
	else:
		save["bosses"] = int(save["bosses"]) + 1
		bump_event("boss_kill")
		if str(e.boss_kind) == "emperor":
			bump_event("boss_trial")
		_add_ult(15.0)
		last_boss_name = str(e.name_str) + " Shadow"
		last_boss_gate = selected_gate
		var bpos: Vector3 = e.global_position
		_spawn_pickup("xp", 60 + selected_gate * 30, {}, bpos)
		_spawn_pickup("gold", 30 + selected_gate * 20, {}, bpos + Vector3(0.5, 0, 0.3))
		_spawn_pickup("gear", 0, _roll_gear(2), bpos + Vector3(-0.5, 0, 0.3))
		boss = null
		arise_pending = true
		arise_timer = 7.0
		arise_pos = bpos
		ui.banner("BOSS DOWN", Color(1.0, 0.85, 0.4), 1.8)
		cam_shake = 0.8
		slow_motion(0.4, 0.5)
		hitstop(0.1)
		if audio != null:
			audio.play("arise", 0.85, 0.8)
		print("[GATES] BOSS_DOWN")
		print("[GATES] ARISE_SHOWN")

# ---------------- Counter QTE ----------------

func open_counter(e, dur: float, kind: String) -> void:
	if state != "gate" or player == null or not player.alive:
		return
	if qte_active or qte_cd > 0.0:
		return
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	if not (e.boss or bool(e.get("is_elite")) or str(e.kind) == "brute"):
		return
	qte_active = true
	qte_t = max(dur, 0.2)
	qte_dur = qte_t
	qte_target = e
	qte_kind = kind
	qte_cd = 5.5
	print("[GATES] QTE_SHOW %s" % kind)

func cancel_qte() -> void:
	qte_active = false
	qte_t = 0.0
	qte_target = null
	qte_kind = ""

func on_qte_tapped() -> void:
	if not qte_active:
		return
	var e = qte_target
	cancel_qte()
	qte_cd = 6.0
	if e == null or not is_instance_valid(e) or not e.alive or player == null or not player.alive:
		return
	var bp: Vector3 = e.global_position
	var dirv: Vector3 = bp - player.global_position
	dirv.y = 0.0
	var dd: float = dirv.length()
	var fdir: Vector3 = dirv.normalized() if dd > 0.05 else player.facing()
	if not test_mode:
		Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.4, 0.85, 1.0), 0.35)
		var land: Vector3 = bp - fdir * 2.2
		if Vector2(land.x, land.z).length() > 14.0:
			var n: Vector3 = Vector3(land.x, 0.0, land.z).normalized() * 14.0
			land = Vector3(n.x, 0.0, n.z)
		player.global_position = Vector3(land.x, 0.0, land.z)
		player.rotation.y = atan2(fdir.x, fdir.z)
		Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.5, 0.9, 1.0), 0.4)
	player.attack_anim = 0.2
	player.attack_dur = 0.2
	player.attack_cd = max(player.attack_cd, 0.22)
	player.invuln = max(player.invuln, 0.55)
	player.combo_t = 0.6
	e.cancel_heavy()
	e.stun_t = 1.15
	if not test_mode:
		Fx.counter_flash(world, bp, gate.get("accent", Color(0.45, 0.86, 1.0)))
	hitstop(0.11)
	punch_fov(2.4)
	cam_shake = max(cam_shake, 0.8)
	var power: float = float(derived_stats()["power"])
	damage_enemy(e, player.atk * 2.1 * power, true, player.global_position, "counter", true)
	_add_ult(9.0)
	bump_event("qte_counter")
	if ui != null:
		ui.toast("COUNTER!", Color(0.8, 0.97, 1.0))
	if audio != null:
		audio.play("crit", 0.95, 0.95)
		audio.play("ruler", 1.2, 0.7)
	print("[GATES] QTE_HIT")

# ---------------- Player events ----------------

func combo_mult() -> float:
	return 1.0 + min(0.25, float(combo_hits) * 0.005)

func fx_footstep(pos: Vector3) -> void:
	if test_mode or world == null:
		return
	Fx.smoke_rise(world, Vector3(pos.x, 0.05, pos.z), 3)

func fx_dodge_trail(pos: Vector3, prev: Vector3 = Vector3.ZERO) -> void:
	if test_mode or world == null:
		return
	Fx.ring_pulse(world, Vector3(pos.x, 0.55, pos.z), Color(0.45, 0.85, 1.0, 0.5), 1.05, 0.2)
	if prev != Vector3.ZERO:
		Fx.dash_ribbon(world, Vector3(prev.x, 0.0, prev.z), Vector3(pos.x, 0.0, pos.z), Color(0.42, 0.86, 1.0), 0.26)

func fx_dodge_ghost(pos: Vector3, ry: float) -> void:
	if test_mode or world == null:
		return
	Fx.afterimage(world, pos, ry, Color(0.32, 0.78, 1.0), 0.3)

func fx_dodge_land(pos: Vector3) -> void:
	if test_mode or world == null:
		return
	Fx.ring_pulse(world, pos, Color(0.5, 0.88, 1.0, 0.6), 1.7, 0.22)
	Fx.smoke_rise(world, pos, 5)

func auto_face_nearest(p, reach: float) -> void:
	var best = null
	var bd: float = reach
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var dd: float = Vector2(e.global_position.x - p.global_position.x, e.global_position.z - p.global_position.z).length()
			if dd < bd:
				bd = dd
				best = e
	if best != null and is_instance_valid(best):
		var to: Vector3 = best.global_position - p.global_position
		p.rotation.y = atan2(to.x, to.z)

func on_player_attack(p) -> void:
	bump_event("attack")
	if not attack_marked:
		attack_marked = true
		print("[GATES] ATTACK")
	var power: float = float(derived_stats()["power"])
	var mult: float = 1.0
	if p.combo == 1:
		mult = 1.05
	elif p.combo == 2:
		mult = 1.5
	var is_crit: bool = rng.randf() < p.crit
	var dmg: float = p.atk * mult * power * combo_mult()
	if is_crit:
		dmg *= 1.6
	if audio != null:
		audio.play("swing", rng.randf_range(0.92, 1.1), 0.55)
	var hit_any: bool = false
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to: Vector3 = e.global_position - p.global_position
		to.y = 0.0
		var d: float = to.length()
		if d > 3.0 + (0.5 if e.boss else 0.0):
			continue
		if d > 0.1:
			var dotv: float = to.normalized().dot(p.facing())
			if dotv < -0.25:
				continue
		damage_enemy(e, dmg, is_crit, p.global_position, "player", true)
		hit_any = true
		shadow_focus = e
		shadow_focus_t = 2.6
	var ac: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	var arc_col: Color = Color(0.68, 0.95, 1.0)
	var arc_tilt: float = -0.85
	var arc_rad: float = 2.5
	var arc_deg: float = 155.0
	if p.combo == 1:
		arc_col = Color(1.0, 0.9, 0.55)
		arc_tilt = 0.12
		arc_rad = 2.7
		arc_deg = 190.0
	elif p.combo == 2:
		arc_col = ac.lerp(Color(1.0, 1.0, 1.0), 0.3)
		arc_tilt = 0.7
		arc_rad = 3.1
		arc_deg = 215.0
	Fx.slash_arc(world, p.global_position + p.facing() * 0.5, p.facing(), arc_col, arc_rad, arc_deg, 0.24, arc_tilt)
	if not test_mode:
		Fx.slash_arc(world, p.global_position + p.facing() * 0.9, p.facing(), Color(arc_col.r, arc_col.g, arc_col.b, 0.5), arc_rad * 1.16, arc_deg * 0.85, 0.3, arc_tilt * 0.6)
	if hit_any:
		cam_shake = max(cam_shake, 0.5 if p.combo == 2 else 0.35)
		hitstop(0.055 if p.combo == 2 else 0.035)
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.2, gate["accent"], 2.7 if p.combo == 2 else 2.1, 0.25)
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.5, Color(1.0, 0.88, 0.5), 1.3, 0.18)
		if p.combo == 2:
			bump_event("combo_finish")
			punch_fov(1.0)
	else:
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.3, Color(ac.r, ac.g, ac.b, 0.55), 1.5, 0.16)

func on_player_dodge(p) -> void:
	bump_event("dodge")
	Fx.ring_pulse(world, p.global_position, Color(0.5, 0.9, 1.0), 1.8, 0.25)
	if not test_mode:
		Fx.smoke_rise(world, p.global_position, 8)
		Fx.slash_arc(world, p.global_position + Vector3(0, 0.9, 0), -p.dodge_dir, Color(0.55, 0.9, 1.0, 0.8), 2.0, 90.0, 0.22, 0.0)
	if audio != null:
		audio.play("dodge", 1.0, 0.7)
	print("[GATES] DODGE")

func on_player_hit(p, dmg: float) -> void:
	if challenge_mode == "nohit" and not nohit_broken and not gate_cleared:
		nohit_broken = true
		print("[GATES] NOHIT_BROKEN")
		if ui != null:
			ui.toast("NO-HIT FAILED", Color(1.0, 0.5, 0.4))
	if not test_mode and bool(settings().get("haptics", true)):
		Input.vibrate_handheld(40)
	ui.damage_vignette()
	combo_hits = 0
	combo_timer = 0.0
	Fx.damage_number(world, p.global_position + Vector3(0, 1.9, 0), "-%d" % int(round(dmg)), Color(1.0, 0.3, 0.3), false)
	cam_shake = max(cam_shake, 0.4)
	punch_fov(1.2)
	if audio != null:
		audio.play("hurt", 1.0, 0.85)
	print("[GATES] PLAYER_HIT %d" % int(round(dmg)))

func on_player_dead() -> void:
	if not test_mode and bool(settings().get("haptics", true)):
		Input.vibrate_handheld(160)
	save["deaths"] = int(save.get("deaths", 0)) + 1
	SaveData.save_data(save)
	set_joy(Vector2.ZERO)
	combo_hits = 0
	combo_timer = 0.0
	_finish_endless()
	_finish_tower()
	_challenge_fail()
	if audio != null:
		audio.play("defeat", 1.0, 0.9)
	print("[GATES] DEFEAT")
	if ui != null:
		ui.show_defeat()

# ---------------- Skills ----------------

func skill_unlocked(id: String) -> bool:
	if test_mode:
		return true
	if not SKILL_UNLOCK_INFO.has(id):
		return true
	var u: Dictionary = SKILL_UNLOCK_INFO[id]
	var k: String = str(u.get("kind", "start"))
	var n: int = int(u.get("n", 0))
	if k == "level":
		return int(save.get("level", 1)) >= n
	if k == "clear":
		var cl: Array = save.get("clears", [])
		return cl.size() > n and int(cl[n]) > 0
	return true

func skill_unlock_text(id: String) -> String:
	if not SKILL_UNLOCK_INFO.has(id):
		return ""
	return str(SKILL_UNLOCK_INFO[id].get("text", ""))

func skill_lock_short(id: String) -> String:
	if not SKILL_UNLOCK_INFO.has(id):
		return ""
	return str(SKILL_UNLOCK_INFO[id].get("short", "LOCKED"))

func skill_unlock_list() -> Array:
	return SKILL_UNLOCK_ORDER.duplicate()

func _check_skill_unlocks(announce: bool = true) -> int:
	if typeof(save.get("skill_seen")) != TYPE_DICTIONARY:
		save["skill_seen"] = {}
	var seen: Dictionary = save["skill_seen"]
	var found: int = 0
	for id in SKILL_UNLOCK_ORDER:
		if skill_unlocked(id) and not bool(seen.get(id, false)):
			seen[id] = true
			found += 1
			if announce:
				if ui != null:
					ui.banner("NEW SKILL - %s" % str(SKILL_INFO[id]["name"]).to_upper(), Color(0.72, 0.95, 1.0), 2.2)
					ui.toast("SKILL UNLOCKED: %s" % str(SKILL_INFO[id]["name"]), Color(0.72, 0.95, 1.0))
				if audio != null:
					audio.play("levelup", 1.2, 0.75)
			print("[GATES] SKILL_UNLOCKED %s" % id)
	if found > 0:
		SaveData.save_data(save)
	return found

func skill_level(id: String) -> int:
	var d: Dictionary = save.get("skill_lv", {})
	return int(clamp(int(d.get(id, 1)), 1, SKILL_LV_MAX))

func skill_upgrade_cost(id: String) -> int:
	var lv: int = skill_level(id)
	if lv >= SKILL_LV_MAX:
		return 0
	return 120 * lv

func effective_skill_cd(id: String) -> float:
	var cdr: float = clamp(float(save["int"]) * 0.008, 0.0, 0.3)
	var lv: int = skill_level(id)
	return float(SKILL_INFO[id]["cd"]) * (1.0 - cdr) * (1.0 - 0.04 * float(lv - 1)) * challenge_cd()

func upgrade_skill(id: String) -> bool:
	if not SKILL_INFO.has(id):
		return false
	if not skill_unlocked(id):
		if ui != null:
			ui.toast("LOCKED - %s" % skill_unlock_text(id), Color(1.0, 0.72, 0.45))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var lv: int = skill_level(id)
	if lv >= SKILL_LV_MAX:
		if ui != null:
			ui.toast("%s is already max level" % str(SKILL_INFO[id]["name"]), Color(1.0, 0.85, 0.45))
		return false
	var cost: int = skill_upgrade_cost(id)
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold to upgrade" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	if typeof(save["skill_lv"]) != TYPE_DICTIONARY:
		save["skill_lv"] = {}
	save["skill_lv"][id] = lv + 1
	bump_event("upgrade_skill")
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("%s upgraded to level %d" % [str(SKILL_INFO[id]["name"]), lv + 1], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.15, 0.7)
	print("[GATES] SKILLUP %s %d" % [id, lv + 1])
	return true

func use_ultimate() -> bool:
	if state != "gate" or player == null or not player.alive:
		return false
	if ult_seq_active:
		return false
	if ult_charge < ULT_MAX:
		if ui != null:
			ui.toast("MONARCH'S WRATH: %d%%" % int(ult_charge), Color(0.82, 0.9, 1.0))
		return false
	ult_charge = 0.0
	ult_ready_marked = false
	ult_cut_t = 0.0
	ult_cut_dur = 0.0
	pending_skill_id = ""
	pending_skill_t = 0.0
	if player.cast_t > 0.0:
		player.cast_t = 0.0
	# primary target: the boss if it is up, else the nearest enemy in reach
	var tgt = null
	if boss != null and is_instance_valid(boss) and boss.alive:
		tgt = boss
	else:
		var best_d: float = 12.5
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var dd: float = e.global_position.distance_to(player.global_position)
				if dd <= best_d:
					best_d = dd
					tgt = e
	ult_seq_target = tgt
	if tgt != null and is_instance_valid(tgt):
		ult_seq_center = Vector3(tgt.global_position.x, 0.0, tgt.global_position.z)
	else:
		ult_seq_center = player.global_position + player.facing() * 2.6
		ult_seq_center.y = 0.0
	var srad: float = 2.8
	if tgt != null and is_instance_valid(tgt) and tgt.model.has("height"):
		srad = 2.5 + float(tgt.model["height"]) * 0.32
	# star / pentagram path around the target: 0-2-4-1-3, then one close pass
	var star: Array = [0, 2, 4, 1, 3]
	ult_seq_points = []
	for k in range(5):
		var ang: float = -PI * 0.5 + float(star[k]) * TAU / 5.0 - 0.3
		ult_seq_points.append(ult_seq_center + Vector3(cos(ang), 0.0, sin(ang)) * srad)
	var ang6: float = -PI * 0.5 + 0.5 * TAU / 5.0 - 0.3
	ult_seq_points.append(ult_seq_center + Vector3(cos(ang6), 0.0, sin(ang6)) * (srad * 0.7))
	ult_seq_step = 0
	ult_seq_timer = 0.0
	ult_phase = 0
	ult_fin_timer = 0.0
	ult_strike_done = false
	ult_seq_active = true
	# damage split: 6 shadow slashes + one finisher, 4.2x ATK in total
	var power: float = float(derived_stats()["power"])
	var total_dmg: float = player.atk * 4.2 * power
	ult_dmg_slash = total_dmg * 0.09
	ult_dmg_final = total_dmg * 0.46
	if player.hp < player.max_hp:
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.06)
	player.ult_lock = true
	player.ult_finish_t = 0.0
	player.ult_pose_t = 0.0
	player.invuln = max(player.invuln, 2.6)
	player.vel = Vector3.ZERO
	# opening: pentagram glyph on the floor + shadow burst
	Fx.star_glyph(world, ult_seq_center, srad * 1.08, Color(0.62, 0.3, 1.0), 1.35)
	Fx.ring_pulse(world, player.global_position, Color(0.6, 0.32, 1.0), 3.4, 0.45)
	Fx.ring_pulse(world, player.global_position, Color(0.98, 0.82, 0.4), 2.0, 0.35)
	Fx.burst(world, player.global_position + Vector3(0.0, 1.0, 0.0), Color(0.6, 0.3, 1.0, 1.0), 26, 2.0, 6.0, 2.2, 0.7, 1.5)
	if not test_mode:
		Fx.smoke_rise(world, player.global_position, 16)
	punch_fov(2.2)
	cam_shake = max(cam_shake, 0.55)
	if audio != null:
		audio.play("domain", 0.9, 1.0)
		audio.play("ruler", 0.8, 0.9)
	if ui != null:
		ui.banner("MONARCH'S WRATH", Color(1.0, 0.86, 0.45), 1.5)
	_ult_blink(0)
	ult_seq_step = 1
	bump_event("ult_use")
	print("[GATES] ULT_SEQ %d" % ult_seq_points.size())
	return true

func _ult_blink(idx: int) -> void:
	if player == null or not is_instance_valid(player) or idx < 0 or idx >= ult_seq_points.size():
		return
	var pt: Vector3 = ult_seq_points[idx]
	var prev: Vector3 = player.global_position
	var prev_ry: float = player.rotation.y
	var tgt = ult_seq_target
	var look_p: Vector3 = ult_seq_center
	if tgt != null and is_instance_valid(tgt) and tgt.alive:
		look_p = tgt.global_position
	# shadow afterimage left where the hunter just stood
	if not test_mode:
		Fx.afterimage(world, prev, prev_ry, Color(0.62, 0.34, 1.0), 0.5)
	player.global_position = Vector3(pt.x, 0.0, pt.z)
	var dir: Vector3 = look_p - player.global_position
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = Vector3(sin(prev_ry), 0.0, cos(prev_ry))
	dir = dir.normalized()
	player.rotation.y = atan2(dir.x, dir.z)
	# swing pose
	player.attack_cd = 0.12
	player.attack_anim = 0.17
	player.attack_dur = 0.17
	player.attack_style = idx % 3
	player.combo_t = 0.5
	if not test_mode:
		Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.66, 0.38, 1.0), 0.62)
	var arc_col: Color = Color(0.74, 0.45, 1.0)
	if idx % 3 == 1:
		arc_col = Color(0.95, 0.82, 0.55)
	elif idx % 3 == 2:
		arc_col = Color(0.85, 0.7, 1.0)
	Fx.slash_arc(world, player.global_position + dir * 0.5, dir, arc_col, 2.6, 175.0, 0.2, -0.4 + 0.4 * float(idx % 2))
	if not test_mode:
		Fx.ring_pulse(world, player.global_position, Color(0.6, 0.32, 1.0), 1.9, 0.22)
		Fx.spark_burst(world, look_p + Vector3(0.0, 1.1, 0.0), arc_col, dir, 10, 1.0)
		Fx.burst(world, look_p + Vector3(0.0, 1.1, 0.0), Color(0.66, 0.36, 1.0, 1.0), 8, 1.5, 5.0, 1.8, 0.4, -2.0)
	cam_shake = max(cam_shake, 0.22)
	punch_fov(0.6)
	if audio != null:
		audio.play("swing", 0.95 + 0.04 * float(idx), 0.7)
	# damage on every swing; the popup number comes from on_enemy_hit
	if tgt != null and is_instance_valid(tgt) and tgt.alive:
		damage_enemy(tgt, ult_dmg_slash, false, player.global_position, "ult", false)
	print("[GATES] ULT_SLASH %d" % (idx + 1))

func _ult_seq_tick(delta: float) -> void:
	if player == null or not is_instance_valid(player) or not player.alive or state != "gate":
		_end_ult_seq()
		return
	var tgt = ult_seq_target
	if tgt != null and is_instance_valid(tgt) and tgt.alive:
		ult_seq_center = Vector3(tgt.global_position.x, 0.0, tgt.global_position.z)
	ult_seq_timer += delta
	if ult_phase == 0:
		var slash_n: int = ult_seq_points.size()
		if ult_seq_step < slash_n:
			if ult_seq_timer >= float(ult_seq_step) * ULT_SLASH_GAP:
				_ult_blink(ult_seq_step)
				ult_seq_step += 1
		else:
			ult_phase = 1
			ult_fin_timer = 0.0
			ult_strike_done = false
			var fdir: Vector3 = ult_seq_center - player.global_position
			fdir.y = 0.0
			if fdir.length() < 0.05:
				fdir = player.facing()
			fdir = fdir.normalized()
			var fpos: Vector3 = ult_seq_center - fdir * 1.7
			if not test_mode:
				Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.62, 0.34, 1.0), 0.55)
			player.global_position = Vector3(fpos.x, 0.0, fpos.z)
			player.rotation.y = atan2(fdir.x, fdir.z)
			player.attack_anim = 0.0
			player.attack_cd = 0.6
			player.ult_finish_t = player.ult_finish_dur
			Fx.ring_pulse(world, ult_seq_center, Color(0.62, 0.3, 1.0), 5.2, 0.5)
			if audio != null:
				audio.play("ruler", 0.7, 0.8)
			print("[GATES] ULT_FINISHER")
		return
	if ult_phase == 1:
		ult_fin_timer += delta
		var strike_at: float = player.ult_finish_dur * 0.42
		if not ult_strike_done and ult_fin_timer >= strike_at:
			ult_strike_done = true
			_ult_finisher_hit()
		if ult_fin_timer >= player.ult_finish_dur + 0.18:
			_end_ult_seq()

func _ult_finisher_hit() -> void:
	if player == null or not is_instance_valid(player):
		return
	var c: Vector3 = ult_seq_center
	var fdir: Vector3 = player.facing()
	if not test_mode:
		slow_motion(0.32, 0.42)
	hitstop(0.07)
	punch_fov(3.2)
	cam_shake = max(cam_shake, 1.15)
	Fx.ground_crack(world, c, Color(0.62, 0.3, 1.0), 6.4, 1.05)
	Fx.ring_pulse(world, c, Color(0.62, 0.3, 1.0), 8.6, 0.8)
	Fx.ring_pulse(world, c, Color(0.9, 0.78, 1.0), 5.6, 0.55)
	Fx.ring_pulse(world, c, Color(1.0, 0.84, 0.42), 3.4, 0.45)
	Fx.pillar_burst(world, c, Color(0.66, 0.36, 1.0), 2.4, 12.5, 1.0)
	Fx.burst(world, c + Vector3(0.0, 1.0, 0.0), Color(0.62, 0.3, 1.0, 1.0), 44, 3.0, 9.0, 2.6, 0.95, 1.5)
	Fx.burst(world, c + Vector3(0.0, 0.7, 0.0), Color(1.0, 0.84, 0.42, 1.0), 24, 2.2, 6.5, 2.2, 0.85, 3.0)
	Fx.slash_arc(world, c, fdir, Color(0.92, 0.8, 1.0), 4.4, 230.0, 0.35, -0.2)
	if not test_mode:
		Fx.smoke_rise(world, c, 26)
		Fx.smoke_rise(world, c + Vector3(1.6, 0.0, 0.0), 16)
		Fx.smoke_rise(world, c + Vector3(-1.6, 0.0, 0.0), 16)
	if audio != null:
		audio.play("slam", 0.95, 1.0)
		audio.play("domain", 0.8, 0.9)
	var tgt = ult_seq_target
	var hit_n: int = 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var dd: float = Vector2(e.global_position.x - c.x, e.global_position.z - c.z).length()
			if e == tgt:
				e.apply_slow(2.4)
				damage_enemy(e, ult_dmg_final, true, c, "ult", false)
				hit_n += 1
			elif dd <= 6.0:
				e.apply_slow(1.6)
				damage_enemy(e, ult_dmg_final * 0.5, false, c, "ult", false)
				hit_n += 1
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			s.issue_command(get_shadow_target(s), 6.0, 1.5)
	print("[GATES] ULT %d" % hit_n)

func _end_ult_seq() -> void:
	ult_seq_active = false
	ult_phase = 2
	if player != null and is_instance_valid(player):
		player.ult_lock = false

func use_skill(id: String) -> void:
	if state != "gate" or player == null or not player.alive:
		return
	if not SKILL_INFO.has(id):
		return
	if not skill_unlocked(id):
		if ui != null:
			ui.toast("LOCKED - %s" % skill_unlock_text(id), Color(1.0, 0.72, 0.45))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		print("[GATES] SKILL_LOCKED %s" % id)
		return
	if ult_seq_active or pending_skill_id != "":
		return
	if float(skill_cds.get(id, 0.0)) > 0.0:
		return
	skill_cds[id] = effective_skill_cd(id)
	bump_event("skill_use")
	var acc: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	player.cast_t = 0.26
	player.cast_dur = 0.26
	player.cast_style = id
	pending_skill_id = id
	pending_skill_t = 0.26
	Fx.cast_windup(world, player.global_position, acc, 2.4, 0.24)
	if audio != null:
		audio.play("dash", 1.3, 0.3)
	print("[GATES] SKILL_CAST %s" % id)

func _apply_skill(id: String) -> void:
	if state != "gate" or player == null or not is_instance_valid(player) or not player.alive:
		return
	if not SKILL_INFO.has(id):
		return
	var lv: int = skill_level(id)
	var power: float = float(derived_stats()["power"])
	var ip: float = float(save["int"])
	if id == "ruler":
		cam_shake = 0.4
		punch_fov(1.6)
		var rad: float = 11.0 + float(lv - 1) * 1.0
		Fx.ring_pulse(world, player.global_position, Color(0.4, 0.85, 1.0), rad, 0.5)
		Fx.ring_pulse(world, player.global_position, Color(0.75, 0.95, 1.0), rad * 0.62, 0.4)
		Fx.ground_crack(world, player.global_position, Color(0.4, 0.85, 1.0), rad * 0.55, 0.6)
		if audio != null:
			audio.play("ruler", 1.0, 0.85)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var to: Vector3 = player.global_position - e.global_position
				to.y = 0.0
				var d: float = to.length()
				if d < rad and d > 0.5:
					e.knock += to.normalized() * 16.0
					damage_enemy(e, (18.0 + ip * 1.5 + float(lv - 1) * 7.0) * power, false, player.global_position, "skill", true)
		print("[GATES] SKILL ruler")
	elif id == "stealth":
		var sdur: float = 4.0 + 0.8 * float(lv - 1)
		player.start_stealth(sdur)
		Fx.smoke_rise(world, player.global_position, 14)
		Fx.ring_pulse(world, player.global_position, Color(0.6, 0.9, 1.0), 2.6, 0.45)
		if audio != null:
			audio.play("stealth", 1.0, 0.8)
		print("[GATES] SKILL stealth")
	elif id == "dash":
		var dir: Vector3 = player.facing()
		var from: Vector3 = player.global_position
		var dd: float = 6.5 + 0.5 * float(lv - 1)
		var to_pos: Vector3 = from + dir * dd
		if Vector2(to_pos.x, to_pos.z).length() > 14.0:
			var n: Vector3 = Vector3(to_pos.x, 0, to_pos.z).normalized() * 14.0
			to_pos = Vector3(n.x, 0, n.z)
		player.global_position = Vector3(to_pos.x, 0.0, to_pos.z)
		player.invuln = max(player.invuln, 0.55)
		if not test_mode:
			for k in range(3):
				var fp: Vector3 = from.lerp(Vector3(to_pos.x, 0.0, to_pos.z), float(k + 1) / 4.0)
				Fx.afterimage(world, fp, player.rotation.y, Color(0.35, 0.8, 1.0), 0.34)
			Fx.dash_ribbon(world, from, Vector3(to_pos.x, 0.0, to_pos.z), Color(0.45, 0.9, 1.0), 0.34)
		if audio != null:
			audio.play("dash", 1.0, 0.8)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var rel: Vector3 = e.global_position - from
				rel.y = 0.0
				var along: float = rel.dot(dir)
				var perp: float = (rel - dir * along).length()
				if along > -1.0 and along < dd + 1.0 and perp < 2.2:
					damage_enemy(e, player.atk * (0.8 + 0.2 * float(lv - 1)) * power, false, from, "skill", true)
		Fx.ring_pulse(world, from, Color(0.4, 0.9, 1.0), 2.4, 0.3)
		Fx.ring_pulse(world, player.global_position, Color(0.4, 0.9, 1.0), 2.4, 0.3)
		Fx.slash_arc(world, from + dir * 2.2, dir, Color(0.55, 0.95, 1.0), 3.0, 55.0, 0.26, 0.0)
		Fx.slash_arc(world, player.global_position - dir * 0.4, dir, Color(0.8, 0.97, 1.0), 2.2, 90.0, 0.22, -0.4)
		punch_fov(0.9)
		print("[GATES] SKILL dash")
	elif id == "bloodlust":
		player.bloodlust_t = 6.0 + 1.0 * float(lv - 1)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				e.apply_fear(6.0 + 1.0 * float(lv - 1))
		Fx.ring_pulse(world, player.global_position, Color(1.0, 0.2, 0.25), 8.0, 0.5)
		Fx.ground_crack(world, player.global_position, Color(1.0, 0.25, 0.3), 3.4, 0.6)
		punch_fov(1.4)
		if audio != null:
			audio.play("bloodlust", 1.0, 0.85)
		print("[GATES] SKILL bloodlust")
	elif id == "rush":
		var base_dir: Vector3 = player.facing()
		var cnt: int = mini(6 + (lv - 1), 10)
		for i in range(cnt):
			var ang: float = (float(i) - float(cnt - 1) * 0.5) * 0.15
			var d2: Vector3 = base_dir.rotated(Vector3.UP, ang)
			spawn_player_projectile(player.global_position + Vector3(0, 1.1, 0) + d2 * 0.8, d2 * 24.0, player.atk * (0.7 + 0.08 * float(lv - 1)) * power, d2)
		if audio != null:
			audio.play("rush", 1.0, 0.8)
		print("[GATES] SKILL rush")
	elif id == "domain":
		if domain_node != null and is_instance_valid(domain_node):
			domain_node.queue_free()
		domain_radius = 7.0 + 0.7 * float(lv - 1)
		domain_node = _make_domain_visual(domain_radius)
		Fx.pillar_burst(world, player.global_position, Color(0.65, 0.42, 1.0), domain_radius * 0.55, 9.0, 0.9)
		Fx.ground_crack(world, player.global_position, Color(0.65, 0.42, 1.0), domain_radius * 0.8, 0.9)
		punch_fov(2.2)
		domain_timer = 6.0 + 0.8 * float(lv - 1)
		domain_tick = 0.0
		if audio != null:
			audio.play("domain", 1.0, 0.85)
		print("[GATES] SKILL domain")
	elif id == "command":
		var cmd_dur: float = 8.0 + 0.8 * float(lv - 1)
		var cmd_mult: float = 1.30 + 0.07 * float(lv - 1)
		var acc_c: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
		Fx.ring_pulse(world, player.global_position, Color(0.55, 0.92, 1.0), 6.2, 0.5)
		Fx.ring_pulse(world, player.global_position, acc_c, 3.6, 0.4)
		Fx.ground_crack(world, player.global_position, acc_c, 3.0, 0.6)
		punch_fov(1.5)
		cam_shake = max(cam_shake, 0.35)
		if ui != null:
			ui.banner("SHADOWS, STRIKE", Color(0.6, 0.95, 1.0), 1.1)
		if audio != null:
			audio.play("ruler", 1.15, 0.8)
		var commanded: int = 0
		for s in shadows:
			if is_instance_valid(s) and s.alive and not s.rising:
				s.issue_command(get_shadow_target(s), cmd_dur, cmd_mult)
				commanded += 1
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				if e.global_position.distance_to(player.global_position) < 5.6:
					e.apply_slow(0.8)
					damage_enemy(e, (10.0 + ip * 0.8 + float(lv - 1) * 4.0) * power, false, player.global_position, "skill", true)
		print("[GATES] COMMAND %d" % commanded)
		print("[GATES] SKILL command")
	bump_event("skill_" + id)

func _make_domain_visual(rad: float = 7.0) -> Node3D:
	var root: Node3D = Node3D.new()
	world.add_child(root)
	root.global_position = Vector3(player.global_position.x, 0.08, player.global_position.z)
	var m: StandardMaterial3D = Models.mat(Color(0.25, 0.1, 0.42, 0.32), Color(0.55, 0.3, 0.95), 1.4, 0.4, 0.0, 0.32, true)
	var disc: MeshInstance3D = Models.add_cyl(root, rad, rad, 0.08, m, Vector3.ZERO)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rm: StandardMaterial3D = Models.mat(Color(0.65, 0.4, 1.0), Color(0.65, 0.4, 1.0), 2.0, 0.3, 0.0, 0.9, true)
	var ring: MeshInstance3D = Models.add_torus(root, rad - 0.2, rad + 0.1, rm, Vector3.ZERO)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root

func _domain_pulse() -> void:
	if player == null:
		return
	Fx.ring_pulse(world, player.global_position, Color(0.7, 0.4, 1.0), domain_radius, 0.45)
	var dmg: float = (20.0 + 6.0 * float(skill_level("domain") - 1)) * float(derived_stats()["power"])
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			if e.global_position.distance_to(player.global_position) < domain_radius + 0.2:
				e.apply_slow(0.8)
				damage_enemy(e, dmg, false, player.global_position, "skill", true)

# ---------------- Shadows ----------------

func _active_shadow_records() -> Array:
	var out: Array = []
	for rec in save["shadows"]:
		if int(rec.get("active", 0)) == 1:
			out.append(rec)
	return out

func squad_bonus() -> float:
	return 1.0 + 0.08 * float(int(save.get("squad_lv", 0)))

func spawn_shadow_node(rec: Dictionary, pos: Vector3, rising: bool) -> void:
	var sh = ShadowScript.new()
	world.add_child(sh)
	sh.setup(self, int(rec.get("tier", 1)), float(rec.get("atk", 12.0)) * squad_bonus(), str(rec.get("name", "Shadow Soldier")), "shadow", int(clamp(int(rec.get("gate", 0)), 0, 5)), shadow_evo(rec))
	sh.sid = int(rec.get("sid", 0))
	var used: Array = []
	for o in shadows:
		if is_instance_valid(o) and not o.is_temp and o.alive and not o.rising:
			used.append(int(o.slot_idx))
	var slot_i: int = 0
	for k in range(3):
		if not used.has(k):
			slot_i = k
			break
	sh.slot_idx = slot_i
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	if not rising:
		sh.rising = false
		sh.rise_t = 0.0
		sh.model["root"].position.y = 0.0
	shadows.append(sh)

func _normalize_shadows() -> void:
	var arr: Array = save["shadows"]
	var actives: Array = []
	for i in range(arr.size()):
		if int(arr[i].get("active", 0)) == 1:
			actives.append(i)
	if actives.size() > 3:
		actives.sort_custom(func(a, b): return float(arr[a]["atk"]) < float(arr[b]["atk"]))
		while actives.size() > 3:
			var idx: int = int(actives.pop_front())
			if idx >= 0 and idx < arr.size():
				arr[idx]["active"] = 0

func _extract_shadow_at(pos: Vector3) -> void:
	var tier: int = 1 + selected_gate
	var atk_v: float = 14.0 + float(selected_gate) * 6.0 + float(save["level"]) * 1.2
	sid_counter = int(Time.get_ticks_msec() % 100000) + sid_counter
	var rec: Dictionary = {"sid": sid_counter, "name": last_boss_name, "tier": tier, "atk": atk_v, "gate": selected_gate, "active": 1}
	var arr: Array = save["shadows"]
	arr.append(rec)
	_normalize_shadows()
	SaveData.save_data(save)
	# remove any shadow nodes no longer active
	var active_ids: Array = []
	for a in _active_shadow_records():
		active_ids.append(int(a.get("sid", 0)))
	for s in shadows:
		if is_instance_valid(s) and not s.is_temp:
			if not active_ids.has(int(s.sid)):
				Fx.smoke_rise(world, s.global_position, 12)
				s.queue_free()
	# new soldier rises where the boss fell
	var still_active: bool = false
	for a in _active_shadow_records():
		if int(a.get("sid", 0)) == int(rec["sid"]):
			still_active = true
	if still_active:
		spawn_shadow_node(rec, pos, true)
		Fx.smoke_rise(world, pos, 26)

func on_shadow_ready(s) -> void:
	print("[GATES] SHADOW_READY")

func on_shadow_died(s) -> void:
	Fx.smoke_rise(world, s.global_position, 12)
	print("[GATES] SHADOW_DOWN")

func shadow_hit(s, e, atk_v: float) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	var evo: int = int(s.evo) if s != null else 0
	var mult: float = (1.0 + 0.4 * float(evo)) * (1.0 + float(save["int"]) * 0.02)
	damage_enemy(e, atk_v * mult, false, s.global_position, "shadow", true)
	if evo >= 2:
		var epos: Vector3 = e.global_position
		var near: Array = []
		for o in enemies:
			if is_instance_valid(o) and o.alive and o != e:
				if o.global_position.distance_to(epos) <= 2.9:
					near.append(o)
		for o in near:
			damage_enemy(o, atk_v * 0.45 * (1.0 + float(save["int"]) * 0.02), false, s.global_position, "shadow", true)

func shadow_leap_fx(s) -> void:
	if s == null or not is_instance_valid(s):
		return
	var acc: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	Fx.smoke_rise(world, s.global_position, 6)
	Fx.ring_pulse(world, s.global_position, acc, 1.7, 0.28)
	print("[GATES] SHADOW_LEAP")

func shadow_leap_land(s, target) -> void:
	if s == null or not is_instance_valid(s):
		return
	var acc: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	Fx.ground_crack(world, s.global_position, acc, 2.2, 0.5)
	Fx.slash_arc(world, s.global_position + Vector3(0, 1.0, 0), s.facing_vec(), Color(0.62, 0.95, 1.0), 2.2, 130.0, 0.24, 0.0)
	var dmg: float = s.atk * s.atk_mult * 0.6 * (1.0 + float(save["int"]) * 0.02)
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var d2: float = Vector2(e.global_position.x - s.global_position.x, e.global_position.z - s.global_position.z).length()
			if d2 < 2.6:
				damage_enemy(e, dmg, false, s.global_position, "shadow", true)

func upgrade_shadow_idx(idx: int) -> bool:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return false
	var rec: Dictionary = arr[idx]
	var cost: int = 100 * int(rec.get("tier", 1))
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold to upgrade" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	rec["tier"] = int(rec.get("tier", 1)) + 1
	rec["atk"] = float(rec.get("atk", 10.0)) + 6.0
	bump_event("upgrade_shadow")
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("%s upgraded to tier %d" % [str(rec.get("name", "Shadow")), int(rec["tier"])], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.1, 0.7)
	print("[GATES] SHADOWUP %d %d" % [idx, int(rec["tier"])])
	return true

func upgrade_shadow() -> bool:
	var arr: Array = save["shadows"]
	if arr.is_empty():
		return false
	var best: int = 0
	var best_atk: float = -1.0
	for i in range(arr.size()):
		if int(arr[i].get("active", 0)) == 1 and float(arr[i].get("atk", 0.0)) > best_atk:
			best_atk = float(arr[i].get("atk", 0.0))
			best = i
	if best_atk < 0.0:
		for i in range(arr.size()):
			if float(arr[i].get("atk", 0.0)) > best_atk:
				best_atk = float(arr[i].get("atk", 0.0))
				best = i
	return upgrade_shadow_idx(best)

func toggle_shadow_active(idx: int) -> bool:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return false
	var rec: Dictionary = arr[idx]
	if int(rec.get("active", 0)) == 1:
		rec["active"] = 0
		bump_event("shadow_toggle")
		SaveData.save_data(save)
		print("[GATES] SHADOW_REST %d" % idx)
		return true
	var act: int = 0
	for r in arr:
		if int(r.get("active", 0)) == 1:
			act += 1
	if act >= 3:
		if ui != null:
			ui.toast("3 shadows active - rest one first", Color(1.0, 0.7, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	rec["active"] = 1
	bump_event("shadow_toggle")
	SaveData.save_data(save)
	print("[GATES] SHADOW_ACTIVE %d" % idx)
	return true

func upgrade_squad() -> bool:
	var lv: int = int(save.get("squad_lv", 0))
	if lv >= 10:
		if ui != null:
			ui.toast("Squad command is maxed", Color(1.0, 0.85, 0.45))
		return false
	var cost: int = 150 * (lv + 1)
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold for squad command" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	save["squad_lv"] = lv + 1
	bump_event("squad_upgrade")
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Squad command level %d: shadows +%d%% ATK" % [lv + 1, int(round((1.0 + 0.08 * float(lv + 1)) * 100.0 - 100.0))], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.2, 0.7)
	print("[GATES] SQUAD lv%d" % (lv + 1))
	return true

func on_boss_phase(e, phase_n: int) -> void:
	if e == null or not is_instance_valid(e):
		return
	if phase_n >= 3:
		Fx.ring_pulse(world, e.global_position, Color(1.0, 0.3, 0.25), 9.0, 0.8)
		Fx.ground_crack(world, e.global_position, Color(1.0, 0.35, 0.25), 5.4, 0.9)
		Fx.pillar_burst(world, e.global_position, Color(1.0, 0.45, 0.3), 3.0, 12.0, 1.0)
		punch_fov(2.6)
		cam_shake = max(cam_shake, 0.9)
		bump_event("boss_phase3")
		if ui != null:
			ui.banner("FINAL STAND", Color(1.0, 0.42, 0.3), 1.8)
		if audio != null:
			audio.play("boss", 1.05, 0.9)
		print("[GATES] BOSS_PHASE3")

func on_boss_enrage(e) -> void:
	if e == null or not is_instance_valid(e):
		return
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.45, 0.3), 7.0, 0.7)
	Fx.ground_crack(world, e.global_position, Color(1.0, 0.45, 0.3), 4.2, 0.8)
	Fx.smoke_rise(world, e.global_position, 16)
	punch_fov(2.0)
	cam_shake = max(cam_shake, 0.65)
	bump_event("boss_enrage")
	if ui != null:
		ui.banner("BOSS ENRAGED", Color(1.0, 0.45, 0.35), 1.6)
	if audio != null:
		audio.play("boss", 1.15, 0.85)
	print("[GATES] BOSS_PHASE2")

# ---------------- Projectiles ----------------

func spawn_enemy_projectile(pos: Vector3, vel: Vector3, atk_v: float, owner_node) -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	var col: Color = Color(0.4, 0.8, 1.0)
	if gate.has("accent"):
		col = gate["accent"]
	p.setup(self, "enemy", atk_v, vel, col, owner_node)
	p.global_position = pos
	projectiles.append(p)

func spawn_player_projectile(pos: Vector3, vel: Vector3, dmg: float, dir: Vector3) -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	p.setup(self, "player", dmg, vel, Color(0.5, 0.95, 1.0), player)
	p.global_position = pos
	projectiles.append(p)

func projectile_hits_player(dmg: float, pos: Vector3) -> bool:
	if player == null or not player.alive:
		return false
	var d: float = Vector2(player.global_position.x - pos.x, player.global_position.z - pos.z).length()
	if d < 0.9:
		return player.take_damage(dmg, pos)
	return false

func projectile_hits_shadows(dmg: float, pos: Vector3) -> bool:
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			var d: float = Vector2(s.global_position.x - pos.x, s.global_position.z - pos.z).length()
			if d < 0.95:
				s.take_damage(dmg, pos)
				return true
	return false

func projectile_find_enemy(pos: Vector3):
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var d: float = Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
			var rad: float = 1.0
			if e.boss:
				rad = 1.7
			if d < rad:
				return e
	return null

func damage_enemy_with_projectile(e, dmg: float, pos: Vector3) -> void:
	damage_enemy(e, dmg, false, pos, "player", true)

# ---------------- ARISE & gate completion ----------------

func on_arise_tapped() -> void:
	if not arise_pending:
		return
	arise_pending = false
	arise_timer = 0.0
	var acc0: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	Fx.ground_crack(world, arise_pos, acc0, 3.6, 1.1)
	Fx.pillar_burst(world, arise_pos, acc0.lerp(Color(0.4, 0.9, 1.0), 0.5), 2.4, 10.0, 0.95)
	Fx.ring_pulse(world, arise_pos, Color(0.6, 0.95, 1.0), 6.0, 0.7)
	punch_fov(2.4)
	arise_cine_t = arise_cine_dur
	arise_cine_pos = arise_pos
	arise_cine_name = last_boss_name
	arise_cine_active = true
	arise_cine_step = 0
	if not test_mode:
		slow_motion(0.5, 1.4)
	_start_arise_cine(arise_pos)
	print("[GATES] ARISE_CINE")
	cam_shake = max(cam_shake, 0.7)
	_extract_shadow_at(arise_pos)
	bump_event("arise")
	if audio != null:
		audio.play("rise", 0.9, 0.85)
	print("[GATES] ARISE_DONE")
	await get_tree().create_timer(2.6).timeout
	if state == "gate" and not result_pending and not gate_cleared and player != null and player.alive:
		_complete_gate(true)

func _start_arise_cine(pos: Vector3) -> void:
	_cleanup_arise_cine()
	# the Shadow Monarch watches from behind the fallen boss
	var mm: Dictionary = Models.build_monarch()
	var mroot: Node3D = mm["root"]
	world.add_child(mroot)
	mroot.position = pos + Vector3(0.0, 0.0, -1.9)
	mroot.rotation.y = 0.0
	var mats: Array = (mm["mats"] as Array).duplicate()
	mats.append(mm["glow"])
	Models.set_alpha(mats, 0.0)
	mm["cine_mats"] = mats
	mm["cine_t"] = 0.0
	arise_cine_nodes.append({"kind": "monarch", "model": mm})
	# dark pillar and smoke at the corpse
	Fx.pillar_burst(world, pos, Color(0.55, 0.3, 1.0), 2.0, 9.0, 1.6)
	Fx.ground_crack(world, pos, Color(0.55, 0.3, 1.0), 4.6, 1.6)
	Fx.smoke_rise(world, pos, 44)
	_arise_find_soldier(pos)

func _arise_find_soldier(pos: Vector3) -> void:
	arise_cine_soldier = null
	var best = null
	var bd: float = 4.0
	for s in shadows:
		if is_instance_valid(s) and not s.is_temp:
			var dd: float = s.global_position.distance_to(pos)
			if dd < bd:
				bd = dd
				best = s
	arise_cine_soldier = best
	if best != null and is_instance_valid(best):
		best.rising = true
		best.rise_t = 1.85
		(best.model["root"] as Node3D).position.y = -2.4

func _cleanup_arise_cine() -> void:
	for n in arise_cine_nodes:
		if not is_instance_valid(n):
			continue
		var rec: Dictionary = n
		if rec.has("model") and typeof(rec["model"]) == TYPE_DICTIONARY:
			var m: Dictionary = rec["model"]
			if m.has("root") and is_instance_valid(m["root"]):
				(m["root"] as Node3D).queue_free()
		elif n is Node3D:
			(n as Node3D).queue_free()
	arise_cine_nodes = []
	arise_cine_soldier = null
	arise_cine_active = false
	arise_cine_step = 0

func temp_arise_available() -> bool:
	if state != "gate" or temp_queue.is_empty():
		return false
	if player == null or not player.alive:
		return false
	if result_pending or gate_cleared:
		return false
	if get_tree().paused:
		return false
	return true

func temp_arise_count() -> int:
	return temp_queue.size()

func on_temp_arise_tapped() -> void:
	if not temp_arise_available():
		return
	var rec: Dictionary = temp_queue.pop_back()
	var pos: Vector3 = rec["pos"]
	var kind_s: String = str(rec.get("kind", "melee"))
	var sh = ShadowScript.new()
	sh.is_temp = true
	world.add_child(sh)
	var atk_v: float = (11.0 + float(selected_gate) * 5.0 + float(save["level"]) * 0.9) * squad_bonus()
	var nm: String = "Risen Shaman" if kind_s == "ranged" else "Risen Goblin"
	sh.setup(self, 1 + selected_gate, atk_v, nm, kind_s)
	sh.sid = -1 - int(temp_shadows.size())
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	shadows.append(sh)
	temp_shadows.append(sh)
	var live: Array = []
	for t2 in temp_shadows:
		if is_instance_valid(t2) and t2.alive:
			live.append(t2)
	temp_shadows = live
	while temp_shadows.size() > 2:
		var old = temp_shadows.pop_front()
		if is_instance_valid(old):
			Fx.smoke_rise(world, old.global_position, 8)
			old.queue_free()
	Fx.smoke_rise(world, pos, 18)
	if audio != null:
		audio.play("rise", 1.25, 0.7)
	bump_event("temp_arise")
	print("[GATES] TEMP_ARISE")

func _finish_endless() -> void:
	if not endless:
		return
	bump_event("endless_run")
	var best: int = int(save.get("endless_best", 0))
	if endless_floor > best:
		save["endless_best"] = endless_floor
	endless = false
	SaveData.save_data(save)

func _endless_floor_clear(with_shadow: bool) -> void:
	if state != "gate" or player == null:
		return
	var floor_n: int = max(endless_floor, 1)
	var dr: float = difficulty_reward_mult()
	var gold_gain: int = int(round(float(gate["reward_gold"]) * (0.45 + 0.22 * float(floor_n)) * dr))
	var xp_gain: int = int(round(float(gate["reward_xp"]) * (0.45 + 0.2 * float(floor_n)) * dr))
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	ensure_daily()
	set_event_value("gold", int(save["total_gold_earned"]))
	_quest_add("gold_day", gold_gain)
	_quest_add("gate_clear", 1)
	bump_event("endless_floor")
	if int(save.get("endless_best", 0)) < floor_n:
		save["endless_best"] = floor_n
	var lvls: int = add_xp(xp_gain)
	if audio != null:
		audio.play("clear", 1.0 + float(floor_n) * 0.03, 0.8)
	if ui != null:
		ui.banner("FLOOR %d CLEARED  +%d GOLD" % [floor_n, gold_gain], Color(1.0, 0.86, 0.45), 2.0)
	print("[GATES] ENDLESS_FLOOR %d lvls=%d" % [floor_n, lvls])
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for pr in projectiles:
		if is_instance_valid(pr):
			pr.queue_free()
	projectiles.clear()
	boss = null
	boss_spawned = false
	gate_cleared = false
	result_pending = false
	arise_pending = false
	boss_intro_t = 0.0
	wave_active = false
	wave_delay = 2.0
	wave_idx = 0
	endless_floor = floor_n + 1
	gate["waves"] = _endless_waves(endless_floor)
	_roll_curse(endless_floor)
	if player != null and player.alive:
		var heal_frac: float = 0.05 if endless_curse_id() == "leech" else 0.12
		player.hp = min(player.max_hp, player.hp + player.max_hp * heal_frac)
	SaveData.save_data(save)
	print("[GATES] ENDLESS %d" % endless_floor)

func _complete_gate(with_shadow: bool) -> void:
	if gate_cleared or state != "gate":
		return
	if endless:
		_endless_floor_clear(with_shadow)
		return
	if tower:
		_tower_floor_clear()
		return
	gate_cleared = true
	result_pending = true
	get_tree().paused = false
	set_joy(Vector2.ZERO)
	if endless:
		_finish_endless()
	var g: Dictionary = gate
	var dr: float = difficulty_reward_mult()
	if challenge_mode != "":
		dr *= challenge_gold()
	if boss_rush:
		dr *= 1.25
		bump_event("boss_rush_clear")
	var gold_gain: int = int(round(float(g["reward_gold"]) * dr))
	var xp_gain: int = int(round(float(g["reward_xp"]) * dr))
	var clears: Array = save["clears"]
	clears[selected_gate] = int(clears[selected_gate]) + 1
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	ensure_daily()
	set_event_value("gold", int(save["total_gold_earned"]))
	_quest_add("gold_day", gold_gain)
	bump_event("gate_clear")
	if difficulty_index() >= 2:
		bump_event("nightmare_clear")
	if ng_plus() > 0:
		bump_event("ng_clear")
	if selected_gate == 5 and not bool(save.get("ending_seen", false)):
		ending_pending = true
	bump_event("clear_g%d" % selected_gate)
	var lvls: int = add_xp(xp_gain)
	_check_skill_unlocks(true)
	var shadow_msg: String = "No shadow extracted."
	if with_shadow:
		shadow_msg = "Shadow extracted: %s" % last_boss_name
	var txt: String = "Rewards\n+%d gold\n+%d EXP\n%d level up(s)\n%s\n\nGold: %d   Level: %d" % [gold_gain, xp_gain, lvls, shadow_msg, int(save["gold"]), int(save["level"])]
	var chal_line: String = _challenge_complete()
	if chal_line != "":
		txt += "\n\n" + chal_line
	apply_player_stats(false)
	SaveData.save_data(save)
	SaveData.write_backup(save)
	ui.show_result(txt)
	if audio != null:
		audio.play("clear", 1.0, 0.85)
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	print("[GATES] GATE_CLEAR")

func return_to_hub() -> void:
	if state != "gate":
		return
	_to_hub_common()

func abandon_gate() -> void:
	if state != "gate":
		return
	_challenge_fail()
	_to_hub_common()

func _to_hub_common() -> void:
	_finish_endless()
	_finish_tower()
	challenge_mode = ""
	challenge_mods = []
	challenge_failed_done = false
	nohit_broken = false
	ult_ready_marked = false
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	result_pending = false
	arise_pending = false
	gate_cleared = false
	cancel_qte()
	qte_cd = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0
	hitstop_until = 0
	combo_hits = 0
	combo_timer = 0.0
	boss_intro_t = 0.0
	tutorial_active = false
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial("")
	arise_cine_active = false
	_cleanup_arise_cine()
	cam_yaw = 0.0
	cam_pitch = 0.30
	activity_touch()
	_build_hub_world()
	ensure_daily()
	ui.show_menu()
	var show_ending_now: bool = ending_pending
	ending_pending = false
	if not show_ending_now and not bool(save.get("ending_seen", false)) and ng_plus_unlocked():
		show_ending_now = true
	if show_ending_now:
		save["ending_seen"] = true
		bump_event("ending")
	SaveData.save_data(save)
	print("[GATES] MENU")
	hub_near = -1
	hub_move = Vector2.ZERO
	hub_locked_marked = -1
	if show_ending_now and ui != null:
		ui.show_ending()
	else:
		_check_rank_up_and_show()

func rank_index(letter: String) -> int:
	var i: int = RANKS.find(letter)
	return i if i >= 0 else 0

func _check_rank_up_and_show() -> void:
	var cur: String = rank_letter()
	var seen: String = str(save.get("rank_seen", "E"))
	if rank_index(cur) > rank_index(seen):
		save["rank_seen"] = cur
		save["stat_points"] = int(save["stat_points"]) + 1
		bump_event("rank_up")
		SaveData.save_data(save)
		if audio != null:
			audio.play("rankup", 1.0, 0.9)
		if ui != null:
			ui.show_rankup(seen, cur)
		print("[GATES] RANKUP %s" % cur)

# ---------------- Save / daily ----------------

func story_unlocked(ch: Dictionary) -> bool:
	var ev: String = str(ch.get("ev", ""))
	if ev == "":
		return true
	var c: Dictionary = save.get("counters", {})
	return int(c.get(ev, 0)) >= int(ch.get("req", 1))

func story_text() -> String:
	var lines: Array = []
	var unlocked: int = 0
	var ar: bool = Lang.is_ar()
	for ci in range(STORY_CHAPTERS.size()):
		var d: Dictionary = STORY_CHAPTERS[ci]
		var da: Dictionary = STORY_AR[ci] if ci < STORY_AR.size() else {}
		if story_unlocked(d):
			unlocked += 1
			if ar:
				lines.append("الفصل %d - %s" % [int(d["n"]), str(da.get("title", d["title"]))])
				lines.append(str(da.get("text", d["text"])))
			else:
				lines.append("CHAPTER %d - %s" % [int(d["n"]), str(d["title"])])
				lines.append(str(d["text"]))
			lines.append("")
		else:
			if ar:
				lines.append("الفصل %d - ؟؟؟  (%s)" % [int(d["n"]), str(da.get("hint", d["hint"]))])
			else:
				lines.append("CHAPTER %d - ???  (%s)" % [int(d["n"]), str(d["hint"])])
			lines.append("")
	if ar:
		lines.insert(0, "فصول القصة المفتوحة: %d / %d" % [unlocked, STORY_CHAPTERS.size()])
	else:
		lines.insert(0, "Codex chapters unlocked: %d / %d" % [unlocked, STORY_CHAPTERS.size()])
	lines.insert(1, "")
	return "\n".join(lines)

func fmt_time(sec: float) -> String:
	var total: int = int(sec)
	var h: int = int(total / 3600.0)
	var m: int = int(float(total % 3600) / 60.0)
	var s2: int = total % 60
	if h > 0:
		return "%dh %dm" % [h, m]
	if m > 0:
		return "%dm %ds" % [m, s2]
	return "%ds" % s2

func stats_text() -> String:
	var clears: int = 0
	for c in save["clears"]:
		clears += int(c)
	var c2: Dictionary = save.get("counters", {})
	var lines: Array = []
	if Lang.is_ar():
		lines.append("سجل الملف")
		lines.append("الصياد: مستوى %d  رتبة %s" % [int(save["level"]), rank_letter()])
		lines.append("بوابات منظفة: %d" % clears)
		lines.append("أعداء مهزومون: %d" % int(save.get("total_kills", 0)))
		lines.append("زعماء سقطوا: %d" % int(save.get("bosses", 0)))
		lines.append("مرات السقوط: %d" % int(save.get("deaths", 0)))
		lines.append("ذهب مكتسب: %d" % int(save.get("total_gold_earned", 0)))
		lines.append("ظلال مستخرجة: %d" % int(c2.get("arise", 0)))
		lines.append("ظلال متطورة: %d" % evolved_count())
		lines.append("قتلات الظلال: %d" % int(c2.get("shadow_kill", 0)))
		lines.append("مهارات مستخدمة: %d" % int(c2.get("skill_use", 0)))
		lines.append("قدرات نهائية: %d" % int(c2.get("ult_use", 0)))
		lines.append("أفضل كومبو: %d" % int(save.get("best_combo", 0)))
		lines.append("أفضل اللانهائي: الطابق %d" % int(save.get("endless_best", 0)))
		lines.append("نيو جيم+: NG+ %d" % ng_plus())
		lines.append("مرات NG+: %d" % int(c2.get("ng_clear", 0)))
		lines.append("سلسلة الدخول: %d يوم" % int(save.get("login_streak", 0)))
		lines.append("قتلات النخبة: %d" % int(c2.get("elite_kill", 0)))
		lines.append("قتلى الظلال: %d" % int(c2.get("assassin_kill", 0)))
		lines.append("أشباح العاصفة المقتولة: %d" % int(c2.get("wraith_kill", 0)))
		lines.append("أفضل برج المحاكمة: الطابق %d" % int(save.get("tower_best", 0)))
		lines.append("فصول القصة المقروءة: %d / %d" % [story_read_count(), STORY_CAMPAIGN.size()])
		lines.append("الإنجازات: %d / %d" % [achievement_count(), ACHIEVEMENTS.size()])
		lines.append("الوقت في البوابات: %s" % fmt_time(float(save.get("play_sec", 0.0))))
		return "\n".join(lines)
	lines.append("PROFILE RECORD")
	lines.append("Hunter: level %d  rank %s" % [int(save["level"]), rank_letter()])
	lines.append("Gates cleared: %d" % clears)
	lines.append("Enemies defeated: %d" % int(save.get("total_kills", 0)))
	lines.append("Bosses felled: %d" % int(save.get("bosses", 0)))
	lines.append("Deaths: %d" % int(save.get("deaths", 0)))
	lines.append("Gold earned: %d" % int(save.get("total_gold_earned", 0)))
	lines.append("Shadows extracted: %d" % int(c2.get("arise", 0)))
	lines.append("Evolved shadows: %d" % evolved_count())
	lines.append("Shadow kills: %d" % int(c2.get("shadow_kill", 0)))
	lines.append("Skills used: %d" % int(c2.get("skill_use", 0)))
	lines.append("Ultimates unleashed: %d" % int(c2.get("ult_use", 0)))
	lines.append("Best combo: %d" % int(save.get("best_combo", 0)))
	lines.append("Endless best: floor %d" % int(save.get("endless_best", 0)))
	lines.append("New Game+: NG+ %d" % ng_plus())
	lines.append("NG+ clears: %d" % int(c2.get("ng_clear", 0)))
	lines.append("Login streak: %d day(s)" % int(save.get("login_streak", 0)))
	lines.append("Elite kills: %d" % int(c2.get("elite_kill", 0)))
	lines.append("Shadow assassins felled: %d" % int(c2.get("assassin_kill", 0)))
	lines.append("Storm wraiths felled: %d" % int(c2.get("wraith_kill", 0)))
	lines.append("Trial Tower best: floor %d" % int(save.get("tower_best", 0)))
	lines.append("Story chapters read: %d / %d" % [story_read_count(), STORY_CAMPAIGN.size()])
	lines.append("Achievements: %d / %d" % [achievement_count(), ACHIEVEMENTS.size()])
	lines.append("Time in gates: %s" % fmt_time(float(save.get("play_sec", 0.0))))
	return "\n".join(lines)

func ensure_daily() -> void:
	var today: String = Time.get_date_string_from_system()
	var q: Variant = save.get("quests", {})
	if typeof(q) != TYPE_DICTIONARY:
		q = {}
	if str((q as Dictionary).get("date", "")) != today:
		var last: String = str(save.get("last_daily", ""))
		var yday: String = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
		if last != "" and last != yday and last != today:
			save["streak"] = 0
		save["quests"] = _roll_daily(today)
		save["quest_date"] = today
		save["quest_done"] = false
		save["quest_claimed"] = false
	if typeof(save["quests"]) != TYPE_DICTIONARY or not (save["quests"] as Dictionary).has("items"):
		save["quests"] = _roll_daily(today)

func ensure_login_streak() -> void:
	var today: String = Time.get_date_string_from_system()
	var last: String = str(save.get("login_last", ""))
	if last == today:
		return
	var yday: String = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	var cur: int = int(save.get("login_streak", 0))
	if last == yday:
		cur += 1
	else:
		cur = 1
	save["login_streak"] = cur
	save["login_last"] = today
	bump_event("login_day")
	set_event_value("login_streak", cur)
	SaveData.save_data(save)
	print("[GATES] LOGIN_STREAK %d" % cur)

# ---------------- ACTIVITY HUB (idle rewards) ----------------

func activity_touch() -> void:
	var now: float = Time.get_unix_time_from_system()
	var last: float = float(save.get("hub_last", 0.0))
	if last > 0.0 and now > last:
		var add: float = clamp(now - last, 0.0, IDLE_CAP_SEC)
		save["idle_bank"] = clamp(float(save.get("idle_bank", 0.0)) + add, 0.0, IDLE_CAP_SEC)
	save["hub_last"] = now

func activity_seconds() -> float:
	return clamp(float(save.get("idle_bank", 0.0)), 0.0, IDLE_CAP_SEC)

func activity_reward() -> Dictionary:
	var sec: float = activity_seconds()
	var hrs: float = sec / 3600.0
	return {"sec": sec, "gold": IDLE_BASE_GOLD + int(floor(hrs * IDLE_GOLD_HR)), "xp": IDLE_BASE_XP + int(floor(hrs * IDLE_XP_HR))}

func activity_time_text() -> String:
	var total_min: int = int(activity_seconds() / 60.0)
	var h: int = total_min / 60
	var m: int = total_min % 60
	if h > 0:
		return "%dh %02dm" % [h, m]
	return "%dm" % m

func activity_ready() -> bool:
	if not bool(save.get("activity_claimed_once", false)):
		return true
	return activity_seconds() >= 45.0

func activity_claim() -> bool:
	if not activity_ready():
		return false
	var r: Dictionary = activity_reward()
	var gold: int = int(r["gold"])
	var xp: int = int(r["xp"])
	save["gold"] = int(save["gold"]) + gold
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold
	save["idle_bank"] = 0.0
	save["hub_last"] = Time.get_unix_time_from_system()
	save["activity_claimed_once"] = true
	add_xp(xp)
	bump_event("gold_day")
	_quest_add("gold_day", gold)
	apply_player_stats(false)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("ACTIVITY REWARD  +%d GOLD  +%d EXP" % [gold, xp], Color(1.0, 0.84, 0.45))
	if audio != null:
		audio.play("quest", 0.95, 0.7)
	print("[GATES] ACTIVITY_CLAIM %d %d %d" % [int(r["sec"]), gold, xp])
	return true

func _roll_daily(today: String) -> Dictionary:
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = int(hash(today))
	var q2src: Dictionary = QUEST_POOL2[r.randi_range(0, QUEST_POOL2.size() - 1)]
	var q3src: Dictionary = QUEST_POOL3[r.randi_range(0, QUEST_POOL3.size() - 1)]
	var items: Array = []
	items.append({"id": "clear", "ev": "gate_clear", "need": 1, "text": "Clear 1 gate", "prog": 0, "done": false})
	var i2: Dictionary = q2src.duplicate()
	i2["prog"] = 0
	i2["done"] = false
	items.append(i2)
	var i3: Dictionary = q3src.duplicate()
	i3["prog"] = 0
	i3["done"] = false
	items.append(i3)
	return {"date": today, "items": items, "ready": false}

func quest_items() -> Array:
	var q: Variant = save.get("quests", {})
	if typeof(q) != TYPE_DICTIONARY:
		return []
	var items: Variant = (q as Dictionary).get("items", [])
	if typeof(items) != TYPE_ARRAY:
		return []
	return items

func quests_all_done() -> bool:
	var items: Array = quest_items()
	if items.is_empty():
		return false
	for it in items:
		if not bool((it as Dictionary).get("done", false)):
			return false
	return true

func quests_claimed() -> bool:
	return bool(save.get("quest_claimed", false))

func _quest_sync() -> void:
	if quests_all_done():
		var q: Dictionary = save["quests"]
		if not bool(q.get("ready", false)):
			q["ready"] = true
			if audio != null:
				audio.play("quest", 1.0, 0.8)
			print("[GATES] QUESTS_READY")

func _quest_add(ev: String, amount: int) -> void:
	if amount <= 0:
		return
	var items: Array = quest_items()
	if items.is_empty():
		return
	if ev == "combo_best":
		return
	for it in items:
		var d: Dictionary = it
		if bool(d.get("done", false)):
			continue
		if str(d.get("ev", "")) != ev:
			continue
		d["prog"] = min(int(d.get("need", 1)), int(d.get("prog", 0)) + amount)
		if int(d["prog"]) >= int(d.get("need", 1)):
			d["done"] = true
			d["prog"] = int(d.get("need", 1))
			if ui != null:
				ui.toast("QUEST DONE: %s" % str(d.get("text", "")), Color(1.0, 0.86, 0.45))
			print("[GATES] QUEST_DONE %s" % str(d.get("id", "")))
	_quest_sync()

func _quest_max(ev: String, value: int) -> void:
	var items: Array = quest_items()
	if items.is_empty():
		return
	for it in items:
		var d: Dictionary = it
		if bool(d.get("done", false)):
			continue
		if str(d.get("ev", "")) != ev:
			continue
		if value > int(d.get("prog", 0)):
			d["prog"] = min(int(d.get("need", 1)), value)
		if int(d.get("prog", 0)) >= int(d.get("need", 1)):
			d["done"] = true
			if ui != null:
				ui.toast("QUEST DONE: %s" % str(d.get("text", "")), Color(1.0, 0.86, 0.45))
			print("[GATES] QUEST_DONE %s" % str(d.get("id", "")))
	_quest_sync()

func claim_daily() -> bool:
	if bool(save.get("quest_claimed", false)) or not quests_all_done():
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["quest_claimed"] = true
	save["quest_done"] = true
	var today: String = Time.get_date_string_from_system()
	var last: String = str(save.get("last_daily", ""))
	var yday: String = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	if last == today:
		pass
	elif last == yday:
		save["streak"] = int(save["streak"]) + 1
	else:
		save["streak"] = 1
	save["last_daily"] = today
	save["gold"] = int(save["gold"]) + DAILY_REWARD_GOLD
	save["total_gold_earned"] = int(save["total_gold_earned"]) + DAILY_REWARD_GOLD
	set_event_value("gold", int(save["total_gold_earned"]))
	var lvls: int = add_xp(DAILY_REWARD_XP)
	bump_event("daily_claim")
	set_event_value("streak", int(save["streak"]))
	SaveData.save_data(save)
	SaveData.write_backup(save)
	if audio != null:
		audio.play("quest", 1.1, 0.9)
	print("[GATES] QUEST_CLAIMED lvls=%d" % lvls)
	if ui != null:
		ui.refresh_menu()
		ui.refresh_panels()
	return true

func daily_quest_text() -> String:
	var items: Array = quest_items()
	var ar: bool = Lang.is_ar()
	if items.is_empty():
		return "تُحمَّل مهام اليوم في الزيارة القادمة للقاعدة." if ar else "Daily quests load on the next hub visit."
	var lines: Array = []
	for it in items:
		var d: Dictionary = it
		var done: bool = bool(d.get("done", false))
		var mark: String = "[x]" if done else "[ ]"
		lines.append("%s %s  (%d/%d)" % [mark, Lang.t(str(d.get("text", ""))), int(d.get("prog", 0)), int(d.get("need", 1))])
	if bool(save.get("quest_claimed", false)):
		lines.append("استلمت مكافأة اليوم. عُد غداً." if ar else "Reward claimed today. Come back tomorrow.")
	elif quests_all_done():
		lines.append("انتهى الكل - اضغط استلم المكافأة." if ar else "All done - tap CLAIM REWARD.")
	return "\n".join(lines)

func daily_reward_text() -> String:
	var lines: Array = []
	var items: Array = quest_items()
	var ar: bool = Lang.is_ar()
	for it in items:
		var d: Dictionary = it
		lines.append(("%s  %s" if ar else "DONE  %s") % (Lang.t(str(d.get("text", ""))) if ar else str(d.get("text", ""))))
	lines.append("")
	lines.append(("+%d ذهب" if ar else "+%d GOLD") % DAILY_REWARD_GOLD)
	lines.append(("+%d خبرة" if ar else "+%d EXP") % DAILY_REWARD_XP)
	lines.append(("سلسلة: %d يوم" if ar else "STREAK: %d day(s)") % int(save["streak"]))
	return "\n".join(lines)

func bump_event(ev: String, amount: int = 1) -> void:
	var c: Dictionary = save["counters"]
	var cur: int = int(c.get(ev, 0)) + amount
	c[ev] = cur
	_quest_add(ev, amount)
	_check_achievements()

func set_event_value(ev: String, val: int) -> void:
	var c: Dictionary = save["counters"]
	var cur: int = max(int(c.get(ev, 0)), val)
	c[ev] = cur
	_check_achievements()

func achievement_count() -> int:
	return (save["achievements"] as Dictionary).size()

func _ach_value(ev: String) -> int:
	if ev == "level":
		return int(save["level"])
	if ev == "rank":
		return rank_index(rank_letter())
	if ev == "gear_full":
		for slot in ["weapon", "armor", "accessory"]:
			var it: Dictionary = save["gear"].get(slot, {})
			if it == null or it.is_empty():
				return 0
		return 1
	if ev == "streak":
		return int(save.get("streak", 0))
	if ev == "login_streak":
		return int(save.get("login_streak", 0))
	return int(save["counters"].get(ev, 0))

func _check_achievements() -> void:
	var ach: Dictionary = save["achievements"]
	var unlocked_any: bool = false
	for a in ACHIEVEMENTS:
		var d: Dictionary = a
		var aid: String = str(d["id"])
		if ach.has(aid):
			continue
		if _ach_value(str(d["ev"])) >= int(d["n"]):
			ach[aid] = 1
			unlocked_any = true
			var g: int = int(d.get("gold", 25))
			save["gold"] = int(save["gold"]) + g
			save["total_gold_earned"] = int(save["total_gold_earned"]) + g
			var c: Dictionary = save["counters"]
			if int(save["total_gold_earned"]) > int(c.get("gold", 0)):
				c["gold"] = int(save["total_gold_earned"])
			print("[GATES] ACHIEVEMENT %s" % aid)
			if audio != null:
				audio.play("ach", 1.0, 0.8)
			if ui != null:
				ui.toast("ACHIEVEMENT: %s (+%d gold)" % [str(d["name"]), g], Color(1.0, 0.86, 0.45))

func achievements_text() -> String:
	var ach: Dictionary = save["achievements"]
	var lines: Array = []
	for a in ACHIEVEMENTS:
		var d: Dictionary = a
		var on: bool = ach.has(str(d["id"]))
		lines.append("%s %s - %s" % ["[X]" if on else "[ ]", str(d["name"]), str(d["desc"])])
	lines.append("")
	lines.append("%d / %d unlocked" % [ach.size(), ACHIEVEMENTS.size()])
	return "\n".join(lines)

func spend_stat(stat: String) -> bool:
	if int(save["stat_points"]) <= 0:
		return false
	if not ["str", "agi", "vit", "int"].has(stat):
		return false
	save["stat_points"] = int(save["stat_points"]) - 1
	save[stat] = int(save[stat]) + 1
	bump_event("stat_point")
	apply_player_stats(false)
	SaveData.save_data(save)
	ui.refresh_menu()
	return true

func achievement_progress(a: Dictionary) -> int:
	return mini(_ach_value(str(a["ev"])), int(a["n"]))

func backup_save() -> bool:
	var ok: bool = SaveData.write_backup(save)
	if ok:
		save["backup_date"] = Time.get_datetime_string_from_system()
		SaveData.save_data(save)
		bump_event("save_backup")
		print("[GATES] BACKUP")
		if ui != null:
			ui.toast("Backup saved", Color(0.7, 0.95, 1.0))
	return ok

func restore_backup() -> bool:
	var b: Dictionary = SaveData.read_backup()
	if b.is_empty():
		if ui != null:
			ui.toast("No backup found", Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save = b
	if typeof(save.get("quests")) != TYPE_DICTIONARY:
		save["quests"] = {}
	ensure_daily()
	selected_gate = int(clamp(int(save.get("selected_gate", 0)), 0, GATES.size() - 1))
	endless = false
	SaveData.save_data(save)
	apply_graphics()
	apply_audio()
	print("[GATES] RESTORE")
	if ui != null:
		ui.toast("Backup restored", Color(0.7, 0.95, 1.0))
		ui.refresh_menu()
		ui.refresh_panels()
	return true

func reset_save() -> void:
	save = SaveData.default_data()
	selected_gate = 0
	ensure_daily()
	SaveData.save_data(save)
	apply_graphics()
	apply_audio()
	if audio != null:
		audio.play("back", 1.0, 0.7)
	if ui != null:
		ui.refresh_menu()
		ui.refresh_panels()

# ---------------- Text helpers ----------------

func character_text() -> String:
	var st: Dictionary = derived_stats()
	var s: Dictionary = save
	if Lang.is_ar():
		return "المستوى %d   الرتبة %s\n\nقوة %d   (هجوم +%d)\nسرعة %d   (حركة، ضربات حاسمة)\nحياة %d   (صحة، درع)\nذكاء %d   (قوة المهارات، التبريد)\n\nالصحة  %d\nالهجوم %d\nالحاسم %d%%\nالسرعة %.1f\nالدفاع %d%%" % [int(s["level"]), rank_letter(), int(s["str"]), int(s["str"]) * 3, int(s["agi"]), int(s["vit"]), int(s["int"]), int(round(float(st["max_hp"]))), int(round(float(st["atk"]))), int(round(float(st["crit"]) * 100.0)), float(st["speed"]), int(round(float(st["defense"]) * 100.0))]
	return "LEVEL %d   RANK %s\n\nSTR %d   (attack +%d)\nAGI %d   (speed, crit)\nVIT %d   (health, armor)\nINT %d   (skill power, cooldown)\n\nHP  %d\nATK %d\nCRIT %d%%\nSPEED %.1f\nDEFENSE %d%%" % [int(s["level"]), rank_letter(), int(s["str"]), int(s["str"]) * 3, int(s["agi"]), int(s["vit"]), int(s["int"]), int(round(float(st["max_hp"]))), int(round(float(st["atk"]))), int(round(float(st["crit"]) * 100.0)), float(st["speed"]), int(round(float(st["defense"]) * 100.0))]

func _item_stat_line(it: Dictionary) -> String:
	var parts: Array = []
	if float(it.get("atk", 0.0)) > 0.0:
		parts.append("ATK +%d" % int(round(float(it["atk"]))))
	if float(it.get("def", 0.0)) > 0.0:
		parts.append("DEF +%d" % int(round(float(it["def"]))))
	if float(it.get("hp", 0.0)) > 0.0:
		parts.append("HP +%d" % int(round(float(it["hp"]))))
	if float(it.get("crit", 0.0)) > 0.0:
		parts.append("CRIT +%d%%" % int(round(float(it["crit"]) * 100.0)))
	return " ".join(parts)

func gear_text() -> String:
	var lines: Array = []
	for slot in ["weapon", "armor", "accessory"]:
		var it: Dictionary = save["gear"].get(slot, {})
		if it == null or it.is_empty():
			lines.append("%s: (empty)" % Lang.t(slot.to_upper()) if not Lang.is_ar() else "%s: (فارغ)" % Lang.t(slot.to_upper()))
		else:
			var rar: int = int(it.get("rarity", 0))
			if Lang.is_ar():
				lines.append("%s: %s  [طقم %s]  %s" % [Lang.t(slot.to_upper()), item_name(it), Lang.t(str(RARITY_NAMES[clamp(rar, 0, 4)])), item_stat_line_ar(it)])
			else:
				lines.append("%s: %s  [%s set]  %s" % [slot.to_upper(), item_name(it), str(RARITY_NAMES[clamp(rar, 0, 4)]), _item_stat_line(it)])
	var aset: String = active_set()
	if aset != "":
		lines.append("")
		if Lang.is_ar():
			lines.append("طقم %s مفعّل: +12%% هجوم وصحة" % Lang.t(aset))
		else:
			lines.append("%s SET ACTIVE: +12%% ATK and HP" % aset)
	else:
		lines.append("")
		if Lang.is_ar():
			lines.append("مكافأة الطقم: جهّز 3 قطع من نفس الطقم (+12% هجوم وصحة)")
		else:
			lines.append("SET BONUS: equip 3 pieces of the same rarity set (+12% ATK and HP)")
	return "\n".join(lines)

func item_stat_line_ar(it: Dictionary) -> String:
	var parts: Array = []
	if float(it.get("atk", 0.0)) > 0.0:
		parts.append("هجوم +%d" % int(round(float(it["atk"]))))
	if float(it.get("def", 0.0)) > 0.0:
		parts.append("دفاع +%d" % int(round(float(it["def"]))))
	if float(it.get("hp", 0.0)) > 0.0:
		parts.append("صحة +%d" % int(round(float(it["hp"]))))
	if float(it.get("crit", 0.0)) > 0.0:
		parts.append("حاسم +%d%%" % int(round(float(it["crit"]) * 100.0)))
	return " ".join(parts)

func inventory_lines(sel: int = -1) -> String:
	var inv: Array = save["inventory"]
	var ar: bool = Lang.is_ar()
	if inv.is_empty():
		return "لا يوجد عتاد احتياطي. الغنائم التي لا تجهزها تصل هنا." if ar else "No spare gear. Drops you do not equip land here."
	var lines: Array = []
	var lim: int = min(inv.size(), 12)
	for i in range(lim):
		var it: Dictionary = inv[i]
		var rar: int = int(it.get("rarity", 0))
		var mark: String = ">" if i == sel else " "
		if ar:
			lines.append("%s %d. %s  [%s]  %s  %s" % [mark, i + 1, Lang.t(str(it.get("slot", "?")).to_upper()), Lang.t(str(RARITY_NAMES[clamp(rar, 0, 4)])), item_name(it), item_stat_line_ar(it)])
		else:
			lines.append("%s %d. %s  [%s]  %s  %s" % [mark, i + 1, str(it.get("slot", "?")).to_upper(), str(RARITY_NAMES[clamp(rar, 0, 4)]), item_name(it), _item_stat_line(it)])
	if inv.size() > lim:
		lines.append("... و%d أخرى" % (inv.size() - lim) if ar else "... and %d more" % (inv.size() - lim))
	if sel >= 0 and sel < inv.size():
		var sel_it: Dictionary = inv[sel]
		var slot_s: String = str(sel_it.get("slot", "weapon"))
		var cur_it: Dictionary = save["gear"].get(slot_s, {})
		if cur_it == null:
			cur_it = {}
		var d_atk: float = float(sel_it.get("atk", 0.0)) - float(cur_it.get("atk", 0.0))
		var d_def: float = float(sel_it.get("def", 0.0)) - float(cur_it.get("def", 0.0))
		var d_hp: float = float(sel_it.get("hp", 0.0)) - float(cur_it.get("hp", 0.0))
		var d_crit: float = float(sel_it.get("crit", 0.0)) - float(cur_it.get("crit", 0.0))
		var parts: Array = []
		if absf(d_atk) >= 0.5:
			parts.append(("%+d هجوم" if ar else "%+d ATK") % int(round(d_atk)))
		if absf(d_def) >= 0.5:
			parts.append(("%+d دفاع" if ar else "%+d DEF") % int(round(d_def)))
		if absf(d_hp) >= 0.5:
			parts.append(("%+d صحة" if ar else "%+d HP") % int(round(d_hp)))
		if absf(d_crit) >= 0.001:
			parts.append(("%+d%% حاسم" if ar else "%+d%% CRIT") % int(round(d_crit * 100.0)))
		var none_txt: String = ("بدون تغيير" if ar else "no change")
		var cmp: String = ("المحدد مقابل المجهّز (%s): %s" if ar else "SELECTED vs EQUIPPED (%s): %s") % [Lang.t(slot_s.to_upper()), "  ".join(parts) if not parts.is_empty() else none_txt]
		lines.append(cmp)
	return "\n".join(lines)

func shadows_text(sel: int = -1) -> String:
	var arr: Array = save["shadows"]
	var ar: bool = Lang.is_ar()
	if arr.is_empty():
		return "لا توجد ظلال بعد.\nأسقط زعيم بوابة ثم اضغط انهض لتستخرج ظله." if ar else "No shadows yet.\nFell a gate boss, then tap ARISE to extract its shadow."
	var lines: Array = []
	var lim: int = min(arr.size(), 8)
	for i in range(lim):
		var rec: Dictionary = arr[i]
		var on: bool = int(rec.get("active", 0)) == 1
		var gidx: int = clamp(int(rec.get("gate", 0)), 0, GATES.size() - 1)
		var mark: String = ">" if i == sel else " "
		var tier: int = int(rec.get("tier", 1))
		var evo: int = shadow_evo(rec)
		var atk_now: int = int(round(float(rec.get("atk", 0.0)) * squad_bonus()))
		if ar:
			var evo_txt: String = ["", "  ارتقاء I", "  ارتقاء II"][evo]
			lines.append("%s %d. %s%s" % [mark, i + 1, Lang.t(str(rec.get("name", "Shadow"))), evo_txt])
			lines.append("      %s  رتبة %s  مستوى %d  هجوم %d  (الترقية التالية %d ذهب)" % ["[نشط]" if on else "[راحة]", str(GATES[gidx]["rank"]), tier, atk_now, 100 * tier])
		else:
			var evo_txt_en: String = ["", "  EVO I", "  EVO II"][evo]
			lines.append("%s %d. %s%s" % [mark, i + 1, str(rec.get("name", "Shadow")), evo_txt_en])
			lines.append("      %s  rank %s  tier %d  ATK %d  (next upgrade %dg)" % ["[ACTIVE]" if on else "[RESTING]", str(GATES[gidx]["rank"]), tier, atk_now, 100 * tier])
		if i == sel:
			if ar:
				lines.append("      التطور: %s" % (Lang.t(evolve_btn_text(i))))
			else:
				lines.append("      evolve: %s" % evolve_btn_text(i))
	if arr.size() > lim:
		lines.append("... و%d أخرى" % (arr.size() - lim) if ar else "... and %d more" % (arr.size() - lim))
	lines.append("")
	if ar:
		lines.append("قيادة الفرقة  مستوى %d / 10  (+%d%% هجوم الظلال)" % [int(save.get("squad_lv", 0)), int(round((squad_bonus() - 1.0) * 100.0))])
		lines.append("ترقية الفرقة التالية: %d ذهب" % (150 * (int(save.get("squad_lv", 0)) + 1)))
	else:
		lines.append("SQUAD COMMAND  Lv %d / 10  (+%d%% shadow ATK)" % [int(save.get("squad_lv", 0)), int(round((squad_bonus() - 1.0) * 100.0))])
		lines.append("Next squad upgrade: %dg" % (150 * (int(save.get("squad_lv", 0)) + 1)))
	return "\n".join(lines)

func skills_text() -> String:
	var lines: Array = []
	var ar: bool = Lang.is_ar()
	for id in SKILL_UNLOCK_ORDER:
		var info: Dictionary = SKILL_INFO[id]
		if not skill_unlocked(id):
			if ar:
				lines.append("%s  [مقفلة]  %s" % [Lang.t(str(info["name"])), skill_unlock_text(id)])
			else:
				lines.append("%s  [LOCKED]  %s" % [str(info["name"]), skill_unlock_text(id)])
			continue
		var lv: int = skill_level(id)
		var cost_txt: String = "MAX" if lv >= SKILL_LV_MAX else "%dg" % skill_upgrade_cost(id)
		if ar:
			lines.append("%s  [%s]  مستوى %d/%d  تبريد %.1fث  التالي %s" % [Lang.t(str(info["name"])), Lang.t(str(info["short"])), lv, SKILL_LV_MAX, effective_skill_cd(id), cost_txt])
			lines.append(Lang.t(str(info["desc"])))
		else:
			lines.append("%s  [%s]  Lv %d/%d  CD %.1fs  next %s" % [str(info["name"]), str(info["short"]), lv, SKILL_LV_MAX, effective_skill_cd(id), cost_txt])
			lines.append(str(info["desc"]))
	return "\n".join(lines)

func pause_game() -> void:
	if state != "gate" or get_tree().paused:
		return
	get_tree().paused = true
	set_joy(Vector2.ZERO)
	bump_event("pause_open")
	print("[GATES] PAUSE")

func resume_game() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	print("[GATES] RESUME")

func settings() -> Dictionary:
	if typeof(save.get("settings")) != TYPE_DICTIONARY:
		save["settings"] = SaveData.default_settings()
	return save["settings"]

func quality_preset(q: String) -> Dictionary:
	if q == "LOW":
		return {"glow": false, "shadows": false, "particles": false, "res_scale": 65}
	if q == "HIGH":
		return {"glow": true, "shadows": true, "particles": true, "res_scale": 100}
	return {"glow": true, "shadows": false, "particles": true, "res_scale": 85}

func set_quality(q: String) -> void:
	q = q.to_upper()
	if not ["LOW", "MEDIUM", "HIGH"].has(q):
		return
	var st: Dictionary = settings()
	st["quality"] = q
	var pre: Dictionary = quality_preset(q)
	for k in pre.keys():
		st[k] = pre[k]
	bump_event("graphics_change")
	if q == "LOW":
		bump_event("quality_low")
	apply_graphics()
	SaveData.save_data(save)
	print("[GATES] QUALITY %s" % q)
	if ui != null:
		ui.refresh_settings()

func toggle_setting(key: String) -> void:
	var st: Dictionary = settings()
	if key == "fps_cap":
		var caps: Array = [30, 60, 120]
		var cur: int = int(st.get("fps_cap", 60))
		var idx: int = caps.find(cur)
		st["fps_cap"] = int(caps[(idx + 1) % caps.size()])
		apply_graphics()
		print("[GATES] FPS_CAP %d" % int(st["fps_cap"]))
	elif key == "camera":
		st["camera"] = "first" if str(st.get("camera", "third")) != "first" else "third"
		bump_event("camera_toggle")
		apply_camera_mode()
		print("[GATES] CAMERA %s" % str(st["camera"]))
	elif key == "fp_view":
		st["fp_view"] = not bool(st.get("fp_view", true))
		bump_event("fp_toggle")
		apply_camera_mode()
		print("[GATES] FPVIEW %s" % ("blade" if bool(st["fp_view"]) else "clean"))
	else:
		st[key] = not bool(st.get(key, true))
		bump_event("graphics_change")
		apply_graphics()
		print("[GATES] SETTING %s %s" % [key, str(st[key])])
	if audio != null:
		audio.play("click", 1.0, 0.5)
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func set_volume(key: String, val: float) -> void:
	var st: Dictionary = settings()
	var v: int = int(clamp(round(val), 0.0, 100.0))
	if key == "music":
		st["music_vol"] = v
	else:
		st["sfx_vol"] = v
		st["sfx"] = int(st.get("sfx_vol", 80)) > 0
	bump_event("volume_change")
	apply_audio()
	SaveData.save_data(save)

func apply_audio() -> void:
	if audio == null:
		return
	var st: Dictionary = settings()
	var sv: float = float(int(st.get("sfx_vol", 80))) / 100.0
	var mv: float = float(int(st.get("music_vol", 45))) / 100.0
	audio.set_volumes(sv, mv)
	audio.play_music()

func adjust_res(d: int) -> void:
	var st: Dictionary = settings()
	st["res_scale"] = int(clamp(int(st.get("res_scale", 85)) + 5 * d, 50, 100))
	bump_event("graphics_change")
	apply_graphics()
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func adjust_fov(d: int) -> void:
	var st: Dictionary = settings()
	st["fov"] = int(clamp(int(st.get("fov", 62)) + 4 * d, 48, 84))
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_settings()

func apply_graphics() -> void:
	var st: Dictionary = settings()
	var q: String = str(st.get("quality", "MEDIUM"))
	var low: bool = q == "LOW"
	var glow_on: bool = bool(st.get("glow", true)) and not low
	var sh_on: bool = bool(st.get("shadows", true)) and not low
	var pt_on: bool = bool(st.get("particles", true)) and not low
	var rs: int = int(clamp(int(st.get("res_scale", 85)), 50, 100))
	if env_node != null and env_node.environment != null:
		env_node.environment.glow_enabled = glow_on and not test_mode
		env_node.environment.fog_enabled = not low and not test_mode
	if dir_light != null:
		dir_light.shadow_enabled = sh_on and not test_mode
	if pt_on:
		Fx.fx_scale = 0.55 if q == "MEDIUM" else 1.0
	else:
		Fx.fx_scale = 0.0
	Fx.show_numbers = bool(st.get("dmg_numbers", true))
	var fc: int = int(st.get("fps_cap", 60))
	Engine.max_fps = fc if fc > 0 else 0
	var sc: float = float(rs) / 100.0
	if test_mode:
		sc = min(sc, 0.6)
	get_viewport().scaling_3d_scale = sc
	apply_camera_mode()

func apply_camera_mode() -> void:
	var first: bool = str(settings().get("camera", "third")) == "first" and player != null and is_instance_valid(player) and player.alive
	if player != null and is_instance_valid(player) and player.model.has("root") and is_instance_valid(player.model["root"]):
		(player.model["root"] as Node3D).visible = not first
	if not fp_model.is_empty() and fp_model.has("root") and is_instance_valid(fp_model["root"]):
		var show_fp: bool = first and bool(settings().get("fp_view", true))
		(fp_model["root"] as Node3D).visible = show_fp

func on_back_pressed() -> void:
	if ui != null and ui.handle_back():
		return
	if state == "menu":
		get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		on_back_pressed()

# ---------------- Time effects ----------------

func hitstop(dur: float) -> void:
	if test_mode:
		return
	var until: int = Time.get_ticks_msec() + int(dur * 1000.0)
	if until <= hitstop_until:
		return
	hitstop_until = until
	Engine.time_scale = 0.08

func _update_hitstop() -> void:
	if hitstop_until <= 0:
		return
	if Time.get_ticks_msec() >= hitstop_until:
		hitstop_until = 0
		Engine.time_scale = base_time_scale

func _restore_time() -> void:
	Engine.time_scale = base_time_scale

func slow_motion(target: float, real_sec: float) -> void:
	if test_mode:
		return
	base_time_scale = target
	Engine.time_scale = target
	var t: SceneTreeTimer = get_tree().create_timer(real_sec, true, false, true)
	t.timeout.connect(_end_slow)

func _end_slow() -> void:
	base_time_scale = 1.0
	Engine.time_scale = 1.0

# ---------------- Main loop ----------------

func _process(delta: float) -> void:
	_update_hitstop()
	clock_t += delta
	if ult_cut_t > 0.0:
		ult_cut_t = max(0.0, ult_cut_t - delta)
	if arise_cine_t > 0.0:
		arise_cine_t = max(0.0, arise_cine_t - delta)
		_arise_cine_tick(delta)
	if boss_intro_t > 0.0:
		boss_intro_t = max(0.0, boss_intro_t - delta)
	if fov_punch > 0.0:
		fov_punch = max(0.0, fov_punch - delta * 15.0)
	_update_camera(delta)
	if state == "menu":
		_update_hub_walk(delta)
		_animate_hub()
		return
	if state != "gate" or player == null:
		return
	if not get_tree().paused and not test_mode:
		save["play_sec"] = float(save.get("play_sec", 0.0)) + delta
		perf_acc += delta
		perf_frames += 1
		if perf_acc >= 4.0:
			var avg_fps: float = float(perf_frames) / max(perf_acc, 0.001)
			perf_acc = 0.0
			perf_frames = 0
			if bool(settings().get("auto_quality", true)) and not perf_downgraded and avg_fps < 23.0:
				if str(settings().get("quality", "MEDIUM")) != "LOW":
					perf_downgraded = true
					set_quality("LOW")
					if ui != null:
						ui.toast("AUTO QUALITY: LOW", Color(1.0, 0.86, 0.45))
					print("[GATES] AUTO_QUALITY LOW fps=%.1f" % avg_fps)
	if tutorial_active:
		_tutorial_update()
	for id in SKILL_IDS:
		if float(skill_cds.get(id, 0.0)) > 0.0:
			skill_cds[id] = max(0.0, float(skill_cds[id]) - delta)
	if pending_skill_id != "":
		pending_skill_t -= delta
		if pending_skill_t <= 0.0:
			var pid: String = pending_skill_id
			pending_skill_id = ""
			pending_skill_t = 0.0
			if player != null and is_instance_valid(player) and player.alive and state == "gate":
				_apply_skill(pid)
	if qte_cd > 0.0:
		qte_cd = max(0.0, qte_cd - delta)
	if qte_active:
		if player == null or not player.alive or qte_target == null or not is_instance_valid(qte_target) or not qte_target.alive:
			cancel_qte()
		else:
			qte_t -= delta
			if qte_t <= 0.0:
				cancel_qte()
				print("[GATES] QTE_MISS")
	if shadow_focus_t > 0.0:
		shadow_focus_t -= delta
		if shadow_focus_t <= 0.0:
			shadow_focus = null
	if ult_seq_active:
		_ult_seq_tick(delta)
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_hits = 0
	if domain_node != null and is_instance_valid(domain_node):
		domain_timer -= delta
		domain_tick -= delta
		domain_node.global_position = Vector3(player.global_position.x, 0.08, player.global_position.z)
		if domain_tick <= 0.0 and player.alive:
			domain_tick = 0.45
			_domain_pulse()
		if domain_timer <= 0.0:
			domain_node.queue_free()
			domain_node = null
	if player.alive and not move_marked and player.moved_total > 2.0:
		move_marked = true
		print("[GATES] MOVE")
	if not player.alive:
		return
	if challenge_mode == "blitz" and not gate_cleared and player.alive:
		var blitz_secs: float = float(Time.get_ticks_msec() - run_start_ms) / 1000.0
		if blitz_secs >= float(BLITZ_LIMIT):
			print("[GATES] BLITZ_TIMEOUT")
			if ui != null:
				ui.toast("TIME UP", Color(1.0, 0.5, 0.4))
			player.hp = 0.0
			player.alive = false
			on_player_dead()
			return
	_update_hazards(delta)
	prune_t -= delta
	if prune_t <= 0.0:
		prune_t = 1.0
		enemies = enemies.filter(func(x): return is_instance_valid(x))
		shadows = shadows.filter(func(x): return is_instance_valid(x))
		projectiles = projectiles.filter(func(x): return is_instance_valid(x))
		pickups = pickups.filter(func(x): return is_instance_valid(x))
	var alive_count: int = 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			alive_count += 1
	if not boss_spawned and not gate_cleared:
		if wave_active and alive_count == 0:
			wave_active = false
			wave_idx += 1
			wave_delay = 1.2
		if not wave_active and wave_delay > 0.0:
			wave_delay -= delta
			if wave_delay <= 0.0:
				if wave_idx >= wave_total():
					if tower and (tower_cur % 5) != 0:
						_tower_floor_clear()
					else:
						boss_spawned = true
						_spawn_enemy("boss", Vector3(0, 0, -5.0), true)
				else:
					_spawn_wave()
	elif boss_spawned and not gate_cleared and not result_pending:
		if arise_pending:
			arise_timer -= delta
			if arise_timer <= 0.0:
				arise_pending = false
				_complete_gate(false)
	# soft separation between enemies
	var n: int = enemies.size()
	for i in range(n):
		var a = enemies[i]
		if not is_instance_valid(a) or not a.alive:
			continue
		for j in range(i + 1, n):
			var b = enemies[j]
			if not is_instance_valid(b) or not b.alive:
				continue
			var d: Vector3 = a.global_position - b.global_position
			d.y = 0.0
			var dl: float = d.length()
			if dl > 0.01 and dl < 1.15:
				var push: Vector3 = d.normalized() * (1.15 - dl) * 0.35
				a.global_position += push
				b.global_position -= push
			elif dl <= 0.01:
				a.global_position += Vector3(0.2, 0, 0)

func _arise_cine_tick(delta: float) -> void:
	if not arise_cine_active:
		return
	var dur: float = max(arise_cine_dur, 0.1)
	var pr: float = clamp(1.0 - arise_cine_t / dur, 0.0, 1.0)
	for n in arise_cine_nodes:
		if not is_instance_valid(n):
			continue
		var rec: Dictionary = n
		if str(rec["kind"]) == "monarch":
			var m: Dictionary = rec["model"]
			var mroot: Node3D = m["root"]
			if not is_instance_valid(mroot):
				continue
			var want_a: float = clamp(pr / 0.3, 0.0, 1.0) * 0.92
			if pr > 0.84:
				want_a *= clamp((1.0 - pr) / 0.16, 0.0, 1.0)
			Models.set_alpha(m["cine_mats"], want_a)
			var rise: float = clamp(pr / 0.55, 0.0, 1.0)
			mroot.position.y = arise_cine_pos.y - 0.9 + rise * 0.9
			if camera != null:
				var to_c: Vector3 = camera.global_position - mroot.position
				mroot.rotation.y = atan2(to_c.x, to_c.z)
			(m["arm_r"] as Node3D).rotation = Vector3(-0.4 - 0.55 * sin(pr * PI), 0.0, -0.5 - 0.4 * sin(pr * PI))
			(m["arm_l"] as Node3D).rotation = Vector3(-0.3, 0.0, 0.55 + 0.45 * sin(pr * PI))
	if arise_cine_step == 0 and pr >= 0.28:
		arise_cine_step = 1
		Fx.ring_pulse(world, arise_cine_pos, Color(0.6, 0.34, 1.0), 6.0, 0.8)
		Fx.smoke_rise(world, arise_cine_pos, 30)
		_arise_find_soldier(arise_cine_pos)
		if audio != null and not test_mode:
			audio.play("rise", 0.85, 0.9)
	elif arise_cine_step == 1 and pr >= 0.62:
		arise_cine_step = 2
		Fx.pillar_burst(world, arise_cine_pos, Color(0.72, 0.62, 1.0), 1.5, 7.0, 0.9)
		Fx.ring_pulse(world, arise_cine_pos, Color(0.85, 0.92, 1.0), 3.2, 0.55)
	if arise_cine_t <= 0.0:
		arise_cine_active = false

func _update_camera(delta: float) -> void:
	if camera == null:
		return
	var st: Dictionary = settings()
	var want_fov: float = 62.0
	if state != "menu":
		want_fov = float(st.get("fov", 62)) + fov_punch
	if absf(camera.fov - want_fov) > 0.05:
		camera.fov = lerp(camera.fov, want_fov, clamp(delta * 6.0, 0.0, 1.0))
	var shake_off: Vector3 = Vector3.ZERO
	if cam_shake > 0.0:
		cam_shake = max(0.0, cam_shake - delta * 2.6)
		if bool(st.get("shake", true)):
			shake_off = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), 0.0) * cam_shake * 0.35
		if not bool(st.get("shake", true)):
			fov_punch = 0.0
	if state == "menu":
		var root_pos: Vector3 = Vector3(0.0, 0.0, 1.2)
		if not hub_model.is_empty() and hub_model.has("root") and is_instance_valid(hub_model["root"]):
			root_pos = (hub_model["root"] as Node3D).position
		var hcx: float = root_pos.x * 0.42
		var hcz: float = root_pos.z * 0.42
		var hyaw: float = hub_cam_yaw + sin(clock_t * 0.28) * 0.10
		var hr: float = 4.9
		var cpos: Vector3 = Vector3(hcx + sin(hyaw) * hr, 2.35, hcz + 0.55 + cos(hyaw) * hr)
		camera.position = camera.position.lerp(cpos, clamp(delta * 3.2, 0.0, 1.0))
		camera.look_at(Vector3(hcx, 1.48, hcz - 1.15), Vector3.UP)
		return
	if arise_cine_active and arise_cine_t > 0.0:
		var cdur: float = max(arise_cine_dur, 0.1)
		var cpr: float = clamp(1.0 - arise_cine_t / cdur, 0.0, 1.0)
		var ang: float = cam_yaw + 0.55 + cpr * PI * 1.15
		var rad: float = 4.9 - 0.9 * cpr
		var cyh: float = 1.35 + sin(cpr * PI) * 1.25
		var acp: Vector3 = arise_cine_pos + Vector3(sin(ang) * rad, cyh, cos(ang) * rad)
		camera.position = camera.position.lerp(acp, clamp(delta * 9.0, 0.0, 1.0))
		camera.look_at(arise_cine_pos + Vector3(0.0, 1.15, 0.0), Vector3.UP)
		return
	if player != null:
		if boss_intro_t > 0.0 and boss != null and is_instance_valid(boss):
			var bp: Vector3 = boss.global_position
			var bh: float = 2.6
			if boss.model.has("height"):
				bh = float(boss.model["height"])
			var drift: float = sin(clock_t * 0.9) * 0.7
			var cam_pos: Vector3 = bp + Vector3(4.2 + drift, bh * 0.8 + 0.8, 6.2)
			camera.position = camera.position.lerp(cam_pos, clamp(delta * 4.5, 0.0, 1.0))
			camera.look_at(bp + Vector3(0, bh * 0.55, 0), Vector3.UP)
			return
		var first: bool = str(st.get("camera", "third")) == "first" and player.alive
		if player.model.has("root") and is_instance_valid(player.model["root"]):
			(player.model["root"] as Node3D).visible = not first
		var fwd_h: Vector3 = Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
		if first:
			player.rotation.y = cam_yaw + PI
			var eye: Vector3 = player.eye_pos() + fwd_h * 0.22
			var bob: float = sin(player.anim_t * 11.0) * 0.035 * clamp(player.vel.length() / max(player.speed, 0.1), 0.0, 1.0)
			camera.position = camera.position.lerp(eye + Vector3(0.0, bob, 0.0), clamp(delta * 16.0, 0.0, 1.0)) + shake_off * 0.35
			camera.look_at(eye + fwd_h * 6.0 + Vector3(0.0, 0.42 - (cam_pitch - 0.30) * 4.5, 0.0), Vector3.UP)
			_animate_fp(delta)
		else:
			var flat: float = cam_dist * cos(cam_pitch)
			var want: Vector3 = player.global_position - fwd_h * flat + Vector3(0.0, 1.3 + cam_dist * sin(cam_pitch), 0.0)
			camera.position = camera.position.lerp(want, clamp(delta * 8.0, 0.0, 1.0)) + shake_off
			camera.look_at(player.global_position + Vector3(0.0, 1.35, 0.0) + fwd_h * 0.9, Vector3.UP)

func _animate_fp(delta: float) -> void:
	if fp_model.is_empty() or not fp_model.has("root") or player == null or not is_instance_valid(player):
		return
	var root: Node3D = fp_model["root"]
	if not root.visible:
		return
	var base_pos: Vector3 = Vector3(0.34, -0.32, -0.62)
	var run: float = clamp(player.vel.length() / max(player.speed, 0.1), 0.0, 1.0)
	var bob: float = sin(player.anim_t * 9.0) * 0.016 * run + sin(player.anim_t * 2.1) * 0.006
	var sway: float = sin(player.anim_t * 4.5) * 0.012 * run
	var rot: Vector3 = Vector3(-4.0, -16.0, 10.0)
	var pos: Vector3 = base_pos + Vector3(sway, bob, 0.0)
	if player.attack_anim > 0.0:
		var p: float = 1.0 - clamp(player.attack_anim / 0.34, 0.0, 1.0)
		var sw: float = sin(p * PI)
		rot = Vector3(-4.0 - sw * 64.0, -16.0 + sw * 30.0, 10.0 - sw * 38.0)
		pos = base_pos + Vector3(-0.07 * sw, 0.05 * sw, -0.16 * sw)
	root.position = pos
	root.rotation_degrees = rot

func _animate_hub() -> void:
	var t: float = clock_t
	var dt: float = get_process_delta_time()
	if not hub_model.is_empty() and hub_model.has("hips"):
		var moving: float = clamp(hub_move.length(), 0.0, 1.0)
		var hips: Node3D = hub_model["hips"]
		hips.position = Vector3(0, 0.92 + sin(t * 1.8) * 0.015 - absf(sin(t * 9.0)) * 0.04 * moving, 0)
		var arm_l: Node3D = hub_model["arm_l"]
		var arm_r: Node3D = hub_model["arm_r"]
		var sw: float = sin(t * 9.0) * 0.5 * moving
		arm_l.rotation = Vector3(sw + sin(t * 1.5) * 0.06 * (1.0 - moving), 0.0, 0.1 + sin(t * 1.2) * 0.03)
		arm_r.rotation = Vector3(-sw * 0.7 - 0.25 + sin(t * 1.5) * 0.06 * (1.0 - moving), 0.0, -0.1)
		if hub_model.has("leg_l") and hub_model.has("leg_r"):
			(hub_model["leg_l"] as Node3D).rotation = Vector3(-sw, 0.0, 0.0)
			(hub_model["leg_r"] as Node3D).rotation = Vector3(sw, 0.0, 0.0)
		if hub_model.has("head"):
			(hub_model["head"] as Node3D).rotation = Vector3(0.0, sin(t * 0.45) * 0.3 * (1.0 - moving), 0.0)
	var hpos: Vector3 = Vector3(0.0, 0.0, 1.2)
	if not hub_model.is_empty() and hub_model.has("root"):
		hpos = (hub_model["root"] as Node3D).position
	for i in range(hub_npcs.size()):
		var np: Dictionary = hub_npcs[i]
		if not np.has("model"):
			continue
		var m: Dictionary = np["model"]
		var ph: float = float(np["phase"])
		var npos: Vector3 = np["pos"] as Vector3
		var hdist: float = Vector2(hpos.x - npos.x, hpos.z - npos.z).length()
		# name plate only when the hunter is close (about 3 m)
		if np.has("pill"):
			var pill: Dictionary = np["pill"]
			var proot: Node3D = pill["root"]
			proot.visible = hdist <= 3.0
			if proot.visible:
				proot.position.y = 2.16 + sin(t * 2.0 + ph) * 0.025
		# speech bubble: bobs, fades out after a few seconds or when the hunter walks off
		if np.has("bubble"):
			var bub: Label3D = np["bubble"]
			if bub.visible:
				np["bubble_t"] = float(np.get("bubble_t", 0.0)) - dt
				bub.position.y = 2.62 + sin(t * 3.0) * 0.03
				if float(np["bubble_t"]) <= 0.0 or hdist > 6.5:
					bub.visible = false
		# idle animation: breathing, weight shift, small gestures, looking around
		if m.has("hips"):
			var h: Node3D = m["hips"]
			var hy: float = 0.92 + sin(t * 1.6 + ph) * 0.02
			if str(np["id"]) == "envoy":
				hy += 0.06 + sin(t * 1.2 + ph) * 0.05
			h.position = Vector3(0, hy, 0)
			var near_now: bool = hdist < 3.4
			h.rotation = Vector3(0.0, 0.0, sin(t * 0.45 + ph) * (0.015 if near_now else 0.035))
		if m.has("arm_l") and m.has("arm_r"):
			var al: Node3D = m["arm_l"]
			var ar: Node3D = m["arm_r"]
			var g: float = sin(t * 1.25 + ph)
			var g2: float = sin(t * 1.25 + ph + 0.8)
			var nid: String = str(np["id"])
			if nid == "keeper":
				al.rotation = Vector3(0.06 * g, 0.0, 0.12)
				ar.rotation = Vector3(-0.08 * g2 - 0.1, 0.0, -0.08)
			elif nid == "staff":
				# one arm folded across the chest, the other resting
				al.rotation = Vector3(-0.85 + 0.05 * g, 0.0, 0.35)
				ar.rotation = Vector3(-0.25 + 0.12 * g2, 0.0, -0.12)
			elif nid == "envoy":
				al.rotation = Vector3(-0.3 + 0.3 * g, 0.0, 0.35 + 0.25 * g2)
				ar.rotation = Vector3(-0.3 - 0.3 * g2, 0.0, -0.35 - 0.25 * g)
			else:
				al.rotation = Vector3(sin(t * 1.3 + ph) * 0.14, 0.0, 0.1)
				ar.rotation = Vector3(-0.25 + sin(t * 1.3 + ph + 0.8) * 0.16, 0.0, -0.1)
		if m.has("head"):
			var to_h: Vector3 = hpos - npos
			var near: bool = Vector2(to_h.x, to_h.z).length() < 3.0
			var want_ry: float = float(np["ry"])
			if near:
				want_ry = atan2(to_h.x, to_h.z)
			var rr: Node3D = m["root"]
			rr.rotation.y = lerp_angle(rr.rotation.y, want_ry, 0.06)
			(m["head"] as Node3D).rotation = Vector3(0.0, sin(t * 0.55 + ph) * (0.1 if near else 0.4), 0.0)
		if np["mark"] != null and is_instance_valid(np["mark"]):
			var mk: MeshInstance3D = np["mark"]
			mk.rotation_degrees = Vector3(0, t * 90.0, 45)
			mk.position.y = 2.4 + sin(t * 2.2) * 0.07
	for pn in hub_fx_nodes:
		var rec: Dictionary = pn
		var ring: MeshInstance3D = rec["ring"]
		var pgi: int = int(rec["idx"])
		var sel: bool = pgi == selected_gate
		var unl: bool = gate_unlocked(pgi)
		if ring != null and is_instance_valid(ring):
			var sc: float = 1.0 + (0.07 * (0.5 + 0.5 * sin(t * 3.2)) if sel else 0.0)
			ring.scale = Vector3(sc, sc, sc)
		if rec.has("mat") and rec["mat"] != null:
			var psm: ShaderMaterial = rec["mat"]
			var pw: float = 0.26 if not unl else (1.45 if sel else 0.95)
			psm.set_shader_parameter("t", t * (1.6 if sel else 1.0) + float(pgi) * 0.7)
			psm.set_shader_parameter("power", pw)
		if rec.has("pivot") and rec["pivot"] != null and is_instance_valid(rec["pivot"]):
			var pv: Node3D = rec["pivot"]
			pv.rotation.z = t * (1.5 if sel else 0.7) * (1.0 if unl else 0.25)
	# one full gate title over the selected arch (never more than one, so nothing collides)
	if hub_sel_label != null and is_instance_valid(hub_sel_label) and selected_gate >= 0 and selected_gate < GATES.size() and selected_gate < hub_portals.size():
		var gg: Dictionary = GATES[selected_gate]
		var gc: Color = gg["accent"]
		hub_sel_label.text = str(gg["name"])
		hub_sel_label.position = Vector3(hub_portals[selected_gate].x, 4.66, float(hub_portals[selected_gate].z) + 0.15)
		hub_sel_label.modulate = gc.lerp(Color(1.0, 1.0, 1.0), 0.45)
