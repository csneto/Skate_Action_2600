# Etapa 08 — plano aprovado (casa, chegada, dias e dificuldade)

Aprovado pelo proprietário em 18/12/2026 ("faça o recomendado"), com as quatro recomendações. Base: `main` após o PR 18, ROM `step07` `30fa0e67e1bc…`, 354 bytes de ROM livres.

## Aplicado das decisões D01

- Casa a partir de 100 unidades restantes, sem novas gerações; objetos existentes continuam valendo (D01-55/56/57).
- Chegada automática com distância zero; prioridade RESET, queda fatal, chegada, tempo (D01-47/58).
- Bônus único de 200 mais 10 por segundo restante (D01-33); novo FIRE para o próximo dia (D01-45).
- Pontos, vidas e LFSRs passam de um dia para o outro; posição, distância, tempo, objetos e recuperação reiniciam.
- Tempo por dia 60, 55, 50, 45, 40 s (D01-41); estável a partir do dia 10; contador para em 99 (D01-44).
- Fases do céu e sol proporcionais ao tempo do dia (D01-52/53). RESET volta ao dia 1.

## Decisões D08

| ID | Decisão |
|---|---|
| D08-01 | A casa é desenhada com o P1 em largura dupla ou quádrupla, sobre a grama e a calçada, deslizando conforme a distância restante. |
| D08-02 | A dificuldade sobe reduzindo o intervalo entre obstáculos (32 px no dia 1 até 0 no dia 10) e aumentando a proporção de cercas. Um obstáculo por vez continua (D01-19), então a densidade máxima é cerca de 119%, não os 190% da tabela inicial. |
| D08-03 | Proporção de cercas: 25% no dia 1, mais 5 pontos por dia, 70% no dia 10. |
| D08-04 | Na chegada o FIRE só vale depois de 1 s, e a tela mostra o próximo dia junto do aviso "UFA CHEGUEI!" (alternando "DIA nn" depois de 1 s). |
| D08-05 | As nuvens sobem para junto do placar e ganham quatro linhas de blocos; o sol passa a descer da linha 75 à 93 (pedido do proprietário, 19/12/2026). |
| D08-06 | Velocidade só pela posição horizontal; dificuldade só pelo tempo mais curto de cada dia. Revoga D08-02 e D08-03: intervalo de 32 px e metade cercas em todos os dias, como na Etapa 07 (pedido do proprietário, 19/12/2026). |
| D08-07 | Nuvens fofas de cinco linhas de blocos com base recortada, inspiradas no desenho do original (revisa D08-05). |
| D08-08 | Nuvens 6 linhas abaixo (linhas 35 a 49); o sol passa a ir da linha 81 à 93 (pedido do proprietário, 19/12/2026). |
| D08-09 | Buraco preto, preenchido e achatado: elipse de 8 linhas dentro da caixa de colisão de 12, que não mudou (pedido do proprietário, 19/12/2026). |
| D08-10 | O sol começa na altura das nuvens (linha 35) e desce 4 linhas por posição até sumir no horizonte (pedido do proprietário, 19/12/2026). O preparo dos objetos passou para o VBLANK. A regra de um obstáculo e uma moeda juntos, alternando no P1, fica como está. |
| D08-11 | O sol fica com o centro a 20% da borda direita (X=127; pedido do proprietário, 19/12/2026). |
| D08-12 | Casa de 32x18 pixels com o P0 em largura quádrupla (revisa D08-01: o P1 é o sol), sobre o horizonte, das 100 unidades (borda direita) à chegada (esquerda), X = 4 + 1,25 x unidades, no máximo 127. O P0 volta ao skatista na faixa de grama. |
| D08-13 | Montanhas verdes de Playfield nas linhas 76 a 93, fixas e repetidas nas duas metades; o sol se põe atrás delas (linha 88) (pedido do proprietário, 19/12/2026). |
| D08-14 | O dia termina quando o skatista alcança o meio da casa (X do skatista >= X da casa + 12), com a distância zero como limite (revisa D01-58; pedido do proprietário, 19/12/2026). |

## PRs

1. Alvo `step08`, recuperação de ROM, dias, bônus, tempo, céu proporcional e dificuldade.
2. Casa e aproximação, ajustes do teste visual, matriz C08, relatório e prompt da Etapa 09.

## Critérios C08

| ID | Positivo | Negativo |
|---|---|---|
| C08-01 | Builds reproduzíveis e alvos anteriores com os mesmos hashes | Hash alterado falha |
| C08-02 | Casa surge em 100 unidades | Não aparece em 101 |
| C08-03 | Sem novas gerações na aproximação; objetos existentes colidem | Nada nasce abaixo de 100 |
| C08-04 | Chegada com bônus correto | Bônus não se repete; queda fatal não recebe |
| C08-05 | Chegada junto com tempo zero vence | Tempo zero a 1 unidade é GAME OVER |
| C08-06 | FIRE avança o dia e preserva pontos e vidas | FIRE segurado ou antes de 1 s não avança; sem salto involuntário |
| C08-07 | Tempos 60, 55, 50, 45, 40 | Nunca abaixo de 40; dia 99 não volta a zero |
| C08-08 | Mesmo intervalo de obstáculos em todos os dias (D08-06) | Dia 10 não fica mais denso |
| C08-09 | Céu e sol proporcionais ao tempo do dia | Dia de 40 s não começa à tarde |
| C08-10 | RESET volta ao dia 1 (visual) | Nenhum estado residual |
| C08-11 | 262 linhas em janelas de 300 quadros | Controle negativo dispara |
| C08-12 | Pilha de 16 bytes, ROM de 4.096 bytes, RAM aleatória | Reserva de ROM medida e registrada |
