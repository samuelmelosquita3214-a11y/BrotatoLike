# Stability patch — mobile survival baseline

## Changes in this branch

- Added a central live-enemy cap of 30 in `WaveRules.MAX_LIVE_ENEMIES`.
- Added the pure `WaveRules.can_spawn(active_count)` predicate and unit coverage for below-cap, at-cap, and over-cap cases.
- Applied the cap in `Game._spawn_enemy()`, so a full arena does not instantiate additional enemies.
- Paused the scene tree while the between-wave shop is open. The shop CanvasLayer uses `PROCESS_MODE_ALWAYS` so its buttons remain interactive while the game is paused.
- Resumed the scene tree when the next wave starts.
- Paused the scene tree after player defeat and made the game-over CanvasLayer process while paused, preserving the restart button.
- Added a game-over guard to avoid creating duplicate defeat overlays.

## Why the cap is 30

Thirty is a conservative initial configuration for profiling, not a measured Moto G53 limit. The final safe value must be established on the target phone while monitoring frame time, active physics bodies, draw calls, and memory. Test 20, 30, and 40 active enemies on device before raising the cap.

## Validation

The existing GitHub Actions workflow imports the Godot project, boots the main scene headlessly, and runs the unit test suite with Godot 4.6.3. This branch adds unit tests for the population cap.

A successful headless CI run does not prove Android performance. The following still require a real Android build and device test:

- Virtual joystick movement is implemented; touch interaction, screen scaling, and shop taps still require physical Android validation.
- Android export preset, export templates, and signing configuration.
- Frame-time and memory profiling on the Moto G53 5G.
- Longer play sessions covering multiple waves, shop transitions, level-up choices, defeat, and restart.

Do not treat the 30-enemy cap as a verified hardware benchmark until those device tests have been completed.


## Projectile budget and cleanup

- Added a hard cap of 80 live projectiles. Weapon firing is skipped while the cap is reached, avoiding unbounded projectile-node growth during high fire-rate builds.
- Clamped effective weapon fire rate to 0.25–8.0 shots per second so invalid or extreme upgrade values cannot create a zero/near-zero firing interval.
- Projectiles now join a dedicated group and are removed when they leave the visible viewport plus a 48 px margin, in addition to their existing lifetime timeout.
- Added six pure unit tests for projectile budget and fire-rate bounds.

## Manual validation still required

- Stress-test dense enemy waves with high fire-rate upgrades and verify the active projectile count never exceeds 80.
- Verify bullets still hit enemies correctly and disappear at arena edges on desktop and Android aspect ratios.
- Measure frame time and memory on the target Android device; the cap is a conservative guard, not a device benchmark.


## Enemy crowd movement

- Enemies now blend direct pursuit of the player with a small separation steering force from nearby enemies inside a 38 px radius. This reduces exact overlap and makes crowds less visually stacked while preserving the original enemy speed.
- The steering calculation is isolated in `EnemyMovementRules.gd` and covered by six deterministic tests (pursuit, speed bound, separation, symmetry, zero speed and zero target).
- The current implementation scans the active enemy group per enemy physics tick. With the existing 30-enemy cap this is bounded, but it still needs profiling on the target phone before increasing the cap.


## Enemy defeat safety

- Enemy damage now clamps health at zero and ignores negative damage.
- Defeated enemies enter an idempotent dead state before rewards are granted. Further hits cannot award duplicate XP or gold while the node is waiting for deletion.
- Added six pure unit tests covering living/dead state and damage boundaries.


## Enemy crowd scan and hit feedback

- Enemy neighbour positions are now refreshed every 0.12 seconds rather than rescanned on every physics frame. Steering still updates every physics frame using the cached local offsets. This reduces repeated scene-group queries, at the cost of slightly stale separation data between refreshes.
- Enemies briefly flash white for 0.09 seconds when hit, then restore their type color. This gives immediate damage feedback without spawning particles or additional nodes.
- This is a bounded-work optimization, not a measured performance result. Profile with a full 30-enemy arena on the target Android device before changing the cap or refresh interval.


## Weapon target caching

- The automatic weapon now reacquires the nearest enemy at most once every 0.18 seconds instead of scanning the complete enemy group on every shot.
- The cached target is reacquired immediately when it becomes invalid or is marked dead. With no available target, the empty result is also cached until the refresh interval expires, avoiding a scan on every firing attempt.
- The policy is isolated in `scripts/logic/TargetingRules.gd` and covered by six unit tests in `tests/unit/test_targeting_rules.gd`.
- This reduces repeated target searches at high fire rates, but may aim at a target that is no longer the nearest for up to 0.18 seconds. Validate feel and CPU cost in a real Godot run before tuning.


## Continuous projectile collision

- Projectiles now advance in `_physics_process` and use a swept ray query from the current position to the next physics position. This detects enemy bodies along the full segment and reduces tunneling at high projectile speeds.
- The query excludes the player so shots do not immediately collide with the character they originate from. It only considers physics bodies, not other areas.
- Projectile lifetime and movement-step calculations are isolated in `ProjectileRules.gd`, with five additional unit tests for travel distance and lifetime boundaries.
- This changes collision handling from `Area2D.body_entered` to a per-projectile physics ray query. Profile with the 80-projectile cap on target hardware; verify collisions against all enemy types and confirm no unintended hits on other physics bodies.


## Critical-hit progression

- Added a base critical chance of 5% to player stats and a shop/level-up pool upgrade that adds 5 percentage points for 9 gold.
- Weapon shots roll critical status once at creation. Critical damage uses a 1.75x multiplier and is rounded to an integer; critical projectiles use a larger orange-red visual marker.
- Critical chance is clamped between 0% and 75%, and the damage helper preserves zero damage as zero. The pure rules are covered by seven unit tests, including deterministic seeded rolls and boundary handling.
- The shop rules suite now checks the nine-entry upgrade pool and verifies that a run reset restores the 5% default.
- This is a first balance pass. Validate actual critical frequency, readability on small screens, and upgrade economy during a full run before tuning values.


## Critical chance cap and deterministic combat rolls

- Critical chance is capped at 75% when an upgrade is applied, not only when a shot is rolled.
- The critical chance upgrade is filtered out of both shop offers and level-up choices after the cap is reached, preventing wasted purchases and dead choices.
- Supplying a seeded random-number generator to the critical roll no longer consumes the global random stream. This keeps deterministic combat tests isolated from unrelated game randomness.
- Added tests for cap filtering, below-cap availability, clamped application, and global RNG isolation. These tests are authored but still require execution with Godot 4.6.3.


## Ranged enemy and projectile budget

- Added a fourth enemy archetype with a distinct cyan outline. It keeps a preferred distance band from the player and repositions when the player gets too close or far away.
- Ranged enemies fire a low-speed projectile only within a defined range, with a 2.4-second cooldown and an initial 1.1-second delay. Base damage is lower than the standard contact enemy.
- Enemy projectiles use a swept ray query, exclude enemy bodies, and only damage the player group. They expire after 3.2 seconds, are removed outside the viewport, and have a separate hard cap of 24.
- Updated the spawn distribution to 20% speeder, 12% tank, 13% ranged, and 55% normal.
- Added deterministic unit coverage for ranged movement spacing, firing range, cooldown, and updated spawn distribution.
- The new projectile collision path and actual encounter balance still require Godot runtime and Android device validation. The 24-projectile budget is a guardrail, not a measured Moto G53 benchmark.

- Wave transitions now clear both player and enemy projectile groups before opening the shop, preventing a delayed enemy shot from carrying into the next wave.
