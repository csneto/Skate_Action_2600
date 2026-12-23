# Project State

## Etapa 02 — COMPLETED

- PR #1 integrado à `main` em `367b97a7b120c47da23f21c37c8d15a605dbf84f`; CI pós-merge aprovada.
- Branch de trabalho: `fix/step-02-closeout`.
- Correção aplicada: `InitRAM` grava `#$00` em `$80-$FF` e mantém `SP=$FF`.
- ROM atual: 4.096 bytes; SHA-256 `b852490ae3abd17487853127a9a42be1ac9f2f4e951e7f22c8f9a3ffc571d7b5`.
- DASM 2.20.16 identificado por banner e SHA-256 do executável; Stella 7.0c local registrado em `docs/ENVIRONMENT.md`.
- Aceite vigente: 300 frames consecutivos. Os 1.800 frames são históricos da ROM anterior.
- Stella: RAM zerada após `InitRAM`, `SP=FF`, imagem estável, 192 linhas visíveis e total 262; controle negativo `#261` acionado.

PR corretivo #2 integrado em `965a77b9729124365b84b56b744590b6c5aaf7fc`; CI pós-merge aprovada no run #7. `main` local sincronizada nesse SHA.

## Etapa 03 — COMPLETED

Kernel 2LK, sprite P0 8×12 multicolorido, céu azul claro, rua cinza clara, movimento provisório e alvo `step03` implementados na branch `feat/step-03-multicolor-foundation`. Build local do alvo: 4096 bytes, SHA-256 `aa5407ac695d6afa77835455239c0a1164bacd80abcdbf4b9e13fb40565227fa`. Stella confirmou `_scanEnd=#262` após diferença de 300 frames (`768→1068`), e o controle negativo com `#261` disparou em `#1069`.

## Etapa 04 — COMPLETED

PR #4 integrado à `main` em `63364c846c5cf758ed39c5b089684982d8eb1cec`. A [CI pós-merge](https://github.com/csneto/Skate_Action_2600/actions/runs/47260328358) passou nos três alvos.

ROM `step04` validada com DASM e Stella 7.0c. Limites X=0–152 e Y=72–144. ROM de 4096 bytes, SHA-256 `ccf99088476ea5361dc1543e3daceb518fe1dbc484e5020cff222c27ec53b22a`. O aceite aprovado usa `stepWhile` nos testes de temporização. Ver [relatório da Etapa 04](docs/TEST_REPORT_ETAPA_04.md).

## Etapa 05 — integrada; validações pendentes

Implementação completa: salto via FIRE, obstáculos (buraco e cavalete), colisão com sweep interpolado, impacto e recuperação.

ROM `step05` construída com DASM 2.20.16. Limites X=0–120, Y=72–144. ROM de 4096 bytes, SHA-256 `de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d`.

Branch: `feat/step-05-jump-obstacles-collision`.
Conclusão registrada por solicitação do usuário em 05/12/2026.

Builds duplos reproduzíveis dos quatro alvos confirmados com DASM 2.20.16 e `verify-builds.ps1`; os hashes históricos não mudaram.

Evidências e limitações:
- Caixa Y do buraco validada em Stella: Y=104/Yo=96 impacta; Y=109/Yo=96 apenas toca a borda e não impacta.
- Buracos e cavaletes persistem após o impacto até a saída; testes dirigidos no Stella confirmaram queda, recuperação e próxima geração.
- Cavalete 8×12 vermelho escuro na cor `$44`, caixa de colisão 6×12. O salto em andamento permite a passagem.
- A suíte Stella 7.0c passou na ROM final; duas janelas de 300 quadros e controles negativos foram observados.
- Regressão prática histórica exaustiva e auditoria do pior caminho completo de VBLANK permanecem pendentes.
- PR #5 integrado à `main` em `5e6eae65857d30380e0fc9b66e421110eb595909`, após autorização do usuário. [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557). Etapa 06 permanece pendente.

Ver [matriz de aceite](docs/ETAPA_05_MATRIZ.md) e [relatório técnico](docs/TEST_REPORT_ETAPA_05.md).


## Etapa 05.1 — documentação de transferência (07/12/2026)

Consolidação publicada: [AGENTS.md](AGENTS.md), [roadmap operacional](docs/ROADMAP.md), [design recuperado](docs/GAME_DESIGN.md), [matriz de rastreabilidade](docs/REQUIREMENTS_MATRIX.md), [referências originais](docs/original/README.md), [prompt Etapa 06](docs/PROMPT_ETAPA_06.md). A Etapa 05 continua integrada com as duas pendências técnicas registradas. A Etapa 06 está PENDING, planejamento sujeito à aprovação. O pacote definitivo da Etapa 01 e os fontes originais foram localizados, mas não foi possível extrair seus bytes; importação e reconciliação dos 93 IDs ainda pendentes. Nenhum código ou ferramenta foi alterado. Baseline de código anterior a esta consolidação: `45ef8bd8f2f33b63489f9af1a64d23aa98f540ca`, CI 47477803009 aprovada.

## Etapa 06 — IN PROGRESS

Plano aprovado pelo proprietário em 07/12/2026: [plano e decisões D06](docs/ETAPA_06_PLANO.md). Branch `feat/step-06-coins-score-hud`.

Subetapa 06.0 (nenhuma ROM alterada):
- Pacote definitivo da Etapa 01 importado em [docs/original/etapa_01](docs/original/etapa_01/DECISIONS.md), com SHA-256 do ZIP conferido.
- Pendências da Etapa 05 fechadas: [regressão histórica por equivalência de hash](docs/REGRESSION_CLOSURE_STEP05.md), aprovada pelo proprietário; [prova estática de VBLANK](docs/AUDIT_VBLANK_STEP05.md): pior caso de 2673/2726 ciclos, limite atendido, margem de 1,9% após a correção do critério na 06.2 (abaixo da meta de 10%).
- Hash do step05 fixado em `verify-builds.ps1`; `STELLA_PATH` no harness Python; auditoria de VBLANK executada na CI.
- 06.0 integrada pelo PR #6 em `494be781593546965a777637505890c3a2b0a994`, após teste visual e autorização do proprietário; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47870009188).
- 06.1 integrada pelo PR #8 em `c92ac8316b6c6b3f512b83a1da6a2239a10de0c8`: alvo `step06` como cópia fiel e `scripts/test-pr.ps1` (teste de PR com um comando).
- 06.2 integrada pelo PR #9 em `0e0fc803a1b255145db73864e6bd56ebe23d5d1a`: `Update` passou para o overscan (D06-02), com `TIM64T=36` e um `Update` inicial antes do primeiro quadro. Step06 `eda31cb669bb…`. Auditoria: VBLANK 2217/2726 (18,7% de margem) e overscan 669/2263 (70,4%). As 93 verificações herdadas do step05 passaram no step06 (Stella 6.7.1 auxiliar). Ver [relatório](docs/TEST_REPORT_ETAPA_06.md).
- 06.3 integrada pelo PR #10 em `77b1aa8b107df868a33a7d6256626d1546dcc893`: vidas (3 iniciais, −1 por impacto), GAME OVER após a queda da última vida (mundo parado), reinício por novo FIRE ou RESET (borda, prioridade máxima) com o estado de ligação. Step06 `cf2ef049481d…`. A suíte `test-step06-stella.py` passou: 117 verificações (93 herdadas + 24 novas) no Stella 6.7.1 auxiliar. O RESET não é automatizável no debugger e fica para o teste visual.
- 06.4/06.5 integradas pelo PR #11 em `743797120f424446468b7feb0e00462a55b5b24f` ([CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47878655536)): placar BCD de 6 dígitos, +10 por salto válido, vida extra a cada 2.000 (máx. 5), saturação em 999.999; HUD nas 16 linhas do topo com placar e vidas. Step06 `ee40da9f5aa4…`. Auditoria: VBLANK 17,4%, overscan 34,8%. Suíte Stella: 146 verificações.
- 06.6 integrada pelo PR #12 em `3f48faaa2e8d05d1f4195732e73547a38e62d375`: moeda (Ball 8×8, dourada 40 e ciano 100, 20% especial por LFSR próprio, coleta só no chão, dano primeiro); laço da rua separado (72/76 ciclos). Moedas redondas adiadas para a Etapa 07 (P06-01).
- 06.7 em revisão (PR de fechamento): [matriz C06](docs/ETAPA_06_MATRIZ.md), relatório final, suíte de 194 verificações (inclui RAM aleatória) e [prompt da Etapa 07](docs/PROMPT_ETAPA_07.md). Step06 `6dec2e46c3ec…`, RAM 90/128, VBLANK 14,4%, overscan 22,9%. Sem validação em hardware. Etapa 07 não iniciada.

## Etapa 07 — IN PROGRESS

- Etapa 06 integrada e encerrada: PR #13 em `c8c1630`, CI pós-merge aprovada (run 47905229209).
- Plano aprovado em 07/12/2026: [plano e decisões D07](docs/ETAPA_07_PLANO.md). A ROM continua em 4 KiB (D07-16).
- PR 1 (PR #14) aceito visualmente pelo proprietário em 07/12/2026, com D07-17 (largada a 10%, limite em 75%): velocidades por X, distância, tempo, indicadores inferiores e fins de partida. Ver [relatório](docs/TEST_REPORT_ETAPA_07.md).
- Pendentes: cenário (PR 2); formato da moeda (P06-01) e fechamento (PR 3).

## Retomada (07/12/2026) — onde continuar

- PR 1 integrado: PR #14, `8931f60`, CI pós-merge aprovada.
- PR 2 (cenário) aberto na branch `claude/project-thread-g0vpt0`, aguardando o teste visual do proprietário: `git switch main; git pull; .\scripts\test-pr.ps1 -Pr 15`.
- Depois: o proprietário escolhe o formato da moeda (P06-01: redonda dividindo o P1, ou a Ball quadrada) e vem o PR 3 com o fechamento (matriz C07, relatório, prompt da Etapa 08). Atenção: o P1 agora também desenha o sol, no céu.
- Restam 648 bytes de ROM (reserva de 10% = 410) e a ROM continua em 4 KiB.
- Ajuste do PR 2 (08/12/2026, D07-18): cenário refeito para seguir a tela original, aguardando o teste visual do proprietário. ROM `11f9d48d6727…`, 520 bytes livres. Moeda (P06-01): o proprietário escolheu redonda ou em forma de "$"; fica para o PR 3.
- Segundo ajuste do cenário (08/12/2026, D07-19/D07-20): HUD no topo, nuvens em movimento, faixa no meio da rua, calçada embaixo e cerca branca. ROM `de623b23e76c…`. Na branch `claude/project-thread-6o9ynj`, aguardando o teste visual e a autorização para atualizar o PR 15.
- Terceiro ajuste (08/12/2026, D07-21): HUD estilo Smurfs, cenário 16 linhas mais baixo e calçada até o fim da tela. ROM `1f98cf833823…`, 361 bytes livres (abaixo da reserva de 410; otimizar antes da moeda "$"). Aguardando o teste visual e a autorização para atualizar o PR 15.
- Quarto ajuste (08/12/2026, D07-22/D07-23): céu maior, calçada de baixo pela metade e aviso "UFA CHEGUEI!". ROM `f50c731d0255…`, 237 bytes livres (abaixo da reserva de 410). O proprietário aprovou o cenário ("ficou bom") e o PR 15 foi atualizado; falta o teste visual deste último ajuste. Próximo: recuperar ROM e fazer a moeda "$" (PR 3).
- Quinto ajuste (08/12/2026, D07-24): placar junto ao topo e céu maior. ROM `64a71bb2c725…`. PR 15 atualizado; falta o teste visual e a autorização de merge.

## Retomada (08/12/2026) — onde continuar

Vale esta seção; as anteriores são histórico.

- O proprietário encerrou os trabalhos do PR 2 (cenário, D07-18 a D07-24) em 08/12/2026: PR #15, integrado à `main`. A Etapa 07 **continua aberta**.
- ROM `step07`: 4096 bytes, SHA-256 `64a71bb2c725121650091498c45cb556c1ba222241756481301aef8bfa1cd459`. RAM 109 de 128 bytes.
- Bateria completa no Stella 7.0c nesta ROM: 348 verificações aprovadas (188 herdadas na variante de 1 pixel).
- Não começar sem o proprietário pedir.

Pendências da Etapa 07, na ordem sugerida:
1. Recuperar ROM: cerca de 240 bytes livres (130 no fim e o resto antes da fonte), abaixo da reserva de 10% (410).
2. Moeda (P06-01): redonda ou em forma de "$", como no print do original (escolha do proprietário). A cor do Playfield é compartilhada com a moeda (Ball) na rua.
3. Fechamento (PR 3): matriz C07, relatório final, atualização de `GAME_DESIGN.md`/matriz de requisitos com D07-18 a D07-24 e prompt da Etapa 08.

Limitações registradas: imagem além das 192 linhas tradicionais (placar e parte de baixo podem ser cortados em TV de tubo); objetos sobre a faixa central repetem até duas linhas; calçada de baixo com juntas verticais; tecla RESET e hardware real não verificados.

## Rua cinza claro (18/12/2026, D07-25)

Pedido do proprietário: a rua deixa de ser preta. ROM `step07` SHA-256 `4a29929e3702ec65d8b05b18d898aec3cfa9daf8918af6a4ab4762c42d8b3361`, na branch `claude/project-thread-6ykql0`, aguardando o teste visual e a autorização de merge. Só a constante de cor mudou; a bateria completa do Stella não foi repetida. As pendências da retomada de 08/12/2026 continuam.

## Moeda "$" (18/12/2026, D07-26)

PR 16 (rua cinza) integrado à `main` com autorização do proprietário. Moeda "$" no P1, alternando com o obstáculo: ROM `step07` SHA-256 `30fa0e67e1bc34b8d6499aa92e6a5dcbad39a9c5cccff343dcd2f34ea0c5b076`, 348 verificações aprovadas, cerca de 354 bytes livres (reserva de 410). Aguarda o teste visual da alternância. Falta o fechamento da Etapa 07.

## Etapa 07 — COMPLETED (18/12/2026)

Vale esta seção. PRs #16 (rua cinza) e #17 (moeda "$") integrados com autorização do proprietário. [Matriz C07](docs/ETAPA_07_MATRIZ.md), relatório e [prompt da Etapa 08](docs/PROMPT_ETAPA_08.md) no PR de fechamento. ROM `step07` `30fa0e67e1bc…`, RAM 107/128, cerca de 354 bytes de ROM livres (abaixo da reserva de 410, levado para a Etapa 08). Etapa 08 não iniciada.

## Etapa 08 — IN PROGRESS

[Plano aprovado em 18/12/2026](docs/ETAPA_08_PLANO.md). PR 1 (alvo `step08`: recuperação de ROM, dias, bônus, dificuldade) aguardando teste visual e autorização de merge; ver [relatório](docs/TEST_REPORT_ETAPA_08.md). Falta o PR 2 (casa e fechamento). Pedido do proprietário (18/12/2026): só testes rápidos nos PRs intermediários; bateria completa na versão final.

19/12/2026: feedback do PR 19 aplicado (trepidação corrigida, dificuldade só pelo tempo do dia, nuvens refeitas); aguardando novo teste visual e autorização de merge.

## Etapa 08 — COMPLETED (19/12/2026)

Vale esta seção. PRs #19 (dias, bônus, céu) e #20 (casa, montanhas, chegada) integrados com autorização do proprietário. [Matriz C08](docs/ETAPA_08_MATRIZ.md), [relatório](docs/TEST_REPORT_ETAPA_08.md) e [prompt da Etapa 09](docs/PROMPT_ETAPA_09.md). ROM `step08` `f125b7e4eece…`, RAM 111/128, 154 bytes de ROM livres (abaixo da reserva de 410, levado para a Etapa 09). Etapa 09 não iniciada.

## Etapa 09 — fechamento (19/12/2026)

Vale esta seção. PRs #21 (espaço na ROM), #22 (som e correção do RESET) e #23 (título, telas, melodias e grama) integrados com autorização do proprietário. [Matriz C09](docs/ETAPA_09_MATRIZ.md), [relatório](docs/TEST_REPORT_ETAPA_09.md) e [prompt da Etapa 10](docs/PROMPT_ETAPA_10.md). ROM `step09` `21b7136c20f1…`, RAM 112/128, 32 bytes de ROM livres. Etapa 10 não iniciada. Balanceamento pedido em 20/12/2026 (obstáculos por dia, sol, alarme de 10 s): ver CHANGELOG; ROM `step09` passa a `a049db8fc0db…`, 24 bytes livres; a barricade virou uma coluna (Ball) de ponta a ponta da rua (D10-05).


## Etapas 10 a 12 e 14 (20/12/2026)
Vale esta seção. PR #24 integrado (balanceamento pedido pelo proprietário: barricada em coluna preta na rua inteira, intervalo por dia, sol e alarme). ROM `step09` `a049db8fc0db…`, 24 bytes de ROM livres, RAM 112/128. [Matriz C10](docs/ETAPA_10_MATRIZ.md) e [relatório](docs/TEST_REPORT_ETAPA_10.md): testes longos de 10.000 quadros por cenário e 30 minutos passaram no interpretador. Etapa 13 (hardware real), registro parcial de 23/12/2026: a ROM da release v1.0.0 (`a049db8fc0db…`, SHA conferido após a cópia) rodou em um Atari 2600 brasileiro PAL-M com cartucho Harmony, ligado a uma TV Philips. Relato do proprietário: som, controle (FIRE) e jogabilidade normais; as cores saíam deslocadas, como em outros cartuchos NTSC no mesmo console, e foram corrigidas pelo proprietário no console, sem alterar a ROM. O proprietário jogou até passar 7 dias seguidos, o que cobre as transições de dia e uma partida de duração considerável (sem cronometragem formal). O jogo também iniciou normalmente a partir do título tanto com FIRE quanto com a chave de início do console (RESET/Game Reset). A assinatura física completa segue pendente, pois o console é PAL-M e não NTSC como o roteiro previa. Observações sem medida formal; não há fotos ou vídeo arquivados no repositório.

## Encerramento (23/12/2026)
Projeto encerrado na v1.0.0 (ROM `a049db8fc0db…`). O proprietário aceitou o teste no Atari 2600 PAL-M como suficiente para a Etapa 13 e deu a aprovação final. Não houve teste em console NTSC; o proprietário dispensou. Sem etapas pendentes.
