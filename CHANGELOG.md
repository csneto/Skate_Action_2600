# Changelog

## Código comentado (23/12/2026)
- `src/step09_intro_sound.asm` ganhou comentários didáticos em português (visão geral do hardware e do jogo, kernel linha a linha, regras, tabelas). Só comentários: a ROM continua `a049db8fc0db…`, e o código sem comentários foi comparado com o da v1.0.0.

## v1.0.0 — encerramento (23/12/2026)
- Etapa 13 aceita pelo proprietário com o teste em Atari 2600 PAL-M (Harmony, TV Philips): som, controle, jogabilidade, 7 dias e início com FIRE e com a chave de início passaram. Sem mudança de ROM (`a049db8fc0db…`).

## Balanceamento (owner request 20/12/2026), step09 in place
- D10-01: the gap before the next obstacle stays 32 px on days 1 and 2, then shrinks 8 px per day class (24, 16, 8 from day 5 on).
- D10-05: the barricade is now a black column (a ditch) on the TIA ball across the whole street, so it must be jumped (no dodging by lane). The hole stays a P1 sprite. Collision ignores the lane for barricades. The coin no longer alternates with a barricade. Barricade and hole are no longer clipped at the screen edges (they stay whole at X 0 or 152). The old fence sprite and the shift chain were removed; the idle line 101 now positions the ball.
- D10-03: the sun now sets over 27 two-line steps and is out of sight only at time 0 (before: hidden about 8-10 s early).
- D10-04: the time alert starts with 10 s left (was 5).
- D10-02: sidewalk height unchanged: 24 ROM bytes remain free after all changes. ROM `a049db8fc0db…`. Prepare margin in VBLANK rose to 30.5% (no more shifting); overscan 8.0%.
- D10-07: a black P1 stripe covers the yellow dash lines inside the ditch (not while the coin is on P1); the ball is aligned with the old sprite (+1 px).
- D10-06: copies of the column (missile NUSIZ) were evaluated and not done: they need their own positioning line and per-copy collision, which does not fit in the free bytes.

## Etapa 09 — abertura e som
- New target `step09`. ROM space recovered with identical behaviour (PR 1).
- Sound effects and a beep for each of the last five seconds; fixed the RESET switch, ignored since Stage 06 (PR 2).
- Title screen SKATE ACTION; GAME OVER shows VOCE PERDEU! and returns to it; original start tune, and a faster one on arriving home (PR 3). Removed the black line in the grass. 32 ROM bytes free.

## Etapa 08 (PR 1) — dias e dificuldade
- New target `step08`: FIRE starts the next day after arrival (1 s lock, "DIA nn"), bonus 200 + 10 per second left, 60/55/50/45/40 s days, proportional sky and sun (D08-04).
- ROM recovery with identical screenshots; 449 bytes free after the new features.
- Clouds higher, next to the score, with four rows of detail; sun travels lines 75..93 (D08-05).
- Fixed scenery shake from the cloud drift; difficulty now only from the shorter day (D08-06, replaces the gap/fence ramp); puffier five-row clouds (D08-07).
- Clouds 6 lines lower; black, filled, flatter hole with the same collision box (D08-08/09).
- The sun starts at cloud height and sets; object preparation moved to VBLANK (D08-10).
- Sun moved to 80% of the screen width (D08-11).
- `-Short` test build (200 units per day). Step08 suite: 517 checks on the first version, 538 at closure.

## Etapa 08 (PR 2) — casa e montanhas
- House that approaches on the last 100 units with no new obstacles or coins (D01-55..57, D08-12).
- The day ends when the skater reaches the middle of the house (D08-14).
- Fixed cloud shimmer: all five rows now move in the same frame.
- Stage 08 closed: C08 matrix, final report and Stage 09 prompt.
- Mountains on the horizon; the sun sets behind them (D08-13).

## Etapa 07 — fechamento
- C07 acceptance matrix, final report and Stage 08 prompt.

## Etapa 07 — moeda "$"
- Coin drawn as a "$" with P1, alternating with the obstacle every frame; Ball code removed, about 354 ROM bytes free (D07-26).
- Full step07 suite: 348 checks.

## Etapa 07 — rua cinza claro
- Street in light gray instead of black (D07-25); one colour constant, same size and timing.

## Etapa 07 (PR 2) — cenário
- Full step07 suite on the final ROM: 348 checks.
- HUD 12 lines higher and a taller sky; pose/obstacle preparation moved from VBLANK to plain sky lines (D07-24).
- Taller sky, half-height lower sidewalk, Update on its static lines, "UFA CHEGUEI!" on arrival (D07-22/23).
- Smurfs-style HUD (score, shrinking distance bar, heads as lives); playfield 16 lines lower, lower sidewalk shown through the overscan, lane re-centred (D07-21).
- HUD moved to the top (score, distance/time, lives), drifting clouds, dashes in the middle of the street, lower sidewalk, white fence instead of the barricade (D07-19/20).
- Scenery redone after the original screen (D07-18): turquoise sky with clouds, grass, sidewalk with scrolling joints, black street with yellow dashes, red ring hole (520 bytes free).
- Sky changes with the time left (day, afternoon, dusk, twilight), setting sun, static horizon and two scrolling dashed lanes.
- step07 Stella suite: 336 checks, windowless.

## Etapa 07 (PR 1) — movimento do mundo
- New step07 target: three speed zones by X, 1000-unit distance, 60 s clock, bottom indicators, nightfall GAME OVER and provisional arrival.
- Variable 1/2-pixel world step in obstacle, coin and collision; smaller sprite padding (1032 bytes free, still 4 KiB).
- step07 Stella suite: 320 checks on Stella 7.0c.

## Etapa 06.7 — fechamento
- C06 acceptance matrix, final report and Stage 07 prompt.
- Random-RAM/CPU/TIA power-on cases (C06-19); suite 194 checks.
- Coins changed to both 8x8 with value by colour (owner decision); round coins deferred to Stage 07 (P06-01).

## Etapa 06.6 — moeda
- Coin as the Ball: common 4 px (40), special 8 px (100), 20% special from its own LFSR; one coin at a time, spawned at least 36 px from obstacles.
- Ground-only collection, damage first; split street loop (72/76 cycles).
- Stella harness scratch moved to $E0; suite 188 checks.

## Etapa 06.4/06.5 — pontuação, vida extra e placar
- BCD score (6 digits) with +10 per valid jump, extra life every 2000 points (max 5), saturation at 999999.
- HUD on the top 16 lines: 48-pixel score kernel and lives as playfield blocks; sky starts at line 16.
- Audit adapted to the HUD; Stella suite 146 checks.

## Etapa 06.3 — vidas, GAME OVER e RESET

- step06: 3 lives, exactly one lost per impact; after the last fall the world freezes (GAME OVER); a new FIRE press or the RESET switch (edge, highest priority) restarts from the power-on state, with FIRE treated as held so the restart does not jump.
- `scripts/test-step06-stella.py`: runs the inherited step05 suite on step06 plus the Stage 06 cases.

## Etapa 06.2 — lógica no overscan

- step06: `Update` runs in the overscan under `TIM64T=36` (calibrated in Stella: INTIM reaches 0 at write+1+(N-1)*64), with one initial `Update` before the first frame, so every rendered frame keeps the step05 state sequence. VBLANK margin rises from 1.9% to 18.7%.
- `audit-vblank.py` audits both windows and uses the corrected RIOT criterion; the step05 report was corrected (2673/2726 cycles, 1.9%, still PASS).
- The Stella harness runs on any ROM (`SKATE_ROM`); the full step05 suite (93 checks) passes on step06.

## Etapa 06.1 — alvo step06

- Added the `step06` target (`src/step06_coins_score_hud.asm`), initially a faithful copy of step05 with the same SHA-256, plus build/run/debug switches, VS Code tasks, double-build hash check and CI VBLANK audit.

## Etapa 06.0 — pendências da Etapa 05 e ferramental

- Imported the definitive Stage 01 package (93 decisions, CA-MVP, TC, RNF) into `docs/original/etapa_01/` after SHA-256 verification.
- Closed the Stage 05 historical regression by owner-approved hash equivalence; pinned the step05 hash in `verify-builds.ps1`.
- Added `scripts/audit-vblank.py` (static worst-case proof) and ran it in CI: step05 uses 2673/2752 cycles, limit met with a 2.9% margin, below the 10% target.
- `test-step05-stella.py` accepts `STELLA_PATH`. Recorded the approved Stage 06 plan. No ROM changed.

## Etapa 05.1 — transferência documental

- Added AGENTS, recovered original baseline/sprite catalog/early roadmap, partial design and traceability, current roadmap and Stage 06 planning prompt.
- Source and build scripts unchanged; prior technical debts preserved. Exact Stage 01 archive and raw source import still pending.

## Etapa 05 — validação técnica

- Builds duplos dos quatro alvos e testes Stella da ROM final executados; hash do aceite visual preservado.
- PR #5 integrado em `5e6eae65857d30380e0fc9b66e421110eb595909`; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557).
- Regressão histórica prática exaustiva e auditoria do pior caminho de VBLANK permanecem pendentes; Etapa 06 permanece pendente.

## Etapa 05 — conclusão solicitada

- Implementados salto, buraco, cavalete, colisões, queda e recuperação.
- Obstáculos continuam em movimento após impacto; cavalete vermelho escuro usa sprite 8×12 e permite passagem durante o salto.
- ROM final de 4096 bytes: SHA-256 `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d`.
- Etapa declarada concluída a pedido do usuário; testes da ROM final, PR, integração e CI não foram executados.

## Etapa 04 — conclusão

- Adicionado o alvo `step04` com personagem P0, poses Normal/Impulso e movimentação por SWCHA.
- Atualizados build, launcher, tarefas VS Code e CI para manter diagnostic/step03 e montar os três alvos.
- Validados os limites X=0–152 e Y=72–144. O aceite de 300 quadros com `stepWhile` e o controle negativo passaram no Stella. O mesmo método passa a integrar o fluxo dos próximos testes de temporização.
- Integrado o PR #4 em `63364c8`, com CI pós-merge aprovada na execução `47260328358`. Etapa 05 permanece pendente.

## Etapa 03 — conclusão

- Etapa 03 marcada como `COMPLETED` após validação manual no Stella.
- 300 frames confirmados por diferença de contadores (`768→1068`) com `_scanEnd=#262`.
- Controle negativo com expectativa de `#261` disparou em `#1069`.
- Política do projeto atualizada: etapa marcada como `COMPLETED` deve ter o PR integrado, a CI pós-merge verificada e a `main` sincronizada.

## Fluxo de teste no Stella

- Documentado o procedimento padrão para abrir cada ROM diretamente no Stella, com montagem automática e opção de debugger.
- Definida a regra para que novos alvos mantenham launcher explícito e o diagnóstico como regressão.

## Etapa 03 — fundação gráfica multicolorida

- Adicionada ROM `step03` NTSC 4 KiB com kernel 2LK, P0 8×12, cores por linha e rua estática.
- Adicionados movimento provisório por joystick, diagonais e limites X/Y sem iniciar física ou gameplay.
- Build, launcher, tarefas VS Code e CI preservam o alvo diagnóstico e montam os dois alvos.
- Relatório registra SHA-256, memória, temporização deduzida e pendências de validação no Stella.

## Etapa 02 — closeout corretivo

- Registrado o merge do PR #1 em `367b97a7b120c47da23f21c37c8d15a605dbf84f` e a CI pós-merge aprovada.
- Corrigida a inicialização da RAM: `LDA #$00` no laço de `$80-$FF`, removendo o preenchimento acidental com `$00-$7F`.
- Preservado o caminho da ROM com espaços no launcher do Stella.
- DASM 2.20.16 agora só é reportado quando banner e identidade SHA-256 são verificados.
- Critério de aceite formal atualizado para 300 frames consecutivos; os 1.800 frames anteriores ficam explicitamente vinculados à ROM pré-correção.
- Atualizados relatório e matriz com RAM, SP, imagem, 192 linhas visíveis, 262 linhas totais, controle negativo e limitações do debugger.
- Preparado o prompt da Etapa 03 — Fundação gráfica multicolorida; implementação mantida pendente.
- PR corretivo #2 integrado na `main` em `965a77b9729124365b84b56b744590b6c5aaf7fc`; CI pós-merge aprovada no run #7.
- Estado final registrado: Etapa 02 `COMPLETED`, Etapa 03 `PENDING`.
