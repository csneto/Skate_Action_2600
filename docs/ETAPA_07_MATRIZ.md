# Matriz de aceite — Etapa 07

ROM final: `step07`, 4096 bytes, SHA-256 `30fa0e67e1bc34b8d6499aa92e6a5dcbad39a9c5cccff343dcd2f34ea0c5b076`, `RomEnd=$FEA8`. PRs #14, #15, #16 e #17, cada um com teste visual e autorização do proprietário. Evidências no [relatório](TEST_REPORT_ETAPA_07.md), decisões no [plano](ETAPA_07_PLANO.md). "Stella" significa Stella 7.0c sem janela, `scripts/test-step07-stella.py` (348 verificações).

| Critério | Estado | Evidência |
|---|---|---|
| C07-01 builds e hashes | validado | `verify-builds.ps1`: dois builds por alvo, hashes dos seis alvos fixados. |
| C07-02 comportamento herdado com 1 px por quadro | validado no Stella | 188 verificações herdadas na variante `FORCE_SLOW`. |
| C07-03 zonas | validado no Stella | Limites das três zonas (D07-17). |
| C07-04 distância | validado no Stella | Acumulador, resto e intervalo de geração. |
| C07-05 colisão e salto com passo 1 e 2 | validado no Stella | Bordas de X e Y e todas as fases. |
| C07-06 moeda com passo variável | validado no Stella | Gatilho, saída e coleta. |
| C07-07 tempo | validado no Stella | Cronômetro e fim por tempo. |
| C07-08 fins e reinício | validado no Stella; RESET só visual | Tempo, distância, prioridades e FIRE segurado. |
| C07-09 indicadores | validado no Stella e visualmente | Placar, barra de distância, cabeças e aviso de chegada (D07-21/23). |
| C07-10 faixas | validado no Stella e visualmente | Rolagem e parada; faixa no meio da rua. |
| C07-11 céu e sol | validado no Stella e visualmente | Posição do sol pelo tempo; quatro estados. |
| C07-12 formato da moeda | aceito visualmente | Substituído por "$" no P1, alternando com o obstáculo (D07-26). |
| C07-13 262 linhas | validado no Stella | Janelas de 300 quadros com controle negativo. |
| C07-14 laços e margens | validado | `audit-vblank.py`: céu 17,6%, overscan 20,7%, VBLANK 80,8%. Laço da rua abaixo de 76 ciclos (ficou menor sem a Ball). |
| C07-15 RAM, pilha, ROM e RAM aleatória | **parcial** | RAM 107 de 128 bytes (restam 21 para a pilha, reserva de 16); partidas com RAM aleatória aprovadas na variante herdada; ROM com cerca de 354 bytes livres, **abaixo da reserva de 10% (410)**. |

**Pendências carregadas para a Etapa 08.**
- ROM abaixo da reserva de 10%.
- Casa, bônus e passagem de dia; o aviso "UFA CHEGUEI!" é provisório (D07-23).
- Sem validação em hardware real; em TV de tubo o placar e a parte de baixo da rua podem ficar cortados.
- Tecla RESET verificada só visualmente. Teste longo de 10.000 quadros e 30 minutos fica para a Etapa 10.
