# Release readiness plan — Android commercial candidate

Status: planning baseline, not a release certification.

This document defines the quality gates required before this repository can be described as
ready for public distribution or sale. A passing editor import or headless boot is necessary,
but never sufficient for a commercial release.

## 1. Current verified baseline

The current project metadata identifies Godot 4.6, the GL Compatibility renderer, a 1152×648
logical viewport, and `scenes/game/Game.tscn` as the main scene. The project has a single
`GameState` autoload.

The existing stability branch adds a central active-population guard and changes pause handling
for shop and defeat overlays. Its configured population value is provisional. It has not been
measured on the target phone.

The repository documentation currently describes a desktop-first control path and states that
there is no Android export preset. Therefore, Android readiness is not established.

## 2. Release gates

A release candidate must pass every applicable gate below. Record the engine version, device,
OS version, build identifier, date, tester, test steps, and result for each run.

### Gate A — project integrity
- Project opens in the exact pinned stable Godot version without import or parse errors.
- Main scene starts from a clean launch and can be closed cleanly.
- No missing resources, invalid node paths, orphaned signal connections, or unexpected
  runtime errors appear in logs.
- Project settings, input actions, autoloads, and main-scene references are reviewed.
- Debug-only code and temporary assets are removed or explicitly justified.

### Gate B — mobile interaction and layout
- All primary actions are reachable with touch; no action depends exclusively on hover,
  keyboard focus, or a mouse.
- Touch targets have comfortable spacing and do not overlap.
- Interface remains legible in the supported portrait/landscape orientation(s).
- Safe areas, cutouts, system bars, and different aspect ratios are checked.
- UI remains usable at the smallest supported display size and with larger system text where
  the platform permits it.
- Back navigation has a predictable result and does not accidentally discard progress.
- Paused overlays remain interactive while the underlying simulation is paused.
- Repeated taps cannot trigger duplicate purchases, duplicate dialogs, or repeated transitions.

### Gate C — settings and accessibility
- Settings are explicit, persistent, and resettable.
- Audio controls, vibration controls, text scale, reduced-motion option, and language selection
  are provided when those features exist in the build.
- Important information is not communicated by colour alone.
- Contrast and text legibility are checked in bright and dim environments.
- Focus order and screen-reader labels are reviewed for supported controls.
- Motion and flashing effects have a reduced-motion alternative.
- Every setting has a sensible default and a visible explanation.

### Gate D — persistence and lifecycle
- User settings survive process termination and device restart.
- Save data uses a version field and has a documented migration strategy.
- Missing, malformed, or older save data fails safely without a crash.
- Saving is atomic where practical: interrupted writes must not corrupt the only valid save.
- App pause, resume, backgrounding, and OS process recreation are tested.
- A reset option clearly explains what data it resets and asks for confirmation when destructive.

### Gate E — performance and reliability
- Establish a repeatable baseline on the minimum supported device.
- Measure frame-time percentiles, memory, startup time, thermal behaviour, and battery impact.
- Profile representative low-load and high-load scenes; do not infer performance from editor FPS.
- No unbounded node/resource growth during a long session.
- No recurring allocations or expensive full-scene scans are introduced without profiling.
- Test at least 30 minutes of continuous use and repeated pause/resume cycles.
- Define acceptance thresholds before testing. Recommended initial targets are a stable
  30 FPS floor on the minimum device, no sustained frame-time spikes, and no out-of-memory
  termination; tighten these after collecting device measurements.
- Test low-memory conditions and graceful recovery from interrupted sessions.

### Gate F — compatibility and packaging
- Create and review an Android export preset using the intended package identifier.
- Pin minimum and target Android API levels according to current store requirements.
- Verify app label, version name/code, icon, splash screen, orientation, permissions, and ABI.
- Request only permissions that are essential and explain their use.
- Build a signed release artifact; keep signing credentials out of source control.
- Verify install, launch, upgrade-over-previous-version, and uninstall behaviour.
- Check that no debug export, test endpoint, or development secret is included.
- Test on the minimum supported Android version and at least one newer version.

### Gate G — quality assurance
- Maintain automated tests for pure rules and data transformations.
- Add integration tests for scene startup, navigation, pause/resume, settings persistence,
  save/load, and failure recovery.
- Run the complete test suite on every pull request.
- Keep a reproducible manual test checklist for hardware-only cases.
- Every bug has severity, reproduction steps, expected result, actual result, and evidence.
- No open blocker or critical issue is allowed in a release candidate.
- Re-test fixes and run regression tests for adjacent features.

### Gate H — store and commercial readiness
- Confirm ownership/licensing of all code, fonts, sounds, images, icons, and other assets.
- Include third-party notices and the applicable software licence.
- Prepare store description, feature list, screenshots captured from the actual release build,
  age/content rating answers, support contact, and privacy disclosures.
- Publish a privacy policy if required by the distribution platform or data practices.
- Accurately disclose analytics, crash reporting, ads, purchases, and data collection.
- Verify all store declarations against the actual binary and SDK behaviour.
- Prepare a support and update process, crash triage process, and rollback plan.
- Do not claim compatibility, performance, or features that have not been tested.

## 3. Test matrix template

| Area | Environment | Procedure | Pass condition | Evidence |
| --- | --- | --- | --- | --- |
| Clean install | Minimum Android device | Install release build and launch | Installs and reaches first usable screen | Device, OS, build, log |
| Relaunch | Minimum Android device | Force close and relaunch | No crash; expected state restored | Log and notes |
| Background/resume | Android device | Background for 1, 5, and 15 minutes | Returns safely without broken UI/state | Video/log |
| Rotation/aspect | Each supported layout | Exercise all primary screens | No clipped or unreachable controls | Screenshots |
| Touch | Smallest supported screen | Tap every interactive control | Correct action; no accidental double action | Checklist |
| Settings | Android device | Change, close, relaunch, inspect | Values persist correctly | Before/after |
| Save recovery | Test copy of save data | Test missing/invalid/old data | Safe fallback or migration | Logs |
| Long session | Minimum Android device | Run 30-minute session | No crash, runaway memory, or severe degradation | Performance capture |
| Upgrade install | Previous release + candidate | Install candidate over previous | User data handled as documented | Build IDs |
| Store package | Signed release artifact | Inspect package and permissions | Identity, signing, permissions all correct | Export report |

## 4. Evidence policy

Use these labels in project updates:
- **Implemented:** code or configuration is present in the repository.
- **Static-reviewed:** source was inspected, but not executed.
- **Automated-tested:** a named test command completed successfully; include its output or CI run.
- **Device-tested:** tested on a named physical device and OS version; include measurements.
- **Release-approved:** every required release gate has evidence and no blocker remains.

Never upgrade a status label without evidence. A PR being mergeable is not a test result.
A headless boot is not a mobile usability test. A successful APK export is not proof of store
compliance or commercial quality.

## 5. Current known gaps

At the time this plan was added:
- Android touch-first interaction has not been demonstrated.
- Android export preset and signed release artifact have not been verified.
- Target-device performance measurements are unavailable.
- Persistence/lifecycle behaviour has not been validated on Android.
- Store assets, privacy declarations, and release support process are not approved.
- The provisional population cap is not a device benchmark.

## 6. Release decision

Do not publish or sell a build until all release gates are either passed or explicitly marked
not applicable with a written rationale. The release owner must review the evidence bundle and
approve the exact signed binary that will be uploaded.
