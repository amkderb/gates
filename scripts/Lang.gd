extends RefCounted

# Localization for GATES: English (default) and Arabic (right-to-left).
# t()/line() translate any visible text: exact dictionary first, then numbered regex rules.

static var lang: String = "en"
static var _rx: Array = []
static var _theme: Theme = null
static var _serif_font: SystemFont = null
static var _serif_heavy: SystemFont = null

static func is_ar() -> bool:
	return lang == "ar"

static var _cache: Dictionary = {}

static func set_lang(l: String) -> void:
	lang = "ar" if str(l) == "ar" else "en"
	_cache.clear()

const D: Dictionary = {
	# ----- menu -----
	"SHADOW MONARCH SYSTEM": "نظام ملك الظلال",
	"E  GOBLIN": "E  غوبلن",
	"D  ICE": "D  الجليد",
	"C  FIRE": "C  النار",
	"B  SHADOW": "B  الظل",
	"A  STORM": "A  العاصفة",
	"S  ECLIPSE": "S  الكسوف",
	"S+ TRIAL": "S+ المحاكمة",
	"S+ LOCKED": "S+ مقفلة",
	"ENTER GATE": "ادخل البوابة",
	"RESUME GATE": "استئناف البوابة",
	"DISCARD": "تجاهل",
	"Resume from the start of this wave.": "استئناف من بداية هذه الموجة.",
	"DIFFICULTY: NORMAL": "الصعوبة: عادي",
	"ENDLESS: OFF": "اللانهائي: إيقاف",
	"BOSS RUSH: OFF": "هجوم الزعماء: إيقاف",
	"NEW GAME+: LOCKED": "نيو جيم+: مقفل",
	"NEW GAME+: OFF": "نيو جيم+: إيقاف",
	"CHARACTER": "الشخصية",
	"GEAR": "العتاد",
	"SELL COMMONS": "بِع العادي",
	"No common gear to sell": "لا يوجد عتاد عادي للبيع",
	"BLITZ CHALLENGE": "تحدي البرق",
	"NO-HIT CHALLENGE": "تحدي بلا لمس",
	"BLITZ CHALLENGE - CLEARED": "تحدي البرق - مكتمل",
	"NO-HIT CHALLENGE - CLEARED": "تحدي بلا لمس - مكتمل",
	"2 MINUTE LIMIT": "مهلة دقيقتين",
	"ONE HIT FAILS": "ضربة واحدة تفشل",
	"NO-HIT FAILED": "فشل تحدي بلا لمس",
	"TIME UP": "انتهى الوقت",
	"SQUAD": "الفرقة",
	"SKILLS": "المهارات",
	"ACHIEVEMENTS": "الإنجازات",
	"SETTINGS": "الإعدادات",
	"DAILY QUESTS": "المهام اليومية",
	"DAILY QUEST FAILED": "فشلت المهمة اليومية",
	"NEXT GATE:  MAX HP -30%": "البوابة التالية:  الصحة القصوى -30%",
	"ULTIMATE SEALED UNTIL THE FIRST BOSS": "القدرة النهائية مقفلة حتى أول زعيم",
	"DAILY QUEST FAILED  -  NEXT GATE: MAX HP -30%  ·  ULTIMATE SEALED UNTIL THE FIRST BOSS": "فشلت المهمة اليومية  -  البوابة التالية: الصحة القصوى -30%  ·  القدرة النهائية مقفلة حتى أول زعيم",
	"Daily quest failed: max HP -30%, ultimate sealed until the first boss.": "فشلت المهمة اليومية: الصحة القصوى -30%، والقدرة النهائية مقفلة حتى أول زعيم.",
	"ULTIMATE SEALED  -  UNTIL FIRST BOSS": "القدرة النهائية مقفلة  -  حتى أول زعيم",
	"GATE TIMER": "مؤقت البوابة",
	"GATE BROKEN": "البوابة انكسرت",
	"60 SECONDS LEFT": "بقي 60 ثانية",
	"PARTIAL CLEAR  -  HALF REWARDS": "نجاح جزئي  -  نصف المكافأة",
	"Next gate: max HP -30%, ultimate sealed until the first boss.": "البوابة التالية: الصحة القصوى -30%، والقدرة النهائية مقفلة حتى أول زعيم.",
	"Gear and level are safe.": "العتاد والمستوى في أمان.",
	"GATE BROKEN  -  NEXT GATE: MAX HP -30%  ·  ULTIMATE SEALED UNTIL THE FIRST BOSS": "البوابة انكسرت  -  البوابة التالية: الصحة القصوى -30%  ·  القدرة النهائية مقفلة حتى أول زعيم",
	"Gate broken: max HP -30%, ultimate sealed until the first boss.": "البوابة انكسرت: الصحة القصوى -30%، والقدرة النهائية مقفلة حتى أول زعيم.",
	"BOARD >": "اللوحة >",
	"CLAIM REWARD": "استلم المكافأة",
	"CODEX": "الموسوعة",
	"OPTIONS": "الخيارات",
	"CREDITS": "الفريق",
	"DAILY CHALLENGE": "تحدي اليوم",
	"DAILY CHALLENGE - CLEARED": "تحدي اليوم - مكتمل",
	"WEEKLY CHALLENGE": "تحدي الأسبوع",
	"WEEKLY CHALLENGE - CLEARED": "تحدي الأسبوع - مكتمل",
	"THE TRIAL OPENS AFTER THE ENDING - CLEAR THE S-RANK GATE": "المحاكمة تفتح بعد النهاية - نظّف بوابة الرتبة S",
	"Daily hint:": "تلميح اليوم:",
	# gate + boss names
	"E-RANK GOBLIN GATE": "بوابة غوبلن رتبة E",
	"D-RANK ICE GATE": "بوابة الجليد رتبة D",
	"C-RANK FIRE GATE": "بوابة النار رتبة C",
	"B-RANK SHADOW GATE": "بوابة الظل رتبة B",
	"A-RANK STORM GATE": "بوابة العاصفة رتبة A",
	"S-RANK ECLIPSE GATE": "بوابة الكسوف رتبة S",
	"S+ MONARCH'S TRIAL": "محاكمة الملك S+",
	"Goblin Chief": "زعيم الغوبلن",
	"Frost Warden": "حارس الصقيع",
	"Flame Behemoth": "وحش اللهب",
	"Shadow Monarch's Echo": "صدى ملك الظلال",
	"Storm Sovereign": "سيّد العاصفة",
	"Eclipse Monarch": "ملك الكسوف",
	"The First Monarch": "الملك الأول",
	"Goblin Chief Shadow": "ظل زعيم الغوبلن",
	"Frost Warden Shadow": "ظل حارس الصقيع",
	"Flame Behemoth Shadow": "ظل وحش اللهب",
	"Shadow Monarch's Echo Shadow": "ظل صدى ملك الظلال",
	"Storm Sovereign Shadow": "ظل سيّد العاصفة",
	"Eclipse Monarch Shadow": "ظل ملك الكسوف",
	"The First Monarch Shadow": "ظل الملك الأول",
	# difficulty and toggles
	"NORMAL": "عادي",
	"HARD": "صعب",
	"NIGHTMARE": "كابوس",
	"ON": "تشغيل",
	"OFF": "إيقاف",
	"GLOW": "التوهج",
	"SHADOWS": "الظلال",
	"PARTICLES": "الجسيمات",
	"SCREEN SHAKE": "اهتزاز الشاشة",
	"DAMAGE NUMBERS": "أرقام الضرر",
	"AUTO QUALITY": "جودة تلقائية",
	"VIBRATION": "اهتزاز الهاتف",
	"GLOW: ON": "التوهج: تشغيل",
	"SHADOWS: ON": "الظلال: تشغيل",
	"PARTICLES: ON": "الجسيمات: تشغيل",
	"SCREEN SHAKE: ON": "اهتزاز الشاشة: تشغيل",
	"DAMAGE NUMBERS: ON": "أرقام الضرر: تشغيل",
	"AUTO QUALITY: ON": "جودة تلقائية: تشغيل",
	"VIBRATION: ON": "اهتزاز الهاتف: تشغيل",
	# ----- panels -----
	"HUNTER": "الصياد",
	"SPARE GEAR": "عتاد احتياطي",
	"EQUIPPED": "المجهّز",
	"+ STR": "+ قوة",
	"+ AGI": "+ سرعة",
	"+ VIT": "+ حياة",
	"+ INT": "+ ذكاء",
	"+ STR  raises attack": "+ قوة  ترفع الهجوم",
	"+ AGI  raises speed and crit": "+ سرعة  ترفع الحركة والضربات الحاسمة",
	"+ VIT  raises health and armor": "+ حياة  ترفع الصحة والدرع",
	"+ INT  raises skill power, lowers stamina costs": "+ ذكاء  ترفع قوة المهارات وتخفض كلفة الستامينا",
	"+ PER": "+ إدراك",
	"+ PER  earlier telegraphs, reveals hidden elites": "+ إدراك  إنذار أبكر للأعداء وكشف المخفي",
	"SELECT NEXT": "التالي",
	"EQUIP SELECTED": "جهّز المحدد",
	"SELL SELECTED": "بِع المحدد",
	"FORGE SELECTED": "طوّر المحدد",
	"FORGED +5 (MAX)": "مطوّر +5 (أقصى)",
	"WEAPON": "سلاح",
	"ARMOR": "درع",
	"ACC": "إكسسوار",
	"ACCESSORY": "إكسسوار",
	"SELECTED": "المحدد",
	"SHADOW SQUAD": "فرقة الظلال",
	"UPGRADE SELECTED": "ارفع المحدد",
	"EVOLVE SELECTED": "ارتقِ بالمحدد",
	"ACTIVE / REST": "نشط / راحة",
	"UPGRADE SQUAD": "رقِّ الفرقة",
	"UPGRADE": "ترقية",
	"[ SYSTEM ] SKILL LEDGER - UPGRADE WITH GOLD": "[ النظام ] سجل المهارات - طوّرها بالذهب",
	"[ SYSTEM ] THREE OBJECTIVES EACH DAY - CLEAR THEM FOR THE DAILY REWARD": "[ النظام ] ثلاثة أهداف كل يوم - أكملها لتحصل على مكافأة اليوم",
	"STORY": "القصة",
	"PROFILE": "الملف",
	"FEEL & PERFORMANCE": "الإحساس والأداء",
	"FPS CAP: 60": "حد الإطارات: 60",
	"Auto quality drops to LOW when the frame rate stays under 23 FPS.": "الجودة التلقائية تنزل إلى منخفضة إذا نزل معدل الإطارات تحت 23.",
	"CONTROLS": "التحكم",
	"GRAPHICS & CONTROLS": "الرسوميات والتحكم",
	"QUALITY PRESET": "إعداد الجودة",
	"VERY LOW": "منخفضة جداً",
	"LOW": "منخفضة",
	"MEDIUM": "متوسطة",
	"HIGH": "عالية",
	"LOW: glow, shadows and particles off, 65% resolution, least uniforms.": "منخفضة: إيقاف التوهج والظلال والجسيمات، دقة 65%، أقل أحمال.",
	"EFFECTS": "المؤثرات",
	"RESOLUTION": "الدقة",
	"RESET SAVE": "إعادة ضبط الحفظ",
	"TAP AGAIN TO RESET": "اضغط مرة ثانية للضبط",
	"BACKUP SAVE": "نسخة احتياطية",
	"RESTORE BACKUP": "استرجاع النسخة",
	"TAP AGAIN TO RESTORE": "اضغط مرة ثانية للاسترجاع",
	"CAMERA": "الكاميرا",
	"THIRD PERSON": "من الخلف",
	"FIRST PERSON": "من الأمام",
	"FP VIEW: BLADE": "عرض السلاح: نصل",
	"FP VIEW: CLEAN": "عرض السلاح: نظيف",
	"FIELD OF VIEW": "مجال الرؤية",
	"AUDIO": "الصوت",
	"SFX VOLUME": "صوت المؤثرات",
	"MUSIC VOLUME": "الموسيقى",
	"LANGUAGE: ARABIC": "اللغة: العربية",
	"LANGUAGE: ENGLISH": "اللغة: الإنجليزية",
	"GATES v2.3   Changes save to your phone the moment you tap them.": "GATES v2.3   التغييرات تُحفظ على هاتفك لحظة الضغط.",
	# ----- overlays -----
	"PAUSED": "إيقاف مؤقت",
	"The gate waits for you.": "البوابة تنتظرك.",
	"RESUME": "استمرار",
	"ABANDON GATE": "انسحب من البوابة",
	"Abandoning returns you to the hub with no rewards.": "الانسحاب يعيدك للقاعدة بدون مكافآت.",
	"[ SYSTEM ]": "[ النظام ]",
	"R A N K   U P": "ارتفاع الرتبة",
	"REWARD: +1 STAT POINT": "المكافأة: +1 نقطة قوة",
	"tap to continue": "اضغط للمتابعة",
	"DAILY QUEST COMPLETE": "اكتملت مهام اليوم",
	"CLAIM": "استلام",
	"[ SYSTEM ] LEVEL UP": "[ النظام ] مستوى جديد",
	"GATE CLEARED": "تم تنظيف البوابة",
	"RETURN TO HUB": "العودة للقاعدة",
	"YOU FELL": "سقطت",
	"The gate pushed you back.\nGear and level are safe.": "البوابة أرجعتك للخلف.\nعتادك ومستواك في أمان.",
	"THE SYSTEM ACKNOWLEDGES ITS MONARCH": "النظام يعترف بملكه",
	"FINAL CHAPTER  -  ECLIPSE THRONE CLEARED": "الفصل الأخير  -  عرش الكسوف انتهى",
	"CONTINUE": "متابعة",
	# ----- HUD / controls -----
	"ATK": "هجوم",
	"DODGE": "مراوغة",
	"ARISE": "انهض",
	"ARISE PROMPT": "موجّه انهض",
	"ARISE PROMPT: WORLD": "موجّه انهض: العالم",
	"ARISE PROMPT: OFF": "موجّه انهض: إيقاف",
	"WORLD": "العالم",
	"extract the shadow": "استخرج الظل",
	"ULT": "قدرة",
	"READY": "جاهزة",
	"HAND": "يد",
	"VEIL": "حجاب",
	"DASH": "اندفاع",
	"RAGE": "غضب",
	"RUSH": "وابل",
	"DOMAIN": "سيادة",
	"ORDER": "أمر",
	"MAX": "أقصى",
	# ----- toasts and banners -----
	"BOSS DOWN": "سقط الزعيم",
	"BOSS ENRAGED": "الزعيم استشاط غضباً",
	"MONARCH'S WRATH": "غضب الملك",
	"TAP THE ULTIMATE BAR  -  KEY 8": "اضغط شريط غضب الملك  -  زر 8",
	"Tap the ULTIMATE bar to unleash MONARCH'S WRATH.": "اضغط شريط غضب الملك لإطلاق غضب الملك.",
	"GATES v4.6 - changes save the moment you tap them.": "GATES v4.6 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v4.7 - changes save the moment you tap them.": "GATES v4.7 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v4.8 - changes save the moment you tap them.": "GATES v4.8 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v4.9 - changes save the moment you tap them.": "GATES v4.9 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.0 - changes save the moment you tap them.": "GATES v5.0 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.1 - changes save the moment you tap them.": "GATES v5.1 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.2 - changes save the moment you tap them.": "GATES v5.2 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.3 - changes save the moment you tap them.": "GATES v5.3 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.4 - changes save the moment you tap them.": "GATES v5.4 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.7 - changes save the moment you tap them.": "GATES v5.7 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v5.9 - changes save the moment you tap them.": "GATES v5.9 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v6.0 - changes save the moment you tap them.": "GATES v6.0 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v6.6 - changes save the moment you tap them.": "GATES v6.6 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v6.7 - changes save the moment you tap them.": "GATES v6.7 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v6.8 - changes save the moment you tap them.": "GATES v6.8 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v6.9 - changes save the moment you tap them.": "GATES v6.9 - التغييرات تُحفظ لحظة الضغط.",
	"GATES v7.9 - real textures, cel shading, ink outlines and four quality steps.": "GATES v7.9 - خامات حقيقية وتظليل سيل وحدود حبرية وأربع درجات جودة.",
	"GATES v7.10 - leave gates through the portal, tutorial ask on first launch, tutorial explains the portal.": "GATES v7.10 - غادر البوابات عبر البورتال، وسؤال الشرح عند أول تشغيل، والشرح يوضح البورتال.",
	"GATES v7.11 - richer textures with glowing runes and flare, distinct hunter, shadow and boss looks, full canon hunter roster.": "GATES v7.11 - خامات أغنى مع رونات متوهجة وتفاصيل، ومظهر مميز لكل صياد وظل وزعيم، وقائمة صيادين كاملة من المانهوا.",
	"ENTER PORTAL": "ادخل البوابة",
	"[ DO YOU WANT TO PLAY THE TUTORIAL? ]": "[ هل تريد تشغيل الشرح؟ ]",
	"The tutorial teaches the controls, the hub and how to leave a gate through the portal. You can replay it any time from the TUTORIAL button.": "الشرح يعلمك التحكم والمركز وكيف تغادر البوابة عبر البورتال. يمكنك إعادته في أي وقت من زر الشرح.",
	"LEAVE THROUGH THE PORTAL": "الخروج عبر البورتال",
	"To leave a gate, walk into the glowing portal at the back of the room. ENTER PORTAL appears when you are close - step in to return to the hub.": "لمغادرة البوابة، امشِ داخل البورتال المتوهج في آخر الغرفة. تظهر كلمة ادخل البوابة عندما تقترب - ادخلها لتعود إلى المركز.",
	"LEAVING A GATE: once the boss falls, walk into the gate portal. ENTER PORTAL shows when you are close - step into it to return to the hub.": "مغادرة البوابة: بعد سقوط الزعيم، امشِ داخل بورتال البوابة. تظهر كلمة ادخل البوابة عند الاقتراب - ادخلها لتعود إلى المركز.",
	"VERY LOW is flat and fastest. HIGH adds real shadows, 2K textures, cel shading and ink outlines.": "منخفضة جداً هي الأسرع وبأبسط شكل. عالية تضيف ظلالاً حقيقية وخامات 2K وتظليل سيل وحدود حبرية.",
	"GATES v7.7 - the story ranks and missions hold to the manhwa now.": "GATES v7.7 - رتب القصة ومهامها صارت مطابقة للمانهوا الآن.",
	"GREATER HEALING POTION": "جرعة الشفاء الكبرى",
	"Nothing here yet.": "لا شيء هنا بعد.",
	"No potions.": "لا توجد جرعات.",
	"[NOT ENOUGH STAMINA]": "[الستامينا غير كافية]",
	"[NOT ENOUGH MANA]": "[المانا غير كافية]",
	"[THE SHIELD HAS BROKEN.]": "[لقد تحطم الدرع.]",
	"[YOUR JOB HAS CHANGED.]": "[لقد تغيرت وظيفتك.]",
	"[USING THE HEARTSTONE WILL END THE JOB CHANGE QUEST. CONTINUE?]": "[استخدام حجر القلب سينهي مهمة تغيير الوظيفة. هل تريد المتابعة؟]",
	"Using it ends the trial and forfeits the job.": "استخدامه ينهي المحاكمة ويسقط الوظيفة.",
	"REPLAY THE GATE": "أعد تشغيل البوابة",
	"Change your job": "غيّر وظيفتك",
	"NOT FOUND": "غير موجود",
	"THE JOB CHANGE QUEST": "مهمة تغيير الوظيفة",
	"THE SEALED CATHEDRAL": "الكاتدرائية المغلقة",
	"COLONNADE CORRIDOR": "ممر الأعمدة",
	"KNIGHT HALL": "قاعة الفرسان",
	"THE KNIGHT HALL": "قاعة الفرسان",
	"THE GREAT DOOR": "البوابة العظيمة",
	"THE GREAT DOOR OPENS": "البوابة العظيمة تُفتح",
	"THRONE ROOM": "قاعة العرش",
	"THE THRONE ROOM": "قاعة العرش",
	"THE TRIAL": "الاختبار",
	"THE TRIAL CONTINUES": "يستمر الاختبار",
	"THE QUEST IS COMPLETE": "اكتملت المهمة",
	"FORFEITED": "مُستبعدة",
	"CLASS SELECTION": "اختيار الفئة",
	"BLOOD-RED COMMANDER IGRIS": "القائد الأحمر الدموي إغريس",
	"[THE JOB CHANGE QUEST WILL BEGIN.]": "[ستبدأ مهمة تغيير الوظيفة.]",
	"THE LONGER YOU LAST, THE MORE POINTS YOU CAN COLLECT THAT WILL PLACE YOU INTO A HIGHER-RANK JOB.": "كلما صمدت أطول جمعت نقاطاً أكثر تضعك في وظيفة أعلى رتبة.",
	"[YOU CANNOT LEAVE THIS DUNGEON UNTIL YOU HAVE CLEARED IT.]": "[لا تستطيع مغادرة هذه الزنزانة قبل أن تنظفها.]",
	"[IN THIS AREA, YOUR POTION AND SHOP ABILITY IS RESTRICTED. ON LEVEL UP, YOU DO NOT RECEIVE STATUS HEALING.]": "[في هذه المنطقة، القدرة على الجرعات والمتجر مقيّدة. عند رفع المستوى لا تحصل على شفاء.]",
	"[THE GREAT DOOR TO THE THRONE ROOM IS OPEN.]": "[البوابة العظيمة إلى قاعة العرش مفتوحة.]",
	"[BLOOD-RED COMMANDER IGRIS]": "[القائد الأحمر الدموي إغريس]",
	"[HOODED MAGI SUMMON THE KNIGHT PUPPETS. KILL THE MAGI.]": "[السحرة الملثمون يستدعون دمى الفرسان. اقتل السحرة.]",
	"[THE SUMMONING STOPS. SLAIN ALL THE MONSTERS IN THE ROOM.]": "[توقف الاستدعاء. اقتل كل الوحوش المتبقية في القاعة.]",
	"[YOU USED THE HEARTSTONE. THE JOB CHANGE QUEST IS FORFEITED.]": "[استخدمت حجر القلب. خسرت مهمة تغيير الوظيفة.]",
	"JOB CHANGE QUEST FORFEITED": "خسرت مهمة تغيير الوظيفة",
	"[ALL THE MONSTERS IN THE ROOM HAVE BEEN SLAIN. THE QUEST WILL END NOW!]": "[قُتل كل الوحوش في القاعة. ستنتهي المهمة الآن!]",
	"[THE JOB CHANGE QUEST IS COMPLETE.]": "[اكتملت مهمة تغيير الوظيفة.]",
	"[THE TRIAL CONTINUES.]": "[يستمر الاختبار.]",
	"[TOTAL BEYOND THE PERFECT LIMIT. A HIGHER-RANK JOB IS GRANTED.]": "[المجموع تجاوز الحد الكامل. تُمنح وظيفة أعلى رتبة.]",
	"[THE SYSTEM WILL ASSIGN YOUR JOB.]": "[سيحدد النظام وظيفتك.]",
	"CHOOSE YOUR JOB": "اختر وظيفتك",
	"TAP A CARD TO SELECT  -  TAP IT AGAIN TO CONFIRM": "اضغط بطاقة للاختيار  -  اضغطها مرة أخرى للتأكيد",
	"SELECTED  -  TAP AGAIN TO CONFIRM": "مختارة  -  اضغط مرة أخرى للتأكيد",
	"CONFIRMED": "تم التأكيد",
	"TIER %d / %d": "المرتبة %d / %d",
	"SET": "ضبط",
	"SHOP": "المتجر",
	"POTION": "جرعة",
	"[ SYSTEM ] STORE": "[ النظام ] المتجر",
	"Spend gold inside the gate. Potions are drunk from the POTION button.": "أنفق الذهب داخل البوابة. الجرعات تُشرب من زر الجرعة.",
	"HEALING POTION": "جرعة شفاء",
	"GREATER POTION": "جرعة كبرى",
	"WEAPON COPY": "نسخة سلاح",
	"GEAR CACHE": "صندوق عتاد",
	"5 SHADES": "5 ظلال",
	"Restores 40% health. Drink it from the POTION button in a gate.": "تستعيد 40% من الصحة. اشربها من زر الجرعة داخل البوابة.",
	"Restores 75% health. Drink it from the POTION button in a gate.": "تستعيد 75% من الصحة. اشربها من زر الجرعة داخل البوابة.",
	"Adds a copy of a weapon you own (or unlocks the next weapon class).": "يضيف نسخة من سلاح تملكه (أو يفتح فئة السلاح التالية).",
	"A random piece of gear for your rank.": "قطعة عتاد عشوائية لرتبتك.",
	"Shades raise your Shadow Army level.": "الظلال ترفع مستوى جيش الظل.",
	"NOT ENOUGH GOLD": "الذهب لا يكفي",
	"NO POTIONS  -  BUY ONE IN THE SHOP": "لا توجد جرعات  -  اشترِ واحدة من المتجر",
	"HP IS ALREADY FULL": "الصحة كاملة",
	"[POTION AND SHOP ABILITY IS RESTRICTED]": "[الجرعات والمتجر مقيّدة هنا]",
	"[SHOP IS RESTRICTED HERE]": "[المتجر مقيّد هنا]",
	"DISMISS": "إخفاء",
	"SUMMON": "استدعاء",
	"KNIGHT": "فارس",
	"CANCEL": "إلغاء",
	"CHOOSE SHADOWS TO SUMMON": "اختر الظلال للاستدعاء",
	"CHOOSE SHADOWS TO DISMISS": "اختر الظلال للإخفاء",
	"Pick the shadows to call. The gate is paused while you choose.": "اختر الظلال التي تريد استدعاءها. البوابة متوقفة أثناء الاختيار.",
	"Pick the shadows to send back. The gate is paused while you choose.": "اختر الظلال التي تريد إعادتها. البوابة متوقفة أثناء الاختيار.",
	"PICK AT LEAST ONE SHADOW": "اختر ظلاً واحداً على الأقل",
	"B-RANK INSTANT DUNGEON": "زنزانة فورية رتبة B",
	"THE GATE  -  RANK B, SOLO": "البوابة  -  رتبة B، فردي",
	"JOB CHANGE QUEST": "مهمة تغيير الوظيفة",
	"JOB CHANGE QUEST  -  NO PAUSE": "مهمة تغيير الوظيفة  -  لا إيقاف مؤقت",
	"JOB CHANGE  -  SURVIVE": "تغيير الوظيفة  -  اصمد",
	"JOB CHANGE COMPLETE": "اكتملت مهمة تغيير الوظيفة",
	"10 SECONDS LEFT": "بقي 10 ثوانٍ",
	"ROOM %d / %d": "الغرفة %d / %d",
	"SHADOW MONARCH": "ملك الظلال",
	"RULER'S VESSEL": "وعاء الحاكم",
	"DEVOURER": "المبتلع",
	"Your army grows by one and strikes 25 percent harder. Shadow Command is yours to wield. Your own strikes weaken 8 percent.": "جيشك يزيد واحداً ويضرب أقوى بنسبة 25 بالمئة. أمر الظلال صار لك. ضرباتك أنت تضعف 8 بالمئة.",
	"Your own strikes land 12 percent harder and Shadow Command returns 20 percent sooner. Your army holds one fewer.": "ضرباتك أنت أقوى بنسبة 12 بالمئة وأمر الظلال يعود أسرع بنسبة 20 بالمئة. جيشك ينقص واحداً.",
	"Your shadows drink deep: they strike 15 percent harder and stand 15 percent taller, but Shadow Command is slower to return.": "ظلالك تشرب بعمق: تضرب أقوى بنسبة 15 بالمئة وتقف أطول بنسبة 15 بالمئة، لكن أمر الظلال يعود أبطأ.",
	"ARMY 3 / 4 / 5  ·  SHADOW ATK x1.25  ·  OWN DMG x0.92": "الجيش 3 / 4 / 5  ·  هجوم الظلال x1.25  ·  ضررك x0.92",
	"OWN DMG x1.12  ·  CD x0.8  ·  ARMY 1 / 2 / 3": "ضررك x1.12  ·  التبريد x0.8  ·  الجيش 1 / 2 / 3",
	"SHADOW ATK x1.15  ·  SHADOW HP x1.15  ·  CD x1.25": "هجوم الظلال x1.15  ·  صحة الظلال x1.15  ·  التبريد x1.25",
	"[You cleared a rank B gate alone.]": "[لقد أنهيت بوابة رتبة B وحدك.]",
	"[The System has been watching.]": "[كان النظام يراقب.]",
	"[Choose what you are.]": "[اختر ما أنت عليه.]",
	"[You are the Shadow Monarch.]": "[أنت ملك الظلال.]",
	"[You are the Ruler's Vessel.]": "[أنت وعاء الحاكم.]",
	"[You are the Devourer.]": "[أنت المبتلع.]",
	"JOINS YOUR SHADOW ARMY": "ينضم إلى جيش ظلالك",
	"COMMAND": "أمر",
	"CLASS: %s": "الفئة: %s",
	"BOSS ELIMINATED  ·  SHADOW READY": "تم القضاء على الزعيم  ·  الظل جاهز",
	"SHADOWS, STRIKE": "أيها الظلال، اهجموا",
	"NEW GAME+ OFF": "نيو جيم+ إيقاف",
	"CLEAR THE S-RANK GATE TO UNLOCK NEW GAME+": "نظّف بوابة الرتبة S لفتح نيو جيم+",
	"Lesson complete - the gate is yours": "انتهى الدرس - البوابة لك",
	"Already forged to +5": "مطوّر إلى +5 بالفعل",
	"3 shadows active - rest one first": "3 ظلال نشطة - أرِح واحداً أولاً",
	"Squad command is maxed": "قيادة الفرقة في أقصى مستوى",
	"Backup saved": "تم حفظ نسخة احتياطية",
	"No backup found": "لا توجد نسخة احتياطية",
	"Backup restored": "تم استرجاع النسخة",
	"AUTO QUALITY: LOW": "الجودة التلقائية: منخفضة",
	"AUTO QUALITY: VERY LOW": "الجودة التلقائية: منخفضة جداً",
	"No shadows yet.\nFell a gate boss, then tap ARISE to extract its shadow.": "لا توجد ظلال بعد.\nأسقط زعيم بوابة ثم اضغط انهض لتستخرج ظله.",
	"Fully evolved": "وصل لأقصى تطور",
	"No spare gear. Drops you do not equip land here.": "لا يوجد عتاد احتياطي. الغنائم التي لا تجهزها تصل هنا.",
	"Shadow Ascendant": "صعود الظل",
	"Evolve a shadow.": "طوّر ظلاً.",
	"Perfected Shadow": "ظل مكتمل",
	"Raise a shadow to its final form.": "ارفع ظلاً إلى شكله الأخير.",
	"Challenger": "المتحدي",
	"Clear the daily challenge.": "اكمل تحدي اليوم.",
	"Weekly Legend": "أسطورة الأسبوع",
	"Clear the weekly challenge.": "اكمل تحدي الأسبوع.",
	# curses
	"FRAGILE": "هش",
	"you take +20% damage": "تتلقى +20% ضرر",
	"SWARM": "حشد",
	"+1 enemy in every wave": "عدو إضافي في كل موجة",
	"FRENZY": "جنون",
	"enemies move +18% faster": "الأعداء أسرع بـ18%",
	"ONSLAUGHT": "هجوم شرس",
	"boss skills cool down 20% faster": "مهارات الزعيم تبرد أسرع بـ20%",
	"LEECH": "مصّاصة",
	"floor-clear healing is halved": "شفاء إنهاء الطابق ينخفض للنصف",
	# challenge modifiers
	"GLASS CANNON": "مدفع زجاجي",
	"you have 30% less health": "صحتك أقل بـ30%",
	"BRUTAL": "وحشي",
	"enemies hit 25% harder": "الأعداء يضربون أقوى بـ25%",
	"IRON HIDE": "جلد حديدي",
	"enemies have 30% more health": "الأعداء صحتهم أكثر بـ30%",
	"HUNTER'S FURY": "غضب الصياد",
	"you deal 30% more damage": "ضررك أعلى بـ30%",
	"SWIFT": "سريع",
	"skill stamina costs 25% less": "كلفة ستامينا المهارات أقل بـ25%",
	"GOLD RUSH": "حمى الذهب",
	"gold rewards +70%": "مكافآت الذهب +70%",
	"STONE SKIN": "جلد حجري",
	"you take 20% less damage": "تتلقى ضرر أقل بـ20%",
	# equipment names and rarities
	"Iron Blade": "نصل حديدي",
	"Hunter Edge": "حد الصياد",
	"Shadow Fang": "ناب الظل",
	"Moonlight Blade": "نصل ضوء القمر",
	"Monarch's Judgment": "حكم الملك",
	"Worn Dagger": "خنجر قديم",
	"Leather Armor": "درع جلدي",
	"Chainmail Armor": "درع متسلسل",
	"Plate Armor": "درع فولاذي",
	"Knight's Armor": "درع فارس",
	"Shadow Monarch's Armor": "درع ملك الظلال",
	"Demon Monarch's Ring": "خاتم ملك الشياطين",
	"Demon Monarch's Earrings": "أقراط ملك الشياطين",
	"Demon Monarch's Necklace": "عقد ملك الشياطين",
	"Orb of Avarice": "كرة الجشع",
	"Demon King's Daggers": "خناجر ملك الشياطين",
	"Baruka's Dagger": "خنجر باروكا",
	"Kasaka's Venom Fang": "ناب كاساكا السام",
	"Knight Killer": "قاتل الفرسان",
	"Kamish's Wrath": "غضب كاميش",
	"Leather Vest": "سترة جلدية",
	"Chain Guard": "درع سلاسل",
	"Night Armor": "درع الليل",
	"Dragonhide": "جلد تنين",
	"Monarch's Mantle": "عباءة الملك",
	"Copper Ring": "خاتم نحاسي",
	"Agate Charm": "تميمة عقيق",
	"Ghost Pendant": "قلادة شبح",
	"Star Earring": "حلق نجمة",
	"Monarch's Seal": "ختم الملك",
	"Common": "عادي",
	"Uncommon": "غير شائع",
	"Rare": "نادر",
	"Epic": "ملحمي",
	"Legendary": "أسطوري",
	"IRON": "حديد",
	"STEEL": "فولاذ",
	"ARCANE": "سحري",
	"DRAGON": "تنين",
	"MONARCH": "ملكي",
	# skills
	"Ruler's Hand": "يد الحاكم",
	"Stealth": "اختفاء",
	"Dash": "اندفاع",
	"Bloodlust": "شهوة الدم",
	"Dagger Rush": "وابل الخناجر",
	"Monarch's Domain": "سيادة الملك",
	"Shadow Command": "أمر الظلال",
	"Pulls nearby enemies toward you and deals damage. Bigger reach and damage each level.": "يجذب الأعداء القريبين نحوك ويسبب ضرراً. المدى والضرر يزيدان كل مستوى.",
	"Vanish; enemies lose track of you. Longer each level.": "تختفي فتضيع الأعداء أثرك. المدة تزيد كل مستوى.",
	"Blink forward, untouchable, cutting enemies in the path. Longer and stronger each level.": "اندفاع أمامي بلا لمس تقطع الأعداء في الطريق. أطول وأقوى كل مستوى.",
	"Enemies flee in fear, slow down and take bonus damage. Longer and stronger each level.": "الأعداء يهربون خوفاً ويبطؤون ويتلقون ضرراً إضافياً. أطول وأقوى كل مستوى.",
	"Hurl a fan of flying daggers. More daggers and damage each level.": "تقذف مروحة خناجر طائرة. خناجر وضرر أكثر كل مستوى.",
	"A dark field that slows and burns enemies inside. Wider and stronger each level.": "حقل مظلم يبطئ ويحرق الأعداء بداخله. أوسع وأقوى كل مستوى.",
	"Command every shadow to strike: they leap onto enemies, hit harder and move faster for a few seconds. Also staggers enemies near you.": "تأمر كل الظلال بالهجوم: تقفز على الأعداء وتضرب أقوى وتتحرك أسرع لثوانٍ. وترنح الأعداء القريبين منك.",
	# quests
	"Clear 1 gate": "نظّف بوابة واحدة",
	"Defeat 10 enemies": "اهزم 10 أعداء",
	"Land 5 critical hits": "اضرب 5 ضربات حاسمة",
	"Use 5 skills": "استخدم 5 مهارات",
	"Dodge 4 times": "راوغ 4 مرات",
	"Extract a shadow from a boss": "استخرج ظلاً من زعيم",
	"Earn 120 gold in gates": "اكسب 120 ذهب في البوابات",
	"Reach a 12-hit combo": "اوصل كومبو 12 ضربة",
	"Upgrade a skill, shadow or squad": "طوّر مهارة أو ظلاً أو الفرقة",
	"Daily quests load on the next hub visit.": "تُحمَّل مهام اليوم في الزيارة القادمة للقاعدة.",
	"Reward claimed today. Come back tomorrow.": "استلمت مكافأة اليوم. عُد غداً.",
	"All done - tap CLAIM REWARD.": "انتهى الكل - اضغط استلم المكافأة.",
	# achievements
	"First Blood": "أول دم",
	"Defeat your first enemy.": "اهزم أول عدو لك.",
	"Centurion": "المئوي",
	"Defeat 100 enemies.": "اهزم 100 عدو.",
	"Goblin Slayer": "قاتل الغوبلن",
	"Clear the E-rank gate.": "نظّف بوابة رتبة E.",
	"Icebreaker": "كاسر الجليد",
	"Clear the D-rank gate.": "نظّف بوابة رتبة D.",
	"Firewalker": "ماشي النار",
	"Clear the C-rank gate.": "نظّف بوابة رتبة C.",
	"Shadowfall": "سقوط الظل",
	"Clear the B-rank gate.": "نظّف بوابة رتبة B.",
	"Stormbringer": "جالب العاصفة",
	"Clear the A-rank gate.": "نظّف بوابة رتبة A.",
	"Eclipse": "الكسوف",
	"Clear the S-rank gate.": "نظّف بوابة رتبة S.",
	"Arise": "انهض",
	"Extract your first shadow.": "استخرج أول ظل لك.",
	"Squad Leader": "قائد الفرقة",
	"Extract 3 shadows.": "استخرج 3 ظلال.",
	"Rising Hunter": "صياد صاعد",
	"Reach level 5.": "اوصل المستوى 5.",
	"Elite Hunter": "صياد نخبة",
	"Reach level 10.": "اوصل المستوى 10.",
	"D-Rank Hunter": "صياد رتبة D",
	"Reach hunter rank D.": "اوصل رتبة الصياد D.",
	"B-Rank Hunter": "صياد رتبة B",
	"Reach hunter rank B.": "اوصل رتبة الصياد B.",
	"S-Rank Hunter": "صياد رتبة S",
	"Reach hunter rank S.": "اوصل رتبة الصياد S.",
	"Gilded": "مذهّب",
	"Earn 500 gold in total.": "اكسب 500 ذهب إجمالاً.",
	"Unbroken Chain": "سلسلة بلا انقطاع",
	"Reach a 25-hit combo.": "اوصل كومبو 25 ضربة.",
	"Skill Master": "سيد المهارات",
	"Upgrade a skill 3 times.": "طوّر مهارة 3 مرات.",
	"Full Kit": "عدة كاملة",
	"Equip a weapon, armor and accessory.": "جهّز سلاحاً ودرعاً وإكسسواراً.",
	"Regular": "منتظم",
	"Claim the daily reward 3 days running.": "استلم مكافأة اليوم 3 أيام متتابعة.",
	"Routine": "روتين",
	"Claim 3 daily rewards.": "استلم 3 مكافآت يومية.",
	"Deep Diver": "غواص عميق",
	"Reach endless floor 3.": "اوصل الطابق 3 في اللانهائي.",
	"Fearless": "بلا خوف",
	"Clear a gate on Nightmare difficulty.": "نظّف بوابة على صعوبة كابوس.",
	"New Game Plus": "نيو جيم بلس",
	"Clear a gate in New Game+.": "نظّف بوابة في نيو جيم+.",
	"The Monarch": "الملك",
	"Reach the ending of the story.": "اوصل إلى نهاية القصة.",
	"Wrath Unbound": "غضب بلا قيود",
	"Unleash Monarch's Wrath 3 times.": "أطلق غضب الملك 3 مرات.",
	"Master Smith": "سيد الحدادة",
	"Forge gear 3 times.": "طوّر عتاداً 3 مرات.",
	"  -  ENRAGED": "  -  غاضب",
	"FLOOR": "طابق",
	"MOVE with the left stick": "تحرك بالعصا اليسرى",
	"Tap ATK to strike": "اضغط هجوم للضرب",
	"Tap DODGE to slip through an attack": "اضغط مراوغة لتفادي الهجوم",
	"Tap a skill when you have the stamina for it": "اضغط مهارة عندما تملك الستامينا الكافية",
	"ELITE": "نخبة",
	"ASCENDANT": "مُرتقي",
	"✔": "✔",
	# result window
}

const R: Array = [
	["^RANK (\\w+)$", "الرتبة %s"],
	["^LV (\\d+)  GOLD (\\d+)$", "المستوى %s  ذهب %s"],
	["^DIFFICULTY: (.+)$", "الصعوبة: %s"],
	["^ENDLESS: (ON|OFF)$", "اللانهائي: %s"],
	["^BOSS RUSH: (ON|OFF)$", "هجوم الزعماء: %s"],
	["^NEW GAME\\+ (\\d+)$", "نيو جيم+ %s"],
	["^NEW GAME\\+ (\\d+)  -  ENEMIES \\+(\\d+)%% HP$", "نيو جيم+ %s  -  الأعداء +%s%% صحة"],
	["^(.+)  \\|  boss: (.+)  \\|  cleared (\\d+) times$", "%s  |  الزعيم: %s  |  نُظّفت %s مرة"],
	["^(.+)  \\|  endless best F(\\d+)$", "%s  |  أفضل اللانهائي F%s"],
	["^  \\|  endless best F(\\d+)$", "  |  أفضل اللانهائي F%s"],
	["^STREAK: (\\d+) day\\(s\\)$", "سلسلة: %s يوم"],
	["^STAT POINTS: (\\d+)$", "نقاط القوة: %s"],
	["^(\\d+) / (\\d+) unlocked$", "مفتوح %s / %s"],
	["^Lv (\\d+) / (\\d+)$", "مستوى %s / %s"],
	["^CD ([\\d.]+)s$", "تبريد %sث"],
	["^(.+)  MAX$", "%s  أقصى"],
	["^UPGRADE (.+)  \\((\\d+)g\\)$", "ترقية %s  (%s ذهب)"],
	["^FORGE TO \\+(\\d+)  \\((\\d+)g\\)$", "تطوير إلى +%s  (%s ذهب)"],
	["^HP (\\d+) / (\\d+)$", "صحة %s / %s"],
	["^LV (\\d+)  RANK (\\w+)  STR (\\d+) AGI (\\d+) VIT (\\d+) INT (\\d+)  SP (\\d+)$", "مستوى %s  رتبة %s  قوة %s سرعة %s حياة %s ذكاء %s  نقاط %s"],
	["^GOLD (\\d+)$", "ذهب %s"],
	["^GOLD 0$", "ذهب 0"],
	["^LV 1$", "مستوى 1"],
	["^NG\\+(\\d+)  (.+)$", "نيو+%s  %s"],
	["^  FLOOR (\\d+)$", "  طابق %s"],
	["^(.+)  BOSS$", "%s  زعيم"],
	["^(.+)  WAVE (\\d+)/(\\d+)$", "%s  موجة %s/%s"],
	["^  -  ENRAGED$", "  -  غاضب"],
	["^COMBO x(\\d+)$", "كومبو x%s"],
	["^COMBO x(\\d+)!$", "كومبو x%s!"],
	["^DMG \\+(\\d+)%%$", "ضرر +%s%%"],
	["^WAVE (\\d+) / (\\d+)$", "الموجة %s / %s"],
	["^TRIAL TOWER - FLOOR (\\d+)$", "برج المحاكمة - الطابق %s"],
	["^ENDLESS FLOOR (\\d+)$", "الطابق اللانهائي %s"],
	["^WAVE (\\d+)$", "الموجة %s"],
	["^BOSS - (.+)$", "الزعيم - %s"],
	["^LEVEL UP - LEVEL (\\d+)$", "مستوى جديد - %s"],
	["^LEVEL (\\d+)$", "المستوى %s"],
	["^LEVEL (\\d+)  ·  \\+1 STAT POINT$", "المستوى %s  ·  +1 نقطة قوة"],
	["^FLOOR (\\d+) CLEARED  \\+(\\d+) GOLD$", "الطابق %s انتهى  +%s ذهب"],
	["^MONARCH'S WRATH: (\\d+)%%$", "غضب الملك: %s%%"],
	["^Need (\\d+) gold to upgrade$", "تحتاج %s ذهب للترقية"],
	["^Need (\\d+) gold to forge$", "تحتاج %s ذهب للتطوير"],
	["^Need (\\d+) gold for squad command$", "تحتاج %s ذهب لقيادة الفرقة"],
	["^Need (\\d+) gold to evolve$", "تحتاج %s ذهب للارتقاء"],
	["^Need tier (\\d+) to evolve$", "تحتاج رتبة %s للارتقاء"],
	["^(.+) forged to \\+(\\d+)$", "%s طُوّر إلى +%s"],
	["^Sold (.+) \\(\\+(\\d+) gold\\)$", "بِعت %s (+%s ذهب)"],
	["^Bag full: sold (.+) \\(\\+(\\d+) gold\\)$", "الحقيبة ممتلئة: بِعت %s (+%s ذهب)"],
	["^Stored: (.+)$", "خُزّن: %s"],
	["^Equipped (.+)$", "جُهّز %s"],
	["^(.+) equipped: (.+)$", "%s مجهّز: %s"],
	["^(.+) upgraded to level (\\d+)$", "%s رُقّي إلى مستوى %s"],
	["^(.+) is already max level$", "%s في أقصى مستوى"],
	["^(.+) upgraded to tier (\\d+)$", "%s رُقّي إلى رتبة %s"],
	["^(.+) evolved to (.+)$", "%s ارتقى إلى %s"],
	["^Squad command level (\\d+): shadows \\+(\\d+)%% ATK$", "قيادة الفرقة مستوى %s: ظلال +%s%% هجوم"],
	["^ENDLESS MODE (ON|OFF)$", "الوضع اللانهائي %s"],
	["^BOSS RUSH (ON|OFF)$", "هجوم الزعماء %s"],
	["^CURSE: (.+) - (.+)$", "لعنة: %s - %s"],
	["^QUEST DONE: (.+)$", "مهمة منتهية: %s"],
	["^ACHIEVEMENT: (.+) \\(\\+(\\d+) gold\\)$", "إنجاز: %s (+%s ذهب)"],
	["^DAILY CHALLENGE: (.+) - (.+)$", "تحدي اليوم: %s - %s"],
	["^WEEKLY CHALLENGE: (.+) - (.+)$", "تحدي الأسبوع: %s - %s"],
	["^DAILY CHALLENGE CLEARED  score (\\d+)  best (\\d+)$", "تحدي اليوم مكتمل  نتيجة %s  أفضل %s"],
	["^WEEKLY CHALLENGE CLEARED  score (\\d+)  best (\\d+)$", "تحدي الأسبوع مكتمل  نتيجة %s  أفضل %s"],
	["^DAILY CHALLENGE FAILED - score (\\d+)  best (\\d+)$", "تحدي اليوم فشل - نتيجة %s  أفضل %s"],
	["^WEEKLY CHALLENGE FAILED - score (\\d+)  best (\\d+)$", "تحدي الأسبوع فشل - نتيجة %s  أفضل %s"],
	["^\\+(\\d+) gold$", "+%s ذهب"],
	["^\\+(\\d+) gold  \\+(\\d+) EXP$", "+%s ذهب  +%s خبرة"],
	["^\\+(\\d+) EXP$", "+%s خبرة"],
	["^(\\d+) level up\\(s\\)$", "%s مستوى جديد"],
	["^Shadow extracted: (.+)$", "ظل مستخرج: %s"],
	["^Gold: (\\d+)   Level: (\\d+)$", "ذهب: %s   مستوى: %s"],
	["^FPS CAP: (\\d+)$", "حد الإطارات: %s"],
	["^Evolved shadows: (\\d+)$", "ظلال متطورة: %s"],
	["^DAILY: (.+)  \\|  (.+)  \\|  best (\\d+)$", "اليوم: %s  |  %s  |  أفضل %s"],
	["^WEEKLY: (.+)  \\|  (.+)  \\|  best (\\d+)$", "الأسبوع: %s  |  %s  |  أفضل %s"],
	["^DAILY: (.+)  \\|  (.+)  \\|  best (\\d+)  \\[CLEARED\\]$", "اليوم: %s  |  %s  |  أفضل %s  [مكتمل]"],
	["^WEEKLY: (.+)  \\|  (.+)  \\|  best (\\d+)  \\[CLEARED\\]$", "الأسبوع: %s  |  %s  |  أفضل %s  [مكتمل]"],
	["^EVOLVE  \\((\\d+)g\\)$", "ارتقِ  (%s ذهب)"],
	["^EVOLVE: TIER (\\d+) REQUIRED$", "الارتقاء: يحتاج رتبة %s"],
	["^EVOLVED TO MAX$", "تطور كامل"],
	["^Reward: \\+(\\d+) gold  \\+(\\d+) EXP   \\|   Streak: (\\d+) day\\(s\\)   \\|   Endless best: floor (\\d+)$", "المكافأة: +%s ذهب  +%s خبرة  |  سلسلة: %s يوم  |  أفضل اللانهائي: الطابق %s"],
	["^CHAPTER (\\d+) - \\?\\?\\?  \\((.+)\\)$", "الفصل %s - ؟؟؟  (%s)"],
	["^CHAPTER (\\d+) - (.+)$", "الفصل %s - %s"],
	["^Codex chapters unlocked: (\\d+) / (\\d+)$", "فصول القصة المفتوحة: %s / %s"],
	["^STREAK: (\\d+) day\\(s\\)  \\|  LOGIN DAY (\\d+)$", "سلسلة: %s يوم  |  يوم الدخول %s"],
	["^ELITE ENEMY$", "عدو نخبة"],
	["^GATE BROKEN  -  KILLS (\\d+)/(\\d+)$", "البوابة انكسرت  -  قتلات %s/%s"],
	["^GOLD HALVED  -(\\d+)$", "نصف الذهب  -%s"],
	["^GATE COLLAPSED  -  NOT ENOUGH KILLS \\((\\d+) / (\\d+)\\)$", "البوابة انهارت  -  قتلات غير كافية (%s / %s)"],
	["^(\\d+) shadows active - rest one first$", "%s ظلال نشطة - أرِح واحداً أولاً"],
	["^SQUAD SUMMON - (\\d+) SHADOWS AT YOUR SIDE$", "استدعاء الفرقة - %s ظلال بجانبك"],
	["^SQUAD DISMISSED - (\\d+) SHADOWS RETURNED TO YOUR SHADOW$", "إخفاء الفرقة - %s ظلال عادت إلى ظلك"],
	["^SELECTED  (\\d+) / (\\d+)$", "المحدد  %s / %s"],
	["^SELECTED  (\\d+) / (\\d+)  -  PICK AT LEAST ONE SHADOW$", "المحدد  %s / %s  -  اختر ظلاً واحداً على الأقل"],
	["^SUMMON  \\((\\d+)\\)$", "استدعاء  (%s)"],
	["^DISMISS  \\((\\d+)\\)$", "إخفاء  (%s)"]
]

const RAW: Dictionary = {
	"@ctl": "Touch: left stick moves, ATK attacks, DODGE rolls, and the eight buttons along the bottom fire your skills (ORDER commands the shadows).\nKeyboard: WASD or arrow keys move, SPACE or J attacks, SHIFT or K dodges, keys 1 to 7 fire skills, 8 fires the ultimate, 9 fires Frost Nova, ESC or P pauses.\nScreen shake off also turns off the camera FOV punch; damage numbers off hides floating hit numbers for extra speed.",
	"@credits": "GATES - a Solo Leveling inspired 3D action roguelite.\n\nCode, world, characters, effects, UI art, sound and music are original and generated at runtime from Godot 4 primitives, shaders and synthesized sound waves.\n\nEngine: Godot 4.8 (GL Compatibility renderer).\nNo third-party art, audio or assets are bundled.\n\nBuilt for Ace.",
	"@ending": "The goblin chief fell first. Then the frost, the flame, the shadow's echo and the storm. At the end, the Eclipse itself.\n\nYou were rank E when the first blue window opened. You stand now at the top of the dark, and every shadow you raised is still standing behind you.\n\nNEW GAME+ IS UNLOCKED - run any gate again at a higher level: every NG+ raises enemy health and attack, and every reward rises with it.\n\nThe first story ends here. The next gate is already forming.\n\n[ CREDITS ]\nGATES - designed, coded and built for Ace.\nEngine: Godot 4.8, GL Compatibility renderer.\nCharacters, arena, effects, UI art, sound and music are original and generated at runtime from Godot primitives, shaders and synthesised sound. No third-party art or audio is bundled.",
	"@squad": "Active cap 2-4 (grows with Shadow Army)  ·  SUMMON / DISMISS opens a pick list of your shadows (the gate pauses while you pick)  ·  names and Normal / Elite / Knight grades  ·  100 gold per tier  ·  evolve tier 4 then 7  ·  Squad Command +8% ATK per level"
}

const AR_SPECIAL: Dictionary = {
	"@ctl": "اللمس: العصا اليسرى للحركة، هجوم للضرب، مراوغة للانقلاب، والأزرار السبعة أسفل الشاشة تشغّل مهاراتك (أمر يأمر الظلال).\nالكيبورد: WASD أو الأسهم للحركة، SPACE أو J للهجوم، SHIFT أو K للمراوغة، الأرقام 1 إلى 7 للمهارات، ESC أو P للإيقاف المؤقت.\nإيقاف اهتزاز الشاشة يوقف اندفاع عدسة الكاميرا أيضاً، وإيقاف أرقام الضرر يخفي الأرقام الطائرة لسرعة أعلى.",
	"@credits": "GATES - لعبة أكشن ثلاثية الأبعاد مستوحاة من Solo Leveling.\n\nالكود والعالم والشخصيات والمؤثرات وفن الواجهة والصوت والموسيقى أصلية وتُولَّد وقت التشغيل من عناصر Godot 4 الأولية والشيدرز والموجات الصوتية المُصنَّعة.\n\nالمحرك: Godot 4.8 (GL Compatibility).\nلا توجد أي أصول أو فنون أو صوتيات من طرف ثالث.\n\nصُنعت لأجل Ace.",
	"@ending": "سقط زعيم الغوبلن أولاً. ثم الجليد، ثم اللهب، ثم صدى الظل والعاصفة. وفي النهاية الكسوف نفسه.\n\nكنت رتبة E حين انفتحت أول نافذة زرقاء. وأنت الآن تقف على قمة الظلام، وكل ظل أقمته ما زال واقفاً خلفك.\n\nنيو جيم+ مفتوح - أعد أي بوابة على مستوى أعلى: كل مستوى يرفع صحة الأعداء وهجومهم، وترتفع معه كل المكافآت.\n\nتنتهي القصة الأولى هنا. والبوابة التالية تتشكل بالفعل.\n\n[ الفريق ]\nGATES - صُممت وكُتبت وبُنيت لأجل Ace.\nالمحرك: Godot 4.8، GL Compatibility.\nالشخصيات والساحة والمؤثرات وفن الواجهة والصوت والموسيقى أصلية وتُولَّد وقت التشغيل. لا توجد أي أصول أو صوتيات من طرف ثالث.",
	"@squad": "حد الظلال النشطة 2-4 (يزيد مع جيش الظلال)  ·  زر الاستدعاء / الإخفاء يفتح قائمة تختار منها الظلال والبوابة تتوقف مؤقتاً  ·  أسماء ورتب عادي / نخبة / فارس  ·  100 ذهب لكل رتبة  ·  ارتقاء رتبة 4 ثم 7  ·  قيادة الفرقة +8% هجوم لكل مستوى"
}

static func raw(s: String) -> String:
	if RAW.has(s):
		return str(RAW[s])
	return s

static func _ts(s: String) -> String:
	if D.has(s):
		return str(D[s])
	return s

static func _ensure() -> void:
	if not _rx.is_empty():
		return
	for r in R:
		var re: RegEx = RegEx.new()
		if re.compile(str(r[0])) == OK:
			_rx.append([re, str(r[1])])

static func _line(s: String) -> String:
	if s == "":
		return s
	if AR_SPECIAL.has(s):
		return str(AR_SPECIAL[s])
	if D.has(s):
		return str(D[s])
	_ensure()
	for r in _rx:
		var m: RegExMatch = (r[0] as RegEx).search(s)
		if m != null:
			var g: Array = []
			for i in range(1, m.get_group_count() + 1):
				g.append(_ts(m.get_string(i)))
			var tpl: String = str(r[1])
			if g.is_empty():
				return tpl
			return tpl % g
	return s

static func t(s: String) -> String:
	if lang != "ar" or s == "":
		return s
	if _cache.has(s):
		return str(_cache[s])
	var res: String = ""
	if AR_SPECIAL.has(s):
		res = str(AR_SPECIAL[s])
	elif D.has(s):
		res = str(D[s])
	elif s.find("\n") >= 0:
		var parts: PackedStringArray = s.split("\n")
		var out: Array = []
		for p in parts:
			out.append(_line(str(p)))
		res = "\n".join(out)
	else:
		res = _line(s)
	if _cache.size() > 4000:
		_cache.clear()
	_cache[s] = res
	return res

static func line(s: String) -> String:
	if lang != "ar" or s == "":
		return s
	return _line(s)

static func controls_text() -> String:
	if lang == "ar":
		return "اللمس: العصا اليسرى للحركة، هجوم للضرب، مراوغة للانقلاب، والأزرار السبعة أسفل الشاشة تشغّل مهاراتك (أمر يأمر الظلال).\nالكيبورد: WASD أو الأسهم للحركة، SPACE أو J للهجوم، SHIFT أو K للمراوغة، الأرقام 1 إلى 7 للمهارات، ESC أو P للإيقاف المؤقت.\nإيقاف اهتزاز الشاشة يوقف اندفاع عدسة الكاميرا أيضاً، وإيقاف أرقام الضرر يخفي الأرقام الطائرة لسرعة أعلى."
	return "Touch: left stick moves, ATK attacks, DODGE rolls, and the eight buttons along the bottom fire your skills (ORDER commands the shadows).\nKeyboard: WASD or arrow keys move, SPACE or J attacks, SHIFT or K dodges, keys 1 to 7 fire skills, 8 fires the ultimate, 9 fires Frost Nova, ESC or P pauses.\nScreen shake off also turns off the camera FOV punch; damage numbers off hides floating hit numbers for extra speed."

static func credits_text() -> String:
	if lang == "ar":
		return "GATES - لعبة أكشن ثلاثية الأبعاد مستوحاة من Solo Leveling.\n\nالكود والعالم والشخصيات والمؤثرات وفن الواجهة والصوت والموسيقى أصلية وتُولَّد وقت التشغيل من عناصر Godot 4 الأولية والشيدرز والموجات الصوتية المُصنَّعة.\n\nالمحرك: Godot 4.8 (GL Compatibility).\nلا توجد أي أصول أو فنون أو صوتيات من طرف ثالث.\n\nصُنعت لأجل Ace."
	return "GATES - a Solo Leveling inspired 3D action roguelite.\n\nCode, world, characters, effects, UI art, sound and music are original and generated at runtime from Godot 4 primitives, shaders and synthesized sound waves.\n\nEngine: Godot 4.8 (GL Compatibility renderer).\nNo third-party art, audio or assets are bundled.\n\nBuilt for Ace."

static func ending_body() -> String:
	if lang == "ar":
		return "سقط زعيم الغوبلن أولاً. ثم الجليد، ثم اللهب، ثم صدى الظل والعاصفة. وفي النهاية الكسوف نفسه.\n\nكنت رتبة E حين انفتحت أول نافذة زرقاء. وأنت الآن تقف على قمة الظلام، وكل ظل أقمته ما زال واقفاً خلفك.\n\nنيو جيم+ مفتوح - أعد أي بوابة على مستوى أعلى: كل مستوى يرفع صحة الأعداء وهجومهم، وترتفع معه كل المكافآت.\n\nتنتهي القصة الأولى هنا. والبوابة التالية تتشكل بالفعل.\n\n[ الفريق ]\nGATES - صُممت وكُتبت وبُنيت لأجل Ace.\nالمحرك: Godot 4.8، GL Compatibility.\nالشخصيات والساحة والمؤثرات وفن الواجهة والصوت والموسيقى أصلية وتُولَّد وقت التشغيل. لا توجد أي أصول أو صوتيات من طرف ثالث."
	return "The goblin chief fell first. Then the frost, the flame, the shadow's echo and the storm. At the end, the Eclipse itself.\n\nYou were rank E when the first blue window opened. You stand now at the top of the dark, and every shadow you raised is still standing behind you.\n\nNEW GAME+ IS UNLOCKED - run any gate again at a higher level: every NG+ raises enemy health and attack, and every reward rises with it.\n\nThe first story ends here. The next gate is already forming.\n\n[ CREDITS ]\nGATES - designed, coded and built for Ace.\nEngine: Godot 4.8, GL Compatibility renderer.\nCharacters, arena, effects, UI art, sound and music are original and generated at runtime from Godot primitives, shaders and synthesised sound. No third-party art or audio is bundled."

static func squad_help_text() -> String:
	if lang == "ar":
		return "حد الظلال النشطة 2-4 (يزيد مع جيش الظلال)  ·  زر الاستدعاء / الإخفاء يفتح قائمة تختار منها الظلال والبوابة تتوقف مؤقتاً  ·  لكل ظل اسم ورتبة عادي / نخبة / فارس  ·  100 ذهب لكل رتبة  ·  ارتقاء رتبة 4 ثم 7  ·  قيادة الفرقة +8% هجوم لكل مستوى"
	return "Active cap 2-4 (grows with Shadow Army)  ·  SUMMON / DISMISS opens a pick list of your shadows, the gate pauses while you choose, then calls only the chosen ones out of your shadow or sends them back  ·  every shadow gets a name and a Normal / Elite / Knight grade  ·  100 gold per tier  ·  evolve tier 4 then 7  ·  Squad Command +8% ATK per level"

static func _make_serif(weight: int) -> SystemFont:
	# 4.5 typography: the device's generic serif family, no font file bundled in the repo.
	var sf: SystemFont = SystemFont.new()
	sf.font_names = PackedStringArray(["serif", "Noto Serif", "Noto Serif Arabic", "Noto Naskh Arabic", "Roboto"])
	sf.font_weight = weight
	sf.allow_system_fallback = true
	return sf

static func serif_font(heavy: bool = false) -> SystemFont:
	if heavy:
		if _serif_heavy == null:
			_serif_heavy = _make_serif(900)
		return _serif_heavy
	if _serif_font == null:
		_serif_font = _make_serif(700)
	return _serif_font

static func ui_theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font = serif_font()
	return _theme

static func ar_theme() -> Theme:
	return ui_theme()
