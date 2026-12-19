# Etapa 07 — plano aprovado (velocidade, distância, tempo e cenário)

Aprovado pelo proprietário em 07/12/2026 ("ok pode continuar"), com as recomendações para as decisões de velocidade visual e de fim de jogo. O formato da moeda (P06-01) ainda será confirmado antes do PR 3.

## Decisões D07

| ID | Decisão | Base |
|---|---|---|
| D07-01 | `step07` nasce como cópia fiel do step06; alvos anteriores inalterados. | Metodologia |
| D07-02 | Recuperar ROM antes de somar recursos: o céu até a linha 59 não lê sprites e a rua termina na linha 171, então os blocos de zeros das poses encolhem. | D01-75/81 |
| D07-03 | Zonas por X: lenta 0–37, média 38–75, rápida 76–112 (redistribuídas pela D07-17). | D01-11/39, RNF18 |
| D07-04 | Distância de 1.000 unidades; acumulador +3/+4/+6, 12 por unidade; resto preservado. | D01-38/39, R01-10 |
| D07-05 | Mundo a 1,0 / 1,25 / 1,5 pixel por quadro; obstáculo, moeda e intervalo de geração usam o mesmo passo. | D01-21/50, proprietário |
| D07-06 | Colisão aceita passo de 1 ou 2 pixels (nunca 0), com as mesmas caixas e regras. | D01-22 |
| D07-07 | Cronômetro de 60 s (60 quadros por segundo); corre na queda e na proteção; para quando a partida termina. | D01-30/40 |
| D07-08 | A distância avança durante a queda. | R01-17 |
| D07-09 | Indicadores nas linhas 172–191: distância (4 dígitos) e tempo (2, sublinhado). Rua nas linhas 64–171. | D01-48/71 |
| D07-10 | Duas faixas tracejadas em Playfield, rolando em passos de 4 pixels, nas linhas 86–87 e 170–171 (trechos sem moeda, onde o laço tem tempo para o Playfield; o plano previa-as entre as alturas das moedas). | D01-49/50 |
| D07-11 | Quatro estados do céu pelo tempo restante: dia (>45 s), tarde (>30), entardecer (>15), crepúsculo. | D01-51/52 |
| D07-12 | Sol em P1 (X=128), descendo por tabela de 16 posições (segundos/4) até se esconder no horizonte; o P1 é reposicionado para o obstáculo atrás do horizonte (linhas 53–55). | D01-53/65 |
| D07-13 | Horizonte estático quase preto nas linhas 52–63 (silhueta e meio-fio). | D01-54 |
| D07-14 | Lógica nova no overscan; ponteiros dos indicadores montados na própria faixa visível. | D06-02 |
| D07-15 | Tempo zero: GAME OVER. Distância zero: o mundo para, sem bônus, até a casa da Etapa 08. Queda fatal prevalece; chegada prevalece sobre o tempo. | D01-43/47, proprietário |
| D07-16 | A ROM continua com 4 KiB, sem troca de bancos (reafirmado pelo proprietário em 07/12/2026). | D01-07 |
| D07-17 | O skatista começa a 10% da esquerda (X=16) e vai até 75% da tela (X máximo 112, borda direita no pixel 119). Revisa a posição inicial e o limite das Etapas 04–06. | Teste visual do proprietário no PR 14 (07/12/2026) |
| D07-18 | Cenário o mais próximo da tela original: céu turquesa com duas nuvens estáticas e o sol entre elas (X=96); grama nas linhas 52–63; calçada cinza nas linhas 64–89, com juntas inclinadas que rolam com o mundo; rua preta a partir da linha 90, com faixa tracejada amarela nas linhas 170–171; buraco em anel vermelho (mesmas caixas). Revisa o desenho das D07-10, D07-12 e D07-13 e antecipa as nuvens (P07-01). | Pedido do proprietário com print do original (08/12/2026) |
| D07-19 | HUD no topo (linhas 0–27): placar, distância com o tempo (sublinhado) logo abaixo e vidas. Nuvens andam 4 pixels a cada 32 quadros. Faixa tracejada no meio da rua (linhas 135–137). Calçada também na parte de baixo (linhas 170–191). Céu nas linhas 28–51, sol com topo de 33 a 48. Revisa D07-09, D07-10 e D07-12. | Pedido do proprietário (08/12/2026) |
| D07-20 | O cavalete vira uma cerca branca baixa, desenho próprio (dois postes e duas travessas inclinadas), no mesmo 8×12 e com a mesma caixa de colisão. | Pedido do proprietário (08/12/2026) |
| D07-21 | HUD no estilo Smurfs: placar, barra de distância (20 blocos de 50 unidades, diminui até a casa) e uma cabeça do skatista por vida; o tempo deixa de ter número (céu e sol indicam). O cenário de jogo desce 16 linhas, o céu ganha altura, a faixa fica nas linhas de jogo 128–130 e a calçada de baixo continua pelo overscan, com a imagem ligada até o VSYNC e juntas verticais. Revisa D07-09, D07-14 e D07-19. | Pedido do proprietário (08/12/2026) |
| D07-22 | Rua e calçada de cima descem mais 14 linhas e o céu cresce; a calçada de baixo tem metade da altura. A rua termina na linha de tela 199, e o `Update` roda nas 21 linhas estáticas restantes (`TIM64T=25`). O primeiro quadro de uma partida nova usa um caminho curto com o mesmo resultado. Revisa D07-14 e D07-21. | Pedido do proprietário (08/12/2026) |
| D07-23 | Ao fim da distância, o aviso "UFA CHEGUEI!" ocupa o lugar da barra e das vidas até FIRE ou RESET. Provisório, até a casa da Etapa 08. | Pedido do proprietário (08/12/2026) |
| D07-24 | O HUD sobe 12 linhas e o céu cresce 12; calçadas e rua não mudam de posição. VBLANK passa a `TIM64T=29`, e a preparação do skatista e do obstáculo vai para um bloco de 31 linhas de céu liso (`PrepareSky`). O sol vai das linhas 63 a 93. | Pedido do proprietário (08/12/2026) |
| D07-25 | A rua passa de preta para cinza claro (`StreetColor=$0a`). Calçadas, faixa amarela, cerca, buraco e moeda não mudam. Revisa a cor da rua da D07-18. | Pedido do proprietário (18/12/2026) |
| D07-26 | A moeda vira um "$" de 8×8 desenhado com o P1 (dourado 40, ciano 100), com a mesma caixa de coleta. Com um obstáculo na tela, os dois se alternam a cada quadro (30 Hz). A Ball deixa de ser usada. Resolve a P06-01 e revisa a D06-04; a alternância está sujeita ao teste visual. | Escolha do proprietário pelo formato "$" (08/12/2026) |

## PRs

1. Movimento do mundo: D07-01 a D07-09, D07-14, D07-15.
2. Cenário: D07-10 a D07-13.
3. Moeda (P06-01, se confirmada a redonda) e fechamento: matriz C07, relatório, estado e prompt da Etapa 08.

Fora da etapa: casa, bônus, dias, dificuldade (Etapa 08), título e áudio (Etapa 09).

## Critérios C07

C07-01 builds e hashes; C07-02 comportamento herdado com 1 px por quadro; C07-03 zonas; C07-04 distância; C07-05 colisão e salto com passo 1 e 2; C07-06 moeda com passo variável; C07-07 tempo; C07-08 fins e reinício; C07-09 indicadores; C07-10 faixas; C07-11 céu e sol; C07-12 moeda redonda (se aprovada); C07-13 262 linhas em janelas de 300 quadros com controle negativo; C07-14 laços ≤ 76 ciclos e margens ≥ 10%; C07-15 RAM, pilha, ROM e RAM aleatória.
