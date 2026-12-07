# Etapa 06 — plano aprovado (moedas, pontuação, vidas e HUD)

Aprovado pelo proprietário em 07/12/2026, já com a reconciliação com o pacote definitivo da Etapa 01 ([docs/original/etapa_01](original/etapa_01/DECISIONS.md)), que prevalece em caso de divergência. O documento de planejamento completo, com análise, orçamento e riscos, foi revisado no thread do projeto; este arquivo registra as decisões vigentes.

## Decisões D06

| ID | Decisão | Base |
|---|---|---|
| D06-01 | `src/step06_coins_score_hud.asm` nasce como cópia fiel do step05 (mesmo hash no primeiro commit). | Metodologia |
| D06-02 | `Update` passa para o overscan, cronometrado por `TIM64T`; o VBLANK fica com preparação gráfica e posicionamento. Comportamento por quadro inalterado. | Auditoria 06.0 (margem de 2,9%); MEMORY_BUDGET |
| D06-03 | Laço visível dividido por região (placar, céu, rua) para liberar ciclos; a Ball da moeda precisa caber em ≤ 76 ciclos medidos. Alternativa B: Ball atualizada a cada 2 linhas na rua. | D01-62/63 |
| D06-04 | Moeda = Ball de 8×8 nas duas; o valor é indicado pela cor: comum (40) dourada, especial (100) ciano, via `COLUPF`. Revisado pelo proprietário em 07/12/2026: a diferença por tamanho e o formato redondo ficam para a Etapa 07 (P06-01). | D01-25/64/68/69 |
| D06-05 | Uma moeda ativa, gerada por distância, com espaçamento mínimo e reserva de reação à direita; não surge sobreposta ao obstáculo. Valores a medir. | D01-20/21/31 |
| D06-06 | LFSR próprio da moeda (preserva a sequência de obstáculos do step05); especial com probabilidade exata de 51/255 = 20%. | D01-19/26 |
| D06-07 | A Ball não é recortada: a moeda entra inteira em X=155 e some ao atingir X=0. | Limitação documentada |
| D06-08 | Coleta só no chão e fora da queda; permitida durante a invulnerabilidade; saltar sobre a moeda não coleta; intervalos semiabertos. | D01-27, TC05/TC06 |
| D06-09 | No quadro de impacto, o dano tem prioridade: nenhuma recompensa (moeda, salto, vida extra) é aplicada antes do desconto da vida. | D01-32, R01-11 |
| D06-10 | Salto válido: +10 para buraco e cavalete, uma vez por obstáculo, só em travessia completa, sem dano, desvio ou invulnerabilidade. | D01-33 |
| D06-11 | Placar BCD de 6 dígitos (3 bytes), saturado em 999.999; marcos de vida desabilitados após 998.000. | D01-34, R01-12, TC11 |
| D06-12 | 3 vidas iniciais; impacto desconta exatamente 1; +1 vida a cada 2.000 pontos, máximo 5; marco atingido no máximo é consumido. | D01-35/37, TC09/TC10 |
| D06-13 | Ao perder a última vida: queda, depois GAME OVER com o mundo parado e o placar visível. | D01-43/47 (parcial) |
| D06-14 | RESET (borda) reinicia a qualquer momento, com prioridade máxima; no GAME OVER, um novo FIRE (após soltar) também reinicia. Sementes fixas para testes. | D01-18/47, CA-MVP-26, TC12 |
| D06-15 | Placar nas 16 linhas superiores: score de 6 dígitos e vidas (dia reservado); o céu passa a 48 linhas e a rua continua a partir da linha 64. Fonte numérica dedicada. | D01-48/71, ARCHITECTURE |
| D06-16 | Distância, tempo, indicadores inferiores, áudio e pontos flutuantes ficam fora desta etapa. | Escopo |

## Subetapas (um PR de revisão por subetapa, com roteiro de teste visual)

| Subetapa | Conteúdo | Estado |
|---|---|---|
| 06.0 | Pendências da Etapa 05, importação do pacote da Etapa 01, hash do step05 fixado, `STELLA_PATH`, auditoria de VBLANK na CI | integrada (PR #6, `494be78`) |
| 06.1 | Alvo `step06` (build/run/debug/verify/CI/VS Code) como cópia fiel | integrada (PR #8, `c92ac83`) |
| 06.2 | Reorganização de tempo (D06-02) com comportamento idêntico; a divisão do laço (D06-03) fica para a 06.5/06.6, junto com o placar e a Ball | integrada (PR #9, `0e0fc80`) |
| 06.3 | Estado de jogo, vidas, GAME OVER, RESET | integrada (PR #10, `77b1aa8`) |
| 06.4 | Placar BCD, pontos de salto, vida extra | integrada (PR #11, `7437971`) |
| 06.5 | Kernel do placar (score + vidas) | integrada (PR #11, `7437971`) |
| 06.6 | Moeda: geração, Ball, coleta, pontos | integrada (PR #12, `3f48faa`) |
| 06.7 | Auditoria do step06, suíte Stella, relatório, matriz, PR final | em revisão (PR de fechamento; [matriz](ETAPA_06_MATRIZ.md)) |

## Pendências para etapas futuras

| ID | Pendência | Origem | Etapa sugerida |
|---|---|---|---|
| P06-01 | Moedas redondas como o buraco. A Ball só desenha retângulos, então é preciso um player. A proposta é compartilhar o P1 entre obstáculo e moeda, em faixas verticais separadas: o laço da rua fica em cerca de 68/76 ciclos, a moeda nunca fica na altura dos obstáculos e aparece um traço de HMOVE na linha da troca. Isso revisa a D01-64 e as D06-03/04/05. Até lá, as duas moedas são Ball 8×8 e o valor é indicado pela cor (dourada 40, ciano 100), o que revisa por ora a D01-68. | Teste visual e decisão do proprietário na 06.6 (07/12/2026) | Etapa 07 (decidido pelo proprietário) |

## Critérios C06 (resumo)

C06-01 builds e hashes; C06-02 pendência de VBLANK do step05; C06-03 regressão do comportamento herdado no step06; C06-04 geração e proporção 80/20 da moeda; C06-05 coleta única no chão; C06-06 bordas e sobreposição sem artefatos; C06-07 +10 por salto válido; C06-08 BCD e saturação; C06-09 vidas e vida extra; C06-10 marco no máximo e impacto simultâneo; C06-11 GAME OVER; C06-12 RESET; C06-13 prioridade do dano sobre a coleta; C06-14 HUD legível; C06-15 kernel ≤ 76 ciclos; C06-16 VBLANK e overscan com margem ≥ 10%; C06-17 RAM, pilha e ROM; C06-18 janelas de 300 quadros com controle negativo; C06-19 inicialização com RAM aleatória.
