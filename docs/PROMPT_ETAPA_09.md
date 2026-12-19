# Prompt to start Stage 09 — title, start flow and sound

This is a planning prompt, not authorization to implement.

Continue Skate Action 2600 from https://github.com/csneto/Skate_Action_2600. Read AGENTS.md, PROJECT_STATE.md, docs/ROADMAP.md, docs/ETAPA_08_PLANO.md, docs/ETAPA_08_MATRIZ.md, docs/TEST_REPORT_ETAPA_08.md, docs/GAME_DESIGN.md, docs/REQUIREMENTS_MATRIX.md, docs/original/etapa_01/, docs/TEST_WORKFLOW.md, the source and the scripts. Confirm latest main and CI before planning.

Baseline: ROM step08 SHA-256 f125b7e4eececed437c633af10a9a10a1de437c9facfe410fb59c553d071bfde, 4096 bytes, `RomEnd=$FF60`. Only 154 bytes of ROM free at the end (reserve is 410), RAM 111/128. The owner reaffirmed 4 KiB without bank switching (D07-16), so the plan must start with a ROM budget and say what gets optimised or what is left out. Timing: VBLANK 13.8% and overscan 13.2% margin; lines 29..101 are a full sky kernel (sun, clouds, mountains, house, repositioning).

## Plan for review
1. Scope from docs/ROADMAP.md and the D01 decisions: title/introduction, credits, start and restart flow, audio events (jump, coin, crossing, impact, extra life, outcomes, last five seconds D01-59). Confirm what is undefined; do not invent IDs.
2. Deliver decisions D09-xx, a short sequence of PRs, a RAM/ROM/CPU budget, risks and a C09-xx acceptance matrix with positive and negative cases.
3. Keep all earlier targets as regressions and add step09 (build, run, debug, CI, verify-builds, test-pr).
4. Owner mode: larger blocks, approval only for new decisions or deviations, a visual test script in every PR, quick tests during the PRs and the full battery at the end of the stage, merge only with explicit authorization.

First response: a technical planning proposal in Portuguese. Do not start implementing and do not start Stage 10.
