# Original reference archive — recovery inventory (2026-12-07)

The files in this directory are recovered historical documentation, separate from the current implementation. BASELINE_ORIGINAL.md and SPRITES_ORIGINAIS.md were recovered from the author's prior project files as full text; ROADMAP_ETAPA_00.md is the original early roadmap. Historical prompts, when present, are not active execution instructions. The original game's baseline is Skate Action v1.7, 20 May 2011.

## Stage 01 archive — imported 2026-12-07
`Skate_Action_2600_Etapa_01_Final.zip` was supplied by the owner and verified against the recorded SHA-256 `5c09cba5c0d4c8144bfe7256c2ee1bbf7a570fe091d7dc24768d6467785a3edc`. Its Markdown files (all 93 D01 decisions, RNF01–20, CA-MVP-01–48, TC01–18, architecture, memory budget, risks, approved roadmap 00–14) are preserved verbatim in [etapa_01/](etapa_01/), including its `reference_etapa_00/` copy. Archival `PROJECT_STATE.md`/`CURRENT_TASK.md` there are historical and do not override the active ones. The original C++ v1.5 sources were also supplied to the project files and used for reconciliation; they are not committed (no executables).

## Outstanding source recovery (historical note; Stage 01 package now imported)
The following named files were located in the Atari 8 bit project/library, but the archive bytes could not be materialized during this handoff. The local Windows device was offline. They are NOT included in this commit:
- Skate_Action_2600_Etapa_01_Final.zip (recorded SHA-256 5c09cba5c0d4c8144bfe7256c2ee1bbf7a570fe091d7dc24768d6467785a3edc): definitive historical Stage 01 package; contains DECISIONS.md, GAME_DESIGN.md, ARCHITECTURE.md, MEMORY_BUDGET.md, TEST_STRATEGY.md, REQUIREMENTS_MATRIX.md, ROADMAP.md, PROJECT_STATE.md and Stage 00 reference. Verify against recorded SHA before import. Full D01-01–93, RA01–23, RNF01–20, CA-MVP-01–48 and TC01–18 must be recovered verbatim, not reconstructed as exact text.
- docs.zip and Skate_Action_2600_Etapa_00.zip: historical documentation.
- skate_action_entrega.zip: original C++ source and delivery materials.
- Skate_Action_dev.zip: historical executables and development resources.
- Especialização em Jogos Digitais Jogo Texto 2D.pptx: author's presentation.
- Palito_Skate.txt: ASCII art reference.

When access is restored: verify ZIP integrity and SHA-256; extract to a temporary location; inspect for credentials, personal data and unrelated files; preserve original markdown and source/text sprites in docs/original/etapa01 and a clearly separate original/source directory. Record source archive name/hash, file paths and any exclusions. Do not execute old binaries or commit them unnecessarily; keep dependencies and generated binaries out of Git. Resolve conflicting roadmaps by keeping the historical copy and updating current roadmap after owner review. Do not overwrite active PROJECT_STATE.md with archival versions. Do not treat archive import as completed until verified.

Historical original analysis was static; no runtime equivalence or bit-for-bit recompilation was established. The raw C++ source and original archive still need import; the recovered reference documents provide functional traceability in the meantime.
