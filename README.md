# Gates

A 3D action roguelite for Android, built with Godot 4.8 (GL Compatibility renderer) for Ace.

- 7 gates (E goblin, D ice, C fire, B shadow, A storm, S eclipse, and the S+ Monarch's Trial unlocked after the ending), each with waves of enemies and a boss with its own model and attacks (slam, frost nova, charge, blink + adds, storm ring, gold summons).
- Third-person or first-person 3D combat: touch joystick, attack combos, dodge, seven skills with cooldowns, crits, soft hit tints, damage numbers, screen shake, hit stop.
- Temp ARISE: every fallen enemy can be raised mid-gate as a temporary shadow soldier (up to 2 at once, this run only). Fell a gate boss, tap the ARISE prompt, and its shadow rises permanently as a soldier that fights for you (up to 3 active, upgradeable with gold).
- Pause: pause button or the Android back button opens a real pause (the gate freezes) with settings and abandon. Back in the hub closes panels, then exits.
- Graphics presets for low-end phones: LOW (glow, shadows, particles off, 65% resolution), MEDIUM (glow and particles, 85%), HIGH (everything, 100%). Glow, shadows and particles can also be toggled one by one, with a separate resolution slider (50-100%).
- No harsh flashes: hits use a slow dark vignette and a soft tint; prompts are steady, never strobing.
- Progression: EXP, levels, STR/AGI/VIT/INT stat points, gear drops with 5 rarities and a spare-gear inventory with slot icons (equip, sell or forge to +5), rank E to S with a rank-up System window, seven upgradeable skills in a skill ledger with level pips, shadow squad screen (pick, rest, upgrade, Squad Command) where each shadow keeps the look of the gate it came from, a daily quest board with progress bars and streak, 30 achievements with progress counters, a combo counter, save/load in `user://gates_save.json`, one-tap save backup and restore, and a first-run tutorial overlay.
- Difficulty select (Normal / Hard / Nightmare, scaled enemies and rewards) and an Endless mode with floor scaling, a boss at the end of every floor and a saved best floor.
- Boss entrances: a short cinematic camera on each boss, a warning banner and a ring pulse before the fight starts.
- Hit feel: crit rings, directional hit sparks, blade arcs, extra combo rings, soft vignette only (no harsh flashes).
- Sound: every hit, crit, skill, ARISE, boss roar, menu tap and reward is a synthesized sound, plus a dark ambient loop; SFX and music volume sliders in Settings.
- First-person view can show a blade and arm viewmodel (BLADE) or stay clean.
- Animation pass (1.4): per-combo attack swings (overhead chop, horizontal sweep, rising finisher with a hop) with anticipation, strike and follow-through, glowing slash arcs, idle breathing, turn banking, a dodge tuck, enemy wind-up ground rings and recoil on hit, boss cast poses, ground cracks and pillars on slams, ARISE rise animation (ground crack, light pillar, arms-out claw out of the ground), skill VFX bursts for Ruler's Hand, Dash, Bloodlust and Monarch's Domain, a soft stealth dissolve, a System level-up window, animated panels, banners, toasts, rank-up letter pop and a gentle camera FOV punch on big hits (still no harsh flashes).
- Boss second phase: every boss enrages at half health (steady ground ring, darker glow, faster casts and movement).
- Gear sets and loot beams (1.5): each rarity is a named set (Iron, Steel, Arcane, Dragon, Monarch); wearing 3 pieces of the same set gives +12% ATK and HP, shown in the gear panel. The selected spare item now shows its stat difference against what you have equipped, and gear drops shine with a soft rarity-coloured beam.
- Boss health bar with quarter segments and an ENRAGED tag in phase two; off-screen enemy arrows around the edge of the screen point to enemies outside the view.
- Boss Rush and endless curses (1.6): a BOSS RUSH toggle drops you straight onto the gate boss for 25% extra rewards, and every endless floor rolls a curse (FRAGILE, SWARM, FRENZY, ONSLAUGHT or LEECH) shown on entry.
- Arena life: ambient weather per gate (snow in the ice gate, embers in the fire gate, drifting motes and ash elsewhere) and steady floor hazards - frost fields that slow you in the D gate, lava pools that burn in the C gate.
- Shadow Command and shadow animations (1.7): a seventh skill, Shadow Command, orders every shadow to leap onto an enemy and fight harder and faster for a few seconds, while staggering enemies near you. Shadows now pounce from range with an airborne lunge and landing shockwave, wind up their strikes with a slash arc, lean and bank into their run, scan around when idle, and raise their weapons with a pulsing mark while commanded.
- Codex and profile record (1.8): a CODEX panel tells the story in eight chapters that unlock as you clear gates, from the Awakening to the First Monarch, alongside a profile record of gates cleared, enemies and bosses felled, deaths, gold earned, shadows extracted and shadow kills, best combo, endless best floor, achievements, eggs found and time spent in gates.
- Options, accessibility and keyboard (1.9): an OPTIONS panel toggles screen shake (also the FOV punch), floating damage numbers, vibration, an FPS cap (30 / 60 / 120) and Auto Quality, which drops to LOW when the frame rate stays under 23 FPS. Keyboard controls work too (WASD or arrows to move, SPACE or J to attack, SHIFT or K to dodge, 1-7 for skills, ESC or P to pause), and the panel lists both touch and keyboard controls.
- Final chapter and New Game+ (2.0): clearing the S-rank Eclipse gate plays the ending - THE SYSTEM ACKNOWLEDGES ITS MONARCH - with the epilogue, the credits and the closing title screen, and unlocks NEW GAME+ (levels 1 to 9): every gate can be replayed at a higher NG+ level, each level adding +35% enemy health, +25% enemy attack and +30% rewards, with its own clears, achievements, profile lines and eggs. The ending text and credits also live in the CREDITS window. Two new achievements (New Game Plus, The Monarch), a NG+ tag on the gate HUD, and NG+ clears in the profile record.
- Monarch's Wrath and the gear forge (2.1): every hit, crit and kill charges a gold ultimate gauge (the ULT button on the right side of the HUD, or key 8). At 100% it unleashes MONARCH'S WRATH - a wide shockwave that hits and slows everything around you, heals you a little and commands every shadow to strike harder for a few seconds. The gear panel gains a FORGE button that spends gold to raise a spare item up to +5 (each level adds 10%, and the name shows +1 to +5). The S+ MONARCH'S TRIAL gate opens once you have cleared the S-rank Eclipse gate (or reached New Game+): three waves mixing Gate Brutes (slow, heavy, big ground slams) and Gate Casters (three-shot volleys) before The First Monarch, a gold-crowned boss who summons brutes and casters and mixes novas with slams. A new story chapter (The First Monarch), three new achievements (The First Monarch, Wrath Unbound, Master Smith - 30 total), a profile line for ultimates and 300 hidden eggs.
- Daily and Weekly Challenges (2.2): the hub shows a DAILY CHALLENGE and a WEEKLY CHALLENGE button. Each day (and each week) picks a gate and a fixed set of modifiers from the date itself - GLASS CANNON, SWARM, FRENZY, BRUTAL, IRON HIDE, HUNTER'S FURY, SWIFT, GOLD RUSH, STONE SKIN - so every hunter gets the same run. Clearing it the first time pays bonus gold and EXP (120 gold / 90 EXP daily, 400 gold / 300 EXP weekly); every run is scored from kills, best combo and speed, and the best score for today / this week is saved and shown on the menu.
- Shadow evolution (2.2): permanent shadows can evolve once they reach tier 4 (ELITE) and again at tier 7 (ASCENDANT). Each evolution costs gold, raises attack by 50%, makes the shadow bigger with a gold halo and crown, gives it more health and - at the final form - lets its hits cleave nearby enemies. The squad panel has an EVOLVE button and shows each shadow's evolution and next requirement.
- Arabic UI (2.2): the Settings panel has a LANGUAGE button that switches the whole game to Arabic with right-to-left text: menus, HUD, panels, story chapters, quests, achievements, skills, toasts, banners, challenges and all 316 egg hints. Arabic mode uses the phone's own Arabic system font, so nothing extra is bundled.
- Animation polish (2.2): a second blade trail arc on every swing, dodge afterimage rings, a landing shock ring, footstep dust while running, evolving shadows get a pulsing gold aura, and evolved shadows glow brighter.
- 316 hidden easter eggs with a daily hint and an egg log in Settings.

## Builds

Every push to `main` runs `build.yml`, exports arm64 and arm32 debug APKs and publishes them to the rolling `latest` release.

`gauntlet.yml` builds an x86_64 APK and drives it on an Android 13 emulator: boots to the menu, enters the E gate, pauses and resumes, moves, attacks, kills, raises a temp shadow, reaches the boss, taps ARISE, clears the gate and returns to the hub, with screenshots and a logcat marker check list.

## Layout

- `scripts/Main.gd` game manager: menu, hub, gate waves, boss, ARISE, temp ARISE, pause, settings, graphics presets, camera, progression, daily quests, achievements, save.
- `scripts/Audio.gd`: synthesized sound effects, ambient loop and volume control.
- `scripts/Player.gd`, `Enemy.gd`, `Shadow.gd`, `Projectile.gd`, `Pickup.gd`: gameplay actors.
- `scripts/Models.gd`: original low-poly characters built from Godot primitive meshes.
- `scripts/UI.gd`, `HudCanvas.gd`, `Bar.gd`: glossy menu, HUD, touch controls, shared settings view, pause box, panels.
- `scripts/Fx.gd`: damage numbers, particle bursts, hit sparks and shock rings (scaled by the quality setting).
- `scripts/Icon.gd`: small original gear slot icons drawn from canvas primitives.
- `scripts/SaveData.gd`, `Eggs.gd`: persistence and the easter egg table.
- `scripts/Lang.gd`: the English/Arabic text layer (exact dictionary + pattern rules, right-to-left support, system Arabic font).
