# Working traceability matrix (partial recovery)

Update 2026-12-07: the Stage 01 archive (RA, RNF, CA-MVP, TC texts and the historical matrix) is imported in [original/etapa_01](original/etapa_01/REQUIREMENTS_MATRIX.md); use it as the normative source. Stage 05 outstanding checks were closed in 06.0.

Historical RF01–RF20 are recovered verbatim in [original baseline](original/BASELINE_ORIGINAL.md); this table tracks the Atari adaptation, not a claim that the original PC behavior is identical. A final Stage 01 archive with RA01–23, RNF01–20, CA-MVP-01–48 and TC01–18 was previously validated; exact texts are not available in this session. Restore them from the original archive and reconcile before final MVP sign-off.

| RF | Adaptation / coverage | Status / next |
|---|---|---|
| 01 | Reach home before dusk | Pending 07–08 |
| 02 | Joystick X/Y, diagonal and limits | Implemented 04/05; exhaustive historical regression pending |
| 03 | One active obstacle, distance-based LFSR | Implemented 05; density/world speed refinement later |
| 04 | FIRE edge, virtual Z and aerial control | Validated 05 (34 frames) |
| 05 | Hole collision/crossing; score historically 10 | Validated collision 05; score policy pending 06 |
| 06 | Barricade collision/crossing; score historically 20 | Validated collision 05; score policy pending 06 |
| 07 | Green coin 40 | Done 06; "$" shape 07 (D07-26) |
| 08 | Yellow coin 100, adapted 20% chance | Done 06 (cyan in the port) |
| 09 | 3 lives, impact reduces one, continues | Done 05/06 |
| 10 | Distance 1000, adapted speed 15/20/30 | Done 07 |
| 11 | Initial day 60 s | Done 07 |
| 12 | 5 s less/day, min 40; retain score/lives | Pending 08 |
| 13 | Four sky states | Done 07 |
| 14 | Solar position table | Done 07 |
| 15 | House at 100 units, stop generation, enter | Done 08 (D08-12/14: day ends at the middle of the house) |
| 16 | Dusk/lives zero -> game over/restart | Pending 06/08/09 |
| 17 | HUD score/distance/lives | Done 06/07 (D07-21); floating points not confirmed mandatory |
| 18 | Introduction/title/credits | Pending 09 |
| 19 | Original debug speed controls; Atari adapted X-speed | Done 07; not literal keyboard port |
| 20 | Impact/animated recovery | Validated 05, 15/90 frames |

Stage acceptance evidence: ETAPA_02_MATRIZ.md, TEST_REPORT_ETAPA_03.md, ETAPA_04_MATRIZ.md, ETAPA_05_MATRIZ.md. Stage 05 C05-01–12 validated, with two separately documented outstanding checks (historical practical regression and worst-case VBLANK). Final requirements cannot be certified using this matrix alone. Record new decisions with stable IDs and cross-reference source/report/test rather than assigning invented D01 identifiers.
