extends Node3D

const SaveData = preload("res://scripts/SaveData.gd")
const Lang = preload("res://scripts/Lang.gd")
const Models = preload("res://scripts/Models.gd")
const Cast = preload("res://scripts/Cast.gd")
const Fx = preload("res://scripts/Fx.gd")
const UIScript = preload("res://scripts/UI.gd")
const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")
const ShadowScript = preload("res://scripts/Shadow.gd")
const ProjectileScript = preload("res://scripts/Projectile.gd")
const PickupScript = preload("res://scripts/Pickup.gd")
const AudioScript = preload("res://scripts/Audio.gd")
const Story = preload("res://scripts/Story.gd")
const Anim = preload("res://scripts/Anim.gd")
const Combat = preload("res://scripts/Combat.gd")
const Modes = preload("res://scripts/Modes.gd")
const AriseCineScript = preload("res://scripts/AriseCine.gd")
const ClassTable = preload("res://scripts/ClassTable.gd")
const ClassOfferScript = preload("res://scripts/ClassOffer.gd")
const AriseHoloScript = preload("res://scripts/AriseHolo.gd")
const SquadPoolScript = preload("res://scripts/SquadPool.gd")
const NetScript = preload("res://scripts/Net.gd")

# 5.8: hub army standing spots - plaza edge, 6-9 m from the hub camera, biased to the sides
# so the centre of the frame stays open (index order = left, right, inner left, inner right).
const HUB_ARMY_SPOTS: Array = [Vector3(-6.4, 0.18, 0.8), Vector3(6.4, 0.18, 0.8), Vector3(-3.4, 0.18, -0.4), Vector3(3.4, 0.18, -0.4)]
# 5.8: world ARISE prompt (ground telegraph ring + world-space ARISE word) fade-in time
const ARISE_PROMPT_FADE: float = 0.2
# 6.1: squad toggle - the hunter's shadow pool (Instinct's 16:21Z numbers): idle 1.1 m wide
# x 0.6 deep at alpha 0.30; summon grows it over 0.25 s to 0.9 + 0.45 n wide at alpha 0.70,
# each shadow rises out of the disc edge 0.09 s apart over 0.45 s; dismiss kneels 0.40 s
# then sinks 0.50 s; the disc shrinks back to idle over 0.30 s.
# 6.2: idle pool = the hunter's own ground shadow (Models.add_blob 1.5, 0.42)
const SQUAD_POOL_IDLE_W: float = 1.5
const SQUAD_POOL_IDLE_D: float = 1.5
const SQUAD_POOL_IDLE_ALPHA: float = 0.42
const SQUAD_POOL_SUMMON_ALPHA: float = 0.70
const SQUAD_POOL_GROW: float = 0.25
const SQUAD_POOL_SHRINK: float = 0.30
const SQUAD_RISE_START: float = 0.18
const SQUAD_RISE_STAGGER: float = 0.09
const SQUAD_RISE_TIME: float = 0.45
# 6.3: the grown circle sits BEHIND the hunter (Instinct's frame-by-frame read, Ace's call): the
# idle shadow stays under his feet, the disc grows backwards along -facing into a circle whose
# near edge is at his heels (centre offset back ~radius), and the shadows rise from / sink into
# that circle in an arc inside it. The behind vector is latched from the hunter's facing at the
# moment summon or dismiss fires.
const SQUAD_SPAWN_ARC: float = 1.25          # half-arc of the spawn fan behind the hunter (rad, ~72 deg)
const SQUAD_SPAWN_RADIUS_K: float = 0.60     # spawn arc radius as a fraction of the behind-circle radius
# 6.4: the pool circle is sized to fit the real summoned shadows (their own true size restored);
# 6.6 replaces its fit-margin formula below with a per-shadow sum (see _squad_fit_radius).
# 6.6: the circle radius is built from EVERY chosen shadow's own footprint (its own half-width):
# the biggest one sets the base (1.4 x its half-width) and each further shadow adds 1.15 x its
# OWN half-width (not one shared value). 1 -> 2 -> 3 -> 5 shadows and goblin- vs giant-scale
# sets read as clearly different circles; the spawn fan at 0.60 x R keeps 2-5 neighbours apart.
const SQUAD_FOOT_RATIO_DEF: float = 0.30     # footprint radius / height of a humanoid shadow body
const SQUAD_FOOT_RATIO_V4: float = 0.49      # storm sovereign shade (gate 4): the wing slabs are wide
const SQUAD_POOL_FIT_ONE_K: float = 1.4      # one chosen shadow: radius = 1.4 x its own half-width
const SQUAD_POOL_FIT_ADD_K: float = 1.15     # each further chosen shadow adds 1.15 x its own half-width
const SQUAD_POOL_FIT_MIN_R: float = 1.0      # grown floor (idle radius is 0.75; a single small shadow still grows a bit)
# 7.0: THE JOB CHANGE QUEST - the manga-accurate trial (Solo Leveling ch 37-45). A sealed
# cathedral dungeon: colonnade corridor -> vaulted knight hall -> great door -> throne room
# (Blood-Red Commander Igris) -> the trial (knight puppets summoned by hooded magi) -> the
# class assignment. The clock counts UP from 00:00:00; the longer you last the more points.
# Locked in: no pause/back/exit while alive, but Settings stays reachable; potions and the
# shop are restricted here; level ups give no status healing.
const CLASS_GATE_IDX: int = 3
const CLASS_QUEST_EXPECTED_TIME: float = 120.0
const CLASS_QUEST_EXPECTED_TIME_TEST: float = 8.0
const CLASS_QUEST_BONUS_POINTS: int = 25
const CLASS_QUEST_CLEAR_POINTS: int = 25
const CLASS_QUEST_PERFECT_LIMIT: int = 150
const CLASS_QUEST_TIME_POINTS_EVERY: float = 10.0
const CLASS_CORRIDOR_KILLS: int = 5
const CLASS_CORRIDOR_TIME: float = 18.0
const CLASS_CORRIDOR_TIME_TEST: float = 3.0
const CLASS_HALL_KILLS: int = 10
const CLASS_HALL_TIME: float = 26.0
const CLASS_HALL_TIME_TEST: float = 4.5
const CLASS_DOOR_DELAY: float = 6.0
const CLASS_DOOR_DELAY_TEST: float = 1.0
const CLASS_TRIAL_MAGI: int = 3
const CLASS_TRIAL_SUMMON_START: float = 3.4
const CLASS_TRIAL_SUMMON_END: float = 0.7
const CLASS_TRIAL_SUMMON_RAMP: float = 45.0
const CLASS_ARISE_TRIES: int = 3
# 7.0: the in-gate store (every normal gate; the job change gate is restricted)
const GATE_SHOP_ITEMS: Array = [
	{"id": "potion", "name": "HEALING POTION", "cost": 60, "desc": "Restores 40% health. Drink it from the POTION button or the inventory."},
	{"id": "gpotion", "name": "GREATER POTION", "cost": 140, "desc": "Restores 75% health. Drink it from the POTION button or the inventory."},
	{"id": "spotion", "name": "STAMINA POTION", "cost": 50, "desc": "Restores 60% stamina. Drink it from the POTION button or the inventory."},
	{"id": "mpotion", "name": "MANA POTION", "cost": 60, "desc": "Restores 60% mana. Drink it from the POTION button or the inventory."},
	{"id": "weapon_copy", "name": "WEAPON COPY", "cost": 500, "desc": "Adds a copy of a weapon you own (or unlocks the next weapon class)."},
	{"id": "gear_cache", "name": "GEAR CACHE", "cost": 200, "desc": "A random piece of gear for your rank."},
	{"id": "shades5", "name": "5 SHADES", "cost": 120, "desc": "Shades raise your Shadow Army level."}
]
# 7.1: skills are gated by stamina (spent per skill, regenerating over time) and drawn from mana;
# per-skill cooldown timers are gone. Potions: heal, greater heal, stamina and mana.
const STAMINA_MAX: float = 100.0
const STAMINA_REGEN: float = 16.0
const MANA_MAX: float = 100.0
const MANA_REGEN: float = 5.0
const POTION_KINDS: Array = ["heal", "great", "stamina", "mana"]
# 5.9: class gate, the offer, and the world ARISE hologram
var class_gate: bool = false
var class_gate_armed: bool = false
var class_gate_prev_gate: int = -1
var class_gate_replay: bool = false
var class_offer_on: bool = false
var class_offer_step: int = 0
var class_offer_wait: float = 0.0
var class_offer_line: int = 0
var class_offer_node = null
var class_offer_pick: String = ""
# 7.0: class quest state (phases: window -> corridor -> hall -> door -> throne -> arise -> trial -> results -> offer)
var class_quest_phase: String = ""
var class_quest_phase_t: float = 0.0
var class_quest_time: float = 0.0
var class_quest_kills: int = 0
var class_quest_kills_phase: int = 0
var class_quest_spawn_t: float = 0.0
var class_quest_win_t: float = 0.0
var class_quest_magi_alive: int = 0
var class_quest_magi_drops: int = 0
var class_quest_puppets: int = 0
var class_quest_heartstone_picked: bool = false
var class_quest_heartstone_used: bool = false
var class_quest_trial_pending: float = -1.0
var class_quest_result_lines: Array = []
var class_quest_result_step: int = 0
var class_quest_result_t: float = 0.0
var class_quest_results_on: bool = false
var class_quest_total: int = 0
var class_quest_arch: Dictionary = {}
var class_quest_heartstone = null
var class_quest_done: bool = false
var class_quest_intro_line: int = 0
var class_quest_intro_t: float = 0.0
var class_quest_door_open: bool = false
# 7.0: boss arising - three dice tries
var arise_tries_left: int = 0
var last_player_hit = null
var arise_holo = null
# 6.0: gate close flow - the boss waits for the ARISE confirm (no timeout), then the
# hunter roams free and leaves only through the exit hologram button in the room centre
var gate_boss_down: bool = false
var arise_done_pending: bool = false
# 7.10: leaving a gate happens by walking into the arena portal (no leave hologram button)
const PORTAL_PROMPT_R: float = 6.5
const PORTAL_ENTER_R: float = 2.6
const PORTAL_DWELL: float = 0.45
var gate_exit_on: bool = false
var gate_exit_pressed: bool = false
var gate_portal_pos: Vector3 = Vector3(0.0, 0.0, -14.0)
var gate_portal_mat: StandardMaterial3D = null
var gate_portal_base_col: Color = Color(1.0, 1.0, 1.0, 1.0)
var gate_portal_prompt: Node3D = null
var gate_portal_label: Label3D = null
var gate_portal_prompt_t: float = 0.0
var gate_portal_dwell: float = 0.0
var gate_portal_near: bool = false
var tutorial_ask_open: bool = false

const SKILL_IDS: Array = ["ruler", "stealth", "dash", "bloodlust", "rush", "domain", "command", "frost"]
const SKILL_INFO: Dictionary = {
	"ruler": {"name": "Ruler's Hand", "short": "HAND", "cd": 12.0, "desc": "Pulls nearby enemies toward you and deals damage. Bigger reach and damage each level."},
	"stealth": {"name": "Stealth", "short": "VEIL", "cd": 18.0, "desc": "Vanish; enemies lose track of you. Longer each level."},
	"dash": {"name": "Dash", "short": "DASH", "cd": 6.0, "desc": "Blink forward, untouchable, cutting enemies in the path. Longer and stronger each level."},
	"bloodlust": {"name": "Bloodlust", "short": "RAGE", "cd": 16.0, "desc": "Enemies flee in fear, slow down and take bonus damage. Longer and stronger each level."},
	"rush": {"name": "Dagger Rush", "short": "RUSH", "cd": 10.0, "desc": "Hurl a fan of flying daggers. More daggers and damage each level."},
	"domain": {"name": "Monarch's Domain", "short": "DOMAIN", "cd": 25.0, "desc": "A dark field that slows and burns enemies inside. Wider and stronger each level."},
	"command": {"name": "Shadow Command", "short": "ORDER", "cd": 18.0, "desc": "Command every shadow to strike: they leap onto enemies, hit harder and move faster for a few seconds. Also staggers enemies near you."},
	"frost": {"name": "Frost Nova", "short": "FROST", "cd": 20.0, "desc": "A ring of ice bursts out around you, damaging and slowing every enemy close by. Bigger and colder each level."}
}
# 3.3: progressive skill unlocking - the order skills open up in, and what opens each one
const SKILL_UNLOCK_ORDER: Array = ["ruler", "dash", "stealth", "bloodlust", "rush", "domain", "command", "frost"]
const SKILL_UNLOCK_INFO: Dictionary = {
	"ruler": {"kind": "start", "n": 0, "text": "Unlocked from the start", "short": "START"},
	"dash": {"kind": "level", "n": 3, "text": "Reach level 3", "short": "LV 3"},
	"stealth": {"kind": "clear", "n": 0, "text": "Clear the E-rank gate", "short": "E GATE"},
	"bloodlust": {"kind": "level", "n": 6, "text": "Reach level 6", "short": "LV 6"},
	"rush": {"kind": "clear", "n": 1, "text": "Clear the D-rank gate", "short": "D GATE"},
	"domain": {"kind": "clear", "n": 2, "text": "Clear the C-rank gate", "short": "C GATE"},
	"command": {"kind": "clear", "n": 3, "text": "Clear the B-rank gate", "short": "B GATE"},
	"frost": {"kind": "clear", "n": 4, "text": "Clear the A-rank gate", "short": "A GATE"}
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
	{"id": "swift", "name": "SWIFT", "desc": "skill stamina costs 25% less", "cd": 0.75},
	{"id": "rich", "name": "GOLD RUSH", "desc": "gold rewards +70%", "gold": 1.7},
	{"id": "tank", "name": "STONE SKIN", "desc": "you take 20% less damage", "def": 0.2}
]
const INV_MAX: int = 30
const RANKS: Array = ["E", "D", "C", "B", "A", "S", "SS", "SSS", "NATIONAL", "SEALED", "MONARCH"]
const RANK_THRESHOLDS: Array = [0, 60, 150, 300, 520, 860, 1400, 2200, 3400, 5200, 7200]
const RANK_LABELS: Dictionary = {"E": "E", "D": "D", "C": "C", "B": "B", "A": "A", "S": "S", "SS": "SS", "SSS": "SSS", "NATIONAL": "NATIONAL LEVEL", "SEALED": "THE SEALED", "MONARCH": "SHADOW MONARCH"}
const WEAPON_NAMES: Array = ["Worn Dagger", "Kasaka's Venom Fang", "Knight Killer", "Baruka's Dagger", "Kamish's Wrath"]
const WEAPON_STORY_REQ: Array = [0, 9, 20, 25, 50]
const DEMON_DAGGERS_CH: int = 35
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
const TOWER_MAX: int = 100
const TOWER_STEP: int = 5
const TOWER_BOSSES: Array = [
	{"floor": 5, "kind": "serpent", "name": "Giant Serpent"},
	{"floor": 10, "kind": "wyvern", "name": "Wyvern"},
	{"floor": 15, "kind": "stone_colossus", "name": "Giant Colossus"},
	{"floor": 20, "kind": "echo", "name": "Shadow Monarch's Echo"},
	{"floor": 25, "kind": "sovereign", "name": "Storm Sovereign"},
	{"floor": 30, "kind": "monarch", "name": "Eclipse Monarch"},
	{"floor": 35, "kind": "emperor", "name": "The First Monarch"},
	{"floor": 40, "kind": "cardinal", "name": "Drowned Cardinal"},
	{"floor": 45, "kind": "architect", "name": "The Architect"},
	{"floor": 50, "kind": "absolute", "name": "The Absolute Being"},
	{"floor": 55, "kind": "serpent", "name": "Abyssal Serpent"},
	{"floor": 60, "kind": "behemoth", "name": "Magma Behemoth"},
	{"floor": 65, "kind": "sovereign", "name": "Tempest Sovereign"},
	{"floor": 70, "kind": "monarch", "name": "Eclipse Monarch Reborn"},
	{"floor": 75, "kind": "emperor", "name": "The First Monarch Reborn"},
	{"floor": 80, "kind": "cardinal", "name": "Drowned Cardinal Reborn"},
	{"floor": 85, "kind": "tyrant", "name": "Winter's Tyrant Reborn"},
	{"floor": 90, "kind": "architect", "name": "The Architect Reborn"},
	{"floor": 95, "kind": "seraph", "name": "Void Seraph Reborn"},
	{"floor": 100, "kind": "absolute", "name": "The Absolute Being Reborn"}
]
const GATE_RANK_REQS: Array = ["E", "D", "C", "B", "A", "S", "S", "SS", "SS", "SSS", "SSS", "SSS", "NATIONAL"]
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
	{"id": "tower100", "name": "Tower Eternal", "desc": "Clear Trial Tower floor 100.", "ev": "tower_floor", "n": 100, "gold": 1500},
	{"id": "knight10", "name": "Armor Breaker", "desc": "Defeat 10 gate knights.", "ev": "knight_kill", "n": 10, "gold": 120},
	{"id": "story10", "name": "Reader of the System", "desc": "Read 10 story chapters.", "ev": "story_read", "n": 10, "gold": 150},
	{"id": "story20", "name": "Lore Keeper", "desc": "Read 20 story chapters.", "ev": "story_read", "n": 20, "gold": 400},
	{"id": "story40", "name": "Manhwa Reader", "desc": "Read 40 story chapters.", "ev": "story_read", "n": 40, "gold": 800},
	{"id": "story58", "name": "The Whole Story", "desc": "Read all 58 story chapters.", "ev": "story_read", "n": 58, "gold": 1500},
	{"id": "rank_ss", "name": "Beyond S", "desc": "Reach SS rank.", "ev": "rank", "n": 6, "gold": 200},
	{"id": "rank_sss", "name": "Sovereign Slayer", "desc": "Reach SSS rank.", "ev": "rank", "n": 7, "gold": 300},
	{"id": "rank_national", "name": "National Level Hunter", "desc": "Reach National Level.", "ev": "rank", "n": 8, "gold": 500},
	{"id": "rank_sealed", "name": "The Sealed", "desc": "Reach The Sealed rank.", "ev": "rank", "n": 9, "gold": 700},
	{"id": "rank_monarch", "name": "Shadow Monarch", "desc": "Become the Shadow Monarch.", "ev": "rank", "n": 10, "gold": 1000}
]

const TUT_COMBAT: Array = [
	{"id": "move", "title": "MOVE", "text": "Drag the left area to walk (or WASD / arrow keys).", "btn": "joystick", "key": "WASD"},
	{"id": "look", "title": "LOOK", "text": "Drag the right side to turn the camera (or , and . keys).", "btn": "look", "key": ",  ."},
	{"id": "attack", "title": "ATTACK COMBO", "text": "Tap ATTACK three times for the 3-hit combo.", "btn": "attack", "key": "SPACE / J"},
	{"id": "dodge", "title": "DODGE", "text": "Tap DODGE to roll through an attack. You are invincible mid-roll.", "btn": "dodge", "key": "SHIFT / K"},
	{"id": "perfect_dash", "title": "PERFECT DASH", "text": "When the training brute winds up, DODGE glows gold. Dodge inside that window for a PERFECT DASH.", "btn": "dodge", "key": "SHIFT / K"},
	{"id": "shadow_step", "title": "SHADOW STEP", "text": "The SHADOW STEP button appears above DODGE for a moment. Tap it to blink behind the enemy.", "btn": "step", "key": "F"},
	{"id": "bars", "title": "STAMINA + MANA", "text": "STAMINA (green bar) pays for skills, MANA (blue bar) for their runes. Both refill over time.", "btn": "", "key": "", "auto": 6.0},
	{"id": "potion", "title": "POTIONS", "text": "Tap the POTION button. HEALING, GREATER, STAMINA and MANA potions live there - tap one to drink it.", "btn": "potion", "key": ""},
	{"id": "shop", "title": "STORE", "text": "SHOP opens the Store: potions and gate boosts for gold. Restricted inside the job change quest.", "btn": "shop", "key": ""},
	{"id": "inventory", "title": "INVENTORY", "text": "Tap INV. Potions, gear, weapons, the blade collection and quest items live here.", "btn": "inventory", "key": ""},
	{"id": "gate_settings", "title": "SETTINGS IN A GATE", "text": "Tap SET. Settings always opens in a gate, even while the job change quest is locked.", "btn": "gate_settings", "key": ""},
	{"id": "rune", "title": "ELEMENTAL RUNES", "text": "Switch runes and ascend rarity in SKILLS.", "btn": "", "key": "", "auto": 5.0},
	{"id": "skill", "title": "SKILL", "text": "Tap your first skill button.", "btn": "skill0", "key": "1"},
	{"id": "swap", "title": "WEAPON SWAP", "text": "Tap SWAP (or R) to switch weapons.", "btn": "swap", "key": "R"},
	{"id": "counter", "title": "COUNTER", "text": "When a heavy attack glows, tap the COUNTER circle to break it and fill the BREAK gauge.", "btn": "qte", "key": "Q / E"},
	{"id": "break", "title": "BREAK GAUGE", "text": "Land a combo finisher to crack its BREAK gauge (x1.5 damage).", "btn": "attack", "key": "SPACE / J"},
	{"id": "ult", "title": "ULTIMATE", "text": "Tap the ULTIMATE bar to unleash MONARCH'S WRATH.", "btn": "ult", "key": "8"},
	{"id": "arise", "title": "ARISE", "text": "Defeat the training goblin, then tap ARISE. On a boss ARISE is a dice roll: 4, 5 or 6 works, three tries.", "btn": "arise", "key": "tap ARISE"},
	{"id": "portal", "title": "LEAVE THROUGH THE PORTAL", "text": "To leave a gate, walk into the glowing portal at the back of the room. ENTER PORTAL appears when you are close - step in to return to the hub.", "btn": "", "key": "", "auto": 7.0},
	{"id": "done", "title": "PRACTICE COMPLETE", "text": "Next: the hub tour.", "btn": "", "key": "", "auto": 3.0}
]

const TUT_HUB: Array = [
	{"panel": "view", "btn": "VIEW", "text": "VIEW spins the plaza camera around your hunter."},
	{"panel": "tutorial", "btn": "TUTORIAL", "text": "TUTORIAL replays this practice dungeon any time."},
	{"panel": "milestones", "btn": "MILESTONES", "text": "MILESTONES track goals for shadows, weapons, hunters, gates, tower and rank - claim their rewards here."},
	{"panel": "hunters", "btn": "HUNTERS", "text": "HUNTERS: set your three team slots and who you play as - a team gives a SUPPORT skill in a gate."},
	{"panel": "shop", "btn": "SHOP", "text": "SHOP: weapons, artifacts, hunters and resources for gold, Shades, Traces and Abyssal shards."},
	{"panel": "activity", "btn": "ACTIVITY", "text": "ACTIVITY: idle gold and EXP pile up while you are away. Claim them here."},
	{"panel": "gates", "btn": "GATES", "text": "GATES: 13 gates, the Trial Tower, challenges, extra modes, side gates, the quest board and the archive."},
	{"panel": "auto", "btn": "", "text": "STORE: inside a normal gate, the SHOP button opens the Store - potions and gate boosts for gold. It is restricted in the job change quest.", "auto": 6.5},
	{"panel": "character", "btn": "CHARACTER", "text": "CHARACTER: spend stat points on STR, AGI, VIT, INT and PER."},
	{"panel": "gear", "btn": "GEAR", "text": "GEAR: equipped gear, spare gear, FORGE and the two weapon slots W1 and W2."},
	{"panel": "shadows", "btn": "SQUAD", "text": "SQUAD: your shadow army. CHOOSE TEAM sets who fights with you, CHOOSE LEADER picks the active leader."},
	{"panel": "skills", "btn": "SKILLS", "text": "SPELLS: upgrade each skill, pick its rune and raise the rune's rarity. Skills spend STAMINA and MANA."},
	{"panel": "codex", "btn": "CODEX", "text": "CODEX: the story so far and your hunter profile."},
	{"panel": "achievements", "btn": "ACHIEVEMENTS", "text": "ACHIEVEMENTS: the feats you have earned."},
	{"panel": "quests", "btn": "QUESTS", "text": "QUESTS: the daily quests. Fail one and your next gate starts with max HP -30%."},
	{"panel": "settings", "btn": "SETTINGS", "text": "SETTINGS: graphics, accessibility, audio, language and save."},
	{"panel": "inventory", "btn": "INVENTORY", "text": "INVENTORY: potions, quest items, gear, weapons and the blade collection."},
	{"panel": "auto", "btn": "", "text": "JOB CHANGE QUEST (GATES > THE GATE): a count-up clock runs from 00:00:00. Survive to Igris; last past the System's predicted fall and beat the magi for bonus points.", "auto": 7.5},
	{"panel": "auto", "btn": "", "text": "Igris drops a heartstone: using it ends the run and forfeits the job. Clearing offers three class cards for your job - REPLAY THE GATE (Change your job) changes it later.", "auto": 7.5},
	{"panel": "auto", "btn": "", "text": "ARISE on a boss is a dice roll: 4, 5 or 6 succeeds, and you get three tries.", "auto": 6.0},
	{"panel": "auto", "btn": "", "text": "LEAVING A GATE: once the boss falls, walk into the gate portal. ENTER PORTAL shows when you are close - step into it to return to the hub.", "auto": 6.5}
]

const MILESTONES: Array = [
	{"id": "first_shadow", "name": "First Shadow", "desc": "ARISE your first shadow.", "kind": "shadows", "n": 1, "reward": {"shades": 15}},
	{"id": "shadow_army", "name": "Shadow Army", "desc": "Hold 5 shadows in your army.", "kind": "shadows", "n": 5, "reward": {"shades": 30, "traces": 2}},
	{"id": "weapon_collector", "name": "Armory", "desc": "Own 5 weapon copies.", "kind": "weapon_copies", "n": 5, "reward": {"gold": 250, "traces": 1}},
	{"id": "hunter_squad", "name": "Hunter Squad", "desc": "Fill all three hunter team slots.", "kind": "hunter_team", "n": 3, "reward": {"gold": 300, "shades": 20}},
	{"id": "gate_breaker", "name": "Gate Breaker", "desc": "Clear 10 gates.", "kind": "clears", "n": 10, "reward": {"gold": 250, "abyssal": 2}},
	{"id": "ult_10", "name": "Wrath Unbound", "desc": "Unleash Monarch's Wrath 10 times.", "kind": "ult", "n": 10, "reward": {"gold": 300}},
	{"id": "rank_a", "name": "A-Rank Hunter", "desc": "Reach A rank.", "kind": "rank", "n": 4, "reward": {"gold": 400, "shades": 25}},
	{"id": "rank_s", "name": "S-Rank Hunter", "desc": "Reach S rank.", "kind": "rank", "n": 5, "reward": {"abyssal": 2, "traces": 3}},
	{"id": "tower_10", "name": "Tower Climber", "desc": "Clear Trial Tower floor 10.", "kind": "tower", "n": 10, "reward": {"shades": 20, "traces": 2}},
	{"id": "evolved_3", "name": "Shadow Commander", "desc": "Evolve 3 shadows.", "kind": "evolved", "n": 3, "reward": {"abyssal": 2, "traces": 2}},
	{"id": "tower_30", "name": "Spire Ascendant", "desc": "Clear Trial Tower floor 30.", "kind": "tower", "n": 30, "reward": {"abyssal": 3, "artifact": "regalia_0"}},
	{"id": "general", "name": "A General Rises", "desc": "Promote a shadow to General (tier 13).", "kind": "promo", "n": 4, "reward": {"abyssal": 4, "traces": 2}},
	{"id": "monarch", "name": "The Shadow Monarch", "desc": "Reach the Shadow Monarch rank.", "kind": "rank", "n": 10, "reward": {"abyssal": 5, "artifact": "regalia_7"}}
]

const SHOP_ITEMS: Array = [
	{"id": "copies", "name": "WEAPON COPY", "cost_key": "gold", "cost": 500, "desc": "Adds a copy of a weapon you own (or unlocks the next weapon class). Two copies let you dual-wield the same weapon in W1 and W2."},
	{"id": "shades10", "name": "10 SHADES", "cost_key": "gold", "cost": 220, "desc": "Shades raise your Shadow Army level."},
	{"id": "artifact", "name": "ARTIFACT PIECE", "cost_key": "abyssal", "cost": 4, "desc": "A random artifact piece you do not own yet. Sets pay out at 2, 4 and 8 pieces."},
	{"id": "trace1", "name": "1 TRACE", "cost_key": "shades", "cost": 25, "desc": "Traces ascend a maxed skill's rune rarity."},
	{"id": "abyss1", "name": "1 ABYSSAL SHARD", "cost_key": "traces", "cost": 5, "desc": "Abyssal shards buy artifact pieces."},
	{"id": "hunter", "name": "RECRUIT HUNTER", "cost_key": "gold", "cost": 1200, "desc": "Recruits the next hunter into your roster."}
]

const AUDIO_CUES: Dictionary = {
	"crit": "[critical hit]", "hurt": "[you took damage]", "dodge": "[dodge whoosh]",
	"skill": "[skill cast]", "ruler": "[heavy hit]", "stealth": "[vanish]", "dash": "[dash]",
	"bloodlust": "[war cry]", "rush": "[dagger volley]", "domain": "[domain pulse]",
	"arise": "[ARISE roar]", "rise": "[shadow rising]",
	"boss": "[boss roar - boss approaches]", "slam": "[heavy slam]", "clear": "[victory chime]",
	"levelup": "[level up]", "rankup": "[rank up]", "quest": "[quest chime]", "ach": "[achievement]",
	"deny": "[locked]", "defeat": "[defeat]",
	"ult": "[Monarch's Wrath unleashes]", "step": "[shadow step]", "break": "[break!]",
	"rune": "[rune chime]", "summon": "[squad summoned]", "support": "[hunter support]",
	"open": "[panel open]", "close": "[panel closed]", "artifact": "[artifact obtained]",
	"milestone": "[milestone claimed]", "hunter": "[hunter joined]"
}

# 5.0: gate timer and gate break (BUILD 8)
const GATE_TIMER_BY_RANK: Dictionary = {
	"E": 300.0, "D": 350.0, "C": 405.0, "B": 455.0, "A": 510.0,
	"S": 565.0, "SS": 615.0, "SSS": 670.0, "NATIONAL": 720.0
}
const GATE_TIMER_WARN_SEC: float = 60.0
const GATE_BREAK_TIME: float = 90.0
const GATE_BREAK_KILLS: int = 12
const GATE_BREAK_WAVE_EVERY: float = 8.0
const GATE_BREAK_MAX_ALIVE: int = 12
# 5.1: shadow roster - on-screen army hard cap (base 2, +1 every 2 Shadow Army levels, max 4)
const SHADOW_ARMY_MAX_ONSCREEN: int = 4

var GATES: Array = [

	{"name": "E-RANK GOBLIN GATE", "rank": "E", "boss": "Goblin Chief", "boss_kind": "chief",
		"accent": Color(0.3, 0.9, 0.7), "floor": Color(0.07, 0.11, 0.09),
		"enemy_skin": Color(0.28, 0.55, 0.3), "enemy_robe": Color(0.3, 0.25, 0.5), "fog": Color(0.04, 0.1, 0.08),
		"waves": [[2, 0], [2, 1], [3, 1], [3, 1]], "reward_gold": 40, "reward_xp": 50},
	{"name": "D-RANK ICE GATE", "rank": "D", "boss": "Frost Warden", "boss_kind": "warden",
		"accent": Color(0.45, 0.8, 1.0), "floor": Color(0.08, 0.1, 0.14),
		"enemy_skin": Color(0.35, 0.5, 0.6), "enemy_robe": Color(0.25, 0.4, 0.65), "fog": Color(0.04, 0.07, 0.11),
		"waves": [[3, 1], [3, 1], [4, 1], [4, 2]], "reward_gold": 60, "reward_xp": 80},
	{"name": "C-RANK FIRE GATE", "rank": "C", "boss": "Flame Behemoth", "boss_kind": "behemoth",
		"accent": Color(1.0, 0.55, 0.25), "floor": Color(0.12, 0.08, 0.07),
		"enemy_skin": Color(0.55, 0.32, 0.2), "enemy_robe": Color(0.6, 0.25, 0.15), "fog": Color(0.12, 0.05, 0.03),
		"waves": [[3, 1], [3, 2], [4, 2], [3, 2], [4, 2]], "reward_gold": 85, "reward_xp": 110},
	{"name": "B-RANK SHADOW GATE", "rank": "B", "boss": "Shadow Monarch's Echo", "boss_kind": "echo",
		"accent": Color(0.75, 0.45, 1.0), "floor": Color(0.08, 0.06, 0.12),
		"enemy_skin": Color(0.3, 0.25, 0.45), "enemy_robe": Color(0.35, 0.2, 0.5), "fog": Color(0.06, 0.03, 0.1),
		"waves": [[4, 2], [3, 2], [4, 2], [3, 3], [4, 2, 1]], "reward_gold": 120, "reward_xp": 150},
	{"name": "A-RANK STORM GATE", "rank": "A", "boss": "Storm Sovereign", "boss_kind": "sovereign",
		"accent": Color(1.0, 0.92, 0.5), "floor": Color(0.09, 0.09, 0.12),
		"enemy_skin": Color(0.42, 0.45, 0.56), "enemy_robe": Color(0.55, 0.48, 0.22), "fog": Color(0.07, 0.07, 0.09),
		"waves": [[4, 2], [4, 2], [3, 3], [4, 3], [4, 2, 1]], "reward_gold": 160, "reward_xp": 200},
	{"name": "S-RANK ECLIPSE GATE", "rank": "S", "boss": "Eclipse Monarch", "boss_kind": "monarch",
		"accent": Color(1.0, 0.35, 0.5), "floor": Color(0.1, 0.05, 0.08),
		"enemy_skin": Color(0.4, 0.22, 0.3), "enemy_robe": Color(0.42, 0.14, 0.24), "fog": Color(0.09, 0.03, 0.06),
		"waves": [[4, 2], [4, 3], [5, 2], [4, 3], [4, 3, 1], [5, 3]], "reward_gold": 220, "reward_xp": 280},
	{"name": "S-RANK MONARCH'S TRIAL", "rank": "S", "boss": "The First Monarch", "boss_kind": "emperor",
		"accent": Color(1.0, 0.82, 0.35), "floor": Color(0.11, 0.09, 0.05),
		"enemy_skin": Color(0.6, 0.48, 0.26), "enemy_robe": Color(0.52, 0.34, 0.12), "fog": Color(0.09, 0.06, 0.02),
		"waves": [[4, 2, 1], [4, 2, 1], [4, 2, 2], [4, 3, 1], [5, 3, 1], [4, 3, 2]], "reward_gold": 330, "reward_xp": 440},
	{"name": "SS-RANK SUNKEN CATHEDRAL", "rank": "SS", "boss": "Drowned Cardinal", "boss_kind": "cardinal",
		"accent": Color(0.2, 0.78, 0.85), "floor": Color(0.04, 0.07, 0.09),
		"enemy_skin": Color(0.24, 0.44, 0.5), "enemy_robe": Color(0.14, 0.34, 0.42), "fog": Color(0.02, 0.05, 0.07),
		"waves": [[4, 2, 1], [4, 3, 1], [5, 3, 1], [4, 3, 2], [5, 3, 2], [4, 4, 2]], "reward_gold": 460, "reward_xp": 680},
	{"name": "SS-RANK VOLCANIC FORGE", "rank": "SS", "boss": "Molten Colossus", "boss_kind": "colossus",
		"accent": Color(1.0, 0.42, 0.16), "floor": Color(0.12, 0.05, 0.03),
		"enemy_skin": Color(0.55, 0.26, 0.14), "enemy_robe": Color(0.62, 0.2, 0.08), "fog": Color(0.1, 0.03, 0.01),
		"waves": [[4, 2, 1], [4, 3, 1], [5, 3, 1], [4, 3, 2], [5, 4, 1], [4, 4, 2], [5, 4, 2]], "reward_gold": 520, "reward_xp": 780},
	{"name": "SSS-RANK FROZEN ABYSS", "rank": "SSS", "boss": "Winter's Tyrant", "boss_kind": "tyrant",
		"accent": Color(0.55, 0.85, 1.0), "floor": Color(0.05, 0.07, 0.1),
		"enemy_skin": Color(0.4, 0.52, 0.62), "enemy_robe": Color(0.3, 0.45, 0.68), "fog": Color(0.03, 0.05, 0.08),
		"waves": [[5, 2, 1], [4, 3, 2], [5, 3, 1], [4, 4, 2], [5, 4, 2], [4, 4, 2, 1], [5, 4, 2]], "reward_gold": 590, "reward_xp": 900},
	{"name": "SSS-RANK VOID SPIRE", "rank": "SSS", "boss": "Void Seraph", "boss_kind": "seraph",
		"accent": Color(0.72, 0.4, 1.0), "floor": Color(0.07, 0.04, 0.11),
		"enemy_skin": Color(0.36, 0.28, 0.52), "enemy_robe": Color(0.3, 0.16, 0.52), "fog": Color(0.05, 0.02, 0.09),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2], [5, 3, 2], [5, 4, 1], [4, 4, 2], [5, 4, 2, 1], [5, 4, 2]], "reward_gold": 670, "reward_xp": 1050},
	{"name": "SSS-RANK ARCHITECT'S LABYRINTH", "rank": "SSS", "boss": "The Architect", "boss_kind": "architect",
		"accent": Color(0.85, 0.85, 0.95), "floor": Color(0.08, 0.08, 0.1),
		"enemy_skin": Color(0.5, 0.5, 0.56), "enemy_robe": Color(0.38, 0.38, 0.46), "fog": Color(0.05, 0.05, 0.07),
		"waves": [[5, 2, 1], [5, 3, 1], [4, 3, 2], [5, 3, 2], [5, 4, 1], [4, 4, 2, 1], [5, 4, 2], [5, 5, 2]], "reward_gold": 780, "reward_xp": 1220},
	{"name": "NATIONAL-RANK MONARCH'S THRONE", "rank": "NATIONAL", "boss": "The Absolute Being", "boss_kind": "absolute",
		"accent": Color(1.0, 0.7, 0.3), "floor": Color(0.1, 0.07, 0.03),
		"enemy_skin": Color(0.56, 0.46, 0.3), "enemy_robe": Color(0.5, 0.34, 0.16), "fog": Color(0.08, 0.05, 0.02),
		"waves": [[5, 3, 1], [5, 3, 2], [5, 4, 1], [5, 3, 2, 1], [5, 4, 2, 1], [4, 4, 2, 2], [5, 5, 2, 2], [6, 5, 3, 2]], "reward_gold": 980, "reward_xp": 1600}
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
var net = null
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
var arise_pos: Vector3 = Vector3.ZERO
var result_pending: bool = false
var cam_shake: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var clock_t: float = 0.0
var perf_acc: float = 0.0
var perf_frames: int = 0
var perf_downgraded: bool = false
var perf_vlow_done: bool = false
var skill_cds: Dictionary = {}
var sc_charges: int = 0
var stamina: float = 100.0
var mana: float = 100.0
var yoo_shield_t: float = 0.0
var yoo_shield_dur: float = 2.5
var yoo_shield_hp: int = 0
var yoo_shield_max: int = 4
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
# 3.8: full hands-on tutorial (Gate E) + hub tour
var tutorial_mode: String = ""
var tutorial_replay: bool = false
var tutorial_t: float = 0.0
var tutorial_ev: int = 0
var tutorial_mark_moved: float = 0.0
var tutorial_mark_yaw: float = 0.0
var tutorial_demo: Dictionary = {}
var tutorial_demo_t: float = 0.0
var tutorial_dummy = null
var tutorial_hub_step: int = -1
# 4.0 Part 2: practice dungeon tutorial, hunters, squad summon
var tutorial_practice: bool = false
var tutorial_step_t: float = 0.0
var hunter_cds: Dictionary = {}
var squad_summon_cd: float = 0.0
# 6.1: SUMMON SQUAD is a toggle - the squad starts each gate dismissed and the hunter's
# own shadow pool widens to call the active shadows out or to take them back
var squad_out: bool = false
var squad_anim: String = ""
var squad_anim_t: float = 0.0
var squad_anim_n: int = 0
var squad_spawned: bool = false
var squad_pool = null
var squad_blob_hidden = null
# 6.3: where the grown circle sits (behind the hunter, latched at summon/dismiss) and how far
# the pool quad is shifted back from his feet this frame (0 at idle = his normal shadow)
var squad_behind: Vector3 = Vector3(0.0, 0.0, -1.0)
var squad_pool_shift: float = 0.0
var squad_fit_r: float = 1.0
# 6.5: the squad picker - records the player chose to summon, and whether the picker holds the pause
var squad_chosen: Array = []
var squad_pick_paused: bool = false
var ult_slash_base: float = 0.0
var caption_t: float = 0.0
var last_captions: Array = []
var tts_voice: String = ""
var tts_checked: bool = false
var fov_punch: float = 0.0
var boss_rush: bool = false
var endless_curse: Dictionary = {}
var hazards: Array = []
var hazard_t: float = 0.0
var hazard_marked: bool = false
var ending_pending: bool = false
var ult_charge: float = 0.0
var ult_ready_marked: bool = false
# 4.9: failed daily penalty - one run: max HP x0.7 and the ultimate sealed until the first boss
var run_daily_pen: bool = false
var ult_sealed: bool = false
var gate_timer_on: bool = false
var gate_timer_max: float = 0.0
var gate_timer_t: float = 0.0
var gate_timer_warned: bool = false
var gate_broken: bool = false
var break_t: float = 0.0
var break_kills: int = 0
var break_wave_t: float = 0.0
var challenge_mode: String = ""
var challenge_mods: Array = []
var challenge_failed_done: bool = false
var nohit_broken: bool = false
var run_kills: int = 0
var kill_stack_n: int = 0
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
# 5.1: the army models standing behind the hunter in the hub
var hub_shadows: Array = []
var hub_near_npc: int = -1
var hub_talk_cd: float = 0.0
var hub_say_count: Dictionary = {}
# 5.4: boss ARISE toast (one cold hairline line) + hub recommended gate
var arise_toast_t: float = 0.0
var arise_toast_txt: String = ""
var arise_cine_pos: Vector3 = Vector3.ZERO
var arise_cine_dur: float = 3.15
var arise_cine_active: bool = false
var arise_cine_nodes: Array = []
var arise_cine_soldier = null
var arise_cine_step: int = 0
# 4.1: ARISE body cinematic (ghost off the fallen boss -> shadow in front of the hunter)
var arise_body = null
var arise_cine_node = null
# 5.8: world boss ARISE prompt (ground ring + billboarded ARISE + thin underline)
var arise_prompt_root: Node3D = null
var arise_prompt_label: Label3D = null
var arise_prompt_line: MeshInstance3D = null
var arise_prompt_line_mat: StandardMaterial3D = null
var arise_prompt_t: float = 0.0
var arise_prompt_label_y: float = 3.0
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
# 4.0: perfect dash / shadow step / weapon swap / elements
var dash_glow_t: float = 0.0
var dash_glow_max: float = 0.0
var dash_glow_enemy = null
var shadow_step_t: float = 0.0
var shadow_step_enemy = null
var swap_cd: float = 0.0
var cur_skill_id: String = ""
var mage_alt: bool = false
var elem_txt_t: float = 0.0
# 3.4: trial tower + story campaign
var tower: bool = false
var tower_cur: int = 1
const ULT_SLASH_GAP: float = 0.145
const IDLE_CAP_SEC: float = 259200.0
const IDLE_GOLD_HR: float = 20.0
const IDLE_XP_HR: float = 10.0
const IDLE_BASE_GOLD: int = 25
const IDLE_BASE_XP: int = 10

var STORY_CAMPAIGN: Array = Story.CHAPTERS
var MODES_LIST: Array = Modes.MODES
var SIDE_LIST: Array = Modes.all_side()
var ARCHIVE_LIST: Array = Modes.ARCHIVE
# 4.0 Part 3: extra modes state
var extra_mode: String = ""
var extra_kind: String = ""
var extra_t: float = 0.0
var extra_score: float = 0.0
var extra_stage: int = 0
var extra_limit: float = 0.0
var extra_hold: bool = false
var extra_done: bool = false
var extra_kills: int = 0
var extra_guild_lv: int = 1
var extra_choice: Array = []
var extra_bleed_t: float = 0.0
var finisher_style: String = "shadow_parade"
# 4.6: run snapshot - resume a gate wave after the app dies
var run_snap: Dictionary = {}
var run_gold: int = 0
var resuming_run: bool = false
var resume_pending: Dictionary = {}

func story_read_map() -> Dictionary:
	if typeof(save.get("story_read")) != TYPE_DICTIONARY:
		save["story_read"] = {}
	return save["story_read"]

func story_chapter_by_n(n: int) -> Dictionary:
	for ch in STORY_CAMPAIGN:
		if int(ch["n"]) == n:
			return ch
	return {}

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
	# 3.6: strictly in order - every earlier chapter must be read - and tied to HUNTER RANK
	var n: int = int(ch.get("n", 1))
	if n <= 1:
		return true
	for c in STORY_CAMPAIGN:
		var cn: int = int(c.get("n", 0))
		if cn > 0 and cn < n and not story_chapter_read(cn):
			return false
	var rq: String = str(ch.get("rank", "E"))
	return rank_index(rank_letter()) >= rank_index(rq)

func story_mission_need(ch: Dictionary) -> int:
	return rank_index(str(ch.get("rank", "E"))) + 1

func story_mission_progress(ch: Dictionary) -> int:
	return mini(rank_index(rank_letter()) + 1, story_mission_need(ch))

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
	var ch: Dictionary = story_chapter_by_n(n)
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
	_dbg("[GATES] STORY_READ %d lvls=%d" % [n, lvls])
	_check_rank_up_and_show()
	_check_achievements()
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
	if typeof(save.get("items")) != TYPE_DICTIONARY:
		save["items"] = {}
	if typeof(save.get("weapon_collection")) != TYPE_DICTIONARY:
		save["weapon_collection"] = {}
	var pd0: Dictionary = _potions_dict()
	for pk0 in POTION_KINDS:
		if not pd0.has(pk0):
			pd0[pk0] = 0
	_sync_weapon_collection()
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
	if typeof(save.get("tut_asked", null)) != TYPE_BOOL:
		# 7.10: older saves that already finished or skipped the tutorial are never asked again
		var td_old: Variant = save.get("tut2")
		var tut_was_done: bool = bool(save.get("tut_done", false))
		if typeof(td_old) == TYPE_DICTIONARY:
			var td_old_d: Dictionary = td_old
			if bool(td_old_d.get("done", false)) or bool(td_old_d.get("skipped", false)):
				tut_was_done = true
		save["tut_asked"] = tut_was_done
	var ebv: Variant = save.get("endless_best", 0)
	if typeof(ebv) != TYPE_INT and typeof(ebv) != TYPE_FLOAT:
		save["endless_best"] = 0
	var sq_t: int = typeof(save.get("squad_lv", 0))
	if sq_t != TYPE_FLOAT and sq_t != TYPE_INT:
		save["squad_lv"] = 0
	if typeof(save.get("squad_pick", [])) != TYPE_ARRAY:
		save["squad_pick"] = []
	if str(save.get("rank_seen", "")) == "":
		save["rank_seen"] = "E"
	if not ClassTable.has_id(str(save.get("class", ""))):
		save["class"] = ""
	# 6.7: bonus points (one per kill) drive the class stage; old saves take the kills on record
	if not save.has("bonus_points") or typeof(save.get("bonus_points")) == TYPE_NIL:
		save["bonus_points"] = int(save.get("total_kills", 0))
	save["bonus_points"] = max(0, int(save["bonus_points"]))
	if not save.has("class_stage_seen") or typeof(save.get("class_stage_seen")) == TYPE_NIL:
		save["class_stage_seen"] = int(ClassTable.stage_for(str(save.get("class", "")), int(save["bonus_points"])))
	if typeof(save.get("best_combo", 0)) != TYPE_FLOAT and typeof(save.get("best_combo", 0)) != TYPE_INT:
		save["best_combo"] = 0
	_migrate_p41()
	# 4.6: load an unfinished gate wave snapshot (its own file, never the save)
	run_snap = SaveData.load_run()
	if not run_snap.is_empty():
		var rs_gate: int = int(run_snap.get("gate", -1))
		if rs_gate < 0 or rs_gate >= GATES.size() or int(run_snap.get("wave", 0)) < 0 or float(run_snap.get("hp", 0.0)) <= 0.0:
			run_snap = {}
			SaveData.clear_run()
	var st0: Dictionary = settings()
	if not bool(st0.get("sfx", true)) and not bool(st0.get("sfx_off_migrated", false)):
		st0["sfx_vol"] = 0
		st0["sfx_off_migrated"] = true
	var model_name: String = OS.get_model_name().to_lower()
	test_mode = model_name.begins_with("sdk_gphone") or model_name.find("emulator") >= 0 or OS.has_environment("GATES_TEST") or DisplayServer.get_name() == "headless"
	_build_base()
	apply_player_weapon_visual()
	apply_graphics()
	audio = AudioScript.new()
	add_child(audio)
	audio.setup(self)
	apply_audio()
	audio.play_music()
	ui = UIScript.new()
	add_child(ui)
	ui.setup(self)
	apply_accessibility()
	net = NetScript.new()
	net.name = "Net"
	add_child(net)
	net.setup(self)
	_dbg("[GATES] NET78 %s" % ("1" if (net != null and net.ready_ok) else "0"))
	_dbg("[GATES] CLOUD_MP 1")
	var tex_n: int = 0
	for ts in Models.TEX_SETS:
		if ResourceLoader.exists("res://textures/%s_1024_albedo.png" % str(ts)):
			tex_n += 1
	_dbg("[GATES] GFX79 1 tiers=4 tex_sets=%d" % tex_n)
	var tex_v2: int = 0
	for ts2 in Models.TEX_SETS:
		if ResourceLoader.exists("res://textures/%s_1024_emissive.png" % str(ts2)):
			tex_v2 += 1
	_dbg("[GATES] GFX711 1 tex_sets=%d emissive=%d hunters=%d shadow_classes=4" % [tex_n, tex_v2, Combat.HUNTERS.size()])
	_dbg("[GATES] AUDIO ok")
	_dbg("[GATES] BOOT v%s test_mode=%s" % [SaveData.VERSION, str(test_mode)])
	_dbg("[GATES] CLASS_TABLE %d" % ClassTable.IDS.size())
	_dbg("[GATES] CLASS_STAGES %d %d %d" % [ClassTable.STAGE_COUNT, int(ClassTable.STAGE_KILLS[0]), int(ClassTable.STAGE_KILLS[1])])
	_dbg("[GATES] CLASS_STAGE_TABLE %s" % ClassTable.stage_table_text())
	_dbg("[GATES] CLASS_SECOND_CHARGE 1")
	_dbg("[GATES] SHADOW_RISE_HP %.2f" % shadow_rise_frac())
	_dbg("[GATES] CLASS_QUEST 1")
	_dbg("[GATES] CLASS_QUEST_TABLE %s" % _class_quest_table())
	_dbg("[GATES] ARISE_TRIES %d" % CLASS_ARISE_TRIES)
	_dbg("[GATES] GATE_SHOP %d" % GATE_SHOP_ITEMS.size())
	_dbg("[GATES] POTIONS 1")
	_dbg("[GATES] STAMINA_MANA 1 %.0f %.0f" % [STAMINA_MAX, MANA_MAX])
	_dbg("[GATES] INVENTORY 1")
	_dbg("[GATES] TAP_SELECT 1 TEAM 1 LEADER 1")
	_dbg("[GATES] CLASS_REPLAY 1")
	_dbg("[GATES] COPY_72 1")
	_dbg("[GATES] STORY_MANHWA 58 arcs=22")
	_dbg("[GATES] MAGI_NERF 1 cd=%.1f range=%.0f speed=%.1f test=%.1f dmg=%.2f life=%.1f" % [EnemyScript.MAGI_SHOOT_CD, EnemyScript.MAGI_FIRE_RANGE, EnemyScript.MAGI_BOLT_SPEED, EnemyScript.MAGI_BOLT_SPEED_TEST, EnemyScript.MAGI_BOLT_DMG, EnemyScript.MAGI_BOLT_LIFE])
	_dbg("[GATES] TUTORIAL_76 1 combat=%d hub=%d" % [TUT_COMBAT.size(), TUT_HUB.size()])
	var _s77r: Dictionary = {}
	var _s77m: Dictionary = {}
	for _s77c in Story.CHAPTERS:
		_s77r[str(_s77c.get("rank", ""))] = true
		_s77m[str(_s77c.get("mission", ""))] = true
	_dbg("[GATES] STORY_77 1 chapters=%d ranks=%d missions=%d sys_caps=1" % [Story.CHAPTERS.size(), _s77r.size(), _s77m.size()])
	_dbg("[GATES] SKILL_COST ruler=%d/%d dash=%d/%d" % [skill_stamina_cost("ruler"), skill_mana_cost("ruler"), skill_stamina_cost("dash"), skill_mana_cost("dash")])
	_dbg("[GATES] GATE_EXIT_FLOW 1")
	_dbg("[GATES] PORTAL_EXIT 1")
	_dbg("[GATES] TUTORIAL_ASK 1")
	_dbg("[GATES] SQUAD_TOGGLE 1")
	_dbg("[GATES] SQUAD_POOL_BEHIND 1")
	_dbg("[GATES] SQUAD_POOL_FIT 1")
	_dbg("[GATES] SQUAD_POOL_FIT_V2 1")
	_dbg("[GATES] SQUAD_FIT_TABLE %s" % _squad_fit_table())
	_dbg("[GATES] SQUAD_PICK 1")
	_dbg("[GATES] PER_DETECT %.2f %.2f %.2f" % [_per_detect_at(float(PER_START)), _per_detect_at(float(PER_START + 1)), _per_detect_at(float(PER_START + 25))])
	if not run_snap.is_empty():
		_dbg("[GATES] RUN_FOUND gate=%d wave=%d" % [int(run_snap.get("gate", 0)), int(run_snap.get("wave", 0)) + 1])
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
	hub_shadows = []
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
	tutorial_demo = {}
	tutorial_dummy = null
	shadow_focus = null
	shadow_focus_t = 0.0
	story_hero = null
	story_actor_b = null
	story_comp_nodes.clear()
	story_sys_node = null
	arise_body = null
	arise_cine_node = null
	arise_prompt_root = null
	arise_prompt_label = null
	arise_prompt_line = null
	arise_prompt_line_mat = null
	arise_prompt_t = 0.0
	class_offer_node = null
	class_offer_on = false
	class_offer_step = 0
	class_offer_pick = ""
	class_offer_wait = 0.0
	_class_quest_reset_state()
	class_quest_arch = {}
	class_quest_heartstone = null
	arise_holo = null
	gate_boss_down = false
	arise_done_pending = false
	gate_exit_on = false
	gate_exit_pressed = false
	gate_portal_mat = null
	gate_portal_base_col = Color(1.0, 1.0, 1.0, 1.0)
	gate_portal_prompt = null
	gate_portal_label = null
	gate_portal_prompt_t = 0.0
	gate_portal_dwell = 0.0
	gate_portal_near = false
	last_player_hit = null
	_squad_reset()

func _build_arena(accent: Color, floor_col: Color, fog_col: Color, weather: String = "") -> void:
	if env_node != null and env_node.environment != null:
		env_node.environment.ambient_light_energy = 0.6
		env_node.environment.fog_density = 0.012
	if dir_light != null:
		dir_light.light_energy = 0.85
		dir_light.rotation_degrees = Vector3(-52, -35, 0)
	apply_accessibility()
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 15.0
	cyl.bottom_radius = 15.0
	cyl.height = 0.4
	cyl.radial_segments = 36
	floor_mesh.mesh = cyl
	var fc: Color = Color(min(1.0, floor_col.r * 1.35 + 0.02), min(1.0, floor_col.g * 1.35 + 0.02), min(1.0, floor_col.b * 1.35 + 0.02))
	floor_mesh.material_override = Models.mat_env(fc, "stone_floor", 0.32, 0.66, 0.12, 0.0, Color(0, 0, 0), 0.16)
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
	var pillar_mat: Material = Models.mat_env(Color(0.085, 0.11, 0.16), "stone_wall", 0.4, 0.55, 0.20, 0.0, Color(0, 0, 0), 0.16)
	var glow_mat: StandardMaterial3D = Models.mat(accent, accent, 1.8, 0.3, 0.0, 0.95, true)
	for i in range(14):
		var ang: float = float(i) / 14.0 * TAU
		var px: float = cos(ang) * 15.6
		var pz: float = sin(ang) * 15.6
		if absf(px) < 3.0 and pz < -13.0:
			continue
		Models.add_box(world, Vector3(1.2, 5.0, 1.2), pillar_mat, Vector3(px, 2.5, pz))
		Models.add_box(world, Vector3(0.16, 3.6, 0.16), glow_mat, Vector3(px * 0.94, 2.4, pz * 0.94))
	gate_portal_pos = Vector3(0.0, 0.0, -14.0)
	gate_portal_mat = null
	gate_portal_prompt = null
	gate_portal_label = null
	gate_portal_prompt_t = 0.0
	gate_portal_dwell = 0.0
	gate_portal_near = false
	var portal_node: Node3D = Node3D.new()
	portal_node.position = Vector3(0, 3.6, -14.0)
	world.add_child(portal_node)
	var ring_mesh: MeshInstance3D = Models.add_torus(portal_node, 2.5, 3.2, glow_mat, Vector3.ZERO)
	ring_mesh.rotation_degrees = Vector3(90, 0, 0)
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: StandardMaterial3D = Models.mat(Color(1.0, 1.0, 1.0, 1.0), accent, 0.0, 0.3, 0.0, 1.0, true)
	if ResourceLoader.exists("res://textures/portal_disc.png"):
		pm.albedo_texture = load("res://textures/portal_disc.png")
		pm.albedo_color = Color(0.82 + 0.18 * accent.r, 0.82 + 0.18 * accent.g, 0.86 + 0.14 * accent.b, 0.95)
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		pm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	gate_portal_mat = pm
	gate_portal_base_col = pm.albedo_color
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
	_build_gate_sky(accent, fog_col)
	_weather_spawn(weather)

# 3.9: night sky dome - horizon band, haloed moon, 90 stars and a soft nebula band (skipped in test mode)
func _build_gate_sky(accent: Color, fog: Color) -> void:
	if test_mode or world == null:
		return
	var sky_root: Node3D = Node3D.new()
	world.add_child(sky_root)
	var hz: MeshInstance3D = MeshInstance3D.new()
	var hcyl: CylinderMesh = CylinderMesh.new()
	hcyl.top_radius = 88.0
	hcyl.bottom_radius = 88.0
	hcyl.height = 44.0
	hcyl.radial_segments = 28
	hcyl.cap_top = false
	hcyl.cap_bottom = false
	hz.mesh = hcyl
	var hm: StandardMaterial3D = Models.mat(fog.lerp(Color(0.05, 0.08, 0.16), 0.55), fog, 0.25, 0.9, 0.0, 1.0, true)
	hm.cull_mode = BaseMaterial3D.CULL_DISABLED
	hz.material_override = hm
	hz.position = Vector3(0.0, 14.0, 0.0)
	hz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_root.add_child(hz)
	var moon_col: Color = Color(0.72, 0.86, 1.0).lerp(accent, 0.25)
	var moon_m: StandardMaterial3D = Models.mat(moon_col, moon_col, 2.1, 0.5, 0.0, 1.0, true)
	var moon_pos: Vector3 = Vector3(-30.0, 40.0, -58.0)
	var moon_mesh: SphereMesh = SphereMesh.new()
	moon_mesh.radius = 3.6
	moon_mesh.height = 7.2
	moon_mesh.radial_segments = 20
	moon_mesh.rings = 10
	var moon: MeshInstance3D = MeshInstance3D.new()
	moon.mesh = moon_mesh
	moon.material_override = moon_m
	moon.position = moon_pos
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_root.add_child(moon)
	var halo_m: StandardMaterial3D = Models.mat(Color(moon_col.r, moon_col.g, moon_col.b, 0.14), moon_col, 0.9, 0.9, 0.0, 0.14, true)
	halo_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var halo_mesh: SphereMesh = SphereMesh.new()
	halo_mesh.radius = 6.6
	halo_mesh.height = 13.2
	halo_mesh.radial_segments = 16
	halo_mesh.rings = 8
	var halo: MeshInstance3D = MeshInstance3D.new()
	halo.mesh = halo_mesh
	halo.material_override = halo_m
	halo.position = moon_pos
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_root.add_child(halo)
	# 90 stars across the dome
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	sm.radial_segments = 4
	sm.rings = 2
	var star_mat: StandardMaterial3D = Models.mat(Color(0.82, 0.92, 1.0), Color(0.8, 0.9, 1.0), 2.4, 0.9, 0.0, 1.0, true)
	sm.material = star_mat
	var mmul: MultiMesh = MultiMesh.new()
	mmul.transform_format = MultiMesh.TRANSFORM_3D
	mmul.mesh = sm
	mmul.instance_count = 90
	for i in range(90):
		var sa: float = rng.randf_range(0.0, TAU)
		var se: float = rng.randf_range(0.16, 1.45)
		var sr: float = rng.randf_range(62.0, 80.0)
		var sp: Vector3 = Vector3(cos(sa) * cos(se) * sr, sin(se) * sr + 6.0, sin(sa) * cos(se) * sr)
		var ssc: float = rng.randf_range(0.45, 1.5)
		mmul.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(ssc, ssc, ssc)), sp))
	var stars: MultiMeshInstance3D = MultiMeshInstance3D.new()
	stars.multimesh = mmul
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_root.add_child(stars)
	# soft nebula band low behind the portal
	var band_m: StandardMaterial3D = Models.mat(Color(accent.r * 0.25, accent.g * 0.3, accent.b * 0.45, 0.2), accent, 0.5, 0.9, 0.0, 0.2, true)
	band_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	band_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var band_mesh: CylinderMesh = CylinderMesh.new()
	band_mesh.top_radius = 84.0
	band_mesh.bottom_radius = 84.0
	band_mesh.height = 10.0
	band_mesh.radial_segments = 24
	band_mesh.cap_top = false
	band_mesh.cap_bottom = false
	var band: MeshInstance3D = MeshInstance3D.new()
	band.mesh = band_mesh
	band.material_override = band_m
	band.position = Vector3(0.0, 8.0, 0.0)
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_root.add_child(band)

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
	_dbg("[GATES] CURSE %s" % str(endless_curse.get("id", "")))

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
						_dbg("[GATES] HAZARD")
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
	_dbg("[GATES] BOSS_RUSH_MODE %s" % ("on" if boss_rush else "off"))

func _portal_shader() -> Shader:
	if portal_shader == null:
		portal_shader = Shader.new()
		portal_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never;\nuniform vec4 tint : source_color = vec4(0.35, 0.85, 1.0, 1.0);\nuniform float t = 0.0;\nuniform float power = 1.0;\nvoid fragment() {\n\tvec2 uv = UV * 2.0 - 1.0;\n\tfloat r = length(uv);\n\tfloat ang = atan(uv.y, uv.x);\n\tfloat sw1 = sin(ang * 3.0 + r * 9.0 - t * 2.6) * 0.5 + 0.5;\n\tfloat sw2 = sin(ang * 5.0 - r * 14.0 + t * 1.9) * 0.5 + 0.5;\n\tfloat ring = smoothstep(1.0, 0.72, r) * smoothstep(0.02, 0.22, r);\n\tfloat core = smoothstep(0.38, 0.0, r);\n\tfloat a = ring * (0.28 + 0.55 * sw1 * (0.4 + 0.6 * sw2)) + core * (0.45 + 0.35 * sin(t * 3.1));\n\tALBEDO = mix(tint.rgb * 0.45, tint.rgb, sw1);\n\tEMISSION = tint.rgb * (0.55 + 1.7 * a);\n\tALPHA = clamp(a * power, 0.0, 1.0);\n}\n"
	return portal_shader

func _build_hub_world() -> void:
	_clear_world()
	_build_arena(Color(0.34, 0.86, 1.0), Color(0.035, 0.048, 0.075), Color(0.015, 0.03, 0.055))
	# 5.4: keep the plaza dark - low fill, soft fog, two dim lamps, no bright even wash
	var hub_high: bool = acc_contrast() == "high"
	if env_node != null and env_node.environment != null:
		env_node.environment.ambient_light_energy = 0.68 if hub_high else 0.48
		env_node.environment.fog_density = 0.009
	if dir_light != null:
		dir_light.light_energy = 1.0 if hub_high else 0.72
		dir_light.rotation_degrees = Vector3(-56, -30, 0)
	var ols: Array = []
	for c in world.get_children():
		if c is OmniLight3D:
			ols.append(c)
	if ols.size() >= 1:
		(ols[0] as OmniLight3D).position = Vector3(0.0, 5.4, -2.8)
		(ols[0] as OmniLight3D).light_color = Color(0.55, 0.84, 1.0)
		(ols[0] as OmniLight3D).light_energy = 1.2
		(ols[0] as OmniLight3D).omni_range = 21.0
	if ols.size() >= 2:
		(ols[1] as OmniLight3D).position = Vector3(0.0, 4.4, 4.6)
		(ols[1] as OmniLight3D).light_color = Color(0.78, 0.86, 1.0)
		(ols[1] as OmniLight3D).light_energy = 0.5
		(ols[1] as OmniLight3D).omni_range = 15.0
	var stone: Material = Models.mat_env(Color(0.115, 0.135, 0.185), "stone_floor", 0.3, 0.58, 0.20, 0.0, Color(0, 0, 0), 0.14)
	var stone_d: Material = Models.mat_env(Color(0.068, 0.082, 0.115), "stone_wall", 0.4, 0.66, 0.16, 0.0, Color(0, 0, 0), 0.16)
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
			motes.mesh = Fx._particle_mesh(Color(gc.r * 0.55, gc.g * 0.55, gc.b * 0.55, 0.6), 0.11)
			motes.position = Vector3(px, 0.45, pz + 0.3)
			motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			world.add_child(motes)
			motes.emitting = true
		# 5.4: rank label only for the nearest gate or the recommended one; a dim dot marks the rest
		var badge: Dictionary = Models.make_pill(world, str(GATES[gi]["rank"]) + " RANK", Vector3(px, 4.06, pz + 0.02), 0.0046, gc.lerp(Color(1, 1, 1), 0.35))
		(badge["root"] as Node3D).visible = false
		var mk_m: StandardMaterial3D = Models.mat(gc.lerp(Color(0.18, 0.22, 0.3), 0.6), Color(0, 0, 0), 0.0, 0.9, 0.0, 0.55, true)
		var marker: MeshInstance3D = Models.add_sphere(world, 0.07, mk_m, Vector3(px, 4.06, pz + 0.02))
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hub_fx_nodes.append({"idx": gi, "ring": gr, "disc": gd, "badge": badge, "marker": marker, "marker_mat": mk_m, "mat": sm, "strip_mat": leg_g, "ring_mat": gm, "rune_mat": rune_m, "pivot": pivot, "base_col": gc})
	# single selected-gate title above its arch (one label at a time, so nothing overlaps)
	hub_sel_label = Label3D.new()
	hub_sel_label.text = ""
	hub_sel_label.pixel_size = 0.0050
	hub_sel_label.font = Lang.serif_font()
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
		var ban: Material = Models.mat_env(Color(0.075, 0.12, 0.27), "cloth", 1.2, 0.97, 0.0, 0.35, Color(0.2, 0.42, 0.75), 0.16)
		Models.add_box(world, Vector3(0.8, 2.1, 0.05), ban, Vector3(bx, 4.3, bz + 0.95))
		Models.add_box(world, Vector3(0.86, 0.08, 0.08), gold_m, Vector3(bx, 5.38, bz + 0.95))
		var em: MeshInstance3D = Models.add_torus(world, 0.16, 0.24, cyan_glow, Vector3(bx, 4.5, bz + 0.99))
		em.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 5.8: the two floating System lines under the GATES logo are gone; the only hint is the one
	# instruction line in the HUD, and it hides once the player has walked once.
	_spawn_hub_npcs()
	hub_model = Models.build_hunter(Color(0.35, 0.9, 1.0), weapon_visual_kind())
	if not hunter_mode_def().is_empty():
		var hmm: Dictionary = hunter_mode_def()
		var hmc: Color = hmm.get("col", Color(0.6, 0.85, 1.0))
		Models.style_hunter(hub_model, str(hmm["id"]), hmc, hmc, hmm.get("look", {}))
		var hm_wc: String = str(hmm.get("wclass", "dagger"))
		if hm_wc != "dagger" and hub_model.has("weapon"):
			Models.build_weapon_class(hub_model["weapon"], hm_wc, hub_model["mats"][4], hub_model["glow"], hub_model["mats"][2], hub_model["mats"][1])
	world.add_child(hub_model["root"])
	hub_model["root"].position = Vector3(0, 0.18, 1.2)
	hub_model["root"].rotation.y = PI
	if not fp_model.is_empty() and fp_model.has("root") and is_instance_valid(fp_model["root"]):
		(fp_model["root"] as Node3D).visible = false
	_spawn_hub_shadows()

func _spawn_hub_shadows() -> void:
	# 5.1: the actual active army stands behind the hunter in the order they were raised
	hub_shadows = []
	var actives: Array = _active_shadow_records()
	if actives.is_empty():
		_dbg("[GATES] HUB_ARMY 0")
		return
	var cap: int = shadow_army_cap()
	var n_army: int = min(actives.size(), cap)
	for i in range(n_army):
		var rec: Dictionary = actives[i]
		var gidx: int = clampi(int(rec.get("gate", 0)), 0, GATES.size() - 1)
		# 5.4: hub army stays a dark silhouette - pull the gate accent down to one dim accent
		var gl: Color = GATES[gidx]["accent"]
		gl = gl.lerp(Color(0.16, 0.19, 0.26), 0.55)
		var h_ig: bool = str(rec.get("kind", "")) == "igris" or str(rec.get("name", "")) == "Igris"
		if h_ig:
			gl = Color(1.0, 0.3, 0.24).lerp(Color(0.3, 0.2, 0.22), 0.4)
		var md: Dictionary = Models.build_shadow_class(gl, Combat.shadow_class(int(rec.get("gate", 0))), clampi(gidx, 0, 5), int(rec.get("tier", 1)), h_ig, 0)
		var root: Node3D = md["root"]
		world.add_child(root)
		# 5.8: plaza edge, 6-9 m from the camera, biased to the sides; centre of the frame stays open
		var spot: Vector3 = HUB_ARMY_SPOTS[i % HUB_ARMY_SPOTS.size()]
		root.position = spot
		root.rotation.y = atan2(0.0 - spot.x, 1.2 - spot.z)
		var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
		var gsc: float = 0.88 * (1.0 + 0.05 * float(gr))
		root.scale = root.scale * gsc
		var gcol: Color = Color(0.45, 0.9, 1.0)
		if gr == 1:
			gcol = Color(1.0, 0.84, 0.45)
		elif gr == 2:
			gcol = Color(1.0, 0.55, 0.35)
		var gcol_dim: Color = gcol.lerp(Color(0.2, 0.24, 0.3), 0.45)
		var gm: StandardMaterial3D = Models.mat(gcol_dim, gcol_dim, 1.4, 0.3, 0.0, 1.0, true)
		var orb: MeshInstance3D = Models.add_sphere(root, 0.07, gm, Vector3(0, float(md.get("height", 1.85)) + 0.3, 0))
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hip_y: float = 0.92
		if md.has("hips") and md["hips"] != null and is_instance_valid(md["hips"]):
			hip_y = (md["hips"] as Node3D).position.y
		hub_shadows.append({"root": root, "model": md, "spot": spot, "phase": float(i) * 1.4, "hip_y": hip_y})
	_dbg("[GATES] HUB_ARMY %d" % hub_shadows.size())

func _spawn_hub_npcs() -> void:
	hub_npcs = []
	hub_near_npc = -1
	# each NPC has their own spot at the plaza edge / by a pillar, well apart from the rest
	var defs: Array = [
		{"id": "keeper", "name": "BAEK", "role": "Gate Keeper", "kind": "keeper", "pos": Vector3(-5.6, 0.0, -0.6), "ry": 1.2,
			"lines": ["The gates are stable tonight, Hunter.", "Walk to a portal and it will answer you.", "Clear the waves, fell the boss, then ARISE.", "Harder gates open as your level rises."]},
		{"id": "staff", "name": "HANA", "role": "Guild Staff", "kind": "staff", "pos": Vector3(5.6, 0.0, -0.6), "ry": -1.2,
			"lines": ["Your gear is logged. Sell what you outgrow.", "The forge makes a blade stronger for gold.", "Gold, EXP and shadows are all in your Codex."]},
		{"id": "envoy", "name": "ENVOY", "role": "Daily Quests", "kind": "envoy", "pos": Vector3(4.4, 0.0, -1.6), "ry": -1.0,
			"lines": ["Three objectives a day. Clear them all.", "The Activity Hub pays you for time away.", "Quests wait in the QUESTS panel."]},
		{"id": "hunter_a", "name": "WOO", "role": "C-Rank Hunter", "kind": "hunter_a", "pos": Vector3(-4.4, 0.0, -1.6), "ry": 1.0,
			"lines": ["Did you see the new hunter's shadow? It's huge.", "Those ice gates don't forgive slow feet.", "They say the Monarch's Trial opens at rank S."]},
		{"id": "hunter_b", "name": "MIREU", "role": "B-Rank Ranger", "kind": "hunter_b", "pos": Vector3(3.9, 0.0, -6.4), "ry": -0.6,
			"lines": ["The forest gate has good sightlines if you climb.", "Rangers mark them; the shadows finish them.", "Quiver full, eyes open."]},
		{"id": "hunter_c", "name": "SOL", "role": "A-Rank Mage", "kind": "hunter_c", "pos": Vector3(-3.8, 0.0, -6.6), "ry": 0.7,
			"lines": ["Runes answer to the patient.", "A caster's staff is a spine of mana.", "Element beats element. Learn the wheel."]},
		{"id": "hunter_d", "name": "KANE", "role": "S-Rank Knight", "kind": "hunter_d", "pos": Vector3(-1.4, 0.0, -7.2), "ry": 0.2,
			"lines": ["The crimson plates belonged to a commander once.", "Stand your ground and the gate bends first.", "A greatsword takes both hands and no hesitation."]}
	]
	for d0 in defs:
		var m: Dictionary = Models.build_npc(str(d0["kind"]))
		var root: Node3D = m["root"]
		world.add_child(root)
		root.position = Vector3(d0["pos"])
		root.rotation.y = float(d0["ry"])
		# name pill: hidden until the hunter is within 3 m (see _animate_hub)
		var pill: Dictionary = Models.make_pill(root, str(d0["name"]), Vector3(0, 2.16, 0), 0.0052, Color(0.72, 0.8, 0.88))
		(pill["root"] as Node3D).visible = false
		var bubble: Label3D = Models.make_label(root, "", Vector3(0, 2.62, 0), 0.0048, Color(0.86, 0.82, 0.66))
		bubble.visible = false
		var mark: MeshInstance3D = null
		if str(d0["id"]) == "envoy":
			var gm: StandardMaterial3D = Models.mat(Color(0.72, 0.6, 0.34), Color(0.72, 0.6, 0.34), 1.3, 0.3, 0.0, 1.0, true)
			mark = Models.add_box(root, Vector3(0.16, 0.16, 0.16), gm, Vector3(0, 2.4, 0))
			mark.rotation_degrees = Vector3(0, 45, 45)
		hub_npcs.append({"id": str(d0["id"]), "name": str(d0["name"]), "role": str(d0["role"]), "root": root, "model": m, "lines": d0["lines"], "pos": root.position, "ry": float(d0["ry"]), "bubble": bubble, "bubble_t": 0.0, "pill": pill, "mark": mark, "phase": float(hub_npcs.size()) * 1.7})
	_dbg("[GATES] HUB_FIGURES %d" % hub_npcs.size())
	_dbg("[GATES] MAT_SURF %d" % Models.surf_count)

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
	_dbg("[GATES] NPC_TALK %s" % key)

func set_hub_move(v: Vector2) -> void:
	hub_move = v.limit_length(1.0)

func _update_hub_walk(delta: float) -> void:
	if hub_model.is_empty() or not hub_model.has("root") or hub_portals.is_empty():
		return
	var root: Node3D = hub_model["root"]
	if hub_move.length() > 0.12:
		if not hub_walk_marked:
			hub_walk_marked = true
			_dbg("[GATES] HUB_WALK")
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
				_dbg("[GATES] PORTAL %d" % best)
			elif hub_locked_marked != best:
				hub_locked_marked = best
				if ui != null:
					ui.toast("LOCKED - %s" % gate_lock_reason(best), Color(1.0, 0.72, 0.45))
				_dbg("[GATES] GATE_LOCKED %d" % best)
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

# ---------------- 4.6: run snapshot (resume a gate wave) ----------------

func has_run_snapshot() -> bool:
	return not run_snap.is_empty() and state == "menu"

func run_snapshot_info() -> Dictionary:
	if run_snap.is_empty():
		return {}
	var gi: int = int(clamp(int(run_snap.get("gate", 0)), 0, GATES.size() - 1))
	var g: Dictionary = GATES[gi]
	var wt: int = int(run_snap.get("wave_total", (g["waves"] as Array).size()))
	return {
		"gate": gi,
		"name": str(run_snap.get("gate_name", str(g["name"]))),
		"wave": int(run_snap.get("wave", 0)) + 1,
		"waves": max(wt, 1),
		"tower": bool(run_snap.get("tower", false)),
		"tower_floor": int(run_snap.get("tower_cur", 1)),
		"endless": bool(run_snap.get("endless", false)),
		"endless_floor": int(run_snap.get("endless_floor", 1)),
		"hp": int(round(float(run_snap.get("hp", 0.0)))),
		"level": int(run_snap.get("level", 1))
	}

func discard_run() -> void:
	SaveData.clear_run()
	run_snap = {}
	if ui != null:
		ui.refresh_menu()
	_dbg("[GATES] RUN_DISCARD")

func resume_run() -> void:
	if run_snap.is_empty() or state != "menu":
		return
	var s: Dictionary = run_snap.duplicate(true)
	var gi: int = int(s.get("gate", 0))
	if gi < 0 or gi >= GATES.size() or not gate_unlocked(gi):
		discard_run()
		return
	save["level"] = max(1, int(s.get("level", int(save["level"]))))
	save["xp"] = max(0, int(s.get("xp", int(save["xp"]))))
	save["gold"] = max(0, int(s.get("gold", int(save["gold"]))))
	save["difficulty"] = int(clamp(int(s.get("difficulty", difficulty_index())), 0, DIFFICULTIES.size() - 1))
	save["ng_plus"] = int(clamp(int(s.get("ng_plus", ng_plus())), 0, NG_PLUS_MAX))
	selected_gate = gi
	save["selected_gate"] = gi
	endless = bool(s.get("endless", false))
	boss_rush = bool(s.get("boss_rush", false)) and not endless
	tower = bool(s.get("tower", false))
	if tower:
		endless = false
		boss_rush = false
	tower_cur = int(clamp(int(s.get("tower_cur", 1)), 1, TOWER_MAX))
	endless_floor = int(clamp(int(s.get("endless_floor", 1)), 1, 9999))
	endless_curse = {}
	challenge_mode = str(s.get("challenge_mode", ""))
	challenge_mods = []
	var cmv: Variant = s.get("challenge_mods", [])
	if typeof(cmv) == TYPE_ARRAY:
		challenge_mods = (cmv as Array).duplicate(true)
	challenge_failed_done = false
	nohit_broken = false
	extra_mode = ""
	extra_kind = ""
	resume_pending = s
	resuming_run = true
	_dbg("[GATES] RUN_RESUME gate=%d wave=%d" % [gi, int(s.get("wave", 0)) + 1])
	start_gate(gi)

func _write_run_snapshot() -> void:
	if tutorial_practice or extra_mode != "" or state != "gate" or gate_cleared or class_gate:
		return
	if player == null or not player.alive:
		return
	var tq_out: Array = []
	for e in temp_queue:
		if typeof(e) == TYPE_DICTIONARY:
			var ep: Vector3 = e.get("pos", Vector3.ZERO)
			tq_out.append({"kind": str(e.get("kind", "melee")), "x": ep.x, "z": ep.z})
	var ts_out: Array = []
	for t in temp_shadows:
		if is_instance_valid(t) and t.alive:
			ts_out.append({
				"kind": str(t.kind), "x": t.global_position.x, "z": t.global_position.z,
				"hp": t.hp, "max_hp": t.max_hp, "atk": t.atk, "tq": int(t.qual),
				"name": str(t.name_str), "tier": int(t.tier)
			})
	var snap: Dictionary = {
		"v": 1,
		"gate": selected_gate,
		"gate_name": str(gate.get("name", "")),
		"wave": wave_idx,
		"wave_total": wave_total(),
		"hp": player.hp,
		"max_hp": player.max_hp,
		"level": int(save["level"]),
		"xp": int(save["xp"]),
		"gold": int(save["gold"]),
		"gold_earned": run_gold,
		"temp_queue": tq_out,
		"temp_shadows": ts_out,
		"difficulty": difficulty_index(),
		"ng_plus": ng_plus(),
		"endless": endless,
		"boss_rush": boss_rush,
		"tower": tower,
		"tower_cur": tower_cur,
		"endless_floor": endless_floor,
		"endless_curse": endless_curse.duplicate(true),
		"challenge_mode": challenge_mode,
		"challenge_mods": challenge_mods.duplicate(true),
		"daily_pen": run_daily_pen,
		"ult_sealed": ult_sealed,
		"time_left": gate_timer_t,
		"broken": gate_broken,
		"break_t": break_t,
		"break_kills": break_kills
	}
	SaveData.save_run(snap)
	run_snap = snap
	_dbg("[GATES] RUN_SNAP gate=%d wave=%d" % [selected_gate, wave_idx + 1])

func _apply_resume_state() -> void:
	resuming_run = false
	var s: Dictionary = resume_pending
	resume_pending = {}
	if s.is_empty() or player == null:
		return
	run_gold = max(0, int(s.get("gold_earned", 0)))
	if tower:
		tower_cur = int(clamp(int(s.get("tower_cur", tower_cur)), 1, TOWER_MAX))
		tower_apply_floor(tower_cur)
	if endless:
		endless_floor = int(clamp(int(s.get("endless_floor", 1)), 1, 9999))
		var ecv: Variant = s.get("endless_curse", {})
		endless_curse = (ecv as Dictionary) if typeof(ecv) == TYPE_DICTIONARY else {}
		gate["waves"] = _endless_waves(endless_floor)
	var wt: int = wave_total()
	if wt > 0:
		wave_idx = int(clamp(int(s.get("wave", 0)), 0, wt - 1))
	else:
		wave_idx = 0
	wave_active = false
	wave_delay = 1.0
	boss_spawned = false
	gate_cleared = false
	gate_boss_down = false
	arise_done_pending = false
	player.hp = clamp(float(s.get("hp", player.max_hp)), 1.0, player.max_hp)
	temp_queue.clear()
	var tqv: Variant = s.get("temp_queue", [])
	if typeof(tqv) == TYPE_ARRAY:
		for e in tqv:
			if typeof(e) == TYPE_DICTIONARY:
				temp_queue.append({"kind": str(e.get("kind", "melee")), "pos": Vector3(float(e.get("x", 0.0)), 0.0, float(e.get("z", 0.0)))})
	temp_shadows.clear()
	var tsv: Variant = s.get("temp_shadows", [])
	if typeof(tsv) == TYPE_ARRAY:
		for e in tsv:
			if typeof(e) == TYPE_DICTIONARY:
				_spawn_saved_temp_shadow(e)
	# 5.0: restore the gate timer and any gate break in progress
	if gate_timer_on:
		if s.has("time_left"):
			gate_timer_t = float(clamp(float(s.get("time_left", gate_timer_max)), 0.0, gate_timer_max))
			gate_timer_warned = gate_timer_t <= GATE_TIMER_WARN_SEC
		if bool(s.get("broken", false)):
			gate_broken = true
			break_t = float(clamp(float(s.get("break_t", GATE_BREAK_TIME)), 1.0, GATE_BREAK_TIME))
			break_kills = int(clamp(int(s.get("break_kills", 0)), 0, GATE_BREAK_KILLS))
			boss_spawned = true
			wave_active = false
			wave_delay = 0.0
			break_wave_t = 1.0
			_dbg("[GATES] GATE_BREAK_RESUMED t=%.0f kills=%d" % [break_t, break_kills])
	run_snap = {}
	_dbg("[GATES] RUN_RESUMED gate=%d wave=%d hp=%d gold_run=%d" % [selected_gate, wave_idx + 1, int(round(player.hp)), run_gold])

func _spawn_saved_temp_shadow(e: Dictionary) -> void:
	if player == null:
		return
	var kind_s: String = str(e.get("kind", "melee"))
	var sh = ShadowScript.new()
	sh.is_temp = true
	world.add_child(sh)
	var tq: int = int(clamp(int(e.get("tq", 0)), 0, 3))
	var tier_v: int = int(e.get("tier", 1 + selected_gate))
	var atk_v: float = float(e.get("atk", (11.0 + float(selected_gate) * 5.0 + float(save["level"]) * 0.9) * squad_bonus() * float(Combat.SHADOW_QUAL_MULT[tq])))
	var nm: String = str(e.get("name", "Risen Shaman" if kind_s == "ranged" else "Risen Goblin"))
	sh.setup(self, tier_v, atk_v, nm, kind_s, 0, 0, "knight", 0, tq)
	sh.sid = -1 - int(temp_shadows.size())
	sh.global_position = Vector3(float(e.get("x", 0.0)), 0.0, float(e.get("z", 0.0)))
	sh.rising = false
	sh.rise_t = 0.0
	if sh.model.has("root") and is_instance_valid(sh.model["root"]):
		(sh.model["root"] as Node3D).position = Vector3(0, 0, 0)
	if e.has("hp"):
		sh.hp = clamp(float(e["hp"]), 1.0, sh.max_hp)
	shadows.append(sh)
	temp_shadows.append(sh)

func show_menu() -> void:
	state = "menu"
	if net != null:
		net.mp_on_menu()
	story_active = false
	finisher_active = false
	Engine.time_scale = 1.0
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	hub_near = -1
	hub_move = Vector2.ZERO
	hub_walk_marked = false
	hub_locked_marked = -1
	ult_cut_t = 0.0
	ult_seq_active = false
	run_daily_pen = false
	ult_sealed = false
	kill_stack_n = 0
	_gate_timer_clear()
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
	gate_boss_down = false
	arise_done_pending = false
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	_extra_reset()
	cam_yaw = 0.0
	cam_pitch = 0.30
	activity_touch()
	_build_hub_world()
	ensure_daily()
	ensure_login_streak()
	ui.show_menu()
	SaveData.save_data(save)
	_dbg("[GATES] MENU")
	_maybe_ask_tutorial()

# 7.10: the first time a player joins, ask YES/NO whether they want the tutorial.
# The answer is remembered in the save (tut_asked) so it only ever asks once.
func _maybe_ask_tutorial() -> void:
	if test_mode or tutorial_replay:
		return
	if bool(save.get("tut_asked", false)):
		return
	if bool(_tut2().get("done", false)):
		save["tut_asked"] = true
		SaveData.save_data(save)
		return
	if tutorial_ask_open:
		return
	tutorial_ask_open = true
	if ui != null and ui.has_method("show_tutorial_ask"):
		ui.show_tutorial_ask()
		_dbg("[GATES] TUTORIAL_ASK_SHOWN")

func tutorial_ask_answer(yes: bool) -> void:
	tutorial_ask_open = false
	save["tut_asked"] = true
	if not yes:
		var td_na: Dictionary = _tut2()
		td_na["skipped"] = true
	SaveData.save_data(save)
	_dbg("[GATES] TUTORIAL_ASK_%s" % ("YES" if yes else "NO"))
	if yes:
		start_tutorial_gate()

# ---------------- 5.9: THE CLASS, THE GATE, THE OFFER ----------------

func class_id() -> String:
	var c: String = str(save.get("class", ""))
	return c if ClassTable.has_id(c) else ""

# 6.7: bonus points, job stage and the two stage mechanics (kill stacks, kill refund)
func bonus_points() -> int:
	return max(0, int(save.get("bonus_points", 0)))

func class_stage() -> int:
	return ClassTable.stage_for(class_id(), bonus_points())

func class_preview_stage(id: String) -> int:
	return ClassTable.stage_for(id, bonus_points())

func class_job_name() -> String:
	var id: String = class_id()
	if id == "":
		return ""
	return ClassTable.stage_name(id, class_stage())

# 6.8: Ruler's Vessel final stage - the first skill slot gets a second charge
func second_charge_slot() -> String:
	if not ClassTable.second_charge(class_id(), class_stage()):
		return ""
	var ids: Array = skill_bar_ids()
	if ids.is_empty():
		return ""
	return str(ids[0])

# 6.8: Shadow Monarch final stage - summoned squad shadows rise at 50% health
func shadow_rise_frac() -> float:
	return clamp(ClassTable.shadow_rise_hp(class_id(), class_stage()), 0.05, 1.0)

func kill_stack_mult() -> float:
	if class_id() == "":
		return 1.0
	var pct: float = ClassTable.kill_stack_pct(class_id(), class_stage())
	if pct <= 0.0:
		return 1.0
	return 1.0 + pct * float(kill_stack_n)

func _kill_stack_add() -> void:
	var capn: int = ClassTable.kill_stack_cap(class_id(), class_stage())
	if capn <= 0:
		kill_stack_n = 0
		return
	if kill_stack_n < capn:
		kill_stack_n += 1
		if kill_stack_n == capn:
			_dbg("[GATES] KILL_STACK_MAX %d" % capn)

func _class_on_kill() -> void:
	# Ruler's Vessel path: every kill shortens the running skill cooldowns (Ruler's Authority)
	if class_id() != "rulers_vessel":
		return
	var rf: float = ClassTable.cd_refund(class_id(), class_stage())
	if rf <= 0.0:
		return
	var any: bool = false
	for k in skill_cds.keys():
		if float(skill_cds[k]) > 0.0:
			skill_cds[k] = max(0.0, float(skill_cds[k]) - rf)
			any = true
	if any:
		_dbg("[GATES] RULER_REFUND %.2f" % rf)

func _check_class_stage_up(announce: bool = true) -> void:
	var id: String = class_id()
	if id == "":
		return
	var st: int = class_stage()
	var seen: int = int(save.get("class_stage_seen", st))
	if st > seen:
		save["class_stage_seen"] = st
		var nm: String = ClassTable.stage_name(id, st)
		if announce and ui != null:
			ui.show_system_message("[Job advance: %s]" % nm, 2.4, true)
			ui.toast("JOB ADVANCED: %s" % nm, Color(0.72, 0.95, 1.0))
		if audio != null:
			audio.play("levelup", 1.15, 0.75)
		_dbg("[GATES] CLASS_STAGE_UP %s %d" % [id, st])
		SaveData.save_data(save)
	elif st < seen:
		save["class_stage_seen"] = st

func job_line_text() -> String:
	if Lang.is_ar():
		if class_id() == "":
			return "لا وظيفة بعد  -  أنهِ بوابة الفئة  -  نقاط المكافأة %d" % bonus_points()
		var ida: String = class_id()
		var sta: int = class_stage()
		var nka: int = ClassTable.kills_to_next(ida, bonus_points())
		var taila: String = (("المرحلة التالية عند %d" % ClassTable.next_stage_at(sta)) if nka > 0 else "أعلى مرحلة")
		return "الوظيفة %s  -  المرحلة %d/%d  -  القتلات %d  -  نقاط المكافأة %d  -  %s" % [Lang.t(ClassTable.stage_name(ida, sta)), sta + 1, ClassTable.STAGE_COUNT, int(save.get("total_kills", 0)), bonus_points(), taila]
	if class_id() == "":
		return "NO JOB YET  -  CLEAR THE CLASS GATE  -  BONUS POINTS %d" % bonus_points()
	var cid: String = class_id()
	var cst: int = class_stage()
	var nk: int = ClassTable.kills_to_next(cid, bonus_points())
	var tail: String = (("NEXT TIER AT %d" % ClassTable.next_stage_at(cst)) if nk > 0 else "FINAL TIER")
	return "JOB %s  -  TIER %d/%d  -  KILLS %d  -  BONUS POINTS %d  -  %s" % [ClassTable.stage_name(cid, cst), cst + 1, ClassTable.STAGE_COUNT, int(save.get("total_kills", 0)), bonus_points(), tail]

func class_gate_def() -> Dictionary:
	# 7.0: the sealed cathedral dungeon of the job change quest (rank B scaling, no waves)
	var g: Dictionary = (GATES[CLASS_GATE_IDX] as Dictionary).duplicate(true)
	g["name"] = "THE JOB CHANGE QUEST"
	g["rank"] = "B"
	g["boss"] = "BLOOD-RED COMMANDER IGRIS"
	g["boss_kind"] = "igris"
	g["accent"] = Color(0.58, 0.62, 0.78)
	g["floor"] = Color(0.055, 0.06, 0.075)
	g["fog"] = Color(0.03, 0.03, 0.045)
	g["enemy_skin"] = Color(0.3, 0.32, 0.4)
	g["enemy_robe"] = Color(0.16, 0.14, 0.24)
	g["waves"] = []
	g["reward_gold"] = 0
	g["reward_xp"] = 0
	return g

func class_quest_expected_time() -> float:
	return CLASS_QUEST_EXPECTED_TIME_TEST if test_mode else CLASS_QUEST_EXPECTED_TIME

func class_quest_timing() -> bool:
	return ["corridor", "hall", "door", "throne", "arise", "trial"].has(class_quest_phase)

func class_quest_clock_text(secs: float = -1.0) -> String:
	var ti: int = int(max(secs if secs >= 0.0 else class_quest_time, 0.0))
	return "%02d:%02d:%02d" % [int(ti / 3600), int(ti / 60) % 60, ti % 60]

func class_quest_phase_label() -> String:
	if not class_gate:
		return ""
	match class_quest_phase:
		"window":
			return "THE SEALED CATHEDRAL"
		"corridor":
			return "COLONNADE CORRIDOR"
		"hall":
			return "KNIGHT HALL"
		"door":
			return "THE GREAT DOOR"
		"throne":
			return "THRONE ROOM"
		"arise":
			return "BLOOD-RED COMMANDER IGRIS"
		"trial":
			return "THE TRIAL"
		"results":
			return "THE QUEST IS COMPLETE"
		"forfeit":
			return "FORFEITED"
	return ""

func class_gate_lock_active() -> bool:
	# 7.0: locked in until the quest is cleared, forfeited or the hunter dies; the result
	# window and the class choice are not part of the fight. Settings stay reachable.
	if state != "gate" or not class_gate:
		return false
	if gate_cleared or result_pending:
		return false
	if player == null or not is_instance_valid(player):
		return false
	if not player.alive:
		return false
	if class_offer_on or class_quest_results_on:
		return false
	if class_quest_phase == "done" or class_quest_phase == "forfeit":
		return false
	return true

func _class_quest_table() -> String:
	var exp_t: float = CLASS_QUEST_EXPECTED_TIME_TEST
	return "expected=%ds(test %ds) perfect=%d bonuses=4x%d clear=%d magi=%d summon=%.1f->%.1fs/%.0fs arise_tries=%d shop=%d" % [int(CLASS_QUEST_EXPECTED_TIME), int(exp_t), CLASS_QUEST_PERFECT_LIMIT, CLASS_QUEST_BONUS_POINTS, CLASS_QUEST_CLEAR_POINTS, CLASS_TRIAL_MAGI, CLASS_TRIAL_SUMMON_START, CLASS_TRIAL_SUMMON_END, CLASS_TRIAL_SUMMON_RAMP, CLASS_ARISE_TRIES, GATE_SHOP_ITEMS.size()]

func _class_quest_reset_state() -> void:
	class_quest_phase = ""
	class_quest_phase_t = 0.0
	class_quest_time = 0.0
	class_quest_kills = 0
	class_quest_kills_phase = 0
	class_quest_spawn_t = 0.0
	class_quest_win_t = 0.0
	class_quest_magi_alive = 0
	class_quest_puppets = 0
	class_quest_magi_drops = 0
	class_quest_heartstone_used = false
	class_quest_heartstone_picked = false
	class_quest_trial_pending = -1.0
	class_quest_result_lines = []
	class_quest_result_step = 0
	class_quest_result_t = 0.0
	class_quest_results_on = false
	class_quest_total = 0
	class_quest_done = false
	class_quest_intro_line = 0
	class_quest_intro_t = 0.0
	class_quest_door_open = false

func class_gate_available() -> bool:
	# appears once the player has extracted at least one shadow; seals once the class is set
	if class_id() != "":
		return false
	if typeof(save.get("shadows")) != TYPE_ARRAY or (save["shadows"] as Array).is_empty():
		return false
	return true

func class_gate_retake_available() -> bool:
	# 7.1: after the job change, the gate can be replayed from the hub to pick a different job
	return class_id() != ""

func class_gate_entry_available() -> bool:
	return class_gate_available() or class_gate_retake_available()

func start_class_gate() -> void:
	if state != "menu" or not class_gate_entry_available():
		return
	class_gate_prev_gate = selected_gate
	class_gate = true
	class_gate_replay = class_id() != ""
	class_gate_armed = false
	class_offer_on = false
	start_gate(CLASS_GATE_IDX)

func class_gate_reset() -> void:
	class_gate = false
	class_gate_armed = false
	class_gate_replay = false
	class_offer_on = false
	class_offer_step = 0
	class_offer_wait = 0.0
	class_offer_line = 0
	class_offer_pick = ""
	_class_quest_reset_state()
	class_quest_arch = {}
	class_quest_heartstone = null
	_class_offer_cleanup()
	if class_gate_prev_gate >= 0:
		selected_gate = int(clamp(class_gate_prev_gate, 0, GATES.size() - 1))
		save["selected_gate"] = selected_gate
	class_gate_prev_gate = -1

func skill_bar_ids() -> Array:
	# 5.9: Shadow Command leaves the 8-slot bar for Monarch (its own control beside ATK)
	# and is hidden for the whole class gate run (shadows off)
	var out: Array = []
	var cid: String = class_id()
	for id in SKILL_IDS:
		if id == "command" and (class_gate or ClassTable.command_own(cid, class_stage())):
			continue
		out.append(id)
	return out

func command_control_visible() -> bool:
	if state != "gate" or class_gate:
		return false
	return ClassTable.command_own(class_id(), class_stage())

func squad_control_hidden() -> bool:
	return class_gate

func monarch_command_target():
	# 5.9: the enemy the hunter faces (60 degree cone, nearest) else the last enemy hit
	if player == null or not is_instance_valid(player):
		return null
	var fwd: Vector3 = player.facing()
	var best = null
	var best_d: float = 16.0
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		if bool(e.get("veiled")):
			continue
		var to: Vector3 = e.global_position - player.global_position
		to.y = 0.0
		var dd: float = to.length()
		if dd > best_d or dd < 0.05:
			continue
		if to.normalized().dot(fwd) < 0.5:
			continue
		best_d = dd
		best = e
	if best != null:
		return best
	if last_player_hit != null and is_instance_valid(last_player_hit) and last_player_hit.alive:
		if last_player_hit.global_position.distance_to(player.global_position) <= 16.0:
			return last_player_hit
	return null

func _class_offer_lines() -> Array:
	if class_id() != "":
		return ["[You cleared the trial again.]", "[The System has been watching.]", "[Choose what you are.]"]
	return ["[You cleared a rank B gate alone.]", "[The System has been watching.]", "[Choose what you are.]"]

func _class_offer_begin() -> void:
	class_gate_armed = false
	if class_offer_on:
		return
	class_offer_on = true
	class_offer_step = 0
	class_offer_wait = 0.0
	class_offer_line = 0
	class_offer_pick = ""
	set_joy(Vector2.ZERO)
	_dbg("[GATES] CLASS_OFFER")

func class_offer_active() -> bool:
	return class_offer_on and class_offer_step >= 2

func _class_offer_cleanup() -> void:
	if ui != null and ui.has_method("close_class_offer"):
		ui.close_class_offer()
	elif class_offer_node != null and is_instance_valid(class_offer_node):
		class_offer_node.queue_free()
	class_offer_node = null

func _class_offer_show_line(i: int) -> void:
	if ui == null:
		return
	var lines: Array = _class_offer_lines()
	if i >= 0 and i < lines.size():
		ui.show_system_message(str(lines[i]), 1.5, true)

func class_offer_tap(pos: Vector2) -> void:
	if not class_offer_on or class_offer_node == null or not is_instance_valid(class_offer_node):
		return
	if camera == null:
		return
	var res: String = class_offer_node.tap(pos, camera, ui)
	if res == "confirm":
		class_offer_pick = str(class_offer_node.pick)
		class_offer_step = 3
		class_offer_wait = 0.0
		var d: Dictionary = ClassTable.def(class_offer_pick, class_preview_stage(class_offer_pick))
		var sys_line: String = str(d.get("system_line", ""))
		if class_id() != "":
			sys_line = "[YOUR JOB HAS CHANGED.]"
		if ui != null and sys_line != "":
			ui.show_system_message(sys_line, 2.0, true)
		_dbg("[GATES] CLASS_CONFIRM %s" % class_offer_pick)

func _class_offer_finish(id: String) -> void:
	var prev_id: String = class_id()
	save["class"] = id
	save["class_stage_seen"] = class_stage()
	SaveData.save_data(save)
	SaveData.write_backup(save)
	_class_offer_cleanup()
	bump_event("class_set")
	if prev_id != "" and prev_id != id:
		bump_event("class_change")
		_dbg("[GATES] CLASS_CHANGED %s -> %s" % [prev_id, id])
	_dbg("[GATES] CLASS_SET %s" % id)

func _update_class_offer(delta: float) -> void:
	if not class_offer_on:
		return
	if class_offer_step == 0:
		# world quiet, then the three System lines one after another
		class_offer_wait = 0.0
		class_offer_line = 1
		_class_offer_show_line(0)
		class_offer_step = 1
	elif class_offer_step == 1:
		class_offer_wait += delta
		if class_offer_line < 3 and class_offer_wait >= 1.6:
			class_offer_wait = 0.0
			_class_offer_show_line(class_offer_line)
			class_offer_line += 1
		if class_offer_line >= 3 and class_offer_wait >= 1.7:
			# the three cards, in world space, in front of the hunter
			_class_offer_cleanup()
			if ui != null and ui.has_method("open_class_offer"):
				class_offer_node = ui.open_class_offer(self)
			else:
				class_offer_node = ClassOfferScript.new()
				add_child(class_offer_node)
				class_offer_node.build(self)
			class_offer_step = 2
			class_offer_wait = 0.0
			_dbg("[GATES] CLASS_CARDS")
	elif class_offer_step == 2:
		if class_offer_node != null and is_instance_valid(class_offer_node) and camera != null:
			class_offer_node.tick(delta, camera)
			class_offer_node.set_aim(Vector2(640.0, 360.0), camera, ui)
	elif class_offer_step == 3:
		if class_offer_node != null and is_instance_valid(class_offer_node) and camera != null:
			class_offer_node.tick(delta, camera)
			if class_offer_node.finished:
				class_offer_step = 4
				class_offer_wait = 0.0
				_dbg("[GATES] CLASS_SEAL")
	elif class_offer_step == 4:
		class_offer_wait += delta
		if class_offer_wait >= 1.9:
			class_offer_step = 5
			class_offer_on = false
			var id: String = class_offer_pick
			_class_offer_finish(id)
			_to_hub_common()

# 5.9: the ARISE presentation is an in-world hologram in front of the fallen boss
func _build_arise_holo(pos: Vector3) -> void:
	_clear_arise_holo()
	if world == null or not is_instance_valid(world):
		return
	var dir_v: Vector3 = Vector3(0.0, 0.0, 1.0)
	if player != null and is_instance_valid(player):
		dir_v = Vector3(player.global_position.x - pos.x, 0.0, player.global_position.z - pos.z)
	if dir_v.length() < 0.1:
		dir_v = Vector3(0.0, 0.0, 1.0)
	dir_v = dir_v.normalized()
	var hpos: Vector3 = pos + dir_v * 1.9
	var holo = AriseHoloScript.new()
	world.add_child(holo)
	holo.build(hpos, arise_cine_name, gate.get("accent", Color(0.72, 0.52, 1.0)), arise_cine_dur, acc_reduce_motion())
	arise_holo = holo
	_dbg("[GATES] ARISE_HOLO")

func _clear_arise_holo() -> void:
	if arise_holo != null and is_instance_valid(arise_holo):
		arise_holo.queue_free()
	arise_holo = null

# 6.0: after the ARISE sequence (world hologram + body cine) finishes, the gate stays
# open for free roam: the class gate goes on to the class offer, every other gate shows
# the exit hologram button in the middle of the room.
func _update_arise_done() -> void:
	if not arise_done_pending:
		return
	if arise_cine_active or arise_cine_t > 0.0:
		return
	if arise_cine_node != null and is_instance_valid(arise_cine_node):
		return
	arise_done_pending = false
	_cleanup_arise_cine()
	if state != "gate" or gate_cleared or result_pending:
		return
	if class_gate:
		# 7.0: after Igris rises (or is lost), the trial continues
		class_quest_phase = "arise"
		class_quest_trial_pending = 0.0
		if ui != null:
			ui.show_system_message("[THE TRIAL CONTINUES.]", 1.6, true)
	else:
		_show_gate_exit()

# 7.10: the leave-gate hologram button is gone - the arena portal is the way out.
# Walking into it (after the boss falls) shows the ENTER PORTAL prompt when close and
# steps the hunter through after a short dwell inside the portal ring.
func _ensure_portal_prompt() -> void:
	if gate_portal_prompt != null and is_instance_valid(gate_portal_prompt):
		return
	if world == null or not is_instance_valid(world):
		return
	var root: Node3D = Node3D.new()
	root.position = Vector3(gate_portal_pos.x, 0.0, gate_portal_pos.z)
	world.add_child(root)
	var lab: Label3D = Label3D.new()
	lab.text = Lang.t("ENTER PORTAL")
	lab.font = Lang.serif_font()
	lab.font_size = 48
	lab.pixel_size = 0.0055
	lab.modulate = Color(0.62, 0.94, 1.0, 0.9)
	lab.outline_size = 8
	lab.outline_modulate = Color(0.01, 0.03, 0.06, 0.9)
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.no_depth_test = false
	lab.render_priority = 2
	lab.position = Vector3(0.0, 1.35, 1.5)
	root.add_child(lab)
	root.visible = false
	gate_portal_prompt = root
	gate_portal_label = lab

func _show_gate_exit() -> void:
	if state != "gate" or world == null or not is_instance_valid(world):
		return
	if gate_exit_on:
		return
	gate_exit_on = true
	gate_exit_pressed = false
	gate_portal_dwell = 0.0
	gate_portal_near = false
	gate_portal_prompt_t = 0.0
	_ensure_portal_prompt()
	if gate_portal_prompt != null and is_instance_valid(gate_portal_prompt):
		gate_portal_prompt.visible = false
	_dbg("[GATES] GATE_EXIT_READY")

func _clear_gate_exit() -> void:
	if gate_portal_prompt != null and is_instance_valid(gate_portal_prompt):
		gate_portal_prompt.queue_free()
	gate_portal_prompt = null
	gate_portal_label = null
	gate_portal_dwell = 0.0
	gate_portal_near = false
	if gate_portal_mat != null and is_instance_valid(gate_portal_mat):
		gate_portal_mat.albedo_color = gate_portal_base_col

func _portal_leave() -> void:
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	_dbg("[GATES] GATE_EXIT")
	if state == "gate" and not gate_cleared and not result_pending and player != null and player.alive:
		if arise_pending:
			# left without arising the boss - the gate closes and no shadow comes out
			arise_pending = false
			arise_body = null
			_clear_arise_prompt()
			_dbg("[GATES] GATE_EXIT_NO_ARISE")
			_complete_gate(false)
		else:
			_complete_gate(true)

func _update_gate_exit(delta: float) -> void:
	if not gate_exit_on:
		return
	var live: bool = state == "gate" and not class_gate and not gate_cleared and not result_pending and player != null and player.alive and not get_tree().paused
	if not live:
		if gate_portal_prompt != null and is_instance_valid(gate_portal_prompt):
			gate_portal_prompt.visible = false
		gate_portal_dwell = 0.0
		gate_portal_near = false
		return
	gate_portal_prompt_t += delta
	var dx: float = player.global_position.x - gate_portal_pos.x
	var dz: float = player.global_position.z - gate_portal_pos.z
	var dist: float = sqrt(dx * dx + dz * dz)
	var near: bool = dist <= PORTAL_PROMPT_R
	if near and not gate_portal_near:
		_dbg("[GATES] GATE_PORTAL_NEAR")
	gate_portal_near = near
	_ensure_portal_prompt()
	if gate_portal_prompt != null and is_instance_valid(gate_portal_prompt):
		gate_portal_prompt.visible = near
	if gate_portal_label != null and is_instance_valid(gate_portal_label):
		var pu: float = 0.9
		if not acc_reduce_motion():
			pu = 0.9 + 0.02 * sin(gate_portal_prompt_t * TAU * 1.1)
		gate_portal_label.modulate = Color(0.62, 0.94, 1.0, pu)
	if gate_portal_mat != null and is_instance_valid(gate_portal_mat):
		var k: float = 0.85 if near else 0.0
		if k > 0.0 and not acc_reduce_motion():
			k = 0.85 + 0.03 * sin(gate_portal_prompt_t * TAU * 1.1)
		gate_portal_mat.albedo_color = gate_portal_base_col.lerp(Color(1.0, 1.0, 1.0, 0.98), k)
	if dist <= PORTAL_ENTER_R:
		gate_portal_dwell += delta
		if gate_portal_dwell >= PORTAL_DWELL and not gate_exit_pressed:
			gate_exit_pressed = true
			_dbg("[GATES] GATE_EXIT_PRESS")
			_portal_leave()
	else:
		gate_portal_dwell = 0.0

func start_gate(idx: int) -> void:
	perf_acc = 0.0
	perf_frames = 0
	perf_downgraded = false
	if state == "gate":
		return
	if class_gate:
		idx = CLASS_GATE_IDX
	elif not tower and not (net != null and net.in_mp()) and idx >= 0 and idx < GATES.size() and not gate_unlocked(idx):
		idx = 0
	selected_gate = int(clamp(idx, 0, GATES.size() - 1))
	if not tutorial_practice and not class_gate:
		save["selected_gate"] = selected_gate
	# 4.9 / 5.0: a failed daily or a broken gate penalty rides one gate run (resumed runs keep theirs from the snapshot)
	run_daily_pen = false
	ult_sealed = false
	var pen_start: bool = false
	var pen_src: String = "daily"
	if resuming_run and not resume_pending.is_empty():
		run_daily_pen = bool(resume_pending.get("daily_pen", false))
		ult_sealed = bool(resume_pending.get("ult_sealed", false))
	elif not tutorial_practice and not resuming_run:
		ensure_daily()
		var dfp: bool = bool(save.get("daily_fail_pending", false))
		var gbp: bool = bool(save.get("gate_break_pending", false))
		if dfp or gbp:
			pen_src = "daily" if dfp else "break"
			save["daily_fail_pending"] = false
			save["daily_fail_date"] = ""
			save["gate_break_pending"] = false
			run_daily_pen = true
			ult_sealed = true
			pen_start = true
			SaveData.save_data(save)
			_dbg("[GATES] DAILY_PENALTY" if pen_src == "daily" else "[GATES] BREAK_PENALTY")
	# 4.6: a fresh gate start drops any older snapshot and starts counting this run's gold
	if not resuming_run and not tutorial_practice:
		SaveData.clear_run()
		run_snap = {}
	if not resuming_run:
		endless = bool(save.get("endless", false)) and not tutorial_practice
		boss_rush = bool(save.get("boss_rush", false)) and not endless
	if challenge_mode != "":
		endless = false
		boss_rush = false
	if extra_mode != "":
		endless = false
		boss_rush = false
		tower = false
		challenge_mode = ""
	if class_gate:
		endless = false
		boss_rush = false
		tower = false
		challenge_mode = ""
		extra_mode = ""
		challenge_mods = []
	endless_curse = {}
	if tutorial_practice:
		gate = (GATES[0] as Dictionary).duplicate(true)
		gate["name"] = "TRAINING GROUND"
		gate["waves"] = []
		gate["reward_gold"] = 0
		gate["reward_xp"] = 0
		endless_floor = 0
	elif tower:
		endless = false
		boss_rush = false
		gate = (GATES[selected_gate] as Dictionary).duplicate(true)
		gate["tower"] = true
		tower_apply_floor(tower_cur)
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
		if extra_mode != "":
			gate = _extra_gate_setup(gate)
		if class_gate:
			gate = class_gate_def()
		endless_floor = 0
	_gate_timer_setup()
	get_tree().paused = false
	_clear_world()
	state = "gate"
	_build_arena(gate["accent"], gate["floor"], gate["fog"], "" if (tutorial_practice or class_gate) else _weather_for(selected_gate))
	if class_gate:
		_class_cathedral_build()
	if not tutorial_practice:
		_spawn_hazards()
	player = PlayerScript.new()
	world.add_child(player)
	player.setup(self)
	apply_player_weapon_visual()
	player.global_position = Vector3(0, 0, 5.0)
	ui.show_hud()
	wave_idx = 0
	wave_active = false
	wave_delay = 1.0
	_class_quest_reset_state()
	boss = null
	boss_spawned = false
	gate_cleared = false
	arise_pending = false
	gate_boss_down = false
	arise_done_pending = false
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	result_pending = false
	qte_active = false
	qte_t = 0.0
	qte_target = null
	qte_kind = ""
	qte_cd = 0.0
	dash_glow_t = 0.0
	dash_glow_max = 0.0
	dash_glow_enemy = null
	shadow_step_t = 0.0
	shadow_step_enemy = null
	swap_cd = 0.0
	cur_skill_id = ""
	elem_txt_t = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0
	hitstop_until = 0
	cam_shake = 0.0
	domain_node = null
	domain_timer = 0.0
	skill_cds = {}
	for id in SKILL_IDS:
		skill_cds[id] = 0.0
	sc_charges = 0
	stamina = stamina_max()
	mana = mana_max()
	yoo_shield_t = 0.0
	yoo_shield_hp = 0
	if player != null and is_instance_valid(player) and player.has_method("hide_yoo_shield"):
		player.hide_yoo_shield()
	kill_marked = false
	attack_marked = false
	move_marked = false
	temp_queue.clear()
	temp_shadows.clear()
	temp_ready_marked = false
	run_gold = 0
	prune_t = 1.0
	joy_vec = Vector2.ZERO
	combo_hits = 0
	combo_timer = 0.0
	boss_intro_t = 0.0
	ult_charge = 0.0
	ult_ready_marked = false
	run_kills = 0
	kill_stack_n = 0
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
		_dbg("[GATES] TOWER_START %d" % tower_cur)
	if challenge_mode != "":
		_dbg("[GATES] CHALLENGE %s gate=%d mods=%d" % [challenge_mode, selected_gate, challenge_mods.size()])
	_dbg("[GATES] GATE_START %d %s" % [selected_gate, str(gate["name"])])
	if class_gate:
		_class_quest_start()
	if extra_mode != "":
		_dbg("[GATES] EXTRA %s %s" % [extra_mode, str(gate["name"])])
	if endless:
		_dbg("[GATES] ENDLESS %d" % endless_floor)
		if not endless_curse.is_empty():
			if ui != null:
				ui.toast("CURSE: %s - %s" % [str(endless_curse.get("name", "")), str(endless_curse.get("desc", ""))], Color(1.0, 0.6, 0.45))
	if boss_rush:
		_dbg("[GATES] BOSS_RUSH")
	var gel: String = Combat.gate_element(selected_gate)
	if gel != "none" and not tutorial_practice:
		_dbg("[GATES] GATE_ELEM %s weak=%s resist=%s" % [gel, Combat.weak_of(gel), Combat.resist_of(gel)])
		if ui != null and not endless:
			ui.toast("GATE ELEMENT %s  -  WEAK TO %s  -  RESISTS %s" % [Combat.element_name(gel), Combat.element_name(Combat.weak_of(gel)), Combat.element_name(Combat.resist_of(gel))], Combat.element_color(gel))
	# 4.0 Part 2: the tutorial is its own practice dungeon from the hub, never inside Gate E
	tutorial_active = false
	tutorial_mode = ""
	hunter_cds = {}
	squad_summon_cd = 0.0
	if tutorial_practice:
		_start_combat_tutorial()
	else:
		tutorial_replay = false
		if ui != null and ui.has_method("hide_tutorial_card"):
			ui.hide_tutorial_card()
		if ui != null and ui.has_method("set_tutorial"):
			ui.set_tutorial("")
	if resuming_run:
		_apply_resume_state()
	if pen_start and ui != null:
		if pen_src == "break":
			ui.show_system_message("Gate broken: max HP -30%, ultimate sealed until the first boss.", 3.6, true)
		else:
			ui.show_system_message("Daily quest failed: max HP -30%, ultimate sealed until the first boss.", 3.6, true)

func _spawn_active_shadows_at_start() -> void:
	# 6.1: the squad starts each gate dismissed - the SUMMON toggle calls the active
	# shadows out of the hunter's own shadow pool (class gate and no-shadow modes stay off)
	_squad_reset()
	if extra_no_shadows() or class_gate:
		return
	var actives: Array = _active_shadow_records()
	var cap: int = shadow_army_cap()
	_dbg("[GATES] ARMY_CAP %d" % cap)
	if not actives.is_empty() and player != null:
		_dbg("[GATES] SQUAD_READY %d" % min(actives.size(), cap))
	_squad_pool_init()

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

# ---------------- 4.8: PER stat (5.5: both caps land at PER 30; 5.6: first point gets a visible step) ----------------
const PER_START: int = 5
const PER_LEAD_PER_PT: float = 0.02      # +2% telegraph lead per point over 5
const PER_LEAD_CAP: float = 0.5          # +50% at PER 30 (25 points)
const PER_DETECT_BASE: float = 1.5       # metres at PER 5
const PER_DETECT_STEP: float = 3.0       # 5.6: the FIRST point over 5 is worth +3.0 m, so PER 6 = 4.5 m (past every melee strike-reveal: reach 2.4 + 1.2 = 3.6 m)
const PER_DETECT_PER_PT: float = 0.2917  # 5.6: after the first point +0.2917 m/pt ((11.5 - 4.5) / 24), so the cap still lands at PER 30
const PER_DETECT_CAP: float = 11.5       # 5.5: capped at PER 30 (was 13 m, which needed PER 33.75)

func perception_lead_mult() -> float:
	# PER stretches the lead time before an enemy attack telegraphs (cap +50% at PER 30)
	var per: float = max(float(save.get("per", PER_START)), float(PER_START))
	return 1.0 + clamp((per - float(PER_START)) * PER_LEAD_PER_PT, 0.0, PER_LEAD_CAP)

func _per_detect_at(per: float) -> float:
	# 5.6: 1.5 m at PER 5; the first point jumps to 4.5 m (PER 6), then +0.2917 m/pt, 11.5 m at PER 30
	var pts: float = max(per - float(PER_START), 0.0)
	var r: float = PER_DETECT_BASE
	if pts >= 1.0:
		r += PER_DETECT_STEP + (pts - 1.0) * PER_DETECT_PER_PT
	return clamp(r, PER_DETECT_BASE, PER_DETECT_CAP)

func perception_detect_radius() -> float:
	# PER reveals hidden elites inside this radius
	var per: float = max(float(save.get("per", PER_START)), float(PER_START))
	return _per_detect_at(per)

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
	var pt_atk: float = float(save.get("pt_atk", 0))
	var pt_def: float = float(save.get("pt_def", 0))
	var pt_hp: float = float(save.get("pt_hp", 0))
	var pt_crit: float = float(save.get("pt_crit", 0))
	var def_raw: float = vit * 1.2 + gdef + pt_def * 3.0
	var set_mult: float = 1.12 if active_set() != "" else 1.0
	var lb: Dictionary = leader_buffs()
	var hm: float = 1.08 if not hunter_mode_def().is_empty() else 1.0
	var hp_v: float = (100.0 + vit * 12.0 + ghp + pt_hp * 25.0) * set_mult * (1.0 + set_bonus_val("hp")) * challenge_php()
	if run_daily_pen:
		# 4.9: failed daily penalty run - max HP down 30%
		hp_v *= 0.7
	var atk_v: float = (14.0 + strv * 3.0 + gatk + pt_atk * 4.0) * set_mult * (1.0 + set_bonus_val("atk")) * (1.0 + float(lb.get("atk", 0.0))) * hm * challenge_patk()
	var def_v: float = def_raw / (def_raw + 60.0)
	var cdef: float = challenge_dr() + set_bonus_val("dr")
	if cdef > 0.0:
		def_v = 1.0 - (1.0 - def_v) * (1.0 - clamp(cdef, 0.0, 0.9))
	return {
		"max_hp": hp_v,
		"atk": atk_v,
		"crit": 0.08 + agi * 0.004 + gcrit + pt_crit * 0.012 + set_bonus_val("crit") + float(lb.get("crit", 0.0)),
		"speed": 6.3 + agi * 0.05,
		"defense": def_v,
		"power": (1.0 + float(save["int"]) * 0.03) * ClassTable.damage_out(class_id(), class_stage()),
		"per": float(save.get("per", PER_START)),
		"lead": perception_lead_mult(),
		"detect": perception_detect_radius()
	}

func xp_needed(lv: int) -> int:
	# 3.5: gentler curve past level 5 - the new SS..EX gates sit behind it
	var base: int = 60 + (lv - 1) * 40
	if lv > 5:
		var d: int = lv - 5
		base += d * d + d * 14
	return base

func add_xp(amount: int) -> int:
	var ups: int = 0
	save["xp"] = int(save["xp"]) + amount
	while int(save["xp"]) >= xp_needed(int(save["level"])):
		save["xp"] = int(save["xp"]) - xp_needed(int(save["level"]))
		save["level"] = int(save["level"]) + 1
		save["stat_points"] = int(save["stat_points"]) + 1
		ups += 1
		_dbg("[GATES] LEVELUP %d" % int(save["level"]))
		set_event_value("level_up", int(save["level"]))
	if ups > 0:
		# 7.0: "[ON LEVEL UP, YOU DO NOT RECEIVE STATUS HEALING.]" in the job change quest
		apply_player_stats(not class_gate)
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
	if acc_reduce_motion():
		fov_punch = 0.0
		return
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
	if boss_intro_t > 0.0 or state != "gate" or arise_cine_active or class_offer_on:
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
			return cam_relative(Vector2(kx, kz).normalized() * reverse_sign())
		return Vector2.ZERO
	return cam_relative(joy_vec * reverse_sign())

func set_joy(v: Vector2) -> void:
	joy_vec = v.limit_length(1.0)

func add_camera_look(dx: float, dy: float) -> void:
	if state != "gate":
		return
	cam_yaw = wrapf(cam_yaw - dx * 0.0065, -PI, PI)
	cam_pitch = clamp(cam_pitch + dy * 0.004, 0.02, 1.0)
	if not look_marked and absf(dx) > 0.5:
		look_marked = true
		_dbg("[GATES] CAM_LOOK")

func add_hub_rot(dx: float) -> void:
	hub_cam_yaw = wrapf(hub_cam_yaw + dx * 0.01, -PI, PI)
	if not hub_rot_marked and absf(dx) > 0.5:
		hub_rot_marked = true
		_dbg("[GATES] HUB_ROTATE")

func hub_tap_rotate() -> void:
	hub_cam_yaw = wrapf(hub_cam_yaw + PI * 0.25, -PI, PI)
	if not hub_rot_marked:
		hub_rot_marked = true
	_dbg("[GATES] HUB_ROTATE")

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

func gate_rank_req(i: int) -> String:
	if i < 0 or i >= GATE_RANK_REQS.size():
		return "E"
	return str(GATE_RANK_REQS[i])

func gate_unlocked(i: int) -> bool:
	# 4.0 FINAL: gates unlock purely by clearing the previous gate (rank is display only)
	if i <= 0:
		return true
	if i >= GATES.size():
		return false
	var cl: Array = save.get("clears", [])
	if i == 6:
		if cl.size() <= 5 or int(cl[5]) <= 0:
			return false
	elif cl.size() <= i - 1 or int(cl[i - 1]) <= 0:
		return false
	return true

func recommended_gate() -> int:
	# 5.4: the next gate to clear - the first unlocked gate with no clears yet
	var cl: Array = save.get("clears", [])
	for i in range(GATES.size()):
		if not gate_unlocked(i):
			break
		if cl.size() <= i or int(cl[i]) <= 0:
			return i
	return clampi(selected_gate, 0, GATES.size() - 1)

func gate_lock_reason(i: int) -> String:
	if i <= 0:
		return ""
	if i >= GATES.size():
		return ""
	var cl: Array = save.get("clears", [])
	if i == 6 and (cl.size() <= 5 or int(cl[5]) <= 0):
		return "Clear the S-rank gate to unlock the Trial."
	if cl.size() <= i - 1 or int(cl[i - 1]) <= 0:
		return "Clear the previous gate first."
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
			ui.toast("NEW GAME+ %d  -  %s" % [ng_plus(), ", ".join(ng_plus_mods())], Color(1.0, 0.86, 0.45))
		else:
			ui.toast("NEW GAME+ OFF", Color(0.72, 0.96, 1.0))
	_dbg("[GATES] NG_PLUS %d" % ng_plus())

func set_ng_plus(v: int) -> void:
	if not ng_plus_unlocked():
		if ui != null:
			ui.toast("CLEAR THE S-RANK GATE TO UNLOCK NEW GAME+", Color(1.0, 0.7, 0.45))
		return
	var n: int = clampi(v, 0, NG_PLUS_MAX)
	save["ng_plus"] = n
	SaveData.save_data(save)
	if ui != null:
		if n > 0:
			ui.toast("NEW GAME+ %d  -  %s" % [n, ", ".join(ng_plus_mods())], Color(1.0, 0.86, 0.45))
		else:
			ui.toast("NEW GAME+ OFF", Color(0.72, 0.96, 1.0))
	_dbg("[GATES] NG_PLUS %d" % ng_plus())

func ng_plus_option_text(n: int) -> String:
	if n <= 0:
		return "NEW GAME+ OFF  -  standard run"
	return "NEW GAME+ %d   enemy HP x%.2f   ATK x%.2f   reward x%.2f" % [n, 1.0 + 0.35 * float(n), 1.0 + 0.25 * float(n), 1.0 + 0.30 * float(n)]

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
	_dbg("[GATES] CHALLENGE_DONE %s score=%d best=%d first=%s" % [kind, score, int(cd.get(kind + "_best", 0)), str(first)])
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
	_dbg("[GATES] CHALLENGE_FAIL %s score=%d" % [kind, score])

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
	_dbg("[GATES] SHADOW_EVO %d %d" % [idx, e + 1])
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
	_dbg("[GATES] LANG %s" % v)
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
	_dbg("[GATES] DIFFICULTY %s" % difficulty_name())

func set_difficulty(idx: int) -> void:
	if idx < 0 or idx >= DIFFICULTIES.size():
		return
	save["difficulty"] = idx
	bump_event("difficulty_change")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("DIFFICULTY: %s" % difficulty_name(), Color(1.0, 0.86, 0.45))
	_dbg("[GATES] DIFFICULTY %s" % difficulty_name())

func difficulty_option_text(i: int) -> String:
	if i < 0 or i >= DIFFICULTIES.size():
		return ""
	var d: Dictionary = DIFFICULTIES[i]
	return "%s   enemy HP x%.2f   ATK x%.2f   reward x%.2f" % [str(d["name"]), float(d["hp"]), float(d["atk"]), float(d["reward"])]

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
	_dbg("[GATES] ENDLESS_MODE %s" % ("on" if endless else "off"))

func endless_scale() -> float:
	if tower:
		return 1.0 + 0.11 * float(max(tower_cur - 1, 0))
	if not endless:
		return 1.0
	return 1.0 + 0.16 * float(max(endless_floor - 1, 0))

func _tower_waves(floor_n: int) -> Array:
	var f: int = max(floor_n, 1)
	var m1: int = min(3 + int(f / 8), 6)
	var r1: int = min(1 + int(f / 12), 3)
	var m2: int = min(2 + int(f / 7), 5)
	var b1: int = min(1 + int(f / 20), 2)
	var waves: Array = [[m1, r1], [m2, r1, b1]]
	if f >= 15:
		waves.append([m1, min(r1 + 1, 4), b1, 1])
	return waves

func tower_boss_for(floor_n: int) -> Dictionary:
	for tb in TOWER_BOSSES:
		if int(tb["floor"]) == floor_n:
			return tb
	return {}

func tower_apply_floor(floor_n: int) -> void:
	gate["waves"] = _tower_waves(floor_n)
	gate["reward_gold"] = 25 + floor_n * 10
	gate["reward_xp"] = 12 + floor_n * 9
	var tb2: Dictionary = tower_boss_for(floor_n)
	if not tb2.is_empty():
		gate["boss_kind"] = str(tb2["kind"])
		gate["boss"] = "%s of Floor %d" % [str(tb2["name"]), floor_n]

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
	_dbg("[GATES] TOWER_END next=%d best=%d" % [int(save.get("tower_floor", 1)), int(save.get("tower_best", 0))])

func _tower_floor_clear() -> void:
	if state != "gate" or player == null:
		return
	var floor_n: int = max(tower_cur, 1)
	var dr: float = difficulty_reward_mult()
	var gold_gain: int = int(round(float(gate["reward_gold"]) * dr))
	var xp_gain: int = int(round(float(gate["reward_xp"]) * dr))
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	run_gold += gold_gain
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
		var bonus_gold: int = 80 + stage_m * 18
		save["gold"] = int(save["gold"]) + bonus_gold
		save["total_gold_earned"] = int(save["total_gold_earned"]) + bonus_gold
		set_event_value("gold", int(save["total_gold_earned"]))
		milestone_line = "  +%dg MILESTONE" % bonus_gold
		if stage_m % 10 == 0:
			save["stat_points"] = int(save["stat_points"]) + 1
			milestone_line += "  +1 STAT"
		bump_event("tower_milestone")
		_dbg("[GATES] TOWER_MILESTONE %d" % stage_m)
	var lvls: int = add_xp(xp_gain)
	if audio != null:
		audio.play("clear", 1.0 + float(floor_n) * 0.01, 0.8)
	if ui != null:
		ui.banner("TOWER FLOOR %d CLEARED%s" % [floor_n, milestone_line], Color(1.0, 0.86, 0.45), 2.0)
	_dbg("[GATES] TOWER_FLOOR %d lvls=%d" % [floor_n, lvls])
	if floor_n >= TOWER_MAX:
		save["tower_floor"] = TOWER_MAX
		save["tower_cleared"] = true
		SaveData.save_data(save)
		SaveData.write_backup(save)
		if ui != null:
			ui.banner("TOWER CONQUERED", Color(1.0, 0.86, 0.45), 3.0)
		_dbg("[GATES] TOWER_CONQUERED")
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
	gate_boss_down = false
	arise_done_pending = false
	boss_intro_t = 0.0
	wave_active = false
	wave_delay = 1.9
	wave_idx = 0
	tower_cur = floor_n + 1
	tower_apply_floor(tower_cur)
	# 5.0: each tower floor gets a fresh gate timer for its gate rank
	_gate_timer_setup()
	# 4.6: floor cleared - the next wave writes a fresh snapshot
	SaveData.clear_run()
	run_snap = {}
	if player != null and player.alive:
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.15)
	SaveData.save_data(save)
	SaveData.write_backup(save)
	_dbg("[GATES] TOWER_NEXT %d" % tower_cur)


func _endless_waves(floor_n: int) -> Array:
	var f: int = max(floor_n, 1)
	var m1: int = 3 + f
	var r1: int = int(f / 3)
	if f % 2 == 0:
		r1 += 1
	var m2: int = 2 + f
	var r2: int = int((f + 1) / 3)
	return [[m1, r1], [m2, r2]]

const TUT_HUB_HINTS: Array = ["tap %s", "tap %s"]

func tutorial_text(step: int) -> String:
	if tutorial_mode == "combat" and step >= 0 and step < TUT_COMBAT.size():
		return str((TUT_COMBAT[step] as Dictionary)["text"])
	return ""

func _tut2() -> Dictionary:
	var t: Variant = save.get("tut2")
	if typeof(t) != TYPE_DICTIONARY:
		t = {"combat": false, "hub": false, "done": false, "skipped": false}
		save["tut2"] = t
	var td: Dictionary = t
	for k in ["combat", "hub", "done", "skipped"]:
		if not td.has(k):
			td[k] = false
	return td

func start_tutorial_gate() -> void:
	if state != "menu":
		return
	if tutorial_active and tutorial_mode == "hub":
		# 7.6: the hub tour's TUTORIAL step starts the practice dungeon; the tour resumes after it
		if tutorial_hub_step >= 0 and tutorial_hub_step < TUT_HUB.size():
			if str((TUT_HUB[tutorial_hub_step] as Dictionary).get("panel", "")) == "tutorial":
				tutorial_hub_step += 1
		if ui != null and ui.has_method("hide_tour_card"):
			ui.hide_tour_card()
		tutorial_active = false
		tutorial_mode = ""
	tutorial_replay = true
	tutorial_practice = true
	selected_gate = 0
	start_gate(0)

func _tut_key_hint(d: Dictionary) -> String:
	var btn: String = str(d.get("btn", ""))
	var key: String = str(d.get("key", ""))
	if btn == "":
		return "TAP SKIP TO SKIP THIS STEP" if key == "" else str(key)
	var tn: String = btn.to_upper()
	if btn == "joystick":
		tn = "LEFT JOYSTICK"
	elif btn == "look":
		tn = "DRAG RIGHT SIDE"
	elif btn == "skill0":
		tn = "SKILL BUTTON 1"
	elif btn == "qte":
		tn = "COUNTER CIRCLE"
	elif btn == "arise":
		tn = "ARISE BUTTON (TOP)"
	elif btn == "swap":
		tn = "SWAP BUTTON (BOTTOM)"
	elif btn == "step":
		tn = "SHADOW STEP BUTTON"
	elif btn == "potion":
		tn = "POTION BUTTON (TOP LEFT)"
	elif btn == "shop":
		tn = "SHOP BUTTON (TOP LEFT)"
	elif btn == "inventory":
		tn = "INV BUTTON (TOP LEFT)"
	elif btn == "gate_settings":
		tn = "SET BUTTON (TOP RIGHT)"
	if key == "":
		return "TOUCH: %s" % tn
	return "TOUCH: %s    -    KEYBOARD: %s" % [tn, key]

func skip_tutorial() -> void:
	if tutorial_practice or (tutorial_active and tutorial_mode == "combat"):
		var td0: Dictionary = _tut2()
		td0["combat"] = true
		td0["skipped"] = true
		save["tut_done"] = true
		SaveData.save_data(save)
		tutorial_active = false
		tutorial_mode = ""
		_tut_free_demo()
		_tut_free_target()
		cancel_qte()
		ult_charge = 0.0
		if ui != null and ui.has_method("hide_tutorial_card"):
			ui.hide_tutorial_card()
		if ui != null and ui.has_method("set_tutorial"):
			ui.set_tutorial("")
		_dbg("[GATES] TUTORIAL_SKIPPED")
		_end_practice()
		return
	if tutorial_active and tutorial_mode == "hub":
		var td1: Dictionary = _tut2()
		td1["hub"] = true
		td1["done"] = true
		td1["skipped"] = true
		SaveData.save_data(save)
		tutorial_active = false
		tutorial_mode = ""
		tutorial_hub_step = -1
		if ui != null and ui.has_method("hide_tour_card"):
			ui.hide_tour_card()
		if ui != null:
			ui.toast("TOUR SKIPPED - HAPPY HUNTING", Color(1.0, 0.86, 0.45))
		_dbg("[GATES] TOUR_SKIPPED")

func _end_practice() -> void:
	var was_replay: bool = tutorial_replay
	tutorial_practice = false
	tutorial_replay = false
	tutorial_active = false
	tutorial_mode = ""
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_tut_free_demo()
	_tut_free_target()
	if ui != null and ui.has_method("hide_tutorial_card"):
		ui.hide_tutorial_card()
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial("")
	show_menu()
	var td: Dictionary = _tut2()
	if not bool(td.get("hub", false)) or was_replay:
		if tutorial_hub_step < 0 or tutorial_hub_step >= TUT_HUB.size():
			tutorial_hub_step = 0
		_start_hub_tour()
	_dbg("[GATES] PRACTICE_DONE")

func _migrate_p41() -> void:
	if typeof(save.get("tut2")) != TYPE_DICTIONARY:
		save["tut2"] = {"combat": false, "hub": false, "done": false, "skipped": false}
	var td: Dictionary = save["tut2"]
	for k in ["combat", "hub", "done", "skipped"]:
		if not td.has(k):
			td[k] = false
	for key in ["shades", "traces", "abyssal", "army_lv"]:
		var v: Variant = save.get(key, 0)
		if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT:
			save[key] = 0
	if typeof(save.get("artifacts")) != TYPE_DICTIONARY:
		save["artifacts"] = {}
	if typeof(save.get("skill_rune_rar")) != TYPE_DICTIONARY:
		save["skill_rune_rar"] = {}
	if typeof(save.get("milestones")) != TYPE_DICTIONARY:
		save["milestones"] = {}
	if typeof(save.get("hunters")) != TYPE_ARRAY:
		save["hunters"] = ["yoo_jinho"]
	if typeof(save.get("hunter_team")) != TYPE_ARRAY:
		save["hunter_team"] = ["yoo_jinho", "", ""]
	if typeof(save.get("hunter_mode", "")) != TYPE_STRING:
		save["hunter_mode"] = ""
	var pv: Variant = save.get("per", 5)
	if typeof(pv) != TYPE_FLOAT and typeof(pv) != TYPE_INT:
		pv = 5
	save["per"] = int(pv)
	var sl: Variant = save.get("shadow_leader", -1)
	if typeof(sl) != TYPE_FLOAT and typeof(sl) != TYPE_INT:
		save["shadow_leader"] = -1
	if typeof(save.get("daily_fail_pending", false)) != TYPE_BOOL:
		save["daily_fail_pending"] = false
	if typeof(save.get("daily_fail_date", "")) != TYPE_STRING:
		save["daily_fail_date"] = ""
	if typeof(save.get("gate_break_pending", false)) != TYPE_BOOL:
		save["gate_break_pending"] = false
	# 5.1: every shadow gets a name that fits its own kind and a grade
	var sh_arr: Array = save["shadows"]
	for sh_i in range(sh_arr.size()):
		if typeof(sh_arr[sh_i]) != TYPE_DICTIONARY:
			continue
		var sh_rec: Dictionary = sh_arr[sh_i]
		var sh_gate: int = clampi(int(sh_rec.get("gate", 0)), 0, GATES.size() - 1)
		if bool(sh_rec.get("named", false)) != true or str(sh_rec.get("name", "")) == "":
			sh_rec["name"] = _draw_shadow_name(sh_gate, sh_i)
			sh_rec["named"] = true
		var gv0: Variant = sh_rec.get("grade", null)
		if typeof(gv0) != TYPE_INT and typeof(gv0) != TYPE_FLOAT:
			var sh_qi: int = clampi(int(sh_rec.get("qual", 0)), 0, 3)
			sh_rec["grade"] = 2 if sh_qi >= 3 else (1 if sh_qi == 2 else 0)
		else:
			sh_rec["grade"] = clampi(int(gv0), 0, 2)
	if typeof(save.get("weapon_copies")) != TYPE_DICTIONARY:
		save["weapon_copies"] = {"dagger": 1, "longsword": 1}
	_normalize_weapon_copies()
	_ensure_hunter_team()
	_check_hunters(false)

func _start_combat_tutorial() -> void:
	tutorial_active = true
	tutorial_mode = "combat"
	# 7.6: the POINTS step needs a potion in the bag
	var pd: Dictionary = _potions_dict()
	if int(pd.get("heal", 0)) <= 0:
		pd["heal"] = 1
	tutorial_step = -1
	tutorial_ev = 0
	tutorial_t = 0.0
	wave_idx = 0
	wave_active = false
	wave_delay = 999.0
	qte_cd = 0.0
	_tut_spawn_demo()
	_tut_set_step(0)
	_dbg("[GATES] TUTORIAL_START")

func _tut_spawn_demo() -> void:
	_tut_free_demo()
	var dm: Dictionary = Models.build_hunter(Color(0.45, 0.92, 1.0), "worn")
	var root: Node3D = dm["root"]
	world.add_child(root)
	root.position = Vector3(-2.4, 0.0, 0.4)
	root.rotation.y = 0.35
	tutorial_demo = dm
	tutorial_demo["home"] = Vector3(-2.4, 0.0, 0.4)
	tutorial_demo_t = 0.0
	var ring: MeshInstance3D = Models.add_torus(world, 0.85, 1.0, Models.mat(Color(0.45, 0.88, 1.0), Color(0.4, 0.85, 1.0), 1.6, 0.35, 0.0, 0.85, true), Vector3(-2.4, 0.03, 0.4))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tutorial_demo["ring"] = ring
	var d1: Dictionary = Models.build_goblin(Color(0.3, 0.55, 0.32), Color(1.0, 0.32, 0.22))
	world.add_child(d1["root"])
	d1["root"].position = Vector3(-0.9, 0.0, -0.3)
	d1["root"].rotation.y = 1.9
	tutorial_demo["dummy1"] = d1
	var d2: Dictionary = Models.build_goblin(Color(0.3, 0.55, 0.32), Color(1.0, 0.32, 0.22))
	world.add_child(d2["root"])
	d2["root"].position = Vector3(-3.9, 0.0, -0.3)
	d2["root"].rotation.y = -1.4
	tutorial_demo["dummy2"] = d2

func _tut_free_demo() -> void:
	if tutorial_demo.is_empty():
		return
	for k in ["root", "ring"]:
		if tutorial_demo.has(k):
			var nd: Variant = tutorial_demo[k]
			if nd != null and nd is Node3D and is_instance_valid(nd):
				(nd as Node3D).queue_free()
	for k in ["dummy1", "dummy2"]:
		if tutorial_demo.has(k):
			var md: Dictionary = tutorial_demo[k]
			if md.has("root") and is_instance_valid(md["root"]):
				(md["root"] as Node3D).queue_free()
	tutorial_demo = {}

func _tut_free_target() -> void:
	if tutorial_dummy != null and is_instance_valid(tutorial_dummy):
		enemies.erase(tutorial_dummy)
		tutorial_dummy.queue_free()
	tutorial_dummy = null

func _tut_spawn_dummy(kind_name: String, hp_val: float, pos_v: Vector3, ekind: String = "brute") -> void:
	_tut_free_target()
	var e = _spawn_enemy(ekind, pos_v, false, false)
	if e == null:
		return
	tutorial_dummy = e
	e.passive = true
	e.max_hp = hp_val
	e.hp = hp_val
	e.name_str = kind_name
	if ekind != "brute" and e.model.has("root"):
		(e.model["root"] as Node3D).scale = Vector3(0.92, 0.92, 0.92)

func _tut_set_step(step: int) -> void:
	tutorial_step = step
	tutorial_ev = 0
	tutorial_t = 0.0
	tutorial_step_t = 0.0
	if step < 0 or step >= TUT_COMBAT.size():
		return
	var d: Dictionary = TUT_COMBAT[step]
	var id: String = str(d["id"])
	if id == "move":
		if player != null:
			tutorial_mark_moved = player.moved_total
	elif id == "look":
		tutorial_mark_yaw = cam_yaw
	elif id == "counter":
		_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
		qte_cd = 0.0
		cancel_qte()
	elif id == "perfect_dash":
		_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
		cancel_qte()
	elif id == "shadow_step":
		if tutorial_dummy == null or not is_instance_valid(tutorial_dummy) or not tutorial_dummy.alive:
			_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
		shadow_step_t = 6.0
		shadow_step_enemy = tutorial_dummy
		cancel_qte()
	elif id == "skill":
		stamina = stamina_max()
		mana = mana_max()
		if tutorial_dummy == null or not is_instance_valid(tutorial_dummy) or not tutorial_dummy.alive:
			_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
	elif id == "swap":
		swap_cd = 0.0
	elif id == "break":
		if tutorial_dummy == null or not is_instance_valid(tutorial_dummy) or not tutorial_dummy.alive:
			_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
		tutorial_dummy.brk_max = 40.0
		tutorial_dummy.brk_val = 0.0
		tutorial_dummy.broken_t = 0.0
		cancel_qte()
	elif id == "bars":
		stamina = stamina_max()
		mana = mana_max()
	elif id == "ult":
		ult_charge = ULT_MAX
		ult_ready_marked = false
		if tutorial_dummy == null or not is_instance_valid(tutorial_dummy) or not tutorial_dummy.alive:
			_tut_spawn_dummy("Training Brute", 999999.0, Vector3(2.6, 0.0, 1.2), "brute")
	elif id == "arise":
		_tut_free_target()
		cancel_qte()
		temp_queue.clear()
		_tut_spawn_dummy("Training Goblin", 70.0, Vector3(2.6, 0.0, 1.2), "melee")
	if step > 0 and world != null and player != null and is_instance_valid(player):
		# 3.9: step-complete ring, star flash and a small nudge
		Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), 2.2, 0.4)
		Fx.star_flash(world, player.global_position + Vector3(0.0, 1.5, 0.0), Color(1.0, 0.9, 0.6), 0.7, 0.26)
		cam_shake = max(cam_shake, 0.2)
	if ui != null and ui.has_method("set_tutorial_card"):
		ui.set_tutorial_card(str(d["title"]), str(d["text"]), _tut_key_hint(d), step + 1, TUT_COMBAT.size())
	if audio != null:
		audio.play("quest", 1.35, 0.5)
	_tut_speak("%s. %s" % [str(d["title"]), str(d["text"])])
	_dbg("[GATES] TUTORIAL %d %s" % [step, id])

func _tut_event(ev: String) -> void:
	if not tutorial_active or tutorial_mode != "combat":
		return
	if tutorial_step < 0 or tutorial_step >= TUT_COMBAT.size():
		return
	var id: String = str((TUT_COMBAT[tutorial_step] as Dictionary)["id"])
	if ev == id:
		tutorial_ev += 1
		if tutorial_practice:
			_dbg("[GATES] TUT_EVENT %s" % ev)

func _tut_advance() -> void:
	if tutorial_step >= TUT_COMBAT.size() - 1:
		_tut_combat_finish()
		return
	_tut_set_step(tutorial_step + 1)

func _tut_combat_finish() -> void:
	var td: Dictionary = _tut2()
	td["combat"] = true
	save["tut_done"] = true
	SaveData.save_data(save)
	_tut_free_demo()
	_tut_free_target()
	cancel_qte()
	ult_charge = 0.0
	arise_pending = false
	if ui != null and ui.has_method("hide_tutorial_card"):
		ui.hide_tutorial_card()
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial("")
	if ui != null:
		ui.toast("PRACTICE COMPLETE - THE GATE IS YOURS", Color(1.0, 0.86, 0.45))
	if audio != null:
		audio.play("clear", 1.0, 0.7)
	_dbg("[GATES] TUTORIAL_DONE")
	if tutorial_practice:
		_end_practice()
	else:
		tutorial_active = false
		tutorial_mode = ""
		tutorial_step = TUT_COMBAT.size()
		tutorial_replay = false
		wave_idx = 0
		wave_active = false
		wave_delay = 1.0

func _start_hub_tour() -> void:
	if test_mode:
		return
	tutorial_active = true
	tutorial_mode = "hub"
	if tutorial_hub_step < 0 or tutorial_hub_step >= TUT_HUB.size():
		tutorial_hub_step = 0
	_show_hub_tour_step()

func _show_hub_tour_step() -> void:
	if tutorial_hub_step < 0 or tutorial_hub_step >= TUT_HUB.size():
		_finish_hub_tour()
		return
	var d: Dictionary = TUT_HUB[tutorial_hub_step]
	if ui != null and ui.has_method("set_tour_card"):
		ui.set_tour_card(str(d["text"]), str(d["btn"]), tutorial_hub_step + 1, TUT_HUB.size())
	_tut_speak(str(d["text"]))
	_dbg("[GATES] TOUR %d %s" % [tutorial_hub_step, str(d["panel"])])

func tut_hub_advance() -> void:
	if not tutorial_active or tutorial_mode != "hub":
		return
	tutorial_hub_step += 1
	if tutorial_hub_step >= TUT_HUB.size():
		_finish_hub_tour()
	else:
		_show_hub_tour_step()

func tut_hub_open(panel_name: String) -> void:
	if not tutorial_active or tutorial_mode != "hub":
		return
	if tutorial_hub_step < 0 or tutorial_hub_step >= TUT_HUB.size():
		return
	var d: Dictionary = TUT_HUB[tutorial_hub_step]
	if str(d.get("panel", "")) == "auto":
		return
	if panel_name != str(d["panel"]):
		return
	if panel_name == "tutorial":
		# the TUTORIAL button itself starts the practice dungeon and advances the tour
		return
	tut_hub_advance()

func tut_note(ev: String) -> void:
	_tut_event(ev)

func _finish_hub_tour() -> void:
	tutorial_active = false
	tutorial_mode = ""
	tutorial_hub_step = -1
	var td: Dictionary = _tut2()
	td["hub"] = true
	td["done"] = true
	SaveData.save_data(save)
	if ui != null and ui.has_method("hide_tour_card"):
		ui.hide_tour_card()
	if ui != null:
		ui.toast("HUB TOUR COMPLETE - HAPPY HUNTING", Color(1.0, 0.86, 0.45))
	if audio != null:
		audio.play("clear", 1.0, 0.7)
	_dbg("[GATES] TOUR_DONE")

func tutorial_highlight() -> String:
	if not tutorial_active:
		return ""
	if tutorial_mode == "combat" and tutorial_step >= 0 and tutorial_step < TUT_COMBAT.size():
		return str((TUT_COMBAT[tutorial_step] as Dictionary).get("btn", ""))
	if tutorial_mode == "hub" and tutorial_hub_step >= 0 and tutorial_hub_step < TUT_HUB.size():
		return "hub:" + str((TUT_HUB[tutorial_hub_step] as Dictionary).get("btn", ""))
	return ""

func _show_tutorial() -> void:
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial(tutorial_text(tutorial_step))
	bump_event("tutorial_step")
	_dbg("[GATES] TUTORIAL %d" % tutorial_step)

func _tutorial_update(delta: float) -> void:
	if not tutorial_active:
		return
	if tutorial_mode != "combat" or state != "gate":
		return
	tutorial_t += delta
	if tutorial_step < 0 or tutorial_step >= TUT_COMBAT.size():
		return
	var d: Dictionary = TUT_COMBAT[tutorial_step]
	var id: String = str(d["id"])
	if d.has("auto"):
		if tutorial_t >= float(d["auto"]):
			_tut_advance()
		return
	if id == "move":
		if player != null and player.moved_total - tutorial_mark_moved > 3.0:
			_tut_advance()
	elif id == "look":
		if absf(angle_difference(cam_yaw, tutorial_mark_yaw)) > 0.35:
			_tut_advance()
	elif id == "attack":
		if tutorial_ev >= 3:
			_tut_advance()
	elif id == "dodge":
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "perfect_dash":
		tutorial_step_t += delta
		if tutorial_step_t >= 1.4 and tutorial_dummy != null and is_instance_valid(tutorial_dummy) and tutorial_dummy.alive:
			tutorial_step_t = 0.0
			notify_enemy_windup(tutorial_dummy, 1.2)
			Fx.ring_pulse(world, tutorial_dummy.global_position, Color(1.0, 0.45, 0.35), 2.4, 0.4)
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "shadow_step":
		tutorial_step_t += delta
		if shadow_step_t <= 0.0 and tutorial_step_t >= 0.8 and tutorial_dummy != null and is_instance_valid(tutorial_dummy) and tutorial_dummy.alive:
			shadow_step_t = 6.0
			shadow_step_enemy = tutorial_dummy
		if tutorial_ev >= 1:
			cancel_qte()
			_tut_advance()
	elif id == "skill":
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "swap":
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "counter":
		if tutorial_ev >= 1:
			cancel_qte()
			_tut_advance()
		elif tutorial_t > 1.5 and not qte_active:
			if tutorial_dummy != null and is_instance_valid(tutorial_dummy) and tutorial_dummy.alive:
				qte_cd = 0.0
				open_counter(tutorial_dummy, 4.0, "heavy")
				Fx.ring_pulse(world, tutorial_dummy.global_position, Color(1.0, 0.45, 0.35), 2.6, 0.45)
				tutorial_t = 0.8
	elif id == "break":
		if tutorial_ev >= 1:
			cancel_qte()
			_tut_advance()
	elif id == "ult":
		if tutorial_ev >= 1 and not ult_seq_active:
			_tut_advance()
		elif tutorial_ev == 0 and ult_charge < ULT_MAX and not ult_seq_active:
			ult_charge = ULT_MAX
	elif id == "potion" or id == "shop" or id == "inventory" or id == "gate_settings":
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "arise":
		if tutorial_ev >= 1:
			_tut_advance()
	elif id == "done":
		if tutorial_t > 3.0:
			_tut_combat_finish()

func _update_tutorial_demo(delta: float) -> void:
	if tutorial_demo.is_empty():
		return
	var root: Node3D = tutorial_demo.get("root", null)
	if root == null or not is_instance_valid(root):
		return
	tutorial_demo_t += delta
	var tt: float = tutorial_demo_t
	var home: Vector3 = tutorial_demo.get("home", Vector3(-2.4, 0.0, 0.4))
	var id: String = ""
	if tutorial_active and tutorial_mode == "combat" and tutorial_step >= 0 and tutorial_step < TUT_COMBAT.size():
		id = str((TUT_COMBAT[tutorial_step] as Dictionary)["id"])
	if id == "move":
		var ang: float = tt * 1.4
		var px: float = home.x + cos(ang) * 1.35
		var pz: float = home.z + sin(ang) * 0.7
		root.position = Vector3(px, 0.0, pz)
		root.rotation.y = atan2(-sin(ang) * 1.35, cos(ang) * 0.7)
		Anim.locomotion(tutorial_demo, tt * 2.2, 0.85, 0.0)
	elif id == "look":
		root.position = home
		root.rotation.y = 0.35 + sin(tt * 1.3) * 0.9
		Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "attack":
		root.position = home
		root.rotation.y = 0.55
		var cyc: float = fposmod(tt, 1.35)
		if cyc < 1.08:
			var p2: float = clamp(cyc / 0.36, 0.0, 1.0)
			Anim.strike(tutorial_demo, p2, int(cyc / 0.36) % 3)
		else:
			Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "dodge":
		root.rotation.y = 0.2
		var cyc2: float = fposmod(tt, 1.5)
		if cyc2 < 0.5:
			var dp: float = clamp(cyc2 / 0.5, 0.0, 1.0)
			Anim.roll(tutorial_demo, dp)
			root.position = home + Vector3(sin(dp * PI) * 1.3, 0.0, 0.0)
		else:
			root.position = home
			Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "skill":
		root.position = home
		root.rotation.y = 0.5
		var cyc3: float = fposmod(tt, 1.8)
		if cyc3 < 0.55:
			Anim.gesture(tutorial_demo, "reach", cyc3)
		else:
			Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "counter":
		root.position = home
		root.rotation.y = 0.6
		var cyc4: float = fposmod(tt, 2.0)
		if cyc4 < 0.45:
			Anim.gesture(tutorial_demo, "guard", cyc4)
		elif cyc4 < 0.75:
			Anim.strike(tutorial_demo, (cyc4 - 0.45) / 0.3, 1)
		else:
			Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "perfect_dash":
		root.position = home
		root.rotation.y = 0.5
		var cyc5: float = fposmod(tt, 2.4)
		if cyc5 < 0.45:
			Anim.roll(tutorial_demo, cyc5 / 0.45)
		else:
			Anim.locomotion(tutorial_demo, tt, 0.0, 0.0)
	elif id == "shadow_step":
		root.position = home + Vector3(sin(tt * 2.0) * 0.6, 0.0, 0.0)
		Anim.strike(tutorial_demo, fposmod(tt, 1.0), 0)
	elif id == "swap":
		root.position = home
		root.rotation.y = 0.4 + sin(tt * 1.8) * 0.4
		Anim.strike(tutorial_demo, fposmod(tt, 0.9), 0)
	elif id == "break" or id == "rune":
		root.position = home
		Anim.gesture(tutorial_demo, "cheer", tt)
	elif id == "ult":
		root.position = home
		root.rotation.y = 0.5
		Anim.gesture(tutorial_demo, "raise", tt)
	elif id == "arise":
		root.position = home
		root.rotation.y = 0.5
		Anim.gesture(tutorial_demo, "point", tt)
	else:
		root.position = home
		Anim.gesture(tutorial_demo, "cheer", tt)

func rank_points() -> int:
	# 3.7: levels, gate clears, tower floors and NG+ carry the ladder; story is a token
	# (capped at 20 pts, below the first 60-pt step), so watching story never ranks you up.
	var lv: int = int(save["level"])
	var clears: int = 0
	for c in save["clears"]:
		clears += int(c)
	var story_pts: int = mini(story_read_count(), 20)
	var pts: int = lv * 4 + clears * 8 + story_pts + int(save.get("tower_best", 0)) * 3 + ng_plus() * 60
	return pts

func rank_points_needed(r: String) -> int:
	var i: int = rank_index(r)
	if i < 0 or i >= RANK_THRESHOLDS.size():
		return 0
	return int(RANK_THRESHOLDS[i])

func rank_letter() -> String:
	# 3.7: steep manhwa ladder E -> D -> C -> B -> A -> S -> SS -> SSS -> National Level Hunter
	# -> The Sealed (the capsule) -> Shadow Monarch. Each rank needs far more than the last;
	# Shadow Monarch needs the whole story AND the full SEALED score, never story alone.
	var pts: int = rank_points()
	var out: String = "E"
	for i in range(RANK_THRESHOLDS.size()):
		if i >= RANKS.size() - 1:
			break
		if pts >= int(RANK_THRESHOLDS[i]):
			out = str(RANKS[i])
	if pts >= int(RANK_THRESHOLDS[RANKS.size() - 1]) and story_read_count() >= STORY_CAMPAIGN.size():
		out = "MONARCH"
	return out

func rank_display(r: String = "") -> String:
	var k: String = r if r != "" else rank_letter()
	return str(RANK_LABELS.get(k, k))

func rank_next_text() -> String:
	var cur: String = rank_letter()
	var i: int = rank_index(cur)
	if i >= RANKS.size() - 1:
		return "Shadow Monarch - max rank"
	var nxt: String = str(RANKS[i + 1])
	var pts: int = rank_points()
	if nxt == "MONARCH":
		return "Shadow Monarch: finish all %d chapters AND reach %d pts (%d / %d)" % [STORY_CAMPAIGN.size(), rank_points_needed(nxt), pts, rank_points_needed(nxt)]
	if nxt == "SEALED":
		return "Next: The Sealed  (%d / %d pts)" % [pts, rank_points_needed(nxt)]
	return "Next: %s rank  (%d / %d pts)" % [rank_display(nxt), pts, rank_points_needed(nxt)]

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

func weapon_tier_unlocked() -> int:
	# manhwa order: 0 Worn Dagger, 1 Kasaka's Venom Fang (ch 16), 2 Knight Killer (ch 43),
	# 3 Baruka's Dagger (ch 55) / Demon King's Daggers (ch 87), 4 Kamish's Wrath (ch 153)
	var t: int = 0
	for i in range(WEAPON_STORY_REQ.size()):
		var req: int = int(WEAPON_STORY_REQ[i])
		if req <= 0 or story_chapter_read(req):
			t = i
	return t

func weapon_name_for(rarity: int) -> String:
	var r: int = clamp(rarity, 0, 4)
	if r == 3 and story_chapter_read(DEMON_DAGGERS_CH):
		return "Demon King's Daggers"
	return str(WEAPON_NAMES[r])

# ---------------- 4.0: weapon loadout, elements, runes ----------------

func weapon_loadout() -> Array:
	var lo: Variant = save.get("loadout", ["dagger", "longsword"])
	if typeof(lo) != TYPE_ARRAY or (lo as Array).size() < 2:
		return ["dagger", "longsword"]
	return (lo as Array)

func weapon_idx() -> int:
	return clampi(int(save.get("weapon_idx", 0)), 0, weapon_loadout().size() - 1)

func weapon_class() -> String:
	var hd: Dictionary = hunter_mode_def()
	if not hd.is_empty():
		return str(hd.get("wclass", "dagger"))
	return str(weapon_loadout()[weapon_idx()])

func weapon_element() -> String:
	var hd: Dictionary = hunter_mode_def()
	if not hd.is_empty():
		return str(hd.get("el", "none"))
	return str(Combat.weapon(weapon_class())["element"])

func weapon_swap_text() -> String:
	var lo: Array = weapon_loadout()
	var a: Dictionary = Combat.weapon(str(lo[0]))
	var b: Dictionary = Combat.weapon(str(lo[1]))
	return "%s [%s]  /  %s [%s]" % [str(a["name"]), Combat.element_name(str(a["element"])), str(b["name"]), Combat.element_name(str(b["element"]))]

func cycle_weapon_slot(slot_i: int) -> void:
	var lo: Array = weapon_loadout().duplicate()
	if slot_i < 0 or slot_i >= lo.size():
		return
	# 4.0 Part 2: only weapons the player actually owns; copies count (2 copies for both W1 and W2)
	var opts: Array = []
	for cls in Combat.WEAPON_IDS:
		if weapon_slot_available(slot_i, str(cls)):
			opts.append(str(cls))
	if opts.is_empty():
		return
	var cur: int = opts.find(str(lo[slot_i]))
	lo[slot_i] = str(opts[(cur + 1) % opts.size()])
	if str(lo[0]) == str(lo[1]) and weapon_owned_count(str(lo[0])) < 2:
		return
	save["loadout"] = lo
	save["weapon_idx"] = 0
	SaveData.save_data(save)
	if player != null and is_instance_valid(player):
		apply_player_weapon_visual()
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] LOADOUT %s %s" % [str(lo[0]), str(lo[1])])

func set_weapon_slot(slot_i: int, cls: String) -> void:
	var lo: Array = weapon_loadout().duplicate()
	if slot_i < 0 or slot_i >= lo.size():
		return
	if not Combat.WEAPON_IDS.has(cls):
		return
	if not weapon_slot_available(slot_i, cls):
		return
	lo[slot_i] = cls
	if str(lo[0]) == str(lo[1]) and weapon_owned_count(cls) < 2:
		if ui != null:
			ui.toast("NEEDS TWO COPIES TO EQUIP THE SAME WEAPON TWICE", Color(1.0, 0.8, 0.5))
		return
	save["loadout"] = lo
	save["weapon_idx"] = 0
	SaveData.save_data(save)
	if player != null and is_instance_valid(player):
		apply_player_weapon_visual()
	_dbg("[GATES] LOADOUT %s %s" % [str(lo[0]), str(lo[1])])

func weapon_option_text(cls: String) -> String:
	var wd: Dictionary = Combat.weapon(cls)
	return "%s  -  %s  -  owned x%d" % [str(wd["name"]), Combat.element_name(str(wd["element"])), weapon_owned_count(cls)]

func swap_weapon() -> bool:
	if state != "gate" or player == null or not is_instance_valid(player) or not player.alive or ult_seq_active:
		return false
	if not hunter_mode_def().is_empty():
		if ui != null:
			ui.toast("HUNTER MODE: %s - SWAP OFF" % str(hunter_mode_def().get("name", "")).to_upper(), Color(0.85, 0.95, 1.0))
		return false
	var lo: Array = weapon_loadout()
	var wi: int = weapon_idx()
	var combo_live: bool = player.combo_t > 0.0 and player.combo > 0
	save["weapon_idx"] = (wi + 1) % lo.size()
	apply_player_weapon_visual()
	player.combo = 0
	player.combo_t = 0.0
	player.attack_cd = 0.14
	var newcls: String = weapon_class()
	if combo_live and swap_cd <= 0.0:
		swap_cd = 6.0
		_weapon_skill(newcls)
	else:
		if ui != null:
			ui.toast("SWAP: %s" % str(Combat.weapon(newcls)["name"]).to_upper(), Combat.element_color(weapon_element()))
		if audio != null:
			audio.play("dash", 1.2, 0.5)
	_tut_event("swap")
	_dbg("[GATES] SWAP %s" % newcls)
	return true

func _weapon_skill(wcls: String) -> void:
	if player == null or not is_instance_valid(player) or not player.alive:
		return
	var wdef: Dictionary = Combat.weapon(wcls)
	var el: String = str(wdef["element"])
	var col: Color = Combat.element_color(el)
	var power: float = float(derived_stats()["power"])
	var dmg: float = player.atk * float(wdef["mult"]) * 2.1 * power
	var dir: Vector3 = player.facing()
	var from: Vector3 = player.global_position
	if wcls == "spear":
		for e in enemies:
			if not is_instance_valid(e) or not e.alive:
				continue
			var rel: Vector3 = e.global_position - from
			rel.y = 0.0
			var along: float = rel.dot(dir)
			var perp: float = (rel - dir * along).length()
			if along > -0.6 and along < 7.2 and perp < 1.5:
				damage_enemy(e, dmg, true, from, "player", true, el)
				e.knock += dir * 8.0
		Fx.blade_trail(world, from + Vector3(0, 1.1, 0), from + dir * 7.0 + Vector3(0, 1.1, 0), col, 0.5, 0.28)
		Fx.wind_lines(world, from + dir * 1.2, dir, col, 0.26, 7)
		Fx.ring_pulse(world, from + dir * 4.5, col, 2.6, 0.3)
	elif wcls == "scythe":
		var r_s: float = 5.0
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				if e.global_position.distance_to(from) <= r_s:
					damage_enemy(e, dmg, false, from, "player", true, el)
					e.apply_slow(1.6)
		Fx.ring_pulse(world, from, col, r_s, 0.4)
		Fx.slash_arc(world, from + Vector3(0, 1.0, 0), dir, col, r_s, 320.0, 0.3, 0.1)
		Fx.ground_crack(world, from, col, 3.0, 0.5)
	elif wcls == "dual":
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				if e.global_position.distance_to(from) <= 3.8:
					damage_enemy(e, dmg * 0.75, true, from, "player", true, el)
					e.apply_burn(2.6, player.atk * 0.25)
		var side: Vector3 = Vector3(dir.z, 0.0, -dir.x)
		Fx.blade_trail(world, from - side * 2.2 + dir * 0.4, from + side * 2.2 + dir * 1.6, col, 0.55, 0.24)
		Fx.blade_trail(world, from + side * 2.2 + dir * 0.4, from - side * 2.2 + dir * 1.6, Color(1.0, 0.85, 0.5), 0.55, 0.24)
		Fx.slash_arc(world, from + dir * 0.6, dir, col, 3.6, 170.0, 0.24, -0.3)
		Fx.slash_arc(world, from + dir * 0.6, dir, Color(1.0, 0.85, 0.5), 3.6, 170.0, 0.24, 0.5)
	elif wcls == "longsword":
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var to: Vector3 = e.global_position - from
				to.y = 0.0
				if to.length() <= 4.6 and (to.length() < 0.1 or to.normalized().dot(dir) > -0.35):
					damage_enemy(e, dmg, true, from, "player", true, el)
					e.apply_stun(0.5)
		Fx.slash_arc(world, from + dir * 0.7, dir, col, 4.6, 200.0, 0.28, 0.15)
		Fx.shockwave(world, from + dir * 2.4, col, 3.6, 0.4)
		Fx.star_flash(world, from + dir * 2.6 + Vector3(0, 1.2, 0), col, 0.9, 0.24)
	else:
		var back: Vector3 = from + dir * 2.4
		if Vector2(back.x, back.z).length() < 13.0:
			player.global_position = Vector3(back.x, 0.0, back.z)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				if e.global_position.distance_to(from + dir * 2.0) <= 3.2:
					damage_enemy(e, dmg * 1.25, true, from, "player", true, el)
		Fx.afterimage(world, from, player.rotation.y, col, 0.34)
		Fx.blade_trail(world, from, from + dir * 2.4, col, 0.5, 0.2)
		Fx.impact_star(world, from + dir * 2.4 + Vector3(0, 1.1, 0), col, 1.0, 0.2)
	punch_fov(1.4)
	cam_shake = max(cam_shake, 0.5)
	hitstop(0.06)
	if ui != null:
		ui.toast(str(wdef["skill"]), col)
	if audio != null:
		audio.play("slam" if wcls == "scythe" else "crit", 1.1, 0.7)
	bump_event("weapon_skill")
	_dbg("[GATES] WEAPON_SKILL %s" % wcls)

func cur_skill_rune(sid: String) -> Dictionary:
	var arr: Array = Combat.runes_for(sid)
	var sr: Variant = save.get("skill_runes", {})
	var i: int = 0
	if typeof(sr) == TYPE_DICTIONARY:
		i = int((sr as Dictionary).get(sid, 0))
	i = clampi(i, 0, arr.size() - 1)
	return arr[i]

func cur_rune_rarity(id: String) -> int:
	var arr: Array = Combat.runes_for(id)
	var sr: Variant = save.get("skill_runes", {})
	var i: int = 0
	if typeof(sr) == TYPE_DICTIONARY:
		i = int((sr as Dictionary).get(id, 0))
	i = clampi(i, 0, arr.size() - 1)
	var rr: int = 0
	var rar: Variant = save.get("skill_rune_rar", {})
	if typeof(rar) == TYPE_DICTIONARY:
		rr = int((rar as Dictionary).get(id, 0))
	return Combat.rune_rarity(i, rr)

func rune_power_mult(id: String) -> float:
	return Combat.rune_rarity_mult(cur_rune_rarity(id))

func ascend_rune_cost(id: String) -> int:
	return 1 + cur_rune_rarity(id)

func ascend_rune(id: String) -> bool:
	if not SKILL_INFO.has(id):
		return false
	var r: int = cur_rune_rarity(id)
	if r >= 3:
		if ui != null:
			ui.toast("RUNE TRANSCENDENT (MAX)", Color(1.0, 0.86, 0.45))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var cost: int = ascend_rune_cost(id)
	if int(save.get("traces", 0)) < cost:
		if ui != null:
			ui.toast("Need %d Traces to ascend this rune" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["traces"] = int(save.get("traces", 0)) - cost
	if typeof(save.get("skill_rune_rar")) != TYPE_DICTIONARY:
		save["skill_rune_rar"] = {}
	var rrd: Dictionary = save["skill_rune_rar"]
	rrd[id] = r + 1
	save["skill_rune_rar"] = rrd
	bump_event("ascend_rune")
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("%s rune ascended: %s" % [str(SKILL_INFO[id]["name"]), str(Combat.RUNE_RAR_NAMES[r + 1])], Combat.rune_rarity_color(r + 1))
		ui.banner("RUNE ASCENDED - %s" % str(SKILL_INFO[id]["name"]).to_upper(), Combat.rune_rarity_color(r + 1), 1.6)
		ui.refresh_menu()
		ui.refresh_panels()
	_dbg("[GATES] RUNE_ASCEND %s %s" % [id, str(Combat.RUNE_RAR_NAMES[r + 1])])
	return true

func skill_element(id: String) -> String:
	return str(cur_skill_rune(id).get("el", "none"))

func skill_rune_fx(id: String) -> String:
	return str(cur_skill_rune(id).get("fx", ""))

func skill_rune_text(id: String) -> String:
	var r: Dictionary = cur_skill_rune(id)
	var rar: int = cur_rune_rarity(id)
	return "%s [%s %s x%.2f]" % [str(r["name"]), Combat.element_name(str(r["el"])), str(Combat.RUNE_RAR_NAMES[rar]), Combat.rune_rarity_mult(rar)]

func cycle_skill_rune(id: String) -> void:
	var arr: Array = Combat.runes_for(id)
	var sr: Dictionary = {}
	if typeof(save.get("skill_runes")) == TYPE_DICTIONARY:
		sr = save["skill_runes"]
	var i: int = (int(sr.get(id, 0)) + 1) % arr.size()
	sr[id] = i
	save["skill_runes"] = sr
	SaveData.save_data(save)
	var r: Dictionary = arr[i]
	if ui != null:
		ui.toast("RUNE: %s" % str(r["name"]), Combat.element_color(str(r["el"])))
	_dbg("[GATES] RUNE %s %s" % [id, str(r["name"])])

func set_skill_rune(id: String, idx: int) -> void:
	var arr: Array = Combat.runes_for(id)
	if arr.is_empty():
		return
	var i: int = ((idx % arr.size()) + arr.size()) % arr.size()
	var sr: Dictionary = {}
	if typeof(save.get("skill_runes")) == TYPE_DICTIONARY:
		sr = save["skill_runes"]
	sr[id] = i
	save["skill_runes"] = sr
	SaveData.save_data(save)
	var r: Dictionary = arr[i]
	if ui != null:
		ui.toast("RUNE: %s" % str(r["name"]), Combat.element_color(str(r["el"])))
	_dbg("[GATES] RUNE %s %s" % [id, str(r["name"])])

func skill_rune_option_text(id: String, i: int) -> String:
	var arr: Array = Combat.runes_for(id)
	if i < 0 or i >= arr.size():
		return ""
	var r: Dictionary = arr[i]
	var rar: int = cur_rune_rarity(id)
	return "%s  -  %s  -  %s x%.2f" % [str(r["name"]), Combat.element_name(str(r["el"])), str(Combat.RUNE_RAR_NAMES[rar]), Combat.rune_rarity_mult(rar)]

func dmg_element_for(source: String) -> String:
	if source == "skill":
		if cur_skill_id != "":
			return skill_element(cur_skill_id)
		return "none"
	if source == "player":
		return weapon_element()
	if source == "burn":
		return "fire"
	if source == "shadow":
		return "dark"
	return "light"

func apply_rune_fx(e, from_pos: Vector3) -> void:
	if cur_skill_id == "":
		return
	var rfx: String = skill_rune_fx(cur_skill_id)
	if rfx == "" or rfx == "heal" or rfx == "crit" or rfx == "speed" or rfx == "shield" or rfx == "multi":
		return
	var base_dmg: float = player.atk if player != null else 20.0
	if rfx == "burn":
		e.apply_burn(3.0, base_dmg * 0.2)
	elif rfx == "chill":
		e.apply_slow(2.4)
	elif rfx == "fear":
		e.apply_fear(2.6)
	elif rfx == "stun":
		if rng.randf() < 0.35:
			e.apply_stun(0.7)
	elif rfx == "air":
		if not e.boss and rng.randf() < 0.3:
			e.apply_air(1.1)
	elif rfx == "knockdown":
		if rng.randf() < 0.25:
			e.apply_knockdown(1.3)
	elif rfx == "knock":
		var dirn: Vector3 = e.global_position - from_pos
		dirn.y = 0.0
		if dirn.length() > 0.05:
			e.knock += dirn.normalized() * (3.0 if e.boss else 9.0)

func weapon_visual_kind() -> String:
	var gear: Variant = save.get("gear", {})
	if typeof(gear) != TYPE_DICTIONARY:
		return "worn"
	var it: Variant = (gear as Dictionary).get("weapon", {})
	if typeof(it) != TYPE_DICTIONARY or (it as Dictionary).is_empty():
		return "worn"
	var nm: String = str((it as Dictionary).get("name", "")).to_lower()
	if nm.find("kamish") >= 0:
		return "kamish"
	if nm.find("demon") >= 0:
		return "demon"
	if nm.find("baruka") >= 0:
		return "baruka"
	if nm.find("knight") >= 0:
		return "knight"
	if nm.find("kasaka") >= 0:
		return "kasaka"
	return "worn"

func apply_player_weapon_visual() -> void:
	var kind: String = weapon_visual_kind()
	var wcls: String = weapon_class()
	if player != null and is_instance_valid(player) and not player.model.is_empty() and player.model.has("weapon"):
		var wk: Node3D = player.model["weapon"]
		var mats: Array = player.model["mats"]
		if mats.size() >= 5 and wk != null and is_instance_valid(wk):
			if wcls == "dagger":
				Models.build_weapon_visual(wk, kind, mats[4], player.model["glow"], mats[2], mats[1])
			else:
				Models.build_weapon_class(wk, wcls, mats[4], player.model["glow"], mats[2], mats[1])
			# 4.0 Part 2: dual blades - one blade in each hand
			var off: Variant = player.model.get("off_weapon", null)
			if off != null and typeof(off) == TYPE_OBJECT and is_instance_valid(off):
				(off as Node3D).queue_free()
			player.model.erase("off_weapon")
			if wcls == "dual" and player.model.has("arm_l") and player.model["arm_l"] != null:
				var offn: Node3D = Node3D.new()
				offn.position = Vector3(0, -0.5, 0.05)
				(player.model["arm_l"] as Node3D).add_child(offn)
				Models.build_dual_offhand(offn, mats[4], player.model["glow"], mats[2], mats[1])
				player.model["off_weapon"] = offn
		_apply_hunter_look()
	if fp_model.has("root") and is_instance_valid(fp_model["root"]):
		(fp_model["root"] as Node3D).queue_free()
	fp_model = Models.build_fp_blade(Combat.element_color(weapon_element()))
	camera.add_child(fp_model["root"])
	(fp_model["root"] as Node3D).visible = false
	apply_camera_mode()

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
	if slot == "weapon":
		# 3.5: weapons unlock in manhwa story order - never drop a blade Jinwoo has not found yet
		rarity = min(rarity, weapon_tier_unlocked())
	var names: Array = []
	if slot == "weapon":
		names = WEAPON_NAMES.duplicate()
	elif slot == "armor":
		names = ["Leather Armor", "Chainmail Armor", "Plate Armor", "Knight's Armor", "Shadow Monarch's Armor"]
	else:
		names = ["Copper Ring", "Demon Monarch's Ring", "Demon Monarch's Earrings", "Demon Monarch's Necklace", "Orb of Avarice"]
	var lvl: float = float(save["level"])
	var item_name_v: String = weapon_name_for(rarity) if slot == "weapon" else str(names[rarity])
	var item: Dictionary = {"slot": slot, "rarity": rarity, "name": item_name_v, "atk": 0.0, "def": 0.0, "hp": 0.0, "crit": 0.0}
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
	_collect_weapon_item(item)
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
	_collect_weapon_item(item)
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
		_dbg("[GATES] LOOT %s %s" % [slot, str(item["name"])])
	else:
		_inv_add(item)
		if ui != null:
			ui.toast("Stored: %s" % str(item["name"]), rarity_color(int(item["rarity"])))
	apply_player_stats(false)
	if player != null and is_instance_valid(player) and state == "gate":
		apply_player_weapon_visual()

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
	if player != null and is_instance_valid(player) and state == "gate":
		apply_player_weapon_visual()
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Equipped %s" % str(item["name"]), rarity_color(int(item["rarity"])))
		ui.refresh_menu()
	_dbg("[GATES] EQUIP %s %s" % [slot, str(item["name"])])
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
	_dbg("[GATES] FORGE %s +%d" % [str(it.get("name", "?")), int(it["plus"])])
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
	_dbg("[GATES] SELL %s +%d" % [str(item["name"]), sold])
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
	_dbg("[GATES] SELL_COMMONS %d %d" % [n, total])
	return total

func _spawn_pickup(kind: String, value: int, gear_item: Dictionary, pos: Vector3) -> void:
	var pk = PickupScript.new()
	world.add_child(pk)
	pk.setup(self, kind, value, gear_item, pos)
	pickups.append(pk)

func collect_pickup(pk) -> void:
	if state != "gate" or pk == null:
		return
	if pk.kind == "heartstone":
		# 7.1: collected into the inventory, never auto-used on pickup
		add_item("heartstone", 1)
		class_quest_heartstone_picked = true
		SaveData.save_data(save)
		if ui != null:
			ui.toast("HEARTSTONE -> INVENTORY  (TAP IT THERE TO USE)", Color(1.0, 0.6, 0.5))
			ui.show_system_message("[HEARTSTONE ACQUIRED. IT IS IN YOUR INVENTORY. USING IT ENDS THE TRIAL AND FORFEITS THE JOB.]", 2.6, true)
		if audio != null:
			audio.play("pickup", 0.95, 0.55)
		_dbg("[GATES] CLASS_HEARTSTONE_PICKED %d" % item_count("heartstone"))
		return
	if pk.kind == "potion":
		var pkey: String = str(pk.gear_item.get("potion", "heal"))
		var pd_pk: Dictionary = _potions_dict()
		pd_pk[pkey] = int(pd_pk.get(pkey, 0)) + 1
		SaveData.save_data(save)
		if ui != null:
			ui.toast("%s +1  (x%d)" % [potion_display_name(pkey), int(pd_pk[pkey])], potion_color(pkey))
		if audio != null:
			audio.play("pickup", 1.15, 0.55)
		_dbg("[GATES] POTION_DROP %s" % pkey)
		return
	if pk.kind == "xp":
		# 7.0: in the job change quest there is no status healing on level up (add_xp skips it)
		add_xp(int(pk.value))
		bump_event("xp")
		if audio != null:
			audio.play("pickup", 1.1, 0.5)
	elif pk.kind == "gold":
		save["gold"] = int(save["gold"]) + int(pk.value)
		save["total_gold_earned"] = int(save["total_gold_earned"]) + int(pk.value)
		run_gold += int(pk.value)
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

# 6.9: the job change survival spawns on a clock that never waits for the room to empty.
# 7.0: THE JOB CHANGE QUEST - start, window, the cathedral phases, the trial, the result.
func _class_quest_start() -> void:
	class_quest_phase = "window"
	class_quest_phase_t = 0.0
	class_quest_intro_line = -1
	class_quest_intro_t = 0.0
	class_quest_time = 0.0
	gate_timer_t = 0.0
	class_quest_done = false
	_class_cathedral_show("corridor")
	_dbg("[GATES] CLASS_QUEST_START expected=%.1f" % class_quest_expected_time())
	if ui != null:
		ui.banner("JOB CHANGE QUEST", Color(0.75, 0.6, 1.0), 2.0)

func _class_quest_intro_lines() -> Array:
	return [
		"[THE JOB CHANGE QUEST WILL BEGIN.]",
		"THE LONGER YOU LAST, THE MORE POINTS YOU CAN COLLECT THAT WILL PLACE YOU INTO A HIGHER-RANK JOB.",
		"[THE SYSTEM PREDICTS YOU WILL FALL AT %s.]" % class_quest_clock_text(class_quest_expected_time()),
		"[YOU CANNOT LEAVE THIS DUNGEON UNTIL YOU HAVE CLEARED IT.]",
		"[IN THIS AREA, YOUR POTION AND SHOP ABILITY IS RESTRICTED. ON LEVEL UP, YOU DO NOT RECEIVE STATUS HEALING.]"
	]

func _class_quest_gap() -> float:
	return 0.35 if test_mode else 1.9

func _class_quest_window_tick(delta: float) -> void:
	class_quest_intro_t += delta
	var lines: Array = _class_quest_intro_lines()
	if class_quest_intro_line < 0:
		if class_quest_intro_t >= 0.6:
			class_quest_intro_t = 0.0
			class_quest_intro_line = 0
			if ui != null:
				ui.show_system_message(str(lines[0]), 1.6, true)
		return
	if class_quest_intro_t >= _class_quest_gap():
		class_quest_intro_t = 0.0
		class_quest_intro_line += 1
		if class_quest_intro_line < lines.size():
			if ui != null:
				ui.show_system_message(str(lines[class_quest_intro_line]), 1.6, true)
		else:
			_class_quest_to_corridor()

func _class_quest_to_corridor() -> void:
	class_quest_phase = "corridor"
	class_quest_phase_t = 0.0
	class_quest_kills_phase = 0
	class_quest_spawn_t = 0.6
	_class_cathedral_show("corridor")
	_dbg("[GATES] CLASS_CORRIDOR")
	if ui != null:
		ui.banner("COLONNADE CORRIDOR", Color(0.75, 0.68, 0.95), 1.6)

func _class_quest_kind_for_hall(u: float) -> String:
	var r: float = rng.randf()
	if r < 0.45:
		return "knight"
	if r < 0.65:
		return "assassin"
	if r < 0.85:
		return "ranged"
	return "caster"

func _class_quest_spawn_at(kind: String, pos: Vector3) -> void:
	if state != "gate" or not class_gate or player == null:
		return
	_spawn_enemy(kind, pos, false, false, false)

func _class_quest_spawn(kind: String, ahead_z: float = 0.0) -> void:
	# 7.0: enemies keep coming on a clock that never waits for a room to empty
	if ahead_z != 0.0:
		_class_quest_spawn_at(kind, Vector3(rng.randf_range(-3.0, 3.0), 0.0, ahead_z + rng.randf_range(-2.0, 1.5)))
	else:
		var ang: float = rng.randf() * TAU
		var rad: float = 7.5 + rng.randf_range(0.0, 2.5)
		_class_quest_spawn_at(kind, Vector3(cos(ang) * rad, 0.0, sin(ang) * rad - 1.0))

func _class_quest_to_hall() -> void:
	class_quest_phase = "hall"
	class_quest_phase_t = 0.0
	class_quest_kills_phase = 0
	class_quest_spawn_t = 0.4
	_class_cathedral_show("hall")
	_dbg("[GATES] CLASS_HALL")
	if ui != null:
		ui.banner("THE KNIGHT HALL", Color(0.75, 0.68, 0.95), 1.6)

func _class_quest_open_door() -> void:
	class_quest_phase = "door"
	class_quest_phase_t = 0.0
	class_quest_door_open = true
	_class_cathedral_show("door")
	_class_cathedral_door(true)
	_dbg("[GATES] CLASS_DOOR_OPEN")
	if ui != null:
		ui.banner("THE GREAT DOOR OPENS", Color(0.75, 0.68, 0.95), 1.8)
		ui.show_system_message("[THE GREAT DOOR TO THE THRONE ROOM IS OPEN.]", 1.8, true)

func _class_quest_to_throne() -> void:
	class_quest_phase = "throne"
	class_quest_phase_t = 0.0
	class_quest_kills_phase = 0
	_class_cathedral_show("throne")
	# the hall is left behind; the throne room starts clean
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for pr in projectiles:
		if is_instance_valid(pr):
			pr.queue_free()
	projectiles.clear()
	if player != null and is_instance_valid(player):
		player.global_position = Vector3(0.0, 0.0, 6.5)
	_dbg("[GATES] CLASS_THRONE")
	if ui != null:
		ui.banner("THE THRONE ROOM", Color(0.75, 0.68, 0.95), 1.6)
		ui.show_system_message("[BLOOD-RED COMMANDER IGRIS]", 2.2, true)
	_spawn_enemy("boss", Vector3(0.0, 0.0, -8.0), true)
	_dbg("[GATES] CLASS_BOSS")

func _class_trial_begin() -> void:
	if not class_gate or class_quest_phase == "trial" or class_quest_phase == "results":
		return
	class_quest_phase = "trial"
	class_quest_phase_t = 0.0
	class_quest_kills_phase = 0
	class_quest_magi_alive = 0
	class_quest_puppets = 0
	class_quest_win_t = 0.0
	var mx: Array = [-5.0, 0.0, 5.0]
	for i in range(CLASS_TRIAL_MAGI):
		var e = _spawn_enemy("magi", Vector3(float(mx[i % mx.size()]), 0.0, -10.0), false, false, false)
		if e != null:
			class_quest_magi_alive += 1
	class_quest_spawn_t = 0.8
	_dbg("[GATES] CLASS_TRIAL magi=%d" % class_quest_magi_alive)
	if ui != null:
		ui.banner("THE TRIAL CONTINUES", Color(0.75, 0.68, 0.95), 1.8)
		ui.show_system_message("[HOODED MAGI SUMMON THE KNIGHT PUPPETS. KILL THE MAGI.]", 2.2, true)

func _class_trial_tick(delta: float) -> void:
	if class_quest_magi_alive > 0:
		class_quest_spawn_t -= delta
		var guard: int = 0
		while class_quest_spawn_t <= 0.0 and guard < 3:
			guard += 1
			var span: float = CLASS_TRIAL_SUMMON_RAMP * (0.35 if test_mode else 1.0)
			var ramp: float = clamp(class_quest_phase_t / max(span, 0.1), 0.0, 1.0)
			class_quest_spawn_t += lerpf(CLASS_TRIAL_SUMMON_START, CLASS_TRIAL_SUMMON_END, ramp)
			var n: int = 1
			if ramp > 0.35 and rng.randf() < ramp:
				n = 2
			for k in range(n):
				var ang: float = rng.randf() * TAU
				var rad: float = 5.5 + rng.randf_range(0.0, 2.5)
				var e = _spawn_enemy("knight", Vector3(cos(ang) * rad, 0.0, sin(ang) * rad - 2.0), false, false, false, true)
				if e != null:
					class_quest_puppets += 1
			_dbg("[GATES] CLASS_SUMMON n=%d magi=%d alive=%d" % [n, class_quest_magi_alive, _break_alive_count()])
	if _break_alive_count() <= 0:
		class_quest_win_t += delta
		if class_quest_win_t >= 0.6:
			_class_quest_complete()
	else:
		class_quest_win_t = 0.0

func _class_quest_magi_down() -> void:
	class_quest_magi_alive = max(class_quest_magi_alive - 1, 0)
	_dbg("[GATES] CLASS_MAGI_DOWN %d" % class_quest_magi_alive)

func _class_quest_drop_magi_potion(pos: Vector3) -> void:
	# 7.1: every slain magus drops a potion (heal / stamina / mana / greater, in that cycle)
	var order: Array = ["heal", "stamina", "mana", "great"]
	var key: String = str(order[class_quest_magi_drops % order.size()])
	class_quest_magi_drops += 1
	_spawn_pickup("potion", 0, {"potion": key}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0.0, rng.randf_range(-0.4, 0.4)))
	_dbg("[GATES] MAGI_POTION_DROP %s" % key)
	if class_quest_magi_alive <= 0 and ui != null:
		ui.show_system_message("[THE SUMMONING STOPS. SLAIN ALL THE MONSTERS IN THE ROOM.]", 2.2, true)

func _class_quest_drop_heartstone(bpos: Vector3) -> void:
	# 7.1: the heartstone drops from the boss; walking onto it puts it in the inventory (never
	# auto-used). It is only used by tapping it in the inventory: full heal, exit, job forfeited.
	_spawn_pickup("heartstone", 0, {}, Vector3(bpos.x + 3.6, 0.0, bpos.z + 1.6))
	_dbg("[GATES] CLASS_HEARTSTONE_DROP")

func player_alive_for_item() -> bool:
	return player != null and is_instance_valid(player) and player.alive

func use_heartstone_item() -> bool:
	# 7.1: the only way to use the heartstone - tapped in the inventory
	if state != "gate" or not class_gate or item_count("heartstone") <= 0:
		return false
	if class_quest_phase == "results" or class_quest_phase == "forfeit" or class_quest_phase == "done":
		return false
	if class_quest_results_on or class_offer_on:
		return false
	if not player_alive_for_item():
		return false
	remove_item("heartstone", 1)
	_use_heartstone()
	return true

func _use_heartstone() -> void:
	if not class_gate or class_quest_phase == "results" or class_quest_phase == "forfeit" or class_quest_phase == "done":
		return
	class_quest_heartstone_used = true
	if player != null and is_instance_valid(player):
		player.hp = player.max_hp
	SaveData.save_data(save)
	_dbg("[GATES] CLASS_HEARTSTONE_USED")
	if ui != null:
		ui.banner("JOB CHANGE QUEST FORFEITED", Color(1.0, 0.45, 0.4), 2.0)
		ui.show_system_message("[YOU USED THE HEARTSTONE. THE JOB CHANGE QUEST IS FORFEITED.]", 2.4, true)
	class_quest_phase = "forfeit"
	class_quest_phase_t = 0.0
	arise_pending = false
	_clear_arise_prompt()
	gate_timer_on = false

func _class_quest_complete() -> void:
	if not class_gate or class_quest_results_on or class_quest_phase == "done" or class_quest_phase == "results":
		return
	if player == null or not player.alive:
		return
	var elapsed: float = class_quest_time
	var expected: float = class_quest_expected_time()
	var time_ok: bool = elapsed >= expected
	var no_stone: bool = not class_quest_heartstone_used
	var hp_ok: bool = player.hp > player.max_hp * 0.5
	var all_slain: bool = _break_alive_count() <= 0
	var time_points: int = int(elapsed / CLASS_QUEST_TIME_POINTS_EVERY)
	var bonus_n: int = (1 if time_ok else 0) + (1 if no_stone else 0) + (1 if hp_ok else 0) + (1 if all_slain else 0)
	var add_clear: int = CLASS_QUEST_CLEAR_POINTS
	var added: int = add_clear + time_points + bonus_n * CLASS_QUEST_BONUS_POINTS
	save["bonus_points"] = int(save.get("bonus_points", 0)) + added
	class_quest_total = bonus_points()
	class_quest_phase = "results"
	class_quest_phase_t = 0.0
	gate_timer_on = false
	_dbg("[GATES] CLASS_QUEST_COMPLETE time=%.1f time_pts=%d bonuses=%d clear=%d added=%d total=%d" % [elapsed, time_points, bonus_n, add_clear, added, class_quest_total])
	for e in enemies:
		if is_instance_valid(e):
			if e.alive:
				e.alive = false
			e.queue_free()
	enemies.clear()
	for pr in projectiles:
		if is_instance_valid(pr):
			pr.queue_free()
	projectiles.clear()
	boss = null
	cancel_qte()
	SaveData.save_data(save)
	SaveData.write_backup(save)
	class_quest_result_lines = _class_quest_result_messages(time_ok, no_stone, hp_ok, all_slain, time_points, elapsed)
	class_quest_results_on = true
	class_quest_result_step = 0
	class_quest_result_t = 0.0

func _class_quest_result_messages(time_ok: bool, no_stone: bool, hp_ok: bool, all_slain: bool, time_points: int, elapsed: float) -> Array:
	var lines: Array = []
	lines.append("[ALL THE MONSTERS IN THE ROOM HAVE BEEN SLAIN. THE QUEST WILL END NOW!]")
	lines.append("[THE JOB CHANGE QUEST IS COMPLETE.]")
	lines.append("PLAY TIME %s  -  THE SYSTEM PREDICTED YOU WOULD FALL AT %s" % [class_quest_clock_text(elapsed), class_quest_clock_text(class_quest_expected_time())])
	lines.append("OUTLASTED THE PREDICTION  +%d" % (CLASS_QUEST_BONUS_POINTS if time_ok else 0))
	lines.append("QUEST CLEARED  +%d" % CLASS_QUEST_CLEAR_POINTS)
	lines.append("DID NOT USE THE HEARTSTONE: %s  +%d" % ["YES" if no_stone else "NO", CLASS_QUEST_BONUS_POINTS if no_stone else 0])
	lines.append("FINAL HP ABOVE 50%%: %s  +%d" % ["YES" if hp_ok else "NO", CLASS_QUEST_BONUS_POINTS if hp_ok else 0])
	lines.append("ALL ENEMIES SLAIN: %s  +%d" % ["YES" if all_slain else "NO", CLASS_QUEST_BONUS_POINTS if all_slain else 0])
	lines.append("TIME POINTS +%d  -  BONUS POINTS %d  -  PERFECT LIMIT %d" % [time_points, class_quest_total, CLASS_QUEST_PERFECT_LIMIT])
	if class_quest_total >= CLASS_QUEST_PERFECT_LIMIT:
		lines.append("[TOTAL BEYOND THE PERFECT LIMIT. A HIGHER-RANK JOB IS GRANTED.]")
	else:
		lines.append("[THE SYSTEM WILL ASSIGN YOUR JOB.]")
	return lines

func _class_quest_result_show(i: int) -> void:
	if ui == null or i < 0 or i >= class_quest_result_lines.size():
		return
	ui.show_system_message(str(class_quest_result_lines[i]), 1.6 if test_mode else 1.5, true)

func _update_class_results(delta: float) -> void:
	if not class_quest_results_on:
		return
	if class_quest_result_step == 0:
		class_quest_result_t += delta
		if class_quest_result_t >= 0.6:
			_class_quest_result_show(0)
			class_quest_result_step = 1
			class_quest_result_t = 0.0
		return
	class_quest_result_t += delta
	var gap: float = 0.45 if test_mode else 1.55
	if class_quest_result_t >= gap:
		class_quest_result_t = 0.0
		if class_quest_result_step < class_quest_result_lines.size():
			_class_quest_result_show(class_quest_result_step)
			class_quest_result_step += 1
		else:
			class_quest_results_on = false
			_class_offer_begin()

func _tick_class_quest(delta: float) -> void:
	if state != "gate" or not class_gate or player == null or not player.alive:
		return
	if get_tree().paused:
		return
	if class_offer_on or class_quest_results_on:
		return
	class_quest_phase_t += delta
	match class_quest_phase:
		"window":
			_class_quest_window_tick(delta)
		"corridor":
			class_quest_spawn_t -= delta
			if class_quest_spawn_t <= 0.0:
				class_quest_spawn_t = 1.1 if test_mode else 3.0
				_class_quest_spawn("knight", -4.0)
			var need_k: int = 2 if test_mode else CLASS_CORRIDOR_KILLS
			var need_t: float = CLASS_CORRIDOR_TIME_TEST if test_mode else CLASS_CORRIDOR_TIME
			if class_quest_kills_phase >= need_k or class_quest_phase_t >= need_t:
				_class_quest_to_hall()
		"hall":
			class_quest_spawn_t -= delta
			var span: float = 12.0 if test_mode else 60.0
			var ramp: float = clamp(class_quest_phase_t / max(span, 0.1), 0.0, 1.0)
			var guard: int = 0
			while class_quest_spawn_t <= 0.0 and guard < 3:
				guard += 1
				class_quest_spawn_t += lerpf(1.1 if test_mode else 2.6, 0.55 if test_mode else 1.2, ramp)
				_class_quest_spawn(_class_quest_kind_for_hall(ramp))
			var need_k2: int = 4 if test_mode else CLASS_HALL_KILLS
			var need_t2: float = CLASS_HALL_TIME_TEST if test_mode else CLASS_HALL_TIME
			if class_quest_kills_phase >= need_k2 or class_quest_phase_t >= need_t2:
				_class_quest_open_door()
		"door":
			var near_door: bool = absf(player.global_position.x) < 3.0 and player.global_position.z <= -10.0
			var delay: float = CLASS_DOOR_DELAY_TEST if test_mode else CLASS_DOOR_DELAY
			if near_door or class_quest_phase_t >= delay:
				_class_quest_to_throne()
		"arise":
			if class_quest_trial_pending >= 0.0:
				class_quest_trial_pending -= delta
				if class_quest_trial_pending <= 0.0:
					class_quest_trial_pending = -1.0
					_class_trial_begin()
		"trial":
			_class_trial_tick(delta)
		"forfeit":
			if class_quest_phase_t >= (0.7 if test_mode else 1.8):
				class_quest_phase = "done"
				_to_hub_common()
		_:
			pass

# 7.0: the sealed cathedral dungeon look for the job change quest (original art, no textures):
# colonnade corridor -> vaulted knight hall -> great door -> throne room. Two lights only.
func _class_cathedral_build() -> void:
	class_quest_arch = {}
	if world == null or not is_instance_valid(world):
		return
	var stone: Material = Models.mat_env(Color(0.075, 0.08, 0.1), "stone_wall", 0.4, 0.6, 0.22, 0.0, Color(0, 0, 0), 0.16)
	var dark: Material = Models.mat_env(Color(0.03, 0.032, 0.045), "dungeon_rock", 0.35, 0.72, 0.3, 0.0, Color(0, 0, 0), 0.22)
	var gold: Material = Models.mat_env(Color(0.3, 0.24, 0.12), "gold_trim", 1.0, 0.45, 0.65, 0.0, Color(0, 0, 0), 0.16)
	var glow: StandardMaterial3D = Models.mat(Color(0.55, 0.58, 0.78, 0.5), Color(0.6, 0.64, 0.85), 1.2, 0.3, 0.0, 0.42, true)
	var red_glow: StandardMaterial3D = Models.mat(Color(0.5, 0.08, 0.08, 0.55), Color(0.85, 0.2, 0.15), 1.4, 0.3, 0.0, 0.5, true)
	# -- colonnade corridor --
	var cor: Node3D = Node3D.new()
	world.add_child(cor)
	for i in range(6):
		var pz: float = 7.5 - float(i) * 2.4
		for sx in [-1.0, 1.0]:
			Models.add_box(cor, Vector3(0.85, 6.2, 0.85), stone, Vector3(2.9 * sx, 3.1, pz))
			Models.add_box(cor, Vector3(0.18, 4.2, 0.18), glow, Vector3(2.5 * sx, 2.4, pz))
			Models.add_box(cor, Vector3(1.25, 0.32, 1.25), dark, Vector3(2.9 * sx, 6.3, pz))
		Models.add_box(cor, Vector3(7.2, 0.4, 0.5), dark, Vector3(0.0, 6.3, pz))
	for sx in [-1.0, 1.0]:
		Models.add_box(cor, Vector3(0.5, 8.4, 22.0), dark, Vector3(9.8 * sx, 4.2, 0.5))
	class_quest_arch["corridor"] = cor
	# -- vaulted knight hall --
	var hall: Node3D = Node3D.new()
	world.add_child(hall)
	for i in range(8):
		var ha: float = float(i) / 8.0 * TAU + PI * 0.125
		var hx: float = cos(ha) * 9.6
		var hz: float = sin(ha) * 9.6
		Models.add_box(hall, Vector3(0.95, 7.4, 0.95), stone, Vector3(hx, 3.7, hz))
		Models.add_box(hall, Vector3(0.2, 5.0, 0.2), glow, Vector3(hx * 0.93, 3.0, hz * 0.93))
	for i in range(3):
		var rz: float = -5.0 + float(i) * 5.0
		Models.add_box(hall, Vector3(21.0, 0.45, 0.7), dark, Vector3(0.0, 8.6, rz))
		for sx in [-1.0, 1.0]:
			Models.add_box(hall, Vector3(0.4, 1.3, 3.4), glow, Vector3(9.4 * sx, 4.2, rz))
	class_quest_arch["hall"] = hall
	# -- the great door (in the north wall) --
	var door: Node3D = Node3D.new()
	world.add_child(door)
	for sx in [-1.0, 1.0]:
		Models.add_box(door, Vector3(0.9, 7.2, 0.9), stone, Vector3(3.6 * sx, 3.6, -13.0))
	Models.add_box(door, Vector3(8.4, 0.9, 1.0), dark, Vector3(0.0, 7.6, -13.0))
	var slab_l: MeshInstance3D = Models.add_box(door, Vector3(2.9, 6.6, 0.55), stone, Vector3(-1.52, 3.3, -13.0))
	var slab_r: MeshInstance3D = Models.add_box(door, Vector3(2.9, 6.6, 0.55), stone, Vector3(1.52, 3.3, -13.0))
	Models.add_box(door, Vector3(0.16, 6.0, 0.2), red_glow, Vector3(-0.06, 3.2, -12.7))
	Models.add_box(door, Vector3(0.16, 6.0, 0.2), red_glow, Vector3(0.06, 3.2, -12.7))
	Models.add_box(door, Vector3(3.2, 0.22, 0.2), gold, Vector3(0.0, 5.6, -12.7))
	class_quest_arch["door"] = door
	class_quest_arch["door_l"] = slab_l
	class_quest_arch["door_r"] = slab_r
	# -- throne room --
	var throne: Node3D = Node3D.new()
	world.add_child(throne)
	for i in range(4):
		var tz: float = 3.0 - float(i) * 3.6
		for sx in [-1.0, 1.0]:
			Models.add_box(throne, Vector3(0.85, 6.6, 0.85), stone, Vector3(7.2 * sx, 3.3, tz))
			Models.add_box(throne, Vector3(0.18, 4.4, 0.18), glow, Vector3(6.75 * sx, 2.6, tz))
	Models.add_box(throne, Vector3(2.6, 0.05, 16.0), Models.mat_env(Color(0.16, 0.03, 0.04), "cloth", 0.7, 0.8, 0.1, 0.0, Color(0, 0, 0), 0.18), Vector3(0.0, 0.03, -4.0))
	Models.add_box(throne, Vector3(3.8, 0.5, 2.8), dark, Vector3(0.0, 0.25, -11.0))
	Models.add_box(throne, Vector3(3.0, 0.5, 2.2), stone, Vector3(0.0, 0.75, -11.0))
	Models.add_box(throne, Vector3(1.9, 4.4, 0.5), stone, Vector3(0.0, 3.0, -12.2))
	Models.add_box(throne, Vector3(0.4, 1.4, 2.0), gold, Vector3(-1.35, 1.25, -11.0))
	Models.add_box(throne, Vector3(0.4, 1.4, 2.0), gold, Vector3(1.35, 1.25, -11.0))
	Models.add_box(throne, Vector3(0.5, 2.4, 0.3), red_glow, Vector3(0.0, 3.2, -12.0))
	for sx in [-1.0, 1.0]:
		Models.add_box(throne, Vector3(0.5, 7.6, 18.0), dark, Vector3(10.4 * sx, 3.8, -3.0))
	class_quest_arch["throne"] = throne
	_class_cathedral_show("corridor")

func _class_cathedral_show(kind: String) -> void:
	for k in ["corridor", "hall", "door", "throne"]:
		if not class_quest_arch.has(k):
			continue
		var n = class_quest_arch[k]
		if n != null and is_instance_valid(n):
			(n as Node3D).visible = (k == kind or (kind == "door" and k == "hall"))
	if kind == "door":
		_class_cathedral_door(class_quest_door_open)

func _class_cathedral_door(open_now: bool) -> void:
	var sl = class_quest_arch.get("door_l", null)
	var sr = class_quest_arch.get("door_r", null)
	if sl != null and is_instance_valid(sl):
		(sl as Node3D).position.x = -3.0 if open_now else -1.52
	if sr != null and is_instance_valid(sr):
		(sr as Node3D).position.x = 3.0 if open_now else 1.52

func _spawn_wave() -> void:
	wave_active = true
	# 4.6: snapshot the run at the start of every wave
	_write_run_snapshot()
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
	# 3.5: manhwa bosses as enemy types - giant serpent and wyverns
	var serpent_n: int = 0
	var wyvern_n: int = 0
	if not boss_rush and not endless:
		if not tower and selected_gate >= 4:
			serpent_n = 1
		if not tower and selected_gate >= 6:
			wyvern_n = 1
		if tower and tower_cur >= 6:
			serpent_n = 1
		if tower and tower_cur >= 11:
			wyvern_n = 1
	if challenge_mode != "":
		wyvern_n = 1
	# 3.9: gate reapers blink behind the hunter in the deep gates and upper tower
	var reaper_n: int = 0
	if not boss_rush and not endless:
		if not tower and selected_gate >= 5:
			reaper_n = 1
		if not tower and selected_gate >= 9:
			reaper_n = 2
		if tower and tower_cur >= 14:
			reaper_n = 1
		if tower and tower_cur >= 28:
			reaper_n = 2
	if challenge_mode != "":
		reaper_n = max(reaper_n, 1)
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
	for i in range(serpent_n):
		kinds.append("serpent")
	for i in range(wyvern_n):
		kinds.append("wyvern")
	for i in range(reaper_n):
		kinds.append("reaper")
	for i in range(wraith_n):
		kinds.append("wraith")
	var count: int = kinds.size()
	var offset: float = rng.randf() * TAU
	for i in range(count):
		var kind: String = str(kinds[i])
		var ang: float = offset + float(i) / float(max(count, 1)) * TAU
		var rad: float = 7.5 + rng.randf_range(0.0, 2.5)
		var elite_p: float = 0.10 + float(selected_gate) * 0.02
		if endless:
			elite_p += 0.03 * float(endless_floor - 1)
		if tower:
			elite_p += 0.012 * float(tower_cur - 1)
		if challenge_mode != "":
			elite_p += 0.04
		var is_elite: bool = false
		if i > 0 or wave_idx > 0:
			is_elite = rng.randf() < min(0.38, elite_p)
		if test_mode and wave_idx == 1 and i == count - 1:
			is_elite = true
		if kind == "assassin":
			_dbg("[GATES] ASSASSIN")
		if kind == "wraith":
			_dbg("[GATES] WRAITH")
		if kind == "knight":
			_dbg("[GATES] KNIGHT")
		if kind == "specter":
			_dbg("[GATES] SPECTER")
		if kind == "seer":
			_dbg("[GATES] SEER")
		if kind == "summoner":
			_dbg("[GATES] SUMMONER")
		if kind == "serpent":
			_dbg("[GATES] SERPENT")
		if kind == "wyvern":
			_dbg("[GATES] WYVERN")
		if kind == "reaper":
			_dbg("[GATES] REAPER")
		var hidden_elite: bool = false
		if is_elite and not test_mode and rng.randf() < 0.35:
			hidden_elite = true
			_dbg("[GATES] HIDDEN_ELITE")
		if is_elite:
			_dbg("[GATES] ELITE")
		_spawn_enemy(kind, Vector3(cos(ang) * rad, 0, sin(ang) * rad - 1.0), false, is_elite, hidden_elite)
	ui.banner("WAVE %d" % (wave_idx + 1), Color(0.65, 0.95, 1.0), 1.4)
	_dbg("[GATES] WAVE %d" % (wave_idx + 1))

func _spawn_enemy(kind: String, pos: Vector3, is_boss: bool, elite: bool = false, hidden: bool = false, puppet: bool = false) -> Node3D:
	if is_boss:
		kind = "boss"
		elite = false
	elif enemies.size() >= (34 if str(settings().get("quality", "MEDIUM")) == "HIGH" else 24):
		# 3.5: hard cap on simultaneous enemies for low-RAM phones (summons just fizzle)
		return null
	var e = EnemyScript.new()
	world.add_child(e)
	e.setup(self, kind, selected_gate, is_boss)
	if puppet:
		# 7.0: summoned knight puppets: no XP, no gold, weaker than a real knight
		e.puppet = true
		e.max_hp = max(12.0, e.max_hp * 0.5)
		e.atk = e.atk * 0.7
		e.hp = e.max_hp
	if elite and e.has_method("make_elite"):
		e.make_elite()
		if hidden and e.has_method("make_hidden_elite"):
			e.make_hidden_elite()
		else:
			Fx.ring_pulse(world, pos, Color(1.0, 0.82, 0.32), 2.4, 0.4)
	e.global_position = Vector3(pos.x, 0.0, pos.z)
	e.rotation.y = rng.randf() * TAU
	enemies.append(e)
	if is_boss:
		boss = e
		boss_intro_t = 0.45 if test_mode else 1.7
		if ult_sealed:
			# 4.9: the failed-daily seal lifts at the first boss
			ult_sealed = false
			ult_ready_marked = ult_charge >= ULT_MAX
			_dbg("[GATES] DAILY_PEN_UNSEAL")
		bump_event("boss_intro")
		ui.banner("BOSS - %s" % (Lang.t(str(gate["boss"])) if Lang.is_ar() else str(gate["boss"]).to_upper()), Color(1.0, 0.45, 0.35), 2.2)
		Fx.ring_pulse(world, pos, gate["accent"], 9.0, 0.9)
		if not test_mode:
			Fx.ring_pulse(world, pos, Color(1.0, 0.62, 0.35), 5.5, 0.55)
		if audio != null:
			audio.play("boss", 1.0, 0.9)
		_dbg("[GATES] BOSS_INTRO")
		_dbg("[GATES] BOSS")
		var bel: String = Combat.gate_element(selected_gate)
		_dbg("[GATES] BOSS_ELEM %s weak=%s resist=%s" % [bel, Combat.element_name(Combat.weak_of(bel)), Combat.element_name(Combat.resist_of(bel))])
	return e

func get_enemy_target(e) -> Node3D:
	var best: Node3D = null
	var best_d: float = 9999.0
	if player != null and player.alive and player.stealth_t <= 0.0:
		var d: float = e.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = player
	if net != null and net.in_mp():
		var av_best = net.nearest_avatar(e.global_position, best_d)
		if av_best != null:
			best_d = e.global_position.distance_to(av_best.global_position)
			best = av_best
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
		if bool(e.get("veiled")):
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
	if net != null:
		net.mp_damage_avatars(e.global_position, reach, atk_v)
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
	if net != null:
		net.mp_damage_avatars(e.global_position, radius, dmg)
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.rising:
			if e.global_position.distance_to(s.global_position) <= radius:
				s.take_damage(dmg * 0.8, e.global_position)

func damage_enemy(e, dmg: float, crit: bool, from_pos: Vector3, source: String, bonus: bool, element: String = "") -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	if net != null and net.mp_is_client():
		net.request_enemy_damage(e, dmg, crit, from_pos, source)
		return
	if source != "shadow":
		last_player_hit = e
	var final_dmg: float = dmg
	if bonus and e.fear_t > 0.0:
		final_dmg *= 1.25 + 0.05 * float(skill_level("bloodlust") - 1)
	var el: String = element
	if el == "":
		el = dmg_element_for(source)
	if el != "" and el != "none":
		var em: float = Combat.mult_for(el, str(e.get("element")))
		if em > 1.05:
			final_dmg *= em
			if elem_txt_t <= 0.0 and world != null:
				elem_txt_t = 0.6
				Fx.damage_number(world, e.global_position + Vector3(0.0, float(e.model.get("height", 1.6)) + 0.55, 0.0), "WEAK!", Combat.element_color(el), true)
		elif em < 0.95:
			final_dmg *= em
	if source == "shadow":
		final_dmg *= 1.0 + set_bonus_val("shadow_dmg") + shadow_general_bonus()
	elif source != "burn":
		final_dmg *= kill_stack_mult()
	if el != "" and el != "none":
		final_dmg *= 1.0 + set_bonus_val("elem")
	var lb_dp: float = float(leader_buffs().get("defpen", 0.0))
	if lb_dp > 0.0:
		final_dmg *= 1.0 + lb_dp
	if source == "skill":
		apply_rune_fx(e, from_pos)
	if source == "player" or source == "skill":
		_add_ult(1.5 if crit else 0.8)
	if extra_mode != "" and extra_kind == "dps":
		extra_score += final_dmg
	e.take_damage(final_dmg, crit, from_pos, source)

func _add_ult(amount: float) -> void:
	if state != "gate":
		return
	ult_charge = min(ULT_MAX, ult_charge + amount * (1.0 + set_bonus_val("ult_gain")))
	if ult_charge >= ULT_MAX and not ult_ready_marked and not ult_sealed:
		ult_ready_marked = true
		_dbg("[GATES] ULT_READY")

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
				_dbg("[GATES] COMBO %d" % int(th))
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
	if tutorial_practice:
		if not e.boss:
			var tp: Vector3 = e.global_position
			temp_queue.append({"kind": str(e.kind), "pos": Vector3(tp.x, 0.0, tp.z)})
			if temp_queue.size() > 6:
				temp_queue.pop_front()
			Fx.burst(world, tp + Vector3(0, 1.0, 0), Color(0.6, 0.95, 1.0, 1.0), 10, 1.5, 4.5, 1.8, 0.45, -3.0)
			if audio != null:
				audio.play("kill", 1.0, 0.6)
			if not temp_ready_marked:
				temp_ready_marked = true
				_dbg("[GATES] TEMP_READY")
		return
	# 5.0: kills during a gate break count toward the partial clear
	if gate_broken and not e.boss:
		break_kills += 1
		if break_kills == GATE_BREAK_KILLS:
			_dbg("[GATES] BREAK_KILLS_OK")
	var is_puppet: bool = bool(e.get("puppet"))
	if not e.boss:
		hitstop(0.05)
	run_kills += 1
	if class_gate:
		class_quest_kills += 1
		class_quest_kills_phase += 1
	if extra_mode != "":
		extra_kills += 1
	if not is_puppet:
		# 7.0: knight puppets summoned in the trial give no XP and no bonus points
		save["total_kills"] = int(save["total_kills"]) + 1
		save["bonus_points"] = int(save.get("bonus_points", 0)) + 1
		bump_event("kills")
		_kill_stack_add()
		if source != "shadow":
			_class_on_kill()
		_check_class_stage_up()
	if source == "shadow":
		bump_event("shadow_kill")
	Fx.burst(world, e.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.5, 0.2, 1.0), 14, 2.0, 6.0, 2.4, 0.55, -3.0)
	Fx.ring_pulse(world, e.global_position, Color(1.0, 0.6, 0.3), 3.0, 0.4)
	if audio != null:
		audio.play("kill", 0.6 if e.boss else rng.randf_range(0.92, 1.1), 0.75)
	if not e.boss:
		if not kill_marked:
			kill_marked = true
			_dbg("[GATES] KILL")
		var pos: Vector3 = e.global_position
		if is_puppet:
			# 7.0: trial knight puppets give no XP, no gold, no gear and no temp ARISE
			bump_event("puppet_kill")
			_add_ult(1.0)
		else:
			if bool(e.get("is_elite")):
				bump_event("elite_kill")
				_spawn_pickup("gold", 18 + selected_gate * 8, {}, pos + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
				_spawn_pickup("xp", 20 + selected_gate * 8, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
				Fx.burst(world, pos + Vector3(0, 1.2, 0), Color(1.0, 0.82, 0.32, 1.0), 20, 2.2, 6.0, 2.6, 0.6, -3.0)
				_dbg("[GATES] ELITE_KILL")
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
			elif str(e.kind) == "reaper":
				bump_event("reaper_kill")
				_spawn_pickup("gold", 14 + selected_gate * 5, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
				temp_queue.append({"kind": "assassin", "pos": Vector3(pos.x, 0.0, pos.z)})
			elif str(e.kind) == "seer":
				bump_event("seer_kill")
				temp_queue.append({"kind": "caster", "pos": Vector3(pos.x, 0.0, pos.z)})
			elif str(e.kind) == "summoner":
				bump_event("summoner_kill")
				temp_queue.append({"kind": "ranged", "pos": Vector3(pos.x, 0.0, pos.z)})
			elif str(e.kind) == "serpent":
				_spawn_pickup("gold", 18 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
				temp_queue.append({"kind": "brute", "pos": Vector3(pos.x, 0.0, pos.z)})
			elif str(e.kind) == "wyvern":
				_spawn_pickup("gold", 16 + selected_gate * 6, {}, pos + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
				temp_queue.append({"kind": "ranged", "pos": Vector3(pos.x, 0.0, pos.z)})
			elif str(e.kind) == "magi":
				bump_event("magi_kill")
				_class_quest_magi_down()
				_class_quest_drop_magi_potion(pos)
			else:
				temp_queue.append({"kind": str(e.kind), "pos": Vector3(pos.x, 0.0, pos.z)})
			_add_ult(3.0)
			if temp_queue.size() > 6:
				temp_queue.pop_front()
			if not temp_ready_marked:
				temp_ready_marked = true
				_dbg("[GATES] TEMP_READY")
	else:
		save["bosses"] = int(save["bosses"]) + 1
		bump_event("boss_kill")
		if str(e.boss_kind) == "emperor":
			bump_event("boss_trial")
		_add_ult(15.0)
		last_boss_name = str(e.name_str)
		last_boss_gate = selected_gate
		var bpos: Vector3 = e.global_position
		_spawn_pickup("xp", 60 + selected_gate * 30, {}, bpos)
		_spawn_pickup("gold", 30 + selected_gate * 20, {}, bpos + Vector3(0.5, 0, 0.3))
		_spawn_pickup("gear", 0, _roll_gear(2), bpos + Vector3(-0.5, 0, 0.3))
		_drop_boss_set(bpos)
		_weapon_boss_drop()
		save["shades"] = int(save.get("shades", 0)) + 4 + selected_gate
		if rng.randf() < 0.25:
			save["abyssal"] = int(save.get("abyssal", 0)) + 1
		boss = null
		arise_pos = bpos
		arise_body = e
		# 6.0: the gate never closes on its own - the boss waits for the ARISE confirm
		# (no 7 s timeout), then the player roams free until they press the exit hologram.
		gate_boss_down = true
		arise_pending = true
		arise_tries_left = CLASS_ARISE_TRIES
		if class_gate:
			# 7.0: Igris falls -> the ARISE tries (3 dice rolls) -> then the trial continues
			class_quest_phase = "arise"
			class_quest_phase_t = 0.0
			class_gate_armed = true
			_class_quest_drop_heartstone(bpos)
		else:
			gate_timer_on = false
			# 7.10: the portal becomes the exit from the moment the boss falls, beside the ARISE prompt
			_show_gate_exit()
		_start_finisher(bpos, last_boss_name, str(e.boss_kind))
		ui.banner("BOSS DOWN", Color(1.0, 0.85, 0.4), 1.8)
		cam_shake = 0.8
		slow_motion(0.4, 0.5)
		hitstop(0.1)
		if audio != null:
			audio.play("arise", 0.85, 0.8)
		_dbg("[GATES] BOSS_DOWN")
		if class_gate:
			_dbg("[GATES] CLASS_BOSS_DOWN")
		else:
			_dbg("[GATES] ARISE_SHOWN")

# ---------------- 4.0: perfect dash, shadow step, break gauge ----------------

func notify_enemy_windup(e, dur: float) -> void:
	if state != "gate" or player == null or not player.alive:
		return
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	if e.global_position.distance_to(player.global_position) > 6.5:
		return
	if dash_glow_t > 0.0 and dash_glow_t > dur:
		return
	dash_glow_t = dur + 0.04
	dash_glow_max = max(dur, 0.06)
	dash_glow_enemy = e

func check_perfect_dash(p) -> void:
	if dash_glow_t <= 0.0 or state != "gate":
		return
	var e = dash_glow_enemy
	dash_glow_t = 0.0
	dash_glow_enemy = null
	save["perfect_dash"] = int(save.get("perfect_dash", 0)) + 1
	if p != null and is_instance_valid(p):
		p.invuln = max(p.invuln, 0.55)
		p.dodge_cd = min(p.dodge_cd, 0.25)
	if e != null and is_instance_valid(e) and e.alive:
		shadow_step_t = 1.7
		shadow_step_enemy = e
		if e.has_method("add_break"):
			e.add_break(26.0)
	if not test_mode and world != null:
		Fx.perfect_dash_burst(world, player.global_position, Color(0.55, 0.9, 1.0))
	slow_motion(0.45, 0.18)
	if ui != null:
		ui.toast("PERFECT DASH - TAP SHADOW STEP", Color(0.82, 0.97, 1.0))
	bump_event("perfect_dash")
	_tut_event("perfect_dash")
	_dbg("[GATES] PERFECT_DASH")

func on_shadow_step_tapped() -> void:
	if shadow_step_t <= 0.0 or player == null or not player.alive or state != "gate":
		return
	shadow_step_t = 0.0
	var e = shadow_step_enemy
	shadow_step_enemy = null
	if e == null or not is_instance_valid(e) or not e.alive:
		e = null
		for o in enemies:
			if is_instance_valid(o) and o.alive:
				if e == null or o.global_position.distance_to(player.global_position) < e.global_position.distance_to(player.global_position):
					e = o
	if e == null or not is_instance_valid(e):
		return
	var eface: Vector3 = Vector3(sin(e.rotation.y), 0.0, cos(e.rotation.y))
	var behind: Vector3 = e.global_position - eface * 2.1
	if Vector2(behind.x, behind.z).length() > 14.0:
		var n: Vector3 = Vector3(behind.x, 0.0, behind.z).normalized() * 14.0
		behind = Vector3(n.x, 0.0, n.z)
	if not test_mode and world != null:
		Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.4, 0.85, 1.0), 0.4)
	player.global_position = Vector3(behind.x, 0.0, behind.z)
	var tofen: Vector3 = e.global_position - player.global_position
	player.rotation.y = atan2(tofen.x, tofen.z)
	player.invuln = max(player.invuln, 0.5)
	player.attack_anim = 0.2
	player.attack_dur = 0.2
	if not test_mode and world != null:
		Fx.afterimage(world, player.global_position, player.rotation.y, Color(0.55, 0.9, 1.0), 0.45)
		Fx.blade_trail(world, player.global_position, e.global_position, Color(0.62, 0.9, 1.0), 0.3, 0.25)
	if e.has_method("cancel_heavy"):
		e.cancel_heavy()
	slow_motion(0.35, 2.0)
	hitstop(0.1)
	cam_shake = max(cam_shake, 0.7)
	punch_fov(2.0)
	open_counter(e, 1.4, "shadow_step")
	_tut_event("shadow_step")
	bump_event("shadow_step")
	_dbg("[GATES] SHADOW_STEP")

func on_enemy_break(e) -> void:
	if e == null or not is_instance_valid(e):
		return
	if not test_mode and world != null:
		Fx.break_shatter(world, e.global_position + Vector3(0, 1.0, 0), Color(1.0, 0.86, 0.45), 3.2)
	cam_shake = max(cam_shake, 0.7)
	punch_fov(1.6)
	hitstop(0.08)
	if ui != null:
		ui.toast("BREAK!", Color(1.0, 0.86, 0.45))
	if audio != null:
		audio.play("break", 1.2, 0.8)
	_tut_event("break")
	_dbg("[GATES] BREAK")

# ---------------- Counter QTE ----------------

func open_counter(e, dur: float, kind: String) -> void:
	if state != "gate" or player == null or not player.alive:
		return
	if qte_active or qte_cd > 0.0:
		return
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	if not (kind == "collapse" or kind == "death" or kind == "shadow_step" or e.boss or bool(e.get("is_elite")) or str(e.kind) == "brute" or str(e.kind) == "reaper"):
		return
	qte_active = true
	qte_t = max(dur, 0.2)
	qte_dur = qte_t
	qte_target = e
	qte_kind = kind
	qte_cd = 5.5
	_dbg("[GATES] QTE_SHOW %s" % kind)

func cancel_qte() -> void:
	qte_active = false
	qte_t = 0.0
	qte_target = null
	qte_kind = ""

func on_qte_tapped() -> void:
	if not qte_active:
		return
	var e = qte_target
	var qk: String = qte_kind
	cancel_qte()
	qte_cd = 6.0
	if e == null or not is_instance_valid(e) or not e.alive or player == null or not player.alive:
		return
	var bp: Vector3 = e.global_position
	var dirv: Vector3 = bp - player.global_position
	dirv.y = 0.0
	var dd: float = dirv.length()
	var fdir: Vector3 = dirv.normalized() if dd > 0.05 else player.facing()
	if qk != "shadow_step":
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
	if e.has_method("cancel_heavy"):
		e.cancel_heavy()
	e.stun_t = 1.15
	if not test_mode and world != null:
		Fx.counter_flash(world, bp, gate.get("accent", Color(0.45, 0.86, 1.0)))
	hitstop(0.11)
	punch_fov(2.4)
	cam_shake = max(cam_shake, 0.8)
	var power: float = float(derived_stats()["power"])
	var mult: float = 2.1
	var qel: String = "light"
	var label: String = "COUNTER!"
	if qk == "slam":
		mult = 2.4
	elif qk == "shadow_step":
		mult = 2.8
		qel = "dark"
		label = "SHADOW STEP!"
	elif qk == "collapse":
		mult = 3.4
		label = "COLLAPSE!"
	elif qk == "death":
		mult = 2.0
		qel = "dark"
		label = "DEATH!"
	damage_enemy(e, player.atk * mult * power, true, player.global_position, "counter", true, qel)
	if qk == "death" and e != null and is_instance_valid(e) and e.alive:
		damage_enemy(e, e.hp + 999.0, true, player.global_position, "counter", false, "dark")
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.12)
	if e != null and is_instance_valid(e) and e.alive:
		if qk == "collapse" and e.has_method("apply_knockdown"):
			e.apply_knockdown(1.5)
		if e.has_method("add_break"):
			e.add_break(32.0 if qk != "collapse" else 45.0)
	_add_ult(9.0)
	bump_event("qte_counter")
	bump_event("qte_" + qk)
	_tut_event("counter")
	if ui != null:
		ui.toast(label, Color(0.8, 0.97, 1.0))
	if audio != null:
		audio.play("crit", 0.95, 0.95)
		audio.play("ruler", 1.2, 0.7)
	_dbg("[GATES] QTE_HIT %s" % qk)

# ---------------- Player events ----------------

func combo_mult() -> float:
	return 1.0 + min(0.25, float(combo_hits) * 0.005)

func fx_footstep(pos: Vector3) -> void:
	if test_mode or world == null:
		return
	Fx.dust_puff(world, Vector3(pos.x, 0.05, pos.z), 4)
	Fx.smoke_rise(world, Vector3(pos.x, 0.05, pos.z), 2)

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
		if is_instance_valid(e) and e.alive and not bool(e.get("veiled")):
			var dd: float = Vector2(e.global_position.x - p.global_position.x, e.global_position.z - p.global_position.z).length()
			if dd < bd:
				bd = dd
				best = e
	if best != null and is_instance_valid(best):
		var to: Vector3 = best.global_position - p.global_position
		p.rotation.y = atan2(to.x, to.z)

func on_player_attack(p) -> void:
	if class_offer_on:
		return
	bump_event("attack")
	_tut_event("attack")
	if not attack_marked:
		attack_marked = true
		_dbg("[GATES] ATTACK")
	var power: float = float(derived_stats()["power"])
	var mult: float = 1.0
	if p.combo == 1:
		mult = 1.05
	elif p.finisher_swing:
		mult = 1.5
	var is_crit: bool = rng.randf() < p.crit_chance()
	var dmg: float = p.atk * mult * power * combo_mult() * ClassTable.weapon_dmg(class_id(), class_stage())
	if is_crit:
		dmg *= 1.6 + set_bonus_val("critdmg")
	if audio != null:
		audio.play("swing", rng.randf_range(0.92, 1.1) - 0.05 * float(p.combo), 0.55)
	# 3.9: blade trail and wind lines on every swing
	var side_v: Vector3 = Vector3(p.facing().z, 0.0, -p.facing().x)
	var trail_col: Color = Color(0.7, 0.95, 1.0)
	if p.combo == 1:
		trail_col = Color(1.0, 0.9, 0.6)
	Fx.blade_trail(world, p.global_position - side_v * 0.9 + p.facing() * 0.3, p.global_position + p.facing() * 2.6, trail_col, 0.6 if p.finisher_swing else 0.42, 0.22 if p.finisher_swing else 0.18)
	Fx.wind_lines(world, p.global_position + p.facing() * 0.6, p.facing(), Color(0.8, 0.95, 1.0), 0.22, 3 + p.combo * 2)
	var hit_any: bool = false
	var hit_pos: Vector3 = p.global_position + p.facing() * 1.6 + Vector3(0.0, 1.1, 0.0)
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var to: Vector3 = e.global_position - p.global_position
		to.y = 0.0
		var d: float = to.length()
		var wdef2: Dictionary = Combat.weapon(weapon_class())
		var reach_v: float = float(wdef2["reach"]) + (0.5 if e.boss else 0.5)
		if d > reach_v:
			continue
		if d > 0.1:
			var dotv: float = to.normalized().dot(p.facing())
			if dotv < float(wdef2["arc"]):
				continue
		damage_enemy(e, dmg, is_crit, p.global_position, "player", true)
		if p.finisher_swing and e.has_method("add_break"):
			e.add_break(12.0)
		hit_any = true
		hit_pos = e.global_position + Vector3(0.0, 1.2, 0.0)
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
	elif p.finisher_swing:
		arc_col = ac.lerp(Color(1.0, 1.0, 1.0), 0.3)
		arc_tilt = 0.7
		arc_rad = 3.1
		arc_deg = 215.0
	Fx.slash_arc(world, p.global_position + p.facing() * 0.5, p.facing(), arc_col, arc_rad, arc_deg, 0.24, arc_tilt)
	if not test_mode:
		Fx.slash_arc(world, p.global_position + p.facing() * 0.9, p.facing(), Color(arc_col.r, arc_col.g, arc_col.b, 0.5), arc_rad * 1.16, arc_deg * 0.85, 0.3, arc_tilt * 0.6)
	if hit_any:
		cam_shake = max(cam_shake, 0.5 if p.finisher_swing else 0.35)
		hitstop(0.055 if p.finisher_swing else 0.035)
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.2, gate["accent"], 2.7 if p.finisher_swing else 2.1, 0.25)
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.5, Color(1.0, 0.88, 0.5), 1.3, 0.18)
		Fx.impact_star(world, hit_pos, arc_col.lerp(Color(1.0, 1.0, 1.0), 0.35), 1.15 if p.finisher_swing else 0.8, 0.2)
		Fx.spark_burst(world, hit_pos, arc_col, -p.facing(), 8 + p.combo * 4, 0.85 + 0.2 * float(p.combo))
		if p.finisher_swing:
			# 3.9: finisher crash - shockwave, cracked ground, star flash and sparks
			bump_event("combo_finish")
			punch_fov(1.0)
			Fx.shockwave(world, Vector3(hit_pos.x, 0.0, hit_pos.z), ac, 3.4, 0.42)
			Fx.ground_crack(world, Vector3(hit_pos.x, 0.0, hit_pos.z), ac.lerp(Color(1.0, 0.86, 0.5), 0.4), 2.2, 0.55)
			Fx.star_flash(world, hit_pos, Color(0.95, 0.9, 1.0), 0.85, 0.24)
			if audio != null:
				audio.play("slam", 1.35, 0.45)
		else:
			Fx.impact_star(world, hit_pos + Vector3(0.0, 0.25, 0.0), Color(0.9, 0.97, 1.0), 0.55, 0.14)
	else:
		Fx.ring_pulse(world, p.global_position + p.facing() * 1.3, Color(ac.r, ac.g, ac.b, 0.55), 1.5, 0.16)
		Fx.impact_star(world, p.global_position + p.facing() * 2.2 + Vector3(0.0, 1.0, 0.0), Color(ac.r, ac.g, ac.b), 0.45, 0.14)

func on_player_dodge(p) -> void:
	if class_offer_on:
		return
	bump_event("dodge")
	_tut_event("dodge")
	Fx.ring_pulse(world, p.global_position, Color(0.5, 0.9, 1.0), 1.8, 0.25)
	if not test_mode:
		Fx.smoke_rise(world, p.global_position, 8)
		Fx.slash_arc(world, p.global_position + Vector3(0, 0.9, 0), -p.dodge_dir, Color(0.55, 0.9, 1.0, 0.8), 2.0, 90.0, 0.22, 0.0)
	# 3.9: wind streaks and a low dust kick on the dodge
	Fx.wind_lines(world, p.global_position - p.dodge_dir * 0.4, p.dodge_dir, Color(0.6, 0.92, 1.0), 0.26, 5)
	Fx.dust_puff(world, p.global_position, 8)
	if audio != null:
		audio.play("dodge", 1.0, 0.7)
	_dbg("[GATES] DODGE")
	check_perfect_dash(p)

func on_player_hit(p, dmg: float, from_pos: Vector3 = Vector3.ZERO) -> void:
	# 6.7: Devourer path kill stacks - a hit breaks them, or halves them at the final stage
	if kill_stack_n > 0 and class_id() != "" and ClassTable.kill_stack_cap(class_id(), class_stage()) > 0:
		if ClassTable.kill_stack_halve(class_id(), class_stage()):
			kill_stack_n = int(kill_stack_n / 2)
		else:
			kill_stack_n = 0
		_dbg("[GATES] KILL_STACK_HIT %d" % kill_stack_n)
	if challenge_mode == "nohit" and not nohit_broken and not gate_cleared:
		nohit_broken = true
		_dbg("[GATES] NOHIT_BROKEN")
		if ui != null:
			ui.toast("NO-HIT FAILED", Color(1.0, 0.5, 0.4))
	if not test_mode and bool(settings().get("haptics", true)):
		Input.vibrate_handheld(40)
	ui.damage_vignette()
	# 5.2: directional hit cue - a few pale ink sparks on the side the hit came from, in the existing spark burst
	# (no new system, no lights, no colour flash). Colourless and short; skipped in test_mode like the other hit sparks.
	if not test_mode and p != null and is_instance_valid(p) and from_pos != Vector3.ZERO:
		var hdir: Vector3 = p.global_position - from_pos
		hdir.y = 0.0
		if hdir.length() > 0.05:
			hdir = hdir.normalized()
			var hside: Vector3 = p.global_position - hdir * 0.55 + Vector3(0.0, 1.05, 0.0)
			Fx.spark_burst(world, hside, Color(0.72, 0.9, 1.0), hdir, 5, 0.75)
			_dbg("[GATES] HIT_CUE")
	combo_hits = 0
	combo_timer = 0.0
	Fx.damage_number(world, p.global_position + Vector3(0, 1.9, 0), "-%d" % int(round(dmg)), Color(1.0, 0.3, 0.3), false)
	cam_shake = max(cam_shake, 0.4)
	punch_fov(1.2)
	if audio != null:
		audio.play("hurt", 1.0, 0.85)
	_dbg("[GATES] PLAYER_HIT %d" % int(round(dmg)))

func on_player_dead() -> void:
	if net != null:
		net.mp_on_player_dead()
	if not test_mode and bool(settings().get("haptics", true)):
		Input.vibrate_handheld(160)
	# 5.0: dying during a gate break is a GATE BROKEN result: gold halved, next run carries the 4.9 penalty
	var broken_death: bool = gate_broken and not gate_cleared and state == "gate"
	var lost_gold: int = 0
	if broken_death:
		lost_gold = _halve_run_gold()
		save["gate_break_pending"] = true
		_dbg("[GATES] GATE_BROKEN_DEATH kills=%d lost=%d" % [break_kills, lost_gold])
	# 4.6: death ends the run - clear its snapshot
	SaveData.clear_run()
	run_snap = {}
	save["deaths"] = int(save.get("deaths", 0)) + 1
	SaveData.save_data(save)
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	arise_done_pending = false
	set_joy(Vector2.ZERO)
	combo_hits = 0
	combo_timer = 0.0
	_finish_endless()
	_finish_tower()
	_challenge_fail()
	_extra_fail()
	if audio != null:
		audio.play("defeat", 1.0, 0.9)
	_dbg("[GATES] DEFEAT")
	if ui != null:
		if broken_death:
			ui.show_defeat_broken(lost_gold, break_kills, false)
		else:
			ui.show_defeat()

# ---------------- 7.1: Yoo Jinho shield wall ----------------
func yoo_shield_block() -> bool:
	# a hit landed while Yoo Jinho's shield is up: it cracks the shield instead of hurting the hunter
	if yoo_shield_t <= 0.0:
		return false
	yoo_shield_hp = max(0, yoo_shield_hp - 1)
	_update_yoo_shield_visual()
	if audio != null:
		audio.play("hit", 1.2, 0.5)
	if yoo_shield_hp <= 0:
		_end_yoo_shield(true)
	else:
		_dbg("[GATES] YOO_SHIELD_HIT %d" % yoo_shield_hp)
	return true

func _update_yoo_shield_visual() -> void:
	if player == null or not is_instance_valid(player) or not player.has_method("update_yoo_shield"):
		return
	var stage: int = clampi(yoo_shield_max - yoo_shield_hp, 0, 3)
	player.update_yoo_shield(clamp(yoo_shield_t / max(yoo_shield_dur, 0.1), 0.0, 1.0), stage)

func _end_yoo_shield(broken: bool) -> void:
	yoo_shield_t = 0.0
	yoo_shield_hp = 0
	if player != null and is_instance_valid(player):
		if player.has_method("hide_yoo_shield"):
			player.hide_yoo_shield()
		if player.invuln > 0.0:
			player.invuln = 0.0
	if ui != null and broken:
		ui.toast("[THE SHIELD HAS BROKEN.]", Color(0.75, 0.85, 0.95))
	_dbg("[GATES] YOO_SHIELD_END %s" % ("break" if broken else "timeout"))

# ---------------- Skills ----------------

func skill_unlocked(id: String) -> bool:
	if test_mode:
		return true
	# 5.9: Shadow Command is the Shadow Monarch's from the moment the class is set
	if id == "command" and ClassTable.command_own(class_id(), class_stage()):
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
			_dbg("[GATES] SKILL_UNLOCKED %s" % id)
	if found > 0:
		SaveData.save_data(save)
	_check_hunters(announce)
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
	# 7.1: per-skill cooldown timers are gone - skills are gated by stamina (and spend mana).
	return 0.0

func stamina_max() -> float:
	return STAMINA_MAX

func mana_max() -> float:
	return MANA_MAX

func _skill_cost_mult(id: String) -> float:
	var cdr: float = clamp(float(save["int"]) * 0.008, 0.0, 0.3)
	var lv: int = skill_level(id)
	var extra: float = set_bonus_val("cdr") + float(leader_buffs().get("mp", 0.0))
	var m: float = (1.0 - cdr) * (1.0 - 0.04 * float(lv - 1)) * max(0.4, 1.0 - extra) * challenge_cd()
	if id == second_charge_slot():
		# Ruler's Vessel final stage: the first skill costs half stamina (two uses for one)
		m *= 0.5
	return clamp(m, 0.2, 2.0)

func skill_stamina_cost(id: String) -> int:
	if not SKILL_INFO.has(id):
		return 0
	var base_cost: float = float(SKILL_INFO[id]["cd"]) * 2.0 * _skill_cost_mult(id)
	var out: float = ClassTable.stamina_cost(class_id(), id, base_cost, class_stage())
	return max(4, int(ceil(out)))

func skill_mana_cost(id: String) -> int:
	if not SKILL_INFO.has(id):
		return 0
	var base_cost: float = float(SKILL_INFO[id]["cd"]) * 0.55 * _skill_cost_mult(id)
	return max(2, int(ceil(base_cost)))

func skill_cost_text(id: String) -> String:
	return "ST %d  ·  MANA %d" % [skill_stamina_cost(id), skill_mana_cost(id)]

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
		# 4.0 Part 2: a maxed skill awakens; upgrading again ascends its rune rarity with Traces
		return ascend_rune(id)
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
		if lv + 1 >= SKILL_LV_MAX:
			ui.banner("SKILL AWAKENED - %s" % str(SKILL_INFO[id]["name"]).to_upper(), Color(1.0, 0.86, 0.45), 1.8)
		ui.refresh_menu()
	if audio != null:
		audio.play("rune" if lv + 1 >= SKILL_LV_MAX else "levelup", 1.15, 0.7)
	_dbg("[GATES] SKILLUP %s %d" % [id, lv + 1])
	return true

func use_ultimate() -> bool:
	if state != "gate" or player == null or not player.alive:
		return false
	if class_offer_on:
		return false
	if ult_seq_active:
		return false
	if ult_sealed:
		if ui != null:
			ui.toast("ULTIMATE SEALED UNTIL THE FIRST BOSS", Color(0.82, 0.9, 1.0))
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
	# 4.0 Part 2: 6 ramping shadow slashes + one finisher, 7.5x ATK in total (was 4.2x)
	var power: float = float(derived_stats()["power"])
	var total_dmg: float = player.atk * 7.5 * power
	ult_slash_base = total_dmg * 0.07
	ult_dmg_slash = ult_slash_base
	ult_dmg_final = total_dmg * 0.62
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
	_tut_event("ult")
	_dbg("[GATES] ULT_SEQ %d" % ult_seq_points.size())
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
	Fx.star_flash(world, player.global_position + Vector3(0.0, 1.2, 0.0), Color(0.86, 0.7, 1.0), 0.55, 0.16)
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
	# 4.0 Part 2: the ultimate ramps - every slash in the sequence hits harder than the last
	var ramp: float = 0.6 + 0.15 * float(idx)
	var slash_dmg: float = ult_slash_base * ramp
	cam_shake = max(cam_shake, 0.22 + 0.05 * float(idx))
	if tgt != null and is_instance_valid(tgt) and tgt.alive:
		damage_enemy(tgt, slash_dmg, false, player.global_position, "ult", false)
	_dbg("[GATES] ULT_SLASH %d x%.2f dmg=%d" % [idx + 1, ramp, int(round(slash_dmg))])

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
			_dbg("[GATES] ULT_FINISHER")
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
	Fx.shockwave(world, c, Color(0.7, 0.42, 1.0), 7.0, 0.55)
	Fx.star_flash(world, c + Vector3(0.0, 1.8, 0.0), Color(0.95, 0.86, 1.0), 2.4, 0.42)
	Fx.impact_star(world, c + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.86, 0.55), 2.0, 0.3)
	Fx.spark_burst(world, c + Vector3(0.0, 1.2, 0.0), Color(0.85, 0.7, 1.0), Vector3(0, 1, 0), 26, 1.8)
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
	_dbg("[GATES] ULT %d" % hit_n)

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
	if class_offer_on:
		return
	if class_gate and id == "command":
		return
	if not skill_unlocked(id):
		if ui != null:
			ui.toast("LOCKED - %s" % skill_unlock_text(id), Color(1.0, 0.72, 0.45))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		_dbg("[GATES] SKILL_LOCKED %s" % id)
		return
	if ult_seq_active or pending_skill_id != "":
		return
	var scost: int = skill_stamina_cost(id)
	var mcost: int = skill_mana_cost(id)
	if stamina + 0.001 < float(scost):
		if ui != null:
			ui.toast("[NOT ENOUGH STAMINA]", Color(1.0, 0.72, 0.45))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		_dbg("[GATES] SKILL_NO_STAMINA %s" % id)
		return
	if mana + 0.001 < float(mcost):
		if ui != null:
			ui.toast("[NOT ENOUGH MANA]", Color(0.6, 0.78, 1.0))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		_dbg("[GATES] SKILL_NO_MANA %s" % id)
		return
	stamina = max(0.0, stamina - float(scost))
	mana = max(0.0, mana - float(mcost))
	bump_event("skill_use")
	_tut_event("skill")
	var acc: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	var cdur: float = 0.3
	if id == "dash":
		cdur = 0.18
	elif id == "stealth":
		cdur = 0.24
	elif id == "rush":
		cdur = 0.28
	elif id == "ruler":
		cdur = 0.32
	elif id == "frost":
		cdur = 0.34
	elif id == "bloodlust":
		cdur = 0.38
	elif id == "command":
		cdur = 0.4
	elif id == "domain":
		cdur = 0.44
	var cast_col: Color = acc
	if id == "frost":
		cast_col = Color(0.6, 0.9, 1.0)
	elif id == "bloodlust":
		cast_col = Color(1.0, 0.3, 0.32)
	elif id == "domain":
		cast_col = Color(0.66, 0.42, 1.0)
	player.cast_t = cdur
	player.cast_dur = cdur
	player.cast_style = id
	pending_skill_id = id
	pending_skill_t = cdur
	Fx.cast_windup(world, player.global_position, cast_col, 2.4, cdur)
	Fx.aura_ring(world, player.global_position, cast_col, 1.7, cdur + 0.16)
	if audio != null:
		audio.play("dash", 1.3, 0.3)
	_dbg("[GATES] SKILL_CAST %s" % id)

func _apply_skill(id: String) -> void:
	if state != "gate" or player == null or not is_instance_valid(player) or not player.alive:
		return
	if not SKILL_INFO.has(id):
		return
	var lv: int = skill_level(id)
	var maxed: bool = lv >= SKILL_LV_MAX
	var rar_id: int = cur_rune_rarity(id)
	var rmult: float = rune_power_mult(id) * (1.2 if maxed else 1.0)
	var power: float = float(derived_stats()["power"]) * rmult * ClassTable.skill_dmg(class_id(), class_stage())
	var ip: float = float(save["int"])
	cur_skill_id = id
	var rfx0: String = skill_rune_fx(id)
	if rfx0 == "heal":
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.18)
		Fx.ring_pulse(world, player.global_position, Color(1.0, 0.92, 0.6), 2.2, 0.4)
	elif rfx0 == "crit":
		player.crit_buff_t = 6.0
	elif rfx0 == "speed":
		player.bloodlust_t = max(player.bloodlust_t, 4.0)
	elif rfx0 == "shield":
		for s in shadows:
			if is_instance_valid(s) and s.alive:
				s.shield_max = max(float(s.shield_max), float(s.max_hp) * 0.45)
				s.shield_hp = max(float(s.shield_hp), float(s.shield_max))
	if skill_element(id) != "none":
		Fx.element_burst(world, player.global_position, Combat.element_color(skill_element(id)), 2.2)
	var rcol: Color = Combat.rune_rarity_color(rar_id)
	if maxed:
		Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), 4.4, 0.5)
		Fx.star_flash(world, player.global_position + Vector3(0.0, 1.8, 0.0), rcol, 1.1, 0.3)
	if rar_id >= 2:
		Fx.ring_pulse(world, player.global_position, rcol, 3.2, 0.42)
	if id == "ruler":
		cam_shake = 0.4
		punch_fov(1.6)
		var rad: float = 11.0 + float(lv - 1) * 1.0 + (2.5 if maxed else 0.0)
		Fx.ring_pulse(world, player.global_position, Color(0.4, 0.85, 1.0), rad, 0.5)
		Fx.ring_pulse(world, player.global_position, Color(0.75, 0.95, 1.0), rad * 0.62, 0.4)
		Fx.ground_crack(world, player.global_position, Color(0.4, 0.85, 1.0), rad * 0.55, 0.6)
		Fx.shockwave(world, player.global_position, Color(0.45, 0.88, 1.0), rad * 0.8, 0.42)
		Fx.impact_star(world, player.global_position + Vector3(0.0, 1.2, 0.0), Color(0.8, 0.96, 1.0), 1.2, 0.22)
		if maxed:
			Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), rad * 1.12, 0.55)
		if audio != null:
			audio.play("ruler", 1.0, 0.85)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var to: Vector3 = player.global_position - e.global_position
				to.y = 0.0
				var d: float = to.length()
				if d < rad and d > 0.5:
					e.knock += to.normalized() * 16.0
					damage_enemy(e, (18.0 + ip * 1.5 + float(lv - 1) * 7.0 + (6.0 if maxed else 0.0)) * power, false, player.global_position, "skill", true)
		_dbg("[GATES] SKILL ruler")
	elif id == "stealth":
		var sdur: float = 4.0 + 0.8 * float(lv - 1) + (1.6 if maxed else 0.0)
		player.start_stealth(sdur)
		Fx.smoke_rise(world, player.global_position, 14)
		Fx.ring_pulse(world, player.global_position, Color(0.6, 0.9, 1.0), 2.6, 0.45)
		Fx.star_flash(world, player.global_position + Vector3(0.0, 1.2, 0.0), Color(0.6, 0.9, 1.0), 0.8, 0.26)
		if maxed:
			Fx.afterimage(world, player.global_position, player.rotation.y, Color(1.0, 0.86, 0.45), 0.55)
		if audio != null:
			audio.play("stealth", 1.0, 0.8)
		_dbg("[GATES] SKILL stealth")
	elif id == "dash":
		var dir: Vector3 = player.facing()
		var from: Vector3 = player.global_position
		var dd: float = 6.5 + 0.5 * float(lv - 1) + (1.5 if maxed else 0.0)
		var to_pos: Vector3 = from + dir * dd
		if Vector2(to_pos.x, to_pos.z).length() > 14.0:
			var n: Vector3 = Vector3(to_pos.x, 0, to_pos.z).normalized() * 14.0
			to_pos = Vector3(n.x, 0, n.z)
		player.global_position = Vector3(to_pos.x, 0.0, to_pos.z)
		player.invuln = max(player.invuln, 0.55)
		if not test_mode:
			var nimg: int = 5 if maxed else 3
			for k in range(nimg):
				var fp: Vector3 = from.lerp(Vector3(to_pos.x, 0.0, to_pos.z), float(k + 1) / float(nimg + 1))
				Fx.afterimage(world, fp, player.rotation.y, Color(1.0, 0.86, 0.45) if maxed else Color(0.35, 0.8, 1.0), 0.34)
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
					damage_enemy(e, player.atk * (0.8 + 0.2 * float(lv - 1) + (0.3 if maxed else 0.0)) * power, false, from, "skill", true)
		Fx.ring_pulse(world, from, Color(0.4, 0.9, 1.0), 2.4, 0.3)
		Fx.ring_pulse(world, player.global_position, Color(0.4, 0.9, 1.0), 2.4, 0.3)
		Fx.slash_arc(world, from + dir * 2.2, dir, Color(0.55, 0.95, 1.0), 3.0, 55.0, 0.26, 0.0)
		Fx.slash_arc(world, player.global_position - dir * 0.4, dir, Color(0.8, 0.97, 1.0), 2.2, 90.0, 0.22, -0.4)
		Fx.wind_lines(world, from, dir, Color(0.55, 0.95, 1.0), 0.28, 6)
		Fx.dust_puff(world, from, 8)
		punch_fov(0.9)
		_dbg("[GATES] SKILL dash")
	elif id == "bloodlust":
		player.bloodlust_t = 6.0 + 1.0 * float(lv - 1) + (2.0 if maxed else 0.0)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				e.apply_fear(6.0 + 1.0 * float(lv - 1) + (2.0 if maxed else 0.0))
		Fx.ring_pulse(world, player.global_position, Color(1.0, 0.2, 0.25), 8.0, 0.5)
		Fx.ground_crack(world, player.global_position, Color(1.0, 0.25, 0.3), 3.4, 0.6)
		Fx.shockwave(world, player.global_position, Color(1.0, 0.24, 0.28), 7.5, 0.5)
		Fx.star_flash(world, player.global_position + Vector3(0.0, 1.5, 0.0), Color(1.0, 0.45, 0.42), 1.1, 0.3)
		if maxed:
			Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), 10.5, 0.55)
		punch_fov(1.4)
		if audio != null:
			audio.play("bloodlust", 1.0, 0.85)
		_dbg("[GATES] SKILL bloodlust")
	elif id == "rush":
		var base_dir: Vector3 = player.facing()
		var cnt: int = mini(6 + (lv - 1) + (3 if rfx0 == "multi" else 0) + (2 if maxed else 0), 15)
		for i in range(cnt):
			var ang: float = (float(i) - float(cnt - 1) * 0.5) * 0.15
			var d2: Vector3 = base_dir.rotated(Vector3.UP, ang)
			spawn_player_projectile(player.global_position + Vector3(0, 1.1, 0) + d2 * 0.8, d2 * 24.0, player.atk * (0.7 + 0.08 * float(lv - 1)) * power, d2, skill_element(id))
		Fx.wind_lines(world, player.global_position, base_dir, Color(0.6, 0.95, 1.0), 0.24, 4)
		Fx.star_flash(world, player.global_position + base_dir * 0.8 + Vector3(0.0, 1.1, 0.0), Color(0.7, 0.95, 1.0), 0.6, 0.2)
		if audio != null:
			audio.play("rush", 1.0, 0.8)
		_dbg("[GATES] SKILL rush")
	elif id == "domain":
		if domain_node != null and is_instance_valid(domain_node):
			domain_node.queue_free()
		domain_radius = 7.0 + 0.7 * float(lv - 1) + (1.5 if maxed else 0.0)
		domain_node = _make_domain_visual(domain_radius)
		Fx.pillar_burst(world, player.global_position, Color(0.65, 0.42, 1.0), domain_radius * 0.55, 9.0, 0.9)
		Fx.ground_crack(world, player.global_position, Color(0.65, 0.42, 1.0), domain_radius * 0.8, 0.9)
		Fx.shockwave(world, player.global_position, Color(0.66, 0.42, 1.0), domain_radius, 0.55)
		Fx.star_flash(world, player.global_position + Vector3(0.0, 1.6, 0.0), Color(0.85, 0.72, 1.0), 1.3, 0.34)
		punch_fov(2.2)
		domain_timer = 6.0 + 0.8 * float(lv - 1) + (1.5 if maxed else 0.0)
		domain_tick = 0.0
		if maxed:
			Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), domain_radius * 1.08, 0.6)
		if audio != null:
			audio.play("domain", 1.0, 0.85)
		_dbg("[GATES] SKILL domain")
	elif id == "command":
		var cmd_dur: float = 8.0 + 0.8 * float(lv - 1) + (2.0 if maxed else 0.0) + ClassTable.command_dur_add(class_id(), class_stage())
		var cmd_mult: float = 1.30 + 0.07 * float(lv - 1) + (0.15 if maxed else 0.0) + ClassTable.command_mult_add(class_id(), class_stage())
		var acc_c: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
		Fx.ring_pulse(world, player.global_position, Color(0.55, 0.92, 1.0), 6.2, 0.5)
		Fx.ring_pulse(world, player.global_position, acc_c, 3.6, 0.4)
		Fx.ground_crack(world, player.global_position, acc_c, 3.0, 0.6)
		Fx.aura_ring(world, player.global_position, Color(0.6, 0.95, 1.0), 3.0, 0.55)
		Fx.telegraph_arc(world, player.global_position, player.facing(), 4.4, 150.0, Color(0.6, 0.95, 1.0), 0.42)
		punch_fov(1.5)
		cam_shake = max(cam_shake, 0.35)
		if ui != null:
			ui.banner("SHADOWS, STRIKE", Color(1.0, 0.86, 0.45) if maxed else Color(0.6, 0.95, 1.0), 1.1)
		if audio != null:
			audio.play("ruler", 1.15, 0.8)
		var commanded: int = 0
		var focus_tgt = null
		if ClassTable.commands_focus(class_id(), class_stage()):
			focus_tgt = monarch_command_target()
		for s in shadows:
			if is_instance_valid(s) and s.alive and not s.rising:
				if focus_tgt != null and is_instance_valid(focus_tgt) and focus_tgt.alive:
					s.issue_command(focus_tgt, cmd_dur, cmd_mult)
				else:
					s.issue_command(get_shadow_target(s), cmd_dur, cmd_mult)
				commanded += 1
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				if e.global_position.distance_to(player.global_position) < 5.6:
					e.apply_slow(0.8)
					damage_enemy(e, (10.0 + ip * 0.8 + float(lv - 1) * 4.0) * power, false, player.global_position, "skill", true)
		_dbg("[GATES] COMMAND %d" % commanded)
		_dbg("[GATES] SKILL command")
	elif id == "frost":
		# 3.9: Frost Nova - ice ring that damages and chills everything nearby
		var frad: float = 4.6 + 0.5 * float(lv - 1) + (1.2 if maxed else 0.0)
		var fcol: Color = Color(0.6, 0.9, 1.0)
		Fx.frost_burst(world, player.global_position, frad, 0.7)
		if maxed:
			Fx.frost_burst(world, player.global_position, frad * 0.68, 0.55, Color(1.0, 0.88, 0.5))
			Fx.ring_pulse(world, player.global_position, Color(1.0, 0.86, 0.45), frad * 1.05, 0.5)
		Fx.ground_crack(world, player.global_position, fcol, frad * 0.8, 0.8)
		Fx.shockwave(world, player.global_position, Color(0.85, 0.96, 1.0), frad, 0.5)
		Fx.aura_ring(world, player.global_position, fcol, 2.0, 0.5)
		punch_fov(1.8)
		cam_shake = max(cam_shake, 0.45)
		var fslow: float = 2.4 + 0.3 * float(lv - 1) + (0.8 if maxed else 0.0)
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				var fd: float = e.global_position.distance_to(player.global_position)
				if fd < frad:
					e.apply_slow(fslow)
					damage_enemy(e, (24.0 + ip * 1.2 + float(lv - 1) * 6.0) * power, false, player.global_position, "skill", true)
		if audio != null:
			audio.play("skill", 1.15, 0.85)
		_dbg("[GATES] SKILL frost")
	cur_skill_id = ""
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
	var dmg: float = (20.0 + 6.0 * float(skill_level("domain") - 1)) * (1.2 if skill_level("domain") >= SKILL_LV_MAX else 1.0) * rune_power_mult("domain") * float(derived_stats()["power"])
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

func spawn_shadow_node(rec: Dictionary, pos: Vector3, rising: bool, adopt_rig: Dictionary = {}) -> void:
	var sh = ShadowScript.new()
	world.add_child(sh)
	var scls: String = Combat.shadow_class(int(rec.get("gate", 0)))
	var tier_v: int = int(rec.get("tier", 1))
	sh.setup(self, tier_v, float(rec.get("atk", 12.0)) * squad_bonus() * shadow_train_bonus() * 1.25, str(rec.get("name", "Shadow Soldier")), "shadow", int(clamp(int(rec.get("gate", 0)), 0, 5)), shadow_evo(rec), scls, int(Combat.promo_for_tier(tier_v)), int(rec.get("qual", 0)), int(rec.get("grade", 0)))
	sh.sid = int(rec.get("sid", 0))
	var used: Array = []
	for o in shadows:
		if is_instance_valid(o) and not o.is_temp and o.alive and not o.rising:
			used.append(int(o.slot_idx))
	var slot_i: int = 0
	for k in range(4):
		if not used.has(k):
			slot_i = k
			break
	sh.slot_idx = slot_i
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	if not rising:
		sh.rising = false
		sh.rise_t = 0.0
		sh.model["root"].position.y = 0.0
	if not adopt_rig.is_empty():
		sh.adopt_rig(adopt_rig)
	else:
		# 6.4: the dead enemy's recorded scale stands again (true size, as 6.2) so a boss
		# that yielded a giant stays a giant shadow; Shadow.measure_size re-reads its size
		var sz_v2: float = float(rec.get("scale", 1.0))
		if sz_v2 > 0.01 and absf(sz_v2 - 1.0) > 0.02:
			var rr_v = sh.model.get("root")
			if rr_v != null and is_instance_valid(rr_v) and rr_v is Node3D:
				(rr_v as Node3D).scale = (rr_v as Node3D).scale * sz_v2
				if sh.has_method("measure_size"):
					sh.measure_size()
	shadows.append(sh)
	if state == "gate" and not class_gate and not sh.is_temp:
		if squad_anim == "" and not sh.rising and not bool(sh.get("pool_rising")):
			squad_out = true

func _normalize_shadows() -> void:
	var arr: Array = save["shadows"]
	var cap: int = shadow_army_cap()
	var actives: Array = []
	for i in range(arr.size()):
		if int(arr[i].get("active", 0)) == 1:
			actives.append(i)
	if actives.size() > cap:
		actives.sort_custom(func(a, b): return float(arr[a]["atk"]) < float(arr[b]["atk"]))
		while actives.size() > cap:
			var idx: int = int(actives.pop_front())
			if idx >= 0 and idx < arr.size():
				arr[idx]["active"] = 0

func _extract_shadow_at(pos: Vector3) -> Dictionary:
	if class_gate:
		# 7.0: Igris, the Blood-Red Commander, rises as a Lv.7 Knight shadow
		sid_counter = int(Time.get_ticks_msec() % 100000) + sid_counter
		var ig: Dictionary = {"sid": sid_counter, "name": "Igris", "named": true, "grade": 2, "tier": 7, "atk": 58.0 + float(save["level"]) * 1.5, "gate": 3, "active": 1, "qual": 3, "scale": 1.15, "kind": "igris", "level": 7}
		if ui != null:
			ui.banner("ARISE - IGRIS", Color(0.72, 0.52, 1.0), 1.8)
			ui.toast("IGRIS  -  KNIGHT GRADE  -  Lv.7  -  LEGENDARY", Color(0.95, 0.85, 0.5))
		save["shades"] = int(save.get("shades", 0)) + 6
		_dbg("[GATES] SHADOW_NAME Igris")
		_dbg("[GATES] SHADOW_GRADE 2")
		_dbg("[GATES] ARISE_IGRIS lv7 knight")
		(save["shadows"] as Array).append(ig)
		_normalize_shadows()
		SaveData.save_data(save)
		var active_ids_i: Array = []
		for a in _active_shadow_records():
			active_ids_i.append(int(a.get("sid", 0)))
		for sh in shadows:
			if is_instance_valid(sh) and not sh.is_temp:
				if not active_ids_i.has(int(sh.sid)):
					Fx.smoke_rise(world, sh.global_position, 12)
					sh.queue_free()
		for a in _active_shadow_records():
			if int(a.get("sid", 0)) == int(ig["sid"]):
				return ig
		return {}
	var tier: int = 1 + selected_gate
	var qi: int = _roll_shadow_quality()
	var grade_i: int = _roll_shadow_grade(qi)
	var sh_name: String = _draw_shadow_name(selected_gate)
	var atk_v: float = (14.0 + float(selected_gate) * 6.0 + float(save["level"]) * 1.2) * float(Combat.SHADOW_QUAL_MULT[qi])
	sid_counter = int(Time.get_ticks_msec() % 100000) + sid_counter
	# 4.1: keep the dead enemy's size and kind on the record, so a giant stays a
	# giant after a reload instead of rebuilding as a normal-sized soldier
	var sz_v: float = 1.0
	var kind_v: String = ""
	if arise_body != null and is_instance_valid(arise_body):
		kind_v = str(arise_body.get("kind"))
		var rm_v = arise_body.get("model")
		if typeof(rm_v) == TYPE_DICTIONARY and (rm_v as Dictionary).has("root"):
			var rt_v = (rm_v as Dictionary)["root"]
			if rt_v != null and is_instance_valid(rt_v) and rt_v is Node3D:
				sz_v = (rt_v as Node3D).global_transform.basis.get_scale().y
	var rec: Dictionary = {"sid": sid_counter, "name": sh_name, "named": true, "grade": grade_i, "tier": tier, "atk": atk_v, "gate": selected_gate, "active": 1, "qual": qi, "scale": sz_v, "kind": kind_v}
	var arr: Array = save["shadows"]
	if ui != null:
		ui.banner("ARISE - %s" % sh_name.to_upper(), Combat.SHADOW_QUAL_COLORS[qi], 1.6)
		ui.toast("%s  -  %s GRADE  -  %s QUALITY" % [sh_name.to_upper(), str(Combat.SHADOW_GRADE_NAMES[grade_i]).to_upper(), str(Combat.SHADOW_QUAL_NAMES[qi]).to_upper()], Combat.SHADOW_QUAL_COLORS[qi])
	save["shades"] = int(save.get("shades", 0)) + 4 + selected_gate
	_dbg("[GATES] ARISE_QUALITY %s" % str(Combat.SHADOW_QUAL_NAMES[qi]))
	_dbg("[GATES] SHADOW_NAME %s" % sh_name)
	_dbg("[GATES] SHADOW_GRADE %d" % grade_i)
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
		return rec
	return {}

func on_shadow_ready(s) -> void:
	_dbg("[GATES] SHADOW_READY")

func on_shadow_died(s) -> void:
	Fx.smoke_rise(world, s.global_position, 12)
	_dbg("[GATES] SHADOW_DOWN")

func shadow_hit(s, e, atk_v: float, crit: bool = false) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	var evo: int = int(s.evo) if s != null else 0
	var mult: float = (1.0 + 0.4 * float(evo)) * (1.0 + float(save["int"]) * 0.02)
	damage_enemy(e, atk_v * mult, crit, s.global_position, "shadow", true, "dark")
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
	_dbg("[GATES] SHADOW_LEAP")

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

func shadow_cast(s, target, dmg_v: float, cls: String) -> void:
	if s == null or not is_instance_valid(s) or not s.alive:
		return
	if target == null or not is_instance_valid(target) or not target.alive:
		return
	var from: Vector3 = s.global_position + Vector3(0.0, 1.3, 0.0)
	var to: Vector3 = target.global_position + Vector3(0.0, 1.0, 0.0)
	var dir: Vector3 = to - from
	dir.y = 0.0
	if dir.length() < 0.1:
		return
	dir = dir.normalized()
	var mult: float = 1.0 + float(save["int"]) * 0.02
	if cls == "mage":
		mage_alt = not mage_alt
		var col: Color = Color(0.62, 0.38, 1.0)
		if mage_alt:
			spawn_player_projectile(from, dir * 17.0, dmg_v * mult, dir, "dark")
			if not test_mode and world != null:
				Fx.element_burst(world, from, col, 1.2)
		else:
			var cpos: Vector3 = Vector3(target.global_position.x, 0.2, target.global_position.z)
			if world != null:
				Fx.element_burst(world, cpos, col, 2.8)
			for o in enemies:
				if is_instance_valid(o) and o.alive:
					if o.global_position.distance_to(target.global_position) <= 2.8:
						damage_enemy(o, dmg_v * mult * 0.9, false, s.global_position, "shadow", true, "dark")
		_dbg("[GATES] SHADOW_CAST mage")
	else:
		spawn_player_projectile(from, dir * 27.0, dmg_v * mult, dir, "wind")
		_dbg("[GATES] SHADOW_CAST ranger")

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
	var old_promo: int = Combat.promo_for_tier(int(rec.get("tier", 1)))
	rec["tier"] = int(rec.get("tier", 1)) + 1
	rec["atk"] = roundf(float(rec.get("atk", 10.0)) * 1.08 + 6.0)
	bump_event("upgrade_shadow")
	bump_event("upgrade_any")
	var new_promo: int = Combat.promo_for_tier(int(rec["tier"]))
	if new_promo > old_promo:
		bump_event("shadow_promo")
		if ui != null:
			ui.banner("PROMOTED - %s" % str(Combat.SHADOW_PROMOS[new_promo]).to_upper(), Color(1.0, 0.86, 0.45), 1.8)
			var sk: String = str(Combat.SHADOW_PROMO_SKILLS[new_promo])
			if sk != "":
				ui.toast("%s: %s" % [str(rec.get("name", "Shadow")), sk], Color(1.0, 0.86, 0.45))
		if audio != null:
			audio.play("milestone", 1.0, 0.8)
		_dbg("[GATES] SHADOW_PROMO %d %s" % [idx, str(Combat.SHADOW_PROMOS[new_promo])])
	SaveData.save_data(save)
	if ui != null:
		ui.toast("%s upgraded to tier %d" % [str(rec.get("name", "Shadow")), int(rec["tier"])], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.1, 0.7)
	_dbg("[GATES] SHADOWUP %d %d" % [idx, int(rec["tier"])])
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
		_dbg("[GATES] SHADOW_REST %d" % idx)
		return true
	var act: int = 0
	for r in arr:
		if int(r.get("active", 0)) == 1:
			act += 1
	var cap: int = shadow_army_cap()
	if act >= cap:
		if ui != null:
			ui.toast("%d shadows active - rest one first" % cap, Color(1.0, 0.7, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	rec["active"] = 1
	bump_event("shadow_toggle")
	SaveData.save_data(save)
	_dbg("[GATES] SHADOW_ACTIVE %d" % idx)
	return true

func shadow_train_lv() -> int:
	return int(clamp(int(save.get("shadow_train", 0)), 0, 15))

func shadow_train_bonus() -> float:
	return 1.0 + 0.10 * float(shadow_train_lv())

func shadow_train_hp_bonus() -> float:
	return 1.0 + 0.12 * float(shadow_train_lv())

func shadow_train_cost() -> int:
	var lv: int = shadow_train_lv()
	if lv >= 15:
		return 0
	return 120 * (lv + 1)

func shadow_train_btn_text() -> String:
	var lv: int = shadow_train_lv()
	if lv >= 15:
		return "TRAINING MAXED"
	return "TRAIN SHADOWS Lv %d  (%dg)" % [lv, shadow_train_cost()]

func upgrade_shadow_train() -> bool:
	var lv: int = shadow_train_lv()
	if lv >= 15:
		if ui != null:
			ui.toast("Shadow training is maxed", Color(1.0, 0.85, 0.45))
		return false
	var cost: int = shadow_train_cost()
	if int(save["gold"]) < cost:
		if ui != null:
			ui.toast("Need %d gold for shadow training" % cost, Color(1.0, 0.6, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["gold"] = int(save["gold"]) - cost
	save["shadow_train"] = lv + 1
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("Shadow training Lv %d: shadows +%d%% ATK, +%d%% HP" % [lv + 1, int(round((shadow_train_bonus() - 1.0) * 100.0)), int(round((shadow_train_hp_bonus() - 1.0) * 100.0))], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.25, 0.7)
	_dbg("[GATES] SHADOW_TRAIN lv%d" % (lv + 1))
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
	_dbg("[GATES] SQUAD lv%d" % (lv + 1))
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
		_dbg("[GATES] BOSS_PHASE3")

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
	_dbg("[GATES] BOSS_PHASE2")

# ---------------- Projectiles ----------------

func spawn_enemy_projectile(pos: Vector3, vel: Vector3, atk_v: float, owner_node, life_v: float = -1.0) -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	var col: Color = Color(0.4, 0.8, 1.0)
	if gate.has("accent"):
		col = gate["accent"]
	p.setup(self, "enemy", atk_v, vel, col, owner_node)
	if life_v > 0.0:
		p.life = life_v
	p.global_position = pos
	projectiles.append(p)

func spawn_player_projectile(pos: Vector3, vel: Vector3, dmg: float, dir: Vector3, element: String = "") -> void:
	var p = ProjectileScript.new()
	world.add_child(p)
	var pcol: Color = Color(0.5, 0.95, 1.0)
	if element != "":
		pcol = Combat.element_color(element)
	p.setup(self, "player", dmg, vel, pcol, player)
	p.element = element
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

func damage_enemy_with_projectile(e, dmg: float, pos: Vector3, element: String = "") -> void:
	damage_enemy(e, dmg, false, pos, "player", true, element)

# ---------------- ARISE & gate completion ----------------

func _arise_roll() -> bool:
	# 7.0: each try is a fresh dice roll (a d6); 4, 5 or 6 passes. No fixed chance stored.
	var die: int = rng.randi_range(1, 6)
	_dbg("[GATES] ARISE_ROLL %d" % die)
	return die >= 4

func _arise_exhausted() -> void:
	# 7.0: the third failed try - the boss is not extracted
	arise_pending = false
	_clear_arise_prompt()
	_clear_arise_holo()
	class_gate_armed = false
	_dbg("[GATES] ARISE_FAILED_ALL")
	if class_gate:
		class_quest_phase = "arise"
		class_quest_trial_pending = 0.35 if test_mode else 0.9
	elif not gate_exit_on:
		_show_gate_exit()

func on_arise_tapped() -> void:
	if class_offer_on or class_quest_results_on:
		return
	if not arise_pending:
		return
	if not _arise_roll():
		arise_tries_left = max(arise_tries_left - 1, 0)
		# the exact manga line, never translated
		var fail_line: String = "Failed. %d tries left" % arise_tries_left
		_dbg("[GATES] ARISE_FAIL %d" % arise_tries_left)
		if ui != null:
			ui.show_system_message(fail_line, 1.8, false)
		if arise_tries_left <= 0:
			_arise_exhausted()
		return
	arise_pending = false
	_clear_arise_prompt()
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
	_build_arise_holo(arise_pos)
	_dbg("[GATES] ARISE_CINE")
	cam_shake = max(cam_shake, 0.7)
	var rec: Dictionary = _extract_shadow_at(arise_pos)
	_start_arise_body_cine(rec)
	bump_event("arise")
	if audio != null:
		audio.play("rise", 0.9, 0.85)
	_dbg("[GATES] ARISE_DONE")
	# 6.0: the gate no longer auto-completes after ARISE - the player stays in the room
	# (free roam) until they press the exit hologram (class gate: the class offer follows).
	arise_done_pending = true

func _start_arise_cine(pos: Vector3) -> void:
	_cleanup_arise_cine()
	# 3.9: the hunter raises the hand for the arise
	if player != null and is_instance_valid(player) and player.alive:
		player.attack_anim = 0.0
		player.cast_t = 1.15
		player.cast_dur = 1.15
		player.cast_style = "arise"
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
	# 4.1: cleanup above reset the flag; re-arm the 3D monarch sequence for this ARISE
	arise_cine_active = true
	arise_cine_step = 0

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

# 4.1: ARISE body cinematic. The fallen boss stays on the ground; its own meshes lift
# off the body as a cyan ghost, gather motes, cross to a point in front of the hunter
# and resolve into the shadow, which kneels and stands. On finish the copied rig joins
# the squad as the new shadow soldier.
func holds_boss_corpse(e) -> bool:
	if e == null or e != arise_body:
		return false
	return arise_pending or arise_cine_node != null

func _find_arise_body():
	for e in enemies:
		if is_instance_valid(e) and bool(e.get("dead")) and bool(e.get("boss")):
			return e
	return null

func _start_arise_body_cine(rec: Dictionary) -> void:
	if rec.is_empty():
		return
	var e = arise_body
	if e == null or not is_instance_valid(e):
		e = _find_arise_body()
	var body_root = null
	var em: Dictionary = {}
	if e != null and is_instance_valid(e):
		var m_v = e.get("model")
		if typeof(m_v) == TYPE_DICTIONARY:
			em = m_v
			body_root = em.get("root")
	if body_root == null or not is_instance_valid(body_root) or not (body_root is Node3D):
		# no corpse to draw from: the soldier still rises where the boss fell
		spawn_shadow_node(rec, arise_pos, true)
		Fx.smoke_rise(world, arise_pos, 26)
		return
	var cine = AriseCineScript.new()
	world.add_child(cine)
	cine.global_position = Vector3.ZERO
	cine.setup(body_root, player, em)
	var h_v: float = float(em.get("height", 1.7))
	cine.finished.connect(_on_arise_body_cine_finished.bind(cine, rec, e, h_v))
	arise_cine_node = cine
	_dbg("[GATES] ARISE_GHOST")

func _on_arise_body_cine_finished(cine, rec: Dictionary, e, h_v: float) -> void:
	if arise_cine_node == cine:
		arise_cine_node = null
	var pos: Vector3 = arise_pos
	var rig_md: Dictionary = {}
	if cine != null and is_instance_valid(cine):
		rig_md = cine.shadow_model()
		var at_v = rig_md.get("root")
		if at_v != null and is_instance_valid(at_v) and (at_v is Node3D):
			pos = (at_v as Node3D).global_position
		if not rig_md.is_empty():
			rig_md["height"] = h_v
	if not rec.is_empty():
		spawn_shadow_node(rec, pos, false, rig_md)
		_dbg("[GATES] ARISE_GHOST_DONE")
	# the cine node and the fallen body are done: drop both, keep only the shadow
	if cine != null and is_instance_valid(cine):
		cine.queue_free()
	if e != null and is_instance_valid(e):
		Fx.smoke_rise(world, e.global_position, 16)
		e.queue_free()
	if arise_body == e:
		arise_body = null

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
	if arise_cine_node != null and is_instance_valid(arise_cine_node):
		arise_cine_node.queue_free()
	arise_cine_node = null
	_clear_arise_holo()

func temp_arise_available() -> bool:
	if class_gate or class_offer_on:
		return false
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
	if class_gate or not temp_arise_available():
		return
	var rec: Dictionary = temp_queue.pop_back()
	var pos: Vector3 = rec["pos"]
	var kind_s: String = str(rec.get("kind", "melee"))
	var sh = ShadowScript.new()
	sh.is_temp = true
	world.add_child(sh)
	var tq: int = _roll_shadow_quality()
	var atk_v: float = (11.0 + float(selected_gate) * 5.0 + float(save["level"]) * 0.9) * squad_bonus() * float(Combat.SHADOW_QUAL_MULT[tq])
	var nm: String = "Risen Shaman" if kind_s == "ranged" else "Risen Goblin"
	sh.setup(self, 1 + selected_gate, atk_v, nm, kind_s, 0, 0, "knight", 0, tq)
	sh.sid = -1 - int(temp_shadows.size())
	sh.global_position = Vector3(pos.x, 0.0, pos.z)
	shadows.append(sh)
	temp_shadows.append(sh)
	_tut_event("arise")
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
	_dbg("[GATES] TEMP_ARISE")

func _finish_endless() -> void:
	if not endless:
		return
	bump_event("endless_run")
	var best: int = int(save.get("endless_best", 0))
	if endless_floor > best:
		save["endless_best"] = endless_floor
	endless = false
	SaveData.save_data(save)
	SaveData.write_backup(save)

func _endless_floor_clear(with_shadow: bool) -> void:
	if state != "gate" or player == null:
		return
	var floor_n: int = max(endless_floor, 1)
	var dr: float = difficulty_reward_mult()
	var gold_gain: int = int(round(float(gate["reward_gold"]) * (0.45 + 0.22 * float(floor_n)) * dr))
	var xp_gain: int = int(round(float(gate["reward_xp"]) * (0.45 + 0.2 * float(floor_n)) * dr))
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	run_gold += gold_gain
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
	_dbg("[GATES] ENDLESS_FLOOR %d lvls=%d" % [floor_n, lvls])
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
	gate_boss_down = false
	arise_done_pending = false
	boss_intro_t = 0.0
	wave_active = false
	wave_delay = 2.0
	wave_idx = 0
	endless_floor = floor_n + 1
	gate["waves"] = _endless_waves(endless_floor)
	_roll_curse(endless_floor)
	# 4.6: floor cleared - the next wave writes a fresh snapshot
	SaveData.clear_run()
	run_snap = {}
	if player != null and player.alive:
		var heal_frac: float = 0.05 if endless_curse_id() == "leech" else 0.12
		player.hp = min(player.max_hp, player.hp + player.max_hp * heal_frac)
	SaveData.save_data(save)
	SaveData.write_backup(save)
	_dbg("[GATES] ENDLESS %d" % endless_floor)

func _complete_gate(with_shadow: bool) -> void:
	if gate_cleared or state != "gate":
		return
	if net != null:
		net.mp_on_gate_complete(with_shadow)
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	# 4.6: gate clear ends the run - clear its snapshot
	SaveData.clear_run()
	run_snap = {}
	if extra_mode != "":
		_complete_extra(with_shadow)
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
	if reverse_on():
		dr *= 1.5
	var gold_gain: int = int(round(float(g["reward_gold"]) * dr))
	var xp_gain: int = int(round(float(g["reward_xp"]) * dr))
	var clears: Array = save["clears"]
	var was_first: bool = selected_gate >= 0 and selected_gate < clears.size() and int(clears[selected_gate]) <= 0
	clears[selected_gate] = int(clears[selected_gate]) + 1
	var first_gold: int = 0
	var first_xp: int = 0
	if was_first:
		first_gold = 40 + int(round(float(gold_gain) * 0.5))
		first_xp = int(round(float(xp_gain) * 0.5))
		gold_gain += first_gold
		xp_gain += first_xp
		_dbg("[GATES] FIRST_CLEAR %d" % selected_gate)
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
		save["stat_points"] = int(save["stat_points"]) + ng_plus()
	if selected_gate == 5 and not bool(save.get("ending_seen", false)):
		ending_pending = true
	bump_event("clear_g%d" % selected_gate)
	var lvls: int = add_xp(xp_gain)
	_check_skill_unlocks(true)
	var txt: String = "+%d gold\n+%d EXP\n%d level up(s)" % [gold_gain, xp_gain, lvls]
	if with_shadow:
		txt += "\nShadow extracted: %s" % last_boss_name
	txt += "\n\nGold: %d   Level: %d" % [int(save["gold"]), int(save["level"])]
	if was_first:
		txt += "\n\nFIRST CLEAR BONUS: +%d gold  +%d EXP" % [first_gold, first_xp]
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
	_dbg("[GATES] GATE_CLEAR")

func return_to_hub() -> void:
	if state != "gate":
		return
	if class_gate_lock_active():
		_dbg("[GATES] CLASS_LOCKED")
		return
	_to_hub_common()

func abandon_gate() -> void:
	if state != "gate":
		return
	if class_gate_lock_active():
		_dbg("[GATES] CLASS_LOCKED")
		return
	_challenge_fail()
	_to_hub_common()

func _to_hub_common() -> void:
	# 4.6: back in the hub the run is over (clear, death or abandon)
	SaveData.clear_run()
	run_snap = {}
	_finish_endless()
	_finish_tower()
	challenge_mode = ""
	challenge_mods = []
	challenge_failed_done = false
	nohit_broken = false
	_extra_reset()
	class_gate_reset()
	ult_ready_marked = false
	run_daily_pen = false
	ult_sealed = false
	kill_stack_n = 0
	_gate_timer_clear()
	state = "menu"
	get_tree().paused = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	result_pending = false
	arise_pending = false
	gate_cleared = false
	gate_boss_down = false
	arise_done_pending = false
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	cancel_qte()
	qte_cd = 0.0
	shadow_focus = null
	shadow_focus_t = 0.0
	hitstop_until = 0
	combo_hits = 0
	combo_timer = 0.0
	boss_intro_t = 0.0
	tutorial_active = false
	tutorial_mode = ""
	if ui != null and ui.has_method("set_tutorial"):
		ui.set_tutorial("")
	if ui != null and ui.has_method("hide_tutorial_card"):
		ui.hide_tutorial_card()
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
	_dbg("[GATES] MENU")
	hub_near = -1
	hub_move = Vector2.ZERO
	hub_walk_marked = false
	hub_locked_marked = -1
	if show_ending_now and ui != null:
		ui.show_ending()
	else:
		_check_rank_up_and_show()
	# 7.10: the hub tour no longer auto-starts - the first-join YES/NO prompt (show_menu) decides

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
		_dbg("[GATES] RANKUP %s" % cur)

# ---------------- Save / daily ----------------

func story_unlocked(ch: Dictionary) -> bool:
	return story_chapter_unlocked(ch)

func story_text() -> String:
	var lines: Array = []
	var unlocked: int = 0
	for ci in range(STORY_CAMPAIGN.size()):
		var d: Dictionary = STORY_CAMPAIGN[ci]
		if story_chapter_unlocked(d):
			unlocked += 1
			lines.append("CHAPTER %d - %s  (%s)" % [int(d["n"]), str(d["title"]), rank_display(str(d.get("rank", "E")))])
			lines.append(str(d.get("summary", "")))
			lines.append("")
		else:
			lines.append("CHAPTER %d - ???  (Reach %s rank)" % [int(d["n"]), rank_display(str(d.get("rank", "E")))])
			lines.append("")
	lines.insert(0, "Codex chapters unlocked: %d / %d" % [unlocked, STORY_CAMPAIGN.size()])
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
		lines.append("الصياد: مستوى %d  رتبة %s" % [int(save["level"]), rank_display()])
		lines.append("بوابات منظفة: %d" % clears)
		lines.append("أعداء مهزومون: %d" % int(save.get("total_kills", 0)))
		lines.append("الوظيفة: %s  (المرحلة %d / %d)" % [class_job_name() if class_id() != "" else "-", class_stage() + 1, ClassTable.STAGE_COUNT])
		lines.append("نقاط المكافأة: %d" % bonus_points())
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
	lines.append("Hunter: level %d  rank %s   (%d pts - %s)" % [int(save["level"]), rank_display(), rank_points(), rank_next_text()])
	lines.append("Gates cleared: %d" % clears)
	lines.append("Enemies defeated: %d" % int(save.get("total_kills", 0)))
	lines.append("Job: %s  (tier %d / %d)" % [class_job_name() if class_id() != "" else "-", class_stage() + 1, ClassTable.STAGE_COUNT])
	lines.append("Bonus points: %d" % bonus_points())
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
		# 4.9: a daily left incomplete fails once; missed days never stack
		var prev_date: String = str((q as Dictionary).get("date", ""))
		if prev_date == "":
			prev_date = str(save.get("quest_date", ""))
		if prev_date != "" and prev_date != today and typeof(save.get("quests")) == TYPE_DICTIONARY and (save["quests"] as Dictionary).has("items"):
			var prev_done: bool = bool(save.get("quest_claimed", false)) or quests_all_done()
			if not prev_done:
				if not bool(save.get("daily_fail_pending", false)):
					_dbg("[GATES] DAILY_FAILED")
				save["daily_fail_pending"] = true
				save["daily_fail_date"] = today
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

# ---------------- 4.9: daily failure state ----------------
func daily_pen_pending() -> bool:
	return bool(save.get("daily_fail_pending", false)) or bool(save.get("gate_break_pending", false))

func pen_pending_src() -> String:
	if bool(save.get("daily_fail_pending", false)):
		return "daily"
	if bool(save.get("gate_break_pending", false)):
		return "break"
	return ""

func daily_penalty_line() -> String:
	return "Daily quest failed: max HP -30%, ultimate sealed until the first boss."

# ---------------- 5.0: gate timer and gate break ----------------
func gate_rank_timer(rank_s: String) -> float:
	return float(GATE_TIMER_BY_RANK.get(rank_s, 300.0))

func gate_timer_text() -> String:
	if class_gate:
		# 7.0: the job change quest clock counts UP from 00:00:00
		return class_quest_clock_text()
	var secs: float = break_t if gate_broken else gate_timer_t
	var ti: int = int(ceil(max(secs, 0.0)))
	return "%02d:%02d" % [int(ti / 60), ti % 60]

func gate_timer_warn() -> bool:
	if gate_broken:
		return true
	if class_gate:
		return false
	return gate_timer_on and gate_timer_t <= GATE_TIMER_WARN_SEC

func _gate_timer_clear() -> void:
	gate_timer_on = false
	gate_timer_max = 0.0
	gate_timer_t = 0.0
	gate_timer_warned = false
	gate_broken = false
	break_t = 0.0
	break_kills = 0
	break_wave_t = 0.0

func _gate_timer_setup() -> void:
	_gate_timer_clear()
	# 5.0: every gate gets a clear timer; endless, extra modes and tutorial practice do not
	if tutorial_practice or extra_mode != "" or endless:
		return
	if class_gate:
		# 7.0: the job change quest clock counts UP from 00:00:00 each run
		gate_timer_on = true
		gate_timer_max = 0.0
		gate_timer_t = 0.0
		return
	var rk: String = str(gate.get("rank", "E"))
	gate_timer_on = true
	gate_timer_max = gate_rank_timer(rk)
	gate_timer_t = gate_timer_max

func _gate_cinematic_active() -> bool:
	return boss_intro_t > 0.0 or ult_cut_t > 0.0 or arise_cine_active or arise_cine_t > 0.0 or finisher_active

func _tick_gate_timer(delta: float) -> void:
	if state != "gate" or not gate_timer_on or player == null:
		return
	if net != null and net.in_mp():
		return
	if get_tree().paused or _gate_cinematic_active():
		return
	if class_gate:
		# 7.0: the job change quest clock counts UP (00:00:00) while the quest is running
		if not player.alive or gate_cleared or result_pending:
			return
		if class_quest_results_on or class_offer_on:
			return
		if class_quest_timing():
			gate_timer_t += delta
			class_quest_time = gate_timer_t
		return
	if not player.alive or gate_cleared or result_pending or arise_pending or gate_boss_down:
		return
	if gate_broken:
		break_t = max(0.0, break_t - delta)
		break_wave_t -= delta
		if break_wave_t <= 0.0:
			break_wave_t = GATE_BREAK_WAVE_EVERY
			_spawn_break_wave()
		if break_t <= 0.0:
			_finish_gate_break()
		return
	gate_timer_t = max(0.0, gate_timer_t - delta)
	if not gate_timer_warned and gate_timer_t <= GATE_TIMER_WARN_SEC:
		gate_timer_warned = true
		_dbg("[GATES] GATE_TIMER_WARN %s" % gate_timer_text())
		if ui != null:
			ui.toast("60 SECONDS LEFT", Color(1.0, 0.45, 0.4))
	if gate_timer_t <= 0.0:
		_start_gate_break()

func _start_gate_break() -> void:
	if class_gate or gate_broken or gate_cleared or result_pending or state != "gate":
		return
	gate_broken = true
	gate_timer_t = 0.0
	break_t = GATE_BREAK_TIME
	break_kills = 0
	break_wave_t = GATE_BREAK_WAVE_EVERY
	# the boss never rises: banish it if it is already on the field
	if boss != null and is_instance_valid(boss):
		var bpos: Vector3 = boss.global_position
		boss.alive = false
		Fx.ring_pulse(world, bpos, Color(1.0, 0.45, 0.4), 7.0, 0.7)
		boss.queue_free()
	boss = null
	boss_spawned = true
	wave_active = false
	wave_delay = 0.0
	cancel_qte()
	qte_cd = 0.0
	_dbg("[GATES] GATE_BREAK")
	if ui != null:
		ui.banner("GATE BROKEN", Color(1.0, 0.45, 0.4), 1.8)
	_spawn_break_wave()

func _break_alive_count() -> int:
	var n: int = 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			n += 1
	return n

func _spawn_break_wave() -> void:
	if state != "gate" or not gate_broken or gate_cleared or result_pending or player == null:
		return
	var alive_n: int = _break_alive_count()
	if alive_n >= GATE_BREAK_MAX_ALIVE:
		return
	var gi: int = int(clamp(selected_gate, 0, GATES.size() - 1))
	var want: int = 4 + int(gi / 4)
	var n: int = int(min(want, GATE_BREAK_MAX_ALIVE - alive_n))
	var pool: Array = ["melee", "melee", "ranged", "melee"]
	if gi >= 2:
		pool.append("brute")
	if gi >= 4:
		pool.append("assassin")
	if gi >= 6:
		pool.append("knight")
	if gi >= 8:
		pool.append("specter")
	for i in range(n):
		var kind: String = str(pool[i % pool.size()])
		var ang: float = rng.randf() * TAU
		var rad: float = 7.0 + rng.randf_range(0.0, 2.5)
		var pos_v: Vector3 = Vector3(cos(ang) * rad, 0.0, sin(ang) * rad - 1.0)
		_spawn_enemy(kind, pos_v, false, false, false)
	_write_run_snapshot()
	_dbg("[GATES] BREAK_WAVE n=%d" % n)

func _halve_run_gold() -> int:
	var lost: int = int(float(run_gold) * 0.5)
	if lost < 0:
		lost = 0
	var have: int = int(save.get("gold", 0))
	if lost > have:
		lost = have
	save["gold"] = have - lost
	run_gold = max(0, run_gold - lost)
	_dbg("[GATES] GOLD_HALVED lost=%d" % lost)
	return lost

func _finish_gate_break() -> void:
	if not gate_broken or gate_cleared or result_pending or state != "gate":
		return
	# 5.0: killing enough during the 90 seconds is a partial clear at half rewards
	if player != null and player.alive and break_kills >= GATE_BREAK_KILLS:
		_complete_gate_partial()
		return
	# survived the break without enough kills: the gate is broken
	gate_broken = false
	gate_cleared = true
	result_pending = true
	var lost: int = _halve_run_gold()
	save["gate_break_pending"] = true
	SaveData.clear_run()
	run_snap = {}
	get_tree().paused = false
	set_joy(Vector2.ZERO)
	cancel_qte()
	SaveData.save_data(save)
	SaveData.write_backup(save)
	var txt: String = "GATE COLLAPSED  -  NOT ENOUGH KILLS (%d / %d)\nGOLD HALVED  -%d\nNext gate: max HP -30%%, ultimate sealed until the first boss.\n\nGear and level are safe." % [break_kills, GATE_BREAK_KILLS, lost]
	if ui != null:
		ui.show_result(txt, "GATE BROKEN")
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_dbg("[GATES] GATE_BROKEN_FAIL kills=%d lost=%d" % [break_kills, lost])

func _complete_gate_partial() -> void:
	if gate_cleared or state != "gate":
		return
	gate_broken = false
	gate_cleared = true
	result_pending = true
	SaveData.clear_run()
	run_snap = {}
	get_tree().paused = false
	set_joy(Vector2.ZERO)
	cancel_qte()
	var g: Dictionary = gate
	var dr: float = difficulty_reward_mult() * 0.5
	if challenge_mode != "":
		dr *= challenge_gold()
	if reverse_on():
		dr *= 1.5
	var gold_gain: int = int(round(float(g["reward_gold"]) * dr))
	var xp_gain: int = int(round(float(g["reward_xp"]) * dr))
	save["gold"] = int(save["gold"]) + gold_gain
	save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
	run_gold += gold_gain
	ensure_daily()
	set_event_value("gold", int(save["total_gold_earned"]))
	_quest_add("gold_day", gold_gain)
	var lvls: int = add_xp(xp_gain)
	apply_player_stats(false)
	SaveData.save_data(save)
	SaveData.write_backup(save)
	var txt: String = "PARTIAL CLEAR  -  HALF REWARDS\n+%d gold\n+%d EXP\n%d level up(s)\n\nGold: %d   Level: %d" % [gold_gain, xp_gain, lvls, int(save["gold"]), int(save["level"])]
	if ui != null:
		ui.show_result(txt, "GATE BROKEN")
	if audio != null:
		audio.play("clear", 0.8, 0.75)
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_dbg("[GATES] GATE_BROKEN_PARTIAL gold=%d xp=%d kills=%d" % [gold_gain, xp_gain, break_kills])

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
	_dbg("[GATES] LOGIN_STREAK %d" % cur)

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
	_dbg("[GATES] ACTIVITY_CLAIM %d %d %d" % [int(r["sec"]), gold, xp])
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
			_dbg("[GATES] QUESTS_READY")

func _quest_add(ev: String, amount: int) -> void:
	if amount <= 0:
		return
	_board_add(ev, amount)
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
			_dbg("[GATES] QUEST_DONE %s" % str(d.get("id", "")))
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
			_dbg("[GATES] QUEST_DONE %s" % str(d.get("id", "")))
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
	_dbg("[GATES] QUEST_CLAIMED lvls=%d" % lvls)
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
	var ar: bool = Lang.is_ar()
	if ar:
		return "+%d ذهب  ·  +%d خبرة  ·  سلسلة %d" % [DAILY_REWARD_GOLD, DAILY_REWARD_XP, int(save["streak"])]
	return "+%d GOLD  ·  +%d EXP  ·  STREAK %d" % [DAILY_REWARD_GOLD, DAILY_REWARD_XP, int(save["streak"])]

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
			_dbg("[GATES] ACHIEVEMENT %s" % aid)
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
	var key: String = ""
	if stat == "atk":
		key = "pt_atk"
	elif stat == "def":
		key = "pt_def"
	elif stat == "hp":
		key = "pt_hp"
	elif stat == "crit":
		key = "pt_crit"
	elif ["str", "agi", "vit", "int", "per"].has(stat):
		key = stat
	else:
		return false
	save["stat_points"] = int(save["stat_points"]) - 1
	save[key] = int(save.get(key, 0)) + 1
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
		_dbg("[GATES] BACKUP")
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
	# Same migration import_save_text runs: an older backup is missing every
	# 4.0 key, and the next direct read of one of them would throw.
	_migrate_p41()
	ensure_daily()
	selected_gate = int(clamp(int(save.get("selected_gate", 0)), 0, GATES.size() - 1))
	endless = false
	SaveData.save_data(save)
	apply_graphics()
	apply_audio()
	_dbg("[GATES] RESTORE")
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
	var cls_name: String = class_job_name()
	var cls_pre: String = ""
	if cls_name != "":
		var cid0: String = class_id()
		var st0: int = class_stage()
		var bp0: int = bonus_points()
		var path0: String = ClassTable.path_name(cid0)
		var nk0: int = ClassTable.kills_to_next(cid0, bp0)
		if Lang.is_ar():
			cls_pre = "الوظيفة: %s   (المرحلة %d / %d - مسار %s)\nنقاط المكافأة %d   -   القتلات %d   -   %s\n\n" % [Lang.t(cls_name), st0 + 1, ClassTable.STAGE_COUNT, Lang.t(path0), bp0, int(save.get("total_kills", 0)), (("المرحلة التالية عند %d" % ClassTable.next_stage_at(st0)) if nk0 > 0 else "أعلى مرحلة")]
		else:
			cls_pre = "JOB  %s   (TIER %d / %d  -  %s PATH)\nBONUS POINTS  %d   -   KILLS  %d   -   %s\n\n" % [Lang.t(cls_name), st0 + 1, ClassTable.STAGE_COUNT, Lang.t(path0), bp0, int(save.get("total_kills", 0)), (("NEXT TIER AT %d" % ClassTable.next_stage_at(st0)) if nk0 > 0 else "FINAL TIER")]
	if Lang.is_ar():
		return cls_pre + "المستوى %d   الرتبة %s\n\nقوة %d   (هجوم +%d)\nسرعة %d   (حركة، ضربات حاسمة)\nحياة %d   (صحة، درع)\nذكاء %d   (قوة المهارات، التبريد)\nإدراك %d   (إنذار +%d%%، كشف المخفي %dم)\n\nالصحة  %d\nالهجوم %d\nالحاسم %d%%\nالسرعة %.1f\nالدفاع %d%%" % [int(s["level"]), rank_display(), int(s["str"]), int(s["str"]) * 3, int(s["agi"]), int(s["vit"]), int(s["int"]), int(s.get("per", 5)), int(round((float(st["lead"]) - 1.0) * 100.0)), int(round(float(st["detect"]))), int(round(float(st["max_hp"]))), int(round(float(st["atk"]))), int(round(float(st["crit"]) * 100.0)), float(st["speed"]), int(round(float(st["defense"]) * 100.0))]
	var extra: String = ""
	var hd: Dictionary = hunter_mode_def()
	if not hd.is_empty():
		extra = "\n\nPLAYING AS: %s  (%s - %s)" % [str(hd.get("name", "")), str(hd.get("role", "")), str(hd.get("wclass", "")).to_upper()]
	var lbl: Dictionary = leader_buffs()
	if not lbl.is_empty():
		extra += "\nSHADOW LEADER BUFF: %s" % str(lbl.get("label", ""))
	return cls_pre + "LEVEL %d   RANK %s\n\nSTR %d   (attack +%d)\nAGI %d   (speed, crit)\nVIT %d   (health, armor)\nINT %d   (skill power, stamina cost)\nPER %d   (telegraph lead +%d%%, hidden detect %dm)\n\nHP  %d\nATK %d\nCRIT %d%%\nSPEED %.1f\nDEFENSE %d%%" % [int(s["level"]), rank_display(), int(s["str"]), int(s["str"]) * 3, int(s["agi"]), int(s["vit"]), int(s["int"]), int(s.get("per", 5)), int(round((float(st["lead"]) - 1.0) * 100.0)), int(round(float(st["detect"]))), int(round(float(st["max_hp"]))), int(round(float(st["atk"]))), int(round(float(st["crit"]) * 100.0)), float(st["speed"]), int(round(float(st["defense"]) * 100.0))] + extra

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
	lines.append("WEAPONS: " + owned_weapons_text())
	for al in artifact_set_summary():
		lines.append("ARTIFACT " + str(al))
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
		return "لا يوجد عتاد احتياطي. الغنائم التي لا تجهزها تصل هنا." if ar else "Nothing here yet."
	var lines: Array = []
	var lim: int = min(inv.size(), 12)
	for i in range(lim):
		var it: Dictionary = inv[i]
		var rar: int = int(it.get("rarity", 0))
		var mark: String = ">" if i == sel else " "
		if ar:
			lines.append("%s %d. %s  [%s]  %s  %s" % [mark, i + 1, Lang.t(str(it.get("slot", "?")).to_upper()), Lang.t(str(RARITY_NAMES[clamp(rar, 0, 4)])), item_name(it), item_stat_line_ar(it)])
		else:
			lines.append("%s %d. %s  x1  -  %s  -  %s  %s" % [mark, i + 1, item_name(it), str(RARITY_NAMES[clamp(rar, 0, 4)]).to_upper(), str(it.get("slot", "?")).to_upper(), _item_stat_line(it)])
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
	var lim: int = arr.size()
	var lead_sid: int = int(save.get("shadow_leader", -1))
	for i in range(lim):
		var rec: Dictionary = arr[i]
		var on: bool = int(rec.get("active", 0)) == 1
		var gidx: int = clamp(int(rec.get("gate", 0)), 0, GATES.size() - 1)
		var mark: String = ">" if i == sel else " "
		var tier: int = int(rec.get("tier", 1))
		var evo: int = shadow_evo(rec)
		var qi: int = clampi(int(rec.get("qual", 0)), 0, 3)
		var pr: int = Combat.promo_for_tier(tier)
		var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
		var atk_now: int = int(round(float(rec.get("atk", 0.0)) * squad_bonus() * army_bonus() * float(Combat.SHADOW_GRADE_MULT[gr])))
		var lead: String = " [LEADER]" if lead_sid == int(rec.get("sid", 0)) else ""
		var scls_t: String = str(Combat.SHADOW_CLASS_INFO[Combat.shadow_class(gidx)]["name"])
		lines.append("%s %d. %s%s  [%s]  Lv %d  -  %s  %s" % [mark, i + 1, str(rec.get("name", "Shadow")), lead, str(Combat.SHADOW_GRADE_NAMES[gr]).to_upper(), tier, Combat.shadow_origin_name(gidx), "[ACTIVE]" if on else "[RESTING]"])
		lines.append("      %s  %s  evo %d/2  ATK %d  (next %dg)  %s" % [str(Combat.SHADOW_PROMOS[pr]), str(Combat.SHADOW_QUAL_NAMES[qi]), evo, atk_now, 100 * tier, scls_t])
		if i == sel:
			var sk_txt: String = str(Combat.SHADOW_PROMO_SKILLS[pr])
			if sk_txt == "":
				sk_txt = "next promotion at tier %d" % (4 if pr == 0 else (7 if pr == 1 else (10 if pr == 2 else 13)))
			lines.append("      grade: %s  (+%d%% ATK & HP)" % [str(Combat.SHADOW_GRADE_NAMES[gr]), int(round((float(Combat.SHADOW_GRADE_MULT[gr]) - 1.0) * 100.0))])
			lines.append("      evolve: %s" % evolve_btn_text(i))
			lines.append("      skill: %s" % sk_txt)
	if arr.size() > lim:
		lines.append("... and %d more" % (arr.size() - lim))
	lines.append("")
	lines.append("SHADOW ARMY  Lv %d / 10  (x%.2f shadow ATK & HP)" % [army_level(), army_bonus()])
	lines.append("ACTIVE CAP %d   |   NEXT: %d Shades" % [shadow_army_cap(), army_cost()])
	lines.append("SHADES %d   TRACES %d   ABYSSAL %d" % [int(save.get("shades", 0)), int(save.get("traces", 0)), int(save.get("abyssal", 0))])
	var lb: Dictionary = leader_buffs()
	if lb.is_empty():
		lines.append("LEADER: none (or resting) - set an active shadow as leader for a squad buff")
	else:
		lines.append("LEADER BUFF: %s" % str(lb.get("label", "")))
	lines.append("SHADOW AUTHORITY x%.2f with INT  |  SQUAD COMMAND Lv %d/10  |  TRAINING Lv %d/15" % [1.0 + float(save["int"]) * 0.02, int(save.get("squad_lv", 0)), shadow_train_lv()])
	lines.append("SQUAD: SUMMON / DISMISS opens a shadow pick list (the gate pauses while you pick)  |  SUMMON recharge: %ds  |  up to %d fight with you" % [int(squad_summon_cd_max()), shadow_army_cap()])
	lines.append("ARTIFACTS: " + "  |  ".join(artifact_set_summary()))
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
			lines.append("%s  [%s]  مستوى %d/%d  ستامينا %d / مانا %d  التالي %s" % [Lang.t(str(info["name"])), Lang.t(str(info["short"])), lv, SKILL_LV_MAX, skill_stamina_cost(id), skill_mana_cost(id), cost_txt])
			lines.append(Lang.t(str(info["desc"])))
		else:
			lines.append("%s  [%s]  Lv %d/%d  ST %d / MANA %d  next %s" % [str(info["name"]), str(info["short"]), lv, SKILL_LV_MAX, skill_stamina_cost(id), skill_mana_cost(id), cost_txt])
			lines.append(str(info["desc"]))
	return "\n".join(lines)

func pause_game() -> void:
	if state != "gate" or get_tree().paused:
		return
	if class_gate_lock_active():
		_dbg("[GATES] CLASS_LOCKED")
		return
	get_tree().paused = true
	set_joy(Vector2.ZERO)
	bump_event("pause_open")
	_dbg("[GATES] PAUSE")

func pause_for_settings() -> void:
	# 7.0: Settings stay reachable while the job change quest is locked in
	if state != "gate" or get_tree().paused:
		return
	get_tree().paused = true
	set_joy(Vector2.ZERO)
	_dbg("[GATES] PAUSE_SETTINGS")

func resume_game() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	_dbg("[GATES] RESUME")

func settings() -> Dictionary:
	if typeof(save.get("settings")) != TYPE_DICTIONARY:
		save["settings"] = SaveData.default_settings()
	return save["settings"]

# ---------------- 3.8: accessibility ----------------

func acc_text_mult() -> float:
	var m: String = str(settings().get("text_size", "normal"))
	if m == "small":
		return 0.88
	if m == "large":
		return 1.18
	return 1.0

func acc_contrast() -> String:
	return str(settings().get("contrast", "off"))

func acc_reduce_motion() -> bool:
	return bool(settings().get("reduce_motion", false))

func acc_captions_on() -> bool:
	var st: Dictionary = settings()
	return bool(st.get("captions", false)) or bool(st.get("screen_reader", false))

func acc_screen_reader() -> bool:
	return bool(settings().get("screen_reader", false))

func acc_btn_scale() -> float:
	return clamp(float(int(settings().get("btn_size", 100))) / 100.0, 0.8, 1.3)

func acc_btn_alpha() -> float:
	return clamp(float(int(settings().get("btn_opacity", 100))) / 100.0, 0.35, 1.0)

func acc_left_handed() -> bool:
	return bool(settings().get("left_handed", false))

func acc_hold_attack() -> bool:
	return bool(settings().get("hold_attack", false))

# 5.5: HP bar fill - neutral at full health, easing to danger red as HP drops.
# Colour only: neutral at 50% and above, easing to warning red by 20%, deep red near 0.
# No pulse, no flash, no strobe (same idea as the gate timer digits turning static red late).
const HP_NEUTRAL: Color = Color(0.82, 0.88, 0.94)
const HP_WARN: Color = Color(0.84, 0.16, 0.14)
const HP_DEEP: Color = Color(0.58, 0.06, 0.07)
const HP_WARN_FRAC: float = 0.50
const HP_DEEP_FRAC: float = 0.20

func hp_fill_color(frac: float) -> Color:
	var f: float = clamp(frac, 0.0, 1.0)
	var neutral: Color = HP_NEUTRAL
	var warn: Color = HP_WARN
	var deep: Color = HP_DEEP
	var c: String = acc_contrast()
	if c == "colorblind":
		neutral = Color(0.72, 0.86, 1.0)
		warn = Color(0.25, 0.66, 1.0)
		deep = Color(0.10, 0.40, 0.92)
	elif c == "high":
		neutral = Color(0.95, 0.97, 1.0)
		warn = Color(1.0, 0.30, 0.22)
		deep = Color(0.92, 0.10, 0.12)
	if f >= HP_WARN_FRAC:
		return neutral
	var t: float = clamp((HP_WARN_FRAC - f) / (HP_WARN_FRAC - HP_DEEP_FRAC), 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t)
	var col: Color = neutral.lerp(warn, t)
	if f < HP_DEEP_FRAC:
		var u: float = clamp((HP_DEEP_FRAC - f) / HP_DEEP_FRAC, 0.0, 1.0)
		u = u * u * (3.0 - 2.0 * u)
		col = col.lerp(deep, u)
	return col

func acc_hp_color(base: Color) -> Color:
	var c: String = acc_contrast()
	if c == "colorblind":
		return Color(0.25, 0.66, 1.0, 1.0)
	if c == "high":
		return Color(1.0, 0.3, 0.22, 1.0)
	return base

func acc_enemy_hp_color() -> Color:
	var c: String = acc_contrast()
	if c == "colorblind":
		return Color(1.0, 0.62, 0.12, 1.0)
	if c == "high":
		return Color(1.0, 0.92, 0.25, 1.0)
	return Color(0.95, 0.25, 0.25, 1.0)

func touch_layout() -> Dictionary:
	var s: float = acc_btn_scale()
	var left: bool = acc_left_handed()
	var cx: float = 640.0
	var cell: float = 70.0 * s
	var box: float = 64.0 * s
	var skill_y: float = 704.0 - box
	var skill_x0: float = cx - float(skill_bar_ids().size()) * cell * 0.5 + (cell - box) * 0.5
	var ult_w: float = 420.0 * s
	var ult_h: float = 32.0 * s
	var ult_y: float = skill_y - 12.0 * s - ult_h
	var atk_c: Vector2
	var dodge_c: Vector2
	var joy_c: Vector2
	var look_r: Rect2
	if left:
		atk_c = Vector2(130.0 * s, 720.0 - 120.0 * s)
		dodge_c = Vector2(278.0 * s, 720.0 - 68.0 * s)
		joy_c = Vector2(1280.0 - 130.0 * s, 720.0 - 170.0 * s)
		look_r = Rect2(240.0, 60.0, 704.0, 526.0)
	else:
		atk_c = Vector2(1280.0 - 130.0 * s, 720.0 - 120.0 * s)
		dodge_c = Vector2(1280.0 - 278.0 * s, 720.0 - 68.0 * s)
		joy_c = Vector2(130.0 * s, 720.0 - 170.0 * s)
		look_r = Rect2(336.0, 60.0, 704.0, 526.0)
	return {
		"scale": s, "left": left,
		"joy": joy_c, "joy_r": 88.0 * s,
		"attack": atk_c, "attack_r": 92.0 * s,
		"dodge": dodge_c, "dodge_r": 54.0 * s,
		"step": dodge_c + Vector2(0.0, -118.0 * s), "step_r": 44.0 * s,
		"swap": atk_c + Vector2(0.0, -148.0 * s), "swap_r": 40.0 * s,
		"support": atk_c + Vector2((122.0 if left else -122.0) * s, -148.0 * s), "support_r": 44.0 * s,
		"squad": atk_c + Vector2(0.0, -250.0 * s), "squad_r": 44.0 * s,
		"command": atk_c + Vector2((178.0 if left else -178.0) * s, -74.0 * s), "command_r": 46.0 * s,
		"skill_x0": skill_x0, "skill_y": skill_y, "cell": cell, "box": box,
		"ult": Rect2(cx - ult_w * 0.5, ult_y, ult_w, ult_h),
		"arise": Vector2(240.0, 108.0), "arise_r": 42.0 * s,
		"look": look_r,
		"joy_zone": Rect2(0.0 if not left else 950.0, 380.0, 330.0, 340.0)
	}

func apply_accessibility() -> void:
	var st: Dictionary = settings()
	if ui != null and ui.has_method("apply_accessibility"):
		ui.apply_accessibility()
	var high: bool = str(st.get("contrast", "off")) == "high"
	if dir_light != null:
		if state == "story":
			dir_light.light_energy = 1.35 if high else 1.0
		elif state == "menu":
			# 5.4: the plaza stays dark
			dir_light.light_energy = 1.0 if high else 0.72
		else:
			dir_light.light_energy = 1.08 if high else 0.85
	if env_node != null and env_node.environment != null:
		if state == "story":
			env_node.environment.ambient_light_energy = 0.86 if high else 0.62
		elif state == "menu":
			env_node.environment.ambient_light_energy = 0.68 if high else 0.48
		else:
			env_node.environment.ambient_light_energy = 0.86 if high else 0.6

func set_acc_option(key: String, val: Variant) -> void:
	var st: Dictionary = settings()
	st[key] = val
	if key == "screen_reader" and bool(val):
		st["captions"] = true
	apply_accessibility()
	SaveData.save_data(save)
	_dbg("[GATES] ACC %s=%s" % [key, str(val)])
	if ui != null:
		ui.refresh_settings()

func step_acc_option(key: String, d: int) -> void:
	var st: Dictionary = settings()
	if key == "btn_size":
		st["btn_size"] = int(clamp(int(st.get("btn_size", 100)) + 10 * d, 80, 130))
	elif key == "btn_opacity":
		st["btn_opacity"] = int(clamp(int(st.get("btn_opacity", 100)) + 10 * d, 50, 100))
	elif key == "text_size":
		var arr: Array = ["small", "normal", "large"]
		var i: int = arr.find(str(st.get("text_size", "normal")))
		st["text_size"] = str(arr[(max(i, 0) + d + arr.size()) % arr.size()])
	elif key == "contrast":
		var carr: Array = ["off", "high", "colorblind"]
		var j: int = carr.find(str(st.get("contrast", "off")))
		st["contrast"] = str(carr[(max(j, 0) + d + carr.size()) % carr.size()])
	apply_accessibility()
	SaveData.save_data(save)
	_dbg("[GATES] ACC %s=%s" % [key, str(st.get(key, ""))])
	if ui != null:
		ui.refresh_settings()

# 7.9: four-step quality ladder. Every step changes something visible: render scale, glow,
# shadows (real directional shadows only at HIGH, soft blob shadows below), particle density,
# authored texture resolution (none / 512 / 1024 / 2048), cel shading, ink outlines, vignette
# and draw distance.
func quality_preset(q: String) -> Dictionary:
	if q == "VERY LOW":
		return {"glow": false, "shadows": false, "particles": false, "res_scale": 55}
	if q == "LOW":
		return {"glow": false, "shadows": false, "particles": true, "res_scale": 65}
	if q == "HIGH":
		return {"glow": true, "shadows": true, "particles": true, "res_scale": 100}
	return {"glow": true, "shadows": false, "particles": true, "res_scale": 85}

func set_quality(q: String) -> void:
	q = q.to_upper()
	if not ["VERY LOW", "LOW", "MEDIUM", "HIGH"].has(q):
		return
	var st: Dictionary = settings()
	st["quality"] = q
	var pre: Dictionary = quality_preset(q)
	for k in pre.keys():
		st[k] = pre[k]
	bump_event("graphics_change")
	if q == "LOW" or q == "VERY LOW":
		bump_event("quality_low")
	apply_graphics()
	SaveData.save_data(save)
	_dbg("[GATES] QUALITY %s" % q)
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
		_dbg("[GATES] FPS_CAP %d" % int(st["fps_cap"]))
	elif key == "camera":
		st["camera"] = "first" if str(st.get("camera", "third")) != "first" else "third"
		bump_event("camera_toggle")
		apply_camera_mode()
		_dbg("[GATES] CAMERA %s" % str(st["camera"]))
	elif key == "fp_view":
		st["fp_view"] = not bool(st.get("fp_view", true))
		bump_event("fp_toggle")
		apply_camera_mode()
		_dbg("[GATES] FPVIEW %s" % ("blade" if bool(st["fp_view"]) else "clean"))
	elif key == "arise_prompt":
		st["arise_prompt"] = "off" if str(st.get("arise_prompt", "world")) != "off" else "world"
		_dbg("[GATES] ARISE_PROMPT %s" % str(st["arise_prompt"]))
	elif key == "reduce_motion" or key == "captions" or key == "screen_reader" or key == "left_handed" or key == "hold_attack" or key == "haptics":
		if key == "haptics":
			st[key] = not bool(st.get(key, true))
		else:
			st[key] = not bool(st.get(key, false))
		if key == "screen_reader" and bool(st[key]):
			st["captions"] = true
		apply_accessibility()
		_dbg("[GATES] SETTING %s %s" % [key, str(st[key])])
	else:
		st[key] = not bool(st.get(key, true))
		bump_event("graphics_change")
		apply_graphics()
		_dbg("[GATES] SETTING %s %s" % [key, str(st[key])])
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

func _tut_speak(txt: String) -> void:
	if txt == "":
		return
	if acc_captions_on() and ui != null and ui.has_method("show_caption"):
		ui.show_caption(txt)
	if acc_screen_reader():
		_tts_say(txt)

func _tts_say(txt: String) -> void:
	if txt == "" or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return
	if not tts_checked:
		tts_checked = true
		var voices: Array = DisplayServer.tts_get_voices()
		for v in voices:
			var vd: Dictionary = v
			var lang_s: String = str(vd.get("language", ""))
			if lang_s.begins_with("en"):
				tts_voice = str(vd.get("id", ""))
				break
		if tts_voice == "" and voices.size() > 0:
			tts_voice = str((voices[0] as Dictionary).get("id", ""))
	if tts_voice == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(txt, tts_voice, 70, 1.0, 1.0, 0, true)

func on_audio_cue(cue: String) -> void:
	if not acc_captions_on():
		return
	var txt: String = str(AUDIO_CUES.get(cue, ""))
	if txt == "":
		return
	if ui != null and ui.has_method("show_caption"):
		ui.show_caption(txt)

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
	if not ["VERY LOW", "LOW", "MEDIUM", "HIGH"].has(q):
		q = "MEDIUM"
	var very_low: bool = q == "VERY LOW"
	var low_tier: bool = q == "LOW" or very_low
	var high_tier: bool = q == "HIGH"
	var glow_on: bool = bool(st.get("glow", true)) and not low_tier
	var sh_on: bool = bool(st.get("shadows", true)) and not low_tier
	var pt_on: bool = bool(st.get("particles", true)) and not very_low
	var rs: int = int(clamp(int(st.get("res_scale", 85)), 40, 100))
	if env_node != null and env_node.environment != null:
		var env: Environment = env_node.environment
		env.glow_enabled = glow_on and not test_mode
		env.glow_intensity = 1.15 if high_tier else 0.9
		env.glow_bloom = 0.22 if high_tier else 0.14
		env.glow_strength = 1.12 if high_tier else 1.04
		env.glow_hdr_threshold = 0.78 if high_tier else 0.86
		env.fog_enabled = not very_low and not test_mode
		env.adjustment_enabled = not very_low
		env.adjustment_brightness = 1.03
		env.adjustment_contrast = 1.12 if high_tier else 1.08
		env.adjustment_saturation = 1.22 if high_tier else 1.14
	if dir_light != null:
		dir_light.shadow_enabled = sh_on and not test_mode
		dir_light.directional_shadow_max_distance = 46.0 if high_tier else 30.0
		dir_light.directional_shadow_fade_start = 0.8
		dir_light.shadow_blur = 1.2
		dir_light.shadow_bias = 0.04
		dir_light.shadow_normal_bias = 1.4
	if camera != null:
		camera.far = 75.0 if very_low else (100.0 if q == "LOW" else (135.0 if q == "MEDIUM" else 160.0))
	if pt_on:
		Fx.fx_scale = 0.35 if q == "LOW" else (0.65 if q == "MEDIUM" else 1.0)
	else:
		Fx.fx_scale = 0.0
	Models.apply_quality_tier(q)
	Fx.show_numbers = bool(st.get("dmg_numbers", true))
	var fc: int = int(st.get("fps_cap", 60))
	Engine.max_fps = fc if fc > 0 else 0
	var sc: float = float(rs) / 100.0
	if test_mode:
		sc = min(sc, 0.6)
	get_viewport().scaling_3d_scale = sc
	if ui != null and ui.has_method("set_grade"):
		ui.set_grade(0.0 if low_tier else (0.30 if q == "MEDIUM" else 0.40))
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
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		# Android can kill a backgrounded app without any other warning.
		_save_on_pause()

func _save_on_pause() -> void:
	if save.is_empty():
		return
	SaveData.save_data(save)
	if net != null:
		net.on_pause()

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

# ---------------- 3.5: Stories - 3D story stage + boss finisher cinematics ----------------
var story_active: bool = false
var story_chapter: int = 0
var story_scene_kind: String = "city"
var story_hero = null
var story_actor_b = null
var story_actor_b_who: String = ""
var story_comp_nodes: Array = []
var story_cast_nodes: Dictionary = {}
var story_actor_b_temp: bool = false
var story_sys_node: Node3D = null
var story_stage_t: float = 0.0
var story_cam_pos: Vector3 = Vector3(0, 2.2, 7.4)
var story_cam_look: Vector3 = Vector3(0, 1.35, 0)
var story_cam_tpos: Vector3 = Vector3(0, 2.2, 7.4)
var story_cam_tlook: Vector3 = Vector3(0, 1.35, 0)
var story_beat_t: float = 0.0
var story_beat_kind: String = ""
var story_sword_node: Node3D = null
var story_sword_t: float = 0.0
var story_sword_from: Vector3 = Vector3.ZERO
var story_sword_to: Vector3 = Vector3.ZERO
var story_sword_on: bool = false
var story_beat_done: Dictionary = {}
var story_fov_target: float = 56.0
var finisher_active: bool = false
var finisher_until_ms: int = 0
var finisher_started_ms: int = 0
var finisher_pos: Vector3 = Vector3.ZERO
var finisher_name: String = ""
var finisher_kind: String = ""
var finisher_color: Color = Color(0.6, 0.85, 1.0)

func _story_palette(scene_kind: String) -> Dictionary:
	if scene_kind == "temple":
		return {"top": Color(0.03, 0.04, 0.06), "bot": Color(0.3, 0.26, 0.2), "fog": Color(0.05, 0.045, 0.04), "accent": Color(1.0, 0.72, 0.3), "floor": Color(0.16, 0.14, 0.12)}
	if scene_kind == "subway":
		return {"top": Color(0.02, 0.03, 0.04), "bot": Color(0.08, 0.1, 0.1), "fog": Color(0.02, 0.04, 0.04), "accent": Color(0.5, 0.9, 0.75), "floor": Color(0.08, 0.09, 0.1)}
	if scene_kind == "cave":
		return {"top": Color(0.02, 0.03, 0.02), "bot": Color(0.06, 0.09, 0.06), "fog": Color(0.02, 0.05, 0.03), "accent": Color(0.45, 0.85, 0.35), "floor": Color(0.07, 0.09, 0.07)}
	if scene_kind == "tower":
		return {"top": Color(0.03, 0.03, 0.07), "bot": Color(0.08, 0.08, 0.14), "fog": Color(0.03, 0.03, 0.06), "accent": Color(0.7, 0.55, 1.0), "floor": Color(0.09, 0.09, 0.12)}
	if scene_kind == "colossus":
		return {"top": Color(0.04, 0.05, 0.06), "bot": Color(0.12, 0.13, 0.15), "fog": Color(0.03, 0.04, 0.05), "accent": Color(0.55, 0.85, 1.0), "floor": Color(0.12, 0.13, 0.15)}
	if scene_kind == "dungeon":
		return {"top": Color(0.04, 0.02, 0.02), "bot": Color(0.1, 0.04, 0.04), "fog": Color(0.05, 0.02, 0.02), "accent": Color(1.0, 0.3, 0.25), "floor": Color(0.11, 0.07, 0.07)}
	if scene_kind == "office":
		return {"top": Color(0.03, 0.05, 0.08), "bot": Color(0.1, 0.14, 0.2), "fog": Color(0.03, 0.05, 0.08), "accent": Color(0.55, 0.85, 1.0), "floor": Color(0.14, 0.16, 0.2)}
	if scene_kind == "blizzard":
		return {"top": Color(0.1, 0.14, 0.2), "bot": Color(0.34, 0.44, 0.54), "fog": Color(0.16, 0.22, 0.3), "accent": Color(0.75, 0.92, 1.0), "floor": Color(0.36, 0.42, 0.48)}
	if scene_kind == "guild":
		return {"top": Color(0.03, 0.05, 0.08), "bot": Color(0.09, 0.14, 0.2), "fog": Color(0.03, 0.05, 0.07), "accent": Color(0.5, 0.85, 1.0), "floor": Color(0.12, 0.15, 0.18)}
	if scene_kind == "castle":
		return {"top": Color(0.04, 0.02, 0.03), "bot": Color(0.12, 0.04, 0.06), "fog": Color(0.06, 0.02, 0.03), "accent": Color(1.0, 0.35, 0.3), "floor": Color(0.12, 0.07, 0.08)}
	if scene_kind == "jeju":
		return {"top": Color(0.04, 0.05, 0.09), "bot": Color(0.16, 0.12, 0.14), "fog": Color(0.04, 0.04, 0.07), "accent": Color(1.0, 0.45, 0.35), "floor": Color(0.12, 0.1, 0.12)}
	if scene_kind == "war":
		return {"top": Color(0.06, 0.03, 0.1), "bot": Color(0.16, 0.07, 0.18), "fog": Color(0.07, 0.03, 0.1), "accent": Color(0.75, 0.45, 1.0), "floor": Color(0.12, 0.1, 0.14)}
	if scene_kind == "sky":
		return {"top": Color(0.05, 0.06, 0.12), "bot": Color(0.18, 0.2, 0.32), "fog": Color(0.07, 0.08, 0.14), "accent": Color(0.65, 0.88, 1.0), "floor": Color(0.16, 0.18, 0.24)}
	if scene_kind == "throne":
		return {"top": Color(0.05, 0.04, 0.03), "bot": Color(0.16, 0.12, 0.07), "fog": Color(0.06, 0.04, 0.02), "accent": Color(1.0, 0.8, 0.4), "floor": Color(0.14, 0.12, 0.08)}
	if scene_kind == "dawn":
		return {"top": Color(0.16, 0.12, 0.2), "bot": Color(0.56, 0.34, 0.24), "fog": Color(0.24, 0.16, 0.14), "accent": Color(1.0, 0.84, 0.55), "floor": Color(0.2, 0.16, 0.15)}
	if scene_kind == "hospital":
		return {"top": Color(0.12, 0.14, 0.18), "bot": Color(0.34, 0.38, 0.44), "fog": Color(0.16, 0.18, 0.22), "accent": Color(0.55, 0.85, 1.0), "floor": Color(0.2, 0.22, 0.26)}
	if scene_kind == "park":
		return {"top": Color(0.08, 0.1, 0.2), "bot": Color(0.2, 0.26, 0.3), "fog": Color(0.12, 0.15, 0.2), "accent": Color(0.45, 0.9, 0.7), "floor": Color(0.12, 0.16, 0.14)}
	if scene_kind == "desert":
		return {"top": Color(0.24, 0.1, 0.08), "bot": Color(0.46, 0.26, 0.14), "fog": Color(0.32, 0.18, 0.1), "accent": Color(1.0, 0.55, 0.3), "floor": Color(0.36, 0.22, 0.12)}
	if scene_kind == "insects":
		return {"top": Color(0.05, 0.05, 0.05), "bot": Color(0.14, 0.13, 0.11), "fog": Color(0.06, 0.06, 0.05), "accent": Color(0.8, 0.78, 0.5), "floor": Color(0.12, 0.11, 0.1)}
	if scene_kind == "goblin":
		return {"top": Color(0.04, 0.06, 0.05), "bot": Color(0.1, 0.14, 0.1), "fog": Color(0.05, 0.07, 0.05), "accent": Color(0.55, 0.9, 0.45), "floor": Color(0.1, 0.12, 0.1)}
	if scene_kind == "job":
		return {"top": Color(0.04, 0.02, 0.05), "bot": Color(0.13, 0.05, 0.08), "fog": Color(0.06, 0.02, 0.03), "accent": Color(1.0, 0.32, 0.28), "floor": Color(0.12, 0.08, 0.09)}
	if scene_kind == "tokyo":
		return {"top": Color(0.06, 0.05, 0.1), "bot": Color(0.2, 0.14, 0.18), "fog": Color(0.1, 0.08, 0.1), "accent": Color(1.0, 0.5, 0.35), "floor": Color(0.14, 0.13, 0.16)}
	if scene_kind == "crack":
		return {"top": Color(0.02, 0.02, 0.05), "bot": Color(0.08, 0.05, 0.16), "fog": Color(0.04, 0.03, 0.08), "accent": Color(0.7, 0.5, 1.0), "floor": Color(0.08, 0.07, 0.12)}
	if scene_kind == "classroom":
		return {"top": Color(0.1, 0.12, 0.16), "bot": Color(0.3, 0.32, 0.34), "fog": Color(0.15, 0.17, 0.2), "accent": Color(1.0, 0.86, 0.55), "floor": Color(0.22, 0.2, 0.18)}
	return {"top": Color(0.02, 0.03, 0.08), "bot": Color(0.08, 0.1, 0.18), "fog": Color(0.03, 0.04, 0.08), "accent": Color(0.45, 0.85, 1.0), "floor": Color(0.09, 0.1, 0.13)}

func story_stage_open(ch_idx: int) -> void:
	if ch_idx < 0 or ch_idx >= STORY_CAMPAIGN.size():
		return
	var ch: Dictionary = STORY_CAMPAIGN[ch_idx]
	_clear_world()
	state = "story"
	story_active = true
	story_chapter = int(ch["n"])
	story_scene_kind = str(ch.get("scene", "city"))
	story_stage_t = 0.0
	story_beat_done = {}
	_build_story_stage(story_scene_kind)
	_spawn_story_cast(ch)
	story_cam_pos = Vector3(0.0, 2.2, 7.6)
	story_cam_look = Vector3(0.0, 1.35, 0.0)
	story_cam_tpos = story_cam_pos
	story_cam_tlook = story_cam_look
	camera.fov = 52.0
	story_fov_target = 52.0
	if story_active:
		story_stage_line("NARRATOR", 0, 0)
	_dbg("[GATES] STORY_STAGE %d %s" % [story_chapter, story_scene_kind])

func _stage_box(size_v: Vector3, m: Material, pos_v: Vector3) -> MeshInstance3D:
	return Models.add_box(world, size_v, m, pos_v)

func _build_story_stage(scene_kind: String) -> void:
	var pal: Dictionary = _story_palette(scene_kind)
	var accent: Color = pal["accent"]
	var top: Color = pal["top"]
	var fogc: Color = pal["fog"]
	var floorc: Color = pal["floor"]
	if env_node != null and env_node.environment != null:
		env_node.environment.background_color = top
		env_node.environment.ambient_light_color = Color(0.5, 0.56, 0.7)
		env_node.environment.ambient_light_energy = 0.62
		env_node.environment.fog_enabled = not test_mode
		env_node.environment.fog_light_color = fogc
		env_node.environment.fog_density = 0.02
	if dir_light != null:
		dir_light.light_energy = 1.0
		dir_light.rotation_degrees = Vector3(-46, -28, 0)
		dir_light.light_color = Color(0.8, 0.86, 1.0) if scene_kind != "dawn" else Color(1.0, 0.86, 0.7)
	apply_accessibility()
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 12.0
	cyl.bottom_radius = 12.0
	cyl.height = 0.4
	cyl.radial_segments = 32
	floor_mesh.mesh = cyl
	floor_mesh.material_override = Models.mat_tex(floorc, "stone_floor", 0.3, 0.66, 0.1)
	floor_mesh.position = Vector3(0, -0.2, 0)
	world.add_child(floor_mesh)
	var ring: MeshInstance3D = Models.add_torus(world, 3.4, 3.55, Models.mat(accent, accent, 1.4, 0.3, 0.0, 0.8, true), Vector3(0, 0.02, 0.2))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l1: OmniLight3D = OmniLight3D.new()
	l1.position = Vector3(0, 3.4, -3.6)
	l1.light_color = accent
	l1.light_energy = 1.3
	l1.omni_range = 15.0
	world.add_child(l1)
	var back_mat: StandardMaterial3D = Models.mat_tex(Color(0.1, 0.11, 0.14), "stone_wall", 0.4, 0.8, 0.1)
	var glow_mat: StandardMaterial3D = Models.mat(accent, accent, 1.8, 0.3, 0.0, 0.95, true)
	if scene_kind == "city" or scene_kind == "office" or scene_kind == "dawn":
		for i in range(7):
			var bw: float = 2.0 + float(i % 3) * 0.7
			var bh: float = 4.5 + absf(sin(float(i) * 1.7)) * 5.0
			_stage_box(Vector3(bw, bh, 1.4), back_mat, Vector3(-10.5 + float(i) * 3.4, bh * 0.5 - 0.2, -8.5))
			_stage_box(Vector3(0.3, 0.4, 0.1), glow_mat, Vector3(-10.5 + float(i) * 3.4 + 0.3, 1.6 + float(i % 3) * 0.9, -7.75))
		if scene_kind == "city":
			var gring: MeshInstance3D = Models.add_torus(world, 2.4, 2.75, glow_mat, Vector3(0.8, 3.4, -7.2))
			gring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif scene_kind == "dawn":
			Models.add_sphere(world, 1.5, Models.mat(Color(1.0, 0.86, 0.55), Color(1.0, 0.8, 0.45), 2.2, 1.0, 0.0, 1.0, true), Vector3(0.0, 3.6, -10.5))
	elif scene_kind == "temple":
		for i in range(4):
			var px: float = -6.0 + float(i) * 4.0
			_stage_box(Vector3(1.1, 7.5, 1.1), back_mat, Vector3(px, 3.75, -6.2))
		_stage_box(Vector3(5.2, 0.8, 1.6), back_mat, Vector3(0, 6.6, -6.2))
		_stage_box(Vector3(3.4, 2.0, 1.6), back_mat, Vector3(0, 1.0, -5.4))
		var halo: MeshInstance3D = Models.add_torus(world, 1.7, 1.95, glow_mat, Vector3(0, 3.4, -6.4))
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif scene_kind == "subway":
		for i in range(5):
			var az: float = -1.0 - float(i) * 2.6
			_stage_box(Vector3(11.0, 0.5, 0.6), back_mat, Vector3(0, 4.6, az))
			_stage_box(Vector3(0.6, 4.4, 0.6), back_mat, Vector3(-5.2, 2.2, az))
			_stage_box(Vector3(0.6, 4.4, 0.6), back_mat, Vector3(5.2, 2.2, az))
		_stage_box(Vector3(14.0, 0.35, 3.0), back_mat, Vector3(0, 0.35, -3.0))
		for i in range(3):
			_stage_box(Vector3(1.6, 0.12, 0.3), glow_mat, Vector3(-3.6 + float(i) * 3.6, 4.25, -2.2))
	elif scene_kind == "cave":
		for i in range(6):
			var ang: float = PI + float(i) * 0.42
			var rx: float = cos(ang) * 9.5
			var rz: float = sin(ang) * 9.5
			_stage_box(Vector3(2.2, 3.4 + float(i % 3) * 1.2, 2.0), back_mat, Vector3(rx, 1.4, rz))
		Models.add_sphere(world, 0.7, Models.mat(Color(0.3, 0.7, 0.25), Color(0.4, 0.9, 0.3), 1.8, 0.5, 0.0, 0.8, true), Vector3(0.6, 3.2, -5.6))
	elif scene_kind == "tower":
		for i in range(5):
			var tx: float = -7.0 + float(i) * 3.5
			_stage_box(Vector3(1.0, 6.0 + float(i % 2) * 2.2, 1.0), back_mat, Vector3(tx, 3.0, -5.6))
		_stage_box(Vector3(9.5, 0.5, 5.5), back_mat, Vector3(0, 5.4, -6.4))
		Models.add_sphere(world, 0.5, glow_mat, Vector3(0, 3.4, -3.6))
	elif scene_kind == "colossus":
		for i in range(6):
			var cx2: float = -8.0 + float(i) * 3.2
			_stage_box(Vector3(1.1, 7.0, 1.1), back_mat, Vector3(cx2, 3.5, -5.8))
		_stage_box(Vector3(12.0, 0.4, 3.0), back_mat, Vector3(0, 0.2, -1.6))
		_stage_box(Vector3(12.0, 0.4, 3.0), back_mat, Vector3(0, 0.2, 2.2))
	elif scene_kind == "dungeon":
		for i in range(5):
			var px2: float = -6.4 + float(i) * 3.2
			_stage_box(Vector3(0.9, 6.2, 0.9), back_mat, Vector3(px2, 3.1, -5.8))
			Models.add_sphere(world, 0.18, Models.mat(Color(1.0, 0.55, 0.25), Color(1.0, 0.5, 0.2), 2.0, 0.3, 0.0, 0.9, true), Vector3(px2, 3.6, -5.2))
		_stage_box(Vector3(3.0, 4.2, 0.7), back_mat, Vector3(0, 2.1, -6.4))
	elif scene_kind == "blizzard":
		for i in range(6):
			var tx2: float = -7.5 + float(i) * 3.0
			_stage_box(Vector3(0.3, 3.6, 0.3), Models.mat(Color(0.14, 0.12, 0.11), Color(0, 0, 0), 0.0, 0.9), Vector3(tx2, 1.8, -5.0 - float(i % 2) * 1.8))
			_stage_box(Vector3(1.6, 0.2, 0.2), Models.mat(Color(0.14, 0.12, 0.11), Color(0, 0, 0), 0.0, 0.9), Vector3(tx2 + 0.5, 3.0, -5.0))
	elif scene_kind == "guild" or scene_kind == "office":
		for i in range(5):
			var gx: float = -8.0 + float(i) * 4.0
			_stage_box(Vector3(0.18, 7.0, 0.18), glow_mat, Vector3(gx, 3.5, -6.6))
		_stage_box(Vector3(16.0, 0.25, 0.4), glow_mat, Vector3(0, 5.2, -6.6))
	elif scene_kind == "castle":
		for i in range(4):
			var cx3: float = -6.6 + float(i) * 4.4
			_stage_box(Vector3(1.3, 7.4, 1.3), back_mat, Vector3(cx3, 3.7, -5.6))
		_stage_box(Vector3(2.6, 3.2, 1.6), Models.mat(Color(0.16, 0.05, 0.06), Color(0, 0, 0), 0.0, 0.7), Vector3(0, 1.6, -6.2))
		_stage_box(Vector3(3.0, 0.25, 1.8), Models.mat(Color(0.7, 0.2, 0.18), Color(0.8, 0.2, 0.16), 1.0, 0.4, 0.5), Vector3(0, 3.3, -6.2))
	elif scene_kind == "jeju":
		_stage_box(Vector3(26.0, 0.1, 14.0), Models.mat(Color(0.06, 0.12, 0.2), Color(0.04, 0.1, 0.18), 0.3, 0.2, 0.1), Vector3(0, 0.05, -4.0))
		Models.add_sphere(world, 1.2, Models.mat(Color(1.0, 0.42, 0.32), Color(1.0, 0.36, 0.26), 2.0, 0.6, 0.0, 0.95, true), Vector3(5.4, 3.4, -10.0))
		_stage_box(Vector3(5.0, 2.0, 3.0), back_mat, Vector3(-4.6, 1.0, -7.6))
	elif scene_kind == "war" or scene_kind == "sky" or scene_kind == "throne":
		for i in range(6):
			var wx: float = -9.0 + float(i) * 3.6
			_stage_box(Vector3(1.8, 3.0 + float(i % 3) * 1.8, 1.6), back_mat, Vector3(wx, 1.5, -6.8 - float(i % 2) * 1.4))
		if scene_kind == "throne":
			_stage_box(Vector3(3.6, 2.2, 2.0), Models.mat(Color(0.16, 0.12, 0.06), Color(0.4, 0.3, 0.1), 0.6, 0.4, 0.7), Vector3(0, 1.1, -6.0))
			for i in range(5):
				Models.add_cone(world, 0.16, 0.9, Models.mat(Color(1.0, 0.8, 0.4), Color(1.0, 0.78, 0.36), 1.8, 0.3, 0.6), Vector3(-1.3 + float(i) * 0.65, 3.1, -6.0))
		elif scene_kind == "sky":
			Models.add_torus(world, 4.6, 4.85, glow_mat, Vector3(0, 0.02, -1.0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif scene_kind == "hospital":
		_stage_box(Vector3(2.4, 0.5, 1.2), Models.mat(Color(0.86, 0.9, 0.94), Color(0, 0, 0), 0.0, 0.7), Vector3(-4.2, 0.55, -2.2))
		_stage_box(Vector3(2.4, 0.12, 1.2), Models.mat(Color(0.78, 0.84, 0.9), Color(0, 0, 0), 0.0, 0.8), Vector3(-4.2, 0.88, -2.2))
		_stage_box(Vector3(0.2, 3.2, 3.4), Models.mat(Color(0.72, 0.8, 0.88), Color(0, 0, 0), 0.0, 0.4, 0.0, 0.45), Vector3(-2.2, 1.6, -2.4))
		_stage_box(Vector3(3.0, 1.8, 0.2), Models.mat(Color(0.2, 0.32, 0.42), Color(0.4, 0.7, 1.0), 0.8, 0.3), Vector3(2.6, 2.2, -6.4))
		_stage_box(Vector3(3.4, 0.3, 0.3), Models.mat(Color(0.86, 0.9, 0.94), Color(0, 0, 0), 0.0, 0.6), Vector3(2.6, 1.2, -6.2))
		_stage_box(Vector3(0.4, 0.9, 0.4), glow_mat, Vector3(-5.6, 0.9, -3.4))
	elif scene_kind == "park":
		for i in range(5):
			var ptx: float = -9.0 + float(i) * 4.6
			_stage_box(Vector3(0.5, 4.2, 0.5), Models.mat(Color(0.14, 0.12, 0.1), Color(0, 0, 0), 0.0, 0.9), Vector3(ptx, 2.1, -6.4))
			Models.add_sphere(world, 1.5, Models.mat(Color(0.12, 0.3, 0.16), Color(0, 0, 0), 0.0, 0.9), Vector3(ptx, 4.6, -6.4))
		_stage_box(Vector3(20.0, 0.3, 1.2), Models.mat(Color(0.2, 0.22, 0.24), Color(0, 0, 0), 0.0, 0.8), Vector3(0, 0.15, -2.0))
		for i in range(3):
			_stage_box(Vector3(2.4, 0.1, 0.4), Models.mat(Color(0.7, 0.2, 0.16), Color(0.9, 0.3, 0.2), 0.8, 0.4), Vector3(-5.0 + float(i) * 5.0, 0.9, -2.0))
	elif scene_kind == "desert":
		for i in range(8):
			var dx: float = -14.0 + float(i) * 4.0
			var dh: float = 1.2 + absf(sin(float(i) * 1.9)) * 2.6
			_stage_box(Vector3(3.2, dh, 2.4), Models.mat(Color(0.3, 0.16, 0.1), Color(0, 0, 0), 0.0, 0.95), Vector3(dx, dh * 0.5 - 0.2, -9.0))
		Models.add_sphere(world, 1.6, Models.mat(Color(1.0, 0.4, 0.2), Color(0.4, 0.12, 0.06), 2.0, 0.8, 0.0, 0.9, true), Vector3(-4.0, 5.4, -10.0))
		for i in range(3):
			_stage_box(Vector3(0.14, 3.4, 0.14), glow_mat, Vector3(-2.0 + float(i) * 2.0, 1.7, -4.0 - float(i % 2) * 1.4))
	elif scene_kind == "insects":
		for i in range(5):
			var aix: float = -8.0 + float(i) * 4.0
			Models.add_torus(world, 1.2, 1.34, Models.mat(Color(0.5, 0.5, 0.42), Color(0.3, 0.3, 0.2), 0.3, 0.6), Vector3(aix, 2.2 + float(i % 2) * 0.8, -6.0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			Models.add_sphere(world, 0.6, Models.mat(Color(0.36, 0.34, 0.26), Color(0.2, 0.2, 0.1), 0.5, 0.6), Vector3(aix + 1.4, 0.5, -5.4))
		_stage_box(Vector3(16.0, 0.2, 8.0), Models.mat(Color(0.1, 0.1, 0.09), Color(0, 0, 0), 0.0, 0.9), Vector3(0, 0.1, -6.0))
	elif scene_kind == "goblin":
		for i in range(4):
			var ggx: float = -7.0 + float(i) * 4.6
			_stage_box(Vector3(1.0, 5.0, 1.0), back_mat, Vector3(ggx, 2.5, -6.4))
			Models.add_sphere(world, 0.22, Models.mat(Color(1.0, 0.6, 0.25), Color(0.8, 0.42, 0.16), 2.0, 0.3, 0.0, 0.9, true), Vector3(ggx, 3.4, -5.8))
		for i in range(3):
			_stage_box(Vector3(1.0, 0.9, 1.0), Models.mat(Color(0.24, 0.18, 0.12), Color(0, 0, 0), 0.0, 0.85), Vector3(-3.6 + float(i) * 3.6, 0.45, -4.6))
	elif scene_kind == "job":
		for i in range(6):
			var jx: float = -9.0 + float(i) * 3.6
			_stage_box(Vector3(1.1, 7.2, 1.1), back_mat, Vector3(jx, 3.6, -6.6))
			Models.add_sphere(world, 0.18, Models.mat(Color(1.0, 0.45, 0.28), Color(0.8, 0.32, 0.18), 2.0, 0.3, 0.0, 0.9, true), Vector3(jx, 3.4, -5.9))
		_stage_box(Vector3(3.2, 2.4, 2.0), Models.mat(Color(0.1, 0.05, 0.06), Color(0.35, 0.07, 0.06), 0.7, 0.4, 0.4), Vector3(0, 1.2, -6.2))
		_stage_box(Vector3(2.0, 1.4, 0.3), Models.mat(Color(0.3, 0.06, 0.06), Color(0.5, 0.12, 0.1), 1.0, 0.4, 0.4), Vector3(0, 2.7, -6.0))
		for i in range(4):
			_stage_box(Vector3(0.5, 1.6, 0.5), back_mat, Vector3(-3.4 + float(i) * 2.2, 0.8, -4.2))
	elif scene_kind == "tokyo":
		for i in range(8):
			var tkx: float = -12.0 + float(i) * 3.4
			var tkh: float = 4.0 + absf(sin(float(i) * 2.1)) * 5.4
			_stage_box(Vector3(2.2, tkh, 1.6), back_mat, Vector3(tkx, tkh * 0.5 - 0.2, -9.0))
			_stage_box(Vector3(0.3, 0.4, 0.1), glow_mat, Vector3(tkx, 2.2 + float(i % 3) * 1.0, -8.2))
		_stage_box(Vector3(5.0, 0.4, 4.0), Models.mat(Color(0.5, 0.16, 0.1), Color(0.5, 0.16, 0.1), 1.2, 0.4), Vector3(1.6, 0.5, -4.2))
	elif scene_kind == "crack":
		for i in range(7):
			var ckx: float = -12.0 + float(i) * 4.0
			var ckh: float = 1.6 + absf(sin(float(i) * 1.3)) * 3.0
			_stage_box(Vector3(2.6, ckh, 2.0), Models.mat(Color(0.12, 0.1, 0.2), Color(0.3, 0.18, 0.6), 0.4, 0.6), Vector3(ckx, ckh * 0.5 + 0.6 + sin(float(i)) * 0.6, -8.0))
		Models.add_sphere(world, 2.2, Models.mat(Color(0.5, 0.3, 1.0), Color(0.3, 0.16, 0.6), 1.6, 0.6, 0.0, 0.5, true), Vector3(0, 5.4, -11.0))
	elif scene_kind == "classroom":
		for i in range(4):
			_stage_box(Vector3(1.9, 1.6, 0.5), Models.mat(Color(0.5, 0.42, 0.3), Color(0, 0, 0), 0.0, 0.85), Vector3(-6.0 + float(i) * 4.0, 1.9, -6.4))
		for i in range(3):
			_stage_box(Vector3(1.4, 0.08, 0.7), Models.mat(Color(0.55, 0.42, 0.28), Color(0, 0, 0), 0.0, 0.8), Vector3(-4.6 + float(i) * 4.2, 0.75, -1.4))
			_stage_box(Vector3(0.1, 0.75, 0.1), Models.mat(Color(0.3, 0.3, 0.34), Color(0, 0, 0), 0.0, 0.6), Vector3(-4.6 + float(i) * 4.2, 0.4, -1.4))
		_stage_box(Vector3(3.4, 2.0, 0.16), Models.mat(Color(0.1, 0.16, 0.24), Color(0.3, 0.55, 0.8), 0.8, 0.3), Vector3(2.4, 2.6, -6.5))
	if not test_mode:
		var p: CPUParticles3D = CPUParticles3D.new()
		p.amount = 22
		p.lifetime = 6.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(10, 2.5, 8)
		p.direction = Vector3(0, 1, 0) if scene_kind != "blizzard" else Vector3(0, -1, 0)
		p.spread = 40.0
		p.gravity = Vector3(0, 0.15, 0) if scene_kind != "blizzard" else Vector3(0, -0.8, 0)
		p.initial_velocity_min = 0.2
		p.initial_velocity_max = 0.7
		p.mesh = Fx._particle_mesh(Color(accent.r, accent.g, accent.b, 0.5), 0.12)
		p.position = Vector3(0, 3.0, 0)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(p)
		p.emitting = true
	if scene_kind == "blizzard":
		_weather_spawn("snow")

# 3.7: environment dressing for every story set - props, emissive panels and
# depth layers that make each location read as a place, not an empty stage.
func _story_dress(scene_kind: String, back_mat: StandardMaterial3D, glow_mat: StandardMaterial3D, pal: Dictionary) -> void:
	var accent: Color = pal["accent"]
	var m_metal: StandardMaterial3D = Models.mat(Color(0.18, 0.2, 0.24), Color(0, 0, 0), 0.0, 0.35, 0.7)
	var m_dark: StandardMaterial3D = Models.mat(Color(0.05, 0.06, 0.08), Color(0, 0, 0), 0.0, 0.85)
	var m_wood: StandardMaterial3D = Models.mat(Color(0.3, 0.2, 0.12), Color(0, 0, 0), 0.0, 0.85)
	var m_white: StandardMaterial3D = Models.mat(Color(0.86, 0.9, 0.94), Color(0, 0, 0), 0.0, 0.6)
	var m_soft: StandardMaterial3D = Models.mat(accent, accent, 1.5, 0.3, 0.0, 0.9, true)
	var m_warm: StandardMaterial3D = Models.mat(Color(1.0, 0.72, 0.36), Color(1.0, 0.66, 0.3), 1.8, 0.3, 0.0, 0.95, true)
	# universal set frame: two tall light posts give depth at the edges of the stage
	for sx in [-1.0, 1.0]:
		_stage_box(Vector3(0.34, 5.2, 0.34), m_metal, Vector3(6.4 * sx, 2.6, -5.4))
		Models.add_sphere(world, 0.15, m_soft, Vector3(6.4 * sx, 5.3, -5.4))
		_stage_box(Vector3(0.5, 0.16, 0.5), m_dark, Vector3(6.4 * sx, 0.08, -5.4))
	if scene_kind == "hospital":
		# bed with rail, pillow, blanket
		_stage_box(Vector3(2.5, 0.16, 1.25), m_white, Vector3(-4.2, 0.92, -2.2))
		_stage_box(Vector3(0.7, 0.18, 0.9), m_white, Vector3(-5.05, 1.08, -2.2))
		_stage_box(Vector3(1.5, 0.1, 1.1), Models.mat(Color(0.4, 0.62, 0.82), Color(0, 0, 0), 0.0, 0.9), Vector3(-3.9, 1.02, -2.2))
		for rz in [-2.7, -1.7]:
			_stage_box(Vector3(1.5, 0.05, 0.05), m_metal, Vector3(-4.2, 1.2, rz))
			_stage_box(Vector3(0.06, 0.5, 0.06), m_metal, Vector3(-3.5, 1.0, rz))
		# IV stand with a glowing drip bag
		_stage_box(Vector3(0.05, 1.8, 0.05), m_metal, Vector3(-5.5, 0.9, -1.2))
		Models.add_box(world, Vector3(0.24, 0.34, 0.12), Models.mat(Color(0.72, 0.92, 1.0), Color(0.5, 0.85, 1.0), 1.4, 0.3, 0.0, 0.9, true), Vector3(-5.24, 1.62, -1.2))
		_stage_box(Vector3(0.6, 0.05, 0.6), m_metal, Vector3(-5.5, 0.04, -1.2))
		# heart monitor on a stand, glowing screen
		_stage_box(Vector3(0.5, 0.3, 0.3), m_dark, Vector3(-2.9, 1.5, -2.9))
		_stage_box(Vector3(0.42, 0.24, 0.02), Models.mat(Color(0.1, 0.5, 0.42), Color(0.3, 1.0, 0.7), 2.0, 0.3, 0.0, 0.95, true), Vector3(-2.9, 1.5, -2.74))
		_stage_box(Vector3(0.06, 1.2, 0.06), m_metal, Vector3(-2.9, 0.6, -2.9))
		# privacy curtains, nightstand, wall notice
		for ci in range(3):
			_stage_box(Vector3(0.1, 2.8, 0.9), Models.mat(Color(0.5, 0.62, 0.72), Color(0, 0, 0), 0.0, 0.95), Vector3(-6.0 + float(ci) * 0.5, 1.7, -4.2))
		_stage_box(Vector3(2.4, 0.06, 0.06), m_metal, Vector3(-5.4, 3.1, -4.2))
		_stage_box(Vector3(0.6, 0.7, 0.5), m_wood, Vector3(-1.9, 0.35, -2.4))
		_stage_box(Vector3(0.3, 0.06, 0.2), m_white, Vector3(-1.9, 0.73, -2.4))
		# ceiling light panels and a doorway frame
		for li in range(3):
			_stage_box(Vector3(2.0, 0.08, 0.7), Models.mat(Color(0.9, 0.96, 1.0), Color(0.75, 0.9, 1.0), 1.3, 0.3, 0.0, 0.95, true), Vector3(-4.0 + float(li) * 4.0, 5.2, -2.0))
		_stage_box(Vector3(1.5, 3.0, 0.2), m_white, Vector3(4.6, 1.5, -4.6))
		_stage_box(Vector3(1.1, 2.5, 0.24), Models.mat(Color(0.2, 0.36, 0.46), Color(0.4, 0.7, 1.0), 0.7, 0.3), Vector3(4.6, 1.25, -4.58))
	elif scene_kind == "classroom":
		_stage_box(Vector3(3.2, 0.12, 0.9), m_wood, Vector3(0.0, 0.78, -3.4))
		_stage_box(Vector3(0.3, 0.78, 0.7), m_wood, Vector3(-1.2, 0.39, -3.4))
		_stage_box(Vector3(0.3, 0.78, 0.7), m_wood, Vector3(1.2, 0.39, -3.4))
		for bi in range(4):
			_stage_box(Vector3(0.34, 0.06, 0.26), Models.mat(Color(0.7, 0.24, 0.2 + 0.08 * float(bi)), Color(0, 0, 0), 0.0, 0.8), Vector3(-1.0 + float(bi) * 0.6, 0.9, -3.35))
		var clock: MeshInstance3D = Models.add_torus(world, 0.34, 0.42, m_white, Vector3(3.4, 4.0, -6.3))
		clock.rotation_degrees = Vector3(90, 0, 0)
		for wi in range(2):
			_stage_box(Vector3(1.8, 1.6, 0.12), Models.mat(Color(0.3, 0.5, 0.7), Color(0.4, 0.65, 0.9), 0.6, 0.3), Vector3(-4.6 + float(wi) * 3.2, 2.4, -6.3))
			_stage_box(Vector3(2.0, 0.08, 0.16), m_wood, Vector3(-4.6 + float(wi) * 3.2, 1.56, -6.28))
		_stage_box(Vector3(4.6, 0.1, 0.2), m_wood, Vector3(2.4, 1.55, -6.36))
	elif scene_kind == "park":
		for li2 in range(2):
			var lx: float = -5.0 + float(li2) * 10.0
			_stage_box(Vector3(0.14, 3.4, 0.14), m_metal, Vector3(lx, 1.7, -3.4))
			Models.add_sphere(world, 0.24, m_warm, Vector3(lx, 3.5, -3.4))
		for bi2 in range(3):
			_stage_box(Vector3(1.8, 0.1, 0.3), m_wood, Vector3(4.6, 0.55 + float(bi2) * 0.18, -1.8 - float(bi2) * 0.1))
		_stage_box(Vector3(0.14, 0.55, 1.1), m_metal, Vector3(3.8, 0.28, -2.0))
		_stage_box(Vector3(0.14, 0.55, 1.1), m_metal, Vector3(5.4, 0.28, -2.0))
		for bi3 in range(3):
			var bush: MeshInstance3D = Models.add_sphere(world, 0.7, Models.mat(Color(0.1, 0.26, 0.14), Color(0, 0, 0), 0.0, 0.9), Vector3(-6.5 + float(bi3) * 1.3, 0.5, -4.6))
			bush.scale = Vector3(1.2, 0.8, 1.0)
	elif scene_kind == "city" or scene_kind == "office" or scene_kind == "guild":
		for li3 in range(2):
			var cx: float = -5.4 + float(li3) * 10.8
			_stage_box(Vector3(0.12, 4.2, 0.12), m_metal, Vector3(cx, 2.1, -2.6))
			Models.add_sphere(world, 0.2, m_soft, Vector3(cx + 0.4, 4.2, -2.6))
			_stage_box(Vector3(0.9, 0.08, 0.08), m_metal, Vector3(cx + 0.4, 4.25, -2.6))
		for ni in range(4):
			var nx: float = -6.0 + float(ni) * 4.0
			_stage_box(Vector3(0.5, 1.8 + float(ni % 2) * 0.6, 0.12), Models.mat(Color(0.9, 0.3 + 0.12 * float(ni), 0.4), Color(1.0, 0.35, 0.45), 1.6, 0.3, 0.0, 0.9, true), Vector3(nx, 3.4, -7.4))
		_stage_box(Vector3(12.0, 0.03, 0.3), m_soft, Vector3(0, 0.02, 2.8))
	elif scene_kind == "temple" or scene_kind == "job":
		for bx in [-3.4, 3.4]:
			_stage_box(Vector3(0.5, 0.9, 0.5), m_dark, Vector3(bx, 0.45, -3.2))
			Models.add_sphere(world, 0.28, m_warm, Vector3(bx, 1.12, -3.2))
		_stage_box(Vector3(8.0, 0.18, 0.8), m_dark, Vector3(0, 0.09, -3.2))
		for si in range(3):
			_stage_box(Vector3(7.0 - float(si) * 1.4, 0.16, 0.6), m_dark, Vector3(0, 0.08, -4.4 - float(si) * 0.7))
	elif scene_kind == "subway":
		_stage_box(Vector3(12.0, 0.05, 0.22), Models.mat(Color(0.95, 0.8, 0.2), Color(0.8, 0.66, 0.16), 1.0, 0.4), Vector3(0, 0.03, 0.0))
		for ti in range(5):
			_stage_box(Vector3(1.4, 0.06, 0.3), Models.mat(Color(0.8, 0.95, 1.0), Color(0.65, 0.88, 1.0), 1.4, 0.3), Vector3(-4.4 + float(ti) * 2.2, 4.2, -6.4))
		_stage_box(Vector3(2.6, 0.12, 0.4), m_metal, Vector3(3.6, 0.55, -2.4))
		_stage_box(Vector3(0.1, 0.55, 0.4), m_metal, Vector3(2.4, 0.28, -2.4))
		_stage_box(Vector3(0.1, 0.55, 0.4), m_metal, Vector3(4.8, 0.28, -2.4))
	elif scene_kind == "cave":
		for ci2 in range(5):
			var stx: float = -6.0 + float(ci2) * 3.0
			Models.add_cone(world, 0.45, 1.8 + float(ci2 % 2) * 0.8, back_mat, Vector3(stx, 0.9, -4.4))
		for mi in range(4):
			Models.add_sphere(world, 0.14, Models.mat(Color(0.4, 0.95, 0.6), Color(0.4, 0.95, 0.6), 1.8, 0.3, 0.0, 0.9, true), Vector3(-4.6 + float(mi) * 3.0, 0.15, -2.6 - float(mi % 2) * 1.2))
	elif scene_kind == "tower" or scene_kind == "colossus":
		for ti2 in range(3):
			_stage_box(Vector3(5.4 - float(ti2) * 1.4, 0.14, 0.5), m_metal, Vector3(0, 0.07, -2.4 - float(ti2) * 0.6))
		for ti3 in range(2):
			Models.add_sphere(world, 0.2, m_warm, Vector3(-4.2 + float(ti3) * 8.4, 2.4, -4.8))
	elif scene_kind == "dungeon" or scene_kind == "castle":
		for bx2 in [-3.0, 3.0]:
			_stage_box(Vector3(0.45, 0.8, 0.45), m_dark, Vector3(bx2, 0.4, -3.6))
			Models.add_sphere(world, 0.24, m_warm, Vector3(bx2, 1.0, -3.6))
		_stage_box(Vector3(2.0, 0.04, 6.0), Models.mat(Color(0.42, 0.08, 0.08), Color(0, 0, 0), 0.0, 0.95), Vector3(0, 0.02, -0.6))
		var chan: MeshInstance3D = Models.add_torus(world, 0.9, 1.05, m_metal, Vector3(0, 4.8, -2.0))
		chan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Models.add_sphere(world, 0.2, m_warm, Vector3(0, 4.5, -2.0))
	elif scene_kind == "blizzard":
		for ii in range(5):
			var ix: float = -5.0 + float(ii) * 2.5
			Models.add_cone(world, 0.4, 2.0 + float(ii % 2) * 1.2, Models.mat(Color(0.6, 0.78, 0.9), Color(0.3, 0.5, 0.7), 0.4, 0.2, 0.1), Vector3(ix, 1.0, -3.8 - float(ii % 2) * 1.0))
	elif scene_kind == "jeju" or scene_kind == "war" or scene_kind == "sky" or scene_kind == "throne":
		for fi in range(4):
			var fx: float = -7.0 + float(fi) * 4.6
			_stage_box(Vector3(1.4, 0.7, 1.2), back_mat, Vector3(fx, 0.35, -2.8 - float(fi % 2) * 1.2))
		var rng_j: MeshInstance3D = Models.add_torus(world, 2.2, 2.45, m_soft, Vector3(0, 0.04, 1.0))
		rng_j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif scene_kind == "desert":
		for ri in range(4):
			Models.add_sphere(world, 0.6, Models.mat(Color(0.36, 0.2, 0.12), Color(0, 0, 0), 0.0, 0.95), Vector3(-6.0 + float(ri) * 4.0, 0.3, -3.6 - float(ri % 2) * 1.2))
		for bi4 in range(3):
			_stage_box(Vector3(0.9, 0.08, 0.12), m_white, Vector3(-3.0 + float(bi4) * 3.0, 0.06, -0.8))
	elif scene_kind == "insects" or scene_kind == "goblin":
		for ei in range(4):
			Models.add_sphere(world, 0.36, Models.mat(Color(0.44, 0.4, 0.28), Color(0.2, 0.18, 0.1), 0.3, 0.7), Vector3(-5.4 + float(ei) * 3.6, 0.5, -3.0 - float(ei % 2) * 1.4))
			_stage_box(Vector3(0.8, 0.6, 0.8), m_wood, Vector3(-4.2 + float(ei) * 2.8, 0.3, 2.6))
		Models.add_sphere(world, 0.2, m_warm, Vector3(0, 0.3, 2.4))
	elif scene_kind == "tokyo" or scene_kind == "dawn":
		for fi2 in range(4):
			var fx2: float = -5.4 + float(fi2) * 3.6
			_stage_box(Vector3(0.4, 2.2 + float(fi2 % 2) * 0.8, 0.1), Models.mat(Color(0.9, 0.42, 0.3), Color(1.0, 0.4, 0.28), 1.5, 0.3, 0.0, 0.9, true), Vector3(fx2, 2.2, -7.6))
	elif scene_kind == "crack":
		for fi3 in range(3):
			var cr: MeshInstance3D = Models.add_cone(world, 0.4, 2.4, Models.mat(Color(0.2, 0.14, 0.34), Color(0.5, 0.3, 1.0), 0.8, 0.4), Vector3(-4.0 + float(fi3) * 4.0, 1.4 + float(fi3 % 2) * 1.2, -4.6))
			cr.rotation_degrees = Vector3(0, 0, 18.0 * float(fi3 - 1))

func _story_build_model(who: String, variant: String = "") -> Dictionary:
	var w: String = who.to_upper()
	if w == "STATUE OF GOD":
		return Models.build_boss_variant("absolute", Color(1.0, 0.78, 0.36))
	if w == "STONE GOLEM":
		return Models.build_boss_variant("stone_colossus", Color(0.55, 0.85, 1.0))
	if w == "KASAKA":
		return Models.build_boss_variant("serpent", Color(0.45, 0.95, 0.35))
	if w == "KAISELLIN":
		return Models.build_boss_variant("wyvern", Color(0.9, 0.35, 0.3))
	if w == "GIANT ARACHNID BURYURA":
		return Cast.build_beast("SPIDER", Color(0.3, 0.28, 0.26))
	if w == "CERBERUS":
		return Cast.build_beast("HOUND", Color(0.16, 0.12, 0.12))
	if w == "ICE BEAR ALPHA":
		return Cast.build_beast("BEAR", Color(0.85, 0.9, 0.95))
	if w == "ANT QUEEN":
		return Cast.build_beast("ANT QUEEN", Color(0.34, 0.26, 0.2))
	if w == "NAGA BOSS":
		return Cast.build_beast("NAGA", Color(0.2, 0.5, 0.46))
	if w == "KAMISH":
		return Cast.build_beast("KAMISH", Color(0.1, 0.08, 0.12))
	if w == "ABSOLUTE BEING":
		return Models.build_boss_variant("absolute", Color(1.0, 0.7, 0.3))
	return Cast.build_character(who, variant)

func _spawn_story_cast(ch: Dictionary) -> void:
	var hero_var: String = "gown" if story_scene_kind == "hospital" else ""
	story_hero = _story_build_model("JINWOO", hero_var)
	world.add_child(story_hero["root"])
	var hroot: Node3D = story_hero["root"]
	hroot.position = Vector3(-1.5, 0.0, 0.9)
	var hyaw: float = 1.55
	hroot.rotation.y = hyaw
	story_hero["st"] = {"kind": "idle", "t": 0.0, "dur": 1.0, "sd": 0.0, "yaw": hyaw}
	story_actor_b = null
	story_actor_b_who = ""
	story_actor_b_temp = false
	story_comp_nodes.clear()
	story_cast_nodes.clear()
	var cast_arr: Array = ch.get("cast", [])
	var spots: Array = [Vector3(2.0, 0.0, 0.4), Vector3(2.9, 0.0, 1.5), Vector3(2.6, 0.0, -0.9), Vector3(3.9, 0.0, 0.3), Vector3(1.4, 0.0, 1.9), Vector3(3.4, 0.0, 2.5)]
	var others: Array = []
	for i in range(cast_arr.size()):
		var key: String = str(cast_arr[i])
		if key.to_upper() == "JINWOO":
			continue
		others.append(key)
	var si: int = 0
	for i in range(others.size()):
		if si >= spots.size():
			break
		var key: String = str(others[i])
		var variant: String = ""
		if story_scene_kind == "hospital" and key.to_upper() == "JINAH":
			variant = "uniform_school"
		var md: Dictionary = _story_build_model(key, variant)
		world.add_child(md["root"])
		var pos_v: Vector3 = spots[si]
		(md["root"] as Node3D).position = pos_v
		var yaw: float = atan2(-1.5 - pos_v.x, 0.9 - pos_v.z)
		(md["root"] as Node3D).rotation.y = yaw
		md["st"] = {"kind": "idle", "t": 0.0, "dur": 1.0, "sd": 1.3 + float(si) * 1.7, "yaw": yaw}
		md["home"] = pos_v
		story_comp_nodes.append(md)
		story_cast_nodes[key.to_upper()] = md
		si += 1

func _story_set_actor_b(who: String) -> void:
	if who == story_actor_b_who and story_actor_b != null:
		return
	if story_cast_nodes.has(who):
		story_actor_b_who = who
		story_actor_b = story_cast_nodes[who]
		story_actor_b_temp = false
		return
	if story_actor_b != null and story_actor_b_temp and is_instance_valid(story_actor_b.get("root")):
		(story_actor_b["root"] as Node3D).queue_free()
	story_actor_b_who = who
	story_actor_b = _story_build_model(who)
	story_actor_b_temp = true
	world.add_child(story_actor_b["root"])
	var root_b: Node3D = story_actor_b["root"]
	var from_v: Vector3 = Vector3(4.2, 0.0, 0.2)
	var to_v: Vector3 = Vector3(2.2, 0.0, 0.5)
	root_b.position = from_v
	var yaw_b: float = atan2(-1.5 - to_v.x, 0.9 - to_v.z)
	root_b.rotation.y = yaw_b
	story_actor_b["st"] = {"kind": "walk", "t": 0.0, "dur": 0.85, "sd": 2.1, "yaw": yaw_b, "from": from_v, "to": to_v, "hop": 0.0}

func _story_pose(md: Dictionary, arm_deg: float, dur: float = 0.35) -> void:
	if md == null or not md.has("arm_r"):
		return
	var arm: Node3D = md["arm_r"]
	if arm == null or not is_instance_valid(arm):
		return
	var tw: Tween = arm.create_tween()
	tw.tween_property(arm, "rotation_degrees", Vector3(arm_deg, 0.0, 0.0), dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

# ---------------- 3.7: story stage animation director ----------------
func _story_actor_md(who: String) -> Variant:
	var w: String = who.to_upper()
	if w == "JINWOO":
		return story_hero
	if w == "NARRATOR" or w == "SYSTEM":
		return null
	if story_actor_b != null and story_actor_b_who == w:
		return story_actor_b
	if story_cast_nodes.has(w):
		return story_cast_nodes[w]
	if story_actor_b != null and story_actor_b.has("root") and is_instance_valid(story_actor_b["root"]):
		return story_actor_b
	return null

func _story_state(md: Variant, kind: String, dur: float, extra: Dictionary = {}) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	var m: Dictionary = md
	if not m.has("root") or not m.has("hips"):
		return
	var root: Node3D = m["root"]
	if root == null or not is_instance_valid(root):
		return
	var old_kind: String = ""
	var sd_v: float = 0.0
	var yaw_v: float = root.rotation.y
	if m.has("st"):
		var ost: Dictionary = m["st"]
		old_kind = str(ost.get("kind", ""))
		sd_v = float(ost.get("sd", 0.0))
		yaw_v = float(ost.get("yaw", root.rotation.y))
	if (old_kind == "react" or old_kind == "hold") and kind != "react" and kind != "hold":
		root.rotation.x = 0.0
		root.position.y = 0.0
	var st: Dictionary = {"kind": kind, "t": 0.0, "dur": max(dur, 0.05), "sd": sd_v, "yaw": yaw_v}
	for k in extra.keys():
		st[k] = extra[k]
	m["st"] = st

func _story_tick_actor(md: Variant, dt: float) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	var m: Dictionary = md
	if not m.has("root") or not m.has("hips"):
		return
	var root: Node3D = m["root"]
	if root == null or not is_instance_valid(root):
		return
	if not m.has("st"):
		m["st"] = {"kind": "idle", "t": 0.0, "dur": 1.0, "sd": 0.0, "yaw": root.rotation.y}
	var st: Dictionary = m["st"]
	st["t"] = float(st["t"]) + dt
	var kind: String = str(st.get("kind", "idle"))
	var dur: float = max(float(st.get("dur", 1.0)), 0.05)
	var p: float = clamp(float(st["t"]) / dur, 0.0, 1.0)
	var sd: float = float(st.get("sd", 0.0))
	if kind == "walk" or kind == "run":
		var r: float = 0.62
		if kind == "run":
			r = 1.0
		Anim.locomotion(m, story_stage_t * (10.0 if r > 0.9 else 6.6) + sd, r)
		var from_v: Vector3 = st.get("from", root.position)
		var to_v: Vector3 = st.get("to", root.position)
		root.position = from_v.lerp(to_v, Anim.smooth(p))
		if p >= 1.0:
			root.position = Vector3(to_v.x, 0.0, to_v.z)
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "leap":
		Anim.locomotion(m, story_stage_t * 1.3 + sd, 0.0)
		Anim.react(m, "jump_back", p)
		var f2: Vector3 = st.get("from", root.position)
		var t2: Vector3 = st.get("to", root.position)
		var q: Vector3 = f2.lerp(t2, Anim.smooth(p))
		q.y = sin(p * PI) * float(st.get("hop", 0.5))
		root.position = q
		if p >= 1.0:
			root.position = Vector3(t2.x, 0.0, t2.z)
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "gesture":
		Anim.locomotion(m, story_stage_t * 1.3 + sd, 0.0)
		Anim.gesture(m, str(st.get("g", "talk")), float(st["t"]))
		if p >= 1.0:
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "strike":
		Anim.strike(m, p, int(st.get("style", 0)))
		if p >= 1.0:
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "lunge":
		var f3: Vector3 = st.get("from", root.position)
		var t3: Vector3 = st.get("to", root.position)
		root.position = f3.lerp(t3, Anim.ease_out(min(p * 1.5, 1.0)))
		Anim.strike(m, clamp((p - 0.22) / 0.5, 0.0, 1.0), int(st.get("style", 0)))
		if p >= 1.0:
			root.position = Vector3(t3.x, 0.0, t3.z)
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "roll":
		Anim.roll(m, p)
		var f4: Vector3 = st.get("from", root.position)
		var t4: Vector3 = st.get("to", root.position)
		root.position = f4.lerp(t4, Anim.smooth(p))
		root.position.y = sin(p * PI) * 0.12
		if p >= 1.0:
			root.position = Vector3(t4.x, 0.0, t4.z)
			st["kind"] = "idle"
			st["t"] = 0.0
	elif kind == "react":
		Anim.react(m, str(st.get("r", "recoil")), p)
		if p >= 1.0:
			var rn: String = str(st.get("r", "recoil"))
			if rn == "fall" or rn == "kneel":
				st["kind"] = "hold"
				st["t"] = 0.0
			else:
				st["kind"] = "idle"
				st["t"] = 0.0
	elif kind == "hold":
		Anim.react(m, str(st.get("r", "kneel")), 1.0)
	else:
		Anim.locomotion(m, story_stage_t * 1.45 + sd, 0.0)
	if st.has("yaw"):
		root.rotation.y = lerp_angle(root.rotation.y, float(st["yaw"]), clamp(dt * 5.5, 0.0, 1.0))

func _story_shot(w: String, line_idx: int, speaker_md: Variant) -> void:
	var hero_pos: Vector3 = Vector3(-1.5, 0.0, 0.9)
	if story_hero != null and story_hero.has("root") and is_instance_valid(story_hero["root"]):
		hero_pos = (story_hero["root"] as Node3D).position
	var sp_pos: Vector3 = hero_pos
	var has_sp: bool = false
	if typeof(speaker_md) == TYPE_DICTIONARY and (speaker_md as Dictionary).has("root") and is_instance_valid((speaker_md as Dictionary)["root"]):
		sp_pos = ((speaker_md as Dictionary)["root"] as Node3D).position
		has_sp = true
	if not has_sp and story_actor_b != null and story_actor_b.has("root") and is_instance_valid(story_actor_b["root"]):
		sp_pos = (story_actor_b["root"] as Node3D).position
		has_sp = true
	if not has_sp:
		sp_pos = hero_pos + Vector3(3.0, 0.0, -0.4)
	var mid: Vector3 = (hero_pos + sp_pos) * 0.5
	var shot: int = int(abs(line_idx + story_chapter)) % 5
	var tpos: Vector3 = Vector3(mid.x, 2.0, 6.4)
	var tlook: Vector3 = Vector3(mid.x, 1.3, mid.z)
	var fov: float = 56.0
	if w == "SYSTEM":
		tpos = Vector3(0.0, 2.5, 6.0)
		tlook = Vector3(0.0, 2.1, -0.6)
		fov = 54.0
	elif w == "STATUE OF GOD":
		tpos = Vector3(mid.x * 0.4, 1.3, 5.2)
		tlook = Vector3(mid.x * 0.4, 2.6, mid.z)
		fov = 58.0
	elif shot == 0:
		tpos = Vector3(mid.x + 0.2, 2.0, 6.4)
		tlook = Vector3(mid.x, 1.28, mid.z)
		fov = 58.0
	elif shot == 1:
		# hero over-the-shoulder toward the speaker
		var dir_hs: Vector3 = (sp_pos - hero_pos)
		dir_hs.y = 0.0
		if dir_hs.length() < 0.1:
			dir_hs = Vector3(1.0, 0.0, -0.4)
		dir_hs = dir_hs.normalized()
		tpos = hero_pos - dir_hs * 1.35 + Vector3(0.0, 1.72, 1.35)
		tlook = sp_pos + Vector3(0.0, 1.32, 0.0)
		fov = 50.0
	elif shot == 2:
		# close on the speaker, from the hero's side
		var dir_sh: Vector3 = (hero_pos - sp_pos)
		dir_sh.y = 0.0
		if dir_sh.length() < 0.1:
			dir_sh = Vector3(-1.0, 0.0, 0.3)
		dir_sh = dir_sh.normalized()
		tpos = sp_pos + dir_sh * 0.9 + Vector3(0.25, 1.45, 1.95)
		tlook = sp_pos + Vector3(0.0, 1.3, 0.0)
		fov = 43.0
	elif shot == 3:
		# low angle on the hero
		var dir_hs2: Vector3 = (sp_pos - hero_pos)
		dir_hs2.y = 0.0
		if dir_hs2.length() < 0.1:
			dir_hs2 = Vector3(1.0, 0.0, -0.4)
		dir_hs2 = dir_hs2.normalized()
		tpos = hero_pos - dir_hs2 * 1.25 + Vector3(0.5, 0.72, 2.05)
		tlook = hero_pos + Vector3(0.0, 1.42, 0.0)
		fov = 51.0
	else:
		# side profile two-shot, flipping sides line by line
		var side_x: float = 0.85 if line_idx % 2 == 0 else -0.85
		tpos = mid + Vector3(side_x, 1.65, 5.1)
		tlook = mid + Vector3(0.0, 1.25, 0.0)
		fov = 54.0
	story_cam_pos = tpos
	story_cam_look = tlook
	story_cam_tpos = tpos
	story_cam_tlook = tlook
	story_fov_target = fov

func _story_step(md: Variant, line_idx: int) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	var m: Dictionary = md
	if not m.has("root") or not is_instance_valid(m["root"]):
		return
	var root: Node3D = m["root"]
	var from_v: Vector3 = root.position
	var to_v: Vector3 = from_v
	if m == story_hero:
		var marks: Array = [Vector3(-2.3, 0.0, 0.7), Vector3(-1.1, 0.0, 0.5), Vector3(-1.8, 0.0, 1.25)]
		to_v = marks[abs(line_idx) % marks.size()]
	else:
		if m.has("home"):
			var home: Vector3 = m["home"]
			to_v = home + Vector3(0.42 * (1.0 if line_idx % 2 == 0 else -1.0), 0.0, 0.3)
		else:
			to_v = from_v + Vector3(-0.45, 0.0, 0.35)
	var dv: Vector3 = to_v - from_v
	if dv.length() < 0.15:
		return
	var yw: float = atan2(dv.x, dv.z)
	_story_state(m, "walk", 1.05, {"from": from_v, "to": to_v})
	if m.has("st"):
		(m["st"] as Dictionary)["yaw"] = yw

func _story_lunge(md: Variant, target: Variant, style: int = 0) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	var m: Dictionary = md
	if not m.has("root") or not is_instance_valid(m["root"]):
		return
	var root: Node3D = m["root"]
	var from_v: Vector3 = root.position
	var to_v: Vector3 = from_v
	var yw: float = root.rotation.y
	if typeof(target) == TYPE_DICTIONARY and (target as Dictionary).has("root") and is_instance_valid((target as Dictionary)["root"]):
		var tp: Vector3 = ((target as Dictionary)["root"] as Node3D).position
		var dv: Vector3 = tp - from_v
		dv.y = 0.0
		if dv.length() > 0.1:
			yw = atan2(dv.x, dv.z)
			if dv.length() > 1.7:
				to_v = from_v + dv.normalized() * (dv.length() - 1.35)
			else:
				to_v = from_v + dv.normalized() * 0.35
	_story_state(m, "lunge", 0.78, {"from": from_v, "to": to_v, "style": style})
	if m.has("st"):
		(m["st"] as Dictionary)["yaw"] = yw
	slow_motion(0.55, 0.25)
	if typeof(target) == TYPE_DICTIONARY and (target as Dictionary).has("root") and is_instance_valid((target as Dictionary)["root"]):
		var hit_p: Vector3 = ((target as Dictionary)["root"] as Node3D).position + Vector3(0, 1.1, 0)
		Fx.spark_burst(world, hit_p, Color(0.85, 0.95, 1.0), Vector3(0.1, 0.4, -0.4), 14, 1.4)
		Fx.ring_pulse(world, Vector3(hit_p.x, 0.08, hit_p.z), Color(0.7, 0.9, 1.0), 2.6, 0.4)

func _story_leap(md: Variant, dx: float, dz: float = 0.0) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	var m: Dictionary = md
	if not m.has("root") or not is_instance_valid(m["root"]):
		return
	var root: Node3D = m["root"]
	var from_v: Vector3 = root.position
	var to_v: Vector3 = from_v + Vector3(dx, 0.0, dz)
	_story_state(m, "leap", 0.55, {"from": from_v, "to": to_v, "hop": 0.55})

func _story_react(md: Variant, kind: String, dur: float) -> void:
	if typeof(md) != TYPE_DICTIONARY:
		return
	_story_state(md, "react", dur, {"r": kind})

func _story_auto_action(w: String, low: String, line_idx: int, speaker_md: Variant) -> void:
	var hero: Variant = story_hero
	var target: Variant = story_actor_b if story_actor_b != null else speaker_md
	if w == "NARRATOR" or w == "SYSTEM":
		if low.find("walked") >= 0 or low.find("stepped") >= 0 or low.find("came out") >= 0 or low.find("went down") >= 0 or low.find("came down") >= 0:
			_story_step(hero, line_idx)
		if low.find("ran ") >= 0 or low.find("charged") >= 0 or low.find("rushed") >= 0 or low.find("he went up") >= 0:
			_story_lunge(hero, target, 1)
		if low.find("struck") >= 0 or low.find("slashed") >= 0 or low.find("cut through") >= 0 or low.find("blade came down") >= 0:
			if speaker_md != null and speaker_md != hero:
				_story_lunge(speaker_md, hero, 0)
			else:
				_story_lunge(hero, target, 0)
		if low.find("fell") >= 0 or low.find("collapsed") >= 0 or low.find("did not get up") >= 0 or low.find("died") >= 0 or low.find("came apart") >= 0 or low.find("in pieces") >= 0:
			if target != null:
				_story_react(target, "fall", 0.7)
		if low.find("knelt") >= 0 or low.find("kneel") >= 0 or low.find("kneeling") >= 0:
			_story_react(hero, "kneel", 0.6)
		if low.find("jumped") >= 0 or low.find("leapt") >= 0 or low.find("backed away") >= 0 or low.find("stumbled back") >= 0:
			_story_leap(hero, -0.8, 0.2)
		if low.find("stood") >= 0 or low.find("rose") >= 0 or low.find("got up") >= 0 or low.find("woke") >= 0:
			_story_react(hero, "rise", 0.65)
		if low.find("shouted") >= 0 or low.find("yelled") >= 0 or low.find("screamed") >= 0 or low.find("roared") >= 0:
			if speaker_md != null:
				_story_state(speaker_md, "gesture", 1.6, {"g": "point"})
	else:
		if speaker_md != null:
			if low.find("...") >= 0:
				_story_state(speaker_md, "gesture", 1.5, {"g": "cross"})
			elif low.find("!") >= 0 or low.find("shout") >= 0:
				_story_state(speaker_md, "gesture", 1.4, {"g": "point"})
		# characters physically reposition through the scene
		if line_idx % 4 == 1:
			if w == "JINWOO":
				_story_step(target, line_idx)
			else:
				_story_step(hero, line_idx)
		elif line_idx % 4 == 3:
			if w == "JINWOO":
				_story_step(hero, line_idx)
			else:
				_story_step(speaker_md, line_idx)

func _story_cut_anim(cut: String, speaker_md: Variant) -> void:
	var hero: Variant = story_hero
	var target: Variant = story_actor_b if story_actor_b != null else speaker_md
	if cut == "statue":
		_story_leap(hero, -0.7, 0.3)
		if story_comp_nodes.size() > 0:
			_story_react(story_comp_nodes[0], "recoil", 0.5)
	elif cut == "finish" or cut == "smash":
		_story_lunge(hero, target, 1)
		if target != null and target != hero:
			_story_react(target, "fall", 0.75)
	elif cut == "lightning":
		_story_lunge(hero, target, 0)
	elif cut == "dagger":
		_story_state(hero, "strike", 0.62, {"style": 2})
	elif cut == "qualify" or cut == "wake" or cut == "cup" or cut == "arise":
		_story_state(hero, "gesture", 2.1, {"g": "raise"})
	elif cut == "heal":
		_story_state(hero, "gesture", 1.7, {"g": "reach"})
	elif cut == "arise_try":
		_story_state(hero, "gesture", 1.6, {"g": "reach"})
	elif cut == "summon":
		_story_state(hero, "gesture", 1.8, {"g": "point"})
	elif cut == "domain":
		_story_state(hero, "gesture", 1.8, {"g": "guard"})

func story_stage_line(who: String, line_idx: int, total: int) -> void:
	if not story_active:
		return
	var ch: Dictionary = story_chapter_by_n(story_chapter)
	var lines_arr: Array = ch.get("lines", [])
	var txt: String = ""
	if line_idx >= 0 and line_idx < lines_arr.size():
		txt = str((lines_arr[line_idx] as Array)[1])
	var w: String = who.to_upper()
	var low: String = txt.to_lower()
	var speaker_md: Variant = _story_actor_md(w)
	# 3.7: a new camera shot and a speaker animation on every line
	_story_shot(w, line_idx, speaker_md)
	if w == "SYSTEM":
		if story_sys_node != null and is_instance_valid(story_sys_node):
			story_sys_node.queue_free()
		var pill: Dictionary = Models.make_pill(world, "[ SYSTEM ]", Vector3(0.0, 3.2, -1.2), 0.012, Color(0.62, 0.92, 1.0))
		story_sys_node = pill["root"] if typeof(pill) == TYPE_DICTIONARY and pill.has("root") else null
		if story_sys_node != null:
			story_sys_node.scale = Vector3(0.6, 0.6, 0.6)
			var tw: Tween = story_sys_node.create_tween()
			tw.tween_property(story_sys_node, "scale", Vector3(1.0, 1.0, 1.0), 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		_story_state(story_hero, "gesture", 1.6, {"g": "reach"})
	elif w == "NARRATOR":
		pass
	elif w == "JINWOO":
		_story_state(story_hero, "gesture", 1.8, {"g": "point" if low.find("!") >= 0 else "talk"})
		if story_actor_b != null and story_actor_b != story_hero and is_instance_valid(story_actor_b.get("root")):
			_story_state(story_actor_b, "idle", 1.0)
	else:
		if speaker_md == null:
			_story_set_actor_b(w)
			speaker_md = _story_actor_md(w)
		if speaker_md != null and speaker_md != story_hero:
			var gk: String = "talk"
			if low.find("...") >= 0:
				gk = "cross"
			elif low.find("!") >= 0:
				gk = "point"
			_story_state(speaker_md, "gesture", 1.9, {"g": gk})
		if story_actor_b == null or story_actor_b != speaker_md:
			_story_state(story_hero, "idle", 1.0)
	_story_auto_action(w, low, line_idx, speaker_md)
	var cut: String = ""
	if line_idx >= 0 and line_idx < lines_arr.size():
		var ln_arr: Array = lines_arr[line_idx]
		if ln_arr.size() >= 3:
			cut = str(ln_arr[2])
	if cut != "" and not bool(story_beat_done.get("cut_%d" % line_idx, false)):
		story_beat_done["cut_%d" % line_idx] = true
		_story_cut(cut, line_idx, w, total)
		_story_cut_anim(cut, speaker_md)

func _story_target_pos() -> Vector3:
	if story_actor_b != null and is_instance_valid(story_actor_b.get("root")):
		return (story_actor_b["root"] as Node3D).global_position
	if story_comp_nodes.size() > 0:
		var last: Variant = story_comp_nodes[story_comp_nodes.size() - 1]
		if typeof(last) == TYPE_DICTIONARY and (last as Dictionary).has("root") and is_instance_valid((last as Dictionary)["root"]):
			return ((last as Dictionary)["root"] as Node3D).global_position
	return Vector3(1.6, 0.0, 0.5)

func _story_spawn_shadow(pos_v: Vector3, col: Color, count: int = 1) -> void:
	for i in range(count):
		var ang: float = float(i) * 1.05 + 0.4
		var off: Vector3 = Vector3(sin(ang), 0.0, cos(ang)) * (1.1 + 0.5 * float(i))
		var sh: Dictionary = Models.build_shadow_class(col, str(Combat.SHADOW_CLASSES[i % Combat.SHADOW_CLASSES.size()]), i % 6, 1, false, 0)
		var r: Node3D = sh["root"]
		world.add_child(r)
		var p: Vector3 = pos_v + Vector3(-0.5, 0.0, 0.3) + off
		r.position = Vector3(p.x, -1.8, p.z)
		var tw: Tween = r.create_tween()
		tw.tween_interval(0.15 * float(i))
		tw.tween_property(r, "position", Vector3(p.x, 0.0, p.z), 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func _story_cut(cut: String, line_idx: int, w: String, total: int) -> void:
	var tpos: Vector3 = _story_target_pos()
	if cut == "statue":
		slow_motion(0.45, 0.4)
		cam_shake = max(cam_shake, 0.5)
		Fx.ring_pulse(world, tpos, Color(1.0, 0.78, 0.36), 7.0, 0.6)
		Fx.ground_crack(world, tpos, Color(1.0, 0.7, 0.3), 4.5, 0.8)
		story_cam_tpos = Vector3(0.0, 1.2, 5.4)
		story_cam_tlook = Vector3(tpos.x * 0.5, 2.6, tpos.z * 0.5)
		if audio != null:
			audio.play("crit", 0.7, 0.8)
		_dbg("[GATES] STORY_CUT_STATUE %d" % story_chapter)
	elif cut == "qualify":
		slow_motion(0.4, 0.5)
		Fx.ring_pulse(world, Vector3(-1.5, 1.4, 0.8), Color(0.55, 0.85, 1.0), 5.0, 0.8)
		Fx.pillar_burst(world, Vector3(-1.5, 0.0, 0.8), Color(0.5, 0.82, 1.0), 1.4, 7.0, 0.8)
		story_cam_tpos = Vector3(-0.2, 2.5, 5.6)
		story_cam_tlook = Vector3(0.0, 2.0, -0.6)
		if ui != null:
			ui.show_system_message("YOU HAVE EARNED THE RIGHT TO BECOME A PLAYER.", 2.2)
		_dbg("[GATES] STORY_CUT_QUALIFY %d" % story_chapter)
	elif cut == "wake":
		slow_motion(0.5, 0.4)
		Fx.ring_pulse(world, Vector3(-1.5, 1.2, 0.8), Color(0.6, 0.86, 1.0), 4.0, 0.6)
		story_cam_tpos = Vector3(0.0, 2.6, 6.2)
		story_cam_tlook = Vector3(0.0, 1.7, 0.0)
		_dbg("[GATES] STORY_CUT_WAKE %d" % story_chapter)
	elif cut == "heal":
		slow_motion(0.55, 0.5)
		Fx.ring_pulse(world, tpos, Color(1.0, 0.86, 0.5), 4.5, 0.8)
		Fx.pillar_burst(world, tpos, Color(1.0, 0.86, 0.5), 1.2, 6.0, 0.9)
		story_cam_tpos = Vector3(0.6, 1.8, 4.6)
		story_cam_tlook = Vector3(tpos.x, 1.5, tpos.z)
		if audio != null:
			audio.play("rankup", 0.8, 0.9)
		_dbg("[GATES] STORY_CUT_HEAL %d" % story_chapter)
	elif cut == "dagger":
		_story_start_sword_throw()
		_dbg("[GATES] STORY_CUT_DAGGER %d" % story_chapter)
	elif cut == "smash":
		slow_motion(0.35, 0.35)
		cam_shake = max(cam_shake, 0.8)
		Fx.ring_pulse(world, tpos, Color(0.85, 0.95, 1.0), 6.5, 0.6)
		Fx.spark_burst(world, tpos + Vector3(0, 1.2, 0), Color(0.9, 0.97, 1.0), Vector3(0, 0.5, 0), 24, 1.7)
		Fx.ground_crack(world, tpos, Color(0.8, 0.92, 1.0), 3.6, 0.7)
		punch_fov(2.4)
		if audio != null:
			audio.play("crit", 0.8, 0.9)
		_dbg("[GATES] STORY_CUT_SMASH %d" % story_chapter)
	elif cut == "finish":
		slow_motion(0.35, 0.5)
		cam_shake = max(cam_shake, 0.7)
		Fx.ring_pulse(world, tpos, Color(0.7, 0.92, 1.0), 6.0, 0.55)
		Fx.ring_pulse(world, tpos, Color(1.0, 0.84, 0.46), 3.8, 0.5)
		Fx.spark_burst(world, tpos + Vector3(0, 1.2, 0), Color(0.86, 0.96, 1.0), Vector3(0.2, 0.5, -0.6), 26, 1.8)
		Fx.ground_crack(world, tpos, Color(0.65, 0.85, 1.0), 4.0, 0.8)
		story_cam_tpos = Vector3(tpos.x * 0.4, 1.6, 4.4)
		story_cam_tlook = Vector3(tpos.x, 1.4, tpos.z)
		punch_fov(2.6)
		if audio != null:
			audio.play("crit", 0.85, 0.95)
		_dbg("[GATES] STORY_CUT_FINISH %d %s" % [story_chapter, w])
	elif cut == "arise":
		slow_motion(0.35, 0.55)
		Fx.pillar_burst(world, tpos, Color(0.55, 0.85, 1.0), 2.0, 9.0, 0.9)
		Fx.ring_pulse(world, tpos, Color(0.6, 0.9, 1.0), 5.4, 0.75)
		Fx.ring_pulse(world, tpos, Color(1.0, 0.84, 0.46), 3.2, 0.6)
		Fx.ground_crack(world, tpos, Color(0.45, 0.7, 1.0), 3.4, 0.9)
		story_cam_tpos = Vector3(0.9, 1.6, 4.6)
		story_cam_tlook = Vector3(tpos.x, 1.5, tpos.z)
		_story_spawn_shadow(tpos, Color(0.55, 0.82, 1.0), 1)
		if audio != null:
			audio.play("rise", 0.95, 0.85)
		if ui != null:
			ui.show_system_message("ARISE", 1.8)
		_dbg("[GATES] STORY_ARISE %d" % story_chapter)
	elif cut == "arise_try":
		slow_motion(0.4, 0.4)
		for i in range(3):
			Fx.ring_pulse(world, tpos, Color(0.6, 0.7, 0.9), 3.0 + float(i) * 1.2, 0.5)
		Fx.ground_crack(world, tpos, Color(0.4, 0.5, 0.7), 2.4, 0.6)
		story_cam_tpos = Vector3(0.6, 1.5, 4.2)
		story_cam_tlook = Vector3(tpos.x, 1.0, tpos.z)
		if ui != null:
			ui.show_system_message("YOU FAILED TO EXTRACT THE SHADOW!", 1.8)
		_dbg("[GATES] STORY_ARISE_FAIL %d" % story_chapter)
	elif cut == "summon":
		slow_motion(0.4, 0.45)
		Fx.ring_pulse(world, Vector3(-1.5, 0.1, 0.8), Color(0.45, 0.72, 1.0), 7.0, 0.75)
		Fx.ground_crack(world, Vector3(-1.5, 0.0, 0.8), Color(0.4, 0.66, 1.0), 4.2, 0.8)
		_story_spawn_shadow(Vector3(-2.2, 0.0, 1.2), Color(0.45, 0.72, 1.0), 4)
		story_cam_tpos = Vector3(0.0, 3.0, 7.6)
		story_cam_tlook = Vector3(0.0, 1.3, 0.4)
		if audio != null:
			audio.play("rise", 0.8, 0.7)
		_dbg("[GATES] STORY_CUT_SUMMON %d" % story_chapter)
	elif cut == "domain":
		slow_motion(0.45, 0.45)
		Fx.ground_crack(world, Vector3(-1.5, 0.0, 0.8), Color(0.5, 0.36, 0.9), 6.5, 1.0)
		Fx.ring_pulse(world, Vector3(-1.5, 0.1, 0.8), Color(0.55, 0.4, 1.0), 8.0, 0.9)
		story_cam_tpos = Vector3(0.0, 3.4, 7.8)
		story_cam_tlook = Vector3(0.0, 0.6, 0.2)
		_dbg("[GATES] STORY_CUT_DOMAIN %d" % story_chapter)
	elif cut == "lightning":
		slow_motion(0.4, 0.35)
		cam_shake = max(cam_shake, 0.6)
		Fx.pillar_burst(world, tpos, Color(0.7, 0.72, 1.0), 0.9, 12.0, 0.9)
		Fx.spark_burst(world, tpos + Vector3(0, 2.0, 0), Color(0.85, 0.88, 1.0), Vector3(0, -1.0, 0), 28, 2.0)
		Fx.ring_pulse(world, tpos, Color(0.68, 0.7, 1.0), 7.0, 0.6)
		story_cam_tpos = Vector3(-0.4, 2.2, 6.0)
		story_cam_tlook = Vector3(tpos.x, 2.0, tpos.z)
		if audio != null:
			audio.play("crit", 0.7, 0.8)
		_dbg("[GATES] STORY_CUT_LIGHTNING %d" % story_chapter)
	elif cut == "cup":
		slow_motion(0.3, 0.9)
		Fx.ring_pulse(world, Vector3(0.0, 2.4, -0.6), Color(1.0, 0.86, 0.5), 9.0, 1.4)
		Fx.ring_pulse(world, Vector3(0.0, 2.4, -0.6), Color(0.72, 0.86, 1.0), 5.0, 1.1)
		Fx.pillar_burst(world, Vector3(0.0, 0.0, -0.6), Color(1.0, 0.86, 0.52), 1.6, 10.0, 1.2)
		story_cam_tpos = Vector3(0.0, 2.8, 7.0)
		story_cam_tlook = Vector3(0.0, 2.2, -0.4)
		if ui != null:
			ui.show_system_message("CUP OF REINCARNATION", 2.0)
		_dbg("[GATES] STORY_CUT_CUP %d" % story_chapter)

func _story_start_sword_throw() -> void:
	if story_sword_node != null and is_instance_valid(story_sword_node):
		story_sword_node.queue_free()
	story_sword_node = Node3D.new()
	world.add_child(story_sword_node)
	var m_blade: StandardMaterial3D = Models.mat(Color(0.72, 0.82, 0.94), Color(0.45, 0.8, 1.0), 1.6, 0.25, 0.7)
	var m_dark: StandardMaterial3D = Models.mat(Color(0.05, 0.06, 0.09), Color(0, 0, 0), 0.0, 0.8)
	Models.add_box(story_sword_node, Vector3(0.07, 0.05, 0.62), m_blade, Vector3(0, 0, 0.31))
	Models.add_box(story_sword_node, Vector3(0.2, 0.06, 0.06), m_dark, Vector3(0, 0, 0.0))
	var tgt: Vector3 = _story_target_pos()
	story_sword_from = Vector3(-1.1, 1.6, 0.8)
	story_sword_to = Vector3(clampf(tgt.x, 0.2, 2.2), 2.0, clampf(tgt.z, -0.4, 1.0))
	story_sword_node.position = story_sword_from
	story_sword_t = 0.0
	story_sword_on = true
	slow_motion(0.35, 0.5)
	story_cam_tpos = Vector3(-2.4, 1.7, 4.2)
	story_cam_tlook = Vector3(0.0, 1.9, 0.4)
	_story_pose(story_hero, -120.0, 0.25)

func _update_story(delta: float) -> void:
	story_stage_t += delta
	_story_tick_actor(story_hero, delta)
	_story_tick_actor(story_actor_b, delta)
	for md in story_comp_nodes:
		if md != story_actor_b:
			_story_tick_actor(md, delta)
	if story_sys_node != null and is_instance_valid(story_sys_node):
		story_sys_node.rotation.y = sin(story_stage_t * 0.7) * 0.12
	if story_sword_on and story_sword_node != null and is_instance_valid(story_sword_node):
		story_sword_t += delta / 0.55
		var p: float = clamp(story_sword_t, 0.0, 1.0)
		story_sword_node.position = story_sword_from.lerp(story_sword_to, p) + Vector3(0, sin(p * PI) * 0.35, 0)
		story_sword_node.rotation_degrees = Vector3(0, 0, p * 720.0)
		if p >= 1.0:
			story_sword_on = false
			story_sword_node.queue_free()
			story_sword_node = null
			Fx.ring_pulse(world, story_sword_to, Color(0.7, 0.9, 1.0), 4.5, 0.55)
			Fx.spark_burst(world, story_sword_to, Color(0.8, 0.95, 1.0), Vector3(0.2, 0.6, -1.0), 22, 1.6)
			Fx.ground_crack(world, Vector3(story_sword_to.x, 0.0, story_sword_to.z), Color(0.6, 0.85, 1.0), 3.4, 0.8)
			cam_shake = max(cam_shake, 0.6)
			if audio != null:
				audio.play("crit", 0.85, 0.9)
			if ui != null:
				ui.show_system_message("TARGET ELIMINATED", 1.8)
			_dbg("[GATES] STORY_CUT_COLLAPSE")

func _update_story_camera(delta: float) -> void:
	var rm: bool = acc_reduce_motion()
	story_cam_pos = story_cam_pos.lerp(story_cam_tpos, clamp(delta * (12.0 if rm else 2.6), 0.0, 1.0))
	story_cam_look = story_cam_look.lerp(story_cam_tlook, clamp(delta * (12.0 if rm else 2.8), 0.0, 1.0))
	var sway: Vector3 = Vector3.ZERO if rm else Vector3(sin(story_stage_t * 0.5) * 0.1, sin(story_stage_t * 0.7) * 0.05, 0.0)
	camera.position = story_cam_pos + sway
	var bob: float = 0.0 if rm else sin(story_stage_t * 0.9) * 0.018
	camera.look_at(story_cam_look + Vector3(0, bob, 0), Vector3.UP)
	camera.fov = lerpf(camera.fov, story_fov_target, clamp(delta * (12.0 if rm else 3.5), 0.0, 1.0))

func story_stage_close() -> void:
	if not story_active:
		return
	story_active = false
	story_hero = null
	story_actor_b = null
	story_actor_b_temp = false
	story_comp_nodes.clear()
	story_cast_nodes.clear()
	if story_sword_node != null and is_instance_valid(story_sword_node):
		story_sword_node.queue_free()
	story_sword_node = null
	story_sword_on = false
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_clear_world()
	show_menu()

# --- boss finisher cinematic: final blow -> slow-mo, swoop, impact -> ARISE ---
func _start_finisher(pos_v: Vector3, nm: String, kind_s: String) -> void:
	finisher_active = true
	finisher_pos = pos_v
	finisher_name = nm
	finisher_kind = kind_s
	finisher_started_ms = Time.get_ticks_msec()
	finisher_until_ms = finisher_started_ms + (700 if test_mode else 1500)
	var acc: Color = gate.get("accent", Color(0.35, 0.9, 1.0))
	finisher_color = acc
	slow_motion(0.32, 0.6)
	Fx.pillar_burst(world, pos_v, Color(0.62, 0.88, 1.0), 2.6, 11.0, 0.9)
	Fx.ring_pulse(world, pos_v, Color(0.7, 0.95, 1.0), 8.0, 0.7)
	Fx.ring_pulse(world, pos_v, Color(1.0, 0.82, 0.45), 5.0, 0.55)
	Fx.ground_crack(world, pos_v, Color(0.6, 0.85, 1.0), 4.6, 0.9)
	Fx.spark_burst(world, pos_v + Vector3(0, 1.2, 0), Color(0.85, 0.97, 1.0), Vector3(0, 0.6, 0.2), 26, 1.8)
	cam_shake = max(cam_shake, 0.9)
	punch_fov(2.8)
	if audio != null:
		audio.play("crit", 0.8, 0.95)
	if ui != null:
		ui.banner("FINAL BLOW - " + nm.to_upper(), Color(1.0, 0.86, 0.45), 1.7)
		arise_toast_txt = "BOSS ELIMINATED"
		arise_toast_t = 1.6
	finisher_style = Modes.finisher_style(kind_s)
	_extra_finisher_fx(pos_v, finisher_style)
	_dbg("[GATES] BOSS_FINISHER %s" % nm)

# 5.8: world boss ARISE prompt - a ground ring in the same telegraph language the enemies draw
# before a strike, and the word ARISE as a billboarded Label3D in world space above the body.
# No panel, no black box, no border; soft fade in (200 ms) and a slight breathing (off with Reduce Motion).
func _clear_arise_prompt() -> void:
	if arise_prompt_root != null and is_instance_valid(arise_prompt_root):
		arise_prompt_root.queue_free()
	arise_prompt_root = null
	arise_prompt_label = null
	arise_prompt_line = null
	arise_prompt_line_mat = null
	arise_prompt_t = 0.0

func _build_arise_prompt(pos: Vector3, h: float) -> void:
	_clear_arise_prompt()
	if world == null or not is_instance_valid(world):
		return
	var root: Node3D = Node3D.new()
	root.position = Vector3(pos.x, 0.0, pos.z)
	world.add_child(root)
	arise_prompt_root = root
	# 6.2: the 5.8 cyan ground ring is gone - it read as a countdown ring; only the ARISE
	# word and its thin underline remain, no pulse, no ring
	# ARISE word: Label3D in world space, billboarded, world-unit size so it shrinks with distance
	arise_prompt_label_y = h + 0.95
	var lab: Label3D = Label3D.new()
	lab.text = Lang.t("ARISE")
	lab.font = Lang.serif_font()
	lab.font_size = 64
	lab.pixel_size = 0.010
	lab.modulate = Color(0.58, 0.9, 1.0, 0.0)
	lab.outline_size = 0
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.no_depth_test = false
	lab.render_priority = 2
	lab.position = Vector3(0.0, arise_prompt_label_y, 0.0)
	root.add_child(lab)
	arise_prompt_label = lab
	# thin underline: faint billboarded quad under the word (no border, no backing panel)
	var lm: StandardMaterial3D = StandardMaterial3D.new()
	lm.albedo_color = Color(0.58, 0.9, 1.0, 0.0)
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	lm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	lm.no_depth_test = false
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.7, 0.025)
	var q: MeshInstance3D = MeshInstance3D.new()
	q.mesh = qm
	q.material_override = lm
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position = Vector3(0.0, arise_prompt_label_y - 0.42, 0.0)
	root.add_child(q)
	arise_prompt_line = q
	arise_prompt_line_mat = lm
	arise_prompt_t = 0.0
	_dbg("[GATES] ARISE_WORLD %.2f" % (h + 0.95))

func _update_arise_prompt(delta: float) -> void:
	if state == "gate" and arise_pending and not arise_cine_active:
		if arise_prompt_root == null or not is_instance_valid(arise_prompt_root):
			var bh: float = 2.4
			if arise_body != null and is_instance_valid(arise_body):
				var bm: Variant = arise_body.get("model")
				if typeof(bm) == TYPE_DICTIONARY and (bm as Dictionary).has("height"):
					bh = float((bm as Dictionary)["height"])
			_build_arise_prompt(arise_pos, bh)
		if arise_prompt_root == null or not is_instance_valid(arise_prompt_root):
			return
		arise_prompt_t += delta
		var k: float = clampf(arise_prompt_t / ARISE_PROMPT_FADE, 0.0, 1.0)
		var fade: float = k * k * (3.0 - 2.0 * k)
		var world_on: bool = str(settings().get("arise_prompt", "world")) != "off"
		arise_prompt_root.visible = world_on
		if not world_on:
			return
		# 6.2: alpha-only soft breath, no scale pulse, no ring - nothing here counts down
		var rm: bool = acc_reduce_motion()
		var breath: float = 1.0
		if not rm:
			breath = 0.90 + 0.10 * (0.5 + 0.5 * sin(clock_t * 1.6))
		if arise_prompt_label != null and is_instance_valid(arise_prompt_label):
			arise_prompt_label.position.y = arise_prompt_label_y
			arise_prompt_label.modulate = Color(0.58, 0.9, 1.0, 0.74 * fade * breath)
		if arise_prompt_line != null and is_instance_valid(arise_prompt_line) and arise_prompt_line_mat != null:
			arise_prompt_line_mat.albedo_color = Color(0.58, 0.9, 1.0, 0.42 * fade * breath)
	else:
		arise_prompt_t = 0.0
		if arise_prompt_root != null and is_instance_valid(arise_prompt_root):
			arise_prompt_root.visible = false

# 6.2: the ARISE hologram word itself is the button - tap the prompt in the world to arise the boss
func arise_prompt_tap(pos: Vector2) -> bool:
	if state != "gate" or not arise_pending or arise_cine_active:
		return false
	if arise_prompt_root == null or not is_instance_valid(arise_prompt_root) or camera == null:
		return false
	if str(settings().get("arise_prompt", "world")) == "off":
		return false
	var rr: float = max(120.0, 104.0 * float(acc_btn_scale()))
	var pts: Array = [arise_prompt_root.global_position + Vector3(0.0, arise_prompt_label_y, 0.0), arise_prompt_root.global_position + Vector3(0.0, 0.4, 0.0)]
	for wv in pts:
		var wp: Vector3 = wv
		if camera.is_position_behind(wp):
			continue
		var sp: Vector2 = camera.unproject_position(wp)
		if ui != null and ui.has_method("to_design"):
			sp = ui.to_design(sp)
		if pos.distance_to(sp) <= rr:
			on_arise_tapped()
			return true
	return false

func _update_finisher() -> void:
	if not finisher_active:
		return
	if Time.get_ticks_msec() >= finisher_until_ms:
		finisher_active = false
		Engine.time_scale = 1.0
		base_time_scale = 1.0

func _update_finisher_camera(delta: float) -> void:
	var dur: int = max(finisher_until_ms - finisher_started_ms, 1)
	var p: float = clamp(float(Time.get_ticks_msec() - finisher_started_ms) / float(dur), 0.0, 1.0)
	var rmf: bool = acc_reduce_motion()
	var ang: float = (-0.05 if rmf else -0.95 + p * 1.85)
	var rad: float = (5.4 if rmf else 5.8 - p * 1.4)
	var cpos: Vector3 = finisher_pos + Vector3(sin(ang) * rad, 1.5 + p * 1.5, cos(ang) * rad)
	camera.position = camera.position.lerp(cpos, clamp(delta * 8.0, 0.0, 1.0))
	camera.look_at(finisher_pos + Vector3(0, 1.2, 0), Vector3.UP)
	camera.fov = lerpf(camera.fov, 50.0, clamp(delta * 6.0, 0.0, 1.0))

# ---------------- Main loop ----------------

func _process(delta: float) -> void:
	_update_hitstop()
	clock_t += delta
	if arise_toast_t > 0.0:
		arise_toast_t = max(0.0, arise_toast_t - delta)
	if ult_cut_t > 0.0:
		ult_cut_t = max(0.0, ult_cut_t - delta)
	if arise_cine_t > 0.0:
		arise_cine_t = max(0.0, arise_cine_t - delta)
		_arise_cine_tick(delta)
	if boss_intro_t > 0.0:
		boss_intro_t = max(0.0, boss_intro_t - delta)
	if fov_punch > 0.0:
		fov_punch = max(0.0, fov_punch - delta * 15.0)
	_update_finisher()
	_update_camera(delta)
	_update_arise_prompt(delta)
	_update_class_results(delta)
	_update_class_offer(delta)
	_update_arise_done()
	_update_gate_exit(delta)
	_update_squad_anim(delta)
	if state == "menu":
		_update_hub_walk(delta)
		_animate_hub()
		return
	if state == "story":
		_update_story(delta)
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
			if bool(settings().get("auto_quality", true)) and avg_fps < 26.0:
				var cq: String = str(settings().get("quality", "MEDIUM"))
				if cq == "HIGH":
					set_quality("MEDIUM")
					if ui != null:
						ui.toast("AUTO QUALITY: MEDIUM", Color(1.0, 0.86, 0.45))
					_dbg("[GATES] AUTO_QUALITY MEDIUM fps=%.1f" % avg_fps)
				elif cq == "MEDIUM" and not perf_downgraded:
					perf_downgraded = true
					set_quality("LOW")
					if ui != null:
						ui.toast("AUTO QUALITY: LOW", Color(1.0, 0.86, 0.45))
					_dbg("[GATES] AUTO_QUALITY LOW fps=%.1f" % avg_fps)
				elif cq == "LOW" and not perf_vlow_done and avg_fps < 20.0:
					perf_vlow_done = true
					set_quality("VERY LOW")
					if ui != null:
						ui.toast("AUTO QUALITY: VERY LOW", Color(1.0, 0.86, 0.45))
					_dbg("[GATES] AUTO_QUALITY VERY_LOW fps=%.1f" % avg_fps)
	_tick_gate_timer(delta)
	if state == "gate" and class_gate:
		_tick_class_quest(delta)
	if tutorial_active:
		_tutorial_update(delta)
	if not tutorial_demo.is_empty():
		_update_tutorial_demo(delta)
	if state == "gate" and player != null and player.alive and not get_tree().paused and ui != null and ui.hud_root.visible and not ui.pause_root.visible and not ui.result_root.visible and not ui.defeat_root.visible:
		# 3.8: keyboard camera look (comma / period) and optional hold-to-attack
		if Input.is_key_pressed(KEY_COMMA):
			add_camera_look(-8.0, 0.0)
		if Input.is_key_pressed(KEY_PERIOD):
			add_camera_look(8.0, 0.0)
		if acc_hold_attack():
			var atk_held: bool = ui.attack_hold_id != -1 or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_J)
			if atk_held and player.attack_cd <= 0.0 and player.dodge_t <= 0.0 and not player.ult_lock:
				player.try_attack()
	# 7.1: stamina and mana regenerate over time; the Yoo shield timer ticks and breaks when exhausted
	stamina = min(stamina_max(), stamina + STAMINA_REGEN * delta)
	mana = min(mana_max(), mana + MANA_REGEN * delta)
	if yoo_shield_t > 0.0:
		yoo_shield_t = max(0.0, yoo_shield_t - delta)
		_update_yoo_shield_visual()
		if yoo_shield_t <= 0.0:
			_end_yoo_shield(false)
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
	if dash_glow_t > 0.0:
		dash_glow_t = max(0.0, dash_glow_t - delta)
		if dash_glow_t <= 0.0:
			dash_glow_enemy = null
	if shadow_step_t > 0.0:
		shadow_step_t = max(0.0, shadow_step_t - delta)
		if shadow_step_t <= 0.0:
			shadow_step_enemy = null
	if swap_cd > 0.0:
		swap_cd = max(0.0, swap_cd - delta)
	if squad_summon_cd > 0.0:
		squad_summon_cd = max(0.0, squad_summon_cd - delta)
	for hk in hunter_cds.keys():
		if float(hunter_cds[hk]) > 0.0:
			hunter_cds[hk] = max(0.0, float(hunter_cds[hk]) - delta)
	if elem_txt_t > 0.0:
		elem_txt_t = max(0.0, elem_txt_t - delta)
	if qte_active:
		if player == null or not player.alive or qte_target == null or not is_instance_valid(qte_target) or not qte_target.alive:
			cancel_qte()
		else:
			qte_t -= delta
			if qte_t <= 0.0:
				cancel_qte()
				_dbg("[GATES] QTE_MISS")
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
		_dbg("[GATES] MOVE")
	if not player.alive:
		return
	if challenge_mode == "blitz" and not gate_cleared and player.alive and not gate_boss_down:
		var blitz_secs: float = float(Time.get_ticks_msec() - run_start_ms) / 1000.0
		if blitz_secs >= float(BLITZ_LIMIT):
			_dbg("[GATES] BLITZ_TIMEOUT")
			if ui != null:
				ui.toast("TIME UP", Color(1.0, 0.5, 0.4))
			player.hp = 0.0
			player.alive = false
			on_player_dead()
			return
	if extra_mode != "":
		_extra_tick(delta)
	_update_hazards(delta)
	prune_t -= delta
	if prune_t <= 0.0:
		prune_t = 0.6
		enemies = enemies.filter(func(x): return is_instance_valid(x))
		shadows = shadows.filter(func(x): return is_instance_valid(x))
		projectiles = projectiles.filter(func(x): return is_instance_valid(x))
		pickups = pickups.filter(func(x): return is_instance_valid(x))
	var alive_count: int = 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			alive_count += 1
	if tutorial_active and tutorial_mode == "combat":
		pass
	elif not boss_spawned and not gate_cleared and not class_gate and not (net != null and net.mp_is_client()):
		if wave_active and alive_count == 0:
			wave_active = false
			wave_idx += 1
			wave_delay = 1.2
			if extra_mode != "":
				extra_on_wave_cleared()
		if not wave_active and wave_delay > 0.0 and not extra_hold:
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
	# 6.0: no ARISE timeout and no auto-close after the boss falls - the ARISE prompt
	# waits for the confirm and the exit hologram is the only way out (plus pause quit).
	# soft separation between enemies (skipped on most frames on MEDIUM/LOW for 1.5 GB phones)
	var n: int = enemies.size()
	if str(settings().get("quality", "MEDIUM")) != "HIGH" and fposmod(clock_t, 0.12) > 0.04:
		n = 0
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
		Fx.shockwave(world, arise_cine_pos, Color(0.62, 0.36, 1.0), 5.5, 0.6)
		Fx.star_flash(world, arise_cine_pos + Vector3(0.0, 1.4, 0.0), Color(0.86, 0.8, 1.0), 1.3, 0.34)
		Fx.smoke_rise(world, arise_cine_pos, 30)
		if audio != null and not test_mode:
			audio.play("rise", 0.85, 0.9)
	elif arise_cine_step == 1 and pr >= 0.62:
		arise_cine_step = 2
		Fx.pillar_burst(world, arise_cine_pos, Color(0.72, 0.62, 1.0), 1.5, 7.0, 0.9)
		Fx.ring_pulse(world, arise_cine_pos, Color(0.85, 0.92, 1.0), 3.2, 0.55)
		Fx.star_flash(world, arise_cine_pos + Vector3(0.0, 1.9, 0.0), Color(0.95, 0.9, 1.0), 1.6, 0.3)
		Fx.shockwave(world, arise_cine_pos, Color(0.8, 0.72, 1.0), 3.0, 0.45)
	if arise_holo != null and is_instance_valid(arise_holo):
		arise_holo.tick(delta, camera)
	if arise_cine_t <= 0.0:
		arise_cine_active = false
		_clear_arise_holo()

func _update_camera(delta: float) -> void:
	if camera == null:
		return
	if state == "story":
		_update_story_camera(delta)
		return
	if finisher_active and state == "gate":
		_update_finisher_camera(delta)
		return
	var st: Dictionary = settings()
	var want_fov: float = 62.0
	if state != "menu":
		want_fov = float(st.get("fov", 62)) + fov_punch
	if absf(camera.fov - want_fov) > 0.05:
		camera.fov = lerp(camera.fov, want_fov, clamp(delta * 6.0, 0.0, 1.0))
	var shake_off: Vector3 = Vector3.ZERO
	var rm: bool = acc_reduce_motion()
	var shake_on: bool = bool(st.get("shake", true)) and not rm
	if cam_shake > 0.0:
		cam_shake = max(0.0, cam_shake - delta * 2.6)
		if shake_on:
			shake_off = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), 0.0) * cam_shake * 0.35
		else:
			fov_punch = 0.0
	if state == "menu":
		var root_pos: Vector3 = Vector3(0.0, 0.0, 1.2)
		if not hub_model.is_empty() and hub_model.has("root") and is_instance_valid(hub_model["root"]):
			root_pos = (hub_model["root"] as Node3D).position
		var hcx: float = root_pos.x * 0.42
		var hcz: float = root_pos.z * 0.42
		var hyaw: float = hub_cam_yaw + (0.0 if rm else sin(clock_t * 0.28) * 0.10)
		var hr: float = 4.9
		var cpos: Vector3 = Vector3(hcx + sin(hyaw) * hr, 2.35, hcz + 0.55 + cos(hyaw) * hr)
		camera.position = camera.position.lerp(cpos, clamp(delta * 3.2, 0.0, 1.0))
		camera.look_at(Vector3(hcx, 1.48, hcz - 1.15), Vector3.UP)
		return
	if arise_cine_active and arise_cine_t > 0.0:
		var cdur: float = max(arise_cine_dur, 0.1)
		var cpr: float = clamp(1.0 - arise_cine_t / cdur, 0.0, 1.0)
		var ang: float = cam_yaw + 0.55 + (0.0 if rm else cpr * PI * 1.15)
		var rad: float = 4.9 - (0.0 if rm else 0.9 * cpr)
		var cyh: float = 1.35 + (0.0 if rm else sin(cpr * PI) * 1.25)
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
			var drift: float = 0.0 if rm else sin(clock_t * 0.9) * 0.7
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
	for i in range(hub_shadows.size()):
		var hs: Dictionary = hub_shadows[i]
		if not hs.has("root"):
			continue
		var hsr: Node3D = hs["root"]
		if hsr == null or not is_instance_valid(hsr):
			continue
		var sph: float = float(hs.get("phase", 0.0))
		var hbase: Vector3 = Vector3(0.0, 0.18, 1.2)
		if not hub_model.is_empty() and hub_model.has("root") and is_instance_valid(hub_model["root"]):
			hbase = (hub_model["root"] as Node3D).position
		# 5.8: the army holds its plaza-edge spot and turns to face the hunter
		var want_p: Vector3 = Vector3(0.0, 0.18, -0.9)
		if hs.has("spot"):
			want_p = hs["spot"]
		hsr.position = hsr.position.lerp(want_p, clamp(dt * 6.0, 0.0, 1.0))
		var face_ry: float = atan2(hbase.x - hsr.position.x, hbase.z - hsr.position.z)
		hsr.rotation.y = lerp_angle(hsr.rotation.y, face_ry, clamp(dt * 5.0, 0.0, 1.0))
		var hm: Dictionary = hs["model"]
		var hip_y: float = float(hs.get("hip_y", 0.92))
		if hm.has("hips"):
			var hh: Node3D = hm["hips"]
			hh.position = Vector3(0.0, hip_y + sin(t * 1.7 + sph) * 0.015, 0.0)
			hh.rotation = Vector3(-0.04, 0.0, sin(t * 0.6 + sph) * 0.02)
		if hm.has("arm_l") and hm.has("arm_r"):
			(hm["arm_l"] as Node3D).rotation = Vector3(sin(t * 1.3 + sph) * 0.08, 0.0, 0.09)
			(hm["arm_r"] as Node3D).rotation = Vector3(-0.22 + sin(t * 1.3 + sph + 0.7) * 0.09, 0.0, -0.09)
		if hm.has("head"):
			(hm["head"] as Node3D).rotation = Vector3(0.0, sin(t * 0.5 + sph) * 0.28, 0.0)
	# 5.4: one focal point - the recommended next gate glows brighter and is the only one labelled
	# from a distance; the nearest gate gets its label; everything else is a dim marker with no text
	var rec_gate: int = recommended_gate()
	for pn in hub_fx_nodes:
		var rec: Dictionary = pn
		var ring: MeshInstance3D = rec["ring"]
		var pgi: int = int(rec["idx"])
		var is_rec: bool = pgi == rec_gate
		var is_near: bool = pgi == hub_near
		var hot: bool = is_rec or is_near
		var unl: bool = gate_unlocked(pgi)
		if ring != null and is_instance_valid(ring):
			var sc: float = 1.0 + ((0.06 * (0.5 + 0.5 * sin(t * 2.6))) if is_rec else 0.0)
			ring.scale = Vector3(sc, sc, sc)
		if rec.has("mat") and rec["mat"] != null:
			var psm: ShaderMaterial = rec["mat"]
			var pw: float = 0.16 if not unl else (1.5 if is_rec else (1.05 if is_near else 0.38))
			psm.set_shader_parameter("t", t * (1.5 if is_rec else (1.0 if is_near else 0.6)) + float(pgi) * 0.7)
			psm.set_shader_parameter("power", pw)
		if rec.has("pivot") and rec["pivot"] != null and is_instance_valid(rec["pivot"]):
			var pv: Node3D = rec["pivot"]
			pv.rotation.z = t * (1.4 if is_rec else (0.9 if is_near else 0.45)) * (1.0 if unl else 0.25)
		var em_k: float = 0.16 if not unl else (1.0 if is_rec else (0.72 if is_near else 0.32))
		var pcol: Color = rec["base_col"]
		if rec.has("ring_mat") and rec["ring_mat"] != null:
			(rec["ring_mat"] as StandardMaterial3D).albedo_color = Color(pcol.r * em_k, pcol.g * em_k, pcol.b * em_k, 1.0)
		if rec.has("strip_mat") and rec["strip_mat"] != null:
			(rec["strip_mat"] as StandardMaterial3D).albedo_color = Color(pcol.r * em_k, pcol.g * em_k, pcol.b * em_k, 1.0)
		if rec.has("rune_mat") and rec["rune_mat"] != null:
			var rc: Color = pcol.lerp(Color(1, 1, 1), 0.4)
			(rec["rune_mat"] as StandardMaterial3D).albedo_color = Color(rc.r * em_k, rc.g * em_k, rc.b * em_k, 1.0)
		if rec.has("badge"):
			var badge: Dictionary = rec["badge"]
			(badge["root"] as Node3D).visible = hot and unl
		if rec.has("marker") and rec["marker"] != null and is_instance_valid(rec["marker"]):
			var mk: MeshInstance3D = rec["marker"]
			mk.visible = (not hot) and unl
			if rec.has("marker_mat") and rec["marker_mat"] != null:
				var bcol: Color = rec["base_col"]
				(rec["marker_mat"] as StandardMaterial3D).albedo_color = bcol.lerp(Color(0.18, 0.22, 0.3), 0.55)
	# gate title only over the gate the hunter is standing at (never more than one label)
	if hub_sel_label != null and is_instance_valid(hub_sel_label):
		if hub_near >= 0 and hub_near < GATES.size() and hub_near < hub_portals.size():
			var gg: Dictionary = GATES[hub_near]
			var gc: Color = gg["accent"]
			hub_sel_label.text = str(gg["name"])
			hub_sel_label.position = Vector3(hub_portals[hub_near].x, 4.66, float(hub_portals[hub_near].z) + 0.15)
			hub_sel_label.modulate = gc.lerp(Color(1.0, 1.0, 1.0), 0.3)
		else:
			hub_sel_label.text = ""

# ---------------- 4.0 Part 2: weapons owned, artifacts, shadows, hunters, milestones, shop, save import ----------------

func weapon_copies() -> Dictionary:
	if typeof(save.get("weapon_copies")) != TYPE_DICTIONARY:
		save["weapon_copies"] = {"dagger": 1, "longsword": 1}
	return save["weapon_copies"]

func weapon_owned_count(cls: String) -> int:
	var wc: Dictionary = weapon_copies()
	return int(wc.get(cls, 0))

func _normalize_weapon_copies() -> void:
	var wc: Dictionary = weapon_copies()
	for k in wc.keys():
		wc[k] = int(wc[k])
	if int(wc.get("dagger", 0)) <= 0 and int(wc.get("longsword", 0)) <= 0:
		wc["dagger"] = 1
		wc["longsword"] = 1
	var lo: Array = weapon_loadout()
	for c in lo:
		var cls: String = str(c)
		var need: int = 0
		for c2 in lo:
			if str(c2) == cls:
				need += 1
		if int(wc.get(cls, 0)) < need:
			wc[cls] = need
	save["weapon_copies"] = wc

func owns_weapon(cls: String) -> bool:
	return weapon_owned_count(cls) > 0

func weapon_slot_available(slot_i: int, cls: String) -> bool:
	var lo: Array = weapon_loadout()
	var other: String = str(lo[1 - slot_i]) if slot_i >= 0 and slot_i <= 1 else ""
	var need: int = 1
	if other == cls:
		need = 2
	return weapon_owned_count(cls) >= need

func owned_weapon_ids() -> Array:
	var out: Array = []
	for cls in Combat.WEAPON_IDS:
		if owns_weapon(str(cls)):
			out.append(str(cls))
	if out.is_empty():
		out.append("dagger")
	return out

func owned_weapons_text() -> String:
	var parts: Array = []
	for cls in Combat.WEAPON_IDS:
		var n: int = weapon_owned_count(str(cls))
		if n > 0:
			parts.append("%s x%d" % [str(Combat.weapon(str(cls))["name"]), n])
	if parts.is_empty():
		return "none"
	return ", ".join(parts)

func grant_weapon_copy(cls: String, n: int = 1, announce: bool = true) -> void:
	if not Combat.WEAPON_IDS.has(cls):
		return
	var wc: Dictionary = weapon_copies()
	var had: int = int(wc.get(cls, 0))
	wc[cls] = mini(9, had + n)
	save["weapon_copies"] = wc
	if announce and ui != null:
		var nm: String = str(Combat.weapon(cls)["name"])
		if had <= 0:
			ui.toast("WEAPON UNLOCKED: %s  (W1/W2 ready)" % nm, Combat.element_color(str(Combat.weapon(cls)["element"])))
		else:
			ui.toast("%s copy +%d  (now x%d)" % [nm, n, int(wc[cls])], Color(0.85, 0.95, 1.0))
	_dbg("[GATES] WEAPON_COPY %s x%d" % [cls, int(wc[cls])])

func _weapon_boss_drop() -> void:
	# first clear of the D / B / A gates unlocks a weapon class; every boss keeps dropping copies
	if selected_gate == 1 and not bool(save.get("wdrop_dual", false)):
		save["wdrop_dual"] = true
		grant_weapon_copy("dual", 1, true)
	if selected_gate == 3 and not bool(save.get("wdrop_scythe", false)):
		save["wdrop_scythe"] = true
		grant_weapon_copy("scythe", 1, true)
	if selected_gate == 5 and not bool(save.get("wdrop_spear", false)):
		save["wdrop_spear"] = true
		grant_weapon_copy("spear", 1, true)
	if rng.randf() < 0.45:
		var pool: Array = []
		for cls in Combat.WEAPON_IDS:
			var c: String = str(cls)
			if not owns_weapon(c):
				for _k in range(3):
					pool.append(c)
			else:
				pool.append(c)
				pool.append(c)
		if not pool.is_empty():
			grant_weapon_copy(str(pool[rng.randi_range(0, pool.size() - 1)]), 1, true)

# ---- artifacts ----
func artifact_owned(piece_id: String) -> bool:
	if typeof(save.get("artifacts")) != TYPE_DICTIONARY:
		return false
	return bool((save["artifacts"] as Dictionary).get(piece_id, false))

func artifact_set_count(set_id: String) -> int:
	var n: int = 0
	for i in range(8):
		if artifact_owned("%s_%d" % [set_id, i]):
			n += 1
	return n

func grant_artifact(piece_id: String, announce: bool = true) -> bool:
	if artifact_owned(piece_id):
		return false
	if typeof(save.get("artifacts")) != TYPE_DICTIONARY:
		save["artifacts"] = {}
	(save["artifacts"] as Dictionary)[piece_id] = true
	if announce and ui != null:
		ui.toast("ARTIFACT: %s" % Combat.artifact_name(piece_id), Color(1.0, 0.84, 0.42))
	if audio != null:
		audio.play("artifact", 1.0, 0.7)
	_dbg("[GATES] ARTIFACT %s" % piece_id)
	return true

func set_bonus_val(key: String) -> float:
	var total: float = 0.0
	for a in Combat.ARTIFACT_SETS:
		var ad: Dictionary = a
		var sid: String = str(ad["id"])
		var n: int = artifact_set_count(sid)
		if n >= 2:
			total += float((ad["b2"] as Dictionary).get(key, 0.0))
		if n >= 4:
			total += float((ad["b4"] as Dictionary).get(key, 0.0))
		if n >= 8:
			total += float((ad["b8"] as Dictionary).get(key, 0.0))
	return total

func artifact_set_perks(set_id: String) -> String:
	var ad: Dictionary = Combat.artifact_set(set_id)
	if ad.is_empty():
		return ""
	var n: int = artifact_set_count(set_id)
	var parts: Array = []
	if n >= 2:
		parts.append("2pc " + str((ad["b2"] as Dictionary)["desc"]))
	if n >= 4:
		parts.append("4pc " + str((ad["b4"] as Dictionary)["desc"]))
	if n >= 8:
		parts.append("8pc " + str((ad["b8"] as Dictionary)["desc"]))
	if parts.is_empty():
		parts.append("no bonus yet (2 / 4 / 8 pieces)")
	return " | ".join(parts)

func artifact_set_summary() -> Array:
	var out: Array = []
	for a in Combat.ARTIFACT_SETS:
		var ad: Dictionary = a
		out.append("%s %d/8" % [str(ad["name"]), artifact_set_count(str(ad["id"]))])
	return out

func artifacts_text() -> String:
	var lines: Array = []
	for a in Combat.ARTIFACT_SETS:
		var ad: Dictionary = a
		var sid: String = str(ad["id"])
		var n: int = artifact_set_count(sid)
		lines.append("%s  -  %d / 8 pieces" % [str(ad["name"]), n])
		lines.append("  2pc: %s" % str((ad["b2"] as Dictionary)["desc"]))
		lines.append("  4pc: %s" % str((ad["b4"] as Dictionary)["desc"]))
		lines.append("  8pc: %s" % str((ad["b8"] as Dictionary)["desc"]))
		var own: Array = []
		for i in range(8):
			var nm: String = str((ad["pieces"] as Array)[i])
			own.append(("[X] " if artifact_owned("%s_%d" % [sid, i]) else "[ ] ") + nm)
		lines.append("  " + "   ".join(own))
		lines.append("")
	lines.append("Owned pieces count as equipped. Bosses drop pieces; the SHOP sells pieces for Abyssal shards.")
	return "\n".join(lines)

# ---- shadows: quality, army, leader, summon ----
func _draw_shadow_name(gate_i: int, skip_idx: int = -1) -> String:
	# 5.1: a name from the pool of the enemy kind this shadow came from; unused names first
	var pool: Array = Combat.shadow_pool(gate_i)
	if pool.is_empty():
		return "Shadow"
	var used: Array = []
	var arr: Array = save["shadows"]
	for i in range(arr.size()):
		if i == skip_idx or typeof(arr[i]) != TYPE_DICTIONARY:
			continue
		used.append(str((arr[i] as Dictionary).get("name", "")))
	var free: Array = []
	for nm in pool:
		if not used.has(str(nm)):
			free.append(str(nm))
	if free.is_empty():
		free = pool
	return str(free[rng.randi_range(0, free.size() - 1)])

func _roll_shadow_grade(qi: int) -> int:
	# 5.1: Normal / Elite / Knight; better quality pulls the grade up
	var r: float = rng.randf() + float(army_level()) * 0.01
	var g: int = 2 if r >= 0.92 else (1 if r >= 0.66 else 0)
	if qi >= 3:
		g = 2
	elif qi == 2:
		g = max(g, 1)
	return g

func shadow_army_cap() -> int:
	# 5.1: 2 at Shadow Army Lv 0-1, 3 at Lv 2-3, 4 at Lv 4+ (on-screen cap 4)
	var base_cap: int = int(clamp(2 + int(floor(float(army_level()) / 2.0)), 2, SHADOW_ARMY_MAX_ONSCREEN))
	return ClassTable.cap(class_id(), base_cap, class_stage())

func _roll_shadow_quality() -> int:
	var bonus: float = min(0.22, float(save.get("army_lv", 0)) * 0.015 + float(save["int"]) * 0.002)
	var r: float = rng.randf() + bonus
	if r >= 0.97:
		return 3
	if r >= 0.86:
		return 2
	if r >= 0.58:
		return 1
	return 0

func army_level() -> int:
	return int(clamp(int(save.get("army_lv", 0)), 0, 10))

func army_bonus() -> float:
	return 1.0 + 0.06 * float(army_level())

# 5.9: the class hook on the shadow attack side only (health stays army_bonus())
func shadow_atk_bonus() -> float:
	return army_bonus() * ClassTable.shadow_atk(class_id(), class_stage())

func shadow_hp_bonus() -> float:
	return army_bonus() * ClassTable.shadow_hp(class_id(), class_stage())

func army_cost() -> int:
	var lv: int = army_level()
	if lv >= 10:
		return 0
	return 30 + lv * 25

func upgrade_army() -> bool:
	var lv: int = army_level()
	if lv >= 10:
		if ui != null:
			ui.toast("Shadow army is max level", Color(1.0, 0.85, 0.45))
		return false
	var c: int = army_cost()
	if int(save.get("shades", 0)) < c:
		if ui != null:
			ui.toast("Need %d Shades (earn them from bosses, ARISE and the shop)" % c, Color(1.0, 0.65, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	save["shades"] = int(save.get("shades", 0)) - c
	save["army_lv"] = lv + 1
	bump_event("upgrade_any")
	SaveData.save_data(save)
	if ui != null:
		ui.toast("SHADOW ARMY Lv %d: shadows +%d%% ATK & HP" % [lv + 1, int(round((army_bonus() - 1.0) * 100.0))], Color(0.65, 0.95, 1.0))
		ui.refresh_menu()
	if audio != null:
		audio.play("levelup", 1.2, 0.7)
	_dbg("[GATES] ARMY_LV %d" % (lv + 1))
	return true

func shadow_general_bonus() -> float:
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.is_temp and int(s.promo) >= 4:
			return 0.10
	return 0.0

func shadow_leader_rec() -> Dictionary:
	var want: int = int(save.get("shadow_leader", -1))
	for rec in save["shadows"]:
		if int(rec.get("sid", 0)) == want:
			return rec
	return {}

func cycle_shadow_leader() -> void:
	var arr: Array = save["shadows"]
	if arr.is_empty():
		if ui != null:
			ui.toast("No shadows yet", Color(1.0, 0.8, 0.5))
		return
	var cur: int = int(save.get("shadow_leader", -1))
	var idx: int = -1
	for i in range(arr.size()):
		if int(arr[i].get("sid", 0)) == cur:
			idx = i
			break
	idx = (idx + 1) % (arr.size() + 1)
	if idx >= arr.size():
		save["shadow_leader"] = -1
		if ui != null:
			ui.toast("SHADOW LEADER: NONE", Color(0.85, 0.9, 1.0))
	else:
		save["shadow_leader"] = int(arr[idx].get("sid", 0))
		if ui != null:
			ui.toast("SHADOW LEADER: %s" % str(arr[idx].get("name", "Shadow")).to_upper(), Color(1.0, 0.86, 0.45))
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] SHADOW_LEADER %d" % int(save.get("shadow_leader", -1)))

func set_shadow_leader(sid: int) -> void:
	if sid >= 0:
		var ok: bool = false
		for rec in save["shadows"]:
			if int(rec.get("sid", 0)) == sid:
				if int(rec.get("active", 0)) != 1:
					if ui != null:
						ui.toast("ONLY AN ACTIVE SHADOW CAN LEAD", Color(1.0, 0.8, 0.5))
					return
				ok = true
				break
		if not ok:
			return
	save["shadow_leader"] = sid
	SaveData.save_data(save)
	if ui != null:
		if sid < 0:
			ui.toast("SHADOW LEADER: NONE", Color(0.85, 0.9, 1.0))
		else:
			var rec_l: Dictionary = shadow_leader_rec()
			ui.toast("SHADOW LEADER: %s" % str(rec_l.get("name", "Shadow")).to_upper(), Color(1.0, 0.86, 0.45))
	_dbg("[GATES] SHADOW_LEADER %d" % int(save.get("shadow_leader", -1)))

func shadow_team_dmg(rec: Dictionary) -> int:
	var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
	return int(round(float(rec.get("atk", 0.0)) * squad_bonus() * army_bonus() * float(Combat.SHADOW_GRADE_MULT[gr])))

func shadow_team_hp(rec: Dictionary) -> int:
	var tier: int = int(rec.get("tier", 1))
	var evo: int = shadow_evo(rec)
	var pr: int = Combat.promo_for_tier(tier)
	var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
	var v: float = 55.0 + float(tier) * 25.0
	if evo > 0:
		v *= 1.0 + 0.35 * float(evo)
	if pr > 0:
		v *= 1.0 + 0.12 * float(pr)
	if gr > 0:
		v *= float(Combat.SHADOW_GRADE_MULT[gr])
	v *= shadow_train_hp_bonus()
	v *= shadow_hp_bonus()
	v *= 1.0 + float(set_bonus_val("shadow_hp"))
	return int(round(v))

func shadow_team_mana(rec: Dictionary) -> int:
	var tier: int = int(rec.get("tier", 1))
	var qi: int = clampi(int(rec.get("qual", 0)), 0, 3)
	return 30 + tier * 8 + qi * 6

# 7.3: CHOOSE TEAM row - ONLY name, level, dmg, health, mana (no grade/origin/height)
func shadow_team_line(idx: int) -> String:
	var arr: Array = save["shadows"]
	if idx < 0 or idx >= arr.size():
		return ""
	var rec: Dictionary = arr[idx]
	var box: String = "[X]" if int(rec.get("active", 0)) == 1 else "[  ]"
	return "%s  %s   Lv %d   DMG %d   HP %d   MANA %d" % [box, str(rec.get("name", "Shadow")), int(rec.get("tier", 1)), shadow_team_dmg(rec), shadow_team_hp(rec), shadow_team_mana(rec)]

func shadow_row_text(i: int) -> String:
	var arr: Array = save["shadows"]
	if i < 0 or i >= arr.size():
		return ""
	var rec: Dictionary = arr[i]
	var on: bool = int(rec.get("active", 0)) == 1
	var lead: bool = int(save.get("shadow_leader", -1)) == int(rec.get("sid", 0))
	var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
	var tag: String = "[ACTIVE]" if on else "[RESTING]"
	if lead:
		tag += " [LEADER]"
	return "%d.  %s  -  %s  -  Lv %d  %s" % [i + 1, str(rec.get("name", "Shadow")), str(Combat.SHADOW_GRADE_NAMES[gr]).to_upper(), int(rec.get("tier", 1)), tag]

func shadow_detail_text(i: int) -> String:
	var arr: Array = save["shadows"]
	if i < 0 or i >= arr.size():
		return "No shadow selected."
	var rec: Dictionary = arr[i]
	var tier: int = int(rec.get("tier", 1))
	var evo: int = shadow_evo(rec)
	var qi: int = clampi(int(rec.get("qual", 0)), 0, 3)
	var pr: int = Combat.promo_for_tier(tier)
	var gr: int = clampi(int(rec.get("grade", 0)), 0, 2)
	var gidx: int = clamp(int(rec.get("gate", 0)), 0, GATES.size() - 1)
	var sk_txt: String = str(Combat.SHADOW_PROMO_SKILLS[pr])
	if sk_txt == "":
		sk_txt = "Next promotion at Lv %d" % (4 if pr == 0 else (7 if pr == 1 else (10 if pr == 2 else 13)))
	var scls_t: String = str(Combat.SHADOW_CLASS_INFO[Combat.shadow_class(gidx)]["name"])
	return "%s  -  %s\n%s  -  %s  -  EVO %d/2  -  ATK %d  (%s)\nUpgrade %dg  -  %s" % [str(Combat.SHADOW_PROMOS[pr]), str(Combat.SHADOW_QUAL_NAMES[qi]), str(Combat.SHADOW_GRADE_NAMES[gr]), Combat.shadow_origin_name(gidx), evo, shadow_team_dmg(rec), scls_t, 100 * tier, sk_txt]

# 7.3: one spare gear row, in Instinct's 7.2 inventory copy style
func inventory_row_text(i: int) -> String:
	var inv: Array = save["inventory"]
	if i < 0 or i >= inv.size():
		return ""
	var it: Dictionary = inv[i]
	var rar: int = clampi(int(it.get("rarity", 0)), 0, 4)
	return "%d. %s  x1  -  %s  -  %s  %s" % [i + 1, item_name(it), str(RARITY_NAMES[rar]).to_upper(), str(it.get("slot", "?")).to_upper(), _item_stat_line(it)]

func leader_buffs() -> Dictionary:
	var out: Dictionary = {}
	var rec: Dictionary = shadow_leader_rec()
	if rec.is_empty() or int(rec.get("active", 0)) != 1:
		return out
	var gidx: int = clamp(int(rec.get("gate", 0)), 0, GATES.size() - 1)
	var cls: String = Combat.shadow_class(gidx)
	if cls == "knight":
		out["defpen"] = 0.10
		out["label"] = "DEF PEN +10%"
	elif cls == "assassin":
		out["crit"] = 0.08
		out["label"] = "CRIT +8%"
	elif cls == "ranger":
		out["atk"] = 0.10
		out["label"] = "ATK +10%"
	else:
		out["elem"] = 0.15
		out["mp"] = 0.12
		out["label"] = "ELEMENTAL +15%, SKILL COST -12%"
	return out

func squad_summon_cd_max() -> float:
	return max(14.0, 34.0 - 2.0 * float(int(save.get("squad_lv", 0))))

func squad_summon_available() -> bool:
	if class_gate or class_offer_on:
		return false
	return state == "gate" and player != null and player.alive and not ult_seq_active and tutorial_mode != "combat"

func squad_alive_count() -> int:
	var n: int = 0
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.is_temp and not bool(s.get("dismissing")):
			n += 1
	return n

func squad_on_field() -> bool:
	if squad_anim == "summon":
		return true
	return squad_out and squad_alive_count() > 0

# 6.4: real height of a shadow record, mirroring Shadow's own true size (the 6.2 scales:
# variant / tier / evolution / the dead enemy's recorded scale, no hunter-height normalisation)
func _shadow_rec_height(rec) -> float:
	var gate_i: int = int(clamp(int(rec.get("gate", 0)), 0, 5))
	var tier_v: int = int(rec.get("tier", 1))
	var h: float = 1.85
	if gate_i == 2:
		h *= 1.12
	elif gate_i == 3:
		h *= 1.08
	elif gate_i == 5:
		h *= 1.10
	h *= 1.0 + 0.045 * float(clamp(tier_v - 1, 0, 6))
	var evo_v: int = shadow_evo(rec)
	if evo_v > 0:
		var scls: String = Combat.shadow_class(gate_i)
		if evo_v >= 2:
			if scls == "knight":
				h *= 1.34
			elif scls == "assassin":
				h *= 1.42
			else:
				h *= 1.32
		else:
			if scls == "knight":
				h *= 1.18
			elif scls == "assassin":
				h *= 1.22
			else:
				h *= 1.16
	var sz: float = float(rec.get("scale", 1.0))
	if sz > 0.01 and absf(sz - 1.0) > 0.02:
		h *= sz
	return h

# 6.4: footprint radius of a shadow record (real height x its body's footprint ratio)
func _shadow_rec_foot_r(rec) -> float:
	var gate_i: int = int(clamp(int(rec.get("gate", 0)), 0, 5))
	var ratio: float = SQUAD_FOOT_RATIO_V4 if gate_i == 4 else SQUAD_FOOT_RATIO_DEF
	return _shadow_rec_height(rec) * ratio

# 6.6: grown pool radius from the footprints of the chosen set, one by one. Ace's read of the
# 6.5 screenshots: 1, 2 and 3 shadows drew the same circle because the old "fit every footprint
# inside the disc" term (big x 2.95) and the 1.0 floor swamped the count completely.
# Now each shadow is measured on its own (rfs[i] = its own footprint radius, from
# _shadow_rec_foot_r / Shadow.measure_size): the biggest one sets the base (1.4 x its
# half-width) and every further chosen shadow adds 1.15 x ITS OWN half-width:
#   1 shadow  -> ~1.4 x its half-width (a small circle around the shadow)
#   2 equal   -> 2.55 x, 3 -> 3.70 x, 5 -> 6.00 x (a clear step per shadow; at 5 the spawn
#                fan's neighbour chord (0.37 x R) is just over one body width, so they stand apart)
#   mixed     -> a boss next to two goblins is the boss base plus 1.15 x each goblin, so the same
#                count of big vs small shadows gives a clearly different circle
# 6.5: the caller passes only the chosen set's footprints (summon: records, dismiss: live nodes),
# so the circle fits the pick.
func _squad_fit_radius(rfs: Array) -> float:
	var n: int = rfs.size()
	if n <= 0:
		return SQUAD_POOL_FIT_MIN_R
	var big: float = 0.0
	var big_i: int = 0
	for i in range(n):
		var rv: float = max(float(rfs[i]), 0.15)
		if rv > big:
			big = rv
			big_i = i
	if n == 1:
		return max(SQUAD_POOL_FIT_MIN_R, big * SQUAD_POOL_FIT_ONE_K)
	var rest_sum: float = 0.0
	for i in range(n):
		if i != big_i:
			rest_sum += max(float(rfs[i]), 0.15)
	var r_v: float = big * SQUAD_POOL_FIT_ONE_K + rest_sum * SQUAD_POOL_FIT_ADD_K
	return max(SQUAD_POOL_FIT_MIN_R, r_v)

# 6.6: boot self-test for the sizing math - the grown radius for 1..5 same-height shadows at
# 1.8 / 2.4 / 3.2 m (footprint ratio 0.30), printed in the smoke log as
# SQUAD_FIT_TABLE h1.8[..] h2.4[..] h3.2[..] plus a mixed boss-vs-goblin check.
func _squad_fit_table() -> String:
	var out: Array = []
	for h in [1.8, 2.4, 3.2]:
		var cells: Array = []
		for n in range(1, 6):
			var rfs: Array = []
			for i in range(n):
				rfs.append(float(h) * SQUAD_FOOT_RATIO_DEF)
			cells.append("%.2f" % _squad_fit_radius(rfs))
		out.append("h%.1f[%s]" % [float(h), " ".join(cells)])
	var g_small: Array = [0.54, 0.54, 0.54]
	var g_big: Array = [1.45, 0.54, 0.54]
	out.append("mix3[%.2f|%.2f]" % [_squad_fit_radius(g_small), _squad_fit_radius(g_big)])
	return " ".join(out)

func _squad_pool_free() -> void:
	if squad_pool != null and is_instance_valid(squad_pool):
		squad_pool.queue_free()
	squad_pool = null
	if squad_blob_hidden != null and is_instance_valid(squad_blob_hidden):
		squad_blob_hidden.visible = true
	squad_blob_hidden = null

func _squad_reset() -> void:
	if ui != null and ui.has_method("close_squad_picker"):
		ui.close_squad_picker()
	_squad_pick_resume()
	_squad_pool_free()
	squad_out = false
	squad_anim = ""
	squad_anim_t = 0.0
	squad_anim_n = 0
	squad_spawned = false
	squad_pool_shift = 0.0
	squad_behind = Vector3(0.0, 0.0, -1.0)
	squad_fit_r = 1.0
	squad_chosen = []

func _squad_pool_init() -> void:
	# 6.1: the hunter's shadow pool lives under the hunter at its idle size for the gate
	# (not in the class gate or no-shadow modes); the summon/dismiss animations grow it
	_squad_pool_free()
	if world == null or not is_instance_valid(world):
		return
	if class_gate or extra_no_shadows():
		return
	var p = SquadPoolScript.new()
	world.add_child(p)
	p.build()
	p.apply(SQUAD_POOL_IDLE_W, SQUAD_POOL_IDLE_D, SQUAD_POOL_IDLE_ALPHA, 0.0)
	squad_pool = p
	if player != null and is_instance_valid(player):
		p.global_position = Vector3(player.global_position.x, 0.0, player.global_position.z)
	# 6.2: the pool IS the hunter's shadow - hide the old blob so there is one shadow, not two
	var blob_v = null
	if player != null and is_instance_valid(player):
		var pm = player.get("model")
		if typeof(pm) == TYPE_DICTIONARY:
			blob_v = (pm as Dictionary).get("blob", null)
	if blob_v != null and is_instance_valid(blob_v):
		if blob_v is Node3D:
			(blob_v as Node3D).visible = false
		squad_blob_hidden = blob_v

func _squad_pool_apply(w: float, d: float, alpha_k: float, fx_k: float = 0.0) -> void:
	if squad_pool != null and is_instance_valid(squad_pool):
		squad_pool.apply(w, d, alpha_k, fx_k)

func _squad_latch_behind() -> void:
	# 6.3: the behind vector is the hunter's -facing at the moment the toggle fires
	squad_behind = Vector3(0.0, 0.0, -1.0)
	if player != null and is_instance_valid(player):
		var f: Vector3 = Vector3.ZERO
		if player.has_method("facing"):
			f = player.facing()
		else:
			f = Vector3(sin(player.rotation.y), 0.0, cos(player.rotation.y))
		f.y = 0.0
		if f.length() > 0.05:
			squad_behind = (-f).normalized()
	squad_pool_shift = 0.0
	_dbg("[GATES] SQUAD_POOL_BEHIND %.2f %.2f" % [squad_behind.x, squad_behind.z])

func _squad_update_pool_pos() -> void:
	if squad_pool != null and is_instance_valid(squad_pool) and player != null and is_instance_valid(player):
		var feet: Vector3 = Vector3(player.global_position.x, 0.0, player.global_position.z)
		squad_pool.global_position = feet + squad_behind * squad_pool_shift

# 6.5: the in-gate squad picker pauses the gate while a list of shadows is open, so nothing
# moves (enemies, gate timer, cooldowns, animations) while the player chooses. Cancel
# resumes with no change; CONFIRM hands the chosen sids back here and the pick is acted on.
func _squad_pick_pause() -> void:
	if get_tree().paused:
		return
	pause_game()
	squad_pick_paused = get_tree().paused

func _squad_pick_resume() -> void:
	if not squad_pick_paused:
		return
	squad_pick_paused = false
	var pause_menu_on: bool = ui != null and ui.pause_root != null and ui.pause_root.visible
	if get_tree().paused and not pause_menu_on:
		resume_game()

func squad_pick_cancel() -> void:
	_dbg("[GATES] SQUAD_PICK_CANCEL")
	_squad_pick_resume()

# 6.5: last chosen summon set from the save, filtered to the current eligible army (sids that
# no longer exist or are resting are ignored); empty = nothing saved that matches = all on
func _squad_saved_pick(pool: Array, cap: int) -> Array:
	var sids: Array = []
	for rec in pool:
		sids.append(int(rec.get("sid", 0)))
	var out: Array = []
	var raw: Variant = save.get("squad_pick", [])
	if typeof(raw) == TYPE_ARRAY:
		for v in raw:
			var sv: int = int(v)
			if sids.has(sv) and not out.has(sv):
				out.append(sv)
	if out.size() > cap:
		out = out.slice(0, cap)
	return out

func squad_pick_confirm(mode: String, sids: Array) -> bool:
	_squad_pick_resume()
	if mode == "dismiss":
		var nodes: Array = []
		for s in shadows:
			if is_instance_valid(s) and s.alive and not s.is_temp and not bool(s.get("dismissing")) and sids.has(int(s.sid)):
				nodes.append(s)
		if nodes.is_empty():
			return false
		_dbg("[GATES] SQUAD_PICK_CONFIRM dismiss %d" % nodes.size())
		return _squad_dismiss_chosen(nodes)
	var cap: int = shadow_army_cap()
	var actives: Array = _active_shadow_records()
	var chosen: Array = []
	for i in range(min(actives.size(), cap)):
		var rec: Dictionary = actives[i]
		if sids.has(int(rec.get("sid", 0))):
			chosen.append(rec)
	if chosen.is_empty():
		return false
	var pick: Array = []
	for rec in chosen:
		pick.append(int(rec.get("sid", 0)))
	save["squad_pick"] = pick
	SaveData.save_data(save)
	_dbg("[GATES] SQUAD_PICK_CONFIRM summon %d" % chosen.size())
	return _squad_summon_now(chosen)

# 6.1: SUMMON SQUAD toggle - one press calls the active shadows out of the hunter's
# shadow pool, the next press kneels them and sinks them back into it. The summon takes
# the old cooldown; a dismiss costs nothing and starts none, but never cancels one running.
# 6.5: pressing the toggle opens the shadow picker instead of acting on everyone at once
# (one shadow in the army / on the field skips the one-row list and acts directly).
func squad_summon() -> bool:
	if not squad_summon_available():
		return false
	if squad_anim != "":
		return false
	if get_tree().paused:
		return false
	if squad_out and squad_alive_count() > 0:
		return _squad_dismiss_request()
	return _squad_summon_request()

func _squad_summon_request() -> bool:
	if squad_summon_cd > 0.0:
		if ui != null:
			ui.toast("SQUAD SUMMON: %ds" % int(ceil(squad_summon_cd)), Color(1.0, 0.8, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var actives: Array = _active_shadow_records()
	if actives.is_empty():
		if ui != null:
			ui.toast("NO ACTIVE SHADOWS - SET THEM ACTIVE IN SQUAD", Color(1.0, 0.8, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var cap: int = shadow_army_cap()
	var pool: Array = []
	for i in range(min(actives.size(), cap)):
		pool.append(actives[i])
	if pool.size() <= 1:
		return _squad_summon_now(pool)
	if ui == null:
		return false
	var saved: Array = _squad_saved_pick(pool, cap)
	var rows: Array = []
	for rec in pool:
		var sid_v: int = int(rec.get("sid", 0))
		rows.append({
			"sid": sid_v,
			"name": str(rec.get("name", "Shadow")),
			"grade": clampi(int(rec.get("grade", 0)), 0, 2),
			"tier": int(rec.get("tier", 1)),
			"height": _shadow_rec_height(rec),
			"on": saved.is_empty() or saved.has(sid_v),
		})
	ui.open_squad_picker("summon", rows)
	_squad_pick_pause()
	_dbg("[GATES] SQUAD_PICKER summon %d" % rows.size())
	return true

func _squad_dismiss_request() -> bool:
	var live: Array = []
	for s in shadows:
		if is_instance_valid(s) and s.alive and not s.is_temp and not bool(s.get("dismissing")):
			live.append(s)
	if live.is_empty():
		squad_out = false
		return false
	if live.size() <= 1:
		return _squad_dismiss_chosen(live)
	if ui == null:
		return false
	var rows: Array = []
	for s in live:
		rows.append({
			"sid": int(s.sid),
			"name": str(s.name_str),
			"grade": clampi(int(s.grade), 0, 2),
			"tier": int(s.tier),
			"height": float(s.vis_height),
			"on": true,
		})
	ui.open_squad_picker("dismiss", rows)
	_squad_pick_pause()
	_dbg("[GATES] SQUAD_PICKER dismiss %d" % rows.size())
	return true

func _squad_summon_now(chosen: Array) -> bool:
	if chosen.is_empty():
		return false
	if squad_summon_cd > 0.0:
		if ui != null:
			ui.toast("SQUAD SUMMON: %ds" % int(ceil(squad_summon_cd)), Color(1.0, 0.8, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var rfs: Array = []
	for rec in chosen:
		rfs.append(_shadow_rec_foot_r(rec))
	squad_fit_r = _squad_fit_radius(rfs)
	_squad_latch_behind()
	squad_summon_cd = squad_summon_cd_max()
	squad_out = true
	squad_anim = "summon"
	squad_anim_t = 0.0
	squad_anim_n = chosen.size()
	squad_spawned = false
	squad_chosen = chosen.duplicate()
	_dbg("[GATES] SQUAD_SUMMON_START %d" % chosen.size())
	_dbg("[GATES] SQUAD_POOL_FIT %.2f %d" % [squad_fit_r, chosen.size()])
	return true

func _squad_spawn_from_pool() -> void:
	if player == null or not is_instance_valid(player):
		return
	# 6.5: only the shadows the player picked rise (squad_chosen), and the circle is
	# sized to that chosen set alone (squad_fit_r from their footprints and count n)
	var chosen: Array = squad_chosen
	var n: int = chosen.size()
	if n <= 0:
		return
	var pr: float = max(squad_fit_r, SQUAD_POOL_FIT_MIN_R)
	var centre: Vector3 = Vector3(player.global_position.x, 0.0, player.global_position.z) + squad_behind * pr
	var live_sids: Array = []
	for s in shadows:
		if is_instance_valid(s) and not s.is_temp and s.alive:
			live_sids.append(int(s.sid))
	var k: int = 0
	for rec in chosen:
		var sid_v: int = int(rec.get("sid", 0))
		var ang: float = 0.0
		if n > 1:
			ang = -SQUAD_SPAWN_ARC + 2.0 * SQUAD_SPAWN_ARC * float(k) / float(n - 1)
		var dirv: Vector3 = squad_behind.rotated(Vector3.UP, ang)
		var spot: Vector3 = centre + dirv * (pr * SQUAD_SPAWN_RADIUS_K)
		spot.y = 0.0
		if live_sids.has(sid_v):
			for s2 in shadows:
				if is_instance_valid(s2) and not s2.is_temp and int(s2.sid) == sid_v:
					s2.global_position = spot
					s2.hp = max(1.0, s2.max_hp * shadow_rise_frac())
		else:
			spawn_shadow_node(rec, spot, false)
			if shadows.size() > 0:
				var sh = shadows[shadows.size() - 1]
				if sh != null and is_instance_valid(sh):
					if player != null and is_instance_valid(player):
						sh.rotation.y = player.rotation.y
					sh.hp = max(1.0, sh.max_hp * shadow_rise_frac())
					if sh.has_method("begin_pool_rise"):
						sh.begin_pool_rise(SQUAD_RISE_STAGGER * float(k))
		k += 1
	if audio != null:
		audio.play("summon", 1.0, 0.8)
	if ui != null:
		ui.toast("SQUAD SUMMON - %d SHADOWS AT YOUR SIDE" % k, Color(0.7, 0.95, 1.0))
	bump_event("squad_summon")
	_dbg("[GATES] SQUAD_SUMMON %d" % k)
	_dbg("[GATES] SQUAD_SPAWN_BEHIND %d" % k)

func _squad_dismiss_chosen(nodes: Array) -> bool:
	if nodes.is_empty():
		return false
	var rfs: Array = []
	for s in nodes:
		var rv = s.get("vis_foot_r")
		var rf: float = float(rv) if rv != null else 0.52
		rfs.append(max(rf, 0.15))
	# 6.5: the dismiss circle is sized to only the shadows chosen to go back
	squad_fit_r = _squad_fit_radius(rfs)
	_squad_latch_behind()
	squad_anim = "dismiss"
	squad_anim_t = 0.0
	squad_anim_n = nodes.size()
	squad_spawned = true
	_dbg("[GATES] SQUAD_POOL_FIT %.2f %d" % [squad_fit_r, nodes.size()])
	var i: int = 0
	for s in nodes:
		if s.has_method("begin_dismiss"):
			s.begin_dismiss(0.12 + SQUAD_RISE_STAGGER * float(i))
		i += 1
	# 6.5: only the chosen ones went back - any shadow still standing keeps the squad out
	squad_out = squad_alive_count() > 0
	if audio != null:
		audio.play("summon", 0.8, 0.5)
	if ui != null:
		ui.toast("SQUAD DISMISSED - %d SHADOWS RETURNED TO YOUR SHADOW" % i, Color(0.7, 0.95, 1.0))
	_dbg("[GATES] SQUAD_DISMISS %d" % i)
	return true

func _update_squad_anim(delta: float) -> void:
	if squad_anim == "":
		squad_pool_shift = 0.0
		if squad_pool != null and is_instance_valid(squad_pool):
			_squad_update_pool_pos()
		if squad_out and squad_alive_count() == 0:
			squad_out = false
		return
	squad_anim_t += delta
	var t: float = squad_anim_t
	var grow: float = smoothstep(0.0, SQUAD_POOL_GROW, t)
	var tw: float = max(squad_fit_r, SQUAD_POOL_FIT_MIN_R) * 2.0
	var hold_end: float = 0.0
	if squad_anim == "summon":
		if not squad_spawned and t >= SQUAD_RISE_START:
			squad_spawned = true
			_squad_spawn_from_pool()
		hold_end = SQUAD_RISE_START + SQUAD_RISE_STAGGER * float(max(squad_anim_n - 1, 0)) + SQUAD_RISE_TIME + 0.06
	elif squad_anim == "dismiss":
		hold_end = 0.12 + SQUAD_RISE_STAGGER * float(max(squad_anim_n - 1, 0)) + 0.40 + 0.50 + 0.06
	var shrink: float = clampf((t - hold_end) / SQUAD_POOL_SHRINK, 0.0, 1.0)
	var shrink_e: float = smoothstep(0.0, 1.0, shrink)
	var ww: float = lerpf(SQUAD_POOL_IDLE_W, tw, grow)
	ww = lerpf(ww, SQUAD_POOL_IDLE_W, shrink_e)
	var dd: float = ww * (SQUAD_POOL_IDLE_D / SQUAD_POOL_IDLE_W)
	var aa: float = lerpf(SQUAD_POOL_IDLE_ALPHA, SQUAD_POOL_SUMMON_ALPHA, grow)
	aa = lerpf(aa, SQUAD_POOL_IDLE_ALPHA, shrink_e)
	var ff: float = lerpf(0.0, 1.0, grow)
	ff = lerpf(ff, 0.0, shrink_e)
	# 6.3: the grown circle sits behind the hunter (offset back ~radius, latched facing);
	# idle (grow 0 or fully shrunk) rests under his feet as his normal shadow
	squad_pool_shift = (tw * 0.5) * grow * (1.0 - shrink_e)
	if squad_pool != null and is_instance_valid(squad_pool):
		_squad_update_pool_pos()
	_squad_pool_apply(ww, dd, aa, ff)
	if t >= hold_end + SQUAD_POOL_SHRINK:
		var was: String = squad_anim
		squad_anim = ""
		squad_anim_t = 0.0
		squad_spawned = false
		squad_pool_shift = 0.0
		if squad_pool != null and is_instance_valid(squad_pool):
			_squad_update_pool_pos()
		if was == "summon":
			squad_out = true
			squad_chosen = []
			_dbg("[GATES] SQUAD_SUMMON_DONE %d" % squad_anim_n)
		else:
			squad_out = squad_alive_count() > 0
			_dbg("[GATES] SQUAD_DISMISS_DONE")

# ---- hunters ----
func hunter_owned(hid: String) -> bool:
	if typeof(save.get("hunters")) != TYPE_ARRAY:
		return false
	return (save["hunters"] as Array).has(hid)

func hunter_unlocked(hid: String) -> bool:
	var d: Dictionary = Combat.hunter_def(hid)
	if d.is_empty():
		return false
	var u: Dictionary = d.get("unlock", {})
	var k: String = str(u.get("kind", "start"))
	var n: int = int(u.get("n", 0))
	if k == "level":
		return int(save.get("level", 1)) >= n
	if k == "clear":
		var cl: Array = save.get("clears", [])
		return cl.size() > n and int(cl[n]) > 0
	return true

func _check_hunters(announce: bool = true) -> int:
	if typeof(save.get("hunters")) != TYPE_ARRAY:
		save["hunters"] = []
	var arr: Array = save["hunters"]
	var got: int = 0
	for h in Combat.HUNTERS:
		var hd: Dictionary = h
		var hid: String = str(hd["id"])
		if arr.has(hid):
			continue
		if hunter_unlocked(hid):
			arr.append(hid)
			got += 1
			if announce:
				if ui != null:
					ui.toast("HUNTER JOINED: %s" % str(hd["name"]), Color(0.85, 0.95, 1.0))
				if audio != null:
					audio.play("hunter", 1.0, 0.75)
			_dbg("[GATES] HUNTER_JOINED %s" % hid)
	if got > 0:
		_ensure_hunter_team()
		SaveData.save_data(save)
	return got

func _ensure_hunter_team() -> void:
	if typeof(save.get("hunter_team")) != TYPE_ARRAY or (save["hunter_team"] as Array).size() != 3:
		save["hunter_team"] = ["", "", ""]
	var owned: Array = save.get("hunters", []) if typeof(save.get("hunters")) == TYPE_ARRAY else []
	if owned.is_empty():
		owned = ["yoo_jinho"]
		save["hunters"] = owned
	var raw: Array = save["hunter_team"]
	var out: Array = ["", "", ""]
	var used: Array = []
	for i in range(3):
		var cur: String = str(raw[i])
		if cur != "" and owned.has(cur) and not used.has(cur):
			out[i] = cur
			used.append(cur)
	for i in range(3):
		if out[i] == "":
			for hid in owned:
				if not used.has(str(hid)):
					out[i] = str(hid)
					used.append(str(hid))
					break
	save["hunter_team"] = out

func cycle_hunter_slot(slot_i: int) -> void:
	if slot_i < 0 or slot_i > 2:
		return
	_ensure_hunter_team()
	var owned: Array = save.get("hunters", [])
	if owned.is_empty():
		return
	var team: Array = (save["hunter_team"] as Array).duplicate()
	var cur: String = str(team[slot_i])
	var opts: Array = [""]
	for hid in owned:
		opts.append(str(hid))
	var idx: int = opts.find(cur)
	idx = (idx + 1) % opts.size()
	var pick: String = str(opts[idx])
	if pick != "":
		for i in range(3):
			if i != slot_i and str(team[i]) == pick:
				return
	team[slot_i] = pick
	save["hunter_team"] = team
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] HUNTER_TEAM %s" % str(team))

func cycle_hunter_mode() -> void:
	var owned: Array = save.get("hunters", [])
	var opts: Array = [""]
	for hid in owned:
		opts.append(str(hid))
	var cur: String = str(save.get("hunter_mode", ""))
	var idx: int = opts.find(cur)
	idx = (idx + 1) % opts.size()
	save["hunter_mode"] = str(opts[idx])
	SaveData.save_data(save)
	if ui != null:
		var nm: String = "JINWOO"
		if str(save["hunter_mode"]) != "":
			nm = str(Combat.hunter_def(str(save["hunter_mode"])).get("name", "?"))
		ui.toast("PLAY AS: %s" % nm, Color(0.85, 0.95, 1.0))
	if player != null and is_instance_valid(player):
		apply_player_weapon_visual()
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] HUNTER_MODE %s" % str(save.get("hunter_mode", "")))

func set_hunter_team_slot(slot_i: int, hid: String) -> void:
	if slot_i < 0 or slot_i > 2:
		return
	_ensure_hunter_team()
	var team: Array = (save["hunter_team"] as Array).duplicate()
	var owned_h: Array = save.get("hunters", [])
	if hid != "" and not owned_h.has(hid):
		return
	if hid != "":
		for i in range(3):
			if i != slot_i and str(team[i]) == hid:
				if ui != null:
					ui.toast("ALREADY IN ANOTHER TEAM SLOT", Color(1.0, 0.8, 0.5))
				return
	team[slot_i] = hid
	save["hunter_team"] = team
	SaveData.save_data(save)
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] HUNTER_TEAM %s" % str(team))

func set_hunter_mode(hid: String) -> void:
	var owned_h2: Array = save.get("hunters", [])
	if hid != "" and not owned_h2.has(hid):
		return
	save["hunter_mode"] = hid
	SaveData.save_data(save)
	if ui != null:
		var nm: String = "JINWOO"
		if hid != "":
			nm = str(Combat.hunter_def(hid).get("name", "?"))
		ui.toast("PLAY AS: %s" % nm, Color(0.85, 0.95, 1.0))
	if player != null and is_instance_valid(player):
		apply_player_weapon_visual()
	if ui != null:
		ui.refresh_panels()
	_dbg("[GATES] HUNTER_MODE %s" % str(save.get("hunter_mode", "")))

func hunter_option_text(hid: String) -> String:
	if hid == "":
		return "EMPTY"
	var hd: Dictionary = Combat.hunter_def(hid)
	var rk: String = str(hd.get("rank", ""))
	if rk != "":
		return "%s  [%s]" % [str(hd.get("name", hid)).to_upper(), rk]
	return str(hd.get("name", hid)).to_upper()

func hunter_mode_def() -> Dictionary:
	var hid: String = str(save.get("hunter_mode", ""))
	if hid == "" or not hunter_owned(hid):
		return {}
	return Combat.hunter_def(hid)

func hunter_ready(hid: String) -> bool:
	return float(hunter_cds.get(hid, 0.0)) <= 0.0

func hunter_ready_count() -> int:
	var n: int = 0
	var team: Array = save.get("hunter_team", [])
	for hid in team:
		var id: String = str(hid)
		if id != "" and hunter_owned(id) and hunter_ready(id):
			n += 1
	return n

func hunter_next_ready() -> String:
	var team: Array = save.get("hunter_team", [])
	for hid in team:
		var id: String = str(hid)
		if id != "" and hunter_owned(id) and hunter_ready(id):
			return id
	return ""

func hunter_cd_left(hid: String) -> float:
	return float(hunter_cds.get(hid, 0.0))

func hunters_text() -> String:
	var lines: Array = []
	var owned: Array = save.get("hunters", [])
	var team: Array = save.get("hunter_team", [])
	lines.append("TEAM OF 3 (support skills in a gate, tap SUPPORT or key H):")
	for i in range(3):
		var hid: String = str(team[i]) if i < team.size() else ""
		if hid == "":
			lines.append("  %d. (empty)" % (i + 1))
		else:
			var hd: Dictionary = Combat.hunter_def(hid)
			lines.append("  %d. %s (%s) - %s [%s]  CD %ds" % [i + 1, str(hd.get("name", "?")), str(hd.get("role", "")), str(hd.get("skill", "")), str(hd.get("desc", "")), int(hd.get("cd", 20.0))])
	var hm: Dictionary = hunter_mode_def()
	if hm.is_empty():
		lines.append("PLAY AS: JINWOO (normal)")
	else:
		lines.append("PLAY AS: %s - %s, %s element" % [str(hm.get("name", "")), str(hm.get("wclass", "")).to_upper(), Combat.element_name(str(hm.get("el", "none")))])
	lines.append("")
	lines.append("ROSTER (%d/%d):" % [owned.size(), Combat.HUNTERS.size()])
	for h in Combat.HUNTERS:
		var d: Dictionary = h
		var hid2: String = str(d["id"])
		var mark: String = "[X]" if owned.has(hid2) else "[ ]"
		var rk2: String = str(d.get("rank", ""))
		var u: Dictionary = d.get("unlock", {})
		var ut: String = ""
		if not owned.has(hid2):
			ut = "  (Lv %d)" % int(u.get("n", 0)) if str(u.get("kind", "")) == "level" else ("  (Gate %d)" % (int(u.get("n", 0)) + 1) if str(u.get("kind", "")) == "clear" else "  (shop)")
		lines.append("%s %s %s  %s - %s%s" % [mark, str(d["name"]), rk2, str(d["role"]), str(d["skill"]), ut])
	return "\n".join(lines)

func hunter_preview_text(hid: String) -> String:
	var d: Dictionary = Combat.hunter_def(hid)
	if d.is_empty():
		return "JINWOO\nThe player hunter. No hunter mode active: your gear, weapon and element decide the look."
	var st: Dictionary = d.get("stats", {})
	var lines: Array = []
	lines.append("%s  [%s-RANK]" % [str(d.get("name", hid)).to_upper(), str(d.get("rank", "-"))])
	lines.append("%s  ·  %s  ·  %s" % [str(d.get("role", "")), str(d.get("wclass", "")).to_upper(), Combat.element_name(str(d.get("el", "none")))])
	if not st.is_empty():
		lines.append("HP %d  ATK %d  DEF %d  SPD %d" % [int(st.get("hp", 0)), int(st.get("atk", 0)), int(st.get("def", 0)), int(st.get("spd", 0))])
	lines.append("")
	lines.append("%s (CD %ds)" % [str(d.get("skill", "")), int(d.get("cd", 20.0))])
	lines.append(str(d.get("desc", "")))
	if hunter_owned(hid):
		lines.append("OWNED")
	else:
		var u: Dictionary = d.get("unlock", {})
		lines.append("LOCKED - reach level %d" % int(u.get("n", 0)) if str(u.get("kind", "")) == "level" else "LOCKED - clear gate %d" % (int(u.get("n", 0)) + 1))
	return "\n".join(lines)

func use_support() -> bool:
	if state != "gate" or player == null or not player.alive or ult_seq_active:
		return false
	var hid: String = hunter_next_ready()
	if hid == "":
		if ui != null:
			ui.toast("HUNTER SUPPORTS RECHARGING", Color(1.0, 0.8, 0.5))
		return false
	var hd: Dictionary = Combat.hunter_def(hid)
	var col: Color = hd.get("col", Color(0.8, 0.9, 1.0))
	var el: String = str(hd.get("el", "none"))
	var pw: float = float(derived_stats()["power"])
	var from: Vector3 = player.global_position
	hunter_cds[hid] = float(hd.get("cd", 20.0)) * (1.0 - clamp(float(save["int"]) * 0.004, 0.0, 0.25))
	var nm: String = str(hd.get("name", "Hunter"))
	var sk: String = str(hd.get("skill", "Support"))
	Fx.ring_pulse(world, from, col, 4.2, 0.45)
	Fx.star_flash(world, from + Vector3(0.0, 1.5, 0.0), col, 1.0, 0.26)
	if hid == "yoo_jinho":
		# 7.1: a visible shield bubble (2.5 s / up to 4 blocked hits); cracks on every hit taken
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.18)
		player.invuln = max(player.invuln, yoo_shield_dur)
		yoo_shield_t = yoo_shield_dur
		yoo_shield_hp = yoo_shield_max
		if player.has_method("show_yoo_shield"):
			player.show_yoo_shield()
		_update_yoo_shield_visual()
		Fx.ring_pulse(world, from, Color(1.0, 0.86, 0.45), 2.2, 0.5)
	elif hid == "cha_hae_in":
		var fdir2: Vector3 = player.facing()
		for k in range(5):
			var aa: float = -0.8 + 0.4 * float(k)
			var dd2: Vector3 = fdir2.rotated(Vector3.UP, aa)
			Fx.slash_arc(world, from + Vector3(0.0, 1.0, 0.0), dd2, col, 3.2, 160.0, 0.22, 0.25 * float(k - 2))
		for e in enemies:
			if is_instance_valid(e) and e.alive and e.global_position.distance_to(from) <= 6.5:
				damage_enemy(e, player.atk * 0.95 * pw, true, from, "hunter", true, el)
				if e.has_method("add_break"):
					e.add_break(18.0)
	elif hid == "baek_yoonho":
		Fx.shockwave(world, from, col, 6.4, 0.5)
		Fx.ground_crack(world, from, col, 3.4, 0.6)
		for e in enemies:
			if is_instance_valid(e) and e.alive and e.global_position.distance_to(from) <= 6.5:
				damage_enemy(e, player.atk * 1.2 * pw, false, from, "hunter", true, el)
				if e.has_method("apply_stun"):
					e.apply_stun(1.0)
				var kd: Vector3 = e.global_position - from
				kd.y = 0.0
				if kd.length() > 0.05 and not e.boss:
					e.knock += kd.normalized() * 9.0
	elif hid == "choi_jong_in":
		for k in range(10):
			var ang: float = float(k) / 10.0 * TAU
			var dv: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
			spawn_player_projectile(from + Vector3(0, 1.1, 0) + dv * 0.6, dv * 21.0, player.atk * 0.6 * pw, dv, el)
	elif hid == "min_byung_gu":
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.28)
		player.chill_t = 0.0
		Fx.ring_pulse(world, from, col, 3.0, 0.5)
	else:
		# 7.11: canon roster supports - each hunter's rank stats scale a support burst / heal / guard
		var st_h: Dictionary = hd.get("stats", {})
		var pow_h: float = 0.85 + float(st_h.get("atk", 90)) / 420.0
		var role_h: String = str(hd.get("role", "")).to_lower()
		Fx.ring_pulse(world, from, col, 4.6, 0.45)
		Fx.ground_crack(world, from, col, 2.6, 0.5)
		if hid == "woo_jinchul":
			player.hp = min(player.max_hp, player.hp + player.max_hp * 0.12)
			player.invuln = max(player.invuln, 0.9)
		elif hid == "lee_ju_hee" or hid == "jo_gyu_hwan" or hid == "song_chi_yul":
			player.hp = min(player.max_hp, player.hp + player.max_hp * (0.2 if hid == "lee_ju_hee" else 0.13))
			player.chill_t = 0.0
		elif hid == "goto_ryuji":
			var fdir3: Vector3 = player.facing()
			Fx.slash_arc(world, from + Vector3(0.0, 1.0, 0.0), fdir3, col, 4.6, 70.0, 0.2, 0.0)
		for e in enemies:
			if not is_instance_valid(e) or not e.alive:
				continue
			var dist_h: float = e.global_position.distance_to(from)
			if hid == "goto_ryuji":
				var dd3: Vector3 = e.global_position - from
				dd3.y = 0.0
				if dd3.length() > 0.1 and dd3.normalized().dot(player.facing()) < 0.55:
					continue
				if dist_h > 7.5:
					continue
				damage_enemy(e, player.atk * 1.35 * pw * pow_h, true, from, "hunter", true, el)
			elif dist_h <= (6.4 if role_h.find("goliath") >= 0 or role_h.find("brute") >= 0 or role_h.find("brawler") >= 0 else 5.2):
				var dmg_h: float = player.atk * (0.9 if role_h.find("healer") >= 0 else 1.05) * pw * pow_h
				damage_enemy(e, dmg_h, role_h.find("mage") >= 0 or role_h.find("saint") >= 0, from, "hunter", true, el)
				if role_h.find("goliath") >= 0 or role_h.find("brute") >= 0 or role_h.find("iron wall") >= 0 or role_h.find("brawler") >= 0:
					if e.has_method("apply_stun"):
						e.apply_stun(0.8)
					var kd2: Vector3 = e.global_position - from
					kd2.y = 0.0
					if kd2.length() > 0.05 and not e.boss:
						e.knock += kd2.normalized() * 7.0
	if audio != null:
		audio.play("support", 1.0, 0.8)
	if ui != null:
		ui.banner("%s - %s" % [nm.to_upper(), sk.to_upper()], col, 1.4)
		ui.toast("SUPPORT: %s" % sk, col)
	bump_event("support_use")
	_dbg("[GATES] SUPPORT %s" % hid)
	return true

func _apply_hunter_look() -> void:
	if player == null or not is_instance_valid(player) or player.model.is_empty():
		return
	if not player.model.has("mats") or not player.model.has("head"):
		return
	var hd: Dictionary = hunter_mode_def()
	if not hd.is_empty():
		var hc: Color = hd.get("col", Color(0.6, 0.85, 1.0))
		Models.style_hunter(player.model, str(hd["id"]), hc, hc, hd.get("look", {}))
		return
	Models.reset_hunter_style(player.model)
	var it: Dictionary = save["gear"].get("armor", {})
	if it == null or it.is_empty():
		it = save["gear"].get("weapon", {})
	if it != null and not it.is_empty():
		var si: Variant = it.get("set_idx", -1)
		if typeof(si) == TYPE_INT or typeof(si) == TYPE_FLOAT:
			var sidx: int = int(si)
			if sidx >= 0:
				var bs: Dictionary = Combat.boss_set(sidx)
				if not bs.is_empty():
					var col: Color = bs.get("col", Color(0.6, 0.8, 1.0))
					var crown: Color = Color(0.0, 0.0, 0.0, 0.0)
					if sidx == 6 or sidx == 12:
						crown = col
					Models.tint_armor(player.model, col.darkened(0.25), col.darkened(0.55), crown)
					return

# ---- boss set drops ----
func _make_boss_item(gate_i: int, slot: String) -> Dictionary:
	var bs: Dictionary = Combat.boss_set(gate_i)
	if bs.is_empty():
		return {}
	var lv: float = float(save["level"])
	var rarity: int = 3 if gate_i >= 4 else 2
	var nm: String = str(bs["armor"]) if slot == "armor" else str(bs["weapon"])
	var it: Dictionary = {"slot": slot, "rarity": rarity, "name": nm, "atk": 0.0, "def": 0.0, "hp": 0.0, "crit": 0.0, "set_id": str(bs["id"]), "set_idx": gate_i, "set_name": str(bs["name"])}
	if slot == "weapon":
		it["atk"] = roundf((5.0 + lv * 1.0) * (1.0 + float(rarity) * 0.5) * 1.15)
	else:
		it["def"] = roundf((3.0 + lv * 0.6) * (1.0 + float(rarity) * 0.5) * 1.15)
		it["hp"] = roundf((20.0 + lv * 2.4) * (1.0 + float(rarity) * 0.4) * 1.15)
		it["crit"] = 0.02 + float(rarity) * 0.01
	return it

func _drop_boss_set(bpos: Vector3) -> void:
	var wi: Dictionary = _make_boss_item(selected_gate, "weapon")
	if not wi.is_empty():
		_spawn_pickup("gear", 0, wi, bpos + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	if rng.randf() < 0.65 or selected_gate <= 1:
		var ai: Dictionary = _make_boss_item(selected_gate, "armor")
		if not ai.is_empty():
			_spawn_pickup("gear", 0, ai, bpos + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	if rng.randf() < 0.30:
		var missing: Array = []
		for a in Combat.ARTIFACT_SETS:
			var ad: Dictionary = a
			for i in range(8):
				var pid: String = "%s_%d" % [str(ad["id"]), i]
				if not artifact_owned(pid):
					missing.append(pid)
		if not missing.is_empty():
			grant_artifact(str(missing[rng.randi_range(0, missing.size() - 1)]))
		else:
			save["abyssal"] = int(save.get("abyssal", 0)) + 2
			if ui != null:
				ui.toast("ABYSSAL +2", Color(0.75, 0.6, 1.0))

# ---- monarch milestones ----
func milestone_progress(m: Dictionary) -> int:
	var k: String = str(m["kind"])
	if k == "shadows":
		return (save["shadows"] as Array).size()
	if k == "clears":
		var n: int = 0
		for c in save["clears"]:
			n += int(c)
		return n
	if k == "weapon_copies":
		var n2: int = 0
		var wc: Dictionary = weapon_copies()
		for kk in wc.keys():
			n2 += int(wc[kk])
		return n2
	if k == "hunter_team":
		var n3: int = 0
		var team: Variant = save.get("hunter_team", [])
		if typeof(team) == TYPE_ARRAY:
			for hid in (team as Array):
				if str(hid) != "":
					n3 += 1
		return n3
	if k == "tower":
		return int(save.get("tower_best", 0))
	if k == "rank":
		return rank_index(rank_letter())
	if k == "ult":
		return int((save["counters"] as Dictionary).get("ult_use", 0))
	if k == "evolved":
		return evolved_count()
	if k == "promo":
		var best: int = 0
		for rec in save["shadows"]:
			best = max(best, Combat.promo_for_tier(int(rec.get("tier", 1))))
		return best
	return 0

func milestone_claimable_count() -> int:
	var done: Dictionary = save.get("milestones", {})
	var n: int = 0
	for m in MILESTONES:
		var md: Dictionary = m
		if not bool(done.get(str(md["id"]), false)) and milestone_progress(md) >= int(md["n"]):
			n += 1
	return n

func _grant_reward(rw: Dictionary) -> void:
	if rw.has("gold"):
		var g: int = int(rw["gold"])
		save["gold"] = int(save["gold"]) + g
		save["total_gold_earned"] = int(save["total_gold_earned"]) + g
	if rw.has("shades"):
		save["shades"] = int(save.get("shades", 0)) + int(rw["shades"])
	if rw.has("traces"):
		save["traces"] = int(save.get("traces", 0)) + int(rw["traces"])
	if rw.has("abyssal"):
		save["abyssal"] = int(save.get("abyssal", 0)) + int(rw["abyssal"])
	if rw.has("artifact"):
		grant_artifact(str(rw["artifact"]), false)
	if rw.has("weapon"):
		grant_weapon_copy(str(rw["weapon"]), 1, false)

func claim_milestones() -> int:
	if typeof(save.get("milestones")) != TYPE_DICTIONARY:
		save["milestones"] = {}
	var done: Dictionary = save["milestones"]
	var got: int = 0
	for m in MILESTONES:
		var md: Dictionary = m
		var mid: String = str(md["id"])
		if bool(done.get(mid, false)):
			continue
		if milestone_progress(md) < int(md["n"]):
			continue
		done[mid] = true
		_grant_reward(md.get("reward", {}))
		got += 1
		_dbg("[GATES] MILESTONE %s" % mid)
	if got > 0:
		SaveData.save_data(save)
		if ui != null:
			ui.toast("%d MILESTONE REWARD%s CLAIMED" % [got, "" if got == 1 else "S"], Color(1.0, 0.85, 0.45))
		if audio != null:
			audio.play("milestone", 1.0, 0.8)
		if ui != null:
			ui.refresh_menu()
			ui.refresh_panels()
	else:
		if ui != null:
			ui.toast("NO MILESTONES READY", Color(0.8, 0.85, 0.9))
	return got

func milestones_text() -> String:
	var done: Dictionary = save.get("milestones", {})
	var lines: Array = []
	for m in MILESTONES:
		var md: Dictionary = m
		var ok: bool = bool(done.get(str(md["id"]), false))
		var cur: int = mini(milestone_progress(md), int(md["n"]))
		lines.append("%s %s - %s  (%d/%d)" % ["[X]" if ok else "[ ]", str(md["name"]), str(md["desc"]), cur, int(md["n"])])
	lines.append("")
	lines.append("Ready to claim: %d" % milestone_claimable_count())
	return "\n".join(lines)

# ---- shop ----
func _res_count(k: String) -> int:
	if k == "gold":
		return int(save.get("gold", 0))
	return int(save.get(k, 0))

func _res_spend(k: String, c: int) -> void:
	if k == "gold":
		save["gold"] = int(save.get("gold", 0)) - c
	else:
		save[k] = int(save.get(k, 0)) - c

func shop_item(i: int) -> Dictionary:
	if i < 0 or i >= SHOP_ITEMS.size():
		return {}
	return SHOP_ITEMS[i]

func shop_item_text(i: int) -> String:
	var it: Dictionary = shop_item(i)
	if it.is_empty():
		return ""
	var ck: String = str(it["cost_key"])
	var c: int = int(it["cost"])
	var own: int = _res_count(ck)
	return "%s  (%d %s)  -  %s" % [str(it["name"]), c, ck.to_upper(), str(it["desc"])]

func shop_can_buy(i: int) -> bool:
	var it: Dictionary = shop_item(i)
	if it.is_empty():
		return false
	if str(it["id"]) == "hunter":
		for h in Combat.HUNTERS:
			if not hunter_owned(str((h as Dictionary)["id"])):
				return _res_count(str(it["cost_key"])) >= int(it["cost"])
		return false
	if str(it["id"]) == "artifact":
		for pid in _missing_artifacts():
			return _res_count(str(it["cost_key"])) >= int(it["cost"])
		return false
	return _res_count(str(it["cost_key"])) >= int(it["cost"])

func _missing_artifacts() -> Array:
	var out: Array = []
	for a in Combat.ARTIFACT_SETS:
		var ad: Dictionary = a
		for i in range(8):
			var pid: String = "%s_%d" % [str(ad["id"]), i]
			if not artifact_owned(pid):
				out.append(pid)
	return out

# ---- 7.0/7.1: the in-gate store and potions (shop stays restricted in the job change quest) ----
func potions_allowed() -> bool:
	return true

func _potions_dict() -> Dictionary:
	if typeof(save.get("potions")) != TYPE_DICTIONARY:
		save["potions"] = {"heal": 0, "great": 0, "stamina": 0, "mana": 0}
	var d: Dictionary = save["potions"]
	for pk in POTION_KINDS:
		if not d.has(pk):
			d[pk] = 0
	return d

func potion_key(kind: String) -> String:
	return kind if POTION_KINDS.has(kind) else "heal"

func potion_count(kind: String = "heal") -> int:
	var d: Dictionary = _potions_dict()
	return int(d.get(potion_key(kind), 0))

func potion_display_name(kind: String) -> String:
	match potion_key(kind):
		"great":
			return "GREATER HEALING POTION"
		"stamina":
			return "STAMINA POTION"
		"mana":
			return "MANA POTION"
	return "HEALING POTION"

func potion_color(kind: String) -> Color:
	match potion_key(kind):
		"great":
			return Color(1.0, 0.5, 0.72)
		"stamina":
			return Color(0.5, 0.92, 0.6)
		"mana":
			return Color(0.45, 0.7, 1.0)
	return Color(0.95, 0.32, 0.3)

func potion_effect_text(kind: String) -> String:
	match potion_key(kind):
		"great":
			return "75% HP"
		"stamina":
			return "60% STAMINA"
		"mana":
			return "60% MANA"
	return "40% HP"

func potion_price(kind: String) -> int:
	# 7.2: the price shown on the POTIONS popup rows comes from the gate store itself
	var pid: String = "potion"
	match potion_key(kind):
		"great":
			pid = "gpotion"
		"stamina":
			pid = "spotion"
		"mana":
			pid = "mpotion"
	for it in GATE_SHOP_ITEMS:
		if str((it as Dictionary).get("id", "")) == pid:
			return int((it as Dictionary).get("cost", 0))
	return 0

# ---- 7.1: items (quest items such as the heartstone) and the inventory ----
func _items_dict() -> Dictionary:
	if typeof(save.get("items")) != TYPE_DICTIONARY:
		save["items"] = {}
	return save["items"]

func item_count(id: String) -> int:
	return int((_items_dict() as Dictionary).get(id, 0))

func add_item(id: String, n: int = 1) -> void:
	if id == "" or n <= 0:
		return
	var itd: Dictionary = _items_dict()
	itd[id] = int(itd.get(id, 0)) + n
	save["items"] = itd

func remove_item(id: String, n: int = 1) -> void:
	var itd: Dictionary = _items_dict()
	itd[id] = max(0, int(itd.get(id, 0)) - n)
	if int(itd[id]) <= 0:
		itd.erase(id)
	save["items"] = itd

func heartstone_count() -> int:
	return item_count("heartstone")

func can_use_heartstone_now() -> bool:
	if state != "gate" or not class_gate or heartstone_count() <= 0:
		return false
	if class_quest_results_on or class_offer_on:
		return false
	return not ["results", "forfeit", "done"].has(class_quest_phase)

# ---- 7.1: weapon collection and switching weapons from the inventory ----
func _sync_weapon_collection() -> void:
	if typeof(save.get("weapon_collection")) != TYPE_DICTIONARY:
		save["weapon_collection"] = {}
	var wc: Dictionary = save["weapon_collection"]
	var gv: Variant = save.get("gear", {})
	if typeof(gv) == TYPE_DICTIONARY:
		var gw: Variant = (gv as Dictionary).get("weapon", {})
		if typeof(gw) == TYPE_DICTIONARY and not (gw as Dictionary).is_empty():
			wc[str((gw as Dictionary).get("name", ""))] = true
	var invv: Variant = save.get("inventory", [])
	if typeof(invv) == TYPE_ARRAY:
		for it in (invv as Array):
			if typeof(it) == TYPE_DICTIONARY and str((it as Dictionary).get("slot", "")) == "weapon":
				wc[str((it as Dictionary).get("name", ""))] = true
	save["weapon_collection"] = wc

func _collect_weapon_item(it: Dictionary) -> void:
	if it.is_empty() or str(it.get("slot", "")) != "weapon":
		return
	var nm: String = str(it.get("name", ""))
	if nm == "":
		return
	if typeof(save.get("weapon_collection")) != TYPE_DICTIONARY:
		save["weapon_collection"] = {}
	(save["weapon_collection"] as Dictionary)[nm] = true

func weapon_collection_has(nm: String) -> bool:
	if typeof(save.get("weapon_collection")) != TYPE_DICTIONARY:
		return false
	return bool((save["weapon_collection"] as Dictionary).get(nm, false))

func weapon_class_lines() -> Array:
	var out: Array = []
	var wi: int = weapon_idx()
	var lo: Array = weapon_loadout()
	var cur: String = str(lo[wi]) if wi < lo.size() else ""
	for cls in Combat.WEAPON_IDS:
		var id: String = str(cls)
		var wd: Dictionary = Combat.weapon(id)
		var n: int = weapon_owned_count(id)
		out.append({"id": id, "name": str(wd["name"]), "element": Combat.element_name(str(wd["element"])), "count": n, "owned": n > 0, "equipped": id == cur})
	return out

func blade_collection_lines() -> Array:
	var out: Array = []
	var equipped_name: String = ""
	var gw: Variant = save.get("gear", {})
	if typeof(gw) == TYPE_DICTIONARY:
		var gi: Variant = (gw as Dictionary).get("weapon", {})
		if typeof(gi) == TYPE_DICTIONARY and not (gi as Dictionary).is_empty():
			equipped_name = str((gi as Dictionary).get("name", ""))
	for r in range(5):
		var nm: String = weapon_name_for(r)
		var in_inv: bool = false
		var invv: Variant = save.get("inventory", [])
		if typeof(invv) == TYPE_ARRAY:
			for it in (invv as Array):
				if typeof(it) == TYPE_DICTIONARY and str((it as Dictionary).get("slot", "")) == "weapon" and str((it as Dictionary).get("name", "")) == nm:
					in_inv = true
					break
		out.append({"name": nm, "rarity": str(RARITY_NAMES[clamp(r, 0, 4)]), "collected": weapon_collection_has(nm) or in_inv or nm == equipped_name, "owned": in_inv or nm == equipped_name, "equipped": nm == equipped_name})
	return out

func equip_weapon_class(cls: String) -> bool:
	if not Combat.WEAPON_IDS.has(cls) or not owns_weapon(cls):
		return false
	var lo: Array = weapon_loadout().duplicate()
	var wi: int = weapon_idx()
	if str(lo[wi]) == cls:
		return true
	var at: int = lo.find(cls)
	if at >= 0:
		save["weapon_idx"] = at
	else:
		lo[wi] = cls
		save["loadout"] = lo
		save["weapon_idx"] = wi
	SaveData.save_data(save)
	if player != null and is_instance_valid(player):
		apply_player_weapon_visual()
	_dbg("[GATES] WEAPON_EQUIP %s" % cls)
	if ui != null:
		ui.toast("WEAPON: %s" % str(Combat.weapon(cls)["name"]).to_upper(), Combat.element_color(str(Combat.weapon(cls)["element"])))
		ui.refresh_panels()
	return true

func inventory_summary_text() -> String:
	var hp_s: String = "HP -"
	if player != null and is_instance_valid(player):
		hp_s = "HP %d/%d" % [int(ceil(player.hp)), int(ceil(player.max_hp))]
	return "%s  ·  STAMINA %d/%d  ·  MANA %d/%d  ·  GOLD %d" % [hp_s, int(round(stamina)), int(stamina_max()), int(round(mana)), int(mana_max()), int(save.get("gold", 0))]

func potions_inventory_text() -> String:
	# 7.2 copy (Instinct): one row per potion held, name and count; an empty bag reads Nothing here yet.
	var d: Dictionary = _potions_dict()
	var out: Array = []
	for pk in POTION_KINDS:
		var n: int = int(d.get(str(pk), 0))
		if n > 0:
			out.append("%s  x%d  -  %s" % [potion_display_name(str(pk)), n, potion_effect_text(str(pk))])
	if out.is_empty():
		return "Nothing here yet."
	return "\n".join(out)

func quest_items_text() -> String:
	var lines: Array = []
	var hs: int = heartstone_count()
	if hs > 0:
		lines.append("IGRIS'S HEARTSTONE  x%d" % hs)
		lines.append("Using it ends the trial and forfeits the job.")
	else:
		lines.append("Nothing here yet.")
	return "\n".join(lines)

func weapons_inventory_text() -> String:
	var lines: Array = []
	for w in weapon_class_lines():
		var wd: Dictionary = w
		if bool(wd["owned"]):
			lines.append("%s  x%d  -  %s" % [str(wd["name"]).to_upper(), int(wd["count"]), str(wd["element"])])
		else:
			lines.append("%s  -  NOT FOUND" % str(wd["name"]).to_upper())
	return "\n".join(lines)

func blade_collection_text() -> String:
	var lines: Array = []
	for b in blade_collection_lines():
		var bd: Dictionary = b
		var state: String = "OWNED" if bool(bd["owned"]) else ("COLLECTED" if bool(bd["collected"]) else "NOT FOUND")
		var eq: String = "  (EQUIPPED)" if bool(bd["equipped"]) else ""
		lines.append("%s  %s  -  %s%s" % [state, str(bd["name"]), str(bd["rarity"]), eq])
	return "\n".join(lines)

func gate_shop_item(i: int) -> Dictionary:
	if i < 0 or i >= GATE_SHOP_ITEMS.size():
		return {}
	return GATE_SHOP_ITEMS[i]

func gate_shop_item_text(i: int) -> String:
	var it: Dictionary = gate_shop_item(i)
	if it.is_empty():
		return ""
	return "%s  (%d GOLD)  -  %s" % [Lang.t(str(it["name"])), int(it["cost"]), Lang.t(str(it["desc"]))]

func gate_shop_can_buy(i: int) -> bool:
	var it: Dictionary = gate_shop_item(i)
	if it.is_empty():
		return false
	return int(save.get("gold", 0)) >= int(it["cost"])

func buy_gate_shop_item(id: String) -> bool:
	if class_gate:
		if ui != null:
			ui.toast("[SHOP ABILITY IS RESTRICTED HERE]", Color(1.0, 0.85, 0.45))
		return false
	var idx: int = -1
	for i in range(GATE_SHOP_ITEMS.size()):
		if str((GATE_SHOP_ITEMS[i] as Dictionary)["id"]) == id:
			idx = i
			break
	if idx < 0:
		return false
	var it: Dictionary = GATE_SHOP_ITEMS[idx]
	var cost: int = int(it["cost"])
	if int(save.get("gold", 0)) < cost:
		if ui != null:
			ui.toast("NOT ENOUGH GOLD", Color(1.0, 0.65, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	if id == "potion" or id == "gpotion" or id == "spotion" or id == "mpotion":
		save["gold"] = int(save["gold"]) - cost
		var pd: Dictionary = _potions_dict()
		var key: String = "heal"
		if id == "gpotion":
			key = "great"
		elif id == "spotion":
			key = "stamina"
		elif id == "mpotion":
			key = "mana"
		pd[key] = int(pd.get(key, 0)) + 1
		if ui != null:
			ui.toast("%s x%d" % [str(it["name"]), int(pd[key])], Color(0.7, 0.95, 1.0))
	elif id == "weapon_copy":
		var pick: String = ""
		for cls in Combat.WEAPON_IDS:
			if owns_weapon(str(cls)) and weapon_owned_count(str(cls)) < 2:
				pick = str(cls)
				break
		if pick == "":
			for cls in Combat.WEAPON_IDS:
				if not owns_weapon(str(cls)):
					pick = str(cls)
					break
		if pick == "":
			pick = str(Combat.WEAPON_IDS[rng.randi_range(0, Combat.WEAPON_IDS.size() - 1)])
		save["gold"] = int(save["gold"]) - cost
		grant_weapon_copy(pick, 1, true)
	elif id == "gear_cache":
		save["gold"] = int(save["gold"]) - cost
		var item: Dictionary = _roll_gear(1)
		_apply_gear(item)
	elif id == "shades5":
		save["gold"] = int(save["gold"]) - cost
		save["shades"] = int(save.get("shades", 0)) + 5
		if ui != null:
			ui.toast("+5 SHADES", Color(0.7, 0.9, 1.0))
	SaveData.save_data(save)
	bump_event("shop_buy")
	if audio != null:
		audio.play("gold", 1.0, 0.7)
	if ui != null:
		ui.refresh_menu()
	_dbg("[GATES] GATE_SHOP %s" % id)
	return true

func use_potion(kind: String = "heal") -> bool:
	if state != "gate" or player == null or not is_instance_valid(player) or not player.alive:
		return false
	var key: String = potion_key(kind)
	var cnt: int = potion_count(key)
	if cnt <= 0:
		if ui != null:
			ui.toast("NO %s  -  BUY ONE IN THE SHOP" % potion_display_name(key), Color(1.0, 0.65, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var frac: float = 0.40
	if key == "great":
		frac = 0.75
	elif key == "stamina" or key == "mana":
		frac = 0.60
	if key == "heal" or key == "great":
		if player.hp >= player.max_hp - 0.5:
			if ui != null:
				ui.toast("HP IS ALREADY FULL", Color(0.85, 0.9, 0.95))
			return false
	elif key == "stamina":
		if stamina >= stamina_max() - 0.5:
			if ui != null:
				ui.toast("STAMINA IS ALREADY FULL", Color(0.85, 0.9, 0.95))
			return false
	else:
		if mana >= mana_max() - 0.5:
			if ui != null:
				ui.toast("MANA IS ALREADY FULL", Color(0.85, 0.9, 0.95))
			return false
	var pd: Dictionary = _potions_dict()
	pd[key] = cnt - 1
	if key == "heal" or key == "great":
		player.hp = min(player.max_hp, player.hp + player.max_hp * frac)
	elif key == "stamina":
		stamina = min(stamina_max(), stamina + stamina_max() * frac)
	else:
		mana = min(mana_max(), mana + mana_max() * frac)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("[YOU USED A %s.]" % potion_display_name(key), potion_color(key).lerp(Color(1, 1, 1), 0.35))
	if audio != null:
		audio.play("pickup", 1.0, 0.6)
	_dbg("[GATES] POTION %s" % key)
	return true

func buy_shop_item(id: String) -> bool:
	var idx: int = -1
	for i in range(SHOP_ITEMS.size()):
		if str((SHOP_ITEMS[i] as Dictionary)["id"]) == id:
			idx = i
			break
	if idx < 0:
		return false
	var it: Dictionary = SHOP_ITEMS[idx]
	if not shop_can_buy(idx):
		if ui != null:
			ui.toast("NOT ENOUGH RESOURCES", Color(1.0, 0.65, 0.5))
		if audio != null:
			audio.play("deny", 1.0, 0.6)
		return false
	var ck: String = str(it["cost_key"])
	var c: int = int(it["cost"])
	if id == "copies":
		var pick: String = ""
		for cls in Combat.WEAPON_IDS:
			if owns_weapon(str(cls)) and weapon_owned_count(str(cls)) < 2:
				pick = str(cls)
				break
		if pick == "":
			for cls in Combat.WEAPON_IDS:
				if not owns_weapon(str(cls)):
					pick = str(cls)
					break
		if pick == "":
			pick = str(Combat.WEAPON_IDS[rng.randi_range(0, Combat.WEAPON_IDS.size() - 1)])
		_res_spend(ck, c)
		grant_weapon_copy(pick, 1, true)
	elif id == "shades10":
		_res_spend(ck, c)
		save["shades"] = int(save.get("shades", 0)) + 10
		if ui != null:
			ui.toast("+10 SHADES", Color(0.7, 0.9, 1.0))
	elif id == "trace1":
		_res_spend(ck, c)
		save["traces"] = int(save.get("traces", 0)) + 1
		if ui != null:
			ui.toast("+1 TRACE", Color(0.6, 0.95, 0.7))
	elif id == "abyss1":
		_res_spend(ck, c)
		save["abyssal"] = int(save.get("abyssal", 0)) + 1
		if ui != null:
			ui.toast("+1 ABYSSAL SHARD", Color(0.8, 0.65, 1.0))
	elif id == "artifact":
		var miss: Array = _missing_artifacts()
		if miss.is_empty():
			return false
		_res_spend(ck, c)
		grant_artifact(str(miss[rng.randi_range(0, miss.size() - 1)]), true)
	elif id == "hunter":
		var nxt: String = ""
		for h in Combat.HUNTERS:
			var hid: String = str((h as Dictionary)["id"])
			if not hunter_owned(hid):
				nxt = hid
				break
		if nxt == "":
			return false
		_res_spend(ck, c)
		if typeof(save.get("hunters")) != TYPE_ARRAY:
			save["hunters"] = []
		(save["hunters"] as Array).append(nxt)
		_ensure_hunter_team()
		if ui != null:
			ui.toast("HUNTER RECRUITED: %s" % str(Combat.hunter_def(nxt).get("name", "?")), Color(0.85, 0.95, 1.0))
		if audio != null:
			audio.play("hunter", 1.0, 0.8)
	SaveData.save_data(save)
	bump_event("shop_buy")
	if audio != null:
		audio.play("gold", 1.0, 0.7)
	if ui != null:
		ui.refresh_menu()
		ui.refresh_panels()
	_dbg("[GATES] SHOP %s" % id)
	return true

# ---- save export / import ----
func export_save_text() -> String:
	SaveData.save_data(save)
	var txt: String = JSON.stringify(save)
	var f: FileAccess = FileAccess.open("user://gates_export.json", FileAccess.WRITE)
	if f != null:
		f.store_string(txt)
		f.close()
	DisplayServer.clipboard_set(txt)
	_dbg("[GATES] EXPORT %d chars" % txt.length())
	return txt

func import_save_text(txt: String) -> bool:
	var t: String = txt.strip_edges()
	if t.length() < 20:
		if ui != null:
			ui.toast("IMPORT: clipboard is empty", Color(1.0, 0.6, 0.5))
		return false
	var parsed: Variant = JSON.parse_string(t)
	if typeof(parsed) != TYPE_DICTIONARY:
		if ui != null:
			ui.toast("IMPORT: not a Gates save", Color(1.0, 0.6, 0.5))
		return false
	var pd: Dictionary = parsed
	if not pd.has("level") or not pd.has("gold"):
		if ui != null:
			ui.toast("IMPORT: not a Gates save", Color(1.0, 0.6, 0.5))
		return false
	var d: Dictionary = SaveData.default_data()
	for k in pd.keys():
		d[k] = pd[k]
	var defs: Dictionary = SaveData.default_settings()
	if typeof(d.get("settings")) != TYPE_DICTIONARY:
		d["settings"] = defs
	else:
		var st: Dictionary = d["settings"]
		for k in defs.keys():
			if not st.has(k):
				st[k] = defs[k]
		d["settings"] = st
	d["version"] = SaveData.VERSION
	save = d
	_migrate_p41()
	_ensure_hunter_team()
	selected_gate = int(clamp(int(save.get("selected_gate", 0)), 0, GATES.size() - 1))
	Lang.set_lang(str(settings().get("lang", "en")))
	SaveData.save_data(save)
	apply_graphics()
	apply_audio()
	_dbg("[GATES] IMPORT_OK")
	if ui != null:
		ui.toast("SAVE IMPORTED", Color(0.7, 0.95, 1.0))
		ui.refresh_menu()
		ui.refresh_panels()
		ui.apply_language()
	return true


# ---------------- 4.0 Part 3: EXTRA MODES, BOARD, ARCHIVE ----------------

func m4() -> Dictionary:
	if typeof(save.get("m4")) != TYPE_DICTIONARY:
		save["m4"] = {}
	return save["m4"]

func extra_seed(k: String) -> int:
	var n: int = 7
	for i in range(k.length()):
		n = (n * 31 + k.unicode_at(i)) % 1000003
	return n

func extra_rng(k: String) -> RandomNumberGenerator:
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = extra_seed(k)
	return r

func _week_index() -> int:
	return int(Time.get_unix_time_from_system() / 604800.0)

func reverse_on() -> bool:
	return bool(m4().get("reverse", false))

func reverse_sign() -> float:
	if reverse_on():
		return -1.0
	return 1.0

func toggle_reverse() -> void:
	var m: Dictionary = m4()
	m["reverse"] = not bool(m.get("reverse", false))
	SaveData.save_data(save)
	if ui != null:
		ui.toast("REVERSE MODE %s  -  controls flipped, rewards +50%%" % ("ON" if reverse_on() else "OFF"), Color(1.0, 0.86, 0.45))
		ui.refresh_panels()
	_dbg("[GATES] REVERSE %s" % str(reverse_on()))

func extra_best(id: String) -> float:
	var m: Dictionary = m4()
	if typeof(m.get("best")) != TYPE_DICTIONARY:
		return 0.0
	return float((m["best"] as Dictionary).get(id, 0.0))

func extra_set_best(id: String, v: float) -> bool:
	var m: Dictionary = m4()
	if typeof(m.get("best")) != TYPE_DICTIONARY:
		m["best"] = {}
	var b: Dictionary = m["best"]
	if v > float(b.get(id, 0.0)):
		b[id] = v
		return true
	return false

func extra_week_best_put(id: String, v: float) -> bool:
	var m: Dictionary = m4()
	if typeof(m.get("wb")) != TYPE_DICTIONARY:
		m["wb"] = {}
	var wb: Dictionary = m["wb"]
	var wk: String = _ch_key("weekly")
	var cur: Dictionary = {}
	if typeof(wb.get(id)) == TYPE_DICTIONARY:
		cur = wb[id]
	var prev: float = 0.0
	if str(cur.get("key", "")) == wk:
		prev = float(cur.get("best", 0.0))
	if v > prev:
		wb[id] = {"key": wk, "best": v}
		return true
	return false

func waves_with_mods(waves: Array, mods: Array) -> Array:
	var swarm: int = 0
	for m in mods:
		if (m as Dictionary).has("swarm"):
			swarm += int((m as Dictionary)["swarm"])
	var out: Array = []
	for w in waves:
		var row: Array = [int((w as Array)[0]) + swarm]
		for i in range(1, (w as Array).size()):
			row.append(int((w as Array)[i]))
		out.append(row)
	return out

func extra_survival_waves(start: int, n: int) -> Array:
	var out: Array = []
	for i in range(n):
		var f: int = start + i
		var m: int = min(3 + int(f / 3), 7)
		var rr: int = min(1 + int(f / 5), 4)
		var b: int = min(1 + int(f / 7), 3)
		out.append([m, rr, b])
	return out

func extra_safe_gate(gi: int) -> int:
	if gi >= 0 and gi < GATES.size() and gate_unlocked(gi):
		return gi
	var best: int = 0
	for i in range(GATES.size()):
		if gate_unlocked(i):
			best = i
	return best

func extra_side_def(id: String) -> Dictionary:
	var src: Array = Modes.all_side()
	for x in src:
		var d: Dictionary = x
		if str(d.get("id", "")) != id:
			continue
		var r: Dictionary = {"id": id, "kind": "waves"}
		var gi: int = int(d.get("gate", 0))
		r["gate"] = gi
		r["name"] = str(d.get("name", id))
		r["boss"] = str(d.get("boss", "Gate Boss"))
		r["boss_kind"] = str(d.get("boss_kind", "chief"))
		r["waves"] = (d.get("waves", [[3, 2]]) as Array).duplicate(true)
		r["gold"] = int(d.get("gold", 100))
		r["xp"] = int(d.get("xp", 100))
		r["mods"] = (d.get("mods", []) as Array).duplicate(true)
		r["bonus"] = (d.get("bonus", {}) as Dictionary).duplicate(true)
		r["desc"] = str(d.get("desc", ""))
		if not gate_unlocked(gi):
			r["locked"] = "CLEAR THE BASE GATE FIRST"
		return r
	return {}

func extra_mode_def(id: String) -> Dictionary:
	if id.begins_with("side") or id == "throne" or id == "edge":
		return extra_side_def(id)
	var base: Dictionary = {}
	for x in Modes.MODES:
		if str((x as Dictionary).get("id", "")) == id:
			base = (x as Dictionary).duplicate(true)
	if base.is_empty():
		return {}
	var day: String = Time.get_date_string_from_system()
	var r: Dictionary = base
	if id == "daily_dungeon":
		var dg: Array = Modes.DAILY_GATES
		var idx: int = int(Time.get_unix_time_from_system() / 86400.0) % dg.size()
		var gi: int = extra_safe_gate(int(dg[idx]))
		var gb: Dictionary = GATES[gi]
		r["gate"] = gi
		r["name"] = "DAILY DUNGEON - " + str(gb["name"])
		r["boss"] = str(gb["boss"])
		r["boss_kind"] = str(gb["boss_kind"])
		r["waves"] = [[3, 2], [3, 2], [4, 2]]
		r["gold"] = 180 + gi * 40
		r["xp"] = 150 + gi * 30
		r["mods"] = []
		r["bonus"] = {"traces": 2}
	elif id == "instant":
		r["gate"] = 0
		r["boss"] = "Goblin Chief"
		r["boss_kind"] = "chief"
		r["waves"] = [[4, 1], [3, 1, 1]]
		r["gold"] = 70
		r["xp"] = 60
		r["mods"] = []
	elif id == "red_gate":
		var rg_arr: Array = [5, 4, 3, 6, 7, 8]
		var rg: int = extra_safe_gate(int(rg_arr[extra_seed("red:" + day) % rg_arr.size()]))
		var rb: Dictionary = GATES[rg]
		r["gate"] = rg
		r["name"] = "RED GATE - " + str(rb["name"])
		r["gate_name"] = str(rb["name"])
		r["boss"] = str(rb["boss"])
		r["boss_kind"] = str(rb["boss_kind"])
		r["waves"] = (rb["waves"] as Array).duplicate(true)
		r["gold"] = int(round(float(rb["reward_gold"]) * 2.5))
		r["xp"] = int(round(float(rb["reward_xp"]) * 2.5))
		r["mods"] = [{"ehp": 1.2}]
		r["bonus"] = {"traces": 1}
		r["gate_patch"] = {"accent": Color(1.0, 0.32, 0.26), "fog": Color(0.14, 0.02, 0.02), "floor": Color(0.13, 0.045, 0.045)}
	elif id == "unstable":
		var rr: RandomNumberGenerator = extra_rng("unstable:" + str(int(Time.get_unix_time_from_system() / 3600.0)))
		var pool: Array = CH_MODS.duplicate()
		var picks: Array = []
		for i in range(3):
			var k: int = rr.randi_range(0, pool.size() - 1)
			picks.append((pool[k] as Dictionary).duplicate(true))
			pool.remove_at(k)
		var ug: int = extra_safe_gate(rr.randi_range(2, 9))
		var ub: Dictionary = GATES[ug]
		r["gate"] = ug
		r["name"] = "UNSTABLE DUNGEON - " + str(ub["name"])
		r["boss"] = str(ub["boss"])
		r["boss_kind"] = str(ub["boss_kind"])
		r["waves"] = waves_with_mods(ub["waves"], picks)
		r["gold"] = int(round(float(ub["reward_gold"]) * 1.6))
		r["xp"] = int(round(float(ub["reward_xp"]) * 1.6))
		r["mods"] = picks
	elif id == "mind_rift":
		r["gate"] = extra_safe_gate(4)
		r["boss"] = "Rift Echo"
		r["boss_kind"] = "echo"
		r["waves"] = [[3, 3], [3, 4], [4, 4]]
		r["gold"] = 150
		r["xp"] = 130
		r["mods"] = [{"espd": 1.08}]
		r["bonus"] = {"shades": 8}
	elif id == "simulation":
		r["gate"] = 0
		r["boss"] = "Simulation Construct"
		r["boss_kind"] = "architect"
		r["waves"] = []
		r["gold"] = 0
		r["xp"] = 0
		r["mods"] = [{"ehp": 15.0, "eatk": 0.05}]
		r["limit"] = 20.0
	elif id == "calamity":
		var els: Array = ["fire", "water", "wind", "light", "dark"]
		var gmap: Array = [1, 2, 3, 5, 4]
		var wi: int = _week_index() % els.size()
		var cg: int = extra_safe_gate(int(gmap[wi]))
		r["gate"] = cg
		r["name"] = "POWER OF CALAMITY - " + str(els[wi]).to_upper()
		r["boss"] = "Calamity Incarnation"
		r["boss_kind"] = str(GATES[cg]["boss_kind"])
		r["waves"] = []
		r["gold"] = 0
		r["xp"] = 0
		r["mods"] = [{"ehp": 20.0, "eatk": 0.05}]
		r["limit"] = 20.0
	elif id == "battle_time":
		var tw: int = _week_index()
		var tgates: Array = [5, 6, 7, 8, 9, 10, 11]
		var tg: int = extra_safe_gate(int(tgates[tw % tgates.size()]))
		var rules: Array = [
			{"name": "NO SHADOWS", "desc": "Your shadows cannot enter this gate.", "mods": [{"ehp": 0.9}]},
			{"name": "FRAGILE HUNTER", "desc": "Your max health is 30% lower.", "mods": [{"php": 0.7}]},
			{"name": "NO MERCY", "desc": "Boss has +70% HP.", "mods": [{"ehp": 1.7}]}
		]
		var rl: Dictionary = rules[tw % rules.size()]
		r["gate"] = tg
		r["name"] = "BATTLEFIELD OF TIME - " + str(rl["name"])
		r["boss"] = str(GATES[tg]["boss"])
		r["boss_kind"] = str(GATES[tg]["boss_kind"])
		r["waves"] = []
		r["gold"] = 350
		r["xp"] = 300
		r["mods"] = (rl["mods"] as Array).duplicate(true)
		r["limit"] = 90.0
		r["desc"] = "Rule: " + str(rl["desc"]) + " Kill it fast - best time wins."
	elif id == "battle_trials":
		r["gate"] = extra_safe_gate(4)
		r["boss"] = "Trial Warden"
		r["boss_kind"] = "warden"
		r["waves"] = extra_survival_waves(1, 40)
		r["gold"] = 200
		r["xp"] = 180
		r["mods"] = [{"ehp": 0.85}]
		r["limit"] = 60.0
	elif id == "battle_chaos":
		r["gate"] = extra_safe_gate(6)
		r["boss"] = "Chaos Incarnate"
		r["boss_kind"] = "sovereign"
		r["waves"] = extra_survival_waves(2, 40)
		r["gold"] = 260
		r["xp"] = 240
		r["mods"] = []
		r["limit"] = 75.0
	elif id == "workshop":
		r["gate"] = extra_safe_gate(6)
		r["boss"] = "Monarch of the Workshop"
		r["boss_kind"] = "monarch"
		r["waves"] = [[3, 2], [4, 2, 1], [4, 3, 1], [5, 3, 1], [5, 3, 2]]
		r["gold"] = 500
		r["xp"] = 450
		r["mods"] = []
		r["bonus"] = {"traces": 2}
	elif id == "guild_boss":
		var wk_n: int = _week_index()
		var gnames: Array = ["GUILD BOSS - ASHEN TYRANT", "GUILD BOSS - DROWNED KING", "GUILD BOSS - STORM ARCHITECT", "GUILD BOSS - ECLIPSE EMPEROR"]
		var gkinds: Array = ["tyrant", "cardinal", "architect", "emperor"]
		var ggates: Array = [9, 8, 10, 5]
		var gg: int = extra_safe_gate(int(ggates[wk_n % 4]))
		r["gate"] = gg
		r["name"] = str(gnames[wk_n % 4])
		r["boss"] = str(gnames[wk_n % 4]).replace("GUILD BOSS - ", "")
		r["boss_kind"] = str(gkinds[wk_n % 4])
		r["waves"] = []
		r["gold"] = 300
		r["xp"] = 280
		r["mods"] = [{"ehp": 0.8, "eatk": 0.75}]
		r["max_stage"] = 6
	elif id == "rematch":
		var beaten: Array = []
		var cl: Array = save.get("clears", [])
		for i in range(GATES.size()):
			if i < cl.size() and int(cl[i]) > 0 and gate_unlocked(i):
				beaten.append(i)
		if beaten.is_empty():
			r["locked"] = "CLEAR A GATE FIRST"
			return r
		var mg: int = int(beaten[extra_seed("rematch:" + day) % beaten.size()])
		var mb: Dictionary = GATES[mg]
		var conds: Array = [
			{"name": "SHARPENED", "mods": [{"ehp": 1.35, "eatk": 1.3}]},
			{"name": "NO MERCY", "mods": [{"eatk": 1.5}]},
			{"name": "SWIFT FANG", "mods": [{"espd": 1.25}]}
		]
		var cnd: Dictionary = conds[extra_seed("rematchc:" + day) % conds.size()]
		r["gate"] = mg
		r["name"] = "BOSS REMATCH - " + str(mb["boss"])
		r["boss"] = str(mb["boss"])
		r["boss_kind"] = str(mb["boss_kind"])
		r["waves"] = []
		r["gold"] = 200 + mg * 30
		r["xp"] = 180 + mg * 25
		r["mods"] = (cnd["mods"] as Array).duplicate(true)
		r["desc"] = "Back again with a condition: " + str(cnd["name"]) + "."
	elif id == "encore":
		var ec: Array = []
		var cl2: Array = save.get("clears", [])
		for i in range(GATES.size()):
			if i < cl2.size() and int(cl2[i]) > 0 and gate_unlocked(i):
				ec.append(i)
		if ec.is_empty():
			r["locked"] = "CLEAR A GATE FIRST"
			return r
		var eg: int = int(ec[extra_seed("encore:" + day) % ec.size()])
		var eb: Dictionary = GATES[eg]
		r["gate"] = eg
		r["name"] = "ENCORE - " + str(eb["name"])
		r["boss"] = str(eb["boss"])
		r["boss_kind"] = str(eb["boss_kind"])
		r["waves"] = (eb["waves"] as Array).duplicate(true)
		r["gold"] = int(round(float(eb["reward_gold"]) * 1.5))
		r["xp"] = int(round(float(eb["reward_xp"]) * 1.5))
		r["mods"] = [{"ehp": 1.2}]
	return r

func mode_row_title(id: String) -> String:
	var d: Dictionary = extra_mode_def(id)
	if d.is_empty():
		return id.to_upper()
	return str(d.get("name", id.to_upper()))

func mode_row_desc(id: String) -> String:
	var d: Dictionary = extra_mode_def(id)
	if d.is_empty():
		return ""
	var out: String = str(d.get("desc", ""))
	if id == "endless_tower":
		return out + "  Best floor: %d." % int(save.get("endless_best", 0))
	if id == "reverse":
		return out + "  Now: %s." % ("ON" if reverse_on() else "OFF")
	if not str(d.get("locked", "")).is_empty():
		return out + "  [" + str(d.get("locked", "")) + "]"
	var day: String = Time.get_date_string_from_system()
	if id == "daily_dungeon":
		if str(m4().get("dd_day", "")) == day:
			out += "  Cleared today."
	elif id == "red_gate":
		out += "  Today's red gate: %s." % str(d.get("gate_name", ""))
		if str(m4().get("red_day", "")) == day:
			out += "  Daily Trace claimed."
	elif id == "instant":
		var left: float = float(m4().get("instant_until", 0.0)) - Time.get_unix_time_from_system()
		if left > 0.0:
			out += "  Ready in %s." % fmt_time(left)
	elif id == "simulation" or id == "calamity":
		out += "  Best damage: %d." % int(round(extra_best(id)))
	elif id == "battle_trials" or id == "battle_chaos":
		out += "  Best score: %d." % int(round(extra_best(id)))
	elif id == "guild_boss":
		out += "  Best level: %d / 6." % int(round(extra_best(id)))
	elif id == "battle_time":
		if str(m4().get("speed_week", "")) == _ch_key("weekly") and float(m4().get("speed_sec", 0.0)) > 0.0:
			out += "  Best time this week: %.1fs." % float(m4().get("speed_sec", 0.0))
		else:
			out += "  No time set this week."
	elif id == "throne" or id == "edge":
		out += "  Clears: %d." % int(round(extra_best(id)))
	return out

func mode_row_btn(id: String) -> String:
	if id == "reverse":
		return "ON" if reverse_on() else "OFF"
	if not mode_available(id):
		return "LOCKED"
	if id == "daily_dungeon" and str(m4().get("dd_day", "")) == Time.get_date_string_from_system():
		return "REPLAY"
	return "START"

func mode_available(id: String) -> bool:
	if id == "reverse":
		return true
	var d: Dictionary = extra_mode_def(id)
	if d.is_empty():
		return false
	if not str(d.get("locked", "")).is_empty():
		return false
	if id == "instant":
		return float(m4().get("instant_until", 0.0)) <= Time.get_unix_time_from_system()
	return true

func extra_no_shadows() -> bool:
	if extra_mode == "battle_time":
		return (_week_index() % 3) == 0
	return false

func start_extra_mode(id: String) -> void:
	if state != "menu":
		return
	if id == "reverse":
		toggle_reverse()
		return
	if id == "endless_tower":
		save["endless"] = true
		boss_rush = false
		extra_mode = ""
		challenge_mode = ""
		challenge_mods = []
		start_gate(selected_gate)
		if ui != null:
			ui.toast("ENDLESS TOWER  -  BEST FLOOR %d" % int(save.get("endless_best", 0)), Color(0.72, 0.95, 1.0))
		return
	if not mode_available(id):
		if ui != null:
			ui.toast(str(extra_mode_def(id).get("locked", "NOT READY")), Color(1.0, 0.7, 0.45))
		return
	var d: Dictionary = extra_mode_def(id)
	if d.is_empty():
		return
	extra_mode = id
	challenge_mode = ""
	endless = false
	tower = false
	boss_rush = false
	challenge_mods = (d.get("mods", []) as Array).duplicate(true)
	start_gate(int(d.get("gate", 0)))
	if ui != null and state == "gate":
		ui.toast("%s  -  %s" % [str(d.get("name", id)), str(d.get("desc", ""))], Color(0.72, 0.95, 1.0))
	_dbg("[GATES] EXTRA_START %s gate=%d" % [id, int(d.get("gate", 0))])

func _extra_gate_setup(base: Dictionary) -> Dictionary:
	var id: String = extra_mode
	var d: Dictionary = extra_mode_def(id)
	var g: Dictionary = base.duplicate(true)
	if d.is_empty():
		return g
	g["name"] = str(d.get("name", g.get("name", "GATE")))
	g["boss"] = str(d.get("boss", g.get("boss", "Gate Boss")))
	g["boss_kind"] = str(d.get("boss_kind", g.get("boss_kind", "chief")))
	g["waves"] = (d.get("waves", []) as Array).duplicate(true)
	g["reward_gold"] = int(d.get("gold", g.get("reward_gold", 40)))
	g["reward_xp"] = int(d.get("xp", g.get("reward_xp", 50)))
	var gp: Variant = d.get("gate_patch", {})
	if typeof(gp) == TYPE_DICTIONARY:
		for k in (gp as Dictionary).keys():
			g[k] = (gp as Dictionary)[k]
	extra_t = 0.0
	extra_score = 0.0
	extra_stage = 0
	extra_done = false
	extra_hold = false
	extra_kills = 0
	extra_guild_lv = 1
	extra_choice = []
	extra_limit = float(d.get("limit", 0.0))
	extra_kind = str(d.get("kind", "waves"))
	extra_bleed_t = 0.0
	return g

func _extra_tick(delta: float) -> void:
	if extra_mode == "" or state != "gate" or player == null:
		return
	if extra_done:
		return
	if extra_kind == "speed" and boss_spawned and boss == null and not gate_cleared:
		return
	extra_t += delta
	if extra_mode == "red_gate":
		extra_bleed_t -= delta
		if extra_bleed_t <= 0.0:
			extra_bleed_t = 2.0
			if player.alive:
				var bd: float = player.max_hp * 0.012
				player.hp = max(1.0, player.hp - bd)
				if not test_mode:
					Fx.damage_number(world, player.global_position + Vector3(0, 1.9, 0), "-%d" % int(round(bd)), Color(1.0, 0.35, 0.3), false)
		return
	if extra_kind == "dps":
		if extra_t >= extra_limit:
			_extra_time_up()
		return
	if extra_kind == "survival" or extra_kind == "chaos":
		if extra_t >= extra_limit:
			_extra_time_up()
		return
	if extra_kind == "speed":
		if extra_t >= extra_limit:
			_extra_time_up()
		return
	if extra_kind == "guild":
		if boss_spawned and boss == null and not gate_cleared:
			var max_s: int = int(extra_mode_def(extra_mode).get("max_stage", 6))
			if extra_guild_lv < max_s:
				extra_guild_lv += 1
				arise_pending = false
				gate_boss_down = false
				arise_done_pending = false
				challenge_mods.append({"ehp": 1.4, "eatk": 1.22})
				_spawn_enemy("boss", Vector3(0, 0, -5.0), true)
				if ui != null:
					ui.banner("GUILD BOSS REVIVED  Lv %d" % extra_guild_lv, Color(1.0, 0.55, 0.4), 1.8)
				_dbg("[GATES] GUILD_REVIVE %d" % extra_guild_lv)

func extra_on_wave_cleared() -> void:
	if extra_mode == "" or state != "gate":
		return
	var k: String = extra_kind
	if k == "survival" or k == "chaos":
		if wave_idx >= wave_total():
			var cur: Array = gate["waves"]
			var nxt: int = cur.size() + 1
			var m: int = min(3 + int(nxt / 3), 8)
			var rr: int = min(1 + int(nxt / 5), 4)
			var b: int = min(1 + int(nxt / 7), 3)
			cur.append([m, rr, b])
		if k == "chaos" and wave_idx > 0 and (wave_idx % 4) == 0:
			extra_chaos_roll()
	elif k == "roguelike":
		if wave_idx < wave_total():
			extra_open_blessings()

func extra_chaos_roll() -> void:
	var pool: Array = CH_MODS.duplicate()
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(hash("chaos:%s:%d:%d" % [extra_mode, wave_idx, int(extra_t)]))
	challenge_mods = []
	for i in range(2):
		var k: int = rr.randi_range(0, pool.size() - 1)
		challenge_mods.append((pool[k] as Dictionary).duplicate(true))
		pool.remove_at(k)
	apply_player_stats(false)
	var names: Array = []
	for x in challenge_mods:
		names.append(str((x as Dictionary).get("name", "")))
	if ui != null:
		ui.toast("CHAOS RULE: " + ", ".join(names), Color(1.0, 0.6, 0.45))
	_dbg("[GATES] CHAOS_ROLL %s" % ", ".join(names))

func extra_open_blessings() -> void:
	if extra_hold:
		return
	extra_hold = true
	var pool: Array = Modes.BLESSINGS.duplicate()
	extra_choice = []
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(hash("bless:%s:%d" % [extra_mode, wave_idx]))
	for i in range(3):
		if pool.is_empty():
			break
		var k: int = rr.randi_range(0, pool.size() - 1)
		extra_choice.append((pool[k] as Dictionary).duplicate(true))
		pool.remove_at(k)
	if ui != null and ui.has_method("show_blessings"):
		ui.show_blessings(extra_choice)
	_dbg("[GATES] BLESSINGS %d" % extra_choice.size())

func pick_blessing(i: int) -> void:
	if extra_choice.is_empty() or i < 0 or i >= extra_choice.size():
		return
	var b: Dictionary = extra_choice[i]
	var mod: Variant = b.get("mod", {})
	if typeof(mod) == TYPE_DICTIONARY:
		challenge_mods.append((mod as Dictionary).duplicate(true))
	extra_choice = []
	extra_hold = false
	apply_player_stats(false)
	if player != null and player.alive:
		player.hp = min(player.max_hp, player.hp + player.max_hp * 0.15)
	if ui != null and ui.has_method("hide_blessings"):
		ui.hide_blessings()
		ui.toast("%s  -  %s" % [str(b.get("name", "")), str(b.get("desc", ""))], Color(0.72, 0.95, 1.0))
	_dbg("[GATES] BLESSING_PICK %s" % str(b.get("id", "")))

func _extra_show_result(txt: String) -> void:
	gate_cleared = true
	result_pending = true
	get_tree().paused = false
	set_joy(Vector2.ZERO)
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
	arise_pending = false
	gate_exit_on = false
	gate_exit_pressed = false
	_clear_gate_exit()
	apply_player_stats(false)
	SaveData.save_data(save)
	if ui != null:
		ui.show_result(txt)
	if audio != null:
		audio.play("clear", 1.0, 0.8)
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_dbg("[GATES] EXTRA_DONE %s score=%d" % [extra_mode, int(round(extra_score))])

func _extra_time_up() -> void:
	if extra_done:
		return
	extra_done = true
	var k: String = extra_kind
	if k == "dps":
		var id: String = extra_mode
		var dmg_total: float = extra_score
		var dps: float = dmg_total / max(extra_limit, 1.0)
		var rec: bool = extra_set_best(id, dmg_total)
		var wrec: bool = extra_week_best_put(id, dmg_total)
		var tx: String = "%d damage\n%d DPS\nBest: %d%s%s" % [int(round(dmg_total)), int(round(dps)), int(round(extra_best(id))), "\nNEW RECORD!" if rec else "", "\nNEW WEEKLY RECORD!" if wrec else ""]
		if rec:
			save["gold"] = int(save["gold"]) + 80
			save["total_gold_earned"] = int(save["total_gold_earned"]) + 80
			tx += "\n+80 gold"
		_extra_show_result(tx)
	elif k == "survival" or k == "chaos":
		var id2: String = extra_mode
		var sc: float = float(wave_idx) * 10.0 + float(extra_kills) * 2.0
		var rec2: bool = extra_set_best(id2, sc)
		extra_week_best_put(id2, sc)
		var g: int = int(round(sc * 2.0))
		var xp_v: int = int(round(sc * 1.6))
		save["gold"] = int(save["gold"]) + g
		save["total_gold_earned"] = int(save["total_gold_earned"]) + g
		add_xp(xp_v)
		bump_event("gate_clear")
		var tx2: String = "Score: %d\nWaves: %d   Kills: %d\n+%d gold  +%d EXP\nBest: %d%s" % [int(round(sc)), wave_idx, extra_kills, g, xp_v, int(round(extra_best(id2))), "\nNEW RECORD!" if rec2 else ""]
		_extra_show_result(tx2)
	elif k == "speed":
		var tx3: String = "TIME UP\nTime limit: %ds\nNo rewards." % int(extra_limit)
		_extra_show_result(tx3)
	else:
		_extra_show_result("TIME UP")

func _complete_extra(with_shadow: bool) -> void:
	if gate_cleared or state != "gate":
		return
	if extra_done:
		return
	extra_done = true
	var id: String = extra_mode
	var d: Dictionary = extra_mode_def(id)
	var k: String = extra_kind
	var dr: float = difficulty_reward_mult()
	if reverse_on():
		dr *= 1.5
	for m in challenge_mods:
		if (m as Dictionary).has("gold"):
			dr *= float((m as Dictionary)["gold"])
	var gold_gain: int = int(round(float(d.get("gold", 0)) * dr))
	var xp_gain: int = int(round(float(d.get("xp", 0)) * dr))
	var lines: Array = []
	var day: String = Time.get_date_string_from_system()
	var mm: Dictionary = m4()
	if id == "daily_dungeon":
		if str(mm.get("dd_day", "")) != day:
			mm["dd_day"] = day
			var db: Dictionary = d.get("bonus", {})
			save["traces"] = int(save.get("traces", 0)) + int(db.get("traces", 0))
			lines.append("DAILY BONUS: +%d Traces" % int(db.get("traces", 0)))
			bump_event("extra_daily")
	elif id == "red_gate":
		if str(mm.get("red_day", "")) != day:
			mm["red_day"] = day
			save["traces"] = int(save.get("traces", 0)) + 1
			lines.append("FIRST RED GATE TODAY: +1 Trace")
		extra_set_best(id, float(gold_gain))
	elif k == "guild":
		var lv: int = extra_guild_lv
		var rec: bool = extra_set_best(id, float(lv))
		gold_gain = int(round(float(150 + lv * 90) * dr))
		xp_gain = int(round(float(120 + lv * 80) * dr))
		lines.append("Guild boss levels cleared: %d" % lv)
		if rec:
			lines.append("NEW RECORD LEVEL %d" % lv)
	elif k == "roguelike":
		lines.append("Workshop of Brilliant Light cleared.")
	elif k == "speed":
		var t_sec: float = max(extra_t, 1.0)
		if str(mm.get("speed_week", "")) != _ch_key("weekly"):
			mm["speed_week"] = _ch_key("weekly")
			mm["speed_sec"] = 0.0
		var prev_t: float = float(mm.get("speed_sec", 0.0))
		var rec2: bool = prev_t <= 0.0 or t_sec < prev_t
		if rec2:
			mm["speed_sec"] = t_sec
		lines.append("Time: %.1fs   Best this week: %.1fs%s" % [t_sec, float(mm.get("speed_sec", t_sec)), "  NEW RECORD!" if rec2 else ""])
	elif id == "throne" or id == "edge":
		var ncl: int = int(round(extra_best(id))) + 1
		extra_set_best(id, float(ncl))
		lines.append("Endgame clears: %d" % ncl)
	var bonus: Dictionary = d.get("bonus", {})
	if id != "daily_dungeon" and id != "red_gate" and not bonus.is_empty():
		if int(bonus.get("shades", 0)) > 0:
			save["shades"] = int(save.get("shades", 0)) + int(bonus.get("shades", 0))
			lines.append("+%d Shades" % int(bonus.get("shades", 0)))
		if int(bonus.get("traces", 0)) > 0:
			save["traces"] = int(save.get("traces", 0)) + int(bonus.get("traces", 0))
			lines.append("+%d Traces" % int(bonus.get("traces", 0)))
		if int(bonus.get("abyssal", 0)) > 0:
			save["abyssal"] = int(save.get("abyssal", 0)) + int(bonus.get("abyssal", 0))
			lines.append("+%d Abyssal shards" % int(bonus.get("abyssal", 0)))
	if id == "instant":
		mm["instant_until"] = Time.get_unix_time_from_system() + 600.0
	var lvls: int = 0
	if gold_gain > 0:
		save["gold"] = int(save["gold"]) + gold_gain
		save["total_gold_earned"] = int(save["total_gold_earned"]) + gold_gain
		ensure_daily()
		set_event_value("gold", int(save["total_gold_earned"]))
		_quest_add("gold_day", gold_gain)
	if xp_gain > 0:
		lvls = add_xp(xp_gain)
	bump_event("gate_clear")
	bump_event("extra_clear")
	SaveData.save_data(save)
	SaveData.write_backup(save)
	_check_skill_unlocks(false)
	var txt: String = "%s CLEARED\n\n+%d gold\n+%d EXP" % [str(d.get("name", id)), gold_gain, xp_gain]
	if lvls > 0:
		txt += "\n%d level up(s)" % lvls
	for ln in lines:
		txt += "\n" + str(ln)
	if with_shadow:
		txt += "\nShadow extracted: %s" % last_boss_name
	apply_player_stats(false)
	SaveData.save_data(save)
	if ui != null:
		ui.show_result(txt)
	if audio != null:
		audio.play("clear", 1.0, 0.85)
	Engine.time_scale = 1.0
	base_time_scale = 1.0
	_dbg("[GATES] EXTRA_DONE %s gold=%d xp=%d" % [id, gold_gain, xp_gain])

func _extra_fail() -> void:
	if extra_mode == "":
		return
	if extra_done:
		return
	extra_done = true
	if extra_kind == "guild":
		extra_set_best(extra_mode, float(max(1, extra_guild_lv - 1)))
	_dbg("[GATES] EXTRA_FAIL %s t=%.1f score=%d" % [extra_mode, extra_t, int(round(extra_score))])

func _extra_reset() -> void:
	extra_mode = ""
	extra_kind = ""
	extra_t = 0.0
	extra_score = 0.0
	extra_stage = 0
	extra_limit = 0.0
	extra_hold = false
	extra_done = false
	extra_kills = 0
	extra_guild_lv = 1
	extra_choice = []
	if ui != null and ui.has_method("hide_blessings"):
		ui.hide_blessings()

func _extra_finisher_fx(pos_v: Vector3, st: String) -> void:
	var col: Color = Color(0.62, 0.88, 1.0)
	if st == "shadow_parade":
		col = Color(0.58, 0.42, 1.0)
		for i in range(6):
			var ang: float = float(i) / 6.0 * TAU
			Fx.pillar_burst(world, pos_v + Vector3(cos(ang) * 2.4, 0, sin(ang) * 2.4), col, 1.4, 7.0, 0.7)
	elif st == "monarch_verdict":
		col = Color(1.0, 0.82, 0.35)
		Fx.pillar_burst(world, pos_v, col, 3.4, 14.0, 1.1)
		Fx.ring_pulse(world, pos_v, col, 11.0, 0.85)
	elif st == "dragon_fall":
		col = Color(1.0, 0.45, 0.2)
		for i in range(4):
			Fx.ring_pulse(world, pos_v + Vector3(float(i) * 0.6 - 0.9, 0.3, float(i) * 0.4 - 0.6), col, 6.5 - float(i) * 0.8, 0.6 + float(i) * 0.12)
	elif st == "frost_shatter":
		col = Color(0.55, 0.85, 1.0)
		Fx.ground_crack(world, pos_v, col, 5.6, 0.75)
		Fx.ring_pulse(world, pos_v, col, 9.5, 0.8)
	else:
		Fx.ring_pulse(world, pos_v, col, 6.5, 0.5)
	if ui != null:
		ui.toast(Modes.finisher_label(st), col)

func ng_plus_mods() -> Array:
	var out: Array = []
	var n: int = ng_plus()
	if n <= 0:
		return out
	out.append("enemies +%d%% HP" % int(round((ng_plus_hp_mult() - 1.0) * 100.0)))
	out.append("+%d%% attack" % int(round((ng_plus_atk_mult() - 1.0) * 100.0)))
	out.append("rewards +%d%%" % int(round((ng_plus_reward_mult() - 1.0) * 100.0)))
	out.append("+%d stat points per clear" % n)
	out.append("gear carried over")
	return out

# ---------------- 4.0 Part 3: QUEST BOARD ----------------

func board_day_key() -> String:
	return "d" + Time.get_date_string_from_system()

func board_week_key2() -> String:
	return "w%d" % _week_index()

func board_ensure() -> void:
	var m: Dictionary = m4()
	var changed: bool = false
	if typeof(m.get("board")) != TYPE_DICTIONARY:
		m["board"] = {}
		changed = true
	var b: Dictionary = m["board"]
	if str(b.get("day_key", "")) != board_day_key():
		var rr: RandomNumberGenerator = extra_rng("bd:" + board_day_key())
		var pool: Array = Modes.BOARD_DAILY.duplicate()
		var picks: Array = []
		for i in range(3):
			var k: int = rr.randi_range(0, pool.size() - 1)
			var it: Dictionary = (pool[k] as Dictionary).duplicate(true)
			it["prog"] = 0
			it["claimed"] = false
			picks.append(it)
			pool.remove_at(k)
		b["day_key"] = board_day_key()
		b["daily"] = picks
		changed = true
	if str(b.get("week_key", "")) != board_week_key2():
		var rr2: RandomNumberGenerator = extra_rng("bw:" + board_week_key2())
		var pool2: Array = Modes.BOARD_WEEKLY.duplicate()
		var picks2: Array = []
		for i in range(3):
			var k2: int = rr2.randi_range(0, pool2.size() - 1)
			var it2: Dictionary = (pool2[k2] as Dictionary).duplicate(true)
			it2["prog"] = 0
			it2["claimed"] = false
			picks2.append(it2)
			pool2.remove_at(k2)
		b["week_key"] = board_week_key2()
		b["weekly"] = picks2
		changed = true
	if changed:
		SaveData.save_data(save)

func board_rows_data() -> Array:
	board_ensure()
	var b: Dictionary = m4()["board"]
	var out: Array = []
	for grp in ["daily", "weekly"]:
		var arr: Array = b.get(grp, [])
		for i in range(arr.size()):
			var it: Dictionary = arr[i]
			var need: int = int(it.get("need", 1))
			var prog: int = int(it.get("prog", 0))
			out.append({
				"group": grp,
				"idx": i,
				"title": ("DAILY: " if grp == "daily" else "WEEKLY: ") + str(it.get("text", "")),
				"prog": prog,
				"need": need,
				"done": prog >= need,
				"claimed": bool(it.get("claimed", false)),
				"reward": "+%d gold  +%d EXP" % [int(it.get("gold", 0)), int(it.get("xp", 0))]
			})
	return out

func _board_add(ev: String, amount: int) -> void:
	if amount <= 0 or ev == "combo_best":
		return
	board_ensure()
	var b: Dictionary = m4()["board"]
	for grp in ["daily", "weekly"]:
		var arr: Array = b.get(grp, [])
		for it in arr:
			var d: Dictionary = it
			if bool(d.get("claimed", false)):
				continue
			if str(d.get("ev", "")) != ev:
				continue
			var need: int = int(d.get("need", 1))
			var cur: int = int(d.get("prog", 0))
			if cur >= need:
				continue
			cur = min(need, cur + amount)
			d["prog"] = cur
			if cur >= need:
				if ui != null:
					ui.toast("BOARD: %s DONE" % str(d.get("text", "")), Color(1.0, 0.86, 0.45))
				_dbg("[GATES] BOARD_DONE %s" % str(d.get("id", "")))

func board_claim(group: String, idx: int) -> bool:
	board_ensure()
	var b: Dictionary = m4()["board"]
	var arr: Array = b.get(group, [])
	if idx < 0 or idx >= arr.size():
		return false
	var it: Dictionary = arr[idx]
	if bool(it.get("claimed", false)):
		return false
	if int(it.get("prog", 0)) < int(it.get("need", 1)):
		return false
	it["claimed"] = true
	var g: int = int(it.get("gold", 0))
	var x: int = int(it.get("xp", 0))
	save["gold"] = int(save["gold"]) + g
	save["total_gold_earned"] = int(save["total_gold_earned"]) + g
	add_xp(x)
	SaveData.save_data(save)
	if ui != null:
		ui.toast("BOARD REWARD: +%d gold  +%d EXP" % [g, x], Color(1.0, 0.86, 0.45))
		ui.refresh_panels()
	_dbg("[GATES] BOARD_CLAIM %s %d" % [group, idx])
	return true

# ---------------- 4.0 Part 3: HUNTER ARCHIVE ----------------

func archive_is_read(id: String) -> bool:
	var m: Dictionary = m4()
	if typeof(m.get("archive")) != TYPE_DICTIONARY:
		return false
	return bool((m["archive"] as Dictionary).get(id, false))

func archive_count() -> int:
	var m: Dictionary = m4()
	if typeof(m.get("archive")) != TYPE_DICTIONARY:
		return 0
	return (m["archive"] as Dictionary).size()

func archive_read(id: String) -> bool:
	var m: Dictionary = m4()
	if typeof(m.get("archive")) != TYPE_DICTIONARY:
		m["archive"] = {}
	var a: Dictionary = m["archive"]
	if bool(a.get(id, false)):
		return false
	a[id] = true
	for x in Modes.ARCHIVE:
		var d: Dictionary = x
		if str(d.get("id", "")) == id:
			var g: int = int(d.get("gold", 0))
			var xp_v: int = int(d.get("xp", 0))
			save["gold"] = int(save["gold"]) + g
			save["total_gold_earned"] = int(save["total_gold_earned"]) + g
			add_xp(xp_v)
			break
	SaveData.save_data(save)
	_dbg("[GATES] ARCHIVE_READ %s" % id)
	return true

func _dbg(line: String) -> void:
	if OS.is_debug_build():
		print(line)
