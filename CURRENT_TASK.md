# Current Task

## Etapa 02 — COMPLETED

Correção integrada no PR #2; CI do PR e CI pós-merge aprovadas. Evidências do Stella, critério formal de 300 frames consecutivos e limitações do debugger estão preservados.

## Etapa 03 — COMPLETED

Fundação gráfica multicolorida concluída no PR #3. Build, movimento, debugger e teste de 300 frames foram validados.

## Etapa 04 — COMPLETED

Aceite aprovado, PR #4 integrado e CI pós-merge aprovada. Use `stepWhile` para os próximos testes de temporização no Stella conforme [o fluxo de teste](docs/TEST_WORKFLOW.md).

## Etapa 05 — integrada; validações pendentes

Salto, obstáculos e colisões implementados em `feat/step-05-jump-obstacles-collision`.

Implementação completa:
- Salto via FIRE edge detection com 34 quadros e platô Z=10 de dez quadros
- Dois tipos de obstáculos: buraco e cavalete
- Colisão por software com sweep interpolado
- Impacto: 15 quadros congelado, 90 de invulnerabilidade com pisca
- Quatro poses P0 (Normal, Impulso, Salto, Queda)
- Limites X=0–120, Y=72–144 preservados
- ROM final: duas janelas de 300 quadros com 262 scanlines, controles negativos e fronteira confirmada por passo no Stella 7.0c.

ROM: 4096 bytes, SHA-256 de3819745b44674eba43dd6faee166ffa324956797d54552461ecd500c1d657d.

Caixa vertical do buraco atualizada para [Yo+22, Yo+34), correspondente às 12 scanlines da elipse. Stella confirmou impacto em Y=104 e ausência de impacto por toque de borda em Y=109, com Yo=96.

Buracos e cavaletes permanecem ativos e avançam após o impacto até sair da tela; a contagem para o próximo começa na saída.

Cavalete: sprite 8×12 vermelho escuro na cor $44, caixa X=[O+1,O+7), Y=[Yo+10,Yo+22). Salto em andamento permite a passagem; após o pouso, colisão volta a valer.

Etapa declarada concluída a pedido do usuário; aceite visual confirmado. Builds duplos e suíte Stella da ROM final passaram. Permanecem pendentes a regressão histórica prática exaustiva e a auditoria do pior caminho de VBLANK; ver [matriz](docs/ETAPA_05_MATRIZ.md) e [relatório](docs/TEST_REPORT_ETAPA_05.md). PR #5 integrado após autorização em `5e6eae65857d30380e0fc9b66e421110eb595909`; [CI pós-merge aprovada](https://github.com/csneto/Skate_Action_2600/actions/runs/47477656557). Etapa 06 permanece pendente.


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

## Etapa 09 — fechamento (19/12/2026)

PR 3 (título, crédito e fechamento) aguardando teste visual e autorização de merge. Etapa 10 não iniciada.
