# Gates

A 3D action roguelite for Android, built with Godot 4.8 (GL Compatibility renderer) for Ace.

- 4 gates (E goblin, D ice, C fire, B shadow), each with waves of melee and ranged enemies and a boss.
- Third-person 3D combat: touch joystick, attack combos, dodge, six skills with cooldowns, crits, hit flashes, damage numbers, screen shake, hit stop.
- ARISE: kill a boss, tap ARISE, and its shadow rises as a soldier that fights for you (up to 3 active, upgradeable with gold).
- Progression: EXP, levels, STR/AGI/VIT/INT stat points, gear drops with 5 rarities, rank E to S, daily quest + streak, save/load in `user://gates_save.json`.
- 155 hidden easter eggs with a daily hint and an egg log in Settings.

## Builds

Every push to `main` runs `build.yml`, exports arm64 and arm32 debug APKs and publishes them to the rolling `latest` release.

`gauntlet.yml` builds an x86_64 APK and drives it on an Android 13 emulator: boots to the menu, enters the E gate, moves, attacks, kills, reaches the boss, taps ARISE, clears the gate and returns to the hub, with screenshots and a logcat marker check list.

## Layout

- `scripts/Main.gd` game manager: menu, gate waves, boss, ARISE, progression, save.
- `scripts/Player.gd`, `Enemy.gd`, `Shadow.gd`, `Projectile.gd`, `Pickup.gd`: gameplay actors.
- `scripts/Models.gd`: original low-poly characters built from Godot primitive meshes.
- `scripts/UI.gd`, `HudCanvas.gd`, `Bar.gd`: menu, HUD, touch controls and panels.
- `scripts/Fx.gd`: damage numbers and particle bursts.
- `scripts/SaveData.gd`, `Eggs.gd`: persistence and the easter egg table.
