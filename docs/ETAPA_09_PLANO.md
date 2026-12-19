# Etapa 09 — plano aprovado (abertura e som)

Aprovado pelo proprietário em 19/12/2026, com o título "SKATE ACTION" (nome do jogo e do projeto). Base: `main` após o PR 20, ROM `step08` `f125b7e4…`, 154 bytes livres.

## Decisões D09

| ID | Decisão |
|---|---|
| D09-01 | Ao ligar, a cena fica parada com SKATE ACTION na faixa do placar; um novo aperto de FIRE começa. |
| D09-02 | A mesma faixa alterna o título com o crédito CARLOS 2011; sem introdução animada. |
| D09-03 | RESET durante o jogo reinicia direto no dia 1 (D01-18). |
| D09-04 | Depois do GAME OVER, FIRE volta ao título. |
| D09-05 | Efeitos: salto, moeda comum, moeda especial, colisão, vida extra, chegada, GAME OVER e alerta por segundo nos últimos 5 s. Sem música. |
| D09-06 | O salto válido (+10) não tem som próprio. |
| D09-07 | Prioridade: colisão e GAME OVER, chegada, vida extra, moeda, salto; alerta no segundo canal. RESET e nova partida silenciam. |
| D09-08 | O motor de som roda numa linha vazia do placar. No PR 2 passou para as linhas vazias 99 e 100 do céu, porque o PR 1 usou a linha do placar. |
| D09-09 | Exceção a D01-81: reserva de ROM abaixo de 10%, com no mínimo 32 bytes livres. |
| D09-10 | Ajuste do proprietário no PR 3: no GAME OVER (vidas ou tempo) aparece VOCE PERDEU!. |
| D09-11 | Ajuste do proprietário no PR 3: melodia rápida e original no primeiro segundo da partida (15 notas, segundo canal). Revoga o "sem música" de D09-05 só para essa abertura. |
| D09-12 | O crédito CARLOS 2011 sai para abrir espaço (escolha do proprietário). Revoga D09-02. |
| D09-13 | Ajuste do proprietário no PR 3: a melodia rápida passa para a chegada em casa (substitui o efeito de chegada) e o início ganha outra, original, mais lenta e alegre (8 notas). |
| D09-14 | Ajuste do proprietário no PR 3: sai a linha preta da grama. O HMOVE passa para o ciclo 74, sem a barra preta, e as duas posições depois das montanhas compensam os 8 pixels. |

Nenhum elemento do jogo é cortado sem perguntar ao proprietário.

## PRs

1. Alvo `step09` e recuperação de ROM, sem mudar imagem nem jogo.
2. Som.
3. Título, crédito, fluxo de início, matriz C09, relatório, prompt da Etapa 10 e bateria completa.

## Critérios C09

| ID | Positivo | Negativo |
|---|---|---|
| C09-01 | Builds reproduzíveis, alvos anteriores com os mesmos hashes | Hash alterado falha |
| C09-02 | Depois do PR 1, imagem e jogo iguais ao `step08` | Diferença quadro a quadro falha |
| C09-03 | Título ao ligar; FIRE começa o dia 1 | Sem FIRE o mundo e o relógio não andam |
| C09-04 | O aperto que começa não faz pular | FIRE segurado ao ligar não começa |
| C09-05 | Fim de jogo leva ao título | FIRE segurado não pula direto à partida |
| C09-06 | Cada evento toca o seu som uma vez | Evento repetido ou ausente falha |
| C09-07 | Alerta nos segundos 5 a 1 | Silêncio com 6 s ou mais |
| C09-08 | Colisão vence o alerta; RESET silencia | Som preso depois do evento falha |
| C09-09 | 262 linhas em janelas de 300 quadros | Controle negativo dispara |
| C09-10 | ROM de 4.096 bytes, pilha de 16 bytes, saldo registrado | Estouro de ROM falha o build |
