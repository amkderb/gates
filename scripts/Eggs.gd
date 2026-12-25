extends RefCounted

# Hidden eggs (list below; count is computed from the table). Each egg: id, name, hint, ev (event), n (count threshold).
# Found eggs are stored in the save file by id; hints never reveal the full trigger.

static func build() -> Array:
	var out: Array = []
	var groups: Array = [
		["tap_title", [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 20, 25, 30, 35, 40, 50, 60, 75, 100], "Title", "The gate title likes being pressed. {n} times, they say.", "العنوان", "عنوان البوابة يحب اللمس. {n} مرة، كما يقولون."],
		["tap_rank", [1, 2, 3, 5, 8, 10, 15, 20, 30, 50], "Rank", "That rank stamp can take a beating. {n} knocks.", "الرتبة", "ختم الرتبة يتحمل الضرب. {n} طرقات."],
		["tap_credits", [1, 2, 3, 5, 8, 10, 15, 20, 30, 50], "Credits", "Credit where it is due, and then {n} more.", "الفريق", "الفضل لأهله، ثم {n} مرة أخرى."],
		["tap_portal", [1, 2, 3, 5, 8, 12, 20, 30], "Portal", "Knock on the portal in the hub {n} times.", "البوابة", "اطرق البوابة في القاعدة {n} مرة."],
		["tap_egg_counter", [1, 2, 3, 4, 5, 6, 8, 10, 15, 20], "Egg Counter", "The egg counter keeps score. Poke it {n} times.", "عداد البيض", "عداد البيض يحفظ النتيجة. انقره {n} مرة."],
		["attack", [5, 10, 20, 30, 50, 75, 100, 150, 200, 300, 500, 750], "Blade", "Swing your blade {n} times.", "النصل", "اضرب بنصلك {n} مرة."],
		["kills", [1, 3, 5, 10, 20, 30, 50, 75, 100, 150, 200, 300], "Hunter", "Bring down {n} enemies.", "الصياد", "أسقط {n} عدواً."],
		["dodge", [1, 3, 5, 10, 20, 30, 50, 100], "Shade", "Dodge {n} times.", "الظل", "راوغ {n} مرة."],
		["crit", [1, 5, 10, 25, 50, 100], "Critical", "Land {n} critical hits.", "الحاسم", "اضرب {n} ضربة حاسمة."],
		["arise", [1, 2, 3, 5, 8, 12], "Arise", "Extract {n} shadows from fallen bosses.", "انهض", "استخرج {n} ظلاً من زعماء سقطوا."],
		["boss_kill", [1, 2, 3, 5, 8, 12], "Gatebreaker", "Fell {n} gate bosses.", "كاسر البوابات", "أسقط {n} من زعماء البوابات."],
		["level_up", [2, 3, 4, 5, 7, 10], "Ascension", "Reach hunter level {n}.", "الصعود", "اوصل مستوى الصياد {n}."],
		["gate_clear", [1, 2, 3, 5, 8, 12], "Clear", "Clear {n} gates.", "التنظيف", "نظّف {n} بوابة."],
		["gold", [100, 300, 600, 1000], "Treasure", "Earn {n} gold in total.", "الكنز", "اكسب {n} ذهب إجمالاً."],
		["skill_ruler", [1, 5, 15], "Ruler", "Use Ruler's Hand {n} times.", "الحاكم", "استخدم يد الحاكم {n} مرة."],
		["skill_stealth", [1, 5, 15], "Veil", "Use Stealth {n} times.", "الحجاب", "استخدم الاختفاء {n} مرة."],
		["skill_dash", [1, 5, 15], "Blink", "Use Dash {n} times.", "الوميض", "استخدم الاندفاع {n} مرة."],
		["skill_bloodlust", [1, 5, 15], "Fury", "Use Bloodlust {n} times.", "الغضب", "استخدم شهوة الدم {n} مرة."],
		["skill_rush", [1, 5, 15], "Volley", "Use Dagger Rush {n} times.", "الوابل", "استخدم وابل الخناجر {n} مرة."],
		["skill_domain", [1, 5, 15], "Monarch", "Use Monarch's Domain {n} times.", "الملك", "استخدم سيادة الملك {n} مرة."],
		["settings_open", [1, 5, 15], "Settings", "Open Settings {n} times.", "الإعدادات", "افتح الإعدادات {n} مرة."],
		["stat_point", [1, 5, 10], "Growth", "Spend {n} stat points.", "النمو", "اصرف {n} نقطة قوة."],
		["shadow_kill", [1, 5, 20], "Soldier", "Let a shadow soldier land {n} kills.", "الجندي", "دع جندي ظل يحقق {n} قتلة."],
		["sell_gear", [1, 5], "Merchant", "Sell {n} pieces of gear.", "التاجر", "بِع {n} قطعة عتاد."],
		["upgrade_shadow", [1, 5], "Commander", "Upgrade shadows {n} times.", "القائد", "رقِّ الظلال {n} مرة."],
		["temp_arise", [1, 3, 6, 10, 20, 35], "Risen", "Raise {n} temporary shadows mid-gate.", "المنهوض", "أقم {n} ظلاً مؤقتاً داخل البوابة."],
		["pause_open", [1, 5, 15], "Breath", "Pause the gate {n} times.", "النَفَس", "أوقف البوابة مؤقتاً {n} مرة."],
		["camera_toggle", [1, 4, 10], "Eyes", "Switch camera view {n} times.", "العيون", "بدّل زاوية الكاميرا {n} مرة."],
		["graphics_change", [1, 3, 6], "Tuner", "Change graphics settings {n} times.", "الموالف", "غيّر إعدادات الرسوميات {n} مرة."],
		["quality_low", [1, 3], "Low Power", "Run the LOW quality preset {n} times.", "طاقة منخفضة", "شغّل الجودة المنخفضة {n} مرة."],
		["skill_use", [1, 10, 30, 60], "Channeler", "Use active skills {n} times.", "المجسّد", "استخدم المهارات النشطة {n} مرة."],
		["upgrade_skill", [1, 3, 6], "Adapt", "Upgrade a skill {n} times.", "التكيف", "طوّر مهارة {n} مرة."],
		["squad_upgrade", [1, 3], "Legion", "Grow your squad command {n} times.", "الفيلق", "ارفع قيادة فرقتك {n} مرة."],
		["daily_claim", [1, 3, 7], "Routine", "Claim the daily reward {n} times.", "الروتين", "استلم مكافأة اليوم {n} مرة."],
		["rank_up", [1, 2, 3, 4], "Ascendant", "Rank up {n} times.", "الصاعد", "ارتقِ في الرتبة {n} مرة."],
		["combo_best", [5, 10, 20, 35, 50], "Unbroken", "Reach a {n}-hit combo.", "بلا انقطاع", "اوصل كومبو {n} ضربة."],
		["gear_equip", [1, 5, 10], "Loadout", "Equip {n} pieces of gear.", "التجهيز", "جهّز {n} قطعة عتاد."],
		["sell_gear", [10, 25], "Pawnbroker", "Sell {n} pieces of gear.", "المرتهن", "بِع {n} قطعة عتاد."],
		["fp_toggle", [1, 5], "Eyes Forward", "Switch the first-person view {n} times.", "العيون للأمام", "بدّل عرض السلاح {n} مرة."],
		["volume_change", [1, 5], "Conductor", "Change the volume {n} times.", "المايسترو", "غيّر الصوت {n} مرة."],
		["shadow_toggle", [1, 5], "Muster", "Swap a shadow in or out {n} times.", "الحشد", "بدّل ظلاً نشطاً أو مرتاحاً {n} مرة."],
		["achievement", [1, 5, 10, 15], "Trophy", "Unlock {n} achievements.", "الكأس", "افتح {n} إنجازاً."],
		["boss_nova", [1, 5], "Nova", "See a boss frost nova {n} times.", "الانفجار", "شاهد انفجار الزعيم {n} مرة."],
		["difficulty_change", [1, 3, 6], "Trial", "Change the difficulty {n} times.", "التجربة", "غيّر الصعوبة {n} مرة."],
		["endless_floor", [1, 2, 4, 6, 10], "Descent", "Reach endless floor {n}.", "النزول", "اوصل الطابق {n} في اللانهائي."],
		["endless_run", [1, 3, 5], "Threshold", "Finish {n} endless runs.", "العتبة", "أنهِ {n} جولة لانهائية."],
		["boss_intro", [1, 5, 15], "Curtain", "Watch {n} boss entrances.", "الستار", "شاهد ظهور الزعيم {n} مرة."],
		["tutorial_step", [1, 4], "Student", "Learn {n} steps of the System's first lesson.", "التلميذ", "تعلّم {n} خطوة من درس النظام الأول."],
		["save_backup", [1, 3], "Archive", "Back up your save {n} times.", "الأرشيف", "اعمل نسخة احتياطية {n} مرة."],
		["panel_skills", [1, 5], "Codex", "Open the skill ledger {n} times.", "السجل", "افتح سجل المهارات {n} مرة."],
		["panel_quests", [1, 5], "Ledger", "Open the quest board {n} times.", "الدفتر", "افتح لوحة المهام {n} مرة."],
		["boss_enrage", [1, 3, 6], "Fury", "Push a boss into its second phase {n} times.", "الغضب", "أدخل زعيماً في مرحلته الثانية {n} مرة."],
		["boss_adds", [1, 3, 6], "Herald", "Watch a boss call its servants {n} times.", "المنادي", "شاهد زعيماً يستدعي أعوانه {n} مرة."],
		["boss_charge", [1, 3, 6], "Stampede", "Survive {n} boss charges.", "الاندفاع", "انجُ من {n} اندفاعة زعيم."],
		["combo_finish", [10, 30, 60], "Finisher", "Land {n} third-strike finishers.", "الختام", "اضرب {n} ضربة ختامية ثالثة."],
		["panel_character", [1, 5], "Status", "Open the hunter status window {n} times.", "الحالة", "افتح نافذة حالة الصياد {n} مرة."],
		["panel_gear", [1, 5], "Armory", "Open the gear window {n} times.", "المستودع", "افتح نافذة العتاد {n} مرة."],
		["panel_shadows", [1, 5], "Cohort", "Open the shadow squad window {n} times.", "الكتيبة", "افتح نافذة فرقة الظلال {n} مرة."],
		["panel_achievements", [1, 5], "Laurels", "Open the achievements window {n} times.", "الأوسمة", "افتح نافذة الإنجازات {n} مرة."],
		["set_bonus", [1, 3], "Sigil", "Complete a matching 3-piece gear set {n} times.", "الختم", "أكمل طقم عتاد كامل من 3 قطع {n} مرة."],
		["boss_rush_clear", [1, 3, 6], "Rush", "Clear a gate in Boss Rush {n} times.", "الاندفاع", "نظّف بوابة في هجوم الزعماء {n} مرة."],
		["curse", [1, 4, 10], "Oath", "Face {n} endless curses.", "القسم", "واجه {n} لعنة لانهائية."],
		["skill_command", [1, 5, 15], "Monarch's Word", "Command your shadow squad {n} times.", "كلمة الملك", "أمر فرقة ظلالك {n} مرة."],
		["shadow_leap", [1, 5, 15], "Pounce", "Watch a shadow leap at an enemy {n} times.", "الوثبة", "شاهد ظلاً يقفز على عدو {n} مرة."],
		["panel_codex", [1, 5], "Chronicle", "Open the codex {n} times.", "الوقائع", "افتح الموسوعة {n} مرة."],
		["panel_options", [1, 5], "Tuner II", "Open the options panel {n} times.", "الموالف ٢", "افتح لوحة الخيارات {n} مرة."],
		["ng_clear", [1, 3, 6], "Trial", "Clear a gate in New Game+ {n} times.", "التجربة", "نظّف بوابة في نيو جيم+ {n} مرة."],
		["ending", [1], "Monarch", "Reach the ending of the System's story.", "الملك", "اوصل نهاية قصة النظام."],
		["ult_use", [1, 3, 6, 10, 15, 20], "Wrath", "Unleash Monarch's Wrath {n} times.", "الغضب", "أطلق غضب الملك {n} مرة."],
		["forge", [1, 3, 6, 10, 15], "Smith", "Forge gear {n} times.", "الحداد", "طوّر عتاداً {n} مرة."],
		["trial_enter", [1, 3, 6], "Gatecaller", "Step into the Monarch's Trial {n} times.", "المنادي", "ادخل محاكمة الملك {n} مرة."],
		["trial_clear", [1, 3, 6], "Trialborn", "Clear the Monarch's Trial {n} times.", "ابن المحاكمة", "أكمل محاكمة الملك {n} مرة."],
		["brute_kill", [1, 5, 15], "Giant Slayer", "Defeat {n} gate brutes.", "قاتل العمالقة", "اهزم {n} من جبابرة البوابات."],
		["caster_kill", [1, 5, 15], "Silencer", "Defeat {n} gate casters.", "المُسكِت", "اهزم {n} من سحرة البوابات."],
		["boss_trial", [1, 3, 6], "First Throne", "Fell the First Monarch {n} times.", "العرش الأول", "أسقط الملك الأول {n} مرة."],
		["daily_challenge", [1, 3, 7], "Challenger", "Enter the daily challenge {n} times.", "المتحدي", "ادخل تحدي اليوم {n} مرة."],
		["daily_clear", [1, 3, 6], "Daily Hero", "Clear the daily challenge {n} times.", "بطل اليوم", "أكمل تحدي اليوم {n} مرة."],
		["weekly_clear", [1, 2, 4], "Weekly Legend", "Clear the weekly challenge {n} times.", "أسطورة الأسبوع", "أكمل تحدي الأسبوع {n} مرة."],
		["evolve", [1, 3, 6], "Ascended", "Evolve a shadow {n} times.", "الصاعد", "ارتقِ بظل {n} مرة."],
		["evo_max", [1, 2], "True Monarch", "Raise {n} shadows to their final form.", "الملك الحق", "ارفع {n} ظل إلى شكله الأخير."],
		["lang_ar", [1, 3], "Mother Tongue", "Switch the language to Arabic {n} times.", "اللغة الأم", "بدّل اللغة إلى العربية {n} مرة."],
		["login_day", [1, 2, 3, 5, 7, 14], "Visitor", "Open the game on {n} different days.", "الزائر", "افتح اللعبة في {n} يوم مختلف."],
		["login_streak", [2, 4, 7], "Faithful", "Keep a {n}-day login streak.", "الوفي", "حافظ على سلسلة دخول {n} يوم."],
		["elite_kill", [1, 5, 15, 30], "Elite Hunter", "Bring down {n} elite enemies.", "صائد النخبة", "أسقط {n} من أعداء النخبة."],
		["assassin_kill", [1, 5, 15], "Silent Blade", "Slay {n} shadow assassins.", "النصل الصامت", "اقتل {n} من قتلة الظلال."],
		["nightmare_clear", [1, 3, 5], "Night Terror", "Clear a gate on Nightmare difficulty {n} times.", "كابوس", "نظّف بوابة على صعوبة الكابوس {n} مرة."],
		["upgrade_any", [1, 5, 15], "Refined", "Upgrade a skill, shadow or squad {n} times.", "المصقول", "طوّر مهارة أو ظلاً أو فرقة {n} مرة."],
		["wraith_kill", [1, 5, 15], "Storm Chaser", "Defeat {n} storm wraiths.", "مطارد العاصفة", "اهزم {n} من أشباح العاصفة."],
		["blitz_clear", [1, 3, 5], "Against the Clock", "Clear the Blitz challenge {n} times.", "ضد الساعة", "أكمل تحدي البرق {n} مرة."],
		["nohit_clear", [1, 3, 5], "Untouched", "Clear the No-Hit challenge {n} times.", "بلا خدش", "أكمل تحدي بلا لمس {n} مرة."],
	]
	var id: int = 0
	for g in groups:
		var ev: String = str(g[0])
		var thresholds: Array = g[1]
		var tag: String = str(g[2])
		var hint_tpl: String = str(g[3])
		var tag_ar: String = str(g[4]) if g.size() > 4 else tag
		var hint_ar: String = str(g[5]) if g.size() > 5 else hint_tpl
		var idx: int = 0
		for n in thresholds:
			idx += 1
			var e: Dictionary = {
				"id": id,
				"ev": ev,
				"n": int(n),
				"name": "%s %d" % [tag, idx],
				"hint": hint_tpl.replace("{n}", str(n)),
				"name_ar": "%s %s" % [tag_ar, str(idx)],
				"hint_ar": hint_ar.replace("{n}", str(n))
			}
			out.append(e)
			id += 1
	return out
