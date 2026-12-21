# Matriz de aceite — Etapa 10 (integração e balanceamento)

ROM final: `step09`, 4096 bytes, SHA-256 `a049db8fc0db71b5873d0528b5ae2e637b97cdbe127abef8bfbb4422154a82d1`, 24 bytes de ROM livres, RAM 112 de 128 (16 de pilha). Mudanças pedidas pelo proprietário em 20/12/2026 no PR #24, decididas no próprio PR (D10-01..07 no [CHANGELOG](../CHANGELOG.md)). Evidências no [relatório](TEST_REPORT_ETAPA_10.md).

| Critério | Estado | Evidência |
|---|---|---|
| C10-01 builds e hashes | validado | `verify-builds.ps1`: dois builds por alvo, hashes anteriores iguais, `step09` novo fixado. |
| C10-02 intervalo entre obstáculos por dia | validado no Stella | 32 px nos dias 1 e 2, depois 24, 16 e 8 px (D10-01). |
| C10-03 barricada em coluna de rua inteira, buraco mantido | validado no Stella e visualmente | Capturas no Stella; só se passa pulando; colisão ignora a pista; moeda não alterna mais com a barricada (D10-05/07). |
| C10-04 sol visível até o tempo zero | validado no Stella | 27 passos de 2 linhas; some só em `SunPos`=0 (D10-03). |
| C10-05 alarme com 10 s restantes | validado no interpretador | Dez bipes, um por segundo (D10-04). |
| C10-06 262 linhas, janelas de 300 quadros com controle negativo | validado no Stella | `test-step09-stella.py`: 565 verificações. |
| C10-07 estabilidade: 10.000 quadros por cenário e 30 min contínuos | validado no interpretador | `test-longrun.py`: 7 cenários de 10.000 quadros e 108.000 quadros (30 min) sem falha, 262 linhas em todos, faixas de valores e sem travamento; controle negativo acusa estado inválido. |
| C10-08 auditoria de ciclos | validado com ressalva | VBLANK 30,5%; overscan 8,0% no pior caminho estático: dentro do limite, abaixo da meta de 10% (risco aceito, ver abaixo). |
| C10-09 ROM, RAM e pilha | validado com ressalva | 24 bytes livres (0,6%), abaixo da reserva de 10% (risco aceito, ver abaixo); RAM 112/128 com 16 de pilha. |
| C10-10 RESET, som e telas | validado no interpretador | RESET e som por `test-sound.py` (34); sem teste no Stella com janela nem hardware. |
| C10-11 hardware real | NÃO verificado | Exige um Atari 2600 NTSC e cartucho; fica como pendência da Etapa 13. |

**Riscos aceitos (decisão do proprietário de 20/12/2026: seguir até o fim sem novas perguntas).** ROM com 24 bytes livres e overscan com 8,0% de margem. Ambos têm prova estática de que o limite é cumprido; qualquer nova função precisa antes liberar ROM e ciclos. As cópias da coluna (NUSIZ do míssil) não cabem e ficam fora (D10-06). Nos testes longos com entrada aleatória poucos dias são concluídos (o jogador aleatório raramente chega à casa); a chegada e a troca de dia têm cobertura própria no Stella.
