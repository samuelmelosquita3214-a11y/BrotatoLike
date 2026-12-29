# Stability patch — mobile survival baseline

## Changes in this branch

- Added a central live-enemy cap of 30 in `WaveRules.MAX_LIVE_ENEMIES`.
- Added the pure `WaveRules.can_spawn(active_count)` predicate and unit coverage for below-cap, at-cap, and over-cap cases.
- Applied the cap in `Game._spawn_enemy()`, so a full arena does not instantiate additional enemies.
- Paused the scene tree while the between-wave shop is open. The shop CanvasLayer uses `PROCESS_MODE_ALWAYS` so its buttons remain interactive while the game is paused.
- Resumed the scene tree when the next wave starts.
- Paused the scene tree after player defeat and made the game-over CanvasLayer process while paused, preserving the restart button.
- Added a 0.70-second player-wide invulnerability window after a successful hit, preventing a crowd of overlapping enemies from draining all health in the same instant.
- Made player death idempotent and clamped health at zero so duplicate collision callbacks cannot emit multiple death events.
- Extracted armor and hit-gating rules into a pure script with six headless unit tests.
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
- Verify that simultaneous enemy contact respects the 0.70-second global hit cooldown and that the brief red damage flash remains visible.

Do not treat the 30-enemy cap as a verified hardware benchmark until those device tests have been completed.
