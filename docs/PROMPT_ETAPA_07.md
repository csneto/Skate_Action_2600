# Prompt to start Stage 07 — world speed, distance, scrolling road, solar cycle and time

Use this text with any agent that has authorized access to the private GitHub repository. This is a planning prompt, not authorization to implement.

Continue Skate Action 2600 from https://github.com/csneto/Skate_Action_2600. Read AGENTS.md, PROJECT_STATE.md, CURRENT_TASK.md, docs/ROADMAP.md, docs/ETAPA_06_PLANO.md, docs/ETAPA_06_MATRIZ.md, docs/TEST_REPORT_ETAPA_06.md, docs/GAME_DESIGN.md, docs/REQUIREMENTS_MATRIX.md, docs/original/etapa_01/ (93 definitive D01 decisions), docs/TEST_WORKFLOW.md, source and build scripts. Confirm latest main and CI before planning. ROM step06 SHA-256 6dec2e46c3ec0d36ee3b862502dfdd58ec78b31005ebb9f1425f247111f89151, 4096 bytes, `RomEnd=$FCBC`; verify the source is unchanged by documentation-only commits.

Stage 06 is complete and accepted visually by the owner (PRs #6, #8, #9, #10, #11, #12 plus the closure PR). Carry forward: P06-01 (round coins; propose sharing P1 with the obstacle in separate vertical bands, ~68/76 cycles in the street loop, never at obstacle height, HMOVE comb mark on the switch line; revises D01-64, D06-03/04/05 and D01-68), no Atari hardware validation yet (Stage 13), and Stage 06 tests run on Stella 6.7.1 headless while the owner accepts visually on Stella 7.0c with `scripts/test-pr.ps1`.

Budget at start of Stage 07: VBLANK 14.4% margin, overscan 22.9% (static, conservative), street loop 72/76 cycles, HUD loop 73/76, RAM 90/128 bytes (stack uses 6 of the 16 reserved), 830 bytes of ROM free. The Ball is used by the coin until P06-01 is resolved. New per-frame logic goes to the overscan; do not add work to VBLANK without re-running `scripts/audit-vblank.py`.

## Plan for review
1. Report baseline and budgets, then propose the Stage 07 scope from docs/ROADMAP.md: world speed, distance counter and HUD distance, scrolling road and playfield, solar cycle and time. Use the D01 decisions; do not invent IDs. Confirm what is undefined with the owner.
2. Decide P06-01 together with the street kernel changes, since both touch the same loop and the same Ball/P1 resources.
3. Provide decisions D07-xx, an implementation sequence in as few subetapas as safely possible, a RAM/ROM/CPU budget table, a risk register and a C07-xx acceptance matrix with positive and negative cases.
4. Preserve diagnostic/step03/step04/step05/step06 as regression targets and add the new target (build, run, debug, CI, verify-builds). Keep 262 scanlines, 192 visible, 4 KiB without bank switching, 128 bytes RAM and multicolor P0/P1.
5. Working mode agreed with the owner on 2026-12-07: work in larger blocks and merge subetapas when safe; ask for approval only for new decisions or deviations from the approved plan; each PR still carries a visual test script (`scripts/test-pr.ps1 -Pr N`) and the owner confirms visually before merge.

First response requested from the agent: a technical planning proposal for review (not implementation). Do not start Stage 08.
