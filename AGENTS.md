# Instructions for agents — Skate Action 2600

Start here on every new agent/session. Project owner: Carlos Silva Neto. Repository: csneto/Skate_Action_2600 (private until the project closed; the owner asked on 2026-12-23 to make it public, see the guide to all phases in docs/FASES_DO_PROJETO.md). Goal: port the author's 2011 ASCII C++ Skate Action v1.7 to the original Atari 2600, not a remake for a modern platform.

## Read before coding
1. [PROJECT_STATE.md](PROJECT_STATE.md) and [CURRENT_TASK.md](CURRENT_TASK.md): actual integration state.
2. [docs/ROADMAP.md](docs/ROADMAP.md): current execution order, dependencies, next-stage gates.
3. [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md): recovered approved rules, implemented overrides and unresolved questions.
4. [docs/REQUIREMENTS_MATRIX.md](docs/REQUIREMENTS_MATRIX.md): historical requirements, known coverage and gaps.
5. [docs/original/BASELINE_ORIGINAL.md](docs/original/BASELINE_ORIGINAL.md), [sprite catalog](docs/original/SPRITES_ORIGINAIS.md), [source inventory](docs/original/README.md): historical reference, not literal port specification.
6. [docs/ETAPA_05_MATRIZ.md](docs/ETAPA_05_MATRIZ.md), [final test report](docs/TEST_REPORT_ETAPA_05.md), [test workflow](docs/TEST_WORKFLOW.md), [environment](docs/ENVIRONMENT.md), then inspect source, scripts and CI.
7. [docs/ETAPA_10_MATRIZ.md](docs/ETAPA_10_MATRIZ.md): final acceptance state; [docs/PROMPT_ETAPA_10.md](docs/PROMPT_ETAPA_10.md) is history.

Precedence: explicit subsequent owner decisions > accepted current stage reports > approved design recoverable here > historical original > proposed future roadmap. DELIVERY_SUMMARY.md and IMPLEMENTATION_SUMMARY.md are historical snapshots; their pending merge/test statements are obsolete. Do not treat proposed designs as approved or fill missing D01 decisions by invention. The definitive Stage 01 package (D01-01–93, CA-MVP, TC, RNF) is imported verbatim in docs/original/etapa_01/ and is normative where the summaries here differ.

## Working rules
- Windows native, VS Code, DASM 2.20.16, Stella 7.0c, PowerShell, Git; Codex/Copilot or another agent may implement/review. No Docker/WSL required. 6502/6507 assembly, NTSC, ROM 4096 bytes without bank switching, RAM 128 bytes including stack. Preserve multicolor P0, 262 lines, 192 visible, stable graphics. TIA/RIOT resources are constrained; no framebuffer or dynamic allocation.
- At start: git status, git fetch origin, inspect main and latest CI; do not overwrite unrelated changes. Current validated ROM is step09 (SHA-256 a049db8fc0db71b5873d0528b5ae2e637b97cdbe127abef8bfbb4422154a82d1, pinned in verify-builds.ps1 with all earlier targets). Source and accepted targets remain regression references.
- One stage at a time: plan and decisions for owner review; only implement after explicit approval. Create feature branch, keep previous targets, add explicit build/run/debug targets, matrix and test report. Conventional Commits, PR, review and explicit merge authorization; confirm post-merge CI, sync local main, update state/changelog and write next-stage prompt. Do not auto-start the next stage.
- Never claim tests, physical hardware compatibility, merge or local sync without evidence. Record failures and deferred criteria, not just passing tests. Preserve accepted gameplay unless owner approves changes. Do not silently expand cartridge size, change TV standard or modify scope.
- Use 300 consecutive frames per directed timing scenario for current incremental acceptance, with stepWhile and negative control; final MVP stability target remains 10,000 frames per scenario and 30 minutes continuous (subject to original archive reconciliation). Keep 16 bytes stack reserved and seek ~10% ROM/CPU headroom. Distinguish kernel from full VBLANK budget.
- No credentials, tools, generated build directories, or executable originals committed by default. Historical originals may be archived separately once accessible and checked. The repository visibility is the owner's decision (private during development, public after the owner's request of 2026-12-23).

- Test scope (owner request, 2026-12-18): during intermediate work and PRs run only a few quick, basic checks (build, hashes, audit and a few directed cases); leave the complete battery for the final version. This overrides the per-PR full runs described above.

- Speed and difficulty (owner rule, 19/12/2026): the scenery speed depends only on the skater's horizontal position (three zones). Difficulty comes from each day's shorter clock, which forces the player to ride faster (further right), and, since the owner's request of 20/12/2026 (D10-01), from a shorter gap between obstacles per day class (32, 32, 24, 16, 8 px) and the barricade spans the whole street (D10-05). Do not raise barricade share or scroll speed per day without the owner asking.

## Reproducible commands (Windows PowerShell from repository root)
```powershell
git status --short
git fetch origin
git log -1 origin/main
powershell -NoProfile -File .\scripts\setup-tools.ps1
powershell -NoProfile -File .\scripts\verify-builds.ps1
powershell -NoProfile -File .\scripts\build.ps1 -Target step05
powershell -NoProfile -File .\scripts\run.ps1 -Step05
powershell -NoProfile -File .\scripts\run.ps1 -Step05 -Debugger
python scripts/test-step05-stella.py
python scripts/audit-vblank.py build/step05/step05.bin build/step05/step05.sym
```
Tools: scripts/setup-tools.ps1 downloads DASM/Stella into ignored .tools/ and verifies ZIP and executable SHA-256. DASM: set DASM_PATH or use .tools/dasm/expanded/dasm.exe; verify identity from scripts. Stella launcher and Python harness accept STELLA_PATH (default .tools/stella/expanded/Stella-7.0c/Stella.exe). Python standard library required for harness. Build before running (launcher rebuilds only when BIN missing). CI double-builds targets and verifies historical hashes, not interactive Stella. Preserve BIN/LST/SYM hashes, state/log/PNG evidence where practicable.

Stage 05 debts closed in subetapa 06.0 (2026-12-07): historical regression by owner-approved hash equivalence (docs/REGRESSION_CLOSURE_STEP05.md) and static VBLANK proof (docs/AUDIT_VBLANK_STEP05.md: limit met, only 1.9% margin after the 06.2 timer-criterion correction, so new logic must not be added to VBLANK; step06 moved Update to the overscan). Stage 06 (coins, score, lives, HUD) is complete: subetapas 06.0-06.6 merged (PRs #6, #8-#12), closure in the 06.7 PR; see docs/ETAPA_06_MATRIZ.md. Owner mode since 2026-12-07: larger blocks, approval only for new decisions or deviations; each PR keeps a visual test script. Stage 07 is complete (target step07, `python scripts/test-step07-stella.py`; see docs/ETAPA_07_MATRIZ.md; ROM reserve below 10% is carried to Stage 08). The ROM stays 4 KiB without bank switching (D07-16). Stage 08 is complete (target step08, `python scripts/test-step08-stella.py`; see docs/ETAPA_08_MATRIZ.md; 154 ROM bytes free). Stage 09 (title, sound, RESET fix; target step09, `python scripts/test-step09-stella.py` and `python scripts/test-sound.py`; see docs/ETAPA_09_MATRIZ.md; 32 ROM bytes free) is closed when its third PR is merged. Stage 10 (balance, long runs) is complete in PR #24 (`python scripts/test-longrun.py`; see docs/ETAPA_10_MATRIZ.md; 24 ROM bytes free). Only the physical hardware validation (Stage 13) is pending.
