# Prompt to start Stage 10 — integration and optimisation

This is a planning prompt, not authorization to implement.

Continue Skate Action 2600 from https://github.com/csneto/Skate_Action_2600. Read AGENTS.md, PROJECT_STATE.md, docs/ROADMAP.md, docs/ETAPA_09_PLANO.md, docs/ETAPA_09_MATRIZ.md, docs/TEST_REPORT_ETAPA_09.md, docs/original/etapa_01/, docs/TEST_WORKFLOW.md, the source and the scripts. Confirm latest main and CI before planning.

Baseline: ROM step09 SHA-256 76620eaaf970493f4f12ab68ce106a0cc0147dc39deb32057bd9f8c045381291, 4096 bytes, 39 bytes free, RAM 112/128. Margins: VBLANK 13.8%, overscan 6.6% (static worst path).

## Plan for review
1. Check CA-MVP-01..48, TC01..18 and RNF01..20 against evidence; list gaps.
2. Carried debts: ROM and overscan margins below 10%, 10,000 consecutive frames per scenario, 30-minute run with restarts, RESET under Stella, hardware.
3. Deliver decisions D10-xx, a short sequence of PRs, risks and a C10-xx matrix. Do not relax a limit or cut a game element without asking the owner.

First response: a technical planning proposal in Portuguese. Do not start implementing and do not start Stage 11.
