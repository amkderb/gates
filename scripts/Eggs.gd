extends RefCounted

# Hidden eggs (list below; count is computed from the table). Each egg: id, name, hint, ev (event), n (count threshold).
# Found eggs are stored in the save file by id; hints never reveal the full trigger.

static func build() -> Array:
	var out: Array = []
	var groups: Array = [
		["tap_title", [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 20, 25, 30, 35, 40, 50, 60, 75, 100], "Title", "The gate title likes being pressed. {n} times, they say."],
		["tap_rank", [1, 2, 3, 5, 8, 10, 15, 20, 30, 50], "Rank", "That rank stamp can take a beating. {n} knocks."],
		["tap_credits", [1, 2, 3, 5, 8, 10, 15, 20, 30, 50], "Credits", "Credit where it is due, and then {n} more."],
		["tap_portal", [1, 2, 3, 5, 8, 12, 20, 30], "Portal", "Knock on the portal in the hub {n} times."],
		["tap_egg_counter", [1, 2, 3, 4, 5, 6, 8, 10, 15, 20], "Egg Counter", "The egg counter keeps score. Poke it {n} times."],
		["attack", [5, 10, 20, 30, 50, 75, 100, 150, 200, 300, 500, 750], "Blade", "Swing your blade {n} times."],
		["kills", [1, 3, 5, 10, 20, 30, 50, 75, 100, 150, 200, 300], "Hunter", "Bring down {n} enemies."],
		["dodge", [1, 3, 5, 10, 20, 30, 50, 100], "Shade", "Dodge {n} times."],
		["crit", [1, 5, 10, 25, 50, 100], "Critical", "Land {n} critical hits."],
		["arise", [1, 2, 3, 5, 8, 12], "Arise", "Extract {n} shadows from fallen bosses."],
		["boss_kill", [1, 2, 3, 5, 8, 12], "Gatebreaker", "Fell {n} gate bosses."],
		["level_up", [2, 3, 4, 5, 7, 10], "Ascension", "Reach hunter level {n}."],
		["gate_clear", [1, 2, 3, 5, 8, 12], "Clear", "Clear {n} gates."],
		["gold", [100, 300, 600, 1000], "Treasure", "Earn {n} gold in total."],
		["skill_ruler", [1, 5, 15], "Ruler", "Use Ruler's Hand {n} times."],
		["skill_stealth", [1, 5, 15], "Veil", "Use Stealth {n} times."],
		["skill_dash", [1, 5, 15], "Blink", "Use Dash {n} times."],
		["skill_bloodlust", [1, 5, 15], "Fury", "Use Bloodlust {n} times."],
		["skill_rush", [1, 5, 15], "Volley", "Use Dagger Rush {n} times."],
		["skill_domain", [1, 5, 15], "Monarch", "Use Monarch's Domain {n} times."],
		["settings_open", [1, 5, 15], "Settings", "Open Settings {n} times."],
		["stat_point", [1, 5, 10], "Growth", "Spend {n} stat points."],
		["shadow_kill", [1, 5, 20], "Soldier", "Let a shadow soldier land {n} kills."],
		["sell_gear", [1, 5], "Merchant", "Sell {n} pieces of gear."],
		["upgrade_shadow", [1, 5], "Commander", "Upgrade shadows {n} times."],
		["temp_arise", [1, 3, 6, 10, 20, 35], "Risen", "Raise {n} temporary shadows mid-gate."],
		["pause_open", [1, 5, 15], "Breath", "Pause the gate {n} times."],
		["camera_toggle", [1, 4, 10], "Eyes", "Switch camera view {n} times."],
		["graphics_change", [1, 3, 6], "Tuner", "Change graphics settings {n} times."],
		["quality_low", [1, 3], "Low Power", "Run the LOW quality preset {n} times."],
		["skill_use", [1, 10, 30, 60], "Channeler", "Use active skills {n} times."],
		["upgrade_skill", [1, 3, 6], "Adapt", "Upgrade a skill {n} times."],
		["squad_upgrade", [1, 3], "Legion", "Grow your squad command {n} times."],
		["daily_claim", [1, 3, 7], "Routine", "Claim the daily reward {n} times."],
		["rank_up", [1, 2, 3, 4], "Ascendant", "Rank up {n} times."],
		["combo_best", [5, 10, 20, 35, 50], "Unbroken", "Reach a {n}-hit combo."],
		["gear_equip", [1, 5, 10], "Loadout", "Equip {n} pieces of gear."],
		["sell_gear", [10, 25], "Pawnbroker", "Sell {n} pieces of gear."],
		["fp_toggle", [1, 5], "Eyes Forward", "Switch the first-person view {n} times."],
		["volume_change", [1, 5], "Conductor", "Change the volume {n} times."],
		["shadow_toggle", [1, 5], "Muster", "Swap a shadow in or out {n} times."],
		["achievement", [1, 5, 10, 15], "Trophy", "Unlock {n} achievements."],
		["boss_nova", [1, 5], "Nova", "See a boss frost nova {n} times."],
		["difficulty_change", [1, 3, 6], "Trial", "Change the difficulty {n} times."],
		["endless_floor", [1, 2, 4, 6, 10], "Descent", "Reach endless floor {n}."],
		["endless_run", [1, 3, 5], "Threshold", "Finish {n} endless runs."],
		["boss_intro", [1, 5, 15], "Curtain", "Watch {n} boss entrances."],
		["tutorial_step", [1, 4], "Student", "Learn {n} steps of the System's first lesson."],
		["save_backup", [1, 3], "Archive", "Back up your save {n} times."],
		["panel_skills", [1, 5], "Codex", "Open the skill ledger {n} times."],
		["panel_quests", [1, 5], "Ledger", "Open the quest board {n} times."],
		["boss_enrage", [1, 3, 6], "Fury", "Push a boss into its second phase {n} times."],
		["boss_adds", [1, 3, 6], "Herald", "Watch a boss call its servants {n} times."],
		["boss_charge", [1, 3, 6], "Stampede", "Survive {n} boss charges."],
		["combo_finish", [10, 30, 60], "Finisher", "Land {n} third-strike finishers."],
		["panel_character", [1, 5], "Status", "Open the hunter status window {n} times."],
		["panel_gear", [1, 5], "Armory", "Open the gear window {n} times."],
		["panel_shadows", [1, 5], "Cohort", "Open the shadow squad window {n} times."],
		["panel_achievements", [1, 5], "Laurels", "Open the achievements window {n} times."],
		["set_bonus", [1, 3], "Sigil", "Complete a matching 3-piece gear set {n} times."],
		["boss_rush_clear", [1, 3, 6], "Rush", "Clear a gate in Boss Rush {n} times."],
		["curse", [1, 4, 10], "Oath", "Face {n} endless curses."],
		["skill_command", [1, 5, 15], "Monarch's Word", "Command your shadow squad {n} times."],
		["shadow_leap", [1, 5, 15], "Pounce", "Watch a shadow leap at an enemy {n} times."],
		["panel_codex", [1, 5], "Chronicle", "Open the codex {n} times."],
		["panel_options", [1, 5], "Tuner II", "Open the options panel {n} times."],
		["ng_clear", [1, 3, 6], "Trial", "Clear a gate in New Game+ {n} times."],
		["ending", [1], "Monarch", "Reach the ending of the System's story."],
		["ult_use", [1, 3, 6, 10, 15, 20], "Wrath", "Unleash Monarch's Wrath {n} times."],
		["forge", [1, 3, 6, 10, 15], "Smith", "Forge gear {n} times."],
		["trial_enter", [1, 3, 6], "Gatecaller", "Step into the Monarch's Trial {n} times."],
		["trial_clear", [1, 3, 6], "Trialborn", "Clear the Monarch's Trial {n} times."],
		["brute_kill", [1, 5, 15], "Giant Slayer", "Defeat {n} gate brutes."],
		["caster_kill", [1, 5, 15], "Silencer", "Defeat {n} gate casters."],
		["boss_trial", [1, 3, 6], "First Throne", "Fell the First Monarch {n} times."]
	]
	var id: int = 0
	for g in groups:
		var ev: String = str(g[0])
		var thresholds: Array = g[1]
		var tag: String = str(g[2])
		var hint_tpl: String = str(g[3])
		var idx: int = 0
		for n in thresholds:
			idx += 1
			var e: Dictionary = {
				"id": id,
				"ev": ev,
				"n": int(n),
				"name": "%s %d" % [tag, idx],
				"hint": hint_tpl.replace("{n}", str(n))
			}
			out.append(e)
			id += 1
	return out
