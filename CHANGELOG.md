# Gates CHANGELOG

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
- Build: (run ids and APK sha filled in after the build)

## 4.2 (vc34) - animation and rig pack (Instinct) - 2026-12-27
- Jointed rig in Models.gd (elbows fore_l/fore_r, knees shin_l/shin_r, weapon on forearm, cape node), knee fold and elbow strike in Anim.gd, shadow record keeps scale+kind, new scripts/Anim41.gd pose blending + cape sway + stride rate wired into Player.gd.
- Files: scripts/Models.gd, scripts/Anim.gd, scripts/Anim41.gd, scripts/Main.gd, scripts/Player.gd, README.md, project.godot, export_presets.cfg
- Apply run 52016823781 (commit 54dc4b186fb96ee040ed496b8f2ef66920e4fad4). Build APK run 52016872449.
- arm64 gates-arm64-54dc4b1.apk 28,561,623 B sha256 0fc60259f3d349de703d54a29a0f0d60efc481ed78b888b039edda9124eac198
- arm32 gates-arm32-54dc4b1.apk 31,498,459 B sha256 25872ef2c894b1f6fb68cc1a255ca019538822d6d958849d2a47a2a551e1d7fc
