# Skate Action 2600 — execution roadmap

Updated 2026-12-07 for agent transfer. Current stage numbering follows actual GitHub work: the Stage 01 archived plan separated jump and obstacles (its Stage 06), now delivered together in Stage 05; original Stage 07 coins corresponds to current Stage 06. The recovered Stage 00 roadmap already used current stages 00–10. The exact final 00–14 roadmap is unavailable from its ZIP; below is the proposed operational sequence, not a claim of identical historical titles. Retain completed scope; approve each future stage before implementing.

| Stage | State | Deliverable / exit gate |
|---|---|---|
| 00 | COMPLETED (historical) | Original recovery and RF01–20; static baseline and sprite catalogue recovered in docs/original |
| 01 | COMPLETED (historical; archive import pending) | Approved design/architecture, 93 decisions, criteria; partial working design recovered, exact archive still needed |
| 02 | COMPLETED | Windows tooling, ROM diagnostics, reproducible build/CI, corrected RAM initialization |
| 03 | COMPLETED | Multicolor P0 graphical foundation, 2LK, NTSC timing |
| 04 | COMPLETED | Character movement, pose cadence, boundaries, Stella regression |
| 05 | INTEGRATED / outstanding technical checks | Jump, obstacles, collisions, recovery; PR #5 and CI accepted; see report |
| 05.1 | DOCUMENTATION HANDOFF (partial archive recovery) | AGENTS, baseline, sprite catalog, working spec, roadmap, Stage 06 prompt, open archive recovery documented |
| 06 | DONE pending closure PR merge (06.0–06.6 merged; see ETAPA_06_MATRIZ) | Coins/collection, points, BCD score, lives, HUD; integrate without breaking timing |
| 07 | COMPLETED (PRs #14–#17 plus closure; see ETAPA_07_MATRIZ, ROM reserve pending) | World speed, distance, scrolling road/PF, solar cycle and time, original-like scenery, "$" coin |
| 08 | COMPLETED (PRs #19–#20; see ETAPA_08_MATRIZ, ROM reserve pending) | House/arrival, mountains, day transitions, shorter days, game-over conditions |
| 09 | COMPLETED (PRs #21–#23; see ETAPA_09_MATRIZ) | Title/intro, reset/start flow, audio; retain gameplay performance |
| 10 | COMPLETED (PR #24; see ETAPA_10_MATRIZ) | Integration, balance, long-run emulation tests (10,000 frames x 7 and 30 min) |
| 11 | DONE with Stage 10 (owner-led balance in PR #24) | Playtesting, balance, usability, edge cases; owner approves changes |
| 12 | DONE: release candidate tag after merge | Release candidate, repeat complete tests and audit ROM/RAM/stack/cycles |
| 13 | DONE (owner accepted the PAL-M test, 2026-12-23) | Physical Atari 2600 hardware validation (historical Stage 13 reference); document platform and observed differences. Booted and played on a Brazilian PAL-M console via Harmony; sound, FIRE and gameplay OK; day transitions and a long session OK (7 days played in a row, untimed); game starts with both FIRE and the console start/RESET switch |
| 14 | DONE (v1.0.0, owner sign-off 2026-12-23) | Final release and archive, reproducible tagged build, documentation and owner sign-off |

## Stage-by-stage instructions
### 06 — Coins, collection, score, lives, HUD
Start with [PROMPT_ETAPA_06.md](PROMPT_ETAPA_06.md). First resolve or explicitly carry forward both Stage 05 technical debts and recover exact Stage 01 decisions if possible. Design Ball coin, shared PF color, deterministic spawn/collection, nonduplicated crossing/collection points, three-byte BCD score, extra lives and impact events, regional HUD kernel. Verify 40/100 coin values, 80/20 type selection, ground-only collection, life loss once per impact, 3 starting lives and extra lives at 2000 with cap 5. Confirm unspecified point/overflow/game-over policies. Keep earlier targets unchanged; add step06 build/run/debug/test. Test RAM/stack/cycle/timing budgets, 300 frames per scenario and negative controls. User accepts plan and merge.

### 07 — Motion, distance, road, sun
Dependency: stable HUD/coin/life kernel. Plan a fixed-point accumulator for 15/20/30 units/s based on X (thresholds to confirm), consistent frame-clock and spawn distance independent of rendering. Implement 1000-unit distance, 60-s first-day timer, road center marking scroll, horizon and four time-based sky states, sun lookup table. Integrate distance/time HUD with resource budgets. Test at each speed, transition boundary, timer rollover, scrolling wrap, color/position, obstacle/coin interaction and 262 scanlines. Do not implement full arrival/day progression before stage 08 approval.

### 08 — House and progression
Dependency: stable distance/time. House at 100 units remaining; stop generation as specified, let existing objects behave under approved policy; define entrance hitbox and priority vs dusk/last life. Day transition retains score/lives; duration decreases 5 s to floor 40; increase obstacle density and barricade proportion within agreed bounds. Define restart/game-over states and RESET behavior. Test early/on-boundary/late arrival, sunset, last life, multiple days, carry-over and timer floor, no duplicate awards or soft-locks. Confirm no changes to core jump unless approved.

### 09 — Intro and sound
Dependency: stable game state machine. Plan title, credits, start/restart controls and audio events for jump, coin, crossing/impact/extra life and outcomes as approved; allocate TIA audio and timing without destabilizing video. Test held FIRE/RESET, transitions, sound prioritization and silence/reset behavior. Title/score layout and asset choices require owner review.

### 10 — Optimize and integrate
Audit 4 KiB/128-byte budget, stack reservation, worst-case cycles including VBLANK, all visible kernels, page crossing, RIOT timer, game-state transitions. Resolve carried technical debt. Reconcile exact RNF/CA/TC archive. Run automated builds and exhaustive Stella regression plus 10,000 consecutive frames per representative scenario with active detection and negative control; 30-minute continuous MVP test and restarts. No silent relaxation of constraints. If original limits cannot be met, present tradeoffs to owner.

### 11 — Playtest / balance (proposed)
Play complete sessions across difficulty levels, evaluate readability, timing, obstacle fairness, coin reachability, score/lives, speed and day progression; record reproducible defects and owner-approved balance decisions. Preserve baseline until approved. Repeat all impacted tests.

### 12 — Release candidate (proposed)
Freeze approved features; review source/license/provenance, clean checkout/build, reproducible SHA, complete matrix, memory and timing report; store compact test evidence and instructions, prepare immutable RC tag only after approval. Do not declare physical compatibility from emulation.

### 13 — Physical hardware
Use actual NTSC Atari 2600 and compatible cartridge/test hardware if available and owner-authorized. Validate boot/reset, joystick/FIRE, timing/display, sprite artifacts, audio, long play and day transitions. Record hardware/revision, ROM SHA, observations and any differences; lack of hardware remains a blocker for physical sign-off, not a fabricated pass.

Record of 2026-12-23 (owner report): ROM v1.0.0 (`a049db8fc0db…`) ran on a Brazilian PAL-M Atari 2600 with a Harmony cartridge and a Philips TV. Sound, joystick/FIRE and gameplay were normal. Colours appeared hue-shifted, as did commercial NTSC cartridges on the same console, and the owner corrected them on the console, with no ROM change. The owner also played through 7 days in a row (day transitions and a long untimed session, no problem reported). The game also started normally from the title with both FIRE and the console's start/RESET switch. The console is PAL-M rather than NTSC, so formal owner sign-off for Stage 13 is still pending.

### 14 — Final release (proposed)
Resolve or explicitly accept remaining defects; publish release/tag and reproducible BIN plus checksums, source and instructions in private repo as authorized. Archive final decision log, matrix, test evidence, known limitations, credits and licensing decision. Do not redistribute original executables or third-party tools without review.

## Common gate for every future stage
Plan first; stable decision IDs + traceability + measurable acceptance matrix; get approval; feature branch; preserve previous accepted ROMs and hashes; implement only stage scope; double builds and CI plus directed Stella controls/negative timing; review and fix blockers; record evidence and deferred items; PR and explicit merge authorization; post-merge CI, local sync, updated docs and prompt for next stage. Do not automatically begin next stage. See AGENTS.md.


Project closed on 2026-12-23: the owner accepted the physical test on a Brazilian PAL-M console as sufficient for Stage 13 and signed off ROM v1.0.0 (`a049db8fc0db…`). A test on an NTSC console was not done and was not required by the owner.
