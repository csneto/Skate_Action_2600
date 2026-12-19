# Prompt to start Stage 08 — house, arrival, days and difficulty

This is a planning prompt, not authorization to implement.

Continue Skate Action 2600 from https://github.com/csneto/Skate_Action_2600. Read AGENTS.md, PROJECT_STATE.md, docs/ROADMAP.md, docs/ETAPA_07_PLANO.md, docs/ETAPA_07_MATRIZ.md, docs/TEST_REPORT_ETAPA_07.md, docs/GAME_DESIGN.md, docs/REQUIREMENTS_MATRIX.md, docs/original/etapa_01/, docs/TEST_WORKFLOW.md, the source and the scripts. Confirm latest main and CI before planning.

Baseline: ROM step07 SHA-256 30fa0e67e1bc34b8d6499aa92e6a5dcbad39a9c5cccff343dcd2f34ea0c5b076, 4096 bytes, `RomEnd=$FEA8`. About 354 bytes of ROM free (below the 410-byte reserve), RAM 107/128. The owner reaffirmed 4 KiB without bank switching (D07-16), so the plan must start with a ROM budget and say what gets optimised. The Ball is free again; the coin is a "$" on P1 that alternates with the obstacle (D07-26). Street is light gray (D07-25). Arrival currently stops the world and shows "UFA CHEGUEI!" (D07-23).

## Plan for review
1. Scope from docs/ROADMAP.md and the D01 decisions: house at 100 units remaining, stop of generation, entrance, day transition keeping score and lives, 5 s less per day with a floor of 40 s, more obstacles and barricades. Confirm with the owner what is undefined; do not invent IDs.
2. Deliver decisions D08-xx, a short sequence of PRs, a RAM/ROM/CPU budget, risks and a C08-xx acceptance matrix with positive and negative cases.
3. Keep all earlier targets as regressions and add step08 (build, run, debug, CI, verify-builds, test-pr).
4. Owner mode: larger blocks, approval only for new decisions or deviations, a visual test script in every PR, merge only with explicit authorization.

First response: a technical planning proposal in Portuguese. Do not start implementing and do not start Stage 09.
