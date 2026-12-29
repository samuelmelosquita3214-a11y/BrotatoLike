# BrotatoLike

A Brotato-inspired top-down survivor, version 0.1.0, made with Godot 4.6
(GL Compatibility renderer).

## Concept

You start in the middle of a 1152 by 648 window and live through waves of
enemies. Each wave lasts 60 seconds. Enemies walk in from just outside the
edges of the screen and chase you. The only weapon aims at the nearest enemy
and fires on its own. There is no separate fire button.

Defeated enemies award experience and gold. Experience raises your level.
The first level needs 10 XP, and each later threshold is the previous one
multiplied by 1.4. Each level-up pauses the run and offers three free upgrades;
if one XP reward crosses several thresholds, the choices are queued. When the
wave timer reaches zero, every enemy is removed, the wave number increases,
and a shop offers three upgrades drawn at random. You can buy any you can
afford, then continue. There is no win condition. Later waves spawn faster
and scale enemy health and damage.

If your health reaches zero the run ends. The death screen shows the wave,
your level, and your gold. Play Again reloads the scene, which resets the
run through `GameState.reset()`.

### Enemies

The spawn interval starts at 2.0 seconds and drops by 0.1 seconds per wave,
with a floor of 0.3 seconds. The first spawn of a wave waits 1.5 seconds.
Each spawn rolls a type:

| Type | Chance | Speed | Base health | Base damage | XP | Gold |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Speeder | 20% | 160 | 15 | 8 | 3 | 1 |
| Tank | 12% | 45 | 80 | 20 | 15 | 5 |
| Ranged | 13% | 68 | 24 | 6 | 7 | 3 |
| Normal | 55% | 80 | 30 | 10 | 5 | 2 |

Health is multiplied by `1 + wave * 0.15` and damage by `1 + wave * 0.10`.
Each enemy has a 0.5-second contact cooldown. Ranged enemies try to keep 165–275 px from the player and fire a light projectile every 2.4 seconds while the player is 120–420 px away. Enemy projectiles expire after 3.2 seconds and are limited to 24 active instances. The player also receives 0.70 seconds of global invulnerability after a hit, preventing multiple nearby enemies from applying damage simultaneously.

### Player and shop

Starting stats live on the `GameState` autoload: 100 max health, speed 200,
damage 15, fire rate 1.0, critical chance 5%, bullet speed 400, armour 0, and XP and gold
multipliers of 1.0. Incoming damage is reduced by armour, but at least 1
damage always gets through. After taking a hit, the player is invulnerable for
0.70 seconds. Health is clamped at zero and the death event fires only once. Position is clamped 18 pixels in from each edge
of the window.

The shop draws three entries from this pool. The labels are the ones shown
on the buttons.

| Label | Stat | Change | Cost |
| --- | --- | ---: | ---: |
| +25 Max HP | `max_health` | +25, and current health rises by 25 up to the new maximum | 8 |
| +5 Damage | `damage` | +5 | 10 |
| +0.3 Fire Rate | `fire_rate` | +0.3 | 12 |
| +5% Critical Chance | `critical_chance` | +0.05 (5 percentage points), capped at 75% | 9 |
| +30 Speed | `speed` | +30 | 6 |
| +2 Armor | `armor` | +2 | 8 |
| +80 Bullet Speed | `bullet_speed` | +80 | 7 |
| +20% XP | `xp_mult` | +0.2 | 5 |
| +20% Gold | `gold_mult` | +0.2 | 5 |

A button is disabled when you cannot afford it. A bought upgrade cannot be
bought again in that shop.

Circles are drawn in code. There are no sprite or audio files.

## Controls

Movement supports keyboard/gamepad and a virtual joystick on touch screens. On
touch devices, press and drag on the left 55% of the screen; the stick appears
under the finger and supports analog movement. Keyboard defaults remain the
arrow keys and gamepad D-pad/left stick. WASD is not bound.

| Input | What it does |
| --- | --- |
| Arrow keys | Move |
| Gamepad D-pad or left stick | Move, through the built-in `ui_left`, `ui_right`, `ui_up`, and `ui_down` actions |
| Touch screen | Press and drag on the left 55% of the screen to move with the virtual joystick |
| (none) | The weapon fires by itself at the nearest enemy, and only while an enemy exists |
| Mouse click or touch tap | Shop upgrades, level-up choices, Continue to Wave, and Play Again |

Shop, level-up, and death screens use standard Godot `Button` controls.
Keyboard and gamepad focus is set for the first level-up choice, but not for
the shop or death-screen buttons.

## Accessibility notes

**Input options.** Movement supports the built-in `ui_left`, `ui_right`, `ui_up`, and `ui_down` actions plus a virtual joystick on touch screens. On touch devices, press and drag on the left 55% of the screen. Arrow keys and gamepad D-pad/left stick are also supported; WASD is not bound. The weapon fires automatically; there is no fire button to press. Active projectiles are capped at 80, and projectiles leaving the visible arena are cleaned up. Shop and death-screen buttons accept pointer/touch activation; keyboard and gamepad focus is not configured for those screens.

**Colour reliance.** The HP counter in the HUD changes colour as health falls: white above 60%, orange between 30% and 60%, and red below 30% (`scenes/game/Game.gd`). The numeric HP value is always shown alongside the colour change, so the information is not conveyed by colour alone. Enemy types and the player are distinguished by circle size and fill colour; there is no text label or shape variation for enemy type in-game.

**Flashing.** When the player takes damage, the player circle flashes red for 0.15 seconds (`scenes/player/Player.gd`). The flash is brief and confined to the player circle. Players sensitive to flashing effects should be aware of this.

**Text size.** Rendered font sizes: HUD labels 18 px, shop title 26 px, shop upgrade buttons 17 px, death screen title 56 px, death info 21 px. Sizes are set in code and do not scale with operating-system accessibility settings. The engine default font is used throughout.

**Audio.** There is no audio. No sounds or music play at any point.

## Run

1. Install Godot 4.6. `project.godot` declares the 4.6 feature tag. The
   check in this repository uses Godot 4.6.3 stable, the latest 4.6
   maintenance release.
2. Open this folder in the Godot project manager (`project.godot`).
3. Press F5, or run `scenes/game/Game.tscn`. That scene is the main scene.

There are no extra packages and no assets to import by hand.

## Build

There is no `export_presets.cfg`, so this repository does not export a
binary. The build check is a headless import, which scans the project and
loads scripts, followed by a two-frame boot of the main scene.

With Godot 4.6.3 on your `PATH`:

```bash
godot --headless --path . --import --quit
godot --headless --path . --quit-after 2
```

Godot can print a script error and still exit 0. Treat any `SCRIPT ERROR`,
`Parse Error`, `Compile Error`, or `Failed to load script` line as a failed
build. A headless editor import may also print `ERROR: Malformed message!`
from the debug adapter. That line is not a script failure.

GitHub Actions runs import, boot, and headless logic tests on pull requests
and pushes to `master` or `feat/mobile-survival-stability`. See
[`.github/workflows/build.yml`](.github/workflows/build.yml).

## Layout

```
project.godot              Godot 4.6 project, main scene, GameState autoload
scenes/game/               Wave loop, shop, death screen, HUD
scenes/player/             Movement, health, armour
scenes/enemies/            Chase, ranged attacks, and four enemy types
scenes/weapons/            Auto-fired weapon and bullets
scripts/GameState.gd       Run stats, XP, gold, and the upgrade pool
scripts/logic/              Pure wave, shop, XP, and touch-input rules
tests/unit/                 Headless unit tests for gameplay rules
```

## Licence

MIT. See [MIT Licence](LICENSE).


### Enemy crowd movement

Enemies gently steer away from nearby enemies while continuing to pursue the player. This reduces visual stacking in dense waves without changing their configured movement speed. The active enemy cap remains 30 pending Android performance measurements.


Enemy defeat is guarded against duplicate reward grants: once an enemy reaches zero health, later hits are ignored while it is removed from the scene.


Enemy crowd separation samples nearby enemies at a 0.12-second interval to reduce repeated group scans. Enemies also flash briefly when hit to make damage readable without extra particle nodes.


The automatic weapon caches its nearest target for up to 0.18 seconds, refreshing immediately if that target dies or becomes invalid. The target-cache policy has dedicated unit tests.


Projectiles use swept physics queries during physics updates to reduce missed hits at high speeds. The movement and lifetime boundary rules have dedicated unit coverage.


### Critical hits

The weapon has a 5% base critical-hit chance. Critical hits deal 1.75× damage and are shown with a larger orange-red projectile. The shop and level-up upgrade pool includes a +5 percentage-point critical chance upgrade. Critical chance is capped at 75%.


Critical chance upgrades disappear from both the shop and level-up choices once the 75% cap is reached. Applying the upgrade is also clamped, so repeated or externally supplied upgrades cannot exceed the cap.
