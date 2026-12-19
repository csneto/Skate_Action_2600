# Prompt to start Stage 10 — integration and optimisation

This is a planning prompt, not authorization to implement.

Continue Skate Action 2600 from https://github.com/csneto/Skate_Action_2600. Read AGENTS.md, PROJECT_STATE.md, docs/ROADMAP.md, docs/ETAPA_09_PLANO.md, docs/ETAPA_09_MATRIZ.md, docs/TEST_REPORT_ETAPA_09.md, docs/original/etapa_01/, docs/TEST_WORKFLOW.md, the source and the scripts. Confirm latest main and CI before planning.

Baseline: ROM step09 SHA-256 21b7136c20f1d5f37f97b80b042cc251184973ee3eacb6e7edeedfecd47772b7, 4096 bytes, 32 bytes free, RAM 112/128. Margins: VBLANK 13.8%, overscan 7.8% (static worst path).

## Plan for review
1. Check CA-MVP-01..48, TC01..18 and RNF01..20 against evidence; list gaps.
2. Carried debts: ROM and overscan margins below 10%, 10,000 consecutive frames per scenario, 30-minute run with restarts, RESET under Stella, hardware.
3. Deliver decisions D10-xx, a short sequence of PRs, risks and a C10-xx matrix. Do not relax a limit or cut a game element without asking the owner.

First response: a technical planning proposal in Portuguese. Do not start implementing and do not start Stage 11.
