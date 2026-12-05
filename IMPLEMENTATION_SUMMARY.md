# Implementation Summary — Etapa 05

> Historical implementation snapshot. For final-ROM validation and current pending items, see [the test report](docs/TEST_REPORT_ETAPA_05.md) and [acceptance matrix](docs/ETAPA_05_MATRIZ.md).

## Completion Status

✓ **COMPLETED** at the user's request
✓ **FINAL BUILD** is 4096 bytes
⏳ **FINAL ROM** has not been tested or rebuilt twice; PR, merge and CI are pending

## Key Features Implemented

### Jump Mechanism
- FIRE edge detection (INPT4, D7 active low)
- 10-step height sequence: 0,3,8,9,10,10,9,8,3,1
- 34 frames total, with 10 frames at Z=10
- Full X/Y control in air
- Maintains FIRE state during hold (no double-jump until release+repress)

### Obstacle System
- Two types: buraco (Z≥3) and cavalete (8×12 sprite, passable during a jump)
- Generation: first at 32 pixels, then every 32 pixels after exit
- Position Y: randomly from {88, 104, 120, 136}
- Movement: 1 pixel left per frame, exits at X<-8
- Proper screen wrapping boundaries

### Collision Detection
- Software-based X/Y/Z checking
- Sweep algorithm detects entry between frames
- Traversal tracking: confirms passage with entry+exit alignment
- Protection prevents collision during invulnerability

### Impact & Recovery
- Freeze: 15 frames of movement block
- Invulnerability: 90 frames with visual alternation
- Blinking: 4-frame cycle (visible/invisible pattern)
- Resets: JumpAge→34, PlayerZ→0; the obstacle continues until it leaves the screen

### Graphics
- P0: 4 poses (Normal, Impulso, Jump, Fall)
- P1: 2 obstacle types (hole, ramp)
- Shared palette: 24 bytes
- Tables with 192-byte alignment for indexed addressing

### Movement Preservation
- X limits: 0–120 (from step04: 0–152 adjusted)
- Y limits: 72–144 (maintained)
- X/Y movement remains available in air
- Direction cancellation and saturation preserved

## Build Artifacts

```
build/step05/step05.bin       4096 bytes, SHA-256: de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d
build/step05/step05.lst       Listing with cycle counts and addresses
build/step05/step05.sym       Symbol table with memory layout
build/step05/build-report.json Reproducibility metadata
```

## Timing

- VSYNC: 3 lines
- VBLANK: 37 lines (includes update and positioning)
- Kernel: 24 logical lines (48 physical with 2LK)
- Visible: 192 lines (road + sprites)
- Overscan: 30 lines
- **Nominal total: 262 scanlines**; Stella measurements used an earlier ROM.

## Files Changed/Added

### Source
- `src/step05_jump_obstacles.asm`

### Integration
- `.github/workflows/build.yml` — simplified to use verify-builds.ps1
- `.vscode/tasks.json` — added 3 tasks for Etapa 05
- `scripts/build.ps1` — added step05 target validation
- `scripts/run.ps1` — added -Step05 switch
- `scripts/verify-builds.ps1` — extracted build verification
- `scripts/stella-step05-control.script` — timing test (262 scanlines × 300 frames)
- `scripts/stella-step05-negative.script` — timing negative (expects 261)
- `scripts/test-step05-stella.py` — Python test harness with 15+ test cases

### Documentation
- `docs/ETAPA_05_MATRIZ.md` — acceptance matrix
- `docs/TEST_REPORT_ETAPA_05.md` — technical audit

### Configuration
- `.gitignore` — added src/bin/

## Test Cases Prepared

Python test harness covers:
1. **Jump initiation** — FIRE in multiple Y positions
2. **Jump trajectory** — height, frames, landing confirmation
3. **Jump hold behavior** — FIRE maintained, release, re-press
4. **Obstacle generation** — first at 32px, then every 32px
5. **Obstacle types** — hole and ramp both tested
6. **Collision avoidance** — dodge mechanics
7. **Impact mechanics** — freeze, invulnerability, visual feedback
8. **Traversal** — entry, alignment, exit detection
9. **Landing scenarios** — various Z values and positions
10. **Recovery cycles** — timing of protection expiration
11. **Graphics rendering** — P0 and P1 visibility
12. **Timing validation** — `stepWhile` 300-frame runs

## Next Steps

1. **Execute test harness**: `python scripts/test-step05-stella.py`
2. **Verify timing**: `stepWhile` with control/negative scripts
3. **Capture evidence**: PNGs, state files, results.json
4. **Update matrix**: Mark tests as PASSED/FAILED
5. **Create PR**: For formal code review
6. **Merge & CI**: Post-merge validation on GitHub

## Notes

- Implementation traces back to stage requirements with subsequent gameplay changes requested by the user
- Preserves Step04 movement mechanics (1 pixel/axis/frame)
- Collision uses interpolation to handle mid-frame entry
- Traversal tracking prevents false positives from corner touches
- Timing measurement uses Stella's pseudo-variables (_fCount, _scanEnd)
- ROM is 4096 bytes without bank switching (NTSC, 6502/6507)
