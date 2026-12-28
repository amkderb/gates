extends RefCounted

# 4.0 Part 3: extra modes, side gates, endgame tiers, quest board, hunter archive.
# Original data only (no copied assets).

const MODES: Array = [
	{"id": "daily_dungeon", "name": "DAILY DUNGEON", "kind": "waves", "desc": "Today's rotating elemental dungeon. First clear each day pays bonus Traces."},
	{"id": "instant", "name": "INSTANT DUNGEON", "kind": "waves", "desc": "One short run, quick loot. Ready again after 10 minutes."},
	{"id": "red_gate", "name": "RED GATE", "kind": "waves", "desc": "The air drains your health every 2 seconds. Rewards x2.5 and a daily Trace."},
	{"id": "unstable", "name": "UNSTABLE DUNGEON", "kind": "waves", "desc": "Three random modifiers roll every hour. Rewards x1.6."},
	{"id": "mind_rift", "name": "MIND RIFT", "kind": "waves", "desc": "A rift of wraiths and casters. Pays Shades."},
	{"id": "simulation", "name": "SIMULATION GATE", "kind": "dps", "desc": "20 second damage test against a construct. Best damage is recorded."},
	{"id": "calamity", "name": "POWER OF CALAMITY", "kind": "dps", "desc": "Weekly elemental rotation. 20 second damage test; match the weakness for WEAK hits."},
	{"id": "battle_time", "name": "BATTLEFIELD OF TIME", "kind": "speed", "desc": "Weekly boss and weekly rule. Kill it as fast as you can."},
	{"id": "battle_trials", "name": "BATTLEFIELD OF TRIALS", "kind": "survival", "desc": "60 seconds of waves. Score is waves cleared and kills."},
	{"id": "battle_chaos", "name": "BATTLEFIELD OF CHAOS", "kind": "chaos", "desc": "75 seconds of waves; modifiers reshuffle every 4 waves."},
	{"id": "workshop", "name": "WORKSHOP OF BRILLIANT LIGHT", "kind": "roguelike", "desc": "Roguelike raid: 5 fights, pick a blessing or curse between each, then the Monarch."},
	{"id": "guild_boss", "name": "GUILD BOSS", "kind": "guild", "desc": "The boss revives stronger each time you kill it. Best level is recorded."},
	{"id": "rematch", "name": "BOSS REMATCH", "kind": "waves", "desc": "A boss you already beat, back again with a special condition."},
	{"id": "encore", "name": "ENCORE MISSION", "kind": "waves", "desc": "Replay a cleared gate at boosted strength for bonus gold and EXP."},
	{"id": "endless_tower", "name": "ENDLESS TOWER", "kind": "endless", "desc": "Endless floors with no ceiling. Best floor is recorded. Turns ENDLESS on."},
	{"id": "reverse", "name": "REVERSE MODE", "kind": "toggle", "desc": "Movement controls are flipped and every gate pays +50% gold and EXP. Tap to toggle."}
]

const DAILY_GATES: Array = [1, 2, 3, 4, 5]

const SIDE_GATES: Array = [
	{"id": "side0", "name": "SEALED VAULT", "gate": 3, "boss": "Vault Warden", "boss_kind": "warden",
		"waves": [[3, 2], [4, 2], [4, 3, 1]], "gold": 150, "xp": 180, "bonus": {"shades": 10},
		"desc": "B-rank side dungeon. Tight waves, one vault boss, pays Shades.", "need_rank": 1},
	{"id": "side1", "name": "WHISPERING MINES", "gate": 4, "boss": "Mine Colossus", "boss_kind": "colossus",
		"waves": [[4, 2], [4, 2, 1], [5, 3, 1]], "gold": 210, "xp": 260, "bonus": {"traces": 1},
		"desc": "A-rank side dungeon packed with brutes and casters. Pays a Trace.", "need_rank": 2},
	{"id": "side2", "name": "BLOOD ALTAR", "gate": 5, "boss": "Altar Monarch", "boss_kind": "monarch",
		"waves": [[4, 2, 1], [4, 3, 1], [5, 3, 2]], "gold": 300, "xp": 380, "bonus": {"abyssal": 1},
		"desc": "S-rank side dungeon. Fast and brutal, pays an Abyssal shard.", "need_rank": 4},
	{"id": "side3", "name": "FROZEN THRONE", "gate": 8, "boss": "Winter's Tyrant", "boss_kind": "tyrant",
		"waves": [[5, 2, 1], [5, 3, 1], [5, 4, 2]], "gold": 420, "xp": 560, "bonus": {"traces": 2, "abyssal": 1},
		"desc": "SS-rank side dungeon on the frozen throne. Pays Traces and an Abyssal shard.", "need_rank": 6}
]

const ENDGAME: Array = [
	{"id": "throne", "name": "THRONE OF DESTRUCTION", "gate": 12, "boss": "The Dragon Emperor", "boss_kind": "absolute",
		"waves": [[5, 3, 2], [5, 4, 2], [5, 4, 2, 1], [6, 4, 2, 2]], "gold": 2000, "xp": 3000,
		"bonus": {"abyssal": 5, "traces": 5}, "mods": [{"ehp": 1.5, "eatk": 1.4}], "need_rank": 8,
		"desc": "Endgame tier: the Dragon Emperor's throne."},
	{"id": "edge", "name": "EDGE OF ILLUSION AND DREAMS", "gate": 12, "boss": "The Absolute Being", "boss_kind": "absolute",
		"waves": [[6, 4, 2, 1], [6, 5, 2, 1], [6, 5, 3, 2]], "gold": 3200, "xp": 4800,
		"bonus": {"abyssal": 8, "traces": 8}, "mods": [{"ehp": 2.0, "eatk": 1.6}], "need_rank": 9,
		"desc": "Endgame tier: the edge where illusion and dreams end."}
]

const BLESSINGS: Array = [
	{"id": "b_atk", "name": "BLESSING: CRIMSON EDGE", "desc": "+25% damage", "mod": {"patk": 1.25}},
	{"id": "b_atk2", "name": "BLESSING: MONARCH'S CRUELTY", "desc": "+40% damage", "mod": {"patk": 1.4}},
	{"id": "b_hp", "name": "BLESSING: IRON VOW", "desc": "+25% max health", "mod": {"php": 1.25}},
	{"id": "b_aegis", "name": "BLESSING: AEGIS", "desc": "Enemies hit 20% weaker", "mod": {"eatk": 0.8}},
	{"id": "b_swift", "name": "BLESSING: WIND STEP", "desc": "Skill costs 25% lower", "mod": {"cd": 0.75}},
	{"id": "b_wealth", "name": "BLESSING: GILDED PATH", "desc": "Rewards +60%", "mod": {"gold": 1.6}},
	{"id": "b_curse_power", "name": "CURSE: BLOOD PRICE", "desc": "+50% damage, -15% health", "mod": {"patk": 1.5, "php": 0.85}},
	{"id": "b_curse_haste", "name": "CURSE: SHORTENED FATE", "desc": "Skill costs 35% lower, enemies +15% health", "mod": {"cd": 0.65, "ehp": 1.15}}
]

const BOARD_DAILY: Array = [
	{"id": "bd_kills", "ev": "kills", "need": 25, "text": "Defeat 25 enemies", "gold": 120, "xp": 80},
	{"id": "bd_crit", "ev": "crit", "need": 10, "text": "Land 10 critical hits", "gold": 100, "xp": 70},
	{"id": "bd_skill", "ev": "skill_use", "need": 8, "text": "Use 8 skills", "gold": 110, "xp": 80},
	{"id": "bd_dodge", "ev": "dodge", "need": 6, "text": "Dodge 6 attacks", "gold": 90, "xp": 60},
	{"id": "bd_clear", "ev": "gate_clear", "need": 1, "text": "Clear a gate", "gold": 150, "xp": 100},
	{"id": "bd_elite", "ev": "elite_kill", "need": 2, "text": "Defeat 2 elite enemies", "gold": 130, "xp": 90}
]

const BOARD_WEEKLY: Array = [
	{"id": "bw_kills", "ev": "kills", "need": 150, "text": "Defeat 150 enemies", "gold": 700, "xp": 450},
	{"id": "bw_clear", "ev": "gate_clear", "need": 5, "text": "Clear 5 gates", "gold": 600, "xp": 400},
	{"id": "bw_boss", "ev": "boss_kill", "need": 3, "text": "Defeat 3 bosses", "gold": 800, "xp": 500},
	{"id": "bw_crit", "ev": "crit", "need": 60, "text": "Land 60 critical hits", "gold": 650, "xp": 420},
	{"id": "bw_arise", "ev": "arise", "need": 2, "text": "Arise 2 shadows", "gold": 500, "xp": 350},
	{"id": "bw_skill", "ev": "skill_use", "need": 40, "text": "Use 40 skills", "gold": 550, "xp": 380}
]

const ARCHIVE: Array = [
	{"id": "ar_igris", "who": "IGRIS", "title": "THE FIRST SHADOW", "gold": 80, "xp": 60,
		"text": "Blood-Red Commander Igris guarded an empty throne at the end of the Job Change Quest. When he fell, the System gave Jinwoo three tries to pull his shadow out. Two failed. The third rose as Igris, Lv.7, Knight rank - the first shadow Jinwoo ever named, and the one who kneels to no one else."},
	{"id": "ar_beru", "who": "BERU", "title": "THE ANT KING", "gold": 90, "xp": 70,
		"text": "The Ant King of Jeju Island killed S-ranks from Japan and Korea before Jinwoo reached the island. After it fell it rose as Beru, and the first thing it called him was 'my king'. He is the one shadow who talks back, and he does it constantly."},
	{"id": "ar_chae", "who": "CHA HAE-IN", "title": "THE SWORDSWOMAN", "gold": 90, "xp": 70,
		"text": "Cha Hae-In is an S-rank hunter and the vice-master of the Hunters Guild. She can smell mana, and when she met the porter Sung Jinwoo she noticed what nobody else did: he had no smell at all. She joins the Ahjin Guild after beating Igris in the yard and losing to Beru five moves later."},
	{"id": "ar_jinah", "who": "SUNG JINAH", "title": "HIS SISTER", "gold": 70, "xp": 50,
		"text": "Sung Jinah is Jinwoo's little sister. She keeps the apartment running while their mother sleeps in a hospital bed and her brother walks into gates. In the new timeline she is in high school with Jinwoo in her class, and she never learns there was a war."},
	{"id": "ar_jinho", "who": "YOO JINHO", "title": "THE LITTLE BROTHER", "gold": 80, "xp": 60,
		"text": "Yoo Jinho is the heir of a rich family who hired an E-rank hunter named Sung Jinwoo and never left his side. He is vice-master of the Ahjin Guild, calls Jinwoo hyung, and shows up to every gate with clean armour and a straight face."},
	{"id": "ar_thomas", "who": "THOMAS ANDRE", "title": "THE GOLIATH", "gold": 110, "xp": 90,
		"text": "Thomas Andre is one of the five National Level hunters and master of the Scavenger Guild in the United States. He fights with his hands and grins while he does it. In the final battle he crushes the dragon Tarnak's skull with both hands."},
	{"id": "ar_kaisel", "who": "KAISEL", "title": "THE SHADOW WYVERN", "gold": 80, "xp": 60,
		"text": "Kaisel is the shadow of Kaisellin, the red wyvern that guarded the Demon Castle's upper floors. When the army marches, Kaisel carries the Shadow Monarch above the battlefield while the shadows run underneath."},
	{"id": "ar_gunhee", "who": "GO GUNHEE", "title": "THE CHAIRMAN", "gold": 100, "xp": 80,
		"text": "Go Gunhee is the chairman of the Korean Hunters Association. He backed Jinwoo through the Association when nobody else would, and died in his office in the Association building when the Frost Monarch Sillad came for him."}
]

static func finisher_style(kind_s: String) -> String:
	var k: String = kind_s
	if k == "monarch" or k == "emperor" or k == "absolute":
		return "monarch_verdict"
	if k == "tyrant" or k == "seraph" or k == "cardinal":
		return "frost_shatter"
	if k == "wyvern" or k == "colossus" or k == "stone_colossus" or k == "behemoth":
		return "dragon_fall"
	return "shadow_parade"

static func finisher_label(st: String) -> String:
	if st == "monarch_verdict":
		return "FINISHER: MONARCH'S VERDICT"
	if st == "frost_shatter":
		return "FINISHER: FROST SHATTER"
	if st == "dragon_fall":
		return "FINISHER: DRAGONFALL"
	return "FINISHER: SHADOW PARADE"

static func all_side() -> Array:
	return SIDE_GATES + ENDGAME
