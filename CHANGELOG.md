# Gates CHANGELOG

## 4.9 (vc41) - daily quest failure state, BUILD 7 of the nine-build plan - 2026-12-27
- What changed:
  - The daily quest now has a failure state. When a new day rolls over and the previous daily was left incomplete (not all three objectives done and reward not claimed), the daily is marked failed once (`daily_fail_pending` / `daily_fail_date` in the save, defaults added in SaveData and repaired in the migration). Missed days never stack: one pending failure, one penalty run, however many days passed. A fresh save's first day never fails.
  - Hub card: while the failure is pending the hub shows a DAILY QUEST FAILED System card (top-left) reading NEXT GATE: MAX HP -30% and ULTIMATE SEALED UNTIL THE FIRST BOSS; the QUESTS panel shows the same failed line above the three objectives, so the penalty is never a surprise. Both hide once the penalty run starts. `Main.daily_pen_pending()`.
  - Entering a gate with a failed daily starts that run under the penalty, once only (one run; the pending flag clears as the run starts): max HP down 30% (`Main.run_daily_pen`, x0.7 in `derived_stats`) and the ultimate sealed until the first boss spawns (`Main.ult_sealed`). While sealed the HUD ultimate bar reads ULTIMATE SEALED - UNTIL FIRST BOSS and tapping the bar / key 8 is refused with a toast. The seal lifts when the first boss enters the arena (`_spawn_enemy` is_boss).
  - On entering that penalized gate, a single-line System window notice appears once: "Daily quest failed: max HP -30%, ultimate sealed until the first boss." (flat System tone, one line, EN + AR; `UI.show_system_message` gained an optional wide layout so the line fits on one row).
  - The 4.6 run snapshot carries `daily_pen` and `ult_sealed`, so a resumed penalized run keeps its max HP cut and seal state. Penalty state clears when the run ends (hub return); tutorial practice is never penalized; a fresh app open on a new day detects the rollover at gate entry too (`ensure_daily` called at gate start).
  - `[GATES] DAILY_FAILED`, `[GATES] DAILY_PENALTY`, `[GATES] DAILY_PEN_UNSEAL` debug markers.
  - Version 4.9 / versionCode 41 (project.godot, export_presets.cfg x3, SaveData, UI menu label and Settings info line); Lang.gd EN/AR entries for the failed card, the Quests line, the System line, the sealed ultimate HUD text and the v4.9 Settings line. CHANGELOG 4.8 build line filled.
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/Main.gd, scripts/HudCanvas.gd, scripts/UI.gd, scripts/Lang.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: (run ids and APK sha filled in after the build)

## 4.8 (vc40) - PER stat, BUILD 6 of the nine-build plan - 2026-12-27
- What changed:
  - New stat PER (perception), starting at 5 on new saves and migrating old saves cleanly: existing saves get PER 5 with no stat points lost and no respec (SaveData default fills missing "per"; restore also repairs it).
  - PER raises the lead time before enemy attacks telegraph: `Main.perception_lead_mult()` = 1 + 0.02 per point over 5, capped at +50% (PER 30). Enemy melee wind-ups, boss slam wind-ups (`slam_t`), boss charge wind-ups (`charge_wind`), their telegraph rings and their QTE counter windows all stretch by that multiplier, so the rings appear earlier and the hit lands later (Enemy.gd `_lead_mult()`). Boss cast telegraph rings and charge/slam durations scale with it too. At PER 5 the lead time is unchanged (x1.0).
  - Hidden elites: about a third of elite spawns now arrive veiled (`Enemy.make_hidden_elite`): model, elite ring and HP bar are hidden and the hunter's off-screen arrows, auto-face and shadow targeting ignore them. A veiled elite unveils when it starts striking, when hit, or when the hunter's PER detection radius reaches it (`Main.perception_detect_radius()` = 1.5 m + 0.4 m per PER over 5, capped at 13 m). `[GATES] HIDDEN_ELITE` / `HIDDEN_UNVEIL <reason>` markers.
  - Character panel: PER is listed in `character_text()` (EN and AR) with its live numbers (telegraph lead %, detect radius) and gets its own + PER button alongside + STR / + AGI / + VIT / + INT (`Main.spend_stat` accepts "per"); legend line added. Hub tour card mentions PER.
  - Version 4.8 / versionCode 40 (project.godot, export_presets.cfg x3, SaveData, UI menu label and Settings info line); Lang.gd EN/AR entries for + PER, the legend line and the v4.8 Settings line. CHANGELOG 4.7 build line filled.
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/Main.gd, scripts/Enemy.gd, scripts/HudCanvas.gd, scripts/UI.gd, scripts/Lang.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52027928426 (commit fbdcc4f); Build APK run 52028032578. arm64 gates-arm64-fbdcc4f.apk 28,578,007 B sha256 9e467737470df012006b57c9368917c78f06faddfde6ab653c07cf247847dc2e; arm32 gates-arm32-fbdcc4f.apk 31,510,747 B sha256 66962205f6e41c2e97fa83d22667633f5fbaadb750c56f20ae5903d68e76ccfd

## 4.7 (vc39) - layout, BUILD 5 of the nine-build plan - 2026-12-27
- What changed (layout only; no new systems, screens, files, gameplay, balance, numbers, save or cinematics):
  - Stretch aspect changed from `keep` to `expand` (`project.godot`): the 3D scene now fills the whole display on wider or taller screens instead of being letterboxed.
  - One scaled root (`UI.scaled_root`) holds every UI root (HUD, menu, modal panels, pause, photo mode, rank up, daily quest, level up, result, defeat, ending, story, System message, blessings, tutorial tour card, caption). Every element keeps its absolute pixel position on the fixed 1280x720 design canvas; the root is repositioned and uniformly scaled from the real viewport size and recomputed on viewport resize (signal) and every 0.25 s, so the same relative layout holds at 16:9, 20:9 or any aspect ratio, centred on the safe area.
  - Safe area: `UI._safe_rect()` reads the display safe area (`DisplayServer.get_display_safe_area()` on Android/iOS) and converts it to viewport fractions (handling a portrait/landscape mismatch), so nothing sits under a notch, camera hole, display cutout or rounded corner; the root shifts and scales into the unobscured area when insets exist. Desktop/headless uses the full viewport. QA hook: env `GATES_SAFE_INSET="left,top,right,bottom"` (viewport px) simulates a cutout for screenshots.
  - Full-screen layers cover the whole display: the menu backdrop gradient, damage vignette and fade are sized to the viewport; full-screen dim scrims (modal, pause, photo mode, rank up, daily quest, result, defeat, ending, blessings) and the story letterbox bars stretch to the screen edges past the design canvas.
  - Input: `UI._logical()` is now the inverse of the scaled-root transform (replaces the old out-of-range guess), so hub drag, camera look, joystick, attack, dodge, skills, QTE and ARISE taps hit the same design positions at every aspect ratio; off-screen enemy arrows in `HudCanvas.gd` map through `UI.to_design()`.
  - Version 4.7 / versionCode 39 (project.godot, export_presets.cfg x3, SaveData, UI menu label and Settings info line); Lang.gd EN/AR entry for the v4.7 Settings line. CHANGELOG 4.6 build line filled.
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/UI.gd, scripts/HudCanvas.gd, scripts/Lang.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52025963825 (commit 4432f3f); Build APK run 52026026241. arm64 gates-arm64-4432f3f.apk 28,573,911 B sha256 0337bdac3f8f000bbad3583c09b5774d38e729428d503e062fd6bda7c7dbc37c; arm32 gates-arm32-4432f3f.apk 31,506,651 B sha256 69849bc5841e98a6f18834d1dfad396fd34f2fa87e83b9bb036fb269cd81f4a3

## 4.6 (vc38) - run snapshot: resume a gate wave after the app dies - 2026-12-27
- What changed:
  - New run snapshot file `user://gates_run.json` (temp `user://gates_run.tmp`), written with the same atomic pattern as the save (write temp file, check it parses, swap it in) at the start of every wave of a gate run. Separate file, separate failure: it never opens, writes or deletes `gates_save.json`.
  - Snapshot holds: gate id and name, wave index and wave count, player HP, level, XP, total gold and gold earned this run, temp shadows (each risen temp shadow with kind, position, hp, max_hp, atk, quality, name and tier, plus the queued temp ARISE goblins with kind and position), difficulty, New Game+ level and the mode flags (endless, endless floor and curse, boss rush, tower and floor, challenge mode and its mods).
  - On launch, when a valid snapshot exists, the hub shows a RESUME GATE System window with the gate name (or TRIAL TOWER - FLOOR n / ENDLESS FLOOR n), `WAVE n / m`, and two buttons: RESUME GATE and DISCARD.
  - Resuming restores level, XP, gold, difficulty, New Game+ and mode flags, player HP and temp shadows, then starts that wave from its beginning (that wave's enemies spawn fresh). Works for the 13 gates, Trial Tower floors, Endless floors, Boss Rush, daily/weekly challenges and NG+. Tutorial practice and the extra modes never write a snapshot.
  - The snapshot is cleared on gate clear, on death, on discard, on abandoning the gate and after every Endless/Tower floor clear (the next wave writes a fresh one). A fresh gate start from the hub drops any old snapshot. Corrupt or invalid snapshot files are ignored and deleted; they can never wipe or alter the save.
  - Version 4.6 / versionCode 38 (project.godot, export_presets.cfg x3, SaveData, UI menu label and Settings info line). README and CREDITS updated; Lang.gd gained EN/AR entries for the new prompt.
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/Main.gd, scripts/UI.gd, scripts/Lang.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52024825823 (commit d5acae9); Build APK run 52024896492. arm64 gates-arm64-d5acae9.apk 28,569,815 B sha256 32d9b8c9d7b9cc2d24eb42d26627b3ad3ff7b15b185cbf87a7bdaec1e62d5b04; arm32 gates-arm32-d5acae9.apk 31,502,555 B sha256 27bd0a3e2411781f368151e9b71b75bec5db00ffa20dcf993577ec87a5476447

## 4.5 (vc37) - typography, BUILD 3 of the nine-build plan - 2026-12-27
- What changed (type, weight and contrast only; nothing moved, resized, renamed or removed; no new systems, screens, files, gameplay, balance, numbers, save or cinematics):
  - Serif: Godot `SystemFont` with the device's generic serif family (`["serif", "Noto Serif", "Noto Serif Arabic", "Noto Naskh Arabic", "Roboto"]`, `allow_system_fallback = true`), weight 700, built once in `Lang.serif_font()` / `Lang.ui_theme()` and set as the theme on every UI root (HUD, menu, modal panels, pause, photo mode, result, defeat, rank up, daily quest, level up, ending, story, System message banner, blessings, tour card, caption). No font file is added to the repo.
  - Titles, System windows and body text all use the serif face: Labels, Buttons and canvas-drawn HUD text (`HudCanvas.gd`, `Bar.gd`, `TowerMap.gd` read the theme font) inherit it from their root.
  - 3D text: System screens, gate rank badges, NPC names and bubbles (`Models.make_label`), the selected-gate title (`Main.gd`) and floating damage numbers (`Fx.damage_number`) use the same serif font; the name-plate pill width factor went 0.62 -> 0.68 so bold serif text stays inside it.
  - Bold: base serif is weight 700 everywhere; the numbers that matter take weight 900 through `Lang.serif_font(true)`: HP on the HP bar (`Bar.gd`), HUD gold, menu gold, HUD level line, menu level, the level-up toast line and floating damage numbers.
  - Higher contrast: `TEXT_DIM` 0.55/0.68/0.82 -> 0.72/0.80/0.91 and `TEXT_MAIN` 0.88/0.94/1.0 -> 0.95/0.97/1.0 in `UI.gd`; disabled/locked button text 0.42/0.50/0.58 -> 0.60/0.68/0.78; off toggles 0.58/0.68/0.80 -> 0.74/0.82/0.92; version label 0.48/0.56/0.66 -> 0.68/0.76/0.86; story narrator 0.66/0.74/0.86 -> 0.80/0.86/0.95; photo-mode label alpha 0.75 -> 0.92; HUD skill-slot numbers, lock labels, skill short names, WAIT/cooldown labels, DMG bonus line, ARISE tap line and joystick MOVE label brightened; Trial Tower floor numbers 0.45/0.55/0.65 -> 0.68/0.77/0.88.
  - Stale hint fixed: ultimate tutorial step is now "Tap the ULTIMATE bar to unleash MONARCH'S WRATH." (`Main.gd`) and the HUD highlight reads "TAP THE ULTIMATE BAR  -  KEY 8" (`HudCanvas.gd`) — the bar is neutral, not gold since 4.4. `Lang.gd` gained EN/AR entries for both strings and for the Settings version line.
  - No layout changes; no font size lowered anywhere (a bold-serif width check on every literal label and button shows no single-line string clips its box).
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/Lang.gd, scripts/UI.gd, scripts/HudCanvas.gd, scripts/Bar.gd, scripts/TowerMap.gd, scripts/Fx.gd, scripts/Models.gd, scripts/Main.gd, scripts/SaveData.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52023648173 (commit 5b48f1b); Build APK run 52023711762. arm64 gates-arm64-5b48f1b.apk 28,561,623 B sha256 6260619f9e87aa91c42c68182fad1af7b6cc7bf5d4f20d08772961833b6dde46; arm32 gates-arm32-5b48f1b.apk 31,494,363 B sha256 f25859262f74ae5f30306573b7c64a22731bae459ef3dbe5c9c3144b90762e20

## 4.4 (vc36) - palette, BUILD 2 of the nine-build plan - 2026-12-27
- What changed (colour only; nothing moved, resized, renamed or removed; no new systems, screens, files, gameplay, balance, numbers, save or cinematics):
  - One job per colour, defined as `COL_SYSTEM`, `COL_GATE`, `COL_DANGER` and `COL_CURRENCY` at the top of scripts/UI.gd and referenced in scripts/UI.gd, scripts/HudCanvas.gd and scripts/Bar.gd.
  - Cyan (`COL_SYSTEM`) = the System only: System windows and notification boxes (rank up, daily quest, level up, ARISE, ending, story System box), window borders, corner brackets, dividers, tutorial and hub-tour cards, the ARISE name card.
  - Purple (`COL_GATE`) = gates and portals only: gate menu buttons and the selected gate, gate rank letters, the rank button and rank-up letter, the GATES hub button, ENTER GATE, ENTER TOWER, side-gate START buttons, the portal label, and the ARISE shadow-portal rings.
  - Red (`COL_DANGER`) = danger only, static text and borders only: defeat window border and YOU FELL, the low-health boss bar border, HARD/Nightmare difficulty and BOSS RUSH ON labels, locked/import/abandon/reset warnings. The full-screen damage vignette is no longer red (neutral dark edge, soft fade); no red overlay pulses or flashes.
  - Gold (`COL_CURRENCY`) = currency only: gold counters, activity and reward amounts, shop rows and BUY buttons, forge/evolve/train/army price buttons, reward claims, quest board and archive reward amounts.
  - Everything else uses the existing neutral text and panel greys: section headings, stat points, level and rank headings, tutorial labels, HUD controls, bars, combo counter, QTE, ultimate gauge, ARISE prompt text, story speaker names, settings and accessibility toggles (selected state uses the System border).
  - Bar.gd defaults: neutral fill, System border, dark neutral track; HP, XP and progress bars use the neutral fill, the boss bar keeps the red danger border.
  - Dim grey labels keep their existing values and every recoloured text uses a brighter or equal value.
- Files touched: CHANGELOG.md, README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/SaveData.gd, scripts/UI.gd, scripts/HudCanvas.gd, scripts/Bar.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52022501165 (commit 5783f7d); Build APK run 52022553464. arm64 gates-arm64-5783f7d.apk 28,561,623 B sha256 677151823a0a0cab7dc97898f765cefb67cb16097d4234a566b7d942f4b65c75; arm32 gates-arm32-5783f7d.apk 31,494,363 B sha256 15aaa5ed…

## 4.3 (vc35) - silence pass, BUILD 1 of the nine-build plan - 2026-12-27
- What changed (text only; no new systems, screens, files, gameplay, balance, numbers, save or cinematics):
  - Removed the 14-quote lore tip rotation `Modes.TIPS`, the lobby `TIP:` line and every result-screen quote (`extra_quote()`).
  - Removed panel blurbs that only repeated their title: Activity Hub (2 of 3 lines), Skills, Daily Quests, Challenges, Story Campaign tagline and footer, Trial Tower intro, Extra Modes, Side Gates, Hunter Archive; Story locked System box and gate detail note are one line each.
  - Result screens are numbers only: dropped the "Rewards" header and the "No shadow extracted." line, "for the new record", "the Battlefield of Time closed"; DPS test, survival and time-up results keep their numbers.
  - Quest complete window: one line (`+90 GOLD · +50 EXP · STREAK n`). Level up toast: one line (`LEVEL n · +1 STAT POINT`). Rank up window: new-rank letter + `REWARD: +1 STAT POINT` + tap prompt (from->to line dropped).
  - Tutorial: every control step and its numbers kept; trimmed the explanations that repeat the HUD (attack combo, runes, skill name, weapon swap, break gauge, ultimate, done step) and the hub tour texts to terse lists.
  - Achievement popup was already name + reward only (`ACHIEVEMENT: <name> (+N gold)`); unchanged. Codex story chapters (58) and Hunter Archive texts unchanged.
  - Lang.gd: dropped entries for deleted strings ("Rewards", "No shadow extracted.", "+1 stat point - full restore"), added the `LEVEL n  ·  +1 STAT POINT` rule; squad help is one line in EN and AR.
  - Version 4.3 / versionCode 35 in project.godot, export_presets.cfg (3 presets), SaveData.VERSION, UI menu label and Settings info line. README and CREDITS updated.
- Files touched: CHANGELOG.md (new), README.md, CREDITS.md, project.godot, export_presets.cfg, scripts/Main.gd, scripts/UI.gd, scripts/Modes.gd, scripts/Lang.gd, scripts/SaveData.gd
- No Gauntlet run, no eggs, no Google Play.
- Build: apply run 52021108858 (commit 914b056); Build APK run 52021171266. arm64 gates-arm64-914b056.apk 28,557,527 B sha256 bc6cec553eb4d6be664b9940f3ff521ce686f14c4c0c36badc40cc610634779b; arm32 gates-arm32-914b056.apk 31,494,363 B sha256 0417bbf6...

## 4.2 (vc34) - animation and rig pack (Instinct) - 2026-12-27
- Jointed rig in Models.gd (elbows fore_l/fore_r, knees shin_l/shin_r, weapon on forearm, cape node), knee fold and elbow strike in Anim.gd, shadow record keeps scale+kind, new scripts/Anim41.gd pose blending + cape sway + stride rate wired into Player.gd.
- Files: scripts/Models.gd, scripts/Anim.gd, scripts/Anim41.gd, scripts/Main.gd, scripts/Player.gd, README.md, project.godot, export_presets.cfg
- Apply run 52016823781 (commit 54dc4b186fb96ee040ed496b8f2ef66920e4fad4). Build APK run 52016872449.
- arm64 gates-arm64-54dc4b1.apk 28,561,623 B sha256 0fc60259f3d349de703d54a29a0f0d60efc481ed78b888b039edda9124eac198
- arm32 gates-arm32-54dc4b1.apk 31,498,459 B sha256 25872ef2c894b1f6fb68cc1a255ca019538822d6d958849d2a47a2a551e1d7fc
