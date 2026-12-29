# Mobile UX and interaction specification

Status: implementation specification. Items in this document are not represented as completed
features unless the repository contains code and test evidence for them.

## Product goals

1. A first-time player understands the basic controls without reading a long manual.
2. Every essential action is available through touch.
3. The interface remains readable on compact Android displays.
4. The game can be paused, resumed, configured, and exited predictably.
5. Settings and progress behave consistently across app restarts.
6. Feedback is clear without relying only on colour, sound, or motion.

## Screen map

### Main menu
Required elements:
- Play / Continue, depending on whether a valid session exists.
- Settings.
- How to Play.
- Credits and third-party notices.
- Version/build identifier in a low-emphasis footer.

Acceptance:
- The first actionable control receives a sensible initial focus where keyboard navigation
  is supported.
- Buttons have visible pressed, focused, disabled, and loading states.
- Repeated taps cannot start multiple sessions.
- The menu fits the smallest supported viewport without scrolling for primary actions.

### First-run tutorial
Use short, skippable steps:
1. Explain the primary movement interaction.
2. Identify the main HUD information.
3. Explain how pause and settings work.
4. Show how to return to the main menu safely.

Acceptance:
- Each step contains one concept.
- Tutorial can be skipped and replayed from How to Play.
- Completion is stored in settings, not mixed into temporary session state.
- Instructions use concise Portuguese by default and are localizable.

### In-session HUD
Information hierarchy:
- Primary status: health and current objective/time.
- Secondary status: current stage/wave and progression.
- Supporting status: currency and other run information.

Acceptance:
- Keep labels and numeric values visible at common aspect ratios.
- Use icons only when their meaning is clear; pair unfamiliar icons with labels.
- Keep the interactive pause target away from system gestures and screen edges.
- Do not cover the main play area with persistent panels.
- Provide text alternatives for colour-coded status.

### Pause panel
Required actions:
- Resume.
- Settings.
- How to Play.
- Return to Main Menu, with a confirmation if session progress will be discarded.

Acceptance:
- The simulation remains paused while the panel is open.
- UI controls continue to process while paused.
- Opening the panel repeatedly does not create duplicate layers.
- Resume closes the panel and restores the prior state exactly once.

### Settings
Recommended groups:
- Display: supported orientation and interface scale.
- Audio: master/music/effects sliders, only if audio is implemented.
- Controls: touch sensitivity/layout options, only if relevant controls exist.
- Accessibility: reduced motion, text scale, high contrast, vibration toggle.
- Language: language selection.
- Data: reset tutorial and reset local data, with clear confirmation.

Acceptance:
- Every setting has a default, validation range, and persistence rule.
- Settings changes preview immediately where safe.
- Resetting settings is distinct from deleting saved progress.
- Unsupported options are not shown as active controls.

### Results / session summary
Show a concise summary of the completed session and provide:
- Retry.
- Main Menu.
- Optional details view.

Acceptance:
- Results are generated once per session.
- Reopening the results view does not duplicate rewards or records.
- Any personal-best record is written atomically and versioned.

## Touch interaction rules

- Use generous touch areas; aim for at least 48 dp logical touch targets where practical.
- Separate destructive actions from common actions.
- Avoid placing essential buttons at gesture-navigation edges.
- Support touch cancellation and pointer exit without accidental activation.
- Prevent multi-touch from activating the same action twice.
- Provide immediate visual feedback after every accepted tap.
- Respect Android back navigation consistently.
- Do not use tiny text-only links as the sole way to perform important actions.

## Layout and scaling

- Use containers and anchors rather than fixed pixel positions for primary UI.
- Define a minimum supported viewport and test it explicitly.
- Keep critical content inside safe areas.
- Test both 16:9 and tall phone aspect ratios.
- Avoid hard-coded panel widths that exceed narrow screens.
- Support interface scaling without clipping labels or buttons.
- Keep HUD layout stable when numbers gain digits.

## Accessibility baseline

- Text contrast must be checked against the actual rendered background.
- Never convey a critical state through colour alone.
- Provide a reduced-motion mode for nonessential animation.
- Avoid rapid flashing and unnecessary camera motion.
- Ensure all buttons have meaningful accessible names.
- Keep focus order logical for keyboard, controller, and assistive navigation where supported.
- Localize all player-facing strings through a central translation workflow.
- Verify Portuguese punctuation, accents, pluralization, and text expansion.

## UI architecture recommendations

- Build reusable scenes/components for buttons, panels, dialogs, and setting rows.
- Keep UI state separate from temporary session state.
- Prefer signals for communication between UI and game/session controllers.
- Centralize navigation so only one modal/panel of a given class can be active.
- Use explicit states for menu, active session, paused, results, and settings.
- Make state transitions idempotent: calling the same transition twice must not duplicate work.
- Use theme resources for typography, spacing, colour, and component states.
- Avoid generating large UI trees every frame; construct on demand and release cleanly.
- Keep all visible strings out of logic scripts where practical.

## Manual usability review

For each screen, ask a tester who has not seen the project to:
1. Identify the primary action without coaching.
2. Complete the task using touch only.
3. Explain the meaning of each important status indicator.
4. Pause and resume without losing the current session.
5. Change one setting and confirm it persists after relaunch.
6. Find the help instructions and return to the session.

Record completion, time, errors, and any moment of confusion. Fix repeated confusion before
adding decorative polish.
