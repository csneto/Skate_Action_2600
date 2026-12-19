# Matriz de aceite — Etapa 08

ROM final: `step08`, 4096 bytes, SHA-256 `f125b7e4eececed437c633af10a9a10a1de437c9facfe410fb59c553d071bfde`, `RomEnd=$FF60`. PRs #19 e #20, com teste visual e autorização do proprietário. Evidências no [relatório](TEST_REPORT_ETAPA_08.md), decisões no [plano](ETAPA_08_PLANO.md). "Stella" significa Stella 7.0c sem janela, `scripts/test-step08-stella.py` (538 verificações).

| Critério | Estado | Evidência |
|---|---|---|
| C08-01 builds e hashes | validado | `verify-builds.ps1`: dois builds por alvo, hashes fixados. |
| C08-02 casa em 100 unidades | validado no Stella | Não aparece em 101; aparece em 100, 99, 50 e 0. |
| C08-03 sem novas gerações na aproximação | validado no Stella | Sem obstáculo nem moeda nova; os existentes continuam. |
| C08-04 chegada e bônus | validado no Stella e visualmente | No meio da casa (D08-14); bônus uma vez; queda fatal não recebe. |
| C08-05 chegada com tempo zero | validado no Stella | Chegada tem prioridade; sem chegada, GAME OVER. |
| C08-06 FIRE avança o dia | validado no Stella | FIRE segurado ou antes de 1 s não avança; pontos e vidas preservados. |
| C08-07 tempos por dia | validado no Stella | 60, 55, 50, 45, 40; dia 99 não volta a zero. |
| C08-08 mesmo intervalo de obstáculos | validado no Stella | Dia 10 igual ao dia 1 (D08-06). |
| C08-09 céu e sol pelo tempo do dia | validado no Stella e visualmente | Quatro fases e posições do sol. |
| C08-10 RESET volta ao dia 1 | **não verificado no Stella** | A tecla não é automatizável no debugger; só por teste visual. |
| C08-11 262 linhas | validado no Stella | Janelas de 300 quadros com controle negativo. |
| C08-12 pilha, ROM, RAM aleatória | **parcial** | RAM 111 de 128 bytes (17 para a pilha, reserva de 16); RAM aleatória aprovada; 154 bytes de ROM livres no fim, **abaixo da reserva de 10% (410)**. |

**Pendências carregadas.**
- ROM abaixo da reserva de 10%; a Etapa 09 (abertura e som) precisa começar por um orçamento de ROM.
- Sem validação em hardware real; em TV de tubo o placar e a parte de baixo da rua podem ficar cortados.
- Tecla RESET verificada só visualmente. Teste longo de 10.000 quadros e 30 minutos fica para a Etapa 10.
